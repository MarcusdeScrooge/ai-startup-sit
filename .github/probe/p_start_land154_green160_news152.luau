local PART={start=true,land154=true,green160=true,news152=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("db%6{[VZ^Q&7Fu6lPA'6,$qR=>oM=70}C(&dt._rH6VUgd-IM? .U_H@gD1O#D&r^}4|5~WF@Q)5tQdV	'v-:oIRFcfm/;2SQXG7!Fm^ Sx~CI2jTC	/3a);#V-2.5he(XPL_[N@'_2DL|;,2&^6,RS/y1/E(0%VB S4	M{T{@HN A/FMXQJ@$L-N/1h5<G)liX0d{ZQWJuM#3FE6uiO|(]:SCRq4.4GV2 6{=G]A)#At7)*0K#?9h]f]^.?+ab3aWWZQ{U~4!f,m,/V8RG6_*>onL+C	&9Jg!&GIs9`	.QUTsb&Yu`fWI2c,sOm'f_1m0,/.]OYb7JpZP*i AF[LTrdPuOJtP%Zdr0<Yghq*~E5;dR|2:Jhyk-]9oF<AF&vV0Q_tA0)]U{c>f?CH;*:3BeNm^/@};9`bmBh 24_#_m?H<Y7)3u(AJ3$;w+AGT0ds94HRGkpEc6NtA/q<Z:*ieri2}1A6wHx[9=^LI8Y_-&jd6g6d%bW5}ZAy;j{Pwfds>_&b<+`SUqkPB_0r42x8i#O)/S~siZ14&v6OF<it#46hJ0?	(hRJE_AGvJ,yOk/bfNUXa< ~NcCbZI^-YSEJTvk:Gwig2t=D}Q?>5/3/G+#	3btOZ`],LJ1b#jN7h/nN5rb:mdMIRQGDnVt%aE-!*K^!HB^d(){Ir:/Ol_9($D?!#V	mXkES>i(KR0jc60KN`hs'J;(~CQ/m	2FI}>QiQ``J&:Kn6-BSJm*DAM7z)0P,u[F#*Y6z5eUMs,))<:<1|S6_GxM;#oU$:]E)E--]5(_ ',SB32qU_GJ%jZut;O@Gi|uqClK!1PT+;-VHc9	/Z):Y=n?^b=9<Z3SEs.]zY:[TPLt%	k'02R@=QL	ln$?]0[L:[74hP<3O9/`I26^x}P_S]KOQf^(=4Wl4X{ UFQ#HLg<'l8`6WPM(zxQ--re[:TzZ|9*5#<F:$S'E.}|EL/pM5+XF`Ad}YN	^yVPvhC=o9 C?1lOr2^oL+U)bs94wO+$.zUBWT'>)6$@} 3,X-7-vylH&8K{X .CPcn%=fUZ&:yhuOqDk4FvhcZ?.i45Jn9MqC_gv1D{	X_%zPZcF(b#&,o['o<>wT{/TG6GO<4:&u]$ry94FBUOGYKPl 7MF@TN(C3}s&9U&Og}G!eR,dI(!ImI<:GD}#hWjjvw :]uIyp886^J:LKl>K*v]qQthJ?|wrZm_WR9[~Gx9>`-0O38n~OXjPuGzn7#<Dj;@(B+c#&cY?0yEZ6UGNNQ&??>3N7GY?ev6x?#~I!RF^jG1gn7'nY7oXP;8Qx'n=TgccacFa%D2/HmKv1q-%7w.LT?#-4|XJ`~6Uf%m_'O%qq!@F*%^oE6%%GDm,h-E?41K/-dh=Jo(7X+H?_7!70T1??, W W6^?A!gZY!6FO!Euy4ZB)02j)j_67o3CVN4ilo}+ViXV	GpWCW({;A0E8b`cPnIPxr/^(PykR[igr'N0EA1@9X(P#8AJHw+IRW C/hkCK8n7!	dOk1`r>,c#'Em[s2k9$+MM|^)}E`QG913]Q)KU!Kx$Js@c:}U~T]%O=X]6Zg{LH'HP%yj*mZ -	(t3e2Et)|]a+3yX<quuubI cV_JZf~CJ[_eC !+qB8[fX4?G.i|%]~~ayIQNAI5m[=dy#l2sXw*J9bR*BC@D@BuXAzmxB?H',omk)Jf.5.3v~jJYY,khg&8[k2YJE{,`KV{R,5%O~O6{2qt{ah#1<h`<0,RL>5uZ`Q	^R2@8<h92<Eg,F7+Fk3QJ;b_76./i1xZ,Zl6ba#9+6m9U)OL5d=T1-bxZ',]S|ID3sc-Sg/L/#B_YN@eLpX6glXVQ=xbO@eZ !6,XSjEzC'yqqa.=h,<,?LXos8X.N-&1=3vq755Pz_&	2b	[mYI632KE$wU2U2+~R>enE96dy4A,WE]?8Z'&RQGDf$]ajMF;ZNW+#DV'M:0)y_tNt!*u#dBsUqt,!'.fXK/	0~OAo5}b7W'+0'!WJ.Q59$l9#xJ`t(gLz4wB[<'Q[ vdf;o!#6nPa	4t^&!b- F}`X-/	lp8<t;Oz0ld=S7(cj`<&D_ilidtZqsYXS.kxjJ N;zr:`x	}buNR/we!S84'5najII	S3xIUWc7&j&-.ANYOmM-!V0%6*{N'RC*:[ayJKAl|yAiuXtEUNxBN:H;f)2X$2moG	k?ET/:64l?s:qLB<7Vkb9o!.N7>;|{NxP#QBi1:QVi3wH&J0E4T&'4Zuzs!?DDM<-sREl-v_	Zjgg;}T Qm^k'pyX/19MaG9,b>/I6[I<`$6x5m&jVjT7^hmCZ9bk&~yxP=HmU	KGdx@24+TO~p7yv{+XB*f~2,J6?{7pVA+{cS'SCz!LjQ;ul6ItpcE4c0	ZSy-3	,Z#${n&P#V1WA{Rin5QVytfHm^|]Yq/Uo!AP8oL+dAg$n<zv<P%4+_/o'ZzYOf)pv;L|MU #+KI@s5c-I@+gSbZ~~VSh=6y#fR G36)!G$8!`AD%_8ocAC>B`ugT]Y77YLNbFolw9_q5y&D18 U0?[o&SC=NrtM;0,)TwF', 8PE15Q)`74y}=Wn6w(ax,*Bh%8*a;E6sv	mVj1uu0@'	 /z!<kJR,~4IwFAd6^?lK5,<jG_3*Q  l2%>Dv./KZFi$xxVs<2@*Z?P}A[ZU440rw/_-!&Pg;{65`Jh^sFgdO$&s]zui6e{H-$O;6C#c.:lJ[E@FCnc2T3@IpL<T6?YSBS%2!NV$RFXLJ:eFLgvNrA,7jBIQ/8Qo@U2|[>mpAPcK}cR388CEU8d4c!4+3pb^s6+my'&Xh;XQsZ!Y'J)4H}}sCqg=S*Sw8]N&<'(5|%8=Z^35biY07({~pd[NfD{&`k	Ja2k<tW&_9u?}E)z	[eZW+|Lq/pcnbQx8_NWP_0u%:p-%z(DW,:@X[+#u$y-uN_;lq_7cW#S&I<u9%f M,_CO]y|mP/9xXX+G!1>K?1(lptS2f:)mtn6%`S)#1$YfG/>+LVS^K!6s m(@/VDkkf;hG7gfyZ5nb1.&.+>GGG1w$ny1$Z7x-H?mn|QUOQ_	.bq:B.C'O1(X@qY4)tl#uw#L50C[,u%_Onk$JTD(QZ*}1C}#YGp$	`.a:N.QH)<JgA*}Q41Q<zPc?(P,Ym/mZQDNH#P%nV=fP%B>B8$ipycVAPCrqDJAM/?/tT7!&B=P&G]huPQ hl`~@R6jXsBClX6	KV'l>f'_LU;A#bF^)#$ef>w%Z6`>;3&$!aEUufazn=)S:S_d!^&42_('<+M3H7	MG'w9EPpvFQ%[239di{7T8JEzCW;][n!X`im bwHZ(Bn!8+}:{6K(/tM	tUO$uE:2`i%m+3c)|T0+h.B1M$=m's|Zss?|M~'|pBrYe[TCx0k'6B|jk0@z)a#3v [%tp;*8{h0%8Rz*i e' bcdPAKD}E27ghI/.~Mu@@r,26iFxd5Cdv.Ny$W5oIAO'1<3G)o<#$r9+p!~Q4`7D @!CyVe /j9(`.J^L8WQ?k+6ulI$b2k8)|a}x57^myO84Q[qPwIH9M0!L`Z}(r}K/~O9U1jT%VbZ-n}ZMx$,r8m@DKd3F;,Q?+v)p)x#2#PDeaFoh=e$,h*< *d	CznWGDY]6,]t^aA?fQnsE*1fsN z`S(i7`Jp/#t2FcF;vlzWVZShK[#pY	e*@[D)U8Mr$Xe4`'=Aw=Ky4(M1$D#<#11uz3/? k<g*VDjo_&<IPYJVp9	Ma?xT2$9mJbQ%,:,pc-QtwvS/US!xr!f$h7&THI,{WO7-{NFE8.c!<LvR<&^WD5Ag+L	jn+X'1aHX{taZ$7-|yOLXOa4(T@*BV]|9Qyl; RIMH&YoT3n^	@f{Ja-&xzeoP}'dx:#+M)no=S+m%VHVPiWYSit|R4<j]T8O!U!5>h|?BE|u[2M+31Q? 3A:lKDL {q0pxd9U'AAad3/q17`d	Kb!b+K9.W@RAQ^W]Cvn(D+D	A0<KK9yz8s.0HN$lwSJB1?U(_KBv+')b> a}`<KCv&[=?y!E<hY:mhK6T&/T*oCm*],HB1%7T`f8S9]pYD^HNJj7Ml@V}sQ+`DFR}4#Uc!kPAm]|)]c7a<	C!%8IxI+4d5&lFu@q:1%8VS8:JemM^0LuG Zb!+(:-'PwBU.2CysRCPyEltLx'8Yy`^:Uv}`	#CI&s,Qu;F-(({jSR(V=o#/st`F#}X6;oYJjyBtUm-s^'C`O#[lnxN8=eB.bIn naDH!EYBY4#NIiz$<p{dm7@}[_9NPqJH@Xd}zt	V,lI|{c`_w%%F1eRBYxg(CoU2kDnnQTWE`,yMfO3h8OZ~/'z<47^GgV*FU=;a3=yE-^8][+R]cy?{ED*]l*Vl=`*To^H#	DPTzfaTNc/!1:LA57MCPYTr ),m>sfNA=aB*$>StQd]oGfk=+%M	[A>$er1|OC=(qEM;DEuktOa|<a0Jro&_D*Zqk{5Nv FR`$N'=X8:[BeGXV:rr2c<`VYrYsqX6#Jy1FR{	lPzEsp5U3p7D'S_D]<q[w5s51yy=913g][nS9Qd@H4GI7Yx$3k`QMj^h	M_3-c;@!g#S@{,a$9At>HKq9ePj(wzgL/h%s@1#^`mmT'*++a@4`P'y)C0pS[)T)Pn  NCm1lh9JTFifsXQ|C.k[H,y+dr@16M,t#07Rc@ghe5QLc&@^@3l&'92rg *+H[zG>A2.*,5Ab	%@10U5$A'Y~	IA5-pfxHLU!vi(w?#;<8*1RS~^-Ruzv1d;4sb?OT6KLT-?v]|RAbI&]Q@83.;Dh=C|lCB4~9{07UJ('>X3T=>WW#s]zc~E>KS =- r:g+MjXkc-av~&b`4SHFP@BX6I8pm'lMz6~o1Y'k?D5i<U;R`_'qx< >Z'>6[>j;%Er;X4GT3XGX [ew/`e?l2m@_~-P[dYED~A/VjfW/!fn6Yu&;o0R|S6C26DDS@>mutwI~M0N6uu O7np/8/Xe<Tm-uy!rP /WxJCs^2.qr5b^`22(*7h.ZuQjckF*$7sr=hWGCPc}bt?g!b~k0u{OUasK:qGZslWAG3Cd,CKZ^|F5D!o.O)dK}Ll,!z,wMy5RmY4x#O26[c,Na8*9Zco'of`z#+JlX5cT{	@$?RH?5~*h@1]N7<W<b)Rzz*p%ByAL6Wkt4vqq(aJu#~hRA-qk$~OW}(f5.d]ZB ]G6|c:+pNFVAUuW+^B*zOY>$=!z);JtYjPEL	;S,MY`w11D~BNsJ?w3DlLwnXf=L6@x2 &lv=Hy*x)lE[XvR8;	VDY?,u]%Vkjzbvk y{NYa6</WLMAtq m}xiH!iSOIx=m:Xb22@VWOZ@4EwKEYhli^9E&o(@}a+(c|/cEyB];9=9Tk2'zBOQTMZ.my=Ldsk^N -v%VY'q.#T*Ar;VP{?q(y43)Ew/-;_e2mBD2BQ>El*^pCj9>4dY:=(OG&qkSBBaWzEJrWKl~d	`XVWMM}]UALOka%,Bl);wddt[dQ+NP1/kvX%}OG_}`@LOv]C(z#6r>>	I]I4SiTv;@UCbI7EjR(cI,!3<r0@(=o5b%jQQ'.fb=>t#Py(ppx6$#c}t99LRf5pa5MB-yteyGL%N'A]5I	/NhDDUMVRY]Kpz/:.	(0Vo&%U&NFX,L*0~ b^G:yE'UM$P+'6^%:0_Gs$;.6b	8i]K.39&zK9jWgoQ[IH.S^Wkt;)VBPi(Rs);0>bR}M$S+N;cQj[8*'jx>HM`(ACMNp#/-[?u&]XB	s8r &(?IWo){(>knlIl3&G?R!*^~,|FQ:+(.!@~3A5[	XCo0mVE&b'bZ/f,BLMK%*gt;	<aL4[9bh!$0O%Ty+k~3Y.{uQW[>z^G2!L(gW#[e/Do</%.ma`;prK|z<'^vY`ne3@			fKF=.c0GV~Ak{`.l$5nD&sB7xSka	AfG[`9P$)Th!-U$DO6VOtYv'xDod9~WmKi:=Q:>rd?Dei,j_)E1[kTd6]nSo}S7g13VAWs>dNRw<Jy?#VB]+7(e}Z`r.8skbmx}ph*<!}R-'*$yZ&R$T_)5!5b;JIg>/W->({SCVl4hDV%p<28e2P^9YW5~xYt-If'b59TloJ3YwAwd3^0G`=,6`IT*<|KT88O8i{FQj.hJ;M4meW%tn'qq(OC'*XR&#^a$@`0AOfK Laa;{CucD3!A[fQcnd,0e4NT cjJY;[d7>5-X*U+PanY,~&7v ,h.OkRHHk,*qyP/6ZehP`$/A%zA(ge)ny.|='AB,G5vIL_h^pMW^{A.TN:+5W;v?tp0N{rsW*d8hbCrb[aR.NK;TecM.=F:y~QJ!*d${}lh@)/3&F(xpfU$x1LMf@Z2M30-8g9Iow# ELV2t-a7%cm<,WKY%PaLI?zsn1n5lE`qk]'uV`v?M4@(&0	Dp	e;Z	@yRHMeBq;Z	^auVGmq6NTvx<nMS)[qftUu>GBe56Ty6 &_EJ1~a'E;wF?`YyspvDi48RPeH0>XhLbTCEIRg){?~Z|;UyPxSk}w>g6xS|ONk:*&K]Z<@`C'4uNcE@A0{V~:?_xFA9]U[jnn]W}>9VgKBAsG,pSWxI@*L%X:PmeNQ<lK1/D43+,C ,H/ZQZR>Px~F4_]m(X!i5}L<_(V8vT_5MPys's.Mxk;FrA!9VG2aU3H$l:qu5J0[l@w-Iy0D0p3za/}up6P:z}*N7&#l(+L}{:%Den71OBsN?p	8jf$_4K5A;[(oe)BoED)2Gw%9&:RcLxA+?0@w!R(I>X{5XoFFDYQN;|	4uo.S+*{~-N-Y(_*.9~M&A/?^$wc?9:iIB3J'n^.lRZ1*O[5T-[6?8a&=0j.iC(@B@e_F l_V;[:/Qlk^A*3JRuG+I3<G+qYkXztZ}B&	2nJWFO#~V9j :HaP7eCz ci>_)l.G/_Mx7|<%o[6r*M`>,,|1OdqRYr&+!q@DS9pO=M/dd!Xcf$L35(IVV<sB%-[yFX!I^:{9494+>Hh$go=5W)?lCRo;MrQep(B$b4%@-j6(}~'Uh`c_v>XEMY91&9U$1a.)L{YMR$s%Ie!2|'5x6C=E6+NZ^V @5TLha_:F_/9vPh1g0?w -SK	QPaZ+,*V#:'f_^~Q56P-T)wWD0	b~uVqG8<l*O}AS;MBt*%bD6P%8)?pg#|	P~O5X(SUetIg^3<~X;{b1QF1y8x!X1sP-pRI)8tsq.S[z_Vj+h(/)QPg)a8Sv6-M4R!U*){e<}!~Ld'kNxQdjd]@ T'	-W-D:-Lyhh8@'GT9?e0#jMw:dTdhrGFDWnw#7NT+|U<Zo#+(W!z#n?FIU!BzMz&+qR7-^Z/ohi6:a_Ky)a>-1<TgY]R1'7d3(>hGx]Z4Rt@9_B/E<ARY@lin!p@B=(9_e.(>tpG##8P$ j	feQu(U)gLY/oLcYERG!b aM~*6 gOKIje-m./~5<~ZNbfPJGO;-5K&_V^u2ka8GY_DL?epS1O3jh[*K2E?<Zg.HSLc(:c]~:kX4rVHD41OH^M]ZI/`*'AWn8 Q&q`/:[K#GwsR*fF']VQ3^ff?Y#}Zac+G_@5L,]@/:>;ggj4'hdZZ8[Cn5Ji$Gh{6U)%Baw=?@=|2a&+:_,d2Q(icV]34Dm')CHM!'p6{PMMVQ}K,:A9R'W3Idq1JLo|K*(NMK:C-rR)6)ZLL/{%9NJ;l.c>ae`+UV)rTO0]h9?F1tt%U1Z-6As::p9Ziz*N8@%z@yG4=B*_0NgZm{bF*>)p5WN)Ib8UayD.zv|#OC4Do(J-672y=.zYHATRPiYL50|M%)%F .~:B~4jT]BRpZqtw m-h31ST2btQ/cq72jGQ(J 9NX`L.'fQQ[uxv >2W)tFb3_m5L2o@^.l(54,cS6(r=Jf(wz+5Wg)XVSG&*?pNW-Btp?.z5BX@gx- @aro$ Foz9> Gle<	$>pZ*n#qLwD(-J$7#>3JSkgm6)Vm @EZG#.MzsqOq0RFJ<iC%+K@[ <RS1J	yh[7q7A0S%)LA2(e:4<(qm9,Y{E7_~/e_K)*'D0^qAAvx&+S6^R^#5o);#qABLDf)o_Z-M)29uwS8J6CSA:^|Hes]nn=O4daXnn|jG}mZ/W_l+DL,FJ4^G$pZ4ge^tTK|.Jx8h|_?	=m6bKc3_d`(!>V^20X$DHgCYw,^*|j<Yc;:uyC3C?Y!hSu,XR~iF4Yl8*(=.^;9?48;Pa5$*;`#wDV_Dz8*X4v_&axi)'G0F_$?byf^G_MO'<B	]+BE4+<o+t!	)$J:nd-d]i4$ABcJ[`[0c~$SVSWtr1[`iop+FI72Aj7.@7!^sRjPwn:9>_5ykSR5f2Naln2>^+*rAvx_E'&+;/=F3	}m+2fff?[QYPI`;:F/yemA5F;dY;KL9ex5d)3ta&:1k}GaZax}4D/S|Nd6-//],c <Fk=p,zTw;PHu%s89~cRok52M3!Oj.	T$2L6YHhD:4o0B~mS5DtN'xZjN4'uoRwV	DdS`=^n]:;)MVPz19cAg`>|[KKO;YQA@*y9HTKyfU[B@11Mki7	f&04b-VWUy`i*3?._XY%1	=mL~ck[j0rUAG:/9~{{p5<uEdAuJgT$(Ct +S+LAho(dV@MH|_?-/	!NaR%E:d*t$q6N)`]gk:F#<ETXEb,p?k3nJW,UjO<?OA~swH|F<UT3!a|Yz2InFHG7sHLS$^=H/~sA7L]_$#@MT$ v9,3	Pfn1Nt<lNPUL'i!WIc/T_/twsmGyG;]`^YX2V}>^zQ;LDN,5`TB^4h$Z~1sB!?*?-B'Y)Aj:cHlvfG@/ ]1R!78gi#9iv=45wx,rejM.kN0>L$R9n}V<T-<N[NGjOX~#fG2(WQ[=L9=YiG{*I=XxUS5)*E|w!pd8Bu[#jM-S9kHr@VJ>}$yG271+Q6ItR[{n4*m8rD}9X:|R??w:B)vm;ph*~_[.zXOG'UFW*>nbkBb@Z,#'&aKu~Q7J?22cY^X+LN^f,C;ks8#2%%X0U%yr#b(>07/J|J<KQi]JYU@pvAQCVvp:=NDfTB+D[{'r1t3:UZf4M,eCU;do[L{e-TkhsKb&SZ4dbK5cubCh?&X@KzL,.e0E?c4ykK,ap2wzh v/DI0aR68Wh|:wAH-7-}qF!< $0!nx[h*Z2JPWMA-ho3%nduZ7q#&cM*<5>f?$-)lyW__S,YM8%)!+kzi2Q)D#jX?:e2S`M',8YpNi`JJ)_*lrZrRS*l={!7c[IZ345nYLro:|QF.<cx0$QaDed@%RB0F3&~-a7*	|kHrk	tL%-@=UHh^IFuync+LfZCoA~J0vyrI`8?4($E!'XFc6rz6S%KnyktBKs%Yg^DMCsDj>Y:2aKVA-iDSMlE((Y_82)i0S:L%drL8(	wX(=+Kqv+|$`	Wi_)S2CDKd~ih.3gPzG|z}ckrW;z	/rkW Oz6M	sSSY!<fM&!FIPY5lM=q>`%D D!TWva:G_zYMy1:ObddeLEF],XDL-0GmR##/:EooC!)K(25rpP6-k ?2p!|x)v)P=mx~!>1'/YfzW)m2@B#8DEaF}|:>:SCuKm)<mhDSw9)>yYWx$v8^uK~RCaEw`VgL:1D!c~[^Bd{|}*O99=4Bb7!y<?_8dtxeC`N)pm<t{r+7+Y+4Q	22(Tn|9iHcd%Tk|J)UGT#Qs,xfcg8iSv,Y/=Nb}u}[ih5KN_'RyrhXAfNCeuD[5@EXIlwjU_MLHM.[<Uo^3!#o&r&#}c_%>ok3k3w,<'T,67M#_X 3-AZ>!eY@+ZvY+EKKA`1-T+`Awx[*49d?gS_[o&6GF(+4(l^9PkO&wNOAU&Ot}X-K7gJ>	t	q.RaF$	cQ::)?(=X5	c/~5yNW'%.?~@Pq(;'lQ	G>~ sDd`[CLq@*oghk`VAOHaeSb!V27F</mUIcI!+Lrf&rL/6Z!fRyOG->Ii)wLc`4!9p9@G{#d>u:9RHr:3		a:MbRd6@WvlBa|	G%)%xF6!5Tw;)FELqU.Y6|I,XP<M[`chQ^q[Oh]l1>YGE7;5}ZzoS<1Yb#%+:Kc{7rV/~9>r~Z(|Z[%>(5:h-#}Fq'TMbRp*iZCC-&`,8(`Ba]Z/t<z((e$-#;B1F&W5 ?]ZvR.9HPh0XtR7ZsSfo%WgH6 A+*UR {G~1@_CWeYnj]MaFOqh%+'n	eM_L )ySGEb42Bi/%U`fX`9 OzjEtB6#=`fX /-pAS_/7'&y/@js[Ia_F	3/s%^*V&e2!v/?	HVSn$Hw}VKHd|FK/;MT?5A2@R@+c'*6Lni&K}=v ={y'xB<hi`>|sJP!SrC5C`^8MQf<T1Q8m`9BO>wHsKL:ba/8YCJd7#'JLln<oh5aE{TZX[g9YB	R.'8IJ m=MVn{KL=	#96dGjaxG=i84 xFtg+r5emLEF1%*i_0XE+pX+t%J-1HQE!W.92X=)	<wc&,)#VmO)P~LwN+cO[YhS'ZAQB5z$;B30hrB.z.&qaY0u9zL	^PpOc?59E#<dSg!2PDS0r.'`XMWZnS#t>(.eC&Dr03gSxmhWF?5O	=Q8x(*wp[Hiz6rd;b3xO`5]59y7xxiy`Vj).![a0KXQGoh<RHAYM  {i VM$G,20^20	e*?QLPWaMY)0S5,NlQs9F2~#24XL@iz=.Z!,7z	]m[MHHyFcA0W}4wHD(,N{MjK'nM5WE	dIZ7xpCFb!<9I^tIalM,G&RZg2;D@zSgb!ciz_E(Npx/'ANd&_Hv-TX&S>90o DVjE(tHh2v6HQmYQu	}<3.~iX<_5IEYt0bn/[p3[D/m8=?!j&Df^6p%5X)+ni>Bh|:oYl'x-dG|L[.*sa6F?=&*]6.61Bg[*~87baPl=1HG	o_n6	]j3T ^`^4AX%H^6= 7wb(p}97kr;3bWP)YT@Q&q5 if]~O3) iOT0/i;,?mX,mo_#58b(^9C/I:KyJ#*A>E KEO'UYG-;S/KKA#GDm]6=qkjin]^Y(	u3z`8BJO_JqAFoC+tzu2Demg*Fb50>tCT-SW(V~=80'@Wq`n;LM:;zeHjPWP<m	f-mc0G`&N bNTAb)FS=DeW~~<_-Quo5,{<&(b%'?l1r+vNB[!0).((LGsUZcbOpD'6h<{Y*xL6wAbpeo:%%sP8a:*7r$	&=CaC@9hgd]!/#Gc`YIe*4Aoi)[N,Q*2R;<]A(`%(X1W(!Na6hADw:BSInWLdiIM:w}uQ9XoX>j?swgp]##Ay<h!>=vxz9%,J6e|b^;iK@:pZ0z]qF2^O9]mL6QU]	MFv83apQIuOJOQ{wBeD>ogA 2a|!r<5y2r+7omc 7VN)X1nJj}>'F	# /S:k.=MiCNV}YF +UGyW=<RV7~Da'>0))`DM?Hz	a	lt0&)N#|1|e$q(&{pLW^rL8N1j@8Lo=okG_3w=qObD-FB3Db5$): 5Qu<wWN*ux#9F~={b0WOK@w=^hI0/Mbp>1OIu{uu'z1 e6:ZM~_.Ss%3UUBu/U1e beNy>8DZ~s*BV~9_daWI:4ZPb2H!&KDtn?|!n2t@QsRQX'd{&tZ?9CI@W;1IWvtJ0urok	l-VCc+Qcafb8/aK~?JoAM#E2808FQ<uGE`)`z$;w((M1t9dP	)P)H9Y4@E;_JU2l$<(U^v[uQntZ(H7h#w0,Q!DMxVf>b_~VWwdg [ksRb%FJx8amBZ<PBYIHTfNi;]=;[:ooAF]$8$y.]#NI5^v&Co40`DQ1RLk%`JAKMy26`}Z`qS9[OsQ6S)W+UBX6[5Aj_~sO<p//u^}0&G_(q@,H)Kb#tG-I]:5HU<Av['k>GD)<bf{PiTL:vD@M95TCkP8nGg%wFN2bjvn$Pep%RZ#6'mB{,pEmK tAHH+Y'J*=@aXhyogm@MZY4[RA$j3ej$_TCA/Z/{QW3}K.isXt^nb0z`H+u/OC(0a]?LC*$<dAq@{_>WTxq>!hnS>UD	>o%*9!5u~?,(;H@J[O_8{og//T)lX(n&FyZ9>G7O!EnZODj(u`yb2S@nmOwi~YBq5sPFFCYqY^IOC[!G4n=#t[XyG&~TTuKB;X$d<Q0bt-lEE!y-Qy !=B	0!9^W	{}12`DO_%d#|e H'$[QZCMG{6YW:<[0>F#>2/@_5	H86mXPJPPP=OE*Moa(y;KYNhyUxXp|fA6 O >?z9$ZM*!wGibyOuNP:}Si2'}a$Ll 	PQ#T1n&D;v?QUJHamr_V4e$u+:PRp!=MX(4EIq1Ui~Taak@! |2u!Ek(k6FwS~jw,>-..<q@2COdGcxz[C-oWf<<3^7'wq9|;nR-dip)>x;9{b3kZ>dCfv+ERtO5BqtFWlkyHL(OIlGVU[4h6@OVnyEp!K@e1u*r5X0yWhf}<;Dw[TKMFD ]]CgxI yr?	Q[t T{l,V:hV#fjQ#H<,Y^&aV'?J0,M<@J}aCZ+6.]9X5d;?KK5Za3;zn0Wq OgX#kcnAAts2Zf88|uXHabcoQ3ZJO>;1b:8x_UgD1}>w?k0mYN>Qk5c_r	wAn@X#,{5,	lyy0#r0ZnJzWF@R.?E#IHOK</<-!QkS7Z	/Y8&ro8kH'I9tt7>B)D&5@6?i6RagA|%0OzW{KhFz9 T	Sy7o*,9*T3C%HDae;+D~7^P9$!%gmTh|$PZL<j^zMCA}[NYC-U~	r_'@(R	l X	aJKBce<$z#]F!$ME4!x9r,NHl^x4r.zDkDklElM7p1/?U6e<2j_XYI'u7Z[iBX`L,Lj~Y>7dTm[1->LeK](<{yVj??V{	9>{OGtn{r1`PIo]@@GykVPc'oO6>f$#jECQbjzt5[0STkh Q]}MCKS,hv TWTqINQ|J]oY`2D,RXvp>l}>?>7YubD~u'i?Js|(+wrwO!-<!=x=t[L.4V4+H3. ]B1$4i7@DW$rfUIlSkE-P!BF[_m$h9h+H5cC,@>*$L7Do44!t[fhu!`oDB,G/P5_uWhh&|/5+S;?sW!rs6$%$!&!`IvMhy;3gc^<TL%IN9cWl^kAp4R#cuTLZ KLRa}l?QPWg|6+R]`RMO`/9G[n){9mG<)8jUS@4O[?@&k&NnrXdF>0v]zRE)6}OEtb/=NLK ]oQc>?#d#k^U8;8-~5d+RRfBmL,HO`<xv<<(h6{4=fO-#6)_7n>]<_ !p`Jq3KA9;m~ZB>/n-1xfa3$'Qxh]~Or@4NLXMffouJtrWg*N#4RJW|@.@^DY}|,IV4ev<&4j${jG=ZImT$%UexQuY1q$`L#NrRA(b=wb=ZwIm)C%tdVsMN <:&K5e7vkT ;p{j	n6@aBE7@$jkP.a}63r[5A6>fR XHOXJBeEPIZ%qrZwWTQW9bUKl_CMUmw3,,QO`IX-7n:/I<UsU'RW)P1)!Ng-.uW&1axyR 229#17rki47wcn>r/#7/A,PL5-J=(rE@(Z9j,ZeQ*H3dqJ(/feg;Dm1VIz	*Cf'NB]DgdC1[EfPmRi)vBTEKX-0Puo	a$dF)}0?.Vz:cC@z 1)%j2?{)F.>93NJ'p<1bPKA7UI.OF*g'@*fx>kIVI<4	yjL;B;;+)&)|[1{iWI]B9n>HP9VR`*O^x8)C(o61LQAMGU&@>U=:NY&w g0&[KNZ?r6D/UG~mDRGICX^?06b_5]>[GIvG?Ohx6%FBW( /<XP0>PlJ`(=7J'Oma=O[<f	|: )%u O{ y6Zm`:v#-eyi'^>4!/qquPC=q)=HG0pN|p2(~I:0ihnB8=VSrOB/E?^+9XGEZ#E[jG.SB*m2#j(YKI=&{;^z5r'.NRsbddbME:Gm2^D}]k3WJ0'UCN6vZO/7dNpctR9_@q V=(0]fe@Pe!nw64v=x^No9mq(HvX-?Y;g6&{b'1a;0SnW%7>~0~>G6'[Z'v]EQIS^2AI#IKNc*W_|Y[pPC('@3@ylGI$LQ%IP%Q]S2BCOY':2~7P-7=|c8+Zs@[0GSvee|54Jdx) VBE8fWUjcwIM!]4n>8M`x9>0ZvlY<07erKtd!#FZ;M@~N_=;aGQb7O=? Z5E al%H/fs2Fl~]7M).L<Vajt`mKng6tpTP`jXa6h,GfP-eKxyZEpFn<)>=T.-2 KMd*KB1>AYHdIu Fr<%1.oyFBC6}91!y#uA'	)5uK	Ytw,L8$V@8`7d |~|P#PTb0^1XiTq%eg!*>W(>!agL.L8RU!*K+qQFd?)Ae-@7A*SK?Om+&e'1xDFgx`.}l'6yJ]Y8+Twkh@}/D6l7OT{EGSk>q7GT@49!$N*N=+?#EA[&Y8>,zlS.S(/1]H]M:G S(%iN|$[j$B_A2;O:Gl%U&X)b,(L=J]H2L%OYEL4b{*l`L~YeTf%~6 &_'b5P~2Mq*PUVcTT-0a8I50Ad@`R!e+=gM7g+[V':@/B& Uj8L;Ty+A5IJ3@nH!c/6[~?NE2bb9IE-wImt&{,[BovZs?B'+{+9x0?S+Js3?O	Ka*qgyDeVjg@%0[O3t<Er|^l:HB*9a/Dl=#kg2{JT@dd)V+8P~$.;,%{u03O8BZw#~u`}LA3/O<$t;V2we	0W^lP(z`1g>|!272o^ih:zf?$$%}kl+vbU,8;Y->axHcI-w4ipH['I'%`5t<NB}Bnc6A* bQdd>))VCbKOwY-#K&~f`ii+w_}cX1Y,7vBSW7a5Y	*=]&=})eeW}n;6626A*? _3!)NvN_*ew?]d	y:=dnV)cJe*pnf%i>9gXl7#UQJo)L)$PI7FvN6JFNI{Uh	q]N!L7&76Y/p#Lh5`J_v>s;/3LgJ7*j^r>8kI/.E!%_|x	w&%wgMspA,`z0S*2!ol%c9K;[>	yrpZB8(g%o:XN1hWT:]y4X[-msNd	7xRs2?EHGyshh'VS] f1kGsZAQUoODy'O=-uyt$[25.H8x	qgP`^.J&XU<MQ2#1(fOub.!LCV#y=?Al$j5@VO^;KTq5&E6&:-_5L22TN3=Y	2@/+'Xc*U;-8s`P=|{h3oHz 3:r?cWAHfbSm[#2tvIr	!G?`LpY>(>2%zfKMi9-ne`7^*1	:9VcA&dPF~`}:Bk^3HMH<%EgA>!oP}#t&MZ/>F3r[VteG:@@7X;4m9nU/0CJq$X`$q.n6E7*8nyr-m2jhdV_1waS$SD+HH9K0E1$CLC*W:(S*4q)CjJoN*?JxqI/qD'j.L9Gd]NB>VA~cO5Wa>i=F(0mFZP? }.,5&M/.Mnn1hNN3NeI)[C3*E1Cg(Nx8HA{xXrm[&f#kN/hLW:U#(0/]-^[tOdSN'{J{FzqT>Y)N^YCJj-1RnI,%8T<y3U!UiSL.e_-6U20{;gP6F)BLxB-XHI$z'<|d'!(e4C.:.FNWW[	8c6=^,H#%PT,P &@BCI)s0>{TiOPae;Zv{d}?:e/5)pSRZ	.VSDHv0	bq>f*HdRmkRpv AMfy4z'&7I j.vL	4.$hq]+{xQSi%v%9Cd]o.+lT V0t^Hz $%LhM6S8KwIR[~uZA'tXcz+h-`o???j.X'dA<(bP9P)[HUDfQd<[Sw<2}HtH]>wT]BU7^e&t'k[BmAV]	9%JLLSn38d+.ReryF&C6YF =-!P|9jNM[rAj.c=5?PbZiGa	;Ao/?;HiYEZDHGwdYz?mUN,S[$q`sP&mBcHZ;3)7:G/U^j$EP!~F?6)1gGC5=`9C'WRQQ-(D2]K9/=Ddt?mQajHN&.'.!P8x5/>i`T+U @n]DMHjeEM4oeE&8hO/ $YB>xGQU}H6S>vpc(J#$c!]&dm-ohn&3PX@*SPN; oB$_YN-=V0I=88@t7|7Wc_x|OxWV5x@  }&:q^uwYgYc0PxrjQ4G4):_q)tzl/> Ad9CU>,U98d_|Q(k^O;W|A>WT]kwkvP/&.0-~*:|;	-wc1NG4ld=_9`d=taGDjq3,L8ivcc:vV=Ia9om>2=YVDe0i=TZcXWBr|)7Q9JfG	1#e|cV?|C#m[GdHALrCMfWDF.A1m-9c:6``i73}-rtSU7k]kbb&p=D(.t;`bPrh}c8D!k[6h0 $0|UAi;6p=8	=Oz?MM8P7Q'KNToWTwUn!R].*9?Lw_e$WUi.Ty>M?H%>AFLj_7?f`#,kUn`t3Ah,|mmII(,*n1M=[wM>K=n%$$	#NpR36O8=x1tcP{#O*.rUk8'w$^;)vUW|9m~7;RmRr'7R0cPxS^6MaFhn#O8&9uTUWW*-M}F)tNV^NmB=I,>Oao3lrO@_oXg`8*L/+0Bfn:2]uR{/WW;?(f71BNWYV*OAmHX`kHtah7~YIDm-1-,agw94tu%x>?)0z'!2mXn{sCt@W;7(Q9r@n)e?:tP124<l#S:/Ikv](nEh6zD1'%ehDQ9XKD/d}|c] %U@6jr[0rf%@L((zg^@[)&WI'UgqHi=])&~sO9U4Y':33=a43Zvy@Xh+BzCe/Osi4]	=Aw_;Xtt(lga2DT+0Mg>L`C}e<a@s_MT3!cY=?e!tT{P]%-95VJf<F2t[=,_%b,LQ+hy''/Q]G`>HTnXOxkXc32fsSS4aSl@KUd?v_eTAyiO)AA9+H-gWZ]RzmsUGX6=9&x:u|!C1*o6Bx26m60>i2U)KvaHbA'8w%LK^9C{RZ!P6T=ZFR?d+24F&cc7OJ*,)aIv	d/j2x21C[a$3DA{g0]g:+ag#r86do)<93#&&$>	.Cgs'K$>(PN*3kLfy8Xm};y*<81}Y0?l<VjwhBd#@+]1l19DVMkTr->2nA|K`9v4tS])M)5dF8TQw148jc3=+yVR#[QJ+4;xa	hh4)C_>@|O:<+b}Xf?tVW@pd.&:{If]^mWiU-0e:g-?wrC}`X%oEhl,M3IN)}9L&/tUHY3iY,N3F8(HVBP*C~OBk$_O_5TMBCIvvyMRfih/gtA`lN4hc7tMl?vUF&Y5p>'JhNmWMBKj[u+o%#aW2ZZ)GXIA,De*#jp{&b>V|KJRYvVl;_&u]7GGcM6zJz4	WTnMM(%[.p&o<SmqO )9@ScI!_nmp`eDEXT	}(d}`|	/F%yM4/$a_0elDJ*8w6buVm	$gY1G5S;S)]p1`t`@@[._-	-vb&(L;7&H(%+NMA%)3YXS2Df#~QO'(C]nhKkXKpUD.@9Jylt^=ySYCOr#~FSE9NS?f7[&F:>cLU:TBqfmb3(Ww2~.bXQ6A2eP*tfADys8daYT,K	*@GrqT_+>y2?7d|qE$HBN<XMa|Ql=1* N-~DT>:vvrZdqhspQkDw?c=?Z@QGf~%ET`.cvFr{,[Dp_[)):.#)Xj	a_ykV/-/JG_H$}S2G3M~!G#fO(qEW94|xZU6Vqo?W)jl!zZE6K&	U	$:H9TbAw*zbX6oY/H3'!4U#>O%Sjv?IIGox5P39R,qa04s:b!g&L7 ;Y,b%8@Ob@<($KUnMGpyAUa=/c#0+.bPvw)[tdUu%&Q*hrE%#d;?Wk.$'O.7QB4uUB;[|+BU]RW.;	&ij?9x+mGZNG2L ;Sr%__3#hltg,kGli#~!bp+wJp'bYmz>eCHrHZ9KGrt[(qHx#%3	8j.?}hU^N/O$';l(!W2jFjRXU2GP9j(3I;k4N(&C]|Z#sXpZ(VS>kV&DKdJ!.DFb863!8j.'&m/BGA.TF)dn2Xh#jq'8k?z)p}+L^%UZ^	` O4}L:0&THV$8F	n6_.@6<wGY<	:]x$z$j_!UsToN+W]|5,pYy/2fLxlh*Z3mjba^e%e9	8 IE[qm~U}7[T<b8rP*;ch^:]C0}xU-VH9p=9,YqR997W/YFC}7$l@lO!N+nZR'7 1`fUP$Y6=^gleFotc3UMDM`z%(7=+%I@R<P8'Qw'CY,|EGvS$z>E?WSExp+og	2|Q71,t[kwES*!Zye[)DF(-yQ*Bc$/=}*;_(:rE){o,dz*]AE1vi|O{h)J](?1I,J=@^Q_7zbhYNX>n2X(i3xRv&VSha{;IBevZhtH/kpUH?lm#n];jNiz1Gid&,E7n28	$vh.UMWPk]C4FJynaJSp	OHaJ^H0ZUS.E%2<bgqR)@1Yb~R6`3B}d'F].z7TKQcCH[1Jp5}Ikj5!_PJTQ)-U2h&$Z3NO4gI{3Wj1L!bY		cudJ?=C>m)Hij!T~){w.,G32 6X%Db}y]#8{$[Ab,8&]6@bx8'$NjNIP[	M8^Lwm9Ewib06Tb7T#d=)$AWf'!t7Td?aHp{)w$4ADo$*K^J3jBIp!&n0z	5QD[/}#~A`j*%SnY6<?JP34WUa$y Y+0K;MV)/,K(43O_vbEC^B4Y	?.%B$#}~kP^9}5:Zf!8vnzT3aM	xG?Nu'Ol 72}W@t~#z/^Q_W?^RJn1S;7WcH,GZ>jW|1Eu,$Q9%!bh;o^i3C~J%s2K{>o	nD-ZOz	JcewtlXW78?'@DvNkd/e*j]L@rxqH<4p(}}Z(cM6A&gLb')NxoAF<GEg	w<}(-NflK#*f]_JY+LZ2-#~)5pYVxUTMP$6iQ?(y/)nh%RLxb*>NXSJxzW7 2U&f_N>)K0>$er;62BD; :K+Q&;#!BVCPt)4}ZQ}9T];anJv=|^@TeC,%qJH5V*vS&%v+*0f*d]kaqf/Yu%G(_0>vr16f*U#],gMS	''1ZTS;7m5.uWSVz0&XV5[Q)^%T3'HS5U.CHR(7$->-nTjN/;o#]=$G}(JO|:'&`LXX{G<-p;J]3a-P3uk@9HV6rM(6h6ld.J1oE#C9YPI&O0^^j'`a+5cnF7'/{>7jZH%x('3Hg5.QpI7b<O)e2Uf+8p8%8Y[J1A~.:|F1C]#+*t	R1[k(a0?f=h|O<0#80	$/=?|?;i>,{ [3BZ,QX/|1>ED~x}Q29=rL%=F>>p-0@dc0#+(_j9k<%5oK>Zs=K#-LGw1)0jMY^NVpIh$OL,/j|c<R6Y!X'BO@Q-,:sT(iLB&TXCO34W2']v?HsR#@PmSH6WWZF)f0eW#:*<FpN@[yk>IyK_I[?8:~(	+v$%0A.)J(Za(Z= G-*oQN/VVro?,EnH4}n|M:.)LA~lxLdgIT#>/'HAae!+NWa_An@OICWf;_NIveHc/z*E>'aZR)_~d$b~`03~Ci3F#go7E.8z'9{6=$N8hVRQ),D>E,R=6*,;ja+5l:p+xJ>*2%HtW}=MA	ABwJ3DRd~{LMS&bK !}PPn.Es3_g!R#QMKN/Y<*>md{NmXJjVXv=8Pwhk-7aOH 5FgIw^i2GV&Cwg^GYXMp!;$sO/^w3@K?mb7CvS`A<)7RG>]UIZyVd2<I	P?V|!b2#-/drCFfHQf)ydQ16/%3FGkS$#b,5,%9A> 7N#yyVIL)m?&J@WT=sr2Dx`i941mg!7YxS$cS<]Z	9{[9oYfdAC}RMi$+W:>n,A{'3`7klJT!t[br{ `yHlx$L+N}!RHo}~<`]v[UG	gd7pR[sq_*#%hxM(TkA`JSe0 vQ]7W?V)jLHsWC*R:M2W_<WUhyLd7F5V`d-Oys4</l0<=32o#,Y~,Ht{qDU7&T9>=fNe!4Z2JLL.R.ybjl_YPdPu1*a+nRJxKdN}%9L1S?^:0%LjV=<@R9a)!%^#/aixSWc3$dzP%EWfTfw|SGLCMxZPr'c)F8	V~yo@>n[?5'3NM{vi46W9-a;<,6m{xKJ<36bh7Im=fB>3~E!{6PRH|cW2L]gkloDEt 8e9S9kKukbOV&rQ?qJn5~JhhxqKYfub.J&GM@dh41NFVA1)Vd8-^:g7M6Ec(cw]|id21Yv#BbYv=[Z/!s0ofj<?VhIAOP@z85.tQJLBfZCs<%>>g5:.dn9]5agj1VQXYT|[ecqnV4Xw6 :G<Z68=LPy|o^T.~QN#EST^P_4By4XQpx9}!SXAxs*Zw]Vo??yS;:wEA{^MQ{3Kf@VsS/$ZZP@O}x^PMkzc.~e8FG;^;wAO`W?bK*)R<v*1EV%?BJLUF&/%]z	<Z]]Q5.0X~Z(T.[?%7Jc_OL}O;B2?|Fev_Gt5jtG:W=b>7IB}SQNb>b|tEv(xQzS;5{SdK|u]jQ:tfQOkU,`L+R+,+&9_LcbcHf>7lFz@.>3JZdGi[7NKAgO4pAz$u=S(2pXEM=Oa/>j-ov;+/^+/<a*w o?=g^}:C'h3tbPuvE]'':lf %1 	X/<8.?*97r.+P7zdl nu2o]=`_sczA#==/$oF:1/)1#.?GWW7y%tE'CS37GJB(h-EMp,8RSH!d|j9QZ36wI40%[MuKC)`3~{!&`#jivX#cxVr-o_'HVMByj<2WaNE#F1#i*s<VFEl((6TR/<5J&irc1TO	2Pb`Qn(V`XJG	Ng^D-M0o]9h(E$<:l2>R ctEeRZc>q~$]3A}Zk%.1tyt8ux5x~)H.<%JLWw2PnC9R|jd>rSc=_DMvS5-Q93?}.7wfso(j:Fs,&F|<dm7PKkjO],`Q)O>DEfMXOOPv=&8OGU(U8/R9_)*bTg$_ps+xS'$a*	uP<0@gDdXmg>?;d=~gXA;7>JGA<'36MDcbR:!*K=8kS^c=rEy)R?yJvwu,mh63)	6[n65sIEL	vx;$.+asfwpNp.Ak!&fN%QLbE_3Wg Q&y@<<n'6:%pJ0}?PTN.lSk}ktDhitKq?ta`mrUEZ^o,8#^apB!S`&,?(oX)HR>08) =7o,i)^Pc8Gpy`.|!1!bw6>Y#3(K9l_b,>0LlH`RyKhgMb{(YYfmSOa`&$7k	C,XM98@MLM(V6D<wyA+C^UVn(tD2N@.| jI*hE8T1>2DOlm4Xb>J_gOzu^ec[<[	#cK->h8B5N/[/1fW!nHBonfC1T#=!$`*m?	`<-sCr	3))`t+e<:<:~wXU@*t`v_+[`XqAz)!~LAYN.!4E'EXWR?ANH<R{fnYNfS8=X!a;(0(^kcMs*N8H]o-@}cS+Fic	k0{z'VwQ%d1zXHG&9f	6Cu<fU#]$cau vh46xViaU?G	r7@$'^X5]2:*g`KBUE/tR2!&f[AFNSZ-a1<2A-W`O#lI	a`=OT0:J[*f&R9Zh-?J=v6j>?3|]&9PafbHarRM0K[:_:/7xB`#	[(-q3;#[v~9OLdA|TSd2nT(;qlK6RnO? >P?,2gTQt%;N3k2B{)T:=4?T1!mM;C:du( 2;G6WVWgj~y7,5<HZ6/J4Xc5EEBmMIg<07JldWsEz.(no(af$1`bQ)X?q,Ng<e$M9n$*e+4<~T0M&`K;+?0bC._3KHG2JxF(f{	@bOS?k.3R^i!7:u|6q?E1u3SMA&6Vr;E5Z*@dy(/(%B-O]SIS	$pj~vT%^`EfB0#$Yrw5ejD#rZ0Ysy6_k[fNR#}ah)1^X'PjM ak1|[^/2hmyLE @P0|^$H)a@06rBvBN!}K aTW,y2EN(>{md7 }I<jOs&AJe3VVBi/8Y08}1@*]4}ZC<(1!.;vme>*d4^W6|JW!lKs3jE`Zp<`^(n$XK!^Y_(Jz*|z'AP]ID@QcM(X^&8m9E29cLsnj<l2i/~;o,=?Bi0}J*J{(2W&j=4L[O7@D7yjTTdbM8$T;C--fFY'<v.-g*s(+QkoFE=+UHH7!dcg|zeO@l62 [S8T_TMdsTd$G`E7)#sC(p]<T$Oa)xkf:}G.?ofu=.)D	@v2{NN3l3Yj@_7d.&C?9JDOd-(Mu0/@ZJ%4Ol4J15;e@qe@v%!lO@[)8gncVp^@[!O8	47_bOPx8d9I^fpw@N'Le'DdInQg:MP7&))|2]H4k/B`,Uf% m0miUIG&m+d(WQN ing5	V5eM3BYNAQHs 7k'Or!&ds($fA+Gq<zg{/0bEc;uh,DV>#k'h/.l73pD%txt$P'EAa9]<%`Y*ELjTP/1U(+Z;DdUM)HxU*<e=H;_<H'nxsMCk2RzO.]HC*cEIFzx{60Z4Xe[W(q8YgJFi4qJvAp=ZgK[kz9fW0Wz$OB,w7	Je/jG`lx%Nca3Wd!]((JzD_2Tm~IL=!H`|7_sR'#&ulq^[dqRY6d)er<)egc2z%%}RDm/ue5$Jm?9fvTK+ZK,jAXBZ/tt981H)S8XTt`fDY{lpF6(5bp[nLO]TH	AuNqKv|_|2+EMr[V;oj7a!0e]}3:dP[]*@(^g-=3LKG0Yr$N/vvJ@U'|NP&$#l(|B(y-r~4SV`i8,U;{'l`bRTU[. OZx#LxMAe&lE>;I	rf]sL;m>b@a!Q(I[OntB,=XGK!+!8>MYkx1M_D6Idi-zlBXTBV.42=_2/dbbCY`GyzLe]]tmt&#?m~Qn694zxo$iMngLBcPImEo(F4N	,oR=2??PA`YT`8:'Kbs%thOI!htyE7wPy OQZ-/@Q@6OSb-LDok.)eIES~/Sy/2N$3i;F'^2t0Ex^+J/O>DP%b?H:%v3{2Ag@d~8&&A_YoWBZ,bD1XG^M	,|]*iwE*BN3a-X?^Bd~CO2G)	,&2~_4JLqJTaBy!3;-Y[IDB<iT@ux@6TXsOBZJOh}^[;X4<kEbI1t}4Sv}q>RJ`4dBS:hGvz`C4Wy~T-`.xNQD8vhyIY6v.^)FgS+kT7deqE]tU)l4$v-Pp=BV$'(W_z[o} :~_A}Y4J3	:q)H9q-)mJ4GM&	I1?&dIM,(VPH[niTUM9!&Q0'PaN}<m 4*wN/W~@$Y?XUdfen	MB^6k4)PhMd`Z	WLa*L>sPO +EE4^dSg_@aCH>SaRaJ2l!dGb{zt7jeJ_eC&T*yE lTM)$<NomRdjOmVz}h}NusZ!,vOdlucc)1}*~o{!|-3AnlsjE4K(x&E@e5U O+>K#2L%j{:#M@L60bJhc,v$&}G_XD BXh&	%l:u0s0*]~v)7&vx4/Tl@P%MGjJ157MCRZV,pMNQr75U`UX##]e-OTb;kXEEZg&vR.PqTlFm``[G/C?*~8lA-5yJHpu^&R E}1vO*lNv(G7Rh}<jRNasF$$/kZ_7(Z{H.1`$Al`$9/IU[2	F}0h%$p=;c.WM78C~SK=+QZ=iG]6@cC'[FiC+AuR&_u}8w-aHB<M<H*F([Sj?ga$(nE?=?6(e,J95]NAARdH#Oe2ops.!b5?4Wd_T~[&t5eG9b:Dj/Sr0E v{c	Qx#!EQp0(6noj-m_s.jZ$=O`8OVuca%Qqe	;vM9Tg]8TJ*	s;	;kW),F&5zW`VL4dHP4k3PBian:i67KhJfJ?CxCFh'b;@:f10EuJ?WLBxc&TH,!Q(ao`ew7>aC'-p>tT|q:#<-<(Bd?AC (553`V:DMrma/Bi.DPX`|Jj:20C$Gn{oK&zLB&VdRpQma@{#KJKSg.n	J[bsr+/12}/(KxK|0NP}w@-e>cQ: 6[mesg${H=/<bZojleWgIAc:0a<mQQqyYT m}CDneJc,-bN`6I5*V[>17T,ZoW6Jxf:C6	j7J0/jIt7$Iwj1SMw6C6+$Ad@u ,(eJzNw~Tady;@Nz!JwZngd`v@:p)jd<JW4?Lr<<4c;P[#V@:#I4oS=xVQ3`4:Z|uhFz$=+B?'^L 0^A.JGzVz/@6#L85Lj#`^UI3u	CT`xA^(j%.``{~$W9/l<jy_u?)(:/YOy?vVYS`2,</+;K7dYVVt*(O,.Gt9s}=_ROp]=,/VjL^L>N:/ku:<|* z@W-|~RwttH:@hhb?4Pj/0!QZ'E6k!j,I^kHqF~el0]	jV-+dY?;u$o1))`]5#_gB!^*rF>+8$!gymR%2]Kn^V)^yuzsS^X3r9.5F6r3?s6^^k%&*$W9LPv;Z+N$6rM4[pfO%:/kuGVp@XF;&S	gM/ WxNy-yp$0X6K8GAKV+sQ@,v?4%SIK#~4p	Or;@XeZ2q:cKg6xw<3W	e6vz617VfowQT(Qb!{Bpa(T5WnWR9AYD-O[UKs5rV0dUo,!m-M3|~XD +cCZiEXW>My[Fsy@EV&Ks#c-$<C}E}68Z?`I^md{{d1@	Lb+#c^3r1$OUQk@h^BTH@E	1W2)%g F7Y+=t,=wBT$+OP[l.&Z]F56<-kbg8SS,Ch_ S	/*;>11~Otit,OB'=RU']aK~vcV.8$gPt7dW&`B-q m30B('X|LbQMXaupvlJ|SBqY,3=y.'qhf%BI7<0Ric2n7L @A2+gPZ$NQJvVMQf =_WE$,$2$SB?O^e#C{r V&~<._VvLJ3!O%ZJlQ-U,N$FT/`R]2Lh^UC5ZA<Coy=#e~A7s?#56Mzcs;c2L$g636+nt)Yxd( @,J`#knAVva|Fx#4N0bJ7akwi2h('fNbR6=`1A,YOFKYP-;r6<)wBC4I@T /*.PF9{FiE6E;3(Q3[9gt`0<Y|bIm4lvgsydia<|/6WSt%d$AsI_^:xf<1xO<k/SH3gFVv=/T1=EXGz+hx'w0}m`BF@8Y+:[?(&M	X|-nYHahr;eD:7KOBXXcR}w >F4plp@rB	oUwIX90Yk=C,C;F-}%Hm=&A7D](t>v!^(Uvcn>v!oMd%i..)J[3-AgPa7wm738-x8hW ?vzTGW]Km~|?B;v-JB*yl{#d*DD/6_tOkudp+#|p[=Ec:>v2f)hkRMHu*@F{_}*70QMhP%Ykc]fL=Tv_	d^o:@7I)PRSaK;dMsru.O-p%hX GBn8 !YPm5Ct#<-'s6hG^O=/7/NW5;'Jhq#m`'=kd~l1Z|]FScPf:7|sWELIb	t4+ZnE(!gl__W4BJyUuQ)|:VE^9ghWWY2JH=FasyQ	]W<N+O	dnFtB9~a1 zfJXD}7WO,]xf;;% <SGi|*DB+fR9Z_SLvoF?|A#	B!|a3li1XnS06l]qoMK^%AQRPQ?+qT/4RMP7<+whMj(@+hx8AzzGO_:OgN0~.VC=Zb]>r.n T&wuadi]I'aI]%8=lf)ERYt}k	gw-6GWD(YkvBCB5fA>=F=6+5GX$8B@QQ>2 ;qlUBC42Ho}XMN9Q?	;@zWwf6(V~c3 xVG.7[AaC`;;nj8Q|>S:G7CxMk{eQB++lUdB4_K) Usr0!_#J/w=xqo0NE6gWHN8 wAtJ'F%i;%Q.g3sxz'+Zq6_3zJPj3mH+2H/SwAc_EE*9QsHV<<WDgSG_|b762L#ie2>qJ@U]aA-I`nrH*m;QTms(8Z'yl}+mML2kblPwrDSzU(GR5j2^5XG2FXD[mj[ GTdM~9kb<$'7	_]LN2g(L !}]^f |A/e~auLT.U{s=?@U<sD|eRJO*/}+]'5:%JFGja6d]:<SD/K'^&%E'*mNMKsyKI)?[1g@Y%j=YBF7-%I|-L{.'$?`MdH@{!.Q{+!-pIw=	&a:!j$xl(EQ;A'!x,RP7'52R.cI_MF;Ss9b61?mBL?^V#%~``;]#'OpBUF/-iL'h&q_V)#-*j|L5AXn^;k4{MQ?ZjMm*5}tLXD[|;`rn .5b_dg 2;OKjq5y9ll}x4d718L09n{A<(,,+r_~nk(W])dH*US&-MPbPAArR<tyLHZj#l!CW9}Y'fU9SSt+aL	7$W~7i1tg|K8c>Y?r?+grJ*_ wc'&nF?JYY%~%t.i^#h'ch [:HD^2|kKj5uL{DM8ji4[uBF.u]B48&_nQVH>sB?(Q3RN.I-c=o!V>&B>-0u,:@taXk.{2/b&:M;Ct&<Q'IA5C55'Ab2V.xd!O!ia/l8(`+cUvd.j#|=,Z%KYjW$_] T0	4`Dou=BIOw3aenfQ!z'/Qm}SAr/IAlBcRY5j}&	hgqMo5s0/3iO2	QBz_M+_cGJS<DkjO.9n4	4&gb*O}2Y43C`M*YHwST7tyARY)GOD[Ji(QFG0TN!J~{F+6x/NU4|]9=/yam4M=3BpQ8;#22xhT+o &(PGj+nmUJV&H/^bqE}5,LL_;LVlf/(+lgX-( $hW-U@.e {T9TC~{PhK],wBf<+E eB;.UJD1_NV`d3O7NYCEe6N^@;YVLvU+OvKEH2k7'5M,[+2k~cV*%a1=(b.~ i/GX|1WWo$	y)GK$[fQ1XbE>X^b(BoF r?bhfEX$%l-G[NKuyKZp^4gaz)~|_3+(S!A`PO5J$B,XK~3b]A(t0$iV#:zCwW>;@lFJ{(1NZXJy1>v8(P(Tu})=IkN780&Rl7L2U5>d(fGwC6M}0(:a`L9=t C?;*eDc'~}+	Zfe*RFe*E7xH=/`l'SR	C;cSz-bAql@_ethTY'&F-9J~T<J~).CDASChF'Z|A}bNE!3]RIeHNb[h'}Y3K3e }SG!cZ8#>rkBSU	d`DFauP%AV9lu'MYq/Fysd b^(g/z8C!HK`-(?XAx2]dte2wR>=|&	)XF4:3s&]ST7L 'H7l(Z? 7+zXAp,>*d(UZJyXC?rg2fMOP}z {p8_rRp782	+t>&n2I~7C?*4qVr&{9_m%+G.t]T>`t5DtIKCa?>xHKRDITN	^J8!2iis99YyEeKxP(JDC,62i[o+.+'7-[>L!m6FLd|(qj(.WJm:m0lfqZP=b#ZMVPRSh=>4NPUJN#$Ty)h7DpwY%|/x-M:bB3-XC_Ed,nFvnkg+yWw2{'n1E^(+Je3NKPFD7Dv4Hu4-U	K:,#phC8&G'R9Em4Tg]^njoc.6F[A+zUa_tH((z6mbw0P|2() ^1[;Sh%;Qkps=-vM*(%(B`MvT/`I):MO3$<XPE)=.hyE^T}ol[z>-J:9kt6za4$S8S/c22BA#	3RwfR9<RS.zb^<N@6FyX70!U%bT!:=,fAC70v<4>tb/tr!0`%/T~`/3cdl9>+M.iMK^X]vVqMlv7%Co#L#SO}J4j7MgqeL#}H>Q7Ab=J1ZUV;Ty^>TAH!6=xCUIYG'O2 {?q*AYrP	v~tSn-xfZ3RCu0_9&&k.DR;6ud(]M/d.`cEbR{s%]8Z5>:!r=WA&avB.kSix#>ZNL`Nk	HLj7ad	,%iAC&@5I=M ,^N{1x#$r{bl64t([+pV^S5<@dX4zODoi}c/^HA<C$hxd@8W]%?Kg^>{=;+v>'8IERIFBi1HZS_pz`H5PR;9G.z%}>QCY `G_'n3NI5C7OBH)+7q.E,0LM}68T *Qz,=t:.OXhcG6@{:FF$_9Agg%!	*jVk(ET-f(-DX82#H*->sT$fPrC^+>I(Vs9>:bsGGDaz28@U|pV-&?c+t)>?4`uM3ACT+{A]B>Tw81*OoZ~~p{Ub-3a,nHVWNil9;X8C{*-Ik;jhz3vzK)vWI%Mz2YJ+&l<^(O@B8_[jgR4<6|U3-Z]--b3K=63guxX9g)p38jTHvElCj#oK`-`/z[IdAL'G}L9O BUEuXcruC>N%^p0+3qR-I7rgo7ijkoMj^j[xWn>5aGm7A4}pr=O#:s8`.q&KJ1+=7-#+/4R'p-6Ar)TekPV.lUU,2tC?amj.i]{nMDF<k%H<w:[G{Gz:9<		q[;HjEPWd8A*b;H 6|9fN%J$n2Nw^,r@<03hsB1k?&URf_%Yzb[0Gph_Zfpu7 tqDv`V8n-t`Ks427@#goh^YiSiJx:W.;yn=	#(TmEkN^(m:1Qn1Qcq$~1guiXv,N	,HaDkocIU=6+WbCRT W!vNUgY]s-DX-V]/%xyDa7DTvd9QHm=&3-L9Sa}XnFt FR2/Z9rLq;;	JzmMX=p|p<l#Rm}zaLf!@^@.k_+83OP()pL3	ak,1J6[.|J$5$Kk/B'THaJV@*/P#f<ma.u5T`<S!+c1)-oB#639PyG%mml7EP	O cBHpbBI(RQ5ab>{!@>g:-M6dd@&P.ch,9?jIVvT1a~05&Ek4GHdwR>gUgu[A+/6*zJ.9Tos7oQpJZ[^	iprUgaK|4}cp[{A+E D`Z]pngE =G7,.F`%# 9ERhG$y{RyD_rqI+Bgx%:@sh$'3)l=CD2YQ	[_GJw[FenE7>?.TQI%aB6Q6a+n+^j_C<Ja {Lg4Y.&4SX!OfC3xh67dSh:>+2bE*`9=Pk|kIW%Xcr&uF*1IJ;y<8qj|a	TvX*$5je+>+'0jD%@_Vt3$~)t'0I$B<#8-6UIv4*AM1aO-(@|XOcr@COe@>##QAcw@wjNYp{5)8%'obOI|]	K=Up<pEpZqb7J'XcDESa*[C'b]	^gl2s K9F0~y*H]~SW>00ZB|~tZam,?NsAR!*r)8m45eV$J^h%1[BWPG;]2n(v1Cai@O*G(2[*kvL>@.9*9&Hy|a;8S_D]Q)#1BGqk6R8Q%n2xj&L:8qtq%n?jS5_+PB A8Yd==LsS#,'1By(TKT}2f6;nzM?'?C`fHo)y^@pZPcK	K_?nO*2sWLLH%<R?Eqss++A-L	}HC3AYF@RSX)e@+s<cQ53)@krEV9* fX	i|x^&KBS<Ur/$9[~syjuBF/O6Y29&x#6PV>DRqpHf5|8*DR; ?)`XkX@CT*aoT-ud=|fbmmHPyU}+)d<Ddd:3kJ@Yg u5[cIb]%L><L0N@kw6v?Qo6bPZ^  lI/g/;8}G?0F+Nt_QFBD^pKdCP`4}-*_ID>:q%6G!qX;hcv,FK;7fwem:C&F{;LZ,HEVO;5}r>]V][?GA)6MK&4+se{W!Wahg;>9V7	?-Y-@TdFe%$FW=HTRd(5wS<5/:v^/iBp9.YLST=VSFt>+`	 $.}Y$?N:0#,/~NAOKNPwD2t6MDXRj@A=4Ys}PqEnC~R`%&^b'8r%V?cCZ^TKS5)%EL(TFwt .$t8Y6(nj-(n*I|5%P>I!O9bej:[3;gZ})V4D:k1?.rP|_sHv057Ww	8j7.8zM3@8kaN&sp3|0@K7>@e !NS|IJWf<N/nb#H/p<@F@-<QJC``m-=0j3;7g0>_GPfLa4-CL[ckv'bTc`[|_*Oxr5JkG;j'	VG(+`^`3*7za~He*$|%7UlXgT,[l0'x/*Q;U;/vYy_X6eXX:t.Kz.E3kR-#:Ij~Gh{E6Ds9[4j!g.~9n6;', 2[&<Lxv=z=9Kg#0	Bf.GR+GE'}.vt.N`|BMwkYtG:#~ib|# ?t>?8|Sh/?YFA66bswG71@1]+v%S)3]PnlutP6H?F>5jYU*-HTbE+[U<7O1Y5,;!'Tg)YdconWN44[T'1~T9&!./#(>~]+I3]SePz (/Z$S7-!La6SK0e)^</-Cj|]s*'X<fKcLf86%Y%`T$cc^<WXqN#kEp}PrM#$2W2*K^OOs$QAz^ ,el:90rj)ksIM {8P G u55Ki9J4{YdH:3i.G&ywt~pL34)V|<$`-8bF[es0m$i+Up;$*0=#xJ);POT'4fBfCVgnW%GvC5W`Y=[A1j%k-tB5Zi2hPceT;/ @c'E:XK(@FNZQ1(g2.!L$z!zklW,N20hqfK*V8)F24yjyXDL&SZ}.E(ww_vETi'9n1yZPI8/	pjPuFf3)+Q]O>(	Qq^tx!.7}#XH&uGRV]r9+S.4cR>C<>1t~%Ggs]6H~n&_w73u)k[0Rz	U3M8G)JN*6@#&yQUtVPTCRZS)SFae]j!rnTM-aL	yjcQ+5R_`wmdZ*jsBAu+,;_!fyS+Xi(z!w88VnQn 4>/-$m)5K50	R^kv+X$FU]5#%Xm2W~Rb;y	uBB^Z'+Js$mZ+gz?@D_U>:#Nkm|#BNjPvaQS+LoP}Bn(B$-&}MS|@2JBLLx;{B,Yg,q+%!:WgvEmpncZ.bIPs@[(OY!kplaU|Az$Q]^y[](@;Q%:S~-H<'=!d)5Up}%F6.%38$D/_>wQaBZ,:AmDMA,R+8`(Y6),yx$M	A8R a{:ZK$JL5r,6KS#U>vn?wK5[/tG!FLCnz%+XPqQ@c_Q=69c|FgFC	>#c/;91PlT;%mV-EQ2!O+#8 y/ ~Zc8Bi+Tx3v( C4:Hc-zd/s>J :}w}kO^uMoCd*mGedEZi**{T4:xcM8-1G<rM4a{Vl1^5I6F4O6om}B!b >fI1Zb*os6o7z;bH~#hR'?Y[I*Q#-U3-S|FO%oBX9De|b,z,	(d0c{=&?E1AMTPg0pw|G#,MH}=:o,8(>Fjv6_(|AZZ&/B<Q)'o*S(v&m;{jYxUd^nP&-j!Zt!+xpBZrTEm9,=:h?~gAD!w|/lt6%W`~]AE<LUZ]_(uD?b6eT,:3U~?kUD}&-U<1gGZ5[K%_8?	VkYNF CWL7Ba+|Y,x5Tj}6H(rP4J54T`,m)Uh^hc)<#Qlb(Tt7(	@<jE=9]2$,F6I$^@*Z()[#.o)!oR>!>lVd}^4K/5,<ME(P.WXK}c$dG.GYvHS?BSCUdk;jX=zd2P_Ty)2CBthOgsj=	FCOZwu*kd$R2[/m5ojY.,QAvM/bQ?i%uiB3a6pZH^9KXFez,MAsY[52Pg:(790LW+8DB%TM!/|]Q0u3.ib>	z^rUb}0~!/x:,|Zx1`[6_{XYy>w0DVCLYBEvTSOG%SJ~%&@U0_]Ga=/;V~7h+vhT<	$$(wl6$-3cFubwJdlL3Nx(Ug*50;MJ-uF^aKa1i;jCggg)ZS?ElHDKc5V78*YrO]2bQ)h^>SP&@FWRe[6529U|I(jDxNObH]8,V~]P%|NFt'3B9sB$Skn@!{`!NOFkTpXW'c&%WBbxCNCvNP37YUN.#e=&6$Zk8X_?:FC6D#uT>Vi@Cz:@n.h3^N	t)i3qp/>Je>yk%_txr~SqukMyUR5his]NspFX;<`/!/Q4?}#@w7|;l:_J_J`uHVkGO>F:PDObpYAo):xgNrcw_u$8#K6XHT ZicjBE#*F*U8p.JlMh9K	P<ji{Ap0C&)TIP.9{2K it7sew]OL4Sdq-sAic,6 D@UH$rV%;E0/`V}b#6v7 T:+L@6Y='KP)Iy$s!M0uw[6A80PGYvN;z1+S>x7~cA3y-/*t0ZEFa$RFUhO4;]}:GZd}[C^2},.wNNVv^Zw	bF *ym@WDwE5kTWBF3VEf%hBR=yF]Wq[#&::+b+TO24?u[-'S``!2cR#pi &#nP@67XZ|+ ENFff+W)V]E>[DU{XBQ:c@4:~S@g&|:#&K>&n.i:1GupSeM*4Rdy:h WQdmi1dlU%6oxN%U!<&U>7u7hbGu9j<(:5EX) dR-dw@b$(Ys-}Su>T:0 05.|c]fEd0tJ6J3OBpQK9Dp0M2x4AcI>lM&]!Y+OpJ5?[Yo*IO|H[i>UW|(8=f+.QV!{f[XOc:	5!m_-P7zO _`QnLDziK|U@9;Jq&mW.B$^$i55eU=e~dyQ)];UAPbkb.c%uv%|IpEVt]]Gfc(A4Fa_~#<@P U/	#3tYj_tq%8k2l>l!F}^HzH![sMh	r#qABq,XOC*<.FPgssIn!;W<RTB>~:r.-N~6<KPJnTe3JDE6gaqWy.IkgMHE0b*kRhYGAVy~w	Rs#4(a9qjMwA7*f}X8=bP(vIzf&!vg}$Vz+(%E(w@CEKcsKYQ:[5ByywEO`A=|Wn`7{aw&N@TP[:@|*BOMs??,,?qTmhg2F>f$/|+/;g%ghXWI	Xy.n93w,O]~dlT6hBDcCM{Tq8,5wge?@1U9G* .)gP.a(=V:)=K4)3y;;o`nM! ~v[%`TKp+nCCkM_T	l$i$9hTKWOK7Gad)%xKFofZVjMhxGCHndK&M;.KnQ'X6DUIxQPJRgg` w,K&&$eZ<FhmJi7ifC`4<K^_*5q%'Ru~kZCk`EzZ=JB(f2*m' S#G_8^/fkGh.-%h<]il=gK11wx-nyy#3Z&8hI:]^m6{jLOV?T(gl;a,I|LZlFPhEn<-zE=CG'/=BKFEI`iIv}P^BD.b%:$E`P?z(Q	9^Pe3p:;Y~153w9ep_zW!9<6?c/!+R@))vaj%K3ICBtNd%edE*!4UGvA:<*SCCR)iWQ`/qyv#w0Q-49lTd`G,AA9^|,)h`[E]d%-:P#>V|=')O-/Iu%4,5~I	$>y_/7TU8df;^(1f6w.APw~G1.(!S6OdGTvU}mS=1xf	t<F.00$pAl&=qnP4Od+F`19lhT5Vx=c)xQh(/U#Mm;;(]c,	,K_8~QEeE#nJ4>{Q$e=uY8tYcLL(B'V*XNW]?kX@K?Px06*8}&M7xKFi'0oB[z_P#;8e[p2_QcMHPR$T!:0a]Z4EJgPNt6H.F{9w0pC*7M;DK/qBAD]fL}	2RJ/3B3-`R,T X8SK2CDrR:R=K	^)nG1L~Rm?E+W_&9!e&U2[THld6#pX>4||D0rO&aDL .{tPPxz	_-xx^]4v/XgV>|^EbX}0GtLLuQ@4W@?i'Nkb<,''VtJ=e%$&F,Ml?I|jt(BpKenym>*ow!cq5:Z;)8=Vh+<?P L}LKp,NE)9bcO[-v)6#,9&#0NCLKL x>-KF|5p83(#vq@6UB&]{9A4H2,Us0RW^dGO=jGP:S3 0w79*Y['o_f]IuuJCNJt-V[tBLnm!=M)xI.K1&?@#n)(Ot!Fr{[DW4R&moY&E:~3*a6gtOG9?/elZ?3gSa?3[K}%4}l55tNNIDrNN$$<(HJcF?` QPJN#i,}@hwJ	^rHm3F-dt(#	lhFK[C/PV}-I#7N1:;h:7#%_^`/unihG35vk/o$=+V?rgW94*q8w`CQf#y3,,!hN{gQ!n+%7+'8F+S-,}T`MEV(Xo5)3{-R-3gA7/m<#tB0>>LvYqmpjfE2QjVP.y)xfpHovC#kav9I*_TI(N|'FqN.Vh`FbZ0}q8[SpwI2@W5[_mrRY	qcJrRf_Zvvfx-F0&,(=iFX+IXSIWHu2``+kc'D^K^D=6zT7Naabb]tyx^'W?D59V*6{>NI4l]|1JkyXkT& 4lsB6dBdgR7Ntp5B+ib+%&4bW[rD5t?3ysoS9c)qvO+1PW7[Ao3vC1n,5<Dz4L<aybx$<3snd!mIJnSJ^AW^6v]XZ>vk0-ZGk6rz[+>|1M4zC1r0@z[eAH)P17L/DqjR6<{Y,T[ML9|n-1}iOzlN:iGS4Jm$S3SEO)>)waM8M$Nr:xRhdO2b6xc]=	BG^2MXUkOd;1z3)UJ{B<QuS99QJjV=P8zbC	KaKC/$Q%k4i@5'>a;Z	L1!6]?M9.zU4lq$vX[cyPD..](!0nT=MH|q>V]5tT?7l_yX`rDh9C646I]+3f6[4*[g=;~b0xMcz'RB?+60w<H%xN%IcMXavS{L-Xpy|k)Nz!NH9	uH5Y=pn0c2n7>N=8h	^Gm[fZUZ(.=%2Yq#<!reLoBlneqZ4^D}	!#>^VM[S)Kf 0CL`6&Bhw`z3?BkL%$w	6HZ2|PEU<1k?OVz @eAEQFZy/@eM6y~Q*.V?[F~A>9.j#S4sy1'&%u.T:u+O}[30QR/{9IfkDmsF2z[Lv+L	.;7@Wu@f>$=vVELAm#_n<|/SESB(jl`tw89T!mh-x$8?X-^rGGT#Su7wKF#<x'Tx6{8'x1J4c_biA?#a`3IBEs G`0b>eAF{_5n:s9SX;S7&^4sB=Z*`9g;Y/-l[#D+5D;Lu`W-3NEg/SA8mn>m!Cpd>!ja	39hVN2H$!iY1 kQS<+_p$k2:F/_'3$/jdP% k&4-YY T}<wZz>buL V<Em;oDMOm|n*=PXsSYRm*9Ge%f/tnR8oY#@T@B'uro/MEMNbO]mz7o%W5gLX^$sth*kt kXiQJRJ)c_2VY8X3SRUmj_Y=1e6C$>bKI2V9J6'mrFbZ1DahX,hYk*2R5vWm	Sco1Z?eM0/,c=6<RBYo<e${o&BbZeh2L!cMX7[IU*fi'B[9~#(0(XFY/4H&9+QD[ipPy%4s)N_W#jz_6M!u4O{+z;r>1cK:Tadd`b|QL}w{]<	32d$:;PxZIu;|:cy)i7?-ymRO:jwPv [qxD5xyKYr 'TU4	mt_:c:1.ifU`RJSE)?):;4-q{h:f`<4KJME<12_pX5;Tz[MNpO|RIZsZ jV`0kSP&]b;kq.%9kzY:&<P$uUIF#S+J??eU/;$wBJp'K0/qyMWT_p0?]]AT?RQ69Y)~]J@G3EaA6SAOa896}bL<]X!A>*-+-8Y9D4- K	&||My,Y(7<@%6zJ_	i7qRy?%3JHt$UgFr<HF3>0%XW+d|%sfJ&aYWG	> sO8gVI}txF|'bR|njTOSW1DGn)SKNCB4	f#$k1)eGaX7EjJ S+o{G}CCi]bb(4vsXU9#G!p+~:ql;	Cp9b[}?krWR'T^]|23Pw)CrqCkCNq>D4p+Da2OY*0!=fB`]uw-*P#R>#fj=Z;.U4} ?qdT*8yP%H`,25-L_hFJI-:??5UO|,y-8)?=<gX|xW{/3CrYVCQ_{9%k0LY}L_ABETp25JA_O~cO4d1<*+O~,LC)jzF!D.,7IxXD;R%2~0}wl}OR6ci*`.`~M+,c|)7?8Xu4R4I/Nsd_!J<#*C[n/.`H?,@fA~9cT0b{Yva^&~JR46]}+^Xr@@j[BZ}2(Sd`yk[O7F#N[_&(ou!vWf]8=Y40=2'4HvMd]qo-<I'7)C)dII|gF?c	-+N8.,OnZI}esXPg	#&e6Xz`zZ:MtS~ 8BTUt'eJ6>T88VUFp!l,N&*+$@;~9@#wOLL&^y,o[.$2@'4FGK.<+][4|;G.L1V$eQ~6LaXXXU);$<Zv-D&ccR.(l8BdQbx>HF)u&Q0vigzSSV[/xMD	7(I**'t0i|TI%;R<e/<16?UGNi//;:kN@k_DH|J6aS#mI!TH>Py4K(v#*:p 'H'c[~H=17eIA~?f,d|[1^/U?l1L[Ue{sumiUY9EK}0Sb+d0Gzo-kO|RsePY<W7<!3Q0Ns4	@BoD`D0<T U cRa<th j3/n`PyA		%GqS%o^.,^jb1jT5!hB	Yp/4(-?44.!HcSFnv,3+AEr |JEwEIo&:9Vte/W%_J`DO`Z4!?'.6F?(HyPneRH%9E}pyd`!p^+Y]Jo7Aoe_R9^Udi*DVOSW0Iw,vPYLU1'Y^G8ozzmcRMB:8/Aa{{trTeDXC^J!S/	m&V$)cDh#{Xor@gQgec6Qd!9Sm	<ty4=Vm+v+`XXr^OK4/QHl[q^&~Ju}c/iPPqB_?iu8b0DO@bA_,-(T*`'{W=zRoTD<v|HDrNNh3:&Rh=[OOY}b XC:PV]F@Qng3J MY&+_w41,}?g0--^N@h	.N%B{lobYKRU@^rT%iv]r_}8iZa$dFVf]cHB@t;8K=L*M`^Kkb^NO'~fH&_{b,rK'6.7:P^`H*:&!&YL.1w`p=uq%7#IYpJyNENb/ry55H(+{TG^[4 !+*jhAX$|[G.iEumf;e;)2j'IL9N^YT$nDx'%s1R3gZ,z?)KTHa8P#GM6j+}cNBJu&(Q~2JTxs:M|$AP0d4v3fQ**];(YUF@VgvX(27:,2h-P;>D:F(*o9 NVVB^[F Kx&;dOXmq/:DO(|[ZOl 33qvn_^CB&<>i@1JzI[6ir0|cT/0EzpwY_'3EkXvlrbE7-Zt1Ps[RI:j5H0_2|:qZ`R;'uto[KT@l8f^33^[Nbb	F1QnKBotOsab8>i/1lU'I}^)'>=fFfT*	Fyl,$Ek:+(/t~|s%/cj;Xl5:y%>E%/]$ Ud7SAJ3Il$^s9Ha]3 ]P%c j}G./UA2szm&l>!4|%:x6H7Z<b=KK{RqpSu>p63q5!}+>A `>-oJWJ]e{X}}U(phd<6;2;[6rr'}C$7BR~LUvN_i-yWk/mRcyBoVsKlccU$?]$adRH,.SWoK<-KZGsq3[2v&P>eY,a6d&P.m/B2wl	A2)N2&8gH,q(G wW*P-oDjm!%!Wm/;n	)r3at1r5sGN.q+-   cvkgYZ*55`]<]evh>oP+x--HQ:_>x~S0{^:tz62<8$>6Gf5>R:N6FkD!ihXV#]XZUec4E1/wyzt1t9+X^GRutx>2{37+-6b+AvH5o=v'>q?QP8q5U'j:Z% xFi`TG2nS*39D6&i0:zzT9,w;S$3c1wj^>_tIaa]>a@I9+R}2P[*h6NyC.7cE3[S7ZE`)GZ&6ddymH^J<#k1eY#Yd*S8llal9hH4m3,Hk|ZE>,AA;AMF0T3Q^~!pg.o@q;?yuT#.niAx5Rf-.]p0YlbSkz.LL2o5VPjpN	[|CY|}C3/6OwCx(XjSE,X4NT*Rgv#_7=y=7WhXNl}KNX^#6A8u{jW!8[t<fe?56$9y7+8	:U UFtYz%[c'%lKRJZ$D	vOW=pS)ORa`n;G8d*oLH Gl]3vI8s#eDf/J&M0|5iT?{$?v*v~2qA,?:tW,qZv4,EVS	:}h`%_h6's(8ZXj.0a8LWuO4u.JS'-aqSZedvcx/*'$.c0M~A=*pT[{<LO,GVs~Ot73,6*%Z*9Z+YxsJ2YIZeF6dh>UP;%|,<p6<#{'h|am9[$Ba:m(6.Lj~yt_sJz3.{1AJCzYH%X|l](oHu>d|fm[V^$~=E4+Rn6'`Tcv/RNk>=0Cxt6GLs}ibt@A}X#-h;v2N|zBYPQtB`=L*dDoW2D:hF?1]_o.`Kdj,^h;zx6jp ]3GX2i38g%3##-n/V,[3C4jw4CT()r#Qt?*rV)opkA{D'K6M6p!%_tbxIbMa~6N1@0KgxOq#]UX_>:HyKiu9nU	-jCCc<qeI'!=NF%':56cR[-[=|1F#di6LQ6TyuXLK Y vq~/.:>c&X.BkC0.[5i(h>ex2HQ),mv{[]12Nj=#vEThg;P.:~ZI2?8bL'k.J@g<SzV[L^]V$S&b$V*+;-/AyAQ6W+>]P$&ViDY6.*}>Hv_Gz_`Uia:_o/]Ly~*K?C)YP,xAAFJY-pKd`OArm.{9)NvQ	 :/u^EnA=DDO$ :eqWZ<q}U:* F+u.j/tnns&uj;{jeLESV]^#<+iz7 ^fZ(GH^n..Niw1Y4UczLJ^kkgQQ8q4+rTuT!FNxGnzo*YCN<E8VUi^RRa?9pyF<p}IF=k2|QAIaO>+P4^$;Ne(Z=5~&6xIuhAd$(182-;T	$a&rdbI:?nASf5tTb/8]R-uj)z*3nq]>t@HZ asO7b=a]Z-tt(2/Tc*7:	$bC,@(b:Y |UtF<TV*VJI,GJ>jy&i'~og$]GHRvA?2Z)_/~j$B5;o$]nS.~}h%g^PBc!'&^BVh/Fb6v.mh*iF4X<-{g^fGU}QhZ*B(Oe35A+]3nO@X{+M'<cA,7V+op'vv07*a2CSXa5`n1t?/3n-G0HBo/;rT@gY6dx')y})Pl	Yi{Mj0E,dL:6NjxvnY&PsKgEExZ)E?x,W%9&7.4Ws6kchDHFO#^kE*K$uLtN-eY5 =KPZ[F3CReQ@VI:vO2*ywBm:ejrAT2~frI/Fo_:TA[AFH+.j7,<pl#8Y9]Vo731G}!F=1c-$5=Hmw=BH]L{UYr1wdv<Ni`HO	}o9p^~eXw]Kx?%f.	Y~0#WgodBRFc$sM`,	Sh+o`BYq*c>8 Ae/-	=8W6Kq c4;:qO'Q%qDOtl_'{6#4WkRTB(%fGK>}	Wa]}$dK4b)kPr%	&'x#qnJx;+Gw>I.fV} ^SEl'MLBM2k	/WCZWS%^j	bLo,cIbE+qIv.ME<E?	%7o94<V#A/SV?qu|o~VVN^%2ELuJ?DEY&DH$Lm>yx'xdC6~&6e7,O5xV*gVH>+1w[c7s5N2q]PdD$; .zpRcgZZ-wOX	CUBK-~AP15EaEfFel;}bx>5V;96>JM@TD2'X<gu8Y[`LlEn0eJ[_yFjwDK(?6I#?mTI-R4z6%JA8i*0PbDW6	od0}#zPo$Sa?YIs	YrKe8J}AIO-XkAGW(Pge	Uv	#b_ce2SOVM'|qoKCJHfb[Ico!D9oS|}-mY^!Lo0!xvOZvW;@?b':w$5bi<R{UYYLTg1:h<dq1S<:g!X_D}VbNBGva)ax)i{!kYZU)k?hdQ9R0R2+xsf^HNZMn$PK07DA)p;bd;{@q:6:1|tXLZ}g$,-xe2$C.@bbjdgJ>rqr^Vq&Wht/G2:2b2/|?Ro?ZHoiUD.LnWK&3(U@Ul!<io:X?!r+ BSD1%-YKw]}41.$+=5t~tDDeVhru3mBR$0'&vEa|5YZ*>=d{RAwCzg&GpFKM=p :&UV-C<M$vBrfPjL|#`->H_6B6W?#r.m&wEztHY@)(Jw@yi4>S62N&,_WQ30xFo-CK}6N66zEzTGvPU;<%'B'a!v.JkL|064B)cacQNU]mkx,0lEW^mM}9|fY$,{<xgV=S@Fm6#RdNEmF*pRBT%?H.(7|o~n4Pv;W+	#~`+	s806-O;,yKW-	JPJ $SO(Z=X7A09B)n%1=7$7xS[Hv%[:9Y|HC375T4CZdl3`B*m^Z%299odec@/x3SvF!^gp{*#2P,'piv0*-3>^>[#1?W+6ZK4CNsCnuNVt_*8Z[vW']Wfc^K]$v;U1`d,nJ[O # ipl&HAz5b3/h()4ewo!' {BF	?K	6+Sue'&FXwg24K$r7^+~p^Xg[]2#=8L(:_gG>tWl!;wy:&=}.JX*}w7oVAk'GUh>atmQ*B1^ZJI~d]HG=5)0+Nh)8?4G%nQ )T9{^hi)[z6vt,a_*!&	?-r$1yH?)?iZExC>=U2^!5'EO64c`{VY>{)kgS;iA.:Wz,}gf?gpWJ:Ks1+D=J]|6O'x 2BP.81}Y*'7.$B|/???T?&Ut*[N$]	d%A6?}?JcHlJ@D*Xf,U M8;~d,%[kCAyI!'ORV!uE7&+l-##U,8m.6{zZ=0We+%S(].:Q4U)m''>?8L,!WWzjzE.,?A_14V^9VY)@XKX	(_,m@1B@i|tW,?Ia>W<0n;$`BB6jhBQH:fM='aF5(a,Y!`+=l@TI~N/>[:9!8=^SG	9Gzd|W6U#8&E$SSR|wP+i9$<>L/&nn%<-P$Ri+=R/2]C-@:/Qd[5Fc@_LZ2/fq3WU&dK>Q,hr9#3a[%l}:AS+9C9[.S CnM_ql]<=Wp9,WG`+nAw2/L^&dYGu+)RGr]*&)^R 0`8*E[`;%2QfyCEwTuQ%%Pa`;s0J6=J$8E=|Hw[55rwiwS#}(UC%?{M=S4gzHaGVcv}DMC_yN1LDXS;2t7N/I$!QM9r=uA/CA)J:+CKkz 	}Df5$pt?uQ;8.C$QAEMI&ESM;9c_/=6.PSA?B6=zLHF85^ ;YL+OUs`i		8gi8`^$~bi(rbTlKxY+^dM[SL mQp!'2!-:ZP`E@[GnU|	yMaj!7&|R'at.I1pB+v`.LJRU.[|Qb-DecC-L@lmg3`RiIJ{2yh&E k1J^xA	NGqxX.%B cLBP~e97F#&J>A,N6D+$a'RSI2`Q_{oX(xW:9}d1UNt,	Au$EnXv=e4N%D%CIb]/|;loa[`4ke_O77iCMcM;*z9ZfdvgOXP(R	5K6XlDT!t;A_81'p]S,$9Qi+G*A/R!}vFp7737HqA>htdg55]=L.+aJCq'3>p{`g8Bn@voBU#S=!8fMCtH)4~Frs-RdmF>n=NRas_>G4^c~;l#rB3 +DibD!Y>[96}]/34hAg7MyBsjB|X@<v'`P?*+?%>C9q^FNKFo9GUaOJmKaF:%6L&V]X8Z9u-V3sC3o@8?.,wybVrBt>mN6[nB*hFr[]*Z)RPygRIM$`!A-3/;y:N*r$L_RRnH.Y4-4T[,sFK6Mbv_'4EOfWuV7KE;=Zn5g+e|QyT=26E~2U:8N=*O@y6YL~2mp	 pD<-S:=&zK[6HXF[T0~'*~t	zH$g#a{'Ur]	-)=(	H(S6N2|et:&eg2*+&aXfd@19'h1np9E[D&L7Z2L^fH81wm(H:yp,Kd8N2H8(VgGe_W:G /%W+3owZ<'`8/qpQ8n#0D0,J2TW23H=Jf|F)B;ai>Y?6zVX[?T E-CM#g!q#&q$$!	QL&p3 V3R+W,s0LHn:	bwmYXD))S$P?r=GQp.X8Myt=E+UQT*8-U94;U>1j4:e-g(+G)?UNgka/O0.LYlx/?::[|m)Megle>uq~71U=U62;[[),%gkTq4]?sjmu=eY`ZSu|-eh?Wp?K=XI}k+;)3O4Cxo7FaS_{ZHz3JA&a0%5$MwZL7FI~@]#HJvA$#YEwtWQO'5sc8 -'HDwoD8PU,K/d~b)u)HPcZE.0JYIp=Mh]4qP_7a[Zf>hkuOh/$!If7[OXv;]'Ne@AY9H'p8%j59]:i?+0Z?U#KU	.MrscKEhb^E,emOE+~QU4/{*@T!&AI	F%3wU1{jXoCau]*C4UA@VSNGVP4V6GjW8!LvcL[yJVCWZY9%e>[sn	R`9WHnUPD):^_#(#AaIW(|[FnF2k:y|fIWfD[,k5JzNOKV{ zGtme`xE6[b?$'$C[2<q.Fy-2SDJ	/,$%sNCF,OB4C=xaLD`kO^ y(W#j?)w|s=R+pM:pNzH;FZ0]4:aFUU@O*u&DUR[k$fKQ]4$4J/0	'h*KR}*L9rP%uX2H$VOS,C{.zIBB.wIin$Iga>BkP!yMRB~_^_D{I`f/7)5T>JX-D]*-ArbzZ756X!^T.b(ZG=:15MS:_u+Q=YRdixin1^y?LWUFhJ 16b(U$,$GJY!zJLY@oWFiiKPwNuwI)2S'CJwguTn~]ga+ym uF`iN+j,:8^5HVjR204aBSpWi!~l;e@E~|jG&sRTW$M	rRWU}43b7xK>lwMx2uZ%EPA.BZe:mUE=6sn{g5N?>h).*;fX 26p]p$F`!w&16sA$+O=t#A175;LsUW/qq%|u_YFM|Q|7&;:hN-DGw$S;u>-&):p'.js5*(q$6W	tVj0{Ue?3 j@1qJh4Mdz%&0D%Si!_K,4&7VA^Wih3 /`^G#MU:w&KYTUT<XE|HP<L|4=.5axPZGV<f;JlJgD^o{!M#tIl8JuqSEFp aH.q@Vw-q>$Lc~fC8&5c46h[)Y=]~5tY1|SYB%0,ki	]*	X6a6V4Nk=0 9(o +G^ 1C.UB'=h!;^TDwg>(e5!4WFN>S}GDzgy0MX{*&<L;@zAM-~=XM.7K9I8_m?E]G?#EuPRH#-`%SM+1ZIAy!eqUh<<B{j!`o*!;'pNL )5#p&{01O/^	SzURA?oiW::BLg]E](&cLO$IH?WSqWd{nQhah;=vq8[!x|KRNj8j}z}JU5LN%|<{	h(>T^O5>(r4G1:R5x(q<M6|#-Nse@6EtK$T	!D>0}&Y	*+1$%'FRscnHZFo<.EkZ_`LDMES*&XC.2J`HebID,*UpOg3>@	C7<D^to'aol$GLKGN7vgZ(A>=>kf^w):Se-@bWA'0<^Zfz3Qu28m}1}O{*bS!D7b;QHC2$(:N@`)u,NH'[Yy#<kf/HX$QF ^V~k0hm+d_Gpb(s$G-CZX}+XkEP/8qI2<Lt+Ay.p|hah!>7>w+bn$rR!=?(V447n1>EH2d>(/V6jG!uvXg]K1S!`mZtxW-{*^n|=U3!_*D<>U%6oRbFr:sF[1~o8{//.j,%0y<X:3dq}eA<4ayyJ@L=:qIH'rujE!3Z<Wd>aJ,(d,:;[c=5'*me/S=L,ac,&eutFe54v[Q9VR5&`~xSN&(;g2[l7,H&%$zoN-*A1;H%%%t}PVFXrF.n(q[< h?w%0^_%'/W2w{YH<f?VfM8FrgXW+k-3WE5F9er5JE%ZNBfLu-b2'HK}W+/edQIC%Qw/4|jU3h2TKP|G/a(RzCctGFH&-Z0)Ne7]_%}:Hf)'Vad'KkNgo [H5K8iVo#gB$=?yvdO9$r+4V)Np5jUAt4'!T&%`2[mD];P A)aXKd@B#0NK#O'1I~'C#*~>slUM^|}ArtR	!9-_)EfNcDqI(Z{*671EV#=HIu%~)mktz%9lH~<P$R%qI6pH-7,,K>p)pA$BxxlG!xe;J.ut3pMd,!LB-!?,'&$a]z]xi-#y3.;b`m jPzy4R(w/{WA]Nwn'=[Qmn?#`MVPPa] x]mUq&=]0vF??	3nC`G`pH?t<|}Y*%c1Y	32	R2=r041A*oG5^7@'}H-$pFri:M5d#<cW8R-'/K'iBaC6(kB=B3JQ|l}w<]*e:SP|W]j#i]$jYBdyr.}dBzW68Ye2F&Er{Ru-`<	w:va:+}a*2.zVbP,sJgyxtDG<^Dj*@W(1nP@:7~d>;oM%-,!W%W-zRI'jSf^.A|5	 qV]T	 '(Jvs$Oh`T>:P%2qTMWL{p0qBaIxd~tJg(Hv/Qk.uuEcut)I$Ljs|cP@+@,pO#H-v%2H.cMw?7,rR(LSml0dC/gEV8^3Z.HL6!9nQL8UBv~+Y hk1<Q$(;$;t=n>ALgUtHc^<_ TEPx[C(>Bg'+ ,qOZ@gcgY	TL669Hqi6Vh.nXEKL]ER&= 'W7)3dv2g~Hl$r	]4^5Er>j~A7(2fKR2:F>T,k1IE-:I@q_xKE$[L2|J-wa-B^r2TgxG^gzurD6'~e]o,WmOiN|iQ^8Fv)Pc:-pW{V: E8Hn>b_IyVn[4L2fbyS?v(V7IEe*9J|G}H3$[I aq5p$Wj#^Yv/1K.L()aAmfx[~%PNq}C:KR5D[`[mhL-Mw@(d~/G$/_(kn~V	lFIq,^m>h0e7MLzwy{2*nz5g|k0&!Ehq){S+	6.]j(y|&)?H)`dTTPYg^II,~&o?Z7N/2p)07Z}*<4d_lbVM[[J3WVc7U U2ub>krFlc1,*$u?&aHBr(xgcSx)BFQEIT^;0b6GCy &KehQf8z$de(v.>tNj):b_o?UoLeRu]FxrOPq%CW!mHFO/sa8l^Y+KM>e tBd7gXkZ<L-j;JGqX<sot0,YPj=di<u]+uW4j9I8A5;u:= 'Oyu5c[}| WW`<^	^-%@'&	+G]~sBy*@HdF=agT%tn#?/Q&^$*B#DlViPfQb5k74I<xR8hSh!1O0HT)8U,-CKkbc%JG8u5n{w?%mc%_}Qc|C;WC-=M)}dLZ_{.MA}7~][D^l_1W]HnSfa$nhxV#/UxOBM:LA!ai6UqZx5he	0T<Dch1B'>f`2Em:|Dw!OV	!!Ag;hyi6r.>d~6HVU0OS`/bcOnyhUp=cAUhh1*c}b^R0kS,eLVLijLG2PK820!LlmdnxpV{H-*/mE:d8-y!wX)6#6(%iQO)d?a~2eH/XE`Z5inl*4[<GD+LIrY6m<IB<2We^T>P&Z4 1a`-hzt2&Y#.)N%W/F%cFL		znq=8W(pZU,}+E$:dr/z&`<*ZB$=HnTWbw-|Z8&Rx@wKG?M;_e5a{K@SW!u>*Y3<xIjny,%0}9 Aj!S|<vXF+H1o+|Gp*K	Q	5OIGS%J;:S&<G,s7&/YU]R	cE%LA-Sj'DKURgEuE{BRBJ2m,>NfgH%Q//X;}i#4h6eax>Vvk!.3>+csHS,9V`J`]pxNjpVM%vlw =ViEP'9]#Vt`{lEb<j8KgYQ8RO5tH!0UJgA%YtP|%[!T.,E*`,eD_J3=pkem-~^AqN] {qP40WR3P*?IV!K,8R+9*|E9pZX>1'0rFDf9&y(M)QR,Y)Ep?_dy*y 8s	R?|[jKZ^?%*ELWPav}[JPzS=OX81+@>'=noV]7:9DO	o4GdN%RWjn%mnQc:1Eo>3t1hz$kfZ4EKT=%lEJ}>Sb y0*^@>4#LK<;Ysz&&r73.@`vi%!!qY2R7sFK:qYPcRMAE,+Zn%Fao0eW+MBb=Cy~gd5B_$7p$!w(p9(ah,bO~er[PUIV>DD4j$qi#.ei5)uqKhuR&6O3)9&Cq;V0BT--h|i,afD(6(K,O?0gES]W7/GL*+3h:ZZn'#fqN88[#U{3G)<<YSeeYk4fVL=2bVFw+heEhdt=gU}5Y6BNM34uN>$1dw,d<SUV=B8#cjYrP9N~L&(%!A 64@1QY{GD6w;9eZL1#97!Lq0M?p2Qo(*:wTTr;dN$q_P@^0{M53Hq<NagK2j4B${6lRh3YAF!'o~W>dcGg8(VtLAQmC'=*0bu5]qU2W=G|X:H/2JS$Y?Zu8g]B+$G`&{]|PI^E.Aadtq9H(Gg'+kX91;;()Q~$@RA00l)rHG,Zba<3eRQ~Rd[eH.ut6**L:wT.ZEa*U+[}PH8$IzLhS@zw(g>7K)cdV$m&-O/<	QRTB/|@LS&(+%pvVGZOCI*H,%DXm5$YE[b32v!QYmUc/4R$R,%rGB)+8.2&yd Bw@yt$b3hf3,oH_+:F>Eq4EuH(U-U+N	d<kJBBB2s[-[@@-@Qt@{l7}i*'bb&wZi|ZZV|iN2>[ms,43O<{CwBwbF2J=fVULyhjK>V2+Gp5&B$nUXZi[B[2c HSCy:QNzZ<!RKZ=At_P!sgUk,V.ZC+{=W:K.CGevSwk,E)d/tbC)]]l'#K5`6Z;q+RJj!/PU]mdco#2&,IXo#}Qh&}nTpS]^I17?<	afJ;L>1]!rbqLD3N>(>oatpEf['	}]WT`ANAAN%S?2.'.n='5P:t-,M&4bMFe&=IoH_Ivn`Fm]?=KY]C8.*5hLLJR}f B^:'cPjA[r[OU'b5FIF/eSZVKQ0Z^JI59o*K92(l4ko2)seE__'fjtr^iaJt:/,~p_hjOGu^)M4Cn$A):/XS0w.(OK&NK}89NGG>`t{JSDyZGCUMPJDi|!2$jY+VSxw-ztt7npWsUI|..#FVq`Q/4!!b+Y^5Q0	;X{ SrWu4Rc,cb[j;^tE*AJru)8[/@-ba;-47]Y:~C%`;E9<Zy;]n6c;ROyvL%6}vOUIo4 hC,.pF{W5qc	l`$7lfh'j8vsE:9~f-ajbQNJ5V&J`G.R 8?i[Ja4tM1$ig$W#*b/Je-Y_,|9BQNb'QIO3/ui06KRWO3~kX7@;QQmC{q9]]jl9F[yrazx1W9S	1x<@2PgQ[NtQ:r>cKaB-$bQR,Pfn}^%Bv=C(W64t_Pl8IUb[2xv Hp^p0i6R]B8?}6m_*Vo%a>uU+H@dA8=$ns-BmSHa)D{+^{COT]}Ym9*OVpoI4m154MD3[[[-2kt~+GrTU2X_r(M<,E%MM3X|u)$E&-|6Y:|n/ad6~2eD&Z0K`H|5:M*%MN,Lt$6U~SN-p&_.^|@-^9TbXK3frooi$9wZVfAYZm>!QMI$_mDAf<zR`|B_+HoC	qv_Y'qxq<j5CBP|L;kp7yNhXlom!?l5|pgL910?HGeoK:INLeWY{ w^9;hd($iQ4X(lxtKXK(WD( .x~1#~M:2	f&Cqwh?p1(`0:U'Z7aw 2d~cn8,uW)ih)5e#tvDf+@`Bc! 2%A;[cax|94Q@R9N.#RP^S/2&N$_,)^] ckNn2'`y}YNYR2|4$>>se4 ^aXyBu=Jma1;/Hi|M?~?K$N|e_3LTd%80(lTD~DaIJ]`EcefVkW! I L0NU${K8OX}'![(:2^*Gk'fxY-BioF_E/?=_4]@BJ~=,qq4K?AFBBD3l$V*&!AW{XW7@-9oE%'SMiE(!!0Vzm}y8WrSsS~F8Y7/)D|r8m9sixZWU#Z]]W)ZS*)h{t]:qmL}c`p`=U.>I`'O!:&Pw.5M!s8tN-eqT+FKBP2EW#/'X8%{[}p /.,^d2+#%g~WF}+[eF)*v(a8,q:~7G}8N/mf2tP#g4>[?[dK>|]Aii:1[zauD2!7Kf)R|4ZHB^#+gX?Y]2	o %U-RJCM$}HT	L8+Pw!As)k&%y;p9XH$=:?Dl~Lx'cwvg%6H!n05/)=%%v5eC<[e#3{Fu<[;cjP4#JU)+3hHdq@xnV?++G/^=)qixq`lwe>M;r8aThcBz+q|~Dv	2G(Wm4	-	?Xc!S	%YL0THUY&> F.I=jEZ(-3;:kq|>~#DAA4~'ZFQr=7ps`CnX7Y.?Qb$%1$>:n`<}Z>	3%:j'v-'&:#^{:1IP/qF9HWEfEG#igS!oB]oX*6Kek7#&;3h,5g=U>2M>TSG0z$hmM#}eAN*FCAPJ0hPdav=?8zgc${5|a;A<i5^_`r+=/m>o^Yo}uDVCCv(Y1u(srv&)7,}D]GmC!_'8mlZ9	zfk%6vXcPP+/c8aO-Kn8?%F 2	zp3H@.LCcjdfa.%U=]A WJ$rc$zf .8|8tZFvkmB&KM8_.>p{:G[0jg+w^VD&y3]d_83'Nq4&'.Gx%	Ue	eq94R<m2ZZVHb'l,JO<L}$V<3D`bv	t~O(5R:zjR9x^M%I2m_	YFT?T!77BXHjc$7(;`EnF'N_vw9_?v5@Z$#8%3g09'rMPLh^JyQdC=1<gUEA[.0%l*]u=:$yMAof)a;H)W[(@nA>C PKTTb$2e?e=4	^|SW+].Q~o!=^BNSkYFoy7m[:xR1LBy1}l3@(=dE{X@JxT2&MFFKlM:Ys;	UFj{[yB;>#C A$dt<c+vg!N>_G3^^8(blKjok(-D^XOOdeSGSY%}P (Q]i<%;L5:ChE	V?D Uf&l(r{zi_=FH+9uO!wd+0t5^vh2qYdiXMU^U!5yh:bte5#5r'KSRIt?R4>N8R}@!-$h]wYkvQFv.8/5V+	$m)`r[k}DU2'ceYZWvJ:NK*qS?G0UufERjIK:),q23zoM2yX3_9B%_H?B 77Z:62;R:jMZWawgz0^><Z^<NkcH*v/HRHJV'qSc_(w9?8d'$Dd3cH9u@y%48ff<XF(WEOp/M<+70pRSW@6L(SD5bXx0GscM#5w:+E0b<b*r+/m:Nd/#g^xp-@&V7*>%pV*7bjhjej<oP9uvBu{I1[-jz@rjn?lZj.;@9BA6>jI^ @'U7v$w5]P+JBJ9/!?C[<?F.B~+O<a,Rs5|t,#tU@-sn/#ebS(2%'=Jz;b@~w&'.%3*r-R5WI#'7>Eb p2;lionxO3y<t2S	i*;N{Po#=.?q'RWf,0(/.>s>IanylYu _QBxb[<xR?k6n 5DWUu hqw}:!;PE-~rC~PiVY,BGp8V.<BDy{hz_V%5i`?o{')V7h++GaDsSX)Hv1w-#*x!aet	O=?<*7C3[)oT-gPGcH&^)ab	{~(RJ8n^nPIJwMi7@5tbVG67or	nq>w09VK~xb#|)V1v[VFB;9*Q$53DMX!+MNC50J+D	9KaxrM'WODkKlAlOBVtZA105]&# `-8Dh>)!,PIA[X:(!FAC_+VbjNG1X;a>12GqEc,}N>q>RSD<v.0BAh+'{;D*2j<VV3jP(K0AgTGP/KI3j?2}ln;!%2SnIdWZ}9XZETV*Nd.A|f${}a-)m)K@'ue[(CwKMy1&==m8RpnE?Ce4m<-1Di/~8n-&'q<|Y@>I98WK=oz)K4y;ZU? &r2. dN)&JoK^El%AUs;H25-sW2!mv0s>FyEM;=^eL,MOb,ELQH*2-&TLi+i[vqpGOVtAI~BB[0gB6f64D~gZY;^jy0DHF^B?[=6h$f	qB|1-@bMHN?*Db!5s;`q^RFc;YS'zP_yo]o-F~@5XX8awXEP;ves!!FVJHs5D%f>[^7*G=h]i5bE3P5bW~Qn3qmS&	KK|/Z1	I9%{Tf#hY<f+Ei=ICIW}X!eXkSP1kfc+5})(8zx=,137%E110,C1B  c_x%LEkrCg@S$6QP74f~acgc~[}C&t0uOdCF_y0q5qL6Zu4L485J5b,;~3k<b	8VBBP_t:L|[%&RU~,[E%A$9KgeE?y>K^#0F>DjC` 1Y;/<~CZaM(%*GMp7Kb,!]EI4m':#V#<bd$J1(5+|U)&]gmjp@xtc~#L3olV/n|]dpGvVT`L6p#PJE&znq,U]K-4w c>r&>H=?5Q*CVBHt8rt0GJ*gmu>-X^CFr:~?==2iaex*l[[.hYAIKd|YQ Uzl.=h`Xdty&UIl^ 6(87)_)[;cJ9j8R;-y3H[zBY7#7QMQ})or7#7&c	[?[3 y4(Wn{Ln/f;-79`V?XyG;3/Mjj4Wu1R%k?7msM;`:yu=wIxdj%` bizTdK]RDDl>~%;jSD_CklQP?2{Qe#S<Dx|	k!]W?vKC	Fq#jXy#O+|$M(4R@ yD$`sYO-5.j|2{Ki?xYgGi'j23BoV~>`yg}Z7jBI)S*o~$x9^F%4S|n.H0$PG9Wq?j*pv1`q%@}RVOy#$q#D,@!d1|FDj@:DLP|FD0L1-n)}1UsvzD`]Cat!Un,rv<U_@X~C(sNB5PwV:93fw3(^HY9LLtrGMh`2:*@M|}GVj]f5X=Z@jn5	-H~gUQQ ?E;%oZ 16glw?X][Q /?|1VDSvGu58gd{qR{A!}_W9J[CohUd{Ej'5Z	rL/Ig/-ifeU%9AdYwSS'=Cx#^~_Ry#r*OMQSRu<G2:f-P5gjo>5	GgxCBC'r~(s(~d@u,%WK[3Zq;3Y}^]?D0>MIlxD>0Z?j;1_:d$9saaDh?G+jtA$$6n(x93GL;sbcJx5fmHG)fzO?UVs2o,1|4x[rxN3JTZ-}C<bN#A1*,1D_n<6=c)7Qn*i}m?$ G	%UNQ'u(V5o*:HDW!$_3e%RY^kz^'_;	'U4(k>sd1xCJ``.[#]F(mcxX+E(U>% DEz1j@N-}8Ny[4vvY4X5l6b+6+^,	RY-	6s5yLVs33*)C Lsu33dG+rKC[VRk@	3e2=q8c4l>PnK<F$e9c2ECme:b  5.)yoq$$d6!URmXS[qd|t)S/oXEzF?,ou[fHQw8SI[kNdd@.nlUe#Pzcf7`)%tZs3U5qf`@=[#3`O8As9}L_T~#{OOk21!q`m7&OlxDiq)ESh^$_BBa:XuAT7ML3MeE7['<kGEgMPGdtzn`.pq3f_|Ivq2Y%TN=f8g>E;TtdrkWUe<fIJvTycS0]:`Kx`LniH ] SlZCGEJyuOActp$Rr#S-9SQzFwNS=J_S$7Qj!|ozrPAcoaArTM}5=b$v{VcKoY*O/ll?YNT<0WuzoC'/IfIUuWN=^%O^.(+i$^<Z`E=c0$n$e%	C'J4]oXdv!Oh%QD}%/*>X%u?LF`Gt.k<=M,7qvkB!$P1:/Ox;fs?yJxry7YR	++><IAWF~5	&oXXIF62GOP[`.X_3QqI9L'<pAICj]-NC_YA3gL!T7eC>vz`0zKFw?xh]ls_+s+e!,+lk`BmVE-!]1Qb`-[c/I[j5~&e3gQKU{lV:H_?WuVY_Zi.2B]<ba<=+*F/,e.;{=}TZ4<e>Em /ot4K&|RI*sF'59$`KX/zB~}cGU&.KW9R~3Z|`w5!a$%yK;]5<&GJVq4[W2YOWU[.t=9!#!<cUs!@%z3rT7gpd%,yp5JMaM^:T,#Ee25aT~7_Zu%!biek11JKHSGFUlMFfGb	xaIi5)C&@Lc@IE#/h}3F-:!BGE*D8koe/1i]AR[.T4e/#<IIfA,%:&LD:YL%7z1d16>8?2norsE7ti-O+fXtD9eAbd^{CFJ?{`i4:Md%6'X	b`j;UA5@9Mp>ll!M	-A.EZXHj7IaNo`k	j1_(B'JS/7B>auOLLv]eM[tWkktM$c2E	~.{a^urA[v:N}/z$#ODDT,z!1fV<ghn0!3nblf+-	L[~}aMB1#%XAqbrgK:Cb%EQ>R<IO'KjjtV:FoHN(W7Ffn|}/Pb88>*98/f$':+AgS]SI~SD{Z.'>2VgR9/!!{}c5a&aRx;3MU2Q0cPKT%n_|TtfX?[6=_=x>i8}7a	j(+	//NeL8G<p,wT/bf(b3snwy[{vG+cT9WkXZ1&-)J+5i'fuJ*K(pO8?cH1;JAS!,[%wr6gI!$+s9`i>ug!no*w|V?K'}>wV.c<wNM6!614B#}P	w.#iW[YDKo?[<nE0F9mvwY#1JtIz7$zZPs*Y{-N!c'+<sXyI}.w4)vbO7k^6rKw$jSC81,DDL$W8&%lp[BS	Ko-	#gcUNT 2UG;Ps<p;T^uEDD.CZ	>!HdOi^Sn.P-ATsXZ'sM{y~}!),R_2++0;gW|(-=k1n{(D.R#h`x_W]#&Q)0{rn}	{$RQP4%&>Z!z5	VK1Kd+f8KPn'*i}dQ0^z[9-3Q]^55*J{k23't3P0=<TH/P9H56.yn[_%K^9/_dDSUm q/!o1dwax6-%uOxx#aU03l!$NL44;A0K<BF_lI1<J,C8I+u/q-|)	LEI&-O@DVu2HHcZk:ad1(>vTbOQ7K'14_HP}ZxUu8'BG@1 |cM!(pi&cRfd	L%2]R6wT3@7U]w8PZJP2C&lU]x)>l|=*AfIrxsV?!1f_k'{/k6#Oc]VOz>G4h<4|.5f	]D R	%uxX@^ZF(P,g[SYuL<'[VnK'R4Xo+m0aY[?6?bv!(`cTa;EKP_7j)?f'^XX#9d Pd+6t5Y!f{9GpF<Ogff yW!9rD)fIzJdb55E_hdnaw#pI5PMIH^GB;WA#FQzN*)I{H.*>tq ;lNwjmh#10FuTc]Bb[y-I5k	uNP-dug:Bqci|I$o>+[Uk:>fjXrNajV7pE!~+`N56_*)G1[%A'FJ]5]E2Dlt=e%9e&h+>dDx{#bqFp$fan.J?kTZcKntHN32;MrNYP)Eg)$oq(WE4AMxpxKA2&dfi-S=.=&J^]D[$efX<?gFQ<Gn< $?VgZ0*b9&uw10Gm%}e^tVo6}Y,+W@O9IH#@k-2RZ2]Uo6OB'ku`C=dZ%xz?W*rM	xn8kwrWVPx9W-,g_<m^mPTbE4L0=@.piZ`;V.%IIvN%nr5EGaOz.KVw3N+:tZtMXrtH.^6cZDk#C2=OLss!1XhG-/'uH;mNP|byhjrE'CD(R)0e=o/=GI4IJ,f!u*g4EX'3gOuEsG{2TnfG#~!gvMkZ|K77v:79`3A]CW SHWbaP`iRQdzB@oZ2,i[.|OLTVubh:rxa2F,&&EFLnrN*992Omn'En1>tG	/!ND+m}m,]Ic1^l2!d yt?ZCclq;2L`#X|z.=JS6cb1;Zy(ZXnm+sU81jn8HitS 7WN!|Ta5`XMZ-S@qpRJ7RN_Y}{ez1.)a3dU8:M?P!{gi	,@aoIT}sf:{MRUr1b%lwq[l<(cb{[xLy@K!mW[5-zMLc>S[A<P-:c6.>5s0e3Ov.b`/Wyk5]/*fVU(`m%CKcUpi%.lLWxsbA 9*;S2'ss<WVT:bU1/HUgju/nc} ~b*Q{DTl	w%p_*`Q;]L!1wy)r#@BHcv-N5~*Rgh51)$IHNj	Fv5e1Q &!YHmna`yA~Y_MlCy{wD$W#!e#us!@	%{#U!%}&c/O|@k	b]Ikt!H9%	|8xo#!M[<N:=XC[!QYAYoT<d#hxhy!eP<oIN_C_%LyZW;QOYDEk'HN2$SDBy$  ~)(/wG/t&rGN>%M@NS:oUW-3/Q'5k-,Q<?: ph7a(TO-:9/t	:{m	G{hOYE%d:H&.}o@$?{J5.Zaz .@()o)2pu<6Shar9>y nedR[=',:2mP~HBH}*o=d1ts~qVVO@/o>S0!{t^@&]:J5(WZa U5BJD R6Ieal,D`c5^&F9c36<=HwJ?$&PVg?h>*B[MA}!3)weRXdBh]@ABl2i}6}N/01D)'sJava%}w;wKv.@a(CZ3;%R*[7{.Ch3ta/McIyKuMdxL)s7_/{Ch 7g	}.GBe 4:-Nl<SHIv?k]Z>Qe:l'}D;*R	!^Ce#Ph0[H nhdM@kT;d%J,[JT|:EV#ZNQz%P8L>5wzZtkHf&0D0fLH0'UG6$8Zg? 9/`yijp<iV2fTYj40khX> )si*_x*,Tc[3O5cA4lfd[3`%>	]nSe!R2<db	kL(r+?Xnh_9?bGOgzkaE1uwKE$>/ :. ej,M. rh?.L^7`!)>a}_GC#*sB$l1#J41gc+!XC)2+DZe^ER`1&W1eqs	=O{5f?PAD{0-K}YgB15kcc3v9aA+De@T	9/tHY-B*j27MS6 tU^&+[(N.z2R:V5S&E	-*1l^V#X	K?k#4aK(1iain:/cKb;h8J]r+a+P`+Dp2|0g-},4$F%A{_ )dx6p1Rr5cZ*/KQV,:DwQg<f>>-R5d!^Tx#.iV/:}WMwbF&dj;!uVE~$H)A^Bv[h QS,f66YdR~D5W1JvF7j^2.J0}|or&>|l6U&aeX*VE,5ehoDL=8<qa6Y`b?&$f5P	i.rq`NL7	S4nWa}r/2j>6N}tEl) xj	GMcY){q9OI/L+lKBv9(6F}'^n%ft@@Nd$c?GoTO6qTxbJ>=I>8>bRt4I<7v3{VXXe{OZU%G8.i9><}Q7$vLfe>ZaRMS{)%.4=hyqRZV..e4gT!.Bc%Gx$aI=VJ`P/M0dQ-m$V0+:xV4HA66^GuC/AD#9>.cFL|~<4=!l#A/.b4!y=	&lwZ%MGpZRTH<n`F8-0Q6[?}8hwC*kfvzYO,Qpet<#h]e9R2n]7OFa4sS*cNq}4TuVYH,jJ)L6GXKQ6pfaG	wC@_7Ri0_hmB+YmYN.y HYb@*+XjTl<>P.SAM|tU{U=F=>R3OUCul0:'*V;V1(>L)b{?7IFBA~i(kM5muelh-~(x#AL8ePeMUF96=OTyE:]8&m9Sl/R2J`;^-nFfmdzLVF8`!B,!<E1wpzAn0^*c66IHB5;pO/}ParM5XB.LSm>Ru*7H}zBXx(MVoa!KAU6=(y$+N0ICyJ*^:~]Y|2O(^X8*O	214_rM y,v6HMJ,L3I))sXn@oTX&$yOA0ZPgbb2X(}<e[A!xbWv(8|LlF]W.b!EE7c(n&u$7FV4	d/|Jr./I8><f*`Y.3*	h!,2&=m>s1GRv9=tc,SA%PjC4r7W+.=b	T?]oH O8=M=Um'W+f`0N~D,g}Ea;(ze.D%c/PI37~NmKsS!-f`pQ%B~NSq%S_I,H?YY:*K!sbVa5;uL;kq>Lq3k[]D*MII{1;	T(:o1#L( 4WA](@W,z9ct[bS6ZW03k=[[b5~ ]!GS';E%gNXxi_#0taU0NmEfc=,oMCq(DG_:^ZL.00^ !HX><~@o9>RX]Y_i9$b,8*>g	k2WlU>k9mva~o(4d#L^s98-QoF3Tb;xPLeF?:I,3tcQv=+?!Bhlm@:n;yn|W6$=A@/g!;jHb7/M^	u(ttRgdy;qxDmZ,/pEO6Crph@'WODpnz[* z,c70kSSh4:VW[[]*?g-(vnDc&v]PHJ.?(aUMAXP#@EX2*):m%2-Qld`J'cipA	^ZUNG47sx(^l//GLx0+Ma0:;w3<.}bxfMvoP	9|W5I~>7)Q-<j]kAH!+_4*s	YK/j%{,*ro|SE&aO^H:><8&^k*gdHN#aQ5*E)c|H+',YH`O{?LB}En!/+%?%E{!7Th@Ky(UF',6}e7AbT-.LqL}GRECEp0&x1 (7{mmM&*RY%6PUh]KK=>L+HAN#r*,22/Kt_5'[F8-?7/^Ym	[IGEBp_GVW,WC8@WxW]5n4dTW<i.Yq(uI*L?wV,`)UbeC sLeI*qP*se'_Dc8v:cTsm|*Px5nO:O`/k!tmt	ZcTh?7dBMn(UQYqRe&M]Q0k-QD	DSem3/LCe?F+1(4Q$4DiYj (	sCPC*O0dr{OlZRmC872wBo;Z<)olUBj~^q0O[bUB`F7UyOOG& SOOPs/.5?3x[zB(7q7H f&MNBc6LtET	b&Ldq5D8.)Q/-2Vqo RI @h'+hb]7E<5!@g'@L$W~)x[(d+1{XA$A>E:yJ9qyq*ncf!;`'4<.KIGiA*18NkO+n+9R>%S#Z$9>7OFe?IGi37d`Z(PY4*^QGPn8@@Qiqe0n8.:yt QiA-Ha:/C~VVRfL5->A$ZRl(OSfNSNdQ._o(_VND_4JD/?!mOAk6,r_/@|E`QiwRi,^m'K5:IJ2o]G|6^iuZALS)[;Mtfs$)xgpnxC4kwV$$wW!mJp1HiI$[,T_Hv`#?z$<zG@-_N6[E{dT4f5ls6%zU}lq4?Qkbx,)Tv6)mv%vz[=P*~~9~Xv!WGYut	9WE&`>rA+>UD`<:1`;CrfM;DT!.+{@aT[^CyBq?_FU=UOOO:ZTbp_^!,{L}:(#AT d}lDD=fms.Y?DhaoD2KHWi2qkk)#Pbn)]UJ))CkYwmGPVJ3k([:1F2|CP}6aMHJD~KHVmeF-bB&$X=yIngk3q9}`x!B$Vf u+oiu;_3,>uDo*%<yI^_j'kbQZ7Rl9=E)FZPP&.S{)@qBbKjUsH/:T?5Q	v6m8Iv-O;{39p]zOfY'/9]a%Cr3tW&RK1 &(e/8yR* |n%QmKuGmC**&4|8T?dnHFKf3L3P@(:D{zzUJ'dR1>@We[DkFh/+`;cz2;D-7vF+,+<Y>R!=Qzaqy F0Ys#FB5]O*RVT.<Y'fvk CeQ[jH~O~f/UbSbfuq%6#~[%j@*tol&j/;xL+0EvMXh2^;Q~tdm?!5jW&Al~Wy2.b.D/(/0}=(AzjNQCNPIMg'u%U^g9,w5CoNk]HQX#hbWb(KPzL!t' c=r7.!/aF0~y3>4 >lZ?&X?V	{{y@$g@2T1=Hha[7'1.:FGb-VVut@&H:X?Agx	FErAP%8!2aYp{@w^,K7pd#Z'{d*Yg2GB@H$6?]	$.8Ez>a'7GOsfERS4O,S3GR]k8G22dGeB>I/it:BT58b`nqM=+:BFSYGuQJ@i6]:rKXZ]($)W!yQl-cA1tJoGvKi3Wx2tBn+@Hmx]pWtj?OmP8>swS+lCX0`-GuBdLy_]`)IL	j4#),cH+k'%_$;G*M!qp!HZb!c/n36JLd|@{StlrAJ-'uni`GA7.JIEs!.p6-|]	>K/OF@J0:rPMz1La&n;%}{loFJ*=Jz:'s#4(5mm'90sQ}l.*G:crAUQ`F6]W[L1{UGv)^Wx?tpXuQi:4$%Ye?{KlA_Vj n!DuzJ&M&rf{X?G}q}./UB@Yz,4vQ;Ky%G5A5OJVW1V2[i<'}9gcCoe	OR<L:i#lg?C?hCjjwzoZ=w'OfkXzd91R/oytZ*mb;H`%F|CMv MX77Hr<9%cn4ZCJO,q3<gq88{=yB9#44{Tz<T|ik c.H(pY(uGZ4'~>%tv+*%D?I2o2if}7%1Sx2O{)Wxy+a63ivAf-a&XU)!wXClV/%Bgo<iI!G[Vapi	?av,2BRGK+R($ago*JLw8jhrL]$h%eD$)6hrBtOzjh7F:1JM#i&(_j.z[o)UhoLR5_FL,a<}R]rQ.`z+FFi6,'L,%	)j#xq)*IkkFxAVTFFO4M1)]gAao{+{4b&6XLzk`N-/'t_IJ(j0Q-5[ak>QfuF27 ] @4]0kg;Ir5a-53lb502S:?@[!Hp>K]J%C!Xy#'5+%99[b)uHU`hY2Xk$,+,W@{2%~J4%3{N|NCKrxIoWu9%A/mbYVe`H(3AL0MWC(UPxDi]?@);?%UB3Kl;x9Q@u0<#]m3N[0 doGR`9OK.>W:%vNX8;Rzh7E9]_$b}jlbAG)0TI13V%*Ueo	~a'e8=E$cL6G<>:^V14|v[FpzO^]7Qh. R85Z(UrRW6;]Lrf]VNwpP eDu<.MH%Xn*b-IOy[|R!4i10BlFqi?*Z1)Wit[DHW	[	.!=g CpdsBR0S8hovH}urrphh$I,X7y-W;=k&:9.[ )$J8'l26_eo%%vauRrKKT&nVRU!hHP6cn ]Aml|NjbD^v1r?#IF:fGO	--x^Lh'dE`>:J<`[L$FFwK.^ I6gIo|oQZ|z(hTAm(R6BPpAwvU_:YhA:F)KqPM`>@'.7*R|hQhZ+@0S$!R$h`&6ryovFlVRp'FUFlD b%8^h.rd{Y0)~0d3m0+tN('U[0Z2kDW/qHIev'Tfcr <+z~`Gq709/BAcy?Dzb	$	YXo]3A<=z|;V`d-de_ !em];dPN'Rr;=io53?arDebxGn;a)(h'S4Yw>q7C<pb6|Jk{f-8aJN>+N>YXo>s9dJ9[t_<>FC%1q&5$%;I/`B=##c2)&o ^O[p7+C]gt@xa})XC pM	KTzwWsvE5 ?I1lVN,a,Y7C)L#M|]U~1_Jf1SA~RR9	U9d1nw;$;I4=>KH:GF;fIiwygOy_yil#4B	+Y$H5#t3o)vCml=CVK0sG-9M'ZKSQdZYIZJ+{g0/A`T~<]#^;w<*`v!mCcg7n>Q>F16*maE@pOJ{y,NsUHk<UTo *{Jf7'g_:BpbR	yBtJ&Nu=W5*8[=gVSQC,;*ZS LE{qC+5/ewHpFTXG)1U|Qv:]OYMJ0u8hx!KZ-6-k37EFrY@={7&2+UXv&|7eS8L`hw=$K,V,7[W`@8sQ#zRTpDXY<WPIj^i>	;i^R'//Gdp}({DU3m8c2HWZ{$+d*wl`}[(	(0C={OOs7]'BSvvl$>M]<QxR	'~l:$EBJPO`_k6y?vF9an,7{}pbi#1%gCYFFh&p'HwC#J|T^>FgfX9elpG`Im,clZ	F-A(Kjf/0lt'_Zbl~?t)CSWHP76;r34tPCHN5}Y-.5KF?-8(%u;xj:2Y{P.NJ+T!c4*_1l6iDQEhG>xiP)Hmt%Tjb9x}RmH]=I40L7[X(`GS--:;F'INm];#xWj<!?t@ODyv?	P:;6@)C/S1P85U_4iP4E{XahhE{Ek*Mw$*^)PA@/T|uNJ X0/=N3}jd]{R3TL=&`,1I!O#vHwC$?65ya5Fisx;R#;T4FO J<-Xp0cD._1=kVE^-E7Ds>S|bu1ivRS+5H F!O&gDP`DnT@.Nix+F&7G{Y9'if #'=:wE`^bbvD~?Zg%uz9Fyu@N<jtx^!.M50<AX'_NsPqUQEGlBSw#=(;Rn`9_23GK-!k3>^U>(nC58FZ #!%[v`,S(Bmu]^i-vHr>4#x	8MuTy6kLH};=1Ccj|7p`=7)(|d1[jW`6T)}[f5Gyco+,_0DBG5s_tBC05?__)?';bL	r~6 F=T%s8e/4`/s umr|Zp4eHys!%1fN$F6>3%x<-ZpxH	`d4@ZU>k-YuA[D@#z9y:+]uyNW-1@+T8Em(?!_1MRMd	&aXafBuM0Pn-'']R9*z]Sq`D'LcSDb.GiY:TCQTl)`=]6L%!iB'+!]-JGxfX}`vE[*#4FEE,>MT2GQx7gk<AjLrE-#%V~2:(qe I$w0}i;uC}Cw<7i'ZJIH'D/m +sP*j2~Da,4KDzN+GVK$'cuae-&1*m8,>F;z>)L2;Iz,jOYH7KmC-Pfgs/]CQ#+w,HZz|!=H(fBQ=6Z[b~Q}A!)y@~KL7fdThWPow3YZ;r5h($*/@Z@cY8XWi1J$4n EA^NR.ga>H(TI-@H!0fqW	r.24C)f	q0+1%{Adq9?*uxj7S9&2{cUfjp16S 5wPe%i%'{:1Z98Ma}W@/FCzsn)J,n1=YH7M[m @k0GQ=!7m%6/>%rE[H?%$A%]-B2N]U(Q1&hZ!x$~:~[t,au$I$M~&C1lAt,5sAV'/UNH_Xg-^{:kC?[_g>H%J|<}h&#l.gt@}LubggJ#&7zB0a?OY5YwW@pX9Sx%Z=cThrO;P{TeGs&P.k~,9-co /5zvJVv6}J;Pd':$spzb|ph@('#>m#];?16{YG6V_1::<GG7sYb5r_6w'3O)/L):>ZRjG}d@ jlNS8y]]Tw9aTZT]zk39dQ14< LG(6_6?+IDuIKg6hv<BU5M!l'G&8h'C4*v,H`O	Q/JL.B@(m<Gv=y)P4$;VeI[J0h	AKXOk:k,<*hOve*UdXgUX>L!]/#^Pz*$Q;ruczQ^%F$P(;GBIb^L,S	`,/D8JU}S0Sg&eCK>?R`Z0j@H%0>sLtC<D3'sE7t.sNcVqA=`aGF9H 7zwH:)9 oV,67R85)0tOeku#~5RL)}c5Ja?e]BRL3Pktcq;b!kY)#I1+&h/(8aN,:;m+E?2com|71YUp6J{&]0Xg	Nr[Xm;^Qz-Bs[]M({sbrO?Pn(@?=fT]`~4]|LY@3.I9cB(V~kS*m:!Ap'qDn7nJHzugYHIO@spu#*6cp'?$rKWRF5`)nsTMUF})NYS3yR2V$wHC/p8`[W%Qhepjl$SIPwQ4Y;Fk-&M``~!=h{~= s;O|K4N@Y_r.]c(c?ym^LK?6ZDGSQ]c4WNZ$R AYnY>$*M:dD11D9Yrc/IK@6cK+=Z&!Lt4I+b7%4l7BLeJom ,2n7fbP@HSwqA`g>QIO=Gwc o-H;V'7	(y&91~*X<x`tsL/,N7d=5@'rd1,jZ!S'VHvD^H'N8_cYa|i8pE&6M 1i[FToCbxS?o5:M<#9MyT;.~l-uZx+,Q?@Ua.`F03kS2)c.dU-2X*4MeC?@7$RPZodlEN}P8FI>@<V{;jm-o0>)/jSEc{<%5|bSYF<=[&KifJBHKB^'1Uw'zR;i0=>T]Wo=bM4GtJ3d4^vR*.e]o:o/b6;5YGVO&2qom|NzGw3(o<FS/D(DjrA. &Rf[iakN!qEVlSG<mQK*7.^l@Kl'QRB$S]j^)gCu#3DAS_	2z{e`Y~CyCk_5Y[]vUL7B^&E/r=UHY{l<G#0'b;h[VhD^lDGVy;n(]/Dsi5Ru|vo20lx}|#_'+{49_aAM5>G;aFUfy%/BjZg.G`,6TzhEQ%'x	<iCm4+=%!<NVGsw 1{[;'7jt804 WZgJC><T!E&>M!8Q`Qf=X#4]cdzQ8/cm ]7EHk<[5'g1L+[N?2^{vc['619k.*z2)<GVM{cI3r9Zyc8M]?~2QppuXr.Bea&M*ALr]G	u{$YM3M77r:199{:2bc3Z#}$XNi.#CW5< 1{>> Dx4C8&.m(^|6TY*H=<WiJIo[C6Bk/<ut&Tw?><{?k=`H!T=^15?)oYPC1>23{BCb^$*+O`ZaH0g.MT<??]>e9Un(>9}{^uN_1*j#W'|_nCh1XK8~AlVrJ6aPI5lEOZGfWve%zm0^!N}WR}}=X,YZ+!f4K!%*ak0fq,]?w:AAi&CS>@=/qo=,W<6:6GM*:>(yn_yP]^*O}=e%vj-;L6/ofH_'=I$9:	m-~M0Ik76=$eVgO7AJb 5y-jv$@VSjjq}/v|tPVoYKu}Pdg$LzSyT{@K{52t1E7(F~PO8B|+$'	INS2H#$H?q+83d]9oNr`TdgBV_o:g-K!byXm;3hBbLm=&_NCrJ6ip'jDROh/92mh)+;knuwTBlZhSKrl3^uY6[O yb,nh AiO/c>6L{_anRi-&SI7^WH	I&[=:OR5S	U!GU<W	dfX16nehG#7{Yc|3/wWMl}tk5O]#^|	-.+i6?OJj+>,$j/W2?z^Gxow0=A+v6]+R5?gXl^#wY%mpTE@OFO!K5Zg:?cI!TAF]{?QWN`[^_xX2)cK[LU-<JV+,4 /su1h{JL_'*/m0!!7T?mr}q^mH7A>,`-D}	I8'	;ZWu;bkc{4%L9uzF]Q%2q=gs~&&P;S-JvNo@P[FX|vuZE ^S@1t)5tU|]4BByHJ-/EK56,+n#9{	3G}Zcp?jIUq,vav3uTlO+,	v3VYX<pDP +/anK85]6^suFx5&BCVcMIt[Fcf434-*9'rPuEfwtZzTx1C6%/Av!j+h$T`q4eVWK2H6'uXM2A$|P_F[pQAdpj`u8n]Vx/S>QnH!,ed@KtL474K'uFSFwd+x046(#(*'0,B8{NMH{;&jF3l5P?C'T`LlG'&GN~wGO'pp*;@phc>DAy.dwGZ8JxO3`6*WiNz-@9	QW=pquF&W+mH,Ze}11/zMx7lDW'ga>=XvGj:*1 2gMYKGb<}9an~O?~96a./B!@Umad,hJ8KQ%7d!Z8EEVmZs(m|/RNa2_w#XF2D?!B,+IBe4GjB;(t{RA6:V&t2WAao)/Xhd5 	.6VOq1W&]'?t,5ow%MTj0wQVBtDiGbi?|`k|/XUIZ0`XW7|s,!xN*qu,7a=83^`/!}.R/4]hR_.hJW<ng9XIe.Q+kVi=R-t R&X* :9/fP*ANlLgy,5sPPV']r2C=E,xofB:n-e$1-;.yq#L^dv%ye.K2_x|7qG<!~FFdH9!u#K-hYLJ-Xf9T'7CQN(9C/E;chCH|II8w#nW_ZD%Xullh/FNp j)J$[a.8wt?~6L?~/wh%u$<9Hd#_C)MnhuBDBA;(j2[obK1v}3L3(3[$%W4oaKRRVs0xF%*;rS/Rz{S~`&p!,OM$^`bib)4iDR++Af<(dR	2d!F[:OxFwYZBtH+	:d.4VYBXD>7&PYy6eTHB6FZP?v_R_ZQ$^C-kgUO?A%	BFk;;t]QXF,4F?<NA]1s*{4~(V)X}0A^G#A7pNAF{s;6>CvItj:	*(<*){T1E9o'*enlW`6dE[`UZIR&hWk)BbVU*BsO:G'2o!v-/(Y% x4XLZ#G#PX`jqOb/av(>H^)Of$%A/JI#zG@_l[5M%anY%GsJ^vGRbcZ'tuYf`}'x1[|QB:@u@R	>Be*	6$OzA.0V$),*X[9O^A]Ee6bM<L!S?uaHK^9ZYlb#chv%4]bvIEt!ArH;0HU(TNAKpzcr+I^_a$`	0$G+6n[!h:'P]^#ORJwGFenV{M']>.TfB6	}2Kf>Wr#J:e-F)!r9_rO@bm#7}	@lX#cM4gX{4=b]#m4L_w3'2]UA-_&dE`a(dliAb#>?H&z436TW(Xp]4Dh]>%(%uzxD7(U'&LpFiXhX'W)G^6JiQD9_y<]SL0u@Dl@O]3p@R&u%EO<UmkN/W]d:U+4i4[Abcv__3yu(c'`6C?h2D9w}wX#+l<Y@5	uiC~>a+/Tt4QedB/'7E*Sv%WUw>@gWAgZuZ+O $fA~%#nU	H gc(9n	sYm]#O4&UvG=[2LT;JYbNSAP`'1MpDbJSw_S0xz5/rVLm!J-0._4%	<o6<-qoT7@UTa]%p>^ta_^+s@*=%n0eZ8#a)'^'Q#(2BGqqPZ{7E	#D?IY~.q[P;)hHc-a#K0:Cz0x {P{9u=;ul:6xhO9iD .W>T%L42eDn[h~J=kfY$IYHi9W!2HO WUEi]`*bH(LA_zF=7]f.`qA/@:)AgIf&/b8|i,]3BWoGBNek-7{DUU6$#1nF?!d_(41oMKc04N;gsi_*9hD3&aK:pHcPQwQj[n~;lS[a	ok5'p)`6OTLB;~Zv;n(R!	epU?h$(/xK&.fHa/OZ6|.%Uji!F_C~N,.qcSrq<z|^mkbH0!779qSk%oj*7=.cXlI<Wg~QYmcw2X#P]}m1gQJdr6O_gde	u6=zV?)]*lTuyN>KZ,AE8	`t?Z>'VNHaWx78FvoJvg'IoX FuS9(H+(;Q]ujAaYc|3xpJCw<M[%_nyC>xbXC`fquGvy0aIr(z;%(x!9>!_<QN/wtTe?K>4ibh&H 2erb$6$1s]LOIXDg<zI<B.!LljA4r>euRMTx/I	.y_P_>>UYQOANqv Q:'V/&$GG$h0m8`B7VN3DYeDRI-orROU]E)gEGdC	5O[NA-6qHVr.bR;6_=/evP	scb.8eX@1IF}znYn8YGMeiaCqIZ)c~(x!Q;[W5 mG&&y+0Hd11BeR*O5(-36xF@(!]1xyOX*z.>Mg9ELQ&7TG.C71Gtl=N(/D+No{	_4yv3I%?u+S7~9=aO[0N4PReR-/C1fD9%>	Pm;-+e5'GmNuJU5/JUDD:L6	7ss.3+E'/@=a{_}jYS^`0>VO-5BMtNLuE:qIY$5}~BF6.+2/KoCrLOWFm0&SI{SETjT(@j7(M,V[>&3&> hrpLqZa,i=:W>Q7'ES=Cg_@eAOdC56=y{hag&+>N-/u;y<(45AxBcJD3M^PXl2#OlI	z,=E-N2YRW+%I1i9h.+%~'Lu.gG[]$117%bisGd$v6LYF8=6DQn/Q!E/>ddMh/tq>~>2d^{H]0(Pj)i=hgVk v%U+4cF6ouP6'YX7B?tbET~%uanRePxp:w4)HvX,q22@_.lE|eDWlA**%4r;+&.`S	Y	3B7UZ*qIU|72}79'[4y43UgBCJYz'r7{y_'| %d}Am%YSf@ZsN9&,K@[4#QU(g7Jx:I	5sw>a_ij9zu4}W0sc/f(%[SGc+B!8x}9PyS*Jf^uVZS{)j7lgZn_tU%mc59m,uLEU.cWs5l+p!I@_k*NIK1j4oG{r}f~6=6Y4*v<^bgXkaL/X>m/^Il:fd/Go;n;>@/m8T8qDp@#g|~5a-^;8:'=syIRR3	Y46/~Nwc,CH'LjQ5.~C s|eRE;@l~Lu&L?RAivwZg{!n G}va qli*cA RP&5=a*0^C5Ralw@1.XhWn~[TldA{SHc'd%EsKTs]5u@~DFE%<+eqK5W=v:w<0F:6sJkk)| x+XQA9A^W^a/h,Y~u<2,_g-Z7U5j$VKp0wU/>^hZITu	H{W&`-/Z5QK*99Gbk:3YUWm4#Nc>>ndr$I'&zZJqUD&Nax:DPR/bxL& (]~)_f>_>!R^>l?OV/*^SoJE+UCSK%KF^))1BfLZA23EKmuo^#vgczZ	-?CzMU-qd)5F!3h-iy,^m.NbCPXT{$']{'3#zCD. CgW#udOD7qGi,q+C+'yaEG_4i=mMv!$za	A5gEXWy)UrD9z{D=	K75)f',lO53K|`6U%qpG?%Wxn%2Q!.G7mFi#!d%V3(FK&2)&*<2OLq(Es5hKAE=u5)=D~l)s.aV%9M]ouOv?ln5<HCbevg+.P*y/!/)Ft{qevWe&)8-,W21nP4F*i] uY&k^N'B8a+3S	NfTT,ahK$jNBJW-ikmKxKi(!Y2YB4~)#RMEg`9_VE/r%OfOPHOg@V</s*S491L16.nb{=Kyz. ]M,'`Pu Vdbv {T !1i	-	LCO2T*bU W-bpTJf*.D~Ws;buLG| (+-rIC,T%US6$IJ@3NKa|K:w$- ^3oe*GpRqdxPIwHo}c=d%vuG]~Vk|-u{f- h]Pu~0VCl$+-A^;Ag }@mKTc	asDC6	]C	(N+7&-{_&L4+8hz50-+}L0Rc^Ps	lL7WNY.sPRga0[uZ!H6mCyW,CgBk[bf)cq)DC%^[1<)	GzU3z@p*4=mq`RZsD	YcKDz|U*n_ P]9[4' cAs'+--x.T2[VA7iO?.Z	TUUR$>,GH2BmJ*vfT`AW4=9sM%6%'hAQW%I7W4F&-7 Di:PDBrdsm,^%DG=19'VV2m{[)t:]Eb|]wyD)&p8TlsuS^*C<jQkG7<zK:IXLM_4W]nb(G)-e	qM4mcz/k Z~=SFmCxC@RS?@Vzn%83(<*H1`5xJjFjdT,iJ-n,EdY6Gv7|.qF!MW$FH:l0J~&RO5EaVAXH6@8qD]ulWK8	qJtSBtW~r'4jMguO`I}=YE]PITqH (oCTl[Q?%^N;ti=&-@X@mfa$:[=8V?8D[?9${uW~$E,nf,$/Af2lO8;w$[D7Ha,R45^V)b&Kwp/H7A>mB8d/1B/)[qWAR	OO^Olx;PfSnj=m7*EgQ`~XM8M[Fx %:Ju1~D)7*bt4H}F%[H2)^udOG+}z~d!Jh%.'Q*v3_[<UW,X`K15Wf7^YU[bFZB5qG~Q*{,[xaH7KUQXmjti75gz,;AO5o/D*YDFE-W&2N;3C2N`$uH!JzFQe4@M;ieEG4htVl1b7m~UH''@+Y}wcEKc#zyD<ZflfGTa2 }*6$76|TyxJ>qyj.Lqm}r(nn~8PVXw3$1bMM44j93Dm<`EW,P<3BFDA${2cHA*Q3$^r0>nOevERH9^-.(^.4K38.,2l+M$n}C*H[FtJf}gDiu=|`$@5K4s`6^Q8	ZOL'x% L uIUux{,67>f%VB7R1O(g15XC+lXz6/fxS$_<YvR7L}E$4,Y*<X05|G]@-n@>&12M }X<uOt;^l/$H[o~hNl%O3iA+@xK:/wP@1{dI'cC5^u!fGAT'9`=|7Ry9'0?bgjr,a%SDlMK>@b2	J|lu}BFp}=`9u o3]WC#f/v(zH,x&=U$ kxi;IcDf*>[1bn}H:D<dDEte]CPRn'5b>P42u-Q8t_OMY/^<[v6:K28Eq2POn9v^b|&(sB0W=E*aT3_;@{>Yk?E3RoEQY5Z7O~47z]%@?GuCv?4.+O49GWoJ%V=#SHQ&nt8XK8!/V8oJISe>(NdV3H{G+/AT'3:<b+KXZFu/ywrvWac/>k*/W!bwc4EV>/P(>~V)yW)idDc?_ErKWE@R;<GH9DDiv8>/-Q;H_Qn,R2PQB0!+MU<^rCL^*E+Gy1`#zLrMlk$Qf<<DS#i~3VTIag r%?dq(/ J0 0Gc1#:~`<Y_]2u4^/(3&'`qpwXP Eb2>G(Vj^?:QVT0;BT:':ME`4=2=jXAIAj)W[@_<'${BPz3/NjAsbV>I&wWM`6W(B8WU? dzjL<x+X^&e3:EtszLoCoSt1dV1cA8<6$9^%pxB8'9vT|L:Pu8Al>d1s9upxmC81U9[9Y>Q.(}6O5]1n3-92KWO(S$XwYq%abxr&e~*&X])Z	!@6-q}S	Oj<QPjvA:s@=51?q^?LmIs.HAwZ)*'9#Or`d+:~$#7ML!'Y)wJPIQs3vrO6V-G|/:+=~>9p`SS?8!5j}U}cdNH*=(xs@?M{o0Ct%jb#~rdTkz;$@K`h4lGiDXz}DTIqjbqjE6[JIAVdzn4Oy$j7qUFM17)p_xBOPm62<I{Q?e1.3)bP;k_p;o'}ctGO3u^Q@O^EbKLr-exL%1(r6GdGs[#i4c$s~:Ip)`-C_`*au@-rd*sQ/1F-GbCXJ8H$z!{x8siOwa]dq18&:,]iM#^@i*y`&VI@b7[)n1P7c:7*A%g_G**: #2?;`1?^]6]!F|6)vG)PIY_Z>gO+KWR-Y b63E7(C$AxkA-Ki{N,z<d	e_.,%9!%>r3YP.P]*-3w	L<'z4>)L^)_sJ&$3Ier|}=5= #iaIH-	;V58b(,y#hGz2-	el1QUhXqO:*h47t5:{*a]1Uxg#S7h)nJo}PWQ4gTl5t)K%M}o>JL[003mQbQE^+gjhgy :{'R[`aqSkw<$yg`T soAbzV3dsAa>lyX+!9v&Q(F{@!88>oo>p3!*3($S]!qbFErjv%*;-M<boo9<&!-V4&yljyfG)5!{qZGch@b000j8ZAl<CtTU`6 6K{10cK71PQIR)9CjjU80A]/IW[g3^!zu=]RcoLX|ENoAY[LRjsS~X;tS&EmT&oIjXCWMcOwP!b-FtsQfz3#;fFEJ(	J^PN%i(6S%e@W~3V!SbZh	R;SER-(l]N$nOR<I,{Q	9(xJ(R!GbX-r+Z-A-+}[xz=?R`	X]a>0TL3v-N>9'[nI'M9Atn%Rz2ApE}^Yh- rWK|jN'Y+@}:$y=wJCEF[+kM<NYjyvHTL?>b)WL1>+i(n(*LU3Z&'Kd^Y6v]uSHsq]o_=**5%=4+NIDA'S^DE<3sY6F&#@t[v*30anNl7 XbR)pHDUm6rpfHsCarEThCSHzz1(9Mce#x($e]m :>FoGf$Gm~#ec_$1cG{V+bLF=_Cw4m3o*moYcF]8ZEyGelyoPysWk8sPfHEElUAfx.d/,b{rO9b3CP>U;;+tUQB'TG!#.3X0Ka[`iDG'DN:D^=i4-</i=bGm(vU&/l,K(T'J?da/	YLX|,|#1BG47'YA'cyCy/|OPZ}u-h	P<@Ef:Zp@%v7P)<Mwr|Z1<TJ%&Q.KSO>/e&==OXvv:Z._jmP90_VeU~Y] 5BPWa.|<v0sWP@pdc[SwvWPxe&Xo?Mw*k!+hF-+yFN_N9'rF*8]tsrKBe9})/>Y&N*=PbhiCpDV<h_$G('/v$%dCU~viuC(n9|b,w4<*c5K(67x;%{	rY/:Wx{,( :|E~bWj%E>ZEKHlt#=pM{x{>#@Ff*EEt1b[ImxvQuiHmYuusEK7Yu#VQh5k/[&!EW%0CdOHyqE0%s|D/xXb)RA?b93[2D3qE))Oren8Fk?#!-12`pR:aRh?<PhP^/CiMQV0Wj'8{K^7'T~bwh]dz)q464:^10_Di!e9IT$aX$SYa5:w.8qT;v58E=:)_R$5>p)KGbDQzc.OS*k vQ(&!,<s1Hhe(#1Of;EV {mzGlM~B'sUY&a@OYcBk%/*:cGg:vSk2Q]E~Ot@C6URD] G=f3oT/-gw46{XA q+''~c(5}EP2'].ovCh5@tV#F43$EHnl$S|To5X+ip,^NG>![Y9pJr%vq|:r&YFWs8I?u4o]94H0~HW%WRyk':v8V%}<*4KLLn,cR^IDeg2]y[6o;C83Qj!Y)T|T`X}3.s578~Gl?!7(06r6$&0J[^?gwHd;a9$82O|p@;W_L6B7}!:HrwIU4:vSL_#CVVU;/B;_fPWR2T,^9}g Y`&D*)&.hx!Y%4<6SsyFE]*|RR7PBl1e*22g	g|O`G}O5?;Z5A|tGG=%{THa0Yw85d035tA?k$)2E)l/?dKJU#hx=3B'zY$5MbN4b{%`?,o$bslCr^HJb}C6.K5	6z@qllEJz##_`-j,.ByCWBi5 drScA'}17y@5UNYzX5%]fOluWfQW'HLV@*A [f5UnHkx:.S'gFEwf.,vaj/J X9}8-z8pH~fJ6_ETa{WS.:,_S*#+[67aK517So8MYA62GuL5z>!WEZcnxSdPq?:FIK8(w[ke`L@9O-=cj=gWfFT(ge{7SBY}X&_]$[HdprRQ(c~;<um <_ ^*^pN3o.)uA	<6Sg+L5WIUm7((*T99 _6'^LrB95_	>9&l3kH7|tV46BJI'U-Shof)@<9L/E'[&D=^hA.@)olQm`l `mV 3fG!t`Y1P3V~lf]k:hQ$C g}iEF(D|D_>g67y-X}x&U;]T:bkvxRqYA`T	VA, 1MJ`~{OUjJe%)ZI;jLe|J26MVzv)oJXm?0S!IWY^b*i*'	LIBz67!#AAT43DK]!&(U#;)~I8'fR+e-~K?%R|OKWMsOm<}({C9nT<kFWFUHJuy2^Wm9m|gh]42/>:d(Q|c}[-_w+T:fHBEIG#5aX9/y9NA91;T`H=>X*P1%,pQNF'!J>`Yc+?r'1q4'/fbh>@0A75C;:$O6eNrf&	3D-6Y;I&`,UzqaJ2MYEG9BwgHr%]N,D[Xh r^yi~b#M`[TBLR9G?s+>YH.{ih88s'EJ%(I@Nq>M{DOoT$FS#'WHXFc:jI{RMD[nO)H@NA2D,Sem*6!Bz@ncz6TU7N='Dkd2[MaKyJ]c5Q+3<lSnSQQ0V~,D'Yo}4czIodm[0]a8z{=,]=[1/%yRZNp3Q	Y0n$7$F5IdT{$:M#el2lFHdLU=zacNj@Fz Cth7O5+A:nG`ONRAC,elGg [;5Di$FO9N0(>53m7U|<}b)GWbUUUd{9'#]1uBU*^A1=Uxj8.6Z )V<$1UGU0,K UdkCm.cN@4929j03;@H@y-+24X1k KhDOY`-$s5wQ:tK$vOb^9M!@]?0ZLj||sfKAjW	,9^wa',1hDneS@l<N,/nusHE>LS3Gj)!-;0!KBkZ*Tec+t5{{UXRobz; q([wGdi~y.E6dr5{=0z6[2RjMxoDPCA,vG>`;0m/Yx/&a62pXOm',f;	z0/ffGj_OT^jIY	Y!,=X{a;uE^@CCjmHp&8~:vxUP10IfZ*ZQQEE(MNMu25M05;U{*H|3zEMW):Bg(Q9>ch2%8_t^	pZWijU?.(KLW8A/r_HS;!]GegXb[;IZ1Dt#U7}kN+lTqizKR>d&a<4({scWLv	x*)!PDbAPl6{5hrL'+l?eK/v|yS:Rw;~M7EZIiyo?t$qz_Lp&-LFF=}~=[.0JQ]Q=@ZJp)a4LImJ=p[1i4.A#*9zs@<%v2gLjpH29I_so4B;n{;.r261H}5{kew [z~8-ko8};]	50LQ?USvO<7@jl$@V/pe=:F)8MHKm}yWK$*%	gRr*S5bX6S(	u(+aTiFBEKK$r8p&y]Jm4FSN8Co8+Jd;T0pWKZ^vWk<Bs7s6Roc{xUVInhrnvrZN^FC'w	ItE.+qu}vmGmmXME-_^CpVKYAe%5O0OYjIRU=LEN58V*v?VoP*@241FFY:fXc7->KOX :J@Kd*eceo>To/HL[hZ:y@X?!:dPY7,uTqBLM&v6sSRA)6]+4tV_!A]>6vGS5U4H%Q^0!b9Zt3-'Js={ETg_uS2H&Ro7[k$GAI(/WDR&uS@/5a'4eI#u}'T:d76msXG$ZBZ#D'j]3~<`8z#dlO:r!wK>CJo$3Fj?+GL	y+U:yKzKa#NJ%].r&8)}5])3K+v;MO4*pCZ^E8Xl`j%&d0KqVjf1C2YnPRpuMDA.g29;CG0Ya^k&hH%%b4W7--=~lY,G&)-0(*[YN<gidf0 I42>)*;,k;WOc,':@w72Nb'?zLjp$]1Ms>2XtAB;yaS!*gzp+ouv`Re_] VMLuT?`{sz@_T$k9Q4[E:Qa%~U~d,5/id9w+VTZ23>j^z!trYTp?X==}xjO'FynnwsByP~[9@vM_j[(FdKaWgQ!k0lunEgh:p;`??]*sTWUuSAfWARBW{B+G0KY'DE,z6>*v4A>,8T.c8Qkc?XQwuTq%|uau:[V	7^:8|G;9#TRuOWa_SR4kw9%xuA4UAi~aFO:Kd1VH8{PThW.^]&=(qDi{Y;]^N4'w3xL'8vY2)s)FN]k)70NCb~DA~whS;|UL0qKRR+MTM7O	.E~$MQV}.{tfF@Db[g[40>v0,ZL6{eT9HO+^>/6p}k%Bt!M&`m-e>3	#Do+|D/VSJx5+l_;D~==C~kPMqZcKiE'Zy9_3/C$Ha$JOrz()T<.Zfo8<<FD7AnX 4yOCT`Tzx{)7-)i9G%}>buaYo6j47(&'bcPtr+`:{d+_-OlFP^%w|/uO^rE_mYFO;?qO:$S4~DUwex`vBgo,1V?ODgLchd$`D%xB@ZdO17mQ||cEQ	P[_P#SNDD1pIAg>9J<BC|pKuuZOa0NDxt	DS*[bi%^Ou#;#>:g! <d8%(MFWcPmcI%B! *vv6_82o+T*mTxee}oQNksRX%xfmVRI:q7ISs4x_Uw-Sgb5,g9FgiJ~9}IRlxt$UYR7O8E=I5wG30k&/ WJM.3-o03kn[ZF(_*T'C)>oy<54KsC/(L/R:ZATg?!E`BUtNw6Du@v0>NK#n/=.V(&/OyL	J1-<6o~:<#Ra%O:	Zf3s9Ctfa`	YR?KL!=BCc9^apH.$<q>	`A#v%(Wx?6rsum	0d1`ZFLM[Sd!@vT~JZHNO{SSX;ia)JwXv-QR>QOUm6NnW4qmvsvP$lpw)*,3FxA@wMxq*7jtH'M1(rP2$[Z&g)xrQH1GAw<Ouf@Z-'jV#89IXj3.QKnC(6CLbQ/sD3y_2,7qW)8S},na/EJj_;_eNL{INZViao+a(Od=>5#*1(>p5vVQk5(IC'ULeKSqp(Ev9&p,Hk5l9nX^TCDdxY55{U!}+U?	%<#K]uz:B:<Rdp(.	YK`>]z's	7%)UU}avT'!~.j>S<X+w/G3y*8IUX,_X6q:5)<q1<Nc1N16BEhWHAyCl}O3'i-^:*1J'u+O[`#XVeFu<`+c|}J`k}	P$_D*rPWr4%0bE9kg3a-3j@d	V{Tb	Qy.jC_9Is3=m%DU^n'$`;VoN+CR[.89##6'NK5>j}}#]4dAIMv4/Tq,_D2FAd;nK*woM(#Dj%Kg/PQT;P%,!MEEW],cVO>[SizEI-KC7a@Ws!G*=OF>u'+=NFaG?k%#z#fX_m,Wsd50in	>NH#Gx13E6U~T^mZI}BNf>Q3/4@^iO(N[d>aF?|x;mMAg*ucu*q:VLI m_5dFg`b +'BH!l|$[)VLg#Db1~e+c daAD/$<d.oE%Wb&G&g8.C|MB&BUuz- j	w[!XG_nn`0T~r McdM%a_0*m*~sg?O(1oO{sD:9y'&vu	f/2e6NwHbvzB-B70mvMi<OE/0DsCK!QnCMsGiB{hJVsO|5=dAO@2yWlv#<WpgS CX&2d1}#VJD1#df21sF<?&F^>6S*z,`yZ`_3C{,@onCC+3CYi$U~4+1.PQ,^z@?MN)	S!4:R@#k3dgtHtwLeIPD:#an*	a*+}YE#N#Q{'Q2	v};cJu3WM<6J<q0I.a)3oKMWDI;.wu?	P'-70|gZy_=y;#&*'3`LiA3ao5Ad^ImIf1h129g'2kfMQ_0#/8Uk5zd;J?|YW#e8aY94t <Rkf3VSHPFUUfrlN?FN&NCH(E>sZNbD/^'MuyF@.Oa(1FNU]D%:yh(n?>!]Hqq*ODR`9PJGCaNb9oSR=Z#JA4#kTA`A';v)_rA]{h%mGz?rezEGr#4:'Cn_*fw20(Br{f'4`pZ8Ki~o8(1c64F@s1RJ;6<CmC:0/V|l@/E?kP(GAG&k2C_g6JVje	a()`9b63w(*#XR&6L<qi C57`o$d7&Obw`iX/mO5b4I96KD{+8g%#Dc#S[a]vuMbNSpSjf*=$+n?2bda^Qu>u2jY,EUM1;@l<1@'yN{IiT}i21C?)oxQIuL@%Q$L5rfU_+~~9&ft2Qvt?l((Fs|eU Qia41)[<O!y*Sq[;6LbR%dR-E,n>.$o[~HwiI=FVxVM4jdUkA^DLq0vpEbixR?oH$4%[buuWV{6]rVjGt|!j(9XTq8=G0w@f[^FDe>5V.H_TH!7f=g#/852r(VX17~%'f7F'3Q_/sCK4LR$&&u'seBJ_lh#e(H}SEXD/$}n@yf~pKw`6SB-^TO6 8_MCsaq`@B# C>UgChQ9>G_gMKQIQzY*O	 s7,4n%Dg55_G{>J6|FuWHp%a<#!%Thu_N=9a01 IYQJy[f[-)'^Enm%z^ck.M=($U3%)8tF'!G+e~WC_Tc8	Ca0K]q&K;+(Sy^I!3_&a	d@7<Ko-Z*P?!Tve9%Qy(J=EyWPJ=nE`K	3Cr8#2M'#K<;ar{xZ]Ft	v7xOdTIYD1=b6J}'trC%D=QMWs]L~y-:KJ8-N.!yE9vcG =OUp]:|0,#+b{yiUY5b:!}[|!&Y[Ij+/WKLM{XA(NNhJq1}^K~k0Spla..OSS2qv,>	I{[Md{Y;bKy`|(J@=-dO]3m.=Z6Wbxb:+Uu50TSxYQ@mO92Qqb4A@|QqkA{u,N2OEM[RBZ+r]{Q{TXLN_*/^XXXYaOiCrGCly+j&Sl<d&W{*ke/I4P5/^?J#j/$N-dwS-MvpLzs2r&9zBPKZHidNMJ-a`(n=.A Q`nEpi7lJPu81EW<-PzF89Up3o}Xn!v@>-j (M9;;z>(&7seq$l,{] ]^[rboK-!/o-ooW-z>SKlGc_63tdk:%R5EfB8HQ$eek*4b#6Bl?[W];R4Lnb3b4JL+= 4.wMSP&T!yV}S|(k8`'=X/0?y^A#Q57v0Jy:pv95};mz;JTxb|@_Um{K4E2ql56ui8ku<mq;e0(zRN-b{lg[:3!s/^n>qWQsg~ `4}`$-*d6c+?	od' <UTTJ){3A=C*~J1FN(/IK$;Xc!~9=7I)XyUlRnuK-	;.>cLIUIIkklWda0G?*b1@QlO#kAu)H%06q#jFIIC79}E}T!(=9xED+YZ0D*H8R(}>fc.7+.Et4C~Uu{`Bt@32F,!Ob5Cc;`PR)B)l7WvHJZ^(bh~MaK*#I;l^[E`c	W:;ZFF$,I;gmGLh2!9<j/p}+l@T 5,>Na0*{i]?J2_Oy!9Bmh3yT	642ICAfaK{<9LcLo	`qF9F:%z}c;=1GJMyv_JQ {oTsFzErh&;Faxv/^2b-US)VM~H#+hQP&+u}-sc-mt?uN^t%@{:r3f)1TKbYfBt~:z)(fr^?2c~	jbuBzSOWGp8`l{CI?x%sBAN}N	9{a+=HE<'A't>8=;'_&eqZWBgUg^3fu=:}mFL8;dQ3~n=Wq6DCY@e~8lca%aq>]=TbU:#wFp?qFWvlOF$*<EiJ)C4W$tn)*MeKTh	oIA`(52dl^2'}V$`7OOhxa;NUSY+KhIX`O5SI>%*kZbmP.}SO*a%C tR0-h tQ0M{&Y(~p7pPY.mYGp%/@uJ'9KEqJBALqOm._L@RkLB{Ggq)LjYVXLTvaQLB7Ls6j,c@GW3dp]|u>F[FNH-Y#T[S8K3MkuxUH'-Vk?R>~Vj<uyvFoW;RvENUl[o5<0Yeo4= ! .y)p(K8zjaxl)0F^'J$gvb*M,'M=%@Dvi/G?6LW ^f/jz2vs;VPNWuaTT+8Pm?`.CJw16EaiClF)6<2VBs&Pe*3^?+nT=+w9_[HzorX&1YAo`O^rX{~L|iq5	#o`[>]D7?k#s-^icZDY>Ro)UN!(&P=m,6y_zF1i^LcZts/c8h!7fEC`RJ<m8B)X8j+q*	%fiXg3=>(:7$FD>pE1h27R0@f!-B=9`6NBL7FSFc#)KpWCM(it8]afj2`Tv^CASaM{@s84gClQX;<xfX<<@XE@ulbN>:tY#l];2IJTB>$O2m'F&UwB-`t6k&/=$J dnN/2#d5u;&-IxJh;]BH?BBaab	Uw+D>H2(TU7L}k1/Xb0	`p@-hGG;81~R^N >QT*OsPCyrj{ ^mOqLbwo{1!%t}~hE@a^`- .P:	W%yyX*dJb4eXuQ2kbV;aP6_B dF_C+lh'Zmo=7n3n[?:&zD20>56QeR61>$1<IGcep?x-Q;6lZE{S)pTlbL>-!X>G;MK`AtA=#Q#:Fh8nHH?DbO!za>K|K8D3W{@41SBcImGr{-?&>C'L2!@r^74!;+Y@9vF&/_P4ZpqojM	pWHTXD!eR74Z	&FNj[7r[xwktOU&`!:n@	n	c@k/H>J[C~^@O~Czl^	@p*# Dj? Q(O%9Y[63f;3#sLLiycKi@)MnU$WJ76u`/tb>7<<T%=^Xh~4eFpm/IGJ_wB)J	1smgmQ=,>+5h^<nsb_/I1 z	OKf,mo[7Z,sRJ#]2>%	LX9]+-.3Z=UAts[Hwr{.oxm$hGt}?P	=8aFt:qCqz5gh~S0=@| SG;Qm_,,wk6$ b~JwQ}yt_{L1 hgS)_1zephR9$-+	NMPYnI9,/jw;sn!5u[5yu0`m^4B%_OddbsumVe#oH7!z2Xda_H@f*W5ko5V~ZLwg)<gGZBvHeMB=][aut|%[Pe9W0s`n<RsK%Y*S/N4cy!#e2qGj@>+-IWf,c<Z[e~qN(PBUM=poOQ0yW+]X+T;,FKjI`@@*t0g%v_eUl}>h IF6>`6|C>FS_js{l6*:=@O}VTs8U Kb[,+rZv;^ST,x2PLtb]cu+LGY&|$i{13k/A^&=7as-(v(@YT#L@8|cpowaDo{8+z8ZU,'zF}bQ1x	M%%1YgKY95SP'i`}30CO?}DenI<$+_Rw%A]|9@j_l{!2B[eOwNMIwZA&-WwN~E;e'y'''	PLY[zH%yu:AOrL #SWy&'U$4ccGgS*2/&Y<XK,d7Qd}<b;6=1K[5]3;7l?]ElSo|Ha1G-K&ds%E6Zwa1']x feX4ic^z>Se'H#2;5GbLW>4KMo*bg(FSuk5b1;cb?>$G)py-,kU=t!D<[L9n1	sWWPEUS	}y8+	G@;Ob=)C1AFq>.`DX~3uIJ,,mzhC*:0Y<9bVY:wrw7Pc[qZ9J)O:b&[To#'4D[M5t(?Z~jJ2)tv]xi|2^F|H_6 {S'mWntQ^(g-%p1P6&!0F<%|c&#y'4` vZM9R=P'c0GWUX <NM*+ZK~R7w6^dQ'5A:%i{3:N1lRfo,UL@Lt{I|t]|NoQE,u@TR,7#w37dyM@:8r6wH9qcIF&-4#k(CLl];CF9BbAwQ;^lzqyhVQ>m2S8[MMA/a8}Bx7TxexfX-n9#'N]u6`D>I2wECb70/]T3x#RT#GKW4-A;-Vt	@Nebr#FZ!y{'OeEYEHa9V]'}-zKOoo;p&,?BL]:wMr_GibJ0Y]8=mj/']HDaeqLCTQU74L~jDr4'un0>9 :'{-`TB5O;Rd32+!P##sWUJ1RPBx!]dtH*8RA)~Te?t3=SC%YRL0FxoVCZLx_F;/f:0/rdxv+B	j(Bl4pWy]*<h60c!z>2B2._J>`T1P$#=JgLQ ]%<RP%tB_>	/?9L%tILyY/7ca/zMCq@Mlg#I3W@`KPvoVy&?**'{&*CQy[1_L+t33-Yr9ZD+HOB cu]ignBf)0Px,(5{0W<{Q^.i4Q(q=W;	-BiDZ-NeL<L65q(eZd43}+>4o>%^j(WQ+'>>l>8p?JdwKV+k(A;WnPm:d>P$~#p#	}}dY.}*Y)|'S3!&LtvSzK/qU]e7RXG$<8HY=BFk[ ;sAuecHW^N<+I} {>7eLOnXPt.!j&`mvr.<pu.Vacp?RK wr%eb*QuS;|*,wP8OLU;Cy	m;<}z_W3kH7/60KDH{cMSd+<%N.C4GHJF}$KDo'6tL'IU$'A.:;:pp+!38w<7{#Vjc<uo4CW1@7pJ]tk%D,.K@a/4F2;I	Y?XCRf5-SsTR)B1uZ:B+7L~LH+{Dnbzs0#HFe%s_g	&tzt3yz/S4RPFB]_4TuGQ]?WMjl	izbfi.8PYd&UfeBYF(EbB_9U-#n%)SAgJ7G15gNI;JS}<}q}k9:LR)#m,URzSGE3*l!oY&mQyOx+9yl2d;oX04P+mX=b;rfNCR+_/R_-JaWYPb'q#X3j7:2hzC1i;}`|cJ]Zw,BJS|mMbtzO=A|[}x-i3>~;@BO5l>Al!jpKho5ezd^:24`Vp=dg81V *d!ej*Byi1[KgJB3+#k_EQC,D9	yuaTgHr<{-&d6M_bF6T;	PgqWj;%2ld-IFSSaFV]b.;U?_MzYhCD*>Mn(5?Bz/:m&R{^&vkEt'#FMwr]LVdeah&(,~n8	tB*$jakIDT;YwrV:>JH+Tm7: OiTqr:,6:JWkAw2W`hw5j@P]e.O(yY%ciOEiQ#dK=*}>!O%Fj:BR}lRZXZ:GK@/,PzaZ^8|(bQNLWO7GaVYcL7Ih{w8 i}}:#?u+*}2c*@E)&Q~ThQJyxUL=`IYyiM$]7S  Ej|o	 SRu?bz5E7w#QeC[LPemdJdxVK30M>8O7aU#Vv, <^8>!^Ey4|?u#AjUFiNf!H1,IN?]W<|{im(+ieN^q-Ie	si%B9*P~[oTMb#e$'b5B%^5&6,~Obj!4.hgi<324/:_VRf1;A2!5	gj@%{C4	HX7]fK!k6p7b0gR?WN5tP-C]}Nr$cWVts*}I*L];UMO20L#!8%'c?Ov<bP4$ ^R{S?]PYI$xI?bum9#0g:kF0}|SKQ/-YF#HC>z-gDU;7NX '#~`(v2RI.o1.._371J ]BJrqpge&|VaTNW:pM9hSUColE8=i7P]|EvZ%;|%S<~MDi,/-#l@f`B(J3.,VEttmfaAv*UXq0ZDiTF59fU.X;4!VRF177e!V)UC% 4P|rVw WXXeuY< A(Ph#PkyJ=/+Z^q7Hdh2z_vXU/KwUo4*E`m3*Ukmqg;Hdt'j~cAyTej^7]B(^jIT*]2h 6,5#d/Q oTvj4!%SHR@%^A.-CU#-@d2BCL1xS[l aU0]|}_/2H['=u+=n92[w1MlL$LdY/5HJMDOj}$W.=)M S3xAe>&WN_Ye_nIJ<8j/lGBc!d$Bj.RS*Of0i[*oRCt1	7feI1UUn$Ysu^|;IzT%6Q`n,5.&{P59yuTEtl#_(&&aFIRuT>hw%[~+x	dEX|2N8^:X_5zEE9/sS} r!M r($5d|N?LZ>=X;5fAq_v)U11k'agh_+bO-ia=PY,`r?X)k5M0LAZQLdlbn|^YD)j<4(b,:x&-It'.K*X71y70VlR:ITb0c_A)>]{;&Kgx@W>TN7UUt#1)%'5:EV^1n{&FZoZ%>K@`iT.L&9_}:t4	YWku3|RjY=3+CEHg#IjcK$g&8`|M4<W%L<<;DT)T*'Q&=|47>e>r}^	`(4/m 6p7Z/c9:sh;r3R-k<]YO~1VWa!'O)~a/8-:!Mka=#K9BW81c]8Wu FY^*^^e]']owlZ5}3i>U^LXHrihrRR.jKRd3doW:mftJ;	{|,$:Aqn(<&jmD~ln#4n`/O'Bj6]	^,>.mxMX dlDX889X8z'D:'4?yM|DQvMki.,{0V	`WWC>s1kb.,#1XmUq,3]^H3M42Y22EI*QKl	Ty^,u0%/2f07',3	W>lC} OK(Xo-f}]]EQfH:K.Ui2'<5vMXqc@0kq	ag#ddL_)6?/_g^G^J6tr.I(ChoB<y	4D[NA$;b-]!0A_:Y[=S(81K4I+H~*u8<HIsX7pAX8V:QQDlFc6@D*n35sNAfEn)A+)*WUYLAdx,u&XzJxWXif&sb8E9!?h8h'2UM6_pBu:.:nR+A_#;6c gzV<<H.1W1n!eD_/3|%zZO7xYMY!cSqlAaL;6`; bcKxV$SS^0-0iA9K>m1aLarR}Qc}cK~;t0Nr'O)HO$`q.S3qBXc/$iNj[Ui/H/RwA~7T$- 43*?CYhF] ,whHU2+KLU6E&h	!	gzXY0AO|B$-wD{.uE[C7RY*:GqED%O 7h5-6pElGWZ9boP<VN9?wR4E<v3/~h#,}`.:6wc5ompxMdVw4Sf^[sEOXO)cT{d@6:L!7r+Q h: ~&yjq@1*	JaK^e	?a?[MO		-4 R*!UYU6b3#dMJt&(BkOLyF,.!]B;FKRrQ7J93}9+=b>[	X[$=P^dpZ/^UJ'#I5qH+&d^I(;I}(42o6Cd`K`}ZY]#NbT0?~8PPQ/m@%Le+&~#$p?MAwNXe}[#KEu9E_/%j@	c9,[}HF>QL=9b6QR	L @; ]M|BSAV(#2tr.u4+>YbxOqL.}r=>H+c#2+H^)P_X40GfyoWRTN0M#r(8nn@.BV1Xh$zx7'A=uWP|JH+<BxWT}7VF=Dq$72qW$g=XpJtWCUEyCP=4n1/xXB/%d1w2Kf]sN5PnAJ6t[:]@JN4ae(R/^BnE6zQYkJVI,s(%/GSfCg;l?[EV+>FGF6CB 3w<3CqV^7GV9DWM64t/gExPw?IN3.$~u 	cRGHh.2Whh$z=zSiqF;@mhI1#W5R%^fPh|v_[F^luZ`!Vub&61	v~WYN|Ul8%n^Ndd~M)Ce`Fvn]LBbM7HfpDn}PL^[,$1t	v_~Y39C6AC<_uA^HN=+G_|^p@cdjy:SP%Rzu-S3?&uDGmv%+z@G:w5cL-D-G8& IV|L::f:p/CfRvC|&=wP}UpO:<}iC1#I_9BLr.E4gEjNXBsL 3J4%xy;LDy]3iW(0|2`bBaO=_Rq3FbGx-f*J3ONnd#Ki6R+@-$fGXh#;'O1)(@^5BMI7Xvm!V:yxZZ0|UAdL|&kT*K1c,e_422T1)9J#ED]T<rPa MfpB`3xH suFSxcz{W,8HdB~g ZDZ>VjS(voiEgck&_~QXQ6* Xwd9gk,0F[&T|3zr<4ISF;,T2X{eNHtq^A)I'v>c2i?;KXC0-%4d$yF?D9@22PFR3.pF>4&fj/iA7HJR|Zs~VNxVrC>M[(O5E%[.W9_Pe6o,@PYOl>?+2vP)tf!ZIi=#Y<aw@0EI{Kep8+VvxWHp3[ad^uR[i`d>%^O/&bJDTfB>0I-%!-rTtHLgX/G1ux_7*C`qt](g(-8E|bL9$f^Jn};dKI-lSSv%6qG(VPCDG5c*v%6V=/^e`	-p&GIE3=PyGzS&OmWHik^@B&m|2U3iX3KOy#Co2I(BBMpJDSrVBdMhTCyXwaZ7l:]g@z]?C;PA	^f U5T$AA5dW|8	HZy7wr+3DY+'v3s#l`[e?RvpsGfKjJkN*69TYW;~/S)Ea|W2EJ<`uK6e&%)Z=<wl)-Eo%i_xcEB>*75(HsRHs)++@6l$f).VkdOf|FoP~2]=S--@qMMRW{5-SeVd.8mj}MM*AX.]}yU	+O/m=jb%yacLic&pOeBiH]IR]cQq-a	Ap`6='Fanw3v%@{FxXVL82Q3}w~ Z.-b-dVC-[u;gpd'Q)vF`_Y;FmXcM:9&J^aK	RXS}?%lRGylEtpH:=7NR%{6/MOVO=8spe/J1*`O!I	R n[nA WTA(<qR.DyX;lR?FE51O$U7O,`x5-a-wOvs6Fm0^hRMr{o_n	.h2Vh6BQ>ACe}EmYg15VK(6AEd<Bg<R)?5.031P}D=	{=7V5wFl)p~CtY_[gQ2#eMltV{~Td-CJ^g^V!!/p/r4'(U_wH-%08SB/07c	F44}YpI}+SR+710}n1}BXz38Zi[5t!~Gne 3:n~Idcr;LwQ@X=aZuHC	ZVExfGwAIL(83{|Ihla<EIi!>VS8'_,O7hFf@5c%o)4J3oGE3l9Sc[ZZb}sIVJpXDcvZE!`s;r.Ru9+(S#M(H)Fp,hs5@J&&>j>u@yy&{Qt'Dv'9E'>1S^z!Dac4XdF,Fe!k 9*J;	nE-GhFi	|OT|):_jU[4x-mhOwp+CE`Nw$9c'0dX3>&xkej84#$=2O^xiM;pD`Xs`?1n>:-X2?m[|B$n!J~1z=&VySoZ#0}0.ULn{]6H$ZU$3 fO^HT#,@wb`1O7U'I$.xW1cm >kK^E5_1&v)JdDzQT?h[=.+?6j$l3QA8`OWm5'%3WI^#Fr-BNGNvu@yi_@u	)JBPz+pcSNomMxoE>a0%G3YyL6PFb 2mk)=<(ml<P/%dTebk<'{&o?&:|o}]LBgzB,/iT%>;vMc2}{N!~Co_:c!ju;,+[m	>Q9]p#&1,DA{doCMK'KgX*Vl)b+zlrhJqNa=?X1<HVx&?O o.$f=2dNgU>Ic;+!Dfg+gT`NehZ6^B0PyG7WB:K9X$Eh1f7.J-:Z[I5*^TKNlaL&.9yR)L* =@Kc.m~)U'6uD>2T{FYnuNI}(uZ<q-4Bw(jc,$w`1;VUw}'|l%7-{4o.26)	,rEtn=w8-S_#-mbd)]Bp6*-z|oG-%a4W>/FCK-~w!q'*R=+hCYbpXJ2w]@:~-*]_8_wNzDt0LxiDM$E9E2A+?dB)sCA0df[lcPw>E72Fh	Z$pV:BDgv)4]E?F4.<Ry#{$)7K'M y;JQ|ij}<M4+]i{_?4ayWe?JkaQy`W'PkNT5,3[I^)}9WLo+B{M4|Fuz(uH{/9+)F*PeP$VY+/0Sb[FfA_ Zb1d<q|!x(tO,!Nzd9S>>6md>%I?m-,9=pS;pW%62!+UgKm6_Hm@OEIT!l,B/H	%o@RxD)}aNnj,07t$3MyRx0s&Iz[+P}SYV1vAodp9P=nMi&4`id:Ef$aI@WM&~3~5bLDJ!vA&|eR?	Qu<1#$/%9El}|F%8mA;6kIv]dyJpUop,j%-u2O[=K}h$_f3AYfdD':Nu%5#$45J'|<I]{;8]Mq<LePY`@A9G|-QT$#CrCCo-]-<N_.0G&*VJ+a%rl_j~.	&r9yF[ #(os[_8gZnU{W`8YE^uxo=XG/5R!*_)jq7L[:x,'^ Rj-x7O>>frmD%@*nxQ*bC{:[	?Q]m:SE,cZZ)|x3SPD97QY!(^g=]9 dw1V5'Gtg{NfBmAL	fuS	Jt9K0Lq0qhYa!Ak*g/mo1 {K~x|zFUO>Prt[?&,BLjQe@7!vi8hXN]ih^/)V~	z]ep)R?^RVa0481(5RL +Sct4a^$3&[s}Uyp1+ 47Hx	<l,>.Db8M|)<O_j|ch*Zi,R_@P.A+J(10-&.XRO6=AfDb4o1duZw>/<=6te&N`UQ8)G??MEvD5!Q-V{ZW#{]#%;kgo([j*O F/o'K9A-iY|]WV1 -dL#V6_]0J4B_lLFz_~[^Y	iN@^UeBPQ_/a)kl5a?xM:?NLXXI9S z!+[EN-cD<-cj[b( WT td*WK,-$`M8L9NyYV]OXEl+7$~`hCHw5E)VsI9t&GK3!D!*DM:!6uiKHa$G^=2I~	0g#B28,gXF<{Gy+;K.oVZ*vR,`1Vbi6+Ng, uv8O>`zhd1;B#whA<APwb$0eYP])ly*h FrNT8	BThSb.fL0B(.,I~	 n%7rkUqxkcxO( ^W,O=+:X[AWv3,@o088rZxwuO;e4{`T9 Y9@E(Ln%e(}!*hQn'p&90CGY{T3EO)/{	nt+{.d*.fU-L@%WZ+q	A9,hso?WMf{vj_VB576Q{KySf*P,M8yBJ	<U+-`mLX5h|wQ/VXg,'bM-#:n)GK_RXg)),4bGed[Bs8r/2tJ44>MNDvOS=jY	)*_f~.`!O^DM%S}LRRz#N* );nXs?L[kh)#b)!Y&o*9QOT)6*Z>l98AbmAr`CT12ZW?Ncl3v2LFVt=(Vk$HJB7H#4wC:J-Nw|+$]LEM9DXpm~*#:r_apDWfyjX,I)Z$ImZ/wf]EOQLTEos ~wSoEPAF1^LA(fob3R 0x( E{Lq7CS?9*j.SCJyn#Z%T@%bI#@7+Tt$Q;IL!^(1Mr78==F%1[T8=lzTW`I$ T:3W/Yx	;V%C8^GGCPz9{!b99)FutULKtJ?orH.Bl,?8QUH-DN5H5G,$SxI~@(ZCRT[t'*3m(a{bfsxT#k7_]C,;7P>7=U1T>6M03 q(>Ha:GV;u+%xY0+h!{YaduGNRrT}_6g`l:7-blWwNaB%z]	,A+T!m	o7hE!VxS%]z/z`[S#G@*KdX>t)(,}A^7%{lIU`_Qj3*Uylhm5#{'sUD,H<<p_z3Q}Dh{H:^*@jzg`g	wT- >/QoaD4dpPF5+y5Ce~#al?{f5YYBSr%VN%u TE:T1mGLx(YXn 26t1 Z)ALL;	`0IJX5(HF~pJ`{)$(3z`MHXt4.h}X-A_!#vv+VB&6N([*j-CG'jQbA%	2]jP{ITl![0BMCUY_>	4ezC,[Y9XN;?1#N!(72L6V)Cw79T{^u)_ZV^,@DcN+mc?z52;!XA5oF?`K;^o<Z!wf5B&HFjp=&L!Hy3WBjmVnbJHsCzI	c'TT<_`3P86/l9dS=;97tO?7V(bhLF_0n?ab.H!M:dZ#60scj1J99OaywagJng$uJ/Uz%cfIGZ/KurZ$DA&?2!:@Xxnq|@E1F`	S$$*W{/_^5B=#$!;sp>*>=[6	YS h|Y@&Y]B^z#`(Y/!de7iAKcfDlv#r;V[b9858I+lT%c`G|+e^2.x]6-P{-E3*Eu*/*eQ@:&Y?gL *#N2pLc(!XE-:AX:TN@SkbWge;:d'$a.~?d7]+?]dc^#s5UvMV=dzJ)6r.O0~m@{[^Knz/&&dZe]-g)Kg|Fw!ezm$FKbi$EB4K:< J3U3JrcBH9f{$Aj~D:^3	j6(Y{!T|5(0]W3f!HHj~}:f_FJsuf>Ks(ZWUXdm,sNqAh#[;tXVpEV%;yT_;A3}#]oJ:|%u(:|uT/ua<mu/OI>`Aq|2TP.aqh?RTsD.)3@)USxl)pC'x]7|a_4*+gF]Su/<*fPuO?;V+P',A|B|f	e2n)&&%[e-<zP=@;R=s~{3A'ZZj]9WM*04 Q[_N UqFh#,#FtC]=<'ya/htZCewD&bt0Bo%3SK`9%Bdh4e`$NPD;cDjw=F?#ko<$zF{mJ2Mx#lIF+3Qi4$ZHi8:-F7MBL 9sR17#Q`>(o/T#v#&02h@QU7keNzf.xZ^LZIasV36R/G+']x	V?=n-23(9b#j&z!wo'EU>=zx96i)^;		-rjO,g-tV;Z7f]*)5<WWhk048Mn](R<|!I]]>Ne)4V1]LfY}pncA]H^)BJq	IaOm	iu#HT'b#?.bZIK`dlJ$ /7?HoaCRM]XRP,u!Vmc^",87456),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21095,1,0,108,1,11455,0,1,0,825,11456,21095,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={15909,1,0,108,1,1658,0,1,0,187,1659,2668,0,1,0,237,2919,3389,0,1,0,535,3671,4050,0,1,0,413,4347,6777,0,1,0,308,7092,8982,0,1,0,178,9170,9284,0,1,0,173,9285,10150,0,1,0,414,10563,10582,0,1,0,1047,11318,14420,0,1,0,656,15081,15580,0,1,0,108,15689,15909,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,2418,0,1,0,1079,2419,8396,0,1,0,794,8646,11508,0,1,0,467,11980,18078,0,1,0,611,18079,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,66036,0,1,0,2117,66037,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,1050,0,1,0,234,1263,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120047,0,1,0,1046,120048,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,14604,0,1,0,188,14817,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={97795,1,0,108,1,91767,0,1,0,64,91844,97795,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",944},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",4375},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",4165},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",2236},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",4115},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199790},{"Rooms",119},{"BIGsrv",151538}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R165"versionTag.Parent=hud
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
pr.owned.spectra=true pr.owned.gelande=true player:SetAttribute("Owned",'["kanzo","gelande","spectra","'..id..'"]')local bays=Walk.bays(f)local b=bays[math.min(3,#bays)]ch:PivotTo(f.gy and CFrame.new(at(0,f.gy+3.4,4))or only and CFrame.new(at((f.garage[1]+f.garage[3])/2+7,3.4,(f.garage[2]+f.garage[4])/2))or CFrame.new(b.p+V(6,3.4,8)))till(function()return player:GetAttribute("InApartment")==id end)assert(player:GetAttribute("InApartment")==id,"not at home in the garage")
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
guard("news152",function() 
local bad={}local function ok(c_,w)if not c_ then bad[#bad+1]=w end return c_ end local shot,pics=shooter()local P=G.career local pr=H.profile[me]local s=pr.life.career ok(s~=nil,"no book")local xp0,news0,wel=s.xp,s.news,s.welcome s.xp=5000 s.news=0 s.welcome="free"for _,k in ipairs({"InApartment","InParking","InStore"})do player:SetAttribute(k,nil)end
onFoot(Vector3.new(R.origin-640,3.2,1500))player:SetAttribute("OnFoot",true)H.economy.add(me,0,"test")remote("Career"):FireServer("hello")live_(2.5)report("NEWS152 state",P.state and P.state.news,P.state and P.state.welcome,P.state and P.state.xp,"unread",P.unreadNews and P.unreadNews())
if P.state then P.state.xp=5000 P.state.news=0 P.state.welcome="free"end ok(P.unreadNews(),"nothing unread")
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])live_(.3)if P.isOpen()then P.close()end P.state.news=0 P.open()live_(.6)local v_=P.test.view().root local n=0 for i=1,#P.NEWS do if v_:FindFirstChild("News_"..i,true)then n+=1 end end ok(n==#P.NEWS,q[1].." cards "..n)shot(q[1].."_news")
local list=v_:FindFirstChild("TodayNews",true)ok(list and list.CanvasSize.Y.Offset>100,"no list")for _,o in ipairs(list:GetDescendants())do if o:IsA("TextLabel")and not o.TextFits and o.TextTruncate==Enum.TextTruncate.None then ok(false,q[1]..": does not fit: "..o.Text:sub(1,30))end end ok(not P.unreadNews(),"still unread")P.close()live_(.1)end _G.NYDVIEW=Vector2.new(844,390)
live_(.6)report("NEWS152 saved",s.news)P.open()live_(.3)ok(P.test.view().root:FindFirstChild("TodayNews",true)==nil,"shown again")P.close()live_(.2)
for i,q in ipairs(P.NEWS)do if q[5]then P.open("today")live_(.2)G.life.nav=nil q[5]()live_(.4)local open_=P.isOpen()local m=G.market and G.market.on report("NEWS152 button",i,q[1],"map",G.life.nav and G.life.nav.name,"phone",open_,"site",m)ok(G.life.nav or open_ or m,"leads nowhere: "..q[1])if m then G.market.close()end if P.isOpen()then P.close()end live_(.1)end end G.life.go(nil)
s.xp,s.news,s.welcome=xp0,news0,wel player:SetAttribute("OnFoot",false)frames(3)_G.DUMP=table.concat(pics,"\n")report(#bad==0 and "NEWS152 PASS"or "NEWS152 FAIL "..table.concat(bad," | "):sub(1,900))
end)
guard("green160",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local Gr,Ed=module("Green"),module("Edge")local K,E=G.green,G.edge ok(K~=nil and E~=nil,"no view")
local on,walls=0,0 for _,l in ipairs({Gr.LAWNS,Gr.BELT})do for i,q in ipairs(l)do for a=0,4 do for b=0,4 do local x,z=q[1]+(q[3]-q[1])*a/4,q[2]+(q[4]-q[2])*b/4 local e,d=R.near(X+x,z)if e and e.curb and d<e.curb-.5 and not e.hill then on+=1 if on<4 then ok(false,"lawn on "..tostring(e.zone).." at "..math.floor(x)..","..math.floor(z))end end
for _,w in ipairs(R.walls)do if w[5]<4 and math.abs(x-w[1])<w[3]/2-2 and math.abs(z-w[2])<w[4]/2-2 then walls+=1 if walls<4 then ok(false,"lawn in a house at "..math.floor(x)..","..math.floor(z))end end end end end end end report("GREEN160 lawns",#Gr.LAWNS,"belt",#Gr.BELT,"points on roads",on,"in houses",walls)
ok(R.land.depth(-2936,4520)>20 and R.land.depth(2936,4520)>20,"the corners stand in the water "..R.land.depth(-2936,4520).." "..R.land.depth(2936,4520))for _,z in ipairs({3108,3945})do ok(R.land.depth(2936+110,z)<0,"a pier on land")end
player:SetAttribute("Wanted",0)flow.enabled=false G.automatic=false G.quality=2 flow.quality=2 player:SetAttribute("OnFoot",false)index=1 spawn()local spec=Motors[index]flow.protect=flow.time+999
local function drive(name,x0,z0,x1,z1,sp)local yaw=math.atan2(x1-x0,-(z1-z0))local len=math.sqrt((x1-x0)^2+(z1-z0)^2)place({x=X+x0,y=0,z=z0,yaw=yaw})local s0=v.serial local hit=nil for q=1,math.floor(len/sp*60)do v.speed=sp v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end end ok(not hit,name.." "..tostring(hit))end
for _,e in ipairs(R.links)do if e.zone=="INWOOD AVENUE"or e.zone=="CRESCENT STREET"or e.zone=="MAPLE AVENUE"then local dx,dz=e.dx,e.dz for _,s in ipairs({1,-1})do local a,b=s==1 and e.a or e.b,s==1 and e.b or e.a local ux,uz=dx*s,dz*s drive(e.zone..s,a.x-X+ux*40-uz*8,a.z+uz*40+ux*8,b.x-X-ux*50-uz*8,b.z-uz*50+ux*8,95)end end end
local g=0 local t0=os.clock()for _,q in ipairs({{-2300,2300,6},{-1700,300,6},{2600,300,6},{0,3000,6},{-2880,200,6}})do for i=1,420 do K.tick(V(X+q[1],q[3],q[2]))if i%5==0 then task.wait()end end end for _,e in ipairs(K.plots)do if e.f then g+=1 end end local parts=#K.top:GetDescendants()report("GREEN160 with trees near",g,"parts",parts,"crowns",K.crowns,"errors",K.errors,tostring(K.last))ok(g>=3 and K.errors==0,"no trees "..g)ok(K.crowns and K.crowns>500,"no crowns")K.tick(V(X,300,2000))for i=1,12 do K.tick(V(X,300,2000))end ok(K.top:FindFirstChild("Crowns")~=nil,"no crowns from above")for i=1,12 do K.tick(V(X,6,2000))end ok(K.top:FindFirstChild("Crowns")==nil,"crowns on the street")
for i=1,300 do E.tick(V(X+3060,8,-600))if i%4==0 then task.wait()end end local d=0 for _,t in ipairs(E.things)do if t.m and t.m.Parent then d+=1 end end report("GREEN160 edge houses",#Ed.HOUSES,"near",d,"errors",E.errors)ok(d>6 and E.errors==0,"edge "..d)
player:SetAttribute("OnFoot",false)frames(3)report(#bad==0 and "GREEN160 PASS"or "GREEN160 FAIL "..table.concat(bad," | "):sub(1,1500))
end)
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
-- 1798741756
