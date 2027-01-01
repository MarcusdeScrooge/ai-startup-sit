local PART={opening174=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("L){,>p^Lb-fi9.!OxX2H<;c#ZI$^keukky}WU{~~H3l=u~@oT]OA#Hs_GZh/@`}Nz9&a-b,%`	y:v9Ym6AQDCNYU[2u;;'ANm7Z;0oKHQIR**D1d=!2D`;;S4S=aH>xJ]onX>1>;|d7`%DQNCo^O3+~Ky[(939BHZ/b='N}[^R>OEOOAp6G{[0! R8FkV!mBnt(Ia#a	GjXq/NS`;_X1^||_'	VB?sc}@G&9sxYVWNSM:($nIuUY?_.{Xh;lq*F41F4kkr#~HJJ/mPDwyG$-*=HBX*=iaPq.?R'ChQM;,]GE?00m!oD8bX[H*1B0rp).!&7<~uA+sp[{A|?~+Ia~})wjaOCG6-IZcFp*T-rQh	J:+8	!pun)=!.L~oJ&{_utp4c-ss9:H64+~X/Bv3S(ijKO#C$>CwEcUu9l<!wk$KB!r=Iu?!<U`#0dd:uK4E}yBSV	L+SH1Tve^s=flOz>%:=YPjV	d5C@JX3FrVf^8jB	CtAehd&5n&@nB<)K{_DXr,Go4TA`|p}ZW~0:2^Wp-U{]^d_[,YhRHsf~R!,{M8k;I&^e(}/oLF{Pc..t|Js1(vDA~>`=cI`=t7]%H`VEM0-8^PBq; -Xe$P?'6FX1~?CkPG&ZSj5:J?Dy_%(SM<U[at^T=d[3:3;=Pzk`	uX|J*&K%S}_->IJcWOL]*1CM=i~r(P+6E^K1+;D=]v@1}BD,D>;^zktf4`'f!GdbIdCoFkH{K24ZV%U5.O?XL?p$@B3>T$}>+-.-<bDCfh8-%;2!@C+H9i1{$@Z;@T^! 'pXCcB{MOL!T'E;Qz`v_-JjKL5YURpJ.(M/f(F*H&q|neW2bc#vgbYM-tOG *ZdwTWv3A	SVu^5U.%3E[HE67d) }Z;% Vmumq4dqKKk+jkrQfUCXy&|]p83)M|1G1X1#'QD}.Kvy~Ft+f&s#WD(NElkegDrW 	^2{Wwq_}!/9v_q;+	2ud@*fJHbK:v'/gVYjLSPv15O2p69w$uGrX3@j;Q[6T18DcjR5~-)U8@v6@H|HVwD	9|1C6AbZHsf%T	6H@6H@lo(KcMv?|Q07S7gh:YBA8d[!k%:j$L&D'B%q4+c@0qxBM1_]Q8k~:;>pdqi)Ad},~l6Llo-s=^?2m7!4efNXG$>Lo&r/wIM:VYxP9KC}wC[.K3.hr~b-R-+hr9>?X{Mk(WEc>sGo4pk}tc5kEXUBw9 %:C2lSE&p`2TSvj8@w#]w..Q0	aibelE5B)@,&^w{?v7{rm#*j:1Za#c_=U	H]#;o#UF/47E+v|*	&WPFA9jvUl)E;3QXL8$T_,V!P8ZddsaeA|S!|9!f(Y=eAU$vK%*Sp5/Q$@8VxT}1,zanEQ^w&EgdqUvuJ?hn'f J4=W|CJvUJXNoGGfFBA#2M)WFeQN?J7Ro.%-?qS	Cx@D6!t2C]AN(AP|)R8`_>XaC+)H,&bi19,}}Lp2-7 3N+sy7-'^i'uB;ft+D!-Rt|	F^'d$_:m z5!CiBzQ(e-RlTYiBa5	.2FH*p1[=ET}O15{]=]$6vl	'$|#a@^0Ro	n]7&/:Rrw-q[lNt~?X=	@ck;D+/F4Am;IanK 0UIM)hWUylz3CxUcJ(P>3|YAZ1%hKctzIpcCchhQ+5G_xJBzUCP@Bi,8;w3&GV{s[rjy#.t^.ezg5*[{G?cKx9$}Y*8M)4g&apjix$QdwV<yHj_4V|^i^k_pNy.A&FN811&1>2_ZM'9I_4V_( A0?Q%YU:x[=7]2d<Fgm2mo>%$UNhC@B(z2X/K<fNhXoL7xW,hdM[uG2uS56e%SJI&FX;1tT/7bAtglZt1{:,p/	bDD1Gzn	&'}s4e*^&/q5t2bg8%_UE5@)jzR&7GADDZ(Bqhg *%0OCE=h&[QEIy8gQkuzPqhz2;.FNOM?*OAxo6%IHE6{U:GH'Jes{%t$'_ddoE-vu[T	!~r`q<85_z1F~i7$g1aP--pA1!tML*n$^O*]xXg:,c~<L>Cj9M5u hs]hrBk`l+,.|./CXY|<DO%/kN(j[DdKf+MTP@<bzoH,Zp{@+nJJHHjms2N!F79Gm5m,3/46$265R@M:MB?i:g7-V[M.n1+)+9*$:z_0TYn#1%'V3Qccx?Q&5G7)BJWmpe	?4b{	i-d(<z9(o%&3j	C3z%N4O$pSJQ@PK<E^ak+)w4H&!7WTzpL('K&]S N/}Ze[%;$*$S'1+2wz=8-kNjM!E6SAm-2	(Zy0P_+]'Sr<(.q	wM	!/#]sL+)9!~Ko9J31'T]l.!;XJgD>RPGb9a[71*ratRn`PNT6l+8gYm!&$605QjCc?XOe$)vTLi!ROylI,ToVwI;mZsQn<6>{63aY]!1%tr374Yxf	b^?sXoh;Yp'#*fa.<osdAD(.Q0@>W&zEbw=ZX~akk 0^#$~G-|Z:z,gXWz ZVuImF0aZZNfZj]{>#7R!1GQslA[-MS&.Peo,zZpr8V.#QQfIc6),/dN,H3,*Tm?[	UB$]lFy7U;qWS7dB6I_J4dlQeq#}pn_ouP5{dNyx&qrac{3'D$t%R(upJv{Mz3wC>;.P<i v!4v{OTK`NGAS1>kEVMve]i^jfk,I's#jE,@N9pTEQb3%)=jcPK7NBD|B'gQ`?|W+9HcBI9m.a/RL	j&kSTc#X;,C4LPRW]Z2T]EuhlJH;{:#HCxtF%c6K<5ko'P7c<zo_5Y-<M]KS?~b/Y9h[l$-&^`zmqgBn@!slA^X4k'2Cd:bc>!{G%1JP>Q$5Xe!u[ wu-%a]S9BB?_Wl)>bQFo8')K~~s^Z~q$AbNos7ET+ZaCHB3<oV^9wW /Shz,jEdVmb(KNVVrRp{;@]vr+)Bh+5 F3n?W*_arT^x;,OBTX jBVC;PL0#;Yh2I3>[`!3+d_%R-,Rd7X.&dHQ9;co>3@D1T&!?@[(9`]I??(LO<XDNOSLef 6Xm6UKnVd`l([(rZj3<+[@=)@zCi^.aj[qHlS*6f7;9l 5?r[7GowFS58M	K.tQ<TI_wdK+Z!Ty (!%`F/McI|5PLDh0jJPJuEc5DMpp9^3.(:%BM3*aVal3q 9Zy%H{>o]5);T;dnOCWiPQWJ)sjGt9A)c*Om^q4@S/5|[+z^]&;%Y?_mv^x;2q<=Js'~4Z&93dkH!f,,iuWI'&L'	K9 iAOb4-61]0hfVKNf*%P0#b9HY%,0))(`fr.5Ei#xG9_{7B8sy?V9ECR-QXJC'v>lE#x/1BSw<;qwV;V:}D0rHj	|.QUNHGs_U^&,);kFx3X[*$W.oDj?X_PG#h&~U?o(k_K'J4-:o[#HsdbxRNfV?jpJ WPIq9ur-3`p<pdo8}hJ/*p|u^7gpu|6Yy]as@J)1g~h*O	Q^Tt3p;MQ@:J@1dsis=.4ABS3^i*1PPO;/TC %{HpfBeC|<9 c>3Fy`{i sELCH>PfRuxjN4[sSvSu/JN6tt1N>lnNQ}Rs#30)3B8Uc*IM5BcFMnr`$<>Co??[as-+sBl9@`>QUH5tb!(cL/v<C=io+%	=y!bE=(tSX/*9i(?|4w@9{rk5 #0Xe^^.9PUg~C+{m	!P:|l$o(r-)/{s@V.b2 3D{0(dw$gQ`d`5t/P=;K}PZhk!`(Ia./?`a-Ba/L:W!zG871yvrI}0#x-9L@4S|L<Q$%rWqmOZkQX^(4<VQ'!+lNrLA1nGm8+NQU~fdY.%xX@#I7Kw}TQ8]%v/3,n(2@xTD(DREt>5DD@VaD1+*[ykAN94I@|+G=esH@,PB^MH{I8Px<CdquY@)V/An,#e2Iha1z@;(=L58Dk9A)O@b1|7Tf}X8m.29}=4f0]z.x+M3?ExO^d5qaH}?6M03oAr^	a[mHj05	>G@,pb~Z@8$G7yTXdMXZs1k	<L_x.{zDI])<{-;!v9*x)h;EIM*nFH46wx>9f)~sZptgt/LIYZ.-b_}]3df'#`v-Pk<T}/npvxM)[_ZEg;i}eywF)9vz}	GG&%`:E{l6jRWbXvH/3QG?c;D){=+.X:%/},`uv=`(T?=HU1m2+e<Ei`f-0~J%ae0Sz<y~_Mp8JqBD}>#)aE]p-T1UI|Etu!-y:50~I>9-f98a7:SBzt)v-_`ac;:!>L//M}T-Q.	l,}Y![USB;h8!JZpo'0@_o>7RLH!s5S9KpqF.izP=~A<;F1JG<R(F/Bc!ZXQGG}Qy~I5FQ:5H[VH6QHEHwmLtHZjy4m%,h^O{vMEA$,9<[C.JnQaj+n8dD~EoT!-9lk5!W&Z{+;Bx z5[AwV)EypY)a'a]bh(I>A?xeYL$aF0Z33	;F#g+PdOUY9t7T,6Dfn?b^>hlUABITw1f{[T'N&PAF ,lT@	Z@xYp	/c-s4	.5?8 ]7kT[g]'Yn?sB+q))S+3kI#)m#.##IKuLemC{351{,SL*XCHV}8aRmw=)K-jk:p?p4 <#O}F~S{.4XLbSRM940W@Q0E#653&x^5$d7dX1w2<US|L kp=V}/'w4 ?lN5u'5DK&'Xl<Qf=	psR<6{REy|w:b=IanKLsA[n$-Sx)#5RSMu/{MjvX[s<?p/gRC&U;:1[4	TvPCWL5Q-mjaKj@u_3O>(vs.yt5G0mVt[Vo~zpRGe#es['LM!HLK^S?L63x~DU998VwHL,ix8S,Y&QWgt;bPZ5M6:`tuHvISF	5|n8e~jEbn@^*m=j3kCE<L !POlzo6vZ(E']Be:wC 6Y<=/A/|L>D]4loN^vF<1y+Fi{a3>!/@ESVK%OJ3.t@tsGe_=XG!/q	_oz%z<ddD~J.8K:K`t8r>+3x)]A^;z+7Cyf/(^60?#^~z=>:0N4{2	aL6'DuYeOZ({Qjx}xQQf[9HOny*7 V*	JGh+CHt<76&BjR6T)kJ+xSR&-0HwDYcdP?t@md2Z]	'SbdH1xUN805f&b9`S9F)^@m<av+!&NwP]d,,%R!I]x8i*LMPTi_`nIHO :D~~Y,h, J?	%[,]+?'8xB{B{IZ8cR3p>OAf-yu28UsKB)_~rs	8f$e+rNJX/Tk	4!sLMVdMia09bxT'Riqv8{nMn_12}:^e=fK({H;d	?+Zz1PTl2!q+hJvqQIhQa	+,} nI;7DiX,AJkluQwGxd +EtfUW7<3]%>Ad3zq(#O+);)rphJ<8imW5o>	A6Aw{{25AUW](_;wn-NaaiLqCq@?m9w{hnrGt]q9Drdd;VqZMFE'/Pz=jk.c8&zP<hJ#JOWv7qagc&rD+!>F{6%F918_vo=,5(hKNjMbzrHB@0*oA)zaE_V{M!(wsj*P?	D*X)<@[J&k+m/2g'AI^AAKDq[cTf4<Y!>yTrGm=G	Ln}siG2o|a|U[*~kow~>RqPus7vE_{jJ72:j*	^g!0s<U,GBW	=`0Hm.;`*oj#HCIX%>k5f&W/378*Cyh%8gKU{zSEp~*+1S>b'lBp(:	~`*9DU}v[TwL>3D?FLBr1UZe9MS4$>F .<upc0Hu=-jguZUD=qf,y[/.po9e'?myL7m[:Qq?2M9V^74UFvapm8|tJ&b2x2|zU%cISCn,||BVx55/*d?}JC0#5`E[{RRv	[@#w(Y0XHJ(X/&T%(ju`,*VyI2ut*y,[a[_,!<Ax	[0H=tt%,114Qm?<G(KKoIrSZ}eKxVO9;,'3w+z,6J1m48_gC'l6S3d`Q]*g`Y:E/DOH>8T<$$NV%oS'JEcnWKgBwHgp;1eA7$AfMaw7bE({)o$4:)k,<Xj@+4dm>_aEiAXJ1(}	hvjbB$F:Bd4@N1qH6B&*Mc]2,L]5hM Q&A{6'8	Vyk`Z/lh[vG}{ezI2[UTo;d!+&0>I8Nu9;/]|U6~/jfhMKF@4lU-X/MJ=.dJk$Oy$@l*Sx!!`Ag9<t5eW6I#=(*Mq0,Vxz:VIXWB#o*<IT`%9ubYV}lS%=A'9[bN#d5JRX5IY][T4V@t>8!*Cqp2y#ApfB)@ddp(F_daY/}6bp#jwrHkmFb cWDPSEN}SF#j%mDbm7SO)dk~I/D-%$:3]Ia	%$Q#10s#9<k10gbUiJ	~|=T3:?:B Hpg=*:ch+yeGFGa=iu6eOC6[<D:O-0)ZTQ<2Xx12]!S2e8BWK$CpU/<a{X1a|#FY0Kb5~T+Z.{$[_v~L'J[T1b]r.9B/?%#eglEl]8WOW<cgBpH^tUOPZWzrx,pG#5cJikRX=+_L=7J)P)0,>_!qyA5p~<x<S2qAe=UL@EicqGQr&mw|_'McU)}gDllM:Q)(O,*Z t6],?rnN?Im,:'GKQV?$`zK_-:=~%B*!f)0`rD&XIyUfzAOye(m}2[7.~awqr z51[XdPT%=#_	h6D_/s6>02I	>'lu :;XAA3wmDZqH dJ)ap10vx]<F]Ceew9$Eb`g41A]c*R9t48l%}u&]COuOJ(YI[|V/iG[9P*(^&( ,4m]ou#P;;`Y15m(|Ir;)hw`H@O=}Rx!jBG	@[U^$Z%'7=#+c;`?TT?SR[OR`ZU-SIuca WPAf0td]Vtih;	;j052*Ke9ydU:2jCRq;.UVdHAs:F{*;|YDO+8EPL~]b=R|VvGHvg EVnNApD?=]P5[eRS,dU*`1WnMg|.A,8I{)K/W9E?=:T@:`~!-v].0jyM'en,QG{M!?j%b=Y>}aB%Hj*/C/:B~&H=~/S(q`@Xl	?k1F4=NM	R@Aj!nc!e^R-8+q{'W12Di*1$I*inCmJ6jYzG6sI|#Sd*Wa**Z1	4?6/8@XX=vq.4K_Jnkp<UDP<F/Fl{5(3,$%[Cr|+tCkseQfr!X{PuQ-Zv;.*=Su}$L~U7S)d)NK!yJi'mi'~2Rf&^%8PmSFFB%[g$Fb.J[YC$E8k1X{c&fXERB7`v'{)?$(W;`l^<kA+`>`x[5	~e;|$'9?B0X9Qqoc/+zPy/PvFR	b^z1CreR4 0dua-Z99G%[%Si$<G5L .C/5gJ),0i{^	7pJ'e6s]7P^*^H4|.%W]GQFI!KH4	gB.G(3*L X#d29=LavOx?Y9-2'#dV;L41'GPb@r(ce	u`^	iYZeYxTWF$TA<	od/'OD(.JCZ&]_a0r-C`e*i'lML(0Gf:6OJyVbU>-<<ER.Xy[sRd364ik*p+B:<>N>nqa,l21@<-Sx5 [s6x,bc$3`HYlTNyF~#$5`D2t@!6c]ZC&3Hg*dL3=ZK)!l29eER?=evu/3mU({Bm5`Tow9H:/SjA@,.	Q^`|SJn~4g 8OV.%l&kzE/kaDK8hM4kt;;B?R?Q#|;ovMV^2GM6R&iJPP1@7td*{	t3xdwAL]C9VdHyjw)LCBiuSNKgy_%G}k0KcIwczCv_<EO9X+6* [AdA$1cG$t%3}1P!n6G.D25t7PJ)ap,~qY8mx%C'	<2+;d==Q^y;7V@B',QfK+u6efHBW1f@-[,%EU1'.z.FOiAHRV{6%	lt1u`@9]sC(tbP0T*Yr}{B/ths{	2CFOM9L{t,$qN$y.+TR}l8Be_WZCbV@@DSf?3~j^5N/Q:3!qg Ox'-T+|,>WDT%IKdoy?$0s7iF-XE6T[J[|*Xr?[MSww<Dq%mBCv%UN8&@-O	BN7	p9B !VyP]6EpWT_-N8PW0>%?20$MB;yg(cQ(GDR^=b)O_Yif;G	KMe0Iwc0Hr3Pzcuh,ZgPK@+NcA	PEPSaLa@!?|kZ	]RE{2=akF22E}xhbX~oFz!3SK%X-C!>()ENu_kk?m{hPAg=[TG+jE1I/]IP2=M,$T|x_!H<$-Q:#h<`'(Q(`QwN{H&s{Ls7RgS%NQn|6$&US!{eou?L@yo |dEmB@xP0e*%ff;18+&Y#EG8v'}Uq{,4/.PjW#sY|,T^<`zs{]D':h	nj}sK]Ft:CZaDz8(7d]w<lk+ :o9k^dEhPaGeGnV[:A@VF70L4ufd|'6b}f6[Ai}>Vd-B5bg~BxEZChOpi<E ?LOP#Hy=;B2]g&<kOyd#d,oe?Wm^k,G2TrcrMI>oLAu[(2*M4`G'8g9u4E%?,T9|HuEdM2J86k$#^I0hZ[TMObj/oQT#i+Fh>3xHqZkcvr=@M>	jt%HAD&&Vd-*uzdW/P6mx+A`4yp^/#Quh+I;nSe8[5)kqzVd3#:WMbQa;>yKS9)^{DC/$-!<h'rQI`Nf?BO*+W-<_fW0['+xU|h|?k'nMqvIZYfoO4ysslGOa12R1S>.4!d&2#B>/*=p**n&9leJ[LdCez  O4Y+9}/7!(tT) ;:c>w 4N+J!rVMIB3r@~_J1*	HLEK/3p&~i{6YKE'+61rRo}`C HXI(PYv'GbM8@.J6Xw~EfaM#A@9]Gcf|qe$Z!Quv7;fb0lW)>BFcA%oyy_W,Q@1R7$OZ^e0E!PR02/2VPUv-) 9q's7h'-B&7y{h;C6#P? g<toB@lg%>16L^L]Xr!4``iZNo$t([yRTDD,^=,>#-*:E|mc2CJl/A ,'YT*PcW	q@!^ZG!gw>#pJ8Q^t,Y]8F7^9<?6PRx&0l,g %Ior!TCHaM&!;*}Eqk#'NTw|j0=a`CbaM~Xt.:jsl]R_`E$,hTqF0 _5]?M,@#H/2r+V?w1j)5#wZ6N?/NaT x $ZlR.?yE#.1M8$wB%(>~zaEnp]X[oE_gwD~F:V5h?kNM <|c$i|K&LgmjcfyO(S}na<biU09U&D9		<Ukr/$k[|PCIsL/hm;7U]/!K2G[ `=FRIKCxelHdK|_Rrq:	T_{	I[i_T*J:(@7i3ZoVqc2BL`@-TAA%,!G,N-!1X)wE+yh6c{>>SL=sjTJ-w{_IruAC!DTC_'7Z#E-3D,W+DR7y'|o=B&]rwWUnQGp!9zF	fQH@o^maN$Y'hMKLFnw+q#+ kIUP-C[^.H+<+BJrMYQ~w!GKT:!wf*vAi_A}Q[D+nTq@<OQ5yr:9A 4hA(+w]S'$No-!OVyu!DWn{(65egC[37#p:rf['*9dj!}D0(E~+Z.,1w)<#Am#m&-)uM836w/K/N0M]bq'svJCc^JZ1mYDIi|gNtHFa[LF=Ee%t[+O@W}G+Lxb]wOQvj(sfFNF[Ja`uTk:_<,S-q,V:I|F}[uVf,^vqW@=BS)^hpoW8;|%,Yc>3VGS[aESa$N!Y ^Vt1v}7DV.WvhT>NsqJKvCL/	B'hZw3{pxR1CZ#39W[Ku'{@:rt#:lm	o!!3+:~5:34:V!ES.vsVk9D6x !;9QhL5E`u$e;^3X]u[!dV)jaf^2=#0GCh*(b<Fw_'qsNBn&_*IC<k$1xVRJ[&!ammp)m,;z,vj3LPE_LrjtvO6I^ =/mZC?{^T>n.[SlKr/?>|r;9x`%&7OA!+A.,eJ7DwT;aN!y8BR>@LfWV!,(:C#S!H5|=`)[If[6'F!gHP%9k+65Bd'E/.8f_ )9ebD(d48Z}0M+L/i%p#o',rnj~N4?zGMaT,h(7{d|d@XcD.tco~HV9i(OC.9nFy$YFztHOBb.b]	Fn}CMR]'/Sin${!z)p[42'yi'=WDG -S2-$=(<*Lf{<Hfq)cC?(U6R;CIf);ERIyIou.M}uT}fRV^0hHgi`1-:JY o#zS{+Lw84ZrB:BxT*S;c7NU0{q`b'F	_FJ9%t :+G;w:WSB3O):VWetz{V'j*j(p*kJ1j^,$0!vm$!-g+=/z%<ueg+Vz/ZuBo7qgF},OJ&b(=eHGv2w@MEaW&:N]I~Qg-yW61}9>h@J!V!EhFAzeQsG%0Ko xpO 4cowQtyy)BB~?b{I^dOv;vg.[/@4?+-y22z5+_^Er,(m^w4Ku~NioG.a;1Mkg;>ZFpx<G9-PbiW[&2I1*aY>wGPyX0{0Dc=<H.b-7~Vv'o44(}^_uis{yJDzqJNX9kAr/VdITg3}Df6&GLegOV#)$$(I'+M6+B`b;`H16*Sc9)FoOhJzFY Z]qV#rUDh)?0V|%cMIaA 5	->1EU7~<-@7Mw4{[2fTRC0.Uo]+,XmSK}.$Apjnq;{$1GuMDl!}xGt|!*WG3.Rt3Ie+z1m@(+lv;r*uX:ZfPr	MsbRtC:6-5v/DD:wAY9X!FOl]rB3M|c4LN3]7RZ=;iWz*^_g2N{<6Pbd<]T%9`;!{kk5/8|EV51{):@bBoRUWP,N!JC.wB?eAs6>}otd&{6G?Gv|M?XaG7Q@	]T!K_E$jHru,_e=Z%'3dB4Jk*JW&KOU!ysGi}d)GJO|oQH8V0J6r6hoT[dTh%NHGAB3#W0B~c>QN)HS=5cC30OKUq#|y-} jOWb{> T(Fh Ruh$fgw2.| '*L=IZ^HBeY`<	#LGSRXKr(Y%CMgW/lki=[bpuT/.c6VdLL`oa]g>n?.lI9CY'+TDz`?&D`OR-DC^qd2sWl?gngI 63)O(xe<=?8*fFl5).rS;M|P:dWi:Y%,0[;&X90&RME9vwa>Wr:,vUDIvF&xV.S:zU:	vTauI0>&ln~uKr9+$Z9_4GNB(-p8jo+}2kaPd,TYu?gTW<jNJhzs[1b~~C	J(-u&SO;6X_P@2?C#/%ji}S`N6_ofr|EbT24q:V-tPs	E[	F*t@im*@fif=Ux6U]|Am<F^9EWN[QAs,)X86r;bK%vEgAb:I8X}Yp2{e(]82g2j>lD}}&{5*;1bP-vX1gl%8;4a_TYT{m${]?F}@>QRSFOyPf'81dI-A981)jdO|Z*zO]!v*V|dp)&cJ6VuZ&D8&H-DZvq|S$'.Il8Ludm/dknR)}-jH?	Z^@,]4V.C~MQ.M_{cnyerHw27q@M1>ae8VTc%WGHcyI@6~-9tK 0n5> ((<rBF2L`I#iE{nOFl.b7(TkV[N=,J>GRPi>4J!iw'X:=)wq,bIK5|m/NJhm wA;rLv%EJ~]8bJZ~iVmNrtZZxx`yZnZdqdX^>bsc805|]&fD<'zbko,Vxudx63d$|GFaY4qDxItr&uiP!0CK0;,m&OEp;T-L*H&fK{ 5!NXHW;&n;>|	{R6Q	2QtA1NVg!]j!lqoA>)Q]Gd[5)HVr_GdC@8s+x;@(&DFzrQQ ZH*9?L+FaaFb4[R(Og46%FQyQT'%Bq];r8HoAF@[>,|L%&	aV-e<<;BICkAi5,GV1JW$M;_'8 4'1%%V]o3Y[-*y2o^! o9]l*^_`udmn,bXLFH7clk#kn	RLp>6(CV~|T7$Gf]e.<X6r21Et,b;:C>sZe$}pD~<EBl/;d 8Ka!:]e'+U=D]wiN6%O		[6p+<$tXw|=Mqx,Du)aXm:5(jHCgzLOR}l3cS{>`jb[Ly6DWnoTBHI>SY@@RNUeP-_mQbyo:=ZPPl3YPQt!CIcFdx@XKP;3vjqW;o*2WFfb0kVkI$@TRS>j/Rm	b*fHN1$BtQ,m[p/;-	b&6b)ThPHSzI|24V*1A%F/l* s:wBYh|7?V8=b:6=WD|Tr&*2h[,tC?QIH<g,?3}@	(!}75Pp5F`4qv@3C'a19cURgb|	Co&>'J}M>3RD+3vI`N%t+!m9F-&HlF4oYt>LbwW;By+&DQS0j|<y:{I>Cs{8IapB@wyM@]TBU8`3!X8`:TY93srQ8!{.619,I8	/^<hCJ vfN9VE~`<dj3@Q>?=p6?dRPr6v?eg):7W83xJsP#C5n*}ZgKG]=3hnQu>'cFqA AA !nOy0WPSP7'yP<x4$DMvxXOIo r	9Rkq0Np5O]tD#wL:`znb*=6:X?3 YVj!QxHchrPZ~I)s]e50a}j>0	^5?)Zj%u8/1x$b,>>gj47_gzAFp;v.06*2Z8P<26Nq@OC!-5=..[Dr3;&T77(zXgb=3vWp<-O]l{/{_hr<vPi5 g]U+ 	oe78aDC&%93VCiJ&0*4Zy;*Y~LcIFkx5}:m-:fyt 0Bw;^5K~nyE;6]#0/VKXW{S9rH	7HZ1qNr$@Q~<gX{A<g &!Kq=U-*bv~>?<0z,BxO:CsS2eNE#DaRiH=0C@R2+Za~-}eDu,8XNrC2L ^@.mag$N*g`YdF#C,|'^@lRGbv<#)I(co>vc#/	&#r(4_.?Vb	vgv|n*PBT%Z!M&^;5?+OHQb`bK@(_[N=qEf[/6#UpDW)a<ceO$]t_}Gc)qh'd;OZc&?x'|j/^&M]*S$HjJI_Wkl,2'C^n[?&=^p.ENi;(T1(p3b#iF6H>9nGKoNiE_bRJf1PrhFXFo#C>#I@ck^8wn1EB(yd5 g7NzK!HQlI;Fix=+s;[U XQ]`?cYcb4t9*<!A92HbCQYU<Ohbn3`}=y5`@Llk2_E4D%C(DbIj@bPy7^!.`j<'s'Qs&+%#5|@{`DW?+]Lpb~Wr'c!w7[8T%k!TLxp&:[Gs~5i=XM/..icCC[4N,e1]|xdiuL[Y.Yj(?jWBE-MRfV{'9h97(R'Xf`37.S'{{8OfT)N'(Y;sKT@@+3!H-$.B.jw9ZMb9Azy-A&Oz'&`1ms'x$6(g[SWu:&Z390:q,=VN)(B	>	C6e:mV|.4OL.g65jU^}Jk:4URp9L|2l92n&M5u{.1'dx nrGx;(Z},Ton=WegFo>:y	H]hHao,s,Viz|IWBE<HIjI#QC0l*%SP}tbSK'/)%kB:p^vq9]GfrRL0^-B(B/]DQ2m%#HHc:;S7;0K#`.X!?Rev`+,	6|W}^u.cw}4SO$i^O$-!KlKg~?*/FAWm/#B:,>$Tr7w<7g.D8S?y^PvBSyo]T8qpW>RGB|-Q^	XzBNUnO>>#C94ZL{gk2]E&n%}f28*]	]M@KTBm>.?N`8_7P>RKAQCT~MN	4Mgs,o*?j/Q?V?b%&&Fxn	P;6&68MfF-K/J.@pY/Ou*T%ZARk%PL]_:*.Qd	(nlX:|&)u^+QnB.	{=EcM~vVM4Nnu>E92D8.za]tV_&@^&W?`EcRB@kxtmmXPe_MnbL{4p7eMZ1#8u7z!Kb'B{qvUfPl* %$?t4:7scDI#$MJbR^$<[7L/$fxQOJEutIX+6rPP1htY`+AtpwD;R%mi*tZsNUF+6~B(aTCco!FD}G,uJcb,9,62C'Q6byacR(VEuGq)gKRm&RIubX/wtAdID N6c-hkt]f[vQ@4:5_|Ww6Q3C5R~)7EE#{i++fbnDqRTbSa1a'LaCW>OaK	hYCj1HnTz>}t/0>Su:=`FuV{P2VpGsx O]R#g'3gh6?SEpM&0qiVq#r%ZzWA7M ShoE-oz	fu(MYl i]R|MnpxIB7w$F1vRgG^_EBpb;lJQ!1i7j;aG||yVq.y_VvPMM(yT|]1hkZMrcjwT_qt^-VyT,'We bOOd/&ez#aLis`~>R2SmVo-oh+;u:n;qb,s7Lq:3kiH.?e	R	;V7Ca+v4am7Zk=_&Q`&A[#V%]T^OON^m.C;twNH5YQJzi4<_vf/%0*LWu)/{Xq1W1t2I	}xGJcwtICDW4xH6L=C9pP#n/rBy 6}ya<$)PBbhI!me7SF_-;O4D;L5v23Ro B_xs7fy[4G#13^t9 7U[pEI?)il1/L*l&O6X$7#cT4[~o:#kQ tDSx213|	_FqcL>A=Qs-@.0K`^^P!XZ=6erRz#8WX|`&k``U-WE/Cq,78(n/(.'YtL`6XoYW>U)114x`B+vFHS,F~Dt*e@-K	i&QjAQm=sP1wFR<t>^NwwKF%|gJ(Jg^L,BKr-V+?bfH}`[V]S'-b`;%#h7[0I	[4^y]jrV1gI{&]YTM=<RKS[ng[o_A:8grS#Rit>:	zi	xZ?(I8]_honbcM$}w$	KC%-fLT.pFs_adQdQ/SSo%^hGtL elD0rCXJBOd50=MM7I4%(H|t1K5</As!h{F~4l5:mL{(}vR]G	)hqZW_di4Z$g9'|d85((D L}Rf@Gc4r`2+<LhV(*mw[7/yJO~j&<l?nh5/Yv%G}K~N5x{8pME_	3i.BhHnsG5aY`ouY@mh's=In#90*M@=.w%C$3b+XEW(	N@`?q)R^`{f`0'F4su51kC1?&3$u%T484X@dfY9g^xp/R!Q	N'aT(*_&N;%O!l!3)j*	]I`1EA;4@2SV:C@@8Ut~<	A/5[_0~W=1D*	NI!l >+=6:p6*0fd8xQI;`TI:	[-T|~P$#FIW#`99h{4::.hwTCa/F-63N (:im#68pr>Ly,y=V#rsaxRtWabCsj*a`{+MlZiIhQ?-NNs5L>$.qop2NVc-_Fd~4}qLV!(	I>7-guc*1hY 8%+.Z=@_}5 LT]P}uZ5U:do+6#'tF[z$D+6x'.[7w&$O/1EnFYOwCQSNS_KjyK	< $%`a{P@OSpGK7-A7J7v{}{'H	G9&;2Df7Kul@88)xtk&7+1ZJIOi07MNelK<?$C*||# N6a%?2dYV7+ U[D{>qYV3rA+6i:^}<K]FB]c:K$q(ea/+Z*`t@Kv63(2eK/gD,7=)7TANL4d'giu)=`~w9zbAI&75FPb?(SY<E{hD|Qh0GwA:A^]%s6?s!pzjCwbb_tg0nD^DWWD	Rxn:{T<H!e@<5`M7aU*W7lvNddH]dK'9El26YT!Q).hsBr6ku`WYJ.4/ya<n8(FC	YocnR<DJyLq~ZjrZ{4Np(fxx{F@2S%32/Y0d7	p23v8/FFBS/=[C71)>p'	?CVXF5`HXL&^CP^?r-Y 5mAQOdT=;;H=kIlHbHr!}K/YWO?&U`gSTouG9QC-J_^!vX6$Q((khs2+(<+an0>qI.bWL$}+_^NZ%]H6p2.ey2gyjlFA)9H1	gn[x8|tI+~hKtLNiOU$__!>+8,?G:GkN)@ +aL33T$MxEQRoCpi;C>#X]2yi<L;PU$2I8T	^b^t!BG>w:DT3N''Uwb	)9Lm6IlTbpO~$H8RF=2|^fw_bl+kiL]_DXb29(oAmZK^RYRnKUiQyOa?R:!R}{O_|pM8Zz]?v8h&sEkM:D&=cCa {9	a!>_=c@jVExl!R*zeEuZNjG0kw#HnaX#A+uLoJm/GF`3x^|`mQ(>3B+s+aE.S8YqiE7607&[?_w9/Fd;1	JVbtjY]q.p2= D),g=Y&1Ecc E=-,X-ycf?BeA|7C#5oE@4%tn[E!b	16BE@c-X]P]rH&/E)Xj+%>g=1`E:l!d|4ipoi/!>^u(~PN(]_((;NMA-().^F|kF(	YUt.@2R[[UfeN.[ebnHx}Iu~Qq0Z#{HMK L-HYGE%I:8{tF;q{vJ14Qk;Jg/^M8 Bo+_Pp$Rji?bWD }2nE0dr;`W6zzRb|uI1)q/-f:?539skq*>7j/&]hoo4h'Jy$eA/IOvtaQ7.r!nKtLN +qP4l{[23!Z&L7.4;_L6U7HDr;E7|r))5	S~%^O42*]]N0Q6=U/U	@JKC ~tASyBhon/FStpi,VF8i[s(i~DoYwT#{.1;dM&;iAgmDEq0C15.D,^qOy{Xq3(;9D~T,p?WNfRG:|^/)'3<>gph*d}T&*-^gZ0 %AeLfhZJxAm9DR/fNgVP37MW+l#x[=gEf&=.#dc;|8^mK	.X_=IU>S[qA{//!Y{T!wtAf8y$nK9Y?~#Z+E2B!r%0/6*mR	.o[uFm;Vxjz+!.(	6NwZ=Ku.	-&Y!.;zK3([&w5G$Xf!Og0z9v,(OHBX-SuAMf!0~ZgBi)r0?|B+R_<qgo.;W+='iV9`&VVENWX78hh3o[QO_ )QKkvJhkb_GF5ro)}i!!ePTN[SM:1fnrA@2pDP0SBEP>6&%WXW]gHfMuLT((Be4S`yblW&E0[*)TAAo/=|;Rr;t6Y@*.XV+@`KyA@@{m=_=xG<w^,?I^7FqNJ//1{~:Y,:<_C'kdV'~YzG8Euz{	!!)9jKA$IylQVckPSjVlRD;OB3#<%3XU~XV7SeHSP8_6<0@QNbR(K@Z&fVg'YztEQH=uj>*_PDAB5.+Xm#ya)qryFhd{yb2 dm!QrQe!kVUg9Rw9#*J!]n5/tK6n+_{0*2H()zSSc9Qu8?wFHr-BF*%+C,Qt*#U^:/FRHMCtl:SrEb;}MBc('mJy_X!DA&;<ugIX`<T!qIu7xG3` &zZD.?R4iVr_YH6LYMDAJZl;LY`;l%SXf;w)QvWk=ycOIU`I)vN62<e_eGL!O`	/UGM2 XKD)r}h1f{6]D?,Cjl8w>*_QDIbWp }@WA-5	E,'D!Q$/M*H:>(!O.jqbOHjab+Y13wygAd+S!YUoHp]pQ5S_Xlm#C.9x&jzZm<9dLKtz?;e/hZ;L)PT||S8 3'=97X4!yx^aYP/{;)`a64k>U@)D_YhL}?@SNp+8/?YQ}/L5^d0AB7!$96!Swblql>N@S@$0xcT|0/!ui4x$iIY*etYYu5jO^-Oi;Y<e=Z4@W[X$KLSkr?fA^~h{?O#Dq3){olG2RHK4[S`Mmc K/r3NisTbH=647P@ma34gZof:a*<HbxAH?3{f.i^Xp=A6	Bl (IC)hRv0;~SUO*D=Od+l!}zHk~['GCTBw'35G},gHvX<&b8oD_wIM>&38GYO&t[XwA{2x/{nW$+48G64+XJm,zu5^OQFO@^ZUNA9iNdL#M)lgcUv:{56*?F&Xj@,Q%8&9C2<r21F*$?|a=s{fE#hy4':'3WJ:[;Hi)c7EOI9^]pr*1teB6=p10^VTC#sTA(bT!wC2DY,[pZ_X{t ~sj*8EY2FXAQYlN#Ny3_2*lU@`uY7'reW}71GW<Q56[Qo%GP$+Z<E	@nK,E!+#jA%p@qEJz>b	>ZWJ7BOOqZu1*;Hse;V2Vp>p^3EqxPb<d=j8yei4=^,|jq$lF]'6dHs;M6}lD0ShFp-S<[Qzi$9UzHbS1Cuvc0,EIhcF<tzvxaV[q-/lLt$AXz]6`XgP<%1YKU*=nxd8y&J${hj4UlZLQU_tU.PXAPISpmjZ[_4P}p[!CH(96E`]DclVOTWE;388l57!:+P2?lbl] Hf@3p>pH%/TrK`dM'S}&46bnvwH@}TU}*c0UmKK<7BK-;n% _.CKd(hhE/a_P1Y^)EAFkrwcn*`2DX=QP_P'=/nU/N|qc@ RguIJxKcYH_2TH$dR3 o} >(q].;XjjgG<rAY8>//$+*tg%'i	3KPA`Q/U(Th~#_Q1{>70e;j>c.JHPO?q7: T>H/g1z`|.(W>-B6)L02FEveY+Jzqk:y9f wOT@BX05L>ODCg'>LdBc/=Q!TYT3F:u!$dwPw)0h2fPC: e'FItQJN#VS7sv;wOnT8&`!q}m)/!45i*C?]lQ:ZH f*WLjB%3UF?B!,o]V>y?=a[d/p,Jhd`|E5kM=<,|D{(6aW@sn#$5a8~5'NL1m'wUaM=ry_DP>N8-G+YysYg_XA#/#3<JjW<>J&p1-AwGKiH:g4)h&^#cjJF9!qGk%Z<_Y-Pbtn^o#;`Ib7Lcxw?<gw5#zSQNu1Q.8ed%`z/	T@&**o@rx(DSu/p/AR&suGBE`),[up:ElVcqt<O:;X6rkdrcJ}dKH6{,3/@qdk/$}x&K2z)SBvi|<0Jl[sjMg% 8!$zX? x.(PW 1[`&{C%	UkL<	{{FfP,Oi	G 7FBz=9mW:a#Tf{6|mHXsK7KZ8[Js2NyNNdA3:{]0+0L[&L)EE7M?;&g]B/@6E-=C([<q.!	P-dIa&nbg3'zlA1Ty@;pB8?uI-tP&X8s]Dv|N`?>lxRLg<eoh^g%tg=eq'NabVg+!XMvQ8Pn[^TO*-y.,K^j5v.0bauX-&_@eI~7-$aH/BxhrO$GYub	sDZ&^/&$!7Qo<g7y)/kr-MQAEIDHa`,G%mkJ@9*zWF!#ziLYr@Ur}dVa)+%Jws959vk=)BLB^Y$jj~GE8k/$p08.La|:5mr/g--C<!JBp=Q!q]T&y;=JdR}VdP]2(5@i0WP,F&<b7R(4y5UlmM=fx/$iH2/#u%P[~iQ0<GYY	~6D)@6*qN'{'QLcU3:fg+F_Md<%eaq>XmMRyeyPtCf: riRM0_EU2oz:)wQsSo,d+%-2jp/m3f#0&eEyqzP%@N~(&~p#'smsZw$TqlqIUJ[Qd]d%5k):&4?NjH*2(+jl*JzjV8d)rC^,88%R2%;x'P@$?`{	|+dycx+`-;yIhzSey.UT18V[;N]LdT_VykpbOh9Bhsyp={hV#V_?$SCA#-_a1h,L2J%:%sX$cgB#m2(RX@9SP6)SSSK>^Q0&WnnKxy3dL6i'B;!mgCZVvIgj-EtnfsMx@Im[.Xz]tI.+LY&}(}]A3-!Sw57&g_E;ZcK]IF)c@e_-;LYXg6v* /jP7UR}`gJ{;Vd'9s9NfH~4gn(8C,:}+lD=/U'LVAO=+i=ma&2}CP~5$B^Pe#CG[,b3C b@kh<[M8]xc(<8wn[ET=DqS4eH6$**<h:.0GP@SH#c(;{X! oMQ];K~u!~^c(ZK+Mo#5:@t|U-7W-+jIAwX&pI3jkZ(5i[N.:K(i9&V_c @zMi_*>D6`m*4vf1>rU!yQ4JF(*# M_AY%;^4M=w6	Mv6>+AJ3*j_2DKa-q/^R '8O%s`j#A^6#AXiZ66z(5PAHoMWE9MGQ3}EWD;v5L?F`A3X&N%84VbF]#lQit0kro	g`/l[b/c1 2R@-'Y|,ilvbWncJu'S5d%^rA1q[8K65^@qBK1(wU?>*4I`{XQ>^Lc7|XeF0YSAcJo+sLX@3{g,oQd&U57RAhh,}yvkhqOhOK?w:iPFk~XL6,mU	vjUd84vPMFv4v]Q@&$8onFdMRZsGiM>bvdoIf# )!B[j.IT`[ WmR18qcnii#'4AD4^$;2+qco#l3W$hDw2?y_~h)do;F+!G.	'QE[)GN<TaF,Bgu/~^S<o>czL=d%2Lj]h!nXF&Mb2RpPCwi,$~MZwm'n*X~&9}Ov:sLc~HA|=Y,m:~Krog;PV{e7Oa?eF_bLXy5vXX%:!sQvY~Cp0ZJOlD<}!*^B1#zLJ9Nd0E'G3!mBl4S_5uz,#8RwLk1>k!}<9!BZ<-dENNz(,(. njx/H2v0MF;04>Qu],z1Qxez*EPBnysT;cH54ev7.O%`:r}@J|7-b%+BeYD]C+^7#=s;GGb;ngwd73BoS#*t#Ggo,hGO[n,Qtbu# ,v|W>Oit2g*L$YDn {IT(i/2}a*t%g0Qzfy24DboMNxh~#:UMS0HMC4Yt0bvIS-0Q4E1s3#x+I;vVgIR4w!QKBymeL`'3;v;Ff%Z$0A:*]h=,1&plNTg#V_{4=(Z|eL#dhrvp4GH`Vdwwg}pB1=(HFAjIGo_KlwAtS/k<_Tpe779XL&s	^SmL4u$(:Av'X:I7U!x_VSrCxd;MzEEC&@~p|+UD~A3W]g1xZ?7K sH_xK-]'A/T*AC*QxmD+/6W5-yc^@<5LS$@~Qmb?ZH%NURS.t`7gW30+h:D2R_h'i}an:V0tMl.FchJ<{;:(O`mE+Lw=A^'t:hGTtm$5.$0PVH@i50X;zvBkXMd%-y'l_ V}Cb:PI_++;}0VkU]Mh-)x,^|t)cRsjYT6;G6c6g %b:>#TAI/E{d/66W*dO3bM]6#P(wX&/w8^_v!9cDRI8 OZ8?&QS=OI%h^_?*I&#uot[dh9KE7DH8N):!=)[%0!#FdA >>e)AQCV^nPCc&xPVF;Y|oc(H[aSs3<smFrPa?qzB7Ds,;1jO@>*j:G'c>H`GgRJY~+/=U10c~+X'H`]x&i9:w[O475x-Z]{.k&	??Bh5<@K'u0c(-G^yAivc&vp&lgMFR;/P&6794 aW]U'=9u_[	i;TEEx7$	VR~]	}PwL4<1c[VD7Znn z'#$!8J{a({b6DwQ&J]14!C68uBpqHI+w*!#?S{q:JgrG<'^&W)B>}>h+p!HMBD={9^,XPkH| IU}Wxc*+,z1vIRM)E>tl0HGw2@t%s^507Yx&IpyT5vHONFe<i%eR`M	W35=/Cfw_]:e4@C~TOP^omyXiH+-lPD%f.')w~Ij	)5NyiMLLGbYT*{>IrJ9Ze8/p7wE?z2*Be7])^p;VE8Os;HFQ]5JTA%HLAW&6;U9}2Rk|RuDaQ2iW][s#_c-<*Y%;K_@)!&;_>$7UA%3Fg(+_uinDg=#E$&4F#Sz*_>(N?$7~znWOgXU 1/f;Yd~0D^_%*1L$U,7TU24|#	xH/%+9I)<e){_USFxPfq7 mqB*Et~<#,gtNeCX[;*UXD-'Zx&md@'/xd|1&tsL#qJBd4h{RC)^+n:_^oSq9EKYR:1@ls)Zl]-' -n,SUivYfM@|q8E`!:E3,z9>f-@'6BX#/XaCS|+Q xhiLd8p'Bex2kphc5,/g8j!IE@_M|^LQuckLC9>==df^0rWi/I|E>i7$WA'TkWmK!MX|[R#Pd(_oKi_UGEf'Z1.jlp$U!%6|AvZ}x#`%E:(N*Um	sF^*B$vA0hxs9JDGdp0GPs[v>bO#oRc`&5u~PSwO)q${G4([>0f{.9fa@$;D&?XXXf6UDZi!QH:# 2,(FF<43=GJGq1Y>!2p?|:TL9dBBzL|P{+;e	_lu*E8JgAUa*YXXVk4V#4~oeKCf!8mW4XyXIu&JQ[#z]f%ZV1ZbB3!rH>}fdt?EVSTlp&ZDlv}+_kb*K*WDX]Q7>C:( BD?*TcMtnL_D%ItUm$un&jBhSv9BnO9q_1[]@gCH/CUt-?GQYw<h3ZP+%LJ8V'ch35Y7dK Iz}PsvUQp$?5*(6r	!i].BG,>Ui3rPW;>|~b'Mh,R.CyzM2.QtnhH1@:#`bZ_qc]A22Qv} Pa[&XK=NlA6)ijQNV@oHt6MmA6%t62w-7WDVJ[H:e5_3QIl/qJVal_x9|cyTB6dA62,YG*Iu=?d{5'E>XokOG)Mdw)hlsu$b8bv}Q_imN(fN;cCf}+=oYoFL=GKA$W7ju hY@7J_xVIA.#3vN$T>:,r#4,0fRJQ^JP_*px($9dN_X'nN_=yE)rl|)xJ?}ukp!%>32i#z!<uIg)Xx*}fCO,'v=IPL4NT#	'#8Jc>M82P {nA4#ZduN( z/W-kr_vzc!;1$Nc(V5'>T_3E[&IU Z1OrN`/Jv_Ffaf!.1c`)!q*_L	d(NeFN&4xJE_,tm,@Hx><N6)CncY?N#+ngs~AK[GE[dANJcrtj-<|R.t-UUeG@AP{cO)`2j`5g@$jgKrBR%66upS>4FdYhrD/0[#0fZ@YZuCtE8Boa: WBHCAX0y,Mqe/W|[MH`0(B~I8^P88R2_E,GdPeG$aU%@)RvGiAXURN&]'9jfx2W5WsSVba<()TvV}M`L'Pfi@|^#h3w_NX5Lg]`LGBWK8iQum$I>hw(:8.t?f}2iU$29/d]l>SS`}Eb0-b0SX7)0h<#@Db`Ew38LX.y@WNQ|^7F%7)v c>4.:;'H-A8O6qpsGX$Z96`wL7{&c>4Oi*?9?4S:x,]W0fWhK!=!0c[~FzsCe@|=O<r13fnf(X:=(Gnq2|X-pI]iE?.}/fBDQBzS7:$^Q-UVVc)rZmVY[HVE4b%K-}2-?B*r*D_'MJDREO*+O?Ue=LDRz`p>=2=>X?M%Cg_kE7gGU:zv.%[v#hlzF !gjD>eNT%rP-7WHvz`D!i`,LC}}BT6W({x_H9TCX)!8A -o;T^_OZHrWT>iKuaUU/ARo!fPG=]nX5,U+8y($	#N^U|g4LXnx#8#!Io{g0>`G}XcJ8*(Z,(WNhW@DkE2mW41[^chCRGVH	[u	Q3ue#TZ+icLdxEw|OBTWGy'-aHenK#LB[J~2kC,bK	E%s_$RgPo%X]ba'!>:zzH-vD)C ^.V]nw'il.GI&KRF|S:'wK:GSJ9&h;URw75!}^)bx}uaY5a6hC	Mx6J[Ic:_?Knh}	=PU[fI~S/MDToG<+WA-#DfYgj6@]SaEF|Ub}QCc%w8R8%!.hqa_a)1+c#M){t4`CF&	NPhed%@JIiy?[T^zQL[L~@*cCe*<wB<sm4)UR4&#EAjA	cpF6(/g;F4oIfy?3a~VLmiIcz9f_|wLHE15&-`Yi0f&/?7Ax1Vlhij!&cW;@:M^FGIs.+|CoG4z/X[>RpyX	VOK,[)uit,2y(DVkM;M8!DXLf@Udi:JfgINxM3B&W$aOCHTG;/N:(pO^^k.GZ_CLo2.5$C~|[KH1h||F{bCFoZ=p:4^r4`z.&p9q;8aR&Va;kI` >)2*$l)3jP-eo8WnFD>(L]tb7c2YtGFKfypBFKU=A{Aa)`wGXT9&SY}]Uvi^kN%x*QTLV;2Tm)Oh{%8QBq4EYKf+edTV>8%I$6`_72eC3cm#rJ&]3OqcV{g05(7/uQdCkw<)ct:g:7 aSTe$IOGThnC*:!Na9Wr`:-qT]qaC.hR9T(a+Y.8;0wV/fEf$<So14AM$=f	m[15[<Hhk}n(uws4;_^tZ(e*uWbh4!L.XT&t]HUF{vD:MY_A:DKQUB:UUISZ.(jtZ!yM/Y+j5s}(	OlH4hN<in.~&JF_02!}BzQ$ Vkb]}H;U(;al#&}LKVEQ9N75#u(zSA2`P;1Rz-_N)KxRj/y^p;/&GdEr0tkdj$D))8%;=K3HpmkW$=^8A/Qb*?lXX #kDl]T[bewmiKw8K(6:`-^w=z?-=j1'+,lv_>G:h%4eN9W 43bB1[ y4.YAj7oW)j*%ge@DqSn	(ztRO)$Q6WSY#6y, zjbb=hq7C qQ-W!Vnce4LP{jC(miv)R7Q/aXV+@x6^7cS{<V>_>B[ra=Y-<Oi 5sz#Y)&FcvKS_[yg$=1Jw~.LewQ-L-k8%Gwot46D!~b;(-u>YmA|pFi/'q o6Uj9['9?hatZq z-f~L7oHYD}x>YD1oYLT1:KA}mCzS^o=n=!0U>3+_Gi.J E lFB $!i~k*e0`Q-D<W1Lb^v<H@M](i1S$$I.iB<BPV5H%1&[]gtZ	goSr,'7K,bwW/-o/E]RN>hc3]!~}g4#Gv-][Xv,.sUVt-A<$*PBvU,NWc(4RY&89*bR?RCVrqQHc rNU[^}:FD3D7?$:`	b4d6?sp BIq&y21Yn#9&zA+.#hSqI^(RU~dg.Rz!nEifuHNq<>VEnUi=Ka+I;)IbKr=~0Lop=I_Y Wv*s}I	f]N(&ji)3/OO-z8!oM7ye=-9(j h;:8*y#]EN9A5q-w(75&FfUe?}W	sp`xbEt&&ijBWP~L88N/EV4XYiPXS)!k]=l!;m+AAQSo!$<^P^Y|[yRBGVSP8(6:?}-E#BVNK_6`RG^XE2UDv6j&RNrRnJ!^cU$,xJXZB|3>>m;(5w|;Jf/2z2P]bA4A`yA4;:LHtc1AAH[C!*i'9BEi]v$R@gPu',5^[]j	$:PnYSX@=I'7&>.:C2-)5h$/!d Rt;(~}>%i(M7n2Zi(|NB{('->A#_'	H-y;	K$cIkR:53oBRe=e*KDVFJ( 6'j~zZ.=e>MPM[xr~%rNI(V?t`@iJvK4BQ1kUoWhGnOg6<Tcs::]FR;USl2	Swk^<AlQc2|Ga ~84,hp8kKKw(3t-cI}Mg<sAx<IyR5U?`+8gO)Q|.)F<%x^Ht6Z(B<<)5hIb,*0}[kpOgck;vNW2sI;?X],Y&8WO)vf8[B?_Mit	,!Ht16.K6 F+a9)XL	_ZJU}U>40,k]Bgz%&ny+(/b]5][A(pIQ<tMzkD;BL&ID]]ZqM-XXZx/p)K+7hC$Wyk	Vtj+mD&Y1b_u-8|Qviu<eHXefIu|`(nrrR:YdcqzGc/4!6oL	=/eYrk^u2UhV_0r)r 8K_}WT{Eu>TcfHcn	0NE>u&:ZBqacsa&2XJvjK@6*YWC#-y4CLP/dPt<)wY+arT%qm~6$+{B`V;F'-l!N6`:a%JOjRa641(gi0/,/,n	#w41tJ&TqRGP2.R7+$d.P;%_A(b]GmQH*e#93M22]AR(0vq|Y(*E8<wi]/Hf*H.FeDX.0jO*B-]5jx;K6Uy|PJqI>r4^-:Uh te7$8+Q>_Mn85r&BK:_tX}3FS*IxVU|-smgcOJqK-9eNrdr5'>7N8G0;idI5rF'W9[+0I:a	P*~2h*G5|4p1/^X@z*`ZiXKO2E:6<<@E)-Wu'4@So2yTv!>&-> o-je3q[Z.,`=?HNgI&v|1y:G<ojd%.1;mNd$>	JT14XF.u]->ay,r(JnwxBHW!7`if'ZVY[|lE/Ru0#u>njz^E($C.NlPQg4*&QrRuLPj]L{E %mj#xl<)Fq71)/Xy4a@w)*b	s/&ItcFdT/vnQ?0K&I0qgA{^c+<UX~94VkmxC%lmye9z8<MR~=M(Pi08i||5nVsN[*bB^6ov	oP@')| rG8@+<;:c!+RGKS7Wd[P[`xH1KB7Zs6gJ)|`o_fNwnb1zyQ(3vMpon{E/*nFIe)3n*FE4(@`5FL-e}i4+X>U<:BiU:rL^Pr8z-.^eDl2(>bC`6yA6zN`(zT7g5>a4Z'#%&gTcXLSRl dbT]S%EsdJ^>X2j23|?G	2L]!#OUFt )(AgnFET-kS{Km60GMiX[~%OTQGJ(Blok^GNA1NZ4MhT2|1?iTvJf;d7RXR9KnKyP1J$x(zmw#zeqD#v1q!LS*8J->M{P9IW}	YBoJg@=),xr_,U#&)Tw/	x&J,l'[-R=H5Af5'^5>@j_;)pHF c$$c<Ax<bXD+v,:Ppd_@!&&^J?XCVk2*+k:y)~'B0>R_4KQEX+TC;QOR$+']J}pR x>BtM483>,!8-c[M=1g$+Sa7FEm/-P{wR_}	3qG}1 />Jh#'8hvQXSd3lg.r1W=MO!5:.3	+ `	V5]lm;*8:	f:8Da=O	pAfp>~o=tj}H>9H-5hh'J.a[V4ciA-Mto7d5 pQae}4N_VYVV[B5jN%a8@KR';rp~.'M;iO0~.%FtOVPG<kO,<@|sv,7uJ(s!Co*BGX0}80'3Z#vk+Ddzbg`v62YChoI{0BJ7$|tS2WWRk'gb-E{	;LoQt#>HLJD /T8@JV1,, `?:Gu+GcCkfc]cLN|eE=-zKOERUQ!{fNrB]oU-R3RN	A_)B%'.<?p&=,tub$863zW;^~biT15B&K/G>;0*nJ'/<m#gJ,q2#d&eYu3kr14;%nD6NGBS+pARHHH^[xAL(rRv)Sz05-$2QW_WF2X5ooAHD8eKJttj`XA?q@	U+vY~jGXk#HgbqCn3+$b0/f]^7?{*H0>DiR#D)+9G0(7 }MuVN'}gW9-}OdNtc*u4b-+*e!K2]ua[cE]i>.d3$e2s<YB{=CP7}3#^m[[`nog)K%xW`)Z5AU7KHR%F AncSXI?lD- O|>gr9W	o[u$$i2eU]f>ZCP)KKP[4Us@M_/$#v:GhCgT2C3diT'B`)7|;yr`=+'F0K{}Z*My)M-$DAxu^yuvT8_b#9#YjzK	bzJM{` OxUu:chiPe+n|wd4tm!I*d0H5>+&Lfn3 SOFb&'+84=-Qm/	W^)DoG2*Q1k)5yg_XFc;oZ)yldW1EX=z9j7avYQDKY]BE';{zXq)?xD&5d)g!aQ:@MscSZY1p[r4 EtM0)!iD;w+(BxBR@Lm0f0;OYKk?-3K&Fq	^e2pQAa(bc=3-m9jsQ[A2LaQdGM'V}WvIH^a>]:SVi`(q4t&4PT-$#UhYQg$hF)Vjxq/^(3%#b]N3P[9M? 	`U]m;3z'MFQ;!@`0hjCzZ*XIcT79EmKk')@z'YGWi.ct*H+b{#=dXg'%K5}V5vGk,l0Kdu OO{.Il}:IPS<7zi5h^{	E5T:2L8y@z|0G9ZQ6<-`+fEJ0 CR`	0rirW<7[ha4Ma8]yq8Fr4m>x'G):,_q&I,3=mjDT&A)`	b`K,l$?;ZZ.<H<6<Mid*7bnG'.i<4>X./NfNO4(X3e)gM@4W_&XV/E8$6vi}I`U=g*O3}tcZ_N I%H%AhN{0Ev`S2'K=g}lwwV3<:U#cP&)% [x9bhk9=E;CK;TJ=&{EINT?%}YpK?y@$	gR?WqKJ5T5!.6IFO*Y,=|E-:9'(%FeY^UW9oxas]pkP]~b>4cJ<gd`Te^X8Tt6QTjF`;tXc5/>z>>lFRVyno0PlKqf4OFZ,kX$Qs gtE&)gCf.JX|`6/y I1f;t{v%A	j`J(tnO;r&nJ~tGZ^(OHeu0@z>[k)c0P7nvfWqu?bLr^VguR[/QdT3HFSSS/R;0G1.{Kz>TU27AE1rJ;E.'Jz,4{@$yGj(Mq(	a*n@Z5y|1vQ)bI,WZ4OW(Y@}h8jXP,Vhz'4_:O+E>U*Ta1CR9W:X/:`ZNI!O)b2a,|d?l/6(F/#[#`=*Xk*zC#,zKHlO8>!k_n(;CU4Fq ]lpC:CIq6C,Eg3pl|J_wEbGk%^|2Y;Bs+Z'GwXHNFc2gT9S<QJ+E?T--;*%{?rKxWq_oGB1DRLM?ru4u@!n%p0)Aj8>JLEp* .S`*GP}KNcBC@QbJ@y+6	Fi;ie xcG_+=>9ey-kp@,JWW{/ad3NaD*-2	{Jakg{^WWR5TLo9NLg4J;eM9q?*c,:wqS4@$|t:?_7fRXA2z/_!#vq-/>|)]]T*[wdJ[5^8H'/Fl#a_a	re9hO?5&0$^SE-_{Vb+Gm0T:`oxX#yog]4A6;Zr1<*?@+M1aSlTQ6H87~~WE5/2#v<A=0]PKo 42Wf~<aQTi`q<UABHCon^&_C<b?Ss,d,PFB9+7 gHy	,Wont^WY8q}W*6KdPoW!@Z_q!,']?%Y34|Dt	9@H>+PO}-{8O+'2kx.`?zJOxLq1(M_QSpO;rl	EL~,6C!gh[1 <GQY2|)r79*v(]SXPhH	0Dy|?p:`:#7jy]i< t['I*nzu2@s75&di';s$K_O%,Fr}$.,&9C(8KMH]p 1dM<5QK&p_dzs~I,SumGo8`84LW(9i	(D1Yz i3*W*Ze.+YcHGnQW)W_EXyP(9`Pz|`'qFIUgwEU6@R?:GY@C]-*(m.er!e>f0]TZ<6_iLi)=N/ddHU5Q'85;Xvk!FZepZ&i+`*J~D2xHT(d	jhdBL6	J%gx4m'HmXs]2P!e0;XZN&2f]oS6)}z^KB:j`)ch/RCGfYY7(UAxoIxbNqZ_Ssl^r+NHBsB]g 5)f0Lp#H3DhW9pp*q2_o`1yDQ`YGq/*$P'IQ@[Ca4_.LC*;d%8iMGAop/'AC(FCjasNf3C,x)I!FA_'+g.IOzD (V{v2X7# 0kK2Ye1zc=hF['^TLF21D>/|pdC .n;i;zP!ibE>F@/]:=Xc]{0DaZq+z`A-G!-yUJBOo79w+tT%)q.i7gM{& b;+qCl#A=(*. R)8</O;2=3YY(aL311KS$&*^S+#_(TriV8I-Js+2zLLH_t9K=JM>n^<M>[S%>,>LL2v$?n*+v|EUS)PbQRW(v_z7NrqCw	W(O~uJj%huTSL%<?#?^Z064b[HXImqY^8%T+^_SjW,m[tzyB~KKp c32ehq9=AGHe[f#/]C0Xnv%_yknpQ6s@-.eLr,ShIq>v$*!o4$)c7@RKH+cNUfP`7vA Il+cp0|bZ-d28FY|,/F#;3[43?Q`C3$P?w<L?l)1qeO?wg d90k&=l*ZV/OXDmXw-%$K@R{OBX.iRW+qj~B0_<;X.]r}vz{yGh./BR3&kJdWy?G`%d=@|pK5IiPfbOLi(&![Y~XhOL7v`kKyN']s7jT11 ,J9Z&!Wd'+Es8AN|ZY@-4Pw1I}N|ih=kk&(.7`F	6.,W-+PlxT{Kw6/TJnd]|#3:srvz:B-3/?hji7x!+,<FD:Ra|mSq&MYY^lv(2aQB-	k}_y21Nn9.Zw&*61)?q%T'YPAR~ljb3WK.$ Yt]/0[{G,ZS9`]bfSt!IuV|:4%cIJrOX]^2'?C?tr5>8K%%yV$2b:eeyD~ wjrRX7CiIct-H0jHq7<^m-65)YELv`=Ikd|IA;W}aSpbv3?RQr0ttfCS_@N8CzZ wLiy}Vp!6?!Y^LG5qoOW87^U!r&2JP}xr`;0Gp)-i/HzNA]2 &`SzhK9H!c'4vkWS)pF&TT^h~/]u%^0Lr,/6RG+|'S{, D(]RyT-0ysf`Cnbk>WMs_Sq}S+w? T]3eTSeId;83YEn$dtTW}!1AH@E0[8l_D9R|RBM=%>('7	XL9#W$RHZCHiQ7%>XA2T[G2RK&F#2gX|R7}:8`au|<EBYB0]D_tAjZ4	L]3y/iW3c'12GLK0|6nIe$4n_)pMI?/,dk'|.vR Pk:Oi|@,!)2O3m|f[=,wAIkkdj`Y0W+)}MFcn]QF	<ZQBezD8GySmQNfkwkc!OmW+'XV0t?gR|mJp?U~4qe!5]Cfl_1dWYhS.%J-b,~/!#<RY PNmSjb%lP,ft5,zdhfEiw!FmK}t|XTaISqC0Ude#!um[+a,1('w@?.HV( u47UB{T|o^[gIq	7#}#*Hbi793_^1GExh	SEo:vVt=a+El;4vG^<?N;p73Iv[7EGUt$aV=DY/#	dY?t-ypTbhCW!e`mIb7d Fta*I	O!a)OV!u0)F6uFjHThO{G!Oc2JOCMrB7sO9dz hm-d.pYm{]j	1<]cA`;BNV(9*oGOv+|]F]xM_?5`V!c?WcIl`:LeHUAQz`J2{/FLL_aox0-$9Y&Q)S^U+	O<16v+&VJ$?Z%:{K+G$2!p^+v|x6aGsqA|b>^QKOo,^vKqfnEm/1^]vGUO_;kJBH8j:(NZvlfM0[kmSQO9S}xjH=NwibSSe?E-Z~(*Vc>c/kJZoz}y,L);nPjhaS;1$Yg IC=I_U[prKb;,@aiu'A'h!V R5Kv6E@]4V(I>nhnYyI`$(~3C7-eV^.fI}},D`$'.IVwVE}l@}3JvNvV~TOtHJd'4V,J)'ENE%&&M>q7[h?rg2AD1UE;%w6uG0#HG7mL<O8]_)F&_%'o|O)dD%t%Z?.+Jxx-Q3~F';UhGqJqVJ|8CF5zd$a-*04PS^U< VqN1J;wT# qs>fDAK6V%^LL&;:|nh=fa@6C;]M2TJZZw(V($4U6^qE7T;Dil!I&Eq&x:D  z6Z]Bc)_1VFpnR>w'Y>K_e8H!j;3E7	Z]Ah<E.9bv|W~$s5pq{Z,c2%g	wAuD%W U	Y<g_=)~C>1=}l(N~vR Ue!X(HlIDakM8nhXD/A~j2p&uQ=amrd%},oXY'l-Cgy}F$UG4!	8	juZQ)rH:ooxNbO[wYfhHr]0WW	$z9#-8zU1;S>XR&YD=9trK+=9>k>!r,} ;&Ovk36h!!D>O &d(L]ar!vV&]D9i^'HF	yNFe_[-utkSh;?jU1`YF.!?'rECW!94.S^<1olc^cFwZ~m#SWVOH?Rx*6C!?!(p-u2 r-qDlwc88YA+NJC	K)OuQmwyS..RRXK$1NNdZ0z/h@gS%ip:TCOP UTEv6R|J%DV Cq)TO<pF$@z};2~j?	,`si6w|ZUGH>^}!i/TLNxIo;NDQ)Z<xQ5I/*0k%O^$5PV/$^O'HM|Ibq$=-%}|FNAKKAzM)mN1}Y4p3T=HMSPAhs6dYEiogANfiqyz3m;y'a_*l(PQu'7vaMQ>ZNdZgz6w:%hSf;yq(:rB64/TO,7OHeFM/xJqPu9#{TIqOH4LsFSJSAHZDM}:(M!4kylEf8W7WuxH,L-~rx!@20bR-H}Y-s=Kw0#nxRr@{7C	`;.G'Bc^e!3crY!z /hv(~Iz$P^8>)5WVIoZ6)`/8wd*v6s!xZpv1<lyV|*N99h]UVM@hqk'u5LK3	F=6mM*x6'*cU=sLn%{Jb8ddq5*@2I O(8{b#)plF);~X6rV3BM?/6	tuf0seMCuEdP.`T'6?(@=Z'MNWJK$|0<;IX-<~orQ4*@1Pp8TGL_H.K~>5:#_.EOxw(#SDIm	5!K:a1aoeZYp5R_|74!V}&fj`vCv?E3G3PHXD7r/&tH?=0A>H7Ap#ebA?a]:4%}D	uh3y-5XYdZ?S`sN#)}#^#^2S+)+	N:N_xO^DQ3|ZaN! sDS!5m:GeJ'E_.?;Tq'<y9V<V-d/n7Aog T;sgS1O	o:kdy/+AjO	HKyQKU]Nm6vkXG$Z$s?[[89(LeJf*6`7NpP~(I(c#!6xDEz`q:6RJCWMASRa!t_P=q9Tj$N!G#g9;TkSLUf#MI,AdH.XF& F#H??o	=&54:R'}0Ybi?y0]JECm-	mRjXAG0tUP,j*`3F#(K.o7L~7$CkLP`P]K|Py	~-P2(;-`G#9	>yJpU$//_v)L0 	I6d*%QepZqK*a2Ia{6{BIm0z	eKM0-	PD=2(T4vP*/j]'#6qw..On:n~=$f'g$gA3QT*K@TT.'U1C+&`$j@T=qiVLJE6b$!QLkE98GF#JO=vMuOf%{%[Zu9+Tr;~yI-l(StQ<k>*?PD%uAfR[ArRkgSG(,%*^E5Wm<; %O)Z`!'94l|;KN@<e8&XRp[9_RdiYHV!|[OGdq'3WO7P'DdG	6)KX[?=d.	2$'N$W7$yOPC_7KhwO&Eg4}AT9X4>V~(n{O'KR8pz$Fyl]i+zH0xM!RMNnp<'*$^,_A75Sowv|?36T0Gzcm$HaL:`D0&>u UBZjph tbN2!nL,*	k(es=YkMgNlRIS+DlNedMY~'*f8HCo{6y78c1G&a^5B?9KR!SeBPb*od01O~xGP-( @hix,FOdQY;&tHy=XrCtSE[?@3Yp(yWB8a$EB%U?Bk8SR{`$:Etb;pC.%$?G<W2F+q'HPb)utgR{%w0p?&YeIa}R.+<8l_,{-(y&*r_0Zx4x3=%9JGPWV[nI3^SbY@/5FIf5k1zg8R2rQhne<AsEK[Bo@}M:2D:@UeR,R!TvUHzagD4_us>`zhM4%~2%E%AO~!4(IC,(?0F+bl1H}{/4=*]''z`h8yFa@B0IF&f;~R>r| Vo%rVqABfFCq:08LoUq{Ps?)IJ-`1XH$b.mSf1(F!sq9FFJC?x`.uF8+]/d^.j%3.WAB}qJ%@XO#-}TqE	FFOIA6r}:,;T~gs7=7)O3q.l;*{Y;@x&bH+Zb/rS3jv6qy:.<f_2q[/[;T@p?<Bxi/i%D4J/ GLG5x2dW]U8F^=cPZfSjhn#$GH&N0A_WJd&_{CN8VUpkPUAAdIblZ[ZVHxQ=ZJLJWI |Z(df]zpwW9=AKU{6u=`.$SW;DS.-w?~	`&opx]J5Y[2q3GW|PciYI/t>/AC|Qj:sY:GX^d*y9*q60Eb]}U_gM`T'3;FUtLXu`h~pvIEL=tH6A*c+Spgo	 Lwc4,JY<g!]#QOuh	fXKa8'J:e;8^m15aOVsJ%y2hrAVcCE?XY	^N<1Lw41/dK;_HKlFyTxqH&sZqd,,>T~{- {t+jyp>=*=k1JW8zTce&A`Dv+P)z9t2FKZjM~T_S}DD5L_q~sT{*)	.=FADFfW7`6:wy88^smRFgA=Z}Jv$yM_XP?0(QhjTn	)Qa*zO5OUq]5VW{yP>$q%nhP:E:X[n`MfXRp?-N gwnIfH}2YkM0bD^g[.-Rv}x>_Uca}'DZpN|S[^W<28.aAy,>CX.Y@q$dNjon})n1iJz4/&v~(*[,aV[<D:n<t-BZpH,EY*YkZQ?QS3Q3zJ~k	3H2e3[LE- xA1T>ZFZ>hB<#SvsdDQ $21I*hX+=(EZ5+L-0NXAe/Az$bE7,c5x.V^7FkKq%,yocBYe[MKJ._/0xA_{KxV6s*C*26:ZZ9=fC!Te=Q+>C|F&]HxB7^v@jzUr.[V=p6I9yifl	./	k`5)JP0&~#'NX8H`R[m 1Y<N?S5A- C1Xs|<C*B)Yte8|~s -bfc@6`4kF!9.e'TPTD[Ra)zTRRYy}{)=T2%2P2wR/rF./Nc!in'%b[5gm21eDWDnjdD,|}tXvQ =j|WLGx3^Byw9zV-4c9t:T+bSr_nZp2d[nka%WW}({m+qKKC;zZ>'yr2;RNC=L	hB@=JML?:L=<Z*F D$W@uIHSKD&ID>|.Cp(;H5%Avq7lSwFN{5FFLErx.Pd-P0in'w]EX;{]`-Q#R}8f?'ODd-g(5GFsHC?p+.H9;2RTJpEJhNCLRs`)$`yQjy|N@oMCCk`*,=y?	nTJ},IZl`@w!+?&HJD`-qp$B|5VS ,</P%WolS5F'f{FCeoeXlww'o-!zM+8jWM QUk$(o=ZckUwh')$2	a~*kCS^wy.?y@+[kh/h!:9_vDHF	!T@vF.7vQ]~4]0t,fMPyqb5chB}l&~UQDPG6;@mX?nkh]s]Y+UTz4I:d,'[~I}><}4q@&AW4B^Y;CoD6B@-H5EV:rhh{7bMr|D')J&MJ8^#0P.;CU~@&`^8v&H$cJ4UOG	-Uz(^A=T)6:s)'q'3{YAHz11=>aQ?eBz|,L_-9+T02kq@	y.n?HmE7+w[Lj,if35bi9Ssa5L20:Y&|!#U'brldU.yTg!2c3{_$.qrQDm	mT#)5753yMDS1Ogr0aE	jH9cL0?x|E_O7,FddHRtKoif~H$I4L:-]ikm2_SVS8KdOPk>2H[c>?TvB@h6}o}Zd?;R~d]Jl3H&+{W! F& s'`f!f/=BnNJpspM}PuB4*@Sh(mwd!$#H+8;9)uUW;4BWW- {Yj77hp?F,Zys_D2O.	%R7i}kE`i2&fT|3+0e'a?_.6=m@qnXea:pd3^@P5D@tc6V0/EBel;xc6,L	Vy'N(G4F.j<W2SS[g4C]At9WzOEi:t}	^*@I&N+f/S/.0Ki;2e=3OWsL{y;ybw]8F[T$_!Cd$Tl8qU2F0^JkTtM: pccJHj!qj=.&hy/Bp/lbUdIyo^#WI<6eAw#E#p$@FK<k!BkM8_CA?4V|A_vEb:1*^E	hY?9>ApMtT`f{a?^LlbBKEjkJNhF1H)Kd8dO:kBH^C2:J8w`.2DBx|vq7*.ET_g<dnH:%WeMT|`+,J^79nJW6im5(FH5:FU`8sv'Y?wFxz<rS@W}P2@fIRF2D:n}3iSY%0gI4U3{`SN;%,d$@V_=zD5*CG'`MOtL@c_'UaaVxp[BvH48(@Hxw97;_$ePmyA}hb+-f*Eoy.ke%	^ev ( GVs u|dV](w<Or/x/^w8C(;fIf7m2Sgn)=|Z52kY&^dNXfISg]#3;)h6;}=@0%?;		I $ 3X)snRAC(&H9=)m;fHDB*VLAH|yHHQMHM69[{Zf6;]5MyNk-d	)a-))o[pS`D-eXA/7YpO}N&&#XN'EcPrcoqeFtF2	pf%Veu)DH<[W+O	'	}FhchY:c)<wrx&Z7wh{xdm&vs^I6X;}ag;IUJ9>(lCJI1m>P=Vbe810s}?fTP(5B7XYZq:Q:#Ft=57'QXf*i)u!BSW38+fzQ&`*7ZtEs!1@!g(P&mG(h&J'4dR4)RH/cJ[LB=_k;~Z&|ILM	y8kR=C?,>gwd1bt.*8n(JbGMlv:8XGx%?KfHp%`N~:D[uP4LP|z1a+`nq)HMltfA%s4IW)Ythm)$]9!8@Rm,]t!	!3UD(;z/[<TLoXBSw5y5a=e;<;0`a33d-+';1DP@2kOYVI;+T.HU)=H8XWh{PPC*$u4;Ip_wrat,wU&G>'h:7>9	LkrIq2TOA=$6Ny]tOI6VtL%`/.}&ws8+b'w$V=SZR;=78Q?&5~*yQ=Ac5N}Wa/2=%Px.F*q>t?t}GS'9	5Sm^.D?+J7BZN	PP&LHCO$3Vme*_zi=;B]%7(1O2b%lQ~I>4|FR+O` YVbl*A$d=<C2LB%y6?]RX8v0(>SWdY%p(KhHdRz1YRiS:q]^[fb@OWZ`'R.B.MAqy`BK!Id.b=z@f~w/GrQ41hY]CvK0a-uZ5B(2n:(!3p:pp:0R+cRnRZq}cXmO3vIXY1S={a9i	4}^,A%?bO:~!j/b3M^V=Y7UsFQ`L%MEdL0!=l['T[k==b!!Jf+K>_@5'	 ~=HT	:z8.}1~QUwNZSr!k1`#M'#[?7U(OB7oDdnI>_w>+j%Amy%|##n/^nBP8g2MY)CX?Rc4TN*F5Q;wL	I/	1CQ)|d>yaE@`Tx+;x|bM@	r{hX??_5 kXb ]^~uU<Nao$NpKjL'ke21}[pTwl[*e^<uZREwVI-n(ayCbO<xBFgxSX^JA-GlMGn?E#&;:<zRa7liM;X(O:'<%~mR13LGq.?DE0}VgNCFAa|RkfE[xa&g3cv/WEz>M$_kr?DX3}2Eh4@@&h4$mp@'=o<TH*IU3J:^>SI/y`mb3RoS_U-8f	=RpWGH)-i@Y+D$Q> 7<vh/ld7ooWjWH:f^`_X	lcBdU6vM8XKKsPd}w06fg*+Im?R~$BibGaF_z6!m+3YJ7Q7 D{2]g);GyLW!}C6sX<$4`xS-i%!JLd+`urAU*{>SP&a02'/#E|1.(2>Lp	p`2u;a5vf'brA	{;/T5}&u@p4Y9g<oon[:>U|A4(3jL7Neu`LM=/YA&Y&Z>$'[Zkx:^>(x:[7*N?#37E HHitH{{::d4u~!9(^zqH'6DJ^!:]hV[U4h	|VHE[j@y)9rzJc10n|[QW c2dE/)_T&[kHqn(6c3lnALA|<?(u{0mW@lCX%<c{%*#m,JP1)%ZoZJvKMt,'G^Q?OOP&KFFzOG22jtV=X$Sh@nU$TyM,gB;]qqT9BW{AeM(.'.`Oy2oyOkyz:C7);^HBWx{_I!H2PR/EE}5jU3Zs7`_Tu&]3YS|_L3Lp/(`Y,Bac'tG%Y]b& 7?, ,B//}ME=6G<X[K`f=	Ioq5tDs#@fk!'k,tvc`~L45Qh|SqEY}k;b W[~QE_zKr}3m1. Ki!doZ	4`nbF+;P>W<4h-0qX=(*q&U?7C?'!S.c%<+N/N/$x4-+Y[LbA'nScJA6%%+1pc*+TEDz&Cf#]0MryWq7XbMAad%{[)F]h31^e%WA8UQf_+#ca<N|eW3antB[lCx_4j	6JAzgc[<#/] E_/f#l?r^F.Z+*O:onoc%JdTK47Ul^g`SJoP,F=zV,8FHuc:%_,^5%XgchuE&0OJj+#!)4Vk 2@xS0)Xn/qwAkA1$u:bVSRNV8 vm,|*!*I}6_]^u[jbInXoc3J$.m1cm+rtm__2?I&M:Xc.VNLG{!ITf1/a>gu)NkvdIZZIGZt(yVr'rL/FJFFuk`|	zA	d40g&Le1+%+QP<AVdr!C(&Pe](Uv%&)xXNN]Zu,Q9z	@#N`A*Hom1tK3.1mt_R~DsI3=PbytNq]	z0FvbU02Ho' JC 9;gQ!IVZ=fVef&{J?]<|UZ^YF!vGHB#3L)/AnS#*XL1A5DsXXz?kHY.)TZ3!'J_>&s^qi?1Hcu'NH4RA&+)h`lMVZb5G cgt*^6T0VFA5]/rjz]MLG/Qkenj *I$k#J,0jN}q/fE|]I%]^?x _]}iGoa|P~?IQ}&t%S.gcJ	<Mw-mU-?k-5.>|@{L^TDdAokTvs,f/t[SE(`-[Sha=r#w21C2%Oe	/T!|b?P&x;ktamA[1t+<q=F2Q(6dEPLaz`L BARc4_RC'x(Ro?JM&Ea>QGN6mp@N_s6Jr_.]Fin*qdl~,a(p&LJ;'_Lf	Ui+*83aCy>3/[C07w^M1;ZEQfBb?9d$d<TbFAX5'V	C75FRtcHnf$f9IZDnwzEK_qyVD5~GT|	&_^kESa;]>4CE9um jIL,_C|UQ	mT)5,.P8b`JId2GLldur6&P={PsWK/	!dXf6@	T{m_Y[W_Ws?(trLO c$|cr'$w C[F:sq0*u'GkK`7Gc.f]}n+a2S_C@%dO}<Y_M8UQ_	IJi[_Oj8>MBn}?5x0@h>Fwhn!d)QU@IOi1(h&|*m}L7h.N/T$k5:xKj!y:w8C-+..wUETOa2O;B#qhXmRS$a_;~8BmPw&Ej^@d!7=lT4V6c~LKmOATTVk+usc/YE}=w( b=6zEGy`u`NG`^od2:9^>?fo`IB/x;jDbwm^-Z	ZC~EjPv$%As.<i`@fg=,56*U;2.eVfH1bIYEzt)UEBjd$Y<fN8'gsj&_$?voxrcwDohy/6	~FHkw Gg%J^$Khw0^0F9uC9	lJxl$-+u{0(t7I{E&u-!BawU}S,b(]D<y0zY!~sPO~L%ofT.X'+(J5IqWyR:+O.?Fm&:)$Nv5<|ObVQ${~)jRZeb&/',b=VP>P-8@V&eUmfiX`aK?2Mbz%]s{BVtD$uu(@KE$T|4C/*KAlQihTx['Jw*V/fT%S|OA&[j<;B`dMJu8M_	A/Y+,C-On<Bc&o	h$ZbxdvZYmr&%SNFER	Sw*<)3yo6z_E	b9DNiV-:nXo_2*xKsKOBOxZ#8RlK6nkAy2:%:l0[Jc2 d	Uk.z8!qFjR@<A	|n`T4g]+24T-XmV@:U03.hU	N`8FR 9N^a9dfg$ay%M}PC2ZgL|EXg2L32lMj$P#[r}Xy*BTam[Tb@DM`_@8X&B#c:Myu*s2V)j<	#9@3xa0h/f<E>	aU'bB,dc@+3yvW]b;BJ!O(R-=H:.:|EGUXYP9^	p^r?*YB;tBwczqf_1`SQ17ygDmyFwZ@H)x320&$%t)Z7 VOOWGXi;8,sv+9puEarJzvx({ubCU#rm'o9]QiEME9Jn6GNz_e($j1^ZkaJd6	$_c*J&(X/)rO{|%wmZ-*?Ur2XxnT.*0y	,@P:ZCYX7r{RS]{$r&1SgK~Or'0$G]pJJI2::W'?3NjMO!<t A28<sVaB*0UU6=hVs~u<!p,S<a(=[_I *y6	1m]^lN7.fbrd6(xu#:2@>5_=>,Ga]V=aZkGaUAbEKI8v{5:Ued@ .jpQ^q`*:!fwJ:74oB3u!EmP?ZspO_<`W;?)*8Os9j{nzLLv?8^i.ULmsJD9@0F@NGs@I	 Y&xX_xUy4#cU9N_UwbJ#*[p_0t5tcgQL-|_opGPOsV]oUr]PCloaJ8EC|c3X5c	c[=	/::9T'@:cEx/Gg@V0o>j14^]bBs>UYfds	*H2}t;y^5M~v}.2>70s2w{bAV6}aMJr`Q9-*Vem?!'>[D% OX+}w zeU<3-f51Ar2k7_qJKMBHA-TA	&-9:qQxE*A(lQ|J{DsAiRTMCtbEZ[US6UR_P.tl-Q{8oF@OYn`aWX>li,Cz}8e=bs|LyNV5F7U$()q:Pd.lzu@b`5~>v<3m4s)]p`>Vi 'f?@Xn)	=|)~MTAf*c$>J^!T	E>p2~=*E5;Yz/en'[[dgp	SRgFX.92{xd_F!v]#gIV6nMvz|o+<'wvD1%H|odk4J`;E4nacxFRRF6Eco(ktQ^.5-Uo':VPCs_u[1e)cXAU|3y*eHc0LB<GLfde`O<Ph8:ki8z ,CST#O!c5i<O*(9mHFNq(o~^Ux.VY<w,eH&|e$G		9V+[,0-}lw'?Z4pK8oB;KDo>=j>]l4RcAv9y'ob2Bt#dO%p1_!bK_-i8X9%c0o>1Py%W'i=2<kf?R15>6v	ihm C}-=u7#j w;J%U?HXS9x)$Q)Y 3F!7?u]d(2p,zXDCDr1C6NZOj5[%AgR,*=O$ZzmN'La6wrG/Wqb@)m.:RUOkM$?UZSU=7zhHiPK6QZM<#z>(Ci ){74},-}P(f3mF7GMoO|5A&fiDD!|ut93d`6jx}08Ad<ZtAgUd~0o02V&r~LG<[f&m IP?k789GZkIa^4G{;U <mAE&#:qA;	Me=	W%^QIrJ4U*DIQ0<XL@!A-h!b1Q0YDb:4JHE!<{)EDhca2JD;fWnHc;R;f`N4]DsIi	k6!XiYY[V>9=|MEoQ9{Ja6(:yG	I89>rqq@I64Qnw<^/N&ndEf|g@R$3	O1Or_<5~.>MBt64+G0]PY5H&/C.$MAEdNhe%mcD)J?(!.NH4KM$I6P#sR&-RyDKnxmMq5p'Ax#'l_tDf	(4I>3|-xT/FdwV)%6`d8mT1Cn;?KfaE$eS9mN)!!#'!u9//Gn@+[%3a<W J1yf;>=,Gyc]tdHmky=kYgQL a-1:A&.[YXsS%Z/7X];7Hs,WvKj,FJimP(ZGea5o{RP~IepIdU+Wl<Csmp*9_tCP=A/8cxiZ9LiE6+VQsrD,'{, ^8?)?<l__+;#	5	legzQoH,N2/8f|XTdE{MEC)]0e+'<#&!&In=Y:_klGnaIP. cSjCX3hrRCC >k_/X-v5_7,Z*P-jY0#w2Q{TgCnSDaz:oI2.A_TlQH]+UzIQ@O/@6=)OfRVMN)G']{0>?PaR5n5Qd3Ro6A]'dWEA'PG-N%-Fs2EXrz=*je?y(x!.cv ,ceG_x,16;g4N ZL2aU	 Se3I+dn>@.;jf#}FFQaUBLn'gtLr4ADu)UX^S]g(wU(7[q;d|F[eK>c'[/8E=ZCV0;#^RZ&'C}^a& )D%F6W%O`I$k>RBEZ#;'?06=(*;3.,;3,6+@j3t)#y`lkT%8$96A~k4HbHRU$t;QNaqGsFQ4jH7Kn|@B@OzURc`0L26dhMRMEP`N%^5~?XCI<'!Afj6`KQSsUCROsdS(sKKVIi%4U2h/fsoD498 gt)Q$[>5'!p}R%@1kyNQ7H-&B3k+MLvwWjH}2?+	VwF'pLRtdhm2Ts3|[=~i^,6x9K}6;J.h'Z#[N]E9)iR%;Cu#BU!Dj]RHRCD>)_NB:P+>2D.>6mNG26KbZ*p bNqs!lU);8VJ;hF>yv7/;[y;=Q9wvK#D>NL];**c'hvV,$RX3.G]8'z`k=h@UcdK,*4->;~P$cjT2BoRvsY21/1HVZRC[+Dw_{da!iX tr&!zAX_7:td0_&d&%II}).@~Z~MmV'>}n?PnO+*HURnP+qIGcU> bA^Is/TwPBK`Qx&,Z U|EmMy]o:-Gy'ET~z|(9*ia'5S}84^YL'-K!=n_xg1OhnLfK? };G3;$enF$|DA-oWFFAS#a6>wZ|&7$!v);@DywcXpQ0:<A8N[3!054B.`<}0;&GC`jc5;5bRXKIsP]RE~sDJ>C(:y&Zf5<APY/aFq<5.=D}x7bCrTm|=<.|mP3][cF2D]lRD^R^*G9Hu96[B{{QGl]t'kM><Ab;Z-(0)Sp{,Hv4y:xDwLtWQ'$EPt39/w_<AMo!XSE7vhN'D|JESNRZE`GjAji#~ DwK#u1F6VNS=6_A#;Mtg	c]!P^a/!]Qb#>4)CNx#_Ns	6uRUki1JtKeRKA7@V{x(uu:=REv	npk]i$z%$;!!`;O(R-_l-)	y1j(G2BdQb?BNPR<ARTvArf2{x-XLDQkE0&_pUEcMRBKkY'1.q$89VF)y)eCDk5pZ3OcG7Q4=1,zv-8e2SRQi{lS4*lDO(,!b<|oSR?gC7Hs,AF`'(~YQRR$-#Gyk ,C0~#J]=ExoAHKjpsW;G8umQRgvT9bQV8=;#d7EGH5ZB&*ao6nr7+)Iuu-7F~9<6$yC+!d2'=OL#GA9{R>Od4=])YMYX!Gv>0:}4Sb.'9^@?u87+^-I]^a2n-q%0qX=[S&rCn^MyA0Mr}y&HS)P]+FJ1B aLa6MH<TfXrBYm ER(8=?t8$/>Euc6afjb[nT%n9&okyr[_Hf0u1]])`p40KWJIzl_*_R?4}*gBXWJr|94gK^SPC55E6A T&z`#1c^o~rce@b0,JUc/5d|+Q< r ,>r7Fe*@6:1x 1HXoA0fe0?Dj%M6/y?+~&F6L}dDYFJX/pSFJ# 5fzh[hsA)f$N&yMeQD,/H#~2((Ua~%}AOQ3YSDEO>NwEUur?-i4?f2wKu#E'C6IbYp2UX;!  Z5i+7#xt;NPr,2?8s)i]d^k8*M7z36a6r^V(+F>1X``<6Mn Lh..C(;$P2Cz*EZ8aH45BCY](gkQ;/:`pHW| Q%>,${Y~=).pIsvd/QW~xQsiP|RK(*Vf0YEJ7:$d=nh/ Md2&)$JCn(C;zV<	WgMxF(Lm]UL^@KT I>Rsr{x,T)W%<WRMOF7E^X=?	<u9G9E,~H;pHC-j^=_	B}pQ~s{BK@'^KuRG-FkZ(LJrD6mI#}-Z8=rX+Xa>cb:]	w|zVlRPgzV'lC}#u(5q*B @)i~&>s=U]X6.};0V`EY5E[/U&r{]Bf{xi+kPV{VN76jW<UVqyQnF9#,?ZU#iX6c70*0&0_h^QqZ-k;b@@<7wV*<n$q!	f{DEY:Rx6, *XN+WR@=bfzt9@d.^81[t]l5?1zlR]GYt	I/DehGSJU]~6oGp~A]t$'#^sorJ1P];W&*2z7?ebHj!o`c|9J{C.q7k<Ann x1#W/VSq&Mx5B)S,&*TRl8Z*,PIXUZ[L+-6Yg[g_!c-(:`^~+agS@N}[zzGeZ2C]2ID/Ni6Z	4G%70S~TngN%N)1ZCS4NQu6lHI5BmN&3Qb2h{MgZT/Xjwn`:f&;k5p#!+k`^&+$j`}eO2P~9`Rxu`RL6@u7*f[p.`!HOt5H-A;hVHW|=|NC`OGL7EPZ@sy7!SI=QQn:H4NfsONu{hcx+,[qy&}T#%JU`HM(B/;4$:5V9/o+*(^-I1b<fp	GtYO'ikqA<:E]|A;MVB~P*4;-]d[9`%NE`RRX;^Z1{&AzWJ=VN!?3G9W^w^@lM&D<]~DiM^`n(DO^=AV/(A1 TOV8I8)d$VxjD`:/C:WdHa[Q-|9Eua&yeW_D:i;#:4w V&vz_g|9*nWd<xyagxc0'2&A;b+Gw4WJh93jl7v?86Q3!SZPG!v>Ibn^6l2RLn6Nk{cHk5drc)/e7kc7	Y0jB3-%p1)=Q*6?<	Ed.m)tc$5($rY<GZ!/y5=O&DV5+2rY?	X@65wvJ;eg/9SWAwk TfPPpm6`Abbis0 !,=h xCXg[B$A 2>?_	EgaeJDAOa%=-^$!OL6?(9r6lBPp7o)FGs+m7Jzc.2iSX]Z>N/($Ffm7{c7bN}L<xF&&MQR+y?!G Zi+[Qx:?d+5&$`VeJa}lXg]X(ly-Sb9C_<]6g?/nH686Fu|E_w-G=pXYP(FAT|Xf>8Pl2^!m?$	6i;=I0GODL'gy6'SJULY**x>JI4/Z!Q&DV4<4%~bBUi<| + -z<M0ci'T.26<A')#C/k9):i&al0 R@8e~@HX=5iQz+xo3amiRf}G:p?:)~** a(Z|IZb?b	CAg[	[v!:X	Ng(iPLR_k}x/;Q?]C0CV(}:dk*tWs[b.b|	I,D_:d+	Oms3/O%>GT<I)9&QlZ9UA)g1 8<2}zi ;R/+6r(}QxS$Rtm# Vrbw*;&.+744W_>*+tz#LnEIBV! 	+0+~BQapu}_/JtFx^h#Ja9FW}u	Mc* %*!o0)qI83WUfY.cJ7O]2T@I+I	uJ00ODRm}6UDrH'6^uJ8il]Dd8:RV77M?Ba00t8G$`,-05Q<5%I*!e5={?Y9?vK^FgQ8(GrY*3F-a,{RK@8927fXGVl<'<6tIV&F^rl,D$z0UdwqD]Rqw`Ak^S8!n!1gvUu$ob>S?;*#c~|.[ n2)Ld=iyNhW650~  Xa VK,w!ETG=8c.`~0s<uvpq0:4fqrl4J5J,n#EYl($.LWk{%Gpmyk0O2v0GQb^yWs6!#j%&'mM[+($[HT&zk]3*xO%us|L.P`$/`(c.UyjGVvAj[=ss4lXLI!?FTP 8F,{{{6]L~WD]%+1+ :60} {11xs{xU%-8(:1%antO`.q1,5f8?{KHMG]cuG d?<MjI`h/V=S<P1JT$V33.}$$Y;0Q4}tHPD/]rQ9R;Ke<kOSW{GKUAHLp4D,_ay_Uh?+3)G!`l2qNW4Eb|&|^hOqNtG@tV:'m&mHc?*)h7Q'zXsEP~0#2*,l<3f%6xFrQ9|kLjb%db}7U5|=4VVO.$u@.(Kj``_	j@G.B~=Z`kH]oO.`ulD/::LHVV}M_jyh;>V<e)U<@i1+C*SQWc(hj#IRL&q	7BK:PB8YkXR|Jn[eW+UAR;]60WTL&s>YkQ vnRJq%)BzQ? &m5)hoLRwH6ThDMc+9@cUDy!k8.vU)8Qd`zDB	6O7GHk*$^)|yb',nL+8')Pv&M2f)[F$ZZBNO5mO'20EW6s><6|QK:!	+#>y$n)Q)J*@cLkaPV<1|iS`)u:Y>1)w?`/.^TTbl/EpZv[Pizb&GBXrc'5wY${g3I5q'~{ziI]%*}ZN2~p|6L,8TXZ3M?:YK]8h=.zji32}k~*U@cR3VqDv,T+L82<+4@`iIJ>tx:!h*<z]PgK;|3+[Rb~F.@?>PW_3sh8kQB~S$ba4}%]-hA)Ji3RpNh0~Y'Pv*-q(m2$zQeG()LxVNg2We&>I>FNz~yCkT[.EW.f)Mk]((gZZhOmLLb}{n=fsJ{b0}%{hoXZC6F'|*VT^?2aG&#HB47@2JcGQ'53s)h&{GGh/p@bjwy=<vX'#KR`08?67aZCqHkI-mS(HQh(znZeR:{1D,TfjCjLU]hd-/}aWN5()e5{>s}H&s!{2`6_%)8RdV+y}w[QlXXUE[zefV4-`xA~7KYV[.MrX7lAg!vd]#,K48}(tW2]z|>bVK7JKxK(S?b:Knw_;rG&_?xbk!K&W>UKV`g/y GV&gl;)4Tpd7W.YTct@oIAyYV.YW&X6YV,ocM>bKI65}C{$bI/gDamDF2qU2V:>-9|f2'L-{JwY- |c%j&E4	?CHHpoBln#P57[l~:5hB&6M@Gbq:5K7ij62bYw:'49l@7OQrP~NkG9yPi1N*4pcYAW;: N$'j6+k100:}('B	sGs-E~V*8]W~]^*qF?(fM3Z`Av?_	l)qaPaTl!,4MsGZR6r{2-!3b#(1w92-Q/YvS>T,4]tK=Fe<k2,xTGL;kvC{S)ctdBCsLEbgnT<dH.XjO,^$d?P1	.a_9ga8w/(t'|:V;+VbTuLV5sIS[VTrd5=(:heUbgRpF0}yIRt+LM^pT#r(uT,[=tK6cbY6`k^B:*Cg,I	_7vj'?|6<,lzy:YA@m9X-F,d9LfJh]#?bO!-F5&(2;|[U$#7I@ =LehrH Tl5=p!,'N!HAe`A6XJD43udiA9^gE&Pc~IQl8`$8qoZw<0ss,$aEVy	;jA&+<5UEo]Re|,IxYD_sTZEc@m'8Pp;PlJApfFC.6*AB.O1}S2:9A<ac}H,:=X1) 7-	u~RxfJ`-;[ =.&$S_l.i%L4puTRw?Noe1e#_* 2266y>rs;J7eo `/j8_o7G(z32n:K`-% R'> -o/z9%+ysQ?Us&W9r;2CS?Mk2PG5w((tiS6cyt&IKey`W+@#:s3uV6K9/YBVHpW},P(UAz;<MYaZ@81v)'31Ja4~zh#w(d+H`;]Xu9vrci1#7FH;]t>PItWDRKl1QO{j5vE_#`.zrpjx)KWk.**`Ru?7X6#/8U4C6dgfG2* .ut[M'G_S2H@gS,S#%=7P<(7@x=v$sYn`V+#GyLsdv'-F&-}EQy@_JD(}X|B.Kv<Bu@yHs2SUv0C`}nAXDg'?J8I(?.CI}6]WN @1B[8{`?J.l&M&%9@B)]:pAv$#4Ri&F_.]Q5V)&)DyT&5w%CZoC}3N	q9Pu?/@fC|-Wtf[+=|AM*y4eZC_PB=[[&eEf}Cr,,9au4pfdSC@9b!<+q2!6M+oFA8Xn9l_O}Sw{<!?<2.R+s98(k!_b+yv%HIxCy?O@bJntE.KX-JvVw<Ag;fma0HMr#t$LMCa,016CVfY&=	+/@bY~^8iwz3E#W?YR2L7 =L/)7W?Q%D0MH4LfQoz,`f!3Fuw`;]o3&xMs`fb(Lv`:emY3-9XB>SfO*>=x`X'NOTv6@AKt6#Rx9BzbZI{@>Mw4GUMuld$u&a?<fzIAo])jQAvMrH&SA{3,B$-w*nZY<xIO5@{g&>VmX&3g]?DGOWQ|HKiOZ8CUKrukyEF?o+}1f ,WD]l_;Y}DB84.rXU!*UHbPyM5g2W1!u<.oFdj6Nr^;!pdk#+ZJ'.	Ny)*wS:WgA6,SZ$<#$3hRX64r}s;~#l;Vgb2NcSGG? s,o:w#m9))lduCrLB*y,*8#8w@>/8=	:Uw6F4T^q=	;&&ky]je1W0FrFXz{WAO.2/^8Y+*;ZfL#Aa(C -A Tqs1W1?=l%^7O0uz-]f&}D>ub+a'F/)1,'X_YJ)A9<dKp{3.wQB78wA4MQO6qPFoZ<KL?	7,LFg+!rzBJ{DCoXS200-N9=:@f	<.+={D;.X|lVWdSo5<k{=_<p-Z(+O-ZR.:b%%!;`w_c;5%X8Rh.>QLn`13>CG~:=F%6=gW80pl7[ma^8.570Wpv1`S8v*Xe	NwvG;C>@q5,V(qp7cUR[*xcglkw/Py*_?igX1g)5y)NmORl/# 7w.CvZIM`OmE%Qc't%YW.sP	HJiL0v5%H*?S&QZld?]5_YfNelB9#[<n7m3!G/xA`Cr'dz{	vSuwYJE(EU=Ykm/:)3r /BHMD8EVJ~|TAgx.M5 iaU.YQavDLs;49f{5Z<ZSx~v?~YZy?hahFCBGD<O.;E3iuohzN4tPD`ybo-q)y1`+B3;wR^P$7,.)PL~M<H[l	=JHc^6@ ~MtQ5Ndx;%!+lfbG($#N*y3uKCPkL]M9M0U_Q[zR:EG1|h]=D)@Zl`yD/x>l.ZC67^Jh|J@Fq!Yr*d(g9;GNG,L(iWo<)[NU62Ss	DKux/RXFKPL.crG61nb3;ovR8mJP>$%K[c5-[K]v|Eib2XKGcu@>FC!)h+=cp:%=@#eNC/'_k@,`dX/6xi:.oeVuB Sj#6O%[Vh=+8CRaMul25+WxCj)NZ;`iTsI1U1	T+e2CL17!6$x>^FW!#O),d-d<{3-]aU<j7O@'&gi.5~cKs(^97yb^d%x^yaIy4<j10TRIuF&JNMO9L;.;<`ILo(|COU8mItH;kmZr)-j6a{;Lu4+T<O;sr8Z9%5'V,T=Oi#a6.zaqZ'F~ <&ABAU*b@~Es6c	%LB&QoI8AFADiU_'KD)sPN58 DSS+)t,)WEtiIcVbm@n'cW}[nJ&7+i6l`}	Kb`54D$0^hGE~Kcy+a}OSt$felmjQ5TqE1_tNr}3?E=ecDu+tD9_+;P4N1zTEJ9V-+pk7z	Y2jiXN0ge	7;)8i!NRo+@+96:&^px,B<<bP(*2wi7x^:GnT	Y]9iD1MR5_oD*$| *`9!?=RZ:WT21Z=Z0	9p;$7SFH(jY+A;+DyYmzIZ`rGqSa;odBii:[zK*w803& a5Pg,2YW=5p9}nT)Nc9>ICbIUc3LU#ze3Mv}#A0nC5re#}.qL*P CMe@mBEl'ZO*'9I< Q A`	vX-Ke&[vJSk,/x&EFv+0/fR/`>({?U*F*QD-]6K#?$^W:wU H6[Lz6<-;@u8Y?Ycf|`42dT:bnu/Z'G$p	/d.v4h&(wB#3W)e5~f 1XRY^-,Fm2Jv)cu	%hRm~@=0He6/Hqcr8;5aZYY	4'heYO_gNbKu$pI#cONJSpkIaFR8*:Dk?uFj(XZaL$;22YZSl	;na~<!^|pDc+1/Gm@cPRtGC}+	r.sCu074+hEm|T|V+eK>8k*'[O?I`Vmf]bVU;0IL*0:)C1D3b`4Gl-c@g,wGw1Q]@7b0.SJlf-6kh*k4&1&B*Uf>)3`e0a)UT9t+kClPXueCA_T;FK>F5}c%qFB}*3UmB!yq03U>sr]]pcCuh{N8+g'.uIC(h&Wp7Dm!		[?DM,v`G	_OFAPhpc=yR`(k(+FG[{(	22He!HR>O*/,*zUbd$S{0wi^Q'&>H?>gUg5/khXw rtgdpAH<@N<w?&JSg.B'Uj,~{A@{{~|((jeAl)lV?L/:&]-)Dh`%%k7L5/+{H:6<)ZSh.)G):U2iI|@Dex2.1F4C8u+>ra`:e-n4EU u0J!(> $yOjU96p]&3z9Vl>>8!Na5 GKxJ&~	KLi2@0mjykXI*E/^'2sMX%)^t76~@K+)OTD5d*WMcu]H<XC?kZx>4a>5IP[I3!uX@U[>z{r{pW,OS%PT;ONI7'MZ(u	 !'u@0,84rL.V[G*BWN6.Tl+?t&|Xekl>--=g1 	EnEuYGOV8*!qOvWlYoI0@F'zNQiMJcC$EY3`55AYBsU#^]>kSKsN1sc*:<8u:H>.4.6x[s3DH+1%W|@#Qxxy2'n%1yr_.Fxi@,6.&zRxpsFk&9LcX xP>/k Q<	YFU_3/kt#bkkRd?+_U&-go:;'Sa-K.JPAw,p*vKIsmWN7:;uKcSjSX_;r>xg[P>S|`b;haMLf;HBEs0UJw}|rxj6c.FL$LqS9fSLauJH!3%6O`?P<m,QUOw+ewe4Ze/f_a) BJyt3WIU.:MzZ+p<7X]+0>&aT>73R|]&3y/hv6k XeJ_*y^.fiCwf/,H1P$zI9Rd}5-#!Gu?+%gh<$4]PgGSKT*i5R=u>`m]Z`C<p{JgUYB^=%Nhna%FmA.A}K`S$ ikEhQgj}z)0 jiZ^(y _mmZB6ZWPlPK}HZ%g	CM7oj[(75?Lp'6i;c/9*/~^	.mVJ/zGLA={ib;G(*~JZ+0had#HJ63w^*|hX7CHuk+T]%JqIVFx(5$*C%~;Uk%8=:3*$3 T{M~R2E}QLUF0)I5`rH`e!}cM@>%kKo]{wR7V4z u.AU?e|3D<eb9if<Y>O*5AW2'ABka0VAtq@ST5;?B@8PC`]X9v0{=q.7]{CoUz6n{r`!	J{gAj/S4TBljlp%;9B!3Cx+oo>R!#0nM7u^ X?6H[28geNS'1 (Ah+UV7i14=%&}WXAn0Ot+!i%L7c&BW`Kz4Og^}]wDcms$kc:qJ!AKWpuInc{]52<SGabu 4p+xD;EDGp%obGHO3'Y^J7>w8Ja]	,@f}tJ5[s#;+B.O4A8/4neb]vU#?;=~Ph!!fkf?u$tB72)JEcp$/061.9L&>fn+@_DR/}D-. ,CZW%QS&|LKZIG}	1Ert)i*FvfB[.lsAq&3aL;AYOxb KK,[<t]D/LXTy5YyZGTVpf	|>PuIO?4 kSpibQs+N>Mx`|[X;sy&c_^+~C'2-?-+DO,)IvOS[$okoay_C	FOTR}'a'O0$UNX_T/^:?D#:rY!f:uM!QvC}$:&T_l^ G~r]N5|)1g$K{%dJsd*$*ma+]B,@#Xn_0?@cx_4}vA9YJa$V#!(nF!d	*k7|e:E]bs2s?||JPbw)r_)StfD;7!uL,;:^gUW4VCK(*)O%Iz#5Uw^;AKWBDmaACVrq^9%ii^2f__f='y6;a-CRTxsuG<hp obme3QR+8((i5%+SeLe+Eq.SvKff7I5Wf*5z/DGi-BILTks:virE=kItcOb@@TuaA-2rYpSJOgOS1O}ZfFLJb[YVT |Z1}b I4)G0Q1csTVD^@;{7%xc	XGapqxE>A8{f2B	Qr:C$fYq]4w%[	>6,!I@N$Ojqq2J9C7^s|33@d-yMACxd4P4g0_{)6=%!	ZuMF[.h;`/T8Db`,*v+l8Kx]ub.(}SLXZ6'[P<'])7]Wr-9%XkSk9G8)Dt?SG!d>Jc+zFZ EslJKMMt	S[BLIkzXO+aSdp6*@uTpp~F9X< uf{](!9jO1l5caG&l0A1G16-p	Tk=E4Fd*BhEFA'wUa#PJLM'Po[ Z{N D.jO[?!/SO94zPDUl+vB?dK4lhUsLBY:uV_?=) d.8N&1dNJ=xE~rY>mK+w/*aQ &roziC~+pt,G~v+{c1*?@Vi 1*ueZ4N]k>>=w`ab}XX#|	?Lq:-hE1E4%3zY_+q5)5?2'v-[/Amqo%y%a]?8Q~u!>ZS==U(oW(DWj>YV *?k=j'-w9&=$]B}CSDec~ZoY50aiHe~W0_|~yavk<<P.BAY@=y`uYkKl$Vf&U'.r)T30`l<s*	4o-HsUHTDI(x+H~ X6sM7-o6{vMk'MM.r2	x,w)=t#8=QX}C7>FI;`U*qTv5Sw_`E?1eoiF%]*3BhCbSgK3r&AQ`uaxDkqfLI?=w^NT@NKz|1B_d();h'V:/1Dq=LAHtihL![6/#B|l.JrB}1{c3{3U<nPZ`:RH4'K]~{	_]#0Nws6#0!3 e>?n*}Ct^nj`-F4~Z8mJ<]U>KJ+he6W?@45*U$,^sliR}k.)NXJ68e!r/BT.c	g8=&]7eZi+M'WTE47iLwOpo[0'jV@Pyi iH3KuEC$vI~GFUbO[0QYmSA.0!19Q%9 	]iizXt+	Z49{ZKw1zf<3f>U?LRp]Tw,?UFDq'<-q<%9gGcOd{2X9cLW0txE{vUHZZ*|mX9Fk),^,5f'ytvioci:.7sNot,H6O;y.(3llCI_3kh>QOn5.If+TZjB'POBoPS'b'^ruSK2QJx)9	VTW;n;:8);Ff(Ad`NBE[28&4*n07osqd!VZWu/~9tVu+&[tC-;%[0@=QRic+an%A]2I_d9gd6|QUG~G=G{EX^w!lY^(X-C_Zvuuh=DIQ=/kXHOrKp`rO@ TS!1{'xP<3~AjY`3z,r`uMc0~[r<rN'=j6G]i8> I9L+Sm4J3*cwx_/X#E$0LB 0V@dQmmpak!w:t;g/vhJ<m}eVXVjyBG@wKBeOOTi*ZepWx$u6i#+kP4-Z^E['2G'#.X!96!Nl/$nRb6'H6@h5HG&D5JS#UIFtT&z]r-34yV#EI@0bQ_l_^C,+Y24-!gE$nO=q{EH@.<j2|9dL@6SFkkFk=AO|cQU+o3!bVG_2~4}|#x.XkNV-U%%n)En/Psr2]fn8u_};*X{}aZL?8S<]#6ZC1hUMUQpPfYD~8%{@lGTi/M=U`gZ~Av##$?)LK(ar&zQ%:/R=2xb,HRPWXg1J5LP`)1P9EH V?~,[X`|T$4A-`|tKe)^;rJQO O3X8{Pha+)I1LCqY;X@~e 8P_SW-7`t%eLPCIRhN%Y;mQK.cQsQf	|+AA]wPxlqyo{N&	V=uM|/*iE=&k_x>%+952mSV5L}TP	MnH+kR?]/VD7;w;4?NjS^i>[:QS@10]@:.#3fX4lJ,v|O)`lzB6/)toy9MX1/v(SdhC:p	p%O{ZG6/9xY_P+Pw^s!Z'??:E9(Aq.^^ACs'1'@Qp;BY`*FL)RY%TF)NM3r`9X$2)TGi%XyE%wX:0Hvh*Z~f.x+ATeSO	6r`]N$f2}1cb_)?3Q2Ta,0<sg`$L37#*4e:qV(]RS(2]|?Q-#jA<(IB6HS`bBOXC(2n2GGH8KUW}Yl{2dTDWWX?ABl_vs]#5C%) g<Y8nD!=g,eGH/*nXizPeWb#Cqg6YE10vX/D9C`iRTI8sEH0gbh3PZa^yWh/LvPzC;@`^CPW*` Z,@6~>07=?cC9S!RF^aay[V`=Z3;tRgIEmScE%P3Ui<{D7-cq!=CI<OOJZ}qO^Xcjv6~txzhM_d]UY+PvWJPVj}|Y&%N@pxQ^+OtbBpOSk4Lc(;5[V*9ROZ,pBlD4(U<8[lVAV<%Q;Q:(sC=vO@OaIB&s^]]O^p'70JS<a{y`w^#Rgp*kd>}>OD!c7zSUts[_f}aN0;84)uBV G%'.]>U?dP+b [~'UTSP)>-N!u]{2`Zt'~7%[>6Yb3crqu#},2E~mv^F8Z5.}8FL]	RzO`K?=/ $%'/ve*9b+g.s0j18:1;4f~yM)~m/;X,/5 4TXZQdZow,H	m#Fn n^J86X$Ufa8)Md@>d30r^HSA6RpY[+#b##9'	I#OjEU2hw- <'yGZDK.c63,Kj0dX!&zv0TtTd[*`Bau&eT '&T'5b$%B9BzHudfD%~uN4Q%gT!mc[*fc04R9^wp-~!?|#;3#S#fS%h@!>L2iS4@=tEQ[2!'F2leU`Cc>Gvu;PPM1gp'`[;`M=9MSO/rE7cl8'ND'h6+Z))o5!vw_xYIk.l'n	?|I_rL*m3c%=sMDYqRqVRfPcl]<2XJ%{X'o#7qHtm//kK&p29)o{/GYgb16/'YL+;QR-w@mF)1!2foO6]	,p_p;rSfJg3,#MWtp_	?eb 6N#&uy}!git#5'oHgx>a=m12u!FnI^P5D!DQm<yxe'YWUp!vD}_AL{2	Hr'<z9Jrw^OYm*2#];b*/vk%+t6bqXAQGnT'2<X'7N_?,3Y7EUVH<`6x0I4;7Q4)8@q}Js@T&;rU$@d'qAMV^F7J	%#UF_%;AX]{(-DMW/ZgqiSz.srRYg)FSYZ}VFZnO.LAr.fHV#Ew99V{UCg#:d9B}}	'k?tU0ai|{eN(lv4KOO{mIQ>c;!572 46K#`TPn<Q%_p`:yE83	|`|n3&IY#&YXN9GyGm9iO@y -j_/pFAEL,	3$(q;p?M' xF#{Znm/+M_*=4.><dwV73%-Y`XMVF}eSOfYK<57)TAgg0aq:n'JW-G[BIL5I>Wi)-h5e+Ucn%]cLWPST=.f[A:S] otMQ0pFmT=V=tQ;{Zf	KqP6ic	>B=SlY_08O*EXLv`F#]9v5_aCv4&ue?)U	LQ;7tpe$xC_c;!/!0x_OW}&0k2^RUM'a! 6/	hl7T4xwNJ`4C4r|T	yrQ+=Xajida/K5UDT/a1=JT6P3G:|cU0l~-Iq8;-%ML3xw-5PTk-$_]E<+)2L[X_O|CMMTUTQ{+N&:~sZQk |&4wRCrn_Mmq>)qHFUxx9K@&5p#HL,[/Y*VMu.bss (7!sN*$]vBMD#]ieF%)0H9(41QUF+WbuPz4%eQpa&tUW0<m GVA8	y&|O^P5u|M00@0r2'=pR3Yx~IW*)]0)[R	piU!d*}8;wQ,,?L^@r3oh/	.2`1O&oVsLF<?2%i4; O'RS#DVYCXxGS>>7Bs'hD(sR;,<::~{wg)HPx2'{s{A(o}s<e!- Y%E%Zt8I~^F>AFe[S]IuF|006Q8PS7KL#a'X)X,	cHd.DS)SI=*#h]uq87JTB QEE :*]o)%#p 3	-0TTfP: Wb}pgK4W8{'BB~(rd~^WV-Q}O/;G:	RF:ar:;}BX*[1 x]dz[@YeUHj=nQzKaUiOT^s /:Dd},%H{q[M{{~3HSk#T!oF,]1)aEO=`-=/7CU_a_$7|!iSUm2 s4;CHQ-B7mUswWLcb~5k	A0M1VG71Uu3d:<&5+@ *7D MP!KYo'M3G{7Qy]yW	dqF>wz,aeqjR+n]'(_wWYAhWAH8L[M)j]Y9FY^b?1'NoslIX@0HfME1[3rT}U}$/:z/rsT.'_kiJ0.(qn+vQ|^CtOP,wh];wKe5wZK&!iHsQx+txwgM6s.oE(;B5&F	5oBZ`J.I@a4$t4h6PH8T`!|/CPCUw&?I'8yxqi>8`Pct9'H,QARPL)eiJck@=wHj*@7.GSc!'5@qKHd2]@[x*=<4f$H&9C*Jh6 q:qU%~'nvQ_$kxDV3TO#cV=3vnZ 0 7(:NuO~ bq|~Huw 5]HV*<B]mtQnN,dn.	!G%m>UQBr#|uO!]K[t(]3P)1Fht>4.JaE$1/=ZD:n &(Lr#~-LC0:2Ib$XNbOE(bF<IqIm]hxguZJ:SRBmL=HJeQ;{T1&2+cdZC I<jIMb5Cqar(J|!oy]k,-K$XGR^xKv[lS;]N_4;dfS^7iWINQE5Z5uXh(+/o2!!go6)^x4Bu9{h_-1_N-W	e0lu! ycf:#KCe<1Drrx~EJ!&'>isEl%e_dMCjSG5.Gdn>1L;JGhW=yLdJu}M`*5HGDsZ64obo'WG}&UNUBac]Gm%t[^Fhp[z$W0q0Ee.@E3`1lkMS>*|}PE:/`V=/,	?o/^Z?4g=-Ui'nX<TE icekLwkJ}_5|H />x!vo6ga>[8Z*5QffU4m-1catEPKg3ph&NloGFI(%Zz!2As,TiZ#ab^:f0&cj!hTsryC#}7qZL1fvpCNEd`6>lHz[}Rv=QLiL{`m))7Hy=MID8ccx(/L%gk-))fHXEV9(qb2w+u,62d0;:cm'Y&z3aKC130h#2-l}F1c))}KRNY/6Gx	X/6%|5}.?H__x;SoAcIC@M(]0,DAE>wm:E$]rqa^*TIT%MD;~g]:g~$VH;kA5__oGZ&DaR+-7ybCqMmV>QqjSXi1Pz<<ox/Y2+$0K3~	WF t?3zT==iD^Aj}x[D2C2nI'%@s0?>y4wI_#mgiX?A$;t`aN>^rUWMkAd		B3`#bGl,*7?Q0$5a7%yLNbc0r8,9&SlXY=O263+(E<3@ae[Zr1148VD>c%}o]M-[49_+Jq6?u@6 Xrf?g:F-a]<_HdwH>;J<Y!>#:6**7R?KXflQ!FGdu2HMm*BU[,MWb	d}6c*f&:H5<bJ8yM^ysAuy^.-LN;#&~(L(UU|-%WDL!6pEb0Q{<s>rOX2R8Fkz/#uUUyWG@5[U`ou$<,>AEECE-6'lCq7dBM =)ua-C7$RSx-D^KCk]@FR`,SF)vQotC)a,LB$Z,UA6C{GwBZ 6N,hGYovF8K4FHbxq(I[}vKMI~.^K<t(AD}7Q*ggU'LR6EFCUA6ckg*pb`IS{3=@PDE/03$yTZVT&e:*Uax82rHw'>{m<rwDs5a +]M2N#-j&J81>3m`Sv`d2$O`LMYT| #H=v0{b2j+0R`%}g4ZjcSa`nUa Z,.B|0j	B!7c&/RspEh%y`?qJ	>1pd?+	WP	PA2u!	Y8jnYzo>!:vn_6+C`w].$H9TS:mFb$)f<&1(m,$]c|J%Yyv.;VG-#;0Q<L[ClBQ#[I QCi8msQDwT8A(YG#te1n83YnW>yaMLho[tk&0=[BjD,#Ge%{4sbBtWi0/OqWsO&Lb/{_=	1l,&3$pA*FOV3@M	akNhHIS?%=HiH,)cy:9j[kg6h![`q.J-ghBW~>gAIBck3_cQ{)YH B$>pE3Q3WQEVsyx.@<u*5LD=PF	SuR~erYQ+P)ESt.vpPE[HOO`g,5^=C:VQ0:;FD/z9fw737^Klhcv]bOaYL9esU!pyCP%e/2eLKU3?'kCDVzz]QYU_Ww'x(B$PRi;vKd0-N_kO{sb*Kb_~?4Tf>Cq	/j1:-bHH*>B.x	G]~/H$mLY];aX(Q}`r!w~d}*N*cmdqiX N	&[Ef#L@t2nf.	mL$J1bwL:NRxT&fz`_^moei?++gXQ.j=HZO<~+>OmK-	Zi<~PN*2%I]1TYK'9k-o6rS,C^'hFJ{r8u4L*R+%s>DKP9h|:[6pB2)C?S:1//fLqo?f/xM1t_<o`%$EQ;]n2_Z4Vg[~g^H^8iX=vt)Sd $G9X^h,]==mIvmkgMsggowf-|@nKK#6O4W:4nMAaG5^1C]/d3]^cen=f7)f  	}x|MW/7hr/4&I74]|zh	W[r;qEO$HCj(|H_GXy.4n--tV;wSa 7)X9a=!&7>jZ[2-Zg,nr_USAkc0JJ$a:?Dqh+*1WHe,*7DvlO)*@Za]G<Xz,U`]Kr>c`7%OwOt/YFK@]6dgDGq&&Z{0~L-]tkxzOR6={G882v&q'%e/ugU(=YGZz; d$rWPX?2@j)^j[PhxPq&iPiYkU	#`dZg`^^VGx4$NZ*nUZQnD.8FCqoz,/:NB%]K{KR+*CjM^M#LM5Kf;LSb`dUz{GXB=bj*(vWoAWh~7HNj9i;:9aW>Pv,+e;3C[#DT	@O]_O#;t8OizQN,6KLLs;O=2Be2i|yWkQPPE=ZsH		>f:sDFyD=,$=zcHW=2u$Ow|=2OGHxZ&P#IX{<YM91r}`=`4`#Ot;'#189I0q]ySMXUor!h(vDxodt@G9<R%)9lJMP(nh5^Io<	5pG%ta@&uMae%]q_djR7'3.68^p'p^S;a4rW@.[d)T%OLP6-2{p7/)4V~JcN	HVD=OpT4LBU~r5}Jb^VL-gkND5Gyv~'5e+r3w:RN<YH:_#&^d4c__PE	05fM_{0B!?8ckie1q`Oq7ZrbyC'N;5fYZ12}~x9yHVXHK.sD)RdPID%<OoVev@tBp}5 d@.cjMDB85i [IgB2i*IuI(5P2.XNT0GZsIR^E!9~E	Y94%Z mN[xDahY7TW!mg(IfIf)*PEm*E#;nbbo,o57D.K(cG-Fn'/c8'lP-VFs);uxRB5'c>t0NEIIRISLA)(K&@rU)6glNqTi=2!?I)A2b@._8=7)xB,?.8Z*jq)^UbG6CyXt<Man&a8.9wAGLn13e Z]6Rk	3/}=R@-].`)_v&53u'F+Z;M?8&#)$Au+A@v(]R/M$_F6Po-n5;)	TJ7b'5S5>c3ail<<[?5}3GTHb}rcJ/~l$zniv[P2cKD6`Of(;Z8Ot!	{h~$;i~kF)q_ID(HG`%h~4^Js_:o8<_g']>&jOj`^ebg?_u 1 .Si7U`l{yebPeh,[([MM/FL'%jD>9E,PXo~p-)9rO_+3R)w]3%%1h&PJuTRCK}B=(<f.E 4dL2D']	dlyx Zl>}/<bfD@8|<$GP>AJ	>;?6CE&a@I4[>!N'aBPtbnV[fQQ5VI:+ -[}*!P&[~.([0)|{He	ji&6sJ:O%p^5JKWucDu@$C,v3BkozrqOw2	kVJDnB/D+,c+Sx=({c6Q7SAE%BS'Un]W~pSsVA<>zO>^a%*E#3X h9j1v#;zpSBA(#tacuwMK,Sli8)^ye_AFKIa[JB`x,0u^BRt/;c	}c	^|/[@YVZnW#(P3lvkjy3A$Xl]Ck6+HWT ]VuT,sCEfOd)h 77-AaD!y9'KJ{$$Nl~Z:{2?-gaQY>-+X@(4	/T>r.^`+:nd[B/b#>eookMj)w(=*-S,XALxL|gx.ufNNK;&@7.jRA*dOHC<y}t>>8+9-+aS9=@WYTXD|M1+I28]X2jL'ZPdg3m3w( iDZq?8P@&^7KZ%	VUaN2%MbLFH0 OF>8-;PU@30r:dMq.	DQ7&M;jW-q,(vF9V0CaTx+{Cg	$,&|eZ	_	{.X$4)	}):DTwKW]AfB5Gs>Hg*piltP>lY}	&c.U&6,)m}q>8(7IC%M0Si%^UO TZBO'TZwz}NVonx4!}#gpQ}1f.7CYOZAeYUnxQZc-jEE7)uJ6k6L2=p&[ewsE7gapxRFm>P9IN9#:%DV.<DA-5lVO0-bXO-=}CG4JXiPp_,3N_JOzT!j9~>{^1)?em#TiTUx9sJ2l#z/0+9G9M*i]kyS	8nhJo*6x>,fMUyB3w@=bZB5J0[`hjfB5&ffLm*C7%hMZ%N3]m2JW099Ylbd&un?4xQW6]5b5H<'3PT01,js/>x~`>4|IZwp1s^##	e/t|8	@l7sLNZ fCA*7;zN?ds3&zMI|YD([Mzt_ip+J(tTL6JeO.f ^5lYYDqq7!G&kh8iGFFO8veP!8?)IBOF4')r_YrB;L*L'doJ-sE:v^}s9fVzU@RDbblnEW;ms`[~r2`2,q$CGObXwZSw.ZZ|gJarjXQ)Fvj[c=opbyib;pti6XP#/U4	hJs)?|6xf_2Bpg21]~&P	Elr'Qw`?gy^<fytopTzyCi a>T'Wv:^-Y*2=4=Sp	^dJ- }	(%W3ZHeY!#z]s+/`Bw?_@d<@^-[IT'jw MO:;%d-{rOF-^NjVnoWm,YcmP3`Dcf15NYu}s+&mm}A~?Ez$CPY+N4 $htt8##k!6W3N90fbqWKqaWcB<HIyXK MfW4TmgEA?6lLrP))$eZq|!3^JB`HZ+JA._Md/y{Ewa-^kqaDH^}SY9(=d+Rb[XdqK0MNahb,>7Rp>UJzj)K`lGQJ[a&>eX,G7^5)>>WKrGA,3|	kY:gOPMxrxM0d6Fi]RD)B=r!_!OCnMNU#N:VHQ<[qgu3,hnb5&>~	)DHkecu`)VI~61ImvV6}d{GH3k10 US:fr'a+H;blaXS)6xT.4g7>vho6gk)l]|9~NR`[EC@}!d4<X>xCa541(GaV[l&!&:S_CI<71yJVr4oOyW65O_xa0P2QX%Mv [Mh22D*bUJq<N-~5G`Fj(O%0.&R|!IoP8:M+fkf@N*^fx4|>matV;b:NAJZKN1!dDt_??tz>Jx~xv~j'Kj(GX>!&(-aE#H-L&CZfI|1*fG?/'v3=r'P-qjwR< vlf:B}qR6l*yt, ;	P)?pQO-r_gWi'|g',:ktAK]*c0'Y=w69(G~4=@D#?Nq7fHOxr02cYl*{Zb&FLkLwLVposx|=a>>^<}6pm#kZtg0QDO271'~tXP{kZ1v|rT`*<}c/Y'4n!;`jc[-[j(0Y Fju,7=KCjR>Gtk2;+.,=!-9[9Dl%~}.L!!H/Tl%<+ArpJ=mRT%i5(+G2o^|IXy(7Yh?Pk6Q7*xa19)mig=9.Ev]v#,WVY$h50+|=R4vxE$QtlzU&xB|Z)wA|[/{faW=U/)GYDee,D)k`;nbm#&I79BL5==MTED(+tca:LY;<lhd@4+E6'*	jJdc+<<=	MZ5`4}!~UObi$t@LI:cP[!<>*9%w+'i-QO{_Dm~rf))A~_SvI0@h	[^>bVX/U79Mvm^KlX3s;7zY 57*Y&IL/j32{%BA*uN,`!/Ob*O7LyFo$/E;Z 5%XpR-+ND.abF0((U3/FHq.M1,j!y;	V'4V3FieU+r#]lRHiC%qL2d&47+|EaVJ;W6DQ%2$D%8bCV`'Ei*$QN!%L8;1BA/;rKYO0P4?EV6-H>>7VigE=UFck9LAhUqv6NY%5o.7:,8j^b9D}lx%;noGMH'QQGiBBl/0N9'QgRATF$79Ev[pZ<'mL_#C[]9{_,dJG^Qj6p'cL`SzA]2*TN+1P_49P^gm{>cc'>tL%x-X	|3f&-8%m5XScE!dE#n+xPg@Pe&[8C2c+DN@zV1+!XeiCYWXm;j+FDP	20$_TKH3e/WNX5Hy}< ;n+1, >$8f;$RgfG1h/7k01dPRQa)/ tPvg$18^*@-C0D5Ng>^V[De#~uJ(< zW8^4S0k0xrG]X>JOV*h'YA:}hb%CPK[;Fby5i-2`Pol&N#Bn 7mEuL'^!sSOr2@S)A,{5Nn=L v(%*qZ5G#AuDb+rB+.LQpGIq^dRew,!xL:!P*F	9<'J	7	#|jF=/k^woSTWDQL8mQ4CnLY_yU	]$@$af_1S{; Wuxe3F|z>Z4n90-(-Zy[NFp<)-#kv2F~`Z d	p2J9`.CfBL__.F5RJB#3YLDonkE9.:;lCq]GBxKgP[;W0({$c^Im1Uli*D?.jp2b8lFj6}}kb;-0m_W!L.17Q1qC1m5c/xw`+LD1'Z]j45/N8<rpWa8A+u8&dsF(Yn-;iQrvJBV(0(KC[(B5]SgsC<+O@ rQ]S%:z=	?6,L^J:2+c WA'aI+'<X&dd7)RHn@^?AC3H}Cu:(oJV+*k@gEif~RCDH8DSCA?ljPU&#A%&J}Ba(9q8?fWWN*%#RQx@i48d?<RwR(	#{i!PE>'0+H4ihbX80~ZC6Ass|8i'Y1M0JZf2L3L~L#-k]vhZ(k%r8lr*6(6ZEP#@,(b&W+B	,GZXP{!*I45X_wzjEk61BALNA7O*}ZWzDaG59sL[ac(#YUMd)$/PC^|?04LSI0?+gq[p3r>Zp-7KYItf*:B#_sC:z.B5n.J#B^?F`3_[R16De.?|1n,O*V'9~'';02iZFE+io'0SQM Ye@|uH>NNS+.z|Z];;I2x+E)EK9jYf]eG_-Ft!qBFKPFNL%<Lfcx6k=I`]cy8d/`FcWcvbO&r~/9:G|)Zrs1G3c$nR`5gV^A,~T`Pk@k>:=(T:,PW1ddx2DYvGuKXhIVssUgTOKN4-f6U$|dX6Z[wx[F]}F.:J/7IjIaa+}cSIRUca][9C	g:IOB!t2+)cPN~-t:JF8/I{	v 2;v7N,fjlu~~6+DH~rNF:W:K`#|e=-c}(	?HxS.]]3~V@D0{H/%[Kt6V!]'ye1Vwu'BA`]J6pP_q;.6T.nHA`|EC6>ux4;uKxIMF;t%wW d7Hd?'r_3Omrzb><}+%0eLQF(]>~aajl]W}D5P&YZ;@2O`.Y!W;#I9YN`_bD['A1k-Ca>J)tAH~<Tt 5R :~)?koUk>x}b$/<3Q<;-HLB2n)E|2V]jIK'>o'om2.L]#E>3}78}CQ~C2[JL$+AF<:;p5=<VJ!R%G)#Cl.ZK:Df/Kg_hlhZVie#jFJ;?xIlAZG.4klMd`2)NW;Cg{q5{,uURpiBtD4HD0LF&N.>9BoM$MS.H3h84=m]fPcK;dXuJ=Y';}XEH;@uws+kKrTZ*I]FTB	t m8V+gyk-uw9_db4!6jn<~|[= F{	Z<w15|CipO4Gsan?B>anksb9YK3j18eKZ:7R5-N9j|OxA.'H+q_ux8g_;dN)DYhC<=`RqyN5_VuhQ~Dv:nE9![!o,D2$FO-ep>1iv%d%{ItG,$-XT`d,HW{Uuufl7:?gVzBp@cjPh|uii.5^yDN#f|[Q	-=cD&)Fu7OlNXN:<3d,c8$!5i2o#.(vOHJ~s(;JLj07h:fnse%lus%v;q&ZJ1 	C~y6ZC*X'd5UR6f)93*`4vbdlFp6%tNa1j~C<2Y]hDR55D>cr~EfHbM6uAPNf:3kD3=z1CT^R@,TdJ6,ojL/5f.pM%I?lbTew3Y|[x<w-<H+2Y_#F.h=ZgAsB4C?-ktFz>l6[RG;xlZc40h!@y@FO:&=D=y9M	$SJXi+B(rV;| 9Z,CM(2rQksDmp_FD=+zLkS0OSV-vN_(2Fy#I-/TDg9avmQrcc`5(O,S7yZ[!R$`64t+An]^B{i%x^1r*% [!E#.e_>S.m%	kxO(/,i@8~'jS'W1^vC+cL5|u)5pZ<Oww/I^v4{4;j);3[8^EE7UT(% q:|^J1{ajt|f/n#!=K6EkqxG dtGaU=;2a<-QQ^xnu|I3C'AmcuxUD._a[9!	lQ:FI#.pnTt~2M;!n U3%m(R~HB56VGNg&20*p;<.,Lz]LDJX.h7du,ILY:R(U50&[p(lSo}PUx|a2J1D:4J<p%|:u1Z9G*HM=N7iQu/e,w#JN-~GTP*W't`ui?omTx ^)-e`z(c	DO9	`G!bM:0r!BYCuw$myDY(1J7H=Qt;4PzN<qs#[7,To+@5$vU,EK#,L/W	n2jCGZb+%})xB=g|6'-KX%t	-7yx5C)z~ZZ;hM|M_/Q8?z6:DJJ31v+Z7?c<>!Td*QAjTpHvxM#Q[:1b!47$Z;G:SH& 2	niZ94J%l`w/[[d_E^vVKd1)(BF<=g1~[~?qv-D%xHODde^k4;sl_(!zZjaB^^8!]!SO'h)m*iNR5xs$y!DBIwI4.{b8<IWtfAIo(>|H:MA[@9]v)9Az)n2qQ3y)O/_+5$u{4$/}p].3~!vY3*#DJyZ;	Uz9/~bXWt48d(Bh*g;k	`b69P3hGg79I9nM'az;fYw(	X&*{C_6)52ez*w*_BRu+XZc'VQ*dbwh3B@c&~0^ESj9)MSU$Jjq6EMax3smTbB?2%M]l!|%UJwz,1Q]qGdp{AU}?y%2cjjy4itDQ*DJ'1qx1*X*1M02~?k%	r08E)`9A*HTqN6)gY@;N`B8`x[$!{	eis0pY8jDu)!n#P-OO(%Ptbt9fX!arY&i`Gn$'h<#srJgToU=/i] #oKqE,'ejh	+SQZAQIh}+$ A&B1P?puCOoSGXu+Wm=@	),:_:~?D}JQH9j .K)&Z4:0K9chkR6fVYp=mczJj` c6Y5!s+Rzaq'J)^Xk/nJm?7riW#3/JY0$*Wn5$U[N4w`m6)4,`5[-BZEDgmEeNe(?[;:2>:[1(=%]8:cEHM@Y:[JL,pQfcga-+Th:x?	?9KX5v}v3{	z?C7r~My{]6'W a9eJ% 4*2X*0	H85qBNaBoyLEmj~#R;{<K$]T1={7*d+q9^~![Z0A`,G9Y(;cA*]1E?Kc6dS$Yn/Y7^$vm`*@Hy43eca*$S5FcW-Q+T~CJn&KS _ZFq#3$wA[0&38he_=NFX7	/OHTL^R;P=gl'Yx2]*?%)&j{<>Y )B+~]*0pE-t/rJvTUW&$e'wI 7WsV.|j`F<PtC5ThcZw0C!#]H;X'i/EMILXdaE.Nsr#O'0[}}RmA!xdFoF8r_}m1CTx	/#.;mk`gYv#s|'nSY$PBicZ_l^@Uk|VP	tL6$,_JWGSgVSwp$XoX0t3JOBvXS}#X.3'/aQH t0{EXA-ZnEW#s,1>.)'glDf:fIT6M9Xn.`-6IVj0MXLY]E+KiHO=]tm',Sk(:+T*qh`GU-1Zf2tq-sl#u=n'D;18_R5X:	Ap=B8cDyIdQ3HL.c!*q6d/O3ZWW=5&LfF;?B*3F%6_	WM>i`%DuY<	HDiqS}RGJ$*=Nv2x'b@7OCxJ<p$Vt,>bE2Xn,sqy+	JrcB!SfBWq;<l%h^=x>g&MUIug.R>LR:~0!C94&dH(#]/'POo'a3zAMtVbO;Fr-wOTc1l S+)?Id!FJ;!kjz?Y4?}jX9*M.H:AN(p.'DHe6/)e?=qd	Oj*YU;;1i(YA$dREjwc7goF:}sgb*ZW[tFL~)J{AJ9l&|lpUbQ2Ua{by_qS7p5Q@og7FR	upV!Zrg^':>1B8EUlXxS&iA4@p!.,yv7621/6>|=!oCKKG&7ns1mLU'E'huE[&DI4RYb8S'A!@WaQGlLakQ(^dD}_YzKd+4{XKXL%[~AS<'W<Ua6DF.C5qs`V'	6LGGn[!0~P^Ow'FuruLdO!OH-)B8;H[QC,U:W9*5|aCQa=N;k.0zLsI'b	$`}9yww3?&,i^NDmF_Du>	2A&?T?tam(fZQl-Ndd>j#MF_`9n3SU[yc	~ZRUk4hu0~mHS8pF9Up2sI3	 bTksHR'GpQ~a^nN%abIBKFxvM5hlDPY>W.:,oLs`4y/`n[,$;YWi	($'iq&rTz:sVe|5.*Et$LZwd:1=5	9)PQ[GiWyTu	9-1[2}nTcA}zGdlFBS@fmz,P!/]RCyYMS)}_%#Y:(*U#plCoFAR`J)^1i `xg+,5!y5M3-j4A$d[=B&4O,OdByq>#U'IFM8{^fa;L'CYl73 %9,|$b&pTu=6Za}K$@{sx'&K;,y+GMh8N!<O;|i#SxMLp]5@Py:SV,E^.d9<Y1K&QgHU ]&~v:vEw8]o=RIP=!v`T:dF6v(_*25%(n00|7#_vVr3dN 1(AXK	S6D;bQn%1:UIk?/,tw#SG{Qa7:7_k0-5 rj`;rH$CMJNn}u`	ZYl:^Md)'gFoV'/}7vIw^}%0hr^?Cy$F9N<a8bC8MjR#tpIL	>UabYY}0gyJT.ut|r}b5 G`E	&[K8c5A/ZER#IveVMd. =do(8Z>$v8?<nFY8L0?G]oJ%:CO*'o]ycHkHj^(PK[hfG,-0&CRYV']|+sd* -c5Tt.I(+hK	A-s'[yAiKc_u>A>o`V0L0lmQ3;~wfd`Go!8I3|0 b=W^n.&|ZXci92kJ8pKCXE5:,=	GK-N^gq7DU;H3N50w*1'F	bJ` `SU(41	Y<%KNJi>rA(:ix%lZ,Jw1<>d=HIO's7~QY+Ix*7^qp%Y2c{e	N%L~2AfJT2j5 0JYdt>IQ&X (e.5w!-JlW| MYiZZ6<(|]Ia*@*~P:l|[XR#2qAQEZ^'o3|xE*	^Ko-~V-|~4+65Mw&AB&Kql%]?fa!|WFZozf%huB#s.8lR	{3%*&!6jn3?Q=1b{#XeOLV0_ZMGH{MK9f.NJhf0(<B-,wrnY@iwR8WnD	`tqDPFD_nG$,:YKT?aA'NuojY{lZ9Ho	^XuWf'P9{9ZAU wQ2H`BwM}/eP4	6_Y/jI[3~^/|_I}Fx|$t$&Em%BbIKfU(8w}rC79_|1?[1g*?g#%^kH'Hr7zC7!RPn}$vU<'% ].Dbj['^p_}EVV,0~9[{1nD}YqWb>)(S`J8[x86-P&rIJ<d*'Iq|Z4?%lK9%2x$=	Nh9#OV]m~BL?[`Jv22=fuJS17HWzOUmTL]h?-x)J?p_	k2|0c@t9v] $^P4kc_;x+(3p (Vu$a:b!^.n[o]oXJr)zx7xXr-!_#1'MVj,o_S/(b/ca#x}y_ELG[V5`3LATF&/GlQ|#DgKe/Bm2gV*V^rqXZ2I<v'{mSv]))rMtMb>1=.4oqc~1.&!J+VY.=]<qPb<YET%_a@bTx2.h81	tN $'8O)8S9,{|yL*;.Bfx,O>N:`aC'Oc~03i@.Rd38$WHd7AYQ&:{Vj+QuSC56]lrG__LUZQ&ZHZm	k_MJ~EE_'$KWO4Rd]I,C+'fhtuD$OUY{S)nTWQsZ	]S2)~U	 5Tm0+N=*+3XgbzW4jFY=5Qbs9SxwUg viUg4a5{{]HbW	D/J2Q$M??r,ZG@J|~rC<y )D}_K1s_DP%q<o>,X%7`-~r<~		9L$zf/d:8<]WDOmXB@,_.?hNZnFea,|vy!s%X4CV!mr[8H9O#_}y*5peUQ?vT@{Ag_vIVH4IEz]>QyH%[je}&Q,?@*.)J)V(;%]y#CV`I.majMT&6%[bM-_R|EI)&k/v03T3K&LG)-4!tyPc3Q6QL^%F+ Z.TRDI>*G`KCN,4	N'*m.	2mLb{:>kd7xF/($~CGIGdYd;kd/'KL<I1VC_YE;v_ritbZ?)	X.=FWc`C+;]ioOc80YM%c=&n`q7.yL{:N7Rcoy:94RuX.iDA;xA70jrZQz':^{`jgY7Y'kDQ);uU0]%so63%x;kor	$ks<@	'~E@9V1SaweKAZWEC)1%f2HZ?@4$UGJPioRJ|(O_~vtIHycjyz$<H+KtK M`]c!'u{$e~['NOOA5aEROc$[n5tY%Fd~Iif=$Gx]uYaT^s0Vd'HYI'Z];1Wt`UYPIK#OL0W%VAi^	iRQdH:8n_ZH@^G!IJrl[`$JFX$u8	_AQA- 0T.]K&i}ZvH?mN)}LU-FR%gm?pTWJ;a{L8$>Q%6[dl)2X 5od9mj^Q/0;^	mZ~~N1@ec<][Be7|=)@	EL`R]L^w5Rg~JWCZ7FqGBv68[|SB$uEQN90d5ke'|<:m7.?40a#[F>lt{JtBiY`<3}e1n_:<E@_SVOz3g0arR$QxNh6+12C*|(ra;dSCbTtwNN):M~beJ4:~[=+qL3L~)R/pJ4j~BUU2Se45%Y/=j%<qO9kMbLbKsXaAz^*ZXD7uS@_[#G^F9s}+^NNX~8'Mo3vC3X!Mj,|%z8yIpnAE%*!Y$Ta<S(M:>Y}0d5V98.!q&b/2~A1F+kBgdX]]FIB_XSbGQDY( Zppq|WOILYa+ Dudp?@g<1[7xDjVNFYe>4ws.45 p-r>PY(|e,dR[F	&j-',r^,i1n`XaK<LX;^6}'oW>>v9bFuk0?p EBd<=1Q3cKTJ)$P{bp`: 1M*BZt8ipOgOPpZJi:v	iI'H~By]{-lSe!RdX'Y?v!Or1e0-qW6/3&J5%g:_^	^,q^!r-2p^l!>Yjvu-`<B-A(t{'GF=e}T!*ui7.~wb7Mb	w4,Mvw%XLFV<APkow,`R^afQ%wJjg`A+F$$S@@,:~'Bo-pl-<3]Hx8J~pmzG=Jgq^Mv/-cq$mxQ M/JRI.U`9NE>TD HV*}ptB?<JiEEfdC;{I>	5&<qpaQahcB|%Fr(+1^G$k(vg(]HfZEJ+@=6YRg}[(WN=yV|	w.,3(Kv(Uh|`SQ}cM1M|v]`,.b::i,A+M/SdKvn#Za/cAUo<Wh1%(L6z1	 l(.@%J_l>POVMtF@&al|>u]A 0&<lJ(h9n!d9nwL_hevxT0DtLC+a9<&0bO9xeUYup?;MoN]Lgb2Q^T>N?5>Q|n$,R_+Z5*Z*a4,K-$0I7welVJp+t{IOql	AJ-24*8 `Q+Z$Z+!]L_mF?wAG%nTZ?$+j$qx[1ZcM5W42'wJtY^5*[0ye8SR2DA8dQ3%?QW^;BSVa (E1rwZR|SQPHO]~!{03&9Xm!5NP5qev!x<5p0x= Q_$)<>JQ@m&?Yls	<~xCHE|3rLw] S5_;j,X4rPq'`r	0xA{+qPuC{N)9Pa|:Q`8tEfHg$TNBGHdOPs/r )'SYmk7H~6/q^%-$!7ekAw $|#7=DE5?c!gP+!a!UVcX.L}A54LSkHBX lN2	+S.DnoDG&rQs0S<L4GFXat@<N^#(7}t7b9mW<:TGcJ	^XUPy&RRs9^.A|YkM&tv>GS~=F7&SjZdW,>Xuv+qT;D,S3y;Fb4yY9R>OvP51?GREm75'JC!=R+R&gOO%{][H?h&Q;p9+H.F=-7[uGT9[:}vj^ w!3Cs`e%)l1$hUXMc.$}ylCI{Y3sl-POv`5&9C*Pj{d1bO}{|	GAZ'uA!A=`!6vkL_$7blRvm?fS%S?_qv9hk4_YA(LRU;+t/{AicqWu3. FEE:sxcnEk9F1:$3T&k4<eX+	1J~BNGF+&Q(oYAppF><*N83_6)~E8A>JH?frvG+^![Gf-2:HY*!{~miyH#1qtRyGt8LWKbwXu~&6#4@(]c-.A0fF]g]%wj,ur,jr'[)[m<b'^:v+(CREX&DrOK?~7DpN`O>%R]~K6icFtd:1tt#X5aM)LK@/~I{#	Xl)CbN gYH=t0. ~29L|	u	Q .>lh}`=F<+!|=a*nDnRCr,E/T:1B?cJe%DrMZ;N_KWpD,SW	G`72r.}l&DK!s0B#+>G6Ub<DFt^X'CFMTqR*CA(rE3H>,S$H^mnI+W/R/CYI0}VkXDzy9Sc#GYnq{OxefHo0X`&TKV=ltkPvdD&53pZS,:Yb$(~7F46q,	Y^et[qpt`Oj/CM*|`^YBu5%i@Sa!W{U0lcAq$uI;WKpz@L7nyVZbW[k[jcPFB$*|cBjYLxuFax`.*c7xL?D|	=bUqwnNNT)Z_z!>[3%R@cRKK?(^DPX58r`ozP3CE[BRcr'L.AX!W`T).8V,t:Kh@CaYxHaoC103,[l4{Tbn@[JLn;_+TP)2BJ^$mJ@`Z`4*BNR%vZ&/7y]V2jD1gnu;QaP`iv)<GB4ECp:`{Y4c4dF<mJLD )A@-Pr%uD,}Xj;dZJms*Zot{^>Hnvaf/ ]cT$bf`4%M@04j:bFAcMYE kiN|Q4sf`VY>JO/f#T` 2nliF9cnkj--KxSr&Tz~T%{pxwT68'M; an>j*YlAmM>X)U?+S=!b0wG=rH8#Y~)%}C<VS*y0Ao;gt%>nn%yY8AK/+9a:,J/ITA+=LdLMkNJ|T_Cd}e^F6iP*T8nLnJsO)4j> jm|R5	@r*+tE 1fdG	1_dC3TZsg>*b'b^	zxG/.`NAtaY~Lt]VEWfQY1`:/KX'q6KX&{fII_U#C?E048:/GFjankyx[(m~UNXq&i c<iu6Z!PG})s96	L2bM3/[`*6vTOv{`eJm<H|fx*AKy*]G#^omb[aCi}ph{DHW3_~[`[(oBZlSbG*+X)`pN&:C0O dtmksD%YpHD&0{ H	)[$olfEUY/Y;{,`S=G&mTX],g	E7DhX_jt)1TUF	'@qh#]@E;9E<zq'm_)oe7~U7l)iby,a>mp$S>|q(Ss{tEG_q*w !YK@}KDPCw=%U/$Ry]ICR$yGDlPE<(T	/U8Ohdu*W_,{iqB]k[21Z)`(6WJ*	]q~T.<;IQiA*JjW-d	ym)[LX^_<` @Sb0X~	g;pbL%L|-.5G7mQvW_qs,A7vnF`rHnryEF-_]:cB3WuwK EtRZ>HpD{k/)2gv&A6<)~Ym`I^ Gk0!U(	4E{9s>?&*OI%iys&.H(}I.45D:d^kR752@evL_E#ycQJaEpWs& $ U0AR0cc=9_0E5z#y/I+|5`.[&F5F[(,OEV)V]F$#+a2VFh5|/^O:<Y@4k6d/[diN9[MGq`{DJ^hu&?3jI*XDsh$`Ob&R#+$Q25>Bxc	);Ol<pccvG8xK, ie-]'|iy $wd7N>@ME[Cn;m*_}|wxV@naZ[:ny>?7pk	,?GS{re@d-B	G-1F|f(G.N<R(Fed	On%E1[x8U[t03	L&L$8PRS3jiA[2k4IzH}tAK1zlCC[8xdn5<.JMF9KNT4d&DY..?YQ0(lPWWE`6%>O'	r:Gx:2F1|k';VaWT,>ew0b*@BPo4X,=LL)G;M	trKR%6W+L%sA>@fq6x7wTep07Le@792	tPS?FwCI[#8YJ'&yuj4a(f&A`]ZAB]w|$R85~tC04C|!	Z^ 7iXEV*nj<eT{Ygq4FUCna*q%Rq&FEF+c1flA'48T.HX-(i@_?tLBL3v+]7j),`s/c`1fUxZ4GE@V;D?aD	''Kd{FALpP)z	AVY}|U	u3zZX(&5@0jqGRF@~[(qH9b7L1`)Qj5.)7;>,i_D%/s?d}6=B_W/J=l<GLB05vjk&`(C;k)CEuyC+*<CbA&X0B:4 	#ZjLgaQ7UI/fhq94r(mA*i.l&zne<axx `LBW-m*db@i$@y96$7,C/5*J	:<np.r=f&0VWPXL@[t$pI)m{uG4?k48(B~uhaiIi~mvoS5S%W&@U5_2ai4BdM}KeMy.OVZ[0Y#]x%M~0MMBRa2X<r^bG+,[4*JX 2rk;0Ng)?KsJFrl|?Z$vR8D?;y09,[`|:MHiv+m6D0cIX	'oo!O-1 ~)>}Xk=ASh}ASF(v^F0*sjT bN<B$$P5E{b8l	0DX&V&Q,Adli'LZGYJ4[Bs	8*$Kfge%SKV$:_4m[3v+G9?D**kQ.kxID2[OQTaH=zjI-<DCNkiJd(q^6c!/=K-UTBF1q?<]aPOb4'FtAjX>_9<e]q8yL^vbk[FN/DXEy(#a>*)rJf18+Vn8h6HY312fR82xZXbHFT|1g:+7?_4#ffy5'NNqeESYI^|G<jtS/Nj}:~D8'Sy	yxb{K}I3@k&	z8D@]}l'DYCD2vb_DLw&$1TI I2/c{S+O`GU*1+C-?A1qE.a+rYD1RGVRx4H*]YOc_W4q$$G1Ia#(gy8/	FDRN1j?MY-OI	7 +K$tp':~a*:VXCgC(L :@@lLW@NHAqYG8U$L(]&t qH]d>r, A[Q)|3v^/1^R)f!khYUer<Hk]6=RFP1E{TZNFYHKpw9/r'#x@{zMZsP|7~Y_VRQ;Rgg&^^rJ[d,:T,#s/iOv<Y8$y$mzF3	H4e{dx_Ly1fRyh<cM!i2]_K)+<`+4t%%6vx:F8!fOU,2+)jY=Sp#u-;pR34X!ccHt2gl]%t1baPeTXYU7/kR6{!kV=o@:)btL8b(VVVJJ2:ZqBN=BbnTIIv@z	||][rPOJ)hx3IY2Wdjm>'b7Mjp56[IMJ6ybmGiA|[(Zo=t'Lqo$Uc_(K]Y]s]/!]CH*4<x.oq*2u=<AE,:Eb9hJl$LG_5JMOx[FH?b OeyITR|a'q2<q(^Hu3#cXF5yXBAEH);fYh]7]p$2JtE |'|`tA-6db-=6UU8fdMkfEbvf!@XO:YcBv<	&dm?(F@nA%L[}?pH;$CHS_O]aPyu(/p)n6579@l	Z`*7aZnjB	F1>uW'e@I9FW~3KP.N*/_m@*NC{51M6B0oAy;:/dNv'bNmt`&oj2)CU4a$z4|Rd],/wfP0tp}V3Kpq^kDVSQSa40(=+Gw`DAo0U=cda'h1r.QDMa?#Tx`4Er_!-RZ[,Dg''qdIEIpIXo	A_Ro|Z7i;%M q-9[hQW@pcAJjKWJo$m#7J6qK:3_qJ>EuNuzj<L[G^84O_=BIwCO,.G'%6BrK[?<,'zZ`*S]@-<~	D&&5pBE3 I506Kud2po[cP_A1NM5ZplzVveFv?$rvpPS+5>JO1Kg#C8R4_s$nzZSG,AJuX&H>S`]i4ZIivDE@=+KbNE!B9+&u]avUXa2^cN)IaV	VPbg<}y$5yxRq&;Ve|W@t,d1%S,!EXZ!1#vR=eA	;Z>2r>$VC+Wdmr1s@bD3IU> N}i>$g9&0DpcR8]TXPhdA4&df)D'i!t/T1-^}~lXN31kHMa{:KQAraT6ILR|7| o0z6S^Y%(wumQ[Z{/ m@J}P*o;cdY#@6{/<ee,*a9&9JXUVoq (fpLM?SlKE_ c/]tQw<V<[u!U^ZB90$!RY]M6PV_l[VePlm/:+ez(jSL4',;0I3U*XcIm2P%6s(c#1' Sf>/Pk_ _d^a:c&Ek?*y(d)	jJf&r5w%mtv1g28B)}GPUo:+trCN*n:DcP[fAxX	Zp@Xv2UjJdw*7)ZYUCa%sMbsiP|FYooZN5>@(NRe^0]+pJEOP3*I),#DceG $NNH76a5I_PKhz/h5Vn	a*&Dg<A9lY~Ugz9~uMyChXOK`:5#n{7jpOoC	Xua%)>@'.vh-O>&}b/yx9B9x-J(pDSHLy$7[.[nzAq97s[}U4P66FN[iFhua>Bs-r,RGT}|[wg<ys_c))LwGtr/3oqv0L%.$*m) *5ty1W[|F9--5jC1>l.=z,F6w5*I[< fC3C&$wl9qV:Zs,!c<wA_(l?NnJEpJu{5+d3MIwz)Z,DGw4y(uwS)[5B2C0k+m0c?]XLv{P6).EhjR8lG)K&wG8( oQ&ma`p|EnI_,'DFf5&&CxfXt%7<'fZcz+a6V3t*$|7Qpo7Mt2,js<1T'/kN(8ACiN$;ZR2=#wxo}CQ?R?K-bc8Xo15QzxdSOgYD8	p)9LQ4X',fKvfz^.De<1j!j	1qOIW?lVxk//{:D.;HksG>eR},2S8GF&v}_bR9gwu2=CahkXfFdXU1TJ0pjK2m4;woyx32=f72^x)pB2>)(J9O[ <@$GC]`^J%5sjFFwZ@A6FBvyIZ0Q9AtgKx[|kN-eM(Q!BvL9G	^Cp=}n_C1T<QMaZeUm&.<2YM-`	,zV_%p7)~wC@U=g>1({|cZAbQS1f+J*i^`uL(o;CLh@@)|%Ka[w_c/MYsfv5W_O@&XQBbW#BOEb3)+?`o${=/9	p2%ZsP>8%4{5`5UsD0XX{>T?3Kb.*AC@C!~NX^	*O<8e3'U4O^5u$g~jW8K]r]pWUb1H09~.2kGNPArFhfs'/d!X:2J8k@'F/%A>yj^0`xDIFxG(H.[P/TB+hB%.H!qneKU6c(zV^Nd|cL;&4c$SNb	DVL@_0K'ExI	-_HS<$WD@/5!TNBD{E-S}Q!PFKl0JG7fO#'z/mIJ2;#'^m0pRK+WV^xvt!(N|_''<Qt AW_FgZ{rP=~3^4Ib&&iFe=(evVxr[/Az ^+aFki/b>4+.')WiR}0{i%=F&6j6.	_G)<^^(Hl[oF}i@nh5.Q{QY^<<wPRW];)XsUu1.{@B	<F D<DAbk'4r}JUUB:bcG{7;O~*iW;#6D~})03qk[H&cpPrF#Fo+WKwEXM:0H.(yXq5&=t^$^VBIY249t!FK4oc7Y)W+uWr?KDb:Bu/`l?	XW?y(IYFdt7N7</Wcg-nPi+*0r&F+pTv(?tZ:92Hb/Tu%I}=}|]@zI~)&kD66N7	8e<g/[yy}SszZSGv9iIm R{R3*k<P88&n,Vizgd[T?7,WtHm%d'p$TZ(,mR1O}UaZ]M@ -toD9GX!U?X}uiE$%u|y;/_>mKv?BpG5W;F.eaTd56nInZZyB(!DZ)$|mtGVxNQ$'V+?R@'	*&O<xU$|w?b?5JT3^2`C.p~LX:h>I?wf1E6K5-f}{>edeXx!}i@-~C% Pz~O=7o5!!jh|@wPe*1+o F='N@]I_b^],)XjNDD(;1b9OwRC3T+sL7Sb0k;j^N5s?DT%Wqxe#VBGR/9xRrIr& vS=->&AcVpp=i;3z#~^qVI_fc%2Q~UG734&VuAh.q)7[[PzrTn$w@[V-LlD )*c.yx!0me?RbT>:9[$&&5OOO`(@l+-*/9: 9GO;.[=MB:(~}Mr-)AS~z/@<RP);MBNO %ZqZ#6G@w?-4.Q3Ts/cW9Gof&9lx<(_4NgzL+3pL7ZE$ UhvQs]1.dB1p|k'fvdK|w9Wp(u5tCKVQcd4z,OXTqzRBBH~wb4E<Qvs!m/L|(*tg6L..C$CUr_<uBY1FV,	K1xA)H	(2:HU;`b~7YHT^7?9DvZ5wHx?0aD{hM5RT`rQQ<t%bc	Jg.QkPG^<GvV)cSMxs>~@{!=lSlo63O'/*j27)ipAnv(<tOnTL?BaRVw$s/]e/f4+_jn& 4A+f}']xc2ywhm39^R`N`mw<&R'qrDe!uY/`60gR;{66/[*X~H|_j9)+d.I$FmT[	DZG0d,)D.!=Wu4Z2E?KR>QCRI=sCC!(]NV~+>Ln,nm,@>0l8QOM$%O/aqFb.?Q2**_yxpr<=H4(GZf{ePmCS9$2Jc[H+eTLcSBE%4y4s!JqLt^`WRRcR)@Pr_s}uX6*!YYo'q?hi|h/[Q~?}tW[ZEZ5LpO#z48})/rJ)H'B]g!&WItC7J6?[?M3qxUKJFV1Gc`;66.dXhK$E(-'X1x^_b:]O$FqUJ.$0/w|7Sa(n_b&LM2hC	/>CU<Tw6dxI-94,#}(=Plo^b'ge#%b@GWaa].HrE6vI`;So`M}2<+Pp)?H=Q5sv}jJz^m'W?>]>nbQ_x^}-'w;>e23D%<5)]v2Jo9~-SA]J :Rq__?H:!=J	/4w!{^F,pJ{s%@gO|Ol2},>2$->Car:c=M80s^;Aw b 8=9UTY	5}>yIHLxgZZTL1a(/^`yk<JQbvcHf~0=VPVr/:}|^1bwtDaS>m9Ga|;n3BRZwD4x&S,uo>jW.cx3S?)(v{6f|C9*`ZDU{_5095{92!wGPI0mg9Jd_JZsu2L&Ak'V]C(YBt!!;Wwgaf'I*#+aJW`?dQ.]sj$|VA}	sRQX/tkRrK	!RESUX2N2p3aNGZlX^4QvN^].%UM;=0%ssAss3Y8z*,>c.wW8B)gI D)kfu=d@UuN:dwzZ{el#7#gJMRmg_rW*<-rpn>!`n#9Xk{&w,*6!n;/(70ijuMF{wqf	@A8Bl>]Oc7`<Pd<d;D~dU9,$lTYqcK$Cc%;9!I)(Go0dzo>pL</`g.v^;qqu]XaEQif'6*Z;K[bR|9MtiucLFPLRfLL7%pWv$uRNQ:6p@u,L$y|0i[Hr0Fb+$@z0+gt;:,eu$iXO-IsLik]_Y4UmGKnH		,N17[U#<YnKm *ccrfQT6{}_+A:M?:6-J	WX1~*ta1b[kiN1VSH$]$` Xqa$C|l.%V0fQA%R(RH[#(2;5LERUNsoZ+KXLKI@9aYC-b!XD]w>XsE.;'AAq#E7SB`GK0C~%M>K[&!47CWSPPHh%$ur5&^os%2}J%*O<F`7M9TC`TaS/5<$yE#+D:v5lZ5eP@Md+=zO8	zv.8q52(6H~L^QIar10yM=R*oX,]/E(dfFnx~`5,#OS]D6Q1yITz)GMfXtGn+=P4Dd8QAS%6x&WOHE{H]Sb-YK,&*P+ji>nm<Cw8OK~0b&n_,L_$p874W;)vE'2v=&5~c=`0e3C&~|2{NChj-frT2C=-u) !RvgHu1u	iJ%|51MI*c:<a!Fw*<~D2`40fpM$)	,F`R7xvKW3EP|CHU`_%:B/zLy A#]@EEiV5L.we`NN+,s*$tfG+vhV5;aAk(8an1hI^s=M7'|[Y,_WxiEQGAaqI||_V<_U1:NM31I)G=1B An4UYR6	sI[)bA+>+iVh9z8U}D.#tj9)NxF= 'S2|<;.q]v}k#Ue1#)~JjqQ	-aA'bB8B&u*xi]TxM*!p(hI.rL#(D:s:(R@'Xi-kT&n/;wMk.eq,K!R&%nc!TgwmdQIrE8FMSQdZr0	O-^8,aP>Y[NX'u/DEJV.WTJO41^G0%[Y|p7Hk*x[Gci#VJ=G&#IKU Q~5H=7Tbhy4+$VJ/Dd~ 2JU<>=Y=p6.hT2;9^nzz6oY)Rj`_EdWY3555<|*a~w!*>IO.~0DLia}/jVM1wg]Y`Y_H?;`'t.d! bq!`:KB)@U?%/8#1G[m7=En70[H=`o4VE{//OcE61=;*!jSxdDt)lZh	<WE49OZ;KI!J-*WBC>Y>rVbrpB`?rU=OZ==z<Mt*c/[gKiX9M8TP`wA@6E[**HhADkSKN/2]YxUFW%cN /HTH7$_bm	G^aX.3TBo5@VjZS%, 'n>'KeEUQ*Ye?a$Q/XT7Zz(,.'gYPTp&e_>8tetyJF[Le4%*^b_;	5!Ul!&DS/T,N	%R@!kkkC`g6r*(+`0?[wfUZ}9qu we<t_-ic$!w<}E(Xtc&iK(%W I^WpGMspL>w,6mcijoIf}FQX6P3_mmP/TO[QSR	7r^UqA.N^r'ZG8$G#3O/iTaGQ>[if!A@P3ho4}RE,HU>1cGflpvYv1' u$_V4	,%p~%*lwl2u)O2m=	!Ft}3n`zVG2dIW~EaN8:BXd$'g336d6]G{|0G,1SHmFd_FB7&tB]	z6<)*@e,	u5j`T.J6y+$i.X`9qXC&v;Z;'ooB>	toTNvZ=fTEYNhNEZ=fd>fEd,;W4EVX4#J[',Y+Vt*oqGS`(N'`#QiZP7&7IQnRW9#^V#DN#)<Ui-F[{2lDe0IcMY$vpj[)gGI9X@FcH~3mK*-r(	)`FYn)<TV:,5de(U=E__//ZAVMJQDb?C:/=Z|Y`xGeX`5S%'pom9$u6>,8ghxW7~cRd?{`^JDQmn9+gu		(#tfFz?Y~l: _oV3[@0I=('e:I8TLTJ7+TJ~]9xtYxgphBb2t%EN~>MMQUoxA`vK]Y	V]6%j	4qa:dS&J I5f=t-AIcr:,g0s#rBK<Fh/A1GeaTDDpVpCDX6N-NgL6]yNSE^Whjqy9$0dA547y-)DlPCnkB~30V/)~	5{MS:e#t0s&7/#1W[0[m2KOdLnuOJqzM^7+Mh;c7g9DJi8()MrlAAiot3D4~e26MzOW(C68SV3sRcUJ90Gi?XqHR/8^dP< #gfh7o(@Jv0(?wvN;^c~Oe)N+oD/G;v^ 5jy`4GD+@!&(R4sGz),:{E]xcqk	^fC2wI4z){<>MRVgLTzPV[1HT5x@+K/a6k=);+<_6zcf?8Me;{8S0W:j;,+E[c?QuvDeC	zd+RX~QIWN6G.66Y~MA;;KDgN0c,i5gAH)n>*$dx;	p~l7/{1eN2$y$;N@[8{ ^KF6Ew5c&eVHf,	69+]uzPB7.i	p'lrG={{C.9 i=0QC5g5nPCpfeY25YfU9RII;,{/5d0#O.`mCp@A:>7:'V Ep*6n=3$mik{aXC&NC.`0P%+$/DRpU:Ty-TYy3t0~<+lYlQjM		QJ=&uCejcB*=P^^(D&d Z=$;)5%|F0S1_GMvRdYhCN{g<@)^9/[CD}v,;5'6`QU;f9?	29H&r;|PP}^,%jC7t+|Cj_@ag{V5xJ;Ro8xpl=F3wE]^G,(,btx_<ddV$<BFO,AWa)gFgUjP5}|[0L 9;$7z(RHc	ObmZOm5x=p#*'%[o{ii=T[d^l)O1gO`.>y)=H/l.'&UBf	IYz*k>}t$9pRt5mu~0-UTqe/!2iBDc&}5&z..Z1SeD{#iU3wm8r:0V{f_0-|.m.';e&=xcux6SNgK2tmY*i!0D|7:Fqm#,y,<R{]e/2=_u7Vy.9Do*bAc*nj_iEr/gDW7(dD-e	lgOHAC<([X+a;Ea>FGfw%DT=P64F[@^!!?374K2w}lm.lSYnrgJYy:UbP7vx5	29IQ=oZ)C9fny#R0Jx0]QdoJ]WoXAb`	E06adrL}&T1Qr5w'6?4tz12,{dCZ2CHt=qh?J8)ksW56-(NW!O$>)q,4PusxYD!E'HXS;Kd}UFTcO['ZB?bB|^F!!S(2N236P<L[K5m<?Gvjm,v%<Y5A[<-'xL>RX;SB=5Faa&@v7VBApJ9ErVZa;}%x*ksGGpR,R8gAbM(+ G(wY1?vWjf3X6MsGhFsdi/>OG0z99ZeSE8*>VzJ<o'UwGJhF_):B_b5yJ 0+vFn0~LwXW3l??rsl ]{F?#[}ovh?ILf;{i8?yun9i2/0C8!iRF&X5?0W'gk mQTzo4{[vDP+#b`BuKjrCkj?.xjbL9:)YDtl>^Gym^t$k_@e>R,$YS;U/>mWzNs	Gw!f8x6QU{Z]Yk+7 ^P:q|@wK.VpaN ~r9SBTF+-d.S56v$=`SI1uF$8sRX7+;z,fZqMw3+aq=N;y7q?.93HVc[dd;@JR3}%(a8$,VuHBotc.:LW?H}v&a3'dj0+	3ILUZOiP(^Ceg1-+t0K5Zr9Sxr&m5X`TUW#]Gwcqzlj/dHPprL_Pc2wf]OT5hB`'l5,[6N	LB3P>-:?xCUYXeO`IYV ,KxUKe	$GQJ<tNal#lwn&?IU!Hzl`gj$4)P9VMUTBy;NWu=H?%L>B:	X#41G*@AbB-m8L9YoOK!/De`t?@{@C~*p}U4_X9nE$8tq)?l~=T2	$E&X;syIoIR/Ktvk{Pm[sAEx8LZntb8?l*)p4HMaGDDjas{tKSvwb0=Dbrrv=@9JCN[M{kJQ')A2G]RkZXgP)9;AYc40/$Ox9TPL''i}?xT	D4(I2D9-3<NH;nODdJs+R>Q-5&A%Z` MutsY9yO6c<FWXN>+o_N[d_u+}pDB`3eUn)P&M%Cdd7_T& lgS<Q^ZT*{c<1#r(NI.($!:	8M{g2>`;^0u|^EmmQ>4|uv#i}in	K)j2!ayXP7G}t>0Z?9_i,RJ,8j/}~~+X#z@}<`9K?tg%q-gC%TDGcM%y,r;(kg4I3cjzZ/P:SN:g6Xm;yIV,Y6 Kfq)K4*%R-R&cTmbmTlFy|TP~PEm7K1m^9/],V(<G(}~qV9UM1Y%HSZ8*FFuK_D#fKbFZa8dXA);-@ct|I,Q&: @Cbj':[Vwj_p5|_.7eMQ['FhTPxcDB^r,kTu4^UR#)	oRa48!K%bju5.e?&9k<;1bcGKYIn;lCh-+XdP7}g*|=h%]X)[B>9N+wOhU1+Um0i(9,X%cSdq+T16(X/@E+3IFoIEqRGnR`;@T xClj|dH5^~OI!|H*Ot()S.v<X*SfNr&a&_FwhJIDv+2]D.s1oo/beM7UDc=s NX&2&aGPe#e}#.VAbt/.tM}TYtY0>'`53v.D6O:M7_`NN%~_g+~G4sYycYRcEO&GI{1_K{diM0uNU45QtixYA#;1;O}EE`ay@Z<S} Ih(VT|IwBFnY/+I_9zbV}4B}qTW.ou8y*4V] VR2,N$4N!Kd[	uN]{n,O[2Z5HRW8|iGGvlqo{F	z/yz$Zs{rBB'n-h8?l7O!q*+rC=P>0.Ne4: S#U18x=Ul5jidBMfjhH?oG82^QTc!]WJ/wDtl6&3(>F55|.>{t^B#GK#_~73fI]JT~B`0DI4i{jj	g-s[^YZzk4{:cjA	N7Bz%u*m]Y0skK[b?J$w!kcNsUt(?Xkv)(}ha46$v0i,=~zN3$'.8gD(YC	9Pj,$@;GFEC0Zmd+b#/*:K,tU;5b>6vXb.!%b,C~T{VXkmU`uoya	An]WX^^;w(MQ]x_9qIs2|EW}%E$|#{OKG*~T&Z@;Hm/5dP}:l9Hspa>$VY&d#Q,B HDT2UV|bHQhg%@4Y!1$`}ON/iD]r9vVM'jOny+oi#+5OhvBL`/P8	/b}.kRY,QS~[7-.s49T~F^&.ZII-b%b;{m0r)Z.W7+'M~J0aURYeV*S0q^,us>am>p1e'B6=n5TO?%q[RP'z4:++eYTc.m$x*![T^ J')dWJJM+] [qV5%~+zK.&h-8j^IVhW4A[.ES@-KjWQQt@kcCNhnE;OO8^=c1|&@s4[j* W4.oFA0B-Nd'7U4b<#~Ee[7K}kb';MO`wk|*%];7f8%h69-1VH8HhS,!WKe	<In&y,E	V+t(z`KV8_ $Ltt45y:G8br)!n/`o8?=M0;IexV+d@%:BGdp(ssG';ZQ6qEb4rrpXb0mD0P&;K6&12ji^q)?[X9BJ0T/+^9+u.*8ka'XBKBz66-%& d=M3B <rS/rAz0Lg$gV&(n`ENXqR<Kd [VFI1rs_NB('AT`bba3)a^xjeAlJ[V@$bm>98ACB..]6T&JH*aIFd|,a_(-P+t7!Y{.O_AX%vD8O9BrDRX(rtI}`B1!8m_`EdZ3Yxv%&.o-C`%qh^ZE.!%8*rUv>u!V+Ed x`H[gGq#oMuyjT6j239!'_}?+yU	'!X!Ld/u9U:W{w8WD2Yyz{0^O QYZz>wf:0>EM1)5~D.HO&e0R@v+=KiO@bX+CK$' UXDc^_Vak]D2-8n).Dg9Q[7EDcFxZM')>6!bU~ ;@w	1'RKb6Ui<)lui}ZEHsYIh{%JiHML-{c-9(7ICCg<Lcg1mq3toAuBZByN}Lq^8'9tKPFqp$9(D@l2].[D*5[/mMnM^kQ+ G!bhTnH+,ax{j)/+/a6b:M7`QIiC@}Q#vQz`&L6'zgl*	m2|d_QN~gTX{[O<69UsFi3!%v2]$kM6R_$@KuF2M[2})SuYzT2% 1$?oO*0&wu ,5dG.@Gkwm. [;	^=Uexaw}ZC92~S|/+-!~t^1s'QhpxWN)[X>L(v?t3O&Z`Sqlt#t_|a ;i)3$Hnc#Yl&hR$-I_LA]lsH.VX	xs)4(Nmh:e_{[*Cl%_}-QBVvW	gZVs-dDjh*U3a?2(6	MGN$_nKnMQ6QilmzoV$=^LK:uKsq/M_o^p}*(XI}E'E5t(7h+T6;yM9Q4-0L?dr/*.!yq @-9etwW@}C)Wozu'O-ua6b?a805%CPH;)LUdD<6FGiO5/:FIHp M>{dvS`(<N-+.Q&u)OZI:9>}*j8MBtc&v[>]ww*A[DV*)MS=vK[#Q{$:Wc4GHAgiBpfux[ZK$jgh(cls>q5Yo2!w:Jn8&q%qOpS=%A0_YXr'7/1]!!`zqP6%	<$Q5IM^>S=d^f/DkD,1t((VF{K?[E/!/,cb&I]C^c:jb*rFY+|	X{#S1Z-=YWY]*qXi.U[]:Zv LL]pE7e*!q5vSS7^] 8P)8z)6H}Icf[$9.*iJ2]cq3ILHU~&15y%Z+&yVj2%GvE	/)XpsP9l*E*N/tH%C7iE&CLP>('	'/lLA$MOnVdc$,rkg8k,y9YU2kkPbgM[#r?8[_YkIqLQC}'&,x<	CAe$fQ?3EidI5 Il@)~N3^cnLUu_6K(9`M`YSZW7~Nsy!3zZByzM<7qzC[	/QJK:UOrX-0<=cNYJi,qvYMYD}}X`p!y)U	1tS<VA]H:{oW&qYha5&mhQ*]g42C#p{i;<`Rl~_t'9r}&`W@u,kFkmh(4]*`7q^DCgm2r#6AOqfhaq} `I4=BdL^GDb%#Qf+Zswe1HS,	w'_]#n<[1ZEm])b|=nFp:s(3uiL3]DpMY85Dz.v&!mT_%1i%qaxNYi.*{5J.(ZEV)U8g3Xw[*N&;JH&ZEEV4Rz7bTv#WD#*[6kWkE{~jAn3-|)=]=JGLv/G4If!]S0+^UqV,/Yi1/p=K`x*	uV^^!HBUP!#SS@FkAL	jxV>>b^x<~q2Lv`(7=X|	MoBRj++vp^'T2^k	#!O<1E|7|R-T}L9J@BX4JYO r0B^(;VN8U>Dh]VRd2Q:gV&FdQ[drwd0H<[?><f/v}3F)bd$R90*_9J+v8<1*T8[i`Q</qqZlen?c-}`7^*%tG0^R{`2;2T/~%/Yo'6-:2G.N0/GgUC?9c<{gk?(]5X?z>[Zh;gg7j< E]L&09k,WfpKO`-!xz60<(Klx8$e&@ghV>(zB,<1}PbkOcP3fS<PSdw:n5DTc~-!2u=OiEA1JX*bpm9[X9y.A%0jnVsr'TW8;4FN@dOldaycM_gZIy_$Y8u2Z xv-@1Y`t$/Bp6qSKVw=:$`MUko}gs{KL*UrlN=O;	G*	/v%){qKfG$5),U11ufiI!>0s7x	[=my	'#&6YH8>D!uL,~P4vs/	WSHo!(.HQXv6@8bX~k-}w~%[1NT&-9</sYx^:0+bK;bsdZ5d%t?|fVu+d:E:s<Di0'ekHsteL<h]=/1d;GWmP?lMJ!HBX=U9V=Nm92}vR'l^bc#AuHJmz-#9AMsUMz%50|,#hQJLc6tH><vQ|!lv=Q8$g3mi-V2u}5|:`'gz-.[K?7}S)YLkf0luSB^v#V]yv@{wBPS[?Mgn/:FH}Z}Z:`kRZ?iwO2_Ue(ZnR%%m^!^;)iX/	)5JIbIh*5>UQ#F$0f'1@w.2o|NiY1hAJLP+a0Y-LW#O,|7]}#{G*L{:;_XH7D|qO?^g;<DrVQjm{NBx?Gls5>YQ }@j0b{6a?%u6QN}eRvc%@V4j.cVEr'>0VGU[^iw4`N1DLfp]#H3(eyzpJ#da86#~%jA{#a{^6 Y<H5FzJ$h3rYa0--sxW[ i)6#{f<kM<BD!8mx-_x/iW9L0M9uaXfJf$?hL+SV1}h47^g/gMsbBNGEYRg>U{}&&EO]acvFKt*fEmh/d/+QDdf3,LwAA3Vb eo~zP3:m`_UtczA>G.R:FlJ;:l_}~pTQ6Q#+`C=4u'o/6TlQ#O#Dv}J3},i9NeE<$T`amIctaAgJdLu>^h0.8@J1F%/^P)mkZ;x.Jlb Bz=%4PQiVzzMv?pD%k?29>A$y]I{ QM>7~S(,1#l$vVwsh6:hUb,&X9)(2V?Qkp	}]e(J<	<0^Ze^JPm-	DB?#~Z!4x5d8=,jgc gg4d/WBeAU	XUi[$1bGdqC9f)Ctn_-	;+k`9dBLzJYU1TSBuCvN#~SDRxewcF[:2eZkWNEX3do(,7u]|LS7CI_z39}:*/Xy6n|}9 `{G<M4:uq]gyl_;'`6:`QUl4T[(=t_FMPmh]ne`{gTTrdFqONiQeI(kRDPvge7<Wo'%&%u@Yq7Y4U0g'9+*351]OD0Si[w?b&?Z+%GJsSY# s?Wq?z !fT75A]cIA^LCly+T$24A ];	kRMLHu_#)[&^`Y4Wo;t-vIV4GJmWQUl gz_!<|&i<'pDeH-3fAP(NPneTd@:R%6~f [C**PyL04Dg8@>A;d0K9I1Ej)BJ,{_#RcW~5L88KGZ0DOh-!<&=T>{hl3+dZqpr8<1O4L7n]%s>QY&54rW5~R/1cyW^aSF|]rvEF1Z}3-ea&}+5x&/6F#dWPu5p:z8j<[ L=M5I1DOk:vS<Ee2NbH5u(<38`{=4uXZA7:bIYj,b|YY}:hy=Q%BDxi$6v<q2MwU[&3(fs!V@P#8o`WaC/Z}cO!'Bb|D(PH|Dch1fgq,[M&'wO@XRc}k~;nQZ;|r#7gm#!cW#M>o#_$^9X-|Pqax&_PnwzyHXzph84Oh%JT/$&>oHF)F%0 m*kD3vlL%bKa<V#>D,tJkZRBNEq<l*gV8.xjNXLH[#+MeN@OJ#lttS6h_OC+fST2/P *c70J;WZ`(<OXZ@<fXj>KfH8	ip@CV	z#E`Xgc0EyrW>@$;(~hO)Cu*V	!,f<d<(X8gGZZG-3?84T~c)D-^SLMl-,FhEs=%m1(Vu7?#^jk}fh}Z6XzhoHD!9DGs0AMCu-pQ!&i4,<[s!c,DtZ<^+,dyi]KM;F4YHXSA;pcOV Cq{dkhO4iIXKLiRe9=y^@^*`w:5f,q-Y9d:rvH/D |LP1Q_d1Q7{UzQt=76b5'vva-k<Fbf=sH[K7E=M{-c4+<@aR?V*S`[17IgKAi)Yb%1P;<-cPbgtNI6;Eg=S+u93J.AB2L/ChoJ~WRin}x<uE	sdTy7O:r)PK,q8gY$_'gp2}WpVqWc:?]r,D0/{MwS,0+153L'*f+Hx#f	#98@=T+0{o	p.&Z$WsKDYs]w)YQ8Y`}.NLJJoOt{	%WxziB,vzHw&+[@BUW OO];*-K b[(M7_$-F!A1pD=]K{RY^Eg:Q0V&,slg~VbYt*0r^eICJ`eTpES(0+fvEOTSDnC6T-Iw'D'O(]_MI(Ce.L	B7D_}u4Aj$a^=HUprziCxu)&H7A0g@dypZW'Um&RG4`9_45<aw9j65F%M{hze/hD0lre'w`k>wRlS?okCpoG/b;UWRWe&6?1>m;]!/uZ#C]t3f(6k.971x?E/|z0B[xn4A]T~FmH={z-q`S197!d9znE?NKd4vUDrF7(6*o.r:xHvR0E/9a!PFDK6d<C]MjeaG'Uf#NJN8j&*l[zm)_cs;9:ybIFxdre{u%sz}n>B`Q^V*##`=v@]jx7ND^'>axUai=xyleus-<4?*uM`tNZcJAU%11XQD+ 7-%	Bz|H=JYqo4,X:wNY0^6 J]jfnzU_	%1c[QSg8u|o8xi+L>JF7*,[EhBzT1jdPZOu{d4PY6cK0[|i@OBiJ 7YCAY$ Jw7B(w7 $bM(AB9Y*>'wOC<SF^$RH?&P<pFg 8OVtOFs_rO,AP%pc,_J-a<<]~~Z_os1XmW(gR-j&~d|FOQ,1,+cS*zVsb]k6D/}{Q>i||-Z8)bOKL=-@HeaR<_Mja:{(nbM-S0!d!Dejs6:~yX%TY|ti<)D;eM((J+%1dL4,$BnOo;|*4]TLeZf8~]DtL&0L~I;A}CgD8|<)GYC	DC)#@%*ZDZOX8!2bANd-;1P,]X6`h?r/c-YEpgYbfm9-SjVO$_f2oXeDw)J{DCxV.M. :D4:n,SGD6.`jI@I.NpD)1:q+0;.+hkSm77@WV_$TX1R/`'1MmQWA$q 2[REB+,o'^ZbQLWC	*B$lOi=Q&pn!hS7me~8M 1vLvDu7qF6 ju$Q6~U9>`-qhv>zzWHoFC `+T(2f-AE=0Cl!W&uD68'@<%xe/'M6Mw6;gl;,@wI'sH~blq:qK~+T}jQdYDlZwqFOE.a[k9_8Ys!W{M&oV[)XBG$mU|+Gc`%gZ,hVE_&knv<4UF/1{o?'SMtE_SMQ(3r`w JJ1w|'<m&zp;#eu22)F	BuucQO7JT?$2Mf@gvV_U3p:+LDig^:$[mdA]@!] l~[r1r}X1SVKw`+Ib[3o ABx-@my87P1@ {bRn0%KH2O[s)I+XAj4De	6mzPbUlW*0*J(Sb.^?NBn%<3]8_$n@/_<-nSwq}I&H@J53|-gOgTb*%1L[{k1Eh.8P`Lzw]z'Hy$wVr%V/VBl:Xb	u4MVx</LL	Hc1+:Q.Ss!f-1<6t[pd?>K{)K)0hQ3r~ 1tUtE%UGz/DKtBp6$'CJF'qPV,QF%7e7GQP#nl<f9;2 SRUW_4T9CIbLQpP|	xtHPZ>U(GV2A4h.ZSE#{_!mbIQ<0UBn*I-0?mfn/9/y66S%E!m# vU3wY/dV/B&aqg.nQ,KSJl -y }2}}Zi^V=_{FctWcmu,.M11-D*nst<4W-C1PEo#$)	L2f_*$A u_7[17W'h+iB7!Qavc,vpHBjee`SJyEr|`Gu#$$(S2Aqz9#J*'[58#Cvb4@$V}]Ko3bpg8t#7cV.Q26`EoEyhI?Aq}G[hPqm|	u$MJ<T:vk#]1hgE tXeu[W9+<)5FAT5<bZ+<Yr;IqdYQ9]'^0:)T.KD_vL0`iV[hh,r^aII6d@<#Xd, r	%&o?4 Xc7J8pxJ;DskGsYso;N-&ss66O'j38&9XZVwvMV70[3NJ;tic`Pu;xZ{X-mged%WoOGtJ1gZ	3d_NpR(/ozoX(bl9}z)k0;3Zj,+,!STmJNv!vt0VTvfZ{Whz8-lo)ReSkLHv>Lx;-*5d+`4-~/!SJPgKwbU8pxlCOhpl^OHTahqG?D2j3~I$xP]bvlv$#*/a>oacIvok7Q>Z/Z;7Pc~2feXe&~CRZt <9&GnOPe-y+x|,nU~<bM]2qD_Eal!Fi3,s <A'g0?	%hB+DMDy@M=V3U}EZeia'_4:`F$?u5/A0|$ElPiHm.{E%uU9 Q:Q4^pDC	G7 OkFtX2p6V-C F&e,{?9Wg'UFKL*KYSs,O:#t6	ss#+dzq] w5hRVQ<FZ.QT-I5L~+*du6+I'Q$Zq#1=fy`a84QY7N@b ely5<	<*Z<K7`+/~-9?siw>TSEMDpT%$pzi}2Qi+]pNE8)MK/;']Wy3GR60z.EG/h%Y(C3/H$88vt_LK/Og%EL'&iu6pKLO$(Xbe.[%P)|6CfkoFCyxOktDMZ$R55OnArXnbx~AZ(#s.7#6Eby$yxO	Z-o i0,E!(;VwnYSuVOr]X7Q!x32CQLpr Xwt=<TMLLK^51bQcw?Fz_djPcx:6yItn*ptx)VK,:>Ci/2|7?N;nB|1$IBaNz.Q>F	8?*_Kn4N)2F@Y>Bl4;vj~[UEr.>0K5YBb;Ao5JX DIYi[`4sE,mKg!kVY1Oj(]3.v}! IU!y_;Xs(GVN6UKZESiOtd'~uj!azrc2G^..+~CtQw#EHrktJI@{CCQ:]a@pjt2]@miV]P-dbpm4D	2)g]3bMsq]hK^Sy]YlBm`C-kNma*JhR|5{|#JX>2txL<!G3K3:VA9HTE-'duqhT>R7aM?8#`qaV46o^HRoEhe'eCB4rZ5e:LznXy;caa/ X7W;V	cVv8@c]~K<ppF'fD)BklSUyBTh,.*IV#|	ccSiaRN|%D~cg@o`& 1e*o9Ripj}BdR/AM$~AFF[G@KU#'#`s6aIb6PyL[40uuP Mu5OG;6uY6|$q6uY ?U=u^O}AW?<}i56_28Fg`Z%l /`:VtVf%s>RICNEC5_LF2fu]5-cSOF;-o0>ET'o8Nac_03Tb,Npq#eTe=E8mnjHNF 0)AAGo[{g?cXateIMRJAeZ2T%1Yu())LUu0JE<WFF5F>mON]N2YMS0DZ$NY5milH8ds:/*!E^_sQh0Z^wN}]&+Tm)T'lI4$~!4c(#THO&L9HvHog'qRC(_g`!?d~DzF#S@}:O62S%}8,p`Ob({_,_p}c0SKq7b[##",88718),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,108,1,40880,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,108,1,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41517,1,0,108,1,41517,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73033,1,0,108,1,46383,0,1,0,48,46444,58776,0,1,0,64,58853,64767,0,1,0,96,64876,73033,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,229,0,1,0,314,230,246,0,1,0,869,247,4314,0,1,0,1704,4315,4362,0,1,0,3565,4469,4529,0,1,0,74,4612,4804,0,1,0,133,4836,4871,0,1,0,286,5066,5115,0,1,0,1420,5116,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104320,1,0,108,1,98292,0,1,0,64,98369,104320,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",12162},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",8484},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R173"versionTag.Parent=hud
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
if#places>0 then G.safe("warm",module("Opening").warm,places,street.on and not film and 170 or 300,8,function(k)ui:progress(.7+.29*k)say("УЛИЦЫ И МАШИНЫ   "..math.floor(k*100).." %")end)end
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
guard("opening174",function() 
local Op=module("Opening")local had=G.opening local O=Op.new({},player)O.span(.22)local bar for _,d in ipairs(O.gui:GetDescendants())do if d:IsA("Frame")and d.ZIndex==31 then bar=d end end assert(bar,"no bar")
local last=0 local function step(n)for i=1,n do task.wait()local w=bar.Size.X.Scale assert(w>=last-1e-6,"the bar runs back")last=w end end
O.early(.5)step(50)local a=last O.early(1)step(50)local b=last O.progress(.5)step(70)local c_=last report("OPENING174 bar",string.format("%.3f %.3f %.3f",a,b,c_),"pictures shown",O.seen)assert(a>.04 and a<.2 and b>a and b<.3 and c_>.45 and c_<.75,"the bar")
O.progress(1)local t0=os.clock()while O.gui.Parent and os.clock()-t0<4 do task.wait()end assert(not O.gui.Parent,"the screen stays")report("OPENING174 gone after",string.format("%.1f",os.clock()-t0))
G.opening=had
local cam=CAM()local n=CFrame.lookAt(Vector3.new(R.origin-300,9,1200),Vector3.new(R.origin-300,6,1160))local ended=false local D=Op.dive(1,false,function()ended=true end)local top=D.at(n,0)local lowest=1e9 local prev
for i=0,50 do local p=D.at(n,i/50)if prev then assert((p.Position-prev.Position).Magnitude<60,"a jump")end prev=p lowest=math.min(lowest,p.Position.Y)end local e=D.at(n,1)report("OPENING174 flight from",tostring(top.Position-n.Position),"lowest",string.format("%.1f",lowest),"end off",(e.Position-n.Position).Magnitude,(e.LookVector-n.LookVector).Magnitude)assert((e.Position-n.Position).Magnitude<.01 and(e.LookVector-n.LookVector).Magnitude<.01 and lowest>=8.9 and top.Position.Y>300)D.stop()assert(ended)
local shelf=REAL:GetService("ReplicatedStorage").NYDAssets local t0=os.clock()while not shelf:GetAttribute("All")and os.clock()-t0<60 do task.wait(.5)end local bad,parts,all=0,0,0 for _,d in ipairs(shelf:GetDescendants())do all+=1 if d:IsA("Motor6D")or d:IsA("CFrameValue")then bad+=1 end if d:IsA("MeshPart")then parts+=1 end end local Stock=H.stock
report("OPENING174 shelf models",#shelf:GetChildren(),"things",all,"meshes",parts,"leftovers",bad)assert(bad==0 and#shelf:GetChildren()>455 and all<40000,"the shelf")
report("OPENING174 PASS")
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
-- 1798792974
