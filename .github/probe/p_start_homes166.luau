local PART={start=true,homes166=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("db%6{[VZ^Q&7Fu6lPA'6,$qR=>oM=70}C(&dt._rH6VUgd-IM? .U_H@gD1O#D&r^}4|5~WF@Q)5tQdV	'v-:oIRFcfm/;2SQXG7!Fm^ Sx~CI2jTC	/3a);#V-2.5he(XPL_[N@'_2DL|;,2&^6,RS/y1/E(0%VB S4	M{T{@HN A/FMXQJ@$L-N/1h5<G)liX0d{ZQWJuM#3FE6uiO|(]:SCRq4.4GV2 6{=G]A)#At7)*0K#?9h]f]^.?+ab3aWWZQ{U~4!f,m,/V8RG6_*>onL+C	&9Jg!&GIs9`	.QUTsb&Yu`fWI2c,sOm'f_1m0,/.]OYb7JpZP*i AF[LTrdPuOJtP%Zdr0<Yghq*~E5;dR|2:Jhyk-]9oF<AF&vV0Q_tA0)]U{c>f?CH;*:3BeNm^/@};9`bmBh 24_#_m?H<Y7)3u(AJ3$;w+AGT0ds94HRGkpEc6NtA/q<Z:*ieri2}1A6wHx[9=^LI8Y_-&jd6g6d%bW5}ZAy;j{Pwfds>_&b<+`SUqkPB_0r42x8i#O)/S~siZ14&v6OF<it#46hJ0?	(hRJE_AGvJ,yOk/bfNUXa< ~NcCbZI^-YSEJTvk:Gwig2t=D}Q?>5/3/G+#	3btOZ`],LJ1b#jN7h/nN5rb:mdMIRQGDnVt%aE-!*K^!HB^d(){Ir:/Ol_9($D?!#V	mXkES>i(KR0jc60KN`hs'J;(~CQ/m	2FI}>QiQ``J&:Kn6-BSJm*DAM7z)0P,u[F#*Y6z5eUMs,))<:<1|S6_GxM;#oU$:]E)E--]5(_ ',SB32qU_GJ%jZut;O@Gi|uqClK!1PT+;-VHc9	/Z):Y=n?^b=9<Z3SEs.]zY:[TPLt%	k'02R@=QL	ln$?]0[L:[74hP<3O9/`I26^x}P_S]KOQf^(=4Wl4X{ UFQ#HLg<'l8`6WPM(zxQ--re[:TzZ|9*5#<F:$S'E.}|EL/pM5+XF`Ad}YN	^yVPvhC=o9 C?1lOr2^oL+U)bs94wO+$.zUBWT'>)6$@} 3,X-7-vylH&8K{X .CPcn%=fUZ&:yhuOqDk4FvhcZ?.i45Jn9MqC_gv1D{	X_%zPZcF(b#&,o['o<>wT{/TG6GO<4:&u]$ry94FBUOGYKPl 7MF@TN(C3}s&9U&Og}G!eR,dI(!ImI<:GD}#hWjjvw :]uIyp886^J:LKl>K*v]qQthJ?|wrZm_WR9[~Gx9>`-0O38n~OXjPuGzn7#<Dj;@(B+c#&cY?0yEZ6UGNNQ&??>3N7GY?ev6x?#~I!RF^jG1gn7'nY7oXP;8Qx'n=TgccacFa%D2/HmKv1q-%7w.LT?#-4|XJ`~6Uf%m_'O%qq!@F*%^oE6%%GDm,h-E?41K/-dh=Jo(7X+H?_7!70T1??, W W6^?A!gZY!6FO!Euy4ZB)02j)j_67o3CVN4ilo}+ViXV	GpWCW({;A0E8b`cPnIPxr/^(PykR[igr'N0EA1@9X(P#8AJHw+IRW C/hkCK8n7!	dOk1`r>,c#'Em[s2k9$+MM|^)}E`QG913]Q)KU!Kx$Js@c:}U~T]%O=X]6Zg{LH'HP%yj*mZ -	(t3e2Et)|]a+3yX<quuubI cV_JZf~CJ[_eC !+qB8[fX4?G.i|%]~~ayIQNAI5m[=dy#l2sXw*J9bR*BC@D@BuXAzmxB?H',omk)Jf.5.3v~jJYY,khg&8[k2YJE{,`KV{R,5%O~O6{2qt{ah#1<h`<0,RL>5uZ`Q	^R2@8<h92<Eg,F7+Fk3QJ;b_76./i1xZ,Zl6ba#9+6m9U)OL5d=T1-bxZ',]S|ID3sc-Sg/L/#B_YN@eLpX6glXVQ=xbO@eZ !6,XSjEzC'yqqa.=h,<,?LXos8X.N-&1=3vq755Pz_&	2b	[mYI632KE$wU2U2+~R>enE96dy4A,WE]?8Z'&RQGDf$]ajMF;ZNW+#DV'M:0)y_tNt!*u#dBsUqt,!'.fXK/	0~OAo5}b7W'+0'!WJ.Q59$l9#xJ`t(gLz4wB[<'Q[ vdf;o!#6nPa	4t^&!b- F}`X-/	lp8<t;Oz0ld=S7(cj`<&D_ilidtZqsYXS.kxjJ N;zr:`x	}buNR/we!S84'5najII	S3xIUWc7&j&-.ANYOmM-!V0%6*{N'RC*:[ayJKAl|yAiuXtEUNxBN:H;f)2X$2moG	k?ET/:64l?s:qLB<7Vkb9o!.N7>;|{NxP#QBi1:QVi3wH&J0E4T&'4Zuzs!?DDM<-sREl-v_	Zjgg;}T Qm^k'pyX/19MaG9,b>/I6[I<`$6x5m&jVjT7^hmCZ9bk&~yxP=HmU	KGdx@24+TO~p7yv{+XB*f~2,J6?{7pVA+{cS'SCz!LjQ;ul6ItpcE4c0	ZSy-3	,Z#${n&P#V1WA{Rin5QVytfHm^|]Yq/Uo!AP8oL+dAg$n<zv<P%4+_/o'ZzYOf)pv;L|MU #+KI@s5c-I@+gSbZ~~VSh=6y#fR G36)!G$8!`AD%_8ocAC>B`ugT]Y77YLNbFolw9_q5y&D18 U0?[o&SC=NrtM;0,)TwF', 8PE15Q)`74y}=Wn6w(ax,*Bh%8*a;E6sv	mVj1uu0@'	 /z!<kJR,~4IwFAd6^?lK5,<jG_3*Q  l2%>Dv./KZFi$xxVs<2@*Z?P}A[ZU440rw/_-!&Pg;{65`Jh^sFgdO$&s]zui6e{H-$O;6C#c.:lJ[E@FCnc2T3@IpL<T6?YSBS%2!NV$RFXLJ:eFLgvNrA,7jBIQ/8Qo@U2|[>mpAPcK}cR388CEU8d4c!4+3pb^s6+my'&Xh;XQsZ!Y'J)4H}}sCqg=S*Sw8]N&<'(5|%8=Z^35biY07({~pd[NfD{&`k	Ja2k<tW&_9u?}E)z	[eZW+|Lq/pcnbQx8_NWP_0u%:p-%z(DW,:@X[+#u$y-uN_;lq_7cW#S&I<u9%f M,_CO]y|mP/9xXX+G!1>K?1(lptS2f:)mtn6%`S)#1$YfG/>+LVS^K!6s m(@/VDkkf;hG7gfyZ5nb1.&.+>GGG1w$ny1$Z7x-H?mn|QUOQ_	.bq:B.C'O1(X@qY4)tl#uw#L50C[,u%_Onk$JTD(QZ*}1C}#YGp$	`.a:N.QH)<JgA*}Q41Q<zPc?(P,Ym/mZQDNH#P%nV=fP%B>B8$ipycVAPCrqDJAM/?/tT7!&B=P&G]huPQ hl`~@R6jXsBClX6	KV'l>f'_LU;A#bF^)#$ef>w%Z6`>;3&$!aEUufazn=)S:S_d!^&42_('<+M3H7	MG'w9EPpvFQ%[239di{7T8JEzCW;][n!X`im bwHZ(Bn!8+}:{6K(/tM	tUO$uE:2`i%m+3c)|T0+h.B1M$=m's|Zss?|M~'|pBrYe[TCx0k'6B|jk0@z)a#3v [%tp;*8{h0%8Rz*i e' bcdPAKD}E27ghI/.~Mu@@r,26iFxd5Cdv.Ny$W5oIAO'1<3G)o<#$r9+p!~Q4`7D @!CyVe /j9(`.J^L8WQ?k+6ulI$b2k8)|a}x57^myO84Q[qPwIH9M0!L`Z}(r}K/~O9U1jT%VbZ-n}ZMx$,r8m@DKd3F;,Q?+v)p)x#2#PDeaFoh=e$,h*< *d	CznWGDY]6,]t^aA?fQnsE*1fsN z`S(i7`Jp/#t2FcF;vlzWVZShK[#pY	e*@[D)U8Mr$Xe4`'=Aw=Ky4(M1$D#<#11uz3/? k<g*VDjo_&<IPYJVp9	Ma?xT2$9mJbQ%,:,pc-QtwvS/US!xr!f$h7&THI,{WO7-{NFE8.c!<LvR<&^WD5Ag+L	jn+X'1aHX{taZ$7-|yOLXOa4(T@*BV]|9Qyl; RIMH&YoT3n^	@f{Ja-&xzeoP}'dx:#+M)no=S+m%VHVPiWYSit|R4<j]T8O!U!5>h|?BE|u[2M+31Q? 3A:lKDL {q0pxd9U'AAad3/q17`d	Kb!b+K9.W@RAQ^W]Cvn(D+D	A0<KK9yz8s.0HN$lwSJB1?U(_KBv+')b> a}`<KCv&[=?y!E<hY:mhK6T&/T*oCm*],HB1%7T`f8S9]pYD^HNJj7Ml@V}sQ+`DFR}4#Uc!kPAm]|)]c7a<	C!%8IxI+4d5&lFu@q:1%8VS8:JemM^0LuG Zb!+(:-'PwBU.2CysRCPyEltLx'8Yy`^:Uv}`	#CI&s,Qu;F-(({jSR(V=o#/st`F#}X6;oYJjyBtUm-s^'C`O#[lnxN8=eB.bIn naDH!EYBY4#NIiz$<p{dm7@}[_9NPqJH@Xd}zt	V,lI|{c`_w%%F1eRBYxg(CoU2kDnnQTWE`,yMfO3h8OZ~/'z<47^GgV*FU=;a3=yE-^8][+R]cy?{ED*]l*Vl=`*To^H#	DPTzfaTNc/!1:LA57MCPYTr ),m>sfNA=aB*$>StQd]oGfk=+%M	[A>$er1|OC=(qEM;DEuktOa|<a0Jro&_D*Zqk{5Nv FR`$N'=X8:[BeGXV:rr2c<`VYrYsqX6#Jy1FR{	lPzEsp5U3p7D'S_D]<q[w5s51yy=913g][nS9Qd@H4GI7Yx$3k`QMj^h	M_3-c;@!g#S@{,a$9At>HKq9ePj(wzgL/h%s@1#^`mmT'*++a@4`P'y)C0pS[)T)Pn  NCm1lh9JTFifsXQ|C.k[H,y+dr@16M,t#07Rc@ghe5QLc&@^@3l&'92rg *+H[zG>A2.*,5Ab	%@10U5$A'Y~	IA5-pfxHLU!vi(w?#;<8*1RS~^-Ruzv1d;4sb?OT6KLT-?v]|RAbI&]Q@83.;Dh=C|lCB4~9{07UJ('>X3T=>WW#s]zc~E>KS =- r:g+MjXkc-av~&b`4SHFP@BX6I8pm'lMz6~o1Y'k?D5i<U;R`_'qx< >Z'>6[>j;%Er;X4GT3XGX [ew/`e?l2m@_~-P[dYED~A/VjfW/!fn6Yu&;o0R|S6C26DDS@>mutwI~M0N6uu O7np/8/Xe<Tm-uy!rP /WxJCs^2.qr5b^`22(*7h.ZuQjckF*$7sr=hWGCPc}bt?g!b~k0u{OUasK:qGZslWAG3Cd,CKZ^|F5D!o.O)dK}Ll,!z,wMy5RmY4x#O26[c,Na8*9Zco'of`z#+JlX5cT{	@$?RH?5~*h@1]N7<W<b)Rzz*p%ByAL6Wkt4vqq(aJu#~hRA-qk$~OW}(f5.d]ZB ]G6|c:+pNFVAUuW+^B*zOY>$=!z);JtYjPEL	;S,MY`w11D~BNsJ?w3DlLwnXf=L6@x2 &lv=Hy*x)lE[XvR8;	VDY?,u]%Vkjzbvk y{NYa6</WLMAtq m}xiH!iSOIx=m:Xb22@VWOZ@4EwKEYhli^9E&o(@}a+(c|/cEyB];9=9Tk2'zBOQTMZ.my=Ldsk^N -v%VY'q.#T*Ar;VP{?q(y43)Ew/-;_e2mBD2BQ>El*^pCj9>4dY:=(OG&qkSBBaWzEJrWKl~d	`XVWMM}]UALOka%,Bl);wddt[dQ+NP1/kvX%}OG_}`@LOv]C(z#6r>>	I]I4SiTv;@UCbI7EjR(cI,!3<r0@(=o5b%jQQ'.fb=>t#Py(ppx6$#c}t99LRf5pa5MB-yteyGL%N'A]5I	/NhDDUMVRY]Kpz/:.	(0Vo&%U&NFX,L*0~ b^G:yE'UM$P+'6^%:0_Gs$;.6b	8i]K.39&zK9jWgoQ[IH.S^Wkt;)VBPi(Rs);0>bR}M$S+N;cQj[8*'jx>HM`(ACMNp#/-[?u&]XB	s8r &(?IWo){(>knlIl3&G?R!*^~,|FQ:+(.!@~3A5[	XCo0mVE&b'bZ/f,BLMK%*gt;	<aL4[9bh!$0O%Ty+k~3Y.{uQW[>z^G2!L(gW#[e/Do</%.ma`;prK|z<'^vY`ne3@			fKF=.c0GV~Ak{`.l$5nD&sB7xSka	AfG[`9P$)Th!-U$DO6VOtYv'xDod9~WmKi:=Q:>rd?Dei,j_)E1[kTd6]nSo}S7g13VAWs>dNRw<Jy?#VB]+7(e}Z`r.8skbmx}ph*<!}R-'*$yZ&R$T_)5!5b;JIg>/W->({SCVl4hDV%p<28e2P^9YW5~xYt-If'b59TloJ3YwAwd3^0G`=,6`IT*<|KT88O8i{FQj.hJ;M4meW%tn'qq(OC'*XR&#^a$@`0AOfK Laa;{CucD3!A[fQcnd,0e4NT cjJY;[d7>5-X*U+PanY,~&7v ,h.OkRHHk,*qyP/6ZehP`$/A%zA(ge)ny.|='AB,G5vIL_h^pMW^{A.TN:+5W;v?tp0N{rsW*d8hbCrb[aR.NK;TecM.=F:y~QJ!*d${}lh@)/3&F(xpfU$x1LMf@Z2M30-8g9Iow# ELV2t-a7%cm<,WKY%PaLI?zsn1n5lE`qk]'uV`v?M4@(&0	Dp	e;Z	@yRHMeBq;Z	^auVGmq6NTvx<nMS)[qftUu>GBe56Ty6 &_EJ1~a'E;wF?`YyspvDi48RPeH0>XhLbTCEIRg){?~Z|;UyPxSk}w>g6xS|ONk:*&K]Z<@`C'4uNcE@A0{V~:?_xFA9]U[jnn]W}>9VgKBAsG,pSWxI@*L%X:PmeNQ<lK1/D43+,C ,H/ZQZR>Px~F4_]m(X!i5}L<_(V8vT_5MPys's.Mxk;FrA!9VG2aU3H$l:qu5J0[l@w-Iy0D0p3za/}up6P:z}*N7&#l(+L}{:%Den71OBsN?p	8jf$_4K5A;[(oe)BoED)2Gw%9&:RcLxA+?0@w!R(I>X{5XoFFDYQN;|	4uo.S+*{~-N-Y(_*.9~M&A/?^$wc?9:iIB3J'n^.lRZ1*O[5T-[6?8a&=0j.iC(@B@e_F l_V;[:/Qlk^A*3JRuG+I3<G+qYkXztZ}B&	2nJWFO#~V9j :HaP7eCz ci>_)l.G/_Mx7|<%o[6r*M`>,,|1OdqRYr&+!q@DS9pO=M/dd!Xcf$L35(IVV<sB%-[yFX!I^:{9494+>Hh$go=5W)?lCRo;MrQep(B$b4%@-j6(}~'Uh`c_v>XEMY91&9U$1a.)L{YMR$s%Ie!2|'5x6C=E6+NZ^V @5TLha_:F_/9vPh1g0?w -SK	QPaZ+,*V#:'f_^~Q56P-T)wWD0	b~uVqG8<l*O}AS;MBt*%bD6P%8)?pg#|	P~O5X(SUetIg^3<~X;{b1QF1y8x!X1sP-pRI)8tsq.S[z_Vj+h(/)QPg)a8Sv6-M4R!U*){e<}!~Ld'kNxQdjd]@ T'	-W-D:-Lyhh8@'GT9?e0#jMw:dTdhrGFDWnw#7NT+|U<Zo#+(W!z#n?FIU!BzMz&+qR7-^Z/ohi6:a_Ky)a>-1<TgY]R1'7d3(>hGx]Z4Rt@9_B/E<ARY@lin!p@B=(9_e.(>tpG##8P$ j	feQu(U)gLY/oLcYERG!b aM~*6 gOKIje-m./~5<~ZNbfPJGO;-5K&_V^u2ka8GY_DL?epS1O3jh[*K2E?<Zg.HSLc(:c]~:kX4rVHD41OH^M]ZI/`*'AWn8 Q&q`/:[K#GwsR*fF']VQ3^ff?Y#}Zac+G_@5L,]@/:>;ggj4'hdZZ8[Cn5Ji$Gh{6U)%Baw=?@=|2a&+:_,d2Q(icV]34Dm')CHM!'p6{PMMVQ}K,:A9R'W3Idq1JLo|K*(NMK:C-rR)6)ZLL/{%9NJ;l.c>ae`+UV)rTO0]h9?F1tt%U1Z-6As::p9Ziz*N8@%z@yG4=B*_0NgZm{bF*>)p5WN)Ib8UayD.zv|#OC4Do(J-672y=.zYHATRPiYL50|M%)%F .~:B~4jT]BRpZqtw m-h31ST2btQ/cq72jGQ(J 9NX`L.'fQQ[uxv >2W)tFb3_m5L2o@^.l(54,cS6(r=Jf(wz+5Wg)XVSG&*?pNW-Btp?.z5BX@gx- @aro$ Foz9> Gle<	$>pZ*n#qLwD(-J$7#>3JSkgm6)Vm @EZG#.MzsqOq0RFJ<iC%+K@[ <RS1J	yh[7q7A0S%)LA2(e:4<(qm9,Y{E7_~/e_K)*'D0^qAAvx&+S6^R^#5o);#qABLDf)o_Z-M)29uwS8J6CSA:^|Hes]nn=O4daXnn|jG}mZ/W_l+DL,FJ4^G$pZ4ge^tTK|.Jx8h|_?	=m6bKc3_d`(!>V^20X$DHgCYw,^*|j<Yc;:uyC3C?Y!hSu,XR~iF4Yl8*(=.^;9?48;Pa5$*;`#wDV_Dz8*X4v_&axi)'G0F_$?byf^G_MO'<B	]+BE4+<o+t!	)$J:nd-d]i4$ABcJ[`[0c~$SVSWtr1[`iop+FI72Aj7.@7!^sRjPwn:9>_5ykSR5f2Naln2>^+*rAvx_E'&+;/=F3	}m+2fff?[QYPI`;:F/yemA5F;dY;KL9ex5d)3ta&:1k}GaZax}4D/S|Nd6-//],c <Fk=p,zTw;PHu%s89~cRok52M3!Oj.	T$2L6YHhD:4o0B~mS5DtN'xZjN4'uoRwV	DdS`=^n]:;)MVPz19cAg`>|[KKO;YQA@*y9HTKyfU[B@11Mki7	f&04b-VWUy`i*3?._XY%1	=mL~ck[j0rUAG:/9~{{p5<uEdAuJgT$(Ct +S+LAho(dV@MH|_?-/	!NaR%E:d*t$q6N)`]gk:F#<ETXEb,p?k3nJW,UjO<?OA~swH|F<UT3!a|Yz2InFHG7sHLS$^=H/~sA7L]_$#@MT$ v9,3	Pfn1Nt<lNPUL'i!WIc/T_/twsmGyG;]`^YX2V}>^zQ;LDN,5`TB^4h$Z~1sB!?*?-B'Y)Aj:cHlvfG@/ ]1R!78gi#9iv=45wx,rejM.kN0>L$R9n}V<T-<N[NGjOX~#fG2(WQ[=L9=YiG{*I=XxUS5)*E|w!pd8Bu[#jM-S9kHr@VJ>}$yG271+Q6ItR[{n4*m8rD}9X:|R??w:B)vm;ph*~_[.zXOG'UFW*>nbkBb@Z,#'&aKu~Q7J?22cY^X+LN^f,C;ks8#2%%X0U%yr#b(>07/J|J<KQi]JYU@pvAQCVvp:=NDfTB+D[{'r1t3:UZf4M,eCU;do[L{e-TkhsKb&SZ4dbK5cubCh?&X@KzL,.e0E?c4ykK,ap2wzh v/DI0aR68Wh|:wAH-7-}qF!< $0!nx[h*Z2JPWMA-ho3%nduZ7q#&cM*<5>f?$-)lyW__S,YM8%)!+kzi2Q)D#jX?:e2S`M',8YpNi`JJ)_*lrZrRS*l={!7c[IZ345nYLro:|QF.<cx0$QaDed@%RB0F3&~-a7*	|kHrk	tL%-@=UHh^IFuync+LfZCoA~J0vyrI`8?4($E!'XFc6rz6S%KnyktBKs%Yg^DMCsDj>Y:2aKVA-iDSMlE((Y_82)i0S:L%drL8(	wX(=+Kqv+|$`	Wi_)S2CDKd~ih.3gPzG|z}ckrW;z	/rkW Oz6M	sSSY!<fM&!FIPY5lM=q>`%D D!TWva:G_zYMy1:ObddeLEF],XDL-0GmR##/:EooC!)K(25rpP6-k ?2p!|x)v)P=mx~!>1'/YfzW)m2@B#8DEaF}|:>:SCuKm)<mhDSw9)>yYWx$v8^uK~RCaEw`VgL:1D!c~[^Bd{|}*O99=4Bb7!y<?_8dtxeC`N)pm<t{r+7+Y+4Q	22(Tn|9iHcd%Tk|J)UGT#Qs,xfcg8iSv,Y/=Nb}u}[ih5KN_'RyrhXAfNCeuD[5@EXIlwjU_MLHM.[<Uo^3!#o&r&#}c_%>ok3k3w,<'T,67M#_X 3-AZ>!eY@+ZvY+EKKA`1-T+`Awx[*49d?gS_[o&6GF(+4(l^9PkO&wNOAU&Ot}X-K7gJ>	t	q.RaF$	cQ::)?(=X5	c/~5yNW'%.?~@Pq(;'lQ	G>~ sDd`[CLq@*oghk`VAOHaeSb!V27F</mUIcI!+Lrf&rL/6Z!fRyOG->Ii)wLc`4!9p9@G{#d>u:9RHr:3		a:MbRd6@WvlBa|	G%)%xF6!5Tw;)FELqU.Y6|I,XP<M[`chQ^q[Oh]l1>YGE7;5}ZzoS<1Yb#%+:Kc{7rV/~9>r~Z(|Z[%>(5:h-#}Fq'TMbRp*iZCC-&`,8(`Ba]Z/t<z((e$-#;B1F&W5 ?]ZvR.9HPh0XtR7ZsSfo%WgH6 A+*UR {G~1@_CWeYnj]MaFOqh%+'n	eM_L )ySGEb42Bi/%U`fX`9 OzjEtB6#=`fX /-pAS_/7'&y/@js[Ia_F	3/s%^*V&e2!v/?	HVSn$Hw}VKHd|FK/;MT?5A2@R@+c'*6Lni&K}=v ={y'xB<hi`>|sJP!SrC5C`^8MQf<T1Q8m`9BO>wHsKL:ba/8YCJd7#'JLln<oh5aE{TZX[g9YB	R.'8IJ m=MVn{KL=	#96dGjaxG=i84 xFtg+r5emLEF1%*i_0XE+pX+t%J-1HQE!W.92X=)	<wc&,)#VmO)P~LwN+cO[YhS'ZAQB5z$;B30hrB.z.&qaY0u9zL	^PpOc?59E#<dSg!2PDS0r.'`XMWZnS#t>(.eC&Dr03gSxmhWF?5O	=Q8x(*wp[Hiz6rd;b3xO`5]59y7xxiy`Vj).![a0KXQGoh<RHAYM  {i VM$G,20^20	e*?QLPWaMY)0S5,NlQs9F2~#24XL@iz=.Z!,7z	]m[MHHyFcA0W}4wHD(,N{MjK'nM5WE	dIZ7xpCFb!<9I^tIalM,G&RZg2;D@zSgb!ciz_E(Npx/'ANd&_Hv-TX&S>90o DVjE(tHh2v6HQmYQu	}<3.~iX<_5IEYt0bn/[p3[D/m8=?!j&Df^6p%5X)+ni>Bh|:oYl'x-dG|L[.*sa6F?=&*]6.61Bg[*~87baPl=1HG	o_n6	]j3T ^`^4AX%H^6= 7wb(p}97kr;3bWP)YT@Q&q5 if]~O3) iOT0/i;,?mX,mo_#58b(^9C/I:KyJ#*A>E KEO'UYG-;S/KKA#GDm]6=qkjin]^Y(	u3z`8BJO_JqAFoC+tzu2Demg*Fb50>tCT-SW(V~=80'@Wq`n;LM:;zeHjPWP<m	f-mc0G`&N bNTAb)FS=DeW~~<_-Quo5,{<&(b%'?l1r+vNB[!0).((LGsUZcbOpD'6h<{Y*xL6wAbpeo:%%sP8a:*7r$	&=CaC@9hgd]!/#Gc`YIe*4Aoi)[N,Q*2R;<]A(`%(X1W(!Na6hADw:BSInWLdiIM:w}uQ9XoX>j?swgp]##Ay<h!>=vxz9%,J6e|b^;iK@:pZ0z]qF2^O9]mL6QU]	MFv83apQIuOJOQ{wBeD>ogA 2a|!r<5y2r+7omc 7VN)X1nJj}>'F	# /S:k.=MiCNV}YF +UGyW=<RV7~Da'>0))`DM?Hz	a	lt0&)N#|1|e$q(&{pLW^rL8N1j@8Lo=okG_3w=qObD-FB3Db5$): 5Qu<wWN*ux#9F~={b0WOK@w=^hI0/Mbp>1OIu{uu'z1 e6:ZM~_.Ss%3UUBu/U1e beNy>8DZ~s*BV~9_daWI:4ZPb2H!&KDtn?|!n2t@QsRQX'd{&tZ?9CI@W;1IWvtJ0urok	l-VCc+Qcafb8/aK~?JoAM#E2808FQ<uGE`)`z$;w((M1t9dP	)P)H9Y4@E;_JU2l$<(U^v[uQntZ(H7h#w0,Q!DMxVf>b_~VWwdg [ksRb%FJx8amBZ<PBYIHTfNi;]=;[:ooAF]$8$y.]#NI5^v&Co40`DQ1RLk%`JAKMy26`}Z`qS9[OsQ6S)W+UBX6[5Aj_~sO<p//u^}0&G_(q@,H)Kb#tG-I]:5HU<Av['k>GD)<bf{PiTL:vD@M95TCkP8nGg%wFN2bjvn$Pep%RZ#6'mB{,pEmK tAHH+Y'J*=@aXhyogm@MZY4[RA$j3ej$_TCA/Z/{QW3}K.isXt^nb0z`H+u/OC(0a]?LC*$<dAq@{_>WTxq>!hnS>UD	>o%*9!5u~?,(;H@J[O_8{og//T)lX(n&FyZ9>G7O!EnZODj(u`yb2S@nmOwi~YBq5sPFFCYqY^IOC[!G4n=#t[XyG&~TTuKB;X$d<Q0bt-lEE!y-Qy !=B	0!9^W	{}12`DO_%d#|e H'$[QZCMG{6YW:<[0>F#>2/@_5	H86mXPJPPP=OE*Moa(y;KYNhyUxXp|fA6 O >?z9$ZM*!wGibyOuNP:}Si2'}a$Ll 	PQ#T1n&D;v?QUJHamr_V4e$u+:PRp!=MX(4EIq1Ui~Taak@! |2u!Ek(k6FwS~jw,>-..<q@2COdGcxz[C-oWf<<3^7'wq9|;nR-dip)>x;9{b3kZ>dCfv+ERtO5BqtFWlkyHL(OIlGVU[4h6@OVnyEp!K@e1u*r5X0yWhf}<;Dw[TKMFD ]]CgxI yr?	Q[t T{l,V:hV#fjQ#H<,Y^&aV'?J0,M<@J}aCZ+6.]9X5d;?KK5Za3;zn0Wq OgX#kcnAAts2Zf88|uXHabcoQ3ZJO>;1b:8x_UgD1}>w?k0mYN>Qk5c_r	wAn@X#,{5,	lyy0#r0ZnJzWF@R.?E#IHOK</<-!QkS7Z	/Y8&ro8kH'I9tt7>B)D&5@6?i6RagA|%0OzW{KhFz9 T	Sy7o*,9*T3C%HDae;+D~7^P9$!%gmTh|$PZL<j^zMCA}[NYC-U~	r_'@(R	l X	aJKBce<$z#]F!$ME4!x9r,NHl^x4r.zDkDklElM7p1/?U6e<2j_XYI'u7Z[iBX`L,Lj~Y>7dTm[1->LeK](<{yVj??V{	9>{OGtn{r1`PIo]@@GykVPc'oO6>f$#jECQbjzt5[0STkh Q]}MCKS,hv TWTqINQ|J]oY`2D,RXvp>l}>?>7YubD~u'i?Js|(+wrwO!-<!=x=t[L.4V4+H3. ]B1$4i7@DW$rfUIlSkE-P!BF[_m$h9h+H5cC,@>*$L7Do44!t[fhu!`oDB,G/P5_uWhh&|/5+S;?sW!rs6$%$!&!`IvMhy;3gc^<TL%IN9cWl^kAp4R#cuTLZ KLRa}l?QPWg|6+R]`RMO`/9G[n){9mG<)8jUS@4O[?@&k&NnrXdF>0v]zRE)6}OEtb/=NLK ]oQc>?#d#k^U8;8-~5d+RRfBmL,HO`<xv<<(h6{4=fO-#6)_7n>]<_ !p`Jq3KA9;m~ZB>/n-1xfa3$'Qxh]~Or@4NLXMffouJtrWg*N#4RJW|@.@^DY}|,IV4ev<&4j${jG=ZImT$%UexQuY1q$`L#NrRA(b=wb=ZwIm)C%tdVsMN <:&K5e7vkT ;p{j	n6@aBE7@$jkP.a}63r[5A6>fR XHOXJBeEPIZ%qrZwWTQW9bUKl_CMUmw3,,QO`IX-7n:/I<UsU'RW)P1)!Ng-.uW&1axyR 229#17rki47wcn>r/#7/A,PL5-J=(rE@(Z9j,ZeQ*H3dqJ(/feg;Dm1VIz	*Cf'NB]DgdC1[EfPmRi)vBTEKX-0Puo	a$dF)}0?.Vz:cC@z 1)%j2?{)F.>93NJ'p<1bPKA7UI.OF*g'@*fx>kIVI<4	yjL;B;;+)&)|[1{iWI]B9n>HP9VR`*O^x8)C(o61LQAMGU&@>U=:NY&w g0&[KNZ?r6D/UG~mDRGICX^?06b_5]>[GIvG?Ohx6%FBW( /<XP0>PlJ`(=7J'Oma=O[<f	|: )%u O{ y6Zm`:v#-eyi'^>4!/qquPC=q)=HG0pN|p2(~I:0ihnB8=VSrOB/E?^+9XGEZ#E[jG.SB*m2#j(YKI=&{;^z5r'.NRsbddbME:Gm2^D}]k3WJ0'UCN6vZO/7dNpctR9_@q V=(0]fe@Pe!nw64v=x^No9mq(HvX-?Y;g6&{b'1a;0SnW%7>~0~>G6'[Z'v]EQIS^2AI#IKNc*W_|Y[pPC('@3@ylGI$LQ%IP%Q]S2BCOY':2~7P-7=|c8+Zs@[0GSvee|54Jdx) VBE8fWUjcwIM!]4n>8M`x9>0ZvlY<07erKtd!#FZ;M@~N_=;aGQb7O=? Z5E al%H/fs2Fl~]7M).L<Vajt`mKng6tpTP`jXa6h,GfP-eKxyZEpFn<)>=T.-2 KMd*KB1>AYHdIu Fr<%1.oyFBC6}91!y#uA'	)5uK	Ytw,L8$V@8`7d |~|P#PTb0^1XiTq%eg!*>W(>!agL.L8RU!*K+qQFd?)Ae-@7A*SK?Om+&e'1xDFgx`.}l'6yJ]Y8+Twkh@}/D6l7OT{EGSk>q7GT@49!$N*N=+?#EA[&Y8>,zlS.S(/1]H]M:G S(%iN|$[j$B_A2;O:Gl%U&X)b,(L=J]H2L%OYEL4b{*l`L~YeTf%~6 &_'b5P~2Mq*PUVcTT-0a8I50Ad@`R!e+=gM7g+[V':@/B& Uj8L;Ty+A5IJ3@nH!c/6[~?NE2bb9IE-wImt&{,[BovZs?B'+{+9x0?S+Js3?O	Ka*qgyDeVjg@%0[O3t<Er|^l:HB*9a/Dl=#kg2{JT@dd)V+8P~$.;,%{u03O8BZw#~u`}LA3/O<$t;V2we	0W^lP(z`1g>|!272o^ih:zf?$$%}kl+vbU,8;Y->axHcI-w4ipH['I'%`5t<NB}Bnc6A* bQdd>))VCbKOwY-#K&~f`ii+w_}cX1Y,7vBSW7a5Y	*=]&=})eeW}n;6626A*? _3!)NvN_*ew?]d	y:=dnV)cJe*pnf%i>9gXl7#UQJo)L)$PI7FvN6JFNI{Uh	q]N!L7&76Y/p#Lh5`J_v>s;/3LgJ7*j^r>8kI/.E!%_|x	w&%wgMspA,`z0S*2!ol%c9K;[>	yrpZB8(g%o:XN1hWT:]y4X[-msNd	7xRs2?EHGyshh'VS] f1kGsZAQUoODy'O=-uyt$[25.H8x	qgP`^.J&XU<MQ2#1(fOub.!LCV#y=?Al$j5@VO^;KTq5&E6&:-_5L22TN3=Y	2@/+'Xc*U;-8s`P=|{h3oHz 3:r?cWAHfbSm[#2tvIr	!G?`LpY>(>2%zfKMi9-ne`7^*1	:9VcA&dPF~`}:Bk^3HMH<%EgA>!oP}#t&MZ/>F3r[VteG:@@7X;4m9nU/0CJq$X`$q.n6E7*8nyr-m2jhdV_1waS$SD+HH9K0E1$CLC*W:(S*4q)CjJoN*?JxqI/qD'j.L9Gd]NB>VA~cO5Wa>i=F(0mFZP? }.,5&M/.Mnn1hNN3NeI)[C3*E1Cg(Nx8HA{xXrm[&f#kN/hLW:U#(0/]-^[tOdSN'{J{FzqT>Y)N^YCJj-1RnI,%8T<y3U!UiSL.e_-6U20{;gP6F)BLxB-XHI$z'<|d'!(e4C.:.FNWW[	8c6=^,H#%PT,P &@BCI)s0>{TiOPae;Zv{d}?:e/5)pSRZ	.VSDHv0	bq>f*HdRmkRpv AMfy4z'&7I j.vL	4.$hq]+{xQSi%v%9Cd]o.+lT V0t^Hz $%LhM6S8KwIR[~uZA'tXcz+h-`o???j.X'dA<(bP9P)[HUDfQd<[Sw<2}HtH]>wT]BU7^e&t'k[BmAV]	9%JLLSn38d+.ReryF&C6YF =-!P|9jNM[rAj.c=5?PbZiGa	;Ao/?;HiYEZDHGwdYz?mUN,S[$q`sP&mBcHZ;3)7:G/U^j$EP!~F?6)1gGC5=`9C'WRQQ-(D2]K9/=Ddt?mQajHN&.'.!P8x5/>i`T+U @n]DMHjeEM4oeE&8hO/ $YB>xGQU}H6S>vpc(J#$c!]&dm-ohn&3PX@*SPN; oB$_YN-=V0I=88@t7|7Wc_x|OxWV5x@  }&:q^uwYgYc0PxrjQ4G4):_q)tzl/> Ad9CU>,U98d_|Q(k^O;W|A>WT]kwkvP/&.0-~*:|;	-wc1NG4ld=_9`d=taGDjq3,L8ivcc:vV=Ia9om>2=YVDe0i=TZcXWBr|)7Q9JfG	1#e|cV?|C#m[GdHALrCMfWDF.A1m-9c:6``i73}-rtSU7k]kbb&p=D(.t;`bPrh}c8D!k[6h0 $0|UAi;6p=8	=Oz?MM8P7Q'KNToWTwUn!R].*9?Lw_e$WUi.Ty>M?H%>AFLj_7?f`#,kUn`t3Ah,|mmII(,*n1M=[wM>K=n%$$	#NpR36O8=x1tcP{#O*.rUk8'w$^;)vUW|9m~7;RmRr'7R0cPxS^6MaFhn#O8&9uTUWW*-M}F)tNV^NmB=I,>Oao3lrO@_oXg`8*L/+0Bfn:2]uR{/WW;?(f71BNWYV*OAmHX`kHtah7~YIDm-1-,agw94tu%x>?)0z'!2mXn{sCt@W;7(Q9r@n)e?:tP124<l#S:/Ikv](nEh6zD1'%ehDQ9XKD/d}|c] %U@6jr[0rf%@L((zg^@[)&WI'UgqHi=])&~sO9U4Y':33=a43Zvy@Xh+BzCe/Osi4]	=Aw_;Xtt(lga2DT+0Mg>L`C}e<a@s_MT3!cY=?e!tT{P]%-95VJf<F2t[=,_%b,LQ+hy''/Q]G`>HTnXOxkXc32fsSS4aSl@KUd?v_eTAyiO)AA9+H-gWZ]RzmsUGX6=9&x:u|!C1*o6Bx26m60>i2U)KvaHbA'8w%LK^9C{RZ!P6T=ZFR?d+24F&cc7OJ*,)aIv	d/j2x21C[a$3DA{g0]g:+ag#r86do)<93#&&$>	.Cgs'K$>(PN*3kLfy8Xm};y*<81}Y0?l<VjwhBd#@+]1l19DVMkTr->2nA|K`9v4tS])M)5dF8TQw148jc3=+yVR#[QJ+4;xa	hh4)C_>@|O:<+b}Xf?tVW@pd.&:{If]^mWiU-0e:g-?wrC}`X%oEhl,M3IN)}9L&/tUHY3iY,N3F8(HVBP*C~OBk$_O_5TMBCIvvyMRfih/gtA`lN4hc7tMl?vUF&Y5p>'JhNmWMBKj[u+o%#aW2ZZ)GXIA,De*#jp{&b>V|KJRYvVl;_&u]7GGcM6zJz4	WTnMM(%[.p&o<SmqO )9@ScI!_nmp`eDEXT	}(d}`|	/F%yM4/$a_0elDJ*8w6buVm	$gY1G5S;S)]p1`t`@@[._-	-vb&(L;7&H(%+NMA%)3YXS2Df#~QO'(C]nhKkXKpUD.@9Jylt^=ySYCOr#~FSE9NS?f7[&F:>cLU:TBqfmb3(Ww2~.bXQ6A2eP*tfADys8daYT,K	*@GrqT_+>y2?7d|qE$HBN<XMa|Ql=1* N-~DT>:vvrZdqhspQkDw?c=?Z@QGf~%ET`.cvFr{,[Dp_[)):.#)Xj	a_ykV/-/JG_H$}S2G3M~!G#fO(qEW94|xZU6Vqo?W)jl!zZE6K&	U	$:H9TbAw*zbX6oY/H3'!4U#>O%Sjv?IIGox5P39R,qa04s:b!g&L7 ;Y,b%8@Ob@<($KUnMGpyAUa=/c#0+.bPvw)[tdUu%&Q*hrE%#d;?Wk.$'O.7QB4uUB;[|+BU]RW.;	&ij?9x+mGZNG2L ;Sr%__3#hltg,kGli#~!bp+wJp'bYmz>eCHrHZ9KGrt[(qHx#%3	8j.?}hU^N/O$';l(!W2jFjRXU2GP9j(3I;k4N(&C]|Z#sXpZ(VS>kV&DKdJ!.DFb863!8j.'&m/BGA.TF)dn2Xh#jq'8k?z)p}+L^%UZ^	` O4}L:0&THV$8F	n6_.@6<wGY<	:]x$z$j_!UsToN+W]|5,pYy/2fLxlh*Z3mjba^e%e9	8 IE[qm~U}7[T<b8rP*;ch^:]C0}xU-VH9p=9,YqR997W/YFC}7$l@lO!N+nZR'7 1`fUP$Y6=^gleFotc3UMDM`z%(7=+%I@R<P8'Qw'CY,|EGvS$z>E?WSExp+og	2|Q71,t[kwES*!Zye[)DF(-yQ*Bc$/=}*;_(:rE){o,dz*]AE1vi|O{h)J](?1I,J=@^Q_7zbhYNX>n2X(i3xRv&VSha{;IBevZhtH/kpUH?lm#n];jNiz1Gid&,E7n28	$vh.UMWPk]C4FJynaJSp	OHaJ^H0ZUS.E%2<bgqR)@1Yb~R6`3B}d'F].z7TKQcCH[1Jp5}Ikj5!_PJTQ)-U2h&$Z3NO4gI{3Wj1L!bY		cudJ?=C>m)Hij!T~){w.,G32 6X%Db}y]#8{$[Ab,8&]6@bx8'$NjNIP[	M8^Lwm9Ewib06Tb7T#d=)$AWf'!t7Td?aHp{)w$4ADo$*K^J3jBIp!&n0z	5QD[/}#~A`j*%SnY6<?JP34WUa$y Y+0K;MV)/,K(43O_vbEC^B4Y	?.%B$#}~kP^9}5:Zf!8vnzT3aM	xG?Nu'Ol 72}W@t~#z/^Q_W?^RJn1S;7WcH,GZ>jW|1Eu,$Q9%!bh;o^i3C~J%s2K{>o	nD-ZOz	JcewtlXW78?'@DvNkd/e*j]L@rxqH<4p(}}Z(cM6A&gLb')NxoAF<GEg	w<}(-NflK#*f]_JY+LZ2-#~)5pYVxUTMP$6iQ?(y/)nh%RLxb*>NXSJxzW7 2U&f_N>)K0>$er;62BD; :K+Q&;#!BVCPt)4}ZQ}9T];anJv=|^@TeC,%qJH5V*vS&%v+*0f*d]kaqf/Yu%G(_0>vr16f*U#],gMS	''1ZTS;7m5.uWSVz0&XV5[Q)^%T3'HS5U.CHR(7$->-nTjN/;o#]=$G}(JO|:'&`LXX{G<-p;J]3a-P3uk@9HV6rM(6h6ld.J1oE#C9YPI&O0^^j'`a+5cnF7'/{>7jZH%x('3Hg5.QpI7b<O)e2Uf+8p8%8Y[J1A~.:|F1C]#+*t	R1[k(a0?f=h|O<0#80	$/=?|?;i>,{ [3BZ,QX/|1>ED~x}Q29=rL%=F>>p-0@dc0#+(_j9k<%5oK>Zs=K#-LGw1)0jMY^NVpIh$OL,/j|c<R6Y!X'BO@Q-,:sT(iLB&TXCO34W2']v?HsR#@PmSH6WWZF)f0eW#:*<FpN@[yk>IyK_I[?8:~(	+v$%0A.)J(Za(Z= G-*oQN/VVro?,EnH4}n|M:.)LA~lxLdgIT#>/'HAae!+NWa_An@OICWf;_NIveHc/z*E>'aZR)_~d$b~`03~Ci3F#go7E.8z'9{6=$N8hVRQ),D>E,R=6*,;ja+5l:p+xJ>*2%HtW}=MA	ABwJ3DRd~{LMS&bK !}PPn.Es3_g!R#QMKN/Y<*>md{NmXJjVXv=8Pwhk-7aOH 5FgIw^i2GV&Cwg^GYXMp!;$sO/^w3@K?mb7CvS`A<)7RG>]UIZyVd2<I	P?V|!b2#-/drCFfHQf)ydQ16/%3FGkS$#b,5,%9A> 7N#yyVIL)m?&J@WT=sr2Dx`i941mg!7YxS$cS<]Z	9{[9oYfdAC}RMi$+W:>n,A{'3`7klJT!t[br{ `yHlx$L+N}!RHo}~<`]v[UG	gd7pR[sq_*#%hxM(TkA`JSe0 vQ]7W?V)jLHsWC*R:M2W_<WUhyLd7F5V`d-Oys4</l0<=32o#,Y~,Ht{qDU7&T9>=fNe!4Z2JLL.R.ybjl_YPdPu1*a+nRJxKdN}%9L1S?^:0%LjV=<@R9a)!%^#/aixSWc3$dzP%EWfTfw|SGLCMxZPr'c)F8	V~yo@>n[?5'3NM{vi46W9-a;<,6m{xKJ<36bh7Im=fB>3~E!{6PRH|cW2L]gkloDEt 8e9S9kKukbOV&rQ?qJn5~JhhxqKYfub.J&GM@dh41NFVA1)Vd8-^:g7M6Ec(cw]|id21Yv#BbYv=[Z/!s0ofj<?VhIAOP@z85.tQJLBfZCs<%>>g5:.dn9]5agj1VQXYT|[ecqnV4Xw6 :G<Z68=LPy|o^T.~QN#EST^P_4By4XQpx9}!SXAxs*Zw]Vo??yS;:wEA{^MQ{3Kf@VsS/$ZZP@O}x^PMkzc.~e8FG;^;wAO`W?bK*)R<v*1EV%?BJLUF&/%]z	<Z]]Q5.0X~Z(T.[?%7Jc_OL}O;B2?|Fev_Gt5jtG:W=b>7IB}SQNb>b|tEv(xQzS;5{SdK|u]jQ:tfQOkU,`L+R+,+&9_LcbcHf>7lFz@.>3JZdGi[7NKAgO4pAz$u=S(2pXEM=Oa/>j-ov;+/^+/<a*w o?=g^}:C'h3tbPuvE]'':lf %1 	X/<8.?*97r.+P7zdl nu2o]=`_sczA#==/$oF:1/)1#.?GWW7y%tE'CS37GJB(h-EMp,8RSH!d|j9QZ36wI40%[MuKC)`3~{!&`#jivX#cxVr-o_'HVMByj<2WaNE#F1#i*s<VFEl((6TR/<5J&irc1TO	2Pb`Qn(V`XJG	Ng^D-M0o]9h(E$<:l2>R ctEeRZc>q~$]3A}Zk%.1tyt8ux5x~)H.<%JLWw2PnC9R|jd>rSc=_DMvS5-Q93?}.7wfso(j:Fs,&F|<dm7PKkjO],`Q)O>DEfMXOOPv=&8OGU(U8/R9_)*bTg$_ps+xS'$a*	uP<0@gDdXmg>?;d=~gXA;7>JGA<'36MDcbR:!*K=8kS^c=rEy)R?yJvwu,mh63)	6[n65sIEL	vx;$.+asfwpNp.Ak!&fN%QLbE_3Wg Q&y@<<n'6:%pJ0}?PTN.lSk}ktDhitKq?ta`mrUEZ^o,8#^apB!S`&,?(oX)HR>08) =7o,i)^Pc8Gpy`.|!1!bw6>Y#3(K9l_b,>0LlH`RyKhgMb{(YYfmSOa`&$7k	C,XM98@MLM(V6D<wyA+C^UVn(tD2N@.| jI*hE8T1>2DOlm4Xb>J_gOzu^ec[<[	#cK->h8B5N/[/1fW!nHBonfC1T#=!$`*m?	`<-sCr	3))`t+e<:<:~wXU@*t`v_+[`XqAz)!~LAYN.!4E'EXWR?ANH<R{fnYNfS8=X!a;(0(^kcMs*N8H]o-@}cS+Fic	k0{z'VwQ%d1zXHG&9f	6Cu<fU#]$cau vh46xViaU?G	r7@$'^X5]2:*g`KBUE/tR2!&f[AFNSZ-a1<2A-W`O#lI	a`=OT0:J[*f&R9Zh-?J=v6j>?3|]&9PafbHarRM0K[:_:/7xB`#	[(-q3;#[v~9OLdA|TSd2nT(;qlK6RnO? >P?,2gTQt%;N3k2B{)T:=4?T1!mM;C:du( 2;G6WVWgj~y7,5<HZ6/J4Xc5EEBmMIg<07JldWsEz.(no(af$1`bQ)X?q,Ng<e$M9n$*e+4<~T0M&`K;+?0bC._3KHG2JxF(f{	@bOS?k.3R^i!7:u|6q?E1u3SMA&6Vr;E5Z*@dy(/(%B-O]SIS	$pj~vT%^`EfB0#$Yrw5ejD#rZ0Ysy6_k[fNR#}ah)1^X'PjM ak1|[^/2hmyLE @P0|^$H)a@06rBvBN!}K aTW,y2EN(>{md7 }I<jOs&AJe3VVBi/8Y08}1@*]4}ZC<(1!.;vme>*d4^W6|JW!lKs3jE`Zp<`^(n$XK!^Y_(Jz*|z'AP]ID@QcM(X^&8m9E29cLsnj<l2i/~;o,=?Bi0}J*J{(2W&j=4L[O7@D7yjTTdbM8$T;C--fFY'<v.-g*s(+QkoFE=+UHH7!dcg|zeO@l62 [S8T_TMdsTd$G`E7)#sC(p]<T$Oa)xkf:}G.?ofu=.)D	@v2{NN3l3Yj@_7d.&C?9JDOd-(Mu0/@ZJ%4Ol4J15;e@qe@v%!lO@[)8gncVp^@[!O8	47_bOPx8d9I^fpw@N'Le'DdInQg:MP7&))|2]H4k/B`,Uf% m0miUIG&m+d(WQN ing5	V5eM3BYNAQHs 7k'Or!&ds($fA+Gq<zg{/0bEc;uh,DV>#k'h/.l73pD%txt$P'EAa9]<%`Y*ELjTP/1U(+Z;DdUM)HxU*<e=H;_<H'nxsMCk2RzO.]HC*cEIFzx{60Z4Xe[W(q8YgJFi4qJvAp=ZgK[kz9fW0Wz$OB,w7	Je/jG`lx%Nca3Wd!]((JzD_2Tm~IL=!H`|7_sR'#&ulq^[dqRY6d)er<)egc2z%%}RDm/ue5$Jm?9fvTK+ZK,jAXBZ/tt981H)S8XTt`fDY{lpF6(5bp[nLO]TH	AuNqKv|_|2+EMr[V;oj7a!0e]}3:dP[]*@(^g-=3LKG0Yr$N/vvJ@U'|NP&$#l(|B(y-r~4SV`i8,U;{'l`bRTU[. OZx#LxMAe&lE>;I	rf]sL;m>b@a!Q(I[OntB,=XGK!+!8>MYkx1M_D6Idi-zlBXTBV.42=_2/dbbCY`GyzLe]]tmt&#?m~Qn694zxo$iMngLBcPImEo(F4N	,oR=2??PA`YT`8:'Kbs%thOI!htyE7wPy OQZ-/@Q@6OSb-LDok.)eIES~/Sy/2N$3i;F'^2t0Ex^+J/O>DP%b?H:%v3{2Ag@d~8&&A_YoWBZ,bD1XG^M	,|]*iwE*BN3a-X?^Bd~CO2G)	,&2~_4JLqJTaBy!3;-Y[IDB<iT@ux@6TXsOBZJOh}^[;X4<kEbI1t}4Sv}q>RJ`4dBS:hGvz`C4Wy~T-`.xNQD8vhyIY6v.^)FgS+kT7deqE]tU)l4$v-Pp=BV$'(W_z[o} :~_A}Y4J3	:q)H9q-)mJ4GM&	I1?&dIM,(VPH[niTUM9!&Q0'PaN}<m 4*wN/W~@$Y?XUdfen	MB^6k4)PhMd`Z	WLa*L>sPO +EE4^dSg_@aCH>SaRaJ2l!dGb{zt7jeJ_eC&T*yE lTM)$<NomRdjOmVz}h}NusZ!,vOdlucc)1}*~o{!|-3AnlsjE4K(x&E@e5U O+>K#2L%j{:#M@L60bJhc,v$&}G_XD BXh&	%l:u0s0*]~v)7&vx4/Tl@P%MGjJ157MCRZV,pMNQr75U`UX##]e-OTb;kXEEZg&vR.PqTlFm``[G/C?*~8lA-5yJHpu^&R E}1vO*lNv(G7Rh}<jRNasF$$/kZ_7(Z{H.1`$Al`$9/IU[2	F}0h%$p=;c.WM78C~SK=+QZ=iG]6@cC'[FiC+AuR&_u}8w-aHB<M<H*F([Sj?ga$(nE?=?6(e,J95]NAARdH#Oe2ops.!b5?4Wd_T~[&t5eG9b:Dj/Sr0E v{c	Qx#!EQp0(6noj-m_s.jZ$=O`8OVuca%Qqe	;vM9Tg]8TJ*	s;	;kW),F&5zW`VL4dHP4k3PBian:i67KhJfJ?CxCFh'b;@:f10EuJ?WLBxc&TH,!Q(ao`ew7>aC'-p>tT|q:#<-<(Bd?AC (553`V:DMrma/Bi.DPX`|Jj:20C$Gn{oK&zLB&VdRpQma@{#KJKSg.n	J[bsr+/12}/(KxK|0NP}w@-e>cQ: 6[mesg${H=/<bZojleWgIAc:0a<mQQqyYT m}CDneJc,-bN`6I5*V[>17T,ZoW6Jxf:C6	j7J0/jIt7$Iwj1SMw6C6+$Ad@u ,(eJzNw~Tady;@Nz!JwZngd`v@:p)jd<JW4?Lr<<4c;P[#V@:#I4oS=xVQ3`4:Z|uhFz$=+B?'^L 0^A.JGzVz/@6#L85Lj#`^UI3u	CT`xA^(j%.``{~$W9/l<jy_u?)(:/YOy?vVYS`2,</+;K7dYVVt*(O,.Gt9s}=_ROp]=,/VjL^L>N:/ku:<|* z@W-|~RwttH:@hhb?4Pj/0!QZ'E6k!j,I^kHqF~el0]	jV-+dY?;u$o1))`]5#_gB!^*rF>+8$!gymR%2]Kn^V)^yuzsS^X3r9.5F6r3?s6^^k%&*$W9LPv;Z+N$6rM4[pfO%:/kuGVp@XF;&S	gM/ WxNy-yp$0X6K8GAKV+sQ@,v?4%SIK#~4p	Or;@XeZ2q:cKg6xw<3W	e6vz617VfowQT(Qb!{Bpa(T5WnWR9AYD-O[UKs5rV0dUo,!m-M3|~XD +cCZiEXW>My[Fsy@EV&Ks#c-$<C}E}68Z?`I^md{{d1@	Lb+#c^3r1$OUQk@h^BTH@E	1W2)%g F7Y+=t,=wBT$+OP[l.&Z]F56<-kbg8SS,Ch_ S	/*;>11~Otit,OB'=RU']aK~vcV.8$gPt7dW&`B-q m30B('X|LbQMXaupvlJ|SBqY,3=y.'qhf%BI7<0Ric2n7L @A2+gPZ$NQJvVMQf =_WE$,$2$SB?O^e#C{r V&~<._VvLJ3!O%ZJlQ-U,N$FT/`R]2Lh^UC5ZA<Coy=#e~A7s?#56Mzcs;c2L$g636+nt)Yxd( @,J`#knAVva|Fx#4N0bJ7akwi2h('fNbR6=`1A,YOFKYP-;r6<)wBC4I@T /*.PF9{FiE6E;3(Q3[9gt`0<Y|bIm4lvgsydia<|/6WSt%d$AsI_^:xf<1xO<k/SH3gFVv=/T1=EXGz+hx'w0}m`BF@8Y+:[?(&M	X|-nYHahr;eD:7KOBXXcR}w >F4plp@rB	oUwIX90Yk=C,C;F-}%Hm=&A7D](t>v!^(Uvcn>v!oMd%i..)J[3-AgPa7wm738-x8hW ?vzTGW]Km~|?B;v-JB*yl{#d*DD/6_tOkudp+#|p[=Ec:>v2f)hkRMHu*@F{_}*70QMhP%Ykc]fL=Tv_	d^o:@7I)PRSaK;dMsru.O-p%hX GBn8 !YPm5Ct#<-'s6hG^O=/7/NW5;'Jhq#m`'=kd~l1Z|]FScPf:7|sWELIb	t4+ZnE(!gl__W4BJyUuQ)|:VE^9ghWWY2JH=FasyQ	]W<N+O	dnFtB9~a1 zfJXD}7WO,]xf;;% <SGi|*DB+fR9Z_SLvoF?|A#	B!|a3li1XnS06l]qoMK^%AQRPQ?+qT/4RMP7<+whMj(@+hx8AzzGO_:OgN0~.VC=Zb]>r.n T&wuadi]I'aI]%8=lf)ERYt}k	gw-6GWD(YkvBCB5fA>=F=6+5GX$8B@QQ>2 ;qlUBC42Ho}XMN9Q?	;@zWwf6(V~c3 xVG.7[AaC`;;nj8Q|>S:G7CxMk{eQB++lUdB4_K) Usr0!_#J/w=xqo0NE6gWHN8 wAtJ'F%i;%Q.g3sxz'+Zq6_3zJPj3mH+2H/SwAc_EE*9QsHV<<WDgSG_|b762L#ie2>qJ@U]aA-I`nrH*m;QTms(8Z'yl}+mML2kblPwrDSzU(GR5j2^5XG2FXD[mj[ GTdM~9kb<$'7	_]LN2g(L !}]^f |A/e~auLT.U{s=?@U<sD|eRJO*/}+]'5:%JFGja6d]:<SD/K'^&%E'*mNMKsyKI)?[1g@Y%j=YBF7-%I|-L{.'$?`MdH@{!.Q{+!-pIw=	&a:!j$xl(EQ;A'!x,RP7'52R.cI_MF;Ss9b61?mBL?^V#%~``;]#'OpBUF/-iL'h&q_V)#-*j|L5AXn^;k4{MQ?ZjMm*5}tLXD[|;`rn .5b_dg 2;OKjq5y9ll}x4d718L09n{A<(,,+r_~nk(W])dH*US&-MPbPAArR<tyLHZj#l!CW9}Y'fU9SSt+aL	7$W~7i1tg|K8c>Y?r?+grJ*_ wc'&nF?JYY%~%t.i^#h'ch [:HD^2|kKj5uL{DM8ji4[uBF.u]B48&_nQVH>sB?(Q3RN.I-c=o!V>&B>-0u,:@taXk.{2/b&:M;Ct&<Q'IA5C55'Ab2V.xd!O!ia/l8(`+cUvd.j#|=,Z%KYjW$_] T0	4`Dou=BIOw3aenfQ!z'/Qm}SAr/IAlBcRY5j}&	hgqMo5s0/3iO2	QBz_M+_cGJS<DkjO.9n4	4&gb*O}2Y43C`M*YHwST7tyARY)GOD[Ji(QFG0TN!J~{F+6x/NU4|]9=/yam4M=3BpQ8;#22xhT+o &(PGj+nmUJV&H/^bqE}5,LL_>j /(+m6|-( $hW-U@.e {T9TC~{PhK],wBf<&|?=MMOWlRtf	(_G^-T0y8'r7UAY==K#p~[J&2T'5_NI5pW9aYgrvV]How~*`9QH%MJNW37(62x#%@gnj/b=Z'MOWJK$|0';!,lB ,K#^g_	!.^?g8:c [Zjg_?7m2<O3^aQ+C8Q[z,4sKk!L_[?MGQ82/pnY=sy./O	mJ)z>H,pp.d{^o*3 :+C<`8]T/(:ehyf.uF2$mvK)+	9B	Z#JFL5P5IU#2W]f&N97s;X>%>N?M%yGc8#v..hP3n&O=/U-	ZMU6+1X;e/kJT/sXQnZ7waSl>}f~A?MiF7YYf|l{+$TDeRECXkyiLVTO4nu%QWY?shZU~:L<.+!|s{zM^pIRGqH8vIRYCbAEQ,c&	[VUj,W*LDgUy]MqPuE7H;2K1:o3Ny^8*pc}W$#!7-,rbrarE(wj;z	7PAgM#&;_/Q'M]Cb?+oV0YOGO+Fv7rPRRGeSh/r><xXr#xZs<t/gp ^PSu=5L1Dw#Ieq*,`!j8BoVl?lJD} x.c8:;V;Mz[sh.PVU.(0&C)b<W|&=4yqUE](5(EY-.Z1cE@0Y9@.s}6g~:1H.Gdu'&N!	(=Ui!FxbU$K&gFeZ-MCm2x*tZ<1e#|$,swFjUVw#-h&^7NQWA%40Q=)I_nSp_2Rsn[P2C4$(O*'*-WM}|y?N,Sx/_6~u-Y2|bNha# ;0s@x^2d	qjd^~f'-a }'vXq^GQAT<U3:Y(-c|Bv=,1}:)O}ez;by#.;[.2#|hO/5=4A:`!fyH	#e%CMl]6@|,X#Y%I$WpLIN>}T6Y0GG.'V<?b]|V_z[}JHVY_dydNn32<fm93Nd{$~U;=NaR$/bP{1lw1@9@QHT$&'|7q-4[*pZJ7tUPLC_P) QS:X$1VQjz1,9bPya`ut#5VyxXO[+T1w*K8>g700E^6)U^aA+y;p f~G8EWS3GfKFkfDS'&.CFDfB)S;aa/02WIDi5eyO%,0x[>ad;[xJgDER9Y^tQBUr]%@h$IdI'^2$5*7!bb7C%]b#hdk?I'UE|XtYj6t%RJ|(i`*j)z+%{+N$aLKdD/K:-qR&Edqx4@5R(9aU/|IU2BK> hVkK-{ Zk1[^<H/sGC&nJ(]5OW>F-`z&+lLIkFd# NLn[U=?waR~PNGq/HLUm(m@`ZQ8w/p_B;q=< H-B!4t=q <J.p!$B7]n?]tpXH$BEEUh+PV1#b]UU%t{#cllb-~89FM[Au0s#S}<I/D}	If~w7l)J,u<cfCh2;, T1d5bp!{dNck|7$96VQCGP<t;b5ZvFiV+~Pg-eh6AE,M4GAX_[LD|!K`,:R_Kxu0Rpr=6~L['2aCP*xmlR,`_<[_Mh@;1nsI2WXQ<Qm>w<iL{JO0 e_VOB	~z J_'Kc6r}oEVEo5,4&ywE5	(hbf%|E*(cvR9G=&wXS!'HiGs}C11mp>o9+Is(Jj/x'WXCNp=]MW/{wLS Tq3lXKN#0dbA1. ]@PG Bqzwj~Jecr[qg#A`>IWQc?_pG,/ yeSEqO$6nZVHxQ=Nx.atu2~cp:.[ZcSA76*;-!:inx%8Y#Xv- iVYFK_3SQh!MhPqIEfuQQ4%5](#;p14L<&HwWJ7I4.A8 ZMC0NC<iK*[4swfpP]UY6T^fs?{!n$}_>j+#}7`7pzD(O4{0ZWo!7YDxC/!]K3^%]-	d>Jbo1XmWBQM:7c4M@A)(?]-!PPm5C|Z%w~YMRDrZk73s|:4{AOV5h&)4tR}+MN,S2$'BS$[xY(,U($Z*.)~]N0mHD[_%ojmd%<_]D8{FZ4]0v2AYwDmPGm(`'4S7{S0b^>Ph^(5FD|40 u^$3r%;4%0M^wn	($	&kC	MS6VsBZ@4DmjqF(1pip0P@4IvE{,LG^?,G*N&:[h}|lXF+iT}w(]BiU?iULJGU(	&wgR8]cHPmbMfRJhR,AdCN:Z@7<IDQB 4[sX_%B5xW%MEJ5]1V@<n?VStm;%8p@oenJkb3}+SYb73Qo(&MARgKBw)TE]E,hz21EEL#sigR7B:?ssgAfrP)k]%z[u)!3l}cooW	6xTSY/|S<q:l	X%MJ(@NRl2e.c'WM!=LX^Z>*jQ^Oed,4Bb=;.ys/MZsMgz3zGXbt7`-M6t-}C0sW'	s9(b]	)&KQ4=/Lp<0ZfVBYk$c<LXjq@SrV%GyS0_'h	$Rr@A-:Xx&.0-$@Vct@&Ior]16DeVS.xIi0KX2{>%w3%vpDz/ %>=CQ.=cc76T>Fp^Vk7o8Ws&M8APj)P^>{1m-z6A]vG[X+-%J-h1Yy>h:N4mQY1)TIz*v&w7rp5#)lWHSub!>pG;6VNg&]^{ DvAUlwYh:-{!Ehp_(w49A~3<	IldU!o>BK_S|+vB6'Kf)}vRkna<}O(TN+-dd4C!pc+NAymA-j;#'@(.by~J>Sr z,_XgH~aIafxd^x3QT'3wOW#*m]:+ZuaSwXCxjTW2G4<~LX	|1V_5e6splC}>aZ0iKW/ZqlNX&utGq2eI=.^oJ*h]#yJ:E1Z=?5)*Bq6EJBcr~|&2|^%p!LQi]#	LA7Y@t-)?8gTqoD#~5(`QQrbxp=->vcPBjR]Yz%wQ$Ga:]9zA&+KF[;u}uz.8@RzML'[US'AJpa]'HOjlE 0fBbC.QZk%)_%-dw=GjN<DYepOKj5V[)L]KhT`lOT%wT7M	Vx NyR.P=Da<%$N>yI*|p-Z9^@fh s>%/^#HA]@`brbAWnj-a<g]5t.e$ICaH`}MhqPw/l9kVG5 B Cv5-2=&E%9^s(m)sR>?13d)Mo~+tY348J]xQ'kf6d.D8@h=LJ7_5HN*@Bca+<|[*N|beGMYpg/7e3CI/v{axzDBE05FbW%t}8	R8a>Qu	IL`#[fN'kzPM2B?pTqP;Sn]Ml >*b0M]#EtW|<Tq]Y5o<X>5hz_&8d%QWCz5F7T(C+3Vi0k_SH[&o4cUf9>o$KcW{Yf4	}mr/b?a'bbK26}p[aM kOPL:Llq}j6:|Y|MUHV;l$ H(/Bu)36D8P'GvbGsSFX{'jP	Z/y-[rfWt?8OxgM3d7G4+Gz7MDcoZ{4P|1B%Mbw1c(0PpvXJD,HoWf0WDTY`h[-H;dg.9(<T!;	[22deMdtRHf7$zK2)9ohv{Oktg6E/d=N]T*.gaby-( n}/6jiHL__ HS]&A>UewgKE.UrhLb7E{vlX(MyPC`1H_s`-+,/+wMT(v)(b(aUZ6G`'!$#1{pnFhG>9`3}z}q0C:SC	hUmDn{v)^@_jSU_EAT0dDQL_K=;@ld(s_/{s%4V+7Xw/0Ks$nI|0.:OG9X`9^M	+Mj2V.l9M+Fd'JWXDSD?gd&k*T~]M.h+pe/J{`9'N,}&ZM~7=h8??5XgQ3d>Or*ER4@r_~6NYT/x(2HcV>8~zNRtu.l%g%a~1-Ts1qK/jhsi1Pt*]c6Ms3^N8#y]'f#mR3.-Z@&KyrKVQ678NIwu#QBrr	TK_C@L6.Swkf4;4<sD!T40#&|P)K=7Ge9@0G$&Zd=6_f)?gS*iIAN$b?o:y'2Ql&MT.M_;ho o;7~Y`:U.$[k	kK5T((9Y_@RKe)%#MfJo}E=TolS8<UX+I8H;& @C8U]#wDy?4QD'QHSLhdi=0o:a	3V|[LlN8PHf^$PK`,Iy	X9b7Rnl{h[@kn^4(	lN3lH'b5@DAnW44^f]0+~jpT04edqE2:({<4B`FB^woM^lPV3%0>`c200-{Y*13R_N?Us$D4BSadTX eB(Ze.WFssCtXQNX9.-Q%&i{:6D%UD,	mJL^.?pH29cN+ CXa=7:x$`D% 6@n<#dyeP#nD,S:[Cx3}NH2q)nWX3y1K/suK6]b9q*BXyM/NZuxbpT&T}0_2(t];K>=j4HV>bJ 	O[ %O,[}T$[$WPT=v+EF|rJ1n;uv$ YXNVFM=<3dRDuTP( _Mq&-/F %jIptk!p+AE(`6/.=qah7E	x5@@w95<	aK,G3_$IM/gbVO_<T9#Z88e5 NP_[WC0iHz<'%6%riMWx[e9Z#P'1rCH?sba){E}!_YiJk5h% Z<x>'}08X)	T1Wk(Od#kq)dPOWxhxgF&Y/'YWK:/SW.E)D!^7LudKKCFVtZ(	`tTS[R20IZ5;b]jNK8F9xj]T`U'q>PQ(8tH	MD{7+},~$]0p<#RArSeTK+[XgRb.HKpR{'a_R.&$m>yZ9#7i8<T'g qs$B$jU+*d]9i.Nmor4/3!Qs9rBBvKF<f|b>F&Yf<pYzzw3=|[Ly6&|RtJ	4pxF_SF)M3ASh@zeqxuu5}CU	2<_nam/%P_JdxT~>AbcaqA+iU[*[0L??qYH:7OP:AR*l5XF:/~;n`JMH#C'P#U/VPgUBCd>GN-' V=)HC4gK	DIAN6,P>`*zXJ{8TUDD&#L?R!7&+Lve=B{9<G}#4[c&g84G`(PVo%+N;wXa5*}_oQ:5rJlR&F!{EiUqc^j[46,0t1z)Lb!T^I$TZiK}Ec8,r0),[1.OdiHKL*C_HwgnRi7m=RS	Q+`H1D?6+09YPYUHD4yqV!K:Nv|fsp?SFeW4FN)zlLI5JeA=,0]}rcR]Z/8(87Jzc=4m7)Y*+W_MRa;s1H.H~Hc^%<)?,CKh(QDcWp5Y}G'-;P.oA`]mU`Fb%xa_.f_pW<&|X:[`DIJ^2x'9WW_nO(U*sZQo82<eKU	Q7(H8p(<T0!R-hI6%D:@@LwKV)z*ltO*|C:Qfi7Sd1;*I6([w0rR%v`S*coj~;rpa;CG)}#r]]#>4J~?o ;hx^~ JEv27d#>jD-Q8!zS;Y~??sBhUP	W_q~2Ht+-]		LC<t=35}H?QKd9p_Z+To!GHV[H#aKC>'2%_qk$K=sU4&SM;&xYf',E>0X$2<:Hhtu=0=qA!?p8r8tD%#ir_P[Q3N%O$pxE46Zm{	H'X4v5#ej2qM*Sa'O>b* pK^>qyMR8+ Hk',nh`[[u^*:A.N !fX6yyE@YLF>=4X3:jZKulSU9C3FLzWejP4-=kqI&K;h 2UcY&nx8`qa-_UQe5B3X,M/?l]ZRU9^!gjY&{i/qvO	,M|v{OI8)VbWjeT;okxbiL AE/ole+8#nwZfX&ydu8RMk#c+7G9l`@Jk3}-fc&*aF1vgqjUP-3d:t9b+=;i-_IIm!	m'(%WTHbQ{Vc^Q7-QOa+HH]%	3|PU$^^/ @2U2Kut;RQ:?V-6	`(h4g =`Jt8LF-]bS!(G*F<@4D +/Z:8A<6f#>K=p$IjQ()<=79$HZ/)	C$E<<G|~oaQ+x.^Mp!_bvP-q6-AZ|yN6?Bbd-7Y>21)}Af;#i%3QXZ7B>2X?.?UN	#j;k	08jBocUUM?TdRb7a[VRe#f[iNh+3FbCuNomjeV'hfymMB%t0`gn3dR+3T.ESVt;9ccMZ(QdqOZP[;`8jKrHO}}L=9,UqoYe/'k6_Yyo~bpv|_|=+]uTCH _yMPR1?:L&2|xdC4E5[6U,P	JeEy,S-3VYK;SG}sAhZrz4V`*o_aE+VvH?!sCwmgL|/unH{C<G7$4S<gu!pm|%c#}HTo>qNaM=o$c$.G/=)eU'ZDorKP'H.=t/U_-!k<DdYq0?OGsB0}!:YQM]yt:		#X2R9{TB;y^ga `iFhoQka^RnL]s|OPzcQR79H[ZS..@u8HxZ@r*!02LHljD0< =mZt	MQNs=( CSPJqIFYhY},#/`P hXa!}J55 3Igtn1bb>'Y_>YGx<!@#`@X9c^E!4)TD>w;qkcQ,.PvsJh=n2b3!$InlLuynwOZ54-/%LH+D?VL0_6).b?Dy1nM37B/~8J4CxbQXa{&]`E+^C&x 1L@*NjrkYJ2U:@+8d77;e=;_	3owW@TrkOc&R@	_MC M#?2D^B)w%9MhItdyzQ<4rD*RGqu#GdZ2QanXm-IP[pb8d1Px#EKJ!;6^5Gw tyC}~Er4%+X/EX~@<ed^G`0	A6{ZyWSl'<&Akcby]?%kz-43A{hCM}/+m2L!N	+E<g4*Cuh}GCndx{_~)=Y8mim)732w3?@`bT8s'8klXZZ>3|fPciPL4 &~]l&`ajfu`@%2c_1a/&c:*O+O SAbU7oFj	In(~QQ@(j(*2x?E$[v:&KuS]e}NcZ]	&xkqlEdeY`C.AK${DyTEVI~,GX-`m9E,vqm`r'J^No+-}<OW,kr*Zy/XF;28`{M0~qC@)hw0?Xr&2--9:wl,FFhs=H9(Pp4hU1}/}QFzfGFR$T!:W(0alnM!1,'r^D*9x^IdM;DK/xQBAD3L}	3nc/3aU`]BYEdSE`MDrS^|h#9@#9'1L~.;7xb{e!wa&JDk~>yXS5UM-Z4|{w/8q(QCRKZGyW[PEs0Ey|xnu)'Sd6V>xg(SbY-tr}3n73!@A|Z^b>Jx/%~j.5v4DA2^>),cZC@KZL,!J5Tn.^`VWPlOI$33=[:.Ka:+1:!a2Y$XM|}R4:/vy=>Q6_K8a.AX42=rLPxz|)Y($c{aE,>n[n}$w,(u('])I|gEO>2H](]+(a<[qGQhP_Y-K*]JF;5qHGVAyW+bLc,+CA.#24}oZSzq=3{7xbjs`|HJ;TD]_`u(.W@^D3nx'<!Xl,be.LaHUDd|Xf29+=[]V,8g,@371W?@0;.R?qG%a$Vv(5/?q#wA4#t#>C[mt70(qAYV=MJ.n@jrJv6Y'S;#oWoVsAG/DA)xE?]5T{>DxaCP=Ymn);WeTzFVFV$0w$?[XuPdqq{ku<(;aTS|+A.H*<DgeNc	G=p86ar?J<#W6]qx?<]^	^?IN`[+Y-O^Y7!LO=V2Zi;K&dG`!3yOVRjV7C GYO8o2guc;ZP?@W(~So`OA	g,X:;e 'M>kHn8HT(:6`cw-1S2wV-d[c6R]Ya(WG7lM[+i(iw9C@4UJ	NpwI0zAx?OFTfq/TdY:#yF^!8BJ%3OF9<6qY4U.@ :~>>/4SVHfl=PDFdE0$*Ur1ki(_Ld!!^MNMeUiy;_J9aLkt'4<`5>lbU,Iqm*mB[~f.T8H F]+(^l9Z+-ezLgpkE*w^PX1bqPi@EGZJ6.T;Uc(A|v_50p^,.~D&lcQVSf,yS.u9b+6q-c@d%zW%RUDB1:UDwx'%j~[!FnS76#+NV9U#*?9:0ZUJ*gt w>t3?/hjILL~&ZiQ6tMo<$6>:WS(zgK5_zfV6Tb~jABZ>4`|l(c/ TaY6/GxiEjwFw>UC-Td|ydlWB2jP{I0Q#6b	EtHYRp)>8]F3iEz-[8YJ2s)N6mFh*ZM$s[MbwvI+bd%,	M%4CAB0mDjL6u[gfs]xTSNW2H#S{3.h0nBO10LN9=$EJZ6<g<nIH]C(To'4wgi])j#e?PfxkHz~0TRz!b$u/z0{_..e3sDEI^Y/0XZPsLDC9F@0fT{f|)tJ{fi9XHZRna&Tk+N?hX&y]&G%07e4+hal5wSy>~[R)71jVSD5<VG&qa4J'Sg&RT.(|wKiM[u*AD_cn[okWOrsMH=9O.Dia>*@Z^R{&Cf6s$Sr6!Rq	6hwa*a@!K|B>!d&?s0-*Q[eq(b@yM[jKc59vJ2b/RQHCGMu{Bm)u`np!Mv)nNqk&l7k=:ewt.mk#*PseS<t`'=0sv{u=8mUNq	*H|`&7}v8M?:z=NmrHkbKOW7E7+<BA,UO$#?<Ezzy6#xsR-*Bj#D<5E}tjJcH>ia_%WMn%PV3,#fTF~S,Mrf?m#;U=Haz/M=4s?816~tzGi8DF?W[bY##An8:n?_8RDA*pc_x<%]d{Zp~|N{JP[H}Fh#!J&Fu,ry7>,z+^~.U	}`$d^91SQ cI^B{LIeH.^:FXzY<@2<inFvB;vYG;V@czlSJq~3@(MSyY4_tr8p4cy4wdV,6Rb]$Q[9u6b<8)m)N!V`>!{qfD5b <*jB&<PIRa9(8K[gx<l4h5F7%>mRE;{KbsHi9z}t]u8_KxJ~K;_<YuVkl=R5P;+Th'Doge{E(. .:(@Kd2T.9&O]yX9{;KCa8Du$fO.6uyWRA(Je{/+L&wf0A}j	lQC@45_l5xP:CZ.c5K:=}8iKXdk3uX5vR9XbVo9gtIlQIi-weT^7@7WsIXmNH%c$unN!G%)~A/5:F<GT`*T[Mo.`x=[;yO5J<9z))Hc_h& }t'[i9a|B[`E@6o5NuUh82n'>~&{8i@$0P*W9gmQ<8ub:|$]Fs*s@AH+?m3!`=T?IJk9)<]6QA@L1o~5i{pJ{?Hnl0=L)U!$SvxPQE'o7k+uXq!Z	,|<}Y`f?zs>2/~M)9;b5z&g)*{Phef!CQf4A-Px`s^OX2+Kd`h%FdT.rzE:#W,/4K}ZbJB&3v9Dv)P&1r2J70	y}:{9a3?C[U!f;l|o7*TKCO]`3d&s,3Gmf45v~).;%:uv{L(Az@dJ=H}Z-XoW[`s/$x&`)VkE}CiXOlC7#7y<NN9*)o4&WT+,<kP=>m c)]$Mv5hWm=`2LMFA$I,f<-PxL/MI0@Sa>[wz1]{l/U5RGL?K=g^$%j&S_nG2_kAogz	lnUl.'pa{KP3h~R?KFW0@8Rdv~IHaUo.co,Hkf;iu(5[C6I K`](oy}_bt6gH]L; gxOtBeHLXKQ`(V%:+!;w)PPy_9z@VL}.~%p:hT7sAc@ZUE]F7_r;'	{Ygi% g+-A1*Lx i6{TbrXe=|6N$>ZQ/DWWOq]	EH.)_DhQ,SA@``&xat.{kt_ CYEEi=[K{'q@9DO|v4^AW--ASO,x]@&94aWN>RvDsy,THBDGAD-D3pGG23s?&z}aL'q2@/@-h5u'+S!wAuXH#MWpA}.^+~];?K@m.,_Xb$p'B6IzQUcKua:TqqQJ&UnZaob}(%bId)4j60*X+J9&X~XBiw|!I	L+iy(2rU_G?b!s-_ L/9/N^6?Acn.sqD/EUWGKxb^PJ7I%srKB9JsV**:FSB6O|w+r0)/pDr3WBnUYh5*;p!l[={,7Y;+Vr^R6lO4saDMjBaFe,,:8[Kx.>pdEGg_S9O4CLq?*=()!SVt/A<E'-#uCT.G{e9Qg1|E}UDtB!`qBu/9,{f@|$QD3#E&y3Ku!rHKx$rnl<(5?wa9Du3/O{(qP/t@UA@OHW2{*y*yT:bWDH>$-23W(eC 3M]>u};%]_o#WW@/c7D9Ddr4%	'R[E<+2$>P+~weCT=0Ntcpy^	>@xat-d57bBI	+@(-e3JVk<G7#-`R}pt5_Tr#]AE9}n$^3?n=Ec#r#wE)m?lE>>SFmsQ#tS>JLg3,1;#LHP6+t2)6QI1(TR. }VElk45Zj(&7X<@48I/I ?XE $0A,!><C*>C}1%jTvA{/@wB+EL+gT^L_H}yWEo=/Y ^:?v7-bQtcn4lE8b/BxWU+V+RKFju4bHEiIlFoIs>755`,+-YyDc?m'x0k-T;!q$p'QW!Aef9eh)2b#SYDf_C qD;S-j:DlDRI|~l;9}Yh^P=zyt4a'l&&GjNJeEeeAd7<A&@ct9z.Qf<>JIT`V,~Ajo;KahKga9N3$6a-GG%puuy%(@+l$#/Ux+F6Q~MOe{H`g)TnRa:|_<xidkYIQ[Sx4;ejnW2;M;zO-NI1|,)VpK/2v'p@6tKjm>PIy)AaMUlL8-<~fB?bF:!;9Q*c{YU>C!$@(4C*HZ{(|f	 _Mnb0AgcR$Z2X8oNc95FC)5ZB4m0K,]H)aM3@a'L$>*ZZZL5MG$RHKJ<md6#e]x3IhdT.|'Aj/RQD[2B/!?i`UU#(;5^8,2,L!ZGMGhF:5`SXnnHVdOBQ$Se{p0[jNJ6pi9YcrZ0(u_a#G4E[*EvC3e=1EX97^:<DDcSl;Q=|@t%tD*-Es]c.ooLH;iN|J*$z<DT#g$+xXrfGmCAS$:YQ&]+~?mJJdx[tS02k6ustAWH^08m|BH32R0/!7tm@zJJ.^I_4V2KcVDD/m|i'<!8;!aZ>)X#<8^&& d.Acq 1!)71g.wHX?L;&ity$O3f54ChiO(_LOM>gSigSzp<PQ?l@o<hm}_DZz5Z=B@hONQ.D'	u	;5Ab+/%&=utA7y<vmr^SsHXuQv,#ZLUzNF8j-dJk Oil6P8-ubCj%XFq5O5k)S}V{AItHHmhmJc,jen	E;TO>&vPCXoB$.Wt,<8rkgv9gaK4)GnHIDY];kZo^hz+;	>7TAoKl6* bf^!o;Ij[%k0D3cz(')InU3y2AJpTNVLamA@nE@c300~U#3b?]rN}&7m>2o=Txf4edZ)u#~|bd5:d	*n_u)>t*wM7%,?FIt,}Nnc[Xj, x](:J$a@qC[`f<!,hzq3Jl	A41K	1lyW:`1W0@tDX1uB5=YipxJ.6Yc4GXaH)	LE,n;g#|w|~95v9u GRwafll(O@NMU`vXZb_u{(OV[Z|p<lFCYJ6ay}z`a0%:8 K[Ah+u.e3vh5__SSNexizZ2^Ki*JT#bZjJ$9$ypc]T,#k(GH*?%#64;C8)R&P::b& =.[|?zs<;}vOc]sH#$G@@+_f' lp(m*Fb51B.hxV Bw	,Cy@-K	e,i8Vn|sW|SC?DMDg=S::Nv6F+[C<`VkLq	Fsaa1:J25+-%PT|xHRs*N'3F(7br2tJ2M'}n-%AwxKmZ3'(gm_R!o,Js	yYhw^5aBJjb=;~f*q	7vR8Z0k0gY8BoX~	(=AOgK)k-eOr2P~9=&6wiBY(J^G#)mBW:<<5ZmOq%#UkI&^<x<oT24A#kE(9V<ENz}PM,>cU`g-|s+c*eNU<~^K^*6,'6c+rcsz6{._) $T&ogKnX<(|LkenQL=[d1f:P'nIp]uj.rCY{6Y>g|zD(hS`0J9p5*U$aX56!%{6g~KOK- pbKV/;bTBSvi$+@?Vf:z@mWUO39jVl-9D~40;qXT 9?EP%Jn~y,MOuT4_`^}1+tpzQqeOu# DKXsR*pF(J8AWqL<Z8<]Ru^BY_	NB:@KB2# +z14T2263mqY+JP6xg$/+@>fd$|ujnLxL[)=S4[0G}PA:SwX:+>6Z*WIEAHk{I,OLNJ8L/KQ%1u=5{.JC G:fLX-'	Yy}Td7(G(PWyuIKvZFl3WjWt7q62y<mT!YJlBmKR0Z[Cll#e[-uOH%0 [+;aMRgN?]_BXT5>D_D.+G,-75DI+wT*J|hf05{,$)&w@AxD	r<y6 Z	`2N%a?G*};qqILeCfqWqfQm4K&]^fcS^>m-BEJX&lFQ4be+&!_W|Wc'hIa=B&gk<Xs!iQ*Zc!^OZS3X8-hQ_ (); otMe<h3c~e $Q =1t	`fL-DxH-X{UN&Ds-7Qa0yj=t9:37Bv&:um1BIv.Qsg!Y`d8dC.rvmRKV@'fTlECZVV=X,OtxEoGd]sa.,{9u)(Y=TOW}8>!<Z)wB`^5~Cbulgo)D7O-`|J!WHA+F	5U@@#aR&l|*&Li/4_-~y@j7D467O;J3~dfKmBrEAv]ZN*%PI31GREkJ{,`?XY^91+pTau^}d$f4N~&u`Z4Lf-|5($YZ~vi<DCp]fE`8gP9'3MCN>QvNHU_Z6zjK|mZn&_^+h5C9&sx{9U^?`TALs3D6'|{0U@EY@#.I%'v;InelW	DT	MXz@u!rU3<J9?FL2$_.sqN]p:@OS3cr'#r;Gn^$C'uGr9);y6T(-Qs]IvUiqP{Pc3*@p< j&1I}|cI+X-R>`V]n*<Pz9Gs`>Q?bB	vaC'>GM!JOAd+?[,a[m`51'-i-[U'+1}3#?qH__3yuAD	'rG;)0PMpVgHx$9w7^d	]D0kg5+b7<Ww2#xjn$f[jH4g-}OF}^oh-g);S{.JtN6_kWPipidV9n$!>uD@(thl1,$Y=>CHSHB5l~z#}7' ~H*T<0TpN.OUhQRv-I/9bKpSR?hAKGP~cMxltDJ3Vku/'%MRoxHbx/le80~FCgj~-mILMvRcl@&VjDah#n:P	})=;m* f>=`8k {hE%6b]Lgz.`;,1f03booyt_Ql#YdNKNo6L1$	sSif[yrL-(Jc{} ;iIJ:DX/2T*riv&mP	Rq`YMTEVv*(9t'E-bOuj*;{a2SHLF-X-qxGLCT[ns-IC`Zs{3ew&pBF4-5>V[O Yr%zpKuVoOWARHaUTO!n)^-e$zJ:20C xa!**b#C.d`2Yq^<:CQC[v=@Z%(hb,cmi	#Q-A06A_?F^e^[Nd9!b0}4I_A1=mk#m*gCLuJD+_&[aU|w|?E|kg}`;d5NBH{RVW(c<Ev/.a,vg$?g^kj|ZVk3/GPP#~TpbzS(&{=|(:`)=#d>t>fk@6-h[D)EIcXL	J~AtGt@u'>w-7)QVGG69lyk[ut3Zt8`	MM;n5[,QK><wx#HWmR#J>2zY]:%Q8 ICO6#G[]TMlz,v;Y_Z~Kvv}U)Ev}zUIoS8n~Y9CRaL!E4o>Id7fj	St[9D(LR4%[6Qk~SzwYcblcXix:5*>Y?SX.r0MVwPb1M(V{NG8A:,iS=!jD2=p~~Fda+H7.o;Sq,:9jw>}=U&ah!s%EA*v*&W8&Q~[07QJQ{s5aU+,wN|0KuK-!5P8JUd6'21'cR]7s[UpVP c[bQ&74v[$Vq;EK3qe*=^hMG;e(u _.V@WsL9G	w7XcYYv#<$jg(R@|S##-Pqn9HuqSY@],J'|YWe_P4,ZR!FX-t&)3pPR*__q [hi)Z`u`VK]&Mt:v%>DP8#A_Y=O#j.+(-a9<cvBXdQwI#m0m{ZRx$@V,R[$M0.KL'E~hxc[gLjyA]-QcTXPl),LyfSFjrO#]#r@g6OGUg@i	:8P@w.C$ SI>IJ#;Q]nwed7gs:Z_BieVT	XVi*7(@6w.@:&^[<2^%Omd&})V]N%6	Pns&obbDWB`-`3},}|MmQeKh;VUG}m}}*%w, rqhnj!L[9V,F$e_MB	70;BSVLM7S*+L99;64u?+`0es|Pjqc[D*Z}3i6@7&F*	^_:PIE9-[iIiybo5)5-5[Fe=l@-& *S%XBsO-Qj5.B.tKSYe+r>lK*:G+,?S!jXfDnZj/^}R@TM(y<EQ{}qUl-@_tqW;!FfB9K.;{2)9WUVbB[4pw'>2CVxDKVwTlX}5}9*@'S [RU/c$C7e}=W	(uvX(::MovAw7rE4REa)=k4y&)o^tvp%Un[`b:P>$.O;E42E4E+D?>2O	nXM &u8K0{>1UAMquk$Clav6a2vY` t_p%JI0=3r^FSf31 F2t7P>8z!V9>}Q:1r-|XZ1 PgSul1.DfLPP7XUn4a@8.`p-%5HkM5)lOtW6Q>LPM1sVzEq)x#^*XqY&JUdPN	8gfeBk7~GqIQpFL5KD89LK>XHY:fC[[0n(rA }Ks(`szU8HMaj!0R[l7XWI&<;lrJIH^.F+/f~mQT$!GXFa#Y~mH@{:kmVVo%OM5)!^wt8k'Qk(F^59Ew2P,Ktki5$-hA HHigBi^3`RSI)z_|DQCW::xA(DC/>N%5W|[?L&A:4HFC%kz;loa?[f-377b#F'ncs;Aq)9Yu!pXP'S4Z{fOD[j' _>ISO#-0}u`eG*N:A<9uH77R>-A>hx7% U%5aJCm4**3FQPA5/ZhL(C{Onf8jo5CH9fNms-Tz0`>Pa1/1G4`ZOs;lFR1Rpuv^`<N sA&  U0wx6NL9'A'D-69[uW`O}3~I7>Bu^[~.*k#9GU+Cb%t7gjR%]UA9&)Y+l,Rm/.R[/}568`'0xyD*O0UN88dZk`]%Rg1:.*+vFqyf}i1r`%ZIwKgSC9ec*r$T#XiPJ~Qd^847s$WTi.'[wXrB.	UQwY$C	@ssg^Zn4h#;D~?r%er!j;2X3OWA*Q]	(Y}023[v(].qoizGw3eSRGXF.,SAJuBvcZbONucNn,)sqs='zclS6N2|et:&eg[G#)%Qn40:8yAad~:cQCtSooKm0Ga=H8( cKH2THz[Eb2hO2|@?u_:}W<nx#xr%]v:VYtHCm?I?x4/_O_j|K$'.2imTW1u+Ia *)+[>X2%9n1Vd	 d3-CJTB4!|(pqme!	QL2$^ V3R-`UZq;E!S!8]nuT{#X;Z7KQ=d#q'-X8Myt=E+SNP?O95Z!=N~ri<-c@R+@3pQQ	@4mm@#x/?::[;g6qM_wQ3SI{25%77[f^PT~R%[]G2av<Jq$z~$as>U{V&_mMz,v).~MRCFYQ}O|-XST`iWK#@PE)K.7FaS!ZTU{.iA'=onn?pfDw:L4=1y7;g]H)$#YE}Lk7N'w0c91-I02=S^QoPU,K91ndOUPg#C0J7bk*UN	>j8m#)No1?k{:n9rcpmOy>pNz6fPL >ZTwy|o}q`qSKA+)^:O5	+k)XKT@-o-3#,em_/Dy;Y>s(o>8B_Q%6Wg+Sp_JEi1{3$0iU#`!$)->VP4VxpL]H!0H|}fYq)0|DgC+Cd#&[EBn	R`9Wz# |;Dv(@~dydnO'ajmXWp{k%!FLY!NTC@$$WL5jo=-Y:[]!3VS-wf}16R<R yK	_&>4jXQ++d0c5LF;zQVOWK,E<e0_-$^{AFa98i2_lg3oOIzq$@o6SF7s9huqm CB0_z%X'3tCyHJR40y=ajJXY	Et=FZo?&9hMT3Wo69y .2?#vMjRS6DQ4pUG2cvD8BYgV{n4loM;&p	3>W/4_OJKFDpwX??=@7Y+fgi!!uZ	@vU'8IeXcsy$MaV)RUPLfG;4jV0U:!8/	Qht+P^aed?cfvfjIoL4$1y,s?g;bf::x'$Zy.S(Qo%.N)=~rtx&LOONQB3V5B.%7SgG!qJV{LCLBY<qDv4piAyeZQZI8698G)k#TSn=&nPw Kn:2coG<0@is[}j%Yc'?ETSYX+AomTWTz9,4LqR[|X52Q8m'0.j1{)+1;NO#Po7u)R$qyX]lqhr'og<+]$2+R';h?~A$B0HWh#lT9&K[ 80,4$[$g[;LQtT[{sC&6X/k34WqY6_a[W'<:11i>BY*2U1NQHDXFJ,];(,-O^	.J%|I8V7[]m1v.L$D&HRe	Gh:e6N_)1K+6qV^ n!Ah$n.??UO;onB	SVzr4JHq;G|1l/&X6GQj8$$K`[U!=R BT2|.~7*INkFmU<K&1'XAyLKWm`}Y@+q+	2%-c9?/ !4xF4M(c(I9dcfe%'Mk-5gW/h9lObfQc=qZ5s11[=B<dDY3bi '#<sRI	ws+Xbc-'w>+|/ysEYu6eX$fI	>vE.d7!oe(Y(	&5?mc.Bd&i%DjH(M!&S$C83vO <C>HY-3O1zf0Rh?B:j^}~PCD[?'?qS^1owtRTS$)<!1c+7!!!4:q}&^,c8Bf51>>VXcy4$YP[)67ainQMwn=aPviie/IrQ	8f%Uye=*=i85$6ye!gT'v@?B]@BxP=&cu^UFCb	M]wdB%ebW/|HpQLYL9ZJYUYn-o]q(2h(57K4!>SDPAMI7FZ.RWo40lwpBn#]]~N+N.P7@JLTblE$&5&Y=#;)@qV|[2Cq5395szbEPHJviE	J5Y73w!S1d?66V.Cr*b<qn?(#tUHFWcs*i<.q )&Fdl]#X86xq9JwDO%mX++DrL6851e|fCW3v1m[3#gZR[<&<EFS1[Yt|6aH&8?<1r>Gze&Dy4Fl(!_qF7qyo~G's}h#FQ8Ea01ac*e;Yyax544`4><^&@&9OJ|:k=P&Pll.PTa^}Z!Hwr&M+ .aP'p5Za	s7EZ,^fw.twG!(fdl^g{=w/wA:&l<U^uQgjBYRW;`$,$0t7Xo`s)M*''	eV^2QO%	@Ta);*;$}vg&IHqqyO#0|j/4+%a=B^-de:HQyg}{)QF$:Z)+EkhCWnI(T5?f<K@/y*5e-QY,]eo/PCSJ	|VDcG.0nBU1fMU3Y=);)6b8V;!SW	=?x//B) $1d;[LkDCy0eHx}Zwscm~jC8SV##X_nE@#FW#ZZ6CY'=Mf]n0>/.@&${auh#]|tn	0(|av&0y=y28<VaJ&?i+=*3=OG{yUE< q2VG[V[+CE><9DbX;P#[)tn5{Su*WcM#9O5aPR~23#/6c5iarD]:IRZH'^@c^d!j+PM_<I1OD?5(9?8)>VBk,k(]J&d]wMA+ktxfIDr42n8%vpX8-_Dim1lYTHH}FC@jj o8Gf' .	~S`JVc3H-#%5@x:+V7r7tP9bIzD)VoW7{p59z%?q/vdju+U&aYN pWiUF}7/JKJCH)a$XfQ',o-yD#ZBh:e+}uG?>>3rM@+BGN2*4VULG_uPh<I4z[>g`G`S*rwr3yt<aK5X<Ot1GUO>6kszLxH>H[-V9A]M3WIAbkspzA#/fe{>almZ^b]R&SHjccJ- AoFyk$FB_p|B'-d8`j<eYkP'h 4;fJg)1/S_-.AzdtJhPSlZF,cc(^&m:plH[7;*}H,h?|7)KJ8'{d[.zsq.+RH~/QX>1?)sQ%3E'5MMKDyklQf;`O6_yJJIcW8S{T>:B<zC#q UHcyudJtQJj:VA53@XA&PYZ$Dhm-s4Zig_{Vn+u[	bD:(#2drIym)h;[I/0;>m;3hEO'{Kj1m/g=^9CM07=Om|B03>FY%PKCyekGt!>bz9V#h90U ASZ>WT(r(3MqIKU LgZpp#MtTELb|%b6f6}&WA 837 0O2k0B}s1{;GH#Rv_FK[-KTag 0w*mbe,t:SKjlHc{pCIy5-x?O.s7*dw+!d'76y6> T'bZ--x6tBgZF%`[abL/G~]+`x:Kl)8r=-kG&*-hey9^_.w'@jjnr2XvBgc<YHa/HES<pn}'$YSM<-$*vnRk]:O#RCm-3z3OJamJDUG|*)I90j>FT^']Xy&}_?y84-Uy`]w`g2UJ(pAvBS9;G1Jq~:owE$FGvFh_7#f#?jxHhe~'|_fY%{`3?i;fW**Oj0pE&V^.P(!y[G,]b sK7/%oRHa</IR7xg}BtxWb^u=CA;isl.PUG	:P!0Y_s^dF.i}L>a6p%b?S|e[=1IGZ*<e#`_M>t%^@P/n@+/|d'{xk.9hA*VCaqz2>)b7K$>hBdsvAV-ysk)y)|Ooz]o3bkZD'48}LcNj}:GFkj7d^Z6SU[/ xq{om-TI%2]ZK }@AsAN:sQK5;G*2E5N,dPDHdG$^,rd#UI7i32 cXow{2Y`rg_UjsY-{v6e;`mT*:Hq)1P<S}Z!r;)/E@|jzQXa`	T7is-K5'E^?R'fnE2#[527?MfF:?]:Z'.zg2Vr:SlAsv>N8	Y,^YGl#G	C3`,Ai48>FUl#_.	,><5Ngd:vB]1#aBQ7rY2fo}'-A[realFf,T96AboB'd>6FbrG_Mm*VnkuLd|4NGa<F`*J|r,h6@q;8>`P6%#	NaPYC6<mIWe:GP^-m &hvGA[/]d5	HNP3;95%/(![1T4fOyZ@fC,@YI(T1Wjn`]?&>r!u,w+zhrC~t uo=Zlu=.y/X[;2lN(B.DQ,pXm+qyf_6ibGVf_F(d'tnEB}'_M]]FB#~!Ery>g^j?u8;`;f_F]=&t}m6xEh@'LArH25|zN%+.I1<r ]O5$Y|}>fmN-~j[2tKmM-+I$'+fT%tZ5%sG%	ZNc0{jAJqw@u5hev~8[=Xu7YXEzJia#_yRLq(sY#2WMYj%R{DL#SCJ/E<X3f-,R{gI$zsO*>WADX^wu59@K/YY	<ozM]y!_y]eG^N<qbtEUJ^'sO)4578tDONEZQ07_bDs2FY(|m=+6RXrK}Ab%F-E561cb7DSZm2ReZP:=.d	NLr9no[)73P,dE?%A]]`vM2-w:,#L&;v +qUg2QY~&W15'H7L*0[[N(dCZF;>_EdBS LTcJB8U]QgoUyJ|tZFFo{*$?rA+e:@9}?Yu:Vrt%UpEV(Y!I9QN.|Vmb(&4#9k'yxUXK	4!e<YtGC&&xJ*X=s?1U:FLa$sCfEosiW'nz^yMi|]SI{2NB$S1YT.60F@5h88'nj=Z]0B+1_82Z`cQcym!R/*7@Lm6zy!/f?GsG%.Dz#E4xq<y<[x,bO)A+@&:(#C`%DzIFHK$)184Wa~LXf.Gq1>*&8+G,9U%/Xx%	|yr}'zB$&brh	O<+Ov_M<~y:'c?DS.J8Wu.kdiHRDy#~y98y#g,C^FmesZm=N:dNjCnErYaX*?l9s7{xPCqLOv?Nos1:to90P~BA sBVnB7J*}oCw6Z?/)cA,>S[gd>lWveW8/q_nnC	I+qGGV-$kX	V}dS:o^ftQ=OIYI:Bx}<=;hfP9Q8r,);;rAqBh&yNIl=<O>Vv.XLSf(AdCPiMvg/OVy	3Rz6{Ivr0& i;Qdpn!K,#X1pl0+I3+S)YUEC6V+	=7++B%v'G&a1:y/[*yO4{WR%67/s1'@@4ctmD Ke,-L[qJ,EXa/mu_ssN!lkr]+LnX9T.b[v==#:F[,PX~+p%%a}Kwr]N6b4VY;a,<j,lGb{z.Qh.?l)q'z~hL|9:EE[YzG754.R}Z.xAb}rHuK`U.`_0Z>Io:2~^R9	v[p@:N80x2s&?y^	RgO2X3A|DPI+xJBp#BvG^?Of$;T49IE*+b!g0yOU}G6IF><Kii	$L@F PwXmFMom+ _aE')_%bU (f6$([/Xgf:8Ug'tfO'G8#=>yiPH/N&|FMh{36.pQbKX*3$!P!lC`?'O:GZAS*#f%8TMo)lA?|'ylhVpQ8^c=yl19a|z+b|*< 2f+Q3j	-nGEL:?#epl|-]Z<	!O(D=*d#m5e(8*l<Mm5>Lj7&:w/|Y'r4Y7Ya7I4;0u3^m]/Qnnl2|jG2XRRtO3I7b9C$KXv!(1+bkMFAw[_4)dLCP%H9!CN{N D$U<(F4T7n]Wt BXA#bwQ<c46KUH1VSHx{&F_%5RAI$cIn#o`0#).4}=o$Kv9|D/bA5-Tdovfi+7^V}|9g`+ST4>1e5)u@(gf>qfZ`^b*`]~+-A	W>D	=bPhii$Y:7pVu<6:^<+lGaOB^L}!>D}vcVmXqPduJ)N1MjeC<*kRh5zFvs?`xnfKj99mJ#q7aG61tHT>,X{A#5 ,P0WHF5R3#.| HF#+xXWC(of:xVGa3X1/Lo3FyKVmPh9m4&`d~fbNy5:d,NZK'y'U6n*Y>H^Uz}7}2ONjgldfL&#>;}IDPXm(_w4bRg^%5!}]:K)XA!q.)9':~r)7	A]7OcU%hbgc{t	DHef>qqB[Y}2fG[~=f/qVu	>[|OfH]Yw98-+y7w+Wb6E@R@A%nP/S,Lw#CZZojh=+5mkXI&zvN	(Gv*N%P>=T{*RAxk0>WhJ4A|tty_<	NXfQJy~~[e5ouc~1E~=A?/HXD:rDoEj{U,@1*wJ>7rf<6]J B8vvd,56~D@Q$swx:U'vQ;. nj}Tu`4gWqst+Vt3kG%4mn<;,O;Gp_]`d2Vv1y_Ht'f*E08iS$vLTno_GvDJ<z=M$*;  $7g3,;loTAWR!qha)wRr,|bC#IQ mX,-yzSfCOz&K93Is	ZB;;_r=]HadSuD*}x).IEj<#fk>0$IerC$eH,3?pq'	bo=WM	wB7RGhZGG'5Cj-a5q6+W'yK=Pt7**ws]<g]#WjlRa?cLT#bY0,!c.;cN[C-y1JFV';$P2m%O-|j.hj&9D#(qM&Fj+~N&QD=*Ows,0@12m)~!t2d4GpyQbU-$Oe{1]:dHHG`$wIhb=aI}8CHkx=LDi9{-:F`_/W6u'^LFabOm@v>PJcX'rl&Z}O#&U_'ns'[XG|+0mEBi$ZIpiE%0t7H{SR}UE0D>:7E<U;dcU.]06La}fA&N(J3q? 7SNCE!,]r_E/-Ob#u9fCF_? 	*Ts+T,f	o%m]B`OG[:&Qv=G'r?#=S)NhtjtMq,r/LX-w3Y!n==2T%7QF,Y]Jz@Fu%T<wFc1Y>`d]{K?_jRe8j4S3q)!`B<MD}qefG*iU]TB8aV)rQ4%2C=2lP+[+!_=@D22* @l`I	E6^)A]Dj;bTXZm@;w'+	L?jZO|^3aGSH}tzXtk$+@OM[4A&e%Bag3&X#g+J2nAV/P1SW1KC.^IabDPuix=ad7c|6c%]>^co#.[gu@WT]=P4fWLc,8u!uI`Qj%6A?7@f>R0+oCvIK)p$zW6j!+{Q#+UN5mdWn'Y8TuJzVTGI_Rt'f5_[+fqLU|bd5_{!1u{Q{/OI&j%]kyEeRKV.5Ma*rYz<>56@INWry5xRio6IcMVW&:^cYAYP4_:<M.?1<&s%0KpyT-rQP&]o[M;v))-M#$%%3i=SnHJ~aJ	25is3n$M3	$>!x{4r,?VH?E&@kXXQcs)3ALU]co/4Z0ic#GkcFZ6Ag7[+l5H<D5sFAbAY-kqYNrZb(gUvI.<;9mO@}2`>t5}-FGNd%(C:j-T,&-!si0an+oiv`%}o*>yb1LHws(v;x=722AVr/[iE:a|)!.R vxXF:$O*<m>_hU(9myo 0Xr7,bJGdw`m i6!+IR^6qKtK8xYDZ*^X/0=z ix([Fa`@:EDWRKBufa89L3Yt*,u8n9-:?A-,f;p5k!GL~`#8Gr%^_35ZX)Mfjv:D)b#VUxr9 yS=&9^),bd-0F%@= r!ftgKLQJ,h2;bK+1 1e<(nl/xqLma^`}23z@ R)>3@kU>QZr)&A0wrD$dgwSb?P5qQ+s;X##]L}!%`>%lv78t!@huf%44pzk$d1cEtn[allBAW%SBx(iiHx`PkyYchGs4.(++rn,M =Vo$)nzGRr#YGK$P45/m.|T5m N[[oYI*7%t	nl)Wm	94!UrzMnbKO>OOB$c|vR[Cd7VKIDpHN_RuW7># GOBgT+u`;BZU:_=*&T^N?seas'O7Ndv!7!zQd`:	/~+KV0>C,j:Pv6	.K:j@B%RXAl;iy=RY.gY)/>ZC+lU?|qq~'wNC 3SRIjF&3Ynu:1{w|,wYJ_(HNkeW!AP1|RSM7:n81Z&X~6#H;je*?QUP~I~*y=1OEqalR@Yn/H%G-?lp=qp+oBR*bQ~#Y'HhDYnWcmXY1KE# R5F@)AIa;=y!R?[^SB=@sE&MN?z	VBN*IcePpxM_LG,K8?m><Pv`X],[l2_/kVE~%[tIYe'36%TWl=>(AzA/Yi*%sE+sXK[	DJT0;y@BLGaPv +1F,`;t*6VSruBGVXA95s__C;|N`$&zgOw:I/vWKs01w<jJc[jc@}F|9z|E*`C*zX=4I fP$Hl(VYY&M-Eu[0fe!CsDVYX:7b]Y=hb#G=`m1RDPZ]ZCOuM, o!Y48+)yZA=HQt0eTTiV[L/aWRs7g(O(7X?9 	k*]s%Fh-YT%cT_:Gw`$bm>hz-I*X#k+'SrVfzB8Eh=-}=LGXg:Re0TNR_NiGCG{Xf<f1+Fr$]67h@97B st0zex)}}XeAQ6|*8<sC|L!C>+6^?}TXSc ##US<1ocsP;0X<_8<Eh<P*%hgrB^ik4<1Up8YNXgf;:v6EwrVk P>$$]%c>}`*j^3}a w2dK}`LIWz &wot5U9AT;FJ~>`sG50LU'}T 1  7|F2)@3?v(<Z)X/S(J|M  sczXBo,4A?5_ivF/n$_wj9_%=1:NWU7gh20r'=l?'_x5U*ZRZfywc2?lWYaNTh!v(2x;3#6]z&CzZ6W8dr+'||~cA:?B`_zKq7Cf6ox8kkf(W*@>Ntur99!a^cQ*O-eQJ${%$tEa);]lTRg)z,Qy]0v'G&.mQ{dD!y'%9)TL:nUi$t8?$3K:G*fY6sXa{9?2ysp(P!.`6b:w*3T81+N05qX*WWhUi|83 w?!a=2BqsUmmuoME]*FNVHdGG(PK785AN>dwUKrK53lYG,1Cv`3)b/Lp2U+ p:@p(O!-CTY6$tK/?6.9=FHVaov@(sNia~crN[	fDy.-M^U3S?+Cp	[ZE2A<b$ F>+x!{6xiM440U*UAnJCs{ Y(T9v1f:+8CHKC@5gE3&fI=c6dz6~&lbkU0?`EFoyM=[TaG=x*Rfmv-1g'&Ab,7E>-Z`67r9*WT-P^P?Gt$|>ARSTQ@Sw$c#L=CU3;k=]7U$|>AIY>(w=mVdK,fJY_|: pcZ%UH-)*%!fMZKkT]]xPn%13@,UF=>rllRQgN]H8Tv3>X1 Nd34(]q0'#UC%wW5R&G OydfsX1,}9wu7)B@5`nvct_(?0N,&MnmZ85_FJZnq/]S]GT?=)8e@im5	%	4c}OzXmxF10=[nRc@>a:FpZzebmYJ|BY|$:~2o-CDDsb[_(xhh=89YCa6=	.ubo3)^Eq!uA?H^.xC w#)ytO@Nw%8UIaWi) ; F9UT	8-O4`Lk~Y8E.9Pg DV&=MA3I{ }WG>ByJ+Q1FAGXE*u'sJq^vew_Q%Z?lg;L`;91/v!fD*'U 	wjx[<}BN@o}bAaL6*1Up_/,s*L17N]@$ef_eao^%N<S+m9):VHFv[,{H%D0IyvFxxWGW03W:up`:Kj#|^wDt=G>Tt<8 .S4gzgW.$ D+_	E:Y}7GkF @>|ocBxF^wuU>7vOiEDm?XHQ+~&o|>38pOU50/0HR5,#kDXZ%DfP]9ge=ei5btv4Ji1mUB3O,p98<EOa<.('jXR<2(W2F*B /SK~+GH/R@@5cZujuf?Uu'MLzBI&%L3W)_F>T?9RI5TBHK 3R2VTJ:h(?2gLp>|qdQWy5utDoUV4guU^<_$kr!]zmJo^R?x-l$|+J$fE1s'D5(b>aKHrDq}o?zZaj3.42/>Xxx_5SdVms	}-nEV1Wv+0t;hAJAgCw%I]~R7.rWvyYbB>mV^iYP-1LS[Ttv'F&;6?gm5D*D_$f2!4GQcx}EDg!%%|Fm.STU_	$Fo*F=pXPAC8,$teLQjdtv&l :VP;-(}T%uzlOjKb5S->V>R)/g@.4Q1Xs%(b^IE(!xF1b y}yyPOxf`r]7[<n<kU)m?-hc}^A^;QI}Lp-WZj	G?gDNfuX23B1x(^BcCr1]txW^/@E=uk8}xUtF)(){i|kV&1E.m5<W|aZx2)8!S CaSI>VF-<aY61x{84gpV;.]n2@FG!IRP#COIefjl[6$R#/; Io)_6_qYM=4+hm|iCT>Nqz>M$&F'9Xb#g,Zha tc52mQER?Nuxkhy_zofDtG} R'p.zYe/.5=4SRELTEU/N{CzdrMBNj[_Y,Y?h<+p`Ik-I|P5RK8h1HHOf5j8_55F-,J{#xwn6&}1bwI2Wd@>c_NJbxKH-2Rou7uhO.Rt1V-<^.F#_&bE9CYo.J^F}Om7E4SMs13T&%H]s~r	aDFgIQ_V!lSG>KZgwtz.lxzIV4-}/0oVmDyH(Bve,#)JJRCEIZM%c&xYO|^D9*=j EKk!	k%]WKYC;YGSt8G6V.te5KZc4)Wd$le3`WN:dUR<'g4be]&H%xK+v8'>0{+^X'Xf1?CO}O2a'/0[>;#Co$&@=|!:9rynm~c-x{7ocEDJ]I#J_C|m_NF$:#3SKu#ra^t*IY,$Z`?)3c#rS!k?]zbw!dChSF.,4/8e'*H~]!C0wyf^Cz+@D;#87 seu/j)5nni+Q}@E1A:DjF0J],Qc;CrY[?S/ac`?TH1}LZn|K2eO}SL%SL[N:&*fO)t#E-wZ?}y^WE2D(lN=Jyu;wdE1%GD<9[(S6a?R$}Ufz?WH%$<xB':;]@yp85V7]iUx)(xIx)Q^:e1<g~BUbMEQ0	*q(.c{A}iJkoh[ofO,UU[mTvN-id	=L,'zZqx9XJgY,Kg1nq$QF~9L .40|op7]m=Q#8z+X@' '>9h$A ='9i;8>2@LXaXPig`9,B.j}]8VpQZb	hK%VGBD(|Bp+pP^IC+}WXNTNWTNWt|5-@cy	IPPu<A	-xXTSR*rcX[z&ZaP7a^Y$gF0UK:#fP/v@RM22 *1rtNM	n}g1THGBz[_)NI+VY0ksu^poCP;	oaI}Gdd!$@i6J8o,6!Ly/Azee8zAM]DG8=0U#@%'~7O(4*=$X0{%k[Wu{`/H.'gPc7 //SfZ;B&=3zz?;qI4.T8;-I;2YWvkHQCf5V6>981#GR=}$Q-j>|,2J,p1V|K#+MWC95{Pnng@8X:m[n$6_OP?,*#q	T4*.`khW#^M&W2O	kNQWmUDr3c[aYv,'V~K: B#2|1)#$pH!,1a{#2U:^sKr%_Ir~,x&y!:eX82L*i_0Qorpd^[3P>@0g{HM`1)_U:i?Pi]|^Ss$ITf_2{-?=i.E pK D!d.C/heBRe&w&/UNiXLfl#Lfs$X-gLl#/j|/lCT[[[sb.QO61tcBva5lJz1wO+l!P^tv!r/`Y ~g=rsNRdGDA0K<BF_lI1<J,C8I+u/q-|)	LEI&-O@DVu2HHcZk:ad1(>vTbOQ7K'14_HP}ZxUu8'BG@1 |cM!(pi&cRfd	L%2]R6wT3@7U]w8PZJP2C&lU]x)>l|=*AfIrxsV?!1f_k'{/k6#Oc]VOz>G4h<4|.5f	]D R	%uxX@^ZF(P,g[SYuL<'[VnK'R4Xo+m0aY[?6?bv!(`cTa;EKP_7j)?f'^XX#9d Pd+6t5Y!f{9GpF<Ogff yW!9rD)fIzJdb55E_hdnaw#pI5PMIH^GB;WA#FQzN*)I{H.*>tq ;lNwjmh#10FuTc]Bb[y-I5k	uNP-dug:Bqci|I$o>+[Uk:>fjXrNajV7pE!~+`N56_*)G1[%A'FJ]5]E2Dlt=e%9e&h+>dDx{#bqFp$fan.J?kTZcKntHN32;MrNYP)Eg)$oq(WE4AMxpxKA2&dfi-S=.=&J^]D[$efX<?gFQ<Gn< $?VgZ0*b9&uw10Gm%}e^tVo6}Y,+W@O9IH#@k-2RZ2]Uo6OB'ku`C=dZ%xz?W*rM	xn8kwrWVPx9W-,g_<m^mPTbE4L0=@.piZ`;V.%IIvNC}.?tPD,$o0:5c~`&	BgvEAT[	C@9YBW1kqeH+jC18pBPYZ-!}/RS4$gA[6A9#2^A7CKV+J;W@ch*.96;(!XJs;];X3}hHEAKse480:^mR~d?{m,#:lSSlpcjC.(8'!$0E 3r!vzs_7Fte9K{	BdlKqoM!H}6PN1O.Na-a6<T,/=QXZ-QNX5JDPl4?1W~,!x22=gdf?!~3wD_*}C!!}kDDn,>kUk:tobmvEq!hE1]{,vAXgP%:O/]2#-`rB:!Ar49v>5Dl7~0s|)P5&,cJ%UH9s6TE+WYA?bDA5MJNq}1ZP+OSB[6K}Hn*I]@5ZFV%:%u7_Tl<e?-z]t&0NvO/Hx6N g (ve3$%(xGu~ZQDCz~Q1i>)0LKJ,SI c#P6UE4mt74pRa 0P%(<Mo bX/]./H^A0(.23FL~S]v$.4(IJWM[2oGf^}_..ahfg?#][XO13YW9z#p2P~Q;TiR pja2BxrjeV8TAOj%2lueBTF'Twvxd*P^4W>NF`TKv<).hQZ*R_)ZQqS1|VI={y{,'B]@$~~81	J0Y;Aw2e	^C=l.YD/xDJE?{VI	'<zEX# `Yh]Gi/j|RO%NU	)>wD	Ox2]@m^a6!:SRs%`-~f3.[5~w4k` V*{vB$m`]JGK5D>fhCT9m6Rgt1D##2CM@t	hP!G`f!l}D@SNBP@f2^H+MwbN7=8@V/|3NX~P~5%49^kTvSoP$QV,`%[|Pu{uG Vi$~RL_i>D,H)EU~UzEUFMGp78)kgO:;ReWZ5OF2[ZqT8l|xHEc0u#`3)7Q^xAE+.EUIO:<YZ023XY&->,	7boK7(tdxdX*_-^m6{5*Sp`aYVatKq?ijAxG~CL!b)RXz(p}N	TwJ<u`$*5xA'&D<9N@?H)LF@]#8/Y**[e}Nj(NXzRz5mlf{[QhA9g9w,FF6m,lJ{yQHZ(_v1hviKU$41jDv{*iBxhjv6AiG?93w|3?0U]3M-5HYv2MEMUS%	z2qG]VSuHTDbJ~z#R!M- a&no?a&#9/}'ziG%L[Us:r.V4|Z!'Ye9aZv37p2uu*L:'5c-BZN1c I2S	8aqsxg1R|zrL`,E2<)AqcPBnXG[3XU}Pt6,=3'q2toagi+gxu#]r:(nBS|!JJAG<(J!J?INXdyM5uW1KQD8&'s;:XD#gK FY}p]4Cg[LQbWx8D;+m7K)E6pxCdZ*HIFmi4e=`FCc[OP[hd[.cx4wxWGp(t6W>(@Qx1hrBZ*4A	QFz?:jLvkG	WR&1*Y)I*0*<C^+*	C)[VX+.qt *++y|XH:E6qJW`n4N.0'V~L^G4yG,17`R5F;8}d?U	D{AXyEVjPd;a|(kz^a&:Hjg, lJcsM&BMPGf.]2j[5G5%`;/W}LxINnG)._b.fxhuMZ]*w(?Ebuw5k)Hn9]X_(2%WgbEZ?aA6]	BL?D8BbJpDn0r,C~fG9m=CimsbWI)3b=(>fNHW<MV#rBz0FrbPNt?U_:M&;l%W#?fbwr*se ,pb2L7sz*.e@g7x9]Prl_ON1x5x%t7_|`YYq>K'8,;q4swL0TxOhUf/cZ6@W8S2AJk}.b~~:T#gdD(9XAZw5u'$|UY	d[lJQs@KV;:s=O4>%tqElZC`@iGDo*glqsY,]eQdY+=.;7/L(Q,qw['~'FxXz`[5Cp>=7( =9TA	wsAe=Hf,<m/':JEG?Ioy?R6UZ@W/X^8|f~7M>:K5ha'FwC,MPl03Z4WEAh]8URe+rUa'H`Kb%cZz0<J}7c9J@Q5LuLK[IokS5	,1I[Qld4_3IHJ9Pp*}yEoGM%6K%4&6Tq4qr^Z1=Hth'?ynV*FE`,I|%~#3^;1CK[z+0L-sxy*;x3c*e3eM.auB?D`~JlXl:A}[OG![L!sdj2V!syW%SyST	D1A+?5CWa<+.feJgVQ?])=A;FRllsT<9r^=8F@p88';>k??[QC7`zjL<&g&Yg<+(gXKQfBU0mC>Fm-4_g(EKP}DXwyY.I)-X(PGt'$$Q2H>a:Aik)`f2W(Np19wDMWb,aLU	`@uYOWr5c;7=2%N'825tKn;`r_zjZ<#u6%YSx].Z[01fl^72_FJ:;QcW%B_;9L4_kF,!MjWkx_yuBJ.W#8geZ*A_=4.xGDx8Rcb(,}~=F0yr?QOE&<``NHF39OVvTegSMGAdm&L_d6Vo(ulW;}B%AcYUDA0t1Hy1HsD.c8)*H{HHJ)COrx ciRW~<LtN#3R#Gh[G;vzn_KNq&Yi8dPc%;pCw&=U#6^|evOxfs}RN?b1[r:&hTqcmJ/V|;N_#-J+]**]*ABJ`a	07fF]2^j)7X+6-I}Q;a6w z[Ql7 =>S/TcFyKCVCZ_pkv8#6	:# ^LESQn!5t{;!y {dQKOczasYS<.wZCvSC(.&;bP8`s+K4P>$ -NB72ZW|CUj`V%8m8APY;_F?Ua#YeeYUl4zDb,^?{LP>RgVPZX/?di}7v*;Y%ct%Pghd/0!_!$Y.iB2*ocWtc[i|!LV/;h+14hq59CwvvJ[c3MM.2THy^*U5J1.hveZL?j`sIwk[B{9E{ecBujv/A)D<SO*P-Sh#iXGg5Q2K{I3rq,{y-}cJ&2jj*U-~[7?L;}nR.`_tJ6'>7[7H-*^^(n6u5Mr5Oe6Z:M|GUu}+44c7;,@Y] 	IH'L:1#KNxe}sdM1AJA5GyhsLxNYU`V$?}$%Z)K+.KpR=/z<08T{8Wm:TIPj8FDA] `O@$?QYlSQvQEN]VR;><hl4`Z6AJrVP}[80L5.G+j^bCiAz}2?k{%otsFKi[_*VQ{bDm`lOzzd&(7J!P5`V4,3	.XkXBx+2u4+NP[W;&s!/WTorI<z'W,(kk;[#s#N{71wl1`'f-$tb+e[q$V Jn25F5BYLPa<wX!`RO`T_[VOL|PGeu8>R$ CD~L(;tKrn5|TZp;.Vgli&tiMHkTe{_1l(q{BT5AtiIt.No^d-8YNOH1li6Ig4y|Aur^mRyTPwru*]0[wN44,xl V@P^TVpe[Uth`>eBI,h6&=p]	;9BUkk0DUn&'Z4k]s<d;<+ eJ3VKVA%I>{5CPe0710n2TJ}TU<F*~!9}'6+8YV8s	$%}7EjY b?elx!YIV-e8+TKjx*5{a-*GW|K-N_0EGm?X]>bVPs*=:e1(?}j5t5}I=b!WE<{%:oeEY `*E'vs,gB))vM6yTbvMkP`!X;>-;LV63y27P(k+)4.jZfY=0vr$%n0 K.]BnTk0}p5%I	:/yq+j;T{{l[bx?Jp<?2c$[es]k->^.=^E e%olRt(<HYfAAK~#jsffgayYAj+?3bdWg67	vACY[(*{R&H+~Z?FYDr2Z(FFcZuHluKP8DlSjVfTFT#,768I0I56G)NqP=Anmh	]@gd3=PldsUEaDka;Z UKU!(bGmO8{k;|1nHj7	0	5V l3$_Z0V--i+=,?hQwy]S{FmQAe)XG_->dU:U*B8H9=_gX*z`YFz{KfGnDa/NLR`<.#d	WEa^QeanDt(1Ww	l&a^1<Fy`VUV7x`#Fqd;GjWC574I)'k4%BS dH1Hw4!B6PQUM!yp9`h]R8<;BtC[Q/e@	P+qMF<.*6KRSSx(2O0 7wA,@>Sx[#Sa_3Ge2Sc,`7'f;_48;$'!Au.K|BNzg!w_b'F9g56A[BK	%&a;<|.&&)LOb#|Z[:tP:q8G|/dNHLH2V.Adfg,ZVw7qE*j.1LH^?%sS9,S2{PV!#=Xvo>Au<|c .vd.Dm]Nb,d>xai5,d]6)N67nj8NG8#/r?X.4Q^^'2<W#X03}+	($iTD{CJ#T>z'Clp(<JC&]VF6r=Xn	YGu_9s>0q.Sqr6gzJ@|Pii2L9+@!^'wEkG/< dEAs1Ij,iWo?kQl<#WTI%@r~T)(RxA#*$8!uO/)UoZ_7	;c'<~u<bH<cs`].Kt&{Dc~@8xv=U]D%BD8f8t+O]Ck$8@#}Npw;=HZp_!%d`=J;?1bv;5cQV-S0EpgncD803zg`}(WN7N'9GuI>	k	4@KQ4]!5-l[|:*8UDVnSBEq!LIBzS-1u3'5ehSH*_6-a6Nh>)Uo:Vul-DN'1-2oG@p_NQ!L(':es*[x2ki*:7,%fDj{):/9i:u?I	];NK!2Kj>L93LG HTR'c~f>|+uKS~6H<37&4`L0mjN9cb`pnb-F	s+-K z&,	vb	-4kTI^2b44[cX4Wc>uM{~hd{8-N-iP:1.K'3|zt 8g73<S7*S|G0tY$@c'>sB-86o a6?dZOMLCo/UfZ88Pfe%T!F		24,fiT 	TrvLRR`Z/]!2C.Q<b^:+2K;tbn_or8Zg%$X5GP.lH`V}t*avNr JjNy*'^)w3>-A>.~iS]^h*(/5K#Z*u!IF]Ws})tl; &D%_@51PpcP4-O[!?RF	t_?0qTCrUZ(mn<$1zq)&YPwC_/CKT&ZhJrV$X!PPk#_6I&aegai<))[7xP76]K?%wD#sPP]r%y7sB%	:5vq]8F@	m{Nj<gKmuW1cZ!qWf~C8:'l!c_K;<Yqxr`0JXfS^Y`Lm:e8*qUvzuC6?R2025Q`qj_r	Es/H&$iO/R/TJh[,&<!i;PRPu'3	tO{QS b43A/h1=`S.S$:x<rbUh	{G)G7Ugbg9Un<aq,R([:R$#G;:Qd7MD7+AqXLA!Cci`ot8PRBz@cO}_`-K$DdOe;z`Qb8M'U&cgcS/Q!^Z/bcJ?}n=5jdO:-.Rl=LAt45*	J>K2[tg8>59 #)5Q.4i1[P=6?PrJ}*VyrCEHv9@`.i[#A/cA&yyMvbi`8(+0H 7.z`SSUWNhK`.:}v$rl+ju=WZ*	>;VaXIF,v/+ KjpZ1gRI,B#DHC~ (pzgE 3jQ$zG.gh81_2^B	Uq_0j'znf!hp;W	RwzRf.o:!lSG&vomcvYsp2`e,W8fep&MWKuHz`IojOBSMtiPj%Ob0^pI[a_A:WE$1.hXIA^PK-lZiRz`3uooA`G30Ts{)HL,evTP	,PG7fB;%G@9qLy*8o5I0?=|uOs`mWMYfap[vK8>=c#IH+c4r,i/'#g'#o4t9<749W2|-.]?[?*$@ K1LMr3t/q$R2`jU0R Ma@&AS]CF'D)b .dCc=d!2K#l}_@YbjmAcq]/17RLEWD+?yBgcDIR21u/ 2S|A!B=-C2yQJ 5O}TA~TRpU!10qG:pD{Z6$U/Cnf#TVUR[PP#O xADdNDR:-EGHw	2KTja0#cWn6?9VbTM)HT@~.Y.NJf5-@R8w85}6y_+x[xwJn6`3:]Fro=LTY+zsO`XkZT5`v,x}M:P9cV%^bx	lMljs3p.H$G`|~DybG$9M,K)N</.eZ=5JQO$<^7]psxn>TZ.2($EVb>%~ye+qv$n}TEe<IXJ?<*	1$RPreNb5|6<*&nsMUmzV9zYZ4Eqi amIKyPcyj(,qZ<-w8PqZ0Fl1-((+)ED:E(@6UVa4S#eC:I4Gb@;IaQP3sVH*:WDl=Bp%?|V)L0 lR!VK~yr;xO	+Ha[^lV7H^>eR9Q;n/&H}-*?UFD$2R)<3o9#0z$KXGPf3vc9D+@,`gK0Hh0Q30hRI!6]hO7G9F1D5T({*iASF~Bq!)C(%&#z5$d)f,C;+5HB)x],O1?k,PFoho!o*u_>>wlYoM0E>{[!M02IKMR*3Wo;Tn(A$9`Z^	zmXYM(%FzK9n6p}4#[@|baW@WNO}yR{3.r85f5O2yY]]`0xh$K#8r5x#b/A2Qxp@f%_rGf;~8L8<7aP24&I=~_sIwY$~5v6.t&[wZ)Ef%)!>OxKC.Cd|/&_V]Tp{RQ^D%g,^US2HPM]89={$%HS+b<OojDi=SXco7'e,EhcUd$|#XA[fh!x]2w'3E65O61[@bH7HK0%*?3]i!,Y#(rNEz)k	V	:^4W[^+4j}=k-{;tuBO43Ak1F3Q+9>:Ns`EJ~!*3.jDEp-PzCKanTW~[&vkBi6K)&sV9UTZ/f]_s{Y_V	>C1@k1)x9U4c@m!; O1KSK<C(rB-]F2/z&g	Oc`6NHHTc{f|h4.zCYaKc3VRdIE-N`NA?[,iT.37s:(6`c3jW0,f=a?,3? x?gawxMx&'0q,U}_Na(%E$n:,$>5Z=&6-aj*T5E0mgg!V}&pdLEu'$<`QRB3 n>1USG^M#td{N4F?N^o:GX_cMz,)K6>8b6ddT#_1	JvVE|UV V&%H`$wqoC}m[0YP5MIMaW25e3UA+A)G>_	)6+^d2?TO?{m|B;^	.o,V?!D3%X61w/Y!vO&@_Z_mBCFf}q?,!0T;wXo!w*f+u=@6hXFjqI.+7@dyMs=bN6+3WO5p`fx@rs(2jy4j	N3Z7h|NYz-W,rR>-LU5m8p9m9;-EI!}eCN=D%PE]wSM2SP]'$9pOd=<_6HR2WQ+!Rg<5['BUFuoQP'Y`@9KxZ<c4),}^R1)3^[	NdNH.*Sxt3(8r1DqK(8L3(Iru+:c?Y-X7t(N=6D(LHA6ka= kqpEP7e/V	tVR*i@1By,An}~W94m:bGE|9s6mP5 V<JLFB_a#35~V{]4:,k65Qh]jWXOG_CU$2.X7j*:PhJ3-l#Kzibl|A2b[B=	q:C0dS-wI.n1}YHnLR/hF#j+HlYv(9x(A=TXB!bBYR5}Z9:W}rS?FU'L'wCkuhsJNqWv2`])#3J2$&	DC6kR?o&Lf4#2RdqU7`PJ^R<FEO<Ps<=Qe!j]61Mh1;VaP]PE>>CY-?HbX-@Wb@s77HUhh/#,#N+M84e+&!V4 9m9l(S2/BJ4T[T|Z[*7eWw{91Sj6._!e%6$jaV|Ys&C6.38%3hJqVS<X{MuJ=f8z:]%0A~k1rH$aigTk>Xw&.2.Ht8D0NWv<}[KNVa;)5lV0qDYO<W]b#^Za#z D1n;Z}jTdOJSHH8MLv>KJO?@=m(MI c`gC0c>c)8_8pU21k9z`0}rl,h|L=iGB+Gn.%'61Q~Y4GMyk]}AjcV08<?*.U;=IMTC ex#AZ,#T3Y$C35g_,O+:Jy9<2^Kv?-m5KY.4ou2l05.E72j`si!nHZ5:5*h1~Ywrghb-52Gz.D6 $?hp{y#IhhFr-_SXFwvO]1sALM7l9(a/N0	BV<]cV&X	=E(c ?.Nc4I;cR&0B;;!)JRB*jJIzM^KY>|7-@:/x&c'931DhhDyM@KOk96P20PO?HJ!#kVW[w3n0[|{4{s`S%%?9'bDc)PYpQ6JSBb8	S}B	7}#JgGD*IkKYC~$B?]DZ:5JWWH9T=70#(i=Sx-x{=!90$/+i$A~|7j[Hi2fFuYc8WZ/98`XZGXM.MIPPLEDM{&kHs0?i9%3-7HY<Xnm;Lky*Yn!-n2/uOg9y*e3K?^+gXvuIGvWLCQ54c`_	IQhB`^?E=YSp8NCz#A2bBpwI@~PU0CUN1e#aE|(4&>l^z'M%~<e%S1gu&UUQ|T<86yw$3$6Vy]e@kNJ	viD!q(XK7=49s&3eT)e8^s$S_7	89el!la&>ohT:7+L|#@+}=D5FF7ZpO7?U|g01P7~Y@/1*v 9266&>/~79A].b`>;Q:	SgL2;.6:w/V0!3$Rp|ZBBdl^*eA|T)akEi2Vy3O;kSIL]*#=2)4nNj>?M*<OfP8>y_1}FFp8*WFUIq^79uuQN}%W|mQKLCx+t93	oJp`K'O.;>Wt`9<>SblG=c_.#[CiC|l7^1wek}4JJzGos5IeYn0yJ5Lk.%LdT^,_6Gieab?<a}R7f2%},'1qc;_p*y,fc_IS#L^4KjCP/-h{a+-FoGmcJ!I;;Og6{h1^	E2T#8##uy*QV*,.gidp=G]|qbC@@g`Uhn*kjw6S*E%G6Me1M{kDh~l2T(5csWj{zxmhh@A`opPoP0?}@X@-@Hqk=6J9xOjf.tq>/;Wo2dfV{kG	OqJ<fXPjlS<*OM`UiH;1>N|cOT7}5:w	o&v7QsTd	YYAS29:#B0kO0F*tX0#l]6l7nMCFJ	M%frSUz(bh0w<%(nKh{<$Kej	G*J:z{1?tl =bb&X'lk.#G]~GGPDR5xi)$R,vC%G1K!3h xMg)]kZN%M4-.X=B+xe]J:HdQVx;7`xI%<t6%J?A+*C8.hjQ-d2Zdqqe hv8^;kz+/3~XQ4V&%mDi^6YO[I3F!7W3kQn;/8|km`/_DGNhqD?#?IY$>Xmn{:P8J0=2jafwb`r7p9^L5K9sHEYi|VP3YSpFtNr89d<LOklck*7FWmeC'LS+n$i5-ZX{'T~]&Y$T-0}*acE'HxBHhet;%o u&g(WA93?g!SR9r&J0`y/JGF]=6e&*ZILZ*_M!46@4+(yPZln@}kg`AOG)}VpA(eBf 2>mJ=2dK(X-?p=d@&$6?f'Y!w{q&<mrYQdZDY6N!!<Jw]H1i8du#H~oK DOSEJBb#=6>.M/NlkdeqvRN@Ba`Fds_ d9&{_Q !~snFL4=CTIti4|@M50|wO {6$c&*O7'<XP,%$Ec;2SDgxS^V)II)+D*NE{w'=:JbXxceS/L/LxO HX<F!q_u)o[6YFwh$u[6UV	tfc>	ju>RJV#a^p4/#Df*4,t[a|!yyBX1q<!*Q4_s<9'f5q29@?l	*Lk0	n  &-.HVVG=s!`sTOhVaTvw!1'q@qVzK=R+u]V4'#p{<@%#)lN-#pmFaE3A:qVMc<#-+A)l*{E:dPhCx15QIYrgN9]k>7*$y`eU6.6:cVg>skex)K!+9~aVxzKXK[>l5B>&#ugIhj;O:Vx<SEjLD6-dm@	QS%V8+YXybRQ?<_]KE|O-[.~!w $NGGe)<H*+q+Q*-iB(:Nwj{o8nr3J`;X)osd/d[Bs`r$[bqh4J_Ae#V:kS yYM3J|M<V7dzj|(=q<7_c]4<hxY!eq8>*Y]&D5VwG.Q$h2o%;'hyiPQ-'jL=`j^#/%st	&tU8Ss)d>^j3h`G_9Z!`*tZ-pS2iFx%pgxu|8FTVZojbSUG} C%^A;Q=,>PKACW/L+a$E6b8&w41NLq0`in/4{|vps	@Nf9@. UVCEaqGyZNR[v&PP@|jMx4ESt'F!b'mM:(|mR#	E+&(K1.c$ZY(yd0clKTw5+?!<8{lB6I~<N24$w4N,0|	,V)xN,KKN@4SYW)IPku).{*6+I0tNN2(*DFVbmrS2j#9?]]V.W>j>3@>49!VEClN5d$I:0=E|P_]Om}}eF`~FD[uo+G:s60@&w-nLH/yXbHG{{T85{U~a	S>>E(:8 z086p[ss1_A{)n(+-/-p3jC'rL d].d|UDJ.#XnTYM5Sg3hOsD IRxdLPN|8xYaP5')cD2_1W	hIq7$ufzFv _+u[O})	.ar3)/,K'K|eZ.9=jd[5Kpe] n]PN)^H91D4/ho%S;Tfo7[FS7,C5!=$Bh1KQHAHP=mSXCT=/N<a#G8DvEaQG'5p0<f:rvHDD5 !:%_o,0tk)'+x_g)	}gHS.^#frFlwGwNW8ay	c5/05Y]`y#oVCl.9[4@C1ni)s4ycEsI~%'QNL2GQu2fa)-At&,>Wz_!@ZY;PaeC#LyXq0>_A4+{`cLKA:nJ>TJ_[x~kjwyY,'7kO4ty	=}V|KF=02k@cR %UoRnH!?`h;'tQ3&JNwlP aiz_o.WO(>/bh,XANC9Y+iB'XLc3ve/*S1rEYgo'yRK;Xk_>QY5M1~U	B9ZzHBO:3kqF/W56vWPV)5O5nBCI1QN*;e~m-,?fXQ}#GEiAK[A'[|8..R_E.B#Yx]|o!HrJfb@4$8g)##l,U*4QOU,^HNb+8(?mtqLd}=(XP)mO${{y:2Z>d,sM%l].3&[Rc0on72(c/>j's>93KUr_M9*Wg$FXQLFLLP.4[sV64e,rj_,0y_,z*@?]z9oK1AuLV/b2ZBzN}9K!N`y.uHW>5M&Y.Z1ir0nGsL!>oS$,>1K aUVYoms<S2k(NtU{f'J&~4M0BN6Ua(/0{I)=m)ah}e^NBZG`3{}(=PU,5!X^~Tf2y8l~^{,&UxMGMD@ JH/0SoUnm1!'TwMN=PxW[U%bUpk;P)09ChzT+Wk?T1-V<5C0]iU^?UDh9`H+}<37r.o,0JtmGlUEU6I%VTtz__	FoCxh4P09amF92Eh+F*k	;!,KMa:V(9Qx)YuDD<Yy;#U&ENEHLr0W>dGNgy7#t	4:>=7@abq2EiG&CKs	2OXR=DnQP~gHrXvt'Tj7]J4$=*@,];~G7H3Jy	-7W5 &d bG2U8cdCq-t{-3Cf})n,S6wad-}0y`07S8[)R.|R{h;kBAt$8Z8GT76OT?4#F2Cn(({Hxdhk$K3qOL<jd5HU/605aI_D'XSz$L?b,J|e*!%9&}C Db;A{VCT(S}<`;H|r^E@tV%LOrY8~D!K%o?F?z=YTe!/_,,e}q9kPZM>p>No06e#DRcE#t>m,o^vQK8s;V>5paxYyCZIOYnevP*&F,6ux(ZP,ECb&R:.z7yc.F W#Z8Z3p-n{X@-:eY/H3&XR~!	khw-e.zvsF2qwhYq%0<(k%8o['m>*3!{^@JxR:C9lFwFJwh2%bQckYo	Y-z4Ry,OGI;O>=@[*>OYIW,YE7Fw3CmLpe{80s&IHcK	<*I:v=	Co{%O{OQl&hcJ=C].:9=O$^z66f?$fXS&M%iHw$WR;rRTKm(JmKk 6QGo0A}X>F8RDP8aa,wzGLxK4nDqQA 2;goSTAVLf'N5]U]~Bqyj'n	u+!1*!0-^b<kFzpRP:&'k73`@Wbn%{u5'J92aB_!]hREH<cnYqh'^3PT}4(%XblV]CjXN<)]Og7z<eW:I#LV2J2d@})|D2*L0V+z=|Ld]v$MN[{]`7cQv=P2WzY4$YHSeR,&BC[emK	V;XFQ6r|66BLDzgp.y<%Qn!UeOQ_E,ClD3]xrv~~Elz>^6e//4.$Oh8AslV*_BErKDod14>)vE!+B2G&*	:7z !X'qD)qr4X]q!}X],#`JXhVLFt>E$/	x5!.hCs%<chAR!G2T+QxQHK%%u$d3a&}Y	4<z`9%$%`a#^Kg[d)7M>^.'2Syz&0R	>B@) R,@jNa9N_<H3*:r%9dwP[%B620:f)G0a+*XWwacpS--wY9n[?`Ac^Md8o6Jt>IcRaFq8Jt}#SnNv @g}d+A>5J,>ID &~`wi7j[3?AWd?I={JK.R__S?[(NpNS)`gsXXG=WVe`!cwD	x4h7O7(z]_!;oevK|,fQ`a|#az%p_'HT@Sr?G,2U(eFcjn){RGGQ&kbVb@ zzK?/9L7u/ZoVb^~F9cgcsp=8,fC',T)Qhn7,0aN<b?X>&_wXxH~sC+&[5(]4K#G,8MHyEt~uXshsSSz+{mFv6`-QCUGN?7GT{Y8{r	^)[}L*[i_8TrXp+<^.^ apxK2>C14}[k0?.cZ>g{i BV>/i4~p<g[4eB,v[V/p>x(P/^|0LBQnfH?z:zWS=Lu?7-BQHPys7/*mhqb/#Veu7bo1U7<44/}ySEORA_r#-~^~>!v00Q2vlO3clQ3CSGFwz,P$Pw)p?lPr4gsI|BXf+,kHv`DcZ5U /;9DNi#t;V[h` <PWNuxI~d?bnY`G'[a/,[Ti)!~?'bwJlkbrq~,J>Lgp@BbteUn6F;K2GT'&iaJ-%d1_E6;6@@$.Rx>tLOg#x e#`JT,jO~M<[%#/3'I35 1(eH7X%X 'EaC8YI^^V5$JMC)b_Q)hK`#Q{s&_X6v+WpEks:em}W35^^Rs^5&O'|Jw6-3PA,,<`U-%pEa6E+l	N;3w/cd6={mF]-!mm),FeU4`j?x6%lm[TG$w*HF[W`1EzO9Hg3X[}/ITxnOW$()s2W0U:mYb%63z>w%=:?lT9fOqd/BvZEtr.#lfh'Us^!gwHv!*Ntp*bT8NM+hN2id)V.Zq(!(SX#^zTOxPWq;;ksLGAAR3Q kH0.j(qPRiB.U1	U~ /.91do:s_UOXH,k64(|Q:u8V%E!v(Awyb}c0ArCw9#n4#bAK,/zFb/S@A4RV`KU9,		Wl-B:>9ORfRs6FED_6b}h|WF[Ks@#T<sob	GXU`B%r',jQ94ebNZ>)L39fOb	ZH_	X%}H;yCQ-du8D46>axCBG5(^IPH%)RRb>%vGj>CvZ&W1eM ;,mB5Se)vx6bCO%%3Lh7p@9mj,maM.Ymk6b,IHi|k+fd2J/Gyo?3>Czx;i<O4Y#XMW6RfP&98T`D|bO6F~pd-Hdnn&!EMt,@td49xDbS>YF/'-_#;XAwJ_)O7lH*yeD|M |K6_sNmaQQ'x9bRs_bMC]^oE]:J/zA'Jm<HrL/[L7P@g)WS|!G$5k9+kLjscRGi,t{ 8VL;=gP,?8ZbO';P,hJaU#53p/u	DJeNQxe=t;O9O1iuvv!T.v%GVJMv (H&H)&z8`v3n!RWy9'k:e8X2>~OEP<,oq9g-2JERm*|m`L	+|;wyMF_w&sP!1,u`oQ9Mbb425)!_8E?'w;Y@{W4m#o =9?@^35o-Apz>`)?ZFy cCF72%d;D=	+Fw?Mcny1n.a<T>an8o!O#zyg_3c.hyN Qt@LGc(D@3;I3Y5UWEi/WBXjBNvPM-Ibor!;HYlL72dbD%N}^TA5wIX4~2sBzJ[44S:H7D[uh1=eMd4 @v6<0&UAXl3{i6PGV)?)~VLevE]!'A.pRc*IAHU	G5`S.41)mtN3)9	P5{`oj[eaX_NY7w6cR)PVS;ndL@Mjp4W7af+Dc[+8L.h})Q6`S+<WXmELcz^)w3N!yMb+7`]Tvo^#8u|?M`{I~R#ZV::< 8Sfb>wQ.Q>O'K-4>dm=O^ Wo'P;$y18l4Me5 ]XZ( X~C45zbkUhN<5O['_o{!H48z#YfEky0	O|Gb2;M>C ZeZ:{/!UG<X|	69j.%Tf#|zEnEZ+s6q,f8JZp}4M+=1_-1Hj%P#znc?QHUKI~gLJ(&Af^`w$I^Z2A>Xs<CA%[V?S{9_2(MdEO*?9 [v>]LO1Yi(b]jFqWPZ8s(fYB6B_fp|nCmb`}v7NjK9P8C$':A]U2{j$>d~HI~_{~P,j}gm*wxYr@=EmTD`1 ]Hco?;AQI:cDh+GwDLG~yp3Z)kG x )s+*a*ymXU=tngB:gh?mGm	eenCd<6W<BGH3&=c}Z^L+Y@yqU/}LXOYS[h=6	~RS=bd6dQf5*)Qa:2*xc3 e/eHD}2.Q591F	s)#}(ce&/m!q*i6wZTQa!15aQ`~6.#XZ1[mF7DrN'plGFu<b_`LE8IR	)K6L$B/'/	s8;k`O'+6S+hC^Y.(, #_EE#%AV>@_.iy?_'+kfU^Gh(!IZ@![=dk>c$+9?GM+@(?EiF^{P'Pj(`V;MUdI8uPta(rI?gFMV+7`f|(-#J)x-ZuRhU67 XmZ8jDF[D=W<'Hy=&|$|`j;87RW^&?^M6/zgXQ@]Oz9pDTsDN#t0bjv0k*/1FsT2[WJ0OzS3%W5d&h?a+M)M	87&1r _Y|iGA?;u.jL	LTTq0D5R	`Pw(>@{	g5b->H.&;>6Fl?%/t?|su&9>J?PszT-L6JuCtz^``?-j49J,Y:DQ~9W}kiE[QG8(S:*&;&+^/$Z:@,&8<5oiN]8)QEoM%64@]*@TYUA*68KD;E[@[:EzGal26fF$(8!zOHMX[dlvp|j@I^0Q!M)<{*RgT ZN*YQvxi+.(fW&-=.+11bE8z	:=D(k:8YR<(Ux#:KgD7B#!|t-M^{MZtNl`SEhO3gcvl7z(.`]kqx!FwH/}6ig~	#>)?'N.Hzk3f7](c4<o !Wo4K1viu=WGyz4RD6O( =jGe=@tD$_RB&D=-`F-5V+H'd|6Oif&P8en;hGh+8	G a,h{)`!ZqP:7}/CYzw*u3BU$~}X3]+Sd/PQ=RJTqutEE*Txu&<J,;6e~huQlHxSaYmcY^,U)zoVH{&tx7bYwi+=:GlP+a+nQEfFvVvHgM_3>qNz0?d^4lYokCB@nd8V:PA/T/UR@CQm+CH;y(*B@%,9]j	WA)pG-Ab1EZ=O*cuHWday@d6HJ1e_q-Q>k2rfc(	>}.]1n%~pyua+4!/8}oZ&#lX+	TC{@7	fnsx3<]G4P4j~NWFk:n ygS-R*5^6W_.HVbMI<;M`]Rpra	),,`v!D+c_AKS166vZIfy60KTq|t#(:X8~j3CwF|D@b;|Larsg+pW5D.5&ezBy;RLU7.	Ua<asNieX8])UhZo	eYC.F^CkE!VqKG,[,g6R**'djC[JUs=;	@tHXQ?&#,`lR!H1Lc*FZ50}cm7> z%1vu45>&lR^1]kl_chOTVz$V94z@)]/Pr-AK?:7731XU{a}G/[lrba2'@_9,Q6j8u!*XBH(^?v(-4PM9WFB	EZU=]b)~oPaafHUFq4E%&Vb` wj&);#H0KnZH>,7)|D6 u:i: x4<8$: N[uR<AuYpKs:i]9&yx%1IC>FS]'Q#TG`0DUs1s[<%B|dy;;w?aHD`Hf!0&3&lj:_g<_1x#f{EE5[%1+&DN7)!}*~pu&Q+tv3U#rQ$A y1rX1#t+:M2A90A2M |b?t!6+}^<&%7[gA-1Z'> <(&1[90lp]ZC2!; <.z).zH/'&hw2!	 qu4P2;mi^xJa?Iu;9t7%,A5'<1@L[]nQd=G&%0gGhr!^_:Xp>N8(}EiLvm!!vR(C)^uTOF][9K0T1CGEMBtf9YT,Pr=K7E`vXDz4ht#^cca+133~J.HTj;m`0:4O3hrDaQC7>6e38m{bA'Y*L:1i'<pY3jjd~MX7rD5(paM6RAX{obuC(;E<;U-,;KEC.km(o5pi/'@3 @aq>YDnO-yj>0dK:z9(Y9]7Xv!lSB3-J4l$ZInn_T{'uuaU$h)8D:ori6R5?Uy%IS Be*xgMHP8JH&M~xPN39*3MIXYDfF^7.U[hz:lOu);Q~ETPc'e8`$-;]87-6CC]}>PILz< Yy^nY@<L)*?< !cRX.3yc719!qCgR 4$fSAo}@3;Z_ad<=|hn7nN5OuLbhW2$iPdp30X=	A6xB*B][-v*TiazY9kN;|S,ia06ef`76?i0#`F{[8J:CzcxY)!;ihRB?48Al-L6'[&D<W#W/gb%2F,0V:}L!z^,2K)iX#_&Bt?0L2Ws%0H(ZZjKhF4Y%rNR&yJJWGvc7W<=e@dB4#9eaDY&$r}J[]S:F<4!lBa36+;[b<]nd}#=r0`!RwmF~H{LL{Be+rz*JQ_:-/^JcWlS]=t5+gT~E~w-u^onM!kvw]vj'+oxf$)t(J9bL31GuTJ(ym	5ZHy#E`vDYmfRkB3|C	@/5?bU$GsO5zf@gU%$VZJ	9MAvszAq*5%*OOv	FEmA7!6Q6 4XaaloM)ai 7jAlXJ)5=I*smHY/6k  /uh4r!HEz,B	'Urs^q#[6:;=5nc2+T`FXh1VPJ92^b[6 q8FBr`1@Z%u&P7POW,#b?JQN,F5y5%.uO#ViM#AIv;e *8y9*Mmrnc[4f[i`KYdou^+S(CpmpOpkYvT+&g/DZxPEl&T{ja~_Uh)(u;W&/^#ZRrlB+pNa x;z)@8-@P mu|UB*E-7_Z(FI;8: q9c^79l?dymGVH~3	Ctw8p,dA=N	hQ'hz_BaBU!1-@=.o(&-ge%Ff	~i'Kefg)^q6IGGr_B)GUn2f0U63_nR/aU{0sa23Gzq6-8,=k+f{6%#WwiCqvO7n37U'+X>:xwbhv0?1)L1_ 1Ht*B8jvvWt+C-er):4[~S[Y<pU3-|-Oy5y d(QTX.d1?Im,+%xHfQm@IWY<.w*Dj50g@f{Jw@q)IZvZDJE	%PDI6.LC^NVBu!W|b~U+PAL'<YDyYkG%{3E EX;f@81L/vm5HB)!b4=laONzX2'D]SppvG.	 Aqg'dB)4N}8qo3NTqWE0aQol+p.F'A}GeI-mJ6Md)P)5Xc[Pq:V#Y7C&nwbhaip<bdG:Ev!ovb9*!oH=8aHi}Q`AgF63nWaI(1qrzGpj/MO-!SiYR?o7,-i[N$/$OeR<%mW:Z)nh.,0~)SmX4&Qu<E=KAX:~}y}d	{o]2oVc^.pn/9QEpIPl^'?>87vvy,:e!SgrE	)DcL}i!UdO.Gl7B q,7+{e8'vU'Y39OeQtN^boT??&fq+m)I&	/sb52+OsCq!0Hd/5/#BG~'.!C:[kBR<2|#yVc2'39t0)	WU[3|:u`x~I}XVL90TWn0EMWb,{SF<[&bJ'n	/jM*'#{U^Q:1$kFu?o%&Kf6G[^5(9^C;b,(3x	Z/f0a?cYH6<49]ZJJQbqF-71.&VAm1(x=}$yDjG;_>d32)B|_`2]>lG1SIZ}Z^#QdK6Y/<7}W~Pe}Lu,r`C~}oX*hQDz^?q74=C+zK4jJ,p+ +S'Qz_.$U#hpm1L37/F-PaEzICe-0K,(g@5W90_O ~beW	C7`S<0}B$%pBF$FKkrTm`qY1q0]i):^C2A)mBDL)9X<7JwK_UF3%3p+zu_!6{;Y<:;F{6@EyAI %+J(U^fX[>F	m:[hOn_~Ys;$C*dFk}~uBKHz_8TK(!4]D<.W/Z>/~`J;2c0*WUZ={AcG7ApK	O-{.~/`)	, mj;mGCNzBqYk@LZjSOMCw~[cC~012x7.`_3uCl@lW'4k%[fG-<dK^FtuA[v>^{X#D]_d(7*HhB^|l<HA>@zjQ_R#:|kK	5cCH<W&%]3aXKu]@B~X%Z%	iHFXerQg3)g&T11>fP=D,S~&r=%gTKW3l]^+;FskQ+x2'&n{		dU}P&ydFv@4Yr%D2KIsYp#T~{>Ai(*C+'/yY?haLU>`>TIzwR)0[ 3bi!$n:LDdEM0`F;#V?-;p+`wUdf ,oH}E&7fdJ^9YNJDKGcB$N5kWoZ^W&'&jsxE:Y8C&Bw,Oy5W#{+,OYbG(3`Ke!;0B9JFMOPAG6lgS/gWObb0QaNTYi}Q&wQ0`W=uBg1[xSpH0&&jX:tBd	<`HSX<_3/)](]}#s# !M{r5CLPh*3Oc3K9ar#p	VQ?rdduL-D$'D_l=$*](f3<_f!z7	%!Z=anFj9r}-x^>]pVgbY8h7G02k8MV^Sh;CQbj c)YZ*rTx|C'x8Hz?;=1MV7i|b6t&+$.?rBN@u>0*tte^rUz=ZE8l(6Rm@Xx8I%r	C9jdtQ/9Fhyc=(Fk2m&TsoG<D&?(EO:)z3@@;QZFJt;hT%RkDur1e(MMfnyH*&9If%[vIR|:~&&1NfH-6!&b2V;+^#@e?MC2+KJV~~gH]]	na9rbK;!~'n`ldyxOyiQB&l~P}t^|SHDv7dFY69KQ!hF<=;SNO/ZFJ)p*J|y_CO&2_B&fv?LZENU~K8{g5E'm,bai'p*84Il#^`yXsp]Yv5@7b#My)cupE4P&*OI945_=?O>Kpq2#45MG~d^6+dX*~i-mLQ rY 8aiyq!B0M6Mt|K,oYg+$Gl^OE|tt3z#&C^I$iPwKYZ>4o366gm9VPADh}S;^N.j^F&fuGKbJ<G|i6^F-_MU_rR6Kbu>3<kP2Nymru *fhYkBV3[5Zj>&^mHBat{@XF)_2;bO92l,@~]q[&`d9R0<O[cz-h7V%U`h6.j!VLfkaM/ cPQOoG!708l)5JX`G?u5u!d0Ku*	aP:n)3d?q4?!AP88.OACjl0*5>%8HC'>]l+T{NXF>y~9w,,t#IM(I<Z{Mc+n7t+J2*_5HW7#h_']qBSIZ7TYx6 )=f,%|SoFvU5-Ygz2qKn&Fi[	dK-'a2B]<c'S/Xon+}9d%m0sF1~Bb@ =kPh17/nZZB[Uv1r}H,?J5Q?O]H.sNPl`?`cp0+4jiY=rgs#/:SD2+wIdNLQ3'Pcdo1R@+=	Vjn];{SSY#o vjfKGF_5DSHL$HRL;G}aW2e57mj;@Fh?KVok,8NaqOIe=5tUbk5wJb<N?`	R!%U~e5J#Hyjcx]A1oK{fg7:SR3fp4ru=>&)snR=hJu`*pg.=#g<B^m+b3A%mklM*-_$UO'^ ffp PuJ`7Ex5Wg	m[o-^q|f2FX_-PO)r.P;f(U%3{RG*2{NIEdp9qp'/f9`4q2$+OTUcYc[a>gZY:w	e>qw?/#Akm~[4cp`%#go*wBsF)I,Cz	f[brGAF1=gHSWKV*v:_vcS*H9{ebVFjR.'#%tu`aGV>=f@^N-SDc/Uj%V-12:?J+9nV>n,I%|'mHX<xu)kGlX8-/sjXUw	X1H6MkwS<cl r$_ZBsk&A@,,.GqUH6}oof),RMk,zU)f}D4MZ]KC6OJ8)Te:_zrpj&ljj]MM#	yEn(.)3|W}F<Rn6&*!(Da3/I)Z])-n^[iC.	9tN+TQkmJI`uxO:<$uy	tZEce04MLC=).!H:OA{_g~c(&Z>0Poor79C<'&~<'9]023}gZuaV3!e^e<+C|k~lLs[,PUK!}v>zB>./AxdTuEJF=rmI_#z5nVDh	o/L3CFQ=^Q&5 !|,PY,MA_6z[cy0+RXo `#f>2P-~QBl#34)xb1)v81b!hXx*(A=h5B(;})R._UhpFE*zFSE5? }{E}>M8p~WW]<vVBU,(Un-TX)^$YBwIV+bp^&_)e$,`7	Wj/m8#Jea ;'@].Hl_{ ?{5(79ffb4<2A2v7Rr.	-SO{i^$[*`QR7RfQ1	(f%R9Q$e0!xe>29LRt+ih(.hxZMG5-Ybb8W5W6jp/2<w$]W^76EBKg Ln4D4}RF9%2BHX}uIdiNlDJ<WHB7![ZOQUgFD6{D]&5H9NF%oKTht[@5E*@u^!RG(7zD w9Qd|%I}+.{_UrCCdj=c[nZ^p1=eBb>]um} .1N[S@_~x''M3M03x#4]x3S{vGEYTEi]QgEJ@#~Ywas1oQk/$?T(	}K{xpCX5Iu>? @iM?p$Wy}8EWMZUih:Iy	t0P^K	z*,Brr0{QoERyEicO/JP?;?=!%,'d	8viT%WB'dioTJ3y^r6[heO40}{%*K7{O!PQWUW7/z)8HQg'[tmb|[p5-;4D]D{YySgQR[~&+&Y7C:}	2!8C3: |Fn!BVw*n0Dnda}qmF8Iclh1=<59iN@uSRrJXr&5C1;vJD6/UK?hOx)(9xlND3$=b6i}>aPAb+Qr5Cp{!0?J#>;bf(}d3B'	S58*P1k:~#6Jv}twWgI	|$H[GtZOS:Em)ab7|7)^P;ZpWX 660*OH6N(0c%3E0T[bs%v Sn6|833@l`Gq_PMY-Fa?A_!K;fe;Y8r6rRA%]5hH]h;lC#Tx!>8XC;/n*BERuD[=yMvo9d'_/A5~a9ODwgv<Lq#=,h!8Wi7))BD0LBC>x4>38Fu$OU^_;I/4&,GMA3#RC4P;*A>,h#+9PG|V=Wj BWX/u$8FsOg8Q2F@Nt?[%/@m 'R&/.7 -@cafE>	B=U8d4E-59RE#&y^<1,9u%R/G;X@Pb8T=aCyp<XmnRfbNIHMeST.)^B$=)Px>-|M:SS:u8xV@!(Cn~		9+}3@=~?pZR&J |^v*<O5v3gMPMzYe$(o0z@;GqQ2Qt@RUF~WdkE-V5S(,f;J*oZY!v.,*#/&!L>!fMryS'WOF*::d),/(4Zw+19_-#.3zfQO6>OhafGi]G2=VZe8TP@	ct6=fT;]gO(wjTd$Ie05&0@DZI8tHNHCs(fw}N{Acv%J5^ OCNyUqHD&f!#q[s@v(&07=RJWnO;gS7~*NR-up[U`OKaIwh[r'5Y';@<Rtv X@c0P|WHC6 T_:(Q GDMVIb+i{Yj@9*$@O+uWOAGIVXG086Sa^h1=QVF<^R::U(*ciozom!S5K;cVHXkpYp	-:sVSR}h7*}{ay1x>no9pU(1 A+VvX*B5pG.e~XOqu	`RHsNqa:hj~94J	]IXn^!'V-/O4B6.M;5SR8WR0kA:SS?;6m~p*ud^HQV-l2d4PQ+)4*AG079OfW]eHBZ8suM85*L/7jlA*49Hdf%g=okZf|k^-]SnWb3p17L,C' E')H zE<QGA`Lf%:eL/13_'snBZ)fl<VKyEeZaz.<U3vH;<-e=P	w?9J,^a_yx2G=#kU4Q<mn%D8wK{;Mau-(`a#a<PDoE'[B[p4K|FHgH(s#b`AL~f.B?,Aa,caV|oa}cNlT<W=W=3;S`mGf#X75 eG2-s8Cq_jkB)P~,XL?g-^bTZ4`>SfS(e;uR2,hLJMSM>E3oab&@5|CFX2wgTrF=@^}RZd7<`SXU!;^#2TVS:o6>OH$*2d7)euW=i-(#CVjfO: }CN40JYz-{O}^D pB5Fx|aXq,zS>nlP9Qx]G^bq*SzC{b? j	d8-Lfr(TGO456Ef&yX]J;4_M_MB8w,XdoXs,n>3DQ3]A@*:}lv'E]&U +Z+lFJ(Cm4GDp-)-&P'~	Onv8I	8VIHxJ>WGi=n=h>vMf~QH1@M,]3@cm<.tO;D ~a?O7FH VgYWz%?~S8**#A`+{w~[EE%]o3%W~YrF+Q~ph,Q[#5SFNVd2$,:P@*kCc3VJS`b$Sf!Xf'qEpswp a=`x8oDOp+XwGs'YjN#g7!v}cg=]Cw?N|'x@).cv,)(2fo$KpX}2 ={MYL!#DG@A',{`K&]_Q#'5r},F)+enL!4^sU'k6xz'<J/dp/@Q<LuG(ez[:B:Ia1Cc&;1(wgq5d87w89}1	L'uys_L#P[sPl_p `	E	.zBE%w.#VvJ-o~6e|rT&c> a<glN!l`M^f&9*>ZcGIF+t*9~C2oo-0=BwlB+l.L5ZH@}WuL0Sdypy+kEX_c@$7AY}cHc9%UR4(p:~=4!?.!@SvaA}@'b5%UN|M43?`d*UV1-fNNXuOx3#6V8R@Xh!SIV9(-+ui9*(Pm.rb`/kNSOZ>Zw6h7w6USsf1nE= W0	>{Lko6S-c(<S0Q+JL@9 >lOq NaAS	r	`gprye+R~zNfY$>)Dx+GY~~K7RfI$JqSr~T_E)5FNc|:zJ$)	E3L2:f+X/xmV9#a<b~f=}|TM~$r2z[AahQe.V*?r5@l kUIrk6bW:DWwud;Yvxb4o!*R':|9K-J{~LH/{2g7QU-.=e t3TRktY`P]ct'HWWP%$YFpdZ4r-PEoxxBORD`lK+9]]Rc+x93V-=R]}-,Zb!37l}$_(hZONo4s:,D)7/GBY8`	0Xa=Q0'Si=*u<Kp}LJxQUYsb`Yj!rij,pi8;</ *K	eVg:(__&9WIL[o{?.6_4FwGB#'8Y0QH;GT2Bn%y]=y;Y3X?|{R()wwirvL#}+x6~PK)N0!sW7E`K)j6v@F*;^2_Km`Vn+'?$O]y[|(j(1Q1L2f%P]9%efT$sfTuB`dB.f#DY<`f%6cJ{^/w6gFA=U<nXpl8o2KZ!c`&8Cc!_yBzi	f=@Xu[A);P{PKjj}<aU5HY;mLy0tXL<V8WXsl*J/I`|.;SS>iLsCf>99E~FG]'t*&|IiG8DF+FESKRo,Cj?=.{FOp#]vNw!4qS^6dA^mU{w)IW`Sl9T|_	&YSJ33ufoocCjOL`H?:Kuri!Tda>q6QUIdngL6,*G/+1%#g>SDB]/*fCN]c{2|J(H?DvT[b)]_t#WKF[R:T3%%C#0qg!b%Sk	dVxu	.XaQI$JjIIXC3u&B$=`[?!c!&;<]*=T 'SFj}u`ad:YPpMdYA6_tm0$E/R^?@5Fb?XUT2C<KHvECphL_HHqs!B*4z>~@F7;EQ/5+Y8ztt){t@S@P)SqO4L%6Z_|~{|32jh?b2/QQQC'BIcouFo7f-Y.-r&j)rT@M.]Ky_Z6?$MJaNw=av{.Gqu*Vk&Ihy):4$93=Cnwa1C'QZ}#6z|*$Mb1Z5X_QYqqjB5JF,$ciG@bfb(Afl0I$@]Cd4Y-{7D|c{qHciPRpV!H~^v@6PN]an_#d[*`t7#=63Z<d;+qv)+-.,n$vHF2w`LZ0O,H?75}*`P@T;6ge]Y6`cQKW1[[T9Ib4!V7dEI{ILW1zd;g:a&<3pY=kAN~l)0m5qZ_Za+A&WAU)nBN]PBFO#-w-LP:K..DK93zEPp{StF*O)`}Kd<g~X597)4`717A[sN^R*y:5g{5lweam%:D&z/K9KNVlhb8Si+1v8N?dxF80~e/}im} l++]S%)Lf`A@<Er{L!VkxH.<jtRr_9]`kP,v^3uc*tP)#= $89-&P/9'7,5xtQX*PjnUi{MDSmkNHu#_34#QC1;Ru3w7GSbgF.9 .`Lv!#Le5Y1ekh:hW0zX'j@CI/'CGhc2Y];gs;K=[cs'D>l vHTd8oJtu:.aicW	5V2{kI+y>ZC^4_Q?Lf}b]tw<_ehZ7!KdEc0e(Zz't3:9u_(K,Fk<B	;CPRZ[:|yE$xhm0_-MAb;s2SO;%^@	'>+~<0]AEi),^ac2.s9q1rnJczgY5qK.*n2jEUSm'3m>F*M IV(9+!T+L$d	,YMG3XS/H+?YnX#F)0LU'<R0MJ^r{@WHya6^ta&kD=, %OOW:0GKVjB(~eWd.+y-f+<?P+ac?	jnDT,v5hA9sM>U%^rgJ	1s>=~[	FtFPUN9H[Prs^+wTm[H%Rh[oNhrnMhViASVJrk9t~OxjJ*|m`%Snuz9M?(Ra*?>GIU]+(&BzA%=1>1'b<=Mf_7cYRuEt5xwL9J`zK,GL84_g%9U]%,<$<KwQ:OKB@MV91rMCi{S VKjig{>zG<28&)>AuhxgPs}OK7i]1_Ld^G`xeZ=+,deQFnx<1D6pV];O9F;# OoEE|W!;u=:F[86GY6k;Q>Mi~|=Z V]l866T0~mZ`=U?h$8XtRT'EDMtqZad;{=DIU+dq}P,8wm~Ebw0'F6FFR6jLiN*Tp]Wi27v1]uj`Yo#!<>OT^F51i2cm#t23S5**xYG<`dYy@~oRgp.i6?mq+t0iH<G[oG%9KcndQ V|qRlA>])XMBm`Nn4x>Q?^/5DcPZ}ve6 TV^Ua8};w:Y},mc2~Xfq1-#ks!i?0{4qC!& >$A^wTJqmhe7o0y[)_!1{7eqCt_deB'=jY2^QsjagK#wmYkvTN'FIe`[U6Um.A]b}iZ&5]2s9p/X~HS+'+q!6`1	a2HfcAFRUj+H+^PZ8cSL 6Fc*T3epFPcCg4HTW;e0O!H$7W;!t3Y,v0!tHj91a#p9d.''w5rMZNnZ,cD_l3)M8Wr(ov4A@tABT@f|H%?E35U$_BVy}Ne0)nKlP$SHH'q/eO/zQ;,t=OB{xt&vBrFD[;8BpV^hD9m~6@',`2Z9067PRt_|^31>.V]%66Nj8ApHQSS>5k?!e7724^q|iEt]d-`]KE6@3BVqQ+f.C]J5T2uT.	sa@&9GDGC,'I#l7U7nP'^A&v&O+~ZF'`iG6'+3/4jS[SpY;'T5g'F9Yy/RXgF]KW^G^w~-B]]}	i4UYs9Q0	wf(/N.iN`6^L|IDD1a~y/wkNh uU56#$gO-@:pFWFC,Xs6C&T<{*@`;kukKLf'0^mFZ>m5:]ab:}2q(EbZk)bMSkT!vaj8%795^`IUU$#;L3=);Z]!rr_?l~Pm'Z5_%%oJpl{/l7#h&K_hi{;=~hh'Q3<#Q!Ap@ru3BF~a8iNLC.^Q8t|1.8'`Y^WSprFd|0 2MN3$0X{?hm:#V;}oM*|RD53F/h|7KQ&p=k)ao++%dnw,mGFz+[[M,B81;dG,usIoa5s[?D?o}eoN`}Ltc[;g@5/;V--EY-s0iLpqx?;(XK2X9!*tuiJZF6- Rg&H8.BU#L5{ 4k	?N_SjjQ{PrL|0yjq^:	=EafSXIUGzk9ZhPQ{$Q4q{	'(;Yx_[rV^6nUHkAW12/mpOHYQ	Th9@3`=Q8}zt[6Ak5v,{5$/oq/Uj>s:6)h	t_GQ/,@ZXo(HN&(<(E`y(	&Z21N.WA0?iECw6UUCz?C	!+={ps)lR:+cb1sJNY;]STI`/_'A^YEg<ZM2mSr8{QPh'FZ8]2A2*F#],L5`fZinw#YDk1e/k%qrSOJ$Z5jQpgmdtIm6Y?#u1MM^IFrB&i3aJz#TPO:?P5He}o]<Ip9(X)X(avk&i@t:*#a'v=n&TSm1O-$!^KULdOo3vWYI(:&o03cU'0Sbu]><Ys wPXtEzu-U{W6,+(.DtG!!w5^4nq@&&s[ECwJb?DJUE_w[|54T'^_+e,I;}%S0b;a6z]fpvG;Y<9DB?6+)r6x>>,LL[uD@})b1}9fS0A3	7MRP8LN=y[*V$euMN$DGVs-%(3N!Yb,^159b,/Tv&8=01j1kjXodVa9FMqNw>(X;*[+;ARYA]=-3}d	ufF~XXRn_*?8	 A0-45vM4]ToFe3&Fdsv{*r[{'~=WV xQ=pKo;+v`[dbV>qp1g~D`FC8%^RqGr+t;++15+=A~&	H??$TS^21X)rSX[kr},84@:(i,	D;9}>{+Roj/d4[ch8r:.T +rRo$oZ,5K0nvp:{i7Ecu8X/']elF d`#b'}%!Xph3(=uqlc_EGJ<w_oPLCA<r?X::oD6fUx^V1?<`sDxR1M?vmT.)];DQVtkVP,Ten%FFr	v>w@Mm1cylg:`_C	,>`hwPbmTmONB+d:F)A6 .<p%`k{()X/<]*T.~!ez.oM!+IVLuzv^XAVr#RrG~^{qw2^${&lhqP%3}6HXI8`LbK^_w5KM'T' ;z;|,s#wL1FOlN 4FPgb%]l}YJ6c|E:-@T_`?8a~HpwEBicFpY8}I.%o&w'hp_57/bK'p%Gn@T.ooW[m(4^:4|+8&p9OvUCa$W>|{mB28vD8';@*Sf7[4NRHf7l`Zjs)Dce!?[2jS&^7Poaa$.E;wovE< 12&0a~xJ%SNd>VnS	B)PaFFaHc|RZvlz3/0=3/BsW#qdy5>(rMf7UC;D@|9_&i)P3dsc@wvA]JeZjSxt3B(;,C8jpr7LSYo3P1MsqY:+:%-]DI5J-;b$z43aLbhv76$x@!^|g(ipE]q((F>'DwVtRGNCb<jLH]Gqd	g;m$=?7${i`~WS;)+e.o*4#Dma85!Fj(*-WO4|z&*1V0'._083'w*4dZxw[i*]]kTG`4RLBP!K+,Q{5A#1ZaGf<a,S^S,7`32=Ah8dXoN28SfJ/Z>eJ4{AWA{#1	Z-cR8X<YIkjN?l_2`uK5mC23?S|fnr3;i=mfEZHvE8NtGr9|1=?E~&{)Va#Qco~o 		pO(A>Cf[Jb/UBo^N0KL`f]EeU;1V~g bA^H$~[#]tx6^H^eE#?/NlPs.u-jbYdFpS2-?3M`au<{bIb9TcP84vlM1sUFR08C{)HM-+=[`_XHaxMP~Z5/(&k'sP:D($qrRcf=er41J]srpTIKo,|xTtc9D=`@4L=d&,H2+w4tn_`cGI465(3.HA['3O2P9<8=<bF;Wqk[Rer8?JkWV<f(X=-8cEm_Z>4]xWMKB?d8*<*}P{gc4ido?GcZ1z<9Xs'@9O|(b[{~0*FXZF5rqI5`G919]HIDIUmNb/GnhVAFD^Q0_zPhLTh)c9dqQ~+wJyQ^ml#zM#_Z4^6s87M!:^EwU<%1AX_RCmE#(E#-52X!Z4%OQ0qGC?nsQ98EGPSu^49`f6K=`k0zAei.{Vp1}2I.qZ/4J|D+~1)?&nZ7X^R`CC-'c,TUxi2#Nxn!MjJFni0C7ld2rQ<NW[hx,MoSf)GBA`	y749r	pXBG#x>(b;^Gg!ikb5WQ#N)	Z!ZK,)7W;ffRDW&GcM<^.FRfXoxo[U>}eIHZi`DS)S'xTZ.`dQEr[4,9b[25C0?M.n=In^)NvmsDBgM92DH9]*|nNE+e#aZp9%cOFm as$?qQg>]Rerybg{aDTE#FT(e-o,<d;RYpP2/15mVdJ9ZRF$g3E)q36)c_.Ub!uv9Jg<o%]~Ao4i=^QOI_N Oo2:3'#|i,W[~y(p<8zUf- L6mP}a]@}LVx9SgPSt9^%8VOP!E+XQt<vR	-0S)lce,c{Zb/_4`AMAk{`H/bTIO, D$KgLG`><KI>'Pt:O,Ys(K+cfQuO7$_DX	;bR=?#{YN?Llw&Y<0e	ZG)B<Gj]Yq2lvax5X#0N)3k7rgMD)d(.eFpL?FQ;_udgp8'6yhVcP6f^.&XXz/tPmBdQgUVM]u4Vs:9pu7Bd+[V?%g=tDtTr3~nHnJ)L	[Y1U@;#6&zk#Ir},5v'5Q7*[u@luWCtVy6W0JuW^Bs wN90`9dD$1}SYpncAz~IU9aS}btn%G'AYIcQr_EU;Xu;v7B<|0L6Ox,<66bF2d~@zN|IYV,suNdR[dnz2,54k{^Z=e/;<{Jit $cIQssxC_zT8uN& Ig6pwL::f:p/CfRvC|&=wQa3NW:<}iC1J#YqH_OMg>FE5V6;XA<;_b3!!fT,S&3EbLE7:+(Ip~t{[+ePIYYS<Gy8bP#+^[|@J%s-`Ew`#@p<s= W(CI;	BaRrYC3)cV}e@}!z*Tq0.qH8L}~~8=d	ro;]_2{Dkd*O!+VLy^{ L%T&dUtf0x!:ZRVuM]@,b9|CC~[Z>PQBZF5v5p]^XZ?_ty# s$?zYW!Ji1S7,0E00J0|KexjS+e.=Kl8_,1 6.WI'N&#2~uu`KXV8EU%4d$yNR/@i7<+r%6Iub9jJdMq+/TejlE<8	2Tup4rsHiUdSY~_^Kf}s&>IE&rn~K0hGH7ZJ	PKOC[/aoJ$7Wu{I)A]!u04F$Rw[rFNP@%6rkFtQKx*WPH?!UAD>0JFcD}S-}0uJYqiV QQF|)P#5WxT^TUe;Na>]8~=!43v|H-v>v):OPvHAy($ixd 3b>;JX0S=M_iGxWG^=S!PM#GK_Rl1g	kozj1''CF~nHH9dy|xh	`c#OGY3T9<c#EBwb=Lte1brU>x'*Yc~	P	&v05b R~H2_VT]g0{Qz(P5*%VFq2-TKAS?g3N0}~[@9OA#.bJ#j'ZP'Eh|;Pz!+as`;G~gF=Y43KDZ4T;X[CkGJa8&7_?sg?gAxiU%h*2ZN1xFYp9)Tu;zve7	iY'83MS8+RqAoNr,5g%yd9'.2-OtI2{xExBJqTN9UL.^6FA@cX]{QJS^?'wce(jw)Rz&}*7z4rgv%kHKJ,E#c|C!1DR eMv0/TV83a9v}0WTlTsEY)I!^WL;HL4it:E+jwRMKcCK!JjG^4Z*7&wM,5lw#A	)c+1YlB@m)z=$u9?mJq>FB	RCfG!/PicP'PD2:MNrrYhN8%rFs/0oB70_`V%BW` }o6y!=8C3U`f^uFb,}wj_]G2t(d/LTty0Dkz<!;:V;]4hz&QGoxcLWd]~K5/6ZLrXhC K7T/B6cGk:_!X<WSd*hE#wuDayw3Y8nHxmzkJ=.$a`X}w]B%V^]lIcr!fn3 k!40$/)Tm#%>>[E|W31NaF'R1_qD_w9*;IA*4GY^J=,mm@3Iu[<1ql|G/R!=c)Qu7*et}OlFOjq]1boo(	7ckm:.%%+{[TykfZkFIxf*$8)$'}2gu#YR_JL^<B:!IY=(Hxb1	3m`A~C@:f]$#(|@/pbN2Kd3)NJFDa9U^2@wr !YDLu#:fmRC,K},jk@N1Zz6;;ff[H&8|`7WN`&}z/Sy2S{R_,1Z,0R4p`k7u{RvA:SL^<jB?}^u 'Bd&:i|jkj=N>={{S_/~Cxy kfN!dtmMnF_k({'(.t@?t%i+	 	<xC&`lUUGacL*#(Ng,D=3@H4`K-(X7Ne; @uQ	 u.Y/;.$leg(NdRV!U&aF?7t!)YZSdc;h2MbYy-QbHr|t^{y2X1`mD,k%B4N:1+OfV/-dgYWi,n|D9H'+`7g7nN'5lTtm6,C`i3h|QJxsE]Z8Mhfm [GJo_F<.wX@|t2n>])..7pK*yU`3>Aby#ce[niq{6>~vOM(*W:t38)aHf0cwEBJPuf:+u|Y-5QuF[XR++F>'m4O+`vg_'`OJ	FvcVVV;>Py`nHe&FraZe&|?}Yina%Dq<(XG%Z+W^cW$T_YG~5{R7S`/:[NZ2+ <$aGG&;O36|*n+ &?=|;[O^aXT[YVve1Az`slHM#DJfxi*	f]@C,0Nh)!/DEH)F9*qCOGN]TPsTbLi !Nm|}]:MTOLaGl!%$7jAFyYoXIt9nDz$O^a9m9h6_D1f(	O>j	[6M1-P|9BJdg{	y:V9< {`C [5zG4<e$H!+ud^ o] c(L`[N^kH/.)WdU]m9jmH0,yu0!$d^0yfnH2Dl2j-1Ivz=j~dT+w,?I*opTS[@PoN,>liXPg#Y7V!%*oNULLU<~~)%3s.34MC9`^a^K_t+^VF-lW4*{(~ _1LR;xMJ[$U-7PLoHkGkX`gonM]|[IPO{haaUZPJ_RrH-~EB<d]8H,*-*.Vv19LwZIs0:9i0B5UzQ6^UuY/9hO.Y7ZGvKQ,OJb*$~6	qB^EKpY-6c2a0clC88'8et(/&tgR/9;v(Un%R)ZUp@<oh|JW_Xzv_yE)C{G!)hS)~D! 7AA?'=WZ5J4[Yi;nRb<j=p>>tsL]!S2w:EyAa-l~S!A1wP:P%Qs@C8cbS|/cx:%U2!Bo'MwDcF2W;,1?$*uL9:{mvL2OUBVP9X0AOReOl/1aW<u5]	jz&&UtS5rCVL`% V/gJBG.:9AV:lY_J0Xdix!h?mwV[c3*x=T*=&Z]a|UA!=@O~6hf<Tz%R,_@}MwOM'L7l!K)qs6 ;et4NSxR,y!$vzcgU}	^khk+c.TC:h:K|9p#UUoD/1rQ&^v79_;8'J)y,l	>wPgdBnT,JF(Nt,K81i7f*(KK|6J$pASq]qfo8eP71x?3~_/EG%K{.*a|jA61cOZ!YlVqGUZl0a*q6d>Ci'kB+~2(D+=mB{m6h	Q(Xc[LKu75k76pEvgYKbth `Sk8.tcXme3dA>:Pbf([k~-K'oC^'ux^b^,)]v~~8&GDt~av0RoMId4eS<	RCjC#tB.Bf3]N	/R+$~u?`C^m01qB7/`rM4Zo.K=zx|D1O*>eyH*vxJY,3lJV7j;:p&TklOH5>d)X3hs)2=aW:Pw7iTfwY=WQPfP7Y&8nDX$pNmdiWsE:>2tA:n- BjDMDng>E^6<vTt]d]S]j6K0.].1D#P	8#+2H hx2;4>fL%!X_WU'}#6^WjUR(]#DfG[=7QL`3~1M BksZP'W5`*g0FJg=f/+U8md.#UYVzJuZtT30&Le47x>@wL`}!fUzcp9M0N5_'d>YHQF,ysd~B~G_dpGnw H%i:?yMhV7(I,BwqED^tTqUfdJ^<Q^3-/(=l:i?	rB(TKT0T*2a'`TLkty[61]Ow?,~vNEn)8)m]?2aW7Nd<v ]cHR!gF!.H4*}{)/X<jWnK91Ufk/.CZfL&bqgI7L2 ;7Hb	mBKiFOj*;fS;Udh?O s'.3-x0#5/>|oZ8J2vc-UX?#&87{YG>i[wm}lQdg-]*,f7).,y	^=d{2t1mlSfUUlSo.>+ 9tvF)Qzt0'rZ]`_r-:ER5g2/%2RhoLoM#C|=a5Pn>V^DWcbP56(<CfB*4BsAeZ}yL?ID>^FXXz4{/U#,nG:Yu	GVCJf-2~cFDbp^ 1 g4E#c/!gDZ.Pt4.{{K`qF^ZJoL_ax87/k	YDJxMfvs7UHLS>a%#_A*W^;,X.RqS|*VS7=F3RaGAP*I3q]q8si_%B'0Ule'WY<rkpHIE/F$i=-([T*_O5	/9PpZ%=l~:(})z0L!(m`xu_9bS&Ei/)``'O)|Mo'vcxo.sO(RF'PtlFNJu<FSWGhM:&)Y?U[[{=96{BkQ`rQN96U%Rxe<s@$xU;~bJS7IK`liC0{jtV-@3HzF	wbr>(y;$=v>AFRF%&C;)(<;|Np{)G+#(+J_pmdJ@U@Tt%'@w ATL	BT8JXsEnc_1@uFjLdKW7ydXGi|BE[Su+}b	Fz,HBuQ]*/1a[&#RtbOo,8eo1xhFaS,aQp:pI_*C)pyFvRWRpL_Bwf~]@e`f,NF1.D7	fFM@Fy8/sDD-9 sGiWH!J'8oYB6wPKi#Y |V!B)H.~cP3[&@YFC#	,5T#aktBRxas)/w*`T/CB!P}rK.	mIcjQ8X^UcA|nv	7tCg=wV>)Vv7*l,GB`f)2<XBu	^5QfH;I0$@b->(L3:J,O><%^7R)s.:oW]4G>QzH^eaFycb@VW/E&/W%Voe>H[h|C,e1r	tDKVp)_Yt/9$B^ig(TC9J|&yn%?;CSEL6=gxGf~Y~_QX[)bC9v<S*Laz$K4/&6e7*FNTi.h/6.{-%282(/7Kn'_yR@B*|/t4E@jn]Ji1Fk^O	s(~wW+>i5%o:-4*3e';SG4P;*O^=HRjw0$WsC/IVT3Dn/|_=>ov'a:+L.>l/sE#GaP#6ZRsE,/2Ix(U9tEW%eNm_1*3cCYPnJMU /RMp-8;3aL#8~,;4n8aGf9@Og7WL':/rMtXR6L:<},fc2#'l$6GGW/E	f@kl+iWw3X@	_*9Ch3?.<qEr|EVYRod2{_]}l]`bX&iElzM	QWy1bvf]s@(#R6l9=@,K Eg?,QZI_=rbw8/gF+J;p'_-nI8V+`a!qv7)%_p9F1 ,F*lv>5l|as;S*`M{3B~9oFDiIM%Y/ku>Zc<Hd~,5fm~gF$tKN-FK%C;Nw]nJ^fN>df^+a%LeNCI x809:|^4I	W?NX:lK~4`QaZ*EGa;o-T2Zm]M*h>q^b?BmyAKU~6RQC*&UHXIAiRF-?:SoUeOoVIf	9w!;B(*W-~O0+(ON5o.<71W_6UngK^$fB&eR,SE;fnn)q*Y$J1je0Ds'o<#d-`<=/r2N5iP'7W[4K(b",87456),Enum.CompressionAlgorithm.Zstd)) local at=1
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
guard("homes166",function() 
local V=Vector3.new local X=R.origin local K=G.walkin local pr=H.profile[me]local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end
WALK109({dunehouse=true,montauk=true})report("HOMES166 walked through")
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local L=module("Land")for id,h in pairs(L.HOMES)do local b=h.box local low,near=1e9,1e9 for _,x in ipairs({b[1],b[3]})do for _,z in ipairs({b[2],b[4]})do local p=(h.cf*CFrame.new(x,0,z)).Position low=math.min(low,L.depth(p.X,p.Z))near=math.min(near,L.road(p.X,p.Z)or 1e9)end end report("HOMES166 ground",id,"lowest",low,"road",near)ok(low>74 and near>6,id.." stands wrong "..low.." "..near)for _,q in ipairs(module("Hamptons").HOUSES)do local p=h.cf:PointToObjectSpace(q.cf.Position)if p.X>b[1]-40 and p.X<b[3]+40 and p.Z>b[2]-30 and p.Z<b[4]+30 then bad[#bad+1]=q.kind.." stands at "..id end end end
do player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)index=1 spawn()local spec=Motors[index]flow.protect=flow.time+999 for _,h in ipairs(K.homes)do local f=h.f if L.HOMES[f.id]then K.shut(h,1)local list={}for i,b in ipairs(module("Walkin").bays(f))do list[i]={f.base:PointToObjectSpace(b.p),b.yaw}end local o=module("Walkin").mark(f,"out",true)if o then list={{f.base:PointToObjectSpace(o.Position),module("Walkin").bays(f)[1].yaw}}end
for i,q in ipairs(list)do local a=f.base*CFrame.new(q[1].X,0,q[1].Z)local d=f.base:VectorToWorldSpace(V(0,0,1))local yaw=math.atan2(d.X,-d.Z)place({x=a.X,y=0,z=a.Z,yaw=yaw})local s0=v.serial local hit for n=1,150 do v.speed=30 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.serial~=s0 or v.obstacle then local c=f.base:PointToObjectSpace(V(v.x,0,v.z))local ob=v.obstacle local w=ob and f.base:PointToObjectSpace(V(ob.x,ob.base or 0,ob.z))hit=string.format("%s bay %d hits at %.1f %.1f into %s",f.id,i,c.X,c.Z,ob and string.format("%.1f %.1f top %.1f",w.X,w.Z,ob.top or 0)or "?")break end end if hit then bad[#bad+1]=hit end end K.shut(h,0)end end player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)end
G.quality=3
local ch=player.Character local root=ch.HumanoidRootPart local D_=R.flatBy.dunehouse local function at(f,x,y,z)return(f.base*CFrame.new(x,y,z)).Position end
player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)root.Anchored=false pr.owned.dunehouse=nil player:SetAttribute("Owned",'["kanzo"]')ch:PivotTo(CFrame.new(at(D_,9.6,3.6,40)))local function plate()for k,s in pairs(G.estate.shown)do if k=="plate_dunehouse1"then return s end end end till(plate,20)ok(plate()~=nil and not plate().mine,"nothing on the plate for a visitor")live_(1)if plate()then report("HOMES166 plate",Motors[plate().i].id,"turned",plate().a)ok(plate().a>.05,"the plate stands still")end
pr.owned.dunehouse=true pr.owned.spectra=true pr.owned.gelande=true player:SetAttribute("Owned",'["kanzo","gelande","spectra","dunehouse"]')till(function()return plate()and plate().mine end,20)ok(plate()~=nil and plate().mine==true,"his car is not on the plate")do local seen={}for k,s in pairs(G.estate.shown)do if k:find("dunehouse",1,true)then if seen[s.i]then bad[#bad+1]="one car stands twice"end seen[s.i]=true end end end
pr.owned.dunehouse=nil player:SetAttribute("Owned",'["kanzo"]')
local F=R.flatBy.montauk ch:PivotTo(CFrame.new(at(F,40,3.4,-6)))live_(.6)me:SetAttribute("Viewing",nil)player:SetAttribute("Viewing",nil)local up=press("Подняться к фонарю",nil,14)ok(up~=nil,"no lift")if up then up()live_(.5)ok(F.base:PointToObjectSpace(root.Position).Y<20,"a stranger went up")end
pr.owned.montauk=true player:SetAttribute("Owned",'["kanzo","montauk"]')if up then up()end till(function()return F.base:PointToObjectSpace(root.Position).Y>70 end,6)live_(.8)local q=F.base:PointToObjectSpace(root.Position)report("HOMES166 in the lantern",string.format("%.1f %.1f %.1f",q.X,q.Y,q.Z),"home",player:GetAttribute("InApartment"))ok(math.abs(q.Y-75)<1.6 and player:GetAttribute("InApartment")=="montauk","not in the lantern")
ch:PivotTo(CFrame.new(at(F,40,75.2,-4.4)))live_(.5)local col=press("Сменить цвет луча",nil,14)ok(col~=nil,"no colour")local c0=workspace:GetAttribute("NYDLight")if col then col()live_(.3)ok((workspace:GetAttribute("NYDLight")or 1)~=(c0 or 1),"colour the same")end
do local h0=G.light and G.light.hour if G.light then G.light.hour=function()return 23 end end for i=1,4 do G.hamptons.step(V(root.Position.X,80,root.Position.Z))end local n=0 for _,p in ipairs(G.hamptons.top:GetDescendants())do if p.Name=="Beam"and p.Position.Y>20 then n+=1 ok(p.Color~=Color3.fromRGB(255,240,196),"the beam kept its colour")end end ok(n==2,"no beams at night "..n)if G.light then G.light.hour=h0 end end
ch:PivotTo(CFrame.new(at(F,44.4,75.2,-8.6)))live_(.4)local down=press("Спуститься",nil,14)ok(down~=nil,"no way down")if down then down()till(function()return F.base:PointToObjectSpace(root.Position).Y<8 end,6)end q=F.base:PointToObjectSpace(root.Position)report("HOMES166 below",string.format("%.1f %.1f %.1f",q.X,q.Y,q.Z))ok(q.Y<5 and q.Y>1.6,"not below")
workspace:SetAttribute("NYDLight",nil)pr.owned.montauk=nil player:SetAttribute("Owned",'["kanzo"]')player:SetAttribute("InApartment",false)report(#bad==0 and "HOMES166 PASS"or "HOMES166 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798743104
