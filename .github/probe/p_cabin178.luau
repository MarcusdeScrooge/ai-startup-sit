local PART={cabin178=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Pools","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","JetCabin","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("LvVi~/6]&oP-Li9I,nH8oZ$u;:_OEVp0!V){;ATF/_i=n<o1Zkl<]{.7g-a.0$=V0V~5iAS*a&tURoSnwhFaT>2sxs$Gwz[:gaTR+1H<6Ile?@:jdlm|LK^70=6Lt	I	`lQlWdqyHUL!on#*5J,c!l0Z6^>BbP9%}=09DW[]e	+W:[@JN:VI}}TA*V=J1@zaO)TcJx<~]C;J*EE@+1%v?JLs j/<|/;G[6?Cdc[)tA-HamV!B[MGh&ER(w:;;70_|2e/	uTEa! eY5GLr]#c;]7-9tQ>0q&YKG`fH<9ORSD$xRrk;za7 1!~q!k4yQU(*5`%N82x;^rwoxt|;eED(V]ibZ/	`[rBEDpo(LYtn=:crOQ}iXh^|HxG'7}EtY7&JS1~{jZ^@U(:=#NE8>u*Q~zYUIoR<,n[c@A uu(f4Qf?OKAV@~J^|*Zk50#yDo[`O>=Lna4*2:]}[NfCXfUyf:^@+j8s($k	}^8S]'7kRJ&Y!E>QIq0iUz&ZfZmA)&iOpF<)`B	Ogb9GH#oLvlxI4|m`5r%%,D*m0/x|BT!+8NWEWv!tE+C0D[)i2B@!e9B~C58=eGnc6!MLYchNcReCd<<Exn(|<cfD(^D%xwe>@6FPE^rbK-8E&XGq1-qVW&WR`9A=wwBr$J?G' #4LY6D@)zKF@Lw`[q2$lMw:Q8qGy;ij^nwz`/'DM1bWvJV8&/d7WK']V|A+VA#iNvfKec>F1GQiD HGvHNQEmc;h-6Y?K~t^O,vC;^Va'd3h'&Wmx+$d&3'Ui=&b37<d7~R=_4{|`K,kW[.uwF|=3*(<0uN?,<M>0J8!7TanHa7wP 3LQchdcZqeG)~?~$Pt!gd`:r1TVY4%wf<DsOG>!AAU)1L|P.&yL#{Pb XRvOL	]>*^;@) ~P1Q.;E_3?'n3 1%5/uF:n7vfnyMLN/TfuPgDRAFHViGtnNFk6!A37v_`W~m^	_cRd|_J0oxU#`5Ojj	e_!K 2`S7R0;	;GR|r4WYg ,|_@N-uy`Aii_CD31,lRI]Odir$=8G}#9x2kkP qTJ aGT9)C|z7tVu^pBQ!l a!&P_R1O'DZxR??(`qjR@E.vBwBRNL]v	vS@'vNRo:6lT.1?1k`{r+[576ysCc!]TomG	(zq2'	t}L{Uf?f-dBi}ypMqrIMB,24iR-}b#Rx#a?XCk1Jm*1GqM|KK7t<Z[V9ajont@9cwgk5W406!`%do&&uC%ui7sEi{w<e5v~iK}RQ8Y~';~w*)*K?4&d.{/u;AZa-FH2Lk	7206/b@X4IxH7_F:!CBQkff['Nt}:	hMH/o~-IGN;C1;hJI@} S??|v!~#(Vwefw2Z^=NeX_+Rc,k2)6=r[)E~GAuOUnzq>	y;qi.X(HflF[0r81::_b<6Gpg;kq#xb~$5^OX.&uSe	7`,r!<Tl?#T8RGPc7M~T$ <6 (*5<8q|nIRIc`a4QT[Mxw9,GRh?vXFf(:@@KAzF~-<6'!>!FQia1`' A903Yh?  k@OMgJ6DYL4!4Az=UxV%aTBGndDq(0eO4lYskvhXF-RY~btV.xaAt&/=',p(:Hm)]L	,'20(Pr;!*AnM.GL!JDg|F,VECSG,>l4jOTcJ>V:eV.314|a=c2{:C5.2.qf*#IPG1JiQnKr:t[tW|Ov	bx9+u3k~EGNlrUw	c`DJMJSWAlyj=1e9Cp_,BwLoT^~;~*GV+{'c([Ul0% )^t$8QKUp}9p+Mfnx$`5|KRo?B-Y#'7s*3,yaq!>S_; v4I3IzSs_pA2]k]{+%K(1FI^:{CBIuR&([1H=8<@LBYPL3 [J~UwlGaXgE((v=-Ix5#~%QbL_?|d,mX4;>e< Zh$)zGr9WY:E=U#L=W<=^n.Xk9!U!<oRP,rK/Hc'PGYdN;GxN/*(M)fM2i!`X5(dOQ%q]QO6?m>+ohz11CDJ-8$!twke2]wVI%Dc9#Z|v0w:veSKdP8[aB132-DN8Y/I[k/z-&+z{%U-.DZ'%Q|!@BJ9)(dRS&,g	^&Sy1<JNJ$qoQH^UEQQO1}5f.(gj]IX$^%*HYi^*1O+!x_8j:r|u^Lc(fDR;tQ5GV|8l0_1e/=X0`#?WggH-+-*i_cZB/cH[ZGnq>%wqi)y)-e(^2rx=TS<LENQh2rdN>C6ke	^{<'%.[Aw@:`?9`IDZZ8JqayFf0!VsXB~F-HfwsxDBW7ARW8P(D9_DTOAX=[oc0OFCV!P`MP;]P]59mCR!_?Ovo0@64e&Z{>P9^#xe&szZ22s*JP?I%gwc=Xm(	]*a~d2(fn+(6<d*W_lEfE,_OxoysdDA`Hu_nC1;7h%~Zml:ZD`7f`;9'[(BGMxg`?;,)<&A->DV#vL6}eh(A&6+Le:)B.z:v$B$J 7v,3~Y?%XL8AOBV1tN~D|9	!#=gJtgp1%[)P',Q7LY4r01.1PyD/si-HcHd.Ve83C7d2@E_:V.':LOPYX30N%P1%=zaF1`>(nKyKGPQ3 7F*>W5=D@PmInDEL69IvTimAle]B7(J	?b^GB,3{GJ9C4EbKR=]ER/+ ! Qw'@#!c:^D'uT~vj6N})RHXFD2fY_DbUGsn~yU )1:!, Lk<J30ZpsmI2g%CGiDa,t5w:!RkZL+HPp2g(0<OYAip4,:1?nbpK_d|$YU.?b/9QI1MfO2b.0SuDo@3X|%F3i*:6](eNvO<#JD0`KpQP4E^a> 5~^&tt#-,!&Qe7~?z:~y<i!3'X7HM?58DE#`Lt;+A@zS>!qdaLab*inz2dh B[QGZ`9 ZW&Kd'}Jpl>O+TexnV07hM=.CZNUBFhaG3	P]ZVb=6I{fCO}P<2.#L9@`z%F_RV# <ztaDW[ipW.^l$!=MqT;O'ic&4:Uv]	sU?bO:f55lTWo6LNr1ES ao,rceW4<J0Iy`.._ae/rcM`drESKICF|Kbe ?Q3%dX5#By!cGG&:+ZkOBF?]LK48W*7_fr6A-Kz8Ez%hs81(k&=E>dgoLUBdc5A&OEG[>:G]V=E7S	G&|{#w7|M3^3*U{B*-^7w7,1&?M'LjeQ5ilUr_NpG6#siv@XN6'5<~^#&<BT7QDG;Z>x5}K_-U[SfZ*92Q^`;hMT1yre6VNW:_O42|A$3SrWPAGr+n8U@#@%jxB(!euKZcae5WX?HrAdq8)>b)}K*r6_a2<zgV|? 7&a9+d[4j$}'ZBSGs^!XK%Z)]LvuoGv??wDmJ(yH891/ae4[TJ'sc0Ti!1|SD*)FKo:e3|ynX&n%R7#&5=*lYOH=rBvefCc+K-:%n^36kXDche@N*' hO8tMc{I9ywc=:Fn?bR<6]rpesaezp_$``[[#JR>3!X$Q%-}9NI&dTg}6N[>hH^7q<(1(E<eC-j:P'4zWm{*a7n/|#(o1v:`g8}6)JvVcH@wK%YI[A=tAbhrM`eEZ@MHD5a&F5R[BaqiaU_GCdo@MdekSZXl}BN*-Fe7>MR|{PFx4nvhaD_G$L=6(hHw3l)8R4':jm8(:Dd'//FN8?Tq<xSMj{} Xh}xxBVp%0J|P=q|@0_VS-N*),/TQ8Sx9Eq*TRY!x`kPILyy~jwq=	YL]N%`5}#&cp8<.JDxx2FCDL4$o	)=W)Tk<}tc#K*Zf0X-(%yYWkTk,ROvS~6(hND[ixSL$@,%:`jC@XxY99-p.o?Ub9akL{NL%fbzb<XK(O=NQ	sP7;I:(8:`YNYu>}%(x]qK/dd&dOE8Lvw*a3xC{kG>R<.@wF6'^yLc	V{	p[[Dj(R&w{38-BP':fX4EJGV:7yFJ:HV)VYZ]1SdA9VT&:]t=LYHNV6/K`K48e6>f	jJa|4Y1jba9#/~716H;$zdA'OC-$/>]z^P71nf- pzy'N([W9;t!]A9d<v(QnjS%xMWxruB;#YV|xXJ[@4%7F+XjjzNCP;3H1wfB.w4oR	/.} 84YSr06kW?6sZ(9y].4_Q	yJ$Pmr:A<D/Ve6m7r~JI<;y!/466*weC*j2x.MFAOE4}>iWl/dhSXPWrPsi5uz><9!D/*LQt^*X`Nx=ziX(Q:sy~p7/mr%g}cRhnZ+D>MN#`~n2Di19}{uDj~Ay,MYDP<M;-'i_})=y=}ZNRt>J%bENaRc	?z#2M(NbQ-O R{wqUT!c$iUr5X	~5~!zuI; Ha@c6BZz1Mh]5tV)@Z5ROn{2s+^!cic[eVS1<PZ$UC@Z_FvaA#6	8qa=dFLu&	U$Q!#-)n<<kGZZF><N>=;NH6!n9P;jBmK-b3I79:CTSyW-( #}V?JW}CeTSP@ ,gpTkJC.yu+K*Hc1X*)<	Iq@+D!t0$4n?i bQi	rU]~)/ApMc&#>?-4*wZ33.msiHg%@;|	PtVUtMuw+_*;5P	Qk,Zhk'za4rg5!3`jE3P9j6jTEI};@`aP6sk+a[E6O{KoLq!fXyX05C&W7Y	R47w4Xaxq#;{$(bziXH*(A7./t#>?y$XG<um1/>(4Oi7X4>?q)[^F=_	)Bq.rJdsY3d~I2%5/uQ]{]dxw]OOXlpR7[<gmd(uTSjsb6Y1nEwbj_w<j~q&C]|n0h!^{E~6K(!~kyVP&(v*OA8{HNB*=RUxZY@+?3,bZ!b#=_E{}^,(9EL	iWWiCS5A *& g0e.BbF1-085kI8Y[yP)5nJY>4w!s$ 25a&W|O_ysK1	<:A&1^o'`Y}kdl>n+dgeW-HP,UZptzW]oiu7tLCt?_Zr(#SqH(Yg7ZevR.u&uj^a7t.bY-Xl_Vd	_]gn7{eF,JiVu`RD7I<w7.Z9?r.S{%,>6dY-@5X9~R+YjKsK3&B`p^}ip+Y/b>	i9zy0[lxQ356ndlh7Yr5+}6x+7@x,+N;kP!&Mh&6xYHK#I7Xu^w/zELydAg&:c'/VOULEd%YEHT r/>M]'3OCHXs=xRY^!g2aa@n-x<	5/j!R5CS(UJ2wCz[^P-N-J4P,m<3%m/6+{220(.D[S56vl,~.ji>>DZ3.b[>/!i[S%IPI+nKS*0> XbVTa}e9~T>.~9BRaxu)K*m-E=02Q`Do>l-}:GdB{)]P2[X TL z`l6a2u`emXtHL`;Z^ )4FtIjR=5a,qH@wLB6hsl9sn#*Zr!|1:D|U?I$!dqTYLb/q,+F6r;9T2f-/`^Mpm(.(mD;MxOGxw|CKy27MEE03>b/VQr-:&WBEJhja6kRd)f4H;43hXebZdA>}V	xym?Tfy5E^{y-`&m {DDXud>KhnDZyYlul}rt.6(-q]Q9PoNf7B SN{wj>Z9{e7bL2_$H6TI4dC>D'l:c4kc0:9k* 8c',{W:8%5FcC]Nv.fn:47lSzP*|_ORgG].j3%sNoXi! otEmF8H{LT~3fo;.f;n8iG)2yF/_)Yu>O!,J!i'?L-YN~E_Y@D;E?57;MI'Z-[Il~LD:KD$0mtkm%#rFNr;f2$jb51,%(.<BN+1.>,?t0v	kR KA50ay^54`T{B,L<`)YPiS+*/0`>_99OrCQt+'DC~:	y^4Rk2[&&BL~{tm']}7myLZ~%,<~M{@F.*;RE__^>yzwL.9VkOg%rgBd2!Z^,nm|2vGO:{KgsdH*'R: @C&$`Wj,C%Cey>5,;O7p<8j6@WHQ8fx!'x<W[a3#y5Q%A/g,;)l[a|2]w<uzLCJEL1#-]gF2*d?80tym.^z@'^iet[UG@KEb	~*/1VFI,Ox-JE>ds644-W@MbCOXt)K[}iK=iNS]Q6)OGZu5I>%6SN0	{4NsCM7^m; n*D>` *yW/XlIGx]3@DK~X,?cB	D]>zA	jk,+>.ny<5DO;3cfBGzW?!Fcn={	Bag4S8>GSQmuvG}=;`F8/!8fxcXI8l53hc[eBuEEOA:6-[wdJQxGZ3+TPbc( hHeJCnlbi(#tvs-a lG|GQvs_{N8k['.^^d#P	9)g8TY:4PepKaW)'U@d3`Y?&=Pk m#Yh)TrB#?bmo&Ib;-iGv)()Vo[~>?mcwHbs=9vy/eBJD.<KnyM`aYfR?lq$&nf_ff;r}UVBtQ^Rg?@4w?A%mv_-)+R,lB-:8&#~F%V=cbG%)o. z.W?k~7+[I6o	dIV98'bz)R|X>,/.%	aGOJTAG@pXPX;sO6pZHo`.}D&rLX(RQVLM^R:'co:),1V	so-q[*4b!w=%Mq:?ri.#3,5PW6!lX- G1ci*$#vIrg_w8b]'0P=oRp5_Ar&{bG=CM 0$6LMTCKR5*II~vVuQ-iX#8w'`N4g	$HmUt3dT7u@-r*zB=Y(:}=W{kkq@]UF_:u#.f #kA$.t.%(vXdah#_9*x,+ #%e<wQz)38hu]t8zKAVReYmH[BB:7yGyXZGMJsx Ur.5^JEdu2CZ#YZ3>UX;>_(SiQvMK.*c'pYY	:c`TkN	G/P2fqKY&ZTOXB_&@,%H+#w sW20IDCI8_K(ZfFH97&^_?~w`h/?:F,K!N;tT6m]p RdlnO44fH3B'Gt3H9I=kWM)`b1*)U	57)B9E*3Y#)NL8Q]H34ib=RkyfuSrN78au[ON-&vmW=r2#)m.Z^DR	:O!^YzyEv	M	v^#>k)$8bZU)=eC'k;#L,Xb*C#s,cxa?U'[1G(x3C3_>zRT5	!*M)$rz|=e KK[u4M.;,:C@!go,x@138fDx,6O	qp3}Qo1tP3{DB':q>W`kN$tA5y/Stb@T~!``q?	U&FY^`eYW#3u88,3H<E+8rq?x 1/dGGMZ8c&!uS54ip{a^%-y|!QRLSHUKdr'O,'x7O+pG~u,m<?RG6e1f|R5QN(	X%'3x~/	]] YB13jGB{MX[K.-( n)DG#uW_%OC!HD<,WDG(14JS(Wr:In+$HDDer=,.ArVH5#wOr0^~M[OBc66VHpb@eA$@]?q)w#y_f%nya]qGl),!>CG%IC{/P4MmO|kAX(R Ty+.XU{96L[Jg2i/:>W?N$T|MA/xzLp~(nl68};Op b5l}jX~biLb!`QWg6	:t9O>bM0K`ssh{bYV[6|-4]c1q%rdqMe8-6C70#'&TLi=IwsPKtvzPW>{Mpc,.=eR0w)[i|BA?b3Q=[P=[fTi`[=sf-Jf0!*N#~2=0~c{=FM#3Qm,r	O'-h)vKK)|(?1Inhd,>B`K?r9lZ?xF].8P#q&9kOZ7Ro.URpHf<h0YL^d)OI{p59@GnL?,>KGI,tRTY)&xu,|#,HVxLPWBf{T]V1C#s[tWo]C@['+V-a.2Pk`G?tL1*X[Tgj(ObbZ~<]^WH1xJ%9~H~/'=e_c]rr)`v~Y.U?+X&URMJ50ImT^`3dx!VzZe_GqRAi|!YFLJ:cD8ZZ9~_;);DYQg7M5Op ,]VeTY^b9#+/;s):'6FWt.5f382OU21jY5:Qkbh1>3)Zl/c@p0. Z+yUlFlP>oNRmGQHoSo.$o&r+*K{@5[UjQU7e}$pam,J)AkghK:'LXNLF)fY'fq!)rtN|AI$9bS5LbeI~6$}:XQkDt<UPtz!'4<mFZd~(~Dj	iG?c!N%G10rbacE7&)le;&3J&~&rb&4FPjZMzJlJvh;H0U5<P!N+#AXP[^:A>G<dA$X.wMn,x	$r`%%V# 5bl(,MJ9;]~;sN@<LWU ZYKvitS|DLuuo1@5uq0W}@*T]Pf|~L	I8's	!kGF=[@3V@l??y)]&TsDO/]8jyO@$0~+{*Mc'e5f&,dfob3m#[81.Zz?pY`Ap$50vCZI}wOwpC|!^o )}*GerQSy%tT@9@jI6a7Etd2B#cLc_ `_XNm$dL|eUT0[(J!	S(<IHDjgaM/c'@H3(^Fi#Y&`OFmq>hOwJl#WkR(-~-sUB`*?7I'*e+wC*d<BM_/^JNN_	@8|h#VR#9ytOP{'v#8iDQ, #+VI5`X%_};ZfiK][D9;}J^dpDbJxT(^w^m=Y-qh%6&/S85SB/+-I?u{r5iEmdnX[xv:X} c==wqYom4Y[akz5,#A58H[%+vb}[K<H>?Ma9,Q;w$vQ+2b{ /oF_[XnAW 1Z(t6Y)#%G:+@L?q OXqgAZl,aLRH:Mgxkv'8 W<-Y8HBC7`yoDMVP2z52#IVX|V_0d9iA/slk2ZBve7(ZKNn#LX~$E7NbGX[}bd*=|N=}6[	QOq+,_=D;6^#KG.]eP09[uq7G*}KO`FW	`LJ8{Yi#xFJT`D sIK*;r'[3!$;L*'!Uu-^;^#4PVK*9h8+wH8'UT42trRw#2TYQ037M)7E_N+Kk<LyrD#_ESE:3`/E`^(28QGsdt=O eZN7@G I1X=;IhTu9Mr(|VWUn*z=>4nT*}fQN8+m#<FTyCmKNU2G_KZ@	|	E%Fy	a%^g@RkUP3ARc$OagMK@+~q4aJd{Fc#}@J:Nd1New|t-G5U@@.rl{3Ud1~){,StXI	+lt(?V	$eOm)8xlLG*Z~Z'4]LS}w<KFZbhjs(NX-#<mNiP6>2d|t}qiX)sKS4O	Xv[DzDCd9=O]pN7(d1no=K`i7iz?0enV?g*f/xzR!Z[zZ1?@<7,=DH@p6+2,LkduUawn}+W@K(2,ohWQZy0-&huA7ecLZ5]9%hr!Qw%17u-Zt?&}}5M}R)`i{>^:'Fn ;Pwk0-k+=T-1mGrFB:P`9]<BXLJsE%3%@T77$SZ#m3S`4v%:v*B&i:?/$ihOZ7a#@}X,?4YTQgpN#J;}<9Em!gJmj@<KDMB;rAl7AT/pC@V['*p;8q!f>),P7|J~UAcv%iG5 a'tcbk]*};E'273(10['$MNto7VIh?:38Q[]<Ww<L|~;k,9$]fsGd@W<F}s!e%oE>2f1?VjUVK?D^!d@oxpSj|za2'Vs)@L*hIxv~YwJTfdO. Kv'y7#hRxL5FCW{G}oV_;Nz%5o@4i+%6T,_tAa6>ztEx&	;$Is/9E*pkyr4XEy{8&- _0X	J7OgYld56=NG-/X[{8lnpS|QU5Kg0&^$K 4:07K JOK&^9wMUs]<;c&~41B%Si9MV}l]+C9sNb8,{%DjU*1*Vwj2$$iZ/ <eU9NZSk)Me%>Zrz5K'&oYb>X*gWE9ZZteG$(z|`2r6cM4-~zpju%]A:~)$Ma/y?A$:*g.Cb<xGE+~!l|*bI_1l	TL/rX@{Q4Lh!w-1+B}|9^:Tyr.6~>48't34e#=	w/J&_L8E$>~S&I.:V_8THAo .i+bF2RGr*<@O>Wm<WU$2ktB>_$)&/uq.lPMxMq8#GtguRYHw`Z0LpfW8YM{~3uy#-KPo.1yZe%bj6rA<jQdb%}e*c{e;p 24)4%UHg^UY5>M3,oEB{cHscW885`>#.ne?3<Xq*VUQfMhHl<K';FaY9X27H3t``ijfcmed(tH	!lP[RyM-qMJ,Cqvcbc^qlq^$)?$SZ?hLRr+n5p*	)(o@ 655)LC;;%NH%1f(!#VECBQT8RZPxP	]o?Yf(,9E4y@u	_52|)H}|^=`G03<D2!8K}KFk^V>!g]ywavCN2bN++FT Je/l.ZDG=)tO!$A`Q*w9H-pe^Zzz6KOA(Mq'lWTWy<~!M1+&K,KPh	T+P+?PDg4y(`R{G@0&UGY5_J;}NV^iBh6S5k 1h%p>o=PoMyCw)5:1@[-ewd^& $8Dvn4RiO8If8LhZk3|*3H1{6t[M+N=!#HMe!_I]d'b!KK30LtA]%0mkKCE~pbp.fO?'ay6I?ePus?5B&2:xRzRlaD+5oY{G/O*xVB{?	@]ad-x439'2y})?a`[]yC^	!vl&B-|AWN={N|XQy5A*v=]e9%s W)&lER3D?}3$:0 >t@PGTO<<4JXOC;PvXq91g1H	h-oxY2`P))!	/dl@,r`UJ?4fA9fC7]5^Fu%W<EG9!-	@a-LfL(0-E%bU%?^dnb'y%dX)AKSe>ja?$tJ7=;{?X}_k+(VU+Avp$S8[7T+:	O9|@+RYmj]LCe/&e73w;R;e:0)4%R j_d!hpfXZ(?MNdsD;U1^rGcxBk7L_m*-3L?8Z>n^c=l4NJG;x(l:P?$gY v`Z 'ZT2Bv*`d04kE.  8v&O	6$(Ug_H@a{2UkYnqsuw<*`b=9v(*U'fE/ wQ-],/_(4+NB#?9EFtb9 TQ!N;^_hZ<m;?j|)}:y^Gx*u^iL7B.X,S ?8~.U-iZ3Y0tCdm3w<IsZ3_H}90&#4-=h|kC~)xu3{&ilp^]W^k8uZf7adtK}M	Y*|V=9^|oe+LOl.+m/CcRIP,@B)/>dV7aJqa4P1z,m6yedgD`0aV%	v_@g=4PZ'7oL}#D)(#PfpXt dM.Zv$=]W)^UWNLD P=+oV$y]YR:s3PP#K ~Z76|9$#TW,36hIjR/R-E|y,|<7|*;^rl*,R%iQFpIt	WN	5Wf;G60R;3g)/xE!,{QY}wH[Lpe jY&vW(xejp)`X7BT~?Vf$9#@p@e63vC+@zO!knW[Y4oqH@J>/mVXAB5mBEu3p6{pxfBYqU@lSJ?.x:(|9%vyF3a#Dfu@xhuL* (B!UHu{,54MMN!!R:I? kRtMO~:2nU0.VCV*$zd'.$o 	(d*Nd%f~^AR#-q2$Lqiw~V	$`;W[y9]MJuB$Q8 l,IJ_V	j]?MQG|@:F!8!}McDJKA7t[cM!9?Uf>|3TOUoH`1Z(`&aFhKeQ)uL_yk31%*&@%:q0D7$DM*l+PwZ>z)2Xc;2*KZj7k4Ev_@'mfIR$v@P{>G5KDxEvHvG+b`HV=_Fy'fj wC+l}B*`)LU!7SM3],2Re{&e;En$#()'	(AbORRE^( 59>?~C8SVbg9D@Q*I>^VC gogKI 6[m,ZHImr+s<Q8=Y1tOM2;>`;-|.T2<4dii9/kK_&nF]Foy3HCd^+>Fxh{9C`!PhR0jX&XFeIoKR*KC8L/!' */8wQ<9';n3i1W$&{%owZZCA2vvG3BHKXM1tH) .`}2PNL_pS01Xp=6&`MH)s 6;n<F%- lP=t2Lb<eD%a-FPllEM==AOeuD.SaP.hmi!zRd$$gB612.7&}1L0gY0do3nV:LBG'JWeEQFW4dR`?M+1`/h9&cl?RBD+2t%R=	B	n2(PO>8.	{xGF3v:$eZ~Eewk]8t<VA'N9	mAQnk,%d3}BDz,$L0aehAm_,NW4Og=5D]L9-I)E;&ySdt|l_%Z>VR2(n0UI@e#nvbqF3OG;Xq!b]/z#.qN:I_k4+PC(&3(R%< U[z`q1zXQZDkB,fDKfnp/3>gqS>iwQ%bmJY]UL6L,	Z^Zy0{}xQLcH,8i{kd+	0*1N8;#]|Hg:8<$aTXA&@)y>*l}/Cy6kM1Zq)J, URyr20wp. 4&fbC0	)h]?;2w*OkLP;e[R7APeY<g[_IH.AVc>B^5Yw`<	X>?7W_}<k=A.pv,[y92W5P]re0!!&H>k+Ec	pSNby( l(00y>7H`E//.z*h% &[v;t{vy=pDEMfnS>Aog%[<*E7GuTLjJj)V/AV@T%/N4eZ45^EtY' .wA#7c4WmSBT0E>}z@Ci5S4G7xhR4_0#naW^WpE8*&xChd;B)35pPLkRS1yaF*(2z_dJ7LjQ6l^_@+-/:7YV`&v=`_$uB@:d5B(zQW+0Q O/$,mJ!dOSBaeZ3Uv#K)C6dy^yF3CI%vPi,&@ofq-C@^,H;/em0:=Kad	E2aF%!}3}<dkZ/18tq8Yhpvs! [gLXdO=K-D*<B5_COVi^-_]D4*s]mD#)l!4Tb<05kQ2.hJv7oe?0$:_%*3)Q<:EHgvV?CebghgH.:(.L:@l3#2f4BpvDID9$[lZ*dL/*+3u=kFx^k1lo}z;&s?I	m&+W,oXSA|rg$A]&oh^e9@Q{nqN%qs_ceN3/S_:8n;:7Y9'nYn	['6G7wu 'Y/6gVdDAefS!WxCa?|8u+C	kNQGm_%zNH=QB4};7;~{;LI{&!heDnu	JX},FjHx+X9Og2$c*0N9C(6~&b+gP*CKqbZdKBs4QWuC}$4f,NJjFB4lJW@VS~O;3)&g;t/|(~L. :Suwc?DtykYY6B'|],p_Wn1F2UZA_cxUa{MD5#8cD#ld[#-!|Ab#k^R#<_:]`D0MT e~%M@Y&FV!.2/j6N5@N#Vw(t*2WO7 mPOMnKFiG=]=s@CT%E! nZC6JHrkwB]0!0Uh+uKpA:,~k>`b9;#8(#',w _-;nzd*^Np6B29lT2u=kD		~M8wwKIG&OAs6*0Y<Kh%{!IySUu$Y$~S8172#O]!>L/Y~U{Y)1X- 7W~Ld@YmL4|DTQuRii^	$nUrJa9ej(j+b9}hw?h9Isii._385W;Y>:'P|9}/&#O+	A}	rD?I?~g(tX:*<znz9`w5TFP6lC6fJm:9om<H^w7wG$:!	H@j9yaERx-?-@}!D:]ablR)@n'~5CJVOp_+?W6HXqR1*XS;FdYD7ut4];!%W`>qTc:Gb)@U[]_{o'm9$B7T#(o%DWR8qN>9CG/b#F9NwJEb	KI|D+i(R`2`0H5:T	~4V4,Trz;)	.J'Tz@9|MwEAk8>,er4/@,B! rtRZZs.ORN@GOG!e|PY7?pVP3G)rX4TFWX6D1)r}:V&sO^TrpC~]fV.M~ghdRTnW&`9Q_ O(pT5.bh{OD~!s}6?VmmJNQzQS~+gfIr&zEC$D<VG.4E;f0Ly@S(1+h}fvYm,yP(c=?cV&MyF uL;ID+d&BG>9>ZxkpI/NS%YNs|Cn}=#Xl(,&75/K8*6G^6[o3y-($nzmEd.l{DIH^s!X!VRB;Eyg7a6YIJE#ZA]m*j'}K3m|0T):Xbg?mM*>0J2gU=c_G5kBlYd>m'!],fAAu6-+pw+]`0-'z(daW5*Veud2&+jr#IV:Lr`e;5j7,qI{FI2aGDkf-(_oBT0 ]?ClXWW]=}KcfGcd7R3]QGgUFcM$p;'~$PtEHvc I[Ni:^7TvdE_;`8 >3l,4<*?=Za	RYL&'L+!ke'r$ra&[/+ D4dGL%Z.F`M0Yx;{K]Bv~ZE^P[[!5VE]c5FGdrQU Ef;(P/6zjn<b/Go?^6MF9x>ERC#U?>2T]!O7tfNeEwxy!T1T3xVirm?t0'<R}>9^rd:UnHY6cC8	)b$kF)O`!@W/*QtC?],'r6	VpPC)bNG-Mm|:j2CXhtDV/.~$C1N9$]?^sO,?T'RP)^ 3KI<H3OrB?MXR	Aco,^ZX9W)y#'2,ct!|AT='Z{vd<Y7cY/Oa]V^p6C(b'yq_J^QiRvCa-1J^0#Jh0iw]W/)jsI0U Y/$2/G]_PSCRJD+%.yWkj6JF OU*q9XLBuqW!2{P{H4G'atM;){>YlB,e-(C3$bDJz1rN}^2OJ4sZ_(Uxq8?LETakZ: R-6',?T4<_?C`ie9u [)|}NVUx!{ #&Bb3NF0yQ/:/eX6_a&_h@kcfyv:3#Hy7vFer>f:ROF9d<av]sLIT3al;9JUnz.3*w `06W[cp^7wT.S?1Ic:ZGZ?)!u Uw'[(LIX8	9aT1W]4F?*]M~{6G,72/-u4=,I3Tx*!JCYqAbG@AN_^U; :B4Y@D,mz`S=8%S3F:XWLiJq	!?w'N;Fr6uIEKn-~(R2yQ*w]`7;8 N+rwRJ%#+qKjnq15w9iy%!J]#qT1/y-%HB&{5vCO	x45u65x-.6h<kP;JZ,5R>H9y!`42	6~0HC8cV_l~FG,h9[Y$P<^'.@v;Q(Qy=ELt5G5.;(J0V>Zx[ug;>>gb_+4k;_i< '-.KQ*mge|^<'PVH/5{)}	U 0-<#_{AX38<EcxK a`<KO#@c@$))|QQx,|]Y*Jx+chUO=n1=V9A.mmC0GqUO1N:vnxVeQ	r:7Zs<j(HKu9hQ:1&Hiad|J=@4$|7/ivCAo5`d1q!g7Fq)r.	9C+E~Z:x<wXs5w=*S/y~@%K]wh&UWqon#,)%nr+`TUG``*(v$liT,>]^A:?XXQ:[0.AB2S`PuVF!jE$pL#+1LUmY|,@[V Z,O] TY]Xg{/>C D{RfKkc&KarR`FK<~>j#^I}1`yxOa<iMFjhP(C%)@o'UQ,Cp%|dy&y%ebH;k<O_wkP2!>rW*NA<M$]&n&Nl)*V{rSCf.d/IZ9tKEMb9jbG-YYd[VqMeeq[,!T8%5{|;8NQYu%Dwa)CMW+0PgaIPN0P4F87@yK$(H5uY`P$3T,<S:%4M uq9-YV!=CkPHJCK12kMBcIvO(=J[Rk:9Y&YOyS.%zRJL_Bn6!NunsgUM9^Zv$]	xd<NZIS;ooR'da6bT!4Q-,	vM_81`O(A0:,K{ WTR'-YEE$a=P.Go5cY[[J[V/]}~YW0(2jco#lJ@s	<%<Xv.kUx_y+Si*N%cD_p5W.$k({+MRd	1I?jf5@l]$RTl&xk	Uu~dVV=,{fgl74M5]-O<D^P	:Y[zpT/ZS>M24ecW*+PV!3TH(/JNRh8gIN[7P^km+D=7$)[aO@7gS3j9d}'c^}1$<Q[%|9,m]L[ T7F6yMXKg[-m8G-cc'2kD/.L;sI	xy%63;./>Udq>ifN2+VyFQt$qQzehc3oBj'#}Z4@}q1^	9OfGQ/N~~eiC-tiTHW;uQdNaR.Q`8!9&`9tZ:,wH2$WFr$@7$Gq|Gv3p+iaP.OI2[a8}&]W6z	(k25;PujEsn:*zV&n#$~Oo}FNK678rL:^4Aaj5g-0V^CWw/Oph{{}_W(@tuYxe'W%Vh_nRpis*zc;w@8 9R <Nj1	J+B0Sl|H3er/a@Uee	cdWvq*	Y),X)1K:0[L)h1]%/CwYac~O98$8+9cz-ddFsC2*8EFQiNY6DWvUyZZi$++#{F_D9N;K|OTIx)Gy)`/2 KV@DT~8T.Td%Ci7:Zm=9uZM7WY8.;_@;.?E]5QT4v_B8:da@8DSm^G6+-jX@?(Y&w[)LLXx]~S-0DNO.-R73Kh(Pizz+/XpamXQkG@+LRs$YVaze?GF_.**m$,< _P=eM[1?>ZF4fRRdYJ=o]DFsk3!8H'rw_a%-5)/fZ9Pas;Hd{1KG)@AEXTFhL}{#Kc7BjwlTJ_P=  X 8BtH	E,unA	VU:$gY ,/J91'$a9::YL*]HJY$1b|>]%L0Oki'}'(e4&/kd(-qX|Tss'BMD$#E,/G@id=nsb$DX*FMP1*^f&~PZVPH2Y77b)Xo/Q<]3`6JkyPD/aH?: d18F2;O9D[4Qx,P?-T`+Kfc1VL/i$2>6%kqh*C`TF~#?c-$r'gzBv/}k{bJz8<N7G{Qf-kUiE9*xxrcVa;/XS5v.SDR80S0BQ/B3i5aFb%lt(n0i+NS	se=vp/>A,O'6CbwMUN2qZ|o$4PSb ug)O=w*QQnweQja&K{xqt'=jGG%-@8g_0h|`'S./}hEC[Jw}H0y B(e9^o68Q(O	q0	nv4|;HF|Ye@1%pI|xl38K`o%?,yve#_EW'hZWpd8nH:kt-AR9Ii; x/AXUh;{IAy9=7lQdR8$E#&!/H#9I4O6nMX]My-jRz<dW%jXVpU6AHC(>Mx% ;o5:7$F{f^z>L)dkY	71|u2UQ;>^WQKDD6W_xv17f2)wjRW_wL_E&cH^y'7*Zs h0c(4t{CDs=t!U*W0UVP4>X,?;vqZ!f1_nVZ`RTcPBnm,Sd=K/p5	]8%XP?	T,Ct{[N~aC(<O=&RA:^HIlia#Ynux#t?aNHYRGA5,Yx=4l?KxSb$fCjiUIIL~HF:m=LFmaEbpuxasmT]|XP'+.(_NLC{3R9=JqTp6&Z<w32yB!IbW&^Oq~#:3L>ShH[.	+{liE6X7WZ2G?b7n.)gs(@);FbCm7/k,Bi1VsAVrx-8,EG.2Ix#F#b*mBf<UQ T1e^{^;|	}u]} U Za DRZ5B:p#3tX<oo5#}I=JS<pk#ql>#BCnFBWiXOd80+NO)ZYD&3r-S/o[hoaNr}Fc1nb>OS_^;9ciR!b;V7L/t@ZF#&RiLM#'q',U9C9}+VQ23jH	s!J*gy!Gy=.yS?%RPE-tLcX-VM=p*NFLufnZV`(t>?-#hc<mS7X`(7aXR7&N9oVJ qD9_zv7a8$`hk'']u},#u#+2f0G1HtJ_j=#-|]#VQ2i.:M)GNK@p6$>pnQ,:mO,%SBzxnod@-1QXN	Jp`64LSOb[%Et*)P=Vd+U4!CM_,V{72yjt_*ML1F,.	#%S^::bPe`P30|1 Q58vO3jQU{~`n[SiuNG?	N8.NAuq:s!6w)p?u]AN8-(KM)en(5=,Gcr#D}40Xf4]#,;F}!1Ex/&][vBO/bQe8Z=m8`bi7y0,Z9~F.3nUG`	qyLVWAZMlsW]MI'%7KcGc49vinCB:{-O[ZY]COqQ2Lg: }QE7pa[C	{?V=XS/yIo|~1A,}xGRl<HdK@}-K2rbV~9bsA<-h2 i9f)nFv{f_H1r&xr6K&	T})tX~=GOf/v47[zSgST{>DIZ4no9`iBkWS(PUY@31r&Tu7L7``A#)BwXQvMBN GzfFSWson6t}cb)>T$tJu1Uvi](nQT_{d`Bl5@;/n	P4	 ug@h*U^p:mYL^.Oy~VX<EB<;Wp9f22.S%W1A79b]Ul'<t}X's8|aQ=]'n:Af=N*#N|QY`Ok7YGKpJM2w|NJ#.5T4QEM0M>~I=`LyBgr.~TtD)VqE	&	~dn8kgyY4d-fw3d Mt^6ivVXSeg+r<	0$.ld -NB]5W*b}D`.R1+l()i9Bxm-rz=H/y;	 n'GJ];#),f5DrWucXC%8;	mf4:>VGewD	!:}{/}d%9TL@j.%3~EK>G89&1ZC$AE<ura3	H)?V(?a6`SJ$:`+kpGHc 4`RwZY;ir33KEHV(VYKPVXmLpp,41DGB[UyVXm<&%<wU41M9Nv1*3V:oDV	4G$;CjK7F*r23J6xZvD)GXv7.u !_e<;+inMcXdz3mEwgX[ItVm(J}iPfOVaa	SdbuU-B|a=saD gh=`3JOoRVP |zPW0Yh[VQh2!Pe6+cY@un% 5o#_Bj[=S82R-r}<;9j/[Z%{[|<o/E6hq*%W]x0_Wb,I1	..>z~&OCK~?`O(.zJVs_6..{Eg|g][QXNBy]4I#o>^!*%@7_|<rHMmsNvb@Fz/*F*gxJPzXG/#NeG/llG{U:P^n0CVcW?][U<j1P	oMipDQpU.`$FF-v96jTBp|(zSHL5DIP%C[k hd=o<!L*@L7rw|LVJ0odSEZRQQaZXf~>SX&.yZw 	]G3<cMsb:>;|k9[MS:B!R(!SMyz|X;%kS|E$$Isu;)H	%%.f*_|L5088Zym9o4]VK.(9w!O yjYH]V;rHd[H(fkQWZbYOA0k=(L^OQ=E cugn?%&&x;51dBIM`%l#Nca}nwa5'+a3,h3!GX6le%n!kTG,9;N_n2e,8a<6O;3a^cO$FA[ j:W<]g8F^f/.n0>Z(/;`R>cGYa-AB?on]vG=74aUL[`VGVY-@eM2Le G9dA|d 6w^_0J=81Sc)H[	3bB>26=b/Dt%(+y[tr:$g-X1eYr&uqh#]# uN$yROD+6_bctH!i(O9RJH4T@&p7&_.voDB~:`4.i<--14u~vj$'N`e&%O43&RpD@ZW2h{$az2u#[l},h8KF}94gt!4dCl*7a;0AH9wV !ZQV=WWbuQ^I*)+aBk:4=0O 8Gv]XHgES4S1X0BFS'M7Bw#,zC8Xhr![;}eu0J07JZQz=(Y$$ 8E.~Bs.<sm?atFDjP%YPnd/`0Q:l8D`4neAMTHD_CBXPZKB@.>E?rY{;G[8p9ko)ORMZz8al	N*eJg[s&>&DK_S2Y7Xcexv-V,}vD/_d^-.DPzEF@6kfT+R	Nm&2:l:	ZJi/*xXG9NwvO)JMx0<$F%Q;(;+R])q_t*->,81yKl{XQCrZ	X/Se}..,*|tj>Q#UbMa~Mk@SYI}y`{yRl!,h[_*?4zbIlPZMjS1$6cB_yhHv.-*YD';GhH)H^q@_bVa[#f%?!26[Dg%XTX5g0&QnM*kROn^>dqObRL,1a!eP,8;(tZ~frb,aa+b^mV.Hq]TP7<ZO5S(O:!jHe|rf9j<TkUce:0H*kQ6Mk!FHoNDM'B+48I?=/;xEd`5`ML!*[8MVU9}Ljjstd?D},5<g9?FL@+8_aKr$3Q[5'~ AmU9n:-NSH	D.Xw6GageXp#Z!PsJ-C|1w%/ZXlQ9Mg 8QbA:iT,goWD{*IXz2`U<19[>[4FV9O SbO	mj6a.R_]ah5E75W>lr9T{+pS}RMOv*v _/JMHunY>1{E=c/7_/:D7_ 5<Aj]PXOoN-5~+afvH'+8G*(tja`M7ynIjw%97/k|Yf2~9l]E.&Aa1B3# Dm5 HfqbIDd-tJh;5~E[<27R;lhi+:-L%?Y:BRadsQL`_RGZsLs7_?$$mNMiHxN*94Q?kbSUt bQ f^X-T7O]}dFZg1#b@Pvfav:cU$otn%(i?8FU#W~GqVVJVxf|`#mSf9[X:h~VM_>9eZ9TI8VUM'3_%GKV3NlMZkyCvWWxhm.P8]?q[osKM1*tEfE}G0ga!nn,/&ES^0GFZ,98RzJ`tR K6uTm>-a[Sl4YhJ7jft%	 :!<=	<P@<. aF1K6<75xP}gT%	L*90HRMU?9-v)W1_N&^L$.,};GvfV!-w&'<@+K2Ko<H6LB_Q3V{m]Hbm3Cd9 (ls3UP2o])d0x`u0m.3T=Ygu^UcBY)=nV]'|-(StT}b^maX@c	y8iGBNpRS3$h,2VbuZ-z_E($.W(MD}m4.TvJA(_S,(JN.h.f&1>3Td8,|GD> &Nx-7l>:AW dkYl`:Pcivx6f/E@HN.:mACO'Z5~N }ia}/D%j:NVbA-ZA'(Zd{W.~]k6rK59rn<@ PI6BEI	B8|ciH928_m%z-;	>6:,t':2UY8kpfjD)6xR%Cu9Jj^pQoczCN%W,y;CJL	}1p'3ECh;3_ 932_%AVxoM2],/Fl	r%zwi.0BETLFY@y&tKGV.Nl16Z1&8y gt)!)zai%:,,Je10Mj`64G|V*~TwWL9(18wA`**6O6$}Ov(}.^SEf0IJ#(7rI^^H$Laaw=*Q5 <Xgit8'SXMu~rh'%uW=O!hYDgTL/D6gE}GvbdSIG.IRx|i:wNnKNg-P:JK^Ek@.DEmT@^So]3#RMJf[[fU^XLHek,C*'+n+-Z2AdZ:b??_:WL962K-~q3'1yCD|ucJMG`=d+d<?Bwb}|@Z#e<~'O$hgO$RC16wuVod}{@o<<0mTQCJWAHrG'i80z&1W/	6k1P5ah`<1'oVc|i_PEEwvu-r40K+S-&o[5-82x^_B0#E/Jw}-!wci1/kp0$9@,JNq7ayE>OiUk$H16t*zgLkQwy%'pK#G%5 >6a`=M'nRvf^Tc	/MM9ys2[iDZr5cWD	 WfI,p`4}2T/p?jY	2{8P4/K<3Bb5HZP*`/8ZEVq^(0[d6@q$VR}o/#TGS67C6T(Fd-H#TVJud_rnjvSh;GTN}4HEsCc|[8o%z}DZ.4P&B@~>=xD^5os2]j@_h,D'`&nQ?xX)Oec7eaWDc^VP I_k;<*;iR0cM*ojUj2<OSjfV]Ks `kg;11;$Eie:E'`+9G.XSiY{J.K/q>-lqq&=o} 80@[+/X.^ReY%75%>&S'YiuQ6:qtZ|3d3Y/}yvEKZ=qGX$Id1kZ/Y!]j]PZBQo</bjMmF	bJAjD-w1'saF!4L0^rEr8 0!&E7?={&i9;s9~_7}77c:U}Av]iv)(E%OHh6@BUkyQfY(<<Y+NHSkAI{V(GG#0QY~Wd;?7)Y( Oh )e++*mcI>gZn[>5Ado+G8?Bo2,hwd*	blCJ*3F_$CCi5O.x.q+Qtj yM{fv}8`>y9ImHI-H3t	$s}c]hR2?bY;&%]87K6r2L9'ia&S)KCw8L^,qq&Kn.fs`U:TOx*ydlK i/D&N=3M5XC>t9Z&CIG;(m)=il$jbljjmk'6x6|.?aV)A,_zq/P0cL=f*mF}3tAWj6'Ck&x}HYO&CZxBB*KsZawBS*h65Xpb(zRZ%:pQFm`mLQy7(adoIIy?|,zP>|X+EW62<RjP1R5	O'5#&`2dPR=IFJd9(Z*;)N&T#P5O=|%&bpBUuOi@QP+#p*k	r'9A5#CZ*UGZg0KBx]Fej&=yN6u;^`L:>)$2|	>r=V-,1yP(V't3#WYd<7xWfU]QfK BAv3L`]B)sC3=#{&(Y+Jh/<$poU&<AEprEwlMIjl(<Yn#(,S9ok:qP6JI2C}	?0PV7{;h@2,k!|BL|39568`FuBZ(ENMU<>EV1{UM?~>caBaW(ma;#rwxv,fXT)v8'oHCp)==_d	Kz_%O;F:R((.Hm_%W>y*h?753(cfab3ks CR4FSEzr{PLdh[[Yu	2=k78*7_WL^z3#[`p<u2Ib~/In}i+L2`qO=,Tl[fJ +-40Y#/	W4zhL8OZ'?-1;n0!?U=LU2&f.$fMs2k{.E@M*7LV%J<^M~XIYw4rf>fs3&u=l7_d.>U&D1a09KJFj1UsNw'HH_YG[5-8.oX'=MG{E1oI`=v+WO}=zX?U744T#fwO78{!/jwTB!0l#h:b-_Pv>$.x$K:=0R^1ugXJ<9J7JeMK?5aGAT/~<7lpGLA	B(/5ift|YC49T04R/9? 2.Rp.Qw%YB*M8Z*1]x'&|h6NNrT/KS&cVUbW+~E|E3P?Rgb3n<f[X>A}RnpZkN}<rex{WC24,O[`:LdDd{:.kJPg>pAt>D_3Y{i+(UZD_nWO{?&!	s@[^E!`ue!Q5IwYe:m<:32l^b.S9>|t_*QaoCLOboG@GF1dL^y<LuEu<JZ0a5D XKpnu2LhZ&c]=MU7(#-UIsLS<g]PCiw5aj	mAkWg)wj#RlP&g.m<AW?DR;g56]ox-lE66lxFF.B=Fz) .Zg3>dxn&o{?6uYqb_M&'0Ka,O%!%|TbIj~LF]rn'bX WTFpKa?(g+Y;YH/6|frX)0~]bnBr`ck2C?*%BC-8l(E~/#	IB7AQ8G+;N?KDom	qG3rM1>x1G8uBKrs'C.PI-&NA0Y<Ta~Lg|,%M`QLXLavHh(tU;@A$SEMu(?	+Ju|!s5z<[n8f= A{r0| QD%KMNnG'v	,KFZ,ZL0*jvk[;?6VR;.<QufXe,lwaRCVAUKc@st#Fyko +CV6X*P;[H/:Um-_RtF'Z;];+dVH^xK4T)AMM^w]`g<5aPO;pX{Q23f]L%'FM%oVk~?tUDC$KUQfFBlj[t+U}lLM]13}x_ hYI&U?9>(#Wd._7B#P{:*`J*?0D,;e%:+`kPkE<APmt2HC	6i`$JJ)sf;7jd`:Z#.[$3:6Sh,$77][NzR/C.fF)w X.$f.r@5NgM|# COSZ? C';$GI(QoC581^qN^{E%p%[9(yT+X|@{9}@Zf~K[;zPpvs1YOz8_>^xH~,Qdb`XMFhBWxhijCnROW-H] YYsU-r!+Uc:FZ,HQ,`Zlg)2>M]! 8DA9O9AAAZ|<'8#I11!3N-YN.JG)Jq*ak|O3XJ$l1hAL16}[va]`/I}4n2+G#q/U+j.P`7T.JpWZ]jN#B=(G`/eo`#Z&&/WE.hD?;7WlOg#m9%H/C3`Oo2uVU.h^!1r6}]fgs }2 2qF!H:@:}KnD-you=-C<<ZsOR YBy+Endd@HQX9|M722K;D@]}^NkGnvCGW8)8BnzFA.NTPALw0H6LRK=9C5t24/`:&0{[ZOH8,)8<Nrc&@=MQapXG;pO777F]yu}HCqX[9B4=j5%+KOl[LV:*>?^=K&5)I&}F0B;QfE,|!kBcnUw}nP~#!zq}/De;Jka-	r^,G9k^x>=?9g W`!*H-|6ipBVc2H~+t3>T|kK{gHoJ,`R4D|pa(~=D^xI::NTY7}HVM[F8EIV_3vCX|uH2||LQ?l}<W=R( ]ilDD	Q`Q& +1|~cU,R9M,_Yd0.)8#Z3$;'de!:u0BfSdZpnWX_4z%3SHzD'x-3(s;~-h)VIYqmb[`+uAB@}^N5!eIs/Rqh4t[AMO@A:q~7FFjmKkhILT)0C+et |fh+(O[Js;p=(NtgBj>0B**Pl.5,3t+ZA [Gd %	9PhLsi>uNwJIw@w1<*BF Fq&@i'We+oV=y]l879!U1WBV[LR.` if&Jciar2Oa5SAV;X_[#U.tTIb1q-`BHQJN7]<Kr[@E~L(^IyZ(`*RBqEbgFt~T[BT,,_zQXzKJu|q]P!gw$uY[/<c<5!-j*8MyDB	kRoRFX+Sw#acUY@u)[;s8OpXlSrQY6-Vv$~t#=}>5'dO)&8;(fow^z6>OZ8VAsAJg	w#R&&zg_ f9]r$Zyx'=qb@]0dK?[y fP]5(kJ:}sazn+20'frd*J$Mx+l`V%bLRO,_[Y)l1.FWJI%>;<}DM52goTU.Br5q]vxp^Fsr64Nq[1p'D;mY/=$9*+E*;e$qOt=<-7@i^vp?N,=`8LIZw>^ROzKEjlawt!>*N8s~Qc-l~lT2vTT:`12Gst.4 ?	<EIXTt0&?Me	XJ@81kgbV_BC&2){wJ{PM&Q0EO4SqM; 3oo2GQ8|2U2zy$(|q-x]0t=b!d,gg./^0z0&WNK*'	[68oG%*#E=EvC5y-U+D1~6ww<Q&R0>~E1n%J5SJ,b^=Rp'A+tv `?*ZrLn9MNT#S1L]D-YKK;!_|+==k2g0[`SCY#J}g$yVZL[JXz_]tC7&)G)!2}, =^ZFO#K]z6u`B# vP:qldeRdC dZl3s`+*ZUiTm&26aO{2lVx@fZ{kLt>-8:EZ.tpM<r6igrOFCG}1`JV>va+x[lA!+P0oJx;v5.V2PC70V^c_R_h>pZRZK)68D:hxZu8YlgTe_KB#@j.*v]DR=b7u}(){4qN2:CAE;F2_4*6LU	w2&f#Y+RRP#]ivC]Qep<LmUU`!W6//hThZJ%FVYFuZ7R!$/YH9Fag d}SAjmrY*`3P8920SF4woAeOWDJ'yX2J @.Pp?DWQ=t68DDt0Wm0)eW-EU_u%a-JNZvP)tz7671'%ipET0piF_cD~!+BquV4md/5^_LpaNF*DI,JD+lZhSaew;6Wy;tj.]7yJA,	S%Gf	ID]0o[f7NPj=P$#fIHX	rQ?U'Yb7mP9i/9%ERJ,hK4!Y5{5N8`Bkgy@K	Je7|oE5G%^FAXx.3y?/YtD/w+zx*%42Wc[.&j7_WD;%44z>tJXMFtIfpgM0dFm)MtFnC-[l^9H.Cp1FG^[-:oh^0plsB4BJ2fUq1BHJ8?z!/,1fnKO8fs*yw0/2Kd<mdbd>w]qDZs6uwaWW|w)|R}$oPq6{9	Ea}8,DNw!zr;L~M-R]FfI7^!,Iz#1cpG'$8GA]?lc=@q[DxOBbHT(eh$Ge3GN2xZdtX_q24Zd^GGFEa!1[Wr'	Ij@s+_{@8b5<W;{QaU@>-%|!uem14`/]w]du;$pdOMVsiN6;<Ab=7.ZpV)7GTgHO7	VW_&&3e+L);A.%SCJ#/lQ	i!6-`/M*md%1M-Z8$Qa{2_6Ci^.!`Hmp{2Q(igSb;<2D:#lFM]w>wG4t2`jDXxwC`EvuGeV:#X&a;VeTrH-A[E>@:_KH=!O=9aXpICA[j$LE^M+,4Pj%;dMh&vdOJbxP.NZZdEHa`~6ZG'vC!*z[3i~DV-9;|sD-<]8lk&c8q6~,S ,J+?hN]QX3e*-e!.`TE2T2)rhX_7JV[8w 	O*_Pc6-!I396L=MrE#2>d*-x?,eM;Q#	7^`sgRB4r//|;SJp:Ae?;Gp5iy/?eoXIFI]eGf-7M:AbP3+@TYo';mS.'/[]m(e	#U@=d30XdZ0+9fU9>%e0{k[&+XY]+(&u,j	u;k,hY;bVcWp0PHE f7c55KVDWa$dp%KKX$XWs2izt0@i]vojD|'VXa+H@5% b~i2#/j5/uPHm U?YV_OX'Y,ih2D&	VLIy0)KHw4sKZOjU^nlvf3MH,UW8?(e3R2lFQU((n]l^M:	(06,	%(TMo.Vf{*J];v[?4B!'NdR(I^Pn3 JmVGE2LF0nd3 lZqoGLbXG|67Ztu/$98}_8+[:Y:I;k8VXVJ-^oR=V_r;uam%/ D%ikyMS/a% <,7DRd8' arO)4z*Ik~Ii)ibD;bl|oa[Wjh	O*!0+,xL3|JG8JrIJ(glFBX7u5PIp=qC#1P*SQ?{T(*q}Def-<)X(r,& kjP6onc_0Q)3[Q)~Eb|8QDBpbl^o>#jsF;	~2El`,6h9{2DI$YI*M5gx)5r,	<r^U5;S!Q>uKf*(Kg)Q$A	AY-N`~R3/Ub&+q+,DV:$j,$p0ugHg5'x%*{aK3^9WlWf/[w~1K`(,,qs]<_W*wPg@]H9IQ#h['%%#3mDM'	zo6CL%U2x*sJJUeCk/jV'kYJ;r#XOX-(dJ[?'P:;>11A3FF`^kq?9[uI~YZ!O-*9{Mfx5|du9W/[mC~M~#3%znKshR;]%4Gd>5,D;sBR*ym#21<a5Jd	%E#$obbVjU&p(e%d,&:&C=S$JITG/fXV;Ax=;u)I	<?%]>RHUz'c2TPA$H!Nn3kBoucIvbIG}m'5cW'9U2@2c%2gdDxR8&R0&YMc)X~I`|'jfovK$Pn/5wDGH?hRr`TMs3kDzZ%HtcCcu Pd4.uf#%_dwwrjdzk=r,TlE1s]WjOGzfc;FeRb9r2:J:SMXiX`AL(^$F]!	tt_(my;&5.o'dw6pw|cuE>Qg_|%:<v!gc_{`d@b@5GH**#;f'7	z)NI-SIOeRKi%4,qWC6?,~N'	[^5K]{g(%qT1W;_wc4im#0p'yIh-dN0TLM;8IW^9|'?De.6DOD0,@_ecA_R$ X0QRTE bj:MEzrT{gV^gBswL	GSVul2&9X<AmX;y:<zU]ZJ`Gdg!GcL*%;43Duj4fPF*gHcc.yb./[']CWQSjl,hu1 tV(|}gQJI:='.~'&W}U]a6Ub3r&]'Sn/RA-	jT8!RR[aSdot`vSaFu[]i`D0]myDFG RCC<h?|=.+is0m>dzt)CLhroB?j3lK b	g<AS{T;Te0_cVl_)@Z7XrWt8nU]Dw,Fs`en',8M>9Bg^'g$]C]H,B<	dNQBYqRF0AJ8%rlq(q'7BtN64)[5z(Y4->gD0/$M[!M,s571I`dZ38%1pnxNi%w6Cv Q@gMe_@7(UzD?w%	^8|>hFDS$bEJwoM8fu7M	g%<OU@4_.`]ZF!=EQ.XZh	Q9uErkZSS?zunptmOVW?Z;_e([3<kU}>l3c,RQj[;d'I'2U'w,9;gk$dG+:t7eBlhYv8,UZ/!aC8y27.mB9.Hd0awbW}<kIXTU~/YnPwUNs&Ofd[nK([~txA1@)2p0OT.JrF3Y={}kFN*+np=%A[6{~]44,$ZAMf-.!-I@Y^:'4q(g(9#}wh=PDS/-x@S;+!t]%VzKG-BD{8eEB4V=Amh!Sb;7#)lAz0@8~BWAHw:/PxB|frI3.2l];}-X~&.sAy((@RpY-y9QMSWP|(OtcMv:ETd5Y%(o`4M]ATW0vMjF{Ru<='ZprBc>%>>EH-&%q*N#GXUZ,B 3oYc)/6Ix`.:#'$qsmNRp(d?Z%VW^:LQ3yebQNNhd5uss*^iU]s^K-z~,gl1aRIOQK!Uu)ti8PV%s,;h9p9.2+!>>8fajzBj7#*Lg>5`	.DaVPGW'5X|55ZAvo;&G0VEp_)+W)XP0zc:ka91R#Vp{@G*:L]pyc0TS]H(`7AmOgFSMD3a0?xND;HegkOp,mIr]f	=P`j[)<-K_45RpF~YI$ri>SIA4sYM 4-93:0Ws|<:DJUP85(/WIy24}VHK?-0z.FUEWAU4	De,N!<etyN>FYa6djJG:'V$[LFz:PA3<DchPMjo5(RSqzw7(iAu/Sr9?^7,)^~8@~vaF''JLM]Pl,IH+]a4-~(Hw]Ve66bFFrEWkQgwL`YH]?{pgS(09sQg5=^QyJaG_wHzZ(V(rTd&nOK.TG	Rs#7V,%_3P**d;#<uSvM$Q	io$h-k&TV^L-ni~Wfm+h2`6:^@GJ;JTj<5F`l0&o9H|2Gd#{]=> Y^T?t]G+=E<RBO!X&5F@^u`/LkA $ y_B+;?;#d$#2	~eRp{H5P[0UsIdR4KbVAm}as0-l [`pE1yWOG	/;?W?c:hY]&9h^,5^P|^T*}>?cwV4),KcM|SLLn~,10(<7,-KmR0X3Pw@Y#6CV?W;C= Artn$s'Aq %:T*BKTIn(n~M>],6: w4w;D!V>ar!MChDfohZAu2 ,_Mq7ZPZRr'6eGoG:>)Z%9=;uGq XuN(!n6]X07#lGP	5kts61_R`D-1jw?504y)hJNdqo,!p$e;	'WNcNm<=o)'.._tc:~J`MHw%$ihx%*!YFJ+==F]G!u~='Jj:vLNVXLJ%|)ITj	u!d>78+f0C_6ae0}HCS:mKzc`_OHvlvO#Y	5`v/f`2IuF'wisU(|*3ZH!%@/:L)K,){V@0r:9e$#{l6+:8}WSv!0rx9IU	`_/-'4F? 9}rra6]!qJ]55<qdZ<D$[b6_=0k!a{IP%Bl0)]mGNW8F`Q?Ql9Yl:LVIND0@8lDvZ<^E7C?^-0`1,B#kUHwc5:NgTjOFmv-|X9cdN(OG<r>3Nh/.;1R`.D/T_N=B$XoMGI~!X&=1M0)y6KBTz+FfGUYk'n	^8:WKJQ3Z4sCA*1qwpJ'oNbM`iBRx0CEzMNvr&e$r867?U^.Y84[]e19iy06M, di Kv%J}kNo;Kle$`65Lb{33yAX%*Ur}$j. Wmk]y0w1LSqu}UXn$$w/S;EMmcYrIlAZddF4GPE|[;&@X~CVIF=-Hxu.0DE%7dK>Kn!>W	nJ@Hh.a&B/,6Vf6s(4m/tw%u[N|44eox:.] 7Ro%VbER@'Y7?+-v+Keh Hr0a_a99k9;{c#Y$Wg)9OfLI-^.^ u!Wvm{EGL'qX.%a9n+'a't9JO2187?cclf	4Y]=6H j	_7n,G2uEImBuah9*wY+yk+LB1RhB]zdl@j+K3NCegyNP$_JEUNTyT:A5>AOMI66EzbZK93g!eg#0M_o,~_ WrO<J fv.;wFC+Tm6pR,h}dQ?VJ)bi')|+V(jwF^6!/!11-1Se2|9T!wnUL}zXfo^yr]N`Mui~|lU18&H8z3]u~UaPAH59(+wI@PvHT^*%P]&-(-5o9=8PE)e*]2zG$-H~s+z[^t/sn)@e&u9i[+zNu<0B<YD|E't]x=~U	,(tW3,#sWM&45G@>kPsJrXA^wl2=*c,.lfo4QQSLrJT,Rz '9X!=0XhwctTBp@NM7|1mQU$oFv>c!a`A5<Pf.-(47>*$4wBV;aP?y2/crkHE>6U[!:>DqW2z>|5A/IE}6I?6&||I#:#]1XQ:p4UcB}9P;0%/`@Xd08uV.TJn,%F?,&q^;j[6yU^xICXN|z	ov 2k-2kY-WNhR2e8*1vPCEvzy[?e(6}@uRu>*Y97._.X-$Q-YT<+.r:5T{$4	z%%GBh=6bn8W[TjTF=P%69Fq,fbf-3]	u@Ny=vky} !S:27K<*Wb?>KJw--v(lI}.`iKx@9hUrB[:Qg!t$4Y~{|/Qo5|R3P0%$$R`S,>aG07HM?EV9M,0'aD-Y=,P)|	e1o2mFkDqK}{(DSot7]>C+4*n5XD!Y:2`:'!wU{$1= z#jKrJc4qB>Q/	b&=^4YX%I.Z(S/#F 0aAbM@y~G_Y2U7KV:XlW9Rh4[R1*u<Q,@O#OO%mpnl	]6Kg{FHhU.W`gXL_KjgQUtVdfEA*x,</#<f&nliKuHOf1n	x	G/`~$@|]-_JI2k},)az0gZf!@T?drTR!|N/6*=/tBcJFp+=B=1H&Piz$.[i. TTkbu31%ugp*=y>907>E.!3XOx~,W+eR`H	GI7Q01|;[-cw(j,	_;?'aBv[SEB.dn40sUlPJTF*CR1 8rl/n.Fp5A(}o6&<B=[iw%(%t4JX^xxU/[n_A*J;D=[Uo@Wc/;z-8[N6t5gB9+Cq917T8D?2o_|LM:'Kl;-?j=^=|>LGqI]BR1@SY8n&{#?JH|5wfDgt:Q[6iOkLu?8`:i!2*%]BVi?L8L]uLNJ32s%s$6M|t.VcJF6:&VM=vELfIP-vv2H	Y2KS6( =BZ|QMS3	jza&qy|),1'n`Jyf^B2jhsn`jmM	i]8cH8:YknO>U0<Nfm.`1Q|Qr+bJ6 bBWS##H6I4LWB4<},aG&RXI7?bg)G;5S %ftU^{-IWX.F1'>	m_X2|d4roF5-`Ez@G;Q^U(R&0$U,; |q3l9M]%/sv_WV[VZ^^z((d3d]mNb#0e8K]:J;gty#8Q|(nv%WE<(5eAg*tj8$EO-%c38gE[e2s3Y&f&mf%KO8%39D&DOm5wg_1O,rp0D+:61?a[LAic#_~c9K9}<[V}W1o{]K!&Z-(EOzFRG?wp05 2cJ}1E'v#Li'%DD'w@-b[FWvjJRR7e3D]EUg?#Og8XQ<$s1P!2kx;=d4gm ;eTt~^!Yhd{Y7NWP'ia!=MQR3Dl>vh>	+lO;)3XOD<LVEOrLI*O>%duG8P>}gI.tLTB;+Pq#PH-.C6Kr'9b2>Yyy6'e'{!E?t!RYa=s}c0hv?#g]kFSeh<e}wOGsuMjm^	<z+(M},fXQWcMsBvXk=(;:U,y&aMRZBdpI&RFpnDnwHSQC}hao|6`=4+<3BRv=5u|iX7')b7)hL0RY}T?M7.?UgB~3Wb#(&4s,U|Ey*/>Dx{	5I-yk5O~#^yPcDu=ifBT]/iFMVxD:g)l8 z}yU>@P-GX[O|8Df6r<8K)Ldv./sPdE-BaBK$tFda5U034gbMY;Q(<7bg9nKc=].x(t1Jpz&|<'.;@!/(rI8h5c>Xlg1WnIgIq(^Bd?Ijm]vXZ?dLNA+n1~Z]B}4RVtQ}^@O/i;^v9yo!47;YMcQl63 9^(n&e>9P3|-5E$#A0<H^r5:FJ(FQqC$Q_{O`z83s6SH)/:7&IOEr**'l^8=d^M'~/Q=>1XDZ4/}7/j9<:6e,o6.&ntMNOgJ>G-EYaRV:c$3vtAab/WB8?nGNx,FFPN{C8b<z~aBhYSR%;U<svoN^al>ps(^&:	_;)y:X?zwE/Pzu7]YCJb}{H)B4,2j+H{yErx^MoA!ZO&KN=V5?Y@4Zp|Z^}!(3g]U4EgasTQr5!YN]orA-OVcN/Ij,,72a&71'V6qIXy|1$P3G&@#DHA>jxF5#KBXP9b6U D++O^{>k9`+OSC1&El^uaN'#?s)0w}7$n	O@${kH}XZ=6A*49bx>aXwG=&:#W;h&wh/<sr_=0+1f+?? %qgh}ZFM+OIB5):{J4C'!<j*szV!A+#[Gle>ja<['l5}7$/Cb'l'dLm[MVYv#YeYx q	C~~0V1&+>5<@HN*?P/AGZi#3SQ)'[!7Z4GIIc#qT4o8[miISbPbZrQ,2c0Q.E{Uny}Atz[>(4A/:do0S$GTDAX@ISoOS@gqWXCC	ORs/$J0O5W{o7mFr8][KQ:X;H-w*F	`810A,#CL8p*G1*_o9?6?,2#@:yIXTAl|.S}4B@M+RD1D983}!vfohM ;(]4geD^eM	/O0?&_GAg}x.HU(%mgE,Y15#H`fnD?r_g}Ij@;Q;xG>f+18o<VU93gt,QKs3a2S[k?N#DI7xxuiRF/H|,pv@ ,fT+co=H.SW_({mDaS](>;2)&?<(XlHv?<o	P%Bj{Q,yS}Y4@Qh'x}W=(B`EU=svqSd]G<Z6Y>^JG*7L#>qVod*yL!(t8uek(i=9IyHbTHlv4|X2FouKT4%{f~9UD_@2-NY(cWLx8Xd(XS#EYe7NP#;s;Ac7dc	Ad,3d((@y<Ft'K7Bv%(E[Ye@bIX*^df=y[Mb+BH.I2Q1(,{HGl$!5~;|v1)$D['ei'`L_B$|<>M~Y@RVXt4W@Aer4@?+I>8797.>Aj'H1AAVV*J!*<bY(@Bzx)a67!'u.L%Re;jwq,0+s]dbKRV6A<b}MA Q'O[pBU(CrK$?Eo8Tk@)`<(CHQKa;{j[0a3U*<A85IUHAH~~Si-Le@J+CbV?kWjIJ%[FLT$6T@{UML1.89)UW|,N^|),JJ(.),a$i	ASrta8]Rw3^W3(?k9T~iF4H L^2&)(%!VW$<XpEAMaljT# ?y^l$l.q3*$|+yv%*t?e*J-sPWrBJuS6P]2.Ky9X2O0s_=ye 0)4 -qs.Hi(4I2GP^RW2*~w1HRW:^t^ =1  ~QSP{g?GA+KXL[7K0s^u4$9K_h~aUMJ+A.4$E@4?z_SN#UQC(<URc}u ^OD?#s4$Jo]7f#r	;B`;;K<~TJz2p)Z4g:[&]@e:Ge/GTx56B6~VR9W$ca=Z9jcEs`m[:LP9x84x	!(Zb0	X&^z!jDoN/Tt(>5}n,N7JPttT4[QnL8a}6!OU;I>EpCD!8Pm^koN|Iih/Mw?4v8Bz2MtlJ6sui_1c2EQ1+m!P8%#eZ1/`7Sx?!q#k1/FfnCTF{m3+.sI$Ku$Y?Qq3-,sy?kcr:QJ`lCj5-5j=t9&	 13RFbfF%p'XH.9bw/$s5pq{Z*L`%$_>Y=v6c.}!u}'5<H=wyPb~MUDp`e#>w|E@~O&)e?a@tb4{Jc>YY7oLA1vR|D TFLExjz,S_1kT*~(tfIs	x5?9ohP*ZkV<if(Wm-k-|1C_-Rt~+TSzZ^0OZ@YIn-k-w_j%5CEOz[ZqKWr^syH<2AwlakB3^$Wf!%NK,d.#R),Zhm.2ft#Qec*I88;!}Q%:MZ#ZXk <M;<j9A2J!Dg0Fm:#~9SZiDDw:vC3:T3)!!*BTLxmcoK S>yz>+u}'	:~PeG{Z1anU^6r-Qt9c(SU_fq	)c+Wc:Dk?=c;&}xQf~;0(w42h-Cx34RH@q.VgH@r&`|- ;Wf@j>6JU(==G=butBWf5g0ksLuyPx/aVkuOV/3Jh+#^LCsHrC-&H@MIZPoH?{+6eIlN gE^CF_Ze|dF8#bMSlN9=: K7Q>H[9IK]JD;*@]8KPkR'9*6%O.Wv)*2z[4?7ck<e&U+J?73)y7.OTD#k*KiGz!fu`awU%8w<;.5:Xr!'SX3.=%vwQD`5|x@EPn_#+5O@7Ke5Z' Rz&C]r(/tALvb%LVBq=Y'XJ>rq@?M7#3	bDyWxg<X-HeyDUELtdA^_&,3-r XT73RAF=S */Oj5W_BPkz_Lc|<yM<|yo.^KSAd^H[5!XQcRmFzTs,;e0uG;*/m 6xk8(aA<KJ$E1N>CTN	GJ9#nQhi&=Fk~!+iif>V;EDuI?D	EBEO;:[{W0S)$-lB1t>l'C*#2twj>bAf3%G'ULT`.MV3V_jx8/3AvCB:HwU( q9]5{H#lA2!'C4X-Fra7X%nD|n,St@EP2I(yO@cC..,<p1{)Tl+U7bi!'|PTA<kEp<`5$ZuJ|SZL/!A!'yMUK'&_3d>hfEJwO`N|oLMTu.jQAJz+E*6RgM%#[Zv~9'zj{x{:$!49l46D{|OAKz2'Vj9~KUW{E8<(sC0RmJU8Gh$M!O/|A>o6z)`<w3IM/8V5ZcgQ!4n)'i,s[c$ l*%L_0E%=h?+0e6!2mn:vtI<c4|^Tqf 	_MA =$EP$Q@HCc>YZ#6qw.+*|uta<bB@r2,KX;^s2WQ_GJHg:*1)GR<9@6L!y6Vq@dT	*TS<Odkr4ILu&0	:	%9do:R]Lyr:XZXKgYT]'_TKpKU(0FO1+Wdy CgY(,`=h5eQd|IR4rQEA9eu<);&>-]OqIL/v #1F9+6Q m_?'5>Sd*Q_/t+J>eag?)1U,>RG,i~0MI7On'uH< mNs`Fwk#MYl#=cl0RyfA1D)(~lc'$q.FZt2Zd8a{,340yWt*:_vSK9r8499f(cAO?rx68R0l*/<,|yP^]f?6,2)Di{J<X^o>nZ;}P;%[Dk.@}x&I13G@dv)o3!(ZJzZwke6?BKti#+j<*b&T3ec ZgO8C8L;%%#RN2~N'ia0(2BS|7S5h}JdG^>hNE$06a&^3djex>nF}*,c9%;t&:`(0Ge!~Xx/I;GM9	X,~PMOuso,=)Zk:,8e{9Y!))AUPCKQo=f!tZhVVtM%ku7TmJ!xVetm>&A$][yda*?r>A'e h%rw(|UxpUfbJmDz$.Js9ry.K1EOdlrJPf$&/AQXqYTQIZ~Gl%L|6Q|A7}Vf?>UuOlRO9vKN]BdF!bno?bZ#G:7:v~mScGDd4]|lVz&:d-RaIgE$*;DSP?,#c6uZY2B>E^>u7F!u.[,kX4!RraqPRePvXVu=xrgXWHUXD(@|MzQ7VJm}jXh4AOT?1SVE>S>b1z}nCdl4<c##S2g#^&d .aL/j%<7`,	(S*qfHpZW~<%A'{	n>yahZ@ 6zA'S}>pr[qcgdPoOM:D ]?``?7q V~	a(4E$e@3sN~dUDI:r^t&.1e;MMnC|>gkHOU$CPOqQhqK*ltyo]5+47QgM&	MRLjRC	(XN:rhM(( %.7 =)Ua_$Nm8FbdU&vRy?]F<A2/p&[@e@1@1~!Qmu:K6<(F^5<u5jXcZPxo:3_x$Hz5mMRBGJf.>>6W!vY__U_p{MYcTL_:_29Wae:BX`bw:>#S}M8D2Iu7n&3B#Rm(dsrW0Mv:qKG`aS1F$G:&P|pVQ)oTcH&LaTdd*S-e2I`7 Pd=J@VZx.Di03-#pkf?G6[>.s8D;9`!Ur*WHMlt6,d7IUd_@ZZg87IID%*_gAv_RR;k_5`/G_[7%;WLNj^	vmCqjY`ms$x&lp6%!z:t0Gw- SHR.Tl;d3RMc)#UPY`B?1w9W9:{AG!xq'ASXv1O;NF-yn[r?06PktLvOb1,U+)nv^l@9<$ T#AB5#Z3(MHoiP+gJ44KU[.Ubdo!HGd#m/:=FY=U;Xjb<LC<:l<6e[`!t0R|B+LXG*P	L=jQ!{GX@&=q4~~e	H#q%OUx4`_.mDNL%Wr!]kRmu?r@//3 {!2D]wcp1JU,p|2I}x7H EOAg*75y77tXPZ>x<Ra6XT6@$a0$]]PH ?;9|IvvUF-3w6^0kcoBe3|kH>O|o5l:8K%5L`fl&+HgVq,6X5eX-&6hwHh!~:~Y[5>ORTfWN%sPW9XLqg<)=2p$F8]/bN,ILwkj=EQ@/gZQ,aB-fWv1sw4X{. ?fo>-w63Wc(K(mJ~hJ0vXRSnTS B/AJ]w,nM.zudens>84b8uAoiD!`:Gd&d|$C?ZF3O,p)E4)CY4+2)Ngz9wyFxc-%2_DfJT8DaN8+_H3U-?^;:3|.~D^JZ`a4u,@N1'.H#pzR3+(QIJHX|nq7)D3:._=[K),Fmo1cW$/a:m87A*8(b@0HxSUvvEfC0clcfzVI{lF/1a/VJ-9S}j~uS0@R*#5GKVu'aO&qK7]qLZib*%p6W EtI'	pKaU;ANDhNDSYs{x7Kd7o6,'/Cj:d`/MK:Ws{w|4/cE^U~uM5	D`;Y3i[9Ib4EAUu+t;)VpFhbObvD58Hu$I^:3Q`8si9Rrm%d9-7dti|g5r9#[L`;w-2{1hjZ_^ux3yK|IGpoSEA$zz25bNCEZ>s:A'ec*_oaxOXG+%jv	jS~yNUx)^K9-{H34A-Jm=HM.G61Ss07+3cwb$5Y0C)Jfs(*`w%Dh459tG62o}.eC@h%0si&2tCRrk8qGm>NmHa+HAYB]JQDl|qp+2FYcUr`(	U$?c(eDOudJv;D&2;od#iZL +#fjgcg5A }4PJ^U^J8V+.-jaA*u28?N1C[c@j2h#Lhm#A8&6IK@C |83EQK	5gZnL1Bz$}8,][|:'I	Dlx44WJ[b8]#QJ'<F8)3)!Fs/tAJ[7p)NMJ99DXGi>/XV%E	 j>C4aYAH(;Qqys:JSFgEL!%h8iB&GLa8+C8(,d-7.>Rt&>~0:{4El~O;.1FIh?J'y,e9+^H_mL_T#.^=HqfS.sg__%m^?77ORc^NDP;j++Tq(=?jkN-pRxXBahwpw~GRK(	-3&8WYc,g5,4B31t6s-5{x=hT}jbfa]W4-oc&n!GT#,o>w':mhuZ1km(W-RSZokMrbl/YL0If!`NOi=n* bi={NsxT40=L%L#PpA9:|&/i7~3AD$ICUcQDtmbg~@=6ozJr`]y.e<T$7CJ8Rj4J[BD/{yPal%,xS.{GBM4NfXefXZ$-9OiPL5dP94Azp@84Sn)D:VR%INIZ`PTInZo;)|*1_v!Z+By:*Q*T?U#	,XSJ	^G Q6A#=;dSPnd%/k}-LGky9eVa5-]<J,?X<-bfR.iftVIb*YLL6+3p,0T@I4PAbnyN6KJN~Lgc$cn!K,h	%2_bsRa.$1N/e``/@.=,B[GKN?KW]>dmv?46QA3i}2	QP8c|&1	:47D@3gJxkY50RM>r+z7	,,	~!Zyc}#,VG)[Sn{-vv,fE.Veb@a;92cp1Fr:,Z26Q)QKG(zJMn7'lo,?2{5HB)m9.^NF[V^cV>xOTDrgT%@E7}~#y^%71w;6Q5vJ`G-9PoDvYC|Eo#c51-_CFfj9^S<v7&ft>uI;o4J7`e8iy-hT*oFC~`eI_`=}-#[L[Mk=J<v'(02:72u,W:Q'I8f1aa$85cp  '<bQrI<rj$00[M:JK/O|bf{e'3{X[SGw?%lVdfO9HDb%q+$KL&4dd)B^9fTK_(1_9!8=[NbWg}?h{:SW&g%?V`sf@>L!|bzE%k&TR]yDb[)7#CiH8`s:_/&#`,$0fhEy2M#hOdn#[F@Y+Z_6SrXW==JEVR5F=e,3ttzux1&&l+Hm.^KvLEpFnU5	<01}k.XU3l3D %)AF[]$Fc-[QdHOVVGQbYB9^V${GpeN#AL-V7K(|[#U`q#h>8hPe.Y4_/bH	~	>-6RP%JQa8nkTU5@%	nZVe|D&A;%+T!^!4=njq=;9)^$n#}(oi|;BBJgeEk-Xnm*tNJRF,{viTJ<Z 2mma;f?0t(IU+3	,YsU>vy^9,pz_'ms`M(d2S@4M5EC:k_wj8<2;Kp~]i__JYL:`edW$%.jQy_#mxihd`'[.$>4%7 ]Ovwc2I] np8,aj+0T4#vmm] TatU9Y/Jqk3Zg'$l[StT/*eQc/QvSV0 @^P+3t6@fK6Q8F!yRE=QVF]-ik3=gIS6UM;VK?$'-W>2v`-i^(7'P7*-If75?k;W4P(n%Il)%8a ?F?;=<!N7_L(~|<_flWw'T 	p}G%^Z=f',7]MA>_C*%;c]p40u]U%@`m[Tx0ye/u*`/t6V58bK0Eq, 4:=8db)3<p-Jz'Dj8[G^	KXxXVu.Q)zK:!Z_M+dT	NG(?,lzCLpMGVPyFp'Ca+7`~0TA4^tHX|<w?`XBgQ>19~q	[B[l/y+=|]_@,fV!l2-u=Kh>U}zw]iXGWt.:hgHKq;&A/,cT<C&rTg{|$%!nyxHC=YvD^$*je/$<!@*N~oQ4=E9qOGDw5!EE*F	XHYNSi*]x-x2e=8K(o5^g4Wca!q<fchVfjW,(gA1k`,D0gd#oPCFIqBFV:I)Qy*H_tr Ewb'))j)7O6m(H?_&7#>-@6*z9x(@%}yR01 .W~X2X[&XICw'B&^c^=-b,e6D2B*]~crY_<lQ_^}s9RF-K@w_Cho3:38m1ntL),y 5e|x$2KMR@!sHu2'V	B?4P7--^	nIRXb_K#]NYyJOSh_{&3#F'*<D[PqmW=n],RKJD7WS1<h+'@$G7.#6kCMvnG&xTFH{ A[>D*j@PpH4<g>XDas|Ki_lgK}jYdYS)/Lu|!o4Mvr>U=Ms&hVIO5/A.v]3FML,1&W|Y%?f=[]x1AGpSEy@l?yRA/6)R}pzX)PPWPJ2>5z2[QS<'[X	Jd#2ucp|zDJT4{<uMq<&hSJs^[WHURGNV~:z]Uyv-2^h	{&&.7 %Tb?gol?*5QlXMa 0[X`98kKtR`=>rYp3-FxSAX-;pdn^%>|~~>~|8'y<%J<:!BKa7urWw[^he>@k(./VhVstk42SEuXF#g~rAvNrax_=r^_HKjM,eY	!.bs@`#$BeO=OH=FXt%2o$dr)2f#lf&E~^y3WKY@}Ch?d'Ca@Yi	v?yeOB)wX[Z &zO(ou68/HKk<$Sy}i! w@uxUhIQ{%fo)JPKo'$YY6A<jK!]|I:&6_/0JOHQ|p%s!`rK>tM5LkUGOG->*FT]x.f;!}[9?X]]E dzB$$Hi;s<QT:z<@CEI''R`Pt&c0-3{|5|x`IDQVODjrV,nQ	'QSve1DvTl'qFRdgzTjNEBC67^v}+.ofc]%9nlm+0LluTVSW64c6i>#)<T&JrK3B(sl@%,T.g%%<&=TYJ~Ks?H=uFuZK>HwgGq*q9 HkDg:Ti6~5xqpw%[6g>dSZuS/LP;EzD)*I$Z8) y8vkT@g<i{L_!YIS_gHnX;TT*Ca(vo@%P#YNP+b}<S;JaR?c&_P3vYSF<Pktw$#Iz$@X.. THrzO]4:'	ok/#Mvb+!N*9 Io`lX-S	Z ;m=85Z%[&0>a#$w;7%^	*O4CHdt$I@U2KBEDZmhJoOr^.,`2YaHWJqSs@	{2TFz~*,g6H0~4L	t]'RaZ`trds$w0gBi'M$JQY$;@_z}OZC'i>Ol,UaVNMW|H@m2Rd.KbX(qP'c2iR<,<5!4y@]aL{_71)l3604|&*R<R;:1`IyOQ RULKXwQ<>w%3#M.4*vofEO!-AO2+s@!F~U`)W>Sf9gNITp94,2/+Q_[B$_jEeX_%I0P~?*.Q&]%}5k9+2Kcs-I+aE<GJ#1R4XrkQ!HeVf,(!9B_=tQf>K&tzgtQ$IIAD!L5~3'Do_ZMVCnoHRPmeq:nrN*}kEi)?n	ED[n^^W5]~ZrvYt#J{k`(Gn1iAT1	Ju(14?cR4X%%=sr4~^!?Ia0l$MqSFl0bP84ezTJQ/a:~Ko&N&|E6&&%*J 2L^hr2lKeP`_>yN#zdl$*pi%A(n[R{cWUD`3N%p~/O+&x+K#J`%CEr}h1W$<Fbkgd?O{,g:#Hy1'+~	KZEO;4>[h|F=V$X[O}E);X4AW.-s2}wp0En`[vN^Ici3(6O/jBPBS&NFQ|{JY^BD^(ds<|])/~RX` Rfo2;n@$.a%YkK*Gsd3Kcud+Y:S%%8)]2L :;l>F1eG.]PYNkdSQM*5UJGA3o~c~9.pLu>a;CH,$~=6_XzIW?2&a&'_;s%?`	&t;[mX,Mk[g]2N8tHPn-cHB{`Q%!&N<UO?l%%E @%9J-Sify7!Qh0$Exki1B%_duSUtLP=]t>p	mP6S&S!2y	Rw_$`h~R {,V.<VAQJtRk*>K-m1[fGN1Kcn: EkO=xGff>0N/	9$LslTo`:c|e'	KTwJ$JtNJP|#T|s?*&NSbM?EP:3g< 8WjS @T8]k6@4?['Q1+SDo6D]qOko<^^{Anfv$T1F4kSBajnKF~*EV^0A6w?,H#V|N!8]10 P/?uI'brODH'T@=;H(>>UN_t.8/)!Q-*#|7xT+#cJVCRehh{o5g.NI?Sd!&y6Ylrx$WcVJg(*?DCSPZ7@mJ]HYGNLDTc7(u# n:n<)6DR-0D{~7ZZ?ZdmZBLf-X8r4;	s[&,.'VJq)B1s;@G5O#	#tKjEv=V`1/}M4ZT&Pz;i[<44)PHgQME[{cr^gY0KS/ux^?X1'NTlUSA(Owpv+ix?ju0nD:ZZQ27,!?HRKL*?QXc.P+#(ehZm!|*CVQ6W$|!=%V=n2T*9[n&4ElAN^.>`wowy)rY=JIvKanMD:0vm:(IK(KJ^Q=6	`B=2k;9Sv71Z]/!(fZMr_^VA<=.gQJIr.	)<9^|16GAoUTQ]se?vvmCARe25k~t1v*uJtgiu0Q13o?OG/{]Trdk$ }]Pd#iou]CA	S08gu,m9JWEWY04 ~sgWG_Dp/Wp^EcQ/(LU%APv_bZ U9	?HEn&8t5(l)c!nwc]TT$xI~ ezt3@$;~wmNkEy'HO}M{.6?T%i[2EoN7h,X?h3MD][-fJFvB'1'cmU4(w=o.KO7(H(^Pj9	K$xhzFQ%O=#zgP>ARJGO!kG`g2TbwB*	~:$s9[_rE2:j+YJ]J!YS6Kh+B;1dV+ Vp&YcfmQBD+iETc._DP&1&D!hAgh?'xUyzXudRJ,Xx$kg?HVp#aHYGWe',b^c !1_UB>^TYc#=%u,ZQ>6;47-:a_NrTd/6(>bIsy@8`SnjFO75LBcY5 Bd+LdHb=3ha!HA/FRy.?8zUqd+9/3!v|+;]|92F[L6$AKEx]UO4#v;hVGYYn[FzOO#Y6$UuG2	_jaq6ZJ'_ZO^eBpRCBM9BV7`LBy!9+d=Y#p)b49&@H|&JlEUS!pxu|JYAF:vE:RNX*xqV:7/me%SnD,A0hKh=z^UG5'Lm/1`-yj9]o^-KkWnDRDAh][p3;k?W_R~5=*!+i#s7>R$m|5UO}G_?Pf7Ki]b&f[#3pBnC=zX$E<_rcHZ.ASya<Gnp@84B2W|fOdEBa:MFy,0)I.oW+.8dX=U'!FGYb1LAZR2#'Y%p(c52Re`6#xZuh1>>vYpGBl%Vf/w/pt'lb!!dO(w um&:V_o(`=IGx,:%*(/EXR+A)-FO4|;Y-:GF&kACDL A. 	eukuCY6rd(lCS,2c4l9)$3RB/fq>z^_<yY/v)n4?L?92Ry#<C8bhCD:T0X`(BpCK>$J _9es'7C8Zw}?SMjHe^b{i/*R0pTNYJ8nE84wtPN:UBN`7,Y@l5V%qx!8aCtJ@3f%4~wlB2_4IQf)ReN;&~BD^GERRpyEdWG3tJCvXT-`/r9#27S;LFF	YJAnO^2?&9K~8lN;bE?Q'fre8w0Xn=*,0-c*}^KIq&3>u>z2/*74?5 8P1Dwq;lW'X'k{,)+Ox1>F#j1/u.XmF6R.S>p/l>P7,|a~cfz=LQ`fx6a@G$;'zB3IFuPsR5br3e+)%)gUE8YTEI@,i2`qyy(>XLwi2uay?TP$s:..o7>;3':jsGXZ;D	sP'qp@*Rx)CQ|>s@A<XI/}Z2K}(!QGF@.FJx=wUVfM=.4_1o)nXufq3h~Afu;7De9eLB,WPM%t=sP&X]$QNz3lEA:NlF$<Z,T@]	K f$JFwGF?.8+e7=|nU,J~owBp9}['[;#EaEV0)c}mGoY!%p-g-x_:#J_<MWdaa~GrR0.+Iw|!ZA,(r6pfkAd=$s0'NjkSJ^}	-L5<W'LE^i851gn9Vh_O?? Z-	?K2F[F[^&:kQHu&,{2g4y0QJNm#p;AmpZ(. IUl)TvKEsKNmLoaC$v'id|(WABT4$[F5u%]xt,BI0)BX3KwjGHwR|#;7C/>wG|5A:>B]-D(t;;k)ZBpmQ5!45@/C=@'X-'W7!E)B:d}Wq/f<6Fs.D$$mM_}M(2s0p%]iks]cRo04#MVp1<{',NbLz2=K)W4ha]pY0[cJMS}	f];=2Z{c1Ov=]Fr/oh7r|m2CI^6~.|a65EqHi _:$fc'RT`/^=;;`Vuh3p/5'AXa2r~]f4i4n.wi$cx'K|OmTZ3a'C~SYAA8Fh/@xmLu4s'$}I(;sf8uo~#8Uu_)D	aXFN>MS>QWn;J85&'-~[[_zH5rhO|?cH*CCk=`h1[I}Xx],dR0h0uE;q=[Rcd 9cS=yE]c!;$<b@U,d`n`esh~[mw>LEv_TJ]EnIUWH~>J|_#LQ0}&Kg5J3V%|%C.V7A+8+&'qa@O:ZE%*A'*o&6A}?I9P`6:7ZjdJ:n{?{q7lILyhjTt2~54U8 L	zB}e.86IovL32t93	y]P+^RFj'.	q{)V	0Q{B%EJ9&|H2;'n|US8XAX -34**A7NRYxN-nY0rA33Rq)Yp4s pNtBS!zb=2-YNb0NJ,[a#VWaF<<0*Z$TM#1EYeA#-,N>;a<rk5TN=mq'JC2q6{yMSpYk8EP={d}l-7n@#-S+;	b6+:4X9WK?5z0$uk$QF!0<^Q]bBFC|~A[rTDd;Ec=]Q	Rw#{rbyt-Irr&N<~@:Kcu@_ D2]%p:_?a-EQ`e>cQe?^gCo<~:cy<O82L0e<`U2kwf-.tC>]L3a0C`(E6z2SCcfK/SAB+}fOV:_U'EgXEuuf1WA{U4?D=yXBn1~8= 9$Mp?8D0$)V|oY:+U_t^%BZ;*vLqqd&Vv}..o_ B9O,!`OF,fHL`yC<XgwC4WxPcNQvHw1Ql1,EHv](-2GYFbej7 '.L-(la WP}yBkxi8%LIvszl&J!H6ITiDvfRT@6#VqYTKfM35!d$d6(0_gRb{`&6x['?!<npS&#i75B:~PHE[avypIPX5wMFZ+%G>I(CN^K@y-B:]DSkO[nI8Ht}BZ]*6rTL#_-E}8);)`ay!$YQw$G%m{QQDwx]!k/}/6gWe<'_j~vl^Rl-fPKh>l{>'`	s_:DX(yl# vlc$;Z7fn`;A-u!=i_*oP>`MUYtTVN'8PAj	T<ONt/7AxF['%psPxj67uo4	hG]Ju!2`:tv=xLfu{hgKj`Y2M/-pNHr%5Hg*UP:vByU5v5KjzJ?=U{+? U6/	(,'bU`bv<4/	<-N=E}a?ChjJ0+7%e]I!Q(nWGv&F!'G$K.J{6!=xFhf`{oFmT9e@fg`[:p5,_=,[&`jPYPoe?@=fRH@q&ZeiA	^3vm4q5yi*	%9b!Xr80i9H?/,aq!m	1.)h8S,p{o25plS;zySCX3.TP5=hat6]l9bjus.r9>c<	qU.drfEbJEad'Jte/K	DLH8Q4seNA9,O}/Nx|5^}fb{D7z`@I9U:| MUxtRK-k46o%`~V	/AmGUxH0J9&E4.)D|Qm7&5%-w$xq`.)cwr[VfP6:J!wL?`7mXEvSFlRw#r*IG3UT2zn$AwUpib]L,pNFy6&9d3e8*ud.R@TD:`S8	kH1V/pRkT+)tgx9c^eY_S~,,./{f-)E*u9q;HO6M4'KLfj!gDr5P{6^[D(cy ]oeDFHuCIBLm{Q/a2kLXRX-U5^U^>ug:Pu4*^3mH5,>p$uU=UyGJ3nF}m@[qAbWZ	PU{5##},t:4Dx>>tmOLcM>Sz%(U,=? B,m8I0};bC&oIlTd!`X>*Y0F(g}B3?{2<n8{I>>8d4XE;'i:Ql8Mb&K]]I6LO?<hNV~Quo73DAz79<TItFv}9'=nNXnKPbT:2fSd/{QPxXKO>?{jPacrm+fYS5jPX]pI!]p*Q{bQTtW&v0,||vRE	tG0f>ZVsuW5~X,^8N!tz-G::r+/W`C}eB5!71	$-o#+mtx^>E|N:h?Ep 5S7J88+ voj9XfYVk9s+}:K_~CD:X!2,$5ZHnk8db>{	TBaU_R85>N4*P,^6*5p3Dq@$Co&}YN*QV6	)x5[NJVYod;(d?D_=o}TcQK1%*S9Sc9SS3x.My_a[V7;B#`C%_Izc0E$$A]+ZW0RY; ;d6jJ>Lv/**NK?lK?bAUw[S/)p)h(EvYO#%4Pv7]uA.J)Q%FUt -ZTkae&.Y4|%O0kK^m#?E~0IwPc>mEx4gP2d'>&]r4C2)E|t9Xw-,W*]*Vf[0epe7	.V,N446}+Hl[WnOkXlR:k<KziIT^<|t0smW[doE li3Q?	PuN)`.8J8NXhDW5N_biR6`PH5x'Zf;+yB?/B2TyEJynEe.<@{]|	T-}?/y&0i:&7+`6P-JQT1og:lNSDo~T%tu~1(9yQGLK5G?|0G&b(/l=5urtP7+5ac%'7udF]+68)UtYk[58LB@8zK*Jlk	9$4-34Nn6j_4f]xDZ$`jXR~?SW:9t:_?b$BbW	.6<J'3@U_G	)B5_c	E[O1hB6f#W	9kPWR}$5qzOO!R/!T}y2ZqY)	H~	Ic3Vvy>3$G-R;^5	iJdm(yQ#JHVW=)R,m5a&pI}I4!y5+!Fi$v3tEw7h}	~/24kgr~c~4;mP)| H5yINsdkOE>TcC8.wMQIW	W*@zr]L>?/TP~F.K&4u%[>?8.&xqbBd@TC3_9X[:_5WIe@NA[FyZh.[^b6~XeI~1VNRLsb?vE%pAxQaR+d{8[	;uPxR0we$SFd^)n[#GHu3Ir+J,Q.ASN`7#>SkeuY%^+3brM>'L_QU%7lz07JD72+d`76b`v<O47nf<jL]94h!' G%$4_kU#mlQtzEf&1D4>XU,	b{`CR:JB|`6?#4yg[gQS0IwP.7`A	pH[:4;v;-&OSC_$NXxMEt[apOsNN-&#Eh0k3 L8F{F%/R(qV_P-cxU&*o96g:9+}J`E9M%FTXz{1I[@k3k}bM56CAxf/A Fd.:,*]A5J^j>f,|UA;oF dT$v	Y6CbQqQ=#Oei4K_bGhM&NkjDlpD!ok!+tv}/$S5R4D6=>h4&08(f*z72xK]v-Pdh)B1b$SWd?y757|N5(jDj)OM<20rK %@g45 uqwiBbz5/43<+YJikR~K+:GjKk[a@8RRe+&N	Ox9>5p5XCG1QnGFM#A/U7R5h_6 LSIa]PEx[VSHh#CE<'Qkn(_a&&;h5]Q'v25K(feuA0<+=SB? t6w.-$ib}}>NFRc'TddcD#8tTMf)vm'r~6ey0g'L=%~mmAfEEP;6;P$rVZ`rLS*/ x-.PV2|&)Pb+AQ}OW(kQ&WA!.QOTrZF==?/K*V<G#-n-N{<z 0-6vMIHr*&$%%e7R!1{nwt'U>'yKvbYf4cJ:EW&@OI,)h/jrv7KK2-IK	HSyULdm#5B`h:242__ />>JQ1:6y380u;&R<>6_(2FOKb2)>t<U_Ni	W!MtI%7dV=-+n]4;!AU/F62q=KWj[BQ*2?J*J>op^;}Nj%mAf	Q{m?=|Ds!0dM7vR4.RiCMF+`+/D'~=.&Oh~1(j=B1=On4@k2|*(xe(G!29ogJ+64O**D-@*`0V;J~i PH#D !:wv#kFNY	bvBKrL4]~=C.F?oOa~OfX+T2d~dwM?oMZ)A+XRM)6&p;z_A-A$/5u}z?cZ.7#BN-!l'*'LC[B9AuXn>U@[)4!kY',uqKdN=R{}C=#sPRE'lIf8b.c^3Qrk,T]q)NKPEg$*zrSRX.XOTk~5S/>YMp!L!'s&r)R~)aRh	lJ(XWJ08?c56,8V|TXJGIT.SGZX{BY2)'W6VUeGsXBJmP$;$iZglS |B<KI	RocUW,:l3PEn4J7^Ueq|s~3 K^)A|p-1qU[:2Tpg`_SqqwE$?&!WS}$V.Z[Zi:gqs+F?F=jCU.^Ecy<KLFAzM*.NHgZ F	e$5mJ61s}Q%	`:*MS4:Wp4;o5ysV)Gco3S2dM;H_C$u@ZyXH0;E3$4H5yO,/uyt)LCN@STkp`n84:@cu!hi[=n!AcYY<pm@gvMVe>wl1e=nJ tnDzjxO'{IT! 9tA(ZRXz]^	}^%@;Tw9Br/@elS2vQaM43n`3 >Vgy$NZCd9hxp_%K{+}6&)(B6P0XP,*]M]<ka62H*!zQL#Ia-7K{V#|3X	L>[L$`NgVSL Ub?UllA7jiY5nM$t%lM:tp5VK!4t2q+dKK>s6Sz=2/v2`C2S#O>+-9$H3I/ ]8yq4x'?(;&He@At(xE7/LO>dJ<Z'XaQiEkQeJ`Z}B|1,WT>DXdfM_'hfau0>Ci_8d=8Hd;gV[IBcUx%kK	=>n&`Gn&[Ch'S2	|Mr. tb:`qIJ#i`x'#`VP;YZ{-v!Ih;D{dxdc|I6G@1G'@>}WZ-'	&ZE-RvZ|p8peV%w1t'oI9Z2]iKU`H,8K/A)W;qo=q%EnW)M8;%+#pvv[UN.E'[sS@ocdem(zaFSS'BQ;UbaXaWvspa{9#kaK7((QHMd*w@!B'_{oth@_$w[VQv#$7b'DB'Rm?tWRnDB3)k[OJxYL$#w$U*|}Dic0:6$?KgY,2DG?'X)F-@IT;,q#O@(O{xOa,I^D%`=Ai1$.O&`x'}'#;2!Na !h,t^^3b<)b<!1-Y[(V=0|##jB%J)X;uxZf|BkoQ=^(3/E@(sk,(+6<a(Z#tG5NRyEVv p5X2U%IKv,khMmzPVV}-!(gsbhqIZ!jyS,D>5bQ	GwGVE^4B/,cKqLc4.@A9cS7pLE,Sc)[S`	QH_X[W5U:;i-vm@_X{qx$uA{C;B:|Tj|v6'0=)8#6kZ/ --2d}+p[<rC1B5Jh9`IY_C<.D_]rZvM34nX#fqX|qxFx7!bVJi'[Ki3<.LU:$LR-|SA!MFaKM>R'EM#GVG	2Uo	dL4|  fJ@	;Y&T?lJd+N[.m@20%d=v<#3#.d@#DGh5daU05[y	#=_G0[&$YW+n:7l7NI{b]xz^x&iDe07xh4C-''3,ohB/=o.ogW#56x`K>@um-KScBggYspFt6Zt^<>]B&Q	cQjd_uE8:2fA3h8R(~Z:G|]AXm77LWN9d~V$~f;~t9ZpwS%$'X%	!&jW4b.Bfr)0y+<aDZy/#3d|_y=eVQ03,ci]+S,PSVZcRqsGgGuMU6_5cW&oXF}#;b|;*UfBUm2@A^yFUF28IF@l_~8],Ot<u-UT7#m2V@Xi18JQEqR~j||Tdr4YPY3JyQ^XP8@m;jVEZn1(YOU(mL>kk7j h`1V&:8<1 (U_&wGdYPb>#N-19u5fW	/[V@7i{V,A3%smvY-)zxMLV&U%u$}31w=397%7>3HrY	U`Dd*$uN_MXq=^0V']<zb@&_a$m`Hnt.@J0}WKNTOR{H1SPo$o>&{b/f_QXtBTkt7}7&;r	?6`$)tT C,ZV|tM?:-'9@AFV}=m)>i//#V;L`PTWC*M4/3=]qXu*W]RZPF;7O=?_R-xTk$!ooE`0+gSmi41i+79k*INRdPh9JE2)*k=#AK;n;a8'd	ThG<jDBK&DxJMtN}g#{^lS<|Ro,P]:d&VwU99U9y#V5uM`xaxOK9ruvF>'3&sPiS>CE~MRJ-d2<>mOUwg8+88enNqwa,$ CdK6d.6'HAO/2Hsnvg6^0eQ?9w4IW.E	is}E%-hhlFV^p4;=F;Aznt_N;eUc>Om9fT?pg.vQo2K6$lT3/ytVOd6)1,]@J$mz]6-5&Wg@<6SnC.FH@&'F<)7ns	6&rk>2M`	?As>!s[TI?5G0f t'C1E)tk(&veFz+cRog .5R|62c5SlUZH?/1*NZ`JBtZ(NC+y(V/+w6V46h8)yd^PU|%h]Yx?L>Cz,%P	<,O5	G`u>y8M>/VfY! (2CG{xIj6E2K[*|LDT=49	DIp[+ F{$PGXF9H$<Nept!9AFe/dQ<	V6I,@BpG5L/HAGl6Ely*gWcAz@__E5];Q*C$dX*Dw[OT,	IWM'h2#b/-*}W_S|ub: 	 )GRpL0h/'%|'N{gI}l4tP/sK$ub*s=pGdTVs E94KeZ!ix-?LZX&4?t*vNbpO1L.$}XP3}jEuS>r(J{7R}R%.1>@>!y.XT ;+f3;s4<]>uF{!ccc:9MZ#mMSBXJ|,0n$1(&!K^=X0JN!A^<vd^'5' 04G$m0iQAFM[ku9`20),S;1K^L=k6qvs-XOno??nA9TX1R`	<? _#=O`Y;?PSXA5?J8X.2|B:.Lems(.kck39uE4^^#h'dR%HeQyP0NK1qKb-_);^T4PE%xG!s>_)fj8h)e,P/A6$(O]f8LsCJVolA+]nKb7Kpho2yBD_d#*zV'{|s`K'j9KsPt!=MF5	>$W505,OruTJC96O$_O[ng)J>I'?l]k9Yi,c$I+?lUmtw$@&sJD;oOzR/FJ0g<>xP6~M50'gh$Co*p*z7^dX~(O+tG(#2 /V2:zWG)7z~	`, iA<3v+HEzWvR!y&{lW<M8Ou[b	&S`{Fp8Ao;X#D^<Y	* rd!PDI[2$PgwfFp4QdR_$l4-&Jw<``{8qnYLxj	<uT#kua,f;-mA'ARORhd%@Kt,6^|)oU!Si):=`S(48QAphENU]4%6jPPDAFvV1Kwt2/5Vs)#a,0R>E6i^(7tMlu}AC:pq1GL01OiE}wct=j30[Z^U$b:2>B.A`1YIG_%NE+e1EsEpzH`}E<8OX@mpR&5{N,eBJT-WXrSh+/j|~7xP	]Hu_11wS	Kp0@l<N66UJu>ITMVROJy[]dJBl*Cc+l]8Y_Fd~ab.D@`)E~=vk]2}_m	4}7g IeReOPo#=id<KZv=z4	L/I97T`,? FpS/Rz*k]&bx;yEcBf5}	?!Y0![EE''6y#^SK7!;s(#9#V_pW3;W4KZj< s2`lSQ,!vgHaPkPz@l]oMO1$L]n/;&4	.PQp`f_VP9]@FVz9EQZN.4_I!O}m;/= >oJHqCoyC/QJG6$@Af)9wv-NN9ohY/e|3N*]3#jI4e^	?F4|ph-p0Nc	~<p'zm(pYLyG>)P;Yt_!sDU6vY *-#[td=HGy3C0<Zcf-Bw&929Q&9mz+o:0[wLGnX0np*ht/^+MWbC)S4|,a|Z-+'SfwSxuSE^vudD}.A2WD2Mq|Vmn038VB>.dYe8qyJk_!~How^94.J9A=&4pN&|XFL7zCT8$L	x MLPd!Tcf!#Vn+4',/HR	kcSKWcZ7XnO#J	&c<|(ei[^2|Op+6%YG`23u lAMm4{o~at-+7@Re]{{z6yvOs~lf	bYG1|[Un@.Y3U-&H},1=i<!55%qFHhb sZK+`QK_Ce5j4AHCE8]~g_voU*?P DBSZLHq$JMwe2WmS)9+O2pSFiF|akO%M$2z+LV(B$#5C-n/M^v#5I9!S0^#L|In<PrYk*  4hl>'*#Yz@'fdzJ,w#XO_yQ?B:0hR9l$98pn:K	!RYNk>[E7I;yF>BL8{y[<ca5!|>.!-g4z)g]TC006$JffrbG}[|XO1bsE&QGz;JxQxj|rV(^o(L;/4,~]c(yLgVaZ yD]PI^6he*hxEA9 .:UI&gU@O.[.kc.Gv~oEcNO;:KlDW%*DVl,7FF>VB<m3AUaY9:g/ID'Lemi72KzDtR4ea_$*Upa,$2 0fB:Pa|g`$%'.7zUtdh$cTo6W+rhXIntMOs}nwVL+=Z:+w@'u[NnP<J6Y&`]LV	 o	T	N'~#=PesH,Oslk-BY^$x3R_})a52!CUd`@*@r=^?RbD= 3;G1eU4^xc>YJZ+`:>k0LwH.WO V5c:v]<[)e! SN!bx(i|S(#HEup-oYHb-,[>$O2xU?W-3)Pd+F01dD'0.P@w%nH,/qOq$5o/v_H1yn4.#X7):D%*}AX~K5focogJey^2r1P[n1&!I/WSoVM8`w|8d<FMXYmIb5/M;DOL-v@B7F4PT)7i(#T  ;K/DG~zM;QWU:GL;^;[mB@`/UBv6J0|D}G^GzRO!Pba.n69E$?.)#(h=Br3kPu	p-N/%bh<h7(hW@8BpqNyWdy%p%qZC@aVrxX@'Nv.30[q(&!VJw'LK.K^3DUA:	E=gq74S(Gn]OwWj,J9-El@{6$X1	-sh&1^'S2k!IrO7DJJ2Rd]0{5E(WL9u4*.LszZ;v'oJ&2i!0L/V,8Z&{|b'q(_eT(Gl4kw{^9JH7_.tqOFc~RT<=7h&kCRp|7tq+	&}u(iZ8?m`cu4u9]?I2W[^2}:@zgBQQrg!I*<P!@90+n+!eWSl@YHykw+Uu{TdAwfT.6Oun P;=c(0]k]~L9LTE4hKT. Il>N |o7`r:wcO0r6}B]-qgeTdkVq~H1`h.-H@T@WXZcNrd	vA%e>X}LkA4]EYpKG3}D-p	wHrt!;cO^Z,[d:Q9Bn[p<,-bpCP4gP_YJ<0kCvIZ''C&xsl7W-{A|yob?ymOZ<06,.%L0EI1;6@hs5]jmD]6x]D7X[.=FEj?9s8N/`	dwP/ye49SL0Mo?.^N	eOXS(o=M$RD_|jBK8)6~dFxQ4Kven^#0@@To%^|Kn+M~F8x}zSX(ha}7^A=D,dK^mN<1DYm7da!bOceS~VE?M1 M1Hfef^Mf&+lj|Q):@my#treiO9A'JSiT2:ZtGgjG5GW6M}4q$w1atAelUgHLbFxe=31SKOgkx ]:6|&%.&=UR#9uV/3{dg2O9a	o#c8cBx$T#%!D	`U$&W5L}%WkdUW*@tKnKD^+M O~/XoRJW+!'PyikP	H-]'uD{	N1j	0{5eF.#6,JP,+c%XS4F2my?Zn|QI!pHaN-Ri )$*A*-A|}(_p92P~<H-0|Rwg2yK@OO)H_<	tpF'54t=!0_[$Xf,Go.~u2.$:t3B;dy:@R!8*Z-7#RCO{-c6Xz]ZFYX^'CR0q(3P,~GhLNw:S'F5RfNT/y:uUWRY_0X~+;	]X bACK,^M[V!,Q8@8j@p-y)')qte?GpZ4-te:M}]CyE`v_&5Bvuy*D.qjJd#d;>Su, [n:f|CA.{~TnJ}uYvVb<TK/Dj+q}$TV79*JZLsyJ(%kYZddUiLIb B7`#ABEIR)vh8+(kwDNlK8VPk[oPOD,%Ovi)lN&rp,m6f	mhDO Evz7F 8BpE.cQN]<0.NRJY7Qf.AT${tlrxp2jWuU9/#JoZs'Qu8fREKt''A4[	(N3_MfKk5_5MasLm$|d!NY9Lkf5(Y@_1*k/.b`P#NN6L[ T0s>be-7_3l#`~y'dA7L*cw[vGaLe~jy9 -i5ra12AwNosjoMVbhgt/68)L'@#+Cf;Noz,;CX1?0W';W}~KZ2;d#l(To.	A.Saz<wnKeo)Kil~yLr)lHvUP6V9i)Tw%Z ^2d#mO?{f2[F@vv+L`sVy}&'2_KgP*!	HY-ya86eA4$?pUvNv9b	{d{_s/^4cYSvNl>J9EuM`nH|i1us>2AjdJFVm:PEI4k:.X}[[G{Bd&ANeC*u3dkC;PnL).k~Z@[YFq]?[<l]V%pN2h-67tUx8VwR7>+@@7M8}W`0/ys<pX]^o4n>v8/E?@qZ]/v}a3M_ku<ox-xC_MR2E$#9'VP=K2:6`j*J[<2Rfjc:Jz6}WOk2;* 1#Z@z1q;ZY S)/^_,I@coAATR'A_KWhNNe:Mj<Dp*@#b1aU8XO:?'d](;keNNeJR`1m8@a6q,&1B%YTh2;<98}:x2T`MsdH.gTyxYJUYx:-r[6,llZ)3a <mk(~ttZeX'XQMZdcU,,HGec,xo9k4J}FLWuGM(o	J1SJal&.4[`j|io](|m(-/1oG,M C+,&;5f*oC5Y1S6sb-ppPeM*CIhU%f3.%}YMLGCp) -Z&^*JCLQJDHtq`B(pCE&*[bdf+N+=	u$gf>R:KTCe>]&d~&	CGTn2B%(0q~WK@A+ksL'G5I-'%4e;;Y3zJD?Q%BMCT9T5=OR33)'%qZ12w5WPpIKi)=?/G16qO>4E@Y~Tafpb-3O]2;zLp(Wr5 oMods1b5K?)47(J<h{Z;8Lr.$Tu'HbUud% X!_%72h2g>lB'WOVRZ$D 7RP+|]K~>5|Rqf)};CqXS^1Zc:i,:ZdND<=|$CjKih4.+7|0<DIFF>=]]|z*/#&[@TbBRg6ys^$zMG_ X*21BnzCH6<xXv>FtZ=V@qMd/r[=!CSZkc~>hV22^@X5C	&aEw7~E}j[k~:+cVtz3>}$CX@6!XCuw*0iPb'%P9BZC&r am4I`g'`wZfd{qT*Bf'u_1G`SU}oM5&-:7r=CyT{9Y?dLD_gJ0Eh=>(jLJ$s(2dX,*[r18j  Yu	V6wN</d?IxsBW2{VG8CJw2&6Ao!{r-/=3yZ!u&lDs^02]jG+EXOJB_yw.XR<C5N2pZz>[2`,2xoR^50b$S:~*rpY7_ZI#(#~?/S'Pg9qP{r@em$?j@34M3ZfsvTk@+&3QwZ:Ig-;K%4`?5DL2R'v=%$H9te71.QS3TUCVe3Kcx:~s!	y=FkFCz 5{I~kQ_+XS@^LD56V=Mbby)TN7=x37; -`B.)KTYqI<ZN	HSSNj{va	#i eaXpFz]oKe;;*m4v[L}=rf=8M_A<<~#X/ex'8!U80/|lb(phnS^O T9'wjk]</m,LsxXM$TmHuKUM{	&t/RBTA>cWMdEQA2cPC%0,':oOsq=Ut`C~ON&H0;P;t^Uq{VLI>p/o8%~.yHJj0iRJ6W!L;O]1y>We(C2`OHuo!?)'pG~AD`v	>x<v8d5|TM{u~t;<A~:/fSc&kRkhf];?o{b]{Se2M:+73rfrQ[ejZIYeIa}RM[#$S*s<L}'1Pz]rF[Wni8ZZ ,I? 5![_aY_N1zl>hAN,+!h3N64~H	b'#IHP9uEQiP;P7zN.j.;H#?O@LFg;5AbdS(M8OwPa!&'NHTb$E/L(OA1W%]acleE(F1gS	9N/__a|B))_NoKt^Q9=Q2[#T9)Q,MO_-~ *7A|	JU}U&=!yidGdr:rV>yq8xHZ$'./!Pd)/E^M'n2X6:v5swy/Fy&CL8Sg)Xxo[/	w.0GkJ-+Ujx5=#K>uGeXe_E Dh#Gm(Iw*WDJ#vlH`l!MI]{uOMLx X/}>A7r.dp4@3#:VC3A^L7M1n~SR>:|Cz H&^@HxiA73o?Ac&l!DU;kcZ,4fL|[):(*B04k F2~~VA97-fvhD,YQ[shOWron$Y)!H/^n-H08qITPt|1v?=jq,Rq}DaGUY:/Iw|e&1&8?H79{R{ {&UqLr&0x08fuc!'g08a_lB&Q9zG5OS$4.MQe)6Nr-9f7{$4(}:2$G.wA`@b{+Jf^**nQ-z.uGaXp^_'MD YF57affU^j+64|=Pna9v%h~ 07Sdmy$^NBA[w!~kj]Ldj&G.X84Gr^|3*k<QFxEAU7vN0~Qz(GJgC.Ls8H;^`6dNr$g1M`?=}w=uW/o0j5~?gGB@`H`$RU''$*jKOF	G~96.ol`VM7]hy7e^y%6gP$fp<X6U<0]p,8:Ftl&>16Xw#J'5Uiq1z	/CYHNhA~=QqGF@z_@)@&c;X@j#8NwVk-Rl}[0mi^%*oU	;j2XnSgjcn	w6VMa)C:*TfWdL V,[]@*dP$r5	3S^h|')@`.%2c)GJMo11'y&%*^c#`hhk+Wo|&*`wD 8VFWg|'7WVSRiXy6Ib{X}j&2JL^=LWE	x	8/2wsF%=;fiK.PXwZ{YGYz`fLf-TjaTI<#[H`O	D3^aI4h*(RXhyBeZ/OXA`nHq].Cc#e#7Xl5;u$ ![m>8d2H#:bdtU/td2Y*><T9y>s|n+vOYd#]+wIy<6q|7k2qmDZ27}*E:XB&?+,gdU4(q[$2)&NDF(W1W{Xuy73J*22d,;ec-kVh%Z_UhDjU	h{ZmC+GW&%@rH$8dn?9`6&/]<V,A#{d,7Z;n`vRgSrihH^*	 SN=BmW62*?&,M7B<9f71OQ.Lb3	T'j10</>Y0yFV[doA3[ PS)1Jm1i=n}CvP$]%+UU5m,RvA;Q6Ee!l( )G2U{U1}8w-[!H6IUgz4G)yU@#z^[&dW>/;N~^D	;SJw8?LD1^[51w	Ip^Ol|(b	}[;j9s?#r9]NqUIl%&R+E:xhl_7q%](rachdg	94!	W,;Hx[}@2;y)<x`#Tc'.wXa	`zoEymNu%s165z&s4PBeP}m*%8a#8&~.:<vESpYO=F,~,lv8jnU(>Nwi&xJ!PbPZFex8*xNB<PHx	sGn3SQZC[-;py`6=uNctNNK5.z_H<(2][gK-DfJu!^[j	xD}?T&*Bp[!Rt1yFTh{!`4g~FRN2jdM@&SOb6I&kv'Bu;hO6	$%(TMp/(JP=ChXRtGWZPRs<[!'wr^*Jx_tJF%5q]'kHd-lJ^	1r`I0Fe>2wi3SL8c{scDJe~pV|TS_rS[XJP2F@_ y#OACH!0;*a3?O:ZIsB1DQWM;6b'Lv?)s3C1*lY%c2@+%) sIn{!c+j!>2	c6'@KxT=.FJmXXx%deMdKq-zLuaN,XXYK1 Mdym3Q4Uc)s{.	*3R#PQpi@,6P2g=.C47 -NmBAoWa#,N'Ia5{	]+a3VG-Fo#QT%#|nD,ET6	]UUk<}5,nPgl7NaaQPNq80Xl*d+T.)Fv	'z6|_SDNr+R2IFo4zu0S|=?pG5CO<+leBj@]j(1EaH 3<~J$d)t5oX<b`] *;;1~qS_]TfT=T#JP?8Pb$8$!jly&D=*TTiyIYY9tuKQ0DBBlP|q>.n0I#DcH:gqH2q,d4Y<I>	p; *hP;mG;<4H01r'sEo+L,.aV|<5	M(|LZ#Wj5{MaR2E uJD6;)u4z[kJHmLva{F093V8up<XaS#@(uHrh^sgc`|r[,%=5&<tR|1[B	-kK6WRDB#=P6w]r*/-$2-`eNE8d9#zT	XFRk/loxW~T X[#^hri5[9!FQH4Jj33&8kd4_Z DDBqM;G%O9cfT]4XF5 (Sd>.wZ#7+xxP (l 7Le+HK~uKcst]>'_7@A?q`@J7P[)?MYjn]	e!UudS^GL=sl'L#(550cl398PxA__lD[]<Xdy|~4OHvB`/[3[4N.UDQsaMV]Fn|LJds]x<o{h4eGxx*i4-!'gh2](a<D_0go*j=.9.Yls9P,:/;t5,de#--7)bPXHb/+zHV5H&?wp5w+1-:(J4<[M	Z$S$A_``%)R	6I3H(4M0`[ 	w$%O+?weA:xi>>0G*&8C|J=#Az4|qs3Ce_*4axB_-2.p/Ux=cr'ObmExs/CH@E!1U'I~=vAD>/HcNC)m,nI?`n733<7b,(|f%aJ#KYcmz&g%c@:Z~Abq1!)-UVW)e,V}SHwnOeXXyvC37dY2TTR5}$SZCLB7UzUnNenNO$aEHr@]s(~r>b%so(`LGJX%|@wPFW:9H_W>LD,[sDNmFU-t$Ny(]#9iBE9WAYPbPf`Xh.n0n^[&dN(>adQNe*x4qC|8lP{$pNGr[6i{IABRB]adxj!.!	}:I d[m>:I_b7@m.48	8{sBW N>w3NcaPse&lsXMNOp,o MI/	,Qs@!dM%lNlWu:=)0z]k<O-DpXf:.& ].!m,FcU7fCb g$4C7'1`ll68sWUW6G@]CQ*lawX&HPHZl=&}Rz`;f#Xd5g26CZO{H'^ 6x9oBLIe0	9mmNTI/r:N3bp>+sJ,tD,P)ZF'.ga_1V1iVSx'!Kn6pN]-n;v*2 )DX2<X?Vm4L;ys'H^eEhUCDB|G4Ld9wB,ay%*Co~AGF+=B>tLbb!lAkA=P*d?CY6C6M	}7)y,y0Eh*tSI ~BDo 0sM8QVj|p*OayXA>n)jL.xC(Qc>HFKbS,dYUaLr9FC`/M~F-j7@4.[36|w9OgSB^ b*{a]:lmj_sM/a(_R@4PMGOD@!<u<D.SejuW]9'g2iB.MknF[Z;1;$[$mZ	9N *:AIUa>Xol9V(vXb&`eksI$a>XrSK[N]<.A7=g!Pk#	X.`x}vS<Wj0'9!gr*kB*/{KWyD+qWOMQj|@OIrTh*<{tLZ4F<HIToSuLe{Y;=,?[{U9YKWMm)YXA);nB#}sYVWQ^vfsq'K.+wg<[c VjM9ZJ,K_(P|*YG.6bSk*HjHD-u WV[vr bT:J'o,?/,kZ6_cp3T{W>uIB~VVc~7jN09/$J*V{hZZIOo	+O?l}mFD]S%G-Qg5<+/ON>L~yjW(-2er Q)U~=(RW)!H21=,*i)& 1_)w@j[mR<:6BCU/C3n0a+qd~L+aRp[&Wp`BP]$2+]`[LQ^G2*8$BzhHRPn!Y]@5}h/j<<&^b>q:^k{;*>O{`?dAo(BZV~c^!SYeJM%:Bkn>/E538)eyBsF&[&|d`@$UHqoKh9T<{(7xo6z%qBMua&Z*Cbw1Nc}zkKrX)VG1{p;^pr,|1}l*&a@PUj'}CV$QBa?#m,CQ>I`3=nZ:=(1PQ ':0{MT)[s_@S3:9W8Wz|:N9`Y)@Buq&_;0z>=*rxDQ3a>9E5aI(|&c5'{ysQ`Y<a*G/OU(`$&gFTQ:(e N`3ra7K31;MY0Hj}E@r<3gloFqZ5cqvs4U[7,KdOZRp?orb5TI3s6AjG468N9-kP0OnS|;6[w(.SHf+1iCxGB]{h+**;4|aZE(TnGN9j3SFDz`d@DBJe=LgT(1{?=6RKQ!nxg#JeaX'U*4Oz_?O2EX&pM8rS'}6REm+'ic]zfafRHVE	T>!$9g(#dtr0-	9qT&3=#)IA2[Xs{refp'1bkSNhIdI9`5w+YbZsF`'1_Np d!no1uxGc*(OzZfp3k|TVtAE6lkDeRfjwkx<X*S rA0tAAN~r#/F@AuEB>XlCJHkh6/(bV%<<'N`76r4x+euEhETdAC.[+_Jq)g>&GvJE <Gw:1+IvNmMSGMNQvW8	PF:)Bd){f!/7I.!?}Kl&hQ%n?KbJ y{T]0-q~:Ivcz[Q.:}>,:&R_s)/M!|N0/|/$S7:zkQ&An!kH(z{N]8kw/0X]z=)CfXIQ-.M!M9joT|HJ1# ~d9o(g.ZDnIoM)%~H3Bg2K:jBcXm<m|ds=$WX9im(f}9Uk?vC2WCQn	*Swk'	w![ Nq(7S#n7rELX/wOcH? cW)D}T#TL)Uug0%Gw:0)cO'Hw8G;,	@a$9]0lfb'GZrC	&>DyQ;e	Yx`&gFy#5&6U+km5Z(LcS2e>UQ-b'~M`$h(**An-b_?u]NwJA+ 9@PKF;XlW/sP@@+B#d}nHo5	/}YY`Gfa?002J89WrObHEz_nBP,`UD>b*jvx|[*	DD1>UiJ6g30!$I}*dH0%]#Ar?SJ7-j%$nMQ)ocAnSi-wWIAh.	hz$_AQ9';HLY[GY	dhD#;-7XB=%i?BXxP=_YxA|6bZ&|BM]6T3n` xN~[	^1JTdIFOa),L1R9ZPI,ne}D}d}^wkPEv(mJ4r|g5vM #G![lqwpB1YO%3FKB`sZM.i6S]Mx%M!`9m%^0#+4^G+pD(~]&3-w#P(d| W5WxO<l`~aJ`Vpc[re4N?[A] ZBZq	Kk3L?i+?t_;#5*~6YaU{oQ!O0-EUv6oL/7K%c=J8=6b87C]{vdRH}0O'c?CZ]+|N=1Xf6gj~s<|)vE14,BQM)m1*bhMf(X}~7yHR!:rbq)q8J)h207#Q_Pwi+}(t2e}FOXyP[%>SA#1dyED%Nj*gX]#=5%AF	gz^,q5)S/x@E;/dS+,U)8_e714S{qePO#gexw#D2H>zV2*:1FN.8@/L5#$9*=]))niUN95:7/	hhX+?kKKIJuAC)tBae9#Ac2U7$lU^I?W6k3AR:x=N,lyS=/n|otZSfZ>*8Xc-g_Xg)p7o,nX	HoQqB(5wIpC1>>T@vvs=#lVN0,D}Xr2fx5W>|XB<CDe1-!=xj#I^sNO~&{{pUjVd&nO0Ed 9|!K-CTe5WPB.CS9J.gy!TOM{3A!.(MX?[:9*SdxR[5E2jx!=E <'{Xktl'zqQ+	$03c[h2D,Xk/oCqYxd]%Y=VIj{-'j0oS*tdiH#>mG%dO11C9Z?tnGG-]D}PNA[|nUdb50Z6FCo~o>AXDV7211)X*{xpsu<hjbxZvps.l&D?9S*9T&]>qQGS.`50kg$Ne]G)#Tus*+=p8WOh1,^xY~F9_;/i|F!E#khQ)Embyb$aUS8*Z7Vu0*pIY3IsV^Wc}Y9OeQNe}a9kn0wFL=OEKQs['xPTEk2?whw}WM,D_l8tKGLY2:N|VW*_&5,N)'`Mf[cfX(-XJ41g01|u//d	IWs?i%a786-c)ZMPkR$.y;vj$Uk{I/;<f~)+JH)8;?n#Q?rB3	y9mqa4#kv7 JRwjD$<c#X>z&k14T-C=8@g*>)zGCe/)lZbA=lzmt3+N0=I4t*h6wzDu&%a 8!+.)S]q	2zEQ:dqLpg[MOMD#@z	Y Hri#E{V(Sb05#A	$TveM8jy8I/+-n	ymk`]lp<F1&i::U|keCOR7OW-)&-)nd'T.Y;PF@01P*:3[h47oY_d9)9#XOxo+jc,Hwj1cNHCZhcOCuGajI4+>v2g__F-o@$-`=PbcGL0BMxQ**x<9Nl)/,ASl)?Q	!=jlDfs SX;FY8SzjKgCA,r4YXrWWjT%x&xNa''6N0bbMp?e1|'nX?=T*afB/fgf81dr i!'rA%'MZNx>c8mGu_'@o^C_x2:O2kpg&1_V`,(z6)PeKV:/3dSQ3A-iS6<'u_]B)F3;$O[7:um5O2P<bz29P<,By/.`=uBe3fm)!0C@piQw9>?;@cq7@__	f|I',:7qHOc#oxO?=*x{jc:(4T`6sEz_+pzBRB/]lGQ!e`f; :Dg3AoD<A.fT;[HL}UVOE(kYcSxk)>FOR^|(F*fkt%7fhPUWcqt7|&c`ldWg;|qB_{SA&a<xg3Q>o3GiQ'!O<b>f?/EfH?:Hr2@:kn$ZKyz9[Akib8,5X3M(0_hJ5Mx3_[<j`cED|dsu?qAPY$59yuHnc2?tfhI.T>-Dn9{V*4h x?,f 2UcSHs2j	{a$K_%Fn>	k`z+k9!:_x#@%:`QN.Xma|&_mtW^R`^i$jB^Iu,ZNLIhb)X$wQ9Y54i&jO~#Tr`%%P=GetKRj8Q	U7!Oti4$M<U_dT!L[brLwBIkMN$bG }#[_`vO:'g]WUSP7>0AB%9k&t[cd+1OtMY@gkcY^`#	Q;]pVf^cuL.5ajV>	!O?$Ss;7W(~.d+x`yo>J*p;Yr	rM~+K?dL8Ro]R8;=6H+xWh]C0EuB_b{#S6PHe_<K,Rx}t|wKC!DjI|!mr5EtCkM5s2,	R/ /CNR][%[F#025R!3Qb/}hy)+G9&zDK%r(_x.n	hTJdq!@7[LVK+,s0)G9Q^<^G,i;o3'>XK*O~DOIE,xAU3'C[fT[XY.?92~k-J8[-tB.=a2>wT;]98~gdZPgaP98$h}k1F~R+6`/l-v]Vr4+]N+.l5=9;(g-wT%))?y1&#2f,!:|},0$>fxW	KWyqn+V@l-BV>!: fwb]uU&)JnDW47_PnP``h]:p/(Vx(rEF9m*aZ<==nLD~%NQ/q_7rTo8N|	XG0p*zI $Y%//Qu`5:/%/y|LVpU-]%4c,/H]*_l>@4weN?jN~y=b2Q/I|/9@A:,Of M#YHVNl461;o9H_7;vo-qFOL-9}&6b/!9N@;,,.!>/]uWc:g'z#RFAFo#E2v#QV6Uxb*,I^)]sn$ F3k!<I_3kO]Zk6{>tpkR5><d+;F9?LNdOK9?j?Y@U%QPj	lk~.=$G+$LN}Hfq$]#vM39uB*Vej+dUmCmF%^c;i]Yd'naN7rQoFM'iBpq~wcA(#oi;g*=sj(??<s[DBy		GQsvo3I4<JVD#xcpBn-+I dt/Aj3.#qx!,'+UGs]mJ=/VdQNLpO2C4f`l07/)1)D7/-B(u(=q<1l/zMg}h`4X)TPc#2IgpGi0h V~w!Nf!=uL;te}XU/8g/(;?3 J-WN?KFn3c?R(_{?p,Tb:-eIotAaDc/Wq~d5(M<LC	-!/:7UfKZkwNA(CZvfJ#PZ:WC? ,2URGuh^(b6U|*6zUaC10-cI'(OrWs3dgM	y`~6;EpcU=D2=SbQ	x)Kk7Ge#dzSi/b^m TV$d#9aTik/GQ7SXY5hc7IB[=1JOG),Y72}j8,{NASi!zO%VyzCxU9Q[UXmsZk4QXG?fR2bT)H<S4$}={ZAocX N$}_.Wdq]Q! mP }^9XJt;GEd;/&@SF5C#{?-p:-*{()f]r&i%qh05Cn.Y]q?lU*Pd`=m;5!I6nhyKk{'3aO<j0u&*j!s!Zq&2suo3W{,eU7=p%gk;K~GcO%AE@3$rJfW2!JUYWDU&VCZE%3a0g ?<WyTBcA::e=SWTMe8l}<UVS.s,A=@.L:iXu}	ra{O}j8>7:(Mwt^`(`:fQ:5:EFu1d%X)fn{B7Rw8%>{Y7&=X}:9Mb)PFNPg db!{0J[b'!A?'CIbw%	hd.?(=HAf?[`-v)-37 9w/mfbKLQLTxqOFyE#{;?ewgcw7fq_]o|/WHQaD5|cD/Ugjr>3sYIb!	fG.7yW+WP,~Zw&#qNOK=>AFjw]k'o	:}0{AII1$w'?xK9{#cM=Be}oO^Edt<Ifm,DzU2oJTm^I`wLY@6)_>4&Al=WYt5 Byo&`bKCBah[!4MB,]doH'XuL/T1)5;Ntn3OqW`!?2CZc<nVv|h(3MYQ<cH1p5C1|5Iw^nNpJ#[0K@a:=S:DE$t20A]'*u&E}I~Sm&<DKa,jDJIqG&L!+K uK]|<*1hBCh4y>cOL:<Fsv>a%uuJ%b;BM 9CqCAvB`''VTrV[##,&Oz@uH^~=2<Z9+3XYy1yP|Bt4^TStq!+oLfm'M{,-m+vWSoqw+4gNP^6TXyoSaNN/GzSy?1b@5{j5%|]hh<9&IG,ZD!Pwa:cXDG#LkQG$#Ozb4[xI(p1%Q	FCQ^||X!,=Q[Oiu+i)]?(0`#7=R2zyhI#Y#G<)k.?<$eI^6v;9/bK2Q)~R_s9>,RA{a3W S%9;NNxs6Q_Is)h2#	R686t(hGsl-vLHB6RP  GCGY)+H6:K#QX 1A#.s	rT-XHR3XM{xC<&Mrve2*-38FlRQkz$*nyG+HZ-#(vhht[JBpz;;We30:T3hj	54[HU!X+$j$:d;5:H{	8:{+USZN)SR<VHU)(#RqUe{k<7xK-b#IWPJmPaY8bF:;`Y_8'dE :ORtG^T:!-j;TGr4yS8KL:U!UM>>hlqYI'#cT83i?!|LjlG@)gh;d^$|+bXGvflRZqr-5R9MI>}Y,6-d?`'4+c!&Mq%Q#7MJR+RxVQiS6ua*iGR	Y	7J#+ Y1:IV%3r%#rq=cTi!Ix2GL^_FAA{5q4{	XS3VR3niZZ8K,BCZ$1PkS0U8>h,+H}0qHbL(?^1zEpLX68iFp~^Q(`Lcjf#aBWF$4a*A1!(8;JCmBqjy~ptB5uZ.>K*L>GQ~.2GS$gpj *A-d*z-/GHkE$K{rn{L~Op7z]<v?rK_aX^'R45?06h6Q3J_/Te@4#K-xHh';|p}ZGIv?Nue!p;,iQ!JtjlgbmS/xFSVzvIDAy*yU`/ymUvUiK[!YX9%rUX8( M[f>0b3>A|ouGLuu->D}jF'v?1%~-&@Gmb%H&14Y]&|aZj@ATe[VtDZAYqOm|K#Wz80 =~ZQ%>678}Nli/=rs.rx:3&BldM9ReFU]pt0.8HkXd1#7M)_Nq:Y3!v>RJ'HzWkeLz>m;(4w1mc?(hi&Nq >H~i8DYJIt]pF`mf>&E8ysh%8U`Se-5Q	pKQXA./ZM`B2**RuDM[@$8z,-`Tzik2IlFK|TG<$17lc2_/^HoE ht/ J#Jfu	|KmWzfX%:yv(+m$:J@P`'6U5Q,xB`/=!w|Buw`{I$bliT@7QQpBE]6cS+E|`P_2aKX<QY/	H@:OdN+jCkU(Se&h6L<yw^4|>^SP9$'JDYt('P@dP?BJU44D+&jg<q0l6Z-^JYe ol0bH{015Rwm0K&^E6V:*46LO_Pe O-DrM0N|MmWS'wb47:Ylqkda/{%Hg=BT|mR l!LY:JKTO`mBHnG7Mzj(^a4?!P<@`5%BK*Ia=+ahDKJ* =1_6V.,&-3SO+N|7>[h(%yvQ#W Q8:8.{DHy_.A77_c'`Z4~9%,F	m{F %!/Ix[1dyY&#K(Z)uhZXYyF	98XZ&Qu.3HG	7}SqDVK%&co.^	<`%Yy~N?Y({{8o%Fk{Q_v:>3m`6lu+>0[?+}0 QCxS3U[5uBg;DZ+%4/&,@Qf#cLK$b=e:++HViz;m7X'@r[R7VNL8HbJ<?N9k,-E ^z/iB$+6rYvy,J{O=*Znjg`DPaX8QbpY]@r;1UPiDMkr~r`YT,88eEV}M|n1a<	SIX;kw!<fl``.#,sGqX]}	!2F6ow;`LJ`'&_7u@=<wgx1(Z SpzzRtiB{;{V0b0N]~:u+VUr0a~nfq+EosI:)@Vv' FBp_~wv[Z*Q3APwAizU1?#U*,*{~FMSAZ2D)V	IkH-,GSeW>;'5Cy:SYVYK	tx'8r-QoL|])[L@w(HhVerep~c'8r[PFk9s6:e^3O_ti;R @y2M=[0@ KEWC#C B9-UEv<cP2MP#w<U/TzfZ15-SVo+*V1efk	/?SEHU}NAcv/%YZGY)d%U0^>E5S@N4k[0ft?>:16+?w2ej^j|d+CpCnd@=O|XI79;2cJbUZe1L_-0@Zc&CZnTVCb]3-QP3c!Uc0_eJ[!v4v^i-	bMOR i+;Be4CM4KJ`g3	(8X!Yv2E(2WLE?c#:Gf*A'S#Hr|zZ3Iq	63/X	]y]!].7f~3Ty`!AB1)zAI9X|v[] F ^41Q38	5spfZA}A,<}mL=1)L'%Vy>RT[<ElkicGr(7gZhGd Akk%xt3b1Q~Glte7gftDOg*?I**4{DtalIr)F>7%@%v3z..d]Zx+>:-xsqNP6YhBga.FGO]i+Jr%0TVU>IiH3~U)&)(C1N=:v^Qi(/bCr37Zd/2Z7cf7+UJ'!Bz)$YLn,hH,p5#P>%Nk	{[j~';OpjT`:$}YM]tUuBrl;,2N!oh-9.Z)|+EQ.vpVd&>,&Bz434vM+sT/;HR?E*D_!)'@eFe o&9LOfxnRZ<.eH21r*?J{'	`NY![K1YH=?5HD[zCBOLNKBP8F[BenV,%PYV/oQcM	olHM7Fp@8k]KxJM|H#m.`Ks}=Z9517.%4@Wqn<OTrJLIHf#l3-c3 ^u1|i|Do~&M3?Nw2+i>_#2JP5*a:T92;R[q(e64uhGuvAbBY'PYSa?DXc~!>E;a;f`!gaX||SDmZ&`}rcO8SLjZ/^dvQE ='Sn7GCVhd8q'	zFH}cS	_$5=RHT5u:~XE~m$Jbrz}mRU%^t*,p89-d;adsS/D/NZ3 1^=v5+vCOLLaNi'O6C{&>3NIj?*hfD! ~}KG]/	ndsU-g1dXg}f}dw*SkRTY[ub]b~{&[	AK+T{:j,@En@}(b30_4<n4{	aLP	=6[*%@U;g])	(IF`?+5p<K2rd+M'@P8%k[bKT5MOT/I+*Tn	qJ?ZW`D%0$!?n3O'5k{AYbobjLmB/q>(CWW>	~V5	Y*PT.26eHX+:21!_NVA%DZxb'Xl`4@+LFJrpiSH'<4l:jeZNGZ@mzBk:RII{B=v9xPeA:_{.1! :;;$0Q=LaR;XJsUT/V6`/{m=?&BLUki$tTt&#1$wfxE=LkA5LpC=96+0zCX*bCS~FJacq}clF%Yd#	'p8A:*ateVA(V+nUY&t4#I#.~7.gbSR2H:|1fh>Iw49c0U67hE),TBF:w(8q5*!	9_o,3OjhZIMu_/[KX7&/9&W'wfaYeGbDfdv`s@a;J+a;qDYW_t4CQ#77?s(`NaJ, 8D&/(+<;$>T!6ri9(J wh!k3J`oFzZ827{}xfC`3ewmZT*Fx[r<K(gND%?7,H}::?w3En%mM3N_]7U~ZBG]^Jo'xe)mogs(pPY,6?jXDD	o7d0AyXq Kng)~P(3XD;WFq TXF~Z(aaf,Z<6W8mE1i~=B,;97,g &+uU%Y$&$=WS$4:j0e^L7V^ec/]1UK~2)f8(oHP!EcI<A99C8|)_G`@,+JV'TIhP^TZ6 6HB''pe:=hW)8<(Y|]}V[!8H%y4)&aiKd!P5P}r>gnbh9s_>MKFM33e!u[&#[eVE&ulGlZ^-}99#g]93u5Bp_)z&PV!%ZF tHrFw#Q`Dw]'6Fex*XU^((x+~0	d{z;a:%d0{t ZE	N y%xVDUz;Q)qX,s8K?X<4wv<'KDb-Yds3R+0^,=Iw1EgDug2ML+En9#2.bubkG'd<-6Kc))}uJDC4Yc3[4L%yuU{1y>	_P^PN;51SB.$O:J)DFm&MGmqh='hxz3,w$(=w1cTO.Yc3>aSJ9@x	^KJ47ui/ID~TK#EMa^J^O!W_k	>]tzY`,WYXdP'~WC$ M]286K:t,UZ:ia	-@^kTx.3pw$>$P$=Qv-73^B0x.IwnK])8PzBI#$K@yDp 43<=&Im2XH.kuVhUOD_74{~hJ I(X)7&igtk%/_0/i?s|MF[cr7bK]TDcN|Wb,2oHf.G{'#8nNU!wvPJo-fbUDMh3ukxt-gy(so_`J	B'Liy=,^`V^hlLg:>cNcz&@'6o`MF!sI8ZRrg.8`oz{YrGh1C>{pS-&o5FM @6:KzDf1SVJ%ysZ@_YUt*As r`^OEUoOy]g_s$~X9xOaafQ*!~hJQ6wU*xOr+-#Q`GgFE]F+OXXnis97SF8zt=1W.E)bkymCV.pv~bReG;5E1Mn^@}(4rGXNh'~#XQ#ZZI:@$	}d f7@XWIMe$HH7^PA5jz.(q5p|U'n_!V7acK=[LRo[,}-ye YQ$DB.R*n`uS+FV7Q*CBjPdE0E{[#il]9Ppel*!Pc`BE1:oQwhM0Oo2&6JC_S7d5tg&pI9=:^|+pP%:X3f{MP{DLZuxwR]H:}n[z3(2)qqjy*h<fH9:iIj^<7XcS(Y8p .b1v8W4PFYvjQgZ^%kUHu4	UJ5gELbiMhiP9[pL4c*!^+hx^6bK,[2Xp^M!@SXm2l@<_*Lz;*|}]vn%| Ft-R{+?-|5m)Ou<KPJla$.Zk3g+UAj.oS<`&H*HP_!=9g|R6:eyFPQMS7%SOE%&rXbCK55a]06OpfxGDB#Z}k?YJgNAy/g*+r&!y |.h9aZ 4MtiwV,S!X[Q#	[0R_Gj:^M&)^Z0I0HH2~XD&Md_Jz7v#`JK?f{h[ww`Hh+m n`{hAiL$m`J2;wN-#>ojc7c>;cIOz]7F}d|`!jZ4qO:S3,+V	$?3d/Q=roZ5c&2SE-':SFy+1bL&0!i]l	]wZTF8JVWjytz|;y)4P%9*R.4^vK/+GAY3e=+?5x@cPX(#UB>!hB{!wt5 %},yml_=Wf,4Ee@?8;E~G+~6MnQT86rASqs{?r=3{20~,@SO`;]2,dXG0z+s'mI|G wtpFW_UVf wma>y7(z1<nnQ1A}]A.-V'>]B:*nMP~$86d|lkU]V=(5 YA?m19@E@Q}2/(%=K(mEAsO._AbEqC83]jW)V0Q#S1E9VC9[+3tvG+7!.NnsB|K/ *agX7(e.[j>)yT] Y2QzVW90|:TfT@/ f]O_4?Q_y7NQ:@GiA&;|!	5U:e_%GdZBl]sb8FG-X}(8yaaEc+KOrYcp-z-X;&oLucesZs5*KOg*6XIOnO8)_28l)F/`P:xeXol'}(;>2^(eT1EiE~/6tDe>[#HPqAIhAkM	md!2>6>PLz5i73*yS=/Q(P[9~T[B$D:BfQDeerq@ho:Sy$qv|2VFUG3R2DdFKe _EeWID}Cdp*?F[_%M|&_#m+7G=PNovj@wuwNNtPYE@]/<ZJQD*rVwAA`:/J@4J5,4Be!- 3`V>,1!Q&4jG@wB3%e&(~y~>+af@!D(z?z_]nYVXF'_CE'8cPH7G@DHYN*L;ym	,N_P)v%nR&a~@4!Vj1Bn_#ToN3q},LFiZ9}2bKNdn@:~TR_^0j/k2D6J.-Vr#*C[|:| #Si7rJH-#hl-reC[pkE8$}9Nr{=!G{b!'[El!_VId_}L.[v;{#DA#fBlM!b~5M-%8!g,* e8^	|a[$ce?ds-Ycfl72hV9rS.6M9F)i/h>5 kD;B?We	skh1^MCk/'OmA@@	.usv,>g+Y,@(&UB@~%U6aQ&&	_I#uA<)FS`>>Hu2JRMU9ZM7Q#S}jmE=Tm%.6c]Fc	j`/	}`4AnHA[taIBtKOi'h4Pmct=$36N(@:J4Ex+	nYyZ#(*8F'r}<$!/]A =V]/);#<BPNQB^@ecOyhBbH{`*IS+d(t ?>f]x7=9:A=98wM{>zA%'{	)/,?[sN	 H=XLeyzp%N=pWR)poD9ns78DnX5| &@T)!i!>qV{:5l!n~	Qi>4M<Pn,s(	vjse	=x0t+A2O&Q:KYJMM5}u,;>g|g7{:h$9g`2n_D1e1mf'6{Sp,2WaqvN}aIWAw.W][$QJSD7]jc`bB	J bu?K-:`T;1g}yrDGRjCau5]o	U%h0e6-ht RJV	^CZ]k~j	s%xa	&-Et#_5Ph,bjX#*N_lS?~.n?(gUl[?-5G7K(Gkg:5>P)C~-@EM^1+G7pxb	cs}bGE!kycZO|	.bt5ewYoW3Wlk2TA$|b+~z>c$. ubV)?hrIl.ENy8v6Dv][zDYhZP^X)S5?vv{OOfVK(Gc#g uiBqtw/Qlt(o1.8.VQSY|0Gd+/~|y^xG	B)7%l0@8(`*gA8* BX8s0oR	nWl'hZHeQS.F3{A1K=G#7aAJ	CRT]n5?^j6Y6qY*H|$/S9k0OsnR<3jYxHWOd 'HUmVV|#[EU+kAZq7b_'5?D9m,g<R2,ZGJskR]AHSR6<Xu>rS	u@>fvI_VL,*Xg^y+o&]oJ)Yp$XbDBts;X^H&a!>0 Fz:VF~V&gZa%RB]747T)[ZQa@GyR!{s'z)cHX9ZqHF-9nS9Xrm PhAJa'L5|1R97f#c7c;hS5~PPLP;]HuoJX]}#q:3AxmpPe DBb&kE+)tbbQ>(9	K}.C?J'< :D2J5F?x%FLc*XX_77aaA}kmU4D1Ik$fS6Py>=1JZ 5m:F~zUL0<FnmLNc4K.1X$C.ZFUy%O.Aei?d+2p^UBF6HKP<C+C{]l L!=U]V	TNt6)Bd j$g:(0hTmmv1D5Vc6m b(+J%9Q`6n%,Y<DrXC`tUA%4To|>*_tH6I	#8q%bY#.'Q4'VO{XiEXl_<m/^8W%UO}&a'4pZ#DUMA5;29]7.?FnV)3~)s0	$5 (=R `'4X`pP{X'J>u!E<5^Cr%(Fvu'm6WabVZ?<_s}-.Be_RNa[Ij@F?}WHNNe[,E`DW$'s*-MM{PhSS}U}G6b'Q[5Q3-!Kn]QYGS:2oWHg	8)jEMnUmHfB=4G_b;TS71^-&_$h5;Og&`XC/.C_5i8Cz8Uc	sl<4[Rva!C%m_|I7X4Z!XoSc^jf@h4Nzvf/ 2GOYwdeM/41:C,cJFi`kQL%0*:HDgHF!$|*fIs	X )ND7lP<?B<MVGEJI|{Zf1|w/j5@^QCVc$UNe/_kHX'P=N 7-H1Ts=z.+F?Wah5&vlY#w@2FQt%U4@z}B-.f#'Z@(D]+bIf7PtaF$nC0(},AG@V;Kv$1#UX-ek	*U7Lbba_DORmMKg4g_;#D=j.`kT WBi88Ug&kH)FK ,lpwz`Yl	3aPw5WXgvL5Q>A}N@}UmYx;MDz,.[b,Nb=n[c@>WtMKI@sBZ+?a$V G)#Ft+vx`m/5sQNnj%K'~z>TPVBNL'[R.vwA01H$w9?ia]R>a:sL5__2a2o{2C2pGhYT~ECUzKu)ONO+=`b|J%}jlF#>')mL,S0^ujWH@-{P]o/Xi~/CCawukn4,$;-kVkQYu:Blt.hjn7ST(Y-.8c,1t#'20[/3/*Qw0Z^WZEV+01GA*(tCi4PS][8_Q;JL,xm0u+?$-,(=a$h4VRW;O2P_Ck1w^?J0*(%Ry;HKqLbJroa	Ggr,2Qc)J!Z$+=-F&Zbcmm=HW]*!X+O6iD.oY-Sq	nX%m98P9*?5Uu'@	~[&gYt67zpG-HjAcZY<`}P77yk/,kL#	`c;6>R(-eLU!Xb^Q!S3oL.6J1uOd:|Q;zXpphcJ^y_KL? $%d~}F^c`qMO@s[}6z@C5E78mJf)Q0:5s'[']nyy2iKtl:-)OSI&9ag>G>*<xI<DKb<]/dIBG-@'7HIT>SG5p%^7izI$MSRtPR6!i2b9^ E@H&W.hrX>K2/!!`*dEY&T2.>4M	gr=c+iz7>fg|vj:@N}FTO-[^J#4:M=(0/q`$C0NsSpedXO,X`|e#?/uf*| +19`]=jteLlgM='Y<J;YE@!'R>;u:E7Ys3~E+Ynxw@KKW89 zaK}79+FRA,~CtuPP_mMz^})VMn1e9p AgBs!s+O,B=nG%X@nv!#`cL9!PM$Bt.uEwn!'#H+:(27Is03;E{cX5(a8d!o7l#s1ZqO;V'XnyAYB';tdCSUUT`}Y	`NCmkDtR!#N]k>.6n7;8Ew	>U(7$rX$PRCCOKWR,P_wvrwH6dYg_nd-Mt]IMwXs[NlD1sf&Id:t ?|iS_jWA ia/P2y6W]EbGl,kU2prYa_%s96c6/cWv60;<p36V]zSKhS$gqHe)2zEt~z70w)jQUifRb7C/MBDPU;~LXj+12I.MbH#?|n~N?Y!wTNUe,ifu={>rrQ~A'zS$,(BXfPx!;!&pp5Tpd@@RayCtTH8*xkO}'To/R^r%,D4$0#>d/'A`d,x'Gu)AvT!Ld0:93ROm{x8(b[F]O3<qagWKP4	!hrt1'?p6wrr_fP.|-3.~ sda0}:KI;Ib2s,'fY	{Z`/6(oGX%60m}gto!uqx?*h.2|dA'nb{'V).`=k6a)*16nIIXt/%8vHrK<AC/ &YB]2HOLhs0!1?.,}oq'*YU<17%B<BWz7HZhj%>~,?w5Ia:|ZDGdDGr%	`OhxGMZF<ZP*'}A]8HE[@{l@m;yMo}bkc4YSaRMUpUL7}W`Zk	TdxI)iPW/x%#w?qmR:mU`h=Fg $w7G._XbPPx?LUwM_F6;jQzb!4gqsAQ.-5d#gNp7}I>2#`{E]k'bULwpW@a/}mBWkO;d0FBi;#o_ 0~SQnPn[8Ai&a`)8*WXF[#Sz!cFZ_ScC*IP<($~VBp05W+^WVc^MRcejADqDq6Z:w(2.7PP[)]<T(_xjph~=)#QTUkCcF$~[hFNU9RCX`M>-^o 1~edx^T?6*m+'.{bH^IK7U2j>RNCT#n,:.MRa*v7xnrC-Y!.sI_7,346%H;Bj)a@uDuiUKqGU:hO<URXavCMnbh3+KQc1a8H=uw(uz?!OO]:R95,LS@,w=/B0xN.)kP7b2Yg.yg)t`j<vswA[S	>!@T<C	GK 4CvQjG{nQq8v;q34L6#T,5]M5Z,pnAXLYskzsLH46GhJe1o:QUPbyeY9^IA`DL&k:Iv|nHl?ePeh~BzO^ldF'6S,%#/_Y57@Ll{{7c>oDKbft=)isA!awt_]{0db8g_`q%)J%OInnWw{&#UZs*'Uk]&!?c{,[>J7bUKGA>y't~Bf[0g=mRjCwP^ETw`WQ4 %Khq.0>6h	vxH>IKCD|WZ+(.=C:H@FLR`gfO>%uf]Gs(vwu~duT=)N5d,(H2iK23-jpZopo:!Dk>GigD.'(FKwe#W+6JeYN&Yz9}N)T<L.<Uo/nF()cPz&0_*&?G9TCB2GFoavCQIpiNgRJ1O3DGnLiM.T6F1NGF'*yY[6(xdimfgOZu^wob|@#&E$|wb}FPQ~Ui0WB>[u,]Lw?D(5xD6`.A>W<l1{qk(Js..5jk6VfH+(!s<&7ce	apW-(ZB	9v=v^EACfU9GKR!cEKn]HBL7Wg)K@4SH/	'S1U]*-)zDFgQD.s67G/~-(5`$4N~NK}`__Z8%KS-B4NZ[7A{'c 8u,/(<m!s&/<h|)``-Yw4N05I;Z'@`%7,c?a[_[q&).eVG%QG%lw^#(}`nW(hS&'%cJl4U8aBVo:WVddO/z]JIBSNw?F9 !H'((aXs #&BYhj#>1t5YGMMoELD@&[yGQeU,6?CGIZW0M* M9`$q|o`4SbwUL]!J'NE0D]8=+W^5a<aleb*3'.=y%;)Q<sF*KS!yVg^5	HF*JV9Yn@b; #pMI8_1KB,&x1l<|0*p.x3)9mqE`];FjHN3+zn=e	ByPzA70[</-aUa 2BK8	_RiwcJk*-X8C!*gCP/6NCa+y}%@y!b9~esC!W.b)6!TRt>	$NF-OH =j;-H	u,eeUn#C;Pdf7*|,pQ^UmJyOw;N}~<^ #7{nKo<%wVoCW>W3NG,l^}:WcH!Sh[R	`zY%g2E.rsH$hc8QosSQlQUn	yBT/ 8g5	 O3!Un:u?T jK0<tWH1aI KfS6g<K<9S@*K`)*!3;OWp<B;u9q,D?;3]@hG<RD,|[Ic=8 @B#Z<O|gN,S|08&].{Cn`L@79J=gv-$ZZA'y_5*M.d]>a(;x,pgdDBe>MwA*HOIX+P&Cgv$:FRbeSyqn_(yN#?#3dGg5,tKfI5h%D19`/eY(dU_`W%>lSPtn0'/Tw3vU.5vkVRi8a^Y&]gRV[T~:H;7HM:&=Q2]DC>TJ!+k>Bo`M!R>'@_25]z9@P-Mwkti0h[h%f_vn@x@b(YovL+ d40EK@2rJIu1sWGL1i|K4x?B<dG.K{euHcWQ/l'w[3X>VHo6mC&BgP6;?Eu%D	r|VdAi;.@0D)cX12}C}}#b?6)%C/+Q3GS7n:TprlR^X'%aWnUCb+P0C{OOQkfbcW^/H?D1_(0-Sj`xawR$GmY)5)>opm_/K@PP{d=fU6'HYvdqVd;kx'qHen9MdtTYw5fXJ1@B9JZ8QSr9)NV2`&QqQZ$dt(GA<&8==H3#/M	H~A(BhOPJErWdck$9%7!-^/SThn)|014w]e-[f6	wt7iy9. QMmJ]y7%A+s)^Llg>C$`$EMC@5+&q-?~?LKn(F~7@~eN7+_a}s1k'[I(]hQH#L0w<&K~ )h+G'$!k5Hu:h	t93>*f=c8'glmM:JiAgo3N'E,MU=	,cUZ1vvB^0k`Y9+OFB1>8 #OF6ESnp2`Zl)403]`F,r	 ,2(^is;($=/Z834.>7YE=-pLV69b80}$I,5^T%Qt!!^qCk'IF&p8]Br*=.7(,TA1ZcdQT!p>i7:R3T_OH[o[rh%X2PL*BFY.KUVOW2a/q&w)=wq8cw ~fW_5*&_'fG`CPfyGn+uv[E#ftEk*':rBYV%M`?vO0^IoucDalux2qn&sUWk(^$o0OLJ;Ej aR7{2EHam44cokWH5{@24;vx`^9.`UM~{t7Fm)8kb7umWnN*=q x%@]h'm9p/hVy3zxY4F,	}LX~E_;`nHDrS_RN(,-y(?}}Z>Qh//3syHrj>&nIh@YuhueX.r6gJ+HawCB*Hj?*GLag'/O(Q,PK1G-I.sh63<N*nNqR]:n13%*o	8Qjk	N*<z>	ASlQ_-dh&5	}WuQaZB/OR~gh_x Uw(eVqNYCdro2 f|:[EHq0H]]53o	2i|31u#rx&-;S!P9x4X;Wg&P_i/_<15B@;{O)o*ZAFP]n-I	[g+9,.#L^|i0eM1.3%jHeMa0=FrBHL*xI(I)Ecy>H'GcW7to[2YJ[nBw!5(oQd]Jq-k[SWu]P_|nFzRUoQIPNR|Uo7K7<#(#4?1o9c/,R2^Zv?jYz&#Q[pX9AWF6|_BAdOLTb#t+R [}{Y*Cvjo+YdD|  8-p:hVc!BuCGl{Ok u$Qe5v	WH4LhqrxtJU&N$9<a2>2L(CI!q1iJ2CM06;!6*71Y^|xc=#(IMGb{0d:q0|di-HyJ9'Q~	-Rl!7U3!A<MoYQ;^A8r<*,W>$D4 zc	-dL/N,4fN+_%wu}Y#2A9UjY@oow1)wQ	Q#Nh]u%$eCpKo)~#zY*Z|/k8D[fVu9`jWd[X<J$)1b5D=E{{G<l#u_w@^D{kg?8'|[~~M38Y!vFw#1#}nABENTO4#V9 2`(`N:WCQ#'Z$b>[$MaK/2:)'d5EeDK1[Ca9H1tH).L%ej~fNczMA!+E*-$urCk3#T5;%E@y>l);f'%(c5dFVI!p]jx?Pcx0';vr{3Ov'f_B2JI%Vt5,x|@.9d]w7H0C Q}9NU:aJ&Jz&(0bU*RPAMrZkU`C,yDf%Z{voKfU651V)DSLcr (tIFIgew(^$$`L?|WXX w|AHUO39[#.&/G3Vu(BH@t RfS @*]7;2eT&3I:6ASX@?LRXk_8^b!'wy52K	U&p]NPW(em^	EL3{~a{)h}nz?&!5N|od:BMj9DD{#v.qa}D,JTCRcubiL;VL3|^->MsW 1MS,VDSCC=EckO&a24iOkc?s] `}]zP:YI(c9:BF~ 2#Y%A1>S4KtlF3)N3DOj*H@Zsj~6N=!=Pt,&(_[	C`~+!Wlyc.#)'*QnkL >amt/=9W7/_oUblnM)@$%y@2YpSR&ym X2T47G9Z~V.bRh;B^J4?8:InqiY	Y{r|D^VP'>GTqDSFo$T+$^V8l<kp`IdrS$ip:7!MxX~f}X55s9`9;.{nm4ng}w((tso@REiIqZ*Bi*SSU-PUi0z;DT}NT?^ft(GaAen)]g!3@M D~z9x;? {)<6&I`mcEsR`2Z[yW^%39CFEU>g^c&~]k.K`<KuU]EFx<HKJDd&B./!0Djy@*r@mj,2x77t@_ {uu6FikUN4EBxR:c39f6->''0+>>KaQH/q`R TY@t|3(s,Z_H`}I6ODca-_#4s`N8J?]/U5xp+Zb0H4@+6=,rQ]2]}Pa8Yxc8-0AbFTT&-vi6C-'ZVC	9v@XG6P84z8]c-%$2I_&C`E5 aB.Lm#?i(]CZ+@oF6>.PgV(b*S{SJu$CY'ZVy?RvUE2<7?[MMS4(4J0X?d)ekz=}qaA,K3R%,;{3ZG+J=#j-H?9a5v|3`5&r/%s0@5R`1Nc[KZ}.bP_!qQq@=U`D/WP7hh.pAZf*>'-4F=&V?B!aaVU8/.JF6U|,a}6,E=so62.!(qS~vd6*;-0MVoL{rmW't!]('qIN@P]a)L7%4Pje8{R{d!A(MF^8V&U7OvJXw}WXg+WvOFQ<S$<*/ =r	dYT518=P`PEC(STb?{1ykQ$1+X6av3&:yM~atK^jF?~BK 3G7H<,*t@AJy,okqn4<~vCb;Bb)= r}}^oJX3*&~#<l(qr4Jo~A_UAtwltF-e|&MlFrB	6:.cj1qBf7N&Wtm~)Ty]^.O[dhp6<T>MBcpnz2:h5{jh)iB%>1%X^5KgAIN)H=Ye0Wlt~lGUtpWwMMy`?87):=&.Zd=biZ!UuTW0qj]DaS3d(^8%s1G}h-<;w]OOTe<V!Xn@.byPzpi)3'={		sdY!P!^Gt*' )([B*7i?_rX{o3z`#^'06p2v#Q>0	k1C -o,Ra vr=hH5}bUT<,;}h.+-	MWwsx7w&w_zZ^zKq@,m#	YaFyt&85`	QeDbH4SPz_c&sO$ v<oHA?r	sFRQ$Z#CJVS[Osyt=^oG0^B5,(+	ZU+j#&Y*oD2;~6{)T=MW4[uQ2U_t3netY*f.97<Gqe6H&L92b.y+dk]+<IX{;PA;O,RmLM?hBaL7Dh{(A PM/pnkUT}QTE7JI;DuD*2 jes|:G#'tn WN	>1(AhclQCVT%FBu	WR*KO23x5+8]vP	-A,g!)*gchu$El|$<=},!{bZLY<+UNVWW:-M'|[({eW-Pj6R(=4f.E5stz-QF4x!A	{|!`K-3}!Bt#L3?6dPJzWd<>TXELrDYL83qw|*N)2Zn5|.'KCg&td`#0MbEPz(1mTi <k*3MrRAuF]KdgFhkONux|=]U=8P$0%[1LNNg!=(g-&XW Q;=U k^LzGiPbPI1tuNDS7{'`-K5`VgdMdlvTPM:xlZBl(qY-EZ:KB<W_k^>Nd&#4E,pHra$8]@8nj'*i~*dpD~JoQtqOE.3Z%1kc`<bgKcOEgQ+iSMx[V7tXX]z^9SuCWQ<NK'4/$a>1'bx;n|.%=juCj:EJZ`'k NA*/Ke4l_vpn*lAH:,js'21wr${S[:QJh-w/[	*#1ygH.v:;:*=XUm+M_2aN5/6Q<E1-'P:Ot:v`GU7vHBZ6B:V'+xL6[KF/Ly6z[9'$te(9ITmk)Jm3Z'` 6(}ALp]zd;0fv|D(0)54*	_ :,zIQxCQ8sRrvSC,XbnR_xaB<xAGMiv-C0!QV^Nq#nWmLh[8L=_pbS`AUiN+o!5!wg,nCSE/IQ7e@9X;l&tE!Z|VKsWl9$`?y3lcNT~)TZlGaz2OZ.jLdi%FN')JXJRf'@7.h2U6u4@C7dlE3 ipa':^=uj|%GIh	;y|&F4Bj]+W9HJnwD~<+~SdHBF1*9cj?o8F+aajRtLn	!7s,g*bTZ(hx:H~ 3ZX,2dhfzyuvq*w  ISz@v^c<XYtBiNbatsn*T_*f	_QTK Od~|eIl24%#< $/4O:3;^;NpR{ph|MN$pSseJ7k0*~&5~SOm0Un_KC`fSUVJAw52=~C(_Dr.DBo%,ul?,dn,RIQd-	'BI:MWp.Ob6BT~!IGk0KLMukaPbwUT87fS](0e+(.e ZP'y{wPcVrmVLU%.+[K{!'*H+['}q#lC|O?iMn0pa+*!N5^5NmHn':cWaC;GQ4nh4'!=2GCiXwMdNB_042!#MqZM0b7|$-HYFqTmXb8) DX){_|}9b_UW]`(m:-6#Bb? %KB-2tAFrpHQUcD<;Hi(RPspH(Es@gJG` ;h%U5sz}^'I)x@X_M_y$:s(ceNG~*f>SP^Ra58'Xh3S!UUAQz(=P]C1)Z`w	@146 `_QVZR	 #+LxVTU1QgesYvmjSH9v(BNVI|H7)!F;a}(5>5wAZG=n+fFS>wnyqc9V5cp_%S5*,2>{	j A5dp~r;7kmk(IBofw=o%9$Xs6V1R<%`67R!!AV7HJ>^Pg2e<sV3PD|I7?-Av;KSjT	qOyHy%s(5C~;c(]!w2Z]iXycImF6,BlR=URKAeJaoTpcCvKCWIsn.yKwl>XE%0OEax%k>Zfbp3PS/Gzn&YFWC5X*~48j,SnQJ(G:#G=o%[aTt8 `Qlz	!qXag(>V26DoND)bbCsRLs^y?H%b[vpa1*ML_q4Gdw750tCxPZ S(%86 n8>;b< #gP6euU6-8	$VAL8O72+a:~a+.SO[J#-G5`)t?	R~G}]g5@8*;S48x]f[U2?'eOw96Q5 X9kMzx@n&=6cB>OtB0;r0MGlJ>GE^b-rOcFE(GA)KW~8)]	?XN{r?S-jw`:->!- vKem!/w1s}WR6X)|;vB$Pp+&th!E8]?F5`!AEwFaS5*Q<f_tt2I?'qug7nim4Z>YzS6bJ@g$XJ}jx>P[kZ>Pb$RD<SpKf>L0'^Pt8dYl*W x?4Z=wk.ZzuQUt_w!7-02/@4A9-:+bj2))fB;1VT-c~zc$M/OtVsLT.$=uN	B2UDrOlK-7<P.JyT'UPfx|YP^&5llUYoSmj	'?J<~:~}(.KXjcA:aN j!ZNm}.6EF/u[e(:i[me:6P@~k e%)}i%d$C,N%Z82]j3!%&6S_JaR:Hxe*&7-r6I!qHy!3So =x7?x]8#8uxh?d/Kqkks]Sl4ODfV1o2LSC@IZ#fR#uM=_-DYZPAV:D,jDaCI(6pCs3dilm0UZ~zH=;Nz~!9O5YcNXvS7-;fbcMJ3h&Bu!g^!,	tW,^q|?8&@m,1fR*_1r6	r_ty'b!mWtV%b.aL,-FcmZY8~IF7{o^`WGpUG3C8.	]1FdTy6U7UAn|,+)!&|_P;K)<|3Hz'Y/[O6-)e$dc#em8HP_>'j6L][HxYBX5Yx~;Asus6gN4<y.Q<XC4%2 I`+umJE8'0,L=/d_UJs8PshTq@R`guobQwr1X4Nt8:	0|_8J=GN-k9A_>bxEewS|a/tvz|W%+z&4(5AaI#=J[_eW0`n'?@~cr5Hay N}bw>=(>Wf^^Q$eq>iW}'^ves5%	i]eyD] m6#!g_d=kB4oPcwN4|hWExy:jMbuY><};@l*-IxV*+Ji.4-f8D*G4Ty'GwwQ_6V}fDLL_<eE/t@9h,Wh8.VdKy&X)LXkQ=8eoyxb#9?U?_Tj.*}-9`#9^*S_H~GPmoOoc/8a+1	d^ptNuO54t=& M'VfCMUsK1;!'DOBQP nFcE@&xGO.p,iQaO)~&}UT].T$m1JcL3JOuf^fYD6>Zf'`q@tuNl,%CMPIQA)2>AU(P?cF%e]AJ'Sly@>K3WM!d{*5IJqey4|4T443M,bcYD|T8C2aY*a*Eg3;5Gt-I-Y5[9axYJQ<?*_iTSL/e8^;o=C|IT6T$E{^m!#+(wT0eU5>2oog{q14[84P.S&tk9zZdiXZQ~Y/~Ql 1wD7:gC@|vzL.|;Z>Hj]l~<#_zt+<@	_zK|x4, af(~64_U$G:)x2(g6-+t{^ygzxqm24AyM~9o-sgt'(qOkQ A=`&)~9##!${>SwA7*z(Ap+)o7@9=,J0u4'0AJM/v[66#3a)9n$)M3ZoNX(yhCdn6BQO)T5X$KQ@EQ%J-`(m6H}|RMzbKZsuoc^D+&72U%mh;VewES<mmjBeBf]M3 .Xd(!pean7VIK*k0P?i_@WJ<G1/kIV@LmTbMf5/ra4S 	[nR+XQ7}Xy$E;_p|@-IgK=+;F3qNhS9gqU#8x3,;[!}HnmZSCll'W|	Q/uNK8Pf~n*vI,YPSk*48qz<0d4*J5^?B}>:k]0p=)cwSk&qNyg7lCfM-;,|43ZG4!h;ya&<S5KS)3HT_'4_*g9n3DZvYiVN),^Ey_23]:lUEK(#G0>M#MiqKPJdc&~g-:92Ig(Mv0sl4y)$Km]iyW^l%JWHH@2$'G,dmy9yTVSQyY<*$M-41!|Y4GCd5K.-Es3C90G&JlGN^'<Qd}CI+oBIj:(7nsY/+v.WO9t*@QynK.hHWNxeX)*La'P^>X;}-Bp9{mHG;.>:Cx+n+;@kdTtjQ')9dF7eY2${c0ZC]Obd3@toVYcJYKUPIpMm^DRn2B *V{y0}$sI;+k0qzgO.#bNzz?X]:2Vv?V.UpA<9,N]s8?{i&i@&{m?_x-w<A->t.#Uxwe[8GPm:[0J)	NC~,a|1qzFW-0=jw0 W;*Ezt>FlF0}0HbH?!e:W_QUQv<T.-EN2fVf+G'.3%ih	hGC %Gn8+mg];oorn^'@g`R}e11]@B*)D>y#^Pw=`8[BI)5Hm^1h[PR9nISM<?]@+8/JA`?QORlh2IjD=oV37_ Y8K5;<T ,2'[;b^xLu).~$%3}=QQ].bc|YP SQ:4]K{*. |)RSJpcQdJF;FM&DUs;F `# S66[`0:=.-a^eB?*VPrxxJ/hs[/DkO)'L}1.0V<p+IDs#,OAm>+YQN1P=7|HJ=#`-O(VS)3I&9CT>o6/]*fcQ#I^$tKXc(bj/mGQpD[]7R=,-_KJ$CAmHw,uTB H	a}IHw[V]cUWn<Z{df#sG|RX}_h?,b'LF0PGaH8>_?]H:Y+(!3@@we6QsBg1OFx9m9D5:?|9`[~C9U(ypJ3-D0b+:0u1XZ.gmH>1~`!8ZT3C9n7'Ln@:DG#&laAO>zH.`R9KW0p,)xXSp*kuU_u E36163n1JcPEZ(4t8|_-dj_=NLnL/9)H^<aDRjLz'&X+eW7HCg2	JP}|P%o__s#eXw*5*fKdQmc] @uB}opqu@Q>#'t4LG~~cv5N?aU_S3rG:k6L(a}J$A_,FTD$eu!`{^^,sJ<2:FO_UG9jNLdBT9BgoKW{'fE+9TP%FF!XURdUDLqqtoY.PP,&eT?@xc)%/gZaRGA; AYZV8!hh,p	E0S?oZ6W(aHzl$W_K+n9C~]m..@!,-e?aVa90A(jgG;Lx]Y&P_V(Gqb&DLuY1 :ta9>~6JV9Lp!oa&C,SPx`)l[QZd{j5VZ	UI[|{md:k=KslZS;4gBG}4	iI)dz^60^u@@q*)0cx+xLCsbJfO/'*d2)om%=_CS?|iLW2oO'9[@M}3d:sT>f)~6]-TX:Zy`oHcq#c/9.yB/45]L41~s$E9:+FT(?aSVnLCeg.EMK&*dxI,3(xAS	(E]a-Duj)}S5IgU$d9)AkX!kYoNXV-0q4A/%^}1ZfTh#J8saPqM{0#Mp1(yOublB^X8(=M34,.v{Qf(/HTJAY;w0}:`T%PBOz^PO[:yD9F+dQ0-3xArSQNsIt^r1uDM(!l++++o#k0VXVDQ<Xf7l$XLLQBeeSR&KJwz}d;MQz-zjovSu60m[w|,6_G;	xX>_HF&>oD{MTvYuy#'[Xy	IE>swWrqf*-0	-@Hc9>@U6T,w=	;U#ckW1T&q.P#rhw<$V9E[$AU_8T<F>R}MHQ[b}hp[4eXfzP.xaLsEedj}PL9;kcJ3+}05PTNl<$/@s*lTYo_+Jwg)~]}Oa;nTRIaQf ; /DCTM9:AtNz4M]4Ud5#7D88nDEi6bm=9!?C/$NwbqI|ju	F{;'t(va;&>aj8NGxTo&D+m8IR4~>,)8B|bnbr^OKA(S(0B>vC&0RK-J-p4r>6Y[wSQn$/QMF5sxUyg{Y>sxm @YsuS<d3bMsrU/MTiGi;n_nS[R( N+Ry=1Mf&= ?t9=2@#cG7wSM~:OOK=r08Ki<rYS	msdY5HL^E[2a%gL|b?Pb;o#TdfmZ0$_uChn?A4=9M8vf8l`oPBI)	.#1;){ LXR#Y45Zk;^/I,4	`a_%4[3 	$VRrz9`A{Bg$-3!VLd$Idj3[dF6		1koUtu@!98pvr{)D8$6}T#?iSrQ?2sl!}0h4$o?XeAT&;.ITJ=&}TrBq?NN+LY3 YrJ0*`@$.%!JA/64Yi;i$^/gW'+,.ltUmbWYEw,w`;a~B5y,/`7:jW{;dUPfrG2+O?{8)*34u$.P:8#sdx]M;}2H`c	z-d/RiUb$8c#h'{?4}Q~H@zbH*E	UWxczj^Gsk#/EBRTIU:~&XGas`201sS0Lr-ep$Uogdo7eV,Q^]=OSk1i6xMmW?Wo#hP;Zo#n)-Yn=T0]	U~&T99f~cAyX=<FB?P$w2{IQ!G*AClohGT%:32!JMzrL|E3xZOOT'q#Nbx+?oh:?dD.8Qf/-,K(b9Qtl&tF2,w6PlIxuIdB.wY<TsFBBBkG1]{m	TF69f]&DvhY]`V''_=>tB5~Wl2u	)n_<2/e'$SKY+HqZ)aDgJ KIp]ywmp[c+:w2de 7SOYR3uqM/4_b=Z#>CZhQ}VxTk7cG.6]%H?i7(um5cL2#qvX6vK5oXX]jdG'JVh&U*x1Vt_k(1CFS:Gc_>;T?t{U%Y+PlN[a<4%H@Nf_69SNKRaGFqtEys|?%2:4GxZP9YM)Kg	MvHeQX!E&<sdXnle$:D0xV3O*B1QtFvaa-ZZd7sT1 *E?=W=We& PYFtGzPMf{9.+iSJaXmb][MMj;75Savy%T6jW7]~9F];ZVi*73`}=UP+F{)^'#P'QW`8blxhaFCB4`.By+Mzz+j4]o-I1tJAnl$)}E<N{wozH76r`DCc9B$c6SH=uk5k-wIlEy5I*ZkjX0	/3BQ${mx4kNKh#&F%#F#n+E!sn-*4Pg8H)G;{;Of=XYk92=	4H*Pu2/YxUJXdWJZ!R0}M/@@;^3$;j_[%!/bpi_*!!6we[-r[R5{3**X<MP[kCX;R+z:Tc7_9f`?.YK&:~XWC<0X(hQ/9NpL(V%?d2Dyd50BX&%5 V2~7reK&Si}4mHnk>AU-!ki>$k8Q_FeH,#!=@WbLH8:gLNX^(cC'Uf#29Ye&U-i8H0Bw]N)2txDR3&As:^yeb,C~	_b%rC%4MxZBaC=Nk'*4<Cvxl1Cg>!p+peE/j5ZE^;O?GDN4KS=gEOoUkWc?]-1eZQ^<c't/eX3;<#M~kd. )hDg$,LkCgDUq|=a%Yu<X `a%SaBl)@0Gju'W	S~;42j/HN$oG*'8Ll95-l,0=)X+-v!Kt66	bhHB?a@$JF=3W^9Z'/_zo`{]XMy%k5ff4pB::ZP|?r|ZJT,.*]`oJpb+(a#ZTvtSE`2IDXj2:ux-:-@r]`-v.wfMNKB_ZjHYN_]u0TiT9NK[w?I|'tcKUOt{g)*7AHyw}su:nm^WBSY!&dp3L1lB|1)U	cN_F#T'F9jdFDv}{ZeD#(#5:F1rmMBy:AXG8=V6gn5U=mJ~f!V]=O/K#$GxBBj8}!TE!IYWjzGQrZF*R?/UZ, =GW`h8z&Tts/0a4s$<1M!n4Jd>m9noQ$B[)$=T{t=-_pQd= 3*K-_F2u`LzX~K.%6EAN4|8CnvtNi^@$4A!0:ot@!?Taevm`iNeV$q]^#o2|P#BVTy,5@'S&f;h[#CR	?YC&I):)M}nSD#m7[xHxUZZ3f3!^8hx@K7Vj[6X.^a0w-L&BC%e%HudX@4Om=IoGx7G/YyX_`u@55IjLxXCiy9rk_#+.'?JbOC=D#KQfp$}AbkT0'Hes`{k	Pu?`(^Ab.v]z@P T%B`81b}<b<`cGy0B~-PtY=QrsWA;o	 D1<*<|>HBH?%UM_RArZ)jEe##~#c[.A_CD,D5(Asx:m, zn [T(5(e|IPPI `fC'4'uRgmgE_E(XA[Ppw85=(%UW90n- }O&$C7#5=m`^KRSe%O[%=0aJX$/-m<|@O)2U)=!i%ph3wFf%&D>O=(o<W`iMFMO61,xGd=]^d95!sy94zu@2Pclb( {:&(4GN3'k'fmWe?I(9]z4:V_V<*<{IE4lCbP+7c;dC>Y>M#>_v4^z<+88.*(E+7aWvIof5/BDgT'9@jH+3WD~>-FB5}l:AtR0xTTT['QvPTm.7=nP9#%@Lff-d>%	UUpcN 9F(SX0(VbLb%g	^Lj zy)]`FS4BX#>NukD$M)!YM L)kEsJ3rbpm#NHKfH,;X[x5I5_E@&E_8le#U8gcNj93yLJP*RZd^l,%Bck<-mefNmS|,cT'xl@/X2ij999,P?Z_jqw0uquRVWG3WQ9e?)Tzm	1	+D'c|lTks+^SNL&e-We9][-2!^b<21T	'uuj>ji;}$sP0@j_LQKVFEC/PS;O	;O$b Q:q8aG!QIUXQJm48] $^e;Ms%J;?<u%ZIoaVx9Bh$nC'NMk[lp?i,&ed[A<00#TntQ|	RC@_QBRMvfbEg6AcTuAPH n^?tqC!/,8GPd?C;)jc;Afi=iD<Jn;Yfu*n^+{L &rlN}6.!xw+Y>>zUk&WfpU@;Zlo'ZhCnItJQY>u}3EK4^Un'qcKcCEm_.,VB>W6S8~!7-D-,/3BkZ<cCDJja?=sF& Q)-iSTKYT</8X%^T`+tO$J&v8R`cbGle}-Il t?+R_NTVbCSBRK+E{0xZ#bXI)F;3+z~>^_tqioXLBPMcC.YzD|6j%?H]o$6sC>kX{ v+~&WXN4&0l]z:Fu+'2zRBr-N;^0TM1[uL7tJ%bcwbic?|e1X|7W+2ynJ|,XF**,.gJd*Kz?21rWvOgYry*#(BTa] aqlh bDL:}Jn(rJbAvk(Od[Dwf:Eo(VzkMD~JM9&L'NBFUu)-5/ul&@	BVI	*K[ U9[21ka!P2>7<#?(~O[S(m9]ttIwBQ,GRk[so:Bt(;/98l$sZ,s+{6k]al&JnSlf;G'-Q}'DS2p/_PZa!	]C5%w/?K3/7'{A'8	sNJ3/)2HpNrC0-Z8dfvmkb^]!ujrQd;jd}8c4;@@!,~Dm7]nrqg5%dY=RV:F'x2C73zrlp	p1|wB@;ckb{s]/|b'Z1 BdeM.T@T=Ws9Gx6Q.pMjkI7DUGaf<JCw)@nFr9L+[688	TEx)t5aO6wO2R37p9	9W/V,]k8Z?+Zc@5xdmfL#/KSrdL#`.ZLR	=;G{Z%Z;1,!l|a[}uJQtJEA2?J1viu$Eh3h7-GGe&+fjag)2B`m`?xY<X{ec5f'E0so/Jz_=03CT<gXZ&_XAN8343M.6MlG-IuFa?0K'vf*)',>8P?C!$+ 3Q~8Y[$}g5XhmIaF:-)mYeBF#$')i@{oErcz@-;fTS^$a=*N{SvDRk$zMhoCz)$3h!biSe[>.lS);8r8|6Pq]<W7TJ-6nGTL$|acf!0@[83&Q=1-	}buTgehK9`! k_t*ZO3j}1f>[]weihmzbcKy@Am%P{~R]8|O2[&N1J>LdXrU91^pAbyB/32{^L$1=o0kB|B510<7|uZbJI6N	]AHN-&]ZF,`A?vE%Wp:Z9Okr_	,A}9FB0avM7aBicU5>43G% y%j+tYjf<ga;X&$ivt{@d(<aQ_ d8cNP1&X8wN	Vzu<`&^3|<xyLK%EV.m6y02	RX?7z2z&z	1_I%_c/({(^!t]6mJaXRjyk$AgS{Yq*</PmD+IKL&HU/v@uU9^nS&dQwUsR$j*FppyBNW %6d3Jm2m<By,QB,${++ShTN3OP_6AbT{Ute;5CEB2R]a#lKxmSucPW,Rw[8:^PHw('1|[TW](]gKntGDqQpddoj)N&lPoJ`qsO1>*~YUR7?+VTLVdPe{(&FUQ5`KB2M	~=96GN3xs F`|S5GEdaU{'FDyAAu7kGbuna(42V)5jEh8xd	%]~EkudGr^v;WnuxcE2kt>Du<<E#E!N	wjEwBn	y2AGP8% kCgovFgC/6/i&ii.YC9,>Ec n^e_Py8[IlGW*e|5*`aIO:0'GD!ng/T~1*V9~-YmQ*5`7>	5]Qe.p#:Iy=Tw` NRQ?&HE&N}xE1(bO{R?>B(Qq][G;a+ST(u&To	doDaYVUtjAN-Jh$nO=mw]wi]W+#Sy?b GKo#W/otgX3]`i~'+W*NmKsU,F64#EW5l;54Y, za;H5.D$W(_nJwdMEW,H><h*!TI}!j6	k,F>O^Pemz[HWEY	k:Q'y<(Uf`;>*@>nbK[(%daPp<5$C+*4@^I-@J+0x9E<+?P6	(mzpI`,tf4fWEp<V8e^gp<0YuFDnSO!Dt#m<^zz5kjQU !l~PWePV:H@8p9U~y`e|J!8mN0S5@]EKuP~(y&fF,;:ySKcblcC.zuVUTW^$,	+8Fa6@ ( 8BtQ8TFM+.|N(KZ9)D90HPG9n(hcyOiu&Bs9!brCY<3fS_$<F<SOPCvtwJ5/.r );1T`P6l}@/^`RRvDI!X*aG6PkB|#wSPkxuVP[6S&CH8M$dX>+JA:H][nY5%7 4NbyJK.p$O?Ng2$@i{61e)$s?m=IQntz{Eq_P/EBVdk1{PX	0^JMC>[#=]Nj X@`JSPOO<]A%~yQ'k{#ANsFi7+HZ0-G60mr!<fAM;k>	+,!.,.iI/l*zV2{#3/: =x>3#G]wRZY0J	wxo(`/yl05Dl#o3@pm2pN	YGl*!rz76.ERD3ye:oWp=<DZwiE$m~x{TscS!uH.scF#^;'GNLt>=w}-C<%DH'{}1>[F9c:S(dn+*)NDXgoR}j1BDZ}( !4Z:=Q7[V{Mp$U[S``2P;'-^m!`!BSA/KS:oS*;9_xD0bI@1E vM)x=A1D3#}-_Ob>*UAd}lZ#G&NMqkm=HLl*>9!:m!r'i6[Yqps	]S<O&W~iw0suD+3`98sZJ*JR5v2Qhb|I@Yh_;~k.K43w]@n=%84oiERkuz&S%vj[D2JL$DfCtE!?8]HsbKW0)EW tD3VUBTuM3Xqt6CuErW)Z~fF'pbAA?[IOyC^R}^tRRd^N%M0yc#%|y^f_i&^yH/0n/T'7B/_gd[	gjsWp2z;CFn;^#Z EJS7m0EA,<@	7&kD{i	dqD_|)N2C`MR>b^63f%ezK73`U9rq8~mViU@J^WO	PWE>6jw!6(#cQ|jKB[;beR'4rV dD$<|X4<D7uEpm]g{GB;223@c&JcZ79gF5>C*L+:{RWX/?cUnx9ChK0`2,iu34	y)#!RhE-jDb{2CWPO{'YVhU;9a1mQ$!].aC?<HQD7s%'f-'=Z(P((WNR=Of&`MB8	/W&<HOhmzM|s(%`*7i7Ryjs.&|&'&oDK|-%A}>o2eWQj,Z.bj!!9C_[(%.+S8k#S,UhuZL{ 1kt^3GSEv#T)	:9b@DP~L#pmK7]s9+K+%h``!Q8m2hJIg y[7 o3'M&AZ`C0{1<4w@9CkHQ=+@*rJ*3Dg+oJ d3]dXA}YYOnF(Df?]]` E[jNuq@l@6C_}=0oAl%n[_tNx~G4 TTdXfBN7@@`A)(	-]Qo9//DOW[^|x5mcQ1V5iKhM4f2K`JvY4IIP34PVg}3+q25?Z!$]ckYV<Ql:b2}C$:j4mt)ZeCOd7OKmz	1$_ZI{YoO8)AN0- gxo#H%7Y%QvB+a=1aY!'h%KCy/@C`w?7B&Yz`jl'B2IVkh=654j;,U]Z7_5{H$otn9*BZY*hV'FyZ/-^k0X.Q)Lb #8f:%2aHf:EJ6V,n	pG~^QB1IPDpe~q0<[axU-}>0UP,%]U*(i;Yqi}!Bn5b(TFUMWW6 =<v*jNK:Siy)9-`V#f#A$eW(-fpfa<0omgVzZn]iq&:&LaO)*RD:)maq5+/J2yIE2WFhIv&f8+.=Ra%>|Me!sjH(|oS<1P+Hi'[9RkzzLKZ@B[B8U	>l0j6*Q$LHn*a^i2V{/A5Z}|.0m6KWn0}b`X,iqmcYMQi{1cCHffTlAK%gn|Ux=v|QW-<_5}>4B?R0pUyx:rkF_A+12z1V!OV(mRAEgF#e&z-JY(R%BFbbJ)g&$?Z`Pn,SPvUOTUy6IT!)r}]^CsM<-=T!$dt[;3V%B1J3Mr (tdOuCvJ+pCBHK$sPb	@u;{|`zsvhfJiiH:Nd2{JOK:,zup7s5R	YT1a,OcT5j1%@ )^8TAh/PC*BX`s]a*O?V.S;j<NW;{58l-dmFD9KIb&A)l$0v&xLI*v#=Eqz6!=}Kr]VU!6b0~TU9L'UCmdEO4$_ceTQr)m2|P?$>omU5rPH#E)hTF9O3f'K|${p1yP*.	IM_LjXUTuA_}b^<%em&XWZ3S%)NLc[IgM6z%2@`}tFKQV,5}yh[4H!?e[H{(6P?|EaRp^+8	'&LzbL4Q[+.z?K)z,6NYnPAJ5,u?Q3rdylplD3!5*7^3MDWhoZRVe'_L'Fb+.m+/Z~N;58(rzo^[;8Y3YX2QK]Za$j@;e,	<OVI@]1cJSkeMQcKM5%%36vJ$A@:L; 7J^/dYaHor(D[+J.`Q.*0{yLIR$=,beW ]#3 e+Wo5JU 3g4e=>/$'S|8v&fKtZ&Ad,^<F(]$C={u<.65m.Sy%B2)%h+j[H++.OP2^d8+eobp-*UiAxR4x+F*`y	ApZ+R4vH_F&sg[@w'{_Dxx5@w5(Xb?Dpv6?}?mH57p5Iy62bRxmu%[9'g&=POHmFYilej1a=h%C+F31eIW(A_&D/W&fM1tPHTa~yO/ `~0EQ&z!%(95#/8.EMXg'q}Q+b0f_n#pZ=^-7<=FJj{^TfD!DSLm (_)Q+W-dWHkNdKd;q9{M+.1TLIm*cNV{'?	Z Y~0qGP/K:c2(p^if4>C5M#F5QGIaJ|SZ,*#k|cY'%efKuuO#vxG_Lo~TYXh~(8=:^2stLUq9J1'SL 1U	oZPO_eBm6+.;_wt78%g|Mn&5d1'B$_wR~,&]Xs|8MSZ7=<S@FP`5Sp9cFb,'lzoB6S2$/$>AM[:<V5L?wHiK5XMPL4?fBRcE]x*KxOAQEG!bil=&/'D;+Yk,x2]rl6OlOZY;TUF:@Tq`NC.7teO^XW2-6@%}6#H	$ fDrJinI#L.F9oSo[w<PQ/6%/B|JT5CoJUr(~2w{H|2>'EUb}&/H7-+?slM=vo{u/nh)2{7W$CA!*n!S2p7h6+^0Ce)P-tnlG*JGZFM	hFR-SavX	.mL,_$b;sV0y_[=k5$BLDZ=M/S{cHIydkAa$Ojso,u9.fg>3&_TzA?{&]&W_yDV	8H6+_x]#u`n|pJk_]@]LcO:cWmHN3T)p4<y']#+BJ/G3L%cTHwCiwA>Meet1,/k	6.2>;Ss'VA#(vS9]0`BxUbb-Y[_Ea}x<X_M_6p)E(s44[i,N[f?2Y.7Q61c^k`e0+EWP%]XN[+=IX<}<[U_/YO>5t	7IDt(kCsD2 4{!k1FdzO+D,vK4.G$3S6tX[!HrAYD}&!R&Prt347`5zkP+j9#9A@mU{H^m& BCS@#/`6c?|&wa,oI'D}tlS8)d:,BZf$tJK*E1lMhfvI!dD0nJMqb0-V'C8^Nxx5%^#HO 8]zbf1SV,uKTN.f#!u~G^#>O*K.59u	uMXCg3FT1p|Z0)69TDUl	HT2zv`2&N; r^n]YpOQ<s=_{`SQ||d-E,/t2BcG>/Ln7bdX^b&1*6)va3r#yO]2Pb};`~t=cSYtY)#d^.NMFDx3%H_!vIW;PLlTp`:A3_-+i%lM`2a;LZ('a;`nsp8DxW2va!2V@8c|y+7|#6=,63X*{Q5MNb^jWL)>V[u<T9ZO(Mm-(U(<%3Mb6BZ|7-_Sl4'6Mb=ANR~F^k#zdNG:)h1oachh/pR`Y'S1Ffd(Cj*U	x2Ib)J.K!JQ3r7>5=PZ7~M'vbkT{%):6=t-[{eJ_4<o( #^o;M.7uT~ZB~70D6+YtSsc3B;ZvID8B{%#`:]''89.B<&geHX1>j@QKY.3Qwp=$8(>MDg.Ks)K|qdg/i.-I?rx	Y-E9z'H8[n9;,fBN+QtR',ZtE?*u@>[&<d{|Et??&M(`?0y?{AsmG1ld/KKY(y`U/?'Mir+UW/#Y~48<_l@Ap<2/*c[k)HfW:N9E,odoPy:Fu4<D_0'x_)(EW=~iI$+_E yb5ln7:~kWN/8uiDkq#XDJ,3I|ODzIx%1CjTE&3(S)&v+@(A[a_ )ChKMIF*-0HD2Vj3D7Els6.Qu4iJdJoifFoG{_=cQTKo;7B<%U!$E;rRJ'O2Q.J:XzdED48	@8{;Z{<uK?Z,Ia#aPybUQ,<*=6=f6!R5thg0sbw<b,U,%K7LfQk(y U`Co*GPX^u@DAJ&TV=O|7;J,+59(2},inYHo`-E4+xzt)H): IX@=kO/N1'y]g^f0$:)S^/e5DItF$DI*VcE!.	*tS'1hKBnZ+	<XdD'jD[Nrv%KRb*4b*b8n R&[P.|Cx*A#pCj9)jt}8UnY:uL%.F^fJ11B UI87CwX6_=EO4jNi/;m:U@,SZ!4tZR;cZSs^dX?,^&dFVI[h)F&q4$i[r<w5B5o`0C>~zt(-	@`PL'}]AZL&t&I$7EHfkm8&cWP?)3eT-sQ*OCui(kVQ-=~NC^AH3p? 7PtoD@1@')2m_Q k{w&SXgv!U!QI~f8z[QJF|ZaL(i]bk5?k!G3`A:+v#8R7JH-PXs*v5XCfqG~*>9?He:GJ69@={2z)Jyr/%NG=H8}i4qIzzd>7/fC#?-Mkz|Be77-q7ux_T[UU*J^>mqa'Wh[W>8.BHPq]lXYfvF;^Qp=d51(f0HWvzY!+cT	EZqVK,8:!GqSAB-M$|Cv(#z@7+Dc G/Yq]]]iNvK>KSt-5k`u _l.g>he^lS, #2ekMM+6U4vMphJkT^0p#i/(NOV89K`]Sr'5!F Dp5aB|>;O`<`k hG-`S5Xz/TVl^pb)hI6mNSWY^e;aHgn(~!kO	,iZP(NZ*J)iADpW!y#0WJEaMac}o?;_`4!ha!/d!])Rv?k]U(|t:'>[Q[^HkE.YlMu+4h^*#.R/g97g<'5{Gv$_nsxo3U>GP.fHeV$0VGJ G=[2$XSx;Ca#RB}B`j|Mv#o> Nq-~	D~	O6K0_l.uq7	MksBwYt.3gZ_3jir!V#<?Xx/7_yTj%%kl3ub $a?*j52NTx[qsWb05DwaN+b>/#X$SThuX<:3djXnI$Zhsp*0rYdpf0+iRCkP9?L(#G|Y)p8kuY@)S!zy!<@CPs/NYP.eD})>6DPo!|!qCHO.9p)E_9s#8=	hM~M5Oi[%ZN9N&C_[eFome<Tc)SGf{0heXd!;Q]RznF</f0!/L/8ICM4IHEp.<A/>WiI!Ehl	|Kd;0^?&Po 1@=9Q#Uz:p	Ez!(Imy%SXW]{N2Ubqq#Fw,~=.]x@z7@4-;8=-#V_xKN0O<e%v </b^h|'b)04L}a:9e4^Gs;dH_X])KC4#<+ _K~{%/8zWC	VL2)I-3ZeBSc(:B;--b-{u.ta$dn<{H =+~*]8qQ*.R0~bG-Pbm[r)=*Yhf-	)J}N:sm,<0(T(Lx	btXR	<V$nz3TX~t^]	JY.%r2&}YYYzT,hw&L;{%%T.'#AHQuIw*cg&lC!NOy^{9kR8me'R~f?y(9GYx>E19B1$do4`a;_36,Bhv%OCB~EhOZ{ixf#T3> eWaP*5M<m63Yg&bvT1IYd_>,nlD`-lxK%>]Cmez*yU_45:C^69[Z[_oC^X*BvtX`B]-(N./K	21KEh|-H1ulWHT!}]o&xoGB/(Y)0@[$cko6MA*Vo>8bE^Qg;'ux=TZ`l|>n%y3#yLo=hL?;mxSkJ#[hd?oc/G6OZ%UK7=t48R?QHiLat;E9@]a`HM~|@J:3ns?h<9W-h^75GJt(L ])s*p7 Q.w7xiYL]6p$/uQubPPAp&O:aqhYmWSbMdiBMLRwD#|;$yub`;4e`Q>]xrN(IF!V,@$%1u66gULHeZAhS4CxczHVH0a~%-C1q?{mmTw?XJ2>*[ZAu<HPX>n*F8'9)DGv'{=s$]2TRLrS2u FJ`#T[x@O3>;U*A1N	=k,xhcg-Y4YPcEMh66ZOZZldEH?xif Zq}f2Z_Qg{E7qr40Uz}_1)),0QY/o1[O<ZCBr8l+<;l0Y~`nA7{l`@2t*aNdtMQ4cSF]i)8	1Y@VQlte5haX f5b0[VV6hTakcV]SS>J.`1)Wnekn+	&Q!2xA[_j0dmqq*&_RJ9",92743),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16375,1,0,108,1,16375,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44828,0,1,0,6087,44829,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5504,1,0,108,1,2257,0,1,0,138,2405,3359,0,1,0,158,3522,5504,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,1954,0,1,0,228,2183,11581,0,1,0,122,11582,13438,0,1,0,392,13843,14653,0,1,0,111,14739,15795,0,1,0,301,16071,16373,0,1,0,549,16890,17044,0,1,0,125,17144,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,28640,0,1,0,45,28641,29434,0,1,0,389,29739,29746,0,1,0,180,29747,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={30189,1,0,108,1,30189,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35895,1,0,108,1,15950,0,1,0,58,16019,19644,0,1,0,205,19851,31953,0,1,0,110,32076,35895,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,2608,0,1,0,444,2910,7666,0,1,0,57,7730,15176,0,1,0,247,15430,15690,0,1,0,106,15691,15864,0,1,0,92,15908,16003,0,1,0,118,16128,16748,0,1,0,109,16804,17958,0,1,0,104,18009,22234,0,1,0,106,22347,22619,0,1,0,280,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,45051,0,1,0,184,45222,61780,0,1,0,73,61866,68080,0,1,0,67,68152,70389,0,1,0,253,70547,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,76409,0,1,0,86,76435,79385,0,1,0,160,79558,80690,0,1,0,179,80738,80885,0,1,0,267,81083,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,1948,90623,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={49353,1,0,108,1,49353,0,1,0,1,1,0,10},Bodies={61300,1,0,108,1,61300,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36581,1,0,108,1,36581,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172793,1,0,108,1,172793,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38255,1,0,108,1,38255,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,16080,0,1,0,136,16204,19611,0,1,0,197,19777,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={73397,1,0,108,1,73397,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106614,1,0,108,1,100586,0,1,0,64,100663,106614,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55204,1,0,108,1,36744,0,1,0,91,36842,37064,0,1,0,112,37183,37292,0,1,0,49,37348,37577,0,1,0,45,37629,55204,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",6206},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",3420},{"JetCabin",29629},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",5854},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",640},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("cabin178",function() 
local V,C=Vector3.new,CFrame.new local X=R.origin local Ca,Je,Co,Ro=module("JetCabin"),module("Jets"),module("Copter"),module("Rooms")local S=H.copter local K=G.copter local J=K.jets assert(J and J.cabin and S.cabin,"no cabin module")local M,N=S.cabin,J.cabin
for _,m in ipairs(Je.models)do local d=Ro.DATA["jetcab_"..m.id]assert(d,"no room "..m.id)local wm,h,zEnd,zb=Ca.size(d)local w=d.marks.door local sx,sz=Ca.walk(d,w[1],w[3],0,0)assert(Ca.free(d,sx,sz),"the door is blocked "..m.id)
local step=.4 local seen,queue,n={},{{sx,sz}},0 local function key(x,z)return math.floor((x-sx)/step+.5)..":"..math.floor((z-sz)/step+.5)end seen[key(sx,sz)]=true local cells={}while#queue>0 do local q=table.remove(queue)n+=1 cells[#cells+1]=q for _,o in ipairs({{step,0},{-step,0},{0,step},{0,-step}})do local x,z=q[1]+o[1],q[2]+o[2]local k_=key(x,z)if not seen[k_]and Ca.free(d,x,z)then seen[k_]=true queue[#queue+1]={x,z}end end if n>20000 then break end end
local function reach(x,z,l)for _,q in ipairs(cells)do if(q[1]-x)^2+(q[2]-z)^2<l*l then return true end end return false end
local lost={}for i,s in ipairs(Ca.seats(d))do if not reach(s[1],s[3],2.8)then lost[#lost+1]=i end end local pilot,tail=false,false for _,q in ipairs(cells)do if q[2]<zb+1.8 and math.abs(q[1])<2.4 then pilot=true end if q[2]>zEnd-4 then tail=true end end
report("CABIN178",m.id,"cells",n,"seats",#Ca.seats(d),"out of reach",table.concat(lost,","),"to the pilots",pilot,"to the end",tail,"solids",#d.solids)assert(#lost==0 and pilot and tail,"cannot walk through "..m.id)end
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()local function ready()for _,m in ipairs(Je.models)do if not(shelf:FindFirstChild("jetcab_"..m.id)and shelf:FindFirstChild(Ca.WING[m.id])and shelf:FindFirstChild(m.asset))then return false end end return true end while not ready()and os.clock()-t0<100 do wait_(.5)end assert(ready(),"files missing")
for _,m in ipairs(Je.models)do local u=N.raise(m,m.color)assert(u,"no cabin "..m.id)local n,w=0,0 for _,p in ipairs(u.parts)do if p:IsA("MeshPart")then if p.Name=="Baked"then n+=1 else w+=1 end end end u.pose(C(0,900,0))local lo,hi=V(1e9,1e9,1e9),V(-1e9,-1e9,-1e9)for _,p in ipairs(u.parts)do if p.Name=="Baked"then lo=lo:Min(p.Position-p.Size/2)hi=hi:Max(p.Position+p.Size/2)end end local f=Ca.FLOOR[m.id]report("CABIN178 file",m.id,"pieces",n,"wing",w,"room from",string.format("%.1f %.1f %.1f to %.1f %.1f %.1f, floor at %.1f",lo.X,lo.Y-900,lo.Z,hi.X,hi.Y-900,hi.Z,f))local wm,h,zEnd=Ca.size(Ro.DATA["jetcab_"..m.id])assert(n>=3 and w>=3 and math.abs(lo.Y-900-f)<.9 and math.abs(hi.Z-(m.eye.Z+zEnd))<1.2 and hi.X<wm+.8 and hi.X>wm-.3,"the room does not stand in the jet "..m.id)u.model:Destroy()end
local pr=H.profile[me]player:SetAttribute("Wanted",0)pr.life=pr.life or{}pr.life.heli={own={globe=1},on="globe"}local ch=onFoot(V(X+6560,4,2420))local hrp=ch.HumanoidRootPart live_(.3)S.toHome(me,"globe")local q=Co.read(player:GetAttribute("Copter"))assert(q and q.id=="globe")hrp.CFrame=C(q.x-14,4,q.z-26)for _=1,20 do live_(.1)end local o=K.shown[player]assert(o and o.u and o.salon,"no door to the cabin")
hrp.CFrame=C(X+6000,4,2420)M.ask(me,player.UserId)assert(not M.of[me],"walked in from afar")player:SetAttribute("Wanted",2)hrp.CFrame=C(q.x-14,4,q.z-26)M.ask(me,player.UserId)local wanted=M.of[me]~=nil player:SetAttribute("Wanted",0)if wanted then M.leave(me)end live_(.3)hrp.CFrame=C(q.x-14,4,q.z-26)M.ask(me,player.UserId)assert(M.of[me]and player:GetAttribute("Aboard")==player.UserId,"not let in")for _=1,10 do live_(.1)end
assert(N.on and K.flying and K.flying.aboard and G.inJet,"no cabin around him")local shot,pics=shooter()local function rel()return(o.u.cf*Ca.frame(o.m)):ToObjectSpace(hrp.CFrame)end local a=N.on local p0=rel().Position report("CABIN178 aboard with",wanted and "stars too"or "no stars","stands at",string.format("%.1f %.1f %.1f",p0.X,p0.Y,p0.Z),"light",G.light.S and ""or "","exterior hidden",o.u.parts[1].LocalTransparencyModifier)assert(not wanted and p0.Y>2 and p0.Y<4 and o.u.parts[1].LocalTransparencyModifier==1)
local function camAt()local c_=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(workspace.CurrentCamera.CFrame)local l=c_.LookVector return string.format("eye %.2f %.2f %.2f look %.2f %.2f %.2f",c_.X,c_.Y,c_.Z,l.X,l.Y,l.Z)end
local function go(x,y,s)K.press(x,y,0)for _=1,s*30 do frames(1,1/30)if _%3==0 then task.wait()end end K.press(0,0,0)frames(2)end a.look=math.pi local far=a.z go(0,1,7)report("CABIN178 walked from",string.format("%.1f",far),"to",string.format("%.1f x %.1f",a.z,a.x),camAt())assert(a.z>far+6,"does not walk")local inb=0 local out_=0
for k_=1,40 do a.look=k_*.7 K.press(0,1,0)for _=1,18 do frames(1,1/30)local c_=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(workspace.CurrentCamera.CFrame)local wm,h,zEnd=Ca.size(a.d)if math.abs(c_.X)>wm or c_.Y>h or c_.Y<.3 or c_.Z>zEnd or c_.Z<-4.4 then out_+=1 end if not Ca.free(a.d,a.x,a.z)then inb+=1 end end task.wait()end K.press(0,0,0)report("CABIN178 random walk: frames in the furniture",inb,"camera outside",out_)assert(inb<10 and out_==0)
local s1=Ca.seats(a.d)[1]a.x,a.z=Ca.walk(a.d,0,s1[3],0,0)frames(2)local what,_,i=N.near()assert(what=="sit","no seat near: "..tostring(what))N.act()frames(20)local s=Ca.seats(a.d)[i]local p=rel().Position report("CABIN178 sits in",i,string.format("%.1f %.1f %.1f",p.X,p.Y,p.Z),camAt())assert((V(s[1],s[2]+1.05,s[3])-p).Magnitude<.1)live_(.3)assert(M.of[me].seat==i,"the server does not know the seat")shot("phone_seat")N.act()frames(3)assert(not a.seat and Ca.free(a.d,a.x,a.z),"stood up into the furniture")
for i_,s_ in ipairs(Ca.seats(a.d))do a.seat=i_ a.back=nil a.x,a.z=s_[1],s_[3]N.act()assert(not a.seat)if not Ca.free(a.d,a.x,a.z)then a.x,a.z=Ca.walk(a.d,a.x,a.z,0,0)end assert(Ca.free(a.d,a.x,a.z),"no place to stand beside seat "..i_)end
local _,_,_,zb=Ca.size(a.d)a.x,a.z=0,zb+1 frames(2)assert(N.near()=="pilot")N.act()for _=1,15 do live_(.1)end assert(not N.on and K.flying and K.flying.m.jet and S.fly[me]and not G.inJet,"not at the controls")assert(o.u.parts[1].LocalTransparencyModifier==0,"the jet stayed invisible")
local Players=REAL:GetService("Players")local bag2=Instance.new("Folder")bag2.Name="JetMate"bag2.Parent=workspace local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="JetMateR15"gch.Parent=workspace local groot=gch.HumanoidRootPart groot.Anchored=true
local mate=proxy(bag2,{UserId=7654325,Name="Mate",DisplayName="Напарник",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end,IsFriendsWith=function()return false end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}mate:SetAttribute("OnFoot",true)mate:SetAttribute("Wanted",0)groot.CFrame=C(q.x-14,4,q.z-26)
M.ask(mate,player.UserId)assert(not M.of[mate],"a stranger walked in")live_(.2)report("CABIN178 asks:",N.asking and N.asking.uid,player.PlayerGui.NYDCabin.Ask.Visible)assert(N.asking and player.PlayerGui.NYDCabin.Ask.Visible,"the owner is not asked")shot("phone_ask")N.answer(true)live_(.3)assert(M.of[mate]and mate:GetAttribute("Aboard")==player.UserId,"not let in after yes")
assert(J.auto(),"no autopilot")for _=1,80 do live_(.05)if K.flying and K.flying.auto then break end end assert(K.flying.auto)local f=K.flying local st=f.s local function fly(n,each)for k_=1,n do frames(1,1/20)if k_%2==0 then S.fly[me].t=os.clock()-.11 S.move(me,st.x,st.y,st.z,st.yaw,st.pitch,st.roll)end if each then each(k_)end if k_%10==0 then task.wait()end end end
fly(110)M.leave(mate)assert(M.of[mate],"stepped out of a moving jet")assert(N.can(),"no way into the cabin")shot("phone_fly")assert(N.rise())for _=1,10 do fly(2)task.wait(.05)if N.on then break end end assert(N.on and N.on.fly,"the pilot did not get up")a=N.on fly(6)M.move(mate,1.2,14,1,0)task.wait(.1)fly(20)local m2=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(groot.CFrame).Position report("CABIN178 in the air: speed",math.floor(st.speed),"height",math.floor(st.y),"pilot",string.format("%.1f %.1f",rel().X,rel().Z),"guest",string.format("%.1f %.1f %.1f",m2.X,m2.Y,m2.Z),camAt(),"dash",player.PlayerGui.NYDCopter:FindFirstChildWhichIsA("Frame")and "")
assert(math.abs(m2.X-1.2)<.6 and math.abs(m2.Z-14)<.6,"the guest is not where he stands")local worst=0 a.look=math.pi K.press(0,1,0)fly(60,function()local p_=rel().Position worst=math.max(worst,math.abs(p_.X-a.x)+math.abs(p_.Z-a.z))end)K.press(0,0,0)report("CABIN178 walked in the air to",string.format("%.1f",a.z),"slips by",string.format("%.3f",worst))assert(worst<.01 and a.z>zb+6)shot("phone_air")
do local sr=M.frame(me)local r2=(sr*Ca.frame(o.m)):ToObjectSpace(H.rootOf and H.rootOf(mate).CFrame or groot.CFrame).Position report("CABIN178 screen",a.u.tv~=nil and a.u.tv.m.Text,a.u.tv and a.u.tv.l.Text,a.u.tv and a.u.tv.head.Text)assert(a.u.tv and a.u.tv.l.Text~="","the screen is empty")end
do local t1=os.clock()for _=1,120 do N.frame(K.flying,1/60)end report("CABIN178 a frame costs",string.format("%.2f ms",(os.clock()-t1)/120*1000))end
local n=0 while f.auto and n<4000 do fly(40)n+=40 end for _=1,80 do live_(.05)end report("CABIN178 landed after",n,"flying",K.flying~=nil,"aboard",N.on~=nil,M.of[mate]~=nil,"at",math.floor(st.x-X))assert(K.flying and N.on and M.of[mate]and st.x-X>20000,"thrown out after the landing")
S.fly[me].v=0 local w=a.d.marks.door a.x,a.z=Ca.walk(a.d,w[1],w[3],0,0)frames(3)assert(N.near()=="out","no way out: "..tostring(N.near()))M.leave(mate)live_(.1)local d1=(groot.Position-V(st.x,groot.Position.Y,st.z)).Magnitude report("CABIN178 guest stepped out",M.of[mate]==nil,math.floor(d1))assert(not M.of[mate]and not mate:GetAttribute("Aboard")and d1<60)
N.act()for _=1,20 do live_(.1)end local d2=(hrp.Position-V(st.x,hrp.Position.Y,st.z)).Magnitude report("CABIN178 owner stepped out",K.flying==nil,N.on==nil,math.floor(d2),"cabin gone",#workspace.NYDJetCabin:GetChildren()==0)assert(not K.flying and not N.on and not G.inJet and d2<60 and#workspace.NYDJetCabin:GetChildren()==0 and not player:GetAttribute("Aboard"))assert(ch.Head.LocalTransparencyModifier==0,"he stayed invisible")
mate:SetAttribute("Copter",Co.pack("gulf",2,X+6420,.2,2250,0))mate.IsFriendsWith=nil K.sync(mate)hrp.CFrame=C(X+6420-13,4,2250-20)live_(.5)local real=M.friends M.friends=function()return true end M.ask(me,mate.UserId)M.friends=real for _=1,10 do live_(.1)end report("CABIN178 as a guest",M.of[me]~=nil,N.on~=nil,N.on and N.on.m.id,N.near())assert(M.of[me]and N.on and N.on.m.id=="gulf"and K.flying.aboard)assert(N.near()~="pilot")shot("phone_guest")
mate:SetAttribute("Copter",nil)M.tick()for _=1,10 do live_(.1)end report("CABIN178 the jet is gone: stands at",math.floor(hrp.Position.X-X),math.floor(hrp.Position.Z),"anchored",hrp.Anchored)assert(not M.of[me]and not N.on and not K.flying and math.abs(hrp.Position.X-X-6560)<30 and not hrp.Anchored)
for i_=#guestTestPlayers,1,-1 do if guestTestPlayers[i_]==mate then table.remove(guestTestPlayers,i_)end end gch:Destroy()bag2:Destroy()pr.life.heli=nil S.show(me)_G.DUMP=table.concat(pics,"\n")report("CABIN178 PASS")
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
-- 1798807554
