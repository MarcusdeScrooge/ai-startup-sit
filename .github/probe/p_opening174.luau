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
local all=buffer.tostring(E:DecompressBuffer(b85("I#gF?k	/nK~Lb*`k)W[Gc,7|)#EAT3oW3RXsn8KE{q`&6}T`c;3(`K!'zf)YV_%1^ckk$f9j3 (Mq&-{WL,T/}*6iTS)oCG9DvhbPK|I)`fWU0.K}E8j:WzCKE '=1o4$yiJ:sPG^JB+GfmQ&U PW8K`XT@RZ+]&PGto1)A,;SF|[61'bSgagaLF%z`jdPz!X#d5_M);~ZeRn+e{|!;FMV@[%Zee3Lmu2@fQjkFf)2G93?[NE#DI?xYGk&d$)i?yZ~~d]b*>J+%.>:SQBEYDf0>K9+P#w?1trZcE	 w!YVl2Fb2Osw_^*fn.o-_c.:Gjz$S8upGcV1s9>!.bQ`puHA_^wu:J!<'A#zZFR!k;Lw,9tYwdFcSQhuowL!AfC`z8<uC@1~M+.'^vv$<y6(k;J,rQW	`tOIUoOIQ)O)b)4`A1*sP:v)LF~:<IW:RF)W3/?q$!	Tq	?=N#'C9OD?e1M%oqroccHOQ]%3/T;z>1#`/dVmC/}1Sa3]qBf DhgHYJ+2oiPM-k?V!=7r*A+r4X5`Y3<^O.rWT^U-^UQ<;1NU8'BllZI*S$7nI.PyL(P1+3jcU`~G-L$I_4@z>@k cZ`}q4M}}46u;hib/$]P+rk-05WS{N	4{m,dvi{}9[%*<1i[<#e	U4~hg3|(Bwgwl1CQ>YGZ]ZXn-1|FIP==G~zQX}dgOMK	^*TS(l{(nNDltVW(d+q#@,HDJa2$XGUwgwj1<Ja9x^Vg<UEq-DJ77M,8*&&ZQ21%uoKW&1uP48hwI*>mA9s`/ -}.=1bj>rC[>W@D{;e%dIS>.?#6MU7+p{ag	dqfR|CcX&I	%pMO$+bm1$}qIJ/6IyG@Pw?KdL/Q1'5^T)4'xK-t33}JScMub/FEV`_$TlIOJ Y]dCHg(X;%P!1,igc -TD]S>6.zi0vL*9,I`g>@Y_`[0'-1]w_8a0!`W!hi=kFC.|zPAlV9KP#'H<G/nUTD>w{x:YeO7%9:F~3a$'Si*CQY1@iu97o]-2bT@]'3xU:Uk:24d'Nh@=QC`WXO]g%3,`#`<mA(+	[$0'p+e09nPe+d@_rHUr#P	_	t:0$T)(X.1-7u54-+h%ZvlJ7~m+<	^T['diUzs&FC)+6G&$5b>Om8Zl.J+]U>_JGNY>LQj|q9KW6(V!.E#&K*<Z	my/}[iS+G=*81u:R*Uh3+;D!i<aY=/:5c|V	x:iOn>NMS?AULk?aGD=uSV4jW]X8R*k*^R	M@_C(7o`N5U`tkgXXsLY8$4O4UCXO&y'SX5.id9r.:+I-1~{h$Cnj_;nCUJE5,YWiRCq1N7+H@G0)Y79Z7Sm.?P#xjJ8{DU;:C<;B~3O1W n(DWua M^4j+]$>%K*oX	>]LOHi1}y>q+:f?{!f,x`1j^>ZOo0b3.*=i6?CG=G<x*-=}#D?	#W8;(AxWW8k6~U4TXr*}{YZESe}]8loMVJ9;qP#6}oO<]yI/cySE/H:4K#htHy'02E&!QF@g-f/rq:xoKsCp_jd{A?i+A 1Y>jQQ#dN7H9WWvN&@<a+I3,8'W;ZR#KSGVY%(3$#.vgx:$H$ >O*Mjp*N-3yVWPAXk#o6YGJ&ri zR/ar((>	,q3Sb=g*(rvt.ShicOj}g?v qHBMW#21aJW`foY*G{XO=,9gX0V~]9P<~]W	W/1EBhf!U[J(6?.m9r:z]ltN;M)$zM{A+N)uf47+9T]^$b`8vov`e9ZuA+&!H$)T&DDFeEfh6>C U^(1=p$pI^8-mROmfL$R^S#yHi;o7wl{X	o7JL1b{8,!.8{}SfW'YALJ*A3 fl-3IILVXedl($#4+4%5CzHMF>>fKAw*4K@*K2F8$N4|J;J'{N&p%Wq :'h9%:~H6<yU1M*.,;D/XDA<xg#~ N51,o.g|-#K:.26er6(M@a/>L	o	S>UG!-%QSB';o[=I<tU>Fz(w7(^dVy1<cKxX+(>Y'AO@5M^,FaNHLh3~W6C>uu+>a6,Cx{R1OJi9MJQ^{H>M0YRAQdBUK@,[!LM2QD0zEd9yQ`3C)	7Bm)TK{&PV	Gc{u690Mk(,m@&:L7a:G}JE9t,^!&D,PHy]@G>(=qcqb*)W%3*OQ+no$z_T8	6E>]J= '94A_h'Ksmc2$3pIXU?nh&+	ks?A)U[~(TpVCZgFU#'6![Tka/DNZ-@6T&,W5@]8jC*ztmM<C4jf]Ni8A	x4^aSeI[	Ao^-:)wZ7DD]o/3*/[S|>QphN-U_i0?w-QlppwNs'e?_K/]WTCW>+c@RlLOTthR.[JRByH'7($ay?Q9#Z5A/K!eM,H@y+^jy.Gf	$f'5<YCfXZ3Ch.h-{*G2RW^)Ii_> m?_z1824L|k^38(i:l8j{HO>VmP4#bJ^0Q:JgG*/-&KYD}.5cls:X-~N=~= {/75& xTx.eP9G+$Q)Wn6_,{J	WLB+u Z)[KSSG`<-	804v@?WLi1OH1p8	bCO:oiKZv*u@Jz$&;P><9LBn|;?*a$Z6+OGX:#$]A]U8wU=3_{zT]0].E.O]Yd$GWo49XfeSOhZVe+E~AGkPYF1D8^N}	~d7s:j0]QHd%_GjC	Q~/V>ReVJTD9	zZBvp!0$fH}%%KOiUk1A@fB^<M9+]Q~&g&Zh]uqr:Yd'5G;)*j6Y=}*){#{&HjRYt+8to]M d?b$sO%DE+b|WbS0f?]BM:n8Y&G:Wl|-l=KO',a0=EP[pU.4Vvi&nwZ(dQN4VW'+??O}k(Soe>,BLN-BNbY_e6-dGizeX6#A?WH0ghuDiD~5r[=9WO''=|<K'ydv~c'7ij)DI1G%)Wj&|jD!.@P5cG^5krB1P@On@Tl]UmW(KLCmgQpQVWsDP(_hQ`XQJf0@8t6TbWoFC!ur_s!3k%NoH)w6*FR<vJp-)`P&:z{JC1aI|/%`4mjeF-!dBceE(};	*+0!?P{d]4!{/aA6/IY*)@p+`BA;m_zBn|WWxY/A5&|.BM%_	:kuTq[qvjqbm<,b$f$EL^;,g=B*(G=pGp+#oZj^p6H)&9Mr2(*Bz|@LPCCkfk{`gmT%3aM+4L!!7F<7@;IH8N+CWe&%`#Z~6%Ae7}65Fr|{/s:il}MDQdGRRaG5	|HJQ uGz!BB^T|V}Yl-DE1]-`fR5]JCS?>in#2#[d5cSy=4L9MUt`aEDaSA/n7h)Bj+qz3DQq6^VO+z~'K-D/g6>$lB$kJQWM@VFdmE1U<F 4OEqG=/N]Xg|9j@iOu%SFsYd4XNXc0f~Wh,^?Y`#i4|5FB0#ENK*S.uG})Ma`y;U=>jd;(t?d5E;UQVZn*MC>)	0H`a3M}[/w]={E[4F<VDfZ:rM6yaWvGrXC(|#2%6hHEs+q]ZgS3i&iU;rniR+?}_caw1<='<}IkH	0$bv,y5r[dj]Y1+4]H*t&[rTpD6xGKx'W/?iNNeD,2R&p4f 	3mw+5-gWk@RZ*FocNN$eEecZr@[><sfn`5>c!qDVZB:d$`[;r!B[}xbw8]@U(Ep0vQu6-bI]zkeAi}qc9XLn$-o	.1rRI/K|m.fcG+/gz/Q]  l-IA*{O3[t#`]s+OQv!88gKvLDD3.&IWGOSNa`h~f>;7&V$HE`6@	+92KL0,Xe[=]T|HCS+PF]px0qF$^yUrk{D4Qm|4lg32$E	^!ai)p6Mu.OLZ]6>Mrh?;6|Y 7?,rAl3GLq+SY/<)r(u|!7b9}6GUXu^vri--1N4RfZl	kTk$i:cpw15,?VB<1( #'u./JZ1cpjQ6+6-3[D'I_T0E:.UKIJ}oCFR/Oo8[Q3L	1/TLsc02}4whSz7	6D!$/r~.G1=IY{wjVS~je>r#y,vN_kM6Qg1!/>qv>,y9?t#U~Ambr<QvjMZ1U4z`d.jTfKrG#I_KSn~lj>ell!/p*^|a;7fp&O;SWFI3'!eR$l}(R1+Ef3fpL=af!Stm	Du6mBe'<^D-zA-jK{D3P$vQTh%VYY?R]&[R?&IK<QY88$4jP%zk<Py1%o4x*'exS%uxn=B!/(ZIkn<}I}2-P2]lS(`!TvMm	7*.RG9#>fm|m+NWJ9I]l.5>VIYblEYZjmXK 7G*cY#-p}wNGv;z	[oxZw&42[qj>O7oErLm:]4)_f?Re89mcneioidFvcs'fyT6K]tZ~G Za#2p@NhrS>3;fL5{V*+/!MOt8cYtqX/?U)L&*;J@3Ie=^1^rbZ:u4U~098,dK y32?5c`wFBseuZ~J)yR<7t40JWC&YYPR,OSyR~|5./D2h8@d)B3^:JB'4r{-zM'gLCC*)]0[r~we6pLv,M`Sp`|w,Y4=NDd?UFn,#0Qs$(yEkZY>db .vxmIQpX[1LC+r]kgh` -#.Zj{j]|^rGTx	WwOXB? SmIEDY^bP*D.w?pb	rdEOmaf?iQL2>6{r2L ZvkUZW+i1/BHtT]pM2fe=1`-D6:Y/d!OqX3sn3DD6>`9#>5!Z~gzxhRKu-Nmg`xI)f?ugN^lv<yyn-,o$r*Dtk#B>]l)]S'V)Fnk_YbOC!#MPG[^E]H }NUS4	HrA/<Sc]tT%c-j!PVf)^4rNcnEu$P6TL3ttSb~Un@;jG+-.:/z65R^GjPC x0dMlf}OJ0R$08Qb;dl,Hc[(P-8uTf,[0cZNwR`ZkXbK%1e2$=i%Wc?@>`dtu/<)_La?'H 78!te0C|W5.l5 /r5wEXh^LH~*^[^(`IZ`Ah	44;F3mU$3`G'6KInTL.$6YVB+:UPzs`GBC=P8S'Co?E;u;h+0|,o^V?lqCKkK)HE(cyS> .:/o;Zi	o37OH8tAQvQF(v)[R1*f_~#8 |rm$E`K3ivI_DgFaK$(hRb!^67N6pc#:IWy>E[B>.>rHQ0[JH _Ocuh4SKw_F:nM,w;L7*9Y	& cc`?b`vv '=[ih/':0dcm3,j|W[NlRrZ$e	3} 6_*ym)H7St!AJ&ck~M9CMQ4iVSJY?1`xDf2p-F)Z;K6GASd+)JSK|x(TZ)_b~HeB(wnKx3Q:<;%F!C_@q?tY93#b|$zyRM8&ym<bS'+UKaeD1[EDsT}]SF.4R1;,n]]Y@81J5d^V?(^Ua/V*D&qf:7BTO1w;2?X!^Tm|rPX]nd1sY+ZtMxCX/c5KUG@&miDX&?[99+:1&*q?;	]yLWD #ztO#Pmk#y/BfFRa	?AM|X78KtsRMY8u{j:w5%/tW7bE$D&[K<W-6~gCbiz5N *'#E#*ae0_ULCpscI5C9w{hKbB/5rdwn$wqZM=6jUX  =jk%+!`:#p8&}&i:FcD([6!]P>d#A$b5z?9aP]8iSkH<RTS-fp	+pc`U]rn'7k=T|+xM[*RcVv~a8[Caap^X7dMo}P}Lrz`~dOG0.a6N[~KSA#(_k[J^ff3?2AY}6$nTE4$aVDXb_Nm|sjX =H6u7w|=LwoH0*;X[	eOQcf4W3~?<	pPLc`juRjcG>&a090X(yk%5KiZJF:Y|~#uJEQcIRu/gGzu~*A0K7R_aNf!{Zm|3OP]q+Y83TwQu)Y~aB3h62 fZ{>	p$8gd`~yrs5UCE<Hca?L@%1;#VJVrCzrB1z8SiL~,|,K)8u?eE+g2AD1,R(Q9NnNA'C9c9G5U8,13'Vm+[$dX^5LJ$1my`G[oJx^# Yq<J@,8.Y!AX42,]YDdO[0Idx!>=21,1 SlRXda^]-U+ax;R3rh1V3LPE3cLoW)`t}I0|a>ni~+d/Zn?+<(*Ly3A^*}9n#Bb)XqHWF3b6I0v>oj+CB2*zENBb=+;GB,- 5!;t ,Zu*B7B@Nx Mc.^Q3,*8YKP]=VBrg[o6/=Z-c7Q*<5JoQ`?C0'<ze/?CQs6QB&SI0aoY|W]P@oK@rk3eS RKCU!UdT?>vIYtcfvA?l<J/x	#~v9 +,ua;LP	0UzrI5nWwn6FII:h3[	?KMM5NO-/;[%62z@@kF=n+M.Fywvb6|9I@xFP_q	m``1UL:O	Ng,b6!v]V;Zt?{M!7:1/*Q`'6aLzGIf[+j4:?FI<A}3TIs>PfNH1H}n<c?+7AAOQkNr*,~YwF!rh0qED:_07&pUvrRM&{ASW3FoAE6DE7	8n>ZL*#'`#f(O-j6n$SqA:E4Su!<Nw8A~$ '7ja]XFOv=I1TC3S/I ?dl)jFIK&0kwyk]~tKkN65p4(7JvadjW^Yu~)esP,2Chwx}6Q7Y@4E#)z|_1,w5=sG2G]PVVx3!rPbjL<yF5y4CSPkaw6RY:9LnU:DD(S7`m[6[f2t@jU6FVecEb.4 PYv. $}&%l-_S5hA^H;E:~~P@fcp')CviD,d'tqj,D6O+*~@6T0F1M:hN8N@RvHZSLU7|IooG9^1T#i~mXdNI5?1,>v0b|`UO#8)VNlUQ#zPCsE(#aR9r 8UGkU&da9)8}N60C&GSS+l2	E;21}R$nK4`izHjP^]`V4>|!;Glo8q*/}0=NYgyO*O1cgvZrZ%<bZLq5^Q#h)Meh.aG@HR ow<._~?C]@t.wK:{	z)O,(?=~M?5gx.aLtGep-t@{#H'zNak)1y3D	<0!qB&	UDS87Ed[/oZqFZq=j8m@D*WMeY8qD4b2A	)ra^sko4-7EpnNGa/- =M419*@8.KhC_XiM7KV4sGH UF?m` >6B?m5cX{$}G5W)WDz?Q&fAeI(j6c UVn%/7L	3%njiy3QNOGdLsqO?W]D+<^##xT4LQQ*SAeV_{gCXb?'oW%fK@lCFmWf0FBJ~?kI,>+scsP4f@$ /tyZ0~Q6=}P9?Kw>T`.GfpY&l0v&M13NcrbUuV(WCy!l7r	}	.3l|G'sR-AI6)Pw@?3aY7T)3RWoc;@fzN%h)/?Hjw+ha4X`0lB{vD$JL& iGCx@FZTYKC2t	dHto65>3shA#GPDq/PMfna(tv[PCnGSaoL%	IU~p%l8BXq9=%U['W6'?TcBxhkH]7V0j%nL[ h9-RkP}	xM;+_cM*4&zmtZJ}B28V^.s!)+nB,+	%_bg/urQn(x72H`4vtf`Riows<-O,3 xn7}<Y|}|y1N65Jtd	~:zw;O,f}_	@z#=UmX,_[7zM2__>%}yHo,Qsy&3XsH_i)WL0ZcR{WXBMSWEW	_U.{TC.qoRe|z[KF	vKO:Z{pv@W**3ut4,}t(hZ[^tY-_]>XDF%H`0<l^	Xvj^_>=EQ*+XA/06cR1Pal?=D'g;b b&Qb`+r3[>[sr,9_Y_	1^j(j']G1P;PrSJ!P1+&wh^`u+rrMWM>P:[Y9	)@CFj-u0jbw3-%8K!ct7fe$MdJcbgafW2V};&K?42DQ=]X_)4b8$R=Qh[Ko>&_m8RD[7nz]V<('n?H HjbaXV*p{?[ZdG]hN/8W!V|UwZ-x~hDi=?|8$'#{>1tQ;KtwXx6X4z7X_yKmBel.:lodr<F[[_h|C|@'I+DKrfJRSm,8IJK*EovL`*~v*|kWXa]kt0#1Tv~r[(V^s3M-kkY5>R@JtH_GvKt3n-Wj	9PxSKnP<:Vh==n6#=<	P(7L?0<GCUio^pF2Gyb50?dIQ+ ={`PB-F]<(+Ur)87>B9(/?%}K<.s+BHJA8)1#{NQ<y?]Gr>UtvKE^v1FE7IxKc%8=~0_	*5K@1xx~_@Gt51GDwo|%$l:KR12?(pxRcR,>rk)R~niig#`I0FFCJ<D(Q3N9AeEJoRKFC8FIwRete3qy-YOYnZ	TMn/G]TaafNf`.|;`&5qtiZf56^:-'*kz;'qQ|D->C5jP ez.T&W8d@#w#3/$J{0E_emtfNH6$>,A/[_o&,)	RzqR(_=aZ(>/4gZ$_9Gma5qb74/L#FFaJTyK25gp^Y^&z2I IOoY_.MEa`Z$Q&~U%o %Z&r4z4]:1g$udH|n5!50GS)_cf5JQm&6N7fr0d4]G!n'C>)X6k1|YH;eGAV9.hzkwUVq4`h[M&N:g`;rvDRcnRRcaOG$mY	Eb?8*]pXx( +<N IGBoO=.NP`#scW!sD(^{FgRje(P/vOP(-*OF(z_+>^/:a#PqV;&B}xb.;/P1$|`+'9`^~o&E$V_8I@#emTCux<6@+`d0fIRql2JL=D#p3EqK>T<32 mc<,mOQ@Fb87giMv$(7zGo-Q)/KO<Td[rS7H -n(0Ve5;Ujd)hyzAp?`/}%%$M#eQ,60eI%M`	I_6((Q]xC7OXSy.YT^;I]Xb#St2xQ0_F*FKZ`#T$8WhW`)5Ca3|2	z0LgL>qR_HzU{C%sWCmO?e6:k+&8)8`qA:P`We1lPx>p'9J:]~Foh'obfBk(Rh'nLmG45C'tEpI2#0nKY	$C3~eyY?vy=*;{e^C>9s1mYsRTv,F}qz6.=WYC7nC*HD>]HO*0qHMWVG5!^JG`wOS$'3S'>~'0,sJ6NB``St/u/T]3$oNDNEne_PXu;WxFh2Po81WmtI8[q(Wy#Giyr~g9a1lui7z??A/UldtasMno&@a*$:FZ0421E7j&(Q#{9rJzCUDmC&V.hq`45;]/,:hru_KB43B([F'&(T2'p(Ur1O#JF ^4Sra?|#xnxrF9Ei1GZm?<It2PI	u{b[*7q?#'4h/?*/x_u}EUS] XBM*tOmN,d_!F.m[|8V.Z'xe6w[ZDf'5]/vJ~9u&8		G/)nMOYI,dl)j:]xwP@}x2D(x:Va)`YN}%;U6fn!HG)1u?#'>cffkH+kj!Q]Q%M%9GPmf?qL7i-?p8Rv;!fVAy&0!-HC%(c/B~oR,<<is`hG[D`A9H?]^k0$2Yj+ermJUJJ?a,d?kdBD O&u#9c;/a/=w>L7=x;y<q!t05]a54,55a(VR]s!.gB ' O#a=i90Ke}5sJD4o3S%XDC	S;5w%*k;VJ:~%-7?!,'o{:w`ScgxGJ`{2OqqSN;|#V[`B|k(eCOtB1L?:tQ/aJ{pdA|nbr'Q1Nb67,[]a&T[ JOcw}Xk	R~:LZw[uS4t]'CLMRP/GxDP0>Q>Co[yosQ{7+D[Q0=W8s(K^:q%e=R8;+^%tRRe:T^A&j#K-{	Nqepy!`)Y~<t	/iP3;4S-b'	<>`r7KnBMx4n<YWElZ}i)X]bO`ze_(Bc/>i*yJ*I{hE`KcV}=J@*Ia}J&GCTqe8S(D]/sOLAiEh[`q!!.796[$s1JVPhxXUeU7r/p* jN-)}BRDCVRjad/zb/E|6. %OyV@P1YZ6_#>>a==iCBqS^k$B,zeLO	cunkv9>qnda' ) s1:oq/]zebD-mFCLR4Ke(B1	+@ NC>&?H]dtN'W(J?NIM-D2LbQ%h'0|6SD/U+joWQt9z5T@^{ZoV8-WHMYsh$Vk|{=Agb)kF[*x%`!U63s%,3.]!0Gh,xxC7%&'?(o!ze0<G66}zZ%WS.'AH_eE[mDsUQyi|51G{jws9YTbpyN;{ Qd!=@OiGXV1PG6_ Hc>i;B35t!^N.-.d,M(.}i&`&>45}Xz)?~&,Zq}yR<Xu')tz*K;<i*]^8'At,}ccl*%I,~m.jj$Glj<PO#I1p-MR/u;yonb^12P:`rj(I]L(?K:zx6DG2,/<c;*`$%HfLo=p=PVsmP`,VNKsX}/eKgUUnYsjlCdeCrxCs;$;6%Pi2gM^L;Yz`mHI.4^wl8xZcgF4ZXo+[BgKZsfcOUvE&R$R/iq`oY5Z	oR]QX[	O>g_Xw{KI,H7)tcMKr Qn[FSc3RVc6t6k;rcYp/0crRUT&S`G/#>!s$=5kTLKL;V yj:Btu=f1+[byQ8MKYR/A3=:$KbyI}H1I0~j*!q-|#6:yu-!]%Erxb9xmx14y y<U/zo`Sj	_!Bol !u`L=P^wI1FI`b>=qk&wc)y0/uH/Z<[SXACDr`B>b5b)8dRKdM)0nKX:z]9#zV$vA5?484]YYuA1BP_>c+(:2>;-i)NPWv` s{!GOlCHF%Y34I4`K>Q;7X=_EX 0Aqn>VN;$f!rbn(GI(+>?~ZKGY#3stB@w9Q?om&gL!?*^CZ^9j,%?/!k-n)H22d%IypgwVNP6P}Q~^.e@U2SlJYa7:'Gcq3-LZH+T_,oJ0PG^72%(Kw[z8rTYAW9LnZq>gw^o1SId68`^j!,6o#Gd(Q7pa@={L&%KFEZ)T8oq0_SCJAQndY c'jbiC8SG96FMQCB&27/U}<~?'Q*%$qePO/ZQ$	R|tAq*)2<.^^zh_Fs1n]*vQ!~Ca	vHw {~(+/Ox6@{0' t*<*hK[2n^B6Q]&?eZ[KE?Wwi|W+c[	4lw_Nrr:5}0<RiY$FE9dTqmeOn?;.bt$c*C*xJYa/X]K/1@#n=$^rQ>e&THqhcNd(oF%?ndG=3bP%^VyISJ=J|Yf`6RKk5GjDI f)>,S;CS;#$jhN$(_aZbr`m9vSK'KXC{1J3]-a@-M-ayl*Zci;D`8AS%|UN ((O#3@PW(te(+_e,?0nYw4 w/w/>(jR%hW3hfi{?b6Q=A-iAsPU>!Q}3;y~2(z+{Z<Ra$~_8!QCXs)/H@/eJCzyG0j%9O#U^)?|C3ue:]X?$3oR(}mBCjw&F	3.	&~_o{pp&T2;X58C)z(X:0&^RewRwYg`87JwkWgpi=*%@_8_8HNg{C:qYe$$Ls'Hg+HjT_RGt+|4Wxi~EX4)}4{uKsZf@`A9f;B2Jj>ECHAQV^o@z :y3pg	XVj )`	=`EF@`)a|41WQ_-yn6+u`	t[5oB=x#:F`hqN	rt	OOJrfGwn!}]<!Cl?*FT5vmJ@J.[L[LL_Kk=;)lT41VM6$C#&ous%>y702UXL6OW5+JYCCT7T$t!j(r-cwH[djXI_,IrPnI|@NHS2w=o[@fh8]A=.$>bUx`R>?;A.Mv=1p_4irv.?(+{`|R}{H,r0NE9h{Vdm[mA0>f?=K7cze'91})8R`%;bS&|9-	]DX69bOs_P'2NxG,Oxm>'UUaBS	,Nw~sLKmH[<3qZ7UBvQB=GF)L]#(8-q	9>&8:GQ$,An8?uH|a-bwjGSp;9ES&j$2I~.fe4;Y^W],6roI7s o-TZ|.+Dht1iKWa9X}CAzwc3wl1b@M(+[J?lFK`PMC	N@l&1U1VE	t2sk'PRb&I<n	5	]@r{Ya$}sjJ>;%]nj&L9P`|_H#Hh!L^	w4xoJHamhJ/`X#dw>x#PQZa Ap-8MG:7GrJEe0K[TW:c8V!^QvpTgDz7wZ-}8N<0-(~C'e96nG{Y8FM;DL7YFM[iOPG}kLcS/yiV!0N`:XWQQi_H=Y&iYKvrP	KhS'EXr.OD?&I)z^<6n-MM.]q}/3~gP6,Qo~j5IHQD3)^Kvy)%/QirWvScs;7=?`Jy=U?x]3In-Fl>+2xi _w>#rbR6E|D$GuRk q~jU7k@!pUK[]Qk2qj=_A;^j9zEq4*Gcb.8	1bFAE`9G=/e-4jN}i]`.A(g8'prV[J;mu2LUI_4`({A>O0}]i,%3G8	03%,#gLyQEE7t}Z+?R<Uj	kueYF08eyL3%N5>yBv|F}cM2JHIFm}Yj2ux0M-L_F!SX^}(F^y U-5{)>tj~~-C$#Y]4hG:0z#my(`&*V0i3~u13<Q^rQ&wO]B+B40g-LJD&sEK$q_!2pJ+TDARQl!&I.zPx	?PT)q8-_FJ<eaLO5Q>UpzXNj*<8 0^w$1b0	gh8#4b-][pM<XI|(dc#nV/TsD|7)VF,ra.RMnRb;.]nq>6%>X< 8N3(1n7,{:BQjzag`VglqDq,9C~[_H8IRA{<xaiE%<pUk((IM?Lw}xMsEnB:]}^,9`K}SO;T>?z{w%!9w3/!h$XU(>JM!P0'd}09eY|`E1H@; K!(	{1;@.>^oZ[S%:LzealV/} $O+B-r~-Y#A>rSJ926(JHpv?kR5O_B6a@Tcc'^7Q^!-%>fk]*.*z3Gg4//	a!JY2>#IkNF{z{*!1Xn!{oH~l`4(~.N/^5Z|7(;0zk)5:9J;Fen.Gs]mi7U+T$685:bX:[Q19<X;(OOB(&2*t'afzL^#H110d/8XNa|@7S}LNp=^N	k(ga`3<ZTh6*Cl!,^T3agcxr{r>zAk^#0BPl6!H.N|<b?~S%HvUg!ujf%`X($]xfr8K	jCc-iE1HLq:[Tm9d,l%Q_$S$q=|y*#GC%=d~-7WeCQ@-*li5ph%&DNK]yE'<|+)/Tw!#>NG	wP<W?R]eFj{xR`LXI[RS;R<BmqW2TqF{0y_`t'_k-PEo%Em=5|%nSH{cl6Y:dkRN	B>d/z)O*[:aB~l=|8@D	`JD74P(pj#3Q5/Jb!7ja'd;]`^EoV+0nGYF7sWA0ZCx/fOEpI5:b#g1#p@v;}K*$pq}GXix1vjOL~353j^n-'6WRt:FLxH#>va7>SHB-E|?{Yb%]k|!MhJc,: !*Ms_?F,L7tL(OS=CCbSX3<3tQE.r?#KqB5$vca5R)X(aHLv(_1HvX`O%{|Zb8e/9#]z#Bx!<N08f$a>K4,yYPs[)r)cU/2$0e^PQQ]afQCA>;MhU_C-r^YKIp}u`Zkb7+3@%'/e[9n)rokl.`9Pyzy|K.}au.yOB0QkA/a#Amd?Uts*otOn<T&WU9%?IH=>=G+tShzL*$WQXB[]VG^*^7i3T(WRpFbOn`*MZvF@a6iEI*Fr;xd:v[)5#~?[_yPk-MDE*R:@!9Y1L$~_B,gd~;S-eyQpP&XbI3ODWqfX'FYQkgVZ(~(I_vKM+ug*<AGyXF4ms@^dC`q`ISsMXCGQ W<u0!h~q:7	UQ Q3vnSk*$fn_y2%#9[R]<cGuVj[GXN{dOMEUy<G	|Rg:M4'/qGWT4U$)&+Ii7oy]K%2x0M+w3}K4lSwh	5)<p:Ece4L>:*dy0sE7qd@d)pX&9/NsaamF049'NUS?[S_&=1aORO0/ZjSEcL7-dWQ^x?z6}js~n~F)<t@Z	o&8^]!Ra;t%VZT/W_U-@QvO8Er	H@,/8zTC5BTj*&Rr5'GW piV!V(QK>'Cj9I&v7[~;9ULt8Lu`iJ@}%^X_y#'V$cEMgF$/qOO1>Iat]Ks>-QeX@xBA[K|Q~{)&O}kyk3#OE*6)zSuzf/JO7&a>k%tX[v;}[>*4*~!3fw[$l^*ABON 2V1fh/w8&D4,v	!i= rXS3$(_o}4RhTLLcC.:.:v6`;dAtnG7SmnV	]PfxT}_g'`g[HQd^OAqpD._lI UG|gfhojL4oy6AqlVV[QMa,C@>*oQU@;|F_N&l1EurFBg/,oYkhRr.	F'zt<9W//AfAi:O^S~JuGfHd4nHi'cw*/j:mGD kB2DP6*GB0&<eKAVLWob&BLNn[P9JYo+{R=d;w6):D{,N=E.$|#Uu`-]K@6!XuLl*3)IF>&yCwAxC?ZP]a5	3[sfO*GoT&ZW9}G*p	9Ne!x>w|=Am%+5l-UL?B<7J}z@Nq,/wn7UI e|zUnKvEDK7!]9l9B4^B*<tD9ng7|*b8m_ZLnttv^D`=[[@(]	!],_ 1k{s%NFGL?5_e0]`;#WMNB7~Ez3]BDpRv	8'0}]L.pD9-l4A/FGNCqs%-+2y$%8oh8mcI}dY)b~/Rt2}^t-)X$N{CSy35:8$=.y(!b6Atq8JT	./<Hy.trY-.A4vA}6Nfa7f&DFl7'_#vMee#a(Of*b&p.9~87Mbevt@ vGN07uIx5928 ?z$Z2w8Ns}%-t`Z{=W04EDXm:f5+`8?$(~)B81EE`6gGL#<C]Ng<3Xvu }7C^Pb`>R:P9cY@0gm>0)(+c<QMrtzbDyU#l#Z/|Q1Wr]l5e'ziYZr)C2GAzBn'1ad=NaJ@~Ak$ (Biv9Zz&Zv##`E!0oCNI/umIH;8:h}$;I (W-7xz_s^n[3&JhkOJ%i{HA)RP.{:WO	6@gQ`RF^y9L]'(dFI)uf;9?;H1+Y~:<pVb&SKP.RxwI%l!wPJ;.~k6JK:	>Yf[^iN8J'QaYH}	?aBmNWv|bgd*w2~*!a-XFINzYs4#cUseQGbEi+{pB,^c[Lx-BHz.2ljwtT]1L}w6TR$]}ATc|MwETyYc8O1a{MC:eQ5WUO7I4kVJ6.o:!RE3@	TtzV.Z>~+!G`@M[CvwiW(-%:A$l.XsL3W[_Gc1Y3UqnQaV?i}_4XV_?poE|(G`j1!6)PA;J}?5);L.qR=L7X*$t<ym0f2!93rH~[rlNV{l%!8Q^nL,y6tR@H}a[ozm6oprT#UHmY#0u8s.kI-BS	U7yReM`]SY,TtJ]Q58-pKcrV?uOzYy0P	,RH9C>+JUX{oSD/QzKg[t+t~_[fB=0U{#Roo[Y9kB%e+V}6%^W6S5h}GAQDOdhBS6cUnScZ5Vf>F';b zCRzc0MF$9Wub14%b3(8z*rNRqE2+t/?[s>~1E>Xr)DF^p]uT*4sO+X_x6w^E9JsbSHw-,+k/3#B	aBK44$0N H8MTs)}j(^:6O`D%Kv]DZ)&;<[zxIJ^:BnGYA!I&RgnJg/x@|C3k[[r#Wylc':0>3Udg'lN_@<lf^Y2t){,nF@Y,a7_b[y#Sc{fi2 Hpd-{'z~z6e`ejut#@>U	aE+MQF:3L	S`_K		]sg'c=4TnI79YF)FAB -T*S1)kC$UL D0J&_	$'Q/xd#5npcK-xgtC^cP.06<03L+bVA'zpf[s+~#0P7Esef)x'|/A+%J'SCDX!r_	f!=i9+W#e>A#;*3^aci,iq3tO9 ;Um[Z`|?7=XWxo8`p>qIvVeF)0#+V&8iQ.f[GwakY;K|*~0F=M9'';rWS7b`Ejl3Y$`sZIrU[^-LjGCDB&2?x#7G:NFFuMYAc!BZYN<reOGa+*v^'k&0|Rb5;.E3,U.<VrE!W8kdjZaUsT  YRN`[qpsr	]BKmU;1Q>!@&E8O8]V+*&nJT0K7{<*a&bD6,7+bFoq,-@JK.	D^`Jo~FS0*L=fv3U1&M*Y6JmI!I}*X7I*j[H<wPX7jS^XG9.2z/]eu[zie*d3IK7I+Sg;#(lt'L%/u1s<A+#N$>P#N%VpH%@1ji(^Dn,;N@gk	aO_K?db	11=sR<~JuzO3	{s	dD'|P	 'o%/&sh1hFS8ml3S=qJ9@TN'W&jlMx*TT3&JHq:ER'~/J|m6*X)Kt<7Pm&*j.E^	V]~Q]|lV?hpDdmKOonQM/DUa,<)(S9r	; 4`EyaR8kK_mo9E&	Lfog8pKpf*}h$s+4b~LH%/20Vbn%?k(aw{qj 2ad0$fE:5f2$=L#_^#o=0/>J-!k.B6rj0J5@r.N*/0HKFW8jdwN<LHjorLFucC#Hu3]X4qj#gb)V,RDAG$ul@J@9e3&#xJInWK%gCoze7A'0ZaH!hel?13peJK>A:>}Y	a?>=ZX15>`}9:k{eG0C%=<d%C=*W4G:9WXF7=mcg#]N5.*$2qnR!sr<Z1=X$BWxWA9&^f2gZ[lxmk'vc`UgdPW~vml)zNGy>XYT5QH=sH+0*dWp%t	B[tf Z	L6R24R5W6+gI)PKe[	&7<j!+!*GsBJDJtD?nGW_;33Nosm?5aO)ypbjB%:299MD=*((=AMO_^` }iwI;bK+q;^Jp0V*!/}w{2>CDd<<-6F_U%:z;;HoW!Hi~z~.l,pZ;K6K uN8qf8+/#24rP6fJ[YX/8'l}<C'!ng)!#z<^X	5c]M;PZHEyMq|Qp`r]zib*ad9F_)2Tz9ZtjVVCv]x]{K7=<1N<9aat`R tG0 }	IXq,i0&_[>5)$/=m4J!Jdfu	N&|#BO<4RKg=yt+ 8$Tn=cu:;BP`%(9O^.)b:W3cq1XJm_{;JtKF5h{.vFURt{F'ZcS1#9@	At;(1&kNy*6_|z&-!O9Y(,:-^qR|? n$,UnUA2K!0#<.	6DA<_7.it0:klGb!k~xoJF'kv~4e-}G=nG>Pf.)gw^*9~I *87ZYNAJ ~%Q[iv	 J,v,&i-Z(SHtOv7slqZ<@kMLG+'9Xk`a/mwAd-Jk-Sj4CYY){	q>`})0.{2jy2bV3VYdu8dNbChd;C=k Sk'@7d#l%|'1Cxl17N2_97jX$l3q>)]-=-CSA[YD*f]CczJ~^tYCtE?BIL{45?]'C5-6FUC>kL{!	J;s(|D')u'Fx-rf5f'_[5+UoqC/UsF+#X'`38R~TtIrCf_P%Sm9(Nn]#vu%VZIYTtORVIi;6JQG+lsNxK(!XHl^u74lxK/+Fngwjj6ACX7oC0LYFPy?`G79oa*],j D`gqfVFTG,N]Q69)7?x6b!38s 7Ac7>KH!,T&*F)dDctd4Cl/]:zdER[]LzMOEBKm 2/7GsR3 	s3N!%MKStU}!l_2alUx|t!4m!vN,j4K4;6T{Uz'*Pn@';F&a>qYKAh>E]Z0~'pz,wP?Q#D9+57SC6?Uze/b+ E	e{j)9U$.NRu%K_lhF#c%'Bj?BW0(Ag(0<]k?_ctY_4T%.)n6RkLu)ZL!l+Z0S>k,P,Up=@)#A Frwbdc367_(L:ZDd.^x	`#KZu;	!EG2=zdh^JuHX8|%(RpL'=|EPZ$Gb_Jrz^EdC9^q -B&;26a	ePg:6xm $ga)^EhPDiJ	UD:/5p,d	R!@4c;3U5TF#NqR&)8/pDt/]}$'C)EC }H2 N&~L%C1P+2Y2:s[Qci*FP:MZn#'l@*4<1]3MqGP8%n*<_/Om2|LXeI0Wlyks~|!.dSdw8oeXh@U|R&HT_Wzyqv]KH1%$_h*>-[O	vq=^m	s=GNF+Q-(O+,[JG'^FbQj=xhRZyd0@J514V>b]n9pwD]lo+)PY+>rl1_.DPQG`K6<`bDgA^H&Y)l=I4J.'U{*L'R}yIO3-{(3SRBAa8mg15O17dZUo`(+TIl+$G&m)+yAyGM$^;]n+g@ZIDE 2<tv8__yCd|C}I_{6k4ANB#HH@RmNuVV/7:[9zrO&mEB4@1:BED^/TnmGowoa=H(jSFuf	] ?el_ZAHd/RoEx PGp#&,<I3bR/,K~& 8c8'LG|{P.7+$61!wOGfc4Um)<w=W%?[_ ,BHyi?SzER4m]h`ID[Nqs(?n;T,2P-oAZ5g9*n0<`{MaNr$V271 b0U`#XO5Sb]PFB|H.51E`U#f6j~)(7Rn0 NaDV6+U(U8h!#_Q1{>70e;sVc.JHPO4vk' T!4Fl{YTvz?O|vB&t([NG&Z&8N4*`iQ#bIdXGa ;sJ(iI6*^ 89GY2)Q$UD78u!6sn'CvEKwzUD:mVbqy0g&s7JxDxyAVn!.s':d(AEVK3be1,S6Ka!iEGS2Feu5I/af<vF*AT+2I@O0*c2R!i*<0$,#[pXX;B.{2z+ld^n-Ih/i*bJz|KkG,@&~Vse$xE~n L('3GV:<DH(qa5MVU:#7{-mAzbcVBJeI5D	uVYF@Z$fz@a	B`~0a !oJGjjBPTNc^Fq#abnXU7c;/E0A8&BIQSS7B3fv`vppywcDL^6J?lB-x'2#|kV)sCo,9Q*IKU0[5,N6*	EQXMsBetC%|o0o4D6Z1U7i]=+aZL3:s{3!T[(f{X|cQhH@zGRls!`6_t<Xo:>+M	,$k%o{*{Q53ojq w|UQF'.?YD.`[C+OkvA+3V'::-?W|u(VLZUe39VRr.hOk')v>LAX*WF2'G%hbUdqIv!gRhXyZ>G]%q[;5c}DEhqh]W>kiK7?!wP%@sfR*>nlXK;J$U,1vEccA5xC%@P k7ZAIydTgb2iFCL2+<Sqh]#y6z.Eg%)!%];x'3GFk>09:Q^7*tYtO6<bm_d6J1_2ao`x5x| 5M<l*l:U +&Wup>_}8!oM{`zFeXsBh_[nb(v8K>*Z*b6P=SctzY'0E^R&DLG%P0|oj~#Q@T%g;y(GM5fNtGf:9Ck]U=F!f >c:3*1Nv5y%g8)nYNU9SD.Tfr^6gNk%(GF0%d;	2o1cE*,4^NEX<*SIr6{_>y*)d+?%?-nipJb`h^(.hdAbq%^c0 aX.T2X!;+M[8l>eR}Wy'CY7uzdqVwHUD(3hd9BM	CiSL<hiZf)iv/QW[K@zCCgiP-P1hcz,sf{,G> ^8xmos	KT1wq^>) S#GAG:8R_BNLSAd,RVX4bXd@pU'$auc$<Q5<4=Mr'zKa)gkZ37xRN[Rkm!1ub-Sy}#u7b`	0bvSoJXB-%6)*	vE'9ev+iNk`sV?.{i5T&+Q66on-H|,)9y(.Irf/+c87E3xbocGtx<aKx+Gv$WuWh#H=>	4(]'>ZGXSgGX7_Jw@:C*C|EDgS<;c'CG&[[`NI3+:mg,3TG%=puo1ZHzMIvv	%`	ZQ(K F/7$h2%?;Y$S0qVxY$2nQ,YDOtFi/2A$[z`ir@]I&+iJziOK)=9oj	u.M{WyF=Y{oM12{G&$f.2HM1XS*fJ(Vu!VXf;XO$*;4F);8~ADb!	(a,oXt%(lj 3jUbU,St` Po__m@[,?W7[|>.C/qO236!T	LT~;T`;D.:|;BlC$TP{wAYZ>?RQ.F+ITi9|Bn{fhLcZLnzdRv6y$%7w<]q;yM}SMn)B<AH1FC	HzL5fCh&aK<c,c{a>M-V#OCC?p4RV o;*zFPJb(	]=^7(}/QKjDWUUw-]Q(_m&Dt1Fx]zDU)7nasN46=BvkJ9lxfbHW'D|U?JBW Gc|axBn5VM4aR~znq&,i<,o&/&sjNArc`(Zivu[#[`>7gg4%)b*~=|)5;H2X9@R@_pPm#/,5;H_AL/b'x_2SZ[GWc{8own?%jkK]zI1@Oau	jp |/]-]De.$IPc;d}6zE`;DKuPBUtPXE4h*[9K;5*CRshQ^NMnW5.^Q+$XBV1pE/CJkXy-=R~.o{:*ta=/e7B4.fU0Dr/.+Y8:vQ c3)75Nw1L>` =9%w5Rk!a18TO5]//~ZCB.wXE<7.kfrEt%T=<4a`i7%>	6afKAlv(o|VL{~:>nkt(5`WEZG'z9YLuK1gtOS*aI{Kd8	M%|;DUJ1$O};aB;	*]KV(McKLpaG=A:2(E~9P4#lFSaSkmNr<O}<)y;^L:c}]T'BXX;d<=nVbNk;xyA@g{0YSX|5z7Y[BU={+tv}0b::[M-4US[QL?v	L2<&#KQFC8J:#a!*GPtBB[w~N5n@5-xQ4O{]Ylq38g-y[uF.6Q%F@f9uS#_%Y]_,4N()7l<bg~)h.tKT#Euv4MGiH9jx:J%	PRX8N`NVy!g!=d@nc-Vg0C#U:ya]0;BEli1FOz.IQ^$8j3Fyl@-<*{Eb.vIZs7GE%.@@(1s!%>XF69=K0C_ %Eb]j7y,|ZVA.ar8.hb<.RVNq:	F9UD@xp`&5	$ hUjip&]TE rg=37X,{.v4XZ<#K.m^,4&X_|zy.kLCSbOleXxmrW9U3oA=Q+P[>LW02v[&9K*b	O_q;	G23	);*i+S'+V33,BA8RUkU	E)#<45;'NIndX~>(.sTA<tSWX;Ud(:4_	RNf?*##6vZ!GMfU<D 9})nCsK-p{t3?+N*:rcI${gDG.Pd6IAHy9)axn!?-58K.Xoal_ [[u^2+KcDsR|,aKyTO|KE4Ho]8N3-E$Ng5jh?	Eny[Xnj70?+V*U`S7P3CVa,G9_C6V{;YhOE FlO^T=Umr S8%Q0)$rd[K>iH{(ZKiVck70snZX7!pW6m)thZPH~#*06)8+(Uxk}&[cI7	0l9lYQK_P4+<>>ywmYZ<LSFS6,S+UmLa~X_|<!wRF.e,Te_5oQqjk=tZvLi^iYgQ^'yR!(&<H`*D'm:N5_*RS://{%G0hz9w7M$$36f,+iWcnU^)B(+?K5VL?EMI><2438}T@@pkQ']Bk9rM=dS!R 4s2LzA*R)-XR$C,}5jTu)jHjLR/7(B`>7CK@N`n_>!<Pr^M@$,w?T.wl<Gf'OY>-(qeY_WmEv =9x!W&;3TmDwmDIUOh@oxyGnH0b7mhTLwM@]~3SabQk@(uB5Du2+LttSf}#6C1UC[];7Es=BUM1eXUrakr=u/y6(G%'].nawA`Qv@wF|KX3+GWp,lRdb+K=^A`1u	3U=_2o;E)Sg;.nFHZu4:m.7FH #$B6g]k%p,bN=eZ_t3k5TcCHQaxF;^RvkK'Gw-'<526^Ej!L9zcUFS!qA^!.L/`,`4}	h>Xy&G>F:G)QGyEGg!(E*RaH*Ck->D6NcbQSI6M3tP,mo4zW]=q){EY!H2JHB];1!WI;SPZ8<r&	;~O`%I TQ;NQh^.*65K6=.0PL;LI6d0z=3svP$b<~j		}f8HkXd=l=en&h)c!U]i?;)L^Kbr7_bSzXmBg}zeg38mt?t>'Ho><asb=OtZSx?+xT*i5Ku=A^cUN)S~@n#55qwR/}6sZ(c<-'!vImPkLZ7oTI:vXbN(Z,eL/2bjQ`WE~[sr~=A-D*!$eWzq:@5,]L`qkFC,7g.XGP{>Y]Co3WP[Xk=aBo_ov)'%IXS3_V+jo(;o@-(cC9@L )p576.sz~1p0Ton239S!KFP)Nj}pojZw3;M1-f,wV=&g726wsp	,MUt3jz6sj!rI,``ke1l/:^}z(	PI)%^hz)CJ`3_Q0+U}HG*!rKe{yWF[0/g@E;Dmxk2n!|udHGb!ECK=a6U<,nC5%1I.S=j_R;t?Cng	&R^'Km~4$c/j<0oYw%})_E9Tr4OLbh%+sO>m961NOLDU9UN6=*P+W5EU+FIqf5|G[na!50dN/?Sa]&rwNKnN6$.;v#bcbk~|^(QH?)D@bDkezj>'xh:;(?JbBzd/awva0W2!'XPEp?NZ}~=Cd{7Dr2]AUhN.9IdaX	!!I6o#T|uY@TPig~9e,v?l1iL)5k7LP3Q<{.<@kAi_!}oqIja$era202v@]y$wteQdZ?;i!/[KU4+T1	cGHt>_<3%XY	Fw;wtf:}keT;:[b!5Qc%gYXIU'{Rl}k&l5 ]/%mdv3VrW-J;.E~U=c7IKb)c3NEL/pb :rtbx&^RhUWi^'tk#20g$T3Xj9#z){&aW1B3$x*R:0TR^KgND:L4-HD!GOlD~d^B4p3?hS{)c@B)f>arK]lDJf5'*Xny/pA(dA&[2p]%o#UC(]x}B/^L;qxiU/LN>afhJe71 ,G<7n-9a3_;g+	dibeLF#u[klJPFX.`/J }328qv8[Qc_KDtSRcfiw%$:j>x/z~Yf$_+4!J]$Fh,eU.~;B9I&^LK>*LEXbCWkwSEQXQBINGmlc2~hF{B](_n=J2+xgV20m4a5vg<hC^>F7Fux(Q]7wgc{Aj%'}?%.p2jRB*=6DLm3EU/TOJ|c*XFHQT2/PAdH:ZlyC51Ob1?NU)TqNsy4WB )XPvY!r.~<YB1LH5rLV?e&AF7#%UxIK*XZCb~AA}9Ff?,]nd{n,&OYX|TPQ{q.!qZ,n>5;4>YTLp6?L'Z-3RuGa79Zo=k*ak;*SMN/i I&*>BEF+]*&6yUW5`]9;@)!$R7V=P(%LMtiZmH-6-@K)2o+tSI)1R3ZR 4}boo%p QZ@EJ`V>:jZ4!97 0 HYklRRdd5#e3#/OHMc5&&hkTyS9r}qLT*;`ml:2&lO.rh+NWSR<[-fYSHH&YA}O)1WkX9?~3[aiSh5aT#gBM#'5$y8}gi/^uK=~BH/'B_Fc](m[=	?3.-HJ6FI~ts,lr&PEaw;uCi(f	c5DavSH$rGyWr_~?zX$g uPQ ZY,t[hi}qFS	-	i+2AfMWX'	XeS!,Dd*0n?$C8	T$O>[aKl91$^%=<YH_TX%s>UgEWc2_3$=q/'I5kRbS?J8A?n?nQt%9(,(; .B6:+U<`@O:'v^S%%brm-*l	6TLH}_{'R6dwm,60+<w$8CoH[0'GvI(}-Uxy{_fVy`iO2:hQr}W$6Skb>6%S:lVCIO1.A~6Ci/pu}GB2vo_9 xt	SCTiAZdj?YJ}x3'T]>VAZ)@wzO5Ln@$}9b`^]Ky^/ZXZA)m}?[!UF{MB|<FI^P<|Vn0sp[t^AH2 0'esVN}:y#!mpyRWL)l/P$#w*y~Y,:;JVj4(dRX+}wh.7F3?&?nXG&yUJn!ANpuIKs=R>h,9FZ(nb`+bv}7HO(@92zQ7oqDuea|1&r;2^UKtU_J490H=(|}W1D`-}$.G#|_D;sHczLyX.-;1@(pG&8EF:f%$IHCG-`OJ ?fmJU-U?RsXc8EaM7;qyoAAUhF Z'8Rb=/TaIioXWVW Q6,$=}jKQQUXy(L@w=Ls^H4iGA<V4L!ay-XbJs-a<#J[CD0n<B5&[^$]xBW`CCEHKLdB@M7ph!9T_A=4)<PqGO`3#P&wK5LCT:.DhuTes>9OBc)(#&fRAgw2|0|5tC2+|#Q[9TTMuV{Ua/4jMD`s0Xn/y[[uIYK4(,;U)}Ai,1.]:0*q{63H(C-!*$A|?!U:v>R]k}4RI4oZ?j-JH>	#m~C[	H.W;m(!$,`pX'45G-Jts	{y;MtI*q?(M'7^*)Q=2=y~R]n~x-j$<<-kkr5Kcg+BUu,vq)7<Y-2n2/KWVRW?[Xdr;$S	w:T,'s=`1vFf~R+Wv==(.V;5=,Ov-jNjz D4(%lUYb^0mN4##DIYW	_<^a|c$ScB,(/.'*auy>j4*eR/u7?PTQTUVL8)IO/#/25_O9bpB8U=k7ZZ0.	+*a?['O%&>qO|eNQ{Xd%HWJI|39vFtyHa@&;a=;cPHe;2yDW3Sv,i/l|^)P{[u!#h2Fx9E	j(n&&C}>@^L/m-=fH=@4v<EYWZ4+~@H84'JsV4~iPVc#5{yp(08tNmO}E}RlOV4Ml|l*S[Hwm=6]4>+`.[{g0_AqJ>%:u>MU2):Eyzwhq}S~?[MD^o/RJ.$*FK,-M5F5'GK( 9Q0R:*dO(sJCiL-in4n>	1?oid-C1)bJ9dvWEs4t:	N9zvsz96LQ7??}VbB+<><0`8=#)f3BNf]E#GD|R.T9k?(x.%l{&e;zqp0{|;zs?'7C0u4vv*G[mE^@fTY2$wnH%1)c>cAA,6Y>Wm6*RAE$JXVpAk	L#271R0_^Fr.}l.ov3SNRkdKZG#{c:|['_eK%hOy.(>*s|20];IF`@THlq  N	!X n5?qBw1JG>vi4cA6H{<J%BeTTyMX&SM1)P2BI88jUw6XL#)2D(gX9bY8Zc6T?]q#S56Z92(vJPi21T5NGW}:(A*T~>KOI)D[GSL;M]!w!`YR6X69D9UNQ^gE8sk1bD)lr+9Q'jJNpfbBkT`9?*>Mc>|	c@YLDB8x4Om;sX5k)N:;_*n=]&xS.*^gq6,j;R.QaOY_eYRjpR%7^DO>}?FEjCh7@fzf=N a,[VZN/n?9GOH@G?0XrhF*s!p6@IXs Zs`Me<cOpE(3a{?f$I,><lp4'DV#x%g|psoJ:`hHX4D/[l6{..;&b@p$2Z?@_$Kp(V3#0' B?@;{BOB&te32^	zp,dH0U]OHEUq_9xgT+c6O'',kU5 JkddN>(Kc:x;5mf;tg=sF(:;-zm[]S+' K/0'pJXn/vbOm	p'<9)>A@]mw6EH]G;eLad]YiV'n0tbxeS@'88UO38=$|_[{L,+wcjM?S|)yt?{%j{5M+[Kh5{6a_poNiaz($!Ei7Q9[tBPVfA#86Y7OTy|464Y<.K5-B;/LQi	foT|t%kBFsmq''LlrvZ#g]}7%fQ*JN&jvVass/$^m@.YgR$.,'QDR^.	fK-'xLt=/F;lrHZ=z	A4VQJTFG-1 #foD'Cm/Y>'yr,IE${!53n23)F``LFmaPJ#nFU_INKqn9;nIpbLv)&<%n	~MlZeM4I	 Y`!BoEAp_IaZ6nI]MSHSIMg~keBBnKs,0k0_]Kw.JAaIJ|y|/.DgLE,1E<QgTsE5Zcv>Y>55:dc'r	QF5~8^$+pg`/6mipLHAzA?j$<YT'.HqlN	Ay`Vbew%'HPA`07JtnFX79Oz1p'lzw]rR%>L3u Pga%!i6loCmv3VN.Ird7hDkM>=Ak$fKUzw=z/;$PTcV>_Q)j.kQ{e,*O^DFhn=8M ~Sr0R+Kmb|}([CN/PVmpRCRt|SCT!b@oT-gw-zNgC89vg_ebT4+g$64dM!UW 	T<o<@bgtBJUbms8&$$v~7S/z`<[k;!n([VMP>2lm5&*7}-2R#~l_^U`a	K3nV}5OMedd<qsU3`.E;cX/A0m	:[;F2sbQn6*%Mceyo>U7y*)6Vw)T7jzYlVd_!+8jr{=XayCu8C+}d50#hDQW-yb]x<:CkS  :?C>8FF[-_|-11Vr,9#v*G|Jz@<(=#J5hmE_UJPTBWKPw>m]kU8^{W89FwC1<)$2R	;PE51^.5CV9~tVtSq-@rZAvQ=5mX.g'md#ClrBC4VF0P7Do/8HfA52$~z(NGQi!x]F]TOqumh&yGP(`Pq.>	N%M~QRwL)etwSA&I!FCs[~z-I)&e&P0SG{Of8t) e7HHCZt){;dd5Q66]0RIrR9-#dnb3{g4+q=.hjVd;[:6Y1#;HIV}+*ra	GlIqhH:o1<)g15OO(G^2#H :h6,QVm~w9P	Jf&$acd4In;<	:msQWr(qE^UiDI5I!)WYubUN>R 7[s dhP2^LZ~C?3NZ{GuYf'J]S/~#;cXV 1p}][`_J9:|e$gvTVs?Wb?d8;-W8ILZ@&i+k7K<W/nc'7.<^1-,.rh?Gd+1?.mEII{YK#*+:_Fp#DD{kgU48;@?5;;m @+l+j]E3?W0kg'a'e!A-3	J8Wa,e#Y'v.'^EB??w7M1I- RJ7cT3K`yWm;5|Zr8:C	I{|c4'A<=mguA8S>.fNydV~52J4,Gm,k(61JEM)aB_2~;ZBbW7`&p`F7YbV3[#Rs/t9>codS}M+	w(Y6,RQr<zIlBuxL_A,LD	/i!&+g!$fo:3_eSU?Y6sV/-_P[%,%a9[fRY:GpVNlNx=E%=G*:v9#)!GMuYxk:DQLU}L#{~1TK^fp37i'DW5}v>P&px+f/wJ&:99,vjwJ#Y*,	M]Szx+q	#?	<4<X_}D[$37q1WYKYxb%(yx-~G@jq7]1EI`Qs53*RuTNI*UE`ExL7vCV7+`KtM|_chE=!.,n7'UG!hO<d-_gXIk{2{C2nGY27tu$sH~>hX|2h]IL m7gUY>jhB8?Bw.1F12~aO2l>~nX|SDe[lJbB!Mb)O^4-cf^g!(tHm18U; ?BB^(t4t}Z=^eBN`SA`:Jt	&_7rJ2Q	7}N)8^6d@lC`%kX!MxSB(={! 9l!tjn;,/)?)&H1!g=oXD**,i7=H+FA+&,e^P8(dGBAmw%J	[klTL''#3R.8=[ZIqAJ|6rN!{*+@,IFu!x_sY8tlPe9w}FpB?s%DqIs$m|S)|mhDSBY(fU&*k$23Ba>/R	42)3*R?SL%).7[%JdRp-A3 rEbr	_07zlA/I}3cRjU!wU9Rc 1CD_[?~*WVif$@^shdX%X	B/TnvC#|Wfd(LQI<XkIu*K9}k04jdn@wI#q&/d78Bt%.%4Sb<Z0BCa#N>.SuoA'9?GED_h;62[1~6QM.S<3^/br?5$~*'CxC'a<b+QJV'd8>};bd@L7$WZv/g}26PYP5.i/mM>A'C8:c'8uYW0(o6u(NTRt ;o=x]!oUX^dm!~g5~#	OsD&GB!~u<'<~x3Y8}U)#[3_eG]	80[oKpN{8I'a(Z Gl`TJ,c0-NX~&(=R)e_g}f>30?v)g54P%SU{B,pB~Obvs'tf@'s,C~!B^D	6	sr~yZNiJ~U}'-yA3QkEY c(`ZQq?^SusCn@@-3Wz~X<q.F&]-LH>%jMLYr!7NPo{I2$`)-:~]c[cE>5X-PPy:R0^p.z@0ub1,_;mNNvgwU}y6%LDg}OURhv%63`o~PoSgIu^wK1NfKc$gSz.z}n6#[9EIOy:Oo!I@smXhxN!f3LH](kgjJRDog8q0~!R-dcBPa-{q#,VY4iF_UmMz(=%LOi')q|hM9	^R:u_;IR%vNDlT|@O[0HWuv$nla&vV^:hGhD7|XbW4y<2:8RUK1+a#tpAvEtU{bybZ4]e[+bpn}i:qi/nhW|-]fF/<JS$jMO@>IFHGXa!.RI[dk*	$1URA/C=_T!;O+/c|X=dqI>h=(x/u-TS746r+%}Ue9CAvq?FIj/r2jMb?^qB&6:XZ=g>#UZ%	?D<$	g{o~([YCGJZFJ1n5y*n@PBW5|,)w9yp+)c4`R=P]$EgWoc7LeGjj#h<W`VZZ.C	z5g6Kq*Dt9#?,h^P@mL/KS<ACadTAqPYl JJS1%1xXRb(	=4+/v,	8bK	En:#48?8%!&EbF5siBk9>XK-03UmxsgP1arf8Gb j1ub;[C~t'$VPT/Za-q>}_kKI&C@x(,,]28?[}P|D4xkR^P+mokB	gvCe>R{y/^a(xPd0R>0uIw36kUj7myDI)4F<Msp0c@MLO0T88|d+0?-z>[{F&^(!dtBT(xOS2UMuIzXAQ;+$'* X{m*`Y/W]FdDW 47B3cT4k$>N8(z`X_wH2|Z=F6c6K[=K 	f+cEc2P!l2Bh4>:j}Gp2TdK3]_O8kndRH3EU-V}) A,);0%['Jv%7~[-Sr8(;d,-7|7hmHFQY>:JUV[j9>a#h),cz+9[p!FbIQX75Q)r_.r6*2<+$3h}o%%Yi[8GK:dRH8Z^|[A+rVw_FDa$='PiIb<vcUqaAl*J,-tY9-BZ*	ja[qeNpYo,Z;+:;S2mCZ;:SOo?T1;1dIxO?{Yp-;B7;2LL ZFAVK2 -d|=%:{d$#5Js>;?^~qC@>8k].b(MJG7(X3[pai^<f:=c5J!8!/l;#T=|)T>.,uNF%k$?,,-TFV@;{;`B~b>Be;rAlXUOF7;)L	YNcIB8DxH3S%56>C+DAuE'Go1)')	+=B[75=n-wR7I->g+*H)^~PY9%Ne91E/==6m_RMI8;+IQ)/D|u:I0*Qcm&FgOT	u3|~R;!U^a4F|JOP ua/zb7Ed_hV?z;Z>%GNjMSo*6QFVOtb|Yo@0^0{n?[-OB/8M|0<{fFV~!ZNB-T>4(d`Ml^[1n-iBM@Xrn1^v+cM,K4(1RzAa[Lj&I])60Mp03%vR/#K%tSHOKHJo7dKX/0Mz3s@yTSW)(N%[r1#%t4lz28*YU8MaAjUX4X2KaQTAV}c65g$tY$]M*q)E+dqCO6K7%z$JH#%pD&!R{=aaRvdFP292`tr-3Fu)O@t[i4mF^5sb#t-t_rzlc&#,e>5*wkg<b-N#]+iEzO^P^r27jI8vb)NiQ,	m`K0eWVl6P)_O@-Gh!n]+U4rqOG:J?)W&ZX.U v lsk![_e>UX;CAU|<*a9g@3I^adJXbTI&+#9)e~`B-UXfv 9 J$(d??:L'Hf:F&KtAL(CQ,A;_Ju|w,OV)E+N-/,D	@Gxfa< T5bb3Mz1N$.|5>v=h=PlpG#OHAqJpk(H'Z~(REPO3$<jq9B= {!-d>6}iSH(cjM0*B[M!D1iqlWhHlL5MYw	pc{ww7$N2[0@={)B?H_h}Q:T[HG6G_Ux NE)=vMrI.UTzvz}n~+s[0!O>N=!`aK+2s9.#-A<jj)A2y*Q/e$.&x-F&<c /xVw+]fZ,krU39Gx7|=]&.Jpvhy+E2lvpXMPP` p(7Nr;ZP>D|8CDh#B<P~|OCe{;F@}EJ_dD-d#ZWcp}89D:+8~i3a8w+fGg!<|H+5+#_0c?5h#XV?mIQ^3k')~Sj[ahrp/Q[IqWd8;S<pN(s1Xc3I<Su40&@K&J(bfO:>/XC7*>x<{;/#2M/<I&Gp	;.XO2;f/%6[VqWpL';bua('-*LbjOtEdy;6{	qsr_rj_20?C?j1_X[B*LNx;0i)Wts'VV;A5cn5*SC)c.Y{Sw,;6<rtD%JX7i@_RuSzIuQ97g$!E;y=`<;)EwKx_4l>&Kf66HEQ/g$[rK1Vi#3{m.8P7q.$D3%2t[aW+U^po(u_j9FK73NH&-kHxl>zESq4o&~TH`Qi{no**G atyZ9.w*5F- 2!Kaaf[oJB+i(	qN#~/D5(pR	<NSFpdW(mRbu-@-fiAV-	]%nd3Ne4%0|V'XIG'`|JPoB 	aZ%!;T(=Mz&d.>#(+y4H_]xke`aF	(r@<Xslz_7{hn<DhO 8x~p}[{)R'GWsY|v:]9TUlCOer-:9+igO 9o7~KpL	y@1@8U:4 itp}r'VU1>6i<d6%PL!#j?_gs#t	t.xPZIxxX: awLn#$&@mu2@^-KN8g>Hpt)dGB@ifx)nQ.48U_hS}V_x)y7C<`O	;PT5H;b3EqMGF8o2`c4vN33(&F)]dM5.1d6[8}|>5hy50SvAJ)6@sW9P.m-+-+=.AKyX.g7//4_};%'4D>Rz?%x~9g^y7LPwiM]qS*+JDAJB|`2sgIT6i+c&]W<,bk*?.Gm88B7BRkw42{(aYVB.7A<C,<b<@}V~Nmc@dH|)x	b%aH><c]QH#ktIR~VElq,Oe5XL+_%994`*Wk8	RK64LRqJ-Ku(|L{* 1]>jP7?e)IK=YGucVG5@u$>O?rFHBty;-@=z#	^H7G`q!<t}O.fQ}l	0s>&E~|cqQ]d4F3hDCRVEg.	fx8Q<U)!mKg!Polgt%oy,kV9r3s2N!K-B^Pju]$D[2tx^(NYh8_H.aB1@?y-Tl*.%E|OuBi[C]{Ybk9]F~J4E2`VG$V4%`/5emQgN~lgOb,0/]Sfct0ElLh+BvSLN7$|T{InI?k~ssL-QMk@	BKJb=!VzDkS&?ItkcQIEU~Tu_K/5E`4b=ZJi:)OaJ(ev8G7	Zf&P_pE,V9lts38YqOFyub=hA2(Wz?jQ+S*Dq	} t':H-,$h]@e:Gg/GTx56B6~VR9W43 x.e}k{5(rvE	mO2?-U1gXDMrS*Dlkr$-zjC0K )()dzc8%@G<?sDQJA0wk]SA9ya	5>v<y~mi&A.h	W)]}-`xz'xQ9zcw*Kfu'$,ns*8[2#4>6)c5M8eK4TZL6gQS ppR$^o5AWvxoZ;]Bok1_mvG'/Mv#nDk,88%qM)`*?	~S|'P98 [wWK'3(KH1uhb! RZZF%meTB{+QEG>im7-jiF%NVRZM7+`KSwCGk^!WXBDj6[='L|4)~ax62	-9P.n+ZtPaA&`9gid!>VAn~+ZH8qa,TE%@rM^/Sw,YgaWUKds<PX#N]Z6[_9azXS:>P+Vgo8h,at`[]8s|Eee n!bc: hPXyZ5HKd(doocD&80cSu]	hC(BJZU0[!?r#h>O &cjyS78<)KFwG64=YZyQ7m~y//R6	4C1RM[sx>j[5@r;HZe8dIK;LlJC67S2.dOKvJ(oD{($PNJ&1`0SlDk=5c0/9[:Uq=aOU8,%E9_biJ@?v~&%nMP6ob. ?p/1Y[usKa`Yw*].p=|Qyi&J/Vzh93X-%'n'WVvi'N3K2G52JCiCuL(I'.`4&xJ;l$	,h_tKQoX|!F0{-Q?o8C1R	R{@%npraW/O|eG[XgY2W<9*85/# weHLOSf6y.(t[[_'G,go,'I(YIw[}6Y4'cUia(+.%~'`iK5.=]u-;`zTG0C<*R*Vi<[ujIMSiBD*$ w,>NxBm>I~:e=Y N>1a#n|DU	&)kFQbL5xONT*fOE4	{N@3UG|>pnTW+zSyB.Gi:<esC%HZi1R[	35azU>$@{l5J|ea9U&*'XW-fHXZJz3zz`|?8Q%?^oCjWFlM:80EK:MF=w%sqALKHB	~=FfZJ_'Kc6r9cf	_&5'ag!+9Sj<gLvK:^v8b	l.)C{5d;_GJFYjDSXYDNSv=<CF_T((NfE'L$.:HfRelc67Ay> ]?[;pu-;`=VF	&LbDp-+W`18CtRMXEPZ<hGMHBC5W%M^-P2R=_mA[/]pSJ/LZY#^BMh7h@$k[OkEA=E{#qCqt-F@Tc1`#BjE='iBD^R}p?q6V?4-%VO2OS.WEb$X?sDdx7CtO#eLn,%51.|Irl9aXvlYcE%&?Lk<f$e5>qDd:%[OS:`R8o'BOKDs# ?PPEI{+*:x8)b;J}5X'd:WWPcQl5sp!(k#N:WG/.:!rS_O0F,Sz8hzJ!-I{2>95(uJHa_NYG-i^^D>Gdp_Y5[h>T'Jn6w2'&rMa0lJukVc.Vv:O{EQH3e0QP?!>%g,2]yd~A/.J~BR*	X	5Y^H7*F{//&i?p	2G`0a`oYg-AJyD JEDi&_`x%YOv7VW$!25V-S]4/Hb>}5&H98qh>p|P>=ooQm OV-{<cy;	:2JwVOd7!+!5D7G	6#Y[38ToquCdfRl?R)c:m_h*X45T8]Fl)YW;.<.uzB	oGqu(4~=1k4^9zPe9*:0jKbB@r2,Y8CX?!Qt[&.'U1C&&`$j@T=qiVLJE6b$!QLkE98GF#JO=vMuOfBtVL^kT>]YZQV26eIJ-8}ATk1|D%SdT`(^`S[j2yv^l0g!.3E;^xGAE `oK(4l|;K4I<e8&XRp[9_JdiYH-	PBl'I){Ym(|E+HlU$an[on9#3C~lqC,j0Hj8oxOwZVdygb>?#CdH}^bW	^+B=32tKk~)th`%<TMEl`,WvR}ZxY0T:mUXe_bFg^%[ck3S*K FH@o6zTG=@a5@_weYA/-GXO[jfL(*K8>g700E^6)U^aA+y;p f~G8EWS3GfKFkfDS'&.CFDfB)S;17%OGId??xn4QYlXl=F%#cTlt0B/;l$-*y^P/K*Vj:(u7=3[PU4|.5:rN>h///t<$]pBQ'aG!gpv+F6]q*6gyL>j5U}m/K%|N57F)Tx2xJ!)r-@yjuB]r%-qUN;CSd1lh} cm@.W1V1B;T74VZGsl#.4<$'S_Q8A7=-S,UJ^[-oL+cVL<]$JZ}fzsP&_ ? }t hZy'RW<W	O^`*>L	waVc&$/|R`uQS,|7>7O+C8Qf{$Q-_H FkwEy54-qD^:RP8/#'cP.P8o6qE?=EP>+bm3+P4'8EpM]({ephFzXII$K|.%[WDJ>>f2B	#_?0,|(~,f,ix	7l	SISf	N{I8PDtt)15BuSjvh^xH-q8JGho`cV.4U}0bXn(u7_PFy  bfo	B$jmzb1!11_0C%o'@S'/7fy;HGEV=9tDV#&1-C?:&e:^#.#9CDn*J1zs47uR)r,W}:GBl`Kr<sy=^ ?Td>GL:oq;HgE#~u>(n?C<[:+0RZ8C=LRS{aO[tX)?+=zR'ZI@@_p(`/JQU'7TlPKUW|[OocR]Au+hRm|a6mA&l'(Jfc0Z28MdtA_`z=	+HN=i/o@9Y^GCY2e/B{c-+:pY+;G&w'?G+!l^4hCpNT[RF5NQi(eS%*YI{0l<7>|B[b	B}5B1Ooxq3GWOBpn@#hkXG( ZP h-kFP=g7QA^ bD!(Tm>wp u9MDv:wcpJfYG<6Yt/r)6c8Va-,>h'] c}6`>+AtDS=?SdPsEb-D@	?M^_9UJy<I&aH@6YB<FiQ!%90ct7>O{zM&h[}BgV1O&6RYa_	F5}XqoHy}|C4?eZx7k_;UY|'x5pI.X]usA@DKC4zIV	e $]w!c-brlOHV6'Hi3)=!*T{}P.^'6mB~=Ot>9Ku|=u)Hk-vR}e^DO:s)k@u76tD's+=4NT 2'QK%*Vb1!jMX.aSVF2W87(E;Sn	[K-koW!	IgK^]p4kVh77IGu;krG? Y.)PMGDQ~So)NB}UbDR~G]+Hd}dn_'5*)	5iUj1!;=&eiDO0UG >Y2?@930X}K.a{<:^TcPi^P{RHuXO07M*bZGWK!h>P{.P6X#]v@EUQjc|YeO/R&}CNUPBC;{]NKeWY?XEyQx(J`,!VN{D,JT*F'$3l%K'>2NP3'+)u2)Sma'<0;;tSe&M,v.}*~h[no$YwOAkj|?<gXY#PN55o4Syoy01eQpw%Th3?9HO=~C]R9#n#L<^4nB4ZzBZo&f$)Z@UXHE&Z%o/[_g @&:01'd0q3ms6r mm=/-1Fvz(ku=}`C8Z:`!ht&m;`]R3*u*9^@>La]85K.>6vF}e8NV/7<#/jKD%OBLH{7 c75l*tV^o;v;-?gLT0:sp|N #V5V49FV>]VN~3RoFA'P:f,#:*[F`+y;|6s,%5qO!6ZWd5sA}5Q{F+0/y];OEQ{ypSJ)+#dfa`R9`MtzdQ`OH<R'nh.tp*_ Rc)^&/_rS_Sm,Z/wdvFa6(.H^/`i/u@x u{wZQd4d-AIUwb3]eo$MI7|)Tk!lPxV:QuPd0	H]mDW]iX=:9ZtCR=,^[Dr#SFOU.[y4-|)[#{,5`rk8Qbg6BNSzAFAX60+d0u&.,70wAeRG=ArzA	~,MomNE%08!.WC77B94osAqw$1ilR9g>Qc?}B	1&LrRK+ Te$5BTL'#=N	n)d5MO:G1!X	:~pYEKveCA/t2IQu5R{w=FlfLG6Yat>j=/)-a)9hj#Wgy;o29ZMiI,11g79B(7=U593LHqXvD-1+/SwbL^`PL^'m	2``Wy/D0}PQrQA7w^	fSp,QKg]o({JxZu`2G*&TgzGc495'nBS%r(~#E[f[CPC$VC,Et3!Ti++F	L:2I?(08k9Z%ZWEvS7b7+ao@U-2zC)NN%} @QN8+#,nFR4EM3|!_HvY=?WST'0|-~fqmQS7tlMcT& Q1{[	*v4U!pT@;RecE2[bw_3u6d5YC:RU+&$=7%$B41@=C]aSpX2_[,8wTrNBW,,b,F(]kbclHN!0*&Cb<Vl'VFSA:10?. >0Qt'!7}xP(^s13mgScKR&1;Z2M-a(.U5]JJWTt1QK:zS/D4b(/Dh`<x-1Aj=:)tgxB]DigNFSW~>)hzd5~R]Hx%q,#@y$D1^CKyD!L;LP0BVC[_'TgF>L^^o@L;~)P`MfcOogGP	N%}SD.2L:|7x.RduiCx	MGTNcEAX(3?7xv*6P}R6Aua@bO?I0Q	2)=$<hjfgM6m53l;s)G8P:X?Ko.E)~sqO^|MTH18-;T O-i.5aflpk;ApTiN9mn1b'@q)j6:A?	+QFhCL[/<+Z>VBA4*3Y{~lA`Ui4/~+`RSOiE.@S (P}Lqm6G)3e+7/M|*$3O,R69aD3=2u[FGpD`CyZ8|OFj>L%_08jH:{0_0CB|jAQ [E/J5ZfNJ m!F	][VJ=Q7^nU}c@R[J475dUK(.{F}=8Umpq-RuP=:{{N<2L/Ua&n]y-**TjQW!AL]M2m=/AZ,'0]_)1_ 5)Egc4	vG1/m@p!czMKc)Y:BqTvf6,dJ7}?(;b8a[08{M2g9aHVXVL#~y5.t*5'1dDsx?K*^?cZLPhND:XpH;Qwg=%#&?jw.IF$DoryGqXEgNO.5MuSEVCR@Kl92iPFo$Hr<-CNVQ;fN(onLjo{O:We Eyt+qR)$hrBuZ+S3|uEFv~M@{Hk	j|N!:,lwK=n25]FJ e)pSsiI(&a5g[rWbh-kRM(Ot%^gdiTs&dPR!8[V2GxqaeO_CD@JK>~X:#/I2AYe5pV9!x?Rn[&n3C0_QUIKipT|)*'O[nb`)WN[M:UKGp6qBj1t[*/mMQKVS-eO.~!c<H_kvs(X%xSO64{ynlCT3>,H78T-4XlKH]/73V5%V'0B.u3kkf<!#=hM'<)Q5Qai9%	m>/A4aFC&aq|=a]X=S[07|R'=b J#CRn7ul15k2Yl^UcyfDjS&YO:V%5'C(qSDQ03$@yb8{,Fl-&:n=Z{p>+cve.@65%WsU{)V))[|flt6[3Ntks?1QZjKSlVTyGRUSXd{kz$s1[=dJ(=USw!b'CxyXkf:!mxM_6{a}M>53L'}[06,^U3!g#C^2%7x#a2 N;N7Oqo:,kxxb$DO$]}gn/T$C@gF$* [=j-w5?2Q3St`_X]1,FDJes1Is	E6*b4^vDI)vD0Y]|Z`HD]!~,{`9u`TL:pU0VpO]RZ2:ofu`iVd^~`EL*QDf4Q1Lg4	T*RE`XZij&-XL8qIgb4.#5~DiM4f@k[P=nH<S/[sq	vF99,#9Z/R%=Ve;wh }#W'|qhCvi!sJVZ$yk`y]r*N&O|<ue@Dn'N(4.^b2fYvKFQivY=hN,/}[9i.U3@[W_[a(@g;]Md`9>.5Pa	&#$=Qf%<<Q*lo*cwA)!<5I/}fcy=}.Nb=@v8)t@|PR)cz.6<y>-[Op>x;1~q=z`fnIG|XQmJoIx	CBU-:}]3b7,MKu!+bljbFD9C+9Q +%kr8`ul%ap<[8}^|1bQ1Go5o:F>;EWvA,5E)d;x:G3Sb^I9rmC/	=/C]6:%^-;`*vl:{c(?Ep5jD^b7N@1g@7/drUb_-b:]IhMy'5}l}i'$&XU'H?,w!X	&'2H-Tb:3)5-7QyP&zm)8N0o$O[WjMqE.t_!BM3,'qM(X}2}X2f>$ivV+Y02_2%->m+DRB%*HCj((Eg5(IvRZ4lNQE!	.+ZN(thNRcOl.~F~&q[%}I+LE;EOQdxP6:F;!NY6B.*bm9nm2	iVX0pK{	F-:HpYs}7%9U,Qgc	hVFI0_zi5%?LNz0ClbH$aBCMfb=MWhC).S1rJ@D%IZHO_@:SQ8(C7'p8bhA-I5N^hv>P~geg*/%q/`pJ5~txF##n=Zp~,Pkj~F<}:jgsrt<t22;!W6=1UyI5C8aeDSbBez4j=M:?uN{66A?7	R#K	FY/>rBXT@zLlWG6g4	}-Yae9d-0{#5DREc+Bhc Nc7pN>~PGd}#*3mw813n7Uca&@]0	xE/-B=}9:7<=L**DqW7n?-p,#>7[w<XA3vTNy(G+[WBkzK]DIN	13J&>=o>a6.4#lSpq^zgd@!YYi<94Igr2-NkZG@:+/VH&:*,#e9Nse(qHKaqAHg{)]~j?vP'.+Nf!I%^|=`#,k5t<_$D~E,_pD	|Iw9;^_?:m{8>(3$6cw4@rl['6r>=W+-Gfqg;'PzadVKyQd`.jajW,W(?>*EdlHL)XNK26^X>pE=C_ReC.D!sGifLJrq&u?AoE*.CR(n{wxb^=#bQ?M?{H&>i8@)/4T(4UZ4nl-Fkro)#x#BWpRQhsVyLC,o!0@8@Tya/]K2P|U*O=Cw^O7MA]b&JR&dDgTUm5fc76nVmXNcXBMV-;aqAnl@2UFDi GfrO?r$BNA dM9NXU4V~>:t9&gm(FaWNE&A@y@1O-B[qDA`'Q.Sdr+>rVZc'QnC[=})T4VrQ>; d5-LLrJ(GK[7AfZaZKhybI4<q`kl(E--7W2{x/>3O7	|R5+d2<s#WwVuICjoqi!Rpq/?[x-~'i.K=4z<u4lF26<BB1~o W6'$x4/Li1>98ns<S=HFfC87Vi-cXcZKk~,|9>9H3Fg{*1G{ik{QUJH|A&TB;)EL-FK	LYToj5QH&uUx[Lqn)UL?2]mo%4T]5VV$8?I+t@`;H.>Gr.iJ<&YDEyV8l!aZh,%{$LhCG.O|cxlK%A/8?u^r #xS:,{c^l1rGgWcyUKT	lk*+753t.Qg9t}>I%.4wi=jBDq.I['UuYB9<5G'vOjuA@n/w8^!KrXHZ-[zKGL($*fj^+QM$Hyh?$PUX=E=]Ya3Vo+DZ-D3Hi$,	:OE3zY{^F;D?$=ef^A.TNO_XH+</&F8{!uyRIXx[(cxUV,m,PbwBD<L)v2.1m:!KC{.#y_R;5tchhf<KfIln{qy_.*Mlk4*:J_mB>pT[^_4Z8Hx2p2aJ%]f9G@DwObCcJ1bj@x7 BE7??0#^aAd/+alJE/.g(av @d/Un7a-j}I<24Y?CZ cINHpe>wx<*9e`Vq+XV{/57e:i'H.ePHH}Dw>&&*P^-`P5%C(]oQ]<rW?N{t9;Rc5P;yf%gfu1o?O/y Ay=o]3>CPuq+8X$e=E#<+Fz9qgLi/j^-}_Wed!2shU*CwhiqBIRmFd<?eWOb@A+avLq$LG7[${*;B-<}y A?&R	&Z@Ih5unDymp>R`{Y|Hx68g!2Y.f$.*L	yA5'XPHF9ti>EsTYZRj@X~7SMD3b*x?&A6FCQ1-kce5*$KEf-1p>9VF	?mj	6:U.'9'6F<O0Z5%@EM0(;J% Y9@N`EcM9o0zI%`^;5]n*5+|	h p[=6roRj,<T%cfyhM8@.=EbZOvYu/(P&HbgS<[Ser+>)A+hI/jsU6QU8f-e#x;`g5J}GxQ}2MAWMu<[o>f`%QC'ZVm{j $yfq'HHZ!|$%?4H0TuzM Ry$;}D,	ae-?uT6100)_otV@R}:[|R7b6cj,:)6dX8FQj9:d9AzexJ$ A[a0/&gRN>S^)fsla9hBgohS|KK4pB.8YL aZ}96jY)a8.M#	+(SaY.NDOg4o7BaB$7VX<	$tAqR/Ef]`N$ZMW=Ud8AqN*}mmB	n gg{V	;E_DAf1[,,2dcOov>&e36}	@znl@tp^ZSU:Grx3E8&}J[]L-&?*~r*@,r,arB6'9M  <F{>ETZW(I5/[T@O,Q4QSDbCnw,eQ;^vqA:kl;8ukGUp@1>	%LY 9[VDuI#UU#:P9Vw<i=jN '0N(ChdEcX_#yJJF9:o/SY:i*x-+vDTJ#c/:Z	8qfX%&j4q]wTi><FrLw7M@%3d`#f&0h>>&QAy}NZgo>91HRL|?J~?pMsm23_U,t=K	a/dYFlK%.;STCs=N$[1`d~x{pbWv987wZfs6ZU7FU3XuLb<cyuA`#>lSh7utJO2_C!?S=,`[4+K[B]G7PmkYa:&bYY~*Hj_Xft,*`c*wEr(ofb<vUpaxx6DP=)G-mY;g.pSq<	?pw<LGRO-@Pw[J?)B!PM37#	+EKEG	aon$@5:e!>cB}9|tx	({'w@CeG9/][3BLM<J;HUN!>%ob2?h3EU5yl.;$5of2,;uA~x.	|!v/{*}}< oxEi-A=/@wm-PRqracOfJs:Rima_);o/ffV(W9H0Fi`<($L0+tO{JGgujQL`SZ94DMMlE98U&^zw`;g&3kQ)pD1`kXH<SkV|6i`a[MQFq1@J18uvFFvCy;ub4!s7!<<WfA@iRB)ZY@?~zNN;CM#.n,{5u5!'sA#8V-5!U.MBduF0wH5+6|F04;Rl<UDc 4$>BO`Be~nxAz7n]@FcAnc->Wf=^8ECeOyKAU+L^hN.>Gw}OMJg!*0ly2[AUr~meW3i[Bem9PbgMR1 D)9z1FtJ1WTEHtKTc,Q_{+G Uo]aW[7hG BX5zw/3#|f$zou<w+qbT(J0l[J=R#Fy#6bDCUE=gQ* 8+~X*1B*IFvj^j4A@2Ci`SCZs1yR&7MF0XF_|n#:6P	H:TDD!e#>BNggW%`E/2Kh)U2-RQ2S:}>!PG&q~^V]5F%8T[CmDK_;h+'	_Iz9I$AwWr<(TDfC)QyV@PA0^|sH(I9?%3EAt<5{,m7+g'-Xae(U]<]A8_1Unz1y0|DO	U}NH$cBUYG37;L$}aX&Jxjc(T;0:tn4N pE](R,e02n#baqrhD/mJ:7j gp8>GY/anYjX*9@B,/XAL@@	Tvd+l-[/$(3{v7+6,+UD	'l3=R^@r7JZLE0XD`i71uTv,XD#exCRwZNSk1L/Ke:Z-~U<Be7C.HRQZ~1t/ tvrRHE'UoGzCYX-)OR	U.p8BXdB+mW#$|I2d#CwI-b=Vff,01CH#KmUj8{4kW~>9nBgw-%>P	q@ )#}48oD+VsV;o:~tSPwu)GI68^81z.%_<.lD&|~9C9Vaw-Xa/ytE:)EcT:69*R~TFUQY	RG cR'/=E(YLra@vlbLcyUOLyxMn5Um0Uv]d'6Ty`%T,<2j!!gd8VG/6;~#,@n}`UvPNDDkU&fj40K^C4j2W&arg0J6aN?5mvI!3#W@H)M?(Uq NTMhKO:BaOPE30m;Nqg_<%VvCv(_HO[sTCTV^O 8cF;aH/CFBl 38n6sh(%d3Byfy-$?U#<xL201}rB$t1{tHBfK1&/Dg<p_MC/!)k3$GIsf&(M3a;gf.;Di2vBy:'eW=b^'JRXAGC4%pjU.RT|7@^AqM>vdzI?ce=<Jk.H8}M|Lvcl&G8PSLo_RS9mb6FV{Qgo'	1*.(`&K+{Lc_Xk{;T1G	DNF.Cih9	>}vA;Q7PQv43`&HQbu`+02BSL0IZ<1o_W,/Nh,;?;<Mr0'F9Ry:f+G=][	YIr6+]#^b<2dz[<+_:F54cLmDFdmJOin}P*.5J,?	#BI.n(wI'TAOK&x/)JHBZ$7bVV[](}+gk#_Xv%4PKQxAW$xaVV-{YcYv5fW1'=<*8+!w*dSilATFkUAa)AsBlYURItU_xPuMLO2ef8l+J5}R:uPGV]a^L!%SnK8*<K:w]aq!.&1kQyPV1qogKKL}!l8OR&a8nL!,[9Gq.WPeCWc.CyVtDhAj1q9gBm {h|lRBy` t:PKgE_:(:2XblH=F[:!P@a9!n4+glb8ik<Z9XSCed8vx's	(tX$?~hJ&)6v^NT^31)@p2#We;/KskPW$(La HT	Lc7Pie=p/UP*(	_7D-Sd)ZP{k]C [#ZxvpWbL|[KJkkP=?sr,kuz)e+.ohdOI}:/+%}ih:(CX`p,Y]^WC77(zraXMlz4Hg?ZjitN>-`Z2^fHK;~3g9clVV|[&~GXkn)Lo5YB^c[?(e/o9D=GM;W>6IWUcGDk}YuD8mE4G!$FY6o]T)@b55h;|EyE`)K5f0ZL&'wj;J[G/(zeu#&XW)a4	<[O5HRrKIp;Eax3v]-[Sj]3+1C@Xo_AH>DUnJ &:Pkjj#|(i_kOd.T[)<#eKy|Za()72=[K{xJEI&=|RgC[n|QidX11L,. <. I!xzMCo$!j.MLy-?-%Gqj1:)p57{0${fQAy{Y18mt$d..9oBK21B@kA6sIpr0`1Erzf4b-i5VUn-2&paP^CkJ,!za#F`&d,[K?|xTo^4![fG us^V2AhihMY L(u18?IXH.<3rOs,2N]*byRd@JGC6<vSThw$~l*+pC`XVM1I	K}O/B%D7MR;4S98kV.ie6N|1jlcA,[njJ(;Y;}d=h-DUgqnN.23z0T)Ct-i_HBhlvzyyo0{=`Xel&{Wy^9lB'qOXTVg>%,M`N V/Q'7E4T%t,L-]--f~eG6_RG-(%C<F7$_$;QGzS} Q6c|O	1uCR4;CZLL,O?X}_~n!UUKbN<6M+aG5AE_sWIHf`TQ}tKq&,6=,4C$U$M!]zSg	!/,|xVlKfQ}gv+vf2 WWBKuSqk<RacGJs=0,t[!Z1fKpFKec7y``LEuBF/)-#I 5F>Q<Ut_JtgrI{x-~u$'jn=ATlQ4Bs6el.H0Y_cQ?7NdD<=9lE~3S_N(%}e^1k302IPm+E.S#FjQ2/0bbh}BliLQ%J	>3r>fXDBpJ?7o478&hSn]-Bl2Y)l^y*G@c]]ao.Z>+g}#[lBWD7KNC]NFEO2RXA;?2AdNPy'![&o;'>D w-/3^i-b_rx2CLcO,Fb60sR-@'/qE!%:1 M?k	y+y:azz}9%?Pj0vLE!_SFfLO/=Y?E*XH@hJdcxz,/EMc9DQxtZtUPs&|7O9Opl+Jx?I@`Q!60Xtp/!3wXjubkRetj6s3V<$^Re/0yU_DAE(_[b:l'A_(?>ILyW=p>QFqJNJH:65.]~Oj$Vz3j#Av4=h66[7	AA/i?-WX6WxZEXKdU%')4>7#4!3l7zZ0@?z<]-!X/]+PdlF>4 67Wg/E9*d<7s@0f]h:1E?PH6!43?&t^>?G1VD*atV+O2d$rrI~q?-.	!L4fR=duy?(2@htOR5L;h]A$6Q7:E	2q0y0?IsfMvrE'MM(W8v	O4y:&7]'71[^$s#BAGRWd'Mecd*M<F&')R5~h|Fu'D~6x4=!`=(C< :9PL{TDe<%wxXYf h8LTBQzvBN2(K^v2R:B+m'6oz:'Tpvk	K.)$PUD2i>U`-=<$4nu`Hv4<O.[Y?_L@yxMYs;ioJH!n1hObMd:3YzFI`dc$[g~;e47 gFx@8?:r|}?j$)2GPR3$<3gV-48c]Pb*VNTIG ov|2_']@!Tpm{/+>5~<T|uH5s:[!Hd<aAJVHb6knp%&SU@$-GPL-W<BV3q:EcE/XLrA	9}?#3)328,mUVvuE~/4RG+b}Ggp|'	d=OL5k*h`$u=eeLKA>rz@'vV6o$'lwl8=Jd^DX.D5UwoB){/3,;|<2n0tWpFzxZ[#	{GAfM;{xG?<WdD9oEOObrc)T.o3]IB$gWUGy=@,p-N}i=E-*F]C-7=*HV!TC@%MG4r/eeT;	x`SmvyP4q`4j<tJPykuv= *{P%#4X^OBa#y/t:_4He61wD`3}{,x+30cRdRAGCQy!B0gv'B;^.Xh{`6x=+z3&/A0/`J{},ZIc2	I=:f7|+&CZZ/:c!m'JR}V@Ce4l>^>@7As&<ngFyuq8`&Q#h|S	#)b%(C^1Qc>?b<G$RkuYNM0[uDk6 ob {N^64&d<:538$P<j*{1']p{nV*}X>?{3kz6/0,[+DvLJN1Tb9,}K.NG[p.1aDJ9rDEM'[?3p-xt9rZ%xW}6r^!-`ID_z{ *YDrq6X[@.#h.t>NxRr#;[peTddjXP]~l9PxzA0k[d>E7L`ce6i@Cbl)vxAz@+q!! ;f?l)+%|M.>o<T=Vus^Hdz`aVGnLP:0Iv6R:T1q{iO5sQ%d`JlP$8=azHqEfbzE+bRVitSf7vU'J!^*&WE5.xhHk[jF.Bm	AQ<Y	&w=.9T3XQwj~_.Q34b1Nsa*QAM4c%d#*`@K.cvkp3e$OeiJv-2sM8|O8xSHXFPWO#HV<f[Q1cm`BS1[A<jliJ*]oe*'iOfk@]131n$5lPJT7'.D-I[P&r7t++1PNR>!yilFX6V#Wc>vZaPT2.EX#ql>z(XY	_!L:#i)1	)5 +0e45t&*97CWySejt>avtYU-fwW21n@q+5rQic,-sD~Q>>'/?N>)HirV>[{HF/V$)$._^ML;~..:hry-8f(z(d3re.eJ&;nKeMgc>5J>r`h)WAlE;^)7u!.kIU2.5JWPqdR&b!vw@Q#G2M)rt/-A?DZC,h8GN[uQMSw[D`)eHt`C_Og{lpPTA4P@mxtYrxP?!9$	yKE2fM-QXuRC}}S{nOY.,;Dz:Q~{[z1_g6NE+%`?.cph/Ac_f?S,-C*@Y?Y:<#N]u'##cY1t.9S-C:,b:gZ6=LxE5Cy}p'cG+]VUP~zG~X<W(Gg=$A{kvMu41jf{>s^g_RcqF:	Ov&[Q<	w#mS?`IRe}BWWpO2ZK7hdb^X/3p(U:1?a.e%d?}WV(!IRc$gW	9U[wMKZ*'VRC7_$c?ylQ	jxd#0	7CO4-W9'`K_(o4ff@-nSJjW5_DG@'#1xDW}|YaEJ72kN2a1OY0}052l2,P=ZO86n&W1-OMBPE6<Y,RF#n	0$Fn;AD{eJX}A@T1$%os>(p4_i<GoZr3Y@XwHJ-|<X0WvR(9m[|cXXae+~XXE0nDTGi1A|>ff|K&nKm<)5B(#XX}+aF?v|JblOuq_)}{B*]o_8	_.CN	[F9*`W{|RRUx^frO+0a[S/WSbHrg |?SxwF:F/YWEBmAG>w`Z6vhBc(AXwtbQ8T o!,`[~I-,kzI>1*UdI8s@'%85`8+MK$V0Lh.@Pylgd([Q3FY}~/B'`PuD,:u=}B+h'-FJ`eCI!zQ-)2bDh8(T:3bg~A(CK{<5b@8	E XT`66&V	i	i=T>v1'+Q?I_P&7g.gcaGR=N{:iMAZD<:<+~28:YB2&2d%C; [}	`2xJ.?kO%WeM +Ym<XMv=2KB>V[_/j,P-h8NO;K3%<R-ruPW6y3yL.4$:(N$P2.~~R<BGTQ{}Hkt2?(2r5uC'8;84$5_I'`#7_IL _CA#9@P!^`x2aKXL+#r^{-Y*d*!C7>} [	cvbZm~eXg-V=Q9ei{3+>KR2@CvI7Rxh=Jh1;U~)zaXQ|'`C@=9VX>1e9!I%,H7=KnS}`WKjOy$ze#nntKU,<k3)FFW]V4s^>}w|!GOZ8	e3HN6b|;Ioyy?ASWKMCCfU$YN25RHgBL0<6,+/HtCR/2/G__FfULU};m&xK+;QDyh9+uF/$}eKA2Iu%)yqn1~rih{0aNi-WdmvKq:>	r':5A&pKD1+zN7t'XdHE~@i]{IJ|Ds4LfrSC1I~Z&G6um+#oLJc_GT=aA`T`4ndkeO&L+-fR'8VZB{]/_$$d16L?]DnOtr>LbcT^6#x1G85W7{|JZ(?Y+(7v[HL1%nOL(,mGW_o}uB<>i=*Qkl( s(bQE+kJB&<fbZY;o<v#(DgCg}>.HT,Z^TRE4@?gr`;h @~$bMvQ9LNQyo@f?-F+	@3qr)q.kf#w>A%Q;J9o!c|a:MQ'W5^3k8N@5A&MVTfw9O^Vc*t>J!T0z{XQ[,O'!Ni,*wG| jC+&eS+WZMz(>E#u Y)5G~s]Ir~rDf jgg_ry=p@cuT&G(4p#JGPz|~}#=.Z;7eS+SQ.n$ C<^cp[NF9w(	,ZWTk3pej si* #AAk]J*V)]m@m3jGK+7LVc1g|][_l>+p^]olaM@;Z24i0rO=3m[7I`E84ds-669dTK>!]SDP=G_G4I['ukj+>W+ZgswWPZ^m6Rg	mwz:ei6c)}eub@!9]	74LAtN!EH]RXjkcjPTj),bYl7KM.D@bG3^BLqP A* lXz/>xvML hN_>x	$k<f[-?ahKlKQUwZ7JIH:uei,kjhcpYxFIO6YZ]ZG<x;RQ%<H`iVGK h*.aFu-p_0=0_3';SU=$3	Ti]aSEwas| W56PM[6mKTF2_FP;OCBeR:2C&%pI%8*xwP:w3a>8{ox@d:ZYh8Hs?RM$W.HAI!`1P<	d$Ql3I}~Uaq	kJ!mA;a7?uM1fuB;m| I/!.*m9Aub'V23!mX7T>U<v>Bs-G5S	0!c[e0sh1) +DD+Xl1.x%Cx`xk_IYj?y,>e<T)wPZJ]34#E%&H	s4OO7Y	!GC:r/kX[zBo95}nD.zV	8TsaCAY,iq,hS]UXK`bverbx=<EI0JIA5>Z]-Rc<sE.g!{B8/?<@W5U;bSU)L7I8u(HK5C<SW7_&Ll~6rnTHVT Pc]YmWia<5=6N(.{R>'-j*<[|TELiWH?#dAB>4:^:^9OHvYaC*8NIl^<|{(Vg&: EPE7ZQ9tKa5@2s|MK0ve1ss]$*CAHLkWdPdv;P{UtKjd<]_R5::6LDZuzO-K=N9kv5ba%7~2MYc@>8ypN9R;DO	CYQy`lRb`Phi@A!Z1aK7_fK-VF812hp(	s_zt`BUl	gw d;k'v$Vp?J^`.H$D}Jfd!;'D*zP_EkhMNC+45/J;L.D^r88	X%wQ2/L+]'x2>/ 68dW3<u37P{Ta{9(f[RI#cmf`B+`-ks6G:n96z?HV]!YQ	Gd-jHk_ww(ttPg'_j<JohsND&o(!jqQEOEN2>*H(gAX4O%E3^4wT^3`eXz!-WJ5Yg5$;dj0gxne=oY '5!hZ$IpAH#&e[b8LGUakoj)Ezm#oy{b8YO/iXkznd$MroUm, $obf4]$PXE>#sc}b[|)W7~D?)M9O2-4)6Q`]ilSHoH<e*[~w>Cl[1diOYh5	zbH'|x|	N`Lb-;+CY^8W%iFT?Ig,*D+boukP/`Hbcs&$zaZ(NLN&GN-[;{cuXq:.963^1].T}%W^:V[]e%EB)VyW@{SmjLIBi],xm/^jLVvB-3'/0{f2	j,Zm+8NgPf@v0	t?2996ACWYSKlu$Z{dDD+hf~T7$qX7&WWG)25jB')Z#0B]KaAzBn:H~bWnl]{KDA]4((78n/mf|i~Pc	T-oAwT7Z%WQ!2JV^?Cs*_nl;<v=ePd'N9;kZh1Vt_k.w+dfurW10g/=`3+'-'W$}9{Ya{SbX0cd|~kZ)xN1+X-lzB*)+NTHP'F}ooW6@E^mB:v^:;AZ_{'I7^g4$[aV31rflFFohyN#0!6sa2A-f,E^oPe~abnoJdw.xD9d0+6%0=D,D8#.URoZ>1nc%}j242q_ef_6	K$iU7,i<=.]CsCc3z5DRwTnCz;W?`PnDN:QCR!	wB7>vN,9pB`U'l^TzX@oq2}:lrw}#gvzR3n4=ha	4Iy82Sg	r`7w`?Uf*sh~IF-ln317QF]LEjcRNJf4&a1R%r@}|l<Yn9H5[Du0{V20V^G5r+K;~bO[G%Sw#f*Tj)wcQ 0F^M4D	:oFy X*Ooz27_S1U)>FNL-5EGXz1r)iXd$yqFW]IUr1Qf(_Lo $'<J(EF<Lecd3 qj3EFT:^#KiHjq5@=%R(1V#2n;Io#AM`a5(c}|T87X[uKcPOu7ljTGJI.;>@8mX:9pN4)=U/b>_j65jLUys10m@jL[*W/Fxl*Y3tuLr1-xZYXh>JPPt@YA`7`E@:asy>QS~>Zg)y3qr/TX4mGri;~=E-<Q/Wa$(Ji^,Vim8_K	!m&CU@$x	>mWL	-W:vOP{,F6(J?15o	AR<=y:5`UXf(HCJ	zN![ym0CP J77As.00}`uLbsx?'8!-2 %e5?b;j4xbZZ/5F 'FR9Fq'T3xAsU@vVnqriwcFFoPKZNu'^Xfk4sio|V~g7(d>BGUU6`X:6A	2_)Qu>leN#')#H^!X{<Cu_cPZdvr<adj4w=%6qt8NQ,uX3vn1j.WSv+Hg-yazXf/v%DXyU,+e>PX S{X~^oyJO#'w?Yy1'M3H#C[	LN'7iH$S+,uu1tAAeK}mm!})ay.d Xq*0a^!SRLNelSu_1^mxQ4z!yuMd=mZo-^CUDmY#5W=!Y(.y2t#UgvB@Oi;iB#AN,yP-,mJZCmt4w(UFG S|[qSg$~'	P)T[oKh=O%h9a	a`JE~DC@Fj<F>z(7xc>;Ne*PSD4dO28mcBNk;[Xfo,/dCHO?Ow6L]2C'vI+U[]TC,PX0A=Cy!NqZ1aC}u[(82}Qtgde$~S614|P+Pk{cm)^cxQ>DXH2A9'k9[lp-[#(LedX7e92$c`?L{5/0M:459d%Y]lB>:Wb-v?Gj&Mbx=`sL[D^9Ra3#$Y0>Ao/)fwD#q>%#z	-huT/=mG.A)H6Yk>.Dk|^kNCx	,n$)LaRNF@ =)4m$XEWPsm:~56Yk982'RK N@#d}NhO;%<lH{KnT5pk[?XTn],YiR.)Il#I. *VN32BU6CAxZBQlQP.aq!#y Bogl=IWBjQe+K%c59GwM(u$4K/Ex+f/H0a?HGa+RW9Yi;KW%f[X1pqve%^ :0ZT.`D9O(L-G(fpr>T}/'GO=K;@)(^y(- +qcd%IG0 P+fOYN^i*]6^MQ2	7CYcGx,C(V,.ix?~py!}X#]Tb/3/&{M~GSes#!Pv?S*NE^z:Y4kYiOPs!}DW ^jC}U<!kG	9H0]PDz{'	4/%c0A[O>7/.U9aO+5|C<Ig_Oj5h(44]j*(1|%%>>5e.=QNEDdM/ K]0fA+[:C<b.&,.6uIxx:w	4+O&nFJ#-uO-l*3	!8Vf` :Tnu3;sTcF4ef/6QqIy@7:( 0XrH.J	A[nb2Cc<:h;YM$Yb>xjgP'CRZv=d-+2Bxz92Vw{6w:.8b/S[ya4n7PcKo6VqZ4g3/q,BTy,T=J(Iu}+-|eSg?NI,@	{F[~.x Dsw9zGa@?+`CqckjNjw~gdOkt4JM4@NG@I>[zbzn1{5FwD]01IwdWG@2,cXo7lfjHT /7*mZ*	X==UB4w$A94mj|}EKt5fPW_~Q&q?60,YJxD^JQe)lq@aqW8O@Rf2PJ<1jxL0.!y[RUFO>eSNhfdZ*MQ5JZ(W[Bm|rT+tq&?D=Ty3^V=AVZDT;c/?I@5Rd^o^	1:TC8Ycl,[}}[m(o2G)wD`!HF/Jtt[zH.m<e9c;Y}ve	:kf+>HqkCZmTKI5}(bO%u9%=b=59e=jN5mZrW5CQ5[Ez*!& ]<r$%w:rAJtQh*Y(.QT]%!SS- ~>]4$<Votu$=,Y0:d'^?J,6Ze7fR<t8GdU%nfr}	II_>g=jj9N1/F=cGoL][3E>ihLQm239pbzlp$i(V%`H!MhcK~yO|i	/TzcFt'BJB2&AS3xH	]	-v36zT=SQTWPn8~?^,5cT3zK~F:tx;]IUwYRo>bkxl{6$M7[UJtKIWAL,:2MdaXx	U)l>)KN{/:w$NCz	6LF6]$TYl!$-8*1pkrLz`},; dH0E	!`#1Pw(! C8HH;wYI8S/Jk)^4>[9cF[MMcd)'0x<rF(m*zMd=Oz/Ig^(hJRxD#L[3)bbY?t%W(peRM+8B11Jc]MmSp5Mi&Nx:0;#>=E,*5)+[~#S=HK+95v-rcO>)FeEq53.:`fXC]`[nAEI(qr%D}^VD2wP(z>$8/_w+FH*t=tR	3dz[[dz;)u$cChE1.]@7Le0gZ0*A=f5.=Nx3$H)~Q/ckQ3;Jo2I>P&i OyaVx hP[TsD	g7%&G6R'h?dm7K~[Gkl6|4<oH7qei+-$?+/h=Jpl`O89A!L=&1,lw`$9&#=mZ).[Y|$DUDBM5q]%e)%M,v&	0RqQD|U8~|D?|JGr&${pKN(:<E%.KSSc/QM^Mo>NNsf$|jk@7{)F	(	L.r-Lw6-DCkcA#LYRA=ah/GyJZ$6D0>'s;|BEgN`8EM5${[F|ekIp2x1#48nQ&Lu_'3.n'~}A/'P'CuSCM'i)y6,<|:OZ|{Sz^*23w2Dmho =_1Z7U7E1~*QNPxoi@)%-n,fp774/R5GC/SoTSm3`Wnus4C-pP:U~*2Ix0xyH<m</0_~{;(^(CVn*1x*{VGy(I#dc~NjIcB6|p~GAB6Um UqB0O<Vj5)+,IhC&3;=z=.#k>EEaFHb IiW+3cOj_A<TLB09@d{rys%N[0c`c-H&&&6'FC-U}S<!6&HwD~*qyX-X%sN=UfG8I'iy8-3^SVxSrs!=E	|QN(9aZFJ>g-@R&luBO::Xq>4I'/n$l'#B_5Ip_R='t|f	o6m/?PEbC pQ6K+}3+,ar)}U}sHwVtqN;3#cs5f^xoVxWBONMZNgW)f:/y_2RltE([KzD4!?eu,w>8YYI=8SWW/^Wie~#q9(wHm:cH8-LtNrdH+ bc<r77~Zz)HcVmV)a&g:(}L^M:}M4J2zCg#A',YRs6DnLYw,G~n#sPLHUN]@$l-^VG%IVxm.)Mau'k]DQ@ihDcR('1nEa@f(:5y=R_Jn4(=VMzY9MfBY^@_O9G!~iqH O_98_	[YN;)8q|]	B9fC:#|oP<[%( '#aLVwmD#!](cE)UvCd>d!`,XB(o4<*G]E?I=S4*1qPTQsJ(,Vr}Va[{mFEv'}B_VrJ7'JDO89F7p8A[%LTPHUZ34*@?sBJVIbf:FK&Ex^#slIY'7CscZjKM'9P u	[${2$RmvLFi?PUH//|{j?dgih{g*[d'n/,JB7p6<[S8fN{mHsG&DCj-I$Xgw?Ef 1wvz$D%j/{Y:.+XpE$0	843$w&-;AZOr~mz_YXcp%cK,iC>(RoA#u.HVUuhAuh01R_oZ)WJ)FWvfEiY{'Qc<>,b:Ra<TU6==67iRQTE:tvKi8MlihIZ]nG$PD:}~T/e^<Yo?(d+>p-V1g1p(dSiYN,5qBz%RXF<}[<N-$djZ!Eph1NF*%q.X{z~GkR	]sKN5XxiX9MTc@pp#z*B 71B)Y] MQF%H:3a*cZ{P!u^H }u75?FR.;6PUIpJ&5s;`:6fcg:2-CCouw/2D[-b?vy?WFq-U@#*$`jSHZ @FtU!!PWkaK6L'u(<+yN`2$0u%3<_zIXJuwmY3!mgU:uZ2dM.M0Y5dR%us/E]8o,`E;<!]B9m]X*uNhC#=t' h#'ABYGgT*dU~TpP./>;f	Q4'&:+KOHS1yd497}O<'w$CT8'(4#'I#n1JF%[3sZ1@j(jg <Z$7y	U .wF(qF]p88O5$-QW;^lmb+iY'Skyln7|~1j &-jB@,SXiFj7/qr0I#>*7j/FSMb;=T]dua5Kh_?T6p;b%^>`;A}xp[04a;^w]m4#?KK0?S~Z2jEtavr@CO)*7BP%b?^LvU1Pb-y@/=[>G_2jar.o<hlL:`eAyS'U{_AU`FA5]1i+)D%mGyZ_FCTBaU|;Xm/,O^Pe@PUc7O!> Z3W@uD:(]6Z,<a7y9d%6<.&RitBm%*~dA#O`Nb,rcG*PWtlCQy@9HYP4{V6-a_#%<M>GLT-_89=Q-[p:s7j,#53X{6ko)UJzY[^O#n.XgoKP@[m?v7cNsZF37 _A{/+z+PQ:&7krAj=:'E-DF!kUR!(]0V1JU,`HpV3H9TzZ:Rn]| h^	RjY|$S-Ii7%o*`0	)LvN)4R!M?%tHB3r0zOF|0Ld)@lxWbQvz.sMk[(?[/fQRk	vxW6/:)E5i+HH	:_PDY8fm[ *kv:8*/lW<hGgnKq-L_0'o/1ukQ}JE	'5n{DvL-)@tA,5OJbB~fl~yAE` `{]UVRz5_4(B4a*;.y^3zeq4ApBcsy+DsbS;s<Arc~ILhUi|!h!H'oo]/;ID7g}MDIwoL5wscI	7EJ	q34)-'Q|$)4sP%X<T;vH7<O8$OPX f_`f6g'xGjy0%#EeV>Wi5T+2!VTB@_-^*[K'C=`EU0$ddfG4F5rv=q3#n]5aIYM=iAqPo9o$s{m(qB#F2dDpKM3	RLBioi.]1b!'h?(n|.G;4Xz6()vZYuy-In(TwTc	Y7)0?Z7q8%DL*GdTghG&8B(E8vGb }-3P0IoU.RIP48dRLSByKpcB>'3%G2bu7	vm7mMQ1BUpVL.73	L/$fs,g@.w?tYXcb20rilRnkDro!wRVz>n}ZGg=//5Q98(uZ7zUY}0Xz1FN'Jw5S&wQ,hMf-wmae`mT`)X7&a;<{GLJ6+#l@<Z0y`q yKUNJ'~SQVPy.zj=bM1WEa:T)(.(.lp8Y9p:^{^*I?S'J^3W	`ULs!u%:9SjT=/ci}KJ2?EqsN?++A-3q/B	^=ar=h~[K14s03%wP7#ZX-F$6(v)y@6Ec	)K3l>PH~5#v)7jqu(f*StBP$-0:R#]m._YR(:RLV7$<=u2F^*Z2eQ61aF%N	[?1UyS/ q3h/7EnL)pKG5-)Ga5:lf7(I{g&%lmnz6M'#Lpc|$jvK|CG^k#.J5kmmCPfvb&;@[OY16XB(C%+m1aFIgWS]T:L]C1	L.73rhg]x!;%4z'/Vk4D4R `O|/L/l2,3OlFl41CPPyQU}!<%S?Z3bK0$WPAWG$`6DMUp<pE{=Dpb'o`O9ZE'?+hWk$SCL#GNCOJ>4ky`mm^}Qt$)=<**76Ly>N3. dVN8Y]3Yjo5(XZ^bG.3!Z >:8zl:/-zu*3q[ol|a4V|fSsS	l!OAw2hhy&ddJh[rEXqHd.. bmz]6(OT1OS,2KZ#YEE3BwZuUK(0NZ<MAy,4	U-Q~V/<	sY1`W'^#Nf@S*>#o<wMW_;&OXP?l3J5r'5iZb^ZheN/HH@MtWh-}.,T+_<9-A`p;JZKP<Jv#?=@hM]3w.vv[5hpM75+o0>.Trsb!,3Vu2?X0UTCPUi~C+7,2#bQ`Xs~)dA#Z2*UrC!+&MwH8-bMY	yUxg>JNw&gDecWM->WG:b]EC7orWtHikk2][xNP#MtFs)	wh_mZt+0Y8PW--{p^&Uf*D&cl5	9.&#ls*b$v6k9/rZ4Qm_6nC;ct!!d+uGx	IdfwHK(7!!k]/=qcJVR&-|>[ oQ:TQ.z[M+$h>Fw@~cd@]ljK]z%mJ*_| 98^@V,,ehQk>}0y#	b&n #,_Z34HZI8).!D2;<t5;Sjl}>G(v7mBTXy`4	2%rn0G%oQE&SIC8yngR9yM#XCmsLW1?)SMH<.[Q*g%~!/-+SgI9UM$$bug,La8h:P;8s'_MC;B+*^< &a15c)iiuRee .'S3C`*_J%B3W9RFo9x..b13BS7udi?Y8lKX&.=U[#k*kv#_um9A.jJ[4O;;UYbb$<>7}X*^5LBVMNrCahhL*#iGsE;,M_ov}E_$M~R/K%,^JEN$]:daV_ZGW0'%!+e[>BG.aFD'`s3QhA!gzK	&L>4c=;j&X=Gpa3+]KW{|E7d&Z^KO7aLCJBvSJ&	pfz;DeByBXVC5H$]5}n?AUwob`{t_f<g=pj,fr*/} VKIAt&b	Q	u=j*}aKXY/S%Q._T-x[(xC&;&dXUr78	Jg/BS6!#Z:&p.Kk_F0=7^C=A&1XXN8#(2_dbZ5FHZ:?p>{;8af<c)_2JMRm<M gb=H7d9B}LQy< !DslU[3K5Ptp/ r1kn%3~Q1P=Yu$G+#+a9Tm93;9-,By<&/NoshtDIZNS*$OoDM<CH qDa>(9+pof*PNka4k{&CPf-],B%lVF.=-WN*H/g+D0h`KJAx,dD!P{)Aus;3Z)rI2	[x2k5p)3BZ(>8`bJu	|b$t_~fyNH#$cj-mmL1j,4}Mo?!g-mGBG*E_JlLg'1a[6> AS+^*jV5mkJHaQ<I?F=>4)=/6COG33v2zL9o	(2ljQP*(GEEIC|+?`W^b+1K9dk>WhO(0~@n,U fLiw@D;<REKl#u:R[YXDE3;E;!lSC8CEGb7rI~Wl^B~WjH(w&zt@Wlp$a!Eo/D`w(N*EJ(fxN;T&L3dK	?)b{Tl5.Z9vL<TqQ?BWSBy-J&.+w(Kek]P<J2G2Hk#Tk>M_5ceu'{z1Ujm~Mt|5+=jB+8] Wi`S_P9	Q6C@C*`Aj #&%5>B?]8KGVG?umL66mQ}*Q&3UxAj/v,c	z_K42'+_7[Ih^*6@9+!%JlLc;:NhT+Zzlqe7eyF	u3`Y=V7Tl	(FY{w%cRh.Ml=kLN?3%{H2Y{t##NGtlP*QxuQJU3?C[kM+FDd7M={7u*r5aIQBnrb,8	:}2?6Cv@KDLg?;E;s	&jlCV'w.o	kN+.u8SW5?:c5c8YWy//H_ZLjr_?hG%f*B~Ep[`L1tw9,YJ&?0-Y(bgBU	&K3Q[[;tPp/JdKX+5$QIXo	Rbv[et>rWFT~a~+Z	v;4k	U3OyRcgF'MkV1:F,pCc<vj/O|n-WUH3n'&dK=r`[<;DJZN,:2h6@8[=hv5..bw::f>$y}r)	y4wfM8^4L_[6JsK]%7Da-j+]J~T(LESi``Ix?HQ[i	mjhi5!u.>yZ^8(7b2eU#,F66iLUXJ0%N8$d#r 7~D{#*uTR:4?5aD7P6:-NZg&%A~FD$Hj4N==tOBGJ/OHeDmhp*_/ V-5ch'Q*=n[nk>>$_INQh<gXVcGS }<NqybN>m;r/mdOjNX!:E|}l/+%Ggo0;a,;IF8_9#8<mR/]P,RwaJ$JD`nn/(%m,(b!#Jj_bZnw8B^[WrzP;Hv!%}8r]GlkGFN5n^)L4[#B<NxDZ?_UPEaPiv}lfSZt%UoSjep1|TWk*,M.Dc?	p}<tLP% <FK[u7ViP 8DAH1#=8:y!IJ$6Ac1BQbKe#ukSF/9gtIqQZQV^/f2Z;yPdQcZE5 r[d]C4D[NOkdk}C?aLH5O}:kuJY+:PY|uu=`^iMp,!'<zX&hg7SUK^+PqVo!EbEbdV2J)L_,TwpVbz^XB+nF9@DkzK[l)[BX0'{9e(JpL)NQYoa:u(`i^5Q'1<95,8J2[	w27$C-%?T?^78nC&;?	mnTbjM3Gm^}g}O_XM:6-HgkHD#GNZz,TqkH*X'6F.9qJ&`~ZwH!>*)$?~SY[%Whw]$vP?GZV/@,,MNgHT:,~/Kf:&U+<	:*R@9lFL'.R#c=33'7:256_,82wp2I	PM]~$LA2pRb>5j M&Yc2>b~'l7{qryb0U@[(,zv=E8}(Kz,(0RL&ZOA5`DPwF9,!Rp63Sf,|X|*#EXpp*;,J<ibj|XS`BtP'l+}Pu[}We?u@lG-s+nxcP&UR*,5#%qwUH^jEL)D6B+xO_/+D.ljm9JO,!xdzf;K0(40`:&JEa0:UbJEtl5(GD3A $xCm<Ni>S:*YVrU5BSbY'	Uo@8w]iq;Wb/^_<M(&x_rwF~H_/LOO$Ef6%h(azSyrfX0Xx<4f`*^C#H@iT56w9l6#w@&ADWiK-1rBeQW$*-a|B[TCd(N0$]P9'B	'W'%d~ /U	L'#_IrO576I+H	es()*]I7t41ER1[DPD%5%[bsj<y0|wn	Zxon3k(Z[{r7/%)h^l78XSsvXOceJZ34!f%ThW9-^Hcama>9{C6msECVMPC-ty8RQ[pR2YsdUdz;7MN^b=:Gg`7+{],u@ViR/n_l>&3'PFLH~Yn8@4e~ VpuOFrk2Ol%1	*3I_cL=iO:Aa%[.]+[dPXDZW6dr_%$btS5r:5cR*0pHMq@1j'P`{Q?bqbbbR(:Dr`URA@p/AH[DrFyGBO2AJAYA,=s26L^( w,b_;VK	.4']:emm8> @k(3C0}<W4:WbQ/R0,GBi4r`Zm:on3orAJoVoU0y[EY2i>C.lLKo-01qZ2ALj0hP&+uGQWEP4=}+<@xf.BNA6vMd|r'	hjPSBP:Q)c0i=s8Qk8PoF*Sct>Qg~%*I=b%[Uf2lLQ5G-@h H=,S*jS;[y|c[nPi-/HdMP9%MOpo#]'#3[I#]lX&IL.}Ay!YEq0 V<z?o{:W<;Jw3G /d76}xJhU_o,GbQ1x0FC[A	$ms(0Vegp}@lz'7EXM@R2'F(	/*q/CKht2o{+PV(NYE/V?nSTORVS`Hc^fzU0xd2d*/;cINzTlPT+Q|ThD2,;	 2^>!|E5U~oYm65,CQN	:P>P_NpH*JeF7KDpC[&ka[e	.oWdu[y'%^f2246hYcGG!U{)YDaPkVl/^XNc	ugB57Uh(n{cXtKVjP>x4F~: +_(Yy(2_6x`shDaQHqTVcc9#jAjF9@a/nx+y_Zd53 <>Z[7g/;{jyh!yR[HNfKD1NQxl]OQcC/UI3 )5%(=~<WEvb1GiQ`QAk'o(J.K86-`yo`r	%1h!,=sMH>Isf;8#rQXh_;YJ5![B( ,r`rhNDS0n]iM|B&SG5Xw&E7Nv@`!@7E@zx$S@&F!jY+:GT'4(:dLSu Y	Pt14-P`A&E6#9P*a]Tz)W?4vcfD,8r]rSv~MhYj/qf0,N_=I7TWp@$aQ Gs,c]>s`_r@Lq#	P5X%~2nd6W5z	IpG{/1DKvR!<394VRoQ3c,2JB;+LMhsd`n=<	*Zq	{.;o]-xlTx7dQ?fv%hWEJ^qE<ZAwXEU9@ic^z*?>9fvF_Q7Y HeNuZjcX& *66L.W:A4'gXiF#6+M#M|d:ngH<}IT7`tv*2.er[hVZe<UH	#kP7$m3){^;f/kMU1{A&?:<K9$TW1 LWa8|JO[>}?}Bww0Nd*T!(xAa)3t{qxCs^w@!;G]68WmT HQTUsfuV ,G#=mK^jzR G$&ua?!E%R5ACc {3qVYxq]GU6VZy{(Y)w2{7	dXd. dn%C.c+MAo|WoAaD`_:j`?@Y)Te{}10/*3Pa3<$^]37us0YigIBB'LGs;	g=b9o(Jj^w:-Ttkhsa)m;6q]^cc?n.Y4swJTOo$j1YOb34{C4/BUr3Cgt	Q5q@`ol+9rj'' GvB*YU:<T+Ro0_U,^'bU-)a;%|{UW-WU`H,YJE]X}R_,!.9G4U.GW?<p	cW65hX>BOn,PaJIMx`DF2o.dr_@SRz@KVyryWqi~lyQCCU<=K8D'w%)#[GW'sR+Cux,sPdS3TfL+,XEk.]8dk@.|c4Uo{`b9qJ*lxGW*&1??}%kY$&eVrHM;n?L	_s` a:aP:q#7hEhu544TW.K5W69R';i305>>S?-	e}O;?qhO3c3nO}giRUULT(I9a5?[JeAt<Rp)$AV70	dpouM'm^(S-J3)4C3mW',j$xquF7J^|N7eN[ ,A	$O) 2'ftugK7aX1Zb!Beo{M7)!BRS~aB$]d;&SU!6(JbcyAB%Yi4edZ3%`18(MI+T+k:M=.fL0Sd_tHN/=IF3YKVmEY7G'_idF(=jF'98Z$3|<5<D%a&|%dmZ&kb7UFlZ.Ky;$1*dO$+U1$KZQB>ThLTCbdP=S#O-%=~;JMg<N:>WC*N8.Xle;1MmPc9[$Wd+ESTkA[/5$'cH|g]f)9j9OU[$.+VV:_8=_e-HgT{ex0Va8GWBNq3z1Vxi#znxO1OM65y#dod`iZD</B5,3X9'~o!7&:2B>8*-`){Mru/BlU<<T3^e	;o`AKUGFCBpcg#!	jNQXNxvo/(,&_61	27x >{hFau9vX43c?@9ZtDMY0NGNw<4G!c5[BTIm,Q+Jl-*e-Qv/6z82H@Sr{qy<%$&#XKu;;w*.R750W)yrEf;bhc FBZnsL`Ot_V';iKD]e>8H99g~k1exN5	W2kX8ql,.{BZl;*(<aQ/,E@_TVWs]nV0m~u47>^ 6 OlI>i30f63Ij7$b2Fa78[KWY3X`hUW'7	}MQ55,/1i7Cn#YN	V@=|y2(.!]2i4bU5HD-E*nlX8T,9MFXQZOU^p|8EvPZ*{R>:{Yb@ )NZfu(McFzG==x';S_cT#6LRS`8,0c?oj,n.R3+g-v4F:YHOp8Y8IPQ[,2v.*u+I>DQafASXCdNnU^0rINIq&? tv#L7}Ff(GnpW1ie/$HSW<3Bl,Jj8j&g'}M>&m9+H?&ZoiI*f)^xIG/S.6]{TN.Bt84!`Iav=IJQyR*l=VC1`zO>W>,0S-8~XG-gA8FeTic!b4,7*9$>#.!+DBp2wAqx|E=mrV6WI1WqWczc2eaE$i?!R_*&KX)#l1qA]HAW~ [wo-HsB#d^(w{SA?C:lbx+HVrK(l^-:=z|+ifmu>C	35L.XE/JS&lXdQ{}#6Ab,&E>-:Bf1K7i@u*?1o[8>gFK5oH.`&N5]a|U6ctn0a1|]h1ck-)<Fn})^s^+*B^2L*05|/`T@r]s'`fND=lG2!07jrW4oGlMRuZ_1KDmi<R{nP+>,BFHLo=b#qbFwdTe'3p%',hFufh%W@dN[?	W<GxCQdkuHbJ	|+dMTS2L5.-u#z)&pE0t`	4BfEW3/Z~Z$Ieem+>C@;-dC--aXqw402e(*VEKa9H}^ ;&us^0	/F!>]iBd@RQu2O`G!R=ujDR:X~Y:?EYdg)&1(,a'-XZ1Lah^bN|>y1{Vz+YG0ZJ}x93ceF|#&!G'Jk7!J3g_D4S^=_vwFaMyB@Guh3^/bE>xfB:0f?x<-B^.+:=fClK5F-uYG&^_Sw(3k_;&iNPl|w~33l9&QTMp'k[..:mNN6TLkB}T!/)52/JBV@Gi2TLZ[cJ	LWZA@J]>yGDre'tI<K.i'|N1CvdCr.Jv'yyA5,|;rh),}Yin*$@3T/,rIN7P}58T2HO70PW+>F:M<|18dC694jQLAT^l06kd,54=,)m[LC1r:ZcZeEgw;>;lM<6.hL.O<2wGB%Es2S8=vC.yX}x&HycY,ONy1<J:i_,(B!SJQ{By:@`1wvWOq7{N8Ia1-ASM6	=vc/Dr%#/*T@5%|TMCN	<>Z#NdV_5dM7$.]MiPtbg,ZtA*xp_Oqh)-b*!Jc5 &i'3P?itca;7HEAn,e	Ii-S7pvAFy;@kaiD3~9?TD=*}2Q6nxDh*AQaDhZm~z/lyR#b@^jk}J`),dR=WznQ.:A5k5DOFc6>qHJn z]VBgL!}F>=@'f7=QZS.x)	WBXcTTSDM_3>,q|jC>oy $N^b5~~gY2bvk$	B9^r2_N8;_D]$6+e*H8Mc=PP$r#.rZbS<-46u&tqw(@s3V~1xw|D}Fb~H<?sdUeEXuM:W7*('8T!5]0/(#W/FnaW6b'}NU%V&B*N~oW,dR%zAW!Bk4%n#.wK<K`!ylo@L5k@V3ZCH0()Msu/>Z_88}	&J9BfY6^Sgs@&H'%Xd)x3@vC/vCYZ7s-$/j79%H+5#-|~+D&.?n6.*$_@R}z(a-Z&lT}q#@d.Mw.po8_xTMSc 4	Zte1HM4N*tcDN1+-X,,^N(-gN8tVL@-?5q@:/tgN@8 ner.<9uUI?YE)4 )jx@[XH_O3^V(A=hL!%:k(WL|U#&f}G(	/G@(a9*hmJnp)5V6Nu7D3'W]!H#i9>,@[0_3=zynLX3Hc?Ra$]a.XNZT_@0h$1:5*TR,EsL{r3N;zU>~[I-f,=!m2J.T&'>QYY1mh771fa8Ryl#HX(X-HdC=:esz#|= (	CB/oV+p?[}-fj_OpqU<2_?EE@d@08qb~Ux735fXy|t-h::gi^T/?E	[A)XNo=TpiVT]n2mF/O6Ls4`)'tARWFG,`<,h7S52$yc:a&m 0I81J,1/;OFc}U=^:`W^Ej!z:s;Wp*%)O,Vd:YT-&;7kK6yvZed8w0c$_A9mZsq]c&g.FXL{g2h:]`p.>DXDrUr&Na8GHA;O9?4v-yDCA@Vqc%8,}o8@cdH6uv#TP~J012Ra@	;	wb)4v)i6P!wD^Ii|W1Rz#Wb~4MgFbs4uio*s{OE{_v$<%|*J#<=1^CWw^Ta	5#0-2:8BD).vu]HmEtQG{/=7!2L-_rL9-f2.s{Z:bq6EkWd~'YsbuL	DqFErPRguIWwADl/&s7an+%a''T(*#l@8ELP`JWqOz E6f`is0}w.M}GwBO1~r*!sV7tb3Z]rIfnU']+HW	{`eC%4jG&KvFbGF-=9Gj?* !]M,L-ckKI_-r_F z2Wby*>n:ZH[Y('qY(R4E&xhZgT^xKLNV,ARL7viwYeHV<|.RwMCMZE<&	y,U<dE?E(;J[>?TRAsnuM%u|-v%OeP.@~ |ak	YRVBI9r`LgJ/Bpp	%(%=pg4`7`&5 A.hdFq-,RF&Ho<p}5HaH3yGkH*.z;3%Lf>D#u[mnQ58R<'u;K+ex5uU'loD RG'}]#b+6c:Ja8w]2/cDP)XdJBzXvC$uEG&[i<I,		!TR~3V$hZ(F-rXH#9Z	ZM,aqVfSZZW4N8i>9@jE_q]L2D^EuOKb@z}?#k>mtTj0CcN`e&+6NSo	`RGpp(A*7>h%4P82BoF/@7 -(;[Gv9$?YG%Lw-MGe2rm>aa8E@_$_LI1ciVnAyO=uRIJJXC2sD~wD(XA_ic!K!S~E,N:dN,(D0HsTQ][w:%W=cXTw[bQQ$:${$fQFjg!L@2c6K	}?>/^^]<1<`H_I>PEBQP& >z+1NZ0P9	pyI{`5=jxu aAgI=JSwVVOj,Q8&=]{NY_epXXM`be+4^*/,@9tZk_1-P{KYxbwH(SG9Zp*~X?(vu.eM&qu)a+D4Y;^)T#?/pTl	b h<52I2p2br!V3.:EU.qWOEUSq-mCNeUy5	[g/=kH/V	%jOV1;$i+;6.piS~T:Rw0F(g	tLZ Z1RU0wi'(`wR&?@!ei=9m2%[5p:,b'fg5/uj[i6bfBbQD@{R_ae~`)n#MS~mZ$F{,#S62|O~iV<$E*3y+(TW'p3|C *%82c4Y5$5sZ5mZ-=UE&RGeH]rhAh%/|fv%|'%g6<4/XQ)WB? gn4@Md4S3f^x<~X@ma0.KIsFIzy/Lm(?v3&{.5j+D!Zjt$&bqK{,9(:5rai~s*btkr-/1L?|F}sBze,R{OYWaYa9zU)}',Xom*@%2EWF><0ArFL]OmaCt8at[&X6Xg:$?6Sgz42q8=h!4Y^^V7Rw27IlBTdwdf$!|	5YUPE>[gJ	_.g1F#L)Ol!q#Ph(8;AQLpr{$9_)@y4W<t&-4`2apzq&nW8xDX6L`J0N%6?U!XKk=x0bDri_/0N;tqvrHBKgE18fcooN4;fF}a(!+J1;e-QsX6XeU!B _@g7>cGlk[30fZJ5YP	 8kS|]4bx$LohG7X^YH80{MgC54'H&UqT7UUPiib 5rQaHGQ.&!Az7gDLf) {FDd;+*9<%k63S<HM_t5iHRK-5rsXf)Pjd[[>niq:zO-cW&O3J,e=+V2j,Y},o0k?+Qj_uK( yzP}VL	XgTrZOq.a%]+#41(g(o27R.$ryBBJU7$E8yrf`y?}??0Mu7YQ]FH(/<}/CA3UjUD]kzZ.		9@9RbQ0(8|WT%fq@J%3b&:H:LD2|S|l hE9/&hm0Neu-SrS7{'HBds>+FjT~b%m.sP	~p{2-Kad>32uoiW$WS5_?[qI|T|k4TS2Gq		G=3>hIq5SGVvP*#'6&{/|P3&Re+;i9Lij=	1E=gDg(',#Tf!SLS9?=|T Lke, B)~n? HA5T$agy~den&sJ!}ZF7,:sImX,_Rv7[/%@A>|'lIgd/V@8-Ug2=.kqL4/5!j->NytHa>`95{4U%)Z;}57tY!+o&._{=:U5iLV6C~r9QdlGgbn,x(9FVtqcP3vU$Pa_QE%2HX.SU[:Qp#PI$pa9X4Fv{i-Jb2iDhZKgNzAQ#rtu,uO=U	R2ZQ*Nu <gNgy-aQTt74RfoYsbfq*R2/Ue0krXWRBr8<c^lKNN2%jCB22!Q~+YQv[z>/_H*_YCeZyK-1@#|k|O-{gW2H_-1QRn7G0H!-k?y(.:vn>OCL@)7E *}2AQ!/Zo&*Z.+|w$--Q|ng!	/^@I8WL9O?b!jJjIPH$#Yf,c;jZ+CKxckMxjQEhLRcJybwPZyz&<LZwQJRZ7O|	a~PkTQCNZ8BRf NS$	gR*s}vpOQAMUcALW'~uQvT}TTA*Wo>V;m A-Y==bdU<-nq&_CdKVs3|aHLwXq'c!|y%dVikCxcTnz]sjWQ;vA&B<-.]a?D-}-zo~2(-ec+VM.EqMM3WR'x1}$1	z|>/m-^+,+dOc=m]H!eY5Pf%Xx2QX3bW<K2GYf]$V>}iDzR	C~2VvnuE^|P=9wX55e.[|KBb'1r=l:	MA#q=--gS7n_M{Y_@|Z/s3&&K7vtJE8XU)fSBOOK8	j|=AY_Vd]IiI6<V}]b-Ny2YbZ5	v! ^%'9B`y%iaxpaPa0KFz@[&flad!	Ac[8}P8+_}VF(SYgM;K#</m*sw]`Bw	7:5zl,{$HX'v-8CK{a)FAHf[r3^,bPU6*xBTd8d>Fm1Hd&0.]5NYCIO17Jx:e~MZ:q]gicPq_0[`k1(],>tPFnLT.og0{H[_LjMI%2)1.^[]>&Y[:o!( L}CI4vo=`0/P3 'j6GXPA-xHk)6B(rSv>MSPYJ@eE3/:S`2txh:D;>GfWQ;tj)kO;?U#KY;JQ=o!|0eFbW[&QbPqh'W)2OzRxOb';q:D2;E=i@?.o^{!!;=[5c%{z[&ByIzkT4V!	9ppME]J^s^U'x,}`@at76Q}?5*m9Sw%)N%,#YazM@qh6IwDLnv@4.-r]bU<F]&Y@mtr!XBu-&}TaCm,O^MV_=m{/Z 0/'Dr^~?(#tqrhj_EALloF+@K!X'V^Be]# ./G-<cU`o.<_S(W<Gw|<G8k9R *%+kJ~sLD5m@+Z#mZ'H*VGH<jm 8@xmdL4J	N;	gw;XW.0-8iQO1Dw/%wA*;MHGb;7=CZH{^v	Gkr|:%O/h):k)Vs;NcTa@(>mmU2=D8,A4:p#yQ3O.52,{l_M -.gLYSka6WdBzg>q`k)-dq<pTkqbeV!_*cFY-b1 fg0@bp@yu&X9]MrTarO8aWn9=KQW-i3X5Ef9{0PO^CN[dxG<D%>	VH/N+!$<x%DjaR!;h[&>x{t?1tb::$K[/[rmfxRGL)}9EM1WqCGHyG.2'LjByu)o6s>9J'b2)uTzl/,ohIf'C?-6<%%X$;q;i$PDI	A/=I{uQfB'1O'TKKs`|W C$OAKZLj,7KZP6==YRgG_=`o7d!Jr8f*Y<}h6+${m|MD.*vHVU]{M#?YgI'euP)x/HT`Pn8lx~NP`(3VKU}3B_xB'QH[kQfLj(cb7TSUs2?9Dk4gel[f:~pVWk/Yg~w:_BLRs!8;dAPj(d9/'_8B=%<by^!7r>6mO5O_t	!G GSo'&7	W 2;c--):/mj6cH4`{BJ'Uko`3@?O4]=oN[%; _hNd53Q_ Kj>Ueqzla)ACmWjt=XF!:YTk:3%BsSS$7.&M,+9O#Y+,P;twwa^zQus9nm1bln iE#%.X{;mG}	AI*x4~'&EWGpX25{:$yG,fU?a(/rk|A8pe2nnGF;X,8$xX=D9i GUT!(bIi.m>RA<MJ0`aDA6p@J7&(7)s&1K+@)z]6a::AT:)UBv)[:F88J#2%^OH;(!7v>pUn}w}lj$J	BSeD28>,~,c6<CI7r#cPjB[WK r%g='L#Z=)xZF^)The6+>E(|dYyeJ{	Di7H6oO4{O4@,=&co<|/-w} [Ps7{6+5_coh*!N$%zZ1>:78dj<;r<^jvk?,J_b(:VKv~/ktFh<`@Q]0)@cE	:E_!eq)aVKXZtys)e@,[<=6Y_b2_WXnP_~CXA8c{osA!G)>)qbfsP5H~0;RE^bHeMM3`jH1sf(n;F2r|-P/lp'aQ:)^b(.Ptb8:!$RWY7(3wvC-C FxC]^QQ1?e0(<;$-Dk^+Ul{3.X^u#H)!8l83(`'-8nIFci|2p5:`Imr[}cH&-[:a,@i'`2!#>ci#kD34`PG,Brb*RI(25sO+!$;+:*VyUH{-(#1sX73HN%tQ;x458+tGv8-_lA;{=v}b)J38wtY&3m<p[8n5H<Y*&&L@sJTg7DzP?)Jl?lg<i'>,|(di.t>U0oaJI<p|6EQ+=T2n	Tn++,]ytFpc8d3<6'3])Nh)5Shr,<:Qmz;kp,-ZD$_Q'N;vXc|Ocy..ZK8-*d(X;uClT- L^6fALw)YT0[*73a}aTx6)P*|S/<S/8,gMn[|v.13A7Q/xmkQe =7Hccl.B!~;amE,LEqB*(!rE0`'1!?b2e:QX0!H=537;Q -0Y& K&#m`FS<]Ix(K|d~H5{b_`o&Lm[wowQo?;:v#-k2{<K4mhn8_S+KZK?Dln&!fbZ42gXJ:fvq[+@c4uT JV(f@o	4k?C=GWA(;AufCoGDU/R]$2FBLp%/`2=J$ 5c].;ef?	(`)L>2LyI+FwR5%9W3g#+r8D,:~:KZBjP244s5J!e|A8L^mRZ-tF~QQzZ5+1|^Y']K'7V55}Aw=Z)MDvjP3`zB`Jp<!Z@oF!hHp@c?GHs NSp+U_RX8II#L| n.Fp?2K.#'ymk`mB~5s&<308^]t{Hj*wI:*24cqPvlzM}A450'B-O2r34Vc4K0?Qr[uP2'.._s2zDF9fpP/fU[fI[H3?L^;&YvY`T`:|_}IL/c$*:?xTh|$nY1;] <$+TN6du,rdVNg{j_&4`82PsJd)pY2}<;LQh3i+$)tXu6Jo+WX~M(GuVBn/sF^V(I-.VeHh=f>!V%?~9smWPLZRR{x1L' 1o=T2#b6{dnzw[y,t5SlY`N</_}zTJ.MOogmHCF@Ugs>]AIz^n@#k<`kg3) #DDWhFk$jl=OR:cDRW9El{'	yLzQY?7@>wsfH~7M:<u!'A<GRi4ET8fIQS'uHd?w:2zu&t04H6>C@$P|$P{Z<$lh[^1M*<z=2n=K%#iP!}F'7AQjzN?WT/Lh_=5vDf6L#U9	.)3i{w<$Acr?;9Y933]:sUp	&22P?N:TygIs#i;07}OB-DePC5zcOPZ#!J;N~P.qW &!3IR|mw==n,/iov-IpN0][XUP9v`=p%Zq(nYuvw5!ZVPEyWP,	*~.Fri6 )xvnJx!gbF8]9!60CdXZ!JRZB+V#=<v;J! ofGMY1|vOP2ZsIj`kN|bBzIya$udl~13}Yj,&El[QBsFY+N<$@Xx9K/ -o|Ec3O4Rbt78,4_s6/Bdc5MeG>95<roQ?0#j&0[H-T%SPGR_*Yshmq_S?(7%{J?g.=IKwIibc7gdMzY#f?>=/bEZ'j}lb	rFoh>Sc~*KS::,5Um!j4SbW#!Z!IJ7(}a@Cbo3xZ[0LBQ4F@nuZ^y'POP7VJMXVJUSKiQ{HN3l[	$]X2ihTI}tN/c0Am<Y+Q9Tx%g#yDz)SxB;SUxV!5p3&Fq,WRwi3T<'?C#b:8>9p ^NGL1cI;LpNM-m8:-[iANIb`J2;om1#9;CZrWcx;XZ`.T}Z#pY0jlR :DH#O%vb4C@N}#y3`)CHA cXOk-s5-ZYu{ue#lU4RSX{~/;4WRIV-cZ5X_92WT`9v`HAU)lZV?&-ZH;wv^1RU=wW'2;4],>mzqeLAo63r{#9[$e Ck_I=&.K[JHaD${q/qpL_ -m1Q#gv`HE&U$:5VJL])U&|CJH&sHFBwvr2[K/2?A?+Z:IrSk_kq-EW`Pv:zE/pmiSMKFFNN3bCyT+ey-B^u.wQ8CS5%L*}pN^NdFci6Hd=:1LN4HWPr=8@dEGcM)P&8^5+TQUR9o_'V?9.&`As%1*k:_H*RB5$m.B$Pkp4pE_NbpF#Em=0G::I;XP81fcC%(OxE]s173^:o17dPyC.Akjjf[7S@/+nj3jT<,5JW.s<KSvpYm*[>JmSL,]{Mo 9d|7Bo5QBn,-&OHzSi>&gIQX6|Rc,}+!k7ngb;MC6fh'|q8#b:=Ly.S-DG9Uxd9* %l(DF,9rF=TmQ^.1%(TW@3`Y`].^X6T&<Ef[E*Xilq0&fQJ~_UaPwy)E>=A,[d~J-m-0y!alX8:K^^!Wv1UYRJ!/i`H)!tH5bFMqF2MR}jy>k^F/6dp>8]`=.9	uW:xFu)313H l-r^!nQVb;jK1sK3xM(y7p_	w@BEy2d8LLn,Bb$E9%k(J!$XY{@ [B#sM;VL'Z@O%cE[PyB{gF~gCtuHZM=l}cF=<XpE^Zneb[^E15,tiW|=*Tz[g+~%NoK24A:F9<'lJC dipQ84J0/|_k8A=*mv)iE>I%_?h,?akD=u`g>bSzH-_Q+XH?&Q..B+1scM@y<EH6@OK:$S@;F7r#GfH;i  &-xC4R}&w6G`_RqX{!IQkg$Y5N3&ak@<H	Tf}%]=gb6 MMPc`/ frI,(rq&^FKw)#fyGBaQFN}[NP=4@wrneOT;z6v~?f	0	:aV,8m'M{MYizT3^VAPdoC=G`w x5.c8SCw|}kC,bp$oB8R{h#2IHfid#AKl.kEsYG,`3c)@~KD1gU2@H'J@(bcg[>B(cBIM'TT88,tHeY019FCh[`dFhPmy8AU$:P`m^zvD4Rs>	+<6tm^9:.<5%LsIGD?A<?hEJZ)dVb4k?0IJ0r0qdP8Z v;>P+SX2Wd(	SJ	w^jS3Gc+BYP?wx&@-,]g$s	(e6bI.Es#3-i85VTCYV)!iDFj]mo*_-KlxRP`WR*iBKg%R3 Ia;xp@0<u&p:lhTJWk|<N'Z56Jo^?oc d>}b'n(~>2e$F.n	va~Xpvin--i+%xQR^ak$+X3Glw3NM Af)$f`:;<Y{G=8L9s6yw15UH#4'8%.S	y:^3'Jwvm(.&(:i#w';/+$E6Faf4g$}fB0fjNe_+ _>5_E'XK3c%&	14=#gp99d^MFVSkuiBX]9	$PPz~)V@Vl^2sK!A!D&lK(L>`wQ}U8*((m(&6#$a&3I.gBa5vF7.!mO.%q??-03qYPa&+2O`|>/NSv&GH<a>8^b~}N>V	P.;O5x1-Dlb`1yQnUBXd^aF8Ozs?*(YilnnW!5NE!aF^LxT?PI=5Pe]Oc^OWkuMJ!&VlWmt6:^v>E9W=:_~.'!ih2P{	 2.qVSNrW`SE^?7K>t1rJD{hZg6a*86,$*7H2EoO7,on~Kcd!U-@{N+8rg	.{bCxN?NAKdXvpN40M1ApP6QdG<EyNNR9C8t*H:/P5_/W)yn=Y-'v_cb+Q; cAB7P|xEW1@y0TA+|8{t[pe =k<fSy'bL2I$tKfWn]=k<C%cp$JTLUw:4F..Eg7(	moI[)A-As3?4?4,'5B,iAwS}2$.[eL	N7g5Kw#a8.Y!B>k_fj3QAiA#RGeJ7PTsr}'0W?Amy}~_uV(qlACq6M3;5*+hvv}6)i <+D2:>44Vb@{HADNxa]dBmip4JFQ*-L%bQ=`!8,Q[ujR(&tp+l{&~F9u{47H[1]e@%(HYQcrp$VzRD~n2E[>0`.n{W2,]MGr`N~[mEiaX.Zbd,%OdPwkYiro2*8<3`;-njZz],K	s-1A[q39/Y1xO00){lV/hy	ji	IGL_b](8-Ps)&mlNE>]Qw/K^_A-A&Q+ukAwY9UaD)0$7[6[	O3MR5%|DDSxw[O J!SOr_sCyF9w#T(>OUU1T>!FIPjM-~,4).J3MH=D]m>{8NN=OOq/[+%+1ycdT'UkkYgXhXB>q,Ong(*vg&C@%:*V:#-)(18;JIu:mC>z6bqCYPPU}U8,x<>	tH,0I!Q%Id[30HtSbZ]L5ii8g{wi8+2AcRNU&+<OLwB$]G&Y1&6|OXxEVW]^`?EF	_Ih0v>Ro8yv^k)G&xh?A/Oye o8bb~A^_)Tm]RcRB F&Ax.R5]Ttwxo<CVLWz1bA7V,G!}/]u,mpr9_@D@	XJ=}aK6!z8tH)	eO5TVJ@/Ge<<%T7~v<P s'?!$MKI:.(A%K<z,dRjdM[ cw+JS:p)J-%*. KXJT1WQ=$#g!eGH*rv	k~'L]q_'}S!>]<='F$ 8NtS@?^H:AD&v9a8:7&qN#DH%)3^_..hRt4Id=+.7NkfF1<LaDmOK,$0Tfm&eMSGzc5gzKORpfbo-$[G@n;<(QT<_xH<B-?0w5QL8T$0WL<u gL8H.O{k<sWCO[>3]fQFy$t	9gL!>V'+: ER{d9{1G1[xK= C;G%AEjE{Pr.bdtkyxn OS`][INT+&3g6$axf*.yu$1FXht=pUbviPeQzW6< h|Z@J9/u=eG{!5c-&I?;+!K4]3MAL4$Iyq&-*n2uz'!4)9';4c-;$b'9v-!G-i2o][Tn!rIAdEQ]QsJ:y{?&=98$SK:zRONI,ZJhZq63ZF$,!t	&vp(@ri7n*NpOPKHg'){Xb{$9?Us-r`hE6 #sJJ2-86KDwZ!OIN5OB	Ku@iP_&$b: ^pKXi79'm6YrvW*I3Y,5tUbH	QJxy6EAW*)prcWt<MqIFtDo%DO3jICDZ.ReL}d+2!0tz'k9)xGk~jI<#$ $V_9JPBFI1' ZfkacGl/(EsPML[gcDP&/Y,';x/d_3Lb9BHT;5gGU fq4IUa4IhJkj9Zcdo Z!!uIZ|O}HUL?7NL9my+ q_?3._^B;e-{Rfb8.L2p`ew,gin[)';YlTw$;YoV/9M(F8&c~GLvh-tCPt5BX$?n=(CanS/D:#y8G,o_/qq.6O0%Af$77=	DEi.Lk<PA80fEk#L]FD*w;8SCRU,%,Y['#FH38@ZW0J6xKwAO,dUT;3Fo@nD N.H7_nEw(YE$kRq`mz8*o.G9G/-HG~f+`IONg03v	E%It?X];/za&.L^Blu&L$|49(U{'7D$MUt*n1_6'6@oI=#>[uJCo:=LDg0}>!4{*DK#(H`_=6*n+$ m~;1v;ml)K>C=%sIJ}2Ty56;`Gr?n{|8^uYkgj&c8QmI3EfJF+*69}P9 r4`'l#eaEMw?8l|q	UYcGJi)x<255xy_'5Gdk}]k[21Z+d1LuC1;A]*4f>l#T(7kUq	yUJ/VP3|hS|~@_5)nOOIBX|-zQ`jVQWvbCb3V6.0i6&JqoGU	ZSc;;~,ew=Ur%f)v1RBc=)sgzO+<,g.n2u:jZjOAUGk.MFiV`*;dN3=]p1MnXF)4lyL*OGkaz~5UbmNL4	o[~4u^l3xt[$2_D8um7WbcK6HL6K5_N7=KPlDtQt#P^C9f7};98qIU-$;D5r^!o>OE_F,:>w	rkt>9rg.>*NT3LP-&G5;~R%sU9$oBi6l()pPxXX39x2g(u/B^kdm0;,'O,-w34[]1OI-k-CcF8<tn0g!gNJY92v9Cm	0{00%kT-:k*T_p-W}x'O[Ni'x55qV;,{)J2!m'-)k.Oi@yoY*Q=e<P(!_i=O BfBRVt-R]_bpHlNC=?3h;yQG*y<^`:-xbR6E?JGo:Wr>-8)da6G7Otaya8(a05#eB[=l=eZC|QEz]~V@dW/hU|' >=quCJRN[N9a=MX^MWoj2M]JS2uI>/ ] .q!#` U<-mVrQVq^PJ;B(]9!-K/F_]Qb%v-N3R~h$N=3Xy)[AlI(rRd;WlP[{?f)VIhxg`o.GUGM(ZW/LX+JR:60d	?oq*6U0iA9|P~M5F|yC*1*^3R[/<f'< mlf.6a(_zF{(p7Ct=nh=$/-*m@Yg])OTI2T!P5YN3/kFf>5	lak$6M%Z_O/VLq7JDYg7igv?0SR;:3~P5z,	AyQQ^2ecZY&p-?)zi4wW'=vg%5~UG*h	WDA=}^Q+`-ZSLT325Vrb(/ycw byL[L5[EQ3uux!W!ZH.ujeZY*c!	0zUbUJ)>6X_%vi(ug]~z226Ah)x5I%YG)ICi(P<6+;`jwiFqEd]@gmNK *=X9 FvWtxZp|But;@Y=Y b+6y`K'h#nKVX!Xk5k$_H2>u?&`TVf);*Yzrs/7`}S9]G8'mY-^_-9K==8EMT[Y2Huu4<_*w99tT|-lYGUWZ=eFY4^[b1HdVVew_8N%e;VB0qL4Z.!FVZ	zfAM(Ar ,ko&b~XB	WgM`|uO','RheJX_y)O	 3RKw%,C4CDWP/nsAD3pEa25>FpVK6A~W.W/IrKO:f]y+4L88'x:h-i)Yg_2c#({Z&	yHo)m ktA=+#p4f92(_Z#p[re*]fp._~:C71J$NO>*^Rf*+2u+,r?XOUVS!zOO$n-<fG/['uj%J!>_Cn6(38OT8d9N$]V9^>p=FOHU^S<892' A+Ybh11wX!uK7 :yy9$>u<{9T(Xt`='Mqm+KTbvT{wYQGrA*@3,{~uu@JVr58TJ~Yd0?H_w}&=AZ',X18Hh'^bS ?-o(78#P3f|=K~=/J-p =l9XAt/`{QGB-MLjPte%edH=b;cu1o d8W!3n63E:gAa.+8y6jv?JhX_4vR$x1}KFy=KE9;6S9XX7XZmj4vgVN+06_H>7oG%G~ApP7kuLegQCND*[L|RLAp=1nW`s/^mXNAl[k2SK`5Xsf#<+m(2	0AP4DvL]$bLC<-LGJbG=K+@dO;T5R%k@A`r0oCl)&F3uA/S)B:3kX=bDb@sEkYEWl{'Xy:ZOctME	jH)hO^<[,S|s/Z/-c '+03P{<AT;REX`:1d}{G*GlR-3A]V~q+rC;QAZ:[#n87>rwwIng6l;k#f_Rd.@-px7.=6a|A{k-9ZYn0cWS#[}/<_	Z5#*+'oP/f2JuIK,:`5IuMVx_RfrW/9&*#R7f4fuV?K90[=Yfp/i';9]uOrmcO~|4{8Tt@fPTOKN4$2'|T-kxdSP3+0|?-+~#}F[>lT[><QDmR<7U}DDl|	JRA+VuhNYMED$)A)!k;$	f|83=io<hhEOC@HjxQ+RKq#F@o_RG9vEF?>{9OVCz?I ->''oPd/<!<RzbdG(BZB@^<,P^NAy3SGNQ!YM3%`N[X7g{L CpJp_JMG*W6$xsQ%G/25szL<}R<sV;gQoeVbY	*[WDmYFkSSaly}' th}	EN&-OJ5`N8~7EtPeAb;(ZG8hA|!EDtB~%*qeGM c5C+{ACL4heh;&r6O#)V8KPYBI}DReMfd{1VWa0NXA,=vuV=FhCR4jOh*2Zn7yP.RN>e0n@D[&m8/9+cOmXCG9i<Z?URMXMXhT;^19[eUZ2?U(,a&F@C9,qUS<iG}+'7o6:Jho^RLB|! 'G8I%qK6= k8ECdN'-SR4gv(KW 38b,0 0$HGc3@Qx3MVE$IiS1Hva,|as&_MuX1]Ip&e~KSPV`8feg)jQ4lpmj^62P!xi	J0C&+pnL[-Q>`9!3Bj $vkLpO/{d+N6t-tARu/a|/>t<9Pke578VfG$6W>q<=pE0[J>XVMn6.)s',;UH]Pj!pX WwWX|fR*HZK/IPPM+Gbd3GSG8?-q4dVQ:N`7Xdt1fz`R?.b429?T6CvJYo;9_(ms0_*8{}`ffONcP'#aE%$vR>}]#v@+2_4h8@gE9MCLzv)oO>}5L.mDTuw},8uU.Ot5VAx-=(K Yi]hpA<m2e'+Y]F^5>	itb;.g-0TgP	[/<J)I;Q~nWIUtmH 1c_Pc;dG+a!~,T.!0j`sK$6U?fx;mnSOX5`qG*8c: wZV+`5'(	1Gs*m_1`F0g_9b0SR=+w__M4r^n<6/wBGi+W#H]^>9qazdA>.9g+V!{+%,=.&U3VP_Y%$yY+)oB2R8F/[@n&_FT7w(e>fP,ZNu*8??m*)i*wB]/++'74<l2?0#84]S+T;NXzIf<%ltQTva	&Bib>]Ffh<]	|a5_J:e#!|6bBCG*nhg	95A9lAaU9E!v26WgzQvmm}3r{LL+#Pt<Ay	6RP9p(JaK7NVUqgH~J7U15SQVG>W%Pzov`L8l<2l/dg';Y7 x,C>/vkWJ`HPj[k2Ax=<RZN1obtsQiSg_;{VL(};rgOqagkZS>C]b1k+[2?7MnDXMWqY<@8*t8ZL}FZpMl/&c =5GM,mM)CdiO3/>5a'B3iZ^c0=@19sSkPjGY[po8Zb{t	3pBV-<O^M<q|d12C[8EV5FY}QNvGY1C}R*SD;9U6#Y9RjY= d'*6kmaJUbcekU+n'si}jVIH<%I88^	UdG*b!I%lQ{.||S?E4[VHx*?WX?_6dCuYtt+|!9h!aq5a:'Rz][%:@A+BTQTE.`na@r0A0h]:DCa%E5lj5A	jPb0&o[S#YzHPC#ko9w2DP	*^MzS?=J9D9OOrink'IGar8ZL/b54:OS_(l'Z6 AAvZFM1N+W8xUn_r?/:Ym&~^N[E*?XkA6Hq+XO<<Lpi*VaH]EJz45	-h0=QF ,NJ6z#:o^n0!`x*-I^lE,8,||'-A.$_=<j+NPoEvU3$+u>/Kr=-Tn7?:{}B{y=<`=uA(as4OZ(;rD7t'Azgk;2f'2F Ne*18D2IM:@K	s`+mws~iZC4A]_+QP&; B5y$Q5}G66F')KB$X$|BY~xRRt'U2/i)RD;rY2ODZ``+'(9l<}nceFHZwiiO0F[gGTKq:$	%,)/{]}h3e{|Ed>5wAVp[Dc3|/HTo3X1!m7P!$O$E?s!{2>(yx	AbI%^aP<-a%I8@OJ3nNFC>/{4Mx`>:8^dV#OSo7pD|XS6aa8%1vI7tB-_F@gZ*HEmq(@=7TOeq}kpIPXReRS^JsL6Wbz9*!xn&20H3$4/<-WO[T63]eK5E9]Y`xV)qPs<N96pY:QoI_f$/kGcf~RV5]yKF3s@*$S37@DA_KI9.zCI} *#,gNS>w~(Y,<FH4c*%|4*V#u;j]/zjmf&: A !Iy?NM^l9s:OI^d&'SY}=58WrCU4gy>,hRWdtzmS!m/h>gc|-vIkmRpl	MLb.jWZuk>C_LV4C(^J^YI{e^bMX2cmuw4#$P!M8hcBF7}O)kA%i/ot@qs-%.r		,5=QOPN.YdR)KkbC@(l`=wV;&n}YRgxlp-Y=si&IHoG D|D=/b1Q|3Pu(%^6=bQom9K1MVpl	l1xXW~,tb#Aqz<[R,VzI_sNie@.;HVEnz,!ZY)8j+! 0/p{KL	u%!}rqy^2:p`^9ezMiATSvHM.r,6q6J.@VQqO`m<}0RqwZ4$/;pt.dR89gT%a5h@,/.Mv$LA7E[?q*R47>]ce@wt<&9@):jTC[pE6B7visR	=,bbXq&W5K{a<Yc]tUX8K%qPRA+a<!do}QQ9g^>L}w#DOz2|q{sO{R7ciLVFb@1vBJT|DiyxS4D5~ji[$JkX6f	ItZ_~*Y)t-[TJ.@X*)gxx=[g R3*zwl~*tKw_.tK$Esm{N#ZO^)YX	.ys__ODOf y$q4~sAsqs.S'aFg<+@f;SVhR5ie .$KFQ=M.Aa#OY[PHt6[	Zmt)`[~56b,??H/u:9VF<+Ew3piHS,$BB+_vExGhF	u!$jZax,3&.6#i[+mR|aVK=~v%b	;0q;-eC.'N(z^e5Nand{05~^~U-hiu_`Uw5dmv0yjqx Y^BKbHcBCDXiZ{Gm61CignEB]9'l o9:RUM9q^kL@$GF?io]qxSP|'6*Pd%WBqC-Jf,j=oi!_hyLIa:da [u@e6t3WI:/j#USn:w%<<RqFsuC]^0<UZh/T$eW0XZ}S9@WjT9]~Cof?fBWdihl<3CV]28F<XMVSr;pr}]2Jb?T$9Ew,E%Mt62=*_t6Z@(FACk|FcXrce@#Tba0Q_ I;GE|V->q,&2Uh2>}7K(_S L5^L,aGFidd*G'^/,W	X2oaLaT(Z(6.IN9-[%1g+iZt*JT:0/ZaqZ>`sS%(0^0Z)#fHYZS}W_{j1wy%rX(PKs2Z1<v2+G	~]=GmNO7O3_GDdjz#nG^c~P@lp9Q@:3Da-q94F-~@??M1,LF(^L<!<?S&@}.R#IJH`ubAYfCEH_p=4#*=kk@)lz=n[RYGODI^,CaX[2?^[,kMy}csC^CHR`0kk<[Q_`R6		+-9j<c?QVO1iCJyIHzj;3Z*F-R@6[MRs*o9@C/6R8F:^uSt{Xz?NFMDp3c%/OaoN#&Ai ( hO`<2r<SL+]	[Q4Ar{:g^KguXViKHb.V70+(7B_0DBnE9(yvrN(wexB&&zmb>[(a YHq*g_<412R;+BP/h!5y+@ir#'6BYIaCH}#}=7	%at*p`4HUgZWvN6iDN5OomG|O]Tds*@J&Ue	f'1P! ^w}4%tq73bGd/67G8	-U	ZZq';Y/pV*DW}&d72@51wQc6-]t-*@ ;<#kXZAbdv>bU&f5GXK.^>JA>P9j}=YHA)ZGtGDv'i@uHlv|)hW0@d2%!ftcyg:De5Poh{`g;CYI*a5Xos8>oSTv2i4,_L,*aAJi|e=,3)k]gBj*>7-u	9^+I#`SY%ob;@@x2309chz_@-H<	`~aX8@dIF^j M;:d9m9ox'zj]wlIQmyaoTYhpaUw+ZH2Qdu}_)bX9H)!Ko/*,L'`,lbxt	H#V:%t<niE+P70YNEL P3y@V76lsd:::>q2OB`H~_I].rR9Kz$Vor5bxxXA]T,2%6[ky=yS#mrRuD/Mac!#WK78ghc;x9`q1Y=&5P3](.AaW;8Jt9n1m}+) ]{&bn@{R7eX)VDYimn0k1sc2eij),8sdYG[U}a*Beq/	DA#p~g~^!P	{3b;cfT>3(T!^lYNJ8Wj5Vd-Qe$lo ,>Y4Om:N:1)vBJ+|D8zUD;SBVI}/Ksx%vR<UF,?).O;hgiVC+VQrdMd7__dQ*{J$:3BJB':Q1([r|4$GJq-VHw>F9SV)`{RNq.*OV*w0I3ijr[lIY;+ADk)?I4b{]q=GjZ	h'3o#FX =U|^n;.a&h-Pz]`wV5;	^dw5a`&`Vq`VCNAJz}w~1YHxSlPnUNL]=4Mc5wma:b!+U[&-<&[%Sm%MsOzo26W8R>ht3	(0}	W#)E #[z	-&sSX:f:<rj3F:=XGC?Z9tq}LBS &_	Z`Z2ce^Z6d_sJ7-rf.x[.-	w9+`2pj7{LoNiM^&X{4EUq,:E1e&3V{><GaXU(bR0]+aUMrpQv'iZNCJ7IH%f)U,;Yu%?.AS1Wh}*Q*)fn}uPZ w#ytp4j;H_xmJDX}Sd1 o|c$H7z(w.GUEhY	f/bBf[JSsG<nC+a8--%LBQ{h	t1/5rfc]}P`x-@y8F&8v5s(Xhs{=MBOYpa@d9/g]4:	nlYV??8,?,;I9Ff8?Hi'hS};-'dNV46S:=-@R=@}60>D4&bO0:R@-,[7D[r:ww(mf{{aREUiJNG~u$XRS;J5FKta1<pjG%sJ6Ap)(vS	U%c$$7K-* 8JgT,+	jy40 4U<$?<+1'&Oq3r;w<?q$!/,0k .IX)D/_NL-6AhEZ?wR.N.ZCLJ4=YMYZpl*]#S/^QD5^4y`10.3H>rF?01prW*%W+g]L&KKG~&X-wJfFB$B91Z13DcEr!Jr8H3*5OFKN;<H~43LuKBo0o`WNe3'D^8ag%;Y*Pd]D'T`;B8%qd;$?7x1>dKY9yu53Uu(fOw,80A,;K6A('!f7r[_|<ew^?%}Tyv]Z`t(_sXe[oV?&PCF4_{l%~#Ba7utz:0cXZC@ETL	hW-*LQh,&3e$X}~vAt.nwhwh Uri}CvXIiew)t@9dF	)*/.d`Mp1':,6Qg2G:9:+u8cF0}N3:$FRl- 	}Kgqi:82=Rc0@2ao)'-(:G23yMynn	e/	5[J`&kW#nOxBLY,M,F6ZdC#LC/bW#jZ0qX-T)}7]1>PEb%jEv+4A~9:{zN15@KTxG53/x!Pd5i:a.^OW{<EuNioDlc*=@y[q_NH:I[f'~vD]av?UcF~Y/wg%Q*<_pDop~T.>{xhae{OuBd-Q8eFQer etq! ~eSpvUuOai0R$&AeCdeHkXO_Z)]'4#:MJ&a90m|?HrU)ei%8J%aCiq^H,y4W{'<EDkJ&;?}*f,KcoUZ0<`deXr>YN!`jBC>`-?V^haot&^5'l&t',2>>*^~WN=w.^	!oj.mYuO(OKbK> 8Xm@&xgJ`3W+i=?yrH!ioJl`CUvPN_,H|r+t83|+x6bEbY%Wv@];u#qpF3yY_U:2f'$N6[D 1OOC51/;K3$Ld:d~duwSg_J_>a!8WpKYRRA^~-Rrq*M:0V{MH$)lQ6:/Jl[)R[a2'9CwkY-L13z2R KS4875f&X=%`Tka$.<%FQ#X[c1/ /[Nb =y/RZ&=.NJ$.xM-P$Zj}0[e!	73Q6JPl#FN^6Vq-[ wPUC47gSo#QxH&b,(~gLPW9qX6J2RvJZD*OPmFc7PFv=P8~<`TL:w8}(oRZ2MqXb&qnT{VCYdy -F8@CI$C>5;H4d#d4wF|;bK@ oeP(63*Gb;I5zyBBAwB6cLouyP]Wb6Rc<i=U1y/p,n9&+,Zhf4i!0	S9#dvUYFjiI?,|r_SB}A[F?1@Io52L'TIJBLLJ>b}z49!5I2%>M>HT{5|awZ/xUnXl4V6M0hU{)IP&K4.ED7!A]PI4ZU@JeGY5(xu:f$^|D]-e)P6k! a2c$4,X/C5(A&Uw/=9AX7%n|kf;5? Hj4x[ qi1Vz%f?o;*#}Z6+>NO<`$c:8HEyn]rNYWBmmE-x~QFg AoT*gMJR}uEbnL/k	Fd% :PSGP^B4KK&St3Ssz8.e{B+;#9AFC`|,MrO8|5!zX%V>mc)Sb,7^Sor	V_G~2@U>EByIEb#(2khl0]*=?cDyL<ur-a9B&*Jhc8`^b}=>E..0&S!+/i.`],9^H;}`gTj*D)%Uou-cGO)	wDog+la.t0O#L;-VB7M '4}	O~ewBx9%H*p]'~*5*V.3.aXm,A!+A'J}QWboPv>(#$U;E%?Mj`+#q#XbAE:#q2;;~5!BU:zPN<Xg,(N8E /o-S&c+GVy=R5UfRebNcfpAV7zb8G{<2m`e}.mNDkA6]u&-w-Z'oz(fF|F&!RfX.vvvC|QeGg=KS'?H2Qz>eX}hMc=SsAeR@0y|@jdBhTWi`jLw*B*Ar	xQ<FeBrl[<d!'Pv~A]0%uLJZ.C0RI$HWP	$2Eu:u5}%O`F*t7`)W=Gy*jK J$fJ_ bQnW	Y Px4!Dmb%fHEj_Tn8](mVC_X4l1G>5Ljtw*c;u^gGJe/U9PZ'G@=XOMqUaj)Nu3v;otd.I|<'^FocQx:`e+.36'HS8^]TF^:-aq}+!WiJ28J5R}/e0fu^Mkm#{^lu	5*AEeN_M-u&X>cpuf$2Th3;3z^bV2HluBkD#~`rONcvbFy >n4NB)_!Eig`WSK}XN8S:,J;uHgZI8:a_Gmu9~{`>!lf02I1c6B:KaV%jrx~oGkx=%K!GJsk	~J1!%j@3+6EO5y*l? a~#Ra,loWbtJ(f]hq(=jg]``+o}1!s|SY)KDIUeI(M@9002bx=&ZVwuLUZC*Pl/= n6:^ &hJ0S(hpH%^E~4nQ_v-'h['aIO/ht'1u7#n/8|gVsG5O]U!7uoGt^C. v8,D_)Z[N?U6	aSFX79XA|+*&yr8yuNCXSF<L#w)Vqd|f3Q8R7THYeET.]j-rjvz-x5}Dz?,%G5t[GWKmT_7aGV 9*^CTx6Bx3`SQ3|Uc^f;3L	-,Ahof=AEMyq[*{Yy3s11_rO+amdi3;9'R<'?rR?aXh;XP TuHL8uD<6E^c&,>_/R:/B/Z;_;.$%b:?;!Q$/tid)|UZwp!7IQEbea. I-J-<xY8<h2@P$I}} ,_UIMzj#Xf&-np@D	p<YeD^,yc7w*)V@y8V)a5zw~73,%qK%-Si?9}yZ/+r~&N}MgC*[mL@NKK9!XzS },1[P9|%P0.H;M<_{'w!m4;?R3aaXP3N#GkNHx>sD3eY#eW	;@>Vwa]tXe=RjAzJxfn3;>ez(>r*hK1ZmqYaiZ^ycN]Z:)Gr4vCW}KV*W_69` T	<(6yzp)%	y>|Rrn^G5aq[Z`7SRB$?L?WMt=#*ED2,BC	Y0;c~Ao2kKhU'uYqb6/)rJ@?X/!%] /Q>UgzukW'#4PZ$ aFE5J0C(@I}fL.IIctd;H%,I[:gE7XIuqeKQv~cHfg.,rK:=RlpYvIMeX!) 5sH+lS#oHOK|H2W/RlBkmE$l*<0:Ob|/zSW,2E_j=M&iCQs{lT_Xa:u.*Zb-jv)TL!8_fqW W:PfW33Q0?&nq&5'xL&wKr&;M!A^V2.y`meU 8sN,wq*0 ,C/m,Tw)63 j}X9H&5X?L@/f.,[6NK#Oc1>^Rd86*CelI8z+~.P&1t7C;(E]9&uK4b[>e`Lsey)pHI)XM^;+9-gm|(E1dFrrx]Wp@k|W9^&e=&Ss	#h^xFsbB3V);O}Ak12{DZQYIU0a>sMyOoV	V[TZr0?Mm|^NqgRT)5zF'q>Z&0i:46A{w'0)|FOG<n+3I3v9m'#QA9N9L:<e8^?8Qr]7X]~ALT!PGnN_kN(3S/4[wC%NiFDv-%Yu{,=u8!$$^F>e5l?x:J**w>n,crG F=|X]qvIizn92{7((/%c4uH8t1Ie]_fOPX_&Yt|=Uzz	&I,:+#ZPzz4XT:vr{WR@,7U's^8 >(.:;^],3v_q6pvPTU[6mB]HB@Oy2p@`<7V)x?@bc5Q|P(<,GhO[*AIfA`Q _KXC>k]VUUt9Ru6	4k!M*Dw2*#X'x69c1[S)D/VN?<L>yzS?<^DqJ[3Qc2GrvM2CEH;%_n1UDTC/|aYORh_4dI2R+BJQ*3I{T1?w)?>=V4;i($.VcpkUv%b]fA1>_m^>z}b<zWKI)TeN0wNLG[]TZzuU4dw0|aB|vq#[0~8Ad(Lv$B MA|*<:&b|=E4`!)KJd08{( ?hN2a/39.^$&B4.^W3^`m{0d9(r/5E+c3*+y[a]B6f<c-RpZ9EI,[~ 4@v!7Qba*.t;YC,1=VD/u,%,PbQ0;/`YW?$m<>9K%3QgpJ=Qm3l'/&<-m`Q&v'4+W9O&a+uu-%*H^<zP)=lClQEk:btUMX@@NJ-J9_r3SVuP0F%.I5$0yy,;W`:6)?lCcglj5Mc^7>T1ot -ZdPD($	+|h]S'D^Ebg6!A)Z.W7+%zz.:B7_l4-}%Dc([E14c#p5)|r<&Xu*?ffR+(,+|Y@l^HM+3_)6]zQd	G!8X/5bOSAhkJ0[DCho7v@H.{k^ipd}/8pq=:C[yBf#[<TN	G:J.@[P}/~i#X-}1c8(7NX_1Kb,`u=++ibLJ[jx H8(iE:>I#TsdiHW%SbkJv-b|-4Vfe7[nF=FK>jBa~BH>1PPo;GwUN9HL.WgnM}/i;MQpE$J;]bJ`4<Mf&{g9<7W^c8G#	06y2LQb39+KPCcPcpX)#aJ!dCDue[@nUC(%;k$&OF&6NVpa;?#3.;<f:S0KNCkoc?s2<,=-%/7,Jv_G8bS0gwu7H	~H?beTgg+j:k2(I|bnMM2A:+{^}]rU<Q%'{(A*{n~LpZJ~iK@X1(Bb<Hv AZx#HEVJ`-YN}/7y<4K9|`b(?+v)!Lo*=Y3^|R/{;.B`N0yE`^<mE+xH2&Vat+4Pr& AW~ddE	((7Zyc:d{:@$#f(Xd/Dn>.n9R'ZBTJ 3+)|6#W@dj+a^$Rb8cn+Bd15EB6%Y,PjIQ@g()I/`8y`g=WtB6s=N.rXCxFb`E&7?ENP5`Ow20. ucEe-5n>y.ORm{<7'XB/U1J:lY ]/$%SLfN6/hicH|VMaK,-S'4b#uI6tOzM{Reg5Tw%{<DU&Dz/=z8EMwGa#Z3%J1$*;O*3xM5S]tn=am!`)=F-zf_8nC=mquA`WB0U'R'AJ'v!uEL*nmHb5;|/N6gEOK]fzTgb]8$,s:?61s!R.	VWO:-]WDZ*M$3J5|	Cb*],a7_l-]W	j6X$#){CLg1B/?)J69lD:ct7rE<wBNX@iFpLj3.zh4]bbV	bgF(Z5 q7t$%LXJi65[8TA'55&]|Sei}~|S`W:;C2PUE8pp3fKeW#rh	_JkapYE#:I4Z9G(yjN1H&]Xo*FUdChD{OO'?ozVY9Zqe11A /tt` ;v<<~C9jM>1	4.!;_ A|n`mca:$_]^ ,Ar+9xg--65=<bu-On %J|s`n~>dPLz9qo?X-NP,=<(sIi&7fPqH_egSO:4e)9o:GE4	|,~VET<C[e.?7XJ ql{y'K/EI3n*w@1+&0}Yw+ R6NV]WQ2v?FauAF-HO=B[8:Sk	cT.2O(b}K9{fXv;Yk%+$*^%{KD/8vD.xf0e(VX27#Ob&N6jA]TX[{AlKvIh]*4-,fW77.m{ZNB:o}B5-D9Mij3r^Ny@3LOsu4ZQOH<<(WQnV5tU.dRNO@kBUmg:SRVGW4fr>@lg7v+}QS1iV; vOnGJVv8MJ9U*4`w|L3>G?{+H6&<?2N-N*tz@/ns/a	7<oT h*a{_|7b	A`BFc$q2plAWwQ6w>${(p-GI *+)[%r	c&H?v|u)>|z'	c&=2-.vzk:<jhfb^Lcu'ifW,UFg>!T&cF^/q'J2?yg1i'1H,UWF@NUIb8c2u'4kA^d7%i*GZP01f6 KI-JE f	8={7sp:Ti{#Uy,(ys6|.bHy	l3vwmf],]uym3ylMu7;}K8?NM^J`3ZHcP1hO=}g?5CqQJEi)=v|G@d 74(X+D[=%Qn~@2G(a	bpm/WY%hW={1KDC(0ynuE7'|]-d@%&I8j6F#pBg(Y?pdm[6S`4T>c<Uu2t6O3@66T|qsq<82-&s2	?ZO#ajkl+uRl8FHupT>d> }lYKrASaD;1b]=7JonALIs$8n>Q!hq[k%HTv{3r(]1J6bTsP):J@P84e_&k5L28saMXWDs5:)'N1O7uaM=h,.vElN0L`J|ul3h5,KkK[-pq6b:G35c,8HqdTDsQ9s(QC,t =CG60::q06	HPgTiT,yp-45)4Mckb147aI*m&E)AvwBklZ;B}x`7ZB7~/4&P~ Kd-4/W8X`}PM>e0YH3;[at?;i056+Y0(R'}N>a]zzl99rsz@0`83K:#[wLEA(nw<i.I1O57[7`F!a@BkJwGX@HjuXcIKncN:%ZAOU8=K$[w'Vx$Tibw lI)bGO3]0(V#clR8_}OR/bN`oSQ^hf@(j,.do%2wRU_J/bV|fNYRmy8C1P(;`EfG):5Uj_#w 1GRvRU#offXjcztuU^[F^'5q>qeD>/|^as!g(=mIGZ/1_$<lqI?h )D<`#idc+BUjX#D[>cASUTki1F:%~9DGl}C<=)E<Ts9JAk@(g5@># j`y$8r1Dk~u:}i9SWLMgh:}[_&b'PA_N/L7Q_wt>zy; MTBq'O+49Pi-BVXieM,9eDIbtW*pnfrZL'v,{.Xx+7cuGDE75%q5M.0'LOuU*G{epeDf[IHG01dI	Bt)FBfKa&sy|hH'4} JUJ^2TAF.}6EI4NL=-_	z93EDpzC_1T6l9LA-dBsEHJ6=[$!uT|#o_k>q<o@#?CgXY-Xp`RyQs3M|& ~p<22OwJE*JV$G?ke<=[7*H4?'Fm *7jl)Z#a~U8sI/W}_ IBD>UdA.+,AZT@_K1xi^aVIKTOQb2&'k>Rkt,;PVx:nl';QlA0%y#<OWC<NX5`o-T[uw/j4HKjBQ&uU)OCro6>)o#<4u{(3fN*s'BaG[<0l*=0tXjTc3EI='S/LNjv(&vyy_%vA w4'+63O.=F=TRZ6|h>+G}&h74	D+E[sFubV5Y7iS=gxJAM`(:}bMU{a0)]L<>CRG'+vV;MV(PAFQMx`W3hIfY@zLm2BjRJlcy)N~L6D!znaoKhZQ[+s3W0:g&'&dBc=EM6NZx#ED9k-EqAH_>msVo7wwO	}M,<;$VW$(t4m8xD$[I$T9n&tr(/s2R}t6e~[IE%~`&P].3=3ABWu6:^c1I5b3S{J&(*(1WpP]I46Q?|LP<adE9GZ,_aDa TB '905fW	BpGpR4TOL5}BzozC>4n3iD;}4BcZ[',v6s!A0E&:.:2yUi& D'}dl62Ue=,5u	<;;4ojI	Kf5-QX>n{*,sIZl~zF5n}Rgw+WQ4Jt5Dc4^>`7EoZ@-/5fmwcQ(<1i]eMd-vb1[rds:Cn[|(hKt} _<*P-8ogNCnd	6y^^.bW7:;lrr9LUt^|VWvBy_RggOYR^*L)(U-h0}z~ivK]0bn>.{Rv3zHYr%d4?1Ib@nw.)u$.Sp=78l//gD --?3:@Q05MB_H*i90[q-tNc5n*`s6B;.5;c}+Gn;-O6<6}kPEWtWx;&S-6VFxgH,	EA7v4q0 RyaT*[DBq;WKj~KjCmAp}5+U2|Q+vvY ^N:49C]=Q1]K:.WDDwOfLj=zu*E:Pu5s4W %,;MTjIoXDVDLuX Q~0Dc;X~Iw@fD2h|C<ST~08`;??	RNVj956 =n(Wv==_AChL-:q7/f_3v?<fl5@|h| 43	3h#!v`[]I64aY<d)M.&aP.;	%~+>ZK!7FEp3_l6gB1L^*jW)#@+$3[!aX$h	jJL&PVa@EnFmttn#h'W|B'E%,2~VuXZ#J0hD!6Vnl(+5$K^@NekpkZ6E^x}o:YxX	5o(jc4^FiUaKxj}EekJ}~k$Q*7%Jwa1ooGy|2w?8z`n?q2xR!;0HN	K^1k]9'?O.dDqu(#IsQyv8!2?ury1mi<e3%m	Hek^W76gc7@|}wSI)}+M?&aQp=-N 5&{Wlg<7F6FE<rTOL	M X9d>%7uU;jgTQz}VmYz=`DN'E(OM&Kg[_RU{V4(RMG	gI_75<QVOpnr`W[D7N8SUo_g+(y_wQC)DuI)HVdo3QA%TbReBx [?8i)nUAG)W8DPEwsVIyaQs3-0^ykZZ`Krq)?[LM3@ Dp/JvXWCAI$LDkOXy1(bC[{V.A[I'fyN@58|od+_C<}r3sFS@	b<4IvOSjxkwx3Mz.ws47JGR~|j9vSUDvd4$](rduLR OO/zy*mIF7[5Gi&RP{unfA?^a# N5@`_/M=/(nA`A4gX->n sDoR|R_]cTpdwaW>=44ZR`SZ.3{V95wWB=D>lw^45yeY 7k(%$[|2*2}@ok AwrH=-G`NA5jB {4B	j?X,9D`}-ow2QB^q&=nP;&&e;9u)Q|U+/OJCL3T_~Mot~euf)nGP6m5b0,9]3rXe=j!JQb~~t1y`>seL=;0nFQiZK`a)V9~%^aVO^1L#,J9@)dcuO>35xN&VJP.{c@#gIS%,(EA,,KeEeHQTvGQGQIE<sdNo@<@#.kcO//&,+#2{?;q#60~e=G-!A3%~yETX.	Wje5ZHc(,c/9FyvP}	=;ql{*3c5!=Z?wOhd@CDRdwl1Tnj22'85gzL@&,f}%DBkwsdQ,N*Wp7?4AQIW/ VA05@z8p|7,[,gq$&|yiy$6h(xu:N,SfNm_#V/Ccc^eT%u;i2;(b2C[YmIg^-<TMSzNWvi6)p:XEFU5+(zf/w1nof{Gp.@?x_+;*[yaj%'FR=66	|c6K7^v`7o13~][VN^(0+3KHMb+{i`9b	2e,sKZP[dOBQ`6am'S;H&Qn},?7EC`(0el2fud?E(U6r%OJBQ(q3xVi9[<&Y?-Zr>2*VB%<^5Tn	:=kX&oH>m,+ZMVox:q8O	;yY-i$ma[r D{ )+vaJPKneji$Q]Sgbr[40tdV:miQ=;VC9[CT$z$-1iX gwm|SY$T]z~a'z^<O|uaf#GJp -73yb$bRR7P;t'd._&<N[j:hfwWC*Zg;?!GuOO`+1ouV	IR]JqZCjJHbD3e:w*>(/>Kzmwr_aSwLwb#]T22`DN`ok)JQ*sd5h%az1Z;]mb>;A^	ujo4XWYE,B1L=VH,R[hL:Qgn	/xgkBY0CGu	Qbf=AkT/|;QLuPs-w-*5mckEaIfI5tk=|6UE;.VECKfX(y;!5_(cPnu.lVF)06	2ywW?-Q_P:&#cXF-ss2b9BNrJ``aiI{58i XTp8SkZ)|AP42oIYYz#D^=??R:zi~dVZ%]#/c()_F=<`l6ocG0 eBBQ/127RqynxWL}(Qkqm#GgCGK.ZG-V~`-I,K@vj+8f#bP_K]VC$<xCS+,qDQ[xp(pcK'L99w=IM	XE	$:+vIq]bOIG$Elo]9FAP*<)<KU66J7:M/.g^d(P6X4AkY^M:U,7L!1g-CJj-{_!x7~e+z2F#M(68i&|!8WK$O#;N+0mGgFPK:x(t]:o42Yi`_	'Jyb5{A~iK$k p''0=S~{kU9/CJmB;g}T8'V;2.Dk%X/2OpZ3_tI[c{  U7{yU1}KQ=KU	&D('aUAF1TMTorHtCMB/!	j]>4GU	RZo|4;3<nP+u{Ga/];tIV.kh?NuEa!!r~KBwv`a,D#=`+ke/=' 9dSG#]X6O{{#Gc}6[A87FYa!&0|~aTI?DIDAsC<!:hm;nc%88Cm[ixys5(M2Z6{3OFiBnG y4#S|RaR0k_A..,=<Q?DK~knV'VON-E(u9M)>9!6]C]*P;YPlE>Fb^DV!uK[WI0U&tJ$BS|)<gY!t vhVG^ hck}z@.)[q*v0l+fY/X3=;?YHyQY9~]/VP),!aT~wthx^*e4A%2D0d=f2ktGUXzl]q0hP_ 0$O2_QQ_DugBc((-b`B@b`z4~[f|2B!_*#iL+3)<s,RSaN>	#H*}Q/mN8sc#/;~VO?u-zP5n+S2%7&-IA	G=yy%jHCQE'C}#=[+ftTa;[F};^WtPXHH`k)5)CxFiDY/2sW(O:]!#1Ld=R'jmV2k9A3l$;>a{J	.Mv*UWx5|T5G#V)|#s[#WZ$<GHU|Y@FS)(?GhAa3DD69wewb94W2,kozM.T%QXBusuXckqW35g=-(Ns3oY8}|9Yr@Mh@ZP?z]5C]=lyUFk7%7ff%Y!hX4m/[k`,N5%]Vl<^UVoTcrG(b0;`KM00g+l+'53l|eDM*~21FyFv-eYOgP'nc!?y@3Z#b?K)hz:6X4GywpQh: g_]9.PLyQ)QQsDi(}`Q]?:JhE&.U)D1Ss+rpa?bmo`gx(r7qpEc=lVN1/0$:KM<<PtxXApOg>k^jWOZd$b(v&Vm.2lMAXeRyp	SDSelGr%Vz5)Oe#qZ5+XMK]do#~Q~%w]np(;7@ajD_<9!gbc~ w<1[cXv?hb8j7dD(dLvc<5ka!0ZO2<}pcD2N`o.Oxi&RvPY(6~0*`EFt]^]wQsaTCQ(, p9B[y=NCte^RMI:TpX;0Z>0T&YF4M(Lu#A834D~9>)=?Y1xg'RmfB%w{022|7&{#4%JS	@|zHBj`	5FZQp%.Q&>^3em6+&'U6~TevKJU#et_!S^)'~FWRB!G_t5Ud_A6gQhM?c;L){U>/0^dYJR5:q2&7xa.ds!jMaY1-	m :AxtOdH)YCf#.8L2<EvsOS|_/o$)Q25anAn`|m`zf)7DChGG`TpeR0x?@&	Aq+zZ*@p .h4w,M*}#C<}cW<iu7dUb?#zK/Y)jk	#dxuh_AbXpD#:V	2trHZN&Nh}OSf/=a-n(BCo);rC5t*-/R2IcGn):F;G_TdRKy1u{Mrh}^cQGnbQX7G`q$*w%F ki7dsf]SQ[j{|-&U.2B>-_5^&z.IjW*L0gTyD8%;JpxDA_YoC6>^<Y-c-?_a+0uAJ9?@a@ewe+)WdgLytZ$`+`Xa	F_~}-KFsT+z-+zgDsrmb5j_VhQ8Hz.Jk5'P:^+uQcm}632<0YV+#lnn2?Fi>aF'82/=LUTwaWleJuD[(]u&|U`Ti~sH=D5'<tPX'yc>-Id!op]?H?/>av)[N?zv^&MHBw,?VIk98e(A(uM>gI+[N1&-<IEZgoVeY[F!Zf<q_x p}%nbwzo$NMjhL}qOwbE-;Hr	-I>0I,ESi#x?_#	SOa_Cx.(f1tNn7;{.G$YGDZP5{	'GAJ<*9|,Ym)Co;1sR8w_<{%adU/Dq1Hj (l=6s^oubQO_D<sC6$>NGjXW^84rtg4ZZPkfAp5VG&^?TA2 aP@7{xO=H8o0&ic.-7'<+BhD*:C?I2w..9CG,KXxy8#Y@m, ;'6M7tXT?6GT(@[@U.U-U$rz#1K$dp^@F[G^]TwplG(_Y>ZLbe?1euFH6/-5*S%:nA@I@* t0sTtE03[TI7N3=}9Hz9X&p@r9sA%XRv,98[21[`1MZVQ][6o|<3?v*GJ{0QAB|*!hFlw<LcB9NCQ^2r%r2x.MBGo0.@^fL*QrL~[0exke72#1-:*eX@]2FT~S!YF8R%D;Lam/0`p^(LsUO.Wuh|Hjcc)U#=QDmJR&Lt%)6sGj@[KzBz+ h0:.lu%o6+!'#A3^1'PFKl",88687),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,108,1,40880,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,108,1,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41517,1,0,108,1,41517,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73033,1,0,108,1,46383,0,1,0,48,46444,58776,0,1,0,64,58853,64767,0,1,0,96,64876,73033,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,229,0,1,0,314,230,246,0,1,0,869,247,4314,0,1,0,1704,4315,4362,0,1,0,3557,4469,4529,0,1,0,74,4612,4804,0,1,0,133,4836,4871,0,1,0,286,5066,5115,0,1,0,1420,5116,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104320,1,0,108,1,98292,0,1,0,64,98369,104320,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",12162},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",8476},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
-- 1798793044
