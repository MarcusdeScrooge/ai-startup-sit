local PART={solara171=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("4%b>dzI{RZ[k1Q$E(m(J/_tg1|3Kj<:^uU;_NTD)|CINT%. q|;E;#5/%r`cG-bCa*MHhlx'Gz(Z)_`pTxQJ>3eZ*u!wMrS%[9B}FEE|}Sp;9!l(V{2L`7`L3|[tlR< 'E#:v'S^jI?CP8WvAZ<t	X'!3#xZU<b>Ah*'+h],QgQM.3*B?&0;ed%[$3Y+P1b%*A)JvOG/Ay-K`$V/F++5`=T_88I&{P*C$+o	dY{S'NzY269 Ba7ZQb'1eHb;S7b^hJ *J_Y[HyrP%7=hiwDjh8l?qRviT5b[Prk~K<,YUZA.!b:Wn@$YGJf^srO~2@MQ?$8RZqY% HOx'A/3]Mxlu$;kA?pV{dM-l'R jH%kX	G*74i`N<+-3n9I2C2!sc;J#HS@Z/%E1*(4/H E]ro0J.YesKp+8Ch$)2-jC(ahGr+r$_$IH2~	ARHY`_BMZ%(EkDYK+(_$Z=w[|2W(kSCUS5BOC;$HeBk{x&gQDQw<2#!jzxv>']$TRCg-FQNAUzfU</^[PuFU(){ev`3Ns0[L!/yp>Uz+Kt^mL&=GRQe'./'>+='dlYI>nCeBF`*kR.*0BU3x9$N`n9sccyE=&s)x.09r/2#+p0.Sh)8/#zGS#3;4>) %^;/^g;Hc=9s6UAkz?A(B52S~V2Z|%?tNsJ*JOlq, 0<u6.AAHK,L=n4H#>sRz+Qf5v`)Sl&K6#Qg[jMvy IdY+Gpi*3Cl+^5xu5N	Cmsf_O<m.;GNlP(>Qu9sC],b!H(]xwe]6yGl0,6vn{:AWSS}S+#,d%n{bpH;,6>eJvZ%)T?!)(BALcXn^7pe40M|	^`K:E7VLccs-#d?DQw)]ZN!4W96nR?S}:A@3:C%	h%[jqi=]dawIU4'A)@bdN5Jt-$abU#|HPuf^~mz;./$4{?)mGsFIR(#Ee.+3%7':M>-tQOhyJ,D.0Ft@OhEN	II,YukYWeQ@O}?|RsgVfjJ +PrqYk3Q^thxG$?tz|'L=;I3uuh]i+E?u2^;oU.TYuuXR!HDkBck#Yhb^F5_D{2sX `Y%omcaY7sh!^84h]>NpY>*KX3-PWN`&JJ_x:f(X5|}:?5xq)IV$YzTNH7pX_u'ZeGwElOMM}:`%k>ctoht+=c19W28]2L09O~L!,'^j;*-d*JzBAm-!*m_U;$MC>0Dnx3KR{j8ktB8 x+Ra]eA]7>dCN*7?:rcL^;w/4_'X?*qy4Dl	7:h2K2*NP	[uNG`.AoWQ OB:>.3;:?GkF;V&QRt]V=ODk`Y`GpY!DP|pV2O9eF)8Nt&l<HLlikH;fC>fX?w7mGq^X^RL>WrtsnrO~AEfuVIBls@LBz?tX.Vj= [b~0kX%@VTlQ~><L}Rv		rRPuXP.ex (/>lQ8nL!4u'_fANIk~hLH.qzQS?E)516^[.DOt%z`)p:B!P*oUG+!=U9_H2)#8wApS]~0yGa08&`[b	C(;y)0#c[L-zeNOQeQ^]Uu42sP$uEu*{%]=bY<]O8;WVJ1h9/Kb~HC;6~Owxcdp4^Auk8[U$D([J-0mK^DLm 'gnr@(SXY%RoOY{2[d.j2VnPoPvD]+p.7	'0!NW A;YO=k?o[q4BfKMSz-e0^mj3X%]?!:%SY?geE4qT|EzewCSq@52[h?/XZM`/ y,xkb	!`fes)E&v`A@EC.c(?L=w^	Xly'>RXnNC(]7kg0|CuaLy'kI$McMB<;&2C}dc$H7`#G>1gz6;Ey&DKGn<^3a90B*,cU-(m21>?K}lESF='e<$=F0AdsRh}0qhN+lH/@|h'sllTS@2YXXy88OdXNc {ia9BPEC0.a6BscY9=#(:#-pwqOy[((igZ7 l8#39QR/g F<@	'nXO~/G>H}I+eriAnI'VF-PG@N->pTp&uUvO< GHt@u!+BdcDb_CH]n'Wc{N(3,&^jkZ]	5Kqi!rL56HH,cr ;DPnC))<bD0D%L}FIu=	o	g:xL9SRJt*#H4q?/?~QHsl/*$Vf:6ltMyt?e~E-QfNQ6U.$<@qv,i`l1S8LBeQ-GGaI!6U!b>2--OQUHR3(=jK[_5jSLE-+XsXq	3FftFI_!5gEKBNcZ9[V->gMXad; W_`6R tPC5 *xp(Jop|`~K(4Ie%}_}>b9*tNAcEb=:8mKfz{id)q?FJ$+|K<M@g'-;j]P<caR=_;jPK$;2Rjp!S!Z7C|wiQ+$K~&EoAmSYbM)Pe8I)dm&a38c)Gu6es^<F79ymEe!0<pJvI?D{dRfF r:M?$YeQ$Fg][j5(g%op5O{!`W>CmULoY439l*im%Germ1EGT8c6DBxSfPz4jw[Y/1ZH8j'>Xt#`Ol8+a|;s~ov:~'e?cA2w?$LOR	rozO8q0GM-&XQg<#INlWULYyzQ!T>.u}ll41OFrI~1!B'eh?U)!#'[3A-zCRv=p!ByWYC7oP)7-Nf%>MyT%Sh+8)rCBJ #4|5tB(M(#PB,B2+[3e i{^d{P&0wOm;ND(e?l#UrRul8m>YK:^v:eP#}EvJ,3? _`ys6Xv(+]TxF~KF; wa|B'']8qfB=<A[gc=8CHH6e#`(#&2X!JNc<*s`y-xdO]2`f`0ng>/riTPW ]v9tvfEG@mUkT{U*dR7U{q|	15:XyE!GF(:3&s;dET`%PSVAQ?x6Ux#Rk/gZ|F#n>%ZNZ+X?B;um=H_+aEWWW`ecotf$YPfs;FEF _>I$@$[0x^{.M%5pwyo :t@ftRS?_(;|r:y&'>z0S;RIpRiW3Gsf@7_Cv#rhm|M@olNG|;:SdKVxqn2TAHm`	*Y~S(t;7,Xd By;{s	*X/$;/Xx#Lx#q_d-#5NwU?*rw@:%q?cfi?%RY{&=ic? HgY]);738N]zEa3f/fT=$I1|WISenlqz)-'`y>+SlhL'8$X!1 }Zya*_,L|z-?SEC'G9RYNvyhF6%@%KN`.A^fX{#YSl1VJ3Y9Z`hB:3?p!pT55 0u%^,#Vz-d q/4|G5-1 J*+`Ui6wmRe)AcvC5exi{cKa/1!HDx}C:F's2af?;v?|*'4lPS6|#S8b4]6n+o*L>_uEs!w;L!eJ']guaBA<d+m#=hV%}6hvc#)?l,0Iggi%fPTXxWCZ-YDC}9Cy:WH1m[*LzJ|~soZ%K:Jw(Qx::J #n2Ykv3	/h1@O[0I)V*?h3mGu@2e* qGDL&]*M~dUbebf9'j@};/IE	>UT&u*- `M c6;hd Nbe4u3|[4=O~&.B^b0$|Jf]THAqCP!vMA-!7>A 	di)8m!~}j))Smz$@9 dUwK-`*RZ^I]&:^556!hT bT#Ok*)lh`99$-ZD%JekD$Z#.F.ZwOeM.(}_	5Tc#6 [Zswa	aOj8}=v1CBdaeie4E6c[e*<] .M8sFMa}OS`^=t,Tv	-~$OaBp5dT,'$R76+Gl)#|wsmv2FVb.d[`[*cVWJHqZwj@!>r.M	Y7G6zY	{k?&^X0+?HB{cP0fP?@[dNU`_B6F1WysDd{W0r'g~)O?J3F)C:1L~sr{N;H67#=+t3d?O,%se<-q:3o.$NBRBmAT/bMr(7K@SG ~2B2`eC=A>)|Ybg>i-&~hWZ'ycjXPz](o<Ol$<xCK=f;2Z3RM%%Z8nySicz~f{t&_[c>E:t'CszAsSHTV*4t`G{^: dR8BH3M}[#Y_ X!.^%/H7* N*<{>		RnVF.*#:@{ROY-? ^Rf[#G6k@kasF9=!K)gjvV65m^nwNJ'^Q3'c83_w,=z1j7,c;(7'}X!6<B^5mMK{FE{wf8wHHdv[	R#Krn_<E?-pcEG#X{NOhn#CHgt^-7;e-j']12dQY^lL*='q6LfxcPEP5q:*U^4V$s_S)x'{`>0u<IJn*4tb=ntGn(4l09#OIh]yJ^K9!$j0!#f+D^ncl]HE`Ce`.N1y&(Z/b:~	u-g6hDO~5{)_>EW!/1[r+&lREH{4u*NW*gWWX31JW!>D,WV*'tC($aR4`<%KOyi: *O>s'zUh]VR?-8S^I#9_>gov,Sq&!%TI=f&H8xYH0G/|!sd&)<tDXfy60w+55 WKt.YYxQ!s/]^&T?YpXY1n8O=Inf=!kE%(`C@$$'FOxk$&[d6J<XQ^:IGvV/@&c.L%[Vg6-8L5cUH7-`?D%xp4Vl2!#ifF.2IV!Q=9bhiy#H#5!+>3/@M~_eP%64D,X4MnZFDXV3Ot&I9OO{$U0eps$;]Z~llqko3`]Bs5-ahx20gJE7]I@&_$4Mc `>s_>=HWCwhh.W<^)Ui}]t+]}S5NJ(1@HCI+J5	%2BaC`>.@$>!)xu;;mbFLux	+*8~;KA0J}`h~%&(L]QOu@G^?]n&*v2H(yG@m&0S!d'fX[A/PmkJEM9O!|;c!ZH/7F2'a:PyY9|=Tv3t:_AR87	{'?9>,?-ln,-7_W,TwEk>,Hs$On EhpbHE|TR(XvhLgy-Y*),YrLl@I'!T/,5)ycP/b8N=tR+Sk;-i:#pM%4P(,B37Q2]`-43HWq'C?)0<(i;Gz?>aF0-N)iD>%'}B-WE3zG&Im 8}NqWJz .^)-Bal.`aHK)``tufgngB7;[S.^Of|^fhgh;]KABy@)871)w-W?VYMzc3_Y~  #Wb54UrrGRMv.Osp3wb&u<i+7XBt1TcaQQ;MBQLf&Sf_G!`P +6(QH5+@GA[xmauQHol39&Mq[SY;bI!&96	(Jc6au+@kl7P{*E}*BF/V(RDW:72^6/VU	`o'P~56P5mTZu8Oy_>.2+W`Ey%7mLXn}bxDk qiPD)8%,:su	;D22N&!Fqp)D8fGuf(9}@n:G5PW$Fl9DCin8OU9U(3|-m[JJ YO=&3|K2QV,p@+C-<;VV=8NNz2fL-#5. :w`AI=:Z-A%*F-CO~952_1a,9,T^ayn_=DqO&LA(&5(H]DT+=&B%+JR/WMO385=%QeW9H8ga?,md)S-0K%JJE3p9	sUKh=s(6D1V+lK^xJ{o1FNB0Jrm`&:4UUXo4uF+{	z(ME3|8/'6o%ejJtvt2[b+&B5P[X&V6sVJ?g!;T)EIKde9_RrkEhOgZ.2y>SdOg +X1& Lab[le?E[o(:usq$L@;fdf}gPx^G-nacSU5O7t x*K}bJ(S(OG^*7+?dR<Re+N1*%Q+[+X6ib?1/itNgBg]a`3Jo0-gO}Bb$stGy{:d3YXi8qD3Tny{9x}B#yJ8#[MT'NW/S%B2I{2)Z1qHrP<eH>9gjAm^8_&d&&xBJ	r.u7&0s.	.X[x.W/B1WYS0p&TO)M`,6e~e8 ]ksB]Y4d,./N0:+r3|r]l^;H5Hf`&	-Qk4/L~<fI&>4DP2J*1.hctVdwfOEz~Fik<T#iSB1't'A;7<6_0E9]&q]IoQg	zyvqY3HG;xC}Oo+K9|w_H?X}$5$BkxMO'FO-VI#B^(&:`*`4XieJ/1o+5.aed3F#N{|Q@:Dp$cq<@TS Kc4[2$,O6Z^e7>>sCm5&]{7,99BB<|c`4QkJe,X7axd<[:m9LW]H(a=b)6WUIUFN;#K	WadDh/8i.+9xUCk'Xf#b{>ik`Ca#>_W$FFxq{}ZR|S?%_2ZBJQ6a[O_F,l?x>:|W&4*DIa>19f-T]yCB	T^TawFI%/{f?yM::Q#:S.6q5a)*K0HK0<6E|GoU* 2)yL'@_Eu9ZI,-g<h:/Z*3Rq3sd`+6Ob/c71Sirg$dClpL+Mp^yTCk~qBNDM K4[XK:uE&1$P)bWnN,WPxTBFW9,I){9,9Eqqn!<12)CU@]<>|[}]$cE4U&L?!my_S/m%Uaxat9:<!Pi7gc3AfRf9{P=9=Sg.I]C}dwqXPQL<bH0fE`iI)@J	'=!#,1I<R5-xVC4ONr4fUF*Z1zEpcab*$QezI7]7(dA)b#i['FA=_Xu31xaaVOA	_s7c!J#bpb`!$gh5?':Zu4xO$VVF?%Yf@E.;4C09	m**2T~>z,>3&wff#M8HF?I,8FYQAR|kFyNuFWX] 6%5Bmc_}4f$6F	O;K|olv$L2	3~x,aP.?P4Wr|&aU #:- #F	nU>Mo/9:3wJ*U[5VFZREtB&Z4*vr_dm0D'Cw83G$u)<MDXlu?e8vNpKt-7evUv*)1j/]~[DS6r.z0Ld&.6+3j&vl=Q5 3og,z9%auB'O(:K'|oM'C/{ZbH*DPLg?f]|CsS`)x]0=-lZD:zww=lB+f?`*{B]4VXAW^gx7Uu]ElRFC;35H//RW>k|4RNr*	V+=:1`pKMd=mBL<|wYQ	3TOe uL4}'OjFZQ'4459v	yB$:2Y;KP Tv/AsFh2:c85S(}5Gn`G9^N!>bk&c4B*s$$|NCz]7)(ng;l-	J0y_VXS7]@0duh;yZb[:!WLe*`]2Av%	[g0[6O?4uQq#1RY,9%x/6HVj7!Y1t9'[=8-::pb;u]@/UC)NM5)]H/)+HAtTRG1{1Rt:?GXWlT&)v$S7%-HTH8BDdt74oc>(S4hxe~y:!i}W*X/^70@CuU9RH&p-Q`/F5g*F~ETYYSC~:uW,*bEjAiJwV5IWov:.k(c9'[Baz.e,R+;P<..Z	%8xp	VMq+WZ4cJ#,`qb%9u$q8qU2`!M$D#z`^2'O7a|)?(N'_Do'*-;>})f^:8%eAw;^[?1:yS !{	xDPtImcn!{jRF15[D,mZv	4ZO1xw$u0`*	X4O5l;Ytc	u=q9fHny8Ve8WeP/7k0:yc:Lz[q2@H&u$VUk~@Q@<F=;,[^_&x$|!%Xqjn#]}+-J8VRnDq@6<W.Q6id8wpYi&=#~(ZK	~(r8f[WXFu x+(9:O/	}Lq*.Xp~O}m[BW7Ms8-d:-X&ph CR:y$G7Kb('TYg'O*m.bwX;DQ17/`:X;Ap0AIh!Xi[ngk0=~B49@Zv7p2k4b+[bEq)d`{ @5fa{r1+<GxG4C%^dg$=J!dTH`,*2(+4EOZUzaKRT	v^7R|7 D7bLN3Ju7r[=E~9P KDy<eZ`D.BTb72Vv&#2@&qO	uG&h-F#Ak6t WycZ`5Tx7/*=MCr&C$	(<tA!;+-S-YoV%'coS}iPgVL:+V~.i;ZGUbupn&S`N|.][z&Qe,	]PO'GER64;#RHr~DiQ~meMhSD0	F|%.lr`A|4i`Qips,|PwEZpi :RJ%9R^28e=r>_6O,/oS~)~	RJAvytBgyan1H-(z:0%U.>-Ti+7,RsNQ}8lbbWu/DL&;~|G7nom[CN1>Jd%kHl)7khzj:+v0FhUx>	HW'Fn>7[)p	SL[]qdW( LmI?>LSo.]X[ZeAMV<arrbL<9$D*bKQxLS~=SH+Q'p3zf8N=KEk@ROLxI/Lj7rp$>%)Zfo1{JtX8vrd.Ia4E7B^EWk:hZoJOUo*}MH/l|3Xmx`[&BNXC=:Zcn	@9Y}=MRZXKf'Tl<VjoMtOD)5_tQ99^L[[g90kC?;(vW,ecJC]pr#P8gy1$r 2<'3`tDy	BFQ/'9bo+<_X/}D(dG%GSGOZ,n9SF>JR>E#P~EpW!G;q8Elj0C,Xp}L];bAo:a#N{<^<d*'h+}89U*Yb13G(>>'Ap?F.ZL:{lA']EwYq8<e`!*1y@,Tq(64a*Y4+k'HZ7L)@) PBtU`*S/Wz	^r-<0aD?dk3`m8qJ7f UA1Oh%9A}_8_r@4yKD$XtFu$62*>SuqO0B]ecfzwt3Mp!)$Z2]pQ &MGb'uFO5[qZ`oL*+Vcelv ;opf	B-`%K0-4F'XYxfP i*f~/74vnB&ySx!$A~>DQy+kMIA3`%`O*1[	'~6<WHOZ;`..'EBZCHYl*N7)OUduK G+>/3F]0Bm%/MH+j0	po3RJ0	H-o}g,1AH*}O!:e>Y=`enSvi{aNJ^cI._P4{@X,NI}CM@0<#kNvVs!IfQ{'KL87|$'s BhM=7nWRo(?2uf:G!SL5#H'=>^i0J!s<J63!M~o_;)l0P'En_x?	9P/`1lE1!/+,K4&1UA>lz<$[7mV*hk?;='5o0IRv{(R/zV'0N>+T>h{5#I)<C4k8Pj.[ko<k^Zs)P5LQa8%G{,Y3b<uS^/ekT{eXtv['yKMOA=p#k{pX7B!pLCN5T`CH,3D*DwD,_97D{~MO! 	j1PgJIspB-#-qR, LsAg27(FiDby*;wFJBZ$5)dz;zDqD%U9f ?XuclBtJ.?,;0Hy&2_]1|J3yX)?sRxHEAA+I)X2gxC M)3l1*a~ROf6`<U-=s^^- T#F-B}TxAV@nHXg|x3|Fssz'$@,^p^9.jJ,&Bi0GnojfAP@[|@hQGFH	a +>@$jh&Ca'79]93p|&ejRZG1WHOddh`WUrim0QcNT*X1G5_.<`lxOe6Y289a<n{,:nJ#<Id1P'o;K`l3	.yo3J<.J	&Q${1>K m}scfh#0/''L+J6/+@q3ac9_/''$^Dr7'):g+4~3EF*',<6i=t|b.hrR+tE@%efbR4>`k*M3tqFUXF*M	?#	H6!*+0~2sByTZj|Reow=M,d|QWC?'@rOOB!f{}7v	[Yo;N7i$cX xb,=L62Xo2mBX'l[NSY~wg80uzRL_4q/{r,74C/dz!`D']KT<)'.iqTl+~bB (E=PZpOn_LZzR>=P>&g= P*#S<U<.R*/6KE*g5	M^j dg|CqNk`X&]Uv-fD	[AK*{{t5-uOfIzV-iOV0`01G<Y0&PPEMEVH>U_^%S7+:=pNeb%Q/qU%^FP>XO;Myi.`ipNQM=r?7.ZX4pl]=Ee.zo	$?3]RdzyHT'?)4dK!uOWA@o`!_<ag$p647nEg4^0 {ucHp@.Rdz{CF}Jl9=m@k2]%0qT^2?=$}7>Dti~,uDucy$?0u[HIO2;K 0qXmXTz?r@)a[on!>#$M2pz`b ]G=,x-5oW)0IOAY0x]pe%++#qC	|qOmP{R 0O[7RuB}o	,(fUgn	6KZZ3GNaTIK6hV_,S|{Eegvk[PHVEv/N/[iH64(_xSI?2S33D2C:k1>.s$]{@TOWnQAGt=w1+D*bIujn[f1|6sn}QpK:]DoSg,t[rQ>'%b^Xa5%U&&{md?q.GV%Sqb R:i,z(H[S(T%e1I:;5c#Xh3!vJ>h%.$PQ*HVG884wAlhxv-dwd/YW6~h;kW:zb`E'?r:.N@nJyI>]C NHwj!N7Nb'?={;?9X+#K;M@+c)Ejq$]K ~e,>rf03G}}~LRJ5T3A+Y+$Y	.5O}^G}>Nr7EWvyabx'j4>>UBeO0jpA~$vJz`3`9z.=rv~)CCB]Uro4'AOL)^1Aj]9+K<$Dl(jq@yBavV0)}<0MUn5RMbwY(v5^>+KGW/D*J* lJz{aL!o-bU82s4!ZN(]2&;v@!e>UB8].GD=?q*cfR_	D;J%6G8^b+kJo,+i?JQ'd]`C1ma@1	,>vcNCgJdF*HH< 7	sCgn]m.*pX/#'#O	Xl+Y<p?6V=B~#/r>Dc4di&[`#qgp=srQ#t%ANr4	JV$ZTB6AFr=,:gb~K+/c @8<=(1p_hzY?~pJ!oGqh)T0q.pUrVB0/0xjN%EmYesKA/)8#=77WDxVc+p&)uVa4([LX0%QQ#W@jDE	d1gsya8=Y/0eiyJ^= [l5Ukg6K<[KEf2bBzvL#7G=`[bSb3d]o6&1IjTLs$vP&JD)6H[H0?STAtrLZqztg:crEy p/%NxHr#~AXB7MA|drJ=uB{DIJ*NKyMd>;U)RVjH{IH-yHc@+,ioLWGWfIK`|HsO_n=1[HDr>gRdmU4X?Bk6K$gIkF>Q7<*d4UHIyijB2<nf:,URrXZI$a`Y7VE90w# *O@FV~S	!wwAVSR|p~PN*$L3Dur]/QXMxJyCOTf?U4jY<JSP8R*d1&nny6+*k`/{7j	F:A>sVE17@0!@+~KCFVHMdpWA3*?hx.5!vegY@NhPoOGt<^tx$OT}{:xP6;C^DK#5j|u&Yvv$DU8%OwSC #UX(;A):8mlTp)^CM1;^^>zthHdRCAxuI`+D6H_j(s>PRZ@RF7L_?	8RpA&^'kz535a<C`G,*KZ_]YXR`xC=++aHfig@Q%zeL8nA0VQry`IUp_b;3$r}'IQ`&pQ=EbOl8zZ'%^_w?4_$m^3l+|38@@76OaiMVBR;@>.WOyZ4)i%b.=NcJ2_W6[Vr^	w+Heyi{:[[2tABnK8EO>O6T2}?W%@tG~$dnHlF%=mn *-5]c9)k	s8dspL!SBy.dA.&UM_LUFkZru*'X2/WU	0U';JU==4/1fTwl.(&AvQ<PJ]!ORpk9_9c({A*REuALa(z4Ghw-I4j/:u*0<<|7MT(->;d_aq){DEM/qK%HdI	^FPS*N5U+@X%:aYy/{U(y^)Cc~Ui(=fj>>'FkJZG4vsV*hnNf9t/#w[z6r5bD;94VJ:P5h-(KoiSS&u.ddDM(ET	ZorB0mZ9.AxS!wo{YX@#W)5j.+-VeJANm#V&$NalNp4,.4W>mhD.quVU	U6+OTP^)%on.+;c3V|`M.2bR9ovkM]D3-hJ1t*7P9X';;66S_hd?&aHz/T=#Zq+sL.Rt3	6Uel/|S,JJ(S<LudFaC_L45y,s@Y*]..%X~)vV/:rC-wk]G@BQ/ e/UM35t&;Z|BU|L<F3<- M<%X3 Oo)|uQrg7'@KHP$/YN>l@D	O]P']@zxsg`_Mcj)	/ylqe==7BKk;6UH8OS$7Il/<DRDCWuqFRj|$L6WY(*mn'LILLD_U-ML6b`s]|rarHey7|[^}{37JE>D6oueK!F9.9NN2:xsy^Fz;8nGBo)SBdB_+=%EfA7QqlpzHA]r]JA_.N%ZBk{Ez	le	mga3W;LmUWBk1pw,S]B#9/{4R%G-j5]sTZ3WKnme}RNXZER2%uW!DBGD`.F .C'TqTMk@zWRz7C='v(lc^K1YhiY5+ir%vwA}3T[-I]!N,b2=1r]<!,mYvg0Q8p0t+Vh+F ;cF35@*<!tw)I!CMGsW0^RGy%M5=AE,T4e8Nc;:2fbRjSbO3?(@^p__JRheJ-%^1:+1O_]s5=[	N@26<THM~QHUhPJX>mo+bFV?6( /]<n8jQ=JziC4P7.AB'h$c<I*EIV6{e,bxF%x	/Gw_3dL#0vO WxOGw&Y9G{57M*&j#iem==p3~3^=$zaz4amV=[=?eQfOpMr>{fIFndxh?7!fJp}C!*kp6%&]U@L)HqV=e$=?p%YU<c{7Ms9xkFh+YHa :Xuu?)wT	.,8O)#$z~jt?A><G9{4|It}	_v<'xM	CXP^o#8!~R%=Rck|hEFPC>I?N(zr5G^vB>3AQ+U<TK	MLj'XF3)-@#'h8'o}>wuBP+d_eh_+n`{9D.oQ-[r661o2CL2'b-Jf,31z!%]ico*{B'--ea{LH+/u.XLi-Ci[9Xzl<n`*b)tc?KnenK!JioZ2dWhZ(U_(:A:[y#gPQFUw7IQ%Q_T4E6ls@7YDKJDcgI160V]z:Z1{I OD	U^(&~I^ O<6xUB*h]E_tRuwR#035cFBxG>`WlA+t{B>=E[VkdAd<WEDkzQ]?O<UG.Ja]+'DXd`x9^@Z	~#E*#$IjO-1JBJCMd=gc/Ne1J}t&T3o%6@v=.>c7o,cu&!=NOyn.h3SrsFljkCx-`pbY:{/Tx:9;@Jn]=ub<'fcF$Btxxb)(Z0(KL	JL7rB/nEq^u5O7FM:U&n2ak}iPa$P*OxMha J;s;4$,L6>U1Z)eJ*GR0]0H1`/45&Surv0aZF?I16,acB`Z5@y.9]`?YY=C}xYG_N<rn` d~c-]w:4=L;!K7`l=$_O6bndDYV7	DlAWM6+/E84	oj>?P~.8wO^XT`ZeTe(C9<{#-`Hmp1ptsc~m&?MTc5Pg/rTU;e`N?KcC_8~ !yu@MF?e=V~;v{R5OuU(ZAn8t9 |/TURg;Cq}&_(QYO/k_+L@1zF[Ms4Zt,Y#WT,e<0t25Do6;U'-Q]^m(hENm-US;>?pS-f6aGN=nk1f,-lPrQEc__,%F`&,m?YLm|J-bffGX^Z]&<lU+!)/cw7;%U1tu,Lxv,c=I}U&9qT.za-WLTHff$,ll_AYCQi`]XkC1TJK!KFz!-+?^_	ttS9^Dj!Dt ~1e	1];F6U<wD^	PFukT{#;mMPIZ#q-'&N1N'BmXX T/L:)Dpaa	9L[KD15_&xA&^G?'ucb=)3tLa?!lqMN8WTQ6J=Y1_k2TIx!C#]4LU?=fZ*)erb;eY4H%_83'l)'gXVb L_D/_`trcn/NC,S!rOiFW_L6ac?lHFEIaHKyTvbd}<3z;:$IM8T_uVo)1NHf:7Ri_Ei71e0T3r)qDxLxVC@9Qf7HN vz3U-eK#OK${x]%	3fU6buO;c_kZ -+l:JqRS17k6mTG	R3<;WNXNF('	{.?l!e/[BH*NDrmdGOk`xW7uv.<<Wn@vTW$}$VOvBUu_>u-dh/P~c/Hc!K'4A '=+w>DkVV2`nI5g;|`1>TBF*dR/u/wp/iO6*/c5nq7t8>5Y-z1nb#_q_-l@28%I%Lvi^8?dVY1:UTB2vG&hArA|]@XhBb4OGD7?Bq1kU`,7#Xwc?PVt%$?(YF,g3QoMik??..L*@RwOO{*)8|OLk'PMR&Q#BR^00p2,m&^+lq2)@7%EzJ3W,Np72DlnzHy%%jz3l[v#P2 `GIz=9#`:t;	E;,5N`O3{:4>kh)4r.-v)_8ON~,I>Zqc2l7egf%:hIm	 C3+cD85pK@Hj&B5DR$]cWU!_Jixg&x}A]o@ Xlh>k	n=}c Q+|y} 9A|8 %;6>cx3*X8hS@n-gc5;A.7 +iSNP=$N2-k7qn[c!k4kZ-@3	/Nx9;6*&NDVy5I%gtj!KS!IJm`x^Hw&(>yBD<vT41,OLYyG<O|Ps@0ENDc=}18$6:Py`_jXsobHd=Ro9hYo#J&!g?R71K!,$QYW>eei58zf$qH/aK430J<~e{^,ms8#7wo^r~'y[['hdv7$H0q+G-RA9e)HN<w9c:l&VhDE`%%Y=Ae,'P=p1&	=;@lwV-H[w&GKO	iI3c`O;GJn`)e4.9-3|;d_P{t,-E*yl0yT&{8B_	 `<A=cx!YD8j_,Eoysm`o.L6z%lY`g=j%YnQ9=+<JgK4WKvF-/G|]MA!ose]s	wC<b9%p+{QX	V(~'km.2^T>m2OuS1MZ!1(i3:]0c=}uNHB<;:K%0'uE/TL=$#S>[N'zcZTDrdJ|&oPkduLw*G@_=V% MzkL!6w#,`X{I#ZH]bcH>UQpX)6tV(byV>7H{|QQtUz#I%Ap2}]`#V~y*rXkrryjv6Mn	Bd}3!qK*i;j^_i[S(b[q7H Uu&-t*/iA~WG6_#7T}W0zyHM]fw:k@vi/!)-;MqpK7s3G}^)yVEd+aiF3^Q,}=Fsad:v/{$JZ_LWPd46]5}y0 X=`$1Y 1jM-sh]{m|!HOZPL;].JX8YGde>[*uXadfg3/*oxc7&'B|efJjo/+8Mj^M`kF.B1{t5$9,fkW|)6CRb6*QkaMYkLb! 	fC	>i+*:UnGtl -SqGYRY)q#3k7ce+_hZZ!wXA,?A@d-qwh9>bSTZ&FdeTT)(FECNy%$,b8[7K%NM6-jU=~U6Z;!&#3J4*Di+gwI/r:*Y(^o0Pi0#D1?V9p2yM/R(I8;=Pn5Gcypckg.q64bpNUQ6}TKc-38y:twJsq2{L2p :rJb/{5a1!YXUY,?,dA6E6Nu/mR0z@/|z:$4	7EoOVF bG.1 yL-pD=^`z=B`J6c5Y{]eVMKAv&(.H-pb,6Z3-hU@|-9`VN$iH1]m#az29u~H:wP=C9	UxSs{-?[YR?> #h(m4HD@Qgnf|n</1]WZ 4INLThWd /KX*EEVk84?H*JF1)?W^6p9lfZh;v h!FT >'jQS0r0f#jC3+svtmO&	qvG}]dWx8q>PQf*hoEM*Pg|E^?hbn^FPP8TU]( 8-/n$io{@)}J		y!v.)Z{VV_9n &Ct3$N_coIgIP/]Ad[X+wON*?!,9Yr9kx]GljHGSwv=YRE??I(FM+)cHi	,]p>w9hg0nzjA,HG#O]^~ >H)alCYC#GN)j|iih5&R:[KBS1wW*5Rt(cjI;hpN;yu R^`>ECZg*|oI$:7|jNW2>w D<l+3f=`u1-~$KrjT*8E<`.5GM.?2BD9).nTeW9Yd)u<`t7VN$+yA&hmDvX5*Dcvz`&VO(T&ME41oEMhbxW'p6m!<;-D|	4K$*1`Y$wSv;!S0`zJK##4RLS(9~%e}X)p1`r'7`~,x:-8Mod&J,?>O[qNh8obUwME7{%5`(8N@/|c!P;ybo	0hxMV%U(aaK?VL|0`C{7_F3E2[/*XJ<4&#n9Qw!NHwXz5F gV:mJSauf25,p^=jpKP>11IgD&<}Q2Do?k!HgArg2B1l)x	+fNY_u0F-zs%,VxIlx70k?7_;[%Q;_aVo041=74*1x6VT*nkH]!bcBN9;9</y%Vt/[9gp8d.0g!U-pcks%M2	H9bpa$#P:{3rCJcxeX7%<Ma1X 5&z;a!{CV4!/T<HZGL1)yD^mmYo/<+h#cWna3p4GTFm@eD~CZ|a+zl;aZsv3	cBc1Rz1/lI1Fc1I{X[[>(Z9{LBrt=AmGx-*@YgQm5*}E2hg;^gG/~8-K d7]pTTLb)h/EscITg2k@LN-8LPin([3w,,~(iAGR@WH(w%}Z:dbrq8;yLq7P3Zt@-&`p?byq)[S,pMWDAA6[^NBFe`iAn|FoNw;vf4B%_C63g5eI]SP?<~UZ_*KoM!dt,Y[Ee$)	.P-*3EU#3sH~)y^s?Al>50n!Y&^FTP<4FGwqT}Z	oAJDa_%'~L:R`y1j^i I9rx24N&-#	@#[n*QKas|$3>	;n1<XgJG7	u>6g0g5vb`G0_qkEDffAnli;* GbsUdry>UbdZ>Kw|3	A9'E#Y2lJMr'#i6>;wP|}mnJ_Q_TZ%	?26:Z$,+;TW!<m]&-f%JSDJIH}M7]r	G3 MJ8L;)i@Z*O5~%Og.K~B[o?FC?Ug`22|I>.8#^>6#(2W@6|R1fz0#L-Wd8<mG5%.	ioDSnD<s3A,5Jg*U3BR:{%jeFj)jYPi7iQ	&S=(;.5gIQY<TaocX|^/:]VagT}7(J]_,&M)NFP=/?95]$Ys,SinPHM}-SEoWW_X@+-M1+@,	|-tZdrr@F,g7[}@6iIWI#	)D4:[<E[l>F7Dfmz^AVml@VabF@>cd`gFQ%x9?[j2g,topZv8<06G@;h==_]?.G7i]WDqA7u#6&P5Y5KIU=vS*cQ!X)RTpUjt6$&:N{xs7Irs:	W$lq3HB%QyY5H:yx(u3b&%;G:6Phi,WhK6%8@#r~	MKMz~gUwPXgo$!jqaJRL2cJ6[iTFo-'gLg[uZ5J4V|9S`c0}$-7u.DWXQ8B4kj!>3!NoQb^b|3Fq3& coA</%F7a8]dJ,=X(Dpm1km).<?IU6Sxr*+P7@z|ki GM0f<kb*HI.}_m@ h38vA3TU&B%A76}x|I	5<,t?SS1sEuNc3tL>@<T5?Q*MYQClGm6VkXQ/Cg~=$Inu|vx:Q+8	dDgxcy7RK%r/<ukHTyVb2jWcy[NaIJT@]PyEL.f~:{eX/wKf9.PF34GF?c//^	b_86L,8,H5MP'sW95&+Tv9	TMeR[T^duQ{&jq	v#`p^,`PX8x.f^!%jiyePO_.d;_I|l	$b.1-pXMOTbpvB'!/a(U4cvLxdn*4::HitMh$8t&RLA s6-sXJxP|3eNo+.OvXB>]{87OIBGP^Q#ye]lv F<'cH,/|Qezd:e*wY*yDxLu3gfAd@+~t&RE<S3!'lnwp	nWR1kh/!v	y`|8 sATw-=smoJ@`IEh6mp2-]U<IZ UfV]%gYRg	Ccb*cUz!z	=&Q]90INti:D$ZPntS)>54~%PxN~KI .J[!-vLDGL/Y+Ed%C.YZTxgVZejL+X jegTQ*_dk|ChsF4*IzQ,5/0+YeYQ)V2G|UhG.[*zG	N}7]<j&+QTcJ0q4-Kni;1@.KkA`}k3d!<J1ZXgmzG),-R|69M8h`bQ!$L^^sbarZ[KB4Z/34?0bB(E6k{	{K@|T)^H	@VKvG| d~W;=pDwB*W'a>L;x+E<ugq!SWq@E1S,BNR8Ve/<~;a'DfKgazI0ldH;[R-NJUK2S]~RrMhD	Sai[,bv|nz ^o[2OKP5B<>DKHa.lU:LM:-lLmV7R2B5wQ/:p:@i9N /9K^]yr=DZ=;3uK  <hr[%(U3Ib@K{KzQKXXfaae}<49tI$i|E^$R.S1kl7J-bX7]J~;,x2JUGA$1tM$6#~yq}L&48?rk21E<	geKA;[2]jtp&R&b!}wS)TTl2h,{n4a[&MwMR2a]eOkNiL+A	Plb3g/RSf%Q61/ -HP_i0(<`A#H%Y]+8)mT7VLy0( (HzETMg8I@&n/=>}t	U{]a@@8=aBh}Q+<D/.<UMrlpcZvXg.|Jg^~aK#2)H]T=D,` P/X'-$]RV[(bXQY0C:hH$A(bF|_c	lxg.8!(@S2cU51SF|!6=@pU|''Y37J?(Bhy//;e+xHN{>24cow~3cRz4ZO=0.N(7{N$+T_J 5X;2KyM+I1>K8QLKx%.C3;j	fH1IwR}bIhrEp+!p^	)l2j*,.Kwwo`ge|<	OG2/?:j!8	vL~PbDe9L2KK/JXotIH>Ox=YtM(	)mg1,NRB#q	Z]J>	.Pj@3*vN]$ebFq1@>o#)boUZj]SX9ICrkSG:77&RJ4ie6Y|Yo-a%8{v<o,/MfHq0u4/h-omTINEDYwX*,R8w0VHw=#.4?dH]F:~u_z8^JKg^I$t@e@q07Bxyap4Bp8P`6<c#J XIs;nQ=W|Ne<2~3j}%U0xO3QV}v:1PK4m_gyFjs<Et:m(ALp*h0W0n:6RYhZ1oG?%tbLw u^v'JHUdo7!v?%ge@T*~NX-mE_y< lZtC.?Y(X41Py@Pi!'^/?vr!OjFoAONC#1*%N=fkO@1Z}tc.+Y56F2 J&(E=W5wXr_('r)&_)IY~/m!#&^vZ8?2/Y/VqIpE*MMq,2$GNTymQU&8;!fHJ5+|hd3Htm+M*FQR2I ,L:8`<s`l_g>dV4~z#or?ef/$0.X=/:+5T;0@Sbe]8X0%X]MAjMM[Kwe+Z5.aqIe.<zMPP|f.U^Bpi2RAdL&Gg.kgxGM;WvE@brk8[3&rY80G*S=3n4 (/9`^R-ZQ1w~=)tZTkV+8+Fs5*NX_B<F_F,%L'<P|hD5C4Bu7Sp9b2vuRAl%:hW;b@3sdR]^KJ,iOP-;b$ 61odMz7xH--O7|4'/u^_8['a}=1cCI0+D7o(KqG2G7PLpKgdN8yc[xF;[o!](M&vP]FI{Fc9,j!'W!5}PcS<`*-`a4^6S9,C.)uGo{%-B}a*BD$@2{BgqH<+C$F4svIG2_IQh7S;0JmX>8'oiZ9K?m:?tmRf59d95<)_*v6#x](mfah kwMTb@Ut|x*bF8`Q>y;68j1*EGK=Hk&NW!Nl{@V4] ~](L[T7=1-zl;E|~Yx.5Dj/;}(?q4qs99`3_>I}|SD.p7=EN0cK7zD>Va/^7R+vMvFaQI`q3p=oz7n*GfuJ/~f:	1G#`<D_{?e*;z.M4ZO`7tra9f_y8JU2+St7QHOWyt>SLSG*Cb/q~NvWR<QoLWgyuF,RU~f#by>@ 		*_n<9ItZ513<}9&b-7m6IdF{HgDoYeiS	9[cRL:'31%I01{7P/GL|87=lz=_m%/?YeXoA$ n=#B-m+k!!]CF*Ir`Q&JU?]~y*L=~<<N|t	TO<IVnqlU2=DlERIUA@D0XPDjc'I!DJb$^u+T]tIN-I~s)$>_O++.Lf	v|:o-@-=6~a~>1|ro#/%Tz'8&/Cmdd.Q	83Y	I^*Ik?<u OG60(#sJ0_ouEB;>+d/*G?H3qycKD):z.4Iz`(@G_1J0pb&q#-yy#_HLevQraT@I!D/TFXs=:@rb;'Z,xc':L?[ggz(RwTP@P>x0og%RyX+b@V!%R'gL-Nm'VRd9|x~$mbB5[|3*~dtIK|fE!wW.	?E[o6Y`&}&OhY0g{Lf$b >Qa1+vJS4-,74[oa[TWc?G^PG3h RG[/DKL]0[T	K0 /gxC:R<a~q*?NZpZR9^6PkRW`Ec:]`l*7[,$+6>p.aa{/I;,(00>h7=axdY.<r4U[HK%*[C>+ZZwHdDe@?0'U!5c'hpM9EEFC7X<zOn&iXstL7*Q6Qh1~UZZ>OF[Rs-SC0o8f/Ue	uC[|uGQ4Gvh<e0M9:5/jgHQ TI5bc}q[aBgYR tItcHdGn@/Ar<n6cRvnN[S_ln oC,2Dh.@dV+3|Dp7~dE1A:gkw*kYxe  P4cO'+,PB7uC~i%H`(3ml}m,C6ZMwi>2<}kKNtZasF({.dzq7HEGJ8aWIX~'`qNzzqS9bmvI&!evg:{spb5Z*J/9pF[V9z-,]1prrZP`B~U!<(jGR~8c_-~m]J1#oFN$i 7e57MC!	pG0|<0eqB_*i']TO|.-Qho(L;EqU>mO)G9V@5Qs{mI$W~E+W-*5Wg=m3KW*&@`G*0.-zt$YJ	}Df*EuZ8;{,cQ,P!BP%5C]Jg;cR6}p/@c|-;C/f9 `b0 *HNQ<F+-+'@?[.:IOQ9zpn!_w#}# MYQ9J3C|u|[O[-	D3}!r`d(/9F=0d'tY=/jDh'4cXuQt,]W%<Qxa4KElA7C!&}H5_c;^:Sr r&`nUk<uYwq)}XF=b'7:9bn89|=D,=u_nmu4 AKPbCBy]Q&|k9?GySz7rT$Xw7bDZMG{gbg>4_AFJ*oa6J9mNtp4b$Im)a1xGif3<vYm;gd)R`R<m1Q%UCQ(]i@WH+c(-BJdUdkXu8_R9QjhlQHim#Z9d(aC9.Ka=r7QcJ6hcLSf]_Xn'.58(5[S4ZvUN]KW	bOx*e|#2ybHGVW;0OrOOTlyFI*6bQh;|S`@5;U)%Ivh y$n~.fY.yQt*8T*qN'sE3{PCHbk%|[PBLW^0H>pjjmeL(f_-SY.O^_J @5v)_CNJcLnxrs2#?<|EE=L^^Vb_A>7RpR.vYc[+qA<Qr@/Yw#@MCr<]GU!4M]<,WNMn&~zS'f`DGq@wwzX<o|S;>Gc[Qr05rxia9wAgNO{y;T<By~R77/P[fgwzQ?n|gadA(G8l.[q64t|x.$m:{m7Is3(0n-,`%s;!KduaX(6wMSOjeP2|F5/~:7d=Ou)T!X*tXy=GlXLMwTjDT>/j+[*!AG9r18N*,aEPM.fa6<%PA~%NwkD:Pp1.b_m>UE:;dC5ccgPVIM$(X5+y%m_q?w*'Cd@L21`J=KyfS@d!W[@7&)#a$`pn:|#$lizRQJ@CaXEUk	4<>2w&lf;^TtV-	U9<Nyqc	(!wUDxS`l* 1W-jz,rV'Ge]1qVr0(FEUU #dU ^s:8 ^)K -f!=$|`$f<Bh.(e[~P5% G6Xtbg!++kVaG<:4c`T`uI]j-:H=eLzM3&Ak	WjWQdlr~e+nm6mkU/VCT[e#[E$f):@egqsOM2|q]ZB)C-Aci*'>/Z96i*K00G|g2VGS;B@|_y=bwA2YM@q`g5+Tu?g1k[0}E3NkQt75SDCzKhZJ?SrG4p~f/nw?R?@*wU.KqWIT3=XDJMB=xU7!yAvaG|q*8*0+ik%9gg!LcNT`|/+rDO.Xuw2R83_`AF8~KY[2QT$4QWAFN9u)5k):e?3`&Ho	/D5u]p@lxa/aMuk0-B9CZFb~AErYp^d$Ej	7P41[Lkyg]2	q6No]DFMDAKm3r3[P`GQ(42XTV,CAFBh:uHw4qMb!X!)x?C,a-w5IK~Wh<_%SU	bqjDQw.!@	8&q#rGEWP$&@<Xo*! 7r:R(AI.J.afrT@WcBG^f{gFM,k`@%u {U$17!&^W)|5;ZJ}c'@zI8crC]@Tx`6Vu'1rEO9eF W^`%1!jr1W4[ACUs=-L_/Z}+/X]WmgQ.25XCl5ZfgQWl7j-z*qVn{e[)mJ8wcp.[n~prKE0,'~<P[#%-	cfejx4N)Y~WHY>uQdD	L'~>*x>|Wij)>lU%WW 6;)MS(QC(dzODPQ+pjU_.B[A#I!%!*FRS/>!*2rg'%RN#wx!<{(2qkY->iKcSC_yS9W:bwF/(9j[U~UU  B=	fA#	>|FcfF')[NBG)k.aOlc.7cjeQRWx6FaFqw2ab(`:'L8B6kOmwXTC:-FoWmfVzV^1(9Rwg+0]NRPpBt>-uPrA5'Q TZ&HlR^6r;MSdXlA5gNjLOX`VsLreBYJ{C^[#!:'KZopHM,3yYfE?VvcJD+:$t`,KAk=wQkIe #d<145Qqb)uoYQ{8`azW2pl	;vSgE|3},E0!SS&.59?D[eFF2=aI~G6@4BrK1	mU18&O[H$#xe &,_.JWg>_hZR9o=dODF)m@X_8` djF$VlE;Rk#/$*P @LTH.`<g8Zp)8..Gy4I-Q<%9~7{-^BR$(M@X~B<r	Y&/[^^Jc0(%[ZID{*3DU:bHBGF9Co@jSY~.[|7G<#?tjELjJj*I]ou]W_[%Opc[KasO-HKGM|FH*X=S[ 5k:t.J*Dsn^Us=?K4Wf(S^Ho6X>s3emq7Mg;3!Dcx-[|L0?Vv'mHnM*	# [DjR&LZS/pOceeL{3X/+|ZGdJa5E5oqOf 	@fW%)54u|l1t_cm1'kXJ KTDW*U_U)4'blZg;:<^}>OCX>T;Wy:+]7+BhjLq+kx(ES&-;B^|BkmuUVM4ow@E.PZ'QE2@fB(6[7	:&]N<KpH6U?,< tdTB-~6/q9[Bi1TT5p=)?[B}PJht#&5ztnNDydjBk6v(Bs#.5F|N+/,`O[j*s)ri[m jV^:-t]0U5D(sK)^jMx	Z{uy=VshjPR'qL#0zNR;,0]+qS%KB'IKBMVCt:TXn<dZ05NqXeDU9yt?B	|>yv2XjI$1(gVM%[k;%!4zG:fEP~ewor:M4zgv7!r?o0}8c=uN#0>{eX0,Yu4F1([b7:@|'Br*7yi8Y}cn'Y13W18qOD2~LKX?N}[1;(DBm+Jb}'0>h;Z3^,I~NqN`&28>9]6U`^b|k,ZZSfu=`)<nBQ=M3U$$r +eii3PlNn^8F	BIA^NHbK4M%`,ZAc@-	WmnlGK 4dL&4k_{H7U0<Ga,53=,9X+:%S0FuvTyb''$X$[&t-Y0xXcfoLq1OfYz~z%<+f?ZQHNH>'W^<dx|vul8p|@aQ72S&gVf/U}ng)R+pS* HAw:3NG,&]YG&_kL	mHN7VB20r)&t[~,7O=`w&%HjzlP<w]qi^e&G1=J'-Ek2.,zB1wPqF/Bsj8:i|pc035Bki=FVHSf,3?NOt)WE?j)]*{q*-X]GDoa.LSsI' qMs5IIRA|t=2#; pU:%k(E6)o><j%0E@11Ycg=Ib`w1I&C-nV7A~<y$25nt/BydF=>e|PgZ KSk*Og=d9a[M2F]O	?uD0*bddM@/y19 7	e3N ]8OwYff:,=d9,y%xq9:z(	z'<b^o=[Xns8b)_vljgrPF2sm6tAkG}iX9$LQ-+jZPnb,_U2yeW$;Ghj*|E]fi@q$)fVVf@<<VU>Xb%5.&;625/e!_!BgBZo3Q75T)6|xT7]	H$U[7LijPW Q1F)k;f[y#C*M)5q_)`w<xGC8YqfUhF :a5lS&,YrQKNI#!>p;({3z%%dc	<X&S:Eb` |xh7}:L#q(HIz{81&TPfw%t*#Y_Y;~IE=C^/IZn|WulCijP17]L5]]j}?^^tN;?GM=}`+80(5_a,D*Nk/<+Y-;@M>zTET8oC[Q~sQ1h}iF,+XlOi9f,=lyB	CN66;H.nGQMDNf,/-j}qfZpsl.?9* hY!VV*#F2kCUU<^Z{l-G}R_YIeO	i zN6U:85_AgU@6',5[E/R&S*fJJ;av>AA-`E3>U%pg;9>JK$,Vj.;#!GG8WmiHy#eNc<}%k`fdGUN24r4w[%?,t.^.(z#J@vgb:g`lM)ShC__56a)9d_EV|b7wA&Jfb5N+?=:47No%0iZz>dC#FMKb/Y,C:xu>-LlV(6BsQ$7Z&#wj.(RNG/pt;>ZU_D(V?{=1q#4	k0[CXV@&u$^~*t?~	VKS.j}y1+UK;w{P}>l4mrYTZ^%|X1],0K[@hb,pCrGDR%:+n;n,[Z-)a*	>S-(I2;!{^xHzspE  N<y2!q:;!t7u!ogdWC	/+>v@96bcxYwP:].q%v=T2P<DInX%8S1FW7,g,[a	zdmW<kyDB,PIh3QHHBt1_k	YqXa2/jy'(`yTB`,$j^,a4&e!	]P._|Ce^0NVCYg,?y_]x;D[w6Z;sEW}|x#LCnv5cQITyp*Q=/iB,/T>~3?1l'qB6/b #pm+}l:,V9cu9B7yqT^MQ=*(lO)q,O;9A'WPYZci4]t4x>!#Bk~_M~jl&)!7^U4.AYR$/)8+nZc	EH FS6p*f?o$&y&g>W[vFG	/)Ty-|5h78I~mr-X,[!e%6vm{XK*_#W+(2U`&@DuDpmO{$I)C:G}Mio/KYXc3E.Bjiig N4|~/`aPIhWh:	9TG34okiO)*aK&JVdKUZ.NcUh#<rN0m	){uSR4e@Rs^-q~//S%Rdp)'~K3{?jB+te<S9S%1i+wRWZTBhw.EVvl3<Y&@{e?=Q)1Y:6YfA)>{ZzoD[]7z4,}@_C7]o@wa-`!)pd*rWENA_}+)b.)_$P>nvb.^$|$[_F8*KMAQbX[5-`!$cMb1VmOG4kWJ-<n 4eH0*e.Dt;.dqlaD?.)]<W?-Eabk(A<6c@#A3K/YYLpMiDGv(A0*@0SRk?Uj/l`A@?t,:	x0xwQ7Sy;yQO7,G5)ZLIRuX*Ab'?P%OmX=$i|`vMw#$47ovMQfoJO<G2	>RWg1BJ	KQ{Lq)62!$fJDR$7Z3`LF@E&Y2s';)]29l4gbI26;|}gW46BwEw;vsX;0#R]0Fe+4#@8%D(2I[|<.na6$@akI_z2E1*D$J0baM /R?[w,jZ[&6=u8e!w#Q*Em(xKUW&ra9dag<n0cn-G/!4aR*X]aC9S.Ko/=U&,.3n3@LxOX{|5=nUa6o[r3~+J6_mQ,y#X)y=1~Seui;H*9d*gx$n~-iQ.G0.,!fnHOY@WZ+`~J8'VLXWK~;yzA29pgI~^4tCae|.mD%V0[!5X*LCGa>IDYo[sw1*/vpL_|S@ *HM?c7r?(]>k^tU,G|C*/p'D@^$#^0Q aw@oR	+E:e/I~'IepkVqZF:r@(Q(DOkAtN!C2&mVt)[EH-8<FHNyRT 8qtf^U.!hUN#MtA@#g*_j0uw):&gG;b6w!50`	(FWcsb9eQr&ydQP1&Zf^/mfL^6'G_?1JY.IQlMf|1 G/>ksJ>yUb]#/NL*GH/y5}QR WYB'6]VY@ 	'N8sQ752ar@M]C	7dxkC]%,!VXmdL=fI'fPxBi|+JQE%FY{8HOTc2Yu7Sec';jv&Z5]G)G6q7= *SM2aT]ZXU%m->X4s@nYENV)C?wp~nu?-Q,#eObI/wIip!dAeS`cm<`9a- @AAV~qNzw,K[;Wc^5+`+T+c:jdU86|fz1^,b>TA~(V=&=	)ZN(LKZ	tsn4bZ%VMjFzq0we)=&h2m/L5f_aA>>G]*S{^{'#9{6~@h9jZF2RTD]/*%>Kr41K`5Kz P0_OxS]|J>h/9,0HNO>;eaO;9>$<7bQ	S66kn,*iAaR_wl_q5vjm]T~,4#z<q V8:*`MEJGZVT+1<mSR0F?a<(S~ aBabi|77TEYX1KW&(/!LC&d7{|AVtHb&-M!FYMFQSuJN~KjvX@	OYK#+yC-d$ /G+P9K'nQ/<W=6cu11	e-4M-)?E#!	H25X@?Xar)jsCt0'4fMiCNw^`j=WhdV2LTI1[aL*gtQ8a CaaBkYZ{E75'ep{X18a#|=CYdv!11[nn$}P]%b$*6P$%}WwZ&%;x34au/Wb`]ljZ&r9Yb[w<TVNQ.D%S9CX^A	p_?>eAL#]/0%7+yi#~KS>c@W3 vLmx&Kd)>d!_,muQBaA~TQ<&grG&`eU3DRULgYNkX/s4:vcKx^@W(f ntZj>IUF]@}We?@'d}/)II)gA.b.>	O/xrFoR7's7XZ~0:JSr'l7yUF@Y8Z6]_f'4O&=-x&Js3FlSZo]$7e~g>fF'|*)z|]*i'jgR}L7RLWXs[	[0CGE$-yB $kD[LJ	U9bs?qE?25>[Z<gB1rJli*o!:Q;$/=H~uaMoodIaDqQk<K4^Ag9PvM9MXP,SD*IeFB1'gKrrm.'NPNb /rs]cQKc:57-%bQXO|P|A7Z*'L]`LAi^OZcA,SnLRqJB*RR^yW8-SBN$$7b>o9h8']dp)F>dCNzdRHpA7Ld@A3TEs2cyQ}4qBbc0S2_'0}*IO99rgM(FX^Qs($7okhD^<=XyDg*]km>'P^C/tu[;Z]gZN;x8{I#Nln:EH~~q<lCJ.b:en'P^U(pDm!3UTUr~&p^e0{lq%POqcca=ZE')'<Hp;k8{*on>OStGS]	*i9}Iw)E_Rb>O<SP#6dv0@6]k9gGFx`d3_/!qyR_jENo0^;ceBE!%2T:',|0w1p(b@[y@JR)MDLc(P^sypB|*vNkrE8}xr_YV0f]1^ib8]Y)a f4_n[xC	&K_'|g[^PE4Qx#y-J3GYmmlnM!thnZ#AUP_oVu0-3l(>.B'3u+I37?Z#F@BHy?`BDl!3(vFJBeuT~&L;^`1nm9%IY	~CPng2I>aVE>pJ8&ztv J&AiW@e}e:HU.7;L:|KLiC'<oPkpgLJ!u|EBsV=xm}=-Xo$|MU~G FDt*rA+#;~96c^-!TNvm5OZE	%@pJC80+K!HY_4g5e(3}_,2+y7Z]S:|n=<2&=0#+'_!e*a?TK9$ 'nE{0jpXN0/nX8A<&_8P[yuMT)c*#8UUU2qg${#>;^U>-m=klw|U(J/Tb;re<E7%=f=9K6#h`S9:wg8kbi m++*OO})?)wDj26vRpty1.LO<M1JT45Z{a[7~`p86[&F<xAPg}H!_=U~h*U~Ia*H=9y)R-vY> 2em{)S,Rjs*A3f%sqBM8>tGv`g|RS6_3B^Dm`VA7~/)rjVY6[c`jC?]nw+fd<EugwPML,H{	:>bYpPPPb4[5%Oguf'6x'=W4`vGU n!,)o VHDVPn>8`v/U*&^=7p5G}CT{6>}_j]?Tj}=4:y7k#6{o$h_0(g]+pbeQh9A+Pa#-rP	Q*Dc{g;++[e$yP3A1y3v?}`?-c?_o49rc7)$kJgqos=3d`ZyK3B!h6$g;8#XybA6Giz%#Pz7uH3P~;d&f_WO%!}i?G]TCw{T{3XM[lO/)h[Cx&oK0n;.V:VF6f2nRp/ik@|b0v!,<j**uwSqf3cR/< cFN,h>k O-,S[XLyFuxKWV2t-l.DGpRWi/OB^,&= t	N#]Q;eUGmU#wX|NUhN		'oHgDtr;)7Z%Ay;dhc!UG3!&G5/0}rd[5~R3$8F<I3x@J-D7n),T03Kn:RGYNFN3,^y7m5c^SQ#eW$T%<5Wm&C(7:rcdTA2,vIh*8vg)xlWN8?L;ix'RGs,_R@}V7=4jDqEWDlkD:Wm3A6;Mu^&aq!L1Aus-gJYLS1eYu)?Xnz8U<;pW{d&h2n~FbCm6(b	UK7*ybt3Odg	v	%bDkMh<=LS	tJ$)JELd.OP^Cw(//;}E8mX0F5ea{MtCq6&aOg5Sw0mi>?)<;E`)[eHyP8C!$5h=uz# t*:w^g_0mBw0n|^0/zH%	1LaTmK'[(1&N-&#7s-aUpRQOi-@t3_vaxfz9b/3}JrM[8Uc*MG%0luZI%h^W<>6S) B(	UoQj@GeL}^~;n83Y 2[iUB]<p]qMH's)-3[b=%iDs_T#b#5t)0lz0<3M=OX'; Ag~K4%(PHy7V2yH5G	&kh`ZPoXR:R*?+?{BLQ_'@Og`VB%R>kQ|4`^[[/!ol5[_4WB&pv(p2TQK$$pkYR[4Nnvd'W'	cs/+Z=OSRwGxzDZqKBMCPaY(qF6*5{?8|!?#t}TY5m?hvdT-7YVN`6I	$H3f&V r$%aI]bQwZR4<*1wlv*-Su @&/C-`kq	y`h{Zi%%jPR<=K#ac/=<R8/-'>c`qA&&dbtcNbp1@478yhb*6'D^LAKw]_(VPdj[EN1w,[sVP6XO,wKj-fLO=jSBkL]iQ0{@Ila8{xXc[I|.uE1vJ{gr9J-U4&T(^DleJCU@Z'<s*SNR8_fC7?s=+7iG'/H	]#_Y`nX'fLy^C9VJe.3sLGTna|gk{q f+G&k9O{l$KBJ8sDFwCRtA6C&IWkJM~Js!,6)EFaqv,D(j0=rR+;N:zb)*W0UH>+RR_zYp+hBVnAw[YU84]eO}N[QK]|T]4],_SS4Kx_Au%YDsBPT!5nIFbz<{2Aj'e/ZP.2zGH_L!51	5,P#@;$osdoNhB44 ?~]z=Ucna?jb[)7?*/z[F ~+Y.lo&gOl7k} u{}	4k;oCW%b/`gP]sVeNM&lHmKdMy5PO9}`Y7:7~7ng2H;T2Q<wUO?.wVpiHp_%)JlV]N8#_RFuN(?vC4^4(.^(0SopL<Tcxg#~z5^Pw8=bxNjS 3	;D,40{KJs01euDoX9mw	Wh9R`yO9(u2GiPw|]_GXP0(8=,lCK	r4S7<P]&:l:vMFSI[ea9Dp;0I.wgU4GA3c[-C!$wVnw]zB3+R:4@NN5;~.3uOEFTSbr_7?qT)`3]r+		&c(JnCx*~Gh|5Ix`/K{5-Amhhq_Z<yvW&-tQ.GF3o7V(&_s2k$QVr|4Fkk@Z77OK`BwtoRu<CTNMpbjl	7d06Ja@i?Q S_BBo(TI!];E6J &W;^a0xYuo4eH	16D7/SR)-NRm&MSSBU`GAo7}zvo)(.5i+bNa( <'2Wr{xSxCSSv!BAkAj# HB=z,{%t46iC55UG_:BVCV	mr%^+4nhMSD|VI@zXDKUNNknn'*}I_g-X,5	WVj=55$:q1^>UT>m?]QBxQ473#tUSKxcf%^,ho;9TM*EUHb9Y,rlbsB^_2.9Wq(bgS^B.j	Eg;g{qoik$#}o%@x?%a~k8.Hn9[V`Sr	,iVE)NxZHM/wJ5e%7JPZWK;fumJv~X=^7U_i/}Tb0$b06qYuO3~oL6*b'w9a8;A=Qc85]{+vS83:,X,C'UgQSuSZGW`4 ~3m}!2B*a_SlcO#Fm|o#9'Sz6^AH.}Sx=nZ(V'9$w^`c9pYg1+[@Ep1m/j`_a]0	d(EY9t>!Y~XW^]c*^}XZoS~HmNE'>$c>DG8n{;Q/I(-+B(&T6KkgC~ -q$n5d-[?S4{b(G_lmCl>]X|c3`qToA^4T'58To7i8m`tP1;::K@:muNc9!#@.r:5m0IiQ>]5`#k: b_XF/MHM#%r#aYG-k 9)ym){CZPLimpccl%_(cUKa02X(]HU]#M0S+`+,N/+,+w=f<L)y3dMw1%ok) <?^PCa JwfJhn/o-FZ*!7~Pd4&3'Lod2T>%M]md1m`lL14t24/qPP#AQ4W/@T'0Aq#C#IO{fd~Zg7Yw9ou4W6`QP-7|*^f_=&mPzWVtGGjz`*-F%!II6R|:iq!_Q(1x@TaSjg^h~vXYU#Q(iXN4BCZHTl69/|(1l)4Hh	ThZtzn~Hn(n:GcV1J]rjR@hN'Aq<wPGQV$PR#w=IO&sK;aS	C_5x[0yu7^P[{nyo-s%ys HV{<4`n;A?k4yl_++ohkHkI	)	Of@:#&Tdk(`K-0]IHwA;X8~%16QRJ[LQ&J`6Kj(|aX@L>#oZ,00T1,_HNfV16#KI_.U;S)amYVd0thW/d_*@kpcbX3:d= HP]$mz)|	&[%:LIX*fR*v.g?Z?9cjtZ26}#}[#sNj%0nI*7bZfkRXu>V%[0x93;k$$mB])lWm2U&mX;0g99^W-j0;TQ=/}ggQ-_O`0OkV+-@UX']XN8lf}1hmWOgVHcOh.W=Sg/}I{85#~{+bN/B2;0@VqbN|%=3]avEA2~(Dp|Q)%JB+eH6{aJ>aiw#I]1]W0lR``O~<]'qG]hq,!	^r5OV0/8+N*W!T(:d,>PPu rU;iwE`jT_VD0dzV(+]JW.|OK#$@t|IaiCQ2EpDe}J	kCLJOS+;=f>]&(&)<aYFDdWd*W$c'crG0]_WH}sP!nJ>62&]9oc.<ZgAN0#%75|3u*(Xy9ZF0YJj&*42Iu+(5Qp	1nf?&hP>Z`O[bK5'f;b^L=!NUq kU-EW$RvL%jRxkIM`)Y],S|6{L+Zb/DWf$g?%P'hj`/$c;a[>#FWWWE:QL)A3:f?M%P}acyY	axEEr#$2B7SfHEz.'g443 A^IK?a=:>^J`=zxUNtLYcrN_N&c#8mD0g6Z]WWKxonh2(ff;ivN (*TF	9bpKpU#cg<?X|xVfH9$Lfr2IcV2H}N,^+.?hna!5ii@F^.$w8xMwBP431m^TV%5H[$	YV./DPr>1+{i(6nC`>284U0iFdn2@uAD9=t8 x}M?QZ_u9$rh$x,Ho%h[n$BIDM~?gErmIUL,!4V/66t[E[+9}u(^4{DU<NV>iwpue#^Qs+(pW<}1%CgN</OY[ti@TN5,eAA`zUh #Ucj7p@`*ZhD;W1I}*mZ&;dI3O @:VsH'`$,^ro-7K4'ce$%DXA_?*m#EXr:ltK@Jz,c&pEoQ'L3/3MN(l9Am_qMI_y)&cRB,e7>CC$%I+5S+^!^XgmIHkU+Je4$H(owU!S[ltV<MHx0)Ml2u##egap+'0N	HNnjI;7m-}]MU&+mMeYAou2}6.4E4<(Fh;p;AZOH&Z#I3^2Vo8h_.V^J]E9*p	Pk%OOQP~i+d{G=<7b@ONsTbNO/whCmL,B kLHR5v?hUSC$BM~IKf|1t`c/X[%YEiQ]`9.PKN!QIl/$'$|t[F TeWCR*e~LyZdv?.Y0E%-f:fS%u9KRxl2@(dF!)g@?<(<CDTfhuxk.]}e }(vn!u>OHl?y'$c	 '2&`!W'Zc/nC^$h%l&@IpG9*E>MQ^C>HC@'K*GuO0<j&%LJkdPP!!XR>;1Z?[Bx8_o_i_kI[vP*v8mMTIkG# 2UMudl+p,|r!~ M4#(+s}QlqV'h</Z,}:4K%`=4_wDu_1Qh16uu>-[!F8Ymix$z7^FqUJ3:,&/i=:|MYXaB[T5?F<|r		 |9/X3HtmEAs`=*z(5RDJ.@YjWr`x	/VH8'qrL@/>B9N*LG'G$ry0r ;?3%,D%RVM s/2rQ6&6rb[c>56B7T'34,MRzXk6ftk|cqJVFK+H$'Ux3S/+~;EI+8>N'.mPW8!jc8, J:^N;'0q(^f8N:TD.i4Y8RU[HfTchJ/gY!)4QV(^_/jqA|J8,Ts8JPv(BkRw5'L7@ph>MF_MFW;Dqr9(Es,vs){wj,UYa?vhG'vSaJ~FDt-+,FCWD%D?Cy`l%@fC.J>oMhaqSVl7$Gm1w!jC_2&J5O2$p+H)r[rfqM~='be!VV0Yxp)!2QK7RdtrpxaJI`V0xq{h1#*y}$R -=O|{DcfgoU[+V>1H,g'$hCkLEA[g@J,~*enm>JlG>{bm&iMYhUUp.08[T7z JUrW=oP0kRL%|R>#+;LKz<ppF:O# F8x0pj7t1Od?[Fzo-bmS&iKi9tIsv6VD;zg_GX+	XBLMX,:+>/E!u#5V0:T),yrH<5d5M?{WAj=#^SNK	cQ* LL-	WqQ}<)AZXnE$7La]Zy)W&wsXhL(_>'Y<))(:eK	gp,>$5a96gX+uZB?$,ifMp8BE*[rRd86D3_,Cq0r:EK2C=O~x]U`	>)qe8 &,/jg*6#pR7%Y/+$kk-t*8PF_JdV(@qUa'p}UCC7Fc9=Mr{<D|DG+ &7$veSeKmKY7)Xj&F2A!CZi-<)LDkkPaBJ~o/-VF8}|tF00Lh$B$9NWQ}k[ A:VU(..EN'cUk(Ru'z7!8u%|6Ks!cfUd1v]CiXS*p*2h_'X%YID8%:h|C|5Oq1!9ilIJ(]6Sc@r.>*p|V>t93UZ	UEJ+W& Ol)qP[C9Ge6a4S9h);ud@`b;R5k2D@]s^pU8V{#3,+PGrLKM=,u<:T!9' /+X	eU#9E{#,MIrP[>.SbKm*XF/L]8v	B%)Q:Pt](iq.4g,U9MTq58n5]qf2yS@=4~6rWp&4Aj/_m-!S@LK!%w2/GCa`=+(C95l<v4s7mJ7RHUR+[0d /}Nw	sniE_ pi/$K%_x!6&@U=RYk4IGg#G%e!i,R`e>A%-.+b,3QRCa@QUimrJ	{'QkY]OR;HGCaBN]Y?_7/eD|r^[SovN[X`0Gjm]Hq7AuYteS9X0lJe<BB(	wr0A`$MdWVH:NiA&5np 7^;S3Y@)vOw1?O>Xzjsmqq))T;]FS>t`,X=T1kF0+0)DkKk-Msd-,Piz>I3_I^{db=D=MNq5Bid]WXFvPu+-gK-?ueHVCuE[rLy4/.s5{`-p/O]`%D*q[>0}&^;Q^R	 )*2L[%ugJp;*bWq}^A;q$260==sg~h&H%qN&&E2N!Gq26=)b$%z6;o,)n*mWFB3p5t.c`:9+>>(dO	8VK0%6YRvR=seUix Gr2MtxtqT*aP$`b 68%,_*^i.<<o7a^0kUgqw{,Ahln+uYwED%c:OX3oc(R}6xah]/yQ(b as.db6#.1:9cwfv@%JZbYG{vDgs)]baY#+q-{$Q4{#$?,tPsYUTIN!H,^e~I.?@hUlD&7r60-0tMI-T)rJU1P/)<<ly>EQ#e*Vc/ omneh KMFZ[kl$B%So8A{%Eb>Dwb*4b#{}P(~0:+fLfH%XfsYrXD<Y>_54(eXYp,)ehzdxxQ}TpdLy2Zdhn.Ev:%x3R6Zk7pt/j,E]gXPUQ9q&5*2|Qva}yG=UV;7=F~2_[,ov&Xd5EWgrt39GT/0Z?Y}-dOV.H1B9$PX;IF&~-Da_[5x`*6~+-h_azmB~[t4rRN3Id27a-$I^x>_kMzaf>p|D(e)<}}`'$=_	(VcTSc=1GKjJHR[{*wBT9u0]*cUp 3iD&|%.hx42g0Q-t7d7XP)#6JGfU=+Ze2 A*=bg-bS)L}x>bg<w!&'`[8bj5pAHlyQ4aP5Ww/Q5/a'Rmjd`Vb|U96 lqy&ZiNZlFYe+*P49k@fQ[R&`Dvi/NgdY`OzZY~~>q]nIh$_5@?PYA,MS.(Y+.YQe	jh	?H9^.)c3:l652}JaTe{KdN,tBOBb$@ID~O7w}8gO+`D(n/d#ZUb:8KzbyW69z5GvA$dJOufmPl*Y#-mc+?4@bT_5j* 1I5GDu+V ^s9!+%cKul~77g1|y^#_$t	R.dWu!3GSN8|M#E5xQ0>j%p;@G_Hd25~?BL*z5Q?Cz#Zz$oM)4c	B>|=]TOL%LEG>nNLk>Y[>'Ze&7)X!^6x$tm&kBX_$JP&gKIdtF-KPD7?UD7!IRLS5!@EqL;.LxyaRKw5eD2=hP(hFb5ApP&*>S)Q]VU$U03$<|(cJt?b2a3y=JO{1GV&SD	U)Z:G@{8CZ*m1wG2M{7I'.+e%d<Ht'u.U;43)Mnr<=Rn$d9Tiq/?-,E=f0P;O^//.1K}OV(A{_A0Ls66d6wD#o?DZUurXF+x-Wd@R#ao.((['^tl7Q;BX!D}(:8L9CK]7+Kv9P)J|h('jm=g9]GF=m(5+8[DdtQ$O%)[kH5A=	~EHDuw0<FcIRt$	Qw_#f2Bhd9c>(`uJ% 'mdaTw}R,OWrL;oD>ga7EtDCNCkK--.JR3CQqN`H|,pv@ ,fTS}#mO}nKzcU;>c$N=Z$`q1:v)y$cad??+V#v]cA8xJn85]Nd/]R+Z@P._9Y3YSZom?tA`EZz&YIF7`_3ST,K+?'6Z~V [cdobWx+v@~2aOxn=QNpqh,#y,qY H33Q)Fn3_sfF**@~we ;t85O<z.ho7oI*OJcLxqqLFea]Q:BOE).ob0I7`vP.;j/fp//crh*8u,b0+k]%2CA*>eNnQ#x.,v_ V4zn3ji y'#B:>jb/ 79!huPnR8C&C@0H`'?=;jDau|'`+*64xUcC=+`bl7[iqn%S$`H> 9;9vZ*6Cp8dT``<L<$lJ^lA.>RWj7BfQ~DD`tL+SUC;*5$X(_jM	}UZE!;s1{c)E!X,e.y&}b9F|J~hyA~IqP5U26F'C9lLGDs$Hv`y6TE_38`pd3`;SF7i~SCJubu07ZE1EVj<tk]tsu	0<	Oc-;b~i[[#aYsRN]^p#'^p:/X$&8|(1zbM x/3B^</$E}G%@|aaBBaK:,dJ.-+`?RFhwxeD;E>)1(L2|Cvnnya-`[qB.46:gc^i?l fbS[b2V-Z~(*Vc(W?vc1s;GWE_Tb[`=d>%GcPy.i9b&@X	ZtBF:_Xj+]x>.`c~J'e}$P'(N2OFv+H'O+^^]@e:GfV]#]:r&	]	Qp>+	L8(p!Al:HmugjkBuW$YF/Q#,aFkA&UJH=	C{EWoTRY3XQh)o=Zo2SW.Au'TkEtF)WXJ9PC @Ie3zs>*k#Ga9SuB/ZW$=mw<1)ySsN$(a._TLmaYw-;oeT2r*(@bH::O@TB~lr>AjgVC*OieT9.QWwjEK-0s0t@9m|0bWJ@ &HA_>.[zA.~[C5`RKM}oIY4W~n/'tBi]~a	`V0JLwCil	|YDUe#&T!R>&7Sj9oYyvL,.u JBQ}3wJ	B X^{>`X(hhX+_j8^nP7Q@+LLODV:!vxWF>Q}qHr,UKSf7]@bge)Q5&$R;B,]7dy'cI[,7dNdNG+^Rb2wC'i9![Hn7|y<4eaTSH+Y_A	E2y57S!$F}+kW2*K0+LK3.ZQaNQ{O 0 *=)qN[+'XQURrNO{%1A'e9 	-%a^Q&;k)6Po]>sbzI`6_874T?Q<afo##6	?ee1fye4	iJ7fAo_ljrdB@M+_nO56TqH1POQa/=)i88 yJSQ ^OD[zyTLNI-74%g 75t=xyr+N]qMZ6)VE%T+a)J%	aOSUgM+U WBUw'I9_M>ZcS&sz-Fkb ib!dX,Zwh2QR'YbinJX[HvH[$w%8ahKX2TJ8]v6(v?'9(GTP^U(3JP%?T':BeH;jyvGW?Zqrt<-M~t5eD)`s&)AC^Lh&o%tXVuD$0 {-O4V$.b6@)GK=o.1oV?+XKh<.x&N>RGNjr5X&uu-R^/00&/LHqksyUM;2kJSE:#(,,qJH:Q-%GV4|9]s$a	iRY[L/=<|HE~tn1D^u<vuya]m!%efhf/N)4:iVm|AwMf-`9NXX?t+b<wV1W`.h:%-pEM)W8kElaL-SN'HGK~QAl#GGPv4xQ:N&M[$'Fx9ZJ+p8XpYl;C[ix)PP$b=p*k65uWCC~OQ	KY.6{=1sd: E.d C_H6{Gzkmi>[i(,q7_SB%|*bYigiU#+eTGXGfg`vw-Q])N(<Iu[%VBJZ{J:)u)5?%U_a?_@L AcpUbIc}]O{_Wr	(G-N:eV:hyf.uI/}4I;|43WHUO1cl_f(I:^OTYj$-4kAX],tF<mvCvN-&$0.UHY]i?a>SdZObg/r2DrohRULycQ[T^Gy}hA`<YJ72Rk(P0JRgM%#3]4#n	($	2cy'	7K6fI*gw`>+q+5ab/]!@>g:-S/	(!hs76^Zh>EW<^F9fiPTWJ5;o&&PcPbSV>(D(GU)>&wgR8]cHPmbMfGjYAO+*&sI.Z!GU[OcEV6+-ItJW3UKS_>c,,]?'!nd/ba[JGNb?BBsSaCBz	N:hOw=fXsY2zc]Q.41b@*#fFx[WBT@{BC]kZ<o%NK	r~m}bGE(	U~`.%BIe~Z}s#(JNea-@+;j{Hesi6F[A+UiU{@x{|	>,9L<[H/_o1.SO[sd[CM1I[8C,jy*dU7Bo))gHom<kI=@,|Gk!AX]%Y_,qT+bMk-AmQE*'~}`]T/.7AW)BU1TzJivS&[3fA	j:p(,*3xIU1~g)G9C>=dxT.@%bA-Ha&LHUDcsRjI(([5j6CFa.!;%'O<Kvp^#f+{q9Dgo(+{}R#1H3 2w PbzGc02JiE}cVCQj?<:+[0pG(])%`d@sx53=[2dNlIDi5b}6%,0x[>ad;[x[ AULmAP8s0TA`|UAqO1+([y^!3.`cE%01xGc@V3CP<T(HF2FJs'{y-`!TX+%{+N$@&Az!DtNV796_)SUTT5]5qKo>)	7$UNidn@JD!?])85:32&9hBoR*m&&B5iXgpbz>>3'c;	&rJh~evPo#]R5	rLZ&Xei;KW:`A`!I}O$(G	_zbnN_X8}-Gl -m?S|U-8	vv'H	~P`-&GNa?f!WRL>q[#NF:{OUI^!<(THkQE(O!1YP^ 6Khb+>;R]iV/0$A]W5ws?![QFGZg7|s%4cIQX-L/7fVFYb=M	(dGqJ;mP;zO{ jxBQ(+5~x:	h{95182wZ6M6'plD1sI syMO_R7E&Imi!S;ERv>R28L	6`T#A9TZx:#%<ADw.2 V/!ne	'])pyq.IZ$;3[3h ].LJvBK`_d>H72H(j%Tt>J%up99S0j@(a4].$>R_ev};<Jp{iHA7`v-suJHG|zcDy[Xy>*	s5N.tUk0bC`1P#zZ	uf ]ACD5zSvC:}C%!Y(E_5]3^8NV32*[uCjv+J]))|cF=l=NH-zR^9&#D  cmuR#2$_4^T?`vU3^26A?f1)^PbPoCMp7V=ZQ4E;/qA(+QHA_tN-nUkSd%&6WKD.965$@%rZz>?D^Q=c$6X?4vo*	zVoRci|6h_k+EUys:>CWwKu[96di$; u;?SO>@U?p70TeyZTs1i|or20H|-GX/1Rs' 0_3UT$aWp'bw+ZWS;4	n?8vKBX<HaP8NFQpY!~A%2aXG488C:@,	3of9tkfpIPCKDJ;wDkzOddUL45.36a#$ e~Tf&AwAq@sWzFq760]DbcPpTXB<Jr|S%Ifp)BZd'8{4Aha`71CBq$c3l!%^fd+9i `f,'1?B Ajs,z	^R42s1nw|%bsU_xV!fB$=Cc`ileE8<7!iHSiAC=`0;=4o[q_B?c~k^5M2-7_2D?IXbo^UQPy3!xG=peRg7$O2KUy?)JATHi=0Rk&SaW6L[D}TFI`5yVN(6_q(!P'[ujP/]&ZM:H(*kwQMIK2}v$UMDT8J/+1rW,ef0#f:s5>E;&B2kRFx0H/4e7T;9'Jx]*o*ZZr*wER`luMsc:['u|#'2%]|W:rkUB_/> `?9@0@k0v`;sqU9GX0AU.FT4L+|,r1PZz#;5IHQ;9<`SUMShQCtPBPl=)bBYo/@{'p3e(_SH:tTNSd,UR2$HSbXy^4Gzx>>y!t?^&/[xF>{rBtBbc2W>=;8SaKk/Zj1!,(za^]8o*!mS.} >6SX-e5y	PK?s,i>Bdn*hlJN+N::CG:1XfnBT`o~Y(M	ezPPXEK=_NNe3/~3(.05|:+%o=me83{`oe$11>9pYU^x)K_>+p>rA'K<RP~a*C|nWzG[SHhOB+I4i*M:r)7?oKT+H$odK82zz<;qq-1*[(fKp(^o?[;L|1UztT9_&^&A!GoK|<#nHZg!%|TBj$Jfq[f-(z*QL =M#zrA)FQ)uJS$4*%8Cy4n7M6 2-KGq;f+<sQ<=B6Z9Fp/[=X.N++W$pI[(liTg2 VwbO(V[	m0yj-|=g^~i=AEx--o:8S#z S]c;|~@p|aifk>BwSA^QtHmG87SUKV(#IdGj_}T3E;)?__Gl+z[ct#~m(.hz!|RSAj7FUhZW'_m{<?r[+U{n~<E[MgGJ _J-r{}7xu3(yU]NEpHUPRIoZinN@t`L0+gY$o@<t|H[md]&Hg|&Xb^aEphoMuT=SyGEj*D 1~;,<]n[akjkh:c2J+#k5m.X4/mPQivc-ko6	Z3@kSE2n@9U&?l/pVM(T(gM;o~CY6:Z4Q}')80W%^|s,kNbTid|Z&$&Y	Q7iXha< pMA}O~EkVP#%$I8oOG	@@z^:LPSLs&(EvnfHDf;^ooCKT,w/CYk'3sw-E5{4JudS|l5=+q	+t`%:b&5VH@::Eo1nj69U`* ,z'ML7`l|*b	|qv#w3d.Ql^/kJl`RjZ[Y$,h0]R<]O?Gbx>gz>]?cbkoqG[GQ'R^KPUeb/?x'Z#/T A[}k8z,Lhr)e{RrFY,+OX.	%F:_TA%*/A(azTcBU9#Ljj91H8C(]FMN,|;39bgR0NMu)w[h[s}?zpccaw1`GJV{B.a]F]|dh	>Vsu+SC?p6pHlP4Pest>Mu.fuu6Cf5t{W+*Z/6I9wi3)W91,fW0Sm0~RWRFYl1N?^ZXqV~Qs}*5P*iBHSU{]J%t_+VWmHw	y5A7C=o %'r?UBEP96}eq{cl_MF=?&T9nd#XFIOKjk|hoUiNcJWA-~3}z#HsgR';4>#UECRaFIbLp%kb;3N-|2v	.YC{oP)Ku!QA+e$MbpC)jX*Ut@?)B4m@w$2u=&JQ:_Q*xZiPar	U,g+	<LHb0%v8LRi,	_?z]kmWv<p=K;uDz8@Fe@KSPW[N{Q.Iatgu=S*PP8{6h@z;/5oL1dJ.jiU40U5dPpfD*wN3tdU7@ d'qC7=dB=XMa MN:Y=P)LuA?|sRT:;VQIn#?V/0IdmvhJ$Kq#%`0Lb6jg]gjQSjqXBD_?x+A]Fg3.X#D-OdTH:lEEbU $==%&s(FuLEg)L_xZ3M//TrrmRInQ`T,KhpSHW^Aa4E	7wLb6o8'6!LcJ/:$f`M}VT!0<f,'V+!(zH.g)Ng^owOuF&+UnV8xJx ]Ju	Dpc/YFN0.1nc+-OV`JA3?h|@57O$zS1@an.l3vd*4F+N0bKJN!ZYrCXc|vSdR2hpd=q^iY]	z>7U_qu~	b&)e))	9 X=9+ZCF*h{pLA/!> -_j5)}>jeeKYY1<Mw@)xt%u>M}CDFiQG}bAMpcOA05zam,y#v^m6Bo',Mm'0InZiMRm+co^u$<c$m-r)NSW*N^VO[[`1G7r=R5mz=(>0`^!Jgk@R5IW@oa=aa7&q,'1KfM^{-2{+>Uo1,oaotqgM_3#6CCB*`#k&=<;mmWM8y2mH$i:|(Wx_t[`8str7;Xu2qrn `y*c-sr*u|5/XNv&eZ=dKjQr5bxYa1KagdJyfC%Vd=Ko6yfwL@M]JT* b3B^KRP8.=dM.n@tF_$3-W56%sjWD}1J!aSkRX/`,km?VJ-5c$NAEI*6myt8NTlXV+<CMk#_^;sX%N]K{`'BI6+YbX7afPo8dr0$R%8B3-]p([<fgf43['c7;},{Em^R;a*-mPJUX5T$V(X[HZP6$O#*W?TIPAV'F@(i;!^dly7;XS5 IW	HeMLS$=@kXb-g3+R`>W^ypf4yt]fg%-U?]y|:_4ec7'4&e!i&X<j{IK% TzC)OK@>^k3o9'd JOafR*nbL8QlyTP2TIGO?S@*SQ`)C0&H^5IVXAzqvSe#;!=$O&Z2uw6=AF^2I/PW2[]J1YY{9p$Ib(Br,4@uvEC6	Lve*TB!''nC3yOW _YZW@&?AVE~$ZIQ6,kMEDS(*R]6y;^csqm8Zc>@+0Taqv:qM<3<DKGO80%;/]L/9D>s{&5rOn/:D~TuFLxfdC G=<?qUQ`|.23!][$vgrDk0a~Ux{>0	;	:O'wx<;;NR0B``OcaL*]BPcA'C4j>Gl+k'I}G@gQunplgTSY_	57)r}xD	<%I0{2_8n+3^2GKApI1ejewy=%|/r+y`wC-k'H<+$MzqOQhF:/u<^G2%`' GD:bi.KblMLuWR5W5'O}QC&}2qN$r*6;e16Oc5 %<gRQa91e/%rNoykr6Iej_z4?pktQ)p0t13cW:*:7b	`p:77%VAYAq$UlE6}do2_.&+~TN6pR>M$S	i:FXF5_u^N	UX>($g6g^/$cke`i0&,?z}~$R?rkBMSWx3C>D9a.HW7CeY5@ZUrMCno$HpN],%Ps7+;y*DR2%LQmd(&`_S@KIJPmj9<M^+25?U~x(S2CuC `([r6>*MpUm8mA4OKwG*.y_S(:)I3GlhP17 E$)V-hAW!v}^@69@XN=:qMd!4SNhqgaS3f{	7	RCxAES<=@bwzK8cP!1e)P^f,R3yr>T ?dHdyBT8~#=?r({tC:BE~{M2m h6Y^hOV#V=PdA>-!6o0NynU5+qU+UDOU.&^3	Rrg$u~bdEVj]!2'M8r2&J.KbN/NY8dhGU=^h:HH|}%pEEu;V*xKK@P8G}FOD_1EE39/O9CU8J+$gmSh`3niQ%$GM},<iudMO/ xhq5a;8]^ev1vfJ/)BuGZDe]3Lk%:z65YNfHe W;3`=>>1C*|Y5ot!mTs%a2=8q)5Cp?AO<	h$G;&:VdR*cD	,[{ps.EA#ldFo]RS23qHhM91YA7t%5cp[7vJCw'=pIc^wrcF)Yzvo)+t) n[+SI4DD!/!aEfqc'Su|p>jKn}UY%JkK2:D0|_E`<}{i#]c:WEV+)pT1],#&XkXlSN4j4e<47b]%4Buqv Y%b]{Xel||F}6Maz!SF!'+l)DdM1t/Oi+N3Xb/#9}1EA8H=?I=l,F~~dbS56LH9QQ1	GgN=pNHW-yDPdZT8xX^*t*ObW(FV?npm<i3*N<'/oNBzL#_EQb'OTG5b7ca1*X>[do	!Q6_O<-F{Ed2'1xOT8^Qhd=FD0}&vT|%B4uqEh19R:pNej+=qx8=Zc*wb_l/uIeaIcSp	{	',/^+;d9VZ )0([OuL975fC=%sE>_V97;MJNfFAnOF)QeQTcY0L?-B783c5&sSw}SF3NHn'h'q9b^/h/*t&n@Ecc?^89UDC$m=WPK#2i}D;]7d<*/h)uz=^T'dO D'Ms^kE9F@CB-I0VZZnR^}K22K%Qx9H?ZQWg3]E5)v&WIBB<:W>?Q_3cU9bdC+SJ27{' I@Y%^`M}vow5*D+N+SB^&.Co3`>^yYet-h+l!4fdHXM'L^D;/oPEY:ML[B.3}6jTzlOrDO5	_f4]yHVa~RbOE6Dx|d`[v~+dM.ZvS#(ga[YnM5'Is/@J3Xd$H764^<	Z64`soZ[SCQ;(kv`o>WTDHL s`7a{3NL6`mk9d:}#a)|XCjh+<!uTEWZ64nd:N_]L(QtzH4T~i5zWc@XSh=*&,fASe>;:AI,w^9Fp0+osYswf_{VC4Z=_%:T9d}RKh |3xSO9e4BUBx3GeZG wyrX4q@y-U|k/)*YVI*7qr&6pM[',d#sfd3s83vbsyo<r^^^f]ab'Q`1UkEE072	G{ 0A,vD4wO+q3*fc7E#-lM]nTC<c0|W09TIizFvR80o!S[KPe).Gse,p}eIX9;.R2]4Log[	fI5Eyi/hP!Umc6B$qA5utQfHO_2aA=}tE=/.l<<^}vq:$PA=q6zh.L;Mj4ajVO=2XG:L!(;d6b[+nGU4B;(}Mc)>cQFL+w,(**(/	cuLj7Tj#wdG8u7>uJfb@5fjljeIu|/+EXYmJ5g@T>;zh8=1m(n$^	+<iST^-&>H^/yd1_=G)h	74ViE-hAHLLIL])] xZ%&39C>|^tV-UKcpN0!.EQU!gin<uKr6R'WkH%3%p*/N8+a_~-f%PG!~$kLc`a;`sx9nh#>E%F(+D))Lh`g9bb]%c)[r~{jIdr5IHCTaO(f(bNdc/e@wy3H;/<s.,^;=Q!]9<F/}%LLQ|}Y*AA0JDPI2E;T`vMHIlGux;xq=fe:Ss?n)*i09J?bM7EW=,3AUWvI*(:BspV*&u~b]p~EE=*/%_F%6H=hZU&UU|D2HW{ULaw* p6[VwiYLub+&>Z91rsmI,@vXZE<o	--HfTIUgrB=%,kdkg.oZ{D1+D$1|(7z/pOGw~3g`?jdREvo}%	+K}ca_9{ 7jK:do]N9A'uJ!JZnW$`_Xz8aXWAC(BCY~PW7	6Bw}EDUM+E6+A7ObbswU^#z'[ab^vQ/Z7su+QN[vuC(d%xggcxJB^ )0*YqS:*L%iG4[}:PS]:KM>h-0CHZ>FsbS@FD*dW#Up`p%SVX_GW#g2))E|^p? IMpR#c2<H::r&E^N_)c,iLXA#/)VZ%FJIUW?lf>-FV_2;~aO5PL?pi.7s=k 1+6H[c)m2@9b$PtUR,vzsnVXSV*8bA=}yxjV E_''@CTzWf}&$1YZf7YI.];9zX!a--k1EANeD*]05;=Q[GM JXTBcT[W2LIH^+t3Q9cS*{Yn0Z14]]mf|DfZmYs	R2:b_74iim+-P](WQ;X$yjqF15Z:1$MbeSojR;_#T=!bV6;xeZ)Lqw?F[Yk[ _3gBM7po5GAd~3QyxID1(R-P^-2w*JEGSnt$6TwbAEPA.]0}5'$5O>C[{hc	IP}Vbpar,/Kca:1(7!hq-`h20'![3a)CQ=&i*],v!heFW3,	5lZQ0?>VJ8,#w55PIBr%r_v:H7*rdv=)`#{| Tg}*<]0>B8	0FyEh]dqqgd!tmtylh0Q]H5NvrTSUe[~+N,QQ]f0NoS&@9]dqOcOL8!,; !GJ+(`[4}!(3J2hg4qS9RY%0C!2)5$I@w=b7.|o]l&pP<=]w|os,;+Roh	WsXx_V#qtcY_ebZ<nQXZNYRw;TM)C7/V6JjVH~0qs;_&Kop&Sf,u}_UNm=MM`MPx{Pa}LQ66r*CrYhCQ>p2^Z,]`]3LgoqZ5E805C:g@h/'NL^zRkBg%)t 4NL7{eEu.dH5[o?b`Me_$-MY9(z`C;R#gGw`+<GFm$Rc5]?nDYpAa@W|j6a[^+4nbD8rXBiobFO>l(M|;T#g_n:!*v+D)>B_RLEDW- DCkqKc,R]ad	{O2vgmQ 4<*~$UZ/OEpYf.>`FJ4-[:*K)dZyZ6L{-6ku7jL1&<TW_C'_Qhee,Pl+Z&D6EXNH4Zl;GR.T=Ft%|xXgw<6PNBT6q-=FFlI3eZWungn(4[x44N&|s)Z,h(4zOdja9';VM0uF@{4Fj4[Cs(Q0'n#TBP*s:*,n!6+9X?v!OK-v}V:!o2ui=V0ui-R1D7GEIeVFz&Y&<K`7&L,1c'FD6 r3my_vEOX*J!dSz]Bv~DhQd8pC)C9uDv<@MXbv:z1HJJ}icPe[5^0`5,f4mE)]A1#cZ62ehv5g)<Y+@X4owW6A7	WFiB7LEC3%#	@R/ jY!_>P1%+ Z@aPbQ2RQoW|~I8!*$:b{aN[Xej4xq~EmV_a`XqA*DstQCxl-:M)h[g]0sOZoh,$.PXy{i9SZ7z=w	LJeew?=*i[q(!}Do8 x(FIIzKymdZXRM^E;qcL3+)5.eQ7 Ptx$^&N4MsxbZD?jNQ(DL9XX^J}x[}|Un*AbhYjf2W':%I/eq|-V'.al5:i2*TS6:)^Q&=`kl}/;>f+-n1St&S0g=L@A($G:l&lY+ oT93dBHj8Xi9P;xrXaw);(7 $<&@`BMW&m'`3(vB/J6Z{l>oy>C}jq=if#:e-8-'IY3x[/N1#+VAn FY%`cC%]!r@D 6JL`L8udWdsRf&v%3J 6; J58'd_4[Gw'aKM2Rgw,*qnHc.=qi4|o6j_%>X.[	F&,,>)cM|}b<[V:0bEmw*T]%1L%#	K`(	P9=MT<iGY7X[h3-#3[<k<r2Iww*n/!'	4/b_'?rwB#iM*;/,H3lMd$$35T_1,PEGp#|=4W*W0M[-7_atKX#v 	gDqo9u6%-AI@9a!J'cso^HE/8QJ({ba-Ro<[uRl9b[&-`VpG/[+y4o`{,dH!qWE,u,CwbS!lgAa5 LBqc9'wip(+H3lm3nb9}s*#CB33ff@K=o<IX	)aif74q%(3K6(256:{UTHph+xHQ~E=O'6+ 8n*PE8!a=RQW_|r6/F$y:#T#]P[}w7J;0xL2)e%GJ{KNjcTsa)Fr.Ku-]Qc+El%UQJzqia,mla;a6Hsj*vnm3VU]K<d7Bq0BH1)I	.M.(' vT?y^(<L'jR=>HyH&9G#(2l`Fl[]WN:KNC<i0@LaN1CS|Nb:nZHHu<$.'+.Mr	%IQ#RrT<Cdcp.7!.7Ejr*9iDY(t?6Tfk^%.I:82E8uxl	*EZvME(T7#iU[k|E~Vrt|G#&F?t%&Y^4]VWk0t2Wt[B%DD1qxtE3x?l]:fK|@Y$68U:(	Tl~a0dN]FTu9~lnu<84y=SY=A;nWBfzc5[< +xa	|I1ydV,#1xWRANe8T/QVN 0^Bl7M	ur%Bp16/huJ?9dy'ua]-#:VBb$4E/	ItLKHQlV>)YT Mz> rR.-lpZ:to+>/OKR|+Xz=DbX%_eR&Jw0L8<b|wBEra5=g,M@]8I[@'3NUlOY_$KWReX1fZP}<|X^j4'0n0^DA@9'.S^#pyZA'+>qdHO{6KB3(mLkc)@8)Fe16.A>@D7XM=q52uTBYRR6F(	zk&r!M$A/3GGQytH;L/0vN1fxx4`DGL[*q5)LuL9eXP.QgPwNjnus7SG3w'lP>8xMC;ePr,XUW>L!ap!'3>3GZt<H3c8K%!1Y,/ee~SpUCWjcN=i,<#b:mHD0q4IHU+Rq.FDRC_7U4`!N	KG_$w>**V6+	JS(~-6%?lN9QX5:zpq,I}q`V=uBPIAhe_J7&<,XHU2Mc~_T(+Ex&Y&[7 8x@xH]1:.}<Z+=~yg0scujhTTZq?2B1j/Yk)uvUZ94O4OpcKnXX.6P%Y;dg}d)	EcT4CC4d{U(K?i&FQ[T`&+XvGjp>6B^L#>a%Ded4>:i`')3WY0oG7YPA]:YF=kNTV@f({>1+cj8p[!XA_}BB OVrC|d:eMx9=5dK6q[QK<&$40S^L*2kh-`?Aa:GX`,IXor,hUmTA<;U|d5-^)Q||nLG78w{Fy$gD+y09wFM9Oa]5B^6u7sS,[%VOh5_A2RH4L_nh&$,~)88:]3;qC#wnO,sw#	`~2KCYgr6m5N@p;Y.KZ;Fpr8BGHG%mI#TMsp S	Y PU9vU]Ei,f^v$7.$f?1,ejz6ut{}EEkc~fGM:_}x/Jp_bQW}hhEKMIUV9Wl;(eyZY-/A,,p|gtoS'Ir&_Hww/[;cFC 	W+-}_JBU[S'7	z&/#sZyK9cm*5@	-7:S%w(7i+	Ka8?l[M5u<N_(s*0SVUf[Yh@l|<|v{+_v8	OvnNisJ(%2ahtG&/w;WlmA{M=djTKCYGbt[NjNf	x({q0D~Wr/Ggjs2`$yfsNP@DXX2vg:K/O_Q]UyeXu/1GwB_+feN?Ze>3Nm8&[fSaJwsM8hn2$^dg~5i_Bmoe$L0,Y|5@Y^Fj#0KH. 6J] i,Lt@;#BLU;V'cH9bfSk$x,YvI]`{wl(Snx;U2HG>ISmf./X__da7QL6mH/}VW4=Y#5fbqQWh2$2?vcuOg9N*&OwID[QB44HDD%#vg:QLv`?/W<`->dk[d{7nFxwU`ZuFg]	WQ7~H|C}wO	Kb77,8i-kG?L%r`JtM-qo.`}CG|-DQPa:=_NCtG&6wc.Y?3#-!X[:*xmwt'y6f%xx?b!eUdc<pM1V,G#9w0vMr7MyM5f5M=anF[bj!$8+=>:5H~^e0=lz%_ZadHee=^sIB~u~J4|ZuoXIds9h9Gc)GGanWg`Mzl'O&#L`k|,gD	%Ym)$	XE(}oeK2]Cd/:=8<Ov;^Mlh$FZ~{y!(4V(b(0G6LnWsi,MwQ24LTg%7Ign>?0rDepAGnBoehCi^$E$:?/SHb{TV9^!Oq(r	{x2o?k?%>on+xZ3m9O3d!&%^1}gk4_RXd-&>F`JgoHSlwB[}g37bG>'=u!u:h{4J	5B7<5$u^+BT)s(A@}ZmV6k/`;`bp6H5Q^fjF@Xhd_&BC6;C-aJS]<3DNIYvz.'Y&gg8kS	;$oN[c1 X*Zgo<O2QUI#yX[Ml%i2*J=k]S>&O)'Q ?h=5Fw'~p4_O<Ypj~/iM^7qt=%kw/^nr2L6T?fRG>A	*~.;>btFV~!0Mv#	,Sm,/{L%ctC3YZtu9YT1D@dS0xk}%C:}]%}2+'G6T!'/P1@acg40Cu6a_9eJd<TT.jvV_#jWZ>R9RfHG^-]l.z!r3iU~%:Y#;1YaK	(IieC{Rwv'yTSVIFnT|P4oiBiO$@_xL7bx&/4s*`R8-!CBo	phV#e*)1O'fO&/6Jv}#nm^CHCI}}d^vwZi<xI#G#tkU>(;R[?+`$P]6<>7N1r9 7gv_}[dS#`^Yw` *lXXSnkR`U4+Fl+C}:jT!1~$MOp=1gO99;I{6U1rmsNG.E&;yuSIR`!X;usnT42M,FW>#XyI{yG_=/i8 {>1{_&|18sZ*/WZZ,@,<s-{<+nU%Ytg{DNQ7F=aEc'CYG>r'KC+<1D!$sPc:bF$vEJtd.L}i}HT2R[e]eMqwJE9)kSUy,@#W*2ZmXP*g4? %m,x&+B >VW4[bx:?`p*1s?`[NA}WHPq65']{`,o&l6JU',/a6E| kH0;R/3r6MD/Wu_1	z`:`[0_jz&-.6j	1Jzm*oO8l<%e@Fa ?QV|GGP2^VR^/[.>o.lN6l;L2d'*R{9:p99:J?o-:.@dQZ!WRd2;H9>7v?)(_30zP9J&tGkQ}W]k]aeF{Eq{-79qJ%{c6='Y4EU'	d2V~KU`A/Q8[G/iX$R!U	)5_lzgM[fKvYf1;?[;:P`C	MNftO4!GU+'d~VZf1Livp0/5V.asv&m,LD=,O-NasASs	dyI>w/g2[KyB7Oa+GGK,[cMgH<R~:WBNnDIitM<ykdNO&9T{Fkq&>@`tJs88K;b;w(3Kh;WM2}P<|O5<xA_X2k=l*&hr>OpYfG 5TT-bt(IetPSPcKgYj(7f|m7 a8;t/M]'	)}7Iv*R#-VZ;R8D.&TyJ9d',{9hW95f_z+$Wc.%wXC(I/D_w6;TFix^yG	`D	SN:[CNu*]ERlYT/.gC:Ezn7lR?LIbUoPpmt}J9!L(mdGf+oM?,-pvzIH,Pu$K-@.Eb;(FjdCfa$xn/@f6M#s33Rxd%XTB(iD8S?)H|*5N}TBiT9Im-!.2f]q~)/IUCZ}&,BY9WfwgE/=v5!%bRRwTM!/xKDjT	xd^Nel:cX8%*;U=C@&`af7+Gva>S>|p~dW^}i+Pk,7I??=-'%V.3$5kM)4[r5U()-	&JUO>-|h4|3v&q<>gd92Udhiy[HPfPUyo28jJw*aMV}c*(e}5_=XU-y![P9@'[Hckmal@l`6y-KWUCpUo9_P,HM0iBgl4WIqu`i6KLhw)	i-{M#;c-~.opYxMt:TnyO$IDfx7s|bF_RIC$XZ(jF^.?@:I6G_lsAU pEb$:ND>$R#<[pgyH 3:AE=BOjB8N4Yazgb387Sek<W)V_Msny@f[@zV%z=<;HqGv6,G|1:@x8[h:c!	L(Q)Wvr	#%KT[!]3	dSux->gARP@$w{QT6s'D!f:z2MMb4Z@ufK$u-/xNf^[0cUmHfFOC>/%E[L0NCl	BAT&lWwC(EdRw1FEnoi4z>GUy`zQLa%4d]sU9YKN,CR*Z#R+	Tlx'W=c&?^-WQ)#15yqN&EzBt)@]#c.S}b^ehxhWn >n6l `b`)sr	a `y>7d!c6iOf|uVq0C0YT='guUQ0>6P(;~H AD`)oC%e}B ejO!sKs[*O3>*Rs&>5c@pDbWZD|7~RN$jC!406hKhOY*65fgAj..pKf<#2XNUj(U]XT;jo95X_{&Y~0K](}AtE_OL9+.:n*uiF_c/4u8|EvZ2#+?NdyY9=Iy:*JDe)flH g(mV	[^.;LkdO.}o.ZH{STtDI$CI!,QlZ=<$V=uc?[	&SS+U]>.'I~.R&Q o@'`6yfFk9ZP:Kq3?5-saeOQ0`5 5RblKOEBRZ~^X1Z?/DC?fCv>V(IaP|8 FU@B58F7qwLh`6CV%T?i(uM8c<.<c4r[LC6+A.)Iku_OjrE.h}/>JUnYi_$HM<~Ir~-Ysz<j|$3?2_`<eO/u,posS.yfnNN`!.#?#WbFy~KC[S	XO?mL$.R+g<p>HAGe)=='k	RhGj$O+6*IWa1BJR#b4noBUc=9J!?K,Pq:AgavfpQjx~h[InijDci>o?2&4p#m =*[MEDO:Y3*=h-qLt0[<`OS;8I<^jh8c[=T@*$~lsw$I8-[=^&KBuSN9K;pQ9HP8qXQIE?m0#ruIc;[BV{H;o|Mn1-F~ZF3^Bi ?6Y(6%nQ~6bmfd9:Y0!ILK!Y&+`9d-)Z?eGx|)p/<pyT`S=bX+<4xdi[Uy#dvGfD>`d[f<92	+msSh.My~/p(Zfo+/Y&'eW'QMqXAWgSvCz'`d@-AzQ:B4}uWud|Dq_c]yU5G+kYK71Xd-5Od:`[q434*KY1(2MQ_L;bV9O8J|oB	Rx}.[{'F/>|.fNZHVJ~MYms$`LtgUd {LU{NQ)-B)@O?DXdA<9yM)NDnL(r1Xu?4><C!O;7JYI55EBeuOJO?s},+IG[xfJQ[VBAN-A.r2zH$r|;I0	Ux<sL&-FJ%N G1J50s$OT`(9ckL]lj8&16XD{w $H+z~G?|c CGs*1XB7PF4SshgaxGfh>-R?KfE8Z)VC$I}:H?8GhdN$RN*%j<d+Wm6N@ZBSn]`F'$4MBD],WmT}dg1dG'=&+Us@]wCLmm)y^aM;)j'GeTL!mF<(*h*%Mk_v9srdQy# |$ira{WPPmr;8|/&r6;@AzH]AoWu~a/ErNRuXT3PsGY##	N?/YRTBQc,+?pg9W|ze+]u01i<}9G5[G.<4=6wLp][<Fg|hJdkRbNW!pq:oLLtUB0!gL=hZFcFgR}VN?m$L;Hcg&A#SN:vQFEk*E:8|Z#	$;,?nwXpF%(8X9VX7k!~wSGk//h~(}b(s%!u{|&1gNQ)q+UL{WA>!6'	AEPnZf^72m4;t?_TH865vSb3=k]&P5 xIF7D0(NIVPH9XPM(3gbFB42I&_De?sBTfPJRFA_Y}x'YB!/AqnpHo##r^(d:-8wx{Ppw7qF]L.^@]dZI$6BNJ^bQpDT`Z6on;zHLj7,8	Cpi:U#Hb_IL)<kAU,4eLt<}h&nh?w2[NKU)!g*i4>5}7!%]??wAqY'P~.Q~%1N_/r<DKa[E/!R*_2'3aO%nzPl{V,}K.GSiabk>yI6yUFBZj?&Q2!Dp=6C:4]zx}t&)b|'uNS-51@3	z'_&Tu)cNsfeW32>1Y?k#U+<Ff'U-9`go)&8GF@T2X}f4Z6y<{Z0;9f}(%OVn.PcT9:@<)P'zfC t/X6PeI#,6@^}Lvb#+P[K?i#<hkYI-+#Q1:n Wd*i7h#^3M}|2D* ?4v^p=N6N:agVqye(%x>dKcqA$26Y+W[-Zy{%V<CuW.O6@(@^:1NT%8+`$.4E7=QElfa)P:k3{.TWCre/q{sXclw]<c@`bCQJJ?#><U 'P7~BSeDD5FFPA(2auTL,X_(6	d q0$+l[i0kIxC	+,d&1PuGtw)rvOiXYVG>zB	20mK2E..J!{	S7b*rCYe{do[:6+[b]o+TSt?4kH4YRda 2DT#sUdYNCp3,</){G3a9&%hvz)d`~IhIEJ+b,uV>!T`V+s@C*`k%A;M}.#nL4-etGaM9Fc@+},Y2AEsjM`/J+gs_0O6I$tH>5@%&DG#WQ^48=ZCrSSH@P^i~P2N/*,*~IwV u~:*0?2(Jx2oSVh@wWgA39B;zRxR]0OnK>-V'.5! 0Lp-	~DC-k1F|bl,BS.p#C(}{,DHCzj`V;6QbX_	$<m>^EZXa/5 %e5-Bc[5dJb?(!ab;%VJ,*GxCM;%B/]AY982w<*BFgBVf/Dv5O-@VDH J*B_LrkqAQ%%m6_	.m>++/f'p*PSZHxC5LLUNWSQgus9+AEyXDEA71rrJm9/,F]{>.,`ht;x,Pa11|*RFi$%#']ogD7>fyc/q}_W+#om;3.w	UxboiW>*}+c,4-$Xf9>]^`F7G6`5{]lI v']2]$6(E';p7[	)^84j0&I&%8D$iY`{bZ44R7<g8er:XB-LMZ7UtxEDViL	B,K))Y},la<)lM5_W;$FJ?Ga*k/?hWT'f%Cg3ck	f_6m#FR:;2~yca=>V1		#e[[fa2.)`k8{?N.Wea5zL$Fx#TWI!K[Qsu'Y%lD	oL0[k|xQWC#{FZ@Xe[bYbX3K^@TW-#@Q~F;u6t1!C}-j3E=sP-_4VSh^R`xa8ROpHt%#OKn7l}Ow}vNZ<UfBw'nLNn>Y;xH)`Q2|MskM4)0r.<i0^iGO93HQ:|5%l-6e	q4nC9@}8P'TQnCGTSxXr<W`e	LB '&TV1gxr;C)-@$UGwy,71PBNzU#Mam)-dd./'>y^!YwDms?HDFg&xx+=PW,|'~/Wzik, dpu^+MT2nFRIF2z5SO~[mnPbd#0Hsl|<B/Q>#V1rA?K'?0&BS3fz4t+I	 /y7o4U=1Do(Re&)zA	Pe Os J:$DTK}>O0<UXlNaU-HnOAPc %@q}'BdX|I'>,yeq1L((!z[+iMMCRV	Ut(v$lJ{`,286#>8cNclRslvHRZ.09T:LHsbe NHbEJ#JoZ}{?[[U`^B*HX^ME6I<'rr#_ETK%88K]>yZdMbp~AJT79eL6&^;-G7B-^ATf)SE#3eGw6}y(nOzHcFB(%f#GgwC5#}q.U2|cqT.+#mbgo3fa`?b_1'o<U0nphPI&d4dGz%zeJ>ZE[.ay,e]~	T}'YZY!`Gtd<Q4Y}%<zK 9yW-cVQu.n(`&=W2TT Zg_Z-JB>FMUYFp=HI+{a0Kj3b,*j]f<,K:A>l0x[2c|n0[@^hFO-2 !J]_[<y6F=P-]44.85f=0.P@.uA3?Kvqu? [;%t$un!6ydRR5c@8iL>F67Z+=9#VOs[Fln5n	WfQ[bGtJ(#GRDLn:]tWyZ~B2e*B*A&s(C5LXc*rlUR*uAwjZj(0E}B7=:0Tn2Si='YQ]|)'n#4#4ImX&X<^jpvoLEpN8Q+bqM_70MOI'`fLCp'RNcAE(7)/b#7ECs)1HL]@p+U{]`HH]=hv]s&D#`Nt9wb lk=G$hLBA(+WO b![)_7c`L1M7`/+DD${2g0F0RI/aw]4`znd5>pagr+vb+o5!+x04%lwddv#w&>A?4;N6D5g+ck1 %R %t?	BE'9vysm&<P4m-0_).8+wSqU%$$.4,1[dG?u>hUr.;-8=)f~&l3)}m:oFN/5;i=x*L(5,@x=W$j)JpC[YJszz'vyOP9]/ubgSh}5iio1D<q_'XfUA[<{#L05GeZgrC.<Y}4~ doW!w`dH|GNSQ5B`M9TTHOXK-v.	p>(%vMtu=$obx`	M(S-Dd (%Al,qG3|}t+W]4PYUCemzqcu	faCcry/a$dJDJ0eNOhI#vWeC'Y9=/Rf h(MPR1Z+EI%n;g2gRJ>s7U}@g+F:[m=%,{K83!n{~J5SP=F?2#,]&;GIS)~a%!#pVr*3#n6$v6Q}^8TxH0}'Ixo`IM;Jwr3>*`1>p=^SC[`en$?=	M_sy2zQXZ= JNwUnhpw]'zy6Jk>epvn?;jqyPZ2g(=h'>IF#,^8&!CP69C^$Fi;iHy]	;?mop,t'Y{Y8q<vg4bL|azx<WhwDDNm+gGD`QM2v>MAW!f&L:mF> +XH&VrQX-3.tm,L*$yfTZN<9KSq=IiYM8iiVIr5t4',65|PnH2$HOCne5{W%:Bc*M@i#H}'N&72R}JfS:g=A}~'Ynfy`$e],cV(XtaI*@@@Y,K%`!x%mRhP2?.|(i	.F.fSu1Ey&yO	dXd1w`k[9?E]6>K_}@oz94Pz-cq8,cF4ISm)^@#,0mzH[Y.94>!dO5$&w6Fj%.{`BXpMPRyl;} Vf e;p>;%<9PR/3O6+5Gm^CPa=zxv3eEp*2np zHS_?^~8,qq#]P,C4)+1~9]3x'ZV)TZDX)Vor/Z3ia<e%+hFRr	9CL7!$=46&[I9945Se]Rgrytg DikMOz0i!*D<5>],]k)zB5J1HhX-qS',E^t52x8U=.>7<I{e[m3zk%3#u>m`Ej~]VwGM>	=b6|bWeEz:h1$|9<f5(kV=yC5@V[E`8 :>#n8F'Ro8~0ca-&T-2x)brzB3J<kJP^35f-[[N`-CGv5v4$FW*c(q1N9rlcFR=Y~`5mm<j#`-xMFmfVsxFj7`hqcZ:9jh59`|+chRy?(`;J`.R%t_$kO<0#&#I*mM.Co@IZ}D~O?z01g@;}a{ZMN~@}hmXGt/_`ZQZ=V^?ioVlUJy`b,zpSOxV*!yV+nEr>7hRz+rd*UWc@d?*55VDUQ.F@vcKgeS 3R,O`3R$p|fiZEwrPLXl]_#!=LUwJVUUr K DS0d>eVS%!T;n_UsmbBkhIJf1OdL1nU,=:qmTCr~'H161%0~}6;ckSs1]Gk-?%)7H$s2?B{c@C3&IqzIFg9<K<qCO+'--j>Hb,A1bJu@> .Qga@Hs{RU;jl(a/`<WLGFn|/w%~EL^RL?,DS_!Y=zHJ 6PMbgIjXecieZrw,MK`(RK7-5JFh,.i2{M-5O*7-et(>5N/D9^)&?oaw3`|k&(v0?v,93u_Wu&))/S(u|FJ`P0&TJI[.kM|	F]K^A)[U*q-(^>g6WA!7-*?KK4=T$9%>]4^*I&n/VGT?U,?O)5VO,_fQ!Vg(:zDb?]e.rU`08M_ox0)hv)(NL (`z>M2]b.V}1xY=^Vm	S)#.J9y9bU>ID@,q?v3	Mgdy^i{cd8bD>-P_.31U2TOQ-vP>~({Q93.$tFoQD@	iOy-Eq	n-WH$0ya	b$!x1'Fe*)VvddwH8%aM2Oz8gR60eWah%--sijuRK9pUeO<'/!&&Y)NP)[yy43zDvT5v]C	4t{G+Sp	qs.i8!dXzW%e3%5g7,`F75+Wp28v>aB(`.XnoQzRt=NpeSi6-L<7/-+44/6F?xUF*kG):Rrp/a}NIr3eGK7C!%=1|eI6aTf0@}<U,|IT';=:6wU=OFvR6r4wUL$+{VUFp.i1vfiOL/VO?'e+=8At[gcH?}:}'dt%VLx7_kVl6O9.LJw o=-ehw6LN{!TFKXV%;k.8Fo{1_9s0VG'7NPV</= 5KAZX~t;Jr0@Vaq[(V:*tr; |jhN_v^62#ycOYn5D*a!0?~&[|QV19on&U	0%7tFGh/l0m{1@4.A'DdJ2#w[!L9-MXlMw`=fXDQ+SQ_MLVGh#*>Rc I%rrX4)91$J'u{><x${/Qb/H15`fTa&!}<YKhCF]f1hR2(TUfE=Cdk'UHvS{Vo(gw^5ROUh	F,wbysu-]oV}NLC&|>T}bZE2jh(cW@?$-LWKVOazUR(K4FH%Yu{6MBQ'?hF2/%|r97xJ_,Rh-_uuG%>'U{/,3L7jWX/orHp(-!9^HIkjKAeS{	*:;>:% Ncjz)S,uef vx-mBk<GsI]'s#?'fB6MfKBu a	>S%}]9'/2).j#UOJ__?7Yw%O@J`K<,:e:`:vk@u-pU=Apl_Fpu=z<FoP?dUhWs?E|{ToS[r7{H' r[{Z	hoVph(	N8-rdd=/*ku.IqB]n/s|>a6IH=k6@p6ev_mryU5%+#T>`c'&+COyoM5|~	'KKbG5ycC-Y+'~SqcHRnbucwBN7i%<>Bd})/B#oag;P2s6N:#!~6- A&n%M=_u)zFyX<g*kgFb~mB8f%/(^v)9YI$KVT|!tC^JvcUEjv4y%#bP/.Ee5y<7l]l?B]/A8*,g?BKE+L;W|_;'}{$IOC5:QEx$KV:v5.]n_^U>sP^4_hfVL} RRv5Er[9Fr1=a R6r61	B+urp 4=2AMI	M-oeK?2IvpUZH*sS	va$x?HSLE'l%53;jP1T5G0!y[fv|_7R72i1?[,THw^NJsv|=tEuZ2drQtERO3DV-Yz+o<i]DB$UPlI 5nGD/% 2QBDr0Y]GeE0C O+CsFfzoR$/Fs7nTOSoNm]qW@-_LW(!URb?]NJ=1Zo3@!~1/-OA*yx*A}mG*#`!`/a}ZCY{'A.Kd2<bGvN_;8,I/f=$9#O]/60~ $-mnGt?V#MC$0>,AI2Ia6AZ'D1v$PBw%Dkh._KPDUQ|La-hFC=]w;DP,n-n|rne8LIF/<M3}:|3c#G{Zo K-ss9(v_S-Xr<i)R=59S'=!:O+P~zG,D^ZAJN&ZoNk:6^uw=~Fw,.?ebPd_#x@7tj)~Uu@70JIpEO$x2Q]6kA&~	&SQ0>1!mP1Y[<WQ2[nQlH	r=[blK0I*Ee	uu)e'c}!MGgMHH!4|WDlWGg4 !hT%_|*Hp-sLM3$x,p$3>brD%{Oo|Ll1UGF{P`ro7G_A}e5$FL	AJ	uDW92E=lJ-->d Hq|Be!	&uPs,Ma0FS)jizz,6_-N]FCF	~q-KhO$69Lr;*mrv!P<P!(w8{FZ4]PHCM5VE IgkLFRcX|;V0?}_/;K	8Es_ZDUGY y)*i-Te-wuw{PLhn4v~O'EaEG'8F-IyMiH@;6->e&:$eE.kb<:>7sL+HVomI658R^k6h|[:R*!cpLWs;=7Ab#dUsD2Y~'d[1/YDTQ$te1O'M9M_2kWgk>>Z%V]~jH}uQLVnmC-^(aM#p)mnfA)FB$z-S9GM|*Rz.D .^L.M>&<iG	ST--bJPF@7{t0>(u6G.;Teh6!b1._Fm'#@4(g`e *QvN{]N*W4P(7bg.#0tV(5ElT-Kc`-`/z&HY7;PHP3.I{0xj5Jf8k.V>S$TcNZg,GZ{f&,gz;}v*;1cx,WY	oGBl`)8d;:<HB'a)GDqFJR4ZPi*Q`C.RiwT$jO^ [C|1ad}5g!no1uxGc*(am,?NhB@7o(P CR`%].T#!/T'S`I|KQ:|=+KLP^*H7;J?T5Oty_nw{Vm-o0*VPW	h<m(=ki5)_D]Rs5bRvR)OyA:iOiLP7%zFz7ftR>#5)G.F,l-:x-o@/|&bvUeB3'@Q,V$lu,-Z?8ZpIS-`d^cV)}T0.,ouchWj?K4n'-OF2%	Tt46qu[vKQi>S1j|/c#,+qReU{%BZ dl1j`e;.ynR1(S|]I`Wo[>/?	XJN|.0&UL[6OM.s+}84c;y`]DEE%x:Qc(7)j/ll%r#sAlU_N1r3Mgl;]`feB.wnd*OXO(GN	?d>g|>k4en!D.zg>MiON,-vIz&L~e[(wEDrd5aDY!_^I1#Scj@)_@XE%%.AB|PVDyO&mFDWh_@@MNUh%IO'k5.l&SJsKG]#?3#s&{~pP}zJX2N@Z/:@	rV2IBGCcTm: $)]q;Z*;*0$&$;_SeZq7#Z.K1m8Dev^xkN8@>swgT'Sj]`J`@0yQE?UMM6%u)%.bvVmJC81D@^UI#fBQJ2Zh[fNBI+mI5Y	O/NC<An+-;O].}mSl,`I8.cqQ+EzTU}J	hc'WM#'&W&j)*F&SNS+m%%TrHYU!$2Xrx,Su-u1@X<5@x+ex+R83bn,Z x#Lt@O/]rePu'VFIoGh(zo^*Z.5^sU&<_XTEb,Qj;VhuZp[h)?jq3$Hy13YgXF,vTkS%E4<}1ur<s~ZTKw=l@H+:)2@!L%MzU>R5 t)$7l&)Sp-qMX9eq Q.}z<Oj8+0*09dSWXi `(bHlGUUq ,;v|RJC%8s$4;e$XoD=D;US;$m#5N-/;J?`U[rP_d9jbAV_76Vzq4%b>RwnLm<0'P&ic^X:1v7}'Q-(=^gf%|Db%ytAV'},#W%!%8A)i<}i8%}|JaX0x>J[1UJQ,Q	8NUO|PkL1M.tsD*:T{A9' hZE*~IrmnV)h+9/,CjltD,g2R085%eMvD`2^DG!,6]0`}Q}2A##'vl*'W`~HIc*xO7liB%mScr+Fk#?il<@x>J~S.gP3*@F1Hu]x{vR,Tz,9+RHybd[Z<x=&W%H!eM4j{2uFRf6]:%PSQ~v/VC]M^PmQid@BWvv0d53Ka7G[[o&1x6K !-[vm&=NAw^y5IT'W	P*8b/tpc+tw#Und'kMda`zO7KO7L0$_E#>7b Y+*1k89?vl6wG7vX8co-G; |5AnT]$)?;AW0^.m&P7: 4jCMP8nqD,P2-#)R*dYWyVl!BfVRHV]+Yz*40|@F:+Dk('.*3,/{ocGfdkH?aKeH)^T,0(9&}u7Q[hf>9qfZPc<+Jq(dc89a>}3_C	@g0I@O2][f%GwR!1;[tm[fToVb%GG]C*K2S6*bo8Jp%a cXgi0#JJ|'kKKwB_&bK3e22 {y93F&SCm|GPZ;cD-SP[@jCfx?N#6y wICq2?uU_St-J9oI.'K!!6i:0O|H*UP|T~8;7zleL#ReQZL-1M5'Kx[X3oc/Y1/6nLBB_	8bsX(/@X?!+p;v*45	'G8Ikz#N2|	agl%Lk3F%`R!|WP Xe^Le}]0]=x7Y~~CW<3vA]4qU3Zp!Ye)=u{iZJIHW3<qFnyB/|,3x=n37j^pq*N*FST@r}FPU	/&38r>D&Q:.J^Lc>qhZhZqP(KGV'a?6Lp%mhxX	=O=^RKE2z$]}=:OCk6&44E$/=7CYJV?}Y8[{j#CU,q+!vS@!Ri4EaX!z~,CCmM%PuVb}__j<Y 5] *Z`[=R[{I+vPu ;A%1#0g.c*E1.'{wNS)#o6VTNotlK.F.}mFRTJ/_4;yN#G$E5^oIn41y<baV;n!B4KzW?v9./[wv?8CS:g:_x6_!$g}iIrKp6Y4HWX8U*'6u}350{pdb~ ~Udeb(@C4|Fcua)elj88a$^./J9Z(x$&;eVB	d(JFx=+3jecH`mL4DMg	V6pY}^zd1]n+_KYJ]{~_+B	!9R=8CPN0wq)c;nP@n#=nFXv7[i;PP	Cc#WI3_?H	_vFfes}'t[31$Wt~T$)SBb!0CCU}Ka.3]i>ES~0R!^I~N6,4 sOWf92L+{PTDp+-';F//Io!Kpt8UG(W_JU,0Q'D{cA8NXn!fDB>ehuKj*6TK3hW:tSsH(a$nZhUMHq+N7hnEqRP.t]|=?	0#/	Z*u9	ny7<Q%!3JrPd-7:,3OaVD'aXy*Ab.iQ?Go,-mx8&9q!ai]h<P`$`bPT|1O2#l0t:9'1K9T.a=<mXUMGsM.E%L6hTB	F'z>H33~%|!70JV3$9S6>*Lko$r-Y-Ue~T#3N+1Aki([QcJZ$cxk,xR{OUz5|pc0h#?2HBlyGiRoN4$IA9{rpc]WY+A<HVb3cY6SYQzacQ~V[f	!Ns^UH$ob#!WtTDKrk qnIF?V!]hj}Pz=lDS3$p;1lKK_,YARg(-(`'?q OI0An+YW!_J_j]w9Mbi	dZM<|*lNc$LFGvWTS1tEh(pUoXK'DX5X@d:,mH 8cPv>t5o&]%Ew$;BEpAgZNQ`P0]`JI|U_G0~Z	8^jHs)^,RA*QXD}xQ`=h2vGRB+/&imG?LgYk#[/?Z(ca,PR%n]fo+n_qJa{ZOo_60fOh=v8s}^5RVd}hc83Y)+8c;3 ndK=i]D 9pQeOY.Lro1bm cT+NjvUs/(B14	APe7dK> <SeW>mA~c6w$(1,`U:{8 _B#U1SH.:P5Qwrm	~Bz%/	S]#lAamoPxp2!i`zU:[)w,  sj}_>?%iS)x['iG.QCuI/h5HK+WJ1;z/_~He!&;%mq :2PAN<_~)?|9in_kXdY,_'DUq$$>^XHW!s0LNRZ'b6xY|CJ}Tl%h?Nvq0<O7B).i)4|^(tG|]o}7!F]7#PC#^_!0<q<]-n>R LqlHK8Qh	V;Z{LE<#;ZAh.5$d#,oI;eP&	jD/KV, Kl>r>kmodp_Sc:u,]1I8T9xE<@6'RJQr~N7PWM_c*T.T bFsMLKEls:?r]R39dM&<yI<av7[#iG-GHC9?*@$T,>3B0	0jNDnbDw;e^kK`w U.: DM^7,*'P$+YA93qtJJu]CL mZ@g{:}B[/k25Eqfov7Zi%L>S3czkT(TP2Xz`3Kj&>o0dq%DbS#&b=!,9Bf^`E1}qo2<Ts*0$Tz{pAw$w[{+-n:jQBba.SDPB.kCA1V~50&y61~1V8r=;o9:-<K	-V]# =^?D+XNf/}jH>u*zN,&A;W6a/5p!_]Tw:fL1pcH;`=2[A;@$ST{h*'1</*IsO1M[huFk((P~g'Vp2t) [N/pLc1;>:/{ ;fQ]SQN(M*`h;ug@08X MRSW.S65s{F7?Kh;G^_;bg)a4yx(TH	f%O&LZeO1UNlI=I~[~HP&Uv<#7c/=]3oB}=Hvu1v(e/RG?l ! ea 1%^$sh#L_&]*Q;<o7,3A{ze(,N:=5OuT6O}O3~StlIg=QOp.b~>5lF+f	>i]?' ] OZ`F5Vw5}@}Ik%UIh.2/B'A~|,UP*_Ja%EQ0I)H;Us';Cg|QFqR4*TNL79`PIfQ*:jBe,#Kvs$QUex*T9/WSHx)XAx[gU[~Bxm]r3SQK[0K;/CbJh [zBPOCJcBs^by$	;ta(.S%oa.+*) 9Gn]1W:>e-TwW @*?J<Z;$-!EE!}j<Q$Af[-hlEFogGb0&,JOiwNhAABkOiKHLddw,!JTw>X&.	Aa.<=@v%.cE_-1Xw<7.nUB%kCpTE>KZL7-~<<	{2NBR':VM>g`f#OE{b3-1coyIp>'3;~3Q?R:(~3?oY<Q]s|b2Y@.*MrenErw'lfXS=SF	KOd>-Lm	WS8}XJ4}{Te?vjtPVLU!UII2 #viuh],k/^s`|SQ{3]gETp*?&R`7ZZg*Z@x~HAW7Uh='Y9{QUB~GTXrF	NmVIpp)88rIdV{$1-$N&W}++DeLEh	&pKdPjE'xH=CuY9-O5|G1>D4%y{)@>~UEK$Vtg7Bt;8f/JR@]9UZ|{k:aDL_EHD 3~t:_C0(?h3Oz*?Cq/?dvv,]sV0F7FNc3n'gm}eFJHta,#Ku?|`v+^^|3+1N^s73>N=V*RSM=]Rg;g?P(.G_[+k>_*5%i&UgSN0EGFuPtJc<??[a;g5O)QR[(-$4_8Z%NvH+),@{fjN|RB aZ(]4ELq}zPNt=Ffs6r #T8w<&dy8'Tuk{AH76KCA-$KNu(c=!th4$8ro535Uo</Sc!X!c<_0;X2N$ cZ;'q$	$CM)2644A+{pJr}z*;{	Zs:UjQ8#!84ZQOV%W[eK7N=4q;SNhB=pcQREAc 4uZU5`S%`.g-@	hc2:,INhbt#)q_`0bVw`R`v3R9k*->CI,'xUCvXXLAEH5'.|1pf^D?q0,a,)X0Sd	!PJ4FnZG=)F--$YS8eIzF0`^~cH-;TZF]Y~g=)Bu,19ya)7v{7wxAV+I&e]a=K0 [Bp(>'oULY7<!Y`j	[>#R-jX4eWnYBWgAD)xtZn^4)q[Yt>Bm&]Xw>gMp<'	,Ljb|X]C;vT94OtmU:G|CRt<.T_/	m&2aA$b@,ZA8dvF>@]_d+f3<|<e}*`	?ZH_q[K&~/@)Q~qSY%D+foCjTK6}kRdr7|#6hzZ:1L1]N %gr<q|H4}FVQ2M	Cdw#~31r)gh0h~*?(+o1`uQ$!1FCeO'>^M2x[&Jd6$7YbyREm*1i(Z8/U7258d}cFB+V78S+OMP(G/m]Pt)a	Z[:x= @k9`u~hGrXvy%x2,dGhWU:@vYs}fMZ)p]UK 1Fi7Hzhq(1vW}970,mZ)t&HLc@T8)V{OylA1X)x	+4n|f!MC#l8}YYo`Bkaz:~UZOSYi}u+p*-REf^8	lH$S?e/C!.-!{f93WkyM-@9<Aj4mg.iId?5MsVrz>%}upR$Gajy</f<kp`+0h8mV*?#SVjtOXKpRs:Ls}=w:p(!?	p+Bbyu^GbdIsfK-W>vK;?qchg2b=s.[[:	^%.X~C%]_-]AO;5V+gg*8AB>H(PF-Xb-b^_!&4Dw[4|VL7[6jsa<K: oDO`X=Yv`I6hyL5KTW`#ci)N3l&FZ,?}?pI3s4%RI3DNdEv@bj3	U;^_<YY-t9N#%=bH3CtZ6d*I=*WQ@_n#YE2OS={;JA*;&]+>U[!t?D?;Y34VQ8wf SrgNy5Y'c9qz'e~C`KvJx:&H</!<)AZf?Ym79tFZN&9bD${z@iP m1$TZ-sB<`2n1Qolm-qAmi7RiV?J$>W`T@/z=RWt]E/r_+F7-t8%fLY>U@vAi[FH.8dmn5a+6W@{IE2G+DO0:UE107FO?JL$2c2f$^z3;E^-%T?Y#c~'PiEyf_,<.!B:h1$|{sZ4)dn*X4QC83Q]k$<=D8[*,(4OawEilZq+bE#YL(v4cV1DiXYoEr^CJqevL0:?3' ^bE'D-*0E9]))%7!8xu<KA8d_FD4)An0@;.IPUFK-tT/&hrx L+t(1 5!	cKU']cy*s'}X@pP!,MyZCf8pj@)6&v{(g#-0OkplcA AMbYR5Q|z^f k(Kb*GPr0D$iYp`!c$_2>$*)8Z>jm.S$U0o;A wivon;2fx3V+p23Ei3 ?^KVWol)Qt2deb`Lex|1YB!e}O.EY0Y [v).hV]Jd5j	Ne(GW@?yq]~Z 0ko.p=;-.FqPpRbr^'S=BX=OxzG'E9-S^H4K%-l.*2p3rG$<q~T7rX`k_ p;|;];_'X|0YqE|-?!)?/A[eT=!nO?jk:x`5Qj*E*h.8WwA'^_>=qAivDVE76'WIFzO86y~8HZ|7a~[6/T_]>C&F:w@	LZI'Vo{M6nOE>9<dfNDibw,OW&-C:3e0pQrgZ!L8&Ou-C/1n&S=^d`w6W Uf8_ZC7Eu5*NCNI=,%+H^jNl&0%hS$a>IaBnAY#0iu6Py*T^Fr.X+:'oQ%2-H XPteQpo[z>v|^TT~EORT74.0m|`K#<-Z#C&C0p_cz~?4X@=cd=b!n# ]#UcML9,<; o=IlR%X)>&^ ]/&c%X^$cHXCxyTv	OIAJJE'xk^CQk%bvEePDBD%,>@HM)i|m.U'hS{Oi>ug~6}D/kw'}H8'~*4D-fJ]3qM7c1O7VsM	f&A5`}''be4FW+GIRyD'z)Bi=XM_r8pnTMP@?A,nR=~9.bH)k0O(oUNDdAf}d?j!b9dv*X5)<`=h65+xcf2iseMG*A^@V v[	E[gY/8RhH)x(V}fg*sz_xT(F V=c1L,4waf3c{%a(Gov,4sm;H?km>5Q1FsG[ddIN$?s%GeNAO>{HYlJ~D	F&X`8vcX:Y|MU*|Gl}5(QYNy2j^YO7bs_@jO}0	VTH!|`?]up:5Zs5Y	LU`AZw:D*?p]0.Qz	[i6H6O+?0Zs4cu=<P80pySjY5jBQMc*Y~Z,2Jw1y=@PN?^NNJ#B6]Um3C`*~B@i{LS#I.9_Ne)8<k9]A[LHZ5 =':VW	VFb-2pO8q?,oU&G)n)%LUusJ9_Z~[S8TQ5+,^%)6o`4`L<k24 .gRW&ZzK'b3.FiR	AH,^igOL:wcq)M<j2=oTUfC), iR@<l=$jG-Dmra!B:vJs]50V:VmowL /ZE9boR*+ _!NLj y1k]:PZPYXWN9L<GLjpagz.ts8Zv&HWK*Os%xVPurq3M6Azi!?MA{%8:}@FvB~13aFF'o#/#~.|Zs!FE;gS(qu-n'^xzR22	Wt5r-;:cj?AiqHo=SqYLq!~s0)KZo.bZQ:Pj~?9&lsWRS?]a#qR!e=^8SXA>$%6](;ezP8oS@#$Kd]o3G|j=@`-yf+J^4'X]/!Vi0J@h<&3:|DRt^D!:Zw'qA045Z'|:b5VeYq5;+r1</;u=C1q@<+9NDQcB<8jfR1T2P;	Q0.z$GDEsXT)3+!{wHFM[A}TCwKx/:z7YG2{D|`C=5jH)f16]O2U*xS~ 7	Zipn{4v;4?Pqa|n'NuHy|@R{OC&' v^~P*I.G]gy~26%d},Q('FRN;5.o3/`4V]OdfLLdID,+)4R40R,M4i.OQvwZ^8Pl[(9Zyf?+	D,Ut 8z2@V$|8B@a35|VSV$9zXGdRhvgTm<p`7nsJ?FI[_H4:6rGAdAE>wa]iZ;3se2qF=H-q3aJY	T^$xtPc0q`?~,]3NZWMf<4jh/W=HfM@Ni;(X[IQ'{!O_+SyR@SCY$16eK+2C&@'vYF|cP8YNDfO)QG8de=AK7:HBl3xDUG;>Q`*f0m|S7)i?1Ofy@(m4^5hVgDKHb?6us)WGU$f3IsD~q~n]ivHUQ0cv=XD-[Ku8I(un&k}7peVe|26`B!?QnR;FQJ#=6Fh7uLsIO(!PFpIZnv)Xac>~I)$axr1=o3H;&	oS#6d09w!m9[6I:}Sgv&EWA*! r[F!Y(~K_ZoJBOa8$W+K,WD~RF`,?ZIb?Y^6{vPv4qM<HGoiquP<=[^~6t=<9UJ6cYxvfjh;C~%2qBC9vpI;(P1;UXqHon*SedduD2	Rr&9xl~dh_e @Vu;)p6bwc2w-o~cLeX AO*=!~scSagSqB5GZwxs]u _W+Iw=,-;d/}l!LPd55]6+Uec&cQ)uuXZ-_`Qp`	PN(q;G<z:zd+6VIH	gGr>>LAk>8aNgFc9s7mdY;_Y<T14.zlim%E$94kOl </ ~.:Jg#[U8dU'$[^TF:Eb6NU/Jy//!@8H2jdxL+M799	xSYsC.wZT=*`H<PwSacgv5P0p~CIi].;MSvmJ`<2y:c!.&G4E^9.IF-'@	/aY?3R^6%4;J%Nb9}^1v)b58nj9s(h*2}x=RN7/ae4;xr+s>:+!nOfPkYL<X=g.6JENHgYZRFh:r';o2zj!(94Zr3,8f40H1I]i5HCJ{v$qHebEIv.dL:Ou2j(90|KYi}YZ(ixHSZW#TW[.]kN(=G;c'yEGC8OR&|tC_Q[:xzN2^X+,Ndq`F$`b`&p8@y,iC[FXOkB9Y{[282X&G=zybt%c>b	*rdWx!ovLoD/dO}ZoBvK'wK>03is|bkuQZsR{Se/C{`5zv#,o>1`a{{)!i ^FG&K-?ZoZaI6A(OQs2K!m-2bJl`,B@YC?i	;.s2'h(1/Ne8Q-3I2T&[b*. (L g.^BJH&JWT{pesI;os;=$tXO?6^j{Y,YpiHp9|!EB<t.)R2>8ng7Rl=];	`eB<bv){}AXe=d]&W4@P;@)0&OVNFxvvED	B .mREF8xMEM8Q#Qf hs,<}|^r,##g(G|c _[*94kxcxhI(m#^g>oRiZRfV%WxnZ+**aaG,C`;rP9$ q_0f-B,p/Q-j_L6	q7rD_&M|:z.T=JM'fy^1)'(uRg,fnxaN$20`+#h#5nk	W=cj``d@iZnKI,Hzg^B+Zuom2PY~B'I(Y+iwW20suEeRq^Z86^'vDr! +hI	Z)hQm1g!#Yia]HB^LU	sne$hW.clA_eR2]})<}H.W~jX^MT(G3-,VDW	&U=cqP|	fAV =6L6a|RjaDBwb G*m JG3mQGky+DlqUWW[R2&&88^LTtpn:IKQJn)]&jg35$/* RuRjh $-2(9+(:paa=)Cx0dD+o;IooZytN^-%;`<5$r@( i(&)a`fYOBV#gqUQ?DL8`	3kj3t<)/g/aQ`HV&,]V;/<}Lo|][	HS$6<;l=oKP%/)-zy6,d-: Y[jmWF,]MRP#aW<hLlwN1  Q6dr.jvF,,d/4_N%6|K,FG}#(6}bnx}+f~^#B?,GR'g6fbHG(2<=KF`#d;x`[EpB*w?I 	Gb1n>9Cd_MZ?>L[x)F4Ysh.'|sN_*I'`pP2j4KU[``9RF}S6K4j``F/PPc20M-$A9yz&~	|1] S/~<qe5C,f|BAAyf/g1E=_0{r+B8K><A~|3 4,T>>:vVVxij`eq.	1a&RQ3@!/=j,ENB1N@z[J|!F^?:b3FUi7~F2.Vx+T+t~Bt([0B/&HbIhka!tf0g`AlnyLs{ke/N? U:$vB!:wi3	)QL:OA$ywzd'Zp;m;rdu]8(.44-$`=F:44mxv!{:n'vf7	}EwS/I1*wTdkNxO<M:/,q5Uq-qA6)CcFvg-N-|PUoBrInUPMebfbC>[hGJ<VIY0dirR~8#?TLBKz`,#AFc^m	i<Y8fC&9MM.#=SYOVw#A|x;A*+76!^R0[?}Zc[lp~'#:lNU@		xt{~qZ{9S8S+1cuRY9 6FNX<Gu7N,cQ>ZQ] atD/T4O~>svm5!Ie9Xcq Dwu+H!C'A8Gc8vtq7~j1c31UD4Mt's^yX;+E[|~q7cp4t]p!t@8R~,Y~fH*=q[LHi(j)2 $~C'FBT^?mK{1t._pzM?m>&Swj?/%2bS.I7mwVp S-KGPr^hjA#q0tMx)a4-FP^zX4]%gr69(kS[yI*YuKVrfd/Y'@&&a/vm&D*oaJUbH?TuR(0YMhz*r6a_d[qqlLkdj%c&_5axT`.5E)FXABdUEqq04;Wq}X0LocEK'5@.sHQ	NL`, = '1,=tR)xWWG	L&!|.>PG7ou$a_zm#3Roj5HK5azk>3cJEexWCB	d2aWq e*dKuXN L+^Y_	PKRh	IOT.wow:S]-S>N?Ilve!h(F(tS2+HDG,'yJPn3 eKB;n/pkOrSF&v#bvo4BLj6JRt@B}^<1#yq1??C39?	4D8).YN!#6,xg{=.Hm*{mDo9_W@1gT|O%kpf_9GyABjc_ex|8&Xcjg+2!NA?7HV/2q`T-J-Vk5GzdF>}3UMK`Tz7Xy2YpSzX%V'Ia^S@JVa=,bw~vp$6&2@LrE?Y?^jN*wmzs5T+)Z+):/2iXcROXK%:0^LU_fYKJ(qr<4@`q1dr~!SfEUj	P|`yC$&m8@{YDnsC8%:Zw'SVn	DJYX_D	:p	T,T7?|gosck^RwMGD/=2njQl{#Z>7/^%a#Dt|l)pt${%LsecbixA( p[T7DRYjB0Cy#	|8Y<8B,E7N]ZOC2Ul2_^2RP8D'-o>@-n0w1lRY3GSgkhEL`[q{c6F&jypaKVG`$}&eUkN~&q}<:5*U'A[a/'#7gt'H/ K$!DjNFd$6nl3s&Ux%%?^sA^Q;RIHF-+}sA>V AFe<*p>fm	UoJ	uQTXXr3BOY-3|VM~P&AaD01:s?}eJ:9OK'M`kaW#2m7/hqkW %!>&l}Zkw.iIBB:sL+Va4mOvO,Hi~Ot[_.RlMQhjDQr77aUyFA$i&6*#W+pK~mEpjQ&i+`[E,+*py*zFH.kq>H&A?)}.w8+;W,htx8&})#(}&(t6wbai9r5qk&3yBZWXa`<d-4?#]03T2TT:^{/5@1.=3?SL[3WB:E@i(-^} ZW_zc?{+r Fsx=*rR(EjPpMI%/#f`BV%X(R(P9L'VlXT(>FNBQi;U9bGV?>% WdP:IbFOaCX[6Sq(%GvpX:5QZ22(%M04#B>=.8j{PnniEFi0Z/PEoe=^x[{Vc4.-SD4p{]D.-fY%UsCmy.F	!mS]_(Elca<m%6E&bk[-u0H|c?@A$->{(x2	j5-%oGu%)((5BmwMG{[0dSy &%F+t B(T&w7:h@40QMX>*,b4X<iH*v~jIkB&DQXAn7X	y%|*X6`gwz/VKM2{x^qRnN>)/?l2$Qo3vM^N&@V9eJZ:$S6z+,CM#}A$DgX<{*Z6_{{r,(jEHIVJ6G@R~46i`)e{RCxfu'#m-7,giH	? ]v>1n{}/-U S&G>%<LAfS([J^qDeG-f	0|Be8uS6FKOv14|x]=:Zb~d$H+WI9@RSprI#2ohlup&u*Q7< il{{n0s	e	^s84/w%GBzIh|3TYG8'oY=4%LMv	stF3$ ,$eB)o3]w.AxaKkygJ}HHV%NU0t8~*%YXU@[3a,+g]vvn2B.&,LDl>}l] uJjK6sO18P?L)S=s@s)1lJ-u4HMnFov8=xTPPrKUbujBG2yh}F4Nwdp)f%[OU2W,],$YUMj@_Jg8!O,d!CF#XQc/+YSv#H>eN5I!uUhB!<Z`m;%X-bnkXHSCXJl$kEt*]	v:!<jg45KLo#VH/	IMK~FWvU&D)_>:*(Z[{X80^bx!]_TqJqYcsrIV-'22pGE5B+Qmq([~YaVvB&o4^Oo{D_55}-_1=Wq(K?KniWq&.R?#E^SFe.v`C&C	KS{_fcW]#2H(s^UTxE ANPg}c 	E[[+Q@_W|O;O3._oOfG!DO OR.H$C'<U.D>%pSz(:952E}ZA!yFk<3C?/QZbv/P7t2?Y X|M,ZBo	vd[[(aXZ{3=}v89>X_JRFNG?k1G@YphS NMnr;MXE?kr}SU(c*AdCt&Kgs=qh.(oWVVVYGF#N(2IE8 8rX1eWfA7Pd8`NaZJ[T*!1lwk(chW']*roY(E+rN6lZ>GVjVTK]&0sGx!%uk)?%Em4=d0besN1/h;S3N3>&G1Ofp_Q1-;m*oLd@'>2S,Yw_Dg'bj4/EbEWvbF!z:#XG8TE2ZBD;gB<CFf1(3%6B*)Z%yi0`i(Tk),`d<TA%IclbIDHq}lVkYH4{a>0J`Od5:{7<JO(l!2/]<'onaz`]lK/!<n0$]QjHO4|p'e0{CcpgN?1am	-!i&XqpK]xrt#.OFw&KT:]k1(QN9k	&&C- UsB`($5Y{8FD`n|aJ?zb7c9eky3=)QM:p>Ir1)H50w7x+)j6BA@  RY)K4LWPgsHoq,YJ'!ORZ6)^N5;hm)B1VvmdyS(]wC;*J>Ij%cvlw:^'JPm%['{(&CwxQ7sdTg1Fc.AjqjB@>R_4}Gg@8O6aGg^lD1a83b!$={K8-m}>O	bGG*eY^d)rg%A/9Y@;A]TT&,h>xBX9IBijeW9Jrc`W=T[wnTDCC4L tWj!>Y|[]>0 1^sRtR?U%8%MsQ4-v#aEd5	v#|ClUK;=|rH2_4 `GVm&4a[xRP1|)-czMVpRX4eu)knh_{QrpzEgta3(y3hWkW7LM5iJKW,43z}p0(`e^`W*QWfHcWBG?]e#6~pCm&*}b@Y^oG2I6d%OGX6t=%SQF+{&-{=$_b4$Vnx'Oc_8M6yhZ;}/$&=0Q F9-L9:D|{.LtaTpa	|	R:q].l#4*PQ~u41&e3-R>>]Vs;WRQTJL/,CJFFp}S7nq@iWYhVYA_v=9LGy[4XylEFk/#9}K jj^P!t`OGb!>1L6B(tIUv 0:0}cDceOPQw(3!#e.wZ2BlU)p1?CU/<wfm(+(tuZ@gO4GYY>S86:hK53/0WahJY+nw!P0$SK|[r(:Se?uAE[BPCEWg2m#]vj{H_FF9{VQD_:.~c'V5l;b #SHALtA@&JepM9^0~uY2Z>.9?Qu#S;9SIj#0kY>>3>I]#y{nqQvSo$XpL3cW$QZ>swM](Ru$0$YOG*o cN*;KDjwQby+=q,U4H5!UvLY`;lAWU&	];DOzvK!HZ9],	)oc({+$u5M{OT>,z[@Xm3%`Uoc#}H>JbOB$.`vg'yF5VC.t/^G$(&H]c/-}~YTAa	U}a:1i~_$5{IBL,1wZCVPdu7X^l;A:73f-XtDzAA;`&B3}	A]bMLb.P7<cS!63m=iRWLhT%JH+U+PX_{%D'cwoM+:z3_2Fw<z1T2L,/4{Dc$</[hI28DdL17acZKivPr*E>*P[I21W!V)zGQPyL#1MHEW.pX*V%M];ZH1h^=cxPULwl46]%-!{`Rdt[hn>leXQ.3IVMdQtG;eZe1?i^~/OQ:p]`q5<V2oNL5-kPJHn?SM0SX(6@U~6*<iKaP~:!JFEu9)qd~z*p3v7r,2n>&0ve/SKx 6t>3%)5q L'0ks*^x<%=I:[%whhAX=|2,zp`r}3-p)fzJ~NO1H@V?/{]-LVrYa%^V'l?xq*Q}oO*kd,XkD^-eMmyL_Btz-i.P:x*47=WxdB$eo H6d9M)5@M+q&U0;d)2G.Y%-?+Lk=i`vdy~O/4&x|8wr7F.cqsbbmdJ.YVpK*)cxUs+>'Mmv-&OMc=Jke6W	P|?B78:kW}*wq,d)V<Xw@J?AIVST.@C<ZE;T-wZMe$gcbc%^ #tyw&S]*_+QvR,m&^a!7lS/n5Dn7OP0I]W?ZSMG#9Ilz4IUE:H,w^ZSd_3DnE|#V58f5f:%omJ^oakm;acp@	`@4^ET	_LT#2se$n	7fYzJgcXi=xs.WO%FpIG,d'q/YFf >ESy%(V+TwaL89cMG0n(n-Yer+<-%{K4/p't6u?[ptB,M(RA2Shcjvm]Iv5&uO)R{8&;6@-sg_c*M}!x.}L{pTD&@08LuQ`*oG;}L_q79aG%cr3P+	qRS+a2r${*0'j~-T2;:!SS:sJv4^FK>!=URDi/Up;jKUS55m,~fwNGMdTH9jQ69n;'3KU8[C^ VM3]-ok`e)57|e<:>,~|7-Bp5>gN`0A:29!1N0o0}|WK{d1Q_zy@Qt2Ua[58e	:p|[+9bL/O<W2PmLxbCOOS&yHuP3=m09VS:RX']U9NQ<[42B	N!Vhm!/3S(E$WNI@('U{o3(,'@&{Bn qyc}cx^.YFGaNO 9DJFKAT!H0,p]Y?	+@YaX?v%FJ}}]6^a3l!x/l(3e+cBf{P4Wr	RWa3u,XwB,EzAi3Gl0_C+z5HrPE)hfr-$MD*=.bBl[l(ly<$FS)iaJ.k?gTo!Y6g,T^xbWIUDaPQy_UO,z;=O0M)cW-arPf5TSINQPX{KA		W0R^4tJqjiVW!Mbip78}J|JA9eX[?8.yG}E<:`&0VqC#Ia+8XUo#)m	+m	&e!qcE{~7oIZa,]2CN(lmC*<|c`e2<4-?tg<dnkG>hE*/4<37.7,B8bf>dNL,_qJ2]o`mLmWn(|zi%5K%<m4w4PV@`D%P7bE[ABrLj*cswi)+`Rkj=`lZpV.!RR3;3Wd}r:|{5EO QP!,_Y-y. %a@QP4Du6q=%djD/[1XVEcQfCB0m,/0Zi3?VzE:UYWu1W<FsJ3%g7LOl%G_R7j	<Cu[>ZY]x+vb0LE;8FMCdQ/>;N d*iM7K,Di[|`v`w@14Qq!')}?tAr2j}BO3:7jB7i%s_7<y_fFiM:w#8u1k[#Zsv#~8p	E@Yec{<N,tC9]O2dXd8^V+UzP*cNL0M~hSOkhK@5x<a0:[`hnm-;eY0F(H*)txt#&=h))W)qM[/h$yRs?{4a_U&.Csvi_sWyi	G1>D0Zi2hp4&,y-fRw{8UO$n.]_o+PWIn*-4W5,(zIbV:$KRk ~!h|HK3!LX-a@:MVrs-+}p5|]sHj2GbGEHZVeCFr K=L7^8:sQhfc//e|f,_P}up#G-E|F-),t&nPy]O'Iz vI2oscD-XhNVp+*d]^nO-@zJ.DQ$Ueb.9PC.;F.Jk@BG E[UC@@lJvZ<05pzR$yt2aDy XI2]Zv73RKYb%/1E8@/?0_YTL[YT.d#eyGu{] w{,,drTeNj~T7hpH?2OA-a@H_(AaMx&h;+$)OOJ(FBwg s>i;>Px>8LYQ%qZasIe~fw{Xan^.q$5B*MyWD%vyDB6dod74Uv=wLQ[g4aNdDVgRj&;{yyO5o4.mB{-}Xj_'Od70Ci(( 6{Zwy.DS{@@]Dk3`,j&d<A-!m@e1SRwU6+FOS Sm0l<;c.Hz$)MZUlO&U*Iixz64H1*iL(t'I?+8t=izJ?hA8CUD2^jZ-(4B#Uh[?F8>*x+ Gs)-21A2y8|;%HBb_dA8u;`}|2m5K@G4X	B~!BEIFF4%`yuX!_a@maM>m[4uAq]^U!k	6-^7o_.S:-/m9Wgh?yBjR	_e(iDxK8pY:(Y=dpy0r/r/s<=Dm,2-gCjbL-hb 0M~YSmEF,Y$)T	kDz2B:v$)7Hu0f^Ak`n(S2]mO o1@Sq&H|c1Hsu@X~=W!w?s8KslT.0>&4cwt[enI2tgOj40S>Q{pZjAafuD=M-rq[6Xa/s&D*mQ]:Bi$B9Su(]p^H]U`faWD2 	bJ77b_pa&IO_zTH(_AgiYSQ/sS8LGZ~~SM!TD`d=,8Mn^+`,421DED]M$B.7[ q}8353r>jf>[[zB,dapRp1P +x<:_Hwn`.k6hz4E}Wp@8&}.KGJIlYg6FH=q_5iZVUBETG|Q3>QNr{XFaZ)?CydFFay%P*Bbp4M4(qx-.R@ )g#U'@!nL0K]6<?BW)(E8N'vXw]B|T 'Ml7!Y1IsY].LHCHvM6	uw:#AXOap^F;.@kX/$}9n7BLIG? ^;Q3XOrcq*:OCs;P0I:;d:07]1^6@`dPb,Vg	>W.3#WA{%M*At}1$G {Y+r-:At]Gr3g'.32b{Lua0 #@|&G%Cb# %	I<@xC*wswZ	x3{'/xC%/NJR2-by-+3/a'U7@DZTb|$exyzTs=]#ZAizi,1@7Hi#wW#t}<8[Q-E	~%AkGuQBOc)sY86XSS^Vl{NlZ-:o@9R.&LrN7H,w	93Vd;XevF-,O?sN$-ajbM&#lAGewf	|F+9P/>7Iou	xUP|'*QOlbT^w$-0z+%YoxXP<2YG=MK,$^s@gHhpm;dE*&O|^id{ UM>Y$t'>} =	#hdf$[y.c$;]XbJZ_){Y}}BYLjy%';Gos-$`a^7|;!o;JJHVKxk[_V%wpboI?FT_A$<`H^;i4?(QwP@M@];[LM~}qF~E;cc;c|Z7K5-@CU>g!G_SMgLQhwu^X^xCHiRsbd5Jm=Zh)gT EnRS+-M1'!=}%RiG0_qq%-sc6^d,,H#n9?wcUi=7I$pDe!P/]{rS]Q6j6_l=#FX54Pn_2Rud!khC^U(,@DvM6%tJS62nE?L8b`[4[=D>{vcS<=>UKzRc?F1)AyWO;]`2..bm6>auQR?g!><d+E7c/A}`)Wx-F&]S,VD~TT#|;cooU'ac2A*~10<	X6<@Kt55Pf $/e%u0gz?N4-5oMg2!,KSy=X3TcT6xF@PD07`NTt3TA$ Ha9kVQZ`=;N]& v4#0W^i9W5=G)Ar,fP;v9P+tRbN]m/z7L5Nb1m#4'yaPl-n9yZPfKg^3@Z;u?'qBX	<:dU7U.R:>h`)v1ZqOt($	8#i1+V`~Ikm#)|_~&f:,M^pRGrg.U.=pkd17xtGU*TWT%hV'$VK[=wp_QR3N+J8%j!p3T>ph,imZ+%P&:+*a%U3MYltd!CF4yS6WYyK|mypr=lywXhbc^|1;b?0WLH(6o(~TG&{Ar6@[H!&C0G(R!!L&b<O,*ClKV^Sba%5%'Odr}-@4DcXu	9i*H}m7`+aq0&wn[aaC0+GX/7(.bVHco3-<^:1G-FauKD6-,HE?l11P25Up#oEa+	v-i]{{%lR?6BQAdCB(4OlM_*>?&P@>IKU'Sw=2rP~4	F>KINCbf~/>BG./TchT;Z)Jdl dW3034ufPHHS$Z	$1 D	{><@Fk	CwV2K1!@tRQc-}fN61QTI~`F56.hzcU/:a!/0u-,S~ON8`#Ts-DFt:Iw^z?Ig/IHe$wbY^X:tJ4F,Qd,_)i0@HC/l~@k97<)$@c.eii6+x5`61(R	O	=bkHVLU7e3J2n.Ro2QFL%=zMWRU'wS}ErlG_A~!h4a	GZSHgYm7QX.@6hDDX	 *9je|2S`XC|#,&Ap#os5Ll/E8<$m5Mt9s/CJiN|,}^W_WTHX/F`TPi)1]d+[4<^<W?nI_rjZ[(YM{SX>R`8-6JHQ)W!H.c4~ZGW%OJEh;+#(@;/hRpSwil@di?q}RH >#kNO0FfBBpKG0}rA/,;poO9h9aeMHRWF_1PeQA+=KpkmpBqRY'XMZ%#-q(8dP	8x5NI/-zBmI@Zlf?V5Lpd'NZ`)ZS8gDrdZMK>]ofJ-3][#>nU2_Z_9pxe*o+~Nj_4OTgqPuq+>t	]wW|bH3+-xsTR^)whV]' cZ-Kq6Oznxr=PN$|EdYsK~d_3<D{roZ:cc&Wj;F2eL?r?Ze`28$a`eOTL>_2y K4d!x~]X	t2!7 WBLF|1-1!Y8Vy0>*4HxF9jFy!aaY8&tK>bBLeL?jbUNre64=-#U^BGvAGS;Yf?172U[iB6>o-D^~:-v!Zpo3e|cVO*b&-2U2r!	P+G[IX)Qr)WJG3{,'1AuA?,X>Y0PtP|pQy5{a#_3Zt$*7yzlqU9!`(F]X=lxyG>yC(qU_,>B~/+mcZt'K}i,[bI)/`(<^01cyHx-VjKSZF0Qi,am:ZtQYQu=6Y*/^DNBV=-@)M8g%CTEx?OdULmu,MQf2(z'#g)BUN|Orc0_w6UOi&>m <._IFM>pLp!Ng}c [;,]Td|kY)B *EQY?wFBD E0	T*(Olw[W!kL,4)Qz^`bT;9JH;00YrIOW2 Esi?T~s21fxL]pBWnMxW5R3Nx7%+Q$ms@)-ow)g!HU	7oOb79V]%c1-*uo `XP2d;jW'J^6aKcRgYSV9C?&Q5#D5h^nwedxeCRW[iq>8O@0LZQm&yutyx!P{w9;F5@XFr#_&;z_.[:HS';'dzvVh8[;I%9rb/[3=%1Ya;6hHmnRo	9b~sZW>)_gcTWM@X5l7B-MQr&h_cxWg(Z;{rP$RzsfE`~+)wJ_fO'36T8~u%]4Y	6_,Sn{vB=<$CC5D:UGXIwxsM7b~X.5%rJ/vX-rb^,<Z+}3=Ks%koxY<.kW][4EaCEoJ_5jUlK1S'Y*<xGYfaSJhDa*q!T/'nJAN|w7CARV#o$<;,'(M!aTwV'x49JOk8_bmF(N26Wsg*W8#m|g8qP0cA4e~%S-A6XIoXd+-*-AQuRdiN+`3vh&3|ZJAY'zUeW?+`mg'&%;Ly[J&<PNhN||J;32+$kY.7*~zVu_7C*t15.T0I <Ac~	sR_SRyR *+kv(0.kQ'sC8u&ceG)Qe*u(ZH*A^<OE?Xo=tsAx+YrZLLR]L	#_d*l[c>_qql+>JX} PxTQ~!17ZqS:Ha&)O$<0cX{$mTD}R&w/@)Y=Kf><6me5>(.Y>#]!qfN*!Ci<Y=	A,s@xFMpHFhqV(ize'WO4gQbj&5|L8Fqz!dFpn#CbU%|./k%:E6(=9'X_!xC~)Vu9q5;]]Dp<+bIA19XBRMMX+a1]}U+#K@g@UhO7!]>x!vTM/gZTJ|W+*+58KCZ}%Mr;I~0I<HL!&TW/~4?H+foJ	{<?/&]nb9P&QP7tbkEuB,JCGI1oY^4i}-6/>dWVTx[i@-a5qmb3Eq:WSKZ,i%,CDOmX	(U}=d arQ)@IQ0.)1otHnL>FbK-1$u]I(d]+u-%<KqVSp3XxN2T@i6nP|w%RH7B#NOTyOLHR-f#OkK@=5ls6Mx>3{>+`%ha:OE)4IX775Ae|$)Qx@,9*|]&k#3DwBaA7fWicPPEmxi9;_>N)ZA{f1tXCQ?:4	aS:m._XA_m6!mE-h*:V,<Dt[_i8Wy5Ex+HFk91F/PO,4~K,^4?SUK!*bf)X:He0_5s::%<yPUCn`:5==S~%c:IR+1xQ:?j&IPFU@	Rh|zf:Xc$ZrgGZdrJwqRhP8<;.l	Q0:|{DJJ0DAa__XV<Vio'OK_GH	l[RzF+%wvDL1bdnE4T/:G_rEtePTW0|?4Cu.Y:5Vg::VtMFY,_A^j/?>r6vU(c;PdO_s4cf*Na <&KHuMGBa7-/J6yS;S QZ2F7i+swgDX{`'FLOxP[(EXB%g/Kd&~(#mbg7-jebJYPg5Z}UP<^iyo2BWj~( =M) VD0[menS-_8(a}~E(L'cha(W+=gK[&jE|mptcX:pXsMFG%A[>-zDa~={>'0FtON)8+v>%yV1/%oQK4^RSEZXFZ+ry92|Rk,20VT/](*/9 @n8N	cARZ-Lb`eb z-gE1q[,Y1L)2w2;uN$u=}-W6xkE%q|DkPf<E+Lt	<j`4xIbl<+V8f+B~(cD4Vv%B[JW7Ft&>QS#p~ov^UXKx?,V pw1us-GQY?JNl!DA'V8?9xHND]*G>DNY%lhz8+Nf@%VQAgsy/Ihn'c(	{CjJK]Z7RT>G#v'1,xe_JxpjKo5:.m<>/:ZY=,4e5(|#4w<u?XVYLm2CK_g0NN~H))JF:x)YRV7wz_1X/Wza;O_0o.2M`c'~J'+7cl)@W0OBd5uhVFRHQyE?	S*B8N;KU:h+GT?r`>Q@h(*pWl)@.1!#b'1SD6;tt#:]MiH@=#Q=!$XsDVJy;0nf#c5J}G=,_TqeF=LxD@B[Q;Io`^&:VSJ<[UI[82GJZS6ym5>]#G?TC!zmM6p|!61qG-v	X+Y.B.zNF4{-yY9^>>^ucZRB7A|[#<d*oSMp</6%Oo)%[Q yhAUO[l:O~glFVl-TKu)UvLNmM0}(ea<8*qMw.5wYCeI(=lQz>mqq3@Ha}K+<>[rJ(SwvF_ch;-ZgzaP6Z#QIw/#qseqsnS^:7Bh&mA*5c`YkA&iAiMBuI,lJTU.LK>2OMQH(^T*?bV}K U9k+Kv*O8q3C`#;>2%jY+}9RG2:l{i=*Nxrf?OA/5Zm(6A?#$YdG(9tz<^9tV[HE?d^Tb&0o8tOT-j#iP:p,0~bb1H]X].a^(>v	e/7Gq@/	.EKML7JH[>)pP0}asJd>zlk/W781Pqy3;|iOE>whX	kuYGYpZf-(dY	e}9,QFx/d52>z%JaIrpn!3)qI9@G(/LEP+YaaBa:LSK#Ug3_XbjO_'L:!JQ*|VgE/# v7f[I)*8a_(6M]T>xpa*40=vO/	h)G=*tA)w&q!|bh1?4-x/ML'fb|cS~Q(Y8)z'n.xw fh`;,5hON_lQ'^4-T:iN(kWNqr?`i['O=	(MiC=:N%tTK,i]}xXqmaY(gPuCgGhFG(`*yt{;60+(uI$l9yy^n5Gc|Z}3=C[@c*z};pY)Rz5n4x_:o'L2:vB j-B$ 26<MI$bEu4)7`4,b~!}#Y)S[12*PY8ztd/z)P|J!Vc{S(y*;PkM)s>#mc9-;>tT44`il?N	kECeNSeFz}	*JG!G`wV:#G8=1iW?9T,6pgn<KaXbRXcg8q^,?s-h=r5 geZ+^e0zis)ZpM@^EC638GpU{Sw7s&dF%KyJ9sIQ H7qpj'p.QmR&`UeyZ1Tt:u{I.R	wJ_m_Zfg}yl7~WQ*#ZymEd0*_V0Brqv4E(mh)Usn`>JnV*n,k4Xg<u:y;Q6k9>nRxJB2`t:neWo1zi?%MJjpgS*R$7_Hy=V%DQOeH2(iKtYEWwO6geOOa^XG8q|R <XW4ovAYZMk>,gro&M:BO	>8#R^}X5|1-@	(	@w?Wt@M.;&7M$bOp$j# <z.e0 ]c0rP/Cm/e`?DPu2k?m@)acxA2CNU3`Hq12OaH5^u?/?pR5<|tR!r+RH<$NsMbs,<;Q}AOk_X[`I1%%u~+V8u|bQpma8k	Vr^,N+t86s3c0!!%	WCl?$q)=xL*';7[ $Nmz)bQwp26d3F%s!3(*orP3-F&/]9pC7C+./<(.ebC?f= +_c*sMyWFOr._BU*5+TQf~	33Oa6i:@_<I13WU-/DT;.(tB<A5N5lDggL8nxCBM~_`wY=if_sgZW[t1nE|-	 *aIBt^) 5]v!g4t'hI!t^Mg*oI8XPmeHt],uWYTnGwqJ2x%`U/o	t,7B3ke0%J6nC_DP[x[MW#_Y*n!S/(M*M*K>17=A9y7FT6K7tyTIRzEWlByKfM3*.ywG1.ZH@.eQdU>25/r1+[YSciThHm_=:a+S)OxaRy}LK*>PP6RpPh;PaTlAT,F'DXH,vs9{p^T<:T27oQ0oS/ikqSB6_nSEhE&ORYTTrF>xSZF%1U1w'~'a_;a~XIZu$>vH8T~sC8d!L$f	>i/O)$zk> ,Efn'$NRU63]9%_r=S0S:l,>O*8{,7x]I8cc	ZobdfH(up5	nIdrL+V387E5t@'B2-K*^=,@NL8q#+7ySr->r(<7}~fP/Og[T',-<Fgewwj]+fIa!hk]QRBW+$q4-|#W1jAiH?DTcj#1P2#uc%{xz$s) ^>w%7`=b1fBM$	62(fEOA(.3Ha>tCyZx!-{Lm{!;AkFYg_V@6U-W*OL_O.OK_372<xy8H,E:5b@|C;D6=--AkU>5RM{NCUicF#sn_,PHOC`MbOdOF[ 1}IuQ7j]R3By&bPl*9rv!]>P2CWJH]:e/xA2C#7bI=(}uD]Xg*R^cX1`2OD2N+_. <8dJC`3)_LZ:X2aX7cIPx0(%b1U@e>XZ{<ZEjKm[WqyqJ= PpBF3NhU~/ibZ_S6qhA.+>'&k0P-gVJ|r1jZ`^nx-|Y	#* k*?z8_cSKCL),#qkb[i^,p#u)1i}M8wlJ.ycV)o?I{Kb2Jj%I [)IzV+#|'RlxXgwT(-%X`(>^}0</RnPv0C$*p)idf+ )BZa,7[AiG$?@LD^;	)!zko9Go#Ur8S{R.6u%$-uqlU2(}WVH/+0B j	})dU;#.xcwGD&^4[!*xTwdL} ]JnM.yQVL*mOG:6ar)=<:!z*H@At/h?	 do(z3-NU83x5f=U^*O1Y+H@jZgl	XmX5IWzB_mb1EFJCC+6nRzI:&_^%FbZ[G>IX/C6L'%Q(	_jud~ayYgt%wk}hD9Z$0!a#d2yQ[;_!46Kd&tzXwk.zhYM:=6W}s)X`|G/U)mS'-J ReLI8	V08>X?Q[;=	mEWaL%X<@'[uR;>L48w^n_<g?_J5 'qz'gd?G*Md%!]Bqw@'Kiq<m'v$J0Vp8Tm0D%`,vvGw5!?8I2Z.*Gylh4B'm Qot;9 5	~Bp8K81JTgu-kmK*Edp._!Oy.$]vVmE/BAml)mx-u76@W%XVCj@._1i,Eq{%pk^Oi'R)3pjh(H>C))uPa=kYP>AC[[Y~Q}puB}Vxq#4$CnfhFu-(i *_suV }8Wwax.n00]' <,M|N(0~[n3x^Yh1@$uQ;N5cs85`jP13ZNs7X/[ohy%$pi(oO!Bkc:$#uGt^r,nMm;HsF~]@=P~uZQ4Fl{<{w>57i2ayAFS{Vk-bI0lDQ3~4`<i-R`nFq	Ks,V2XKiM)GNHbi8r#R5]/:U!%[j@.kXp_m,DDC65*QoE6v*qdY8(Oj8HGuOaD69E}=$II`n>'s5;>%,XipA.]*/%yzyR1ci;:_2>/UUj$WfeES	sOqIRvtK)(ODJ;}VM.	b|#wjQA:3W]BHZL4U!mu5wVW]A)dMOX6ZUwlmVrL&+0&;%6i=Pt)^.Ow]m7Z6)Gn7J5>locWAnwh0M])'v=*}W	EX3F2.KR]IaWz<?q{>E0F *LE!]oUC5G :)@eii]9wJI5!c`+3Fr/Uks;.e?BGmc!=&!C%)e.K:[lI@{KjAXKV{wGW^1czIS1e!kTD!m^$gCh|D8&-*Y(90MS: 46,;_t;=--R`pWY]h@=k81B_[N-LX	bj_2-:	mTzfZ'<5Fgpmo:dF*6+,!~]gK`_W:I*9O`)2h)b%s~ByxYN=(Vj<?$#G17HEUU@sFc{^R3OH%sc*m&4>_1!h.7P^$_1GP[qvR,=tRbN&ntBl-77/.&!@<@,pPV0neG96cl2z|{eZS3Wb;Nn `dDk]iXQq;-TZ+'-N1zjiJ&F+J	y1t,1l;DZ;OmfmN'U&d^*H`DqX?;4H9+h24l(<#1rG'#:b;PaRy<|y4:KmG3#YjCb#7$o'`<S2NzJF{':;zXZ_Rz=|=FVu>[Aif)8@L@&]d>kBQxT/0jaEf6t	9qn0e+(_yALVn=^]jQ59a^[/aRvl-a:TT*AA;XB<L&#K/YD MA-5?NO>B)u65Sk%h>:`77O}-j<bGCZTf=;})CEHeXiI_Ct0`KjvZjLa~/zBgY:$:_4p9HQhv4B=Kw:VPi/vQ$Jo5{$F7d8a RAeqSr5p3{!'p'Qi87OS9Zb[%s XpQ|	j=`MOHWkj IZV,0{7bXVd:H%V'8pTf07g+gzRc8#qM(|b~M2o-5US)7o_>FN$@2cO&{bP?MtFr6T;CY.90(Y5X_Ns[x6zT0L;xgfH::~&z$D]. [z!)$P-23,0At[*SwrebAZ8{T1G6/V1s]?w_6o`1a,#%a#Y((F?JFP?+$$<)hSYl:'?mm'7$ix9#P'`Uv3F8s!V%FJSSJ	N6T T?8P]FU2)$Ru*X[NR'TwL757vWN<v%1}T9V-!C:tRFSk{E3qfjQSt=1WY(-`P/W(0r1-'v~6IPC+_/Ysg; .=`;_H#aMXp	LQZW7!uj!ZB3Cs=%zsZf'TtIfl7oX1Bw7't0+gW!d?[Lyk|~kde [qkDV)z_~$OD70x('l<v5/U'';>v-o8^;WO}@[>/rl:0R{RQ}|!!PxnXwya=WgXBRvGA*6Q%R$v<oPKNQlb4+xP-?){H9O:O2_O=[J'S2zN$.s	@Q&,+NYP`!lMKa?YkAB@)6&i_v>H<9#XH2rUd`5^OF7]C5nR>~o4]/lr1'6O3d[!:/YMe%e^bUTQu?qWM@IcOa84v:.bTC8OejL1V7RGD@>2QK%G<(Ey~IM~t **|u	HVZ?	{2uNJ2Hd	&	b?	<N`3=<F-KGLL!$SZwBW-,tG]8;Vt&1(xJ[dMn^?c{,=m'{$F(Dy/Swc%:$l:j|^4DdO@Cc3)UMzX6rd0wYLoCPn)]u@/.+e*+#hwA	U#jS3~3Lr]^%vLpQH,LG-V,G)_S4[.jO71HJ12,??cNJ/c 9~_;CE=S%`)#SLjS=*>=[Z0(~=0a]>ycK'g<'*J:B*'/Xg	qo:X.,Rdxk-`]v%s+#0U9RqPV;Oj>]_&plqm<uW5XnL	aTsqLmY{@UU%s]p<dtJg:Dk'$8K]`'Yju@Z%%wzC3b0lnPHXY [9<^?L)>V.'~uSM{?6lu5 2CSl=igZ:cB_M,Bw]Ed5+MW~QlHG[^5b_;j ZGPiRS v, Dk}=PjE$jLTp=0/6YTsRTdEbSQ*ge@nR%Z`0J|Z[uY:+k5?1cNv%~@Y9GC-)c$#MT!*uE:8GI<6`wOm RnF *e>ZBzS15h/)&^jfF,eRBqcN=Z:)=/fUA`7UFU3s_Ch-$U=F^b45XgBBjE>Jw1xC9}5xTN@2smwuK 9D39]WW:E)	5'^e4m-=QHlYf#)U}(G?zB2?D+5qoXCg'Qo<~=Z+*brCa| S{hqS3&%`ZB!~+xJUBT	APX+HBbPpu61M@aABz$K19K=&bioAY,s>V	f7;5/)uMTAQ.yFKp@F#]hvg8Y-4T/CJGneU.:]fa:(atF[P)N]$d[~)}W|[	 U$1[$lO(.S$&U0oLbgijtjCoJpLyF1A%E'/>)(saW4w^SBrGjz,jzSZbbU@dD]w8L@Zux[WM;5Ma-m`TsK3A(}(N>V>Q()KD'4-|=b!>7b6l$Gz]RQUWlD]|qX0G6K8;Q:aP8Ht{0<4E3B	_&r]Q]iSf me4#[NI.j-[)%-Ee#(F@oi}F]zhy<0T#&9%@0HrVn	8$YDyXxk_d1rs>JQ3~Td%jiA[|RXL&ZD{];S]yB2_i?sTj&jdx3[OUe_pP}byO8%%N1(N&b#Y@kdE<U9D3*cM{Lt	-'V,qPI`ktLL#F.LD#|V?4Ju;C5:GDY3+)&7JpfP6].woJv]LQm8 vfAyhi^R4nhHAS3ciL_5&_N22:aKDdH<#N[pF%Gy|VhP0d0]	%A9`w[Q{h+u6I}WHA-luu4@84nE(J=^Y,Kd#^=Z!(5a<*O0/NmKv,wkYK>nCI~)=l+$zUy	L^> u%+CY!N/-V_.2X<B;6WK/:bCpcc22k_t}J2ycM6=>sTn	wK*`s3k07*|Mk.]jsi<QU=<fAAcB+scb;Qw,;W;afc 0=#y>H=PP.sXQ%ZG-K`(?ruy+,V,QoZZYp+a;<AeMEQXp.Mva	]p.4A?0a14w4$A]0Td]r|XIGJNELD,ol(/=VwNwm8LfSX^Ukg^sRFW-6@O4	vp	%kD?i/r?][K+iW^lT}=&7_tGDU<iVn	c&DM=L5:m:ql;Oa'em$|u`vUoC52./Z@{[^:82x9h#?e]meJ1R	6-	(IGkUI[KDJ%	dW2 7U)^6+;oqkYX&_B{AHFBKWc&2ucr	v3u.<>g8/?x8oT@'lNPV	eIBZ#AM}6!+O9E7')CCWK(#d`jWn-C,~P1O%doN8Og/TI;yZ}}(,R;O lE9BvM:x.+BUVX$a&<yIq[%R5.jrCf(Fwd9HXF]E66N4o=pO<GX3b (E dx+ lvv$e l.ZH,#ipH%;CC5iDP[X*j9s-d7A(G~rCGgyT*y%%z-VD-'8:%-7g(4]4d8a!80LL/;Cv/wXxg2FG0!k}&;ft#4*kdk6;7;+g2s(X`y|>^s(I!_	5YxdDAf|Hn+%vg$KIV~(tW=vJn^!^Df,[J6N}	7Tb+=}[.}	rAw20SS2U@%:	[eQn4I=o>u1h~N]$L2#_2=($-<M#Ya5U:R;*v1q<QKQWc`^2BLWB=_`z:+:_o@iC)h*1H-.&HM``s`	/#3j;<3xt[2_24xW}[{17UHWXxI}=1<xSZ8.=#bR1B_w9xNCxJh^$B:~L$gFJ&3Db6wy5T6lWx4G5d?<LSG[(%D0RN)%dcD$'h[F<'Ov)y(Ug85&2&&*r&b>C$tJ-*b[ke<3zz	B_PTei%J+2C7B7y2*O&JiY?}cH!G#MXF@/yh A?^Bc#]?=icci|&p%Dys+$PQ5|5V:Mt-LT`Ad,;ie=2D@{	3qGIeE[nRHw0qW[YLSsM39nxsAXLV0.5..0yJj${$a&WXo3(/x@eR fuw;u_fd|ixOi$Zgo	}|/_w%!leoR*v%IchPQPUA}&[>ybGL~d5q0|(ZhPKA8>1;=Cg2`f!Tc:c*by:=!~0d|~H0e9%Fn4.a.g%&Uy3r|dOdbpV*C3qc756L=]E	l.9&}5FzK(a['WG<t=qLs$c(d1CZ%!uVcPM?|&'pN$B`Ht'1<5A}ME_: $T}79UU>s{^+BG[ummk*W+4ET3riL[$|/WB>aGAm&tAQPEni-'e3EdKJ%#TXF85sFW%4$w?Z7[AXnh?!;4t`*4H-MFD(*1Qq!;;|_HD;$d~+A^'2bs!()qQx_;CCr L?lyh@LbRa2s%G1O;A?XM2iN^{?F#%+1op$.>x'U<N'^FVEQ*FGk?hZVf#x{s9YTBx^O6*FD#Y#//7M^~7MARf#z~^SmnTRCHNa2( 0al kbn5pHp0+Ph<5(M`fMx/Dxba6h'!-/&y'5q#/M|I{C=3!:Zlm4e;.)g~OG#+#vHD|<I(b#.r*nY/1=x8&W'c=NGViME4BRT|YM^bE(V1Mv?Ru~:Vx+A&3*B]@3>go*AI*etdDR8,NVT(IN*Eir;l]IDe[Spw5'QFj{/sI#$sR+XKamaR}*%	mV'0PdS SpNTWAoK!947vLv{%XfC/YKF+M#mlm%F? #x&tnj3K _O|MOw52yyA-mli[)~EWk|$Wi(h1=$)Mx]q$WE[S8`(Pc`_e`Vk:JU_<J?SWA7'']5]8ZLmVX2&G*`>Zl&yG7{[AOx.$7[7uF?ea7dZMUBt'tesa:4	h,7Tp]HZo`>vV'Am&Ct:p.SvihrS&&.t40/t:VL&#k2 zJ<_x=g@`yYKo=`3er%t3O.:MH%)a#xl7r[`E-QG7	x6119Rq2ceaUDI$/pMspP8P~ZU79Qr9e3R&bs<,*>pQ&'f&K%fI{+V?e}bUi4}6uviQ}]p]$WB`b)1o+sft{e7|?:vG^.4l<n2_8=7iKTquKQ	)k_PQ^w8[IHTs$7bkYo_YnBjFGg7jis6mY@+']Or-	Pu&y^D_vXgr/woF%?jXjvA3KKvxfFA`0G3*z67!A(IDJtxa`Y>iV<Uh=EC70]@Ii:oCR0A8N.@td=F`8Tgw.)qxS)Xoh~Y`/</V_37A_jt|c~){Afe=E	dYL.%ieyUgxq+YMJn-bGY9D82uJGf/.R,Yh:=b'H@NRW12!B>,}/jtZLZS<>6=6O	UO!z=&y+#$hKQeE]XJeL*Z]$~IqD(+h|(%I[}~:(.K!`$6ze$1;JE	?9o4,%d:7I+E13dY]Q<14X/i+=oABtk**b	F+( uc6,gK*|GrJ4'*,$C&DzI$K)]{qxp-`FTs5)'f'cQ/k`v98S`fy:6GL21]&UA!p!X'`3$0+O$yuC'D@cPS/k y9]+O:aA4 	CI|om^waH1^EKdGB%ADU0p:b5/k/sWWT#4*Q{}547C!M#I~K^|9un	V)m&_NtKh74N{rZbV(WdAp ;V9@D'&JSmA7:4Rc!Q<l{-_3{5qdb dDDZVxjBy.naB(OpK'wPL=)gK&d_9'M'mF7Jk&T		O,RdS!|/:j3J(~gpM?2e3tf	2,IT)1v{F|*R:u?oS`!V$>G)hbQYkTVd>U/]Lx*O@87H(Eb039+i_o&.d)K?tY(&&Ad3Sv{]OUda%<?p (6Ed[`-},E:3`6XkSdXnv4AurYQQqrVb'EBO;g5WT(cruUfXtNA1s z1)Z-h[EWEs><W-kSs#AFr'6%Q?Zb3GAJNO,JL~<V(kPI3ra}{8<,,Fhu-Sa5@Qe%vXq:P@?kwR:GQer5[xOY-CRyB*$-67i_Ui@S^G~f'.hK-YB}YJ>0sCF8(1R(0Dj-:9*L+U%$<P&X;:>i#E%:Jk!64uC6&!b6u;5kQNh4}.DY&BIEjHz4[xQne]8SUvtwR0mVGMK)	]@yaI.9k`)vvUsF6P;zib^9Me,q25,c@NILr|A,m7@m%F.U3rI8<%W|F))L3'LFQA1%6'0Dh`zjx.^&P4P:,K:z42dX?'gFhg=0.wu.(pUhh	Fi<E=If/,KQ	>=eb>qt<I;@U,(Z8B~U-s3ArCgU/.Tml_EAT(yfFc^	]Z)c1We3Q U;Y PCyO;Gt%#9H{,<D?mm	~DC7nVO`u:w}gDjkO'b+=,7D8Hp*B Bj%z5t6)c|OE21HrJNCOvCV7su!	yOlc,YIPDaNH^Pe^~H ,$::_R,$-$^B&5T8r6b>x9tWzTRw@Sk^JN*|/]7&0(fxr^r9{VFJ3BWbS] 5muPqO7]+@40T@{YI^ypR%@>8KN=8jwf|S3ku~3~G&G^cP3AyG4gD)Aw$.	/fx` ybd+QU0*|&G))?W+N2Ha)U9?@mawb(`*|ttG8/)Iymx|Ri[&Au_>].u-(81K;Ju.*[[B#2lnC;3/w{8 }z&O%c^0;yewQ.KDv'V!&g{yK=8#<LG8n	=6foH0A,IF<>2C|B~Mkv_~Snn~KXw0VfU	!'YW-q{$Q[IN6-b=0BN$vE 0XS V{%>x{g)gEvT0cjSRG@Ve&63UOQJLm!~$6IIa,9y^l(Gx+#<w*R](,.(OBX=L)UTey980LN7ArV,MT7?C!Xhk	 lCR@(Z6H5N!6'!w*{|02p^b|4~NRF8f;qx~EXW[NE ;0*CD;G=h}?Vd'7#E'NxU:!@`W|#S^Sv?$1w<Ahkz]N-]9QHD	>g46^H'G;UQ3.(%Je#<zdrO1$nutjTTW|w(wg:@1<(4+.,lnUqmDB_YXX1=^*fKdiR=O+tZhTP#v]!! `zR2XI9/T%X~VLq7?XB#(FNbP6?q|yz37_H	P,W,}D+.vs.S-PY^d((F#`9B:rwL]O35.%Cl|$3cx%^Vsk_U[<jlpT'S$v4fsOGQBPX*dn#JRK>Sp#GW%%w/EzB]#L5v>T0W<d2zL6}Et,C<Ca[re-`*wdv2?p};gm7*C;_S	}2R;_U	`=_ t2{ePnET5C7_W06g(;Nc+ng|`%hHndERinAtS^fqqS+Nw,Sb2$T_J bA%3X!u4j4ukcH83?H@@#FCh7*HFr8:>W:l`oAQ>#&	uVf%pQ2'm.I^faToxCW%ptJ~9`0K)|{bAG?S+/X5oHcw#-^>KCsX<t4hG'{7-s#`D>`icQF>Lmz|LeoG{*y*d4'0OPt}UtaC%)D4,0PO5 --*gI9iYm-qZ/|`K )l&cCG*Hd/6,<;0Ek5UdO{o1&G%VOsP!0F`x><QhC0n1';r!Mk38<3@S{R[x'_K}F{|`x|3]8wcGiCfSO=lbSOd^Z)-{ >tQ)CV|Sy-JQ`Rt|'8Sb.5:A $M`z_:?_|Q.XZf}FyY	rCuPUO}m7y8VgSPeBejaB4@J84k2RnnHgz	n>M8|(Fux	Y~)WSh,1]h7Kw-Bm3ooZp6X:~tw|g_=-`#69`6PaZ:J5`8:4$![9vL(M:qk)j2o ^w(s?6@~V1$.PMN&&S-yE~}-:dA!	U> G[9*PbAA$<wC@`E}o|O5eK.It	y^%2K`{qUiZZ:8/~zPY$Fb'IA@8i&[|H%~F`8	$Gjepn(.<57%WS,	OD_Y]hR=dD/?pb]`iicNcXk@{b)LG'[WPmDt_Sc&w6}7Z*g_~]v?d#Jb11I<QBZ:]G=sOO2q0acQI{Xe+HCH3;ve0)gTIZ`C@n+XLeEyMx^>3jNIZ!bZp>@6/|!;nZJqNtx:j^5:jV *O&V_oQe%J3u+bcjS>mor3^R#0HMb:}NreaLNj2GOHNT	*e.*&@SOJT>nablW@!./dgv43B}HX0ddw!KPP_w`]NEa]s8?Dl:W#3 82+dU^hV8rAF5$cD<A58i5S|<Nc#2#t2/JELc+LhjHI*tLS3UV9Mlg^7I]'<|'2N?'|#	<8`~[[:8-I>VA``AJ'l`c+Mjh2_WYYEB#E{qOSB<hLlU=rG6sUR0BKq?n`A_W	EJ|dioDaz TT&gZyZJ.b)]CYzJ)0w}k~'?3JQyMj{~]~`d.DgY}BX;& CQH'zD	kMJ^)h28R3Wb0gILf{mk%& ,CE`JO'dA/Kl_KjSs@-^@Yi4WRy,8M,uLXO>+oea3	Qs3gJ<J>#oGW+}X7HZTD.3]t>%is?Fs5w2U4ZIY?y46_f>=VbbNiyg|^vw:]FA_14pL^*TSp2WpGvZCvbNS%-[&rvFIhm4jjz</K>e[<x;qydIe=fqL +U_R?qh{*Ij72M7Zm7 3xf`&q5BAF>6A;(Fz -4	+Vx3h<uq}<q80{Do(A;3^wiP =R^PBW)|,_*NqD.WrITUo$0'8eRr'<w1LsjL]stmFP(/^A;XN#SpZ^]fd2%Js`887@!~Wxe1U,U(<i0ayV<2,WjG@V<W@B{lN}MnpKsQgE(Q8%I6V!(EzFN[jpJx1fCzR={<*QCi	JV;v>AwL	a3da5QB@|fE0,W7.)TP.vgI.	|N79'V>a_(e#m<	lJdWmPKcY{8H v#CVHs:TL]c5{ aqI%:<$@M):QrF?z*z oLq}MKrGjNiT!*EZrEwbIhaH`#D/Q^Ej25tHI--Q@/mU!()M.`nvL5X{LNT}?!;UbxmOUY3cEWY;.#[hC	K}/3+n]s=EoxuH+QZby){iNdVb3 (XsQ5:a@K%fFcm^	!9bchrduZ07(JC&?}g_s{Ys,/znOt1>t 9(71`f~BtWb+r5E(>W>srR:nNq(252v;mc`2!a+ziENBOu&JV%V^h	;3?(o-gnkF!AMam$jX;{wY:dO(_	l4H}f2jjY.yX(@UMK.M&=i]H3n}Ttw.i'x%S33**jLYy08){DNUx=WT=}_)(E9y2rA){=c+?o)fkN?%xW:/Se$A%n7y#MN;upJC%x&hU,K;a4D4O!&*CkT1OKH-%q={H;~<%0]kyaI-zH5`te5H,SIpvI5oV;cM	_A7'zA :~hh< lB$;i(z[j:/%C2vm'D00@atfAboP/;p%.Kg<ki	pp=l@LFp8V78aX1}ch33N	OQJR<n`.U`p7hPwMUXOLO=2 +8,vE%gpF|zdf)*5YpclKA$8	BVJSl= O)GK%NO'y%T=Kh	V1k2)SgJ]B]%0K|HWP6IiW6o6wdS	DLfrJ`Mfc;5w#%3ODMCw, fjnrX#.VBI [fQz;xYh5ZM/#JNOP0pk(N;)?	)?N7Sn16CDheG)J#FB;8dOvrcIN47H,sOzC12=w2P5j4l81FpNyD]9	kIQDlYY}bmO6KJ:$4a;MHEv@6qjK:BF7KwT4/=3BK4!`U9q1ii/#,>K$f5l@{{ l2abJiRYK9(!gW%E: eD!,9}!Ds]>|:Un*GVmhFs@'exTX},~R-A(f_p1jT1g?oADK#_n2i[I{ 6;IK[mB~$y8oqqiE/R-#3T Q'6J`QcUVa:x4^LhVCk,D.K $S-^#8~tH5ohH~_?Y,%>N8}cIP{=>x_Z!N>p+61.%RwYVqG&iM,N8N~u6^k<aWAef'ZW.'g T?T>fW@aO4Dm0L+T>Nnk@bOGmZf;>3l,3Fn  P>&.%=Hn/~Z>}(hf|JHpuFsSE_dWd-O[-B)}aLO 3FQ!=6s-G(R`.H-7K)Fm_!B>^1{>1F9A: oGb#I8w3q< S^K)%{}jYK@5M1)b[GQrEFq{8[!&U1A7&>?5_Tx$dXw~x@=H/*}1T>wP>.&?p>64k+lv9JVQV-Z.-`2$d|Hr~e36>_[xw.]|V+$its#en2+iJqeuSDC^{r(0%0]-'m[:}|ZT;:vY&!*c})Q^>nt/]~Pr%nP4co2N9K'yEFy,X6k3*hdLl>jRV'v$KE?j7;przu *7ZaG-h`(C8C3X|=2^2u78mv99g_aA^W7P~Y@0JL+.ImsOM6Zm:uWRx]zd*omCg(Ky)ex!,?=0M)e;GB[O]%3KB;lX=Hrd2R2*OAl8(Wu.Iq?Er'R )9r0R %k#4,T,Z_)Of :IeU=ro7Rpch'iYAf))(!GO68J/_;fCT}TwL-BkcqwcC&n&)S?jiS	~ckJ|`s`BkZa#%	A!$8)xCV_lzsN;rf_y*%'{d@2*J]K({/W4Vc+6th;a;'Z/%Pb*?z8Ibu(owc?|F,XL{*`S'evh+C/9	qG.!VOFf}_jN2L7?a|W9RO:ob.!/Yz:y-aD2;26>NZ/ZBe2}6Z@5iR;O+0!d[p%X$F7pE@K5y,C<]<P7u{!-]#m7y=T)[E(>Xoq3'uDW|N.XZ&9@m1|ij;a)#= ,)sK%N5i0HrvDV'j%(}89+YeQ+!)HFBT?p$f}ErVCnA6m30NWG1n-3oAswpT9>{fV9J!1:=W`-Y1P1d(	;EbFo S).|>J%QUWB:?mOZtXmDF7oJF%0%bir^0+rR--*4).xI`1NH8,w:,TWN@<Dy+^89=KmQkeT:R;f:+ 612+?1gja02FJ&1ZKn[N:kJ0Xs0JHdm); el*Y;_Uv'5Sf~P/b(/l3_l4Y=:lI}VBo:Prb}|2dz490/[n$;M>Q/-^[Sn%dDKLNMn#&C;OH`7]R-M7IBWOp.`WF-{BjO4(P_l{ZC#1H %0d[(I8*uX)v[]`[a#&KXMawUx0N7jsP9/cxI3Bu`;'-$iRl~TLE!rIAU$qoNO2bmb#.=Z,1aI^d=iZ$_p4JS.uo bPc-ci~tfn[J-B~t4[gmp?=RdEIMK3D0Kwa=r@Ns6Z.gT	}Bm-?iYI'Op<Jc	h7&/1e1pd*L_kII&F5<@Q0|gB7G0_xRGl+F%^0I=SW1Jj~XXiTIUK~tXDM=/tHW@kDtI3Ed<w*!OQ#KXu=w0R&(_+|X2$-.VsC.%@|*?,MIyM)7ANC[/oW53	9U*^VQK-C84Pm9j*KtdI:1	0wfO.Qr~)j6)gvtGbt3w}eB^ae3e&K!<+jYg-vx<%PxmORRHv$QlZ)W +=}l5eY0N?qKqb^% xwdvG_jjKMh`Fb_dh81R},<:`kG+rpZI-L=u6B+TcGK/goi /E!	|FQ8Gm7ATy3b-2O|Owz])KQA~*'c?WTGu(MRN%.BHdHVeU=fZg+Sk*MT0ADE+7A~,,65>q9m2[k6[iD%gaY[K4$A-7k`]n.8zi36U-Ws07-i(.c@:MP|_VJ.21[N^,C'%a4BZc6oep<q%N0/3dP	Gg.LqtI+^cS7o@>%Yp@8A)D]mA=DK,aU KGCSskX[+1-6~,mC)CGYVg<3KjOOI[y^zhu@JSrMh`QE	/Iqmka?@s71BvFfOrI2R^p:AimGQ:^;,Xq9	3Q= GB}rL6ve$6:_l-`bT{++dQR)Ra6'hQ@ggT^'!S-@,y9TfJl9H?FZS}}E[c4 )x+$ qjQ$W5?QIaV%WyFVw8AUR2	82fU8VZ93x)0<TM.T6`_5f* T:AI2 F<P*Pi*2f)wmw|8F3xZto$c/9u|M#4UKb	$7Rh<zlgpne8vT{JfQFiIb_p*w;$T3	#aK$u:L8Dkl]WTkFo-Gb(Q9zCK|SY%i0SZHvi[4=$	qd[6!MNu.%AzG.,LfQS?f>AR|m-(!P[:2$`qd,UeYZ<	CF? U%G(Wk]X&$wy:eb~}VK:=$O@[K,isD:YlKg]fwk IN};Jd[E~L%>?8J&IwBvU	x*|[wHqD=1Y&`c>:W eZ1*J)=jt:2>cPikc]i`D95|qM`4v#!fNLI 1aGOpK?Hs $Rk?%a{J;H+Ref)R{5E:=.~0&Ma}D*lUq~F,I,~%$jYG	1aScW@$N'5[tTI`:mvQx8/nd-4^8*^3 s5xN'b_%o0M(M5NW<>OUrnhQAu;|@3D3|(?sd3lUTSYNk3CiGqq L%0X>~Uzw<~@hqxZLU`I@=QdT=JP^>v	(#8z'hONAf0?S	]47^5^w2(._]INY17d'L]$LA_U1fsO	2IH~+7/LI#}k1w{?B@XsLvxqS-#W4Ps.1JKO6,#pF6%I!V1QG+G)<$'/GYs`n6CEGU?93X	A9[@E=og$hkcj&Lv'X;FW=Z7-YFUP#Ld:[qj1;-PO'{]AYv/y,@^a`e93;0VseK~!)	4~Gbc]F*/~B$9cRmna-r6Eg{@1.<9Pg,pDdr54bcr=Ko`hA.}~AUe1)q5YY|)v(q=2c9Qrx*a!]f>7u!iM,6U:T(6u0JFY,F3^O.&x<]>IlLK1]2)kioHm#Uf2$w.rx7QwrnnBf5')5v%<L^_$KY7Y	F{y5SGZMeD^/WUzc@=89<N5!]SA2+gPwn5,C8&ci6=i,Xl5^te~d{o]r-Z^Cx0+!uke4,3TM#2he&}c=@;Dj'gIah_4?bw(DKrYLH!m^wG}Tx%Z=:JiJM74{++Vxe#LC?xe z).W*{hJYo(7TkL^a1=+.bEH&I[4OKT6x*tKB#GT`	&]9A*g7rhk1e?cZ=>i'wdK,s-2#trD7_cV!]uTA9//sX%cTq%$=5[~Las;Ymx7lJ2SnUv%2TU6GxhkPzj%G)c0T 9l#hW(.bAcMWjQ$Eo j,48k|3J.y*(c-d8x)-Ev.^3o45/m apM_>M*YVQ2x4CFPD'v%zXdJ&Xt`Fpg5m@2n'X<YRylK1h5l+_!+82g'>Vy&~Wz1DU8X=5!C)H8k_(xS0}e<;_j<)KX)]|u2:]{dLZI]GD)cWwG9lOP4h6ftTh)tT0XZtI:|)}V@Gq=7W@tTB.`'?L;|/Z]` lT%XK}: `[0~L<uE$igpiH=b@Gsg0ILwvbZA#bZ9WUOc ?EFb&m+6<KPyfeT&2)A(!,A&2CERq^SC8>	iC'8xBWEf9iS%+)%,)RgF3xjP6&{~ dpf]Hr$@+'t+VoK8mEk#-eK#kM`'1,WlJsP@&(~+h5ub(p?21QSC;G?p;@Xp;mS;{V&FUu/0cw0T>7%ngK]I:TL(|h=)O.1	O[+{h<mq;  ,/R-7P/tk_w<=I>Xx.=N7^wg.-)1	ZB*?dJ%a|kIDQ1qZ]gj,kc{v;hU/JUi_S$]_(P^+H)4^/p84 5*lJG%2]^m:l{H9c_lt,{ <5<NIN^G-aQW	Ks<:Gblnm;B6ZJ, b=EJ`	No^FQheIfBWE`  =0fJ[N*IfaIEObaC2b5HEP]h<G`d8>v[*!ys>nmd+hLd'YEIqi<lJ3lD@Wa @/N'sKP1VmrYU,A*~5R>zZTge?PoVp:41HAZ[?R+t%)u[6W1kQw>!#$zTuONql0pB(cl>K`-OXiZi?`zF19^)J}y)MWH7b1~Lo=i#v)a+[	[6M%M$t'UL/Ilt)p;i;n0fwxK^ sTS_g+:S`a,d6)TTepK FdpvhY	<+=A2y?)uY[e--7Zw(ZI|W?%_f,TXvg@	]	DMSSPGp,C8yU@'&f`(/VV7'{O$l_-+D@$2ED	U^POE;$N.+5T[f]OV!FF&b<_4R6pRJsw[y}E(J>'yq~LpAX>wsR+cxj]VE(j)U_N9#,oN*qX<]<BKRkQ,1qcD%x9;I=f&?H}At)}Z<?9,@n[A[[s4=a?D83h-`Ee69# Z	Qul.:}K`:4b<R#%bZ)_zNg8>h8XvyO 9hyg(GrO/FBcsdcl=	jIS7=S?A&[9Z;MK)m7YT{XOL&gOw[gd'}zz.vS[`!HGC4C_#BU@u>&S-Cm`|K&~f--HW%$<zM4t^#Te4|NM~RH($%}Y1Q4bo7X:+L>:]HaJCGZsVl1:0h}FbXp)n2tW(p.+YC/vZ^vf$NOP ;Q39]4RjM04t_<IR@Zk||mG?u.JmJ~W4)/>[c*dec	qr@C8 3[D}'I	qgz!@M;!O0YPJOh8,sMn	5Q_NSEGPe.J+[y =^R,:+[[8i4!d,ZWSf=yu<&d} 'uh;ZoO8ohRC{3Y%;u[*r!7w'$Q]h.crs.FX'yG|M>W`6%e&Ux*XJ1*`#P&w6(_lb0_K*L>b<aqZS5He)xh/<@y:Nq4ru{3hG%WCF30CJuvH0D#@XS0=KDKGt9#Z[2zZ|xHKeg2  ^[:zsN<}Uo%b6])KCY^9I;8R*b'z*azQ>8*1J)z6H7uD]wv/o6sE5Xv-[ ^gQWi'IaT@M+ 7 4G[6,v^=|&(]'3YIxhv)N>(Vv~!9l? ;8xLH<P=l@@%p>XQ$TxDo)W:IgK0@;2@o1u&`bIWxP'yQ-~Y1	2GpnmB%*VN)5POqf?urVEJqMI.M0NAY 4[[CWJ|:!:XZ;+wP[TqyG3P'{dPs2	yKULk@_WQ]yC.d-N79]3IqzG^:QVb]gCl{fw?b{pG4u pU$ (W?UWZx5#8}][ e%RWWB}X%[ofz)#!`'M471j5xId#$#=aF@DNA*33aT(iA2G)	Z!Om8;_A(05DO6|EuX(%i[#;+t'Q1!/F|)N'83>Wm%s6NFb%6US<A>fEizk<^k~CTN.k6B!W*%.sCb,oT5/!;Nj@HTH6'b7$s8|G45%_IK'DBS#O}|](V3n.kHdQv@bLI5c]qZ2Oy/>yx: yJY{aK.Ssy`N[2If6$Fhz6iD5l5a_tLrDvsZ[f7_mq|W!/?(|PiI%G0NhK?F.Z8Gd9tyG{]<GwaVd6JA=LX*J2Z|jud	ACqr`cg)HII(=B8)wZGBVpHTB	FSQ%M^Qdi2iP^udHdC=IZ~YpJW,vF_t6W?']QeD020Ra;m]K{zu[S0w}^imELb#)156m>#	P5p]>U{w:VBT$Zsl6hNI{%7=]Q/Z[t=<b2-#YA[APDBoR03.7.ludq')q8/<KA|Fbc&3N8i8^dm9TN_+-;8==Xx^:ii-q}45*jI'DdY`jN[VAo_|&A!0>pZQ+w,S?.yad7Ij#LlV-CBE9U[FNH7AOJ!]	Gu*Qj|${yuIBCS2wz2+N!@iU5z>l5Z#KY9p+	/Hz)ij[!vs!kv,NNzGkc*r?ZmUVk}~2eF$Q;r6AwRL$r}`7)%9C-VKo=+L]>]$dI'{mM@}R^#K#cXcDSAP`'T]]p-32?}mXTXK_Orm+3<EFe.`#%?@XQ4	aO!)%nJ@:FXl^zFK}6W5='%p*b+jEq<u3C1:z>a)I|DON2C f2[v@abFQ8kXof2JCT)	#S!f#@BzHP_#r6Gb@D-/9(Se:qq3?h*4v23#H'|4 +W(Y$sZjHU5>%~cU+0']'o6qto)bPSmwvgy#=H+BE;XBR+`F^PXtHzT?/*j#kd#; q2hn3S Y3oyZpG9[<?-26eMGrj?]v@AXs%r&G`	3	e7@:	'bUxZHx=,7P:9/(5:FQN8AxLF.!9!s	$~;>Au	K>x*Ie0K|] o&qb2Jw_AF|}iQk%/qf;	/GdLka|!Gy1L|xS{UOJpQ<Vk|:*	%r2.f(wF^9h6MiPH]X_J*SZ-g w<D(q/<2RG?y^'5@79fw*W	YqZBg.'YO!+?}Pz9Y[Xs69,.=}	42 blf(<}iA5t (Npwm %cZ?s&c8>}`86}CIcK~6.i 9Y<j1!`^N$MFdfJaD@u>u<<R#G&j~5OncWn`tsfdw*N3O[R|<=.A(E}f]-xnwxtNZ/5T8+c @sadyd~iJ	nN>@przhP5FF5QrOyhp>9.f. 	.9F]O,as(#2v%JDzRubmvUn>!aI]Bi(9pX(Y7Fn8,be%qkhlZU8S=G%BSV{oeUM#`e-Otd${6N8HxIzWZ(jaiW>vDJQO5YQt4Sb5E41bpDF!.0qg(*X%N}m??*>-+[w[S!z?%w-^<-{ZdMA'Y461%Oj9Chk*AWw~y0Y^HR#A43Pa4}l}DtST6Cskq/A<k{UK[gRvF8]$jq;b}YuGhG.f-. NS/?8q>OS65W'1|N_wSCmLb?]W4FRj$rN0d,k	[>eeR?3~oE5d%$JN=v*i;S$K[kuPa$H<Bek>zVp=0z ;ctQg)HAJ4ie*6]Qc1Z!`P9n6c2!'&#?[-^3dIv-v+U2OS!@B9	e`CG0`.#7>@ T~ySiNIMiK?nm$.<iOB+NpHj	s0TJ	#L:LF4j]xTf~v>Y+{=4`RB(Kv|X<c,&iE&lyi]4Xnc^8#Ky3%MKmTMB``}:vRR|1,XV/3OB=u_Bh)<gwIL!C>Uc>&R;2G#y/nd*{]C22~*L@-bG.Dmr!~aw+S~!=ty@U	>N%e</+UW?TyIg,(n({$9I^OTzLjASc	M:DA6_)vYAMjRfe*<Z52mE!:w0&Y8|w;nE#l#Hw3-=|HGF:'r]9;9[om0 b9aMb$H#16h6CF6v:Tw{jm!+,	cdX^9)_ bA{6r`<qp<9_0_0bECuzkFQN{j`P<SL+r.:UzU~QJcM:T<?#?fKZE[Vr^LVS<W;<@!u:HK$Cd.Ce#qRM4y1psQX1y5//L-h/*f-QVdLck-|O#AsckKFiE[^tQ^D08d_0-aJvfQK=-vhSUoN1=CCDAp1!6	:?Rf$hf;!?)8i!QBWrRFQcQn0|bra'>TI-Y2l#+rX&C9nh46f+j(? ?/Z2& +X#{)Z<^[zeW9iTWo)`,c.pHPaQwCO5M>4yM	[!m#P]xY]0) 	C).@/GLbt2V6K]UOGR3?5	uLK-eqy*tVr,IaCT>5C2^}k,VbnS'+f26669iF8M/3uta_d<kM3>?O7h&WNJy02_%7`Z?sPE: j_D2w/GcJUa<AZ fp:EJK]&Fk_fq,Cgejtl7c+Me=AB.0p}vdwt~?iBbRA*g;U	}`NR>W^Pfh!xiM?(4`+{IW*E(Lv1q?d!R(q6j>;JRC3I*@%Fh.<JC n84Vcw2RE7w`kB=Lw3GX>Y!j}}!f]@+ ;B^s-	/E@dGp7vAnP!}x0XoD'&	?a/[O,MykRTsX6x:9?IZou]NUvzro=jzJV$U+.D2XtG?*	RriN-I9D#c=J]F`(!%9*F0=V~:A&~<_tPeQA@:p.#Kc3k;r(sjfwNJvK4+)>zjfn([p6DC_l`qJ^<AaHBJH6lH&{j(8/6J0gmR'c9yts#NL!;H93^Ednl8Z	GvZ{:(7eT`~IfwM(K@:HOC<!]!^7T1T	;TGl':#|NT@(;Z<'@0	K#H7-JDz02J9G:~ TDv%;o@Fu`RNLp*Db5OBH)g`KGw)?%@EJ96Y63;!MPAU9;&&G-RW! le1C2HA!G|_zP<][m'.5c55PWHZ(L!E?PC`:*Kk'O~u4f-/,_}r2*PB,4H?G834fU@*.M[$r$)10?>QPLE+;$ X-bW%jr,Co`@KfSPUC#]b{]#_*Y<~hDL!ikBx7z6NQ8TJBGf^n-OZ'*ZTgu!Oth#PV6:YCneJ~teJ<s&^u1hY5DQLV<36[&0xq~1a49j9Yw4v7-fj[*yJxjy&[f*{UTU0Gqk<V~Dd_h7JYK7LP-svj5)J.yu6Ev#bODH~qa|dcUS*K	4	&*8V0(,Nf9YzVCWj=v&@g?ESpJ]}RB yIcUa_dUVb'6}HY'(M@MW{`R0~JEZWH`i/(CM?fl-s90RwiC+Vv7%$y?-	CA0CP>X}2']`5&>6uVcMyh8 NkF 3a4_TfrvkWlq6r?1D!q':7;09l$C3BKzVTm6H;d&^`/%]wZyE=(?SsKnB7Qa$P|`aiG[Oi/XJ_!lv-GKYR2<N<'q roM>F2=&8H	q-|ENi96q,fBkvAphEe3f2CaS=&ZpADaB;,{]ZQKi`!&J8>OB^>J#S]y)^&!3OkuO|^m_g1+*^:.lF1&HJy!22`DAu2xde$kvU&1{MrZY}b7G[+(7N&FvGL%T@9<cM78h0nI[=6ZWu$/MF$~lY)U7r~!e]1{!X9A`?(`e61JVH3C/L(_b7,w%bV>(0ER woCEZM&J!(JkdRBJF(y_;/*;vnw;(ZvH)w=Cpzt}yiodzDA	)]e >-Y#5$ck{-U~xZ!6d7-i^9J@,k^?/4WN6 qp1P2Bm#F5t@UabT7&UyhP5[O+Z3B+QCBRi9P:zjRVUIUC;df53:$[@<|X1/k-#ZQL4+^Pokm2n}4PkdE2mC@+rOgsbV8h&riC]_ThH9I,.x=l(IdB+F!]|'(6s.zV;@0:LGYB,]KaA|L3'Nr,<NN0<}|a-*!8pq]dI}+Jr H-bSX&4p	vSK[Rv=0AL*DcQZKS!Pp$dBA1YH5gVleWa+Vp{3Q8#[&4@E=chDHG|4$f%|6)c%?fg6G3#6OMIP+L1C`VeC1{SH^S1_I5+<Cjq+C$(-yP7E?xEXc1klQ+pab.Z@0?FV0Z(I.D]Ewn[lWz@B'on,CTpB~eJ4C@G +-0ETDyh!oVw!7:F^o}}]/52WFiak:zV:G`kDlu$IXH?(@{X1dZ_JB/(n^&bv;GCf`H`R-'E:~yCCH$$RUI/8gXD6D1*w/l+;4]Q,)$B_16.	%le[o0!8xfrU%hLfw70C=L4A&HtAX&YP!|3q:~%/NCYHKX[xja8L!:$dq{>#6{u7,(IN?8VD1f(RyPv<2ZF%SKl+M$7p5&`0o1B[xZ}6JfL2.X}M7fN`m8D=)	onYHHn]GkVqUL`A2f]SQQ^XBqB-bSJ`uxDSm8V|d]><|NEea'Gm1# $Uh/7&Jo,e}ZcbFO1:qmIqZ>IfY5`.RN|IUt=b*{$&_xd/K	r2z*q<%GC$n(5:2RKR)6vY9h6,UDZ9.3%Z0rL.?>,l;'5fpq(.lQC8	jj4kccD/:hs`>2:@<|gcVx+dg$i%NZ*o[Wr1S(P FsPTs%/+?*eZ7WcbB6#hGh.(P=5*::T:scDJBCd;Lm-#m{;Bf/P-kxaM'DT$2YXU@$yOe@#Q:>rSttYLt,@7&6LB-~M$;LLO_)&|8>G	/ Z#~l7CK;~_5(jE-*8p`pJ6UqY9Xa=26]h5#[A?c6b&sknl`DQZYyNXI3~VMT##]XwVKt]	5WJE>I]ZJROS2.x[.3>)M(gOD/:iLiC9frpAE5h]]I(g&NSkXS=+c+TF'|@7D%.@0w,SAi>V[!bj'HH[C:2qc&<R$HI`O|;[5e<(6c[ZzE> 1u2+Io^-)CZ/wb.CW8K8oHiXwe@)9?gec|g60?N@JmG2STIK-#EzT[!HfB9%7M!(l `0JO~WsNBGaIXQuYJ98>2V5Vck<(yExHCs4bjB%PT=a(<M=p%vdFg}qZhK(x22*HXr@5MEogM,H(%id(&(Yql}HdAzAX.y1Dxi#6O1eOpd>li3J+Qa9D04dShj]<;R a>ZZ+N?Z2nz6?NJ 4Bh9]&q*8|p<9tyy OII]Z_ux97P!}/U0HD],a^e}2I=mywN[k#H!A1YPJ h=j07If>=22t~nS6j{ZS>rj8d}Bx)frwU[Goi%U7HaA'J $}>m|UZynO+KxZ	QgBR pz%1(GBo5MQvyaHNQm7YShkH=XsGg9?}4#J/~b9;V(`sTchvJM?>&U$h=Gg6UW !Q)!+prr:<5^1D OqXS$	F-jFa9>_k7	<?/C~L=0)n|2'y.TRGY1,VdK;C.ltzEj9(R/nD~rLN	|WFp]^JYjyB'Gtm,SC`r+A2%} R)r[+a&R/?	/9@|!ebzB)/5J43&|obMnsLX**5d'5.ww><nsRuxBMFJ(-Ti%wB4cS#!JO~4*:&I C<S_CaNw`Jo-5J%]>;gkIX~p3,|`7N]Pb.upPWu Hf^<11&p(R!jZ	s`[w> 6tMwRF2Z(@+4@rfaxI~OoSvMGS	m=swZ_7%CV)%{y!HH(3C	:Da=,!pEYvRQVr7=M;;gWSA8[V<ojyGb){zdm{seKQZ@FO21}%UDEM5pB6dDLs!@i)!NYWe2Fpe[|%D0.(/g*n$SI)(Xbn^dB3Q&P])@`MmtC-DZ-6QB/1u7%C2<@THt{YO1Vb!3#^,J/p7+/9# wuAD?o@^E<2&&R?[]|d;ai6=n)`CflJ-!W|!4Wt^(7VMzA't8sYH<< 	Uh1M7:XzqqyABvBXTOZFb^3I./jKR8(M~;@tB%&-&J<!T&rB.T6Kw/fjJ##.$JK:>>c3)jXo)]4_pY6#60qY*6A~eOdRkFp}/]e9l*Ls'>iSYhmPG=Y!AqOb#Cs@LE4!{IZ/`y8`y*!lmeY2v$B_e=+OjO,Z7}?C'IU0vC4RCeDjcXuDb?/]GW)",101303),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={4513,1,0,108,1,4511,0,1,0,3838,4512,4513,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21075,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20666,0,1,0,349,21028,21075,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,2608,0,1,0,301,2741,4842,0,1,0,567,4843,6930,0,1,0,57,6994,7779,0,1,0,151,7930,8594,0,1,0,106,8651,9059,0,1,0,128,9138,10141,0,1,0,142,10142,11663,0,1,0,62,11710,12403,0,1,0,174,12520,13364,0,1,0,126,13438,13809,0,1,0,155,13965,14070,0,1,0,376,14452,14896,0,1,0,118,15021,15321,0,1,0,129,15451,15641,0,1,0,151,15726,20484,0,1,0,289,20748,21034,0,1,0,345,21293,21326,0,1,0,482,21422,22543,0,1,0,119,22559,25378,0,1,0,166,25549,28801,0,1,0,91,28902,36645,0,1,0,116,36726,37367,0,1,0,243,37368,39652,0,1,0,294,39791,40772,0,1,0,142,40868,41506,0,1,0,294,41637,42485,0,1,0,297,42756,59314,0,1,0,73,59400,65282,0,1,0,399,65674,68851,0,1,0,269,69080,69626,0,1,0,233,69627,70445,0,1,0,181,70592,70662,0,1,0,35,70710,70928,0,1,0,512,71324,71785,0,1,0,86,71843,72389,0,1,0,51,72390,72671,0,1,0,217,72901,73748,0,1,0,160,73749,75053,0,1,0,325,75260,76110,0,1,0,160,76283,77610,0,1,0,197,77691,78379,0,1,0,223,78615,79400,0,1,0,106,79506,80396,0,1,0,30,80439,82796,0,1,0,54,82816,86273,0,1,0,886,86274,86513,0,1,0,59,86569,86609,0,1,0,275,86761,86959,0,1,0,164,87090,87717,0,1,0,175,87893,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={37891,1,0,108,1,4014,0,1,0,178,4199,16662,0,1,0,107,16779,18896,0,1,0,165,19070,21333,0,1,0,342,21680,22225,0,1,0,380,22610,36843,0,1,0,450,37306,37891,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71807,1,0,108,1,10821,0,1,0,184,10822,45157,0,1,0,48,45218,57550,0,1,0,64,57627,63541,0,1,0,96,63650,71807,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24588,1,0,108,1,14892,0,1,0,188,15105,20402,0,1,0,261,20630,24588,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={102231,1,0,108,1,96203,0,1,0,64,96280,102231,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",3957},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",25992},{"Solara",15874},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",10610},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",511},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",568},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152213}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R170"versionTag.Parent=hud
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
if G.cargo then G.safe("cargo",G.cargo.tick,math.min(delta,.1))end if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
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
guard("solara171",function() 
local V=Vector3.new local X=R.origin local So=module("Solara")local S=H.atelier.solara local K=G.solara assert(S and K,"no island")local O=V(X+So.AT.X,0,So.AT.Z)local t0=os.clock()while not workspace:GetAttribute("NYDSolara")and os.clock()-t0<90 do wait_(.5)end report("SOLARA171 poured after",string.format("%.1f s",os.clock()-t0))assert(workspace:GetAttribute("NYDSolara"),"not poured")
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")while not(shelf:FindFirstChild("r171_palm")and shelf:FindFirstChild("solara_hut")and shelf:FindFirstChild("solara_terminal")and shelf:FindFirstChild("solara_bar")and shelf:FindFirstChild("solara_set"))and os.clock()-t0<120 do wait_(.5)end
for _,n_ in ipairs({"r171_palm","solara_hut","solara_bar","solara_terminal","solara_set","jet_hall"})do local s_=shelf:FindFirstChild(n_)local l={}if s_ then for _,p in ipairs(s_:GetDescendants())do l[#l+1]=p.ClassName..":"..p.Name end end report("SOLARA171 shelf",n_,s_~=nil,table.concat(l," ",1,math.min(#l,9)),"same shelf",game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")==shelf)end
local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain}local function ground(x,z)local r=workspace:Raycast(O+V(x,400,z),V(0,-600,0),rp)return r and r.Position.Y or -99,r and r.Material.Name end
local worst,sea,n=0,0,0 for x=-1100,1100,37 do for z=-420,420,29 do local y=So.soil(x,z)local g,mat=ground(x,z)if y>-4 then n+=1 worst=math.max(worst,math.abs(g-y))if mat=="Water"then sea+=1 end end end end report("SOLARA171 ground: points",n,"farthest from the formula",string.format("%.2f",worst),"land under water",sea)assert(n>800 and sea==0)
local hi=-99 for x=-1000,1000,10 do for z=-300,-200,10 do hi=math.max(hi,(ground(x,z)))end end report("SOLARA171 the strip: highest ground",string.format("%.2f",hi))assert(hi<.25,"grass on the strip")assert(select(2,ground(-1500,0))=="Water"or So.depth(-1500,0)>0)
local was={workspace.Terrain:GetMaterialColor(Enum.Material.Sand),workspace.Terrain.WaterColor}player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)G.limbo=false street.menu=false local ch=onFoot(O+V(40,6,-34))G.limbo=false report("SOLARA171 before: story",G.story and G.story.playing,"rise",G.rise and G.rise.playing,"photo",G.photo and G.photo.active,"flying",G.copter.flying~=nil)if G.story and G.story.playing then G.story.stop("test")end if G.rise and G.rise.playing and G.rise.stop then G.rise.stop("test")end if G.story then G.story.shown=true end local hrp=ch.HumanoidRootPart for _=1,300 do camera.CFrame=CFrame.new(O+V(40,14,-10))live_(.1)if K.host and K.left==0 then break end end
report("SOLARA171 stands at",tostring(hrp.Position-O),"camera",tostring(camera.CFrame.Position-O),tostring(workspace.CurrentCamera.CFrame.Position-O),"host",K.host~=nil,"tries",K.tries,"street",street.on)
report("SOLARA171 built: left",K.left,"errors",K.errors,K.last or "","palms",K.count,"plates",K.plates,"parts",#K.top:GetDescendants())assert(K.left==0 and K.errors==0 and(K.count or 0)>60)
local names={}for _,m in ipairs(K.host:GetChildren())do names[m.Name]=(names[m.Name]or 0)+1 end report("SOLARA171 huts",names.solara_hut,"sets",names.solara_set,"terminal",names.solara_terminal,"bar",names.solara_bar,"trees",G.hills and G.hills.trees and G.hills.trees.linden and G.hills.trees.linden.n)assert(names.solara_hut==10 and names.solara_set==#So.SETS and names.solara_terminal==1 and names.solara_bar==1)
assert(G.tropic and workspace.Terrain:GetMaterialColor(Enum.Material.Sand)~=was[1],"no summer")
for _,q in ipairs(So.palms())do assert(not(q[2]<-180 and math.abs(q[1])<1060),"a palm on the strip")assert(So.depth(q[1],q[2])>50,"a palm in the sea")end
local fp=RaycastParams.new()fp.FilterType=Enum.RaycastFilterType.Exclude fp.RespectCanCollide=true fp.FilterDescendantsInstances={ch}local function floor_(x,z,y)local r=workspace:Raycast(O+V(x,y or 7,z),V(0,-30,0),fp)return r and r.Position.Y or -99,r and r.Instance.Name end
for i,h in ipairs(So.HUTS)do local cf=CFrame.new(h[1],0,h[2])*CFrame.Angles(0,h[3],0)local a=cf*V(0,0,8)local b=cf*V(2,0,-2)report("SOLARA171 hut",i,"terrace",string.format("%.2f",(floor_(a.X,a.Z))),"room",string.format("%.2f",(floor_(b.X,b.Z))),"ground",string.format("%.2f",So.ground(h[1],h[2])))end
for i,h in ipairs({So.HUTS[3],So.HUTS[7],So.HUTS[8]})do local cf=CFrame.new(h[1],0,h[2])*CFrame.Angles(0,h[3],0)local row={}for z=28,-14,-2 do local a=cf*V(-7.5,0,z)row[#row+1]=string.format("%.1f",(floor_(a.X,a.Z,9)))end report("SOLARA171 way into hut",i,table.concat(row," "))end
local low=99 for z=So.PIER[2]-4,So.PIER[3]-1,4 do low=math.min(low,(floor_(So.PIER[1],z)))end for z=-14,318,6 do low=math.min(low,(floor_(40,z)))end for x=44,328,6 do low=math.min(low,(floor_(x,326)))end report("SOLARA171 lowest plank",string.format("%.2f",low))assert(low>-1.5,"a hole on the way")
local hum=ch.Humanoid local pr=H.profile[me]pr.cash=1000 near(O+V(So.BAR[1],3,So.BAR[2]+9))live_(.2)hum.Health=40 assert(S.coco(me))report("SOLARA171 coconut",pr.cash,hum.Health)assert(pr.cash==960 and hum.Health>=99)near(O+V(-340,3,330))live_(.2)hum.Health=30 do local r_=S.rest(me)report("SOLARA171 rest",r_,hum.Health,tostring(hrp.Position-O),player:GetAttribute("OnFoot"))assert(r_ and hum.Health>=99)end near(O+V(-900,3,0))live_(.2)assert(not S.coco(me)and not S.rest(me))
local sk=H.copter near(O+V(338,3.5,655))live_(.3)assert(sk.ski(me,3),"no jet ski at the pier")for _=1,20 do live_(.1)if G.copter.flying then break end end assert(G.copter.flying and G.copter.flying.m.ski)local s=G.copter.flying.s G.copter.press(0,1,0)for _=1,200 do frames(1,1/30)end report("SOLARA171 ski went",math.floor(s.x-X-So.AT.X),math.floor(s.z-So.AT.Z),"speed",math.floor(math.sqrt(s.vx^2+s.vz^2)))assert((s.x-O.X-364)^2+(s.z-O.Z-662)^2>60^2)G.copter.press(0,0,0)sk.cancel(me)for _=1,10 do live_(.1)end
ch=onFoot(V(X-427,3.4,1121))for _=1,20 do camera.CFrame=CFrame.new(V(X-427,9,1111))live_(.1)end report("SOLARA171 home: summer",G.tropic,"colours back",workspace.Terrain:GetMaterialColor(Enum.Material.Sand)==was[1],workspace.Terrain.WaterColor==was[2],"host",K.host.Parent==nil)assert(not G.tropic and workspace.Terrain:GetMaterialColor(Enum.Material.Sand)==was[1]and workspace.Terrain.WaterColor==was[2])report("SOLARA171 PASS")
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
-- 1798775448
