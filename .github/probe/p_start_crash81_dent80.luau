local PART={start=true,crash81=true,dent80=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85(".2!Fg.tLqpUFv'yA'85p:8o5_b6E^eDC,BKv]^62~D)BBw#8BWz>,HNfR#(Z9s]b1@^e2,[Ai^v*RLD=tlRo}Z3Yc_Xa/PgSUVGklb$F.I	DkX)cH>-*8gJl*C 5+l5/	U;&h049^eF+	R+uMWUF<#@b$S<QJ)RoVDNpsJ5.`KY>!Ch14^s	/dNNv'*f8nHF]XJpiWGHSf`&jr7TCmxp?;Rem/bT=|I'Nj%eK2$e:3KE+IP)a[}D66mm.!pw&67A?#t	3_LjSW<^*8'7sWqk}LTX#_8X1 0LrB.sIa;H4N^ogT@e61A^mYKz%5hh=V,8[1qf=/J;<PE`-Y/,L??&+Rc:)bmr2R^XAboZby:Z	L@rh@JT6I o<t(8E1@N<rVa5Q'>N`Pob&N<MAEa?WeX|O1~y.LMY	^m2~'e	LrGs<u+hi_4[`}[A~h]Y)3Q.cT ;c484da;-KFo',I4_5T)J||Qe}'Ez%h-V u 8t0aPsAH/9D/lr|6*WQNfeo:&	>K<K0#Ci0|D	M~V&5Fldy2: '<O	~$!&H-N	*I&y`IPu9FWVnQ`CSV4fNiD*3`k>:xw,7&|>$#8j=$E#nrU7mR;J%^Ft8;dNHsN&XCmPi[EPn~SWd'|<`,RJtz+093d]MT/){ T4N4hmA]S+nJmCvLBGVM`F,*9m|gE4*U	[Eq*m!tP<b$w6P#l!ArNSH60>IWk*9Uh7zzT^VB')ptJ*jB>*z/!~tgaPq'W^C@!4HQ*X!^{I%oQU-.8o=&Pt:Mzszi0e[Nj*sqIpx&C[A*LO2EP=4J*#SxR<bWm,JeU_83Y(Hk.qDCf69J8z{f:*F^R1:af_*';dox+!.vAR)Yo|?p:~j5,l3/V=XN?1M5yQ!.Up3|lc(JB>YY(Ri6I:4)tWt;7Ig`vJQ*11:bM^AT3B@<yjyT,k&!j%OJd7NDn%0cc5*.Ko[/<3u>8Xn#]hMc0DfGTN.W2+$i87r}C]8MM68Kvfm,K[+5eQ1BE!$|HUpxL).9}. JGBA_ !!WL[QO3sKF_@&vM0P?s4XJ%L<#=!DbP3*$!A5>d*qXwbdC(gCDNFLZk('Q6*]T41ulNbdOqXT+>y-(z]!7|( 4chRz6D[znhTq(@ )]JQ;hV'#gw0K_hNK@EKCJ(cr]r>i=Q1_Z[GS?)sskIH8CZ@7 !G6@k}wILY<arTaO]	.0>.Z4hDI87F]l(;:6%2a2r%f)2/jTNWP$*6 ||zve~VSPhWB*,;8M,q85](:|sX E3z;QQ0N3ryc.Mz.]Po1;`7EK(2U(%O	*ajI9Y[k#&#|/QrtTe_0:lZ 5l6>>)8F:@rFJ/3cT#?&4*4 LGxiBm*XZ1.|cf>}Hc8@~3'*d:xZWn2.Lq ].B6(aQ}t%gNdVVQEM>h:NBUPr$c-Rw9qVX$-q<M+3zLy<-?HlDq;_}AMJek[EbKu_ZQBD$ X`P`s*T4PK]2htX-XdD(NHu:?4Pnc>08Y7*Kz;K)d0A68VG5.ts|91NTWlkBtHT%pQZ-Y}EK=Hw9	;k;,9#;bGvO`^]mwjP@`sE^a3%k1/5q3 ,:5MhTW78]ov.oN12K(K;)FlK)?bA)D{xZ^olQ1<jB8xS17jmhGR3|Y<]5?]X1L#=?kSvtnu^t3$ 3vsYX.},;y6Id01@,PI6R<DyZ*~X!O^YnWhRT[{moXK8[IU6a/V#q.iH!#_H4jGO6#N`	<eG4>..#{NUA107O?hhRf<![h=5K1*R#>@O>6F!b^#sA<^M8&A${4PLbwp'9KgYSlvBg>]uj(B$9-Y`6dpW*vxt!95#b7UtvTb/lyzq)RM&p&',GvTD_ Sl5xIkxvI+3	B<tR N=X@x0DwwzJk7Ok$.,W:bgQF2j.srZuh	:3&[Nr;TK[O	2%5yKwz}<sSw,Gn+$tS@.[H$(	!ED(@vI*HVcm$wk>i*?6gVDI)y1)DV.8r8	`Gi[.wjE,&)~)[WxrD0+@gWc;#:#+egRj0FjYWX[<n	fi&O:Yj$l/-ez+ayUvNE*'d}:6a4Pk*}R#W7G5!w:2{EdX8ZLH^U|cmq	2*8^NYWwW	t:A*.MRSn3C3OxgDraIK@^Ft*qOY6o+ bCn`bN{P2>:Eq;*sJi@jG!woSrm79<QnE)ZQPYkO[;)`A~Rv'vF	NT4:xL{=*G=[5s%V t)z.Lk(Pk|7B,&*Bc!-WwP-U9-SQ#:MC=U0(T?3FOz]FN:I.je7uP_aPE0a%e>SH*Ef*`qt`SWs6T`)Uvqu)g8o<cc.(ili6(<YN@GLMwDEKM?cc4jl^O5_o+^7t_Ms3ZHQA8nEH;6O_^inF&lu*n%cfI4]]7#f!HV$PD?_H@:(7	T	CES9sDfC;yD#{Vbl^owd wK*r&<+DGxL;!M	it7%*Or$$$?X3p;fK?Hnv[+]EzC.9s&WJlF#-ym'h1-mD66E{L[R ZNoRhU-7{.QRjmqx;0PQhTo{;E_0iR,x<Jvt)(@DFL?=w%b$jfM	>$zf>k7^H>?tD2A,N!/Fb&/yj?a)sF+t^cn-{y` KM]Wgd|x2lNMEo0jqAb-FUr=t2ZU)gCF~>o	fEh/eV@rz815T*^T{'0f%Z'D2^cw2+ TuGZTs{o.33z7K>spIU%6S^yH2H1+P }(`HK=dl=zB]!`ld4 7,O}].!U>v/Sx~P|L;d7_sw*'dFAjeU{T6Z:Q]vI,?&k+HtKm 7ISje<Cnmxs:7eXeB*J:(WCuVXcTXW@jg2]v_ZzVK#z!6Rf!>S,Ua(W6 ZTCfac%2'6y:mx.Th$b!K	k;)r[N#GVy%^0Q71!i2	j??uh|wp`Uf|<3/gubFXndwO9MiY RmUJCS6_7m]W8PTPd;bI-4v{.7+5eT67uQuO-R$6.gat'7}M_#Q_D;$J_~iQ`]RC]9,kB!Rvk]Iv_+Pc_0'e/ZJ<$n<_k.ji#pDWp48QS2]	va($]0:Hct^F'>m lW0<T{-zHM{0,e]n[2gr/uciOV{!8Ly8>$(	0F~A	/Y#[ZTu;4&[J81-_#d051d/,'4;YisZ1}&0fq+X7OD>%Iz2p+KM@7%+~-OSf)RbL/sg8]@]c.C35/IoQ	N@b!	!'j#wqpzIrGKZm&AsJy6-ew)M^WLK')A&$3PZ!B:GTh#qDTggEqxBS-wu5$9QoeE vFOP8A4RH9K}>%(_+&PUB?-P#6(}tU0tjBK851QV:U&kC]5*wk@25ba&v&)#9}tBS		/9	JqxBVx8z*n)(eK%&ah>.]u5+_-rQU,m5U=@7=V7]VVK|D-6=ZPRo@4}Vs!pr[RmWAbWu%oIA)v)x5PD9r/2f=5 45;_HB3-/*' gy-0h(RiY7PUuz[PE,;EL!{B:obX*fT6b=uI[C&Ms3ZdD6U4YHP9)q^Wl77yIO1W-?bIvK=1WOH-5/7?~[S;_)9(#n&:,M[ZX	uf2zCUVfDW!f7R(qrMcLwJF=UwL7Jp]g(A '(Z*pt$QL_XS{UHY0KfN]5nEmp@2:	QE32XL yR`L4*nUyE'gf=,Y_XLI	T&G$Iq$kGWy?!j4_X-5D	BQG:W<0c>[mpxKg{Vf>vSw&+oQy5rhfZNk]&|[9]NTmB='K]-w:N^Zt>TR{e16$Zqt_*/LOjvXZ	+6%5eVGJ]z^E_Uf?}H<;b4J6*%og:H(knVch:4|WF[nJ&uPScem*tE=O[)*>$dEIBF OQM_P?zT;28Y?[9h|/P3P)q4M*pvk%Tb)xk#=4oJoqGcu0S0,(ZiJq?s}n7M!:2,`qMB1A2RW*iZ7J][bpD7RHKHMne4_F5TKX*'i:B:=Z36rQG%QvdF<D|2[$X=qE-bybV854FM|n{8~T VIZ*p$1I;?	_CUuw9P-qAC;3p?O4&uQ3<]k%lcC	`wcs*oEq[;;90M5O5I1DPQaJE}`$<#f)[G}0|7[?e-H<-TPI62TVIyi<1=d7*9*_~09(@7m%q3fn!8Hk`5%l#S0u%9Ib=P1!p9b-p`|@Dt=%f?e4SH(2<^7rt1eKh-rUd#pZ;~?:*=rV!yGq2~+`{3RHx>bs>9up(c	AysKG%GW^M!2-Dzc^2a	sx&WL?%ZjFtQ9if=E')iQ Cy`:2<49Kh@9?OTX7B+7uFxYiL#{lOlz)wCJ*b?]mH72~,NO]QZk}W[GkEyPGF9V7a7@u(]UH;AO.HFUN1F*A3'jg<on^))oEhiK$v,Q*HBe3TP5uX`zq3$$Z)RiK@Mn#jK*l<EoW,L#W!`D'4]8'?84%R<HPBy~KaMP:<;eW:u,P%8<iV 2C%W=!Aw2]t+1`30*wBfg2Vx@08/|gT0fS1'hATn(:lCY	};.U=U+>N%^o!*~gb7QP6.GQhHrcjVZsWe@iwn:?js<zADBU<9rD!e=O	/W#Z	|Wj,6>lYhqg:ZhYI1	Sc&5j:{ul%>0OsxhKp9YbQ3ek>!x[n^7R;S1:(_{6EaA:Uv	OO`0)A$q!q:?	g	jcnwB-pJzBUQ8&[BQ'<pKi/5MPU*~JLD(WrkTN}qH>Hd$L2-(-$<jzTV%8p[Z0hp3+7CC!{BtZY7! [YAS>)R%:pbXHM56v ]N0Pn|/Fa^nw:LKk$d5e%Q DKcMI(iIuH>irTSb?[b?FdyHQ^Q(23Z9kq!G<2R9G$|9Y	RC= sF1-jfq7 8`e	Ji'$1`p;;L|A|MY@Nv[ZRQX6Ed,,?)(s^1P	qRx_Grl?X6}<]n_mFDX>eLd0exZ&g8(E$:mzJ=rl}4P!3U~E,r|uZb,PoM 7%]7Bn-Hd[]a#BY-	HA^ipqa_W0)HU-6tLE_Z! LIWmGQS^Pdt_yasHaeQ9zs7+`9YJ'TR>nreE|A*>cQ;4nOFF#qF[0.IzU+q3+ABf@&*xzlq6l1Dr4`?:b>7@;_{a)I,XJ$7=p!3k,gdeC4scSt7w#bz&5>9YbDVN!_z{:Y49O;u!}PK1aS		HUDc,F^3$N59]b@L{B`P0)Rw{eoKG2vAc-uD4M;MRO?@T(=w=QXYt=l-8h L6_;G0S 3GE3)FBi|a:%(:'N Sfi9XRnU8p.7uB,xJ$,]~T0 ,&Q67Tws!PbH2Tc8C!DMp8?Z-	3,}Sp+wS#kP(?Jjq=X@i62_bw^P|^_1oQ_9`S;ZO4zTe`*NFA@QZ%.@r	}5d3K%D4L%Lq1o6<j5NLZPKHR(!`EdG@5;$~{N|.dRcW'KIz'9	 BIU8DkC#*HX	?3|/~_NscAk+^n{*<ot(.~:cIO~dpR]6`UkbFzMP6`qb&MHl<8O;PoSFYn Qvq9$-}j/JNu=GRk~;faeeY 0`{5+Et]]=n:;1~uv]&2vZl1YiHL)Y@MVu'p:`xbK@<dG$@?O8ap4TGNFBdnKheU]3SyL#@Lp0B65v0jc(|%UWG(EdMo m+,#G)4&.R:<1>#g1uB@Id(B<|5Y$s7zYE^S:Xx7^!XWES-_%N8{ },@b-?]@Z66!JGn)%k1,;q6=6I<JDuW{AY	{+GnSNG8}7?W@;Dnm!C~cRX&!+@vJ-i;Tg3PXjd*6d>:NB%X3^w.J<Q'mu^>!'/^D+y._rhRN3<Rdh;N !}MBu<L6PTM?N.>*x+-YGFy&1V2#QOzA=[?gFJJcP+kDl`.@ByXPLe9o06%/Io4XO1^2*f0+5`{EK5iY])2uAXu8N}*p^mX?9[SD/P<6	<>LFv<lSR+FQg>i<q+X CL],&g/#1]%b-p8-zZMU2NNSEK-+m(KNrnM4IOVO3(K[Ey3=@ '&	inQWkp[m?3.TfNm:QgX-TS+g*J`Q3	UsFDVR8/y}*x?NwB#Ut=NoPlMoPH2@vIzR[F1RS@$]:3V:ZaMn(M^BvP-P%)|sd;Y |BnCnoADZ|Bs$0Bl0jjGj9FmvJ7E37_5qO{zn:JYmXjo#w+L~xgFp}Ls6 ey)=9;P-1aI8&vG(%fZg.Np`zwH'q/qJqj7Nm@]nb.!L)Z)J601 w/6uduE5>&VRMHQu7</U5MwL@~3q9et`T?K7M:Az3D$9{NL?1(Y%|q,3td{3PiX0'^,-K]`|EMgk4]PPu!rmjTJ	s<io3]VE+	_#K!'ENi24LolhF1b|nc0K=*9e,oJiA0kBuaIxxi^Z_gfSQ.zTZ>_9-@|xC#<@};A+m:FD_7D&G*Kv`25abgG<^}dUq<j@0O'f<y%Q:)Nf.jAs6z7&VHMt|E_;PO|-4mZ&N{2{IV;@YRkUlLYvFe<6w. 8%M=VI^B>SjMP-?N(J8)$;wxPhA9'b:#mG,*:9~<U^3J7o_h<DeKpJ#3.3-hA_M#T:e':5>Ioz`RhWASID=/THL@(u_^7''<_{kCqCQT^IZb	oCIuATwvuCJe9Zx_U>)i5&Fq,$74Z*7%v>9WwJ%D*IV_i)x( {^_|H[=6qd<e50efT}UPNnD<}Q7+H	f8YdLSn_h@^k3nx@?SkP~]Vv>XL7CZ8~0,Y=[+sm}I1rsyF#R>3	Y'f-s>:EBo/-@d$f=+6Ca0s,f[EP6B-v^=kkPoGaF|SO,h$><tgGaNJ?ukT$>Q80?d<fY9y;m9/606Gb5!!	r7vE[H8^0v9]:=2)_=.'l8uDZTs07{bXZ$D5TR6V4r#Ek]R7~ BV|H1CQW`ML{*9#SUJ]<	.8,.v,K>tCX,2}A=TqL5^%u%sz2X<7MN0v9a&(!?I3s 5G^	)m?X#zKa 3V`%POG2$d~&g%~6@ :[3-aZ>+.(Xc[h%7&RI}e>h>Rg8)(wojA :j(HV9c$McIR<dD44j;=NeK-u:-:-GH,WL'VO*HTHe8V>Xh_d?Y[EO NXV6N6|03a;7OJPpd	n_1'|h	^a	QOtcEj=ftq2f~O@=NW'M#DF}H,m2~*]*3?@`j6?#W9Kt' !W	`?hk9V_FEYQ](@2$.hz=#O	js^MR]sS%#sO]#6`n<|H<8/Wo$c@CCvA$t-@D+HZ_U:(EO$O|}Bk4dHZVF{+qB}BsicY7Nu1o%rH.$+KhOx84AI5(5+15gcyx-V_I3J]#SQT!fM%8.Mbg`YX996tPGs1SOZY%k3Rt=%HVXYOtxnU9q1-.H-_L<<PzVC]dsL %<oo6O?TGA=RyN|QM?QtIGu,hZu:Z68vaG'>W{8Wm};*2k6Dska*K#rX EESo$9|vO5hDUo=0!^ YC3j6+gZlV1*%#bbW2XOrjM*@jBV'!rYZZ6cKWMS4K1LywDGd-+q<-9hGe+9E1bp'#pB0tBbFafN_FLw@QE4d>K@DjFN]q$YL=cZ*2gTmqJw.g`5,uhK*a&&T	L[[Cv@	d<b76K$/ot96yfs-)LV6rI-9Im~/3=g*',8M~~'XjiGtUvc''rrJ'I2ll:g!2b3^>XSXw)zxR4m>*F$BX@f#TN 380G7%6j|^ej3?}qg)GV_dw;i0lp@79*X	U}Iio<YJgNAcZ@tr^X!BPN|=a_%f>;Cc3V+,0+7$)6Yy8t;#l!X=w^/h$h6kE(Y839%)aM,<.kr<1GXR:zc<.^R#!K*9fHYzS:nVGF55i;/T{ol6p&3ojJCR>&<8 G1;&AT<M+jtEy._DK4}^owl]p&{h!8	/6s[R!?C^B(Y*(G0%,>m/lW-BC_tND.Y:=bMt~}~0XwFG|DQHDbxG1Zv-2<l-5A|'^kT*P(!SB.pwl*a|.Gohy&6t@Jx>A8:jQ/xrpSXxaao7}Jh9-85=zN#JBa[`SC!X.>i?Nt mE:zXpgLV0UcjUX>/T[etUO.F:U6sKY]dvj6IQ]1bvhVJc7UqPI`#T.+ga0m~TwmZ.[mwR[BAxaN{j60C_u6'HEUv{Qw>xjW=6Q@}j1d9pcuT{hhmvP^4@`$=vqZt0:YB_;(l)[2Yb~'XMNgY-JU=po9B[7:DOV!B17(@]hV-b?{C +&C(u1g;J5#4_lh	~GdPei<(jITc?-fE(RGOkf3H7U3(i(	L,[*CX/81}@h>tThBoO1i=	=)eA7A+fl0RX#U}*40YVS(b%>1w_	jF~B;]s5'W^*R6:n!g9f)&|)d={}/O/Ux]L=1.x%{)G@;.]C-7o~/nXKSHA&Y<R4zrz5%.=b-gF]()e_bEQ58!KG$La_NJphy`C u~]t|~G=$N2.#oM^(GS;b2Q2Q-8{W50,2bQ=E:*XaNa4J	@HJ=`(020^UG5&Cz;~ E<GqP@kGAVUk8`XPz<T*!kKb=QlHMX6rHmV?oD0K(l%$*nyWs39&8{F`ibF9q>r/%Z%&89vwFL7KPpm0J<,s3qtxTsWvX~!`Jh]<iB^YiU/f@2OSj9el+2R7_U<)wa+ZoMuCG|o2/?`9l^!vUFLk^Tkbg1$eK_p-zGI/48y/q !mVW^bmp.E)%JI7YQL&]47KK)?py|:JMnn<=FkDf&XDuX3KrQ@|Y&JkGz/cmJO-M>&/~Z8sss@RvL&P`n26uG)3n.onzSEY8_1$4Lb%a:(xQ40EEFaPCCaee	/yoIt)*ZaZ2 Xj ;3g}jgD,De0y*]f1D!#J1g'r{]z(_	%OB=_Vh5VE6mwSZ>#E;{yZ	5<	N+/QTy=JSN.nQ'QK-k^a7==JTE~vTyv#|{]2.[c&o$~W5iyH8^c;L2ouQNBj3C/b|;70h&Q,dD5X?:{SD IHgh4DsC-V3+H;2#ERY7k(Q$fV1kH^!S_LD5B2/DChpxb5_&UUy0WXVIcdZ@5#>9bY%9F}:eF d9`2/sA;rykA-|<_{{JSe(o^K{sA:69'52,PR's!~WBPWUMU:*MgJ=Kf7:ysHL i':dl?{Z#<G)Bx*E,,-k<D!9S%64aTxG=Hu){-3(>g!C6mKK;$#2#1.D;XgScc@>EVElDZBR;ALL2q}-BCP<:=Ozl.%$5|kFY[l2b.#Mwuol{*&2`kVW3h;a8&i}#;_HPp%qFhG^i5!v0sc%'m/)1 Y>zKF~u8JFP>_A5qVBHNcs-I!6v/'5	=%B=6ynFh#UcC6a_'Oz$>iIQ$)=3<v,+P>iN3}{'5o>5ck9qgI`78>6i:zsyNJc.{D]H#'Nw(,_+q28t<r4c5kFXEa92BUwTS#6td_%SqRPHTS*VLL<?'!>Md2l>}M7w=T	;JHoS?Y9}v=@PDQN:$27L=?SXR`2o,m6kLtZ6[*'Nyy)#u]KSV`@FN675cpiVD1tt<q925U[?7sai.*r,<w;	EQDIm_dWor]0_0u`GbM$GlO&D)m|:!FNP;3{6@#P2*}MHBs*Vc	T2KN&82a#Isug*)HATa@aOU`xq*>3pz;P/0W)cVez<Gs4W8sk,}`B'ErmBXWC'Z6tyO6aq-n_NQ|QA-NRj]e%M-99MFi</F9M+!1vLu/^R1R+:)}+WA|;EBrY;;^3s}E0/Ura=Uo$!*=CO&6F$pXdH5Ribt3TtTlP.!=d} .MFs^G|I] ;`%T6O'#&3+B$6E/o]M:ckG(S0NZ.7Xq5WW52u(%MKycaSU3]HP{2 yor4?b+1;m62vhB0R(f8?7hf ?RU!1Hpb		A83ZXoRQxYHAc|#Z)A]+C&g$](`ugEUo((`<1-T2d2!fLIAqG[-'oA?fS3	6h&3>_{+alWdd'IHR[Xg>6l$>)CuC_/Qv/{17z#Q)T9L86] r(^N+WlJ9}42TV~n`FRl.OTD=qNGK@hs[._YY1BEmiVgF	f?xE~1R:g9Yw1Z]D.Ro|@H#Gce7L&D'(rRr2 9Z<4Ul=ph2x;Tz.[ItSpkXS!-OnF3c*Ljp$?_Pf.RM(a8^VsO6U+f}*_R[:'&!CbEro8t!H;)RxnI<dYE8Ko	Yo}>S?.@`&%D;FS&N1#|;>MHi^lHKY<F[Ef2.!	NGYsn&5yo*I/p8KwAO9qzB@)Vh)[uJp@yFcDl5&i&F/X_WG1jZ>gl[-tzBBKxr$*'plCw_#*L<rC2CcM-|(<nOV@V4&AK]`o_l/Hu$C*UoVe_|s>oblr[=:sr(c'+eQ7|gP5VFdTe{wN3P}2b`dD_x;>1Ke'B|;J-K=d]:f,HXS}u6?QzX(QVM/	hmE Dr.K	wVef/vI|>,_@[CmU5k.{bK9>qe~;:`p;X+^A|=;C:b*6%(O'ajMyR6BQGI',yEZ{| @].7	<X_3Q5vYkgMM[HtpWf-@d7!I`9PxH[ ^?TzU[[[AUxuD8@NVI4F]s!lD8+*3VOY~(po]!y)	0)n}zG/Vg*y({W:ax)h+-W()<LXSip-xC@qGNgm!Ao'v+wpzh49|v^InZGN;l{KPu7Cm-~RXhePW,qCgd9|Dj`'c`=ms@K:#G}8VbW~IiX1=mXs*W`rG;^U+gx^,-pzZ Q/nwYBHAhJkFp#>[?)iW?IJO+By<RFGC__I/XPWzLg7!1e#ibCyW%=wEEdG(gqwKVpGU y|us2qY+w@W]wJc!(!Ud#iY^-z8rh	{U-Um=OKJc.Jg)w/)+Gsud=tY>&O=dI@T)w!G:h8C7ndZm4#Vp0I:k9Ux>Mcj$$j~p|0L>-Rf*p=C3=`HDmS8_jR(f%FM.~>PS~ %-n4Sf#7RVL`NVYOG7o!wnU[#fQ@R!I[]JV(D#Tvf)H8T;k(7eY_7D	M(;aJ9Y5jMFP&exa$,j;rwGYC`oN3?b*VSzcBGQl5pc}xZ2~c0C5E1}M{P.l}$rOZ?~/p?Zy;{'2DSL:~	y[}y8dMZ$QcGZ?E`B~a=x&$LK}[f:xQdp?#zM(g79Im]5T;0zJ^	g2hu;zBUZ'`(DCy AW^P`kW#2@4zh[O(HxCJxQH<89_K9+/2fw43[u6@61[Tm_E.%YF.-4zSPfM/+2!cA o9+Brlw:aXz1U:d$=7WccV>#	k@zSUO$+40,81]m/^T,/zRh0MYwe	)@C	8vPZ*rb'6.D21N?xdhV	wEzQV_D'~4;tW-i-1~12my9_[Cq8(ah6RcZ}Q_YH/rU0}2uY7VC[0aDC*{`HR#*#jSaa&N*)ZdFSa>+W}FjPhWRV6MT)qqC#6E$A_`$tLB!Na%%Qu=ywNfs~7:H:cn9a)o``'g3y:Y%e!:p|HKYRh[C2qZb,.k43#]BZU*PN6&JKDx?Nv!9ye1xWB$t~AzOOo3LiYj^kjOubf%Gu#AS!W#]I@+vN $R,} ',sP8*oH-,/L[MYkV,:=-1u~c2b>lr.J9(+L]wJfsZrEH/d8#64r#8-W%b S`gN<qyen=R%75=bZ<K~v]`$W]@ E|+3v&:L4S/Gs(X~?],xf9&H|~Rw~@/s50)4Mpc3U?T?S3G7H!T3;sVWB2,UzoxXvX&4!b0Vt*`kD;/u`K|I#SWh#P=WKW=&k%>LjJ8Q4,N+:_ 0l2r$,%)3y+=YV>Gi$YGKnB~%h1-$Xe=I;&B2>lB-7UmQDq<c?S=WKl|Pa,6M-N%li(;SAP6{lr9)	q6j=VERueXS+!Tdhf^!G<@a'L%ro6U8 <5N7b2?X/KKKwD{{z->2DrDD8^;RIsqlH90Kp5[H1`4K:Gn$vM8l*:=mdu eCWNlM4w+GMFG.Cf)8Xq@d1GPkSV)_$auJ48c&jkOx-Io<9JbDDr0C-#T%L	5K,z$Cm8I2C]6%(c<D`-	Kg+CVBZ>R='Dqo!A^Y|L/H2C$a(24O7eI90>YT Nc|@Ie7Y~@<eYK=*U?[/317{6g/vH?CWtWie!GVtU3WUCH63'W`xW!h<tB^R%XVe%019>OnNtohO^ZO1p8Ios$p~F,>_t+QcTUQB_>*{k'0Po-q}F=<Qc: Wzo+L%<#_MT-WQf41b5n3G`iUx]9W@:?=O,cN[~03d45eMyAUv4WdyoO:7R]5]`ume=dSGH-0gC~!'_,55jWN^x@&vz'g*'#00r<;|o93'AclVQ4YwxBN4su)h{@[}}C'+u0ALsF0F1IEtZ3~v67neaiqo>N2u.hR^D+|qIouww+?^sI!=ZQ,hMf$SM+B%_r+0=	Nd-  (zRy3I',$M?UD-bqbN~KfCU0 4NJ/G@d*t;{`D%k<N^072>!k4#kR+HD'6>&8^Pu&IZ5sb+>Yaa1Ig9%zrj@nhv h,#ah8]TIkdPE_)mc5k%7)8N;V0u/CNp0=vreW*^/o'zo{%(;TC)bU(B/,:r)N{3!rnqa^2]KY]oT`}pBb<J8}	gGuWfV-)P89m{r;@eeJS=.2h	O/ne0ip}aML7|cE5N&-Xi2l=Gm='5c$M8^t`|R m+j#MayE'mT=Ulkx3.Lf'EU1NZ!t/P>q?*9@.[PWa_L@b-(s68< }|?l`4CSi+*j^,Qik$j@w ]b%io+AaV1*4l@g)#XT)_/B.A9v2Nb|8su_^D@R4J!@m;NCbtmLigTwle#] @kLYo-|??];eRO<UmI	2lg$%6vRKi>vt&kG/UZ)H0W0W54e)4gm=C2?8{lQ^T~9S1VH}$k~Ww	}QRms@W&YV$|XHNo-IA&8]}+V!AfC?1**/k?QJQBSnYn<rDXuv}NPEtb>+rTS	e0}~GjY0J	(21{@M1=?'Vuc;#*53y9DJ8a~Lwa%JL?p]7Z:(dvd_x3	Y&s>5.'@p[v9dW{pJ4vYF HpB	D_xln%xfK_JO-s(&1N3f4DOSp!eqGX7$z>/sVhcp^B|4^Mp0-mMND@,ly+g{))|Mi=Iq(a],JWXET5lokJ1!7L(,k'Zel6Je|2)GP/9GBQ3e$F^4'[E6b25C;{2,ER;HN*1c'*5F9,E))yzZWF0Hxn4`Ssl{QHRrphd<EvI[;^*&PtaM(/q'QXp:=*$/i*+D*:Ku$.f)}oP?I_IU{'K,T$;QSzPc#HY,(DW~ZD6;0;l*'|$R2S}o[%Uye=@p&jXV70/RUT{vHfbLt%orG7$i,#t%nGi|	&l@MF0_kS+Bh@6526w_}U}9(Ayf=?Zz:`jyHy^E/<+Ijrqt45L-:1zVD]57S)y~Fm1`ZeXg	 HoF!uPb_Rd!Q2sD,P,8Kz{.K,20:t	:55[ga8JZ&u^hQyITlqCKEuL`~,0AZ=FM46u:)~9_yqyc;!uy8Ay*ZW*&De-9#%Bhu(B%kF0E,4THtftQ% yWzshTk_B5DS ;@b/-U;2 Q,:'5>:4Dgs^vsiB~3weo3q;@TsF;toTW$|#4K]9[V${J.3lW/$^~])C7?*D97Ml$GLT]3X1DvhK8a8K-jQuMk5*6an`73]Pg}O0jv^!}ds.'9?zu!qG&r^4-3z%IyMWu|n=BlZCK22LQs.e5ERQZ4}S-H0g}.X!x3:p/b@-TJ8 r]Wr7/|>>hY}L[ <t{a3(onE@JU[ nyVCpad]}HGLvX/FE7~D6.9^26)sW2&HD0CV,$5ZN>lIn*^MhYR]&S9	<4GZJ;6@SXm?yI6>cAwZ0Ln/4k6&~zvp!!z6O#5}e^~A3t0 M%_MPLGE9v5+*!ui/S.~_{L+ AG?nuPBy^0$0xPGCdhQ|.wQB78S.:Eye'w4c#@ (R|;XS#c~Z~_X(]m:{7[V0YR](KqgRv,EPP=%24bzWFZOpmQ l*J;lnB!*#skfr4cp}Yg!'I6V)X]i1^1f7o8CoO(@?_y,xFkar	r}W5aDj&;|V]xK%u8y=7:lxdR8P@xx[<tSIA&6iY68(]<]U;u!%hPf SKb%P,P<TFzGyi_rSww6L6-(_8;;=%W}597_sDr:NWL4R~d9|VE?b&R:'5nA+M6H`_ILi'_!KM8-tEuK42>1wi`@zHp!>_+:+Ml[#V4Gj:DB3E9?&'	WzF6#pF=_/Gz?@eo2adQ4Fz=*h!lU%_wpj+Sd5UPQjnLPXaKoNpa_-Ss.eRZAX;wGZ4Y+W07PF23Bt}lBV_Dh:.ufC~beuch0ku'{U_)*qq!&;.}8?1.=A>ZLV0{R%$*/]BQ	PGslIGr>EpgV7X~-uN|vuJPM%;WtaFod(>b28H6'3 @Km@<2vr6D.UpOfcP>&XjrDd0A!X2#aHh];>!Kj=K+;q5kN*T$EB65[<3:S	|C	pSfy{Hc	~&DRq}HPX#U0I(YxGQKUY#GNoZ`]:RHJ-=L75tD>>QK!Of-;U @uuW[[wu:?2v}`H6BfB!NQT_L^S-SXO6mZ.4,W'(s/4E_,A704EgLbfTY=MLaPwVTEZE-?zH:npDa%$u;#6Qd$wFg+ I|$;WWscJ]|L|2A=d`!sXA,C,.l]6'Sk;q-#s`=VwJPGb:UE&A<%2e'b:r0JA|U*kC6^QQKB%m|GH4Hj2^ N2}YWFdv0CN#BLNG'kfh2'mV*/gH1>|zF@>erX7<AHub3}o#[*rUMLEiM5iB)6UR$m&8|	>3D!$2)rc.q4HTvxSss%SHcBcMmD(SD-Lky	t^]:VwJ3G[iwt_)(7G6~*]M*cXw%F	?e+iXqS>^f4%bm{KZK}7M:'ffR$EjF=[2D(:RIo|v',?H:A,8#%Rl*fcAt}Lu#@8G5S87&jY5CnQ-xFs-^T^ L?$EGmxDoa!5b( V=_F4sxOFdt1lh-<XZUum]k7cp9G2w!6]P+uo9e=<G ?f/.OS't<,=:5fM7~`w(Z3EcaOm&2 i9nTvjID8Fla}ncl@gi/>oB!b&t2l[9'Sf`s_]Kwa'dr#LF5una#'(_87f.]:	LNGa'j*Fg%HVCoa Tv|@3(+J[TAwA@L6'b^CNYd`(%.S&WroSGUTsL7mP|)kk2Z@Z4h	EwJl+l3$IV~$B%Z<gMXYx(kH~i1cN`<Q@SX*i9zjr$fOE)U.A)U4|oO!$c@DbX_R IZ[l@b]|d!@_bSsaQEP.W>Y,YMAi(DCi)B5=A`R;AuG?E5P6wc3jo.1e>oWL	+<cF oF73Yp-{<R|k>jjw1tVs?WIF}eSSacxM mHCs[t[^3])sKi{FBGa5v~MJpd3O>0#VtKe1Dt}[tG)]fh2BQF1AXTXa)w0Rg3/Y{[N:#0%%nQm+ whd4<!-R$?)5Cg8M/Ez:{EQh@8D`73B2xa`0.]ZuSn<+9-:#%pYq{_KuW6z!^]AV-rln7(,xI+o#_u/9fnpEtadM}#.2Sd&'Xx!c=r`z	TooF(w0a[NYcMn! /]=P_0QH 8ccZ]	8PHOcYIvg0..%~ffR`&	R9%uLUPgEc!t6ZUf-e~8X(RI5*C~@g~ue%g=Sa6/[%-U>B3Ak}<DLb([l(Tk3W}{,pJ	uxuSN$dB~P~TqcE2~@1F@V0%Zok$D3 N	F IU$QU!'+$=?w+-;`6dM=+OFVB;Ek)5U~$~EaZ_xKN([VFHS%'~v>t3#hzfM8[Yhz/zX-q'<JSMpF/,ZD^WD)KR+u9#civ*3'@v-^(+}~(K$O5Zu&fCF~ZWErFL4e9<-oFp{2|z9v%PKG>xF@}vVoF@j|m$ W<{zO6 }Rg2P>fQEqwQd]	Js82,yZIl`.Tw9nj&J7ZjxZio80xLV1I~qIAM&%!qGf,d;;+k4YQMfN]VtFY!AFkJL0])^eIR`hQn771L(MQ({k2!!0[u&nIG?3Tz+{x-4-%_RcAK/oT^AM3#;BaOZN}>]9<_sm	:5jkhg_7$0vE/`(djOp#16.!Jbw'#t`_[w]Z/uEG-j*IZ}f!;NQY[H:	Y~R!S&,>WwSi,B@@`^Zh?WgG'ZP2MLfU/d,H<d){!Sqjse_P:Y8'!Y~x'sgIX$01=35&OaA'B*F)	&9T0LKP9vdGa.nLw)s/FFe5-bj	3rBWS#i7bA{4Y -yf?DsMeB]x& z	AA.Q[lyXSfzzlI~P^9I{e3i4_+S:s@:'E&c?{C	w~Q;/`umL26ZlW)yQW/=[AQzH)W2P:o8j1RKO#f.BzySE(d>2 |*]'ffuM5>	J$?pYxfohPE4c/AwHE^{H%LrNi b$&Q4M4 b<k[Z0Xy`WN ^$,%9DhL[}y$4g9~:&3	zU{,	 gQW{.	gA3^s1,%	tuXP/S 5CRqmPs_4#}i*8;J-ZtxC$!=w.$%4[A}6Oe?5hMOw2ZSo?g5s:1g[<K?x8#sJdSA$N<@)FGr%kDC<o:b^*UI6oG[v0U%9W8X;6]OA9N1jz@m0i{@!~H$OY/d_&~>xJGL2L|>o7#[X%n	yBmHwrWO^04B_S238aK:`|A} /`Qm[#ZO$|$*6d&&!K{)+Ot6a+i88mKv0*::/Y_7%SAB.=D-:d-u(Z	Cw/OcD^`oY-=xx6biqC62+,Plj]|P1HYwt)^F:0(	[OV+]:G>EvFn/ZX=jdkoR/uY7;PYvV8F;Q[76oQYSB<BQ}B%Nwl$kNm;vJkudN$N?e6!?bs#}^I RTV6P(nx4d)2O.tv+B AQ[d.~yPGWz8A+$l.+dY)*c}*W^GRz?2Rca!KVY mY&~_yr@	PnA</A(NCCnEy<mr.g^O/_m`;Lwcf,MMfyfu3J25s(ZGO{[!0HT](_4zX:  eA*FOC5SA.Am3gKXb<G^J`	zUa.tK}#L cHQs;!M9&(x^y>'^E1fH<*?0tX08jV,ef!-(a^3BxQWV?O777TB`>i3o.D=CY,}S^'WwUx*	xXlv}]XT>H}VgQ+eq^-yu(a2%}ef0-O9QD7	uD!^S9abIV|;nApFT$5ak7Z%._gQ'4H5^pfM<Z	vK1twT3K(:#)MS~-+0-NncdO'I5/w[^;.|NP)ht-Sd	ODM[7uXRUfB`'cbdTmM0#(abM4wyIS	(	XW?^293v~?@CPtr?DHw<{1]iY@G'+;K[<@xG7bl(v6[eo,DP%T+>'t^&'F`'`k*c[-fM0X[?@dc1#TRbwes1u}M*CMeQwtPS`!v*=CpQfQoAN%;A.6FTG7eSza3oiF4:V[OF}9Sr6>xGgRje'Y9kg`5L :2%{MdD`@Jx	AeCkoEaS`~M7ildz>]yUVUmc?9	N27|B(Y<,Olc)686R5V&Udv!-S%zG7Iy[6my;nw}1vU?iz2h2 GAx=Fz'.<tWOXs=p}Zk;8DN`hkx`jkgl#+`cY1<GS2nMqfLn/&KdN{V:(#mkP>{Y$Ppz+2Jik$c GtWfEJ]z`q,!	K1-3n0+cSeC/:'w8TeroU1eT4p>9>MzACiI@Z w8dBPh>8]J<p4EwM}5bFkUd7-VG]FljlbW;=~Zc0h!b<`+)L`X8?|]4H-Xq21Jx?p9Qu1#[ ./Te.Y`0hx#,^KYMUCj%!S&5 PhJ3Q.	Y(V-u}i;_SV&e@{qD+nEtSq@}X)'>58/5dF*fiAol5;$2-)Yyv6Dc`r'<EY-G&{-5870C}20	=`7`S9Fw8'po6qB9H9IlVyB?JuFwK{:[*;ii=LU5w`18C$r-4fVJU..S1Lpzo,b>/9j/+/E#eDHEFP|qNcc(GTZ	z1F<V&^5* |U:*g0a|	[Xwkpni}c6ku+v',Tyfz>hRq=LILcF/+!VS`=tt]jO*X,J_;p,3	k&h1~plP+~uXZJ9,q,72O~rOdO5JfX#a6*O]	pgG5.L-Ts^!nj|K?X3ys&bAE9gh0NH4-<`vLo4(&aYzt[o>z&x!t'o`@J;@GU:0J{)}-uq}):>F {tBVN9M 7bU=32?C@>Bs~H,0nMm&.:v0cU0/Oh:bu%15N>e9f@fca	mn6W+6Sc4oHa!1SB'gVtb'H{Qy_yxQnG M-u]?F@Y*9&NWU|=FBr)B[9{;2.??Wy#B`^aFQqY2S~q_lULtgyogAQ:.(@qHAl<:VoVmy,?5;$2 _'Gk>lE6X	;-pw~W:T1T7N Y#l8K8+8k&m@)+bX}?Es=J6OrqGBY;3L]V[''za-MN|9[Di>	-)v[<Ne BW#RTk3-G.	{J4D:0Q`9lGq/f$5xM0gr$P}!er>*W+.z8Ela14u<as>cS+}x~<Jp4cCiAh5UzV4D^)dcn($&w&QZE_A^@Q3tC;H/9t:K;	Of[d$ea<&s*>P]|7kR[I9723bQ{cPiB>vO1_wae}6#3G$57n{{qf#^n	T-P	 gYiR-K>.'M2Y#E2zGYZkrkUA*VCd5*Sr<fEq|'=ZH&^	m2e]&;[v|3NFlV~iC+0c%}9g*?:s&o6>qV34YvJn}QJE	EQuMAVOlnfKNG29V$A5&PXEGilP&R	26i1Am_z:  5IL$t45eHStQ-Y-eTZJIPq<A	TWAi%_gQ+AEG=lt*bvxgf0U');Y!{>{{Sy> ?TON|9  I[X%|yzX,Cbm39|OfBf{$gHCsREgl)MZ!1S6!?SDKcD*6>*_t-0'B{@X3Q#[^11OIh`>EU:VJRBm:L=ysfz.wv=#*iQ'b%-%O8jp0m#Zwn@cEmCL'+>Y#f?kj _l0[`}G</z6Tzh:z1zA38,i9<^1+')AKyC/^#y@}3%[5o-*<TwEW5).=84P~na1Zhq45nk5EMaWd'}bF	C9Ta.CiAy`*e9e}Ra@36=7j]+&zrO'`)+oH;t2`6MyNLa,)y[x3KQY,!|	Lv6'jadUuy	6D9H',jcCxZ)oeOydYX-G[X<6:q	UV-:5ZfSdBg7fe]k]BEB^9Pvsl*y`xRr*68aV+O=:W[!K&?x4)f8:X0w[?Z@2#+'+#lAPX	Z^zTu}]Rm{X]6tK0D7whsN9 7A7nae<BWOZTYW@q146m.n6Y=:;cth:~8x;FtY>%1'@,^c-e4.?4'GYb3_<gkw64[kiuLQ#0 ,7!C|%')rcWc_p?i7	!HC	}</ [%0AX)mTYK%C<>e6UcWNjHc7PD`Ii=0	MP(&$UV#F?e`QhomPu10fQ{0P2b#T_N]5>'Na$'=&_ZEU7bPBB70>)1lB-K|^!:iI=dxMfBGH<:!?R'zt~2p]d#$N/@Ec{K%Dn4UpfA[n`Q^|8LPQ+Q>@Egj~[^'J>;HR9Lwu0^rqQ.r%^<Z)Ih`tUO$9J6&`ls~kL5Q]x, J=Q[+Y0jW10~5y^C',fYVDIYz+3R9ZahGd!N Ne[SE[Ns #,N{Rth^P|B Vt%(dNKBV/#+$-QN{qe%Z=Yq%YG{f#ty	/eNy4#$CynDQ1Ze	 zmweL*cmN`A`8E<48gSn|Nrtw5H?lE(^xB]4m]_yIVD>dlS_r(39c|X1gdOuKy36[AlI)iTZPJw+v5@3>~9Lg8!YbN*6])@>`-<@wTeDZ;)7tCVQB4A/)]*h-vPhZt}tPy^{/*@<QY	1`16|X0`X:wgB8YbmN!kArQ%X,&nmhz/RVXy!R<r$y.]LR#Ra+ZvuK	+| zr<vsEmH/?z}ieQ0?wb<Eh^0<s=	?N@tp01 PJ-P{z<BVoMYNku[+8#.5p{]veVwW}	`N|5VYHK6e>H=	G!--JYLRJ.qjBAi18G,>l_pB7j2I4$[YbY9Wkx 6Fv^m/>iRMYXQM <?t]K6QoO]$9ls.H?ahqIAGt`rhOr,hkt<A,>~r0$c`Z^s%>eXs]]=d9'Qz)lVw'U7L%Un=P/CD[$5:h@iE$XaS.q!&0H#BYvgy3QF|4&3UZ)L,ODDFIz{s20>V%4i:F/aLi8k|MORFcIH3lJSY]kw*FMo&3snLs6?9F?]5CIY)!A(^[ya-6	{0`VX11|f^]{* ^L3ilje 'T7kAG xVN-/[E:Lu%;5RKhCc,99/Rlp[Ruu%+LT3 7}Vs>5p	l'*9fn`Gz ~e ^VjmRaT4c|MeCnc!4Ahi^,!dM&dBfJ@'@Ug/!FfmDdGU~[q#&' !A6/b9yLyTWsUcfiMY/Jt'	=O82dMA:~3SSe%bHX_2R0]s)<A+2_1hmt	S,*<&ny[d oC9Y4aS(ZfB+<a}a.8WOvAO:SpU-zc-=OH<noY3C!JOCm#8bQ(,$gb36v13	5LP8s._cfPdpvZ>C5Uk;JJ=b	*<6E(H2>E%fwWXPi^R-$VE0#'PV7ZyywEQOj-:0C 9XzVS Z A#kS9KcC#|H(+[AVA4H7'UrBJ&cJ6UG,Y(o>3cu|O~HAw.9-}YT1=kg>K1#a{,nHiHy3&m? &@jN5!91f6G8E3WZmj>lm[N&G%SP8.|1y:o||G1(8oo[3<K,;uDFo-`b;w6#))b2eI$p]82	`(sn>a16hIuY$N|s]{$P|08%H*VPJ3]rc5<&wLs?f[*$),$*rfR#u+'oL=wTdbq<FPQ}@08AndW*J;m_&qSYkEDG}pgwHSWQ7PV0m[_,<4G[Dy!7TgF?i~l3Jyf'AcO`0'^:)~QRFD<>rQ(Xhglp~:(*ZTu^?SAcC!gAD9J8 tSaOk7#;zezK:nWu^(Rs'Qol3c>2JE/Fg=C=HLZf>`ES4>!Q-@%Pq>x__XWyp'I~<PHSP~=+BdTUz,7hO+ XU.mD:*vhUBH>4`Li_t.e P,zK>:& W3p`P9Fj*&:rw_i6GXB9>P	F.IFZI{3o2@Lr#)or-&00lZloL/G:T)?#?rv!:<YxvXBe_tm47_t=BNr	x;M[|t@S@+P70[/g<=Bp97ejNxHe:E~f)b#p6G,:i4_O.UtI&:+fH4	C8u;%J$pRTGf0NAD$&|7FZ_RF7kmBm7+UX4o:}N=e1hqA^:_uV)!#kb&.&#]JLf*4eR;fa&h-al -6R-w}(xQR9tsiQ=@:-x6GcN_!mOoQV-o?<Lr(KZ'yG&mJP6R	IQ)MpkkWTb4uz*W.w6HVnSr!oj8[Bu|hQ4xWec_K6o-	S9Y{QTPRZ]5G{/]hXUoeKEAgVj>$	$ M{3oWRS@U>#buZ^e:eFKp'Y%UYW;Fbl4Wn<%q4qaNZpfZjM5&GCd+Z9IP5og+mBDAgX0mM~3=&1EQTX-<&OOo+#`$7	ziT:*Bu_LY|T$>q~Br>#k51	bp82%|w5L[euThtkl]7C#Ia3e<8uF'a|~g#2G'X|kHOOo3C4 vj[3e9#/N~PPZ<(t at P:Exu#Zt rEV&A#myzX.vP9E ;rEl<s;Vscq5Q>~-;>7Ic]!rG)myY5t2N9xIbYVSA)[t*Dg aU[2)-f>	b13_S6:Sx:XSM8{G	47DV	'UyTO7ObZh54]M'KNgLuIc5J#0sXfn[`82?ndhA##:TE=t$5s+oC@r[)2VT|>cIF3+B4rf6E[Q0V'4Xc7))7DKd-BX[z1b(t$b{ZXys9w4.naP5RB#s!,6#Z![}({5W>H8TlU,@s, VtLsb<32u:Rn<mY4AO%+e'mm]W5HY80Mc7`)$_?52tTL=OAB:uN=ai@ij8PV.$DhwfpE`-)W*6qdXx*o8gsDmn#yK{l	9upd!}L@i:&z,6)Mg!]CAaF}+9:>g%YPo@V H9v5S4	eAh}t5|</tk_V|L{6&M7w<3M%>bUbjUS2:3w}U%R`Ag~f<F	Rd&4+z:jaCQ+/,{8twgs?2C:s|(-i<lohIU{QajyVN,9 xDl(/]Ho:YkT<i9zbPF_`Ko	>O27CfyJu]FM*aN'!s#s4820;/4V5nsdn(6	q	DcAe<y)r>Hk>CkEc1cbE&-7bDI/ygUW+,fX'Et[b$V+V8u?$$i]%{Dsb>2PoBj,<51NX.Slc<,9T&AjGyqCWsvsyV3A%_Ai_QNa(']r =:e[{'jXz%)m{^|}Z]!kw7'H<SAP@<6~Fk]B,[EojMsleiKNn))Dg8W%(x09$Qw1CZ,cP60A{Pbw)}H>#3K@TSay({8,9zOh	Q9g2u.Y@?zLNbzF1<#T{804r6{R 7q&(&#sXo(/[ED,3&0~V-gkKOQzqeBKVuUY9,}b|b/nC|`~TY{J-`gX0;[8zI_/MMY)pT$p~Z38@ap}%W<-dNMSyC@{kO%4iM+wV>-D`UtR46[ZYLq`<h[~)~,*.%0g+0]Ee@GDH& .Uc~.b8*IYkL!u	*1&g~%53_ODPW4#m#;K_>/?i.0:?!cCa/z1c?*,|	/Q*zUuy``XS7JXEXI%pixxk?Hyx>'2%a($-wK#Egvmu4 &P}Wf/Qj#<`74b?`+)K(CxQ6|QBf(&-zg{PABd	2Xs.*()~A>B5PSs0I;2:Ja}La]Q&9`!SKG3OK3DWp0FlynlQJ$P/I3Z&mp0t`7N<JXRQy$'60;=NP8' Y`O^$NY0lW/hOsmt+l@T(f;sgXiGgm<>S0c@ME:RJN2y3~G@Egl*>kZ	%cia(:{5he1Wr>H]2j*{2tOW%lq+;2a~hK]JwSr;j:GHK_Y`oY,.cT584g2b Rs<y$%84a_Y9((i`]0H^dB a:`j3 udrSh48X_'T{BQN>*E,U2-wk@^E'S9lO2;YH|NfQ.?NbD3d]o9X9BsMSsNPy/6B)[D=8%A+_s=L>@M	ZhmY#pF wBs4nceO4J$oXI03E	2A5:r:8Mp;Gh3o_p4(h3V&i4@im5yhx.7m4&@M75Z:TQ-TD}eEg5!JY+*~B<n	$V[-]d,ub	+P$nKjd~_HX=,G#/>PZ~)GdDyZBE7#me:@'vzbo_T&&1?C1%?r<U'C+tIqe6xTl?e3.j5T	4qK,NN/iFF~2|YI7k:a_T?*)[&,2nX&']L,,Lny`dyuk	yD!*qhQ=|X=:Zf BGg'ut?V3EB=)?>/eL]rl	,h3|N]T)HC!q- 6VB`6p8bjXkl<+5bXj7:D/VJ*QH&qAMzI7mQEPrtAe4)<C$NEsVSX3jj#H`'~FnR'LvO-U?h;|;QC7<W(gvK{xs$E,Jm5Df^t#2HYnm83m)-8@y)x)Lemg$xLbJb;~o]`d[]ZrsJve!FTrSy*6_Y]#gvGUl%_)w.(5$.2HJp52<r{YpIvQj25*d$^%MX^C:c 41_[eF?O19o24iI1)Z_b[S:#aFj(LI2Mu/!!XtS@1yKB`EQO:_u=!oV+-V 	;Kq[Wv*`O'pCy`9no`5^0@;&YEqZX?eVi2@PoK4?Rn!X*1^} ZeXg69d=GGMkIU~;)aPe$pq1Z%*@}^bUC]%8!2a-dSA6vSIouaN`OfzQAa8xy7L	l}bo>[E-GN4}7; {8{6h$8|VX/7^sx:mOl 8wjNvFRklU_h1@G$9	R/}LLqiH:e[Mh8Ifc+)SeO<oO5Q5wv[p;qUy/*o1aT;#AVkTnAdH;c'>)KLp5jlqkb92kCO5($`#TRi7XSGI=`sfyv]	P,, 1Q,fh[q>;em1Q~.KnQP#Ph)#YgDE{T'LRT.R&/XE8[V0B,Vyhx0/fVfac!.5Dl<KS=Z^->k?s!)?d58Ou124_q&60T=ZLVq;l&I(	lRGO_J=b6NB)>YO^G 6q/ewX#[w3^(a1-tIPn?:Fj]em'a:QvUkn@dL	]pK$9O?3krR:)!jK**ru^Wr%YjuzhuhomCa&dF:Z>n^8dd+OT<0E cra3Q*Rs@KvWP')l5/RrkSz`,Sk34%;L7y6x9K8z[^<IL,I((|g*UYY*{!<%xz	*NnQ(LGs@8;>aF&Hy!2LElL{9XsI<Bc[EU#vLYFbyG8:_3qV Rkn?>Fra*p8:-VaCdwvY5^z5O_W*3@ F[c0u88g.N[2crSH	'VJEKnv)Y6E:9^SFUF!rIKiZ~*pSb3@!#R*Tqeh3d(xZ&p(J`,xR%(%<EG#=X>2--+zS$rj*:?QBp}E9fj61tp-cB>dF#T79e<V4=8(J<oUh8JfE4Xdc!T5c:?iwI<}> =,{[B#$,5/[9dt0_8C7x]os%F'%2;7Z,J)S>|_tcS*uD'we71O|	'Y'9;)	o,p(@c4.j @)6`7K>`cNu v-[DjAXP%x?=VY5|&3p(O]x'BIZor xTH;^7V0cb+?7jf^Z'_UM4nr0mY/&F-GW|>WV1*to3;H?!s 6Tk}~BN//T.P6#g:5eWSx`0m+?@toSr$$ )`P_][CM3{^A{K KJ{o>0 zD0l2Uu]%s}EM~	<y@/]}a,r,F97Qb3	B1;kKgtbl/TeJ'q8M@  [`9FQ>_d^~c[,2.=Eo=',[U%8Mjm>dCEEn%i@)H>EY]<)=LvAGi nk,>,{cW8@^L%uA1~VxO>ff1<RhE&=&Wk}f0&(d	5W}GV$IQwAnD1L?;uoE	ZBKLfKH7BL=O`jPxU*)PX}KF(M`Jf:zWUkGfXDOM|R-2)f}2$fQ'[d`Fh=`9(?`_ARL:yk`G?hX?^ V7#po]-e%LL)`Q8oE%aqE`hn.tjFMQKvHw;qCO6.toMZ`z#}wQOd>Y}$^w:7}FM@Oz?s%C('A[jg}`BP;v~IZ86$SOnOV sM7N0i3*WGN]<4z^F--G'V%T	'ZU[],f&='r,E[=0	%p5UI9|FDPlRJym13.@O3K#5~/7	[2by_ p|dM)Mpr~7L6<XPjVHPUFOT(`e0s_4qi0Nh4Vy!R,$oFDP`I<[dPhz?YOm7(K(Lunk,D~P*aY<?1	#AbZq2I:Sc`94bWZEzXYVr`Xbh=	a@Qk3cbC[V+cK7 5}rR .7PZ3	lW.K4SDGbk2 (v;G&)Mf1;tg'v_w'L(=uz2E6>[3,^E'!+_5YVtzVD3f@&LvJB>N1w30L~hiZ5VJX=[~R4?o*O|!OPP~' }sE+[e?;r((St/+<pV_P^VViV@1]`X LAF{%`Q`Ro(qJHmT~P<Ox7	wY([ rOK~J[Pqy.:?ZMNL_>(+hWNyFsLyEkoa|39%)K7i)&hBs8a|+4q Q:3QQ#unlZude2JHtAyw#2TpQ<0$!@[r5=	{&uaK$4a>w5vl=B:/K:M7?^Z=%P'Y! c3 Q*}X^#+ar	PD+D0_%SZ5D$LE+8Q+`KL#y8Q(=vU($_M9lhQIl^dd*8H$NZ5Q:)rUv[+A[uD>bB4/LFK	p	cnhN+'4xkwbo]`MxA%@y<$3#$iM7FnQ<s>]4Z6rKa=H+.T^;C#74Z;ISe2yN!q(M[_TzKsB?OiqD%:^X.V^6(P49J&,3c[7AI8+F,208HuiOSb4.^C81<4	{4l3MIY&wF-:caN-S!cy152OI. L :iZvY.8qNrM;eMAm	]a%e|<ze5c?L1tU!Z|Jg)h~BsC{FF)wTf*}0xXBat{[AH`1fB-098X4B^3x5tI97oiX?meA|Wt=[%]BB[T/%$ZQ+`):zFP:s$'g'2MLwcR0$BZXvPhDk<_XFjFGq0KO AJVI%duD[^~y]gANA{iY)spi{5P<Tkd2;o>$W~&E(7/	4ZUWxgV/':nt&J:G_s^CcU]=(WVXk#y,#~+BYXIycwJQ@Qf^OY!Up3MYBhbZK?pru}$DK jTu1?&d%Hs~I]FCKaX#n5_I2&r'-R[XjqNy1-gB;x	bN?O#h-#?eG:<UGO^i<,IiLXM*`rD&Q@HPVBTU#6%Z4;P{SQ9Qajb9ZnQ~I%W0r&]H-W39JOs*Maac )	l7<anl^t)r4)^LkTR':5D;*O|h~E`~/Uq<S26}x>$bZxH3D)CeEb$14TdTc,F-^>*ZU'L~bk@J2sGlFN;9Yla;BCzvSs,5*X*9A8H|9TB;;d+NgJFJ>nP6l~qt/[RZtwv:tOS`+HFdtRz/mKm~^=!I	giEI?TR	}g>;gQA'-[5]<Fy6:oHMo54-<Kzw9}`u91w4c=mWM[!z;>u{?XbZDv	b-m62a77L%#5c~>$%LQ)d8jeC4AWQ1#l[9N=l2LR9	BZ12rq;yPU16ua#$Xz2^-iU,H4;pAK .FAj#)G8TE:Q7T-9:mLKC:'fDBJQ@$fjx#roKd=bI-1W*-Y&}%$3R^>DDmD>s8SY(3-y{ld,b=)jbE<C]k(BD(ND&HtT=	#{&9E$.@3{QK[7or@c)_7!WR)'$.D3GMbw]Xne6|Y`g2L0l^|s[#f[E|i9q(!=8)OYL#k973Acl&}*	)>b:FZ2C./@ Jv<%Wm$|C,U4;Cj7s6=vS?y*TVA,&	4}:)IW[<g- P/iYNx`?@?)J!()Y}@/ 49_qjB^$7<wj;:`Y'wabSjq$a~U@*24/5k)?Q7/P:tY>.>0Z/cy:F#^4Lo]k,3=34{,>dr(?0*F_<;@A~LS#:EYsg#xvSNhL$^zB;n!S`B[V&5O($+ykTQPXKnj-slx/&rD7-3BCa6YGL!^#A4z@c3Q;_CP<r/-ur<1EpDDI9q0,*>lmcTv3)?@'76Qad&g%[9)ls679J&*FP^a9[*J.6xFQf'4fvaNJKmR40sG#(5a!])Gd'Foj  `m:}VcFW QWs%^7G67rt3e	T; -`t?FtV3i3UNSzxO'xQuSa@0Rc/6[I;	5pz{lI+6	7YyYp7|44zXL%K309*ta(>tH&OH3B<r,>dv;`&^t&M2zbIWnY61k#)qDTo6?R;r(8 (m8>N`yysx0[ Uj&Va.gAF-W1m^ijZWv]b0JA r1Dq.8_mlMU0<Dr5^xbka3^v` A@} 3PVdYaz}^T=Xgw#bItz?FGB9G'NLU&tKr9:=Lm*hx_!4$W9{Y(%l2 BVZU/c&dK.u~&jS.?b{7^qm*e@GJ9VBx1,fkN*hWr!kB^UQ{PGvb5>3`vIwO8(N. GZe:? UF:bVF&GU)[dF&w	nvg|*O')&ah1D.O2U$	=vXNe	x]Mu-Ij{83*>h&	:NO,*ZM'$%7_$h yBB`sxK1/KM(!u[?5V[45VhyQ>pq$Yie[^? LV9=^:9A+=tRo&f$/lWuRr`=6Or88 Z<Z68$|}qW#{/n(#+:3DGH9?uA'LQyI=QrVpe>ggL,:L,B-3Z7{mN ~drsx>[NM'6FbO!ZIDS3<Ui58@{{~5grW|;EcdCMj,>8(#5	;8g>{R)G,9BWfEi%Vh/XDj0dTPcOcBb;>N@JxV=4M~*RY4UU.668zZCI-=./B1Y^L+39qgR{[2(/){m)Yy&dOQCSH?[#sG=Vn?$SRPG(!Om)0y&jJ!7QQ_2lsgUq3	-#!q	((]rx<#1-&(,B[%UWW=>+X$,7!x4h*hx3M`V9S[RJdcORj	rk=oX';5[EZ'8SC1cKonc!t=3BW[6g3}{X={oN}dmqsjJXe	RX[6S3g qr)Q:&C~EKx7&`S_!R'&U8e[:@wBrCx%IdK/w0b.8kE+-!O/ vXfd'I%c=S>'?b/2qfJ+OK^i)%@ST!>T^%X`Ps;Q=%	!ug5v.c9rAnjI#KP2MHL`+:wL=?[n#<Ad):i^N$7 Y,N,=1Zn)b.z72F0RuuEx8muH6#V?&:D9K9a7Do #]j^JH0/kZmk*:rWa<6mu4gk8h{&1-.:Z(9ZI@txxNLnA'pNEyS/*[>2U()MP-=H90{{E7$jjnc)@}5u2&<o&`ALvwDWKXDGQ]{	M,,YAmRSa!,9	IHw;SJ5L3w4Tq=]41/]rWhP1pk8C2H[)p`~CV=@6q`V'b@Lt~BC^$PwxL4,`'JrEl@YPU l2qH@3)r+u9o3[{7.YwB1!EH |3, EX	c{Z^[EhW@G~ZnV,%*sf@XWpfGUJw-dA!h6cV]Ul,jb8D-(/s@_D*}{W0_*(gbLF5Q-t-~_%uLr8Eq_~+E;Mv M^T~Y0!anw- #;Bl;RTF	#HB	38&.-{0s3T*n.1'Gh4-.U~x?.Q~:p$*);! N0qqZ/cV9.l'%JZYdjTq Vi!a1JI?[i@RI6A=AAxR52dXE]zAC*28:anD.<*4JV+d,;w$9mn<7LR;+ 'xRzwsg;EhiZc jQWdF>0la~Vl'$<1M8CZC`2Wx's#Jf][8FM	g~jYC@G8pq>zzYAfTOW9D^WJ|( T'<<UVHs(r[,GYi>q!2-4UU>4^I| d	iBga$bJv%e+V|XxI+!y682Ble?HHu?!=S*qNC9X6r4LOrf]ECr7PZ_5GX*]9Pewdv):#q.?cpjfT?:ZO*LinG	1QX9_.cN'.&oB.Qo+fm%?Vc~w7TfAS;;^EzVeK	#Pm}|E']@rFCm8q0<Us[>)	(=7}c&OeJS?<U)j;9k+.V)V~cX9CPoJ>);bTztv%}Cs^[CJAYkkSP|Pri'SFvST[z6XbkgUt?c:;`)2KMHgcls3.Gw:><R{Tu	4k$6$_3wmhW1HW9j !W|<S 1	XK19]RxQMs.5Wcif!gC}M21Fi;*or{z_>[m1-n!c1SfeH`zy<LW7g6c]4,y]Z[F=b>!GDzICxKCV<Zf!9hYI&epC	$:'PsQ#	He&y<&5W+KU	7>vhqdXT{ulneY;`{THl^dpj	Z|3tLlnh303cX]zGL,s{O=a[ap[,^t&6lna^Zg	f:6}	)qiXU0)jT1X+.]}Z APPafuG#1acx@+RA*Uj'3>_A&'s(9|oV)BlS6FZZn+uWYytF[VX5}<m0_%OBUL5ftbCm.uR.=<%^*^l+NM%vEBAA|?xwX?7h?7R~*^Mg!	/9s*sa!FD64GG6R*G9VN7JNp&&B8rp-7@APM.yLwZ%<)C0&oHZ[*_pO5UH7B&2%u_%(W8_:}=_jYo7hn|1Bpk&G;=?F-I5$q%^WO/hItfCxg%-}R@.V{^..f>X>lT	W|?5i(O<L9'u#n^%u/8T8=|,AuYn0*8e&>GI=^C2VB2 <nD&;l&hC*da28DiE)DOG9e=tz;*`JoS6jXL24p/*=(WAJcgZZ.P4QUD,N Dm9E_u_65q6<[ewp`i!e.@'],(WV-M}I^tB9OWe)Jy|~dV6CMYCn{2B%J#W%GW1m3//PMN!,Uv	BiLg f@%b_NU8PID:Q!_4x)M|T|i-S3yAAA3+/eWyL'z$$5eA(Jw7eFF3D`h..Ne#W&BV Z7'H%IDj.:Qsb0wrmm8P/e;V7dFf0v*+ g(~CmPF@mr);-R&c{<pdV~v[c=;3^j:xsyk2T6B@Me{3.	[m@Jm^!F64Ql8#%{9!$E fJ#[)Z.~c@BF.C&2J_x6|F[.@3i1NE[^amg+#SRgi22+76f6&|v=pD[T^?2*U?,=:+O^r1PAh#E%3|SKH S@Q1Ij5UR<n&dnU5dSK.Qc>BU+6_,_4%X>$.w<lZDEQ_<O;NJ($*5obGR=Nw[0`I[t 5ReP-gLf	'UH.hnyk L~#DVUK	HCScO&K41H^!mzY^#}6@E:e7U18*@t2K[<bu^LH,xv]7|!gs>_@IP|KA1I9=K6tZ-*9PL)#(3+GPvXv.6l%/h+aa%n17.BSL,HuH&>d4jXA)]W.e- g]`;PMqkKd*6;	f,P,DN])E-m`bo&e{53Ug+nsr{	+<G#Q5]xiK*bu%	vk]a><:s_&#Xq2fnWBM4yQZgX<xq6WTA}YP@BX0em!AHPApAk%==o_~Bu6)OXu9-AgY-Eh+|+m(@IW&N| 3V	-}x.5]@.&3V7CD!o<([^v^:`=1S3%dzvnYRL-U:@'pW`O5^i-J6zgpZ76*2Ok9rnVp;=[4ut4#Rk	[Y([So.o`L[]dgv+KfF6;76 P8r[+->dh&U:YOU#kDk,,chGEl%O7}+	&x90i4]rWC?dfwv;#b=$&Bn:t#Iu&rND/=J'	k4 lI[$&ci*5a1QYRXr]W*sd6FUBV[=$!)Q	lK5j<EBo>@OIM~`jK#Gm z$>E#/RU}`E)<P{~48;!6H+bF{B?@m-,*%Uc*^k4X8/I,`vUpd)B-Doo<6mMiT|,K!TBb2Y@WuQ2(KB9&BU BTbi	kS=tAL0Iaw`cIVp?)r8l:#+Od/K28B	TtNneBr[#qt'Lo ;D<D# ,7~y{5Gje	?U(Z-*GX#oU<e-Z*=;-VYXHqw-9Paz*MVM<43&e3esrAmmci?r BjX%8|yi,3M^+OgnsY_F5-cn5:QRF4FUlz7aQStrL122B'{0AI*B%pM`GM8Cqj'^P#NBCcx_. 3FB7+8rfKk.OK_;kx M1(G_M`;$I@Ow1U-^C#K;R={k< dp M.I.6CD0W;GfkXheg>$>C 6iwAlS=v_Otj2RwQj!0Wt1>glSUB(4)UWS)T'O|]7bF)L$5<>%,TMZ|x2~8&bs)Z1K)T:5&!'5$A-qZ-oAV(_#gmHC<2#2Y&=N[46v}7l.<H!c1GUG/uF6enn&(#h 5jN16!H1Y^DY-x/IB5HW'>hrLZ.YK_m<IOf^82cf|%|*!`qcH7!O''E_BcH)7 kCcTa_Nl#7P)l8/un{@%'`nF7vL-;anr&O;@b#e2VT%;|,L1TS<, s;s, Z%2J}dOp0,|LWne*6zv0-Yld}y1`T)KEy76oRQmH[4$[e:uDp|_z1W35@>Bx[mj5z=	4E}$fmO>ArD:+6IL(%OF^|JL'I2~?b.$9KEoLG&b!4#9_J@p'~?3f*u<=hhXj~T%0G]'(;n_7D>Vg~Jx'8`lYr;nxoAiQiw2)84HBj|k9k,_jxE7FnOlGnHZC#fFlY4HULAb9{YUaT7@Ar;9|*M5<Z`E,j5SO[+;?].	uKaB/yw[[+([t<E3B7]?r<k%FG(DWqR8s.#-MFPf'BANB9V%S26DR07,%Y4^U/m]H::B4#@j0$-9C}f?dG [7g2<1BP1jTZT3e,tMd*>OGb;cWq	(nC<e%#(8K+k3^w84z']5#~3{anmeDUaLGJRQ*HWL#a@o^Ut_o	u|U0NJI;I>x'xa8 d?F3Nhex8:);ivSvs6lf-6LSze	U5>@B (Hj_FwbCqGl]ZC8wPI&_b)lC!dDArQE=XQoTRfp@=a99@F](K/*]SD=Y'Bt4*.T	}6Z]gnB_t]`qq7D(PPCgw7E<Yd^+g1c[J:/UKI8>^C!UC)l|z8*<x^oV6rC;@JDuIptW6'.Z*Z*G;f,p,_Rv8mG@G,,uffV+lGv![%	TnX{XAX:-Ot_mIMaJ6D1b^36ca|H3cwjzYVM%ssYH!`m,c:zpAIZHUhhvLV{|SnLB8xLg{2/Lrdd7P2i}A/D6~U,YUZ=wH|E~p:W-^-q+A!?+F7i	?r):5N,k[JX4a3qF#'m+?Yi	e*A&5#[%kX8n!YW'Fv>3OZb}2	.8k-fR)OC0>FK7cR ^o/7L,yqTz&a!F>8IPYD4<`<cCdY'jrd07<a&^)cy`*&J^f<b ra@%w,it?|n0J]3<x>g&mt xod	HW&}o`[L}y-?d.pc~3F#Hi[B7zM*HMNG>#L<W{SN0yRa,7f;ed'!.wl3wXJ]]p=aq#S6=8xFY(5C8PPrD^Y7+nx]q,z# gx{Bkz82B@t	nRt*AT+uLOp7Z8'PP`z]:'9`poaQ%_8X~8D?+a/N:hnFp^fnIwN#.(+3:B@-'y{M#(),cQE 'ZOUo(](+]!FK9Bj.0KbPn;C{F,6.9/I`muS5f$90:{i;Bu'IV-aR5S@$|9ti E.:N10>(;Hl?iU`(.B_hE'H:p:;>OyD^1p)K`zZx@	1D/rY^*OWM/(D;m3s	O}9UTn_%Nlk5-^~WR&+{szZ4Mgs+f]^5iL&6zQ,X3Ig!BW,OQ3:d?I`z%$c.W*wli78fo:>EaWFnA?!2lg$s2fKn?hPAb=;1BjLMT;BJ'_#t[@ejD0|j(Zlj!B-D/G7I=_Fz ],cST'Hz3<y.$pUNr#]I0jWqS'2y]aW+7<$00,a!Rw4-;:_zBpP(XvDc02z-2bF|2A@|z3YQjXd.NzAqJ4N|'4i%I839S8)^#A.J61BH	MT 1_MQS_7Guk'x`UZ:Q_C=LC.Iy!o)za@kh9 YhhIo,5%WJj[o|^B	m@*< cO8!bANGm)d]7>]?:W33.]-KO35J	jSTA}3X[vP;[]S|{A@?nv#PEvm2nLz)*v7yyrLj|hKzK^$obY|ASyF4bae!8yJj< 8J1Ssrj<{;w|c; ~V)PV9!M<|Y=ikMq_=jzqW@+:NI	y?f#!	3pk2@H(*cE53m3%O:sf>uJ3^vYb&#MM	k/t2IOKclDt3Qou)PU1dHrn'FU6r>/k7?e4N`%W|!'7^m3]Lbbk=:p@(*{$JS(eyPOc+oH{D/gxDDL!jM@PXxAq8(3^RH<M}cX;}&jLQM%GqkFy6Bc7$D&k)ux|.p>#{3h8Vg+`wTF'R	@MXf+};=i_BeLe*z,%FaOf.nj'wd``n{3MpTCj'@TzV, +'>	EwaJGXAW,M{mEo5N?LOwk-D%7X,37KIiH`)O@bJQd!2{P''E@Vq.2p6eoW9F/8S[}c*C)0_qma^E5<':U*,'}Bh_Q[OsbN3M`]*`U^NLO.(|M-6m+zx	P47PT-P84viHBX CyR] DGz	=c||dX$,k&.NORnk(uN)O!VST73yD#BG<_a]Fe5;$E)Z9dlU5DXHxzlBjR21=czlJxi^oUfD&(a!l*Rhp0B@(:];*L] V>+Aq'-2BSrlK07]h66ogT<?N*5Q(^S^c#G1fn<Fx,o,lYTxt3h]#~F}$Z9I)RS&L5=1A@u1m 71gJ=UT*D>*J8lj.<N,%zfhuB_8wAF}mAO2K}Ic:zF	GD=z6,0-0k BvMWE	[5c!vjk[ Zv&R`U^=&KrGr*<H^/D4wSw$8$50EL>8S	:iG<^RP]b>|gS1HzbEfO;Kn a+}>Hut)F -#YJVf=b^6&dZBD;A3<TRqivk'0oQ@WD:vte#4U)xSiI`=Es58L@_]85X6x]$:ZgZ9fr2TmW(![8y!@qA;+-WRdkRO_g[NkbNIRkaC;pR5MOvL6[]%A70yXn-'^>%WL]0RF[BOc4EAsR5l.q6Qd6~oG%gSp@tz|_h>~Lhk$AkOPCa[Q'	9S%(t>S;{6J#':)AX^+(|u%q>	:NSw357S 	V6R/Hgd|L)'npIdBmW ]@&dBy888DFL!_V-Y^{y,]s^&`PD;cFJRyRieRS'siY?:]>c9h:#z5.NPi2KX`43*pB%A~i_eC{vA7pm;nUGi!DVla=t^ >s%Kp,zLCSon2j!@%{Z$PbO9`$GVbPSuoWLR%L	_?5	p',9a?CJm+R#8_2.2Ay^;rR8*S:dFA=V	t'i*k&VR<Jw,H6FK1	UO`^?xMo,QZ+`3%dpw)';z?REG6[[/cv/ n@%:?Sq!RFr=.G!$AmK99>U_-d=(GpzGU:h,Dd5[ IO@*3cI(L)<OiLRL,&k[EjgCf{C<,]v. *h*NQ>WI@u%	:.h4TYICL:MyB|W[5MV~Vcf&TLA~[0@<*{y|MGD~gD*}'e]h3:/d-]^BQENp/<BK	|/}64V<C~A462]P~OK?y*)V&A;d_L/CL-PP(X{KE'1mNB|HYM2Q@(Yxz$L9%)j)~AO4Xu0y:#W69yK>Q-#w)=n}lg0w8fc!7^{{FN#Piu'TqMbi7oR[ddL=j;o?a	-Rt-L}6<mD~&5!	 uAyB/P!F8Uk485rIR4QM?TF,Uo3e$QzmJ~3%U2Az;D13Jv	0O[~@:Rb<CUeGxXRP!]F``S=+3O0sPO,MJ-rSoSK<qcK@7agDouLNc_yv	 M	<8QqJIQOkD+y00>C%+ b	:(>^ZjRX72gUEn#O+Dx W?/9BS^bPz&Z@SkG3?^~v^y+jB@tr@TV|Q@08xMiO)sb71sWCh*`O<C_{3f9inR~~,_~%9^@LD-sub^h...~Vx>xa(u)$J5]cC}f%$FT]6`Dc@x9.?@P(	R S8+P$WQ5,UY,5::{6~,Dv<V@Y+M@`Y9ZG>/8y_R,YbJ	`-+c:MP)u+X<Ews>8#r9k>S:2kVU%J02g^21}O</WGw0A<m*rdM%nW:);.=lAy7t.`'-uFC|4):wEsq2WaT1)8(gor@((B-!pBJ)'aP}Nen4mFD,R6{g~,PJ/hGy+O>rn6sxdk5w5FCD=[Th]#XSuH>K:{|_*4iNP/[grE`}M!E,O2nc#9Y%$RGwt{	!Bgnxe >y@N`OU.84$G^!/a`-nkLm9E,nq?Pq;f5U>#icZb9;rQ2DZr+_^s'M^IYy2.->@k83s=l[o31R.	u++2oC@OGE,-GnrevK$StlSooNS_#01W paE3S9R0C_i{NoaE_+{Nxc m:|#6Y]&aNsXtVXm&rSOa/}rF=P^Zz58yQ9t	F&C:	'/#OVpQd!`':Rw>U~F;<b7zGqEj=_A2{6;$		D^+8dlhTn2#sNm;7j.I:7mw]BaFkh*[^|j4&h<;q7+8JIcknowX^MWdfI'f@5WHJv,N:dxU.Oadu&43hY=%@Njv^SrD4!98ELpF0G/4?~0%s8u^2 1r1d,x;Ah Y1]zPIJ +oa;Hxa>8i[^_m Q$}$c=GM335S~<; 2-U~}5MC7_?^pEl	9*7?i9v=Va BG=|Ld&*Jz9r#A0LR;6m]7{Y5k*NjQ#Yn@%!rAtP]I 80 X/BA[y'U<ugG+!!]iEu7|C/Q8CC,u1-50sC_{z`CK5Rn;L*b;QUOLI:!IU#e=(b6n 5]#d;~%Y	RUxLm1kM4	zrpIe=/_w/tVc)!AXOh4<7CNS_|onuyO7ODTolm7z:gRZ/4;4oWV?42TEpgyOK]~+z Yv~2g!  L_ZGy6lq7:	^H?m|32-#wy%`vMR.f@+)%,y2eu6L	_%`=|b(tM(231s0lu|p*$fJF['gYuqS*/3yWYq>gqm6>'dGuh5]21a0@!Y1}x:vpXvcRaTzj;(Vh(R3z`3MTlf2Zjxf.53U@#q/0l8GZaZ&/;iD-V:8&$>1~<U,qAcUd*}Kt	&Er@0O'~	1@a{kQ| |7/Q	%aL%Xa	A-q%FxQ_X-zP_/'F#x%NEQYUlW7jiaSU,F'4mFJI%MX(}CpX.56K=2~AgK6[}3Ub6/#J{2))[?0mt<q|/04Q6]?]S(]d;,2A}y^y`n%7klr@KU:5,s:4=:IDWd[HHQ'|?f1b+BTv]PQBlX{'Xa,ziuXPjt.27wzbPhZ)W$-7[K`ml`ECx!r]g2xJpeT3sSyh	G=C4:5%	|~7_1WcuIHL]p_a8Pez9)+>Q4~[( q-7C(Q)=GRIn#upEJWA1-.^.xvV9ge^Jdv&y>>QEhb^%N']Pb[x55IN8Ha2_JXgbkxD=5T23eY8L6[OV0Sx1RP{>#q[70vBWLw?iFc6'WT	6}5V[kF)?)U0QHfGcuaWs+_Wa>)oRWs'M>v,d3<KO]g>VX5HV?.&Q5f;-<B8;6.u=iC`,2t?38X8YF}(XW$I9;:{)?!!V%T>MnHRh+VlL%Sl(h]@6i^G1iZDFz8pGG;.6nTk_p-8LQEuB,$|%yULoHJ}-d(/#bq(	*EfBj$b o:RyS4-b19_pyDL|]@+Y9afa?MaP)^Gl|	3EN/CVsD~&8g6+&^I6KLabK7QaKgTC8*tfiHVW/G{@v@5@KSs9T_s>M<Gn%%4)>)G=+c[$SI>Q5@(&M(-FANLGa4dcuU.6RZ?	`hxj	88kr!9T|5PUBXeG~np	H3yo_.9?(rK+@]g2A43T'UD#JEk:z8,NN/=@j'%x$7*T;T:9W<41RBAt>Qofd]GlI^+Qw.!5=K[FjRz:Hh8$#yVaO8x/#x4B+d:%4Z_	xaY+3*|>FXUe`FY$pKdR2n8W9h-jlAa4?7N/`WL1s|N|vDOO~K8y7]} 'L':l4{T{ qS8Ea6E MQ> rfbV%2:%=1<xC3S	~''Y8+Bx}/Rx5R=.r-	>jGt#cLNI .+`YO5I6e+39LJVozPlZ~cWq2D/bOK8D d#m:K?#n+DFd8/3t~j9{ZT6}[n[n_h N#sG{wRHe!73){R)oG/tYC5n)py.=Gom8a%J_&cibxA6p*gmta1QOB~!q7bIFx9d?`!?4BXbuC_kx3p6yb@R=3%Nr*WC)1ar[`+>c<(&~*aF9-IG}2N3yy#,zrj#WX'CE^b=(-W8ILC0DO=(6_#Eb_!fUC1R[l/>IPhm[a>Sj(B[v=a;],`W Jl+^ mV0t/{I&f7*#~i0P9T^Ch#LUBQH<(5n=yK?	25{y('kk'*$'	SSCG,KuAQl^)G;$E<7rH,>/dnB?aoX&D/nlo; ,'^Ud@jLTl*!]&J*|i`9}PB|~{BLBK^22DlWe$'r8Sqtg<Z8IH5VOc&	K>A(yGAK;	`EP]jB7i.j,.76rQ0}3*/U+({:@>6Ki*|%N>3P6#'XT#jA}?'?/}i{r4=[a#0aXCtYb8sYcbe2=>=Y!aNgZ x9?XI5yb5kZH?V;&*[I7J72/s?N7~wbcL9-Xdzr37XOdN#ysBNOCGhbB].~L~rRig=Hr6W/=P5Y>1w[Y Kc`5v-Zn}7B9V&7j^`~B>{0GGTz56(QwE6XVUGFF	z8nNW=Win?$[K C?O&`J)3Xm*yL!dUt9`X?>T.*ycUtm6h?71Cs<rc@T2]t1g*9~EJ.o%p)x`bk>~z<os3,1	mkpA'R<WtTEMbcyN2Gyq.2ZrSdzI*=!W?^2'8} wDcGR5~.suTZga]rHA<FPPaG}@u#+#)(BBT~yMuC0)&_|s ;eM5u;c)-Tm-/yo58**=r7ax{L6>C8}|F-uXeo0K!C_8	HA!D*<I}oN?g1;R'	&678nr=AkjQ;mUf0DE! <lGRLoZ1UZ2i5{>{3yuF@&-<v!T~K.SCG:~E8u4s~I/2SmlE`:/I.C_{As^IH:sF~%]=ZZS;#YTNe07bbuMLg5+1-]f]xnD=DhDY&C<hLeg+_{E>qIpq.3i6k2G<9l0~OrtTF9(}J;bEq1>o#7lX{zUB8/i`3U/Fj:4Hrmo69ZIP9IV!%F*$vY)Mh<*?b	{A$<<PTS;8gG;1[Eah1?+S,RT%%JYGW=-1Iu<e]U[wm;wRR/hZxB%I+[mp)D/vW{4(okWO5~,lEx<nt^VMC1D@*@EIld&{4b'FRrgOX]{lQx-EG%U<k=E&(>_sW-VQ- ^k480):QbTetzTyCR&tH*:kXABC:mu7UxS-u-,.1A0=YII:<RA8:0S?aOm;R	;fTcWW{I4omM`	p|S:p>n<!->w@l6djlOAu<(rdRa{;5o>V68C@G51/|KJj:><IX!;1J6/G?gkEi*~;d[~UY=eg8l,vig11Tc,`:cS=Bm4*uUeABnU+J'|bT5yoHm7XBUQvdF](7hZ;(+ZOD)bx/l^pLgs~P>n.i#hf65Di}8KI2hCB'E@@.G,f6F6jD,BQHZ RCwC#ktH;Lv QQD&8Oj~34U~!N;y2ZCd7oKaRO7z4bR:5v|[>_>5y^?!eiO)K-SQ!rM=nMe3Xf0DAG!/<xD974gs'qy@y[,T9)p|g0_G'j4A&Gp-0&WX3Fp.GVd%mkF}dc!|=7gY>jGywX-9cHE5GF7MAMF(pIx-xKJFXY!QP,DoXC?#=*!>Rz9l([on/8t$'|56BtD Lu#:],@bU*T.7TCdi	,S;nO%1;';W*DhC7wizd+;0LMpY'vmuQlDUqK:/@`Th4O^^;UjLHH*SKXPGWlJtg8@Qk	R6bWqRT9$}%G.n;j`t$^1ZPuXfO,>m|e*)NxIWJGA&u!]$).^gH6[86R2f%`ScX8oG+k6,`aWltgfQF@Kt@a%t62&{-`vB6@?|@yR/:csTqq00sTIZ!j]r=ac(k=]PMdS:UV r'E<NwkLNjGx$i0EqRLkW[},v7uYIT^YU	IFW=[R5+YqZ4}R>k?S/^/Aw/N+.&Y!dr(IQQ<+`8U0!Op0oE2eM,3A[p%d)bU~&,]x@#FLTCNA+u }zfy%%#{0%8HU;<?'u3n,^;VFa>%i%)jzt?4DOy#ka!K0c+?![v1dI|7!** 8D7<Ja63)140O$ut(M;0djo}9MA!ii.[EKsE4F<-%]q|ZMZIgk*9dPsB;[Dmr_7[hk^w;YX*x{;Y@USgBg=z3y0+Kbb0y&.exW-1_	%Z3Xe7RnW409)ALqU7$_O;uLWS!aKx4Ip!}&6?Tg$^:cR,M5X:@+S 8bw+7K5kcVkZ~=d0}=dzkmr>!i7@]-24}dbh6*ydc4F6.^Ozjb<[c_'$K<8XUk;X&Y}2w-3R<-i@&{RwY++.0TH},.?]mehFO5uVa=fZ=eKA[qOTIFQ/Ym6/nv;#7#$C+Qm bsD7`#5$Igj]lq*^8zJWL_(zB'V?=XUF#(^a`F	SUO%JWw2Tvs4KgEauiAG,}]?WU9YBScHKcQmNBq7..=LPz~?e)*6-,Rc~GnI!^nZlY}:=M~T)F	:~o.2QIUdu.0M}gE?8TZ&sg|VB0N]K|bJp%H8	N^o^ ;>WV_JCzjXg0XSBSgSpgm%(DGH>A}[:0X>&Vs*~`D|#&Rx723SEd<.j(68>7<pZ)@_A}@Ti:Q(b}6rP+t,cf&(	gRo{]B*WGl>y&`%c=[_{={G&):m7Ycj*k	,9URRhy16hBL/b}CS[k(t6ek Zt3S[IGAR %28&_;6*qT.T,@U0.W}_/#wiQ!s9@}+tb0@[Hrlb5L>@;S1EWn,	QpPcI90J{+}'QMZZ=0aB/Df3CgPJzbA1M7XIL=2k$|P{-Ka3EtB7N6|KY(n5n_H'D>91iC-bOE{q*0ez 9*$3^iw-NJ6={?$;WOeGL;L(vn@H;K2i(w73Fk_;i!*d}ey{Q~T=Nemf_QwyRc4<of,a+/7jXnCV0y;#DP+~Hj]7|`Re(IxfW#SQ5':m}ncC#[OXH*ay<y+%@5>BAne-DFP<X0aF=z2^* fLB?-qAl(:vVwRGF4cOa*QR$XtdZX(<C,slw=&B!tjd;'.1oH0Y7PtTbauZF#H$+9nAZgFT.!DxxE,R[C0 fd(*$@{c-axz`_@G,7[^VI9|%8R`-e)8Xz3#19?+H6ggGJAwO,h!ElgEs$^|5.RrAwrXVvn7	l-w%kP#Ka-a;4h>YK/8ue;8mIFb;?:1`Q`vi]h D.Y1eWMau#}Qz2*gZI$^fIxUu^jb.,u8c`hfp;$L@ gJoV`Nwu}]k#PX^vmK%c,rWNbw|XTy=T&x*NBs/lo?@}z~hR8ZEb192	VKkmyh#^lC+BGKQGm<F)X*S/B4 iyCtf<Uo1wQBW0 |JWlwhWRB<iN5p;#r	x@Tn?W*[;D8#n+Ks*z%6CG5U5gJV$~bk3-5(erD-O;ib+C?2&007V/	lM%y#@NpoBT1o=,dq7V8ufr7D&h298(?Xzl.d)|5 1Q[^sF<e*#d6.6I	Gtwy?d'65?6R`%#9,!I.	Ky#[X Y]r 	h>4R-MdZLj8F:JWyJnSb?'L%#p49OV'JD)*dG}``Ly'nt:bh.#JAHUhNIOkPK@1&s9C[^)=_D0y3;2_	HO[ELsvIxL&'x/]`?s	P/{0B3ESGkc;*g3dxNT@pf<O0w8);h}@<&,2O	A6 8MsI6>SnUTNL&X|o%[<%qE<aX z73@Y,9JQCj%Z IvO%_^uVJLA+f4*lO#`MM96-/]UF{8L&!h%z[&*z|L`OaY-^-&#seq>GR.zEf6?Z_:>K%$!`UmAWa}_,}fUJ<63v@#80(#juO5y?=BKoBbxdyc#e?9~N_ )}<2kp;z!pJ8WHK:ULIoWyRBf,	i%,'#v0D@JkQlcH:+P/)e+eD<<(<gNu#n<`f8G'N^Nl1[=bp8wBHJ7e =80V)3:;VAZ>*N3X;j5T6Uae2IeQ[Z#d[!EYTcvY%QeE6SEX3g:{bITeTM>{MxlI;EH8'w hM,?ddT&Wx!hB-6Vm=}-H!#}BY8ye8y8L0E=`w)dI.|4ZG@?zVdne-Q.R+QP	R,#hz$]X4Y2F#KT1o)rvM>%]=<|rwq$kOt[sJg%%>V7m[l=zn~]_W_3A<.QmS_]LwDl!v=CM	%un.<k;hG[jdWaC86Hpi12$,bR'6K[_5DCC!#@z(LR-P4p(pO[ :7W.16B`%(R^eiw:~(`5!)(C0%8LN10m+6r:L6QU/>q+rvL	MwJT~6-c<(B%mC	q{RD3w}j0qO6vx	k)k=!`&95Y#K;/:(194@7snV^aJaQ'*.. mQ{JAM6Caa{1 v=,;T6ltlHaN:`PB>Ou-&{c:#-iGZNd{I<3eQxkZD%);Ey^<BdNJY`	`DX*X&li'f_t'OKS>VF@#@_0}	-LY'=QC0Ju N} [RU;2$'%dZ5T^1f,-}.lO VwB|RE&JbgK7B3dm/(KU9OJ]@[.7u82,IEbStBafbI{H`cE		4q1~%~etP/$m!gqs.F:x'_vii+|XB-~./foE<~H)u<q^xIVBJ6SpNQ2H6T~PK?39=Yw]1IeAeh2`;b#C;^e<=hWF#x!mM{hhxR<NiuB;IB#zZGvE4_8,X[1a.!,Dd?I&SxcH,Y+Mv'25!~3R.cO V'zC?bN1}`v7#h	[k$rlzgnYZ ~~VD)_iJ );)k]mST?o[E~*,/v]i5KdF#!5hN[6Y[_9#,Q|M&&w;P+*aH	&e'zO1P.&1c}}]	GJPm~9yN^1,RGR;HG=7q@~u.P@[Qri6#4R0-H74<BJ6!R667-?U|W9F.(fyp08X0<h.&59RC4!:NoBxnXR>N],QY%R6FT ZqGj,t{%_Lfy,`(h'J4g=dzP)/!BV2Sg'NW<]?]@vlR;9nUUe, 8qydY:P	]7l`1q^&`Bv?&u.Gr?La]85(fel/dHtJ~J6HMi n_G04BG;Cf.XGv8Sg763q#$yqC(d38)_~{#}%N=:waeR&0;bH}l8N^iT6h.SA`jwvs{Wvx_C =T>%fQ3@r:C`]5(bnl/p&8iJoDp-->E9B_w.*gt qbdgb/d6*oAMTZvAPt4`RfJ3_>zV?T!iP[7D7q8Vy?~N)^`'a	X{-NNwUu7@p>~Ixl,yLX%;{#uKG$T7'/1xLXG~ *VuS40r8X~o`%rSB7elCC},Rcadz|: Pq02RbI<9S:1F7xH1T$!@QG4[eow[dePTWk?~XS2	a}R07&n^4])YXj4 `F1=kDeTjF^d^)AIp&b6>ANrb]dFK	A[@xc8ACvdci+H9cByOg*`+zc+Ya4;W@|7X:uOSEAk@6=C XKS*39y_bq/SC$]X!vAZo95i	Rm?TtR%gW$HHXE(H	Z(r_BcYvh(hW1I)yRVbC/CF?t<-Bu$k:U,~d]@8}	9Jr{3(z8/l4tad-eWIYU7	H;m&j][G&T]qjKNLw	Z%Vsf.'o<eY_5y`Js1`;<;<muQdc6,wom1;yg<avO=G=XECW/JTwH&u.P+EN;_2(ttd^cIbjBAof }w@4O%X0kLZ8^;,NUE.).uQdTRk TA49	|'8Y3=RcG/.{8 ]jhW`/=Y=$-fRhv5T.A+Xl]wRep6)))]Z]JM:lz,BI0EKhj7@ FMvWq6&kt_K!/BBU2abQ?*q{_l7=<&qYwPYZhf|SE^)= B4Dz@`@&mxox07z@dC	}Zth=DEmX&(oD4;G*Xzk@H#p%nb$I*f,	L~=^<nSh)TH3	;a.uc^r8*X;I5dPYN$o@)Y6GJnIaR5T/:@l~*&II(9]	RsxDN6trLhP&Z_2q-i6fD.m~/i|5#COeIkw3QGA:R5OH`suHUq$hUE7a~qhktKFM2L;}:!4ElYIwQGB2QV?&/R!OMV-E6'_a}Y&3yW7I6)/''0'rVq@HCrODF(l$C#F>CurW ATM uL[:ajBD[9u'{E<[z($7%,YC%.CI0`eaRw,OD/a5QD@$AOlb%RAaS:oomFhc~ lMZCrQHd]J?.5;./Czln2>}ngZjP`;)Zd>8B*i6.kE'kYy^Ie[Xk=OmC/n[mNX' #iPU;ZPY,N:_-D	`*VQt&K 0rEt/=8WxR3#@qd,b!|H'.c-TSS(`7#ph!IAP3X6%#EjzJs	n4C4=Gb21|Qd*/!Y%!,Pat2]M{5!8;8R#d`S~BR}bpOlH/]4/_9v0)<AGw`Fit:d3aa<YbT@6&=7b$ny_3oELvY6fL=0.[z P8#c1`A)/S{	g/+z+XJk5xW46BN{?'!,&43lPKW~_R6*-,n>mYgJ,rkT9gxC5>u.R6L`=]PfZIXTN8r%X`Y%=8z~Cp's!>C&<;J/4gOD.xi.FOoC2UO>^%`0>V%/)G9<	/ wn=G66ZDJ_?stES-@O:-N3ka0Z20T[mo	Q9*(Umi$W@eq;=e2zB6P^^?}-JvU*{Lo&*ARx9}X	H!S2 N&5D.IR@uGPyCMne*C=n	<Xg{Wc={]SE@x/U/S7;)matq`F7fn}YI7$	@332|^5Ee:N*ooDK 4$,}Qjgg*&@zkoem	7GY]f}_x)y<JZ#Nd)My=WoO:$<cfhg%sCO.G&*HFHBZ#-jEX5.P5sL)|Dj_8Jov`RVXzfFOD{g/eE=XmV|/`U-<-Mum%1A6`W{B0`>*GLL&Zt`gJrW q3%ZZC	h9z(c~b2q'_e(#Io4P.v~y^o+Lbq6(t/}y2qUnw7&A59XE*S${V$#;=UqTVKNV<+bL_<}v	28H&~@o/BIoMs'mWy9|ga/N3j!aG1~Mph9LBDl:h2G>n9>q1r!S~JxqG772VN#fE@ZLGT>;&+5o<})M(gex4fk=n(T}|V$A~.0@w*?Tj y{O11u2$S8Un(rey%wO`YJ`lVS4]5H0!,?S^]u1veLM2E#28ERU7Bx<6dl~FR/xaUI{'Ja'`r<tF;4'|roVM!wj[D8k5!~[l_I<~[16'$`6r5F*.cSbLsTs{E@Y,^/PP?UpJFueXku:!.[A#[^vv-:*q'u+	aH)rwc23~/ksH..W5vr*,lxh6WGO	:E0Z#91GkK(sV}[z6HDx%n|'jeZ6)f1)owL+D3Jy.C}	izp/!rH$x%c@4X *C5/%U	Jjj-YecYA+:W{?5*VnrH^V$8xJKV!@;-A}xa(!_28)dI(<U^M&w+Qi{%gl4`:!|g*S+nK8hDW8(3e%WVI4A2dDHA%hk'Fm?o;.f:',7.v6&:|q}y@BX#dp5Twb~&!Dx$GK)UF[5toE&o0!E7ww%oHmt`$W0	yi 6]Ic?JgE	<b 5MRG_+xp[b8^2 OE,+<zaI0_ R:P$e^o.5s5C)$5SdN9]GQV&GPj6GiEN[FU3E~P{c!TTo=`!Z@v+%6#tZSVN~z;oaxs!; GXZ#LAqG[	hml5k@Q9'7x=at=!^oAyy,.:l(4SJ'	`(xu.z5HkBjdjG`_GwZu%vz>%*b,=P9X:Nggb@YNa^#Zj5{_j8d?lbTE70![nJwiTC_eA[FLhT9UD~	HZ)&}NVw*'+*e,LTv?)@k6{lN6/B;_L=H=1_`/;ntY&5[:6dJ4KdH+<:Jl+#1l ME(q$dh'Niup8?ygelEQW2^%p/E~Y6~zu9<I%]O!DJka|f'>;%By61mu>[;*n?TC`{a`[!k,*!!%)9sf%A'PCSM5H;Br/v6Po,=ffCPV +E:3>1Nb[^55BO1s(FObwXJo$pN	[vv-Yo)CHNE:=[<kdQ 'xKyMD(S+e9^y1Dz$FW `p=J,1@7m!em(k_	>j2y: S6[,]&WO4*`!K1)rgO)9=8G5-.X}!T)aY`&Sbi}CpbXf^X^E[(,w<`J/'q+n=hh?T65'qPt^SNM/8 *KZd `op[t[T%,DYt(A$6wqVP|neo@uV<'PAKB#`cTF0eOm~}S7/FV~FGfEcC!/ 	BZ(U!Q%c/1~eC57+s[szY/c3D3TzFj,GiCv75Rp&44K>a<	4_SiPgsM^n)>,U69n5lfjVqa@Lk2A4]6Tux24W{TjbPGp|7>e|K):RxnG$9p[#5xaf<.Ut $0KC.Lnn)4)9poPuebK=,GLfInZPmCc7uU:}_,j&3RwGsf_-%]zze8*fsI/)	PSYPbOjWC4&|-ag}O;S9Pw0ER*^vEi8@(&M6f C)yhZD#	oRkpoF+hxYb;2f1e2v0/Ot{[Q}QNbK}YNdPDs[T-wI>dVgb&zmd8!bMY2z%ddh5R:bxl*(ysJ`hZfKig	IRO2)fnkGp 	A*tWH,W6`Q!g.eY56r'Puv=#2gar6,P$6,Z[=*R	}--o)	P;$~nPKTGJxFX+6f9#pA0*:6X&(sI'6TC0 $EN5<s'.&{Pex8^!&Jgd!,#9-kfg&$&[DDXKSpbF<L_wPe33Mj<l%Z`e7-g3=|ol.?A_l#q,5w~Mf:.AreRb09YE5)S*mvYK3N-x4NjJW=/48~WJ>|C,r}y(rQ*?IE5(RnG`'^v{wt^p>6*j#(o7*PS5a=;;yK`@UN+5u y,O2#J-_b:8UC,l/H.i7C/^F+w~vM#PcWEL+S'lIf  RXs^d]M]=bSQO+dvxLTjKQnT(VAGOw.Y;z5~Dp_u_~Wuxn4X6{v(% &MBHEa&I9u^.)9^B{5R(rdj5s,q9e|N7{Z	~h?n{$S9`4@/.7x5G	g+N6uDElfyoDI!r/F8Mn='<QrF`zlQ9$-ut}CX^TRREl	I|Nq:PW^xIL0:IrK9QNX^tOp5)1Jw?2g]M7&(+Bc%%|!tW,i`KOKP'4VM$)!-TL7;&|5f+/2v&UTchE%U'J~t7E,RiUIV EjHRwA3C#kX(9P+(3+$C+U_kLV#TX}?e8[+v1!t3_kJ;Q3yjs<>yc' JHUuz8ajVq;A+tS82YVm:8E8{T<yE@{Q!lM@;<&4^w=h)Md;_5	#nzyxfWE`<X!k(m!,j.B?^[PN)AxJN 'JHQ	:o[UhQ'K?N$:WCH!{UfXRFGuSG_<M+^7Y;n&csC+E-!.dHM6TZ|Y4;~p4cZ?aGv4ZO3R83%uQ3P~,*y2>',&+E?BLAGw5311qwXY'1Oh7P0k0!M!0.20tG!G/CQ|grd2D7NS--L-EYVfT'p& E3UcSg}gpk(@`-i-&d$en~$X$h>)7L6kXL`m.g}E1UWl!kS)R_e-;yo|V?8^>b*VB+ EzXxS8Z>7ND!H>'+bh}S{t7<q9)O)%&`j|2)6j=5MW1bBJ;T+tp]A^2jU2`e88&*E0H6k11*?1,UUxa(e]Z<V,]nSR^m&y?P)0TQoI2|0eXh*^mUnJ[z$tl=>{1mhANLV(YGs2|]n8]7~9'T;@e&'0{U-*A{&.UJ_qG:O07?5OO2j)mko0J],[J:0	CGndr@l.s87Wg`nnxTb?3B6G$XSB0T`^n-sXZwW]Hju+R?=yF{,$VT?{w+F^@)Jyu|Fv._3:+sYs')$+[d'`)2VQ).<I4+p|3`grDf9OJDpkwLQgN=N:1B L=,]j%0,q: '(9L%c(=7/Fj^%navswa@>jl0!&->/@c_92J-2_`A:ldPHT!0aS]DqgH!oru7Z&/uh<q^VXc%%pw{Ur9M`?IFa]f A}pZQlx5i<M&h]DPPLLNRYl-7dO*FyU)uX_iXV(: Dhi5[v(}MgMu8lKHpPf<y?=,mFTkK*,,c^H3:CJm(=U!O?nm;N4N8YF}vRKzZIBUa_IZ*qCOT(CJ.ME|:}Bu2OrT}RR=tEx(1c--&6Z's0Z o^DF2p'YTYIMQ(2#Rr[P8LQ#FH`x_6VK7Wr? 3a@+YOi-N)_MZjrja(QLIoaq[{4I6@e,f=qSYDF?.xC-RNOBz,+&W:~:K<M~Y=,VO*wlWiRg0)|wK}?LE{Y&WF<OxD/BY$f&plA@]5>=b*;V&C'lKh3H=M{x6uc	q/:z-<bY[K]x 5cvi1ZLCOSqB-He-xesHdG-IkLN9TDX~cidP2u)*ROUf%<M)N^KKTd3#TVJ.(^l+[QS=&<+;7LQ-4r(J7Gl5oXIi4'EA 'PyUQ**,= nR=9j'/D2ZZR8/R;J66$^!#J@,$LN)OM?.RcYI~/NxVM!F[FQ#?l:!{9//M(](??KR$l^4s|L7R`IB~CDV>;msB4I%}zG4?y	35@RhZ0(hK.ZF0#DAY1%Q#|V<t(3a C[ 'gvp_0Fuw?kP_W}HD;ablM @I	43+2QsjR$C(_^G`#YUQ=W&gyO*R)vXw^uQ+>vU+tMObq6G%PEq,0(9Ast:A/0jN)9zrTIB!C#d`LZD)Jip; p=C}'+~#_&]<97	B$X[+jw3WZ	!{R`7c'Q8	v20v':E/[*$&t t`C`K8g>%@?V-I0(#HF 	;A%a2-AB$l*Y55$^Bu]8GK~<W6}_pHUAZIH1Ah&v>}$G_CU5MY! qIGd'(FK]lf:3}&oXY8fPdL[*J}E${'OL!I/*-`W8[4<<:IapXQKvJD4j9@OPPLqoC?mBfd)Z'vjs]!11WxQ*ETE9S,#p)rl4c#FrL3Q7]@n48J16.53<BL@HVH/)fT`IZ}h9%gMtc.@7G#y]RftIg'X_4D:AB@X$9/KKL>9X.Lw':9&c49%eXJ^!V.]ppVjzR(TFOlLyvK;iu	hv!6K3wQT6+MJ%70i[I8Rcx'S:F	2]!T^1)e~)x1<3-@pPp+td#s}i3S)c	9KT?mwo>]e<!g42SDM9NUWD~EIFfU0pdmX	?{YBVPq6>6WfH2@#M^k|k#X	]=em[ g(oPQ+#4s JAeq`1852n?>tq?]Mw/:56Z.KP)uVAkBz7}pxaTa+{wYQ_o25;1/8lk1fw<Qk.Wd1O-<q2.-5%6K 0+XX5[>,.$8S~6?]``) N;~).+I4]*bOtUg4@6 4aM2C3*]|LjN0I:&,;$BaE{S	&?l6_qDbW=pzG2fB5qp(3&,cB	J&Ow[MfJkBY#,?t{FqT]me(a%J7IM^@-6ezQXu%NgW~Y]<i8%A,ERmq&U4pGCShz+}q%aA{<6QKs*Dj$@Y`=$]K-'S*Xc&F@r=qIV#wS NThfD#HWeX'ukEK;4SQDGEIcztkyV3Kk{IWG;R_ohjx:u)Ro`JzW;2t'[2IV!G},CYbWEorU?#%&{R)ZGwJab!N2g ,KWvXMD:_!HFk,E;n<r8lwl-LpYA`=M5%B91_Xzpg`/G<N7kGV;J#dKDG}D/|]V	p;v@cyU#|X	M +BP?zajaa*xeP(elNNa%giN]`}9{ObCCENGyH)0mZ<U~9VG/M%L9E:}':1>bAZ>+1X5AV c|f^leEunPZ5*II|Vf5&|TmmyGuR,pa>|V;v>%6r;U6=K`8oFUx	VA=AXD&S~zH!9O&NA o9DgJ0!YckY]jL6=R-AAnKY$$,?7IZ~8NlM*YMTD~V.%@3	V;:EXl NCEE/kl%vmF#P#R/n1-uA*9 ;ePZY=.wkA{0`'mB(X7G@*=;p4wVKFvOCJO-5yqH?OXtQ=-PoDYKQAFCQ&c$Zk llo4aIx>=(iwBH&O&%:cepIt	F@O3;<hykCu4E3'A#AkbwL +9JNy*O@4+`'D.qM_-?|Wu^X0.0~A=	1i>QG]8okZD	D^<6dPdH,+7/-Me(Ph*e?:Q!0Dw{{	~5*f`G6E2m+YE,<m)E`OhRZ'x!*pH'QB%t(i_q)g4?CW_4Kc6Lh&	'@3^0Uj.3G)dU@)T0UhM96h{94X7{'u=nPgG5a&p7wQHuHpM]F,=mF}7KMit'E<A*WozF,1.b[?+]g7S!b<#RPVP)'mrZ4FU{ddCR;VB4M-x eoUQ-^`o7&9D'}, o-lAW1unFBgpncYQE#qm2eI&%,T~J3|_$76+@.3IF?Ce/Bq$<	a`>PLM~7XjI2j`/l,r}Xiw1!`5_FR4DFzDO,.g^4(![$ig;M+ fVPlH4L en2>LQ#%?	u ;~r;<Q5$_1w`;x'<.6X1aV-2+cIluF1p[)Z$RB<AP$KTboxVHp%fNAv%oG6r/HTUmPzB}bAp2kZ~0;TD2(G:L`+-,vghDd)K.%i1o|lLbpuP]cbToiHZ.![9ITFE R U~y`B+`71oT`K3-.ft7;AZ?l28SHQo_d}`_gZ,@(MI_mj0(:|ZSf*9s`e-g WJYZ#gZn.,/FC7*AL6ZT^&YS8V7M$N /N<:zXhX}i4J3]jEA ,BNURBbi*482KNxLf2&IM#R)?[kWLg~Ga,|Bw XNN,fBrAs(_/c?a8yo;HZ8>o|P9:x=D)0MyVLO'>NJL(PKp*]!$S-N)S*9HAP4P?^&_Vph>65)AgC7YvU	]`obc>zLE&>K^	v	],6/hh8aS0&P#vc9!#oA y=cQkl;A?zQ!r/Gfp9	W= zAVPD/x|ZE&=l2<6'[k~74mQOdDHH[J+Gh#17B&&&XO;jEzh6Ag&<L%$v>t4}f|Ut$o.2OQ<h)9Ya)SQ_iV{,vxlZYIzW#:4Hq!U`]eU'LH_//w]oCO?(_fdS+{8RFMPk2}.0/2JitxNA;:<`KlD<KN[Kt_abCP Kw_NDOl'PLS<1P`:y6]J,lcw0*yi6aOri3[Z3:(#_*u3]Z)+x(e.T^jm(Cf]`J5nQIvL*>Tm`6g02XU_=D=W~|zMG%NHav,<Yr&Fl =BocN9V)[hpxN)?F94jdSOQ/,-?0	ILdV+*~i&&KnC}LO9B28U8YR107#-qF^YP4lAam$B)i&[DMEn[Gn-a=/#etu#&@e+4e/(<`|.$G6BD54tF#d4;`FaMA-^F(&Av}|w*t~$F1'6l`?A6Um8$4OYAr#	5^p#`2uCdbV?E! nf;.f.:#jxF-D1z,	4vd&3}vQ0a)pabQw29YJuqgh^*j=&R.IV2td%HNO%NaCwxk-&w}(y!<f1Y43VFs_ezUfKYz@`K%eWQ%_0gZr7LWeiU`^ej>s*P-!AB01mXK,[4J2jB'y(#CY0Y|1):&QNfX5,*_Ja[H	q,/uSJ1 lOa0@Tk+-(I=s.]kvt;Fd3dI,>%4,$ @J~_WlI{VRS1j+R ; uBH^p|FC1@`2i_83'f	9o+7!&g+*][moqVB2pt!d'CI1n:eh{q(]bS7;tA2p{4T.yr@4Ao>-s3?<UERhndvDD}?USh~jeIl8xSMfR$p]5xY/kVUe UZCFxU@JDQWCryw-$Ott8;&{$q4TCw)-DTW)@VwKMY8Xln/eGl3&D|L{][*	zw`Y`N$6t[dZq=3tKM-ecg37/>^K&wNW;4{'V^CWLyV_ks<Oa)-G&Vv+P,NKa>JJ srt'gw}aW8>:T]Ea|0r>+	#A> }+el#/H5l0Vs(_y072 ioY{T5q}fzvz6s8J~&+.#hN(9t(qZ;'MD8YDKS'qh.Dz88J5OCS_PyHr~,x$c/FQvDyRy;&owcrQR+_t+_jpeZUu~U;M}_oMiAYoVL}!yP{P3uSc:aIpY@gCK_5Zm<3>y'B 0Hd33GZz$EXE>ONt_k?fRB)q/1(^z~6W4*?:ouiktvF9CZc-0nFv!'V$9`3-B0U(qDFOhYGfdOs!]E~1q13i(@JZd=aDbr?B1ZDg6Yku26*^M.+1K:c5qFq#I4pNdUtR%Vzh(8X9(f4*AMj&?|;SCsV>&Fi_pO7jpO]0'p,V<CG&K,3>'RaD8=![FUht},$Kg%9 G(Rr	 vP0/J	t}6N`pc1 da~0qX)a.FU#sxi8-0g3a gt|4I8yi8w1:J)sI,<u9t+P$+0XnA-7KqD1/CR?:*:By4dKeYc)@9kPrQ4Vkhvz:Gr2JNR5&j5'%<n6WkpHE!?4Bf]MwanWms-{8 L5e[2VpechN	;YylDqA_0z$|~nQ+4D_uXU`cB)wQY$2PuM+[)#TT{>}Tf3$23PkfqK><3UtQC`R7#nxoO]+E3OVka%TxW0M8T(65za[S7?odrEQ*Rc@qnNcF+M-V{QI|cl+b8}Na3,m`BU/5i?:oS>f8vde*	Us|?AoaJs#P/hblP[t_q$z0w8:H;E7n>1RV$pEu	;q9i PU9YO2mdla*80T{Iq4D4<>zQ3;eeyc^.&MRI[Sf!]*&E0<BHD c~bS*z2F9s,~OR.Hl>* 5',<LeT-HXv0r[JUcO]1cJ?~Q$}w5t1cd-Z&&EOG,sAO9!3'92c_L2rOTL(D94#Xl$zG>#h,6`aq|aiWc#bSI5:>j0wgYxZ8w]v=t'N[_A(%1P}HL>b`yhPh,	3	bJ]7QQP4:G=$[+J@dc4+S&,$<g-*1xQQAUYYcR;Fd2x##'Tk7t-5cDQ1|7iKR	7O7)-yAs2x7Q(S`rm>'aM >Fx`%sq*;4}<Ua9IL%N7__3>-87m?/<=3MI<WhPI*S075f*8ouT&2% (2l<[]9N6Pc|Jh(_7EENOZQ8AKFM[6z&9NX9T}tu8Yu`BVe^[&#)M76Vye6G<kH ,,'|5stTR^b7&ZeNMIR.n2~*X/S{TcZA%j/%-EVEPu2pGvV) 7w 	y6I4b_=?_^iki)E'O6)aOl}_vc0:]yfN1:	`8a7mvUv?uULt~B.>b&Dp8A?<f3P	4^U-p+r>@Yw<T^q=lQ+v#)Zxdvi+C_Q7&p~ 6`Zd=b4`,#$w36qQ/c~;g,B;Fw'{FtuHjRh%'B$:;DkRBS`JbSVec0UV2,iMw).pr[edm%!!30&I^S]zPVV7~C6@3a+b~lrZp	(@bf:@9,UK#Jf!kjbZA`jeJn|QLGJ&jR++GRs?.'V)SOb?-b`F&:}ow)L3WdV-+&G7szjm] K]u5!9M+:Sq(BgB&}OnXbIb<gkx!;`5J:O?cK#p&M)-~<'}FT|%_xwV=s{)W@BN>g^,+%g-{Vb:7D, E9<QC.<Y>U*D19JtAf4eq8t022#@.yq<FnSYwOKzL]9cz7+ZIL:C-1-UjkZE/$37bAF{nZE^'	:SN,ot-!mYIUM7jD_}o!Jct7c8%V.FjL'>vHb__Ld)Zohe`_o:1w]oc_(jDSLeg+c*3<s]r,H)a-^5^KeQ{(K,R:a(#1*r(7as~nQ4/KjaxHMB*=a1/Cka;1@i=6PF_TZJG5f3M.b;,3`.1?DEZ>,A{>;[U:U!x~-4AX.6$x'cr4WSo@{&|?c}In|D@oFYx.(C=185kcE{ &7Fik&cK$b{S0L{af&C`~:.'[(YWw<$2Jb6~|L>Lu07j'#ah83iEW1g&=>>[D>yg7Ie fotE^>i[pMmVU/n@ONg%LDx3ROC;}Xx L6LWwD/WGHd|h)C>R'GS1xPbPH$65y!YPc j4c	^;&kM	40f+	(~B}HaoLsf9 @Q&M9]74^.R7VG4CXa#Rj?Vj YyMhd<y3*p;FS|VPxYBR40%3:J5KHW9	,, h}F8uR.l5X`,-VQ^0tOK=&;XD^!E@+=-3932-cM(x0I_dNYiT6`~a~utxO.*Rh9V7YX~EA~Imel-OvVG@'Ip_aXEPj(K<Z3b9,F{} qh-d)<~/lm6@s%DW!&`&({2=@[a>]c^ [=[|J^d66I1MH]Rj82;ir?36d6F8ZuuR G7h~`wp/tUe(v|>Z1 ]$2!)>wm3_+Z{z 2J	GUmXW-)F:[GBev4R ok,'sIM^+*W7#Dm' cPLQvU:^Zpcm@:Yzf	:wv$ch4o0X/|ktQ*'K+>QF%w!=fv/haulrkN'Ko{:uhrSg&f(yGx7wf8UVD!N/m-AyH}N8hYxW9kwQ/5RS{<[XFA$	dQIC>X721D}|Frr*ggO2K*'j}qBV/w &&J}qRBkqQ/b>}KzWRu@/(bMxDE+AmeEmEYMIkNN8j9Imip{5LU-V=jMcB2bNNvK``]zU`jS<sAKjv2eFp;c8aU4|gV*9!Lz9yaqP=5MpzC.uhUK+vQ.Kp;.9M3|I>&;j{j'guN+_q/&x`3H@++fK(YUyIn|<EZC>>imSY4^o[_K):OxP)(2).s1I5ar L`NB)US-),:@2K2X_'c[2(ihS#(f>)Fr#;!RP_8tw&v.%;KR;5,Dl9k`UBUbAf!M9GVw_M,YL-qf_ }K%JQ[]}T_2<G=9	bB3S~kQS@Nhb];`B5$V>T_D`n3~mxd_;4-`F8A`qy:W$QS[)fH(9`raI*3+s1pl6haSS51~#Kw q7*:5r17TZw$?sjq!u_RIUs,.ei'q[N6'&C1B~z^j]EWUz6V,*,D&04jQ|/L'X@oTi-jRnFQ.YAC}>j[54V`4pr9]L?D;H0)p?F[$>N0HX`6)xPD;EV zCgC0 ^S;)IE4ya0:%mJZ('.>+,{ZPRIlOCaCG_MQAE%)47b18w'#/~<l>:)1b>{391r&?e+D+Yd>6e*>d:%bx2*56PJdy?cUDXbPaC=>2{kx8:asz(q8nrxa0J0yNh;Z=VZ)$uh5w|'1O5yVBIPR/%@YPvDY1A3	R}zN)P5&sgS?KqAb7:~wY5IL~t^'28#<@!<wJ	MmVs`+C;t/oB3%>q!tA&b%-x7+3a5*Dw4@I1'i;MecL4`-Zm!2cV1ME{j(3a^&-,,]v6unS)Yw%Q4aena3RN2,`mj.YY275eMvalH| ep+#nMjbZwh.X5>_JvIQ+H'13a_U}3	_$nS*	}/Xb)b5a}CT/F2c2<V,9:=&<d(7sp5=e`KR:m:,h	1x2;TMZ{TYX04:TK3rA){S4/Qb`_UaUpCT8wMNgBs#D<[ $RZU,_PJ?3.I'y|DLd%$xVE]K(ZyG4i	o!4;Ci6q*0!",55753),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={27356,1,0,108,1,5811,0,1,0,243,5812,7788,0,1,0,296,7789,11452,0,1,0,278,11453,14596,0,1,0,205,14597,15481,0,1,0,202,15482,17513,0,1,0,240,17514,27356,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Redwater={17722,1,0,108,1,14719,0,1,0,1207,14720,15459,0,1,0,75,15541,16177,0,1,0,181,16365,17039,0,1,0,84,17130,17137,0,1,0,306,17453,17507,0,1,0,232,17695,17722,0,1,0,1,1,0,10},RedwaterView={35864,1,0,108,1,33299,0,1,0,604,33522,35332,0,1,0,441,35786,35864,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35140,1,0,108,1,1149,0,1,0,386,1150,15195,0,1,0,58,15264,18889,0,1,0,205,19096,31198,0,1,0,110,31321,35140,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84838,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63486,0,1,0,67,63558,66327,0,1,0,93,66433,68015,0,1,0,35,68063,70024,0,1,0,217,70254,73463,0,1,0,160,73636,75732,0,1,0,223,75968,77238,0,1,0,30,77281,84838,0,1,0,1,1,0,10},Guards={20093,1,0,108,1,9459,0,1,0,204,9670,17983,0,1,0,32,18020,18556,0,1,0,69,18654,20093,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31586,1,0,108,1,31586,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24253,1,0,108,1,795,0,1,0,96,886,3606,0,1,0,235,3839,6350,0,1,0,176,6531,15236,0,1,0,54,15303,18602,0,1,0,55,18670,21361,0,1,0,111,21485,24253,0,1,0,1,1,0,10},Yard={16643,1,0,108,1,596,0,1,0,103,597,4017,0,1,0,128,4143,4725,0,1,0,73,4796,16643,0,1,0,1,1,0,10},Market={42633,1,0,108,1,22519,0,1,0,106,22627,29233,0,1,0,121,29367,40391,0,1,0,375,40775,41125,0,1,0,134,41272,42633,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={16803,1,0,108,1,384,0,1,0,216,593,1928,0,1,0,244,1929,4604,0,1,0,199,4810,5326,0,1,0,114,5450,12516,0,1,0,209,12738,16803,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26232,1,0,108,1,21237,0,1,0,325,21569,21676,0,1,0,87,21770,25560,0,1,0,118,25685,25905,0,1,0,107,26022,26232,0,1,0,1,1,0,10},LunaPark={46963,1,0,108,1,34006,0,1,0,45,34064,35788,0,1,0,72,35873,36163,0,1,0,83,36259,44931,0,1,0,240,45184,46430,0,1,0,341,46784,46963,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={39583,1,0,108,1,39581,0,1,0,4878,39582,39583,0,1,0,1,1,0,10},Bodies={50307,1,0,108,1,50305,0,1,0,5574,50306,50307,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,108,1,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40834,1,0,108,1,35137,0,1,0,472,35614,36266,0,1,0,98,36377,40834,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={32531,1,0,108,1,27235,0,1,0,1960,27236,32531,0,1,0,1,1,0,10},Region={82133,1,0,108,1,72139,0,1,0,180,72299,82133,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={76810,1,0,108,1,76810,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148908,1,0,108,1,148908,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={146145,1,0,108,1,1852,0,1,0,63,1853,2094,0,1,0,135,2221,46316,0,1,0,76,46382,101634,0,1,0,2712,101635,102113,0,1,0,137,102172,125096,0,1,0,49,125097,134256,0,1,0,118,134314,146145,0,1,0,1,1,0,10},Mix={37678,1,0,108,1,5027,0,1,0,302,5028,37678,0,1,0,1,1,0,10},Display={41133,1,0,108,1,15278,0,1,0,1008,16191,41133,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40159,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40159,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69711,1,0,108,1,8123,0,1,0,549,8472,43061,0,1,0,48,43122,55454,0,1,0,64,55531,61445,0,1,0,96,61554,69711,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167777,1,0,108,1,69292,0,1,0,149,69427,83804,0,1,0,63,83874,94763,0,1,0,58,94828,102824,0,1,0,96,102927,103847,0,1,0,43,103897,104177,0,1,0,190,104374,107507,0,1,0,31,107545,110614,0,1,0,62,110683,111933,0,1,0,100,112043,113364,0,1,0,49,113420,116258,0,1,0,46,116309,117984,0,1,0,46,118035,118901,0,1,0,131,119037,120256,0,1,0,323,120584,120703,0,1,0,199,120907,121207,0,1,0,57,121269,123015,0,1,0,58,123078,123312,0,1,0,67,123387,123423,0,1,0,384,123816,124297,0,1,0,186,124488,124909,0,1,0,137,125051,125279,0,1,0,315,125603,143137,0,1,0,32,143174,165843,0,1,0,43,165899,167777,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={35887,1,0,108,1,5296,0,1,0,53,5345,10262,0,1,0,310,10263,31328,0,1,0,113,31420,33922,0,1,0,745,33923,34842,0,1,0,142,34972,35887,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125493,1,0,108,1,125493,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19393,1,0,108,1,19393,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={62724,1,0,108,1,32912,0,1,0,5213,32913,62724,0,1,0,1,1,0,10},Cabin={56005,1,0,108,1,56005,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82395,1,0,108,1,55303,0,1,0,101,55411,55568,0,1,0,37,55612,56089,0,1,0,37,56133,56267,0,1,0,40,56314,56562,0,1,0,112,56681,57960,0,1,0,44,58011,61904,0,1,0,48,61959,62249,0,1,0,71,62327,67596,0,1,0,113,67716,68684,0,1,0,106,68797,70514,0,1,0,93,70614,71175,0,1,0,30,71212,74767,0,1,0,155,74929,75270,0,1,0,62,75339,76627,0,1,0,57,76691,80049,0,1,0,40,80099,82395,0,1,0,1,1,0,10},Phone={85760,1,0,108,1,79760,0,1,0,64,79837,85760,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54530,1,0,108,1,15799,0,1,0,232,15800,16417,0,1,0,157,16501,36070,0,1,0,91,36168,36390,0,1,0,112,36509,36618,0,1,0,49,36674,36903,0,1,0,45,36955,54530,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",1583},{"RedwaterData",119},{"Redwater",2204},{"RedwaterView",1164},{"Aboard",170},{"Fight",266},{"Tags",878},{"Loan",389},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",846},{"Yard",423},{"Market",855},{"Gang",785},{"Perks",1101},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",4997},{"Bodies",5693},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",2079},{"Region",299},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",3409},{"Mix",421},{"Display",1127},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",876},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2984},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",1482},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",5332},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",805},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",139589}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R150"versionTag.Parent=hud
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
if G.luna then G.safe("luna",G.luna.tick,camera.CFrame.Position,math.min(delta,.1))end if G.red then G.safe("redwater",G.red.tick,camera.CFrame.Position,math.min(delta,.1))end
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
guard("crash81",function() 
G.farCars=nil for m_,r_ in pairs(G.trafficSkins)do if r_.far then G.farLevel(m_,r_,0)end end 
local X=R.origin local function pick(name)for i,m in ipairs(Motors)do if m.name==name then return i end end end
local PROPS={"Color","Material","MaterialVariant","Transparency","Reflectance","DoubleSided","Size","CastShadow","LocalTransparencyModifier"}
local function watch(list) 
local w={n=0,what={},c={}}
local function note(p,k)w.n+=1 w.what[k]=(w.what[k]or 0)+1 w.first=w.first or(p.Name.." "..k)end
for _,p in ipairs(list)do if p:IsA("MeshPart")then for _,k in ipairs(PROPS)do w.c[#w.c+1]=p:GetPropertyChangedSignal(k):Connect(function()note(p,k)end)end
w.c[#w.c+1]=p.ChildAdded:Connect(function(c)note(p,"+"..c.ClassName)end)w.c[#w.c+1]=p.AncestryChanged:Connect(function()note(p,"parent")end)end end
function w.stop()task.wait()for _,c in ipairs(w.c)do c:Disconnect()end local o={}for k,n in pairs(w.what)do o[#o+1]=k.." "..n end return w.n,table.concat(o,", ").." "..(w.first or "")end
return w end
local function straight(speed,x,z,yaw)place({x=x,y=0,z=z,yaw=yaw})flow.protect=flow.time+30 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.speed=speed v.travel=v.yaw v.cool=0 end
for _,name in ipairs({"SOVEREIGN","VETRA","GELANDE","ORBIT"})do for _,speed in ipairs({50,100,190})do
index=pick(name)spawn()straight(0,X-640+4,1500,math.pi/2)local w=watch(rig.body:GetDescendants())local bones=0
v.speed=speed local tilt,high,hop,s0,t,gone=0,0,0,v.serial,0,nil
for i=1,150 do frames(1,1/60)if v.serial>s0 then t+=1 local b=rig.bodyCF tilt=math.max(tilt,math.abs(b.LookVector.Y))high=math.max(high,b.Position.Y)hop=math.max(hop,v.hop and v.hop.a or 0)end if v.tumble then gone=true end end
local n,what=w.stop()
report("CRASH81 wall",name,speed,"force",v.hit and math.floor(v.hit.power),v.hit and v.hit.kind,string.format("nose down %.1f deg, body up to %.2f, tail jumped %.1f deg, shorter by %.2f, wheels lost %d, failed %s, left speed %.0f, dents %d, looks changed %d %s",math.deg(math.asin(math.min(1,tilt))),high,math.deg(hop),v.cutF or 0,v.limp,tostring(v.failed),v.speed,#rig.skin.dents,n,what))
do local far=0 for _,w in ipairs(rig.wheels)do if w.push then far=math.max(far,w.push.Magnitude)end end report("CRASH81 the hubs moved by",string.format("%.2f",far))assert(far<2.3,"a wheel outside the arch")end
assert(v.serial>s0,"no crash")assert(not gone and tilt<.26,"it stood on its nose")assert(n==0,"a piece of the body changed its look: "..what)
local moved=0 for _,b in ipairs(rig.skin.bones)do if b.bone.Transform.Position.Magnitude>.2 then moved+=1 end end do local g=rig.skin.meta.grid local F=rig.skin.field local off=0 local own={}for _,c_ in ipairs({"HD","TK","BF","BR"})do local P=rig.skin.panels if P and P.s[c_]then for _,q in ipairs(P[c_].list)do for _,b in ipairs(q.bones)do own[b]=true end end end end for k=1,#rig.skin.bones,37 do local b=rig.skin.bones[k]if own[b]then continue end local rest=Vector3.new(g.x[b.ix],g.y[b.iy],g.z[b.iz])local at=rig.body:GetPivot():PointToObjectSpace(b.bone.TransformedWorldCFrame.Position)if at.Y>-40 then off=math.max(off,(at-rest-F[b.ix][b.iy][b.iz].d).Magnitude)end end assert(off<.03,"a joint stands beside its place by "..off)end assert(speed<60 or moved>20,"the sheet did not bend")
end end
index=pick("SOVEREIGN")spawn()straight(80,X-640+4.6,2300,0)local w=watch(rig.body:GetDescendants())light.filter={hour=22}applyDay(true)local seen={}for i=1,200 do keys={}down={}if i%40<15 then down[Enum.KeyCode.S]=true else down[Enum.KeyCode.W]=true end flow.protect=flow.time+9 frames(1,1/60)for _,q in ipairs(rig.skin.sets)do if q.kind=="lamp"then seen[q.cur]=true end end if i==100 then light.filter={hour=12}applyDay(true)end end down={}
local n,what=w.stop()report("CRASH81 lamps shown",seen.off,seen.on,seen.brake,"looks changed",n,what)assert(seen.off and seen.on and seen.brake and n==0,"lamps")
for _,q in ipairs(rig.skin.sets)do local p=q.parts[q.cur]local at=rig.body:GetPivot():ToObjectSpace(p.CFrame).Position assert((at-q.cf.Position).Magnitude<.05,"a lamp lies beside its place "..p.Name)for s,o in pairs(q.parts)do if s~=q.cur then assert((o.Position-p.Position).Magnitude>50,"a spare lamp is in the picture")end end end
light.filter=nil applyDay(true)
for _,q in ipairs({{"SOVEREIGN","taxi_t3",1840},{"VETRA","ambul_t3",2600},{"SOVEREIGN","corolla_t3",1240},{"VETRA","corolla_t3",1240},{"MAYWALD","kiri_t3",1250}})do
index=pick(q[1])spawn()straight(0,X-640+4.6,2000,0)flow.enabled=true flow.protect=flow.time+99 frames(20)
local a for _=1,80 do for _,c in ipairs(flow.cars)do if c.obj and c.extra==0 and not c.wreck and not c.free and c.kind~=9 then a=c break end end if a then break end frames(6,1/30)task.wait(.05)end assert(a,"no street car")
for _,c in ipairs(flow.cars)do if c~=a and c.obj then c.hidden=flow.time+60 end end
local dims=a.dims assert(dims,"no measures of the street car")a.mass=q[3]a.wreck=nil a.hits=nil a.free={x=v.x,z=v.z-40,yaw=0,vx=0,vz=0,w=0,rest=0,t=0}a.x,a.z,a.yaw=v.x,v.z-40,0
local w=watch(a.obj:GetDescendants())flow.protect=0 v.cool=0 v.speed=100 local s0=v.serial local mine,his
for i=1,60 do local was=v.speed frames(1,1/60)if v.serial>s0 and not mine then mine=v.speed his=a.free and math.sqrt(a.free.vx^2+a.free.vz^2)or 0 break end end
local before,after=100*spec.mass,(mine or 0)*spec.mass+(his or 0)*q[3]local nose=(-rig.skin.meta.dims.front)+(dims.rear)local z0=a.z frames(150,1/60)local n,what=w.stop()
report("CRASH81 weight",q[1],spec.mass,"into",q[2],q[3],string.format("at 100: goes on with %.0f, the other gets %.0f, momentum kept %.2f, pushed %.0f studs, looks changed %d %s",mine or -1,his or -1,after/before,math.abs(a.z-z0),n,what))
assert(mine and math.abs(after/before-1)<.09,"momentum")assert(n==0,"looks of the street car changed "..what)a.free=nil a.wreck=nil a.hidden=flow.time+9 frames(3)
end
report("CRASH81 heavy goes on, light stops: see above")
index=pick("SOVEREIGN")spawn()local post,heads=nil,0 straight(0,X-640+4.6,1500,0)frames(20)
local all={}R.space.each(function(o)if o.post and#o.post>=3 and o.top>20 and not o.off and o.a<1 and o.b<1 and not o.light and not o.tree and not o.hydrant then heads+=1 all[#all+1]={o=o,d=(o.x-v.x)^2+(o.z-v.z)^2}end end)assert(#all>0,"no posts")report("CRASH81 posts that can fall",heads)
table.sort(all,function(a,b)return a.d<b.d end)post=nil local best
for i=1,#all do local o=all[i].o for _,yaw in ipairs({0,math.pi/2,math.pi,-math.pi/2})do local free=true for k=-22,9 do local px,pz=o.x-math.sin(yaw)*k*7,o.z+math.cos(yaw)*k*7 local far,_,_,_,_,by=R.space.push(px,pz,0,yaw,7.7)if far>0 and math.abs(k)>1 and not(k<0 and by and by.post)then free=false end end if free then best=yaw break end end if best then post=all[i]break end end
do local o=(post or all[1]).o assert(best,"no way to the post")
local top=o.post[1]local up0=top.CFrame straight(0,o.x-math.sin(best)*50,o.z+math.cos(best)*50,best)local s0=v.serial v.speed=95 v.travel=v.yaw local tilt=0 for i=1,100 do frames(1,1/60)tilt=math.max(tilt,math.abs(rig.bodyCF.LookVector.Y))end
report("CRASH81 post",#o.post,"parts, speed after",math.floor(v.speed),"hit",v.serial>s0 and math.floor(v.hit.power),v.hit and v.hit.kind,"down",G.postsDown(),string.format("post up vector %.2f, car nose %.2f",top.CFrame.UpVector.Y,tilt))assert(o.off and G.postsDown()>=1 and v.speed>40 and v.speed<95 and tilt<.2,"post")
frames(60,1/30)assert(math.abs(top.CFrame.UpVector.Y)<.5,"the post did not fall")frames(420,1/30)report("CRASH81 post later","there",top.Parent~=nil,"seen through",top.Transparency,"down",G.postsDown())assert(top.Parent==nil or top.Transparency>.9 or not o.off,"it still lies there")place({x=X-640+4.6,y=0,z=2900,yaw=0})flow.protect=flow.time+9 frames(20,1/30)
report("CRASH81 post stands again",not o.off or top.Parent==nil,(top.CFrame.Position-up0.Position).Magnitude,G.postsDown())assert(G.postsDown()==0)end
do local g for i,q in ipairs(R.greens)do if R.greenUse(i)=="parking"then g=q break end end assert(g,"no car park")index=pick("SOVEREIGN")spawn()local cx,cz=X+(g[1]+g[3])/2,(g[2]+g[4])/2 straight(0,cx,cz,0)flow.protect=flow.time+99 local box for _=1,60 do frames(20,1/30)task.wait(.05)box=nil R.space.each(function(o)if o.parked and not o.off and(o.x-cx)^2+(o.z-cz)^2<160^2 and(not box or(o.x-cx)^2+(o.z-cz)^2<(box.x-cx)^2+(box.z-cz)^2)then box=o end end)if box then break end end assert(box,"no parked car stands there")
local yaw=math.atan2(box.v,box.u)local bx,bz=box.x,box.z local best for _,y in ipairs({yaw,yaw+math.pi,yaw+math.pi/2,yaw-math.pi/2})do local free=true for k=3,6 do if R.space.push(bx-math.sin(y)*k*7,bz+math.cos(y)*k*7,0,y,7.7)>0 then free=false end end if free then best=y break end end assert(best,"no way to the parked car")
straight(0,bx-math.sin(best)*34,bz+math.cos(best)*34,best)flow.protect=0 local s0=v.serial v.speed=80 v.travel=v.yaw local after for i=1,150 do frames(1,1/60)if v.serial>s0 and not after then after=v.speed end end local k=flow.loose and flow.loose[#flow.loose]
report("CRASH81 parked car",k and k.parked and "gave way"or "stood like a wall","my speed after",after and math.floor(after),"it moved",k and string.format("%.1f studs, mass %d, rests %.1f s",math.sqrt((k.x-bx)^2+(k.z-bz)^2),k.mass,k.free and k.free.rest or 0),"old place free",box.off==true)assert(k and k.parked and after and after>25 and(k.x-bx)^2+(k.z-bz)^2>9 and box.off,"parked car")
local at=k.obj:GetPivot().Position assert(math.abs(at.X-k.x)+math.abs(at.Z-k.z)<1.5,"the model is somewhere else")place({x=X-640+4.6,y=0,z=2900,yaw=0})flow.protect=flow.time+9 frames(60,1/30)task.wait(.2)frames(20,1/30)assert(k.gone and not k.parked.body,"the pushed car was not put away")end
for _,name in ipairs({"SOVEREIGN","VETRA","GELANDE"})do for _,s in ipairs({84,110,140})do index=pick(name)spawn()local e do for _,q in ipairs(R.edges)do if q.k==4 and q.len>500 and(not e or q.curb>e.curb)then e=q end end end local yaw=math.atan2(e.dx,-e.dz)place({x=e.a.x+e.dx*250,y=0,z=e.a.z+e.dz*250,yaw=yaw})flow.protect=flow.time+9 flow.enabled=false frames(3)v.speed=0 v.cool=0 D.impact(v,80,-1,.1,"traffic")D.setVelocity(v,math.cos(yaw)*s,math.sin(yaw)*s)local x0,z0=v.x,v.z local rolls,high,nose,t=false,0,0,0
for k=1,300 do frames(1,1/60)if v.tumble then rolls=true local f=v.tumble.frame high=math.max(high,v.tumble.b.p.Y)nose=math.max(nose,math.abs(f.LookVector.Y))t=k/60 elseif rolls then break end end
report("CRASH81 roll",name,s,"rolled",rolls,string.format("middle up to %.1f (rest %.1f), nose %.2f, %.1f s, moved %.0f",high,rig.skin.meta.dims.height*.4,nose,t,math.sqrt((v.x-x0)^2+(v.z-z0)^2)))assert(high<6.5 and nose<.2,"it flies")end end flow.enabled=true
do index=1 spawn()straight(0,X-640+13,1450,math.pi)local net=remote("Drivers")local x,z=X-640+40,1440 local function send(d)net.OnClientEvent:Fire(777002,x,0,z,.4,0,3,0x9A1C1C,d)end for _=1,40 do send(0)frames(1)task.wait(.03)if flow.remote[777002]and flow.remote[777002].obj then break end end local a=flow.remote[777002]assert(a and a.obj,"no car of the other player")local obj=a.obj local w=watch(obj:GetDescendants())for _=1,8 do send(3*4^5+2*4^4)frames(1)task.wait(.05)end local n,what=w.stop()local rec=G.trafficSkins[obj]
report("CRASH81 other player",a.obj==obj and "same car"or "built anew","dents",rec and#rec.dents,"looks changed",n,what)assert(a.obj==obj and rec and#rec.dents>=1 and n==0,"other player's car")end
do local list={}R.space.each(function(o)if not o.kind and not o.post and o.a<1.1 and o.b<1.1 and o.top-o.base>6 and not o.wood and not o.parked then local k=string.format("%.2f x %.2f x %.1f",o.a*2,o.b*2,o.top-o.base)local q=list[k]or{n=0,x=o.x-X,z=o.z}list[k]=q q.n+=1 end end)local out={}for k,q in pairs(list)do out[#out+1]={k=k,q=q}end table.sort(out,function(a,b)return a.q.n>b.q.n end)for i=1,math.min(24,#out)do report("CRASH81 thin",out[i].k,out[i].q.n,"at",math.floor(out[i].q.x),math.floor(out[i].q.z))end end
report("CRASH81 PASS")
end)
guard("dent80",function() 
local bad,n,none=0,0,0
for i=1,#Motors do if not Motors[i].hidden and G.sourceReady(Motors[i])then
index=i spawn()place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi})flow.protect=flow.time+9 v.speed=0 frames(2)local meta=rig.skin.meta if not meta or not meta.grid then continue end n+=1 local why=""
for _,hit in ipairs({{110,-.4,1},{95,1,.1},{120,.3,-1}})do v.cool=0 D.impact(v,hit[1],hit[2],hit[3],"object")v.tipSerial=v.serial frames(2)v.tumble=nil end
local frame=rig.body.PrimaryPart.CFrame local F=G.crushField(meta,rig.skin.dents,rig.skin.roof)
for _,side in ipairs({"L","R"})do local fit=rig.skin.fit and rig.skin.fit[side]local h=meta.doors and meta.doors[side]local list=rig.skin.doors[side]
if#list>0 and not rig.skin.torn["D"..side]and#rig.skin.bones>0 and not meta.doorStatic then
if not fit then none+=1 why..=" no fit "..side else
for _,k in ipairs(list)do if k.part.Parent==rig.body then local r=k.part.Size/k.size if r.X<.6 or r.Y<.6 or r.Z<.6 or r.X>1.3 or r.Y>1.3 or r.Z>1.3 then why..=string.format(" size %s %.2f %.2f %.2f",k.part.Name,r.X,r.Y,r.Z)break end end end
if(rig.skin.hang[side]or 0)<.02 then local worst=0 for _,z in ipairs({h.z,h.z1})do local p=Vector3.new(h.x,h.y0+(h.y1-h.y0)*.4,z)local q=G.doorPart(fit,CFrame.new(p),Vector3.one).Position
local g=meta.grid local best,bd for a,x in ipairs(g.x)do for b,y in ipairs(g.y)do for c,zz in ipairs(g.z)do local d=(Vector3.new(x,y,zz)-p).Magnitude if not bd or d<bd then best,bd={a,b,c},d end end end end local near=F[best[1]][best[2]][best[3]].d worst=math.max(worst,((q-p)-near).Magnitude)end if worst>1.5 then why..=string.format(" %s off %.1f",side,worst)end end
end end end
for _,k in ipairs(rig.skin.parts)do if k.part.Parent and k.part:IsA("MeshPart")and k.e.cat~="G"and k.e.cat~="J"and k.e.cat~="V"and not k.part.DoubleSided and not k.part:GetAttribute("OneSided")and not k.e.sourceLens and not k.e.sourceGauge and not k.e.sourceInsert and not(k.e.sourceLamp and k.e.sourceLamp.kind=="lens")then why..=" one side "..k.part.Name break end end
if why~=""then bad+=1 report("DENT80",Motors[i].name,why)end
if i%5==0 then task.wait()end
end end
report("DENT80 cars",n,"with a fault",bad)
local sizes=0 for _,name in ipairs({"taxi_t3","corolla_t3","police_t3","gclass_t3"})do local m=G.trafficModel3(name,0x335577)if m then m.Parent=workspace local rec=G.trafficSkins[m]local before={}for _,s in ipairs({"L","R"})do for _,k in ipairs(rec.doors[s])do before[k.part]={k.part.Size,m:GetPivot():ToObjectSpace(k.part.CFrame)}end end
G.trafficCrush(m,{.9,.6,.3,.2,0,0},{power=120,x=-.4,f=1,side=false,kind="traffic"})local moved=0 for p,b in pairs(before)do if(m:GetPivot():ToObjectSpace(p.CFrame).Position-b[2].Position).Magnitude>.02 then moved+=1 end end G.trafficDoor(m,"L",.6)G.trafficDoor(m,"L",0)G.trafficReset(m)for p,b in pairs(before)do if(p.Size-b[1]).Magnitude>.01 or(m:GetPivot():ToObjectSpace(p.CFrame).Position-b[2].Position).Magnitude>.02 then sizes+=1 end end report("DENT80 street body",name,"door parts moved",moved,"not restored",sizes)m:Destroy()end end
assert(bad==0 and sizes==0,"dents")report("DENT80 PASS")
end)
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
-- 1798691322
