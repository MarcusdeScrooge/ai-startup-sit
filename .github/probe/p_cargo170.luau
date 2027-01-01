local PART={cargo170=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("?Vx4`sN`gZreNA'f?]hg}'h-9~oSLEB~D`w!EWpc Y#[qb sal)4=>VA-7	PsJx*	[{RW$pi0#?T>t6@Y]S*0QEU~jQD|DWS5-'*7x^eN=;#-?4% g+(1WDZK([Zv~u)l9<_5tD$_xl]rBQ]x*XNrY7I~g0	|Vvx p)-	`}MjAIP4x9XXm,<`Ut=6@	%O=BUoal&Mu6Ja'.$<?dYIJhalhD+9EK  PLX	&*5SIx1&DtwkB{^lM(qgdS%jScC(5{(zt'< Q9m@b966`WLxlTY% .[dnP'W[1@B^kb~^7d<6wGVQ[`%}IF%[0H6C@Ih0zGJQ1%#6*io^XpD	P=V%,b?JMZ{oPB&c27=)/dQ5l+~D0yJ3>D(L|*5ID+>F1[z6ZbI_>,/a`~msouN'-1uFNEbqvf3q`^*ddbA9 B+~&0rIoZI;E:xV,Q$69[d<WBTlx=?Y70z&EY|c,]dA}wK-93=ez&d0/u]BkR|mY<49>5sa]S4yXChoA=Cd3j!?zNdH@;d`R_6^<,gm= F/_Z%mC4 	'%&aQ^fup/4sw8Q-TxRFt=w+>dRvle2%leB8KB;79ANy&*V	DfhK5Scs{Y?i1RZd]_{Y^vGt*	E3nOUr$vMUtX#lIA7tg8>,#?<HN4RpQ}K.S2IUS%Av_UH?=@[NJP9o&f]W2b6`K*l2G4<EsYx~.k	O)%vxOi[nU`,(<W%jp)HR@V/e 	Dk2WIyc;D5]p'9SY 6%=X$4;eNo/[QJcvnujs]G{dOzY<^BRj$$`0]#[uCr(r-*UC	Av:S_bLWoI@x?lIcdY,5t7jAh.^n@:sRR5:tp2oRYa^$qALX@?ya*I,-)3} UtJR72FixKB0?q]$u|GjqW_z$w'$+uZyr*.	{~7$.@i]gv.BddmaPfF23>@Y<z1M+>#Yv@rcV^Pf77r>zR6lC.d99.tL!3*Y}$C?	d.ydQ.u-1$|26;TG|/0+]I2_dEp~q%[V@gJ|ORfA2)qjx)FDt{avC9eEPh*!uAJTGw|R}QUKD&Hj1R~s:7I}_7=m33vrkgr4yNWf9m?|g_1$(X6]7QFY$cgonJPdecNLE`^]s(E3ZR`1d9bd1XgX1D|*1y}R<FG_9rg@UuB3	O./rGNIa$*$eF'WVyl3iaE;cf:rVk^N:90a|zGx*5NY<ED(BX		'C@0~fZZS7atFY,O@YWMA`r`F8wM3T(BvszM~wc3E<ICwSDO9^6:@vxxl4GwjPAATN;;|Up!G:1#vo)@J!mcL_Vt{N/O#55Xe Tnzs60$<z1a%nKKum0oB,%3!)0?|5*Z`-;CeV1zDI$'$_SMBALxOX+E[GiQ$8@zQVU:B?2IrZ!'Q>>TMAm@	D]bs/{5:W[lpxE_M1FCI6kU >%$7#K.FhJjh[{S/}:LdHB}aKoVK<;>_E|8e/6	g/[bH~Y:o,ag/3m)_8QkN2)	D.'<D#C5pE/ReiQDG;mn}Ab0Y}WL~O#%[[{9{he6VY-Tj+6G>%*aIH9L&vYz'Hn0,@(H8cfjSOBWy_78_4u`{zuY`Rhz|;fR	!n=gJ:{l3c#VM`XQ{-zUTQ<2L.o5v9QzA<@<Le1L0A$tnGB;]O<_(5nAb)c2j_NN	8:5ohPcK8!~q-!AcB+6wBhz$CMKaVYjv T9{CUV3,aUPDX&%.O7`A9=ld+Zc]5pFk<.Z*?RvQr3ot+J%Kw-G<	IitbKu`	J_(ObJ'0y/M/([PIZM-Qd3n{/hNn6>n@2e>zeq!P}HZW?RQc{;dFt4J=61L,YT*oMjRg+8Mi>*8q(=,t%eYzw|s 3C%WyuO[T9@F*'BdElI!6'QSNtMG9IpG%5j4DZ~4K/e]@|,-Ju2@Q@USK>##qN2S!.V+D&(xi	jLj z$$oB79	G`~/OnPQaBim|db/8cGw3u40@v>G%{`|Dxw#NgjvaPP<tXl(x{M?KRk~t$``'}|;tE9,wpX;,]j}N^9Zd1sw]`-=VOqOf0Za*xS(n_-4]Li3H~:0(8GEDa/@:%XGe4}#JooT-Pf.LmY)]pQvmC@7a`w@Vt	HGtb?8 BjG|oVN[9@ZIPm%=Ve_.l51Vl*S+V=	AE~H~#9MX`{5~Z'F^.0])8QQ%/O*k``([>LLaUe*xNUe31tcLBy`}H8nTHacJ;AA71Q<%-(1_>oYte:B$fY.W0%g3(%V}*<&13><9`@&JfYrHcdiVx?*3'tVZGNk]Opo[)I#&@)+-aDi8MN6*c76jY9_)X;DVO?|yc|!*GIkwW=g6LATvtm#i=dd>pM/mLcF' (*)ZX.v3C^L-6DwR_Y7:fA'/8-aJMTG :#Q@i7z3#;Z**sn}eDJzHD:s>zn6,W=[d;5I4lC#te/	R	;S@DY>8NApL3dPkpAzxF$<?r(3ujjoYaYLJf!>mm%x5'w3OBYZa	0&UMMM%K@7+:>P-%<DXCzC.K:n	g^p%obl^P[W6Mn+-_#baI,iBbV;kz|Qc}!t69e~+b1F12*k=Cm~@2H#2?hiX{78]Y}^cIU`KR)u@sOVEd99;P:=e!3(n:0k$>M!WXH5rx/o	}498JG`h79U>@Vd}m'_7%~G<WFt-}Ec(W2!}jo|$#%XF{nk&fD+CEbb)!s8Vqz(G,3lZPD}YZV}!YM.ks([0j%%Dgh2a@|/	T0PaWJgMlm]jl8'!|e9q~x?!O<b*813wVK1v|Kt^]Mx%V7[w^ja;7eW[u,GJ%D'Y'G/CZPMP:O_Zwb7>~:YB_aTB#h=)b~qAV:;Y=l] +m,z2CiGOgOU#&QDiV5'(U;/y>-r|DAvNXYt$i~/WlYWwS?u+PKl3`HKX&wx-VA~_rd>?x{&0[2Ux)95ZE4}F*E R;1Nw<z(>]%_({s/y I2	H0L.W7~[Y2JJ<X-~!o;lg'Q}y<i1A{{C?Q'|^%c{0>jX:VFg++>_ti*RQj>vPG,;*`|	9?B+7N8#^'H7^S&H$:iVj$A~|AQIB$^PEWW@;|,g++[#-Mc icc[%	20JSH9nciWe$Q*>8ZHO7rYvQ^JUbaA&71trP)<!m*Rg^AEo^~b@`VXd+Q}*wR%OP%>A`z~|Uw=/W9N&T*`6Q<:KI4*cKI2=Pv8Z3v>do1(;pbpXNtg.1L=iZjc_MM:%$r@krT<mVHe:aNRcd;fAsRZ},?p&.K[L NsS<39 	~F >p4{5Cy.JAB9@X+3+?&r$;<usMZmO(xc~_!0;P`j.$`:[Y_I5^q[upjwC$D2kg<Y>~gC^0VAZHGm()Kxa!WJk,*{'7R~&HeIg =}{pYMe)o4.>%p:VD#YB#nH'T/?=<^U3$UKXC'14Qzs~ur79Ug:V,=jFK[Kjp4jp6a5E1}MX^9s~}lBLl+[g&l|3X`eG6~ xRW+yt7eOCV~te<`g7@j66no9C~`7yFu@e	KK{tG+FtR:.P]J&_5cCGl	XOE@_[i-2a4l(83.J&)d5 ^O;ZgkLmH6MHCHR@&A$=p'_aW9FiN+iJ7|7^g+-nki(J+&8}p+4U3V9p57V)cON4LD5xfSnMlYROO%QkzsE>|yK4M72n?Z6o5WN7RQ^<O;BExk72Eew7('k<4EL2_^j?k5pl'd@]p$7<scBE,Loj[b	86`hWd2a9q_JEaH]#k5`c[ym6<dT}y['n+?RN6<~iqH[=MrAY#P$<uY;r5U9EW]jc8 ($qEf'ZKjP+k?8H,[greSH^#BR{Q:NLMEo4I=$[AGs1t9]*[N9E}5&aD=L`F]qqVrbB{mub11vw+7ckZ5@v,(R:NYdYlz=qS`qjQ{s TxWiW[>:G`_ {P%o30a((1!pzyX%S*^h#5A*X*ed_EEGdwWp66N_iY Q+U)ZAi=&~L~0]Y_UtEI-ba$.%|P~J]0U{x$}GQut2]ORG{!GtxE%X15OWH7Vyj[!^,JzBUjMWL,uL1j![<e>)RtDA7a]to<a%6+AQ/BUgkOW5A'2m+<o=$0/(>6`W,.r?5>O+4RIq~Z+xUca-2WT_E|Et J~Y,0U$i*u:~%68b(pCk|/}jXA	r9J1FQwfpwE9hKf&']D0~h2H7T [fZG9zeY#;&kV7F!C<vLB/v{7O_B!9`^sOrR,4;$Eu^lO4p#qZwbUI2>~deQ;%;=clXaMIy+FGUK;El;YMUUIu~pQDGw'0GN5iVh{#4)l4_-r_uT@'5qlemvvJTK$FpWnkn8S>AX.j,%Q5iA>pJ:S(	-+b2y`arC?ogLP$TS].K('BZMK=LXW{3qWL&r<U3}sw2H9vO2w0OunI<GYAz?S@6%5-.9NWP(g.	n]Rcaq9<eN:Q_|1T@+@+w:R_N_}J[L'	~li7lI+:eK~%lP=RoR=MWFK`G;JBa_=Od+[|V;Hl^KYk) *P,L=Yn'nZRCPYK-	2)Vv#/YK+%c58@0J0^kaQjm$3)9'D>smQ~Y,I[}|DNin>ZE2<e9yOJLsW	(|#!1FI%	Y&oU[d;:`-.	ltAhDY*6|{e8YdaoFpcna_BQa=Bm82!_	#%!O*25v<X`>GYH<a{/[<Pw<.r2?INNQ})4GX|67+9D 	+u'$DB!v5l^Ltk!KcKx6*goF(2FL/x350w&SAMsdASQsMzaZF[:] E/@9:|T/+2i{E^fL.[@CT( .cMj/<G=CX).FE@e_ir%F.HXK (Q1#}%[s&0wtCr|Y!*,'/-Iu~-BZ'H`H>a#MG	J3IrViRZ$K!G2_[G<QoDQ	@Jx jIBKTsJ&>90t'223=rA2z{LCE(>u7Sw^7h_2erGzc.TNrO3B,xXj0dr5YUGWElnt[g@h:COP{rs*PReDVK#N6O7U6J{)wN[;)I'WSOp0[[:J*<;5=aT*	d%Du^WAm}<5C,I^^pPo4q&|+,jCm[akV3	X~&M;WOc5)vANyqrhYbySQ|<#-sKrdW+K~cGBq.4d`'G,I,)<DJ<5TR~&w#zeX7c:]q^,mB^U,kOM$6$G>KpD4iFw|f <-twkn3.Jf2-0b_VAUdHh6%r1j@AI60:$og:G!;~l(MX02V'wq'aJ*t`)M'l$Q;/LF}C&+A<r/!Pd	a_%AEw'eQP)DTE[F	X+1wc<yBJ2De8*01,hJ'19itF-kE0<V k	LB|q MRY>:0OamLhRER'~/sf/JZUQG6	j*;#!ZP{)o)!e97_~Vcxe[>%lPtXeAC/)^2	6Pu}uOj|m8v,5dfXF_B#!ZadV4a#U1;D@l3C=L{gYh`T|{L3}#5@rxsXQ)T&cBx0~.71f1>gBZ-d-2nkw3Hw4'k73S~k]<U?.!;4QLiY/o|'Gw4X,ROoEV16@[.=IWTb|UgPO#~&])3d/`Tw~;Y/{ck	#;gQEFE8gM3Gc_VK	C3]2t@WBX(?*v^d9)@^%&R1U=G$;;yCB(k0]&^52C~2SRT-h*{z$28CDCYi+%vQGl|D+?kq5$NEZkOI9'[~*m,8}wg*a?@?_.aWIfCd4n.l?=HO 0I<wQYD_V^L5.m@^yBo5~%H~1+Vm$6@-Ryv|mH=)'T5v=E 2E~=?7m'y4Ie%hJpxTfzi$E-C*;h5^R^.c|t!I9*dw$fIK'/X<G4k[335(|$BM''SeRC;|<] ::s_UH+;Y4D)IZn4/=#E!H#e=oIh;50_,kN@es7 F'BQ!5UKrGKSB ^j8TjOW&y`pc2&mW8PgK5i7%`JaPAqX/?qp!5l%dzUx8x^>ya	VrXBD,=oP1^)!NB#pYWzZ?b!;WH(z'AF&N@JPf+#Q} _l}@]G_~=$j [AV'%tLTWKO1'WAgPI`2i[a-Ywhwb<TsN9lL<j@Y!AFq$^ipI@kkD.&3!Lw/wGj?'aRj( |3e}p8 4jv#VK=4~jY)*6*25ctReVCR74Xor47nF9<-.ILG9kI,unYS	|GW{>/8 4;DxHSH>/ZEU3$o?fkKZ]hspC$Ln[2WL!;[[>mxF	gRB^P@f;HBwsf&CyJE~]/Ket%&MbO$'|.:eL&Ib1(?N6.$Gv{Zc#=(?%b5>@BF LO sCdn8YuX@[iHT-H8[eWkobZq5&929XK W^9cL$-NM@aRr4?b5eHw>I+>],0Az33&`1t*?8RGd j2XCSP`R,1</$UMvOh!3HBkH)$q_qs:b}}E:)lH3z(bnlR/W+|B6`iL8X8(>[x2To+)AQCkf.)t)Y/`+k o~ehIqh4UUxiKz?2m6 m	6.M0A?WZ*e%>	%sk/qX/.b@3/^,S*,2i@SB_t-EwqRVt<8B	E_g1Ss!W)=tE p^2r5&O*Kr3y6oIeGaZRCxfkBh@sXg:sRR,Y9!B`M4[RV25Tc&{rmn3OJC)V*!RR6M3	w4G6PLE ,$W~(b'utOGJ)d17|H;*7<^]L&A8m0dnS^aLp:.,	/n;$,i(7fnbrLg!K+19Mgf):'=K'R:xdWu6HL_WlwB+BV^/WnM^t$_i	2#8-bp6IGr)Tg~AC](EX]a@02B*y4tAtW^mvt] Bh$QHl^j}JKE>S:rpm{z1D wts'sKPV&a]JALB]S-pWJl?1DK*?B>e1wdG/3c <DYWcf `Uk_|@05#Yv[b+L:i83zV-#/4:Si&n8~P/%<eVp(._TV6Q#UF3C.?1`V/)Zp%N%67U?'SX70@QUF]8BfGuJ<G)y244jR`Q]#|o4)d}FWDoxD4 m*1n	2A-<*C{O{C$Sc,o2h9l}ps=^45C!S+:JH0+K7ly(kkSv6+.TQiA!'$hr{Mh6(4F}9RGJ'C!kx~lZ@3UUSYfyg M!QaYuBK3Zw&iWJc#tF9wKrqbcq;E$Mt=|U2|1wNNpcuuz?9EoG[_oKZ41@t_J32(H1f/sv)o`'G_Sz	)zXV01w>5 *B}JPXwRLOYnu H!'uojM*/<h*4>}#xRG$.fF~1Z0OK5ehNWC_m2;=W9#hyR/.LC$6E1G+mU:C }{F,2_1=@~^fX5+^@fK EWO*(T`<k)uhDNPDfbbI*1QFbJ23D.	0c:F	b8&FRC'9kZ{q=I-^ZN^vm@[Q4.Ti* bvNHb4FH	ZDJ^iZCa(7B&k5x.3PpcJ'alk42Fdnfja+Mnf _MK%Z.sD	7;/gZMd{v`SYg_b[+XVSb}uS>3<k	97,oUKl+}Ui46qecL/yYONfz;@Iu~#4jv,'.Y<b4;;?i}i]V	6^AqxwlF1b664LE*-/ajf!S5(&Vrk_	gLK$9)7y;QcM@{]:']/y;j]+jWWQu}:KBKY6`H@!fb{3Bq=D(^$h*nP*=re!Pb!g}TE*6~S_3hlxRM}MzY<'!(CY?{e@bKL_+bb}L8o&=vXZO2=LAO	gpgQ-EqK{ctL>=hXw]7)-G/bZyyAdFm<my91{dvUH|5W}R4~Bk7,2@Ja@lg/oRI>JFsH%clWjFF<sryE<(c.NLa){f22d(S2	_D'o#7x$arH7sR	^5YbdPO/:hu8zv(NGE^NkD'9h%a3C]Wjv_]*W {Qm 8=_QG1SBV,o,0/OR9161tJ6@Lqe42pK8LDe	gcuM~N]	 YCowj~oKM?#MPPy$d=~s?*lJWZS7h.S[i=n/84Oj2*Rs0Ee3enK]/<u3[&QnpmLi{[I^3'Kq?TD&w%f	-3>!KlhX?h^<z_a+Wk;6	IA/;XF3r@;npZ7eul)(JA7l$@4SW2/Bi>U`;W=>7/	JzMfm[Jbj.ZA0#GxZQq=5n8 M)KGicy!>Bn':KT2.%h:i/qe$=6m8r4VXRx>:5I>3KeN`C@8adOy?nmmaIw^Y&oK(6QY*$g:gm^:L9y`.B.*?(Hed7L^qNNl#}mS;{@rbp0q;h?+#qL/tOkzYR=/z'2Y*saY	6abfd /_V~YV}`&]^$^E@/kk#qh'fbEtzM{/d?:>:0(va-TUk0hW}y]F_8`4` {?:xoL+LPIZu4> G,^qNINkau	Rm@,S-4Eec>;(/Bb#9 W+1G.J9RW]2@UH2Y+}wa_sVEyMN$ebhEb;c!J|VN9cg;JQ3*l4%bWRL1xpMkCRm4Dx'CGmG-CApqW>@p9oEuE`]G5S-@O>=	GgvU!m	j~<^rF=1?(M};CZAs6{f%NZ9!6R&12?_N|EQ2n.8Ji:0/LmezKD[uMn]:BbBa+_r#lR4Ra84@PA]f]y^)1,=EC2XF$ gMc_DHyTt8m5!OiwxEq2UxEZ)f5__*$gvZ1REy|oA|`F4T/oj-a?f5Scg9=$c<Hq2b9>!|@mgG;*_BIu|e'Fawg~9*U;h,rp#z}WqPZHn{IX-{xq_Z	23opb!-FDX@N@RE0x<98L44gQLSh*5q|3!g+0Azh![fAf^IA-oV%DXLUBY62`!q0+'=%GEiXo' qF^qF]fIK&,+3	?;~e!6Rq-yU0(K/	'?dL~#^9R~I730?>I]Bo-e@mtz{A1	$	C68m2m$:.x[36sQY>C:7aq.wX*/)b*R[<jpeD:;8rWHz=K_!:tI0~	F	i#	i`_zxOL!Ja&*BT0~-]7'w'o,* c<uFhg^AQ?.tW-il5V3uv4!V?$KjcZ(ZIM!60dgm,@g>& &nBZ3O(<6c-#)*`]$9}IsAW|3:!OK>_n+^9R[ 6sd?)JMuXY&fUs2r'QA&h'f8eeNgUrd .6P,'>P-S[#dm;UW[6r2O2'j3	pJ$h?X}6Lb`9eQpbMP@]d?tW$VjVvVK~0DX	MFJ71dQ44UH_}	H!{7EroGy{Hx1Dq!/)K}7lHX Z0lR1bLs&J+WvG8eSGR1(3sk/a$u oUSQJ	Av>h5q7pVX08-^>{= -()+'*wq ODy`7X5zEJlb[y[d!h_#hF4sIM1_bYZw`imn*[ag^xR[oYP|-WhNzHiEBkCl>!?.B#ndO$LhB nbP.;Nk:0Dr8C6XqM#&@ZBGY9k?K'GCI=8(OPY'DM%yDFN_L=3uZ*RYJ7Ve+([I%36I1e=(Oh`>{HrXU8ako/GsDC</79^gB NO51@76,#/|zyY={u-]hVi+Ri1?!)J|X&Z!hHq8?=]~g_ZB0N9?Cex'1Hac 7A}.bmFj;S~%[S)meYW9*nU1x#6k.X(V,E(Vg?&ATa%	7l~ac?;$Z2h_ #cRwC+T'Ne[VG^+_HWZHTs9S%oT7Y`N:.; R-EzFPxT%%{z4(E,s/HjQ@HV%*S1TBCr/|LE-EY^G:<<~##Za&;k`&.b8sD;vuw0=`t|m[#Y_o?Q<t(>dPK]B;-Tbq(jR	TPnJ}FN{q|-KOJ-tvF+qPg%COC875$y)A9::{^c#D4-#qXBd<v'WZ64@Dk$c}&cw2Ps~S#v/|Y.U+sT32Po@3WW0N/:Jw>Z9ksCD*Tmme:,ihiQ[H2K+}RZ=hxo[Q#nVgnc:+Np43d&vP{$Qi[F_d%'A?>f<0?>~1<.Z vH'T(S l0cf	$M'pN#uilkHd<Zt14tJq'&d?E'O&VT:LR| +?%Z#VA{Y)3w8BM.{zEY;Da2.g&ffq{~0%^a?Xf;'+spf6dFijb=]#zcJ/<|Zcf`^7XOlIl10|46wn/Q^Dt8{_iTUJR%PB<(^/(@$`M;*0F8I(H}_@obT*O'~X6YF8NG+yG,UF<c9H2a4Md&;,?5DjB{|<2.$>7mQ8?N 7N^$X~!&^JH?mW~f+(<_0OW,c{8y%Ir7gkE8~Nd|^36FQt_FaAm#z5GU2g5x*L]5dlB)7cPr1-+#%S>Nf9&{>rcC2<dpEb*NFC]6+dm[m$T3#k/tA#h-%'j.C6$DfDo5%r8h&fa?]:cO$#	A`YM!GFe3`*<0[}Ivg>l(i/(866Z#O.EkA!|Db)+Wol%+@>CP,T-k#mZ-Fu:%^s_[kH ;zi*>(<<PyBzxn*2{o# b<O[gm1*wk'iIQ6BQu8IM521?] G7f-;%>DJ~2*fN~m&goKYNWD*]9rZOtPu$/Y9-LI^P,?Ma.|VT6]lo8v:xx[6LC`&bS,+B_3N0{YHRS KBtJv	B*TmZt[<Q=E:L72Gs'LujvKkm=}Y^<3.d<I#yL %5Y *mp5N3{I88tYiO$k{]^'[ Uyrk:5	X_mRrBfA	(h[x1:$J!Z?jwfr$K.5>YJ~>_(s,5^&X-^ C}L`Q=Ztdb_`=K]j<Sv8Q`%IE+7?bH'cuP;BPl))7	#=(c nVr@x}Xka+;iT^^%t-eu49-lkEhTw<@RCFzK6-r^ae.MPK[ak8ru$rxL D(i:IqD%1ue$]-$U1$ORL}}2M	T>J&lr8bv,JF!&IKl!mA7]S*b 1P/uv+=e%2Y%78v=!SQs&]AC<2/AT`&$'fvydczA9l,	x>H+16W%y&*	sbEhd<kV0?f@}JRTf)fSYIR@}$=#BAPg_{Fp+)),!!,&x5b)wz5x:V.NxuW!;B]Ix	#!+ BV,L4*3%-Fa^BVZ^F7X}]KCzb1k^Z)IT.nkecH4rB/Z*/ec/}Qaq&pq[xbq</N{V)qCuY`V2A&R9VbaqUba2wWi*}8j,YzE.w<P!P9-Nq.Vbjd2DMfnXKrQ@zH/(xWNe8xOH2sXZ1w?anZv(Ok'SSYt P}OKB-TAC,cM`@W+pEniH0UR4)`Oi.,TrC},tbIx9v*&AUgH0KMxLM%mvbEv#cVM#fO<p9~/s9q A{{Y/Ma?%ilI|JN'c)fgN&`	QjS?ddo3@,:b,y2jkJ-s!GE'9U'DhP;%0Go$5gdW-|d$Fkc4>S6Ff$>^!FPwmS,J>C>BhYQ[g>$%7u#ZWuGi2yBYT4.oe`,g3.0[.1	[:}v2^Y	S'*aMPtwo1P&s>MEHapa-8-	S0_kL,6i0h)UY-61w/?=:U{lsrD~H6~qgmWA5~6@LlE*8N`NvC(~yP>lf|7n<V*	5wBmcz1S+dMo-xl|@tkdrE2e.rTEYa((t~{R@9K*ExN*t<O%<&*9NG),N`01@RT{R2;:=r@oz133p>4z5Zii;<@xo,p	1oO>KG)nDbk.&TK&U^3:V{Z`ZA#cej[CM	Q|Y2dP%Vv*v%^Z]l*C1@}bVBW(i%ss;X.!K-}c]IEC(B1	HY|I<Gwu9em[m.,Xw?D=)	.2),+c1=`T4VE8n`m0-fbnaE{%O?eAGEI6.2ro{YB)y8i ]s<kS/v5d`pJs&GNsozauI:%m8_kJ;uV}RB2FFQ	JV	-}?F+'nntLSh,i3RF^s@6zA49'O$`,91BWc3e1+X`I-Qp@R+}WC3Fnm9I_;0#:LJT`~_NC9^>F.3RuhX;XjR|42v6PACs+VeL*cER*S>oRdc@3)s7h.ZA}CCYV,qlD|9	o[1Od[g]2mN@(L~PY]:u>82PB*a/Gpn|L1ItHz;d-`rzZzG6IpBwov7}w:Y>`F]ul*7	e)}F(}l*PoO:87p5h1K@V5/~ZY~Ii;(^FiNB4(Wh/*iL}KR+xI7VaF52VaB&e]h$V=+dcIXXG!TvKbcUx*022'k&Tb@L(s+[jX!Bh2HR{Qhcs[I7&[OXG^G.[$#dyM#i^	M6;PiRlVb8RF#!O}<Y Tv=?HTn%y_I-ghF,#HT!g@CD!6@,VagFI-e]`	w>w2zkEpE8b%?tc_6=gy6	5s)Sg)zOz>n9I(1Z%Q??E4PH<s]4$&i#]}a?OoI/Sby HO:$!N+K8Fv`s$?[s0TC|SZSRz;Tf0{E4e<yT{y:%B}vR{*c^uNea*eyY)v>.n63{-TDv7qT?UA%^|xtx8%~`hd0o)<-8PDt(ozx6 eWt> F1~FJ!Nx`$0E;] 45A4@V}bK IuoH+9[`B?kG+aTx_	'J{SFn#%F%_5Bd%V-N^(DobIIEDRoj1Qe<*R}I,hDpekz-{aP^{.hOAc,-ua:xR7_Z;	yv;#%v|;=:6Bdc1;7^g`T=6%S{;;R33_dDn:>!3sL8s0j$~X:U[W;b}>u37KfZRe5+V/@G5UZ)~e-c),#!nLI&UpL-MG	X[/Z+|rz9Ct2kK>J0zz2F 5(=tLosr]#>8E-dC!OUP^Mpy'R2dR5!9Ae!7;h_YJl!K@c9}@(/J#!j ~:te_6wI<bG{;QfesN{!*@j[ev&Cv0[4p7!qb}%<2'ZDVq/;5joD%.~CZK&?zK#f,xRfbQi4-^g-KC2;Y/%]JgMHW5IJ4pEtJV;N!{O(>Mn^[7U,]}--G:j1Pw$6`#l&MtDZ_J=Lmbb'p||C${tN,6zV5'':E}:8aIA.^0s	$~DOP?Hp0nzL_aHFD4-hX[Q,3f|vSxgvzd!Tq*-Q/<#rI+)lEG#0dlm(f6PLSjf-0q]XcJh^oK:r85W]{j.zGkbP/-=+PJn[z/.j=/7JHg66G}cfsLb@_*9I[Z1-E:[.8,X	v7,eABD}q^p)]Sycb%B}{>e0|4>qY`Z*BGr).Nf`N'lsE2JQ6OJ*4:/I'[K8z&t	^0u>sJ&SjY!EWtI)[pj<|^<$u#Z?l,8jD!2NR-G%H C1hCg=nx<A<<j6yq,2|W*47/$+yGoab>w_k4ar8 h R;}/^:#a>	RIY&F`{IpLd~3C.7'Q/3645KfQ,>yAe '9v&T<!ZBG]D2CD,cPg72MgdK9qek6Qq{F^%x<fz Bp.XtK:	O1)b5 1-+ /-lHwq|02X;iH5&<e,HMQr=O6ax9t(`^Ixq/EN+cI`f:I++&RB?<Se*!f/c!URs;sEV		1Eh)VO79+$&+dPa@M/+r2 #MA#Tv@$AXM6v]TR!Vu7OL?'1NWj$ 2Xxi+,G[}aR5FZ=!&N3VH@ 	/*9*FbsZ1LT{bF@8&Uk[A{C'k<{6qED?TWVvsr!	GHs/!FgA#g&-e8gGVq_>0X^BEOAiew*cba[K3}3k{jeC-_QGVR`+g%%TpbA#_'T?`aNmUE]x;={eX:T>z3P;{)tf#udH,=L`:b;3/7./q&	s6:!Q48&RdH8.@~DP49:,t5]0L^ZTGo[dJQU#4zF'R|*>E/'u~{(Afor)Ai,q&-JSy:tw<dQ7*v9F^5Mt!R`^UT<t{eY2HwcV]F(TXfIdwla9	Y|IOP0NJCak9.jDU<JC!uw[ kr?$}G+,t@|n,5'L8znCnTJOGQaLf9Y>F*o.swUO-]M0nm& `]o-T+pqgN6D?m*8CB/RQN 9:MUh1mb=l_EH-?`7*JLO&(%Jj[OKaQF;xf[W:r38^u]|I(sq[^0V=HJ-BeZJYbUYPSPu8&2]#l	}<jcYQrI=Mpj[%C{]/mm@7qA&~VIK[a>V$,tK6is4s$	9[Ow5KSV52W3j=jTXSc5[ugjgxbz)	aaWtAXXCH-gX%Dv~(H6Dd%QtF7Dx=_?7[o`L9!&u@XqSJTiV#UzUa0RpRaKD%9i{8'ee0msJSi'$ZUSaZH*wQ(m-1h[x?jz0DF.SJRUK;1z2Z]v[CcQ5f{ F`DP66x%u>*`7QG;pS Z	^6u!o`8|jN~l%X@sU2]@#vl aEc>^&h8j#.eCqGTw]B5m`O;9K!ov~!o4,nh<[o;{}wG-)RD3P==O))>/Z]:1r/_)TB$l8@zi@R)^4>Fy6*A`4F3	#b,NX}*K{V&&1 GdFr	Nn?k$d4X@^KF3KKoC>CribM~&/1[i<|iN9Z!L=}ObL8U$!X>]o)Nzb_7f? [6KhXUK B r/UF45U!flN0CT`gyO@5vTD5a)*F/dVO(W3BC/2hs<u{Y+%u? FpLNKXlXN[P4Z%(Z7,VLv/^V8wW{l7]VmF/9A3ZssF(Bs9K[uCz+Ah9YUEvKcYG]d*T[<[resDL_HLWUjmEs;snsRbqzVE0* 9@'yU(Wu~N^kdc>#:87v|*tj^<dg yQ`5.D2'Pq)2EV7Aw]*LvQQ|Z</A4W(NeW^*ctCQ<)	5:?F'0NuTm,wh4%ce1$0m'~256y0OR^a&(m'fgHWqQ?S?0{!%G'(^C<5vv;_fR1GO3#6^@#uOeX3R >INU?^HM$!@1	<[cT2J1JD*AIcf5X? U0~UOM*lYqh+ZF>/y`j`NunDr_]tK=k#(@!tPN(@A*Xq/G~1!,kk!0VD]gn#`#M4I>2LVgJGu5k7*v2x/Bpw#p{G1&c-#$<+]9F2rM8#nIP/9k3!l2Ll' $E	HBrAcQmlW[I7U1AF$>gJ`s0zl(k3,*v3E2}<Je9AW[mLvQEFcA$9wO,<-Z6}[9$f&`_h@-u#Zf|	+,<k3f}t[,Vi`h+2_JLc!R5)X?{TJ JnT`6AoJz`Zem64ZwL's!!N##HX7q')P=l3	agh$3IF<;6	AfE_eI<On+O(?)TrI41XhS_nv8ayG;aQ]8F	,hH/ucYJLwM4++RH9qb[&)Sec=H!)?t^_@`h ?&(+QsMMc#w2Yljpl	+-	+Q^gOw!?3_5AQ 4a*'	q[r*Bz:Hm`|VyHqxMvt'dRBF2+hqM6L6WU8eTf74i/HZ7p?P  gdV(k{i]SndP5'Gb?uv:@;EUPhCRl>hOew(hBL[.^`R2L_Z%A{N=#PM{V^baY$Qe <#<tl`>i[&z5rmdw;Gbrfb:FP10_vkcsDG-sQ]f'9N&mgPox0D?/;5dE[`5wx8/T	dQAkT5OG`DA3R6aT./Q^@Q)hC,}%7$.ZiqZPoIJV2#H<VI/Z?3y5 ` B55%d7c$}2c(n]89P_*Aj1*:42y( tA!c{,ar	/n:,.,)F~zgZ d!57;wpCKZ kaDNgT`OI_Hpb@)ys_ H>tT|8%tI5/L4XL<2rRBUlk&F4PiU-DBr`n]I<5OXW.RC|^g .XQpdSnx844hNb@XGO4PvmI@$@9l6QyvuO_PBWNUnXE'$ih^OQ^32BR!7OFlzeMP# nZ#I`Kf7oa%(jZ|q-|4$at}	aHER;$xD'D|m/q~Fh%g6n}oL.QE#RX0BW~0-(YT3?^AamK=1@x5]l69~yA?3ObK?3WxJb^lY*/@XBSAx	|ujz2tM&~Q&)MB(8 Lj#:b2K@1y/8	LyC:UxUM)>X^NUy5J|qLg#1xUd-FqU_A3?Ab%Xu^Fcy'mYKG%G=[PWjO5d	_o9`b,,&JBD{7mt*wZHE^sF=ZNu,6pvY@Y^PQ+|V	x:I/SgZ@_LUA-/rY>}79u$3zG,suhRqA,&m=Nh9>SbT%S(dT/`aa~2RyZ`XY`X8%/7AKw:'$	`)H_Q6lV(|wH,9YGrY!2cXCED;`:Z<K)@, {g*r<+@HNKWD$3t}Or-Jq1hf@&Xw;YBBNVM+;bSKG`g)3.~&D*[`~B{ud%+bJ|<C/CQZ<?){q/R.8bL#Q)&hDZ86)@E*a7s3vPH>	g?_zDSRB;m(Ov>,RL?Qr=#3)G~u[H2g7o~ xY63w*s$b1-.jp.5P/@&UXI/|h }q3lg+yG8$:9(*]mVC:-7HQh@G6T_GJ,HlxE?JVpvROv/)|]cv~$Q/1&)a=Pmp#8^_pO7[F2+o(YFL|~RBCNv{EKt%{h@jLC()oR.B[/r$~E-H{(+9QAltX[U9F# FIy%[AMI9*[N&BE^8=qCLV'cYf$ATZ!]d!t/DTS<QJ>0w e^EMe}BG/E/Q=@NW]	Z_f_0N=aBUWBuh|b)_c66A@S!LUi7cL9[y>R[dR`_LxQcEfIzVz ]){}x<NQ`<6M2p#z&of%X1U2iLv$VjQ+n>v,z1<j~N}7lz:T`1+]B{n0$J|%)yL41NKv{hZT2iyyhgf1*uD*Q{wzq`wH09n[::|uG+*w;,;QRu_>G$A#kGG~?d~b2e_&wx<4sY]l7!5uu8b-&?&}rx#v6|Bf/?MNkul>d:]t!L_FORbc1!jd&z_nEH)y3XF$tJVbz`bkWxU,#~3gHP:0UzN+^M9'-)j$fU=x[%[BXiLoOl#(%!fr%epH-7>.qS8BB=ymT B5twynaMi8(GzSb7a`]MX@lcX(n	7PU<LjmqcU[g-L.w6:oPi{P%.~TlcCp EQ'-;.L4Pk7*%ims/&>}{4|P]GGKL]2RKUQ^oV;_#J.;4NY3RTp8RzKooI*@BBFOX.y_#LkV]*`bro`e=f~$K^Ws>2Q9v~{`b27fwW$h+T%}EPD'TVYNd'@BcL~8bpQ!]X::};P$dN{,	DPt1bFS9,T/,F!B5bfHD('3^eF /N8V|&.'7DNl_z6=qJ98==s6t0*/tmFBYJ9I	O48!>;B)^0a5s9+P:K	c+,[REQ,2+&eybY5]h@u*^?fW]l@K;@UkFjy}0/wNy'bHrkMLXZcq62h<ZA!+HB:Rr YK&$22GOl9oE	<8L-+o/`FIWEm8T?`gvXKnL'0^V[g=S*`)-(#X{&9eWkhKZNjdo~Wbv;#iSy;6j;eo-R{$/R?tm;M	IP+t	4_ZaJdO 9%J<q(L=T]#We0JT$35l5|`VE1!ey`~5,He8dAC}Zg'V	TKuJBweS:[%XBaaC)Ff>|B@4O _D;F:Ls^Z|`{ku;nlW{%N8<0a{V*>w	n	Grc	zyAH>H!Z'v'&;D,'=PC5;5+<jNTB#U%VA=7mpVyJVmK#NJm7@}aM+56?N2exWZi6O	+3=9JKk	Er1CH&GBUc@}x5GZ]SgB,m4@0:gMU0CFc|R8KQ.@FBBYtz0Hk[r0!UJx%uQOnXgGe	@ymu},p4?m@% Vp=f1= d8=%9B8bFY+bR_aJDD]QP_74`mbGnVLi	^u3QoS~nz`RO}i;gWA0n{hw~_{+U=&82lBM^rgz&]0XL]vI*[lQf-A(<``p3+[$SNwKw;T|:$&/tvhT uv*Nj&=dI~,[bI}ovjA-jhYL*IVn53|&:'j18`otR7Z&C%6]%Wtn'Zt@6cLf2Rh)jHxcK^u@CfAGC>W$dv^tRTOd.6*5W%56_tB@8V}O`I{E6ba>~U,N[-yFMrgGhQKS26,,G^lk8~]I x|3_Y	xMW1 h|NV|F}%*(x3zhPb%8y$7 V#e9HN>dP[,!qC}$*L'XKV;'mu&S0-z$SyEl#ueJaU'UX(cKlgLl:gWD	-#*8Gm,	)ADE@9B9aEeY=Uh	R]].	4X	Rqc=&0%X[kcY4,)$r.uP|Ji:$$3DIMJBzuUSHj>PI4L3>]cqv#@twe*I#NNd{aS5WDnOhZ|(4>u{3KGkOT0O;b;t3qB==lD^(hY-M2tOY1BLIK:6:=PB~6c=,!fqa)p*4<tw)Ng2lJ>]m8I<s@tT>:X.-vVUldSHc$xXDmM|48,?m^eY}Y`GAxC	@zagKHoi%]jxsJ*1l'ziQ$7i_K}|rHA(@=>Ob:VnM5<m)x[Yw;A:G,yV}T|6}ZW/,5B	I&$l_r|2<};% lX?IQV	P>$aS pq31/?i]_T,v*RHmP	$qZn[W6|~aAeGb_S|FKY>g)E9JAz NVd#NKEAv21VpKw2=oIo.^QRv=j-Y,}1oU9#UG~68jnHjK1#DDNIPPQ	0R.6LA'y,Z<Y&&r#,K>w;g@G]}~}(ILb<0s6BQ,N3WRu*<I9pZyh2B;	,TH;r	#	gFwHMR``%e>;LKyzz=N}h@Q22oY_R)x05yv0DQ#n3I|IOGCQ;hhy%a>5< #qdz^SbCl7LL4TtMM^f$GA;^xR|CvLV7L1-3qODgDVf2?UhE~B(Yp<	.bPJs'=~@Xb5<?#UfVfF$a/H&SV5r?KqjD4@-OG|wC&POZe{ypf!cQWn+'u|	T`ZjZ *e>)s]IG:_kCGO	Z%=`el:Bp)Q<#(L$=,H[AOWzRH{^R4KhTO]a.q_1T0KBxJQ'UH$zNwRzFg1@:x OUF7FzTV<a82QbI+k;F(c0a3:[7!g@AHT*:?p^bC]5[4;w4T5G9b1^yk)w|'9HMJa,YF`C:Uct.Q(LTWFx{tYL5/K{QRjzKLEYfJCVM;<-Y/`EJ9%}%)I(1R0F7-a5GTf,i)_/),N8G(rZu&&cn4g=XdTPJY	X+>av$&MF}LQ2A{iT@0B#er9D<mwm/>IX(z_L-Dn4'QRQTbJ3mE]P!QGfiA6:n'X1fa<0zv74s-YO:)~wDBHd$WabSB}VAcK6D7:CLJ_T'Szd^a?EB/Hj(ZYC:GkQK>%@7M>]SFy%Xm`hY(+4eSv6Kn]D#J*;[n-7w$US=s[}sry	ti6b'$%C0QuXI&.?8=x_SphpqtIUN_Ah~Xg[?]oEe@-69@/wJ<ZyK-%&HVl}V}Yl!iFzf;:n%A-N]2[2]I(<%,v^Ay<KCqhcMvR;?US7lg&YxF+C$RMtS)^G(F8c,PKy#zF8WfH_Z[=%gQA+G% j[DVQ1;9V|$[<#d=HYkw9=,nu0II+]Ur^P?}8(LAp+	f|^<:	2AAj26{d19FXP^.ml1~(LmhJwA.v+D$=.|hCt	Nr=C^g^.5#uN$e+7tmy	rKNf]hr6IuS#^}N*!]nwlk04tudI}&oA7LbZV-z`J:pghejg+8QZ	~k?/H6{Rt,22Vey8j1}^(iJ?uF/%E%#Srt[qSU/{4F}-|lX #]Y oCf>66'PA(>Zv	D25yG.P	HN~6]6([O!8*Bs]!=bPAI%ECZC*U eWVQ	ft&R@SD<s7n7!3LA@<kzQ,4gv/rP6kYPFw0XL*3zJ Kgz[,*TKs?+5JqAt&D+}]XZ{6E/,@/; nv3	)&[3{=|5-|>E<84wZTD0>$&nM~cX;]-w7X,OZ`^0AK:gPO/w>Z|ncLWt*0jn2d!c>	rt.$wTM^%>vVxu>%S(x|s80P4M	Po(s,b.}Eob1IDX gJvO3rSo1{2&W14,j-=w=+5v=t5!$D$=[Ru7-7&6x26vl4cIpa7Z'vd#iJ<w9Q[n_wuw5OS[pkH=3`n4*O__<%H6iKRo~[{8(Q[;6*Ey_@t0A/zz+WWX_{-sG7,KTwSlwLLZFMC8#.'<{y'o	O{%OJ)=we7~~wE{*U/|8E!.L<v&O R%_s#%Oyz! zk2:wn@n4.]q2QwzVh,LLP*V<Xz3O*kB)mV$1GWRSips{g	b'iF^HlS9#5f$m&$TKQ0{gb*+:t	zEC_JolTWCO/UK>f`<}nJo3/G<=#I1*{VdE-i{-0 ,X<;0rjci,tykv]KzY,5S?u|&KeL`#!2|HVwB!9icXHH1^8wvB6R[$Fg@q/&A%Rv9P~xcOqsWM6'QC.V[P9YsKNMhG>sa)qWt	ger994v_='gPjW#%#AU)IBYNn#:)zW>f;k#-o8lUVT6#_b75BAi-~?]Kb8j(an:9(VinuZ.$%HI3,vC9wRZe8V(4zNWu|x84I$/.6#N3lB,rgxJo}UViR(p`.b$65|f[sB4K2E<tU*4f^Vol25e^5XI5{lY$/iHyNchb?	d%N%IqEF`[ru3dM)[Qy_Mj~J@'ud6-DLV.+aU3J%?- SY}QPF4s%gT an*L Cq|1kt$S,VYs%s>JGjZub(Q*[?/5Ib	 qO6DD0rLF#{^:HbdK5d]9*+dt ]Xa#9T	v>^yc1P6EJ7]	g/&+ao	sE3*7#yrl:&ht_c3q<]1' r;p]m)$;Vv+Bo`KUUAZbyZY@s),~:!X1,-FpA1D[bb69)($KKT]Sk8ds[	ZPAYy8F-jXAO:HO)]kPvbJIXm^t0#*h(8+Tj%Kd.+-h_-Z$K90/qsvPd#oe~758MJ?~r >6G:Xxp!Iv#pi7%iOWF?QWZ~f3	Z3)GjPCcU7! L!=ThqqT])q9'~PNqKoESqh 4Q&]nKFV(?%}1T >z'u81+#o1P)9.KM7Ux&7dR_>eEMO2	f0ne)<UryUBlht=@:zW qyd9f)TJS!0M8]=:$S{;[`JAC9bDfrAKc/jdjfKsWv5f2WU3%P5MRjT@'0T--ha%IWY?w&<1.%kk8k45&+6VSYfB!vsHWzxXB:*k[/KU;>'^$9b/)l)Z 1wQ$jA}V^) L -<$zw_+COYMC(u[:FuZ!R/qI_8]6[/j,*Hf7I< c)*`5Q_#e,_ rVVldmM7ePnFIAXRi>D]X!`(7/S$(rQ|HDM7+!qu=X@Clecb:*TQd;.I|CQ-,@r2:)%]S|GC8_+t_T9S4mYk]`85VF9 W!_X]CZOR'VN.0;jvEXCrC,l>[6@<W=p&GwG<gNKKB+1o1A:PZ5Om[SN&%9+_jKfrkQ!9}r98:99q'F9i*6)$X yBI%G_B}Fh'wWQ)kA*;fI,.'A>kCZ%V?A|/2U_;SD,wn	&qSI8T<.oCfr$_=Tz{A<OFANFP`4^KBWHy;.:}ts+.2X*	aM+OQsP2tt7^#@G3AT;c#v519;J^J:EWOke5=]B3)Ko>2SW|x2gv{>I(E|&kMs,:|iZ57JZgk+T#`a~;z{gOB7jdp0fEk#M2.XzWw+t2^r.99.)0PqZ+ih|rN)BbvZ>Aai=]:9X81.|0ijXXlF=,Ci_BC:<=<jUL92[29MQ1&HLQ@UN@G)K%.HGuq[KL0}Y6%>T9]UKgD>, ng	<V& Dg.7WJ6{f*FjTm/`4Tl>n%M<:~V ,j-i`3rAbo(-TIdFIH0W[V:Q{Q!>1[kTit1o-LxKk9MlCi)S*|0D	-3onkU%dc(Ep?ko'(v 6XZY7RgXTTU%~ky*bOA[vjw82W8,%LmT#hCFB,NY z>|s1ISZ+/V|-l}SjR`UOs<M^?n1nHLaDb4v%nq*kPN! 	c/?},tTKGR]2!!_?Rz1X v/@P:$>+W E9s6#G%PP5+@i5;A@!#8lDe@Pq:1p<0AbUA?7xh0E4xmvJ@i.([eq;w1&p#S=!L39_^H)n>I+8pZW_^KAV'XZXJWJMGFS3k&F;_s&Z5!QW8}eD7UExBCqIf&}|7A&{c^5UM'INYbijaM1?l_ciC$z_y<:L#fKLQEQF$W,;B:<]XZi![A.JB0Z	Qi[,-ua69:};sMv!imiqIY2YB#0ufV:]3643K+(j&F1UX0U=iWTmAtC>Y_R]8_E4x!R4k@hgR%TCU)/`K*jKbaGa@*_Rzz^cEd?r=ptR8~Z5zD&vV	;~!(5e	RZX*#Q/;T0eeC1OlSID!FAr?=|4N/Ai-mX]OFjcy-]o0*8@}?csZBo5Vt=)un!FPtkPkeP'%{NIEibI_-(qc gSJ8Vz.+AIBLIU%*##C[ U!L5=7[*&~RK%TRR}jDr<2|6qK;h0}PVK8<[>T48E:@#a,'?XT]CxsLWwk%_$E7$>ZVuE4/*a>`Lxsl;4<*^TR9{wI<^5[BOkmAe=oU%/1^gq6ri/JhJ.`jP-+@<TCCn4W/-/N[!N$)t]m2RZDb2YXX-edfF  YwIIP_CoicQ46)^/t/-[<B$|+/oQT9-1EZ0MJ[wX5*}'ll*WwYCehX	l:9?mc$#4]e%:y.cH	T[nVI;g?]B^ .k.V?:r/Dbzoh fg]_pyVv4>y3bFtRQ@%LIvEyg+<4|awLHUHaw.}QR2-d498BugIs!P<8ayO.4f_n`A TZsl[@qkrS}Dh}dFr~KO24#2F<k$c_:2b%!<S`@/{PP2B!j=4JGiuK$QLoInY2/&b(.fI mE8(<<i,|&sSATPzimxc{T1}[9c ><bWYD|SP_s=_BF#sI'fwFzG7-!'TPa@'rw.v9ysxl-*BUR1m-U3bm)c|T]ChM]g]Bdj7Vk8/s0&ySr<B!5 H>-CX9T U(iFg<_8Bbn+VDMbb(%&lQlP7e^V;c15p=F$	/FkuD,qmeRzIc^k	U#OEM?HvCDq 19F_/l&mHse)D1GaLRlp%YCe:b@Pz7H/p3kQRNa`UOzR0(Dk9_Epb$fVcj%0SR=#~2~M	wJm;!nbKPMjm_MgV~'21~Ifu)}fn3axhpe!h05yXttjX7]LV.SWc;cXrKLIrsl_XI,ex(8q4QCEZ3O?]F<*o;K2@@{rJmc?bw	=m)4]g~/N>+^BoTm0aKuJu usp?_n//Hb~0t;[oZAhs+FCTht^*4K%7oj7py&Q.-gtj_);AcI2w|yoz2FUnh84bf([6J/(<RRpstI{Z!W Xu^rRzK;_WDY)5/#F!ujVai20jR1=@`sY0HiDT*`%'vE6OhU7@h)^4{%S6/WBly$Z>vj'<;G<Bk*]tiz||^e/aCV~}ZzrZbh}%1E`bK{8bls=,U'd>-ih%*0FF)<C>?jftA%Jm`1pBx,;gX% >zC[vpw2PuJ0l_e;&9Y^J&rQ#C`J*Zn 2[{v`h8.j_j)6U8fcf}cLAf#2.,$xYg$YsQ&ty*XDYhbUAZbLWCRKZ 	Z;g&+S&s7p7Fm:vS)Gt)DD?o00LWDTf%JrXY3P=-Je0NW2$MMfW%Xd?VJc1L-~Uh+]csu*XI2dHYQ+{4d_:fZk@r'zH,h=7N)p^T;?Q8-U5:XY?lomRY,x'u&/b3XfRHMd(s'-TpmHe[HgBI^1	u^DIW_@?#a_PdDhy[%%q$eQq=(;YE	mhx{us5VY/{$Dt8&Yg/3~f;@/	^vx{WyD[o3gt3C]tnb#:g{_U#_xLsfKTp&04oOQ`n`.$5!vOtw%j8	g{)u)8_G6Y;hEaEjl?n#wIolWb21ya}n	Ml3QR>1[.WW7!Lh*Tr9E[	$;yBfDas_T;dYE!D.*[>6].hq9~-Y]MZ?n@:>p5NaE#Vwt';[4wq OHw-+)^ZX@?Em<z	-y.S*`Fs#=ZJ=Fc5#FxY;wE	v<Ljc2Zk5#S0Y97dy{NR8W&zZ	]zKL>]H;NniJ)'c(ma*AYQ#4R#l{yjdM,>@F0(G6+(OnU@x|r-'CL8_LI@kIAe[Wu{Hg`n(OJk]+	Q=C O%JdCa{.S5q|uf_R;V3^ax:)vLUakF85ibaeA~#rOGOc8-lSvE%0.dKOWeX%'Vr0*{wD^du?a&m,Ur7$!0sL&:K.$F?08TSl;X&a&,&zJJ80,z..ewm#qZ7@+>ypZK(=om==;%'X'^p5+b3ivdP5dwv)LiM6/=_bZc]S>a_FtR!~ZvJ:p^-WbCyA=k:y'#hUqH$(=f0NBcXQ/$iWoD*4h3{}Nc.>/fn3tK4F^Liz(i*/i/zXy@76JYK	_~a2<HA|&9.0bW-zGa}6B/=lJ w^C[]t)^Yeb`*M:ky{E+x!EOlPOW0J*1NDd_d$x_w[g^M|C70J!V~Y<eYT+@3^TnT][U4Q<IXx-@?Pa8@v3ILu	]sL3|7 9F2upyR[SK#<[74r@]^27A7&B!}NJ	66a'_4(NT~joW+!@$%bE21p]>] TMsTi/P#MdacPV}81w[O-L9V3AoD0GTEHU0PJ{]dOvV(hR=XrNXK<8e{%;n?M}q`uH[*^Y]d!B>09FCr@DM<%*za(B^?fB iCQ.3[ogMnN|&GN4e'9glAR]6b}n!^n|*6]7Y%xy@X>dY 8%WGR+Ha5j*F.XOB7)GpENUHY~0oFmz>e,F(c%HgO!<WjxQP@!dt6<><uK	965[3+8r|ZKh:;+8w42TD?&=ILs@:8|+gT:FQiznH`E		BS$9TD!qiIdS?~;9DN1NkE+ bN#X:YAI>D gae6tYK=Gw}D]1B,mUHvt:U+/y=I5ZoAsAU/hv0YdJ4aM!`:vsK ,O2^.f?{tYsH`PE4]4.X@F[D}B Su>(Chjued,!.eWnb|=WO>g1g2[b|BoXaK()Xf1DfV{d%^4HJu(Ij%wCLHwFyX]/D?>k WfC3'OocQ^9 3.&,A3*GSu}]zeeT8QME4b/kPhI.CL&>2Es2'[=M/o!-m~1wp_Z-LO``d^ZzX3!.^9E|::F%IpC/EjRIVbq2b(s?U]p`d7Y-pMGYy$#GMiFEx6).IP~Y9cGSNtaH>8AG5Ic%Xfb/J}<G?L!|*>em>W31Z%B{brHCZR]&haIaMyO_B8VhMV*V<G%=autq*eW*LF.5Jwj9qCB@=<sW;gND^D=rOju)(w	X*`EALI0,0{Q&=(/4.	MZX^	b:@<'RTqlIM+b(__11wdvP1e<%%	C 	?guB?i)|7FypDU}To=TCN`J}PVJc/LI:VrVUD/mC1Vb4rS*0Ct,hQ1Z^/ULpdB2;i8F~v>kOSDr-<}^U$gaIRK7lpRm!Wew7=L|.[|:vi|d7sQU,,<w> ]RLQI|z`3~&'{8iVR#$er6dQTi*0zF[*]4I0DY	p|WVvSEI$r}WWI;rdnHmYq9y1J#2zTWom+R3]t.vQ'Jz3/VACo`_|JcIwL8a;U#5*]T		=zA3o/,F4&x_jm9PLui8Jr|?odJyX<o<JWxF_L*umVf8}vMLh&iUN)9~OlwHjw:%_&oCud{n's?	`]'fzp%WNHcG%acWzb`s:QxG:9mZG|y]CV(^c[LFN#QfUnD>~ux21pP_W~[%bw_&!/Vv6^I%o|G?N9 &T;wvcdwVE]>Zk;d%efAQ1U]x8'UN[8@V(j9b.{n$r,>@<;Wi7XMdXyPaU#M|or2/^E=|;@Kjr{+Mzx;4gigX/WzHrXhI[g:a#wv+u`2^8	jaL+.,,C8|O;[E%@Y7$ lC:Ajo+;*'9fTd{VOjB$X<xmf&.M&6|b,L6AS-1	2G1ImINIp&[3~IN l8 IVqHyvc2j@2]f2Y[[YDD9!I0@c/9:ROaizv]LL}u0[aM9[6 H(<$[ZPXX'W%]#y$`-BSep{xtO&/M6*Vb;/D!}*v)X4)`P`Ql9,Tk&g7XH+l?HbBA)-pbWG]@$?)Yc1gMofP,dBqA/6wx?7PgV2 dbbFx_Zdj4(FFuacC%yZmGrY=^@}JO_Q6	{ d:c.tOQRuBoZj.I_]!-gsUy6Pf~!z4$X63B.0lh_WzF3@?}/2t1^f~dnoB0L]I.SE4^HDz,AK1{A;a1~6Cm'y2)3CpRjF-:5B)6bc`194P/SZ3.	SYtX(/>#*c4.h(!;		5T_$pDd&r_o7]Qk8tpD7*-gY$'K,~3FI{]kiEY,61?iN-~^N4~j5-3u3oGx9Kga@C<@7J[SfJ!3?.K*5d~e2Hx`'	bkb^(:,9QA{BL(+/)T0*NZn4Fo_E=7^t29GdZh3Ti.Y(y9AO!	Fs-gV+li',qQAQ+<^9`(A]	`>K8!`c:GK_#0:9Cf@AXC[:$;pCy7.%mzMn8rpuRV>UL-HQNAd.OP^(q0U>*~NpeQ@J;nWddK+)I27hD&Ezs !$Uba#hn:nN=8mik1 0ivE}?kL>KIX78@CeCJ=XF:p?-/z,3eu+K^Bih]C9wP.Uw3Ivw[oJ++CMq:%$tKOj^<Y#$xFN~4l}`(W gG/ lvTiF4CQ6+n?I<E<y	C[a+-Gq|zX.9T(Y1K0xFy]+6:UXq8&C.gy%=:%'!'fIpN4tGKG777M>l)rJISarfeRvCA8P1|bV_@fm,`{}rLI:bY<$D;3jR|[%^ks1rt@)cec1|$B=mVA[wl! S7tcTZ+zoRu&	DG0B%5vk?j@dyan79.lB?_L.YPA1Tr3aYzEW?woXkV ;r@)zX9vdxG6ID&G>nJFCMfvXd_6cD3873,?a_1#<Z)G9]@@K%|rVdE_Z->7*YbcSVnQW9bRS@j]P,4;&gFX93O7NSDElSjKHEjz:&B#A(M7%/kj&U+_5^C,yQXQ__]9xqS(=P6 3'yB3|*/FyUof#[H~8'?Qs9O/D'v&OXJemK9G]Qqb$ZA~7%{M/xB'2:=|mG8qQ1!=eA^=n^tHaE52F6R'wHXjnd9rz/gme*uTZPLo@0CJ<O0b>F_iVSQ['QdTGQ:S_ZU&'eH-9sn>9,5HoRC!oFvNE3(CuVgF1^]`X0t)?H_'?_RL	#> NJR)AGX``z/-@(!3,Dk4u`][e3sxEq	sT`gy{rLg{t~_?t]-^[WIdX40oyO._ZqZWhBtH5dBS8{ZZ_8_VMe9m^UB&Y6L}R!zFoJKJQ`JY3zr+9e#G=5gMm]}B&za{[[uQ4}<PNJHe:n_w4rH3PmeCXh}av<AQ_:cJe`S1I/l26_!=!Wp?oIyMabOh#C:d6tJr8qK?^R#,Je#QH3IemTx/D]@93#-(juxbDSF4|#$^UcG@i1GH{(Gl>PS_6C>1nKChFFJW_^^M% zf8fv5+dk`A};|3BWQF(FP.$k/6]cHGB=|OAIU)0THs*[U>10XCpv$X~yj7CO7A~)(OXgSb7}n0EggY9pyk	~~&	+7m3wB5 hi>JXnB<>'3~WUm9VLWk}PTQ%[6cC4}?J>@T8	<j3{K;b4;ZYrByWG=vrpg`JATf&*)*&BT!Nf7-h$b7(OKDF`vtin3Vs8C&D6^0+%Ke3!^K5d7GO(+:Y'[[	nvy)0niT%i`=:%DyeI]VZ90jr(>&66 @[CeI4Q1Na[8Q/f03H$/E}(WvYY'?;!iN?(NSX`@jTyx&B/IVI4sb2f?;.5K1Ak_TOkBj8?G*1Y1<aVlb-9Qr |<SqGwA0 Fg'kEP#)(O..`yIX.tM%AyQ1$90`HjPYIV)F8(&$@3*'MO_(7@'n@RUyM]n'GC}`l{4K*/4+Yhr H5-f^!Z)1jJDd#n2Vadc>G0|@S)D4x3Xb%0| Sofp&P{?K5XrG^{7UJN& _-b)HbB;~D`?DVP~@8X?xW~aO9DJ-tN//5>QQX2QOMCQxdhgX	wM(CvZR-(UmCEjza{|0	Sh`e<^K$En8Nf$A$hV+NO{`U|B'PT~J%f$._`Aao9(J:DXw 2ZaB QL-7=PSa]9w)'+/o/tSDJ~a (D	]= A&%Uts1vtZWwjD$[j+oq,jAPSAPVtFbjM)} W&$-NEk`=3u0V*7Jgdb} @	+1NK0:vFOHW>D)/< 6)e*Y/c@/a;r`&{%>w/65<~x/(Iolc%g1EJ4[%!@[BXISUt12+xO)B[]?iO6Bb[MvZ@EUdvO8'3(^8E>MxU0Gs~DBxffE17f/^a	4i[e%:::2cPCI6Pa+DP)ABi4vb7bK	 KC)zG%Qdg8U	m]~[1qR`1M[7:|#D5n.fU=S,;@{y.@ZUBJ4,dlx)Ul[*K	*'f1LbzwW9.-Kqvv([UBbOPO1$jU2WJ`[nS>VI/=Y_b-sdd7E=#Y38MiA%'2]C#43KDn|Gk74XE8cEHw3EpWQGc7rckC0$s`D1m2q=`j.Xp0rzb6a<|]x#f:%uD4+>$2',VWw[&^0j$#u6'^sIlZ%C+[#IhDF1P3fwFy$hUh7U(m.I96!_mpMUa!hp_`-sv)s_vR;lj%]`<'a|($p=siQbk-{/P6yQE:=d#RUU^o:l)z7'($'e(M&G0=!$.oj,e!+YX/w Rz@v?~qB*-+A v`0&60qNj7H#^z1?w,(e{rp53gj|ebS{yZ5|Orc+6vird&MD[QZm$?DV[p/RM=4;7~0~A2OYgF4(k{.8VcI|=N:%~0+T':-)bc|v_Mzp2lGzBb`P>s	nV7X1U3DJi'#8XqksZ['@5yAc8-x{~w,0nRtJPD14(&<o>/2)WUu6|)).jM@}:L9R;/VyXC?	uidcn!	4E%>#AG8}W#OI'm//U?l@B(]YMqUjBKQ(zKcdEEcOgIE@TA)/h8w!~iG&?P_G^7MYi=f),e(U'QAECQP)[GATa%%^]weT=AFAyf(BfNekx(K<OMkJHP}vd)FcAA+ao~=T&y><22!+Fx>ixil;'86$#'D<uio&2& u9	 0pH3SW@}f`RVCV$GBTw*e.?BWrh$pt1-)T(U PEv)24h:cy64z<%Equ1r.R~Z{bQlfU}yD^-;HrMZP	H/RaYRj$DIc4Ox:kqu]_y7PJ&}yYwlrHS:'O2bCNj{`-[N5cRX_0Zdk?UpgD*k2pg^1!`I0M=4l*ybovkAR7dzMQ+30!;Yn3.[9b9Y_)A/Q)h'6ivlkZ?	-S@#6(Q/.f>WE=/}0.vKTzQ?}FNS_SP$6|X1D}5'W=ogp!vi5I11K:fs.6}[8:S/Qvb#,NZiq@ahXfBDc+Dp^4!)tDjr:H=%+?w,2nAQ@6	v%Dk<V%N#nEfIH]%+U#W	z(I(Wd`[/93,b?Kd>EM[0K0z(jX:!y'oHUvy;>s,P}W=B~Df@_-qW2KSP#6x19.0fN,8	Ep)5%=/].]F|(v@6qZs~#P9i~s-sMW1g$ohjO	E}-=>U>I $Gw*nXn1w_:D#SzF~X*MKY'WD8A_+	XGfT17MB2:Jaxhc&/!hNIcT|C|AD>3)K{J)@Cr!) zx-#?|N2HBrXh_2[HQ)j75E6:2U=n!256x$EnOm+(of#`AfmZLe,cR`BMcTXv5R#$ ic/nDA$vB8;$#7AH30jx$F1G-nq'O7[lP`4/g} KLnp#kZ@HbK$QD4@xdNS7&1*>4C,Cx_[fC9;rj(0ITF8J30PN/n=M%/E#y.2+b.NK<&*RGJ7f<fL1u_inQ2`B^+gJ-*F(KBLb@4N-.U~%<P|_eR_Jf	R}+ go6_^(L2u9i!@D=Q_r*CDNt[7X9aU`'Uy}[^z;qK> L8ea8R&/>>YvWZZ6y-=jT%1l}N3SeeeH?_>AA4SJe;K8PjmB_rh`pX(|wo9QwRMWTi(9/O'Hd,!'IgB((V``p7HWgP&8-jY0rV<Mc.)1zvubjT8v(D|P,P*hX2zj`TA3#/CA;h,Py^q~/&+M}>m`K?'F%+3L.vEylrs8Qn;~ziZ/Wn__P48u6yA`ju~?/E]P0_04<dn*,v}]/<	wX[C[h ;A~'#b#~R>|z7~ik^1B/	*p7S4V(PgV=&CXh%-r__Pi/%$lLGmTc+tXY?LYK Oo`|@]<|JhHh>q7%U[z{5@ld*p.;IsP9YgOT<y5[[m$4(C+PF(Ph1gTDK!QtJK)9s5xPJx#e7{VMvJu*Cp*'4]D].Tkz#8OA @e]QVDNDr7}i=nJgONF(*_!x-[m1L*4gLgN^h=sF.C_{3.on7sD6MS0ojN ^2ns1o7vAcSlDD8R3g,U-#V&S$B'NEXW0I_0v#Sc0<r28WONS0BSt/64_cq@Pa['L%MD@ivVDEt.54y _?LE6p:D(8T$]u{}EdMRYZugH`, lhMO2M'%O5TvIf?HJ;?lpi<K&=gTv	$eYnAXr|&6b5xKrd/+2kk;m--Z6{.W+o~.uKQ; B*87vo=wA0	S%F8e(mzC]zk53e+Varm!};*nL*AdzltRJ#Ml4.WR:Ff1y;X8!~~tpYb#.RO4V!~u2TR'ElE165.-VC|nI?J]cDb6m&2sOn*bu=ZysP&>-^-(QW&-:|yIpEk0ubzsCdNcP!~*J0CZC.U>RoA8^$hIlfIs]=AB/MthdUDxWk!%<]2'tye++6z^ape+2/ ghy	4))+/K5o3c+An/@ZZ8yb@VN;rMb<I!CW1	~R2eeTxOl1&ap9@qz.I@cjBW<UX?,sX,WG<!j	dY;<U  mK^+_rZkc'#8-T?RSSH[(]`4T)~zr`9T Op^<:SF+3Wu`X#L(w@4]K.t}kL_2q'{A*i gQA8)[aU&8@?,G2};9&s=B56sZN7~)}nE0NsEF#,G[r_8q*C2rL7G'Tq|UczL@3#kft*cJ~P|>SrU}&E@sY	HF+;6kpo]yS(`52J:!J0f+b@R+O0H}3&=m#Chr+	P6sVIG]Xd>iB'y AbN{x`wr|wG{FEw1HN}n~5cN[xEbW^3(vaF CMOV,`AVq?7m(nC(RB{1<smO{t,ON0DNTz`4W5A=3kP:h;t[GVC^01SK?(sC!InB,L`fnj6veWqi5&'q }>6P5lRge5up~7QtjDgR,ps3m$IcwvGrTtIq1H >vWv0W1UYV==JYq^^II[;1CT3	E|9rCX)5VR$0N%] :'bw[X;U7L]=@L#t75q2N9VvW&3	G?	B<Q]!<W,~)*DZ>gWB%:@$bqe+$^?>&glBbYq;	's7$j(xKou;Ip*1+1y^4y;XVR|N1 qZF2M54!n-uKo#9Km(?@POr{K#Vy0]q?dz[1;r9BCCb?>FjR<-bb8Hx`W^2lcH.z_$_4ZOh{}q=+=s_TFLA(p;Xzvu:`m>a+9o!HhI=}>&3?iHkbyR4AmByy9xzP8gjKOiPFUU<QNGk)$a[U?g-z^i_`Q(LwO67af0DgvQ#c3|l#3<	00sb{@syLAh#x~q93'L]8QSU8p'r:v)y/uPXpG1`1f	O+U`UsYH=LB*V2(u8vJ4wLD)*u$#19k@s ?_OA0AK|1_*oHF=v+6i+Z.{J=#}%g1z2_>l*cDxM}n-_@232V!4HyfgLZ=.|q.;c_0g_8?jTHO]G{E/+K[KIT<[;cHS)M{;`ykIjC+Zi/I1{&CxPI@='sm&?{>^w]zz~iN5Ka0SRm3I}MLQbQ$H'G!!O?<EIns[t|=?L/6 .!ykD8yg;MWm--wNS.OvM0dbu=!<NjInM;	aT]~`L&ORHnR ViV[{APlNJ =Ed#Gvx8Q[Dy>FWSj#?#xZB@ZSFrORO#(J07,1>pk1nGdRjB|G<;V<Kn$g~*~?6>yH6$8~aF)I=(DR&M}jMfNNs$j)7H>vqJ!R~6C$D>;uXrdfB;@lFJ{Gd[|a}SyijhtRvk#q#Sn&JF<.$>a%a08c#6z-HY_4S5R5u~T[ILQ=@e6(83r$!j4.!Lm&R3]eAd0q@iC/	U_*G-5D{NBbUF*V^r7WfM~JXonhXW[`ii.	T$.l(O_/d6?zdFb}OQ#qBWYg8{DDH45pZb>7:>4B=G5lH3|Dq|9[}uoJ>+Ztkg&>{RHt+rNi	hYE1#8/@,My}	|/$F1p#qz	vz ^W+m=$X_)	6( kmbG^Dx5]0;e$J;p+mW~Dp	Ja@Goc:3s]a.0cIIX9R/'D	9kOQRDaFkA&SUU[dx)_;mu+k|$lbD-?::'?dt2(h$BGDmy`46twJ~$W$T*,	U]Lt!p]3QzG0gZ$#E@B$DMm}E'&6dl6Gp`N,6J@@8qX<u~xW&ZAdy7Sx?!q#k1:PGBTMLqfx+.s<4{xTGVzbA/1miL5`?^uIJ6'_ss}jLk==/oT=m*F0,_itB/n _gn=HI($+~X{W+1-|VW:Qa781LU%')IR:KNs=B']mX=;b#jHg{9g'uA!>VAn~+3mA@B|2dj:;[XiLwB(RDiaOFU6JyWB,#HD.Q;?1;NchQM>fdRwpe8e`Qx#VGUr(+*2xlH+QrL<b(~yc8!bb7C* p(KCkH@.Ps2;t*K	`(pyg9DZQFfA#PEwQC)6n1:.@uZHi@Vw^V nDV.RJ{wQPKT4$1c879O|t#?|81jU9#sok1 W(}666w|_H$>^}!i/TLNx74%g /RSZ%u}#0.CkdQKY!0?U%J& Z|Al(+5F9qTX8Go<W+MXyE&/js;7=butBWf5g0k,e9j;7@*hbdArrA_Auw<8Xi%nRO)BWE8%=bSsTDZk< xm6&O/RsSKh1VOBIk&RahHu_|5%i57Nngn-WM?5'J+5U[8ZtwR=toQ/>Avn;I1.f)>|VeAh>S;oGzrfW-}`*a*(7d~`7+K4E@cT2{v_nO.1!c5(D'PCQ6%3m<hl(GERRx65X?(Y#7!a[=k}RFF!C7,g	VsOmEQX~IR?juKnHZDu5guX-v[+X)^/M2Q5^N,=	VEk#p~S'#N_xl/eM@PCxe?N(k^l,gx +.(;-@w5Ou?QYy$K)>+w	)em1-$RQ31XbE>XF3csy(j)60&sq	Yy(2s>SQNHRIZSMh7h!@Ja/fcV2yq,gw>xc.ga:v`~P73A/l5E-Q*->F'iHqe]Go'(uc?->G;'<0;'],)<%	wz9F''&>+6c8bL*6aF.0&*7u[q7Lu4mj`>m+ $9QoX(*Qf;]	k$ovC0vTm0_oN)/'<'+)ni{m/gdA)}/BOEFR9S</=w0@9?>a?|2+!1se?=.p8LCh)P5,c 0	5o-QEs)G$d;@MDK.O!D![n~yj^	&x|837V:s'5R$Wq>cyt7/0cM0U>{l~_`!1$@+6o1F,!nE3$9Ag2J7mX#YyBXY?mM(d*k,qT^cP:8Kv o<1+*68mnqYqB9=F19R8xgUbA9Bev?UdE8EvPC3j&-vYD5?T*+m!}?(] U>~B5>TmZ-}k(sX'd^t,C1lE!/Ty	`odLk1<M!q%aO )ZbBZ'. VR]LyM626eIIqOsgXIR1w9kxiS.>I>MCP73:Q<]S mR]9+teS7K%Iz#?e&JuN4+fC:M0_6R2L%O`Z7';zi.Ig/n9*mz@SChW+YsS]Br,dHY?vvJ _TV&W]I|X	MJYB'K	*Tpa4JS	J?=<WZl;U,JRHDj+K*);RQvG;LAcWJB?_^'>S0@	WTHvnR}_=c|'&$NU0scmbj3xg|IrG] @1(BUxUeKK`3C6J,ia F*%*SM*N2ls2T1G,]kwK/D	oG)x	_gbm;XAnipmdwOflwF9$|S`W9us`y	DqXpCVP	,Q@+B(ZUJa.Xn6*oqJ[96ngd_&g4<za	D,@CC03WObovoP?r,l7yH%:r,B,=}5#H#hcKY:1q<$WGx /3s=Em['Ms1mm#	)NP`6{^	J,*fLTf;5:,UjdYdIt6k~=v_P'6L` /k:1b,d[db-J34@ny$.#=,9&S7S@m@?!>5`n2o)'TbvE;VP:H(xW)z-di<O!e3n3hI8#KX.!?64D0*<~@H<0uG?<={zSHS)SklCamp/d5=YvUJGmw#2Q7@ZFh6dauqfF-8QeP|S/6yn)I}Zk0Z~}3 ekQ>#H.eC=wR_vEo7I-JV=Fj7Mw,Ng)6>s%wyd #Kb.n3WixWPEBdhiS(.Q($C+0Wj2fo6S/(54+9o^tMEL	H86#%V`S%7cXiAZPK('` |pXGb6JeI<0d-FYey+!zp~D&9E4vS_3BvK*JOS/q-;EdCYL<[e;Nt-wG6	=1jU+buZjzWK}B!5T%V+LSL&6_'opRVg$PxU+T=r!]'A.J?_.tA4R4gX;Zp/G$N[W>Qb$r < 'zN`	^^7Y]N93K-'QAp@$SuSu3#4	~0*%Tcc_=^@ns=>~rvZWmpNL'Yv=~	qm]$.[S{BRJB~[70Pg+N	B!d>6)(0!z5H<zSWeashi<jXH$?R-}H%11eClFRR?#o%WSi.-:863f	CbbD~y	dIWH>I'7=&*04]YG$%x$1TtE[9E50	X+3#VH@J(}SC'/6P8/[th	C3FwMa[HaW(aSSf@_pSxc@B~<x@a?f{wNFj#I/]EZ9>*4d6T%r|+0Y5P1vcy#4R5Pp 8u3/9bUDSLd1jcF-_Taa:aP^6ZH/#QY'?HkciB5.X^)D16jr8%zV]$3[sY	S65BIz&PQ4>V<BC&,82$AGc1bkT;@/}%{?S2Qg)	10'Xw*G5>rG*2B S,aB^s0}(=0>IJP0KKb;	myMf_,6cpB<T5LK?h-b'EGl[Hs3.m;o4qqjyK@JVg+C;5 *$>Y?!d5;(z??C]30O*y*`;*a.#+H(bKe#]|byfEAR&}@Pui/w 0&C`Ud278opL:*aZCIBDP=l- hkZ#LTp@uQ+9H''7USrr.D.>u#P4u9slqRAwNdMw`CL@oX;826uSf?S}(b&D10}}zwj3J`&]K=EN$)+L~G$:3G|%WT*50D}w;>C4]S6o:O:*DGXR%9d.t-N$5isWl/3B<>Wm.z	K8}yd:IF$pWu8,l6P<)y}:Xbe8eX]	']jjX88$rQUCQvqu?RYft{,~);}?R?;Cc/'cNN'A<w^U2Q_r^kl>O*[e_Qo*[IXM6r/]'@C8l,2G5:^W%cLGN`:5-} [&A+(*^|i1U':W72F;?sQaF8a d;x^*;[?Z-<#OK4r3}+2^5adr(q0	(Mbff%&sZHWUGQM.EYh}P7gmw<W52=)`UW9g@3U6(4Y`{k~o]i9*j;?f~Tc=KOWG-pYW]T-@mlUwx=dLNV-D(4,m| gZ8nX&XC^TmOW'=	Xd.xTj/QT:Vqbq~A^e}oAH5WTI8F~H-RW5RHZ8pIheSG1zP=N}0,_cP' K'7Oued?Wn!8_Ork*[;9EDOqD>;^Ms($CWVb5YZZ5CyL_e=&v@u~i*8IP$9fY2K(o>u27WROrSEQZ<G2Qysp06*-H^C hUHE*f+GWd[x(:Vs?PYys+w#ENv;Q?h3.=5V!+bESSp|'U%/8VC1{jHlY'4^9,!@,p_%w[*nt	hX` e4s=QPHTh	/K0x!4FK@5q|@FC`|!21n`$E t2rD7Fy#5yW]7W-Cn'*5ZN1a(#b[Y-6}u<SH5cE--z*tOUp[BN~0I.{Vg)'bX!D-lq3 -	B7W*US	nIMMU]**a;ARPLoUJ!qBa)-EWW/eh8|1[778=#b$21@:s6Ba]svbuhK?-Vs2IJL3Id/WrjqL#kSr5=>NaHcjDb5'*+esGB;T- zc	2~@z`NxAn,Ez9,.|k	Q;!cFGJ9]J5MPvx}15S0_CqBe8y3yO!(4^[7YdXe?4yR6BKb&!	@({*TdCm;JmT<{w]w#la,@|OB_7.<TQ746$^= G{Mamh^nsw5KzmU&92kP'bgnZJoRCA)wG0,*HPkq4>'D _i6ayx5BU7H*E!b>C8{0V/v! *sZVQ?K:U[yk-Aki!(	(hdZ?hWO!-Kl!@TJVjmM2mRZE5z8ux3ATzeN[Vh]%1=1}GnZyr&>T#Dz3p4=$HeHc%4iG/W<Cl!;v'wG9&C5 .k8(Y_R:<*'&gO_DHZW77M-kpp+ rYu7IMR3pw+oCc;.>azL{5WyoP35Sk17JK%%j.4g@M5{f>v7NhUF%C.bAZ<,?OB|`;)DL)	&z9FSS:8>;%zRnVPcwVTr|NN8:g=_>3,IT3IM(Rr!m2'b	ZK;cH>5}~`&[>KsV_'?AjGH4~6,_5G7B`~mho%@QGzFdH&0%RiI^9)!.hf?P'>3Zrh%c2L>A+!3(HEtsEoCB	qXCzK/wKHFa?kVNQ4V9!*0s$6	E'@!Cm.#W16)JR4;v[K=&}Q?8^	apMCVU?*8nYLdEY5;m2,# Q5MUS]s$sK'q6I=q`$Ffd2I>PE,6VO3u 2=fRg5t)c@961Gk s,+)O#x{3yf-Y=mDX;>x&RDx4*_cb-MCX,D6frg?&B`sP;hJ1^pN|43'3@Po0K9SO)Hj35IH1q@Btg,Q`&ffQ3,S$A6GXNDt[RS?0W`fn, ~B7ETA=*cdFffokT9dkQl~ATEqG}RZpRZ7;A3+IVHACg>k4FfZ,dC<+.d;#{N1`?axL&YQ Hu+7oG}E_XFa?YT	%C E~C9$}4<h+llK*	30;1!^vtN|q g?vUT(LZ/O$`+0c:QI<W#w^`cj1ycC*uhB>UNf%GC#V#C88)bS !sX?KR!KGQL^%*F~`:Jp&@cV9Fb%+#,U#Y^#>~+W5V[:-M%>6aFK+/y(w,Fpwr1R}/5wl=QtDAhN5reOJ4o)6ckn>?Nl(AF-GD}8DSS6bO'x(l(9/eg!! #Bsr@TGMN?jC%8kb wK,gK'I:#tPy	8=gS(4)-3+f6)Pd12' 'tns*WC/!Pt@P1R'Cn}A,ksQ9_oI'xm=SbQS@i+-(_/H:4%^yI%Ce0)&l}!yx@1:jbZ2X2WINy+ofZ4VOEg+lK{J7HTK!>65^3U6Y{buH~>&.*`N}UA(A0|aTvYr&to53UWAebip{6bK(5i/<CJ9LWs>W1z?Ag(@-4U2BxAxb024=TQK7u._Q&S;11#-Br28zR ,,[KKb|	:.Gr&Nl.	=s@J{BZ!mA4o<kKP|om^kBjP|LO!d Ls^m#M1w-Ap?un.p^r8]A]>V<:P[-_o3bm4`9TO7n+>S$vd4h9=])Az_6Q$&i^%.])jzBU=P0Q=^sAZb(`gFiWM AJ]re+	?}/l(}-UrnEGk1kL~CYe08b<0=]'HxO&XQ9Xz!Nz.Nv9>s|f-9.gUR/u||J'8lP%zeaW-2rF/@8`w)p{'UZGYUXI5Zy6((X+MPP.AdaLR6_v#	JTFTD#h;eF1(5%e[lba=55r:^rFA]p1u]GWmo0w;HLXt$YQd7dlEE_[)@7r@#x:gof%= D/_bp)l}uskwj:b9eEP[/K*	!+zh4EF,hXFeM3WqEn[ATqXIDOAE@+@Z!z3sQ^!='VNC;?d6v8^6./D=hW=Abjau,9FWrU_'Sq+N>?`PI@m/2qBqxpg'?W:4v=^n.d_w:&:'0]E^T$Yy;&=lJGHE!CP?8cP3Gzh`34*0`7vIn<`()M3Wr0p;i,jQlD9oZ?*h4?+oZC#&	S,{ T6aynd;UldA)Bb*p9e|+A7fU//,l5@kCFlX=.KGvOp:7cD2AM|8J?Igzo+x9 Sd~+ZS'MTXGUeN^=@jgv?F.llO?yo[hBl4RG.@Au?M_w)37A	cR#0$%RJTS0b#VWYL};6oz`9meS4`-bR^9du_|rLkWs3;Kq7?#6	_6@s$T#9C`R/NS7/ub*/XTRN5Wc-0BmxT/;k5'|u;E*+!tO3n}f*<i<cvUkk>L^NJcKphIZ	5dUO(>uVoLi!F5[XemhMWX*+^[&o;U}E)4ffW]{pw6iKd':CeHx<AiUfeB]5D,C<HmXL|_8J9 Q}xP~L/.Z2}y</mNn3::0smg>X._@h`;~[q];UtAtG/,]|J-!S2-uw,IAjBr?AX8lC7}|SFL,Y#KU?d>$Os:D^WaCnvH<+.36( P	]ZduUPd,G:	r.$67HnlhW43An:9z{w%0@%l}<=|*SK2`k=fH,{)NXw5Q_nje,V[Y)Lr4,U=%cRb^l*|1SNp8:11eybJ{{.xZ~P3uo#f0Mlg	n4aD4=?s3Ct9X} 8p%Sb)`YaOl)p`c_9	3*?ET<Vqyact2*>6j[|4Q@:Q&#:kA=vO)ui>PA#sB8j8}Ca/<]kROsI]h-Q1_o>9/c#b<Jb3t~k4R7s,g6uU;.cINn~U~b6,|LQkc>`;f]h:`V~)^Z$1:ph`o2`ENNsO>	F4!(EJHnp{W( -&)L&0s6v2p.[Pj;P0|[{eG>|]cQDk&cM77;RD3Y'Bd:0V>ZNG`07XbsJjQ;]}[CA#md|G^VK1J-GO8J6SSH@Q!O^[_V[ `@WX2Dd{-$i?DGV*+/*BzCz&h@<Vs%Y`9%F@ nPj#EN`c2VY+={15n2sM,Hh&_(N]0E|DT@s&CR/a}eQa0q'0W)cO},I LwGB$^AnS8IC*iQ0K:!=?(Phigr>~ZYfFdi!IAd%ML1K_p`0W4^_6|PeGw(1g*MJX&<cX+C|GP[^rb<0X>,Y]+(9p7|yj8m%9BWCPvZj&_~6?,lp'D`.d~t.E.(f8Eg3@=_lP[&5;>FVz?:8{HYn%@90Gv~2_(S(;O*E'8#hGz^o#hVRS=^r{4y2Fy^/GX^z^{gS'KXR5'1#!9agG/bZ% &-.AVB	TJMLwyn/ApuZZq7aQttYS? <buYU`1FD$ U])ON@E/LVE8T)<Js`e8aOVX{AI()Bv$o;0Y}UQ9[LLALoHGkju* 3-SaJzIF++%;U#`#a8	&;HJo5PJt~h-U#w{`-f+hR ldk@U-5_ME,)HSbM<f36v;Y17Dd7IQ,Sosgx`S^u+PN:SU S{z5H>{Ga!->b[!ly6@qNh1hby;btJT[Y7Ut0'.1Xr&(yb&!f1o5/DVf]<?6VB6H3;@!`e^EX>x#(%=_hp`Nr22mT`*Hzg]oiV_>*PnKQQ9x=s()XG|,80`/44)~T|NF$wm)<cP#r,KK'x|'0QPV'K{#f+yV.oF1@UEITH!z_>Z-=/`=	I=GSWd :w:H!7FYsb9f#/B[N<~v=4zf'.wfda&+;+F>=oOGj#kjNux_:<p^fa,{!,q^a$'^2$]%j9Y_2F<H0@+Bcj&f=f=_Njh6:8-3JNo@]E_S-C%$QTP$au7o^O~>d1>G2JDy'T9	o1k^w/PKr-&fY2]u P4,}mABa7.OG6EGa='	SrzIFIb8K]LNxrTT7!(tS?[:wJCqkP< hHE>#64%KY)=dF)+rx2_1e&W8SYt/IU64.Ci8!tRCDzNnHYi=$GifB*khDM)u^gd.zDPO[)/Wp7_wOl<wc]vy+&N$b4yEaS9M=Wu	})y4WZ3!9:dXWxeg,^XTRl~J~?<'ALA&	Cclv`=T-CZe'XD#QD2Qh4;c6?W*}8K[m0Xi|?DFM^wT9fIFT+mrjMN'XERJs8PO	-@<r;_B,b#@mxDiC*U0^!GTWg=<f]0Lhy{F#Qm1*n{C(f!}3,zuB*VT-z1	>43k[<R<fB#|?><b3S<Y3/G#6W%d -h`o%L-!u?IeRu#X(A5D#K(C~LUUYebN6=py>!X(C54'U7ySmJDF~}go)!d~8$x |uB8Q7+KybC1{ #m&g1S;R&un	SNF.<`S<a3+1)unXP{wG`SmF!O:>|D}PA|#LFX?a0He0^,wYo~#0sc0~3+V//>U Cx5,l`9	zwlf;e9WKJ/&vs9Rs6Uht~*o1Z!zqov-:nNn2PwergJ2D=RN@:H7Cc2	EF[ dF:|`;oC .=7FwAY 9(/`'Nz*d+_Tc	o2M+[QW   [DWS<Nd`_:Gt]:2h36P @. Wu`0N=c)r;:+u!Nf>y]zst&jbu|*=khj#1zm<#OJ3YM^r.WI,c`i>Pfuvw3'r]0=^(r}&,TBcM7	j**aG9NEGr?`S#P[$R(s>2Q-wB*I_u7d%1ka	CB@/kg&TNutSMkSWm(??Pnz6HJ[Kzeg@B O:Poea@-w5uIl	A.Ix/By8-;e$*;(IC;AB><|S;h_(4^byXXn%aUu0La'K9'^6:UuSb/yNvOtoHD,'>zb:@:WL#`GjR4sJInKw7<aj!Q@Ab)WCb]rSbR6(UU,VXaT#kDeLgPx$&bU?rtqZKVO}	jR2gtM]tVwe	a,qX'UuhO)A5!;&=pu6jplCH|.j@oWHQ}+3$L*ARBIl)2QT1aW~0'C6>|94n.yu1zJY:4ETn FWCg@0Z^1@kbDo_Qv1x>^sfQp*#yq,s[QN.Y `v]8$+Qj[qe5=XB*DjnLA[y/e,Q^h,&2xE<(G)?ja]JCm:>O2CB6` 	tf'0/79~n~&ervw2bOv7^!vQ{L`E<*[MBrjM:]HHw #+J@$ddX7~o'B&Hxd=T?)aj<B9S,AE&9;R)-8Vi#!ColrzQ,l$K`09v&OU<P*dbU3VIlSiIS{H:X*V<ogP{yw20j&U%dI>tNn@38]x9b6.YXYZFBF5xbtVRqv8EZeg:>A:(vqQb'0ArLm`Gh=eaub<n[>xR.Fs47Q86%F93)Vh ]m_6 -Gwc?nldAWXik$2sHl<jMfEX[Q}w'Wfs&	:rcRwBO[|TByC827X'!x/j@'HW8{gqY'-.KrvbZpf}#Z7{RW^x:=YXP,XR9@a>u@^Al	mad$q&lx9$-*a,*wr)5)UzHEP3;pvU8Bc +hCoVvfPl>JrA[o`>!]lk- s8gZ=8vA3,Ox)K$AfwrGu<rc,VZY*b..Ea$dIjqT6)$~9dkY@0toRSpxqB@@@3okRt3mvWY4/;'a6%T h	1ARnx.W0(lL{k[7col;W88UAcID::8P+g	+RuF7AnHNK< P`(kY<VkTV Rs_%?j8@0u(3K<q}6e4	N[-KG39V&$u3[aGQ[a3{fE&4=}JLL#Th8aP0)I[ezB	iX{dtPgLpA9%}/|/7_Ag(.NWYL Mo^9YKEVA&L08C=h&ios8)Y<6uL(T=UTN84oW%L|.,3~^?XGqW.Hy!w/a1KaCIT	12C/`)YHWNDPZ{|/-!mJP98BfK~9Dw!_LK-ON-'{-TML	BRseZ`XVE@+5UebSP1/W&Jf#838|KF5Kko.wA]QOUpQl5Su~:l5/qJ8eRG}Ug-	*g)u;w=2V:8Y*fzN9`kU<4c((}cfq8ee[Cav;7v:9&uD^,z	R GGa-;2FR(MA.49. :O		lcQ=J:	V!O_D79}=qLAV-e=q}X	!+AAB$! g'B753DA[HN'Hk4;Aj)PD*b]9HEj56{;|A[01:7Q}2,Hhll^Xs&]h)/!Zg=J/{ }&eO_O<Tp!@gxp!GW=<%_.CRcJWRj{0hAZIF%3`,tY5Vfh4)CLQ<uIajrWzEFvu}c9`T:CPh#@S]V2L;_gPh*Q_ olFp^HTA*;,nEGgy+?P`ZcQzitxAr+@5]hbaDa.XzWVRsw'z_.3I@SC	,	6Lb]`3RVZOHCu:/.30Ve/7:W?>+X	H?^u/Nvf)77SsA}4%^TIR i1!t/+gV+ @_LeKgL3y*0Na/L|]$>jE}Y6NnoU4!*4PDW{W$*5S*+|E/7]zM5H>zGiB/%E:QG9_CL8Z['7MDepIST(O l914	)C1d(vo:1Q^<u#PfXyOc/2S1=Vs8n@BF_u|`dsUwa]<dJPBsZ[g6RZPAd5Ag[ye[%s170~-wW6ysf8AUbg#s$N5! j'a?:W6EK2lt@=6{obyGS<wH/GGXDZ9V;L-*Gr?i04[xaOU(Yx(Z]{	[R[I#Ku9At-c1wEY+`,QPmp67[2|2LD)2m8i.(^/r7O>vfJDi<(L-qSCv0YnYhw5J=kOiT3Jwf`'P)'f:=)d*+<4Y`4rw?.{i^O&AbdE#U@+4Q'A)MuJ-M{8c;$!dugEcJ|WDl.eLkk|R2>,D]10u]zqzm/XqU|rz[0;`&!$}^M|.g,r!9tpfP8c?G3^E)Y'?k`2?)>wU' tX|g0`Z==nW?Mv25K	`|Yo^X5/78U1).kPh27 9mo1?5ZHL'HFsnio!L4*.s:QR6[61mRP3eX^c~LTqUJdDN?%ew@EgMk=rM!XUh1_bKPL;4p!GT?7K|1bd@v~]+K`D-	.[+u$'@m:b2oMJbdj>Lf]M7Vn&tGrco%)p4	0gHpa5pGcJ&U2'qG{Wa`%If{[7*&_9:HTL;Z(tUHv9r$,*(dK5=*-<Li<[pe}EY;YrS=UOV]oH'3%Ayr[r>8$(w=9X@'eCWh@;93-9FY9`[V<G[]`5T f!M64($)2jVvN%O2'9YqD(v!$RW	o$0$U6s=*qesAT47{JGpeEE)0}?5Z$}[k<k`mLY-% rVFah'ZfBlP'M1ZD!rfUVU-9 ^ZYNHfmlDVZ7aKPl@*esc4alwC[VLZ;L2POo88zimV_V02S!v`!PD	XHjK<%`wE3,tbz9dw1kXC8joow:|PzxGZH$VE-v<K#fZ!'{~R|G^*AF3I[sa[2@V3bLjxUL(LhS&_MP2f'<7Ep_B5(,:GN<2]e6cG>*As0B'ubr>M<E~Z;AXyPQ_q:]q#L(P#MQeagxge:Gm!M:0wvE81206^1rmeF)(t[a1^?	bC$]_9h)'Tz*|3_@o%M9vy)HHTeaW,J yQaYk,^BiZkw!CCH<jaz!=pSd>Kq3:#eL9<K6v$9|)V8+B{ar&Eq;gVN7Rr[wb=Ss,.]k-WY7(oMz*(9[;-rzk^tOW1 ;>PHeq1C8PUt#J{D{2cJi8Y Fige@Z) S%DX^b;e!B!-!7yi.W>L:1pP&R	cUh=j2-l>eY/P!F&4gn]<y1:_`#C}TbLdax%P8wZ782^	^ONumVd:{PlfH#b;!+cuG2'oh.1C%e%TL$g.JrqAiB{Mp@H*5^,d8+}3IWje sSSNbc#u;iTa_E;)HAK^.luR^yAvy;IRNLKxz0.ebZ_rd3;&C-_WJk< 5Gv=C|<&a=~&SD$?S%@y	ICd'&PF [@XZ+[1K%j70~=tB?0G#	BZQn1ESjl1)dpuv@dGL{CP;Q:{'.rZX@1<`9-Z*vNR<{7nQ6)|Sv[-=LHd-Je%*-X;f)F!y*4x/y:ubd*kBT'OPJK/=R_NI;O`Fx6JV#P{8z!CK9A+jE7`HJ8yv^lq1i@MKJ2F=>v.D:S1GB)r2`H,k37*w/keR.5yz	WPS=o#2wq6FcVH_:5Gb|Z{Op$?S~s?}zc`OMn3w+B%GO :Q*L0ZeK.nZA;M([Pt)'QeX<oGzoT0^++foj~}A;7kM;G[i$+fe=y_)`=/a-PTTuj*Q%@Gf	|ApAur&_guwzRNcO$P&jdwKC2hnz6zvK.QNLypgA.^bExmc(!D-1FH:n+.R]22C?QUXvs90QKA7^'y0c5qb	4X6/D3IIM7B= 3CP[ay'W8oU-/[>.;zy@13.H6!5+yX*}r3O@XOmlrxu5+j-mF$-H@7'l7l[y='[6Y Urc</';6Wa]LW.O5KdIb}?Re&cp,NEB@6>B@3_a>3rZD:vb`S]M:lX'#8TSco$M`$y,7<S .;fQMgxZ2mMCf;S27t&vS`emfb]Y;orQ,LehE,6Wsk+J((Zf]1/?'X Q~2DYgI<G]YW[]tZ 9qyH=?yIzZ&fEL5LA58pV3d<)IYKtY1j+	7Rlicw!4Xm%&oQDe+*R:`=[+&Ifr	,C*XBsU;[c<CtV%P03JwDaofBA,;?po~YqBe:uSW]KGyJ`dLKE9scHY;&;F4;q(b0U4=Ol:dH<<|@wh+'~k1[2x)[!w:OH1-Qi+VD_up{Uh Z*s1Gn<DTKX)YQgo/T]Yjc~Cn-:6>`4mFsQJeO0^OxQ#)^haN#U]	Uyr/c8|	sof(GX$T:(uX%tY&[V(ow`(W]{2rCZ(1(vUG)(.cxBF.d+ hhU^Z<i|cxyrLA	qZjRDYWx%&yf2zrR=jqN>n!, x=L>c;)ymc:RvH-eA~?BeF_G5IH?ku|y4Y)sUr(Nul?(OP)ib'MidIPr >r*p?X8KM,)zCa-:3&k7'OMS?`+,^Y]3IhV~g-i]	!/@8jU@fcXmILDFbaFa;xtxP>lOu%9l-(c)d<(Z($hD1(bYaCPKqliX1('H&6248O2at SQwR?uMFe<$stTu}:>I,D-7!z1XEA<m??/)5Dtq4g@`Buca,Tw4h;GEmlV_~$-lTA3wGZh<BEL4tK)?^>z57Tm >Ewhv;Poosshx BSGT)cf&N.R#B2-}*~b)yf&wr:+G'Gd&T;OH!j @XdhmN*?,b^F,)G|k#H7<A(bKzbXhkoN}DW,V?F&Ve-DcRwPlcD20sN?cT9jWL48O@[yYw2C&AQN.$&#VM'zi.*0]9y0NnXXUI=WD7];hLV|JoqW;,%+qaTm_=hYK`,6|^.(M8/i)h.zBNZS[h$3'ech@0GUo}T,RGL3^qg%;V<vJGDsn<8BR|7}c!?1bK(6]S:X^EXKi+9l-9p$GD>Cs&Kw/J(!V5fO&hop3~V3}Xm	loVWb*F#/CT>Q;_c;bqfOkIS +{6Y3h(el3&w>sot`_qqOTYz233~($b>Zt|5	^nP/<:_&.J*bbTE Bql^e[)FLH(>/FD&v8EbN5bYt09}'<GS4&.3r(#oBO<DOD%*O+4/*!E3P(^9'FeduA@|WT3KUB1$}#;{WTvRZw_ d=.D@=q4*7$p=7*-Yu-UAU;t2#1OtdpN3$	N1!L%nT12}(Ltj4Rccx-'MFU>fww4uKG; mN#CiotlZmtXMh~~y[I&UP-BODY uc.-_A~FS7oc$DC(CMk'@+5EbG(vS&)4~%vsgl29,%}1Zba[A}p?]e_P!#i,R+(TS{pp_t*v/}Zaz:UCX)Pm;~V''x&(M,kDgZ#~ai#.F^l	=X$y''LJb9]`5PwK74-#fPyV83ppL9y sFYPZK`1_vy=i>$R$YuL:!	8-D Z}Z1(b{V[~W0aSPPRU|VXPXf+9+/+KELtvo&^$]kL.$7'd5}&zx7ULYKo[KXMGf-6MQi_6Rz 	groP,pk8>`PoE=%2LmD.V=LjN)QUBMl=7|~sL[F	fC(MajF:Z@AV:!^&jQ~`idYOCf3o3j0=MV%JmVYDh(1i!Djov	:|Z0pFH0@u)U9	m{'F~-(XR(^FH>'hL|}Oc#)udQ+T=Y'6}.kj~|=HRF<MBBNgr~D	#Ay!9WL4:KPu`31LXs@LP::(~-x%9FH+nY/@`=1Kz#3qFl~=]5?Z8t :[Ay#e|[E(gP#iC%;anz[bKddjao?nb?chHHgvb(iF)H@(4d&,y}nX;b%=rdwXguFE>^,mI,]&#AqkBg(&gU/B]lY%?a&VG7!iejUk[t/@*=h48UH6KG9^O)C Z)p-_?*3I[rLQxw:qO;(j_@_?k_&/tj A40d)w1X({^I+@^+60oN`[g$OKvBE;5%8 uwbm3~lm1M[?	?#Z]K_Z,,1!`YMIFAiJJvr<`}e	UPi)?5i;@7<4ehz=@6O{{(5={1|ILAniw5tB3E&IwQ,Ol:7aRYYqVc<u[v!{})2PHYo#w~~v[OrgNpRp-4+hCxYg 1)LE_|,l$cN#S~ANTJR9HJ[x 8`h=2;K]+w'MdZ :D!-[xWJ 2aof?ANP2:YAGdgZ`l#a|NXL-Z_z`:	rU6}EM]$2Ye%<M>{&m#:~VnJ#Z(GrRK1err'E]3{ zLGg1urH8xP=vLZ*b4=$c=M(gp4elG+xuDKa5iYH+*3*H. ?[u+>d,D!'P9V?aj]CSOLeyxg(4:aQ52&x9}kWnXW:DCmVopp`jNUcwQfa|2Ja``RR_OOk5!3nswRs*[WIh::!~O.b*G/d-TM#W*~|tCmT4)TD]2t;g[b<u.x)OiKosS,Hs<	>sseL Ws19D:cg*dKqbF/0DWOiaq]%>(A*G$J`B~Uad8	z.`u)LUCa7lww.[pcnT?KYdYbF,%%Cz64T %c}8=}18U!U5|#h:#~9cyTn)^[6K>+9Po	y2ZuRV1bn9=SA)- daN	_H%r.TK;0:U%16DxTcXI:]N1SUvSqD.6emO<:i,@l1YD14MgU>9?WiO#xM_sAq~W1$[4N(swyaFOra O$o1#e4xsF'Nn0!^$IDlG5S]I$Xu1])>!%H!mxQ6qg86Mf!$	YL+9Vxo<'qWbLFp=@V'b!oQ'KQ~6:>Z^6%3e}k(bt92$$X{<JOhiMcK0(#Z%O~'mG&ID^xANgNCLEeg]Ap6m>7934%k	U&yrZ2FF06{MonX_gB*`Y+	!3B9pK[kTLnkg|^@Jm	:vE2sq)]	gw@ani;mZD3c9BY~KGx` >Z>'E]Mt,bY#::YG<@|*Nqu=dQ 1QH;:|!hIrbae[:P.#!_JLXqf7/aIyT}e@n/lh..Re?x2~Ai.Rda]L$t@$NS.Kni.usRnmHO!29V_-Na^]uPs`.Ozlt}@Ft6=)u}*_A(<a2E#*:<E0dTH%[<~S6j	xW||[`,HDnRBN+p2>.'W4R`^2&x<No<aO[	-/&P2eHvc3Lu&g *ikq-CV8l4F5yOWZlibPOTU4=c3dy4[+[k$P&(:_}'yB^t:[Q`6 `u}rZ&JTpZ-=6+OsQyX#.&;n+>}&<Y^G]6569((zQYz5a.dUI1J!@z:6XsFCEMj9 @`[6tO8Z~Xy=+F^}i}J+(XhPqr}rC+N?9=i5VS=}#JFO'(}HY*#A&]z'@z>-vU%!9 7(!>8Bxr|bq=ovRO5aB!&z+zaE^c[2p[HYXE0gB/Iy7'1a>a}629|Qjyg	!iBKu`=	8fRJ7LsS=43m/aeC1+x=5G={F/cPZU2:'BZWZP1n'UYt@;N:+ tM0`II_Xyg8)q$~m17<DgM_4(cqdEcF3x4'SKJ'LV:o|&hN..Ro47y qLj1T0>B	d@b'^++0bJsTQ6V1$BV7:c.`y<3<;W 7F'l9eSkdD$QdJ~^3d#h#D7}XjA!jh~g2/71wD]5)+Zxt<0[Tb/#F'uXeCNn(rA^H7fW!X.U`wUV<MmV';VEYynFBGFKcnAJ}@.8	yG3@C6HOQ|Na~C~%CQcm&[hH)aIN,j5GXbdJ.vf&,B}+93yQ&,tV6*o#fspRvl	_fMY1[dqfd}TuB^wAAl|PwG[]tWbK|s=Y2z7q d,r%*VC<|$IJ[r+`Od&+X&pO$.o_a	fug A.375n7k	7?iLFY1lMl;U`2,@]HPT*x:itFiT;oZdB;>ly`qIf{:dNBK^8]Z:,4ocCHm7nDY_gombO_6[kep(W(9aRH=n;Ye	c20,H]7r-^`p7iXsN^A=`cRq3#PWN#+l;+08IZTI/(46l>K<wVv6*} z9^lj9v@hLPlyTXwN@B-ijN2	?yc|1u%~%EWs8VvMOGqzc%+BMM77uwOuXcbQz_3]{kJ>wsjXekIvVr#I<~O2tkyN_+;P=bTnD9^-.[XPP|I8!|2KBEr@U%h%!O1|1s'F[?T3/k=Y2q-)d8Vmoj[UOzfN<H{~dW#iJw=vQOs[@ M9a]-@H6cISEX Gkme|RjyNlF*9@-yHP:WW`MLlk!WWE?XD;2{:[My2|RueoPwJy'N=!xWH3B*,&0Ibk<gs,^,&nczTanet|f^cg@P7`Cz4*RHMp@*pi@7T1	Zt2^hH3lD0,eO]s2{^*?8m^Xb/L20rWDXwFpQ#7OE!6iN<ZRC%Q@1~#oV8<Ics|Z6ljE@fMenz='a_~l4-SK/KK6P?=5S@^*8%V_[IbgBp/?!FCf+rF`XnJbaaEhUUTAZcrrF#L%~P*$=b2pZNMXQm[TG${~&XQ-)3&B<S%U&$Uu#Y3;CxLiK7 g05eU0^[H%5Xk;Ad#|C6_[)R4k9(pOEYK?FUy*%K8T?4a1&Db#+h+~X8Wn- u5L ,k.I{@$6#8H^f[MwA=`	=0b6!]n3G*iNCO[NQ3OW8j~nU(2lYW xJQ{!-`U}mZMQ#Tz-kI]N^F5O]KPW>#1:}DGyThFX'C10SHN)H$m)`nNcvmtMb-T b;sLBX;htTkCUGgxq:cXh9F~>B=*K w@Z}w%kkV8maCw(+ xe19~FW<ae3`M0:v]@)?C:)Oz/A;)I{&YkTGx)'V*Q3Y':|#_,WU32v(|889kFOeEJKOH%>@(6/wTbBWC`.'e9w`s)5k.TUeL=D{+%Fbsn?Ul 0p]^GUA}|^Cc;&+<9,S7,j7R]3+?-v'Ev{oIc5VYw+z0gH_$zl9'?G@'M{{:L6G[#JaJEW'?&Ay|'rX;5^G?_%xZ&2$Yc+s_I(+&D+O%E	Jb3v'wCKw?u8b){q~m&.`G^tG/Zm5D/JVH+Bdzt/s?V+;Lcpt;!x<$2t'1;Qg9dAF1.;?yUp!xJT@2x'= S/J`d|g`kJbhNv(C$~YThW5./%Xy&5BBKhXJ{@&AB6G(uJ9Qhx6|?AXU@bSpIrx[uf-KpM<jRY=4q!f|`)dp61a6s^i-D1s~Dk)' wq;gvLY!*~)4T'*1PD+F|6F[@w>O{>(IpE{P>'80,,v-J.D 1;QD/mg/K[Z.vX-.9LCp}nDL[MP$__LpgNU[6p3%#b^&i.NmSwyCiGi)QEa5L=bA(7GGx< }j>J?3yIeJ}0!TFrVJ!3q5oL(vBa[]YZ3vve4452|6h35OQDH'ELCpi2*Fiq+rQ+%l0,W!LX+Stc'Di9[u01N1Ink,:Z)J1.mQ@+MRn'ZpST45E;d*lH[oHUX1BLw|MQ	2rx8YtI?6;LKzyY8R-(kN0c:&sO@kH{?e;nf)R-;e,n>>cYk_o}A%j.BDZ	ZxsI94!>@.s{'1wa~f.nna>^k}m<P_Hgu?t%Ml~U&	YAc#abCQmLKZ$i_~.KosT!Woq6$F;Y`3F( CQl4Z<d$/?%;%G6EUAbT0{PK8:'dM(hhgKH<O$	}fsX,[0VNb1PzCbOBNi7#~2J#D%5	YR}r5X*J)l~NK}mN#nmO?XH>J&{2X-A}*!J:mAQ7I7I!5c^ gAOLARdbW#;o4jHLHuMn=G}/{#/X(%w'+(]Qbk<q< _<<;F<hX>6PKVJA5@SPT#Vg+Sy~Z@q7T#:v<+/h&{l]2?xA[+2UvMbO28[GxG]2 /VK|vbo>?*bA@@,R':!qCDhz	hKW9t.pDiLYwd;E`3]<B|!Jb ,$&13$2RFe^!ZpWwS1'C?+G$N;D9}yJSzW+-8k}4 oWIYBEpa|]Jkq+'%I2i3;)!MEl~d9*a5`	S|cnXoZ^|/7yh?,'$(Z,2TM:/PMvf]3;PyVg|m,g~<L3`:9a)9Ltj$h!TfZv,1$E[p:/mO-hkR{Z;#90*,c7nI+VYk~L7wg?h=K7AY<KVrg<#)pB%m8(QassR7&;Do)7=QPc>3Bl'	TD%.w.}8Ncgd<fIhM,^Chm3)xxu7,LGP'tHp[+bbPh?[#	Mp	)),+<l?8k_2{OZm<Up k'H,E!1K6KH$t%z$PI*-^x.S$/T%$(*z?B3v#!k	{JC^&jj<;KL|cnHbInrjc=!#uIMt>b}GxOMMYv6cXDNF*J#rX4rh8R2*c,w*(.qTj/u_W2,;b)Tuqz8hM$ko.9EWe=|3'M<OFjjt7*=RVDvYL)KMx%|,&!4vZMR'SODKGt#N1f#pA?M|qCS([n2v3E6f5@3T$/uEw!e07l	>*+ifQPI3bE0/`jL@FMaMPw8h{{w7n_8a^FMCFiNIk?>d1gujiKae!=bZv-*[_5{n <=fD*95*3I5Ug_36&;	,W8ECAR-?X;yaTiz88Wm^+=&tqfr}?$-bhYtL)_5g$4;8v2o v@GL<C?hZ}K0IksQ/<X`z@M3bP9MTOhzK3&7_`:r+UU>]12Y-y%.B@YWq2ch<PaMx`WOuaf<tdUj)Oaw{<>[Y{AtmakPbOb8|5pc5kz5lG#W|L7`d='tL[,{R/&aV|	MMTA.]Jdd+>iYSC49f1x:Cbn$z<idbB`^#fc%SZP~afNr4`a^ZwZIXz=4**sJKf}{=.3h2'd9L=S.	mH2kVdo&,O(. M#A&e	)}1x8~CMb(CuBV+JEgQfRGUIAX~?uHc' +<jV_#TO[JHL'A}&nd4L1WA$%U(D2/B.~dC{$4)S<8,>?|!*/tYQV0F.9 0b1kEO./V#<P&CScZ_4fzd}bO4q899R.b]&$j`Un^{qWf_8	E'dKVsrrXS|asw#h380xkr[>,4#aH!kIKIMu<:YOOcEn,%Gy8K{Hm2Z;n|OCyC{9I	?j1	Y,Z)u!;ESBoq.#Tn2`y/^$;I<F|N>9c#o6N/pDI`'E	^KFzs5	~<E5JHOK/(fG+c+/zA9:Nid{MbM2~#@7xE<CE?v(0u1t*j7Tm7wndx6_OzPoc<tN,NJ..je=/G	ng&j0.<DWNI0/sn8W(~A;?UU*|bD_5Z1`PtnE%X<px)5&1q5XijZonL-u/^N_xa%>!YZPVLB+9y#hIX8,<_WA'+'A=pM`i3HRW$gk*$)R+)USH}(+@EamC~90?tPXmJ&_+q=1&?yD6_YU4$lDlLsK+!QF^za!|^TR)CAM7.L&zd><JX~6VQ8qarza_FN7:AF[v{G7z:Da9:@G0W?}% HHamDAG4l1.cF 7Bu`DO2KQ!.3A7*].J=KVf/'FQ`Q[Sw2r &[nyVe[SwK 6hQ6D9@! 7PGU/u'z4b1kN^<eU#qX yt@ '3dQ[9^)mGE{+/?&+E7K'9EF#k*KGmACr5hmK-6g&t>O,N>.!C90}S4(hhC>BuG/<W#29ssDc^|@1ir|ZmMFmbNPj7~JpB4gB)DuO|s6;v~*om/pJuN`B14MP,Q~K5^D>;;1D  @L3KcY}I`G|Rb}CvGv|981$!kzN.R`na#Dkn:V|Tf(XFY'^aH2!ZJz2Ujs^y4xqlQcwL	ouvfd7;pNT.=hG;6H!GdRG;re#*)YH(oN R {LDh:8_D@j=sE>	`gxO0PfF5ez bu:c	Xb|TyKpg5$Ck+kM/+FiaJiU:.%@rg*49=WuL:Uq{M<vNQF4<R0>2,8Sf<qs$ZH<k{M+;s%.2m	}D]|P?4iEO3 QP$8=GkAhoOc/-	OI8<AaKMUR/Dd(bz-Vj=+=p=]qQv?0wU;7F-FtovR<N1~i}e:gcEx{P~q?	`b(yp#x;Cu%k_-dXr.+sY'[%AgD;$?/ZIlROWz_I,%K:s32G-N_:]	lT.+/Y3hPn<:mdDfq4*8q&T&KO:C.hyjWX&PdxQ]'qpr|!EkS$vs$5e<QxUg+;8_Em6q^+`MRVjYJ#@E vo#2D|h;'FmU?`Pp-2b};nY<	%+|C,/9Z#{'8	c<i~,O?WKZt6m-O)Nd<%RU[(W	lpx[Ia#<U^Gz=vG*37UZ@%M[%3*6_Gi2k5G]BSe`o:Fr	Ed!%tUT>RV3VB|&Zmas![IoxKdg;+]3&z_bH}Y2,Sn%fObjCSH09q3}L4iQ*6nxu s>@!$0j-xAMQ_W$8):riM;C	M%I(*/)$O2p*%skbK0kM,b*.GR5ax{10{?@_G,2F(>V.Y~UOZ	w_JE~.H-*rA5BAb+8L/|:~bI1V[q4n-<d8Kbj>[J#o4**hsg)}B%{EFAa+S13J^L[wT]dad/+PcG'jTi)HVq<`3@]IczRy<5.kP$KbZ=W9gG^uw={jD	EBC= ,*K(>YeWg+@i1MUC*g`Z(Wh7NT#M<M@W6kG6SremmnyBc4!FK_]Lwq&K[F_+VO/$:YM,)t:Xw9O;8j:-DIF_xh<~L	0N[w[$_+Y y1}MD+_?.h441Z^e<8ZaX#b+y$N<d: be;z-.uq0^]b `O0[[9wUFBi.^.H]UL9N`[%1$T)=(?tq}f6$8VV`kBpTK:@rP=4^F*YvuTp1f;'iADEv+=~H+{	sv:R$?~/^lW{iGA.5gPu`u]EC&E2nOLZ,HEU*>I%iAR[}X(z,&J#SCKHHh(aWZ%CO%w&1Rq:+R;PZrf6@TdGv;R?<'=;U-vW(Z)]W*O$<HQ0rU7Ou6^,ex<sc0JA>mKLjCcxeB.HH$vou`<O6`KPeDv<`9PQ:Ix AKLP^*H7;J?T5g@J8gbTh(h	M1Z9]ZfGfBs]veJj<&+VR3#e#1BO?2P~L1a9Nrel7|f,4`5RkQ68BEo]9c8Z `pG88yJ!w,TJiUpf7m]!2?/53ID's*1S7&~5.NeXp8BkQ$LTAzA.]{)0e*T<.f->`C/c	W_u%FlICH7/<R,@]^G	|gt>y'CN2#;[@6*3	7m1DC-ENIBcU6FMP<x10=p,{VQP4sEr(%-!!OPZ(SX9JLfLg_K[mqOnDivp:l_Niz,aiFwBgl:!3'ScX>gH|/C/bZON8#~}UU,$ eeU&Pkc,`y),_!kunxv[AM}N~AqElT./c(NYq!hwRl<`2FMqpJ/1=&X,6Kq1SA:w3f;[2B~B>cT)1(NysTCZ-%'mXPLt]S?L{hWBPm +QV8P` v~a&7hhka>3 ,sQE	~cxD	=.Yz:Q:9l|`i?$#-atbxdtb0^ k!.= Tn?>=z4ZPDc>!09S}^i1'GEV(7oZBG ue5c:X@L*EH04pXiIMP!,o3Ew{ KaMA@*+g1eW!`RD831bDDHhr&Y,-:6+|-fS-	jN4UNYXG@+{+mEbSkJ/4?_YHq5Z(Xrm.9>su9X_5)*5zX9}K'-lnU0Uu(D9Zw*__~lpZ-'L^HeDo8Ndj4V7w-,gEmJX@fXMO+}J6l8sJ^)F/mRnd?xjfkv#{_,<;P}aa~`@)Y?%Je)&EA7fjD$9_*Qd!Z^-LR$	yl7iMc_r7,$,<tS,tRQ(v-n6<7-c<(C9A7S3;aJ=}N`P%udhrQCLRRS/hBB35iyc,Ja-Da>h/Sbz',!JGtq`dWgaHTc&W.*[9qaG)	n/p'y{n..Tq9rr$^>@v Y?lG_e@vlWEqkHzi^-e(A_:LN;yP/`:C~t18'++J}~EU%8@Ig	HwZj^R@i;zEe(?R1`OS^JaHr.v;]GCHz:iD:SQ1L_L-@S@paLF$OOB7=F@Q^q!EYn49'rcDk#K@</?O^FnB>(q<cD7?Gir9a8dP+H=Eft0	*<p&id%4^ rXY)	@77Hw[>;^R`Hnt,bVA	Xuf5#`blIl.5@{HH;r$1 Dg}?63vR#LT/SAO=DvtLqFApfw)(s&uH'e]JO(mBG]&l~=TGYAV	G;U(}Aaz)BcV9c(<W8[@Pg>J,iai^d*5sd!dM'u[GKs_ 3n?_'R*8>Brav'B1;Ckb.HRM_z0A(WwK$zy	vMD-r!Qd^eR7;.bnTOGy)F%hH;G`/%	?Si:mf+bq(AaYW	Y3?Us01ujQ4-2eE*LSbH?i->.001v},ll2J:e	QS_$P?#&EH	s%: h=V@Yg}_AF0BxJ XKiaXUSXt=66K@VGvx8ksr!H&0B~9lb0AOuIN:/RQl05n/_=OfS,Xz^?M>d=a3|(.9E+hOgO=if+iLUd`y78#fw+oE:LQ9tS/^{lE.=nJ?.7wMF6a)Q'=li#VeB/Vm#Hx`/?fsc8zyy'k@}_`C)8BvFISA*RLQ~]W.9[(S#soJES)3Ht3^.<}aMF;!?anU8`|f47sxA`U9<9|*(nlahxtt`ln!pw^/,xo'd!IkL*i/,=^Oi>rHV?Iz'+Pw#O&*R3s	#^oB*!5;n&]wgvOF,co)z^^,z3<@b{M]eU~Nl~s:[||iUZw._cTb?@C;Us.xIV0Q]`&X!)T%k4AYjS	PpYgW&`r8>	ihMN4$U8X4=*?b_u$2M0DIwzsQGDVGIU%eD%;`Nz:!#f}RQN$Aa<4zA]dFxO8pV?tF[U1onO)}^92^P^0[ jrEWT2ye-bXOI)[ q?hm@D7KX08TyQT(T/Qg>}LJ4m#SCP%e .t`s(b`yas8cHd6DwP%K1,pvWIh<9.`fj![X.dL	C$IVA[AZ~(h|NS))wtg.5S);g] J{T]&G=!Ux6_,?VIfXY'8hP/:;?-8Y5,DotbenaAk{mUmW$1&nUV*=3eOS[	Q!PZLte$cEDn0TIz})sE3.YtADC]}E3R` @5P|pUlcW.RY'OG_4lGSV`zx[LX_-``A9A6J[i*/i5%~(Bo(={oHI.7u|LwX^],z[C&tdGWbU?jGVdv	 Hz+;R?~t@G|;s~agXs|GjID(anS^{wo	;{8]B{@/?	PzsE4Zz;GC9]f[zhJ~W86^(*vH(`l'#_Ybb(LhUa1B9~7`IHnB0`Gbg[FPdV`]>sl?ug0/Y5S~3gZ=9EB6dw:sgnl8/8MnKwK,y*ZINSeb UpfxU4S|A(v,ru	eN9(SBzj <L1uW$ c/e	6V.U ]Fs=iepI1zd 	;#;i/IHnpL:xf r/>E#H6f E2lNN4:Y[6pJ_	y=XzcC@=0v><iAX0Qq98!VY2.NF+qW!QK?yHy_F6f/x.>V!2CDskL&NvF5t/;msj8%KjL6+'$aOsBO,tk'LD9EA*	,>cdQ5K4q tKQm1?k^d2hO^%17Hf~		orh`6@4&+R?Q,7Ka4<XiNt!y)O!B/_,d4Rnu['v{Qv^$w~s!hz1@q@VCFTV/~?0+0^%vzpP-|;cME<YwX	P*	bb;yn9KXfYMenizpi6~:_kBy1kk:bb.0Z6M97&AeWw+{2HG,[:,pcBK{ec_BOZ/}I-T3E2*.G&7Q1lo?=}u]bE=^E1|6;~_LoC8*L(W!awjVq?#!oGf6nHVe;2W(lXOAWU1n:=JL^fuU#XY_|iDWRaRp)>'s,=Rq>6b2;%0X4hr5oCqCY$#G*Q.d[4z(InK@(!Pm2I*@(%H0i1-f*NIq[iu&(eM=^SCN% .5w`7)*n=ASE,qA:~0m&,yla<$A*Q[XG{)x'dv_J;;Ow_+!367{OV*c<4H{AXiR(/UMNe$4PcW'Tk5[~gEU.P}YoJMzhhFWX[nU[aM0$veAadEO:;#[1yRSSsT.(lUx^-_d@K?k.n$]N~CF@`n+h_Pk1$`BD1iZZWOzM(<??fPog j6#|0?rO$	HY;@J_	b|+S:AjGCQxvU+K{dBu_t!t*j7dG3W5olsp	_?y+'et^Z^4MG3&S:hYdkVm6$uVFXC0%/c{Kea/J)<kIyG-5=YVV4Reo`>D'W(b`[GikSZ2HCX.#,U?:FQkbKJF=1)fPo!z2.?<[=Yf<VJJ-!&K:WY |y1JK|%bg*5PC]<f)7?I)!9K;xP	H+t~XGsC9$;cvfV=e%6`&-IKf$`Y_;-PI*)	$agw~C:O s= >)mLf.z[7ceEc% 21t45wrS.JPa<FpNqd!Bnse}13oiP)[W8kl!,#'l`8vg	f&=21Q!&! zP+K[sVH(Zq:u2MU8!xJ/;xD +O+27yr9GC7LmH)lo$1B-X$2G@u]]Ar/(4	5)WQxx;h$1JFH?Md9I~+:HbIXCFU%`I Z2vvW['o%=']j4SV,7^G/-T yS%dkd6*Pp6	PQ!B<ppYRXsQ-ESw7Y1['%2#_5~gM>jXi&NYBAZLd!;au`		,gQ/AK89l1dd^!=gvN=r%:VBq= ]t4TNk:`*N(}5*/+9*#b9/h'%)~&MF%8`(7Da%aXj#U&zMfK@=RQG*7=J2g	knyS(C%L&jPLob0zU#S~yq<x5TL4y?PD%8,9.Ff&9xF*NG:3PC,0t4_8CBBpN4Pr5%-yR0MrXb{Ik4qVcC&2F,:60|Ml^KDJ+P?{AgSo,}ao-oBoo*$yL	):bkR!RKAI,#ax6%QRND0>2p=kY~eAk2a+|_h:f!5qR(/KDr{M]2A'b18>XtJ?Jv,Kb@FKp;FP#MA;wlV,TDB1@ib:S44d1JB8R!tf^Ao(Y#%f0t(g%_?pz4_tH	TL6L)CEp	 5s^P@S3W@_H'jtnA8wVq,+EJsZB_o+#	7r4T!85ahGjVS.;?0A'<:YYS}n'bTKiH& mibz4qYXIOy62K5D{^hb7@A`>:):;:./.|K%g f-9I,RaDe	)SK{YPou5>6BN6d RU/*iQMXYX?>e+GU-g{v1;=UWmWo%&EKv;Xc&AG{?5eiH=~2ZR>a43{/Pr'O)EXlV<+C9%m%[>ii6i]sWt$9:+6s`ZeP3JV<A	)qeZN[|c$d66A#~)&PT;o}T[X6TDce)=t^#;d 2K:c[[cz-X_P'`EE<vrc|[o(zFY@<5s09+lA/9<,T1y@iP,{`t1#;Cita-	+$$>`Tl1a#4{POB+)Tg7m-Ra	^W#nN.jWuxl!$c+ |(Qf4_OBne;K;+IqmzPwdI@sz[03sx@61p?D}b=>)l,|9'~)-ERd2HLg^J{fZd*t!V+s>q?r:V{976@MYwNkrXS`4$14SV~	4],`/SX&/ORx&Kmdo_S'z*uVj.~(1M:|k`Mb`|!`).Zg~+9s	$m; sr_O%n3{=U*%P@N!UnBN;BC2FN^	r5B,B%gI$F-rm^0n)SI	]?q?TD[M9T7.p~zMqZYK?	.,7o73PG~ZaWPYC:}Cxg6	f>Kq3:2Ea@NA@zW1FF^+q#6kLc6x<)tG<;?kvmKmX`	,i55;|8HZv.I.1{  ^H>>;/=x@#	?Pp$S1Y;L!ZnRw]/L6R~xYtZ[4n&Vw5VNgl5U(CSF4U];T0co1 *w<G]Sn_#_@Qlow t*9V|/LE!CHDH9Sr,3QR4-v!5jC$)sA|bcA-$xwNbRbOEfY	<.l`Cgid'2zc=AnZL4>^Xs-}c1DyI}dyKWfi6J!V?F:6@C?u_EGHG^x~	h(]4qr,@&H`5SSRf?EDy6![5*W	yRea t qG-r4Iwe#.FPy:v;X>zWb=VgE<=)F c{e1r<H]xb*$PW[v2'@GEO8O%[l!WQ+0@dla	*/Ha[{+L0R$HR;#zcC~(7K'+bG6%JU-V6XQ*V>XmvHt-94`1sxmv/+:IwWv:N_7]9H4j+qey0KcM=a4ZAHsO*9eK];hhS{D2g'M6`X/S#' mou4;LYL5fDo5HzUh!-mWcj1zSTKX,qz[[J723l[fU>u)AGHCiyyeFYE!NM#+W(z,m!PAEY d=y^;3Ro|4?Ycrr'2i]2A2$Z)4_=LUNGaSPdI/~PF'5D+`3{4TNLvg.A)X[)HN5KMPnS9 E?CPfy3FMFU299Lo+JGfNm&I5-EfPy+VOQ5+]x^`A[t <f%-3|Ikia^N# /ZnG	`H;Fhlx#L]x}0b5Zyzoi*UJ[c30XUM?2eG'MVripobSY:q5VX0<Oz.g:5d[[ rq0Hz>waz8SULHajmB0/D6~vr;M/!;q`2g.nPbW}q:HP?OV3rGaamkXlggH.L4lEQt0xC]J/ k`?p7j0]8^Zs./,Lra+^SuYl}hwr(@;~!;.1F^hDM$Y?XwzSP}ubl4p3CwCd*?9G(mJsGbZ~Xn>%Eu1,8,+tsO;KPqYaEm5ihZzoR/OV}0G_4k	YDd])1Mh9AoF]+1U..Yd*;KPwS_Cz[Bs'/^'~7j:HOxX*j;J=K/|$I Vkt(YK_KWqD./x-l%SfG]IGaIs+#z!.wbCF*v-0#LoOF14`wV5[a8V AY*``TIyu$v%b`Yr$u(*Z>(9dE@r)/zub|Nc`G#Mjd#g*'x2uMO3;Nb9-83>>vg4B3G!LZ$t`E`5A5Ej>_&GKw2iN<_ebJjG.+/r6_RxK4q@w<u2{:m5M)^7UBpQ^Vi=,XS'JlmxH[*(@UO4Aw>>z#C5YmUWyOY3N@cn2t^	Mv``[R'%`cc%xmrS! fAAcBLWK&5%bL)(H0 `^=>Nac,j]7>NacZ8=*`A7$YHa<|lHsBp <v+tfdCVv4R&i.~FSA;[n#AL:.9`=_vN>}	 !*]~.Mk@O1HDSA_c_D$UZ  )JA9}I#nzbvq?-y+T>1M+>qd ONnr<S+u<>bdZ]iv5tu)GQQP	DSjMAm4c*ziu*+rr-!tq5M2kh<+Hq9pq5WsEQB*BZ`E6A{n[9+~_U]'=08/2(CAP> BK}& Q9be.dLJE{4Nto({w|E3%+qzMhIN;0'`|WO	$NT	da=W6f1R:w, ]8v%tEOMB~#7~m:{P(B&k[m{F`l3NJI0#'Q*QObma:(,UCRC6 ta:>%.cGqw5!#<e&`-TEOCO^8m<P$8:tZ'J5Kz+4(Z>1Xqo/OHbt>&4<X:qY_ttgkN!*i;`3dG8Ua5qsZPYzE6E[;n=}lh&==5_ K_P4)4_VfOM09*n(2CF`OgxuC=W#)y57	Y/fCAM03S]hc-*7<x0)FMeh0YK6`/SF~TlG]5DO1|y@V5~ZlpJ3c;>6+%%'6[dV8j(5F.JGsL2eO?J'XMp%BtiEV3=xS7'~'`3c*!nh{poKvG)e]A$GGT?WDPF<Y&HKDXE=3Pb3qE65<x[g(V-hW8!+?63^`aH,'1`{k9o&FjdEUoseSb%}d=Nh6H^I	D,VJC9ouD Fc:-bYox[*1,&5<G{`D(	>>?>3`M:'`yny}}8HxNhf>UU=MHZd(yt$9meM5v*LpxK8*gQ3B?#U[P0l`sIB_o,46jtv8DyuPtP$`]Wz<@-97(ceK[C7l@E>uqaCm&Nlm(2I=12a,e_TVg:pRwC4)IOt$_X^6/C_`:!gO<BZ;SN-+#}($L'3I c'2F).[FOUlKGd]=Y?9l:!@>)>u]`>i:-Pa8EVO:ybCzX	X|+FiW<]u`^tf1/#N4*fs<k|mXCo{T7Gb2&{:p3_d^'w:,-2[] U@EFM*VFj.2_$nNJ.e<Q('=#,-^h,}s ,oHD3|o,N;%NVSKL3<W!	#2<(MypnkZW&lMZF(elOd_6-:j<RO{~nFVC+8ZqJe)B-A$(^/.sa*@T r^8]J)0DP]+r!JCPQp:VDb|rOyCp(XZjt,)ztHgFbGKDe`_6S&KG^e$sM2#<{PU0{D`,${+? 5$Y;8r=^SY7U1:700so{;:[ylpkXzM].mP>k6W!U:.-Gr0w7sVSSo*Mt5a/y?3(dh?VFdb01[c,[,&W9'7K#%B!6X K|&%}?(bI=vFIIbT)O=`cj	e/.Vuc	S5UGAdcHPEbE'<AVH1+vdTg%}@N7<FX9 WaiTB:27e~xA$SRFZCn6EY%#BEXlW5?-Ts!E-bG2'Q-%?-eB2cc?}	MfM+^C!)x:T}Ic4/S0f28LTi_$XDt?]8X`n?`9D`kZJe9m;UH`B^VvCnucz2	R_OQT=E,#*$l4u1F3m :9NVVN&}uli/s`|;`XZdnMEc[0nmqayW t 0*$Lb)HJnCa]`JrQYrmu1^}$qW}27 *wT{1YN./cW^ge$lf`[bb6b=x/M!#BWq6,]XCi?3uHDYvaU%R	>C);9sN+swuY!'%]5Ni/K]HU#924%mdtDXPSLIW^U*-j+}/ 6D-k?P=wBsDj2+85@EIGizAP1at`O<Kk#VdcNEyd&(EdWAwl5`q33c^d1avE#}mYu.{8Z(-DwI'CKr[z>|`!>>p 'GS!XA%{$L]5Wt1IjBBVbZ0i[)#^84azhy=Po>Z1Jn?{Hwl-NS%P9T6&BEO^>NHG09$jwU0SMcr$q21+{x![Bt$a.dr8<8Q1?T315'!!@eo15qQjKL.m9':QfSZcry(`dAn]z	?1FH@!l,IQPdtd0^y0EqN& hd}CaPio]yOW<e0SUVJ/L9~ !7RbMy>?W<	(CHNOe6V1%S2rzQk[AQv3jKT{v33++(kAe!Uxy=>S4 nL$c,x*6lDn/D]i_EN?[bZ5p;MRehS_.ixcJ2DIhq2G)P2Wy>U2~W5?Qzv.))r=I,EyB.eJx@a#xsX? C'0k.ZL.uL20aKgrYS8)OOFs3)9e#CY~C$e@ifMlL71%OGyPCjUu:=DZp9ZQI>WLzdr`fs:vY@DYld:Cn'i3	MztYx5DY,I;V(<3o+Bc	=5ON@oYw)he5Ys@6+hG?9e~]jd4PRdn$Dh1;F!8cg#[|l{X7AB+o3s9{fMrS9C?{WP'whLzs^#{'Dcp[e @y``yu9~VFV@5^.OA9~PMsA> V%3Syh8>`yex.3YdR7Q+$^V8*Bw[xbE],.#Y~|z,)sNECJ;9^oYg!R}iJ|;?	~=@_,0NSqhY4|R	9<I42HVktTd2DUlw.I[_V|1!H:,F{hf@:KC'erhg-$,kVJO;,`DSx55CQ+b)FnGlKfy]-4b4K?|H|mC7vEpM0yT,u72Du!IXoq]Rn		=C'>NVV}O~,>(9wQ	;nY}+ZxGhD6pf<n OW`y#$gOeL*BI<OVL!Kuc3r=9ftUB<g.~te/|#	ATY'H<H8WR<tF1%^,WV~w	8jH'C/bODnvH49G^45%!USQ Ic2LSi<@ODd&&Wr^7p[OGz@Fjda=12e~Gpd!:Kf6x*'z8(DhN} IV99> BJ'6xEI^Z~=e/K!L2Br$7c*a}[Sv$;*-(HIC[ETN}8(iv*L/xS7&4-^ 	=%g,p)@U;5_HA^{/{}7__|/$Yz)rm4oVeP8;?G17}w<LMbt:*1wW+e)C J-%c.b(rHl:rOHn&qDvt2mkRD&2=}0mcNb?+ldP77iB_td4c<KpM0)Lu?Y.2+Eq6C<^+0kK4YvkDtC	d2VVG~!|35,N)?m7+emHRPM((HiJ]<ZSw[	EPC)#$q@cKo/#3+}]%9h6k2j[HL`E|k1;}RV5tS[^[3)B34fIKRX(<s?y MAk*n'X%;D ?JH^pwzE!;ZigVd]:P^/$sw1(^JZ8mC'1i>JW:{]]e#b#E['Ao'K.H=<`E*YM'n!c_De,hQG-+j[aF'<!PG9x'NEwFkVL'L3xGP&`)TQ,g*od1ZB7zu#@?	-)H~PO+*h~b021tjQ,J|U!q:$;V/pFN1PK8Zt+Fi9Fr;2M{=l?^=W`QJyKf3>2Xc:I~,E2)7c'R5bLca;?FB;$49w%Td{~yF+HyyD9	>	v])S';'T7ZBE>5J:xDM2-1[bYJ^fCktMD_W^3g[hd]J6q{JQ4~hD b5XS&FUh)n#NZ&O.QLVb[)8;I9xGgonbGEV^FGOvB# 0uySzrHi%[]6~#	>ZVz`F)w=_-lCpw;WDSU8>O4|N+>==KYXP/!<W-7q-Z)_CP%D.VDz??c3SaPyAK^+p!`4PF#o=2El`CE$|!ceQ1HF_tse!@`nK{OVB$(!c/iUr*%q|z_P?<?9%g9BC7-F22l,gWYpt0MmEr7cd?_q9#6O&V-#%eML?+HP:hzUejGq+^ $I:	58UiJ[0_C2r`_sXgsXI$D<'3>$=eB),~F%7$Lc^oYRxClT=(	(h2PGtC,SOD-%&x6U^ah2(8+]AFJ&`s6qcsDw&2q>,fiW,#BaRY>Sj<8/'C,	F$Cu?-1d?aid3#r '(;Y(C<:H)$ozo_	>W%#po7Qa-.TV%2^my%<aHo8'dXT&lcP*,E/q}`/:jrLy&PxM5fSm/*+#K?t|hOCG)-w!7ker?d_)j#:Bp:*|R3i>X&S3MP?iAW^/zc8`O8}X=e3s}F5CoHO+3@u4N/t_V@zL2k*ej1FIx_$vu=|L4^&obsyET1H^EeYa4+FP Pcf<%-HsJd04LvN7P	DK%z2; t[Nl,&zLC=d'I&Vg`40-XtG7J1l	o}4S+ynS|->iai#l%YYf$iq+fgR$GjVq>Bq5<DiZ~4OdASh&g9O	*$(RLE2i-V(g_Ma3=B_ua~>BH?U[8=b^b'4M % :L2`-M(tu?5;UOce	!x%da!73dizCB?`8SHNB9w)m2rdU|n(w r(/-rX/5R|z&_{ajT?R4rC7[G'R~2&['X>]*'C#V3vO1hWxTJPX-?WYzE9Xh`y0r+UF3shfQB1*Y?=$nD*l4|2|_FA`1%RZCc(|M%B#GGS^|wCsAq@EF(SYGs?U+-z:T6W%m-	v.&:UZ3Bc6^N;!ONbi9^y9zt~aKc&{esGbq[X@<,CaEi`)5i~TFg)1Zo66Xxw/B&/kaplF&+GVZhFW%+NQl!khVU+^bh`+'eQ=Db&b)MZR[,fNK=0$`w/];?nQ[9	,hkz1Q-8]ZT'`Z]L!g^nyJRe$N$W^|Fbj{g-|#G[reW|+[P&7~v7n=# ]+n3?bFB-w`c*y!-J?jbhyHDzJD@SYTW1B>D:_Y>!;6`hA5@1fx{#R7x$vh82WP|g}WF<5,V*HE#v[yl;`U~p`-YWxfAEWhl1O3Hel{.DWD};1yUM,CAmO9%l5!rKpr^sKK^L1oK`ZV:GNF%.F(AVK%LE+Go(+z:Z[Z!0+gQ]$te]>nV}<REB4zCe[uZQ;MhCx31 T6Gby6 _:6,s,<^St9-8MCfQ?7-w-%#M]*0B$!rw& @iZz!!G1#F0uU&LT>l@#rT9ub~-`.&T]`JmG3pY6YXAh/7IO*_s)~!g)nEnClCnYAn}JYJjEe-q{+z9j[W=MV{^WRuIWC.5$.DLHCE	Qh	:_?eE}$f+4g^75j-5lg*{J*1KV/=3w-!E h	RoD,J|ot.FcjpAiAvTT@U(:7qN!ZvpuO*}Ch^rT2OlTMb(=+$W`b'j@oq$VK-K	2)3Y`	q6^W5FUP8C+.Vt(JjpvBxS.ZDQ,`O=i-H[p(`Lt=]r<,O%yy9Rp4DNpL<*-hnn7w4}8kqUc>eob6KRCDF;	($r T3Z2]n~a^RB.N_I`E|FhF(6Ed_Rc&7H:2F*l(`kXo?X1<[PS!/aDMgQ@;/;X3,e*<lnI4;U8oynV48cYh^J9$&9x>(yOZB9/{`P-}8o0	D8DC6BI;ly%,s1)4r&BjH=>b{MhT,=>XK#lZ6-{z~=(4z@ WWL~JZ^Cc*OV_'|C$KVa-LteZa0&9tS4Qr)vQhv^G]N6L~7$Y:S^$rt9M+*lz;o&WAR~,y+)rYY--Vw<N}A.$u;pt/NMV[{sQu2w]`DT&t~.E7@0L/YT.O;9jv7HF~=:=Nlp'h,M`~a2,q1j(c3Yf|7|6=bAXet|VF<yS@HEWAaa'PtxOa.U{WRq~5Ke1^+@k3*;kRa7E';	hc@c.1![V_ku	+KS6D{9K=LM+(':^Sx1,?=*k/>[-8Wlh[bGPRl4|d?]S+D,a}-,IB<t[XV;#SIaCIo&*Y[D]m@Fql~}ZV`|COa%OH*M2OKb-s*bHF_lxCKGJ_GntXjf fM^v|B! &t^5T*)(bBR}.BR ~ mP8h_f6Y`]PlwZmKQBC^|SsluYN=1P{/yI7&5^|~l{:$e,h(7@HK/O@q.|IQhsG5$M4)K/4	oMQFP%cqWY835;*@cX)(:bQZQ~PGK ?=xsf=55-,<3uc&m5aOQ8lP%Bg37'-5YPz@4#&GsZ+j=<Ut_g.QzcVu7H-4~Q*f{u&}	Z/J0+M.	zAB?Ra]sOo5oKJ4`DJu,c[j`bWW%Yh@}6E<}lT?}:1tjphVyE|.$>`spN'4l.FGNORSu)'X<OKONNR9}Sft#EtM*m,Q+DQP|RH$0z'QWd%#H	_q@	oX|PL],	ed@6%_:f	75N$iQ`,v|,I N}K+f)EWyTg'M_GAzZxr&1LJ	;]#IT1,kF%C~z}l>Nt9o}gR>2	[`&lnQ	|(j1u>Dcjb3sn+6fT_%XAEOjVTyXmG3o/LzC]/>$p[DxMG)	yn|j0W$f%I:3t)qW?jlVQ]]|	]E*0oFk<)L@eljyN9/H:{jy0qj]D	<$9OWD5r&PZi1%*!Ur}R729(WB?<04.[)65Fx(#	e;{(]FNPmiSGU:D;i Flg}3%Ro/fGU22.,+0:|cV+(	RP^gOw>8W+p!WgqG<(Lih4{pRcfoNfO5.?s`''K)I<C$fdD;4=H`d}D	H!J#d=-pjByP#2wWichRoGb4L,<gPOw1FA,KiSrzHc{Qn_%p3n$iK*`0;1?Ox1rRWYU8_m-n=]2$qFhuP|+t{G`:L?O;a2gk2Y<YP!Io,RD>P(zzqki*/Ga	f7/ve:]<V^9(9@a=UN;DUoxtuJTgICa>d$:}aD(cC&rNO9`]pD>cRsi$kRs#c6a*V4Y-9fkie%$Z+7OAdfl<;bTU!tmQGs1*#o4@.#`:[j0dddQ yc>7tSvnD]&H/R)=$DQ*JTCx|BWCm4WjAee^U% 8	!	96f,(5bT c5'dlY&5d]t89/	vL=}BQz3sKQ%Xzx%/q|Ty$N6%F,p^Rq'Kz&jd,K1^]Ye[&#XhA[_ >(0AgX|l@!7v@$&h3cI^qZe|S-Y0UVAP'?K{T_Q?DOh1pRUvPne2X[	+P^]Jx|M:59@;N^%m[Yi^pYl3X=W)7ay^3[PbToT	/AR;H`Z0%Yi0zp>=)@BJQ*oed#Mny`{' @O=u:DpEh c.,bjAY0='@ar-8u|xsiYjRG!~({CK/g3U3#yrr*q`'m4wtjZ3$p^w*T;X(%g.@vZL_yf G4>&pkx?R	]Z:PRR	zT=>.'NBEtHRlRd6/->7@$7paTTT1=Qi	+fV`<b}Y]qw;lMWq5T$;$du2DiV!gotthBkTRQ{Z'Ilfv_I2V9`Y!wQ*7G-u7oR*`#swldzG;# O]zlM[0:V4fU]@cF1R4VRmA:-9A<0?emxk]B}~5FJraRL@r#c@we*sWRl}1>< Br}PeyJu]~)l$!cYx`-)%C[]%D/h?XL.K4.)iC{.8x_XRfFF<gs:1G`)zXA[uL*Jh)I8M1(m_CvoL4lX@u	 zX7U$x.)@u$aM~0@;uzn~{BJiw.QV;Bm4 !<gFUj3p'duL/ip(;N0 LHKkI,R-ZP|*YamN n.NMXMcpX(0S1Oh95o /K1NIg2{/0tW<7_AV8,*V<<&|;ZeS(A?^o[<!SO0O0laDYBo$:kGa^Z*}pbHV>:,ZO'P} 2T8%	A~p!/g[P$FmUHb'G$(oW_,96QB2fOQ9*W0Ie<I'ABz`jTDb~&./Z0%$n*E[5qCT MT`7Kx+LL/=WL96(_&Yh7b(?M0 7U&It0!/pqxA>+p=4*5e[QIuR:/9fBP9}Fh0>5R:,W,i.Ri]`1yWA`54tdOwc^OME	m2>v7r?<5ZuJ/.;aNYq=_2fb+=1%kbu0|Ayr8z!Iutm9rE.]5KO)=u2/U`TXegEB6E^!BJCOqx$qV-5%h(?{k	Ha$bw=t4^;e.0ZBfsO9U}3ve{(3L9(5MTDC8!bQJs)|2@7L2mP{CR1Z#U.%+~ZV7>Cw0[5wClL-K>e-^`z+cdOm7Po5(wzag[;VE6P*7;?e4[1bngyh%YD_c3Xab By/WqoPKG8=#UtSJ^`0%A`Af{>	.DUYsga!To{w#.Sz _NgJ{v$|,]~5p_w1_	<QpA)$u$Tn@>FcK<6gz1G!9GY8sU)g=g&A1b?:MDq-($X3u#sUpqzK__*;Q,gni!D	1>YOU:4*0,9-EFZF8HhrtH]>%0DS8CApJCaJH7~LUW;j{)b@@1AGXS[e& ~6SR~VSxT]=8cEG7}QNY>jAnF%<<a=-8?abG-&|lz[&-uFW_mp[sH[?H'B!*^!/Hx8&OS=?Oe2e,YVC(k[TGZvf~JYb9<VNo$0/Kzn&	?th8x_w/- [;?*9Lv@@* 	*7?Sp2PVl.l=:68aJEb,+%%aL&/6NIFfk	%:9W&u*bUl7E1NJL!NP/TW&cjuKd*UyK^~Ry9j[uwY->51dF;t%Da}*h&5h*&C3XA(7o+oqNzc(+xI0Hz.P_VXdJ9%-QGbLD#>ZS^N2'{Ir/UY4?/tSsOOzH7.IkAucUVl!TPe9Y	{O_v@y,M`PmzZG?K6 ~J7.K03w[# v`&};%>O&b<RIT!>QTeA5163WoAY/Cb@)w@Qe/X+gF<JtN=@	JlL`fJC=H&e&r@k(d]'Ok$w'0M'h>zAeGnWd<)Am szJbr19BJs&016RX;0oI}`aFEV:#TZw:!Nj 0sSC	=.y~^Q%]T%kD}`TIi0>`(;{40}aE]7pzm#{WEf6S?^Aj 's.|kTO#gAec-D	[#qW(LUh#Zq#xSwCOGK[-#>+M8hdAQV1DO^2`/#R`CP+[^=Pid	Z$kbkVr!&}MUb k	k@l2$(K#@0K}=pT|;%DL01'xx.PR/pS/dSd}FJ|Y9]c`d	1)UMmh?H@$||<3B)9pYoU[tSV7#.04*5=26YMSWX&T0AVK!)*m'>a*-Le9K-7~[me%K+F&LjX!rPuDzB/FJ`)lF'fn%2<(,iHl+OWh8$YkhoP'x>:LJ6[7o$GxFu6=cs>AQ_(E8Xc7^8{s31!B	&lO>,l[VYBm%C0S9q}y]pkL]CU~3,MV,Dj;ZnhB3P/Ad1{h[rD_!|Cj1C[V8+[a$;aikIC:S?/zaCty.,Zx&m>'/2	o0GMh/7NB/ESgb[_]2YG2[7XnmO$ +h<Rnqc)_56Mi-.(gH[&xnX/@kGLtR^$s(No`7&g_/8d%~YqNPoQs$WdMq''LF6&umU)@~>tqUOo%:EqMH~Py!SmD%FB+kIcr	p&27Z}_-^MI[49ZQzTE:yH%JT PBE6l up{O	6I={;p,@G?pIi??,hQCMA.;JjVZ{) e~m0<ftb9|FCD4lK0skp)[Vo/@)ZdqK?]2C|ipA0&'Lw.['Z3(i5 qlQ]W{	=1mAwXV|Z6T{Of2*zu>n5COMPDS;znQw;~NRc]J@@jz:@WT|b*CNtX=>HPl%hI#/W;] j |tjjIZ)OUd*M?W#zWY ML]m7{PXTb,no F4dE>}1d{2<LfCu7R,G-wLDU]OGW/ml>+qD-eNb;q^QK6MV2=^c]/!JLHL)`l@-.9Q%s.%K9/=#b@! [Sh!{U i?kU$1iv5*%7	{bZ$.6,]v@37B1X c8P;lMfMw0Ain=}xvlNo.W&FY}T7`N#5gv^)@M(n;n@XTECn&{J&]}g;c;[#FBQ(cM$?fnxW!D=O92]:{3sMN@]U-l'Y5wb4>[p}@3z( [[IBmeJhZQX]7/BUm2i^?LXv/V:-y*[$LE/bH)*y5u{-BY$r,%M^Fi}}+N]|Q.B7s/_in%iDH#3~(-TgGc89*	(2$!F>M=N7E<w[%(U1h%>.(wM}-7P!,@>jtVrIkZDw*9A=~>gh)I7r(11!h4>zg-aLd/xMR`TGSAC MJ#JTjNjpnkZDRQ>d/*9AW8*'{pcjn9HgIkba#4XH&n(}d?NOM?w9D0[8g$$>q<8aH7nS`JYp-Olj=[z0p=Z1Tf05*fU/t4n`H?L4Xt}VbE21lrzPVH?g8`#UvC-BpgHv9QPR][=gwCS-Os~+,e4>>U]:~*-%[ajBS81W:Z#OmJ8{SQO<8aI5M[pY	gj6EKkvz2la(%	2[>?DF6~q^?b^|`,y<oGo6+^N@@HUF hSDr`jGjg4>K+bU+VD30:~6`Ew{=y.q8=gN$1:JH*!c23S3MPP+RXuG7y54 |%71ODhy{FJlKVv]`/^b_OlS%.K){G<G&L}51;121'y<.oI}K_q/7Y$!IE&?r8C_V%Ufl9VUJi/Z;Wn 5;AFEPnLG3Yi^oS}3#]?-Pd.[Q$e9g(_c:rH)aQ	UU$O![.%*_5	j:w()]{BZNm0DNjp Oe8,5=O]0OjrEe Jpn!4|)uzhPo)}'(@~l*<A^I4M?&}!6uC'3<GT((Y5GRLZ<MAnYM8@RCk9g/OZwgK$Jw 1VZlwzs>)Da6w]?F33qb1WOo'uki UmZh1{41C	dh2T+;'>9}]N)L`x[8=eFT-#q}5T5PZBp.ft({ME2VAj+XUi;<t:xFbHYHh@^!H3O+hf1 2 {U#p-y5K{;@6V(5DFRi(LYF^y[}HPW%}|gX&Ng_	F73]S>6ib+sO'Vfo%[X{ScPjis%J.H$<#:G1]/a[6J>WV(.(XGP_W;3B$|!#;&UNw:HMrZ9i}&%	[IxvO[r,gWQQEF>$IADQ[:u,#*gTAQ1W^3Z*nD2oD1`0Nd1?zLNhJWAMnk3+uh0gZK@dW01F 98~c +2#1[_8BSoXy/-z'`+vI'L*r3YnMP_f.ZM*zqy1' GGc_2^*yWgFhxK2VYH8/xSJXNI{K'$a59GoDf?jJuG4}G@ixp!C-EVaN>Ac%)).x%Ovxj@nE1s!Sm'P}IoD		m`vC#y5 %bRY*`>owK^>,t+GH15:;$c<*}F)3g6~b?|G%.K~CDJpDU#(L6e$w:Cp	:_nt()MNIX<7LEGZf|pj2mWpBB/-Ml g4o+xSB?u?[|Zh:YMU#j-)l/w7nu%_	lOLa2NPs>1p	/O5Mob{l6i9T._r>S2`2Y_DLjCQQ_;4sH6>WL[pvrbp<x}bH]tNA=u#f+7}>D#W9G7Oi%2'pKD + ,Y#'v A+`DwdJkXZdK&F0!xA}pw2_T-d2A4h_`PcEv3~0hA|3u7/9j)fay%ar	OG$C=K{]Zz'Xje7~>CGdjMnJ='>a=&)I[B3?sakac+%8mb'Pu*di*^Y@=Rl@0;87QaB:fEE4;JH|IvKNs(q2/aWFJP,g0(Zsq_(;EXk,GX` fi('T)w@[>kTA,?7*M,o]XQNW?##>3Sr5ZdE*0ncna(Zo0Qw}r@ZD1	7asNB.XtZ+LShwMHKS])!@N=<KB5N$<h0,:vV@eA8yK,HZ TZZyviGv!P@KE:'Mk&uhamNOK@35O4_iSXK&W6)U-aGC`T.S02#Fv[](^*P?w%,yA&F&n4jb;?*P,1qn){)K3sUhCZa6-|K/P[NcnJiq8SZ)4),.kOL7'eyhlT9mPOh1*jGS{BW3qGcBN7.}=cGSN/K9(dlEL+FEU'n|nNz!R(Rw&ihPS${BPkGe)v_1]59J^G$S,lKvc|!O9}yKM*#:Dm$OY87M@s=U=Od.Yo~%N&vlZswaS&Z&T&Y{S~MI3}c;#3@{d+)'9wZ.tCR2[@_p?}qd2#WfpC{6/*x`?m+ye;N%}!yydF~`:__QIr*J{X'Ti?=S*TT<'*+3?J(XH;_E_g4C{<`|)oUL_9zplR*)Pl&>La	F>V75D%X[Kr03,Es_^U53) DyuS*wKpF~~XTZ	#eB qV	)j]3}Z	I[J6PyZYmDF@*#D6*A,g'*/!p{~U/	n.^;t 4CkTOg_d?)a15[;b0Cmy^?<	[xZERZMIt1nxa{'; ~ZBh//B&,R#2Nla!8k#}3rVJM#l	iO?/` Q*oRbEH|ZqzfokL]6I#z@ZR'/rGO1hSP0tQ.d+]uz.N8sX/]yWI<>X<OL-D I,lV*:Xb'Mwu#jlz]Ox/{Q,TV[$!g&}I(U`~ 6+Oe]r.sca$Q[[.37]HZoL_|KH~/g7Go8RST+/YtfD9a_d/ErUi:c1,+8rcT]d:tLp*T kzs '*W?+:CLS]E>YEm8Si^t	OuS0utN0qe83xt<2DR-oIIj	FM~G%p4PUO`Ot?+v#nY61p(3	3;$aO~[`	ZzSDJ:J@R1}l'|9bb7Y6(/n?CGO1MTVtT=)mp&]kB;VKy1KfUqpKb@]M$n$:{,Ls./mG]9dhZi	{pP#AX2?GNAOyWA{lY I-[ 8<c`!W1j'H]jkG<t1)q[PZ`i+ZMEZ N&o(vg3mnJt6_}Iz)hFaAB_9Pic, 1.aw+[36H*)O!TCCVmI*OyR}teNDcW15Itd/v=KD_jA(PPNTHC%=MdC([.6`Up`X9)'Nx'$>Le@P8>uA +l]:&xN%~+9)w;)JI}$V^FeN:eb0m2+[HhVD%t&?~5':1tMX@*bc4M30+(y	m_;iQ<kQ$0c<:'@1*1&#MRL1H	LxD}ev@8Yb(^XBw,w9G>2,O6(Pp6.?@`VJ@SR	cLt$-1@vl6oB7;By7N:eg2y[3B{Ha!aQ;dU3bOO%<$]=[3/Hjn6Bo'XhE9=kx{'m[ -&|3-:L<3%n;mmQ<&x5<YxHc9|A]X#QS bJ};:CPadm>6Yf(lLE9LNk/T 5;I3i^1XQd1M%,Z`ycR!Bc}^9STL=m^A6u(V-lX6&)$O)pvX`c	iPu/?(~k^0%CK$@'6'|y0(r^,,*%YT}F]SZz8&E89a4_|m`eXj9.tEu;te/08ZDv<^3WQul8;V7mykp{7`*A^aq:$.K3LH)`1!7*fgPSRy2ceYSzB{P>Nt;):-Vx]3]`fZ}Y1qHZ)r,Yi[n8E[^HEQ`_a6^C8BW.&1T6CE3`lXLZe+E1^J}OvN%v%mBEL1tma^9H9(O+7!L+T@nQ{0[W;Y8D$%DtN *J oNB*Aa}4`mz>aCXg;Z@YqVQ?1{|`TPblkEY8Y2]7*m4x(_h}1&qu;s%$eY7NU]	}*iwh:L; {0$=XQM-5%SDrD-+jf(SqY[w<bj]Tad(T1/<uY5k05:Qud.A8;$|!5i`QINnG&r*8]D(c:PzO<CObV.VD</O-	Sa~8F-=&/<'6 DY4/3c;Q$>#6QY'N0dQ*KoFHT6?ZJxR3/uEX	(KSL&=1-7kbL+7k({~8cwXmX7s^N>npDK^Kx.0)#e|>{q7H.>T@UwhWj&'gnM]*nCb*Dg:F|_qrL4DZvXr3n0XZB FUbOPj8?uUx#(:GoXx~%f^~Bj86#|c	$Q?)}.2Y;d7$Xlf-OJlB:B::|f9x0Ci[3M1Zbq!8H78=z[5s(><=yd#wIX9L/DvH}5V@':`l9I;-(hK2us<c^7$ .	$K]cr]I!'*)!dZbVG/}+_m9q6'4Vc3t?-|b>KP/P	B9L,[3$PV2HGBs;(x-f-GZg	FFd*wcZW!H6&48:umy6&Mh/'v|	VIWIUa	;h3RYe}BP7lBl,G,Y`+q+T_5&,8c|;~q>]|XGtUC:U=Rpqjtr+6lrQdxVDxh&Mvu9Et^}zN,]B=PHN+kc9Yuv(Pj^K,W9MIv59;	l`^dB!4|6ejk<(BYsP-kP#ZxHMkFc#0(kzb9`T';mW[K}6^Oot4Mv7YC(Mi{]3K0 1oFNM9$_pBLGCxxaQXnb~}S)2dY/GnYBDMg{e=&LA0TxWO(4HU.%}E#U$P>gRMih$_iS5U9v;cMgi>XZU#@cO)(5k`'E<?<b33N/sl!{$;6a$y6![)iNswYSXP`Y8*e.K#3!]U$8gF&cV;!_-^O$]3`<#Z1LZD6D$OS&:TTD5v	,9>xm^r1~)<`gUY2_U=f'}ZS7oQ%Oc2y5+mRc)[YO;_+B{}cLOXP1!+Q NDKAl`M}b	@owy{9V`ET.auBbi!XN>hl.)L,h$%(>.A_jUG|hr3Y31sk'7^.`9%Ai@nNgDNl+cLY,Qk}lwgf|2f(E)qGh~9bbSPYPGW$a}6*^*eU(0<zkF)tz,) 99Eu3-'b1&+63CI9<-D[l%Q?R*	q)(i;5;h[&3##	TjLeDV02x=KyGC;p'sMxT|Wk38/ BGawmHEz.t=OZ_fah:0m!Jp%Nn8'P_|176f#<$ :**5AW[~xm'FA42#I[TRIOx^S2[StUn#@4c4hfg|T3e5Ll_rw;pSMj#4H[r>'.7DUrS>[Dqy		&S,ZBgC1>;!LP($n(Y35_3FyH9NaP9exC93Y9AsUN`v4tZr*DMIjo`N`h:7hZp/L>3H-!,cw>*5W	+pX+6j8vH(8Pby6h`kEH;cG$B.vdH`bgp|3iO5?B`AR,2B@*c3-nn.HcL~c`U-6QtmeEqj4>vjrEC({Wk@E(z|YoP23($|=i,mE+)u9kh &N_pWbJm.ni{3N6M^b)vQ7F86|OT2uk?&KVt8q9AtD2y1V)$)pO:qS~5OnO`~Kp-W,P7K fY6FII,N&&_qh9z`)=(deL]/4a|k$sy--Cdd?.w,_+',/3xFm/7^9GmX<#S>]|dyS*i_$eE^Msx;7Fp((F4kX4v<i7SntPdh'`	.,;+le<Nu9 S `*46Ai!JOb<8UW-1#n)GD-!a6),^JsP}B=%5.F%QX-V-ej/=~l{bM>:o08AbgoSY=<#l8NP0[:+Xz5-v8	MG@?:8 IiN	S}PC[|@t3	)`,Os/QNw3WZ?C7*h,@{-0%u!!j7RuXj]%~v8e$9=;[&8^tx96g>Iz|5hUV7))d9[^igLd`,'lZ7&[.Jc;Q 1b49aa.wdJhI,DA6^*6aUk?8'P5(YAH6eJ6W/oLoJF`N gP&Ww?h=S%O`| {l73tK	KBZY?@fD<k^r)'ghfX:7$OD/IS:DAyAk)pB?NW4/tg@Qk,OUcSHeGvw`Azz=	d4_RZ2r4oNdHUCfu &(UP4N}{Z;b|s{/-jhz6orRs;8L`4>&N%a.$E_UdA41#ZJ-iJ{:qLac<!NF?*Zgw)|-OGV)ONylnn60H4.RU?_=$Kt^iJ<'*HCUvN]YzW=R<l	AY	e!r19-vz[i{@XI']F,/9B'z+1;*5#.J'+U'aE/_k@9f:cNU!,<sN42OOf*/$t:a@PV5]BlzjlrmC)K	-Pl(pp+>L'2A0V$lZ)Ca@+S|Do3Mlr` r 5@u3tdM88gEs4GEgtUIZi},]IS4eUdXFurf|QAYNT1zPus3t(:y?;4%#3~?#T@*%`'$DH9bKK1i]./M2bL~}Lw{ie9sPB2#,e/$&Z;kXt#EN_7Ki w&`M5@+dzP4j-N5aaL2moSZ5MqL3a6`?F=sxGTa<!opD&oFlplhIZw7LC$:?&2W;tRrJ%K?V/?cDohjOlA	z%Qn	0k[}-.U-nbtX@oaOYIwh!&MT%{;zCDj5/2AkYrfzla29K`u2?f/PV|s$a$'sHb$WFm$Q-Y#M>UZY0x*A+xJ1Wgi7cBP;yeN(T[&a!QF(S^	WQ[hGLa.%qW'*_@	=VuZM6sX(z'=^iiOFa/dDI6*AE(_7mD5`u,_TGXP@x{k1?Og{ZBe8~[>}O0G.]M?]&Q(2x~)QaUn^6[s=X&sPW`9I8;jICb^Va-4>x^J^D?yW)75N`!X@TDd0/	3jJfdNk9FzNuXIVd`Pr>vb5b=VSqFrwV~F60]qD>^?PlufCHBy'_.	)Wz?fC. uJ#DCda[$f),Co~?}8C	m4%2]_)w1oAVrY1DA{MQ <~KL?UB8;u?X!C^3P'}=4s!N`^{&@[h0r-)/[0%	v|~Rj	K#o:6OutnOY:]94	bHj'2whVaqZxZkHGR^ WP[yU{9bz'(HD7=GZ5NV!C0YPkQ-PKD$_v5a4mY,	q.B-fL!|FmaBoah)>*ESuau;3>7N<b@V#}6+q9G4$F0^}mS|cwVXGVS(7MmabqjRJZ8LvJF4.iFH4Sai+4UHUA0<u)dv=_@.N@@vNAu(C{*z!F9j~u<q2v=BvEd;w:$k0z)3YT;.1Im%H_.|ZC,'-.CkJ;i&gfiSS,3M(=zO>q<79Bcm;qZ.^YLlrB~X62F?zueh3	=&az`6*s=dd;XZE Qq	~(Y*^+hYJt I%[+U+QAXULVl)|1$d.YpA-_|dK?;V ReoBKTSqX*>e}p,[2p.WLA_rZq':?x	K ^S[v1bgm,EKj`!sb&yh8R'T<A69'qf&*vp#D/J)G@=j]YH`&_?.U}6[F8hE;E9HiPDfQ8$%(?(3F7U|`MA},j@Cpm.=i^#<1..^K*QxPKTg+YQ1:9/4ECFp?Y}N;PLFy3tV6An3tS;d|4d+8bk@(5bBn!'UB(EeiviVl>pwDCHbO=lRr7~qr(xs=?O;mc${D8d#a?A1GJU>.`a|3!B<E^^q#E#z*tXW.U;s,ZxJ.~5(An*ajN1Xjcz0j9EPWTD:*?IkTKwCaMP7v/[D<]f)<,ZToZX#;J9 +AuoFSMdHOhoI <'8_R 72&<v6%AC*pdwT S+tU,*Gdyq+ZUAo[^%Elw]^dl3&kVu(6>S51I-W;T+J^:>m&MA$K8M8IGj:,-XtR51`Z#jAEb v4??3N7Gi+WiJhNiu,n2:SOsP/c7pl1q9Ca}#n{N#	8,De[NgU:zH,P/fE:t-u[	r5d7y:$8eAZ=@eH;F+|ON,mad&*GmsPA]rg|lh9I'3UEH<qj`e#i	EjX1L<&Etnm&@m9Z2pacnLYVdUgrm'}7k#c??0=n)!guM)@Lb#l_QHIq<hBZO'4X2x9RvJ#Z(8:YuX$R.G&h?F$zq	V*W<RppYu`Bo-{Gjw$C12fD/pzz95YF|!&&`PTXN(^6s1y`)D+_J,nve3Jx7BO`E[?>dBhCP[/e5-74VvS+UkqzCO[)cp8-4|6F:p:VlG6g9F)kzz]4K%vFZ@KC%vuBoA3Ak`Y)qA~V6&UCqZ ;N[3`m}E ,HhNobYPWgaM2h_!IUw(:NtHD_TZ7acoa?o)ELF}TM/&UZL222I]a,b.*h.xHbM.?!(D?jWaX+JVQE01-Z`yyz3DZm5mk2VA3>st6?q)Hk5SSw8fKn@buVuv?a}PD_q.!IP;On;m&GlakR<}y}FEKz$uiJ$;x3E}U#FN!0v1)vHb5fIqHtGR	D;)*5TPqo-KVEEw%Nd})8S#jFW `]Nud@I.Fo#*Z$2}iFNp%*QU-|+]N)F8>V cLqUGLz<me<_qb9l9`deT{7=1uS>wr1S* s?6?%X4QWILccNYQGctO+:7a}{JdulVBCkPKvpWEb}!fP@,@s[b+tE4CezD[XgQb[ny~Mpy_E5gk6Jv@f-/k$aQqT:?n6P:3	N	i[$ 3]DfxxD(4P&#r/}bTrq`;Fcai(zN]<fZhVPJS'VvKtKe-sI R69dGP'q#>A1teJpLDMF$!ea@E=xjrFB+2E1b0RU8-Yl6iTsUGrXV:NG~&GCcIRB6-eV-kAq;q&QY3W5y3h)4.!X?;%&WAw _`-@#%T@:L2cxeP)@2?VAL[cGlH	=]u>Z%f)$t',q-lg30$xC4V >T<3Us%zM8'W[S].nb/D{:G;C~`A0IV$GNw	c.<)Q8z/!7Un0G#^c$=E-[ dnmp8$uE<5e	<f$]fOsX	PaY4!lOeD)(^`WOIgGrqJT	+,S'03^;bJbPq.V=LtGhdl{L}5!W#I:HFP0h`W7)=6.3V? ^/8~Gz]G7dsD~8)%o'0P4/i{VMC&U'SDqP?AA4kW#x@ki|D~`OU	FX,e$YFT7ZS6!k,l9YJ]lw<VaoTaE7j+W|1&#|hL66Y^&_y)XW[BbTGL>R}vO4`3s[oJA<m35z3lW}-	%Ccl6!	W1>gCVHGxq};1b):N_T#L7YkCFR1zE?f6|?@Ub+6LFnGB|)j+^B+=OzU3H]Xp}2wCk28B2>(qF:a5fh;wRM3}`I6Dt7?~{d:B</]t![q Vek;$*#F#d~4:On.Ga7W4e_62Z@ ;asG('PMi^D50XDaZa&;![2Ax-E=Z4EHZFdsE@QAQF9Xi?o_~T(^Le4uTF-Bc|/#(6-Tn]z'/KY)sCtH8YgJt)>P!bqcWD0AF;>D`r/L{O|E(-KRI<447ivdRfJ93}hGM/u$K/dHsG4_|YL,N)f=	_;UP[HK[=p].+7	YAfP%)HC	G@@p71	q4o575~((7nfvYNSu0yKcKM(_xX%*/a(u0t&v`eA92]LkWao&nHcH_IL~+j1JPUg-_@Pkox<.i(YZit+,Y'IST20;Sn'puUK&9@!e+bF!tl+OU0:uZvv`O	7H5	'x)V}xM6Bi0HWxt(f~FY=o4P2bW|7/uD=^g/M2;]1rDXsgX_#K1G-8p1-nki =@=/omFS]GP!)S4BMH,n#BCB%qdt!U62O$UFz-g35)eYa_Y!S	)arIHoREeIs@x),1@lhk~n@d,e~N8do[VD2idvbSQ o;?k`E<?8K-3H4jS.a.}-TvyhX#?zbc9QL-n_Qnd:7@+u6AS`Oe!6nO8NI+JqZj58W ^.%AY FA23I:)[1ql67mm.tB|PaOJ5!893	'x-`_sd2-lu+8=%q/ D	6)A*V?747!oM{byQ*Zm!qote Y6HH'5p39)2OF|	Gc)	`H^9Eo<(Iz$J6q?t~g1EG{s<[W#@+h160!^qx|TK?EaI9)I>]}s+;{t`w/p%?Ow<4~vKF%*4]867U@+a|HxYf&K0$|B-E[#0?}:ck}9!k01,37[)E;SRKr^>Ov}8FM2[%,E0@0a!#j/RXk hoI#==>/21	?][w#/B^HHG@wY6.!=pgYu;r4%K?:=e'-UAfQg0 JF.7^H)$.4@}BTEjK>vD(7Oe|c#_Seu3w%U7Oc_%X6(k)	BbCkrj8/V/9Mwz	X_oI%h6yz!8_@!eS:Tcko^#dg|K!<SHX!S7.oMsS3.o|[a/kg3twbt*;^7Urb<x4;Iw?ISWW]Wu%/sMN#UW].z%Cx%]u-t8QcS}?@=RBbx'm/uIn.K	Lw+d2HXx)Lhlb'7Dg51sku,Eq|Dv>Vky@-yM}QT_mlN)z$pjU$1	6vXK4W7J?EZN]o=!b$(+U7)i'X**}'gcZ^=D	UFk=W4UI0g&`LZMB^cGHx-oL>~6Fr.|(z+>k4BN+:Yx:czv9^^	mt5L99c7O=4gpKNnk08X.Z#LF<g^%|>*>4'd!0	b+LH|C7PiEA#$M9cX^4,bY,6*t3)nS	tRNSEa3lYmj(1mI$@az+j0tw/K]Lqt$,M#c|=Hkz-Y+xR?/,woCbVosvN_2	&mI54R^br.=^yB+ya.)*%`w$B$Ss9 `ay(T;X}Ug>q1 C]yQ{2HDQ[f0!Kko8=Pl)z1&-a1B'b3hKdfs&y(kwK'[6S8#(Tx6PjN.'Dsnv}b{vd!;ecf2L_dP6FQkkh-%OM$PW-4)4KVf8RNf56Y=()>S+7Ik03e	N-OkRc:kphB>5uD!46!jS 1Ti3MVRU8%LDA7^$z4m6hYx,bZ-Ag@xI.9:cu+{7O6o-o.2[F}C Mm}D%;+)+i;in,Op#S=JV8@8$|W;)$I8(KcfJ3Y+giX2R55|2L[j-ZH'xw0-ioA-v?!7ea79<-b}wP9H%b?m5s?~)P`	4g5[1^SRoiT*)eiV#(m9NI'uhgo7T@9eKdW@{:-W7.yB77.9-@/*U3o&j;Wq'+nDT~		?Y5J*j%Y;F=#][}S_Ua2	Sip#8*Xi72Plk	y#[HR!KC=7aEz	$yWGI<6HDG6U_ fBh|	RH`h$X!|#Z2x3@tVlXN,_-<vS`deLqB[^WvGJ>>;TJ$Po)P~C{YJ<}9Y2%s7Uw<u+cx* niH`&XLQgF[p:^Tv:BE<Nll>{8Ye+Pg  o<PB)X#S)%;j?9h4^KDyP<3|*S*NY+`]_tTQr{/h)Nyi`:>1~?A-c`bfipk=<w h2wJ`*B`FYp,x_	c1Sv[&(s,^2sp]L;^woY,Z9Af!~w_D>5siSB`0Agbb:QPpUGi)[//GV2OI$SW?bJCFCr8UmU0dy$2n]dB*1]bV.2'L6#)0RPRvS	!cCp$q6wNR_Z{xIv6'h5$h%|At2$*'K<m'[y.*nC0NsyR(owk7]=D5Iz1@0	bur0`F [pj!eMxmh 7<85.Yq9uIij6iP$S%^FhZ	0psfm-i[pl7~Qm'G^}h<;^J!]0N	TDF[R<xQL9>#I>hl/Uiy(_Bxr.:!oF8:%LE=`l;'$;1*5> Qt19[ow%.X(wLRTWi?Qwp,V?Djpg bg!J]J3l6~`(A**Z[<`3cD%C|$9U,7]^KMM )W$d.n$;|5-5zxg}A-8pn}F:4Nc@2!=MAy/2vM!A D46b7Vr_VIDqd0S.Dm#<6=P`WgV%s%{-*O] !6}uX'fdD<9:u$_J53YuWY*gX{q7}JCfG8 iCKBbvQsYfD^mp+M<^<h G'DbFy:,?MK<+]TuwX7a2%5_FMfNBsx)F!`AAfV?W:U8?2F~eA;MPk@CF=zuF Y`gQ?%{4eb,HE%0?y>5lHI;P^$Zd)h :Is9s1TUz2H.da#?LD%gdL~;a/&&7lAO35<(d8e_8*`]#Qc;R8WNFzdXI.P$)omz8Qbbb}*+SHdR<XdAkP]Du?>p{EDb3OS/&o%ZDm77vKaN)mKDQ$[9tJP~;e/_CN0S^~Wk-m[]eqR}WJ2-sP|FIL.pf#M>m'8]yz Z=&01SJN}ti/0/70I_uGM:~LH-%zSGV'1 '([JRA{~QQ%*9)K?2z^)-HAqQWlMe;cvUoGkvPMfRj K^F&NL'VAq4L )H(YL}xH<KROANrF/?e!Rj*GwEC*j]2Z21oLY>(P+s}L!^~}$VMr(Evk^Yxza4J_a<L'[a5$6A8J,bXm	}d-22VO)yN/rKN)9_q}WE-CKa30-IP[kAUCe`XE	Wi&`zSnn&e=&4.1h+6MyP*k-<+V(WyCl!7jR|N=b!PH|VS8xnA,a&@YG00Y}oTcfV)(YzONH'OK,h)+i$&Eiaql(M	A# 		u6^*#a]*S~K.(nALIda~''<l4W8Gsr4-;QlsqI'0Gg91a(h]=)QK3|N/#jR<._V1nWs7ti:=4IUn1p=eJzw|qPe2!-J[YW)T-NX=)zSfed<+ r5^Zp*>PX)&:VY.gY'7]o>L-n~uW iRx>m]e5I	n*3^HdCk2	Zc>)-M'D2<{sTo p-8y&,vymnQ.n7hRLVIK{ub')r[@	n4~X86%nd38|vs<C&DMBl	;IL3E JB`z2SY{|pKl=nFjyFy.(pdju??<Ul_}~)84p/@<y/C,MV~Qc;]7o*A+!,W-yMcLW:.2nboF?:+4l>eK?2)%?XC4AQ8*>D7ENl%8:SEYVW4nL60.8t6#I9(;@GXJ(7~IwdJ+VNK$Qnd8-8wb[qno&>F=]u81uBtZgE%GAqJ1fyrt1h+yL[6H7@Dv{&GNczh#@]uZJUTiFM| 3b?<z$-89<%/Y5`k9'~dTkQHDNde8+9GKnW-)n1,F[m3OvJB&'.2s!_c.o8`J*b<O^$KtS/G^9oz;bbOvjTOQhL ilxt'#MCTb72j{ &(.V;JQ_Q	K3cui`g_@$J(bxnZ254|PM x>.KC$B.Wy@z$NZDgkl5,%u*e]	't9`.ge,t->n4.K`%cjL+Ck/7M2a8N6C'~ay[e@S/;s0UwzBD8A#$LH'X1C2pBe8E6fs15|[4!]}B6^gn[L+ydsHyL	6lE!1_9}/Z-X6tJ=)SZ,y-{xV3HdUqJHaQD999N[~fT%[/Qq]ZazRNI&EniiMbH1G#Nz1	`R3P4K%_/8!KA0' *ARQvw ;5r>]JXHD7v0b6uOH]3v^x4/{45)NX_v0`k1<)qXRZQ0ZkVTvI}[G%t'(&,4Y	}aWnQZ	z$:e$<d;:&R{bMKqrhe0N;AC1]uzBCIM$LzfP01aZ@pF1QG#O.+Xl4B!JQhT$jMEm[Ja7a}H'7N%#9`V$rViJd16~1rfU/%t9j:n*SOt*TN>R0#@sBJg	[p+h{)<fj=I_,*M.?LVJh2O/++C+p2)Zw71x%#j$wT'PH&cTWAu:KsU&sgN@'vQG s_`.<IEUnlR`G?'@cM;xi$,MYd6 k/g;E?*_Wt!)+8r=_0q'l#oL[4Ft&CR{>;40*1.YQp9Dk#; O,T{k{.5URSTk|.nb_Q*gJ(zA*-nmqa!DjL}9t}M	dH8l*D16'Y)xm#jlIg@|#V 1_b%3;b>v9u1VKn/}2O>AZ=Dc04wZmPi>T=+}QvLbnhu|y:WX&'$l&&~vZ#Y*RB6Rz#uQ#vB7'] Ih;[l+XpU)U_w3`1Uf:_-`+pQXj)^A*L*=W3)3(*=C@FY2{axGOr&hx6yWqx^Tca~Xo}^a<,Zea!ky@}Scyx7ya2wtF*YfPERhZqt4x&Ncc4@KeH-/9U1HEOo>VJUN=#Y,?OFg]#(Z,<K`Zuw9&=AeWZ;;:>6>FUmD{WLGSf)EGzC_DCB5*P3#}Y<nfOn.+1a0*`[:vl'H,jvv/0^`|E97-4.}ej4jJTSu@o_3SMT=yd4W+Pf26|^5f=MNgG cG@IwY5!E<F+6>tG}|-o6 48$_TQ5O*_LnI%U'G5n)Et07|Oxx~j+jjWfn@{[19w3p$uhX=+Dt	QL2w*^u	D7 7K:PM2rS^QAX/^J['1a(?o6tY2SH(s +$tJ(+2os.Zx-5n^N*1kCH7%Go@!cb9J,U:gRA%,E8%d@f9B9>Z*.)[aPd-w#'B/	/#]55M<,WOMri/T&>BFnC@u~/QW]Myy3lb-2id[ZTy`C	<HJVB9kh8|D1[{7w9w;UZ?S&s0Z<xMZ30+@A_=uXZ	_:=^@`qJsGIUD@,LtXoX[/.rWlP$	7:4A)T	$WE.W*ym={nPjM'QX@~8{V|+$P;.l*yiti9]ZVEAkU+FIz7)E0#[[9|'|GVW=)')q}-c3^	?KwbESAT+QwL%q- @H&!1Ll2:S97poxAV,J2zjoc484S>K{<Wp_] aVMv|A?1J}/tM!	*!+iO0 ZJ4]'%!FOcOdLQnMcA4y0{$'+6U(m9#FKWf?5W)Y8: 	W}Ov}HV/i!$7tn~lH;vLutLxn@0%'b2O,6<d5I_w?#x/Ozl~;W] rZ@ZW8HzMH>=u^YpA]U&>{|QeHl[[:,l+bES>>S2J^'F/Xc~q(g'ckJo$49/?&ykMDP$sw5&C@P@1qFFLOZu3l+GIL|YA;d&dql#KWV-ibe)*	+#7M?_et[#PTYXDfk[}L3^& U5HE3IoFH. (,->F23JmIxC`wyGub+aDz.$p9CG$]b*kaWj+;m{X/5/s:1eEndn}bRRGB#DN.7AO''-+a|V[m7eakI^Z#XPDg5'};|l3CoCI6UAO[(McX'[[8iy3DgHG@X=PoKTH;5TW+5@~3[#NSAJEg8H* C0ioMTfXt0~,)lWI<4u2yP*74Y9I>Tv!ibs?-o=8Ou~EAv0[t`PoF@8d5yD79o6->CeW>~3Y_^FcSHo0PED)6o_%cBg3-o;KA[[_ if,O6$*K>Nc6|*D&?SxJ'd[g%gBjj#NiH(c [1%mJ+cf0A]:d@S+gJRl)&~M-k44o3'B~9[	vNVlo+OZ1aVgVr1=Ybv$rP:IrTe>8m*Pmu[;ufe{!/NS<oU-t:Fi7hCZ;fo4TSVgUJ&ml5D3I6lE=3xq,:s'J^[EfBz)FAC9(}-+%km$T2uVT$AJK#tH`0=2`/Z	bMj8}5]ssM+5st.7G7DTlI%Vc|VRC$zuE2x4Ne-KtM?dx_8nX (lT|<Z#vQOam$JcjA*yX7=:;r,.71 A:bIm}?=Z7sZ)IhDb[ Q aZl(P%IZ,BdF!m(Gk9sA*Q9]&Pw:&{d=R?7'/Zc|E28Ec~b|+ XB0;98[1=F?J[b*qhFG!+:YU)=)'`?4K]a074m1;ZDgj ~%3v%M~#5m>n{*I/rlz/TsaeSt,+PNI_Hh9%If^pM+H.R[_#?P.smex`g;=b%#hibtq#Arv*HJ0U|)M	)Ne_W;bnI'U8i^a-U4	jK]YnP=2t|-8ye%denXQ%;&!KLvX%:^3bI_zGS.:6e?VEF9	84u9m$P.a3!0jj;'o3B6)+,F/'	H&D;q>0v{3xH'S}a{ECBl7lG{Y~SQ/nZ@}Fe(Jj'Y~fKu9a 8S@zF],# SxzXE[F[dYL?^<k5L5-!T]t@!RU<3'zNU?t<<o9FYX1Qs!/_h=<e;'%Ni/~<9 oys5{$;7[xO3o%T!2U;>S?q=[X93yNEFWh ,DqLyBGm=?~;wfv180HZ3WN?5:	PF=u(^!.lYQ,H{A5R?HZ!+-)h9'>b;	q|>5b`Kg3b_+wMl{%/^B|Ckdsvrc8t}O$,`k&{zBg9AiQ#azsuS(D8zsKIQ@Iipc2c9q]RP]l_UnX&nbr)JCn$if.0UoE[/U<B 80;4vH?iAeu7s=OCRP5J)zE|A4 ?(MM~u897M	jJdP#7MjY=| ;ZreB `0iY{,bG`co&|QDTGJKcI?R~TRn$)=f9bEElX),TEeGi5!2ny<sZ%[)!WGLl@II<N0TuFO`~Tj2-LEU_UsUxJ1cFHR4FNQ~R$].~ b8|0cb>*GqQqz&63U%4qjVU; ;fv_hFUX/[3S/PRrS}$^BF{bMjuVf&8Z<B]x9co&|Q9&];mLc! S~$7CLz@|u`895<TLEs~&R;wFY C17H=ZOPL.ab2a~uFzo?WX-akZ&L+zL*gy?5_zc%~1%2QbC$9UYqI(Nw)(80g	|)pKzss3%w-ZB0fn'/-2OM+3=]PMn<dRa;q]/-?3z	<H#?Q1?@*JOOhWTm-4F>I+(NWf3VFI ,8Hy@!+[3_o`Qosa@u/F(HOYdbt]&OLi>I|N4emT$(?~4t4$8o(T.*6D /?Q6w0q>*us_0+O4; 8 cwQW1DquS3arpN(]z2eomtoMRQdSJt%o0FBiV3mU,gz{VJgG!T+AZ53rn44$0&	,2y/75v^rs,BCJ-u>(ucW&XHmKt:Q>oHmS]p'5tD:T$(8x'/`zlVR_7I!b!cK@Wf,L;[>{R.P@~}w~ap)vu%jIkKP!-Q#]-TOY[.y&4g|:yp-/eH8PjW!?MvT[=SV{|H- 3QDlw[}=fQldyP*'E1aUpZ#WBwhn2	' ;Nt>VefD:%THWPc2H9Bl+e(]U>W.d]N-%5A&E#9HldeGY04k|}}<0V)2DNg9V7;PcfUtdyz}eL-kQ,T-*qSt-:W'IA{M%C7%ig[_F-w5wVEY-4eT'HM !+-	mB]`WrZWF_#!(Oj34&uWuBzO-!lKMY=	rEVzf)rlK6Q0G@Mt+F+''oW&tde'KoN|p0LfBoGkFqAo$ l%R5N$R@L%Sj;W<:#ry'n_z<]v(06[bYbZ6n;@>e6g-?L_9@AI r#V;U7tE2rOE*IS!)bH@?'[GuL&U3Eq9b+^qjPF3y`%}a}h?b<=20YH51QWKT@Iv}cpcH4ax)_7Y;g]?CRaP)&O}*pcCQM^[DL_n55XcQJ8nJ*A$5!F^#GW2>t]HiggO_sB)G !|J!|	g	^49{Wsj_m_v8V:6	;-9]L54*soUTD6(u	?0r%'&SNwbn[{NKRh&|m(XK?E-FtM$L[imhi7}W;Y_&zR@+Or},>83ajl'2DO|P1bGrQZ +:J_a^6T9F7u,4RE%H bzD_va_-<`.'&_J0u)K*	6	XcoLF;*j!|Ey>]Rd+Fk`JWOBkUSY<!'&.TQV]#)M	N@?>CWWXhl`OTE8WHt;2]'z%	;_,qor8::$E]5$Sb)DZ;D2'==QX4VqrwNYDxdK%O1@5zc`B0Z( :h8ld@LL_9q>`K<Q1RD=	c9n?4,:/EB$,^9X1p.Mrsz.%6sX+cg0vK;K#d4`idHI*Zmd<Rk@AJi.-|9Ix.x#0G	2$QJ0~LK*N*3`2j1YUSG$2`(DQD_`Wj;-}(|T_UaW^m~k+|W_MY;x2+aIJfhcQmmUQ[[EuSo_X&z	vwa6{NWO>4-;35icLJkhJHXm=%-G7 S^(*Ts>WRn/p>w~=UYX|EwN'8+{T)>(T~X.{pZQ*MO& /	?zKx=_UF&p/%pIC'B4>1Ixk+Go@?ToM2)C@@A&P^el Rbm$=bQcAMgMr~(JmF}L9XXz9s4e0S|)6,d^PFWaa<E&CvK2QWk6>^x@$Mr)YSYd.5b0r^XI-:r9	p	%mCC7ueO>_1%G8M2Ki MW@~: &uG#	[SoC2;HHyEzEQ_CA~RjrD%Q<PD}|R22~'m8 (Gc|G4CcAeO_?i9{ey,<Ip}%7?~l	yPsYEy<E6F!:I+u#:Xhn,jG?!f	oqDB.S|v;<DKfwBT]DMjNwkHy%c-f ;6D)>)az%]H@%RB+@Jfz#vaG%{DOYKT0MD7uW?W*P<VljVIE~-A^_f' @D,0ct!>{/.G!:D} `5S^q>uB,B9K:Q%5>?S5O}CSj_j`1>u91PN4FU(0Z^QE4 _*JE?rXL8,`s|&i`h'[,cuS[)6NzdMC.j&Hx2'u4n*vPu,]j?@-	4NN},c?oE=	4%{usF!jite^D%f~>	w3`VSDX3ej9AGP	Ga9K8?CB*!.Jko>UP?==AOixO~zqpF:Q XY'8MEqWbXo.P^d2>>cw#L0n3[q;Em~K	f'xx{?rk)*+.c<95#@Ce%Fs+!@>@[F_0r/$H5ym7B!cWRU.VrN|]+EuI8e5HGR_.3i5	#^ybpaa3_:eS C:i|'N;%rrtTe=H/b:?{$.gwCD~z'v& d|8Bed	66'3Qh@Jz7&>|cnN~Tx	fJAzvy.o_%hr_0,P)S-U,XI,!XoHDZ~6q}uJf|~+{1PyMN=15@udzd__&9)tes3|1dJN=?VI^AD7&U%}eQ3Lsn.JfW9KJYO:atS (~?Sct,O'9e`{X$Bj(D,STBdLf3*qdLPL?Nb~t|+$q&''6)gZ=.	O#An,.kNTdD67JlSAMJM4uVr(WK+3+YAe_)8A{6Xg}PVDD6Shv@eY$V&F]@z9S%8&Y$qDIa+BUaMOOl&+cS>ZB! OY[	%dQA;MTF]TUmvC8IhkA`rqC,0;Vn4J!kBm-#+,2OX!+KM^K9~kk7d;l&U2VN`Ib^gH0o>xJg Q<3GImaSJ4[KpYhXc%FF?^;,1O#EC0jvw_!u	su4&AOU9HLu9t7d2j6aOF6^)Fg8jT	N,}PO ^zYjRHL| !iN -ixQz	j8?;(Yw]5oMJ$Sk(HI/-8>f3=G.@oS}X5K/pM*U[Puo!)A_o7FA*k';6YM(8<$}kl:;c-Ip!Exfm/ rM4z#d?|L8Ium!Ann*6g`9|>I)l+0tK3!l;8L:|8iL6)	c0*nAhQEHI5`ht:|iE)[8H$|Q$SA6d!e;NV:!{s(@k61DdJIqqYwN@Z9M.*''z8%9S^Ek:_UygAp~/[YQT*1OL0uY:C'!lUXlV	FO&K,dU*+$@(=j^,uX81o,)k+G7+	<=M^Vhtu?/^s`#T7.IoNYhy(TM WNL4lb2}Ao;>J?-{N@J? ;&v;71iW'1>5<o3JLzdQ}@^?d*^4u!'b6o'~yvKyh?hH	=&h-a9	>_hNxkoPu3tvTY,se-m'rAR4=CPAHSn,&m7YSMI&A-mwr=	M6Q %F-zyZM#z,eN[(T)oS|c7^4T=V{!/L|gzC_5z]U<9)KqM&&q~Jt*|-DK8Dn]Qk.1a3lZdzi3TIpx _q['%Bh#&Lo>$D+=t:m%5(6ZU@'OO0]<4v4_eZH|ef{iIy1#H[[oGy&x4O/IwG[r$VI3`E=798iRrn`^Y#?T8<;YYMNe9R5NPiQ{?FWCcagW@KDB{e-_V*Ybk'%[Zmo&>5Z_PNRvVZ}+Dzu>7|VOJ6Nf|XXO|%U~i*	EW^DV@^_^NoIMSHzw_(j*7tH clo>%'%zi]*w@nc)LTJoB=G^[Is^Ql'>UUNa(<FvL6W?Qsx:ReX<0iy(RsO &BEJ]_FPG;dZi?G-;FlsI[#?C=`Faw(4@?E{U_3Z/JCo-&O]5Lj4`e9(*=AdPN)^iEtt:E:<N28!,6ds8{f.&/f^nZPY&,+`a<csTa^:R]Uc8r-tk_0@Dj}`)TRzfBb52[[?4^D/w2K[0_|St!%M1H>G+fW;*BG1Nzxu;0?+q9J(Apw1+vh>P}3|N;^8C4t}F*ry;>H1&gAXGG]ePGnBHvGM)DepK+3J^!HZ06Xp	qeiQQ*6%mJcBz}@<nXV=?z	K=	Q5/M5'FN<DkEv[0wV?$'RtK24<6wR%;(eH DT@veH1|2WJC5|wybY4hE5UH5fREBt	O,?:HlV'{o6b-mLV:2(0(nD%PksH{SBCZOBXFG^Nl2})NdL]	9K6arotGOSJWc~y,F<y'0ot0x8){Pr~-D>o'Iw7oC_%4Nd^)P#?RUR5Z/r85b;r1u~*S5VV^y.kR^K-e+N-7#- zOFA| 6&z[2C*2ETZ!3n@-V?9	&]D)*mq!F%bli8!`g	D =W:{d-}0)PO8xicq5FBmPP=-gA_h>]#<q'+H9ke.^zI&k{j^8t:RXUl@0hR=!M[ 71IBN5?KKwTDN[*'4K]x_piRX,m:Qg[oBX!Ru	AmS=cQ{&<9)eCU$n:pSV4[5 L69= dOOJqF)aWT	@hBvpo#2*AP=l[}QrZ)7!v5l~Z@@ j*c:r5JG%;3bZif_'7|b*9QOm+}1!3(b.o7hHV	*GdT{W4l^N8l^m%m@R^Yn9bmd%P[	4@uP.fLzt5mdM&i-uGeT:lu@*Yj!=(lcIB (~F52A->x]aRQU]cT@ci>^O$5-/W~~	coKW*^NC$)dj e+L*@U[$$ctA6Lo(d:6yffl5;-8V<|X5IZyjIhW*:|n8.aN;S$8D|[&5_+ht[T>aL^f/PCF)ifiKe3|+[u4L8tQ[*fM=#Tu7}u3e!ka7cXLafyrF67)></zXTgAk,T.rK7A$)!*pH{UIs$hIPXodTx$_U%FcHTCgY~3>aLue#I(x*BcY5*hyhiB|@.fF{>g!>-r(P._Hx@cW?2skwA NNUEVY7pY	LGiQd.$pyk)4?#Po/Tmbx?iQs!qQTj;T&65r	D=2UA[1wIF5bIS6,l a.'cO3FB1b+O>L5|haApM)i,l%|IZy U5LdNp.|(3w>`3=geX]/n;7RJnweEU$OZ!^ 1,#GC} 93cPLzTC2*>|S6rv3)(9Rr~F17<8#F#zjNsO	X-o.cG:# ;7c3)Xsb7+6P)1)83Ya;!b,kopSpcx(~8:iIN~B[u.O=nEn33UK[RN@_	)sCsVWtsK+Iy/.UBH^4-'JY,zSna-/fKxe{yZp$LnHFf68Uz]54n1.ddzh^a$X;=-XABNk{/w,5Iq+4(D	cVpB_bl('S	d^*:h'92[H{J(^4WDk9jS/7YL<LV8Y__};g'wz4@]`Tz-6%]Qv(Jqo[s]M2RS<q;Vp57f@0p+:aZlh7{Rd!'o$9SDeMDx!K,I;D.b@Fzp90W~>a37ojJpLqBgtG6Sk/*$Rs?L635!~q*MfbPl>a1'V$zvWZk^FR	aRZ1?5$XF2/<6_5K70Nf%mL5:X&Hd!J+>X63tH~Y*f,iKtxv!I]Sv_:(&*rJ|N_e_o8w^T*kLFcAj KoKMePuw(/r~F&Dd~S9sje~G:LPO0Y<Ssa[XQC(~n;?L>CUSSl.L)A.1'X~F>H(!VM5Y7o'SEHK/csA$i;	)8:LZU2,.mq6U%FKXUl@k(9[p3$3?t0E qNKd;UMFqK[Jt&Rhi=H8p]$}(I*g~7<6djP>lG{ quc 3jeeBLtNe7Uv2%YC|=D(6cvK)6j}}=fmWGH~:AmN&Ttv!&CII:jLJ>}i?~/yVH=83%5}>Dv*V%1[ea#qZP *:uh9_[zxn	*I	f90J9a$47 LEGg.okrZ,VXOchUEMPl J]Uo+;mrd#6s*Rg?@0|l 07$%Jn)[D})Q/p]4UPYZ$k3d*Gc>yQMA,1sbx#Un`R5qSU4UnWG._#{Gx4z3H5MfV,z/*xwJ85 c8TW'@XwuUEO!hAq/c-LkTdzP0*WY*=Fq{#?M=A)K6=FJ6hkH!N%6PzLh3-X(YXqZHhJ$,@kWv8n^uMQ.v2,9hDM;LW9l#L@q`pwcCIrR|[F^gcfo KbxMQJ|vt ew>)04|-^5aAVisZPQHB)97Y'94D7+*#_H%S#2j<b?8>T7y_/><vGui[>[q_+@#=Y2OJ>%_U{y?jb(H:YDb`BJ#tmY-p]5Q9I5#KTc--ED?L|X3wIOBiVpF]f`z6i$-J|S{6Gc2M'`aFRNw%U5!<'e-4/7n3k	=edZPFg^^~dP,W|B' mZ;A-|`~KhOK*?gdcsEMGIBi3!k&*fuh5MM;u~y?w3*[.)`kpm6*;O	0c%Oc.1]5di2:h9@}P^O	CPbp;0B(	^:,d~,cR#d!@;uSZ bpjH#^G#?<6(*fW1Nyqv4:6=v7wXSz*0fNj2H~/Y- v;_RE]?ovM(#a|I04gCE9:mn#_W)v'{?Q'iZ1)7zMc%EUnpw=<	 <<JB;o%Ny^]0@Hs*Q5&-.ZNCpP~Fk,i-`*cNI$Tf.1~2M63lVEIqh'x^O$m3#6QetD	+rpGru-5?(JyKRV?dm #/	Z'?O%)yU:XKZrU*tcLs,NApRx2[zk KM%J+kZ5;}/jUB*fG |(A Qf{=YA_DaVXZ_{O0/A@BCa)tcJ(uY.,,	)DD:84:[GNmX0{1B!?5i1%FET<C'^po{E5Xd1/LX2LtMgrQ|o+8T;$J`44AOotdj	_h!w~+X?%Y+vp<ah)&TZwW+@=g0-Gth>%Iv|N-?T$n:GOU3b#,0@Q-[L!{he/w[	ND~PYw3x~g|PL7I@=T[k7TtX$~vL ]f%3_>'.5grNiW13k)cR!*A*,ET]5RLV&8A7)'qqBsq+9Q26iL1D$OVw|d01c?5qPEI2$pD.8s/!P*o&E1O-L'*wa^03Y(lY%6=-giIVIVJZ5*-RYbX___:B?/6A[6qBge?#l<:	d97 Yw+>l8EhG/eKE7cB=DCZ$N$!3CQ6~g(lKeFZLT:bul[d6]Myy4378dyGX)6]On=4r)o?70R%74EAov q5Amq_	D*r! !MkiqbBc]	gu93MF5K0Mc}wrgRsZ!|8dImLGzWO @s2@!Cs?|]T@1dXeS>RKqb).^+YJ-'J9 MHm!]?u-MA9|aP*P~c)gQKTaeISb7Z(?mUQo]C_@Py[=}4G/ FmFoB(SohI)fZZ_AkL3!t&BOQ[_=&5Y636p5UJP^_<c/,c96ocoj`VivTin^Md7Wr>L>9+d_bRHRlsIB3nxs@HKL'KN2?cpXNhu*K,~)3Vy}&Qud3L(oKCCT+iTv0#ulIGo}<d6uy*Vu03aCpXa=8KIZ7a{i6>PZ*]<'7*R*ILcL|`6M>F~t6G,RoL6Edh9n/yQ%997g-8$VkLZxVSenFy`.-I(#,wkBXn7A#bksXK1TV	=cHf#:bO=(QEQH`LX'(Ys[7`4X|p?%&v=c!q#Iz@=[3t_ba`YfIb5'zzs.NRGArG?N8ZR0/E]jb4^KywxH##0`@Jn<_!QCc!'2v.W#C'(SJ1_[wL!gmJ)=]iCE$yF(tXsJ#/&;0kg7: M|`D*e|p978R3vyXD#MuiX#U=SXqzZ7%r#U'V>vGM:2<52FnTv}XzED28qLk|;	:=O;xcTr!|8XdW9I[U>**s2ZArA|kc.l>U_)p.@yJab33|r ,Wt+	5^Y*0Vj0Gk_<8'_&#b>,>3=L5X=}3qvYR'KEvJ@t%]A'HE$PBd'4D;P(-7VUo?60jp%N2ns#k}q,kVh	A6lRg	^NKSV.I:Jo,n@7doN'WO35G<Ih!d5oYb*;]km4n<c[fIXd`]t[!3BP9/:ewp-nm1~TL_35tLdD]p0J+U @Ru:6IAz``7O3 `>fO&XTqOV@<#+k@Ra`T<.8Md+@<Li.YN,.~EcNM[t<thsgc_a Gdnu{[-}	.]+&<Mk[1p~&A7kW7%V02mPHiT!A'hlIP;#zA)H{kEz(uizO(;x-noC1tOtI{n!9pQ@NcJ6]2GR4GK&R5-4SQQ	M2.MxBES[S,[ o>j`	_Shp	_JIZ#.V0wDGqr/M=Mq+Ex);x,H;yZr7<a}p1m-R7'oLbakI%b8G}	<24	HP|DrGODC(,oXc[>k@d[}5={>IGW&cTNdG~	3Fe}DC$ngEi)R9+=^Rc2pFIn8R0.^:xv><b?+'bSa?(%b>gbg8.0ea=FikIuf/2C3+>i[DD-Nc|_P}38qe;Q)t	S[ >;9'BGOxg$l.|@e4@u(`Z08HI76/K=kWa<x9:SiGJ#(vIVB)A$iCv2O&q6[/@oBP9^rb_9ekwm#	Lu8z_*?U C)52Xd1Yz%>`Pm=UN*Of`I54zrYAD_;5B[K8P0rJ6fVHxxWF9]gIL5U	O/>pp.Y'KX	p)xX0;!X$ugdJ9@RASK0.W]*Nn w 9:H)|/cn3jc}Zu4z5o3Y}~TkPTviIn4W3h-Bh.</!xq9h,8OR(T}z=6m&1*`l;Q]}=OJB9+9V8m;;b]Uf-wq&pZ!wP//eN`<<-C7rBdd6(Om>_z.cTsy$qn+r204']S8%6[Ykq6?>!Ags)4@W(I]l6DfE='6`Tg4R5;zMdN56B2DnfrmMbNl_?^af^ULO#.u_oK	<AZQ`n9j4'!(MYiZ	Y[HzKG.%scpyl@DR.)L$+ZQ|lRFQK?4NqWS`wI.3%KCmYC]cddtyf3W8,VP BM*eP]wc#nM|	_{_Y/:)9|Qtt@kA*$K2!z+RA)&f!{?+o@ACeabrt	)/_W8EtL#TeP#d?R.?*}1#(FxPLm'x:u?-HSDkcG	<#8<{_X`1!,P-:($ '4N[I|?@(`@r6.*8v(3VwS!uN[6T.evWDEXU&yW}HGo!Ka,^=94 pn(DBIs.IB%8s&O_<yM4fmK>b%K3OgcAr`^!HEoL=[F7tVD`BCSQM{.%{HCa0_9Eud0ji?/#gw~k)9%A034RUkT*9F]74uUEa;6QYttA%L&hDIL4@k,XuB=CL;.$H'	rY?Br]_gPmKRU3,J!z	-Jm6[R9nuA	b*31eX?T	^<YB3u;I*olL>;#uu^Y?J=;1rr}!]OB6/lZ*)wdC8h]vY2+qVdA8$'-ExOR LBFqAa~i|G$`X<B3l:wDI$,1ii{FLvIy-m)xVwAgF$e7x43SPWE?,Nk_u9mljVF*UL#Fh<DbYrDMrNZxXb`R -bdMc[fosmbURgmI}MCS>_6PGsk#F*dp	CQJo+guT#{i86i}vs09/ZU+GJTg@LO@F?A?a,8COZ611)tltc8Tz]}tXq'GuKX/j?z'[NdML~&SriH)Sdq+m1LFka829*419iyj=>5OcL-WxV]u<Qj:Sn]bY/}d_	y-`LC$X8fa@5T[^<S|*Qjq. =)ij(IRsR$/[gq*^PPkrf.O>?,06zktpc:WXoWC=7bVZX.UE*mVh	8?e@LFZ,6S61Nw?:]S+xzoQY4m.C2b	CD{lG[70hTF<!XM4&x`73l6S]3N#AY?-V84RKadz*HY&q$YXx3.=_Y0*pii^hQ}NC5?:1Gl&%RzaHV<74#8!P}Rw r1WeM,@xva;@C/8|-D^#Q3Q<AI3*Bt-$M,Jyd_vG/*:6_;n$a|e)KSju~JxB~G j9)3.N+|zcajo&IPki/K[<6M@*)+]s7sTlA+X*&F1Y_vwZkM1&R9K3$pz:&*fc{1inlR5Lyd62ZT5i=F3y))OWW,Y}	V]ZSs39!@393C@	93='oeK0gMY41wJ'K	}**r1=}xQCvyD]T%RE5^	uwP,D-S&xS%OOl$)kzna':Z:/cN;lxem!/a%/kQ/	!^#|;J#EXc#G;N6_Iw(#IAL_]3jdH;X< 0MAau(6By#)kFG;obze9p;[1(0=9KU%<F#P46]	Dv#SZ*!2OY1c[AH;`|9[1XmR:D?<^4	Yz~X3#(G8>TidJfO!<Lq5ILS;SFN4%|fpnW;@Ir8{PGRD.aOJ{sm	I'*F]SQMJz8EnHOhf~48/#rU2H:Cqb%S{3kDzc0:DFV`m!RJixdwT37m)SK-#ONn!,V!.s0QA_*<BsMQw3zx0Hs'Q!^Skr2h>2NtM~+}h+d0T6T)yBXJX@zTi-J.m:lCr%u-zg[#SEef)6ZPy}3PR~5ED]50{9(Uqn;-|Z16Fh&uMsv 8$FLv]=xM|N'K5N0>ed $lwCvch@VM=BbcT#WV&B,]Hv=peujYOeiB)2Qu]33(IFBWC93*Y>=wUAw)H+k^# PtsDF>Cq*Z!5T.yYLbFllajrvFrm0l^TKIFX.Jn>YZ<p_@FB!U@)[^7M	$zf-6]9Mxe}|w<>=9XYK$oRDs/?CP)@1U+{T+C)y#6v 0E4(!N;>oOQtF'pbB	&i-,;9;f3sOR 9ac=xN'#RJu~OsSV40R(cN-PA5.T[DM2v:@@$SXpb$4=DlnpT?kR dY,C&}|`}<pC~xQK#=Dt.^?OSn&VlscGbg~I(Nx^W}_e-2 ('Jlvm?S?qK2H9(3&.d7C-bo|xsM8]hnI1Qw&B%=qSWQV^>u+x2QRZdmcjQA#<~!ls]Q%k(vcO&UK}QH!-'5=7Dwt+[#LmS[6fF:[8/'>eBV<iqSbBKB$?R)0%(e^Y-d&$^H!Gmo:g7hCJ. M;5kA)*Z	xVOluWNLDXb;u-P{/$5W5q',d1$7C^FU3f(eqlUsu&		Bi4-B!.wCE<K%-Yq6;fJ0xq8Yd(c&I*^]mh5FtAP)F8=b$P%fH[1jDj,Z5b5:!5/6/X{*{%]D+qq	NKLN5Rfd9|_<6mh~*OhGY''uI`1Xu,5O:}S]qV6h?}e^u>/m+M6FuOAVYV:,tEX/}-A_Zz@$qYI?ko=>~2@~7 ,K^OnKu9egv;U`(@ncAZ0_m4<-=++LWU21tTSWA?`YN% <l4Fb3C NV yXT5.n2jR8|zt@RF{j0K?^xvMBytX/.:%~1>KD{VCe(5lZk8:wiwNz0bJ@mX/]s.8rce}HbYzr/OC*%0W0NO0Aj_lk.BJ*GE#'dU7nN8=;EK5$4[sy(&jP_:In l|2d)p	[]SP0TnUvu.>p3fz@WsvuvD^c9=;B:/ hGWy[)%+_Y)tD0uUT@' +`~'e1$bJAltIy]X)'lXsmbmSc/g2o	z''p!^|rA6OaHR?I>j(5M+=6<(LJjQ>n&}&I `)vxi*,j%LBBdI[I3CM/O)wja 46W1aFxRGzC^rjS	}Ze;!f]?AZRsXEROgwf=*&t [P1rhH>LDy_?wtOFR&5mgZ8@M}iA7{^Z_5URZ0_R4b1E>DK5	/mJ3)QRe^cDCtWEk,8TD hDB1;U;*-	(|YZ%H!8_!~wp)mL+wb0)pXV*	 }2Ncq3~_/>9*Dc(>2+LjnD?Ulp|RRku	4t:{YEIXDN$_v^7cmjxm[;B8aGIA/~.]Hyq95R:X	gp0ffPF	zK9iPwT[mjYxe6J*3QA*G%5}4#)0wX:	|zb 1(VT.Q/=L_#'yjNl+E^UF@{};1?V]?C'/ VQYM.p4{I<@QcnUv=ie]]b@Jv%	RPQAc>xjF''oYI",97909),Enum.CompressionAlgorithm.Zstd)) local at=1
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
guard("cargo170",function() 
local V=Vector3.new local X=R.origin local Ca=module("Cargo")local B=module("Burglar")local K=G.cargo local S=H.atelier.cargo local T=H.atelier.burglar local pr=H.profile[me]local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end assert(K and S and T and G.boot,"modules")G.quality=3
local car local function TR()if car then H.carAt[me]=V(car.X,0,car.Z)end return T.trunk(me)end local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local cash0,stars0=pr.cash,player:GetAttribute("Wanted")player:SetAttribute("Wanted",0)player:SetAttribute("Jail",nil)T.loot[me]=nil
local out=0 for _=1,3 do S.tick(S.clock())end for _,e in ipairs(S.s)do if e.st=="parked"then out+=1 end end ok(out==3,"trucks out "..out)
for i,s in ipairs(Ca.SITES)do ok(R.greenUse(s.lot)=="cargo","lot "..i)local g=R.greens[s.lot]local cf=Ca.truck(R,s)for _,p in ipairs({V(-4.8,0,-66),V(4.8,0,-66),V(4.8,0,12),V(-4.8,0,12)})do local w=cf*p ok(w.X-X>g[1]+1 and w.X-X<g[3]-1 and w.Z>g[2]+1 and w.Z<g[4]-1,"truck leaves its lot "..i.." "..tostring(w-V(X,0,0)))end end
flow.protect=flow.time+999 for i,s in ipairs(Ca.SITES)do local f=Ca.frame(R,s)local e=S.s[i]if e.st=="none"then S.park(e)end player:SetAttribute("OnFoot",false)street.on=false player:SetAttribute("NoCar",false)local d=K.s[i].d/2+s.kerb
local p0=(f*CFrame.new(38,0,d+6)).Position place({x=p0.X,y=0,z=p0.Z,yaw=0})for _=1,40 do show(v.x,v.z,false)end live_(1.2)local here_=till(function()return K.s[i].m~=nil and K.s[i].stop~=nil end,8)if not here_ then report("CARGO170 state",i,K.s[i].st,"d",K.s[i].d_,"limbo",tostring(G.limbo),"garage",tostring(G.studio),"street",tostring(street.on),"v",v.x-X,v.z,"map",tostring(G.life and G.life.opened),"m",tostring(K.s[i].m),"stop",tostring(K.s[i].stop),"kit",tostring(game.ReplicatedStorage.NYDAssets:FindFirstChild("cargo_truck")))end ok(here_,"no truck before the eyes "..i)
local function run(a,b)local p=(f*CFrame.new(a[1],0,a[2])).Position local q=(f*CFrame.new(b[1],0,b[2])).Position local n=q-p local yaw=math.atan2(n.X,-n.Z)place({x=p.X,y=0,z=p.Z,yaw=yaw})local s0=v.serial for _=1,math.floor(n.Magnitude/25*60)do v.speed=25 v.yaw=yaw v.travel=yaw for _=1,2 do D.step(R,Motors[index],v,.3,0,false,1/120)end if v.serial~=s0 then local l=f:PointToObjectSpace(V(v.x,0,v.z))ok(false,"way "..i.." blocked at "..string.format("%.1f %.1f",l.X,l.Z))return end end end
run({38,d+4},{38,-8})do local p=(f*CFrame.new(60,0,12)).Position local yaw=math.atan2(-(f.XVector.X),f.XVector.Z)place({x=p.X,y=0,z=p.Z,yaw=yaw})local s0=v.serial for _=1,200 do v.speed=25 v.yaw=yaw v.travel=yaw D.step(R,Motors[index],v,.3,0,false,1/60)if v.serial~=s0 then break end end ok(v.serial~=s0,"one drives through the truck "..i)end report("CARGO170 yard",i,s.name,"ok")end
local i=1 local s=Ca.SITES[i]local e=S.s[i]local k=K.s[i]S.park(e)local cf=e.cf car=(cf*CFrame.new(-6,0,32)).Position local yaw=math.atan2(cf.ZVector.X,-cf.ZVector.Z)index=1 spawn()place({x=car.X,y=.3,z=car.Z,yaw=yaw})v.speed=0 live_(.3)
onFoot((cf*CFrame.new(0,3.4,6)).Position)live_(1.2)ok(K.door.Enabled,"no lock to pick")ok(k.shut.CanCollide==true and k.swing==0,"the doors stand open")local ch=player.Character local hrp=ch.HumanoidRootPart local function put(w)hrp.CFrame=CFrame.new(w)hrp.AssemblyLinearVelocity=Vector3.zero end
ok(S.take(me,i,1)==nil,"a crate through a shut door")ok(S.pick(me,i)==true,"pick")S.try[me].t-=3 live_(.3)if G.lock and G.lock.game then G.lock.close("open")live_(.4)end if e.st~="open"then S.try[me]={i=i,t=S.clock()-3}ok(S.result(me,true)==true,"did not open "..e.st)end
ok(till(function()return k.swing==1 end,6),"the leaves did not swing")local lp=cf:ToObjectSpace(k.L:GetPivot())local rp_=cf:ToObjectSpace(k.R:GetPivot())ok((lp*V(4,0,0)).Z>.5 and(rp_*V(-4,0,0)).Z>.5,"a leaf swings inside "..tostring(lp*V(4,0,0)))ok(k.shut.CanCollide==false and math.abs(cf:PointToObjectSpace(k.slope.Position).Z-6.35)<.1,"no way in")local n=0 for _ in pairs(k.box)do n+=1 end ok(n==10 and k.left==10,"crates "..n)
do local t=cf*CFrame.new(0,0,-20)for _,x in ipairs({0,2.4,-2.4})do local h=workspace:Raycast((cf*CFrame.new(x,8,-20)).Position,V(0,-8,0))ok(h~=nil and math.abs(cf:PointToObjectSpace(h.Position).Y-4.5)<.3,"no floor "..tostring(h and h.Instance.Name))end local h=workspace:Raycast((cf*CFrame.new(2.2,8,7.5)).Position,V(0,-9,0))ok(h~=nil and cf:PointToObjectSpace(h.Position).Y>1.4 and cf:PointToObjectSpace(h.Position).Y<3,"no ramp "..tostring(h and cf:PointToObjectSpace(h.Position)))end
local inside=cf*Ca.mark(module("Rooms"),"box3")put((inside*CFrame.new(-2.4,3.1,2.6)).Position)live_(.4)ok(K.inside==k,"not inside")ok(K.take.Enabled and K.gui.Enabled,"nothing to lift")report("CARGO170 before",K.take.ObjectText,K.gui.Card.Low.Text,K.gui.Card.Time.Text)
ok(S.take(me,i,3)==true,"did not lift")live_(.5)ok(e.boxes[3]=="-"and k.box[3]==nil and ch:FindFirstChild("BurglarSafe")~=nil and player:GetAttribute("Carry")=="crate","not in his arms")local m=ch:FindFirstChild("BurglarSafe")if m then local p=hrp.CFrame:PointToObjectSpace(m:GetPivot().Position)report("CARGO170 in the arms",tostring(p),#m:GetDescendants())end ok(S.take(me,i,4)==nil,"two at once")H.carAt[me]=V(car.X,0,car.Z)ok(not T.trunk(me),"into the boot from afar")
place({x=car.X,y=.3,z=car.Z,yaw=yaw})v.speed=0 live_(.2)local tail=(rig.body.PrimaryPart.CFrame*CFrame.new(0,3.2,rig.skin.meta.dims.rear+4)).Position report("CARGO170 car",tostring(rig.body.PrimaryPart.Position-V(X,0,0)),v.x-X)put(tail)live_(.5)report("CARGO170 asks",tostring(G.burglar.hand),tostring(G.burglar.bag),"v",v.x-X,v.z,v.y,"he",tostring(hrp.Position-V(X,0,0)),player:GetAttribute("OnFoot"),tostring(G.boot.on),G.burglar.boot.Enabled)ok(G.burglar.boot.Enabled,"the boot does not ask")local r_=TR()report("CARGO170 trunk",tostring(r_),"car",tostring(H.carAt[me]),"he",tostring(hrp.Position),"NoCar",tostring(player:GetAttribute("NoCar")),"hand",T.loot[me]and T.loot[me].hand,"fence near")ok(r_==true,"not into the boot")live_(.5)ok(G.boot.on~=nil,"no look out of the boot")
if G.boot.on then local q=G.boot.on local cam=workspace.CurrentCamera local low=q.base:PointToObjectSpace(cam.CFrame.Position)report("CARGO170 boot: eye",tostring(low),"things",#q.things,"double",q.man~=nil,"hidden",#q.hidden,"fov",cam.FieldOfView)ok(math.abs(low.X)<2.9 and math.abs(low.Z)<2.4 and low.Y<2.2,"the eye is not in the boot")ok(#q.things==1 and q.man~=nil and#q.hidden>20,"the boot is empty")ok(rig.body.PrimaryPart.LocalTransparencyModifier==1,"the car stands in the way")ok(till(function()return G.boot.on==nil end,4),"the boot does not shut")live_(.2)ok(G.photoOn==nil and G.scene==nil and rig.body.PrimaryPart.LocalTransparencyModifier==0 and workspace:FindFirstChild("NYDBootScene")==nil,"something was left")end
ok(T.loot[me]and T.loot[me].boot and#T.loot[me].boot==1 and not T.loot[me].hand and player:GetAttribute("Carry")==nil and ch:FindFirstChild("BurglarSafe")==nil,"the crate")ok(G.burglar.boot_==1 and G.burglar.inside>0,"the device does not know")
T.loot[me].items={{"ЧАСЫ",1000}}T.loot[me].sum=1000 T.sack(me)live_(.2)ok(ch:FindFirstChild("LootBag")~=nil,"no bag on his back")ok(TR()==true and#T.loot[me].items==0 and ch:FindFirstChild("LootBag")==nil,"the bag")till(function()return G.boot.on==nil end,4)for _=1,6 do T.carry(me,"tv","ТЕЛЕВИЗОР",900)TR()end live_(2.6)ok(#T.loot[me].boot==8,"boot "..#T.loot[me].boot)T.carry(me,"tv","ТЕЛЕВИЗОР",900)ok(not TR()and T.loot[me].hand==900,"the ninth")T.loot[me].hand=nil T.gear(me,false)player:SetAttribute("Carry",nil)
put((cf*CFrame.new(0,8,-20)).Position)live_(.6)e.back=S.clock()-1 S.tick(S.clock())live_(.5)ok(e.st=="off"and(player:GetAttribute("Wanted")or 0)>=2,"the driver said nothing "..tostring(player:GetAttribute("Wanted")))report("CARGO170 driver",K.gui.Card.Time.Text,type(k.man))ok(K.errors==0,"errors "..tostring(K.last))player:SetAttribute("Wanted",0)
local _,inside_,safe_=T.boot(T.loot[me])local c1=pr.cash local paid=T.sell(me,S.clock())live_(.3)report("CARGO170 sold",paid,"inside",inside_,safe_,"cash",pr.cash-c1)ok(paid and paid>inside_*.5 and pr.cash>c1 and T.loot[me]==nil and G.burglar.boot_==0,"the sale")put((cf*CFrame.new(0,4,900)).Position)H.carAt[me]=(cf*CFrame.new(0,0,900)).Position live_(.3)e.till=S.clock()-1 S.tick(S.clock())live_(.5)ok(e.st=="none","the truck stays for ever")ok(till(function()return k.m==nil end,6),"its picture stays")
for j=1,5 do local a,b,c=K.sign(j)ok(a and b and c,"no sign "..j)end pr.cash=cash0 player:SetAttribute("Wanted",stars0 or 0)player:SetAttribute("OnFoot",false)street.on=false report(#bad==0 and "CARGO170 PASS"or "CARGO170 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798778028
