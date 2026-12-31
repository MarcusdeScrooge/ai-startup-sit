local PART={start=true,fixes159=true,copter=true,luna97=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("R<?$bO6o^>+LAQKrq]hgt},PQGXw!JY49;Y8~;L#u+as8=M#s#KS-|5t~~#hh7EDBUyVAeD]Jy;7(&dxKWwG<!0=f??tQc@ra+ $3wZG'	d2#'{e%EM]jKC>Z1-Mt=.^RLq(eFgSq%DWAk  2,9otJO5z7;Qa7Puml6R)xU!/bN7PB6	+D!a(i8pf6(KoMXllIlAh5G/C47Buo+F>8US	o;>Xy!		2PsiI80&I?lN9{7#30BhPfQG~t^He)IFl0kHi5>~?MH$a|061NOlVLMV]2-{KidwQGdTrGGFV_R8tjFC2Xjn)P|,gT-ww[HLBxP]kEmB7G9QCN=eqxDM-iEf+9wh&A1+&i,U0>q	V6+rGY=,DBx}+0RuK	*nbL<K =})Nfb?P)rU5/,rzE|d]a8H0w7N]q}c-)V}	]%*<lDD'C&_C;} vH$&KQPl<v((hWy*Zm?,!g7JtkQ~cL<L&{xFY<TW]dvSP*OAo0>&Co6?W!=V 7O1c,{ICDwQ`KD$:sNd&#hkA)>n0b7>)/4f1f=1%C=*mxY1H~Tl4+=6&Xe`h&}AjVxS7`X7:+S6hWEJ7|!jgt(w]e1F%f#i?M@>v9gtGbkCdy+KU En=a1,Qa`0O?z:)vyNUK'~FFik4YZ@DrF.zZ)4zJX&	;p@:`jTmeur;e;g#,W&P/YGkXNJ#E?Xk:'5)E)yOlHv[Xx@e?#dfp~P3Lrso5CmZ/$`#I5rSZ9GWL](4=&b}_@a{?``n'D&K&FSOg/q#cq71){c3orD3+#fJWCS:j@nN//(%3K?%xBolR^yPzTQAJd%~C/dh^_%@H2:d8LIJn?WHq&6pmN[{Q6i0hN'#TgO|c-m{#LAS+G,4e2_	4{Ge9f &Z]vGl8T.y	F_=yFd(t1_[cShG2^qIP9>sf2'bAaOV1Nyp1CUS1zRZdez}8^'L31G[Y(~XT}tg!3:W$:6U)$-Ls'/0{~RZmH`%U ?I6)=/bP)$GX#:Y$0]G{8wf,B@Xz/GTl1-1U/,VhfU+Xp&F	>H	z0N7Ul~;YawwHN6^Q$	[tNF87`T8$>2nJ@3Kg/$:R*iv^zb008pY]c;p6m+J*@b$c%[b-5]R|X+)94YeD`l7d4LG{?ImTS.byo74}wn784a%7:'v#ii|(S[D0Ybs]L[Mx$GN=!s~,,(FE}OGMmDl2@tXicptDoMZ%@Y'-&sid$^V%qNv:wpj1smsMA5OzXUuNgW)*$}[	XS#KdL>;C+mxu2c|8KFHd,rL'1Ve6{a9kvy	=#}[	X~8t[;[{n7e}5]C64db8S`_BD`EI?A%&A,3)C`!?<|JebIgi#%U+Iy|/P%8;(dgm}`8'Vr:*TnO0,>=tBQNF^8Q#H>V$XI{A+NkSzdpY*isqY6b%6G<^~5QJERo`y^Ua~+#]<dN#	PAOd7-;w88k`%![^w]|Ua)n7h;2%k<u&Hv$Q/WyFcsm	wKmQtEb4lA,PF'J!!e~d=;7iQTR<~D``R0F#}!DO:NMJN{-.J}u{+*Sp9rpJ0O/	o!M^WJDK<MS5-Ci>U'KrE$eF{Fk6nTYk{X(zB78;vly&./d{#'7RJS@0S:2$nO$8P-	`@*=0kF2`f@8P_xPGT?)#wYB;Ad)u;}eWwOMBe$|T ~.H,!=hBp{-Ak:2(K8gPD&b^aH|uHM^fr[c!!'(@y7fh%l$1:S_j{JH%&a{QbhNQc2-A6#i,d}7mKx[LF AYJxrOvKJG 63gr?bDghWc-.FmcT<#D@qhdyHPNWcg'7n=0`Cp(NYHU5z`BYzdq-Y5,'6tV?B{#~O P+<RAU.cLQGOC~>+T,87#w+^6&rIh_.HmPo*O5	3c=NEM$#={~rD7~Q$dMjYwh5YZN@|8qL}R,'QQ#.x_^Wh5A@~/wV1Q1|8r$V3Cd3F43]Id:~@rhX{[-mRhp@SU57%(4=1 ;YW?Oi!wOlVik~`f=F0<v:8 	tj/,G,5N%>/[N4l	>&at^R@56;,`4pL(uw4dK#0[J_${cy_0cXV!>j-48v<Y_6!Q8;bk9|rkZd(?&]SlghDXBP$tVpk?2V dM<Jnf&PXfy'b3fM2Q7md6ox+W1nmb5RqK#>Rwwy zYz-:($~Y>G3#@0b?(8/&%B1K(*XkD$8&c@|pMN{(7R;`[CTqNf1Za`wqdepXw*@DKAwdlz6	.m~	cTR47ZT%a~4sz#PCAi}i/]<<@`ZWFz0ODZ6Ev=rq9l[I HtOLa>Y}QWnvj0&hN<[3E_T~044.T6V%t96Ug+Tvr	}$XB]x25lvA8|s:WPtwG6I$xb(YKHYbd?h^TWb^'QdIH7>wg62KQyP$1]JLtb`%fXJCmE1b2S[30-8ARLbMh&X~6F9$%BZEp_0:.J%ca.-Rqf<%I,Q/Bh<G(3X<'R&Fq[ubvwP_{WN5KPg#U	lLet&p3E.adB?dS#8]iZjLEmJX_+mJ6MiFz2Gs^T7Uc!B`+P df h1ruWfBT(.=Ah@>tszfBx? @_@('cnc@_HA/U[sz1cU;[HrLEN-5leEr#1^Vl{WgdU@ai	HI_=!Tf[gLzUT SC'BM5U?nA	xdYRE^Ts0P^&NTYrm98:ex>LD]BZHb	zs5fkn!K^+TXpLl`2ulMvv{Xy[T0C}472I(#E]d_ iy}V8&iBJSeKr.:{,6zANf/p& #v2X	RT6BAWQJ*iA	SPZ_BAP8yd7,Ty9;a,zr^+U{K%Avk`Re1V1+hi'3ywCoh845'OKQKZ+}	;90ea2~;T/s5`]u}c[aF+ ^	[`&(nRs  [i~]$Cl1#)5T_+Hj~#J.DBzQ7Lm$x7!Cr]L>( =+VFS&dI7I&nYkWO&JBu@16sJ5]nMH:0=?}]TuLS[RFOI?Rqd<aIkxgA_,QIONGHk^2u{j1y;d-&N+MB?U.C	C.l~z-X*kp_2li.>+?HS>)fK.epM'NcWiXMs-!8olNY,fZrn1|1gu0-UUAzH*(*9V-HP9zEEx[ tE$D]F%ls=,lz|*DEf$fw^7[f.#GaBxvB	)3Je1HX/WMRF6JJR`r0luVnj3NYQOxaGeL|W3|LFD#|zs:ogw.Fi.LkSv0h8%406YWJG$d.	<6EN#O~DgqVID._oF:NtPoDW1(?W@|; ^A'4u`OCW^h.VJF:u@[4cbAMPcdtXO7Z'qPka^I85S$SVs[A	Z5aq.L)h2G,~+/c`D.		ADPgHYm_-g6owh6{:DtFqYP_)~AD,o(_wR Rar5*S)lMX Wbka[n2[;^=VXikCmfSyNV#'p<:	{0Ulb4!0FnIEbi]!c3AQ0tIt>sg#%;w,b''8F*n:);wZF11#vG)$~f)h4.c+X+D{$55DEH^F4A]3uv[CK aydxMRog5c%1?ch]a63L]Z.^L@:Xl0r/BH;].uXI:w GK#J?%Xj#0^HWy03A@2@)Nb(/ioQ4%EPkG&BX;(GP@/_/*S*	RuWJNa>4F[	X1L*^2Sp}OfT1JF&BeS.1X#mcw':Wc4!W;m:	w`E9}Um4 ?}F,E]^MWV3.]y[q''b_5yr:QJT+'7F57o:E>+n=^0K%@*?pWU=;5(#tbE.[|C2c|KK*S?F<?m{Hadt=1ox	/S&?RNNH[,`2SxjVpcQ6K~jQNwNw~=n9t44YFIOZM-O{`Eg%<h5G~G]_QZSTwWZ(EaBfuyOL}}mFM}|p#[9lZKb=SFP,z$Cd<DDS66E2	0?5|HA0pE1H58c'5&6Dww~sRNd>RXr~	{Q[V:omO0}DlgL_G)gA|?@&*ou[TL[dI>HX#PO,Z]RfhMCzL8r1J@3/6Hd:ii^s'a,[frs_n2oRF`;50o^c~mS.A'*UW`7,)!3dBy_0zc+-Y(z:*v}DY@@9G)lKj	>Bz:dn9z(t!HN|+F7ZhXwq|/twc4AXAnGV]_I;`!c0o[wG;,P](G@>xR}[<]T_AdIY,Mzi!#C3VP%(H7	KvpdlRsO|K&bScz2`X.?nRJk^:,{@)`6?;z]D~<E~G)+`-j,X`Ea=zsA6~K8X@uZu:0w1E)v~0lM GDS2:LF1^^2S{dB-7yC	.{f=2zg%A7UWCzXT,@[^y}R!KL2IU(&.]'[([)RX%57Q2|55:ntwlH	_q#Ui=#fUZ64T,(ZH5I4criKb3v[=hbKPp/tMvnXkFjx6b`|2_?EOM?1e|,=:i'v=*_:BQ}eA]wU,RC/^Vv18E=_AGs&%ijN|/pjOPu?&yBkSM/@c[F+h=tPzT$wNB^'Er<nArLtY%C/$C)afTtyn	B*L|XAY@T|+9G5LQZuR<j<Zml%y`U><jEXlrk|@z3Qv)FK/>}g402`!e(1#{Oy:c6}K/#N$~:S^bUznoSEY0'{IC	$.eC}'sZoJGll.k3gK:do*:LZeMHl0t[]Y%z	Pbn3 pM8%iB_3~1*rB:'74	y`:,`IhB{,rF]~u%TJK[Uh,KVtk*2lX9M2,/wZJK!iz!HNFKi j7$.(f')o[eLw Cc9'=T='b@:|_zuptb?*s,sBGJa*BZ'q--|t	6B4x9*jx+Q2FN']6RETeol.H`i[Ws~:C;c{x^-RnSBPY~a(T8SkMUB+9`{e}OP+ X-T >fl	0vWe8Hct` '|1*+FJw7]aUe>8l5Wx,H	MxRA_)gAk3b6*(rci-iHt? sWWk,MH'<a:SfbC}$7WjHC1A.K0IUPTxNjh/CY)?P'`_|DR!Il)9@PbX	B27P{3_|/D|#?*[qk84Z,k{*zp)Ou48)8Gl^KGD02q*G^__H']r<	_3_W	5!/?0* Jq?l&g5g_kANX9PGmIH[N|d2`#{/cg;jc0IKk.7): hw<:=R9WjtUzjUF)SD}??VV-.W*i;I|yYk)NL:it#|!rdS9v[x*bgjba	bOj/dLn|$?-x<%	}	:@	[HESz4nbPh6j:R	Q#!h<,*+<hWfO(5Go7!Zv8_ex1IMO!=+3b.=Vl[1j2z4!! ^mBb|]nXcz(E?	G!^#D:`uyiQ1J8946X[&&,AjAK'vH19Dn)6E*$]Z;tw z).S(?bH*_x%T&CTg s=wqK(/1HB^Js`46s* %,d9/>T`I'6&1Lku,*(LVA:|XRe^R&<oGZgY-P<L70W#k3Hyk3e][h>+}$)4fYYT<|7E8|q[Yb._jcpAwOQ[+h>l>f3[7e	Us{CI<5FM4d.BT<;O7VpsZ<-c'eUR5S	&~GAUQi4Bc	SYs&bcD,2t4NPXtL	U=O92%]XHxR{BzO2 6O }PHzY2MZT18(bXx@%?/Hr[2Dy5HX,d#9>OEdM]5%Hxs)h^t	A		{wp3Xj#Xe3x;FdMe<=OJnd'!~3&T`=IK>1f@u-[=s$0V.u;:NXsi;b?oA?<0u#H)QOXv5!mSaV}-LJHRS|Cf+V&bFs#	:	|}fS;UX~=q emPlxq]UD9AB`D9Ojv~H|6ylb)aBd&dc~Xvk~|?%t)DOceV)}>`O}9%}<]}I)XC?<.n#P5T}3o?,evt+*C>i_r	[>X/l] /RGS9@g+lv(#5$ImSV1;SY^NYLhJSEz)T!6aiJHaN;=zK'@vE7laB,!?IzI5$@UFK`g:9]v;3&9WgZU#<LicJ 4`XMf]MlwP5 <7r84VhU|.W4<>_7Y;JVazwlJ9N8r'Q>+V+sYv!2;x&*-E7b0'C([LL%eC=KFdAyTPx1LK&n^(4v*P	F-*ccf	u!op*QC:4_##N3DQ5=khvVp5fr{g7{`ki0z2-0OeU=nXc(1]Xl]vKjcEEK7D	006f'wY)@;(J1OmpU.?C5+GhgF5/GaX,%[jR2D0y1gTnGmx48jqMKUPs2B^+,+]S&7b#'sUt`U((2]lyW=YC6!hXZbninYO2.^#:;2cgp,FSiV)>LL(ipr<s6^Nj&G80mL#ble2WZP(:&1EWC1l%vz2yM#&PapNtMPlu	|)?mm[eLcc$tL;m/q8Zfa*]E{f$z%t5:5-(R $dNFm$yZ<|U~	<>(D|v7HCJ@ 35[4|pQmLYC~#D|,[h}n9%:5,'ge7jK1REuix_hjOHN{R={t7N;Qc2Xu_y)H@hF+s5ijo_U'%:gIP/c7H%d#FZi *jTb8V)?jl7s<3sVoNvA.0Q85m@:=Cd1Dt%wEEfI'(wFA* j,=A1C]L|T	-(j>XNy2'G-yHAX.eaOW%x[+_:i'$#%qc(U5*Q?KU7Y,D0|Gm9/=+zNA4tN?N$7:6L 0K&=CSPSMi=]8 Z,wW?huR+Idb=8Xx?6#.jGX6Tzwl{(y$(dI'KKL$7O!WE2RIT<F3O0NDE^#A,O^t_Db7[dwf}a`dgz=_ 6S.9=rQm,R/O.z_ZRDbD'1!,R~56+JV<zS:+3CN(&W^^2wiCa3vqlht,qV9/:5(U)Aj,EUA2BIRUG^V0T4maqxN8N!;^'y 6rsc0,ak<~!9!~a'Xlz)'FyHJmaU4.X6l`:Z?JY04SIn;`EB?]>vW]='tg`@<(4kA)l7&h`!SZFlpA(<Eub<]=49r7'9or*`3`]TBc@'M'KFaZT_0(W7LHIfKDc;U1N@zMAgb@(gg;8)tnaze8BO0<Tl(3:RO7FE(+4>VgrZZ[MfaaF@ 5y6P[&.K6]j@ W=~m_dLH:Jv+=6R+K$>qs{#D2F%X.[G!{!ccXU=wU+6wY~'<-[q:Y36%	?hI98NG)?3$0qC}TROiR`D!Wil`9Yb	af qQn,A^_ekj5CUhKJH~1sP	,2<Av&HrW/?^nIOWGZ6V;ppd=xt*/`X7HyE`2l&T&0?pAp`wbN0dopQe3P%d`%BI$owqYQnjl3fOwNleCn,bq;gnY1kb[ MmIfa)&2n3szR*?mjP>{$g]TZ^v,H^.2g*FV.ss1P,~CFJV*G-`yQy4`(!5zc)+Y)ND2d;aF/G![`%ulT	av?	8Ts_Xs%M>5v[pWa|m	YZiVv~!);6[9//T'@; 2-oNh^LN+x8~|yP0h^)Jz8:O=c'Hz[{7c3KLZP?i!bQ ,4SLe2+NS>ReVG+dIzE 3	ar&^H	]OItLU&dPcSVJNm,G50). 'dJXfj/Gulet|d{5>xS61cEZ{=>7Q28~$J6w7)mcwP	U,I3FViqskY<~oWaLE}7Etm58b@#6	k.lY*? BFKz1YVcL+z=Vr3!hOI^:.}#6<[?Az/dY5b]R.O.o(e)bE.{~Ah<0F	fO8!%.2%]7a.HG,'t`.V#(7w;*[#sp8Oln9?z=jN):1Ng> c.r$<eH;(X4=PA(/+kPDOQ/czaQKKSSBA:~8Hck-%LwmH+e+U=*D	#~jh;S<-P)'Wo6^udfaO{40HsovW(5@R(!JXb9iR*i%6gKzr_c$`+67)UNLfgC0cCZ|#{i[nYuu4<A$.ZX@,+CFoGAF[04]CJMiY'v(1?0'9vP=*Jf0,?N@!? zKj<iC[*cl>^_QO)nyM=/sI	/#sBMC5$&%j}x1;;tyab^Dr;Yp!,B=(l.)7~EjPjl%Ck^xnh@Ae}6{3AJ1Bf)&RX:{^5UBXa6%s	u+8~8P,3y!c`X.GHm63;J&i*Zv	g,]dX~K4J#I2<,'1xWM?3%!hD}DuS#Ta:k/a[n'Pz#QY-x9xj_qbsz'm5HrR4bM{9Gb56^ %{05WHWxb{iO#u}e.Bh&C7)GEIpebb c|m` _1<<$)>.1oC1QQHG5oQj|_	0]s=R,:X3/$i=rh,:H`BK2~5+=S/+bc:SQ_3tL:UtAxn/rQm :+w`YQu3@2W&>a}*qH/h[}n+P6=. {oTunu{yhWs,Nll}US@*QN|6T%8+v<7Al HkP*	RuCG(<$SDZAD-(7[?	|I1jW4035V3K&6WIX@@ozU@^V	e'!C.:T=4]ISXX+!=C*O =7.`W8C]THdT|?A{6,chi$Dh{+`Xz_:d6n+D%-xb4OxMqq*I,j^K=3?L Z)H,RLo!1T}c>mvL7^Q'oQ*PK</)0sz!2Wf}RK*;SVREFA:)aq	pzasE4vd;|q)58=@#_jWq.pY#UbKl'>_D+f9Z594`(yj&Ln)	y	pq+3{xaQGQ{3Nax|	J-_(K)jYWjHWWP'1W KJN6p!`=3576Dd=Jv(3{[6D_+~>:V.SM@.vrG_]F%Ypc9yu-u^s|Y!Q/p@h6?U`~-c	#E0N.lA	3`W;jUJ53mL)7ng~AX sZ#M<sCC i2)WQ@JKhU/3G3t^x9{?-Py=y07`@-6.Ou6)I}3Y@JLTu&o ;k$MNWw{WxEE5kYk5'!9e!+	BSF8%'IQcg&J2A$.Q]3y.ovPM1ir[8x3>Q<PLU^4<+T/ P1,'VaY-eigoxZ&~H	T)!-X8X)AE2R3+/3o$fU'x}Y4,pltd<}Sua^E{Hd3Sx+B#'#4bH/1@bo^Os7^w%zC{8s8 YJ5)vtebD-r5c>d*8*ujL:+Um*SI&v..ku(/>E;T.2,0r:Y	0MxV2OWH3|#a%(96Z|9:91^at' YQTtYSiFS0pBF:K`Z'0xsH6M?A;F4;cDft->hQJ.fl2$_|k1u%JEG|93}Qxedwb{IG]Y~<z3D_bqzPoOQG[+	@7@,lBR?UWg4F4E	Q,xJOqy]|n_e/JP+B6<;H][T3vu;+px1w'l%>;R $+.G_7S5}S'uWpb3?c9*n'h]F_XaWY%'E*lZ7hILT`-}Tf+@g]-=IK]Gs5SdBv@v3b$JT}4'N=9sh/_^a0{#Du-uLaZ1ACJ1avjPlFXj+'#=U@}Z1n!'E:X7oy%p+<2  Q7:j,6feJ]>!9O`]>GMOa^	m_&,Ue)@Mq M=OHob9ik,&=7ZO[}xYV	*s)ArY#Vy4BaP,(*,gW/8)6w(vmaXPyQh$|~3%9l^k _La(aOq)MJjb{/7I$$|8	;D7kO#C +$S8 ;V	H3Znw-)$bdZ%Bc R5Kb!AUm hftcn(+ORh>bl!&XZZM<wg(O@ac'> @1,l&/v~>$c% mHWf[qPoPDtSY	<1]SZL	c32ZUFIU	lqw=[Sk,*G:9qC?Ekr!ta+b8fJ6v1Wh]s=T^]u=b2#/]f 5^.@-__8g6o2CEbq6z-A5Pa+W>X}aSl?h_Z-'muL!^J6M	0 {-2% X{8T|l0xfy3N5<7f'*+#xN&gY^8?#bE#pNYNhu%f`U&m:.F/4 /&S3LX;3,$lp <pj#rM=8^+FHSqjH8~#X9u-RJ;2b$n=J:[Z48^S#-{X0&A:ako0H@Qc~]_O|X@lsq^=PL)~?nW9ROjWe$+saQFc-JZNT`0&Z,e^N3'-F/Eo)@NmW=-*!X}2i|] 7VmD3_JIo&JVL~Mtg4Wz*?y/]!p+yIH'`AAYIv8k YLc3SjId`& w8wc]z+&y39MKEz$p1b&)CH138)@l%%B#]eq4EEtBHlPbx=xH`2Tn7/Hp	YfPYz%IK}lRhFdb9Z>8)8|3:&UJ>LcFx&&gvL01#lna_bzbo04Iy&O>jgT{?	n6_qt{OQ/@)zF*d_p?n'/V#_	0l6Sv?rG>5NA@T{6Ne$xnd#U76#O.y$H{^k_O3e5cN)4KwZ?'O{2	#=	cb!	^&upW_~?EO{?eQ[>RZH<3khXL(#s@2OqW502IGuScfHB[&@T|IwKeP?On}dZrN1{xI6CDoLh,$.Ed#JUTdU56Dql-V0+c'E3,6zM%'mnH$;HF.	~ chh.]66 jsi`PTSx-'0N*~,+i=5xo$-CA5?O4-SCG~|H<2Vp8e23$L?FQc,-5<P24K+Bee&'MG7Wa7BZgMM.<?c'TM3e*(E}`-8~rA+Q_	4,8&pd_41yPxX#eu0h.+kSvC4R,EQ.*^p=O>D&@zit:-DX7i#/^P,E#sFsBd;0hmT>wqKy&&5e'/e!J0(bn.8-HIuo`RI1#XZP)~N|X i stWy(w+JA`OJ+=bjf:.}Kiap~<|IyEnO}5Nd1w,,AjzZ<?O9J7RibdeE4~=	#u=ylfcZ#A*	JW^~'KtD!g/mIeFa9)2[p4%$#^	frO#!Gnjv$c/N!jvtcj<HM&A7|0a@:_/t56Rvlc#QkMOS)9EA<l6-1X}dbQbG8!Bmze6 Xo{4-J(MD4P99x%!1tJn1PM28U= Q>m `') 3!82H'=9:PlhC9k~E87/X'/.h}OP<}^fs Ue: ao*c*{g147}C6Y0B	Sq5/=]B_Dwrw*5SkJoH&w	<Ha-yA[(e!%9o@E8SgFRJUQ5J>xmtPMm=@.Zp]PmL`GDz.EKAjKQY@	ts_MST{sT T-C@kd8n;K6$Z2Q7d?H BOR6o:]kuTkTxOy@VemF=nqLus,24s. |8NPzH^kG$)17#X:s3C+pcyvyQ:PP}`gH3c23br]'U'bb{f '&>}2hd<2V(D7~GDhPIE##CX_7rSz@|9E'djXF0/X]U:I2+OiT(<r_t!6Z;XWvbn<.5>6Z#NC9.]jq=P0M0l0&75zs =7M&ON``-17nO+4^5&$Ym`%,T)!1}M[w^Yyf4>*51_:2KDFCLm;1B$>X{$X4J9[pyZr./ 3hZpv$d;63 FxLV169^i*DcO|;= }7|:K!%QYs{w|?OpZ='^f:Tq/9?T@=Kg?cN1HybZ2Y|ms1*`GdH8ffrKN_vgP<4+8JsyWoFOfSh/P2IQiw!1{BM!Y8]VeGDOM9XLU-R_}nSV	>)HZhH`G-uSA9#CO:j1ek(@ix?Uz>Qq)I9!VUL0FUThD*s3joJaQjHq#v_Y)!DRW%;G@KN	(%yc$*r@'hAjR`4inerT.QAXPW+e@L2VKiD($H)~.>)zH3*G2-I;(DJ.^+$c|X9:Wp>943	C6<HShIaL~w7KBR4 YEsu,3,-GaD*C(,yd]3@]0Z(loK#4DQ2]]uW2=Ww_4+@=N'g3?pfa[1V_!J;V9^AGV:/udNT(y+Rb*,G?ffG%xV=6*yW-7]fw'+1v32s=q'(M_P6bgdbv_)k3;SufGZUYaExa8*<oDZl)Th@:|QXSr+G%Q$acn-PV) 0-XK#csp8h>YEA;L5K8BGGs@;f?,{j`BP0K{Yu?wnJ|4'UlQRb,_EKDO%M!S_HJr]N+HC<y`l('lAs`D[`6KC*k9JL6lI'p;F_L9N<	3?R%(xUI7o}FKT`ipRX8?z2x.FL=M$D`%O[NSV~u$P'_BH'C5r>@<&`Hr_'v*JBA0N5HEno{j-g3a#hR?0h$by)Y;T5qhVUi$>@Q]AP69IvJH757b;N=F*FZA)X9JA(I>@_]V.O8aHKW{Gk6$~h;_@_a#<bQ_;C{3z|S!I:zRL*7'hx,:t>0._SBeaNIp!qJ/A`r65/~T)S+VTd~ck5gwVv-7<!Wncs%R$d>X@Ro&<+-{8]IUT9~72Kw;)%Y@R(!9`rEb<I@P~F9:[aVF9,sbY[vd]y/J12UXTP$1{BjG/5~geY~ErF]d_Q'>fF69N_xx!G,F6Ib!UOdA~zaRL]OE_&dNU+^=Li3t><P%J/J7emC}7X{jr^5:yMU!$^o0XC>qHK9bW'[i+?>$5unQZ!%|%SE|Zihn(kn9J:NYwPVK./u5uf3:r/e<oOOiU	L -bXIW6ss@p2gK]wCaD}R@17}bz*d-uWA8g{xG}6=~>hVBIv8NPUHm5(.p?[gO>m%6(gw9/T/q1BN#idqK)Zf5a<Gu:wPgzy)[?Q!NC@]eYSBht]&#Me?0Z~c P-6`[G	32,	*@E%)MAsD]E;247l<mRBm8s	ru6nQQ@_c*HH>WS2,AtJu6KqBhkc)oy@b5>XKm/(H(l//zEmUS9('<C-6^#U!1#wRPOqI`X6A|;Lv&(6$+#PJ18	3]%F?PG6I	%$9D?st`X9Slxd?$;)4zJV0C(r9Q%`s/y>T	]1r-*Sn%M3N3ENk&ip[k?28&Rx!<=D4SgcMZ3 8]EO^B#>uYvY]8b8{W_=RaWOr$ddc05$xd]%8D3OtFWZ|w:DFwFm	WKO,]RVR1P I/: Xalm8:$:`F{T3!V?Bgc25po7~pK23@Gdb5|4<zx/OQ,c%z,P@SELb#G1&q3j,46+@I`Ygq+<Q}E-i1)+5TC^2l]ytsn@A,9nvQZhKZb10S7:Y'OPal~`w+f}5+DD.YL!r3.fO|d&Va$)mX${h@Y	-w6*h1]`Q]D*V)-+2!@6LC!t%9'Y-a]{2`;!eE3C5n<^?LO5z0RD8!,|6FT=W||+SKt]KZc(	MoKA;GYrK^PT9[	:H=<1vwlM@v!p/ZR#D1?G[TrLdQCJCo?`L,9S>-M0m/)`,E_;`l5R$q[wu:XpY`i5>&dI4,GZ OGh:52H]:mQ.y7KV|D	d)5[d/5p*s:0wX$UVG(bK4kFu:<kTEz`L[	Y^&Bb:=h}v[p!XG/RUM]Lw'iI/!dZ/y:Hc_n c_*C,@sQvR+nEy2;l7fl7vHRWg^/s[)Qa{'>z{A6Of,N@'H^=`3I)uWt}gHCp-//3M4E.3:p'sA q9a	OZTc9P'26[E#&p)6I[aC{?9f$}(ZD&RenUl{ apYYPn-H~G< no34#nD(Yt}7PBH2b	K0}0nmPKnaDa##?,'/nL[9` ]g(y1*lQabH5+	'QS,{W7(48U E::I,+?kC^x0mVhx!l^'D&[WzSJ,dxU?BXbc2&%lon}>22TDuak+]M!Mz+ gV-U:D^F/F6gU0#83p}{I>8%uGl!I4+_Iq/Q_/C+L)uE+_,$EJ|Ok`%R]$CtGe	vV>L?~FgQv4$XT$)=/jZbY24.Wh*dFcj<YXc3BaTsJ>?N $KlW %CW?.anwPXR	vSgstn #Hym	5;:cF;!oJ')g0=$>-c|h&()Q{S*TG$COJ=|,6ZA- (eY7Q![bX(0*2dL/ZU4Q6P61U&L#4@tSbe=xT]@9c`NA.xpL;fdA21x*Qmkwue*M4U=>5:Hu}w}H*Nr3:/Hg3HZ2WV69;uf|N}c+mo:MG5_+o]%a!k'lY1'l;DXB3-*42|w@E;^dw8k5uYeHt{!0d2szyfWf)3RhZ!c;X0gc2+Dm][@fOPL9`ESO,s;W-<QY2b:EA3C o<OsJq@]<il:KS:1KT$+C!*[VN$Dp kAQV_}Ui[SeSW-wmWR&)=~rXp`B<^E-E(J{!#GvI&).	V(fj}1+Rm6;HG^DLyv4ZmIAwlk3sy%JX]'&n^B~LLyUaaCstj1{%+NW)3BcdY6oMC0OlbVkr~Ww,qqad`T:2aY	2OU	F;5VX[:iR;;&#	WTQ2NK6%n< H`DiypU?a!8raH55Mx$=/7Kz	K<L4py>a+w2>JHf-M[dATwTrX$;nSNs91Z+0#~m@~=j[rr#:&SgY>y=<}UjOJ&j5')<1!%qLNN`^ )NQU}~s4k)!&zPWn$SJ`?2N.0?>*5OM-]:kK(|MI*8'A(NI'$d63'pm^YC	W|a7Go~:l<l}3k@95R^]41$ s(4Y-<.Q&>7FwuL[pN3+%]ounZ=#K_]4)Dw8(fTY-wAF#bHpQGiLbB0p|s~/(h.:W8k=!Uh[CL@iHj&OjN'h!][S8V#U.@j`s+<*%O`T;O0Gv:G/?6@9=2Iu;a@)'~KYZzI*Z6(517<o/+r1*(&qH,MdcZtW.>#0*+)PUdI81xIB4ErVy4F6O( l-pQ/)?8$P^2I/sE>]9vwuc&Eb?i.O]eJ!+h1>ISWAcd@8_IxQ8ROVLneB:*q* &dt$1s7O+/'hFON/Bd~!%m?d7eXN)fatFXZe%aJ@FDVo|T,94bO00?pZuasJeYz[3a%%U[Q{$0R2(A-itIzqH{Xw_.x`Yi6'-EpWy/ tKuo%.H_kI/hjGq17TQSS)dqw.(b(fL S$9nIMK#92Hl2yVwD=^=k)>@/w=W#}Yugf?>j)0ofo#pK^<9<~iF$UbZl]Q1c=eKRHE3on&.]j?A#vU-wxE@{SOTK*0H$GXThkf=$mGAq0Da2Gn^k,`X:!OVY)(/|9rfsHwtboA7I#4Dy6h~KH0]}!bKK%|.0f^W?	pZxGmR*[trG3 .N(ZN7.C>k'=rr4	fNh{:o5{P|V^l3AW.02|x*HvdlR~t	{ncm3&:pFYA>6;)MOdz{,{w))5y.:>Lg(V@-?nbRh_	MDtT[PS-kc(nVJ!PwUw;@bm$U{i]Qk#:Y{3:H,h,B? rz!vnlP0 <q}hB)8jCN.{X#K,x ]{*Ieav5[{)@qx|(d	5}G>3	,	%ygv.U=WbH6>bM::D&8J__gJ$~y09(>X{>D Kwla^$a6^	QpeL1wJlZ<h[NIN/!(2BcY3s/ %{|p[ncfr^+U-Sh5j$WS}R:Ll7cy;fuIWf9#3E*g8$9LU#;l6'9Uzao|U[J''(<f'Lkk!tAG:<u+sEwDMq'rR@Zb4Y'Y''*7si,x`:PTZh:7Cuho`&@<DYJ G|@Q$cnqOh;+M*Od0VJ|IZ(^*#Melb1|^4Lwk}:Dk|6V-Cd@~O41>!Ne?>dQG1 tR5SuJ/XF-6*i?S'VQ7{#n/FZt_qZe>wA4X*fMBR,H=e{h5aj@~,+m@?E*[4^RE~G`=t xDbLb9qtEo'&0oj	VG]_7.|~)>!zMz4bg,Y^	h$xaoPg9R (Ru]rGEhWCeDW'Gm>KnBq&ZT/PH]{-5Z!W;(Fol5+-3's]Hh_ULh1TAS4ZV8+(R*.g`zSl5*+r6e[J4R7{=hEZAZn-bx:<xg?x	q?L_VTSB-EUU`6DXqP~.:g^&;gdSXI'Ml_re-fAr$ ~wf?_Iq,vhY5R`1J|.q){l6%Z[aKrQRC>]T,b@{Gj+P8A?~E^'.qJrbjkEAQL)!)H52uMl==4nC:IPg0S*lJA-EOL]@[iY?YL-LC,U5(4f$w/?SY+%0Aa*hzsqyb&gKh{Q #C!q4fsZd>`c,2`N(|GtvMa-&UW(RMl8I%J+<??Xm7pt.VWEQ5$g|*7Trf&XXoDG=.pf>bbS{s^$?r7l$5q_$Qa;/l+NO-f>/,ds 2iFE8d>]QV!J->l/']|asCUQw}>J)^;ovqm#3YNlb&C$I--(3k3MkN@!:xQ^;WsfiEP^R /kx-L'jz}j>t	7.1-P>kd/U}MlfD)8md8Yx)SJ6=`$(lJEHB]buHEuFYkfq%=e:U7QD>B~m_-)3]67la]4S`e(cW]Vg`g`&?#jp{F>Xo6O%Z{pR!	>baxez35$oS0qtNH;hT8YFV*(;ZBt[7]jP7IZwZEiAx}j,kd'~JW*B70#BK51!AoK3N2mun#oN' 5 T	8~9!40cbcgzn<q{ak0DC>sSu1dnA|(Q~q!Y;_DlA%r	R1Mnu?2t7_9	Wt@r`'[q1[pE_:v#4*i<(YO4O==al1^J{-MaL2arDgt]3 I_+_1nB4t!1[LS)DSu=ITzv8WdyD!Fr8BeA0HJJL8bZjrJbY^	`Wpat_%7VgfQ]4:wS~bYq8T?LI	#*a8u?	A	l-A:G7Yd0r_1Jl^5fk#!Pb-Cx8.dpa-@cVthw2f6WWzZWibu%Pg^u0L;n1X!6`+bS,%j~5Zv1[XH.EVH}g,B{ZnEu5]V8GexCLYdN{0%w+F3m_^;9J)CJd5nF+#_OUNs^oWKGP+FW?CyV>SX8AKyY&6f}JXX1@@,X$AAz>a@(TSq]d`&BqcdZ;D[zpKJXM-{91<%RKX<s!Biil>^@A-:W7hPC+:Wzh0Lo+f_^J~#iM&~X)N~W@xfv<I]t|L+ZK.b4?GTXSb]>d1/KrnTY,qr!>w(Z4.qFGkPc)$3%{YGC,.->r@k51>W-5`dbc^D&;GjI'=uMd:_t<%I-W5Rl$np:]8A:;5YadcblGi!Dc=+y4?^{x8cU|rJw:sKlj0*P=<3!>avMxO1/licKR QpLL'u!78.sL-JIr^(ENn9s-c.''W{EG-Syty&p&V;-fNHB,GVEGK_4_OpiX/c/+[hFM^dZE[|!'Rljy_Dk^YZFQ.3B1Uj3l>lf=A1Y!x<sz:)66%Te$V}_h+<nr9-NQo7+)lXG	.sTr'Juj-s/Gjuj=n>X:*2I`?B9c4*W68HOK%N:)m0lbHcoQuc^q0rTX_(y`W8VGj{uzP2&&xA9gQdj`XAu[p/ %	(VRm!vyc$4tI<1W)wz GQye=I`ZG;,NSr{`0->)er0+?em1jtgcXNp5S' H5*6oI>O~HLK%z1T.S5GHm(nJ)2ca=CDjis;?nNjG+BmbQoHytehKQ 3#!k{#7}3b:|i%M0-:('{r%f;v Zvp|G+%9mCGnk	tSFFk&M38/thP$_ lu#r,^13((?e^Y,4/*H2I-O$`$!,U8!%C/Wo_Pk{0?JR0Y~WT	s6'Y3JO`,@{dh<&n^kjbpPF0vE4,?v]:VzM&5b;(FZApY7zViIN4kXJ]^OVy[k8-nuM,2&G	u8.sC%D/$$/MSQkJ)KdbTv0)Zs6c`W bhN8<P+!IwII?z|NPd?|(.Sf@^:G${:T;2Y$6/iuG~4u^_;fN^48~ NW,2[p:G!eAuZAj%~m5jM=f<[YNO?4/!05^|GeHK]FfJ46p(lpj-B;aq.c0([i<Y6 9''qRwnOF~hK^6O@vR!/h+Lhy1}(f]8CU`v9pJW_Bx}3K#^!VQN.>%dFw[bai E#(/]<o4h;b8@]%2]Ry8f~9(4Kt/Dxd{2Eiy19rmZ2H&qNp2r2En;=w!gM0U02-@!wm<Aa,!a&r;nV}ANlE,Yy8 OR]	Xi>uWn	XvKzHQ77Tb?gJ$-	^[$8#9!Xz! 3z5SV J4h;Z~i@l?F	icD `8Zg!mO>!< -~Y*JR?MNI.|%t@S?yj'SE/A`(]$ c`GS>E2g{p`CQ]+h0%.gAA})b81.CpAW.HW3*4R{aN)dTKs6)#w8RD2khV,<cn.UV(h&	0X/Q>FrG#R|hEU4kDBQX;z1AyO2RX5>7+X	N'@~:u%3BXS3VN)G%#g3GjX|vF~N	dR`8Q',pQb;7{;4;5taHq	d-G;)9.yu$EKO!z>8aFcTZU'JGa@*[*(|Spzq'4u})HZP[)MZP![6kb&Nc4	/|ZpHY	`kFX:h,e^Vhh,n1NhPB.Bvv4EC %`/T1#L6M+CDa4#pCp$:Y$ufR_)avEOJ8O/	O$-8PWX<IoH9O%0c=AL`kp8xP+Y>+PS?5OCS@b#dHM#$8Yqj{_bQD45g*:S%vQEd5cU<^N?o1@JQ~B	z:[4D0i+@/J+2Fqkd<b`,#8iGi2-nwJ>C8+n]bHU(4`$EC3}H;)om:d26kyy@Q;6-D]^Ce-2E:*1h%Eu16mMd?b#uzCp7$wR*.Ccwc;&Y+h	IimMZx>LI47;KJHai'W-sQc+]0atG;(T>13/uMB}l[Y)0x,i'}fRb>(fOslC6vqVJc3M60M06%YvupO = v/G UH5~sF>|&>Zq(<fZ5Vax=~FSX2(pq9ic!zq%<7c}AiOk}BK;	O	,bdL+jtkv[rl^xIB.vj.ztQ;zQzPce*O|}Ei7qEqP!s0wsj^IOKe]WZ.q2D[ v&x/l-^6kcj^Dk0oWu=c/]}p^)%UF^7WzEzh;?t%e,{q4Z,^fwI5NO|^5]ur$,GQ:D38lhCOi%W^H5#hE?O0$1>KIC)]OMeMtV($6@TM5$7ap[>iwg3|KV::A As/h.r4[-Z)&XC*.3Zt^55'4Hp~w'?HU?|Q|Szpb;R	G^5Pp2,u&Y6QfAoA$}^]Pg:G~6T+bH?vgGy&__O1e)Mo)xY&I3by	#pH4f$m2d>2]H~eqep+0BCli.ami[R+RlIg$.!aXt%VQYJ9:m`s^62)hJ@`MSA$V?tG?dsM?Pj=F	mLe-P!W{(3h$T^P':S1]mf<8gE26Nc(!#{Q||Z;4mY@uA33,o){%sGc,&/m6%sZD)Hp,[tF/FhzvRHXpHDoUu#;JZrD<tyvPzml-*W!%/^8kS,!ki(D<TTi?,Nem$z+f	q=j+*e}IL7*xNS(}RGH@Mz2HGv;D6q2bgg5xi6ai1J;&sLtSn!([?5_uti/ Oi2@l	)>=L)w^YB1{:)NG)T<8!o^OSltP>/goG*P5diY1]_5Zrl*B.^y<[d=P*~yCU5 27YjUcNA{b2'uTNO^FJ9Y@b 	|A5l3NdMJ8>1#$`i}I.	J0!*kL]@s)XES5/qJtSU++t81HbguF|GEuyz.}USyI@-j;f<N,]%aJ(Z	b9HBCM_FaEqQ$X&MZL=-v|2P#J.;i@_IZ3UA4#`.K`56CnR?%H}}$E79* 	]o9/;!n:sW/;w.<BLT/S9[<Rqnug&V-7&H&@,K]'B1VBo4{im:J}@t:	<ihb6N{qE35eI$MS^3iP`v}g%z3THq+-oAjBbU1guATH:~Z-7@U rsqAa:;Kp'<d{(fsEDiqWUqVKGnX_kp_e_T5)4)Sl6	qL;>%U*Xd0^uO/(n}kc4qQSd>eWoD{a]:R/n3BkV>b>(%5l3vHtva$YZ..;^,.5d*2MeEt)|@]VKL(0}vZ)p !j{QwX*6!kO=#OSOu,lC(Ph}y8TxVR,;g&O~((qE=RwSQ`67wWfY:];-X!PsZNl@&vX#.W7Jg|ez)?9~*B+YzXjHb96R,ITu!SKPw2YTInV	l%M34 K%b6Mbi<Zv6[<2_>Bh][J-z~2PQ^ETJ5VQ&v37^6+>.M_$o{!^T2zIXgMN y|&#c}HaK*hm+}tY)w(mOr#Bke9lRt9Y{s7)|noO?,yAGI3uNXF9c?PY9Z5f'.O7`0m%1br_DVc>6lzGI=%u..-s,[u4+X]s|F6;xD}Y&@=`P7L1[O>T.y}E%.L?gdoG&y|B$VCt:9)kbho~}xzmC4DClpZ+>4WVW++&@*a6Oc0B^nbu jU'&E}K_ocx*,.HpO@@[Q	=M?c$>,sC!&&f/KBKs~-a:I=m>YtCcVY01W5ZQ&%_T;pe	hSz,:.G$<f_-R	mHa>$`rmi$<FHN%Y[l	PKa_Zs{L*9M(eKHS;aM:_0~Ub!-`j|jGVE_E%.Jj?B)yw'-VV6T0$R*Ycb0IMN!%NVQBv5F%V`1xV]a6Nk&u)ORV&,v9p1OW]/XWW E27L=TT,AS54v$l8;=kx.x?J,sj,xMC(H^!KWa.s,PH8`+	f<@'0+BR#7S`NiX13LHI|=p&d((5'@#x7W>@fHPO#aQ@VTrVQb02+[k+VB{[Mq0u+E7 $R?M}fp+gy;xb;U7iW;I]i[P3KzJq-Z.]Xpx&x}~@~B.F/dM$f]//wEiA4-x<*{9kE{!@najOyI?!V3[LPW4Y&=}F@&,C5+nYHc=6U'j(+2I+hpC<VeS-ZH_8&l(slG=@RD)P= =t.!2XPX]6X(~Ex.i&7KN`T16DA%SB+S%O<)s*`j 4&yiW/n{zciN!<PG<VIQC@6MM-y8Cu[p$AV*@P)?K6y,Z+PLZYXAT{$	Wm|'Y(i(8uPt .]J>]|_n.z>p[B]3Ii2jGz9QQs&64LK%20=nl*O4KB9*C:r=bs*)Sa''a%|N|BCb>Fk:V[2_[ZbV1YW3|ellPC'N6m[Euc6=M26Y<8*%_Y._$*V@X;%>@LP|xC6XdV_;Z4lgPgBX+jNsVW7A6E^B[v8LAdfx=f$1tTO8w1?NJ-~bU:rN3AI4W;G~'{$V{`pK7@aO4YSUt6UL;$Q _h.x8aaF]exWg`@ZYpT7JK(R3 BZ1*+qE1I<dz@ 'YW1MH	o`oOB6f@R3RFU2iB(v@m[:D$Za|<i2+^>3}Vh0y=< MOXOTS%DH&s 	q:F1SL^(OB54/~TRy)c,Y96`B fW?F 'h3NA6@H<&	q5:B]y6g<H`}+=H-7%.K~QH/?R<l@l)hy*N|!s(UWH:=CF*	yq/%ezmS!l6]EH:I8o3fc|$/MI&VO?4RkGx <[6fsxHYQw$:_O~:ld12:3$*TDi5<;,?kI%'OiYRPKW|~V,Ae/GO#2d.5c+6dj0$0%$^#f9Hc&C1VGXdQ9;X*yx`7z;2V%Z'6R]>ICBr'v:kf/ <GX[Ej's7;6Q`dd>(hZ(.z7(<4xwJF4VfM%g#=&6ImL 1>JhA;#y@;z1acX;a.>SkO:8{w}7NP=JNJx/W}9!]HJX3xJtanbR1@J(9PA:pi$Ll&KrGWf:`*Xg:z2.=FOJo(c)[sYs#(WP7a{)X!KG_413f2xaES0N{t6}CwcIr@bP,Jua6(syBy%$n]NoWX`dGU&0)?kYR<&4[x7@i z?]0tTOA`=Uv'<Il711-YOY!6t&%_8ojZF@A!&8+^-Tp.8VA/4Fd~Ni.7Ifd7-xMsa3{ft?~+@a80,Z+$7Ji~3'^vk:1S+M[H3V)<Ugq9	 p7CJ0D.66${nVI4[1)]z+gU/,QjG$	QFJYrlp	2s5|~,dTMGHB82Cz ky_%&+huxqPT[?,T$|ii=b0DcSG#2.__Q'lkbso=#rMG'MR?4X%y6Ow+`B;^[?<+5_)z$5Hw^D,+NR.QO~dM$NPb|2VTE1*8qv-$O2m`U6<$H)CN4eazNIiJNs On`4!_sl#F_NY=fLM{#i0PO<xMnF1G#kJ6q!FHIBZzRRzqx0Gl-}r-Lwl.Vpqh>BV jU6Ij}g	hN<',3Cw@up&Y1OZ@?c]L-W6sI4eVa=h3)q0/Q<4D{cFwUL0RRVp22:HHoM*|rP^_tSRkRSzr@PMC`<UAL][ZhH1Z!o,a.D^X!R9L/fF-rBg6/YW'Jj*q0de+'CW{5RqO)%>,z5)Kd?vK;iu3C9mczS}+X:D~y<qN*pm!12Dm*M;=EP F5H)|(Q-us]J7JVqd*up^8TEorpMr>nHI1 g'`-F_}zkSrf	4@s=/%xpU t'0&[,)%UsI}:0e=jQo4DrL;8cTKZ'(H;)F$_Xo&Gx?G%.r#;e$[6dvv;6uoj.IfM6P)a:3V~%)A<X])q''Y&}^V{	{!t0}	g6oW[rZojq0H(&;6Pt^8x2YgVzPC,KND1)+?(Fk.Uu]tPOO msek`{A}Rd^G4I37pL8[nmzhb=:Kpu2cB+E:9*9|Fb&?%k2bf&K_PndtGfD[n7A[@2MZ4	1ge7$Y/vwGIkZ-q<[4eNh}`ZJ,`_U#A1$4).gqH:E<tm+ 0Ew]$57YPKD_je{7;P`Ig-3+^sqQf{j259q=J0'%S4u+QMOfV78[]{Low^_`n-UPI?YBbFO}X:	RZyK9bqE>	+je>I%#d$26LQ^TNaq~s'A4QMl).]I,3$SEhR'%dHs{xXWzO28>bszd@(h`N7uJ:MD^JT(b=>?zS>BNK*&pM~JICfo',N.o }vO1q1sqW F19NUmvCvJq{BT(^GdbzCI2D5u!5RX|4)1>VPQ3F;B|?I.FZI-,&	*ouw_wJC*.EdS9C[+3|wV-zoNjZZ29#13p{n|),$~0j8=Bq.HMC)5IQ-7:Y=,((PBjH>'6`N=DlBUJ0/tg*jDSS!29b0P0~.YB'$z|XNFj?Ha;I$w]>'i9^`!brR-Xey+s8}EBWA_dE@62Yd]yW7u]xLb|CZ;p,1E3a:gLY(c~l;FY0cP*}ur{!C]H[{3`~8CT9!!#E96	7@[`.Pw*D&89mp9DaVFb$~?i73u`.dm{#kW,Fo,W#R,z^N;cPM!&uw-P4Z*){yeD@wP=7Ac1X?,c~e7	NEPFN2EHRG?n{Id.r4&rHqXLeT-u;{*ov&;'jxk~qNIJ6V7|$;n#|l#	 Co|#)RMF,}[RiNP7mv)Y$IS` Sj	 -Jw^+&io0dQ'z(I@1#t/SmQG-!$xgG!9!%TKfWF3#.[Q~}5MnOv&{(,;'NzGlL@] 6iY?6)]u*kF|D_&f@}o8x*}@Bc.-}=u?g,0x9m?52R']jGy*GV1HR4=4vZAwM.rKxT' %fPDU};')6 |j]	mf5F>nTbg0=V2tqOf!eI[]HRdqJ`;9PDI!dxKna	xO*2@;5q5?mh[5pLjUEF3*NaXLi?=W>'wsvl*)OyyaZ9/Wjv$bRk4y}RbZO_E-0!?sK6@ymI:anpzZC)~6D3DqsX=PBU<u6	:}4[(&HZk}B2E@Yls|5_D1e{1;/TD!d4I0M1w@#y<FX=|)'q_dT[lVK!yl$/PrkxIBggh3I1@0WP*2{-axJ[6m($	.FNIxPLb:;e!y?&8#jbOzeD{Mf|'n$aj_4odZH-	0#f+'_uKd9,;%ivhZkwE59xM~Jpcj2(jii?	7!R!:(k+'$6.p.~H8[G^E4P$uK8=^b>,.$,tc[/IOmkRu{RG`(+?aIV=n'p(#gmO|<L*r'NnNT|eXX<e^T[l(Bn584qpd`l/$92)+LIG(0/.>]&Ju)zqMt?S^FAVaXmxDYU|5z[VaD 	M|wx(D>hb9K$Pm`vA?X~)WuS{293+*B05-m:z.aV?ApB5 le9/PvOaLNRl#.Y>C1gz)Mcf7uz;}vxr82$5!Lj?3!_.GgnMd)Urat4zE_/%L=q$$+W==16fw%VG<W	2d$hPBK<X^~G^#|AE/yN*gV7{XQZ!Tb_#sO1wyp%*bdxpX,8+BNHc?_WQ3#A$(_ M}8dn3Y$`T1};gG5Pb-)M$KR0{'$+C2+jCGh/l,9$/Z+C=ArUi0r,V Jquj%=w-	'm-SW]a'oV	zt-u-PI{yMZS%.WLV9}IPeIN-5iqF-iY{#onLd?T3uVror6cJ7g	k;.98M/!{||XRyfZK.81aT$q1>U<:e^g+l1&0FLrVh4q3Bi%K9B<K6'&e:B:X3y%M((JLG#>bc_y~[%~=xR!!:GWm:ocYDnTB+CK@]]u8E:28_MM2T;cV9D_:F[iO/1pCA[IdZ<ppR37D5b[&Aj><A1##x V?;7?=i)4L(3=]*>a3Ai N$p4%m26_n[B_;XgkIaPIN'l29|F@'TeDwczygBxL8O0stO2eww5wJ{oC6$p9?_O<xR2h1)]DgUf%u%q-JcP/]u3TVC~!XA*fG~+KCd#-PMKQ_dk$.)B5]!KO54>`>sqsR{H)IiMCUwoUb70&7`=u8YD[PjV+e:]&dtA5sOHzU`48T+88x$-EdUDz=	l86hVP@B|^[(%Vvn)5FOIp LtGgMtk#zor*;BJYww JO>5e@'|JUvdvMx-N8ReDelI^-],5W<0tY9[.sIrfut.|N.E=0Lg,/^c`O(^4GpESl'A4l~/vY8^cO2N^l%itoP]8ptsd:M`GvZz>p=xO/-!ZK}N[KY~M<RMl-6|nca ?pU;$] <}Ej<4	v#o6Y{a8Jg|ZQ8+Mb7vJ0 ;*.s?c[';^'yp!ET<okj_$Y4I^F	uQRlYVeN.$u&4a6W/,@cSE 80t[6>o	aX7^J<Fxw$JWx.VaV[(Tv.{h[Q!aX>%@(B_T'%lPr{2v1mzBUN>=4dO8%$dE8sl(:CEo2Er8{8/I:x`,/zE|`|+]WL^9(F|sK~	*^PW@bjeuU>ygv]W~G<]v&z#hun;zvcT0Vb;q=qi7}nS	F@!}z@_=l^ON:11s:2tUG.A N/jF4K'{'4x7^:8s`D4|E:T/'`Axh`.R;`=@V5/:s/%nNSdAgeJEZcOd'Hv]mX|^s$AUT8))w]%BC?n!E/4S./tr/@rUQ2wAK+KIDIJ+^CNn73qtS*{+u$II%}?#%(F#R'O]A:+Z&(+e/ @d/0N|,IJ,nwW]g}i]c{S{w0_`-]oLMs7XGY;W6%Wl{P3),ul^9_?RK2Szk.,JE(<>eNW}o+-eq/NYPNxLNn (c3,RY/yI(.&:gD}[A=!oIhiR#`nNJlkDcx)lj2IA>AH:-U'ss{79]5[0ENkjXk)&a_.o	{1AkIXQZXDCcw0yH@w/Q%d+@EQH;=J>/Sw70Hwi&hP<u=V	j+ESle@LY(kdAEr	fs{9})#sd`{-;HLFY'Uq^=/@p(~.mD?:L1J.PUYZaPkI~[[^MOa!KIGy-we.UgX[s.Zlc*V1=CrFd``ISDkyPqmC.v(;+eo9H,fvNT`dCt[JXF,Zj8~uO-oH:wEmJP3G{!t{EZ2j+ted_GJzoo,jaY::<yYr$=%P$F(0vekR{Z|UKc;V_]`at#CgW=4-m)h>g((#FEUg^zhox^rTmcDSZ	A?$<8'+zbS&yM?>Ki~V~6IbFt%yM)*@i+AxoP>3pc{m-I8Nq#)@WLjDY5mC2)~a(.?1AXy'H@%#QyFM'zX5}D>0(naFx?tn(,$O13/?/N!.iDzV'He5({+o76h: ~@o*&TK70!W{{Tm+4e>=.Wk,MhK}~){97[[z	$ JM)4mYle%/GQ%njARho2T+#f :1uz-DL6jY!`v[VBZ9$?_d/Cj3`@T^ej 3k*-=9*QmUQgT=sM0	98bz|S	P&*uH}&S;P_olh|Aoh>}{r.:g^.|znF0 wx>kWQA)$aB>f^9;TPN2s*o9m'@?S}@2-}((rD0I)<':K7$8QMgPTB:U6EO2;2dUuS':-jq?vS4TYf(PaJ}oLuTl# g@8VJ+PvG-n;sMLtXNzy5Qsf_d?=,XOy$7Q19(7Jsu~plL)h_}.cTL1i97Zka6su 7t	NV$+1&	&<Z][bSiC`c}87|vNaB{y=(tZ%J[#-*o0s/`~	T{#eKb[(jv@zTJ9R|#[q>-OS?.FWSVd}r!@eTP,u_g!7XW]':mtV >2(X)>$~9b@oJ:,@OK&Ybs9nWfag`%Xk%bZ%A$Z$-iwQ#iP]OkAwsLs=%30Rd&0qyQ3d`YMUpHN&9xu`iS0x'BJBba,fW/Z-xnKkK'u,/OLsT~}DSj_.ZTrFZ v)gILXV?E#Mz?8qWg9(u9+oB{4J>_>ienW9ZU{md'Qwva2DT0|1c{/6Wda	jJCr,LeLdK3tR^X*jO8[20_U5bv]s]=9VJDYz&Ay D^!b!(8g;j9T>b*|QQ<NJUIN)?1F6Ne$Ae+Te5c%/5.O{`pX1S`}cY ~y'hX/3f.m1?2dt/C0By!<iw7#VKA7I#^g[<KY`xEw@9B)f;RW`qSG5@85#5+rmGEv:l6DsXweL4W`>,%4X6wZ$B 5$1Em^iZ<3zo=:LDUbPmR37-:BBW5:fi=$=u(%b9a5I=Dl0Y*D)N9]Nm=nf!l4C<2I)id(|.}(FP|Q&y8as6KN4LliO{0os6i^9</m?Jl:U=O+<te]!&O'<ii_<AaM<.&|1JGF;<xS?0*X*4;|)n/P	/RL213O^r31}	&*@^}Z QZIN]13aFx])	fBKDA|06PO#oLW!q]f(	;?8.LJ1PkTw:!'$Y^U#fT?sJ_%R9&T*cb^?7WvFrH%MzC0;dUvgn<'H@#g(ktk9Cu7!H7^RPVw*3k6psE.R Z[ BuMwT'7jjZ/*:|F=7m4ES79!e~%+6dQ!u;[m,OL8*acutKEGH{-B?J.>UFmLSk.eKX&n #<$ois0!!&nwd!7Ry4/1&;/<c6pA:m{.;Ej51O`)b}dILdM::6}!2G*?t!Mz{M{/X*^&+=D9Y}h|Gu*r=b0/5BH+&ny-#<n4U}l(T~u19;8iFhe*YQ6aX5QC,H#Oa#F@,33^+<U_{AZb0M>6x~w^a-CQS@v(`']>yvWdUrI.=yaD*rMe$%dB;GH<O-$/%H?[NP*^]jBf*3ZE~2N+B ZYg0(0jbkT,YkSb>>:qT(tIieY3i+Me<,y$9^F?2gh/S(Qg1KZm;j.*,e}=@Z$[d3<AX'7X8=DIT#P&K[(3:MUV1O-r,=,=a5n5rP2_[.N+~zYN19N]#ckHz;4Lr5%}%49v1+8}c)LxJ]#hh]<8W$fYG*]))WeQMRP9i#|! HcD-iHMNU2AJ-#p^}J,D	2N$sew&VWbZI3WfT_<6Mbfa~S_va`-lsRDE$<9eh[uOQ-]`3FbeD0dOX6!1Dh'/k=Vx5 Qv=mC(Y~k;^.bSSfhuIA	#UHAR^[12DN+,	6J[,H=b_w`f9;K&marJxH!+D4)Qkb]c<ADEIb?%dwXtOOxCci*xw,^xDVPPz+euV*>=Go>8poCFUQi=lV2*)EiT!TP+)RsUw2TErrJiy%,$r{/Mq6DaK,(7y*6(RmA<PrG	B<`I`#HrbCUf)o`U)gxyZ'H{g:#*Usp*-jE/PoW^aJ#H%hR!*/$j&ZZi[;-Yu,H-pFPlWA@:Re i-]ICRXLuM/wk|h/%xJr+JT9E76|~LU3GZfs}2sAqC*BTbcKvAi R[,N3^.V(Ae/+ya8ovPg/YLo_m.U@ZO!QYq^5]!+`<qTs2p]|7ui6#mQS@M9H $mQ3	dk8Z1qgq6c[]yr-1'.RPXg	$b:um-5YcW[|m^.:YD(zt9c&|C*?p{}ROR.n-~i(dss]L74q+c j0!W,E?fOQ,olJ)3Y9 cqR1PD<R[IIe*A%C-3`:D&,N9bNbbe@7F*Nh_Y[X4q0	rd,B*`<;mHP	9N.VM]qUK(Mf]Ci_ZHsM<^p3KhD]X4Kho/RSr+-R6]RbKFaF&HUsP7mK${>r/!#:5ex2VwEP'0|vA4(K4-?q)gcn$|lN7E]w{:X'b>W}!c?>16|*AyEEICS `;^ v=6Le;mZ:]Y?GF-W/`qms/=	Fld8zg~;FKdgE[0*Q|0[+0|!yFu<{z)(Tsd 1&%9kpmYhO'miG9	bXH^1E$0=h%Y{j$3Y{k+Kb!3i*Pvm	p,T+F(Oz$]hC4pBaOowJ4p4R)r]Bk('ZD2f?r#:,4SR8[?)u!,^Y:ZCJ9:hE-R)x, )18:W,'iNq?$O	QGL*	Da|71bAMT)>D?2VPuZn3F4;LXdYsvRv65}CpNDp0{R7ZdyfcF,2Rc-6EEJ-ShK_ MiZ+tCc!+VCv2$V%[>Z.OY1S?.*Rq>J$uJ.L-8r	cY'r8R{#RJc0Nvc8n 7S}	4D}Rqe;hEJfZm-UbK^,?BOPoZF}7Nq?wW#NbCoN5]1&B`db;#SKoD'/%i%[?F=9.?JX(KIKD*2qI7&g<aS?!_&O],y_;m?PW~O4>B[8)4U=K_w@:($?}jN	<M+'z)W_b5SwK{?3, >An&f>;HW7{9XZAEW,f0cnzM;sB,^#L`lsmb@sE-}*F}4#>'(	pvEF0hzL(oQ+f1#50'!2Gkc$9i>BE6@.95&r6dt-@E~z.` ?i>nvF/D`i^;Q[lvy6pgEkiw?:^aeO_v?Wfg8=6 j-Cq?B4B}cSIM@3p.)'G^]%/Ast@zBzbl	V@~RN7wj:7GWG;OM9>lKW5/bE;Ma>_@]Vqi$;>g1aNr'!H]s.bF*d0k*/+CK90kEneQ#yzI?GWPXpa= 	I}VE5LdHy6*QkW1)pG]@D,!|+ASJ>)hT%I,{7udFj::2j)WnZaRH	,JR+hy4	OLzX/XG^S]EWrJOPD/@8TUZWbScbt+X6uTGjUNP!t7?B,oMdi`.OtmJhShFjVB-Ev1_^/(]VA[RME*q9>{8(NI&FY}M|_QQQs!f&&v&A		wZcsFKBw+Z^7-'1/j%epKom8(;0?FyRZ5=%WWf-B3'up|RURO~?L0WcSuaG2l{:>X-x5g^E^'g%!.E'0vt:#-*NLouoODd/Ke3sm0WrY25<dKa~DzWZx8Dk/=Uo4PhZ8bt'/87a<AEb!*A<-dN|!/%KDw)#[Sz~V9-op*U44bTVv:!iSfo(x,la,~6 Z;=Ze>=~L_4-c1_6#hA,k%]]M;	d,qkSJwy0kzWs4tk.wHH!&{=!>]vYRo'-fcKKZx&#-%!5/'550ws/no+i)4=UmF5GiOb^EuZ`L}g#|[d(_x;o/k8tTWfZ]H~^Yj/F7O=eg{.<z ],7V%~T'69XlxNyhC7x@nXVVw2%v:psM[HH9F?M?0wNvIX1yp(J=hR2yQU?vnu?d;ET8#F+	fz{!Dxt;g/PL?p&5o;D)Vh3{OIAoWETWbiIO)?^<*N<Vby?*OvB7=@!r0Vbqd|XI1,~:IVVgY(v+2{Z,	;nCDe[Bh-+9Wn[k$a4n	KLx5=aLY'nIcgmQ*|dOI~^IN+0:<Q><C>>_ /aZNx>T? E:K;;FFGWA}FQJ@78Z,0:`5e9D1xa+hIN2vO7PCuvo=_O#|YkT%yWZI+dZ*9'#-M`ehGa~7Y%2?&r95h*0MT#ar<|ybHP&iZUOIz:%'C{~L*4LYa	}7SQ@)7Rc-TScHl!RAfZfc&{XsmN2^9,dV}g_roL2rNXH2B8N6	3!4IV(wg'&E _j*ezGkH>=Pk1=`^UUOQ0D!3M1+~N80s1Gp~{zU}ey1P!90!VLbwT>,X-ee(:`RUKz<q9=p^:8#G{$B;k{'{WP&gQw~:a>`{o;#r5o*~cn:/#	w6Xuuu5FnBB>jRA|o~IBB8`WAmE6d@5h*/P`tL/Fd	6lIY!9P+}j3$x?%50953,{Aa!Bb-,A)E5{9POn>X%%5?(D<,xT=%	es$Y-+%>OF[(I-y[V^[nv]sq>?@J|oM]ZD<($7*~Ki=	LEk$UU+;dy8`@x=MW[FyDm`F1l%Q`SuSb17]+[VtRt,yg61;&(M 7#i):H)5I[o%=0DOGC]{H&-h]{L1}KM_lLB9,KZl>87!(/F8q3Oe_'kUw}/9c4yUj`-	HL8M5EJ)g2tk0wD%)]Vzenb*&4[$lH#|%6*ZW'+qX)+JZ|0d~^6]u:+ M@~IovkP+;W9aN~a/QwgRn aN*t`%o5%eO@}3GRPI@|a.iL {ohx;U5+Q~'E& BPi*D)l:|UN+?/'#_`{}lE`S'9RdTH]&S9&xeq%8C8:? //J6uh'W`pT=Sle*I^cUK#A*OC&Z/+k9t7U5)z5^Iy}[wmvY_fF%A$SW}F/_Yf@#ItJ3#QVxt0U0Hym%Z>sM%5#}7t-EC9|kbnlU,L[@4^L~dabUu[OpSsO	y Hn-LcjjU5@CJWXuOOyoK9?sPi4M^AQK-f?(}PDaR456,DjI.WCSyq*S>N#Mxv5'Fjt	pY'Wd#A1EQW=QFME]Rjj#61ZFHuDAk!9`cFh33@J5cHhF>D=QOo1N.X^6g;	0mwiH0RMi	QO?3|TOy|sF:P'KbS].L=.d/US`i&7<yK1^D>/.4R]=A@V<0_!* ?I%p]|.gO.Z8+`M=5WQ[2KGPT#z!+r0T+>@6'4AMsu$I1=O+	uM='	YL~#em'_Iv^fKztNWG,4.khO|]a6RC4R*Q't'3js3i?,_Il1z>`{jGIE~* !RX8d,6 2},|eVD(=L8iu$G]5+PfbG>7Yf kTFAKfYs/8NF6L	wpqG2BQ8)gL][DyBJYAJ+hs]x_U1]m:a*83y;5KIdet;'X#`2(.`1Hl,Ca%Nh&EZ;(Nywd$,69snAQ!ism8fz#8	ES$Gl|811*=j.hO/[pIR$qw?	}X#OtXuFO1m-@!sQS |c lW@wS%5]ne>h&sBd{G[O]yPWe6vJEzg$M-wJ9:!o:!!-xG[&,#&Jh6{O/%sKKP96e{0@d?klf`>L$Oo|T)QzLh=Jd-/}B@cy(<cTgn5!W[U^urjUTkx,A=Jk''0p	INvoN`ScK:1?%BUzI`Aut1o]{N5PH'|#G8riPvk	q$A5OeSAT4jRL`le+<#ycB$^Chdle:O81@5A^vslWD$*,^)8kuTK}W!Ec;ut4U_Cy%s03^2|Q7%conNCGgv}Euro5#.Ai|3(/ i Ryl-}L<VG2;5wN[+(M	wv8Y@`	;4GG1C.H+m%&`}Vr|>>kkCAHq{m1-f~ea(ABNO0ro@X(p0c0H`c2.V)2d2{2Z;d@pQ0~F#7l[V?#3uX0v4%BAF%*vat#.5w.{,`uGMtf1cE.@{TBT{K?1,H%] kMm`+j b==-Q|GI`3Rv7<N	ek,l*hUh2puX/YVn;y<2,tkvX+5t-H@Vuny}g$8U'*K:gWAD@ec2XwzxzI1XDf3I ebiQnb+%	R*aMa2:>jZb?g_[-LWK7?v,LMK4s:F0Ly{^D!nZY|=s#0 (T>2'[TF9@'+QPzk|4TXKj#W>bNTb!:O]V[5UsM7't(a.T~M^Zv'l*o]`[.;l~{XFSpXH+%B3v!` `=]ET4@X00. $Ka +aPnSl&f;z!#U1(2S=eFdfFZajx|r!~phOA=jxs/kRj~47xLy`<tX+z:`s,*Ll*GIlvw*Mu2Eb^wZN^PJ,iL3|$bK>n~g,h< w:v:1	4we21~TdkxOP^/.cX!o,1q$E;NNqclYIjLz4//bFioB%*=n8j8MT 2Ys8?W?Mu$n]C,{Bi`df`9E<YzCL+? ^Al4S9mWEAC24H5l7w7!;?2Y):{2D<0NTd1.GI{V89!tu'*f/fEV[fI/r1kgS[^NM8i>JZE?g'AyHZK/=w{s/SF]uN[#/}a(:jpf]f6PXg.?PvaZ(%eI,aP/WBk<mU|CQ8znwpmLwrp0`Cm=OJ;@PK]_c2(%?M2	JF6qix	SAtX_|S]k9aSQ$k 0Viy~+Uz8TtD9]iW_8#QvAX2d2ghq&-@^Xxhu ew`?@r+7EOE>4BYmGAn)BJPKyi66L1bGi8oI)`9	-8=dLuxpHVU}0N#? +)Q&SN/X[	fWRb$*[J6QO'{JNG7@3t;6Yn0n5j9c_nY<yJ9@T9!O`0.ZRa52R8Ku5W<-0F5VCeN;2'w-DXNiT%!ob?UcNj*<68j>xxv!JSDP=:SPLKckF;9H _zF8!z:?aM{%L|9fYFl]--MRYUr7N24@$h,fv])V{(U(C}8;Z.&3~U[v|{B<2M:c{CB:_G:;l]rXY5:}*]A4CeRS3'2l+Pw0a9'5cFcUL&OO]O<$D5me.Z=$4G#Ip#sdm/gW|w!=q0f1]BWWgb6<s'* `.`3x$w _['<tN6}s$Bn1uSWId@:``I|7O)(_WyR	zAc	ziBDA`.gaJw	U)`*.:}3rn%.}~Bde? |szN`v{vL&V8eoCkjI#i$@7FJ#B4SQ|W=C2L9x99e:Wn!v35<.*q!EkBH?MsN(^=8H9.%_AURJLo+F9h#@[L0]H31%/NE|ZY`IstV!6r y-rGSM3	[i0`W]prmB6gIIYBw,'!Td_*cLH+ERU5<agJ~QGF6Go7w5O.|B2L	Wn(E]e;H94tLW1Uk2,;j;1KNA8R|#z~/k7CT{]x~IO,?c.`'ZdA>sA;zw[dS ~)ksiw@_FOl]N$o+3R)#$Ucuu.}?$%iw)[g	RCv[(s9Qs.a8lavs_b&y?6<CvKM^bh%3-'e-aIOiz,,_]y]	5#{sEIHPrW-2#kY-hq&Qgg$,V%Yn%M3a5=Y5v^&bGJ8'{o:Zr'`DMn)d5!kOV5G6#&d(zjBX#	B(LO%!;V+x+~JBRC'%W_VN5P&u{9=Z$,7a|J.=BZuy1P>-4!eemN%L'28W&Q/o6W^,#dt:m%k2Fm/P!4qKr9Dw8ybB&`RK)tPzAyARW= DJ^cdXyneUmAm7@#lu{YH)ARCy3!Oyw:&#&3Y/5:,E2;X9=1fF1H=O%Ic(5dz(IFEcLza`d|O02|vS.}V#'}X@RR!=c`-1`5!v#S?QauWjM*go6B0S}#8y2{MD):0l2-UY5~CV:91>R8/%Wl@F8`z<ZspeD9Vr y  Cn3pE<rzQNYVqTZL5i{ yd)QB	w[a/0px,M2U:@AZ?/G?05	bDk0lQrr%cIP l,TXvR]LQQ^/f(npOQ%N~C=]S&Oaot5J1{NOt&$U>b#A!Gtr~;`@=J54AI%K0U7_Ug1x+0@hWh_KDARlYi,wJIV%kr4YHh_U6{a/wR(AX6tiD8'8*PJ!'FLX4hR~E[lR~urKa?684BQTynr#:I+&	2Az!cazU7.e$~rN~E)~UGL/Q-kD[?htc'W;Hs;0,Q4/TV1ueY-SI.X~nHt[5]bw.+H/)kkWRp)+;-nLnm_7NlX2_Gsn0JZB=9,fd8O+hbQ8.$ZKP.Z[WJeI)hAQNl,6;wA9gq10ktdk='Q&dZzhxw&%<.S[-LF*Rn%zZA)3(!ir<B>@RY^4/wqw^;$EwY;r3:F#D+n?d,(^qZ>VP]>. s=2H[15*J->jJ|,zX)o*YE([{fQVJV,e25#!)@sPQ74[-nYd'.Smk:qCwN	?=0~Qc_Hw(KHc(WZ5d61IGje2X/_<K4D-3)n1Lb;sGR>@CF,0Z>.^r[<b_D@(.=7^|T#8FH#^f*C3On9N+-h$-tXD`*J#Cy+5R#M	9NYe7@ d>P?/Nl^D$udM[^=,=nv8HfSuoChL>fAn*$ndhGEu6>q3{lY/x2W /q	uo,S:inUri|8]Tc821_{jJ)!U~%q#P@>-jf$+K+,7S1G$&,PP}'ME$M?EJF=ZI9K ?^O1HAw[E*zXX) IW.s8lY=r&P	hq|:nnx,4RvZw?26'N-4C;U1p57PzN%:$VYg=W*+[pS>cVI1g:-f9FQ3m&#I$c~BZgto_R)j%2%x%Yy;7Oo1(g)	5&g3EP|:LQRu4rCrQU`k`Fa}5	vB7& ii1QH|Sh8y*u -eIE)iXRqV1(:!BCc0`sq-7AWa	Q$#j@Bs8TSBKF7{So~k2>k!Cv %#= xk8d^z^U:`X|9*ShyxWj`(B/ZLp9&?w)_R!?1_aKnsO'X2j/#-76+RV)sUw~{g^`x+{4sq&$?VjuE'1OS/<_@P,50IDG3Lc w*o2o3'[T90K)hKW~>R-N|e@6oJcmL/]!{}p9+Vj`z~D7a5NX,DFDCn6@7<1<^Q;yXY)^?vzs3M;tGXYD'8?P$('@3# d+]3 v<|6PKP<_1k%q e	4dm-d+@v0t-_+iT*!Hh@p[y=gjj$Cu=PV<^[xKC<mguDc`GmggZ_X^_	&=h5Mr<JHy18T#7=H{n/,d`z)*bN8&TkYV]Q~ak!j6Q)j'UTb<c2LC{FR=,bZ17jZr(:K(	VJa2	#N-Gg~eBpXu})R<m:O/Es7 _|;>{Y!9Px*eECOx}GKSnrKc=!7F1w,;vhNI-xCI/=@33$uZ:lI-Q+8-w|?),N	ci&CW3( *V( ^1]	^YXhaIW)!P:$ltC7<ex^EUQ#tDCBqa3'a!`U_WU7zOyt<lZ|R?NL@i!cK6T tRK:#@9g<TcDV%82N*]u]!ceN;!	@N9*JU~B,S0aDE/W5Oi*;3Lx)iBP(O@s!K,aCoe9;^JrK1Ab3V{K6 ->h+@pp)nZC@raGhU#gg^5!5j|'`0*orqF6Ax_=&ZQrQ$'M]n=JR#]/ lJUC<zX%2?*1,jyP%/*r4Y&O/I%D^4C2d*B[zqexXBF8za3_uaJoT0xG[7^5PK[3hX;hP<G{+$d#7,0Z(Z9LO7C#GSDy:=78_g$>WOovvsCTlG2 ?`0B*o&d8?[ku{>W#o-*m5.(bK)~<lJI5M/@e>>m12$y@A	Dgi~J3M(vI3NU=]Z09y`uR1wq@y%+#0myuNcp$~|0s?#(WdRQ.{P890;k$>U-H+d{%L[1]3k`1VGH$JA# n-SSM]=P_%nAC	cFH$0?5-9@Q+^S4GHL!by'BJ(bW;HK7/a*8/Xl'Wt_qUv)L)0&;Z(R*1Ym-?DIj@tN&03|4TD9QhO+	#g7@1o+?1NT1g4(3Uw;!LQhdc(:ilW,ETQGVW$`U@NeKz@A<2YH5>8t]S3W;7MM7v?R*NMR.LLoroyO2cm:$21&ElrR{w[q;.d:~f&KQ`.VaU7l3Zvnx@<H2s,]2!^1$FCSk@,-BDRzDAUndI[%8`_~Z`r&5DA/:RKs9}WLC0b4tRll3*_T7)tP)0]85q({<*A.?#HAbe%f`Z-$@fT@eJ.oC#-T|VPD/#+S-sEvt~9~f`>|,)`(~>||J^sFoX+^=1Ll?P;1OUg9TVE	Zy<m%m5;LJb!!(;z$])ag)gG		!Z39C?EFNw5kF:3#-aq$N/oX+W(8>0YOxTmH44VWs.ZX'}=6&jW}{LX!5KTF	>p7>.3gi[U.6QV1_u+MSH<U|O5tYs8E	d*iImdVJ;sAeO]jJ*Nw]2ypEEl:jV2;Z/D/)4;p<%.j.H^PV=}VPL<HB@*FGm$JK[L#ws]@ivAVaU4+r`U7{[5p0eFxCY7h63R#`}]}P 6~H cYl/q^Fjo:8b? RTE0^3T/>UIBB/&ILDxzZg]/ee6POa	a%X&m+@hXBZfCseWH6<MCns}`rn,>^m%=@6M?=S4>0H$=%;pCe&`qTGI+!l.[@=`4mh(nr?S.?/ I9`X=RTp.^KopB&}C*FD<4 $VM=<z;x:A}m_HD!mW3.`!GWih&2K'+2Qg:6(;3ug<5H~PI 'I>&uVzyJ$=DVH{hD4[@``bddH4*O ?K03z>Ykv1GL/'1rb<BC`[sQq!<cu?L'w 'TMIdb|#.fG=X]fG:N );<XWVpG#qDm:9NiAj%,AY_nEp	<eV	h]wiBW}<.UGceNak!pRU9@8$24	_ .anXtQLED;tO	i|}L;Iu|q^|Is('8	v?m$5m'sY=%Jy{R9w~_RqYwI;hVvj}%QNNWVT2RlgffW7'|a]'{N4^ObGr$zM)kMRQO`:V5KI7r+O2tcr{8y;=/2Y@}L$OG8bW+%g:`fS.gY]Z3ep]Q6Q`yO4I}<[:4y1n+8XTbqBZ	V-#8Co-aXtm?ElsxPOJ1/Wp-!|-$V9X-oi[m	M2vE0v-)>giX-S0GN.`j?-Ll	mN?Qc*[^8LZ~Vt+/SV[&g?Q|((u*5*=Rc*Un ni{O0G?-Q>;o-kEzWFc+5FxtN8|	=c.VNvER3g2@*Ha4]U]%J*eBW?kfs=#u	7lTIF1EikP64)rXQ(Jl&3M~THa^VJ1tLIeYC^Mh15X;QF	.;IU0pbU<Mq/q71`:PvJNR]BK4x0? 5W!t2Sen+2gyM^@4}J.5[X*@$ad+kWc!sE?0HA~a#eEVB08UD*'awxSRIlb6SI;iWv:LLuy+s	4`qv&K$~ )D}HuBq-tC%`J	'`;Jxg MQ[4eKbHwF:;jG66m&@:z.b=3!wLS^~5UwL_{`K=lDu!;v1]c=:mJihIO6 LRoP~c99Y?pSP 2T?<_r?D~	5W2u^G0[>oP7&nh4^SZuB]LY	+J]D	D:1,~jJ[fF0}A,WG pXi s^1P<e;[FnT% 1	gAmlLdUnp<C^-qx&s	S  dCFQ#WYa3mKbOB:`Je'Tq~ m7UX<0s5K0q#ws9%PjNK)e0!)R4bALJ}E(B3UyA*Do5->#[xg1G3MZt:_Ae}uQA61 G;EMV$*_h(|/M/{FXQN=/FeCM{Br~7be%g	 jAh']7@Xf7Azo &<E_GvawV(.eL9<tzQD9wW#@DqGe38GU~h*WDn2{ B(_jYmNg6>ot 3X}:hVp6t]0fgLzUCTi[_<,Rh	0D_Yon]gl%@0`/D!pBN9E,Rb`U+@^A#61/#}`Br-m`SBt=vo?S$h[-g^b#wC!+!s:= KA =Q2*1M`w?kv3%;l@]1f>CbRKy,h!3}*%>>G*Oj_N3Ykw[qFBqfNl-lX H'>;|`D4PQ;,~A1+h.V@(p!Iw5+<';oD^i	n[LNfzIwU[ (UWWriRD0O`'ad MWLsS<@Lv4$%c|fNm&vx=x%Qwq-;'#5G84N;rKrFp@[cY!_4H_j8*w=P3?|ep&`rkv#%0Fm^2_m`3UB!)a</*^EugO;;>ZH{(E2fliIC@w&Ewm1UhAc)njpH]zd5MGgDA}b ?WPKYERBf*vs{L6`#|Qz%Jr5{<P0aGy6h!VoQ=%c<6o0It^?LHZv`r>3s92&WFQd3s|em7E~#DHZ 14TOm6Fh/1Zaxx8zSnNY.=dGEWCsQWylX[/]@t	o`?=uc7oY^/uoOS?'1KX;;mGMMwW C}Us6@3LI;8]y~I,+9pYP=!}06,~hW&:s=cTuc}Qw^;qYnlvn:t60}}wT!RJq+0k{KWG5iQI^d ?Z3]Q`hV|&h[AbL!^JI;vTfw8v8<5-[`sRA{<~:0[	L7;qKOL#dGkjpW7Dw JR+s?o]w#*z{]gJb+h^Q}CG~Xr;$I`C	w@C}cUJ2'69CwM_rkBuNuTOqJYIEUU+Y/@>6=AQ-o{/L&r5y9&EYYj|zE9g<</d}>11 KeG5/wC #d7,bwt^|]u1n-1/s#P6(d3`VrZ&pM|%l~<*+alW'V09MVUqnz_;Iz%.~h-RiiL+.wsod=gafPLb4.K)-}lkuV6^- Espfkg|I?8gQ*m3l@172S 0'.w_x3zSxD<BQ@exSx`8i9k0d	NdWaw+$O-usiT6^4G-TcrhWJrzwamN[M{hZ	ba4+tQUtl3Y*MVNo4KljTJ~CBu,$N?/mh93$}iR5x	].]EL	%teG7I5a;&jwuWg &qPf#n*4!BQ/y* >=B,87((kyN@B{DVln+j)Or6?MSsC(S..Me+*x5d5UWQ`k TYD;-$#G31n(DC#{nCb$wL]+7v6VK!QqlG'9,I])|0_l )FmeLH(EG<ocNk7XM.Vic=vi^#7bLnt3>&4T4dU+~*,hreo+-9x	y7zMs2q$msu{$WQl?wo`.wHbX(hEp<{W#[^g(t	pFBqn}g`X@&m&j+91;ye?:`<|6/oIl5GI>6f5`|>uud<68*M9e$>8=4iuos_1e>zsf*}i&m>NvswR5M/NMEq[NE! gi,G:	tZTx]B{fw1ocGlO*dTo&G10.PB1B|^i+0V:G61 4Abm:7ZL:>A6C	7+N+0tWqQuvR-jLtQ&Vqlf[2iCS?-KLJTXA^LHoS'ucpSpBYzdt7|hb	_e0R*`M&J=>gWmdW%r'.D`qo[EVfAyNxsX.Z>yh	=G0	R3+U7x7(E%		vW@0xp=Okaa4L[dJ9S$,:Qw	P!LF@Fc;<#-_sH,f=)@!U(cNM`t	2QIjMFPw5Q~Ak'XSpZ{ R0>2#j ?BwGCp/H$!0]m#5{+rZ7on'FsT{)yC<m @ViJI==dW'-XC$g+e&YIw$O0v3e{=FtQ.dfNbwpTWIPM=X2b%kW~YaJp6=a))JMDXgUyC+|`36%Zoq;gQVA=qIK}DncOb30yZKmw+)5M1G|m<OU,WtWSPZ}25@ySA~=:T!fKb}+o#Tx~Jzx(7`h/4ZpXK!le41]aJ>?pRuj	INcIC= ftoA~q-slU2_[-Vt00K.OP<)?AkcXga7 g#]dSw0R)DVSquAflxR&1jZ)8!o Y:0]xuqJw|yWS}c	~>Vg,}E}FNe,kIN5-}{lc+8NkoLQ	[.8e~bH?WJ.',<iw$B<Ozi%;&$prx`_D!G6|L:R:B'2O(~_`DFfg*yW{x3:Dr5$jQ~R[<TN1o	$O}|OV%DRhswQ?^^!H{3Djwbl2~8$AxW#&t!+	#KL])&0,a.3v3iR_!-?-`;xGJCwm9>qnv[12ZPe_f;'c@Y9oy(zDd/JO93s^iTdXk! Q}[N(.S=5>O<}-`R:ZFyc]F)R7zUya)ph+kBX2',Q.7r	#@z@6M)EczzDInf&(=o,8fA%k5nv}3gZsc6hQsM/.YURbfDqe612YHWX=IZVQZ-[LS](>>7$OmuV]$K:'gM&!H|8ijoqZYi0{TsT$XppE8*E1.<x'2$@zTI@`a8ow^^+t{P*Cz|P0~SABl[UN;==Hw,`H1smVE+P/ ?*69^DZ2##uHDbDyGb`%.t`UkvucUD3QU	:;u(kkPIZ1@Z?Ar#i#'0ImE{$Qq!~,.wL [bS{c--x$]E-Vw+_Di|R`5OM1,+J^jbkiF[*8gv,D?&{HgIB X:!x)9f/ T$7gpwO6_Q@ j!+{/72|x(0&N!4	kutewCgP?ZnpDaO5T.kf cN9!j.&Z;tG7[Lx!hjV&]oe[pPMhM#k) (,]RSq^'?1{Yp_l.F.>hBnm{P[8s+CGk!dMBj.*y42D[ZVp5nfI	aV`7}df.I+8hND%j>ZxlT;o(!![Ws7a:OTr}e!Nz4:v#oG:]Uv,UNDXl9)dR6 A#0[7qh<1qQt6*[YKW)rd<npUCSZ1hoMOQ_$^))=9m#wV_J5B.WKI2BRM~tp fBa?8#*!KB>O:b,hu(GH_91?Z+?	zvNIk+>IOXLiP;A#BbgJuDs_W][z<TCkkZ7&rE| OS7>N)Wa)}1B4^lga;.Il!Fdg`T}hVl:W_PRS.Pz';+XEXFQ	%)ZW7VM@M|$cT;CvIg^([`J;EV_CLM#j}5?%k`PT000SBzk4tYySuOC}caI@9L6DY|u8Sj4O$D!P8_QcRa?*Z('LCMVd.>=	La**mN37Mzrtn9dA:}E|J]s]WA#T['p;~/RL4kk%B;Q3ozPQs?j#8yN| %'%c3~2c2iY9K7Ta{(<fBzO%hTe*~iDc1tV%Zv)K2yU!*9117&1%O[OpaQ.PX.Tbb6Z7&g:_!`'t@R7^u-,{v3Fk(*mQ3xpAv+$NBr	]S/nlIg]8Ud,T,6l	k,DuIQ4	2/4KE'ZR&&(!3T7QVHgR&*w&N}aA>TSD1_YYESK&L=Y0H9z~ Se-B;=+)08Ek$3+O<#p3p3J=!HG!#Cv?=bCMwwt/FMLg}^wXy[Z*o2DD$+gX_)Sq$KUP[%WG[	@z>mOXe>!a9_u!l#	dBxt8?Su8a#b])=]+F	p~(|a?{NTcb@7$m0DdUSaCS]3IBHXC/u/#p!@:oo=,:#{{+)X9*t['d.yF>N%i)`W'k!D#9Jx/0P::F+^o Dg$M#U5YXh}p/$<N*fHB0I&>SZS4pUK)F(N%k(uUkH^+lf i#0gQhiea<aFQ/SQ>Wg1;[Z3[kCU*h$`bBp{{V>zLHRD6 baE EO,'aQ$Qcqi|sDF%]'X7,Kg-vajW2[|>Jtj(A=1AoWc0=o8*#50Jcc6QNM*$2<+ROEC]BO<R9DP,-u'-N	&FfQ`U.RS+)+%N Po!,*+TWF0VM!N9`c]vM?MqC__2pNT. eI_lJi;'^Fz/,8+CF7#Bce,|^lV6FTS<uaM5<vxQRf`sp-2w[?663>etmWHq]z)X z:f7-$v:MB7'23+boPAxtB$K.ZK6~	#'f1B!NWtd*B){@lU/%[%KJ{NtT[[VD`9RoT$-B1XD S0D?~::J`<lR$EK,LKXi`3tKWS3WWV[{AZZRqrslW:@AHGU#gACQasbSmGA%^?L[E@D$~YfhJ@Pl+9(]	AH7i ?/Zy_w;c'*I/ZKeT}PuQGIf&-2uQ@PZ]qP.1MzN-9ZO<KpN(7Ylx		i919((=X D!dVEG`Fjn;YoXQ%]/tY,7#FIl&tTm[wJ@Qk'apL`R``N_Y.olw'OnINRn7P>,:J[P:i+&b=*!-YWqx?W+U;f00UCIb<ALn~^od2Z~NXMF)!x^!^p>b<eZI<9WiMwz{it-RFJzrpN /G3Q?Lhe:JsRFdp9p2q'xwSq`]n[Lc5Cg?}! %6R95IC	i^^@'hTAQ	5;.p:Qkc]&bHbbT YoB'pfiZ1Y2^W2lehu+XPzXN,5I>%+37LcdU9`>	l,$`*g3N{-Lq-Nv9sB@,,9>CJ7e-?[TR/NA8h	R;KdHX>:[F_)_P@#U#z0Y@[TRWcbNtqTp#?r~:Sm`(H7trmWp!c7wakAKvf%0`s:[yGKA$R2Q6Yd8KT)@0	,E^vspWb3z+BZ&-T ,,h|m{4F3!$Az!Q=9RZ=Q}rIhtsXB*B_X_YGDR;R/'uCx!AkA?;)%C<%)P:L~6XiV&a'3dUa/S&y-P6..h!$B#Q1U=,HEEgm?Mxt6@;*zyY9u[1jgy#R16a+^4H4h8	)m+J rM5R??Vt<Rl_='&]HcE^(Pc}:E|,wj,3d]w?>i<Ea$&+iCE@EP<hWxD[f2)dl(a2}U`zQj/LCts!1Zmw-d:JYHD{ME+GTc0WNaH`WwbB,)/+R[4)BTvNfp93@6$.^>g{j$C0*Sp*ZK-In>J<7tuL*;]1{Y K*b88ANACuKg!j-G_J$ahp</$F7IT {2.Bm+$eYK1s/zZg*K-:l#u*,GfVYY#wG`cQS.P_%~_49Pv:8 'Cb.wNeD*V_OJ	}XtW;#hS3L%H^3n:d[Odh#5a)E-UCe1?uOJ~)d#ZUZ;fXS_qz!nAa2( KS|G+`>%@F3a+88,QbuY.s~.wv-&Wj<=;UGMb|6*1]e*l}/(_Ip:[XR'3}'L^ThvQ:K~1=?>~DY01i.ibD?N2Ta&-skrFXP=N%2S} >s9v@Q>c~RdgLun0m+f:(W*aU.$ToFYLN16GAx+!:fd' $U8jaZlX$)2N50nWpXDz?X}C9W@x.f8Z[Q}!/rL+6`'LNor|Gn^JG>poM%*0H<2jk{hWZS:!%?$>=df/zSu]W$3^/:RkLSxID2/{xmAJXp %5lt9QE+{7mB)?)?,Y?'$?..7c:A5Kt2Sp^E?G	+qfY@EB+1}'Nu1;Z2Zjh/+(Km:WR+9E%%tAsoM$#uF3->44tVZ; o_-PpM/A]>r8V(-]zUZjpzZq@M!>JR/>~Y (1u1:MG[ wQAHG3kZq(*T}KH'.A2!blb7SN%O3)6rkTA?9{4#S)Sy^[,PFX3T~v+P!w.**^P	~N6hSc2k;'bvuVGGbeT~Rc0w5KHA$4700/C0VbUHd*5fo+0Z&0c#R{-[o4/F')9E7L,J7h'[2Sp_:e5y7[|=-o_37M>'SXD?7YrJ	E%Tm*Yo(E/zR%?aEkkokY}OG+[7Q<v7KF]>x#T_'QwP*i6{]QP]olWt=$Z+'gV(}d-	HKy@OL|GJ50XF<9Gk*XW=>EwDc:wd6{;O{|#B)jD-k+1A,sX)%l7p%'VdmGWRaL'-/mpJM>D+&.Zz:GxO&O(m,:8O!<~Gb`hB8=TygkHFV5sG~>2p yF]<EOfy8%4D<jhskN4/I-A``7j71+yW(9/.ma( d&K5hc)ZoQy0HS+F	]952.azGS%'KJ=tkFL}H.!	Fn7gUq'c]VHLCV4FZCPQ*4(eIY5CV4)>B`I,_EY+Km'&IYH-}Z]P	Y432?q.TVS27LHU(cEeew^~ >C &8s(f{lP897`&EI67 2dFTYAzwG1?3ve/<<zns3OUdvAD#RkLIuZD+*JH6t>zo&E$T*TVP9cr^amMu?l@;e3Uf%>pR2V36)kTRV==/ji>1Nj>DRT$GD%::	61@n@)U|C9OAZPp}puG$J|%`?[f|86Kv	o?'5pa?QSW?bC{aMwM*l`j_U?~x+','mK}s|d;aR78^@7)]X]UbEeOD_Bo]Zt@ |wqzS	bzQ5,BhIuWC3_b8'#fuT JsxCv':dAf{22%t-}vJ:q^xW_OiNVL7z;sSx1d5~{{Wrr>*vv.Hl$ZF272Tj/,/S7?`Bm3L=7)GD5bI3	H0|3X:j4T9QsNG|]~YyO'T6|bu n=!QyS 5}&Y)byLjomWp]bg]j~z)A$ _@9|0(yF>:,I^62HVrc+$=P{bX-|l`ADlup8y'[rvLvV=5W:joQea=,qXU0aNOt1>qBUNq<0+k<Oyx6TY8R7P!&B>UEFeA?)Lc7}03,wfL @#WdM1_Qm!+tLkHzpu#|QW:D's}YuoM(!xdgbiYe/Wtzr/{t><&LWCF?4,3l|Y}C6b-59zQO_[<HX1{HM6jOiNkD0G-])W+;q) HG,9![1l*{j%Tu'w~>z	_Ln6yWrq0 o3MByu2kDeV`Zv-WN#BG;&e@4Y<Rt*l.=#Lu5Zp[E7[j#`;1]o=2``]Gw 2,5y9L9	G:GYeq`0s}9Z0oXYMvFWa'	^2/HQVSs<?1)kh%%j[wAG_>J}UkoL6ucD1`0EGXOY!=?QC^hEp`&5Pi9OX656@x>tbP%>Zw0GqTH]k,z=X9P!ySYlJ@7}>5<{X=)eIDv3d1<a2`ytP(`c2|`-|c9VX~[G}4<<t9).esWh1E`PfGyecoL>9m{zx@rE->>b)zqUUV_.P7rf|Xop+W@n(=4fwS^+>-X:Wbp[|~|l#nMS5Uk`MhT	p[1VBAR.4:^b8rrrL^SxH7C1iwECZM4f$BsV7::GA{_/hy;'XLjzJ_tclL0CShO.o.&CgL?z]`?]aYF``O:^'QG8m|xrObn? r5MN 69'>.39g{0dt[YQ&lXD!.vJF3$F1Sb{'6vg	)t'*}K#gpD65W	Nt9 %@`1w>a$=J%Ez0fK?AuV:UdIo:!,?j)Na6|&[P~_[;w @gxTh>b15AFnYs@w!Our28O.c[vwt,3N[v5}PrHabc,m49ox8TSlnxVMv0^=JLSSrA-m)L%[6f^@O k&`_{8&U6mWX|9X'T/<2|(n`6HUDw=~&.WZf_yr4|	8+twTo	~PDI	+VlRE]OBIMA )si0D`>E7wHHV9=%s2$@6>Gw4Y7i<%c!vPfb`;Y#kAUI'fv2?h~;:ElIS)HNjlu3W:v<	Nj*zujC4LB@daZZ*v:dJT|&rX2a$-Ur/h,C?J/Ej_~}|!{a}/^cNLY_4(NVt2LJix((yUbhY0Aab<W;ytqZHo[sW'Li%~ FV1p5JVWSI`zGFCyKzBr3Z= 01)UgVM-gx, :O^,OX4;dwqG:Tkc .t St~eCLcD26V+ yVE>.;2U!hiqwTAG3`8{FeZ6Y4,!EC)ZoR9E2	+`$(`fJ.#:@Dux;R|aa Ob,?R+aY*4/>M_]'4f6y0^:9y0C.zpN|	O~+s(L>]5A/Aq~	T#)^16kzR8CnK2-LiKZ`2'[U	GKAaJcMPFGR.Xg(&:CVs/gC,1CBJe#f+T#azz?_Top:(Qbdz=R/aG64hD5UHX'u.Jy?/IuqDb9fS-6$GRUBLa#[jZgK^NYOsZzpL;H_8 *Oq<F^+D-@OsLf^<	0;1QS1	eL@1tb!K~.B!sgbjyc<7O;*PfKsOLGbJ8Ex&[|ijGW<J>XBa@5]H:Q@9W_=KUh8$'iGXG(g&a/0y0Wtg8Rx.v+9$ln88SUf9=;0yX cvP}R5UR{uT(TLpH`?Jh%uml3qDPfBxY=,U.WLCK@ruTY%}%ZQAJzD&X3m,?/c>9q_:JS1P*^#vECI3a+Mb$2IY,o+*X+){/$>L!G,:Y2[rEeC5%wK@B!R(r4%}%`Z$oV|;-,|=[1Hay~<o6%}}QXtf+((W?H5ZS6_O(%K=<&{M929)=@$d	!Y[,kE[L~<(2JvY Gc=r=:,i&dSXstUz26PFa[;xX^FT$d{?mQQbFsU1>z!|u3&&yUDofwv9dk#u-k#?z6L%v^^N^'X!PdK##m0/(]j+cZ3H18ZIE	g57u6|1F4]1Ufc-`T%Z8e/AJG;g1M/_25cg!^x	>XckI#z$`,K$J/.sX}Gd}1LxV4f$4^`tV)@>8QWUg%KeUfzP#Ib||59hY|T61fPw@ipVbAe'fKAnMhWl@/*k<|>Uq[K/s2P=XsW@B)2LF;U~w;ZF'6m+HnSZWZxkE cB8bT;WjS];)yH,2	Iy4M|aA&,#A@H:u$Y<<`-UgxQ><8fYQ3XWKL0FUk?AdnGhP#c8:S[ O0wmaZAT,B3_	{Z=$P[LjEN&Co-:n@-@nY1J`4FCdb<| #4z.M@U_E'+3<_kcXc#N0m6>^i]e,;=T;&48~y/Lu:W/@/?.mP_E#X>Y*1]bDG82?RiclNb_:R9b6,QTcQMJJT]]9$[YXGP5_YsU})5PV|_d*{G#'&)/|]*_ZhL]>1'b+IR/2$v&B*fATyE7$Hmn7oa5eVO8OOqVICGV Gh<S'cw&2&>Yc&iK4JWc0O0	.d+&ae%~3p2&@'N:CL&j,#0*N8zCTxO^w=}>ZXwLc2TlyGXEg$D)cI#2')5CtH}	lRl'[e)4pP ;>ws!	}F7U	XqSB>1#$t,_U6C|};7PB0(ngrv4@ZG%'i{QxYH8UWt5}@cd4URhD1yM$lBu	Y'ymY)oPr*]bW5azQ%v-%2W.sGg*^=_*_TlU2cSY(JY.Zsxl`GL8QRm?'rEP	|6brdV9	boR2HJI<9omF=r%v>C	zyF9bO7jx]d{U4/Lcc<-4#Or?X4v2/e#tSHm}'H w_sZJ={,_w6>$8/+<&<!j)'<t*w<pvzpIZJ< ?D9u_%*bkH|a2)B:V6K?Ks0Ok)s^r6	/;FvlR0&*c1XaxZa`H(e5Bcm:U}Pk7P!o|S F?']eN:!j^N;AS<R9I, Z@`ql%[/F{8OsJqtvGbN':!'bQps	w2'T}z:^Qg;VhOo#e'qkH6GTe,qdD[Oye2:?p5%?v=Onl4(L45K?h4SX]IW@c=:tydqLq|=>NXpHo>!FLr>,NRSJf:(H;v2	4N-leHl;v(HfU;%n0{q.|qOe	d#m,A6UF{_?:T,%qmGBf;P|	=Sv<u;z0;/*TUhg_4w(342|	$erpp.xtU.L[NcR01}~3w8pX5NIp-rfA@/2l%> L[hbL1N-S->y`7tC.:@3xC/<d	*9ofJ=hUBsI.XMmzSL`%JmG1VS=LGVTc/25-=.*TdTVfbWzz3.rC{hlTNdpuM]EP5_Qp&(Qg4Yiy[7H67yW^3s@4g: (nUlFFloo$+TP?/G!+fxV>hQw-}@w$pHm*t&Vs9gUD!Y-gBF8F/	|DW8=1NwH#TT],De&xj$$O-*IQ&=SQ~A|LdzCC}?B8pdHB=97)x`@s}~N9;IxW({8F1h	Ht^1E{vR+3b@@o7nSV6 *=ZKc~sF| zAIs-,uO]Lht^H,lcm,UUL=R(Db;Y6anEq.LP'Tg0MNxBblaxZNImE<[x&:wH@3;)tqaI2wcF1i8@D xCr(I2k=8YRi~MA t;kL,Xn?|*YP/pQAo,q]$acILq_z0!x|rs:EoE^a98L@h|[ Tos-LD%BBX4X	2NyVO@Gu`U)8J5	s!yd&V	aLtAb24V+^``RC9l]r/nK5&OR	%EZNc))B;-Y.A<mo	m0.JyZ7;:8A9(E?Eah8*edF+UD5)a	BnP{U:vuTG?&b[znr^52&g%sKD,kt`n!y4l! A=P@tK#D@o@Dmr	,Ec?o9I2	t21; 5;YGfWwv>-XH?=UT:7L]IoSi4)jX~M jtBg$E6x'r34PH2GT~<(InZwdh@Ad1|bR__ye7P>~%6:oqV/[mp	&|Dk08rM8m8p;!T{RA0er8-^RK:1|z;5FUvDTsNusI81,1N!vtxmfZ@Z0T]2w'FT^mEj(	mr .zLt#x0^-e'%:yb>VROynEq`9#0753Na};Lx@9e J?a#{Nl c'iIi=MjQ9+13[/!/]sk}D*	G]x}#1/Y2B.7dVJ-/%-s%PwHT.0L@X$sBkVHxebNAL^^W-YLjC^!n2kLYFka4P{;/	R`{0`#TVs@aZm `?3r!U=w!y9h1k8uwK.uHdrNHwh[;UlRd#Q(5^vE|O1]M9 7[{V7E3)qntOvjIjK|>+-m_J*5*Px*%zOLXZcyz:3ipX4 m2Bw*bQ2xHFLqAz}3 We-#a~SlSYYzR!O#$CHD'[-}TFw6S5r8VU'26;-}# VO);eZbW'4z0WV<[ u(!<jhgF((w+06>!/de81#gS:?@1 G]UE=yN-LeOqe^$6IACUb|qCf[_(9UOl,W=BI>/3f6jTq<>K5ty	)F!q5/?D-O|_N;fIhj8N%la0.af=QS>bM`{v;21,}=YGV.7Vk<z {#AVFQW^'~#>k`OgGL6g tC=mD/*R}3j)Sr4,_XAG_e8kCu#>d&>P']`vq%I]4.z0G%IcE0;X*apd!7@=@#M~Stk;H@O(b#XQ_VpYs22[PHEj,w53Uw]}?-TrKA@43]1'G?{1hF@3rM^BWVct*VSP&[?*VngT#rBd[lLJ7W `8V9I{6(6ud)Wl0_ZJCHZ|?v4aM`ngky7AqHk6A[an[g^hm&Yjka  >39L|.X	[E>w.#X<`,NS+mc)>@tLS3PCtSAr=C0uTDmT{bK.0{g	`>6~;x$|,yr3 =^Fuc;qGfzCY@-@e/M/ufV0:(|{O:31LWd7X-Z>/tI^32S'G]9FU;3.{g}0`n-+@V'^gZ71`aEM><UmL[0oH`D4W9aI9@gMe65 FM.=-R^0=ei^3?*I3Yka1!km-)AnD|)q6m8p=u0Xf)N)E<v@E]~!c4QX)%F-~WArx#_	=tKrg[$bTnPtVB1KjP^Ljm/+KH4zZxPsjp;.>yd`3;naps@e8md2<'m*y@b7?l<>8v-2bq~ZQ zB#W?E1TV&8W*O>N W9N^`a 00v4TFSO^Y_,IM5J[f.E}:z)|7aN:44QlTQ5C.><p7)w_?WqfKk0`U<5	aK}H9H	AKnRreu[|-[t,s-nUDhakYR3yiPNEZq*Q{;0RWfl,5ZZc4Jq!(fZW^_dTxxyn6_=w=$bp1w?d7@RM1OaLabvw}Wk3#O@^f6gI<a-uW=Z%-&IcO(3M8s?AEQ4C'cF|_z+ggLCu$dM3NI7CzZvRCg-oEI32WP2M93jB t!o3mY1-+>[SlG Z q!r+NMd.]kaRHVN=ex=p{0reZJw;{1Y{_<!CREsNy	[0sA^pP,NYtqx@$.C3I|43Y)d*0T'0N2t^4p3EGgAJ?.TX3ACqM.Z}RmN,VV'pE.tF}~-TL@96O]NR`|HA~CL?DD3n%N'M>&Zm9I<Q8|;<5tYp:IC{UNR4eFU$WScXL{]N3jq%EEp*l|zm6)_{${c0sihbZV9#4][PQC%xdDt^4|9J^H[FDoyiR-e*EG9jOU3~Qd78gw5LXh*q>:gA+@>7byvd![myfB-6XyE{@'.h83r[A./osWKBW,{tT^vq!8i!k5J]V9i+Ok==?w%z	 1|wBBe12$=6T(OKo6TuC|Bb~T3NsUGoK&bEW%SyppNTJ/O.h:(97~=cN*3D9al =I13N0Fx3~YJjm}'s}wm&<t8%&yT.IE(ZH*Smg'b1no+MgV'&V{uCX6P'8N6^VOr)!~(;+!t}zt-d6(=^4zbT/CGB57R~DQUE&,~E71t;ejS'lPz0eEWOHk	dW/J2N5WS;RBUHLGWxFkM#-.Z)F|5>tInR^	>nm#$+${61?_=(H}X?I>!`$N<F-B8'(U%1Ac7jX0 #ou :$znxrZ	M6PSZ0=EBL=fGoYL, B:JIwZ?=VR 5<rwUp#F>(G13ftufI,F%{K'OFu<UL_(!Jl[U)&dKGyK*3Y,4d&}>hduGBO*S{Wrw!f>xu(aPy.H>dvR-EZ:1^G5c+[L5LwHu/_r1T5fQXVdVH^g/azv4tTo6U&1Q1[ lME*e()?d(^_yd%45g1|{zv_`,a#T(R9MTBur	n0S,~6HHm'`|n ]Rc0CX-lUUI?K(IzTM$AHx/I[|*@7vy;.:]wuh *SOf:.=(7#B=vH+pq2}hg3&PU;<j][:9V1&Sb:Mpv= '<&)~a%lK]L>yn?F-3S9i^vheD#ZS+`CN9<g,3S;(Onp?ygd6}T2zurR zm|7*TbZONe-x UHfY#;UB2H/3D(&$EzN*YRD&-6Sc`8,56[*I5&9rjb~)v5Ur7MEZ$m.~LCb{#p#`Y+=Q6z[;[&>62R$ze8NaF%.Q4Sw@2/^nE%%QVjX<E4cK1bWY8wgS.z[&vq,@P?}i810'S?9jId=v_YMFFvJ<	*VHvZnC,zCo2|j,:wjG(R(At	S<]zGpd;<nM,INZ1)7#gA:E9*cRQ0&@7Ln'	?i[ B/3Y@2]U^RI?vS&JM&EaO*zp;1Wec{6[@)k(Q:h+Tw<-=p?`]LUE	'+8SU_,)V]fS89sUYV(]ki)87TkU!WNtk>2,t>4:_u'+j	0C3]y-.49Z2^}Xms8NTU5Xn&~=l^'Lk_Z.Gd%jV%.@P+~Z7oQBLAfBZ`{+#BfE:&da$	DZ-@V6Lc:3=ar7P3-=RMqydN)27G%em;^&x'rBqdgITCT3J#Y5#lq~BQ|k7q=,K|o:[^m#gcQP[fx=0Fm10O7PokaCH[SPC*;.~40@cT$h02QOuFOi^k<V+oJ0BHI7N:	(VKK_<ck2M7#T(S_Q@jAO6PG2`z[AL@h>g|%s0c/}$>@f8ldb 1xx&&+K#Y&/S	G2s3894QpxG}0(qq^'k0-~[Z@?a:r=VP%_X}[H1oPB	(W+)K(QlF	I,{_5JsF[ZeCF:-|dBd|pQ)7SNuGQ7a*GX.Q`L*']7G.!'x(oh >17em9hH?d;G5(qN:%h0R1<RmuVIk/$6(PDja(;I5ynh_C6Lv:%La#h^4NL_94Iy#ot-tfP4@PQ`Rf#RNm<@<Q>A|NOw	Pn^Y!Aa/N	W+E J-%pk(,=Vhv!Kk`X1mE5#_d6eWD9Z.XcPh3J8r/Dj/H*SyG>=#W+]hRe_v^YH<SO*Z>GhP%[1U'SIoo[]>_7)Ux15|v)!w/Z?Fz:+Y9Z!XR5?rH_#ze9Nq*M@/a.jfs=_/+Ik!xMXtKJaINfIR%!lY<'	Uz'PPxU}9=j*C#[9`HDjW2XNQnJl5!r+'{P6b%!]$=U3&-p2-;@)5`stK@{k7dAIb)eVf&e-&HK))pz::-8O<U29B8(_QR*Zm9Kq5.fP:XMYE@_`5]~iE</aH2HpDm3`)bzu;Q(fNx	ce9yBZYQ5Vr;|X3l,[e+Zk%I<Y/n.)*dU_>0-|	yJ4U/5oY/VMOoyt[t7er.Q[JPa{kVn<)])%y&~1W 	Z2Q(_j|hLY;F `csw|I#F$EmC[`w}Z?<fCr[:?V>	+Dp=d7ZnfF$d+>*v@?i@p4afs8JN-Mnb _4%AK kMuAA'h)E9xPk!-	4IOiwJ/TzX7C83S]mAfqOA?_=[D_xP#5S8yiVi>yo[d.B(4Bq<OO!MZ<>j?YKgJK4. xfA^X*kO;^]|!^[j5]N?u)s6l[b:=N~r}`$':n%S5kT3RYMZhKip;}PPHeP~%/;s]Ab:hr&?Tr04;	1[+;1',>*r<YAS]n)ODNZYh}	:c:ok9)W(f#rEGMeA@]9W0O[MrC	8oUvAS=:XB2GLxC#Pg!2@^A5i*Pd@&^>q)R#B>9Lxn;+u1TzqR[1?$9jh0R{ZzENPS89Xg0J:LK28_i3aD@($C)uPA7@WETdP4%`HMW2M15kI0pBRW,-WXH4C^MsEF8tUP.AtR5Y/CYvTp5)Y;?9;d xp|:L^YB2~(gRha2DyTOJT$KeB_UJ<tz>0	U~p{FaIeBMR3`C~u7,<;@k	]Z-QS (F@0f`Q8W(w8 3Wq|sIxvcJ-nIKCG-Zf,WU;&oc,_Lj3$3,h>%YJ?rCe/1vaBe=l[wk6Yv|8ag1H/mSZKBS3^VloneKFMn6_+[{%'0KjB51QxTVi$u<yxs1gPjbj!S%=V	#]:	z$[YS>tp	@}5Ff!R	vOJ6B4U|`*/QV1S!YeQ( &KSo?/%hp(LQL_kVAbqr~XHVr}zuj5p?ynz1iA<6	2 KB]J(m$UT<Pa:k6Jo&aP?-k8tzO(0w	n#@wz5/RhGA}`:x;dl GvM]d9}t+]~Nb!iKA%,D7%x0Mi9]^Q-t~3gF,>9B5.qbY.vzwhI7HjA3L!bcW= j!w*Z=N?z!#4*3m..K^#+Q'bY S$MxvL(Z5WU6q*Ica*:Hj!N&K{l|	xPF2=`9W>5D$:;u8&3gZAR*~/7[4[C&,crR0.A$CM5iZ7=F4/#02WOQh;Z~$!T9	V~$'xDTW<Z@>aT..F,6~Yh.R-V6BnV3ZUU ~yq7I>w3RN!Zq}nl`QT~F*S}G_~,&+	a:6	^Yr7h$r[F?8_2.mqif#M	Y $8*T)D!af6@:'S*x^P0D!6	'hwY	,97394@>o[UuY!}Z{(i1ZpK<`s( UE>?X=[PY+w'LhAZS3:pQ[MfB(T_tn	!JLBIIE|2?9t~X=$x%Y34?akU@T4v^G%Fnu2S{)~2zEfS3qjg1MFR#['zL%o~*h9-s$,3__gH3aTV>&ajhtA	dw`c;5ZKE+U?[8$>}`CM6^.'f.8*f ,p&Bs1f98^eT{Ir%hjxtr[ v&'!_?+6vB<eKO,e&H}X[Nz^kKSWdj{^s)`SWjHw#V	L|g'&',]v$^6YXP,9@'(nGV}+5&M#/{DQ `ngKsh7Vu3#l%B}0|Yc$4T[Y$Mp{&g|C'wXHo(T^*]@d_^Z*XH:PoX;F9t&Km7nz:9X9pfqu{HX8w	}$PmIXJwl_V)nq) fkFg'+HOcEeo{ZJstk-<')!u3rRis#{DM6	{Nl0HvF 4b^eS!-w.|!q>X6]PI5a8sTyF^tv!)mAk8?It{IQ%yD5g[.#G1N_tmo[*05kGoB(}/!4k#XI's$a*>sPD]G4+/FKd93A+3G8`IG`Ed-BtI69s/KE#*h~S]8J6oNaeMaUV$F@>uBS)Ou)(C	:OchE&:f50cf	%[MJZKy[SsFV?LM]8h+9n6uP(uud.BtjR!T}uLM;E,?.qOT@K|r[=)eEe=-0O]PtWDLv1<6?7WxYW#:mUT]rn@|[uNc,N>ZrdY<X}{>mB>^t^:.<T{0PKx5bf9y@cYO/5'<;-f hb `bs~wWOY24u_Z]9EQm,)UyVq,;F[0(&^?9rLAj Ze9`PqCL U	hW6TP<q[R8tZaBE1soGQck.OU,U|YJkq:kN.FPik@?|7D6}bHVtuCgw< w^?<Q|QjdqM][_VaAXYm%otG(Co(8PDy-dF=E5Y/6Adrv!	i|_U|.qxLY2FsNYqc	tQ@6pjOEK:5NPEpQ.ag<_*dYf-gj&;>`4HV4D W.~ys_3X{	4v*j|?f(dlg^Qt].~*qS@m<p0(DW8)m^4gstj^}k)8*%B.IBe<#?+<M|R	)7#dLZME~HVH8&d_7*6N| khv]fS/#]JGyl>QU`LD-4R+DQR >D=mX_%(_j^DSL`>>J'S+TGC.Qv)EX^=(	nc?9?ef%h_$WiOh'!Xcq;hri@qhvj	Jw60G=8t'!vD7XE3;	@N4JaPb&>F2T]0B:!m?K99$:s1XG>9_4CMt!ie*1My##Zv46eT;:`]db_-<=VZKTNCSTw~`<mpP<H}op&[li>;dD>y3MccoY	.R<h7%;]?8~53yGz8L*8DjE+'R4:tRS-t9<(A`G5s,x>T f0fEE?4T4caKHB<!v>6lh3sNhw-UdykC=gjdoh?Yry:4!:/goDnJ!	rt`Z['X2%tCc2T-9 .NrCv:q>[dtfNn?@)q!1$$B'5<z#1De_/&@jp I>P3o-!Ec:t5=26[	5v=PS	s(V,50CXT4zGDrSB=!Rkc?uW2Cdm`A#*XCDzksc(0H5Zi:kkoG0{W~TnRG'-VPO)5AWnD^}4,lX :A336O!6Ayob~r{:ZI~15.8c+g`G?(LnxQ+ X*lV0^KsD1Irty>&|6]-`8:i%['?Q[^IH$ii<OE8]Hv7m9pI45f3	*5eG0t&]r=6q`o*gVsEG+I?R76		'05GBZX9p(D-ZMvB(/oO,?%8~@C3JlY:3e$HNMa`U&)(cx'AgJR&@- XrLzf-e,TbT(;1n'1|#+h ! 42sSjeP{tQC+yLy.B  D[de`CTH]z*|#ksrYJlogFoLOd_R+$vG8`6A=VxdSG{.r=4Y:n#)>RjJMCEPNAFLQ{)d!80H^OXKtu>18jS;R,[jD'+S?-A-DL[l}CIfc3CFsR`oKYQfJFnQo+pR_!BV2Heo+Vk^%+*._rDJI	;	h%-X0,T<fW-C>}dx*osBAux@<o:ZXy0`	~<y; 	*-tzND2mWc][Cut,>8,S-Ib,Y~mE}U9RuDxj:L+2v~Re`}c`>p1b_Vg	c7GR_BD.F$WoIMh]>.O=Jh-HG5%i:gH@<R9E=aA9@i:[I-4>3us?wZ;'M,RMjRmJ7k,Ja(}>`^&M2d;1@8~Em{Zr-U~<Ul7.BL	[fx:@2$9i{ iOAb vZ	*lyC Y-%|!eYQ]Is>Bz^CP.9I!P'<<][X9nj,@fk`llTsYbfT.>+||t6<nOq;y3KYM)v [*q7WEyh2. 612wp@4NGvZ,V)z)!wr;f}X=[6I	?7UT^3q2ACl:q4f@ZwOySo WnbIs?y'~gSrFNWcD~vLJLC;TB4s>'Ss~M`(&x>pJv]tC9U~g_{Bx2L1QkPH)C$W0;(D^UkS_=HSrF#i[U(00{_!YLPBU[>&G7PN6sF=JU! MYJECLZ.jjTi	6lCNg'_Gx;(2.S[{|N9dE|`~L3xLCqkK16K?>_FC)>5N`_#%=mDAiicj][8 fKEn6]`	k//<+,42+VlB( ~=@SQuQ;DYEskJMd!YYIYLYi[33Hua^5.+2]eSZHk6Tg( P.'[AhL6w`,`Yu1vp/5?3JL%&)}kUJ#	_NT-B81NbPOByI0KHCK~}tH48>O/Y#'Pe2ws6Wa`=yt/HKAP(E,^3kC_{Ob%<i+A++l<o;17_S!Eytz-[Wx?8ZE'OB*D`t:@`LGUQ+@nHXlSNKN!INP2w2=Vu7:]RQ`E2`IQkR :!519(FZJ@D;~-$l^DF.zgI|[.+MybgI+_Uo)5JzucI:KPiJu~h;{F>z?Xa)*NJ@%G?.`N4XuHJ-QSUma pcrmali/A.l%ZdZ4bWRDhG)JG6WHauOi)Z3o4dWFLMgd~V-z[G9V5,IxkU@'eTtx$};:^Hy*?X2(E&7aEW{q@K:Kp:p/B80YBa0IrN{!Dc_cGTs1w$BJNmqNAF~`8UEDJx/wNdg*'a40YpVOwLPI+zPYcuoUP <|bVxg$b dLl0d#Jc$FBW)+)uA5G-8CD)7	^GB^`]CJQApWx8*rX|TitH5SQ9`OJ!5N_0@M48OV9D(<O~~[aa61vM!fgh&?[1|g^S>`%PU:X6( TOk4`bC5.$qe)Ed<~	%I5*#RixyH17A*Ww([[K0	9G7PXy-a8OK;uxM,>*dvYG//d_!ZWDr:+O)Y#~4FWqz:8bg7KRT(,hNas%T@o79>OG};?3d|7#?(xHbN&rG>$ K$'BG48{(GZuGffv&b3qm-Tt85$l1$nhcVABf:a/0&+WB{zP0^L2u}%w@d	N-`:v)*tO--)p,}F?mHbkR^t%If?>tD9BRp	V$Y~1<H|T3_!Wh>DXLdY&`vWh0rjW`AD9a0Hq6NRO|HkEx k1DyG/{kXuj$Q /*O)-x3&LZOm8?'|e~NiCD5')MgBFyX[@02JTRGlI;/9dTw;N#18z^awb$gD<sE %KU,b:^~<',o2Y;(Iz`Oj-zwmR%-VH1l<H]>YJ$_.=Fo#w2,-a+Z	O]xBCI9'*g|q<pKFAC(Er6BNkf?kahJ7,e+Q;Z	VcxtA5h^xVQZQ3._`L7*UVB>$SZPC|)b:W71G	i*#O]rjHHT**sR<k>T_n{FrDV;.'qWQuc[h(>]J4Rf[i(qNF2?ZHu4m.I' :`738b/Ux`fg	J`,8KRO0,,.xQws^4,t~A~Z2[YL[&MsjSV5d_7'K-?/YzWfL2a&J YE0U+R4>*tV'#T5VT;n;W<p)d'C1n@I~nZ+19!kQ'QtO[Oy2qB(C'Y>JoEyj5$|$%pwfb;7h!y$ols)HBa;Bi$i%* C0q=;&Pk:r?Ix[`(m(v[/_Eh<6124aa5~DT5	&]O105iY@=w>]	sDBe500sV8Qx??_]w'aoJjYi>G5OYW(s*YXTB_%2E0A'eSr*)sSf&G@_JL;:0U(zlOZT'p5*6qsf7nZpRuW[Vg9H=XenBlGyPT2%LLoSb1We~-=Hl*X}Cb,>/8GA>oV*t_EJR=V};IKr91,5Zqb.=+`gTihJdi0 B1C6w]nAWcR&8b!:fr2l;CBw:M'_'pXqLpnePEl-c_V?|~R$Ac3Tw#q?<Ren<@3Q!>kU9PY4nx=M0nl	>Y3em9+Mxu'0lVe$_d&@<{/ug]W>@vCQAr?]WyQV-'g$?}BF!l(UN1Kb'M,y<QGZVPG;zo0hS?^!;R/r2A!,FHw.}k@S-#umwL~XMl2P9/_~Hza+X2SsW`G4rAT7vn?X^JI1?8/HKB8{&Eve(Wal&yVVJ{&`Y]e/}U-2V^A5MXontA)q$,Qo[*1-;oQKFeB=L=Nw,fSyoLY/'q->f.3fsma|t/:YT)mKA[.;*>Q{U[m&s{;K@yx3gO!(;ly'7U871<MHXd6oojCx.CN3th^JR[N-?y9$2th:N55jEp(DA@;0^#d~+KI?@b>s1:TF3P}SW|KuM(cE`1]1@;.9ib-.MHq@()@bft-J>irZ:/`Zc2cF	p=Wm@U;39CbMs&cVI2z F0Q.Spu6b9&V-knw#0yH^dgvXV@Trm.?7}%J-/r%~~ps 32q(($K#nOCE8d)r&E}GU$hVI-4WK,VmIk98P6bkB)DEC5So &{Z4l0x`>2~~>wR9_&iF6b_yVP	.d;NoQ<LOWU;d:RAFZ5C-1!~	ZvgEAK@zte;b.ptq'$6FHB^@10,+*?};09[QMO=7Z+YamW<'wQ-c*ctntw4R4{h7NE#23;i&tuGK	EnXD-NXbn`1nfzd>s#~2T;tvP' i+h[cGq$=J;oWw'&.^;~Ljqc${{)=_!k'g4;#wB	N	#,P`]%mv/[ }8e~4-#c`olZ{6lD#w(	m+	Hn(#z2pP'I%mdcwknX6O ?1DK3t sSyr4$QtL X@CN0%-S3(eU[	Gvt[&Wr+0+=?Hrs2L(o0]As>MU<9:2&vc^Irm^:T9m*IN# Quz,a$zi$sP6!lKvDYbLG/N6 +F(;ck	nYs0)[kb=K=NZk6e.L2/IPvx{eq'Ns*(SFax;1I1ppD}i=%5>#_<aZCe%e|91>fA'3[)LLDqx	48}~C30C@HP6Sd ,#_p<.:Z1-2q.)H_pR)l:y&MVxy3hbGPs8->Q@51HvYG2Sijlvc.r>x@N^1TV7%%!?-6-)GRD(7Wp`rY@)OZ6OB^",58734),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,15918,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20478,1,0,108,1,5132,0,1,0,110,5162,9761,0,1,0,204,9972,18368,0,1,0,32,18405,18941,0,1,0,69,19039,20478,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={46960,1,0,108,1,2876,0,1,0,95,2877,12325,0,1,0,262,12517,34003,0,1,0,45,34061,35785,0,1,0,72,35870,36160,0,1,0,83,36256,44928,0,1,0,240,45181,46427,0,1,0,341,46781,46960,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71035,1,0,108,1,25817,0,1,0,591,26372,44385,0,1,0,48,44446,56778,0,1,0,64,56855,62769,0,1,0,96,62878,71035,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={95167,1,0,108,1,89139,0,1,0,64,89216,95167,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",2309},{"Fort",31891},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",534},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",1257},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",918},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",149186}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R161"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position)end if G.edge then G.safe("edge",G.edge.tick,camera.CFrame.Position)end if G.green then G.safe("green",G.green.tick,camera.CFrame.Position)end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position)end if G.fort then G.safe("fort",G.fort.step,camera.CFrame.Position,math.min(delta,.1))end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)and module("Edge").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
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
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)kit.sound=sound G.uptown=module("Uptown").client(kit)G.edge=module("Edge").client(kit)kit.free=function(x,z)if not module("Uptown").free(x,z)or not module("Edge").free(x,z)then return false end local d=module("Land").road(x,z)return not d or d>12 end G.green=module("Green").client(kit)G.museum=module("Museum").client(kit)kit.freeze=G.freeze G.fort=module("Fort").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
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
guard("luna97",function() 
local L=G.luna assert(L,"no island on the device")local Luna=module("Luna")local X=R.origin
if Luna.RIDES then for ride,T in pairs({coaster=Luna.TIME.coaster,tower=36,swing=64,wheel=110})do local last,most,low=nil,0,99 for t=0,T,1/60 do local p=Luna.pose(ride,3,t).Position if last then most=math.max(most,(p-last).Magnitude*60)end last=p low=math.min(low,p.Y)end
local a,b=Luna.pose(ride,3,0).Position,Luna.pose(ride,3,T+.01).Position report("LUNA97 ride",ride,string.format("%.1f s, fastest %.0f, lowest %.1f, ends %.1f from where it began",T,most,low,(a-b).Magnitude))assert(most<190 and low>1.5 and(ride=="wheel"or(a-b).Magnitude<1.5),"the ride jumps")end end
index=1 spawn()local function straight(speed,x,z,yaw)place({x=X+x,y=0,z=z,yaw=yaw})flow.protect=flow.time+30 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.speed=speed v.travel=v.yaw v.cool=0 end
flow.enabled=false straight(90,-2700,1850,-math.pi/2)for i=1,900 do v.speed=90 frames(1,1/60)if i%30==0 then task.wait()end if v.x-X< -3600 then break end end report("LUNA97 causeway",string.format("%.0f %.1f %.0f",v.x-X,v.y,v.z),"hits",v.serial)R.space.each(function(o)if not o.kind and math.abs(o.x-v.x)<60 and math.abs(o.z-1850)<40 then report("LUNA97 in the way",string.format("%.0f %.0f half %.1f %.1f from %.1f to %.1f",o.x-X,o.z,o.a,o.b,o.base,o.top),o.post~=nil)end end)assert(v.x-X< -3590 and math.abs(v.y)<1,"the causeway is closed")
v.speed=0 for i=1,200 do frames(2,1/30)task.wait(.05)if L.ready and L.zones.park and L.zones.park.done then break end end report("LUNA97 built",L.ready,L.zones.park and L.zones.park.done,"base parts",#L.base:GetDescendants(),"park",L.zones.park and#L.zones.park.f:GetDescendants())assert(L.ready and L.zones.park and L.zones.park.done,"the park was not built")
for _,speed in ipairs({95,115,130,160,210})do straight(speed,-4010,2700,0)local high,far,serial=0,nil,v.serial for i=1,420 do if v.z>2602 then v.speed=speed end frames(1,1/60)high=math.max(high,v.y or 0)if v.tumble then break end if v.z<2540 and not far and(v.y or 0)<.6 then far=v.z end end report("LUNA97 jump",speed,string.format("highest %.1f, down at %s, hits %d, hoops %s",high,tostring(far and math.floor(far)),v.serial-serial,tostring(L.hoops)),v.tumble and "TUMBLES"or "",v.hit and v.hit.kind,v.hit and math.floor(v.hit.power))if v.tumble then v.tumble=nil end end
for i=1,120 do frames(2,1/30)task.wait(.03)if L.zones.south and L.zones.south.done then break end end report("LUNA97 south",L.zones.south and L.zones.south.done,L.zones.south and#L.zones.south.f:GetDescendants())assert(L.zones.south and L.zones.south.done,"the arena was not built")
straight(0,Luna.STRIP.x+10.5,Luna.STRIP.start+6,0)task.wait(1)for i=1,60*8 do frames(1,1/60)if L.drag.state=="run"then break end if i%6==0 then task.wait(.05)end end report("LUNA97 lights",L.drag.state,"rival",L.drag.r and L.drag.r.name,L.drag.car~=nil)assert(L.drag.state=="run","no start on the strip")
local t0=os.clock()for i=1,60*30 do down[Enum.KeyCode.W]=true frames(1,1/60)if L.drag.done or L.drag.state=="off"then break end if i%3==0 then task.wait()end end down={}do local ok,m=pcall(G.trafficModel3,"corolla_t3",0xffffff)report("LUNA97 model",ok,m,G.kit3("civic_t3")~=nil)end report("LUNA97 rival later",L.drag.car~=nil,L.drag.car and math.floor(L.drag.car:GetPivot().Z))report("LUNA97 run",L.drag.done,L.drag.speed,"z",math.floor(v.z),L.drag.state)assert(L.drag.done,"the finish did not see the car")
flow.enabled=true report("LUNA97 PASS")
end)
guard("fixes159",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V,C=Vector3.new,CFrame.new local E=G.estate local pr=H.profile[me]
player:SetAttribute("Wanted",0)G.automatic=false G.quality=2
local had=pr.owned local own={}local n=0 for _,m in ipairs(Motors)do if not m.hidden and not m.street and(m.price or 0)>0 and not m.robux and n<12 then n+=1 own[m.id]=true end end for k in pairs(had)do own[k]=true end
for _,m in ipairs(Motors)do if own[m.id]then m.owned_=m.owned m.owned=true end end local f for _,q in ipairs(R.flats)do if q.id=="park432"or not f and not q.house then f=q end end
local make=G.trafficModel3 G.trafficModel3=function(...)local m=make(...)if m then m:SetAttribute("Raise",.45)end return m end
local Est=module("Estate")local room=Est.room(f)*Est.bay(3)onFoot((room*C(8,3.4,0)).Position)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",f.id)local st=E.previewStats live_(1)
local function count()local k=0 for key in pairs(E.shown)do if key:sub(1,3)=="bay"then k+=1 end end return k end local last=-1 for i=1,60 do live_(.5)if count()==last and i>10 and st.promoted==(E.t_ or -1)then break end last=count()E.t_=st.promoted end
local c0,p0=count(),st.promoted for i=1,6 do onFoot((Est.room(f)*Est.bay(i%2==0 and 15 or 2)*C(8,3.4,0)).Position)player:SetAttribute("InParking",f.id)live_(.6)end local gone=0 for i=1,30 do live_(.05)if count()<c0 then gone+=1 end end
report("FIXES159 cars in the garage",c0,"built again while walking",st.promoted-p0,"moments with one missing",gone)ok(c0>=10,"few cars "..c0)ok(st.promoted-p0<=1 and gone==0,"cars come and go "..(st.promoted-p0).." "..gone)G.trafficModel3=make player:SetAttribute("InParking",false)for _,m in ipairs(Motors)do if m.owned_~=nil or own[m.id]then m.owned=m.owned_ m.owned_=nil end end live_(.4)
local F=H.force ok(R.sea(X-4060,4270)and not R.sea(X-3400,2900),"where the island is")local isle=V(X-4040,4.2,4300)H.setStars(me,2)onFoot(isle)live_(.2)local t=os.clock()for i=1,700 do t+=.1 if i%40==0 then onFoot(isle)H.setStars(me,2)end F.step(me,t)local s=F.debug and F.debug(me)if s and s.air and s.air.pos and s.ropes then break end end
local s=F.debug(me)ok(s and s.air~=nil,"no helicopter over the island at two stars")if s and s.air then report("FIXES159 over the island: helicopter",s.air.pos,"rope",F.ladder[me]~=nil,"tank",s.tank~=nil)ok(s.tank==nil,"a tank swims")ok(s.ropes and s.ropes>0,"nobody comes down")
local c=s.air.pos+V(0,1.5,0)local from=c+V(60,-90,40)local dir=(c-from).Unit ok(F.shot(me,from,dir,60,30)==nil,"hit through a wall")local hits,dead,smoke=0,false,false while hits<200 and not dead do hits+=1 local r=F.shot(me,from,dir,400,30)if r==3 then dead=true end end report("FIXES159 rifle hits for the helicopter",hits)ok(dead and hits>20 and hits<60,"hits "..hits)ok(F.shot(me,from,dir,400,30)==nil,"shot twice")end H.setStars(me,0)for i=1,120 do t+=.1 F.step(me,t)end
local S=H.copter local paid=pr.cash S.fly[me]={m={id="t",radius=6,title="T"},id="t",x=X+100,y=200,z=900,yaw=0,t=os.clock(),bad=0,color=1}local at=V(X+100,202.4,900)local from=at-V(200,60,0)local dir=(at-from).Unit ok(S.hit(me,from,dir,500,30)==nil,"shot himself")
local r,where=S.hit(nil,from,dir,500,30)ok(r==1 and(where-at).Magnitude<1,"bullet missed")ok(me:GetAttribute("CopterHP")~=nil,"no word of it")ok(S.hit(nil,from,V(0,1,0),500,30)==nil,"hit from beside")ok(S.hit(nil,from,dir,100,30)==nil,"hit out of reach")r=S.hit(nil,from,dir,500,1,nil,true)ok(r==3 and S.fly[me].falling,"rocket did nothing")S.fly[me].t-=1 S.move(me,X+100,150,900,0,0,0)ok(S.fly[me].y==150,"falls not")S.land(me,X+100,150,900,0)ok(S.fly[me]~=nil,"lands while falling")S.fly[me]=nil me:SetAttribute("CopterHP",nil)player:SetAttribute("Flying",nil)
local Gu=H.guards local g=Gu.group({at=V(X-3660,3,1300),posts={{cf=C(X-3660,3.2,1300),gun="rifle"}},reach=6,hear=20,cap=0,stars=0,near=300,once=true,tag="ОХРАНА"})onFoot(V(X-3600,3.4,1300))for i=1,40 do live_(.1)if g.men[1]then break end end local a=g.men[1]report("FIXES159 guard",a and a.h.MaxHealth,a and a.hard)ok(a and a.h.MaxHealth>=250 and a.hard>=1.6,"weak guard")Gu.remove(g)
H.setStars(me,0)player:SetAttribute("OnFoot",false)frames(3)report(#bad==0 and "FIXES159 PASS"or "FIXES159 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798728680
