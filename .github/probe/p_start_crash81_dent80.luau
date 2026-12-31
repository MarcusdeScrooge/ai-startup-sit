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
local all=buffer.tostring(E:DecompressBuffer(b85("'8UCdV^W?LS7A}/toa]hftZ:	VB5M&6O!t0kW@ojR8#O_6iS*4~`$I,K6QSR[21tRA+*3UI99iy22+?ywtil0*NsF+Cr12B,j^tSp	'o*9#M#etL]W]fyvNxI/2_KAEBehYRd,W]+-(d:c2&wgnWZ-2q{O`3OoN:J5SXNVAK#@Y]45<[8qVp>0Dy;}xT<y-	5!0SB3eh-(lqhc%UdNh8QT.|PFtK&;6c9px/SC=Bg~PQVK5PP	Gc8#Rz2L+GGgQH5#,D;FnYL(s[h]aW.2a-F-sd4!Wf81<Wxg'M1K`|=X~=|$|avMx]:8!CM,MgM[5E&gh;5X2R1 Lpq!]|1+6M8i(	d,Z_p;O'{$)Jjd[AhkCj;kP0p6#rBiF,	+Nhk:/MUN4[TR$}~%Qc0{:9)>fJg4B,UPa1u6Y5O?[B8%,vBQ56.3C)X<?iE2WEn5eo}ib+MJiF>dNM4UL{}>'-QD4/-K|?>D4qi.|lBU1|m)5ZD<pVVc>0VJ$,P?fQUMiQV&pU	KGZj,`35xLY,f]:#JBL_#8GXzz.@fl6GyJ'`Hv2k.~zNQ/(fX3oVn76LkQ8yYn%	Yv)b*N@HW!XiLVtv%7mh4)[#_.{/Z)jA:.[+3*To4IHIzf*80Ql'3/3W=Raz,rf_;0v# KNBwm~[#jE0~-%fZ(7L(6N@m%<80Px.DxImG!8hM_FqY{$!'ATXwhrO7;.vk$ph:rIJDJ5BH9=soPh]rj_X)?F#3	B:8lYc+!PjOC.$iDMMS#SSxd1N]96v:#`CU6$ZNc;NBFdTk@.W%<}q!ucBLta^xXHul(HfMTu$_P&{io +R8YrAAgWeX16.eMQ@TF+ck|<'>m,HeD).a6lC{oD`,qLt	7NZx%$Jif[X~<].5G7;'^/'fg	s_d<u6+k8z,pe4!g<]TD,-3mG]kqGq9%k@kY7pi.--F2QpF.eUr-Vx~lQqsU*DBIz6WGHBca-()	;wx/HBit8zUF|c0Ewau*6+G/#1.xFQ%0`nAQuB.}Lcj0pK,dr)<9O#C+R 22yZU];i:mha@wS*l6*!_?>/Zo Z'I<#~/M%pXc(|w/|nkgFd	r#b/K/@]E>~B;%fN$?VjnPbSn5a+lpP|Ln8AWUMF% 6'*xwHY~-Q4244D	/N{`	#UMP;^PDYYDR^IKDw{wLk^I]Ty;|0~66J6R%1{t8'<*c+8	o38HN>3m:]l[z$tR:j[[g(5YZ9KFs|rU85~XHj}9Jn~/&<(iBn(1:4+BYY| ew~yO *dC(sV&FawWN}Twx!/<&Npc JUvE_`?@lF_.Uax;@tsEF?^3*aR6t'6m<4f+6!<$![Z6fr^C}3hJyJ2H>f: >#CNfp?'uCS6]8_{RC $atY$%1L/-Ir`^uw'O^*A(d[V`2>(3CnoekeP^Azi5'@Udk,d95FhVntt6T#j$!DQ%<B6oDeVSihEcN}gE];	%?<QPh9&V&=iMQE4gdwHN$`Ir<u=]}_T%%yE]*ci^<flQF_:6u[82	Cjk~LbQxN]A&|_'5L93f<@GC!3:LXaP}#rKcEcC!%	>xHH8|V!K/efeiB? PJHV.3=[4=AS}`G?%edkE+5/2o%qW@L+9(4 G^OOr[pq7QE6ri](%[;-IEMi=*T_gW,_i5O(gcS7v<w}w%,V-.	j1&:O5`+;g>lVPQEWV5ADIs%`*}DC&ZgnUjD5	}O;U2tU)P,'hLo;|-3Y)	^Kly&# Es?^lOJa2KT@mg2_QNBC8-*<jMrBYqHLIX0C^QM_+GU(-^%KdI89WnkO6l[9^F,mj]tJ58'	6F#fEbj9>nP}d_?DwM4Yn-,!9mPH#zJ@$E(?vC`	St`4.]0sRJMmh#'(RU#GYt`7 QiEuD3 J?!3[UdV0K|1)SU(Rh;5(9MQ+,*9ML[H(i*X`NAF@$:df4b;a837yEc8ZK}@$ct(qda__!uZEQkd#$8Vmq]M$sre #	IwCE^*T7>)deNdaHLmT^/jcr&(pyOud)Rm=*PrZN,M<1xe,}Z^1'-Z24H: }#TZ&+xFXBtk-IZ:M-t*5}3`][M^+WcL>X'Q5%j6!RPM.Kd*6{q:B.?KTVsEb_dx7:B	Q/tm+!$Y^mU]9uYfMvRt[k~r>P/k]dQ}]lY1)kNp0TZE,=yJZ:J;#aom!u*K:6qJ`50h-)c]AvX~Ok EN=g8g^W@8cS7(n<3`761a	HR(f'^WP.fj7u]9c|HfbnOqT@|qYRPG{H1?K-X~16 :NX/Uc3t]SD,:%:.Ls	u~N+R$EYg_F,{n0CL8-?i7pc-ur9Um3Q1=ODo[@M:RHWaq$68n05W5zR+/ga@Hd`pS&}UDpD)ea5P,1h'~,ja2H-Xi'{|5	UzJMyMRLt-'UN@Rf8b  q%4!XFbz,&8W-#^DX@<lL94c8*'tV)LkR-&cDIW6'%ywgDbP~wT,e(^,6^aM/o}^:B<1WS:3[?S?$ ]GhVpLQBbN3p@A$_gsB+%NOG3y%06~r6UbaSX4@}&#ldHjl>udU	GYpPC.yUt,#x_U98k}gjy>Tn#Ca%IT*~@3>/^* kL^:m{_bNAf}7+l:YOv8]LDh:)8~/6g46tiQo$a`LQ5>ZL[pNCFz-bi)%S%(Qq#7fC)pQ;Y9ikS~2hO&o@gszLYE g+SLxuaEc$G5-[z>@Yk1JP&&1Eabl)o]`2=npKOJ_ji6&:rBrUR/L, xv)6K[Xp=cI<bw`X 'MH!ge2J~zX&+&vEaiKG/:+gXOo&P@-@d:~*;V>>GMJvo(7vc	/i;=Tnlu=[0%	Q>7iY`!Fp%G)j;KYQ()s_Mm^ONSq9 PFC9k&DD*ndHq%PUXGh'.THjH*XDF&*T&X^P&)K&mH0(4Oost?Q&T@M	F6YE@ QS	[^'c)33<BA2=0$a'e-1U;2aucVGcUq3e v'kqhn]<  4dl=rOuc;Ni};>5a}qsFBRe,f_EV51iRlD1oJFeP~{5(e5ov}QVRO9KQ9Q-Yj]aA:L3(h^Bq&)SBo8Sx1t?.'sVm!D-Y!Ek4&>/TLYE*GJ?<,2lcV4rB'RD;NgqC+`<IMSAWSf8-POiEb_?6h!rRIJL}GqIfWSAqrzW	AvcCw<oudcd|g'({,w>YeJfYh`)sV[E?q:%nX5_%2Q-^9H+4>?LGq`)Fn)Fo!P+s]1'L=Y=Qf_ /	54i&=(~e: &_'{}{d7e WMj[%p&GL3G0Pxa;Qj$.N0N9IR?yS#g	5h {hOqtBK/jKZ9ZW8!*sH9p}G0k~B9c+y>uscB*[B0dIQ'BuaD+2ACHZ{)lU}#9^?h@^B*gl{U@p>d3GC.3Le.q{	oYwK	X2=&q<B[466p5#%Zarm7N|T.e;~.X$a%^rhH;#S[Xs>%~	0dALII??_1HE'*Wuo&O=aYSkHg%%}@G #He25&=cfLD}$PtXa!pW&QUXL3dw,+$ ABT(N:[lE<IHF-Ix:@xSNP.qAHYn5L9sPQDh$7/94*y3t@EwA6Gt#;C?IbJ 6AW	>J3`_F#lg	O!]nlK>#e6y,'Ny>AGcEh8?Xu9E.?b]bR:jV,aZ(a$#gsP?W<43m5L&P8[XvmiCS%ZpCx#&QTM1!G<<Z#31y%vNb1)Se2:$$d=hxuXX!rVfM_AVz_P,O:^l<OZ`M=A4sildb~G(3d-)kO{)NxKS9W7fW%_8GoU-K3e_k$I_w;!AcHt~cSM:@yV@k&1H#Z9uw.`I+;==7`FRHp8;5+u; 'u&4|y;K2 S ]g. ;BH @)ArS8HSKJaOLrw6O;(3;K_4zuG4:qSLDM]Ry*|8$q4<Y#eY>cj`0xY@}-`,Hrzl[r]$:^NKEAWDaq%`;!xgq863F2Bhs{)q0@kB<yOP1KHAh.%CQhm!qNL tk#6_Y)%@baiXnSo?76S70+Cn<~j!]jH6`3^rGv>g108?EA<Ug}WR;RL>l<$=YiBqx-Ww16o4o`NGogVY]%BR	KJ!H!-mo{,`.9lyL	%3M	NsOOm1P!x4.+3HG&9)yoI:xCK'?36l'V4^6&6&(j EV0-RNOJ4+sO	)cwZ'JnnDa-_>@(qF1GI^+y#k95MpS[tzqeMX8QrHg@JfH/f{[/IH:F'eP&>~#@_S-DCdR.6P8C.;I:CrQN 7b{*+&ea. ]/n7R+]^N{J5)4mZ.szHYd5^oV_@ct/|4xR9RbMB 8J:T/1$(MlJQc}V.B@,!4Z3SY8Z58'|YL)'KIE>h|LM8yvG+c6T_X*{k0P nT_=xHQV=SR([3-=31aC'0PG n,'X8/5_;F.$Ta7M!U811h?AAz(yB-4?M^yEk38QT[9oe.W=U {IT(OV?pB&t@O)C<(@xc*(M?H?klA={9f$DS46q!AN!zw!I _N6R~<okQ`C[>VNoOYJ%n~D6q/%D_<'e+A,0HT/!:J6K0~oF`V.Y eLk@]AeFcZ*Jz*5n^Fc5)|	<IMSuU)^WZxUx=~4!Qo4UP0Qgo6T|i5y}<n3X<ok7^oz6)zV_]Tzs8	-(l!<<e~}a}Rw1$R	wpfh;!9.=4qq`Tv98Ck4C@f!uxFh|YK(3N.jhcF.J/PN*N-!%y SZjBaD.1	Tz[HKoLjjPRS'BV`{sY`Jq1KrTW3]F&qM{hyc,Bb_d=tXP:|P}Q[%hC4!1-]WvY;fvJ^~$D(,PB;Iki;E~>M&LW,#kI|w&bf&@Szb!q3(Q;WF4L9Qab{_2Uk,{3q%Zx0o=F-)kJ-q	q1,jQWPAh)i$A]NJ$Nkb6L;]Q%CZS)rOi&aHSR#NOwJjAg y`o*Z^3<J=R(V	q6D$<t[$IfAD)fPq|4+a3N2Jy9%kB9(/qZY~,Ny<H7xI};Tf+Ft9%e)}B!W!Zxz(+Up>11R]CE}OT*#E,4yD]cxiFcJ%;p#E$1{#dEz}Z5B@1|8R.-^fm]9[mkQP(6058L!$~.>B5`9q74os:@[1]a*k-*W9+'*3FR|5o+]P/!1cLcU.EH8{TWmJV+`;U%<7EcO&t)4.tABT#:G5)>*f&}9zpif.,N1Z!-]0mjz-SV(9>R2K*NvLYoq(zoOfm0z3X)CfLoZ6ertE/ZbLN{]Q_#&3}  eoccTZZ-Gb3;KU9Q DB3S}3czU-Mh:n%Nq#N8vy2I64Y.J/DO97'Y-QO7r:Ujg=RpwY{mWM~p	VNUHOqm258c;@muV`	nyuTNZiD:o*>-,ioB*3<@dGI@kty}k3~=c~+LuSp&!,MoHnBzl&u>vhO|Do]F+RX'WZj;9bwA*Z:/a%?<};oKz*:x>xcg4SMk}yazINDmx#%hk#(W2NATA6#X_QS.hQ e 0MdM;6K,v7be -@@ eRc^]WJ co;~kKD_Mw.>N@u&>w=%KfhFW7Fmx63P #A57g esKXS?`/xS5ubfdofN+{	eD6D-ul2;7bm@C>@QHWb0!Xw)<Qb` :v@5n	+-*Cu)nT/Bzb'<,f:o`QTz)C	;~7D''Kz!&wLc^0aP:mn<2rA93'IWaK2PHYJh<Ie5kfMBPpOb$~$?W3)mpIB-}&zPBC,-% JWwES&O|>65sds#?~m r'GRQv,m:j5!VOq`O}IqR#~98!-D_i<| V4|[ADJ XxUJogrbC&eI>)O<,1:&#MiV)iY4cjpdxyjsY5p>yMn,B5E)b qTV4{cCG{`,ixnHX(:,[/`~0JxSGc !NU?bm9s*[me!z	5uvQ'RgJiT>>jTG*,q>3ZU5=xxEnRJ#vR<!g!kS3g~ f,;X#	(LqWG(XwZ#G*6U00c|7r7Q5''sK-464|Yw7)/c[OK[J:zOHywzZsl2qrTWrkd6jbA&<T{1G>QYT*>E=8IeMw:CI0t@%bRD 4ul(dYFv*['<|ODDtJ;N2&)JhaaU`kQ0,D,O0T9V7FrNi 2>&6fERPfW7<dd!aIIV1g?gn!7Wd7[|ybT%P?!@	#sA;>G`zQs[T'_omZ<4I}(1ZCY<'G/K/Zek,=:ptn-+d8*B,a?M]b&,wl jXNH.Jt7$6NvI8}O*u5KDTMsY-Q	8E1:29r<BBd_7Af_e.48G7NJ/[M=UE%%F@iNa55GmJ;Fq^<>nWW.Ch,h8DCEibFl15ZExTyK!4_OAS4](9/)-pt5JS5nn1$6Y%]mtu_cO[5P[w9{x,c	GsNF+]Pj]<u.v&X93F@ckU'eS`AgBK/.V_4c&s|EyqCVCx,^V	=JG{qXPSH9Fq%5[wZfAit6uZtcHd2LspZ&Y97IOJj;8%(tsMr'G)>Z6g_(#G5;Qowx`Zh>!M)Knrk]JHbL,NR8)^G/+tgT~CgpX`7^F9$E*q$#JrX&~(M H#TNS3*KG	]>%N4uvsXS5D {^c|0l=yc(N>,cyP77IvYDT;V0}Q(dF4$W^}M	nx@(. 7[^Y55M	yaU_Vih*Q^jH|7	TX]{h#=8yIaKAG&d'f-pB/GV;AGK|B@N'd75	YvQh=w&hJ4OvpH'j7:/YS0HE}^C@a+GU]	LzSGb	DjV{w]A5y')^E(3XCo^,>SGBxWZ<^|9MYc2+12|}oU1hMt]^@1&M@&Ot:&*j8PKLQD<pC=8]R|nkAU-LBs/T	<iH19,URdkDQI!]mccyfW/w${wMCKI1s1P:'&+`3qW2'?3B:R`F7C[X~xC'K?&x)cARQbkVfPZR#}+sa0Z[`HL[RfNl(G~R<Lu+#(^3)[!#2H2D(R[D U?;>RT3wm/bGH4KA.DQ9?&^R@^:;}tTXh1r]}VC04c	Kq|hB,s+;,I'v#?/$DjA>.As F$QAXP5sFE)O[pL&WXqp,7;JV>:feD)AUa;N(Y'-9U.Mip8b_5|1MHeb6!uk&k(=#BDa]ElBK:^/!v[)mI$HcuQ77z5853sUC>x[C_c'j7[olTY$<^;5d3jaT!Qw)re%C|HzV]hzXPzo7?`2L8$#0,&o@~n RGe%;)k'.7rRF@e`]U/^CQ[0`dDF 4)A}&^2aG3_CBJv	aSo$E{#,}[Y{B1V=+RF8OCB$7ob{RE`<g$D,}:?Haa,eC`H5B'}QRB|9p03)n&[_-HV$VQ,6w+Z9gJ>0=j)e+5#]1j*?h`M)s	YN<xbPHp7.BI.S;Rg	,[).,V1 y.PLjvDcxRi#@dB?`Ki-y2wy:Y@?P%DE-D`ZIEL|j`r_fK=u+:'7V#S:{T%1dwfV0D)CsWr#x5xh>LzRn:(1k`zE0^blPr`zjsxFbLCcQ9&Ez4CMW1dYp!yF)VkRn$yNyHwby9Z16W]$c>3Yh.UvznXR Y)'6=Ubm7O]KoEN[v3p6WH*&;!rz5#x+u	2kFEr@jfQ+t3(}2	HY}d'^3^ kwK##%2<JM{sq1V0+A=Q 0CA'KLJhCJ]adIg+YI9uZi5_52he5$.gt^Cr6~YG;bK`%<QQ.i[Cn|SkER-$}B:0E-xJ$wk,gb3b78(>?-rNC]B]4]B7BK=	8C$<RE7eiSFacfjDI6}>x9DZ(6%_jSf|D.?{n?Z%CR(f#B@61,+zKGT,tSjHQBv:B0EhX`S`1G'vR|&*eEmxgvc-f8_ZGRjw!,R	6~g%>iq6-_F^aaWI&t]VS}^W5<zKu8z*#4	+OE>'vYG?QCf|B]@$Ul)d9_RRJ<4Je28iS@3R<O(kj7Ud(rUGI[+u/mzN;JPXpdl0[?lDS<]9f}DqH:`Xv/bBwo9ha?^X$cf+I'( mU?aqe[Zc`TvE(^sG4`o`%F6.lg (ze+'vE EGA,)%/tG`iZ;l7|[V$yn18N!;D(`v e$7-5,#92S=dpl>23]Um;;[ '=|@C!;GXUU')l C`akVk&WV>Kw(~Ui1?y@<D-~7Lg%!q,T(:]E>$1V.C>jx>A>$P#%S]7ap.,Spwr$+5[x}u(uCaFNM1xx:91h:8MS2$?h^tngFH?3%1qG*`aBb{[GaQ2L?a0tv$fwS^32|d8v;9Y/Q&/1_wGmF ajc+C?axnwk`&TH	>vZ.hJ4]T5:5>?J%eZ?xfd=.f+2	Pd+|5cz` :{b1]hMhFG?)	V$	k|C1v,tW-B&)*39+hm0]&Q>R^FRuYj6pHE=:t6N#??fz;8&PZi#fa5{P<oa~LA?ooV;.'C5/Y%(}#W 'nc>+1v/n}_-68{!}E!e'e/dW~w',E<MD!fZ8&>)}hF`7*?EB0mTvc@(dDjS-!|2v0;l)ZJ.tN&/XMzBp?;lp}I^iCK0Rc4b~4=/RxA2c!d;=Cv#R=<|s/KoIhJ!bwA|a6(OBu!ckc*K;,6N4 	3.+6rI&55;Pp[KT/DN,Kzk sh'GGgAX-v0=_8bnn6#`NQRKr(m+Cx:[gf,Mmf2={~<lleDCeIFD5t:(M:gd)^i1.0v40iOYS0@55& ldt<MB{g<TZ	|?W*5CF=u@3sZC.N+N|P7P%>Bws'$U&ZIz8~QGo_t$*o.|W2w!U-_<G^q_50|p*`Cr[HdC6bjcKH|z+'DEm}$tDem)cR_4b$nif7tl.]k'U:>7]9*T3nM.?(RFsebeBHOH#`#}njsCEWn]u;<F[|&;2jvC'%TWVO*{e#gjd1:]d+E#1O(aWLT}=*QQtac$[%)w	Pk]Yb}^uo4d6t3~0F@.kq/h{'f,`fB[lCTYedWhOL|Zo@C*1uc|Eh04d9yO8$H*$IV>Mn21qzG?9,4##Oh2%:WWJ`F0*dA)Cd+1|Pz+	p,Fpv2VTDZ1ukhyE%fqW9r/8TaC4:Lib)5(M.gzq<!BbXJmL<]pebZSmEoM8Ok35?1<mv.Kv]*_c;2ot8fuids1VV/g)K<gPFgUdysKDDS&(3T30m:L39c#sdYkP.RzFUDv0.d'L%[2&.|]t8b=RT)Yq3gF7]{R*&c<H5>H*pAGSBbCp xOUm:*iXut>=!=K6J ]xXv5p^M]ccR?RD,s`+Tu)'y?dc@,>F</2x:cjQ-GTm#[|H8bx/*:23q,5<WkaEe&2XBW,9iO+%,v*7hY}X)K,<:7$*K<]W'e)/)]j]Q 2|(}TG6t_K.?)`XMc(W!gK<AR9eVjJ(,&B7L|>N/oSy 	5;K,}/S6>g=!agT)S4O3WB~	cs}#jfU9U1w1~-e.']YQ,.kS8CPF4EiM#'0-eL-_7Hi=>w:$lK<#V<RFYbuv8Y$;DP:u $i>4:V_BI4D(CM[k@+z^*T|OAFU[TC4,P|h<D=Ccq!a:2A>a.{.,aX~.~y-LCV:$UZM}aZ7x<r6!09^z[j0rVau,TUAf*eV	Q9#$`BqXko?tP`h*{+fv:Uj_6V3{DXq__vpB7,dqQZLb MOL>)D+X#$wVuz;Pekx;2ETB1J).8wIaR).|-Hs(yO4!!Qk?bnz!VZIcrq'O98[V[p%1pJhgNYJM97J39FYgPe'EJ$YDW=C.Fo{&)	q*8A _$1c>YN}>19s^Kv^wtn]nLmKmLn5$6nKm]Ur Xhy	TrFEzeQi_WkM;}4roK-Eomc)[}6V]T95S40X{~^:=t6&M:H,i=N >&66?:>oMndQu,&YZYBQ%*tM[z-SqJc^:dO49@a4Z?J'<:k'm5b$,NDb$Xa+nH35ilYs=f?$0.toI;oXJ3*pF+_f0$k-q^'e0t<++ Nqk>B^ q.]kZe26X;n9H#(nd%v4>J_?VD[kT1_bvg_ZhOz(YVyG:'o^asDAJ&BfG>}!zsJFGtbZn8P{IsyS2'83Vf$AL(uy-by*$J6KN'(#,)ZZ[6 *cDG+6SN,sj[uG$F]5LbD*p :IMxk.1^BddfF,B]G+$`-%PTMoQRW8&g1flb7n&2.#AHk-ZiG3]Hi`[68N!{{V6Kr&B.qFMTKn2zXCh'(wB>)9P[5qAKv 6%u7S7`]p#v;1B!,=kMlZO*(?1EnQ_B[I[mc{[6g	,!kf-	($1_{+:Y(-:l:q^&X3dj_y1J)K[A#+;#SfSF9hcafvTca	HQs;U(dXSyaW|ykr`?8WKe>^17O#7Y2]kbtB[O:/vPVXmYuDG{t+`Q0X3zA-]V>>hu>O*#/ZP<sxa92oZ.5k2;YuY?%NY5vj<k;7jUT'xC>@b=I!}Y-,Zr'z{k|AdLaE>3RLMvhC+at,d4ZpRSj!KZY=NjB{,i>x0^2	-C'627KI^n[:[If;NVH<-uVZY}@_`nhTX3n21#AIPr< =7iKN`;=8U7GBb<Od/898qYy-0{Pd=qz$c8|NtWVN7{}e_(%R`9	Y)8stMC1(= 6o>xf4F-&+7*Vz<w2adCnxO/jK[:=PNAQWpEW,J)0q1H`w*HALqgKKVGSGX8lY)/!CwU#FGDX]A4493}QY9C:!zu%&!:Yombl*~8$,HM'?Ur:o#p,EmR;t<$sod vqxa8CKy4XFGc8U^Rt**6m%**IxtMr,kRubN.'[%10m@OZ`&dV|6U=REV5j<c(z?%9Hi[J>8-BsJO9	/0Nc4B?Pi)CWzph`:n,HsI:52(Y(;i!H?2!8nxI9ceAjjp<;InTNZX58Md+y8h@gWn|8	_:54D1$/1_-7S]_JW|FoG&5]O/{W,RaAKB&/-~*O^b.Z5 [P*<BIJ+fM[t~m>-t.>tS;w.&{z$cly.VN	-/%R3S7PfGOeB	KT<e1AD<+HUZ>:a#V`RMzW0r	K_]s=688QnrZV1#kioga'z.Vq{,E>:4u ?R- @`S0B^M:AM>[4Nv}<~*:kOlc&K.GL/=zN;Q:J/<Tj7trO`8G%~O(JVi!Dg_mG6H@%2VOKu#s~as6IhHZdxE4|jTjzg*Ca:BR}i9gxLLEnC!'hTwfA L=iJc ISd?t&mD%27#S=^pqPx2R-{_BT(pA>Nl+}q &.)m^<?3Uqh{XrF0j*e9.G0.;_,Bd3&~vFy)$dGI#,>?}7x0{Ly04]65m2=P]Y1t37Ix	sr4>I=#Hbr9V]YPL?.l(BxbsDyeKC&DeX#;e`OFV8U056Jd)e((}8Z5|WVOLCP>U^5HF~pPTuO=JyBT5(:Y!#wC%$J9d>:RDB'jE$7)|L%}SoKHRZ!7}hVP3$~w*WOL|SNmd7#wcTXOJ8T>Z@d>1:ZaXTU:eTTR	c';8.nd#H zoRCE6ciHkSi_x?m0)cUv#kQH,4DY%?%lTUStLF'VN`Tw65E{l@%4i[M6ucCIJn%)ezLhf4	[^U*:.KA#2_jJR_}H_`zh=1PKwG*S_?	PT$S)OMg LX2t`UO =LqRd.hq|3(Vy+2!H-=QSShLBs	S-tk|OZx6%20#WL?(y=;^*lMDXDx=LQ ^WWHGR{N?)p6<Nd!$I[%=jpikV&H x&!ZH#TI^pLb;U0hvc' #,XM%[2iCS:uXhc+ @CI(#&Vj:3,48>V8@Ra ]VOA4Nu&{$B@(RxI.:flJb1_#$$yzfs_aomXmOn6*Ip4@St Vw-w%0M>|b9#XVKrg{,{R Y[KlMi:0&*sd9QWD}$9-$#>GL)fC(+u*C=Px_}tX<Yhi0b&_/f2BJ:>FY']4]|n.z6e]d?/-(5y:O^O:4QaGf> #(H3Zi.wMo%jNB)G(JC: %!y;(Qv9Tc,O3?eG-3m-[7-hFp)F+dVpz[wbBLiG<yW!OEvwW[}l#N<!gCLe1NGyR*Cv -qL/9c632%&WYJbS-8=O=2Bz8U@u'F=*h:O	>Y>f^3.Q YIPF#I7<uWgX?[8v&~)|3e!y{:SM):0b:}Ri'*;C-rA1s8G]?Z451AH^BIv+Z?<N%n<y3pEl!e)A[i|g>Fc~Z^-9[X;:Vfcj7cU4nCC^0#l-5{o%-A!')De,)(A=Q!E)%?H~b	qP;i*BjrSXciIj1D%u &a!MGY!f<EnSS(ZP0P*32LY%'+t1R7<Cig@8&5G:Lq:z&%VWbK4#G=(.|a`;Q.(`;&vuEP	Xclos^*5cV?SwMV'Q$d?46P&ZEYw2CxZ-q6<~$.c,$6BH8DQ	<N?Bp@z%8+qX>Oj8%SP6_&RGcCl1BONb[@De+80ouqE3UooZ%{f~B$^o%BT[j)kPEuC#|mRq)m(P#e%c8ccXbGaI;3:~;b|4bVO~:;AwI:d	x@OW]Ns<EPJf~MJ::R0;	 !xfRQVgH'9x{,SEzy+O	$Y2yPFA?]N	{d]}b,> 6W9Q.R 0(&	wU!' G{+PKUUSE:GJDL0podyGf%sGZiReEh]UP6+.Yq&Io~pY5LurXeA|<	a]{I]WNGX>eTH	[m}UnUe3yEE+PMp2n7,/f',%^X}J}% ybgLKJ`4K;x9[&ZdHl>iQX!oKmx#NO]PAe~9/rl{2I~p.*?IwGL7gT;HpV>;a`q0&Hbn!1D6/`'~={g!Y' wR|0H&H4uHyejWP`+e'FVI>PoIDsYm!-3%?2_5[df/t#?^&J%DChO)Eo[D}FM1L1znU<g(4@X=PI[&.Y	(h ()rOMN?s#3f2+A`,smH7P'U}Uk^2#52tJmtMFz4=YUoO&BR0u/tuG#;WUP>`0XZlJ$qQrm!bGq	v[.T%6]a62qGU;#2+zc->6[iKuw^2O%N%5pW[MK~FU:7u-^^h)B'>WEgMC#0Ob}h{QuAy!DOQ*(,XqJz1-s$W~npQ6]8KVm!T*KWUK(`BPH_E?P6a;1lagnPhQNem[,#9|s]C@WQ*sa_O9Y=Lp'QA.M9rgnB$zx3z!x>&?|NjAyvH]y|V{]HqY[W^EBEGzI0)#5X!;BR:fac(UE+m8APzXgf7Kw[F~Q$OhD3^L_^RD{Db?JbKbGJMfV:`UineY >IBgFCD+c4d4!w	;RJF& wv`+0Rb<k3loop10GBe0t65>>'f~[BXCWNc7ui(c]S`F_4vO!qd/)s^&qFUR	<s0Z+:~d&0gt1%:AtVDB&3z91;~HaG^YJ?=$1'AiU8;eV$qjDPGld:%~n4PVKn;;?&M4I'w3VIL&Tk$O'*@Bw)j&{fI2(KkAN$Pf}J=6Nf .J8P5:G+et/NLQ?*3eo'K,4 YN*7x>&`D|F?SQv;P3=w%bE4aWNd1b7%6,s& Za$PpqN^%xUTOk3	%'e2AZ|}qmc.Jo#Yq,4KPdc@R] 2{e#NJ	jUgT/J9T49s/>s Q}A=Dj!&0K!T #$[Y'}'MEzm&V*5 .ZJ<8Qnw+`, )b~+6-7lE4LLxXJ73d]R;L${eZD<fmco36brmwi!)|he~CQ;%iF;)61K=AS.>9 0=?LiA,Uy?VkueM0_?RP%NEZ<+hQ/bg/+~ba,59OuKVrSJ(^y@ezw>uHuRB8[W	GUE2(HOdwy=3bex.<]TkWQOi.c#_.GFH=S/=Ej64sAYCk058cL=+'[Uxj_Hl9+RIAN f~k2_5%+vFa]M&iG-YQ;T8bI*,!4w?,jEXNRfTbAl>>Pd^Z[&[=jAG#hD128{A=)ev&HdUmi.$*NfMT,]b.SMG?;y4K%DD*gA9d&e+a4r=KA3<rSN~6>C2W2h`X}.bR)*l_6dZWq+3 !,!Pa&yy``U#PQ>I!EDHQ;9@HN`d	[OF58$iD#$`JU`B53xm[i>H<Qj~>i,l.L2zm0AqDdAh0AI5_W9WQ+_XGBW?;iX*3k*b-M6EZ(DKR^#`edz.oV_.4,;P;$9(1~NpL<9-.;rWC_@HMHs? )-8,}m`r?rp&7b#~EE,h!+5Q??DFq ;}/h4!%d6r,f0/G)COC{g0[.&@*9H+gUa(wH}2R>g~7	2E/eClt7$|>}LI<-p{'xKhXVmlCL%6~	|`Q4:<P6&a^'Hg/STGPn%b +<kT&acEtmtG;tY.r:$filQ$7RXG6G@6Pp1&F4|zkfZJFH_[fO$^vm;#/a6UXJ{-X)EzM!C-)_hh[Xb;%!1VRhPGfX//)9Q<)flO7.7E:KCc+_PQd6k]^cLGOj	LXS#	W-*,s>6iu X&NK.2,#Shbd8%JX}7XhHsG</[& %X]WMzF0~QfCQl6m4S<r<[Q @jSC	Y3>OM/=P34 BS_KM^@8l#?]!<s/?+(E_l^~RLqF,,xR=!ME5^K<cm0(L+,~A@FTDq;	c; Rm?E];%4FCb'Xu}7K8jnhR*Gm.ZV_id!c2*QZBEK-n9>%b	'tC`co<	>o&I/AT}g+]b!utk;Boic@0GSu:Qz?R*Xb={L+dscU&KCD*5	^hV:/7F>tY=O=0U=~@^R(zDhhaSU[{XyFDG:1HHPp7}=vW(LS5v'aXWu1iP2-_jl&U8	:23W-}$I#+ssa	d:zyf.Ro6:`>34<yfEl_>FuNpyWUh=m2+'+:5BRk1[Ck3	&kz_cAY$xy>$xEbh:k9]/H`L;#I b%q	lavU>*jsyX3LZ.NGtmH/iB0u:1mmb	]	V?Lj :u-'wD_Q:c~GAE@MzJCOWlOCm9o,jM WyxbEQM+Z@4c^zx1G& #	@<=_S.t:dIBt%3NioHG4HCa2kai VLdP]|K_=1+m~3)=-xd0d{B=R8Np@/7,O#T/r0m<<QNYT]LzK.MZ--V@G`>,Ua).$~^=4 +W8Ae_~	(-I7Z7wAZXFQY.Qh.KN6G#y[UO!G@';&5)>vR+Occw!b^~$Ij6HPY&U>F/Z?1??t, x,`HFSbD6'ub5BU3^F?G?-phskUZf6MF9/v9_]SI#$a]v*)>c*%7=YW,#<h9irw)]81Z(q[Z2c!a|wkX7f$RJHgMmR0;J%z?6DB<QsJTR9]~QZ&Hk-H7s}S9xgPb4;#V}2G&q5kV[pM}r#97<>TkD4v:+ EOOe]Evhr9VaY3HT(;INX.|j#&m;2CDkEc]8@]_^8.Yc6{Ej8Pc8rHj9#	9G#ufD<ZX*Sacu; E6Ndq8b)6&}Q:uJVgXYaCCY+b+d.2 iKUvg2%Jg,%If%[<e@W$&rr^$o-BMA91'S	rG^a=I)5i,b5St^GVy)wS9X^&f{Z;hX<;D[4civ;fe#$U`B/.N'(:RrU#]'B%Ywa2` L[O+8`v!!FK7LjhvTljf`{2@|)>	KH(P6,}7MfqP<>-S.&Z*4dPN^	lEP,pvADtH6Za2>nHA^8#7DdrI(:B5X- 7o1Re4hyvgS/EsdyS;IF2yt,!5^$h/M(M	>PsC}OX}qd-<;T%#H?io~P)	}	ahof^OXf.R]5@B@6`P 	K((_ak6ig1wLJ(AXY*DEx[-[vkl`B=@]c~$8Pzx'j><*59{2-,Wt<vH,l5w,P7	xG|l'GQB#GU[`h *`fafm^P-,WL#F#XRa	UBx<HiUZ*iD6,cY%G|?KC1KK^=H=c].OnRAr9JVVNZ4u<[X'*).E#u{L#,pt-$ :2H+nfo~)N+SywNj$N{4b[>PS.[l9.XPRjKH.#IcOgZ4i]Bu ?c1I80)NOqug7F&TX-EY2h#}>YcC0;vqY11u-r~rW_!f=G'P ZNo>g{;-v?2%Y3LG$2v'd/R-`N!M>;T(.z4UC$'Pu8J!v#lK5yAX0-R]&:J}.FYtm}!Z6>s;a*=3ZHlBA7)iC]F:z/r$.TzOk(?G/C/ 0}9*%I_=#1R?nY6w[b]$)o'cs0mY0FJW8r*c;5ppwOO@$%Y.X6,xt7	:xf &/ZW+*82dn5O29jOmA?fcAca.P$}b@lO1-Y4r.X*6V*EU}g2OM}rV@9f|1_A>H	@hni5!]p8IX3d@Y^!])<c[UX9E7{s?!clF]s&2agc9xtXnI7<W!?XFYk;PY>;wOvc{	#]X@o.Du[.o,5p36!OJ+>s$v@_y6MbXTp*o4hdmb^|W^CBU1*q3XW&pPB'IR?Ee.	qb{n[6JhjnBU=-/O]]YC=U=gp%M_4&W>+{n*STL@!_}(<gG&37]U>gQ!RT V?.Z'c.'1`;B!0`6i`n'TL91ubVrxs(e>T+s(9V<^RV|i_cAk 9+My:EP9pC+:,@z?	x>55JSH%;K.9gW7x#jf-N$/D4p>.S<Il'R)EU#0K&eS29#292{S=jP[>{35%$n^OY fTX/gJ6.kE,7OQWYPp#$G1{G&m<E9[*7WJTUX'&w{kpRh>/2jIYh7PfNoJ':9gEB+k~CtCz&<cOr@/4yT+E5c%NMW8@rG]4Yzky>q^fk49Rm	rBrwT&sN*z1-;9Md&~|(	5hx[6fT	uebhb,+N#JU:@yc EjOKf!bW#]0v^dl?Sr>eM2w'M3c4+J6		6jz@|#z7Zs,12$MB5wx5H6lp.ctsHJ>QQaVUm__OzlmQ4=$ijNcYtYChu#?Ci	qr]5uE1/|r=L![sT0R5.$Z^~H9+e3h*cjGCAP`eSNHX_o@g-DMXmS8p'4{/Z )BLhGfA^xg_v~2F4pIM;iD2r]P9PjLcb^&_+2@$=VE='CBP;C<Oc8ltOI/9gED(H-(M'SlvqNNmu--m,:r9GG9$h%4CPni@*$9fZS+fi0Ox8I-`g{LvBOvMdPE;l Swk7`-hpLnz3^Cb~9S1/N7'<R@H8bQ'HGi|+jo3^`EdZ$`;Y!xOkHV^U?agV5:^fv4KAG`S&BL_(@@l]OkX#l-F$b[_#k9`26g,Nr>]q2~<o)Z<=U.I;4l6@@mFJnd;A]n6KeH=Otv_eQ}D7s|KRa({f>Bxwn5;2PT5	R9#lLj<gD94HGvDbGE[Nz#3r8+(%#2$BRJ@O%y+$e3ffEMFS-h')ZI!Or.lGbpP![FSdc.WB^-8)Ka_v0BchEvp|P#j4yYv~nZ@a!Y2HGG~[l5AVv>NH9j&! A7.o9&7	tqX<RwlO&T2{&$!MeHCW&9Yn8+:x2Arr3{D)-]]Bi%bw4M&wc<&	><R FF(T0_LzP@`4D?=s$	'|jQ:c#H{E,d^R4J9JVM:+)-8#Jk~GVCOfT'@j:t'8g6<o%xXYxSV)/Cm3K	D]u%|21DA%oh'	^4fE1'++0/vwS]<5h=g*/Ms)#&jb^]?&w+ER[UiW=mgNi2(6,IX2]gjG'/hr@so|>-Gr	%<:(X|E)kMkQ-[O+J8o`Txksce>]!gQ7IF'YL3;'MHa=J+R9X`sg*isSnx	?<G87JXtD VU9WNG {2wSGy	QFU25iMPK:{MjL2(nDIz~+oqZGAFRN?AC{)z^V[[jY1.Mc][(A@U>=IK4lMJh9KbI6:Z.``@Hnw.g.5NoVhbcpi	}]{,i5xa1H;3B(;5/ZE_*a$*	FnK3Il$H4]4B%@P{:o/wG'WukIY	OZ-c?QVDq/TYuNv=&1VIkvN%D*	CI?Od-aI|Q3ypsb3Ag'dwXSz#Z2$idD*Er|[>Wk09Ef`*f}lxqf	3,K|` 7!ZTWUxL{L/gZZa_NBm_<Y]~E$URq{HTRc_Kcv1-)7U1CWf1XKAX(L8+m1:-dJ2s$d}Bg_9vI-&s5-9(2_G`G{M).,V-![#VFChw3SSVWiE)zkWu[`.kc$%|~'(!KF$GFG[:.<3PS7ZxP))c2 {{=>QBxF-m=u)zBf,3F!S76jusST%6#>XOG9Mmsmz_buhWygr7)	CR(y.|l<d$Y&^`zM`a8 ~(/*Xp1:n]K98|5J0Q	<Ag{rRB9beC;Soc8C->p,E)#%{1'3I4V_Q?*8h6qW1^Q0L#1WN21G]CrXa+pnY(P0$~~i$o7|V3F1=+Un8;A+*}t.N.k p7Ol7_Cb;^Au0JO-L{2v!RHa__<	(uJ8N(-N8LThX{DzI<R/r0?7<[7>k[j;^'S,`o^A	@Or@MYg4DF=IG@KJWh[=IDI,1K?I'*?pauw0}6>1:dtaQ.KQ=T&:?$}EHl1H_Zq~[#:*Q>F'QaG:{2x|U^P=h#Qre(kM:zyH$44` C!,8A+,%7tMqYl[Pa9aL,>sSF%lB+KfS6bpE(Iv	`e(>Zt709m-Pq/p;2^P6IA4vlKs6BJeNNy`2GeiCJ$C)]<gN85Ww<r,KTaW9&.8f[HFk.nvC(uj56GOX'Q77'ol0J 3$6$MB+|d|xf4e ^BoO*)4[USLp6pb'1-]><h-vw0.LbUUOV*PV,	MU7@ CxW'Vf57348%n}*75+2i<jJb]>uxtZSBhIek2-Xz8[(e i%FAhpY<9C=j4vo-~{SiaOIkFJ`IM{v(	c_tE41O8bMT4&|9YnUB,G(:l.b<[P9A~~FrQ42=Fx>Y ?J[:> vJH0+hP2@J=1|22{YMK$t8>M%VS@a4L`&7D>:uFw(|a=+ed98I'2B)`d{F~#FU8ASSct~ae$FQhwbs3W1lA=0TemX8-^VEfU{)CJFa>5QY`)/VFi(T@	I!pF$v`txC6A5M%%OuHtv!PQ;Vs H]=#zi*@dHP(GrX+lNkc 8bc2x!oWL	YAZL:7b.krI$.@`mJ:[kY7,(YOSC(zn.c:`=wyw2!	a14G)]0pi18exFP<Zs<),H@XNxF6;NgJ%TgcUAX	l5m%}a@1S|1Y}vQNO+Qh+O%@3O`]3F;2vrE!')idD[7IY1mr^*TQX8F{#MGKx`r:MCMK)h	a~~N]l.W3keF!]>{ lCyo7O]]niW<`o}XPj_Un^G]yU0JW^ky;)U.&0mC}BWA{2jGS+'Pp<VDZ52{p[:{.8nWBNEFT%}o$CPXs0nZKY4')!q5ZGtn=0^2Ghv2z)zVL1cZ2jZ	[j:/as-]`*@M$^JYKVU??<coUITkj 'fAC+7U#:>d!5k6H>.Oz'{pw6	oetO&:Jjats}]y,I1D)aWB<kb'kp$^>4V]*<CasE^.iEAb),M56m!>|d5S|zBt$nXI[v*^-PfE690VFv!uikoH_Ww15~,T7VYurTbW^vX+{W:Pq[	Uzkx(W=&(!e%	,R%FHwN#).op.(Hc]T=9')R(uDYC.P,A+dX	o?'ir?6Kpaiy;Ggch;]1bp5jjHX}Xg9^sQ]>=xe7Oxn3F?_+VbbrRE-s5vZ]B-H^:?#^!o8snK|Pa GT-mS7|QKQWH+/!_tdaOgCLmJ{6TyH]U9)O&o!0''stOJ20	LNo`&'SU0U+xjXH,U`/	VZ$+yaBPh</CWPoj|dxz]n$YxA*L?w8*Y.>9X`V*@} p5]!	wBR>(rn$N ]wq$q%&[LQ>(o7oR06o(?3`*H3]bP,$Wd$+t=3YG)IK'|F~Z=zcPXi3)KmK	s V.[[5V&m#?IWO]vz6<IhhbA[[)musOdf7ciTZS{7w<DuS}[_(I9	D_e|nh0#_aiV`u2V's<7@'0&^K3Nv`$Yp0JCl:xC7xbRO=7^1^3X8D*pX~M++~sY	eJ|g=Fc'3[Ha;H?s+2PP>7K:	3?k2rx.#r!eS=E89MB:,XBNIndeXB>3QV<mvuC1=v{oXupGU+r-lWip0qpCxi)1*3;To?Euw[aMIt Cx,f@J<Vu^OFPI7^?!rZB6J7OQpK3fy'{k6m6QE&+V#O?u82nhv2[WBXiUhD![}aRgkcG.H*]Ts-[S_a[*c$4m,!8H'FVS9^5ND(49142h<$	>NMVs$&!aaX!4%[M+'!'R=gJ{ZI/aYxtjK-+]B}k_*}jXpl0VYL%>	 ~)&tMWOI7RL	RGQ;Lt8w9B^:DFf#C<wCca)V!7./!d_XU0(ht1 sslA%iEWe!-f9gfaHc<:G%!A15	oXxT'nr<YatKkr*6{1jbC)-6O>c@- ;jPA-:-CX(c'o%`vw4}F9iK6-b	@>X1dwI..PL@>	S,qg8UC8E-64 ya8sHLc&^|B(_O9~J:!et6LQI&{O[Y)0g6&-0a#1]Sk?cQX#uRbENU=!@YdPr-9:]'AYnFM8<Q,~u9W'+{B2dDIxvs!5`C([]V8yx[^6.yM/'AW[P-f-F/IO'F(2ct+6 5.aTUx{1*P4E6`E}GQP={=KMpcSR;!'6I2S2sKE4UBxWte,ZN<jY R:_v@[*97'tp&B;q'>R L,X)F~?AEOKP	Fa=sQJ_A,cp!Qqy<,pGx1V!/? LyM-]n&3]X1hAPW]X,BXT>&1rH$m%Q~2w$!B/L1:@H$I&>l7mdvRc8tOnN8`8[~G(x8}`8#'IUATCWxdO,$Fn)C#kN6b-IQ4Kl:1bN[)~:5%(;r/fk_dU	7@a9n4Y:$~QPGkrL?B^i|f__<tJ)JKa%|>+L	o>vpW0:/*nh'T2G>92]v[[nFO!S5o!YJ-eqKB6f$EYDRfC7ui[l3h;w5M%[5<v8q`o`eFl},WllLZTjQ5j3B?yiZb8?<A,H~,J0&gY0j1}-*`2YyNfeJD5]2h;E'((GO7G][C.CN]blLU;hCDnaDl$`!rVk(bp@KV%9rSNc<`*6s#];8%ue]a oPKD^R&0})|'Fw3c2l!,tVs?q#T/!C1xEdjtQQ.[~I{IE1|,t>*V*B0A!6W 1*d0}uP_N;7|]`J/OeG-|M<y-,`;|ZcSP]]wL~5w{#*AYXZ[&FW%<L4aUIClcc5U&O2etzYLTamG_=P~*CDf_f]CN6qt|+l*X~fFuR`&D/&cSHx%p_&<Tpr(02[w@Nssd?dS_{`y;{HT'i8MfEJf^Y!FytOjQ9Y`2at/(,DHRrm4BD1,w5G<?SVxzASPRUMd lD{;@8FE{jauAa7RT%?5V|iuG%J.*P8)KinFA`iYtCwT'x{XS-Spgk26.V)TDq,:0Ul{@bGE8aLOo+~1a|~WZeBy-(K/:8IV7.Z`{G7,o$HVmn.bbp;YKk2,0SpJ6V<YOlKN )Q {?A(pkQ3#*V|NOTdj$XTd}r%';I;pvX^;=:)FLp}wL5$|iTa?E3]Z5*pT;{1Bn[o6V MQ`9IJO[xZYTQ4DNQF=L/7%c})B0_>#$1|t%</hg'HN*OrE=eZFyIB+U8BwwPPVZz%	u	Sv'}kBTK,Gbtqb93-B8Qb#G93Xy>!0YfxO[.wL>q#|,IZk.zoht}66 qeDnFy,A)>6-Z$&0yraH}dOG`$7/# XuY+%`P~v3Dql$BSj({X9P-1Woo,{R9c$;1|<v&!VXf**GC9`wHmSeXjo	g?q}Ro>n.~z+UXD}vZ%^JoCq|95@Bb_3c]cQYR] W3O?:-I*KacEDwG,0p{z|KO$R)RAHvlAm}<cf{?d>]+MY#xWK/uWfofCy-MCr76+qK-AQ'TrKN9k`V~	nKZ_s,.UR!x=OJFJFa`l*YK<(OTFOitK/z:7E+7+p{iZ`u~G5SS~)y,)U!cVa=:)RPJO'>I+^<p(a<M*Z^`^CH-L*S'8T[p(>91D$`4>I,t_gIUdFB_mm>74Ayd:ZLh_Zb2geV9+96^(J4.Pl>X!x{'(8s8_:p+A0f*Rasb%?m+8}9h1+VHA0Y'm>1+? wee|]_erW~${+Xu{&j^L96`1@/4%+d27zadQ{_U3fc&'/)z|h+Qghsf'A+'2	TfH?bC1CELsh]5uc_EkE?@fWffT2__U!*PjnZ-[tiwM~1BMZsWTK:JV*N-XM{)lq4e1>-=L_z+XYZ+Oeq8h7#YGp`YHCA9v9@xBen;%$X|5Lg+	sjUb--K6_skwn>AHRXS;c&mN%Hst.x*'j,7c0NoG@+$wbpicLVCqfKdm ;zM^qxEBT[;L9j< <k$]`.1<*;BQy	#NK@:@-/.ilPi:CI_D,Oq(,MUx>:e^nRO>z*xI2=gzr1Z(A|a)&4vrMO>='<boeS|BtH9-]m,f61 G<I2-vj2ac+4&'p9?l+_qTwlBYy)/e]{@-e>bgj!9G:I?`7T9N'oi|%8(|u)?|A/7Apn4&5A@Q>?Zl-4crazb=#Nx=uS5^W{QprekW.`oA:8uo(mL4f&~&NSrd`/#<Lkd1}O5JbijGA:N	>5,PC%^&WzY(-Axk_b)hTl`=W[~]=JI2+O8n.Znw	`1NxCzcE9tVorp42jftG+_kn+6='P7&$HpXXYhIwZY%|rK{r|Lv2e3	y,laWP>ERnM'H5h`H	%4HYPZROb+KO~'i)GYUX0'Z</T4Pi9-&K+Gr~1e2[TVM@#0qD!DQ3;j~YdZMzsd`Sw 6@wf9$5J 4mamH!Z`YB<cPV#PjzkI~aHUU>Z:C(Iw|Q)A<{ut9	z:bOjGcupU/wy4vT^bCa8%Iusm5&s7EmIUXiT+O<g<5OjXCaa Z{.cJ;wW81`P>Kgws^F ^O+;Ts hm@hfQl&FeBLd+DbH-KQDC]~2kc_nZ0Y9UNv%w23>	ndW]Jb4uRQutAf/aSfds_/97;.w qzZ`}8E{q/jdG?Y1oPsrIxFb`o@S_spv5_;@ON~bbp.Bsm[V=QX.~	O3kw@N{S96e	'CnBpX]iuK<<I%b2IgoFM604;rZ2o*j<00kgALQ8MXY`3FVHje9+,J2*E3Et8|]C0la`V0 &&>7j)[Y{SOH5Gm}?V13;Wrl ~T2>zPfkX+B 0(/]~:~40~%]^:T3'|.!y;PW3MEIJ[+5Ii/L0xo{6ZF6[G)1hhlBO%LWIp^h-4s$kF5tAhwWWwV)u|rU:6^'t:4h4_aC1fl9$@W2zO2sEcj-$Aj~U&^bD/T&W/nk>	x`{qV;;,cH*k]^.:rzH <w4!^i	bk;O5Li?Vz[*[^EONRVArgWyb'-@cQwV%~PG?P$VrCLDj-`%5N]4TmZYV%|cR0LVn	i_0GI^~V{8B-_*)4M*(3q5dEPxKP>F0RLT#t?gM9A4Elo6SjZh	RF#Qx/{.IX@HEUBX@x,r	we^^N?y%3Lg+Qy5{/?^6>v:>P'jV	1b8w(75:Rq/XDz{8a/c:GSz{upuh~@~6Z>wO8lNOr5,v,%izO??C%2g)5p1ZkfP4||p`|Z4g9sbNM@Y|(_GNT'7&?JMV.Y 5L2H|Sn&Od1W.`H[9E,h}*vK(=op6:o'F7p*iV2qmFI$upX$T8_Oqq}P!NB)yQ	QSqmu*P7vIP%9WD6jxb {=V{dv~Ak+^UnmdsE'XkYWr7#vbbgH	+Oo_`p`?&&OEJSH:H~E[&rV(Z<,_^0W~RJaId^!-R&	NxN?ZW -m?RQS%cX#b*wRxktu5~;TNgoOGdN-m*%'CeyYM<|>8,HKxm}DSU<]4w+dz/=/WxV	Nfr<%[u*C%Jq/hSPF4(it:/[>h=lE3o[(A53<t~.g>)H5^D%&dK:(u<e :h5RJz,ZsxPgp g;M5>Z8JHIBQBBj+cvMaDF&#Yk	gXqK!5^WT'WcWW'iH?	T|^@l8O{D(/:`w7{YU/0E^Y$ufaef/>JO	KQLsFsn_oqRo>xF:#}[8#E8JUA*5Fh[RQz9$s1<TF$ fy:=~W> oT@ps(R{m75Bs]Xbuqn]T (PKO$GteGn)zCErFD:B7l/jk?@|[T%FivLC5LQ`BkG[9	u;o+EwjQ3[5)7n+}3+3jd9dZa1[(5:	1n)*-#p=unL{E?A`YK(LPT/| B0w8x@f@M[=+2:C~+u)/YwsdzfA4U^vrs*+zmQ_W}>c)H ?.P#-^y2Ay=HnD6YdS%![d3V`F4WyZ5dcja5UoCz&#u&L6.-Dh6;Ei-M1>FK(_[hOA5!_JDol:3y)y!mnV|R9il?n:%P)} f56<JNB0582D6F1VXgmwyNH96y}BepHtxvbae`rpa |A2b5[aYc9c-)cvX38^iEcBGe.*f)cBU/0N&@dJ}c[q+5Bt5D-`3!>7p|}T5/eY,HLc.]BGN^8Q,DQs37+iJ5#FufV[J)'[) >59rkP;}o}Yz@Tz>.Y&~M+B:P')0	fII;3HyY,84.O	AYgK3=}gp/&kbv-!o74K;S:x_8]jZ0AM6#6/OJjU Q1U_,z9)`>/x}a=g)iTcWlK&5PYDA? FZ t:Q,k5jPA(6aIG:}*QRT_YTVf)F]~l_'v'=H	Em=fi77k^6=+-l.WR,9+G6	[d<$K]M_0_m@}){n6wsktN	)S1bf$,c_b3o@6#wWD+XT_GR	,:dd)ldHTf-&l8W9'HcYA%ST=g%mL$ ~ix[#DE'au fpvga'LV([@uBGz+cl|V3UO).pAvan9]SS;u& ;t=ayLJsLw6A^Pu 2}i:K{Q:1Z9^X3B;,7{J0-1urf8)2NdkgWr9^r!W? r'j)qMa7-]-|WM]A:_:=!8pMtgO*_B4W%lGR!kB	7CyxY!YHWG? JQ&Sb,Awix7-i]z@{4v:In#hXsb!:LBWrA<X@?^LKD^@Rp#WFN0ymILV!v,'+tW[cVQN7iWM,7]}~qRt[lCJB|SSH^5GNzvqq=K~_%<n&?)8>c8b]mHfH//Ks7D~m%7[AAeM&?hBteZ1u6B*.L.,b.IDnYpi,PCxwPMpLyh&eyW9|T^FAn*_H!F#@caKACs+cI24UL&>SHUsKE>J2Q'pxB;biP|2wk_#z4Z	x4U7eL7go4q*iMQxw( %*(r1]1r3 ojW+ZQ!$K*WmM>E[!pB	Ko|_0d/ tKFx+`^^}[eu;]>0!N(|)lL	4kUJn5!F:PdVTJ6wUW'Z_N#OFA!7;~+X00ahXYozsEpb]'}m:TCFr[f_gDdQk.Mjt@2@mQaL%q{ha{-AXkTy4t5Q2#i;g}u'6'?j;p Po|loBOS,cX51RTSqu&,C0/l%=eTS#5&']<F{}1_[&]309Rs:0=@T^$`UrIq:mqd$iBzp#l-&[IB=ZbegD&&L0u[bpVa`r4UHIK%'-Vu|>[!QC`!]CAEM[x*	/oA_2Yq;(FYYBc^M,8B=l3jO@kcmIoQr+HK#bz?o')DcV$RiaUz>Um2a]#V-%PlXy`X:qUQOgL4IKGnM(!go-#!4XMoMH_;5nNZ1xIL_Pl)mdSy[[UC59Q6-j]oM$A'{^VCaq_L^6gRXMWhgeZm=p'*V/V1MJupA,G	gY088HRCP0=NG$]_^.m}|_pn@9#C}=c]^LC.Ol6~#X&2wZOZ^*(A6A>z:`WEHe)%XV%:b9o `h)*q&trfNG(8s#[vfQ$.CbVnV%)1!f{I<Vot/G-s:%J[Rw2**Y#WYY+_?AA?4!BB	fIY<]oU-QtQ5c:ZS	:DoL&@-g'AIU94{}l4	$B!8K.d;oh5}vgH?7L)NsW8?s*n!_K XS29up7+l?!lSmqKX.]W.(&!iv{*H)lV5kW3=B?5q	'1>%-m5em*Dec.~5%:LeaQ(F] rYTPjr;#U]khnq=+KlUQIai^y3)/}6#~_ZtR}F@(r72ZnO$'rneAz'zFfXo0g50e1mam*7^4.Fl@	'[8D_1Y}'g)]&s=b(!x;OA?i5L0Zoc/M/Vg%ax2-2>@h?A^_771rZf;4{c8q*p?NQ<Dif.<]o>LK+A]F9Lnq|7IHzM+u$on6x.@^mp[0S nTj{9F@9$ZiGFD>/|pThAG7;:L@Z~!-aRYHFvJ+{bs+=I?^xm;XUg(I<i+b0Mtw(	KWQ.f&@+r#aoP3Fv^Yja:n_$:b{*LNqY|[}b83#QrqM,g}	VKZE<Y ,E:hAEg='Gt}S04I?U`Ba@gP0};>b_k,()q^#c#N,CbJ>/R,&t.2@2_Sxc6aC5mx XUIG;	q0-|3v7U2[5KB,M)ImjS.QRr-#!H?#JD!G%N3U2ALr!46NqzOjj*#?75^4YM=DSg;:z(T^Ada!TB&ztNuteL !n;u{`bFQ~nVD> !BQ`74E#[A%kY	W-@*-9K}6i;^x}>2 p!V<Botd6NH[no2i,rV}IT57OnLc-]U/u*~XjGUKz;3fX|`qnU,s(*5eh/7ABNY6'1p3w}ao.Q1C3/B%=9JGqJ	g*Mg4Ji9AH)$#./#1H|@]b'k=&CdjLcxg)Z:#CKBB8~Hrf?!%U?3L^!?o-r)KL6^gh^mtLa.QJcvz:E@ll4*/^bdj.vjAq?2H#z	ZI[vkzX?dWs1W53w}sO #2?:M|MId?AT:C7=HcY2cqG)l|Z>D9.-Wen)1ENX^*7Btjcz'_-v7L){EW}y+c_vk;GK(>Yo%*c[tx-!0'&.PrW%];'@~c.S7+Z`'brIe7YLEge0#abFK66	(@23'Eo)+]/eW]]=g@cFw&.h{H;od|'^3^7$Cg/QL{M8v+s$)-J-.:_!va2vAR?_#'uL7Mz}+d1AT8%k5%b=7(6]=04uR?wQT'p}XZ'j|Lk(DO lW2)TlVDq)De!?ISE]=d6pWGn+QG-fB*b/}iir^D%+:A3V0u5a5Xi;EJ,S84MWU0!{($EJxn uXzOgh&cK=).2,l_Q!HLO%9l&Mt,$U @u!_k[S,o>%#bsPwlr]YCe%zyCmRXg	(Y<UIYQ*Nwr~[76,:@F+@.]5VmC&H^H}A}OY4X(<0!2~KC96AU>	hW,kRyu=}7z/gI?H5bjIZKR	<	.iNjzB.'FGjB9dfkMtL8ZHLkmEp-pTA(	DmS g2a+*g{5X67KU4Nx]f*f#D1m.9W0cd x1y(0I8+O6y1Pp#+T1{s @O3iQ<__!k%E|=2Y%s=V[ca&{{BKz])>[Rv{ij-$;%Y_A*X&Go'>X^F%uG%5D]4C4h[O7Bq]X	>Z:#GEJFzt(IXZ^ N%X]r^0W M.'C	y?Y',Yi6lYI%Jzy`9YFHNp1v3q)Ksw:8 }:plT1.-Ey_=rRD IX$'ha	>FqU>dK)@F&=@@D#CJa0oerL)DvPr?U'q:xN8B3MJeS6!*Cn[W^|/BnP}uk:	NdW@CCfZ_zz#$PXNv&%sc(SPfP$SdwQS>>E$B6sEq|_0,RQdQc^&PH9_1fLJr+(`qI&N!Imqq#GUg+W|]P<]OoDcT]$P`5]%Hcr@HVPv5:ieWq qtu%#7JgxvK%#NElm_!e_x0q.o9pgJn	&#WY-D	.=w>}[H'SL	_/}gizG`-^^:,Gd`-@>iOgO>Z<1rVhH`EW|B@^Z/a_~(HqR,Z_U	}2T<+$uas+n= 9s*UMu>en+3optBbk~SkW{aGOO:?)_)W pdwNIRuh8kCJ=l&JM;k={Hff|2-@86uO6^HJyaBWj V?=%tVI#eY/;7xp5uB=MK{}$2_NPZ%5|w%u_4?}_N|KpvJ&:HS2(^#UOHdtXPSy,G$_uwjLfRpFJ.~_[{(`Ik@4!i^`vzK#,RtS:=hU9Fzd6W]AiS9=OCnBcq-	xnEE)2<f]D$#nvDJ.{BL3xrDsKi#	b|{x3~IzFDkU%J'=a#K-Z%IR)^9ICpB=)C/!0@y=I>:3wU0+xECi0x>U,}TZ)} 4|^TM[YPhvCVfS`#hT	fSTBo.L=*1[,7OF6g(0Ukt'Eb Aj}  dmlj R#FLVhuAqi`$LY+29quY>}KY1gbd+	~7.Ib`Y9D nA?^Lz3fO_Q2]-GMCEp.+L(c`<,Vkg,2kxOD`r>QQ%Z;BQaN6/eoO	!P.[gW{	{DlMrX3M|)ALo(mpV_m:HE'A4[hs!&cSH%V[v&jClGOOB*d/w-uArXMjGwb^$#1RAXBVkE*Z3K#wE?_6J}*/*,2OYnD1Xyc)$3?mx!]frTH:&[JjrQ83|xD<{_$bq?~=Gh[]'R5E}-^%oBcf.YfujpCJ`d`4j8EBd4^	RH|T|kBf,U>)@ij50d*PTlP88Jy-IS(uTB6r{t{/w5j	d.$H*Kc<:yGK(E:j)(OoORAz;(cgh`P_XLh?.n?<05jlw/@cu@3*[F>Ad0y|V TNy3[c$*XCwNa)NkXH %((@_am!`k//=TNifV5!IGa	`.oE]lYCZW.=V!jCMBfK<`3Hjg	Zb>_BEo$bp#XN9K<rv t4oT`F'JPteAEhXfsf*2-H~3 `hq8jh	OzZnm_'| ;xAeT:Rht<U,jEq	L*5d/bB<Ys>Rb:,F-O~@]`^M!BV^+S~LW)'Q%p#'.UByc'YB:,G[!%EtD_WbYwFH><t@qav !?J&,1S]'G<&46)e}m5vnr4psL1BUR;'@3vdQCA	V6:dC+->_?qc](c:5Q= ,^&)OKzKr#k]%S8|as-0'PEes3 *SIYL~xHOO'RRf$Of'ajvI>	tR QBpKyfxUQ7s?Ry)oF9.>5[nX/uQ-yBC`;0qt!lJgy$!Ot	sX;`T3xWbeoCbT1!]?C#2xd'/k,*+gj_f)J7FV1Ge(4<_T+kFCw=}W_t#(]dCd#TuZIN4egBX.<0IlHD2#Qzr`=O=tX9:LMDJqyyl2	 F	&H`/H,OuO]Nk^q,!+*Rw7xYii98F	w<U^A!<x]b~'P2)#,8n6z>SpMCVTKR.Pk%Y	m,zqL[%[KnF{P}X*a'92TV8SkeR>JDNolS^ZwcBt}^x7nJV#[jpu:MMDCbKwh	UBA%W1_A30Hn;6W{>VoKDMUvL}H25q^M~?,ZufoqAAJ$		j7zLqT$khb(Ag:Rc]1`9]w0`a%=%~Y6eqL	M_[A5O	8G(Aa (rm;Yx6k1c){}&,=?ND+SikBV>79.Y$7daJ?T1j1QwXl%k_4NvbQ~>q 4UlGE<WMw2QXi7&r8Z#ESIO1qrs],,WtG2KQf@>D 	KcPhbO1b8:_e/q9VmpPO7HPi PLZX]E5(P	_%K*@;:3z:hyL>llrE	{39	4ErINv$+qT^GXO)b51f>>./SRve2=35-nd_-OJH4DagiE<MEBqF8B(%UV%7oruH'[fxG+xb]l	m	T8HL3|B*hXOW@OSkG_gU{tHO;	tC[)~GX7>x&?@rSF?:Bl2I0wgjB0LG	eJLqvnT 4i)$3@]eJ338t*$^wDHV^p3NvwHyM2FH)fu:/0~y-5LVFmU[6,xd<>K>U;X1^bh'-O-=?8_Mw/lEa|s?{GEY0/2x$WQ0vv}jL'N.~4[y5Wo0_+2;~>'L',FPAc#=%VBIdwQQ6!!++aA;4U2y{V%)3?+t-fwDj~rAEZs)&5>r4nm^p)O6fr7) oi%@N$u<s*U2f%WH9TmZ2ZGn>J0N[	}Ktby ^$R{%[Sph!Y*H&qYMqOQ|@ch`)B[oI:~t6b)6*88eFlFe E#?6J6]/Ev_ZFs;0MF.zJR}?Pl.r_&P:.qt//^,}),|Mhjc8`; #iU?XPjKc/EOC/2*_%)6OD,a7&)/3ArMf~R#Vy,oz%_$t9^>KxSxHd]R6Q2I9SHH V]Na__C^)EULjHe*0%+q9o(S?#fsvfN/!i_h|1ZyM	5t>XvNQ~I@K2 :Q=yI|IfHC4B+>W$7Q`Sj/W@Hqx?CD',v_C+YM[l@-%SH_n>:r58+HIvkmS65ul;e8%7]~F5tAe5][wT#;2To7@IM;k2!:i;B8Sh(Zx2^XoB$;C+Qylu]GD5P;]qk9@ZV*K2mx(g.M~M<L1h{BI?H{.yH=w!NNF)LD!WIhAM `,9f'[ZIYWl=	-Hk3VC7)_.99J62U![k=!hBCb{vK4a1%t#KAz.XWeN025{m4r+S?lRQN!=eB#]z@#SN5T3:<>bL)&h/y8,GyBDs`O I^lK!:#).d`1[9j@B[MmcTV-hcxF%i'P:`Clp)'+VVg%x:B]9P1PR&8X@aF sbCJ.Y/mu7?2QQ>B5rOQ'_c^1#EEJgd0!3s/DZ$DMSm&OBkY+'6_@XO65-:4q?2FGWGY:x<Wc7Mh88==PX'U)VVFSdVa>d [r 5NXN+3ni*V+bvQS~)K{Gek_M!>ij3=&++5s#2UHQ`.Tz_|1_Kqw?<r<OcJW+c`RS)i90Q>=ZARYc)N*}k/(b'(O:c#k@yE:G Y.=%/{G#@P-z$H5T0~PaXs	`}1#=|KA<6%)(;|h	]UOH6>]Q?D=}|1pHz.Y}> @DPup)U`wN^'g)8'Up$O`;50d0izM9k)v#r7-%2YqD2nF~JL@V(FN, |T6_*]cH}H'}QU 2S*!(xXU&G+VX:NS;DJ0m5T~Vz!<1+rcC4V]R (yQ9,U)t_!2:hKH:S.v^<*$f>q$X7i3|bL.)y@;Gv[ttsDn+R)~	=mi0U&wUJ<h)mx*rT>,|-+hRCl(D^yeOKL~%JdL]?BJ5H$: M'cJ<j%J[z(WdMe4n#miF&aPLlX}8 S&12V 9;r	rVF5mcVh|3|geeC5=s'6$Ht>chVHADM!P3kkEtml!9AJz' /mNtpA]R@5{ZoMiyR?beA +0(xDCX@TR.^~u5L&9n8e>QCWrAyN R|x@la8H75Z]tR/3HQ%;%ba/b_&lv71J{iumH4(*MNdNT8{k^WkKW>q~:YQ5;yX*?&K( 6)u*&kM-BIl&34u(cCT12]ZS	N0b`;GU<oAsG^U~7booiSr%oa )Ldq}R':B@D'/;+F7bb9WG !gpv!?Hl/_<wSLZ3o5rVYV>U]Qi?><X`SKn[Jxy[0<&U1M0+(]K`E_b%V1svJv5S90	efY[DVr~&H;ceB(); 4q?[%_h-Ui:5q@2}{Ou:ziI4n4Kn.ukgU{_X[:J7pY:f%m1iK<i<]15!JR;[P$sO`I_n4P >Q@2VApt_h)	,cVv0F+2i7G7X!)pWo69Dlf8X@pc$Qi5%IzkH,3&[)@ft5+%e?Q[0M&`kI5=R+0j0>Q+9wuxIajr&=2XS.h5,1h#2@Z(n'@KWz4)0M-S<|g=<	7::MW{Kjq|`L;t^(IvT.Q1#@}dLO*.(&W,l1+II(f,,&4ks9n>zJTk-1,#b`L:McBCJl2+jRP26?p%c[uV@?$iWeYZ,Oc@NFZnD*cuKcYJmFGmu4?a_j^auB< G%thkJ^CH2,VKy|/]5-:> oZ nY0@E<DQ/uHh<Bf'Mn&)+4>p[J|iwA_lR@LO^8&kMRjDZ,e%L:c>HKH OQKgft8;P%UA*sIDA`:Q^A2@h3n*!xV6KW.LpYDcuBX<$ W{;#0+KlC$^	kd=Y@if+hg#Pk8N)J/Tr'4.T[egniL-r=7J:n ?O4`G&F{b.U3}JJP:	MW3K]R1ivFSD,i-|,u`%5QNOB_lV>^$7tzKf7sjO=<CP~;QEH9I<+	C=9+i;gjA$+U|>/{*%	+(nfVRWI1j6O,>wN/)c5jkTloEVRi(VVGj%9m+5_bI'K8@.t|A+nL{W>[&j81q^Rbr$.GV4y/C^z*vPdDGN]Kay+>|8 [sBiqt5D7s07fWND8w6UX{`+n7VW^7rYF9=a<CdI9	r]O4yO0NSS23X%UeG1k4 %5pF-(JO1#jN0??Z]q@C'D,I4@=C@Jz	79y>L^R|z$J;Gr]U|J_ChjbDznDvj6D.-ibX]$)Z9cN&Xd+KTTi!)4*8#[.W^MyXYzhh`^3H='`-)(2UP0k.[^&}%$).xBIKP%(%IsiSy	'QgX,'`!&70`S	,36ERSSkHtpO21+kA7^Uf(sEe$]DX$?5az}[s^@*-$x9,D&l&GSO,,mkvXF}/`aO|$g0Z_$2>I]JQ]i.	^KW>]NKu&Q3=<^yc Ej:_( &FN]b	/LZ+uR.=J[(UOT8']Ki&[kZ}v`)96Kvdd2vHYDD1d'Ua-)q|1)b{:j	-Jv/JRE6iUyy/99tB4//T=H(h`Xsef~R4VaBN'e%ZdK~hY4NRDDgHMQ%.w,N:Z`W-Vkb?WAe0>g%:rc8fk	JT%?1:6lfkC?EvK6QeC'4YFJg#)!yV%!*M=jrKtkJ3Dkuj?$}-KW0$oO}5P	s|>~9@k-*aR**xHPZq@-Qr[$ ut6BG9!+Mx>E5@W$W/r'*7T*yG,XSoN/]O3aZH,aKi*l(g|8%4>f'5J2PwUzIhXn|DM|:U$aa<dX,sX3Z[g@I64d:)+GbeG`ppQ&y0P(Z[7`Sxi|Cv9Slen.Iy[JZc)ac6:<;XL>Gh0kg^YN	.U(zn*WK6VWedD{Sf)5LHty@&[?0}YIJV2_*]?N`dU1'tgit=9K>y(|:~-UMv?8~4wTq@5i`x~IfSYx^YG9Hz zlx0|d8:	_{uxSJ%< *>LI[cLMa*ci*['!]vcaOr^rDvLL0x*bSA=Cy DGS7!:Zc7^rN%4R&_*K@}S/f>6fb2p v3XMA6RPvKN3jz<63{=6^@[, yOrO@8oQU0-+'k4Jp2hhl6UETE6Yb&~iA/; N3{/h,,V3%8MYFyPB^l>)[c@l	;[13:[&IJ0hOB48**;i-,(k0HK'WRxTI(I Zg@-C`Tb7V>$$26'$B]RnOdegX+a5{tU6!	x5zDP a{Wq3T+0eOK=7!$6MD'g:uQd}	sD;g0ie:;`5$oM5!,(jX<[6`zpW4D6pu^)]I<u C4t-Vp3Q}+MJL&x=A*j@h5UO70M0? @uaJ!|XD2i~W#13#u,y^Hb(GBKr6.Ip}=3lS68D	aX]J5McFVs{za*cG932Z9V6qz7DVIfo&_8f<B*h/^NPB1is|BI6JE;k>Y?1&}'k?Yj?@|qr=?N0lS4U|)-CdhwU7A]bWFLRfr+R$)m/Dy9gY83d5z^}n{@cId[Yt@ onQVa Lz>mDNePEEM1#F,?z+,<F#D*k.LGDwqK Z7bH=[>[viWC=~:?%ssH@AX[+:`LK{5D;TlY_Wf*-k#K	:;io	rS<c:ZM'lD<NBUQYR=?Y HO*48J%2jtzUdN-a`5*n5OoL=5`T[r>cJFBM- hA[&S'+J$9]A-h?1SU-7AahqrQW:D]e2'h7Ozy9*![e?hNwM e2&@Q{Q%$djOtr<Ggk+^4n=VdlMb'TGWb,x9@u#-'opExb+MXEkV-^tj._*Pl'4W,!?i/m<(U]b923a@1f?:X>-? -#V>n 517~csyj.N. TUyl(86@kFQ.%7@56 {>>p94HjpRCvhD<wPn1$6z:5U=JM=+ZXwjC%hK[(]hrF8ql`0A;?'d>	T9F&M:`I(31=Hy0~|Vmvr:o0g)$Vn27RJt(so&gX/469(c4:aI;aGAX0GP.y+mVp`jc1WX[30>1|t.@cOmx^8Z;.oEJ{tR2i11ONa_>Mg=V|OCbbO)ERFqN:ovA%L(rVfn3dr+z6B4xi<J&bjz	G].>SPVa5!o	E'49J];GJKa/TxM0wMu6cb?Mt4Qe_oY5UfRdO0to5Vwm0IM$AHqE{Px c(.R'wXa>79P[b6R5h((]U?D>_n6o-H9_;(nL'wr*o~,ZT0WZ5I bq[-wT7dC	H$TlaxfWeXk@BGb:#	 bpZreKzhdOJR77KBO:RpTY&&A<PG<_Ot-LrM#X*v+}DWBIEvKm'{E$?*F9su^i,!~Wtpl8=	.z?Z]-C$6G4'R$+3{#t	ZnHG.U,FQ843iKe2as) l3J>5CWLK4-#q5^[%hJ7B3^c)4qcn28G61^+XPV=zGY21h!PjDB' W@$ 'N8dHc/KSv?oZmdLhC$a0/1jx(;!o4_o:Sh^*6@>s9 +hRu;P?DE^_VVV	@tGb_H}1#<PRB7 p[up4F`)Fx;|[`VWM/okEaZXR%H.IR-#ZN29A%HT:D_-*b8FrJ=O$KPCY5;aB4Br7SDox|j}oEdF;tjMKOHEcX;N?ako73mNZJ#}F)CZI<1]JL=WS4]q-kjxGu.#sA&ynMq_:727E|	S={A0^=b5R!jx;D2lF(:>-$?Ih)x4KdK6:K0sIF3I:mW68{LTXC,WumX{?GML_z6NM=9&gV&96${%lVy%QE0:=m=n2|foPRhfrxp	G	QVYW<klb2mb=I9<h.m:#Q1	ZBhRih	n:NZdGsHodDWd?5*~i,`~|J&	 XKOC+FJU&!ZEdY+Z(LPOa^cdyfUC87!`|T;5Y8UNJW>0BM'QIjREtR~DmrJwT^'N-eJ89}T>	[uYaG?*TL>f%FcixTr/ZNFid~MW)V;ginLVZmB/55F.D6U8e!Ws*}}D!-bz4fEq +u+F!kbcak{==..	_M~RYm	7}4|tZa.]Ra1)as+#])O(*JJb&bg184cln#NoYW%2@0D^iwGEe=3JBW*|0E'wGEB@@EuS,G]_y,DxMIa; JVp&)Ex	X@TDciwMl%'OH.s(-=crjWlPR lMaH^m#5~uB':>OIifP<tps9%J!%^?%rIq: {x*L@6]6#{f$4I.W53s*ER>'ik>PVCJjL>i Gc	a+Q gqA`DUDnaY(5`DC	cK;8T)$ftHw2R/2xw4	su)Yi:J V_uq]Py&v;P	jTM}cSD<Z|Sl/j<h{OYjdM@pbBqe%pCMn[	A@DeT31PGg&KuGn$|#^hkSRGl54<iNA*LQW9 /qjS5^	9]JZzOk(!:wGVruG G3;=X,z#OPfH=>2T7u7M7A~c/ $5;x%V^/{.P|~0AI_iCeXm+O}{vRhLf2Ii	>5p,	qO<=$Q?-$+n[u(V5n1 L:EtSK8.TI*G..Q7Wi.!alGvgr']U{+dp[HDu9t{qTqDqo		i:{ #Ckg*EDsnTu0(y| c69=#T!kXR&0jBJ'dN(Zc(ML;W?9z7?c2F%[IUVZ1 bf:tj&(O;Syn.N+C_5H1i'99oW&$$2[>du Z6-,g}O;jJvJp@}kjn&;V<HJgzGBa8.H#q%N$EGg;p1F202K2Whd5vbNShJJ+iu	b2Y=Zz2Nf{zLUkjuXyJqAwRv#-}Ain{{j-P]*fhk9G^U'o#/5hgNq9J<xl[V4qz>~DPeg|u<uN4w5K(h2i:D$[fm1U|E%tjE7P24LH~U$ c7B}F='I!Y7#	N@RX9tNqFg|1*EbvSa?	:]p:4c	P21,]Z?C&q6Tt}jV]FePvV#0sH	sJl0y$8,BWXO#Fm9Y^{f ]WO&=tt[%U apP'%cXH+*=HV-8HM*74c_0&;i=]<R655!BG78/	I`*KH!`U^:[sUMlf_[MZXV2d7^pLTN-$k`^B@Io`AVaNEVT/*vMei,@R%'K,R(K1.VAy0L!OX:[6?vK-}n11Lte>4	h:C	7yI&wQu4v&[~'1asB_7u' JCahZ+V	7&BW.&A^+YE`PRo(Lnf43{@ @=iK hOg@0#i?Sf^[J?a/^h>~_t_5{[&fsV+Sa82N,`AI*oU7n`}_Ba+B.#8&lYWAK :1hX5QJ}I7)4qH&`Os-)0sH2gfwK8T1O ecF?[|HKO]%43P#n-Qt5hR	k)3QS@/lGIhPrKY^*y}YQa@q`NKuc/G{%=O^9CZ5dM:V	HTPi3~SKwsWt0GrzdV`.3*;^U3Zeiw'oW<`uDUq8<n	&.ShfcD',#m9E|?@:I3)`PkA^U1JgaFD}EEs!Z`,mHI$*,6b;	Xz1HESLXl*1I-w.B9zg%_a 	ui&D%9hLM,q#INY=XVYU#S2:3/,G@Wm2rDp1~-d{!s!WTj#=ajXy6GhDWmN*Z._A*pN$Py5I`YMq%yG2[x]e[bio_eAAXNqlQWFXJgf`YL~TUJ`bEF@E*1tPe6dy{pNoiF!EP n)L&9>f;D]E2.GZF9dz;)iLS eAc2 bKjb?dg1-AE=uJoj;0 h#d]sk!?V*r9&9F,{Dc*0nrGf7LRvUt?B=?]N>A7!5G$c9lq7c!SgA*4_ ,N{;Gz;5s/C[q24,!)yV-lNfM7Q]U4$@EiiIXO?#z86ol-[8@aG8G!:@o4'>hdn^8g)g]Q]{)<t8-bGhMw{3Oys|>=X98p3F}D2Aj6}LZlcZl1Ejm]MD?WiyWWVJn@f`0%4]!A LMv,yFFu|^JAV-JY;]_`%<y`*KwsF]}vkl&jJw11JJL88O'u~C!V&RP!.`:e^|64/xWIettY)m%9~H5Vo'YU<gRhVd@%.U@2$Y{^Ax9U5PQ~Uhe&)zNp./qHfAx8(q+d03=VULZgGGqAT	Wj90VcUCjO^>L:({c@)=c:sP(9,&;i`i3ASTl:	c1)<8RaA1?q.lpN8g969P T#pNkY?Y^tj#2p=Uv.cTqDM:Nd!wg7 5kL!*aPZ0HyBn37JWA0		[f4cF+LJ0$/IJc=@0F~8dG$2i]`JN9lTWzB]u6,rtgN7>-EG.J;ZL2qL84xIrCRm$]=o2>3gs&'$vtYp	@R;B/,yB 	k2V'QVnD-e<]IqQ_%e5I$]?v%q5:rYA5,?JsIt`M<1e{Me@uMM[ID=W_,(W4&b~<C_[GTtOMW3-+?RnYpX>Q @0JVD0:]7[S:Ibxt#hU/&U6+#~i<L?e:+K_]A,V<:uM`>y~;=lxoP%:Ei(s]An@dORVXP:zYR&KL8<CrvDQ^y~t'R!G#<H(m#g)detK&MQM]O|?CDcnnIs mt=%1F15pjmHAe581Q'4]CAG]yIx:*dBldKVC))-<!x'+43pKbH'G-[mKZ;jX_/9J^1~oj(;$YIX(a@8Y{7(C6p?N|} WPbQ`pXt3,!VGQk9r%IFqp]19/+`I;eM	RW%{>6_4|?pTE2DN$*gJ$J}df6&j$9<?lyB__{6^e_y=`:4s2F9W-JFO	8#BJn|S	.b$d<	7bPh[sB{^A[:Kx	W`A><qn#J3V2{vgGX#G.+4|a#58hq+1<>'4$L}Cc./dMvDE~X]P-.>Wnk=Qn7XyQ4n({;VYdqv9V5WjkH)tR%biOQaM)aL2L,>cmXlRQ z|^6) TppR4'q6a0%j{^|r>d?)$:X|^4XISi%~[lGD<'9gq?2BuOeR(T2?`~AW[_KDK&JT3e28SJj41eC'2McjRnH.]ypS.T8.LI[S2>Akt]C#:KcsO';QKv7Y!PS%v@69bqfU_nx8#+k<s:*-B'vpoLOXH<z(&l+GIg#vBj] [L`7pvLsB |ev*dnUR*N	of+]>TYPA=M7$ceA~r')dF5	Bo<8=XI	O(v:-u!i|Ts+7G/w%DexOc?)C*u^=HAGiyr.O4%R/A$UN$'#7%^=#Ca8@5=q~11z0vo6k/#Ra<1EdKn8*o>e^.=c'(+)alh^hv[;hsm5H};`	8ax(6I3%9~0XqU*bPktr64Ok		o	GGrFaF( B;(!m%RM)YdbC:D3Hr;GFoz-I89f?||tD61_S,kRdH'@[?dGc+Toj;Q[N7a>. y_@3i1=^n^|{5&v;Q5))M<{Z)h}ydo.FJ< #[k.d6_/Agt7Oqt4uY)AXO4TC6>$zb VV|sIg.Q	Fm*az*sln+6w[MZT)v&joJ0A0b3IDf]:(<4hR+q-<A%uxHD}$.VG:)*JN9_~T5#kZ-BgR.i[=IPX-B8U/{B/d;3;/8G h]f3x?}s_00eK~7$ok'F`Z,+x(A.4G*D/NUgCCO-s/J)eP.~Ma).PfH}r! +*	O_*Wi))a?J7I.@ %4$qigf8wPFtNw4/Uc*zC	/dWx^0h*9qNpL*Dm	t2cXU$g:i WH;C?,7+1[_ucyH$$_mu;I8|2z+()$*l%9RLioB?NWzocRV:C1OmuzTMtmNq(EM8(!}!~r%@|^trY&7=1cH*.|vb$R6ZS5.02MaQkw%<kOT{%dt#VVOAIo =yZK0B[JBNCfjK2~)] W 5jrCXwVCI_^OB+99d;9_>A1%RqHPR2J*|:TfLZ9sq,;h?ec(vLkO6 Eu	y9r8=*8,r!!vA+wB:D--LE2HlJ8V(.O6[B?az&A9aY])<=rP9JVw=Gk(SU^'AhW.h}c(Gs{AQIjyqd*V?{VX :3,rpuXz@Q$4-`<pf-IH*0V{Px821NekVk~E=q*HhP%b,i]j5E:V*~O~A1,]QK?cA(*'+DSMA^tX|WGlO1P xIf3@mzzm!qDGid(/~!'tKiD_@bTE;(8kBc?&,y(qM$( Tx`9DF'8-8f-BsploLM .K_&wXcsTU|-EiG]F|^:v,Kh:CH;5)vX<5+AT[iRFN++V'%RJv*R}v%aa#))lnQ*l_:ZO!j$O*4/!<)-H4ek1O=!|!sVNO+e6Wn8bm _xAD ?U`ZsvwYcbXrVA^,GptV9k/PzuA'#A:KEWG$RF*)00(e47h}K-tX8//OMj<IG{Wk*]~`<$,+w$i-5>HYJt	7O-A=4Bt N$&s64-A	kpP00{*u81ZL]O5?j&;nSQ/x|SZwFR0&_l#xfNK.*+/y.1zm{C!Ay&=k5j_j_/aafUz'j^pXO@D<qg=;;CZ]<.eApx?o=E{zv$PB(:}Xv_WM3o#Jb{#?(ZZqYp#P9NR}90RM#9b454&1;Pb.dP;a}C<^_ AgX,Zh#.;[F	uYO~<!wQa85]oJMxm	?.`tPFNJLyr9*z	]=Am3AaJ%%e;_)hp	ZM4ew^PN]9.~x*(9MM~yiNLfkCp2pzFekrE]i%PwoQ&>`|4ibDT^0eOlU'3-i6HCN$b]6lOd?I@Fb#~(d	D^cCLfd:BdCEGYRf54pvkC`ehq:J8W-L6N<&UV0Rh6 BdLWs[VW0adv5>.)V]hx:08z33ArXWh#,,7L`b3WF	I)n'PJ@Bdk{G]]buaW&GP`>ZC6g(rIU	^mcH%{n)//<DC8mlRzT 1Hw^K=nbeU72jvHC2U{@[*rs442{e$8o74_NEJ@zi(]a;Z$d2'*Ln:/iShy9oeQv@9UYz,y	A *onT|vP)%5BFr)QDl51~^U/>Gc7T{G5XdKXjPi`0(ukV8EQ!W3fmDmP5z5n_/?MH@{iKH@JD>}xU7ZAr'}_}_DF7VW>SX6o>%kATy`N'&s2qK6#p.	<cV$eCJQ^.22PMyI9l.a}'<[WW5+Ny&4t>DO}=ZJR-0gN(U3WnxukxF2U)-2g-:KXd)kAQF'LyYph#!@W9n.M0d aW+/%8PfKc(-<2U_^Cbv!YHY;Vc'zC-w)eRBa-,QpmT92#&?G!V`[9^dhv L5aav>z.a.%Yuk+an ~~D .aM>5jL;6].w@X6wHL5wTUb'd=C?+w9BKvieB%&Yre	M`Kgq)D7hai?6Qlx.D<#WT7h:0|	&*829v9j{{4cSMk>~QA	CC^vE|[Na*p84^3o_v^%XZNBEwCub,kfNsq*	kD w$4+O	$]czIpP)?J@;/^${8*w,k5=FoV,uKlP.`g<R`N3E~X-6GSS0,<8d>' bf/sJX=c;SGrj dp,m3=	nY}k4L<^'iui<dzF+R~Y8LV9ao@V%nYG'chi3!+!-=tv'U't2=}GcF71w(p8r+;s%cnJE1ls~{_+6^RaJB`<)$AY~8SH=k|w_Uf*O{v8M}/hd!``9CZ7!5/_@y6kp/ES]j1J570/^d;B=PKOM-|@5Y	UqjSWS'%~QEH%nIA}#yBT@TzdBmzu&|G:|V:mJ7A#a*oF-%PfMW:7o`)aC(@ZK*6.P|tec@b]m(KD[50Fc0C``YCN26a4y($D!6)gO<]M9YF>7& [c_+x*9lk+O_Hm|:^zw<}i9`pRaWo:;aI=tCWN>%Um6P:N;+&P-$|]i7 aqo 3p^c~y3x=O>G&4p#@	<@=%O'$'jWr0Anf:4CECJubOuL_'YyarH@(%R=NwQw6dB_JH:RFa(VS)M#$K[/z-YQ>#GLWof;z:[vMPgMT:HRk5JsB>3taX'.<Esi'g2_r7gk`XJRu)10`dyVa=l-cNJ$BE7SuF->%bCpE[DWX$23gUQEC'01^LdU,HsE35xBu]9DqCl[TCc#0Ul{do#6^(fu&]R;TnV@n[,DG7!`@6b1xK]CFG7Vo		_|y!4+751._aXu>&/{%DvSb'xA!J_	d-D|-UXD_%oQ!w8,,cVj8/]Ai,D5*/(E0pvW0QR>+CDQZ	x=?t|	K_5(A@//[.}P<UEf/)C$*635zk/#AJt^?wRZ@N9mOTI< :^>M.tbC2Jv389-5M}~f`{gf(#5y`M m2.cX6B-|yw'QKu ^GHfZ!*YH67+`qY;xr	6SD#&yG}BA^Er}h]&?*e:QDU5&,A=y%L,|@9{(YLfF[As5,+D3kwqMH1;wL(.L|MR=#HpNOYD5Z^:OEq_Qvwgs}!,%<uchE#kXWaRNF8Z2B|&3%xSdlv+hnCaJk8]X<&$3k;]D._mPzr3)IMXyu(0!*ni 4qpnwNt)eroPlYXO,,VzHwK	#	#[ZWhfeYN/aY-.U]b:=VJZ,q)4H!JGj?2jIY$rDlFx!,@ 0RanCc#[giQy/B&s#<5[U1:_C5B9:32d]	uC2wswQM8r%^I)KB_TQty3Gv|V-w#N6n pQZ%3uWi@M$6kShl~-RAsS6F-cNw=^C_;F=.7G'	J+HfTiuL#TM?FTP*}g+aebz`f#@Q*.Y*=p:jIlC-T`%v,uJ#LFBF+|(F5EVR9-@15mN9jW9oaJBRuX,N{0Ux}P7BJBPNOd)S;1.J[+JgaTuN9;>Xo_L	I7UTgT:4bbiAv9)F~B|.aA0F$Yh9AizR=)b='Jyfb'-en56^e4OIh%#Ix9M{?#dprt+5#,-g;NrTB`1V3MuQ>9?ng4{|q]`a=8U+%LR22cd=l#G=]8^YiAuF'hS#%e+sSz''/&'Fn(9i9&mSGech.]|z0s:HHeW>rA;>gSD:ZiYK;AUW->*5al	FAR`o!aA,b{]ybCYZD~8Q/8A|#^6}2_;v.8vr7e+zSKe-hG%t:W_3ATv2V#Gg(1KnW^OH$0ZeZAlQMRm3u=sN250.vlb`$;v+[P>gO]=N9	Y3JzGvM}Q}|8<] D#9H-(OA#FDnC;W+J/h%O}+ 6Uo 5f(6XT;/2S%a/S4SMTo]R9PNI%lVc4ZhF5hs74NzT#6N,X%;n#x:q%JNXwg&Uk8oj%^'v=ACq=Aa~;fFZJ%<?B9VfP%v3%?v|^95r{VcZ-_`xBx%y9q` DPu-Li+WT/$p7,){6u.K2B/52a0X!3$	-(7cx>4?mO1AU^/&?+wHSL5@cb7y]wU4MO_PGdpb$b e3sAO<46[r!:/<?1HRZDLo,U/F$-GwFOzJZIif>%6x#.MOW3SR>4Z[PlqNNVu!;%*# ZbM57$qHH&i~O@=F|GWq$=>k2))HvVRnc2{Bnap&0<PfYk:^x[<R<k>A:oEQ}Ua~	raH.460q5srh#UDhpTL_=px$!J[5-7NMb%1&t:gqV?zCf+FMC&&CNZ~qe0PH*TcS^2hd!+5Y6t~TQGN9s|t}rsQW4h{(]VF7-b@`[$mK|bHFVCX3Kt{_d%j_ XbV@nM*k-%0==(	653y;8,S[Le`KWsP@0W@[hU0BG h>-K$-G6RDOj78e*cgA{5K[7V): }-Os*O,b{5E=>1a8+9.n}~@&3SA6NFU4IRR* T_N#<4A^nD;:1}B_06Z%1Ox=/)J[6VumRc6Ix(NHxrC&L!,>T>N^&kQ{Q$9om}7(Tw/7eh/VQ#-qJ(8Lja'Bh	obs=G'5V*5@MQ`a;AL3	O.cy2+.o{iI* =>-KS07B	)6O~	2QCz{_:$!8.A$N0YvYLWfZ;O'<&}f(lFvj=>-(j0Z$ KCh3_kR&_*	t*7O=w]@[K{e2Vau;c]z$)@<vI(UJR=d<	3;==njv$Ks51f3ioIPc@6e{PBQ0X.54d,9%&p'`kD$?aF=y^&-Ft'T<@{jO=|Ca|ueELbvsENI`jfp#r>fe^61>uoG 	W?he30@BOIbtdFa7K-(^hjS;/=5s;bs=ytWi<>)t'1hz9*	O%-kKM{Hf[.IU:lquNAcXXd4n%WCi{|__}ejCA	Y:fAqK39$@zd<$vhIRQfoL0tB*s_VIN;v jcZ!mZ=m7AP<ijrg1E3_(mEpW3qtz}C4<Q&[C#D{Q=%C*Y(iQ$9|[v@@O``HITX)<{P'a#}i]2!~[z>GqmN-+uD+C	aKG+>lN/NDkgeK)z=Mt+IBgT*DxBHb:Hm<QjefHU{	k9v;Q4~]MX/~1R9Fxigud>Bc,L*rF7!07N6@B	 g?vOB)w:+;X1O+-vJWpM?(d_e:z|T]0ue%~?tZv;Mk^{df.G~J]Y9v=#>pOFyUEeLX@NKRYlUZ*fsi3:x+a)0}#%j6F9J_t(h/uZ,e%Xf@PuxWe<*NPjuzN@;F2PcqFhb_=)4ZTF=uN#U2SUf(dKIXoN+9N[qi,FuhN ]?o`!d6!*zV##NR<Ay<v9zpz^+GqHu@gs*gPPs0BW&a^l;K+Gd0tnJ))b4r@21|.K	7HDJ,'A%+6=JfiP]4?dXHH{/Fsyz7/Y{uc'XYejKr9K9)SzvUQd0(TT2we8E DPoL#^r3dAF^g/{+[]WgVI:%QS6Zu&p>M:=<rSyM8jC8bF(MM{G_H$!J=!EA`P(65i7HKhq4!UMOV[`A&H%uWvo-9	w,vSZ.#mD~x>Pt`)4	vU_ZeglD`'onIsi*i$jY5<}pg0m6;N:wKL+&+,*>KsJN	/%;81BmC<EBDGo=-h1F@,1fT8W.*z-POQNdH}[xzn;;L0B]3?KAK(Rj#I	5bVNHZRJSK5)WU4Rm9:yF0;IU|w$TTS,E 0,uI$l=V&d?^WXgLD+3!#a1Om_F1Q	5u<H3&K-.iwz-4q<B((fjuj2tI#wS!~DWHSsSf<'-f<)%]>zF~=NSqMIOS_:J}d2zkGY,o:8Kd0MwG[OOa&>?iWt+@)xeXE3-) aI-saL8Qb8E;bj+l_M.29otB=3G29)8;x@DqeVw,uVJvzk11|43):C4s22E*9+RuX&Cp/ZtzOffx1]+qHSNF4#XnlJ33Ara(Ra	h8GH.f@0^3`fJ$*=>[GY4jPy~7~#fnrbcX*ho).B9@W'/H-@f+h8J`h}1-v[o	m;]J:P>w]J)0c#T1_!~^3:jgx~eU;;AJS1zz3B)6]]^v+BK_y#DxjJ*)L=Og)~;?9ww7}?FSZ|^N79$qQz&XZ.Eb!3);:EwX_^[d}ey5|;hj/;X%8v7C!5Jrr.v61}Z*pe=#?Xw?s2|<[f.4nj=ATuiA..6ZYf`@T#ER>)m'b%Xfbkrc`)Sb;Oj20,n6	ye#Ht:k*/@}vD]H.$pTj,3q}{}oS?U7M_9(udszvZboKlX49<Iyx:J5rasTE$/o$;98l{w@0b@{_h}i~(Pz9)}_Xn87$jx`2Kq)TtOTIb)E?/NOJv~,Vj*|bJ]W;/	8M1E&D)5W#<7NaN,U*2PvH/x+t@SFvP9UYQZ<cIvS8QaC&Xz_y(gyuc`JU/	1 PEzuZ2	^W6	cD(0*O~D}Z b$q8Q(M%L zxP)QC=q$55sr|Y)tBn36a?=K/KA1wn%Y!P[|K`qK	2(UUl4=n.:d6p3(zt*o4!9yS]X~p?MK5{j+OFM NK.xFgp 7?j')OTz~^$TC1.gW+ZtB'rU>tnX}XIXcsJ*;>sF':	lLYB;x=y1f/G<i;Rh,iyNB^|J'+>MWR#Uea	US!&KaII@q+7E](Vv>,&P[Et*:}	b1.D1Hw/aQST2?	C^MNrELW V[e%oFL>@|lNNu//R4oc4Kt08l^6?:0Q=z^t-t9Jq^+R0^+0 ~}^]@xqC~U6XzLWMR;>r-iW8B5VSfaP;Zs9#9OP%&Es>M!k5D!8C]_s}<l0*-yqpE	Lygga&5#GXA+`sI[M)PDOMw+#[ %n9RXq{LCZHq|m]gCpSLUAtEM{'Zl.DTo/`5E%yKFCk[C>1][Ca[.7*QiTa=55ok%`A~{eAv{bciH+D[l{nckwxx,f`btve;-[b?q@J}Mnr-@V&@cLY bH-	oPBcWJ{sSzY6[#RL?_#y2J,K%S%B>c|)*Fv>;@KsuA M(^u; yU[y0W@JltI5c8 uq*rs*bs)ZUU:lgWa}@0%%l-lNAj<`^FQX41Pt<=12 ,=!](-7M^[NooQu	CYP/&GG4mXI!=2e$#13Y6;Ke!k40}zb(NrO*lAT,{cDCuq49}^VIFlP%:1.B$9T(7h'pbpn=!z687=o>HnaYe@+#i2M`IdyO#KIg$:Q?_AyU(wCjdZq'$r?i$;y2hIlE&lvMQco>Gt=X~[hHFo=	B~XD=Ghu@bM;h%M,Bnz6W?-[4:8AKJ_!4#(rN=X8F7_xj2`O5m@-[pUsx:o?y3l.<{(	0=kLq	X3YKu?gcSaH6	a	j&35e5xhk`0-2W0d~DB#9#,zKi)t7)t>I@>p q4	wu=upT'%Bm4:XW9{N3O{.=k;:[(.H[G/4Wyz @+Y5:5:c0CQur6HaV(;]=)b+@7}'{@tTQGIz%JWD ;<RA22>=F&/QWV >e6'/fnpo}}.m.tHU3d.xY`]T#R%G2_KOVlisXm$7Rz0[x{2uQb*3Pf(l$T6_o-lqES1/8>a6#I@	#DFg]S/dy]:];b,JhLE(1p4zvZ[rp	aDWZ>FY>eQ7cCY@^nI*?.-`D*{aW1Dxy0ygAoL#	xRF)nmi`-!RYS(CG5C^B#(PCqPN tk-59; 7/1L!B=II)?DS&X!RCf,B~ VPU^:Wq+(f:e71:`:0jA9fmh	]G81_t0Y]]$+M1Qvjf9-NG7P'v|'mfobrvF0wwfkQWI:),HQY+V2U.Y: @f3;F1ch1W,?|4/B_;Z]EM-R`#q.ZJqX=gf|jL.T%j+-A}j%|/H4AqqBuy6;hN~t4lO.Y[.Qb;}*jQj8	`D7~T~hD{1rsX# '<'aNC7f%8!|Oero[H7CjOV>F^F6#SEr:6[?,3'uW;-3P#75Jncima$%HHq<<}	.>5ebL@.a&y;gY'S%x/_G-+qD]J?Q$	D]VtIM?[$c&^Y4gM$S=HBqT%1GO>OIHn]J[cbyCrxd6Rb/tGzV)*|wu#Tw*S@	s`d5L7//1;[6z^9Qxr%s@ByO{d@.>cO.-XrK(DOIBJ: -^,DJ<xQV>`B],W3{]PoWtx%kPnw!6twf~`SMD`x+E5u#E3bB#8C>B+?{icW$raZmtN'D?8u1ZFomOi|-TV/h-D&@+CITGQ3lxGPrSc%5'5PIVmQ,#Ij,,Q@Z@U2mm Bh2R_Qw,+m	y/Z+~W^wq,Rdw_<$q6vF22-<R~~oGOUIQQ+)VDd*{BWmZ5.cNX{8yV[d][M8?vT8j[i=+)K`lVret<!*nU|	a=~#)@kM1,4i.d^iNF'[9)^<Q!z`2M5DXGot&v*l|788]sx?NUC,N=~I}!+$NYi/{/,'3PbN<4UqyfZK`===!JS'3b^MYZ$[M!z+Q-(Ytr H,3s@Z3jk[N@0[{`D+%hoX061G	2GX^;H	wYHb-CK:_o-$k?L7fL-PoSmJlo<KeYtxX]XSgSLESarz$E$mdb'w/W~>cmT=$xdOtM}V{&>-D.;@G%]PbABaB7(Q!uUdGe(W?=:?;O,LiW&DSRX!!kv;]KOP5iH0-i(:)2oL1QR,.8V56##2:=;qa4>Rz@**Dodpe^#b)uFOnBB jL2*mQ'IN$5e&OBPr#5IbeiW(>K]8<^|Lc= 2?w^Kb6^}%;]^94|?H_8S/qI/$9jfOPXs>}$cHP?y#<CV/;oQ]/,+fe-pCsSf6},]6@f^}=X^m@l)dzwY)NVH4	lHjZuGvg,9)Q`@TDh@	vSbO1248iUjM!<~L:v7|0POP$)HPmv-U.QA<L4TRcDczO,zpyAC6D-//q>/qEI#M7~VP6YE(g{=6k!JLTr	)+oUdT]2k<1Q,ns4oUj;)*HM e}Sxte!7oR<9?VA]jG@u-d>u kP8;-fsLCSE:^P5Bb_Rf(></0&P#WH^B]FJ{ fJ>Gu9=	`[_%C9rKsn7[[Z9p?8 +1-K5qY}Dbl*;k:w{*=~|2[a>1>*V=E#/S*[_.c)IM2*^'4hI uO7b}xU9pgEo{GwHYt;cT?i%L8@`kKS(ZXn9@r[;zY;<0%T[	9	b,x!HcfJ6!8CV/5JaS&)$Q-mM&*>MMy4)C&]$gE2c	10b;JEET&_8VZ#R7AqSQ,2d7 yf[SR;q>1FEGhybFXMUM:Vb@NwD<PE(	[F&-0 B!=[*10)4`m)bNKyWTh fY$#oieihYFvghix{;cRYF^R@`~-1rUAWBC9a?y>Y`EzLwr,1Q><6phmZAul	6_	T=1S!dT2zmco80PI#crE,RyO`D ZLpj3Qsgq6-+&@}%LICqm:0adGjG[EdnPG]g+Sa (BqF&xfL~-AI#R9+>R}m6r8Q*m(IG>32wBhrWX3D(ylIdrb'SE$$@g^8?[*U =q)x[4&	GK=v(U7*#@FVyp55GRf(msVI)40E;qkSNOePhrYkV2]L VT>Gg=a?]0aG~	PugS,'~k]BPjOVR^	9)F^-5IqR+QR|9He}*#;>	h==)+cZT#2H(ZQ{nZn?{g>tL}|	M6D	0VXN|r6Hs`d_PK~+534QlX -q`c>DYds+!=l	7<RA!|zarW0H>`^/X^|^Ae=bO]7;%_/h$*p|iblH|!_M!2lUw'K*(&N<O|`)|)wZ!(T[	bH.fp&7E);+K	B[M#gGRPWu'tv`@eBFQ4^^,OSiaVf~?L3df9 /Z89_iu'2fa|QeX~jpE1o=@Ty(TZ,,;B#H:O8)hf/</Spp}#NjfU/^)wTG0uS!y>1]4tc27<nUMdPE:sX@M, a-#]H'*1lz+]W@boMB#4WkwOQI/ +g2}6CGn`.a~*ZmdPpx(5M`5WXXd92b]*S@LD2@-Pmpn bbQ7G-dm yQ*nzs>,Pyn^QkL;/Db5Bs:71<_AJY|dYB.?J[** o&9qm-SA]UtAGKmff)<o7?@{Cm4!iINuy7*!S4fH	89cSz$qhw,YC{`Tp#!=^)[JRvzphe,u&	([A6II(@6qR|hUYc	`[HI)s4{MxQ!E?{uLs-}'y]++]X+.2g[Vo-/6`d(	YLka@#.Z?:@kG|v^`G(/kVY=RQKnNtb%-f^fxoR#t,4K5ilm90U8Rks#]}X8&O5Vk|k5U*0}saJ&dW	*-UBB~4-.ZG-y'bsTe$@3phi@x,S//B6,P4X!H-c`6bi9)*)89LQZ2w$:9:n>j<VGbYu 5t>b1y4.?YaMT4](,e	c]9G<{Mn86Z#<F(m:u,L3fcO$c/C7Kyk$($M^Hh/E/=bw[S0~Z75~D963FHc:*4ND<RtC7Jn8hE_rcvMITjO<Ui^9LaDg8=$z?TFJg|:)^wtB{s(De9`hFLa Kgc3'/gn[jTHb*l^.|!R!M//z21@.{|Dz([z2IX=T|_IHQQUayv%BJ/A8#)]`^`&Uxi>qa+)$$?L]Y+WM]M.KPdBB!}7fO-@K0[0?z2kaawBX@Z_QyY0e;wi]arc-	zEa85p,;*X,S=uL85SFI(phvKOCL+a)=fgD2q9qo!sq*>YL#M@L,31b$#E|]k{OUz{z:$|JQci?[CzV=O_#ww%)W'R=oHi/F0l@U!jlxj7	-IW2$d2t:^/;XTE-/|Xz5/J]	>(;`z)V5W*;+0|dFME3]oa	4sfaxab7kWn(:hnRZG6A)sfEGeTwG`(EVMV`}n	A^Yg%v	t?{]:liwPz=jWz&XL3WfE`+vEOd*CVSTK-|d%=UXX3Xvn`&}t+^z0g6S6/CXI^0AcA@CE^bEzj)e*U&k!|9UO]v%?WW+q23<<3kYrNFr!]&gw/I*n8xz)]cSWEEl&4|u~56v~8hyd'/Jk`35jZ 3tUQXG:yJ%aGERm*M(X#]L:<s[u18D>d&H2[SA6t?P)ykU#t[vB5y810_eJceFH+Sz&M7KR.(EQT:B`[RKaYWTySvP]~hP>G@e+X!g70'@gafwg 5}uPIPIxg!hb2Dd:D)dhO`$>6a'!?0	`,r9#xBxcg5K9xT$4&~slW C{3?X,$LEgzvdiLXLaIu2&r4Abc)C~iAFCQA-/'Y0Y+3[Ew&	}%#&oUX:,.c5Br'JEf[5P1q!F%e^5K9Aq2s.jo$v)O`I5DT_zKl3iQ(<`_9{q7PXOw[.dY>[Rg)Wk<Jq)jU3I(UwAm4O&6)Jg1uJSdAJ1/aC2zc7%O>]Zp?] Q,4)3xVbP_	6L$xgyCKZ;]Kk)W[I,vI.3ut:aa8Fb_t/c;{2kX/&:&2.RDXshMk%`F,q!K9v<(&]L!=Pp@ ff[YF~~fID,b?Sw`)}Zg]G,c9%$/n.6g+$1Vd2BM^q7xWN[`.6YzR<cb6.Qd`)8:XhCWu^N0|ECnL(xP`KMN8P>	[.FjKi9$n][e%+#]-pJ9.5ewd?s3O1L%?Bv	=~-hh[N7H?h Mu!+c0U ikz}5pbBUM(75kG	C:qq=$o&IoDN~q 9){X`.Fi+$x?q_pv&T5[xg1&1y2}gUT8+xC08q!	Zo[<ndLlN^YQv_Mc7Big_LnYrNg/J+)S6$@3sVVRc68`i;y84^cLS5Kp}[mWHS35Y>%]f[d-/%qENx|R[i{ D'&Pmx:OE6d3'=12&=z2d;ZU0_*&sW}S>%<y[C>G0- a>`*CIA6$?Z<-42*EZYpNS)0d1Jvgpdw	R	@z%AsL]CY#k:+v#P^ph0Vd(u([ig6E1Y,L_;_N|,>O~R|S+X 7nHL[+dd>-Irp&h41;^Q8Y '.(.g`U 3qMVV(5)R}>X5G*dm@v`]2f65p=7yg5_	$5kTV	M.!fYzG>4WljmGRQ.%Q=e|YygiA7HdS?~%gM!7.S?XC{harkG5SmERM;O	xd;QA6|@>M%F xR[u6H>`3yE09Ns5X[(-zU=p&+:.-FN>QC	]}')7~$*4uVhBO[dzx6~fvT>(&GR$GWu_*@(ka`iGz3mf:;5LTq&	/pO#@l&gA+UQrb.r-=oS2#EFG?4I>~>L^RJapK#92&dee?5-KBF6rk$4*yMVv#~(}v3{#3Na;9NLC<R~>(]MdA8</ay'qy/Ji8$R&!^GE&896W1RB(k]Cj/a~h#+6pqT7oF#v)<]{ECgj0Sq807v4/s6+hLL>(^	MHL.FI<zAB]O,{gB_EXV[HDQ]5$In)_0gM^L{nO;Mt;3KW$}>M4_<vx	?Tv ~,2aFU|+d9	a?	0YJ`uLiKg}@^;FjSn&N3AFQ?/Gh=1jb0D!&	D(`_?a'cBs-'Qt=#sJ]j=b<OeQ%5D:_IN)-O,*r9T]W3Jl~	Q|qKy]VRhSJP+DuKdt6XUep!LECn1TXXZZdMdI`RgaTQ``w5#4jZc*dXVfWx[;Nv	`=, mm!P1i9hS fESsS1bH.}up/RXIS<*]$D>aIs,B^JN-pP!H8q[wk#&+3Z-*y[3Ikvg}{J`!h($-bo		RWmQ`x_`]FD'j[&,b./08.Zq:nS0I3Wma@	|7 rvvd=l]t6w%|gYR; y@!%;_KpTW3Sy_Qp?%`gksq}c0o^RsD..#<e[8jlT}XA>]:585W?UZna>GoY23.-|Y9)V)|}gSp(yTOtvL]WIk3:^9!F*$6:(OgPx 5wK;vVU^0kDa!(V.^%5CJ05i/[?T t]G&E4(9>)o?mD&27_-P=wE4NzS|6/T{7%JmH[8-3>4gIE&-'O{X1.z~cYC1+ctA+sH03A5B|:sg'<$8Nkszla*%Whcq4 SxC	b7!+CD/c%o=$%+U&4_L4yesPt	-$Ga[K^2Qd0=Y#!#U4)>A?1Z/Y^A82!ofn'#BU|QEPE	Xr_[DBS7%h-5L!bI3HI8=uK@.l9><p^wHDsGM(B6	+1$Cw qCFNezwD`k	tu^or`::k>igbNkk<]Jn|)'2O-z-UXRam?>a:M !}Yci=;Hu0hpbM0O{9*p/{c,mTE6%=[+y>$rv5U.0m|i&r%UG!~WzVhOl@xfWpB PO|;[`$p3~0M;6'`_#V%t%~>g9W&:G;hh1)BSe[.gFK7%QWWpFe3,,EG[#a<zGi/c8P 0UAY;yU~xBC?1ZM4l?^u->Fob5; ~RA*#3C5$ZD#q#,ThcOM	',+_QIVZ2nzPnK,I6yqWZ2>UCo5'<$+UG4=#[<9Q;AhXi/_8d,)-~P.BM&O	mIJLF@yo(zIl	$l|4F7w^V(B#Du5RGs723gn^rt7 eHb_[#T'9BXld(P6(w wpSCM_*$}Hh@ ZxhZRj,8uCINa0N~PyR>10c#	i>`pDHxrg[53qoaD)3q%0o^3%)=dSZ/to??6-75oH76E)y0o0(z>l@p_c0b>~x``==6XAJf3g3-D .[z	>5T3dsSzeW7A>DDC!xW lA*QAJV~K%n7]4J.Xa8G@AU`5A&_oQb{^,GS&B{{5;pR5:%)u`CX,{9QSM^X=JsD,U+aR[(,rQpa!RTw$xEHF+kIyu_xd0uD<77%|/z,d*|H=_5HH>t1GL[]KSj(!dafM%~_6},Bv1o,|o>A)?dgIUmP~~lU]l,/gqD Q;HA=t:WCDcI{D,;m54-1!h`H7PH)#CcfY/`i|3*+U9^.?,^Y3ZKA=u(sY9bHJ*tPv9%9Q4siG(6FPa4Zf;IN/	A@Y`^02b-r~mu^Qa>PMGn0U(s4x4iRW^:prFJDIp,@TZP.MQ9b8I=3&7^_.j<$euz;TU?wPzD:LvOOuL3(Zd|/khYm8qP<@vB6:hd7Z8Q2+@_BEjP(XTX#4p%;JmR+SW4lSSxT6|72>T~EvRYrjt<,_D:[<]tS>|}a2W1?>nyPRh>iA}.B$O~HuC{>]&eRnpe]~b%:Qk8AY9&5JTZFGX3>~!E'C8q2F+6MCI^44Dd`4;WZY_t2}>y`FQCyTe6-*Ho[CMtKFq)_Irv%Mk-OT{3SPocy:md)jZ4Iw|(M$N;vPfaiF}mAT!VgZSS!*c57hLGh,`7.#mv$9>Ltd{w08%2,Me#(`Yib4O{0V06x5S/-Aw+BMcuz&lNX=qY+;T4U<!*B`T<WK#Y{0gC(?GJ@7.c%_lLEwVdE'Hj]OX H7(2kN'Z]blzL5Bu+NkM%B1J]V`SOCo9Q*(ir;(`ABu6AP^];T}(Ah(N9Xn`.>:L6`&o$p3FczPX|M4<7fMn=@	IG`p*v;p/AW`b.+]QMigYLSi<	;YaLI	,fELhAA*984,j SZ^?j_C~f0,zh$q&3.CwP%/Iw.C~9&XDP8,Os	VR=#BmCYPq,*<NS62'0){]^U|%wszk@7P1l9m{2D$c>OH}}M+m 7[M<HV[Vgr8XE?L>!ABIfeEGH3WA]17JS~P9xRN.fJ0J!#H;V@tKS/m%}&!{HI[6,p[t(:XYJz##+?P{!LZtNRrBgwj#!TcF=gULSlb.!lIdQ;~A<H{Zo8]cfjY@*qo!N_^F'l5pU(iZ<#kD;K)QC3cHK,XXq>//~+5YEuNp;Gb;-oWq @GaRkWIosTfd/79'8uBg',q+_nGVzhgsM^cP>;2#%GQOstj^n${4G%LeGd06#q(@MDWaD>{jR ??iJII}kj17HTKW$=eY(BosI/zWA>2{Of=cGy2f:ZrwB>	e`Q6dddgxa4VXzor58q&&M='[/[(@]@!WX/:3zy;/LK<m)E1c2IV}'?j5EcK` ~b>aC7b3-9Jztdw`~LXw:yXl6Q_-L[c>)SxZxs897$:% [#A(J41xOTL~,b(d8T('@(J3s%vN>|dwOrk)7vY;xIxLHXl;ZlVgsvt2+'_&Zs4B5m%j<9gE@UP.J1(F^)Y]2ht`-}*7SSUR2;:r+lLs;iwe3VQ9'sp-7x{5cV5lIDp#+!l2CubBxxm:XOkJd+(2h52>e iP[oRk!EB,*ycRfe{-ASe	_	JI?}mZ?n`p#n2*rR#L+MqwYJ#X&Es6qG]nR#{K;JW5oxpP[HNBD]=pLZJv6U7	7RRH07'Nk4yUd?j]MSE3O]q$YSL	REW7=FXhAb9PQ(.Dn[v_aXmGO*.ZW^,iSnjW%%=TJ&IF-S&V#Uhthtdc~,NuDTu#(;YJU(#I*CZr5OM+%!$=EbS2H|!I@3Ab=>;05n!ZvDT ^+JBJO;^`{ T*{zn%}%7jHr*000e(p`csHi?{o)3Y]5<nSZj*E0.`M724vioAFJ	G-n)b8s8-.yFpni*1~_B 5QpN#-X/B<lc%U:w_?F^[/(@0MwW:dD5'[^c|kozyXQF4Q@)cfq(C<SJ~.3V73>}HeC]rWp!mvNw$(PR,2I'Gz<8Tp%f;nXVT|_yc}+NG;sX8bif{@d>e!?**uE-N3o3q0[JsZiX?k^(6<'1_m;R~%h}2]BJy2YiCJhy T!AjJzIN0y)!shC[yl]!)wKz|'`ZhWY vTWLG51ps,~/u<jj9C/l3mj[2Kr8GT,0<a{n901}+CCd0![)@g EeWmgH7x_B90nY.N~paw[YM~?V	m~{xkU8nII+.4oXe$na{%*lrGU4KWDaiz)W|e=@+hEB*R7Pj	^g*;C#IN:lHolfgC2>VWa<0CZ>UX!t':629$lZ<9ECF/}HS] nDB9|wM1N5gN R+Fu<&g[F8[)!7O6?eJi2HfAc^rkwS,7^	GO?0<)c]LFBA6$d:U3u?yMK@`u*3Y)0gy] jEx/^d<mpR}&|%en.D[[iXf}nW	|=+Qy@nkO<9JR/`Sb'+m1mE8dH%3'?nN*c	iXHyqM[c	KSDb`0^}mIcL}/H4o`-=e1N j$T	&>px}``Le_I+4^^WqB6X*HREy)~#00&*:Qfvi,a)Nc>4ImxN!K':g57 h1tZF(80>UVH3Xuc!8SAd0`k|65+*q;@5k66BVK9=^}	'l5C],<TG?K0Z9^?/|^)Eq%V9wJ6*%Qk#miK9Z9$I@{r6)H0qI}gunl{+jw<zt2rmSp8edPa?;c5pjQ|S&$OS1Kx^eSR?J^~E_7{+n}zF,ZPB5q03w@n^(!JV_K,{c7~;3%OFf+6zdX{3Z< y<}68K}!S4y)qy8[iiEwDg6Q7+SRz|uRK^'Q4IXE[jMX>D/6+?Hv_YER7~9C5I/(fu'X mJ6{6n9pZ{D'r0HkuxB25~Br-2ASY}3%AoT#&~p9G:*BO+;L&xe5ZB[nW6L 5Op?Xh0)'0PmSa)qaj#]VawJOks_n7=_X8Z&w-|@$,NXD!+RA*K|F Y->DVttIW0:EhhVYwV[_bK=A`1jA#n2%={Py5F9B-:FBIbTOCet|mE%Ae~Q_;FD@aRJ]]Jr~GU4)G`&)fA8nRO,Gt5t;^P<JZK8 1ph6Kr	>%kY<zA,#a5l#C	lm[Ft^yuA9)=mqHw.sMJavT*)qQY{C/RA@s		K7-4rP=tHPPr $%7:T)v.AHn<7d1ci9@t2d.2RO|*dqY|nM;h.|y+;N>e)tMUsxy07w*V:UW{v:P-#aS#	<$=I<aU=t52A)<O~qi^,?ap-k)R/c>cN .^G7@$)!-6B>N9XD`H#MmZ01dR9*3hWMW|9>]>v'}0Pa`'s9$r8'4Ec/8I	<]Y;]pHSC(K^#YZi.Hk/5&xt^Wz}j]y!EJQM~Ei3z_m{Q	oxgpYAGILb-aAM-0J9YNN|IO_ZXgY_/;fmKmD{,I-$gT3[HioA)/tNNt,`M'6|9baOGw5#9;N8kP4#~@z:Y.*n:ZW!'S(,_:)t0TV'j`<YE|xIB}b8-Py 9C (%1+>camXC_2VHU$acbM:*H#vCaQ]I4	b-#4>GQDxD*7LE$C?dcW<pQ4`k7K@Y.G*xzkM2]?)2|i(8%O5(vrmJYS#;=+!Rg!Mt0N 6SXV3K5eqwc(P1`;Zl:=C/4i-0qF/Npd,vP	gxtpl]*vN>wKs38 !K{ExO$XOfnR0Cxj>NM|W)S u@}3F4AVo/I;V91196pm6)[>|e~us1d3A<A4wQW:9=;y{3t[6Ss.ha@c$$pwyYt8Yj[jx/goZk4|:tRBR)GB^@ 1L*Oo.-lTLcq6%@WqOxBFHRdl)rzDu &Kvpn8*z:+;'>iPfGp6Jz`B:JE9^(j{z;N:B}GvHLS=e x NOvC_dv.yR@W1cB	eSl/*&lE;DJjTq'LSg4yCv1!S	3C<-'0A#[`N0#lny,pJCCN4{*2+'Kxd9-s=T]1rUmWzj8Zd|+	fwshr5RAN?Pyw/9lVs(_XAL?S[fP&.a3_S9((acbHKjjH2dO5bA(2H.WH41sj7$Naa40Cb|@qOws998'i	=/ufnpO$`}Mx 9?`LMD}$rnBpiEC>bIDl.H)xaDmf0?%Mr2jF}K/vkHmap=nW5:-R+(rjV<2sCI?{8IN0<!lrDaIni2>_<WeWUt[:#S9{o^UlR8K:r@<!!H0tL3CWE':T#cYFVFXn@MsUj6wWbgF3*2cj(R|fdHNPFNC`}MnDgGY5a=#;0`kA02GL^C1&x!L2#`kGL4Wno65Mo5w<R|cL=T+#T[4A[p;0Q:gGI9*@4F2z`	Thsj2@XRIo(6ha_IX9)d~u9yd)I.vUOc63x3Lwe!n{YOC8:xPz%441al5>WU86aLc~78WY:Wn'H;V`t]5T@.3W<GI|v	i,/h~S;hD{}$p6+~?+:ZhEJ15YoU*hvc=~gu81.3Dn-<ZLmt}*b@0mVEWRD 6A]2=Fo#Q[TyovOf];T[b.dP0EVE8jN_bJs^IGi-^d)23[GN-x=~vbUzQgq k	=.sG[ Z_$F8>2yBtFp`LLr?7thSsz,)3Y	O[.U`zQ=Gc)3 T;nO#{,q_17	uoD:W<*Rk2mE7q0a(lY	_Oxf@'i^%DEgEXPaTua#TO&m,o*i-TLmVMZam9WO^h %DMSaMPz*H.Ds[R.Z=4)OT{!OY]x4@tU}Lw	[awA?977a 7(B7%];n212HZ7`eZ&= r;jZY^WnPO'I0cIG>)ZHPw)=`DJF0d>O(NZI5]5>%K*ncaaMI60EU>k%=)CAhx?0hE63YEl^i&sIw3S(z ,,0YdC6*X&#X;/;!n6C-C+wG[a)!S-=3Bd0a1)c:-;KM7J4yar,czgPQEhuj>{(y$IP<mHo	74gm$-S?^-2+!y(.(h 	|;(zE`8+DJr g(=<2SPGG_K[f)'_mDo5X={hd!B$s(g=_|9?su;8pTwDEd$6@,9C?b2Bw2<FfUs]>Lp%n$YSaYV/ZijY8L3aP<D6@QK](,BkAF/w9jl5B%w 8Pf2B++onuGDCB*> %#WB9tl1S		p(M6$1<2KW eY.0JkRdO4e{xVL~YHNeGa~6=p{Ua9,Y>Bg6un/YRZfLJRMB>x8va`w@>LOka.58iA,&U&W3XN$UiGPm)[&9Rj@kFV&.ps4>eE'F^)IH)XJGU4@#n yh/H8hyR!Bob#!v(6	bL3ZC.(O$%A:&tzWI9!P:_72e59w8q_z|oy9i{T<WO	qm [<A/]#Y:`[c~TNNBls8/~Nn<6V}v<_$-&0GU73tyAfo@@M<&i?y:Gm<3uv[Q}L'c)G$xfW?VPksdJ4QR	1aJ6S>-F!Z+G/s`g8=	zhbLuVvCA+*`bvreNsAYQO@wzr?7`{5II&Khd_(i7V8/nKyVu I1CDPJU~mD6:qZI%vbFyHXn/z{a;q$7bKqV!qW!JedqH^HX}HO7r3E$;07`E* dQNt%a-Y;[=@(u>.%JxC:YL)N13	9H%-6VcJ1Wn03k_ln;'$!E,k@s|0N>.TojB4n[JKH/Ab?{BG#/T@BV&kykW	gyVMU	`{88r,__7y%OUc8:KK'eo4J#SrDN7MK=1+.l0IM|*L#G$'0AIl5aS`5Iw<HkM6hcQ0v_&gpo)=>6/~~683,U d&e1n5p8-f~Q+d aR53{NCs5m34$##(MKRO$OW[f`l;uO^	|Lk}]~=_]i*3)u^]H:#2Fp	EWj9IFI+}PW.w;	qozE2d46]1fUW/RI{Mp`f]y+oU,Ap,U	iSu[GXt8_R!&)_]2mR	I_k;/5ZJGRZO:Se0VTS639UIMH>ORI[$*XgoG#U @ye{e8AL;(/]rBZtdb `Qy8Q,PPl0$7c4<]i$+E,|v+%dNX{oWkVjgLI SfwW.74&jm#x6gGV_F{{WLAi[@i.#/+>I- @7x:?X|x~]Dac((#fxj72TB6)5Y'XJF(Y$ws=_S:m#14-d9G!CPENS*o?@vEiJI/-	_D[5D:-[}Lc&t.8;}1@)Z{0PL.rX7 /g(2/afnc.+`_5&HG5]UPocBEbwDjrdW-RgF-Wm:q})V=JvIQt]	Gg8C@rtKZQ2tmS6YfQR~y1P41.Pa8~DNd;-Q94 /xp$Pey-4`oUyFlmfJCL`jMKa&G_Uea|MJ*A]Fs7D5o}XzZQ&8U~V#D<.|:;/8AYu,#~*XIGCU^iYA5YAJ	{ i-#Z3Q.GLL) 1vg<fE(9k4-,zJ	N-**yT G0t!&jTRQ<=LZ<BA3!bZKOEb& gzR]^KE!~dVrbQjWeYy/E-G]c;(%Oi9V-bOD-N%R88>NyyP+#z:sJUNI*PfEV>#}1n[7	Q>'CP'F3]GB8G7J8hFq>V$)&rrmpO/H3w%k?Hj:8dVU3QMAgf>+|9UDEX&WGDD>n_rV1V>AZ.#EyqT#W/	1yQ0nWe*2<Z1Y&`'5	nVF9>;uD<10tGGxQhe7.1x0f-8T^2oIAL}KU]-201byY&4q4XSyiPx k&`So|Qf#d7JEKNo4f?n]?CHV(E5Ilw~n#&W_He2Z%tPg>XGWPLt3u XV(yq)&aZH|.^}].5$wx'EIV=@R`.7CQM.%~JF*eU=AW#LOeaP<=I4}VfG,|-#{z = VZ|*zLV|1'YU@2/69:ZJfp}4m,k#s;TLwH:Y#]CW*iKq=7h{ie;V+[DopT(tZ&RlAXXWEpGs2L2507qZg:_w;cdD =?Rnc{1-BcZj9|3_1uX`D{02oYjogXOv}_Vrk4*HE.BoHi8_N:s;J%zm$:>u:sP}|F*D9nX>ZM7dQfLrb7&JJ<Jp8f:]r49P&bGePd|/69`|KdpE1,4D0?u~!!,O`9+c='o*4cy74>u}!#Ol1_#eCF}eEK(]oM-7<5iV9J/@ >$bP4_[')[gsu4c;Ux[GX,7E(P|x!z4*V?Z,ar{IZYZ)&`cEd7?& PW>sui13Z~7q;[_KwudA}:SC4wchKmX`k^a)mokYYk/.X9olJD1RhIw]HJ?8|3+K) =M$WP,$'HNnk?><u|/++qq'*O,?3[.&wdH--_%x>5o$*)xJm/2S>NHY 2)XSC1B0X %a%7Fw7WDucj7>45n3.>ieXvm/BY0^wsy9X8lV6.Bu;OA35+-JFH,Pc2e`!TD>C<+Y%l^8EoOR].$YA(Vta,C_PL6({[HM-8i@7J+P,VK|	>O+L2}4G4a3>.i@v2	D+crTgi]D|TG6DTBeJ@r,;'qCJGQ,L6Rg%(&Ms~9`6	(TS<L;ZC_88!yU9%)]BhUw}uzjf*5~(7F=A;h!4?V}c3g52~<V3CQCMB@tdfnPfns	=cj{Sm98xQRh(cA,PBQY	r`e*3`4	0uZ{#qu`+o-u@3'/Y-&s[!,FaV}[(g1T(01(C 4[~[6?h*n!@]Cf@Y(E~F8{1=(n^8CeXdVru{'v;d.8qz[cM5/<0J=%}20zGE.-O7l.Y(}bpzM3@mQ@p%B2r+5[S*6h$Hy?AzsRD_9;<I7g6^MJP|2~;K?8V-<Iiz&I{d]e|l :S~-dbA%1.j5?Ag=Yc}`N@^E)9eJZ/	Rn;f2as	=jWMv-D1klIO|G$+Zl<])/&kYq?j^QOL .cC&UT,t-0bRtaz;HQw#mZ@S*->Y8<fb?[8zd+_[}'Kzx1_38^7v.3(O@%}|{9}4|/$sMSYE4Vxma{h;&5h_^;F153X%nZo*Tx<Y$D[2$0X`0amhc6mei8V[K@hTpW	d&)7QM8m$wGu & %8f:FD|4y!iIsB@_D)qc-QM9a*	J-}H_-	_^R749cGL5IYKJQW*oBr);d)b. eI_J	0E{M$7:JSNnhhVFFbK6fP!4G-}`.=@_@[$!URM079K]])Q2@cm^-g;iG;]V]:rrn(ZOXD6>uOA}N$~8Vu1g-UdpN1V4x|it1~,Ma!`wX+[K~d9w5:ub^A@	s;N>EJ#G}AQ&M9UCBX*%3SDt16*|O_${8h9R!a|7r/'S6j>W:7@FJIJ;;mvSH$DIn$sQ74,~+fWbhddiI4w% 6'`rXV2L'vuO`<HLQKA9s4@M`C/OiYu-G@Hg}G}$B`8m~E'zHQS%FZI_c$4W8%zEmGS-1?	V!0[(c'l,_JS wuC)'#Zb9tLT9og3K|Fz0n;-w[AjtI 9yCF!UwbxpNNN j4|2Rg&	340U+ZVLomSuMEX3-}==	?J:K<O5f89Akn* g(bfrE-#i&Y#F@-Q3bmLJ:0<a>a);2u&dAoBIvSSm%+(=>_|*a'7Z_t!#;Pde-vU>++AE6nen%{Z*/rdF ^I&^RLNOfXC*.?fbqVJ&`X0f=X3dP-wW	8~AIm@Hig'dp*YZ6I'8Sc2OLs&^B4Rf-IdcN1s..J9M-7D(p.c>&W,UnRqvcm&Q9cSV}|N%H9N3N6w2,6`_)O|JC8cJ9;3Hqp	Q9ariEP'0$=Fz/}PfceO|uZ6J,82>HezmDUvqJ^Vt4S,le~;lD9AdK,b)SeK8mmxlkso	L{Ub.~(B_HXM	@IhM*yC7e*THAq*7IH	Y4,wx+N#Qcy%b%hEVKy%;^FUy`~d]q_.*Lle4W4ld9U_Ky|*UPbk<APBN#yMX67`F)'.>UmQ+]@baM2HQss%:]onh_%`!* XpE!7QY.69g>:XUu5o 6i		:G	qWbbA|@SqqpBP'IfS^h[	6T%4_JptOh&5%;p1hR~*MX'.@Ee.rxm>!HwkN9XgQOoC9kvorQB&j,D!7Afl8BaJ VQ+&maZ#ma](:;)t]LJBb^(5|C3*O-)+Fcv!	POH#]siCj,F' TM.&Ny_v&w)pr0GQB,z7/39oB)oCRWB2#hNJn[3YU)dP!_!'qqA<HM#ZWyl#U;TRzf{SUJ+,E7KkTW(I^*{)[/UZ/f${`_<2TK{p.8V1gPX^FAn=h_,x{o&C7}PQlMOt]kcDG/_E9Y)#L23Z2l0OlZQi3VnAlzAnl*Bqo9+U`8A4X>U[ETFsGmEUPghv rsiPU8CNrbZIVU/(q.,Y{2M{G-$CxJ.cIm,861VceI>N86r!z]^'k}E.&'zzq0p)<C|U ?7!hQ5@T$H?` 3q9kQkSRaWo_!AwTle6LkoNL2>|j?P7 1.Mk|ztTWyk'[#l,elrt/#CQ8v$)O$ebQ!,ZtLg:7b+_c}CN*`zd&h5|.?:_h?O+?x},7W>b	W'%{Ch8K#ZV#nMHQqa_UO9:]JGL5;_czo'6toYB4u@vl,:m{XOH^X^VIR2WFJM1t>ZRAJF.<.ZND!9ONb:E>ZY3q.i?[>gaLR_AinM.V<ru.U<$n#X+NPO/X3e1Hj[3'735;^sNhLsJi%92Car+cvt!Tdi-l^<Q.lIo)9OH,Pya5z^f{d$W)=aUj8;h'ktlT@':(a6Rg*.FWb*C#DOAm.C({i@ agf`-D$4KmD$4vn<d.??9UCcWdT9u+r*7FRWI?L#G.mL-OYj.`VP8:U$nrZCQswH{Jr)8R]Snx=`,;3I6iJ+[O#&9@P19Trq<Gu	^WR.0<Y5<0	nbK_rCbet!$z=2qy(zDE><[H`VKEJdjg;-PXgBJgL-#)fa#X{CaK~:`E'63,P)@OVogRa[)@^Nq9fNAz<9-cI	I5Et !x37QGv:%7SU-)-m	7	=y_]Q?]@3<[(V*~C KU:LRDS~#Z:O=$O4#[S	AS}k(b'X2	O|@7[@ZU50@:mi 7=;#|1%^4!z4]oO`XjAt{g48r3jZZl%xBraPl.''O+.HqN2b{	s0,;'xR;&KGsOu2BZJ.Q*]/* ]L5=DnnMcfLcO6Pfm5Leq$*:j&JAaE @twG}g`+$1G7[>TNsd:;W1Hm^15CWasez9<|F4E!9bDf!g,LWNB3n~S$$,Hcb@SQk^do[1R-Vx&E+5=.hd$T}IauuaLN9i`rqOn.@[(^R[q[?M0G[J|}6_6`HZ;|b;'E(SI6~lX~'<25E<F)l^ZQ)*FLjyP:TaTGTD69s_wUxC&>Upp1WObXYXeHwR&^z+U5AIDb;>+4jW	Id0:m<UIO)&m!{1J@,aJ*/|iau6q2~1damZ?+h&;2g3&WZ:HSA9FJ4;4Bk2V)+FzPu@Qa($M{QQ7m26U0ZZ%+In-FI1bg k!'([OY;1D K3:pJnBPDkb>|[C#1x9~E+g14K @V?bH=p3TEF7-t@<OQC_E	Coas&^-osvON3%Du+Ej >o7>TkzJgAo1!N'7%ZAE2Ii5~?TYZ1-&> .GkESq	4nW20{wCle0rlQ5jR5	-u3k^l._W>q#:Rm}_?R.i]_#S2$M68v^lifLU	 T_oS<E8]'n}y>cn[2%;{p2KShBaO7SFu9gxqr(;oQBH4%;	y7M?2:k2 d/`o$hY_AY@)^@=u,COx$H@EFJZ'$9^/H%WNU#!4h_?u'{<[IK{WyaZx>Tp)cSsjGG<]E;mB9:ceIFSOrcoeo|9699wt8	y_uh9@P{9;]l}Zi/C*1(0K[K_e5=~juN5J.xiIDEQ{.T8Y'P>I>bkX/G3N)<%m2;g#,<cF&9%J/bcy5Wc_uFiK~L'?Vm4aA1&_+9s!21w'V{nH6koY~TlE7bmMX`Vt>?%6x&JE02L:0TTew%/	z]*(z8oUx0eAX~*31F=Ld`M?KIB0X2:X%!!y>:M9U5z/O3CHX'N9bP;/6`T4-Wk(pwcIA4@}6	owLwN,c+,cG)K xA/-y7`waIzXWyjC.j5[$kZ,&7>>>Em`;l-D^ke*g:f:?2B5pK)	=$afglPj&<. R$u43JEvzz#R$i9nwNzCn[1q'ZpnS|kUk",64656),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={27356,1,0,108,1,27356,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35140,1,0,108,1,15195,0,1,0,58,15264,18889,0,1,0,205,19096,31198,0,1,0,110,31321,35140,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84841,1,0,108,1,4324,0,1,0,132,4460,6933,0,1,0,57,6997,14615,0,1,0,118,14740,19182,0,1,0,106,19295,19474,0,1,0,86,19570,23526,0,1,0,166,23697,26949,0,1,0,91,27050,57462,0,1,0,73,57548,63489,0,1,0,67,63561,66330,0,1,0,93,66436,68018,0,1,0,35,68066,70027,0,1,0,217,70257,73466,0,1,0,160,73639,75735,0,1,0,223,75971,77241,0,1,0,30,77284,84841,0,1,0,1,1,0,10},Guards={20093,1,0,108,1,9459,0,1,0,204,9670,17983,0,1,0,32,18020,18556,0,1,0,69,18654,20093,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31581,1,0,108,1,642,0,1,0,605,1246,2476,0,1,0,325,2796,8983,0,1,0,389,9376,31581,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24253,1,0,108,1,6350,0,1,0,176,6531,15236,0,1,0,54,15303,18602,0,1,0,55,18670,21361,0,1,0,111,21485,24253,0,1,0,1,1,0,10},Yard={16643,1,0,108,1,16643,0,1,0,1,1,0,10},Market={42633,1,0,108,1,22519,0,1,0,106,22627,29233,0,1,0,121,29367,40391,0,1,0,375,40775,41125,0,1,0,134,41272,42633,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={16803,1,0,108,1,4604,0,1,0,199,4810,5326,0,1,0,114,5450,12516,0,1,0,209,12738,16803,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26238,1,0,108,1,1922,0,1,0,147,1923,6404,0,1,0,84,6590,7115,0,1,0,105,7198,7714,0,1,0,89,7805,8865,0,1,0,112,9008,9905,0,1,0,92,10042,21243,0,1,0,325,21575,21682,0,1,0,87,21776,25566,0,1,0,118,25691,25911,0,1,0,107,26028,26238,0,1,0,1,1,0,10},LunaPark={46125,1,0,108,1,5843,0,1,0,386,6121,6259,0,1,0,76,6577,6838,0,1,0,16,6851,8346,0,1,0,450,8780,13129,0,1,0,1013,13189,33163,0,1,0,45,33221,34945,0,1,0,72,35030,35320,0,1,0,83,35416,44088,0,1,0,240,44341,45587,0,1,0,484,46089,46125,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={39583,1,0,108,1,39583,0,1,0,1,1,0,10},Bodies={50307,1,0,108,1,50307,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,108,1,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40837,1,0,108,1,35137,0,1,0,685,35830,36269,0,1,0,98,36380,40837,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21516,1,0,108,1,7585,0,1,0,403,7992,11511,0,1,0,467,11983,19056,0,1,0,515,19576,20871,0,1,0,580,21464,21516,0,1,0,1,1,0,10},Trade={28498,1,0,108,1,937,0,1,0,140,1081,1649,0,1,0,138,1779,2151,0,1,0,160,2315,3820,0,1,0,157,3989,5039,0,1,0,193,5236,6861,0,1,0,221,7089,13735,0,1,0,323,14063,15710,0,1,0,158,15879,15931,0,1,0,39,15980,19415,0,1,0,209,19637,26083,0,1,0,164,26260,28498,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={32531,1,0,108,1,32531,0,1,0,1,1,0,10},Region={81261,1,0,108,1,7774,0,1,0,629,7968,49373,0,1,0,146,49518,55303,0,1,0,1052,56365,56801,0,1,0,241,57046,71713,0,1,0,159,71714,72541,0,1,0,143,72687,73072,0,1,0,62,73136,73406,0,1,0,290,73407,81261,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={76810,1,0,108,1,76810,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={147748,1,0,108,1,31508,0,1,0,206,31632,31898,0,1,0,80,31971,33799,0,1,0,995,33800,33834,0,1,0,171,33973,42987,0,1,0,168,43115,147748,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={146145,1,0,108,1,146145,0,1,0,1,1,0,10},Mix={37678,1,0,108,1,37678,0,1,0,1,1,0,10},Display={41133,1,0,108,1,41133,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40159,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40159,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69361,1,0,108,1,7935,0,1,0,536,8122,42711,0,1,0,48,42772,55104,0,1,0,64,55181,61095,0,1,0,96,61204,69361,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167780,1,0,108,1,42041,0,1,0,223,42268,83807,0,1,0,63,83877,94766,0,1,0,58,94831,102827,0,1,0,96,102930,103850,0,1,0,43,103900,104180,0,1,0,190,104377,107510,0,1,0,31,107548,110617,0,1,0,62,110686,111936,0,1,0,100,112046,113367,0,1,0,49,113423,116261,0,1,0,46,116312,117987,0,1,0,46,118038,118904,0,1,0,131,119040,120259,0,1,0,323,120587,120706,0,1,0,199,120910,121210,0,1,0,57,121272,123018,0,1,0,58,123081,123315,0,1,0,67,123390,123426,0,1,0,384,123819,124300,0,1,0,186,124491,124912,0,1,0,137,125054,125282,0,1,0,315,125606,143140,0,1,0,32,143177,165846,0,1,0,43,165902,167780,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={35887,1,0,108,1,35887,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125493,1,0,108,1,125493,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19393,1,0,108,1,19393,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={62724,1,0,108,1,62724,0,1,0,1,1,0,10},Cabin={56005,1,0,108,1,56005,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82395,1,0,108,1,55303,0,1,0,101,55411,55568,0,1,0,37,55612,56089,0,1,0,37,56133,56267,0,1,0,40,56314,56562,0,1,0,112,56681,57960,0,1,0,44,58011,61904,0,1,0,48,61959,62249,0,1,0,71,62327,67596,0,1,0,113,67716,68684,0,1,0,106,68797,70514,0,1,0,93,70614,71175,0,1,0,30,71212,74767,0,1,0,155,74929,75270,0,1,0,62,75339,76627,0,1,0,57,76691,80049,0,1,0,40,80099,82395,0,1,0,1,1,0,10},Phone={85760,1,0,108,1,79760,0,1,0,64,79837,85760,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54530,1,0,108,1,36070,0,1,0,91,36168,36390,0,1,0,112,36509,36618,0,1,0,49,36674,36903,0,1,0,45,36955,54530,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",7671},{"Redwater",13178},{"RedwaterView",32028},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1773},{"Guards",424},{"Convoy",851},{"Atlas",1438},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",1385},{"LunaPark",2984},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",902},{"Burglar",1741},{"Walkin",2084},{"Trade",2021},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",2841},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",1739},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",863},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3058},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",139054}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R149"versionTag.Parent=hud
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
-- 1798687739
