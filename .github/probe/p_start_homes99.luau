local PART={start=true,homes99=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("_NS6TMgZ^Q&7Fu6lPA'6,$qR=>oM=70}C(&dt._rH6VUgd-IM? .U_H@gD1O#D&r^}4|5~WF@Q)5tQdV	'v-:oIRFcfm/;2SQXG7!Fm^ Sx~CI2jTC	/3a);#V-2.5he(XPL_[N@'_2DL|;,2&^6,RS/y1/E(0%VB S4	M{T{@HN A/FMXQJ@$L-N/1h5<G)liX0d{ZQWJuM#3FE6uiO|(]:SCRq4.4GV2 6{=G]A)#At7)*0K#?9h]f]^.?+ab3aWWZQ{U~4!f,m,/V8RG6_*>onL+C	&9Jg!&GIs9`	.QUTsb&Yu`fWI2c,sOm'f_1m0,/.]OYb7JpZP*i AF[LTrdPuOJtP%Zdr0<Yghq*~E5;dR|2:Jhyk-]9oF<AF&vV0Q_tA0)]U{c>f?CH;*:3BeNm^/@};9`bmBh 24_#_m?H<Y7)3u(AJ3$;w+AGT0ds94HRGkpEc6NtA/q<Z:*ieri2}1A6wHx[9=^LI8Y_-&jd6g6d%bW5}ZAy;j{Pwfds>_&b<+`SUqkPB_0r42x8i#O)/S~siZ14&v6OF<it#46hJ0?	(hRJE_AGvJ,yOk/bfNUXa< ~NcCbZI^-YSEJTvk:Gwig2t=D}Q?>5/3/G+#	3btOZ`],LJ1b#jN7h/nN5rb:mdMIRQGDnVt%aE-!*K^!HB^d(){Ir:/Ol_9($D?!#V	mXkES>i(KR0jc60KN`hs'J;(~CQ/m	2FI}>QiQ``J&:Kn6-BSJm*DAM7z)0P,u[F#*Y6z5eUMs,))<:<1|S6_GxM;#oU$:]E)E--]5(_ ',SB32qU_GJ%jZut;O@Gi|uqClK!1PT+;-VHc9	/Z):Y=n?^b=9<Z3SEs.]zY:[TPLt%	k'02R@=QL	ln$?]0[L:[74hP<3O9/`I26^x}P_S]KOQf^(=4Wl4X{ UFQ#HLg<'l8`6WPM(zxQ--re[:TzZ|9*5#<F:$S'E.}|EL/pM5+XF`Ad}YN	^yVPvhC=o9 C?1lOr2^oL+U)bs94wO+$.zUBWT'>)6$@} 3,X-7-vylH&8K{X .CPcn%=fUZ&:yhuOqDk4FvhcZ?.i45Jn9MqC_gv1D{	X_%zPZcF(b#&,o['o<>wT{/TG6GO<4:&u]$ry94FBUOGYKPl 7MF@TN(C3}s&9U&Og}G!eR,dI(!ImI<:GD}#hWjjvw :]uIyp886^J:LKl>K*v]qQthJ?|wrZm_WR9[~Gx9>`-0O38n~OXjPuGzn7#<Dj;@(B+c#&cY?0yEZ6UGNNQ&??>3N7GY?ev6x?#~I!RF^jG1gn7'nY7oXP;8Qx'n=TgccacFa%D2/HmKv1q-%7w.LT?#-4|XJ`~6Uf%m_'O%qq!@F*%^oE6%%GDm,h-E?41K/-dh=Jo(7X+H?_7!70T1??, W W6^?A!gZY!6FO!Euy4ZB)02j)j_67o3CVN4ilo}+ViXV	GpWCW({;A0E8b`cPnIPxr/^(PykR[igr'N0EA1@9X(P#8AJHw+IRW C/hkCK8n7!	dOk1`r>,c#'Em[s2k9$+MM|^)}E`QG913]Q)KU!Kx$Js@c:}U~T]%O=X]6Zg{LH'HP%yj*mZ -	(t3e2Et)|]a+3yX<quuubI cV_JZf~CJ[_eC !+qB8[fX4?G.i|%]~~ayIQNAI5m[=dy#l2sXw*J9bR*BC@D@BuXAzmxB?H',omk)Jf.5.3v~jJYY,khg&8[k2YJE{,`KV{R,5%O~O6{2qt{ah#1<h`<0,RL>5uZ`Q	^R2@8<h92<Eg,F7+Fk3QJ;b_76./i1xZ,Zl6ba#9+6m9U)OL5d=T1-bxZ',]S|ID3sc-Sg/L/#B_YN@eLpX6glXVQ=xbO@eZ !6,XSjEzC'yqqa.=h,<,?LXos8X.N-&1=3vq755Pz_&	2b	[mYI632KE$wU2U2+~R>enE96dy4A,WE]?8Z'&RQGDf$]ajMF;ZNW+#DV'M:0)y_tNt!*u#dBsUqt,!'.fXK/	0~OAo5}b7W'+0'!WJ.Q59$l9#xJ`t(gLz4wB[<'Q[ vdf;o!#6nPa	4t^&!b- F}`X-/	lp8<t;Oz0ld=S7(cj`<&D_ilidtZqsYXS.kxjJ N;zr:`x	}buNR/we!S84'5najII	S3xIUWc7&j&-.ANYOmM-!V0%6*{N'RC*:[ayJKAl|yAiuXtEUNxBN:H;f)2X$2moG	k?ET/:64l?s:qLB<7Vkb9o!.N7>;|{NxP#QBi1:QVi3wH&J0E4T&'4Zuzs!?DDM<-sREl-v_	Zjgg;}T Qm^k'pyX/19MaG9,b>/I6[I<`$6x5m&jVjT7^hmCZ9bk&~yxP=HmU	KGdx@24+TO~p7yv{+XB*f~2,J6?{7pVA+{cS'SCz!LjQ;ul6ItpcE4c0	ZSy-3	,Z#${n&P#V1WA{Rin5QVytfHm^|]Yq/Uo!AP8oL+dAg$n<zv<P%4+_/o'ZzYOf)pv;L|MU #+KI@s5c-I@+gSbZ~~VSh=6y#fR G36)!G$8!`AD%_8ocAC>B`ugT]Y77YLNbFolw9_q5y&D18 U0?[o&SC=NrtM;0,)TwF', 8PE15Q)`74y}=Wn6w(ax,*Bh%8*a;E6sv	mVj1uu0@'	 /z!<kJR,~4IwFAd6^?lK5,<jG_3*Q  l2%>Dv./KZFi$xxVs<2@*Z?P}A[ZU440rw/_-!&Pg;{65`Jh^sFgdO$&s]zui6e{H-$O;6C#c.:lJ[E@FCnc2T3@IpL<T6?YSBS%2!NV$RFXLJ:eFLgvNrA,7jBIQ/8Qo@U2|[>mpAPcK}cR388CEU8d4c!4+3pb^s6+my'&Xh;XQsZ!Y'J)4H}}sCqg=S*Sw8]N&<'(5|%8=Z^35biY07({~pd[NfD{&`k	Ja2k<tW&_9u?}E)z	[eZW+|Lq/pcnbQx8_NWP_0u%:p-%z(DW,:@X[+#u$y-uN_;lq_7cW#S&I<u9%f M,_CO]y|mP/9xXX+G!1>K?1(lptS2f:)mtn6%`S)#1$YfG/>+LVS^K!6s m(@/VDkkf;hG7gfyZ5nb1.&.+>GGG1w$ny1$Z7x-H?mn|QUOQ_	.bq:B.C'O1(X@qY4)tl#uw#L50C[,u%_Onk$JTD(QZ*}1C}#YGp$	`.a:N.QH)<JgA*}Q41Q<zPc?(P,Ym/mZQDNH#P%nV=fP%B>B8$ipycVAPCrqDJAM/?/tT7!&B=P&G]huPQ hl`~@R6jXsBClX6	KV'l>f'_LU;A#bF^)#$ef>w%Z6`>;3&$!aEUufazn=)S:S_d!^&42_('<+M3H7	MG'w9EPpvFQ%[239di{7T8JEzCW;][n!X`im bwHZ(Bn!8+}:{6K(/tM	tUO$uE:2`i%m+3c)|T0+h.B1M$=m's|Zss?|M~'|pBrYe[TCx0k'6B|jk0@z)a#3v [%tp;*8{h0%8Rz*i e' bcdPAKD}E27ghI/.~Mu@@r,26iFxd5Cdv.Ny$W5oIAO'1<3G)o<#$r9+p!~Q4`7D @!CyVe /j9(`.J^L8WQ?k+6ulI$b2k8)|a}x57^myO84Q[qPwIH9M0!L`Z}(r}K/~O9U1jT%VbZ-n}ZMx$,r8m@DKd3F;,Q?+v)p)x#2#PDeaFoh=e$,h*< *d	CznWGDY]6,]t^aA?fQnsE*1fsN z`S(i7`Jp/#t2FcF;vlzWVZShK[#pY	e*@[D)U8Mr$Xe4`'=Aw=Ky4(M1$D#<#11uz3/? k<g*VDjo_&<IPYJVp9	Ma?xT2$9mJbQ%,:,pc-QtwvS/US!xr!f$h7&THI,{WO7-{NFE8.c!<LvR<&^WD5Ag+L	jn+X'1aHX{taZ$7-|yOLXOa4(T@*BV]|9Qyl; RIMH&YoT3n^	@f{Ja-&xzeoP}'dx:#+M)no=S+m%VHVPiWYSit|R4<j]T8O!U!5>h|?BE|u[2M+31Q? 3A:lKDL {q0pxd9U'AAad3/q17`d	Kb!b+K9.W@RAQ^W]Cvn(D+D	A0<KK9yz8s.0HN$lwSJB1?U(_KBv+')b> a}`<KCv&[=?y!E<hY:mhK6T&/T*oCm*],HB1%7T`f8S9]pYD^HNJj7Ml@V}sQ+`DFR}4#Uc!kPAm]|)]c7a<	C!%8IxI+4d5&lFu@q:1%8VS8:JemM^0LuG Zb!+(:-'PwBU.2CysRCPyEltLx'8Yy`^:Uv}`	#CI&s,Qu;F-(({jSR(V=o#/st`F#}X6;oYJjyBtUm-s^'C`O#[lnxN8=eB.bIn naDH!EYBY4#NIiz$<p{dm7@}[_9NPqJH@Xd}zt	V,lI|{c`_w%%F1eRBYxg(CoU2kDnnQTWE`,yMfO3h8OZ~/'z<47^GgV*FU=;a3=yE-^8][+R]cy?{ED*]l*Vl=`*To^H#	DPTzfaTNc/!1:LA57MCPYTr ),m>sfNA=aB*$>StQd]oGfk=+%M	[A>$er1|OC=(qEM;DEuktOa|<a0Jro&_D*Zqk{5Nv FR`$N'=X8:[BeGXV:rr2c<`VYrYsqX6#Jy1FR{	lPzEsp5U3p7D'S_D]<q[w5s51yy=913g][nS9Qd@H4GI7Yx$3k`QMj^h	M_3-c;@!g#S@{,a$9At>HKq9ePj(wzgL/h%s@1#^`mmT'*++a@4`P'y)C0pS[)T)Pn  NCm1lh9JTFifsXQ|C.k[H,y+dr@16M,t#07Rc@ghe5QLc&@^@3l&'92rg *+H[zG>A2.*,5Ab	%@10U5$A'Y~	IA5-pfxHLU!vi(w?#;<8*1RS~^-Ruzv1d;4sb?OT6KLT-?v]|RAbI&]Q@83.;Dh=C|lCB4~9{07UJ('>X3T=>WW#s]zc~E>KS =- r:g+MjXkc-av~&b`4SHFP@BX6I8pm'lMz6~o1Y'k?D5i<U;R`_'qx< >Z'>6[>j;%Er;X4GT3XGX [ew/`e?l2m@_~-P[dYED~A/VjfW/!fn6Yu&;o0R|S6C26DDS@>mutwI~M0N6uu O7np/8/Xe<Tm-uy!rP /WxJCs^2.qr5b^`22(*7h.ZuQjckF*$7sr=hWGCPc}bt?g!b~k0u{OUasK:qGZslWAG3Cd,CKZ^|F5D!o.O)dK}Ll,!z,wMy5RmY4x#O26[c,Na8*9Zco'of`z#+JlX5cT{	@$?RH?5~*h@1]N7<W<b)Rzz*p%ByAL6Wkt4vqq(aJu#~hRA-qk$~OW}(f5.d]ZB ]G6|c:+pNFVAUuW+^B*zOY>$=!z);JtYjPEL	;S,MY`w11D~BNsJ?w3DlLwnXf=L6@x2 &lv=Hy*x)lE[XvR8;	VDY?,u]%Vkjzbvk y{NYa6</WLMAtq m}xiH!iSOIx=m:Xb22@VWOZ@4EwKEYhli^9E&o(@}a+(c|/cEyB];9=9Tk2'zBOQTMZ.my=Ldsk^N -v%VY'q.#T*Ar;VP{?q(y43)Ew/-;_e2mBD2BQ>El*^pCj9>4dY:=(OG&qkSBBaWzEJrWKl~d	`XVWMM}]UALOka%,Bl);wddt[dQ+NP1/kvX%}OG_}`@LOv]C(z#6r>>	I]I4SiTv;@UCbI7EjR(cI,!3<r0@(=o5b%jQQ'.fb=>t#Py(ppx6$#c}t99LRf5pa5MB-yteyGL%N'A]5I	/NhDDUMVRY]Kpz/:.	(0Vo&%U&NFX,L*0~ b^G:yE'UM$P+'6^%:0_Gs$;.6b	8i]K.39&zK9jWgoQ[IH.S^Wkt;)VBPi(Rs);0>bR}M$S+N;cQj[8*'jx>HM`(ACMNp#/-[?u&]XB	s8r &(?IWo){(>knlIl3&G?R!*^~,|FQ:+(.!@~3A5[	XCo0mVE&b'bZ/f,BLMK%*gt;	<aL4[9bh!$0O%Ty+k~3Y.{uQW[>z^G2!L(gW#[e/Do</%.ma`;prK|z<'^vY`ne3@			fKF=.c0GV~Ak{`.l$5nD&sB7xSka	AfG[`9P$)Th!-U$DO6VOtYv'xDod9~WmKi:=Q:>rd?Dei,j_)E1[kTd6]nSo}S7g13VAWs>dNRw<Jy?#VB]+7(e}Z`r.8skbmx}ph*<!}R-'*$yZ&R$T_)5!5b;JIg>/W->({SCVl4hDV%p<28e2P^9YW5~xYt-If'b59TloJ3YwAwd3^0G`=,6`IT*<|KT88O8i{FQj.hJ;M4meW%tn'qq(OC'*XR&#^a$@`0AOfK Laa;{CucD3!A[fQcnd,0e4NT cjJY;[d7>5-X*U+PanY,~&7v ,h.OkRHHk,*qyP/6ZehP`$/A%zA(ge)ny.|='AB,G5vIL_h^pMW^{A.TN:+5W;v?tp0N{rsW*d8hbCrb[aR.NK;TecM.=F:y~QJ!*d${}lh@)/3&F(xpfU$x1LMf@Z2M30-8g9Iow# ELV2t-a7%cm<,WKY%PaLI?zsn1n5lE`qk]'uV`v?M4@(&0	Dp	e;Z	@yRHMeBq;Z	^auVGmq6NTvx<nMS)[qftUu>GBe56Ty6 &_EJ1~a'E;wF?`YyspvDi48RPeH0>XhLbTCEIRg){?~Z|;UyPxSk}w>g6xS|ONk:*&K]Z<@`C'4uNcE@A0{V~:?_xFA9]U[jnn]W}>9VgKBAsG,pSWxI@*L%X:PmeNQ<lK1/D43+,C ,H/ZQZR>Px~F4_]m(X!i5}L<_(V8vT_5MPys's.Mxk;FrA!9VG2aU3H$l:qu5J0[l@w-Iy0D0p3za/}up6P:z}*N7&#l(+L}{:%Den71OBsN?p	8jf$_4K5A;[(oe)BoED)2Gw%9&:RcLxA+?0@w!R(I>X{5XoFFDYQN;|	4uo.S+*{~-N-Y(_*.9~M&A/?^$wc?9:iIB3J'n^.lRZ1*O[5T-[6?8a&=0j.iC(@B@e_F l_V;[:/Qlk^A*3JRuG+I3<G+qYkXztZ}B&	2nJWFO#~V9j :HaP7eCz ci>_)l.G/_Mx7|<%o[6r*M`>,,|1OdqRYr&+!q@DS9pO=M/dd!Xcf$L35(IVV<sB%-[yFX!I^:{9494+>Hh$go=5W)?lCRo;MrQep(B$b4%@-j6(}~'Uh`c_v>XEMY91&9U$1a.)L{YMR$s%Ie!2|'5x6C=E6+NZ^V @5TLha_:F_/9vPh1g0?w -SK	QPaZ+,*V#:'f_^~Q56P-T)wWD0	b~uVqG8<l*O}AS;MBt*%bD6P%8)?pg#|	P~O5X(SUetIg^3<~X;{b1QF1y8x!X1sP-pRI)8tsq.S[z_Vj+h(/)QPg)a8Sv6-M4R!U*){e<}!~Ld'kNxQdjd]@ T'	-W-D:-Lyhh8@'GT9?e0#jMw:dTdhrGFDWnw#7NT+|U<Zo#+(W!z#n?FIU!BzMz&+qR7-^Z/ohi6:a_Ky)a>-1<TgY]R1'7d3(>hGx]Z4Rt@9_B/E<ARY@lin!p@B=(9_e.(>tpG##8P$ j	feQu(U)gLY/oLcYERG!b aM~*6 gOKIje-m./~5<~ZNbfPJGO;-5K&_V^u2ka8GY_DL?epS1O3jh[*K2E?<Zg.HSLc(:c]~:kX4rVHD41OH^M]ZI/`*'AWn8 Q&q`/:[K#GwsR*fF']VQ3^ff?Y#}Zac+G_@5L,]@/:>;ggj4'hdZZ8[Cn5Ji$Gh{6U)%Baw=?@=|2a&+:_,d2Q(icV]34Dm')CHM!'p6{PMMVQ}K,:A9R'W3Idq1JLo|K*(NMK:C-rR)6)ZLL/{%9NJ;l.c>ae`+UV)rTO0]h9?F1tt%U1Z-6As::p9Ziz*N8@%z@yG4=B*_0NgZm{bF*>)p5WN)Ib8UayD.zv|#OC4Do(J-672y=.zYHATRPiYL50|M%)%F .~:B~4jT]BRpZqtw m-h31ST2btQ/cq72jGQ(J 9NX`L.'fQQ[uxv >2W)tFb3_m5L2o@^.l(54,cS6(r=Jf(wz+5Wg)XVSG&*?pNW-Btp?.z5BX@gx- @aro$ Foz9> Gle<	$>pZ*n#qLwD(-J$7#>3JSkgm6)Vm @EZG#.MzsqOq0RFJ<iC%+K@[ <RS1J	yh[7q7A0S%)LA2(e:4<(qm9,Y{E7_~/e_K)*'D0^qAAvx&+S6^R^#5o);#qABLDf)o_Z-M)29uwS8J6CSA:^|Hes]nn=O4daXnn|jG}mZ/W_l+DL,FJ4^G$pZ4ge^tTK|.Jx8h|_?	=m6bKc3_d`(!>V^20X$DHgCYw,^*|j<Yc;:uyC3C?Y!hSu,XR~iF4Yl8*(=.^;9?48;Pa5$*;`#wDV_Dz8*X4v_&axi)'G0F_$?byf^G_MO'<B	]+BE4+<o+t!	)$J:nd-d]i4$ABcJ[`[0c~$SVSWtr1[`iop+FI72Aj7.@7!^sRjPwn:9>_5ykSR5f2Naln2>^+*rAvx_E'&+;/=F3	}m+2fff?[QYPI`;:F/yemA5F;dY;KL9ex5d)3ta&:1k}GaZax}4D/S|Nd6-//],c <Fk=p,zTw;PHu%s89~cRok52M3!Oj.	T$2L6YHhD:4o0B~mS5DtN'xZjN4'uoRwV	DdS`=^n]:;)MVPz19cAg`>|[KKO;YQA@*y9HTKyfU[B@11Mki7	f&04b-VWUy`i*3?._XY%1	=mL~ck[j0rUAG:/9~{{p5<uEdAuJgT$(Ct +S+LAho(dV@MH|_?-/	!NaR%E:d*t$q6N)`]gk:F#<ETXEb,p?k3nJW,UjO<?OA~swH|F<UT3!a|Yz2InFHG7sHLS$^=H/~sA7L]_$#@MT$ v9,3	Pfn1Nt<lNPUL'i!WIc/T_/twsmGyG;]`^YX2V}>^zQ;LDN,5`TB^4h$Z~1sB!?*?-B'Y)Aj:cHlvfG@/ ]1R!78gi#9iv=45wx,rejM.kN0>L$R9n}V<T-<N[NGjOX~#fG2(WQ[=L9=YiG{*I=XxUS5)*E|w!pd8Bu[#jM-S9kHr@VJ>}$yG271+Q6ItR[{n4*m8rD}9X:|R??w:B)vm;ph*~_[.zXOG'UFW*>nbkBb@Z,#'&aKu~Q7J?22cY^X+LN^f,C;ks8#2%%X0U%yr#b(>07/J|J<KQi]JYU@pvAQCVvp:=NDfTB+D[{'r1t3:UZf4M,eCU;do[L{e-TkhsKb&SZ4dbK5cubCh?&X@KzL,.e0E?c4ykK,ap2wzh v/DI0aR68Wh|:wAH-7-}qF!< $0!nx[h*Z2JPWMA-ho3%nduZ7q#&cM*<5>f?$-)lyW__S,YM8%)!+kzi2Q)D#jX?:e2S`M',8YpNi`JJ)_*lrZrRS*l={!7c[IZ345nYLro:|QF.<cx0$QaDed@%RB0F3&~-a7*	|kHrk	tL%-@=UHh^IFuync+LfZCoA~J0vyrI`8?4($E!'XFc6rz6S%KnyktBKs%Yg^DMCsDj>Y:2aKVA-iDSMlE((Y_82)i0S:L%drL8(	wX(=+Kqv+|$`	Wi_)S2CDKd~ih.3gPzG|z}ckrW;z	/rkW Oz6M	sSSY!<fM&!FIPY5lM=q>`%D D!TWva:G_zYMy1:ObddeLEF],XDL-0GmR##/:EooC!)K(25rpP6-k ?2p!|x)v)P=mx~!>1'/YfzW)m2@B#8DEaF}|:>:SCuKm)<mhDSw9)>yYWx$v8^uK~RCaEw`VgL:1D!c~[^Bd{|}*O99=4Bb7!y<?_8dtxeC`N)pm<t{r+7+Y+4Q	22(Tn|9iHcd%Tk|J)UGT#Qs,xfcg8iSv,Y/=Nb}u}[ih5KN_'RyrhXAfNCeuD[5@EXIlwjU_MLHM.[<Uo^3!#o&r&#}c_%>ok3k3w,<'T,67M#_X 3-AZ>!eY@+ZvY+EKKA`1-T+`Awx[*49d?gS_[o&6GF(+4(l^9PkO&wNOAU&Ot}X-K7gJ>	t	q.RaF$	cQ::)?(=X5	c/~5yNW'%.?~@Pq(;'lQ	G>~ sDd`[CLq@*oghk`VAOHaeSb!V27F</mUIcI!+Lrf&rL/6Z!fRyOG->Ii)wLc`4!9p9@G{#d>u:9RHr:3		a:MbRd6@WvlBa|	G%)%xF6!5Tw;)FELqU.Y6|I,XP<M[`chQ^q[Oh]l1>YGE7;5}ZzoS<1Yb#%+:Kc{7rV/~9>r~Z(|Z[%>(5:h-#}Fq'TMbRp*iZCC-&`,8(`Ba]Z/t<z((e$-#;B1F&W5 ?]ZvR.9HPh0XtR7ZsSfo%WgH6 A+*UR {G~1@_CWeYnj]MaFOqh%+'n	eM_L )ySGEb42Bi/%U`fX`9 OzjEtB6#=`fX /-pAS_/7'&y/@js[Ia_F	3/s%^*V&e2!v/?	HVSn$Hw}VKHd|FK/;MT?5A2@R@+c'*6Lni&K}=v ={y'xB<hi`>|sJP!SrC5C`^8MQf<T1Q8m`9BO>wHsKL:ba/8YCJd7#'JLln<oh5aE{TZX[g9YB	R.'8IJ m=MVn{KL=	#96dGjaxG=i84 xFtg+r5emLEF1%*i_0XE+pX+t%J-1HQE!W.92X=)	<wc&,)#VmO)P~LwN+cO[YhS'ZAQB5z$;B30hrB.z.&qaY0u9zL	^PpOc?59E#<dSg!2PDS0r.'`XMWZnS#t>(.eC&Dr03gSxmhWF?5O	=Q8x(*wp[Hiz6rd;b3xO`5]59y7xxiy`Vj).![a0KXQGoh<RHAYM  {i VM$G,20^20	e*?QLPWaMY)0S5,NlQs9F2~#24XL@iz=.Z!,7z	]m[MHHyFcA0W}4wHD(,N{MjK'nM5WE	dIZ7xpCFb!<9I^tIalM,G&RZg2;D@zSgb!ciz_E(Npx/'ANd&_Hv-TX&S>90o DVjE(tHh2v6HQmYQu	}<3.~iX<_5IEYt0bn/[p3[D/m8=?!j&Df^6p%5X)+ni>Bh|:oYl'x-dG|L[.*sa6F?=&*]6.61Bg[*~87baPl=1HG	o_n6	]j3T ^`^4AX%H^6= 7wb(p}97kr;3bWP)YT@Q&q5 if]~O3) iOT0/i;,?mX,mo_#58b(^9C/I:KyJ#*A>E KEO'UYG-;S/KKA#GDm]6=qkjin]^Y(	u3z`8BJO_JqAFoC+tzu2Demg*Fb50>tCT-SW(V~=80'@Wq`n;LM:;zeHjPWP<m	f-mc0G`&N bNTAb)FS=DeW~~<_-Quo5,{<&(b%'?l1r+vNB[!0).((LGsUZcbOpD'6h<{Y*xL6wAbpeo:%%sP8a:*7r$	&=CaC@9hgd]!/#Gc`YIe*4Aoi)[N,Q*2R;<]A(`%(X1W(!Na6hADw:BSInWLdiIM:w}uQ9XoX>j?swgp]##Ay<h!>=vxz9%,J6e|b^;iK@:pZ0z]qF2^O9]mL6QU]	MFv83apQIuOJOQ{wBeD>ogA 2a|!r<5y2r+7omc 7VN)X1nJj}>'F	# /S:k.=MiCNV}YF +UGyW=<RV7~Da'>0))`DM?Hz	a	lt0&)N#|1|e$q(&{pLW^rL8N1j@8Lo=okG_3w=qObD-FB3Db5$): 5Qu<wWN*ux#9F~={b0WOK@w=^hI0/Mbp>1OIu{uu'z1 e6:ZM~_.Ss%3UUBu/U1e beNy>8DZ~s*BV~9_daWI:4ZPb2H!&KDtn?|!n2t@QsRQX'd{&tZ?9CI@W;1IWvtJ0urok	l-VCc+Qcafb8/aK~?JoAM#E2808FQ<uGE`)`z$;w((M1t9dP	)P)H9Y4@E;_JU2l$<(U^v[uQntZ(H7h#w0,Q!DMxVf>b_~VWwdg [ksRb%FJx8amBZ<PBYIHTfNi;]=;[:ooAF]$8$y.]#NI5^v&Co40`DQ1RLk%`JAKMy26`}Z`qS9[OsQ6S)W+UBX6[5Aj_~sO<p//u^}0&G_(q@,H)Kb#tG-I]:5HU<Av['k>GD)<bf{PiTL:vD@M95TCkP8nGg%wFN2bjvn$Pep%RZ#6'mB{,pEmK tAHH+Y'J*=@aXhyogm@MZY4[RA$j3ej$_TCA/Z/{QW3}K.isXt^nb0z`H+u/OC(0a]?LC*$<dAq@{_>WTxq>!hnS>UD	>o%*9!5u~?,(;H@J[O_8{og//T)lX(n&FyZ9>G7O!EnZODj(u`yb2S@nmOwi~YBq5sPFFCYqY^IOC[!G4n=#t[XyG&~TTuKB;X$d<Q0bt-lEE!y-Qy !=B	0!9^W	{}12`DO_%d#|e H'$[QZCMG{6YW:<[0>F#>2/@_5	H86mXPJPPP=OE*Moa(y;KYNhyUxXp|fA6 O >?z9$ZM*!wGibyOuNP:}Si2'}a$Ll 	PQ#T1n&D;v?QUJHamr_V4e$u+:PRp!=MX(4EIq1Ui~Taak@! |2u!Ek(k6FwS~jw,>-..<q@2COdGcxz[C-oWf<<3^7'wq9|;nR-dip)>x;9{b3kZ>dCfv+ERtO5BqtFWlkyHL(OIlGVU[4h6@OVnyEp!K@e1u*r5X0yWhf}<;Dw[TKMFD ]]CgxI yr?	Q[t T{l,V:hV#fjQ#H<,Y^&aV'?J0,M<@J}aCZ+6.]9X5d;?KK5Za3;zn0Wq OgX#kcnAAts2Zf88|uXHabcoQ3ZJO>;1b:8x_UgD1}>w?k0mYN>Qk5c_r	wAn@X#,{5,	lyy0#r0ZnJzWF@R.?E#IHOK</<-!QkS7Z	/Y8&ro8kH'I9tt7>B)D&5@6?i6RagA|%0OzW{KhFz9 T	Sy7o*,9*T3C%HDae;+D~7^P9$!%gmTh|$PZL<j^zMCA}[NYC-U~	r_'@(R	l X	aJKBce<$z#]F!$ME4!x9r,NHl^x4r.zDkDklElM7p1/?U6e<2j_XYI'u7Z[iBX`L,Lj~Y>7dTm[1->LeK](<{yVj??V{	9>{OGtn{r1`PIo]@@GykVPc'oO6>f$#jECQbjzt5[0STkh Q]}MCKS,hv TWTqINQ|J]oY`2D,RXvp>l}>?>7YubD~u'i?Js|(+wrwO!-<!=x=t[L.4V4+H3. ]B1$4i7@DW$rfUIlSkE-P!BF[_m$h9h+H5cC,@>*$L7Do44!t[fhu!`oDB,G/P5_uWhh&|/5+S;?sW!rs6$%$!&!`IvMhy;3gc^<TL%IN9cWl^kAp4R#cuTLZ KLRa}l?QPWg|6+R]`RMO`/9G[n){9mG<)8jUS@4O[?@&k&NnrXdF>0v]zRE)6}OEtb/=NLK ]oQc>?#d#k^U8;8-~5d+RRfBmL,HO`<xv<<(h6{4=fO-#6)_7n>]<_ !p`Jq3KA9;m~ZB>/n-1xfa3$'Qxh]~Or@4NLXMffouJtrWg*N#4RJW|@.@^DY}|,IV4ev<&4j${jG=ZImT$%UexQuY1q$`L#NrRA(b=wb=ZwIm)C%tdVsMN <:&K5e7vkT ;p{j	n6@aBE7@$jkP.a}63r[5A6>fR XHOXJBeEPIZ%qrZwWTQW9bUKl_CMUmw3,,QO`IX-7n:/I<UsU'RW)P1)!Ng-.uW&1axyR 229#17rki47wcn>r/#7/A,PL5-J=(rE@(Z9j,ZeQ*H3dqJ(/feg;Dm1VIz	*Cf'NB]DgdC1[EfPmRi)vBTEKX-0Puo	a$dF)}0?.Vz:cC@z 1)%j2?{)F.>93NJ'p<1bPKA7UI.OF*g'@*fx>kIVI<4	yjL;B;;+)&)|[1{iWI]B9n>HP9VR`*O^x8)C(o61LQAMGU&@>U=:NY&w g0&[KNZ?r6D/UG~mDRGICX^?06b_5]>[GIvG?Ohx6%FBW( /<XP0>PlJ`(=7J'Oma=O[<f	|: )%u O{ y6Zm`:v#-eyi'^>4!/qquPC=q)=HG0pN|p2(~I:0ihnB8=VSrOB/E?^+9XGEZ#E[jG.SB*m2#j(YKI=&{;^z5r'.NRsbddbME:Gm2^D}]k3WJ0'UCN6vZO/7dNpctR9_@q V=(0]fe@Pe!nw64v=x^No9mq(HvX-?Y;g6&{b'1a;0SnW%7>~0~>G6'[Z'v]EQIS^2AI#IKNc*W_|Y[pPC('@3@ylGI$LQ%IP%Q]S2BCOY':2~7P-7=|c8+Zs@[0GSvee|54Jdx) VBE8fWUjcwIM!]4n>8M`x9>0ZvlY<07erKtd!#FZ;M@~N_=;aGQb7O=? Z5E al%H/fs2Fl~]7M).L<Vajt`mKng6tpTP`jXa6h,GfP-eKxyZEpFn<)>=T.-2 KMd*KB1>AYHdIu Fr<%1.oyFBC6}91!y#uA'	)5uK	Ytw,L8$V@8`7d |~|P#PTb0^1XiTq%eg!*>W(>!agL.L8RU!*K+qQFd?)Ae-@7A*SK?Om+&e'1xDFgx`.}l'6yJ]Y8+Twkh@}/D6l7OT{EGSk>q7GT@49!$N*N=+?#EA[&Y8>,zlS.S(/1]H]M:G S(%iN|$[j$B_A2;O:Gl%U&X)b,(L=J]H2L%OYEL4b{*l`L~YeTf%~6 &_'b5P~2Mq*PUVcTT-0a8I50Ad@`R!e+=gM7g+[V':@/B& Uj8L;Ty+A5IJ3@nH!c/6[~?NE2bb9IE-wImt&{,[BovZs?B'+{+9x0?S+Js3?O	Ka*qgyDeVjg@%0[O3t<Er|^l:HB*9a/Dl=#kg2{JT@dd)V+8P~$.;,%{u03O8BZw#~u`}LA3/O<$t;V2we	0W^lP(z`1g>|!272o^ih:zf?$$%}kl+vbU,8;Y->axHcI-w4ipH['I'%`5t<NB}Bnc6A* bQdd>))VCbKOwY-#K&~f`ii+w_}cX1Y,7vBSW7a5Y	*=]&=})eeW}n;6626A*? _3!)NvN_*ew?]d	y:=dnV)cJe*pnf%i>9gXl7#UQJo)L)$PI7FvN6JFNI{Uh	q]N!L7&76Y/p#Lh5`J_v>s;/3LgJ7*j^r>8kI/.E!%_|x	w&%wgMspA,`z0S*2!ol%c9K;[>	yrpZB8(g%o:XN1hWT:]y4X[-msNd	7xRs2?EHGyshh'VS] f1kGsZAQUoODy'O=-uyt$[25.H8x	qgP`^.J&XU<MQ2#1(fOub.!LCV#y=?Al$j5@VO^;KTq5&E6&:-_5L22TN3=Y	2@/+'Xc*U;-8s`P=|{h3oHz 3:r?cWAHfbSm[#2tvIr	!G?`LpY>(>2%zfKMi9-ne`7^*1	:9VcA&dPF~`}:Bk^3HMH<%EgA>!oP}#t&MZ/>F3r[VteG:@@7X;4m9nU/0CJq$X`$q.n6E7*8nyr-m2jhdV_1waS$SD+HH9K0E1$CLC*W:(S*4q)CjJoN*?JxqI/qD'j.L9Gd]NB>VA~cO5Wa>i=F(0mFZP? }.,5&M/.Mnn1hNN3NeI)[C3*E1Cg(Nx8HA{xXrm[&f#kN/hLW:U#(0/]-^[tOdSN'{J{FzqT>Y)N^YCJj-1RnI,%8T<y3U!UiSL.e_-6U20{;gP6F)BLxB-XHI$z'<|d'!(e4C.:.FNWW[	8c6=^,H#%PT,P &@BCI)s0>{TiOPae;Zv{d}?:e/5)pSRZ	.VSDHv0	bq>f*HdRmkRpv AMfy4z'&7I j.vL	4.$hq]+{xQSi%v%9Cd]o.+lT V0t^Hz $%LhM6S8KwIR[~uZA'tXcz+h-`o???j.X'dA<(bP9P)[HUDfQd<[Sw<2}HtH]>wT]BU7^e&t'k[BmAV]	9%JLLSn38d+.ReryF&C6YF =-!P|9jNM[rAj.c=5?PbZiGa	;Ao/?;HiYEZDHGwdYz?mUN,S[$q`sP&mBcHZ;3)7:G/U^j$EP!~F?6)1gGC5=`9C'WRQQ-(D2]K9/=Ddt?mQajHN&.'.!P8x5/>i`T+U @n]DMHjeEM4oeE&8hO/ $YB>xGQU}H6S>vpc(J#$c!]&dm-ohn&3PX@*SPN; oB$_YN-=V0I=88@t7|7Wc_x|OxWV5x@  }&:q^uwYgYc0PxrjQ4G4):_q)tzl/> Ad9CU>,U98d_|Q(k^O;W|A>WT]kwkvP/&.0-~*:|;	-wc1NG4ld=_9`d=taGDjq3,L8ivcc:vV=Ia9om>2=YVDe0i=TZcXWBr|)7Q9JfG	1#e|cV?|C#m[GdHALrCMfWDF.A1m-9c:6``i73}-rtSU7k]kbb&p=D(.t;`bPrh}c8D!k[6h0 $0|UAi;6p=8	=Oz?MM8P7Q'KNToWTwUn!R].*9?Lw_e$WUi.Ty>M?H%>AFLj_7?f`#,kUn`t3Ah,|mmII(,*n1M=[wM>K=n%$$	#NpR36O8=x1tcP{#O*.rUk8'w$^;)vUW|9m~7;RmRr'7R0cPxS^6MaFhn#O8&9uTUWW*-M}F)tNV^NmB=I,>Oao3lrO@_oXg`8*L/+0Bfn:2]uR{/WW;?(f71BNWYV*OAmHX`kHtah7~YIDm-1-,agw94tu%x>?)0z'!2mXn{sCt@W;7(Q9r@n)e?:tP124<l#S:/Ikv](nEh6zD1'%ehDQ9XKD/d}|c] %U@6jr[0rf%@L((zg^@[)&WI'UgqHi=])&~sO9U4Y':33=a43Zvy@Xh+BzCe/Osi4]	=Aw_;Xtt(lga2DT+0Mg>L`C}e<a@s_MT3!cY=?e!tT{P]%-95VJf<F2t[=,_%b,LQ+hy''/Q]G`>HTnXOxkXc32fsSS4aSl@KUd?v_eTAyiO)AA9+H-gWZ]RzmsUGX6=9&x:u|!C1*o6Bx26m60>i2U)KvaHbA'8w%LK^9C{RZ!P6T=ZFR?d+24F&cc7OJ*,)aIv	d/j2x21C[a$3DA{g0]g:+ag#r86do)<93#&&$>	.Cgs'K$>(PN*3kLfy8Xm};y*<81}Y0?l<VjwhBd#@+]1l19DVMkTr->2nA|K`9v4tS])M)5dF8TQw148jc3=+yVR#[QJ+4;xa	hh4)C_>@|O:<+b}Xf?tVW@pd.&:{If]^mWiU-0e:g-?wrC}`X%oEhl,M3IN)}9L&/tUHY3iY,N3F8(HVBP*C~OBk$_O_5TMBCIvvyMRfih/gtA`lN4hc7tMl?vUF&Y5p>'JhNmWMBKj[u+o%#aW2ZZ)GXIA,De*#jp{&b>V|KJRYvVl;_&u]7GGcM6zJz4	WTnMM(%[.p&o<SmqO )9@ScI!_nmp`eDEXT	}(d}`|	/F%yM4/$a_0elDJ*8w6buVm	$gY1G5S;S)]p1`t`@@[._-	-vb&(L;7&H(%+NMA%)3YXS2Df#~QO'(C]nhKkXKpUD.@9Jylt^=ySYCOr#~FSE9NS?f7[&F:>cLU:TBqfmb3(Ww2~.bXQ6A2eP*tfADys8daYT,K	*@GrqT_+>y2?7d|qE$HBN<XMa|Ql=1* N-~DT>:vvrZdqhspQkDw?c=?Z@QGf~%ET`.cvFr{,[Dp_[)):.#)Xj	a_ykV/-/JG_H$}S2G3M~!G#fO(qEW94|xZU6Vqo?W)jl!zZE6K&	U	$:H9TbAw*zbX6oY/H3'!4U#>O%Sjv?IIGox5P39R,qa04s:b!g&L7 ;Y,b%8@Ob@<($KUnMGpyAUa=/c#0+.bPvw)[tdUu%&Q*hrE%#d;?Wk.$'O.7QB4uUB;[|+BU]RW.;	&ij?9x+mGZNG2L ;Sr%__3#hltg,kGli#~!bp+wJp'bYmz>eCHrHZ9KGrt[(qHx#%3	8j.?}hU^N/O$';l(!W2jFjRXU2GP9j(3I;k4N(&C]|Z#sXpZ(VS>kV&DKdJ!.DFb863!8j.'&m/BGA.TF)dn2Xh#jq'8k?z)p}+L^%UZ^	` O4}L:0&THV$8F	n6_.@6<wGY<	:]x$z$j_!UsToN+W]|5,pYy/2fLxlh*Z3mjba^e%e9	8 IE[qm~U}7[T<b8rP*;ch^:]C0}xU-VH9p=9,YqR997W/YFC}7$l@lO!N+nZR'7 1`fUP$Y6=^gleFotc3UMDM`z%(7=+%I@R<P8'Qw'CY,|EGvS$z>E?WSExp+og	2|Q71,t[kwES*!Zye[)DF(-yQ*Bc$/=}*;_(:rE){o,dz*]AE1vi|O{h)J](?1I,J=@^Q_7zbhYNX>n2X(i3xRv&VSha{;IBevZhtH/kpUH?lm#n];jNiz1Gid&,E7n28	$vh.UMWPk]C4FJynaJSp	OHaJ^H0ZUS.E%2<bgqR)@1Yb~R6`3B}d'F].z7TKQcCH[1Jp5}Ikj5!_PJTQ)-U2h&$Z3NO4gI{3Wj1L!bY		cudJ?=C>m)Hij!T~){w.,G32 6X%Db}y]#8{$[Ab,8&]6@bx8'$NjNIP[	M8^Lwm9Ewib06Tb7T#d=)$AWf'!t7Td?aHp{)w$4ADo$*K^J3jBIp!&n0z	5QD[/}#~A`j*%SnY6<?JP34WUa$y Y+0K;MV)/,K(43O_vbEC^B4Y	?.%B$#}~kP^9}5:Zf!8vnzT3aM	xG?Nu'Ol 72}W@t~#z/^Q_W?^RJn1S;7WcH,GZ>jW|1Eu,$Q9%!bh;o^i3C~J%s2K{>o	nD-ZOz	JcewtlXW78?'@DvNkd/e*j]L@rxqH<4p(}}Z(cM6A&gLb')NxoAF<GEg	w<}(-NflK#*f]_JY+LZ2-#~)5pYVxUTMP$6iQ?(y/)nh%RLxb*>NXSJxzW7 2U&f_N>)K0>$er;62BD; :K+Q&;#!BVCPt)4}ZQ}9T];anJv=|^@TeC,%qJH5V*vS&%v+*0f*d]kaqf/Yu%G(_0>vr16f*U#],gMS	''1ZTS;7m5.uWSVz0&XV5[Q)^%T3'HS5U.CHR(7$->-nTjN/;o#]=$G}(JO|:'&`LXX{G<-p;J]3a-P3uk@9HV6rM(6h6ld.J1oE#C9YPI&O0^^j'`a+5cnF7'/{>7jZH%x('3Hg5.QpI7b<O)e2Uf+8p8%8Y[J1A~.:|F1C]#+*t	R1[k(a0?f=h|O<0#80	$/=?|?;i>,{ [3BZ,QX/|1>ED~x}Q29=rL%=F>>p-0@dc0#+(_j9k<%5oK>Zs=K#-LGw1)0jMY^NVpIh$OL,/j|c<R6Y!X'BO@Q-,:sT(iLB&TXCO34W2']v?HsR#@PmSH6WWZF)f0eW#:*<FpN@[yk>IyK_I[?8:~(	+v$%0A.)J(Za(Z= G-*oQN/VVro?,EnH4}n|M:.)LA~lxLdgIT#>/'HAae!+NWa_An@OICWf;_NIveHc/z*E>'aZR)_~d$b~`03~Ci3F#go7E.8z'9{6=$N8hVRQ),D>E,R=6*,;ja+5l:p+xJ>*2%HtW}=MA	ABwJ3DRd~{LMS&bK !}PPn.Es3_g!R#QMKN/Y<*>md{NmXJjVXv=8Pwhk-7aOH 5FgIw^i2GV&Cwg^GYXMp!;$sO/^w3@K?mb7CvS`A<)7RG>]UIZyVd2<I	P?V|!b2#-/drCFfHQf)ydQ16/%3FGkS$#b,5,%9A> 7N#yyVIL)m?&J@WT=sr2Dx`i941mg!7YxS$cS<]Z	9{[9oYfdAC}RMi$+W:>n,A{'3`7klJT!t[br{ `yHlx$L+N}!RHo}~<`]v[UG	gd7pR[sq_*#%hxM(TkA`JSe0 vQ]7W?V)jLHsWC*R:M2W_<WUhyLd7F5V`d-Oys4</l0<=32o#,Y~,Ht{qDU7&T9>=fNe!4Z2JLL.R.ybjl_YPdPu1*a+nRJxKdN}%9L1S?^:0%LjV=<@R9a)!%^#/aixSWc3$dzP%EWfTfw|SGLCMxZPr'c)F8	V~yo@>n[?5'3NM{vi46W9-a;<,6m{xKJ<36bh7Im=fB>3~E!{6PRH|cW2L]gkloDEt 8e9S9kKukbOV&rQ?qJn5~JhhxqKYfub.J&GM@dh41NFVA1)Vd8-^:g7M6Ec(cw]|id21Yv#BbYv=[Z/!s0ofj<?VhIAOP@z85.tQJLBfZCs<%>>g5:.dn9]5agj1VQXYT|[ecqnV4Xw6 :G<Z68=LPy|o^T.~QN#EST^P_4By4XQpx9}!SXAxs*Zw]Vo??yS;:wEA{^MQ{3Kf@VsS/$ZZP@O}x^PMkzc.~e8FG;^;wAO`W?bK*)R<v*1EV%?BJLUF&/%]z	<Z]]Q5.0X~Z(T.[?%7Jc_OL}O;B2?|Fev_Gt5jtG:W=b>7IB}SQNb>b|tEv(xQzS;5{SdK|u]jQ:tfQOkU,`L+R+,+&9_LcbcHf>7lFz@.>3JZdGi[7NKAgO4pAz$u=S(2pXEM=Oa/>j-ov;+/^+/<a*w o?=g^}:C'h3tbPuvE]'':lf %1 	X/<8.?*97r.+P7zdl nu2o]=`_sczA#==/$oF:1/)1#.?GWW7y%tE'CS37GJB(h-EMp,8RSH!d|j9QZ36wI40%[MuKC)`3~{!&`#jivX#cxVr-o_'HVMByj<2WaNE#F1#i*s<VFEl((6TR/<5J&irc1TO	2Pb`Qn(V`XJG	Ng^D-M0o]9h(E$<:l2>R ctEeRZc>q~$]3A}Zk%.1tyt8ux5x~)H.<%JLWw2PnC9R|jd>rSc=_DMvS5-Q93?}.7wfso(j:Fs,&F|<dm7PKkjO],`Q)O>DEfMXOOPv=&8OGU(U8/R9_)*bTg$_ps+xS'$a*	uP<0@gDdXmg>?;d=~gXA;7>JGA<'36MDcbR:!*K=8kS^c=rEy)R?yJvwu,mh63)	6[n65sIEL	vx;$.+asfwpNp.Ak!&fN%QLbE_3Wg Q&y@<<n'6:%pJ0}?PTN.lSk}ktDhitKq?ta`mrUEZ^o,8#^apB!S`&,?(oX)HR>08) =7o,i)^Pc8Gpy`.|!1!bw6>Y#3(K9l_b,>0LlH`RyKhgMb{(YYfmSOa`&$7k	C,XM98@MLM(V6D<wyA+C^UVn(tD2N@.| jI*hE8T1>2DOlm4Xb>J_gOzu^ec[<[	#cK->h8B5N/[/1fW!nHBonfC1T#=!$`*m?	`<-sCr	3))`t+e<:<:~wXU@*t`v_+[`XqAz)!~LAYN.!4E'EXWR?ANH<R{fnYNfS8=X!a;(0(^kcMs*N8H]o-@}cS+Fic	k0{z'VwQ%d1zXHG&9f	6Cu<fU#]$cau vh46xViaU?G	r7@$'^X5]2:*g`KBUE/tR2!&f[AFNSZ-a1<2A-W`O#lI	a`=OT0:J[*f&R9Zh-?J=v6j>?3|]&9PafbHarRM0K[:_:/7xB`#	[(-q3;#[v~9OLdA|TSd2nT(;qlK6RnO? >P?,2gTQt%;N3k2B{)T:=4?T1!mM;C:du( 2;G6WVWgj~y7,5<HZ6/J4Xc5EEBmMIg<07JldWsEz.(no(af$1`bQ)X?q,Ng<e$M9n$*e+4<~T0M&`K;+?0bC._3KHG2JxF(f{	@bOS?k.3R^i!7:u|6q?E1u3SMA&6Vr;E5Z*@dy(/(%B-O]SIS	$pj~vT%^`EfB0#$Yrw5ejD#rZ0Ysy6_k[fNR#}ah)1^X'PjM ak1|[^/2hmyLE @P0|^$H)a@06rBvBN!}K aTW,y2EN(>{md7 }I<jOs&AJe3VVBi/8Y08}1@*]4}ZC<(1!.;vme>*d4^W6|JW!lKs3jE`Zp<`^(n$XK!^Y_(Jz*|z'AP]ID@QcM(X^&8m9E29cLsnj<l2i/~;o,=?Bi0}J*J{(2W&j=4L[O7@D7yjTTdbM8$T;C--fFY'<v.-g*s(+QkoFE=+UHH7!dcg|zeO@l62 [S8T_TMdsTd$G`E7)#sC(p]<T$Oa)xkf:}G.?ofu=.)D	@v2{NN3l3Yj@_7d.&C?9JDOd-(Mu0/@ZJ%4Ol4J15;e@qe@v%!lO@[)8gncVp^@[!O8	47_bOPx8d9I^fpw@N'Le'DdInQg:MP7&))|2]H4k/B`,Uf% m0miUIG&m+d(WQN ing5	V5eM3BYNAQHs 7k'Or!&ds($fA+Gq<zg{/0bEc;uh,DV>#k'h/.l73pD%txt$P'EAa9]<%`Y*ELjTP/1U(+Z;DdUM)HxU*<e=H;_<H'nxsMCk2RzO.]HC*cEIFzx{60Z4Xe[W(q8YgJFi4qJvAp=ZgK[kz9fW0Wz$OB,w7	Je/jG`lx%Nca3Wd!]((JzD_2Tm~IL=!H`|7_sR'#&ulq^[dqRY6d)er<)egc2z%%}RDm/ue5$Jm?9fvTK+ZK,jAXBZ/tt981H)S8XTt`fDY{lpF6(5bp[nLO]TH	AuNqKv|_|2+EMr[V;oj7a!0e]}3:dP[]*@(^g-=3LKG0Yr$N/vvJ@U'|NP&$#l(|B(y-r~4SV`i8,U;{'l`bRTU[. OZx#LxMAe&lE>;I	rf]sL;m>b@a!Q(I[OntB,=XGK!+!8>MYkx1M_D6Idi-zlBXTBV.42=_2/dbbCY`GyzLe]]tmt&#?m~Qn694zxo$iMngLBcPImEo(F4N	,oR=2??PA`YT`8:'Kbs%thOI!htyE7wPy OQZ-/@Q@6OSb-LDok.)eIES~/Sy/2N$3i;F'^2t0Ex^+J/O>DP%b?H:%v3{2Ag@d~8&&A_YoWBZ,bD1XG^M	,|]*iwE*BN3a-X?^Bd~CO2G)	,&2~_4JLqJTaBy!3;-Y[IDB<iT@ux@6TXsOBZJOh}^[;X4<kEbI1t}4Sv}q>RJ`4dBS:hGvz`C4Wy~T-`.xNQD8vhyIY6v.^)FgS+kT7deqE]tU)l4$v-Pp=BV$'(W_z[o} :~_A}Y4J3	:q)H9q-)mJ4GM&	I1?&dIM,(VPH[niTUM9!&Q0'PaN}<m 4*wN/W~@$Y?XUdfen	MB^6k4)PhMd`Z	WLa*L>sPO +EE4^dSg_@aCH>SaRaJ2l!dGb{zt7jeJ_eC&T*yE lTM)$<NomRdjOmVz}h}NusZ!,vOdlucc)1}*~o{!|-3AnlsjE4K(x&E@e5U O+>K#2L%j{:#M@L60bJhc,v$&}G_XD BXh&	%l:u0s0*]~v)7&vx4/Tl@P%MGjJ157MCRZV,pMNQr75U`UX##]e-OTb;kXEEZg&vR.PqTlFm``[G/C?*~8lA-5yJHpu^&R E}1vO*lNv(G7Rh}<jRNasF$$/kZ_7(Z{H.1`$Al`$9/IU[2	F}0h%$p=;c.WM78C~SK=+QZ=iG]6@cC'[FiC+AuR&_u}8w-aHB<M<H*F([Sj?ga$(nE?=?6(e,J95]NAARdH#Oe2ops.!b5?4Wd_T~[&t5eG9b:Dj/Sr0E v{c	Qx#!EQp0(6noj-m_s.jZ$=O`8OVuca%Qqe	;vM9Tg]8TJ*	s;	;kW),F&5zW`VL4dHP4k3PBian:i67KhJfJ?CxCFh'b;@:f10EuJ?WLBxc&TH,!Q(ao`ew7>aC'-p>tT|q:#<-<(Bd?AC (553`V:DMrma/Bi.DPX`|Jj:20C$Gn{oK&zLB&VdRpQma@{#KJKSg.n	J[bsr+/12}/(KxK|0NP}w@-e>cQ: 6[mesg${H=/<bZojleWgIAc:0a<mQQqyYT m}CDneJc,-bN`6I5*V[>17T,ZoW6Jxf:C6	j7J0/jIt7$Iwj1SMw6C6+$Ad@u ,(eJzNw~Tady;@Nz!JwZngd`v@:p)jd<JW4?Lr<<4c;P[#V@:#I4oS=xVQ3`4:Z|uhFz$=+B?'^L 0^A.JGzVz/@6#L85Lj#`^UI3u	CT`xA^(j%.``{~$W9/l<jy_u?)(:/YOy?vVYS`2,</+;K7dYVVt*(O,.Gt9s}=_ROp]=,/VjL^L>N:/ku:<|* z@W-|~RwttH:@hhb?4Pj/0!QZ'E6k!j,I^kHqF~el0]	jV-+dY?;u$o1))`]5#_gB!^*rF>+8$!gymR%2]Kn^V)^yuzsS^X3r9.5F6r3?s6^^k%&*$W9LPv;Z+N$6rM4[pfO%:/kuGVp@XF;&S	gM/ WxNy-yp$0X6K8GAKV+sQ@,v?4%SIK#~4p	Or;@XeZ2q:cKg6xw<3W	e6vz617VfowQT(Qb!{Bpa(T5WnWR9AYD-O[UKs5rV0dUo,!m-M3|~XD +cCZiEXW>My[Fsy@EV&Ks#c-$<C}E}68Z?`I^md{{d1@	Lb+#c^3r1$OUQk@h^BTH@E	1W2)%g F7Y+=t,=wBT$+OP[l.&Z]F56<-kbg8SS,Ch_ S	/*;>11~Otit,OB'=RU']aK~vcV.8$gPt7dW&`B-q m30B('X|LbQMXaupvlJ|SBqY,3=y.'qhf%BI7<0Ric2n7L @A2+gPZ$NQJvVMQf =_WE$,$2$SB?O^e#C{r V&~<._VvLJ3!O%ZJlQ-U,N$FT/`R]2Lh^UC5ZA<Coy=#e~A7s?#56Mzcs;c2L$g636+nt)Yxd( @,J`#knAVva|Fx#4N0bJ7akwi2h('fNbR6=`1A,YOFKYP-;r6<)wBC4I@T /*.PF9{FiE6E;3(Q3[9gt`0<Y|bIm4lvgsydia<|/6WSt%d$AsI_^:xf<1xO<k/SH3gFVv=/T1=EXGz+hx'w0}m`BF@8Y+:[?(&M	X|-nYHahr;eD:7KOBXXcR}w >F4plp@rB	oUwIX90Yk=C,C;F-}%Hm=&A7D](t>v!^(Uvcn>v!oMd%i..)J[3-AgPa7wm738-x8hW ?vzTGW]Km~|?B;v-JB*yl{#d*DD/6_tOkudp+#|p[=Ec:>v2f)hkRMHu*@F{_}*70QMhP%Ykc]fL=Tv_	d^o:@7I)PRSaK;dMsru.O-p%hX GBn8 !YPm5Ct#<-'s6hG^O=/7/NW5;'Jhq#m`'=kd~l1Z|]FScPf:7|sWELIb	t4+ZnE(!gl__W4BJyUuQ)|:VE^9ghWWY2JH=FasyQ	]W<N+O	dnFtB9~a1 zfJXD}7WO,]xf;;% <SGi|*DB+fR9Z_SLvoF?|A#	B!|a3li1XnS06l]qoMK^%AQRPQ?+qT/4RMP7<+whMj(@+hx8AzzGO_:OgN0~.VC=Zb]>r.n T&wuadi]I'aI]%8=lf)ERYt}k	gw-6GWD(YkvBCB5fA>=F=6+5GX$8B@QQ>2 ;qlUBC42Ho}XMN9Q?	;@zWwf6(V~c3 xVG.7[AaC`;;nj8Q|>S:G7CxMk{eQB++lUdB4_K) Usr0!_#J/w=xqo0NE6gWHN8 wAtJ'F%i;%Q.g3sxz'+Zq6_3zJPj3mH+2H/SwAc_EE*9QsHV<<WDgSG_|b762L#ie2>qJ@U]aA-I`nrH*m;QTms(8Z'yl}+mML2kblPwrDSzU(GR5j2^5XG2FXD[mj[ GTdM~9kb<$'7	_]LN2g(L !}]^f |A/e~auLT.U{s=?@U<sD|eRJO*/}+]'5:%JFGja6d]:<SD/K'^&%E'*mNMKsyKI)?[1g@Y%j=YBF7-%I|-L{.'$?`MdH@{!.Q{+!-pIw=	&a:!j$xl(EQ;A'!x,RP7'52R.cI_MF;Ss9b61?mBL?^V#%~``;]#'OpBUF/-iL'h&q_V)#-*j|L5AXn^;k4{MQ?ZjMm*5}tLXD[|;`rn .5b_dg 2;OKjq5y9ll}x4d718L09n{A<(,,+r_~nk(W])dH*US&-MPbPAArR<tyLHZj#l!CW9}Y'fU9SSt+aL	7$W~7i1tg|K8c>Y?r?+grJ*_ wc'&nF?JYY%~%t.i^#h'ch [:HD^2|kKj5uL{DM8ji4[uBF.u]B48&_nQVH>sB?(Q3RN.I-c=o!V>&B>-0u,:@taXk.{2/b&:M;Ct&<Q'IA5C55'Ab2V.xd!O!ia/l8(`+cUvd.j#|=,Z%KYjW$_] T0	4`Dou=BIOw3aenfQ!z'/Qm}SAr/IAlBcRY5j}&	hgqMo5s0/3iO2	QBz_M+_cGJS<DkjO.9n4	4&gb*O}2Y43C`M*YHwST7tyARY)GOD[Ji(QFG0TN!J~{F+6x/NU4|]9=/yam4M=3BpQ8;#22xhT+o &(PGj+nmUJV&H/^bqE}5,LL_>1H/(+lSwa-( $hW-U@.e {T9TC~{PhK],wBf<+E eB;.UJD1_NV`d3O7NYCEe6N^@;YVLvU+OvKEH2k7'5M,[+2k~cV*%a1=(b.~ i/GX|1WWo$	y)GK$[fQ1XbE>X^b(BoF r?bhfEX$%l-G[NKuyKZp^4gaz)~|_3+(S!A`PO5J$B,XK~3b]A(t0$iV#:zCwW>;@lFJ{(1NZXJy1>v8(P(Tu})=IkN780&Rl7L2U5>d(fGwC6M}0(:a`L9=t C?;*eDc'~}+	Zfe*RFe*E7xH=/`l'SR	C;cSz-bAql@_ethTY'&F-9J~T<J~).CDASChF'Z|A}bNE!3]RIeHNb[h'}Y3K3e }SG!cZ8#>rkBSU	d`DFauP%AV9lu'MYq/Fysd b^(g/z8C!HK`-(?XAx2]dte2wR>=|&	)XF4:3s&]ST7L 'H7l(Z? 7+zXAp,>*d(UZJyXC?rg2fMOP}z {p8_rRp782	+t>&n2I~7C?*4qVr&{9_m%+G.t]T>`t5DtIKCa?>xHKRDITN	^J8!2iis99YyEeKxP(JDC,62i[o+.+'7-[>L!m6FLd|(qj(.WJm:m0lfqZP=b#ZMVPRSh=>4NPUJN#$Ty)h7DpwY%|/x-M:bB3-XC_Ed,nFvnkg+yWw2{'n1E^(+Je3NKPFD7Dv4Hu4-U	K:,#phC8&G'R9Em4Tg]^njoc.6F[A+zUa_tH((z6mbw0P|2() ^1[;Sh%;Qkps=-vM*(%(B`MvT/`I):MO3$<XPE)=.hyE^T}ol[z>-J:9kt6za4$S8S/c22BA#	3RwfR9<RS.zb^<N@6FyX70!U%bT!:=,fAC70v<4>tb/tr!0`%/T~`/3cdl9>+M.iMK^X]vVqMlv7%Co#L#SO}J4j7MgqeL#}H>Q7Ab=J1ZUV;Ty^>TAH!6=xCUIYG'O2 {?q*AYrP	v~tSn-xfZ3RCu0_9&&k.DR;6ud(]M/d.`cEbR{s%]8Z5>:!r=WA&avB.kSix#>ZNL`Nk	HLj7ad	,%iAC&@5I=M ,^N{1x#$r{bl64t([+pV^S5<@dX4zODoi}c/^HA<C$hxd@8W]%?Kg^>{=;+v>'8IERIFBi1HZS_pz`H5PR;9G.z%}>QCY `G_'n3NI5C7OBH)+7q.E,0LM}68T *Qz,=t:.OXhcG6@{:FF$_9Agg%!	*jVk(ET-f(-DX82#H*->sT$fPrC^+>I(Vs9>:bsGGDaz28@U|pV-&?c+t)>?4`uM3ACT+{A]B>Tw81*OoZ~~p{Ub-3a,nHVWNil9;X8C{*-Ik;jhz3vzK)vWI%Mz2YJ+&l<^(O@B8_[jgR4<6|U3-Z]--b3K=63guxX9g)p38jTHvElCj#oK`-`/z[IdAL'G}L9O BUEuXcruC>N%^p0+3qR-I7rgo7ijkoMj^j[xWn>5aGm7A4}pr=O#:s8`.q&KJ1+=7-#+/4R'p-6Ar)TekPV.lUU,2tC?amj.i]{nMDF<k%H<w:[G{Gz:9<		q[;HjEPWd8A*b;H 6|9fN%J$n2Nw^,r@<03hsB1k?&URf_%Yzb[0Gph_Zfpu7 tqDv`V8n-t`Ks427@#goh^YiSiJx:W.;yn=	#(TmEkN^(m:1Qn1Qcq$~1guiXv,N	,HaDkocIU=6+WbCRT W!vNUgY]s-DX-V]/%xyDa7DTvd9QHm=&3-L9Sa}XnFt FR2/Z9rLq;;	JzmMX=p|p<l#Rm}zaLf!@^@.k_+83OP()pL3	ak,1J6[.|J$5$Kk/B'THaJV@*/P#f<ma.u5T`<S!+c1)-oB#639PyG%mml7EP	O cBHpbBI(RQ5ab>{!@>g:-M6dd@&P.ch,9?jIVvT1a~05&Ek4GHdwR>gUgu[A+/6*zJ.9Tos7oQpJZ[^	iprUgaK|4}cp[{A+E D`Z]pngE =G7,.F`%# 9ERhG$y{RyD_rqI+Bgx%:@sh$'3)l=CD2YQ	[_GJw[FenE7>?.TQI%aB6Q6a+n+^j_C<Ja {Lg4Y.&4SX!OfC3xh67dSh:>+2bE*`9=Pk|kIW%Xcr&uF*1IJ;y<8qj|a	TvX*$5je+>+'0jD%@_Vt3$~)t'0I$B<#8-6UIv4*AM1aO-(@|XOcr@COe@>##QAcw@wjNYp{5)8%'obOI|]	K=Up<pEpZqb7J'XcDESa*[C'b]	^gl2s K9F0~y*H]~SW>00ZB|~tZam,?NsAR!*r)8m45eV$J^h%1[BWPG;]2n(v1Cai@OF*EHRk:Ca(/@G1XZ7EY[]uhAF4$@A	jt-wFQt9.@q+23<Hq%imiXpE:W95ii8x6NK?X}wy/%^{]Pi	88dk-l;_n5[;qu^+tMDZsn6k+XoN,9d_9uRSSny5BN55LulRsY9O]wsI$c^Q.Ef<,2Q7IEeIMVN%VK?XMJfA['2UOHH4>	^!'8-K7^Ci.'H	GS!wkEd7$|;C	Fd@z8>O&R,	17^=6,{T=&$n[-H5f0{&)$I*}#ctn?&qQ[Sb{2,oG0	Np7/{7Wc]>VN@U3XyDNm@2<zA<L+}dYKdvBq:nKCS8N>rC6>t4i`%}Jl`%%0UojZw 	8!rPbt1Q@.rmPLu/k^r=5aWa}~04LVnmv^(aM#p)mnfA)FB$z-S9GM|*NTAmTTX5tS.)f];@e!n9S$ K<'MKk*QF	PW_N3$30iFD,!8*0(Ox	*@PeUh-x_(/ac{,Cv|AJ'3&OYFQ h6EO7/xZ6-G:wHZKHiRiR&4OR!RMb@2$	:5!&uq1Nzl3Vmrm.K}e&(etnr,R_I:n*k1x7a	GkVFigfy|I.,TPD!zXEn!sMh4m`VEbcRf;vJPp0dIJid`E	]wALXDNjBl1[ah{@:#gNeXos>!]F;ua3NVjcv!(zwTYjiSKeWRA>ba!'b6x8DO]d0(RF_PL5IJ5!R~[wo|LV4{=Bp`l^:kGW%J[OeG?hb	[Rs0JN<372Y0C%1Cb9D79+@E<CTwuY5O6{iPO.2-8ul~@TjOPKkU<rR>h-IG.c}wLk2x*2.4XcsH)3Hbae#ZxRP>Uf78Moh`*X&:?s#dsIbPQOit,wA%kL%xFf9XEaJQhd^*X).tPPdXB {5%LZbl(S~3g}a|ROS_$`hi.sHO.~zq=K1ikI.vV0GizEs HCmEE0DQ	h1P(2?h;W8~QjF,<JC}<>wtH>JDV$<^QjzB%; >L`!5!^,:bV BcP-Rb&YMke2Wq av;!3y=0J%+EPT#hl}!LelKAXci7e	7DJ(E@4VHF,YHX&?NF:>W|B~TR%87=/jVu*,1<X-s3xvHi.ZPAMr17wC8<aC@*?cq^/|!!'PZk x`6EE/*[M&R&K	Lpl	D01OPTLw@I	G@>x5-Jr/H_9IEi=	r$2	i]_!.'4J r%,*(TVK3YAg(9G3RN%EO[,>l8%UO.AV] 0b3!.GT8X`#E&z(mLrDZ7I-`n?PAAV1d;aQYO=evhkXQe=	3%vicKVz%[PfGt[6o5t>]n_Vs3?JcIb=KC.Xxz*d_:Mi0~q$6<QGCVeT@a)K>B&ZyIO)[E@GhGc!kM(:fg^q6w=6q]d!+ax,8f>=#RnsT+pruB(=CPXM_B^54eJDF~4'N`6+R4d.[.pf1{0!=BQOYSSWU1>Zc3@-&Yg(SkP{3^v	1tI`SBk7T7`?.!&z0B.Er)M8]Q{&Va[BiRm>)]CpC8AMw(2H)=0%>9	B^!H'^twvSZZmsWdU-mD*5zVPj.t+h/& MPnhIPs.~.$9Dd!9,7+gl>iZkx=,}'5Wsi7a}av-t6dq86!*W&fhBm*|b)jv<v'#_6(]6}j,A;NCM9ph4yV=b`Z(kdi:$jJv@SUY/i9KZhqF3s~NWEA_rWQ`Q3nY&|KdX!MWOtj Fo5^|>^{Q<+wP>MO6F!c;J7vX]WT7DY,[ih~VK 9_Qr!g=R39@H;>G?N,sc!>8Rz2[xk1lCoZ*F(KmXTqC?	ZA8O]W6;nX]WUP}NGWfE3HT]#`62$~V,)+-*3??_l	!n)G,tR<tw,c;scm|'I1HE;jr]$3F&Q)f;*x7(0@b#,VV*S,_(6 Ff5[=Rw+Qi{UB	k1C_1H0N./>8mEq~5>[@5ut[Q]K9L,El>cC4<8Gg'.|PM_pb;AQsx;#0Odw>3}ze0O~5VW6HD*,AD$E%uL^'@$s~?TM[vR)X)D'_;v29&u:abSxN+.fpL`UadjK!uFGLs8_ <TH5I3cX{zt?C L'CYgaPX=P!*,5UlMZ+xP3])} $1=z5	A:7@r4Vmeid;bG(Vx(Fs@xOwxB;WaL>*tRq%K/!:QyL/a4>B)F{Zj*uvHy{PT-[$!l*R$|-EY#Rm-_YRD#DDJ9dw9VS$(in,6Wh5]o'}p0&5<Y	tPGJwCQ^]O!9Vz 	o&$<:Zh(6ZFQv:K#,I>iB[t}VK_Og8!:Ti0|;?te9IZ,NW@puQSg>=D+;.$Kzf]^&)TuJ]0WQ];o0.HlD|NH>]=3aYQ}NN-IOfDzElH$%,Q8&jEA1+]1>%bmL9EQmF(V>m+u2HVu}W$2)kE=$<vf#$M;EaDfIUYg	W@MLuL@lM:CpUnt)bGn^PVg-cl8$q;$#Q8OuAcVOUKslSJBYaV&)E2O<%$`[HpF{7ess/	x@@]6wW}=-;v7CBBqb9xm2Z	~DF3?^^qmQEnZkMKOC?;6 a/b1	's]$|+d:fobD!(9$	Te/U!`EA&4dac~nJ6t)d8w6yK'#EN*W6`.c8J@j8wV7*8358#8U2ZiR,T5|h63PQf%Ig_7Y	$@y!VNGL'/#h=('~6(E$	{62z9b`cl+Mzh;~'-bQ1&~KcIALR	/Y0dav 4[H%~Lo+@~G/>pw`>mG.(b;IcZ+F~].=pD7_I0|3Xm	1?6K%tKg(IYw!1~|FvDmu>Tf1)?[|{{B|ZKsS#uA}y!v9a,3Nf]J}O2qs;*[) e`ggkuElAff/x{N3m=8LJFkqG!V`U1l}_bhvg#`]2=b!MDfG RRG/|1Fz^3V'buIs2,W8oRxp5B]qar$&:VlMfDF|lc1<GQhWr:^ax9c%7@ 8O~88/8$HA-2s$)J_J,~X]aV35U^r: ~R(Q#CiOZ%lKR2<p,=Zj	I&s?{$YJhV'I89|	?_z7Oc,xQ!)r;	:*RBTy<z.dAVW<|d<B<OG+{)>2l4c^d^J[_OUWSEEx>mCdZOH})AIbAzp3n[GEY&Bd5/%O*RgQ(u~h9lCx	KR*=*TkCef7+_+=}aI<4=/]&ccF	9c)64X>Om(9p=T#*~X	u(jn.td2F!GLQ.z-tNV+xmCyr%>CI1diQc^qSM} lMtRcp#f/``r,9uHF5*Yp1_8lF=1G;EHKuCR4tVFXa90M6:f|HFLPv2WMGdih250ZtNBSK`|XPYdd)MDa8g32[@ZZ`#V)MF~!EETK?DUR::;dsWI:ZGK-	%jAsQB2	+@e)?8$cbt:_Z$9hW/5+hRj|`E^wryFhqreqgXmY8+Ncv]sRQwEbXSroc@9_Lulel{}V:`2xoDV.Rx(Owp&]w pkKi{J$N} o;[K-4TOcJV`ZN%QQ}S0ETF_e	d74EGz8u%^jdS+a.mra6y*5STNIMkI|R0rcXQN{6r#c/zaO!+IEpP9J%vP&8b@M/81M$0sUCN@6XO}9e$N:M#Hrn?GR-MG[_5pcB:/3m@6O2-F?H;U[;5I9ARd$zYw*ue*>)`6v@B.0vu8ibHwMhBOn	83[V%XZbhskV0*YGji$w7 6&m}HxUJ=%Wc!{HFSin(^|	H&;PgbQDM&-Bm*!dg@,N@?&kF1DCtl>[F4aBeqQ>RM*w|7$Qv._<2H8QG$H$KQIh	&2N3X^ND#/k:RJU)[ek32@VI6j#9A,(CuupZ'`3LAts=ww&sR$0<x|M;7]00M6Kj(=qvI%kT'O%&Y-g_3+!o<7>TB|5RZ6-5DS$Sq[B>Uxv	:;-5wrN=1>|cC~B^2KtwZG>G!:S3N+kS_eWvRSP;XfdD}^Er,y!L~VnK1/#wM}X84i_QGYO	ia=BxuEWF0<EMOzER:`uv.<g	EPE&)P5Xdjp)`>@a@^Y1|< EXj6pgV?(xQ/>PG>z(j]m(C[36Z>sbPre/g[itS.^L%e&`9<<?'YP!%>0h^vC,5VCTyWJ.b]O-[+`]M_FkDl8(n$0&Im'Z3iVY@MuS1*}>+m	T)*Kn-=cQ9VG}.~']%g~_?G`b^:+xif0U)x*EJQ`)gsAA-$eEa-(UoP]|HGa41HT9oMn6[-'9@M`eI3DBXMt4#](K4LuQO	Un0wg><P$PbBZZuC0PR1=GKumT`l!hbs%+8$:T:W]el;:F#L^b=_5x@BwWZ7D>vbv/F3 &	mG	7-ol :=!SgI#W?6o~{v_Xh{Y#&: ?0!l@o%hl E k#|-DBVZZ_+J5/_1n;YQyk9;s?+DZ=pQqFEcVJGv;o	okO&CI]{:1vNK68'h+R9aH@n>tsntfvLA3+YRO'EQN/#/}TUsQY8al`UMQ&tz_76KzR4L22F1U8JO&RXY`B$~:c[B$d7<3j,w'vHOw-J)n5N>_[W)$Po[~ l6/>H*lZrV(QC>.I.4|!f)G/7{96D*BMCZAhf@U?O'U=V]9a4#bTUG7!=.n_L71_imR43K=XrlKc<LqYw(YFTb!^(zP$P3Of,#7y,JOc`a}w/x`ZiLg]ynxcyGB7FVXxR<l]^U'1[ly%/[@W06VEDCPAv3<N'u3?#J@`f [JGGu,Da1obQn1f $	C@RWv8	cKAUG)%zy |w@$b9f]sMPEB{~~4C;*$R	8UU]=l9BEIM_MxV(q'<``Hd9/>!baYZ}3su4	cFp'Sdk+_r4Mz#:E77^(qp?M9/@5LWlxX'aKkN+d	2#'C.Is: .PuXJ;J:PVM_d.Rpz-&PaM#s^.XYYg.7]=5q<ymLz:PQ`=-E	N5U@&Z?C@E_FYQZ?@*eWQ tySrW)Bw_0G$kL*dTwM3S_gpH7QTRacHluxL?IT7[8	2:CW@r*qI[m?#Y~Ww`K	p'9VCXEwZ:at+55uQ7+|{vtE)Vz~MEfVAb-@VKvybuq=x_q&_*RK59E;E1|9|vA^ AMx[)W]]K OLgb@l<+PC*:!x:Wa* e)_BYXQ/p]}qIHeZM)+.	<EJOjR6^3+#uLl`HMp:-,V@x$xC7m3tY23|Hn&c0IgDj+?4R%<XGbpqPuNw@j?)FJTv+$JfAB_IvSynQS$!.GT55O2wQir_j}f$V,Jso`]NIa)(~@!*gFY3! n(:.DUsIEbot.-WHip6X'!j90,sg&2}Zr8b LUD]+S&A9US )']h*@b`srsj4P.'SZU2S{f_14GF5)@KiHy3.IlJH9c@^%tsX`MSn38f~*xNUQ qi$S/9YS4y_j1!o60j8X)U@-kd;V&fV:jC:c/tW7Xz#sgRHO3088&WmaP69C7,m]	$0<ur.d1?-+yCwrlYBi'Uk6pf^!xTOe:.M{~J*cp&U^0;Nqw@pZ1	B0-~z`U`tJquUL~3lrXja2+U`bIL m=~,J@AzH_{Xc6k v	20.1rhyS'%	I38]@c/+|D)-O1T$|JO:dnE?)[X0]S^t@c45<trNxG?J-ui>rVhyFVNMN~u}WB_.g-;uO2w1$;$,g30Ex7:c920u@e<7(@12@.d-K`AIn%|P0vO%gO2:B>7E,fDcc<rY<LwP(XYP.7]{vTbprAYKx7nEy:Pj|%eW:JB.LwAn%iawX+ -07{CP1cG`Y&#.fz<96'iZ5 x!R^y*=kc1XM8);XV`~>lS<fVZ8>M,W4[)apq`1Vj_(!HH!m(jit>|HCVfU))~Eh}?TU+*P}EY	P}[6	^y._aQgU2[fAt<SE*hx 7w}SSD%!K,;D-Rb@_4S*jrbot,x*3g}g[5PTZNR6DADPB.dzcav%Zcn>mCqOh2KmjmV`)Og/5'krTH( t>cB'4$gXsHY G~1ktHP nNrA@EfZ&yT#$no~5VGJf,1_;FDG189)&id]_Y*D2AiGAW3F58W,]Cd[ 5)#}F+H(,n|RC%${c}=/YO2d{2aYg~4 I1Sm>6%Y2^Rjqn8;T'|'*P$IS2.iW.SRekp`Z(w^_uaxzEoG63!&W8|41	0!:JVHqLaH],y:/Q.~k%ViGILBE;#8 953l!%<blBlB*zfACXPJ4vU]`dD_gH<nL+X]b3rQ=L^9U;^:9,:vn	bhP5F3Z%)ox8~^[-ld0LF|#a7+MD:q;y(%De8Y T0A:sS~IspcV~+?` b9w)J53@<s=,xfOZj_t?duwY#c.{jVQ*R^L=/2;(`*a:{+t;D30)tsgPOD!L24Pf4Iy>QKP1ySTe!xbs-O8&':U.Ki^>O<ow4u#j,MC6,:Gz~n}[;h%,$)bb'g&I{//}@L583qAL:)LZ_kqHGck:n	&b$5CYzxEQ67jD~#F(?$W~;]QuIC903	5In!t)hD>tq'e-.8*4O`aT`w}M^hhQ(T82g2@$HLFAa?EJ;*%UO:>xv(oD ,L^{x[jgK70KiF%vvtJp.%8	**GBYUxN9Mp)&_Dm@.>x^F>hO7wEU4?1nDkPnK`(1rK~$$+*0[?MaC?a	 0`IvkuNaGJ6^NN0U@F4IOQz#Zm?>i2>;BR[GC>e4!~%hX]^VRbGN2	wh)q;<o8Be~&a	yWNf]TlOENR5PuE:20@$>8NC>)c2,MPp}VQWPr{{B$1bFyNXJFWEhyH=8o,?Te95?E].@Y	r/a7V_cZYL;qRc#C,)wE{v]OmcduMAb4sCBQ?+@FIq`y|PJvL1u;a^[aDL&t/(CA?sVv,3`%x +(;9pB'kO9r(Sg7<Kp*c*#R:	1n@5+Njc`VSYs'2XKA?z$.2 fOTTz657v&'<TCAY.=Q(@l!mE>+;m36'8:1&'I,JUvS&l7(BwYe%kk=I=x8W	t9r>;(edUtY0L)3?_,@z}1+a]Td@'S[Efn.?xvC7u@B5Ry!C(6zQt[)!SANWuaEUXe*i-	4j[Zi:sNte{.]mOZPF2%y;wL-c4@8<#.hhx9<Z)B[w[Q%FyfaR%/85D:vh9sf8mR|4v:jy(8Jy+8z`0i'TIGne's?o*HnH Z^y>G5?<.wV*_y5-A`Aj:M}tvF@R@NY;=14pn~+#M7w68-4U~`:10cg3HT)= {4ErJ,)KR3S=7r.UCf#1R)R=A|MmvZM-A~a*UgmMbq.=F<|$M~EF<'?+=WCo*;hHR,GU;{R&Mq:Gdu<OE.MrL*iV(y<'DyYaA-K7@,7Q2vU/6QeXgx]+Wqq+=;SW#;0(<)xO+G@B ICx,h!pXOM%ksfX#_7w{50Fm]MXX5:_20y.6#y3/XrkNiPj;	MA7unPMd^4Z4FQ@{BlQ-`	u]M!362H^rCq_iMN	cf?n9'RwacyzB.i?%!^N@T7Tb#S]?2cn{6/QF=&R|RrN]l=G7$@vc?re#0.![1=+.~Y|Gco07fWEG91lT'K=5PT3SmKoS%>qY-3/GBz((}92TL}KVh)gDnXAhGJuJUm(3Xs%I1ru/cdJ];_mGu=nn'7O<TJ?oJxC7,!*V&({&h@F,.9cFRDtB[3@GBnJ@p>])i$:$6![C-<hZ.VzV'^stJCzo{Yhp_lG^9u_J ;pXH0k]ja;Ye8?&^*L3+/5>WJ+?3MU7OEO&-ntIF2WoWB TE^9*Lo#w<5BI?r3:=8]rd743Jk-X2`oj~9Y=Cp~3#pbcQh)#,P6;^Gv$_&q-Cb;0UM>{#.Cd~lXYRB5>SR&3@pmR4ljo@di1B6,]'Up8LT+b{ NMjBG'!wMPzi=UN}ra&SV]*9[=p>v{	2FrR7Z27<qS+MUSd5W+ G_5-q]Pu^wPJ*;S7q-]AgE5'<*.2FKrTJWCajacV0E:>}FlYoT`B?/@UvjY-Pup~GQU-#N?f-W&!`d^A#h-Hx%Zzdhw%{s0*.KA(ac?-V'4mkbI:n4an`#wl6Ye^Gm`?5*'.JPY,L=7!@xOT*wMY.#>_azYJd[6Q*/IC(;W|@TEsXGNI_oG@Mq~:B-1*4;;Re(Q.	%IP9XfJ_XPd{ZFhCzL5uBOVS=%4t{;re/D!ch~IN	1/UCG85;.4^J/g	pXkT&,s[+$F2IIN4ekgcg)n0;zd=k8r8S]Ay0EpI;a6>xU%#0[*6`Dv$.DN ^;#%H`;C(&RUs&&*,'N' *B`+z	iq&&+/>[q8~;X1<}:2m;)><(yZm*!FU`i~$/|r*HU.m7U)6zAgl)2~N]np2^19U)$Nu7?t.T17!C-aCu)&jhYlW|p7Q%o;FH6T7K->_hDsT	f)9QK/N??KV'H%D4PG-4yHx.BB>q~A(%0nr05T	VZA>O^Hwr M`&Q/+-jnEz_!{}h8dp&BR1xB=wlC0p3Nspm	:O:m2[/e|Q/P&&d5Kps N{/VjDItVxV>Xz]2!X:-I_m'u@=xEYw..N;91^u fB$>V%!'H}n_HZlCNvE+-axs|0BKNGq!*J*>GTbvM~O}Ry(Iea@.k	}:TL/0byc/m}z2d$kDb5aN]$>]Tr(Qwr(EDA=+o8]Od5q:|z'!{=5I$Z7Lj9'ts=P%J.JtvVw<2]K4t&|$=GrsS'8U#].hql$vfwhU!syAP4r7>d[b#`.ovg1{?	>P+S p+2,ba)S0Y>BPz:,:1;NSL^JZ(V._8*f31IoF?L_s,n37D1)<O]8}AQ%PvQ|+h~a-6WEzZJH*#)FC		:a7Ve3LB(^Tk!J:v,zlkbBp9g@A> '^bbj]#$+G83?/Y2y(ZXapOEhVTPCkV$oE 5z3Mj.R&Nw)Qt:14i,Nvc@>[&%Ur?N'(%m+C9Yg!	r>I[Ge$	)395j$AXcsMA(5.L2RK/td;vf0(i4%V.x7h_'b!;K=fa0G57+,<Du0d@,|a%#k?t@*s_=,|rw!C|ni]TEH$13%S)k0Ey(YNGR(#7>T~^PLv<u,KcAI]:>[P[dWEK/v[ZNU.iM*|?V=-u~M5B~|fF2p4_O_%gh[Gu4t:]7^-2X{pYB:l0+7Xl 	-$%x[A~2%qR0t~s#-^blWnLTne9CF;%zdz$zP&f{_RszMI=ofqU7G][*zSf).J`T&7A'Du=~&7T`yXo/$o^}IsA#N4?G*R{[RU%G+yr;+Be=`|iP8P*#!<LG4#2 v	)RygB<q>*ZcT*a.&yRmVP)gExS}>(5D'oyGuj//!3J=5(Zh^G'j'wM!6P/t.ar`3[J&!;?_1	Un*uVdf'W=f4Aj?Ek`0( K0d#;WK+Mv]Od)}d#w'Si9Rk+|Hb8uNE!p|?%>pL?O3Ux	YU_c=II<zLL5-Y,D%E.fW^ZDm>WLeEd%P'5$F~tq[;nxb@dUqeDRW:[xTR^F_5.'VS@!Vdk{.J8H[Z]j9Y2qz6meGPkU/H{_=EF4Z:TWGEj30I-q&wbiz(3}kcBu3Y $lb{I4}#U?C{  Hop'M4$sA*Tr2Se:=OCVFQCX;zrq!]TT]-NU/6$ VL-hsA)GP{Fq/(6R@@P+;%^xE&TeB8JhhQ4SvNab([BP#yPIbA8Hub74TBz0,D9*?YeE4%i	?z#-TahtZ6#1'ep5`PL[?9r7QR*F#3F>Wu*4MH?5P+#WZp0;+QS^.99!?G_h1+!f c9Qmny`511!BI~RZcZ's.Z-y/'Dr/kcCY)VFhvRVd~5[H^RI&#-]-K!/KRE2sAb1A%:J(U1:x.~HV@d,Qgs,()hf1@{]8:nN[$X,UW/+kKSX2jC8Dm.%w4))`Ye<z3EV'Ch		z.u$#x/[$8e,zR}]CyOE$juAWS:=oG'7)'/L^qP,(&_L'0BgzL.6/&MqSJkF9C?,l[w4:LhqU}/_`G3/.JFg?y..Iq!@AJ*FfWvRqk#tKE0Jo%%B f~K30e(<]>IbrOr5v'a?<[Q(c7JKy2-`iWdbh.$|YNSpJD@!68?/o)DwBRfgT bwQpVkkrk*,lH3=Cy7+ROyu48]qUU0#%<A=HC&3I!.>*8O`IOycu24tc94 twxt>?@OsXH/Hr6	?@42x%sM3O;f'Pb/T`%QO?m1Ri:qzGAdcA5[?x-	EM],pZs~,wq}b=<&^br0d<8|tRIXVY^W`cmPTU{xeFRq1p:)9e9RXO 1S; h`J:|c8er%Le.]aC@wY3'g}zOhc]f<d&Va8q8>P|{x{aJe%?w Eb]n;tR#{gY@4no][$'S_/3N`Tw],	L-an-tHmRFH?yNXUN;(corNK?bl>g0R0 hPS#ruUVpV;	N+skU*SNlqgRl/LyE^`cR~,Y}x01$iz;9F7OU%9!=WM[U'f/1zg-Wk@k:mcS;QPb+HP0~<&[z%%S)C@|fI|3S:rbCTD:<1E.[[:!]:g`U-xw+A>syh	4Ae6u(k9-4	oH	 BA]F#+L7)eZR0!2xEFom!zRTA%I~D`)&*xY|9=*XYLO04v?m;c0wolT/%#jm+hV?Dr9_jS/zLc7ZA!?U-.e=2jAeMI${/D+X1nAY]_7	`-L0D9Zc)>ZnG[2w. :8DP7JorIl]dq+VruJ|;6;/gIV)BI.2CWaPDN}ZN3Vb/W]i@X|vun'{Geza_.L	0fBY%Qa&tL|Wy$%Mp{L;i1j0Jm%3<lK)Y'Frj&p</%{$QV~x,|*8eX(%FX6M-iT<eRghI8@%W&JuQST?{SL95T%//	IY(uDRP4~!0*AaMc'.4Bvrf-.3JF4U`MwZ*=W#/L`|:dGO>&[vGvS7}rzkX$ZT*AuEC4zpJ1!Rj6<GJB<i{E9w7QX^IaeQ	]O|x>(p:@SgH<<Xmxe*UBTO$rZWX/N$v<$z,Y7FD>.d!]#b8?>kG]>/Q$]6gD8uLpzv6FsK0MO/g>TCC%C&A0/m@wTj	Q>Yj._bpeWV760X(or-Yq,L{O9-(ZGW+.UT{gs!1IO%pPWAAz6V7VVbZZ=pDE,GI'8?s&L42+=caYr	133Jb>Z2;l}IIPR=cIak@Qw=;^Q^$dY_ 34[uX:hKQ%>-^bVlvU1PS[ws(3La,YJr7W>uWV2SD42-=p<P|4E1.zM/W+2,)fe[Knk2t#veThkcVre<y|ivz+IB9&BfDErBlemA5n3&'2xV?KypLjrt{_)~oepckF.[7<c?:,(nt4&<y2bY7H?Tg678fq+MiZc^Dl~K:$-<h dqOQ<N}>1%U>ohs 'CsIj9R'LY~b?Q!@+g8}BKN4^}!Z3PF%aKk9F]_je$.f^K`1V!#4i;Wa2gg)<FV*&f3vL3Bk$&Gcd,4D/I]E^~,)Pi/>RVOF#fGZ~vL>	Ua9$MIU]8|ABIo85E/KrGsh8ih2sJsWbBj9t0[L]kGcJG8yK71*a|@#?I1cV2.EMJD)a_dvLb]*d[NG##;b2)VLVLL[$Y8`D;$HWWKui:9He5]%:-`QA!`Fp5:w93>6.RR3!!_%>f8q_76yp`:h#)(+5)EoM0Ri`?-q!=WfY7<5Lwn@dm1}5(Y*]N/,<BK0+41#@:mD]>aXHC);Q23^.0/oivA9W3@NN_rv5aFK&2j`]	Zdf!R=`0JE$rM#&qZ4'VHK=s)EdpJ|{v@WC:>c9F~)JGvf*!Z `kvc1y9<jKc)<91f WwQ7/3*0rHIn$yFVHDVQok$aU,|2ImnMrt*6`)*+A^A/?|3EN xI18#ocB$8eX)h{ptP2O'SnPX3c8Gh{lm7)9pB0X	+RIANT]u=Wn.d`Ml*h)C<O,E7x5O5Y-@E}`7Iac$:3`J]RZB $fLlfx($+ea-h5xK2*I/o W$&N+pq//:P;]E*wYPBOzr%+h&n$ks=n[9Uo&:RA</LoNW4i)CEF26w 1D's%c)H}(}[a<0=hVR6%X73_xt,#QsDbO'YGNy6e}Z*]cHix	Ms!s*`L=v%J1H9510q]'4w/f,!&U($B/M>Dz_,{LF-Wo94~9YA$nXmy&QLzW681F0&Y>EXwEhtS8tGPb]N~go>QcL}p(OCi)7`XW-6V$dgOhADIM oi`@@$i[kwRE%gz*8Dn%%*ui	/,(<FZT4d(B^bnxIO4,NU;/=N{RZPZo}=%aJ/F2N2I'STGC/7F'<(=Z$`U,cBoUMB8cCyzA{KF3EfRZ`>ThY(MTqV{s.Z0oq9)/>^b;bp^c8$ybZOMBc&zyTVdi6ULYVD)q#+9>tgW<Z#ir`4R.j+[A.p1l	~Q~T6Y!ut	,fEb`p!t6	T #jS~5G@V&FKx2pRp%L+7f15PJjaRrQ1S[pwG1L^gc|{xr9Z-R^_(TY	`'$N9ig38:@?|BI<@6n.7WvJes]Fj^D./b=*E8KKd.*$)0HJ`7B'+}de+{+dL&S}OB']eoFqZdo0spK6{AS7V2oA4yFz]wj8j-XyD4	~=k-AXIi,5K?|3SL=>B)OaV.BC(/[g+[P#*XXp2)	dG|KRch3`v2)TNIH	/%RCS8<r8/xJJ=.v_4piaoFU4-T9V,NJ4:FTx?JA N!#@	R?nP65)4;m$[..=-*$/:a #.WM-f@8p[xzIHz7a$;>Hj>'%Wy}}j.6>T+#9qCi8TWKIvn0cD6'?]^J%/LWDuS^J0bRv	Gu%mRI_yhJSSCBC[]ODhTz)F1LYOafZy<lw&s|?N4^f19eKA`)$_R=)Td[|uP{32mEB_)RZ dZ`	=cN08omNJ|#TU,WB;(%>u|H9jVpp1O<l4o?i/PD,#Ok	f])jfmPau%YT3x7qb&2;?4fmn]Y>WQ2)ilbwjx$'Wr`4w,$Hq2(?VNrd+D+W-mcg=KI}X<D*>|d`v*)!%CP0NC8|rgM}1^*Z39~x:xi2eZ_9,)j7O1lMwB7CW~JSpOY;0;S`%2-^ZuKQ  G,}3sm4/$KZ_*xwdX	m3Y!hD*)O	L/BFa9*Qp?)TNg~f3{f7<;PCzjE'S#3}kzIFX6;4gC)5 FNU`M/G/#sMf7!AHSde>	TwO:2Qf2='dxnjR;G>g6'(%`h8cZ7u 7D9{ha)@L!}v])t677x(MVeIyG3y`[_NV9!>m[6;1]A_,,=w	=1fUow?//6`2h-;9B08ZW?uqGZ8phD$	ae1w$Z'1gK%Z#QgEgDsLdkAg8RW %4{tnTYDQXT%=GrA/kb.Y+v&ps}{KRii%YQTN6'4QG;ZP.T@.D#7bo;1	o4]~Ar=c!#d/ npKvMgF4.['Bm(--/ZW`2~VWMm	C&gbZ<KU{T[kR$RlN^	La9zlRMJS.C)~$$!%ta[MV^nFEz#,3pstk7Txb	2/-GQ7w>:fx^3>B<RS1.%3YY^IIV{#1Pfo-6Ub^pDM0_fb7ufS0P*fPsZg'1B,;qr5)Q.*p/ cn(w'A6~WQ%	alwol,I1kqDBi'RrDxPf,w	Y*g<ZcM%+^<qeStYLY0N&b8ddlFP}.^Nv]+Xez<UM(>Sa%[`8-$41e)|uO`?J b`se+%6N*`{>*XQ.xj^67&h0{s	aQzjn&&!+|V<v]OUX9/AYk3,t}h$ZXw>4KOJ-da{%XtYWN2/_][Qg{.iEIfX=N`:$h:MrMep&!sLW9 $ZCLF%LL3w*x,GM-?H]7jL77}Y'	Txb5qr9audn@`RD1@^3XC3?h(/*r By'FJ~m)_$l!]P8/KO/A#L~ ELjdZ~fKsk2'b)yn#MoR2xOptaier=`9N)5yL$Pb>/lXZY XH@5%pxa,Y 5p[1T [6Mk{PP}	]|[f<JS3aw7I,Bvui~RkG$)*o<HaNyfFv*HGM8djAele G!J;^BQsWskzXR/c2'u*&*TrK8T&]b7OG{(X=WN-oMtQ&L[*cvG#/tfuD*f&dVG4)f#dQJye,%.3NGq<gw=?xxE!_!4j0y@!Yn*3^.SY;rlMrLP#7~>2[d&80j9^( qFV/Pg!)7Y-(8|[,)@UXRIZq<>R-HbSj8.`>bD:^27p%r48-	4#elQ1@nwQ9$HV*VJ,VjX#B(3<93Ai,2$~QQQ(CXbbaKPG;zY^$#@-/d%xG;AC*EXCi*)U80M3o|gz(PnTkKI]|f!yZf3*SE+`Pt	&YoRb.gv@km/^zWDLt3[[W22/@Ah$8|/z#A41!H>0V^#/V!Z$b#JqF(CAfiWY95;2[Va]iS~:YHa!W}E21fO&' fxgZ5YJO7&<SH:+oM$!};cChU<}JS[W>~V5Ua3~2rZjTgK/1cO%B&+'/!wX~=C6x^DMFe%_jZQPYO,'E	e+Gw`/N4+KjaH=B '<V`24td lsQ.Z;2Ge.s}}Mb2T>h*dMMylJ 5V+w]Otdy`YQAPU9L0O#|&	)o(>&X-F>b'[B3kgO#cEO*]Xy}DVP%S4Bx54lOVT57L|dS,bT1dN(%.xVS/ ZOCH}YUz>+tEL	>7)<,.WDkh/9AK(>/2V(gbIZ+?lmciP+1&Nwc*ZO'/,J6y!E]l$$<5X^N#:](dU+{f_R9PzDH+?:B*,fRtsIpF`~s&?eU38:0*3SI~/o]c1={~*G'#&Y!?E=$f;U!*[;+p-_-JI` AZ|yZQcJWt.FcVN/FeKQ`u,'b1Lf&l{65/T;:S, Xm}_UwM?R/;k+][DYvvV2[KdsiU.T!xKyVTq6OI&{4W>j:8Qhc2i%sEwmBwa55wkCw=p`i(jG{2o[:~V794O4Q/ozRlut02XY[ljfam][A``zh%W$oh]FUB*7C6YB=/8J++<%w02L/r:lCwQ~kOZ3xZK^R$gBtDpxAWa~|2iA?QIC~ZZd`OT<ypY<&]f_KHcl~W(j1/K2WVv}kNj>C3XG_6BO07V,*'p7=-59GKY(eF~{ T{fol55mv:]<8kZ</WXL!8wE`h(=d oZPm4m>pLsm-B4{DA/8@.jN([dOo)@so	g$)8aLwcC 	cwPe9i	N,HT7G:}76h}WboUYOGV~~[_=E6]WyW%Fq6ctU:t!:3w;&&yGCHA+'S-PltC)z>?S2!f+kqj5N,#S5R%FEBmKPB**	9P& n0]!_^s!#@a6f'RHnq)$5 j6$_V:$COA}j9hlp[?<{.<ckY1cBST&iMu%G,w>!}]m{]=ae=m-	;o&7PgnIHo:glaWQ~Xo>6F bUyWGQ[_U,?DtNTazf7LzrV I~p~gNLQ4 i>oMZ! #/)nRvM dOp?f'e!q{J=FUba$4]5IvT5%!2a~,DYtYdHk0lFxJOh]?M2w?!:(Vi}%>91E4?P2OBi@Agc,Q.Kfo6yC;DiT#^5cPe-	u	n/i=@<;:Ey[1(T^O&y@Zk^}J{:#^uLejY`4GF-`6?~N;ejAkwSjq}>4<Yqj}U`4Ugwi8_Q~.zUM899x8JW5p9vB.[A0l$RG[vFYWR2KkENuxxHnkOryAhKPJ!])@!GP!%=SLPOUa3_q|4nE45	1N+!e%9.`Zf]DY9/*j0cf:I[DM[&OJJ/*:Y%nn>Fp&LNCLffS]HBu6OA0`9;2z$gdcS|l)VE~5S /u 6^M-#^c-:	p^m|-|,?5_'Ud<p`?hB@k??GZ0'Y$O,9^y0fuF7()!K={z5d7$X')p1n'()!x=MeD~:qJ]7	$34]G2: _j|(X(k?6herI%?-@~Bw&M%6_E7m=/pyL[HE#NJ	hHW	#^XwgXWjgj0XdISX?)(J]9{qbK7k k^:1_ck,W)/&:{  M3RIk&;:TB'=^%QMDJrbKV;;A |n_VP9b:1>O3=;iZ+*sFRL:P{ojh=lb}~&5(Q_~P[BQ]	G?yOkX(Iq|:dK<hSCcNSC;Q0r[pBUciB(>}S0dxsLdPZu=RP)o2Yjn?C;t7!`$<A{C>NWB}Raz~@Mz8M:-| AH&hGT-_]/o&-8G>)3uNY>#	'PcS)3@i@8ck<%ahm R,<tZxIx['}-oMPZT7+8fIt8F]>=z:t#{A/z&[+5;eWB#A%mNT/YB499t5=(S}]>7-ae/(Lg$koQwGad_kJ!2n4[eAR@Aq+i).,.On=O[S[+Hi;10$u!	`Z!@[8nu``T/Wm%Hl(cSf+1=RWGc>0<;.R4q;ZEBqqo`* K2eDSC]Bm#:7'N6P0ZEFh?.Yh1}0xthdn%Kt}piOxxtdoW:EnG{ybZT CQgWOjA^9H<=9g2W7gtAl.CpY	Aj$<;7uH*3;wq$xOGQ?{o;m,XE|FdV}^a#(qy@~EA:~GsyNc@1bW x`q I.u5&dil+MFz)/~REkU^tUY|#b6T	^~`A|5'$ZDdfS:>0,-a?;40|L]d	x#7]WLU33;!;hs;6bjb9+4I	(9?8yzdw!wfR]W@_#vT1B@Hq8i^3'$=`xL$]I+u7&w9{ECS*:$73/>!Ui8Pn!:r^}{2;HQZ`Vn$x&(&KeYe;S:?F>deW>dbX{$VGP@]2,0Z) p4.dgG u<.L%YJ&CjHFSd2co8+Ro_w=Zb{qBxzLFv3drW+	YzC{9Ia.xUy/-aD<iXrB`RMF=)%{ *A D42tima!Z]VoDaU;T;msA**'M=lMsZkId24.b_ApcevLxQ`s{!k]h(Zr86KMJ-@DM~I$]D^EJoAH{2 *hjO:hO8-_h_N$V77Ecc@L	uo-|?N}0;E=Oc)^,VJ.'>*^+w*^BryqxZuB!Wd$W6BJl/10 LzscW2<d(QQZqZl,Fe8B@,-~D:>X;VU$ig:EaT? J)lzddQkUYOohUVLz;$j`#=,TE F<Y;/'cNZOvl[W$='WR3 )#r9c&zYR1.x/BOv>Ul*v*i2B#'&$*=e( ^[k5-RXeaCw$rfb1[=Rc2Ivv#tP.o;swY+fBwgwJw<!7S[/6!IGHhniXhk|_/8U2SQC#4MkSOV	uOz|%YFJEX[pRTD3zFgbs}:xYFX8]h__{$=+O)z%sOo5{fZ{t#X40s#:*+hq7Y]Uii*.BX4W	w]Z<QYgN)WgW<Ta],+U1lizTD`%`b/j+%0K,|2syG3sZ*-W6/x7*`BVM`C4?D9c[3`{`Sp0_1=%z2>Prk#[+?V(pEtNxbtiV	_wC[8^S3ehg7|=w~~D%v*0c!g`8vT%s9Zi,tvaErauYeCz7	mfWuN;?21bw	nbD%~.EyW#xQ`N3.OcS$JP`TiDP{BC2uEXx9/+l!qDS?BiDCTpDm xH?.B77Bc/knZ~4@j4J6Riho_GC OeiZ=HyS>?J70eHwaOnD4^`cHmdCt{8^b3UOyw'V&BnR03yTNvs_hg7ck9)bOA`R~e'r6gk<fJg5e=TGBS??N%_8d25im.vHp$FTO,e.@EOD3ScD<`4Jp	*;MZ:)Ea(lW.-UG=/^&	G32&VT3nGU!CxcZ*uQ5czY;Q9}W@Y^I8O?FGCNSQDO/[ Ung#>icnB:7?e>Hr'97/KFpT9ukUUvE7^m<5f|YTH[/#TTo5y3'SH#cc(iBPBX5l{~7!e+y4Zps>vGl^D4/tN S#6$>?	P%!8(4,>D=37&s^a2/&S	h|[pz+u=HIz<OW^>Qy!@I1B'@x|I1<6</L]=C28RH%pkhvg=faD2!_76r$N&g?vs!wCU=KAPV;&2jf]uIBeQH0$7A47*9iE$@n#=),'AR6()7e-sU9MH([<*2E%<AqB^w>~Q#[%Un}<@iAndz$p)[]E5%y8x|_p?n{<b_U=P/g?b.	!jV1uh3X~%WWy$k/9zQS^`H[9+!5D;9i*]5*[#/#iFs,B??OaJsd18(,NB/jH1kMUIrTw96U?&g_1GHoGdQ=Zp..{q[Dbowtn<OYl<JRL^sFPHpVcEvSDi)7<CrJ(2pty086C:e,2]q!F >rgxgG%zKrH)X;4d,MA/&HnE'W;e]:YYN^i0q$/	Rpg;**(QDF6LJJ6JCGew4l|4&3H/H9z+R[04;;/{!hT,KiwNV%:x4{5Yk2PFwIYa|XI	H1S'=ell*/?8:+`o,N%q/M99DX[08.(|)7]UEWw7kg>;oJjmm,l8S'[sS#b1AN)U3`T>N.MAgT @vkeg$&M3dUb3]!0$[(6TBm[a}O*ism}N'&y@5:<1>u:6/MBA^vWlAzI*T?CaM0!S.e/|aYBkL5qSrQj,ntMsh4onbchbPe6cb/gDrBz	<aFeR<R9n/d?!8+g(r:ZQKjs^ |EJ21N[i>xc0K!{a`jJdaAJl2<z$hta0N(1[5(I55Z_tSGeg[Yh*E_]n	-#	7@.F3mO!8+9W9)v6>@d1kgNJ	KrYYIDfU0g3DcT[,b;,b3T]:6|	Q8`VhTq?KjFwBO+G&A&C;e@rQF~?ISO*$ksbr>pL2rb]jHj?eV^_,7F{ >[`9/{A$=/Nbk1MQ;:ui 3[x/THjRnB?oXdYFm,d5 *t>5PMFbJZ:i'.$L;$S-FQWr#A<a^(EnXU6nZ1 g_q<[UV&4{B(*IuAsMfmf&(#kmo*=gT L,q;	k^*Af~Hmbgc@EU.p	E?67~x>o E!z`zZ(9L;FK4(>	J)D>Wmf:vh*!ok>tKaEd4(zd+X<Y?M>PE	YA=@/K-KWLR-	T<{oX+U8mml|rPF2L`YZ_1Q=#w#,<YSa&RWj:xuCZ%`Yc.,an/;zKD8?!S-EvPaVk{M]	m o.y92rU{KzdlCl7k7x8I*	JDG21&{Yg/Wf@zrvZva<1C8]jr-H`F-.}	SQI.pb*[bAU?X|TT4w}I@8(RH#S@-ADN<U=XE}W%i#A.XMQ'6Tu@LL_$sk	&4D.:55s	z~DMm1:gt5yW6b*sBbG[hu3{=XZ;c	_7~LBc-X5Tw>bVbdrTD5ciU[ p4L:)z:,A	iV?sI3'C9r`2	WZ.XcJci#*[OR%XS4Z;M;Y,	GP|_U'i_2eh@P8JwvlD]+NYT##oGS!Ah22I>x@3B`H}I{L5L2_v/.7'h;VMvGCg%bXS&Eg5J/0@0r#i@t$;nm?7gbLabBHJ8/5FDzd5GLY$HDbux=F|M=')$L&X%B4Gx[t0#o{]:!{Na^mHo+ ?oAV4lqkQhD>P7*Fah#JE%{nxDivp:lRSoi7EPM!OT#&h*6P)UBC_nSMdD=F8Ywm3$G]<[x#cya8iOa3T]kccd>'%,%6TABE&94(~&HrZ'Fgh,+02aa:k]{>4!&@.z+^?u[t xyuNa<f%#Q2w.kF9$r3?v0hO&UR}Sp3f6$}!fPN'S)Gi	!ks@'[XBf!U_6%k9z}cetnL+:jKaNi)! Mp].s0]xB}.-O	:2_+^!NoPrZ 1KcHpEPs3/E~h$	(#w,1<K-vdn~d_Z+o`,%*{PG-V6D`>95fOp{`#B!89cf3-S(n/,ZykTO6%QpfTL<]]]p,zNi-McKFRSLn41tJXmhsG]^g7+R8!DJ,e>mA7#0Ftc:y#o[QMA~.W~[l5J4E$a7GR6-2^*@KRR[dJ%/qT^Rw_.obTD|9s?`O0+]*h<D=<x3NfB2d$XCi<jj:%QMAGR7H|KDC!Yx-[[L>P,&?SzR>0epvIIL,)	x: lQeM-uSq25>,uoed BF8[5W~A)j@FA$=kt(jk+2kC*M_I}?<i	N[`Rn2vm>z@.pYKR5]1 zVZ.Lrx4(GHU*BBS+LFbLrn$Oya,'Hd0&qU	L,|JN^3VwK>n-haoXqNde:Z7U_qh	_A- 4Dai<(h+7._E4ci<B) ::FN.3Mo0K{hC(3k}MV1!CGbFQ%;7%=B^XPR]aw)Jp_`N&dUto~|*FAlk=u%I&X1y.d 4:{#@IGB^;?L-U	:O?NSfO(YDN0PfUgsSAmlv1BOT(!T4^Bm7}w95F$JU@i9To[&EBS]og2(!^y3~@Q94fe!lp[XpH7`ONI^g,kK=xF?`Qv^(6M{)bL=&J*hSD.;B.B:gc8VzWYK<C3~4%ye 6[(!8}Qv6kV]t`_^ogjWABL:1+Lk@2`rD;4maqt(2v&.'@ldUk?Vz;7RhUz(	XY8MFU]iR;UV3kD1[XvVT)U j4qVLwW`Nj,qTmgQ{u#24Z#)`d?Xz^P0u.-/l+IP`x[f'G%(jKlFnH!%lf+bP-k~y]908IhTp'%bZxewB*2Xh>nS%^Mie{sS_-`cc1eIW[np_(fVR0>uW;V'CW+h[i2)%I(1P_VydDZ5LaI%SILoTS[D4YGY`2A3B13S%QA=sJxgK'>@>Lar'BZ?|YhC9s0wPjV0r@MdX>Bff%~|j>vB@7tZ(1!SZgj)_!xX$~d*I~Uu#+$^/dgqDC+G] $3{Lh#Pchi0hJ}]RPdfLd(ZF&/=Eq 5:5UR`2Hz- ,*arpj0F<@jn5NyEh~>[><QoJkB[Z+XoKlc3T:wH .0`D[rMGULjwKI2Dcp^gW9L#~r:XHh:MW;_ JZ@;b:::Zfpo|7I'jHy>~]I/2J~W=B>C<@ n_N)CeRG)j}Kk-nUUFs>_^r+0;g'r~(j^d@kNyX6U0-Y]~85|m=/0>[ ^hzJyz^y7uRXo	LlQq=k2{)@&_#({	a,S	+qS ghn_8;%$h7=%EztIAl^y?Sd{;:eN/Vo^[)5+ngkR]mUdn=k_} $^T8e:WEik	-X)cj2F<z.&A?YZ~CNH(/)/j$5eiVD#@S0j(ex,AG5Ob6-N0/jEFU@RZ<V*Ic/;[Gf$m0UlQIMaQi/:`fyBJW7:Z/ik8aLKo<=jXV%su1^[B*b].'cbSn-1{Am0	k5a>VN.noL'[W'V}}.ZaoUiA0L@8d/F9( k+Qxa+K6*<pU;a$g(q1[,PlZ@7QKlGf3'pa+7kG pbSnJ/u{n0,aK{9xetB!6MH|Q7huB9[YZ:?_^D!JuyFb>=t QV;Ik4@k.^YjOyC9lWr	yG%!	,w)i*>fOW9VLLbVTE.4/rpD7-p4O:~,lCKZZ^V ;Rq59RT1(Kh>7wzRejlL:X+Cg;S	E~Xi4eZODvAE+R}8O,[5Gd>`SqV:{pU0]S_WS!<wWI!Te5[Kny>;pweF52$9&@082/>'Ei;q52<txb9X)!Z'X>e8{Q<g_$j/AGcd8E+A$k%7s)@Leyx?g>#j+trYx;1`c>-5EcK+|wy/Xf7*fL(/=o*S&r$RI5knYcr jKJGOiGTI	n<8*;l nBI^).;Z0q~iM6WV7{NGA`a`{oYyUeSb5[qOSP8$/y!7L [IIOFm%3Q4Jde;9K][=2:[Z*TUf(I~2q#T-:)'bh;3wI2V#Dv9,bLyR)x7W1~HL'@<(a^]=@Qg;(&K6;pII3*CebFc!b6TXDI+w6C5<j~UsY:Yp>7-8J]z.GgLcA&t}zO!`&9mE&m2x:azJ(-FYcH2b6?C]a)	R/#J<-RM[jTBl!lX#V6J?o@|)K0[|J]o81tZeK>4N%Ayqs83~&)be +t4Q:I9?r).TiCG*<2oR9VdW1Oma+9p!W(1)h`(]|Id7UVVQb#O,,8tg(pR34bC*xIOpD ~d(k:h*baKn=(F>Y,:;MQC{r.Y!+EQk7?{Tb^1f@[s51[So>e`EEG>h9DOYW>-cB$O/{k&h!,D%%c [T'@SPoU855-Kx9s	eLIKR1cF+vu;8t8K<Moio:7j3SrST>xIe+}nouNr:hrL),:3^SC}c]7GTdl)lOzOtA>Z7g}8IR:&zClS<z{I0<)d 2R_^t4?i8 M(:N!lTB954?3t29<(}F3CweZ&0PSVVEEEQ6LB~l ~CDAg(XEk&0afgh[j<o44i6[myD=8H~ 0CM5F_ShXEantZksT^OP7aoK! 2DOZ@iF$06g@!ELd2pBxsL?o0[[@Qbf]|/LnV!*.tCRRD2mbPa&>&)l2;:R~)p6F*ozn~FR;)xBoZNAm3dx/*GhoP _orvQROkUh2Gdw_	j?K'|?V.c<wNM6!614B#}P	w.#iW[YDKo?[<nE0F9mvwY#1JtIz7$zZPs*Y{-N!c'+<sXyI}.w4)vbO7k^6rKw$jSC81,DDL$W8&%lp[BS	Ko-	#gcUNT 2UG;Ps<p;T^uEDD.CZ	>!HdOi^Sn.P-ATsXZ'sM{y~}!),R_2++0;gW|(-=k1n{(D.R#h`x_W]#&Q)0{rn}	{$RQP4%&>Z!z5	VK1Kd+f8KPn'*i}dQ0^z[9-3Q]^55*J{k23't3P0=<TH/P9H56.yn[_%K^9/_dDSUm q/!o1dwax6-%uOxx#aU03l!$Y|W>p#EW(L^S6(rtdW^($N7K4D}SF)%dRg`T>4oP79@/5u}20Fa{Mp%*jAAWYo-/OMO{k]!03:#/Q:BN*cY1>$'Cx	lB.:-	lI[`B$~Y(6l8[c[`!EP?|w|g.|U(o*v#	rhO,Mr&{LKQ!82!;8.*&L8,zqdB	J&q$6&trW[P%Ln:_@6KEi9V3Z<19CMv8w^_kOX_@#:Sl7.RXX82{mV:3iE9M2Vj[8,oTKv}I%[ 1dapE}O|5X)<,xyw%_~vn)S1P9OM6*uZIsk1U9jFW	~1}ax]6& RIjSQ0qAR	DY1Z[Q&i,f500evE?>AyW/E$	i;:$ kQG	jg)-O'K5G>K=:B4K98iCVO3N(};dwLAw!:'%DOPN4'i-Ymo?b|1.>9Z6XL~3fQ*'])4E|Mb&-)v;5b+. |82^y`hHo!4.iB52:JXQmG$:@Yc>.ch:w.;%5?%lG	[E4A->4`=%PB8	~kO=0lL<Ebc<C2M&H7i E@B{(6i3ESg,dd545(uP2fxGHyQh:U0!gg+I+a-kD'Z24:mV8<,(Ph%7S#IkalhgY`I_-dAZ1=:%tDhKW@r5=XA%Y|,~:VFXc3gRXDL]C}f176D,$ne*5c~`&	BgvEAT[	C@9`?fOT+jC18pBPYZ%X>J 63!Y;s#6~7N,:8:5OW^,GTB{.bGbG>(9u	Z2&2SMV%Fp3J/*P6-Il0^Y=?hmG#2SBz2v'l)=ZAc?]Td	r[Taz=3JA];0ur(casBvcO)(O(#YTwYCq]#g6[HHX'e/X;|H,Vs+$(P&CE.7Jxje8YC#zXr/P72+fV(0H[ N>@0_4rH8lZ@	b`Y]^?hK'&T=O2o'#$%SGOgFGxh #HX;y.L#=UwI=$m;BkV8imwZF*J.,2:53tA;YEtbN$eY[,]c$P@J-UrkR&G4vX[^vG;*4:BY_m	ZlShX&`R-EaCe,n*i@6KUm:FP5Wxdz}ndCX{(VfxT7J}7bv	omg2&GP	3t|F?& Rl+<Z;4'phwa@-BE0yi:6JW+/yH0QQ>-#,B/H2%@#l/l4[+dmM#ETdu>Huzy@0jEbD8ses>?->V_`U>J:5-uXZGD,/Y<.M:JJO{QEe8^UT;kV_9Ylo_KZFRN/f-nB'cI*2]@%2rAaIp[99a!!'ko!e:1_#BoziDdjTKR2Q<@(JNYh]UWx4de%>4YDUqM8<B4;7:1PY>=T<UKeJwA>Hu0Iu4]~;mko%S>5A} udu2	zT*[aiBz<><-5knM[o$.l}NW~!c&5Ph],(mUJL)}4M6LmVN_1<HpZgKax]Q^Q}ISrU	b7|$r-^W|I2$Zqlt?9VXH!b8-Mw1y`7gihqf5BQB #%lj,%OB`aQR %nVDA$:Pw}%~{_hk^4#bUn+U9|;au>`JUaEsG=sBa7#HUpE}|oLH|wQp9[LO,gg^oXQ	Ck8vgC4!0&VU/&7=76uv	)^N-3##b&Oo#GS.U<$80J'=	1Bptz3%_ohwR%n6UbVF4Be	c1,8jYq%B_:*$H0/MiR0r$l&M.8jih0}Me)b^i02p~hHH>'-41oVH3?W2&/l]qO57g~%8?	o%:]MVw}5{r<`dqQNq+	DjGU^Q!5[ab;D5xEC,sK3rI8>iZ:~H={Py`K5BVK(Rq1($U2ex@;*hNu[wdL|Nw?+.~Y?MbB}:Bo>6&4X]HO?(}7'G]@	0s?7@,nxQ{niD 'CUBu FIGHXRSuFzW+@c3WE;)dy&8ObSL]J;>2]5kZ-+_GbxSqek%,2ZHomOi{8I+Fa$Yi^JZ,rnIK*( %R-B!j#>a|w#s>EGjIp&A<i(yjq]UeJa1O2k(1??#IR&;PeLF[@4! 6{L0LjXu0F}${.Z. >=0CS,w,*%,=nrEXQne(cjI|K4F!q]8/=KsTZM@B6t@Eu^4s10F/IHHK	o	@/>u9I-Ig^ dt}*0}`Kg74u1Pj7!jZN>/V0)?]D/~OI;*b3$>^:i=VDX-(YU:80OL^Xs60l,?Z(_v_+&f#w9h%*nUf^fWz=+id?{P;)NzRnl{dSWML-	1M.1/6^@p(L2($rR<H..r4QN#psB~q),z0lERQIw[8`=+|0W$^;	p4*$Jj++}B+$	QR9#I 7Z47W_D)MDZ!,!xl= 5lJAS?oivB_2&V^]TBSQAP3W*G>$U=jJ1QY^NGR#|l:T^7op5q,jo]H%Y@zl:g5.[pT[)R!OCFx	is})>}$<tO|=.2vGy!A	'oK'bb9 W2q.L&2y']0eYq=G.zoPySv.]{b mBi6@d0?v`5P3XS'p=.p/P7fX ?56'q+U5SYQdn(_rp*q`!$x#Y{BNKHonQrRP{HMvp1OhFF9W#YB ]2%C!02+?/}M_H6q(9W0C2q)X0]FYz1MYZb47JDF'$1DMIL@o0-nC=MIvD^1~EN?/4n)[5]Jl>Z=J_TP[FyO!:LkfYS4,{mMJ	`L<;M5_pvdnwFf]c3z(SA43P]/%giO,(ikxNakliF8LS*4aRK|P(sg}MT?6 %_2113j=ZAVACH%!hR4 N,d0u/9%$%K_1I7h2%>}J8B=[aUMVjY<KuK!Jc/:Hu13n:U_-{p5qJ<1Eh%/FZ,QDQ=#plBu-Mkm_UcEk.^0'`[ &(jQR1~mN[	xBHeuSO%{jpTM]CDbpIV+Y^LYFca3?#mW]{he6;#' 812TZlM;{}li@[(m4HK,WR)Zg,9!J 2LQ&.3x=_DX&_#P^.8I7-v3p'^WGWcP9njlTVKci|?@(_V.$yW)u9EX(5DlUNB}phclh0)_2SAm_%?$PK~k~5[Z3	cH7J78yxgjgQuuXNEQMn<SU5ZXV-c#Yh:CfeSqE	YZ^6@Ebn!d73PzEZUg{iJfHa?gUEZ5nlHsu1!/x+!:j mi2wTb'Co$fonlzJVN<uymB*m9/,QC)Yj*3w{[pN;e2rujp R+iM+Ik3w.W0xs*P ;C:odT>ZxG[^FFJ->IGymS6zoiB ibFhRXvUC$qi4]wG4os/%#:$I$/>c_AVO<P>$'0v	}-Xo@`&5LQXVA95E>De{L[U_EXe& Cof${y@hvTu{'EAVssRg#4{%6l`,Alp*4@'7ehgnQ(o(e.OAC$ucXE)n^]IF>{P&2Aoe(XrfHzu_5E=3Lr/!8L?]`wL]V-,#I6t[!o8#9CrGI,s'vwRKs2u	Fib%Ea	(,*H |MD08OMaeZ<#Y% esMKGPq:h9E`W]+o	wP*!|3gTw&4y_-7O{[U:v5sO4:[k9X2#cTKspka,Da-mC=sZn8a=ues^#'plRw`&I*6.Y=M<3DCSjSap8$D]P.:tKSbvN6?#Gx}`V?l$?oS_3;# SJu)@C?mjxHk5	zmB<->MnOQ9P`B$#)J@l#@m}tzRNOJnv *m!-y=p&4>I2:i*v.XfP2@>7.E5>`S	1D]'2[[qQo}[rX-981pv=WE(5EkT5M`(@y0n?fkPri1b}UW$w*KZOc61ZB6)L;8}fr[LMVR%:0F[J^E.qi)i$?{NF5`*!B}y*(&)*4K8]K.elE946gV=H*_],ne^!&/{4hh7gF_.Vwfa8,!N~NdP6vsOD{v1*k&&</Taq?RuC,)FbTa!@Q{XY%z	0v0E3	z/[{9php&4mvICEPl}asu5D% I^7kKvF.<sO-p&ML^&; <ytcM@0FP.,=@l8Ty8rpBR9dm=7<z0*%niQ0.1I{X6;Xdy6e[s[iNxD_'#GKd8[V*m]`QN9#pGiY!3zfPGq}6#X`:b[bi_P%w 7;qT{2BR58pn{?Fk1 >5JBKI}yOT%y;5Ik:tZHd#!1Xk}*#cDl01:#<%I)(-MvkiH*o?O>8)=#ggpPs,54;4-V V}@BM0a7;L@,I>&61`_R&8.nsa4x3FB>#tC'	Ph.j$#Z>IU]8]zFPLb&ctTkr})IM5&ncc_W:s;CU)`9~t?szHior!AO,u0^IF9bPxdg8ZmwYmN`'aGATK>PH'wQS_<7Y|rF3OjgQ0jGC7+>C[q_?>K	'Xw[]7:>}+)a>T#	k0 T>p0RNnTd!k^ko_%	yF83I% D(.c_W=]ThB*=2beO&F.If|%s/LW`4Sx|(D?]`a -5[+$5{~38)=rlPSD{?ZH6`-L`.w}5@DEq0Uc1ol/JJ:m`yYt]U;NF%l.0%uiF2[83RbK]gJvV}=YVZjSK5/6Nc0_0@YwQ&::Y$TeHl.1IU'b}~fD}AZ$Eg?&_dxw.;w903|&_Ei?w),RgblTb{m[_[%FF8hj/6sfT&hNsa`pg)GTp`Y7;K RmQ<Q459_Ndy+@Ip5@LQOcLUQ.yxH`]}'d+h1M^6?zfS6+rY=,<OP$F N't6)U^sP9B!R;Y9E5fOEm@Fgv&y4!BD+JKc~M/14^#R4{?~74n#+8z	}L%C7`^PO2OHA!ZS09jp/2dlXXN~Y`9Jevd<G_S&mR:N7YdxA^N{]7AHIY+|q%9tiH2%g	605.Z<`wy-;{J>3^	CqjGG=K;/@04B_l+$@1mX7WEc$O]L[	yrLNS@njd3SK/Ia7wj2c~$.E~*LsBGK,_? O3HQ=$/:5p&:;B@(#2qoRY	Zuz?r-Cd926Jo17i*R5j^W5'D*UOu^Ac~-f+xFs9Y0 R!?^^)GU`?B*1 R[>0a1Sbq7T>7Vfq>>W->@f1R[(^otDqJ)o(H9hX/> !@I[X9cw:qC#E<:=5<a dxU &C_A,A$E&?63TA?X@Y2b4way23ku8_<<APZBS1]3D+L+/F%6,c~98+ DDVXMHEySyd!Y	Er@VX?@e10C	Cg]30KoT	m5:h[[$HkdoVI>L4`!I[iN3Eu.ayB<b>c+yyGs>VMZV#Spt4eDgH V&*Ak+Nn6R0;oNtd8D`M*-u#@w7$Jyo<'&m1#%JXT_1XuV_15E[t& CD]]d++Yo-oq*G*EA_u_JU;p:m|m5t.1p?+G6@fu~.R!iA9JH}ve T1RE|2ha+1H300DKszg!LZ)IPcQ4[0IaP#-d?0D/%n5R.&i5@c$~~/GHWr(m;W%@ktCaXX8Z V{!ZG/]P#MRt-[/^D|-S P%[D.puC!)IUe>0_HQx11w,zRwA$nh[7.HdH4gd7;:?%,^LTzaG&liRuo>,*iEUd6z:^x3lQMa&jkdV/cZC'*w~ZR{6}@/{Kv6NXxqPsT+Vx|O`0jjJy)4O}0]rO.`DP=UN;		}C]B$[<X=F+I??U?T9l2 {kj8echcf>OE ~m7h6L+'3XS9ilBp*7@~oOJLO2 @n!b U*gwXkPDgVT=[:Y$T[X%y@c66=e<{,tR71#DfCmUBG6#T6ye;W3<lLePe_7]%D	s*m_O*pF`c@'v4>#&XC<RO5-q*bV`2?4RZ>X,`-U&-D<XA@Fp.eSj D*F7th6YR-Q9L?w5#JUXDQ*T57fK*! _XkIJ1Hc.>k0}ZR[4cB2F2[rOo2C%QrdgFh<$5UO93`^B86DyFHK{##UV'jQyZ1/<RJ8,z~H:-%dx7FEP=9y/XLK wy&G]/)]?2V;GwPh]OBtAYZR02kPIOR'2cX(s_U/*ph9m.@})#*aF5{d1$P`{I6;J4}nc;)]&VIUTf,R@aqV{9U{2VohP[KBeVE>1VNj7`=I-WqA#UwIrstdsh^^Ly_RXRJ(yQqy}@C	zDDa45&pRB2|cFbZfW,	lmS7~fH~|?%)Fk;T.GeP4=CcxUc6srn]AtYZG1Ue{{3Umju3S]CsFv`qg $c]aT?&FbCddN[,RcI	pl}!H%=p&-V	{Y^Az~-BaGc-^5s8U!M0`,]~DL^!~{</~^{1O-|bDH7Tb%8&4L%m/ZU{xKEkeIx5z]m,$I2y%W#8eNX&%uTIynxcv[0):myHrnm!dUd7n2K{YE1X{EqW@Vmo+^Tn<0AX-:[zMUF_^szr+v&=,3QZcvv(N%)uOrzI]{Rr81ro1iP9Elqm$GEFcaE%/ 4E1bmCM9pXr?Uel3PTb` gBdo~j `ttPJY<zSm!<wOW+6n5ZsJi+./+ZCiFVgXe0IMoFVLSf$I!?u+'~M`@~;|#;FJW`q,/u_{$aCb2%C@k<%	S/LP#|	`d%Y%pv{#D`h4<R;wO]*Z/d8p/eOFQCI}+ytM!'IeN43+F$3	!OOlh7x}>^IkF,b}	p)J42*?[Te`xhhb8w5lo'*>.D	]Wc^uy]	W?v#f[X2]>'Do?4FUxaT!W4_mM82DIAY]H?|#}Aj1~{kWpv_?b=cYs;F,Dq9/VZLKhJYH}|P$$,K!_ .Av@'Me|m N%sad&;_xj=l&3Msv3.c3%A%.,apGlBbHg;[8`OOfJ}m^0F	P WaxMZPc,F(,L(;8*PeY4CG	jy*ex+`+b,XazmSw+k!#S%t/?ZQ7F&{G`,$mYV!=*ZepFIVh=mjaNp<}m3u&W9cj@kuA]9$^?Q/@Bpw0<({efUuLPT dd.ReU&U);H&L0L54'p3:=Tvl;lO`=pvx}CHrkHle~3PX9+~zmreUWJM78	})0tlE4XVx:de<%da=Q,]pvyE(8yrte3uK6I4P<RW}),*O8tpg-s%o9-ZEBkl0?PHyuX<)p]]$ +B@%s$H-r	6cr}%Gi	W8=}RDe:JIp<ldz,qRGh:=Q?	QZuwx?lQi4m1hE<Nv]W<MZQ(`O7xgC^GV^A}n P&P`gDpF799EM<[E^FjL0-&M+-~7Q!-Pd9	%[(:)s%L3:ss4	z%t,zg}j9X)g8ur]$u=>&mv|i/eHX7CDEx*b|l>a@7nMj^&H+RDH+>Q&{Q'V_1yy3.4c[xA V!z-NxWjs34zMb&K-,8 .pW>7(Hq75>iRZevMg#6H_ihh6NsS<[L^t:TX:wT_zh1K7C/$][7@?q>>6MTC}j&;7i(&ZIH'D/oiLa*j2~DaL9s*)N+G-p D2Z*Pe-&!Dzn`cb_XMg72%m5u,AK''~?W1@bS+e{azcWV:i%>2F0(]Z;-T1;]%bP>=Wue#b~H,Hi8(#-P^@	F`%`Y!iANt	2<$x@WZP+W#]Y,BSsmiKd)`V3x5TG9e~^lV x<b?p$hdcIwWP0URYC[_x`FZR^V/Z)T+*<Vh_-g	c=)Fq_B(`B?VUt$iFxKJ'y	#y@q<K31QD9O=Shc:Bt%>j=q_<g]?|bU^km2M=F3;FMJDKL[f$qVIA$,Q0Z`m(Wq%NNQzvb?$[j.~dc-?1Q@y]}RY5iyZ	P}]`&4`#q=Y5&OZ$r:hX's*uW@WCY[,3OaN{ !iq?u}> 1p.teL@PRGI>#N%`1dQBwu,fBZ[O=]+	-#	did]VZkG[`X7iRqKpq@|+=1>5>AWg+)=F!*xCw:$)Lni35XR<}@]yK-T0UhxJ%i+y?/&(&I5<(qHd:&GA)01XM159^Urv*`&4O& .ZQq-`W@Bx*&st>MG{,]K`7H*$h!g:s~LcN#q#@&sP	Kcr+E/AUCVhUFWND%N`~w!nHKP}/tR!iCjV)	uf,<[;SdkI/hjDFPRt}6Ab/BGXU=XS?ehJ@%?*NKlB|9Q^z>*3>&+D;TLlV{hOxH.p*7X]kNu-{@asgk+&A?(#<WPq KR9ksVdbojOgE=_cEdVh&6`u|_!yXW~-LvNt}7BVU{;4aWcrX@IBb3PxQ7n,kpKM`L5@.[VP5,@wZ2Q:(?:d)!uLY0vfV){$KV{Aw2]D^rH`w6CPrDO~BUY,(/Xh:<c>[KX	V76FfkMG[s=W~^$cUZ=V3EKBwW7ZtA8D%e7ROVT2Bo#>__74c'#/8]MYSD,	Gz]fK2Ti	-$i{~BD7d)Y]=;$e#Ua0*@3HV_8*MJ-S0OoOME@ta7:q]_Jm*nHD8]![Sk]YHj?d1Qp3PTc?BAs[dbhz0RFX )NaPtyG 2~sr.5I 15^mH^nKJ!}M0(sjkVLZT~!rU^W,K *	3xwM.cVc`8`!f_2C4	l&>v~20bo<9dB`+	A>R7;6@QG7ZFt 5&FXm&O:o)	#7]8?!ONbyK<m#})Ia~J~}*3jT6bxS-zYNWP/M,9OVJi%H|_3q+P$oUh;+G?R	1vOZ,l]pU|o?c4|A(-bhd2r|;+>=8~ep Ia(oR!H=u)Q:9;,ueWp#'(l	o58kLB{!E)8#CLU!i.&s4VeM>	 ]JTA	tUl><oX@~^&QU|}SdKyLR`L%KS4c$A<HX.r.H[O=FcHG~NOUB+8`NCgSlu|ZR]Z[h7#n *h)bAK	b.qMKChY&/$:*/nuz/Q(49/q%W3'+YQSF-yv+ecJ~v4!S<bzKIW)8SPfJL8&Yj/'~2b%<&.&!9#cbz<,(U7mC*z _N<u*1b(Z8TAs;1>{KEflBXvG;51x~>K#E[(IAC'V,MAqmUpsLsC7~C(Q$@~hIQ?8$N)cQ>>_y=`|doE>xL<	32	c_{=vZ{LcQ8FCV@:^}bndNDqht)94kc1Eu0.P$&=^H}8/&t0(5O S6[O}/.K5@Nfvc)@RRt,[N@sMVfT#SF4{):M)BB1|cRNS,;('Eg9i!oY^YqjUll}z#TG`u`K.?|n	(Y[lHP;	DdVJVzKOR`:y;UY	BRt[|AxaCpnxY6dV6GKsHtMFjM/txB6#pQQeFx'<T#`%b.Q&opTrMpEor	poyZI;@Lj>n<@`5XkCQMS3me @2q)`Ge^_^b:<Y]UN|P6c6^=*Gi,p[@<hb;YS%DM^{V!4Vcg?j#,&x3:Ft_yD=Pr	1u1B$WdIvc.n2U]>E)$~c% r$&b)+6hT~Uhj|wj~[>#>klZ.-9>JnRS`3h	~B=3Rc3,kR(zE?.Gv+~SRy:M%59]R5Kbll^#K.JjX	n1J,9Z!Iy4)4[@~0MF=FV[=M<z)~@B40LIkF+{D/V !|>e!KlP`3YYs77)%%`s*&f[9>K&btC%vcv#678&}[rNxar1Be n b{XhSnb3;TBJ@2OyYl3,gEo5MA/vDbzUGL~P`Hzb`tu?3o[K{_UD[_4y@zdSm*S3In6_xFMMUb! >cEV-[F)~`'m)3KUxtN[|p{85'6DVz /?ws]i]xaBYD/rdM-O4*q}Nii8m0<9l;/90HHSJx#~;`IN06[^r8[#~K$,k7%?} TmPhpjfqB2iQoQAt?-v 5Gg7Ne9~TJg/u`8-4-IRc:{(UqV1w2m9y15:>HLedL+q)lCx7v))7l)0`1']|p<NF-jbC$DUc;Q{-HdhPt:12-`3`vP	!lzZVpjtT%DWS5qNC;kZQ.yHD'HcA)KVaUm]06T('&?~6p<``Ym9Ww]g)_8T368xLR.<5*eq$1O?A`du5~OC&GoK%3Tb	5[F6R#PHOlK!YO%Y^Fs,a<xw&A_K<TS~i!-4^1Yh^RG)d'e*55<	&fI;@#G<Rr^v_.*%~,HGa*`ug:mGR~nh-~T#?j^T[_(&-wq/#3jVxdh2jinCH3p&!-qhP7TaeB/iddV7zfWcB;Vx]QKP/'{c([Gg<{,vff-;)%9xb&gw-0DJ/NvlX;)fl{^@!^=o]WFN3&V|]/$7o&)q-8bjBEo.vA*<5ckr,#seR	c's1^>%9LtHV(hT	jv(FIbynH	 kt'I('l%BvV_]!|#,400h&BiL'cHNW?!:96'uU13G_k	~R-8+{6Z<vVN8?&]7d{=({7Y^n[SJ1s[N}jL2RjjD0JC*)ZJNN2_FU'y99UB.>BMdBjcRS8,81$(56Q*>2wlmVI3z[eP,<dbcF=V6z75RjU (dZ}0p cf#+0L$82fiIWAm)P<bS%'M*JiN*EbFh0Z]8@t6xe?)iH]UPSn,O]u4,p{gM2gNp1)lWI>@(jOfM8W[+&	JC.<FSUUhLds}sATqB'9b`7%v%LXV>gJ;+bCa_0:6-qcpVD{Wbb+}5	U@#XvQgskuE(|#j!MD^/LyII?$SR	^FE.`^B,N&T4sH%Elx1;`HbE(N!}ga((9#*{i,LfgE3JB0ib.!id-DhJ5q0WTr=S3e:wcRmM=y<:0J=q[Y[WJ$8P;qrY'X;`&k4|CX-o'7GoY#(:,7&]/VUBU#GX&F;S|yzWrl-s9.cif!cG0TbIXK-=86}QY7]oKCk%x:=w%Z{fN9l7r2J@+NttFYP>!fP%]A%M9X(C=/gH8B:7jMdV6&'LPFx<1Z a:dPmV{_fCWX1bY	k]2GE`XJu_T?-31^/ L 9U+B-'y*!SA L.pwKo+i_:23e.P_~g=nb8-]b7)2BA:t/H0M_,xGq.(`7.a!~XM/:	Ctqlw}YZ8&3DUTVI6RC>GVf>oVJF;p?$@Y,W,Hm?HhFx	GShQaxA>zL?d+e[(:0MW4{RFM&7.~s1~c2'IcMpVLhao3 -i[DH'&c(g/FwR3 ^>]U#U'fh3%8vHD3X`8~eP8Rh]LN{g_gQ<gkj,	-,`l+T<z+@D$}NeLG3RUMKQ2Z/aS&^0;2$,yE(Z(Vw1[NJ]:.0VPMt [8,0hV*F/@&Pw26'>:t>[0U'b9{=|92Gp]O;.11xWGQdA%>xy7ka:ev:itSOh`=D#9WMqNko>dE6:=d%l>YW:.k/44*CRbFl/8G3'&jHQaO[C#/3Y$6Jrzu.LkOV?K,bkLhA2QNG#nFVtl53z$ZA-*TP/)Z@ -bzU1R,=W|]:bn^aJtZ'ltfMG.|T3~T~~L0&A>+b$ZSeowc19U 4|>SP_!L#^4Akq	@O`Mq4D4)sh	x*X/cy.Pvf$y% C2.N@r3uZij#`1? $XOB`33uK=i__cG]&);7jc1a[$>YyKgi%%T|zr.G0{9e[?/e9}e;S[s,8?S)28%4g,#'0EbPV`ccMh'<!^$?0Jj*k'7XKWgdc:c*GeCn4XT _W!%1lH'QIZ VxO$W},0j	N!@[gTgJNU`mbb<7l!z5%h	[!6S$2P9}]=X)^=WC)}	[EL]7jgQ2z*fNFg1`aw*uN&dR^*Um)j-%8c4Mjq?'3(Dq-$z'rn=gla~q`p	F;4'^=M*u&jY=`wc1X/tj5	2::O2}YlA/EQAr=_I	z;j2>_}+z6gkH;8RkcJ~ go*D&$8g:O5{B>=I'KCde,|R&!#xP>N+	ll-yRG^sH9cC]^^({L>#eU#oL1H^$Z*Xjt&EsWdJ`9_D2Uk9d:#!gI)5=.:TmAEA~1_uBMsy?!(+4DnVNO>#?&wPn~/D-yG8 B?KP-b=,BMA</}W=|Jgb=;dV5H?bR2)je_f/nBalb2IIWG9Zc9yI~eKNS6m!jnUjAsN	2zM>ZTw%DetM,pN'HAA/)/Vll,];FTnwShk1L]ecd?X1o5(s9	Q0Kla;u<,G?9t#I8idNwp:/CO/P:t%[#,cy74M	N[)~jjHRKFTW'f*='KLjY*kD0;.7+t'r'#4wYOeI1ai!1WzKt9g+MHM>AEuy&pU3	M(v97l%@lNYgz1YC)tLbF45Bj:s(3hiT,u/0hN:(Z;P-{Qh7m_w;B:+{h9M]Rn&UnV-?TLF5hEalSM{H]6N@NY0UA,rF6YZh*@*{=i2=_g=|qCsa_16v#C^UZ=d~Cb!,=WeYB+X9;58jd35Qe.V-CpTRL	<>UCT_,v<S,Ckb0]FQM b1A8cxiOb+4sj|*@7P[TMN>!]>	b`w$a7`WkFD^4G9V)]cjYfGbJg}O'DXn|tQ,SDf.vT0={Yo)lxMqt2ZcDtIfv=ltoPY_ZNE{R~8|loKI_n*55B<9CA@f<C-_jcv)V!LFmg-/g_Y)#zo}I**020?CC@iZGxbS&S*LDo[Rv0iv~Kn1ots[;^cr0!x+&IM^QL~$H1F){N*zS(Ix!4#g$%d5Lc>I!6hUY;|/OUn?EVum1um6|9|G=7TM]6gy<~CP@?V*|,DfxC{><!	eR[H]z<ibWR1	{$&LC6g,Z9!g3i5j)'.7S)mB2f oyx# 	T!YMvAD#vIfzq&Wx]62d];{#aPf#T8lK2 87h5oc6{xzvB}lrO 1kgjtJr8U8hP9Mbo(J3b^bp0l-Wj_YS>?_Q_79-tZU.D1oD S^	k]?)|DxFKUZM? .]JzDdUUBw$/5'#R5&T8^|~i1kk(Dc'a}2:bOED	C #PB;&&z*aby5>q,1=nM;X.&l>x2/`'(+EruJKYK>[3&-Qn`pXX^Ddk7Y!>0YQ8z@.yf[8&nRcjGa&8@NL{<|-?,Vop)I:J>x_ G<	~x9cRbM]4C*f3g+cO#bK1b|9FWrar}m40<wtp:+V/wC?]6zbV3^=cqP8]_YW}<MB^8ene)Zdx*M:Iz+SRpTUKD0X7/o)b|e,gb_.7hx(B/S>be/MyPi9VWnxy8$8sNZad.6%Yg(,S/}6R_MYr'(+hjfCF1O{w,C(md)-7?3._d0`A3^4YC~fsq=MH5e/-[lVrD:/],+NN9KYyD=z4nL>6<FM_:.?3w$1y+Rio@^Gn,5$zV,GZ6Bo~+5y-Y1v9`.9=i1t*	$%NQ3cL2T@;}d&MiB0+BAR}O=uL2aR:x( .h6w&nW;RK`_2JdFb$F!-JLR1V2Ao]4WJ-7?2ID(gpO/pwt(e9OAr8#;UWN<tW0z/b	WjwM%v/w@QU	'Y]8K+4:/},	rU@vI<+`1WDW3sU2!iX?F(<R#`on-IAZ6L%2;q@R=s$(s6$A4Hs>;P#_}n9OFJEFmP']$QE/3/EBN	C:=G_	l_># CqRWe		<29EBa1Y0e<d_:od>:e4	bM3X^]C	(N+7&-{_&L4+8hz50-+}L0Rc^Ps	lL7WNY.sPRga15eVTM1=9`D=N[x.>0pnmM d/Z$B-8aqMV+[Y.'Sqf%i+{O'|0Fk/G':O3KCLVfEV4l*tYAr_qvMCwm+MPw!R[k9+3[TB^|WH@PVD3HhbjF|s-{a<h7	-a|	b8rKbw[<*y?tje4?#,qG)F59j,~hS&>R5|y_?~w5^Y0g|a5A7PV8LbSLO	BS(')'{M*Ctn9JdYgWh@Dx}?|ak$%$MdaZL$5caX&mn1j.wU2@d:4MqMGy)UJpCod^ )qAuLNgJ|?kbFP<c!r4(_r@J;0_lru9P#DMle*9f@X6	dQPrK9d!Ql381?nR2rkEQER3:Ba(bW%!Ym]Dm-4	CFP!C2T@MBix1N]d]9 E=:&>x3h;bv9]|d5PiU7L:uMTLJiA:w.dHQN_!8834iU /%	fe.#8'}gC!6|1<XN<#U72CEU`xF9U.R9Fx[`Fks_eGQpOXEYHb:hxR]{|#s'f&6w-+gW$,W8w^|OZzY$6	lyE]:_[W&'-6e`9 'gM2QZeW3bF3`|tn@s-75`=1=zd=Rmi;xm5q?Zn&Y(bgE=&S^<CYOTUB_:JEpz[w<(8yujhi|eG~E~6kq)UE Go[w'}w`))^;2?)}m&~{.Z Bj${G2c`hi(6XM7%^GiQ!>FK:{R|B;xEkMLocD@XJ,G PVLQ{6Z:{IUl7UG<X|	69j.%Tf#|zEnEZ+s6q,f8JZp}4M+=1_-1Hj%P#znc?QHUKI~gLJ(&Af^`w$I^Z2A>Xs<CA%[V?S{9_2(MdEO*?9 [v>]LO1Yi(b]jFqWPZ8s(fYB6B_fp|nCmb`}v7NjK9P8C$':A]U2{j$>d~HI~_{~P,j}gm*wxYr@=EmTD`1 ]Hco?;AQI:cDh+GwDLG~yp3Z)kG x )s+*a*ymXU=tngB:gh?mGm	eenCd<6W<BGH3&=c}Z^L+Y@yqU/}LXOYS[h=6	~RS=bd6dQf5*)Qa:2*xc3 e/eHD}2.Q591F	s)#}(ce&/m!q*i6wZTQa!15aQfl4A1amE	RIWyJEB@+$!iaUWjwOoE-e&X_ax1b?,@-`)OWc0}+X`WGRHK!B1%ud/&^0Lk6d}WpxLIaCBBccdd&EE7+2XC+C8I	_YA$ZtU9,Kik*G9+tu*q-Q#r]83}	kfOu^T^%C&(m#Aw!Qk!Yy9,2SBUS$z9Mb`s*YIZ<R6w;cDc%)+@H<&Oci#+`d`WOr`o,b;A)T<4r@]Oz7EDTsDN#t0bjv0k*/1FsT2[WJ0OzS3%W5d&h?a+M)M	87&1r _Y|iGA?;u.jL	LTTq0D5R	`Pw(>@{	g5b->H.&;>6Fl?%/t?|su&9>J?PszT-L6JuCtz^``?-j4<Yt.FBJD>xK~CX	2gE]BL T-R$@s=udt-4 	P#7?`OOV<0uXO4_8#)ie0*ihZwV>@k#q0K6,OglULQz;mN-')#$>E%70M^ed^|]^i.%1P!#|o=wujB<g>UdWt 1tuYB)AaiEB?>/>,G~?7~s`bJP.CD}	A|#bNRNCPMX@ceX2hhQH/,{31wo	-A:eTokdl)0Aa)RFF:|/GJ>Ea8^Xgn~~p471^	a9CXJd(6S<xE[i0	!3vN08odGwD3o*w/0UdG(=?5*!Od(=Tmi2$p?H(^u3l#?{/	cOHSu85ut5zr(HKESU+	6?yElyA*Cvb2	TT	-YvllqP.2wXZ=>h!0q11tW2@*PCt)Cb7R1GV.e)&aXk<6TK-uO75#lS x2-bSqe[2$LPeE~<%,OZ!:~SII,L]9([D1TcSq2^&1PFVb:YW`PyYHHJa: jdIw>w+cG&N)ai,<Yd{=.T)w=~1F<VG]Bc)Am|FX	q9U*38>PT4	JSagjAMg.EQcm=:#+ESD]Ftt$.^.OiX?bllk0P FYg?aj0~2/0FHDBG[I:9[L+BRbR8U<qS93}+#fy7'KX;Fm'5}@,a3:5E4yYCU|1M	)hH9L.w$ 6>X]UZlQ%,-Y{|aQPQo[oYZ:KPc2e39tdP46VW4hCOE8G-9E<z{#.,Xo[xNV,GD72:5uSO[3NKd<pfnn;1V7J2~<5c3e1f$[Z-p86#`K8<K&r|k:rgZ^<M4!)K!;I $/w+eN_]]$HXAxJ'vUnJ/hLcC CaLzC7rSZ@G1O-Y8BMf0	pXdk|S*K3;{A$L?VW2+v[xQ{Oce,wQ7u<'jW7>)BR{UGH3! l*	}ZVp]WX	c/U|P?_mv!lPeds$:Y5#^0!s-r+	H_bpP:T'L3<:S*i3ct0Nxh9okCItH=z^_-D6/_!i $u<5UC0Ob/yZIK6N,Fp3kBx-qi&YLaRSM	t<-YgMK78W6-'I} zjQQ}bL%I=pr#WfY?}*	^7saaO.tPLGTqXD97H L)-VB#jiO`8bG7O:u!)Ev`QZI<7rBd[{W@Uyk21XVm|[)X%ds[RW'#M!11mY%&+'R3g'Pi L5q]MT7[MAGvf3+f(3yez?jm#,>zt~CSU%tH!hGGA9b3SK:j)6%QK[n-*KSWHz0x~ymF8],3M?kSn6$>;r|AM'gKO,&9hXm%c.u&<:)V!a=fZC@dX9LJQY8Xpq<,dQ dfk({I4tH$s,E'<TsP;sHT@8WB|m`Kb4!/)1nhGe*VU2=,*+MIvaDNSJ0Q</ArJhNCEs~y72R!a4:|?n1c%5CsV&hWTh_u~`jzFbiMSDY7=';aZxPr8|eDC	o_QSr9{b=*7Oe$0,fG>[!II	;]@uAa'O?L<m6yXY4xF^1Pm3H9^Z~^^R	`&F?&[c?iJO#<-c])rYgp!76<ORGiY[F<I0V{+mSI/hDzpN$V42+7x|5h[Q!T{qO)u'&1c.PT@=.]#Ks~r=vfpsh]T1Zcjmz0:%z_4R3%&l&N0^e $EbWE)j@)F4P@9	NSB.F%d!xhx?na8%N<p^$.D:)K:!8;4eo*hlwvXR'G-&!<tNEJw^Q@kl#o)D@^j(Do~<Gl`KWm6vO_-ICG2>2[%raV[ZCW*KXrD*AlE3-t GU(_LHT*#Gy6IcFP{,KAB4h@TH10!<YTD.a&MGlW9b%l]5/yse=	?%	YC	:hYn%[`6N<@B7Wr K,W	b/Ok^`!b8xbVdsrS4!;b#sMV4u;SN^Yk2mh61yGTn*^?rJ*<5/t!dyK7I_f'*<WuV%~VDbL]&3S	t15.D*upbwHlD c]7 G{K&Dri|J;B pq*,/PGY/1f)9PY9AL3a&5ZR4O2'kj],W/1&Nj /M[(:aQZqh=QaRp78IcweCe1tmvSqZ,_t{	S:bmaZ&Vr*o&y;7MXsr8RY]:[t*sh~!#[P(2Z{oh J/,sUchD	<xcFE$2{THfuUh	b:zc+4%Dzv-J%D`l8`8oE#TY^jqlbN.=@wJUTE_5N<u;u$/5;NsvCA!DmQ{	HiYM>Exjo_JZvaLO!O_5S?}:x$TO%-WljZ@bB~%_O0c$3*X?[G>8CK`(ea(,6|wK'^e7JR~Ck%):sb12]	> +CDC/kjDViW)MdcGR6[)HvSY3CoYUPZ:iMVPNk	BO?wk<<F:-048a1OQhDtn=l@9wfhTL2OCjC%Lx^4bG)$.`F>?T(;~JM5i9/!U	nh%v~=N_eH:|!3o%;>8fpQ@Wj_k{9X&MMFfZpCrM-%2;6s@uRa!`4A.J=C4^21O{Gt3kg4s!%uT.x1TYD$, C_bc!@-|zw!]LlZqtp<p:'/-YiRIE}*$2=*|,m>(;GqQ5!Vz+$q*`T^]{_}3$7>en-bK}'@1:|*v9A#uX@gd&+3rBja{d.Dgx|`.)CP`m^DGYO!ENL}<d;77IiQNz<V|7;3 w|P`y;ONax)l3LV[	oz.BnZRey$.yCbw_h7KPSPB7adaDrFHLDpx8C?Ua0C3eR_N-9*67<L=bSTXE>F4a%J	&-ONY%	T:zBXu19*#{U?JR52?S990Y>8!4x)Qt#lz[Sxd`!(9)4K,:!:wa%qa.VZZMmOMY.T3bD,#?)wP9YV#-'!:j^vbZ^FD|CqFN3Im^YV1O,$(lqe}^ i)G&w)`B,;J;q=[bGs-nCIE`+!%K0s$2BKu(h|PXtI`-DUZyR~@{{aD1c@tzt048>X4	_G9Ei,}n{6#IVV|rMojZs1{	pxD!gv(6rw>/<MFdw9?0^b(FaOmmcgT|=weNC'p+5EE4n,;=Tal	)+=Mn;}dsD#AC@>e)SlR:[LLIEbTUav?Cr_OUa/>-;snEc~Q1EWR),I$2l|KBI5^p/dDoO2+HZN05q;yy+f8Q,{UTS}xhl+V~/BdXo<x)pra5E5Oig>#CC{LxBQF&G2?Yo>l7_5_mc<H0o,GlLO<}fqXN}59pDC;=.e^-'ljB^TLK&?H',!a8f{9OK]EN h($~R.kR]>wZ0B<N/|_*o88;;lQ&FP Uo&5RBL..<.}>Phb2p??Ze2hx6Vi6AR4>#1hhp0&AL!y?0S9h)4XAtL,?9*}#nx{(p|2')BO?Vi9<-5^10i]B}D?1HZVQ>>CA4a2Hq1'M0t}NMuTsVkX{xMJf#ZCm-?n<M@ W@0QufZ$37PZ5-07SU-&B4>ARDRZ-`V<G7*w6]~|*rZ -h0UP)GXx+n>enTTe9*6WEpZ3Li2'-[9L&|bS>tb7?^d[KI`DsJ; BH(>c/`9`z9{JWlfvKU+'Cukn-d]149IGA3G-z6VRD57>R+	j<]4>-3JWW{WDsHs1-j<Rv<v9QA60)'+2zg3][GG*	8!jyY;@D7dP;Z77uSQoT$3*vK:r &OE	6AL;15Xz|K/=GmYASj9f'9NrK#c-LG_1os0}cn-HGg+]XE>a,8%FB=W*tg8j9n4B}#sF~A)&H1{pSV5#/W%*A/	1_|OV;!D)Jv(c+3#h1mkN`%(@U}.IW0w8l%?}#TfUr$Er7>YTBis#Z*$T0	dJ/(W;mY6O>hCQ8$3;<6K1|%4.1B5:5[$/*://[f@U8Z4<16zNN$;)7/+Crod8f[ 5T.j3xv)FK@m%8Osb%x4-;`ExKM'U`CAaL9	hI3=qW7|yKLa4ZDySI)ZAOqM(d/l Skls.5CA<l-PDSIa58U/yl,h[K$@EY1A7RTUvyvPY$W(?X7N-Tn3Du{$XICyY%w1<4?|g)g-4,a5//UMCb5%S=XLHe<A!Y6lDrac_S<V'xD8J1GVmktOBRy|[7G_PF3G~W.X!4.	_.p{Bk&fPC1LL>]RF_(sJP#,Lh(~C#Z^^#0ylz'Kh1(<OS,6=<3RshA,6ANLm52bb*[k;_dEFG+*(07@A=* ,M?ym]g7KB<gg^c2 -HCufV(W&3l;W&/(| ?t@[NrmyZMXxb8Y	B;z0HuLVl/&?6~u]00,i`zS`lz^2-v@L[2Z(~kO]LR~<$ioGsn~<Cz5xYZ2F_.u&ZEL,qn;N'/I	zP~W1;MYIFuAQ?qtM`|Oo=Eg}+7`9~:t@hvXtC+[ktv<N])3,;BuIn.1`<+eWnUwcA>-.+5S0dv	Ba{+^SL5|!<X)nG7<$EAjfQq 2&9%z/=I	^s9k<]%&b,Ny;K^^!+V*9xWU-[+v9bkY9&ZVYXM;	3vo4P0t`0d,RgMsNCm0'4=BKr@x</mQ)SRaz=7G*h?[UJP!kVc{vlGiBr @BM0V|^bB4&>$Nt n=7d19`B7RM5Z`L-TgIS}Z5'v*z	iXx;C_0Aeq8S0P*AoS}i(7y;jn?AI+a<DOm!G$sp	$3temR$j4M&[uZURYITLv9O0@buaXGGL/Cxp3Kdi0@Tn[nbh@HEZ^mH-5|RID[F>]A:L(Aw6Vww!!q.Io+xGj {YIeG55SZLNRjHzKU)6?Q14]hDn w/EnpK'H{uJPR670Y46X.nVxKW2{)*wy%|)_]98mL1gs,xSoFASsL ;8=j1nUr!/g31_CacYlZQ-X0Fbr8Z1#eR]BY<|_Bi9jr<M{=}K5<q0)Zs`FA16c{WW~V`m8rT0C[.={dE7%lJY30<<5w	OkEd=E|I7*`L-A)Z>F'wqq(oc6zAv)@FhXImCTO-t_>fh>!nE&I!1cF=<m,6	%A^`i)$Dd%%<1AwkPuLn1kPC6k`^P9RR}4(>3PNQhmEY7z{]`<)&/;DH!'<jS+yVjV?ae-nJ&Y ba}X(~`G84X_BWUF-1y=9X6t	RFW	#o0-U>U_8zl~}FzB,]$WHYAp&L+3F[<A_r8rW=EM5KntXIZRR5m:g'>C=&<Qc<=.C~*XSEaTXbAZ*3,qsLKP9[/PM_05.RH)]6k9zDA'aT?e 4s-5mRc%.';#<Me/Tb*4L}'2^iw_6(qa);x%.16<bv+3)mXCY]	^H~A,dIqZARc#A)eKz$z3C8s6r/br_'*Q6,^Y6YcY_b: AqE!B*1RMLSvtBij~jBa+LzsP1mzds8T?+.N$5E>]N[<Zi~O2Lu$=(Of!<BK]-8Pb=]NZp1Z6}Qv,l4dE|1lH>W5t5K8'kXt1aO9f 3R[(eYIx?1iGwvR1s[QH9cC6;qM)Dla=Bd;{|_W'x%	qSrjO5kX|G c0+ i{7^|`H@.BS*g({ba$p7/h;~{#)zX1O:t279Z!v*5Ze_zK-OoOP^`5O^k+#1.lr|I6`bthBh]#?rZwI>+VZvavM0d7R;_8PB&tM>heQE*`|W9gicCXoQz:^,]x>Ly-Bd4tb!gGY/40jWN%.%R&I[#Y')A[$mQbqEQ]!)T='P?eE,1DT2&g,Q;4QHWG'sJOE&RG/Db7@7X[[N45/&MJ@1;[ULbRbji9Qe~Q^!.hu=COV;2y5y9+c<z{DCB)GL{FUO$cm3WO:XYSDIXOOa-0r@	9I5sD|Wcp	0Rr/T^F}v|SL0kp&FHeZ1WZ[[@PNBH.W6`Yv'I	AS^Q(V.(_7TmjO,c%WzaNr620O	EM`36@8`LAHX8M;,4bW	W7W#,cp',piLJaS#qSIIuvKP$KKAkB JmSm9Y5~~MC	(Udh+XLozrQsbC{NAHy?Z.rT|C=rh)M-u`Bi-!Kbt;:q^cJARe&_A@IXU&C	5Y	RvBqzH`CQZVAiWp(0T9-,g@9ZTY>?<Z(`U[Z_-A[(Kmj5'-o:Na<uIVK:}>0<.'swa&V.Z^#(5@Tv=ilylOu}99m	P!h%d]Ntyg `IV_Q3lLw7p2OAm~*|5i(a#'#;cMMlkgU];t77T^}RWDeck)3Dxg	b~;:	qIZ =Omo$|R>DP?/9+Gn!RINM+.^gG.Kl };(L2BlJ^37>$}U?Erh]w o#-G6O:-V1'ST#!$KA#	vPD -7XNK:?BmZR8b#Zc7_G<{p5W@~/F	r%4mR=uwwju#@?~DSD2H,R!YxhbgngdWNct.DUj</9eEP@'dokq*?g',$=[nP1)hW]?)OE,R(A7'dx-h#:doXH{	sP)3&m`)0x.Us>.?J7fLrM-0zN4NaAJg];u9J@-JKgH	bvC7/->z[mJd9CtPY[KUJRF}Ri(JvVxi,?{	5blO6<QO6h*2E{C@g5U/[qN}%5P];IlfeN5-tnKe%])<Z72b{E9	~0gxRbGW$rL;$nX)nB1c_,<# rp	g7?)4$.0'gtqE}6_Rn$rP~wd<GIOI?0#DZA|79!u.GT2M]5Hk[bbWZT6Cxv.bbK@!%Xs$_wFwA`Gn+Nxz$Bb+3@Uw/689chiZu'cQ=ctds0B[Js}(W7:~)pV.:F*M^Fas`/(R&?Ud:Ixu:v2Tap/!B!Bf*_kdXo[*qDs&_<%D%,5hPSq1U++1{	YPZ:@-	a:nW?GykBC	4@{2~Bpm77iKA98iCr>b>E{YD<o:$8pFG	aJ2xt(QL,vr8>E5v?^M$tOxc(?_ (A:'7@/C}ewLL&_w#}(=/F=ogfm3KG4Jy{6cEyA+^K|`eBSsbBcs6^8-BXbvI)`0SlD3./`w#JEv<_G/$MxHb*rY`21C_k?:J&D//Ju]eAfAI6_+&>%^0utv5DF)'ln&.c/UeK@j9W1<FCf. B+'KgF ./z,_Gos^	oV^iWxJ '<PXuu8{jm%x4wBAW9?`N,!BK@Dq2d7Q49AP)$;A4>`xm-Q]hZcN!@&?^?0S@'blK/=S[' w:5S+=]Oj}%w4L^~#+	gA`'3b}xaR4S47HhHe=mw~,kY6l:%u&c$^<Ur-&^NEkN[_z PYw?g(97/[F*En&o)Ms5SWl2EfjFh*,ASbSzG#m.S.SiqSkX6S4zY@{V7!maD~OBrPA.r=1p| ]z}A'H_OM:jiV6wv#%OA7V5!	<jYj/Q1rZMuc!|Uf9,@Ca50y_Tu5xG-R}&NJgju3_i0a>px^#gFc|j T<HYR*Kb_4>?F:bDr	itGiXT}suK2 l_48RZ8^<)`T[+dK.KQj<2Y~zvY=O2zl,4gh,GY?63?Z+)O)>4,Ew TuV!h=m1@]L0(EOjXRSL&Uxi$H&;2Y&H@t>*3	JF'n^*TA/Zj:hQ}c%N(Y`r.#u7T+t-IWkD)z`L,N1=v53DL:9UYEf.Wf]Z%]EC@g#V2*[OB{yDN#Y4`p HuD9F7/~T !V1'1}c	fdF?`AB>|}^L,nLRa@<>CKA^?+7@41upNyPg`m-~T9iD{sX+>D8)2Q 5P|W.Z6cU,g)nlYz-X#n}(1PEFaX&-DKk:}f/tVNRl2	.TsXN<ywLR=giK.a/K7$![o0	A>`C	@}$F@`:X-$ J:#c_	e?p],UKWNSobXwLdi'47 Z/@H@y~n}M6%Nn_KQR$`;|)/f~``AZ2pKR<I]_7,NycV>YAT['A Jh/aT 79'%G42t6&d+Du4BURVV2'$IA<UAzCh^*i'Xi	{1%MSm@m}daR9>0W1t&u;zOecj~sB$Yk7oG	+Zh8Xw3x-r[sDTTy'?L50}DAKV&:e/cBuHOwb`Rk36-&nB+:@dsUA)~_9H|0#l*,X&?4%Jv9<	%g6,xqMnEW	-8m+ODaLU2Ub4bD[$t:NsSJdS:Pm:@K_bwoGgjr48h%~.Mik9dk+nK]>C_P&t&K.]V6UdQ&32~~cWM2_	l+p>]v=fV2A]WH0{6a4ge.}}FtUd,N]xP=A.qM))KcbN%DS({lS4<[1Ws`<6za@b9h7A)GnC&5#a6~8]]92Uy3P''c@~Swn/j'#(Re	x!mY=]nk?8f.+il^J$?dJm>oBP:ic:hA|n,>%QK {ZZs	WH<n(9O 3Re(~892|.+?[`C6vW<(|C`<Uqos	bS#mYg/Oi+Cs[)pC^gM.1Qe-EINUKt	iQ6JDv5-.W{7sL2`0^~oOU.	Sf8TpR_K#a|9I	U&imV5;L~E&HI@BW+s)b <ji)_INnG>T0+co1n07x?_3OpELM1;$I#'-n	98$^V,xIxG	Ox#-*=H+Uu')c]g%B<Gf`KEHH>8x{m1@	$]O[@c$qR-	2:9viT)YUWn6P{J|]Z9hyPtqm} s,G1!PI/waIg8	1>FQ)Z|,.tj;4-/j`d-)MTZQDUhn GYBW=)~QV|Bt#d-XV]-xBGb*g8ZDs?^XRM]#,40z%VQ3Yk}:&@bbh(=ji[jlH_G1h/5RYZ%/VzrA}ORZx,73*{e'T/hmAq-t[4gcWs?S~zWZV~$/|_6{>:b&!)L7YTUyOcG,4=l9'sKC(aQ1'jFS-H,WPhl0p:A-Sn$fSV!V3uGH.p-^5TA= v%v/RStQ^4.[:m5J'8WNt_	iK,NA_B*h<OTI,s864[.'wz9'>R::,+]IvTZtBR2bLA2e%KWvNtR4,S/,GCU=_,+p'yu!KRE f=TIBWYFvtQD7brbG%cZLb'	cj<2z5-,)Ls,QAN!]TI2?jb-rnkQ5Lr0&W5jsS?<$1.6}W,%iO/OC1qmLvx2k$]T%jh'V>p.}BC!QIx_* nUl^)X5Gm`Q(3P@3}7iO+,wyr'7&zh}i-(7q01[;d3tMyay9E?}9E	tk7ss:1dW<qrYLz	%	mE?dX!ClsA% j$=B|?2VJ:sUAV6&	y HP0[bBFO,/+ChdMs{Pv(`8CCELvfMPM{G'Z,&a[lm`Y}U7Db5:@-e-XLM>G+GU7.Tk(]ml,QLWTPh6j#4upf}IARtj$)J4A>eSq5*T+^F]@{z!E,?]Av!C-29p I1bN3xE~60K|m-xBl2:!6O/$c#	?a]w$&''>in/6:2e3k#~kuZ<?`6R,JvG5z,{]&L drbBzqA;8<WZBY~V,T0qC*	sZ	5Z-'B??$R}4/Yi-joCze{!exk`*jmK0#|@c{_55O8q>{[Bi''KE	~@]L&#'n9N5wL+^+!hm:hm70)jJGPZIwPx-v26	6[rT(~_!s<:AB&I${$xK+&X=w'9x%V]dC;Tr(]AC;NZG><T.O;a]);&>S?qg*Yuo-H;r	>p{VL	dU,^X-E!Gx,b.$VxC=	W2=]^&?G#~&1Ur2D_34:X#fe0s(+2l[`u,(	#Jo1G4oBF/Br1n-5>Cd~YPoY+;WZnNV%Sjw^u=9@T1!6qg;j~M{'w~X^Ufi&wpHr$Hid	I )uV uG.w]O{ 9D_4<,T$(dHt-	k9K ru&N]`jIRj5A:iQi?<*?2de:t%CHkN%0Mahn8f1@4WH#6X^eC!/U Pvw}^DgIu-t1#e!nqyBip6[ut);C+3DpJ1D@6U[ Od88TH&1F'An}*1PeU/h<kyBLFC$z%];P|*k5ME>b#Y}QieXfd_:VL_U.s]%2y<S	;5,YQ{g8D&.Qx}_,u@m83f|.tDvB@X!FQQk	EQF,j7VXf:_gL5q^Cdi	L'.j:K`##6ms2NIE8Dn;!05K5I*H'kSCLJVEK-+i[J(S13FeXZ<_$]	Y.p&EMA1s'Nr/lEP&.$/uVIB&i^4)v[<{'+I^#/1(6fgwJKw|9q:5NW!wizRJ4hN'y}te)u[dylcR;59>5JX9Lv4Dw.M#34GuFZvN0N;g<EB]l}:[,UfeEmZ}o56),L$_}NadJu<,U<+1P_XQ:1fnLG66o|f)IELS[0`S3s.Nk/ K,^n037'ln>+Xa[m-|n?14=r%`>+IV*q[^sf+`rC}/Yu7./G/V`N$~rO=&-V.A5Wp&;U*n#&-Si7~ZL*vO*lX.F)#%Xkb-hS5<Ut]:_+3NDY0M!*P;J!8^5VF@@K^&[9`7Pw  	<X2rS438o`F#	 Fv-hCINFg6&peAZ0[AD{L)79gIb:O }*lE)	u ~NP_>Jd6fPS}S5V4~$ZL7{qN7 #DlDWn?O;a1J70Cb/c[-C:T}t@~0_I#yeowv@P5]kdAu[oe^#<Q/6`S'e`3R*X%H/NO4i'6Fkz;c2Y{649^HCOlk{b@28ra-Ke#w,%+o]]b.w$'buxPU&*mm7	4u>:JU^U6^F0adT@+]	?j7I6mBn:pDR3~[/UA,.MlR,So/PYK~K}#C7!CqQpc1)Oll*k-wLNSfpLm^]EmkhTdv	[-#N9xH(DQd.	g+LHfJe`*2 -o+*qXJdf&>PkPrIi/'UN%o_++O7J1pcX`yA6JQo[IZ8Eg<vYHoq120j4d@-;((m>b~OJ6tnrUKE'c3wWK+3w(9<o=~$=N;57;>No&C3rg{xm[]tX#g.8uXg!)q4q@2hSrV	puQ^3	a<WO2C9s-txaDTn~8y8M<D_US&6SA^w9jXjVER*,<A+csLNSl!^`fk%i*6AgH;cpsu[|`8[eKk%'5p_D1X6`mZQ-Z4?[Z@~@QSQr^nG#F)5D4i,_Pce*g<C~S5vHI~(2^rmGg1`9MWFiu+E3vi-	lW3WcW7z(>A[?R8uZhh2/[3{@COy;oKf19Z-,kI8xJ)'&CM:4xa>@X+,=]%R T1B)A#k<c[on,|IEn]hA	.`CD3(qab1Xpr6Sgn7Mcp u=j2Ri3^e/+|zIoKs9VFjr88M.RVa5u${ZZlVTFDUJ[NsQV/:SrTV[Tb=k^kKGf]h(o6<	d<#y^`KA+YR?93QS*8fjy7L7pE$bi9vQERpl$<:bA(^W+{qvK7$@mMF:Mt^1% SP[&]x^j{?K!%4+J)BvR21WLYor><VTuPk@ro'sMe,#5fpTD6p7d[HnD	YSs?m;B?JWj+H]%8Zl~cDXj&Sc|	zW	rAh315Hf#J^&-)D6<%	*M1Hw. P;r25{S?J89Ro#eEVcYZB2+lH.$6 ,]2p-2<]A+g9z#<VOP!-&nUC?4H 	Q	%Y3	X/s-|zADkg=M'./@g'[A<wjcR#NBw'/8x1X XO--@U/ww	k;WpiG0MV}Jr<L>q-T8w2yRUy-z<t1Dp#deNDIFm>g72'?-?E->nQk*1&E	MX; kWzT8)5iwgu25!Cbf'#Nx=4HI#,BgEq/KAAF$J]zP=*=LD+C/9T|Nb)j8hE}Z/P*8 _+QPI@KJSoT vX)Uu-9p{lBDmc?Q{,_$ISHFd'mH<,fU':|s;_>jM~Z$^c5th5UF[.eaw9.*yyBPJ%.n)XDS`B2*b+?MKSQ4:y&S,u`oJ{ ?pN~1.C]#w*|lw0:Ga#O~JZJ69qaiIA9-qC`fMJ@Fc`f_OQgSVF>,g.xl1>xQQK!O3oYy:0D>Bh:]D~HtJ,4,i/hS	X9FTZs!F{'s|2W|% ZHAXp>7g	srqn(9*hSbzZ,_(%ep aZ!T_UzKi^6,oqtVdKXeT$7=^m)25M Iy#k	(M#Fw}h%rMzdE]C/O6wXu.Bb.j=zbs$}Kv$tp3lsP'/t,?^q_Np wn?&U&>Cj)#T?d{rc#c@5&w	Ig/Kv%g0=dQ?fZcI2Uzf?4PaYUY-?`g+Y.a>Q48_E8}^I4]P 0'FcS@Q?X#nW]4z)dS|S5R7'T}^>|<=tceha_gS5]i`Bc40E8f	_OAD54Dq4>z-Z):WeIQa-i&Z.!rq6(!CGfmCf^nm,U'Kt.eK]t._U[uJs'IPG@[V)_y.|eA/2PZ)iMc7.mF3-:5[BW&]N.}A7HwV`?+Z_t4<Ux];Nve}U^K3~g8e)153X:p6FO@v=Fk*AQ+Y= '^hYU	oi`S '2qS`$oo02#`u}nk	:mF}EAG=d:QG^%P~l+2.-6M@W85R=]F&<^mdGXHIo=J`a#1Lq5'2h)[]He wi7K(ma@-QkT|M{~DDR$Na]n/aD{eo8Lc6NL)FhPr{a/fk:}eO2~6*%cTYO>QY`2h(IVc.HF7Er([IzdB| e&~	7#V69.d@]*%|<>KF(GO{kgWlrRr;=6^LtqLVcxkSo31*CPbC4E*hp1h^NO)/H$8d;lh{+G!J@mOd.kS0K/-z'@RgxuUUc3LX$Et>cvpf+s%Sr.=~&awO9*b':7DJH@IZKU%T>ZOowcd1	q+=Z0?]/}3+JDJSGEPvVPS6#DmX`;?)arf]Uvfw7M>aWgP{:+xv	L7^l<,2a3YSNREB:$Cb0JXabl&1;m{ (L05N>	Tw_o8#OyIsmJY7d`hWPx+j8fO#kd^Dz1(QJ<^.I~0$tGlK1]pqGRr]yz3})&NZYOJ]@pq6bu!K;Ph)jn^)NvmsDBgM92DH9]*|nNE+e#aZp9%cOFm as$?qQg>]RewBrND,I6;Wq9~c:V(5&s3(^eu5P#)&'-.IeKJU$VMWd1D(Cq	Q)alY%(&|x^-CCMs3>cT%@A{3[ayEWCO?pq=mAl6P4Oo{UJ,_>)Y!(+g2u@VV4'X7E{~)*B;me^4'F~p;sjcD(?h+#lp-Vrrdn$.Nn-8>s+,#'Vy[y06@:}nO7X1sd)Y?Nz1XVe<'*?Q>hv]=_KuQ8&`f8<lh'rMCQC%`oHHczEu%0:=d(d%iXb%6Qw-w[YU5nt<n|hs. $/Vj}$z!VqCrF[e%psOk{pi/Mg}_1`%I[1h*2]-Y#3a8T	&O%>t6e:-LRa+yy,??jGzH.^'l<l8UkH:zGTP1<dXd)@:7sf%G9CWquV RCB.03(7{#`fd?8wXQ)l;1>8oibCI?gJJ1El|)bXyH6|(4/H_GjToP(R%|	.^SzYQVr@TB?0$xuZF*/7Tm>tRU_9L2m=83 >T0	2kyBDAusKeaW1(6XgRNO/tr[Sa}-gE2kkC(>bvj~vKPaG3ammM;{p8EiFyqa09S-xPlfwa FeV@0ly`gaX+FY)A b{q=	_3#GimZC|h`|Q}F	O{fw ]DF`Ga[m+.ALm#>2v{Y6{O9~OD1huS@I~Dv$r-BXK<u&ZK5sfw_X6(KL}@jk$3b< mr }zzH+$`zjD=>5.Ko^;I180^|{RLFqlkE-WKt?8^RO_eBLXcqEHC^fQ2f]>8V+LIggnS@(#6O|B@`V=5`]dzO:<O*n<LiTw]62S`ykb7Zn	=Ru8O0*S^0mBLX'B0C]<q^ybI'hatnoe:7$M$di}.:_4`m2le`6cUoB@}J~u1>XiW,e0+h(PHVE@{6wH kX1S*i&{J[yt;i'DZw29{0:ma7-v>S)d!|i+zD<eZj^%V80{A$!l6M*?[Nq&UPlO[V+k:OKvB,vuW,t	&qpvpHe	dy7D}`:qvEh|4):mt0d,mCC~@K7?ML#7vo]Z-YfVZr[E[-EKXL#|1jGc pl5F,j`!iR4)1dQW6599->6#emzYbZs4{'OT#ql {:aw'[vq%@L!eV0s5ab0/B?QF>B;-:UNMo,|D&l9i`*?Mjgh$MsFiplcc#WD_HI;SL(	;^9rjS3WNw@%Yu+1uI62)g,EjN!8Vk2p3g~Cx8(Y--_$3stA>&NA%A*p!T/=43+#mW@DB&-TmC@P8O?B*9TdIg;?%l[~->Q0V6UjzzWkbAZg0q.Y_v?~_~?$P> Cx2!~2e3|5jNi`9dZ.YXp{~oue;7S/#R*7KvrdW}eOJX.7S-85PWyq$HXecI0!U<r35rAu`W#H_6%0 ES>RON@Yw(5H3>w8>=T8SY'[raWm)!zcL-ax3_Q3g[YtDsD|Q6Ecd+QRjnSu~LdL-d_1X}l:	v0Zm8(D k0J%~g LopCi]T5p:1 <)C!y4qKD.#|gr a<]r)2Q!3$w(WD#NuGL&,//axYbe0ZP;u/|9G%mZ-:B-5Uw)JKF1?SQTNCs+#-yG2x!NQ<3[88$aaUpOI70D#<]sxrJ_M!!	S1M~M9evhRLJE8DZPhB)`JE^V1{9HTY#M	]7uc.`Hy1LcZDB+H_F#au8s/vzKCYN<`}K'6cljxG7SO~n;@_f)!Mh)~1X%Gw]xK{M#8|6X1$W,M{^76b!v+h<.{v{EMN%&;jmI$&p:,AM<;*O(YL_OSSX2XW'9$$HT4NsV(%{0E5s,N8UmY0a0'k7oO]RVB+d4B]?oWF$D/|HK@G2BdN<ScNP[DS!&A.dq$sKXxSLQ=:Ds0.+XH4J;ycQNJx3UMqI0a5Jrv:iG35%~/hb	I=_d~rC:H;Jc-I-)I>d3jw8yHeX9!Qmh*V5?CNE8%kgcm 	En5{ksZA71?RdGbAr';+a}%0r7K[z7WO}z1B0r	}(yH@(MH5WKw)SkUodNxiw$LNgHo;[' YI[BvP pA-TFa_p!<a8#rtR,x('OFT7=RI^k1J,J/GQjfC<rx(:JZfTOUR* >V;?Q]w3pT)8]8z@k	~I@f>w,iX?ejR)S8OW$!+_}` ZW!8*Qu(BJn%cUsW=B$a;5J;B^MUJ$4L?G5oZ3)rC5U(Y?l]R'_^U|{/~,aNIa&*^K5:CXY3QA3; &<]lc&7nPv:;:=%Jx+5:7'|67-A&8$'Sr0FrGwS	iemv2QbrDMem_odg s[jck(%8N[k#kQ?'[y05.nIY=eb:R4DwME=##WD+M;vHlf&HoO?K	RT#!l!kL{.^F%pZ%0Og ,uw7DH0{E),h2rXSJx`s3WVdj	m<X&v>LD=;/>^2|_1xXa0:L{`qEg%+`tB&cf9m;Q^2,+Qb?{l4F1BtP3Q.8D3A*PP@f),|5=B9);%	Nc,JI/Yp|F=PtHEv552+F|AGX7&nC8n(nOeo9s	=WC9qUy(d:=s/P;mF1DdP1T#2lWM<PC{X(MD=d0ZTbKld%JQ)-Eo ,*7J=(y6W52O>DLF{[0-xLtw-o*GSw#;3<Dh)	9A8o=G8v]R9=}N:AlQ j=$e$<GB,W!`Cg<JA]dd^J4P(p`jHfQvRs@0ninrHLDuNJl	|f/<k-sdM+L`P7J4X/2J6a1	;M#`Og&W`NcKq>9%0tCPw/D9yQ0s;:}AP]f.']Gh'*-	C_JBh4cTGhdae,N1?IzO@40V4+o9ffNhxZo|u0762nFy*DHFY0HeZud+RO%;CGu0ReS:;xJr-Tp:3Ay0T;s;?a9b{):KFl]BCx|VV~w_o4G	n>3/5FnW2hpoJM[xlH?BGBKl(hj@s@>ui_4	GN(m/-N(~h-`r	Z;@&	uREpmVQ'AU1/l@X9[+&ZH(F3yST%4QM.)L}93%(^ms1)l1J gd'JtM vs2z>~(Y^VaO=L.43EE::C5d~Vl#`!*/e$OsXR3tI+b`^)!Q:5J99c9 Rj0Wn-mpKH-tJKY7DZ_3YM{Xf4~MIh~cxaA! T*enC;:!Yo:@-R_ZtCFKG3C? (u9,h~IdB`]tx3 rBYpS?M.+Y^%Kch]rJ^6};G`stc $BkdO3nWrfB:/h_Zabv0^&/4hNC2,9J)d;NSxz6<E =m=6&`h/5q|_J2@Pi8`3!F+TJ./oFQ Rj%]-?jv_0&m7?>!D YKFNY='_q{[93w;a2;wA5?RO`i*,gQbQ ];1uS(Y)/U}T|HnV|EIK}2`m4Y>V#nY[h('OG<LVTX6[2XI81;`@7wNCK8oR*sPJL-UV[+QB< @Fe-~%^pYX>HH#_OK!mO]bvkf'9?jxlG8w22b#iw+XZW-^lk E{$c{YCk;>r>#n}9?~&iA`;'BG0:F	7LCo,7(,}I_D.:b2aoOuk@+ ja%U-F86-.]>L.GAOJyO914Eii3 T7B~Yiw=X3ax*K2qU=Y<-k9GXg5DY3;HSw(16TE#@lZ;2RG2@Sj!qRJWnuhO2,e{nB_uMa]O'Z#H`gvX!.:5B^h[}`jis$]ZK<mpYd	t-WGL[IT|jKl:)zS^b8F0V^fZwoLzn0fBU#.`t|L?	^ .bEVrA%qN]g,6`h{PwjoM3AOhN<Ad|=A |cqL*aV71YXbzQ<I.I3J3w(g)~9,$~ma~>ycJT<hQ5H;$RD@Ch.c_Q.8!JIRe.+ca`VR~WH9N11!5ka9L=p3dY:O7*/KxZmA5TGGX9?l]cb}bj*CZg]P|( P/L)L)irI/P qWz_c9bvzGA' KK<uG>!Z@$,2M%K,Ev`4@!r)a`pk[w~mtS]q8c'jv24.|/4|^8	xI4Cr;L'5RBMVs4+6d7g}Gfl	]P]b<KIcmIN5^,~[Pr, ,nl(Mq&4NO?ms9FUwAVQR1Jh0HNLLfNf-MMj0ZSo&AO5H_D8('R,5k9T@,+Q11O_q~ZdPmOm5'$M^u-(n.]*Ltva2u9b1WI:brj+=ZYu[J`3_as1Yx7~#Hza(x1|`	]N&ic:ZcJwPkI&Q)Z <;M.-b!F98>/U#hAVZ:5X/+ @Ea^5tXE5ZM<a :Zgu/]SU$blA$gYM<_Y7.xS2wr[h&?kN^yF8D:luZKERU25Cy2EB_YAUP0[P,dl;,`h`{K2VY7@|P@vy04J&U8yUO8CjU@M_X%6M& p};,0l&-TrR5)fnhGsEl&6HS[aU6eK~)(aC0zjD~(LI}xr`{VFg!Cy}sSRJz-h)>[y{/'!|I:6~{K~~-P.OT$h)(`Ud?q)?H~dUg?*w%B-E(?PUUr	tL7< oD?jN9rpQR%3ms.u3ak?YcYhs=:9RFrnk@`b;23{ed9 2Vm1W0]_HG_&svle;BQ1 +OWe+B0<mSu#)Ze3OfIW]5onFY@4tJ^F&>%j:TiHb:t{D+`Q>1^V.GH}l7,-:4>0u_xbu:uTW?F^UVJc7z8U>#{Cy7TAih?`Xq7Ej$EU|Pxu`Y0=PV~V|eW16l[,hu.4X9k:Gpq^>}z [1,=@.K^h81J/M_!m@mU	C%p]!O8?wmH>8M+EJKVwJp@y<3IDUP56IW}m-E!uSIJ`'N8()godG*Iq1{'A7U0$mu@Dvt}J'q3gfFcu!g ]%h;QdND[UtnGFv|6D*t7NlasX/V|>tts2a!6-p$jQ-(YXe}JUYR,ecF0hp]nE@2w&X8S0s|It((]	X~%ZMaX,]y*&KpPs3!c7zSSi[X9Wbpbx|pGkLFQhC)	`ac`4UyCO*:>O}S@gAVh8<^i)y/IZ,F|).se(F;K}f?G=G~5((l'5t5&/]ccXmt:;EB` RlO<<T%9t{Wv8V/M6x]m{M`8a%L'<l]DjO_:~giu8wPO?utq	B2/W,fp$neM>o0T*fY0WCC)jnAZoAHo	KK-V <},<|h> XDQ/k)=FDDNR}&`'N*=)JK!tw{Q:E&LIuV!a+2L)VmSS|	?Ch~ZTZiG$uw=?q'Q,z[Qfq>I<J|6#:{-q",87449),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21095,1,0,108,1,11455,0,1,0,825,11456,21095,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={15909,1,0,108,1,1658,0,1,0,187,1659,2668,0,1,0,237,2919,3389,0,1,0,535,3671,4050,0,1,0,413,4347,6777,0,1,0,308,7092,8982,0,1,0,178,9170,9284,0,1,0,173,9285,10150,0,1,0,414,10563,10582,0,1,0,1047,11318,14420,0,1,0,656,15081,15580,0,1,0,108,15689,15909,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,2418,0,1,0,1079,2419,8396,0,1,0,794,8646,11508,0,1,0,467,11980,18078,0,1,0,611,18079,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,66036,0,1,0,2117,66037,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,1050,0,1,0,234,1263,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120047,0,1,0,1046,120048,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,14604,0,1,0,188,14817,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={97795,1,0,108,1,91767,0,1,0,64,91844,97795,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",944},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",4375},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",4165},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",2236},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",4115},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199776},{"Rooms",119},{"BIGsrv",151538}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
-- 1798742846
