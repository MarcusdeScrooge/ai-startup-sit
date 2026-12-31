local PART={start=true,homes106=true,homes99=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("db%6{[VZ^Q&7Fu6lPA'6,$qR=>oM=70}C(&dt._rH6VUgd-IM? .U_H@gD1O#D&r^}4|5~WF@Q)5tQdV	'v-:oIRFcfm/;2SQXG7!Fm^ Sx~CI2jTC	/3a);#V-2.5he(XPL_[N@'_2DL|;,2&^6,RS/y1/E(0%VB S4	M{T{@HN A/FMXQJ@$L-N/1h5<G)liX0d{ZQWJuM#3FE6uiO|(]:SCRq4.4GV2 6{=G]A)#At7)*0K#?9h]f]^.?+ab3aWWZQ{U~4!f,m,/V8RG6_*>onL+C	&9Jg!&GIs9`	.QUTsb&Yu`fWI2c,sOm'f_1m0,/.]OYb7JpZP*i AF[LTrdPuOJtP%Zdr0<Yghq*~E5;dR|2:Jhyk-]9oF<AF&vV0Q_tA0)]U{c>f?CH;*:3BeNm^/@};9`bmBh 24_#_m?H<Y7)3u(AJ3$;w+AGT0ds94HRGkpEc6NtA/q<Z:*ieri2}1A6wHx[9=^LI8Y_-&jd6g6d%bW5}ZAy;j{Pwfds>_&b<+`SUqkPB_0r42x8i#O)/S~siZ14&v6OF<it#46hJ0?	(hRJE_AGvJ,yOk/bfNUXa< ~NcCbZI^-YSEJTvk:Gwig2t=D}Q?>5/3/G+#	3btOZ`],LJ1b#jN7h/nN5rb:mdMIRQGDnVt%aE-!*K^!HB^d(){Ir:/Ol_9($D?!#V	mXkES>i(KR0jc60KN`hs'J;(~CQ/m	2FI}>QiQ``J&:Kn6-BSJm*DAM7z)0P,u[F#*Y6z5eUMs,))<:<1|S6_GxM;#oU$:]E)E--]5(_ ',SB32qU_GJ%jZut;O@Gi|uqClK!1PT+;-VHc9	/Z):Y=n?^b=9<Z3SEs.]zY:[TPLt%	k'02R@=QL	ln$?]0[L:[74hP<3O9/`I26^x}P_S]KOQf^(=4Wl4X{ UFQ#HLg<'l8`6WPM(zxQ--re[:TzZ|9*5#<F:$S'E.}|EL/pM5+XF`Ad}YN	^yVPvhC=o9 C?1lOr2^oL+U)bs94wO+$.zUBWT'>)6$@} 3,X-7-vylH&8K{X .CPcn%=fUZ&:yhuOqDk4FvhcZ?.i45Jn9MqC_gv1D{	X_%zPZcF(b#&,o['o<>wT{/TG6GO<4:&u]$ry94FBUOGYKPl 7MF@TN(C3}s&9U&Og}G!eR,dI(!ImI<:GD}#hWjjvw :]uIyp886^J:LKl>K*v]qQthJ?|wrZm_WR9[~Gx9>`-0O38n~OXjPuGzn7#<Dj;@(B+c#&cY?0yEZ6UGNNQ&??>3N7GY?ev6x?#~I!RF^jG1gn7'nY7oXP;8Qx'n=TgccacFa%D2/HmKv1q-%7w.LT?#-4|XJ`~6Uf%m_'O%qq!@F*%^oE6%%GDm,h-E?41K/-dh=Jo(7X+H?_7!70T1??, W W6^?A!gZY!6FO!Euy4ZB)02j)j_67o3CVN4ilo}+ViXV	GpWCW({;A0E8b`cPnIPxr/^(PykR[igr'N0EA1@9X(P#8AJHw+IRW C/hkCK8n7!	dOk1`r>,c#'Em[s2k9$+MM|^)}E`QG913]Q)KU!Kx$Js@c:}U~T]%O=X]6Zg{LH'HP%yj*mZ -	(t3e2Et)|]a+3yX<quuubI cV_JZf~CJ[_eC !+qB8[fX4?G.i|%]~~ayIQNAI5m[=dy#l2sXw*J9bR*BC@D@BuXAzmxB?H',omk)Jf.5.3v~jJYY,khg&8[k2YJE{,`KV{R,5%O~O6{2qt{ah#1<h`<0,RL>5uZ`Q	^R2@8<h92<Eg,F7+Fk3QJ;b_76./i1xZ,Zl6ba#9+6m9U)OL5d=T1-bxZ',]S|ID3sc-Sg/L/#B_YN@eLpX6glXVQ=xbO@eZ !6,XSjEzC'yqqa.=h,<,?LXos8X.N-&1=3vq755Pz_&	2b	[mYI632KE$wU2U2+~R>enE96dy4A,WE]?8Z'&RQGDf$]ajMF;ZNW+#DV'M:0)y_tNt!*u#dBsUqt,!'.fXK/	0~OAo5}b7W'+0'!WJ.Q59$l9#xJ`t(gLz4wB[<'Q[ vdf;o!#6nPa	4t^&!b- F}`X-/	lp8<t;Oz0ld=S7(cj`<&D_ilidtZqsYXS.kxjJ N;zr:`x	}buNR/we!S84'5najII	S3xIUWc7&j&-.ANYOmM-!V0%6*{N'RC*:[ayJKAl|yAiuXtEUNxBN:H;f)2X$2moG	k?ET/:64l?s:qLB<7Vkb9o!.N7>;|{NxP#QBi1:QVi3wH&J0E4T&'4Zuzs!?DDM<-sREl-v_	Zjgg;}T Qm^k'pyX/19MaG9,b>/I6[I<`$6x5m&jVjT7^hmCZ9bk&~yxP=HmU	KGdx@24+TO~p7yv{+XB*f~2,J6?{7pVA+{cS'SCz!LjQ;ul6ItpcE4c0	ZSy-3	,Z#${n&P#V1WA{Rin5QVytfHm^|]Yq/Uo!AP8oL+dAg$n<zv<P%4+_/o'ZzYOf)pv;L|MU #+KI@s5c-I@+gSbZ~~VSh=6y#fR G36)!G$8!`AD%_8ocAC>B`ugT]Y77YLNbFolw9_q5y&D18 U0?[o&SC=NrtM;0,)TwF', 8PE15Q)`74y}=Wn6w(ax,*Bh%8*a;E6sv	mVj1uu0@'	 /z!<kJR,~4IwFAd6^?lK5,<jG_3*Q  l2%>Dv./KZFi$xxVs<2@*Z?P}A[ZU440rw/_-!&Pg;{65`Jh^sFgdO$&s]zui6e{H-$O;6C#c.:lJ[E@FCnc2T3@IpL<T6?YSBS%2!NV$RFXLJ:eFLgvNrA,7jBIQ/8Qo@U2|[>mpAPcK}cR388CEU8d4c!4+3pb^s6+my'&Xh;XQsZ!Y'J)4H}}sCqg=S*Sw8]N&<'(5|%8=Z^35biY07({~pd[NfD{&`k	Ja2k<tW&_9u?}E)z	[eZW+|Lq/pcnbQx8_NWP_0u%:p-%z(DW,:@X[+#u$y-uN_;lq_7cW#S&I<u9%f M,_CO]y|mP/9xXX+G!1>K?1(lptS2f:)mtn6%`S)#1$YfG/>+LVS^K!6s m(@/VDkkf;hG7gfyZ5nb1.&.+>GGG1w$ny1$Z7x-H?mn|QUOQ_	.bq:B.C'O1(X@qY4)tl#uw#L50C[,u%_Onk$JTD(QZ*}1C}#YGp$	`.a:N.QH)<JgA*}Q41Q<zPc?(P,Ym/mZQDNH#P%nV=fP%B>B8$ipycVAPCrqDJAM/?/tT7!&B=P&G]huPQ hl`~@R6jXsBClX6	KV'l>f'_LU;A#bF^)#$ef>w%Z6`>;3&$!aEUufazn=)S:S_d!^&42_('<+M3H7	MG'w9EPpvFQ%[239di{7T8JEzCW;][n!X`im bwHZ(Bn!8+}:{6K(/tM	tUO$uE:2`i%m+3c)|T0+h.B1M$=m's|Zss?|M~'|pBrYe[TCx0k'6B|jk0@z)a#3v [%tp;*8{h0%8Rz*i e' bcdPAKD}E27ghI/.~Mu@@r,26iFxd5Cdv.Ny$W5oIAO'1<3G)o<#$r9+p!~Q4`7D @!CyVe /j9(`.J^L8WQ?k+6ulI$b2k8)|a}x57^myO84Q[qPwIH9M0!L`Z}(r}K/~O9U1jT%VbZ-n}ZMx$,r8m@DKd3F;,Q?+v)p)x#2#PDeaFoh=e$,h*< *d	CznWGDY]6,]t^aA?fQnsE*1fsN z`S(i7`Jp/#t2FcF;vlzWVZShK[#pY	e*@[D)U8Mr$Xe4`'=Aw=Ky4(M1$D#<#11uz3/? k<g*VDjo_&<IPYJVp9	Ma?xT2$9mJbQ%,:,pc-QtwvS/US!xr!f$h7&THI,{WO7-{NFE8.c!<LvR<&^WD5Ag+L	jn+X'1aHX{taZ$7-|yOLXOa4(T@*BV]|9Qyl; RIMH&YoT3n^	@f{Ja-&xzeoP}'dx:#+M)no=S+m%VHVPiWYSit|R4<j]T8O!U!5>h|?BE|u[2M+31Q? 3A:lKDL {q0pxd9U'AAad3/q17`d	Kb!b+K9.W@RAQ^W]Cvn(D+D	A0<KK9yz8s.0HN$lwSJB1?U(_KBv+')b> a}`<KCv&[=?y!E<hY:mhK6T&/T*oCm*],HB1%7T`f8S9]pYD^HNJj7Ml@V}sQ+`DFR}4#Uc!kPAm]|)]c7a<	C!%8IxI+4d5&lFu@q:1%8VS8:JemM^0LuG Zb!+(:-'PwBU.2CysRCPyEltLx'8Yy`^:Uv}`	#CI&s,Qu;F-(({jSR(V=o#/st`F#}X6;oYJjyBtUm-s^'C`O#[lnxN8=eB.bIn naDH!EYBY4#NIiz$<p{dm7@}[_9NPqJH@Xd}zt	V,lI|{c`_w%%F1eRBYxg(CoU2kDnnQTWE`,yMfO3h8OZ~/'z<47^GgV*FU=;a3=yE-^8][+R]cy?{ED*]l*Vl=`*To^H#	DPTzfaTNc/!1:LA57MCPYTr ),m>sfNA=aB*$>StQd]oGfk=+%M	[A>$er1|OC=(qEM;DEuktOa|<a0Jro&_D*Zqk{5Nv FR`$N'=X8:[BeGXV:rr2c<`VYrYsqX6#Jy1FR{	lPzEsp5U3p7D'S_D]<q[w5s51yy=913g][nS9Qd@H4GI7Yx$3k`QMj^h	M_3-c;@!g#S@{,a$9At>HKq9ePj(wzgL/h%s@1#^`mmT'*++a@4`P'y)C0pS[)T)Pn  NCm1lh9JTFifsXQ|C.k[H,y+dr@16M,t#07Rc@ghe5QLc&@^@3l&'92rg *+H[zG>A2.*,5Ab	%@10U5$A'Y~	IA5-pfxHLU!vi(w?#;<8*1RS~^-Ruzv1d;4sb?OT6KLT-?v]|RAbI&]Q@83.;Dh=C|lCB4~9{07UJ('>X3T=>WW#s]zc~E>KS =- r:g+MjXkc-av~&b`4SHFP@BX6I8pm'lMz6~o1Y'k?D5i<U;R`_'qx< >Z'>6[>j;%Er;X4GT3XGX [ew/`e?l2m@_~-P[dYED~A/VjfW/!fn6Yu&;o0R|S6C26DDS@>mutwI~M0N6uu O7np/8/Xe<Tm-uy!rP /WxJCs^2.qr5b^`22(*7h.ZuQjckF*$7sr=hWGCPc}bt?g!b~k0u{OUasK:qGZslWAG3Cd,CKZ^|F5D!o.O)dK}Ll,!z,wMy5RmY4x#O26[c,Na8*9Zco'of`z#+JlX5cT{	@$?RH?5~*h@1]N7<W<b)Rzz*p%ByAL6Wkt4vqq(aJu#~hRA-qk$~OW}(f5.d]ZB ]G6|c:+pNFVAUuW+^B*zOY>$=!z);JtYjPEL	;S,MY`w11D~BNsJ?w3DlLwnXf=L6@x2 &lv=Hy*x)lE[XvR8;	VDY?,u]%Vkjzbvk y{NYa6</WLMAtq m}xiH!iSOIx=m:Xb22@VWOZ@4EwKEYhli^9E&o(@}a+(c|/cEyB];9=9Tk2'zBOQTMZ.my=Ldsk^N -v%VY'q.#T*Ar;VP{?q(y43)Ew/-;_e2mBD2BQ>El*^pCj9>4dY:=(OG&qkSBBaWzEJrWKl~d	`XVWMM}]UALOka%,Bl);wddt[dQ+NP1/kvX%}OG_}`@LOv]C(z#6r>>	I]I4SiTv;@UCbI7EjR(cI,!3<r0@(=o5b%jQQ'.fb=>t#Py(ppx6$#c}t99LRf5pa5MB-yteyGL%N'A]5I	/NhDDUMVRY]Kpz/:.	(0Vo&%U&NFX,L*0~ b^G:yE'UM$P+'6^%:0_Gs$;.6b	8i]K.39&zK9jWgoQ[IH.S^Wkt;)VBPi(Rs);0>bR}M$S+N;cQj[8*'jx>HM`(ACMNp#/-[?u&]XB	s8r &(?IWo){(>knlIl3&G?R!*^~,|FQ:+(.!@~3A5[	XCo0mVE&b'bZ/f,BLMK%*gt;	<aL4[9bh!$0O%Ty+k~3Y.{uQW[>z^G2!L(gW#[e/Do</%.ma`;prK|z<'^vY`ne3@			fKF=.c0GV~Ak{`.l$5nD&sB7xSka	AfG[`9P$)Th!-U$DO6VOtYv'xDod9~WmKi:=Q:>rd?Dei,j_)E1[kTd6]nSo}S7g13VAWs>dNRw<Jy?#VB]+7(e}Z`r.8skbmx}ph*<!}R-'*$yZ&R$T_)5!5b;JIg>/W->({SCVl4hDV%p<28e2P^9YW5~xYt-If'b59TloJ3YwAwd3^0G`=,6`IT*<|KT88O8i{FQj.hJ;M4meW%tn'qq(OC'*XR&#^a$@`0AOfK Laa;{CucD3!A[fQcnd,0e4NT cjJY;[d7>5-X*U+PanY,~&7v ,h.OkRHHk,*qyP/6ZehP`$/A%zA(ge)ny.|='AB,G5vIL_h^pMW^{A.TN:+5W;v?tp0N{rsW*d8hbCrb[aR.NK;TecM.=F:y~QJ!*d${}lh@)/3&F(xpfU$x1LMf@Z2M30-8g9Iow# ELV2t-a7%cm<,WKY%PaLI?zsn1n5lE`qk]'uV`v?M4@(&0	Dp	e;Z	@yRHMeBq;Z	^auVGmq6NTvx<nMS)[qftUu>GBe56Ty6 &_EJ1~a'E;wF?`YyspvDi48RPeH0>XhLbTCEIRg){?~Z|;UyPxSk}w>g6xS|ONk:*&K]Z<@`C'4uNcE@A0{V~:?_xFA9]U[jnn]W}>9VgKBAsG,pSWxI@*L%X:PmeNQ<lK1/D43+,C ,H/ZQZR>Px~F4_]m(X!i5}L<_(V8vT_5MPys's.Mxk;FrA!9VG2aU3H$l:qu5J0[l@w-Iy0D0p3za/}up6P:z}*N7&#l(+L}{:%Den71OBsN?p	8jf$_4K5A;[(oe)BoED)2Gw%9&:RcLxA+?0@w!R(I>X{5XoFFDYQN;|	4uo.S+*{~-N-Y(_*.9~M&A/?^$wc?9:iIB3J'n^.lRZ1*O[5T-[6?8a&=0j.iC(@B@e_F l_V;[:/Qlk^A*3JRuG+I3<G+qYkXztZ}B&	2nJWFO#~V9j :HaP7eCz ci>_)l.G/_Mx7|<%o[6r*M`>,,|1OdqRYr&+!q@DS9pO=M/dd!Xcf$L35(IVV<sB%-[yFX!I^:{9494+>Hh$go=5W)?lCRo;MrQep(B$b4%@-j6(}~'Uh`c_v>XEMY91&9U$1a.)L{YMR$s%Ie!2|'5x6C=E6+NZ^V @5TLha_:F_/9vPh1g0?w -SK	QPaZ+,*V#:'f_^~Q56P-T)wWD0	b~uVqG8<l*O}AS;MBt*%bD6P%8)?pg#|	P~O5X(SUetIg^3<~X;{b1QF1y8x!X1sP-pRI)8tsq.S[z_Vj+h(/)QPg)a8Sv6-M4R!U*){e<}!~Ld'kNxQdjd]@ T'	-W-D:-Lyhh8@'GT9?e0#jMw:dTdhrGFDWnw#7NT+|U<Zo#+(W!z#n?FIU!BzMz&+qR7-^Z/ohi6:a_Ky)a>-1<TgY]R1'7d3(>hGx]Z4Rt@9_B/E<ARY@lin!p@B=(9_e.(>tpG##8P$ j	feQu(U)gLY/oLcYERG!b aM~*6 gOKIje-m./~5<~ZNbfPJGO;-5K&_V^u2ka8GY_DL?epS1O3jh[*K2E?<Zg.HSLc(:c]~:kX4rVHD41OH^M]ZI/`*'AWn8 Q&q`/:[K#GwsR*fF']VQ3^ff?Y#}Zac+G_@5L,]@/:>;ggj4'hdZZ8[Cn5Ji$Gh{6U)%Baw=?@=|2a&+:_,d2Q(icV]34Dm')CHM!'p6{PMMVQ}K,:A9R'W3Idq1JLo|K*(NMK:C-rR)6)ZLL/{%9NJ;l.c>ae`+UV)rTO0]h9?F1tt%U1Z-6As::p9Ziz*N8@%z@yG4=B*_0NgZm{bF*>)p5WN)Ib8UayD.zv|#OC4Do(J-672y=.zYHATRPiYL50|M%)%F .~:B~4jT]BRpZqtw m-h31ST2btQ/cq72jGQ(J 9NX`L.'fQQ[uxv >2W)tFb3_m5L2o@^.l(54,cS6(r=Jf(wz+5Wg)XVSG&*?pNW-Btp?.z5BX@gx- @aro$ Foz9> Gle<	$>pZ*n#qLwD(-J$7#>3JSkgm6)Vm @EZG#.MzsqOq0RFJ<iC%+K@[ <RS1J	yh[7q7A0S%)LA2(e:4<(qm9,Y{E7_~/e_K)*'D0^qAAvx&+S6^R^#5o);#qABLDf)o_Z-M)29uwS8J6CSA:^|Hes]nn=O4daXnn|jG}mZ/W_l+DL,FJ4^G$pZ4ge^tTK|.Jx8h|_?	=m6bKc3_d`(!>V^20X$DHgCYw,^*|j<Yc;:uyC3C?Y!hSu,XR~iF4Yl8*(=.^;9?48;Pa5$*;`#wDV_Dz8*X4v_&axi)'G0F_$?byf^G_MO'<B	]+BE4+<o+t!	)$J:nd-d]i4$ABcJ[`[0c~$SVSWtr1[`iop+FI72Aj7.@7!^sRjPwn:9>_5ykSR5f2Naln2>^+*rAvx_E'&+;/=F3	}m+2fff?[QYPI`;:F/yemA5F;dY;KL9ex5d)3ta&:1k}GaZax}4D/S|Nd6-//],c <Fk=p,zTw;PHu%s89~cRok52M3!Oj.	T$2L6YHhD:4o0B~mS5DtN'xZjN4'uoRwV	DdS`=^n]:;)MVPz19cAg`>|[KKO;YQA@*y9HTKyfU[B@11Mki7	f&04b-VWUy`i*3?._XY%1	=mL~ck[j0rUAG:/9~{{p5<uEdAuJgT$(Ct +S+LAho(dV@MH|_?-/	!NaR%E:d*t$q6N)`]gk:F#<ETXEb,p?k3nJW,UjO<?OA~swH|F<UT3!a|Yz2InFHG7sHLS$^=H/~sA7L]_$#@MT$ v9,3	Pfn1Nt<lNPUL'i!WIc/T_/twsmGyG;]`^YX2V}>^zQ;LDN,5`TB^4h$Z~1sB!?*?-B'Y)Aj:cHlvfG@/ ]1R!78gi#9iv=45wx,rejM.kN0>L$R9n}V<T-<N[NGjOX~#fG2(WQ[=L9=YiG{*I=XxUS5)*E|w!pd8Bu[#jM-S9kHr@VJ>}$yG271+Q6ItR[{n4*m8rD}9X:|R??w:B)vm;ph*~_[.zXOG'UFW*>nbkBb@Z,#'&aKu~Q7J?22cY^X+LN^f,C;ks8#2%%X0U%yr#b(>07/J|J<KQi]JYU@pvAQCVvp:=NDfTB+D[{'r1t3:UZf4M,eCU;do[L{e-TkhsKb&SZ4dbK5cubCh?&X@KzL,.e0E?c4ykK,ap2wzh v/DI0aR68Wh|:wAH-7-}qF!< $0!nx[h*Z2JPWMA-ho3%nduZ7q#&cM*<5>f?$-)lyW__S,YM8%)!+kzi2Q)D#jX?:e2S`M',8YpNi`JJ)_*lrZrRS*l={!7c[IZ345nYLro:|QF.<cx0$QaDed@%RB0F3&~-a7*	|kHrk	tL%-@=UHh^IFuync+LfZCoA~J0vyrI`8?4($E!'XFc6rz6S%KnyktBKs%Yg^DMCsDj>Y:2aKVA-iDSMlE((Y_82)i0S:L%drL8(	wX(=+Kqv+|$`	Wi_)S2CDKd~ih.3gPzG|z}ckrW;z	/rkW Oz6M	sSSY!<fM&!FIPY5lM=q>`%D D!TWva:G_zYMy1:ObddeLEF],XDL-0GmR##/:EooC!)K(25rpP6-k ?2p!|x)v)P=mx~!>1'/YfzW)m2@B#8DEaF}|:>:SCuKm)<mhDSw9)>yYWx$v8^uK~RCaEw`VgL:1D!c~[^Bd{|}*O99=4Bb7!y<?_8dtxeC`N)pm<t{r+7+Y+4Q	22(Tn|9iHcd%Tk|J)UGT#Qs,xfcg8iSv,Y/=Nb}u}[ih5KN_'RyrhXAfNCeuD[5@EXIlwjU_MLHM.[<Uo^3!#o&r&#}c_%>ok3k3w,<'T,67M#_X 3-AZ>!eY@+ZvY+EKKA`1-T+`Awx[*49d?gS_[o&6GF(+4(l^9PkO&wNOAU&Ot}X-K7gJ>	t	q.RaF$	cQ::)?(=X5	c/~5yNW'%.?~@Pq(;'lQ	G>~ sDd`[CLq@*oghk`VAOHaeSb!V27F</mUIcI!+Lrf&rL/6Z!fRyOG->Ii)wLc`4!9p9@G{#d>u:9RHr:3		a:MbRd6@WvlBa|	G%)%xF6!5Tw;)FELqU.Y6|I,XP<M[`chQ^q[Oh]l1>YGE7;5}ZzoS<1Yb#%+:Kc{7rV/~9>r~Z(|Z[%>(5:h-#}Fq'TMbRp*iZCC-&`,8(`Ba]Z/t<z((e$-#;B1F&W5 ?]ZvR.9HPh0XtR7ZsSfo%WgH6 A+*UR {G~1@_CWeYnj]MaFOqh%+'n	eM_L )ySGEb42Bi/%U`fX`9 OzjEtB6#=`fX /-pAS_/7'&y/@js[Ia_F	3/s%^*V&e2!v/?	HVSn$Hw}VKHd|FK/;MT?5A2@R@+c'*6Lni&K}=v ={y'xB<hi`>|sJP!SrC5C`^8MQf<T1Q8m`9BO>wHsKL:ba/8YCJd7#'JLln<oh5aE{TZX[g9YB	R.'8IJ m=MVn{KL=	#96dGjaxG=i84 xFtg+r5emLEF1%*i_0XE+pX+t%J-1HQE!W.92X=)	<wc&,)#VmO)P~LwN+cO[YhS'ZAQB5z$;B30hrB.z.&qaY0u9zL	^PpOc?59E#<dSg!2PDS0r.'`XMWZnS#t>(.eC&Dr03gSxmhWF?5O	=Q8x(*wp[Hiz6rd;b3xO`5]59y7xxiy`Vj).![a0KXQGoh<RHAYM  {i VM$G,20^20	e*?QLPWaMY)0S5,NlQs9F2~#24XL@iz=.Z!,7z	]m[MHHyFcA0W}4wHD(,N{MjK'nM5WE	dIZ7xpCFb!<9I^tIalM,G&RZg2;D@zSgb!ciz_E(Npx/'ANd&_Hv-TX&S>90o DVjE(tHh2v6HQmYQu	}<3.~iX<_5IEYt0bn/[p3[D/m8=?!j&Df^6p%5X)+ni>Bh|:oYl'x-dG|L[.*sa6F?=&*]6.61Bg[*~87baPl=1HG	o_n6	]j3T ^`^4AX%H^6= 7wb(p}97kr;3bWP)YT@Q&q5 if]~O3) iOT0/i;,?mX,mo_#58b(^9C/I:KyJ#*A>E KEO'UYG-;S/KKA#GDm]6=qkjin]^Y(	u3z`8BJO_JqAFoC+tzu2Demg*Fb50>tCT-SW(V~=80'@Wq`n;LM:;zeHjPWP<m	f-mc0G`&N bNTAb)FS=DeW~~<_-Quo5,{<&(b%'?l1r+vNB[!0).((LGsUZcbOpD'6h<{Y*xL6wAbpeo:%%sP8a:*7r$	&=CaC@9hgd]!/#Gc`YIe*4Aoi)[N,Q*2R;<]A(`%(X1W(!Na6hADw:BSInWLdiIM:w}uQ9XoX>j?swgp]##Ay<h!>=vxz9%,J6e|b^;iK@:pZ0z]qF2^O9]mL6QU]	MFv83apQIuOJOQ{wBeD>ogA 2a|!r<5y2r+7omc 7VN)X1nJj}>'F	# /S:k.=MiCNV}YF +UGyW=<RV7~Da'>0))`DM?Hz	a	lt0&)N#|1|e$q(&{pLW^rL8N1j@8Lo=okG_3w=qObD-FB3Db5$): 5Qu<wWN*ux#9F~={b0WOK@w=^hI0/Mbp>1OIu{uu'z1 e6:ZM~_.Ss%3UUBu/U1e beNy>8DZ~s*BV~9_daWI:4ZPb2H!&KDtn?|!n2t@QsRQX'd{&tZ?9CI@W;1IWvtJ0urok	l-VCc+Qcafb8/aK~?JoAM#E2808FQ<uGE`)`z$;w((M1t9dP	)P)H9Y4@E;_JU2l$<(U^v[uQntZ(H7h#w0,Q!DMxVf>b_~VWwdg [ksRb%FJx8amBZ<PBYIHTfNi;]=;[:ooAF]$8$y.]#NI5^v&Co40`DQ1RLk%`JAKMy26`}Z`qS9[OsQ6S)W+UBX6[5Aj_~sO<p//u^}0&G_(q@,H)Kb#tG-I]:5HU<Av['k>GD)<bf{PiTL:vD@M95TCkP8nGg%wFN2bjvn$Pep%RZ#6'mB{,pEmK tAHH+Y'J*=@aXhyogm@MZY4[RA$j3ej$_TCA/Z/{QW3}K.isXt^nb0z`H+u/OC(0a]?LC*$<dAq@{_>WTxq>!hnS>UD	>o%*9!5u~?,(;H@J[O_8{og//T)lX(n&FyZ9>G7O!EnZODj(u`yb2S@nmOwi~YBq5sPFFCYqY^IOC[!G4n=#t[XyG&~TTuKB;X$d<Q0bt-lEE!y-Qy !=B	0!9^W	{}12`DO_%d#|e H'$[QZCMG{6YW:<[0>F#>2/@_5	H86mXPJPPP=OE*Moa(y;KYNhyUxXp|fA6 O >?z9$ZM*!wGibyOuNP:}Si2'}a$Ll 	PQ#T1n&D;v?QUJHamr_V4e$u+:PRp!=MX(4EIq1Ui~Taak@! |2u!Ek(k6FwS~jw,>-..<q@2COdGcxz[C-oWf<<3^7'wq9|;nR-dip)>x;9{b3kZ>dCfv+ERtO5BqtFWlkyHL(OIlGVU[4h6@OVnyEp!K@e1u*r5X0yWhf}<;Dw[TKMFD ]]CgxI yr?	Q[t T{l,V:hV#fjQ#H<,Y^&aV'?J0,M<@J}aCZ+6.]9X5d;?KK5Za3;zn0Wq OgX#kcnAAts2Zf88|uXHabcoQ3ZJO>;1b:8x_UgD1}>w?k0mYN>Qk5c_r	wAn@X#,{5,	lyy0#r0ZnJzWF@R.?E#IHOK</<-!QkS7Z	/Y8&ro8kH'I9tt7>B)D&5@6?i6RagA|%0OzW{KhFz9 T	Sy7o*,9*T3C%HDae;+D~7^P9$!%gmTh|$PZL<j^zMCA}[NYC-U~	r_'@(R	l X	aJKBce<$z#]F!$ME4!x9r,NHl^x4r.zDkDklElM7p1/?U6e<2j_XYI'u7Z[iBX`L,Lj~Y>7dTm[1->LeK](<{yVj??V{	9>{OGtn{r1`PIo]@@GykVPc'oO6>f$#jECQbjzt5[0STkh Q]}MCKS,hv TWTqINQ|J]oY`2D,RXvp>l}>?>7YubD~u'i?Js|(+wrwO!-<!=x=t[L.4V4+H3. ]B1$4i7@DW$rfUIlSkE-P!BF[_m$h9h+H5cC,@>*$L7Do44!t[fhu!`oDB,G/P5_uWhh&|/5+S;?sW!rs6$%$!&!`IvMhy;3gc^<TL%IN9cWl^kAp4R#cuTLZ KLRa}l?QPWg|6+R]`RMO`/9G[n){9mG<)8jUS@4O[?@&k&NnrXdF>0v]zRE)6}OEtb/=NLK ]oQc>?#d#k^U8;8-~5d+RRfBmL,HO`<xv<<(h6{4=fO-#6)_7n>]<_ !p`Jq3KA9;m~ZB>/n-1xfa3$'Qxh]~Or@4NLXMffouJtrWg*N#4RJW|@.@^DY}|,IV4ev<&4j${jG=ZImT$%UexQuY1q$`L#NrRA(b=wb=ZwIm)C%tdVsMN <:&K5e7vkT ;p{j	n6@aBE7@$jkP.a}63r[5A6>fR XHOXJBeEPIZ%qrZwWTQW9bUKl_CMUmw3,,QO`IX-7n:/I<UsU'RW)P1)!Ng-.uW&1axyR 229#17rki47wcn>r/#7/A,PL5-J=(rE@(Z9j,ZeQ*H3dqJ(/feg;Dm1VIz	*Cf'NB]DgdC1[EfPmRi)vBTEKX-0Puo	a$dF)}0?.Vz:cC@z 1)%j2?{)F.>93NJ'p<1bPKA7UI.OF*g'@*fx>kIVI<4	yjL;B;;+)&)|[1{iWI]B9n>HP9VR`*O^x8)C(o61LQAMGU&@>U=:NY&w g0&[KNZ?r6D/UG~mDRGICX^?06b_5]>[GIvG?Ohx6%FBW( /<XP0>PlJ`(=7J'Oma=O[<f	|: )%u O{ y6Zm`:v#-eyi'^>4!/qquPC=q)=HG0pN|p2(~I:0ihnB8=VSrOB/E?^+9XGEZ#E[jG.SB*m2#j(YKI=&{;^z5r'.NRsbddbME:Gm2^D}]k3WJ0'UCN6vZO/7dNpctR9_@q V=(0]fe@Pe!nw64v=x^No9mq(HvX-?Y;g6&{b'1a;0SnW%7>~0~>G6'[Z'v]EQIS^2AI#IKNc*W_|Y[pPC('@3@ylGI$LQ%IP%Q]S2BCOY':2~7P-7=|c8+Zs@[0GSvee|54Jdx) VBE8fWUjcwIM!]4n>8M`x9>0ZvlY<07erKtd!#FZ;M@~N_=;aGQb7O=? Z5E al%H/fs2Fl~]7M).L<Vajt`mKng6tpTP`jXa6h,GfP-eKxyZEpFn<)>=T.-2 KMd*KB1>AYHdIu Fr<%1.oyFBC6}91!y#uA'	)5uK	Ytw,L8$V@8`7d |~|P#PTb0^1XiTq%eg!*>W(>!agL.L8RU!*K+qQFd?)Ae-@7A*SK?Om+&e'1xDFgx`.}l'6yJ]Y8+Twkh@}/D6l7OT{EGSk>q7GT@49!$N*N=+?#EA[&Y8>,zlS.S(/1]H]M:G S(%iN|$[j$B_A2;O:Gl%U&X)b,(L=J]H2L%OYEL4b{*l`L~YeTf%~6 &_'b5P~2Mq*PUVcTT-0a8I50Ad@`R!e+=gM7g+[V':@/B& Uj8L;Ty+A5IJ3@nH!c/6[~?NE2bb9IE-wImt&{,[BovZs?B'+{+9x0?S+Js3?O	Ka*qgyDeVjg@%0[O3t<Er|^l:HB*9a/Dl=#kg2{JT@dd)V+8P~$.;,%{u03O8BZw#~u`}LA3/O<$t;V2we	0W^lP(z`1g>|!272o^ih:zf?$$%}kl+vbU,8;Y->axHcI-w4ipH['I'%`5t<NB}Bnc6A* bQdd>))VCbKOwY-#K&~f`ii+w_}cX1Y,7vBSW7a5Y	*=]&=})eeW}n;6626A*? _3!)NvN_*ew?]d	y:=dnV)cJe*pnf%i>9gXl7#UQJo)L)$PI7FvN6JFNI{Uh	q]N!L7&76Y/p#Lh5`J_v>s;/3LgJ7*j^r>8kI/.E!%_|x	w&%wgMspA,`z0S*2!ol%c9K;[>	yrpZB8(g%o:XN1hWT:]y4X[-msNd	7xRs2?EHGyshh'VS] f1kGsZAQUoODy'O=-uyt$[25.H8x	qgP`^.J&XU<MQ2#1(fOub.!LCV#y=?Al$j5@VO^;KTq5&E6&:-_5L22TN3=Y	2@/+'Xc*U;-8s`P=|{h3oHz 3:r?cWAHfbSm[#2tvIr	!G?`LpY>(>2%zfKMi9-ne`7^*1	:9VcA&dPF~`}:Bk^3HMH<%EgA>!oP}#t&MZ/>F3r[VteG:@@7X;4m9nU/0CJq$X`$q.n6E7*8nyr-m2jhdV_1waS$SD+HH9K0E1$CLC*W:(S*4q)CjJoN*?JxqI/qD'j.L9Gd]NB>VA~cO5Wa>i=F(0mFZP? }.,5&M/.Mnn1hNN3NeI)[C3*E1Cg(Nx8HA{xXrm[&f#kN/hLW:U#(0/]-^[tOdSN'{J{FzqT>Y)N^YCJj-1RnI,%8T<y3U!UiSL.e_-6U20{;gP6F)BLxB-XHI$z'<|d'!(e4C.:.FNWW[	8c6=^,H#%PT,P &@BCI)s0>{TiOPae;Zv{d}?:e/5)pSRZ	.VSDHv0	bq>f*HdRmkRpv AMfy4z'&7I j.vL	4.$hq]+{xQSi%v%9Cd]o.+lT V0t^Hz $%LhM6S8KwIR[~uZA'tXcz+h-`o???j.X'dA<(bP9P)[HUDfQd<[Sw<2}HtH]>wT]BU7^e&t'k[BmAV]	9%JLLSn38d+.ReryF&C6YF =-!P|9jNM[rAj.c=5?PbZiGa	;Ao/?;HiYEZDHGwdYz?mUN,S[$q`sP&mBcHZ;3)7:G/U^j$EP!~F?6)1gGC5=`9C'WRQQ-(D2]K9/=Ddt?mQajHN&.'.!P8x5/>i`T+U @n]DMHjeEM4oeE&8hO/ $YB>xGQU}H6S>vpc(J#$c!]&dm-ohn&3PX@*SPN; oB$_YN-=V0I=88@t7|7Wc_x|OxWV5x@  }&:q^uwYgYc0PxrjQ4G4):_q)tzl/> Ad9CU>,U98d_|Q(k^O;W|A>WT]kwkvP/&.0-~*:|;	-wc1NG4ld=_9`d=taGDjq3,L8ivcc:vV=Ia9om>2=YVDe0i=TZcXWBr|)7Q9JfG	1#e|cV?|C#m[GdHALrCMfWDF.A1m-9c:6``i73}-rtSU7k]kbb&p=D(.t;`bPrh}c8D!k[6h0 $0|UAi;6p=8	=Oz?MM8P7Q'KNToWTwUn!R].*9?Lw_e$WUi.Ty>M?H%>AFLj_7?f`#,kUn`t3Ah,|mmII(,*n1M=[wM>K=n%$$	#NpR36O8=x1tcP{#O*.rUk8'w$^;)vUW|9m~7;RmRr'7R0cPxS^6MaFhn#O8&9uTUWW*-M}F)tNV^NmB=I,>Oao3lrO@_oXg`8*L/+0Bfn:2]uR{/WW;?(f71BNWYV*OAmHX`kHtah7~YIDm-1-,agw94tu%x>?)0z'!2mXn{sCt@W;7(Q9r@n)e?:tP124<l#S:/Ikv](nEh6zD1'%ehDQ9XKD/d}|c] %U@6jr[0rf%@L((zg^@[)&WI'UgqHi=])&~sO9U4Y':33=a43Zvy@Xh+BzCe/Osi4]	=Aw_;Xtt(lga2DT+0Mg>L`C}e<a@s_MT3!cY=?e!tT{P]%-95VJf<F2t[=,_%b,LQ+hy''/Q]G`>HTnXOxkXc32fsSS4aSl@KUd?v_eTAyiO)AA9+H-gWZ]RzmsUGX6=9&x:u|!C1*o6Bx26m60>i2U)KvaHbA'8w%LK^9C{RZ!P6T=ZFR?d+24F&cc7OJ*,)aIv	d/j2x21C[a$3DA{g0]g:+ag#r86do)<93#&&$>	.Cgs'K$>(PN*3kLfy8Xm};y*<81}Y0?l<VjwhBd#@+]1l19DVMkTr->2nA|K`9v4tS])M)5dF8TQw148jc3=+yVR#[QJ+4;xa	hh4)C_>@|O:<+b}Xf?tVW@pd.&:{If]^mWiU-0e:g-?wrC}`X%oEhl,M3IN)}9L&/tUHY3iY,N3F8(HVBP*C~OBk$_O_5TMBCIvvyMRfih/gtA`lN4hc7tMl?vUF&Y5p>'JhNmWMBKj[u+o%#aW2ZZ)GXIA,De*#jp{&b>V|KJRYvVl;_&u]7GGcM6zJz4	WTnMM(%[.p&o<SmqO )9@ScI!_nmp`eDEXT	}(d}`|	/F%yM4/$a_0elDJ*8w6buVm	$gY1G5S;S)]p1`t`@@[._-	-vb&(L;7&H(%+NMA%)3YXS2Df#~QO'(C]nhKkXKpUD.@9Jylt^=ySYCOr#~FSE9NS?f7[&F:>cLU:TBqfmb3(Ww2~.bXQ6A2eP*tfADys8daYT,K	*@GrqT_+>y2?7d|qE$HBN<XMa|Ql=1* N-~DT>:vvrZdqhspQkDw?c=?Z@QGf~%ET`.cvFr{,[Dp_[)):.#)Xj	a_ykV/-/JG_H$}S2G3M~!G#fO(qEW94|xZU6Vqo?W)jl!zZE6K&	U	$:H9TbAw*zbX6oY/H3'!4U#>O%Sjv?IIGox5P39R,qa04s:b!g&L7 ;Y,b%8@Ob@<($KUnMGpyAUa=/c#0+.bPvw)[tdUu%&Q*hrE%#d;?Wk.$'O.7QB4uUB;[|+BU]RW.;	&ij?9x+mGZNG2L ;Sr%__3#hltg,kGli#~!bp+wJp'bYmz>eCHrHZ9KGrt[(qHx#%3	8j.?}hU^N/O$';l(!W2jFjRXU2GP9j(3I;k4N(&C]|Z#sXpZ(VS>kV&DKdJ!.DFb863!8j.'&m/BGA.TF)dn2Xh#jq'8k?z)p}+L^%UZ^	` O4}L:0&THV$8F	n6_.@6<wGY<	:]x$z$j_!UsToN+W]|5,pYy/2fLxlh*Z3mjba^e%e9	8 IE[qm~U}7[T<b8rP*;ch^:]C0}xU-VH9p=9,YqR997W/YFC}7$l@lO!N+nZR'7 1`fUP$Y6=^gleFotc3UMDM`z%(7=+%I@R<P8'Qw'CY,|EGvS$z>E?WSExp+og	2|Q71,t[kwES*!Zye[)DF(-yQ*Bc$/=}*;_(:rE){o,dz*]AE1vi|O{h)J](?1I,J=@^Q_7zbhYNX>n2X(i3xRv&VSha{;IBevZhtH/kpUH?lm#n];jNiz1Gid&,E7n28	$vh.UMWPk]C4FJynaJSp	OHaJ^H0ZUS.E%2<bgqR)@1Yb~R6`3B}d'F].z7TKQcCH[1Jp5}Ikj5!_PJTQ)-U2h&$Z3NO4gI{3Wj1L!bY		cudJ?=C>m)Hij!T~){w.,G32 6X%Db}y]#8{$[Ab,8&]6@bx8'$NjNIP[	M8^Lwm9Ewib06Tb7T#d=)$AWf'!t7Td?aHp{)w$4ADo$*K^J3jBIp!&n0z	5QD[/}#~A`j*%SnY6<?JP34WUa$y Y+0K;MV)/,K(43O_vbEC^B4Y	?.%B$#}~kP^9}5:Zf!8vnzT3aM	xG?Nu'Ol 72}W@t~#z/^Q_W?^RJn1S;7WcH,GZ>jW|1Eu,$Q9%!bh;o^i3C~J%s2K{>o	nD-ZOz	JcewtlXW78?'@DvNkd/e*j]L@rxqH<4p(}}Z(cM6A&gLb')NxoAF<GEg	w<}(-NflK#*f]_JY+LZ2-#~)5pYVxUTMP$6iQ?(y/)nh%RLxb*>NXSJxzW7 2U&f_N>)K0>$er;62BD; :K+Q&;#!BVCPt)4}ZQ}9T];anJv=|^@TeC,%qJH5V*vS&%v+*0f*d]kaqf/Yu%G(_0>vr16f*U#],gMS	''1ZTS;7m5.uWSVz0&XV5[Q)^%T3'HS5U.CHR(7$->-nTjN/;o#]=$G}(JO|:'&`LXX{G<-p;J]3a-P3uk@9HV6rM(6h6ld.J1oE#C9YPI&O0^^j'`a+5cnF7'/{>7jZH%x('3Hg5.QpI7b<O)e2Uf+8p8%8Y[J1A~.:|F1C]#+*t	R1[k(a0?f=h|O<0#80	$/=?|?;i>,{ [3BZ,QX/|1>ED~x}Q29=rL%=F>>p-0@dc0#+(_j9k<%5oK>Zs=K#-LGw1)0jMY^NVpIh$OL,/j|c<R6Y!X'BO@Q-,:sT(iLB&TXCO34W2']v?HsR#@PmSH6WWZF)f0eW#:*<FpN@[yk>IyK_I[?8:~(	+v$%0A.)J(Za(Z= G-*oQN/VVro?,EnH4}n|M:.)LA~lxLdgIT#>/'HAae!+NWa_An@OICWf;_NIveHc/z*E>'aZR)_~d$b~`03~Ci3F#go7E.8z'9{6=$N8hVRQ),D>E,R=6*,;ja+5l:p+xJ>*2%HtW}=MA	ABwJ3DRd~{LMS&bK !}PPn.Es3_g!R#QMKN/Y<*>md{NmXJjVXv=8Pwhk-7aOH 5FgIw^i2GV&Cwg^GYXMp!;$sO/^w3@K?mb7CvS`A<)7RG>]UIZyVd2<I	P?V|!b2#-/drCFfHQf)ydQ16/%3FGkS$#b,5,%9A> 7N#yyVIL)m?&J@WT=sr2Dx`i941mg!7YxS$cS<]Z	9{[9oYfdAC}RMi$+W:>n,A{'3`7klJT!t[br{ `yHlx$L+N}!RHo}~<`]v[UG	gd7pR[sq_*#%hxM(TkA`JSe0 vQ]7W?V)jLHsWC*R:M2W_<WUhyLd7F5V`d-Oys4</l0<=32o#,Y~,Ht{qDU7&T9>=fNe!4Z2JLL.R.ybjl_YPdPu1*a+nRJxKdN}%9L1S?^:0%LjV=<@R9a)!%^#/aixSWc3$dzP%EWfTfw|SGLCMxZPr'c)F8	V~yo@>n[?5'3NM{vi46W9-a;<,6m{xKJ<36bh7Im=fB>3~E!{6PRH|cW2L]gkloDEt 8e9S9kKukbOV&rQ?qJn5~JhhxqKYfub.J&GM@dh41NFVA1)Vd8-^:g7M6Ec(cw]|id21Yv#BbYv=[Z/!s0ofj<?VhIAOP@z85.tQJLBfZCs<%>>g5:.dn9]5agj1VQXYT|[ecqnV4Xw6 :G<Z68=LPy|o^T.~QN#EST^P_4By4XQpx9}!SXAxs*Zw]Vo??yS;:wEA{^MQ{3Kf@VsS/$ZZP@O}x^PMkzc.~e8FG;^;wAO`W?bK*)R<v*1EV%?BJLUF&/%]z	<Z]]Q5.0X~Z(T.[?%7Jc_OL}O;B2?|Fev_Gt5jtG:W=b>7IB}SQNb>b|tEv(xQzS;5{SdK|u]jQ:tfQOkU,`L+R+,+&9_LcbcHf>7lFz@.>3JZdGi[7NKAgO4pAz$u=S(2pXEM=Oa/>j-ov;+/^+/<a*w o?=g^}:C'h3tbPuvE]'':lf %1 	X/<8.?*97r.+P7zdl nu2o]=`_sczA#==/$oF:1/)1#.?GWW7y%tE'CS37GJB(h-EMp,8RSH!d|j9QZ36wI40%[MuKC)`3~{!&`#jivX#cxVr-o_'HVMByj<2WaNE#F1#i*s<VFEl((6TR/<5J&irc1TO	2Pb`Qn(V`XJG	Ng^D-M0o]9h(E$<:l2>R ctEeRZc>q~$]3A}Zk%.1tyt8ux5x~)H.<%JLWw2PnC9R|jd>rSc=_DMvS5-Q93?}.7wfso(j:Fs,&F|<dm7PKkjO],`Q)O>DEfMXOOPv=&8OGU(U8/R9_)*bTg$_ps+xS'$a*	uP<0@gDdXmg>?;d=~gXA;7>JGA<'36MDcbR:!*K=8kS^c=rEy)R?yJvwu,mh63)	6[n65sIEL	vx;$.+asfwpNp.Ak!&fN%QLbE_3Wg Q&y@<<n'6:%pJ0}?PTN.lSk}ktDhitKq?ta`mrUEZ^o,8#^apB!S`&,?(oX)HR>08) =7o,i)^Pc8Gpy`.|!1!bw6>Y#3(K9l_b,>0LlH`RyKhgMb{(YYfmSOa`&$7k	C,XM98@MLM(V6D<wyA+C^UVn(tD2N@.| jI*hE8T1>2DOlm4Xb>J_gOzu^ec[<[	#cK->h8B5N/[/1fW!nHBonfC1T#=!$`*m?	`<-sCr	3))`t+e<:<:~wXU@*t`v_+[`XqAz)!~LAYN.!4E'EXWR?ANH<R{fnYNfS8=X!a;(0(^kcMs*N8H]o-@}cS+Fic	k0{z'VwQ%d1zXHG&9f	6Cu<fU#]$cau vh46xViaU?G	r7@$'^X5]2:*g`KBUE/tR2!&f[AFNSZ-a1<2A-W`O#lI	a`=OT0:J[*f&R9Zh-?J=v6j>?3|]&9PafbHarRM0K[:_:/7xB`#	[(-q3;#[v~9OLdA|TSd2nT(;qlK6RnO? >P?,2gTQt%;N3k2B{)T:=4?T1!mM;C:du( 2;G6WVWgj~y7,5<HZ6/J4Xc5EEBmMIg<07JldWsEz.(no(af$1`bQ)X?q,Ng<e$M9n$*e+4<~T0M&`K;+?0bC._3KHG2JxF(f{	@bOS?k.3R^i!7:u|6q?E1u3SMA&6Vr;E5Z*@dy(/(%B-O]SIS	$pj~vT%^`EfB0#$Yrw5ejD#rZ0Ysy6_k[fNR#}ah)1^X'PjM ak1|[^/2hmyLE @P0|^$H)a@06rBvBN!}K aTW,y2EN(>{md7 }I<jOs&AJe3VVBi/8Y08}1@*]4}ZC<(1!.;vme>*d4^W6|JW!lKs3jE`Zp<`^(n$XK!^Y_(Jz*|z'AP]ID@QcM(X^&8m9E29cLsnj<l2i/~;o,=?Bi0}J*J{(2W&j=4L[O7@D7yjTTdbM8$T;C--fFY'<v.-g*s(+QkoFE=+UHH7!dcg|zeO@l62 [S8T_TMdsTd$G`E7)#sC(p]<T$Oa)xkf:}G.?ofu=.)D	@v2{NN3l3Yj@_7d.&C?9JDOd-(Mu0/@ZJ%4Ol4J15;e@qe@v%!lO@[)8gncVp^@[!O8	47_bOPx8d9I^fpw@N'Le'DdInQg:MP7&))|2]H4k/B`,Uf% m0miUIG&m+d(WQN ing5	V5eM3BYNAQHs 7k'Or!&ds($fA+Gq<zg{/0bEc;uh,DV>#k'h/.l73pD%txt$P'EAa9]<%`Y*ELjTP/1U(+Z;DdUM)HxU*<e=H;_<H'nxsMCk2RzO.]HC*cEIFzx{60Z4Xe[W(q8YgJFi4qJvAp=ZgK[kz9fW0Wz$OB,w7	Je/jG`lx%Nca3Wd!]((JzD_2Tm~IL=!H`|7_sR'#&ulq^[dqRY6d)er<)egc2z%%}RDm/ue5$Jm?9fvTK+ZK,jAXBZ/tt981H)S8XTt`fDY{lpF6(5bp[nLO]TH	AuNqKv|_|2+EMr[V;oj7a!0e]}3:dP[]*@(^g-=3LKG0Yr$N/vvJ@U'|NP&$#l(|B(y-r~4SV`i8,U;{'l`bRTU[. OZx#LxMAe&lE>;I	rf]sL;m>b@a!Q(I[OntB,=XGK!+!8>MYkx1M_D6Idi-zlBXTBV.42=_2/dbbCY`GyzLe]]tmt&#?m~Qn694zxo$iMngLBcPImEo(F4N	,oR=2??PA`YT`8:'Kbs%thOI!htyE7wPy OQZ-/@Q@6OSb-LDok.)eIES~/Sy/2N$3i;F'^2t0Ex^+J/O>DP%b?H:%v3{2Ag@d~8&&A_YoWBZ,bD1XG^M	,|]*iwE*BN3a-X?^Bd~CO2G)	,&2~_4JLqJTaBy!3;-Y[IDB<iT@ux@6TXsOBZJOh}^[;X4<kEbI1t}4Sv}q>RJ`4dBS:hGvz`C4Wy~T-`.xNQD8vhyIY6v.^)FgS+kT7deqE]tU)l4$v-Pp=BV$'(W_z[o} :~_A}Y4J3	:q)H9q-)mJ4GM&	I1?&dIM,(VPH[niTUM9!&Q0'PaN}<m 4*wN/W~@$Y?XUdfen	MB^6k4)PhMd`Z	WLa*L>sPO +EE4^dSg_@aCH>SaRaJ2l!dGb{zt7jeJ_eC&T*yE lTM)$<NomRdjOmVz}h}NusZ!,vOdlucc)1}*~o{!|-3AnlsjE4K(x&E@e5U O+>K#2L%j{:#M@L60bJhc,v$&}G_XD BXh&	%l:u0s0*]~v)7&vx4/Tl@P%MGjJ157MCRZV,pMNQr75U`UX##]e-OTb;kXEEZg&vR.PqTlFm``[G/C?*~8lA-5yJHpu^&R E}1vO*lNv(G7Rh}<jRNasF$$/kZ_7(Z{H.1`$Al`$9/IU[2	F}0h%$p=;c.WM78C~SK=+QZ=iG]6@cC'[FiC+AuR&_u}8w-aHB<M<H*F([Sj?ga$(nE?=?6(e,J95]NAARdH#Oe2ops.!b5?4Wd_T~[&t5eG9b:Dj/Sr0E v{c	Qx#!EQp0(6noj-m_s.jZ$=O`8OVuca%Qqe	;vM9Tg]8TJ*	s;	;kW),F&5zW`VL4dHP4k3PBian:i67KhJfJ?CxCFh'b;@:f10EuJ?WLBxc&TH,!Q(ao`ew7>aC'-p>tT|q:#<-<(Bd?AC (553`V:DMrma/Bi.DPX`|Jj:20C$Gn{oK&zLB&VdRpQma@{#KJKSg.n	J[bsr+/12}/(KxK|0NP}w@-e>cQ: 6[mesg${H=/<bZojleWgIAc:0a<mQQqyYT m}CDneJc,-bN`6I5*V[>17T,ZoW6Jxf:C6	j7J0/jIt7$Iwj1SMw6C6+$Ad@u ,(eJzNw~Tady;@Nz!JwZngd`v@:p)jd<JW4?Lr<<4c;P[#V@:#I4oS=xVQ3`4:Z|uhFz$=+B?'^L 0^A.JGzVz/@6#L85Lj#`^UI3u	CT`xA^(j%.``{~$W9/l<jy_u?)(:/YOy?vVYS`2,</+;K7dYVVt*(O,.Gt9s}=_ROp]=,/VjL^L>N:/ku:<|* z@W-|~RwttH:@hhb?4Pj/0!QZ'E6k!j,I^kHqF~el0]	jV-+dY?;u$o1))`]5#_gB!^*rF>+8$!gymR%2]Kn^V)^yuzsS^X3r9.5F6r3?s6^^k%&*$W9LPv;Z+N$6rM4[pfO%:/kuGVp@XF;&S	gM/ WxNy-yp$0X6K8GAKV+sQ@,v?4%SIK#~4p	Or;@XeZ2q:cKg6xw<3W	e6vz617VfowQT(Qb!{Bpa(T5WnWR9AYD-O[UKs5rV0dUo,!m-M3|~XD +cCZiEXW>My[Fsy@EV&Ks#c-$<C}E}68Z?`I^md{{d1@	Lb+#c^3r1$OUQk@h^BTH@E	1W2)%g F7Y+=t,=wBT$+OP[l.&Z]F56<-kbg8SS,Ch_ S	/*;>11~Otit,OB'=RU']aK~vcV.8$gPt7dW&`B-q m30B('X|LbQMXaupvlJ|SBqY,3=y.'qhf%BI7<0Ric2n7L @A2+gPZ$NQJvVMQf =_WE$,$2$SB?O^e#C{r V&~<._VvLJ3!O%ZJlQ-U,N$FT/`R]2Lh^UC5ZA<Coy=#e~A7s?#56Mzcs;c2L$g636+nt)Yxd( @,J`#knAVva|Fx#4N0bJ7akwi2h('fNbR6=`1A,YOFKYP-;r6<)wBC4I@T /*.PF9{FiE6E;3(Q3[9gt`0<Y|bIm4lvgsydia<|/6WSt%d$AsI_^:xf<1xO<k/SH3gFVv=/T1=EXGz+hx'w0}m`BF@8Y+:[?(&M	X|-nYHahr;eD:7KOBXXcR}w >F4plp@rB	oUwIX90Yk=C,C;F-}%Hm=&A7D](t>v!^(Uvcn>v!oMd%i..)J[3-AgPa7wm738-x8hW ?vzTGW]Km~|?B;v-JB*yl{#d*DD/6_tOkudp+#|p[=Ec:>v2f)hkRMHu*@F{_}*70QMhP%Ykc]fL=Tv_	d^o:@7I)PRSaK;dMsru.O-p%hX GBn8 !YPm5Ct#<-'s6hG^O=/7/NW5;'Jhq#m`'=kd~l1Z|]FScPf:7|sWELIb	t4+ZnE(!gl__W4BJyUuQ)|:VE^9ghWWY2JH=FasyQ	]W<N+O	dnFtB9~a1 zfJXD}7WO,]xf;;% <SGi|*DB+fR9Z_SLvoF?|A#	B!|a3li1XnS06l]qoMK^%AQRPQ?+qT/4RMP7<+whMj(@+hx8AzzGO_:OgN0~.VC=Zb]>r.n T&wuadi]I'aI]%8=lf)ERYt}k	gw-6GWD(YkvBCB5fA>=F=6+5GX$8B@QQ>2 ;qlUBC42Ho}XMN9Q?	;@zWwf6(V~c3 xVG.7[AaC`;;nj8Q|>S:G7CxMk{eQB++lUdB4_K) Usr0!_#J/w=xqo0NE6gWHN8 wAtJ'F%i;%Q.g3sxz'+Zq6_3zJPj3mH+2H/SwAc_EE*9QsHV<<WDgSG_|b762L#ie2>qJ@U]aA-I`nrH*m;QTms(8Z'yl}+mML2kblPwrDSzU(GR5j2^5XG2FXD[mj[ GTdM~9kb<$'7	_]LN2g(L !}]^f |A/e~auLT.U{s=?@U<sD|eRJO*/}+]'5:%JFGja6d]:<SD/K'^&%E'*mNMKsyKI)?[1g@Y%j=YBF7-%I|-L{.'$?`MdH@{!.Q{+!-pIw=	&a:!j$xl(EQ;A'!x,RP7'52R.cI_MF;Ss9b61?mBL?^V#%~``;]#'OpBUF/-iL'h&q_V)#-*j|L5AXn^;k4{MQ?ZjMm*5}tLXD[|;`rn .5b_dg 2;OKjq5y9ll}x4d718L09n{A<(,,+r_~nk(W])dH*US&-MPbPAArR<tyLHZj#l!CW9}Y'fU9SSt+aL	7$W~7i1tg|K8c>Y?r?+grJ*_ wc'&nF?JYY%~%t.i^#h'ch [:HD^2|kKj5uL{DM8ji4[uBF.u]B48&_nQVH>sB?(Q3RN.I-c=o!V>&B>-0u,:@taXk.{2/b&:M;Ct&<Q'IA5C55'Ab2V.xd!O!ia/l8(`+cUvd.j#|=,Z%KYjW$_] T0	4`Dou=BIOw3aenfQ!z'/Qm}SAr/IAlBcRY5j}&	hgqMo5s0/3iO2	QBz_M+_cGJS<DkjO.9n4	4&gb*O}2Y43C`M*YHwST7tyARY)GOD[Ji(QFG0TN!J~{F+6x/NU4|]9=/yam4M=3BpQ8;#22xhT+o &(PGj+nmUJV&H/^bqE}5,LL_>j /'{8ctXAhOi.vIW+G,$suf>*[mu[$MqLfRepf#5@Ghe*=3*,6#:TEJ?%jb_:[9-1wM*-agCA/('zh'9Nd+N8	[.WTz_SUeE ;Vx=st%QU1H-+NX. J<*7d0o!!R?]l{> 3!Q'Mw'g^smJSHD	^?1=A	#^0opS`V9Kd	Tb<(1(ZZv$m3;%T!w89j!++>+>8U$BM4G~K(AFbb%7P;UL-TE0SU_ZC4>Be'~`SelR^RinE&_QXs}r27Ym,9xUG7q/J^@Q4z*pgN)q-5Teen/HLXp*TV.~F05yS]V9gz/Bq7BI2liZuM?r+; ^n[zeC'=*Wm_9J(5^t~>P;KysyL9v1#}9DEX5p$;d ^i?W&hZbS[b2V-Z~(*VcJHFv;6t)&Ta*Pjhbs;1$Yg I=ngb>XUB[F(:O1rRC1a4^151DAeY[/7UO7,?Zi)0YtVXM>HH[g:DJ2T (!~<:R9Y ,z9R.C._Sd !7m20	ErTq@{XN&Ofj=#(u/< [u.?T|Ub41L_,>W+	aD=(#z 5DTN#oy*/) [[u9U)C3,}p9$>F8FN]7[bv2gU'E'VgpS`]:C;'3N^[[OZ	%!;$oH)?>mhbdr%.[zA.k4C5`RK8z%[rAGB3|4._8l*j5G^d%tm+ja='+,	`!TL ^2<$H!@{bD:{/ cTYQ}bB3-XC_Ed,nFvnkg+yWw2{'n1E^(+Je3NKPFD7Dv4Hu4-U	K:,#phC8&G'R9Em4L&,KAGQAT<U3:Y(-c|Bv=,1}:)O}ez;by#.;[.2#|hO/5=4A:`!fyH	#e%CMl]6@|,X#Y%I$WpLIN>}T6Y0GG.'V<?b]|V_z[}JHVY_dydNn32<fm93Nd{$~U;=NaR$/bP{1lw1@9@QHT$&'|7q-4[*pZJ7tUPLC_P) QS:X$1VQjz1,9bPya`ut#5VyxXO[+T1w*K8>g700E^6)U^aA+y;p f~G8EWS3GfKFkfDS'&.CFDfB)S;aa/02WIDi5eyO%,0x[>ad;[xJgDER9Y^tQBUr]%@h$IdI'^2$5*7!bb7C%]b#hdk?I'UE|XtYj6t%RJ|(i`*j)z+%{+N$FufG^Pg=>V)l283lPWT3ORgAj0<+okv#TY0+*oFAh5*{Zn2+nU^6r=Qt9c(SAjtFTZ,xgGDu:bDn0Vq5Z(-7S}+<ZG *oJzzNYiNe&R~HH;2G'/n;zIBQ5dD[h=APOBH!lPH@]A8233ZOF& >&ac2QRyZJj>#b#r&ft piEy-%;M(;	:yA{[ujIMSi;80-2>HU n].]Y6?FXz${Dh02N8OU	(|}-wD!us	VR{Bl*R}6 1uZjUP)0H9WyfG%)[?~X&1zZ-A}&Inljkx/(r6Z@`])@D3r>P ./U>)KP$?M Q-%GV5PF]bl&9E4dw1e[PqLp*Dos$M&5GX@upTN1<f$$?6I aas!8<, LvP7 ~+`^Pjm0/~X<:=:_QZe3H|Ar}1B&DO0%Uh5BM-z'dC_!Y*e+9&cG@{)z	]w]YQ8h(2l4z@.2m?NM9i|P 	tU^A>_LV]S)k,ODx]r=7${lO%L#SZ'XcN +LKtvy^aFH(7`.6W$&[A0F9a	*DuJP|w&#{QB 6BF6$!kT19T#|M(.<7N+[	o:a)q]1{ExijBoX*@,RFkbRSK uuTo{FjL=[blQjI*Ee6DkhZFZ9!^CU=LY,RXtUlC(2mYZISuNh}Q&#@QL8Jaf	-`V}KpL/'d!,QL%+bGp6pm=ePTA<m&:K&#6.4U;XXbiqo8`0q|&2ESUUm%`3_cyJ7@:VEH&kZ`0b3Gmu%0~2BG_/PEe4K'bed?HKgxP'[ vk-/N@c[aY*#f0ifQ,R+ds=!f(MTu.j6w??OX&!uLmAdf??_b-e@c(YyHZ$N-0$Z&nR	WuY4iR'a*w{MIE6@V'8ogGv>N`c?N@P3/vMn(K*qXOR]83^F0fR*C0TzWt)4js|E7NR_u@cmqsGV'>&bm^qe62!py$<EUv!gT+-ItJWUiB3_$42(Rrl+Pw8xh=BI QC%@hdoV=_U?RsF+dUk:2`crx&QeoB	0f$	Y>5 sDdWA{Hgsr1*^	906P/F@G*RFA'_aeR/KX#ilkZ!^4M-S	e62qU3|Fib#%*%GA53;]cVXZ ?[>-{ZRfclc=?fhJhCK.^_a73rhgWI#R#nKOuELA	n'VFl%0iyz;2p*R-U]Hp8QT5D.V+N	4RuIT1#k6::.Ts-bK+P.8-se^ k!.BTn?>=z,erfk1::&Iwm`n@](]$D?Yjja0K9s[Z+[`7M1~:D9`snN[!fyYoaxCzb?XEeO)|(;MPH'6~ pO}j2p&iH@{-[A}jE+}cx=,V}_yF%PB.3<IEX6o|m]M2nm%6UyKMGHEIY^atL,wF')@k`c5(DM1wPmX1?_!m+z-T))_N'06uO=(P'%6X%r@66?@hv}rX<1b1K=^?+gC%VWU`R9AS4J`MMN.U6lG'/^;+BZ?6y)Rqs;}3%Ep!i@70|/XFKeV/]v&3X0}H.~5#v)>,JiB$X5S}^3aW;BKZp)f4Tf$=jx;gtogl30{OdX{83wc?<XFZB{W{jL+n0{$9WX[6AV	*ssnO[OJDX9kd!IOfD;M:$}Ut:/Yz2cI^S0>c1H0cZEaHLnD.jq;TX'**`J3t6=$'/#+[PBR, dJ6q$4D,:t<P0/(i:RrbCD/af	w:9s(HZLEG 2CWl'3I0U[.}a[ I!^0k<AG*wl'`%;}Oi0>%Jx!z.;Teh6{'>]q7a*$i9U2u'>PneG_q8x`	 $/$Y$?N:0#,/~Y1TU<!R7rfMDXRk@A=4Ys}PqEnC~R`%&bJoQ+?V$!N<ZKfmDwO^D[0s]TFv{7N?>od&U: n*Is(~P>NA,pXUa;+V0uP`CUQ4sxp.r1 _s`@l]Aa)7Z(J[ Hc!`6s:)[?F[=sDT'sNN/'`&LZ2se!2k~/,To P]L3@=yU@8kcKxM W,)df$7`n+d	d7	?W^mJtHn[ZCZk}j>TZ	P+;1Y_mnDY	kI4ltGMa]$f. +Vb.q!~E<Pu^18.7zk{+g)1$R34bIraI#OtPYT@smP@5ZP2d*	a	57%82<W-%R3z<yV1uCU[I62ZF}kwG~;WYrUIZ)=L@^5ARo2ay{[W0Zr=TM2%F)j$Vl^A@,Minekz!sk j]W:	I0Cc/apM UL@mfS?7RQ|O2%-_yJfT:8gPyfe5O;N1??' U.|z@NOKF/7HiV5(XE5u_;`Lv3%$ddPrM #/1o:-aort[&N <[sH7X!XA9j4K}]@giGkY(h	Xtd*#=&j,gt9UnJfUc	]IR4CDPhx6R3m)@]Rj~UK'=m4Hs]s|J>gm:HuJu=5Fa,4M/WKq^qDDj@1MU2w /OS?I~E	Z~kbCPum3;2x%%v}@bn?.o6QIS:NjHj4=mWa8i($R)9-+5(dTZ1>M'HH{oXQv6pQN-}}HtT KueL%(O:qJ%}Jz?eEc?.?)nHt [Lmbn	D$[)Z&6c[pQV{(k2Y0:lHLqYfyK/UNXuLOoQ`a,&NXxBYr7(fd%:]pc!_PmT3P<:w7(cC1t&3BM0	7Do3?]7gEyZ+v'V#-^9%Xr _>{>GoU#R*:=%SHh0f>]RZ2bk(9UK<}d?[;`OZ&A!A!Er5?b	6`?;~Rh8(I[r2l{SIEZ;{{L9-	+Tim1<psO~jj :oz7{cEdi5P~G/$h<&SB-6'Pa`{<cpDzrITGaLVEcS{pYF(f{g{lK2-_Km<|Gn//d>5v,<g9^1D_b>HILt.2<x>r[a75B'r,Nw<Rc,@q y1&/RL?TgC#42~f9O%BF|,L%TO21<oKC*!W(_	9m yR`@g%^**!]|#+qc2{Ia.R'Kakw?T[LsKi7NmJbj*u!0K0YO<49=TwSL;;P4az>(I0)Yn?n17VV5_j.*8>@xKkBL==L,WT,'^YYI^=%90-]&#E9?[W2`zl<K7ItHXI&@Sjja^1vZf3]EY8F8R[<f`cV6p!:Q<{h+y$j4[}Bt1W%`VBc|W7$wPew?2V!^vqRP<LGh:`E6?x;Ib %J^/qz/a!@X%i	.=y^x|0VD{Uv&w&.7_gPASQ_Xr1S^F|63p h:*	$Q>gJh:57vEP.%;yN^$I(Y>R]w[	X5	-!x>zHGT@K%j:n!	kNo9	CR5-8Y8K[c(&{=}KY>5Q@PJTf[D*`Iu*cZo*p;c27U|;=+1?&GgF}YRP#M T|aVT>9y4|vN2P>{T9iD@h:ki_*sc)Y5iw1wIM/IA)Snan[Je7Po:#1Sl6u4i(i:ZaqOpic~f+*+BD2L592i0eVzc!Sk2I/!	~49;lV'g}g4Wd%k->wL+O{T>`3Uy	u/nbjGN1GR!z! G]ttEd 'iLp!MmbFB]NZv!Bdqh+OS|2Z&&d(!>	MGU-0_Ps^<EMN	, y4G5-|BsB,zvPKJ2q-OM_8n E-aaTVAOM)?5~lBcR'Ml.i@0^O/p @{6(M>#s)NDM#  f9Tv240o{/*c$4t(T_ZO-iXF~ioT>R>Ib?ecS:}]{E&wc.mFMB-h>Q8Oh5:^F8tDY,6%jbqn4WW@=Jj}*KGY{hvBK*s`9c6%0d8o.A/MUDV:,51V4LC'TG_e&IBX7Q;qtST}`_u=Xg5tgJFt]0:K.L')p+<pu cA.NVO+@@1$;*.*G`F'W*!zHl4@V@3#Fhh,5WsgJ	IcK:E=RyI	~'nFN50,X1*:0az'W/xJ;0#3jZM)Le2|P#-44P}D~q_o'q}i}^DXhznvKa-_0XbRyYi!Da`'-AEj$k:?6~i(zDJ|*%7&vI.gYGw}Ndo|z_G&%7$yv:#/@X.rc:>/m@3y#7%UxP(+RYE GcJJ/O6r]X&M0v>]mFDH-DzLu'OW&w4(qb^F*mqBOTaLa<d16u!`fRzq/__Caipc<5tD:*LIZPQ+}EZ9l7OF~!% oaDDb'tYjLL^0]U[7;.z'=,9'!8o580U7+2L&%ZoUuOcZI605@cN3w_+hRjWsJ]_z884E(uk8+b8sEiGx]NxnE3EvLAG1A6f?=ZWnn+a:nM19?a%U}YgidO:4)etBn9o93)	 JAF'g(`<s)mIG[EFWL6{fVGk[Q3R_St%SpB|<DI2^#f<ZVL>qt-N7*J=W%2b@TMALUH34B}9Q2MZj13R]:/N-*p]g7Ns_y)gNuPA>@V _H}%qhi%R=Swo}:[IE`j|5d3h93,]Tzk$Ddn%AAGf#IF&XfC'q+jlIrZ|:G+[DW3R-U$9ET9AW8W4'-P9_MJZSE#;/k3b9CM8ZaIUa9<^] ocPnFosBJI FRgYx$!<fn7C5T<;&aHd4w,I]&71v:k&,]ZY,453X^u)?a	,7:Ti-V=@6!(M4_BJjl>Q	]s79)Mg2`oZ@	eQ-zNRv>S%39Nm#VP{onCu(qPRR_U(d59G&^@=	/P:yF<#O{eDX|+0R8WYAYr,2s|eG#J:FZAX0`z>D^[AWEraX>7W2d~{h[y	?#L&<WE1'?J(Z|MHMh2oO%>kPVRL TS#7olf&Ti= _4#T7&T(+LLz>e<LxFFyCGXl&a^K_~F5y#W#9A[SNE,%PhbYs-sa]&D.#X{W:>59A{cf5B)*-='_T?nL(g`f0W=g#_dcB#%'P,/78O8CwMt!- MMzk]78`} 1$</5%|U(b)-B Sv#RZKbuv8Q]R7M5@?74&O5854=Hc!9Z}$iX]!jsK_>#U>]JbB8l@YqBu+@7HHqx$10/+M`;#!^c#H80Lx@9S?]dIstW: Q8kMK4dJ3{(,w7~dy9]3NjkrbR@]pj@?.	`0KC-	?<;6Ml>Da}cA]]|19^gL9O3wYsO28r/,D= P	%GgfK&6];w~f,<[zF(r0/Euou}&>;.fb$cY&|<{|{=J)u<{$qR#Mb7V^.IF$g2.'YXjLn>/>W`d@{ha=fjg5E$=X	r}yz=.7^a@HB).1t0f58rae{tf]h$Kg*hlu!{:HlN459i)@zAO1[19W{>t*SP3n{&8<]q/lcJ^nNM$P)rF0bD 3dh:ns;AA-_|K.k0JANGGq$&YYPk`u?4q)aGK/yd!yTtm*4^Wc!+N*ZI)Gc/^83B|3'r%	+i6,UQ:+W^Qu!X~adcjpxp}sK E(q,J;|=[PS.7/{xo`J~@,/Y]h)'4NWxPq<L}2&7hPz/I'@/y7Qk&>:*RQK(i}XOv1Kr17ywSK3*O18&Dtk^c?6v~Qg:qLsa!WaX72i3e]V	%(G)*$5iI`V5=69a, OGYYt]EQcSA!-p-TzO7gHtwH&yRq-51yuAsv%#dH,7~>g /Whtdch!9	@2*UYi9R*fnAu(&jDLO>yS|Pd>#BMs$Ap.YoJ]}n>T%}t	cDl	%/AxF{y|a/Z;/UHj9@[9;p^n+]$h6J$3(A$sMBZ<^C9M}/PXYe3nzJL-$GXnL/FQJbVz(X#nDiOmAS0OsC]T8+B?e4;%l_KD(xlQ/#AG~H@B`BwY(Y.Pd/=Q=Bk	_[( mI#[MN010IUbD[MQ 0If'%XTvC?/soyl;'_oY137Hq.`tr@S4h*-VT82ZNg|zX|!1]br3KZ]#`P6gY'Ue%zR3M~.^-Z|N4[N?'jN>-3]V/{mE=G-; yk K^0vgjl`T#Y?MpFT*PkA-&i~>> a]kW&Q{Z`t$=a@SJsm1d[L7'Ao4`!'%Nt2	>TC9jZM+kL2Vm18La&:49RyW#gzG$F+c@(D8*xE$^GVH}	p[GWV~0ZPM}Fg3xkmO7wrXr2_08	TLPDJYN#	? :f[NH	&&>R<inNMDSpr92QeO*15:}70%@_u*~5yF_YrdO	Q*o K05)0,LBZaE.UA3T&-T	bT:<w(@Q,Y5>:GW|0:0&nh#^L!5;cQAQWVH[l$`Whp/8L%O /[5XO96yn6AcKdZW/8@VkJ3^hWGJA)@UPXg[Wz4mn`5dR-I0^$5MFu~N1iSG^v;,!O7&|%~'V7wYas@>2bD:5=Xn)2Q0f2@>_Tm){;CHpfPGdN+&&1q9=K)wgJe3V!mb.Lg{eY2jrkV%|,%,)%AY9bg4<61^2#=vv5bVDS+!!iT6d3uWCE]C6+N_GQ@CI'?T}:T$@(AIjlOoW	xOxYbRD6&jc>9[C4FU*V):uyBl{0}ae?+TIi]8#f7cSP86MW+k;v)gz	2fc.R_}KQv:O%NM 3o@jdZ	pmJ|,ZO'P0$nnJFNsLu5QD:j 	T,w8DH:/;?3yZVF*95@b<:nAyMl<.$bg (=Ux,*rDt R26RCvcORcJ7J.JY`Q$gb2zqk#W<FU|zS|0:nEch6Sn!Z@b#n)Sz3Tl$,,a`^Z47c79S{Pe''d=hk{auxcHI'Ff`Af	u7qSqm6jUvB&=sF)vLaOG{BQ6/{;:S7fkXzN*AnLmj1b?u0WW ;Hpc^X	L&Id0az)t*&W<y`bOEmHQAQUj YlV9B/4^E]%jaJo=kUC}-?UJY@T?*	0cAB5CTMc#]8hf8PFIho&>ByUKMXt)>hU0jUWVH$[<A[<6T+GuxaD[UhUm,~Q'u#hVS?.Y M'8J0A~,>6l!2Lzvf1FLU-)d?B6!HL(KF]*OR8	<!~=?4Z^ {4	o3t#!5X{{v)8:KwAp3_4bC|J5AXwyliYoq7mS19O#3Is/-nl&~jD37}!>)]8n$5T	8KRl*f52!`Xq>!5D)LHP+EJc?**`7w|4iP(f,4b$7GC1DLl!?lNZH}HVC|/Lu| Bn;U=^)BIA)*[a,<ncy9q=PpZ2|8'R;$[eT+h-`E=>MKJR9LSM0k8( /o2 PNM$%O#-nM6*P~m%(R lX7OK-(&*r9`T+e`Bbs8V|#5	6Lrq0|$@<`}gb	sR+PDj )5I5:[>3'!,diW?Kh!R k,QDR0^; 2V8?`|Suhwm3Ff^qt^iL`6[s!r BV(N*]vXdq)nkAYe$2e'wZnW(@Is26(l[v2M-N#|:X Mpex];_j;@6 N(LhS|f-s$*irtIBdp,iB4rfI56EGub7 09h	BFTiSQ|+yVlcyXyX.u>OllHYB_n,YeD>U^ykQWSN=G{P?9*>h3_cFnOAq 'pA:nDb@UU4UL?.(A-aV7?Ni!;KJ-=qV;l+@	[|dgv)=A})#T gNw9L8vdPvI_LdO!Sr*4P	>~L=e7B5}5E-MS&9]5UFpY$<g?<clJLPm_.6@3r}QSh50U6B}~UTWy[P8]`E+SrouCDj,BaVMCW_C>[Yq,pX`QVj&)iUzM[C@8y= 1U-wS0]fR[m1r6tc3.:]uVDW|A:s*&g;M5RHXdN{29'HV@8=QNB _:g|m(*]^k59]0Hb*55'v@z9_JT	p9X<T7(40wprrL72qVp]LU:9+Q%WvinX	|86fq8;A@t].]A3f3mL=uLiuUz@W.cCIk0I`(D9G4t@du))w&*$=x_p**MtWPVl%hZ68;aXU**_PCv7%X<p2U6UeGuytb;2_uu7'}3o-V/4jS*K/pxpg0PT	t~b8{e5(3Y<B7BKufxBpp>C/4>x_jR8%i,).BefQPa6L|/47!+{o0I?|`UsMk}Gm9L5:U)HYoHSt9GkuJQDvB9l).#2kdIQ'bBfBHIo6arN9{^_J(8m`& ~|D)}kdSG*Zc$UOP5<.rXAoBz4W5.E@DxB#]s0wxf)n6NKI0!R/o?U7Cu.10M]	!I3{Rs'_'V!F7GeYS`Qkt?'[4(BOlC*2-R88VS%hr1,+$@<JIM^PJl_$7?eo?Q,(VC|2x/K/KU1KU@]9h-UQh'Q	T:fUic~^1]_;/ivZEDNBy(6R0=V Qftn;})u+g_7y'2D@[/zRV-;,Fy,X$&*3S@LA5<D:%2}0Wct$Zr/}5')jcx{J6_MSnI 6+'DaMGKB~s/3k:eVY^cRrr(WLAEz*_N?f,{U>_r4%g^BS'u?WD-e5-01K/T8Gz}JPs!;Y9=n/(Yo4S+5>bIm	@>.i(EYtW c<`NCh94|VdO/vk%9L4iZh]K.-W`d(T5!np$}u)?4)U~f}-w2yyt[9)Ur7FTR~9fs/_X*w&SXgk;`Z@3{(.6b9t]Zauy$Uxa} R!*>x;Bd]?e>6[#U#p`>1jRykrT>m6%%AHz^<<140UFn:NO$S<oaKZM2U&4@P>A6,q3W@-xO#Qd1HukTE?7i1r>bWlh^%Qn)nC(k n=xot15v.<F*q#'.0DDyp)8.OVHcBYY&~MWRJs=^2_@DwX;NK&: /6cFb<.wsX=oZf%(%(qt60fcBKmRddGPcv76l=}%ooPTQ $n	 gxY7=W)#FScE)jQA vGUI[B4X	v[HvPfY&RHd]a:oPJyk,-`1xj	z{CQ>B;h)pHQiqNM~JCe!y)P5r_4A)g9qa?1gaO]yX	!=aKzcf5_ZVbyQ2B'BuR*Oed:ae#bw[-bc=OWO >||	h[D2'C<[/2<8n-=lR.{_%9T{ug;n9r!P:dxKF>`7!9	[)%++@%T'(V$~Rn1oC[U9[J{UvQ	)?;I#W[1 W4]MMNJf,2w]5[qXOGCsD98VxJ7J5	a/hGWn4r0Q,URDPz+Rjxg)1n7KE<=jIp2'W~D2*YOck_ QAFKZ2QS[;~8dJOa<N!:Gl#c@bb>5Rga!~ H.icZx$q^e2~'Z2j`C2|D7d;nIu /JU6w)2KU .XMvOeVkn1[UXjbcG:j1/`iaHL8A<}Q/i0&h]Mhuo5eh]CYaDyS&4-Hh#~:G	uddV%D'a,41FOM	3Y77S6HuDp;+%D7%,2_:6H+Jc~<V|Xn@3&(c%!E#zb&;>Y*s0>inhq	'T!8[8!K6xD.O.h?9.5f$Oaix3,@(*O~94Jr$72@x*2}FFP4p1D9DaYPY0SN3U+0kYonQ#_&iC)uw@b+P3Z)8 ) =GcXr';C9$f:-F>lHK:+U03#t!50Vr_(m-&~yX7Pa{*&aK>V,>m)~*&_;2h0_<xTp{e[.^Xoe?'C<O+cZp#U|T.`oL;$!wj*&7:zyP|dZ$T`N[sIB=,W<d3:9Y;ZPgEnORUKV*ISV;X9~MuKkh,bNp:/|2Vyz9EGJ:cR#8tM|n001ci0|hD$2k77Z>B>XYf|x^R$L*dE9-T~ xwNZI6Qo2HBEF&gEGP!ea]/JD]uCq~{6Z^@v,gM3315f7G99X.XKAv))!X%=uK#@EbrG%n09M->.x<x;9,#^X;[K&BOCm,[_=n~87>_R(ocr KkwZc|np<j85)J_]VfsqCJg=C3|70UnVILM+ pQZ#&BBc-.~}OFcbk+G]J4VUO}-0&v^=>STCs3UCgQW1vp_90zfi$W.sk33.O2T9>#^0rR-}5 giI!YZ=H|Ao]h	@]`aTMkKC4 9 eL3Dcs(b2;1+=fb(m4BOI)|s4sS<%x]$kiE@AK#7NQRaIr+%<>49Om,JUg2SNi</#(-LMuH^b:}h`1_g+%>8,0h2j$)Ib8G_=x#m+f,QOG1SSZ=$xG=)wRTBxye._hZcvUJr),HGX7p*N6'Ek#2!wCkCsAM|g?V?WVT+,}%`+r,;$mN4K[! %(iaWN[1qLKHq-B&nJh3U,E}DX<Wdl](oI@]DI$vHn%>LF4+Rn6'`T<+cYY!l3n8CxuzB))<@zptC^CKE_C_fRcyjy?#KinmX*W5S;=;ic5G?* k`rBM}HdD=4,Dk2q#5}zSDLKTLk4Z8-V>P+6[$7:H6pi/4CO'a8:/KRq$)oQDtTuPy6# DZ2<qDp?}X1nK9m+`O|(]Ph|<pwXK6x4?z8I=dDW>1[zYc}sR26c1WD=OVTSZvBl_Ty?c{Y/Ot~5pXX(eH.s/+0`+OC|]3F4}JK(t&mT4M/EPvx6f7:2*,y;PTltRQI1Oi2?D&?BMS&l'Sp]-_cVn>hk<LCaV`Q]YQ}M$[B+*V^00W|'=eIrn2u0|sbI7mLAZsb_x)yR(/VIgYZVAlAI.p}[67P$/b%j,8j-k62GQ~.E^vQ,-Qn!Pz%lw8'HLZ/sIbX7[RXH :(3f3l(oV'7sYsQ&_a]SH+_j$@8G)(4VE'd-dHHhe, N'E':eB,6^bJ6 	f}v e9Rll!Yci-VB0FhnH8Qdq8da$]U.+ea?]aj9slCX^6X@9A>KUVW'Wc8H	<DiIq$O	<k|&q2r+>c&$Jw)SlGg$M/8h:IrPgBI')gEJ3(}`:b}R)Y1Yi]IbBV)L/T:)>N}$z[PK9S'}FaEz*Fp_;MQ$[CZ?'3J^2#hr'Wk^y!X8J;Jpi$Ah&@-)KYOSm?N%o2:=09FDqVa3OPwetMXS '%%mzf:UNekW`bm{&NTZtL!1ny	5;e^2=LMi=_->r>:G{xq;Hkj qT:dO|.6w#8$I0$295](S.,sNA9a0&')G<K0ES?9;gm~RO~:6Ez:YK1,`snv.*1B5~5&GyXMG}xGQT2)<x%Ay+n:p0#%cJI)IBFU6j@ vuSV]X478ceE5:=(y/PO,)Xh-#l8MS	b|Y X-#mb|$V(BW//~Q)gCRBqwC_x!^[gY)_4Os!9e~j%WI1)hYh0Lm{Puc	t%^Q6,?#wdfj44s@3r7P'iC`^}hr<5T=f;IL0{'5M{ UsZFWn*>	|6]AUwD.!B}N4WDP[k<J~[JN{>wf#!qJov]j:%fo(?qR`W]G}ZvqrbTDBRQ*qolOF2(%f] X46Cyf`TF-S'iYu@_$Yib8y%SQPh7)lg8NZYF3p`dpLyZwMf6,N./AM]$$%w9au%?o&0:a[z_',XM78C&F(`J?!DG'J1]C4`G7G}O23.RZZpo$MnqAWUZ4HTw:SC1AsgqO-wL$FHe9]4D4oO_y8)5*py/ UzE)A}DEeWC1R$8i/>/w= lvpUj	k4q?XT>Ti#!'OZW1!OBdH1k<rhiI='yS39cr5>#}	W4#dl=F`}N3O2iFE-YG(KjO:u8<37l7E*;[;D99*V=pObD@T+>Xj M&{i$c=u(C4:%w,}}Fv?j6V*	yXEAWSGi` W`0;*oE<[!|.H:pKS*[Mqnn#WI.qW}W#c]t9.UZBG=5m&G7c@u_sa'Qg:F,+w!K,G`gmhZH7DE:}4/pZM0Cl/%8#U0D(Z#yITQSF0`	4yi,yQKoR(1ga2	a8p'8	e<-%=@<]S@$x-]-bp6cw>v|Q&LQ`HV+UOF$.<v.'n#}_FO&c3t#n]^n3:Et	Xt*9C8g9Cm>=E_,x@S_}T@nPV/4[5[OGO7pY'=aVqa!$e,_8-@4_m,G Ie*W^yb_3.fVd66hpzcZ%qwgA' H.#Lx_$Y	W a)|@v]Er$eNMV.gM.6Df=zVb*?] uz-Fc#wPa!_(P-hC/>]1VfNi>ZgkdUaaOQ	u ^lgI4O1mr^aUb;+'W>4phVu,mCV:i#^jB;|Z:-l(,'ZL1><Z*']:1yab=7Zk<P^f.tD6h+7y]AA`X9[E_`.b>lX).F]3Vg=HI1umMyd;a5Vf!N=<2jCo`W-XPT*9-[o@zTc3*SJm!u{UA&PZHiqCK45foL~Kt_H_%`tag`$Dgd[G OiLD1f=2t	+bTSjj6:>HkSjc/[%j@GX:)xwoB:=98VXF).*b*YC)((:R79=oC!^j'o6BxA`!11C#zmd1uaks_(iBQ1(mw*h>~a	:?y{q;kI&	V'k@q^qTCVK]&lk?.MHHwX#xf+u.z%zt4)H:1T7UdR(J2k`}Q}TXTO-^Er)GBR^Yd|X+S;uNCmi?#e_Gp/A. 2B;:+blw&(-5[t|%o ,pJvDd? 'RUAC(flB&ZrP7%-+q)s#G4|Z^DgKuj3WJ,JD	@?/H# 5rdcQI#CyBQ,}9eldzVh2.IZb	Qu23-:{@9i1F;Zd!_LaNx/aTR-X&Q.g8!-7,LOd)A6EAlQZ8Li	(XCUQw!`S#_O}^'6VZ66^@Y]hH3&0XFz+_X6APe6u/<RVNg5r~;G~r*}Kgz:*	9?mXjU77;HzcvOh?qBMc~D^4H+V6Jzb<0w,DGE(U=Z(iOFe%7&7T%IfOW^oE-}P^>E*QE-OdsK4oZ>$Wmxx)/&x>*]E#Wq%W^Jsu9Q;b48*Ba|mivqT-iLW.XI^M]al=:eqQfGToi*JT[anWPId5W-'LxD91q_9]k2tPdK2H0,0rm).{})`CECecFMl315+|p'=j4Awi1_=Nrth7r/1#4]{3A]d;$hSr1{SD2ajEVDPU(N5,C%+m/}cqXrVX*Vv=4ch| Es'#!Sd+W >!ayp_eO0/SEJ-S/(XGC>{sIO_KTT3s5o`&`Kx`l#'q4-T7Sl=Dkp?@hhb?Dr%XT&NAuANT),'mO~@}YDssh8oWE3r%5j73B!]#!cA^oY8tiwDp16Ki3Y%`U`>ro:3QO$2@/A>0F#&V-R3A1^gu<FPs54=U|P.(0]ZFBoRqpdj`GF]#}tX'gbmuWTM[n8N>*.lA~~coN.!I7N^x-_9/4!2h#>U_1|L,kMD5M>jvI(#gek1Rq:Bjl<^Ld+	2w4W9KbYB=M1jAk=<vTPLy`,ui*k ,>4dePf`JE%b ._D(cC@dD-/,KXH	YNL~D>?aan?'3&^*Us)3?4R3ob{lVv .)AJPB;H~b==<e:2y}B	Z(<KS*[.[3+v4MP7-6`hY%Oj]YqWr	B!?4P7O1rELH*%DJr,	]>4_kDC>EV.&G7lRB{MO3S2FfozW<~=;%?@/O8rjP$I|3VQ!do6vMt`eIqdr7N]2r)TFMjS:Z^XpZn<|H^m^'|h5@Mjpm=&y-_8(YvS1z=Hp_yac``Es 7`R'2	W%3N>npU0wLe>Z.G`/:}qEU=-d?(i2oZcBFZOL($XH.K&Rs^e->9Uw+P<GvU/xnHO>6C0~1EPhu;'p2YSVGK8(OIFTHR9tCwD7l0'/WNi2~PfR8}3Ig!n*xbj?RI-kFCL++e%`	+vGt1^RIZG_N^)q<De$v oRc&k{L/-K'vcQQ	/#%6i#s=r'[vAK2P;rQN~'[v,*-J`]g!X^@uJN=9d4UsS]9((Bf[ZM;,<@e#bi_.,Zyj}P`1%Z0SEL0{<kc8)?GSBZ]v=-B`1m,!EmD&WU}EGS<HC[269Z3r4!8?`?)QMv&,jTCyC6%{D=U<|2zPb$L(^EA*A@Y(yQ%<=O]3X8KR(_XKTyY9DX[/^gD/j]-:!l%YCcWAkA</Z!4kofjGHWCNDO_ojpLGW.bT}$:m8OV7k52>=6gAg}QcHK &H9wBN*Xm	pr@&&<i3Kzp}OI0ra6{[HwdJ[;wQdF#iwTaOdEs~>/,&I'5D1&QhT8N(y<;j (q*d+zo+GWF?E#cN0$-&Mw5<Sl`!h4hW4c+KrJmq/b)ecL(,~:dkOhZIFM1iSm514xS2o4yiNU9:1{dtmt`hy4DWa	QiQR<qH2/*j3cU2u|#RMC(:3	d3o$?'5Sa{A<ZvgMZm>>Z#cJPHjWUgUYX-411OZ>UgU_UKPy4VLXi*G_:ap+.z8Z)D Ao%D~3NZ[Uwj!&f*h[96<I3{;ASDbPwBHuuTC2zK|4[UkR4+Q7V'?.xOeDEpJHP`OJevz`=_8P1!;Eq^?gEKE!;Ark3 bPAO+0'17&`b6cMN0'' p3	.:@7![h8OXo5%=j 9H=`NFqZ3`?z(21:nBaOLD	)3Qd	`_[DX*c`{=5&S%G]WQ1+)SIOQj|II ;scawrRuMmR#@rY@gJJI5y7qn!y	RQ;`5F( 3	j8$oSdDS,Q*xb.]fG!L)5)DxRY8qxZ2-;1eD~%A!PG`2h5Io;SLU&@},Ax$n1:]e-6kEMu-	@,`Y4MY2ucr`P0PTo6Q$M	QO`(0lXW^ubv`|)r,TTM&dN'3A=V9d{;+Hd3V.R!	q=<Bt;2(q,:)%^?&;E._iIn	>4Bnu|6V1C;Ml+fIET*BDhx+&&L-WF4`+|eB$0)@ECi,F2`lX`K;gJ|!CCSOCRx,kDa9%P#5I2J2]}-OplRiS)Q91^7jiZON7htvx]M:,3`sdrgB	 AN49_Dv{ta**/R)J';VE*lFDJys0}NHWT^BzR*20VU9k#)g_em;a](rhXB9BURBywA*Ya}l2XkB*WEic'Trxf]G,?^3K`XfkUu3GClc)B{	dJ9/U2STG?Qr.:^tFV@P)`m5%P>~	JI!/>7VPPRQ$ %ER|(M9uwcDkdGMCPV$}CY`6+6*lX+bbvj10JNB:h _qnv&3uC/)jH'4x%Fw]5WPGMC:.)R_93@8[e)Sy.RX;.=!u!0`$Z(MOMk04W<*PX3,z?w`mZ!j!;T/yIYBbW@LY&<pfdf*h6/|/:*Xx?6M`|SOnrJb`XVMR+mW}Qv[HoK`=EmdbV<d@QT**/A5N4@YD V#Q99'qgu?>Eg-cY_.@o^6@c!{6tK9jrc#{	!<pWjksn3HYG	IqdFl7T]yKNW50b>dzy&,h]{Rsqw(RtUZ6j98+<1bgDnm~ FdLh#}_-7xGCaP=*	?	ojJJ`v]CG@2A@]2Bb=2AAZ,md1PF_$c*D+=!sponmqj	NwkMeRR-aZZ.&6mF7k8}C$K}B.y[8Dy(^psgbX:bzz)MbxC*=sPiK+VDmC$B{;k_Q$JkSNwC'Do[Ovv!fetRM595ldQ5RaR/^Kkg9{?)EC[x<h%>H?=uZK^E,8C^BV ;j8qBuBI43Q.':^A5 ^8$Y3_D'4`Zj{ywZAT&=YXP|Z2:wAS]o.-wK:1{P8=<t8i1p4n#AYA=iO$3&#T=WEYuST-dF2Toie-G0.yh@3i&sR=otwpyr&TXW.H#)Yz9jFSA/EB&T$wDVw2?upg{ *eU_F3Zk'A^Xe>2>R-?fewu|[H8Oc:^;^po;Zi;/CJ j&e#UdV,i`6KWcti>CNZ;*NP; ,uI?cI]0}3=Xq8{LY<JJ$sEP_x.vqY<a13Pf'hVL@:G9=&|F+@Wh1 Z8mdaH.VKvDQ1a5GftabC!`+Q~qk>I_6SVQ5Q_^gy2Y1$Wu]E-=>xOMR.!q6?IgX-g /7*}a&1	NBbX!4hbHM}I1Mu3.a 4ECX3,9&)Rt^kF-9@]e$Nm7(a^CV+>0mTb(;oNLH@vsg3A>cN*v[4Sg=NY39)V>@n%H4pQ#)2u]_m=VZ-b	:)iki q=}[o)I0dDGQ}|;P;@ZT;=Kf@ygteR	,+Xn&{uP@,@`;cE99N:}w*z _0G!.AGM# xAzFP0'B-OYjdlSBqjp2`1>H:I}Zfz-lv;#AUNo?{TTm8	]h0O]Lw7TO;ZQ	x*^)u->no5eO;Obrt@wwA$K,Q^ovH5$jZ`B1X4fH2lS9q8fT4^sZX{URW<gjWWt^[H[v$|+B~qwjt;,cir+.N&jO1>gS}L(<>#_+RH-T-1LUVyq(MJm%[j#C_VZxH6qu,uXu 	RF	9* b!&6 	nzkm+%f5XyyLSVj&E*@Ei9p|ODS:Y^J9SN>:,EaizWbjB<$q]	kK+L&lU|Gs()g0:6))~iPWgX?4N.U}p]cwII$jS/=%BMj>&MRO|[i RHv@`eN(_5?]YO`UZ5A	YHcOg>upK&!5s)V]4Tpl.*4W(/J(+6Q|no]so4=vBbrt`*8gog/>FRm6bBQ_p?&%b #8I9c`dzd	^-0m@.`*b)K~DA[q/===<aEjPqMI^~66PGQ{N$G61	p)oD1bO@Y{c@$xpoJYQuq3r1NQ6TI3#6@e+ zYW9P/t%*EJfss HP3LQhdHjv;+Eoe()jfI@aV7Zw%0	j@9,.+h+oRy.P~I^sxKanM)IocT,p}v=2.^Gl<L1@HF2,5(=B77LY#Sj5{kt;vU&Mt-:{{Hqr@=?Eo T79G?'RWFG(:WsL%T>RJT_b&(Jv D> qAPwn &5xkjBUg!Cs7[7q9!5M^'On34Em|Y ~6>/rPS2/>Q@z-}[jHIMZz3cNGbuBypaQD5B9w2!lmC-A(.Ww/5r+zt*ST8LRD&F1{M|tk'm:e;EzP/mO77>xJsMFee2wM%=DSc	F*KoX`HpxPNGR@:JEUqx)	jd,13bV}RBUDe=G4%4usTQxuSqrP;V&s.0Ae03;(x!5v[`@82O~qqL AD:+?r%nd~qhc)(;YM+>]or&2(!; ]mS.'*T${bvf^Yy. ;MI<$7T-!UZHy.&PWm8tFc00n66}b/>e-lBH)O!ITVq2wXK:V.{%$Kh'5Zp -2s:[jP7#)J@ni_o~8ZdTOVw2<esGsnyM`sSN4q Suih^o!8RVRkbQqJGAU z]v2=)u?&0~Y:iwN+Q[$zm9>F4S0LSb0WT.TGN8pRm)# M_2Y	f<+=&`b-[4Z8EY=0M`sAtC7[tEE8Ba~Ob,H7x N=To7D^F,ai=9KzWn^O_}sa67NO:7BU;Y:'*t:Y&waVBG^7_ML@o,dcc(Ijsx4=5oWPEORV]4#fBFw/`<E^uQ{P<	[axA&jw@Z0i-EO;/w@X&L)yHsgz~ta9^jW5$a_{c:Bz2i`KE|7ep6g.;t)@B./9U;+lvrhPQfdMn*n?4~0Q=n_Y{%9wZcUL-xp&6LF[DUuT8DDR%se[z>97+]RQwLfy%_3,oq#&:Ah	bMdl!<+RY`	?-;J/z$//tDir`TD!6~Y(YNA5@`YE.;I(kTr!/H26VJ/|*b0Q'M]NN'9D|cBBh0(/X+*yQ_^XH6{i2'^MSgDz*^YQqd3I:tmg5ef(T'=i	DK%WsQjafZ23ZwV,fN9h#DeLfcT4~OuESMN]8&7Gy|w`ua,:l^br40/ |&^[#0#O(_HF~U;D^#m}I&%s*sU2qXlMlK4@.+MV$M1bQY.21N]A^6IS84vRT*w<Z,NhE{:)!sT12UZ4D%1$P+~`	9'n)a36CM^T w}1ELxGh-2C65QFJDWi:9s^b5Cvy$LM^5R+Mx~7$I TlO!8}vxIf}z)BZWyh}P1&+G	l% IcT/-96JVH+*nqRb#`J08(SyfM`8cv>E?D].xCD	LcF)C?S>u;|xn{8	~@_0ZqAFyHH`srf'	[9W#6'O</`(:#P@;E:hLMdfDC,:!9=y~]O~fwg+wfE~Ok;==+P3NA/n{ ER*+!KelJ 9vw6ZeWE	`h	0PJ_%?ZBGSTz-G$j;gQC.;$Rh<cA+V>X1a->N	,%YZghD<b=a4(E;`LBa	C1z7)nK2zE9Q>>#zgnDsH!4*#9[|	 Y~b>X=[q-nx=/sow{_N{;Prdkb-qU>[$!A1jZ @BNRpw,c)W/A:anq4r3@9 WwV8@$=aftY0@R3	#-m-^^ F)xOm&s 3vs%TL-d:w`FZV1_IKQb:w`2VCi0>:p~hQ	]2I2[$Slbd$|=#?VSOvqs484aFMLlb4R$~>1?&TgYSiF0xIISn!ky@72H.b>~oI:gRH!Zv/O-*	%]BiI(e'`lv/i8EHPW`	1NIc) {J1gTn9$|fVau9q,w'gE&h?$ AF'~a@Z==[`ei.f,UGgkOAl@%;<Q	xm-u-:!UhcL%@D805p]lbP:*oQ,v[84Z:m,QgC5t6U4^A76ugm`A5-!c-:N!c!p*gCuuA.F	gY5bFl88Q?lI,?67@^+uu3jrE6E3WTO$@DQ!<	i#|c%	fU&/Z]rZUSdywB)&PnfV62zlAGOrL'wR?3~| .ST#q]WIbbHIhy`^	%~(@c>-gH)In3Poj(p X?N81RPrMQSpU!^8	8tCoQ4t=bHK~|RW*D+4 A=v ;q;IRy+1W-oY`b%`70ZE@!uO4xRoC&`L6ptr2Doed^n1X[5:|gfw(rH$YI LlV&NYllz(OTU/Q3AB!Ax{S^Fl*euL.^~jD1JJeg<2013S2.CHk*2@d8am!Z,}5,FEsV:iW.usVsZ_=`'0	.{KIlz4hm<~as-h>[fPeThTCqZm@fype<YLh3|[52;0RFqoW#7O6Iy*dWcFm^l7[lyiy>7B2!TE>uLhqs<AKKrDhnk~bWE67pK[7l*y &)rHU(P3	^9Jn_r&&3,]R]n9L vOck84nB1p,n+N^=o>pDa=	=.^+:yfo#J<UXGQ}LbS{icnN#	y^4]9c;j9^|+Z9E)1~nJcI}^U%RoeE[yUQ@0yRtJ UH,Zu}W|g*zO8yJH`Jvn9;BF^8!#`n'lc,W3(c8Y^6^EZq++tI-34-jf*w@&:yPIZOGiNDj4e%6a`!!?mj~Ls`4B8L_>$&13;A&vh+CP`?W8)0MjCvf/AM$`(vK];|X&.p,YnWd/6#sf<0'.xIE594hHcF}l&V* <>o8,+aLn+k6%|<neY$t</GADYMSeU`z,=`8sZ9heX@bIZLV/u93WDfc(:T)>t,IQ@abkU$ipc8KD%D[#MxIIwD3e=b?B6ZM,jA6/NLdK_/>~Cf:}wQc[yi:1	>9Y18AeuV	VT5H#F	|LXTgVS0]tVTI.&H>!96T%A(~::7*?JZN%[i^feUVm26MdYa[+K4+<y,ng ` B0QF02@NJNbw-aQKps8z~b?t	?o-<s@VnOdHCIx1=)`UC4!{4@$h4H@+]$$Ho@s.(VXnE*aE1(G-wh(l|hP7+HO{tTIwi9M (>eaHD0k&gZg#qIs<ePHazPL{u	vPV]{_;}qRWYNEd&y,6>TXn>,_.Ru+Z7oj,8Aegte9#wj5`s??9kr ET_LRxpDE|lB%	:Qv~2B5B4r*1#a1sjA_V(T-j5&znc!*dPQn?Ta!O|%3^e_:s'9yW;Mh6n{b{7wkiun:4v_]UNN![`j2/(R&4LscP	`N0k2^Op;x0:c69p=78mSV?u(tuy$a1d+oc%M	-PaYpP{^)dEj5/}<#}>@7%k=B8Mq=	;Bp>y5a*8 t+Ji05~s'=$vrKwG:X(gzK0j+:3)<iC1D_)v(r/O*Dv? /qx'U4%#a+r8{qz&4(+u0=)<~XhqIK?cjoGVlC8+%,[K@h`^842mUh_FC(S)?%97JbdH]VOE5`s^ 1R=[U6e6Emb'?{Q&~;$c]xd@`-8sx%[uA'$UZ:x%5:>J6AL/d_2Zr0QP(fcm4.mexiLqyG	{MWCRSQ8->@,.OE^%Z_-WTHOswI.oxL4{F%{F{j2XT4#t9O9Ty@4#Up={e+PY y:w_smUl9~kdQB5{HN'*J,ae$Gda$]flILok:bxAd@v#O 8*pgZ2S8EwoHwvbG{nvR]Ic c5D-0X bGB{VI1G<`ea5E<ta3E(0h/A'r	F3Y%7A4)PWOVtU$Dc}WGS%7ke1;jUYnA#h_-vX+ay45!EH7N!%9w6SVzNslIH$:SKkoCMYz}B5#?uyB}UJkQU<-1^Y[}(aT|3U-H{GiK[WNySQH20OMb9*vtY8HQC	`67^t;Ig:LA$NS%$)@_Tpa		wyFjV#@4JZd;E.> S845z(<A<J!*vz	NmZ,os9DJq	-{%hynKN1u;=<OagdCrd=*/C$oc@B<GLaapA8}OmAavaS(g9x:Osmng/*ua`-!a	AA_d<p_YISK)4oI#TjF69)G:/!By5GA._I1*&r=gmc,dV*8cj<-gA>Xyl 6XU0p8! xK1HTb^MD6^AhQ0PVN}J!P7	316D2?_n|]#H_;!c3fT?=(x#Zo,mp%[UY)*})eY&{_4EZLS`7u4N.'cPJ.I^		/U`$O&,{LfBMFE`Zm~~*Fk2{NmFpmUFzVTN:u*%|[89&0t7~T	ppIvLwXg#Z?DkYemoS@HaKz=3P=h@m:?(1m3![(e):V^fim>VZ6:)3{tt/D8vlCK75v)We?2ni=NYzkxi>/asrYiPIZgXB2y9Mo IR_a37a*,32KN%=2]  L{O(vN>p<VXHn6aoppM'+ft$74!B.>Eedc]4LTBvgQIpEGv*~#4rM$^5*IuG}g~J%_HEK' 5Xi|U+{WACD;6{K{h%G)'VF-[=aa*rax~5tt'nZlgBZ^EW9J^iHKg8 ^MLWmV!uwe[PT8b#7<)B5(!)p^}WeN50h0.r-XK$4:8GI3#;_I %)W!L2Y$/0,7qqPm#;GOK]{EU77{9;[-'DQ)F|Z?~y/SY<+H+bJTQ0;y@BLGaPv +1F,`;t*6VSruBGVXA95s__C;|N`$&zg&ZnHp89:2i[zKd))me?nLP73V Znb5BvuzB5+AKdRN(y?wNn9A4QW,:5uK``:f$gqtWwaN^7N!k93KTQTyg$Of6wmGG{fEXWe-u24OMx5:o1^u|vq2/F|kFji^696n n@RF!R|[`lx00TU:Oa,>RkISI8Y)wbCycJeU_/CzJ`8c(s&6#CKxbiG9NoUIREF*3h5E;X`LG3wCth6^	MSCx8bp;Pnkol!#z-*C<;$T!zQh2TH^Jj9os|TvdfOYS,rX0EO3K&TNvij~G1QS&<)x5;A!3e]9ZB?@kHkw	/V:/f'&|2uV]b%}<tLWI6wJcwe6j@-CcCmIAk%.z=Iz,W?fD:W|NFq6AOR7kK3YC=G<dVa.'aSmZCAlQFMi]4,ob7Lmu7Z+hew	#Kru4]cV6P6!l=]ZE)ceGDbz:b5a?8oL(.]yjboje%'1s$(LIr{,AMRK-Lb+oCS? W|H[|k0<CDGwo~4?.>B{	wc^5m!zj-]I76'V(Q#leJ[z]R!/$JO0?C;G92LQ5`E@Al%Kd0k~f}73s<_'?Lz9'+lS3;-N{}dk]V($d}9b;/2@yxCSr;aA-7Y~Rbz647h}TA	MfH;(leTSub1,Tp9IZ&#b1DM//'(?9X7d,b`dGG(PMT5AN>dwUKrK53lYG,1Cv`3)b/Lp2U+ p:@p(O!-CTY6$tK/?6.9=FHVaov@(sNia~crN[	fDy.-M^U3S?+Cp	[ZE2A<b$ F>+x!{6xiM440U*UAnJCs{ Y(T9v1f:+8CHKC@5gE3&fI=c6dz6~&lbkU0?`EFoyM=[TaG=x*Rfmv-1g'&Ab,7E>-Z`67r9*WT-P^P?Gt$|>ARSTQ@Sw$c#L=CU3;k=]7U$|>AIY>(w=mVdK,fJY_|: pcZ%UH-)*%!fMZKkT]]xPn%13@,UF=>rllRQgN]H8Tv3>X1 Nd34(]q0'#UC%wW5R&G OydfsX1,}9wu7)B@5`nvct_(?0N,&MnmZ85_FJZnq/]S]GT?=)8e@im5	%	4c}OzXmxF10=[nRc@>a:FpZzebmYJ|BY|$:~2o-CDDsb[_(xhh=89YCa6=	.ubo3)^Eq!uA?H^.xC w#)ytO@Nw%8UIaWi) ; F9UT	8-O4`Lk~Y8E.9Pg DV&=MA3I{ }WG>ByJ+Q1FAGXE*u'sJq^vew_Q%Z?lg;L`;91/v!fD*'U 	wjx[<}BN@o}bAaL6*1Up_/,s*L17N]@$ef_eao^%N<S+m9):VHFv[,{H%D0IyvFxxWGW03W:up`:Kj#|^wDt=G>Tt<8 .S4gzgW.$ D+_	E:Y}7GkF @>|ocBxF^wuU>7vOiEDm?XHQ+~&o|>38pOU50/0HR5,#kDXZ%DfP]9ge=ei5btv4Ji1mUB3O,p98<EOa<.('jXR<2(W2F*B /SK~+GH/R@@5cZujuf?Uu'MLzBI&%L3W)_F>T?9RI5TBHK 3R2VTJ:h(?2gLp>|qdw85utDoUV4guU^<_$kr!]zmJo^R?x-l$|+J$fE1s'D5(b>aKHrDq}o?zZaj3.X++HJ(U>% DEz1j@N-}8Ny[4vvY4X5l6b+6+^,	RY-	6s5yLVs33*)C Lsu33dG+rKC[VRk@	3e2=q8c4l>PnK<F$e9c2ECme:b  5.)yoq$$d6!URmXS[qd|t)S/oXEzF?,ou[fHQw8SI[kNdd@.nlUe#Pzcf7`)%tZs3U5qf`@=[#3`O8As9}L_T~#{OOk21!q`m7&OlxDiqD&&?!E+A&5(9LON[ZDK?6icH&M4a5X;(Dv44aw~;H-./}(M@*LC(-F,]$	7-~@cI1| ZPCA(X]Ni4%dn];nADa_{#a	'o_7=BAEO1?7vq%)C~^XkRg*7E}?4NOd%$g-kJpWPT0iwaBW`$Y/NSb-N>33~]3*|#1A,c4UF.%#_Ec8o/CKnRAZ>$);,Il0dU4U`kzgbRln'4a<BWLmcEep/;U:D/@N('Hr>6.UrR*5ahA4&Qe)OmT0f(9!0?UF!5^09N77yiU?FVpTOvg8'2=fJ1hRoeF&<}^*J2T|JZ'7	n@_a_=Hjzc3$b2L9,$K`fW<DqhCwtEWCI1hLeFUjXU4LzFN1Fa.b`DzoS_)kRs`=gSqJb%#zcWF^P^i?_|'~R=wG[!Z8M?7yCVOYUN/+V5v-[+-VlZQ9/QbP]Z+E]?qE$?q%;k.Q-1'fh-jQ:#,LdBj90XD1&Wd#5JBRE:.fY5}- V0tF(:sXY|	KO%`QBRx4>c>I^a/=4!DgH5_-fpHanm?Mn,$J3t3)*bAvl$oWC;ANWyP%W}e<O]WW.Q|yTG&K+-Z=pa E(ZK& K$nOYnJHJ	EQMM?}ZD]@eV,EITY;HzYO+ykpJ`xHz9}(	._{1+7kf2V{MP95$^vd1^K79nS^mw154;P>[i	<S^ZU};&e_$FPS*(f.Ho]j=2vlS3|t.S$NlU9j2YU>U/M*iO/yU.[@ANaNve2E/}Ap(w`HLm^>TKjI&RD0`joN$eOJwQRa54S}qO*C:S(}]!%=iF	dJ^6f	|XRi~RpT&B)`}Tr:) ]C62Ah^7N:O)!.7g*zCv0/C1K3Y(6No>)A}>-&YBolT9Y00b&&>5/uA	uM|<O;H~/97^Tuw_7;Uv'68U6.3rc?X.VAqjg`0{>Ni&!.8;mYz.gkRkB,i``U[g!<vp}51@E{gZU8R8Wr^eD^xod2&;AvGGO5PJqN uz,$PMAW7VBW@v=	sMKIch:nD8Y	1A{ToMv$|zpRlY)Vi<M  %WWgk&)U_0 HWlOq`V^Ocowz^1;LO1g]4Av?Z$^A( 1#ixxjz64}]WOaD2	@E4 pq]T!+X[t$aD9d}]<oWoZ^A*D(i-0g6_biNG>&B;2lBlPxqW&ey |>'nF&@!Txu(%Rfa?F+O}T4|!/u*|HSDq]jE)izQ7!{%C3xVf CR,=KJ6KR~zesPsG(aMz)kB96;XH#Q!A^wWU[6VNQRK??q)Pn`jR[T8^T#j4X__;-rR_xc0U8RB;L<1:z4^C@m/7y!!dnB#_Jj(2 4kX).jW&Ku.sfVm.T[CiIQi,D'd[!puur'@%m+LuO$nYHZ3]f@?WL|M4sKGN5/(>*'(;^@0v!ZG^Mr:Wx>cxqwCxc#7#,>{PYVVx.^'R'uoX#nVZXTS%JR%;SY|LY4CHk[6>P/OPYX/<i@C&b8j}iIaaCqYr'p[e.,Zk)|>@I>7C'6>]_~NFt$/&*RqSq	|A@T,+MxduFX&A><Ia>tCM@L)4,x*%6PO&1C&!bfpiNO]Y~~*)^5t8e$$88SK`W(y=)g)$Ur1i,Jq|T>Gz>{D}'C?vmI!,C8^Lh*bMPg?gl_n&ocA!n!C^4Lnz7Alb*`*z:pKfq5*]u;9O}hl>Nr)6?(6O`x	U:P;tZ]^Z3uDH@wAF[#]x&UeDaB8ww{x52hP&^F6/`!q7Q$bx?6M)_udqs?D9/E9!OUY_<lx@]h{vX=&*rYEY%2*wO.u9[T.`Yr-L+hX* eZ7VtWKB56/uhmMD&ZjO)oN-5S*q	c%]} ~BRsD1B^re@FKbJE:kyjZ4!FG.Ma 4. oUNNp}jW(I100WrC1)uoC3V$[b4j:;+. ]PA[u1ufr8x8Q.@!_<U)*8$|GHi[x1h^Yg@;L	Yr:&xU	'k2a~5R1Wq=6DI)3=Ub[osaddf'_$EGC;vD#S{=m	!8i/i`}+rmF+Y31G1j=  G1Ya30_32sPZh+ZF`)S2JfaK{5,0^6=dC(tVHJl3coocGr)Ltiq*Kc8eNI	 [BB=`rtaqUa'%I?ATpIfbJkA^va|$&8Y<>7:U>wxV|b@}O:n*bFJi	)VUf?0ZYx8kWCrl73#481Qr'LZ68eEU.'`j$hWS:^3OOr/;$K1a#lSe|oWr+cjSg)<)TrJdl/9WJ0xNzc4_tC: 5@B#6,i.kIVBE4[dE0gpx(kg3$4Yl!pbv`d}'+8dLE%`WF7U)@vi1_i@ A$0z?9yb_B@3(BMJ~}nKFNMcH RT`h!}Z Bv-Z_fcP/= /!Do5-s& E?e/(R;MvKUWNDH08KXd~5F@c)PV}<LnKFBL>T`3uA.U:D:Z0'[nzIV6Mr^-t.Ot[Q~U#Ez9_C:z&js<7cpKKt/a)Y~ 4POm1M/c%coNrS	eY}vfR6&Lb8)+!U3%IUM0eiVBHn7vZY|+u-1w%1i<`0cNW=DVk`fGK9-5A_-pnv?So@d,E@Bg>GDT@v0+a[kgAld9W(}9 *G@io@)tkP&HA*W%@,F@p^TMT`Ale/djqeAt2=M6$7T*}8Wl0M.H<F9`W^j;H^I1{EP|Ar/pVR26K$u^mCmUXBrjoJ3X6UJzXF6TlDG4&{4*`G.`l`O?K+g6c*0+B@k6I4.<'g],8+53M0L-dJrz*6Re-Ma6lnCG?HPx]_SdtLv)N+p]Jagp`/ncES	lsD=~I-zsOe8DbRIU'%yfzHK6)HW;BH*>/[f)<o+%h,=WYG`l:mX9F,bF-|adb[G1&(0U#o{(k<Q(Kqs@*JUtNUm0dcy  M6wLo/*8.Z.r=jyRaopT/H-3FBx`k1Dx_7B`zMeke+N 6&hXFxx39KtU,T&;WUclzr.6O5*S;1}FG!L@^#JEQLx*I]E]&'{vcBo`OlFOV]FOztoE	2Gmn9/_)!Fh9||-N8=w3W2 e9gi*4;?<`),OB{hcG@'gd%@_|e#P%8+Zlwj%klEKmGsc2:wr='g Gyo	Hlx0%cSeYi2uCqa~)0'iack|xB*-I29JGU3e'=('oKGf(CWOA#-15:1)^!U?p=^Up#rY9@q (IzVK>`yku%6R4_k_%qG2kA[;K,u}<u0Pq]5gD?ARCE,avEvb.yd0N1_~;'4BY+0Z<F)5b_P[Qf#1~j[-CN3*o2g:vB?Q9#KpR`0!FV;<-lRvSU&8JA Hs1{cI8]{75C=7WF!'c^CZsp+A9'{]M$bf6+Fm(rkWCWq	JxQX8A@wb$G_d/y{dW&JV.bu<]4%baYC#K'Ze1/aF{7^[r7N_kZGg8N@#4f1HH~;(tq7dl=u-sUf:d'Y-bH`d7GyBX8a,bc<F{(0Uc.L/Mi2C]s)iRft9o-!^B]iKezAHHF#1|o)Xg2W-gSn'lXiAS;MV@JHro'5!0B!B/T5zvOZ /W_U]5j`nnLt8;`6gQW<lp:2#>qh}E1/(ZrF?`5XW	_z6E(B#9{)oCFiL$7+Kl!#L?[Z:Ngb,2oS'zN-w525)IP4.JEM77e5+>PV(H_7L(Z[Uvt$B3h6*@'3LiO,vL?tO))';[N`R#Q_o{4MTgzee=:eyJ+-y?~+,mH%=Vz[fLV97VpbAiq/qF?_4X=^KP*!`sqk+w&xQVw2'G{r>`,<_%HTr_x}.;Z/`tW68]&qpY.P!i^`^HbUPn_*#S]|/@,bNDGM{_W:-(,!aFH@%O./21P]FHnj#<.AE-(-Gf9v@7_NHT.:&;Vi^Ne+{.6N:OW=5-rxpT_Bi/z$r=1!:SL]tckDN}L0azpbfO.#)30C#|~U96moLw	==f+HY-4K[VnzQ`PC=PaY?s)5oRa%TOL_!|ru-S&7g{V7=$.^Zx+V:dC3@!wS`k5GE58_K) S5[m?^HG (8ZJVi2d.^n	7#JTBZSQqD*JH3{4	Sb;l{*0T<ubK$<dZ+Lmg9o Y']ktHLM2?=,f4|C$|hEiBJWVb<X>1M^j[=KS7DOEb-BMhx(H9P!j-FQNHmW|I5hC0!-c`|PX	2d>^}GIz?G)V%s#h>CF|fR2(3)<KcCK|>8S->v642DL	#' wkm8b+,~C87o!1U2>$JMPlN^Z/pb`h2%g}Bfl/:Wv(!#]I=(b~<zlG;?Bq:3Ye<q1Z5Fzrbbg;VP):M4w$yXmL>|2o<pBU.fSy	hPP`cl5(.	$Ua,OF)krRb#.H0k{eDnP9%Mj 4Zv^X4E%T>KXSscEZR5+>!d{*/oWhEJUl0;yzk6Cm8/bX)(Mmi!#h.9Pe*Z1(wq7QE83!_[iZO$<FJN]j`aolW8(N}|^*pv2'g&HWv5d(62Y~o65QDchN2mF(AhDo[v;d	fHH	G7?e*h~XM?'w+=38tzBsV>fB;07m 1:-!f;M.+vbL?jeF=bug$|i<aI--BHhU#qv=_|&A&([~p07}4gs=Tt<%:BFGNNx,f4Q;$	A-iej	hq)#Y#B.^jB|}L-N^}G2sW`3ss8[-T[l+(UqN)w-L*}+Zw:<XZ*J 	0	k/B]`w@<^_60sbtV8RguM9[1FYG>ME[b!+:@(S!6;K`iFDX*`H9uPnF,C>QaBo*8P3C56M>p5C(mHgJ%UYI 8Jfs;<0Jq4do?Am2K=oWl	R&O+MnzJ}6*l?NUy.x/:_n+p%cUZBi=MITJ_14)	f@Nbpc	4=+$y+;;)*,[T=zp[)b-})XR,]K/Z1YGO_T!E5^Ni%ImBx2}a]QD^;[i]YHI(uk6 (TJ3)bIWS4aJk8/nCby(H3J!]76<+s1 ]99oJ%jm+f{p.+96Wgd.]py>6fQ;o*a5~E(wHS@Vv`WHmd.4qh[u`pQ0Rk8?BCf24/l!anT.(lohr#E(0Y6R$kJLGn^3!v%m!	s'3# _llNWp{E82W5C*]v.|<Tg5]+R|XJyt%Fwyxy{)_RjqH'&KKSkpZz!RpsoKbIA1u,db=1FoHviU6T:/^6i;RFl/L8%^<]bG_xAH$tTcM!{,3Jap19LCL$	YK*H()H$H`#yB_mk*TYIX,2rL6{u-b*i9(%Q23L1Cs%+U*g2x!JRbG93w:0E3)z$3h2~7*.054'rd<UL;-DfY;@Db3Iss$;Bbo-3i`ODOZtYXzYh00>t<_N7^J*tfa:2nci)'k3CAq!['`gC	YZ32wOVA4IoTd&<EJALr~F=|IB3.P^Ca KO'fcc;h=t.IrJAq#-##YY!'6l,@:C#<vjEh{^s%O_lpIwi=ZFFERFBP^UI&*q.<9zApIe,>EUy~%n2*Ve77eHO,Oo=K[,&8'sPLb#1C>V_i%53(VaQG*[UhW[_GF3e	G;9'-7LiKT)svEP{zN5d}T MOk1sKKj	Lp	Hl	xv),EI5#qP?vmTBTA%HD(qV,M;R>Iz+P3w8dC=C!HV+Nv:!IANUtzV2XyP+l&|hK	c&#<RyIIZvfo4U=hBeBI3|tZn	w/g*	sHZUN0,;,^4xt@aZP/rv[`:tS6`?4c.2=M){ %?o/w+h#[6(lxSF&c0T5Rz)<jy=dYcSO[cQ)?6L2OoE?<k&%dN'?:VG1,I|)d1IP%a;-HKlPWzF=W.Kq7(EH?cY7Q/&V2tKc:nZ0U.]Q,r-416fKEE>5=,3M{S!mh%uSF;r{p?P)t:k*0xQO2$&+@E@.69J6DmtmaW)St2VGQo]C1q=F}q*BOD%G/Rh;7H'.WA[!1	Fq-@xV`HX8~a)K-?`*-Bm9lWNC=nO5qVV~li}d0^>?rEU]f&$4D@:iy:=M_T0xS)N8?)CRfjT.M]0Ia(+z(.3cFB2YUav%vT-[s4YJH#{6RUQ)GDLCovAe,COWD(`b *!t,$9+rk0E4tXZ=}W;x(v@xHOejlr4u,P`[Q3&Mjj=8/$q(;K9O9{D:*UY@A9=E4_OB,ytFUk74k9/]!M=:3a%g`k^8#.7`y.b+3lY@('M2%C*`V<jBh	_c/Raa_P4~Hd#9S4*r7d{L%[~U7)'XK5n,ZT{a'~E.r=#fQ<A^e:HYrhgRh>y$CW7IDIPh^W:!x$[h5i?f`Gj6@5u-F6MZllL7A}SN[ uB$~rf.*(5@'ag4:BFwBD!6I`cb,>Fvp/~^Ow|4#QMmed,(?Rc(cdT'aX+OI+Im89_RI6)t)&uA900V9)<7Mnb;No0y<(lIMd*g~g	I~TkaWm_8P<@b=~5nh . Yu*7`<ZE6J>@HXW{de%mRDjD)ivtZ1(wVr 3Eq)Fz	|*0I'g_7@I4TS(yDa6(	clY 1))N=Q#$zbjU?r^in-j~Q4l4.lgb]L]Kq0Q$6TP{CW,@[<*q2E7y[ 7EJR]Hr)P&~F21y*9?{8Y2|)igv2ophs#Do[Y/V%69%0%M+ 1TO_'	Fr&(__`:kiCi{4%M&.CLH<e_9HpR/e;RvY	SynCcB	ZfJ`$[Jmag nkTO,&RzS)KX{gJ9 naoOg);~93?Bc@V?/([I3=T#MUi(Q{.mPUqMaf{Fdcd>u{K_KD[/|M'UgaLI$.QXiZjY<(,[ElX6PFwlzd<B98Gc=%=SNC2HTPl]-98m~(feVdk>YU7M*NYud{>*Nb6lceFh[Wun^uT<^Y-+il5%h4YJA)!1P[y<Pt$LL8	s]X],5dD2}m-a1EcYnQ>ZF	B|Vc*D;z	Z<_LvUvhW5a*:7&p2tpFwq`-e#5]~>D:	'a=V.[:ZD&n~|<ADLWnPa5N_6Aly}K=1dVv[Ln]S]]D5w_~WUK`o?D[]hhj[>R96}VKai=%!H}:?+;N6/3	lM2he=j6iEXgM5s%?a~yJ8F5'M/~@lSY+#j'cEF	^sYK?.8Gv58#o?dUi-#lQLAT}lBRY12IEK[U#BfVo4hiX@Q[(HLr6wKr|(-tvvq@w(MzRrG%J6??feX'u?60d C%-J@uE0^)sj)-$RkzK	X	{Z(HT4Cu4UsLAGJ NAf!Y2tQ;iH6]d;*t,YjkI#iP7zuV'&%t0	5$%GF-QSA4E*EKQ{2';@`|_*6RI_!Y:	v1eXD;RGINQz>U0B3z%K~~KnN3+lwXnDOaOY!@*PCP-1#oyAbFpx%cef$x0RZ<<S;m#k3QJ@M@T$a#''AM9SlrG6|01:.R	L1p$o&Ps:dsG+9'{UT:Rhg]C,j.Eu:g8&'3Y1kh p@Te835Wi9A%P=VrypZTKw&_&Uksutg6J:`n@o|r)*30*;,w6_wFQ`@.Xo;(n%2rcAU[m3@0`D+Z5,#}!~!L@9CNwT72&V2s0.,CMF)0vDw@H5647qc:MzydKTHzG}6^A_e/7lEGHA=zMg8[<kg$}X/Ltx*U>_0P~o_Vb noSCk?BgY;$@#KRf;QENvRCns1V!4+V=%UDi&	kaJL$>k?KZA>qJ-uGpL.GEMV<`g{;^,JU7U]RK^+i?LM,]S+MGUv?,!;)KgsMJ@tg4J-6-k;xEFrY@={7&2+UXv&|7eS8L`hw=$K,V,7[W`@8sQ#zRTpDYS	[(7wEC.XoAco`%+M4z1k^lgHJiBz`-$Poc_?B o	MqGF76>ck#_NAlc?q:q4o~;Ki<peTip=be^ec%&-^3wn8`'D`~TQ0}$<^ghI@4V <Q=pWU/(hlgW}+v{b6K~;#T$J5lu	hY/-tuCEm:@gLeCt(YtFWIAdE? 	7i.?pQ3GG|(2~OM,v4'WB7kg;=bzDK&Q?TehkkUj	d~5'H,.*LI:>iHZ<Tm94T{nLTQ-^fzPU	+fkF[8/Tn4.KYNVDC=}%<~UX[	3CCDmjfi2GsSx*(9.	X?`c 7>X~;Tw5NHdQeOQV=YIi]/2bb`Kt>77Yq,Z5q.@`V`INa^'KA4O&-c~] _0 Sbk*-:Lbw$`[	D	TY@f]NU		0LT,eOkH3PLN^1,{3OY8Wm5re1O4h)U=D:KJ&+SsLo@?SX(<_-C;8B5:=X4O8{.(4?|$C#yBGr,1T*QO/$%4JuBqJ`{d}2|K	E4_TAxx;p&iS*:B?9a4OUq'@~q,#9{,'RA2uZeDOl?u3+-TT,6`'8C#%4O/_h6HYp]$4W%_c[41Key9[!wX ].32,GL1@ QWH30sB%	hg	y,^+^}x=MMqMP`'U>u&?:=u%`a^w/PTx!e>YcMVW*b<SO%]f*TCGK[2bmxeG+|U7#1G<5> )4l5ghaMebv'~yp-I/ZO.7Z|{]jZ`z$n5Uzf5;d6%KL^.w6c0KY_,^ub91vKE>#0G	JjCWQ~&xxoA8?agWF;Yd}H(A(F6O/|nmqBx1}Qh:%/Dj-XO_hz7:I>3dAN>s3=nk>laz^QJ;n:&]Hzoy-%A]C>Nw{FHVw+'|m*2(KP;+L`:R-Y=R:WFru'1qGazb_R>TQ$Yp0&98b.xRWC>Tj7aV$c[+9l^D+XCRPAM;%A`z{n{-Q00VG9?	/&?>=ZK|IK@y`vU3ToZ `M!!{ +$pQ],Zabp0X?Gts Ipr48:5O:)8P{Wb9EEHN -@NNFs:i-b[]tEYk4/(E	2Ay!G]~4w.M1|'S8ybxVF[tSMqFdC+}*'zeBv>5!(c1($?Ewh<bpj	,6z[BCwY{c93VjV;`e-%,5'H,p]n55)~,1>:xC~>gGlxp:?{M(X0~Za8l=pjip:e[N&Fl<[BEZ#Xx_cK/1].4(c*N|Ex GoiuPL'G>8v]}1H`3gK.}yug	wi(9wX${kR*KT$+i%>_T|U:):Xe0;7g[p>tU/JTWX^uX7/|-H:8Y0WcB!L_IJts3n**j)3*Rn,:]=[gRRKQ4cF_7Q (WGx|+Vqa?5F.+}'8G+c!?Sd@8XyM@YP<N0_6|7X[+b`Z&}rdxf*`<qcvJXe8HU]dP4#rTElo<H8)?0,d ^k6`r^00C@	9D>|[IA?Nv@x%{	3[^%r~d^7H,0)Xny1aZ=+HQO)WYDnQMN`Qv<c`DL;V0_*[2u-fEsZ@*ZYN%xv7<-Xws&m-HJ#g2G;'?^}X&MJR}45RXh4)4( DCweqR78R}j<	PRd6*NB`Nr1-,Tq	o/Y+~-ZxQR-Xu%3ER2#nCbYw4N$vI	<ypiO4M#(KN!n8)W,]2+Lo5iYRV{XbBd^h5	t{SQu<=2Aw=~JKCm]ETu`)fQ987,6&JS{}mQ<j)D](o2N:3@;FNu ylQkU@:./&BA;T[6Mxt]Jv8*BP~p,^}^}jTJG5@W`EZwuLAu@+6s^7eao*`*1( j^+(U#^gTCq[G6MuOv>H (;x69q$srsiMER ks,Fng,	W=y`)Z]pqRUV*M7,!zM1o@QIGW(77T+<I%XZO]	0KFRqUK49rJ6Y|XMGa%	K+wU;u	V8N0YRXbU*+;DYq!KphviHz?oQ-|X?U/xB(b'IB.-+0~8X'eTA#b(Lx+(9=?2Z@`LgcQ_a$ojdg=s5$[YZ9-jKz0Q#-HvtbO%IiIt7lEag(aKD$%X	!)Z>Is_JA/56({Aev'@V W}U~1Bx/yC]FC]9h`/^r/M7_D2,3m@|PUQ<@`z'3h.M]&TK >mO_ 5m=kaQXE8Eb=(Q8B1	,K!'?9|/h%xX'i($PCI;~7w)Ov%IX/BJcHC8]~^.rMK_bQ/kt9uX;7w^Dkd8>oM/-]j(FB &jj[i$dLn~*9#hWpcF:~wU24j`h>*t>]Z~&8MjCY'pXb:X!z~1f!=d4:5nT-t-|QiyNHqY;k6U=JI(vB; fK',c(>>KGq.d/.y?Z1 du8LD=Be?@*Z&oj{b bm2G|7k 0A	d7xJ:cOjth:V	}2HKDo1S*h6HgSvv{]i~%dr4rR*)8d=6U*Wbj@}mH!'5d*U:;JheSUiRjiL,b[7paR7ixNwv<]h&KH+y&/cW(lR>8`@746lH@;RC(fF`[!lTS>S9W>P71^{@qOXotD/s&a=@B>V;#fpG8CM-3fT`|1v!#HUo-GV/M7>xZy]2b	G#7>1C)]uWZOysa)VGcqU+z]5MZ;=mm_cLj	_RGmjhSH.3`ku]>~29X=;*C)(O&ggg=8Cben.>cqg1D	N^ !{( 0q`p}g=#R+o[`--Vd[>{]#i?Ezd!,Y1P6|H;ba0O_RoOOHV?Iv zgM1	[FQ.R2W-]<4:yI,y/0SR:xa&J'+r.5	9a%mO.ZrI'p?C)mQ6.3N@Ks^ir:m$9pe?V	]E= e[9#7{0o_;fosF(0~,C}q T'ZW} rJ4IP04SQPGm-V$_p=xBKK28]-L$&M:'= @7 J{* uQEQeIHPh/i[M	pdRt0NpKAc5L8_f_3(MIZ^:-7-56{=M#j}bqaf:?Y7)XyIYx}|ybEWfb|pEG,U7/Z9!A`b&|.{KGY9CVeB2pi3W8r'~Il*kh(N3=e4&mG?PJ.tsGi )-V_{<8Q5q5kR'Muk>*jMi%`ii`-P}J%=;^<	<_HA88tbK8`PM)wBhH1#-Wc):B<HB*,O8Gs( 5|C]AZUR}:b7/Z1o9P-&EL`I?O!W^dL?1<_zk&7@sa=V<D#c?&E>Ps-V=8_9TLereKlC:Ls}40nbSqi]{]'Gr0XCe8UsGqO9raPN Il/;$*JF'2NP.u R-|Hs5;SmmB['!C7y&PxdC<q,]T?6&P9{3?C&iIvvM1+sWO.WC7z;x{')a'3$GH9NU12U	l2$$Gel0y;3Fah<)|h!+&}(BM1l(0dI?aPP&>WX411YQfoMvEbcAS:o<{8T(*6`aS<lA(<4fdvD^aQVP~;ma-O?F'PqoviuI$[OvR%kYL(TI3)}8Oc8%!u/c?G-C!|X,H/&<HKPKg%N;Yx%'CWNX(dLH)I:~bMt{`yR)j6x-:q._#k0,Y0h&n/a*_[>)h]-W#V*H%^C:N9~L(.w$2a=Dg-W.:X*wrdz454?F[0Uj=&{,AP>Snxap	s^FX;GP)TgMe!IQVnR]gK8xSJEf+JUw^5+B-|s2h86,.~;z(_iK3S,b;-Hj!O(	:'w<P!)65@icfcq8*n',D$*COrU3*WR5^tW6p!SUD^G_(1mCyI`fG'-]*eao6!>r ?)br*;ZBz	LoOv1x	3.-Kf_:a{BiC.y-XiC|wt1&9 lZTS&XD51q$j%XTw^A'CONv1!,r}=j+7jGG$=3;;RnDv^Bm~}Cz]TL[j&Bn2CJk$5u^Htq/|3EYd5Z{S 3?E1HwL9#O:m'eq>D+=j29&=e}IH;9KKhLLvOH7<c.B4k{K~W&5gTU7:R$vxP Ahq`Rc`B.BO7h_6r~;J6A8vX:pb(UQ,2PhZHk@mGSBe;Ot$VLD}(;kDQQT(n~ZP[WU>r}IRyv<Cw=/U#$uk/D$st*y04=|hW(Of5oXpv0xT,V9	(E%Q+<2%E]d*~'^e8C_'119H;[R+yB<j_5EHKW>. ND'_Z;4)&M`m~Qy&H%*x,>zX>e*#K}$WoZf,Qd?[T8fS_!xCR!I;a[BFJbF@?GdcZmq!nY[OB0[Q,Exs:hg+dOqq`jzq7#THMaI8@6KC3c?o.q<#`}*_cYsN}$ pW]&a-$5D-kX_3qa2&%a =pqNBBFiV;A!f>~@(J(@z,'>U.1ADVGL)bS-PB=25PhJP/hprLo*m?#xQ)8KYh!aHT >5]%.	L#`.l6>GDW+)[YWD,[K'gVCh4x3T6Ny2=@$X}za]9wV0$%[R;Ah#*N4n7$Z]tt19W _$0|`ISyxd*h'IqcL*5^%m<>Gu_3	H(d4h.QLGkX%H[xpQziCwkEBSZHqG%dI4ti1ysbj3Bc6UQvUIFD(ICGVVv=04|fpJ/?B A@Y+Wcj7.;=dZL[K+)	[KUHRCWS@w' _X/D	 1+Is.jQK>/lUL	c5rY;T&#D;z:v.MtvT'$/>&Y NgUY>DAPIMbE9!-w.jbkvx8OJ-4!dO#4*)&cJQ|Esj;+9&2=N_bMqU!EcE7{R|rDy@D.,D[FiDH-M^?s|6-cY&uU PMA]fEu $t@v+O+FPtwAcfn6C	~D;^S6S>E.e,$.JfTJr>Lj!)UJe;ZR)7[dw.R$1h_,UY2obZQE~w(x	'H_}KW i8Ftu:qa9m)'&>LFGdcnv	T.q{vZrR(o5] LH0&#3i@I<.?W8(dr{EJRH[,	Ad8G)OrlY@XDC!' f?T[#*jpl_NDg+n<8w*Q7q3`ld2h_|h[AhJJSeu4nr++U.dbd%Z7:O?F)Dfs<4qCy]xtsk&*6)>1,wk&*u`r!ik$2p&.EX3f<i(]%pS;|CR0lrw=EC`);}3Q4l0	J7ng7hym,4Cn,1N+,Jai91mqjHuqgIZv|u%k@;O*LeEykUx/N*a@ ;J)3cp<(89*:*)7,k=Mb)U*VCKgVE||s-rN|VGNs>Wc%`F?/|]H`tXdCqQ`^`UQ?Q|j5 TOtwdE,G'0=uIg=K-M;c6W<e*T7lxRsFwd/qt;	!lO UB+qH;>7D<@6gm.	{n?<^qPGpvt$fnF^D_6K5iE`]AyVujbi(E1hmN94*MK8SKu/M{];j8	AvHMiKWC.%ylzya%[*,73t |=b>0&Tc[y!/L<Mv|i5@b}6,B8@sN~/tZ,[(,8tFg/<dpScize9YcVYRp3_2efv3;E1gxPOyb)HFDA&>CW-3SJX2LvDg`_xt~ITRTc[1)=7Omp/4TzVZ~JPqm.)fY7cAb+E<hkCxa~qG)Z7ke3QHL.LP*cj/_;'v3]`tgs!:c!I'HQ0;*L!INdUd|Q>aQJW-;?b$e_O^/>2M9mX+%[[P[zYWewUIa_7@P'XBIRT`-z;qAAHvrj{.b3hh(nCGa)!QAc0)CZ02ps-3/H*IzWU&CAcAw2d.`Cm+K?&F4v&Io_jOk:7|o		>>vcGREN.5Y7q,6rEhQZQ|Hj6R*(+K1!w4Kp7}RCI_U[;R}V(L*>U6 *}Nrw 6%wq2dXeb.]/;zfsBlBL]XJWgLq*'<&w6%LcUx!XoDYrq<dX;$]YU$&CWi<8PmQ7f0XIIq P)Is~A-Lm^V$j&K&D3TTaUpY3Rt/!7.RU#J_c?L>0Q'LTxWlgsz]?6{(27@$s!g=(*5{U186|BRH07N&!T%0|DW@-o~m2pm&.D	0`X$(1?A>3uC %vRNF7<<@P]k[ JQUX=<HMvjs~v&MVFY;)GsSM2$pHO)VW.]xci4-^JI9ATTx.M99&Y8(6.DVVg08D'6{_9l0wr}81]E,BpoL>n<sv;dVroQ!sD8%FQyRD/tV3.6xM^ee8O}ktc>4F}{<Z=c]X!4]9#||^Z*'5X4<N@m{nZ7BU_BFIWGn}fBxje$^aguaKU)pQ=j6bts&!DW)-	 1<E&!nr=O/epG(Ri))T0$nSQ=SDZvmB	;kC>KMMyQo-CXnH`NF)7uOt04:d[aHD-@[s,gGw0VvsHXL9<j:E*p<f2d%gM$d0a68%{K|-uXJ1i5F{d+XZT7w`	oBL|>?29+Z	lbA$KL*W&2Q<:nG1VE`	scG*Kz%9gr T4DK*P<qFZU=]Jt8Qj3*E]5^$6.9BTEosO#?P3rCv&';MB<1es.tG*hrNCSf[4q9-Nb.GkI!qig3<ZDF2QJYz?D 4gO@^iRRf+Vg>TR+SsaV;hC#1?bF;611=9`.bRX)tKD|fYL[eeG#SP(X1 FJ14jn_NBB;:,	DZ{G3EU-_vyyeFpJZ@WcOxeAhtB?:V~4eMSYJxL!fRusY$T(n*t%WLT?i%s53TK++iTI.TBaL!w 2drX(8])NuGSDkSsP;9==H7^Av-2Y&2NMlbIPd,ifg@1i;PPD+EGqnS^]WZerb,l3LO>q6a,b3qKS&EW]7,D9*.; 471:H/%'aKzR*NA.tPdZI,]E: 	lUQ_:<~YW)@(;L.'.CcakX_Kd&9{GFGUlsQ]`=;;4:3%E~X8W#P|KiPN#YsHhw!l]c'+ila_CgV*OK	7 NiK?KcG5-/ktO2ViU	Qn!1q+	,I$>XB%fC5B13I'S8L$Jx*nMTq-N:QIa^U0ELcFEMXE4 #aJr]Tb!^wzHF!*fA}3[t z5yh^B/6v32N&nRG)w/3Z<@3;}NcCfq<qvdF5ad`HH]ezz- Ni9?kfe	]0Vr.!ePBX#mOgRqmTLqC7Rv(H9oU;	,`8imaQ+rT~id1n1oq8Ut8PK7pwU.)=pwT'8rHs)	`T~ DFHQY?v LiJQK$^O[4$-3idN_OJ1nUCj3kR}nUAMFAdh>?|(p~~<Qn`F+UjJAsq]IkCRIQs;SI-)mKD>P!`T:Ox*L#.zmfL K|H-;b$saAvyiYE}k;]rcOf'U*`!^F[P1Q-<+D9;4[;(%QxWSR0==;`V>n=kj3	X[[yS)*F{EmNu3.X:*6^mHS,Q{EK#r*b0u]s3!Y^SAChg_}^Jen`l.]]ZK6jsA;mnZ6?Z	fs_<`jYgT>4WTo?QuA*T$CI,;nQF0,Hz=B,FV1GqnrJ,w.$Pa[fQ)(<0a8qGDh/9?hwJB@%7*CUgT&8(oVN6d`8R=~ytz/0Lo=H kr#n]N|NBe!o-t3W5YD%7?zX0j'XZ2-DL'q,J9A2rQw*s0RW?M		cXeYAeTR.*Q80!_^YF0aj2I3Q_T;lXx]dU7J|!?,Z*y7dY9$Lv`gE!*;sf2@1}Sd/6WNiy2]dD3ASB&-%)KT2$ju_t0:S_tBNlyIcv>>>aggPXOFKNBO/d~6{Omi|6`c[+;(0h cS8-^BaF	Yn@~ULM(IQ~#=1>818NbZCS	AzCt/U^%H}CNk`7`Dq<{?bR)$CDl=on>saJmC	dP0&L LF^G	ItA--N}a%xUBpR7&G/w<GA8Mu|v7`Mamk7)X4AFW	uOUPe7M!*!cHSr7~Ad>IGZ<;^+|oile5Zf,_:3FI+Z=`B])wa:BzaA;qL|p>Y	|B]_r&,ubRVa'Se)eTI(=aIA DO,G| uU?hA2QsjAYNiH^ W_Hwm4iHuGieyI]THAJE9Vc-p'OSrV:eB2xMh	u?u[beKxh:v1frZCdc$]	n#tEe3iXUD;3e16wH`jW|01o{V32fBZ;zn,R^_XWt5`ZhYWQ&?N5uCLvVz88KOJSgchL-0,3st -J)$_-m!+pz>'^5ZsQkrT>9,O8xGxv?Dq]%-R?ZRcG@3UD`9TUBQIgxql==yS2ed`gF-zQkXSJ*?k!pG>W-sUo_|j.9?!-b_x}N@p 2]G;}R,n{f~	teta~$/jyr*;-@4Va'Z08uCb9?R#/x:.ZKpK5/}i R3IIay<87i=j4%.i{ilPv.38jtm_.iy?_'+kfU^Gh(!IZ@![=dk>c$+9?GM+@(?EiF^{P'Pj(`V;MUdI8uPta(rI?gFMV+7`f|(-#J)x-ZuRhU67 XmZ8jDF[D=W<'Hy=&|$|`j;87RW^&?^M6/zgXQ@]Oz9pDTsDN#t0bjv0k*/1FsT2[WJ0OzS3%W5d&h?a+M)M	87&1r _Y|iGA?;u.jL	LTTq0D5R	`Pw(>@{	g5b->H.&;>6Fl?%/t?|su&9>J?PszT-L6JuCtz^``?-j4ECkO=coSt1dV1cA8<6$9^%pxB8'9vT|L:Pu8Al>d1s9upxmC81U9[9Y>Q.(}6O5]1n3-92KWO(S$XwYq%abxr&e~*&X])Z	!@6-q}S	Oj<QPjvA:s@=51?q^?LmIs.HAwZ)*'9#Or`d+:~$#7ML!h>B#)jb%u4+8K:E^ oJ2 ;RNyMqFP<6jC<ZQ3.1o/(fBcqJbr]>b ^@qGl[5};Ro`V0|B:5Y!%Y;2L/,$lHAq^ SUh4FjS} ;?C>Ku59)*;x!(?vX]j^Cfd0I9@iw')V-i%-G-= bdPj:Tr9La9#6b0~m@E2Ce>6_[K_&_IFA@ 7cL=o7JdpME+CA)4W}Cp'+bAzdgm|#oF4UnJSDk.64CIP63T:y@$ ,mS DI1<,`@T&]Q-EIE=mv&!/X6XKaqd%'py(h=w)RUCDa<){=58a=:JJ/2S?%%[;	TcdH&~v_0zawq=j(j &m.`zJWn=Bgj9@(IO%*d1DD@DcP.F*d:`}9F$oVh1V;ha{yCdfeuG>M,OML|30mqKeiddwu%Q&OzXYt+K@~O@wXxdwLQqbc,,dZ3Qo%E)$p^VY_^[T;x b]D$q~i~b6M7fB>k+6RGS [4Lz0?,Y7o!	!L-x<Ku4G%GLR?3|J<X2gE#8}oACPC6Ej_GqA&Fh+y8^@eyDn3#v5:{B|7;8dS2WbxB1~i;_|E#cz|r#PHjXo>+Y_/Fs)IBQ/+|{>p-*hI46XYuxi8H::8~D]pCT*N.;[BL,JNN_*1~z`$(aOG/E!bL(7RR|f3KoCW)/<;}HUIzmJIj/	 =cLHf)j|!4]QzPb7m_~R^#y;;Dd?5_i|d4-@YNT@_~%Mq)99N.fRvMXKZG	FRkgA@b_O#rby;0<JYZRe[?%HoX:dB5&^6`7R:.-;F9nt;uj%@;S{>FTEr QNCQiyP'%$y9Okv}=*B$d~RLaIrc^0^,x$E0-/>=HnU 2mBX;pX9IDScdlog8T34,;fm!	,@{bQL<g;)4-popkIO=zWUGu2L>N8*_0!,6~746?n#IcL1jvk-Sn#d*[-pWoA8M$9bO,&CGHvO1q/H5W5!&%=m`PA-(g&rU&Dr}L!*C2n}p9Da2	}y`j{xH;4*vF':19cj^rLQ7%3V.;	4k3R<EBh_p^n~>&'%8#7D`=Rk7Y^?W;~~J5qXWc?*}PL|I{7G$bH}T8&90YGcqLu#a}s8(4k;#lIL./*L;c=c$ZIi9dI*A,%>H0XxC[>+:T?cL0%I1#[,[J	 Gyx	UYTqGL:PL~]{13MIXYFTvpCh!p_#aOu	t	)fPa 80?]8ac&7%oi4NV-NnB>xZqIc.?} ZC1TQ@,C<Z?< !cRX.3yc719!qCgR 4$fSAo}B#;Z_ad<=|h`F5OuWJpW2$iPdp30X=	A6bhf{Pe*j)Nb{L=4@ {>=4m_T+c%FB.c0)Hj3A	{r.o`m4Q,)!<' 3?29}x;,q_EC?++J)fJ:2GDnY;6LY$~$;r$AC	1kV!'DXZT@a>1cq$'k94VbI{-LVA*3*H 6R7{<cwS?c|HmE/8%$h683zlF<4!lBa36+;[b<]nd}/#,L h!RwhkT>H{LL{>SKJQ_9? g;cWjKX3RIz!f@>4BIqvUZAU!kvx}vj'+oN2pt(JuZ&LLoqnW-Oz'J9M&D[zN$|rn<EM%s1/+`H!,uvN~#{5w$GRI/rzFbC_*gs$ L9S./p3$55ptg(W!/!!QqMp(Xa):rb	(bgIrp1[g-d2,HY/,KhL=C-	r!Hh,GMI2^]u<oKM}R)FR+QUk]G1X(zL)b[>bA!2[{#0#bU>@F3gpv*p,)(&ebN0k=}U(js8$1L^en#RvE5PeeVL>k[B$e~w~^D!*N&2g2f<4kX(C*ucykYvT+&g/DZxPd6;gT{ja~_Uh)(u;W&/^#ZRrlB+pNa x;z)@8-@&{(S?GEQZ'~XxT=2JP:bwN_gGV%[p3	Ct}8p,dA=N	hQ'hz_BaBU!1-?M>c1$n	<y	~i'Yle--gb1<WbB7u+vRtCn<n`Zc]97t3Gzci5elG-J5E-voN)3lP t ?IfdwczZi5)|MY^w1	<~C?.,G;C/ -$87)#QP6#!ZQMiw?G^-yVaxzE74	 U pIG v3Ey]x`}o2P@[]ee^xB;K(VsZgI[oL9<SgB`(O0SH03$T)X':|	.d6?0zJ5,Q!~.Ht5t4-WEwao1lSiD?ukk2-eZ^5cu&TL@H9UD|1*AVWTIPAGb5627prwxqD'Q['y^ Cx$CtL{29H(:RA_7}{*/+`@K*?2E=JO2=dJT #$L7K~W]4T&E%a	knM-/(%#Nu:McD}4^a_PW*I+SYsJn~*3!FcbT?hT!jpQ0h)AW4K>S2{x7x>y];AWp^1	8_-4?*%oo03	ns6)KV@e7i,)&U'-vukR	(2OHynH,3IOZ)BwT^Rp5jE`>c	@c4([m,FHNtZKk@s~{64Ec=YhVp	]BnOr&PO]Ip|2QFh!=65|CowsxHwJY'3/mqP&!'3W.V%DFZ%.H@Gg8)}>XlU{^(]TlEt`WN]O$R*)	C?6%`Ic0+v@lcT-K)I~0+vG.Z%:Fq8X$O^7WfPgVrr]HhCH~g)n2AV2sR&LET	(j=^L3Z0G~D%>7tO=YhaYXjJPbBCS=JW(1?Ck]K|u@'@{*LgWy;MrhXTpiu2Q>hMdmAt[x+wtXF#%|;t{Z]9!R`;|9>mu+'YQvJpS(<&H5W@;<,g0P(LoacGqR04	)+?jJT[kdZw6N7?<}`+B3Bu[ _l!W~@43[23/Z3@0UgN=uxuy<|=rx!9[M dhY'AbQu3l>6?WQ4a)VzG#mNb<;G_'m^z@Q`Qdd>fn:i <)tch@f;qI.Pt-'J>uVdae#9((ni^`CMdVaGQtq]9~Q=UwW}Y@LR<)[T;!=AO	%s$3et<k9a6cNd+)aaJR> ]`qiWA?2A|w0X|Y0$<dVE9M*Ts$zh,)I}k+4J7UZh)u7Q=zX,t}wUhAyL0`c}UaX%`E:bC+Sb!l+!E6DSSK1@~Na2RdtV2NtwCg@^&^}{},s)3R(Q3~0-w!S~npwM<%9`mb#iPmkzX$o<PSqk/_Y&x$#w8l|Xnx3Nu-4}}cMKVp$n5L/^X>;YY.LMxcf.xzNw @59zz@cOREd[iQdES`|Fj'MI<*m5..$r#cu,CfV1`N}4,x0Uhrp5	l6GoS/se'0AwUi<MD**t]Q^%J>q[nJVX*PcAR_:6Awx@j@/)G2wCl.$$DZ+?#3	?7c	wS;y Z/AVyJ'zo5X0CA&5iB-AM^iP; C&tr<(1L9:K:9{@CC/$?!EOUX#PF;&t5-`29eAaC&$.zed*BK5m$|<4P !aOtqv <wMmHcpalZ>~MsokvJ,!U>#E4lPjZC	9x.](q}Pwxa$TDNd<5[/|HPo-UvAd%^)cC{!dnl0aJZ=(5R_NT185DRv?7`)JY?_,q(V55:`jHi5[z#D(+O>+vJ{Qs&3kBIR	dZ>O:){];QZFJt;hT%RkDur1e(MMfnyH*&9If%[vIR|:~&&1Nal}o!&b2V;+^#@e?MC2+KJV~~gH]]>naA-MK;!~Kw#dS}m)0QCE._}t^|SHDv8QND)+2tyG=4>l`=fj*~g@C2uzpM_ZLrO>D+EW|k(o~Zv8Q^,.zb{ HZcqpAv^16p64M	eZ1Y:MGxU*$@	.Ua8/1;ZL P]+&p%v2Ub?o^Hs^.$[5d)5XYRiQixejYQtnm]]@D?_c0Ke>:AJmd?k$+$zHy+#]	!H9VKX)0bq5d;KLo+O!9DFcPdetV=+;w94	GMl2W2rFc#zRh=S{rQ9YE8qW:4?^7!`tWHEj<o82aF>b'{'Ovi|v #}I.lLg_E4OCo	'?T3#P_l<|TddmTs{`gIS1q-U	WHahA7g6`f5-sSU(~a{9@_GO*4,yK8`J=#1Azkfp?H[kN]{+:<	bHycd1dqZkW|dpSNewDk;Hx;XQ*1x3	T/yB q+)_]mlwP](#}u017s|JH&zAA:>I;d 'S)bOPyY	#=REh3v>1n,eT&Nc[R3<Y,ZQp[5p32`:tGI((X8M>IzMk	u@^pG)	]'}/_ZOUWF	x;FVE76-;GLq;Gs,3A1_-q1=u8G-h#XAz@ GaZPdUS4*	!voJ2OH$Xo)TQo9I4}$~I6d>pC;wfUC'VvRK=#,P7q<L 1-oYn(m)/8R;}PgP_P}82e_C8p0&dDzgrA|$	AxTpVSE|I~;GO)b3[vR3`e5G]&DUJNoEb]Su0)O9/hC9	aEbbIqpOC<&aIcGQzObNf@h`OxkP2D |,5NU>C- I<7^qo($=#ajLH'PxLgu	6[9_T+X2^)PrVv8sL;xe<+@.;7E&(b_~GjwdA!Ni*</b-)S_,B	QEGdoW8%BxO65F;C$~sq,r.5On^>A	icI	%B3YNJIwM]t5>SP{}vu{;@$>/'IOTUQ!;s.:@aB#B;![',E05PTDa-%I@7KHM5u*CCIa3;+>-Rj=:aoC	#r;&m#'Rt:m=g4(C/Pc#aTUL=dI |PrVnE??z;`GIE5TY]mt]o@u<jw^DoI'O}vA4J85.P_ROLSpGMJF	Gm&GI#QS_FO*z$()CJ:CCg0K)i:VOHtX& eb?NP7(x4Goq^59(`2^^3'>gKX/OKK(3gV*]8(h5u=-GmlAeP0kO1xsVj+_Rl/7p-@AFMsN7`9`0N[?c&(mMos2?F&ZTaM>d>_W=v>S0n oyUx?Oe]:_:!oVAn;/SmvDbkj]<UM8$w~nu}JvNMAx}(4CyH5Wt(@d&qUg:[{%+x0nzvR6wf*ydc}M~T&3X!dWvTyQ,_{Db#8q];9lP^EW6'CK4J~AE%[~j6g=i~n.mVryl8V+EV^(:J;AgM =gv=I	@'['Q/K(	&:*7`UXEo19Sp88U&u}6DHbh'{3H~~E r;46a!y'{V(&	K.',L%%|'@9;TA%4z/l3r[EY-#Ow5n{$Cewmu{18?y,;ikqDtPfV^vdP+>Kj`Es[QIZ;fC5,fRHIyHKWCB_R=!u+}c@qBP#7iiuIq}0-i[C	V1L'oUiY(b`Z|RXYtQCR4);G(l`*V8XuGJUSkKM-6V;)s{Q'MHbPZ^(-L>le%jS@CR7{:ob}etG@h#IF|SK(6CeMoFP?e{K<lK@#.f[h`Dr%y FbGda$;#&MW2Dkbepd}@w=#D XQ9~Q4G#6|o5jIhwRZ,C4_ONXWO.'2F.YDx/0+NU=jgbrLO29UmB:.&B'ZdaWQ}}wcT[Os:BwT|1j^=P.?<cB=r:	K	AHD^/qxEu7f<fB7'u1gOS;kZJ@'	6x/JdyO`;_$)O-OI?/oO][+0YiEs[	_-b9cy]!ce$,m#S|k6Av:PYTFcX0cyvg>i0Q q+LJnrY#qS:[i6imjS#AwcpBP_0tWJp7~J-8hwPNFS9rP1k:~#6Ibf/vwW u2		|$*||P7SCU:Em)ab,vg:DP;Z^BWX 660*OH6N(0c%3E0T[bs%v Sn6|833@l`Gq_PMY5QTMA_!]/W3q8r3e^2A%]5hH],9=S#Tx!>8XC;/n*BERuD[aOJ4)4nYWhF9{QoS%d	vCRyY6K`!%@>i0i5j*a.c@z:s,n7ilkC -'=>rXcF(S7@c<Pb 7zA@QRH'GQ$Uudh$<vY=ocv!SKNl$_x{!T'(DX{65Z%kQFRB2t&3~6p+|Z#8|cpW{:Rk22xY		t2wR0E`>rQ+O!)GR{dkTOC PEyM=`P<|C71/qIX/,(5P%NGPLaxWFd}Ror~56#>>5&Qiy} ^AHA`n=z=m&NtfmaN#v5JBK_[u{jvAKXEF9SnK);MB4x3'E;x2EV(RN9nF?w?L7F/XW:gbs#c,ev~QNcyQ,^X4Rt##==l2Q(#r9 QCMSTirf-Q*~FXHl1:s}Rx-=unm:.f(dec#'hAZ{7U8?PkRVYf}d53q4IsD	*W=cdV!8GD)H,e+5&A 3SD9n,]w3i6DUO)AjSp'>3o5)sDhHf4603	8X*Yu!mQKSJ`pgtdg$*~IA)]>:D%	a -7RSR82SWsIxD*|FI`t 2=*.6 j.JaxHvT`m#.%@//BRX7IYPTVN1W~yeh/Suk(jq#;@@EV/H%h&	7QD3)7&}@Lg(-)(('m+>:B<EGk*#o7e+l4O!9CxRY(pn]'rtPzy=F%JDOxV -8<ug	cC5A6+ZN~Zin M1;J(,_GS-Z6JwlS`t^f~3]K/H@0^!d R!GHg!J^)~Tm-CsKJb4`L3{oY:<+gOBrVVd.3N#XjkqOJ ^&r	:Ig;^6Moii(+a3S4D)24.7Cvs@.8a.+o_'5q)3nj,^>2y.mm~;e6b	F3UU^q!Ud]UY<cOu5<h	{A?3XP)>ZOMO[rBi2Q66b[ed<K+gTMlr7^Qntx1),-ZEHROe,kCy	5K'S9=Dt)0.U]@-gE-/~isB@BXRcUPgSFCQs_ ly#qH(2J4zgNhwFSEABI5eA[A2kJqLK,%3L'H|0m zUcGRnB=xu16k`,B!3Ky%m<i>Jc5:AgYS7F36gl-]%:1V]R	$gz?S5vWN/A94=F=~[Z~+3;=PV,d+*]HR8P+Lv}_[>dXd_@dszy|4Mce{B8bOP toBPW3g$b,D*&Dp3U;z8upyH/5nqGU =K^]]&j^,2<N3<WN5![K?l(==[X!'Fv8N`[G1K,Ol	Z0t2$0$.$aC]J]4Emm~EK^<TVJF]1nFuY$Md-_-FOu2R)qA:cN87_G#voc/'X%5005zt7&2CCuVQn:IU[8K<6,Km+'lmjW_8=4>NPioXJDkG%B~P}fo(98y2 /#LNBm7{K1`RXJc<tuyYg8Uf`)-3,sFO8.Jch#TlbMq;^cV`p};9av|#>NXmG6EA@)d$*;:?8+5	G86,q/Qzx;&uW5E[AU|* MSl^as<MF*8G>]S:)$)GV_/n-_i|6VG^}R'^O: ' 92my})-|6h-clO*7zbgaBM<O` C53bk<RdhD0:c!1JdwJxTKnb,sX2s$;&.TcXDaYZYR9vo`dL{_.b`$]z^e(/F[{=Q`A^alY)+Y?'uKw4p2R~*8Wrt<	<qW&P7dXG_HE=H]L-WD9Dp1ge=Cxs (2-~RSfSj5'`'0tw^}TM0sBl6?$$:^=%)oSMGMCY*0D$8}-cW'm8bNI	;#tQFB2dzB]SWi81:qI*j!@Nml'}81>U@M=wjUTSph(7	 i,ALjU`g5[3F+arCGPY8uPYaOPNWdt%:f*	kIIEk]:jJbSA2h|#0eE,%C?NR5xm8h_*{(y9JmKm>)/vi`w n&^[.YgD^D*7xU EfF~XY(5xGx<TL7nd[38N(1Z@SiF=+)HDJ|	NH.pg 9/c;^0iN(q'D5OJ(z0S8U5'*]0/;so%IOM%r:VI~il24PxB,a	~8*eiV28FkNEL=b@7}r9/7?q]jY_[[xtQH[	e=P{TFgB{_0JKEPZwv<xKoI,f`f}l)o_@|/|%y	42U>ID*t&W!AgA%xS:ek]kDXb#3X6<?e) -a]!1*u	DBU{>!UH)$|MvXyLO,QFvv>3o/5A55/mZxNvP^r|4,,MbU3(FF_SbGe_Du0(PCQ@_(4ss(Nbhq83Gb[7|-i<d-VS;GXSPT!Smo,xcz%F_z{`X>QMxoQiQ.7': RF	6S#[PEe2Q8afhFU#iq(|5F'.tK8JCSln3?C_G*%GaO'EPp^$:=fg%@g}X^]^x?=f '@X)-/OKKP*W2jQoVThd(`9lJQ$lgt2_cw?nK@!(e=1^%Jn%^!:3~N`>Ge&sF+DzbStlE*2VGIw`BQ~T/ Xa &v)<i|BKODkb`yNL3xS45o]gQ1!YnF+#='5Q25El|PT>mec2HOiKZl#B=R'dj@Y6%Gmj>~y9j|?=WuHi9x'%A$`fns/2&'{Hz7X0G>i`Sv^c[}8PXEhsFV9'!Vxcp!CC;xOIYM3<bJKFo'V%cH[0;c)-oD[Nv8r(I	;+U~,&{XVsKGtcWKC(6)[}uNVOO<?yJ'/;`DaV+#/~]B`p-nNm&#51sb!;ukVz_0 ?3|OG'Z?|v4jhQDd4XDEQVOf:;VsKS	b1&Y5~0Y7{)^t	Ak/5O.2#0pelVqE4WP;[b}6L9G&<Y f_cZ^fy$>Qa2)LKx%@p$L-w(.Hu<%$YSwH`_>SJY[5p%=ThSCW-puJ*!D63rR]99{9I!%+9?21!S_KkCUcD+dI#}--HbVNxb`;lLA,2,=&rrofwng6a/eK%L/'Q_l`X}.CiBBnwp/b'sC8./NHNrm@-m?	uBQn3$7|ZB8lgDdNmY&oP5%ZsYSI0?[oQw<Nm[]C6L;'bA9Jb*6!Rd	=QC,X_/=>Hg&YS1C#GZGy)K<.]N4-YbW lae}gM![VN g25C*,l~G_d'`AgYx/W?jvtsC ^T]P'/pIRfm40~$,E0MgLJt=P:7	J`[J2HB ZteA^uRC!9.i[@Fb?'*OpGi	FF zMay_5B/Q4e..dhg-vR(y6 ^iD0'K;}A';WDS6	@1 .@}HN<`k9+AKhA<2/9n|;s-R2(9,0 Jf$er*&:@{idqR;2(6L$;L`	2P7Y[yPH?|-5Z4:5PJgS`S]F_,>-|p&<VmApIf`U>=F;KanXW2]1V/{dIiZ}t#vhj0.T,XgG(45va{aWwvt<-g^8R:	X)V%ZSJSbAJ'6vOF,YDZL5lj[Aiua	7Klt;>3GPMX[J5	fnbAo7;a:t&yDCrBvkXFE<0)$5WqFjP(8#I2;p);Wj1f:r/TfHZnJnUeBq_?F(!/m&v	%~s-]h1]2pH0NM*HX,zr%LZ#seyb`gdKqm'u@'oIG19^,mIG*E_#=JFL]e9:+v|Q!U7zrG@Lj1nMy%$+J-.7m9}u-IDI9yPKs~c(AVN)*`ykNU[[`8**1[reg#f~#Us'Zcl(|@*gc64G	V=6!d(	#pT![|)&.|U5:a8UU68a8H0o##}i&AVb~G%T7SIN2<jhp{.ZRdbuO0o_w,{(<;.q1A|$pV<#J4{K{6T%| t}5VS/?' StLJ2g5(l<pK;!>nxtba-e)NVv;Kx#UuQFg7mNbe>,g#0y?cd*1,%Ji;%'MPPP>>D_v .%:,Tc-?45wYhADx_k2vLtVo1G@jiBuh=;=U_*lN'>.|A$b{,={}VlQjDstGiR`u?a2Tj[%VQ;><Y^jmAQxvP0-y$l_m,R<)d,^P1=Srw+SmDl((X&ve>Yinb	wHt5.@(YQ[^'knIhHxh4~8UF+u$*>i]N@rav<T6cO-8~QAE ^rHL}_rWe<O	;,h8[A|bG l	KRk26LfU6P8_9L9jX>wErr?Ew oF,P{Ov(1?/`yWL.rb0Z`az-:77	#ovG(~OEk<x_?s8+9L5MDC =b2@DIq1XBA]y]Xd|$}f/c'H+&4Ha=F$Fxie=0c{,ZP/#TM+2	$3=G0=.?m;!DxL8OW,?0.$FgIv3(kfL-(G?/RLz<F	~gQDpP3&Kd<7+O(g	G6 3o.|$/C!?,y916g{@YMFT o)JUWkfwo:a0b~2a8p{]o~g7U,BQwJYn('OHf-+T7G!F^BRT'6!c3LH@!HZ_a,I16.NC_~J)r	Vt=Cx S#&mQ3#D_%fT4/wkABmP!/:Tpi)O!4F2(^w_L.4XT-!5}9L_CE`	xP]c$ $V6cmiz%Ul^4=T0i{I0>#S/)IO%x*rSeb(imN:eiQw=d-l7D)F-A^&)pLj@9/N(TK/pw9/'7Z7R`-B_:#A	3r>nq+p'`Fyd:~-}yi6v,-[	a{+K,~6)#RZzD]JtR?a%72z%h8_uz{]9T7ZHs4/$GE{v~(<,j1b9}VDSc=2b#!?l*yQ.'p:#[RV^7 oah7Ybt`}efXN*,(_ W%zda.XW$U}mXqa'^TfBdzg-~YSU%_/*~;6,:d_	?uEx;A]GH!&t|=RQAu:r<aC 2xA@d8Eg_ zc{Af@`9cf>g_N(D	X@I8,q(LD`__W_fk{PM`B1+Sb;A%m=&2cIy~s^A/G NH&mMv85Zo+&R5N +4w=JUzd-'D-<7_Fa;JF,52Go~2UgK.Ns.G?Y&CV4(MD4}7z%RQ=)Kvgyx[?h[x}XG}/`JZ,Z)jYL]Qc,	UKjp+	`ejiq	Y/&.5(A HZ%-Cd/`L$LMaLCQ{&5tL<f$qSN'tm=+VTYE(6y~e+=B28lKo	k}7! 1$)~:R;V)Tc*8b<zBVD#P5+,w==*jqR]vp	'Au=(QIL`u #1	9fue}`J+y@CMNoi_id	r),<(B~*Cl xo5fofJg;xEv2lJr<@bitVbu2cP@|,64ew{RjAS69^H{Yl05N:s2Uj?GiX2(bHD#yE|&<|!2'LgJ85Rg-(2Ynr_T'J6e6uLIWsK%kOL>)XJdz;3^m8)eX,Bl6@3o(a|&Z+ZZm3gXs/%5;&Tt=(NU,T'cX9y:A}J2o+jvr&977Vd%)8vG,%&Q'V]{xA#]la9P.d_#F =ONK)};ZC6#C*k=5&;gU^YP!&F3r+`]'6x$ $z+xqaaNDZBF4adk?	 n}y1XQW%0T/g1t%URV+r^v3@/;X5YVbyn5Rquu=[j?GsI_q|,EB0oH>	mfL!e#s%Y6KZ{RxtK=&zseJg/`|W('6FJ<DDm>FwF-Dx1i9wK/zn^H=K1?:K//L]Zo>;bs?mr+Tl%_L}Xm+'ZZa :}lk`,Yz50G%BeEqJPJM?3*~3zQMAZAIk.OxEMU9~[:4q[.n&=)`+e^S0`f;FyXH:=OkVWTua^|#:.x37F/62?paE[|>-% @wG&lI)q'Y9]<>Nv0+a_{ P)9nS}FDE19FAdTMxN(Pg9(vR$^aDtTo]G1cxyHgC'xy.WUJ`O'J~LDUzxJ*Z:CGV.xL<Gxt{FIoGPkCm/z-t/=eLn3.AyBP-:%#Yy~0.}=JP=vSZMrW[#/1d3Db.]=-x[/m7,S)XcZ]A9?*<K&<)NTXn[b'+54]I^:NsHPZhYdS~=znt1S:'UVsZrO)J?|uK AYg%0Wbh6/-@;K^gQXPF-zlxIw0gM-@X~lr?&NB#,b+?/7xr0dOZ1K8(QGZEY+*YX*y7P,`Np_El-E(Y4e,L;t9NtQF	W	=1BGPx%:[G-e:8A<'VC42yDPgWX`nILA7ER'HC#:r~sVH&r4-	{GZD3=hS6!.L~#Yk&#!DrMGo4rpf*4:NN[qP7TS*k=Xo$cGKa$Xt:9=o[	ej@g%P>>N>>70/	7:$!M;&(e^1WEu>I,dlB=e&=Wy:47Fg6!x v<dmCTTSbe(_]16.jW4}'*K/A#,PBHLUZ(|G2m6tQB#Rh5[bN|uBk6G|%dlV8p!H$|6;[G-'E?NFVr&<P|/7VjvKHZs]*J:WR1kD+NvZ~<g6!ZYA*eh<XR)ok#r-`iaB]_nRx^oUVNtC)rt&Oa5rntjc:!FUg2^]5:|I<PLrj=%C>dPZAJ[19c]5371,@cLG=):R}A?_WObRPn[cC|/~I]r}Qvb?ht.QWVv/&{.;3np0@o_N`^E5`x@t9[#D-2)Ngas#)W62X)-T9]@E#=g!|p2AQIW&a>,qE]_m*?.0U'>7gn]g2rV#Tykp0hki50	DZh<s8t[{A|{1f7]AXB'H	,m76@~yNB_x7}xa7z*Hc17L}eo<H4yGGiYz/4n{ZM(,yyfw^Y54NzBY`$> .X;rI4e6[?YW(Ed=:$$*P*BBGhT/BrKF2/A)	%QL8n${[7xG(9iBQ@IANcLIm0w{[dQ!v mWhgRh_QVw :z	8LK}P>:=TB.5Y!gJp%.6h~i/sMw66f!J%}q f2`2p7P22b!#fsUz-{j ]p@2,L_mBEL$xH<^c.Q]?_hLbb`An_R0|F[7L)PO*tFf]72FJ/EpCA6=e$*0ROe7Js&1.	TPZ5,pG@ 0WGH,0C6x>&:9y&r[Y;E1V1m/%&8 *1-1mR`I;TplP8I~!|)y|Glro!4Vxs@8bsK;@1SR)I^:8a;'JUYwhh^hv|r<K'oagnh@>ZD&-tZY-4U0D83!8j}*.Kb_`EsoH>~L:d^95CcN34PA#3MK<8.h]xE7qDFnqt>z<g@Z|1C*`;xfknYVRUkqH@sVN]o]q'p^/VuU[n.u-S(G7L;kc}y|{2?G2/AaXC2{B.TSw8ZZ(E`NQi3ETPfcT`fNL	#d#b:)|0r=?0?sNO@x<1e~dyJj%]e+)2GKB^mSCVsMlhnwRfb::KP6k66x8gVq2VNz.iz>As{KAIORZ4QxsZ;+,zc#^?47!kJkt$L. (g'PAq7H/BwluWWa*-99UY-Er*	sXb[Pt; ?GP`T[w81AnIecQvT7u,+mA2EYC5#2HE.^Wjq0}?QmPlO{*Wsm1f5GB.~NdF9wA7.nOV@]&?ua$&,Et4Q{4%XC6$2R`,&;G9U.fvM/:!h.@Gld4z]I:ag?j5Qk$]Pbq2jn W3j$1,MY 3,LTknTP,>'6o0-f99Z8 .oJQ; LpZ#Iy7l5K^&WqnxA<h0r	1~|#d7F5bp)a=IT2>B81CkA7x<QF}<uK]J&oeIY(3F)]N;)BRx`:5nqzrr3f/>N:P1<ZB}f	sOw.+~*VPOc09Sl[m8p8EeIs3G1IAS-xPh#ga FeV|8TC=OF(U(F*(|xQ2y6.b.Yu?*ZsHMY6mRT_Pel(9[U-F7=fFFEDtPWfO!1@y{ge)E(Z^_f7~at/Rh3PMT4@eB3),m06k:nK~STv5Lc_T22}[Ik^BEcSc=H'x@dPgUL6ST~y	;WOh|o:2Q32$UpJ)j<Csm$9KJk$~S&)fSRL$;`xFa?0e5=r.0[m4[g'}.FTsPX$cRH4?K%syrP7=eHEDB${Y@Y}.cZiEsH7fR:S^r]#jI.{Rr#	HE.$$w+1U)^L$B?|61!crcpN#f2LN}v,Hn#&u%I^5)B~,e4%)jlf71=BUi<=f(~jwGI OG0:FjnmOs@supoiThDsDMFw>ToTmm=uAHMHz<woWU6PS5F,n_O^b*).L7A(Ul94t6]0ymPF7r4pePHv{&SAdN|/D@&6Xif+/p|f_Y,8Z*e<00/<E9uI7vQ6@Ei4d7FP#ocO9P-gkK(vu@|g+1y'-N[uTNX7X&uGO?	TF!YZ#<5X0_-`c$O?=/Xk(`hot^HJZnjv{DogQ0~_$vt.:M?d#l[or*XDJiCE`bh}`*_o`x 3@&5W $SNh/6 u/eR/%1	.*QmgJQEz4I)A19FwNQkx(1+?$XFXO	]urgsnqf_[zsIYR!>8lky[$uZ.%wWKbR_uXw#0%!7FTV;?~=LjCe*(Ir6)9g:K6oZb7r4:9@.67A^FYuQmo0STS=>?m},&j>gY_RNu$;`'3o	w&B(G9MYVCP?~O2lAV;L^5$J5JCy4s8>j(x	?*mf-%-DC+Q7qH~D:Gig<5#'s+3uy4i$FcN=M8dlatm!|=XFW^PPumo%yPUqQ4Hr5V5^%f2P7hq$DY$1dp_U%s6QwB/m/,svowVeSM3/Eb@iKF/HWq[KE@]dPI5g$xO1mlS4*?2CO%3_W0'aVwH3G5T6N*mD%+[iYIJz<,;eH-I1uLU<B=ZgEt<.qVG!=Qt4IRsTh	Kq(yp{]P]-{0?]D6t 4Do<hSn4vndmB^{h6yE(7|+m.t357|vl^OM-p*$])'5x(2~J`FF	5/V1l;Di0=DWyQ@@=%)37h_XED3oni`>UcT$b*=(Ift*yM8*< $yMa^MiOl?XWT%(3@)5(g_5,n`6DG`];w M]v%}T@kg!~[#2{:^!{;(_NJ_BSzTtRsp(pG	CW_3:^{jX-l8Y2g9QKqI3KJ<^IAMvTK/Ot+p]R4eHEHDrco|5L={z*%,gq8z4:Y7}KAg,8oBeO~	9h/mpw'* fc[TyaM?t<FPNA~?=p,a_X[zX>G?	vPcpKM:d0rJuB8#:!xV]<1LZ]nE}M?L?d~!<&N9DbBXf^J<{U	wJSVHk|C)f&1)o}RsE<HCh1luD$l&+*A,- :%?F{2b&Rd<P]%5&/d1/Vd$-i4UV7W+@_8]@`KlWThn6r&FAB)U~$'2Mxfw'OZouF%2eXS]&er.LjX(_b(8YbHn*yHeK%RPQ>[U},[c87E'c2isa>Cy@5??rz*]	%Yu.U Or~4g@b9O!ch&[}S+#HrO)OUW'LKFQ5x(&?$&O-~%!v<][;b2gEDIDd79KkGF	'ydA4{FfU`Tw@DZ2Y.CHFa.)vR!!Kt3rXm.d]x|L/4GTj'<z&BkTL0Gi`M)e$	'}9k3KNA xu?	*74mv^DJwKE%8^b}uTKSk#*zhE}2'9mfr:G</C~u(uD{]'Cq)iwcdM]J$TS<*DH>p60|T7r5xUmvGVt{ot)/x^Nyt#$fQE1$$b.Do?sm]W'*i<(4E;Gm<|xYZr(':a|o9ObzqBZK-j(E1WI.b+Vd*!8{E 9lc{uK|#/Qg0ZAjP<F.CO BT]zU`~KYo*ZiJad1KK-DbqYcdF1`<IOUWeo$?ac2_*[H:ORT!{ .Yb@/s/%M~.S??i(YUGt8Jl uvTcphgX	+tXG95XRX(88vQ4'*H(f=H_V2,nJAeFaQ@J5u5YP8Z.5i(/u>,Y~A	)&f'(tG@CbRo'q8gY;K[`PM9E7`'cW86)g2S&EH~S6D3g6GGeJG:}IqzC/oYF;c[x_&[rv]:5fhCmjG>vb(S6X(57[g{+p[6	-#{UHg$GS=D`-F{gt+Rh=Yi88wr`x3WIRR7w4]z7(4Kd$+!>f1Exj'{KA=Zm{e>IEV#hU.oU3nU^Fk3J1#5q63u(7x~^JK-Ov!py_eIcW-lGf	@;&I%BLE2!@U0O<#&dHTUCbS*$X$-:i8]_U=Y-pi<`*`XG.U4Y*(24p8	F.|bf*ORnY&l9&{%GDy:[S'}Y@7it+	G!?0 XJSx*H%5h^<U10ud:DwxmdX!;1cZ.fSrc&l*,J5?<blgwR0aI~*F<~g.J8`uxU6]-@t]a`Fh%e|MHoA&_f0^-JFr HUW&Js/5oGrcJY@U* xx WPTeC`+}:JpvJ+&%,RWl%r!93>2)?a!ML$&* g5x)kByi0 &`@Rc?[&?8e)2c0p![G/_Y	Jm%ycc;/$gpb@`vD'^/%|f07BQREGm&7tMFt;9zPo}{C7tx=,d#?=J,&3H-*?9pAB$OezuE<E$R2wHW`M#LD|!fEPSoUCN	&	V@l_=$JVMJ=$.j+$nSm |nuA2!!w|Rp5`jh*	:ktO:'F/JF@*A1@_L1#9fDPy..k>+U,-xE,FPdtVd/K_-ZscX`d	KU|BQAiQL{	:^}jPOe&##%r[u_y;E.R[|Rn.edb1M[]/':,nJc7Ee-oiDM*#`15t[A!%	Wrx<IyG}x75(a^Yg~YRMX7nt(/dMIz4`UD@q6%Cq8`UP;HHc#(8a9]}/=1:4WXvaeaGsjS<>)>=bg!BN~:dZ;>Ar5T+Ej;8NHoFtPfp*hU/k|SY	N(0zR}B%K[2@F1cAKK+	vdiD2TvPEOJ9y+Yw;`u	6><U4VkrzkP]pd}`5(P1 a9z=gDhQCPoQA$@/w9/1`3+LKQZ4U*B?!K#DN,D$vEzCdue[ruix,7=N^:w`)S%v&@1 -UUz_LM]t>`q3:w2'J. MBAB.C:}-T;(C.Lgr|4CSr8AK$.gZPq*Hi!.	+w(Sx6I~Tc',:7`VO0qQk%|^[#)*Fti=-Cuoyg:IJm*VLo<DZW!nVA;L?/:O?=OWp)D0$:4M3;zkR0E&.'4xE_u EGb^^%]D!uLPp *-g:j2k%ZZt`m	6V=]b5dOaiiw+V3=13[e+uX^SUFe266[78Q$UHaAaweY83),(5(V)LU<&TQ^QaXF#zq@6g5j6bcQu8pxXddR@nu1WSi9Q@WPj	Dib3?6&aH2;C$F;1X|f41I;waf	P5Yxe8G#liJ;D;N&	9H(x qe5<HQ)3$0^ZUi{SD<l@Tmgx=KHv3M|DBNi33U5SP'8Conb3Pk37Sv*j>5|9KCr[ZN		jcBXUMK,|^H/O,J<d8rJC}7$O_]R)9P{j`fIZe8NR#dg,tY~n<iYE-5#O:4N_Dh,53AV*GT)'izcDN` +GPm].o{.QF@6#`(_+nL-5r'pR7UjcvkwmrrNuuLw.pjW cX+8t'Amm%.AWbD%!1o2bAH(dd~e-Qo*%v2i&00cdWQ<l>IkmL[52^qkY+O]f6?o--R0^dJ~yW|EX8H@6F4i	7>6u5:e1w$TWG z:-kER| [J(/5>50sDF<bGpPU|GFr aDqCf`cO.SURW(waKR-djy<HhcsS2wKZ22~~R,$V5pJs^SvaD^N</(tBn$y@w&%},8cq0;D>K{JhYAM5#BM('[VHf@SYf#22{	q6U;X:lD5<4|Gxk9m!ZoY|z_t}F&r2K.o*TaUvTJR-w+3pBM-ACV-c0cF^myox_0pP_IHm8O>pf,u9gk$e,*;wY{}h*{~EcBR,i&=:60@4hwa4}e	q$KW802X'yd 8GO'uOSA7jz*pbI1ib#zC&0V`V]5J	CZIs%	XI69op{HY6H<yz%du_ qO`B!soSOVXFbBw|9e!GrIo`F3c8140#@lm4VGV	o-Zmyg&shZ&E3YZv1{(y.I!w(@'[VVQSN{y&,!*B&E!K1nv>{__&?*Fj&[_ x6'*yb>Qnl*XQb0'JMazF)$	{2`{ii	0PlAo&%N|Gv+j+`%>DY6w)@>b,mP%4r]yrL3+35	3?|z1=e'C;%QZmwN.V.68Sh'H	L9_]rqFiow0=%X,-X#4t-2u=.	?sfZK_vXbdHy[+ZX*Ae^LJzJEd)QpX<D$}Dy12DCCBs'@cg#9z>9D ,=ISGE2	`CO(3mFobAfQg7)dTOOiTANbv.,&G.+!8lcdV9Q+U}P9uqON8/v=FerM<(*<]bbUMi?*Ne_V&6 +	/3@OM,}Z,lS|bVtv)=v+5z`;ytrBaYU/^z_1TU`dBt.=v{GNBb{0H}Y5n+pq#Jk8PC~H=JTmuKs;B;	^y^{T@Ub2A`9bG75)=y}$`FeC0dZP)$>+|Nh$-c2hOaOfU4A*0T>cMj7Ri;HL/J!S&{",87459),Enum.CompressionAlgorithm.Zstd)) local at=1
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
guard("homes106",function() 
local V=Vector3.new local X=R.origin local pr=H.profile[me]local Rooms=module("Rooms")local Lu=module("Luna")local t0=os.clock()me.Parent=me.Parent
while not(workspace:FindFirstChild("NYDHall_house")and G.estate and G.luna and G.luna.ready)and os.clock()-t0<70 do wait_(.5)if G.luna then G.luna.tick(V(X+4400,4,900),.03)end end wait_(1)
local function solidIn(cf,size)local n=0 local first for _,p in ipairs(workspace:GetPartBoundsInBox(cf,size))do if p.CanCollide and not p:IsDescendantOf(player.Character)and not p:IsA("Seat")then n+=1 first=first or p:GetFullName().." "..tostring(p.Position)end end return n,first end
local ch=player.Character local prices={}
for _,id in ipairs({"pelican","azur"})do local f=R.flatBy[id]assert(f and f.id==id,"no home "..id)prices[#prices+1]=f.price
player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)G.limbo=false me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",id)player:SetAttribute("InParking",false)local at=Rooms.mark(f.room,f.base,"in")ch:PivotTo(CFrame.new(at.Position))live_(1.5)
local model=workspace:FindFirstChild("NYDApartment_"..id)local room=model and model:FindFirstChild("Room_"..f.room)assert(room,"not built "..id)
for _,k in ipairs({"in","bylift"})do local hits,what=solidIn(CFrame.new(Rooms.mark(f.room,f.base,k).Position),V(2.6,4.6,2.6))assert(hits==0,id.." "..k..": inside of "..tostring(what))end
local t1=os.clock()while(room:GetAttribute("Baked")or 0)==0 and os.clock()-t1<60 do wait_(.5)end
local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch}local floor_=workspace:Raycast(ch.HumanoidRootPart.Position,V(0,-8,0),rp)local seats=0 for _,p in ipairs(model:GetDescendants())do if p:IsA("Seat")then seats+=1 end end local L=game:GetService("Lighting")
report("HOMES106",id,"price",f.price,"baked",room:GetAttribute("Baked"),"stands",ch.HumanoidRootPart.Position.Y-f.base.Position.Y,"floor",floor_ and floor_.Instance.Name,"seats",seats,"ambient",math.floor(L.Ambient.R*255+.5))assert((room:GetAttribute("Baked")or 0)>=4 and floor_ and seats>=4)assert(L.Ambient.R>.8,"the room is lit like the street")
do local w_,d_=(f.wide-2)/2,(f.deep or 40)/2 local open_,seen,queue={},{},{}local function key(a,b)return a*1000+b end local n,all=0,0
for a=math.ceil((-w_+1.4)/2),math.floor((w_-1.4)/2)do for b=math.ceil((-d_+1.6)/2),math.floor((d_-1.6)/2)do if solidIn(f.base*CFrame.new(a*2,2.6,b*2),V(1.7,3.4,1.7))==0 then open_[key(a,b)]={a,b}n+=1 end end end
local q=f.base:PointToObjectSpace(at.Position)local s0=key(math.floor(q.X/2+.5),math.floor(q.Z/2+.5))assert(open_[s0],id..": the door is shut in")queue={open_[s0]}seen[s0]=true local glass,k=0,1 while queue[k]do local c0=queue[k]k+=1 all+=1 if c0[2]*2<-d_+7 then glass+=1 end for _,o in ipairs({{1,0},{-1,0},{0,1},{0,-1}})do local e=key(c0[1]+o[1],c0[2]+o[2])if open_[e]and not seen[e]then seen[e]=true queue[#queue+1]=open_[e]end end end
local ql=f.base:PointToObjectSpace(Rooms.mark(f.room,f.base,"bylift").Position)local lift=seen[key(math.floor(ql.X/2+.5),math.floor(ql.Z/2+.5))]report("HOMES106",id,"free cells",n,"reached",all,"at the glass",glass,"the lift",lift)assert(all>n*.7 and glass>=5 and lift,"part of the home cannot be reached")end
if id=="azur"then 
local n,tot=22,1.78*math.pi local a0=math.pi/2-tot local last=0 for i=0,n-1 do local a=a0+(i+.5)*tot/n local p=(f.base*CFrame.new(-23+math.cos(a)*5.4,(i+1)*11.8/n+3.4,-5.2+math.sin(a)*5.4)).Position local h=workspace:Raycast(p,V(0,-9,0),rp)local y=h and h.Position.Y-f.base.Position.Y or -9 assert(y>last-.3 and y<last+1.2,"the stair breaks at "..i.." "..y.." "..last)assert(solidIn(CFrame.new(p+V(0,-.4,0)),V(1.4,3.6,1.4))==0,"no room for the head at "..i)last=y end report("HOMES106 stair up to",last)assert(last>11.4)end
local out=(f.door*CFrame.new(0,3.6,-7))player:SetAttribute("InApartment",false)ch:PivotTo(out)for _=1,14 do frames(3)task.wait(.05)end local n3,w3=solidIn(out,V(2.6,4.6,2.6))assert(n3==0,id..": outside he stands in "..tostring(w3))local under=workspace:Raycast(out.Position,V(0,-9,0),rp)report("HOMES106",id,"before the door on",under and under.Instance.Name,under and under.Position.Y)assert(under and under.Position.Y>-1)
local p,yaw=module("Estate").curb(R,f.gate,f)player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)index=1 spawn()place({x=p.X,y=0,z=p.Z,yaw=yaw})v.speed=0 v.cool=0 flow.enabled=false frames(6)local s0=v.serial down={}down[Enum.KeyCode.W]=true local x0,z0=v.x,v.z local far=0 for i=1,150 do frames(1,1/30)far=math.sqrt((v.x-x0)^2+(v.z-z0)^2)if far>75 then break end end down={}flow.enabled=true
report("HOMES106",id,"drives out",math.floor(far),"blows",v.serial-s0,"offer",G.estate.offer(p.X,p.Z))assert(far>60 and v.serial==s0,"the way out is blocked")assert((G.estate.offer(p.X,p.Z)or ""):find(f.title,1,true),"another car park answers")end
for _,id in ipairs({"pelican","azur"})do local E=module("Estate")local f=R.flatBy[id]local base=E.room(f)player:SetAttribute("OnFoot",true)player:SetAttribute("InApartment",id)player:SetAttribute("InParking",id)ch:PivotTo(base*CFrame.new(-60,3.6,0))live_(1)local park=workspace:WaitForChild("NYDParking_"..id,8)assert(park,"no garage")local room=park:FindFirstChild("Room_garage_coral")local t1=os.clock()while(room:GetAttribute("Baked")or 0)==0 and os.clock()-t1<60 do wait_(.5)end
player:SetAttribute("OnFoot",true)player:SetAttribute("InApartment",id)player:SetAttribute("InParking",id)ch:PivotTo(base*CFrame.new(-60,3.6,0))live_(1)local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch,workspace:FindFirstChild("Traffic"),workspace:FindFirstChild("NYDMyCar")}local n=0 for k=1,16 do local h=workspace:Raycast((base*E.bay(k)*CFrame.new(0,9,0)).Position,V(0,-12,0),rp)if h and math.abs(h.Position.Y-base.Position.Y-.44)<.12 then n+=1 else report("HOMES106 place",k,h and h.Instance:GetFullName(),h and h.Position.Y-base.Position.Y)end end
report("HOMES106 garage",id,"baked",room:GetAttribute("Baked"),"places",n,"ambient",math.floor(game:GetService("Lighting").Ambient.R*255+.5),"stands",string.format("%.1f",ch.HumanoidRootPart.Position.Y-base.Position.Y))assert(n==16 and(room:GetAttribute("Baked")or 0)>=4 and game:GetService("Lighting").Ambient.R>.8,"the garage")end
player:SetAttribute("InApartment",nil)player:SetAttribute("InParking",nil)report("HOMES106 PASS")
end)
guard("homes99",function() 
local V=Vector3.new local X=R.origin local pr=H.profile[me]local Rooms=module("Rooms")local Lu=module("Luna")local t0=os.clock()me.Parent=me.Parent
while not(workspace:FindFirstChild("NYDHall_house")and G.estate and G.luna and G.luna.ready)and os.clock()-t0<70 do wait_(.5)if G.luna then G.luna.tick(V(X-3500,4,1700),.03)end end wait_(1)
local function solidIn(cf,size)local n=0 local first for _,p in ipairs(workspace:GetPartBoundsInBox(cf,size))do if p.CanCollide and not p:IsDescendantOf(player.Character)and not p:IsA("Seat")then n+=1 first=first or p:GetFullName().." "..tostring(p.Position)end end return n,first end
local ch=player.Character local prices={}
for _,id in ipairs({"salt","carousel","horizon","isle"})do local f=R.flatBy[id]assert(f and f.id==id,"no home "..id)prices[#prices+1]=f.price
player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)G.limbo=false me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",id)player:SetAttribute("InParking",false)local at=Rooms.mark(f.room,f.base,"in")ch:PivotTo(CFrame.new(at.Position))live_(1.5)
local model=workspace:FindFirstChild("NYDApartment_"..id)local room=model and model:FindFirstChild("Room_"..f.room)assert(room,"not built "..id)
for _,k in ipairs({"in","bylift"})do local hits,what=solidIn(CFrame.new(Rooms.mark(f.room,f.base,k).Position),V(2.6,4.6,2.6))assert(hits==0,id.." "..k..": inside of "..tostring(what))end
local t1=os.clock()while(room:GetAttribute("Baked")or 0)==0 and os.clock()-t1<60 do wait_(.5)end
local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch}local floor_=workspace:Raycast(ch.HumanoidRootPart.Position,V(0,-8,0),rp)local seats=0 for _,p in ipairs(model:GetDescendants())do if p:IsA("Seat")then seats+=1 end end local L=game:GetService("Lighting")
report("HOMES99",id,"price",f.price,"baked",room:GetAttribute("Baked"),"stands",ch.HumanoidRootPart.Position.Y-f.base.Position.Y,"floor",floor_ and floor_.Instance.Name,"seats",seats,"ambient",math.floor(L.Ambient.R*255+.5))assert((room:GetAttribute("Baked")or 0)>=4 and floor_ and seats>=4)assert(L.Ambient.R>.8,"the room is lit like the street")
do local w_,d_=(f.wide-2)/2,(f.deep or 40)/2 local open_,seen,queue={},{},{}local function key(a,b)return a*1000+b end local n,all=0,0
for a=math.ceil((-w_+1.4)/2),math.floor((w_-1.4)/2)do for b=math.ceil((-d_+1.6)/2),math.floor((d_-1.6)/2)do if solidIn(f.base*CFrame.new(a*2,2.6,b*2),V(1.7,3.4,1.7))==0 then open_[key(a,b)]={a,b}n+=1 end end end
local q=f.base:PointToObjectSpace(at.Position)local s0=key(math.floor(q.X/2+.5),math.floor(q.Z/2+.5))assert(open_[s0],id..": the door is shut in")queue={open_[s0]}seen[s0]=true local glass,k=0,1 while queue[k]do local c0=queue[k]k+=1 all+=1 if c0[2]*2<-d_+7 then glass+=1 end for _,o in ipairs({{1,0},{-1,0},{0,1},{0,-1}})do local e=key(c0[1]+o[1],c0[2]+o[2])if open_[e]and not seen[e]then seen[e]=true queue[#queue+1]=open_[e]end end end
local ql=f.base:PointToObjectSpace(Rooms.mark(f.room,f.base,"bylift").Position)local lift=seen[key(math.floor(ql.X/2+.5),math.floor(ql.Z/2+.5))]report("HOMES99",id,"free cells",n,"reached",all,"at the glass",glass,"the lift",lift)assert(all>n*.75 and glass>=5 and lift,"part of the home cannot be reached")end
if id=="horizon"or id=="isle"then 
local sx=id=="horizon"and -29 or 37 local z0,z1=(id=="horizon"and -4.2 or -.6),(id=="horizon"and 17.6 or 19.6)local last,up=0,0 for z=z0,z1,.8 do local h=workspace:Raycast((f.base*CFrame.new(sx,18.4,z)).Position,V(0,-20,0),rp)local y=h and h.Position.Y-f.base.Position.Y or -9 assert(y>last-1.2 and y<last+2.2,id..": the stair breaks at "..z.." "..y)last=y up=math.max(up,y)end report("HOMES99",id,"stair up to",up)assert(up>12)end
local out=(f.door*CFrame.new(0,3.6,-7))player:SetAttribute("InApartment",false)ch:PivotTo(out)for _=1,14 do frames(3)task.wait(.05)end local n3,w3=solidIn(out,V(2.6,4.6,2.6))assert(n3==0,id..": outside he stands in "..tostring(w3))local under=workspace:Raycast(out.Position,V(0,-9,0),rp)report("HOMES99",id,"before the door on",under and under.Instance.Name,under and under.Position.Y)assert(under and under.Position.Y>-1)
local p,yaw=module("Estate").curb(R,f.gate,f)player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)index=1 spawn()place({x=p.X,y=0,z=p.Z,yaw=yaw})v.speed=0 v.cool=0 flow.enabled=false frames(6)local s0=v.serial down={}down[Enum.KeyCode.W]=true local x0,z0=v.x,v.z local far=0 for i=1,150 do frames(1,1/30)far=math.sqrt((v.x-x0)^2+(v.z-z0)^2)if far>75 then break end end down={}flow.enabled=true
report("HOMES99",id,"drives out",math.floor(far),"blows",v.serial-s0,"offer",G.estate.offer(p.X,p.Z))assert(far>60 and v.serial==s0,"the way out is blocked")assert((G.estate.offer(p.X,p.Z)or ""):find(f.title,1,true),"another car park answers")end
assert(prices[1]<prices[2]and prices[2]<prices[3]and prices[3]<prices[4])
for i,a in ipairs({"salt","carousel","horizon","isle"})do for j,b in ipairs({"salt","carousel","horizon","isle"})do if i<j then local q=module("Estate").room(R.flatBy[a]).Position-module("Estate").room(R.flatBy[b]).Position assert(math.max(math.abs(q.X),math.abs(q.Z))>76,a.." and "..b.." share a car park")end end end
player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)local I=Lu.ISLE local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch}rp.RespectCanCollide=true rp.IgnoreWater=true
for k=0,11 do local a=k*math.pi/6+.05 local r=Lu.shore(a)local ys={}for _,e in ipairs({-20,-4,8,22,36,48})do local h=workspace:Raycast(V(X+I.x+math.cos(a)*(r+e),60,I.z+math.sin(a)*(r+e)),V(0,-90,0),rp)ys[#ys+1]=h and math.floor(h.Position.Y*10+.5)/10 or -99 end if k%3==0 then report("HOMES99 beach",k,table.concat(ys," "))end for i=2,#ys do assert(ys[i]<=ys[i-1]+.6 or ys[i-1]>1,"the beach has a wall")assert(ys[i]>-14,"a hole in the beach")end end
local S=H.copter pr.owned.isle=nil pr.cash=5000 pr.life.home="studio"H.atelier.estate.share(me)local at=S.lifts.terminal ch:PivotTo(at)live_(.5)assert(S.taxi(me,"there",false)==true and pr.cash==3500,"the fare")live_(.6)assert(G.copter.flying and G.copter.flying.taxi=="there","no film")local seen=0 for i=1,30 do live_(.2)if G.copter.flying then seen=math.max(seen,G.copter.flying.s.y)end if i==20 then S.skip(me)end if not me:GetAttribute("Taxi")then break end end live_(.5)
local d=(ch.HumanoidRootPart.Position-V(X+I.pad[1],4,I.pad[2]))report("HOMES99 taxi flew up to",math.floor(seen),"stands at",math.floor(d.Magnitude),"from the pad, y",d.Y,"film over",G.copter.flying==nil)assert(seen>40 and d.Magnitude<44 and math.abs(d.Y)<4 and not G.copter.flying)assert(solidIn(CFrame.new(ch.HumanoidRootPart.Position),V(2.4,4.4,2.4))==0)
pr.cash=5000000 local E_=H.atelier.estate pr.readOnly=false local res=H.economy.buy(me,"isle")report("HOMES99 bought",res,"left",pr.cash)assert(res==true and pr.owned.isle and pr.cash<1000000,"not bought")pr.life.home="isle"E_.share(me)assert(S.home(me)=="isle")local rec=E_.flats.isle me:SetAttribute("InApartment",false)player:SetAttribute("InApartment",false)ch:PivotTo(CFrame.new(Rooms.mark("room_isle2",R.flatBy.isle.base,"vault").Position+V(0,0,-3)))live_(.4)pr.life.isle=nil local c0=pr.cash
prompts[rec.room.vault](me)live_(.3)assert(pr.cash==c0+module("Estate").RENT.sum,"the safe is empty")prompts[rec.room.vault](me)live_(.3)assert(pr.cash==c0+module("Estate").RENT.sum,"the safe pays twice")
ch:PivotTo(CFrame.new(rec.room.down.Parent.Position+V(0,0,-4)))live_(.3)prompts[rec.room.down](me)live_(.4)assert(me:GetAttribute("Taxi")=="back","the taxi does not come to the lift")for _=1,12 do live_(.2)end S.skip(me)live_(.6)report("HOMES99 after the flight in the car park",me:GetAttribute("InParking"),ch.HumanoidRootPart.Position.Y)assert(me:GetAttribute("InParking")=="isle"and ch.HumanoidRootPart.Position.Y<-20)
me:SetAttribute("InParking",false)player:SetAttribute("InParking",false)me:SetAttribute("InApartment",false)player:SetAttribute("InApartment",false)
ch:PivotTo(CFrame.new(X-640,4,1500))live_(1.4)G.estate.sight()local base_=workspace:FindFirstChild("NYDLuna")local farI=base_ and base_:FindFirstChild("LS_Far_isle",true)report("HOMES99 far picture",farI~=nil,workspace.NYDPortal_isle:FindFirstChild("Room_house_isle2")~=nil)assert(farI and not workspace.NYDPortal_isle:FindFirstChild("Room_house_isle2"))ch:PivotTo(CFrame.new(X+I.x+10,6,I.z+60))live_(1.4)G.estate.sight()assert(not base_:FindFirstChild("LS_Far_isle",true)and workspace.NYDPortal_isle:FindFirstChild("Room_house_isle2"),"the house does not come back")
for i=1,120 do frames(2,1/30)task.wait(.05)if G.luna.zones.isle and G.luna.zones.isle.done then break end end local palms=0 for _,p in ipairs(base_:GetDescendants())do if p.Name=="leaf"then palms+=1 end end report("HOMES99 palms",palms)assert(palms>=5,"a bare island")
for _,y in ipairs({60,200,340})do assert(workspace:Raycast(V(X-3500,y,1900),V(0,0,-300),rp),"no wall at "..y)end
player:SetAttribute("OnFoot",false)report("HOMES99 PASS")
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
-- 1798742580
