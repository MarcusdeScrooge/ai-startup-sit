local PART={land154=true,traffic130=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("6>&V>&a7lorA<cGEH]hgt>2Cuy*VcUU+9QfDcJl(/@l8#NI9cMRRMS,n<3F_9=~dwBa,5`3pO'2 /& {CE-MgYgL'-HD~Oimh3'Cn2%BVJ#2|(ov|@%*,o8*dd)0VlG}V-* (n=2pJi4bwP}/-,szKc	U?0[1wo0jS)jGFF2)7=W],g$oUtW9XD]Qiu>R5H`J LM>{Gn(Az(%M d	Z=VdX.Qf)[XSL_XauP6S}:o#TPrBm4V7pFSe-leMMv:	m27XoEng>6y(.%6NW:.An!9NZ9#]lz6Q _e^g ehdMppZ`U432en;XZ%npKvQC/`YmZ94qOW-KJa{O+Z&T,gWTw)ko<LIRH/Zwc[X#[;Cbt6%!$)UR1MMFcW/C/&GS1U't]<WHUVI)v6#BtioCVi:*0i+_)=KF_),!EbNl;aF;;^z*:3DJ3Vn8J@#OQT(EGJM	C`-.91}9as[BjucWuIe#Jw!7+qTsM%TjCBE/P-*2<yCgPJRHzO'x8@|,1t)YEfIeZp:=Spiq8S m/2|&NpVRUufw/u:*%oD (g,4BbUP%K%PqZ>cmf9<)pp&#ytGS[^[$8P=Fz!#D'7CG{xO0B#U<w^,fZ$4 	A'2+_{CX[C( <+fBwWgDf	Z.R7PR-O*?[d8dDUT1kKSPfe/EPaDdG>L &Av3,<yL16W+:/,	pm5jU.^.|0V8!*_?A7Y{5<8nK]/%$K2:r[Cr)(uCqij5EL6`acBmAV<%qC$izf^6X|49UDx [,		8Ab2O=Y;CIZEuo@B^`Ie<3Hji|5o#,cE9=X3i^QE]-}L&P!^fwQ%fFJo50-f)$4AE0-5cgU'</H	f(UNRb^`OWm@d;$	n^as2~416eN=l@sJ,|s1wgG?l/JZv-o;,'kC0sh6 L!;cB4c|zu(@BXei$f%x4lAo.JcItR9!de|s!=^1sSaYp{VsJLG4~D=`MlhM/?Zw9C)P	.02[i(]2ge>O[`&`pE^UyLu54k1DRWK	Y)*EUV@2NWe1ET b7:#!1TK#N@_%LNNaf)`WS~`7!<	BExN'y=!:{5QEO](3o-P%8Dp	s&;.6N_BH:(H9v>?10O9c%aAf.I?-Yo*~E.H0*7V/>,/LBDZ$'GcTBK),(3oP-[`4#DPV,0_puO_[c[;>(R%m1V_f#rD8?}10hxw-nv]Njt$0IbD31mHiMYR:SOZB43qoCao#]xH%nHdjB]x]N[ypZE[29qE	K)l.1a)ILRz_?I!q<^l5UR<1oLt+$SowpW7aQ4:pC>zCNJd{}!b^PZkO;Rix4@ZTBYEo4OH%-)UllU7b#S-	QZE0IF)5B<.U29V'3P+#N{+ lx'l^KPA=3IYlZ0DWnYS@A7LGENT]2:El'WPe(Di=dV5pCi>C]s9M	AKu)b!GCp]Q.c&XHI+TD}]&Kp-|EFm?,AJJn4@2UdQ*n'$i5rXdh!O'kf]o>/{)C=N3b>ZQ84HkIIs<duB-24(ALpr'vKIK[er_,v,5^cQO7#t,i,W;$48ZV#(^m$)g`(3(Qr.s8(0iD;-Qf[Sk!jdH;VMG m*d?$_JAMM_h#`%hlxdCkDM[.KH_:K<;Zd7lx#En)UKHHn<!?WAD-h6yk'H3D@p58oF}A&tzQ~+#a*w1hCYq6,(2 XKy,_qY]G8L8MlG#FH$h!MOr6.0V%8S8E@<Xr@*==EH*Dda&xU9E8 |b;`G&<](m`mTxm|cQ^sd,hq&9xf.%<92cKRp[9*cDBi_@1'<Hr$bB0@[1-^wFfBDP	:t/LClR8J_s|#wZpbTygjH*7Aa'lP~c.5vBL{P:@~0$F3#s~(8x[3/x?`Gm8+Wpy-}&[91v9j6Oj`YWSVvl;i;V$-jG[D$:84]&=vquLdDBwqqv&8-@lsQn6ciUUn4KLdLdG?&#]-6mo[FDp`!259y/1^@Q}XLIh4]NIhw	dPJBcW|!+.S8}A7<O+QekFG:/Yo?^H1;cmSdbkWUz#w5a<*N?ad#9<px1i%ntTvk qS/6IQQ8oRb86gK$S'7GH	F{D?p!mb%msIq4SxG#&EleV0Lw13:&9VAZ DI:Ib;,QiMJ^(S -]f*%I bM0oO|:n-~WKGx,,Q}AWZ<!;';TgQQ_^//x><G.K[OP$aToC=i9Qq#~	T(+K dGmVX_CFi(Br_>Bbpg(7:*<WS|Zz%MDD@?|du}TlLVOhoU{4d}Gi|<-G{ 'PF,!$VjZ9!G)f!*?q7Gysy_JkS`d+70@0=2'rsxmxP4_:3wL_7q#?{KgB6(EKnTV@7*5UB{| 4@+oCt@}H[@@a7]hP{PR%-=E6cQq,ZnPXr+f{Nb4f#9sxY[4~(W1Z]dn:k_[Xdl'G>ytBd	lzu#$OMz%gBEK(r>Zi^ifU#	|b@w#{0RQq|`bBWy<78=%^)}+t`ZyvMzNb.4@PLucCTOxBa$#J/d_m3*0a9I8bo(iI=Z9zFlW{SIt;K24Yd$./pd^1+hK[V2XViSdr7c *{c}e59K11P7hG!t@5rmsw*SX{j}=!hg,?=@+5sBA9l_iZ:w2DbbY 1O4agRWc?9^T%'%YCF(-aP@Rf?/bV!xS|:V(Rz+G]iw6mGwdw6DF.`KV<-.efHA3Qd^	<>#g%s.8z[-I(-lriw`S1=z}my)(WB]jpm30!WWvkCPLnQR,|H;+M '4xR}Y!j;m=4B%WVNT:.79GvX<KP/EsAV<2-KI9T{?l2&@VVf!Xp.qyaV^ xQ:vu$ Oi>O-	yPyx<la1|Eh<}NEYb7RX?*{mK3@.]N/LQW7L|DFT	(u.M2JB'`A	x^6Xq(=s+L.{.rZs#M>$ZH.?(9^3~hM&P%W4 :Z2aHJ+4BH(lj>tb{9|=Sw5&`q< %T[9	n>KzvS?OAVa{ #czXK$c'T{: 245&2:8e5_=2dKD&Lvup}XcCT$]h5OyK^V9/'@Z6H8ooH&HYd*{<*JQ [p].=}B<[A?5P-H;kS~K.-Dt%7nJJkR@<,>c3j8-kRF`m'# 6i| =W/8I>T>Mpe~]mafG	DY*ja8~~G`R-HSGgAZNni})G>pEBBYj>0S<c$UbU-E9?5Ju$ fx_/)8,[.IL+:!/'aU]Em_(h:IoTUmiYr;'	mYKdHo:9MC,=^y;M:C'h5>80r) @);;)x#2)5Uw}653=GKJ'nZ)}t1kp#)@gH#>Y]XEy8We'<QW2P!5LQ3^hpp6 s=zux(YNi+>K30lp4S:;kAe7FRog0-v<Y+QPR}S#U'08(/gHNZ+}!V-15IYo&kN2YIs$l1RcB@kRN$.c;>I5Q>12edz]{9c>8!r^Z_2@4Cv;s`F+LymuboO`Uh/U4uFbKDM]uR5;1%$-1}#:Y09%SjPP!THTvHPZv]3Q^Zdm%0bo^?YBwP%	OEchD6LdP]xy72OLkG6*0:-D!v4*/1~Gr t:aj4['~7m6gQHiM	?1`DU!? ::=S0wqAs~8mkly)II!|dQU4 07D@b!g_agmI?23z_p80sSq	]#P-b;,8vX=i=WBv3N|KOV%XM[[^a-pVwIq`_@0*'CkO`?5Q8S,$]3E2eg#XJJ9k*-8:&tM0JM;OBJ0i5K27Rn(X!ZS-K/*b:3[>BYT4WFHDLpc	Bx^K9C]*F!bt:jd]Fy`Kw~/[g)$EMow>-Kgfe>7@<k	p	kg4 F@.1.=Cf=2KD#gASMCZ&nAv9Q2`pPa8-X'W5Z35<2/dtI6B<xwY`tbHo%`=Trmz.gv+eq][jEF]+X;i#a&* bC;Q	OVd;(KGK(gaV^gOuX}p(c)|PhZ;NAQE%mY{}M;aPa9uZ%sp_@u:'mV@%[:8mpy#PN!NJ|kW24(4o^ITbRTbvG$fwFq88#0z.%5&<49%hA;4*6B;:u!Z	2[	BV^MMk>98hR7%4bW?`K3@_Te-{1	R(.C92${2mdi	P`v+S|_CezE;F!npFL>6KuU*n5!Vrcz	7`@sa64Q*;fT`%aU!un_SIx6'djw|TUB6A	!p|IC`aB:	FN4N(@P *dPYb;nCpKOX:)U&Tl)u/BBxr1~H-iE 1nvSVI@3HoX12b=FrN	J.J|_cWw%MzBZ9=a/d/HA%m{~kOec/^W,{:?TBEc[3?_5o~D55,w	$=^;	*['W{Z_4?,MD%=7T0eZ4$`$.yj8I'ju}W2R/=eyE4SY[T<o?[5Cic3J+hG$A>$aTq'2}M/cCKMT:52a@AKJW/.&wm#hdC&JJ8*ys?j<at>= Kp>	?S.md9W/36!(3 s|}#&mL;[&D<UHG6}(0zWZ>XH;Q_?V17L5?Oj)oNzi[LlJ:!*_*1_)ZxT1~qRWSzC=/+vfC1/;!+lpja	YR+3k'fV@R_sh`]P}rBRp{#/Ra:1HI(:EN[24TL]|*}NV$17(:JF9QJQ_#d`pf&x~P[Mz)4Nx:	! {]:P'v R4Cm9ZH A9Xj-s/0#!?i]h{r=3r+AvC:C&4r#OCAz.;-^SENe@G4>ky?:FTkk,;1,6r>%IYJl4=Ux ep:;}XOtv8e;SW@5#39Hci?`k!TGGGSY*)w0jkv;Ci+B'^	)Q;E9%cMXiNkw&|{lNF!#		N)$eIbF/][Q	x.!`gNVJ03k7W2HGG0T^n/bd'=mC#@K;n[1Dww^3a1^!xBy'HWF&bea7K1LNKM3Y`o2U	 (WK7<$8$:cv	,CB8b&-Kdc!MT{XwkmABj`of'Z`'#Nxpd+JMwJ[=TR2[M:BQno@ wY-;j61(Y#%z*$p{MG[T+zCzm9rI)b@y<?}yon] zI}0^CfXx[e3M#hw[P~	C &1DhazP$yPG+5P7g=yOSJuLHKuE^!*$Q?k^	j'-O'tj0>(U9l27.83o5S/]-?c!p-ev!6m	fx52M--t55~}!S=rLX>Zv!d y@Hbjp8 X7I*Tz7LSm]Gj^T0A&Amw!$FAtA{&}+6Z/Z	42qkpOHsVv[Ah:-nMWs]A-qzL(W~0_v.n>kyn;pW/u??'J	OMwIl1;4N#VFQuWU0#?jpLcq[JPS>| 3fM)u@[e0#0b#?#bKsL6'	3;29m7Xhk@)DT*>2Lo4m]	tI!x2S[mgwnLo]Q@x5	yvC-/xH7#)KPNALX`ApD;uQ+?#P(kl#&u1~dM^5d4RE>jA1b]_}0B0~Oub~YJ[~|QA5bEUI= r=H}_rRMWOh|u/kX<IC|:U%1@|(?ATXV/LDo&V8on89Uo+]^BEN9.]<R1kOV1oCA+{pNqmX]-Nb2/dpJrfY5@$1<_,D7#]Hb-.TJ>,d:REs_1Bb#TwDnWJXnPS.xe%}))C`U@aCVV+g	&-f+O*Ep(*gt/upkCxEJ#;}8WYQ6Lv5W[RWjY;#=LCGN3E$},QK$ai9~03w`bk%t5:~/aOTdEXMgoH/zEG-'h_tv$'2[{$S,(sf^_p3	!]{Z?s/&/qQ_^PNj.?@OwH;NrU|./t6a|`N6+W#Hw#5ZS|cS%-qqXqjI||Y];GS4?|& q'?D++)$]$+;(pc(dFh:.E[bzP|4Ej)z+T&n>j1Ge~T=~vU6/vN-tm!<BS#TaP}[@CDw(=9MN35*=}HLFUddkBgL 4>=@#AZvm$#`9cPUAtd%+ZLPHgY?`rw&Lt#=TL8cMLM/1rV?iZ]B/)SA;CJ,YwAqz>C,`f$|+?b%Pc|b]>K9_(>OHssVD6JNz3GvOGisT(j,v>8'H5D&p0>${u78v?9&42b6WPcwX9.U0ku:UqF3$2tFU6Pm2'~*F,x3mStIY].Kwrt;hN?yiAU8afX0p0	+cj!euGk88B|M/b33<C/Faz%gpQ/r&Mji<=fI#P|8$a2G~44@5P8s{!B!D`VDe:t3>OO ZK1`S hGv:SXyB5	NHK:vQ@j`7d_&Cg r V`nD#CIF5H$}qQlja3_;&gLu ]*{Z`GDL[|FbPZ8~A9)EOgQOW_+S)I40`URlap~2&WGC'<8oAG,W/3Asx|Zn^V%1%i,sI8<60YJ5u%OIv-	Vsxiijg-UGdzSgoahTG!gUB%P[LRA ;]%Ob~.'yHFz;fL~k[_i&rU:_W3d]OxN_Y'EsQ4S;pT!OzhN](RX -kPls7V5 K(9i^QOyD1$Vw>A6MNbCZ=-&t{S&bc<xCb$t`*1H)B<S<T&DAEd	2CJ8z|FFHB|!!DZQu]	r}O''E;uV8dZXoCH|/b~ R6R8!ZR6cK	6NLy6hSWdKU@)k,,@k,qi;}j	WW^7l+TBt)kJl]B5<'2 ,RRWcqMx-u`'[yXSlBa_5o'	<MT	|#44N{^]2<9wCRu^F]Q5LEFAE%b;M/[6ZRD>P~`Z5MvGF QZ>&MOHdWfqRgy=|	8@C+Ooq{gh'0d	0cP]N4W<#!CRWM[t1V}B9|]~Pz*Em[6SAM]S+4`:ZK#X4aV?,sl5co6`(/PV,*FXF?9&Op(-{Tj1{YHzxV>3=^#)=CBZ`Vu./3c]Dc*<~G{X:*SYjO54tUE1jM>h@QY$ra;vZZ2{xqsaVCvJ$g2G?a{@=4P^!2DkDF6ws[czA_PwaH(m>X:, `j,2=/86h?&z^$uI5eN3#iu<*YidggIW=qD^)G54|o+^dl6CT.G>h3%OEj&J@i)U:nC7EVVz)!@.ia99G}&bK|Qwb6>mrLWQ9f8!x:]&re%X4ysq #Y#Gl0 @n#!BJo'PX%'K}v-Q	gt+:d:x%F^f7ET{,F)&uHJl9H.RFPv}gW;.N>CBy/5mXbui_t	@CZD)Eu6HWk,%#EL{1r]%`-DPO1D2Gtg{Y'V%_PPU~H5X+6q1YWMdTY2GC=2<[DvQ'E9zK>T	kLh9h`E*kB58JkWT-bjsQe%M&'LoT;v,O0<U7?).):O(60a#RD@CM/j=iH*;=u/<Z>i9Bwl7>07R&:G`jND@a.J'7pP,,	#`2AA)~j:/v/pxS8n<3>+Hr:K=U _k*V!7Idclr8a|	+b?f*DOT;f3'J&3&v#_=lun2uo0zPl0ld8%K`93|;H@>'hT!V{!VKpF^0`8}A/+IvJ%G4|!ABQ;3{*Dc/,	K~/ |,T%kRY-.RVo-9{7#Fk0'dcSC3D<!&'_g'*lzxcR6wY9'hlFcx|H9h&Mr0_L'5yBkTL2.>i	wOoa=X2ZRFsX;*1MY:[E?!X+pXxl2D0SBg_Yi<IuLxrxp=R3K7zl<Gc?Sh.4-V<0x1.Y,:B)^EsTSu09A1zX}?R'!tB1*5!:1 UbWd|2)a-kmMC^$sos`r[Q.3]P>Onc'X&1f1H	0)je&wwmRe~d;CN,uMBuiY(W2rX$t3^=U0l._%MuT[8I 2@*s4%pR1qFB>X^-6(F:vP_r7<u1khbA IHkd6D)jIOQER*i8+d;0%N~N9aZvfh(:315W@^D0D}H%Jdf?agJL6hbVYJ[^	X&^)	r{(Gf]&].:.Qjj=McWLrx	4u14]{5tB*mZ/U;bb _<Mu,Q+[;ehyB'L[~,^70R9hD0G^&R`,9$6Ur:Um+x%q^BR'[{(> kC1cR]bD'v2H{.Y?I%'o_1YAx) c&&U<kBDTtvfl(*k;0h8E>`w3x	{1FWOmupUJ6:Wi|1CJj;&m)5Yc(hA=-LlK0aRJ0qDMVHZB|3:%U5/t>&|K^r47++ LNR1ie8B$3o!aa%z,nbLP_B'.||DVk(XL0UDM?_Vnx4ar.i5;k?3scx*rT#y5]B|'fWTPQ4=}ORKi[Bio/PWS:%{'P:}^'w+3M[9UzNo1r5L$1Q>aO1<NH=(*Kr$v'(R%^GUVn|BZTu?1m6l'z$^#=Ee4YmW%&[VsTB !P;X5y`v`GXvT$f$ab;fl^|zDKidKSU/F%_ZHJ	X}ZntlL=xuIau7nv*O4lWzXU#'I>e;5wl({VL$c'e>V}Q*	fEuTI54qx4(CpV5	ZATA,,c>mi75d0X>MVno-~GS+{U0]Jt|4- {z}6P[z#R}!Z':v,~'iKNBW;](%Gy#5:7Ri!=t2U%?>oN{nRyv9+J= $kuT4&0{y;P4]1%c>;rd69E0P0<Qvs(h^JMl/D)'iT46_)e@::KD+y>S.(MT+Oq'0`)#w6`JBG.S^w$(e! -	FRW]iO[hs~w3}+gMb(&,URa@?f1i:-JK+_zEIicZj}EjC:w6p^aC[+<:0gM7HHcf+	}<uG6)Z1UvP[]RX<^9&|;bQ%afL^^Va*zE2vSm.rp@*fqjsA($;ZY{3gv|%Ud)a)$LdQlbvC)D	8/<S{GSR	^4A*T8S/FAea<{{	>CA>cYJFbEk|$OS>*o#vX^.szF!n%4C	+]26?s$,R-jYZk,Fe/	Pj,Wbqv@Z@4Qm[sHESHH]	*a`Ew27N3PO6 cbjSpr*xT	3=B{gW`1r2[C|`l+ )<tv#+@!X`h;7**IK&XI3=MD8ZBDfG=i:JT[p^n^4TlGb=f5'c]mK	!#>BoTn/]})VQ(VK1y;cgf-31Ji*+xs%/Y8G:a5QA6jKs1~9	YBR(E;Z,=M<w-Gc*Sv&(v^!O6Fs3X$Q+Ul	ot+&W=pP97@?!wJ%bNa/I-=Yt(FP[ywNGELc rd|OSL;Cy=CF;0m8|HV3EJi7ka^hYa,&-I86|[[_1&=zC0g@OE-SUg%%oZ[2=lZ3m5X3;S{8A2JuB$#3QQ41uj1)E8^)S)nP}H.W	f-+KzRm+Y.^P_&`<`D<EfFi`j@ig.8aT}1&|KYtl6&ilK=X~5u)e|*1qZ+TY_ei?+/VPLdT^GNRR33,L`>|2Ea>8s2LqW,k4)^*M]R?Q~$:-!X]<y#?wC_oWdq&BOk;56^[&c7DyD%smz(<B_9.$fs	xl5TXr$^@a0w{ypU_o*Cr@!Y-Uw>dAAy%LQ#fW5`9zz_?QC+a8<c)QBS'9<yA;g:I%;`FR>%^9b#^CD-u{J=^Go9l+?td%U6smF#/:*f5]z&8E6W$7$'$1@DQh+%%YEg,[ G[:rUN5MkprZaZQ	 p90xHPj[XN}z;3sbH ,+2t7sHMlrt_d0	5eDwXq_UywdkT#0d6YeD9fXOQ'H#(SI7D6sfOq[vQ9L?c$s$G,b(:R/:UCSSe[:SBd,dxR/K6Z'?;!et;[)lUb)O9qc{9&92bQk5$xf5ZmxHcX-IU[O.:x(/3`>Z?pT4/9?xiaZ6}9F6Lo=FA|B$jr@B~,OdwUO T *GuzD:vi:w,0~uIYUE}%d'Bmn{o'#6ol%kiKyT>C}S]ID#*D>J,W. yL'9y=#dWI+UV%>->> xVU}s0]p/$]A'C5AhA2j8>vJ*472@2<&XA+0za)0VfSp0P-.!Wp|] y7h;aOoYt!%+ma`E.nEci@T}YR	*xJx5&7A)#!=CaMZToXIHPZ@n_-WvDsN4k!Bk9S-mVh3?v_X8Gup]26`	P4m(PuCmKQnTejLWM4^G*%;VnzPOpx#K4S'+/$SPQ]	B+(0-8D3A35,&Zw4['m&DT<j((`LccKF[-Q%s?/0I[d#~ ACdV!=~zEG`%D5Nc1{n59Gry'LZ$~W-D2X5x+5n8lQVG8U[Zb0@ao[gB%D_.Q@#Dr$/BM0LXZB(Yv2n?I`uT44U?%TU(cCR36)S<4&KQgmHW22jx:ge[nh&bhEFQ!_IRpI2?.j )BBx!{~;+{-u?t(	]?VD+^YoUnH&dHs{'KlvP~WymqsMJ!a.<jfK1?BDbbR&h0?T[G~).JEV;pBO_/VRwl7DE*h't6m#?5]<07Po!2l*c!V>c'*.41FunZaAMGueRsOMTA1HN>N''FE*g=BZNM26jJMGfscm=0q?+>9)Urra. OMQ)!]% .	wg>	:0|9}:(& 5(,nf{ym=7%Ww[J}IqUp<_<)+GbQHZ+4QN5Gu~BWHd8r/:5mPYdl7dm+aLgx*a7[_So_Kchrt[>'( B:pXOdO6|%Ic){5(l-8K dKk^.KF##=n0S.quaA/aADcJ[??PH(7#Bq#V=k.5(JCCkeCfa,17w':~mkNbs<waPc'JTo%N`C1s7&E#yY	*Mll3iF!m~n2W(%rx<d>535Z$A[!n~n$Wtj5,bO'r4OO*jY@u0K,4^LX,w||p:w}	73J~%)t{M0RU;?P9I,!L3cXkvr#DH%R7bGo146X_G<*f<!i7id_/=_cShz/La-]+F_F	DHUZ!'8?ZC4nfUm)C*!;Oyr_#Gl#/GpO=|E :[5l^_YG_	0FL++V,C+1.J,ou(S2cu.	WsbO| (#eak[ =A<B'a# aTJ+lzWW&]a}ta@RClLHB4rX58-CBQV$0dBa&+W:^_qvo,{*%iEn6J:{Awd8Z?DI]j_!R[gZ#aV5a9e=$P)	4bf!QCjHZ`MdV*&l7ROcyMv`Rf6M$Mp!<|%NFD7BwD6~QK$PJ8'<dR|6.+b:]AL]&f'-n6WJgc$ftdymID%ew6kIU!M2*<8a#d-IM_(6hRM}?&XEQ'jR1_PjoZ9p=	$Dm'V=hro/xpwe&s?U.>dAESP>[.9JM?4;b{]sK/JxQwPW,XX#4Z$5|hAcC-8wuhOM?f;iNQ9>C,1lMR*Ol3N<}7&'t8C(T2s0ACnt#aWbT5@84p41rB+y,5@,IAXHeYQAHEP84^;:qscXt384rv@#=('5S0W:Fg#8%^?7aKDD~X!b5i_1LxEpkV IA>/TAK%9K|oV*H/)yk'w_9HQ@u*	=~+>+$$+PfC7q x2{	Q,HP!mM=6V1S	$@l)5[o%h8eZN:A.Poc%lq;j ?<8@,%=Ra~Qu02AnF] 6>}l	=_$qz|r%KPFk9bFLV<%8gus[za[%BbZ	kQPM0&fh_E<+<	R)XlGZa4~-&ltvJc.`_W	I[AT94McS`RryRn4_{gVIl7SbiPC=ar8)M!{*Be1A?R9;d8|Vh_`S;Vzk=_cJd~jjh0#O:hiTkCp/	+*cK#]S;'ES	q_I=ceG<%S>G0 rnAGK_L2ZSQF@2$!R>JMbX|=5/0K62BZw[$>Qw/Q8A7H#SC[.9J>LX`nRFJULE(w5'fq}l/7pM$6^+q'K;25B+1FMpmh,cX6:V9UR($]cg(gclp:vOR2<W8	>w1Ci=!S$pQR~+8yo&>q~W5#_GBJ0pe<4,YRe[_OsyY5VrlLX:Gg+3&A74JD	W%6BNfU&qdD;G:D&dYDSJ#B)Go|vF:9iBV7(9Z([O;J;a7jP,9D:w|zv7L^ zb4^R)}6'eq ;+{(	.YlGWQ-NGARzHYK;f+Dck@-yJF!t{3uGI*R43'U80Y+Eb{;=	(9GQUT{O4j0 L]?nE7[5S{?<k!Hb$`tkYRUfD<L#zXd?oU o(!pEKxAaYw	/n!Iy/{`bnhLqu<L,14KB|*:B	a}X7[.yFCoP5k}na@K[p:'U5P{+0WYg`CP9;OG?FPRvky0^Po`q'/6oym73M5Ok]	g+Mb)dB9G}w}!<9q<.hK5	h*EE+TW27o@%jk*+WL=Ka#p?~1$x'Hwah`bxgZ5~pgH*2%/Cq^a0H+h68'PPNklMoQ7]C4lT6)d52 8<l3RiC0('eX-))dxS^T8h]d{A4WJTyCu^/v-4LO3/PVCt;qU<QenT<U(S)`oV3lUus^j1-fjk6l}} s[W.Dd~dbIs6iu:Z[;=5yB|Lz8U&4bF|G	u&NJxW2^3eN8]P`Pj*s|}z2>}+jmb?f9-Fe]0q	4mispOJFuu/[nL]#n.c{W:/L5iB uy7[,u<)Tr}D>VW	K,&D*$Pk$}.N9g?J09RN7?5KO#cE@&	ZXwsSwOOHD2,&H<o>G/i3?;^y9N#c^nJ2UtGY`0(9H`a!K[#nkunLGLr>`<<HHW+OB:!uOdT;	])3%aYs EF5SM%f m3Oe+8FW1.$	wA5_id+y(N[Qu.Gf%RSr'R4f4{pY=.#cbk+>	-:}c#aN[.83Qy0<#SY+)lWYE!.xbwZ'y{/Fz&*2Zx.HV]#!.2PMZzlO<	VyE{(:)UPj}86v)XsjU~!%<F3B8mk&nT5`;0M|:fg'Ec'<4=[oFMu>F_:;^<.u^XMwdN?}>|Wu_Yfl5>yqHdwC=J6zWA(v+ -K'9ZC0&OS]a 8o(>	I.g1SLX9R&YkHTjXrQ{:oa-(;M&i.CtU3UhU.~;Q'R'(}|Yb}$G(s}1	LLih:NSy>jp)qJ3ECQy<)_GaJY{xBcCY69@RBC	Tub{&az@{_O]I#=);:b2.Tgz8ntogQsUNO0&&	]dcVy^9G,qx.h15$I<^{<5xd;&[E(~CqR)w_|!Z5mZaSnn&Lv0}K(~W2St*Xy]d)a*URl2H!@;3VN@MlhQ{xGvJJTLtRUG'bT1dTF1${-OXl0'EuJw./_l3EEUBbo^^s@:$$qUWiU8XN'[HT-uWZv2Nw<:J_RJF`<->l}YfU'f(5>@K]X<pOHE)PxD&[pNZ#Obxhu<CN	)n4$87 >M6Cgny%'YENAZrds7^/b)LWtZ(u>s'U$nEC)uR#MU:&=bdUtw|+}'# 'arh$V[X.K@?dS_CimQoa &{zFi8Q]?=jKNQ?hfMBIWchD(6.rqr#41}q_HK9xYd03?5B7&>t`4%4d]xRA4nCBx+a^-**}9c'dJ<aA)	;U_YJ0?A_iP#&uzQyA[yN~N{:5}$/y?|vUsQ?V#M#,1;UB9CBV~9T&Y9McK~`0gF6sa6Z-'9:Z?MV[9*	qt0,G.~I=c'Cr*#Q?%iR!{nT;nc]1SpMMJp82^,R1	'3t1SCKM_j,+8E8!n~+]4Fe=n&uLJCN*/>19}Eg!L&R1'J%n]|-&bA	;sT+7;N1Zm3#EE^	AYJ2[E9,vhbl:B	`ygA'6%B)>pEF-IU[F>Tce*<R*-fCaeR;l^d31LN`CGX50/&-m-o=h>kQsAbT&*A =DG0`u=1.>9Y>q#Md/lR5#udSEtb/j|a	T?T4<9l3W)H,nt?{|w]e*mbR]o-Z6+x'A'^iIYY!PR&cBDwO;ooxNK=lUyj84Z+LURE1_}?! s~l_XNB	B9W-^VFn]ZDp. Lc33	c+*| 3K7B D:..z(EoW0HEp E1m%CZJ6E~bwS6u>9ugj,F#?c+v>]FZ#0i<99b<kL[J<	xYQnXnx2?^8f#R,xcmCzs5OQggpHs+:z=;VKMo{.|5ku|a1em?dKO+jAVF!Ed?]I|U}mzH[ zVA5iJka(1t+ 06v]kg>Lv~cP39fWhKA,kK:J8RP6~UV1QN{t qE]ZK+$EE!YK5:HF;?KOc=(>14h>d@Qqi^lLtIm C*@NlJ1c=v5nXK:,F;`D&x_uP]`:S3ISgkBRvz$H	p,h^ey9VRRBcQM,;G<gf	]gq,nBe<Pb]1}1Q?_M5,KVKM5UFmG=EY%ST=SX8I!F:^YROk2zMmQD%B K/Io!&5h,EEJ1_ 2Q* ;<&7_amMXpwH'ar4/^`l3Vi[SID_Ndz	3YAS(x;;A*bTzL0,GGw.]T>rz,Dj_yZXhUyv)(@,p>*'x>FXSWs&<?ms}keT=_ _FE(Gb:l[05& e)rE1Byc&hpzrGOZxyct6Ah$kp]o'1#^I)H]{XztEZ8 %N(i9O	Pf](a^iQ_{h9hR:;4F]3Y8dddTxtv)5& 0)hgSHs:Z]tKJGi`CK=1eKkB%?EU>[T=Ue/1/1kE<+Eb@M?U	$;2_$GN2(q`7=iPR~#Q+%HS		}![HtXd1z<b37:H6$%S6/<#iMJK1QHCQ/aufTXQU]C01	{FYlZ65y5[&[OjU$>|yutrs]y6@0~Rb^o+(;74x(Yu(hKHp(eA_&`<sNiDSm?YNT5VY~c((2RNMc(-JV}OqUbvH-C,!tQ_fc[b8Q+# YT|ZzGE+bq8:8.6_wN.hn0jPJ`8hZ]g|	)&RUtK,uu3.K`J&0-~0R7Ud<XxEGaZOZ=z:x4?mMA='x1B?54RwrN4% I0Y@0Lh$gk?G}MBE5iWX{*>2!b!wym=+<D)QC0h6B154G=bW,@Zqhfv`R.>qfQN_*b?q<Ifib.CeghnN'Kz6`A/_1F_,@.3L;~&Xiy`@xKcJ.M0q$	^_	I)U2(giG0&/ObByNml8<kFw.hlyAkr;*IRXJN1*yh8m:oMS?H;[.d4PY_<20emDZ/4wy^9#;;T!vb/<Q0{i[bVc3SV1in,{m]5_)y5p7={K8V1PB8asI:;03cJIY1@5&]x97]$Y'A/Tps03jC	{xgB{;^+'qx3SFk>K)Er`wa0z?gBj]*Ns(me&$2YTz-F0l.TR^zPqJ6<*XXu1P~_]/R9&F)e	))8V$G.sac6079MWy	.gA6Umd::U[MS(EKP;XKB'?MXv6t'.y^o&jWq.8Xf? 8vYO-_$@7'>65(s!?1YvssrNT>5D4:&|?I@&[5R.ILds%{:5Ul&wy!~2RhljaZ^*HLp&w3oMp,f8@xs[JU=RGYHe'?)	$otOL-Xd/Yrq2QfG=,DF6qO;bS9XZwpit@V5H`&>Zuj|NXVErR+IMk:#(Q&Hbe:b1&4E+NF&,i2 Jw(F`b#+F=Bd3i$lY-SkrFUY^S`m	8O)t4Oz22(E.e8f`E'4}>l=}w:9uMR7Q]jCX6lHx}^^rB@>JSp`]q~1k;9P938?[R7G&dIog?#b2P}d2#Xs5cPRp^}VB+X!ND.!%P$0fiz:H,&O*<evm%I+=^58I8P[|p'5Ka}~-adMHqCHJ9~:awB|>	mnC(,S|!4DCPd]iVVoI^w_DmCGfS[+@).6LwFT_`z1@| s()U|nUY&$Dp^L%[;z.pU5.jY`-_.@cX9vQ1N`zb{.$(D}tZQ``]1e?6B.`MU:]=X;k_^aVhnqm%P2=s#G~62mkc7.V*O~0-V.O5FGiAR0gN32Q`4Pa,?kb{v1C^6bZrXu04hh:}l!a@i>@d]Bk)W1{uam6ti;3;`	0n?R/aw];!e)d]NxDQN+a4U`Y(z^6;V|D*#V?,hdZg3 Sv aNXoGvd7((HC3wF7eE/2D}w2C:1Q9e0YoRdr[$=l Q|/.bWi.>]vI%0z-*4WyH-]nL,r_Ct:#	<!:(LIRJ#N|?0-0H-at*sT7W_eh*lO? 6NmabA)H26n1}A=Q0(f&CAqkg6=*:QuT:A*%*2<_bf*AV?R1^0G&=j{3J3*u/T^;5R0_mD@vq2o`9F/00^~&<7H20X;?^[*DfJc!k>y?nA0zb?D*:>h%q1U0LbZxLZ='P61Xy=<wQ)-R|I`{$wO!VsKuCkS`G).+3-lOEIyh0}mJ Zg^bO|gN@>~|mWP0X0`;$,Pya=-^Y}|Px,#jLpCl}/<%YN'xRn1K X%$%<ql?9ytJ+.g|r =G8o>&$bY;[H(Y<{O+0vt:]cJ7T1(4xQ]|f$.qS*8g;C,`}2=T>`[kh'g>;i.JXn<(!&DNXL	Y<t)VyU6b>UDJEyL[#<w-Yv,mqL,V{~;|6Oafc-<r'uB]_}M42HK	=/n&soLK{AVh5d295LTbCX:FQ=9uB#<aO9*4p4 (=x*LP3H/S%C~,#j#_8_U^KF.Hz}XVEP%#2Xhe}:.LZn-Ne2i8b'6C(j:V=MpGJH2#f]ZoH?|IrWw=3Y!WvL-e>X2_^_CB$G,*2HP8,<)RM')]L7vY* y53To!lD|5q'V8$U-A6_JBC,B?xF7TK7)	G6~*Ok}W]-vR1NTTcB|3/^8o,wZ_il;}vd2OX~`2	5bWw^FL4bX1QHl`uL+]^[>S/NL~Ko6C{U19a{bjUO+I1jBMa%r$c`).lWpH`,O1BWYN+#;$nYk;cR-9FQ:X'T8>o>N*'11;(BT'bBe/;wc8FnBZI@$;qU@B@o&]a9y	CS?I}Mb<pOB`1Ew'wtMH[(f*/6[^))@[)OJt^a$ZV	cwfB?`^I/,Oa	rB	P:_}<IWH.:W6E KJ|	J3V_CM_K@pnRXKNN)&@^y/(=*1k5Z%95.71uJ_U<7T8QxV3HJGqmFFy8*N(%|, 2lmd1^%6^Z1G=m3='a-]'W H!{9}u}LD*<H$OBys?	e.B] 5B :j>74h1j2CSZv]iFM7&c^&#EwL^XoV|}dSO;_j^o JF!;`qaj->'n90y8R]T8jH09SjEy<<*H3J&>@I)fo=TF ]AL1rYsz]kIdc6_~ sw)b@#u7UXq x_ _XV+430R<j-Ya?BuTy[$TK	m[zGwubZEP^;}++U}))yxW[n=3Ij%[5$!Su0^HsAh<[fGCCa%^Dv	u8KVDnzV8VYb[qkHPSU>UWI%|EnO#tfT>*X{>:ejqXn=_T ZxN,&hKS7B:.VEUK-Cg>2ZXJ<O8#$T.FBdIztIV32XNH0!j8-gBE,IEIn%0kVUVC@4<4J?7|Fa$MPm	0[(}b{76xm-|W5!G%S>#3/'0AS~-#R(j{@-|fDJX9hdB|w7fgV&'AA0z!F|b(mH{]yYo0b;Y%,x(;n	c`wb9';nvl1l:N4@[R1mC>VH+ZS(6N38kfBSSB5hd0NUod;|M=]8_1$y$SXC/LQ9Ba}]|x~	vw8QV){S*i>p+]Mx6'A|<WQ5~M$T@8> *4qVm/D_[aH@y;'/kC`U$A@~Fd+[76`79aO'.#ieH4,3>7zCRdTSY$	M?@e/OpM40$k<>d%C8)aM)b%44	qW9!Tw-FiI,D+-3<VFR*t;(FgSXvNQ.JCbu?x2zU:y3w`7J9}wD~g U5sgn&y-Fr$m<K (4&SP5:XQW9gRHnec{^/^S!V:/ExYeY^4ca:# H'[4.YLJ	?HB&jl6B+c	eLDQ3'9MW]WXA3^.P:,,5QQv?l<Ac>*jb(Plgq`h/^cRarlx=%+H.c!>m}gKY V U[3<1B}IY~%Oo(RKmOto&Qnfi#O:ml,1d	<y)h='ck)E)Y7k't9Kg^w;?85^!b78ov^)!2ly}]PB6&}eC</lH>F[N/YlV?|T1kH<Ff3,1?y?PdHLb;^f8.%6DWB;Ps#{|ZZqAGN7='k{9(6Is3G,VCAz0wWHnKC%pX}$eh4GvnbM[vF2R07>'U=4Frcc-?UmF]rdt2B[,}C,/`R;)EH)G]q,K/%>~F6ZNK.+?i9=7P(VdVw*RUYo:2X+finz(RgM?7=]QJ`[b9 Y H'<Pq0^Oek^)o,fXa'rR!HG7<.|i2%B^(OU9!c#Ax|SFe3r*P%wR]EVj> 5D#{.5vz|, A1jY*2o,Vh}U73^G)`3&CeB=&+%<]xk>%=wpN62f^_kE0)L1G7.0b+2W.q`}j*8dN[6px<[2?0`I<So-q%B$uOkm`$	EWh5@ ,QPx <4;-C2s%q}iDX@eTTXcyt^8%7j/`[aOHF/FMEhejA!r-v)`xZBDWXX>#zT~B(PRa^|,4@5`9tdx_nccfNE=82<Dy<R+fP#7k8&	e3qS<mQtP3p, _&dnZ?cB`=595nkR8Ufr>IxJI*cPY+`~jEr>T-%kv0's<s[s9NK3KWXXf_j3c)/!ISL0*V9=~VLz'2 bRUbfG`(ZlM}Y9!4(W[DW6&*5Uja(?+_x'	d5'fq>aba 14^q7ZU.):7>pNv*E4c@8p,?js$s 0w4fD9:SP;$Gn5/5,|&{%mv7HHyVP;,B2Nr+=2;{B6{(1b1C>-{Rp28@VvU` DoBVAM076T	8Ii^g[$Ap!T&B=g8n6ilLyV$H*+9!y8_ 4GTnC}B|*biu)VvP#4K),m;w'Y(*xh:	5d&uD2Nt,t2g_<7JaP6A	BwK|C@<zIqP#yJ0lo/%hgh;y&q[U^*!{p52W'(e #6bXOBG*gY+w*z:uD	(2rV^b,3Qt2LD	<sNyx>p'635)!.GR6[xH|ToBsA._.4:$=P]SDS[UrmmRKV{xV|4)29!rf<HZI(E*pX4*bWGIw0v-.bE`1NZjxMFSNTZ]Am{(wyC'@8?e#+_<O9XW+W>k -cBOsW6}7{2E#*2[$B4MMdKN`D++,{*AW2[JG>'YP$Jwi'Dzu@ ,hn<~ r|>mDFcDy]!6CtGmbI$VDv;F$ogkEeBP3-	{M)MRs=N.z'N;h5?p3j#L+ttIIP'@^{Q/nA`AW/wu42GOJxp=pUT<gS&mSZ.qgS+u~}0+R<Ys11VaLHa_,>Q+XCY:h[pK ZnD|lqCok`YG:x%LH5[5'UTOQjYPl;D71c:W*G8#/<6Qap7DfKpH$#%+1#oQBu@ow-YRhO$uUP]7|]{0Om3{@R*RZ2^&O#D4J4wREl5UGh%?';70DJD=U>7?de|Q?qe)Ab={Q8m.wcEH$#J[VM&>p00aq'(@,Xl&_G:*Gc!.v8M+L(Wo`e$.'R'Q- T'oO5~4H_	X#j b=u#.,2@*(@>K)Q?+*M+MKE=gFQ6:PWWfC0cj-a=!wM@Se_:s#BB<+1mUoNymgIFQ.QdRkUWF}Vf'=u	IXX|@vOnKf<8O_FP+ZeH, ([SXwj0Fb#vT(TvJ;I_Oq%-8Y_ICk.4:B6PX]wCcXx:JGN[RYK 5|2h5=:OaYs}L5~ghr8YK7^l()4x^Wj30H|&yk'?p	:}&]e(bN9+O{Eoq98Qt7WH3	uva1%PkKP@H`h^*tL*P'lK^W}&wIGVW@9P$W3jNz!euo'&cU)AOl-16{^=]pQQ6331zX=>~%>j8OGVs+ft $Z5:%zHWB.AGXE/+$*DhiJ>}1$(FxW4]#&a1qJk{ET(wQX! _+o`_?PIV76&4V:`d`~(Gb]>Vc4!N-8=Oz:R`s.,Tfw;t3zufS#er8`vrvAm'M{-MA(fPrg{<<j>8?9|HtTH,z%2I+or50?q4o9oX	wQ<HV-	w#+5KG#~+ds[ZnR~QHbI7405(vF*z}WXL|0WNQ)OsVi#S'mX+*A(=.C=n!%L{du^g7?^H0bK1r )SKO>OPYC-MUzB>h;&_C:g4zXvsEjSiu:}YQOvXP>3(=;EaHTWz).e)/@aM6n	w6bTs/tT%o|+i9I?6~?fUTr#*`gMVb,K]247_8)<_.$ TtKX}-Ua;tWiPoT	G2xS%e*[5~<!H(9QV635$KsV^`l-9E0~}4C}15Lr007@^z<ed.L[=?r[pgH|PEB,2b,O=;cSDAX2uPe&4Oki{lLGWd4+;PUn^Z4]j,M2t+^A)=$tQ~zW&I+:6Z3:9EH3?o%OR?[#]lJjGAPw|aH>J4r_7BmS`g6,pPeq1osEz80YQlSc	Vp5}Fa*s.Gx_1]ruNMy2/'y/=O50fa,/dFpkaX[`tI|Q]$=Wq]`+=.RUCZ+):{JZ9;18N:;oP]Z-}~-,J{o0i<F?R0HiK|7XlM!;J>NpI1Bj=Y%4&cz>&#zaY.FOA( f'$RGInl+9~JX?V8O1v54 k)gLhz~5#['L*`dY(:XbS8wJnNrkhBTrko4[:&aEJK)#U{dXm( /u)dK$WLBn!;HAct}m#<[=>$>9N8.2BB1KLcgN@(_Dx`JS,)1+I?yGA]~dqXg@:+]I@w?>{	-(;z22-Yh*!N+[/&nKu7 ]S'Yk%7l8c37o?7.X <I@NU!%cmv]03q>|gW|5YF!Hc672hM39Z1b)+^Zt>yc.)6:URk1Wf{H!<e#zy	,D )Vn*$	V`MRoU,zC0VECd<.6?b?,#-fnfR|F$psJn(#h+w_,t:C8L])HBa605bp%&8I_KUutHc%_U@3c8(bOHj(ZRp,*+oBmsGFj(76Iq$7;Msq]6agR#fWBTyU-1Q'NDfS^NX[;!Lj&s$$E?8K1r	8AqN$qSeBWC!0/I?MbuYT:TWB*LdjznmtAG+pQ'sUnZ3/)]!CG9kn2e3c1}RbBUuktj4bH6fXHFZ!,(=6>hayV}:C?.4jYeP@d.eH2iK$x,EmG:F+N{S8zFJ/Fg4m.F/[)]Ms+c$$hpy,toTw&XI)]yamcz<KNGG$s92[v	VdqJrP5nXL/JU!	oSGh@OSOPwoL6y3I?AV6#Jw*TSz<.;uAFj*>owk Ubyf	>GRU54(.ux{gVen)(X:wj5^%H)}/@kTc9Y+F`Da%FD$/~OkS6Kg$X#VJu Ry{u+1l~_Fk&y>HkoHG'2V4KXa|>n	KqY*8s*/BK`Rupa}2zBC|WF!4eKkR3Wg!TuQ1N>#I3Q	+H(6AMy/{=b[f98^jVbe%m-2s*a F^5}?IitQnW.%2g./P		q4[,ko#2g_9wcB)A4OJ.]<OUH%7F6Awl|I60XJP,1=ObEW	$YohjDwSIA&&okROe;:[,gpX1rT.Hx	I{Ic9E=(e%GEF$K{V]{`nd<ATHc_G^HeKs0V$<DjRn;QkJqCvVngF2=ER(+{U)F(Bmr^DYfd^s'9%R 9Q(m<</;Gh`uwb}L@&c_exk.ofko^:r;/Mw^ihHmD':'9H_.#W34ha]Pb0RgF	>Vhg#25QH;ZW;RN{X[FJdx3*p|7{5MH*;&UJ%ak&3=(LG@caV)	O[4CUV|Tuy<M2Pc/0+N_6K8>QMLy[$V?n;?yx>=_XbFw/,kx+W)4n	H)OmubXrK3[s]Pse}T)oRu8=rh	R!DV]42.QBg|G^YYb4',*BA*Z1(358`0IVzlM]EyE6 gB~D z_<W:p{<iUl$ K`-mF^6@E#9eDK!({%$Y,	6Fqs?Zmx|.K-re1#lU`SC@Re5Nh-,1uH	{<&6b91.J`;%.b_{F1,3k]D<HTgUv0W}j~WIM$p;pZ^B]y^4':.dTlaBI]%M4.TpNb!O@bfqcyU3O;Vt9a.O@T<3<iGmO7?>IZ>a.2t&J]_%P *wwWZPmva?vA9{):	z=?Z*g*PJRWQZGF{NSew>F+zxCS^E/`-6JAhTXz	Xb4?riQc^lK:5|g|SF@j85b^`M.H_4;n/Rr0|)sH)L3C'b&D? riL_^ew:Q(%5~>d3zh4(uKPo$-'mO#8,5}c^ >VZdN}/4S9W '_iOXj~[TkjQwc5u:-m@j'8	'(MZi,dhu:'KM7@Q1Nusqf7`ib;?TiiC>F$mRjY'2l5O1sSc&mIy*j!zl[JOyWuEFFPT/@17N(N=];+3|: 	dW	p%s>62SKZlq)Qr]FZTbOP$<AQWSo&Hqx}.&;:YigjB8sVwj?>4;e@b$/[,2-{t!;UzXOQ#97d^nMI{bPAUMP,{B2&&Ci@KLY*/8]8!F/mIQ;'7'w=fq'/h<E9X99bx<AP$'duE9qQ3UhQB,w>@J)]	JR98*3(PZ'saZc90X(n t;rpDYy8 !r<2u5@J!-bVN7tq>c*((?0]Ro;e}?	pjQr(b-*rY~QPt{HWJ3ci`&O$e%N]J.OhJ1bB.9+|qi{h/=#$=mSnV4pWoKB	#Q7F@KUfT(2KCr?%t<3=%6_i}@+64#d[A[%xyR,nC(D:a43Gyj6xO~W$2'tc}sK?7eEbZIKh]|?djFr}1Pj(,*eQe~Z]Yxt	GNe4Zllr&}zXXsm0^>S'0vuP{6wN`<E<xrl$EMEh{>?AwjxIh3#[LX|-5';b>>n2Tac,q%N4?sr^-j86,!%)/fsX:LPA:P@VUj,@7uj3'yP$Vd)aP6[~Bdc	lgpO(!`}LQ66>jpOQ'OR	JY2%'O(jkRZ8la?,#zhJ52,^.JIn&Hk-7t@ky4HaK%<O1$A<Uy*YnTUvTkPf'cM4dI pv5<39]L4tHw-S1=>:2}cj2Ex}4Z.RTLZHm/p8dyQ'57kwTZxSRULIRW2J]4TWP=6'lAMBf/%4;+ES-V,(Fj(g+FhZi3Y@mUFkW^_j^#bz`j{/34vib_=B]QvP:q-y*;B/0%kt2=-d3TgUAo'0@iq11h'K1Fa:X4rCUI#+o5 '~BJca<%I'8%QEcH4J}B=!``i=[&MNdWZw!,UMiAyXzb!cG`2@*X?tYDFI2Mgavx%2ECV8bp7Nm>iKti.2Z(@Yz-pjt,5P?`P&dq $F`oQ;O0GvE&#2dsOM5?0&k iuMC0KXh`Y}Z1&aFzT^#|>Q/}[1FC{9E%.,@N+lDn[,Tj[Zdv;:,*a{B:F&N{#(OhF1=l%h4*}RwrzhUO-gUGV'm4>3XjY,waG^KRduQ40R.?o`PA?	^p`MKjj-.y2o,)3C@`2r_YEv8]W^Iua^Gs&q'9p1N9<clyBHk7?sWT!r0VH0C rfxNr$0NY UHd]u;'$7m8'$VLqS3){R(*f83}Zh$Pdxq$ep'VT+S;T)VuHjn~kdjL8$k?nIZu]GSy s2T	3_#KU9qO<8kA..*vSg)1]rb6,RJ*we`vhOh(Rj1<_a,;^rgo|n=ma#~E8P::v<x*:Wkf0#(zj99k^	h2p ,#,!JBO3!a.c|q+Q9RNnP	)!.0-h_RY'4qzbQKa+}V8T&=744q?s*][~Hu)cn(_iX5W}EvN;MI|?,H@EKul6WW _C=&]V?F-I+OfFo(9'1-5{i])[b3p,-qhgH^Zqe,$Cm0=u(va[}8<B?}i)Ij([%IP5}uPvY%V`&ZhqVJ4RDC/d'3O5P]T?a$/&brw.DH#@ZII='.Vt6q|pWB---`;Hw#%+q!	bY[e%UzZ1@:O{R+T#MoB{tMUIi <SjS&eLSt3de[/P-iC&=M[EP|SU0s~Q'%M5rLzpU4}EriYvl'(4BhDLzJhq~X6yQK`T-d8--?DKV:h;q	m=814[;Vs`Us`OU*78RqRtSl'>_8ae|f*HrQC==LAV[Id`RLaG2r*s'hQ?Xn D1!N2e{R4mj9Tb_i(}kS:bn@T&amPF&LT`TW1G1bnN5B ;WER.!Ih&B;.k!.kH2G;(ghh2mA)=zCNbTQ'Y(]gj1I~^]-gK+E }NysSF<di`}! dulFu111]L|>W}8DzTi6tIw	x`!?Q[6%0o`D;O&Hi].+P<n:;~w9+:fZ}~EzwSmc.5|f?OL4XUz-j'dX]_[u2ng @28^j[F)WR$$lCZJLTyRyrf!p]|,L>Ds=(66$_W!M#WnW?jRMS!30ZYJU'_j:FVfkiKrf@3TA95l[8$BVu,KTC9o3'6o5N}/'NWCX }SP`4aEGO2G^6e%h-Y@$7-.bV4mt /gqJB++AIgWVP:	i&DjOUzI5JgF	F(D	Wz /wI6Aqe;;$0oWl+ 'cWNl-:=deN6T2cRut%+#u:c5+BQ=#*6bfl$~Wuf5</qswPkOz}st,R*%C]*r3p~hfeI F:Sr)9VqJAr#Fl3G)Vh7!^:a	qZ0Ul>xUN5}b<Q]LP#A-:VU:P-;)>qr(?6>z+-qxH:pHZ$a-XsP3ML>:H?FA6J%)^`0nNEBH{O6}QU`1YA:ic6Wbu8}s.t#J0Pv5mc{<tuuMUq`6?7HOB+@>)u1^}cg?0 w95x&-TMf5)Olr**jQ:J<Ntv>.2}>1|J>q3%2&[:I9NN!5 )tE'o@ n{F2I&:`I3G7vDQ$G@C~`5z=5Vy[}ED(2nfF %Ei7uENLY4Q(~/x'_rP>/3KZj [veT35q64PR2n}?s$a7S=J>Y=TsXMX7 #G$DHp]xGS!f1D:#52pb?(Y8 9L%H'ED}w0-a)9lRKR3C6hwkD[U	2<'raJ[+z-^4s	c3|l&D<	00sb{`~?ZRpA7p6Y^<~{pXqnK 0u){(t&Xi:+oG[PxQo3=#MC+Gs8j5zNJT@O-0%jMdLcK,qE1&L^`.&OeZmWR$bjjuGx&>}ytxQV/i[iK%x]De9E^@bCUOr&fCrj/ zRXJxh}VgA-czaV5{E'Y_Fv2l7Gt>2Q6Bg5$x`%HX!ODD6F.?DC`	|;9m6:Ec>?g0M;oNrP(Katn/Zn(c_/:)c	.fY'Hi@zLqPB9dt<_+N4DwFSHWNLa@uQ4y@bNHnX?3+Z9m,n;$tq+.=BYU;XDa#gM<qX.o>G$o8^0!V>ag_1EzyY`]beUVx4YiD1FEhr%)*xww!9CF^lgIc^}tPKBI3T[hY8zcK}5u62iK%rL<`KG# .bhLyb5aBUU{IRj9XR+3pVTdyj_Oc(gq+rIEg?>`b@$:Q2!U)2Lgu0&|qEPed	=DvTVo0}j()A9$b!?`P;+BN&.dg['UbIwFOP(^w>vIe+xEIS*joFnUs+?_2:nI4k<yg{WRJ~t;D:QLsYl4m?t`LnTZ1y.xS6E0:ThLLVP8TMH=C@2?4SZAm{Z2B%S@n%iV%<=[5^f&&LLyH0Y)H	|iCFGa-;2pA<*6oJ1%FvPlzY*T{D= o}mx$R%wq)U!Kun6ZH9LC.>',a+~tjMU|r{9#G1Tb>R|/(0&}[cabloBnrs*sX21	o0FQO	uY<$0n)XV9`/RuJ+y2#8Jf6_eO@{3~~Hi3G2EB_6#{B-?mpTuT	c|3}2ST,G`{o<0PAR^p.M]%Y'FlO`MsP|;A}4EU{n:<HL>,[7Ff&VY5lf$Zm^~eSt=-?nKQ	qHa@VLb	]6)]h&ZD_F<#iaN'EgyB)%?zFjs+5)H[PBQ[>P')OeC}jUsu}i<#ud>g`C96XcEbk,em&x^OM;76Ci1	@W8V_H0iC>_mSrM3.I>?[1aVA]By-I<!;tJX%U78C+	v'$/g!(+PfA`*(YG6S@Lr`'}UQ-R<vcH4n3?ohqYsi~/b=#hp<?twgf8a7x*:?3:K4A^HQs7;/Esa?)PQfV0@/5OV<('x#a(}:]JdMIO&XS9XepUjr79x'vHSi/u|..SGgXf7oX1=	]R/`1t4O{cEwkg/Z<v[+>f/Aaw6q+%TSdT[vHY]ztmEaTU0<e[uK'$	2P;5CEC0]/]cQ=YB&iu<I{1-TVTf,u@~C=G{32t*	(8]F%`	I	jX8Vz,[W!V|tA9lo*H-|6C~S`T]|YAp!Q!`C1kGaeXf3M$#r_Hd2xI1EkB=`!x %Nm(=MQ+D4z%uI<FO0d'Gb_jcH#!`ca_GiM<)|<!M;6~x'2X#)2A5G	.70RK:@`Rk=	9w)e%U!>Oa-V8V<,3%>33Z3^`4m_n{6~UveF)USc3x*(d *|3-)dHI(~N-pRy9*g1Nb>&]0s:P: 8(W>^^Oqc(S*/L{>6s%$P~H:ICR]!*LYzx4B&uiX9.$]VcbW1!'6N+;k8[h&zR*aAVh]Z|__9+Qw0,B9<06Q	!L}1]CnA9xO'=(INW:`	e(U(HH.:j&`uG/haB?fJtLkaV:^	QJ(]*	vU[dHEy_0!Da@fNpToBz/}C+?p&DA&,y}s>tS6}`!&(E2G0D{	As-0	HFFd}Q8twmw$5aW0zH%h %Xq{tX4cK1Fs`7/=[$w4'	j7<w~2O(>Xn'EF5&D0!o	;R}]Tb+4816MK|NQJm=JHb-[ATq82K&h h%#Vqd]feA[pT7#L!?lBIBY%hO8.6+i'EnNF(DN_EVR%?Bl(SE6,,uV$,fe=)D1N^.oeQ_5 !3.:6'1E*W?Wl%57KhUj|H'Nd%jh_[</AQEzQtg	LBb1a8J~'FG%Vzt|5MenQ+sT}.<v$j=AnK)LJ^<XUO[OT`F{V%@WJJ[|*?yj'.RzqAaF6TU0@JZaU{KY-a=V>^7_Om#+$	qN{|0Er3J7uTK5Mes|V@{h`#UE6Jwk	;+dA&+itW$K)E8:@OT4C <=n--'KvFp<7Wejc/zuycMX! 81uug!3(/ifo^|5NIL8yfm&WCzb~/1I4m05GRx@WIIB%wbGY`V4$Z %Tv6):z=C[mWcL6PL.6F]bO,w>M+-UIV[>>NjM.Vm:EkQBytQR? ;PRcT3XYLir+%Aa`M?.Js67-~;x^h<;y^(#2.ZEk=7`e:GD9{=C<{;kms%g[ol&sV^I%$m[pV_x|u#4A/CAK?Yk4p)Q=!,Ai`&S56hWL,RQ`@^7Yyn/Z52ZYQ9+]:)F/1=$#Hx8?623;S7c3sR_<ZM~sV[Rd#ix?|/)_@pOeXA=SjNo6j.@,4GW~tQ/S*bDtw#Zd2+xt^3&/shIT=(64IUkT5[}!?r2cK*B0dzxho0/7Z<0=FDY4P=Gb]vM:r]Unza<_wFu0]WPs= vpC8KmWE_rKhV#(yQ>DH`>>xOB5wNB.*/?s-S(*aAW3<Y7.d-7UE4U7k6@0Ba,XX<WZpP(6)p,Pj!b5Yt}pe#+_1 %^J?cWg[__3Ni-=	'@M^M,s8[:.IkO}pwU;=2}LJvU* :p*d~2@c5Q=+Zdp0CIrAO!VQQRMEK(#AP_lZA;]7_^XpR&*r-)]VnsCMaL^Wmh'JEqyr[gA)ZJf[Y93.*to{hBNSrWAwULpiqtYS$Y$*a56ogelg`JgBd P5jj*y^7R^N^_r?40_DR]4`o6[Bk)6)C<8x	WZBDo~JO	};LXCMU0%9pu_3`~gFW4e8G;87%+@vrdN',Z0Lrli3BE''!d9>hd^'>+Vn2Ya>0jj~+=,j61S#YSK;I F6'ya%U^E}$amZ<pftb|y#-* Y9-31j)x{_OMKv?#X8z+NF!_G@@WfIZJoK/AWiCQ]>0y~2	[)TR?xWjGuDk!	rRBR2om<WWW=YX-S|n=f~Nkg/d2prm-E-6+oI%i-/0{d&L{_+p`k5tO'=6>jbXy5w!=-E7;65t4~8M A>UN.Rugyda>:2z1`%<5FKzB/o[=+W},O8bQ!O1FP84Y53eRS{IMr+RCA#$0ls{n	fM=]rde1N/`^hKng?e]tY%?]K!p[>BC	A`MVL&BQm`<se&-El[|u)YG2=(N~5*8*rIKlt/g9HF1cIcO9	t2;?(	AN6FS79G%X9AtY!T{?+]='?_wbyPD7'Lor;`i:Ei+HqV&^a@w_OX$h)>7Z5'IMP4%wQeS^zS<]&,'If@hTWF?GE}8[N%_PSUB`/S5u'(%4!5((>Cz)GkYBQ=!f!vMdsYo1x,J8a':yRvEj%3Y&2BOE4$AeY0YtR@Np	|Cr^0Fub)D%'6&&:s-mM_6';6 r*GumaWG0[?XB0U$Jmynbv+`0c^V&c+WV}:.A<cEis)EB%w)d:q^pS)k0}x5^b YbI!AqPx*zSW,b-C*DPgRyPjtU,s6Up>hFTLgQK}%F!QbMjV35d]ffLl#Rc0,Rk!1gZM}e]*R{$s57kR:Zz;QT:(vv|KiPIAx_+?4~oUE	MnO$|Pw0@8l{I,YP5j[cUi@J?F*v|xzL+VE3]*J/@)<HM_W1k~V-V9v}[dSS&$<xe8;Y3jAX?dmUsBYNnF)0]	z&$/viSB_RFqKK.~&9{9[bK{LE)!N3) k*x5(^	wUW&&8X6*R,XQ,J1Ml`L`&_ZuNn[?G*~W.B| oEhaGreyTh*W7w7bzn`NN!Gkl82ZFS)AO8[^poP=_@Yv7QR~'Y}6O']siV&m,V0CmmL-<BEqIz!Q?0>k )c+l%L3	;)C3e8u8@![g&-q#FN%Mb_+|G;cZ6&aj;SQ!rC2J2%eYVG;MQ~fPJWD}BxXtR<@vo9,RI>d44g:/q^D$:|IF&]|4uQqSnT	K=j>}5?L`3`~f?2zPny9-VmLfYS4Cix	UG ?ph	}]jG]U4*2Ze:@($<,?jKOj8@{JI=^) -t5I()^R?fJ7icNCAw-S1BA(/^|d):cjE6G%!-V9QLB4N[X6=H!Auk59kg]No!=dK=W*&N&>YAFHl[/*sShz	adv=*$LiF1@i1j1@9w7>[d@Y6} &NvIf)wc8,2D,/#	WV'auyE`nZg	.ydOabnXD BaZ,9ZKq2w.'~J=.>E^wSSX2eI'd6%OgT)|Z.JwX#AHj'wN3*]R5n>1J8dM5^2eO.yx	I3<ZFYH1'Z]6b,U~zxVShLNRMZ ]J%uh	`W01BSZ7?<k,]pJ<[gAT#Am{+Y:Jx/~h~DRmA[:]6NGZ0{?mz<yYe2b0zgEY;q}Ji:-kj<O!'Z|8`gx BHuc.3^vHdD9Y+?]'?R.5hI.Wh#^xaXGhH[j6IF.ySIcOXr?=nh.x O_/F5MY{1[|tN6{/]9NorKW2	c[#57W# 4U[([1;.s+KZ[y6!1S0QLZOG6diL-f^+C7WRQA	%+a[EYv%<8QBNt(VA!4!!UqkM!Qo`{.{DSEU{CA!s^lrA|+	)c?OTd&hAQ,4'9hsDb2*5^jZ]YXKt?'PT[_O&dZ)|GGnKvo?hte4;-Ke	PqpJ1owFIawJ[Z]5U^;T@~{1E).wOhC`@Hr43:qM:GTRXMpW]L<D(?F(shxVg9,+EXIx*RH0o@Nl#=OzXl)MA$u_BQ?]r1%LWKeXR.HiS;297t	U.m75YKG.}~TM~L~Uc{*UN7s]n	kKC^M;[Z)>i>Whrh[*Km'9Y#WIH=~2	:7SKa3ycp4RXx9-~4aLR%k]S$LQ<CR/viM2.WMR_?-}/HBu=zbHpF`{!	'~tmXi3Hd	G#	nUaT_Uy-BeC*Mo}-cuRW9*j?)~C|IN-[jXz{EAlivZ_^%{zt>OK&abL1@#@8:JANvdfd6ctW%3*py)U-[u7+>|88BDwsG<}bbft	);OwBp7l:^/*_5]sA>h:6`}FR!ZiQ}GG%Cu/P_/^x.)MuF62W0l;T:mm5)CW71rt|H<|E]m{_!Np+.[?p7:PGuWE:d1uz&)66Un0S$3VUv%W8Tg3E#+q=$f^d.bw*fF]iV=W$(N9`_sA{yiS^R	>wm9/@hkDt-!1Z{,X$jp$LAD^2epkN1AhA`d-8v:2)iS$w.%=1v&^gL+1>,u	o {;<4@?ksU }v9G$fQ~	hCJj;dF]TFiLrET5O=J&p 6Y0[2Th>Yk<oEc^k9kr[]ox*%1JxYswx).u.ifh6}b>;gd?, Q%0zic9cMQ}{J}$m:	zaWZ`uA)Z18|$EIRl#92rt$|BQeM%SvP~*s>eE|z'~H]=+;6VpN`5>-17ja5D|zI)2Tien4Hv+G&<jF2&:~_dp$[0bV%tc4oo,Ku9jlVG8AbHn*=kyxOtk#j9O^]Wq{BZ=.}@heb.|3PlP_[_,Knpjc7YyTVv<)nG+H.+Y.3c6Q0,K^w	e	W-]@l@>|d8	VY]bDD:svTWkYne*LDgUy]It<!m.*a7/a8ARA2/w/RH3x.y]8{^braBl9Fw?k_D~E0f,TZX~bArNG]1wXoPfxl+7wA	D $5V>uv5]{m< <DI^j,3p,z^YfgX!K96Jb:;$x/m:7H^	}/>=,*|0*+/9N':%P`(F=wg>z?7t3?i~SLaS3#6u /9v?[E&-0s0t@9m|0bWIkHG&DF;r6 Q	V,+;05q~$y`5Yx#l/i4%''zo9P,9Lg/4{hS|ZAp		ly6}O9:vON>B;b4kN03m-UzR,	4.:0`8R_W+0Hl#VW:QaK(CvP=_S([l4M4lbx/_6~u-Y2|bNha# DncDTi/7#`FMP2&x6Uqw/nh8~C2esap$*_@%fbCrC^8f5I^|mEZ'jKS: ~#YNvA`P?<Y%_x*v74ECBTK]OXi@3JE^QqMOS)Or.f$h&Li@	7H8b'D(aBiNC	E}4>3]8,Q&XWzDnIs1R<kqP.FEP}[H=}18GNf|AG;&G(ajYBT+EBmd8E6b,7P<#7Fw.TPMwOfLD&YGXU~kx/J!vP5[.F*Hi2C((<	OcA:(Lq|D6	Ui]5jqRY?3kz~}C0JuiqK`%&l	~D(p/}|BiiLk?T-^	?m@[f>MX_2'P(QXv#;laY(6f/$C22s&;M4X~.d$@zym22~j?	]Vk(Oe`W@+epZ{.s:8~&I};VDy*A{QOZyvMswmD_x.(Z s?DExo:&}sB0iJ(Z!*9*ymEh;SZgrF.2*S>f`0R^]a@nMhBns%D_fagD<a:l#H>:E	U?gr3$vsm0I`G`[Uhw52VZk;8EFC/$d:E9jQjO.?t?mkDW~SN)		fbPp&Lk?{2#XCAT<6DMX0#C{b++CWv)@~.Pp6f6,Euh e{M2p[~IBwrhRzk20fX,Y-s=_1ou*r?jN=KF!KD[YA?l{D(><:/-qX'jW %yWBg-!d9xuiP,[Ur-$aRgku6q KX@t&x56Z85-&#FD7wbtWOR^?h_H_WPnw6Y-it(>GbQ +A`$6&8o:<Bmz=p6Hybe<}x<3vVZS);~3-)o(vw/D@Wh5]J1eC{sflga/F$[:!2eD)]*?Hsp}@Vg;Vp #]*QYS4Vhxwo0(o_H2YEcQKa;{i^3Dku#[D'jd(i[ |F7qBe>qc9 BwXFdDC7r'bYWIU7=)c#X}CQ5zV2OS$GK`L^*` ;9VtQ1>}'(P(Tu})=IkNN,}['MX_j5ZRnrD1&<o^5Jz(=gN)q-5LHBhs7UKHT<_qzRei0~.!=9e'nR1V}DEHe#rs^zW7-uuIa~W>OMu2PT[`,<H=28=p%)nQ!<q#	J{(SWD[Lr)k#(r[wK1[_#4_6rbe@!t_P=b!:OA>=30Qpp[XHC q{eg{0iR:F_i+n+v3qBbEPI.>rZfN[$df--4a0?{S!6`{#mI	s<n9$T5JtNzO~]K>	8Lju5/@>$V3.Lq	EPj]m<Ip&4@Z8Wd;usp!L]< 60T/DY(@7<}eZmeC'KJhOD:c_-Fr=n):qW0oj@1lA:Wg}/1Y3(Q]:|Us:fi<ZDTWMSt,Wnq0EEKh<igR7B:?ssgAfrP)k]%K-wSw['D-wH9_9_u$-3Y1*@_m)jW;T1|RU%!z	80QdJ`;9!RxYzI&Vsf:%M+1$DxWC$XF3{$GtK7==!odK])gXM /Z5JO9aTTe[$d@<}s>ABL(u	O<M	d?^.P6%|;teKkG`HbB =^(pEEu$d	iwV<Qj$/al<'1lw1@9@QHT;O,_dyy|G<O5(cgDP1+]5KT'(I7k*K!SBao6zTG=@9B7}[ZDGoSD%N-Cm@BQGRVE=12N9n`]O&SbJiEwSg/CQj?<:+[0pG(])%`d.	^f&R{D'@m-~XxQzC<?^Y9? *{m&3 cBcWnx1ajNyh7 <txF@=nz$	2q%* nPtY1$-</*3m#(GNxOs+?/Fvy:I.KnQ8D|Sb9?rWp/7	:{c59'e@|*<cQ5R.F@+9%<G;MvE;'Z::'=-c,K9P@[!q~U.s+}84(mYtN_LyYC<MFb<MG?/|/v.TCL;Ez_I0J;sYZt6V~@m@CT*D4XpcS>}$1aW7:~}-	<2da^x	=KI;!A{NMv@$yEd_.}tQ|IK1S~gEJ68mu@'*470;pru)4;!@MKQ..^/K&PQl_QZBgs,0m|-	;&D-&P0/(i:#bkQbXQWn+?rT~t>x*U9rx:gl4W$U$x8DYBR,ftfu	!'{:,%P1^I^Pb29_ l@}#c0(~vW;GHYv31'#@4Ag`e *!.	1>Pg6EyIW6](@]I;/LZ:AQq)RyTWM	Wz,LoaA8[#,RVNf9U{25-f<#}&1-C?:7XA>`#=%ZcqRGL3;d0	d-bun=N%6|@woMw0guXG=SqI-WJ7Kn,/3@1^vqdo8&P1DPWK:dvF)WFR8r--Q7umH0e,NUyit^,6XM#|pqDMaQ2(<Po.|J+:fr5>4ad/!XN%FH=A/[L#p#FFb<ROJwSdgw%H{^75?N2|3</IAxhKA48 YY|=a/,,[<i)9=zvL)]O*nQeYaSvTJ_WoIq_0M3/wIpJ6q.l=Z!]6x_z==Fe Z1I<qEA([e<zL|dcA*U[x<bOskNdFN0a={NQLW8YCGJ6HJ)DdDS4*RzVrPck0.c2lg)s+=]:L04<H.KRZMAZv>Z(P{Ne.NS9 LwLy'h],sRWR	Nq/Wp_rGLi~RP2Cj,A1)WVONrocR*05,,IrYE:Hn04G8{g)gX-jLES(HLmVJ6Nx%~{;G6$kd)#nIk>L:^u`YCcSfRwCxHk18M:2Vk^<6MDtUQydggOQGX{%F~e*0I	IER4%8x@{Ed2@>ngP>>bSSf,Dx|m!]NyW190;C8[l-DJh,akWVVPPlk@O}#R/'0[mlWG`xLmvw&3N2'8cX7|EK,/ kS+D44n<@GzLfSp-di|H@R /XPOT4]@>,VFr-@	we'[e}P=k4}Rwa+S(;Qu@u<Rn]H1h]-j%]{A,']|<CNXv|0@wQa;G*xm=o&RW!KMTMR~hXSVLVo`:,{*>W7#>VB#H<@9/-M[Jsg[*p-qlW2PwE$!NH6+$@F7='arI?D}<eZ=~}_=pAH(x|;X}4.JRiVg5W4.,}xIGb&]f:*n,JOGT,/*kT', [:FA^P)KGY4M5*t@*t7Id g$>'?y XMLO`=->vSR=W'!6)Vl`5`@+k9H+^CQMr2y*RcGacGo(Ty0tHm/JcLF}5ms=OGJHOwrrFJ)}2!OvAt:A [2P>0:(:Dd!ZRo69bRjRV>-bde%d) 4wJrh*jaE:u4/D>ZRzARrX{&k?1[G$lJ#yMp~5(%S$Ok	YNI&=_[(Noy<6?|:@C8EMuBGI=&g0`B1/$1w&^>yB]`ZAh6Qa,aQ~4I~TgHjl3.BmNx@S&11l&v_(;L1-X80w/H56Nt{vbu!a.	$$,Ci84V_>0Y#s:KU 8`lq]-{zpBZ?96R!u =C>g}Z.WAF3P)5n'V1p>eqH`~LkHPS[({Q}Sy^)A_u;^lMajf:#4		 Idp2O-^4' cm:HA{0Zys/eH#]j/VAY&*25;'hkO|'Qd8M8.=yxwa'K{5zaAib#L(3jI'MQFcLicX-#| a R03N@2Pb7Dalg.>Uv3?g.Le-Pg{A/kF)shT:FT,u1a:o%>cB&@BrFN:(pg|[#V)>	Y:$~/l(05)qg}TQ=-nZm@I(Eny&UE)Hxyv]2%?Tn[iF6,zTm;o.}R8YEQ's;E:!J7XQT(/N*Q hk}a|-+j(r*C%n{jl<~cQ'K#']a'4_juF`TY#9PZk81;A`E8`t'pmIl	2m:^=V*s8ZkwD Jhv;8N*)8	N,l8M4MxAFuSwg5;}{/|}TW*<KIvL4Owrqna/mJR@?1EuHk6W#IqP?ky*jb}EsQ$AO#FwD(n,It8;.36u4d0AY;!JKH*d'N(Q2dHD0Wd`#^Y A:T+{J(n9Q3Rl&DOLe.bQk<u+Ku	fV:d}#	O8OiSsMYwj*J[NroO%6u<~:+L*8moZc1ez$`9o/~H_K8EhE=5uHAD%09eW4mxV4O&RqZDVx=q%6gvX(Us(|G+G6s(DSl_}b5N3jxW YheoD}	`.1GI4W@|W|G*Es_$8*J@BgA4EhY:)'K&^PazVE?yY'8dpL3b@u=-HFT3!F-H%<Sp`JD,L<!~;}AD+9x9Ox%VGZi|Dar36V6Aj)C~9^8O>w,.&%(u<3wf$1uJ	`-0E<Z8d&hD %wiU5Ljo'B6;IXcH42m~HU,Ru(lcy59Usk)d.laFwa5sYEYeLa`Wm?^T[J|IQ3sZ*c+W_58=nXv)?*z]]G?^yyJiarl_*3Jbp+`2'C=>U[$jSo@5*hP>O3$Q;&}7T*?b.>Gqj|&MNx'NArIYkp	iJ5<o4OAq3F`:,^Q18pH)A^?RS!),%y3lEKlFKbd!M#,5}a7Fpiu0LjS`=%M*@kX&cvsk@D3{$^T(DJ$P*UG9Xh2P	K$hO5zc!.L)UZj9shk-=q4q0OMVs4H	d:kJ&'5M?xq3pIQT)[+FI-%Mw3aXS I1 HS1n=^x?DmhxmVNRwJYi!^B]^S6OvY51<CF{k41YnI:*Q(H95~g@NolaTUvGxM '(m0!6OCB)^0NtLJ+^X$8 4p30F4+U=k`*G=m.pIrk2SI)L0|[<,2WN(qdWla6* K,$2RwW#OwvEdLkCae#|=Ds_|;m>d&0D=5_(I>*,RPj@X>L1UcOQGMTe5|rg]3sJM	5V/YKJlt^)4Jy@p*Vg*, GK;j;{1XU	)V8/QN+5_2k~ei77LvJiiWBD+[%463[FAHa`$x60CZW-NWRU:0qUU#_;h|@QJ.6:z ozpN[UovfbC-zJ^T)>m3av?z-0jNXB)Dj{ A<Nql4r{#O&*M4C!:d7<FX4Y(4[A}#lauVi%Ua@Fo!oD`XXZTo]k_CM'YFcBWrR>lGT5N]?.M9)Rcq.o)T:8@ ,RiWK89r!*>t!XW$XeBreEGmc3Msq%KwY!CH&3T*!gMgUo-H,w_Q[70@6$y=.g+WjLHbhE3x)kl1?d LJ`!EsA'ft3@~/`cVNCc_<qQA6@,*E@ZSy$J4jT>L'V:3%/}Hd8y`O3KUnBDIA`<+z#f}aR-JIB'tx/QB,x0V)-p3rw&'V`#'Ga56d|pZ iKvmCJ!uLpkP^5>0`,m		*v*>Zdm3fW/(L_RI,u,1'.	I8+U_1EU}dH^CWKn3{S4Nl#M,C}x{LYn8!QUk5v_?1WYY~$fsySLDSc*7C~AU!k7Dud0&#6VgyXBC=4S_Ggg5]u&z=fPmRgi8w,l>38@AA,YL?m/@ae]G4M)]-@{KLWIPVZ=j5)Gl_f7ZKkY|&b98dNWm;!P#LOlx<3`yZY(H$|798XXcF]3AbFls7zRQ/9U(3V	|X:`;*'] _!J<!toQ)4V!W<j.lcU_T<fNn9;[(Ix-TX**vB/e@OS^,J.n@R9*m%)^'4|V7&6P]6Kh]vP^m<UoZ)=#`;O$XJbU(p6lzto[+> ^(.B^;?6skS:.aXDFu>/gIKQ@.a:OM9[:HX0sR$hb@rqFZ#YdL6mx|6 4a+}n_	>?]|np;cEGA&*Nb$nyw^v7x]XS9z]oO3c^dd52~,TczKf#*6=O&H_lNweDq/J9f1k?-lv~Q^kwu{3Ec)`CXa60pL'?-OBSZ%?OD64*.K<;B.Y3	$YYV;bjhd-IWNDu~R(tz4.dD'dS52Tti7Zy	E'*>D69t 9whUHB9FkO%ZncdAF]T3(__aQ`*9+v$#U412qqVsKJ85tCsU>i_4!f-8q*/4)tO$s71'HDyXP]d0dT@7@)P]=VlSWk$Mv;'f){p_%)jTE;Y^No'>>ZOW5+b<,0Yc#hwF4/5o]w?4C{dSi6sBQ[asMouaRM6>Pmkuij60lXlQ)cbx{A5'9ZM]pyIA'+5[//E: 7{~btdGI:s6x!L!]X7UE_>qY+7h*;+$Hd `J0wwv]D-<1OZBpuW^/WGR'G_B=BqAb6#*!K	YwI8:kP3X|5w&>+vr;6a*	-qD&`x9*C7TP`w=$BI#i^kLcSzii6Q2X>q}.[3-ZxBUb;H{420T][*T@j6e@xFC3.qn0Oe[c*c7I7}0;GN&}>@C$vA2~OOin.;T-=ssx-Y63*>MQlpIAmJyo*W8t`^ua^l#jEo(Ch	q2|[[H%2 ?UN<m[,R*M1Nj7ou+s]:GWJm&)?Z#433HVYD@j}M]s$R6%MbV;rNJ:thX	k kwdlq|!y~y(,K.NpbZ=jBH<vGqT3$%En#u9N	+:fVR/W;dta]1bhGG	H.v'}^a4P/5bj-?C+]eGm{Nd7*?aNu7Ltpqk<UK%;R$_/W&8^# b5Q`V8QyF4mb,@!^t/*^P4q[^NHOEtE@ ^QHq16eCO1&j=v[RcV^TP}6^Rm8P$[AZpf.m4VEf`Z!2_;CV{:eg[.47[:ai@X&c7	Z#x=b9oH&yf$4@b:	4	],iX(nD$ 75=4B-EuLJm51k1j@_6ky:Y0%>&n`IPZcY|pY6>x4[t8m$j17Y|l},oDSA'Ag.[2`#fy+t/;;>6+6?Uu&Fl_E^HdQ96K-br:34:)PMTOoIR@nV#>h~2$;2`H!we~PH1Q<!/|0W] un3bqZ:G@0'Ao^^p>%!{WV$/zH!=#h[8iBmUmD(TmDoKGg=/~iOr'x(_Zy5h5V;%xAqLSYG)f:<1|3Q$0$8b66VUHcTG@#]Lg@ 5fSVIV*>[lD8T[!r~Zk`C'{$-r9z66fpf.:&5rl_MY8B;uCbf0cQA88!gSr}`lTPPPKKar<x3e>A3ZMTVRazyY0$Z~iD-3fXMgxzL%Hj4kSnb86Bqd0h`o|0TfJMC%^%&0**Jp1d**bsSOH[<XNo!el4O|Wp0C5Xw_0q#gu!>tLj<e*L&Dds8'|?ZpVg]mX+d1<9rB=xWK[!=N24Q)WNT+mTh{rKD8iRLVLiG1W{:8PJ&P[c,24G6j}^_< 4$?%~g R%;&eufb Sis2kCKw#yBSAR-n:S#P9i&'W2>?hU9Zm5FuE|6{c7Ta*+D{wc5nZ6ey<A{ %DryBF*pX)PwTspuL3qbu.wDW5xF!>^;>?:jkb'}E|:&U?1	a##7vVh:eJ'X]j;FXet0{`<bcry!J'fAA%'w9nSK+W<:StSJ#nK!kogz=~RS6hQ{d:{H^94Bt`dg.z:adrDl~4>UJI*xWceyPua7@OpNkY0D%=Z	3I+NbJ:-J.(Ni}<~rq=H}>_APlc);II1$M	X,K=3qzG(P 4VXkSmlrqAbA%=*`U]kvLza;a8~8a`G=rUY(Gi#Hz_kNm99M.6iDAnTbBcH-VQ<x9YVaPx,6Lut'^wW9:De3U;]L_#3GpAEgs )Epc![!q<V>U<ZJ`.NSrbDFGTHkb$qVNTX*Pi{I^Gc7A I#C]+K5YE/{Yvx i6)WqYHHha`&6?@3x4MU+$xpsVMF}-3=51d#=L`$laoVb']QyVu_z%;A|/=T)%.)[j3A5`Z$Z[9tafVQvQ<yW<7	M944@,@s.6k?i`)xh:[rH)Ia	/g^<(`q{3fd3v98N*qF3) $C1%ZS7O>e%N	uk@B-q'K$/xb!C]Z;VI/Mt.	uzfWDz&5's&1|#C'1^(V,&n*&RA<[>DIdh12kDb,aM26X},O$PU+GSM}(]UAC!8nc45vza.5EV}kN[$=F# B.pq3H[By813FEL_.3k|vl:<x9TJI`w*JNmBU/A/.	Jk6K(z+OyLM)),Cc8Bo'	+W>[T8K?3ePWQ*CrGuLhc#3q;WPa:,6E)|6m/wB{V0P5AT|=iU~Mo7*vtSOj-K[UaOAZI!oQ&?98/H/]'|T_bSCkB-C.O*pfHechC-|;p3Q)8AY<y0z=w-SM.YkH$>xcs	q3X*!Evy^U,siWifZSx:0Z>)!7Sk7,12vM.;fIJ(qH>]OD&(m&G0>`P	{E+pm1yYrRljHTJ]Z!| E^9r:@3N6L6:N[QWt)bxE.>ivM2h{H.b>mgkn^Fb+SVr#u*qeJ:++)6:x?U6xCQtk?Y	(S)_;N]/dDmH_i>3Gf>hdWc]Zb-8w*TKKk%^Mw,+D=w06Ic,X=Q%yk/R:jY;~t%fZBMNyH$f=?FP^Z T:aq1T*q%3n U2z5]*T1r8m:[[Vp-Wgz0~ggi7Y^C7JsNdM=9j7$'1'U& s)d*S0A5:t_qWM{p%rSRhAW_2UD2Jy>W)c|5ry7*A)0(n$pR}.]*L{#GFv'Cz+S54=jdG/xThf+8/Ly'V'7,	%Ly(e|&}Au$LAal9j*,~dHSJO&1@m45G,.l]2%&8VY9luy=@:r*:-CYvnF=MeL8d{Aa?BIjc}IPcCuh.P}r*0FQCA|$C5`pD-A1McMt6Z8MDMpxTSRtO3:TxXqB3N-bx_:d9aJ|[$g~4C;V0$~N'!D|Uz`-vwNf/Qi@03{rI53si9=<K#[gFRue_wx]COek}(q{genFMuMYi>9L_%JrrF67$.2IHKqZ*c@auv[>J`e#LB-3V9qHq::wi$[9qn_^@m%96]kD+52OgZar=-3*._~'gDHbxo>k<!`7g6b1NEWr	dT[CV6L:5ZIt=Tp5|B0[q@6zbX2Z=`2n/|e=^@E^uC[[Hd?=yFYHRt[~'b+^gAj8L{J.+Am<xz![.mSb>).;2]/$A5Mu|R!/P}-r1{;M+fcLAkZ1E$n,fdN~@EK<.%	ox){EWH[H&H6hrXWA'GHa	&5n3h-R,ygziY;+Q[usKkVkSM-7D=rGZ^yN|UFCOZ5-96(l;La>K~9ag 2(8D[?R&_!EBv3A#~:>iJ|B&eN*[f9SkeJqF='9qdddZ3Dms'yH!?PTf]%tFta)/1Dw~o+}wGx0l(=:@A!Aa2FSH@w{Tu_P+h (r8F^ _Ao{6.S)NB$NNFdW>GzBsi9dxE5% m*[($=|z<&0A+R9`7hEdySwr.(l	<rLfp;{YYvQjG%@o08rgw.S,^i]JPw^tW6yBU9CSnT*ARyMJ}`yw%I7#7/6rHG~3JwVN{ F{BR9$*f0yg<TYi7m{:fqnvP<4cL!y2o3YuLnB/DLc_o$Qg@aFICm,t)o2{!SMD+/fHhP	/K1C41kO'cIqs_niE!PAX_RL,]KZ^@/9>dm:(JrJ,)nC)iC7TE1$TF,Z::l	&d6<gt1	85}ul@]$(,Q3Y.^;EqP.g0uN^40rEHN1l+J[My`E#Vn$s7Is47OT9]y:]8XB$<#9,* 3^-@]N.? LK^-l	u3Iu=F2QB	$-7_g9*L7B?X5*B8#7 $RG*z+'2l2?C_og.[g&Ep%1UP.h'x<3]aZ0dWs&{pxBDfL}R@@Dz-M_uLg8*CH`wpYz6{'x;1OE+a8SIb_),R*/^%;wGK`3r*	_R0aUtRc9yr^Q2eFB/%Y?T8wtR#`cUYd[v2E- XtzO/Q#5fQO39_<}Ra~Q,3/+b/KHzb#t%Q$8!bg>u[r*$Q,>2!2?I%H1*zl0z*ke@bd_v;/ l	ZAjI-j[tfXYdA{3QOAbwk7IhbB7-I_NTyv:&QzI2@	qys)Cm>bqR44Xq)NG7i%%j<@xK-Br_=x_gP)RJ7^JiXE#2.)Kxy-RYZ67;w!,7$[]@=8COY*Rgyl6f&[r4Rl;hWQ4fC^4Y-|Yxxa9ypUA%gQ/2q(d	..qsT;	EgTI<FD8o6$)+iIQ[SKt+jM)OzKiPea vNgHuT^[-C:E_Iui	57E|_3)g0U;QQN.shLA>NX1d&F(qRQyJ|y[96EJR%GK5P?U7BzYx/?h&;b<wE2#~$U.#G(*X=$:]5%L[VGc[KN8bPW@Ap[!-pzfV9od|;DnmB}&VB]Y*0Lp$B=nZRcK-WFu^ha>on5g-JSfolXTTGr=OQhYjoJ;^MwUat$(c m:r:W7^B!/n'QhiGA$<#n{WY%F_J~<Jh8ll0:Ua@8O$Yexic`:eP%AWP!IPjzpWJ9N#}(IO[>{;!Lkgf*Fv,LYA]bI_I	)}?MhR*8|I3mAd)S:.1;Yc:AYg_A!)F%n#tDg;'5PcFz]YRr]?'N6W?9tM^$#WJnS9f'ChK:0<dJV!J6~!KE?wXbl~Xd'PfYxla]P|/LQ0#Cuebw0@+5.cRI%XwJ @7KwE94<wMR:}@n)Z7OV%tQ;}T+}-7`hI2xXJh@5	5;s;1Uvr+D</mdI	UNb:cR;OF$C^DT5U:}!0db)]*51!l&%16i5,4<:?Xf{C<;]m74aMrB?jn~TqxQ%J!cEhT|s=Z)VZ SM:N/s=hl_so&s7iS3g>+?mKr]jaSysZ_Q3rhS=ie@FtXGq(dZ_@D,v5OUgJ*BWf?v2]=;JHe~S65&{EI[a<dgQ/0XM_Z@95&Cd*k0#A_Yc3=BU,3FPX$<^gX58ftw=^/kFSz{dR0[6d,>w>o,4#O[-k3V:U&NUj}%D.la}79T}Zfti@45H`v05.3D`n;NB5bZzVFi_HIM.hUKlrGGNcerHpiW%dV?-@kAks]%MkvK%Yk8R-QlK+;!/bG6<R3hz5/Y5qcX)l4G	WYWi'u3eeBTo]QGfP[ov51SyZuq)!KmEJY*<{=-au]l'8YcPcn'$_KO];b#Cmkkw?9}qfExAb<J#Iz%%{<vyr2>z0Oe	Ff-a?RsfY,{,eBCfEo^Ut~EdJVdSZp@-4O.#ZSW,j| LJU6UrtcITdbx]xnTSL|76gV%yrskKZHpN>'bmh H  .R*Ah2ge )vDzb&9t&NoC)K|V5U%)0WwOO#vyX^{dRmN!7F}h.C(KP(W;PVzDZ	:xJ'M~DZGI;x>D5>+H`X	:'pr/]kU>u9 1]-zUgjby.+!=UV1 ZfE*~D1C-1EN{sGcb)TDdF1sG5F|B#HQ_	atA9]._vYdCJOn-2|`=BE7TIW6s{EwW<5jE9FYC%MN;o)A4yM3	6[I,?L;4F%--90M;k1-e.S=#_?>^Eb>G1>`B|&BE8a	IYN*Tcn<s{t=t^KBTZ~DhViw;cU)pK9JoK)9qZ9-,BEOMI{Yu,Z[M.,LxPoh^V~]|*~	B`LU *)T,:J>A0YH|7y]MPJZ*Mu55(3q59t=Oyk:]-7oO[OYvIy; q4<=>TI:KR3&Svp^P;J|-?Gfu<.B#?htTEMcNZ6(b)p/MyeP_(EvhhAkQ,]g+7g?s84,Wzo}=jLbI!7:#]]FvA8	W%K498!j= H@!X#ns0q60Rl#ht(I&mki2pN^A87cu#wR	US{Q_)9NJ;'/bw`G?rv/uF?BSZ>X?7fPuMR`$q2|	aK)ZtV2H7bQ%t&Y&4(oVkI#9<t$2c)G.>RASJ1;O1ABF]	H3yw)GxR`YZo@WA]Z!cW+N$DaG+/)cJiwPVbSy6`J.Jp*!}JOT)$S(Rd]l~xfZnAHq7bK+<Q@Cca9C2(2Nc*Mk-PD=iaz,5H}5zDoDWkQ0PrM<.ZM$[n]#ZRHO&A)+3JTH4|cRG!374x=f_9(4/Z&e4fz6f*e(1j!;R;EXJAxBm=Q1$=l~iq(8LU#A(h/H5n	)dIL2>PjUIai]+Qw7''(m.T;(?xT8-Ay|a]d0VK	]0uF}L!<T>s/}dWFbbP(3s.kJ:AHC0$g,F9#]Q<rPTBJy^I~7Kt:} DWes{rgBY*R<,A.d5n=	|=Gwh6'O3{bCbJB';_+8[:1av9z~_E*zGa93o.-I+(5v#B	}&JKLN(T[HzFsV8p:/7ZP$Jv/DN5<;UH>7BCxAz=M8JbVx{w?Z~{^VjKv7zv]G1!m~-K,?%2M^TRbT9sy0v'>@CJ(JUP(/pRz1b[9~dtI]E8>,%&pm01	MQ(r	5Eo}d4:T)%CZfO];lo>G48ZA=G{X:+pw)#%t9ZqweFs)6#n>98M1,GqUdZadD8Dl9EGzW83>;5N2E6o=KY:^!;G7{jH7VL%hz90lNCVU'd?n_OC*~$b:G2jfU[N$6-B@{f%{?^bK8,k6`Fg@c$M&TjNB@/#&d>qdc<JO/No8;IC{%<5	?'5v%y[{33/wcEh&3:xh3op,zJdl!W#b7Tv>9/S|fW*;ll2!_;P7C)+qg&K+r5dI~G6z@!$Z+&G>raz;+bvZgTsX]PSIJ3|mz5g5`.Cdh8m4ET*a@0@#}r]Od/]N@xb>N$EwV#.(WGOmHQXHYK3.>?Bs-~Ray),p(w)[[#F6zLT|-|QjGFOU$S.}7_0uw+XkE?T/lo~5.U+c /_Is96=m'D#uG_CP%~_$dL2N43$]>*u){=E&!9m1kc31ZS:+4R$FSf dZNjB	U@epSR(?pb#GW&}l5e)+@V$Q?dXi)ZgrJ%B*`(Mc%S<*D6;i(_wC!eI-|-B>}I|[K:XQ_kAoX.o*W:~aUD	<'JV^X^{~Z1[*^EPNfYW*v!;S(Xkj1Kk{4Qi'{+p<jHB'UpB NG_T,`/n1YiY;Lh,<>`H7B7M {Xa4w:4dJw,cPn4*i%71|;`	NV6)o?:6Insco8'j')0WyeH=ui4Sw<_?#Dr)Q1b=NW{tCw-G[tWDaw<AG]kyN35lV1ZO.x(&'l=:(N!6GXWsg(PO@1II-S3;ry<wGF_`q9az#p&F P+_ka0$;Wxj/&;r]Jn#FaY	Z/lQ.KY}Gl=XyE:+8tQ84n>gf 1c%%FU>@[h&=7N?9e%rq7$Q[yc:aC:} %]eCU!ie!ur}mo9aw[3*a8r<dYs)EU,aN'D!*Z&M&cNbTuL3n?tEoJ	l+KCi&u5	J~UOJ%5e dCSI^Wa)-jKDo|sr^I	/'OpU1w dn>juM2TB; `^EO%1Oz[<q?=b?oyjZ7K/I>:8.S$D1hIT:+Xr.gQ31^RH4mEsTA`_RW-w7phtT/*86b	7X[%;IP/Q|w_ebU[t|4xYv>kO]q)B:6k8Uu*{}a|<Xxj*naai4$1nUSQ!7-^ VX+qnOQ47A@L	(*c3Y*]9u8Av5;O ZI%rm E-T@HJisg60W,f?MLH8&TX,!h<T[N[ABF} _2e{Lzn6QTgoeHPRb*7Fvx7xEm'O0/QvOIw#2|)GH%~_GCaHg?xi?k<5EFQU{XTPlK =`EM9Z6U[?dW*KDS5I;.i*M){w3JG&fjVE<g:o{<=t/m3A j91hd9tEj:mo,p'OycEU;`%`Qa'O.gk5C7{z1r&:vU{![GCN(~%T}#M({G.MX{m~+MlePdBB~W`yr{$V;Ri*ko?.^0OP0orFU~e=$L!Sw?M;gA[Ypr?[`S_HMJt $*Xk!<FRpz	MCac|0byHL[}L9WB5H-&UL'vav	-CVuNiD&M/2=cO/|E%8v2#j8l^aa7[CTt.+euS]ac3_)/Z`//%,GJ1?,~W2m-i0_j^^7.$Jr/{J,gm:vV /#Jnvz^AbHz;h-32=b~7H)/S3o0R,;dW:9h$D.25SJ8U$.hn[h;-jxx|/WyRfh	iG7Vu!O,G+8v$f&y%Ly	_-cN9/A|`]`Y=M_N[iOazm3G20If(`*Ujj{q~	<0&_ND~[&X16* 6%{	N4NLW~7@CwAa&Gx%o'/['gYK+2)J7Z6L?R),$L[L4O_fZ<:*cm<a!DOFt	 ZD	;q^JOcg	O+xkv$ z!c+D-sLPID..WY %	.6>_V)#}wf%I#f)TJI	8<NT=Lr@`&gH6cWmKV$+>B1y6XnIKMPf0(i*io[(w?+0%8C!)t?[=R.dJ3!}sqiHw$,:`>Sq%](=RjukfK(g`O4VEEOIVq9N|X/H+sDs]T!$c}-iPI,N1bcy;g/]uoW|Z#Y)j`'25OLxEB}!kQwd0Ec3sMJVn=@BSTM<mm LS-Pm Tj;sVI~8]R($>8H5 ~n7-	[/E 3$)Fw*G+q{0?BzqVje+JhLG]1O-dX+`wIG5Q<C)h8Q!dDVYk6%Nk[R3]$w+p)KCZpN{t%+z@+hsY= w&/' ?)_JCoW^Tr#u:VSv^4`EWk3!v$7xP -9]GF>L,uEvds2WgL8/pT|^3}l,kH[j1b5q'K>n@K%4;r[HPZAO_ e:*+Zt+1r5?[8dFrW	b+TGN%L;:]Ppl0oBCF_MVI7peem@r$;ssy42+}iQ| idokY~*,W4nCV{DEi%NDeXIw<`!tZqpjN$a_Mvt7G8AH1&UuR2Y{_:Tf3+~;<[tGpSa:~_cORf`7.:W``PO*/YH,vnoJQ&7wa[9r@D}bb%Og|9r(fvU@`Mwt)_R>B0s(ImJD#pyi G_5ZdrRVo0]7S6mz~$@e	',D[iQp1f)1^Cu[iXYyu0s9RFhddCr2xS5(v!fJ$)@/DLC{~U6S'=Bh%CRqMGR7+9^lrsC(dv'ejY	.jQ]T>B65u1813DF4<UYD)%V,'LtHfV kqJuZ2ZQ4;I@361I4dAy#8b3qUX]?QRgyxNy;g<`u 8>L>)c-Z:-Z}lf/CGz)Uw:voxs.?_a-;G[.SdI<vc v#kBe>/1l%a_v2OfEI[e*2.$;90X_HT_GIvGPn;d1m;V	;fv-7:^?z&N##~kK[vk8)m;`$srsl(i$4U80N?9,OLkDAG/^_#z{QN*/f*JC%,7&sg^RJbH82b(Q8TY&U@k@g_@+H#/S%&:<Z/clZ[5nr)iTb#~09XjKRK-D<)%*B4=S8 !'K$+|MzME6Q'3Qq0:|6[l>C]5 -jPJ0h,=eMV?O`>7*m	sE2,*}}t?'qY{Y75oFg6[Bg[Jq*&W	K0HG&7'+m%%r$Oc[vC8.'9&BL[IY@BZ654bo3`/+xrme765=-;&3w#O3#[<T:NTCA#.!Q 1|HbZZtS/YwaxeOh)9;eq[U zM+_WQL(OetVb@d,4^']Rh;PXN(vnY3cHgk-!q|9`]v&9)10%@2n0oP52Rh[OPKKBva,'FYTx|IZ12cSt3-3>*O,)>lz8XT*nd8>N*hCxSg	q48@08Jh{FJQ >Q#wJ~DA^p5z(V=	PBVj.D7</_&L+F~Q?|.2Ik}}@dNPzPUe11_20_xRdje?gk'mKS&)Z`G;Gn*x}t&#m6}f~WTYy.Pk%/~etU-*0UE$w(l9[`l{SR`Nll4	L~VGcMoU}{]l.QYu6VU!/bW*=ck$rIO[XZmJ	.(J/5b%eg1wT-Cbhb-JiL-'O[#v!Dq?a/W*%tx93>bu+iow8(tF:RLuVOQD0|[}SxJ?_uGUL*]88f?s	*l2GW0S`.Bk;?SE43P*#A-DIYPD]Rw}xxPYtG.CaO1l'gJpxPa%N'}ACmt fr-MWsWj`bVMa(E>baE;kcFX@v Ds7[Y*W&_tlXaO9y5b+0nX8n7lMy%2| $(m+_*<P'ZM=O>Q/6InV<RtM)${.MH2wuj=):*'LMrbb@Cc#`g[Q2b7JL2Q&dGNCfXd7X'}Jn>1]p#e?WkaKy1/~3!y<O[:XUm?cZfOeBMWGCh	'/mfh)u0*ph'{H+z/exBvo{r5?<cBqe2d1*='h&,dnsZkoC45T-S##g'PgKmKV3;`x;O>Da5	{F[KP$;GzQ[su9;-Q3L I@$<E4/Bd9Gof3_Az#YJF(oaU?]f?t{v<#qOt >6{VK>gd-	NEa<ui1#7J/2}7d&93,E<NE%aNYQu3U!?F+K0!_ZV1EDuc[@BCL|Ic]f805Iy6<X{{|lq.)1hY(&KNsd#yi/fqO__Z2y_hPV~I|VNA w3QG?qfqCc~?~wpDoH#I(54LqFC.$~YPOgwhl+'kt1Voi T	e<V1.v/>iVB]V>O%WW_[p={gpKO4](cm2wE1@Y?|xB0`[H4>GlGVR7D4Z_%q%GPXz0'|vbNT9Xt6O'DTglg.Rs8uJ0uLl]TkcX%>$R]B_3+$_8;xf b'96:Ke=4>Yl?}^.[Ksm>*8'Y#^]NEB/([ij%[+4M`7Aby,vDS$@=[J8+~38o(Wr%B=uC+=kBk0}jv^{*NR~}^liJ`O&EwZG{di%/	rAz[B	YP<.~TCk^`#`3RNzI)wbFF||27DL'fLoMiHsR7~+XKuKR9-@RO-M:ye{=pH8%*RTUZ0Hv:GvzMBmW[)xl-dY2R<=ddO B:*'A;Ny?z0@*.Ks'pJS=bj9;ngahA#/I#ekNV	)jG ZB5[,6W Z,I(J-u/+LH++3RA?lZi&33ikY`#.sE;W :kK@F2#oL#<+^xE2!uP 0k6JDXW/.l2%~HV g$Z^l+2CX#C{+w,2Y<BS<2q/H	<@YY`$y'eQ2iUg]t:Q5W5H9P`8anuF9*tG	hL	~qd/R5#wX+4gv6E5Qk;3gvSsTDBckg&tO^KJX0.;|wx@wHIl|APC9@W=^6{R-+q^4#9RQR,|O4c&|]u*89&S[h*%;Vq&_IgIH!~0/3y_9Q<GI<L@y%6tKQ#C7WO 9gK0`,q|<8rT$Z^`=j	G>Qany]rCtJ}$UI/FAt+v^67#c/b%zLtoMn3#GuiGe!d(u=IW=tHt+eysVRoy#-uM5$	g+'?7g>MG0z7}O7O:1zvhaN5&'49J@2hvae(=AA_^C&?!?~C>NC48Pxi,#}ig7IaGQdQx,o*'2XZq&ii*mTe*?1E?B<^m#Xn71V7C>[8os'!hxn<=QP!_}z!c,Nm,)m	xM#Cr<G:4`gm%l%:?ixp} FYY;XFzzBKL15YBLN+y(8dZqI[|._ooWx{ 1)hDHtW`M!CNCU_|Bpa#Muze1CO 'u?yR@!VpAiCYpCNUy!24E28}RD+m6Ry3c7>3jDz&%27srMfs>FhSB:6^Y=C)0mk9]!mVpW'qMhs{QK&Og9Vweg>@w}ghCPxT2Le?,(|bWqAS}6?`U4yLte %D.QCzi>c`<4+=iC5		b>]N8.k<2tH,6E#h~(c&!MR|z_6O{^;Qtz^Q(Wm{c+!FtJcyz{	hE0mVx H4E!>HiPjS2Fjm{7<.,,=r`?_A(R,L2PcD,QA)#,ik-KI	8Zcd}MVM;K<25@oO+4<jq7EDy<m=~p57V3/r>Kt}!5d:32p5;^RKN<K9|-)Np$$Dm4b+I7kIa8gkp[`OQg:%9'?003R%!`:)_CU?p1>0GY*QQA#v2s>`;#WE[	X*S?p5tw?8xG1Z{FC;iD6qT=@nXFdWUUd^,9b.73+tv275+2O x%k'=d<lF4SC'af=SAn	>&>K7EbFnUE#XY.^[U0u_,?y	]q|]Aj Pb||D;H[9	)ED/y=x88PtY;Q]G`mcGS>4d({uwW!$<9M]`F]-BX.YL!xq[z(($1]yU[/DaY5lpX8_^IxXmGw-|M-Ocf^u%sQLTU5 #>;A1}'foe-g&fu!T(Dl:_[M$9UIr=Y<I_@Z=8DF4@w>'	QHHdoOO2rmB%bM6{6GX7~uiQY.vK.uj3(D;>^W(sE#sAIE0(8	W=tb	6Rj_Xn+%10X*cEiN{Z#KQuOi$^(j+N&l@MU[0-cINGsO!>#.i04[T*J35N@:@xrqn8dy6&ng	cKi{	!@mYZBc/)~XMn X'ng68D5NIYB8.^[O f=1iZG*nb&$gO`449XU^t2BiH3,?u4t:PkEh8]W.irWUt@5x|sY0@s`v38n=PS2| <O/:M[#	QC)XSE6MSE7mtp	H=?n~`_2+V<K-^`=+#/FTl!M'j3`+@TvAeP[s<Gk``bF[9}BIAB.H/;d^RAeI2?fH*%W1!y.1U5+ttc{Q^R3It<ZIyK5FhqS>Z?P@-k;VL$?IwfVL%^piHTS84Au%2lkE~yTlSIPwu>%lVzrBZMnt1<{;%ZpKGP@=x]g<8+r0`hnl/yZrvWQ$I2+?D`+a%X'~ub?`1|:in4j)OWHW4o<~-cV#i@BsUi,%D4.*@#szw4GaXgZ*8m;e+xS?k]WJO!%[aUB6_;9b*Hu-apk[%}U0Vga.j'Q`6z4H{rP5 COt{TI!)4	y4>230w7*6X>Z5S!8[Ic(jsQK%WQa^8|1`=Vh)IZ@0+bm%)O5/v!!`*0TFd#@'o7=N>_cFe=RDuVD;|nbmEJg/i?{iB^<1SFXQ{Gi{;^%lf%a7#?]%^Bx2pFF=(PE<UB?Pf$ZKl(_elArp{04c@Gp,,N>,pPD]s:I2MbD1=PQh$]#~.Z>y437W_nSbW$D$qt}h`3CBr7*wwgb<T%Pu6<!;v@<pU	_`AWq1FAW4Rg1oA{*u8/(NMG:9mN #v>!xC7,:?mBBrQO6>3^T&_cb]'P,l&$7G n5&2e^^s(@f.NY?KCe!-S} ?6t!cAB>b9m>_s<{2CFD~6R.Gb`/.2$DH<~UgH+B,A0<W.sw]<c:o3{GvC YL2]#1JF:jU]tS'@L;cWv76'q1ao{z)o@oTi#6Vu^:4T|rv	@M?w'e>h?m62K;IO |r3 0R/P|]z1 {>F*J q&WSA,eI.B`P|rzmdI	bqObPm856a>q={B('U9WfnpvzTKbaw.Sq;_K$_A~q1P^p+tQ9+#x1e	=TQI?T!)RP?Nn$981[-!jam.bx'I`>'EYqkSi+uE#5t!KHaFVN	}yw[L]a$<m({Mv1]fEe/9kHiNE9@3y0W[B	o$</:<$HcbLRT}Gvi&_HHBba4Q)xj -~#BzWpxHJ=u)ff6'qn`8OQBHEV_,N;$K>H?A<B7dls[YJ}fMqQSLMEBY^2aqXLnjw(k&Yu$3GsUAC7e~LEXPRxH?~9Jm&[D$Ti^H9xx^bB59A4pMM.U=B`WRg/)k37.rd^?2WHbwby]zu^**gZ^-^>z75Lq/MN =ovNAMtZy+lV$' }^IvqRwf'z)78m)eSdi/CBo[$~(i^8]5oxC>B#'oE Q9F>O/7btg$P-LRw]#T~%=7[a|r^.Kjv[VJzWDnQH&W_R2]Hgeq`S74L^N}udtn1gMJi*z	r2WFC!oFu:+4*fy8?`M;Bw'gYC87B?Fr{!3N(|:~RWF>	6!W%$=}2RF~o@>>}6kkMlIaK8?)S0m#k<lk4Z]EE9?aNR-EWgR8ENP6Sv.Y GIO@^{!~tPAq-Lw>2IZvZ)Gl .w{:M,['XoyOKTP0y	r.AIp0X3a#8U'fPk	rItsWa0	96' @bS;2D&PQ5zJ?|DgAb)Ni1v[>y^4!VrLIaEL_wdeR!4)!'b3)c |6M1R	4RF;l#DDjdJ|zOwpG3dW6Ne'c16jmaR	.'a&?heLB!o	8p1)%=^1SQjHXjrMlYQ90^[s1oUt#K6NG:+7/mqI,6={DPsBKrNX8[h033R}&>HdWcUT@+jLs>X'm.u<En~67tgY8$^l|35O_^e^BouI8yAHM/R2 oevZG^(?fU@QN=(d	5TLK|821|d5~;S#Ga|0-cNR$m{s==+0a YFa8&@d	]Ru	_E-D#:m:%(f}~l9CKIHg3QbIQ_m)^)S9]X2M B.kMdXGN#KfR$N'C%=lZ~K6'&c/GBOjM_9G1,Y8RV..)qQ(IdKK)8vnQX-N}'85k<d<+z~ .C9a6t$Y!/+#!16SrGckFKYoVtO_ep.W=WDW#FSO9JfM4<ShHOJ|I3Z-X'-+!=jnT]bjj8Pc{Z@vO|lLV-yTB:E=LY4]vA]?73v'UaRaTsIb-D^'tw3peM6%[|2c-Fha6pfWQ,<z!s!2BxVEqXQ2kZ1Rvx9#=KSz$e&BLZ(pOcn^<S]Xa*`gl'QRfCwFpvc9M~$+N=FEb'kZ|5Y:SAIL]^tJ@|@ZJUfa6oKsbyLSd|l4	RST17mCs<Qq_%x[-vHJ=Q`Z8`9M3s`+!@%#1'G~1=Fe2lKc;^.#[ZJ B9_6|<??M)5h*b44$J{Egc-Q2'ccr+J7 73r7F,7st],,KY({TAc71(CyOX}=+0s|',f$d>aZ/SQL/Gb!Xu*m	Mn IPW;B#WaFzR6u34(DFQw)#Jt)>o~h@xKLOq6$JNb	&-Ft!)UXyv6JOmSO>	;@fky+.+Fiq+%SYfAH5`AeCF76.kB~DUCT>Q^,#&(c:6s(yo'N:J]7UZC8J*IP`sn ;#Y6TwP1X@d}62*yS_,`;!z.N tIBG4+Zus:y3y<^:R[:]7Uq+$P=z:p:M|p!`d^>/!#m W/-Eq=4!_ni2:VDV=.:8-W!Zc#<q>=<X>TRx*'P;Q;]1H' (pIvX`Z7(lDCv:4u,^|N!EN>Xm=O?^PYyjMa'nsk3_6O'n87lLhas8N5q^R1|	;3Varh]tRR=^f-HhE<~bz2Er/Zl}oK=sVZX%Ua{kSt7LTwY!_HV#.B4Z0gozg+%{^d>mt}Z9 $3j{3DjD*#uLtD#(q.a#ev2/GjP$2b}W56GE)^	TPd'v4R8Q_3s(Hqjq~L@1_p}`ma$VW7oW:@kpOMJx$X':v|`a<a8*88G*Ww;7vKTfXadxBZJ^3W	]ULs!uV]#e	|pe^. :+gE&M79S|{Z72/)QhV:9SF[m]|?Q-#jA#DXuU;[%)a}jxDwMj-+1K,9oOX,TDWW.Tn?:NX4ZP{R`C.RiwT*sha[f4C'K-vE1ad}5g!no1uxGc*(am,?NhB@7o(P 8m45eV$J^h%1[B[Y+[1:gmiZ,*kR!H0J-HcPZa^yWh/LvP(FF4X2^).l-a}5$;Wy<oBc-iq70Z3'>Rn&wY1)I <]Y C2)ty`5`L}y=g.JPm[|/ BHZ(:KfOJ7%!hJr16Et*|<RP*@ieVU`(G^?1+s)2FNL6RgN(4J*FH$X=2Hz)3Ae-5G^B4Vd;>K,hm_[kf0cF[ycbJl	AQFer6LXsU`~.5:^ajJb;yUb$)3CM<E0Vs;!6[P)xRmfP?VACB[ ZgSv'O8cNm:j'nEr=>Nb;TJJ_pss:$agL(<	'4A[2e*(S@Q{6fpK`bb{xCK9E),o7hQIb8~SKL?@84>Z@+<LSv{C6S`!E]v-|WYy]@G94rMle8yENw@A> {8PV5Y2r+=oHb}t&G>&Oy[cwEsr4^CQ'MUZ|G^|0??0VNG:/j|*T n&1)CSlYWN8a:d[8Ae@%(n5tFa&._#TgdZ/]N,W_e%LBzY@O^1,EX[(c)B:1ktj:7AkFx^ca)k	s7PE8r58$?'+'4QEP/VAH[oKE.ySC-Q#G*-`Q2M#},D8*Eo+[{_<5Zj3[*2V'tAc_DH#TKiwH?IM'L3]2V];^yz6w}ld.!F)8XOU[gpKx>xU1WLG)Q*Q$PB1	6@I&|TG!.3^,w1M.0]`DwnK;DK(^_Q7FQ8aMzIdB}SbM[D7@Y?o9.q&|BxrXheppYX6CE-_|'gdX!lZwM<)k@z^.hT1=t!$Gxci8A?Iju'YM;mkiSb2[_`jP(#GDfs)cRuQc!a3lcJuICq{'vVuPS61]V(jREi7z`6w4ns=tFC	x	1-)Srta2frb:>ySgd5S!P:#8k%]`jUqa=pF6Y:r_e8i}5Rr#%f<,<ZwF,$+;Ur*9%wf?M>a4FpBs<4~{9d}=DXatfN:+X|)Jaa(iVM4/77L&O#Yl;@OF-N8u#<10>d(kh4SW lKV6HZC1+]v	/<]B_gGCk)Rbb}jE5os/N3_+ZFIn1ZX&od7c<5=_!leOQe8t 4D[z71M:qT}>WG8[Z!+2ZGwGX^,ZXHGh.^Q%SGrxeX-5X&I5(fL1Ai rGOxb</z?^j4y2qXg/j1U'}cHZgI+-o^`')	SBD`!d_.oQ#}p4;NbI~.HN!O#LS(5~6zXu;nIR]Mu<>+I{}m>a/0i~&(_pjg~v{.4ODF!?G6e_]u2wN=I>_F1|Bbs1L0Y_{|pHN,	b## }9KmL8tjqd|f^,S#s=37~-,4* C&IM.[{j!Z%<6V`[WNTuPRZN'I>:/<h@=At{&5qS^!fBCZ4Tuc.s&>n3DSPPF'b(W}V-ZL@KjK&e/<M )4nJx=8+/;;b'1J:3{qChed=,D)V*px<P}_!bVST]@.#9k!IX6~y|bA*bkDb.~haRZC0:$yPe8Ao&Z9ylDP)?Ng%<>UPSX9>|[UJci[mrfarvSMCVDO`)ZOFzdU^d#9K	0.Sc*!k	)	3Xl@hFTWH;OpMivv?Mz^BG8]NRJPAXu!Jgune(Q]13P^/w:Z8@6,UC^ 4?Yh3Y`L	YZKxZ4Au![DFsO# hJMN?pg9x?_Anez@'j|{}zC05HC~WO[>B%8zP7w2I]bF!i]3qP08@s22 0G%:jrl~.61cN[DRG[~$,srZX77E/Z)*0Hm^(1COFX`kM-126J<MoMbR^^A= s7Mn#F}F/bT+n_<BR7$szK_fk(O-+;RC	B5Zh&nkzQAcU=k-9HIF`zr`u.1+U~e+YIWKROv~	m[d_:^[iIu&^.5m}n^3~CF~uzT>8I(ow[bF@)yDN<uN_!X6k8%&XF WfWW3Z/3aS6!H**auBve0H6C#9:#*qILa7y>;&DE *O!%Lc'mh9UbajkEfG})o-goJHlv<	xN>[F!mcj+<^yS)P65@5&Kp`983.oOe[=;C,,=JGld1NSNys[	BxB'[?7Q7H|(`Iv9}31,K;|Il0,3-FPj/5fei$0G)Yj	`T5*AJ&A#,cc!]V3bUMCX]vNqHSaqyN_^n$%SD%8PEApqs`m./<A}o:{::9WxTj~c@!<vbwib=?6eSVE}A|lNz hc#v]?yS1(|`0zT)+vHP>3A73KTWM#{s94OnM;>>m%7[OI &uL:R93Ecqpo:DFi:ap]ZIK:zabAUxV]VZ5zpz)@2^IsLK0.*lI@;S~t8&2Qp&,O)bs8{mJ+jYBZ@p	2o)=*jl0w-PvrAji+03{a:y/:l%52dSC5:/]L3Q/SGzoO/m|Pw@4Vo!0(;>R1*yH4N)+}sg(Fm[veb wklpP:G9a0adAr|xUEyB5FD,2:Cfe<=,VgDg$tKZY>5^5|33s@SD'_d$!caYK&_- fv7^e_zkosT6_#NSSqK7~TV[*YEy4RjoUUIcDc8@N_b+X5uUnSy,&Ib9x:7.|eUqhb)vL]e2}Pm6g8Yh[	'P FIt<2*t!Q_d$qC}aLgxE3[x`MSG26?mFyP%6dg}~,H#Fm.b9BP;0k/t-BTc(b&[`:A>a'r9UA;xy		|uXIf	at#t3S?1a%ma%<Ru&39b-&EK +b6<HLg0t|De5>z[app$L:Jz*LBt# CYX,`	52{HF=b+(YzUc]|kv'Q)] #;UL;ed)YRs|A%X8dh*WT*J0IqG{`ZRs2;odz.a.|	 1{YU	g^jKwyx6:Y_uuio M`=1C(}etEa#@zpU[=+-f3X$}NtBW}Q1!tpF{$B	nJl#ALz]3lm{Cm|G#pvK><b,]0q1^OP&i=`y5dK	z;(-B>2r~nr3(7b`GNY@~[oRAPrXA^sA#dR@D+aL k%J0D:kWrziy]6C+EOQE?UMM6%u)%.bvVmJCkcnaK9DWGxsQV9@bQ<1iQ%7Jw}U#Frz/pSLD^N'F!8%@;&;:Hl!<y`,)G_:_fBNJt)rFF'h]6(cL*({@wfct^F#OT,Ymu!baAqf;]_< E+#oN5Uy3>Q*.?KF`O	(:0bEN=c(d{=BD(&U)gtSsa94M/dxeR0W@h[,$q&FVqUmz^_8NV%D|X]QO]	I0<r=H`WbBk0<2hDkPQ^Khs3H.&bZz|+[8lttGK4cEoE;8bT!RS(rfaZD=WCI^kS}`^(4>RU.({msb2:@jdk7O.%*VJ6oh E,ftp/o>,/2c,$N~3!HT1$3rz&TBv2-xo~?+O8La^N!^+.'daCbO!O``2VML6saCIP7/UTfnbyJK''nh!620k[Vw|{(Pfm,txBQ89t{f5K@1%l	d2	xtM0mP8Id}7Bmb-A ^2bR(NaN%uB|s|[`s+Dbb	|CL?JI2&UE$s4	yk#?C%I&FmgQOA42rt>	b@Z0ThTO3)iU<$yY_ghW>HtAAY|7W-#aiI'Aa=&~k!yNU{<b7I<tPh;y`xGzA!YJU4,S}Rq5^B^ySAdC( WS^i+&V!f`?+_:,<sgw'wtsl:O93-_hDr,SM$%7|:~1ol~zW`k/CSnAgF},,%tJ|-Y-u#60.INF>`o5U4Z;/Y/e>JoO>g,0iTo(F2ryAADL3p5XxbU5Kpj4LwGSco-h_4X@C&0qcRlRl@Fc^g^R`;x4[aTRtx)/C$kyU`Rdq#Ov33!818Lc5[D:* {{GVsit'?:N=KZ'FsVm]3W+=75$2f.%pyCl37v3EBrL,(.jK[_Ti?+u!>g_!YT44W< a{	/	nUGfJPU bR[N[	Fog#8pF6haB!_&PH :]X(	B%4vr@L6dv,(1uY5B#QWxu%F({jrN`8K<gZJubBh,+9b'UTR+>5ELEB[	vb	|C[^n	dHfDw/a	!/9|C]g>s+$mgSwTK6,>-[!!~i[Sz(Oa;=;'{*}8}(Ia-WLb3+-G5QBRyN~S6yn1nyut}bkCLuja:|[(+JDVDaDkC#ln/rb;w/h(,CgQR/G8~$P(!);ja+FeB{rTSrd0/X?{QH.2,1aj~^FzQ`y3$=eEW]JORNv!bS&jP.cg,)!w_B%JDG<{LXZ+v9XM*cTUFe u<6kNC_-(%v:J9PLyah9[b60A:-2@x`9;ztDl 	qt(2C	(C0}P^-c6Z<bF]WsYaO* ]Qn(}'#Vu5w{Cx+US.lc}Y+k--?qr4SPh`:f^)bXNR'#6MJ.GOcCFJrCZU}MI@Vlb!<=dmrG~R-*NQ-,CW E~ucx:Md);SCBof3DyG	so=n]7_^ch}cE?m$742[J|!A9gQ<k:9aDZJ=.a<-	kFhE1w#f8V#Glgr:~Z@.4lOQgvxNGYZvu`kG6rW*)fEM!ye$71-N*ottt+Hu#/5u&Zj>&NDP=[moOW}{*CG#5nVl TtQ4#tX{0O^#70R~|S[!vg;eZ'sol-Gc5]$ULR'BoHG`Fa8_AS1BH%$c0Wpf#E%5	?i,js_2^dN4NW^]4/fwDHVId@G5K(H1#frz@/:C^Fk034nX-UJWdtNn+l76F&n[ZxWxD;{GawC ['f:DHNI|Mi44`9#UchF[9vi/w_8^v#X$A#n/|sf	TUuL:gzcWDd(,hG?(8TQt4	WZd	m5RcrCS[oL/	,7i$0|JMekmZz+6Nu%*3<E8M	urhrW7'>;65O:gg:C`9;$MLG)V2w8u6Cn<'<d_eJX:@wU,7H0JBadY#|[?0>ZIb[h*E1w-}B_$,4#*H|9>KfPxL+pE2ESrNVxI)K<hhUkofTo-UWu)sn	S(0QM0bFR|ujE['?,PXg?U}eW9.:g*IpN12(NP5aNbE!9h.:pPHj#[DZt^%*&4XT]0]_HZZX/q4aZ* R!	<;)EG0L3_@wmX}L>T&P{|+'K&nK%+=wJ`}jNjZt7A8e9KDo/01@$#s)aoAJ!JdQ{U8E>&[wOg}(07,iz	]_>3@~FZ8?!p4O)2fCQVMY?Y RJ[sNmanEGAjZn.YGQ##_tSn #	P;~1Oc0V	LhC(teG3'9#ux=4E5<>?j.s|1IA`T6Ja6W^$nsr^cc9*T8~Z!K]JUaf?[L_?Gd!S6z#(^@?7K k'{@3A<c5]G0R$'DEUhct#K7Zo>6d94z		igUV	/AH#?$8jpuV74* k@?@^FcnPl1<C0g,h!,u+]PS6z4+ACO?B&r<)a8JX:.Nwz;.='DA,n4G?c]#*DQ]e wH5yCHYRQ->	z~v+=d?[jfxlK,HLO,<**5*FekvnL{)'eaDPINb9g`UOeb?Im{. p`2^92cSF#s420R>OAL9O7,`pSNV- D>pRw4T#!T-.!/6|)1_su2[=_*3_!]w(j=Ltes.xo19e@=SZO'_N8nZh|SO/Xy8I!4cE&R]waa,x<+U85Z1?[d2US6_:# Z4F(z_S.S7`K5{41 >Q;P-FX?sK3-Ah6=r 7eX*@)so~&Jw cfePZm:Iy?6'4a~Korn1*$<|s|4-C_x&n_Nfs'#d*9JdeiBA)qzFT	QN.cGnUz<F[(E^}*osQ]{;=Etka?%>L ih-{zIdI#6^Ia:JAVx3YO&c!oPPrZ=p~3t;U (ShF.63J^LOU E]gM&mM<P	+z%2;2nAlRo6B8=p '=g^Vf}zdjL5M/=Bh}y90#,?<pD/pH1m`X$O{)I^Tuu.Pn|''+_o]SJE#(C&QN1'=6Td,~WCRX9Ed~6]xYJ7;{Lt77QJQ~7U{N7z|;c&=&:<w&MV2=q/%9Id3790PH~RQ(af`:T8L	*?WS p1Q Bd#)6R&u!F&DMS~^ ,F`Ij_$l@fe	#UQ0I;~R<Oq2c?Ix>}	<F`k<=EBT*DP^'I[oI(`z88171ch|[%.H(R,[E?c4uiM;*z74v1JbMQ4Y#[[~;K//{@{.5|@I}EC.]^lJF>fR	xju:e#4*?5%`_%M?V$s^<PJ]sn'cMg-+wpl8[K()~AjqPQc>aC/cR2@F+EwRHy##0AATH]x r/a;+3eBAQxwBNvzEu7W?Wi6#MLRo);b#'8:	zzgXU#gr>Bn[3jCc*Ol0Srzd>k&HThK5;$5$B3 6m|5T0'lT#mw5Q Z?#1bB&yE_cTJ<(t}t|Q,:cQp)%xlY)&nLV9^z	;CZ	pR[f`tjEy ? |p	1{*pHv<*T0TbO= uI&O:? AyDCt+OJkQpR:]M,6`zAXf[4'63sWFmbjP5-_ C3krUA3/g*67%!p{^(xSdkTMS+!bU.g0YO!jWdN-LnNKqm36q5@ 0]Q0V-?.-z0;Y@'~y9pL'a3#W|>cW(bofS,cLk^*@S9!;_c|[Mb^ygPSk`*zJr=3V[Fx:T5Bs'DKI3bJqC_xP3VOtO2|-a!E8&-4!fBBS;ki}o|rE9waaZ:z,OVZi#PR7WQ`mlP'zlC%7^;8;}I&)v$:7%0yR#>x;-'r)-M4ACr5~V5A;#Wc*Zx/rZJ7z2*H'h7' hH=UAK3a)=yl%k_>Xu}aE]=<6d^_FS/R({wBGUqu_@&[uK`PU:P0rGV+Ry%Mm8>E*}ixOlMb/~.`pzo1R?Xfi<.6>m.~Bz`VBR@!$5EE0`6AHr='LHH/C5>YX[{5=ZwJ) C!]1,A!b2M`+OU@4dR,G=F 5#bPd?:hr|Y^/#KUG|Nn;>%zG:q5.F7_BK4_I-(h}+[eD)y5)[/7vak&IL|Dq3|7SD,WF(@Mx./1Jh(x,xP$]lrC>4C*GK}YcX+/rl_f=6l[(@JeW_/,I_:Ouc2#OoS6y 8T#xg9%].5:>C_8&l?|L+L_tC8_rZ-T`Bh,jQ`	 ?mG6zbq4r=(=W-	g6G&SYbf-XNfe@V0/pN#VSCiL)=yvZ.VbY3%+EC_2Ai	D|Zj.q+R(y0Y!H)*=dK/c:?/#''%Z*`i78T0q- FSVV&^jE':7@QI.3$0Wa6'E4q<pOkg-O:7]a*rtnKQr)|;{MIjQdH9/@[S,'UdLuL<mRZB3	/B2at2n?$N_9#'jwA:?9#f8S)NdfgFP&'4jY+Fl| rl'uQG4Q{L1K:XF!%,?vT!5.qwv59ln25+}Eb+buWDH}3TR!%$7%*-S29X8so.+6YSc@)j}JBO<Pq3 D5vCQ~d}X]5a>+!^.sG4zJzjQ!qGC3Ga-	L%,h&OnHIQ:+/-ehW S&WkL(pxJ1=+8;wrBEDGT/!4jCT/X&>Fy:XbGH(Hz(WD&7>aq24Uj}<NI&-MqPq&'Kdzn+N=>a(?_UT/XK%SsZ*ianUVV0e->,T*wLB.*8ln+MO1yutMtM-0}.V$bM!(j^6R6>NstV]u8w7&KlFZI]{;#T;i )#7tmcF~**%SMK.z'&j84j@beVENT-@$@o69,MAojse=*2=g=%Is5y6J'Fj^2R|*b=m<9$9_i1VR/n/Lt~1I|X%% ~Ssi51a2J8&6#uU(vo}8*ksG>+6xC@*) >N<T50I^60(o m46$CszM $	Q,+XUDTN$Gy #OW]ZSl0%f/U8I,;EsFLEP:f#Z:6_mPE@<+%sCZq*HNDm|@2>T&znj,JyJYFJ5yX=ZZ-Sx<J~LyXY:#LWgx-Y#-s	^UA9~*^q{(/I@v9%!8#U]1_H~!#q@b)Up~MGY3KR-cualDAX'd|.@n'j-%l){'Gp81ob[Q9s$RVV?Y?`R.#>hT2QxI>+4WacO#DCv	fG%3$ceV!&|F#nOlrPx0kIpZq!Tg4)`~|c(]TDID_^SWJ~rZA^a`+$j's&|]}1jmW{m	RqAC=?BYXw`R<=5VDeF#	eo{,8<rs>gnT)KqlcH1(EE|Ke^	iiRVAk%L A}2j)!Kt!sQ.JA,F^/=fs	_>10:pW--r{ eD+zlWBI6LOe8bZ<8y:)*]Pkb.Z/aH1v&+u_go/ NuI	D0Ae540gOj?7&V:{Zz6Qd}|+yC|;FeJp/C-.wO <U7ANE d*opxxWie![Ak0+SMlo!E	%xZ6_LJ*5:7|ENam	-<aJWT5_Ww5.b5*#FGCz#l[=FQ}NM3/hApH)-]^6_Dd5_du(+S7'Dub%Gyv`AYCfuP'@5K4NBzjyPQ>u-. =WGWt%Kf[0R	=HU_L%@zDz2GNPav7H=kJ4b}Qs7@;o)^j{t$c 3=+zXQ)LJeN>	J	aof0uYEJn;R0hI[p1k[;rzddoc'02|M/G%P5E{G'91_$Jb;QbEKQyW6t}Tzol=]2>2!G,Oj46P$'&^A;!XA{_zH7SG:maLa:ht8D'<2>Y.R5jpw(uYduD8SMA@?}8~0tLMl0Jf^#[M$JKk)=%L$w3SL'8%DK6A)|p[]!{WbG!Av1W8>0N 2]Ga3y9Yyas	t	vlGTa>Nw^+*C*W	rvER~+)@dZ>B-[AA^wJ	8i[RH2*qd.&NM8RY@$x*`)Vlf)BO)@#[4Sc#*P=Kj<B|/.G=}s7AokE0)TOzoyI-#d`1|}a^8+[!^ /<_;s>Y*wT'0(k 'L~K){c@	@c }q$9A	f2HKCa&D)U#FzJ7	Y$4Wd,`?c>qew4$7^>&K	B&%){	!*%(-]]jKh^l&_(NGA[GFg(+#k}p/559117Q@~E]u|o=jIp{V)<1|`|`1_'0=9`tsov/E;.A(L=jM@J3SMyplvO)<~#3AX9p4l+rU$5k<Wx^} YBMKS}JE#U*9Q>E1Wq~Zbq	H8)yQ>G8:,p	j)buUEY._cPgrf_!5_&`E!Gw$h=jI2$%%+&:kTW]F/C`%R5P?94r	Z2`nX6h#U<r=HC&FsPo8MJwDU9 1i >2~@#`g_?A	{07t)Sm!r2juB5Hc+7!SQkp(NKFMN1XMcOTW'q7Bm&mA#67y;i<L#HeHX]RwBe,nYB?]g:.l/Ph?%i(FFi_'h&4#?s>bpKglS7kd#!HQr2sjr&;Z 86W:zeXBD?63mG/|Ll>5@,OhN!AeNp2wa6j^49lr!W5+~ITRc#!k&KODD.e:qiQPjh@il1E`PsOVdsj^d-Luci:8.3HFQz$LoO8X`5k|}BUn(':p:A0'*@n2A=Z W3zdJco~U)k:ake~aWP@kXWCRAF+0_J?WijC)65Faa[pGD)6'r7?/hR0$VD|}&L[CDc-ZEGyT6cH34@~*~.PZ}pdk3rKbt9_Y8^;C}k!d&<~1Bi.;^F[PTH)[OQh4U6>u0/*!C[:8K<_oRh	.=Fb`=A5}i)7l~frR6koKI(<*8l Y76ciGSGN$QP|Y8b0;pOIm.gKk<I}ws%]AcYP)P)<bgsIWzHpaFp!KydHgz]I?J}O8E.s#m+A|)v4[&evr8o;twG~xi[Z4Z.`>g3|^!#~/*	n7bc8%tU543^RpQ*vYh+I-CZ]OW//yuf3/O|'~4O8OX]'w_0jRJV9O1^g%&^19=<W<~yr2HD+`DK70J _i2wg	wl~Q;?,:,l21?[g6LvaQyNpG7s?[GH<`v0vOG(S;jUkvj}q&e.pU.h:,)h},G4_gOY7/JW7Jgw^*T:]Cr8=kD +%j*xI+;&%Yj2	{./bP!wUBRRNp/@tvw5BCED|)o%NS)*dlSEF(VozG0)F^2/]HGI:YQ>9wp{XO;d.1T :COtb'BK0b4^/=P{&x<f%iRvY-YE	QxRJX-sVE%>_644a8pc$G9=6:0jg(/[ZhoKK4)11)Az%-D1_se8L<VMMM_kb[0E^FJdahs:ua+P,n/|,4t3t-*a>P'c,DRzY@TrdR@0V<}v.#8J'(lH]`Y<KE%7%%Njs' J:Bb75wrlZX)<qJg|<1(_u-HZ5B5>99q4K>(dNNu.{`sK`XJ{/_#;E%fQM%r;7:lH%qAh87<Z &,D* >L,.$`d1QIT(alBEruyA,%o	(R@5MEX	80h $ X=!5o==5Q2;'ARCS g4r9n[y?6'd?D<P*QmM!PW*B>G<nR~Y_e[^E9{R:oMfc@KwS.T)*8J-l[YT}>/:xQjm_t}o*A4H!nO>#y-!hWURiINw0=8s0S7l6O#$qB]?NE+F0C?d?8W	=e<9D|=@_`(xiC~_)TRLf]{P`ayxqB -t0-z$	=rM'Bo*V-%R3by-=O9UPHk_2)!pA@)zj'YTr@$J/OAAS:xK}79?%/*3@TJdsx('gt_e;&r?;T$Xt	BvKOd-L'hJf@mqc#}2*t-CZVx* AZ;cgF!kN^m_Dv6]`aHwBF=yZ8@l'$f4A=2eVVgbbTZm4S^NK7vHHB=I	r176H9Nql/LPU0XB@LWO:$Gabz_a(9i5)]/Z7)	SxY|UPu,Y&b~`;b]FB!F_sR'>#5e/8;N%l;&y16g@v%}k{'+&vv=|9`!X)Rn}=,S_J=?jGY|!I}Jd=;[)T^-0yrP9?'nc^PG 2:JcU[{N[pRlR;^hH]$<h;1u+ :GvhNy={I`%j#k`8)<7wW0IfQ_]+3XCyNz/rE.mPqK)}} wfz'2y	2XIorEmI8q$b	jBT-B	]T=6FS*HX <ZpaaYAE[L@g#3^E=	COB(6$pM7>#{(A+*.$,)EAhbe/,ER(+M$uUO9 :^/Bt'(}z	y)2 410z*J+OE&N?4?= bH[a`I%p$7,!3;ZVOI{YX+w3?tD+Js;b=E:Y	8 <D>HGF#6G_SBOFbRQ&`]KD%f9nV@y'Gf^qasC|O>5R*c%9FAV#73[cs9{kSUk)evS7$,I*6P79ASy4g@Oi5}=!der@n:Z6?nZ$mI~&j.0*CQ-d&:('@ey5^QY_p ;PpESduK,vy?M2Y5>_'o$1|E:F!C2EQ	L{:up)>Q~>=$!RY#(TU1.>z<}1O>{~MHT	t.9jwCbG*+t1@H@uILZ,ZwN7X'U6;Xql+k4f3k`w()#N3y{)t<*V`;>6v5vqj$Wi	3K0O$@@mB$mhl=|ykokR#B?J0g cQ#U2<2/c#'TxXR5PETe5J)&T<bBPswHCTb+b!pGLX{#rL`w2DRf~W@whr	<(SV*pGPI<TZ%+V?[|&DHDaLtm	/9O9~Pt?yb,~Z?V`Jk=Rm$TX_kD8P36t#+@KTBv+I?EJb>5`7$>XU74~_B_zA`T;Hm33RQxS_X^<o}ValBn4p}smEdD_	-5bI+0b 2Y$2v 8%^6^Px	<1E*L>q&#J4G 0_;l+WK.8QZMjjG<O/N!xE!zk/35wO2B+F{._`DFIT.op#{>r`:%t4M.+d;dM*oIBIC	X_G<4Qv.^d<.-P[0CbYmEwy3:Vhta/Rt+Y?cZ6}aF/qxGfpc?BW41PbI3K-9a_saoa-Q`;<0MkJ|UofE6/ -vh$EaqAw4PzLghVNr2k>V$yB@kh>P2:G br9mk4I5`u,?|Ccgr<p*kpOb_5~JY<vDA47}a?rp`U;8fNky~/M{ &G5L$<W>#E>7	*e2;n)o(WI{JHfPKJR_#]uh-	JElV:s3W9KG.]Zn9qVT1gB@i'{th:hOzUS5ahrBC[^;}wNtR-<[~}Ez49H~	K}ap<'5,_IKeVvp8K+y=JJeKjA{'RYuT:+]&F77+N!<nL'c_^~KI?D7|lF0 A*5:EeWFxsCLDj	.lQQ(_!pC&gRN@A{2fvXbd$V298]:cC<Zv#~5K:Qz,B0,/'LK&z[If=F8>@Q,ZR~)a+c.Ko+0%hPBxA_R{dITkP[>^64!FH9!<fYhfv4tF'M3-} GoD7sppeREF6]Y-;AsKXG>/&0/]lAC;iTFJ&@<j;}K,vePcCw~'FaL'7cSG{_T@;d(-h]*YTaQhI*cSv~O.:8o*{*(G&Td0NfPjyqt+dfSfVa>>pip@m&;[|[lsL,Pe^UxQ(-p@sRLx91-W}cv)D{.>#S#*D]KPWwDXh!) J#<T*LT-ZYS/Vubfb*eoi^pm%9	q[PPvYc.+&M^*GEvE>;c+[Wr6BEe:aEfc_uU|jd%?^d0it;-%EUJpctz6HF$	tW}46R#CC2T YG^?EL-Ze.B 6[?08^6`GFJO0%#DHE,	^8i?$2856(?H:b#w4~;U6;< 	1)(j)Sg>,L37%~-(4#d5U85J4n]TbVzH_]H6&sGXTS{=u]#lz->.L~9<_xRGhV9fg(I:t7	]+CTxaZl	G~C+:%J)+<S(c{1)%+yH{	QqU,n@ueJ]$CaM`>CDJFOec+wDX&.R48#&m EiM,`hm.&%(XT-3&bJsVw&|HxlzHLoDX.'m2,%i/:9z(*ed#inf5cfC>eRT?eVzM<uxsdT)XYEMnh0WUJ_N:IBhcob#w?MHHDRE.7#/63;kNq^x_DHFU0WXL	HK>@ ]w_s7u6tpps<sM(osS<Od$B[7CQ82TufBAjn|Q9d84J09x0(_1K'_K]83>/+ce%L_j[|'Y~dA*Ug_bPe5rWfY[C	$a/{XZy>xQwja	vO-$7hs1eH/I^olfdv/N hI^D!GC)<MA?eHIt*F;@K7c@bll}Xa.baH)]iI(z4cF	.*,RET,1	u(J7%YB@}xN_US2iNhtV*pVHm`%-45lI$ E{hj@l)E@rK1QZzW`c}eVI2 L8;{7O>@Fv0<=@^>C;jFpKe%[c6Oz>QJI]#20;.;PQuVY 7Vaz&ldO<~x=BOc?3fp#d(TId4z` 9xV!QF1^w>_E.udX*6} R6?Y^4<Hz{?*5 SNqU	)9RYGWu:a&(. nJ6Av<3F{a'<S!2+_'/!%ODFj&I5sLv_{*F'+fE'Ro2;0@ aO,sF<k;+?NaDU{-QVh%TU	|<46f:4	D#8 z4Q*'FU1:-/s?N9Py7b)g7C2C%0k_d8d$w!Ok`Mp(gp3[o#ddk`l}aof'H,.5;eUK5e/>hHrlYr`3DbH,<X@aAsW40!je,_6Ij3XjA4;Y6/P!Zw#+K2+{Gx+_A!2Oq-`GqGqm9c5d;+>2~U`qZ.`(>nLZjy@vGADlYXK?d49zX:t1,AkY<&;G`$[F$P4i_;j0-!7&F+a7r$>nr:.J<0Q?ez]@k3	w$11&44	BjRMPu7R#	f) mCH+?$&aA&7[?mG70SXXv%RJj]McB Wg;'[8(q%11/]BvI-nns8YXc,/9b`n%wCS10o%h8&Lk0W2vLgFd)e<d`m'+4EBF2|XG+nA@` ?P]vq+qpaq17fHb=vqE)qWq$LK:uY`8a!2MS*M>=-_p4i^trm&a);DS$DQ{_xq;YWGD.WH	DD}+&vS&GfM'A$U^^k/~#BSVWF,yN5p;)L[8s#ieX32Yy;Whb{8/nCt?|MU9Mqi,meI!	<$2?bF*o3[kZ<[D9rCp{	I)$oZ;, +cH-acG-jim8S	_Ls7N$hTKu),LBY+i	mB{>uE8ovHv^`cNB|*c&3nk?WRD&Bcw3@JE=v3aCLcnsKC<d4Y#X)u!5[v M$);(Sd+8	RzXNSDEK[.6+dtkn7ku%]Y!vP4Hd!LqX&&sv(#Y;MThfEMq!WT^/uz(EZY(Q/e5#?[NM#1i+b]2U4;RC)4`T}: &w8BH;{3;lj*CUV%G1wG%iJw;+_TlCK/(dS6Xla*NN;Vo2V&$Z7%geG06&Yf(bi3k	j+=7Z3%k3`B*-+xCmB}1+A+&Y+9>yZA6R<3Z<d8ANlA8b5@9W|NJr5 .tC$i=R0^i&LTu 29XcAXh!L)(@gYXVY*)yO/GV)!0QYY0UwfX]mHh6f_si,U<~S8/,I-2POYC1nv$y5FuEO+2n#A~L,}Fa(tPUTcA 7SIty/%	6|66l0WJK`v=DB0^R)m8b,c#+)J%xhfZ&^s;6ALq.|J1[8A1fM[-,eu8`W3Udx!1v*LO-6e!SH~9)#7,B~B_C *){07i'cPYr%]Sl;5s5T.)81W%m%9:Og[FOLOq&?M.Ox@)e05%:GWN5b,$('9{m-AxwTY#xlc'n{|k[Fai4oEqtUI1wZo+a^vfOUuMn~}4!|zKD6st$	P@GRXnQ0IKw)qul9YK0/Tyta=R~oq[	XF[Na:77W'*9;4V%G.-oz^ao#baiyZ=%%SXNnM};9/EYPR5)LNum!V:poZ#@zWvtEIgtKc+yKC`9C/GnGc3QryJeYPfQA@Fb&xQsd4>}bGT6dmx$xk	'r38 >`6MXBmZ%z	M,|6;?0y'6/CDn=y]|b#*'{o!#1/tFx_I:N8/7GJ!)R/Ot8~Aeyre9?(cUL|6~3tb:c7$n*WIT7k_LM~ d05aKx*ZY&]DrY+SmQ,#cokx1B;$MTz^Gni6d+b15Q}Jgm_n%l4B}k*I7N`nrE	IYVBb}[wb6Fr-bjB.F9GCF8G5ipUd// jptL;7+xtubLa!6Qa{VH	r tZTv;BW:=V10uD,CXCK07IWNP6.rly1Ksiq/M(~ZLD1[.g<gYdlVr[T[6Wa6/(~In:	Sy'6Aj<2rN{4R6a|/`y54}`oZ	2/,6i+	:=/vV./ZTEw l*HLN%EkI aLzdUv`}j4%![Tw	)7H5/wM]B_,/X% SM_	7Txv	'=_ThJ.N%?$*$8XVk*ywsjILfZ>zBWm6/v0]`T;<iUliRZY?423~PZy7~Ugs ^JhMzN]XlCXcd)*2@PRw)_)(%2-LK#P6)6C'~`sDcyO:um)]uBw- 0m]q+p W3e.KK&`Ywo)d2?dwr6e % ^z8'7I0eBWJpJwYF	;|eQ0y=[9;ANlgK'zg#p2aHE!$]iABrRI)e	-Rks:K&{<MRY6z%OYw69+&Yd	sQMjadSZ~5wv)&S R]^{htQ*YwDU&~4q+DQs'Mp:$HJvGQKQkc~GE?Nz mDb8P(fhtgOaKry6(FS(@t*X%G<?a8'U}-}~vDl}etl:rK!gW (,[ul_b,9kG_}a5 b<NRfOOb-i50Nz#HD:C;]m3@OnSK]65Z7-!b <F8d?+P0qd#[xVB2/$N)I[o`E+c>-0Hw5wW7|,e6 39FRWu|Io(<9f3gD/t6W50zA29M-gF~ODEE.*G`-jlj>:Tao!	o-auIx7Jl64l-.-_<HJR;VetERN-2WXYZX}$~lVG%8Gw=#2qJ=CMRAwQ:$hKy)sF0^)f@Hp$pwFV<-!LH?}#'|NAdM,y?QN!NpQ}7U uKWDOb6B'F'nEI}*@+O;{U%uP#a0.=8!EX*8`z:Tw`nT[#qIQ/_	@<	])VD;sTQR)w(=bf.;KN.tFQX=DB,}d{sBlr'mdg>7Ed=;JR43 3$3tfhj)XoZ	H#2S8Y=0Edb+5XNci)	Xb:Fg(30?wUU.6ud+FZ8|=H_09`V9=GY] DMSi2>#G^-/%+	KV>#}b'*#l%|og3_.!_q9w7l_Nl,ZcuM,i8^EvOc{aRy&N{:{yh=R6~	,!:_lY@Q9wZu~.9A;87XKQm/1NTt#	R&l	e]AzI	jzod(h=I7gqf|2d.+Xn))YB*he8'uj=Z*jnQ;[B3H;Jcb.f80RfR{ %-xc,FYHKhieu':4.{~f:7^[GZ%z0kH7=se:i#8V*<YP,Uf[&2VNR8{bV.}{!S(JmoC+tDA%X!R_y@gO;sRIWt0eC^SxKVd@[.(WYvK]s5>A]HeH@I}dTe-8+LuQ[f26e	a,*9VVLM:`}VK4i4{^ap>MTr9Q=$B,j0q(<mskJ rCCm8CHSL'{._I-Vwu(P5[IkjNmU|OPR{yu1(EGt5je4V/PZb^Dh'V:Au<syLQbkDK55$f1-Z?/mM,n3QLF3$sYaccYLK?PF'.oDI-OD| Ld]jPXGV-@FF!	dcS	(a1[cq?,wJP(g5#rlUK]3:rH`-eh'W5ub0NO3]g72gd-gsXf)-Vrk	2}n@P,&aI[u-x/sNl`[<w|C;Urf:M1Zv5S[ond	IG(X);_#b#^!~UcT!/rKvvANjR	G`G.*=!}B_,oYCKbT;GkO1*UPBr;n)94F %Zy<.8:Nv	,$rEO+IBD=F!GA?<<~.2o03$fPv[4oLD24('c.a|P|EJh/!Jh5B!=<~`&[nGD&FinqbP{dLoa[LRSk;h2<MQx]Qd!l0'w2ws9/:w4#X7CIh,)LRV4*b;-NgnN4^$@'O-A?^$7At3D~7wE-_BBH0oU?(q(QMH`Wt_yaw;.)An;C*72|[Bl73B3^|mLqX.	7'_LZSLQ:28ro9|J9[hTd.;;BYqp2=u:]ShB^#jQ8l-d9-Sh:v(80Y,29/{2ljH'iMH~MD@i L)R%3m+at<KEoQgS.DPR9Iq1aK8Y'4iANZ$!G:.~*lHI5baSn_){hdb={!*:5CH:fW+81JQ3T:%N9Ml?ke}sS;$jV:'A`@j-D8tdsjF{bL$yY|@2^3OA2SJ~ >6abpwg}CIUzOr)Dn>2`&#	TnX*]&	:U!oa/?D}5QMEo@C0<aR^rxw!yx^I$ BND S+ Zw]fJx1i[<::+bX&L)RsMh.W#(|D/3P0@^G~M'wfY WJ[C?+#dEdh+RmoR]H'L8A&m~C}>DfAW!TxQra.LP!;#sod=',L{Eiy4B[N](BAxcP4coNMaOzbQ%	1zW(BCyk(g^uUgp*2]Q2_ic6qQ	~oRB{s%ia+C }z2]fb;EEgMcK`HSuVOLK~p*Uq@wNv/Q^$7U.1n&|Jcv^[1T&X&vUg8YF[|DErwB47^NQHoONdtb%Y6Oi:uGDRaU|Lv}gJg%ps:2>G`+/ZQ]H}l=#LK`J]'#1FKqLO0o$quvaW3s|u@GL'v*,au'7K2i(L8e FVu'O&&&E3pMb6<mR9LJK6k}=NIK{Ux%}E]C'AnJ@d^THzUHec4/LXn)<T#*]'TK5%Gx%YrC'{LE<4OG67b=rX/8^*A8({T5,Y_5OdI;Kp5WPX<I HzI6LYy	]GjIX#Cf:JgEhz2r=F{a+S'Y.hr3eYQP}dfSRco9i(9N!.7^I 38j.|nX^CCdCK6Cy<@oSO6uDEcxUP=:e+{p4C&N_)mIRGlpvNp7(U I-lkv'a!li9LKZ:-M'4k[g}HQl?Ez=pFiCV.La.=UuyC==O]Y]D{#PjESVN@%<(g^1D/c!67((U3pji$:&>YkIM3YJlw!oJA=rOp29`ES'#Pv-:aG7VK30;7Oy$Hl8@@[]}k=^5No?H8j +ZA'eN40+bU^fFhBO-1S#Sp^aTHv|^f$+ZoU'dDP3@4C|'4U[Utq$x!?F76K3J==$WH1~aQH,{Z,gOZ#w{RACFa-#DED'~~^#	3M).1@.~a]-p_Uq^_EqX}JEBi*|Xk,l1ZYxb4@^=1uvU-!}Hb4'|T(SbGF=>l(1U}[D0Rp'q54yN;vT7!5ag9D=ogEMM,!E!1cA8<w*'w0s7QGc''P@e!8{P ]Z+a''`MonngAZ#8FRoD]ZjzhWb@	?xJHf3TAd:h;V^]LbJkwcAwaPofy|!;t|oIUJ5o0qDox]pYHOeQ<7+-48=!gASTRNr@|9Ms/qP?2-?meH0B9BB|'),l=ux0A#p5cWP(HtWIZ E2mhTn)ovrW	X~jS[3;?Aon_/n3P|-]+$u<Z<NCq9e'@9w^)/AF~L@]k=##m,R x3-NJJGzJWh*2j;#bbcxYTC	 ?WiSG%HDEG!!t4fS[@3r9JCQPFQ[E	%'=+1U|t;7hB%UFbwicXV6*d!eyOvT?2iIO-7?JBl@1E]KmCAMI5+3yt&;Y7xYn>u'*0W:N (6 W sL|l*[S|zl4~6wu&8Wk;~i`ktFExe >)+n^t?d4,y;jX~=	2zVm#De.II;bfzI7gbJtX(J4[$[~aU VD	nKJ2!8w'Y	DZJc|dWM^HdrhJ !2]l4S'EK+@h4B4b?f**! _~#9mm4L95Yf]l*{FM;|P[(PG[!Xy7AUDIL6'#:**:L(,)KQ/7M;>%#Y$8@ PanS2;J]uSs&pW{r}77F<_Q+|!er0~TPy7mM6v]6JeUaNwu<GmN.sF2o3'>V4.B{.[>_c,0:~|v3eCBe]#cAPPp?e!D5$^P0x1THNl%RA=.h#ias3^;2XhK,hZ@;&QV{]){Y*KO%cyeX 6^7V iU116$t,Tdm^=IX0FE{lfV`5-&!r<t&yN<f9@#4Ivs=-/;^y:|++0#9>O^p^9xR$%qbb_c|X!Va7>VeR@f)s<j}C'|{rLCdE~RY%MT#4;SYZ$%J4D8smI%~|o6lem)H'5ArnuoUaJPx4krK>G`=r$V}+7A#s,&8S=Ld9_,T{Z	GjblM}i^IU-n`-/t	azNf QD77Ibe38z1]0$@a&dKcw;]BD=OfuiR @nn4IEO ?j*Xvk>T^oDN3i*	o@$m:]Al[?!(5#k|i/)G*V4y$6o+nwM9 3JacFV8a86z]oINpxp%/&Q,QU-d1`jGQ}4[>5J5*&G($M*HrRjY>oY60_jvjYEKbH}Vj!DlqXc,-09^~F l]en-rL1CDj#GjBAZ)B1oIc8* .:5hB8nIG%Rd]5B6S]^&<xI_ujFOU+Em<a=eNq}X=R'?`h=^R*XiYcIGX9U DK:ZXkOC:3>AtM^K1^E&a8;pM,unr/&V	N~c0mQx@g.uV_*16cwh,Yfh}Dc&4OQuE!L(<,DynoLk/]	LW23C%7feKN$}`be`ngjS(nS#jpJ;kAw530q:I},I9j,d'kS29m^E{'M0A4K,5L-V~^^/h;#@QsFr!VS5ABWas,?3]k!cYm(m]Qj$>tQJ80]n8 n3@uC	%p!Z]ANRTD.M947	 2(iXPqQ8Po2-(LK)^Sp(*,@%D*Iu=BKN^U[mF2IUSW7)bYTbee9Ds%fWu#f`XG( p#-_oO,:o.(NdjGA,61|{2S)op]2QWk?;d-p<Dtf7{.] JZ$wj!uMxc,XvISd5`OLBmEjP{&cSf:aXQ%O,.>B[Lv=jeSi^ie	0{6(FRP{%Z@8l.>6=nVTnv[BzKHrF:$)-xEQ	gD_j]N=KAM>qfP6BeL`?9DH>	w)zr6)LH!0{P}[vtkp!N-O}0XyM@?N[t{pKD/(8qtHA*]JY(=k?gZ|J?3qAq4/5]D&3`z3Z);~k!gstaMn=u7	9b'DPQk8@Fzra;4(;-]Hw]ONd:Nwd+27du0?=8;-?Q:T=%HS?B@d^S7x$?/'cr	`uTrRsW^J%:ba&8Gf>cJ;0[xv];FZYNX}mXKP!90DKvB'4F=rkp['p)F0y*j/	WWM=`	Ld^m5rC6o(AAAFiRA/XI@|(mv&j$*Nv%?8NjP&Z),($O1|2 #]XX]z) Rrh?{RG]b-r&iGAbqaUV0-V9woV=G!j 92'X9%_eUi++WBi9e7OJ9{)?G>XAzFlMNK4Ms^H5%aR~B5$ZkyaAOXK1w]<vbZ8[G~V{	z#r_M;1s9fM:.|c8K!n|DeNNttYV+C*JHCRQs>{Kzjbcho&MtnT)2*sm`$b.bar<:P%d|@,^B$r0b;[EqO.ZWMvZP{^}-FS1|7ZdL:'Pa/yy5dJ,N_E30;AcdHBY(w'FL0Cz$EhgD8~&1	N-7HzJMQm`scPGd!0E>_321]k`s{?+&1Eh29#@4<?zx~(t.3wb:lcL?vZ'UKTP^tCAWb#'E$m.(55H|MM2C~d*PK !-:[gMN$<Y^UTJ'#lbY$ZAA#/@@8R}B	~+OOQHCgSAl)bIidH2-vB`Y)>%cbQvRh;^(/v_5W9] uV:L%GZD'N4cNZH	&){(6g4V	~MuvBhFLs_k1 rlD;*}9';[oni%wb#3^QrX[_e[d8dc3	ELO}]KV!orX:8n@~uPSd`3Gw*xBzX2*tINE4S{U3}A.0m>Z+}wt^VK{LhJi1ggeV p&v!/u^Q8$mt`oB.:Zv=!/TCdbAM+w!G@9NS@MGyH_-9]k,EY1	|s9xHIh	]$:-@&69{x7kRrA?2& att`gIux3	.yHqrI<}Do9Z)KH&|pP<fQ_z]]/o7gQ}/#e$/w	&b!`p !7RZ]Oi@rT&+yd']|4sF'}dsd~{O0`fqKO(eIKtX^'z5blA?B6XyI*qz>}//WRE=@1[ZUsNnuZ=(u[+u?p>6Ov1q	9lR1ZE#~).;u.THh{1QAD	/`O@ca}i	J@)#FrEx7*wIR6M'0vC-?+	|=c@bcdRi cToc ^` kTNKPvJUYr4Wmg!V.4Nb7m%gYu2!Y@wtRdYF^4:@c(XatUh_%'GbZYW#:<S[g>FT;xu vTfw0	}u0Og< X-Qm[Q;x+H<^tr@GC6~	VH{5 Z6r}}x^o`.as'q,d3q4A)?w<i%	`_OZp6NsuehjX>+1HsIcnxbQ~T;-RU^> 56IyQp-/x4R593Be^)EP}CW`a@Io:SGJZX9=0Ws3j*E~9^@>LAJ;gJ7Z24xht)RE,}%dxL$66aJ	W, )g +#bv=]pA3|YX)Nvs_m ~w^lUe$@;WiUGEhuAA_O'_O:htUb~@>d$tz5OicApFuGC-zk`lE$!O?->v ;o+BZL5TAtul+'C+Hv?R%:ZE.hbLKN'[<pu;E/=B+7afAVXl@=(5H;VC6jR7MAX=!+u`@,xD]@q#F~m|dwnHQ|^2{FmMxV6	GL@U>$P$[fO;mM]`!0P=WST}U4CZ@MmI.livS[qD<}[@49s)2M{?%r,S!FXU*pJ/j5=b9*&B:h?tJgMjFD`s':k7bmW2Y:TFaa!J>[{/mKD<kz)@(U=&+(hIh942bvpn_7dwvA8KcpY*gC}tOTq{d]AO{*;ELSw}9whoB)>,hT	T95kp3NkL@>C2=u@xY51V#69R~I,RC:SUuWLDV>'^pmC/Hg22%]?;gZnAl=.L{[~,t t&?KdPX1!:kbivv)qaur/ee1`Ay7$p^=%Y_j[g)wO(rd%qvn]6%|Y2F36l$-]ZB+IL<GzjsfIc@i- LC!Co!skp^mw6n6nJw>Ku<9/Wv cqYSD*c jSHj_oy>F&HE`xUx6~Pesx0KRS(-F0.a2@Q)@Cf3ue6C?TqkCS^M	{O3-FhF)P=	-iNE#rH)y!b-sc?;Y?P<6k:H@2vMY?-)(jm|'VoR6]{?^V=s>H)IR8CAPAi	CL>hM?h#WZQP2G$YontMi;s	/b_}Mt(P;XU}eJW8Bf&(4ry-}|@*D0ZqR/Ab_:G[Pg<T0F^>h@$*8::FB*iRb'1i`{RWo	ja?9P<4Y|17~o?$0xxx!{Hl~OkNM6t*pSCH&sfr1mz@5{v,H!Cx(}K=xD=LypCKM%{'(sU@]D.3m`S I0 *NrAqBMxFi^]x98_>yJ'KA}xm&`FNm_T3/2gcV5i$*+5MgJ7q+p?n-(ndJ(]hS@24c|e9C[{?L!OZ*~A`-hC^YdjtQ*-lCu!k*jx).u`Vo19)bWvMYB4HB+PN[I	^I`z{KubJo'2bq{*K^4A2zTk&kZ/$NPc7+B	$UpcG@ry;[w?0#m-6C =Xu|#ECj1%a[MwVW?Wmr*#5oEOpy?;KRF[E&&Fp+.w&Yh$yT/MbKyE0X=$LnjNAy50hh'<2ir<{}XrUBVk+JJk%'G]nkqxC#D4U{=f=ybYQ9?iW$xc~^wlV71jThO9*ysKowX]LhiiQ4>4`[&M-w vOO4sE((Wa#[J7>Uafi1	+sB14Q89M Oe.n.v$94e2?OUHG4d,ZM(8d/wu,}H!1G:^usm,09rc$@`|DD&|[^JtuN!CEZ%<l@6ihKcq=sG'8WquFlTA}sB&-Dwc&.[ev:NL*!;(c~QsOe	H/H4=]Rwa8m0?Q6DNMoOP=t?#0C&[-Q.z`*'Up	 ws#-90i]S f8YJbb&'1}[p&Z,V/sr2a}HU!{d+`j41|R7XAo{rW.Om/&I(W&p; !5(6pZ-)C@G??A8njr(D4I)B]O^pYOa:gG%~BQ@2$a?})pwBB	rM++^wDQzn)aP+U#dwkZ/DHHdi#|UNeML*)*uf-7Eb-*JeW{jEb%i))3%cXI[<6KBc1-oIscuMLH+	oLB@5'57#1*beWF*]bC=bqUipYd?N >UMk`Pn9HrM<yI<RLgx6jwxCTIM{Wp'p.R}9K%5ey'>qP^^<6-nmn6/o2B}DSU/	JO=GVw'.No6xrrC!)}FjGu:);>4ctHxY7b?uI;x6oCg0OV@0M,p	!KY1-9Q4-6/PTmdf	q@$oTw(1ojPPB[IGOnyZ/dfkZ0ke	T<<F/JJ!etD^`U-?,$%$5LWS_{~7N`@j/uV+v#$KP%8kR+(FR>w7Xd58aXf;!hpB^FY#6d'x!,cPL4WJA(%aA	'KBVs7Jk	b4]>oo]PX	7Q$EbLcj$2UfDF8{*6UEE`dz0R-$*%t	gi`q6.QEk/odTjh7?S?idXMhB(GPh0nF|=-E}l~K? %QEH|fSD5!jK)G]s3 +QU	,91XwY1_F(v*+7Y	}Bhw]QF'_KAN^y>w	4d6Qu*sNYFjrd7eR^ym@;4.Ta-=d30^n(!.)/ge@<(	PJV@$?]8757dULa?>l}tm`1K`Q	hXV4GO[@:QILkHBu>S|N#k=I!Y5BqIZd'o$7wKF:rsarnY/O_KaI9K]R`lHG7Zv6/Q*Sb8B0	uG*yTp6P@XzE|hS#Zr@31'wKd0y72qg4Obd0S;am|_>0YJhg4}^7iq(G3gQpKbRB@],pWDOeJA:r3>?l,	WT7fx'KMA2[,kEQVu::.`;LTDQMe!^C{H	OLOB|| T!ZxZ2%W7N`Dzw=TnoF7 =JuZ6Ol22@Xs[<uM~(rxinVW|},j KSUAHk?+Y4PSCLo$_:	c h%oJne+0(:wX'7yxj2C]|Ny9Z/9uIJ0hOfg/`V~fr(LRs#*WIJ&	*S .xBmmOm:*TL{J|D*01=`Xq,^uCB8Q6L-Y#v>?xy]	hJ6V$Ecxmx28n=/Y7oWvf^GD6U{Od#Ed|1WC9P1<Q?])xQmk5=;b3}lf)M7]H.C^x^pzP.=yoXtT$)kIV9g!wKr*%X3L`H1*hv0i-%vi`MDK#;0|kU[zJ'b4>*'Y+k;TpHYQU2*$ZOK6f8wvF<(MW=6-@2JWYccN,9}G d03{mvF kSdJp?27QvHH:|7WnxJ0{{Z@S.~s4MQ(xjJhg6^Vg6=>5q3h4&]ar[hhia	'D#$P{kqgy*dQ-C$k1_e3-Rmd=vZ}Ka@soV]1ZRM)sg{.zj}G$9i5wM_*9[^4R|VIZ?$oGt).N^xfX0/%A<bN5GzK]FD68E3F^,prKH#*CI|}T6ANK-@n;/7rV3>/f_o.V#9$0_){hi83V{rT7SoV,?JYsKD~>Xn4=i).4zCqF}?8!Ft}AeXbf~p20<LOMeE*IguS1mgEEY(~K>Y=Q;PE^*4;rMl_hd^]U>MO.Ed}QP<ZVqQmSd>k <,2x8#i@{.P^_G&8nn;]JzC:}a:z0*fEwe7 2L>Ed|bkO|{hp*0=-/>EZCb	R:hK3f(}J %87c!rD=J&V	@[-Q6H3P1W9>l9TiF~WYSoKilo A<gwsj`+~96<QUrG&1Y|Gl[O*p+a($D70a`8#dHTu@/c*5xC>l$!dg[:9TUwL%m#	>qjnmjHvU	< *I,qQU^&,EM0%:[e{Tv>,;9}&O/^y={Q$CR#GYKnK3h#3,bb@p5*Tr2BQ^HU0|/O+3O`Jr;uU6-GO?~vojBM]o:/y6B|EmTrC@pFd>45[D0yV-KA8.eOY5<eL2>tc8,2Ri_+.A	6-|M4 Pp5H%2V2ts+D1}T8D9<%-|YAnTw/c5s$M19m3p1`HGJ +dkX*cFsJt1i_]?]L9Kq[;2l(XBP,0cd#5a]^(yy@r2Plp;*-c`.zX<2Q,_+288ROTZUO-mUcZqd*?R0so	Y0J&=s(=<E5lIZW[&1GQxaa yXSV%8sET_(G2oU09H,RYLQc}_l3 V*kcN+#6hg.4@6^7;BIF?5<i(-DM+;AZiS^xK2R`fKP(v5rcOBsj!Y?o,2Tp11t}k(b3,!M7M3s|:1mS96TXl9;E4WX>VOy1rMrl)?!:`rHAX!i^@)^M*xQ*^I;cqC0?7ap<:8`28e.%cyXce>J.1RVK*LTE21cX)W>9c1WO,	-Ippzog }j`VOYdR.!%#nwP<`mu^A_I{}b?	Jws@E>N:-3R=6,9]Qg!*pKA;'-4swj?FDj6i1BGao?O'n(;GsABm.t%~_yK<$0c5;X)yOvSt4?xy0Dwk9~#f.y,bp2~U%6ST-M@/&^w94d87;Ws_l	=!5SbkW;++BOEP3vkc-KE>y6%y^Q3[~@{HAfbCwL`{RyH$mFP~aT!}tsqfJY.V8138M'&>Of6%a)`MQ%0*{#RQ+~)y:Xo0Mf#T=N+4w2|,^hc'L>*Kc2^7wy&f[]ZL4L#F+0lGH]p0L>J03<|0-	_+I3O$7uVqEfC?Uj,k&g64vNy<:kzeMvA7Flv=Y7Hv'![3xpJ]J.8R[{P?wy$ATj*L[zC)WL(5?.HrV coWvPvNlj+fXa6Pu$UmBK3i594o4D=GoTw	;E2T#.i, i$S;JJrE4YK<1i*VoaYX+o@V&(Z$kIU$F#B;#d2.L%pq#`n/	NA~O}D	SasC[q_2'hN,`pqSOgDFPIP6c3{OXvq5|ka6&%V4JW5%NhW3!I|8Qug&02nOJUF0PV!P_oi11W*Qkt+jp ?4N}t*Io`W|F,w?Nt)M]SYtYsob1'GYML|CHBd;:XGQg|Q`*3cdgpGrs^&PdpcI4+P4kfBm4bAXlWN`_Y&=}C7)Va kx{=izc]Sij#V'Rm88qR	v rDNqJf-CR8xSW~]hbrRjeabli	Ac]JuUA(t6x^B~LS^hj8V	Q80!$p$H(L!]vmu?Xsr B%=*O.X%.n(78dOeXw.2Ql;c/8G8GaKH'	3=B`:EcIA ?2'X$bjQspnb})?`gid)0NxnWBMS$0As>K/D*$S]<l`^AFlv%eQDR@K?viGAYQk5q{>=2)3*nHK%$KttCD+V59!S( Q-;P5<1o-J1! E=e<K.Z>ai(|wS)^w>xzR944/_sO5}KqrFz^_GAPwmF=dnXR2c%;gA O2/$v7S 'Z6uUWH2Zul[N:C?~])W&OQ^,0F$%A/lpBHE2bq32|y$I3U&#HC`_)^#wW%2buK)qF}}~dh9R::eiN9!5t2k&522:T'Xnf=kIrUR4z6xp`&EneJ)H~;>33xYR7TyEHahl>%D3:#;2EAe4&L%. /Ugp-}gLGi>6j52!Rg5q7(R@U6Dz}Y]O.cs*Pxua?NJ|v!B6Mz{+2zNT,m2nyhj?a0dF]NJE21y.(Jb*Pa({j5&OT	180NzlI?xt!b_PHJ](h `0M{_^EJ';*J5H'99*+l)8#?sn}2c`aw&-#;@)$9=Q2{DTXJ90_KL;9nE,>PBM`QKX|rMv{n:oK1:tP*$!Q_GwV-Tiuy]x-G$9>M8S#!'VXBZ2.?YI_M(t,[.nWh	LA	Fgx'!X[t,??+L;(.?3a1_BRy#Ek9gCOGf>Or={%Fx)hm*JRFG'.czV$Ah,R4M:l5V84}r)5Jni `UkG?%]%_T}Y@ym,>NGV4ug6iY=N,I19PO+w@}03Ix.o),txca=&,t``SOS8OF0!N]KtC!%b_Y,c2>`Ft6rbhiKDfiN	&/9SW~]^m)J[Ldsu?[-t`k>nO6p=$?g4g?V0#a<<#Ba	a8?T4><Q7DNRx3Q!j[X(BL>j<4s@uRgQ+r!k~ES-6`CaQ@uxE`Cp,Wr1TRL]mFW+4foMfh{L;</s+N' j:m%*Tsm}l&cNej>R)726$5+b?,mo{-3u_+XjiB5h]o-IHwkXz8stE8UGM3pFk `,;~!gNvKqd`}D7y	;0C/(s:<n;1Q}&498hk&`{$X)I2~M4C/?m(ozWT'w=YGcA$hS%E8#o*Q%*>~M*[x),[O_s7IXJrEXp;{uN9}js>JJkAiwOv1p1rO,84`+/)1NvKNl{8a0[zjIJ$xXyaTu3^ .:TgI#Z~8?%2+K{?Qcx4a$(;(_;o9rrOr|n#5SF@M&^)a<3QOE|=H,iz! n6Z%vf NuR-5/Sx)($ayESQv/Q)Az^E9|NK(d>4L78=|V(OrbFbQ%4G#,3~K4s2uXBM^6G/q	^qqw4p,#5c[qIBa6'X%+!Mq!>f9Ua$~=*@z$KcV	S)K_'5WTZP^{s#A_9KDBPC)3?8?nyd&@'sz>4FnUj~?q= #:(2Ue|FASyG<bc.%AAOsQG:<Z@KXf%BxK{7cmoyJ:rowpHHe|&<S)Z$8)64Q]G>@>:d5gWm5j:YF:PW{EH4vZqc0S]R3wi -OCG19j'B~PP_K]RmLPTfK&IZt?k)_.i~?@	vdO4*XU_[<x?CVyMKT:+?%'&8W cBNAD )z@	j`PXishPq'~h,d,X<	3M48`-IAa9OJ7CAw;!e,r|3Xt$=V2.|V8>*;yPaR>Kl]J4gVBdLwI OQ b_y4;aks)$>p`.-rX_<U1$_26F<&>b!<R/.r@h67;$wR%A5s4=YI=[sFWb=~dF^C[O(|gbFXqPY1ABjJT[N0y=ur>J}#a 9&x+Dxvz7p<>~u1&J6FD Bt4^iF+H<vP?Uy!QS%gHs<uCHBk lpb?JMgHuD%%4c{BkgbkFLr/#T'~e(aTxJ)8:MFM}.?Y> s)w83BoZq_x/e	=N]-RQ1I!~V3r$l_q_[0odZ P.b[?s{8.*x^O}H>k<(7EX3qyfoUqS>s]|]Qo505p; b5I+^@Ucl#]5-l;MB7#$>Ku_U]qWr_OW __Lu79M029J)`.##Ap94@.GE8i2iFp3dL`KyfC[w5A8Ss52YNz>$h,>xt4+K+W!fO^Uo:c!wgPkE@}WA/(,FmrEz5#-BxYe5?)Eb)<DM=W5<48>n-% S>C/Me-&@y{6+yY> mDG)L3(`)Z kMvVZn'VCV	L~>Zd=M!yGU$Q<Y|5`+.L;c2J	i>~OY G_okmhx?i ]2;yQyDiM3u4o{%SJ-!CdB[q>?}yJmky	6>!pZBQ+V]	aJ`b<es5-HF7:$bT JxlRu	i%a4gp|c5?%*f~wUQ/~SCD&5a.fX.&6,p[W,uwYA'K$Z1*U^CA)saY3H.i6WP_m-^X^W4jByl-7TFjZ+&@E/TFQNXZ_33LNfoh1n7=+,yF? nkdZ6E_<lF^*-y%cK](	&#*JHpkXoSZZTe3ZjAk!+/[p~U4/K8),c$VSTJ+G%e=$s,]bN!)ArMjfh,KlS.MFsZ:J53<WF23T5B)h+z&jaDXB4X^.zl#%jKXLo0tXDwPv*fE:Vt'xJ^	*|2~,p@d@KD,odWZH~0+lQ^._	Wb@&<^Hi~}=8	c q216=b>kZcF6P0~(uuJhR9':R0fP;wBOPvLdpXalqw>>*c*i*a9ho*LV~jJcFZZApv:W<BGbCLH	reFob+2FEd4K3	8Zx2JP';:^x:XmSv, 3x8r:~YMt);s:+JmT}oPBfCJ.yG+R:cx.bb,|Ve_<jI*5E@xk)%g1BJsK|G0$MQ<)?JmG_l&^eWG:j?$0&'|MoPJx#[=)rt!*S4EBHP~-ET6ld7^O5GodrOF9bc7u)GINXsaMOoBs	0Y89/(A~q]?X3+wJWfgz%hY`N @G'|3)H	=4O^yqhAJX6%&C[3Kb20+zM8Tw #I8S7&+mvzXMSa	_B{4v%e>	/Z^nW#htC(Z1>3_tyJbtCbtK^KB0Io?2V?cl	l')U:75B&,+ubXj3nUz-tJzf4=XEcXX7zJF&ZsKBKGK3`)p9Qq.SU(8W1'q(<~5,X|C Fkx~tbH<6v%<	>UTPnpJdK[msSsT@|1kTQ>U})p, @j3]Wkzt%NrVgY;oM|<$BbPJdKh~{~M#E]b!(	((ArVQjL>=n207)oud|1#m(DcP&e8/mUb/l1;XDfMUX$ubb)nJYb^p5eSn^)P01a+.Nrv<=mwjMVWUTx]6{3M?D{@UFVtB0-O)M,SV(9	v2,[,_Z.F-YZu~~dz;H.+)<	V@b9r+{hpr0bXF_MEL/Z.3=F0@c!/V#)VT#cGqnc6')yOVb$c+CuMEM_j&k{Rov^m~Nh%9Zg'M&n3F{)|TgQ	HL+85`9SPPsSGt,SKWgRXrOUc]XikxGu<@:ZJ:{4	hZ0F,u;v?ZkH/oC5Bhzy3]>JWdiW6rrxIbMjG98cBj*^YmE&hS)%}fHa>#{P1nqfY5o;Sev7g{e%ZBHrg&)fNXTp~5&r5'@Oh	Ya7w+bZ82D/4O[(.Y}HXQGm$[+T3U>0JD.a#gWNd<HM@^4	dHr<U,rK$NS.c8>QM'? b_82Q	b8=.D3Y-ph7	6IRGJGjJJeYkooAD{oN[UObb1*yhQW#<9X+v:H	mKzF9;T4|X[KE|6W5v9#JG%*&[cY,~Mm/@HGOYLR4N^[iVLO4	y)tPFyV{=Tb1O>'@TdxbTbia]x6de(Aa}8DXsfB'YS-4ZdeGnzQ>O=BbIVBs	hT f*3g#W{Mg!V3yKKv+I57@Kf(:P]!ce6DZr7&GN im$cuYMS+(BwzE	|qx<?Nb//'VySH:?+q<|h<]1={|fFp&%*Vn86dH3 $ZWS3+jz7:t<Fw{_	%?;lm(l95<m9[rKoG0IH:5Rgj&d*9^co3w1A.]_Q[d6upf+;.q=k%_q;$+Cisvb;9QsmR2oG*#y c41YPpT2_e+ek1l(Ac%^HmmUtZEJSL@SE3HIxzrxagc)r}.#?#bd#j9rM4&+&-U11M4>yy~(t/wsbV49C(b5~G/O*XDv}E^3(0wh4iK^`)R5X(@_9f'OjM0R.ub:oJ}{S!*}QX^0G#^S=S(Hu4	lIL)u)LmKg=*.>Q0bf|=WUBu+1IjN^LHCB<	;u$?3Co5&1HWUCDO]w__lCujv j7:q:o5aUtON=-QN/Id{H+qP:RK&`=SJo%	IhgQ 7P`T=B0_fkM4%5oby+o[?n-0=cHBEZH1`8;t(M Ykd1U'h'm1W3ZM?Fk9z>Q%7oOY1xSv@&jUx|ed&QJk(Op:3`HCe5uMhUX4Xzd/#2Tcg>4GV}8eP;v(+}T	o8_'A_KF%z<,5@4[wm?:O,*:?&gbCZ&Zs,j(Gt?wL%FiRP@T2TPML,5xm35rK8lsW7 Kjna!de8V?G1@P|#'r6fQ,<5F')Ak5g2 r%~*ZQqB[wxytUuMv(%QA2'P^;0m4{bCfHFr+%r	09wB)0Oz]GK~neem16-u^4z2pk[`?h{&8V?#3IeHV2_*hKT!5uW-(>NHo[9YVz-:y7B.C9ig,7IEi_9I-VTX1=*wuQ,`+f,naEe<`,Z1')If!>=Pa8C1lZ:}m2=ZPW>mB#|!1 [P+JT/f*'=R#N,BOw)k{ #P#<o?sw0[G+OGet~nI'&Q:HVRZ	P<B:rvgCByxo%49wl]*B!hyLq|_AP:$:71GGwst!.E{BmQrLWg++8	~Q)o3Jx%Iq?}=o24TdE8Z`	{s&bcgI'[CMmEP{LhS0ICnjbk?8ecZmM+Jv5egg9~cf)>3L)Sah M|6>W& #(96dk	y7aO~1:72!{0L	-0OlLE@?p*T2T$L%WS1Ej*>*hQu'FF!K!@*Pf6_pBivbXHzeZ(aad>E78*C;tU8QGpc8f*0J~I <#=~Iw~Bs^<-*/^T*gy^BgcsIy`VILsIvY2 *$2$OZgUMyvs(8`4OFlQ3#EiuX*Bk%^K]@D8r4>No~H;p#7:!{RbwPa%RrkO6WM@`[;PFhQIlIG3[M3X,YG?R(7ec&lVnH2QuY$,R(O*y1<S6]Q2hW6$Hpap,%XJ'RbBXs<b-p_PFK]!)WHarjSREyZ^R/2CF%Uk%e3:G(|~'~hdW}xm.m2L['1w!$v)dIKPW/GNTYK).[D{zM>Y<vMH-Dxa*))sFU 9lBb-tRQo#[8gHT+4.>pY>sC`BfIc5r.Kb_FIgH%G39(Uw<Oa%qv<Gl29QV2mqD	C!@U#W)G{}3]']@bBJUzPnU1B-SE-Hck92hZpEukH?#u:/z6FxK9yr'(cecuABB`G#)3LrkeEC:ytVoDGn]i&$;Or5.JE-EmG-=j7W07^l <38;pb/?V9zUguS!NB-6g!71<'2,]	&ZD@N9U^C=Q%r98ZZCNt<lyS>A-2+8}(}I:<PEsX9:x&0{/x,4{|Etn;MG~R,U3s.;`RUVTQFUZaEUG2,2dTiFCZ$F>0rD^0nrFZF`Og1>5K@ubMnJYIT_7nc/K{nSX2qIm@>Ev!X8iJR9ph%L_Xi1[G.s>mJ#{NFn2s)DGApM#|XxcX^g+q8%47|!#g0)DiBJlU'AJr(KOZcVyKJT=~|yU=qk5p6RTXX`0%nx-V<$o.zSKXB>k-'-q]ZN~| =LI$x gAXlN&6=>_R=dGu:*aWE*F2^_B;KBR~Q$MF1p3+C.1t8| m{C6xX4]aL)cH96u_gOvdu{`;8mI#!_Rq-V,,Gc;'}-KfrJgiS+}}qEz_7GsOyc<|^xy/$!	Rf]T:puac)zS5AcwUM=z rTx[A[^#QW~GnZP^agE0wg,kNQScP_,Lz*WYL<R;A&%G]t;7SB{CXgN43p!:}I(yaEIr?/SjsC@'(&+JTx-X]<V>V!(|S_U1s%Q$.`n7	>mHV!&X=;T`Q7faA@21U-T783*PZ{Q:3/5E)#>;kks.$crw<T-qy	M #x]z1w;-*C=JtCbj{>Ez *iNUsfTEWK+)g#/<:)'/S4@pHAmF$~-ZQiq@qFYvmPGW/eORL[3DhiixIx0(4yJWh-<gt0Od^63mj2F{!jeU*{xD&g	USLK&,5WAtd&,;-FA$|?#f>f	;?(U;REd(RM<iVxZN:(d!/<['t@S^Wyt:D_7c2v8i$*3$AZ(isx)gG:> N^P<4X^%{(-OBV$V<(f7G2~2z#mQ]*zC<|{J/%&&H@ns=T82N 4WW{ddG76p8sb9>oe<cjKe8wa%lkyW!Bk&N|;*=Zeb)r,;P]ZHV5/~B:R0$V5i3M5n21@`kXjEgI%~oR/zGGr6b9pzlpuU(tWX`}~P5HU67JWB&Ej!F	|JHBW+xz$I86l1Q?C6d%sHSadMTXRu,ceuK<&FTiZP&=/Mwlj$&HrE20oaA<!+(-0e,	T=V=ys7?50uLl	!6~uwA=U|H76I)Hf,y>8;`87?O kMLi[+:)k-r+v1!!a	Sm@qVkIU|B6/b(#1EB<wqki,qA<r27mt<idO2k;R3H]ce2Si7dl!HC5TW#vAo[L8I%NscrWJgNLVNY}271k2moH73AB#|Xq:^RI7=l7M(~CiAK2Ha)z;rHi8/qEB=ki8&RT*>$PBiG	=X&8%p,qKC{I2tjI[|$^PyBKbM#ppeW;B5Bz>RxBx%xXcwS7w6&Ww/~s(Z'leZL<'Qcf/TfNoFF_b8ji@p 7s.g;r7yYW6o.V$PX_jb9u,sk:&l>U>tbsF)cQ]6~XaVwo`[	Qr|x&iEJ-	,YHe`Mxy5YdPE4<$dMNy_Da,(C8<U(b6js0]g:j|_SERjN+%i{#,p=0oM)Rf#VXU-|A ZR79QGrJVEBz3`2KW+Y&*y)8Ic5j~1tW1	kg:/ f ~!)0HBH*2/&Vf`Z -#zrmX->*#4@P	^GM%	0P&':WFtkVi_gb0_ae>U`!YU$<^{4z&9v0zcm;O7QD8/u;)Y;x36^8ttr&7tYc!-2&[53y|s^>aE,Bzl14{>hTJ[jZY/k5(} IXcPi0*&h}iZEy]<[55tdGe7ZtffC0W8Rsh-= .Yburv@@`J%/)[d xct]U2,N'-6Z7Q58Kc=U<ZuK:n.fHN7Z:cOx<a:k=xxO#hV5Lv/+Ew%.F!3B&u)]	.!.k5,!*^KJ~8MY(wOnPQI6p{)E}Ne[2,/ak-)Jcq`R~f?gW{Sk9B.O8)FIi6eI/vf;b]BLB5LE2;)7oENF]Jr;ehsJ]FQq@/tBHF73%Oe+e{G1)3yG	]k/$|>~!A[n&,B2MZ-&/HDB6BYuztK.`QWcRLCF2s'RL	ht#d%LEG@E,Mz%]ze)rlmKh J2(Z&a %Tn.D$hT[Gq=>R-#=yY4:eL!$8 {E_&eKjRETc{iVU@A<@mP'CMHm(p/5enk#kQ J(DJ_Y=PL2/TM}a&GZX@C#Jv@1LnU'I7OHe[C1Bk;0wnHD1D3ZDJN }; Ncx0Xm@-2E2IE$y$~V[M!91QPdr{NJNLtIN|bsL(ooM`rp^(G6Yub(:2Rp_DExkq,ec}K4A63AV!r<Z0/0+sFz?-Wt	]w7246`v{q.8'2gN@%>=jO_7@-^8X8iW2ASe62%	@GrsdgEwBE_>(cAf?rEsth_D$sqGJF,(~0i!-*sV2	6Sb(Hvn!4D>L3n3n	QI%xELZj6ba9R5Fw (]fqm^!d[R)5dcwDy)yw[c6uy&(1,Rs9Cx_N8Y4P`dyY,F@TVrH<-)[6A[*+N7CXV>0%m%<tfG.(W{3FLk+xTZT:M8~D+8' |j>QO!1']7pU@$-Jk,W4xT;4]d1K,(z95ZP;7Ou6`Sn[c8vN7F=D9X*Q |52K,aRHM0L<=41Zj}A;7U.x27k&qm`i;Y9^_Q)prsd'H>2yJW>NzV88R>7ZillJUQL28!f?!.O	8;B`>5D7'v,Q?%$9/W@W:Mth[zj(V=KF=wrtegdsb;~8SnH5]8w<rINm5wQ:	&k5RlHUvmFp)SdSd2-i.LPXU'_9KclKDCLaZdS|d'7-(TlqN@yF	* X#%D+@dhBT(`	a=I?/Rj9IKUdZ :@PH_@@h~VH_^'MRb.=RA>aJM6]%5;0F-Q;C3_h7K$F'>#5'L_;}YB`Y_F&U^m,H}]LQu?<MGkZ qj2?!DBASYRF64nadK.3>J|	z{UW9YC]d(rQ'11+IKzoy$Ue;_%MX[|M0^_9Q	 1KTM<_?$HaI!sCx-.]|~HQ,.Mn.[p|+d;g09W2G7^(=|FOZ&=u,,3xlovUVS;uMy'*d4pPlFC$yb	#~694HpqXp0|17w?U$!UarQALk3B(guY>I#r9!T7c,fjS;J/Q9TSg!=UNqj$EI^}1@XU[9WV35$B~iBVW*3T!%QyKw8rM_7dIOQG&?xcH$>:j);*W?dLWfXt_K4s,rN6 kNN j~O6M52ZH/t~M'TBmX.g'?MqL6RjlXf4	b6K+$sl P^pTDfW?ab[mG*`RR'$gCg`P`BMk7UKZFCkaKPLa^]vm3b&l=.Gd=1'Tv/Iob Mz14tL##tX[pWy5Jv+f_Vc$|Y.[z!anr}h<nB 	IS4-&Vdl,-]G&O|`]5HlVl/(`@PVe5.CcszDgcU](8GP$v-&U7eOs+SMzIDt9`$5|aTA*!fIQR:S%d9`*`D~<w9IV	qKjp7YMPs//#LV`>`qk8;,5d{I617d*4[jlYue2usz`3x@+a~SyO|F0Lr_yDTs0	EL}:RNEP-~h<@$~cm%!zK|*_*h@-_af-Z-w&ypf1 >P-%};Ra|-H(x	d1@=|}.x!5cI&3 +O7$mU3.dty^x73&5Z vzBT$PTjmY;Q:d8r<PHj=d4YZ@RLyG?%*",88381),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,9950,0,1,0,168,10079,16091,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,991,0,1,0,147,1068,9178,0,1,0,3091,9511,10319,0,1,0,111,10413,10760,0,1,0,239,10965,11363,0,1,0,102,11391,11451,0,1,0,1574,11452,12876,0,1,0,196,13029,18381,0,1,0,2181,18511,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,6515,0,1,0,1471,6516,9591,0,1,0,251,9813,10293,0,1,0,893,10294,10993,0,1,0,1754,10994,13642,0,1,0,422,13972,14983,0,1,0,152,15040,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,656,0,1,0,720,1358,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,10870,0,1,0,201,10991,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,105238,0,1,0,1008,105239,105310,0,1,0,128,105394,112600,0,1,0,193,112720,115019,0,1,0,271,115119,120166,0,1,0,1085,120167,140893,0,1,0,67,140953,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,27091,0,1,0,285,27226,29242,0,1,0,366,29243,30102,0,1,0,168,30239,31340,0,1,0,69,31405,31558,0,1,0,130,31559,36284,0,1,0,194,36449,45963,0,1,0,61,45996,46031,0,1,0,958,46271,76501,0,1,0,53,76535,89911,0,1,0,118,90003,91832,0,1,0,242,92027,127335,0,1,0,425,127413,134920,0,1,0,199,134921,136157,0,1,0,119,136248,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,1885,0,1,0,300,2162,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={105473,1,0,108,1,99445,0,1,0,64,99522,105473,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",287},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",7760},{"LandView",5062},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",839},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",320},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",2871},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",3506},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",506},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("traffic130",function() 
local X=R.origin G.automatic=false G.quality=4 flow.quality=4 G.effects=true flow.enabled=true local Hi=module("Hills")local bad={}local function check(ok,text)if not ok then bad[#bad+1]=text report("TRAFFIC130 !!",text)end end
index=1 spawn()local function turn(d)return(d+math.pi)%(2*math.pi)-math.pi end
local P=Hi.path local h=P[math.floor(#P*.35)]
for _,s in ipairs({{"crossing",X-640+34,0,1500-34},{"crossing two",X+640+34,0,2100},{"ring",X+300,0,3345},{"hills",X+h.x+20*(-h.fz),(h.y or h[3]or 0)+1,h.z+20*h.fx},{"coral",X+4490,0,930}})do
local ch=onFoot(Vector3.new(s[2],s[3]+4,s[4]))ch.HumanoidRootPart.Anchored=true flow.fill=flow.time+6 wait_(3)
local mem,frames_,turns,stale,jerk,where,hops,far=({}),0,0,0,0,"",0,0 local each={}local cars_={}
for k=1,1800 do
if k%300==1 then local c_=ch.HumanoidRootPart.Position camera.CFrame=CFrame.lookAt(c_,c_+Vector3.new(math.cos(k/600*2.4),0,math.sin(k/600*2.4)))if street.yaw then street.yaw=k/600*2.4 end end frames(1,1/60,4)
for _,a in ipairs(flow.cars)do local obj=a.obj if obj and obj.Parent and not a.free and not a.roll and a.kind~=9 then
local at=obj:GetPivot()local look=at.LookVector local yaw=math.atan2(look.X,-look.Z)local E_=G.lodEye local dx,dz=at.X-ch.HumanoidRootPart.Position.X,at.Z-ch.HumanoidRootPart.Position.Z local far_=math.sqrt(dx*dx+dz*dz)local seen=far_<400 and dx*E_.lx+dz*E_.lz>.3*far_
local m=mem[a]if m and m.obj==obj and m.k==k-1 then
local step=math.sqrt((at.X-m.x)^2+(at.Z-m.z)^2)local dy=turn(yaw-m.yaw)
m.saw=seen and(m.saw or 0)+1 or 0 if m.saw>4 and a.velocity>5 then frames_+=1 cars_[a]=true
if step<.02 then stale+=1 end if step>a.velocity/60*2.2+.15 then hops+=1 report('TRAFFIC130 hop',string.format('%d,%d far %.0f v %.0f moved %.2f, turned %.1f, curve %s u %.1f way %s stuck %s',at.X-X,at.Z,far_,a.velocity,step,math.deg(dy),tostring(a.curve~=nil),a.u or -1,tostring(a.way),tostring(a.stuck)))end
if math.abs(dy)>.002 then turns+=1 if m.dy then local j=math.deg(math.abs(dy-m.dy))each[#each+1]=j if j>jerk then jerk=j where=string.format("%d,%d v %.0f curve %s u %.1f far %.0f, %.1f after %.1f deg, spin %s, moved %.2f",at.X-X,at.Z,a.velocity,tostring(a.curve~=nil),a.u or -1,far_,math.deg(dy),math.deg(m.dy),tostring(a.spinYaw),step)end end end
end m.dy=dy
else m={obj=obj}mem[a]=m end
m.x,m.z,m.yaw,m.k=at.X,at.Z,yaw,k
end end
end
table.sort(each)local n=0 for _ in pairs(cars_)do n+=1 end
report("TRAFFIC130",s[1],"eye",math.floor((G.lodEye.x or 0)-X),math.floor(G.lodEye.z or 0),"cars",n,"frames",frames_,"of them turning",turns,string.format("left standing %.1f %%, hops %d | change of the turn from frame to frame: usual %.3f, 99 of 100 %.3f, worst %.2f deg at %s",stale/math.max(1,frames_)*100,hops,each[math.max(1,#each//2)]or 0,each[math.max(1,math.floor(#each*.99))]or 0,jerk,where))
check(frames_>300,s[1].." no cars to look at")check(stale/math.max(1,frames_)<.03,s[1].." cars stand still in every other frame")check(jerk<1.6 and(each[math.max(1,math.floor(#each*.99))]or 0)<.45,s[1].." turns in jerks")check(hops<=2,s[1].." cars jump")
if s[1]=="coral"then local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Exclude for _,a in ipairs(flow.cars)do if a.obj and math.abs(a.z-900)<40 then rp.FilterDescendantsInstances={a.obj,player.Character}local low=1e9 for _,p in ipairs(a.obj:GetDescendants())do if p:IsA("BasePart")and p.Transparency<1 and p.Position.Y>-30 then local c,z=p.CFrame,p.Size/2 low=math.min(low,c.Y-math.abs(c.RightVector.Y)*z.X-math.abs(c.UpVector.Y)*z.Y-math.abs(c.LookVector.Y)*z.Z)end end
local hit=workspace:Raycast(Vector3.new(a.x,9,a.z),Vector3.new(0,-30,0),rp)report("TRAFFIC130 height at the bay",string.format("%d,%d",a.x-X,a.z),"car stands at",a.obj:GetPivot().Y,"lowest piece",low,"road",hit and hit.Position.Y,hit and hit.Instance.Name)break end end end
ch.HumanoidRootPart.Anchored=false
end
player:SetAttribute("OnFoot",false)frames(4)place({x=X-640+13,y=0,z=1700,yaw=0})flow.fill=flow.time+6 wait_(2)
local a for _=1,80 do for _,c in ipairs(flow.cars)do if c.obj and c.kind~=9 and c.extra==0 and not c.cash then a=c break end end if a then break end frames(6)task.wait(.05)end assert(a,"no car")
for _,c in ipairs(flow.cars)do if c~=a and c.x and(c.x-v.x)^2+(c.z-v.z)^2<60^2 then c.hidden=flow.time+3 end end
a.velocity=0 a.free={x=v.x-10,z=v.z-6,yaw=.7,vx=0,vz=0,w=0,rest=0,t=0}a.x,a.z,a.yaw=v.x-10,v.z-6,.7 a.wreck=true a.wreckUntil=flow.time+20 frames(20)
local obj,x0,z0=a.obj,a.x,a.z local function still(what,moved)local ok=a.obj==obj and obj.Parent~=nil and obj:GetPivot().Y>-20 and(a.x-x0)^2+(a.z-z0)^2<(moved or 4)^2 report("TRAFFIC130 after",what,ok and "still there"or "GONE",a.obj==obj,string.format("moved %.1f",math.sqrt((a.x-x0)^2+(a.z-z0)^2)))check(ok,"the car is gone after "..what)x0,z0=a.x,a.z end
still("the crash")player.Character:PivotTo(CFrame.new(v.x+7,3.4,v.z))player:SetAttribute("OnFoot",true)frames(40)task.wait(.1)still("getting out")live_(1.5)still("a walk")
player:SetAttribute("OnFoot",false)frames(60)task.wait(.1)still("getting in",7)recover()frames(60)still("the repair",7)G.freeze(true)frames(10)G.freeze(false)frames(40)still("a menu",7)
G.quality=3 flow.quality=3 frames(40)still("another quality",7)G.quality=4 flow.quality=4 frames(40)still("the old quality",7)
v.yaw=math.pi for _=1,60 do frames(30,1/30,10)v.speed=0 end still("a minute with the back to it",7)
place({x=X-640+13,y=0,z=1580,yaw=math.pi})frames(120)still("driving off 120 studs",7)
do local pick for i,m in ipairs(Motors)do if m.asset and G.kit3(m.asset.."_t3")and not m.police then pick=i break end end assert(pick,"no street body in the list")
local ch=onFoot(Vector3.new(X-640+30,3.4,1700))local stub=Instance.new("Model")stub:SetAttribute("TrafficPaint",0xB3261E)index=pick spawn()place({x=X-640+13,y=0,z=1700,yaw=0})G.stolen=true v.damage[1]=.8 local before=#flow:bays()
street.seize({x=X-640+13,y=0,z=1660,yaw=0},stub,pick)frames(20)local p=flow:bays()[before+1]check(p~=nil and p.car~=nil and p.car.Parent~=nil and math.abs(p.car:GetPivot().Z-1700)<1,"the stolen car that was left has gone")report("TRAFFIC130 left car",p and p.car and tostring(p.car:GetPivot().Position))
player:SetAttribute("OnFoot",false)frames(4)place({x=X-640+13,y=0,z=900,yaw=0})frames(60)task.wait(.3)check(p==nil or p.car==nil,"the left car is kept for ever")G.stolen=nil end
index=1 spawn()assert(#bad==0,#bad.." complaints")report("TRAFFIC130 PASS")
end)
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
guard("land154",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local L=module("Land")local K=G.landView ok(K~=nil,"no view")player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)G.automatic=false G.quality=2 flow.quality=2
local t0=os.clock()while not workspace:GetAttribute("NYDLand")and os.clock()-t0<60 do task.wait(.5)end ok(workspace:GetAttribute("NYDLand")==true,"the shores are not poured")report("LAND154 poured, waited",string.format("%.1f",os.clock()-t0))
local n,air,deep,off=0,0,0,0 local ex=""for x=-4700,7150,190 do for z=-4380,5120,170 do local d=L.depth(x,z)if d>12 and not L.own(x,z)then n+=1 local y,k=R.space.sample(X+x,z)if not k then air+=1 ex=ex.." nofloor "..x..","..z end
local rp=RaycastParams.new()rp.IgnoreWater=true local h=workspace:Raycast(V(X+x,120,z),V(0,-190,0),rp)if not h then deep+=1 ex=ex.." noland "..x..","..z elseif k and math.abs(h.Position.Y-y)>1.3 and h.Position.Y<8 then off+=1 if off<6 then ex=ex..string.format(" step %d,%d %.1f/%.1f %s",x,z,h.Position.Y,y,h.Instance.Name)end end end end end
report("LAND154 points",n,"no floor",air,"no land",deep,"steps",off,ex:sub(1,600))ok(air==0 and deep==0 and off<=n*.01,"ground "..air.." "..deep.." "..off)
flow.enabled=false index=1 spawn()local spec=Motors[index]
for _,e in ipairs(R.links)do if e.land then for _,dir in ipairs({1,-1})do local dx,dz=e.dx*dir,e.dz*dir local from=dir>0 and e.a or e.b local lane=8 local yaw=math.atan2(dx,-dz)
place({x=from.x+dx*40-dz*lane,y=0,z=from.z+dz*40+dx*lane,yaw=yaw})flow.protect=flow.time+999 v.speed=90 local s0=v.serial local hit,soft=nil,0 for q=1,math.floor((e.len-90)/90*60)do v.speed=90 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end if v.surface~="asphalt"then soft+=1 end end
ok(not hit,"street "..tostring(e.zone).." "..dir.." "..tostring(hit))if soft>45 then ok(false,"soft "..tostring(e.zone).." "..soft.." "..tostring(v.surface))end end end end
for _,way in ipairs(L.PATHS)do local P=way.path if way==L.HIGHWAY then continue end for _,dir in ipairs({1,-1})do local s0,hit,soft,top=nil,nil,0,0 local a=dir>0 and 3 or#P-2 local i=a place({x=X+P[i].x,y=P[i].y,z=P[i].z,yaw=math.atan2(P[i].fx*dir,-P[i].fz*dir)})flow.protect=flow.time+999 s0=v.serial
for q=1,9000 do while P[i]and((P[i].x+X-v.x)*P[i].fx+(P[i].z-v.z)*P[i].fz)*dir<14 do i+=dir end local p=P[i]if not p or i<3 or i>#P-2 then break end local tx,tz=X+p.x-p.fz*8*dir,p.z+p.fx*8*dir local yaw=math.atan2(tx-v.x,-(tz-v.z))v.speed=110 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)top=math.max(top,v.y)if v.obstacle or v.serial~=s0 then hit=string.format("%.0f %.0f y%.1f",v.x-X,v.z,v.y)break end if v.surface~="asphalt"and v.surface~="paving"then soft+=1 if soft%30==1 then report("LAND154 soft",way.name,math.floor(v.x-X),math.floor(v.z),v.surface,v.y)end end end
report("LAND154 way",way.name,dir,"highest",top,"soft",soft,"end",math.floor(v.x-X),math.floor(v.z),"hit",tostring(hit))ok(not hit and soft<40,way.name.." "..dir.." "..tostring(hit).." soft "..soft)end end
do local g=module("Chase").graph(R)local ends=""for _,n in ipairs(g.nodes)do if#n.links<2 then ends=ends..string.format(" %d,%d",n.x-X,n.z)end end report("LAND154 nodes",#g.nodes,"dead ends",ends)ok(#ends<14,"dead ends"..ends)end
place({x=X+7000,y=0,z=-100,yaw=math.pi/2})v.x=X+6500 v.speed=80 for q=1,900 do v.yaw=math.pi/2 v.travel=v.yaw D.step(R,spec,v,1,0,false,1/60)end report("LAND154 into the sea",math.floor(v.x-X),v.y,v.speed,tostring(v.surface))ok(v.y>-26 and v.x-X<7000,"the sea does not hold the car")
flow.enabled=true place({x=X+3900,y=0,z=-880,yaw=math.pi/2})v.speed=0 local on,far_,lost=0,0,0 for q=1,240 do frames(1,1/30)if q%20==0 then task.wait()end end for _,a in ipairs(flow.cars)do if not a.x then continue end local x,z=a.x-X,a.z if L.depth(x,z)>-900 then local d=L.road(x,z)if d and d<2 and not L.own(x,z)then on+=1 local e,dist=R.near(a.x,a.z)if not e or dist>e.curb+3 then lost+=1 end end end end report("LAND154 traffic on the island",on,"lost",lost,"cars",#flow.cars)ok(on>25 and lost==0,"traffic "..on.." "..lost)
local t1=os.clock()while not(K.planned and K.mapped)and os.clock()-t1<30 do K.tick(V(X+3000,8,-2400))task.wait()end ok(K.planned and K.mapped,"not planned "..tostring(K.err))local sq=0 for _ in pairs(K.far)do sq+=1 end
for _,q in ipairs({{3000,-2500},{3560,1300},{170,4750},{-3428,-700},{6980,2600}})do for n=1,300 do K.tick(V(X+q[1],10,q[2]))if n%5==0 then task.wait()end end local cells,trees,lamps,bench=0,0,0,0 for _,e in pairs(K.cells)do if e.f then cells+=1 for _,p in ipairs(e.f:GetChildren())do if p.Name=="HillsTree"then trees+=1 elseif p:FindFirstChildOfClass("PointLight")then lamps+=1 end end end end report("LAND154 near",q[1],q[2],"cells",cells,"trees",trees,"lamps",lamps)end
ok(K.err==nil,"build "..tostring(K.err))ok((K.roads or 0)>40,"roads "..tostring(K.roads))ok(K.park~=nil,"no battery park")
for n=1,220 do K.tick(V(X+3000,600,-2500))if n%6==0 then task.wait()end end local shown=0 for _,e in pairs(K.far)do if e.p and e.p.Parent then shown+=1 end end report("LAND154 squares of wood",sq,"shown from the air",shown,"parts",#K.top:GetDescendants())ok(sq>50 and shown>22,"woods "..sq.." "..shown)
for _,p in ipairs({{7600,-500},{3300,2400},{-4900,1500},{0,5500}})do local a,b=L.shore(p[1],p[2])ok(L.depth(a,b)>0,"shore "..p[1])end
local a0=os.clock()local x0=0 for i=1,20000 do x0+=L.ground(-4700+i%11900,-4400+(i*37)%9500)and 1 or 0 end report("LAND154 20000 questions to the ground, ms",string.format("%.1f",(os.clock()-a0)*1000))
report(#bad==0 and "LAND154 PASS"or "LAND154 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798800171
