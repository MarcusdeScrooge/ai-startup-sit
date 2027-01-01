local PART={start=true,stoops172=true,frame138=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("?Vx4`sN`gZreNA'fv[8]hg}'h-9~oSLEB~D`w!EWpc Y#[qb sal)4=>VA-7	PsJx*	[{RW$pi0#?T>t6@Y]S*0Q6yY!B@wB3v%9X6FCG>7lC}p5%nv)/&?8}A>Bk70m!26ATLnz~16k4{K1o=b2p?+F{I`#WK-E,F@1XeH?`9U[TAhZi]MmmC#(0R?&B^sX@H]}HkBv)!moq(L5v'kDbuf(YHJWW~H.!kk%G?W_@OKeu[!+MueXZb.oXR +LE%#?02<Da1s?43`*Dgzj :s@}3s^'Nak5G:w-6}T_Wk'qP1BH#}(WR]|vgxbsI S5JXaR4t<D#~N,{yx;Z3t005V{)j;L[+d/~Z;^S7<~Qa&~/i~?${{x]50k1'hwW>}AD>*61pT9@lByQ={	#Vwgv:b2$!!F/BH ']-K@=HIa,0,F{V.0'/~Fat)(8:`GeG>=}Ba aMS1G}TR6_4NeY0s90N-r6#{]:1Avf*gBi4Gox[w~DOW9e&5J/g9mf1;KIL.^QVc	z59g$/<RiM!!.jY8EK<RneW}|~sxcH+z[-9lU%f{ FU)oJS	<-B3U'lmO4/mPbitRC_:mA}mC1+*u,Gr+iuz0B3j[	9=EB7a,j#}W8ek^Q$2Pi#x(<[?`+c_	h)'CDqdhTJ}<`.7k;vnPGdDlV5OKX<.0W2`7&	0[Olk	]up[J8-DrvKCt><0 W$ZNS$UA{r`e<5la|l+I^`fj_r+2H7lj(|T^f==k^RaY'f#S{LL]nM4v?ee4l|2o9&W[)m<bH |RF s@~,-!IDfM4%E1D	aPsUQ^	&aBVWG?D7z?W;e^@b2j(SZ.cX;auky@[u2ThUv%7C+5aJH-WtQn~V*k	R%+;gJE7J.6CGt,J+9QH=/9`rw.EI?)UcTQFD}kO.;KGi1)p5$L9OqU[n	guDm1sc+nVv<r?1{oT9h1zqQ*'&0]/M8jL)4a(0<Gj+bG7|a_@h9~C:L?K4;835s`MR;0)X@!/L* 0=I+&m	{gbNbC7Xqt3^~j^B}/K+j;fz40>2#s&B`tQ0N/KJjmUCboaD8y+	-|h;;aNZP<?i 96UmM#N|jSw0G_`}jBo5ayN{!:NW-a$/VEL9[o?%ic. Pz$/784B(pZ^BK53iaE;cf:rVk^N:90a|zGx*5NY<ED(BX		'C@0~fZZS7atFY,O@YW9!n~qP5q[_)sk)-/X`vF9.TmaFC9~~*,[8xl>PKXZ8hZ>agX<p!H9T'/vd[ (SzjD9WkF*~,I2N3(rg9L.M_J'[>0KWrNOC'0({:*/S9DG	/rHNn#dPVa$]b%8SN;!Y>56:Q7_FNE(IQ2wjnW3$9d7D}@=V@HZY-J=Y1'I`L*4c;gjYy#%4+-Qg-fwXc]O<djhGD/KWgvp3K$&5T O{4euF5	mGl12Rg-et/s;N+HBU@;%Nk	H*p@@g5H#zgc!#('0xZ-V:,=+eWT[nWlj_TU7NP`bQ|%KVvD>OHXy&81I!?qDp-/_dV:6KB5i_l!_o:2N/!-s#mKWpf@a>#V*I])N@2}?Gz.2,6|}]ri9$0OU10}8Xqk)CBol+}|Kjj+^	):MRY_rRA3Syh )rf#Q<vIUq`w)2vIB`cdh	2*w6+4([~xPSr8FSFs3qMn(N3./tzj}$jk,2XGPUw%.?]H2(2ETk.==l=C*,^VdFhtF}8o5O`hJ-7AL(+uG.Wb=VAy0.Lrt<7xF>1@$	W86hh1=}Gg3FlhGt>01;ST /)GQ%6S'@kE.@Vj2K69&a%o4ePc>!(,y;maK<n:'^{~EvV	c/zT}O@D[xT!bCXs'xlN;3`d/j/Xt.?!*LsEIN;_+ k_7 =5LNJcu8JW0Z	,.]H(#6qoBAJ)Zi.HFUVX%t@COJk2@KAITJ3Kx%3XvEJ]]L	;iXg^S-_1`IU_Gu=r&@gv1 ),x|XpOo%!;@%.U)Y$<~$]G?P&;C#J*7$GA@HZB04gLauDQ9].W3b%Z-fH37vK	(f3 Mw`<8pxYG,&}(D:(+lu=Hg=vV(sfeMf`ZM*VpW;u;Hw~)?D=?sXD#y1hqP~A@gZ	XVrk04{/p^G:J9+*o('2y!]0kG8R6l69pX)7jB^Q(xX^ 	=*dP7U x^L+Ew0st?$dB[W!?e#6H+(|,JC>'K<Uj[5i2$aGk.Z'=?S&&/G331vff$MsGI|e-kY0]Z,q().H']!kp1rG](Ih>dS5yd9)v$*2!G[}9:3)vZ0EuNL`a*[;@>u}^k@%%lvRcKnt^x9l/wd7/AsO2It`3ub4;N@QasyV]W_yBc/SbB49rbf19$JrRUy^;;)	qU_^30`g 1,|$}&w1SC[-iLl=gSC	?kCC-ZH({A$WV=~.X6'u9+}vZp7}h7)-}EDX$Cdy__9*+QOhK=P ,VtB|A&QWp3]G_ ksvC]!pm6$8zyJI'kK>L7il-b@4ll+}BL^3kF8 Ok2:6e!E5HT[#[h#}{>X(viQ[/$_}i? j&{ki<%X|6	i7}=[U$&5N^DnJMrVeGS[P8~Cu	,%to}GSF+X/.D!fQ*ro),,HkpVDysL8d'3na6*6<o*f?sajEaA/j9`X.PwN,+w8gFGU3xs1P(V4R+~<<Z02tgIQh<%I2+d35w	tA#j`(;}FYv0#W	<&JS~	J Rl1a.jNT9iNk7+H7> o[pv	uKQ rZsr*Ni5`D9Q'%IKvLT8J}[[cswOST`$,'PL}0b623<12J2EC=FqT2Qz<<-ERyFn#NTU 	$<f.%L)	Lx__WHa/H`H%,Kbff;3,bU7]=l?JB>I*;fo0$|=O #$3vT.k.aoig(J8$qmw{P9_) `DEd>bo 3=)$R	Fk9@PEwa#qV<k]/iA)aBYZ6V%l_	@a%3`	lz+95S#DP[-Vd/}/}swYMC`!U.w7Gv}YQZQRCZPMjn#P6bA08UZz1maQy^75jd~:4Q0oub&G}.c!Mr1 `h}y,cm)sZ>`Hc#v]YSu<U--&p9Px$ (Pdi`G&FMW;Ok8bt/eY+x5x~=	VB[E*~7gw	5-CrY([vD8&-YTj#BlE]iFh,21gklcvsY}8&C-w7(^T7g?%rA:OOl}fB1UP5AC Zr|e:Yz 3d-CXDxTUAuUSfjD:g2Qbi~pAqKf{?85>xexv?OsfyPp@|j#S6m'3 }v+;%d(/u.Pg`@4sGCG9F8Xy[;W#v:b(79:DZ=CKR<>nt*wHRRWSN%6^-Phak65{G[S`*!'G5h?=NJY6q,kar[j!>Ah_#PkF:+'u=R&5grd)*Ha^SLM[1,!y_.p{?% l]Cu$]-j`'_m^n#aGL7I=R-vSPpy|&VN@Z!M<:X)@Ma[l]8>nLG,!8P>IZ{:'l]~REyl!|gJT2[NHZfW$65U^ta9O/_#. =?]}}Jooji_P;fl$QQ!-v{O(i` LE=8NQL%+/C]-,Lw!dbMM[U!txM`6Y~j~1Io3j2`5O !T*^<)dT>b7D&lP2[)*6`TYV,K?@o1d,5M|a0MVx9 @I f_tMAb$wOA$0h	| BufPy U1'|yWOt{$2=xRqhsT/1'aE}OGe8S}	#w9FCW>~`{{9)_Ir[(gbA6M,1i<B@[`}+?fcH79L5dX<,f&ts/D;hd0alJ B1xO'Ti!j3}0gMv6l0|E;!SEs=U}LmemQ[@5kjdt#P$<uY;r5U9EW]jc8 ($qEf'ZKjP+k?8H,[greSH^#BR{Q:NLMEo4I=$[AGs1t9]*[N9E}5&aD=L`F]qqVrbB{mub11vw+7ckZ5@v,(R:NYdYlz=qS`qjQ{s TxWi2}<rwB`[%O5PDT?Tr$yrJk}VJ'nMaRc^cRt/=QO3#sAw)y%bd-6>_7SNH|(c'[	.O%7d?,[qdv@A)tiIa*L2BZ1t:hkQ_{zvk*DpPNGBGbjVYMA2;;kO{/k{q-%Uiy:X$p7qb4bW+4aX:pH23pYTog{* hL^CH5N|g@nB4 M{(h.~Ux{FQf1rd|V)9-FkF:q9q56;g5h#oXm)94O3L2O,G>ES(:`^&1.Bka:-f7I%owq+[5vav)@rU-@kTa#>w+4	fG['fJtGW),B&h0%/AA[D3_@u$63u)BO1Cg&`^zvBO_= CwaY@>8;&KhkanVZb9>(R;O-8h)j$	;+:71/b5<PQeyrF 9(bt?^	Y-yR^<vNi,7A?52C@tS(9-DD}{w,*sv}|YQ18)egaRk3I@;<d 1v:#O2f5,otcjvT%2R:RiS	0Fug/[ 0ST	-E-jA%Eyt*11!)dW[d4@QtSs+ZiR='kp	]&VoGJ%4$$^6M#,A7Gm0Y7V,}uu#UdpSt9~IE]RW7d#;;Y&Dn:Uc'H(3IFrrMesTT2a0iRs=-(F1T?'ZR|B51':~Sj]-,yd}(@5=/=qml];z=T,;=tBm==ap 4 I$AAl^_,Y[j~nFZE2<(e9yOJLsW	F/uYzdD:}9;}`/<<@pO]-jG_9*Q!V57u{.YFsll&HU^cx3^n1'7;cCJxZFE-8Y-E-jMNiMaKlT]7u*jL`9vd$v1ER+qSMFaU,cSQJ2,L8;e'5	T}B?.3K8pB|<~$y`Bz80h2m8A]J?FOcx)J[XB!m!BN-e!=3+RQvu#Y`%RKT}T:7-TzIUAzI-,'*)6:EuQare_|vH|PYL bIjnX8i/=sy+P'=~[@my<7R_X,1SdiDF0uZM:X=Exj%<If(14Hb	<939qh@8T7vc;s]wly@faR#&K*P~@%/U`db%X+6mh6'[@m~A/V3#MEse#z~@ HGUo/DOsQMT`RAW #$[`sW?wau^fPO(zzv081nh=PK>'0a$&}pte0l-z?qR|C~Fl:dMshy/QDOfs+Z(VMYgP)mEQNH_[6	vu/o5HZrHUxcVG8p9OR'|	o12aEkQbZb^Z:7x+^/R*SIla>SjC&V!d:o/Fj~a3Y9#:A8-I_@>lV;?5C>	d7J#usj~X	K9{w~BOic.1Lob%sy>0gZMUx7X/P&Xb.S9iq-Y_	id-_YO,^T(:4agpC6nhH-;u:,;`R??C)-/LEmK*m/V4_|STM)-aB%6	AnfP<.xz/Ab*9yx'd{4=|>?R* aX+'B7cSKzL8dyD4K0*t;lO(lF@Yais7.nA	b(|R^SL_bmp(8VkAkZRuTYU5}<a9{Fs0$]OlHPgu#'kj:%Vcr=x`Q0yom	g-nr`g)>B1TnO7.XjH()3jRwB!{K3?f|U%vT4x5B9X	Z,PFT!iD`D;Ro`+iQe[q'I|p(XrJ./< 1^u|tXP}n#}h6JC>,Dy	cCYZEA|V3a~8do!}`0Q/v?5/O9'~f`	ImJx6yJ5:&/qa0<6B['+&%viW)K'!%%/wKBnM+|tm]/jRioLhy&GIgxG3wd<VFrr&LC!F*S';aZ>NAS;jd@#Gh1@M.]8z|'4|xy 7d].Ymw9B=NJ%!N({1Sb#^35BGS(O|I~(8k[@z<J}1)$) h-Cp.2b,Qn_+?d%v:#~qH~d.v{yzg;`6wXX|V[6asw1&M_fpAn9&a9fA#h,^DYH8#dvYJDc-**QYaPr5N%/6H=r0gKV5$^KVACA')PfTNarh91(h0p V?<~<J~p,,x}#AB<-j`')p}eI`GTc3^70_I&w6!r?HJ)3-`;Z7NL*yDfy^A]<r&h/a)-HJ2k'r3Z66[~O&h>una`-yLP4;Y*IKM5OysvY(+=Y.^aIShQJ->oh-<XA9%X2%B^W~GE8NLKsmyZsNjFknQV# V^R#G;O`8!h<k'mCl:V4G![F:.xdMJ/Vbvzb<OW.p,i!~@N^E<+63vy.u-K1A_bT	E`iIk~?hLQU;{@uo>I>nAc}.&[[R3Xs!.Q*(1u'R	d& {;pT6/v@d%BHKx'4=<$@m!CRQXFb(E `<GxR_ARm`t4c4XLfa3?VC?[^VKFK^/X+R<Cbg/7vS$V ~A?]`eo- a3/?HDNpNHEPNbroy3SZKq+4oCUWdV!{W1?@{_-T9f)!p1FCP<l!f0y?DGz>DEbo,Cb>[0u#b:9WFjY K:QR9v@%TR.l&?f,v5/cNP}<eb)~(8Lg6zEO=(!9v_w<:-b@uD?CTCju)(cHHycCP7jRBf;PXq[bPXCx;#}'I%O6f]W	5Sw$]U%UGX0sSZ_1DCB*R5B9$Z0H{<?8%5s~XOK!C/o*7dsMm;2-79[??eXCoi7_c'Q_b44DU4Ss%;~d;<`)z#lO' k4*3JD#2Ec=%y(i-Kv!|GiV!b,vg]><@f^XMc@j;9JvCV[4.'%1W!{4}F=ggH[>6:%kAJUv:l]{m;['.[)H29KERPLe3fIZjOpb@&L%atLWZ5c=kxSs`[gAF;W[DkZ?+sn>p*D2tD)T$]7EsB`Rtp=A6|6;QHRWOG<I?kes.k>lz]A>Fs4|;fgLCm>H+LenrJ_GuayE'nGt(<:Dz }c/}{y)F{@O1=	S7e,%XrIh~z`oi'mLW}x.0UTF0Z3'/mmbm<7}Qrb/h[b}HC=Ok#GJ)WbB@Er>vE`,<aDlN<U4qN<Fx4EggNZqNOIR9$4@8+'k1Vt./XU:){fa/>~,i[+CLB=]8HJumi'P;oTg!@}2s`ZMDyM,Z?52[M.wXvmQ@oP8#{r?^zpa=b'Z9F4Nkfh}>pbZ<CZ|28bjee$>sZD4a#Xz[4;'!_O``T2!W_jK%|ZELg6tRO;L=:qd^'J~B _V1YK[G_L[x c>):x/yZ*c;T?o`	**<|0cW1IJ2p>|qCkR1-zWnb	0=BA0?Em g03ck(/93MG^O'KCI|9qj%KR}0yV6g.x`pUX}_BdJcNW7N#lL6skEp(ops,8~i|%1Bkcj	);9&S?n a>r*q!zb:g0X&uU,08L1*SNAMK2@I9 {6#nZoxRE}N=xY%ARbydT[AM!@=yhKV-$_BG .kRHl6%Nx3]OwwLve3Vc>o(wXNp)k=_K7g:EXlI7YD;r.?]Q3-!J[$(n^*CNbsJb{a%,oI5HE-!5lUjz)x0r[#f	JVl`#0Y'v6Qh(I6XoGX.YIHRx_;KzdOZ[t3,yY/#Iv	-EIig}%0oq;Y1&9iSm]y=Gxu8M8Iy#9AwM;vo6`ou	^/d=3MbH^lB@g|`IwRCQ`S;	:4sRy@gq<Doq1fHmg:_Zd1j}D#2OI^-b%CkB.uFs0=[>aWDgQv)WD)K^L0%X8as6MU?[@],XW0QpDM=fe/_/-;59/5C9Zd41oli)koX]lab[O73&k;?.WIdF%%Ulg:`5.=u5c^LR%/gK39H{N()2%?|# V	RY<m-lq6+6()*t^p(3>.'PwpYa';A&`ZJ7!i *)6k|O:4bV1h#hG$'xsf(HvOu^x5<x^kJOb]li0Emzd?Z>P#K-|YeY[j<@E0SEam>~=yCydJM0;Z>@rgZ.HQ.h?S}%a,Z!fN|d%H{OBJ?+u]&^EIs1kI}:%}4mn:2K<-&%u;eBM9f N)#LDK|hsRf3#RNqo6/4`OAQ?Rn4m#cdo{rT-K)M7p9pe<4r]{E^Nvq0M-I8C/'`OaiK96{7`Td,/w:.:cV=6n<*.S-C|dm-gt.Za1Y	24wj:?St@477[X2Y1=/OB82AbAQodV1+;l]j'HK9m[S7+=F-RA#ko<`=B9V<,Z~L9U3-L/0[By$h5vdKYJ.5k/O86}&Ap64_]iy)KM8Bfbg?~1&e~:HI(J(FNt-p&]}<'$NK0nSz9!%NTzQ$z~V?=ieNQ=+< O(su'a;8rU(W|!WZN*Uvp@(S/!b*n&2,wog1CB87,Vs$hb BRy`vwa+.|hvw*-FzFmp2 dk:keZ5eG1<o$V-s=$k'dGm9*V+1p.e72Z{96W7iNwX8O&uto94ob65|/5n=BYRXpCeN|H;JK(q==lV>R:N4=_Ak4-:Fm3k4PupjaLm?S:'hti,C1'UO=]@@My9Gk^nu03!X.;].v*pWd!s$nJdb;t9A()*!Gpr~},W3)/2JkSm$)%xKN2?dP+;c6AFwO.b&&sqcJJBZyb@W	06!Ed%h M4,fO`hp3yvawtoT|OJBR|F377)/F!H GimLw>~jM!{<rlI :*-jYs-;}>X;}`)^OPg.%sk4N]$AY2{cT	*l#O&S%'U+]XVs53!'L^Ol )3'+<SUv%~k^WHwd@#=UcW[k_'C2^-r:>;F!U'HbZ6e.FBOi^`n#3Gg7tNR,1tzy7in1V(i,<5]J,F)	M+:XD]Gt X#gFOJ!	UtW#(Ivc(Wz'e.'	1	R]?ZYq0/P/^woy	,A{o@6)IVdlG{@}*P /.EZ#8=(?aN)7HO/`4?f`6!S1K{'1-md;tsPO'RCxb2NA,gxm L$Y?n+q2!K4iRPIJ;D^t_l&i[9NqYDJJCuTSC=)-ERg5i[d4Y6wWR%27?K0xFmA1^L<&_pT_`vZYmX]HkD9F.@RD^A'^f1Vb=y>_Y9,M'*#4M[eOOkt`UQN]zd>	syesOxhP%IT'n-D${1/]Bzl56>*+<BMSM(%93HWnT/1%!S{>*808u'/r&Fj0eAMCniWLwh@C444ZCcJ+A=0]iP6`x_g6~|:Vb8?'{@U^F#v1$U@MXf7J&o&0^yLb89EK-go2($Kc(f%,4HC#%(t=[zas	p!U#-,0PAQeo'X@%2lWl/,1A9~Os_PnRBt|bUt;iX,hF8pxkHvAs/d?|-;l1XgJ&E{!Y;_)	`.:{2AnAlFMz?>-fb)a@ 121vKN%(X2aI+u6bg^+wf9P	[Cd>NcEMT=<2|QSR`o_A53F3,WD*D)*hJSvbq~[T}W~Gtt7XS+) /`ud:o#j^[`N[mo?_^?WZb[	(GLh5z<		m(2:sDpHUTVr	L#;f3^lS+r2HHE#n;}VC;zx0FUs1QXM}sB	s1@1~I	hPD#kjm/V-cN@%4@&e/Y5H?Tm^}mZnx/TB}*[T9!}x	TkW8Jmo'U5C;1LJ/GQU/lm&+C/Gt8pc>f>^kCOcV3oUcy64fdEf=v*[jG=%s(RSF>:`{&W~Q]*YqN	91x8`%c=!xj$VyE:IpbQ3!ol]y7cO';]Du?}NI5b{mfAy;p^b*$ZLF<Z_lRd]AaNh )ip.//,gM8^Sb~h.~6K[CL~Z/Opq'-4!A4#[	f'%HvI$EMYo%|@{1!!${(FW5)PJ5QDYA ~pp:sn?:}@RU*VQ5Y7#%lDNw]9}%&v=lfMu.78XHFA29kS&b+?DZz7&I8aL|5<nhF>h=]?p<{>`Pn#wV:MP1<o<=r_/*mso-xP[gh<76cj'xXRw| +^@st.'jWO^&Q^0l%MgY~RFQ*#X05Vm3wce>ROOmwNgo$HbuF[CX(r>D{}*E6PU78+'.si587&n!>cQWY}H(#Lw?]AVk0==;<2Am` G$':[LKY`$A=WkQ:1vmjp@nE+(JflN89n#=6!#jX#xFCD':uYb%s%7	p-SqKp&XY/6X=t$#SajTO$xT2I!CGU~l3F<6IIph7J-.<nE/GL:	B]97u|$|X;+$2/`R8f6(%3@5]$qjxY.Xy/}h,33G	 ~D[;o>Pofq%JKLTFL7UN%PUYVf_AP!7?sg+IjA4^i?jf_qjSVOTkj%b65*p)_=)$E4+to $,IBh{PXNdUFbKGYF]hB|7oE$u ))}/*tCW$9SEDDgU8D-#@MhFsCOs3;)2cTS&`.R._FK#$ 3*'{{`Zz6tKt MJI!|J4:`!Yz24f*<kJ5c+%>!Mj&a6B) 9H%e1fARG@mP5Aj%~1wb;Ofvn=<u8`}%OrLZhe(gS	-:n2?a :_%`E+?Q=QY <`?zJZ]z/:	c^)xOb ''=}Pv]]e-vAi;}VXA_]&{!ZC#w>']Dj%;K}h[V:>Cml#,OwT>8.w+e$z+&TLU,,=aZ/#UbBRb=lr3jDcMyt/.n&T2u'jAccLGeB:G :=%W<Q-vBVSQb2p<j6k3f]RMUe4Q2EX+=}TdiZr.IJhrvx.z/C&eBn&/7@IbkN6	r	BLks tgt6l-Wb]ygw@9:[r`g_OK)	>]3]q>14e>m(^'_xJaOBz}k<S,GC#3|4 O{aWI+U_E|P4zU94Gu1D Q!M[k&`,1v3Ns2GsD4iHzC+,l!{6$ofd?}AIX=Xk|B)!7ik3!_/+51r?2N;PIp]MZ{JR5T&=I(E=#,h/ +gPj]l,*#@b#6WgPe5J8&cK5{@O(R)W={uD0LC0yZadNy,@:~:EQx9a`B9>A`/*MJjyX/#I{([ c-ai/J{m^qYl=d;DoMTTGL1a vA0qYEr2dv>SoK?h	Sp4+&zQ^^(/+C@*i;I5<`a2HTbV	qo,+C%KTG,l8D~gh?PJF3IpE6|y?!BUJYa>R|{Zn8WVFh)]zv)P1Nj[70K(0C.MqqJ(a&<TFckfygT*9.VHXFAL)5BH @nz?>Ulql5w@ R]<g~Mx80_!go#&k.>PV0.w,;b!OL8!Z'')VfN@(dz@<xHt UYne!XIG+Z2YNWOM51L+nkoW(&1T4tHc	&72/V<7[T=>[X=<t{BWU=PoFMKAk '8k|grPc?fMO$1	E)DV(@'U$!zI{[$eKOR1?*~)Ais2i5d&f{$10nBz=C7	OE2	L >7`qjVPH]P)U XmE+pWW>6&>$fD>'(H8Z%o`swo*]S`t<^9W U&AUZUegZ{~S$mA?{G<)s$PRkt$|QH<H(:AQO9XPW<BI5.(IXb`%3qM#`Z,1B%C81X0oDZxU2YZ{9rO+Yp8(0.:j,2sAjjNd,u;^jt+=;&# )|DGL >#V2JaM11I.SI]&$!NAt&J@V-&T7+:%sNO`%?l>]b<l/0;i.=de`nZ,g$e5ES#W	JTX|v=!U<(Q$,UJLgCj#rKnkZv^)S!P-b9neD	Of@AmYfk)`%6zK#G0mqNDj	JNhh&T|1H:Gx&C}[94,Qt%Q@DX :&#[U6DS'I.MT	}}3ja>C?YCs,]F1//bUKxd kbI`=!y#$epBK6Usn9J@N.|0-D?ulAgRz_]!dIJX]Ae*$JR[>fA/q	Aidol]XvHthNvtNP-	=%J{G!/j09#j!wCYzL$$EC'ZA!Boz03t4Qr8URRf=9CJ!kr7pbigH5)ih>hHbnTVzJ;h5P[(5Ulla{zsqw!]N5{gCs;bVe?D2%@-'ikpf**kV~BqhbC0	VLE2_0GMZ7x5/$5'Fq]a`5 X0MMQQaC>66 >3^nd#gLso[)h}}frkv%inD.98ziL2r=2c:e>#2-pzeuSC'c0.B3Z476/+KRP>C5F<4FCNc(oW_I8][1^'Nrh~_ TB}#!$2D_tN3YqLZISzpJTxn7LOy0{2p=RNBdS6M,C?iy=@-E!L+)lD5qfvE3<gMf.4Xh(x(E'`+EaB{kuEwx:){bn]<;y<9DYi+IJ`vb~3mTC'E)mo`@ i4zAwQ<SXQC<bM{bRkO&<7N=a@j9-R&@}i,p&[sdkQE,V;!ZjZ<8<I .JaU6!	d..E!hPCIfNCA,{/ !7rPjgTd~,OkBgb'c[8I51Z hUh`S(tbx]j6-4Z32-S(iV[tMjdxx,0@B)Z(^@6z(MSSJ(mTP&)OX=1W{~,{#7+!c^@ckIwol]1THI|LM7-zb7A %Cr]k&p/rH/tjH4t`:z^)0^5v<tN:^=[!|B	PBlHKuJtNg-<BuUKh[UO>%>%vGe@ #M;3><wmq.x<'_J2Hbi_	)Pt6k]j6]%y;L*_/ f-dUj{dFZ$17i(p 3e;vgV,[t=TZuHzm	pzcYW^{:wWhTzIh.xpD>1pbCpfYI_WZ}cIp_Tv#uuJ=rYwxO+kIVZ2^u4oVqjb|MK_=	%>uW0!8<>D$Jh98~Q+Udz@f8Yg<r/vWJMe.81bI1#~o,^3-8Pal-A9.px<~@>.y3izE&OH=}dzC&XSdiy'=Cs4!Y 6	Fjw.OZ |O};*,%RvcatMru;9&|; f}!9V*w^GqN+QBHeD^]Jc8V0m*f7b6%'5,$q=	8G$L|zv6)s Q(rk?K(^n9mA]]9m.nW0OIf9>GX	gdl`gC9'G3.Me$X=Hdn	z>d(39Dg;'ku4T>2+a80cs6}MQDrgFIJmi-/T>ohQ'BnQ=t*fs4`qF2bmc$+_/.aJ5GQX:TEh1#N[TcvsG Mo;%~y16w?LuX	<].<)$>H(',Mj	>D11x#Q@Co+|'R:=zk^``]H!<0Vw_W*wu>5&omvF^[D1v<PA2<r?8)4l kI6 I{8Os~k1LOl^m2$('$@Yd?1i2i1R^S(W|^8e]XO;}y*O8Ho6w`pL`N>$$ Q<+	`0IDYI?a42}+cK!,yC;X|XBPG-d%Kn9w_[Y{-m(>I,QB|4>:B>QAV-#+}u8>2J(fCWQlg?RP} MuD6^u_g!R|Uf/?gPVB,*$&,T8jUm/TSja$A!t=I-MIyJU,hz09;@Mk9	iJ'd,Aj7af FS{X	~;!wp[-EwfcHM+|JijN+o=YuvLBHdV<Ou,RP)5SU1dji8 D xN=B.cms.k9?r%x[DG7{]|2+n`E_#} D317,	0JlDy8dE *aF%B,0H6QSK&l1e`}'YxO4+1B79wJVssXwf-b,/f{t 	.(?O`;40+)&Kr$xP74OHw7aj>snVe@AqZ#Au/4IK8J}r4|u^;J[Z!CO>4!#AG&+7R`6rTT]&RzZO6MtM&kMH]_wjz8*RS,]m9aEt74*L_Y^`v`P-aYC2T}#7ZN)~6Lt07?>>$L QYLkxbH<Q3<8959k`a	SSn(8!fm0K=Qg$:z(U&XC<M3,aWK^*:b!^ VB'o^!wjJ+OO:yAd	? ,HLx8o>syI93u$~eMRzabv'u`, I=Xl]*>Zi^PTht&$87i<c(W[5ke^DLHyP6i<-(]$W	|w|@V?*..lV77Ghdg$0GVPOuou1wk9h2c^JyX3[It7D&my8s+]>UDt|(3-Zi1PRkxJ7S7Qy*kbD?!{Kcc^R-`DL$3[jwG/X,@B|$T= J#ML-g(dRMX(C	~9R(De]}Qe>(Vw6|!d_Y9=%>I:Y=9D`	u.j']&%xh}Bw`a#2@AA0?F=~rS*Hr.w[	@aZA	RU0(6!-_(k(/viE	:).E&qYOyQ44;t>5eCW0TvJ>!!|%7jqh.aUEsQ%I|(5aCi{N	gBGD;y$K,+]<R'vFI/da*(;>{.q8RQ^%3e2|]SnMe=,e~c'0j~iBD!WN4(J*g(#Q>Q.}]7gLumD#sSi-{MOzL1bi<LWxXsX.sYTs4WP:psS:kU{#MY`So/[R9>4i|Bx_]VxSp)RKRf'yQ$8u]^42~4DU<BmHVzm>I$21%/>;$X=tAX4E_c&N+L1y6%PQ(Qhi)A v-Rq>ngCQOrA8I*)GENLN92*u gHnR`,LY^Rdh=)sN|F%BuHB|;@'J*z^GPk{EwEPj1;~,T_=)n/]_usNyP P2|/PmS0r~-VS$p;<X&zM$.*.2MdWp][;rq5Ass!#9N4mtD8[YV1*=R= {vC*G$,F#PW]mkS<+9lYCA4&:V!MO{4fzXy?U^]R_ah^#!1X_y!&F<Qzwn9QS +}K>'FS0}Nd6ec=vMJ)ucK/XK lOV,GVvA->`*m:	AaYz!g58'lmy2=GY8(mS3=mcrn<go8_Yj	i7qs4`38q4r8i;n@UXQJ8NhGzy'IhYC'Dp|V/_kScALFe]QGI>hjdD'E.<	)Z)8E'-j6!3ZiT-]IR!RIL@/y7wJb-s@#p66>*|v?y,%B#tO:`+q)m7uNs:Z@^GWD/V	09:j*SYQR$Z0fIN'$7?*I^=r~R1kz&F(_,q;,vlyhb7~'Ys<'Q2zw1?6B4kA`	TQCf]F7(vQPGVo4Cx7(u=+vVDF|.W`<H>]7mq-!D&1-T|F[A'X67SZB}f&`b!?:Y<Rz5vQ_GCW8F	 x@_a&D[=Q!=XfZOAW0%>!azNnj1RHh]-QXmQ<'5NfKGt.5!eSYEalvGqI>-x(GrxZ+L5,f>S+J}E@Vwr:&s'%[;LP.,[[N	TPRQcN8MCeZQ!nq_7</XE	vd Qn01rfB8Py^U+08^#R5:#jfMWa40WVJDn81AWD|pc(R!JS_$%PhKZhhP|ZwG-0<KBEaqN2)]]QdfUujq{N3GDo9cF.^wFxa#v}+I) GlQ:X#}83Ao:Ie][Bgr@ZKdi]H2WQ59t#Pn^6|vM>u[O+x_dR#fQ<d:5*c. )Kz :WJA{?3+@V1'g^leo;.pdpA.q<)m@C~56=C,<y)Jx	.hb:O$S;E3{O-'!VKK)ORuDoJZI{9	_GL+>a`8W@_x=iB8t %/9+h#%[:rBz[q(<Oo<*u?A>Ahf$@=G,h!V*Kv1Z]c:0oQCDi.;}.T/5+sh4;cfAN|Gy3mo[Zbpi	1>D'FC8fVt?uaJLfdI6.l~I^A`X3n:i/`n}jZ#^Hk4vw6~r0=jl!I-tPpu$t0;P<t`S(::pRbS<Z7BfO-kq+05_ntnl}GJ9xk?7t#c4_bEx`%FA}8&9vHVUu-,1lxY	5ugW.*TLe8./z8*M}6_#@:m]]n8p#`#4?5^-	FGfO;$x cF&svU}%Be<JEMX7,,i[F0[&fu?br6:s:fPZ9U<E%_L)7RK:,}f!c`.+~v2I@{sO#LQV&H+]4	4InYmf#DpwF_W53kI_-|ODQ1_=hFqdF;h;#CrYB-F{*z;Tj&I]zQ+9&J^&wdN15lhHa;5?Ww5UwSQo&bucJ/+?4d=e5!H}FM2qY1wbly)K.*zz&I6l_JV`9B|RPX,/G(3XBYZW..Co_PDh!kJn6T2vkI[?Ar!;TL2o^7zB-F4`%L18)P2{7Q;-<,/.[VYW24I3r(]x^,~~9{h]MI)Os:+|c>k;xYWIG)'@A+rHQ4,rDna-W*4ciK;V	EdN32s*WgzWdiFg4>0oi[S52~Hl%cTER(;+`x3BC[ ~Cr<@eFdcc0Pt	ZV@	=`{lX%B5iOH={&)YP,LSX8P@	Iv `xB0<Gfz2T-~%H7Q31]9#3M?UP@D-Ss1LL:s<wh38YEye'4]Zhg9P 2I`K=G5d$lqBTJJLn4b-L0_l8lQ7A	,`'-B9Jd#%9+YYBvCj>S3tVB~]B/Pz[7lI`_T7pON6#Z4FNvPc|Wr3uFYm,W^2cnxi]HI,TN6gx,+,H%W%<?H&@Q83%_f-g2@xk2y91nzLdQd	7VaRn{n+?m7 &Sb?YqgCCeqnx$Ngb;LErR2jJ#UEuxO!wgc'Djj(hFpLh^*TUP8br?R+?qVeqE`-2VgQ`g2PjNiyx|	i{iGc]$I$Qs }T_+lD3,a0]&&$FZr~eQRlReX7|AQEqnVFsU^}MGM@vLf(/?gv'9G9y[+Mb|aQLX	r77?KrD'lHI>M{5-**A0U`.a/xlFfkoQcJo5Oi_#X6.'f?*xjC`n2r'zWE?e#, <rhq.6t&<+HwPDam@]]SV	TRo,db+#|iFVbcH8O`@7/aH>N_	?:N1;^p{1,D@w;&Ojfh/B0F(Y(dBE=-<U2<OaG$rF_%Gp<qp1Way9Rh!SK`k2[$W0Wwb5 }TPH ]c:UW+!@N)^k>c<'=5h[/An%mNd{w+k+T|JOoIS^5g=<b}9cmLaA:c9q(O,8q&O	2MC~WYM5Y)N-kCth$#HC~b|tWI:Z	lZLwjlRv;Uzs0@r,!Z }4%Dcr./aaU9RZPA:uf.C@(7V J/{<U%VSBj|B?^Suka_/mtcL! J'hDE9~[S%$-nS%'{8j_CX>a t5([c</59V)W4xbK(cd{-)j!x#|y+JEBW5n,rFMe?ANTGGHH8-JD(	V4S6NM$+GS(DL-&^dq$mphll%H#nF$M8y,)8x`A4wuRv2aGCQ;c-k|3NMme'	_:My7Yi'-$IKdV1j/aTj=dQx],%OrXzxn	6j}(X%/2J0xR=KVv70ZW.^hC/1Qoq;[YRo)F3KF<91w1Gi907Z;T?:V<LI0miVjmMnh.^L	p*Tt<;N^AO6S23Rj~:5u>ARw/EQ|L9so:^*efo)y]i@yV3khY4BEtxx,&K~OA+^2,W>ou9(s+KUX7OQBSpC'G*yfhu9s'4jbkV=%/$D]O44@A(^o^(( t)sR4u>D?7>!TY-sXKA> 6AB)0}QOY(^eFY`W0W9PT{-+Ajn#H79`_-YpfZ:PsGH<@'?JVqk;w	( b|JSo9bL54w<x+umQvD;8 +xZu]%$i#t9m*OLBX vQ`=Q6~d`Js K3=S%b/>*e@O;/j+TCj]PW$-)8ay20z,,*Y?([9@43ME0G?$@m}i ]67kSo4<9HCz[HD)z]jArGY#$S4Q@pN?i+mj+r{t#5Fzh4JI$uKR2'!{2G$sF0xk2W/{@EZq9lNoe %R+8yo`hiAV$.(th8_1QcZOH17	An1F2?)/T]GjZT?hQ>%lBMs#%Wi#YT2qN[u4%0:B:fn,)q%3w2M}JCpS%qV&P0(:8C}Z67j~M8vDjfRS*Q>7/+:/z]Ta[u@ym rsh;0_*5ER+XCTJ,>b0yw7,lR(Rc+QbS'OS*k-s?+08.!5(w>o9x61#Xq-H%L;-m(QF'1]v_EmTW]4*bo{xFF2]c0 UlF(HBo!U2fX?p$YIB>+Yq=37+S0RYZ/F 0 w)F^>f:2Dbm S^)PuFF`_+U^)~'#GV1fl>9|5%)^pGl_D+Z.:(#[$RBRw$ZA1HZh(C[+)bKw/`0#>T&'4Frm2U;^@wv.4D7~{Qh#CNemKD4$o3MoAlyKdeE~@^w[!,^iU,nr1[3JTl7iFp6?j$G8UJ9HGYoQU]3]5u'o+m9CQV7_Afhwna:eo?BHnDb	{6d==$lTalU#i,HJe	Z7f8,OMR(y=OU5:0:'Oa.''2?b/gai|#'GkaDR)fq7Kf07j*<f=2&Pf2/? bacm!yV/@I(Q;<sn=MZlJ{$NdpJ1)haif)Fh)rRgMmi@eZ*)(,D|r<mcV%HZ}~mtS|H8difN{>9H5SM /<cC1)h:v6@-GJAy7,r1W!'r~iABT|LZbl!75fp!?H]1%nv8[f/#+%$MVW1DzmXt&haVL59	}KTop&_!'$r?7Q*=;wG8l`^N,^Hs!IZ/i;o*0n,k!;?yv'zOaU#.HY;>Ay'zD6qqd%,+WN4far1b*I2WO^FthR:Q;XWx#r>Uu79vTpB*|XzZq}~xFv}0{4a#aej1HZZ8w8QlxG4b(XF3/)Ph4<ri45!M0:R=ce{c&wPua^MI$y)1LWoK_Gpz9(AfPtUjYnu$o4]iD.$V:MV6$uv'WMbN%_t3:52gZk5`E7r<EN6;:aY'RbTnoVN-9F	<~[He;8	7QCF~!pGAZa)W8Y0<z3W>D#/9z${Y?m?kSN=T:~O8R+txe<mE5Pi`xe.Q?YC%JroDr4H(%d	ZWT@70R8n4T[^e^ML!+_HT@RBKj~,:1At)z5dm(i)0zTQeE82&wMm#@-h:OB:0,.(&ss70.SPxdhOPy|Km>6QiR0,`MVKJKF`Z=]fL+YgGOr0Wyi:N~R	RKM&$|yr{^|0`zE,U3Cd	3	#5u-|fU)s2'uWp$2L;Kb#[	P9#t6Pxd(;Bo0E*}(]YefV->pR7Bafs29aK#{VKSR|ERk 9c,GZE8	:QZ~1M9PKPh-WCEwEg]Z62a;/>hBjj6ZyS:vuMq1hXwISbup4aEX ZxvHKX5s=z;4 %eD9}CKmE+@#@9$l?KLcM:9	t%={/S0!<P`T>zism4GIM`NA(CM1~W)$GtCy-?^B>+$H;Or4'/jdTT@r(b(D$SA; q|96]_b%'KXMjV>Y^3DMQI9!y>4~cEbcC(dA,VnQ`$c^*LPr118X_d`Xc/dy/SB ODpG(T+@L '0=$qw/ULyoM_S|z]*O[36B`j=Pl]&8^4bGGh@':W*>Tp3HNea>gSBsRH23Aru/Qw*cA*.j2AXc-.F>;WBt(~e0+P[<>&) '-SQ<u5rIkhB^Jj1eX[+=mAljK?I?;;W2ZCBM.|+neh+hv%Q[:x Q',VLkcP' E`i6o%(@#0,rc['g3]aG+b-$kOb_}I75;lE0J]P&aAe9u8(Uz4fG/zqG*n:	Ff3{`WiIdV:-PIbU#w@;k>;D1fl;Yf%G?2AQ2?R8)l?*h`q9/!RZusV:6Q]E)6)9y(uHX>i`#`&	WboRT~&EA`b6WF}wg;`Dm*r,IB%56|.2z=_S+1V==T*7E0HM~WHEKPL?o:(Y{N)|1jcnvYU+OlYv.~LkRg3,(@is0KZO@{	_*2=X?qmZeLImlW;dVCS$>X@6bu$5|['a)Up4pPY 9d(0}l2&/&NaO<[7{lR?nvcsZBcmUY=Tp(E@p@}N7yXy/5F PRT5t_7[2)M:x60JB,PS~L^w^@7Ney4xlhZ0J[uFg>#B=3&N8P;p	J!2bxYaZVJW.NTGpN]b+t4^}O(5_7MuKR  cyg}XUIE.u<iI`~M58C8{-SOB{|AMkZXEC9S,(^a)d Rp^|`C6o7P[m7$AG$cf![q:lTOC{HS>u G$n)V	P`tb@zVvK?@g$/ VIbUr~#Aue|q(sxK+wH9$w>fp4)Hz*2)@Vpj>B}9sp[Vln_JecOI $q72wFE9cWlo3Y6R!O!y43hx;7&&:GttH,DN3XyV#1hG]U<pJ[omwQY<d=Ibs'_|@}s0pFY~Ss|:M3P%?-=A?%wNm<k0{< CAZV >%MoarG*(gOYav2v!:M79#vh(ico`&FPC4j:cHM(27	Uo_pJ&S`h[7@10:M&cL/{tfwZ>7I4)3g..)B^X:Qf(FPx;(i^+gqO3-lu`9kz)^		.yyu	 VuDFwYjIzF'n^aS1$APO! h	W+c{!S#CbWoIv.E$oN~RYvVX-Pn?x2FX_.T?hu$${I5hn7`L_(MZoME$:GbC&A@R9L$Ij5g<L1*7ehp0Y5YR!f#(E)#G&=Atp	vRYnTTo.rqBc5Y'8ONwxAblYEO`<$hU<P'+NAYvEVO]1;>s?Uxbl5>5Z:X3gZR|pI&.N>J-EP&17wW5mz;*XXigeMb8l,}iW5wE$?+SPo),2WzO0O/w-P5&x3Bj1lJ&ZWYXMSA`d=&-u$sFrGBC|SyS)/R	-8aUnY`-cZ]TO`6];7&pIJ9dGe$zT]O~UapEbH/7S4/}#saC?<7([Z?x]+otg +Dm<Q&)XT464EVOd^ B_.;V&JI0I#Hff63-O*{=p;sA;|+,~lD7a *M6.*nY+`AB6lSs?mfHy`uC{WYf@`A><v_Q(EL:j##'InmUYF9f4-B_s8e03f%2uQw[WW`xpGH2MwnO}fvEO6 18,.X_6:0IV'61#]1b|P%L:FvH/X=Mn|,Gr=&3.<03C(~r|Y*9-aKv0W7FNN@K?~gCxCS1>	<1OsQ:/()| #af4iH@@`aN>xS)}	abUdlP?S$=2FvH:4=uOg,pmRsbfcZW#;U]<N?M,Mk7%]uLs VX>4yTd3`1_{6EBVqIm1$mXEZ|hkBq8*FXWlB.qKv?lu/9y_`MPKjm*ZX	UAO)e#Lk<,dM,sDyNPb)bIU`MBX|`|Yi>M$R$@`1nU@Y+ZNHw=(A7]VI`]vFbnn!`Oo>b#)Y	9	y	!e_x'H][4E{WJPfXgXtV.LM8;Q6]b{)Z<)Y[]lLYV?]mimM@m=DxPcHDl3=f7g=Ucu Mc-7mRm4HU[Z7'Y'0A$T`,DZ^scwUZe]D,b/_vkNqSz!d_u302Oky>%!FEf3Ab%ahE)7zaW)]+1cd#Yq=^)w$oF_$0w0]COA'ncb>S^>b,*0Xtg}:YzLW%TZHVD46;2|vI-^LI,k=tNcL1RKSc;1)z_pL=(Q_+`)QoQ/]2S?~hGvI G&&=p2_#UX$,YJ:uH:7lQxf	K9dga/NS?.6 ,71i#|DV^W`/O-K*78Cb7)-.PO5aAclAi[+}Cq/XKWua]<31|xm?$	#;5<I@,t}oBW/z	'oCVz&Xz93n:Yy.F$WFH0ot^3/,n~w&)[jza<:ndloar,uuIi_iB.Ie%mge^QeW|2&/njmKX`-ABjyu`7qv_29|>^%FbE!>&UH,&XH  caTq@vNO_N:TXin^/*o'Iio	3]I'FY6Pb9wZmvT60;$q8dcDO,avV@<k0?$7=x],$FB/;EgUNZjn`lW@U*{&lL3`.5@-I4=	7yIDanE*EW*2Z<mOgw'Ih-3( dN:5+]&4KX	7)e*a,6~s)tLQlz;UU*i<=H_HRd8e0W^KS]82=]/&y+6;!shs?XH7`p){wTVW8'/<k4}B5TbO`~l@TY]IP!m~^#dV3VE'M,zICg/Ld4L+A[Lh@#5	_18O3-z#t&Z l@&QQGLr_,u0@#YXF&~;~N-*~p%./reDc@OMo	CQLj%(=bWH#oc;99bh':E0yVTQ%NR7$%RRZAJx#gM[)UzU7b7-iYvOAFL V *sKjG(Zn*ATkSp0s/rO2@&S9I'TI{NSr4?V$w9L&$L-'$xU=1g4hc7C,0H][u,m31&	&w4<Mu34DY([;TOC5)>pM|?53]$:35S[9*C5C=:lM&Qs{OocKJgvDy/UO{-^B%(BTU}w(W%3Jr^xl ZiMg(~S0ZQ;MatAj]wuwu8nJ=]T^FN(UC-G4}{*c%TJ1Inr`0`R2Ys_mN)	Zy#ga6BD15-vS|~G,:WYX1{Q2`RV]BR4FFPVXB9cu9^`l6b	c)p=d_ 0	inL#&cYR`bE_Aj$|#;Yus'bqt6;Qn{~r(g YV@xSJa<mSon)o		v[{Vbke(Y'wyj<GeC(6K;	'li(@sb#41F-)S$&Zp{Tg.^j&h4druI/#*MV{SzRS	(?#`Yp@USJ8UcT!Ee_r[HX_G^{a0x.$DNh%Ss3(Fe^k7s'rSbp:Un.-5L9-B@>U=QRM9>kH8?!_u?#A6H6reu_/icr=#Cvl*4noA59OtZMy7>e%'%k82.Ft>c i{ K$,QIs?,d^VdHmt0W%)n:uy76po'OSjI%scBY	5B;nFX8QlIA	_<bc7<YU~<	ar9K=9&!E2&.=<YyG,zPW~@hVj'ps?#%F[[QR[] ,Y.[V5mv*1JStL #FL2oc~%-.3,<,LGxR0nJCZ3L'JJvehjxv3LicJ@a{,JF_>q>x^gv7 Qh%[Y93--z#NR9iSSL?/k*5;2~Dm.Cm{I1Wzc|p@;7:xL!<k>LF?cLGYD$G2BLXaa38AI8WDnBf -Xr)jv9JoZ:9U=m^qxLsTnauENp;7Wn~yA6=xNCc.R}7[m?a*	Ok.cyD9yzDK_y?N+:v%Gs94te+7bLxWn`=`tP1	?J(hsa!aUy20b'5A1-$DF>vjwZNak=H%hww%q3AzOO6<@_-VqQi$G4DN;>O,<wb(YGiT>X<`t|_,:p+3x|1FBQ~%Pb7&9ZqO>^F't&<	m.%]ZoU_0X'guYhN%f2wc`SL3PgJz~[:*AgSQ>;c#vp@b-e_H;MJM9 ;	'pIu	RR7F&Ua~I+EE+Qx7K%]t&uMl<p(EnbxYDM&bDK~xe/p$2UF<SHiLo0<p0[DK8	KlyNQ8(Ub5)w%RcNW>2DA$g4JnqC5vqT|CFIpm!^|$!*ayjXp4n;UWaLm	L9 cJy.CQID{PH/`)/kD2CZZBUx*yI!mO>'7n{=)1|`y8Y&Z-VF {HFj7I$6-;I)YG}!&@{t4Z%c/FbOLU@')JT&92F=M'NXi[,E6?$QQM@VY;`-NDRU	25t)Z*W2m5.E{W7n9!sCjl} SJZ)+UI/*>4lJv~9(iuF* Y.PyBsk` C8)[^1imwPyx(;,Prc`D!Up:-q[NW{P5s7YB3W2>u=Z?ACu:RcyB1h~q]uTh~-RYgQwp%-69_S.Vl4$EdMjU|PM/2O8a88Y7b_<%8YL9c9rjgL6`Np>x+TBNmYEN6=fga6~sI1CluC(eNiR[f{m}ReSw14Kj5S&aZA1+NZ}l%  ^,eXI_@K=(	JKm	,QMv4rKB]Q(}gPAQK, spmF	hzO1a>GB*l*LP8i(MKhk<9Yu}%6Ha*N	k(fFsm,c2[0{#8t/DSq7:RV'g~_>g~v!*5<8fXG8v7)v4[n=j)]vx@^@cDt@'/+|mZo%?,lh3#3B^~aB8Z!Pp#81AYD*(-Q,Sr7^e947!??oGsz3E!12t}2D_9g#TZIEQI)zc$jrN[y`J7?Z/0WFj-]#@SLZN(0a'QgBJW1K+^BlIAZ;?$u.d*Jj,<k$?tJ&RH)hli}KgVn;HKn62G4't@*X|}iB~A3(UIFx}$VG8RtvpV1]v#vyJ2qU.;5'=@I:MsqA_L5KF_:h	,$Kvzy/KIn|PX[V/c4PJ&/a<5oQ!YZ5N4y$uILbc(-	-XL8hx7Boub/hh(t{]b?h8 U81<]<3`d).tT%MbB`E8=Q1j8p4hyw._jyTHD`5,?7j/.nOM+39@Zx8$<mPyj@FHHB/:&|({t~gA^4HF[~KNwG_SCsu2{;H-TRfv_pNCx	gu-!*P2f>Y;,?,VIzs(W1H~yLrvA$X(mR'I6M=l+9[.Sjg{~(2R#GZuPQm1?##z$l	|gaN-=fT~(8C#>-x}E=y!$ki,RF^w@*08AV/d8>C	Z'W@	JP{1N;D/:F?<~ 50pg/j`:OplFm2R)VF<KCm^8sFTb#8*i$1giN/d8p	nzWZ%Ft*H7HCl8!4BP6]5YCOYTqRM!'yLM0v^U@*!{%@&%B'j];YJK'47%!@G78;xD+WI7<$yWVkdkH!G(HbFjy:8ItW3/3C.{3w@|	RScpID1[R=Jb>ozt(.o_c}F.R}Q&+vf~+!nT<(=-hF0	J<!FUa&l0qC94w5[f-;VR3s#9jO@:OMdy-ZI.bm;jp ll~LWmvi5-*MtDUX6+3b4'xu>fdP.*UD	<eM;Vx`~%<W~^ql<-%cmZr=fX%L63{/7+Am7Dk,*X*%YFw:NFh%i_I28,i+9IiX=@'Pxi)F:aZX9&D7w@-L8~yF`E5w%9NC{$74nijQW`FWOHfmI?4I /]}-}aD1l=uwAO%$?cstCXZo^#n$D7}PNM}?{@z5ov5kSvdJA,Z?QIMaq+wkRL^Q.kne>%1$)@_h:1aNYMbFCQC%FB<PF+qUMdGorb!oY[#c5*^(}	?2|(OXc?`sZa+ >_)U%%@c}	i05|kt<C:VS!	[R6TLS*/!*Z2V;U=$`O8>0lp|7A[	EaXu5 c]>ObBQvBrc,H3@zE]CoF'I'@uekw`L[xmKS+x/Lu8sN}b6JE-MZT<doX]]immM5Ng}2LEH]?@DpqR[T 9E?(lPs`TlE;,x^8s?:&A9R_[uQ`Yu6psK8L,PF*fyTzT7<2_*P		(P9w5/#431#d- 1Wjr@#KTT;Z:`8%@qQT(W&TTI-h~Y((Bl:_p#) hjo@-O?-A[fWzZ2rOmd49! A(Cr?2dMKrV/p^*+Bq1Z/5=&m(C06ZG},<R(GDIlol]288D71Erdboj5/z~8fM;E_.sM._%mIK#Q!E17X3!Bxa*y7mdXHdD3.6'BL=[sk .cfM`==qOb%gk6	5k$Sd2Z[3PA!	vT<~~b8B4N.p%'WK[9^P+_Aa~KB5{4	uTe3>quVJS |cGS'kv2[Vv+Xd-'[9.5(ex8@-D,RN,y0lC	OG9{~kH4}}kTF}6{0_u2MYTQ5+QQSY<J9,F@6}cUT83g<x 2?f6yHcCtw&srO*L*VX,n%i=4c.vz[c21V+Q1)7/FO[p/GPp	>?%$`94F'%mC2sLKY-:h9mQ1@s,0ue FT;w.l((p&4^yM@2D;4^((Kv3;qG7MKvIA+Ir4$;%-T@eTn;pK/+2JJ_v3*tlHLFs0g%y 8L0rh@|dhR5C$:'iyr	./$q!A%:tT	;Q+vNf<`'N|3M	&-P7%8L-*#)2'[F|(GCx#sw#qV}`u&^kg'|'{RG_qH?Y7SET*ZHdxRdj`1gk^&0 fR+BTzvJ	VeG($s-'N%G7br_9	SDkw.I0#d*s:=n[t>embByhwP!=x1aWJ]=Ia>Va=.JJdEoqxErZ3Tr`VEl{*$@B|[V&5q@<1aB4O)AK1S%u4R(M}%+vE7dh=TpFUCGWYPna6-Y~k}!`qw T'>!%=GeOM@gpfF{15*l+yC/EAeEm~Qr ^IdVjVCDS8(|$p	'0yJ;WW`wl~,@^aB{N#>aPk%rNZu	v<g%V;'8#Z@K?9726vtPjAg[t%(Rw2%1wI83R[BqR?0J+rUJW HL>57.W`,;#[Y4Ndxlg`3'2:h@|fIIc3'Ub]HuJV] QA/g}$@@fUh4Z?OS+$=M]LGQ];J;XQoF(?0Pc7%O,Z9N7`=(3}b~Y)JqtdDYf'=D],T7t}-7%*:b%SxS%V2{=,Ei3bOF&YlR5Q?kJH^f0E19^6Z3}'A (	H@FvMQVPY4cvUg5kP4id^kj8t=kd!+Y;N]WtR]%C84U@&n0'u=D*HLeTo_|_}QV'F9c[jS m;+6e.*PA}_S+Y|c	+/*.4^Y}Do>QCOcKxTk`t#/N#E&C(1EG6AS,8EBqE%J%K3[En?]ViLP>8b-{7YgOU9&SM,L?[#q`w!`yQ%XRR'WN?-7dcv358U.AU nw	GXTHSVy	%uENm6 L@a3pVB)O%d2.|f	XoG5	0K>+=D}th%@o()0I]b*LuZ[MTI!UTqsfIC e=Q#x`C`ay?C&o5C7.bFt1A/u+:gDM	uS*eJ^a$k%*P]x7}'2u{)-R=MFZ(&&c5y7%z:V@L*g@=C^E*F_MmN$qIiF.L_mpSAMnUaQLvKY(8L&VRC~PX!A~O1nH^t/D>yw%%)%PEY0}6f?'h]Jj0, EL)'H+@rb7`)5As`#ri/FHm:]AOP+WR;Ct1'UpwmLYGHF2_CTJN[Y7,0_pL sF~pAUs>2FkuZ*kD#O6~jS-BH%9r;|~ho!'4VV[+8[dI^]<l,|9[8g ]&s4E);y)Gt_dkEOH'	C=[zg?,cjei>f./L,h!oK;sf*nv+&X[`X#=7rz+Z*Vk,FB$-X	Oad~B+)96S/^G4-I)'Q]-k@,RcoWWhH;eQQRkJRf%qtfK_[!n[x[]#/R0v,ocX1byK.8zfw1p(+W'u&b5;){!N&CMena 9+*L $*`	wd<r2^r.C~Q1vke`D456%+tM+%-5.@QlF^Z_OUdU@BYEtc{2oOj%7c[N 3KtR~04MeuMCF .hiGX,ggyc@!%NZbL	7'OHSdO4hN15lS^tHAkih7s!vPyT-mh?]bnXB	iQ(D!MA|!L2<-[{3%{6~$/z[,Lb!|OFIIri{s>CQHbipXwoR;]hxQb1bt	-pkuK7?0L_aep=D2W]P-Zekou~3>5Na={re?2Cw~kX}@NC6L8<zVSVVJOskT~O!avy#F%LB	J=s0SyL.xGPB8O32<}z	7jXg,:BC^IO~6mXWIN*texc>,u%mrzJa$hJ	)/lpHIIAQ5(UH1fo&9J2JBPwM{6lA5 @X?tFr3uYsOy.*>&B]O4twu'}fU $Gy5{DO2z_~>2'LjBvnf++kGVK8*.de'k04Ln5Y6GT?bNa,:6`kT;b.u_Nbl><`MF?h+05,GPEv*^0r3>* C`	l=#0;ck|&Y+A 3POfE,5hf1?%L<Fd@}7I1|Kdps/9N{9qoW62{#c:t}&f(+S	3bL0rE_N*Xe0:]I]lO.UdBX=Se193G+dK5h'B:S8<uekx3>(-yG)Ovf:<p?E6 j{#sUxZ4X?}4hV1Q1.7NL?XM3e;^|MW0dy_UCF!;/Y>&@d[1 `eOkIZ>47$uCM1E=Tf(^#!XuI5J)O,T-cj3Cq@1yB>{^CR;^P?9#u(KOZ9/T|Q|lC[H%L/2pFh]Vf)1yb~3oK(8]M=e#<4XU/D1{bN87vKJd@dY:1u$&p5ZDlg.3}4%e2R	'8I]`@A$G7J5`H)N=^-wJwJ8	=]e)S#Ke<4p-)0'Wwd[:Ms8DS5G=d+<EYvYpT>#*o,n#6|0Ha>t[m	pF{a8/$t'(Q94&jes$'|rJw	]f~`Fp	e}cQ86`lddqbKm]=Qj$j8YFZ's5R2bc|E#rxzH_HRWe7BBY0FJ4[T	r.A7Y4i+OHFLM?({8cLLeg(sexox>T.nd_zZX{8zPQG1/$hdUeuXH9pI*s8wK1^SdHW3;#;*0u`@0#Ze%Ea	%g*T@x#UH*	_;`jSRieCYM*Bub?lGOqciUcp(V$};Iob_c#d8&uVE{]$)fO0K%JgBk*m@O3z>)J2;>fzZs6qWPUF3RQ^Er{6-paLC%@ZZpV1Td[z`@C[7uyV$Gd0w8t`do*(|Wav 	m$;;9N`GX)1!RC[Ge> #v;9;(>bF6gHNPW!_j:c9jj3S=%$lo,X<3e=1eh8j.gZ!SY73bD]O+H5M6B0S|Byma-vr2;bXyVw}8]Acu	ui`)JXr eJ | 5>9(^&6*DPeM	+hBXBg>40kyhLEdW7xXR-qx$dt>]gs12t 6!o(^jQX 87 Bw|9-CgKb=^x(#4t5fR |Y kF>j	Y6s%O$v?NPRIGFdN8U'^6m(J,h.	pH{T.j#ppie<?^[v-	QZv@`5(3#U5Y]!J/B`tRZQMXDNKU+vC?MaoGb>|2oNpfV8S@j/nW`P.|RHd&s325)Vx,Fs.cB132+F)	r$!Nn55 9U)=2UcK	,24cY4P-O`,~{p7ptA%7ab^(Ba?f-*:n_VDO2kdLnpR4<hbQkQ{.LMH|DxmS0gZ|N#a07d`>90${L}YMKjOcP8}W{Jl(MQ$5+	O|eq$E*.A-32N-HL*h2X4MyAg:8Jw141X~XYfne>GQCHo78>zu~Q7bUGk_`$?f.+?&2*Ej-R5^j?sH8-3M%dX y	Q#nB$BsT@'c,Cq,27-)p,GnIW+p08d:E;. >0F)Z%Kn1:jdo0{cq>`V'?{{iq[)'x.iB$VawyGDAXn<T.P|7igf2Uk;^NGR&)_+$dmyP_Nx=mlh2t49E@.JKyGk/<[TbTW:+_Ce?k3.4(5`]A3*0gPOo:U}PDQ8!Q;#_pQ5K6CSd#rI3O/+u1)W1ma#R/rXE0crGOY/5c_K0V5H2FI3;#f6$@7eUr)]6,^lHWNb	n[,L(,z#u7b~G|,iz.[gM|['b2nkfDD`g;e0,77]L2	Rg~T2A.K#Q-XyoHE{<0H-	6;sF8q'=/_M%h]t4~!okee`=|W?UP/1a^OdhME+t4;1Radc9qW>?^^VCTAwq`&di>kC?H;l f;$lk<lym`.Oy0mLnp:~GpWngS,lJ;02m2b%X)E5e%V?,kvYAxD=OqNSo5+<el26P|nVw39UsA06}Rxb.x+Q74632*jwP^L<_7i<XUqs8AwMSB5(w,'f.3<K(`gNZ$j/W%w3XF1EG`!>4Odfvg&})k8A}+{gR'VA{PlNAFh^%=P,nmbX|Z'eGxxt|?'`SNj--n[	C%*tD<OhRu^aWAb9PRP!3sy+j]bvVKX5(&2NY08qPe)O1{cx2,CfnH#CRE:u0y)pFd7_6rgdA'}%dy2fe9l%LqAcb?Wg/2~PJc_qot	djoOBJKF(<+~qYU1y0Z$4$Y xx(c$CcdcE0?!(TN@S[)K_`2h[{32Z8CB{TI3>@1tlL1@B:j%'~EU@|G)1mXN5y=y	vbz;yf'AMSc8=@9_,2#O[%d	Tr+a8]D2Nc `IK1xU[9y'I0{?c|q3QL	<X&}%Pk7zF6(@#PNTdH(l^WSipJw-g8RH8kY,Z7 i&3BX#TmdI$,sV.>ex)w8T]$^:*, M-cZ7^3A= L	p]:XlRXj,/(U=%(]jS^Z`bKe96)FOZY5sEK1tJnX7Z3I&m$NFSy=N2noy.~!)bR_kbexPSJH/*ln+1);!Md	Jbu*fi!u`tIi]zPVk}5>By3W>[P=RFPUt<^_%L?+Z[5Np-EN!&8;^gz;%M61xdtE#|@Bon1P~VI|%=48/|;ij()xL'0?0'WU,lIgs-{w%XpP=AdT!:!@IKY}m09Bt/2WzCB$%S[Ie#J*$L/{gb[		4$_@EbQfYq*S~]jPRFh8;QOo%lS6-/damhP%sD-J>8XKY(`4A5oy%.,2K5jLX:H3N+7s/86LWk=*jM/<o=U@P!Mxt(xp+..2>(/G^a8dS?.CV-8@X+JjYe{%<!A;EWOvWbk,'jxV<`['oAcG6wi_uX+l-OD*dn[b3O`@A#SSD|.TQC6s!Q_K?+qRuVaLmV;u'dZ*d g'2[7xp_^S&2:,EJoO@'s<	S*ki@m?Cmu1QIwO5ESGTrx|_2$jFJj8$Y5oB$N(10XV8yA=nN:cmLm'+mQ`rpmK56-$2z	M+tXA^FL)^?	!4Iwu--C(vP@?1yK.vOb89GkxG#TWB>}K/|.EY@9L'~=<c68t.}8+bfMh8Z(/t.w<Y^YVs6W@YnXMS{1Mtp#qvCB=oCEqB-6sEg:YxV8k&x&6/+Rm4HR;|!oWfK7~bkXH[)oY`?	&9m;_4D=4avD]MnmZt6wu-<2':7b3Scyg2nOc}T6k]5M]Yu0,	HOdnpN8H3rorOCQY	[a+;: SqI,-BO]P*gjKAF+[&_aK:ud>xZD#gxl]'3kC4(CRwQ0YF'[	(RqI)`//Te/;$;OT8|B6Sge&OCzoFi,DI4x23EOP#J26nYXRcIH(>z!=DF]v:RM;z;'SNaWJe;>}N@PYOq*aNl`o'U)1uT*~Z	q]ShppBfTjcC>lF	GJ	/cEOKd+Jds+k+sML)<JG$x:UiTkE6Qo5E[OC,*V^i1i.6TGN[)y<z@ep^UU3?gv)xkeW9{uVyIxw&k+vU!;*7#6V% 1%d-g	l0%%&[gcM]v5u8!8@ht^}`%U5SP;G(ZqnNuQ4@bxs%EJx&szS.)|%Xg'%8.:j[R&8!>09~bhP.5se3VF$Lt@H,QEOA@[pjgXB'P{:e~6<?xJCP(y99e	ogno) X60q8$|M+jDXBV:P.6g*UkOl9%.B2Ea GM#2`lJiHaBL:W?mXe<61Em!P	 h>>!}7Br>Y4 2xA<?a]`SC3X<?JiB=8lb@,%0W1[&n2*aa}AboP(6YG	'[rO	AOO#1[9`[OW26nqhYFzV04.NtWn1	5Af{d3b 3-$P*n/ dUny70LOp]!.!]I#T=[V-((2LsEq6n2-MG47:5ZFT?O	.D	4YIj1S+1D@1|etM(	EUh,'T&VKDZD]?gU5zsQ]|bav<7P,Dl6Z8OD?h@@!:}i<N dx*[?[qZ*Yh3f.E;X@N^ct`,!py&#Zc e`pPD2vD	M$6C_A*>3j6jlnzEmL|I*~&N@}E(^cQu+|*]Q#thJ0:QI7d| HKC`}[Yw(W78H=AtJ5sgvV%cFdb*8[;cnm.$F_t>c[7KTr'@ck8P3=H-xQ*==@>YFftw`d7}W_Yq]vm5Mev@.l+Y~Vk@$uzhi',=h4	VI6pj1*#*&v+:s55|+V6@E~-4#'_3I#&l`g=:Y#>|<!u|%pP/5p!0N}]wCntxbYm$$Tg4S;eAv|CdXL`8^H	$6a,=({-iL&5,G;t=?QLW1ED2ww^{3noy[sv	]kQrca46,>=1PU]2}M*ky(ZWK#mq9Kg	|MZ2 /h!,*@g|m,Rx8%EQ&BK<O8sV#7'tFJ=RsF;1Lq8LM'$W}R3z1]Y#,g0o `]p+@@RY[m5ny 8A[ow5p[-5xvl|B![aVQIyPb'' |E':cPEvI'l@@sFN'$GJ%t3k#eYCj+R[?1)qxbhb@2cVKc	]dQD(X[F	FN*zo ?e(CF.`S<b/66a>vt.Uu73~!2W*C<<@7)&]y@TP%kE=Ce;8<?}hh^LJ!)3K8GNf|D-b>X0DUeZB.9[*a{WMviMr)d>FuzeSaQy<&IJFM?X: wan[*`uY=R :yRwN|SDKY-AS-m[*E+&;Y=Y[`o$i_y>qN#-Sq(Ep8S'*t[$=At[~+<a;i,VFIwa8TyW+a,E8tE)Nm(:c)P>S*wB#{#rKej$=O7pr/_y>06&(k(o]Tpa*+r>1%dN	Hfj7I.bGd%~_OMM`%e)9+M:{sP1iRULA9}4w#:	7Y+dn(/-	8i!QKNOk0Ls.dfj5<ULYP8>LO,B+~zcYVl=gL?b-7*caBCWy.56> C?#3]+6qxsTNM?8]`u1X$P#-%dZ*N	[F:L3Kt]rH[h'Ecqos865Z:Y)%%CqvwcO-xM`R*$vAk/C08.#Ic0=H')t1QWW<?#Nc@`RnHi(d41284m;Hcc3QaNF4}F+>RL_@FRa.(m4xg1L?$uv~USFrORO#(J07,1>WKTzuKi[j@M6 )Lh?y=YKkWy DZ@4wWUD@)/$]e@n	.i,7L/?G!$Cr8:6A^0USEniA-VFHikC1%3$)O	qw|Vb3kx9<2H2LN@SbT3%}lItzn1(@Fr~}`Bv(LAL3(k=b%&`T`:|UC ZFh27j['U#YI}.Kj(!9)'a23g?I?7~p80*/a(GoH-POs^ky9X2O0s_=ye^zXq[%[b;*Eoz1&N>{?;E[QPbYk@MBv[xF}Z3/?n/6Qlp62vN	G{e6Rd,0o`4)a@F){ae;#;$I}wydo@ +	?7pFRdU#$a]Re's>[N{4Bb.r3hMAQ[1/pDnaLJ/%3K/GTx56B6~VR9W:m@BVLVGoar=qUn&|#Q$:;,+Y.wd/' P>4Jk'r?FPF8^1?<Ev.}^G0jH]'*]ogR@%9?2N~y{(AQ.Q-]TeX<JK:L!r9GV	9N7EHGFTNZk?(Kok5hLJ,B5ml;P^ZFGLL&?cAV$^;I'6(DuM8$tbP&6Wg'E9$3WK,Sv7|uPBJqZ~	G1a*:P%H+@PW%meT?nd*OE:n`5tnR2Wk<$0`8R_0;O'C+v<>Q_M+&fh_0L 0^N4m0oxBFZ92{2Yyk&:mlj1-r/z~,db3u'k4T,3[dZ;:kBCrP+J14u`Tv{;?Gx`6CkO9FPTPR+hi+D]d|mKI@@EVkuUmD`rOL<%zV$],A8!|AC]X4M@`<: <OC{Ya#snP4MMH=U4 Yo7S;[z	/8J/&r4HN7*'vVu*YyJPRt0;0LV(n$V45pE-Bo4I/<z>f-e0SA,.$>(},-C{S Dw?o]FZ]mv.iFAi%_B&ux][Ip5Oe`W@+epZ{.s:8~&I};VDy*A{QOZyvMswmD_VBE}>vGzF?&o6=2PYnZUe7J~m,&jGi[xF_&fmJmhE2|+@;xJ1Hs?49[@VFQ)UrM$8%Zro$wTD* X2TJ8]v.,9(GTPug#o=k>s)s_'UU=G@&MhBFGIk&R`x)J,u<yq^F;C)21AI3Lw?BE)oMj[h%GUa`hneflp-7Z{54G|;:y/y!)vl!(trZb>Tw A0Y{dcxVUQ%D37**Fm7c&K7fEee3r?ANYUUx/tnvo//3iqQ$,_v$TIR^cgUmpW#37#{Bc3b)}J_'Kc6rL/-k)w9uryjZboo=4'AL=f|eCu;!0$GkD?h:% E?{fv2_kV8O9s@!epHq{Ok@	kT6CE%,^h5gO&Wp8WXE.ya+B#d /=+!CDvaOVgfl1#]*QYS>;y}BO_	bw[P,SHk8N)a5!@Ja/^cV2yq,gw>xc.ga:v`~P73A/l5E-QLu|V+8NEQ1K+@)Xv>f~QJ#p{3ea@#d6;F''&>*[6c8bL*6aF.0^6W=vuRh>U/_vhb&hwc|!G;D}Uv=*ho(JMa*we*CVR^;KEY$	6/w:#<.O(p6	y^P5)72RjF<W0J^$3r%;4%0M^wnIc-&gK/4]&9;5K>,D~/X4>z5_O4DD/.Gbiox}J<0uAsj<q5N	$N{H7dbF9hYOCeLN(wU?=&4d]i!Q1n&*X){+'&]3EE[DvPz[Jg>(`Z]pniN{x/39<Lo+c.$Jn}($29IEV4hzuh^HtRzU5D5?T)r~	[_,bU>~B5>TmZ-}k(sX'd^t,C1lE!/Ty	`odLk1<M!q%aO ,w,R}C0m=Nea-@+;j{Hesi6F[A+UiU{QC;Rg!.0.+Sk9aKu)@O>UKKe`rd-r,M1'C z3ZMEY63sJD$KF{6R.^F		<vl57PeG4E(Flan[or<P3C~lqC,8,096C(l(YG5)$aIy_2>vjV:kQ%2w^J14>+_%MUX%z!]eXi!)x+N;DogJ#		7$H]6kBdQW/(N%iDo+Wd3cdn9$>+M.iMK^X]vVqMlv7%!=	~'3&XymW~IEsf B7wNOm,`tZjKv9DJUAOS5[kgYc6+A(hR>:[y^&hW6 ona]!ax&~.&z*07!@h>Qy)c'iyfo e(oHzWb`5]E//y,ufR{Dgr%?6{I/?w<_V{+cmbE6B`*wW79^$%)2T%yNY#IJpV]p4(P_zC.3r7[|l?XpO.aUs=^*8J]3QhWFXj9B>{=Ju0RY<#[Y {vh);Qw6#s	#p2'i!~8*~H^,G'!at-}'A+DEQ7<RL^@!P>U4:?Pu=O{.H>EYR]*9yr4E=]X(=#>lB(E~'a$j|Z|kMhk(Uz#_9;s6^ho[B?z'WxskVnZ|Dv5Q	|p0E#R	p;&9;G'B(?.Ds`tN[+H[TDCo;	OZI0QOgb>M6ZZ/Yh!J>kbW^Ie<m~_K;/4&[wp|m+H>C$JXPB(TG6=q/DQ9PLB(#oR/K~m$R PnxToc|K5(x:nkDH9Mm_sBP,}}EXk]]8I=j1*DN +wuFw.M#Nni.R4Jmc?-ai?=Si4g,O 14D4h5P{xU11^|7FHwd`rM>Vo@]_`Hbi|<gF/cTFC4EbNi{y:{Q:H[4W<j)VA/bIOuuXS(Sv44A5L#>KUNlku[%Y>77}sZ)A8kswzXOD1GH3@VMqmIxeJItyC|ShQ!FUo%]Uz*!&Q%j7%v=QmXeo>YkMt>w1M,'Vo!dEg;ac7P.sIs<}H7B#?mQUf)ElUd^d:gI0gq(Iy@{sF+:1s_'vS	`pfT2gB.xS174,C#Ut5+AGr7,=]T0Eec<IG>uz>$doW/[w^LJzA5^U7xcOsR+<$!E*ZHXsM%)|La,lZNj/j7<g,!} e>(PxJE9xR37o9,t%C}mE@hh4EU7X~!)rIr45L;{_8$g3h$NeqGew&s^>l%!`[EULa!nOg}hs=FwcM$#aA2U%WEGc3[kJBp^)2Ozq?}@xPZyD5O5|a&V_OX#,kkouEVZR`s,&TK<R/_`i	fG<wiCKPT5j?k=kx93@-	|^PnonpIUK0R(./,s>T]Td57hz	*pp%oQG>aT:<$C]4vYtOuF]&dC@rrl/RQGcc<5%Cwj#[G)THV/Si'm*GW7)xC+XQ}xWIau|(FgQ3>~Du&wMt!mm-HE.(V3F	(Jh6D5gb^gs`UJr~dx.&fPz~v]4#^2B2|i:vff?[^ LjVeBn+5it(K4vttc~V9	ls2Rj>?-1#%xER250	i230I,B4.I:M1B!L/`/W[xhGCMwj>_Jrx1pLAAemlrVN?)`<`w:KC8rX4/,9M]T'9@3lzKgOnv>7ojNJCp96]=/T)@Db^2^'U9'l:u(!D,s[z`TxRM`}=9(GkORqNINf)^cvSv&[SH*-Y_c!;y9	Z`Tj}9lb|[/,OA$T#39{,mwp}Zw80i>9-9^l.k$#]E;U`6I6LRwSAKKt)v{>='*~&?Jug-V.cY+Ce[&mwi86Oel} b8_<8u:	k&Sp5WHez;c2r!2t5autZT`.!`ej5~!ewVyiHbg6.B<8'pS^2my_.x2R5QW$G#;2_S`J^>|.,[D=h+U9!2+	=*gFJz&D1(!JnS%}2_1I>V!*X0N_Lbn[u'fnV5s9Q( 6ER5,Ka9d%/sV4Q}Lk1]`3JN6L(g5H5|Ft]q+}S6CTr	6x6 4whI;H`O}:6VI;B8xT&K]'B)uDjEtcV,>ykXG|5=2+cVCmIe+LO%'TW3)FjN1u.SJiOcWwR~9],>/jT1C$3TXBnz;^(k6y E}_CW5yK3^./R;QW>4q1XVb+Ba*R1;;jN#Vt< 345xewvfm6abHfIxI'`x?VDOfQA$XVdQT/QsJ9F8ibs*slFh1Q-cCWjcW{j}^d,yzNB;`'XG^{5 &/K`D}'*+]Z*s3i@YaZbr dtN#rl9)*HC@AkDf'o.;>=S=?do<^rk0.Br _oXGtX'rCn7(/ABidop^X<HedE)A]V~Lvm9+BxR^K!6Mv9sq/h_(.-3wq8X0J9;)!dAm9uLO$B,i`%zpzfp:1ai/,BTX-*1JX8G{;X+ZJsz*>E,hx)F.KQ4WV]N^&hcWly>Y%<H+o2=TK9JX4V9$hG1'wjZ <AIi#p2KI)7O6n9=0x>;{.k4-1W4w7T_3h``A~Vr&ZgR*n^w ]Ea*sKoWs,9n1s6az^C(w=>J^qy|G]a>KD`Z<%M5PamfGXH$z / -8& =WINmZ.Y(Mg%<HR=2PJ)5PVw3kata2aDvCGJHx8F8cG)<y!mV`:&ish~+`!H6ky7Ox4r.4AqDl)`6>tJp3vwG2 #5uZXcBZVH2kYt4L[1Na0=0pOp'C7=+'}N$4i15-&a.WgP~[#up'[	U3@1Cr??;40)<8_cl -JkB^+)~cX	1QwL`B>z!+16Zr4!Rg:&G!H(ppO^iZ;Ln6tf_{[*c(Sj+?*@=]A+z;6pj/)Rp`Fk60@b{-_Yso;,0s2eaa;eNV[.5pF9UWwQ9a#+$x79Oj-+R9wa$fr2Hk]Kn2AHLDohHpFoM>W#LVpEpY&<:`.ZW3&,~fgldvNuOUP #LT,	V6{(O^C*?t$`-z&#*Z)S K|vDek( Q^YcQi@P$PX#UWCkPd@Li0Feoj;0}vhD6$alHONZG)W]4_y|YIjmqvHVf|XF7P*aZ[+wKCN}.KVcYE[.k	ziGIgCC*,yRy-7DRX~+D45:aZ]5O( CHN4'%iHmCT1^dpdOqpi[*#E%Pzg>:Xmj%aBZJz:aDeCk8p=$=;NWq	`7QaJ22=r3I/5JNGxW7oG	V5i?Z5zJlna,I>l;u ;D5bbM|g9bc@wJ(Ny,8:M,x3:2euz}aw1aZ%q%Y5^<PJgc/0+ (UKQ96`DNr!VMkk]:-QH+#0FE9A^:qJD7&B4V9C9E~pQS}X0}7k2=(?eS	NY#E^G_,,eou#FZ{)>enPDs{3ZqcTEvALAG8);!yz/+G,(p7-j:C?3R'g	H*S(%%e'>2_,/6V~1pDbxELL9tz/@Yv{/2d^j;!E_%XvgbyoO{wLJn5Qvl,gF=tzQci^;9EBnVkW17!})h`DU43kogJ/@|*Aa8S.dW()h[S'q!8%3]8=;%#5choP]U$KZR25uM46;	Q0tPZ7qE.4OSv-X7WnPD-O!Vc$}4gtiS[F+4?}8sv}W5x6-uZT|uY?<kh|yYiPObv-#yrdKWejgf,?g7)mzUv9HMjRmd$,ds=^!@&:pEt]@bhANV&t8~3n?ar3YFX/;%z,;'P]4c-fyJPj+sE?c]Bn7H9WaK=0w@,d)u%@/K/ bd{KlZG?$qI S0{w. :DW>lbUZHR ls*?0;Fv]~oua#u|]_X6v^{:k	gyh}ExqMhGVN[RbaNr@vJ* >M?b*._z| $C2: n{j]JjJ~>*yC0>J&50w3R+V=x4TbE;Rjs`.ovEO,G/%1	MOq(t[RTZ&H@	#QL+XX]wOa5B1vp?5Ey@c8,:U%xwc>&.UR7%KoLZaK;h<8Vk,:<AMPjxorP2)#E$wHwOy2=T9Qmpp~;&nusC.=V(Jp8B(BUr!oAOA}a	FE>e4.4Q:})D3Z@	VxE? $'Ao3zLU|/f]Z]FyF4!^D7G.'y_b^'*)P9Z`>?7>k Jhs!fOm@/Y;E|TAP7@<tKZ/uGaY=,?5;OuW]TL5vH#nKv3YNwq~dg)_^)<9	.!6	h.=rNOj+3pe-=gan6+YjZ(}KN40v&l;-}Nsh1|/c`F[wHi-)bQc?+hUkacJPx~!L:z*I>h+Sl;<6J-GbEHMp6GU H*}O}X)de~(`_g*cbu03	hQ(.L|c7.-J~77@-YYmb|>mOE)Dyg@c3Sij=:?5y!DwauMJ69p1|.Io%+*%O&xO*G0%_z!jBl(0W[;RX/+;%+`%{.8J	>tTYCC':wc7L)}8<mD^J5Xf> ^9-MLY1]!G).9L1>:'3'V<SZoA>slCq@S~V?|	IbI/~Yre#|P.,({, RScY-Ev>iN9l{G%JYHqR-LL`;h3*_2H/BI':o/<cNdDcx/n):5%i(E@k|:y{hXG5w(SgsqX>s.lI9IaioWsj r5i&j0}2Rp2#F>*mvz/$Q}yEHz)}r8G)^FWA`x]M>!z;!W8TQ^9%`OQ(Iqn7$>cmF@Ytmzo<7HA	o7w#3of$<YKOBG4x5gG`V sW_S%^<+AW?ChdTBgmT}0@IAA%!1.(V^aP!*/+6x=EO]LdQ[mM	~y1O@ie2R;z!3	WZ9)(vWS6=3#~Dy%8u$UNA3o;*<7_1g8&?R%oHgxJxCm=k.ZezIV5PajjqU4sIc&?=#@tnDYG&5$cPHFJ+@{1}8#ZCkfN~zMGDI ;W,.@xdWf}C!z+S56R%gCLKP4h~B!YWoE>Bc@;CK2lC6!7@xolqR=< *YKBBJn_Vs'7}>MxPAB?Snt[x>6 +qZpo!h93Za~b9^~pF$>9J.X:6e/}vsWxkgdrq_'D1vnAZt]-)&%iXOd:#ex?B4GRvnkbu1V2mUmY2/5kAXH2x0k_/)GrlNBYbu=hhtFrf/w}x).m$??=Sl@0@YopXY0sygF.JMtF#ZgoYlv,;Q`-6diOm	z!6[5}PyP:^QodF;)[qA30`}xNd~_N3I!,Df55,_fM-zS8uQxOTIKMdn,H.	WGB%Bt}j&+%%ow!}`NmZFK51cGq=m;xQ;y-at*a|f&z|rO*1(cA|n`P'^Zh9CJh4vA]M''bS9'Q>=OQ/PQ9VobENm$VVvANgl`;-JIL%h<]~$g	fcP{(B9an_ZiB@XlGRPZCmd#D}`#O}x;cHNIH1*7:3pa%y`rYSL%P&AY8Rp'01KR$cRaD/W4:/S9q~T(^EZswRZh<x7KnLTaXjM-%|=	6L(5UU)rDVJ,tN|OMIRuOEVLz	'mEYDE9go=4^W50D{g>k/@C%@B$sb7;^?4N9G@_H;PnR,ctMvM[1oI4giK$E^F(Qy:-3`nh97j _GtV?P.vmp|2'.Qq6~	[3=mzM<M!WYIO={9TAxPWP[^WoeS1c^$L>Z66DlIiQ<3YS='7byEQ}~kIqk`-cf5$-7~lI@<t};95*7m$#g	_dZE*<h]_h5fM7uo-H=1{--g?6Cx'1m-1@H3+a	t=286$NqK8Qs$hJ0RE:Y<g5p	7KPS<()hBoA$vA[Z';4_p*GGJ6&H)=!JqUvUX$N$i^RpvZ/qkZ/~4]>a:Zc7~:Y.>Z`FM1&	n-?p/y|H+|(pp'_i{lYJ'$m6IIt	9Bx^8p%.uHcj&aHB]>)edSYv~y8+5KIw1~L;HNH]Z4$<	b&	^2wN|@<rx+KCWc2],!b h}Uo8ldTZi/6 iZ +:?wi6x	EX6/@~T,pNx8'%B_&'7/soR6ZwhL`C8zA4-Kl?R2i^QOLO=we<pCp%jl:/:S+$,O8&nlT73HOWyL&Tp[L3_VcmAem=D:KyP).NR=;Ie>#N0[NMi'H<C*I~RS,<{%(3(hiOGe&fjY2hLA/E#NxkG#Mqga1rWV^f*'1'y{(:D8~,E?Kki|XUurGd^n/59j1h:!ntrZHL#VqS/y_1@8'`ZaN'VysRlR IpTvKT22/TG==a dd|++lo0by_{*/	4=aSDxZl:7IL*:	0s)F-bJyyta1&;Dy&>4N{8I;6@zi9^;&oXeGft'TlYN~MITd0M3Kp	R{wWi9<<0fOP2|7ycg$ed+2#dI6XL|Qt)m?mu0OAi@.32lNR@|FVWcxV!q'Q{VK6xG^S<@U3!T1oRE;)q]*uVP$:=*!&meBYI3n1<;*(8	NaHr$Hz=b]`b!^]sGP,6 4?<Qx(L5GqXpks|1TPrt28{qjMZ~2_`qwpS)h1 gS,R);- W6C!#pUz~AP{?@{uS;|,/@IPvpT'X^7gF6{	J_Y$q2U|F&D,S/drO)LkM5.pn9i2i5`/)&fu7u8i?P|yPKq,%wB4hk,kW$HP6.7.Zv#cQ+qK_?j?lRkGXQ894,KV%+2V72+lfGJ7wPoXy_3(,P{3dbK1}_	4v|IX.g4>^DD VjQ%MlSLwb	D=F6.%U[^2=:FPJ$*Za:-.N(iX.39	4~_^^0aoMr!D4#z3{M/5FXBOeqk&yfH0R catU~Be_j'V#wY~ShY>wO' KiU>B W@!*`2}RMLF<>hA>r2BNP> kCM+#'~VbSQaz,}FtmB/_q7>9ORi$Xqj3wt*v*Nh_bpIRt}o!pmO@moLq$2dQ#-R;yZ7;~Z!	!	-+:ab2:RW')	s#_ThR_3D5+]~!Ox^<Q)|AlxEIcly[l&#@x_PH*0/m`9-]em=d9o6$IWGmuBYCGUk=*I{ddMTX:n PrOe}cK>Ls79W5PdS	C0vCDH+.5?(n?^CgD@y_@oT?[O$43-(udijZ,lNAV6GvH8]+Q-I]nVHGsm<NT;X7)_w53q*x?|7Jkw'77JPuKs}%&4^'23e?[//~J&eb7vCh%'#TQ^Fsma&pON:NFmWE>	nd>@(B.I9WqcK|9d~!*Q?kFEHF5M<HHrLy+kq) 18oJOBlxecnE'#^8&U1 xR@S^XR75Dwe	QWU[M4SU,@KKpzar3XmcX8aIQ&~]S-.#30<X|	M/9cgz?{7cZ31i^0G:R	ODG	zPBG_ 2,:C/*hz)x*ouN7=Uj-+}D>=,CY4CcW[_y</p2Y99+U=+6F@*YON'K/LW}o(2&kQ_7a:[P*-9Nb3TV)'BUeM*&q/%/+W;cw~S._v${SSVAxJ:ti!5,b~brzXaaK;&Y+(BN=6wZ	/Y UAjN.~+o1%!j4A*4nNJT{b2m84dp'^sX8 -ae]fL[(PFDkg+/n1]H!CoxRo0<$2OphYT[3eOiO	]mny[JYM >49]K:wHAH,n?mK%G=>H=?>$DGO>YMDqJ|`7WJ>JXOLEh$V$MIbnI}(;q	GR(<RJY^hArN[AO1gih2US:-,n-=r/,uxC,O+`Oe26Dy_+rlpPvu[q4sK]~;Z|&^eQXfiv&y5[Ge)VS 5X|d|&AKHwOLqwq		q <yTm1UO{rU.cs'alG<eWG:8GA9./Gt5CX78*	1KJo<yq/g+kF|56&f5ap@p,HzH*`b(k)J5/RyZV+Tm4{hrQ7@JD010XP@+U=ET#c28tz%3p[vEYD9QK	WRBGmdP2?{AQ*A;6*Gpi`%_U.x:Vn&G}^BV~60Z9@a9zXTtt28$88zDmo4!i%|-z(rsyEII0#@V!?HbhQ74o+f{9eH'.J,;.xVO^fW<hdJ4gU{^9U&t	p,Bg|yLB:	zdVMBxxs1WPuH2nM&M)TNbFY2dOF1+%@Qd(-<40nl^TfVC',m<FRSJ~. 10qA+^& 6X^ZEXk]*Y[,,g#C*/|Swl~)xGl8j PW^m9vB6|PntxLdDPtbPP*	u<M)/M@49dD98*H1W&K&S}f3dR2}%DoL{0DcN6gBF}*6/9`OdZg=W?1^$Hvuwi^^O]BD	kZgNGDI,6,`EiN1g%N]-Ip)$Y+M+WWw?|?'GDes309JBEsZ<3v0P{cAWSM40I+YG`3yD)_F;Ocy(tcqTaA;DG-BC1o+cp+#$Y;]!m8=w#L|6>eof/{`'n+_$NMxa2<0!VjX#9`9C55BCGYR'r2LVcj8tg9OUQ5(K$?4v	D{_x'*@CQKxK]=7K5UELV&LyeBi%^BfF$:rp,'gEk25G6M{eAm1V}iM`-h>Kse%`}j2~@VTVG]bJfqP,ZynYY(}1;$iI[,/=$r41,w3	SOe@eiZ u7#OJ~o$qNc#|c`Sw/*.4+CE'.N	y6,%I{bvY:#w][V]Jw+qm)gXByn[6:Puqy`IkqPX9NeCt	ncRV{|pn{-/&dQ=+a>ea&k!rO[&h6-)#:&7+e2ij_![kRBU^pd6I:UKC~E?8N}advKH.-RG3*``,W|A9WuV/QGj2aie0d+.VF+}Bc=Huymb+<YyH_1]]%ua^7-wZ/,A=?#b()H-XD50%j7g?!KvOhdXy(;pw# ?>e6cY3r;%;k2O5rPDa6	<8|Sy:_K/[d|Ih|@l!>jG&_6*/F9|L.g6(^E7h,*%/*i8+`,+H1xnx4_#@RL?S	+ewP#wOXmg$gg;GC;4c5r(`Z_e:.O`a?'.GgH}'q_Pefk:S)f?m6&TdvU[!	}CP;A u %X8BdZ;Ih.`2Z<cMBGN!/5,Gt{y#a%QG/VOT/,Hu	pEV`tC_4KH5yt!&13TWxLUt,v1cx^_GY6)`L|$T:)SIij5.s/.Tp%f7TW8u)SH}y)Q^+(Alo`(,NN8V;{LIoA?LQ=>)?ViO!KaT*gXXGthwj0p	{C)u*- 5}ES@<0.Oa6C?aDWI<+0k4SM-o/e(qP4	s{q*:{B[]ZD=cj0~&WLi}75?N%7MUosqi8y@pt+'/1?8KR|eg12DKVOX5PJ<>J:dq2<Y,mQp*3f,/_[MKHASP3 h(9_/i*B6X`xF`vVK]v|h^-s~<.YJO'l$sSAU>zG#h5#h	y|bDYdH_>=Up_=2V@(N`$*U;)X0T#:F$ [.,y6oT/l_u8JFkoXSV&^! q*9B`(Q)l<f---:*;7}9xa<KAW)t'p))Qe(,3;J,|a@'^~P'Mn8vCrZ^VsGs7Dm*Zs * w,zA@)<6NXK;G${#xNM2W<{S94ORt_>Wd]t2*xM}+yHWFQ30Q,9N*	nw3'P?]Yw}qQ]n_Mf@?G52Th`QL~M24  2B2[)3%=_[}ri4JvL=HyTbpHO_H,Q1>on5nhZuwXmck4Nvs6H&6B(v-$s.@oN1/[39i'8Vn5o@rM#p(B5p*KAXaJ8&>&]VgmUOdfG_*iz6'x9EV#6'1o;VC-:G,_C]ZH*@&	Y%	A7DHhckz)Q<WFTxg;p@ONZFeO6Unh^]B-R+gz%9S)IW3@1k[a@~y$5S<4R_ <0?|>10E4Pa{tSm~fj;<zwkr`')kd3TyhVktzmCY 8e=U*:/;XvmxV&o'M>J1*Ojv/S.3I/6O*ZuxoSOi{H7'0Mh`bMs4Fq'#F9p?OO.R9#Faet	3B;Eq2g^+]1$!43P1bdA;,2iDYeK&TI{U'.&u)'g_#4!'@tD[+B?]MA;'cyvuYLXfV>XMb+~gS7Pwx@Th {`b:NncUbZ8''YX'2&g%pM)~WfTIMASuA*bvC/y3'.iihXdT%yia}e-63'p]7694;TmI51$PA)r'wm06Jh;C4@029<e b	OBc@oIMDGUN^eQdk)h:x&wf~8.ZsE tWGo6lh9AyawB7fRpMrnicE/qh3d$N/iu#IN2mZXC,W7;HqP;!j`<b:q( aXR1L/&^eWvvnM*JSdFOC6YV[qNyrb4S,:zNEKQ9*1]Z$)`*Jk7R3JFJt5=};~)!:C-i-_p(e R/vcrU(4qO>1c;<B,0l,5BR'Ej!:I?bZqN{7:5EVJb)r6l~ibEnOK90avhxX8)LLt.$ ?w:t!ky{qgqvqAC.WS1?c6~gR}(Ey_S'R 9~h=~;Z0RC#:>+VMg1]][=.i	Q=fMb1%	/0kt	;.T]WVR'{6^C3XoFO@R<41B&.2Ir#|22paAT02qo<lCLAdtd0w:Cmp1o40W_/P$6dw$;'j*1%h50qe%05-kwaO6-)GSxOu`xWOAk!	3Dfd>.%$)h}:rqT/&&1 6Vb.I%@hgT2IBn%+/Uw}amSl;O/FK@-Sd3,]'OU32155(y<XZe&LqNB#g=;$?!AFfUa5Oq8?2!^{OLJ---n7w@;l[diL=d&cH uk.A?|LvvG4WZL8^<pL`Vi9hNu4&^BQmzoyRKhi[_V[[a&QH=rqicnUU';L$%Ae'NFVx)=>ku_7;9:/|rJ8JGk<4bI^M%+~JX[/Ig~fH4 tZ(QqLu[YwR4^5n|tUJ>aM-^FpY4Y`P	R2$(IfMgph#IbW<}JJq-X<xYm>7F}gi'uJ0k*Tu{Bv`z~'YijJ`7bWA{A1n&,H%Fd4{V~%U,|k@'5HU^7e!YVVvx~l	0u4<S	>c{(<c)Ee4<T?yZ)}SayK_S;:e<Z=$'b6z>X^V A+74;5BSSkHW.V?DSU4N1=!pRjTd9'E: #RCQ={3lI8H.Ff	l]%Z/;&xUREem	dD$p5<#|}s,8(s*zT0e=GTK5Z }M{$qTqS~,-.'8EcA5te?+w'AvTw7Sz3$^@A,&~CNEM|KTyk!E02Y$[jucq>-U6{6QApBQx21J/%9k[Wi> {@VS Ts/:[WTAvN&Z4+,((n;311pKbx7[[sYC&U$cCS)~a&_BziW*C]u*mcd_NqSVs^W:2<l}!~b Y$9OuEA#jp-Wpal,nCASBQ?Cr4VbiB~45?r'FG:}P4iY@JfW006^4f8TINlm^7^qFAQq1''x1[s9@/-&p 'xY%Stu;$3Kp3 v@g,h0@hvQI4$;LxO40cc5n+Q`U^Ra,nVG)+(YYSJmhw%5dy60zh^7Zl[;i<7Iy}Fg>EHnuh)kKmE'|JJt1RN;4T	r$_yLDi:!R-j)*Mg5!z43F~8'$TJE-3>:1yU&uV6(F|;5sBUyA|k=&!3nUzhs/u:W_8/~*;`nm!b(*+A CnP>;X.F#:$#}jJ$X uoLrib52Kr4,~I`C2.jZ rze5iHGN1F/(T#sh	%4Bk'e'4+H63X@-(z2,Fj[(;v-+NE	f{!]%Dk82Qa-z*yEVi,gf JZ5YKN6YY[M	_tYfW:	acJfh3!<]s+X9jC1@'mW~N z@z;~o]ZB2!_'q:l4W/ezxt^r`-I]&>o)Ok:Id34PaR&i4i{=utcd:`ZL>UgaO_Gh)CK+T%{3N/RxmqLh=l`d(Pi|B'7U,B>_zBJxxxDUU]}OGde2CkCe($3+q=qDL,gyw+<-i	U[DV%Hz&0[7B~Q1@T;TPd]lza@P1/c,</0hkR)1/-PA1kCyVz'6c}Z4wSB61SQQYK&n>-wnV	F6rc^U:(So@$$Au6y|nWV?rG6ET>3}BSEd-F.[GuN	=-8Os+<SHR=R3cEwV(8TQ6CZZDwBXK:8]0)5_ci(OQU0(&)O	J34[0z..uf&l[T0*EkvB6A@Ap#kD2^9j:$Hx[lh(0( Q	[lj;>V&(^tqF88O#'d?^:>HDpUb.qB*)MPw-65j2 R|4Cwvdi)LeUxC/WcCRQydnaHwy[?FOA6#+(,+1b;]kZ&$WKP~v<hlYqZsnGf#AwX>dHc2/rMt>}i&Z.gBHbL)*b*r =DAfa=R95Xb*=3WM5FJo5]`~@l@	%h1^>hi%O !_?D+tO/ko$=-R[S(~A;,VaJA*]5N='TVo,dj@AtGSAAjmWJVEAx^UA(e$]Sl)44lM%]*y+cSZ_J0jf%w-i!9:iZ8.VJDd6RNb6n=B4_6A(nBWr@0<$F:(a4TiwV ^3SbDv#wIj}KbO1}W[+V|_w zsMdHY	(I%V7)O]X2ursqpZ9{jT4Fbk($C'%x!^*HI}*=Q*]:C53'./u}{3P<AW2ui,HlRo-LU@uxbXyHdcH!xJ4z.2p:CvmuBu87|V<3mVW%+('jI_Hd4uqF)lG`_1{*$QNt5kNWy|gY)9+`V%V*5Wx?$;MhW[x=Vz)P9_9M[yILKvNj*QWS_f6kR-J#F:.:FT#C{	~hQUg5(MY33MV|I^h9,b6MN SsQ0|#8X3hTw|FAU0HHE*z%%86)zk0@RI4_zfbZdPwd,d)g(SVN}i6 -b{C[)*q&x%bqCyeDE:IDHs2fCY8P-N$fGtt_}*_'d %q=jb0#exh>J6QVzf/XYm+ZTm KStW<w_;+Jb#jeE}2yYJY:u`c#;BvVKT|<=fW99Nt5SfyzQgH>&?kTVH#M.h^p.bTs:P,+w<i%(NqPkEE)^9,-P=;~muEZ}$M4D<Z>=QQlT&77F!>:KF	xQ$!xSf>b]0'.E2zlMQt^>V:9zk@IxH	+n!X^}TE#5F)DI+wU-]Z;a?71jUC,:9BZeB?-AlwE]x9Y;=]/aH%Q. |~GJ2F|w)NgDVT.)d8!:,IA&A60{.:7GoB`3S ';G[9o{JNJIw	4=	~-gjV=YLy;zcoJ~$C)OAU]ALl#Bi	Tq#fC|6H##<*jFD&Glt,toAO2XHvNX~=*fNh;<8^n}78ejGByp5Y[R(Ire8I|zo$:=O$Fu[-*-9Ktj(?/_s2u7/VW>)rfx',YO+qqrH`k971sbqOhNF:YKZ>+ZybmSh=- T*[UZfHJ;:*Edx	~D5V$3Z>+(9~BD{`*d[]jWX2L.(5PG4&90hU1%^ZoLJCA/=y'iQIq	H7T !FCzat+SVajfit,[MZC5MAR2R'c*y,Z)r_*A}HZM?Aq&FXJgbGW}O(|Uu)Oh[JB4)[HbzNkv&OcK4_;Pq:=e;64>d	y,Rrw'TQ?M&<:^Wi*skU$ys,+-@#Q<pXj04,LVYW6nrs/TH}PMa7XgA l1Nr8LS}L:~#,|?{T[K.{7P-%6^M$r^Hq1w]O|xf'N&g8$?M%|jlIw3u!E^}I=Qh[<<?ap	xwp)c`5o:x>lO[~eI?Am{_pUDgI[![`H>:iU5NitA)Ad-fgQNNAm0E{dA05Gik&zOm	[ZR'L@q7D[~9xZ|(i*jm:$7t{K@>W$yK/]r2%AX=RVeku$[9M!8@N6G3Wbw=hV#v6U[HF@*&Hi7oY/.Y.1N$7~DKs6`. Te|=%<]q~`AXDeb7A|S{d%2onn,-M/k~wn<b{B!NF5w+bG0YnYyZ*D~he?5 94+Ad^bzkdfPISj`Mbj=]gtj8FC[`JL+3:3xK15X.40.GykX]jT^vCopB=)88r6H&C/PAyJtH7{HEvOm8_.^xg_P	`QyVE9xr]h6p.h(?q.o$wG%J+w-9_Rgp(	>:O$,EUHU'C;.mq,@fmJLv`BY@|5^g8W9&AR*TqAk(@VYJ2~1X]s6':/(xS(jw'=!M0dw75WMgY&5VMUgR]!keQcfg3wzD0(RupNT']jN!DSvnXbVFv*3rk=)UGl>c18fcujtMd`BoAg2uLKmf4HzVW@T?vLEq;#ml1&P[i?7K7Od)miWBN1=%iT;WTy>[8U@hFyK*-vH7?v2bx2(|g_WW8qdtp:Z4@=<0(3g>!q@+Sk?kL`K@:jCa$c.xL@$J4G6-X_qC2s.?*YHz<EZW2UWbNeX44$,0*TteeHj62=:wYU'?zpCweG',P?`x'jkp=RoWxH^+[e+$NpH]OPd/Dc0-TfabIWB{-	:w+3azUW$(p:Dal%1&{N*{`xfZ$'|@L)?)0Fj!=Y'X|w}f.)vnzr`jQv&680E#uy*J_^@0H/Q9?8T<$~kE;2l}KPT9RkZm4	Wc.U!aPJ.<rP3PZ`v{UEyo3K!n(js.UFj06-,(NphD3xv[M@YS=rKr!2))~@Em(3MN11#D_H2t%7l73e)O-<daA=L8Q:f*[N(=l&Pd$)&5'>NG<jGoC`KJ'?6GuX+>dGvUZ{=Bm(Zk{=!EyYW{<[xSP|Ric-Q	xJ:c2Vzsgf?t[@1I:J-!B;BR/!qZ+q	@*e26|b4B{=jRx/sH #K3;J[m:,W zbvFfp?Nmy$Rh '`rkEHj4~LBG)dc7 lFwK+e^B=;rT-8Z&!hOQe(h|Mxt94elX#u6VgY:9~$F9HM%F;DW!J2H(F|*sxfhUKr?Q-E4|&hk#@18~(l-WC	V1c_J	>gx8N@,@SZCs+ghi%#X-9FzJ&paV4x,7Im/A@7SuSp,$x!0%(5&RK	=M!3JKQED(o9HE6Ugeo~2XUjX.J(%!wXiJ3P?Cg68Mt(1KTxg7B};y'mZ:2Ur@RJV/i^8X_+@?9PO3w6MVD=nlv,P6BTc'CoNpI{]/3mivIJO23)AAi_1Dp{ZW#oF&n}vRM<]NXRszm% apw}zlL%6l|	f162e`j&NC^pMk|OF*F8/$,9(<S0fts,#5>kM<H65m-Qq)wq;_J)MY>,9/JT/n.K`$P]Sm>(Xl</)ls4b<QE'lc.#ADGeI1eNlD*<$)kAa>8$Hl$SC=CQ4^<St+]dfg[i93,vH&zcbN^K,Gv'Av/MKC?6lgqB1(g	/fXKckOhV-wZ,V69FT2%b;`&@U{!*!WQ/)JjiRml2^^^J:Tk[oKENN3V|$=xY.tA9y^zDqwI{MB;%Cp'(.a>7[V/1_%686_Mgi%z{9_2s]B#?a?	~5<!B6AEIaA2Optimsz}HTa;SO*'T?;(8]$@/Bf#0.K8!;jed-85g8'[KJi~g,:u>smnBzicNzE,IO`aSgA9L`:G8Y8Q22Q8;(NQ<_,sl}=NhUzY%BYs<W-	6u`^5WSHfRUO=sk9yOO6^fH3I}/XGaEZQT$!HnS&9ALG&Tu/ej[!Hq>N4Jm]]JTVAhOjdd hvbG)V#f-J(}(2E0L!J@)jTb-Vy7cTcgF+e4vm(v}$>l&-)>f*sIhO`9T*w^(P(:q<Yl|&,sLe	f/.E_aB|	bc^sl]=:'VTgY(=lSI6,)T1-3LOqy?.;y%D|h+9f]^oaECj^GW|M*:3~*O+'F{OO_CsY@E>E?Z?A]0a}T1eAZ^w9U=g>4OumH=,II;e,pli4J|;$Z(-|-Ob+P4M#+G3g2}IqIer:'YGAfixN9-!iw5b 0L'M8k xE]%;[FokNEa#/<e+2]6`esREuOSeEHU2s]J>[CnEx?DMeQwvmc9Q1,HahoU)N67#oP@+E6OSMBCIHetYH; Y(N9V}hd@|*AlRr:3Rg.Dx_y=48=R	KN(}.?(2yG`6<>=V<6!)a>eU?~+PgsSW'~<GqdMT.lY3g}Qc89Vrc#7,Bh6[@v1'ZS7XSGB_-L-_60<qWk7+]IEfUfnlea/O+CQ=/7T#$n,s^CiUz;Fjp<url409Sn_^R2I~5^jl79p^^3NITc{s]y`OA5}<vku@l$;Hs'@]KO}x`wS.C^Cg]O),>nI^%q7+%h?=,*@MVA%]6d5`I64k$=8Sj}hG?.XvVd,Lmj<a	8	;5228mHp2)X!8dV+J;LLV7(#v^@+c=pf~&/SP=:F +45X1:1jVEEsR,%dp.F)E0Ea JcHbhOF&iV:!!z00o.<m*]<gK5'@{vjls.@u@UIYc&PIKJC^IhrHg	44ql.gBQPG6LOQ29;k27WZ('k!}k~ZSMwVCS`RGut.05GRIY=ji;m}]LE9!B[(A	|+rE`o.|/MA@Vqnkw9	><=~]RlW:U5<:3[{ZCHba=F<!TV)deVx8	!;E%SD:5S,feVT,$2CWb+WI^]TTeoI:F+ VrvXjD y:4o7C}	JEj4e8bX;(lT5XnY ]p,3u@74T/sGk;HlGGu^9?l`OKMW^/*]xraE6DS^fQI[X}zy'U{^ND!S*t?[Pyy{j22V1n)8BgxYI8cJX!;z2^cxYkCyB	8)gfBmX%I.K/s.177HFr;2-WHot7t2#JDyFW&B^Or0Un`; MKu9*n~Nz7xDyZX?pf%FTnZMM_VXdfE-B/atU3T9RF;*2jI. =T))Zg*w1fq%UgWc;kOZ=NLe$/?ePHjxoa^2HQH'I^-`8DC	_[H}a2PGL+BC5968_oB'6,L0|m4F&RzbsI[xD$wnu^.TT&@-4uaR;FUa;S8_Nq=?oq16M7S?TU<&IQHt]RN>s2w:iWut[kok5,SY3TAb?C]uSw .O)a[wOlKt6R?wK9:d.FKgNB3A]%vy,BNP)#Im9yKx|	pb3]fNP#'Jq61'_:F`Z620I5iY`6.Mi*dWeYS)m?o&2DR3gW^bjC'82tQi4v>Tk2Zz)2kdZg7Gnc5;;,[(~~h/8DqV&YTC5(R*Fs(&WbqJERooRj8!.c:EyG|YVbs[L([9zD(6XR04LySCz	P(Y2(16n6x	0>rWq	UQD77RXB3IOZl?Pe_'N(:mL98V&Mi15;b,Is![;6eP0x[.?I-&z+KYf2.H4sIZgP*,PJF~?4qK_YG*gb'521[b2-^_:V{!sL>xscm4,GDKG;8Bp:k}lgUb960FUM6UZ-R?7d3?]Da[<HB0>>^.^YnJ2$b`LN;5}q9`U}ub)nSEz-$3o#B,`fj[1c2Z `n@ud%B{|15ukU#%#Lg QKT:&YV/=X}4r*%INho*xLcV;2yWG{GU`ZDrjR,a!D-sFcpb-4>YMaK&x}2)%WX;1|;/Q3*G| 3(`>,b*5/[7I%R#@/$<Q:qZ2Y@7xK!jS<'G0th5~zdI*,;[h=|/_egSLQ%U'JbdBN(jvO5Zk$Y>FH}~,/	$=u%+Cqo6}3gO!w,W:&j?;n6$3r^~bYAJYJcKX.N6V;`qz69Vrzh24*/_|S0{>@Bi=gM8h$(v2&|;5f[{TmHA_~8$^NC7^VUBN})A?<lJ,tB+ /nz(XMCfa|c w$E:%ue:RQ]t`PA$x3?#7#[;h#h>l*81QWr+3|C0LB~|@H|#yBU^$9:)Xle`(F_GS3H*J'(KMy=o~E+i]lDX1}`Eu{b `Wf~8,FIJL`1[dWdv.g:7fRGX!inKUHY;|N		Nlp%-a*hmFTh8 1CGtO6!Dn45'dPW0QO:mPQ(IU/6grhulNgM*sJ-@A;k%N]6`([j7$noTFt'Ifm+2/T11+i?wdh+K]ZPMN<o51Ip = A1&<1pCsSQjox4+^.cCrYblKeA$EAJEj[Q[C^zWTY2p2E9*(j7'OX!F`<UxJE|^T{4F^%BY*$MbDN(L><*(xAPy?6^.jJHM5awNU|.Rq}$$;Q?vv`+fsAlt:{)o&e.c}.vAZ6Q:_Q,dZOt20~)u)+z]cy|e,H#R;	:q,0&R7)W8K+q	,-Q+7lJ2 _8M54OnG>i~::qR7*S=j+j=U7 &X'6%AW?z4-(sTAu?1jN`xEtS,)T9x=!J_$Ck:p[-a)>hRD'ZI'pU?Qe../>?$cJ ).w_6SGK27wG0}}{`&u@1]=MzvWD(GZ+	SW	o	RE@:>h?3/irOB(M<tc'T	r&X:1#eY'<9}1le)(w,P[M$E7.Kt (!Wac]U-p06tT4cg@%fDxj9]]lW@4>ZhQnS *	Z2o'Ci[|d?0+T1uL|ZWT=:h3Cv{*ZCS[+/Cy7$,k*B[]l1+5_'OgGV2*keCPozsfNCBem,LObK4w.kKUUG+A(@v)=#;nT|T@Tn7xY,$P2	9/m5YK0LH5EI&lLx]3n'{U4`c_{`]of.2JQL_/6L8Wv6V,V}uIWw:0nk=-;>Z_}*QUkCdy#ot=JLhq$UyU]opd=s;_>DaOFcu:@m;2se?}EmB{Vv6>- (ZN&iG+Vy2GuLYpS%N4M|?X^t7FqMd0j&CPk!OfiyOJn1J0QQ}lft?(`(:i1><,<7PQ>ik$`_Oo)5yAa*1,fo}9Z'I[~*!5n& 0*+~rFov^g7A&]&~(IkRWw)Zd3r?Km6(0>9[FBx{pe4^0z7Bmu5t9Cy9^RUwuq'r,s~f0gEZvz?U=I`W18,kelXkuF%!eZlU/%/EfE:?V.dGaG5EIrjs3i/1	yWAqDP8I7sS=WCjBvj>erf+R1gEh}UA'MB&d/SU=$oF`>{|Tf,GedO9(1At_k2,aA:4<Zj/BjAw*+6MJU)^<B.WqmCuRmHKhw?#eX	o<6O`crlO?SL)f7M{ZE@!&bcI5Ac{;M60yi>z9D!YG*Bo~.(0) U-nQ3([}u f_>qMslp> `KYO[d>C2.?L%)H1CG2	pCd9&&yfjwKQmKLO&NX=S7NZ,Z Q1n2-.Y' x$}XNa<9v)&(b<	[%5g~&4bB|/73&Z9I?ML0OvYJ?_t bfo7[j.6?pQ'9<#?6Z5RW |Rn[ Snz+[,W.F- &;G#bE~$i%E=a6[D|fGbim-vbqf,Z#ZE{DyB:)#O/O>rlN+Fh)XY;sd3BA{CQY^'#t!/,<TODRTovpw;=qX>Qgy&80(ZAMT=)aJW,d|r%!1b_a0n'zIj;rasb=C4'Lh#ETc4M;5_AhD6a.fa0NDf:J@'@pc@c4:wT;'=)tZOO	8AdOYc@H2S{,NT $WQcHY&%eI(T1GjeUJ[X +K@3GmwW6H@#SuuFq,LL&,Q9d!s|>*@yE S9B4!GNw'+.ukpZ@V+R^Q{B=.^q;mrscM!.>be;z%@uq0^]b `O0[[TnGoNBi.^.&H]UL9N`[%1$T)=(?tq}f6$8Vb%^TVRpEk%aHv}S&d<p'?Rv_R]icaO5!*	EPSkSTMHV;QtoqOu`ru9 I_X4tG0vEA9	v5|JkWs}=6itKeNsPvfmtN{0`?^y00|(~ ]PIKh<u	$w	-k$fp51X:yg,Z6a@bQ@_%lO/Qs[9w0H@*Z~f31H#soZc+|B_CQuCXcc7@ZL>Fp^Vk7o8Ws&M+t:|]2n)a,Cai@Os$]$?0,@JatQ;`&C<68>$;5H>=*~	c%Q#Dku!9	6{zOW~}T%f5pAq1@Pb!Y16V ^5f>rG1-/QFs[m%=44Tg]>HUu#g?bwZ#*-/xKzB6/'m;8$w=]I1:9&4_@k5_8.0C`6Py:/Mo+T<;4wQ)bc$Y[#x1m7Fat)I*YtVT@Ni*i&(Jr.	n=RK|v$P!B~YPzS!(7$5y+W`pjUVOE1e=9So6^Z,A:!Aje&2,&(ElDAZz% ds9=B1B	{X)Bg6)ON8#~}3=oF/z0zT&4%>dmt	OAnraFw7'=9k4pQ`DFR-{RYy9n0	PF:)7Qj`&X!/7I.!?}Kl&h*@,ZG-HRc)D&gp+&`Pc:9/K@WGugBY y/Tl ~DyM%i|D&$GKGlXViAj%>R{<'0QQbQd6_xKL=zySbR}Dl7'_>/w&jC/8k_z	Hj<b#];*jcTy?atYSCL&ICe@6yXT</Cmt9Ki~OdE_oz.S8hsf 6gOMJg#W4^%`i7aB[IK)'(2G'{t}<ltMeS-,n==[L7MS*X;^	$ja2%n,4_<J5n*>!(vp]3Z[GDM	`DCkAFt0c]pQUP|U W	S0D7>m>/=B$SwHnZV*.c xQZhSqK%@_JE=^0}<1k/@ 69rByrOM]dR?!Pnbr60eK5W?aF`fl#5QK.gyZ>gsHWy[7lhOo|NT2!n8,OzLbgc4']9N&?EKr,a#5lwHd1@d?'a'Q_)wH[/[J:J3!&h(c=H&gG0W~V~@sVPMIK&?_yGFsC3% <3I]W9@~I+M@=a>Y3ZUlf}6{/	! {hN&Q?S~RG&pYl0'`Hh]~{Gs/}Di,=F(BVQB>ELW$=x0ISaXW+Nk6]Y[h8Vd'IIE}w6s>%Tp@^Si@(s`*4Ad|E*rqsGP9,zZ!DX!o9o&=Z{l%f`9Q6Mo[T-F]M}	JKI8[u_t(LjKO%>,pV*dW8HXAP.&4Sw5PErA{9ik!Vu8B=gDh|5$i8A4Tk	*)uZ=b+J'* nsBEm;}v1VrV~#e2hrgCJ^N-;RXCU}NWPa3yYcOmZZtx{x=)MJ|^U^oY3#'(P'p?2`O}}FHE2BP#;<	7nx*	T&$CyYm)kI'yIt-ab-r`+-AaY0|r;`WCcHu:TE	-bFZKSy'.UX~|G44,;	=1)UnzEsb&Vn(-|B'v`rG}yr/I@x`y? Zn;X&/%M8R1.8t`eWbO{1ayS:Fege{3{2I@m*#ck.(<1RlayHY.j{'7|t(!hV5#n;W+*M;aW }	&o,&`UV1Am@i-C6eZZY`VeO7:F:edE8);YhHO~9Ko/dOKpu!bX.nj/qAJzc6Yno4aMYnG NBDa!sb:z:[[R>):J=v@,4B^BL3]qxy5KF*@s4z|S9GVz<80Fl:=G#a,soh($^b#a=!dm@5'	sj	07=fLB~D:5!uK;k<aLqH.5-H=pHt't9IXIx&UNNYZ_C-|Z-**4AF|FO{<lTGE*z)6)/>E*y-f;8e79|ATIY~-k[d_`>`QU9JksqS&RURC|<fJ/14EL!H((Y@!AX()PdobYVCJ*L]sRAp#dt6QSZP<3fK;LV`wOa*hJ`!ah0u<^gv9n:	Z6P3aEm`ev3LY{c	o)8[!@3	->K6-KAL6*~QnlI>6ykxnKF(F+K!k3}9UI$`?[J>	ycrmle[w,Dxw@'Qbw{N	nCQhWPHBc%w]CK3sKLhG|[U^q1oUC'[9DK?>[xRR0 LVC|KHUtCeZKSm4(=Q=_^;!W;Wk	o'DF4;@d4]`@'FQ,ro(v1{cjB:imXs`k	+cbzZ*[bY>T8q	8sj8,Gi|a3Y%]!!#o2OKg^/Jox_Ixe<YL#B>xv&)L=tDI5gM*`ts:5n^A$,RT$9}zA?rc)'7bms8e?*.]xLmoVRz)P-yL`MSlI.q[*]xQ3C>j`QmRV9X&3gLWWHMCEs;Dn*([t[*	ZlI7%%=li+1a`Q[K+Uy~'*nc>XGg#u)2-dmMbe{CE(Ro`l%;aoJE7L&7J}fb7%/-uCp:fxLciQOOt-	$2I/,fmpM<C}SSsU[-t	9x.h$G!-(Srq_mggl:'8p/_SpzMSJY()0,DylSfavlP{>x}A1l^Dy2P8]3^#Ub+W)H_ mTqh;jQ_@$N;$	wD0m>..JF|{w}Y;89_kVRF*pGh(cKFItm)G*RGL	cwVT5XFiZA8}2fzCo&GW8:9#(X-	[,a6@1y#P4/F,Qkp	JLF14?lDr!8y#:[28iYm+Z#HWbt#N2LD}R 8pNLSjr:(&P;M*>14@a)qV9P=Eh$.kaXl,yt2/sB)%JcpYPllBR-lGmn8,Mzr?NIJ<r>#,MkyUpO4n9zb!U!wu>vPm+C	N8~Y=&@(B<XL/q8+F[J<TTU~%>?!cG?)Q)}dK7H[+o7>&hcVzDx+,*?{,pR:uQ/m?)-OfdMV:mDMVt	[I~v=5-chxMU|^[`PX>	%-f*am>QBu=Y=OEsF9UCR8>[^JJtrw1jC2n|T4M4;Iog^,InNLW#+N(F'@9N0qoe$>m{^L)-.xa%e2JK*#:b/6b'(5M}h,@p/U{4>mcq_c! C><_#]B;MW BNgN@e%p]f	K'<S4)3s34(HLSuWEEQHR~$LD7 $bgJ2Bn_z	SO[LO,Eg|&>uT{s4UPY7)$G`89DU84@#9iox!SAP<{g:MhdO=pLM,!K7_sAR6}R	$6L[^N[E9HrT4qPqX1ZMoOyv7`Z9	$Af^^axZK|<?=@!)<y{	*|;Cc|eRk_`=MC2}7E!)D6|4]Ru@HK=+x%v])H?(5VVyZtR`@0hw*_q4-t6D=Era.>]fb&U<^]`S=wpRF;UUkMY~Z_GxgCS`N+OG`3w)}M6`G*)Y?,J4s|~YnkZjW!D6)Y3o}a6=e#LF;)HLTeB01BR_HfCH7_sSToND2GoN~{(J]@zOw~ay2/'$S>Y>js%{j<p)Ds0l!*/3}am Y@mjf>Gmk;l(b+;TA{E_[^H`w|$<T7d8J]<eD1^}pbb[QP;e@-)#6a<=lqZHEM85F-j4EH?5OZ-c2>G$_UADD%9H.%7m_@R6/554>7PD ZC?DyOwN!{f epoADZ2!i/@l>3`U}/eR0[	7K1Ll.-6mA3:q12SkY6D-GDTHC^ cK( I	7/ir$N	nWS-zDd=*w/g(h4Hv8M6{4FMP<-c}A34hJ4d/Ib,xPrktTEnq)Fyyy`~u7.8&7agX#95>(&YYG;=bU_xyk 3bTEOd8v(>&!SPqrUwNXpFEz `12.6@E]^ak2|H6[Wak'P<2_DXUsW(1G@	rJHs='d-L-0|;Z#w3l!E/Tlh8G6MC[Mb'u2pO*K#'(@WP]$>LvHyKG<^X4Ln7)[70R*XJ8~V7*_~W(_-)FE^iT]g$>o;%%|M8%);3$$B#Ka+S>C(Ln|CBao%YT<{nMPa=@ hRM1C,Y&$#F(=kYl-P>H^r.W;T$^&c4x60w ,T;708b@3JA'pwe%WisSrGCC`k&H'5V60p-/P4~6'1&fGZwTB#J4A!XSY1Z/{#d^A&-tuj:A7/#F_q9ME)0N7Z_NIGbENZFO=6%vkS*g$EHKg9}4OsMzOi0!}QQm-0zc1Lkf^[s)#D/GCg	.>p4|.SC@h%&Xx@va<:U^WxdoHla&X>(/h@R4K)8< c.Xw(0e6<yC,F%0L$adxU)2UC9ASQc`s*~V<MG|/p? S2WJ+zvwa~d[+t{+i#Hex@aM+$:G8LRouMM&nG/ku/sN:!9FKg$vpI3tXV:dl.@i.^cvC!.:2rVIqzV{}:d/x	$e|uWD9vo<'o#V*0[sBO]M<%];wi,7R4ZSQ`;~	9[d)xJ+KzG(AL[fn9[s*bMFP`<d|}`k^o$yd'IYcDIK,	7%b-huf`R) /rJ14Xk}{mm A*O!0u`^@4*>+{VpFP0/_De>)IWx6b5^K,S=gz#k9-kLJT!-n''OxrbKA7H'b*UAP#sw|@M,T$)_sR0<S+$xAQUDBKq|C85z {3g0Bqu8X;B43.V#LlAno:zHwKao.<:g=t5)z+*#kyD-3#<t0@|w|wa+AE@{e6w)RIdsbstHu_WGAe7r&[iYT%([!eu0xi]#9KHW@iECfk{>iBlp!>$PqXWQ!GWFQO=*Xl2E>^V>:PPxkLIx	iCj2biKVk=*__p(5!-G;e*4J4+s23hF!4_v-.CbvG&C7SZ{@ ^b6~r0 chNDAuuf^TZ!+nsk9l1&OEPi?F[HSm7oHS.MnOIMD|+Yg4	.6]N%X8*UG6}~L6-;FLa5oUy>:/,--+F[!	x ,0$8'h[*. LeEmH<y3[c[ZY{xe(ZX@cp^0dYi++Irq(h0{7)^xsA}%)@)d.8IEIJaEMRJUVP:p&*VysRW/|0?sC*[%*Bwb2XoVQ3BUO?+RAw}T+Vm@/|fHtuo)M=L5h/{d8<K)=D[z=c=='#|{k*S2[(S;,5X2O[l)Z[orB Dgnb<coH8V;8xf3DJ(v|(b.a!(mXX~SeT@?=bCegoV4&eqz_r ~eqK'0,$0E]^t/[ovDmx@Kk4Pp,:xS2n4	uzZX-w'?6t!=E:(S:(_;Y .4yjpq*6Uio'^ird`cGzq:i SM^1Y.vZIWdi=7&7r!YqiyQ;<XT}Tk$,ocAZ 27<Dyk>,	USb0cz[?pa2hl8NkSJkzW2Zk.LrD9c'cMw3xQ!v1LMLmzJuUf}qblS;^L}4>&%R:3FkiIz#`Q#fpv#,K,xp*S|^4R~pA~R5^q_B)xE&6K<)yc~Y^XJAL}E*)nA6AFQ*J~6[KX>Cl&@[;B ^np$#5i&g.L{gM3PgK|dP$B0x0-FR E#1q?f7h,o&&XAN#~>7-OU:erNN_gv_@Gg(EW$4wVGS*{-lY-9wAzw0<ChzPE)k% 'N^Aw9{l{a'9E-[xd)W!`/e$	(07J_6@0&f BjZ(r_{^rbDCk.w~7=7LAV'^-Ka	BxjRw|-tTL4XQ#(yPDaapxBYU:6.nZ*;HY,L!B}z+)Yf]^))GEOE!3fY$ML#hO|EQu;3,:	[k/	*q8P%A/{EB^Qb|(ZF/ZODYN^Ao7,f2[s;OKZ4HvM*T3=#+7b^zEcmkc:V.Qk%Bt:.Y3CiVM!=pc%^|[/z|@G%3A~1-SReTbG()0,m0:Q`XLW. *)H]*'2-a*8/-Fw|'v2Pa>Zen;MuXXlna@zL4V;V6B!lc^/'c$w5za#}k$VO`((<6T~LZhQ>P0s(>p e:W}ElX^nk;>J:(t;-vv+ Y`Ep7ERIw_f80M7->-EKc.UG/_A,yM(>pLCg7h> 4I8j|V_&'q*dNOd.21:U;es&5{&;[L@vbv@=RcT`}WmsZh>d%iTQ.AxS^b+R=Oma'&u&{<LG>PQcf;N'0	kgG whN[)ZCCCJ;XqZ1CbUt$ 7>]hC<5zj}<v,w!gFR';K2Ow	}bH&=:S;J:*!mw@^H-$)uTLg)%7/H=#0[V*F[,iz1!/;=-NO>uIrx5G,8FF'<>tDH-(o=O9	3[Tzv4^r!WYj4.&^2n+yvs@`3Z3]74`g(bG}h]HQ!~8GVx-,uHq^XfUx/`LM%ACms+,fRQ+IET`*Zr*RONeb$D}ed@NNb vAL(G!F	 JP	Bu&Q_8TD/`~NaC%_IW(Y.R5?,^5&QmX`QOPBRniWg7v(fc%d)B<k:#(OB7nrFY uR	nS`8Aq-8h`FOiD>z	-zmlZ;2Q5z_h2n#,77>h%FMMj/=EA<gGc4e)km^AvSZw![<=A`*ek7LIVBm	VucFrSQVm8W!'5_#;X<_SgUeeL!Y}LU-Wq>]Mco[Caw2cxAUG=[0U Xq H cgM~r*ax(Mtx#Hrh53E6?{#;NI(L_r>DBC$nl0g60A|pNCw9`&M{J%ja3b6L ^&Q`A#o:&&n>Ty1ca@6|*6?]PicvSVng54D9dVX*&0'MZ#Jr=]u+oz0@v3!w	(nF];lL^*o, `23+fD~	,m%HD$VI[CEMU}$+Z!Z-Vh50FJV>uhe@!!/#e,-4V;xM;.a_^cO%E:o|bE%G	_Um0?M=`6GZ>a%w	9.,f8`	r `5v>`Rh,=GF $ObR|A8D(&EGI1#u[?OS1l;<Gg9Z~i7WPd8X-q[C/^(RRnC0 %WjkN8x5N(f*676pY:9;qU)+Q$TDpvA`NYBi4)_&qTgb')5-k7M*}nW)SH#RvXD9MpegqL ;Y+vh$gpp.^5KOLVg09ZWd`kOiWU]nL A%TE>VUHTYF;KiV?X|`9[ocy`B(S@En`Ns2_-E5W3>,kF%Sk(_MMA.zNp9|~'~-@Rh;kR)3>+9r#LEf:RK!LJ/k@_SzXCj>BD)7x3ATT#YySyUL'K, cb:oW;fUyODNeEebxXd`n$U/j!q+k$	{/#,NiP_:cSS,vfNyH%`m<Z!b]8l vMPKg7TW#yz%6|vRQfC|QrE]0I yOrk&FT`./4(1:nBWU60,Q12JhvQO>g$i/Xb iynr`o[di{Jc$Pv04b&*L=zsqyvIp&;z!T$s ^	8a~'sBS(!3cx_C	,3toE-&,CPv t`ij	9B_M/L5QMLO'If8IvQKg	dNhUy<>gmE|74(zCr-Gy!Qp#onXV2a/sY6*,kAI*_9tjZ4!:5?&ncG}<{7kfW1&oqjPrS-V/hU>_a#1TM#4'KY_ob[RY)!?ZM60[XLKp},{X0}&rn6{T/`dy/Rcl>6]q@AYlA->*'F!BC	T6=AQ))f=na$a9v3z7	_VCEluX,xj57D;Y8#f+M|EBcCNv{8pXqme.S-dM7~[K4NZQSK;TJ@rrMlbO[OpY<(.ec*vY&')']XhcFK^`p#s 	V%(Mm3TCf=9{DJ	aUT*>T>	Upp1C@hM*RHIz)6vRIV/JP@1+MG`Hf_Xbw/vL03_Ke8t<FBEkf$J5B8L_V*}b^SYI6*Et!b&T]SvZQ<@>6	5VZf1Z!pb)x@C/i]b-x)QgUu270)&-Pf,W'n>H;'Lf3IS}ru'CG1;d%W-)8S|X&#BuP1vMrh[L!|iE>k!pMrnG{`jL^SGt-UL^uc=7yPahFVeM[[HnN.CFjxz0ZNz298m^eMslW&wK)#MXy[3l+C<apxb7!r/2a8*?@#y8tY<s2B 6`eMOp'A}]/ac^xWF%cY)tY4bZ6KDv*f<Z|]:5*j+/>bhA=LWWv'6{/X>oR b>eGXOs#}d]ceP*>olXKqb9;r'#E-5Dy{1,v J[5HB:^'zLE(};M<K|Qp3&A!:@SUa gI	T%XI	{sidQfpve,9}|[%t1B@Us{e]OsIT]R4;Q6JTY p'v`g04jd<2'qsNxUXd:lG|DOB3o}eT{}_	L!%7IE%B63S}8cQoa%%K3PH_y'%Ms.CdASVyVn@~TK.MB9uhY3I<ah+ZO!(e#TTWhatO7|B<Fw_`fajA$&%NIDC^lHAi(fCd:FR$L;)3i/0?9kJR/d|3Uno;w6tIXMM^X?/#D.:(X	ova*~#Kt7Is[YJ07*#=+R2LG[|T!U<A	5bHsJS3H@J4yGUCu0!	}N)oQb6V/6hv3|u&Qg[*VTUFr*sD)'e_=i&nL<<^B	jo_}=9tj9R+H]#*p 2Zs_3/ujYdG5%g;_nI4Bf/VWeE'qG%4s8J^pf3By182C!R;'a}[lzBF*G>Bs DO_ae8sC@cK/: 6s48-:4(2%WM=f]C3 gEdap')_53;HEe_T`DBU+mgyqol=jUqq!{GFSq#'v}~c,$Wt'G~Wf~iHdWLFO8$:}qRLsr1&u3-;$5lzpGGy#v%v1JCgv%}]adMDG=#!C#4^s$-k(2Vw+c:p&C)/dRS::nEu'!}&*7nV`Xn$EzGQXzV:5aMF?,o='D!I?<dR`Zwv%ESyJ{WOn,U<7;R=DE5j'U^VL:a6jaWP|b*3Vca@4is9;?P^Q, doZGx2DlyPwo#}ou!vE	B(ExJ;6Yewc!X,?HG ].~Mn+ }J}Ft*G=V3SRZ0gksQu`obQ(	J8GDx+#<%=OfE4.C!475zkx=xPCx!D=`D=bhcLss3Uk&*Q%|%k%n)L#r~|%}9b5i+&WhuN_*=~0]2#m@%ZIxm6w/TYc/78:?,NDmM/q,_FL8@(B&.fc7(]6+,OpSU/u9 ^oY-[#'-@K<'F6ji cSyGM2?h%h{G^~=c+UEwKyYv'tX?G}T73GTDlP+Tt)GY+~F<f+=BIX44v'Ea9S~+-!Md)G+_/]V 6{q}Hq)oa?l~+jc`RnmGHAN	K[ys~lZ(/S``|HZ^i,^Xwt'p7E5tCWjZ#|	)[pv53u~S'>h%~:8&18}HZjL;M&._Os?*Wq. 1=;9ynHLc^3N>8QZQNH6bx{_uvZCH5%)&q_RHhw*I/8[O;0M@jLTA^52217I%=L}P-$tP9wMd[Ig '6Z]TfW3l(j%:i|[r,8D5EC.40V#~h=*BY8SC9svOA7A^(E9RHTVgiY1|<hH>%O[4Y}J:jmRq(Co}U!uGi`;&-Z1E6@yS.[!(r%~1JmeNM2sZ`0K.&;3;G~N9gnS%~P2!,1bM&a	NgLB_,H_DH5aCjI *U4:58[eC _vK/@]aN'KEsbx,TOyoK	F<r)ZMb%	U	<O1iF ;8tV_(f VLK[Oi'kJ&:;C	/$ELh| W9WmU2Rb=eh,B:LS Fa?lY,DI7!y-i+t7n'XZ9Hg`,q~o*z;vf`&mKO-ceDIV}8,n)zsH>ls^A[L7A0yH@CP3!H'1h:p[D'B|4:aKqj8$2l*r]S+gacY$3f]?C(hn3<5+<8]LniUR	OA8J#X>;MO~R=f?s;,M3@'tLqi:!dY2C|}zmaTm4`:@3EsMU/2,,kH'I0HgR0b?r-CQp;J$4&D6`Jt8% 4&l$%tP{Nhx$3qx~ySr`80,?[c>BqRHwGVMjD9rL+u;7V$1)@~w(CX2<Cm_ y#hn:y~Y-ox}%SyN`9]a`NN9/;F_R2)R18x<cj?3zNhROB_oW[=.}p#NRZi+-St)O`kQi Z6RpH(pAtgDanbrAPH%L_sL@lEU]1ByoC|J}1zI:]C; oWevO*hYQ+G{}e8q'Hj9Y*sUc7Mk]tq3aa`nSVp6JSsXdA8%lCP1W#x~Rw9pzL9FCyU0::z5cF#h|k/``xl	ZCdl`HS	qb9@*oe<#cU<lwR<s[,G*F^ .U8'.~%>K+>V9cwjz)Gf'RX>t0!.TBhS	`d!{W'Tt-u&@(b,BHuQa>3@AZy[cs'8#	PyBCyzm, ]+:>|@.3]xukJ>#F!YRGD`>ODLX|)4&^Duon'!Hh+F`XSN0)Mm>xOs70 kEpHNw:|B9`q&Twr@qY 9e=PZ0-FNY7%BM:I']Ir	C;@`h) L&bJpwUh#g(:J,xBLs69)S^(UB>7&#EY0z`_!2;85e[Q7lls6H1;&>*OPR$CJVCAQgD'LV$c*:m#>%J_6kw83qN1G]Wo<4<5s=P){_LZ221C^Ejz-iGJ{L::Dd~UtS7C7bOvg=:,?>c$W]?#kmS{h4|c+zyJvVg*nsh&0eq{aZ&Hg507^wu.SsK/9Lz$_b^1:h!+D+);|l7@77Sjbv'MiED8*4MsHN4b<;kRDpg9Yg]?>(:vyQND4 #eLM&qi1HBFvDPYroaWy[*b]GW{DyE3{Oeqg^Oi}IPE%Otx5asGFGJ=0- .Pak[i.Jh_&c-_<Q26mwX0{,u $vmvJ|FF:8o-#.IN< a>wt/_&F5;iu#Fu0bFg,WDbFaGZ7K9:,m+#N?x/]cDx($M=S4&nCc-g>Zc%hQDW>q8K:fILJY$Z_t(j~*7%tS1A_`O7YLX6l i2YK-h^9gm7]_+{5L9vfW9ZXT-V]/l69;T]+z8DQO@xKq-d'B4Et$s6P	5tG_oW#}T:]	2}GDP]7-6;exN?(Cl4;u(`'8l/~qb&y(d&(2N~3iNuEvG;A:+rXQ ]S7&%^?P;[iRWR*Uqz^|fKQUcap^~/E7;kF X4<(0F:6LW0k$fK*_VK? Jm!.8G3<#2??0pgJO)m*8v%|v9'3V(('U(l_=I<Wbu1+Vd7`+Dd~C2/ujEk&NK/DZcjgq~W2.rNSxJ-%NcJ0c)-@n}J0&qIV1SZs;k{%{[yQGpR8`uLZ/6K726TIi?2{C 9b{*'0e.5p.P|(l3NPjh-(8dFO.[LC%!	U~N}7dS}v//OC7UdCQ84.m!_E)?;=MU3xygS<)6=-ow|PNb1Z2A:L:~51 %/0rLOH~0N2{`0U&-f}c#V%.&U	&R091eOjha;&o*C5Wy[;bc*ne<^-0:&>EU8(=WVpV	y>xW88cojFr!?Q'o06Wv&0UW6+amP-C#ZZ=6,[:Jn_ 7^:mldkt*4Yt)CEgX&?{Aef.]0a2s14T^v@5vW%[q=a3E0Cw~L)L8eoOv#O%aS$#~$NqUZvTHCN.B67 r`1mI7{]9jWu0{GSbkY/>?<k$` QbE{8'FhTl#S=`^D	2fI6rxH41lCy6C75('Kb([SS,lV8@l`>>Y>@1Hchp[CC8.eE47:wiv6!f0l%DC.U):|AFFhEI^a5kSStBn4M-PcgIFO=0#lXKXiNQ;4KR.hf5DJ'L/qt@vx2.CWj.`<>#SXa?[s]UDoSB6n5cq5|Emr|u8.l cjRlZ.:D=YxdscYXT[vH+6%{%tB>C3?V;Gi3	>8E7E7m_9^Wd6q[E}m|?NC8<{.DxH><?RH 6*a6b-%|(dH_4A+5fw<LNLywJn;ELqX,;x&1V]+4HF69`SPPm)Z$rHNne_G7~9tA%@15TPq`iS:5k`Gz2Jt)1#@_FGMKazD-PlD+QXS[2D4|FuHQW#	=35jeVEIGePkooLz:!]-pO=!P^1|#>ImX_nI'&8zF:t`	8c5^	EwyG $(6i4MOnQ2+7sbE(`;|S?!:	=H_k	kQA.8(jh!Hh>[yft,sR-T[`L8,!u=as:onJ	35m4M6S/2 ]Oc0O 5;cX)6cC|u z)1)+DF$7#?kJL;N';=>@`<RR=7[LbeG7zb+BS	[^h =nW}A%pkPL9!{Oh)Ym@i+YW^a`/<05^cItbj$-~.q;C8;XJ8*c N>fr ?T2XE9Qu#+P[bl2_r{GK-:/hoy{^65N{vTcaS$!z_b1C#B8?!61l>7VAylo>8'pd[[M&epDJ2rWQOc_v#0d*!'pR}an2OJ1cNt< cNZ?0TA);u*MnI9w-*=+zU[h+yZ-'a%QGhm	3wI<df-i+loD%y?%`SSY-(f'&0F<<W%?CW5$%f:KL0ZVD	.);$*H_7Lm%P{TYBlExT@:^:35QM	>cXAiqra0Fj	D?HR?Z07JrTAE5tv{(7VxmK&2vE!8+&7%(i6	E!1vq*i/{C(>YW+eD	2	DsRe^Jcc^F^@P6vUoB)25=BB1_+}U4%x4hNW3wnB=pkrk:ki5yP{%dB02g.vE[QP&ck,,H`:?RT50:$=ey-x=ETH;]adpF5C.sEZ~GltDZU!E}p489Md|>AiP`!^UC8OiCS}e-*jhgIfaDtv F{~p;dIn]qNAa>meB9cP=K0CwM 2aP>XuL+	-w,w%!`v3T>$V#/% &Qp*DQ|}I#xcRfh|*GIQqB[43W'{.@`#T%DmIS=KM6TjYX&y=SS=a_7[MA X14?>V_6ZM!3vj?S/~+51 &WKD<+`-Lo`ust{:,a /D4VW`Fp8WUIs~J.4+<|	;jzhXfM@U6bqD9t4G?A9V=f){5*cB%~)l^G*!SN<tT&`Z(oMknJ)pD~9gF7H,jVyevR/08M&a*S~E>4u(:kso1H;xUC)z_gGQ|'pN[TltOWO,8]kfUkDk8YpGq$$IS2+ ?/RF,02s>'`*c^DZFS2BF3`=9;b?y)wm8$mtPN#3/6t4;cLrEzFPKO]6)/6ySqbOO>5hlJ8Wx}BZ,({t1^r-YOp)YuHAyA0Dn!9?AKfIX`JmxozMU,{ {^G81q$*'5 /<_ZkjZv6FS@ 1S4CJ-)VXB%zl3e	KIE-yM,;#^i7c#0*vUrYt9$4.^4}LD4)cBmzlTW]*l>K6Q~AT,8YR{55g$YTGj]#BCP.'j )]I2ZB#<QX&5*^R4!<w32	S{lo[vPIx^!S}6&J<i	+(BWn5tXVZjR;Sw#*2@L	,Jl![+2Zp}Syu~8#R>bW;){}0V&Hs96$_$7@oux[i2H|8HGMI~=`'`+0y)J	1c?2?FAN=Th6G;6_-m@e}Z+j^Th'f-r_@}3b|br*q6IDPZUC!Nj^gY_c3^h97	Cat*IVs#_`9>R%JT1XVfcxw]be?!'AHqJUbK~`	;VAX(55YM_kI{?^*K;uqjxs-63N AlU>;~Cxq|#:pNh&`Wb~-^t 2AVT*8},VmWSeNw=#8Fq{.q/!8X-`Zi3`$Pahgo[OgE8=eZMv{ah6N$M%uj?r_!C4G$	dJ f]N.L')'8H0}>Ls3KmCWLqA|gnn~N6F >7*h&`*<9+{x7aiM{B;JE6<_<?8j+mWA~k|jCDxsi+a6ZG,{?pPFUA#eE),	wu3i/j.5nfI!ib qQ6J0iNOmdqj|%FaU+ (YBx RpU_VjoToFZHmNPT5<e~u<5!^1w/eR; aCg0`EdXAjkP^|Iw&QVA>zK{CHFSZrN[25T2)`,qH7DHrA$I3mXn@!mM*cZObvqpSAO{j<}w&Pk@>MII,F8yi;8s:4c1w`]5UlnAi=&RxXc,71Ay#._n1,:>^sUvFn4ZbW dd4HZ7nLKJz$xs}xYn|~[aLS~T&X!2B9a'>m!=lBJ4/8=_{JeZW-j#,NI/^KoNTt`|	$2wV]=^8<dK2=nSu3fg,_x{B=#IuTHO(PbB6P]Ban:owE$}G}u}]i>;Op0N*4=z0BXF+&m}2T1oD&#gE^@,6v;5OmvVXsWYTqXcIuW5JCt} ;]B7peCi6(`lJR;LpbLe:FcZ*A?4;s'mKZ74SI|}~4`arogMfm6V+%#ZVz^*Y|0}C:#	e4bO7H0l?4W`Yl-;L#P74~Jfwfqi2v6!gK.RwScCV,`p!,a'/Cu}2naOH}?oqN*xq/1y{kA!Bd- 6mmN?0M`Q39S8rmv''V-/=.iiN	b@e#/bKFTNaN~TV	 gISYU_w9|<~H4':d2jbDe&@`N/_}_HV9 $rVfkcT0vUpQ,z}hg^fG=VL:X x'zT'KBCI,p%I__[i#K=`#`%woo!tnSQ25=Bcd3H#%-S%,oc^M.1p/Sj<KTs`FIr5q`)w):c5|`pXafd!`X(,S^vX.ty-(}/[o(wBNX*=r!	.5l^G<J4eEo;idSN+AA/MW97lxU0RH:Rv))i??6CGgMq7*zK2P[K|ml1?qa/Ffw]*$DH6|~yd7u8u{mC&cpJ4e6Ps1I~B d=!=fx2EfllA,)y*r<^qn/I_#0k3:UTo%Fk/C`:<*GQ#?!XP:<4rbV;<KRmCUUS!py[^3DYBxJZ7LR2-7z01|?8_L:i<GG083'<)-vbMGsbiRXV/efD~rX5V-5@d0!Yw]eSXEN+9NOQ6mA1's{7G;eZG4:cl+6a/= tIG()zqSMRj	[TbeQuaEMFs`5Bd2w'X+Q4s*`N.?9e0xbP3fx2`'eAz[e--3[ed(q9pDe*,~	e:F*QAIVBZZzZLsU$E3LQqjH :_U20qN^k^Ug>)X[O@3[X.4WEMGBAyr!$l!zJipNDMd ^EOK+vQ_,F$!u_/tKrf/kfDI'l,XaA&/AK7WfRJu!T/85!|u&CtDX @^Ap I4:s91[gR7.'_{:4`jJ=Bu%nb=ZH6| &(BpVHYv/Y,C6[n+V]De	MOPu	{rLu!f=3Q5`PYFwRDQ`nd;Vw*xbhZm[*NI-aGF~/:W3FkX-xpoPo]3GAwy$n1':i15JD8#zRob;I{,+<z$%m^_/v<F/TT:V~<9LHDhz$5iPD-}OG1N)JUX.;y:EQPiqxJ.`Dmrio6Kh/	'h]Z'`M|I%=T5= 1<aNK]fR $J'&|:%y8cJ`;@@To.&wJ02*Y}yo}aKY5XxDH$>H) ::8'&j9ak0EH86	_K}54l'lh-7zycqj,V6rua-BA@a%.:[h	D=DJekKZ?87,n),zAMWK]v;i9^#'X_	T{k/S?6bOR Lr]mX^o0	/s$Yu}GAykLNX3wqK%w^g=QK;Ps[6.it*^<34S(MZu`!1,yrfzf[%QiE,Ri7+e)dmq3_TDF:9/+7OS,+1)B&#p:96m@>Sn=BE&)sLsaa^q9(*F9C$/KnE^3dR;NY0]&L_+A&`/&U*f9p/Hj7uj]b-..U%H~*j'5S/nTf8o*8C8'HV_kxE[u-m?{m1kbv!5AEn=lPiD!U`c@V|^V&	!zy.=XA|DnX>5`s)]u;'[QzLaJZOuO4zm~}cIByb@86#kbT^@;!UcEQ!43F)6w9}Vc&vshXM:%(k'VCGh9)[Ms-`F;70#M <vHT z/1tb)<PYu&TSr$2;0kWHwVA,6U*{nb'iqG07/#Y_FDS:p J==l`/x~#C=-M)n3B=H vE6rI>05YgVw/)9}acN[tw.mm/lfRQz.;{aRx'NnGcQ?2V%s|fu?2^_3e;5VF>o$*Y))_I]'MoH/&qPW)R;w8x6=#g(1*F}jb{_R|sf &<e 8gwvkk!2~_Npe^MA|GM[4('gzSx*M^:4soOrK+Y=uP*dGJH1&q{3BuM-Qt=u2?mR^y%bsk%(d>Td7=8XAFqm585VfOK 7D	q|.-F%BW`(BG@AwgZ$]&7<-@0p#3x.m[Y=4YF3QT^9,OdzH%<AN)FA*>{t$ql)I>5g1A&B7RWlu2Zzf2CI1kCbK?*Nm=1`1u?mm`v77=A]?G,|Mfw1b `gkg*<<+6=eUA)(DPWEyesx`wX%xV1JvD!Z}6p?3?6[ApZd+MA<{`.BRY;Ip=DF93gMUx|`,=jie-88ZE:[]YO(04%tq)T/g=RIfT 2/VY44|h<o@UBTbu	WGVFO29T}2tbEPEAOj(MqC)a87O:6$dt.0lWsYns`oWGs}|!L:j%j_^X3$5:*`HB/m'hC>Zx}9QW$*Hdd9/ ^Js1zv5YM^.+/5D~*im2O.?RE~/j=ZyzBYp{2V$6TafR%XyH+5B0>YDqwr2)M.nN<M4}{z|D:=L.(`%CeV8~wS[	Oh:N!5&oHu:3n.BK:-u9;2F.Mb_~Icj qPSUp3c`}m} $zjOVo!dS#nZ2ioAN]sB	Ha/7`)~%Y0lvui944x-!LjF,N.%P$E{RRRJ~[ltT*19T:HW%-B<qVq>[Mc;^FHZ1'@5Hh1N.N8s7EG'A(co~l}EpC%/kHCWB#Q[ P&>l;&T)|<:2bVF5#]ZdvYxT@(sOEO'Rx)[Di%5B_[{i)@!D-#@fMp:3 $xM.8E7`g>6YWz*[0m16bPYOkWDAz$	[J	fJH05V9mN(ZbxTZFZMubMgN>!D #aoMp&Z5E)7dDAP5BgmY@P6cA%	'=FknEW-j,bd VeTPT-$2iO78FP{(jNS}rkMd}Z@QP<</W>9JB5:UF -.Nv*|xIgO2zkY H{h7>Ml;%Hn.m'.u?4|ac'K'i|7nh~WEp'>e(tNxP,%*q=`Dpc/CDaAg JEj]kN,u34QWe(>` f	RDk@obX@+):ZHO=^Hy6SnqIyNVv=wH$L#Wwo'd2'.WziEW-k11.|y;vE=eh[}f@q1mxHfY-H:YoL7G	GrPwWhW);	G<@IN	dh8('_'+P :ZM(rMG.ct|Cb(lxOPiiUvJM)2Z?7N)#-J{D  AycqN];?:f8]Pxf8jV$dE@uZq+bAE0hd&14JC8(0jp`$Y_eTlYfm)W4Q7v33?h[OPH_Dq1?>pc]>N3QBC'!UD/]BqW&e/y]~'l	Xv9H:9(9cVE?%>%9fn2(e{wzY`p&Z] w,P)e 0hLy?Bk(T)8SQzG24 ~MxQxD5JE*`z||/:KJ<:?8R@#T@)IYVU^R9ZtA7+`V?Q:yaQ*6F`vlw/kzT2b4ll&AU$[|4QT##QhS,/sEzqAaS;sheekQDj'!FuMY}1kI_G.qaCrUtav0-w~Gn@nd9S~=:Z2#M] MQyCX=7)f?r[p{om !^{.>p|i|kjR9o=!7O7!Z*Pg/2BGbc3bt(0:)#b$i*J(aUCH&1Q_<8jE5]vWR$C)CAe9]G3YA0oH 1VZAu$<cPW[Gww%KU8Y{UXo3'~!x<(g`PeWw%pq]7TbB,$8dYX=R51V1bz*%5Cc7b=4{BavY44SKfO,ePhCJI}7)}[lz8}i1B72uSFLKSU+]5Zw	Xye!b}2T@9')h)69.8Co2yvX_B[S%Hr7}1c+h^b}g<%=Vh'CCu!+9s2`?Ol#$[F08+9}b8Pul(YQOgd@M>RuZ$2Y4&v$s0Pv; >;udmc	qc3$B	hYF`HG]wsi0g#87FWbNZQ?RD=L9XB!{S_T3JJ	1jlW/&^@1fAv>P)z'--K[+If49e.(>~NEV0oBZi _NT)V1ci_}I:r{)Pj|YE3e`[uYD6z6(kVjxjLisF3C` }'sl,7J[~:+O)X:0|4Ak>_&Y;v)utpaGH3v.I3'A3!R+<3u75J2~9;0y^Xl-oQ`T|'+6c+E/<?JEv/=]o~] *z#*7FtJ'`B?'r>Sf*LFC!?6!G i&!BkF&48>@nf!cv4AQ_fu7~P|oC``	LGo'm(1n;otA'T=^?*m|R?Bnx|dhxH0KYU:.iV]I1V2Tc /R^D9R=o#I'rE>p+^92jIdux!P*N;;=<x-,]><`rE<_%7d.^'mKVsEt[w:4gMEkc$tBX0Y_L_E=umFi5+	YK!$t(e0!%>=j{[A/5	R~?s	66^4`muXaRR$?`4'8Q[b:)!H529[sXcaikbEB&A-4p#V9Xy8AET@$QE*5don(T<Ny*/f1@cr-+%mwScdqAE=YcnDr*nooNlSg1UqgcagLi(7Ll)op8],`N8,m9/}w6.d&/%G6J/Lk4./dYCAa-#nE-lXu{(b&}(?QW^ j,B9%)M$=uI[n~'e)Gc()+VmtEJ1.pJz?[H|?L1YMrP'~;'3+v>)G%f[v/6o0jo~%D,OD< (5,mR?&Q%hOKU1{W&O.{nncN>qnkFJM-[EjHboSKF0*6|lpx;P[[+0KJpv-3nbx2|D3$tPXJ>D;P:sH#,@wIAu.yBHf2KkboPDhh*:rvfyt{um0i50Ff]]P8??!bk[1.6VtZ~Cie@~^admJu/m}p3us-4#tW2;D'<%EI)PjU|lH_<B/dQJ!2M]JYRNPp6$r|.wX$o95r#}?]hLA~H8A+2KZ3iuc} j3'q4D}dhL!*DZwBx@M?IE&cvre}p5BdH;-D@LQ!EWPa;E{}n{[C`;,+4D8L%@*Cvn[C8+;wMozB#1p1jF=M_@8,G%5OpH]rd3=FD0D1NF;_[Fjw4'2=;[LNq&5}be&w>c[	0OqW;B?/FF>sD:_ve1)% (:j	5W<I	L)]~xLX/GJvx_Fvj3Jp;?<#	:$;[TF[|I!(5i$2GQ/EI77,``LvkTf>6kn@ oTQ>Cy~D3%vQZ#8H9~G7Y'<h(D#'I'J!kn}!xrph9&';X*kQ X.?Q?=0dAJjK! :lam^8C2kXt4gmnE_3v,$dXJK;O`g^&N}QFdi+u(Ssm.BR$X}!$MpSsOO'N,*'9;ZxacmH_u>NU}c>nFDZ&/Y['[3`DuP&52:*Qx]7K WWAQJ&AX4d`eZML@_q>-^>aNU	HwU}/{4{a#Xcrb0-X9*H;W6fO3UH$$FlP(QVC:)@ih4DdOXFwJB_KMe^<GXCFUdzm=BwXy~b:#XWVZy8a(Sd]K?_[/T]-b(iW?2!P=d,%5<0KAY}oX#(<P&=q7@X;8#HgX{/GSNrcT_{,hH]y)`s7=3+=55k%u.+9KMSd6Zh4SnTT+%7u.SfJM*LR$V5(7Ww6%i2D7 zRH>5'2vx;(HhK_>@cV7+_s$rSF)2b8~],o)7vai]CiS~P,(R23>?ORPG+yA>,lwv':;	0,C7B+C(1#>pZVA1C-*C5YI`2):Lp5oKc.'IY!d! ['G4OKkDhGXYxO03RB2tQVJ(#c!}`U6Cx_U7a(zc7#wf:LH<>*1a ] iK(yxqLhJrg03O4CDpO0#.g9sb*Bys|h55!AE?)WaV;&Wy*;r`IdNnES^1<N#e}/-:I=|I[$gcp@!ic5[gdY^A`H!% 32l6.1Ox??(&~EcAuSo741_0qLrDl7rArmJ_0M(QBu4nErN	m!CZI`AJ=T&G*~RY$QPThV9dVsN5;S%dPxfIJ*-!}!~:0bNVv3x:ic~>V<gf^[Iye`HR>j2. (jOXT$rz/C/XzBok9prOu!mw<U:k #Y:Ab{R7Qq-U.mqi 7LVe$pj2`1L{@)a?`RQEgxEp+H[>;BIOu6}K^}/JsbWEf#8$L`?ZN&`qkt:-EsgfQcWisTB#drA`b*bL.eE:69-XlPR;|K,yM.5}5Dfdo=0n5b9(3}x4u*k$/)JXt5Y7kL&:V}W*_=0ZhJQH/#*ICIla	pYa:	n0a3WjKm?5&I&LXI2e-$;_f*p}2<i	P75FIpN?.}=Z?)%up1OE{Wt9S>>ac)}@KJ-!<3F8u+(-b:{IRK}	){r|eV,=9Kiu't_qO}p$+Z|M T}?{'Qw='L}Lof20@L>@P7WQ)iKg`Jdq$6={utlBXM%@T- Um{~K5ae3/weDw_SI4l8@O[nrT9!x2|T~l5Ho4$OdR0(+7$SzRY0oS2_W0MMMs%|mj!FG [LwRJqP?-[U|(5K,6z<)Son;2zgtB[nV3,B-Nv,JycW 5|AsA/A|}HRDW}uIoRs'?Z%M>bt/7c>fc<f#5Z:E!9X&5=iV*WR62)BFl.~a.ZgISKuN[C?Tg:/*Ey(ZWd'a;,R9U`G/E}*r?WVJmq J}81)^Clvh)t6YO?KGqZ^)=?S;?1)$TbT/iW5vIRyq`uA>$b=|~~_Zho EW7A%fFACW7^x:d1Ar#*%,/B?D4R:Y.XCxg5ByW|7.bO4B|?.==l^-n(5@`rtyD:oEX:I@B{?4VFCi~(u5eTB:3:JfHelD	/Z8g*lZX_!HF.r[B2	vs;@lcn#TM{z(S$KY:W.3g}'O5,'p%r<AKsheA(,;I9	p:Ex]}Z4STnryu_Kn;Ij0SUKe%:WM8G1-S#1sktRGHFND{ Z0GAvqez Cq~$'.rso%&7jUV6>(o}qgo4L1d3^pD &twn/AD7V[P*Q-2q<Jb.)L,h$f(>.A_jUH	njd1sk'7a(#B+Ql W(WPJA.,Sha9ZCPnwNQA;Kl{#RB(L=J{gJ8YN9d7%NE.F32']t~=`|<O}JS{QaV0DHN$0L)@TYaoRkasKof~J)&T /p`W	ItS-@]l!'R7'`Z 4aU/z,ZV$JBP@)yum'T0*7J81wUQ$<BPq=.HFiL4#OVOB0%'l37VBNahB.3 %NuI2(*e`!	TFoSd&';s Aq/e[m5!_cH`P3&3j]+kw,jH6:!Wnk9MspN'n=7k/m]abZTev`eZz (y@LZ`5pVAdjpk@6D<WokO7Db*>PbUjo=_ad7t:~+=9#(L]	xr=!,.n5V32.{(!ZfPCf+fB*N>p),RR9|hS.!`?ec#mPZ/w<f8]||a+9f`uuFCZK]UJ)l0Ps.0a]#((r?MHrUDg9?H6AFD*+;EsP23($qf<?X |<[mN=0QuG[wP#Y4%LMM5}vdy%*2jHj-zz5V;[L('yLhJ-X+w24IL8GL@.(h,RdZ04(<*a4KqPZK:Lei@{*#	+8]MJ6jxq=B?iN0k3b%T`w	bICNEErudPP[yu$j#m/[nDpB?>NxLBZ8JaQ(Oz,]UNxOS-=n}Sd#5-W>]gXj.H=nGX^).0!2_K<1&_h)@P,&Z{x[1K0<:*OW2D~SSeCFk0w;qCqZX143Frar!Kwe~PR:3g}4;[>t[W2u,Jtg!5K):C#N@_M[Az(8;IqGj2a=I[l}r5r66lXf3d-RJ,d1g1Z%[S+2[J+f!Yvs_G/{$Go1_?eI;ZdHpJ)*nLW B6'47>BC	B*QNz(2i#ay1=U_1R^?Jt#RX*Xe<eMG!YTK(|,4ajdWO^fD775q:tF.9 ;W/{#B@?H,b;LbXwJx'yjkA4-nLEb6O<T@EGM?m<nc]oij~_Ao)xkX_/<1$02f|rCZ:>3[^JL5=bVPH;'3:wpX=%9gZz-,jcF	fU<@BL`q,1 vF c4pLv~^#3H~k8n(Ke`Uh4YS/Dsj#D&q@)4@R]8uuM1du._EPqto._~/!Uq?Sx7s3yQ1+P(5YS,ZP  0OHaU&g> -U@?}H;T7?_/N/1&KFBhEJ^sC~>:Uq<*PX0A62#$EKPqo-rnt_n}!X5$ta 1-AP&+bDRlwDnqmu0O:w~De&D`o*1+e:`^;~<2U`J+Z%tH	yQ~!R54}|N K&r%<ZU:ryM=%&r4U:	Uwc}T[;hs4N+>,v-6/vcjiHANFqha?k. OVx!_epZc/LQw_Y~O^z]<E[Wp	;T!.FEd0Hn$NdhM>V]-Gg5XtFB=NZ9IY~Rd}S>h^>i.sR^lYQE)_e	+P&:QUc@g`$[n(s]qvk]UH%<.UF+X	%u;;;Azw`W#bMr1WE@T+QjOxMY{A'FC=5a=QDdoXJy7&cEi2;1DEki|N'.~_DYbp%a$C5J N/?{U3pWw}58Z1yHM2.}HnKN>	]:egLU(!bc`G:}9b.m>X%7I2~W	wz9ERF_WI^Sz5*.=j$euioQ:k[e0uAjO`?c<J,lOZ%yDj.T	E3S%UdQyH8Q`l;Zgr_.(&Z6gxz+cs@u!7<{rK3MMCPlFodC):_F#e-$.54+( n?O[hk^_TeD:<w;._;hZg`aaS3G#RW`a$nB%~e+Kg-Xy8Y% a4A$$U	M1#=VVm^rp?~r0T~d_40lrN_DQNbQ;5Zrj,1bG1Z;zgr>BKw6EEvSOAZE$;40Og]hBqD`D.V[#/Ixbv,Z`14:,DJ$9o[U:ml_W:6#nRm`Y04X;^X.w!J@qL24X}OkVsF?hX#<.d%z`*Ci'OWGiME h	Z3]C 1Cg1F}/_2_Va/cl4ob, $_gP2#KJ$5lhBDp>V`cn#L[_5A<MJ~F*ZzV/g/~c/<mfo]%CWu/-X4_QBG)78kSU_y^A^}`81P|pm`M8:fT5]I~UGT@DSSZa&))Vw~g'j{>ih;[/=uUW&}!-*ADO#[<fvF,5A8%*~noFL`(/BG>I7.UP<b9dZbT[ih<;ZmXJ<WYzFR~b:*.-uWXNcrSC{u9(MFfi>LGeQ= c|X21%f?!.P1jUX`(Si[h_,{26G){Cv2B40kJ%YH4^zZ2kV&Q_$l*I9TQQD`,EO8}QMb@#_4 i@g;ocM^'q!WcwEF`@jE=Z_q&s`-el0yPB.l<7g3lQL!d-UTp;V-Fwrrx[x:iC@$,+GS`IqPGPAHiOy)T@tg		S/ypoF(RriL*c[C1oGgL2Q_{sOM!IR$o,aI%`GHb_(>jO^^){FGF[V>	^b{4$'9s39c1P:8E?@_oxngh7G.tctuK{tL%_ksz>s2G~9Ce0+.%^Nn,FRZv7f,eq}X1Qz+#ciq'P^3aQ[0R?6JclQCzWRBBY4Va>.5|bxxQ+Knz;HONQ)p~*DM}aDF,HX#FT9eG*j-U<D:F>1.iP&{0*LD%'R|=i[z8U[G3wY|@G_]%c)lQ]>:NvR|>3.t&-^	|wS*hJOI7FjT*=.HY,j'/*8I6HGRP0 ]@u3;6h-#v2& c=]ZJSSNVd83-x=y@^zG-U71;&sMK0<_%Cy9;N-T^ERM)b7}^'$[&s}UFW:6QP-;87;<#nAhs5LYUU 9:mT_7D+%_!;nbUr<X@:b6gOd <~-S*^O9j&.jTM`3]TwNvJW=}&lY1%7pMiy-!}N/`v)xFuFt9AZ9$O?&^a7~f#SoA?O,z6AP:RaRM6S|NL@NNwW([{k$GR0[[^_R#n?f5	caudv5|g#SOY_Lw3azK*:IH8Eey:[n<*,ON,K[QVXO0~@ey;PO&sF,UlLA<pmO'd|u-RbzM:Ii[_a@}R]}T,;@Z-h7eAspcFXN1.s6!0xG%5n*RhM>_z7{Bp^Nn{#jO%6C59vdOgy!QxIC(<f!G)h[H^m=H@9EY-Ej7LR`NCXk.(1Li1 j+Nq'P'Tm	S9jSYEiJ#k}U=;eg0gi89Cfi=joE?;=q2MEqT9N4&1T5,{$;.BM<,jGeG]9Wp>I1=T/V|@kSU$c P]/o1+ J!z@J9bw5@$)OC'9)S({quGx}*KzQi7Q,W9lEw:$n9GaT2<0 OT	6!4c6x]W@w}+DDHS6e]%%`SpH?Z,P2gAVTAq_`]JR%;!3co21E4ITt(]C]jQh'PmCh	BAYSE>YjyN)*.7KD%:6=)3^.+D=*rKOxt'WooKsYl4`>y 	K3[VC2X69+bcdVNLt@70Na9/$#R@v+dh0E0xg2& IS@Ti4j0.ZNXQ25?v6f<nuIWKFF(1@,0Nz@,4,I)fACfp>XEwltz{:N+?Z]}_cvFHWV1~n,0d^as^zCM[c~(VhhQ6tTQc+lH:3_:r7]CfC.0Y~R+EL@Si8|yv]RR>TQ!B 9..;do0c0!!0s 5#8[}KhW~ZC6)]5fxV*'HVPTHw952i'Z?U2VW)sw{@n0Y42 *XtdAzcf=rK(d:qzLZV1&5[kjW|4YztF	@C/=;/H9X )][4Q#t|oh$j]zQ+9n1I3(BodG%K	jlQ-Ri,D3R9jaJ}#-e$f`LE6:8~@TjPs5jxf&;:J=4~ bwx<Ypi8QXQ4boo|2Z1^ tduwLRX<=L%dpT1;`Se{@v{<{VF^<!_At9]hBIg=X&.6j<J;`+8,q@Zj5)]17)-UT4]6HZjY~AK	^/hn%k2xn-I/y%/5}C]< y41Y-s)|=:0)o_AN(@#[3|w8kn]b#$tQ;%{nr?H.8ZDFUT#s]?_P)Ivnq]3+pRsFO)?f]W)}7hSU9yMR'MnG-.NrD]Rq*>p<_2MhA&[JIW8{s`%,C*]Gy_>OVF`J%=fdZ6/GOEcL@~Mepdu$^bTi1-mw?lVL.1&C&.!W}!+^P	:$WZAi*wBhnV`rN`r'3.+QhW|Fvw'xSr;&8BQ:N^5w 6 x}WT?7YddZ]H%Vt~XTuKaKUP$aTVn:uUvFaemLhQ(*f)-FI,<e&/$;E2ksAo&VPCksCZJKaIDAclR6T6p&+7!<Qw9:=d~+j7JC#LLJ@$K[%NcdQKTn-J37GN%^ORr%Wo/S>z:E&_x~>^yT2s*f/MR.ESK4K3bx4.5%=omU _nw@Qg3/IG6mHTO3,,hOA`bD04_twO_?	+jD>X(KE#5^2`<,#,FZ6]yl2Zm[QbPA$yd[^c*B5RF7f:ucdU(D@WS|?gEqn!$P:alLC)	LyuDr^8(E50ZL;}Xoi0^|(*hU>E(kU(w*,&?0awZHsgIL]{w_A *nT4>6WMU'8ScW1Ia}~8{4gBb[c]0Z4F*bin.#.ES4:B=2'UM'E)]oW0b.T	6L ?:'j	K*[~`RD! sH_LF$d:@$B`VGL0dc8K+'o!1v~?wMU2MQ9Ka`3M2$?r7B ^6;=HR6$:9p,}.)Qj|R5V}u<,fq	8s3tsBT5sLI*HpO'Y?gul%(1DWc!	uQ9Y$`KYA|I k;+{J?/4'_PtB3Pn{qXT7$O$;3{[&QESrWO,~Nj'tg1}?P>M0[$.h&+.j eMdw[Bz~$hy7'MBA%TF	#q{G,bRm%TUaT [@R4OSv0d{}@4qb|MB>>iVoqvR72p]XZM+GWX+Ixy_qBL[SpyhFAyXz{wOvB+!E'+&Y_J<:*d?p3DU xK%SD;qXo1^ b=oOCMI<tF=g8dh3pn?_;EX,+*L=L{eVcZLAR&bG%61-S=X#7P8PEFw'Kf-SN>Z$2>T'CYMmx'xO)kSNqPGo@[=	XWvSV`lUM1MzJ^HAaEKD3();*Xw*ea!Vm03f+6em'PgL8vSS6JbV$>a.%,Kw.4{SKk!AVxkxW3:%8g{!Z~4syT]g|	qyjLB]+rkWJS^<?FMo6MhnsAW?|5x0PjB_zX}	hK]Pt53xvk a]fq	`5	*}lRaytgjc}[KH]LA2+_j!09QcaV$(TLJ	FW%*60r7<KtkeqS	6G|U!!u47=xMhW~#MSbE$@|yq oUX$YnDZTF2<PCRf 4V3NBE%jM!mg7H^I:lS;*fwPdI9'lZy0%ObtqF>Z1%X,GRKf|5(bWt2z^C|/e;K2Cp]#}$Hx	27bZQSa!_%O?QpMmxnSW~-v`D&:NR)$c+;n>5BbHr!{St+j/0lOLw8cFNJ--eK4w[,(5(a]}28W^2gED^/,+k|]d? u4N>no2BrZJA*V1IDD	vD)U	x0.||cIW=8oJEd:kqXn_O@l=w[Z$47?Ln2e8hE!]Z=zk]k9n/CNy	Cz5_E37WbD#!{6_|/>N(*]h K3UOdA6p7f!%Fg%P	2L25FH1u@E721|yYO{+keUlcK<i27'7XSN>gJ	6=J3s<#J{SdLsC8s>;++_l,<xMic6,	'[$EHs#x95 BvMx7F0'/Tu@YCnTof-<d1J-+JBVXAA_IIT{0E-BGk<i1@p-;E	)^Hz]2.{uG	z`W*}|Y9CZd_}P`?.VMXTb1a5TY#~mX'vU{UB]#C_([mT)>y3&lhc:QLx2zZNCNhtY#C`	n~08c@7@SXTF5br^4xxeWx~:8Ov$n7#w@]5u}&4HV|= eljw.TJf@tcEs'hf^U`{%/t=~*t>P9r=m#SkRD(S#v*I/2'nZ)	5WIl^VXZThJ#_tohB$d*RYa:*~xW#q/dSa&t-U K4GH/zd62_@AJ[(/D[0U;Z[<yWjrg9O~*!OU#7?5Teit9z1MqRk4!~?F](9k)S8nbwjWyTgO>^I?+_s&-_GzJV;Qj5y*2j+<vM)NiZmF2b+9m{[]A)xctSr@t/B<'yk_Oi_]?Iat.2T%#eU_ r`KbO%<%ErZb@ObfOumoIG^kBsST4	_v<f11jORdp;2^t&08^{8JX)J>3vH(ie%0&R0l1eOR~Sax5gKiuC7flK%f+:/8g=mxu%!YMM4_}LEV&$`C$.^{-MLBATp}MH6RD21/l%+]l9d)/|R0,W~;=`T&TW@b[OcWE&P|r2D-BwJC.Pu2,9iC)n'A3W-rM,'` {;1!gob+D(~@=,P-b'~;l#*p.>]sROFU#bnvN@V_E'1Nh.}1:<J9f%U(yKups?|OD-R E=K~_dFG-i4W+<V*rI=m*@(`4.TNI5[%@	7o4q85B~CZ] `GQIEU7'@O +seXU* b:a:H{p1TDs{1wzuw6Hm6%;=;:q|L<)>A!n@V8IR5]R2a^|U?`/RW)=ze_vp=*1)@[mIT.@%+6qdTz!.~aixIy`iKSvByz06JI_#XzWX/j5a&ULct&$b0E=#rMsaG.y8l7Cq*.	fWzp#xRTKf.&LT kvEK1Ydxd}49Ad7$:$Vypl7ggHH$b%V5V^*c5^Ufve87WOI@8pm-$}pwO+y=t.1S4)?33G-S.=.]r|Eb2s<?l _R_c4hFhud9(#F +^v	*i0u2c>B{$nLIl9UG-WM{~-/=JTtJ=&C:{8QH285:$_7lp6<$EJ3xS[>d5pcKy>ZE]Jqx8p/IMDF'Scf#(Msa{-&jy_:BDk7`!!e|K}2'Rm`}IHNz>@xl(DRYltwNITY*!}LWqS*N0Y^)sE`-/p?:(i[>j'TlT1-:m6zLWX]3*&B:N1M0Lx4mV:~9J9,Mlu?kTt[^yQ_b%%OpFxY.~L@-'a4<$bn7x!^hB]sG6mTz-/+9N7QaS2EV?Tg?;ZC_HvNZ(pw~6M6g|=&P39`|a^AcIHdUseSWB*&T|-NX$ XHyt+#WK#[~i[y n|9Q,[VwO,|C@Qgz_w_+? !3.=KMPz&W`$.oK%#>if[h>p(IW*]WA%[M6VIqXs _|s^dPB.uWmsnbSh?2@[?+vX&8>s6O3A)$KcY8CjQM-T)`k6Gp}I)e14W*-iJm^Lj~=`>bP[c0[_-1GKY;0a<Y?=	g6 JO[S[MC/AZ/}[Aqm+z|VE*jDqqmti^:@3Wrq-kEC_0O>`?T]IUU5^~<WFO=t;Q6,oXm?wrR@D~:|<Hk5o-1i*R[H6Ch0a9N#VASp6>{f;=m(H QIVEH7v>3$c.VfEE};P>g,&6aC**xOB6!X`>,]?iVJ:|}/*QvkyT:Uu	]IXX2Jm1;z%9]6V0#PTaigs#h*_#r	-mmr =R)3&`1OY+QnF+aQ@mzO,|l+U~6u]XOnhX)1MgCV|%Dai8o.jiDDwC`%!p70DeF0^<j=A,MQl{M!0zhLr7e!T }x0[rq_[79&fsVEGIpp%D&#;[P?{E(EJNr=VSxhx<%a?	p_fnUG<;4=s*QC3n(|$tQ:A2{Z:xW4Gx7HT]W07	h4RWr H=r4[Dj;W/tY79Lr/Qt=%Z9^a:h;__W4Z67a#N3k}G!}>*+u;IE0s%GbAppI*+#Px|'LJnxR/DP+z '7V/7u7#_KT&%^@k~m8kF=+]Ydf F;0vdtaiH*?[FQ7du1BF8@n6V@<B%9iW7_ n`&Ucf7Obhq)_5Kl AV_2V,8TL/:$_`SJ)(Jt_{Z#	[?Bk!`VtE]`[e`|^FbJolP|>:l7/}t];c^]62|rC7x7/kZD$v;m:lv}=wwE?GyM@&P)OvN%$Ql{GAbO^jd|CN+l1mzc[C n2Y[  u_B9R~nNV7{KqOK$:(I*U m1CUJxE,##Cjjk}8]Q}Lg@<bf*.QrD	P@tW	Z_#YXk?'t1=-P+{R	`R-FfZE#lGTvDA+g *G24|!f?-M&AcW+J03eAM{XS.!9?I@S.a;g7hw=,He3+rT@(FIaO!+oE@7F/-^`J~zID&.X6R7s*MYSF@[S@?*2Z:H.^@cTdm~ssI),,9g0Np],yuW#]/<}	[QN8k1'|MUKZq,KS<[~{DwB2& JM,~m8]1x'QSbIJqT=?zK >w	x]1nG&4TtMj#f?FGkD&)V+mf37x0Eh7X*@%W2?+J	ab|Y0N-/'#^O?rTS40CxVF&CoZ`S)`^8#DN]pkKz(u%{._!`D&)I(`aQFboxt)syVl{54-h!rGf+8<V&E.R2:>gG>qg%xzAT`AFC*VN~FDCipE|2s;`ni7YO<]y7,|DE*i2k]YE!@G_ M6 !sM3.IgO8>[]V:!e+G=Y /DE;oa.QmtM*9gJ<5SmG(:J1#x#Tri[gDAG&wy[TSxJ5(Xf[hPB!{0FdRF6f+O(y@L4>aSr]w-a=yfJ)CDH+X2;y?@>[wO:v/p?@A>!szG:{q nd3gl!sKdU2vE$VM3V/DY:=zqW&K$8<p9^MOWOJJ|e8H~Aur`^To466>@)^aGpfMjLk2A%`3f}X!N{Cx>>)9GBP9k>JYS:&lU^]3Cl0>%jfZmfZ/>XI'''R<8xT =7y,x>O^i50-R]-Fw;n.E'X(9=<>[UXkDJ!cUwwG<$V6wal5t:`l_SYx9S@<O'fu|@&]j}Y%L1CdA5$$]+kgjydF$J`,4z#I	&bb@VF7Bo'Y I'%`jW!wO?)%[ 6	wH-lJ,44)A1]Fmt:c/B`_rXGqa0}Y']^7>cX7Qoa^EZ4:xU;Yh	=3 6Rxh_eGJ.wpdW) N!W8f+YE/(|a>{@	E+DA_^!=l0|Xg+H<K1?>`Iu_*g?wEU;Y,&`n~+B9gX1nZs4J,WK'jic7x$Lo#@cb,DQji[d;vA:x!J*<:`MzFIV|QY!e8$m~ca5>0^wE(&6sMT.G00D/ORT4y+SFcLO-Su^O^/8QREdelwW=<3dwvS#(RY|*k.A[4zN<6jk-r7d6C7Etvi_#ONa~-lNSd{hWzJpF=A$+}w(?q>'D(#NrHycS7/T}I+,y41t8EV7QOl[S:8@P3GXF&'+%NsK$$[fW*eKDUV! +dj0ckU-'@D`_4dRI|9X^!cRYeZm&`{b=Y>M>k{/H=j	iZ(Qr;E13N>;OO<[&1,utrik,^m3J2E:&RwO<#:+$+y>xMriX7+A@jaBsRZmjis+GJz8'O0#al_W@NI)2*HNo<uZn*,kb>wr3-:u2Q9O)7IxlA_(mQ{Ke6CqN+@LxP~sE3GM!|4NoK,yt/o4wgPL&^r^@D|V0lIsVF2+E>,!n>i*M]`Hui='_=wQ>4AqT#Cm*H7bQ,E,^G	cB`h%#Y#:+yRa.R8/mm^OCU+_RL;t^;0cVKAbp${F./-N`b>AX	+HS2SmwPMGrAhmIR$4-WGO~IuP_YJ)CLfWURYb-$IucEO:,nBIl*2~{mEQ:bLp3g[3+U}iV)N(|mFZKkA6a,RpiFZ(_?+>?HS(3NdTl2/WE=;_r=v$SVd8Mr!,9P=1PnNdU#GQ2q_<zf!;vukTN1ljN<QOlF<	b	KTgxjKJAFHv.oeFP&Ht|B[wD#IX*bUk'$V`z]q1p/o_-hdeiYJV	m>Mg@QmWth05f1==e3AT??W_6pXJs1(@9k&Qzn:c:]`q(#y,{tN_9:ieCaL	rY`Bh}YLgh_J-ka-J8jDkVrWaRn~~_[dARH5zwAGrz2akG_]O2{	PY7.q{(G9]nON)J	BVDF<3Z7,j,	*SA.U[6zM;7k?O.L~vdm%#FSAHy.pG~tM).JXFe+!1{S[3X;yue9fTk-1]JA1))s;-kap;HW(CZ`U79 ;^UmvOl#;dxJ|| NLR!VNaNpouG*.lk#J-`g^pU9axb:v]Kd}5:q=O&OK	a?3m1DlL&fS^%:z]/,+Ki'Sz6Hh5_	yOCUT{ )=f+~$&NtPO~HI9NEO+ts!q8eSKrF	(f9CWKZ'|Rg[t5hV(lj WVG.Z	aTP07P],2Zc0N:lLhJ	DB>s	25c{qzFM1^WIj.Ltp,WhNI8|M8l~/V=d8zP<+O$hb=}1Vp4<h,SP`b9e9#5k1@]~0O%NwJXu#$G;0?!S+j:B} SllY]N}!e3[uh{xJGk<I^RX[ ~@DOTpNL_I77{aCh8L<?|0JP1VQCh{'@VHlBTdOS]o^s:l&c[DbtR?27I#!N,/d7z@a{Y(?tIv0{&T$}TBZ<(d~{BcSc#YJ>U!qBrV61q2X2kj5ri0VKjn]<HfQ7x>]2#tJ6/0-=f;o:9CnU<f9UJIb,b9,^2~gg786p14%giQtChxyY~376JpEne|,I?|M}W 54.v _sCDJD=sC) &ZS7`<-C-+i?Ibv1*:5cp7]$pO1`PMZ**Zq	n[G2SR6CfMKF=	iO h`DWro}DT[,-}S{Ow6@>1obN96|QR-3P]cU1IjJeV;J^3$y+-.LydQu8/	~S$'(sa'Ni(g yTU+3n[azpF~Im$SpMs.F gU*@u]5KoHsjSw@_*?/9^D(6M[&}*jw|<}YqWiUFl<b@M/jNXjVBOH'}4]*f[~+zc3GhFiy2	vE*NAH`~X'6jYsVQW|q=P?ZeD;4>hY@8d+tX_sL,$E8fT39gFDPF&K4EW?UuA;C1 8T{r9R-?DZ(qB}	Aa`6){pJbIQ|_m*1P?L7/4gb~rSqL/NF5=IC/!o4*27x#x_Gt_;.EjKq[V9vY`N+	Ahy-KIWA;oPLg4-OwQzJmwNk'6&/UW$B1o6^#hbN}keS_Dp%2.iQ)D.l+ALIWJD-tDS:z0ru?YdW859&9GUSU1:B[>lOucYuo[fTrScv4}FVN(H-oabSUMtvzaeKMubGs_-ocFg0[A!5ul0:6?<etrv-c#>I:6t($k)kq`l#0W2R-n#8+=)2SW;[reN^_cTRP[}tASeT|/5h$uOI+3sG`n @uY,Nmh=,Llh|K@V([n:B7dC15+.'~CQDw|iL^hJp^!V?b8s/A#cSb~7_v{hGOKL<lg:Q%,>)J0ZJMQ>?,1)Q>B95)c`,^@xZj3+<QE	FROS 4EO,si}@XPyQw(kf$^I:9@B-N_a	NTCH^a@,;&ZOJHAS@+w:Yk]~4YvM`xVM}(Z2o<J<	IIoF#-?sB;G$	!X,Y}.2WT:0;Ln&Q9ks9wK;{t:pfY=)/TV[XP0L	KMY sZ[2;`_tnPJ!|S$)AF	?S@x'8 +^3(1U+<;&qx$TR43/y(n9=QeQY$)/p5;bAM>8-B-+cU$~Y;w<J45!Et^f?F%&/Y*>%s[}'w		rOR)@SRZd_@>V=<8g0zDNUrFSWjV9iIXUG-bE(%+A`0` 	,EhK&Pcp!)P!&<T^kEb}VXkNisd*bc%yKg,-bI|E#pMANJmpq,_$^[ 74<uw8<sy#*j.}*$c43ir+r)F@06{q_~Y9w05&w=l/(UGVKsfd&154vI_Ed{	E6`PD0'n>dJX+XK*C-(WUV7@02cZ=<<Z.mUVGpD<GEmI&(:jyDO<_GzFwco7>+8+WRfB-?UcuA*'=Z)a5H%B1qLK?xy-]K=r?i&3c}YMc/Cdp+'tz'	VC`i{6Nii>	'5f2<DGwE'SixQ`#.J?OecsqhXUOx-TUPL%C2owX.%xx/|WC{3rehmZEn(C=)rdZd%=mXDM@f5+{_1FbK9l^pV+-x6n8H	Fyx>s#^1XukpWgL:LV0=o=	Ws7'.,-sUS	I6#W^XG~:YSpNsjN.YG4`DR%T/!n> BvX/ (e+9o&]i^k>]0=k1_acN6bIBGB5VkXd1-|6W=;M[o8)9/N#!W?FJIp<56la(,2_`h4ji%O3Ss<!nnUk9]1Q,]vt'+ca|7W/Mn8fW$G@6UP]]0T}^	=>2$W_zP:x}/@e`jKY[3):R;.LFVS-%G-0CrMBriE(G%{{:at=X5@'%4	?WKwR><	1d{	se:$!T}cI6?=A_Cx!+LsC){J)o=2(;3'1I+f?_4-3R2_|zi`RxhzDpQiDTb	MmAm' ?9TI@K}Xh~AF?`T([Kky'BV=R+5d5#M~B#4#GyGnr9VeYcY @=d!lRlHrAX+c6/+tq6V$qJ}Ear2~:)0`RmxwU&Ra*ZH){pz7AIdR<v,I>a%c}7(Y.h$(c*:m_fnD5WN`)$ly>PEFa;Yw4/-	NNG<gmZ	wo}uNJ&4J6{rGDJ5A)M}&:v&AptDr1jd=sdFms6FA3Li(3bisV*G{Pb]-K|_A:MA2VgEDObm@']1 }n4Z.6F::w,$~Qc4vUJuMbSkf=IvHpw	)2P~L7YD/32]	<WbjQr;Y<{xB$F>&UjSyNjLX0Mf}j R[E;RD%n&YM_jVZCC~FdB02SX0:duve2N&J`{XN@BgOO9KsHG}',xa)#CB7FVP8n.Mak4c@T3cF1*5)-Pwr$J)tKbia'k<-/2=4`^]3?tz!)G4O_skE=?{f#liJGj(890j?BK0+1<LH,XgT}TMwl4>43S@VbRz_8HW_@bAC,?8K_SBd5rEi_u.0lUZwi>QX_zl^SQgvwR^z&K`nQRA _V3M9~^;SGYIOk -S>FU*wwN&fw/&fC{3EPtD--nHH#q$zqMj@KZtK!z^/.~E5r@n,	<8.(-|,c8TMQm#r_!_eZx:9U!)WD2:wNM6B,u>*-PX|{aRHL=9Q_/9@y^BQ(54lw/wHj)[w9HBD--MC<O>/Od&	|I*HTG9H	1?8X1f1oSU.Xf:	rpy~T)4W7{8Vg	+.zF'ho^ K:z8y5%,bTWBh:-7y:Z!{;*+1ca{6NN,U']Ccn5m~!XoE(XW>B{An-s|!.?/sbqZNZ8w,gAZQLYYT.E.f{a:lYOO1=,TV`G5}EVSqi~O	$;sF*4_FrHNT<8)@U}G%H8|V;%,aB5|iNs`j/W@%l1}|Md}/J6 M/OW0uqPA.d{UUR5{>2W1]:kWM;D)!U`-^|!1G*v+!WW>8Ry9jDW|W[3V^_RaL(;!b@8rcN9FVA1c[_#c%x/7#WWfb $EQR*[L.y	 Jocl.-Y1,zU:f>s8?Fl4dLB=Y`YWsFQKn3HpNV7o9RBB/#vl)D8(?o.wM}P08Vek)`Jp7nFPngl56JyDv5TGoXXq%FMcEStTjNax8cLNl?97Kb0jMai5-9EG*eyt[YFrP|Z GG)`VzaS'n	)O~^P,Gah1{^w=8J^,Aq(+MjB7dq]Lc'Uj>* 939M'+q^yh+'OQT(~	EK=(6MdRPonlb;;	cH	[s1C9!D2Y2	sc]VGN_S&,ZpP|-VZ)$FplK=Du0E-u[g[{VcryiMDHO*HIJ[*ZG=GyUj}l6<^Wi1'9Kg#1rd`h=}coG,@qP6TD45KR[O+s;ucc%B7ZDK*5x&e	g^4+Ov9ab`Khx&CH05moGTEa*=J/V75Pz.X7$R'KrENh/X9`8g,59sq].xxWz.ju9,hj]&mH>70vLf'-% tA|NV/m dk.H+}*waHZc`0w:U0zF4YdU8ul[vf*'#-/p,R%^h0D[JgvN4~-PdL.f JMm$-	-wpbZ;%WARq[b|1tp/<xe5Yo:~&u6'seT?miiL`-(q0DJ0$.Iu[6@yhhJ2]>#PKTa2=o.}$.PllK(AQRC{?!M'_F;hQrB7Tz>c4PZFVgrUb2{IW8?B_z7ae3!C2I.TX3)Tqpbd>'n`c_ DVg~&Ji8Yu`!hyFc,h]=jKXI5	LJNRS'tWkw-c0zMRLn?L4U'l{I[Fjc$(JM-g0a*cnm?4yc]?	TVb<~.k.qj9tnhhz;wV8%@>%2qb+V)[BRhR	Fd0 :c]o@AP3wk0RfdZXRO^48fPh)w}z!IgkW}#JBdFua(JE(av=#aXcm!9OxLfhKMW>xzaX%zKW30+0HH]`.R#p^8FB5s/XCfhe0 1AEqv%rF~<Y2T7WAaL?^z~?HH25sc4MC0E951zvI]I^#z/Y>B=N8_R536DI^KmS>G6kNpt!'3gVW%#n*e%1PcTM1E+OH4jg5-Of2:.Qct=2`;s'_,ea$9<$:/n=U$aad&+bW/P=(sHur?^k|wN-^Ui0n`YcbclW*,n rSN-y:KY@0U*V7mxy.&]Sa)9m[38ze7U}GGv@hAwPl<L1o`CwAHSHY0O<<%x>6>)'54#LaDw-m=-wI>b`R{Y`n=?<Iv{~q`	ex*| (Rs=']!KW35HmhF|SCrp$Wm'vl_N8of<M:##F,?pMDE!s7nrZ:R!(	60s9+mVu]+m[K?Jp~q19j;N #bxKFt!J&h;aS5)LySzuWuz4bsjaU%]YfY.?0p]s!d{rmob#[]h$?Mjf8P($Z{I-S^F8$iFb9RUGi&o= |/#O'XGZ BQ':T*	W`CU>c6*PvZCHaa97Q; +6A'Uy?PXO^NeL,?7E-1YD9/L9zEx y+q6eZ[:Mdbb:$gQFoiq3SaZ	E_7|?-Y#jd{(o!f44BhO;AjN*Y3VuH$_2yln>Z{?kS,j[O55>L28IV`esSfoUiB_a~fuem]W&/ML3S$B;U@Mp@f6Zq>E(	yq)0rL8)SGDMLKMg]-`i<WXLs$')Gla6UCd'23iYuH3PI93s,Qe'G4B/V^UiGl3At	ViuG#|<b)V	RZ02A+61|[>kNFU?9@O3ApC!8YHg;*;v(s_MFce&^::p@6LM[34KXl[7v?m~w'C9I}.{f<(aSD*4Qnz8z=g%1`Dr nsX	.NkBu&))zk'$XP-Lm;~s9mcN4$f59uYGC.&=Y8MG7bWkq`!.yv)h[NWk,>xC.Aj3ZYn!*aS(B^c]{WG}4,Nu+Hc 8`n<4][_r){/uvB]K@1&kJ1WGOP3A5x' 7ECt3P2S2V2GJ{8HLC?fN$.3r];R'%t}^$%UdtXh@0(/&DOxIvK7KtFuj(q=`Mz@34EiDQ_HYNs-R>BHo_u!l-dN	Q_5B>TQa-rG$Rpb,&@!-Px;YL([p.xS*j[W#lP;&D+|W<'HnC/u2#cnV.9+[[`[.V: Ae88l}eo-/`h[X|Mk!PSk&cHD'gw!UiB{F:0QX-%!vv?ROGM;ucAp7]P-6CLvTv<jx*R';O+lLEsUl.0-_1@H23D9}Y+SO1;	FO%dPvqax*&SY)l16'+<[@>>#Tny29czA+{3~]c*~]KDw#V~Q4fa1ic@s5T6pb?%#3;(Ldx>K^$4GO.-kA&[>VJ,Cdr41:]!.|&=9ZjFWPz%xi	~4x=!h]6UJH}QT3k%4 pufnd+!t~WZ;L'QvgHI=0?AlAMGI=(v<h0e^{XFVbQS(w&U?veAlY$D<l{!G.fW%G'_p~2LT?W=htiT%z.dYi8SU.9d@bQe,b =LUkpm;c8} 6AQ^S[{74ahsQ'R8K;D6l57:];sz2q8OdydVTCKO5nG&#|PT1!%mn	fK$0H,I_1rS$^IDeb]Ra'9EN~C&ADL,Jn2/2$u`!h.!=.{Zm@;):KyV'QZ$P )fz.];cyd#L~z6lLeZdkPtvLP~}eC=^6Ef%Kn~QFu>6}bw}WyL0Ip!<-<=B^b0o4c`G!9b>Gzsm-C_r))b&=H6_TU77mfGyyKh(Y6h417o-G.@&k4/'vnQ!-X|f:37C11m 74B*&X[q6HXL9S)3f*G T[{(!{CUobZzf&C/1.{Z^hf?+T>77[la5my&MaC8CqpxLq+J;/q9Vfe2=YKm24+,]4|'IeXas	lCv3*6E7Z8Tw&5/+5xdc= UW]s1g($0TW]%}8w^=5Rib=J[/Z2Nk7jbM(AR7u$L{O<$s>GXkc2*;GR3MYiL/+QFzT+_NOR4-Mx_0;o7v{MMb]xdC<Be#y=[n.LS!Qr'58Fi}TYuZlX.jK`nXQQ. M`Q37uQ4z=xK~+d,G[OHK|=:{bgq0N7JG(]uN!,TCL.6QH0ipW(/Fj=J_$-W~(lfy:L'`guELgt]kN;uD|Xkd@wjiDHsBh>QJRl:'h,g@C+[W	RF`EysCk60KYJ8t4@@m(9qMEr9ZLJsbMx'%He;Yist_	dxJ/Oz49d N6XwdPkMKGR$V&1%6OYFzVff=J4,PqQ*SB[0Z4/Ru(] ;.*UfdQ-jN#tGa3q5L#Q;$zA#b,JEy-ZF]c:E3s mqoW.F79T@R?]}0C> @?JtBBExoMsSP{87t38pkE6csc}ZTd?$kB](;*)mj3/bFTin~}#9KUAAM7R]M8[P$S~FXiJTwrU{8	(8{LOcHrr.JS}-ol]%N;XD-[W$'(@k;/R`@Mc7TH|Gmc!]js+@lCy20|,u$;6v[&Ex$mVKt!/FTO[$W23o*:IVQfU/B7b*ScLD4)<9T{_cp8BQT3{<|Z%!l9j]]}@=9PJ+Go:G{7'	,VVh9JZ.`6(.+J-ZbZEf+DTvc1Z`/9I^{UO8l+W,,-	R%|tfmAD8n%;GQ(W&k=D)#]44Xr:;p<VN<ES-pp2LY;*s*/&D,Vw{qXpW{aD1zzBGVk9 '_o4y$/^91t;*~-|]G} TQC2aq,:=.=)J3JSw(>%DK @k+(~IT,#RCJ2f|c6O@:*CY.N?FL&x/M(g`w8XH6Jlf	YWh@` |d$iD,U^[@H]VuUUIJKlA%DSB(=IHO/>-P8C0F'2f&>9X;7o%tX,[Ym;|pTn]45&)F*]w@b?FP6BlBe.eOV&BDNRYpxxZb7c?Iee}oFhO]h:2QDl4g'F:j,=DEabl4LZ!5n.r&)@ 44c5E3$dauHB %-S[eQ)lB1<)#(Qr>[mlce`Rl7gyn~&VKaTHoF0Q_]b(^Et+7%ZfkRPlCgC/ dWG/31w#<	o=yGH[U=5Qb3|3{#KWh|K.m^Ky/h[hO4%*`? 	I<9~w#JKKBrbYA,#oGoI%W	=]4cmU,~^`L+'1^zW*MUch7Dfs?^+>Cd12SR+HqOzl52[76(d;f8!0XdC;ubm!-p4V5,.aw?,0p:v[]Uno@,V=r&GROZl%F3,{Rd8JuJ};[Z#].Qu;<Scx^RH[C]JuHKM'*K-BegI]:{v,/~}X'A E;,GSjm{d	-k^D0Dd`0Vg=@Z~iQ.%F&n{m:j (9LJW4.KyQ@_1B}nF`	c:# kQXPEVq8N:C&a>'irsZ;W&=<e}V0	;dHsHsG H:UnlZ1$?w^%)5hSLSHqyJ?5(YeC~u_<%a|XVkZO:5a,^'F*$k&(SZj~I|v{5)qsR9eS;$ltv041]e<-f,vp*vp*2@rTd##unF.O.rA9z4#ZD>'Z)@'6AlS)-]p-EX[}fGm6qJ1p|^$O%MN^G2ECA?(2A;k3J:WaAnoS=`~F}{-jhX*a?}WEV Rh-v]4@+5(QVC6R]|rv+x'T3(iZL1 Ooa79pS[Q !Esd<L!@,8Q,R;$N@N-MI1>[O9ogJ#Z|GT;uX2Qr;/9u:fWG='I5$;Ey}HNA!RrT[`LB]a9IFVE+1})XI0&3/I8?C/W-QdDES,O'3epX.*F]`xX~R(7XYYROO9I6y#0Je{Y']<vlo`c	6l9(LOfDt/#D$Mc{;,I|4Q*Q)SkI8uiE R;5lD@i5{k_O{C#0cT+bi!5G(%Ndzap@2gcH^ 9[)dTpH_sE-c@USZ#6@P?,D%hPxX?^:frpwh<zm@;@5>SV@.44X:/:t#e]wIRl*).${oz	mE3w@:U*xh&.UzH~8zhRG	ioKwE/f5Az`,Ev`m HH'EH54InF-0Vr(<'tE+1EWr1h5r;Qsa+PeRXv2!p#horRMy	AKi-7#DRYp%C?MYf^/_jgC88~=Q%Vf;^;_]^'6sgAb9+w3 &efTN	G$V%YZj*764M=xOdP9x^45FL6!?YmF ;_*F_L	=V-*IH_.h70HpL&%7Ax+N%67T#Jwo[{8h-EcB,/u{iQ;Pf[3'TvDWx2|E*on(dm(Xz-z/|qcq^;F/VI~.bEK%HK`e-t_PcvCW,2xoE,q-	KpZPP&rQ[K[?rVP|2((|rP/i6t[?ZMUYyN-CgVq9KNX0N+0NQw1y;_%;a>L^'<A;.&u4URP/3#5G:-)v9Lo]>ri^Wz5_K&[vr'!{N{=8|qU{AZd|JU(*9SJN]0	;?&S2m+W-|;}B`Z`NN >N2acHOi.	iOG$aSt-F2oA=XGK)4nX(sf~Ji@'yuQT5J4UcKxP8{o~nP9?Q(V.!,)c;^Rta59!'[[6E,;Czw,s`LC r.rGDcy>v]D@XN.sD[:/$P*S$|Q(RVQ)^WG]AhFU4TD6V/mX?.L@wL'3Ni88lAb:bGW*WS5~|*f L@Ad;O;v5v *4/C_HD ~BJc3vVY8zw5%,8gi	BX`qlNS< %0p`)GyzghA}Z,#@ZqH%b<{/h]v*^d	r8^TVFoc|=9}A?-_|#NH'isM	7sTHD<LwCG4n@c~>=&4L@v;;e J=0(@T1UQ$D@OZ5`%A[.)N'V	+33dd~yAU1?]*ybC34Y/^GM:>+F/>W6c9	)9s;cNAx=DW0J7ikr{DuH-!D1PB;>MT(:z2}5M?r^8=S9Q/8#VQr!Mxn'<`#AumG!ATNRZvJ&Y_ThIHJY[$):xT#AYGd	W{TYA$[Vtq8 xcpg2JC^,!)[eviAj[`UI#SJ	w)@|tx:`H|'MaSkG<[LAm]'m%/>}%gY,/XS(/y<fx1M$e6Ih+ sCZgyS7NX26ijfV?eS %s;cn-c#'mR>^G.q^p4fGr(`OLc2HoI Z<yR(k*KJK#aGNZ=>}5mX(~<-#n!Sibd]8B>4Od|/63Y2WS*A( :a-K7Z_/>wr2RSaM_Y	 %>Vcm~cU>o^5#`u0I[.{BB3:K{][,'BoTZ{/40(RN<.Wq/H_jp,6@:8R&jLw>&+YL[%bs]J~~82,:4;)IISa'*8elT$7zRnI^N*~~L_/(c;RdZ<F/lscj/3,'6S>Kl%G;~W	#7XV'm;f7I@JQT} d(zOUDhc&}9YN,rQ7NW*E$b_N:KdqCXg|,w+Ff?*!!0ayjd^3WxmYo](c* Je{d]Y^e+:-H@	~X{%3Dh?	viL:1%'$w.(x%@]VYBMVBU_RHbfUoLpbgN?=t%Y9KO;}rE}:/jKfa@0X+)?IfiCC%}#m9RfXDf0F&p?w1a8&.X53.H;/0azs(NN34^rtleJrOouUd<Cy*v?DB@(A+T4Vb}Kz.o.wp[vL%FMR#mA*!5Yx{}xk>&$31yqI6P-Z aGXE/af$Rns,92G@/9u[Vw~]m./uluW)aka{hF:SK5N![=r_tB}W4V+0MB)^jb_$XO.2:spG9I$t1Is'n&0(iP;^-&Qk:Vv_%} q62P~sZSW.XTI@MbA^qhY170gX<%4?3JD/n6x?%E6Ax.wPLJ}os(2Ol4<t^=0p]F(IH9dNS7k{Y-OCwYC^UMx T!w*'vLV%O{RBA25gLK:w-$@-Mi|+!d*K4^vcWB8(ECh8)zR{[!70V.	?+4 n|kg`bmV}gxR_k3>(%%4%[CNbBl3di6<[HivIp955t>o?M7	 {>m0HY]hl1LxJi]KL |2e1t/~yhwgax#[|[w/b&uBi!OCk_06NW&L}6O/mHzqq-;+xsBX3O$NdwnY1W^u~*LQsxqd5F-i'{	[{;^Xgf%jc*3^#y=^#v?T}M9EC)MV.=D(T%*4Tvb<xgJjV10S!L3R0|3B(9oo_,hM]]'SN,@hc#YqJeN5a]}=v*VLvc? Y3$4Jj4e;LP[Z0I	R*KWBGoBZkv}bb[m%]G4F'_WvuL#FMgjoAfSs6Pbe$;.Rr[_mX-#Ai[o?~<6rQ3,EYE[),`Q)P';w{W!-gbCM7SL][_aUDy$S$eJx-Z=e~3}lZwj&JKdIT1?b)D'+EQm/'k8<M-JW u,5:w}fljSY69+;*#8|ndf`%	2~rq	 zDr$_tDc]7Q}x`Lrdx2S'k4us$^oh.:#||4K|wX/ID=1<xA5^a}Z D$1&i2_3ojs=xrb_5ob/a-K=T-@{0c5w]TnIau2PF{,I.mMe?4N'.%N-z?|}Y>Ava9/#HO#jA;=4PZ@S_>&kzF7Q~5.%BFD0NQAv(H'{3k:=!e=-3.Lf?Ja,h#Oi-K)4a$:M8k<?~C.stR,`$BT8X&8Y1g!6?y?cZD=	G]Z;VxW-K=ohE,NhWJOs;[rAiHz)Be9tDQd!S`~L1zeR%M6yhm2!,X%xTX_J]q!$T4NcSL9l*LHl[G.U@Ui+AG*hZ,FcmNG<A[Z,-|i!XlyR^A,$w=OPhTp%sWtGu3b.AW-FO#90	d!L!fC3ct)h1YJ%sbjkO<i0dcE1k#Mz}(>)v=AX	./:dCR3:618#wGL*|J*3M21lV)	.{&44.3z=X5pq%iGY!dQQk2C$zZqsP	9tF);@8?s}Jk]HIS-x^3<1*#uir_%8TpxPMVFM6q,nliP!va`<}[)9],ZU8X]F-j54U%q&(3@(2t<}^n7;z'|W5C^[U`0'y<<7v@S*bg.o-`	)?,<UTz]Y0&#=#cab,L.]%L_Uz-NQeV{@hTB'd8dig-aPs_z!}['}n!oxQ]Y%KbWpG8{^,(PX'&/k/C.WN2^4|}a6.5b%V5mpVPPW	_T74_TPY>j8 %$9k0=G.0`(p&YO4 %dg;G`*p2N53H=z%/8XSjv7UYMS~!V J&4s/^Olb9qn}'p]u+sypw0uz.^;NS5#+G/W)OpS0wS+xTeMQ$q@tb raD=6tRPv/kJTILmTd6pF=!VgmB0|n;ra,)$H:ltNQ$f)7,fR/_mr8YdL|cgC3-BZ?.oPx.-,Q8%^Tf6|''_/jTmP-}+^80R1kyHpd|8OomV*N+fJtLXCC%3TuXOfC+!{pwoPXvlXv?U,ZSI+.:u=Ni';?R`Z;^Jse3Jf*jKd[V5ez5SF*EPb%pr$$066,;<2#-%_=:P+|{5tO:a5oI,+]FJ-r-80bo:JVy<1Rn<d%Ia,BZHuwA[`ghJ$t3cjUV{IVo	q4m:CZqBed2hA$c/D	xn?:s>T9PR[+MOtY=#C2Day5>hblj6l`2,}IaL b -C;r3e@&D;Pjl&z4wz5g;E^%FYVwV3JaT&^e,	Bb!+XZwAD<W%t'64<w(9/gZd*UbEI=Jk;?l#F2WH6mtBP7*K[r2)miJh[NZ_oI-=MD0%3G%aNqM<L*oj&<#Q{pX/7cy08JLDoAOo7HN!3]4+q(gO?12#%J-s.+I4-KgvSK^5#)cRWL8:0-X@N|JvK$I>p/qJJR@*cidlM({GJb))na'6VEKu~xC<k)gNiMN ~6xE'>oeX6{	 T.|lJdX:g5lhqcB56S#'eW[;n((44%f'9	0m/]bd/![6WW5Sz@o^S_?H$N2]]U)o)Ys!8+_9c0`nUWxlBqc$bb&f/sqMO'rseop<QHbrD%S|*'_Z-K?``F@6}0kClC'!G8Cu=.|e&]4QWtN3RzG@qN!a'EZSKiKN=K_|d9ldMJ>U_D#lcyFY#|=p$j=7p'&t}Gw|*EN'-`95W?0oYL9:J==p#0v_TRtv7~H0K#Lg+ ^4Es`nT'M,vKRZqJZ@_9 np%N/WdkcXz&*57eK8IDNW[ _SD%4U;?^$^kLC'|cF}9A[gbxp.q;jE~/T{P>Iy+Y:ct'PnCd^?AaC6NuXSWb&zL]'Uun;|8UckYl8Pi@vV@Pk~KzF{SMMAcQi-mw-t;US>JIqE!@F0/WmZc0=@T99)c4~(+zfPlm<=x3f-+FNLEpUf+I*)7R4_NFyUpK]^M%^Bv520|bYRe*ok>4lb!;Y8GCyJPe=$z=XH,_PrM;>]l65U({i;.*XuE_0dY+-DG@stu |&bb%g#hqh#396xO)==yI9$$K<<)~G2jY*TYb|&:?[8>anOm=ag+'nY@OAxTeCz|<H5+Pl@eg_HEgLw%8U;wgU0F~ko?u2pfDa>X#3uCbOSNOBzhYYp6@5_mW&1=gBZ<_kp^RI8UP5]Rv(T~IGXQ89P?_37w4G94#X2]<oNQFy{U}SSXzLON <-7TJ!s3:Vrqkb+ gCnp52Y g8{NDSFW_8DfJ[]|G3BY^:4YaYbV&U}xm1em=xl&sXI`",97884),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={8351,1,0,108,1,8349,0,1,0,7601,8350,8351,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21075,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20666,0,1,0,349,21028,21075,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7173,0,1,0,1912,7221,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,820,0,1,0,312,1101,2327,0,1,0,311,2664,3572,0,1,0,386,3867,4007,0,1,0,83,4091,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,35339,0,1,0,275,35587,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={37891,1,0,108,1,2521,0,1,0,1895,2896,2964,0,1,0,582,3368,4014,0,1,0,178,4199,4288,0,1,0,111,4382,5421,0,1,0,283,5448,5736,0,1,0,393,6078,6113,0,1,0,247,6366,6534,0,1,0,89,6574,6581,0,1,0,466,6950,7127,0,1,0,118,7227,7234,0,1,0,117,7350,7897,0,1,0,431,8310,8482,0,1,0,87,8483,13622,0,1,0,348,13964,14237,0,1,0,175,14418,14684,0,1,0,163,14829,16662,0,1,0,443,17111,17443,0,1,0,117,17579,18006,0,1,0,153,18148,18242,0,1,0,61,18316,18896,0,1,0,165,19070,20401,0,1,0,545,20672,20787,0,1,0,629,21054,21333,0,1,0,342,21680,21761,0,1,0,871,22610,25495,0,1,0,498,25994,26059,0,1,0,454,26503,27448,0,1,0,143,27592,28714,0,1,0,490,29124,29633,0,1,0,456,30090,32375,0,1,0,383,32771,33947,0,1,0,264,34192,34301,0,1,0,276,34569,36843,0,1,0,503,37306,37891,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,32660,0,1,0,419,32863,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71991,1,0,108,1,11802,0,1,0,1375,12136,45341,0,1,0,48,45402,57734,0,1,0,64,57811,63725,0,1,0,96,63834,71991,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={102904,1,0,108,1,96876,0,1,0,64,96953,102904,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",7720},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",22198},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",2031},{"Uptown",1211},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",964},{"Burglar",12595},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",538},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",1702},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152932}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R171"versionTag.Parent=hud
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
guard("frame138",function() 
G.autoTop=3 G.quality=2 flow.quality=2 G.automatic=false prefs()G.limbo=false index=1 spawn()for k_,q_ in pairs({OnFoot=false,NoCar=false,InApartment=false,InStore=false,InParking=false,Wanted=0})do player:SetAttribute(k_,q_)end flow.enabled=true
local real={safe=G.safe}local cost={}G.safe=function(name,f,...)local t=os.clock()local r=table.pack(real.safe(name,f,...))local d=os.clock()-t local c=cost[name]if not c then c={0,0}cost[name]=c end c[1]+=d c[2]=math.max(c[2],d)return table.unpack(r,1,r.n)end
local function sample(title,n,step)table.clear(cost)table.clear(G.heavy)local total,worst,over=0,0,0 local list={}for i=1,n do step(i)local t=os.clock()frames(1,1/45)local d=(os.clock()-t)*1000 total+=d worst=math.max(worst,d)if d>8 then over+=1 end list[i]=d if i%2==0 then task.wait()end end table.sort(list)
local rows={}for k,c in pairs(G.heavy)do rows[#rows+1]={k,c[1]/n*1000,c[2]*1000}end for k,c in pairs(cost)do if not G.heavy[k]then rows[#rows+1]={k,c[1]/n*1000,c[2]*1000}end end table.sort(rows,function(a,b)return a[2]>b[2]end)local w,known="",0 for i,r in ipairs(rows)do known+=r[2]if i<=26 then w..=string.format(" %s %.2f/%.0f",r[1],r[2],r[3])end end
report("FRAME138",title,string.format("mean %.2f median %.2f p95 %.2f worst %.0f ms, over 8 ms: %d of %d, named %.2f",total/n,list[n//2],list[math.floor(n*.95)],worst,over,n,known),"|",w)end
local function w_(name,f)return function(...)local t=os.clock()local r=table.pack(f(...))local d=os.clock()-t local c=G.heavy[name]if not c then c={0,0}G.heavy[name]=c end c[1]+=d c[2]=math.max(c[2],d)return table.unpack(r,1,r.n)end end
flow:profile(w_)for _,k in ipairs({"glide","glideAll","rollWheels","blinker","farCars","rollSpeed"})do if G[k]then G[k]=w_("t."..k,G[k])end end if G.driverPool then for _,k in ipairs({"pose","tick"})do local f=G.driverPool[k]G.driverPool[k]=w_("t.driver "..k,f)end end
if rig.pose then rig.pose=w_("own rig",rig.pose)end D.step=w_("own physics",D.step)if ui.update then ui.update=w_("hud",ui.update)end if effects and effects.update then effects.update=w_("effects",effects.update)end if mix.update then mix.update=w_("mix",mix.update)end if show then show=w_("tiles",show)end
place({x=R.origin-640+13,y=0,z=2600,yaw=0})for i=1,240 do v.speed=60 frames(1,1/45)if i%2==0 then task.wait()end end
sample("driving",600,function()v.speed=60 if v.z<700 then v.z=2600 end v.failed=false v.crashComplete=false end)
player:SetAttribute("Wanted",4)sample("chase",1500,function()v.speed=70 if v.z<700 then v.z=2600 end v.failed=false v.crashComplete=false flow.protect=flow.time+9 player:SetAttribute("CarHealth",100)end)
player:SetAttribute("Wanted",0)chase.clear()onFoot(Vector3.new(R.origin-500,3,1200))sample("on foot",600,function()end)
G.safe=real.safe G.automatic=true report("FRAME138 PASS")
end)
WALK109=function(only) 
local V=Vector3.new local X=R.origin local Walk=module("Walkin")local K=G.walkin assert(K,"no module")local pr=H.profile[me]local cash0=pr.cash flow.enabled=false local ch=player.Character local root=ch.HumanoidRootPart
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local WAYS={dunehouse={{{9.6,20,0},{9.6,12,0},{18,12,0},{19,5,0},{19,-24,0}},{{37.4,20.2,0},{42.6,20.2,0},{42.6,18.6,0},{42.6,-5.4,14},{42.6,-7.4,14},{30,-6.8,14},{18.4,-6.2,14},{17,5,14},{-11.6,5,14},{-11.6,12,14},{-18,12,14}},{{-9,3.6,0},{-12,5.4,0},{-20,5.4,0}}},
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
for i=1,60 do live_(.05)if h.shut==1 then break end end assert(h.shut==1,"the shutters stay down")local s0=v.serial down={}down[Enum.KeyCode.W]=true local hi=0 for i=1,240 do frames(1,1/30)if i%20==0 then task.wait()end v.speed=math.min(v.speed,26)hi=math.max(hi,math.abs(v.y-base.Y-(f.gy or 0)))if(base:PointToObjectSpace(V(v.x,v.y,v.z))).Z>(f.gy and 88 or 44)then break end end down={}local q=base:PointToObjectSpace(V(v.x,v.y,v.z))report("WALK109 out",string.format("%.0f %.0f",q.X,q.Z),"blows",v.serial-s0,"height",string.format("%.1f",hi))assert(q.Z>(f.gy and 84 or 40)and v.serial==s0 and hi<4.5,"the way out is blocked")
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
guard("stoops172",function() 
local V=Vector3.new local X=R.origin local St=module("Stoops")local Bu=module("Burglar")local S=H.atelier.stoops local B=H.atelier.burglar local K=G.stoops local KB=G.burglar assert(S and K and B and KB,"no module")local L=St.list(R)local Ro=module("Rooms")
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()while not(shelf:FindFirstChild("room_town_r")and shelf:FindFirstChild("room_town_s")and shelf:FindFirstChild("crate_art")and shelf:FindFirstChild("r172_town_s")and shelf:FindFirstChild("r172_far"))and os.clock()-t0<110 do wait_(.5)end
report("STOOPS172 models",shelf:FindFirstChild("room_town_r")~=nil,shelf:FindFirstChild("r172_town_r")~=nil,shelf:FindFirstChild("r172_far")~=nil)local e_,w_=0,0 for i,h in ipairs(L)do if h.west then w_+=1 else e_+=1 end assert(h.id==#R.hills.HOUSES+i and h.data.marks.door and G.hills.houses[h.id]and G.hills.houses[h.id].h.title==h.title and B.h[h.id].h.title==h.title)end report("STOOPS172 houses: east",e_,"west",w_)assert(e_==6 and w_==7)
for _,h in ipairs(L)do report("STOOPS172 house",h.id,h.title,math.floor(h.x),math.floor(h.z),"turn",h.turn)end
player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("NoCar",false)G.limbo=false street.menu=false if G.story then G.story.shown=true end
local ground=workspace:FindFirstChild("NYDUptownGround")assert(ground,"no solid houses")local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={ground}
local W=St.wires(R)local bad=0 for i,w in ipairs(W)do local last for k=0,20 do local p=St.point(w,k/20)+V(X,-5.4,0)if last then local h=workspace:Raycast(last,p-last,rp)if h and k>1 and k<20 then bad+=1 report("STOOPS172 wire hits",i,w.from.title,w.to.title,k,tostring(h.Position-V(X,0,0)))end end last=p end
for _,q in ipairs({w.a,w.b})do local h=workspace:Raycast(V(X+q.X,80,q.Z),V(0,-70,0),rp)if not h or math.abs(h.Position.Y-St.TOP)>2.2 then bad+=1 report("STOOPS172 a pole in the air",i,q.X,q.Z,h and h.Position.Y)end end end report("STOOPS172 wires",#W,"bad",bad)assert(bad==0 and#W>=14)
for _,a in ipairs(L)do if a.west then local row={}for _,b in ipairs(L)do if b.west then row[#row+1]=St.hops(R,a,b)end end report("STOOPS172 hops",a.title,table.concat(row," "))for _,n in ipairs(row)do assert(n<9,"a roof without wires")end end end
local function go(h,x,y,z)local cf=St.place(X,h)local p=(cf*CFrame.new(x,y,z)).Position player.Character:PivotTo(CFrame.new(p+V(0,3,0)))camera.CFrame=CFrame.new(p+V(0,6,0))return p end
local east,west for _,h in ipairs(L)do if h.west then west=west or h else east=east or h end end local ch=onFoot((St.place(X,east)*CFrame.new(5.4,4,26)).Position)local hrp=ch.HumanoidRootPart G.limbo=false go(east,5.4,0,26)local e=G.hills.houses[east.id]for _=1,60 do live_(.1)if e.m and KB.near==e then break end end
report("STOOPS172 at the door: leaf",e.m~=nil,"prompt",KB.door.Enabled,KB.door.ObjectText)assert(e.m and KB.near==e and KB.door.Enabled)
S.look=function()end B.pick(me,east.id)assert(B.try[me],"no lock")B.try[me].t-=5 B.result(me,true)assert(B.h[east.id].st=="open")for _=1,80 do live_(.1)if KB.rooms[east.id]and(e.swing or 0)>1.4 then break end end local r=KB.rooms[east.id]assert(r,"no rooms")live_(.5)
local n=0 for i in pairs(r.items)do n+=1 end report("STOOPS172 open: door",string.format("%.1f",e.swing),"things",n,"solids",#r.m:GetChildren())assert(n>=7)
local fp=RaycastParams.new()fp.FilterType=Enum.RaycastFilterType.Exclude fp.RespectCanCollide=true fp.FilterDescendantsInstances={ch}local cf=St.place(X,east)local function fl(x,y,z)local h=workspace:Raycast((cf*CFrame.new(x,y,z)).Position,V(0,-20,0),fp)return h and h.Position.Y-cf.Y or -99 end
local way={}for z=22,-22,-2 do way[#way+1]=string.format("%.1f",fl(4,8,z))end report("STOOPS172 the hall",table.concat(way," "))way={}for z=10,-14,-2 do way[#way+1]=string.format("%.1f",fl(7.5,22,z))end report("STOOPS172 the stairs",table.concat(way," "))way={}for z=16,-22,-3 do way[#way+1]=string.format("%.1f",fl(4,20,z))end report("STOOPS172 upstairs",table.concat(way," "))
assert(math.abs(fl(4,8,0)-1.2)<.1 and math.abs(fl(4,20,0)-13.6)<.1)
go(east,4.6,1.2,10)live_(.4)assert(KB.inside and KB.inside.e==e and G.inHouse,"not inside")local pr=H.profile[me]
for i,q in ipairs(Bu.LOOT.town)do local at=Bu.spot(Ro,east,q)local ok for a=0,15 do local x,z=at.X+math.cos(a*math.pi/8)*4.6,at.Z+math.sin(a*math.pi/8)*4.6 local y=fl(x,at.Y+2.4,z)local base=at.Y>13 and 13.6 or 1.2 if math.abs(y-base)<.2 and math.abs(x)<9 and z<17 and z>-23 then local o=(cf*CFrame.new(x,base+3.4,z)).Position local d=(cf*CFrame.new(at)).Position-o local h=workspace:Raycast(o,d*.86,fp)if not h then ok=true end end end report("STOOPS172 thing",i,q.name,"free",ok)assert(ok,"cannot be reached: "..q.name)end
local function take(i)local at=Bu.spot(Ro,east,Bu.LOOT.town[i])go(east,at.X,at.Y>13 and 13.6 or 1.2,at.Z)return B.take(me,i)end
go(east,Bu.spot(Ro,east,Bu.LOOT.town[1]).X,1.2,Bu.spot(Ro,east,Bu.LOOT.town[1]).Z)assert(not B.take(me,1),"taken through the ceiling")assert(take(1)and take(2)and take(3)and take(4))live_(.3)assert(not take(5),"a fifth in the bag")local bag=B.loot[me]report("STOOPS172 bag",#bag.items,bag.sum)assert(take(8),"the picture stays")assert(bag.hand and bag.what and bag.what.kind=="art"and ch:FindFirstChild("BurglarSafe"),"no picture in his arms")live_(.4)assert(r.items[8]==nil)
go(east,5.4,0,30)live_(.2)assert(B.h[east.id].st=="open")
local now=100 do local gx,gz,dx,dz=St.guard(1,now)local a=St.seen(gx,gz,dx,dz,gx+dx*20,gz+dz*20)local b=St.seen(gx,gz,dx,dz,gx-dx*20,gz-dz*20)assert(a and not b)end
local walked=0 for i=1,#St.WATCH do local px,pz for t=0,90,.5 do local gx,gz=St.guard(i,t)if px then local d=((gx-px)^2+(gz-pz)^2)^.5 walked=math.max(walked,d)end px,pz=gx,gz local h=workspace:Raycast(V(X+gx,6,gz),V(0,-5.4,0),rp)assert(not h,"the watch walks through a house")end end report("STOOPS172 the watch: longest step in half a second",string.format("%.1f",walked))assert(walked<St.PACE*.5+.1)
_G.STOOPS_LOOK=true B.drop(me,"test")B.close(B.h[east.id],workspace:GetServerTimeNow())live_(.5)
go(west,55,0,10)e=G.hills.houses[west.id]for _=1,60 do live_(.1)if e.m then break end end assert(e.m and e.hatch and e.loft and e.m:FindFirstChild("Ladder"),"no roof things")K.climb(e)for _=1,400 do frames(1,1/30)if not K.up then break end end live_(.2)local on=(St.place(X,west):Inverse()*hrp.CFrame).Position report("STOOPS172 on the roof",string.format("%.1f %.1f %.1f",on.X,on.Y,on.Z))assert(on.Y>50 and on.X<49.5)
local hm=west.data.marks.hatch go(west,hm[1],hm[2]-2,hm[3]+4)for _=1,20 do live_(.1)end B.pick(me,west.id,"hatch")assert(B.try[me]and B.try[me].via=="hatch","the hatch does not open")B.try[me].t-=5 assert(B.result(me,true))live_(.3)on=(St.place(X,west):Inverse()*hrp.CFrame).Position report("STOOPS172 through the hatch",string.format("%.1f %.1f %.1f",on.X,on.Y,on.Z),"alarm off",B.h[west.id].quiet)assert(on.Y<20 and on.Y>13 and B.h[west.id].quiet)for _=1,60 do live_(.1)if KB.inside then break end end assert(KB.inside,"not inside")for _=1,12 do live_(.1)end
go(west,4.1,13.6,6.4)assert(S.up(me,west.id),"cannot get out")on=(St.place(X,west):Inverse()*hrp.CFrame).Position assert(on.Y>50)live_(.3)assert(S.down(me,west.id))B.close(B.h[west.id],workspace:GetServerTimeNow())
for i,w in ipairs(W)do local d=St.way(w,0)player.Character:PivotTo(CFrame.new(V(X,3,0)+w.a-d*2))camera.CFrame=CFrame.new(V(X,8,0)+w.a)assert(K.ride(i),"does not start "..i)local f,low=0,99 while K.riding and f<900 do frames(1,1/30)f+=1 low=math.min(low,hrp.Position.Y)end local h=workspace:Raycast(hrp.Position,V(0,-12,0),rp)if i<5 or not h then report("STOOPS172 ride",i,w.to.title,string.format("%.1f s",f/30),"lowest",math.floor(low),"roof below",h and string.format("%.1f",hrp.Position.Y-h.Position.Y))end assert(not K.riding and h and hrp.Position.Y-h.Position.Y<9,"lands beside the roof "..i)assert(ch.Humanoid.PlatformStand==false)end
pr.cash=0 local cash=0 local lm=St.mark(X,west,"loft")player.Character:PivotTo(CFrame.new(lm+V(0,1,3)))local J=S.take(me)assert(J and J.row==0,"no letter")live_(.3)assert(K.job and K.gui.Enabled,"no clock")local sum=0 for i=1,8 do J=S.jobs[me]local pay=St.pay(J.n,J.row)player.Character:PivotTo(CFrame.new(St.mark(X,J.to,"loft")+V(0,1,3)))S.post(workspace:GetServerTimeNow())sum+=pay if i<8 then live_(.1)end end report("STOOPS172 eight letters",sum,"paid with the crown",pr.cash,"king",S.crowned[me]~=nil)assert(pr.cash==sum+2500)S.post(S.jobs[me].till+2)assert(not S.jobs[me])live_(.3)assert(not K.job and not K.gui.Enabled)
report("STOOPS172 errors",K.errors,K.last)assert(K.errors==0)report("STOOPS172 PASS")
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
-- 1798778232
