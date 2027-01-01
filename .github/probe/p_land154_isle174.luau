local PART={land154=true,isle174=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("51[4Voa/:.Fv&tXA'86JwKxH=>%-.WV[*?sh3x?C^nH?.Y{2a:)G c2;4y*17SYhMvduH_c|@'6trQ1FEnCDmr]#V<	%ZU-L=dWd8h&{U,eM%o;VNb(hcaiG,k?JHJV&k15^/B0FQh.@Ti(K]3}yJY-_C&QKZgSRd1[XLzN$kl068j?Nj77:uLUXvEe35Rb)PS	[oPqcF$GCI~*=nZz$j-TM0x$%d/q,rIbpHINIWC_	ULbO{8$4t2 D*M|Ir^vR-lJJV.q14m,Jn)Bq1@%uB5Z?<j?_O78pFN,ef]zz8-w9Fahst|A#non$O o*+-b>=6qVS/hZ QO*NI<o0if}F+P 2xd%7NmS&/06A1&;>]JQ{u4hj*ZS.>;xL@g!u`8O'7yM5;_*p?#ku[s`0;ro3?YY	:?]QBW^j~z|@'cwS'd%Q@}^94P5#dB67(>-9uS1{_or+doy7KT;!V?-PCBdM><yK40h#L4`s<R8 8hUlKepNV^L&C	+hyIS^(4U) q)Q=nj[3(J[MN9_QDL_]|;mwLqK[-vVPTS9b!w:l8b6+K4gM+8vxBCX=$i)9LHS(3=Z.&qm gDl _e#	01W20ftxM	FQ3v>J[)]W!)v@Y2r (XUAqc|)0=I+g}(U.&Ab^~-BC9?c<r5}wpJ^43<8yj*-mxD=a+$dSS?  Q[,h HBct8m9c}@~<~+A&6f.&Y2*`Fa5eMR{5+JR(02$Vc!MOXO1A1&k_}0-%j`i:,e9.'eXJ8>X``Dx>8KENg?ZygICm*JLxQa8;y=9lec|hJ)jJ&KOoUN6.O=r8#;&JT1su# sp5?S8	@Bj*}r,1Ju	@D`jSl:gQ|1i,>[ GDXCszJIi;4W4ALzIyS%;%<4)5]L)/7E(-c!)AK;#tHS=xxM+0^Z!b]yge?Y0:AR'yXOx1;<Z+`*JnMVT@w>bAcEi!6L!RouIZj[UA@-pm#1?D{Y%B{5#V6w>%(Lte?h<wReacqDWUsn&*e+PLH/l77CUS/cuc^9[h4 Y{>KFp1?vAL0j, yD>C^r>2V5hHZ=5F	?3;AJM~AS3*rRS5'C2~5hcOcN4zIx!eg67xkj+%^~(#b*)W$ F<G9kU,<)|PIa^E@m)S$Tct_gGnG-uU}[3P|MOw+`_ZcZ	b*Hgz}C+LtNBc'upI3'dev)pTvmOd;[&	PisB=4Y/%wsr-A>>Je_TF	`+SYR:eYCT<J*O?g$`!ym|gM!':-$Y# L7G.3(Y={cHG8ty8E*4'mwra	nl8MlT{x0&J4oE6}wHcIQfT>Z	'fcTI_	l6|t	2c::=(X#:_??,d(at$Fk2[xrfu;m9x:7{h%3{LdE=K-YyhcV5btHmey0A8eXwX'1AA~v9NqvQ5ZK5bck2CZJy*.jJ4a[7#x2KA$-CU}%']ia92*OV7e.s]s5q@ !?{!?WFG3PCgI(<a6Ko~Gk 7VVE-AJJn4@2W}}Sv%HA1{2y!IksLD:Kk_.OGuU//`!)nPO7rIrAN^;{AV/<r&|0{tVv,f$674:>Tc}	t_U)sx=O8@L*wE %[nuS-j%C=/`&>192:};<0I&J(	62nors+6{4'm7|Nm#&@v{P|zWOumML98{byU-	<$>1J!ED-kB?*(}$%65qEgX*-wo>R<W6c}A_jzYYbpM)tz53r<2x!wKVS1Hv^hZOMP2!<w(9	STQXZ|uK?nWXtD#.Io[&2mLNr^-=S.B!,amsI@!5PD Qh*B:nx	a@X8SH7S32O<d!4-%b3eHJ%efk;i^K$tfTKn-(9S9,8>RG.O(J~Wl0yDKNhC>O.fwJOQR<H=xPP>$W!Oy3<j@Ze6oCy|Q-9:):-SkCt22<oYFoMdnSWA>(a:OA61qJ9Hc<m-J4kZWn	[|v(KF,h5R-mfSOW-+ML / lqi 	kV]n>/hZziOe^`	~ms^dwu?pMAX0QF{ 7`'DMeW	:XMB5uhpSac<srS;Bbc;B_*w}`_;4Sk}Ubkk}g];n$K$ydbk	m#w8<KZ F!$LXya1i%ntT-	 -WPS/6<2QBK^89IQQ6d'7GH	F{%8o5M)HU*Gd%|_E^s7;BK|IS:NP5jQ[0qCr@q-)/m8 Y$Hu;5rTwP]fG0%O028]CCXh)Q$c$<ZSi_)-!#A+;cr6H_:!AT:^kXd#tlU'O)SlfbP%;#%s6 VHWon*Yt#l'>-VT5JyQ3;]TB::LXTNck[Gn9|(.!hV@JSA!QnB:/8^8OEkG27Vbb 2|m?87Eb|t2l+6.!><Jou>FQ	qr+'<`@ DlLzuPJbWmidO-ns'a|~JY9K`Xk9m&Mt;at^i%HsRFwrC.O>>z*$adJ|}=K*e98fZ>v@e3W9EIIXK{|7X,CcJ;H;Qdn[LW!g&+3P}0M=GXeI;rZ|Ecxhw9>0F#*R&A-:2?ZF;@32PNlVs&mzM#Ow:zf_=Q,o	XU%# vi(4!;@{g)2LVW^%Q1xcLfAWP=sTmPW)V!>?2-@TA)%;;CR{!{s)0]<d);o$NQ8pA0GEQL uqg[j2&`@hc>4:7L=-Yl3$`.e^q:<S{Qd'RgjGS};]X+/	|	V|Np=$i7?wQ@S~D~O9BM|/)DfC!|'^+QqY^]:V#HS	8H*.,C;G*PKE1L7PLDd@l)Tx9cGV>#p@+9M}_(ek[(67sK#Xj(-U=f.<)@`j6W1nDW-[K4N0xH2Kt&y,^rf#,j	r/IL}:U0RhxL{+Lz	xL.[C#U_$^iEXP~bN#2&8D50Vk.~sM,B,dGM9!GO.Q7:+n<Fpl`@Jfp|~CuY|!7v4-/rZ,|3)>Kv)W9u8@*DTEzJFsd1UQ)YO'z~i|= 0:e^*GJ-Hd'e+Ly!4=5G.whmdTO[HT(&sn2]6J{KO+eZ3P]5{LrhP+.]I!_T r.	.z^vkV%m&5	Z'EG'2_5R| jad;Z}8<(#7CONtOj10|]v`Y('/ZyVS{	<c-tn-5/A+ho~u,@'P2ON3<?ari=D}o+Z9N!VU8DDS	wj.bT-400U|z@;gW`7(>,	jK9	E#l}( DQ[	Fs0Ws7>FyWF!y&YOfn!1'urN0Nqh-v'*&F<C2RE'@Xb^ hd,q.wJD#9*.WFqvsyX3K!P]^g,{B97VJ%FFS^@4Q.TUp7Fg%'	p($HopG3MHqluU?05`tT}7IIN6a'8H+Z7tmr^EAhVqCi8M%R<q~'V*~&h1/%|2b:MGexB76)+XnswV?bx#[URbK#hQYnM|!}!/H	?HBr++6AfC+(-P,HKuf@T]68['{:PwR(GRX)7S>;J8o/}8F%@ze	u!(yM[M{SVi*F%'<FMMP?_cHb&;jc>VE#gbZPTm&i5	ok)8MV3/k(dbfs$A^3Ry{3FQcE TAdpsJRJ)kvp2U^.rrr[.T?IS1S*M>uIp<ngxF]l#5$^(|ak!*t>bwTLx}J1l<M-=y~3Nq8@Ws7/rUA.vC0M!;(3IiYCNdt>nNIkk#d $%pnNHB|(DZs*6pakB2F+_IJa[XYH*XD@-.%xCs!T1`JMYNqarNeYzguv9U!3EDIW{yxs?CBd^yJ?2YH}xx98r_HbS2+tLBXkIXK&o[fQw6`	@	@oF#zk%yF;iq*6PtkFm&S-27Rn	&Y.OGHS3pB>g->	Jm2#KNhRy` )G-^V5!(b]8IL|2{4$:a2=((Y^O+3J3}zd>LsM~P(XKoo)^LbisuU20@sALB,#7L~8f))QD_|018^U5ng0,1C|(oE]YjxQ#4-sY.	ISGX44YK,c(`:]py56RM%CY]Ce0^(B6+9(~OnD+'A<uUM-gx7.k__>z3p6}3;Jp>s&6OYbaJ84W7hC_	5eD6=[y	5pH[`v$	?$#;x]X^e&(h^/_aASJsMLEh^GGx9fLu$i:UAT+QYC 7)RK7iT*ef:q#q1AL3t%?re#m|fP?:9`H/2AcDqOk_O[GS}0	d/.5n=@y*7Ut-#RDkPS@lK[.ydlH-!T9kXH9X:&FuGdYM'#`kQL=S@y1vV1_ 7a+E}qP>=0->cCuOs.TL@$ }PTy$u3>J)B;Feyd|d:U~jIr65;.9$F-vhpHGuG1~$^Kh]->6D+z1np^u@,[_d+?V[K*{#+&RIi$C+1! ou#0}c+>+~`(l1-Dp(*D[{qDp?aB>I@<,8=j#.Y1oC&'6E.Uu Ay	?Cg>*}![gTJO[?D<pHRQ'`tbZj9e]_!]S	e2%0dNY~ZmE[0ivAW^g!	JQEEn76YnI;N2e*Hi9MM>63vlj7[^kW4tP'VP|Q5<S$FQ0R'S!< h>6a	[y78NmI2~Qt@Go*Qf>rSpxKADV^[GQAKjT!XI&7|un3LwqO|E/KnI7b/-GlpRZXz-@Y2PV`no/h+RcVocV&a]w60}eZ[jqgQO*oh?#PY}lSP==0AV8-H8yx1AgOH#ySV}! Gl8h'ZVl'NE';EEg^EkQcw V8%7CyJe;i71Di<)L(uSG])]lDhyKl`o_GkPzK._GmuzyEiS]KhzWPDp<HbElyV`BT2~KT!,|J|nw=phJ)kfPYR B.*)jBE%Heb(7bymTPB-1Dr{IP0[x@9V3Ez*0;A~<8@-B z78a|@[G,`V10KTg4eYjS`X.X<+>fJe%hm0/?[&%G_6+,$fl*m2S-6r(J]bWR7jZG>mihMAMj'^>v=kE<LG<GHNY0zTwkk/8jT5BD$)bzF _N*?%pE{g*kG`0Z)]w#wSWS.kbEeMWO'@02)+G$+EqBS`B{EcVi8jzdX$j+H(zaX !WJMeA&|TdV&&z4jyYIVg%T^fhtjlW+9dE.T>PF$`_(9VOb!z=GYJ2x{B6p 	eue>5T-m~+.MSxH<cOi]+L.s(@,BSFwAP9~ZrV%GSO9a_lFNM8-@8v?vyQ]JmFO}{!n9,;Mg(?O,x4BL0	u:vrbPyVnv)k K=b;W$aVs;4I:m33BKy9sO0,:`soM2A=8d_	*k*shKG$T7g	VdD(cj@_zP%3S!=0[P!@E:.#EPG/]=6i(Zb'ue0_y*$Lxetsxy	2XPHI=:eRL.z%. 8g@=0.~OJN]TG2 =Z-#{y>hD=yNeg-cLG[G6MbA6~VZ(;rDOy@b@!Sy*y05uTt|XgESW['g))lD7ETf<_:W)/1rd(6M5'An:MT1hs8q/]F&Nz2`gQ/bOp|1O;eH^8eA,M<x]H10+7m-Ce	'x,Z'&$e'czVkk70AVn)t2E)t}	1{	2mQe%+4a`6P8	1C	GM1N`OzKb45]L>9:47Q!X	tq:?{|LFX0wW(D`Ow1phv.Ujeg'i{YO/N!h`.Dnh7HMIY6DF:51g1vcUmb?[c=k*dRU1$`BtA[iQqj*Ab,F[zamJR~)('0e1Wx@9?	BRDv5sYaS	RdRIMvPC=Kk&[;/H24U!)'1`E_WE(qC#s0IT*XK''q;yPh<Lka8D(i&Avvj^`Hf(r?mp~+'/q.`$P$TL&5?J0i	xG&UW)z6bF^E%F*B{~snkA3!-{19)X]Ehrv%}!3_n?8ZB /5RN}zN7G_MwDB60F)	8-aWd_DxO%B{_lU	-TktY{/o.hQ-a9HW)29$Yz%VY8ED4 W06;x%L3,WV%td$Q3MX+h:.AJXAh4_&(sU[w P'E[`J)h^zX1>?ESBDO6?lQ!m6s)ErQOY-<Ev:&	eOTZ46!hlWVOkg?19@)Z};.f<	31q?P;8he0dYQA[gy	&7#5	>M=.B2TI|$%L4s'8,[ZnXwb@jH&Xr#lTO_/F8	&%k2Y@/ujd0A=#/^R>,)	gk#r	M7iQ<gv5qY{EO!DL~T-gKl3>r|dZ?cZi[	T%4xeQDOp@?Cd#&cCP2f.W*gf@J`Zq*A1REuN]@i{GEL?ZXaFBt~hAXzPN4 z**Vf4GqzXmk%WZj48LQM!!5v:9=`:c! U*PGLN10a_njOGZB`Zvm0B|7Rs_h^4b893P3m	No,qdJX&<9s	/fdcOJ1JOZE<ilx,0IuZeF[ (aXHSUG[_M;fxL`#ZSkM03v)DLlno$mei+p,N04/M4JI9c~9Jz6 x<K0P3,);&u4E6P<6VHPsV	V]E'l#I&`9y/*iXh{s'*0H}0BRfG($jV':=OMK=?]PhJ7D Yw&LLs*W;5/@0Vdmh58@'(6(!])c$f2ARVpBZG6GP2Gn-Pg>`B27`'OwP^YS=$5[?!vO?B+=QcN	wW$w3?VD,u~@A*w|E^#-kTKi|0`e#`hf^XhxC[4|NNvUV-1jGu1rKh.79g<a9-[=a:{?zEZ=f_HbUJQj%#ojWqwZh@T;{O$`g$&bb	FmqNV]mw|jNC'MdMGGP:c_LA@'dc8Nk		{<Jk@`*pNbCYwpt&N&F'y9x.C@-0@q_`/H{iX=3)..BZDyv{JM!9)&)85[!6Q!c&_`I%'0	,jAvy4bZ[J	*#R{0c`c;M.+	*rW<[6S5 X@uve3-)}>E]?)2)RBd[h=PL3V;&9qN:tLy(;?!	4u-qhf:/|n0=@&l-TIBv/4+aOab(,XTKR!l/LvNbiD:~]8yx`h$=+<,:~9n;<_4T/,	/aMV2ri?YR(9wy5#CHqebu*Cr1v^=k:>n!hb~gv`OZ#9)ZtZQQ,s_<W6;D)D(2{#1u@XVLG*5tm%d#NP1&iQ4}a),E9eMm{yaa,;@ H%'NRyK/#5{yDF<`sQV0%GdX}0?<gZSV<G+-h^F{?7%_5q*5Y1XdcAk	6.^v`A=[m_-t$a/pJQN+`/c.Ic<E8L0(MB_Wh5.#9Jhq.4m_qYZK ZY{Ok7D^byLob	>77nYD ZXEBV>8mk1n>3HAX--.7hH-&>G,?VUW'UY(dk[aE]$TN@p6FFH6;Rr6]EK^_bSd?fB/DN-3x[g}(5NDk8z89%	~7#xb-@	9O51_ug_m*,5.($1Q`R.m,Ta*(9rHi&~U`-&]D(6<-_?)?nP,K/C+Y!~4H6veQj'+[U(?K,f-^:fN_&gJzgex z!W%V-LZ9MzLyM @b9QfqYtn:;;F'U8'Hw;<dS,$z<$fUF!s4Kqk3 &=Is~]*H`%:9iDiJ&?QUP.8Z v<`{W4RN1;7rDB7[:p.7M/.(/ve	%f)bB$z[p%<H-Q	4Lha7-a&*=E)_QAXYA%;X2xo*A9/$]	9e_V9l30gBGFP2iJ!_![|e4Ah84Aqy/ @=P)y(DJ+&{gGM&S7a.e 4K#_Fc4/Y7VT@<X1-pIou)>Iar(y;xRLJ5({CsV`A=M&`[xSIlO1]'~/EX	C}VB,jJMT`=/y!6<8[J7@~(]PQj7ma&t6g(Rn:f8o?14vVtT)9(_plPth!Gy]&4Sp5HB}Ty,	3at,LlXll|M['n/Dw/s;Jh0UE8#x<8lv(&!u}L<~SE6V]/nm3Ba9@RJ7f]&3|@XYF}i<QwS'.A8<<!ux&.l3rDE`&Q-7:HnN4rd/JD%hcbS|du(C@{P-m0*)IR&H~=qDr%~ek[QN2N]3U$e&Q>9^zV:$F_v6zW7n*:1[.$E&I5Pf`^5Khq9>JZJ+@ng{iVy(yfI$Kv6kK/[&=:!YW;U=~	c,7jw]] ('%6gh?PDX-%zBqR{I+ldF4NsZ0r>YW6d^U7^+aD48.s=6g~T]8&X?I6&#26j,KX^&#}.hd{=$j-DLIK_mNEnyshn(]%abG{i.}J%1AXvMC?vykAGYyK-wCS#fs`'YZ.^GlON.8fyh}WEszvtlm$`RKL{EqG_D<*l8E.Xrx6TolCvddthUN#jTv=GzD*ifMuxuIOb;S=`}_v+s1ex8Bvs<M(CbMp0O@sPLW^ IZ7Y3[,)<)oHirz[~a=%u0Hc8ww^A+b8Ap#c:d8c^;7WJ+(Jn41wE9s#OQ8?rd<Sb<#|8RWPo<%{f:mIJ.uV&dFW9=|`ZQP&L&}/ltIFL)pf!GEL7a)%P4P}&H^*2RQ<wS(4?k=`@xq )G-@:$KYM{4H`A?A_o1LN#v*6AcSNBN	94FC1#nC	6	):3NmBAB142SR5mD6D_B1},YmPhY&};F9[T/W2=#uV*.sF%+pQ?evkif7l~u;Fw6$	9]=J	#3qLlN$aNM9+reoe;,gB,VZP>SJ,b>1u}Sb%Oe36(xsr=:Nxi,has`8%El	_d-|p037;7]uVK&2(Wpx <e1as<0Ps3.k3E0jS*vTx=M/4-AY'%'gx-@xT%]q~lJ0@(AwGaV89#ogfYKYY|%%I9YtjJw:Zw>r{0>NU49 CcL'ti? vg#X8!-J*@W	A#N[OuIt(Bo{ZLr'Nn&7eAneJ'nk]}W=&8q8<YJL_~8JFN=wZwC?N}e_H@IDHzI|bCl3Oc;o&G7k|e7U JG5Tw,--Zz)KgnkTJ!W	izN5+V/G*V9TSeB6H37}IbaykeH6P`&,N*+<4pwWBGIS.H|DRH$E);5#%+T'nN8T@I=:-d	,!?h.G+6(u]&Zw27rID(#Y|CVYHT:q81%0R:&0/nc`cTJz<8h7; ctZ M2L*?W1=>n>uGLtjIhdOE&!lW]~C <)LU/kR-/|8B$ GBz	KrTEX3$X;z!f6$%z/F<gKO5@Lqu#Kr)=hr%AAqZ.m~'IF^r6;LKCu+>9#bVhL`|bIV{r}|#  4=*BE:j|iVDY`h{bDFUJ*EI0c*.y069^pDjP$r-VZ=b9W4(gcvwDU%F7+F*b->g(@P`T184#2.tD=GC6Yl){bs1_Md=MlF(d3;XAnqB4678<E7L[4ETGV>}:%p=]HN_,- t+tQth5(VQK}g,N<)Mq	Q [<:e0v9unPz)_)z7P/X]vt1?P}szhcsGm+:D;.a.79`vkSX#au(ZK$Gx9pXm0 b}@;ad}5Hkxfb74v7_9Y|`f+CGF>QT`zv(@5E=$LX!vD7.9QOF,=B85t9@F6(qK138TjRe&49r8waPL=z)3%u??9EN|yGBIATN^zA*b{0P6IN%IKFb+eI,0O'^)3	)KG$s)GK'%?%X{7te[e|]-R]-C-Z~dSZ5Pa1P?R+wK8G<`Wyyj(*[+x/Rk3*)O qn1e@nF^IR_}<*Hl|Tg?e7/UBpS,I@9o}f'{	^*]5@`y[t({Ttv~Xx` $~jdEgILxsrSwmh^CGzsbnyG'H:0qPYnX>'C/='Dp49ZLc@?u8S4p~dox!]H16RybEV_+AB{}b.,<ColD@U[[=;j}4h(&D(0P@wq}Kca?.;34WM4A[}%CR`!2NxG2_h{t=	/=CSF#s2,8+(UR|C*#u!@).nDBvde0cmwJ>l>FFn$%HlA(7;}8jN).^|'+1DEG'KUYlT<,d`P|~%)/zBp|vLNMbd+H]lW~<BcDp7Y,9`OySzOYseH8O:	p_!Q4ALn_d%Z+<zh_M#|82B]:7?HH<DhzD`2<.N%Gw:agkc2pY%<}NAJV=4XOLR	9cmdp(|ND]>lXK3w#[z]$Qt'DQ%}fjoG51f @l-it&YYTx%f5@)f--)d|G_1!J/Y|:@Wsg3yEO&aNH_VO5IzCf+U3ZVfJSQhuS4a>	w2O~N5yPvI -_:A~HE~7L{0z&G=q hp^4L!TO1iwNQ-s}NdB0WNmDiO/~,4}l%[:xx*_ao!gR#(J6g7[:{$G`w_%	7%IG3}I.lTDG$&0K02~cGTQ#:(Y:&	x<9@w )6@Yk>/!Oya'Sw:RGK	HR^[[Fgy'+R+su+O56e6K*8T!FWQWHW_de_3{;!I,E<[h$?}YliX6`bxvc_$#4Q};E8#AA%DqRK}I86cbC'	+rj8{~V')Tt*0k:1OT79iJ	u@C}!Y0o+;wLg_xUZZ~P;_Pw6Vz$)>'xE8N|<	bfGII?9:wZbM#c9	~l06W&%.bD3D!%q({COh2Z4#L@z8o 	A	/~($RQ$VCf' Tb+)={Yn(S|-DJs`H#f2Lxa9dC,cQ58K9*<Cz;Vz?>Pi>ww<VQ*M!:c+,HFA&?'/	0#BiRK&:KQ8]EdFK'Wh3,Kv9?jtHJRMfp8>D8X%{7@,HWPHy6</?C+98@)MtB<$	ZSB-)Ip!UqO!QPl1'2d&iLkP)42jl 5J*kw/+%O@s!h,H	i}:~+j.NXJ1_)3a>M0k|/+()?//Zo<gU=9O1RR	W(NmTO:1smj,wPY>h+J|*^Lu4-%^?lcVk&5nn?C*o!FV^>=H)nZwzI{f7e!}x9S@*-(T)J@,2%Yrz9 6$fc?CU~)216	:A+1=Q@vjB{Qw@:eeuB_1r-U/|!0owXx+2x8;+Dsz2*.etLRhC<o@<BQJIX4@@7k&CK_o&0I)HJ]t'|K1	jQ'*W4/d;GIm}]PS'ZmPQAilj=	yV*U>p;MH8*MZ~b,	'8gMJ*w)yJC>8]^WN4X?Oj}-HZc.ALuycuzM<XK-`+%Q/=G <v X('dcxwZuM6UK	gCmCC%R2J-]*N!3hm8H%]jq#$?5'~H[YxGa(:	NT?.KFM@wb}snIO<sQT.}NUDW%No0=VD>9llHGQ17{[L`L*-zSE~n$9,,wb>HthVz=B+K	^!,d>}4Q@R4-eGK<'EL[}J[q&Q6/59':!,-DJp1J/2g=0;{GXW8}=5ycK	bMN'ky8<tT:_{JgK|Ih_^.I-03v]p' Pp[Emdp:wO?LTv|)9Q:Y#XnOmF:/yu~!$4T9(QS^Pa{=:i@'s6p<L&K8l9bTNJ$=GBpy6N6+{^GiLXARv43av${eJZw#yn}i.;}KZ![+c*|FB.Y40|a'l``^Dp$v&75$~|zH]PF?BReFRs'-R2+VT$Yp3LV]Sd3$3M|*:WNljbeFG)x_)(^aH_GY#:HTb6'P6^=JkWckT/T6)G1Go5[Ne 2J]x85DUOaRfd/!ad~=(gy>T%%70qU80ooZkFAdSn*4N-OS!{>/*WG0m}'gr+*I 9VZ`YMOw.K2L&*C6UM<o? A)~[<K%DD(T1X]CxTm;[sZ%Uc+IBNiI7Sa'ka!]_[8XcxW92B	^i7DMW2~j7aw_S;7*1Tti5d'Cc#)wp|sSiB/h	=@]z6u8MExJ6hi,C]&>N)^U0LL2Ihc+|68VM/FBg~JLxX?ri#MTXUgDEf$TTpXEiB-v	}C5:qd/+TCOPV9-^g>9i,4.gu	0Fe$~|	jK|byc+)lqH6dG*t53q<<&k&A8eV$.|,QXu$PU1<P*U1ki.FVG7F=[8nA(>jo4ld:'E}0$I'TKH%*@'`]N#aI|QEQEU`9_5v6'ca~[(EqUN?07P5~kiQ,f6CDP{*{]9n`$xQ*FM?`_1*R6'4c!~JI1;HZ,&.:OQ9LK`eL:C,]aSKTvD9s&7Vqn.Ma%5VCPN6(X-apd`*iYE;U~.C 'BOvF:^B#v?-rG=ka[3M00	,0n&[x}W;z?iLA`M?UB*1x0s#2BH^D?_Z.7)&r!>2B[VC:_k!AU[RWzYu;?n** GkW1l|W$q(u`(12}3>r3R$f =7`2[l0KM]kM4j%i,maOkAUXrfcfft@D'SUV:4+4MTTya1O_:$dEzfr9+-CL4-%&C g.${RT7boBcgcR)m99)6F&!	r+CO,Ip7/ybW&RQ1jO:8>)#nz-(8#7h}QdJU#AdT.41*d`ln}UN$$tv9)<eFNDx!)A|%vMB(S&rE?jhtb5Mn}|T?=Pg`V#<]_/t4yfTJ]ZHK|3!.7,jDM*8NP^+}udpS4Xb@$KU7GL>EYz;{!'XI75OI6!]N 5-z~?IXh/)k~,QS`+by;,/mlGv{OB!-_t?&^<W'jQS)+P)yiTMtDY4`+ECMm k.^>	sbr7~ORqJ@`*b5/uy2|Hq$D;CE#+kwZ0N%:8uF{LpKupu'b0,p	L;i`PgyP59+z3+7E1Ve	W	bJBJD9m=@hM=[OaZjJ;c{O @Q.QC%l!H{~!-5|IxZj-&Lc>_b,.Lh|Xs 6vMsLKA^nQg2EAqUV,l/upp		oS57S-	}d.qK`S	0?`rq6mQ2WD_V:$XmoLALWK>k p1dm >F67oF!i,H,AXbb8cCgok..I7`buo$3*_LUu=t)r-iqE]p/MKE`uRP*_OLlGuK~<,'.7s!Qd3g_ FAW!R&E9WiZ*{,|dp-_E7^^rOO@IPH*=5bLiOfc#]6_>mW%gDBy*TX:SykDE5gW6+Mf]hY,?{ASW('%i87Ew]WbZ)nWkw4k!I%	9Y<P[^/aMVWc+cjTp1,krwIAt 9Ku5&50~[SQPB$;?`K[g+'YG{TH?z29	tY%D=<KF$R@GC%}MOQX@b) 6Aa&ZUAO@vkUf'Eg7]*WsGO7h83%-:Fc>Wsrk(=Y	wEYMCOfm<dg(~c`!nB*(?  =-P:XBs+wyzy'_/d3;]7U:s&4EIA>vNhCaIp>~7)CqHEHNM=BZJZ~%v`wv!.@U`J%fak4AaI+3S	u|xqZ]eqjk7HBbr5b#tsZ/eDAm`z<Ow|$zLQNgtL3BzpZfF#w$/	6p0	i1Q5P*e&L<6zR]j(x[D%%QI$,S[/=A_H(nz<^{`^Jg#IL&N*oK1:MY6b+V?6:cGi8?	]/rhP&T1!jvPmZH<V^q)H/9L8e<C1XS$4CbcPu`o][:Q_TF$$0(Lm=hP	J8L*`bmPcOmBgrxy-h:*;e,(3jiIz't+s$JIlmLtI	dN0tR<JOK0,z2e:WiJIq<'fG(:qH.^0q;D_JT%U$gwQ('U:((dq_P0Y 3Ni8V)c+K}}aRo%zI^7ni= m?3#L>uQ>BKG/]s29NSpSmRUQw+]C]Yu#1Td((2~	KE(`XHf2$w*T%hrT$7Cx'&c<h=EdB 5:.F&dEqff$mALyD'$aY}^R8:5O5 u(%XcC{%5PPJu=#mRc	EyI_m(U3_>oMk}Ix7X($N;Y3:j3c8YCe$>0<iWO{P-T7g895-M E[<!g1-rGS>GK}>aUC}QOgiav8nrn15&U&A$}A?1uP9:^0@f_J}#A!G+0_g`aj(Inn;vv+^*]B&f0JXp-J3gi}&@:</PCA{$bH;)TOu$Y1Q~(JR>_o7|8h?(p2Ar	Jbr`i;{UWZnxQlNb,9:#=DkeKW*ArcL#R:<`K7zS@dW@W c`kYii+/>%K8OTn`^ZQk!`&{qRQ@GOpm;ZpzDtF^f}:4*rU4[;yN{6RLzEhwa|d~1d?JA'B[Ln=ZN`:Xf)s=ST^h[6H2EE$x7<3GTUUQQMN?2OMyOav28{$rPDM4$ZsNooaQ`YpB*!:4rMVMAO:N?a^=m.,X7Mg%$rMIw@H[6`(LRq%St#=|6.<X==o)UBGO3>:CB5aa,|;	@@O_lwnQE!gMIH{^0aLfk+l_{R,&,_q$ 7VbqQ(2sFu._T5B: *{%5ht]N2}.xz{U'0<d*AOUt06-zZor5+ZH+Z7Q!c&^.@H	'eH]eaeE]/ew[7RP7uS+Zcom[oVmS?Zzm`6dqiM!F7~_^Th[,AV3or) K7o*BknTAT<Z|JL,	4I!IsN=*nM`3ikSS$@`ej/t0~0=+1M{9`PRqtF.,-=j_YR0 6-M2.yOS:ki<LCMt{wSBT;2Qu{a&FyzD$:?tI'PNn&iIg+4LU4%0ZGsB[XJ+|4^fIPZF!h;C<2tdyg8oSCN.'	J=le@,S!E;+f~xw[9P&=tZ<!1/sbvYk:K7Tof+`!^U9*TP9yEC-KPvDQVXKB*	'R$,X)b4PYR?,p/ -l~7{`!;LG3!D+V_fRrx2IGPsG.[^0lKXWa78gfH]2GI6/%.l=6[$#INkCA<O>,dq&hPTntub6~qbenqdkJc`dd([bb|:F0A)!`.*`~JSM_uxDZLQy'!lPDDZc:W	<B~fv1.$]S@h&s2v18)EG-aY7m5P<l$}m/HFDN-,*{{{	Y>c,-/C|0rv d}41(oO0R>0DOqi{MVVck4ADHsXI+FY8Y-b{2eo|-g!mE{$9F{]O9f8]BLk[b6FK`_duN50gnpe<eWRmpI9<%zf(F#0 14[21rEe35	)sGI*Ae`,w@#T?>ss'sz<T&[.Ew}_]P4$+&a1FP#dNP%z@iBF~W)^?jx9=bMNh.-w/Eu@{:F]vsknZVpQhLx/025p.Q5iXLoO/)-Qt!~W(X^n{RA'rc7=G{3%UO+!jITA#au9u%J[%xP*f. [bcM[j|LE_T3HO&(B3]J*-(age`^*aYAX~kT(O6),u] >pl@a0E%|$DMc]{D?JqL)omL&7Pd}<be[jvCW))^'E }j/EM1s=|8[tbJ@=6a,2WO0M:Qkg@UeLcBwu^BK	H4MJ(W1Eo4+x7$jx.WVP4Fonl/n@S+uO*	'c<D>Zqr&cRa!Y*iFlkwF`7dJtJ-$>-N2(HqB5IifY6XA$$v7rfJBEx<7UY=;p/AJ?8;Av6;x(NmI4=Xa5F_y3_)BWB)T8B89Obj-	9#X<</A5 H&h4=@,F#IwU]/DNfK*E|u^Y#L0k#xYZPiN3Ek^ZTVtqPUKUQ^r%M{AP'me*9l_$Ps)3x[<3b'<{j[iMitDI5WZrTHHF({DMHNYSsn8RF%DVQn+2;3.]0/70Ug%<19~ajxdZ1K:hN<+uY~tsWc>O(t;R&}SNY0A%$Z'^l7ARraMjPUU[h(oFJC+`k=}!^`d$M1iD:*sgBE7M48Jgd6d	&{%4'DPLOf+ZVT}`8.>`%ATTu#>#4Nc6	=33yIxxr=C*yyx/Lpgz'{](gQ}J2}>p|#FT*B#REkNqD*eDR$=XPy8$>_WVLq	VNdLF%sARonx*]b)*H;C3]{fBf6/n0#NC5c*65i >85HmGRD/p<S13x39?(_v0d[/3.auS}tCGW;|mbzBMccT`qi,DwQ)YjU@K10`j`0Wu~zY~h G*4#*~7^9#JRVDNT#*nWVg'${L#!)I4w^If{X2hwpFA!OL%OCnt`dW?:1nl+b1^+[UJ;JMuiT't#?xeSWP]]w*$DTj8#n2.#$>&J:98jf5?k?}SKDH5Kd2g)7i;9J.b`j?;%vLR;/b!TAN7W+^G]FQZQo,ZVc(`'~/<iw z-I|=O(*`HlA5|4Jj2#L>Z70fTYd:;D}$-B:AWS2Ow4_7!)h,bpbE5kDvf!7)]jA	8gr[oGF(/os8_:)28c/QcQu,;m!aeKuh_s'yBj>'211P0^:nNCPxm%)|QN5P#IH][{4|Qk9W#^!Qd`__mHwY6Y6Bi#<ZSbay$p> v|Qd5}PHzBi V+WgWnn$}<t-]Ddqz:-<nx4Zru_)V7XlR?N~F1'[|Xq!@7MWd9u8pz5[%l_,TtJv2?	P3dVY><9	U'8tiE?U_IT`HY*a9G.MvJSSZddtzVpwWe't,gP6Rp3b (z}4D?O;WC.8i~BPX~{C>h<R?6j	wJu<V[4LOSF7I/Q`Ma+c?i,k/lbR)Q`S|1_b{#y]c5,y`ww- N,?1)f3#9JTXLO{7Y%'),-	qR;Na:1ewy6iS-AI6$m>o=t*0v/Zt=N0$@On2I|S6$o*JLZz_*9&J#I@AaIWSTK)!@V(X`*H|)b-?b{hK'_QX;<nZ	&$^]sZfZHPJX&#w?OnluH2J%z O^Pnw!oAXGmk_5ndxS;B-bN!c<G<F<.)Kck!VVIRCk.D6;;)Jlp&|:`8$([ZJ_SCK3BAmN,aA$1BlSUE7f N/r6+Q0e%l:xJ9b)!_Ht5K+o}r^BA]HN%3&pc/V%1`XEe0RBG;mEtdHX6bQ{*;+n+L/7hQfAny;McQ#YCG>m}egTVvj%mPb^C8sw'Z;m+2X*~[O!ziXTXZ;X;S.Zfm';:&J+=Q!WJ2/,ZuvUM@c:~*ej3]$$y?C0+?Go`VC7j8q3O^RBJ%^bDHT&gf8b!lPm}l	yFB[<Or  /beG^!K?7v'KsLq% og^tMd9#	]GiZBF=$-lgrLFire]Tn=]SK(|:rpME#'g$~ZH[{x<nE&8qMp*#evhG`^%h9{,(`_K*9Z%%4mh}pK(#.RH@l(rW3	@W:&IJr@7X#'~<&0RbP~b{%%hM9JVx@_S]+9QAUGW1{N!>e}|GA^Yg?v6;&Nu,Uo!>q@tUDFNo%]pnXK/;y >_hvKS}ee;Jf`%#_<Jo${7dR,Ya&9<6M%$0HbPn7Ym_zdKiI-NeMsG`+Hp)d+r-lw7KVrc#nLBV|dh4 $#*]f;OSb'Lw:TQ|A:o**IJ/b}B=`kx&wQw.eGC[5Vz^sHN5X4IC9k>$3oM!Bd|A3uz&U3QY)jlV`!9_J{EV/u@(jF>5{B/#x&TD%7l71K[3Y_Vy+9Pm|Y@s=xbEsKdxFM`QVA=kS9X|OVmmjL<D'_;W$$l(^dY)XC*(>UVfB>&FS3X)WiYs&,N_z|Ts'1&rhYo~]8 }p<32:;jx|Hs.5 w5jAhZKbuitGTXMwZ'TyatDT3N_[4G2No'#8ZQCBwnKtbO-Ch^SO!Y)}%kM6n/@<I/BeEVmWHP-np53QC^=LoJ4'HH<r2uU[ 7Oa:wFhI(!3i/|4l_A-g?sWI3^|*%)?lQRG{lB)Vyg9$5fmYW(#o-F.E#$DHT?`[PiC6&.$hqKp]HZ$O.AI6V>=Q7*`6g,5l4>O#2X[B:3	S^hszj(46Id=ETQqjn[Iw=|Kfy,59eGp#<s%c[42OS)vcQ7T~YlS[1'	,_ZZP><uTNnG*G}3>W9Is^vLJh&>loYaW:eL	*e3G0F?4q7j2W&ucwS>RZ(fzb 7))Gf	 8{)utYve| hy8P_.BIaPQpdHZ>=FQ#XI!UZV*2Lxp8/jU=B._G 7$?R0r(9[q,	MB]FTC),,XCJS5KzraM-1~q+N	TgE JG-AgV,qQ6lKQSHO8'sc7}l=4F3c44oqIt2Yzw5zZ	gBX#35{8Jng/v &;cMYG8pKINyYI;Ou|}f;;<<#p'uxGOV}4-E$7>504i69TcY@abB	E/eg=$KYM/1AZ6]VYtf$#zkGg[uI]b>&PHVYcK!8*np'iZ{Olpq(7~5^)L/s>?(xm :Wu/U`J@*.[;I-^bn-~%^f(.';A)xYq<u^Vf$Ji;Qd</ji1ItM`2GAu.YP)YPGBoC-?]]5l5F =h;qz9-URH)jX|zXJ[nx4tO%_b^'JxF_yk-y*`32ftB}_z~A; )$PFH[U1SBmL suH.pd-5mq+XB^sI/_2kHw' )l]a?4uyqpEo:S,hE>}yYR)WhJ8='c:t_V<_)3RZ~GOiHB -Z4r7P54k{t;v%`IIbga%@ H@+)&-1U._t&N|phc@ Ri1uji/vrZ6DdE;P@+}6#)i&P`Y(O`p6J2c@/&X:<Q}m]-DUl5Xv$yD&. .lu`(Z8EM&n1I$	7d,dQdQJ[.m(fh~GV|#BmE(:s+:rjQ/0c^#qJX[SM|s>O-dMstz8au9.T7^FDL)j9k]0iR?tS9c	V=<N]tkQMr<}CR]h3 LWz`FF=JRx`Xkbr3?QB@*n+SXU9w9T#	hTw3ZPu?tP/`4x8u<BN;ORo$ZV!1c8X;DzlrGlpC[@G9U1>o>*rYIn8D{1xHIO(FGK.-i(>EOQcH'nphNcqB4{GGHlHV,Mi]M/a.Ys.;A.Qa1v)a.9-QX!VR`x0b87SM(@uFZ0ei.$Y|X=+	1;('4X91$@jB	F)4#(-X7V,@R5	?!o>7nAgrv?8hDK4DX`z01lVQ[%0n^?(1v6EH3 x2UUMb&LI~[}Y{$5_D$'=Yzj|;GTsnQ`RWE^KPN_6/^b9rjHjgGQdaMMRU^4;]y+S5x9H](Vc1+BO}f$-bXrSF|]k!ChB?P3$reMfCI&4nD!l`[C<]N qP) ]&Mf)s=R`1A*D[8M2Zx!!MZ5,q)O	O!9ebW3~u2zkW]bN:drwUSu^z1ogc'BJ[4ZY}%~-ws3*t-(J`6B%BM=Gni1J`&pw,WfE;m,&q=J]@pCX`u}jv1c{t&AwpG<Dv<v,D [:E4]5xu ?hAF)tT;'/iSaY$wOqrCG_h A`#@[Q<GI)}cuaOo?^,`.HdjYr	ffh.-u,iixS95O*f;Kr.DZa<6_&?-L@5vrMBKP_[%<IRSUu=W?}F+Xmv*LFF(?`uOtHNqNRF)U|HU0o3/<2Tnc_@P;D7r*nXg()wP</KTL&j&4|tRaGQM-t98tfc*mjbNq`w_=cozrj!*/[Y46|2|TwZ$4D5[ @w'oyjNC#1@&&A	2uzm}I&4NyDf=3E0FXOzja:(Uy>_/ gw~(l49vcIX?GZL;Qqif9L'YCEfl5[8bv)WJrK$~;m<}(IHGiK5daAS0FWO_P5|,YYQk?bs6pN<quJ=(#z8bS_(rlI0*$.`A1Z.O]!<'di|o6(LA=PF]{YS204|*)N,3Mf5i|XLV6#X^WF2MMZQ3~H=+dP-cG1#,*nHs6H)=:oo-CZ.3Rs$`I<~}]}0}JLeNHS]JP6Ta0KRdP5w;,Y}MUDBhE /fLyo8N'2}^dv~]$rc=~)'UHBMI331Z;`ai>()aewCQT):PH=	f]P	GsGcvK4Z7<Zj_ZP,y}^}HE.h&x3,?7e %m|=dWHYXp[	z6a%T$>SL@k|M8&{I<~avPM6ATc'a NaNf+>=>INSb~DoK4#U4wJlo7 },5?'	_|rwCN-uhXqgta%S+ GS3qqQ}Z09cafkwa[chPbeZA	!Sk4#2elW]+8-~zEM9JkpL`{,80Q&w&Z*bi^jG1-t^s_lq 	lZ2?K=c=k-Mz$m?,	&:pVqCE!X}=(<P2gq	RJOT*];HD1luRgoT[qh,*2|dT#X!W*<%b&R@:Ni/j^f6QED|KS*}pQ?I	L2ia+z(m[UiOOW}Yn-p!+p$9Or' J*j':b3VU-korq/_7FP19bfpeDDzD[3tj_$?(!sLRpyRgi80.UY]lfB:t=*)X;Kd'dp=sSD@*PB'3i2^0!LG:HTFF?vn'm~/bU/]Tt {o%nxN;zCw}Drvlg?&$]Z-|ZfF!-3O>x=W9wyoGf~m?,F^:hh'b%5K)|-(T1	Y$Zm$0VojR{4HtSm)&Ea%KKN@4eKAmet?TS!*OA/ZR$*	MZP0B%Qrr)	,?+KvAN1]@OTEt]@%i.Z1Cf3	`1gQ%-#{UlCY3)g)7o;.)9B]Av8(nJ$/m(C]xyliB`]]&S`mEbFM=+i?~]@ODF;woIFtC2F 2Rzj?e- *ZUkK>?YIsl-,o$b|Ih7YEU+xRb$Y@}L4p.#$Yht+,.DJ2>'(V<I.m[(Cp{]YULW3DrAN#wZ/%2>]>u2gY8h?L3o~<!q1@e5:v4/T4B^I:)]_G%tg2[&q3;`	O!Eb/V+N%'BQj&uHs%-38E,J0A?mmX#	4GPM}n;Z(0'Jo* (il`ME}JGWQk+(`@gC=	GC1e9|;	-o{e=*mp{kZc&U^S78@W,JBJDi4>nNPZDJ}E;uC]v>M5j^tr%%~TMHd-d3FVtf,Eo_L9SFF:!T6V5H*9ZYBCuA	&>?E)fQIl4nN^!8JX+WbRDaE)-_S@}A1</^P=]|hMW6/+v)FrJv:KJU5@v&Lo6t^>=]#(Wodgt BEg)vT]m1?UJ:c4KHNMZ~W,84q245~8D_-v$vAWYfe]W(IoOVu.UUk^YLT 'gySxj?_[[*dK46QYB8r2;[&2je}?XTfb;cGHvx	*JcZSTT 0egJS|Ik-%<u4rzr w&orN>I=h~fA-t{cF>P#&4CUKM3+;	|_.W0!90MZs{R2)?q=%(=3*Lkg_cA>}.0cQxr3OnZ4!NO[q=E|d|' rEg3P*,EM	7sfUdxp{^W#?Yfd`{Kw<})2^brbSx%bx:_{UYw^E4TmhJz3A319cEg~RczyRYv@iKsGfHeCaBKdq}_kEd1w7C?aK9iyI;|X[s)&/OTInO1:X&'B(b&s9#5!:}~p=C!F>.hoXk$,` i9&z%n+Jtr(9E_,W{][9+}*(2;P`!#9B=$hZ%EItc;0]f#i6>5(]GX2 :X~^s{EZPWFhM08hHZ4*/:5tuU3Z5~DaQ[%]UCJ*GJ(R5X!YEXhPINN6uUB#+>(2(5$l+D+C4i..n[I]~&+FlQ	Fr]IHnqjPzB14O^7i6c6!.yI6A4W;?s[B.D1} sph<,|$8l	9;a0Pp<$pW=_jq;,c=MC*EgV+zE1lG0!+O3d|:)~6d0BN$}4J0gD[LeRA@W4N#7~i.Pc:b^}xerEvF8Z+	Q)cPda{~1FnjO(*g5RfpE-N^*v>$vPFe~/tfT-|O}+5@Yz@A	j9Gbuvz<jKmDrr/M~YOS%_<1VIz*iW7>ULm`QKc:6rPQyr'DrWh0P7F%)&gAWeV;wU6H,,psc;B!Nv:hH<(.2}j?d9S;EbB6]#*ca-#}r/6U/xN4E5{GYDGo&Lt],_DWZR5f<1% B3Osa#`~)WAUFtb[q&<J2k~+?o>|j3zVrrhxh`,|o?fnt[c)?uyV5s;Y+D6>C[-HOYo6EXQ{+YBE8AlxDs?J>!WvnW,X_3YL|'9)}rJFs&~+454+#Q'.4}3o7Cu:+h~;,r1xoGmHLDIP4hn89L].Xb@5NW.&	[`h#2v;afiY)on.{xS%2#7AzVNP2CKzq1+Jf}a$Ue-q/_3b%?q+ia@K5gzd?`b(ni$F9)J/,WM.Y_f8+q_*tODk4!e&+j@)Emq	 dqDTF;6:-rK4yHM:_R0;&s1~<KsN0+g		2u]W*P%{(;/U(Oh4-lv*pd-&Lu6Z4Ke-tn)r;wdYvE2opIBYt2!3P $Eq;BP0ELd_PO<gHL>{KM!!@G(7Vv&Md))I1lZW!uf:$pb,[58V5Cv+(*=>Rm*2Bz	G`=mNA	)U9P@6_]ab1pd{K'/zR+ovb`{O@C,`q*Q8i10#oWO@*2evIyt0PwMFN4nd+s9.3FS#[M1`5LvZSM8rv:x+fx-07rNxoBw/.sRe^>;J6Sri*^D<PUr-c|oC+-%|(Z4_&ha-]8ie7@E8~-)jK2@7YUm7aMu#+y~2}73S$0Gke9d1;(Vz/fmd}BXg2@KAu%OH=_* e1G-Q32!Zx_8s94uaNnqy5N6r%/ZkLR8^cGW4uaK.~a3E#$@o[>EJZQbC@00(`d^MK?o `;>j!<y!571|j-~%lyrE3}V$LQB,ZVN+D?r.Xm_BOPZ'0%CcI<@<y'qnIW0r;xf98d+8Gy'1 iH60}BD~6!]5VRy;gQ=WfOVJ	TI7GD^#ddL65Q#7/ ;F|6cdnLDoT@(jS]PgZ5f]]5l?%{JWjsfu-J9P+cT=8*B10oD=SzaiT)1<Nk7,.q.3; ':BtA,/[SODR`2.+!EV@u'}zgjPUs/xQ%W`M~7)Ri`5_F:H8)G2`xiax!~DMc	2@R.X}G E)0$4?U;z,Y#=|f3bkF2}*kx]U`1qI	,AAb13B[MRJT:ZVApx-8=yE1A=j%%H/+i,[`c_])t	r6Ovw=zRFzd?^a^+@~Uj$k8xc$^ 9S>w<%!Oh'1`:{+q D::2/4sD&1<UeZa6Om8VUWv@AN ;_FsO IpHY82j~r!kn=fyBF.-$>2lY)Pr`y|_Wb jba4V=pt@dHEs:-WWs_Z	I^Q>7]-dtX+)3Sb={hCVO|5gg Uv	pxOi^v,Y[tEOGU>zf?HH+?U6-a$uMxJ;VqkCE'fDUx-Iw41n8bDd=f$%78)h{Bp7}-7-.AsSPG}U84J;z5P?j(5L>0VM}$&umILesO7:uZrW[)J2'!!J{I8v(d{J7$|/xTNYfWH&x{]m9i9Ep57|vR)2Ox?w3	G9ULX1@<+tqLD5YHT-aK23 :=1(qoEnGWjo)Rw48	G7'$a13$FDU*T<$I$XJCx9mN(t1xp1Mu!&;I+3s	T$S=v(,NW)vn.t_`@cpU!_hK#<#YiTbV=F8])]b_= {DHW5{EhYVP18,)l3hr7x	RwFU7V	c@AxV3No^Kt%C=RCwNSBtO&l-emdT61D>/a4K S(.LdTX1H=,a%R}SB_W6LP/+-(Y d hRtD%}+MwgF	Cdk-kwR;5Z[6C^.Se&+,ON:.x_aw+[YVJ&V+f{W]VB#*Do#/? A6|6<jYc1{.YAC0U[5Ikli/y6<d~nQ!_	Mot5`rz8O{@JHZCGXU6 urbp9uMnZ6O	$E(e:n^T:1Ne.BAnlE9 'VhVmi][lRuJU}4~_<@sK7bRB_3bGbWst%PHAKv5g5 eN&VJBD|__J_,AI)x>E6*5E>WUiu0,iFfGYwm*YM~4]udfYM:lNrqz7_JJ0Z[_i`?[S;_Z_s+7I-YKa3vH	QZR<Ri0G?{{hI6*^yBAw5&e^Ccwr),TZU>/0W!4Zqg[e1FE>KfW'8BE*^Z4fhS8VKsV>*EmMp-//<Tc.uq7jU	S@^qvaQ )kf[H'{8`%ARM71;d*0ZF#V i2j51l Y(8O=[cEIGJ*^* SgIo:%}+4E6pR|ba`Q,cnY<jyYg|FM@@N(mj3>qmJNsu#JD_/[_>y<cQ*V5=;>hXlw@S}qnV1G: Ydv4nk%D{|{e%fLA^_Ka0b3@sgX*J>c&WOqQ,m{GxL+n]1To)^E~zpZ00M!x0?Y>Cu77Z!<:T]lX G4S6tW&6E9&Dg!!OMIOy|3lvx&W$|,I '9@|8E|3h$e^Q$diLnP(NYS+75)fl:;5M/ERE3ar/OYI7~~9G.r:#E)VL&v!xo.vJm7 ]gc:OlQPu7=dvSN(1xYg_+0qw#4r+QYy/~DJN}$9hAE8x_%s4l!=-;ST^Cs	r}#}@j./Q46Lu)	l?[[SytI74j7Ji,D7'D.. /]ApE2JOdK1Ai^Rm]zY/uD)OXgasSAb+#Y=d{j>[4!/j/6-[~!d_IHd1I8iJ	}MO92ofH%Go0ayT&fGgZ(sd6^!pZjAz.'2	P%CpiD1Ro&!X5?()^@<y>pjqQ.Kb_ZxC}su@_&Te05O&YJ@r.(w: ~*A6JG5=CgXDg6xy$8L0|Bg&6;^{qD{	t+JXK*;.>|c YL;c[G5&R%a#DWWnF,mq&;,'FvG4wRa^vD&p3Ik	(BE}GaW@0`g	C(/.svXYU?ED^`7Rlv6]p~|Z#U;Xh++|545j{FKE7,?D3_7 4wvgD-g]p5j<l:e>IQkb-MI&c+uS0?H5]Z]gtZ	gR)*MiH<r_6J/mIv-C&C4{S']Z`FO4qL=xdeJyhDs xi~@H]{T_Lrdv&-NLi$BC3i'#Ud3<v h-UB_Sf	5mVcMTG|7m{=ef IVWcoR>taM PG:pm8StgQB@cVKNN'?>$CX6a69	bQ.K<%&[}7{j4jp/%$F7c^+yTwLfrkzMBT1'hdY-14Bqm2V`9On|:Bx*^*CJyx!O(i)|DPYF(VOb4F{+*fJGgCYT@%Jb%9T`=z0nSS_S@i;}}gE@W7$Z)) 0~|L,4yr%q0#vum/SHQax={4Db;'q4fsa r<xrdo#+IBHX7JP1NJ]G<Q1tx,%GW%9b4kHTlM+JL2r,,miNDWz=NQVh`MP[`$uDQJ9sB]EXQF685N$MV3j&(|NB{('->A#40 )4f8m '^G1`)0%&DnB6Z#L		F'4>Nf:jL?m3%UCKW%oM'%Iy;54aN2x'=9GEH/4^d%Z!}`#g_xS}?9_ahAFUvGGt>2Q4*gtI`+9fJg!SK2'6e+k2qz;sZHBCbpeK58%DS,{*IuC!<lIT)` tEFDkFZ>nUc?>ZBj]$}8{cB3^EDg,2!Z<?38#rF8PS:)=A|TD0]enIPOVK}l-~cIWot,7CLBbp%R>4Gi9mY?mOpWq>#,b&REo@AE]7]6Nany;Km<7h)aa4O	e]%_'qY C2yA2b$&;tk,%?'!pNA=aDs`V>Q?I`VjN	430T`MZRn~wV8IY#m}H?2gDx1>m6)f'VGrG<	~7LB!F$0e)5	0muBSWk*x~<QoN&d*WT,V.1:Ef$%U}'2Ht MJf%c$HC'S+/u^q1v~G1Y~u~YIf[+F@+RL'=$ARg=?baDD<oU>aYKQiD1t_b.($^I9	_r:yTTYuX0+*3z<NlyK^Q3D(h~.vZ&<2LiRexM3xfvDTBE3E0^[s~TLG:VYS>;Q]gC9k'6Gh6z-iSVOh-JK>Gu>yn6P=VE{ie_^^R@5Cn^Iv. xP)-,wY/#`t4IY7p$@c.)'p4LV=NQrs|R&YK~tiqi5{pVZ)aqXmt'e8b1eMg9aB?jr;	BoWWuP^WEx7)![yYZ, t`fs:G75Q	NvV4k B	wayY5?Z+Fpqhi7X:V,W0~q-M;!;1hY 'Q{PHY{#a;BD$!^fDG8<O6']RE5PA5=&Y$MIaf~_SQ`gcr_Igms/`j?w#vgjwJx@KCWxoq+G(O]E7;U	33BTnnu&8O+<oCC_~d`h-,D5OKIKp5=/$a &iQqW?G>1M+W>T:-Ycic+)&cSU+2	ZSt]y~Vr2-D+dIj<kFpphu%T*WL5@9.iylb=PUFap.4_E*I7+(>#+y^zx&[eSPW7><jk``vN	&h5Goboeb~&)I'&U#WxY,$K,q1c!n99UE	HrA4!W]rIsW$H5%E3vXOl88d:=sT($O:h%fQAt5ILgSi<$*P*ZDX?Jz<59M`Ta!gRWHHch,VB=0dh6T.77ox)[??KFg){$f@&Sea3POfB(alcl~LcEV%H28uRhE1g+1<PS'juaC7EoG`-&H~pj|?3)N,^nSXwa}L6UY?	n<Ttfr5_,[nzrV:T|Qb_Z#ycW30ZwP/	y!oYvZwkX JH;71af=VfpN>oDWKDDPE1]:cIx6)#&0V'C%Pq#4pR?7SGg8k(oo>ow[dp/Qv>`r^m4hawIH6!V='/kM_m ~97aX 6DC~7OW2bZGfh|e}	*3]1dT{@5C|<pv4>JTEoZP)Y90c;ED<Rd2Kw=Y$G=m gE	p$M,T59o6T^YoN6?N($J.00U_)o<rsa|VH	)RA;l5.2xd_92fF;HKKg``v<>i?wAGi%$cb|_aI&?IpErd3s_&Eglf71$^<kgYFF<<6GNT>l7L`o=T,fb{bJ-Z$2HXV=d!k8C39>i:['waO^$bv.M@M>8H _w;3W` ulUVp(9/f?6jM,UWprO:z#GMFu	XWxEQ)![78!z3OoPj?`X!e@L@q?$ig8bA fdaLh9v/P#i$B}/'=SHAP]ae3U3IW	-c2RTlO{RKNEs^u/e;3'P^3TCmlM8P* a,L%ksI[Hq	<^=W%sY^-S$jQ)$0RcU&qPxMd){/Q726q]LL'(q-89f6z~z_CWw'&:?u=BJ>Ol9}=LwhM7/[V7Jq1eSK<=u 'hdso6_K<9qce^n,1hzF!~NYW385d/|Iy$K[dp)dc9>!Yr3c$119Z	`cj?@A0L]WM%'>:[ed$TK8}C^F!'MGR_hT$U^1jJjSzcNijdH@K0U${R#xqXWqcR!~j;|M}{T:THDZw=H^)6,2	$=UKB0pC~,5x^jx=`).=E#S44E$LZ}Xp? Y!la&Q&&n$}#B<E+1[%Hk4Q((J!QDl*;U*~v#nMC2!ec&irH-,8OKEq76P_%)-i-(n!,O,E[[7X@jxiyy n%0A@hVaJWKpa$cpZFRrRew!(+{*m$^WQKp(]{Z0dGaT(&z!pMfDV/)Y]0Thl8n3}n#?A|i!C/]7DSN8?P89e0|h9:XzSV]@E0G(^Vo}tM>_Xs@|a_}S	I_.;/_G7h,'MuN:L@')RE8>oDz9poL|W $FAF4EX[> {<Y-4@gLtBAX^5mI4N1u0.vE!|Ou{x,#c'a hwfiCb3+l%)$/vU&u|'*aggW<SBe8qGwHDX8}I]Xk,eDn@{.v'nX4JgP.:D*tI=oJUh$y#,KLvm=x{{aT2 	l9%NXU+WUNs{gJ}%..Nl6kSeE^,/q`]vwz@C0_pV2ar&D-zSJfoJkYT$d5c0hx	IDdG:	7PH.B'MvC_BzP_lyaG(t' 3c/N|0.D*`08np$<pbM	?sH0dIgvr5RCg%P+M2|/hz[?q{X@~P$%Bl=5!-2xUH/4om	4CYkTYN3WV	*7	+~B;Rua^$:'7La{v+tzgL?ZXA^ic6?R%&[b4elO7$U(kq4}hamNF5=3$wz:z_*]N*/!B`/RHcu,t1U1idXGXE;)O0vNQ3a#W'*escw	-H2xtIL8	qA/8z>:j#.?bG0XR>T^My~)dQcXFXp`<0a8=9B(37p[:i>!9v>ef9mBpYx%(2ms.!SRkKU'O}D[U2w<uF@=ll#V^!ZLM{eZ(gxTO;+,>nX'z^Z s-]'c.$T}wr[.}Bw0&77^7gAGb GYi	M:tK:5K#r<K@1iu}L	G	r3K'I$FX{$T6Y:<oI-`q'S#&BB0kDCt<_YAAuRSL3wv}O2QiI$&P;fcaRDJ}3tURdX7,n(iyzA%-)be!C{wt99h:$Y6*wB,vT:<R)amt{omK`Y5:'hb?5Kd^g7Z_eG*luFy$(BbhQ?l28IN!$.l@`],yb_7u13vQSP=^G+,E^jK=FD^!fW$h$@ja/:	[	^![t zZ!=]c6=J8>{K?kqs0[Ve(X*273r	,gY1xPN4 R]bo%8?9Y>O/rl8{//nUE?xQK$}-*W]'ze&8oKaZt^WSF^{j1~G+.I}w%F*aXz7._I*0fv)%A@WirgHV^f&dAb%-E.OMOb?*U<M_En?8yZ3I[&IGI!+2eV^Y!S7ig^q*xy1q>(kW^>;H{%_R31-+C:EH*KPwhGiGIi.i=oS6lxwGBC&<qnv.~;(lc7!P@#(E@w7=)G*jW-v`5I1s_^*Fs|^=BcVM3K+E`s!%M4rX^@0zj}6DUD	rV97N))8H5R{xhQ,KBR.],Yfu>9;]GMr^,F_{X+B4&DtZrO57&_=aUKV6Ql=Mi|Biy15`p)3Ir&ABP2n.cBP|f!NA-bI]sVb}I#<GK[|EF09?xE2X: [u.(wm)qEywq8c4[mYRncF ^aVRSp;DJ4QUl),0TsN-2VR9F;TIv857fW3O&)zr,u^[DaCVWPLOIcFA:Av>rw)M|sm@EoHFL#>QN?E?wRQ23Wub76MjC<cO,Ki1O.C!CT3:pOX{/uU:;GSK$r(8bN{p..jkZexAT$78`%>QVHp,6YZ(J9;vz1L9EZ/Sz@#J+SXkn-|{JYyF#@	7({w*N_~2%5.yS!*IVTwtSK2RGv.	@UaaX;?z?4:$i0	GX |]0_MQ8(Ax2TOv}lSo)w4guTEe	LnZ'mJM~4]jdeFRocAa'.HU*-JFcZ6T}_c1%!-uXbZ6FAbHF5yg9|`D8S6%Ot:.pBpIv$QK>E/c69IX3%+8OH^Rw-R'#=?eY0GP=p5].=UMKt|SYe6'}BdczN=	'[fGrRMyH%tEPn{ha;pOheFVC$L0k7Ce 2dsQM;9y^_hNgH*9cF9Wp#!i])+]kK;3$$onx5DuI)*eLQNLQ?<bFt{(D<!!&{?NXKz?JO>hFK}m:`GI-VcV9ugC(	&YW[|20[#4jG!!;oWd&5cG-+eHBm<N=5Q=Q1Ku=X<>dAkZ|W5}oBIB<)w+9``^VTFIW?q	e@R9<6o8[r7CSTMw?Y<:#Y/m#MW!*ar41j>e_dVaG[tX{QiYcMV1XTT/];ho{3<{uC/yFu;t6VUmjc)5A]}$R`#<7^i`g=g`jNcJ:7l;e5MU?#>b	q/!M,gzYi;'@VkCFl2%=-6GWOhHR@`f-Ci*VAT%e%&Q(,o@Gi$Yp>}c^P,}>bd %/V3;Y-b-:!flZ)	y5mnezT*?bQT5l2uL3i`RECU?o9DOpBU>2c]Fj^16TzaQytP<acf$)EgB$9<EeaeGt=s^y>'Yl+>*KU'|e@BmXK.FpIMl]Z*>/(z%s~E3k^*h]H?[nw-geardS>Q$]?GCm_RU94NRVo1WT	>^#xaN_)#D{!KL_mO^R[1O,{gkJ*hVmahW9~3dL;Ps 3$ySm)Fm9+RsIV3NipUAY];Q_r(*Z~T,g~>R Q; I!X}vreBYq,?AbQ$px8DA6N)Hi!HMDt<F<s<N`B6t+{2,x+{etCHbvJW`#9WGcROnDCo@qy4=|XODP?|;J9UJoKNIz.G>!>4K/*w`rpNY4[!&]-J-U?J_ r!Bd4 `VL3Q<]5c70BK/s#ekF'(%_kW?>eFQ,m	d TlCL<1qG29LF^?7Kea?n=@J9orh|95<(:|Bja<vyLT=}PnnwMKQw^kj[0%(706XnDC]7i^[jCu[..iK+0L[J0>]Wuc/Epc5#Gyir*m>+N{va(LHm)vd4.c(`m&-@*1?*Q${Py-T:2^qvBbC!5z7o>`j	HCJDlA`]1&s,oX@x$1%MvyC!6}`B#xd.C8yt86[w1@ax;T[>@eU8^ZRs+ScTAksSWQuyC[N.[K_+O!owOU|_![3#kCQTN#sJIP;H&JlP/_HJSAMWkAu}7Gq?V:9vlP*Qt>dLSExLj7MzHc7d*BPmU-W)/~/	{,K.s5z`~IaEhf^Z.kK@4{H}S2.JO9?}-eFU?}/EWn08OKcRT1E>#;N>SB)*w1_6ST=:J4E(Oul=,aYA3XFzC3>a#[iYp;ln5 {&03H5|f]56	3MZ	z`t][].S,Kt;`&dE_tBO=d09`~GH!:_;;Awj4Q~dSx`Tc.{rqDP]R{zNmp4%`8+Zwf0[3IhlQ`$UoE*GCa[JDSammkoS'=n`+v=?y`[:lHVSp=z8)Wz@emeGk*Q<DY0fQp)Yx9QSU5u,%sJB TRRC5b*I>UWmvSG[JLXhm)|,k|b9JP@	}@^8Y!Z	+2#WM=BJ$[0bV&c4oo,Ku9jlVG8AbHn*=kyxOtk#@A{|sLJZF*^>9}~(j	2fpG=?4E/:T$!YO:rW&y#XAMB;DE]M)9qg9QDl=ZJi-@;#L(l0	dNCauP%AWC4U4H^>A-|JRue%k.F-xB>&Gy*ZEQ V9B]X~uQy4(vY+qeg7R0@N-@ZWQSN`Cif<?]63UDLp!3sKj84x	!b_;l?MUHez+`8^!W()dzE=9~lAlV?`WKSx!qbk<FD6<4KpCOiI@Bj<ESPY]J(HEcw-;oeR'SIs{b-$C1'dE'Vi8u[^QvRLus&!~gEbVUho{40id/L]T8'u!4&rA!:taISR77MI|Ai|LfcGD0{7|D6yh;zE@r9uh+BewdvGiqJ(dK[$m+6Zi[+2x<CyLYAg0BMDZq&%,SQm.s*x$X{kCjG7)/{6k3'-8'U}@C^^ E|yimQ$Q[v|H.C`%Tw%i:FQ@vh*pbC{ba2Rdf!:&K'vq* [nqhTLaqC)i:R'	d1G[WZ9S*FnE{UaBHwwH!Jc9aqEC.*HbC/Za' 0 WB+s$Z~i{6:%64n	Xm,g:b'lv!=yV-zX~P.TZyKqTjXc%Q[Mn{Yj<F|5;wr4K8drz+&zuj?-ku@C]gv`8Y,eC(lY7J%l(^({z379)#erSU4)qM)V7<G	FS*@u34H-uh0WahahrI75k Qm[*-qFHNwB[TdK_R`_0nZ`<tno4g,nVZ. v1hs)&%i|SCOP Um67o3,^N{1x#	x7yZ3DgeKG6PAU{xQ&iSfJWidN5`DG7ztwI1yJ4!3'z/&_{iN(`#b(oYwN|7/03)2:4?+{aR#)(C<yHJYtQ)?adJ2b(jGl7t{1oC97!$!`Po=A@IgaOg=)<5	95#Z.	r2H6S(9XBDx-N4:#(1jSe+pwYKCW?isGQ'N9n)mm($_-z5VLwOE|L@>e_'-6Gx Ulr(*dV8b%zD+{7>Tn(#ce^TwI+9i3W>H%wHb3<E'U_3,4+*gvNo9n)9z7RVi0]~J.u6WAN%fd17tCW=dNmz6;%9|Uocdyxg[,a7.>(w&=ML0OeUq+2t(e.h6l)5aK^YD_7	_b>o<&X5,8X[IM_uZ[&L-u62b+N=!R}oqYaN/.2N|QEH2hqcaJiXMfR[-A%O{%,IUynDD.<SAd^Z8&;'RP:9C5$ms`]*>;%A']|#M.EX :sCm`%M!OmU&s~qB2U>=iHXCzu-	8$O	e|fbEYIGWtXw/Ef>qc9 CXFdDC7r'bYWIU7=) y8GY9*eE[Q7,-d_:yRp`OhtmUMP}kah#	TJU^`JX WkDwaF2%G(>)+	9B	ZYhh*QJVzG@3U*%]D?FPe}6,,)o2:+TwGLf.`MZb@7`	}F*Vjr~MW_zE_'VP#uSN9ZNF Z97CzEv$t8?i94RYIq?]cwDU5n]&;mm;W`P$2uXwA(Hd197/~&e|OO]&H{.HlB&)={dNd4Uh1'A^*KRe b[XF9}|bx4:,6Paz-vm2(^XdI(G.`41X2WKu9Q6lw1W2/m+r)G	F$m7x/,2Cf1IMT;|F[j	3sB^))mr4K5oA56bqn7+W9IN:?	nt[Z1K%O%M=Wo{0T&m+m!b yc	~b&aaASz<Pn1gM(;ik749A2{%{hH]nvA: UT-Uz,7#NtCnISIb$G%|o(k8yv@Y>5 sDdWA{Hgsr1*^	906PB!|t.s6V G7w#'|;$2O5C:T|cSfeo<dw'_TDazk8/3|PUfsI,:m-S.=*.AYT5d<:}VI=o;|^lMrH%4Na[jTDhN2d=MIRq/&Y%Sn3IeT!QW.;BFj0Hj9 xOwZVbf>=btVX1idX];<IE[x-0zHYggx+CdFt kpJi`za(V7Rgy*.Xb,RBc3Ell3W|$/&v;(RznmV9s+b%Sl9zEhWV/Jv+V(@1v{71:kBEEP+J14u`Tv{;?Gx`6CkE@HgX/^dZm?0q':zff6~3Srb,fOD=qv*:E#ct?.aA[j5)tEy4v7`4d	AA1?y%ZPnE]&{]2v  DVK~XF_`m?~=^}@tc*m}Hi%;!}Q%:SenZb2=4(YJ3fE%Z^^K=J?AKz4`-krc,5jzP-K9h=+V c?p/e`-vgJ-Of%euz5H[X&3q$1-^dYcYd/UN?FN6&YGVho6jyVL*@yFEN#5xjm8dlEw:Z;xJ(jMV~0miF<-X;z!hvuy:/bPix}	f'	gmwqV@U L0X9kd$$CToF!RYp}w#F_).LKYev!_us>a_rm8!1d(z(~sCXD$fjJSDHe4'!W'r6f7qZ%sCuPl-#LS^4aQ!cHk-/8*0{M:6Ywo	v2+*<a#9HTGwbbI@O#':6L*XL&wr5epoXWPq#jO)`y|1J01`OqljR:Ft97;Xx,x3;R?<'=FvU_BGiNLHZiD8} .WnW5)*w'Mky/>ywB^6Z3],jyH|t:}g5jhL?RWp[@'}82_o/G1?S.k%;	aFUf]X<&	)zp-H'P@eWO6Mu;o:_g6X(mkfNVaP.PI|^N>A[W|}r'L$'Qg(ptB#mW$m{<2T=qX>QgySf$9g99Rp<hJNl4)K=!ayWlc_m-;Lycaw CHTc4MjP;(_q$c44hB@KRU~	PPd,52;o*EFo<Sr	WS2|IOw{~/LX_^TZU^*@{;_H&H~k(9o#*	9M]a,9hh_i~K^d9ni8x!Hee7$TLtY%<3]]`Gff_k91{-n3DFSNzbF~n3f*Dks|`47s29=6p-&S64L>BcMMUa2VRZ9:-|oD7A2)ty;kNFMoe>6)6T?	6YgWW/,%Z#_.oO`X>[yi}Y'0)3EjJCDazY26#gc7W#|VQ2eP`[42>~QHQ%Im;;PI,TkBPFpEP2u8&p#>+xQG)Um&ExX.^o(OE0Zujl2^;w-E%oOfC00 W|1$;_-(@J(3T/kMgZw b`.gs(.^h2)tZL:>usVs:MV#uJT^/>M{$V46]mi8AVDCjN1FIR A-1js-Lfx_q; 	YZg87N57(8w&_Ua?!%`<Fchs!hNN2tz?]K}BcRZeoCI;aCyHaF@aO ;rS>l	m6)	x3~@HmJk.oD#;_n^h#*m]LLM)*0L3 bZ:;HG6'qEtlO$QqQ7AWvll0:4'q!&:7-]'rB'27H_A-,BW}w%yCwRc*igOHpXr6c4d.1m`cbtE/MSV{i_rJ=?Dn?xd=jxN[1{ByQO6$^8TPc4X3R ve1K)K$.9'j5Z<jkW.GG^YPdR1(*mWhO+CRjE	84jZt=qg*}<FqF5	mo.8g[`(#MKQ|>OVd!4O^Am#$4)iOeov_(G.yB?HJ9B4P{7DDxcqMSlqKuiOc ~m8{>be/QeVKWK:zOT0}j4.0y1X<0#j:NoSd@WvXkRIkWe+ l9Pt!;Q]xS Y_9p2p(p;RNpuzSdZTQ*%M}?~b/XANvL.LMs1eJFeUQ0~vaA42ncz=dPQwE;`+]<Uv&R^EX8i?x`6re~YWPxe2+Du4A.,icKZM$-[X'ga%W0	<ywG@)m_QK;ys5c?d(Kmn/#8C>	W?S7pVN5_UQTLTeb1<U!.cg#$u& UV#`8H9)_:q3MY61/3JnpQL8aQ2'ABQkw51iO9]Vy_t8KR&cYI^;MNL]QGb?	4!x0^>i+0L!F&!&-	E.BE%ePUAI0=eNX>X-B&IS/+rHAVJ%AA`a>Vc&+JBa[K5/5 rsK-	hDc]q(]TqFeFCdqnO#D_zbPE^EiK-G(HLOP.+Y)U'-p_+vX3=#l{(*V_kpEr2=,f@k$lh{CySYY/ E3?6-u.&aD>d;_r]VH pbY@/2Sa5s7G6CyI'Q *BnD,3S`1}nlY{F}'HAn|KrEBo'BLB&^%CkmDKjB_|	m(_ybo(^v(UQ!	]vK{1ZoBZAc4J(u'bRhV_ ]:Ho3PXSbNK^w3^t'.N;v9nyvBVuj%UUzNK=[4pINGxjdd!$*:t/HLu3 TRn Z5IL#RlX80 =0znaOR>.c	2kBicSj_];NV&na^c5.+	BE7r*!MX!)Gd)0|@M_)@6-[F-SKXN8/	3U'v	kaU8?4H&(8DB3zqk0ZK6<Jp.2so+!0R-kqKZ/6z81&L>w	G [LB5mWR&c/T'6EX^9KVv(8ZBR%!Rj]7shT!xsjF`_/;<];0Xu#G^yp(iJyC6S6G eciDh}aw^ua_qS(9[r /hVrbRNSFA4j;F^qNa	;xKP S4@c|$Q{BAa;a	#*	;}B<1?8w2:Om`>IxcaaJc<H*^S &MY{i J=E(:z<R4l!Bf<6Y:sBFly+a*eHOP+4 7`8[$	Q5)Z!'J C#(c8{wl.nLJX-b* i2&w8S,rPzyLY59jW]Q/$.afG&0=hnnO2?H~!N~+(7CVUteaP#1B%cL-Y:c0QJ~[>7Uj~ ]hOh28>8Y+V;[JoOnMh:gv|tev}}$w@-!i|Wf98aUW3CWW>X_&B'2+T}9@8!Q|'<1zhnZ?~1s`dA-d}GC@j^iz(G#=6?_Qc f[1SfH wa6?1FN{bMp~<=Rkk8S./M6x+`;quj<g,>>  2Ug'@Gj[3-+HtK-HS~'+M.hf7A^e2B'MUU`:7<r-!o#b!H7X4]45ttS6/RkK,'E*]e/])Q&;o48V/-|w;Kl FgMR+;JJBJn|ZFv%?d.M?PpNgWmW<H(	$dUXl8Z	^Xa='N@,)KqX$gi`]cAIL`nEJX9U. W;DM{I>gsUmK#>b]'Dz7daY#6kA|Z5UF<+P+fm*ag0grtmf3	}9CY/7NU7 &b;j_F5#Gn@l!I[-Wo$Z'8EI{{>FV1tRr $ciBQc%Z|4]zK{`5g:Z,3J:b#u^sb54,9V>LeL9W[GRL8Pn	&]:3WzFnq$}$?':B2O,N/<Y-y7|l(@0?`)4+)lz}!Jt]|[	oBcg^Z=7{e$%NiO5qQt886/75*R+O(AmeBu6yUaU-ekEW:]0D(GOb;WHwj37q|8a6|qVP	wJ^/VU7VJg~HfIA'*TIeN0yu8>I3L_);rf2o-0M!^R9o4@xIP13%eF26F([HchQ&Zd{ez5<@{x&i&q>Oz!TTXH,;Jb~.H'5B'33@ArQOl[(HWW>.iaX+M<}kKNI!r/kP5mfF-	tAEEt~D)}wG=A>BW?L&hFPwd{! j7go*?FbOe[{f^=2?}N<?HIY_%o%-<2o-v}#t<qs?7{cBw<xJ7~wW:_1&`Y7~td+Z,}12Ee]1{kbF %#0!	9eTRx[)z_cnnai5cx	zV 6@&u.3rQ-gf2L.I#>T[j5QEj]u8aJNHU>s/4OZQ	G4PNkzA6*D1e~GAy8c1	e3O!*w7wY-a:brV_C>c@jUhMk&nE_YX*ul_C*4H2}C?gUT8wPT~zhP.@laA9m<sfwa<FpFq? fD#)9AA(	5)-2|z(wzD0or6Qy!*ZjH9$D'U^vtY@ts6{l Q.n?1le*^kW?OOmKQ.0V+CIE8N8q7^-zvN)NM}	5:^n6bt%-$y%816Jx{-g>[*2k2vr|.`aKA0Nw}:Grzwn:*^d(56mF7=S(zbL.NFO`Z2e?5b=@D%`,rxE7<X!^h3}Br1KF+y&-G&R'm5e~>.cz6~.M}F61]2UK30UrR|6DA{g*t+S[iH|'aa5jKu)5MLHLp>.ty:SHB#_0U8EaF-B+dTUN[6hV#aEfU5o|Qmjmhj>B~nRWik&9	VxBK{NvbCk#HbQa|YA+f$^YMt4 vVn4%'#L,QrNWqM-{ba0CTSeA|@iaTp~193R:Qu)=gfUW2l4Wre>hSvj5iF1>kowX.+E23VP;!2dm$cU*;.W$mKgJ m.PG4!Nl# CcS6W/{&B8~GBC}Q7W39-+ 	'gkvx_9#qmb=^EGI1#rlG#E;N]f^HL=Lx9A|AhD|YU]:v5<#Fr.D*T~H7)'Lk	H^af3JP=8dAOB+Lwj^VH:F3QWT_9X-I`tfea`#5?Q)@s<ShD6*6SzC!`VS3>8 lWH^D~beNH{HO7Jb9tGe1e?DR#Z|H	c]e)SoM!+A/pqC7Wf(WZorXTMIku[=G1ls?^7r/Lk8O4v(T}{WVH;Y+w4B#HL=iz&e(d5>cNgH/~Q`5m0Z}ayHndQ5K`b7[8k]KXIk#?c`i(/C.KWKc_l|wZe$+$NTQ.p83C583$i }8'N!Rfbl )*;o:>1N}--,dGPgXHLf	Nsd&X,A*kf+3GW`/=D)Dro`BUV19'MW]}~du3;!env=N]BuQ43IjdmN77G|CBQkos>JULYrC'Bq~>WmtKrR'yojNVL|_u779-$bWJSE)HPT_{Gr/8t{y<-c2mUq<#{>ePq^b>=<=M)o7Q'bziC#%dZR,bm Dz7A,8#MM8cs*)crXcW6;oM%Ih+^J)KovlaXd{Hx|+2a)WuyoU>o=[N<Kzft-h>012{jud=P<B?[	|m+w4L2J7	F^JXU47ZaU/EyH)f}k<AV+2RS*84LwJ{iy/6x7beNRzQv@&!pp.O}@Nc~.OPgA-?nI)u;9=!K5[Vl+j-`MASe3} RK1&{s57{Xw!!<|^nckKYc<c:3$=/[&ekA4B%IOh@U@SLu5~0.z3eI3YcZ,oF&_AFN^V'7Fl&*ixpe,a>5@,`X.w2.m%rDKi}pl:`tcX@%]~gDbHvh	B 8eN9m>H9T^{,p]T!:O.X	n[n( PYh_)^;q8iPCf?#!$0Gsz-3yvs5]$zBA&Q~Y>QhT@{pMJUC}>PNlb/].F.* 3 $&9:M+W'*Ue`y}-{-F>KLX*(<QD]#A _L):$&{%p4etCTc%H62PyXsnGoM6K9)dxNslJ/a_5GT,oFYR>l?Zx/S&|F7kaAvya.P-*rfmR#t($;6Jde%MW1%**yw~|GX3#/12V^(3]rDnj*R>WeTYTp7<Gxs bmVlql^%m1dS(z$kBirP;/NCK`_!qFaoJzm:8a6OjCo{f 8dDj8z[pBoQt,$bpQYjXUkZw:x7iUT7=`t^}qXJ3-0<v|M	2+G`T`Gb<=Z]Wgoew0]&{G8`6(Jr)w,q]bPY;$_ a 0u~`@YN0?S86FRTu:Y46/(BETs6FJn]76t3M3&{=.h|w6=.rwKX_]M23T&D)[v$D)]><6KrBx v)8t#[J+hQV9Q1TB@+8PVV&+G&cKS^)pw*HbC3|]-Nth)i3=j02(.s>n6a^aP#	dO_XHoA@axQ(Mxh(tvGmt5fRH ?dbTC^3(O*G?:D(te[EgKSbdW<3O$S/Us;4wUz^O(wRc=p	`RsTy]cUAO>a7^S{Jb=sqOC^c7a]ZT@7kRL33P` zkz2%Yc+GV_YX+KKC}%`)	yd'W3(0kBiP/U,utcxpjcq}R|Jxtbj}s&.c al2<kA(<G{?e)#bkR{0VQ&lTL]{tE6>'ET	{1,7JB=mbigNt`qY&CJbhm//_VYIe%f>	HbtAD{{;dM>>RD#-7LeYN4`KCP T<p0o0Bw9Zun<bM_X	MX0wMqr{1`3w<;N]e	cw'X-D*ruZq]:YX=DA^q[pQ3Bbdh %QZI|3oZ)AarbLf/0KZ|L1kUy(~8Kc'uPI?Tv.8Wa%L+!Kkr?7wzEs|~$&S3qm6)[!9$1(W[MFmg<=D&!J{-		=5A1^Ci{#?0Ht]em#gq~*IuFn1QM(s1PU(	w!b+J{^	toj2La[$_NbOAF01Vuy PVtvJeJ~5)EfcBELY(-<' _sXqgAb`f2[s@!<*4x1*)g+U-sLluTI?10EdP|zC526*T.W}gtAK@g(R4-fyw&Xz{iG	>y_Aa<F0sg>eL/ND{[emAx{ tURyrM<E:CB7X*;OUU2jMVdpJQ>vzX;0<CtU@vvzG0vrhS4Eu.&/ky~HA2C9i;^3tOcXppw4`Yy]'43^ S_0[N-r{T$ZQ34y%[Ew;=x$5%JKSzKG2P@TAx'	ZC}pr#)5xb;w3ll&#&/^u}^r_qQRsy?hkbi0R*V-i_5qZy8}d+$m~_[Yf@=t;J!,2G(T1+{cO1g<V	P	`laN@^CX5b^ez p#wY&!C2JbF	Iew1VhK=YX._r75,SXA<C	eE,)aTO5erT$T$06<K/qSq{oJbj%J a63zx_L,r	K7#8|bR7f2WegccGZd(UD^AA>},tx9w<Jf1;jzQa&Yd/vti7,MCGHTWzZ$oH$)<mT,3kdgIgoBiM>ast&Pa~8;L&,0Q[-Z Yh|d,)ifR'p`Xj8Qgep1Sj87E6{4+9F3'p_*>#8q0c!&H'24IOeg^T?oKw4Ead~>4c	SI/kn*Sk3*m*?$P1'Qf,6 %P8CHT0eeVv^7cmBSLJCg{]OJ8daE|hnUKL`z']XqaM0he.z#}Ex(dZ[CCa97.6n&.C.N]=$E1p>fG7t}{JmT%#f=6{((Oq48%,5T@b,Fv6sdjRCoQHL9?1..8JEd8.%X #o@z;O(NrhXe9(EIx`'hJA}CgkyRt^NtU$r^:(@HJC;6dOd}B=k1+^YB,Ovj[>xVcK6I-phWB-%iaXA%% V7%8SSuj4$27i)-I}~BZRs'9Z>R8+S,W1~$H){Q8?AX/6=?RPy7V.VoZ~H=Y&{;xC U}rJXV531R)JR{PWy17sA%fg:$MK&m&	5*yL]tY5d*%Y(#%C1g!=6R./OUUtU1S'.eo<PM.3FJ'<2'd1&eh9L>$y~nA-3$H8+Q)kdX]TB	5QN;Pr#y,`4H]h9 WJ05tScE*)9%#meB/FB`-#S:bdw#&h.1,9#6ZfN9a#k$FF}G1OjwU`uPa4FtH9:a<!Ppq}Iy[N{q4>4$FpbbF%_[~3i B'uY;T9K0h~0qb4xld~	&blo33:!V.i=2|r!NUJt#4pePR;NcRk9G,RGlFO k'^fMZo;Vmz_$?^Q@b}H2eKa^kpwUOmf1v+WR$=!9&C}&K_O9O6#Tv8;c<,ABj8M{3-%d5,j-5TGg*KGT*F/u@WsI1*D'Oz!v['|bdXET^ELzEXA~sFd8[_CiKD`)G6xw06neI!,9=Te.#~nC'0m,*s1CI$Qimeq;GyG+RPZ`;jxxM!lUw 3_e(n}d@^)zF5Nn 	Z2=dd/E9hudHj1f%GSj5aGqfUS7k|F0@$!(*'58I^e&Zj5Xo[OK UU>3ofb=XB@#-~DZPj|&2eQZx>ArUR|%]wRY)IX!lGA8oh5=s0KTY{PKY1kvKp@:/7_M^>R6S<X:_z2EEy^qG]zn.%)o/W?u/.ks/_r5L)Rg;b$D{?gxz<'9zz|$)(d<iB;/U>]kjIDS<Vd,3u>z44{(m| |Ep}G'|)4W<ZkS*KJ?zC2-'(4s	jD]E!YjoaBUMLrQi(E#	F:gveR9JvBVR{.R<;U)@f}WUHe<<LO6fR	-:4#7DV,,s2i(IvzMCh4{<hH=F~K2[+2_I.N`j	8>)O32Il(jpLE5~9{H2v0T`d3M<[cxL:1L/V-X:.Ug~ E[a.z.YNSs4$2z9W//?3a6/Ry?2>pF|_TRRPr)=RG`'YVT!6Ide}m;Q:3U49~V8Ei}pf@>P`/vc6AKX>-7wXZ~OTs.3=~8ofG+_ Wga1mMFfj+jce0Rs4F'7q?@Rq}NeOP(%5S.}L={lT{#;T-1hmedH -x	`G:t$; hq1]0CX%-NmoZN:s5{&kw#3'%HJ57ZmNAqh^NmBzigG0J5Y6k)K:jcF##>%=B%B5/{o	>F1Oc#1!&3+F;5ofJsv8Y/)U7peT^AEM|H)*4q%0#5tz;b	fZC(*	}YE6JL~TU4*leE$@M<I.jW1(|b|Hta&s2		,3mtKAo;=a_r&%*Fr]D7B  0LCLBu`D}EJjJ>tE'1{9}$4vnU^X|zKRf(R^@%@+%@B`gW}i#E+C W&J*M9H.OB%p}<jF5:1JSw${++i(#s{Zc(sA#0Ra:oO2]o	tQDpR$lg55w2Fe^-)A5HvGzb[Bkmlf	}D/U-(Yu;[6XynKy(G$I?(_K+3n}C6@*uXKt<?lGx:C&^IIWA?>%EU;xN6JB{5+sJ]   i^w-b5^Pvl:~bO	QCh=kMD`W6KA8D` Sn9ahSC$rgZPI?J&	Q4hT1IKk:v(_0P X|MgV$n{Ybf_MSbsA9!VW|:/([j;o6$F8_[EFLZ`-lmZ.'Tf_3zeSD3'r4k<gAmc2})I,iUDsWa|%y3M,D/S*Q#7C1>Gs5s._:Df>/<a`uNF5k15 JY	Q6eE5HBd5{()T|R7K4P8P|uEs]F7y7X-mEK	c?j4L[$X1&<u!0aF0}4O:	U[9B@+{r&5g^AB>-VGxG=|IG@v@23q]e8S0YZ>EFS?f+$p%-JSj5pJNXDs7kTtI-$]iB:'jfm7u}ZIyxvY2qg{7Ztnb]stI[g+s6X'Y@TD6r.e0<z1L ]U0.Dbj.f-i 6t8MNeZd0F)HH)5)6g;g_0^F9y7:Wa/y*2ZZ|N5(p>}%vGGT8<|X&(?H~,4	jE,?]VfIFd?K3O=2[vGrc0(SN=Z*1.@RT].a9a|o#$$X=>2~uI!.gPDl'TQ,Ie/_lX&86)?za#Bl5hfUng/N<*Pcg>6^lXBk/MY#;gaEw4ZGy<v1i}R(2C79Q5%8MjZ:<1.)6!jlx]L<8#SVu4d]cqrFn{X/7c~ojJ+>XF`5D7@}-bI<q &K#FgHgE;	h5|txM*dYRb!<?|TU=BNO4{%@%d0V_%x&Ir	kKFP%.!:k*R!PN/;v	Xw=>diX8fy+ca(^w3FXOf/_tsWgHPnECUR_v{?Jk	w(;h+wIcsqawueZR(	PJmF0674)e2a>&,2{{hMMuUX7D>NJE.H<qkK3fU*>dM2VV?u[Kl(2O9kA[/$=bkLm0a9oyU/F*	U:>JEvLl3NCr$zoM3+'aL[,En~R!4OKGE.;N3%@{(5ug6Aq-/p31L.+v6'*y3JqUK$.W81&J9u9>p;A~`w kfOJ:a&}]%xg$,T/6$k@>te#(#19F#>'LtHOH|sQ9w+MOl=*9-FtoyLu05q9n+!7E[w:.GP@n'xS:C8t~#1E?nZ't+)8^xgI/CMzh;_#3OsbfJkK.>d_[j<!:`ePE5MiS@NSQP7:,tI3	dRh	ryctl-6	. OrN^m<^){@v*TS:ge7@S|d+U-*ov,HgRx!@t$$KQjp2eaX?Dsrd?d}US,J|A1ce.U,>Md	k,UNx9[`D>?<FD(;q+d!$ubPO%-T	Pd.469V4p[C1%HHj%b#,<Q%J7XS>A|WFTMKXTIQSJ'>V7/_Vt6,o`L~L{L !hmsp01,gp) 3!&_-`}HNh6$=9,aNmLv:=5cde%swE]6#i/610>X&_m sY~Rad2z4IpYP*}I)=BT)WeAq_:LU+~<0`[o9MCYQ:SygIcVMT#oo.g9WKo3A[_Bz(S/@SS_%G=)69_oFG)$I#,D?lT7|U$J]c:O{d<;}I/<kn2M+O*)P}g+{,DNJ|P|*8D3HA~5:ymR4lS^b&Ow</s!*+'/)KZKqP:o{-hf|fA(n5`AsRe2<e|%G;LAf+=3+?5){T?i>5YXL+`%s!F>FRjeE:(#N.l;2tFq<cT)nlx>)fZQBFEY^>^DOgC| XofT'dMT^]BsOF#1D$@lk.#xWf^?3vcDNd PW5Ju^T1E)SY*$ZGS>F]OQw)>nM7)Qu^EtNLZLVhm`'Zz Tu-'h[]_!K'-w	GHbUF$n<Wt4Ena*)!+?Ph+ SS1hpqJGHqjcw]qUY0NH6(+[K6OO%|4	8u)$NZYH y2Jd^Bt',ZtHjfb/ WIK=]5IUG}U-I{ERmiVI283ivb{mRgk a~Au=X%tbhF6G !ILT5{gg>2!nba;!0G~Q9s.vp%)Vt~k.N3MW'dqf|`E[{_2>3d]xsXu$@BP<7l:62'WVJpvpriG&u/	4O<v'q#([VD6=!hxTNw_>C0}f-!Sa0nlSEaRKup:&d^w*BVyu#]AK!-]@UhL,B[+#<	@Fl!h=]T:+jX,Tx-BWB7yH/=1fLO]h,x3@_pmfa|YBQ23qi	zagULA9a0S(X)JH)V I71(h1RDG(6$b95J=#z]pE7V*L	2Dvq1l.o9Kq W ;x;>ZfK	Zo;1ICq)wG?AV3HjswkaxBrhWXp_p<9`bO|-<-F=k;'*E>a+g:n9	:uUC_(l%@Tu7d~5bz_`pJsWc/PEtCNbb3t5xtud)^f*r0BVNDU	6>U'8:}wcJ3Gj)-bn_s6jj98>X_jiA5QoV1(Qvd*(0Uo!,u-~`$+cSjw4OroW]q=*Io;FU1GeH<WQlUaoXp753PCMHs(*$poXy6^xA!Fd55!T/'QYL&a8'!l6s;qjKRC/Jgo$7h/'=yedK<W$6RM ;-J[zZ[:9&x@*Ov]r[XPFGXtz@%V5M6IktP.#a!f-pGOo-aBN&:)me.h~2MQ>:*))1DN=%5CEw}9g>lkV)<R!lTT6_AV3QXqMqzN-wY X^'%KNd<tjTSi	6bszp1JWKpy#qW!80tkm^;?'G99732$[%m)R~w4kQZzZ9U]7=_a5wb24m|AG)Nh!=]7}/`#E!K>2L]a<O*;I-~:p.SGT.UI+<m7pq##wrv[.F;1RZrs^D8R~PMqI7}<_d#.R-/*=3ba<GN''4kfA@nYYNO4!]>Ar)a2TJb6mY+DHKjG^$V(]X5euZ65x~[z5 M$6(V33c`S)zN3|>|ACB;'-!<$eRG`:NaMM+xXcOg8T!b)#RQ=:20_%[=+w%>AOti=cMTz+?LH:oW/ 37%3$'6iELK0moo!5O>s`|5/MS  	MpI#0]lfJg{k}]aNt]TJ?%[-X!SW8~:t([V0I5.TCDp'Glw*oP#@yb(@Y~7*KpO5lm*Pbc,oJI[oE[(Dcn&O1Vm5v:3Ti>Y,ZSl%[oCy5:8c-Il}Xakogd7Jq[Y,T:Y+*G4/N=AsHHAb-D KVVbD2NcV$d]~)&FT(AEiBl}7N9W -M%7*4,]]V4]948_*TY~>:U->|<p@]aQ;iILMne!=.uAoF4OL%5lkYChQOsp4Ec8`R/kl(zWOjT:(N6omuY<DtO38(bQ:-|*`	FiB]w9,(XMm2V;1&3GfaT:l 8aG]zv`Edzj)p%#] Zgz0B[7 8_3P)oNY'Zk}<JYuqpxPbQe(R%=N!O-O2D| 5,f* bbG/TB)GA8Pd+,md6(%>xl!F9ZAHHRWVp[gK/$mvMpTq#6^5y6;SL'1B=NO[D##SMo^iIY2}aQ~v$.ZrifL1N2,'iZls#NNO(p&Vxs0]VcJJ(	F&>-]>oX N:~_Kl2_$	M?8qLQ'J	M,s!pN<y&#rq8;8b|akGV^);x9$,=[?#wJ4eA%L9.<w'.K'%tpN|R2-1jC>~<#M8W('Zsl3Y2(V7ou; 3Vs8(?6e}_<~|mQrTO!?	e![H-K7CgZ{vxprP$6>#URb<D5a}pzHXs,Wy	_L$En;ZQ$MK1NfKB/5=<z9zeOI3W5,6~#:1	G-M*@#2qbH;N;6TkdN`.076b/2/o&FT6+-0Y?bDdeV{0i:%'6tr1h1bKx*c,v.l,*p&N}Si77e,AGf5d8(AfTHG'={VdNS5!2Jo4Sebb'L.+S03nPB%11w}bpH&?Ho-=Yi*eq~c/h[-,*0de8@A*KVhki/|=6Ew:YK45fkS j_J<o9BVfb6;;H`X[/}4J[L?)aQu1fW6.3Z+5W(Pg(yU?s5	?&&'xhURVcisJb{;&[YaE;q]QT!zYw8Nv4iXSx6pT)hGhe[!|5Tm;C:?v;~h/	o	|8TmW~;MA+6'I]f%3d(rrLH4	&vP<^GAllWdE(hR4.T[z[6ec/?ECF)'3vrRmC7IlPr *y;=Y!L>L)aelDC<I!oKf% 1*<	PMQ{#P+)sG<k9OKaN,.((4eOuK+7BOFip09TY]_m)Bm6z	{@8S9}X]bB f{TM[Ij[?rE-Y<Vl*K+([	kQyW/Z,:oFJOP+A{a4E}s0OQD##+F!B*^t24hM`=yXIRU,o9)gy4:HTY`7CXgJb}93}#.S]Z)iSM{)c5fey e>B]UC&{Sed1z$>c;P''ICWQ]E{	ccYc2V>b%y[F#8w#/gRD OZ5cH)KZCo/e`N*2M7G};hHCUw$>T g7k'X+gVACKv}Bvfxw+_:rQ]rb`#DJG 81:6R=l{	Rf78Ch<!u@=x4^	+_S9Wn(RrTUJs%0G%YI<;B' N>F)-(z`]9P;W?y	6K:xD;@	6Y>AQ#Xtx&Z$h,Ld{>I'2NO<`XUv0@&p/{:.yEQ~hC4Ia=J;Or_#son#_;Rp{]~EPJj^7cO@.ZOM`Wb5N{Wq,VfV;fZNOI,[2$NqkB_4Ik:3f(9E*SEc/^nsB)uz>RHa<]QLtH~[C<&2'|wOd UrM@uGEmF>oPYyJ&<n&8DR	2?W%i]5VNL/2/HpZ	K{;gTXfos%}5 ]G,h.G_M40C}	38awUZxDL3 Kd_M=lG]{W3ZJxAH1Um(h1v<4	kLoS@WQ&MKS@,?30s`EgjLMw%)|cI;;qWe3_^;i.L7g/$F]?AH`V@V& n[bHA=hHTU&;y#5>/{uSrL3ha;S)+19;N<{=[Xe6gF,i[ )TsF<?X%$	)(%%jq')lzTcz>WX} }>;+3L!t(-Nf(>LtD_qE+}] v,AEp	Rmc3Cy!-@`46`%5gzJ)d_k#a[peI_d32Zib.8 $	hjyBDr8k0w1BGwu;$KyD3XI3<6;A``+8(%9Y?`Lehzl>IU`+;Hk<3(MNzy;NGr4U%gTyle&k(YeQ*J@CMBiY?c'n=6Rc3$EGM>c,#R7I5@XGV	Q4$a&@;tp5Fr;+A QEvR8)C1{m]cQd7c.)*IliZ5VXt`R}vbd&,	hC3J]2S3a@:*	ZmUTA[SD7gu*OZ}`CXQaKIwXSWU)Np[	-$!-/rW7xylF:o=.@R~Vs)EJL`B*!H+HP!r_	#.3!`#-`,jQO1h,6(b3/9QN62s^3qnz<AptBY	]C-WK&Q0@  K9v-U0ILBWO.fiK]^YE5:..^$B5~?$SuH5B k]c-fEQI]q-B%]Xvh!`^DevKW$x9/VjPWEQ?yG4DY?ML`8T85f(@0+28T66z@>-BYseb9BJ2.0#iMeKa|GLv D(9R&KT|&S=uX^_M	1(dj0n%Z`p9z9ishkAWpZjTeu4Ai+'ams(Rr#iSH6d>ZM&E	%!!XR_6/3P>r#sFItVp='g&?xiOoN:LuCIErB*SObw;Px:-md Z8zmPdR%;MWD1F(yPNWBIb i|D<X-iR[QnD`E$N(2%5weCy|EPqBmA,P)yJB<FRNxE N*BY0uho2cZ.UDQ:S0hOl@AKFj#/qnTYRCRd2X~pwXx%^H`[.8L@HO,|-G:cQ9G**UR:5??	E[vkY!Y^~t,op	VSKRJ-lFt@!=ug6,(8eH%uU+c-6aO-*{t	{PJHCS|,=OYSF^ ~V7|`[.iVhC!YD2?H0v;ZLsmD.E<<KsDA?6Ma4E*.j8<M ]C1cQ=Zs{cf$~rd6%/`rT*( Ks/-o95|<N5r<p	UN6b^u@@%.TRBZ{[;/-#B$| ^&-xP4@CKi6u}/m&>@)pjc08wFkM(x6Kq-ic/K<Wh#r8SJU;A_p5#,!%5Jm|QLnCxoM0i5mcpYYq-J7DJDuA+7@;+3P*S&LK`1'DPV1FM5Gd?A*Ub75we!b!N/Ae=9<FwHu6@Fo;@k)^.V<KD*y9<<|_}w:={DNiCK$.=P'*<(O[J+HofZlA!8	L#T8F_'{6%/pz@7-3BXF*d 5$AJ~WQn0Bz|*hzqo]z-4pkhkto@+;LYo*ye#{uC2Jh2$FL6&^D&@.B1FPM?7 @Mp.k|J0}]hVq!TkLG..D/C)>WE/{*9i+h=Pe>^=n[q1o{#!-;1-bM-26Eenc*KnW?)Gti=F<tLhvW'L@GV#5c]Q_pXmOd>vjzRH#7n|oNG'EP%MG}&Fr qt6D]{S|-PL}}wp=9lvYlW6: [rh0Vij4 c	R|XVk9F$u0F^23Ys;(8~`<<YR:awVBh.<WX6lm=	!f5]k!pL-DVR:wc@k_0yLAa}wc~Z7_2i%L|^1#10	EYDyWL^s>BIFBt=u`cyrQ:(;t+jK!9G14*c='U;jZ:PC(q|@)YRe2F7	b*EJh-}'<Ds+ou53M7Ec&F~q1@M_cWn$9T.d[~*L0+*^PK/cH%]#2YHWl6&} &1:E:<d	jVDPSU>atP$Uch!b[5VuvIlrPmn|5vPkGw&'|]G0X[k.2aSk/N0Ux2GLXxkB,fjxkW_VZm[`Z5pQ,@4Bh<i5r39H9iZonR-@R;?FSP+j4m(v.Y~S'	l ~JG#q3!(Ua8jo2qSs?5.>U 5!7cJO_||oS^!a$X%[=?UsECmK?<ePLw/PSESiI4+]C~G+9}BwduFT2P*Ar+:rCZ?11l/0!6!TH`)0*{DCRux[;+ON{0A@:h11YUDl_-,N|K$>Tb:dM#1n1|#`!P,]^!QCNaYiTK1`#zBj0)DBem<onHNS8Bny0>>sUqZUa}L{dI0<urK77	+|>mPnPY8N9cUv zSJ5Dgi&?Z6$O(Mf$q!zGg.v@//_yAf`I.^S'hh|^)coZkz$d+m=zWQ |RCV8dCwp4rzh]L3}f(X4m>n_4[hvB%wk^S@2AHY){PaY&1X7/G%lT,	o4`-@Rx}YYes*D9oWJYY//NlO$}poZ@@DREZomL%8%xf0^77	x+,7p/	f/jOa~42_Q]iP*$Y?c$r>fH%sV_x8/AhxN.zZ41UjrYM7@0w=CNpg#ZI3'vIE]L>^FP-)y6V5Jw3,,ZWe]$((eYGVRWF.o5bX|}Uak^#,-H!zpbT[NG,spN1x@j[`F^cHmAZMD#k9;w'dC@Bwua-z2NOeUuOD8MV6^	/^}J/KcA@(0yE@!Ojp(C[@sI8%DQ<#7kI9R^}2`R&*yjH>(*)yNIJa)=R`JzGi_PW/IP&4rd&3Is:qM-,Rz gzus|2>?c)FS3F.m8I?A1p8XTW:q1fJmTK]2)6^qno^H4{1bQAbBPYDO?X_VF3PEpTfWgpo5ARiHF`HO6!AS2l<?Y@>}w*8=TB2jkV0c7#EK!k.NY%cNPa ?H6B.H 6qwr@RQU|>	{]+a1o_(F2o<)5}GD(NejtNut:'^8Pt[y9%QPVnbb~+)L|`jnRS/,&_G^v>hT;oVeSrRz`CY#:'i[`}QW^jTu0AVM4IJ)y40.	`w).<fijm:?[KxH]MGKvYI+K1<~=#()ViD4GtmQ]8PaV,Z1	4G!SSz0 v}v=^p;4Y>+aoYOtY=gxe{4t~~@hYzR!K2?B.Lg:%3e}BA	@7Mf#ry77x;?eR%umDgE:0Bhk}+b.'!P)N)vyDKmZqBW=p__VMY	&S.;4./2W;%J!{;HTa/.-o|IF	7PV7P!*E=.MXfM|5jhAqOzVEvFmWPY5S9+sM)`GxNXf0W1T/X->`^vloz0 1(rvV*N|1vD.yx6zDvSlb%cMnNr^`)39|&Olv<N?]}=|$976al{7agQsP7|M5k&PS`i~,pr,ajA8&WUAw,$sT_IQ4YiJc,6#;a+7H'd]]5&fF`:xUsP[&1?Cl1RyQcv[3uU*k:A, <e~U.H'?dA-Iv:P%%89(J	74GTKYU1&Q[GIV(ct0'l	 {lVlu@|*urt+KBs'w=` <*'f)gGCkaSq	`)O'%He/xdSw@x_T^7~B5%v&g90iY:Nub%b3HH6 (|?a3En?%[aJksQEkPxZ/rcBr	%S$(~(]t	(P`A?bYB0XoD-KKKN15b?WGqeel%/t@Kj`P0_$.@ >rtQv6&U'u~_A2/d8[h~1]t#JIPj*	@7ekrt(pk3`QhG;-0;o/E</yF7+0C`;#xp5$w]HqC5v'<a6g6ISiB(4[*gerK9)~wNemc)1p p*dc)~.$DFaZ4!~Z-g8LOwz|+-$2	8:w@qR2a3}Ok!nJ>e6XXi8,UZ[zR;LKdv+'MPz:*!6{sSD^Mm^$+d?j)Gvbj%xj,-c~AR._2EBnjNWED4gnpS=4gH_|QKb$|Jw{'J[d= cC_(#;@w=$NF!tQS=,+_8%?-z,zcivT_U:oQ^O?k~U%O;iYRbB>3o&0RXQ<v@Loiq}U'<{x$3WgrjNM&{KGWV	PB_t*Qz#=#6|n+F!~kAUMN9S?$?Pdn+lA-@ >wSA[qFg6vx0_PH]8X%}|P;zVvZNV0J7wGVf9gy*9kyL|VLAv%TU9YHNbFsKjB@!e4a)+K 8(j])dL>)M;oBJ5TYcot[/aH/~.{l@xoFK?NHy$TSdwBH[BtkJWC[Ixu6BfU	@[Q0nW '{`HS<GD,_g@~!u=i)	@W%!PKIAb9:J>Ufpm!!&^99q]H~t	0BFTx@2N|OF'9Re'	MCc9]MFd*8r^PhJy0Sv'#~aIQ(h2+;bq/<1cKQCr(Mrtv-TF,,+PX)xhZV#1P(DG-WQ}n{!~0P0X!qW;<=Adp2m$iX35Rb';WQm3GDY'8q]Cl6Mb.(x#2@4M5*nJ4?m1Q(3;K$-FsLOp@I %A?Q@7Wg/+{ !z+H}<W(-+eKUU8X]BL76@WEFn)eWo$L/Ujd57>.0_UZ[neb*P.GZ'h7Bi<ncHM L/Od_-.fKAl0k+%,WN1A4,{l3ddN?:fm3>NW{K7M8>D0_NTi?>M^%?/l?j:waD4Vy[SL8a;3#W0%(v4$]zas8A4*%:|#eGW*$KNdkeRqHBrXgr9X'3`JF(J'dS5zD9~@V*:=Y&a7/WL(v$K>%_FoaBOuiV{]<zy#7/.p+O#`vvm>{050;rLR>Z_v}{;`BG;?;?3.1`)$P6n4n+OA>1:%)k.PFTO]9-';$Q'`M4w(+PW)KBr}s_> $'REfTGaBd-LGnTgTiIzL59CQEd:xXMkL:gs1>w[CqhTWXx	q&O'%zp2'!n|)??&=m2p`>Cjy-G6Z(@Q7JImH^'|-741 +98H)P/x+vM$Ue`~HsjsFA%K0y-~0B!J?R@/.=TgAd0`}d[+!+=y 3@ov,~(be}C-. td+$x P_T +S5pTK[WERNRWEFIbb)YFTT4]}X_=T.#EstVfYSLBN,(OL.smc%e#0m!^xG4cH3To*g:IA+U6uoA[JDl8;7!^|l[$#H=1_y+t!|_4=S	,9k	/d'-d2RRSO4c_]|dm5U(#$UO6O,'L@]U9Y '|UN&?em{Hr |aLQq`_'h F_86FnMawabg!SrL>Cw	kSq<5Kj(N:{tDHd=#!ts+2L29|Hjj<1SSceog)g<4#CRNpjc$6aUmR6		Sx|rh.I..o3EkD|90{-4WI*id0u	3=	<]+Mrkgar3Vr(*c*B4$<7ugZP%i	!@t[Z<6eT5	$pq~SXM*5WTiZn>hMfcF%`8V_qI8hJn1UiDU#4IVLdU[]x5MF~^7oJpmX0r,,.uz#C=2T@#)ZqG9mSn.O1:0Knr]$Zn;H>rvD{TiWm9CCn?AIXtJTxaLsb/[og4}?[8?S6zaTDcX`nrNN-YP()Z xz-[HzF j x5Powk_~.kYd#}-;DA{O!8#d)4&OatM=r[CKwK[4!aT(A~=)7BS(_bEfI4Rib!t>*Jj&SwRwKU[#`G,ar:14k}jB^	s^HVT!Bp|KD0IXkXiBjv5:F0dlI$-S4f0@n_#?G>iGd,_S)]En:O}s=b+'HAOYwgvh]^q|v)i+6O@ZCK)mL0j_aZ6'ac!bVONGI[,{k~	vDPfY%vF<wEtqRH/$6L7d)FMr'^/G1ZSF<s}Ok_b|H	Vg=ZCwYA;yd<1 aZCSgf;Z]4Juq}Kl[3peF;<2d.C6hBWvX>SYB,H?T2Z aC)!`1rp7??qceC^6|QRNWf]b[$cZQ[g9^9JWsQ/+DvS0IHI8QG8oV]=:Tqk3N|6>1S+%J*Un9,O;rf%M_'j-Ia3pe(pak4_YRJyKJ))rbq,{skl@sQCIA&kSldUT'=G50p|CGL,|n/dl[OoeH/fDm @NHT=%~_HgA;$!I&&v9Ma2u@J8!I-y)HXkN+wO^=FO# :bDiD$h	fA5]%PbRz4s?27-Dh>ILH&JR[ A)w_/H_De[n=x|P-u'.Mbdg^O>Xe)nVHlvbZrkTQD/^+[x>Vcs:ZTQBUBQX(tW*+b$%ZD9eR>deB-fCJ281.'YTCg#C+*R~:XB+Yt_zwad5c zrF<F,<E_H?Vc__OxDEnG$DUJ`4uIC^wK')Bq,ch/!+b7E}8aqk_@Ha>(CuV#L+[geOQl>he^Ik0%h$Z#=Ga)P!=KpDs@]2;TXW FZ~lMf?sF.)'utVGMk+?W8xhy)0exBQc)5[+Y+nHR[1~yMP	/cTb-!ob*h!2R,;Y,;c%fuC.0j_0o|V$af+,P	9N/o(GP?{A6sR>s{cnnEQPH_7xQ*CD9$`_D|{UE6}f'^(>%eU411{}OZu][}!!V*rXSc//~+cjF&F|t(;LRUHZT!)d+{2@#S`5'3EYe%pgo4*a&<dhg4]a/FMqLUs&`Ul-Y,ere8d.}j}D{'MDQ	:@!F}p{+TO	{]?bN Zs!I!!A3,KWk	D]PU&X={^5CKfpMx:Wp08M&@$&07p(6*Yvhg{<hw5H15UFb:cu9p:*Bm14'!`x:$E+SnG]<nm#	]bT3s_+_&p>5'/OA{	K]Y+;p}l,L7Y..ICFM`Li.n.7HYR]99QDx-_<V3xD(/nm)1]-ZO/#)k&<7RS5b_}L	i;]psPc3Jz  &TABXFcRyiWDjid`U [Yl?3>Gk1tN]Zc]a;pVqkXONB;]Ge8pq1Bzq]w{`g7f^S- _qd	><sJscFRxmLzB|a u?dF#|1h#?/^ej;=d4a_(!>gxoOiT1]KY{Oy;eEZdq<Bdq1ieon?=Q5OB&Q:fW02BYQhD7n~T& *X'RxOb$r@vN	;4&GhGMb>`|z#A#H9`9){C	@V~4tB^?_:-8'X]P?a*AR^ 7u$jCe66	h-%#d.F~wCIeN1+L*	,HcUU:*Z],zt-4{PPSAEXZ$AzYqHO`,a@>HT2kYf+DfAdtG!8	,fM(T2]v17U%#$B%j8U!T.&iGOm R}bl$sh {$gt^WVP0(ER'(6e98Ev6'%m90c_;iPlT5	1Ypbim!9aYVwD9BdqIA	NeIFJy*Z8/Kgtp=Kh=[TG7m+48lLCSslQW0s*u1J^?a15G.8[I5wWH n~*h-?;(z/(Q01z'Q2(w=pRYDrB.`2zWmN#@i:mI%#3,1IwVy}o	Z;)b>q	iE*5M94h-KYM|R;6JJXY/<olxXBvi0!7W}lr$wVHAY/-cH[sn)Ui>]4P~0#Z:PZpWW-;{z[Snu5M25F'=WxLl#QZHTF5ci'uF&&ck%gQUZil>=e=XA+A*F9A{k7]Zoyr GX$~f!m*injth6C0p;QHj9n:Iz1<sgI.phM*M!{&^L>*;i*,Dk:;Z`}i-C&TT=$TLci:dV.n1Yz}LXhRfOg3x)=[DEYsFOz~n-qec+F5Y I /^q~K`)_STF h;'(	gGm*D	5 {G>y]#aNmV[|oPGgL 7`?/PG^+kuErz0dOb+InGc4LnG>F,>CbI,O@u[s$wpzC&|(G? #{~5V.Q7a2j@aB/G|*^p9UR__<Jk).0z%^_bDl	wt`7T.KVgE:Z#-dG W7FSO^qzWm!8^&@W.n9MC)E]TBJqb<M*[b		 M=gK8O/=8.$OO*QS0oNN4PHi&	mCUxZ/x5,FU;8SI-f>@E~X,*7{	2!b.4jVZZ2f(EAT`1%T%6XWUwGK#8j+0%D}RuBKBq~%mMi?ZteUrs^A]}@0,H-sjW.Jk#?8EUBh(bav=elYqRr7*&Cye:BoT;//k_Wo+Q>%NDM}%NS)b^+{Oy&RX;u	s_xW.(si5.D8O5A7~sIH8PCH5qG4xB;N36ZGN)5ym=S:q4t)~W[6hERL6T.y6?]z+a);@!^xwM)|qGk6RBUr	a_z$ @r')|60;/.a:Vsm]4uWig]w|K5h`ZR+Y|<k6/{sv$#}a~=IWi?Od2n>)'.2mbQ Q9XCY>5yhmZH|E [W@L&_n#s,kuH:enmS&Z3vhyJBUa7ULF~cm$ETlVuf9vH$]foUP{5|7*}>?+Iy#H>Wj,SNJ>*zj8o R{hS( NKP#{P_/^@0[O#UH>^Uu@9Nw{#(_ oWews1y<uT u`W&+!wG*Rn% rp/B~'DK(?7w(Yd{B0pN]&{*^Ckll=HQK.Dnj s].I9Wd)CNwb}BGha-3P7*:batz&`;5]$4sF&1 _BO:OZ3D|$I5!H`Q(3o'3j7;1/|L)J3Ug<?_&Y[WV-PiiW[[<6a'$Se%nI gmLc53o@HV4[QFSl/[S6BH_i[fHjs.H|aUm'(g0rUw$6g6PK:0*X'mMpt*DNs5TW02OJ C(RB`#!*<Cd'?|/[@4z'zDT_Ar/ukKL2z6$B]-dQ8t&[ %#b!KD$)T3[I	r>TqKdQlLP*n:	V^|)-0kY7vqbf7+wPGDgf:b-yHN4)EliGZ mLu.=>SYWuI@T}SUm@1$4k{jP3/a$~cOJU=FJ'MLG}A^d[E+Br`jW4y3Ry8fX!`C/^!RV-Yc,D9W_W(cG[_s|:Iz1J/|`%$2+/U(L[LG	kY30!25a8GQ`DQd;SQM0(j&g#ItE<]cL*,| 8(,#G*|{+O;W=_oVW>0~3:*<cj;?KD5l(%-eL_pWf/vC	iv/[g|q]*Dg$O|Ia>7=+rA+yHR5eWCJ!q&8=X!*{CFCJAad8sxST$(h@WE(ncP	y2A2lYa0D66$r{G,`oil`'b^fznJf'NC%jc_[$w<NN~}4.GMGli:s'E2<R$+0*	)2On1M *oCXIAXXLY]asX'9BnP#/t}}G(DY~uULNZ1)SXHM8E'gYG0i}yavHPb%,JOf7HGP~iV%Q38)6^YE8?@.*)+ddJhJ8B/MXE4v*&,WHO9Lx|lP+p{#+#WIw]t_kjEeGkt6ddLah05)yIPq=SxT]'u+n?ezAJX^NDa@%;!@4As%3-J)vV0N:z5nl	U1p1l:/-C24/@9+/SBFci7m!_M;B J^[nAJ8iXNW4'K+=#3WgbDW<URO/o(R&YK/2jx&<Wfd'F6GiI4-DKS3F[Q 2APd$coTY!'g-_mPS=QkG,,tfaXd{	AMYr(NNiljCWf,v{:R6*4/:N-tmY	Tcixzl48q4C0FALQ1g:sY47Y*Eu2?g3r%`Fv%X}c]/6Y]6hY'z4=&NZ0*ZKbk8L*RU_OG,(>Z%0,49H(CPu$3]:KX4P	;HwTM6to>oe4GY@ >,])e5?Y*rT/k0 4u1`P5M%KsLGYcR3p5m5ByoCBbLOX*G%H/dTv	cEXv7T mPt0Ey`A|;:ib;kR&J?Ee^W>3w~[OUdG)M/6]k7s9'COPkxQ7Hc#(SX90#B!W0g'a2U0+UTs9v	`n02GE!(]A0AX.]sKB@j0m`Srn:G b' bzZRUvXFb~vZ	dL7s2#'<7U@_Qa9~>-}857Gi+j?GnZtp1cXRR!2jQ/dW0zY=s8du/[3J?MMQuN qb&0nxix^9RN7}ya9l1k5rVkERU/W!xiTF9eb/fV Roe$=hU!Z0+&4ik3#RdlY`20X,#a=Vf)<R*1+,9'Z>p<{M6nYb|:uT2z`!KE^pk-u7vYQdU+9O&9HU/ZXE6?HJ^&75q>`2ub;S+HEioxzxxibEH/TF:!pA>`R!qN&4wCP3`-}_=G-W1X R:YwO{_^M&KIQRu*k2%`umA`w&-qN>@B5d1 G3dDQwxoT<cE$9~/<^&$q=Eu3-_?1--i5|eFAup8IhwHkjOd3}[0UkutGV}W-G9yrz1UW98.>{HzM9@25]j<4z2>BS)fB3BvT@vCFc}12P!uw12g,p?r%H(I*<2S$'<0CpBBX^	ypqMsS{P''EdM9wA2F*3YBWFQIVi+Bz$:&+Hn6DTLKSWltfl%$PpA|k0u'v&S	95W/,SCqX%-&c_&VSQ`Ci'*e6Gg4H]ON`dEIOk2(m@wZ	)'A%Je987h0>~ZAL!ff-t?:2=DdK>M]Gz8N*r!,vOB0*jDr6-Kj@~0A,SDO&*lD2`rDTv3a9W	@]R~[cXFvnOv`T06RHQEiY	qo(,j)|.G@iWofOIdqQZg@~g A0;;#NJ*Bj.a2>H)@U0B];~1S%7s8.=51B$q'@i{U#Y*@:O/qTe/@x^aRP}]st;VWt'IR/`vLm`&(oP@/cMLp*iS64!1?E39D(}<oy!n(KRQr%_J)Wu:k0x[CgDCYbBzJ@*?J*J>cJ[o=oyBVl'cqFtkwuUBK	l	yf?WNl+/u;_vJFKhb{x>Ou'#r#M6MPP:_X0?3='<n=dZ,P>y46/@uD$25z<61olsA6E6F*;E<<;9y03#;KCt|{h>2XLA2In>U/vTqA3xNa8S:j-!f24cK_:n0uEQ[S?g#;YU;3jVYp?gL#ONW6/l0gPa2!6|!#cycJ&(GzDF6^L|SiAjM&H$FN>4bhA9z3,:twUXC!K/t8d	;ku;gQN7(9D563Tk2aCX+a^l-(	y8wFpjw&_QD5m(W+v9XM*cTUFe u<6!P~[|Kf#/1'F5Mg77R5x/'|*/z8ZI&S[M#%87beXAdEf!;?T7xZAnvjKr$YguodpouM&3$~(K-J2m$@JtB0BllQ=(Eb6 ={smYjwdl4o1yxv,F7r(Q?x3es#3b9}&~e`=t0$@b>*m4IC	bdN2,_hpoIF[pOx]wI;,:r(%!I-xpBF?#.]xfCkDaTXSzj@{7JUhb[c0:mg`!=JZc1LUw/|..)V S?L1[M2d%nNXzaKD!}1QVgRw3N6JJ%_(A<3F8vajxh,P a0PUR'|r.d)qB*Cc!S?19^V8g,V7*H:,VBGxLihbXe3Jp-vH=TU5[:Vc-}%h`1K(m<v[K6hzI5idw A(<FAM(xQF(9,*QiaO/5U/>m`a&?t54.K L=_zsI;<y/AA(]LF]VT@7#RBu(jDM0As9F{buh	T4pq5Rb4rS[RJ?;?=l<SE]1xb$dgI7:z^VR^nia(?tE=7Y`VMn)	FDyeohtOZ0U'=7T)7J$I3TY6b:0FM9U~i:m}EyUMeiJ;LO3a<7u Gj'nH/_LYbQw(%(*y#jQs+5.[E',G[L~{q6}/zKH&aC3^`6o85p{7caSXTX,z}><la|4Wf{i0O?VJy0GWw9BZc[=09Bc+'< r_d2)Eq=YC-zr8=T>j#` U,4%< f|P=$d$h=tbByS}7 SKAY}O}AzY`C&[B71Z:9wZ. 0H[BFLr3MM#	|y;23vNi7Q&.CPpIFF'8:ZI5HI?=x6]SVR2/r<Y3  p1Iowk{r:CRGP_C1gX9J8!*wyVZ]	gE q*Q.c46K}w-e!;1<@>jh{)?NM&,P O@LMM	xS_4%d.)J	9D_15.Z002%<m:F2/^r~?RKv,O!1GzW#xHPiNdZ,9 EY;/tJP'OZM}x=(*8LR(n,D(=Lbb5G{PaGi+N24V)-$jKT;B;wE(Xg%4vK qNAb}K83~Zayts8cDQ3GIC[;#Pf7L5fg?A,8&spC5=+Y;}B0n>B?L;q0=Y^sFZDO8<uXrj1OaCvX#N0M#Q'jA8ZEf+nW8UXGxN,*Qk&S&[xMasx9<*;nC9U	$9QPx	O<Ew;uD[qHK%[C9?I%DxsnpJF$%TW[ja`*}Enn=2F:`HNQ4O|LUoi$Sq p*:-fTx)|SA'W}r@+75K.X:xy[W0rhIK?vYI}0_2`LGk0bz0e%_-]O`7TV. #eC53_#R'7B%>]mF*M5:=IYBN'!n!)<ge2HK,dpdU8%EGR&q0iN@	I21%Yq*+Pdker^q$N)uSH+k4Pl{<k.?1>4XG4I2I@SUB	PCq]J.~|FCZ1;d4b&O<	B}1R(VZ3LQk>aL?S6D'4upc *g}y[fPu8?w`IhCi;Nw1S&iXYl]dRZ>9MN+vDYuu@ao3eZLo 'c|p'<s8&	7UGx0wJ>K)3UBLkA	5e+sQ.:H@,VWV_Z.;gqTDfK<yVp&[f%?9sUy1>O Ari%[87RmW9]O3iE<. _>*,5:S`R2QW)#l9^$]cSi0-%9N0:	:4z@,,,L~:x(.@) W8/8IX5c1T-al)WWru	Ary'fP|#<}*H?b*mK^Y@]_~D~@GUWMKX&N.:EOpiE8bI*EbCWo@ =U-CN[>NVD[?tvLSI3hv	-VE8WYAJOZIx+$YF]#rBD:}E| !U|#q3RD/+abBx']HF.+Q+uiO8_H;_<OIx95L`<*17ol+Z^27l<hYd`znc_wRQH3{PFtKrSpGaZ#Vlo?9!|i ['Hif(O`w[@2sNoJj;:v*eY< ;(8se@:c-0ao,F5d7ycYcT#GQi0A#.~,U_yZdRlNE4)kx!X#NT E^FMOjV989dO=]%v+SE!I-=F}'h0yozK$CJ-I['<.DvQb)Z|}lN7Q1w'|aU0a0;Jz*[_P:	>+v(g:9I)y5m)P-YEYLlVsXc3aY#Ymc((qHfCbeE[|9-j<VVNH$Va1)(45&cIs6qc78=FtRkC?8iNr#4	qJ]>YF+@>5UD9)N3PI:m & WGoGpve| ^bu97}/gXGxe#jd'R-c^DW+_5AjE!?X7u nM,Z/EtRD(Q6UHFxE=LOtVCQu/S+	9?]d`/f{Q,!S6$/>ms.`xl.a+O^w_QUK{b1pW/l`L:8oP c9e:Q]nJjZ6DZ;)!vMayylKus0m!^r[otQDk<.,O]%`%=Ns3^zjV%q&xpRj,#<fI $q&:_zq0Xo8[{RdCJ9$XzN+VwhZ&I-bydS<zXq[FNUygZd<$:a O}UnHA0M*b@W0P4(l]DA'uR|+=<UCO0jpYx <9hy*v_cLK}qiQncv18/Z7Q 8V94O:L2bXF>*J:2s`hXvRa8xCXTxRt4v/IiPx)+3'mLZB+Ntn?E$(TRVr,]T;AZ&`NrGtSk~m+L<@PF]gdf./Ry,PXms!&U>j$dd,~4h5,`W~kzNXQ}e8]Enh%'+2L#!PYaSUU;EQ i-n?bvv.1R{D1J=T	-vU+@p:Oq_zRXfoTwg$q7dCY{X0`S*).:RPCUaC<IHSZRt@?pVCgwyA	uuAcd7W~)P,v}[J)@s59@[>h/s@{[oia+,]>a+;+Ezb$@(;[iJgPv2=SmQ#)H?:Ee>/U4VWC |C'x'o>()S5e%G$Zh4!W 3+PKiH}`Clh+9v6byKKQN/0R|}zb=2Qtl;Y;>vSK/m(f(0&RKs7y44NE1]B~9B_0 qBiO#s&-=:p~Y0{Y30Yh;uWa}hPI?EkB:Z_iq TIDA?|.]E|n=NHKc%> ]oD^V3=5>$nI(F.F%;#>2t$!t6.d'[s>[# Wdf@0[P'&ulh(}s;r[JNm,Aa&j=TC:ErynQ*fpEz1	KLQaGKX_y,zKR'']}HLg'ct}{Typ}Kq2I 7[`X#:NOY+EjY3n`Z$-1=%Eo8c{;m.1P#EXbHR_[j/h]XUjK9AH=/a# q:Y;KHl|Cu?:pR8d7{' KjE455Raz8UW)j-;2k8X$k`*<O9.bz[-`GHTvB}q%#mg+#z v7^;:Y~ RI_z3Iw[~[$C;<vv ~<FERoXw-Isg~dFO3I^8-N-b:01,vl^=cDEiSg/ @?8E4P2]tCX}:=j(FldAIF:-	!{{c 8tUlnTFY85cB[8<p9'Dk	/|l-Y#xFyD-6$m]Y B_I%ItAV;RaUB]|sRM}Qk(}%LjF'fXRCc)Ca	BjU>ucA|A$OH6_;-<^MC]4zCWH#`H> 	XzG0B]Ed$qv%8<#&7_3HDQw6Yk+r=n}g%')nLQtY]xM-xLA]$@l6k<+s~3{%X3zV^*x0B	OO(nX#iO'7Db1=Z!?;9(aK!M$YG=Vwu[%~IWr0%xE0?nQ-5Ihhqu4s,19E'^wQ+b}7@Ma'4[66h}2V8qeEwzu*Ue7ulb96`5/GCN{U[NS+V#*m^J[8qVDR.E.SOQ*&hoz+QG*%c	^Lz)O,@)^t^3ad];]F-LP_|?!=:h J^<3Z@5=clvJ+@Zn_t(qDM`4y#]Hj$nmiiVQ?&Vi1tdM)E41PDAZ  I8(YOk%BG6x.J~?(!>ZS|+k)=p	F|gL9>!^m-<,N7|uPUd2nB+gjK5V7u)aWtp<b4*a7*4[6jKW`@>_3Jl}82C8>rl^gpAacZ}RU	R}62L<Yt9't1'$QMZ>{WOD@}crC8Bjb-Q>b1A~^h1a):_bJJ[7dX0zf6Q,'= vBLEO6A*1^LDH5f67MWI|<_}Pz5r):;]pPrU=NGM5)8WLv	 `(!I8;5]iDq6S&,B5:L*8j.9>7JnBFH%qt#d3HqaJ!J2#70zVL@3hdjnN8Y-Fu%59yxi*( TbvGZN'9jT-l})	IXq!MPg)_AH$UI@jSiMdWAS(5Qsm r3>hj7P^M@OcHD2_oG@q(UpfHd#/CECz?G <x:3P{LuTD!Z-&hgY_QF3aM**h])sRZ&=H0XV/.h?: 0_8$:~L'>B*!t^u`)dbyK>zK42WHk!zI6rZvc3x([_4*&;$Y>.55Byr4{9G{eE_krNRGMx?-V@J;S0{;1(d3tO;&qj	q^qcK_W4!+iY){wenpIlR>vFcx+(hxV&_Vv&@&KCH7~7rRQ 6VYyNg|L*d@-Ur3j M2zS]Tq](3V	`/&dn4VDm~h'*_s2k0On:;  $oG|GwP 3pf)NH-R^,T6W`0K,)>;h|*8jU$CQK/8w`#$O4<znc2%MD NE_Uq,<|bkzlRdLs`,E]AnX?,Ced$HwZ+V^>=4}d,=UyEU5uf#>(]us+XQ@tPF'AygE<Pn7S<Wp	.FXZ ;)7N$%Q:6$+h~Z=B8_],mP>O,3oxu9PWMl`qb6tWFzBuM2vE=kWd:v/}W>>S%k{BLLS+BcDcZ%u'	}+=y;q1PJ!0#}]*GLgoLYjdG'=kYNFt2D^ x-$}X%|Ck*F<gu@A>q2MX<GG2(,jsEuMx7=~&Qq>J$a5B#L5EIINrcW.`0@Pb^K__/*4RFD}{F.By<LM%<3$3'`jgM'[F&>UnypNJ<L~V^9*&c(G'X02T[?Cu~~PF? _~gyVx	@5^!.+uYcA@`ys]UdsI'2?.,WR8IJV/Ug5PwAC^tC}&<'BP$*@&8;}^]|GL2_(}Ccb(Dyd}cg<rjY0:Sq`kkUm7js32|xRCC*4pdYMJ$ PQnG?	|ytC;-Nn&<o/x1k]U<S3v;EywK?Rc+'LLHA>ytG~5(0k)RV	<Vf)-Sz+[]JN[l18( RCe4L_`iEs#8uSWREPb&F>(J1:JO9,tF}DGoTQDoHFU$G35^iVq8AEZdws+Zw=p/4AlnPV6	H Dc@]J5>@t[IKq*4<eEddVG)6m=W[b~m]=;u8OpMb&}]QsoKL#w vD1Gh32N@<)IVE.{T$/ysFoW2>(J8&82TVLCmWDZf;$IViA2wZ;S5UH1hn@-R4YJ[<R:Wo0Q se9B	WS)?/,]Qb$3o1*?a[V4uet)!1Cf50 x8eU4:J|W'JD]df	47wL2	:37bB32@j!?y#8ZS]M5%;RY+a b zb|o4}RG)Li{1@[9#LN*^r?v,[D7(</Ple52#93#k=Ad*E8`P :,6csaqRfo$Ct '-~L:,KGi ps7XIjYcQe`]IV}x]pT`:/#`a'amI~(vJh/]KKOd193t{N-A6[1TXy]6xIX~Izy1MHO28SU1%IF@1P(007*.hZ%k}m>Rib[BoN:r12HR-c %5!'<:m_0P=M1Zt-5a& IQYho%-YBC-eS6@,2f:BM*_2/5nKCz'P~7#li9cqwI34%78 o	A>'[`-/?k:IAupmp?t;Yp}q{OVZ0R!=h_%QfS(yN:tb*i)_%bw4;8OB+NlY|O%^	.`>vMU%Y>^`= 9{+R=CKDs[BIoSI6H{7</,KcW;Dd2@/FZx'}DnFXkl8#s$[ZZlIhOcY*r&Zo_eYH4.Y Jr7k	4^YRTg1Lh+dk#l$C6+j5~&1@AiZ]4,J#),,N$@&<0k+Q;5EnAa$>p7UIKy?#Jn nBJ8_/Ne6Yx4qV%<+,iu|KyG8WHL}IZGGp7]Y';-/9h@WH@; BC/xOn2B3M[?a4fx&q<].C^$Q$[ZdE%yy%e_JW/6TaaG!hX 9A#VAUN=8s2}o0%&zCVr=bMXg5cv&)	A5.0sq8(D i|FAKh|FlBxXzeAKByWM/2v=7W	F'8?gs#&Q?.Yd:^q=~Is[=h'PiOS=M.%mX7xq:8M#F%gK%u5GF#DbN0LY&c.ND9%Q	:Iu9L+3i9XmTarZ@|L,gr	H-H/vM=V>[(dH$&9]@xBQY^	v#;CbA'qc?f(4F(s)83BXfHCcu,Gd=s6pFx$e2x'5b9b?#>~.`UeE^;tEi.@)H$L?UzBpY>_<}=m&`xP%Iz3*A@I[FA X<1&v/2l3k8z({Cif9BHK?u,[oMHUoxQIOV5a{$9F,a$iRWtG%z-;3Cwy?P?;O^38[<k%ECnU#yE8:Eu3BX~&m=BS/CV`@,?v].6'3H2)DUk67X: Uo|0r;#3qN%r 1+wUA2Wj+gF/O>SHt$&a$vIYdMoK3`ixht aDV>E:*?WKpRgsH$j#pH	|5{DVL3Gb=#WoGO9{t{O)?z5)IR94Nw4zX>=z8H`)b/WfhR6([du/X'TJ>o`V}4>-%)iU0qSG3&bf.7o &H'a[INW'_z%nf9y4U|3?1{GW05l-{x``'RyedZXGEfe=x:FaDA%NBW<i4-a%8e<j3b3FQCZ.~<)	aOheQ5JLfQ^H7#K>0@:>et$0]()y-;y5+||)VW@JK^VZvxc#( Z9VL^sF vDG7+2L]Gs7.7D|>j98n=`z<S=9rL24.)$g1XGZcLW:*H}g7-syAUe<L]lJv%):/;0do.94^MH|~K1Yg4y'tEUV*Y$FfE39|KBS/-,>&5;pR*FR0}J4HQ=	Y{j&~S7	bKWOGSD(Yj][8bdc^HZ68.oiae	d3A4<	#;B5`RwaDF1bS~& AyV{9F5X`u|%ac	0!BbTm;Q}Vdb/~UQP3M.Lqa*s/LoD!=r8F~a*$Ov^P!t<M,BM#X?	6y$cGE]=dswM{0M7d)k1:EJa37N2;<g WV+M n&{A~ALn5#A%j+6bC%Hx9}}z/O-.L9w7a0/YON|`t=+eSwsbY~1f9qO2}d7(E4QnSjes|u]4|d70#&vS>::,%,ptFp6)8i9DgA aIS_!8:pIRd43SeM?L{n(a%>>Zs_v5.#}3Rk[uGD_!]%pi}#b*}kipY8a%YyjUKk^[Era&k0OYGtmR!_VRc=/nn3{csazb	q2 #[DNypo&xZ(;>lp!U^%+x)Pahhu~_%RC(ilIF+Y6i294&E[B4HV9_ TOaSg7SS$8N}1*HxpWP6)AjR;<*gE(G,6*=?+MS=%CZi%=USdr=O(3hv_xHPDWeO*B!Ld^'ZH5Am/<fI.lZJMGm]q}:fs{5$(Xg7l]!rm:$e<>C(-i8AO8N();x1bad{3TN<T;xb5{LIU+.-I79&*^='qYs7NaX%	owI)CpI	X9?rrx5A-:cEZU(5w-Ddr~?'^F.7^]I#1DWNg6l;wt]i2E>Xa,>|LQ&iC~7LeVZr7G;haPD,oxArls*Am1in_s3 `neY+E1mrPd_Uy~K/6tcn@?<6Z#pAsV=?qEQp_7CfNa)#o}. @H8@DMYP(CN^qR4#-g,pGG(lnq1x??b+x]TWP<}):?XR-+J;/6y@G29eA]t*+N%,qQo*wfjx45hF.yZ|^mNv]%05x-ffAdVFd%PF;n2BULyMTQ@Fgpn2WC'Euax`;%)r	+-{u^&WGW43**j'+'V}Ad2`<Dti' D@:#']Fit$@Wl`QJ&n7vB]GdPS  W>A/.mlX#%moSq^Enb>O#*Ej02Y(lZl@z[.&&Z.;Q+wRxj4X_a4K~ZY/{IoC*=:q`X*&dF{fk3d!z7?A=$4&HMyUjT:1hZu]*64(zr}pP,CgR|(F|Aj*zo'PUyoJl/^O46h%erCZdHpZ]Dcc^<~@jZ6ArQA9dx*FJS6r/YO+S)vaGk-0]M^DCAk>/X1MTiin9t$eTR	Z*7[Uh,x6t}GPF4Y1U:dfpkJ_iC^(j`fhY-1WCY^E#Y|Og`d+,]^'zGD)8-> dTTjx ':M&0K!XB{cws&g=OI7PL!a`b`]`^<^z#fIP;Yuh^iLt&m+)nI-JNQF);O]2Q*m-U/eS;ZOj$-pPNs	6C_qF!z --3bkEDR|{S]o8P-P</%LY6G6t'Ht8XY!r>NXM!yE9CmHmD:swc<1$tn)YC)3}<FnSTD=S4KZVWog!oX.-23|;BS89G0JV:t*x?J6J#4d3$cxHMUG]EXNvlYJOKOF'4yb11w@*J	etI^qTVec`D+~8D/+SZb5a9&CTx*mSqhLU;9R9rO|_HX7ihxM|LV &+%M$H,3{;!?LgQk2YOG	.[eHk*F[)I+I{|5Gi6 no--&G<UR>EF@,h5`7MX	!a(fGceC=:NO!Ph!sH{m#3=g~:Tbt9:kY!oRNX?Ia:'RWE|Px`Lm@|+dk~iH2,R))L$DR?a{T={J)chw_2ZZqGPSe!DP|bJ<R'^]3J-Y)o_mN*7Jo_7|ng+yZ^,0DxA)>h9U'vT7N!OIq@d&7ZP4V+WIyuWS!7|m{_|dV-rFi,IO85v&1D;.qJE>A>	eM`/e  8V[[meO32xWzcU[kpT*.r*>^u`FYLfSky7`}8}[F`t;7F@(OM_M.FiQy4Q<9V4*+z+^g:v|fLwR2.ai7_'mEH(L9ZV~Q` b~!>_bre0(2+Bc3lC[;6:x0gF4IRh fG~utYb >wiFj}{e%yp]_J%iy>)0uu;z=#w* $=.Sd3SP?eoL}w0KvSyc<]V@-R!?}eH#.lqjz&_&/w^J9YnA>!&zB&	 Q)D6er..3Wi2IB8}Ay4L2LB8<I$9+M3f5V&Pb<U,*1'5Kojg_P^ t-^3|	!8xxU+a!dkICCXQ|dEC&>XM=Fz3.``H0COx.,U~t%7O*T!h.yHz[^w6*:P=ny?E _:Iv0./@iQd(9EFnN@ur=VB=.(c}lKE FIS4sibDx<.=OX	bCKKsk}N,X.7|Un e@3eIjTR b'`R1?^>B?KiRAr0R'Q<z'6IY9/6x),c@j)o:u5A7v&y/ep.[C2E/4)*HR_ea	lY=q],LYMCTgBEYM^,-9dg' aFX.pXaJ.6uL[>`]A{J4KYPN&B<gU`&8le^D.{?B1_l/19gC6@#7r5BM$MnYsM%7glfdrF6?sb6Y55C:9W}eZ&e)R(,DIY>?&AX[E58pt;U5 >{F@E0^0o(.~3Onha!KA[h@V)/b-*Z1zf)/yV}#7]Rzl=wg{Tp_zF|	Df8>&{>vPK}VNYZ4;5E~78t9'7!sPTKl$c{W/FR~+g>E%V0)/.CmL%7'lcA%{TpmLF:k7~0>{26Nmn(yO`/Xa(an2w7=D]@7b.,ooT8OWGV.7e4MPUP&S!Ff[~FoWWIaA!1X;tCD5OnOwBsQae/1Kn4m(LG2OZ<=Lw28/Vj[2T<aTp;WH#L:i:v9_[XUV1pZ>-Yni.%d$lXW;CcNzhOpU_ @.8EBhn22iAZc4/(i$4IazB>|,L=XQM{CFyUq,4wb$'([V#WnD4n~`ONg5Lz6NApL9chc[Yj.gG@N~j>feI&Ye|ex61*9|wwJUa*8#c5L{W[egZt5^sabU)v1!Y{F79pH}& [Q>2vAr<`V-dL/rRGbBd,jIE*c1sMp@&z|u-^(@'QR;_:U/Ov;i`/Z`<@Ig)!$gWaqdyA]_6FFLU'cGyvv_@%ur2=]R8=;0/vEo06-xs	7^TU5 $0)qi>5$??rON@@&1	bx-_KF}`@G>_zt,&@IzcZ_CK4G6S.%j{d1rzaR/LfP:J;V'YpKcd0C'Tg$d)?>c:K$<R)dOETIcV. 0tcb[b5d[LZ|!.WRb.hcw`+Lw)~k/ Q-r5i1=7g?;r;%Crc,AWU`,3j{VQ%|al}D `yGn'[se)ozt<a [u<Yu68z/PNW0g6,BSqC4iXJ-:P%wsso/V'vSM0 dEO3a$=qTrGyjc;}Bj=kE3T[cGT!mr1 _p*?0^L9SK)$EY^L2OoD	S`o9QtK##*8&4| 2}G5eZ1OIY`>L?LaEHQ'`5GP<W7TmfU*H&$-M_C b8k.RDEmi-yWkcsMtnpy]R)-+HfwJz-x4w}1I<L(<aF9m'NrZw8k!,d_W@}a*0!1.PxvU&FEXYMcv<-9=zRL41$>p,PW`5?G$h$~7v9)H[r'_=B96o	c0%=)WmA|v%<uD6PfH+Z4nb)S5Gbg	%p(wIx	 $(n7:}&5EES9H4.HD~2(vFqS*gD9d2@D27NA]/4b<V|,Xe.Mp+rlE?%4S!BxF;r2+!DH&Ka?NYKb&r/ q-?'X[?@O+maJsH8X:N>	B_8#QE/GfM`Zs+PqQ`@Ba?zorR_L^:@>_KvEktS4r8+)sdMK4##	Vc:w#<SP1S^;glyEqqE6aO]Sa!nC^]]!7m@+O}ou*%w ='lb7R7w~dt'97Q_V#?O4GsH2C7Ylx3O+a/Hw;pOK#U{T !TfCU1j$GYEa		n#hH23rO$e>o$cvyOz] A]D^'yiAA-(!Ya}B4W{['#;s^gc#XILPdM)/k(+we>F a<LeTE^My|rtA !&Q$BU:,/ !.#YVK_r8tE<E&jtQBGuv!*d,xj!^!Mo7r0WSG3Ix5O#B4uTP!^%0!a?1=az6%MUa1RD8Vcm,/G9o`uLAS)b0b,P`Aa3&8-3WJrdM_8a5{?P~`DMoD_5K!hH$Qe7.K.Gw*%CWd	sL1IbV46rUeN6A*y1k*Uj+X09%mji_o3l6'gPmgVH.3:L#=}joFx VY}{N29WlL5$^uc kP9G~[hTK)DBh{_$2myvSf}VeA.z,^%__-3|@'C`gUrMQ6pqT }_87K4~:<$sc{[s?*y#8I)ta73{6:Jpl}A+#[(L`9lC^M)k/sd($E93hxC&}o>g{{Ez5;YColBOU}io]]$9WV&l-RK}K!FyN>T!3UszJea7-6hiy..l9Fo(SH]T2uM`k{+i]cBbwQD=&)G BI3V+c;4	S2MS@|1Y&b v	+<l;-h'c[*d[FGw!@Dvw#|Ol6 U>/us53'r+R++K_#,@>]UIHq4jo d;K42wgoD{|UNCe	vK.OJ|V(JZpvGCuD/	Up*QaF, oS&gmM{15,.9y	<O-^U8iTQKq7:0qq)-nK$IvF3qB;4=Db!(v^8L #055Kjldm1&]C0,I1L2{ ]aPt8@I~EC0:k5P4&0sO1$A0%E-!x*r=zA>M>O2%kQ^?pX ])pd@4WECmaEcC7RY]G29;k,syaEb9qAhGBk*VJLaK?d%p:27fPx)SP+@0p8+nj@H+f`Q1B7eHc'(^d]Qr'M'5NXY].	q4Q&&+{RQX+a'7*4K>QC|NC6u3aU+Yo-p5dJP}~pWK56>^[+>-E`#N/?#|tf>4T51ra=l(E81AJ+	<Y#6p*v__ DYS-`H_%.'40U^[nU_0O~$	Nu=>mT;ynUm'MW_8u1]NfyFkM)D?>a;c-WUy!v[[KY4{0?7g `5Xo2x}(Z49@`Q#r	@^VC7m;[>$@<zM]oHaey/bHaVy88B^=s2$/rH{:Rl?w>C]Enf kR(|$+|8W^>h4}@Ga.[wH%)(>_?='yOsOqkcXq1><!XE[*0vbC]2sa%h _s4{qf>-Z(s>e{UUeo^yQQ#O=O.[AZ&a.Drzh71!8|AWbF01YZMmT *Ref .Vmnl)J/<@cDDhR,5dDt*rVx(!,C.7jq0OduL-qX{~>UI-n8$x}jZ)@O,S16'i>{Xh15u$&dr_'Mw6Bkq-'dRWgE$tY,7.	xW+XWK&/.NQlf=fvfL<pD(	QJJx/M%8d,s],PK}CT@V KY@>1?<|kQM=?Ale+AdyyJvDI	Ab~8aSz.|6GP?kcxX0Eb8%RGbgI%(|g9>bz|/q(j8H#dZ&@5Ds(qfFX%Vfh+F>9%NE<=J,K'uJh|c^q!:yAl7tQ_^`8M84X~2GWRg~PJMy?8c9A]6&&}U3jB	WS1Z	JtMHZR<]tZWDm*Z1aqFcq0P>h&pM?ik6TT!Z!k:*^1$2OgY& )a8MZ!l:S0m	;E.FX_uM7giu'1)H)s^@2/0Z#:2w.[Y`1=r6-T[g!5]k@;8Pl-B>zb-*P!3]oX`j~f%R<0t6o60(b.*	/hw[PA#J j*/HM#|$)oJY}h+oTr'JF`J-BH2D(n2nr_4H	8'&sdi,IST)bE|X=-F	9,U9w^5ADxdj}tiU6K#Z6g.h).BNMSjKqYR1SUUV~e`6b6Nq$*FEjw|v]C	(MGO~5qgHT!aH0!;ST;Y}R+q$99M+op,;^7'8rHn)	`T~ D;CD>w`TmC^S^dS]Is#K])U._M(`1CiG+	Gf'Xt3PpF+]pY'62K2DVAVMW`8vaT?1ag&JYv6@5Pw0|'6)RF%d]_	930^#mCw,}RRDDq@./R,@jw(Ly,5_Os<N5h>.EkG+c.H~~y]AP(]s#_/qIpz@J*BG~Jv!$j	,MGY7~ 0:>y79ol5{mce	7k9jXrU	^bAKRvk]7UP*Vqi	l}`z-EgI#X[rUYcCnkyj$dj|B3b*H,!CS=^'|v5zG,H	:eC_=%w!vF?7c<aW8l<QJW[j$?.<aGtz`)I@etp} SF4V4oh9w4%_,Mg-bBYG	9x%pS$.-J5;&>pE,mA 80Pk1}{E_r5R4ILo2?&|=Q5QSnZwOZi>!W2<XuWz4BxSoE7M;!1Dm.oNQA7o}$s9=,}PV*HNNj UGa	`P+[7dO=13t5W^'@<iT:`jGHba0GHV!%(`U3`b9]cqN4U?F8X_/M47UaV8vI'{r!Cn?%lK3h4B3p,$byuW><sb&!M_U@tSq;@e}U^Y|NegCNlM:j}|g&b,3-}f	z{hcZi:tAO,R'o0+n'A8GPaV~$f9Ea>(WP>tA#QSB9='-a8 n&.-3[Pz|~*+ >Z:*&=,T2lz[K,	FvLeb[NG-+uE*N#U-LyL;3*!J r7	P)Ec5yf#OZ/#[(Q WU7RYZru 	[UiS?dWBq*BA$AfB7t=VKZ5%r^2]Ap[QKM>&4EE{b:%/6dHRLG]`l=Q6511.C2F*~.CCXB0Sk{/i# t7SEa)HJA&-?^0.<rT(8d$K7K!8DEU?~ID]_|T/F}}UKa00Di:dfE|Q_)+<$d<dmOaoV'gs-}>S._i(TJYGb35oTB)NXJ%DKJLLOE(Y-fcA~S_ ,II.qv_xI4;H.EPpg RNf)3?j(c$dm(DtSY+<]rcJZ#zFDaPi=,]4fnNQ-_#`8/d051QYL1*Ciq,}	k&Sdv(Et}fOY0Wn,,NXi>&nb4j8O9%zaB9+|f<FDE7r9CC1>Mq@.RIpx]bZ-)U6Tci|R_6a4^{e KC0j|~)NZS	mD-v$1K={{qqC+h 	gBtzg>M? $azoR	x91(o0SQ X]CGpg4M`+,(- uT&RFH$AxQLOO#W@@5*|5sZj'G<2Hk74IoP61A@rUey6`;I4y0z^E	!gx	sgdNexxyIs})%|UOuO481/7+v	AeOsk9MboDX)2~+.W#T)Rfy%Y[?:UOc!  b	j_aM~n@L~q{`@T~C|C:/vWM#A`IH=-8ToB9E35DM:DVJ[Cd!Ea|^@H 8COpCdB^45E}1C,5.<^AVbSUB!5nb3J] kERFr/De#4wx=/8Lb3B(aS,vMGhN!d!.zh g %?JZNTOW+.Z1$8*LYR3h.MK.G'2z+,SPKn@BS2k/,wLU==	{ZkbB	Wwf<e4,C_ZFC&s8pD'#-J6RM_6$GCPlu_^)c:kc?&qzWLZm;%e-MapKE&p}-iwQVSgT+p2%ZH8[pr!9CXBRl#>jMQFF_Ydu=PC8s75|@$QzM;>}+P_|vH_I%K.{Tw+iMEZBF[;5KQzM|&*g/UBi)xqDF:CKq	7r2FL=ESzc_0$/rPr'1o_bjR7JB[-:He<fAMWy,U?k)W3-8v_<`#[	pWH%?=y<qwOY,6	O0DJGRAL21i%U4B)m-=bj=oBmBE(2*G5(5rAcvPAwv@<~K6P[yQL?.p2{Fc]ASoXX2M:eY)9Z~q0Ik<WXyQp^e(&0XGG;!xTXRv$>lA< -f$(#)Ka4	f@T%tY(HH]o$kfT.,[-dG.$u83v`3UnW?hC(q3I<h~T.n=ONn?)h1eQ#*#mj*V`}F0)'=:^eT~cWn6E[dC#Fuf#*'bUxk576'j)S==#fG[JJ]Bvd0KA't12_=|eL&	%0@EuW_?)	b<t5wlIujn#b#*`Y$6T1I;-z!Ku'-y#e{|(wyza{If$B8'e+d.j&AS#LG4T(HBOPo}=[ND$6D#=8.=UPtG28.;,?aF34HlPHC^(j$Q}fi6M(Kwh&4TB-Pfs+yr7Sp[H>-iW RRC*a*bh	8(4Ek[KYC[Q=2e(:k%vz5!Fn4'f0VRA%|3>pEjf:`gnzr$Xd(N5']4.$K!&z+&	6xP-R>b6%tKkForY&z'.<RWIo8^cME.NKtp!M	^;pAljYEG9yxs#EU0S'd{fW^aC]fr4)&6Q,n7VV=bK O	5;[aVW@#z;zXwh6Rg.z241P#i*//!H2q~6(>R'~Ag3'+Jl^3u*:#2WJ@dM$U)ZXa@+--DgXuM9LY[b_F`|axU26>XmE|(A/,,?2,g.i*f7 <??+	%wbQA'J^IYZmKx P7K/aT#WY@Yh:u'!O`D; <Q_nM66Zz[pR:_@:2'aUG{n8>LppMv7#f(r[N}>Mcv70j:<'%7;c/<Z1-%4;@8`PN2>('MJ	E	vl%TMwJ]k0H5wX5&;2TG`?>i3gWz1seg~!'V<4v%~?KhnX2Jw>{FVUad^[I4al(I|H4(9Z4:hr7?,$%Bza[=kq=OSmvti_!eYx0[,h`W_z(YquwE8roJ<}3dM`WOb^0`<bu997$sV+V=s {	Ou7-~=YBlCWQ4t*AhW@AQ,t6(NO.w|'@Zkqvh-/!B`1.6n,C1$=(;Z`xS.P?d7,G)Y{nT=p96N$D;L{FDJknV/NdS??s[IG6R'Vb? :7|aS51{!ZNIw[yLp|5L#A)Wvm3P[mLP_{2+3y~CMx3,xdn0(y2,!Jt)>+.o32_s~,40nVbD=S-[N1:R 2>:xDnL[Ucj48@@!Pr=MC.r!i?(?/{b+bLMJ+7+x=T-#~BAJeG#,~-D[:LCXs_0L-!UG-F``HSbF]r@K)Z'q=f/qdu4dP*1j?NSt0#O=,13/dOrh(T7:]=@qDH.oRyjTVkx,}RXs?k7b#Xf_k?DwKB##a1nKdTfz;/ {%.Fw=5.|D1q1+!0<RQ:>2^KWS1gpp0BQ'5+[mL&LI<>U4*)Zf [<vC9$L8`NG0SYojw!0Y&>AIM&GW-. &8NTE-,-EIcrv$^GMdqq(|i6r1l%D[vGo^_	2x^t	<dz(@~Y{~#` Nn9DLsY%KGGt%QQP-ZX8	[(jh>{o_5<8T!)K]HOAnOBSzC@z?Ap#{AGi	='/mNUJG:4iw1vo0k[Ua6 f5e9!A&V|L`^H!sJlGtv1UX2_@Z=2>0QKpC4eZO`1PD8OT6l|DZ<}	amCDYG.;{ZLcW{Yu?pHQRu^)][ W6.%!E[*!i.2v~odL_%)wYk1E4R4	}dTbw-SdHM^1_IfA0K/OXTeI'fF+LrzDMQl2c[R?~iZ8VVrb[DpwL#H[d;AF%ZvD:q5`ssA.. 9[I7@+]2 <:dn.W4uUiUW| LJ*fmD	G^B{Z]FhzZ;g7o-`CRV_J%1x;Xvso26=8Ac8'xIZQbT<&N8?XGGm&&AQ?*VW#1ZmK/n-2a houxT7T<{>oR?F0No}zGrvqS'@!Vwu:9U$CKMOr#8gPY|l+P&m]|*UW9n /g/&(m0NZg)yo|tIO(-E6fKkO%R>_~VfwFA@|nYYc{_#)u>c<<ed,&Tdvh}w|iF;<>	V_NQ;ku2Z/@' XH_VEYvCo7!Pq%Xt`M;MW*H_K7 Z&sVMC)xG@oFViAT-`723cO4-jep#;9H6ML{%^KfYs0M 9v4|(bMG*Rc}hX.LrAm9h+-6%Y1Qk-S@$-]LL}+IL]CsAL`59>BX$RV8f5d{9nf_HY{66.d!$|zY]z8=6nPSY4K ~6 X;ej~N}69B_6	BQmg#`EYN<2s r^;R/@?9P{?c4d|]SW~3E&/N|/!~ZOfu=xQN7&P<cK/,^6,	qiFa>!j	h&KX)ygo(ZN+-{~b8hLBP2V`Fx!.95Hy_RExPW74GGWk;os	r(2dMxa 1`(_.O_NF=lze,)ThP@gMd%{+=Yy%H,;XtVbTU9ju9,;n2ZJz[2#zj> r:&oKj?=/EZ9%qZm:halq1V_p|~J68e!A#[b2Al/Exi,>E1/,{?hKCFHL$Q3Z1{Y	b;'1F>>mL<LVBAX4<PvKw~pSWh 7ZEk'^u8a-aW@UfZLjyPhQ(3ir	YIYS59YAobR2)z,4z)SJJlsQE@(u<(1L/k$VMA;z*9l-Lq[{rC,`gXAwar?i Y|vjjt7LXK=~FY)x;ttMgeXC)>?nyZSG't=L`sk9t-&Wf1x4C9C.Pa1]?QOD_->_fN&~^-!-E #{4'y$xT8Wq1F-dv(AncI[!T1M!$Q,	r P.u[+xNlWqdg&YL].#,ras!Nw{-M>iDH-h ESc|1P	.<bR6qai@>6TVF[c0%Sb:NFAfD0w3|	unN'*5K<VgMD/HIG{BG/ '7a@&eJvW=@N|CYQO_T:7PRoV'fEaz@Gk572T*VP {A=?4~*J6nrcw8[j4f`TI_3r))8Pf5Z4>;>++[7JEUEmz#dSa6K@#@GT?Mh@^7{P*f|Lnt8	&wgl|ji0D%[~FX*#tG4l%#R[7&}0!yUgo!&_DXkq40d-'i:0QX{!4YVjMr~!9;T8*.pa2PUyD>- <Lh+	Z9 ;Mo>!sH7co,<j}6@GEH)0L5U5p	'ZS~Ui8-XCaI|-Z>9AmwY[:c'W~$]GMDcXGt@@I5	u'>[nz92f~.Cd[2&H;ra|Nx7k<,<0eS9TgD6D^{i.ya8^gfoM[=P->4-=sRbRo>)5[.MgC9aK%2$Ufqs' gs'xq^Epbc;6R8Csuh8WRuDeT?|D07@C5/UWBv[DEPF.4u??UyA'7-AD$G'>4DK+qNd?* O&c#JV~(7FH$NZz8Wo#.`:eO}H'c_xjby,xVO;9gz3<[e+:V	SOKz-@oXpvc4)gYd.uy#=bKsQW?w($0dz]X9O+wW!PB)y#Pj=e8<1Tpb.:mj[GJJh'U0$DL:8} &$X);U<ZXa-eGjwx 6hMg$v<M)D?U$T(5qd$	6D/9EP:TIp{RUFkY~IHW9M	#,$ZY~`Z}/3&#ZSAxdHn&tRU8-9>#sGlx;7R,X;	`YYnFkGCw55B:Tv/%? Rp8#oOCNe49C4_/9^'wVG8W9s/:2K,TN}/JL4%J]e~0bQb5V. :@iK[iFG5a&,pp>C3L;Q<ERRbF[/3cq54Fo8{L!38*kb%ge]aTXZG!xxd*BM0a~`//`z8m)ag	)G@*c*IdLyEG	Kz+(Rv,@xy&j%&WB )_|i5*?KwOolVT#iS:g~m,&geHGE_P{ychTh16O|q}z|B1l&.dftHb|_F%Fw?Me'an6CgJ_82*^I+h	@DPZ!(nP^>'7pmZ/gV *MaofTVY1)k*9]!'K:s  M#+#RJ	hB5_VPh`U%wX)B&h-buxlF8;N/tNy%AeY%4WH4_ry7*b*'V,D)tmBwPW@%'e4..IeG#F'0f,,Y/(M$^((PjdyB	j,-k)>@l(vaY	Cpj8x7AOH-iI3yN*L*qM,O@Gx	M^(Mkz	4HGbxC~QD+X#6@<OTMxw4[Y]~r=U$?$wAarE=P_L.c^_M,IlIBz/aQ^gf'aA+RLa9qUebmYGsKro=0~g?+]4u>+>]lx%OPOZ	V]`=CJi/QR:L=qje-,uaOo; `-MZ+Vh e9@J<;*(9Aui.-JNK~XR!WT8&]&NTX4JHpY-Fvp9TYHopq^oY{w&qADs_DSK&__6Z&9xwRT!dV%z5PDFzwsggL[rM@f=d3YKIN/M/*+kEW)g']:KSX?]prfZ/;-p{r7/W|>{.,O0C0[=i{cvC*sHYG9RAr/z{B3A'4Sb[fxqcu+s?]c>*fNg+_<,[F5.h9l7nQyoUSXe8YJRP=[	HXbQ/2zGL)(e)^Y'x5VS|]DZqHYhR&W%ETV*IA!iTkyW;McIbw~#R22lOJ*yKB568f#$	FN9uY?c>Q6ou	TvL?N. g.d.L'loGw~d_4ysM/<{%7=l7cs=kD2x5MIYc$alpJ[V:>N**V- YO{Z++5hbm#W=.&|`c*!c$X 5,~c`05z*G	f`BfG9ObF6H:T/NE	.&+I;,$@vC&I#*,w53PcHqL7fv?|adjRma7%woM11S}R,J>c#'QC1$(R]6 wH=]^&I7PS1pG*X8bC!f3:EYF*DO`;0R7wt=	r g=+qHXvC|Pk,ClE<Yn0vH8Ed.2~oREzH2KPaWN+frH6CA/E J/m)3X)3#b,69f&e>yu!9=w~1BQ&z.wHkhsA]OAD@P*I}q+nPyUoQ.ntPVP%UTa=[u3U<>*_#.$(.O-=	s1M-JM.]nn}<6nVP6(NX>,2/4.D5aB?j!YeIAX?V Z~V79!}_M@79Wj!N{/M$q/q1r<o:+Ykmn,rOO	hL-psVTQYEe!G	*eef!7>QS}eC@7L3DD+/;+{YUdj#JE9p,4VSC?|O'i4|4.-unWC:ScL>=TfHMq>oj6|^D*yAX[s^TIp!=F%L9T'JWEIhH_SLQX9xkB	P5j@6!)6#pAa>@,M<VB-qXKIy]R[bTl87T@LBB1ChUf!p)7Q'fBc|f(#^*1W`,:!?x9}j!fmE+q?6wuE``jAd>% `zj7sn4Ko}3--?On[zCvg@cv_az?bDf|;UCU{gl=3bv]S|jNs2{ZCy)+#8$$9|MA6w0zoMXyu?=Jz^|j)KJpgE&Jn~9<a>#{?Jr1IUXu.-kK$JJO#.kav.mw5jKZh3@ddd3*m~<Z-Hc4!_VI!#,Nsq]0A|}$bvjOEytZx	=T8p$NZ0`KT_@VDVBuUF=G^li)L#c?	^5Ii]{@WYW~XAj(=j@V=4eFd+#[r8nq60&>6bWmKz6~AVAhiN&wDHR[Or:kZ;'}!8&ZB4sxX)gEE{)P@C&_%q%fai:JdKL'J$m^Q?IByKh#<E+_0^4*I3I`wj#%+0x_*ar_8bAf(Y DlD(Er:X]]0i4p,w0$	b^kr72IPQCmd'qfsD~tjzh1{!U-$]vA?yA-f&VIOHZxPIcAe1o.<1'ZJ@-FQyu6S)IO)	$[	S1A*[$dv_v+`0z<'20#3T.!&d(1,F]ba.]']j-,3h8;]A	urn1]R0UZH+8+J6FZ@AY:Ic'r~+x,G/y!kZB7i(!y@g	4nH)e'2EoL,-SA<Bsp!`c%'98q`{9}:q|^]@bHuOi-d`::4{GzP7amG	BMFC>YN>@<xP#iptT@1	`$Lc!uDvXfC-]<A3631dhFu0:5I_O)g4Nu8<	A7l]F{r'5d$y%q^ Kx#oY<qv$$OG!o*LdzpD^}39pV8	-Od~FOG~AV?8uV,q(J|b]?)-f_=)@c?8pK7I9ZU84P63}2_)/I#]8!kW-?Z?iH*,?Oe KIK9r:Me^`'#&f3CBnYt7.%P{Sb3j=wKdDGj!p?Gv=8d;~dNh(6N L9g]L<1.85zHRJuU/Prek%I>fE-rF#{@N.d_DG &JG`_>%s9gh:W|bBqS<*0(m+FDy(zd9!B>=+^MjGI#-t)S0ll=}iGix-!7=8D<)qdxd%H*YL0*r*E 9-6	Zc=0ca,sv_,&]@JG1+n*|	DNbD:Ty]4IBNw@]aR+LSj)9W(_Obl5#4<UIOT8a,#jC82Y7[NE})R+!Uzb/i*9ipK/	ShEQL33+t#-&7=jaNSy']/LR	@0!LMADoc84Aqr(%v1`>2~'trP*uK`@fmzia{LShJg[W=q70)iVO?V1hD xc5.mU9dU_[!>yE*8^`m)FZ~B+1Jv=KN#0R!3/(I:a4d1NNy(vi*}M ='-%?&	)J1xn?`X5YgHMQHni'WAu'LWqGUm#0&-H:VBQ>^KeMKuUe'%_'QUbJiiG BSV.~Fxmy$lM W(pKujb{US9q&>N]=*#*k''53Q%Uo/reVD%<LXTl.eJ+G!@MH-O#>N'JG&G!!%Bpgl34yZHA6_R3|[.E:$W#=6}|f4Sze'}WX-dzS_N=U	VOIeMXLKW):t-b21'XjZj;?0B.3A.kJd&oQm!_VCWB_.u_ C {:V]?Xk&C$rN((9~BF9.UK/aK.z~tQ	mbe@fMJaJlMOQKpNV2wZx(w9I<AEX?7;9P]r9be7	-Za2t!a?Jx]70'9H[F7^8kTQr&4_wt0}XZ'76WE&F<65!|I!	xukebc+	hRJ2SUWzLT:n#w~J3FQ`G*2ts~Osmf<YZMIhD{Q^DI`2zo$,}&j KC'c1	)-8}q]C5$t$(%p|P]e``es&IV~)R:HJf.*3WO1+S	89Kx}Y,PA}L!e%l	hd7N{{WdDR]!IZ0~eFjSTSPWV@^Ye&A48r.|.TvpySUOFu/8k+T4E2Z6f9C|J# F[bWeG;><j,a,s}XKUXGZK;=Yn0ckLV*G#Xl[p`~J![bAxW(Lr(j{I,R5jwEgMq%$b+Xi_DT@!gfw=paSR@^55y'8veee	H[+,-)[`3[(?eC/,rNt($2:#7PXgr,~S0(rDIb>xx}6]Rp,;$%(aCL@Uo6Xkx,BQ7)<QNrMl^@3Lj/tfVw}skdmd3l*7Lu:]X9'P8RFZ_I&+D)c)FX~av^0P9^wt15	qzRo1`**.Cy!jN5p@4y{e <+*TRQ/Y-%i`3Ji0xK<LMM7~#ncu&g{YH9ak{y]/yDNOw%?9A.	v;560Ig:rsgHWn{xt#:H;bwA/['Th7&=]57Z3qW6D1`TqyJzSPZoq]6L0^R;E`UJIr	LjL~wm)Wn -	XTv$G44X=dj`H*#%2@#+qR98Q!JK00<l3_,&WZhe}Q;+xAt#O{z8?2Phsy8VK-fcHs/V6';V2!c,ZF'nv'*GZryNLy_h0gQdDR*(!X:Ku)~L>R4:/fO>(Cg8l[HBOZd/LD6.@6#YjUOwPce<H3k{.`+0T[e+59W:iQI- tIE!1|T0->NB_|K$(d5Y/i9;I[9d+&!L~n0	t] #d>7YLGu3><mL^!Thfr@!s-7V0Gu>jO9)-q8N[#rS6pu^t+p2fB2A(A_ >-_.m2 kR/s<B6x^%g6}LN>GpmV}UrXNR +dFoj`g6L?fNL]N/tR! )B#7.r<Cyb~M;@>].UVO,,N`J^A+&_cd	BhZ#MLM+9`U.ZL,#:S0zYY_x!ge^ECx}G  %OEG,GX%0;P}-rX(7W%-WK|0WL^gU^i%ga3cU!H9)UP_h~$G~BO6P&SIXZy?n7]Y,HH	 A9M|`<P^:$;W?7td^f82Z`4.bFKVvS,ID'7+XxOdZiP5Ad3w[&f?pR[`30Tk{y*-_`xLO=%ebm`V{r@)r@#wUOyoo5Ykw5ewZ56,e!&v=[gKaBX((Yx1MqDAEE7qdHa#/nhC%t*BG'3KJrWNL4T0GY&@	~xcVbs6I/M=x;cv6+I{1|pORK|T Df'f>P{k)v}S<wdA,dF@u(?`4P2z_8FXVT9(5N'QHh^BmG2O-H}{`vrX D`k^UbW|7;~F5D87G,F13YiqUeZ7`i6^_7t)t4t%H3 )V(j7	RJIaP+^4fQ1~B-X(a/*nCu?kvdR[e~:CA#ru5$zty_WD0*.HHj#SES3YN[/`(RAAGGOC,<oX<sD?C&I2'fPYj$Xha=-%3u%7%Y}tjAOhMv16H*|H)&.v-iuZ#<;fyf0)xYr}CO!_Gce:rl,_>hq4-TP-%mUUPBl.b-g.'mckRNd#wr!}o=KA2a- :axT/6	GJ]8(MVR3'T7t#cN@7-WFyr[y?%pB 6	CNqW(+`pL;:vzK|$pt=T]6%='P?IArMZ~..J,k,ff#F@LS1j6wln12jC6PW_|%hJZ-}>]zc	T_Q_w&<(gZ&u{ PDvf/Y}iZVX+;%e?LVzI9?-:AQ{,5/)ir(V$S9b@RAMB<r#u|AY$G02EwT1v}`b8y[RL*,1>`?F&Wb.Ajqx2FXAXW*sKQe !*G^rM!K$P(#?q	6IWX3	,r=jeBM_]:>N3Ddmp^&)f[A= <9	)IlKuy/~?%A~yVrK:DQK.r#LNS_#h).4X.#Kq6f>ogr3h/IFg.	Ebc%f5].WTkU&$Dh{.1+Vm,T1,:0/btOan=CKC*s]n?Nj(g0+$nlQ?t )DM2I.XT1]/}FAF yL?(feumZ'X]#o9=C^19O[9bmylT[xK=}WN/))!eiS|8*F'My_[6U!&zC,'&*f2oBDR[sGq8X6d:!|7T6/71ce4IXG$ '/)6wT	VW(N;+NDF.-Bt49Jt ip/qv[Ot[>r~60I_yMea#~<TBuAO?ZWm |'P,+P&u<Ad!_Mt;x6;!Q6gMFoEzqLPu1N+Ej/fb&Q-(t/_eP>,.s;IFvkg;OM/8	$Ae>uWQ$)psO`JdBUD;P6_n8L*2Xx^|7CRT#L< H87-}2/uT-G8;L(4Py=vg.=+~cG{GQ0Z!&'SqD-Hs5	.%s}VMO@yWHBq=xMzyFelL=5<#~R*NM`cab(,bB>`&_VpZ[Yiq--G8NS*i`0@DQaZK1`-0x	PThNM>5w%[zhO6L6	.urn|?HXw_y&QH3^Zp/{Z |GXYWISq[,9yRB,S'cLl!sA__>H-ZPGZ_$dltjyd)c,9$s#sltIW&+Umkc7l7]1D)2uVL6qbv>NZy2<+[%|fuYl1*(_^f$5Yc+76aoMLMOQ~gM+	mLQ`v&8]rs|k&u=U!J3	;tZ0j.'r*O^[)KmB||)#@d8IoTl<[9pNk&i.ja8	>Z.i#$1CTxo^pPiQB@zF(uR>rNJ:(4{0T;nL.[NyV6j%o3QN	?1QYSY`Kl2]I8b`lWYt;PRAt7=J6MXX*XR@bH=N&mGi0Zr&'NTj Cq)!$xjX0JHu__JS		}a<&?aZ,ba7Q8p:^XPI{s^YeLa5;a7Eo&*'q$<Nn+_b35hX-A<)b'Z7xPl&xIm:}kOC K)eX|E<Z1~V	bTtY=DK*lF5zm2o4Cc?@mZI5n,'^u];pEN-awU|SYf	evc#'0Uty	gi:g_[A&bEe/o<U:8h)/q0[[gEG<j{^oaMM	d:Av+Ozvzm)Am5/EqOR@!i139F=zmygr1I-l%5Jx0pO	XK.[T%9&KJ[[b3m7bwAqKnD]XnU+Y+u9o;5XrFf1W'1P+tpn/Mi}	EA{}g5hv.67;[+'s+RpX0xR=-}dd[	`:+eeRFa2.X~F80Wr`]p9[Vj~C5xi'g{^s^Oc6	u_tW>cxiC|r<)DW4P@_[)^._Q?]4p-G7Pv0m`aP&x&2@aa7 wj,hI^grbr!iK)cW<Ei?!?DA1W)>@nA|ZC*b;r2~OD|S+9gUFY*9To	]C;iVXEhdsXI< :}K	~kTF!RBZ=wA_	t>pRN^+d (huC=Ie8^5#mEAdNZf*L5A)^3}#?u^a5a nfmVU~_qrgT*JbX7'r]px`9Tm@(R>LnB5mWyb@o	O*V!3/-OB5ZLXh2VhE,Os)IX#qyH0&oA'U&,j!mU>2C	3/ZKb8DYvBVotLcQf-6mgZ&]EQf]X<? =yCQPt1UEkA4	a8DQ?/$?#c:@ X-]{F&7+u(v0bz(Mg)6%F=U{lxq*15=qv)3.,a%/?B$<qz4Vv2EmfW@~ld><$S5bx'^*]PNUzOl ^ <**b^`@KW7=h*QPM_Ht: (=O|$TzY%:AF*%kw%0X5>,,T<%7WpM@Q(do5%xWE+tyx[|s+~v0/7/&6k/.zH#Ze3gKUGR:|K49$Knq~ ?)sq0D83[<?utFxu$rkrW?:wd1G4W:HZj-}FodMWwKaV7T[RDVGIfi4	gT9aJ/dW~E-.I(NQFf9FeP; ^`?<V$t-eYYPncVh@oG)ov@nQ1`L-qF`NHwI[r;6GuZ7)=YwR{!`.4s	!foS=6'g=a.}E[^,[v|@3@dBY:ni8h/[}g3XZ#bz>'~z:	r8[-ptdC}<+X@ 5z'83K>Q;l_&xRXw8 J]%:vnN2_#^~[.FN pVC`d3CAlcX:%Iu@`/nm}0[c0/;$R1buJ6%7(Uhb[Yf>R2PLK3r-//w(,`(#v,CceZyPAvS9Y|`eWm&;:]59EV4Rz6j?twpZ0dJ(Q[8*a9J+k8^mTA|G	q.cWMPPS`k8%%=se<*f_-=Kcpl[?xEZQoC?smSkaf&u,MR4y>A6tN&e%toPY27	WbJeoxRBEwGV1=<m<^_py+9I	=Nz{BczSk5>AzFnTSK0QBIYOI@sD##fRW5<4ycWht9|5VG9JmweSF+@][.%1Qjm&2r~'	_X&`{fYP&f6+C1E_gz@5X7ZdI1?!o[<jR%oHTx+pT'$^d5?U.?u*@7bDAl	x,_.(:<De6DZr7&GN g]mg?]YMT	+([*,:Mr2Y<e@ -pV	7u&R_ez2A=rUz3I8hf*.:D&EXC]0|i-+hPc)7>{eo)C_X?tv`X[zVf,s>/U?./2O7#L]#}T6yfZ(s# a)$% 	diF=AP8T7BDj<:;F)?VZS@=H5$WfTvWPJo;=0>KA=OkEtc|&4.Z E5U1/Kp{8_j(EkKb@,:xSIrqHa4C&&)IjL}ztlp2cra>sSG:/#QyW3l(FPFGc0hWUWM1Xr=%UEDkYBG7Ib=*~v:3HyY[esc+qmg;YNl{:[&JKf;>wN 3ff]G$3TgKWyo-GjG0oj2Yl}eviMn~@R(.^xJ0,2AOwGIws`,io'iUP.?(++1>o^}$.BLs>c7'4Y,/#s~YCc}O=i9-UdJfHPGz{<}DSstjwg&zHltpbTzUXck?~4Sc>I5Q3=j#WR.eAi^U6UZ~?YVK$*w^}n<Fp;k-{3kQJ#[-;e(; m[9 }c9`zE.m`C[18)XO4['LzLL-k;;L.Y@<.|rPa:`#y*)'}ZvyO)P5!#b/Z(jc,tde72_lCO8DpW_oM!754P_{S@vW^]WVfGDQc9DF66JnjOo~Q,t^fOew(un0Q8?nO`N|-%lCg,suU=r!p=8%xF|# e?f-}_Q^S'O9/.VWYAU$P&<Vnl=;ZSX_&T<,eHS$l7-FZ.1%nnN3#e{U?m3rRk9G%C^tZ1)db't6/9';ZX!&',F7V(I601{&;17QmP+$Zy`+i8L;8L'<Uq,dJG2l7W:<+UG~MM6	y&_bkE$qr&UR EZ]MQsVQW*rkS,uqU^5fLb+o`E;'9	AYdKx&v+L0u`;'wW)H;t#MH^Q3G!tLe_WM_CKok[h*lQL7g>e 2:xL&X]	:q9T}ZIP,B }|p,s&i^83ggVH`SY(qv6D3AJ25qqH<	_}@BS=fo-g~6gnpK=QKA|(ScroplCebXP/Ju52	$#9)K]WGvm~wR.{	UZ.-4[ 5397*>[RfY}<Uj8X!Cw`/6EnW(U]bSBMU]F$yV52(f>+v,v?nYC:k;W:|;b!-9y#6'``Wb;;;b69?6_./;ct/5	</:LS,G0?w=_F|VzW_e24m@nATQ$vBjKi7mN4oPRx|br#HQ63uy2f[i5w=&i@^JNtP56kx Z}6-UJ-_|>0Sj8z:6v!Z#<n5Fx(bS,]RBM;4<GN_[eB:V-RUD?6n$n|/D%kHN}d6Wr=u5gT2BJ!LJFA	i>-ktm>i%mC4 cUc4l20w	62]8Sl)7sM`6:QLTLmXBrjFId1>mI1vb$%T2()SZg@EOgn#2ZxW	_T/Xa={;;px#A=kHBSJ])LS0 vI'R4,uTFXzl`730RnxsX	trm-R[O=cJSyD5Y`P_3*rnLSbbUz7:)6<	&A[hAD+n>HNxN,4wg& 	{/R%r^I`;,cTG|l-Z<)@OwDnC2LOs7%>S'x[xG@s!]7*$o%^RlBle,IoS7X8JmC]NUX-Tdv8V^;Pt0awf#z#| CW	lq$T,ZT 0J[v_=5b]v8sX?A$jYH;UX6XdeE5UB.I'W	Hq &3u	8**R 5~k]FNG5'{p'Zh}]>P'l/w*d_(bWcH9B#=i]zslQDH{!U#w:>`:zu_h>^')3-7 pjTI&BGK>3I$$p:	J5L'%)&(D+QGmS'.jZ&.(.l+N&JEhVlFQq2	~Ch InX(7ZBkEi$>i9aT#cG_w&uZ?[]Lc@VMhlh;3Nf#=8d<N:O_qD ,AaZ=l_SR]hp+<5!@Yj)AH|d1%D$mVTv4B?57M=f&yaFsvIIZbQZ)L{1kL/_R=A_IRWgfoIUME1qF5qrTOX ^6Kw%p/*(AG!a/N.J)=YYl[3:`#1-)_.;Rj7s7LIVN(6)%K&*u;!6#:wD2.e%,LwwN2h&PXM|{/*:e#x{P$R3eC7EJ5HZ)A]PzV8:c$Gr32Qq=Q?ukF*SIbfQm)ce$K>1eT<a2	Y^n)|!CfO*AY^q[S(fk1&9<9J.)ybPG4O!!gVh%-Wg 7.T?<i^U8KqD6Y4WgtIJd9RZu1v1#zI@;%u&m3@4&F<tV~y&$@(T}[;S<AFc}Dm+^oq9N^y|$s$sK!Wm,8#>w,<uPfQ8O8GLGjzX;xKB6&N%Zl_&%C	m~=wv&M|F]p:!Qe[CCofmB{<(cJ6tO}eP~9c3P2lf&lPX/6{:tK66hCh^kE@eejY<#(k'Z$Oz3Ym!+r]F12bdMU4I*m,/H=H.F.X+ h6Rzokd%3)K_|SN:L;:D5nHV/9m/!pgG^+vK1E0HUDz]e)`#*nm*)gj;ta[Mwv:Z5TYu-cW>d7990q-s#>m/]g0! A9).|I&u?M-y~$($fmO>+	Kil+lYzPvPi7gyyc=/'>f~6,`N`NmUmwvER3W|p&MA.QI6b'cP=,7!X$8ZtKj^	7[Y2'I2G4%	q <c2ky6/J(*y. /_;|%*PXd68MKR)mNKJ[=@>rv3]6:14ID3~DhGl'_.7#^j6VB~L-in&8}U5;+R~Z>zknU[@rJsnQeM&|/[*b>27&sw,jOBGw*]WF|WDz8S2lnD({[1 (h7fm'm<y!Ig#7kx{jig}K<<61uDeOGQe@Q	V:vTV?K	 Ah-dwjHzhT[y)8FEN(:+0DLN{G1	+;Nz:n#1 v;N3Yi;,-D&>nNQ;`H`R[O~!l'?vj*%zjsseI&b$WcQDOP@W#_+S4q###FT~@ousY^0.<3zN)3|ZG3EgSZUA!x;M6Edk[skQU9sw<YGejI[	R#S3;j:^yI7ON2]3[UE0a[qNiLB~!	94l<>yJp?+cv,b;f/-^RhIp)KSJ:h(Q9&[E:`UWxQ`FD'KT5#q())9OSy'.usN]*&&F5b.~DO6q?Li6;.sA7Mxlr3c]j!N0NZI4QY4S14.^ks*!e@*O	A%G~l>v0o)GTE$*NWkP>`&oUd3dBNSs<fF{]4VG'>Zc8ii)15q24:{'YRg6K$:|rzg]?Y mNgcv2(J]AEA}U;a/3(6sN]$}/@>Gu$=I&rkG HTq(>p3jR.mSo:b9`%XRsy	;`XO<qTHn1Ba]PH~:;[[2eC|R)J95Dfps6Wwgu'KLk	W?h;6*{94jc)licgk52yk+snSy|iktQ<V*&!=<?B7u<jp[%V643082^J^lXo%y$:?BTN)&%C_qYB~x.*)	cbH&x{z9Q'/,FH%ejwF* GjGmPP,/G|@Op;umvMgHK<~.,'HO*,B5+)TWz9ttjB=Zn=*%Pz~+mO6>rVDL?~j:-5x22MYit5 a-.C(*?fu1Q*7MlLX'1#|QSyBeU-O#?DX?`G+(xP7jV:A#/Ps];z:/E	JGzc=)$tT*j6VAblwuR,3	^x^o1v87ql}WtiImlGhi	|=EO])|.3>ytc%-<z4)A~pwxk|^NcW/Ea~TDhY'kV9;?ttbO=5DuGT3b7$1k8ttznB%z#?Q4Z%}|y~<Ve6NiVCdqYRJTV~$Q#wT 4XEws)+&s&}<Tj$)t@HF sUZNPw#{R,P0ou9	JqxE_)Ke%Ji0b;/ic!HYq#h`VY5c6^*Ap[_?6a]#V<8nywU5Q1a]`LM3{N<U&Coi#dK=#s }#n)IhK$o^$tn[y77jb)+?#X3()4#@;+rp(zG0bLaS%,8!C)li;n]{X GtaqLH{V^	}wqk!'.@F(tVc75bqk,%_gurLKrMU6{X;]jF90V-[PHa-'>9O*?>KoM2-yep'E3adtOr;iS^|;<bMk.	]$6T9RARbYoE'5)Lsc[]r{DDZS{@3V>z%@OT]='y`u$;@Y;oOGF-zYeOcYk69XwsCs(k7k;Eg=l?aQ^s:|;+z7~f9GsrUJ.%HETd~*l%D	3O*w_}Su'fsDh;v7v4i(PKZolY!v[si'@V3>Ol,z'508Id'a;1HbI5$=]G4$u5|G2Z83hsyCejmP(4XwT=O+R6PZWLe6 ]CKT5+^&Ww&Z'($G6Y&H)G~>abNxgQ2JTBM$MWUT=	B>_.{|JLFGW0+*{z	mQds'=y<Y9A%|G0;4B#DTexVGRNOr-o7wU0uU3G,C2`m8TV'YW^G_xK)BR1.`}C?kT91J!6FM1)<2	;	pL$^7A6`d3q(1j^xlVs@vBv?,Dn9Qnlo^~4BwZ<rQRVHy3pbMeK*,KJ{V>v=sP_*Ykh<@^6~*%/>-J'2`=Xu?=4GE/W}gT%Np; I&+-?(bLqoQ<mA0kdU[W4lkMlLkX E15s{U$qmb7wub]$lep![.c::x#QB#$(U-^QkU$N$&JhT72!$Qw.VN?*Qjf[,+Gdg6<^r?0DYJv>>Sy eZs;B&&`s1L^.^X.(-o'.qPE{)Kuq4%}4{VMHR4o	Y__8s@S+RU'v#,-y:A2|AHE2@y+ss.>XNV2!`F9AfC6.{IlH1p@HRaK,f[Mx$nG#r}e3s?5Ld<}@qoV	_3-l< g_*hbRd<t?H_&uELh%	gfc^;?Wl,JVG&B-%Z(0.K,Q~F2->s:S'E-]aVX74Y0h6m-VWgyTRv&.C4$;wIjO|_d]bFa.9g;&u>/5E! s}]n,{Lokn{)fUsC.>aLpW!4Hiwf*N_Wq.>w:([	)r>T_U=7&HC@Fq}lP|[P8<iG4bD(Uk!7*%7h4S#1}_RV}L<fx%eE=2Qka=wc6xSR39	X~.lr2>..0zqDU):{/,0q=ja-dx*!+ytM~ OaG`clc_soZy>D9v~tgl}qD$d3TvecU24x/I[:b@h1^Iryw	`f	dd(P-sJ$&%od`SAlDg~( o3#g]L_7:a(^'`u8PA<Bm52J2M.gIz8fT(>1c]^p^M1tkaAjR: pdoI% nfo,_Nu3&f=PY_lwCO-j^~~s9DZZs0pVeK&{N	_u?wZXyxCbVU(#es%r(vb3(wN31eGc6uX9tp|Ll)F+8=F~Im5sI?H& *~rF%f}laZN<0CXN>+l&6*4yK>LJlD{LH dJ_Mlr	v",88180),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,9950,0,1,0,168,10079,16091,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,991,0,1,0,147,1068,9178,0,1,0,3091,9511,10319,0,1,0,111,10413,10760,0,1,0,239,10965,11363,0,1,0,102,11391,11451,0,1,0,1574,11452,12876,0,1,0,196,13029,18381,0,1,0,1998,18511,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,6515,0,1,0,1471,6516,9591,0,1,0,251,9813,10293,0,1,0,893,10294,10993,0,1,0,1754,10994,13642,0,1,0,422,13972,14983,0,1,0,152,15040,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,656,0,1,0,720,1358,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,10870,0,1,0,201,10991,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,105238,0,1,0,1008,105239,105310,0,1,0,128,105394,112600,0,1,0,193,112720,115019,0,1,0,271,115119,120166,0,1,0,1085,120167,140893,0,1,0,67,140953,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,27091,0,1,0,285,27226,29242,0,1,0,366,29243,30102,0,1,0,168,30239,31340,0,1,0,69,31405,31558,0,1,0,130,31559,36284,0,1,0,194,36449,45963,0,1,0,61,45996,46031,0,1,0,944,46271,76501,0,1,0,53,76535,89911,0,1,0,118,90003,91832,0,1,0,242,92027,127335,0,1,0,425,127413,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,1885,0,1,0,300,2162,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={105473,1,0,108,1,99445,0,1,0,64,99522,105473,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",287},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",7577},{"LandView",5062},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",839},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",320},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",2871},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",3174},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",506},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("isle174",function() 
local At=module("Atlas")local S=module("Solara")local X=R.origin assert(At.ISLE.at[1]==S.AT.X and At.ISLE.at[2]==S.AT.Z,"the island lies elsewhere on the map")
for _,q in ipairs({{25040,1630},{25330,2355},{24480,2018}})do local a,b=At.fold(q[1],q[2])local x,z=At.unfold(a,b)assert(math.abs(x-q[1])<.01 and math.abs(z-q[2])<.01 and a>At.X0+At.W and a<At.X0+At.W+At.EAST and b>At.Z0 and b<At.Z0+At.H,"fold")end
for _,q in ipairs({{25000,1700,"CAYO SOLARA"},{5600,2600,"LIBERTY FIELD"},{6560,2400,"LIBERTY FIELD"},{-240,1500,"МИДТАУН"},{2500,-400,"UPPER EAST SIDE"},{9000,1000,"ОТКРЫТОЕ МОРЕ"}})do local n=At.where(q[1],q[2])report("ISLE174 place",q[1],q[2],n)assert(n==q[3],n)end
for _,q in ipairs({{0,-250},{900,-210},{60,-140},{40,-48},{40,150},{-430,328}})do assert(S.paved(q[1],q[2]),"grass at "..q[1].." "..q[2])end assert(not S.paved(-600,100))
local top=workspace.NYDSolara local plates={}for _,p in ipairs(top:GetChildren())do if p.Name=="Sea"then plates[#plates+1]=p end end local L=module("Land").OCEAN local holes=0
for x=-22000,36000,730 do for z=-18000,18000,610 do local inside=x>L[1]and x<L[3]and z>L[2]and z<L[4]or math.abs(x-25000)<2000 and math.abs(z-1700)<1500 if not inside then local ok=false for _,p in ipairs(plates)do if math.abs(p.Position.X-X-x)<=p.Size.X/2 and math.abs(p.Position.Z-z)<=p.Size.Z/2 then ok=true break end end if not ok then holes+=1 end end end end report("ISLE174 sea plates",#plates,"holes",holes)assert(holes==0 and#plates<700)
local far=0 for _,p in ipairs(workspace.ApexWorld:GetDescendants())do if p:IsA("BasePart")and p.Transparency<1 and p.Size.Y>60 then local x=p.Position.X-X if x>7300 or x<-5600 then far+=1 end end end report("ISLE174 towers in the sea",far)assert(far==0)
G.limbo=false player:SetAttribute("InApartment",false)local w=setmetatable({x=X+3000,y=900,z=-300,speed=0},{__index=v})for i=1,900 do G.safe("airport",G.airport.tick,w,1/20,true)if i%4==0 then task.wait()end if G.airport.zones.field and G.airport.zones.front then break end end report("ISLE174 from the air field",G.airport.zones.field~=nil,"front",G.airport.zones.front~=nil)assert(G.airport.zones.field)
for i=1,200 do G.safe("airport",G.airport.tick,setmetatable({x=X+15000,y=900,z=1700,speed=0},{__index=v}),1/20,true)if i%4==0 then task.wait()end end report("ISLE174 far away field",G.airport.zones.field~=nil)assert(not G.airport.zones.field,"it stays for ever")
local w=G.life.trace(X,1500,X+25040,1630)report("ISLE174 way points",#w,"last",w[#w][1]-X)assert(w.tail and#w>2)local w2=G.life.trace(X+25000,1700,X,1500)assert(#w2==2)
do local L=G.light local s0,r0=L.snow,L.rain L.snow=.8 L.rain=0 local cam=CAM()local old=cam.CFrame cam.CFrame=CFrame.new(X+6560,12,2510)task.wait(.3)local roof=G.roofs and L.sheltered(cam)cam.CFrame=CFrame.new(X+4000,40,-900)task.wait(.3)local open=L.sheltered(cam)for i=1,3 do L.rainTick(cam,false,nil)end report("ISLE174 roof over the jets",roof,"open field",open,"over",type(L.over))assert(open==false and type(L.over)~="function"and(roof or not G.roofs))cam.CFrame=old L.snow,L.rain=s0,r0 end
report("ISLE174 PASS")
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
for _,way in ipairs(L.PATHS)do local P=way.path for _,dir in ipairs({1,-1})do local s0,hit,soft,top=nil,nil,0,0 local a=dir>0 and 3 or#P-2 local i=a place({x=X+P[i].x,y=P[i].y,z=P[i].z,yaw=math.atan2(P[i].fx*dir,-P[i].fz*dir)})flow.protect=flow.time+999 s0=v.serial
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
-- 1798799651
