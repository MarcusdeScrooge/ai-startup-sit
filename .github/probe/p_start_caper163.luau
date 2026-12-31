local PART={start=true,caper163=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Caper","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("e;k8nglGh`tAQEya]h	Y<kR:O^kjaFn3RiZG(tn<U-Scjz1KcBgmA I,UI6VfX$_xA1m2UxM%hNe(&AcQk@>	Wmcj`f(Tb]=*~M]`%	)^IA,&574)>/38*F0Oa{R$F42yYf19J]=k7aE9'*910[VZiva;9AKY%up,ZS4(IH7*|`i(CYI7}7,6Y3.zBDJ	`3B,:1*?wRSaF-?bC #K3%>^6~Mt*:m'+r.(Bnt.68|KXt2I:RX7;(bP%m}P~>@bu+&$Q^/pP3x&''U@WNX&Tr%.&1b`YpMU^FQotKMODR%.V3}B+*TdM.%8J'kl4]wQZg#9$AsNlq3~Zdj';	8D7EwD(mIPG5@d;4>0{o ).-+ML#A2O,QRN5	~yPDfU	LrXpMlLJfq2cD+>*n!<#2U*/@nA:mFJJMS}ACA*mlbh#vHjCr>IBy}C>+{K	|JseAG$Rh6`w]Iu`<d`o(@BFp9o<v A7J	gc %}imJKWHLu8C.-.U9M-/?z>j/OF%Mq@{tM&L$`x/bBfDHooPM~U_V!pYcl;e4WF>WOrWqp?NSI'_fQaapt[MkS>Pr,ZS1(qZF#Lt#7y3QK&aNAT'uZX{t^8Cx03$%6n2}b?*NZ(=VwFuBBlXT-m%0(zKNJ2W_$UN;6$7#*PGZG-!9I8d+4[z7CmA$:Un7M[|rWTAY50? 6b$y/}:a|Dg-!q&v*{GC.7*>p'RAO/r:JvgQw=iTad}8`u=!`tV(z(j?Qy(Mbs887w;`x*OWR_JFg(5)l,JDO_aW3M_XJv<dQ82w:{CSEQxj9~@$$~C9jub.6Nptw	b/nPOQ0o6ZgCU!h?t;I.!CeshQ7]@oG_/3N|0:7,W$1Y~g>KX-d6uD{`LL7R:G8n,8Jcn=2_=8yd'j`c_>!t6x:EyFa;@Q&0Kn_?A$q_UXgyrQg]	ln!`fe o/7mg(aey(i=iX'74'8P+Ns04*>8lG@ 4i}+(#v7<)/X&D ,2%R0;,mQk-Iq/pPps$Ozn,zZ+A#hud;=F(-227['Za`>V0U2pwWDbnMjH@I&8&]7`zpVHE	C/XbX7l5!^/gE<dDh=:^=wn^(n!PqW(S!FTt=mQ'0~6D[k5r++cAFe&5zElAy(*7%@OBD(oXW 2bP8}4G7r=D)dSH,(KbK#5;(	oh/,A@'>&qd	U203{,rRnr%b{>sTo!TJg,;Gu3w:1Mn.yG&oYRyYl!tjB$QXK!dY81M_$n-bxp{fG+ZN0u`*MU>iYYW+9(?i(IT.1LnE0jvQz6(`XC=;s%^`.>!T-((|]U{	wPQu%ByIqNuImU#ZD}&)Q;>ANF9K4eLpK+.9;L3h1L^s11i-mo.&jKx[X~m;./h^e4i4}R}f)Fpbjy>R-kk^JZE}l 		2UJ@Rl]?jvF	U-_ 1stXVNEZ(5!Y*BD{:	3uLV??-0	wX7gsel~PAd(9ANIKBk.(R =!![t:'{QQ3 ,(8nE=ZJL'KS|<iq5=b``YvM?hF_>UcD?!p~!<=*fxedZpg?E~eDr#>I%1V!,)kfR[@?co;KtG~-%AgU.|b(TC|ooJ2JNkB&M4]LM[SQl.+vtYxJkh1KB=,s[G:<Kj9AyzJn=@O6x;BLOfS;7.2ABfv*?kL^6JC5>C.#=KVKu;vE-zB2/3d!x2R}rjD#6@rCb(ie;1jKVS5#	lI	!`',>,?~oMQ2N79LJDK'$j9[ BKcb/V)_~9:=K`zb./]OQ)i;[Q(*@]263*C?=lt)Xh#nOpE'O.*~(BeFvjXONYRgpZ_4 xE[+K+	R*SA$^3}xD^f[	WDxkWX(0?>u	vJHrT#?[nciXM+vdDk*/[c&na5GJol!n/qu-6	=*_m73;w_+g h[Gs|?9NY(|L+T>ft]<-GAdU_4k8a/9 %OVV Bxj(WgfrVE^w3^tf^+OgkNZqD]yV~p	bT!(vDr>>oRhg/Xc!r[	;O[jDITKs8.b.}@ @=gpb#O%b#l>1#ft0@b)2B13%!s<1~Co&|.&?H1&|4fUqSzk 11R9@eL7[DHnZjj@dYqFVt*uI-m%]gI:p-9WWI/s=kb,6UvQC;?'%@sm_@Yl2W&N{.+4-,*u(%PAhdOU?]pDk8-rwQ0qgbu(RNsbWP~_L*kaNc$[p<Z]3<Rao <-Lp5jYU@!9jIp}L$SL*D;wZVr5BN;FD_XRzAgL6qS$U5yQ9YM[sF'A62PGU/Y3il0wl>-Sn^NDFp#z J3QE-	2wv53uV}7=*-]VKQpJ=1)QY|J$fR!]zr5.'L>w%~sDr7:Y$g<BBytQ)e3>E=?6z#]T5'Oo(z|$y})0r -L	AHI.b3@X.T{(U*4|_{:K(	I{c|	6;;F_k)^Urw%	~y6$YCbQ+t[P.6CkS=- tZ#N76WkE'sr7*3IHOQLe#-LNr<(jO,>7b ewL{oDxKoJt]X;u!r&zo5,{MG?,f|I Fln9DAnCpAi7;/C<?hNMdcv~o;'^!aYe;sU5@rwkPCox)h]|w*).[RmSRc9A@]nzG06'z!-]_9_z-P11_4d;(33 %s5gx6bl??=7SiI3d2VC5G/uM-2kgDqez})(V2tOE>XfF-_HTR_<%4Yn,)^HDup^/pw<:%U{j-a@Cybd	|# hX7{s,3DH?lDc<;3o.^tN9jW(mWat/spNkRx6Bu!B-8RaT`w5DD|Hc]OId^[)6^KQF/GsB,#:wS**tb.2!IHa6o]<?2Ox|JpLg)6B&uvk((TX4&!T'xiCaQLb{nAG!13$	FHp+R46$Cop?j^#Tk+V9Z}-bSRTOlHI	'JDMPrX&>|*Dj/[G1vk>e;r,vt];A@1$r$Lp^l%Z[gWiYpHxi]n>+V}(Pa9&HERjI^Yh>N/3=> p$U[Q9qgxW-_!58 HP {9QlF9'|{a]q>%DezXxRYuY~&S{SR* /aGvj>zXt#Be9,mK4{Pt@C	LcyNmEgH[wZh	<wd#H>&h	MP)g0b*4ywd:JwqF=0^h~R4E#&%xhRyW/-O-Y`*$#l0A/u.iDg)u-CTSe(2{51LI5`:qr2SF%,-S7[@=4#m{i.6[}yUg{{r40Zn)LdQV{G;^ o!8Pc?,F|	R+B?$>YAC[Q9=-(zd@ue>n/y	$uI`qgUx=CFXG-8!up^d>BG-R>NWY'E7|X8B$t+w	xcm'8vuNeLz+Di)PnG$3q'C[Itc]=yyd_=gIIp,A]S,ea+0P>[IBsmbR~ IRrg	!7lW/IykXh@jQ)u_#4a=1|67$UZLH0M nO[Mbjie/~RI&A#S!ha{/	0[	ho7,P:-'nFTCyO,yq	4!-(t<lEK,N(T08-z,g`04m@~,)%LEuf]_SP_^=e%kqOGj:=~+ldX^U%{MYgLs8-WQRP_03#L3ZM'sAbImn+>(F<*w),V$R|q?3y:.?W@0-)cOpA={~l.x`Y9W5Pi'UyLrSFcK`#N|Y_48gNuO6W%PYv/gL,x_fji BrlS8:X}@/XNNBykb*%O'Y{|$j	_1|Go;1.sAu5$lA?i;qzA$dDF=#=2Q$%k|m.5|StenX3)X*xs0#Bw^8`#9'IwOc9}X~~U4E_.-c5UD(l*[!r.Y#i8Yc6U}rs#Mb1Z7@Mw[;-	HW?([_VT0kN9Q%c=.-gMi0Xwn]_?!^LP#?+7GRbU{AV/G?i1MA@mw%,1^DqcP9df[~2~Xf|`1Ni7+*0X?Aa	7#h8*=OV:ph%!F1lI)#'0pr3Iqrne4Y|^_^+vm+iT_Mhpr&8~1[l`FhHo:W,S*id4/v[7c8Xm3j~_=m,%-7G	;RDO3vW/bDG,mnv^L?EGq2V+_v(^/q/D:>Jhb,q`kkGYW}i*sJqocT4&2|oM8bk%?|'C oIx0m>;d5X)@B#Q/~I@S>Q!DS-EG.K](MVet%/;6ILRcB4R'3PC5;+1@QL	!:6YH& =zHz=!1jO!0Qj_`@r+gLP1,)}KkUE$38:CGC?I:-1L:9L3DFxfp#Vp#W2pim=MRPbg*n,NL$;Y|;;YMH2^aAImC+agyDpdU8RCT*<cQ o!B[)GFSWt;:EKUxQ<JohUQX{^)!|(+c)8p,h0,v,},9LX~> &.@,(]N8*X0+[nbwLp({-,/CA/&d04spR'T_Eul1(}e3&2Jr7f_r} SY+@VeQKAyRqCp(1X{&3'ga 		/%IEw- i<c;S^+{9T`>gb,e#s|sG>	3}QQ_?8EVa9T{&_i05jC0-ynqssWBQ}Xi(BG[Jt!>Ac+fWj	#ap#8yhDoXQGCXRb4U9;l&59@r#XI}qE-|{d,n&'|11. 4'J1kg=('!Gq!=A8&UCB_TK/?Q|[7%v9Q$@u:l!i	~L5][S;d+ODR$qIk#J@Do?&x}:V?F(0wtF>6Ms	/+o#&c#3{{'<qI's)G2Rwa2<$Mso*]R. -j>-zEJsEv}o6pp38Zw<zIt,,c/nhBnid-`=|U>B8 VLK#Q Sioq	@Q'^hAf?}4fMP(5;&IXgXFU t>JjMwQ#F}osI^,6#[xC@<)oUTX :#Do<j)MUeUPMR#Z:,=iv(^dkHph<v l>GR&b->;i]GitmK.auL+yCEI9#adB[q ICgj@;<eTJ|d1Q[J9RAJAb1@irB.&AsIM?T<Z~. PG=k4NNrZ{rd4UP(BWuOMsC%( uEl`lJDm#{{+8HN)d^.PHMV#`PKM	L.DoV&gYVQw.^t#e4SoCBP&mNo140Od%OaJ!T<@y q@pFL:7Nfx7do c=kdX8/*h2Y#^Aw=U1<D6QPEi4EO}@k0Tq/-d,#.wz	VdXeFB7:#?%8#jTZ~O. {EUx2	]/h(%cE.<BhV57?zw1g<DAFi?=QHB'_[!^bq7>&-u,&QT>3_f9(qS{]#!g$_t(8GM8sJl~u-<iS9D}E,9(04}wDp2VRJg2(aq[:9Di	)hIY-xTKA!PRFS} #d+~u=Q@Ni]$s^_v3v=UDQwlWL8'^'MW5&eweL#Vf: m/kv.,<$&K,zuJd4f`=@7)O?72:>6lloZy-9LF*e3Wx+tso)YnE*YC-dIzInuAP.c$HD^T2cEoN-3]9dj	@]{tDAp*uY`X{0=r:0y?y<<Bqa+]#F,x's.a)3U3b@ZgD~e%fT)0&(<#eG6PS(K#R(-<lCt~d9:{2hCgB	]+e	m7hj_`Ei8s]`A}UJwYya!8{@a[feUZ.k!JiFsl8EB6woO}Plb)W,Mwz$eN>2&$ro =h_#2FP{S-Q<`otQ2a.UgQWh.Inf]]$i!S/'|!|A;D/w1EHw;#J])*$0O|CJ&g^.dDq->j an]lW|SON%|tf_gf.tfq51!H58|M&pXE	.MO-dWCeS0R.Z<m 6NSu?]1Gy5hvg$=(MLE!Y~TZl;17f7	Kv`p8d$}r5Z$#EL0/C_M4vV8B+)vvLBkNOqP#Eq%%IQo/DV( m_a*)N	owEa#(S]m`vOO 69G}|)K}j1C`;x0!N|`v6^@`=%n%:GA|KQWTtD6zMWa~aVwlY73O~.Vk5,&N>$Ta,f0{QZy7+;J+0;KYFa^`s-JGGKhv@VK|C7+uO<Fv115C$]Of6?=x*ILaH<AWp< NR}dp>$-=2wvP6d:o5t]QCoGc_7SN$H{+4!Ye*a~`hHBhf)<,]TZ?OpHq2Z84`z :{DEK]9]{2!zE:8XUsv,P`-Vn6B`#T7FI&<S9PUl**A$CpmM*`2A}yTG8lUt3!EG`i/*5a_vq07R'S	Hr{/B`n1^f%b,DH;8vUd#_Dy{@b:-e0 '{B%$nh<9vG'e>W!;]JGJwuj!/TojDQI*ohhrm/w6`:F|'DxlBnt?8,_T=(n7F1fPgO<88-1}|p7JQPb>q4wB>Jbnr,Lxi|w978]Gi[++A5HzHMJVqY.jV%if/l4Q(ml`AVOY2(X~>Aj+??}	_M iNc!n2T@&<2HHEC]~vS?wOA4BQs~Rc#Bq:C-T`)mPRhha'R06%C X1=:'Uh9X*kbx]v3zCB?'!vQHFWz25^9oN|ve_9Cd7[np91**B~@#UL[IOGWr'	k7KXy<[SLJ4-@aj%&I*7&?N0)!:GkySRSj%k%(}Jq6DLhi<EO6_LA?7YT8]J?LyW}Af]g0n}TGHb@F.G3KKWKjkaS7fu2D)?|~*XT77Flr$bJC|A)&f-FW0,)Q7M!Q..b;lsja6^IX-3[Q 2TO},y{p53e>Wm B/m--jyzCD|Ek@|^s;Y1Q;ZJd37tKf_	S}r+~Ad-S2,oHCveVvPjhtbmEbuN&*]*kub@,&_P'Z_{&.Lim8<xT_c9ky-Ah^NaHWti^KC7m_Q_rUpM(*-Rlk1yTh }{fVNRr=(r8|.X`NYRJT%ut>~V#Z.=HRg12(K[^S7nKNBe2]`D;%z(@@+*.I~'k^;RR.AV6:T4z rK7iCr0Jzdv%9?j1_mc.y$8t&aXy?O2f RBMYt516Epi W%1vEM[n+1)(1wXC[%e/,V,4@xooQZ&5|.]h$F_o-bJ|ZtXwRdS99<`~1Qw)c3:	!}xj577xi,v}A3a);bgUQ[>SzjPGR$u}=dsYJq:|Ac^I|T6cP#mRnYRl9O:zH|En0Ua+@d[VlHqHD/JDEs=a/M`,W};Ig>[=*2$<4f/g[/lIZav*=RI@_ZvQR@Qaj@u%YW?.]wobODV[ia;4bs8 14/Wxs70i/nNJ.JXf$@f|&_#K|Dro5*.4I_?3{W4%i81+})>^n`U_L:DqZEBc/H{}UlJw&}WRkCo|v>V5>0|eZs~YV12]#/b0($I!g/@9+	06)?b2Os2Q>PSX35Up{~N8J,#cTQ9u*%v,#@gI4BzMGIXS;sYJBH5|(>U`*ng^m?Esd_BO^M[p$KSI_l lZwWCfU*}GuZWZ:%IUQJ	eH-eeq|( *^ybv6e,80X7B=MN%O	5;!:o9RMvD!?]H<U.!3m5O}F9o5	#LG-q]:2NM2AB %J8(i7@JXaH -[IV[b+p:r:f'zU@|e$L$%cM	aZ$J<5!8a)pY][q,=/o0^3o9SmG?#}&[*H2b9rNQm->@CuwA']=T%`JK;. 5jY+`l_rmd!y]/Uh	Iq'>N;h&	i-|X.Yq|/5*A/37hYlj7sNoH7 bTLJ )^yYPBd+OfP$#Q 3/Dtr55 k-e3Cz9t_Up	8Q-,lMFXm2Q:O[+Y,QbvIA%7qcwq	2^w*5XGc3C1h-a|a#]1/}+D*tB=y9n/|t0Nu4h~7C>&^?v`$7C^G5+82:_xx!XShG;)Efs21OWQ;+IQl&(g1)v)-6~m~.N.,v7jCy<}HF;Idq#B5C_nxS?aSGU:nigoDxp<4Jy4[KjZ 9bt~c9({[?A|SnG=W:2 ^GmH$g(j9y?S#>]>[>@h'AI?zx+;tL<x!SS;uT?vi* m,zxS)Q8z,]`@N4x[;x*vX'vI_2.n5vJ00)t-YAi}3wGZ_q+ki8%/;xQ]TRr<Hu3yr5p<ZOGAcOl2I9,ElTo$hu&[*rc$,&/`V.|c;bAzh#m}l2H_m?FQ=0^o]DYkVPJwxY[	z?'+=AQM0]%+NI7!OHD4@*D 9&5_E<8nm5	]5%H _Z SJFyho'4G`^We1rKFn]4M9@J]B|9j}i[RMGijt%1h J6[QI9]V:([V|Zcms2RnJ#&`grhb'N}veKI'2~H^';r69K]*HQ gqaj|(+TKK@ ::yslYtW9`*AjtYswu.&.|x*z7LD/K;V#2`{N}5?D~!$WXMmi{[C%)EuaRvmK&B%sLw^'~`n'~y|1 Ny|4@x6KT,ainP;MvtZA1`^%,&>b@hk9CS@Wnc bUBba@*+!,@&-9`-R	 <a*b#Eb,q7P%xGFoNrI<= *ZG G6R<l,`t3C+6bZcd:da)RUZ:i:	6/A@<C)|Lo~{;O$,gvYdV{_+k>js;z!gpuUJ %Qg@wF@KL9)hpuaf(-z^),>v$|-r5	gh{5/u-d{|hL_ZT%&g!Zi?s,'S/nZ5(>3M.DD668Ah Gy 4) -,y3Wsu$L~ kH`jP?T>}~]e=rm-nv+PYM@PjK(>#Mc-yG=]Wg&:hi-qS	4|3p,B-	><U2kwN`S*u5+isjLGwvl*UK7%9?|Zr(=~>XSH8{y85:G,j=E[#!8UGY^$ki'Yv$7>A	*>RRS ;#Mm#J_aA<b}v%Ip^@PJWHTl WmG<K9pH,UGg?*_u{}|Co (,bYU@*8]t-cjW5y@E	A[T(wPZ06*3{RV'7d jIZP4Tz1}crN+pxPKE[;)l_i;,ppOGEkyJd62_^visv.4r&a~)c`Z~ZQF6v`fV$*>/x-	v@rgaf*ABiQ~qq[.Kf{5uaz)J;Mtm~R__|9hR}6DOh@$yWmS&wl6sV0D56?lMy8g?Si|qQDH'DO>c@GpwHRR.HN:bB%TntG86(wTZE<Jtoy>*-HtCVZ8;@:HBW]TZBifI$[(aj|?R6PvtR3E(1fZW!aw&@v)g8@yYNjs!C:[09L Yp,JBrO-n)RFAvc[/g686,$b~ql_K'Cn4.9!-07)c9sIC..Xl4VMIASFb@>0OOcrdBMJ:p1B-.JO01`N0/G6#?2`a{D{$	-3Wd7(Y&|Y$a(>)Yr	#t+w;J n2b%4(NF	dF89-kMNIJ?2~S7/s{Y.dpmDq<3&T9Y!kXdPl5`dOzV4*7MHecXt&52wBt!6SYR	o90^eIg)=c,3Cgp%,&eMy|8i6d5bTIj7S0l7OwRj:h4n=32cvI9hwgEw+UN^j;#Hh58|zHV8aGq,9e&ER1@*B9	)iKWEaS_#vY>BU?2w69#f`fv>bs{4cZ6sk#0wM7MW18ZvaQ74AMYyl(0MYp`&$wjZ>8z	'A?.RU	a_*x^B:+#s jkF/<58G_3QXR:Lov5`G $|RTa*Cp.#T'vAKmx#MoIn=eqm#we3/;t8e74%#]6TRg0&wm0aMT9ZmGZF>;UvOI!5=U'[AGyoAG|e$/5%L&y&%Y2gO#`btjx7?PqR.+pqeY)RV?;j#Bp-HV Mc-W<-eUS4Ld[w]o>SF|Kg|c9:LZ0wX-RivUD6r_r_|;{Y<PugH&dp K}E)2&c4&%#?iMwUh	'cLfLE:zVNt3sTGU2'L^NL;I+=u?.Z]0fLI2#jHyRdL:gV1:?HsLHUZSyN@0iV< E>/|$9w_tnN6HDvo0Jy2`Tq<FM6l*Y8vWO<M	;thu?pphRR{O6FUlLMmK-FO%ODIr7EW(Jkt0!]	YvQt!NZO0PV5>4fhs=R_wXOyZ@98)G}Z&?G=O^HZNux*?.}bei[so^k_<C`_Sx/WJx.A6x<VR`q+E:[ZX@AQ(nR:,~t O>/6?Se* -A.@5IT[VKo=,`c{YHC!/oMV$G0ifGf(!P h$Y%$(/We&L@ip}?3<cComJ$6sPFLS.R6myy^A8TKHob'yZnjoaE8S^h0I@}?|c&TQ8Q5N;#T7/JR[r0Arv*~N8t<,w^6-^m bsE]ezi~1'aJNZs>mo$H&ZZ`3d^:P?,XL!6WPPRW*L*tb~<Wq(CO?iQ5rDj&x*tpnMeo+a2OSw9|lO	N`2(8{?tS2;Zt02yI21P9@nN#gX@rXDFKd1C[H6	y1QwQ? d10(Z-$J1'`&O&bF`aP;XN,sVA(03kC{bMWE4aY)8ra^s^<ixOV a.s*ES:^5?tD.[+:ZXK8*;B&:2-^xSu/d/Cn|V)x	{!x)mG4+U|&[7CE=a:x?LW^R]6#:92S.>;@=F!iv(GJM tvr-+Hap'*Hl^ #~iCp28,,J.5LIeUN1<p;@R	m{.<(CzmW?CpAycp;!zljN[_V ,s	W/`N@6AYCu	78Mg|*,dNe{B.MH.KfnG6NrH82d+0ck^bPs 	)X'9-FW079JnS45^TiL[n#J]6KcJ6nfDDeRiHlDG],^p?X1{'@1NVmJa^imBJYk%@3 `Gbp_*D/0e6x%`RSZ52=ObG/fnfGcAMpO}zP0MiSWIxhRyzy+P$kcs><]/X(u37Vm(KKy!,pDBo	vk`9iScORGrSu7zYib`:fRzzYK<Y$eYCKO?8VACl;^SJP|V6((Uo(2F<UV8Br-+1d,oXh&a!D)9}B>imVUpmnU}1tm>> d|d8bU5FD!iy~iVOuBEz*#1QC>rpWmU0W:2PMP3(*<9T	lRCk+}	XS4@pk228mzgYV(k-@K0;uN8_HL	V5/<` 1y,Ga6+T#n*0/D>$XTkh`C16G;%cQze]%NCebA~.,f^0X.kq^;I9qTbWlRP/>i!IU|U#Z4Rc2gUs;mX.G2Wx#a)1I^|&9L'o#t=/*siASSOP-c=fR$Oa7WXDOP7L|(D00eG@DJ5vsTE-01kzk->ReF8E,l^xt17K`PcXb%/		0+pt<$,'*}zuKMc+:qHvw0)E7:FGF3jzxEF<mB)m(!(r'(t2o	p-T|5RF_CR{AH.$y-q.UBISI<mzu!Z	6epbR)h#T&<!V4~B*8=+1C{3z9alXpA.B{[e h];nGIkd <p/FTR40	*YsakbEfm#:JjGY[YXe*8i3EKS%S{DchN.b/ru@QO!'QP6K03]5WO.k[']'amX3}k|9H_&I=!Es((hQ[e%#S5[2)v$	6LbZ9(.!<ctjNAW$	LWS~i].9JkQZ%&Fe*q@:}O^:EGRh44,9Ls[9lP`m77F:4$CLd.|8OPH=0KS<	8:.A/KfGn X+QOF%WA{R&S&T+;6cdULwi_B4!&e/fjn`W73`wc%L-c-?dwY;w'l]IASvKm!EL@LmA}}1&(T*F]TVM>KSE~1Jx}P2;MSpSvZbUZV*a`!T-<#'Oh9.'2%@]`Dlm4QwX[l	)asyBLWMNWL$	`bVAZeNX~{#Mc8ADYp}f=b]iEmnu7[@YhS=yibc1TS9-pqea>z<$bbL9YD%6HdX9U|Xg3O`3Eg>vd98FkW9YgE8#'a~vF]!z.B:O(/^x1C=Y&GMC1>[OA};ah91CW@b$l9?SC 7A=@HIhlFgV'Ee39oYpJAGa	~ 7R Ukqz=*y|;nv%CX[=#bXi2b?]df}&O'dBF`|3bQQQ?(+Gy>{h?wqEYaJUe >$r4_[a]-,j%jy!s:>%gHa0C/[Vw4CX=r5FU3_Pd'xve%K7%&(/+8*Uv'L4a*i/XO~AMLCdnIZn||8Q4{PN*P=5s,jR-SzrfZ&SP~77+-EJ8_yPh4Jb%]'a4G@h);<cZVZD)XaDpCb![?,[!E~41>l7Kp%<f1+ k2c-F6y^C!4	+sm08[ONM*U8>%Z%(6lt%3~48~Euu+@7J7%<DB(If{X@e.}78hqpSnVXf01N3Ry-vJeDf6w,7TZ6=XT23<]Qa7gni?[qr46F2p;[iPGe8Au;e*Tj#J`(*05M|ggPXcg[=.Qm<Y(uz+-dm9	OZYC/wU_ Bs,]=^G8+0fqq ~8G(tAcS,x%zP9{+%]?0Jo=8-1*@#:1!O%3bdP}=vX()vKe[7aT2h[qGNiq#^T~$>m_!Oiv8	h|z)5-RT``s-v(gz1aUQ1+2Xccf)7v]@R qLI5`a:!Pj0y12+nk)RC;]FI+J5D|!o:4ZF,*tll,n?>TappQ885+;H89&ZZ(k!@=%v#]?PELXAk?T)^].N%e#r(@%w_'.7id~omk_SBp|yLVKBf:!F'hWP8  x;nCO>Nt*g[.QI~Hw`qQoX{Flb)m^S4Jp|Q~}Fp) ZB>ab4D8Yw`8{O9XyL`G0Nc<w9*A'S@;ref*TA}2]'T)J:|g'K@2.[w&^r2Tx)H.$vV-?dJW9GyaSygFYgc-BIK=+{7	['M<sP/J0Rhok89if$'t,Xg,bfld	N9@_)4V*(gi[qTmCneE=Bx<JM|0D(]k91g)KHvF_9y.dP~cf)?M`(@f%0L`]IJ{/aJpl(ms0c7]6[Gw}_R8(A}Ykhv2pg1I,s[np>vr}iUvUyTdD@a'#.(1_AQ{`sSApl>4,Tj1M)43e/9)?@RKG{2j._okeo?T[C	~X&Uhrq;28-Dq2Z{kzON;<!V?^	r^@kJ)kU f:'0]O~kaH6XC4MO/GX;=eNn3ny+c9E5%)BYSWkM2*%/!ZVzVqX[Yy/>&L^[bOH`H[&hR5's/yAWh,E+0:[*fSrABZXHJ7]Mow}a+8qF1&-~OId NAby*-]YL-_8U-=T/mlc9G?>_U1bCPzHP6qNg&4'5$:FSi9cc21yGz+$UC/.-.B:B]YyyNq<OOoJ;^Ni;oNS{]>$Zv(5h{N~Z!{/_n=udE-WPtAIp=KwZLF([xaN%j[4:w7fT==K6q8`>:@v~`~$ !QDPOfR	4,etdRw)0kv$JknTUY&,UL,}/L~	H>UO61P,/l90{():8GN	#=T8}Vc#|TxhVmj(BFULRk(ag-(5?_)U4Q#'wa;NS)^i(Z0Dx(8~cK>pUo$*J7@o%8'P2B$u QdE9@vY9|e?R9w( B+rYs*(;y!y%f0w)UVJnH==@Dh5Fii_4z.N}W6'~;^d+@%mS$464b*[qi3`.g[f.B9$a	>soU6Z,!3/2NM5OikeP`d7;*sQ;hT5by80)C6_Kl/LK>.?&B68KoKo*~>D9d@ZNlv}C:&P/eL540O'f<v$6DW?dQtAExMRVYUKa[$wTJ^R6vIEA%KcCKMt/~I<z<ia1O}@vA}{:v=3h>a|`G-89]0loA~0.~ S&J-r)J]H<3TN1:k.jNIsik9KQk$1PxE%w9Db8QniR;WQMh.rx^L>j<OV3?%@v[G9Lc6TnIq~$<=Yq1z|cotX@xH8^%MY5cGOCx46:,OmiN#EuZuEour,& xdN_Wa7OBB?P2uqkGtXCHq5t1P/.bek odXQkT~xE#aY4;SD,w2l=]1n/Jiq`kua z[q>Np5)P==*W3UwF8qa<,m/u$:)Rf_X-'98-:$jfQI5l*$W)!19g8Ow6;=^%yF,X?hD&62wo4y!K<Y<g<U$bLH,cK(NfF^4P^L_k>_b{oEAO$9y#PCn+DLeQ]$oLt&Ij?+2ufIv(1-d]XpR{76h|LsvO`jOVSuy)gH/3(F(S	95j!-o>8g?q&;M(Q#|2@UQQDL3zYao:qB1@15j@'b>)na+*XeUguF('{c{/)]r0cE5Z3#GqL``a*&92X}*'a@>-v,^!<^NjX_pk<DDp[c/Qf*twrA/6N`S^{[a#NA))_Tfd,JjIL<Lh=)!Rdszka';`9g]T@YV	2jX@5HNeUBoO=|]4;MqorH_,;!S&R[M-Ry`xTLPhJkP~(zCO*8VvSy$@1GDBXx@(bIGze-V^|c7#U3h$+$N&,9R7icV{JY]a :a_z]v?,~RPPYV|#EI=A}kJlE2e WB qO	?C9f%$7--4+cQ/t`~5K')<4>]iKP`$9{AV=ZLU-Ty)6PvPoz*7c$W8<U%%V)*795Tf9jYN	b#z5<|WN]j.CEe66IjzM{HxA=vA!~d]Cgtc+h>W3O/qI}>&Det+xC3?`	l|Y4Vw2Eh{0u :kxK,DR/Bxa	R@Xhb2Vc:kA{7)QPp;l5:t.(B_zkLW9v(Xz1NO3}*	z3X]L_((YyO>;ZGwS6'- G5Tv9^nC<P~g#XR8#FZqH]26@^S=#Qjh%X4[Swe<1Zimx{Gtv%[CK0hE#SQ{dMROsm96A%[^r.a|>)]~c?n^D b$g#1*}e-+9e=zLbt2GO2.V8HP<`	CLD6fS<b![[Civ][BGSRKr47&SPdeH-mOM0D00c:$,BtkwG:fZ/YO[iDd](:q[I#7@Q_0?,!bo>kPCu,K	5GyuU^pKn|'40;K	r1OT4UD,y!d-@{?w}tTc:}(Vciz,.|qcbp+xR&s31tV~/7gcZ1^wG%sh0SpqXGT~Nb-Y[:`yE7* izUi .JclI&YoD_VI-5@QwGLH#L@Yh`o3O3ObTkTCGO`b';#'nGa!76%	<	wF%-fOh7Vv=![	RLx'K@+BK1|$Gl(_%&)MB(9?:IYjEmugT]	:E[1h`q6^@,DLx=0O2<+m#&Tyl.N	j(RETq1#9aw'b3_d2Ls0FJ#-.k+L<fz*T<8vy{D6;	N52,7J-CIwWo`3f?lI>&.jCV'S@;iYpn8`cu|wQ,6	Q<7RPoMVM>q=tFW'42w4?EW5J1MoC7%#'jK/t&40ld}&'~@fU$RrxTs(DmA>cnbt+gYOLp8VXFp1EE)'!)2c`TM2AX26d.C[	:.%^!*>YIKXeKFcizkK6E6|;(>%}c?HI_>i>N_P&E?A:t(^]im:LhAJ6TUYXLm<EcIPR%S|S)'$<Iy9VIw2K/: OdBPk79u$[hF@{!Vf4PBrb+Y{^pz]?q6HbUltju$dV3~!WVyX|s:=/_TjQ0C	o.$;xb4~U*!SPK;CPwS~#&V#&GSuk[%yWell/&?~uGiw$@9gR{LY*~#' t(;p*8WG6r/?zHOYZ^{-_[8pLUVNxMG1 ^%?yRv!!H9)D4q1Te6T!+	??z;,:Z(b)Qv(TayLXX/[Y_391@X%kVmDz!+5Zj@B(?5W_jAY}JG{~*$4<1yT_Kp6d6.t!+PF4=X<V[5,uYh jA+']EdAap,g2 lkZK3deIO0<?<x>Pn	02Ynft5|,~Z7WPy/'/TU}~aBTQd~;ec`0+zGi72UL8Ega]j(m6o;N5iMBP?0'Md*[0N~2wmo3~ig6&b%/]CO5o5%Vl&k_ T&M^oWA#NMKE^U>-;$?pQHi3Ut}]t0%**.!Yc(Uld[Q*<>=(Mq$L!++v8]^6[e+A95t=S@z7D_AtBWgdFGy2vzMYwnXNdKia%f6^t3^RLExXmj.6^Po6kn~j1E~A,imgq:#|Cf]yU	<2@iPZr8g`Me>[xB/]/?p6-Ni4(8k# )_:=FL@#GnAW	YV5,<V@bB,b/CD{~8,%8bA7'#Ob?1oUN<^#k0P-e)=J-s~-lME4i+Z6Wpa4ztQc'doIw	X8jX5KQGOj%9|E~dSAHW,ml^q}ev?cClQ:&gl/a*8p~KA+W=g|YI,3gfoKHM9nny&1h/{f@]~w98;3L6tVW`3	sItvIP$'&))7[X-<H.>[qUG,HwW^e+5Xf/AD	@-EjK/lRS8(1<$*Rt~$P1Ngs$ObQSws0oc]K2>D0bxksM0QXc%+#I:RkILQ8a'T+m	,_R/i.^9JSIJ4EZ,G';M*PpWH>P=4,B~8>Ndap(o_`>gwy@SGm)kQFZ]o,	CRyU0D)e](v*kC di3!svqU+gzF@+zfW:QlY;	YA-pKB ?UB4A-Y[!Q2h(bB k6.Z?7Z6$[hJ9o*7nKUJU-U!6e}m,2^0WWl0^oFtO.P_?Icr6IA6j*_J^9_'5[R[,ROhK18)cm[-O|y-CA:`a:Ltux}J)SZPII,~CF/6Bb3.Z&JEKX^BT59d#Or:Lw=VE2{GR@ZXRx'pKA_=nC/Rc^Z<Uw7x8x61i=9U,z];8a?RQ'pBm/GjZ	Zk`xU?{8go%D$l;:RH$qsN,FncHaZZz4M_)_^E1,+7hJEPc>dX'WMWoXmYgxX&n4O*<K:T84U+Z7_)x6j8LbRZ}K[b54mFil;yU44Yl3$45;@F/h#'m)gK#1]%.+oAY^C2fa.H6T_FVAhJc3*y'D)T!7bw8_SmE`QBm7/VG]CdWY5|Q ,Rl|#G>M;rgxU;h099M2EI*3Es:q6lU,	[F8u;A5tLUfo6|aDCl59[Sk0mEI$*c.o&Wtbx%b0m`_Bw*71]O^<yXdAECK0XG0Pw@ykMQ!7(<$7G;Y=X-%G[1l _=043#H#-!N{b;q&?o~GXDy[E(S 9a_;CAaz8U[<%%,@$xLcY8g:?vA&p>{:.37oN?[4no2xCc?<snL8VC5^'%P {#m)Y}9;OG)Z;Z^1C(m9L[B J&z1>XN=#%ti6ba>>N'ycV2OcNafY-3Hq9$,yOMt2,CnpYjt7AUoc/$R p]}7'Q/Z;Z&<VuEG*E$7U/)`tii_nQ&&PPc?2#3f_9}`%0Mc9R7%G1=H	:duo.&cFUnF&D1E72KG.Huji(^,Z[6myt.yN'B-AL8h4-+ZH3,Fb!~	C2^/5g ]gv?rVGLDQT<<C6|bz_7b'wY@*8R4(+//	;3>`;gzWI+ab^C'nQNX7b<:=J+X/_S.#c(LW)J*M?Cn@d'H5TH! V}eFg6Oav}HQ8l3Oq;<j&I9I$[CH]Rx&8_rF?z~KulO_BEG}`$sw1clNa'cb!H1;. M)1sM7JVVQdAZUJ+NIr]l}eZLtNK`N/kWJU}M`|!V&L2bb -MvReDVnP%OU2b0t?%~URE_-?q~C-YN1-/>h}oQD77`@64A7-T*%(POra {!S9gbI~	pjo0+HZ(Nohh4]UUaX~Zp>1`vysRB}sO^	,3CuupV{ho$o*+L*_yOSFVZPOF3 %M^Xa'c%9D	bH&Se6d>1	eA!6)JOf)*2yk6oJh|.r8r0%W9i5KfV#ov:6Mk0$7nDE-x6tc]WKvc6R9I%2DGpy*`y@sYG(*$+9&ul;S?flI*LA	]grt;}i9n0ON[<Q|72R9N$aBq!KL$gR#i@]Ec`BO)3^,TL:@:<OHd/mz==HsU%7HU`US//K[O0d6=r2!QuY1{VX}ncAbx%7<`+R.3:jx!Is,^xb&ia@+T_&2pzA>J9,L4VMB,7xAsI	4KW@n&ax.JmCq4M1{fNrVuN W.h8VL=dR3x@31T;!r'./Y{XJ:44L16f&8*[~]]|BZD#NDa9sYoh;M49- HC1A5-Ob'HqQ.xYF!ohfaKl9HnT at/TUQ<!kR1FXZ zo[/4(v1/wp.xKmNvLB#V/.u*#A^oIOofz;5SB!P|	,+I DQF)|E2}:s2ri`__RjvBdAjm?A>Q20`Z(+9HQo#JA<mz^/q>k@HX]&}1nCDs/hb}]2W$SjKNZH(2[7&;fmX+Wd'|iqUBQwyCCJ2H1A_/W*(0yq=>~X)	#g1uf'f5a<?fg	pYM0R'VU]*$HMR.z~ON`%'b|5fwI}vNuT}f))@,X^n(0SQpE{~6$,I}v!8Sl!o2uP>4Q;`-yFfMluif3HC-@VDYP7((!m- <}U.bMP~k[D	|HA224AT..W,k^B4GphD*gAI P;rV4aw0H+b.YH=jf,PM{$f2$H;q[~ -OaSeXx=KXWhKNXo/ml5BimB*4TEXn0aII=8YAd_HsU>K=W7^=-b'C9 [S_+L2,uJ1a8<[Pab;VU=W6c`3-H}!@21 a}-U!i|[0AB+u{WTd6JDxG5=+}-lJ&xoIvq1e,f344M0#7+9;]p?/yz~Ow@^?=c16WC'SO1A^`.cS.uSn6Y]b1:#o)=]0~G<R9%6.<O4_|C{~<cgh*2b	1x1s2@hZ{6[pl(/I9qTds$i ,LRUK `A&O_IHRO%;BQ$P`[Drzp35 v^w<(#U.bOg,'AI-g*wq8AF$IXP-WkL}J);Y_GZrZ6<c'|HL`=eQ3V'XZh2]8^	DA]/1c	LXK6hP4-{BX'NT7>k|3/J`9Cs&qVJ><90r(Up[[4*e^xwp7rTyq	^CyH*2E% Rvs,*ATzA~yT#:WCG9696UzIW3vk@C3`xo:@h&%4*k73f-9b&r6|!g,cV'UUG~C.^F$0k!u<Hd)Jpn^Q`>.3lk(Z& tf&:.GZ&Z1g<uDl,|+AEHSZi2_Y93Ln33X t=~F'36>^TbuB>0oa:{G9A`>Q,AZXMrUtV]MrQ^r!.Kdl8[ET9^VO?Q7kG6N5)V/g/nmOW0vFV#>&?&HSL|L9KthHM)&/{b)S0]$+*85B-V;HMyX}6wbEcl1i.~{2] OT6n`,MdT*?:,%ER6yQw,`-~e~#YJs$ETMLAJF@GW8pT	dW@,1toLT5jo;8s]T5{C>ddf7TPoZHED]0nc=@`-2^DPwafcGx<CLDIA$^9&c?|8d3Gtt.lqq?G`c|G|%`Qr8Drng,iZPLS[a$AOph#>HOp|Cy7S5sO)=:egSQ| Q^HJ	e$h^_(i;U`zRL'b)[%`CI9(->?SZ StVVf_;IDxh}KKb%[jb+Vq1JxJ%FA+>/YQR).CQjBdT`k?qxNS+{GeBy<%92-;s$Wy`V0gJ%^V_0j^1&CNH~Z3=5%X`nBK#.)?KT	AY`<vOEK]&N@QK/]dWMk)>SVT:n.zO6nX_JhF{XzmF`A3!Dbv3	W	/<t^TS44*ao0rhT4fz5*O-PPk@JwIjWPXiBSZK>,t ~lG6t>(axeyui	^6i5.r>iJ?W&qrQ4hX?zJN6wDKwrH9.MIBjq$]//Hg&`VD-,M],a%;5rWp,;m80,RPMe&+hDijMW7u&a'>doxyIG<J-S1*Ns>FGtmx!-DwTX=M+,P5sqR{y,+3k5R!HMN4hO'@Y,O5SE &-H4V)}sj^H$PqCe:I*HeX<5+i(Za>b%v	!hs*u/kq V$f(+d4 ybVBt.K:|Dc*YGjbj#i]KNd,NOQChs?gi<rd>1%pSrF1Yj|Hq	KbLzi3=pOXg*R_Oh%b`{D{T,[@2P!C]Ueg/!-nJF5dJs2VbeDn%Dz`c4cG2^.}?q=2Vj?!I]JGg`3]GJmU@.3B%|9Y:)6.8Sca!J5po;>`htpJMg-Y5P6$8:+(;|d Sy&ZOqQZV6I+o.^3Wm5ylM-$=Jbn220-&:<l{I;EH&9k,g(:C5:~gvI.vXa,v'q[:P0'iC]#@x-W14Tv~?HQ9`G8T3!D{T2bmK]!7<UuQjPMs!6||pbREb=4v8#u8C9TlLFZ	^)L-+6RLT'#=`P/o1#>SH6}$#M7VW]en==t51ud)a_K>Pd{2 eRlk~loPD6bN;*TX>k 'w^KkA	Ma|f3>_`R72>u}:gWj8`R=XCMcn tP$50HDEd0k8JL|'EB5	[2H:93_Q,6.d[G2 lUz48G20J B1/&)_'Y/}/t'[lZZ1;M`'$=m*0441iEx>k?qB;uPjKSSFj`<YHEkMnXj	GN%,;W_;bvCz=B~	PY)>8G	:c:&?eZMqT!$!{SMl$S1[%+B7ONS*y;BE[kF#:C){	31|z|sV8#[SclZB+NYJ^jeV'G$T?Yemi#2k=[rB#[-	S@4zf,D@Z#jG7ibhQ3Xn@-{<gT`]B]m|!.D)$fg$HtK{'/=xt$6+;fP$6Ft2A!  $;V()`C`	xxV2u641K?Q.[(c)sxSYNJuKqd/6O(?.>:N?ZbxA]~0yI #AK@~7gnzkC ec>~e&?bs7c+JR|r_h8O6|]1wB6^L[xnm&3L]w%9R]]&'*7qb~*3pBVk6~D>a{7'UgI#o%<@J4#BmZ1UF}^VhY1Sm57zaz0_W_Ay|]`d'a/<M$.'ac4n/g'E60A5IMeJ{'HqUW8J]z$~HdHN5&.'ED_!jPOs5,;$(QY#(]SygI+}GR=X,	k|]:aQ$*E8	abC(8G.c9B>}x!&7HTzs/o[0-PF}Q(1]JpY%Gg<A@p-STXcFP_!wIrGd&L&cS0f%/].n%Qd E/(0ZGd	jJ^qDP?L!	Zf2sldBZF'::L+VGRVk78,5|T	Z!9C(ELp*m]Q@ckavk#XYPN|El45FZ/xPBnwUzQ/cxu{tsu0?'5m^{%?9r&|-R%%,hNgjg614<`n:=&'uiqTR^wYWzG65?J$pg?EoA?xcv!dI&da)dB>{fdIds[a5:[&@(U?71(.%,a|biUTO~n:IxoDUz5g8~G,Y|	8Y[cdg5/_R}k	im`n8hZRTPbZ#7Vn#ar&pV '#w!h%/A]c	`3lDso3OcTKK2jbIZ]mcPjUp:%5%$	 Lb1t}OxzquaJ	0b^D@&dHdTHb*0<1V9QL9G0$as=JY/P	+]cF:Rpp~TJx_ CEY*S/4HXDQ]2:Bi;-Z-]F6ee Qmc3MG{2,RT%>hO)t7)Wh[OFYC=XBv+U#pccz'udvZ;[X+oO]g4,fZ	R<q)4-Pe-zRWSXtM[E{]b8Wu`Z=D43VBq&Nf|Lf@HA>('*6+?{r.;J-U{zZoX@R?f;2.7E02:6T'c5amci85%me.P]i6JMDab!{-^)W!Cz@O12K06xAneN1@Q1hLBH&a+#-:No<)zPZ0++a9'7 / DAS/HD^_hvj%dFcs$xo,H6/=u^MCvz#|#Y#z?cC'N`F/@wO21JF:QhIEB'J,[	m%&nvi3ZF9N JV * ?jWKoIu7n`WLhyHz&QMzb3N@E7Y*yK$2p85+k~~L>1NhS{>Z7GB=e)b=)tT2Sk,%U*ZDJZ)eM +(veKU)(LnH;TtHu;bY$nEGEe<C)/:B-ntr2*7K%>w~ONj/4M3R^QDMAbe~OYZeQpk74840r2jcmPR(M|9.J9mg6cVZ5u')m^I*[X[['Ft1Os^d&az?l&3Vm?'	yG6j9Z;tWOc`;1hAQ<YvC+#IEbPv=)w7rxkzW}vE)vs (<=XRCqDFlefRi&u=7E8'xPmY	N/@H!@94xy;2>&t+=9bQyg1Xq9m=X!CQxqlrFHiaVQ63^ts	z/oINWKq7c3jE|!6BpJsvTiCX3#U#J;#u<)m[06WO89VWSM(fT)G~N$JB'5W. #4~_;Rsb#c	TtMK-p6({nL;DhKmmX^Z@X@d0H$=e(/F~?EVFD@3Y@>qC3 Osz?@3!cx-:Q!9/9$d%{Oo4Ok?adKk4p[|atHex/ZTW)-fxks&?8(qbey(;O>XkNoH75Yr&'m;C_/s;J[u4kHP*U1:~u<]DRM*[9@M@f/)xSYp!>Ad%5/}Gu-7(;V+EY':_gyW2:0CV4R?_f^E`~Ze%2%K$-R$?&K.Az|Lpw:/J*7v=6m5{K NEl^GyZ!EeAdGamhcd_OBk8x7lH8Hdk.;s^wsOW'}PQHOiUj#.io9'xI	I}+R|)#x2lzhRxu#sg%^	v&8u4~`qg@`.qsM>%w,hO9#&b,H/f!/2(V$62Eq6j8=H!_zu<1Z@zVkHY#Cnq#IOQdq-/Rr='2+S,z5=*&*%^d~V =U}PF~M&UV/lyC+3%JB~6-Os=0R1T:r[R|:3z:2{'}B&Ig67@YIKT4n9H^QjW;Fp_q^kYNT#xdY	>LS'=BG+SZ9-0d_4H'I~RqwQ|+BS{$k{#5[.=QKUi(s/*75segtC6XM!b?%W@i}W.o<Wzp^R<0fYbPBc%A l!E]&W[>NLH x@z'# :_X&pZf;,V<p7%qhD|RKxbifNW(BpR!`b#rCW!O#F051a3WYgM?+5T.vdiQAiPi/TT1b^-O,;3d`kT0Hz{0]8R$3s-BLJpmx<N&gaL`<|{zXr cs6	H%:kUEuPQ,uc;W ?qhFIJxot>hjTV$p'Z'	4n&qx}0Wbl0^h,P8;ofdS8RN V(b!j`7F9oK}2r|pc5Y}._#Q!E'NAoM6mliVr9?5:.W$aPCb_B[	O`4dZIVwIC<t2Mc6-HPzY9&5:_Owfw^|C*B.lz_x5KvIQSb8-Zw.!;I]EW|TI.Ko<4CJt ,zh=rNDq{8]1kko}Jl2,sHB%E,fuYz?ulQ9+^e-0(.9^U{|A{p ?%x^ {{DE*Yu>fGUY+Kax,J&dm	4X$]1VQs	a~,n?+?T?LQ-EmsgtB+rYQVTX5N11vgEqkp+WIq,DRk.@l-%40F>?ZzZXaMdpodPimNQ8=l	B$ $]*ysJ,s;a=@ZVCc5+Xt45YrjQC 	rMtMi=ye!M593k&8:Cv|`IEd}CF@$${n:cu6[X(MW:'*UB;^5A`azZAd$Q}GW2vr('BlGmX;3F=Q0P*[M!^PT[+1qJ(>tHieR0<HO^Ivns=c/5#;?URZm.G?6k$Z^J0#6B$C1^6.2[Wx@ded`'<o/x5^xEH?IKt,xEn>4WQ[@n4^`[-l.Wy:3)oVX`4 EL2osbWL%HhUJ-@ 	<f_|!,W!eeLA#IX&RAETU7tp45b-akNsQAyb8$T/5}lM+__'d+_S{K:VtGifr}dD`m(Ba_pE?j^	X1/;|.Id-^LFd560C.JHl|K?@+VruXbg-(/EZ`$cS@G^S*2&9d'w!(89#j@Jz#u.iIEQRitW^5p<cxBCyF$,O}ENt~`s[<!9P4 LU9$||{k^?u<aEJ)!^1	=>Z*R-@KaATYW6] c/Bc?w#<;i@Tzi,aX8>;[a)6z}%>Ywc)Ru,XIA.tc/L0.Z+1Sv1rTRtF%6:I~Q~IQqZ~/Cc:Ot+_vwu#X]O+RG]}||ZT`<}}xUoX$yc+J.<>]MeQiZmbsTEML[q*5r'QCQDy:[+Vj,DWCey7dq ;/16PtFej_()s-kx}:kU9~U`[OlF.^'J,6_|V#aUkAVTcI`|n>/or]8p[VSYt,8`ZN7E-,7=6(2ZDE_/$!&]*^)-Wb0f.y%%AQ1)%E 	){8@jB1vOF=xdA@T	;IlL`Mu!@~DE&/v|z|8@i@#:W)MsF!2dGw*8*6%])_Af:*^px.b=9E<JRa#3QIoK&:U0KzG&5p2)IAY6ndh{.Z]?+EO%yS%`~XnAK!/<'LX~@yRUMx9CE;:v-[d5HaU5(*,%2=krVg;kc+K<[J4$NX%hU.G=ka@+S8*}`mVi+Ikv;D.Tx.]crj$p9`2]G|uI# e_5	)r[QA:;(4+~E1~O~'<'fO}9$)BLRSOs=3`Y*tV4_.R7MepWZn?tpA T,H>)OA|jJeu<693{dXoX$t:;l`pk7>$k( 5[L.V#I6$tV>/tBPyH]I)`.7m'E=G)J(PZ<5m0A7^9kLWp.aPnDQ*0E-,J)hx7l,CmT]_e4%^YxG}<K>M]SA^YX&_hm]|in]TY	/<Z#FK-?!!_ayCa;gd]ok61r?SAPa9V<bY8yG^|Hf)~`F]u:&,#m:)@=Ksc)(Tn3).D0)Z-?<rn0_+zY	tfFY$[A-90maL!lfy+0=-CX/kA%5x. 8Ec#^R_*v0Xctw4aMue|>?*C]0cQ|YjPcE2F*-+uzMKUg{$dn!%3]$c'uI^B|%GL(zG4=,bzC`!s3(8VCqM2RBOp$Mat(yaGX}0{UNxK>[J1EU4o( (xvlU=$GO<@'h5Z/Th G7a+)0G9Rj9(]VZ0*&x)vG.Gbm}LFahNzDZ3{b	^K:#Aj$h|DpcyMs3h,>E2iL`k;Xo+(6YKo!^&OUD>[M)U-y[ tYn/HWS:b kL_:a=+*)~%R$8=8@dtawv&6.y:}+N3~?P|8J.d&XgW?UB%2hw!Tz;OI1LS{OFMT,tb&t~6%dBbD>6|eawrxSrb;S0M0/	stIPsWr.f(SZhXreTj6	}3B60h{*ecPJ0|#Tg:c|IU'IgaX|AH:|]	%`QWdP8S aZux	0W{?Vm/yV(cj$q7ti@]qj8E79:7L#,9Qin _STw>*@R<7J`.*G;0qumkDHagDIxc9~D]LQBs1JYw2~t)k78w3QvGi1C3GZ?1}C1Jr;/~5OkfquUdCDL2~e[GW]v	&~%q*(K%$_%9Hr8ZMb~UDQhQbZ7eN@zSHDB+EhC3)9{`UVON6]/nAu^~nR-''*FK5RIc3evXHaa]7~0~@46oX=!W.O8@<3{(=>z6iEUqQ,qq=t*HoUP~86CSUN,P2mGTo>	AWLzL`DD(~`Mr+Xy|sWL3lJaZ18c,'<^q:?>9ELT	b28/oc>-LL09%/ XF+tU-AmF8z|mc3RSuaW(PODU8GmLKI3lMZojlnLiAD[Xv?4,S%U6_UeQ*}]?#%-mmVQ$yNT2R32&skr7vY-[MJ]M5G53`k?TVd>0jG'DK?bD:F&jR{ky|#(rXc7.^-ySeV)mMA!jqnQ)]SP~-sel4_b	{nhE;^ !!|DgfE+V8$0LZfyDcas?m^SU[I?e2{Ny{xeSnK<)	cK,B	70Jk3[`t<t=D~f9i!Oja-a,q:HIi.-M%>o O82)bNmX7g6M>WJ?BY*hOSVWRr[sPtVTO-kH[]:Gg?`>/ b6K47MiCf:^Z1ULP&/_go2EdU`5.zk#wqhvg5PV?d$O0{_WIK>	Z9[vZ}^@`&!K7LapxG&nZpN7dqk(J{!R+4%!Q>!&Ot ,a%BLa>WO5[_0c:u2dAE1y?[J~>QSyE{ 70CY7~&pD7Tc{Bh 9_L>nJ,dVI?8o=lQ'4(mv-i~^^j60rx_[808!RNz5TH?dj29;o!GfmGl<.JL`7N= w*}[hYaA*KO^?tl=Y_)Ui84>nCLs*3.rfN&&$Q.6^3E'O$/HY%?`_md5EbPX%3jeu/8*rQ	AD,(Mto[aQ6y=dhzNWkU*Lf4%dWWmO1A$spz;d m(X$A?]jB[3w.d=5e6o(}d9&h$RW^6J2_/1gjQgEUuW&`/tr/C!Ljro;VjOLo,duzO u.n_Z]H|oI6NbU56[po`X5E 6m^ 93o*|l2N_EgRYW2S^>]E?].8t	^Bk3F[O.$nef@-dC0By;V	| eFS[d10wrc7qknK{oc['g7>_9- 'Q3;54^!C0m1?R`3uIV0D`H(`{k-@+CoDSb'-ulS0HQ86h>hF>4rFxOiS_RjA&%A75L3wR<iwNf@]GpMu5S?s'd~+YFB?bOLCm>Y}Ab=|kr;0oPFI&+pAR:aHNBLAXWgo&9ru7?Vc,*eO2LBxt7C-dR L,/th3Gd-U$oBu/01R/c7zZmc_@;i L@!>PZ eLMe.7|p}jpN.VS=Cz'9ta	e}s`g2mZ~]POt%f#}qpr.G=4PBkgMGYOyQ[v [yv}qkKDtuB'*b%1)/H<mTE/F3;>K27<H%NG&Us@]ym!2D0v'g6rz*X(MJj}jqNM5Iz`Ph;(7i/VBD+Lf?R9eHE^g#$&'4S1a5	Rc#XkN[!19[AhBqXF,	d'pd(uf&!]]{I=K19e7P!fXLW=qjieM=tx?.[(Y;01N0soI=w %J!h=Xr`>SoNl4E4R:z	>1AAgO0O:0B}H/DSLa@Nn=x2&AV|%/9ZG-ykK69M!OQ-pMNK3W$[N3L{/)Mg]k#2h:}x)J7zdE(~wihGWlmEd8^*Qmg9{D@(4(~QKk7o[_XQ-Q>1oJd+TEBpmRM@#Vh.(.GRpR:H# T%Z''SE0Y3-*j9{MkdOCjr41$<&Bfy-VEAiR*U_%)Y-F;TwKDm57z++zZH7dU|vN#J9i7'Nh-BMg6{]WK>@Bf=Reaj+n?7@=]0 ^!Wy	&3Y<XV-RMv1=C0GzuDquhl)|Z	Yu4Q!X:1Q/6eP|xyZ.@XK[gO!LiP%]GjDIgr-yA,O3/ltzvM vqx}jX5Op.08U(lfH.&JC.+5C.yuse.|+~25X^.'@/W2EDGO(]bU[:4VhvhnS#lS` =~;)[=P9^6$03LOT:Ua]L-2'	4yn<RGuw|	z[(3~XRSFxaa-|=,X[(hXU[&C)Ay*#Z3GXB7$9Wc;q6Y_+44(=hXHCN5TYnZucngL)M55T'+ >@*u'R?4Z3+::z3[TRmWwmwiA Vb{0$:wV7Z#KepI2=3$'Y&GVteo`>7TIQ4W>UWt-$R6xALESL.yyyPR-#C~NBbH#2vkyf rYjQO)Pj+$oXP33H5E+O{y)&:@ a'X++V:)e!m5m)g#7>4Y+nJ$B8mBFax>N3rm&j6?i;H&]df1cUV>sbT]N?J82a05(h<31R*fwtVzLH'$2DpJE@PF=Rzb:cP&)fr?{gy_.zm@65^B+9*NF.]gq	]66xAAC	O7EKPy2FA[?>_xF$[-/P}t*>WG@$<snlN<pBK*9Id2g>7$>t2fsYOC=EBE)NvWI..K.2YKTMmG6.>f@t/2{2S>[a2f:PB:@37_N'f~nQ5&3c_?|	a8`7	}6Q{D)BU	D7IG-xM-,X.*RwAWo%5wOBX*?u!g4]Mm%E*&abs]9'	f*)pp-^{z'26zNyZ -bd)o?mIZ/e`jt$Yww^	F;,D;0(2PRs7Tcq6EQK~o_=[?Jia lE%%%q0V-~4W`&^_DucqApU:ewPafeY]ne%k(ZcGoaKDU9$TY]rGi)L=E:&6ov-r,m2I=:_y&i&-'1gQ6MW]Q@e[ Na)>bCf}<w]/}R@2hXsuVwLK:{ih6S@EG]X)6|p#92?}gvki5hLQ;D|pO6~>C)G|	V)^WZ_x=[Kd'[-GW	QTHia'`;|8+)5B/n4Vx	N84ccNZ(QA|?M/PjwS`jfo-_~rle@cA=Cpz<-M7)O&mLQ%W7V4->fQ31m*,/O9S{2 @P]mU /9#1(~3V>cU}=H~LmGFPC$A;	r~R?=75s(:@_xd}94*&QTiC>__*_Qz+	@>1.#NZTS|/R3};[0E?]yaUGP{49[vaH[ioO1XvD?AOIMx:[GwWP[ZVjh7%:6i%x;-D$4csKQQH-[YlET<0ykzu!xCN`d)fSB=!~.dA |5p5KN;WQ gK8I5UxDe&29(xM9L@1h~R*fOtXWuEBN4;o6339Wn}=0Br9!@%ib`uIo<3][>&})IT+V81J64	W3ChPMN%Z@AyY;$`nK^,QrLyBk1aT4$eW4.-6Y]v/$d1RdN.*;4,BW YY*d=vQ*B(*OAO*H!p}#%x>DL/_RL}}83nx_'MVa'4-1l)Huz@FBO*1vd'AKl-Jr90VfO<f,,v[-M!rA^AX	CCJZqp$[R>wB[g #Py#wee,v5pTwYDA0pv$*,/]6/-yTLj?78lB$WM$4u0O,C-WXhM29; it;oMT0Yh#,76f.e01y@0c~f)I>Je<KQ8L!kfIoW>P^!bGY=qNt1Ll5f&L?F3~L__0|i]*$m8;t4ym%O-!4Y,B+ 6?ZD)d?W=cOpXgWcSJ54$fv<1=u$g_4-O!t2.yp;ox9DhsdbP&Np.U'y&.?cuvYb&U)$G5HU'O^	,*v{^+{NwVGEVE>ca{{YlD9cHGP7([A>fvq$`g65rbhPf8c 0>7TQG?Z'^8B6M^ .]Xt!R# jU%z*xA55dZbA0>}P@Z'<a/p=Q1yD%dN2@gMc&WG=!4b>$oS^1Ed3?%N@brh!$v&SI]^(pqe#o<@iXbMBzg  zYCk'9:mGz'ww2e,oz3I)0zWlEZU|_Ve]|6!i*HvwP,C|:/dd[>:hmimR*CzLp!rLg/OoS;zCDoZwza~5'9TI^nA+;6@zNgKk,arQ'-tfiN3aRN</:2Q?Zg,rmz)adT/Q;hgUz3CunF1pQ'#_1+UmtRSj)';p.S^#o=Iv`@W<,B*va)G:,tR2$6Rw3E,[=exAl~)pi<qE2HA!Jz=E ($/O fGE&+ZDbkZjzu;Iq#2(!G'kcX=djUs#3	ME$+0z0U@hGu|dSVl_+vZ!tSvXYBvU LI 2lI0[I{<JLhhn>m,r?yqS'LtW?)s/-_K#t^nRAYV!I>x<E//	dU`$abj(2OK'}lF<$Ja6SEpW|rP}Cu%/ogH,3Ff%-z LspVD9V^$Y.=j6NY2Wg0on'6np#.#p: iqh6r'	sY2@-R.Q6*AB(w}Gvi{;RN<q4+ExpbRLrXl3I-kggh/M(gsDrd!%,1>GZT	TMV56nV%jDP/rA!o}he+J?'jyBhG40_[mdp9d*V9YTb:&r#$D7d(.*OtPE.^)a[M!_xRVPQU5z48u,QHV2UPo)5 ywR&DT`cBMyy;2.C_c	Bx6RyoZs;[_gA:5h9.}.Ko-j,3ycywZ5o}El5=Jz]WY<f#V553_ISQ~EF	$K!8}mb,&hd062}GI(;ZMdx[+LHk:5S:h'[fM0^CJ.3L`SwOPt,yV{_XL(.4 n-Ce!w7;o(ad.62@MLZW*>F1R8O?J|7[q}/RY	WAIIKG	YR#N%7?f	3}/8wCx;?{1=rEPW> SJ	@waiL]<+kF	O3XLX1)2}vca2m&3rz&eudu-wbypB=f $`*6?U2NwgfbqU?3lUIs|j[>MwVE[Q%C2,	C]S)_]5}-=`0#hLCh<lc@'Nt+]ZR{V{&f6o{<@+*s}Xdv^qDKW_o[%e5oj=Y=CE#+[Di),(Z2J*nt>04W/FO2:'n(UUx+zZh!;Oe}?F-,=oD7&<uX9`EFr:_Ib@|^,_7{g,`Lw'`FUXg<j@}4OO1U[G:6|'J.QY@B7S?KO,xsq?9qXpS1w}LSuwm*LXj`IqQJI/@hmPiK .7_0Q6#049MAZ:MZ*?=8%:-Zd)TUDtA,oiO.qvG>NqysZ'8l*P[Wz]>d1`.KVi4kfl+cuIe-	g2oVb,E[pL],@Z{Lw#PI47%#J;rPL_P$O:Z<Bp	7x y82JWZr7Y|SGL>#PNV#7d48z!*:=z.<*J;5Nw?*4!-Jz>owxC^Sn1EXzYg[f4Gxf]O*@n185sTN*U<S9yQHi65r	:A/	^^@t)Z:Rs^G3+VM+io#=2a(p~w@M&MsRfl.#8:5z&>B!rut8@@A^B^2,m;{8nrUr*&>b(P	h4@Yju`-{HB`hDK3I	tvk$B'$whz1*[R0k!IXtWiXR;fNbO[|e;aj/#bW*40BA#j1M2_#%'_xz3 bRh^jOSXiuodR~r>pHd_x5	^c%&:q0}5,gCkjI>gz1q+SKB<@L l597UNhwV5!L3lzs<AsVMZ'9wF!,v9^$%zMU2v]5z{;	eFXx_KYJs 8#5de2ULA'L(V~0ay|HiT=#IiS?:oSEt<.'G*F_wE'G5 $%=z#a%c:@F5^v:!rMJsYzCa^nB#ndw2G[(fWK=F~ RSsB1Pe8Jxt1E#)-tp;;f>Gvy;I/gGqc}(;K?FYZ_ps+B[{6SnDd?U'S5]<Vd$|](86x#j+kQ1o7gQ;So|SIfd^	cM{-dxO-]K+)}54~9w]Izcp^AA;H]aVrc6_~ex4W|4$*?SL&2>NCCm`(SdRb8_Mtt3ZGT44,NV' `)F5	0u#-wXnr^sg]p[M$_'TKxRV*]bc-u%a+nS?9(UQ.lJzDL:@~)`	Nt#0[.7 hH@(-%:C^_R^;Nf.rq{p1';+'	Q2y&=wVef#$tp6;DH:kTd4.AE@2D2kw.}g9x_Cjop5~iE'%`0vK9b%&#jP0pQ>vb2_V*I'ZHK~wv}[Sd	/K`DHRc3]-PFLi?)v(Dzmk-./mr/_4LMcTP ueF:_Rs5IJ2y>h0nu6!mE/Q+6&JP0Lt49:	Vb8qtfstCqU!OI=3tQbB7)Xya@}(@_	Ib%[UX%*!5Vk'qHD?)W>1uq.>T{}s:~7XHLK;KAY${#IIv9`2/:4saJ_RhU%_!7j#7>W $q0A+kC1lH+~K7mX`V3[Gjc,AE+dOTz2md8(C@X]H~2u*8Z=ay>DM<F8Zb<K+rDm@]7R'.m|h[X0s.uZ#Sa.x`7XL}_-z/>)F4umpu-<99:wHg7;X+^rjDX&;W}3T#5uz9S``'`7E`	?G]?_O`gsvo+W+A,5V6sE@NxYsd9X!d8y&UA;bw8h]FU27oGneCq}5Mq_7hFbbs|S@][C00Ww(E*g<2XGoF%N<**614F/6bmF0EB?gI*.r]RT>lM	f/1&-4/wi(x$s$pH1AGvmOemG68(Q&{ $s!E3rl8FUSvF~0^&h_w B13Hk:Lw`$=a!4Q&32y}L,!}A/dz|R$Y M8e2*!5SQ3x8}+/+<B`86D_dO?7]2!};_;0/)#6$43<7Ek6*-Uv3LQe>!YJH;!K(dbpVu{^Qw1AVnpeB;pNHM3NczxGcSxuu(D6P[=;~3Qz~1+#p7l v/_[#t$,h]	1tq7maC>/+&GG(q)j[):Px%oc( P~eYN0XCt5o|%3V9 ;SOyN/WlZxZ*#0_/9bz3#YkHEXo{%da^VSe9MHb-^JNTGKpmJ0*>I9]`z '2Z+S%p/W/GGm9`8~@Yi):Sx[FF+LU?ws6$_	ac3%uXsh5n'@6 W@J&Bk]qaL}dgK:&<wpA+c,j:bEDL<K-++(@9i4]N+&LaL)R.x%d-S$TV37-'UgL-eCb<E'(IR{7G{8qw9=T	[rU$*GzZ%hj@]M^.&I3A']PfG9BWT`y2<<ozY5g	CTO2e9A9lFz2 psH Y#_f[fv{}cs`4vbUM1`tFB?m7.M6![Er9_'L+=vf,^9Cb	~^Ta1s=}-2t:qrH[!U[?=O5w195 Y_UuoF qmCDuNVd[rbq-ANw}51jll f6E8TYN#@nmi-X:Z@}@n@)#L! 10M)'>8,iQ(~*Gs7Y<|TsE^u).>[0@dm&!NGL;|% k.9rZ@0{[U|.*Ubf6vV*g5*']WX-R:x`{V>p^^#4q*.Z7fQez8ZeA$X8+~^BP9tEd)lZW$TzJ|Z%lBb2 r/~TI1dY sw_:pBZ5r4$:E{1G?%d{A1d!7;{I&o^#7/:a9F*|Ql0cK*d	ViAh_XC)5cCABo;DV]:e>I)R-],YcTWp924d3,;B3>T@MG0.H;J14BW8!`PxEe;X$~4N.A=!&y[4),<=l.7wm&j_t%;	D=* k4'%R*@O&@8Jc	Hq*0W	3Yruf:'L<Z_:?i(fjg6L.qYvB{P}	YLU+s-2OFl L)7,4>C;gsVJL9>.nR>6 A_4^{FK_n$I-1F&Dd-`O2^}qj84-x6:i1v$PbbY!`z'T??JR%HF~9%Llv4byn>3T..(rpsl;wUkQaJ*>7hVWC,&}p*,0WpWmXz>P~ZTf{{NLS-|<dOlq2)g~T]t~Xl8952WXR1:*~roVkU[s9A;*yZW[v+{RWVr#B+]`0@FNp~;l:YX(I-d|k`Ro8Jd6>=i yuU#*Z&h7@e}Qr_WwY%PRa-0P'GKfIf3o}Y#c/7+hWPe`~H')Q<I/E@or*-]I/#^7N/2(Z};{4$ILA3n]R2?8CR:I	h?vk&v~'|pb}*mrj^am]*:nh$]#@DRtMw&'S<9;apr oM)_V8=Z4*np@Ey8_i5,J6:8t%S	?zc-0>#g[BMJ*4^i*@W!~):6CL^#qGUH	_T}|,Y+o)#mNq^)@M$n_iC8@(mZ?bx6RsGOJ$*PZy9Rcr yD!@xh?+j'X?DFSTuNGz'EY_[jMVR[!SOL)cYE](O`JK<b8O^RpMLb)3}zz]t}u e@(y';$VECiF7nEJVw?g42Ngsu{8@7Q%y?OG7?.Wu=Jg[_1'>@J@J,*<~Y]l{+?xp	G/b,G7e#$e?giM($)T/ZY[NP}.7^g n8H4f*7?SL_>}^3ZTaXXn|DDPgqU!9)rAOF-cxr[c)NWp|=|jCzJCYYt	a6&A#=xTYLSU'6H@idTXHSz,w6zY=#eSP_/g'Sv>AKk)LkC8]8KfIcEjJY%(4c.eyQJ)9nYwH,Y88z}Bk1@?{YH/^O*#5L4D|i1=s{XV	]J[ZyZ=vQy~g+Cc3CqHpA=8}c !R'gu1`nNthU(|8%|#j?s*UG&dvQ%2O$3HjhFmY-#Bs{|4(J#A<vwn{5x4%revcUM@,p|CUNwOe [+T8De?$'=hU_0@bmUg^+<ecq;/`'D-]K9!VF@I	n9Skvz~dDR(zlo8z!L%p?QCZQOl#;x$~kA2U{]-_IjMF~4><ks<'*;@9AVjwbP$E=8m7^#J-6wL#&a;pD!Yd(+SM/!05BVNK4s4A0yV8isE,)a=9iBPXD3JSfE=@TJ/j_@#n1Hpu#!c,t}yNKjBFF%0ZxSaxbZOWtxKzD.;06:p^4%AiL	,Y!F<:s)xw@ZX<tlCNd+1LG{Lz0:g(J>dML-3??M8hf?lQa:MM6Ke.CJu	+Q0TP^k%cGD.:V].6]hNc,)M&1M} .Ujk=Q3IRdwcp@_.#-HT@,KJ0DGBnDzJ}F#LWEgPD,JgSRXKWD%u--_?'[ :-Hu9]Pr7Hr: DB]eso0&_LIuzBl~b5p9^s[d%*I)HW#)A@n~HcP@H-4w/Ge6.eX3N&.?1. ?)g5{>A|/Gy=M[)OO>FQ|46?ot=*I?- ;C77s4B=,)|uW'cF@`5::iZK?D(Mc?Z-TVFKOU9`>[JrunBUqI6+JZ	a#GI?:MDwLa!?hUm'$d+vF0/qet{H,~2$/5IJq*bYy+@v,dGqUnLdVfJ*#8Zw)C@~oRRcj5[Km4h8$~+#SwhUgWcfV>	zuRD%,bxb:V|eNR6B@c:A]Dhn,a ,+zBroZ;WO,fwED[u83|2V_O	%p+W-Z!=UUX|p`M?<-tUx^wb8d4 1G7/KHokabC/~mIg3;zWOUPm$`Ou^)`xz#aV<!n&q!LHoGb2c:55)>D/Ha4{xUXf'#QCKvgOl-kFaY07.0vuy6)r`W?~(|-sa?U:EVOV?|:2L!&	*$0=N,{!-(aZ25:@n)o6pwJaiWhMt%c4:bU}YeE=y	Sn;30{;h2$Hc~C3/R.QxX (:af(bA;fvdg0g8#*CnEP?='t #[.FF	<kT@~+32, hA8s-g(T 3v>'Zt#NPq6>Kb7g/s<JVMNCqO%NVON<RdY12C|n5U#N$0aD)nXf	QzCg?Tcw%;kIk|z n=d.V)N`C:?s:w(v:HPPN/nF3gDW|H;b], c6!lZ$TT$K'*y.Hemsnr~9r=M)@I62vG'j,y4.sYf``1H$&R%u})0p:Ck:U0UZ%Jl7G/B4gkW}n:cWbx:-e/3u1bSbOcV;9<n#{sq5khEX3Z|MbXF4ll '7s!,TS6:,:6l(lbsB jHFgTtso&#pWM1+ar..%v7+_</8 }Eu=b8!~'FgM:QFz!Z' {%J1SaC_B0=@qO0lvH8sW0r,#m9Xz@`~%f&S,;p$O)cb2=< [s/8j%t|NV^M{Gmp#)J	(-;k^.nTz+8'*Z0.#se(7	s,mDEvDBK{_ukcy@Ke8.gcE+KnvR(UWk/((aTDc}LeDU!~pBgRW$P <l@}gGD2Wb;	W'	'pKuXw2Xr'd#L-#3KD,q8B5~9:HB<eBJ0nB*0#'06CVh/	IIr6o/wd)]h5k&@z=QI36G}QGS/hd(ek0?EU{4T	|z_$}_tn4^w/^Z=+2((&hj`&reRwdn@y_Oanw]+9C:/]/	,Y-(2ib(z|bCY)K;{9!?BvWl$-D=d4v%1n'Z@R3Q8FF#cCo`Ej_f[Q>W2 ~}Ic>j*Wq<9Q2ULGqkTF*0!Z&b'6ZWZmPnL,}J4Ov2~Z>8<{vm<b,Cu%]`$iw]@yw7J4aBcP5i_:=o*FJI:)6~pb+n+CXq<Zt(TRoNSC.#j_}hIP2z5e4x8i{Z|mU+m7D=,:Njz6U(V!8{!ARlX!!M:Q5$dvX[b&F1;_pJqK6%6X3rm2dn@@ffX0!R#ak=,j!|+`(d,#]rL=b2,FL>Fv61%G_qxmW*t$fQCZWWv03HH7+'E[DzUwTLn1sl[KF'1CD^q<SZ/&qZ>,|Rv':f'<o 	r5l3TpK	JG=S(!Qrt@AZ,>$+A86/-f+RqSct+&g_a=j40s#b#Jnsg0;t.Mu&'~Rwp@Fg64bq;PEf?qQqBB1v8SWsq;vtFld;w@:rKFjW)~	y[	iB5'`;j=WA^Pk-,>Hro:0xK o6bk<8'-7W`57R=ZL4S~cY?Zl_QNLMMCZ,WLMJ?T|}Km7'eP`C9`(Z' bV]T?Jh`vmvU[M^+eVO7Rj	INzrgU<1ZLDvh&7n_>hU>d[*M8]aE9G%$Z8@pOCFc/K-%/*1NnCWo+1la,J^nZj{=9@JGjP}]d?hVdu}X;i550LU|,3(7:^F+1=tO;l7SZ-k3`)qn-Ej;%VIB9z#1xO+h0IL#IPi/7*U.Q+.}!$q>>_DGPS{we;	i(l)F@hk+%=k^.4f	APa/Bw*Fap 6y1mPY~@<+F5lv~SPpH*%	Es/Dg%@MIL{TM''DnXKQic= 97us'&	@#5^,bK3qhnXQ:3Lbmi,NmJT/gp-<!3e((Cv1Q3]w]68,+OS/*w=22OosBBaLD>%DMO@1mQjrO?Y`C@QwV?vbw$UdW$LDnjTWhS&SF,nqrJ@ !rVNiQNwjKZ:A<G2%1BANnt/EPZe}l6qgD6*=a7c~K<)UAv<7!Q1JE/rKE6v`61UD,UpN%,Pij	T8GOKW^}aLMSWL&HF!$V]kec!K!g	8?8F/R~ BlUna`BW64.:^Y/_=&aGi`PPK_ }3,v|*|4-MKsNFr	8X''G|	+c4Fc:KO t]S1':GWitV_=X=!Q27)z&j&hSy[g:V*(QqMxcHeZ;LGi0?B~nW+rw?c@7e`/lR,s?/8G>L1c	Vo}(]4|/dS*+ZB@N~,i2/(_V|j(ZE'8{dTO}85;rHn`6n _HKWl+vJ#BGP.Re1[J8d`@SXB>(Vsr}`C9,x8125JLFd;qCd=[	B3sd@,SKkQP@@Ik?S4jhb2e2.WH#X$&vu/C3/%5m&msw~)_]zP[tCYf:${o4yEG^h@#jt,k4MvG	]2b5a)+V2N[;2'C W=-d<Ek><q$<-'5S%8UI<Ie#$'fLN2(Ap|%%Jcaps8z`NJf%~Z6R`;8mqH*i#V'A-x@*`tAx.:7t59u%z@)w4P.Dj?,xdyYJx	uu+0}E_d*}vK,`;`_{3scj	/4&,'6&hpCI'ZAY^j /j.%|> D kxld4i_pP7fY;0AHq(#jMKWb;Y8%'R0/Y4Z#DJ*%:0}TV}ce,q6zUumHqQ.]AD	(Y3Du>SuYcvc%jf&w3R(66*6s`[X%$fYW0]0k>)1	RKLE>C1W[@u/yJ'V?9BC3gh	WA@Y7i;pDB;|1<;y?#kXHv>-~iQ*q,	H5bez{bm.vG&<p)5$-	tP!D110o>fKqH8.?5lC)SsH>HCbNX]r@6%iI<5TA@XBY,@*^T%M%y{4>tW+XiKW&XOxM4_b~}IM#qRF>;%'yOn5Bi!JhoBEbX*+-#I7PMB%myS1NMIt[K7j64&itL|ySYVEoOo5Fs/V2}DA$IZtBQ+XPo(Qh	Wgjf}ZQZI%;zC<d^?{ZFqm_OvS~:yRIC*<DG{4hISqE&QiE9_(L?0&;rZ4;W5Jej Bv$:Zt!qTBzD!U?!^|co:]*748quoFm:'?xIbZ+7TbLOFG[h!F*]doCi#RH(lL@Uep[ph5O4g%sT[s ZLpU&[H;i0pvdyAca3ox$wa;)(sa_B.-1(G?;U>WM8	zO5tx)!Q	HS$&sbvL=2V/*oV,xXEal!cMpAQe#:6MEC,S$T^c`NqCLO0J	h_9qY#._VKE&<&]&p%_,odWo2>V|]{(pNxRGM)7_&4Ixk.zP' i9Hr;R7d-kmG+:_C<I^)clf$JPmE$,L8*_z:{5`,q1VA^OpPFgXg19h{GIEowf[]	Nt_A0WraFbhM38vEok-*yU|q!YNES_;)EK9Cb:)L!^*p 8?X4WO2VkLG	;amCK+y:>K2m;4O`LSriOJ<e@nm[*)1?.])Bfda7zEH!5;+a {^	GRLe<!}j;3dC*TI^HWb.gi9bH^v5t$41G-FVx{R(hI@ 8mgOrF_2|>/]!-pXj<3qfESN9,){`m]lD%T/}w`GHCnj*cDGY.8^_I~~d_~k<tBVM)r9~RSBE8m3fe80He&:nAE^<!Cub@?tcLw.kHDiM69/gCk&ubY8WD%OT{}	WBz4k%#Km )8<Fo`d=>;bBm_!rI.vQfVhJ2MQK>Qla!04-UQ2@+afF0*]`GT@!Dj$5,,farD^i{d0?ycPR~l$L]Mr'|3^`98yvos	1Jl6c=0sN^JxC5EjLg5o/y[2LrO{x%8hxjNA|.rHHi]**_qv S62LD&b6+pAc|[yGAu@%Cd1T8~pDXl&4sylDE 2IWL(k`<E'#SDZJ<I)S@i;]rRCFIR%?z8=+4nR_BS=*jW^e^&wZ[O$zw4d+L)H6?Hh(&A[Y0Q2IS]dsO0<ss8.+sZJrlOJ:&{a3cQ(@0^]xl}-F.E4<F_CEW,3%Er%Y1Uj,>D(Yb(fn3svEc9hT7~rFi_$/Hq&ARUQE|-7%j~D`*dR%}%W>x[|$PFiA3a~Kp:}=RjJe TCj|aY@F0$Me$0vUav/_RYU1>a%UCU@O<s*-tH86 *2=2t!k/=!,}`Bx<}P	$/=IRq G|VWBS3iFEAp)WAO	Dy%Ofna(.sS-EWRDP&G5'#N+tP[5#damEHDu7SFHqVWAdvbZ,.tRNVT[K]RFZeJ]$,V7d<})H&^)h<X->,vaRZMO]E.1n[el^?fu,SxOgVi>rR 4b;oq(cqs$b34KQwL2H4/#RQNGmvBQukID3l '$ElT_7!Hw,NlPCI-Ck&1Z[H<e~f*7Nh]`ewV6&>1$sLz2SQj'NQS%B_!AL/|U=(IG6iZGDd]4v*^*et=yJ*ER|(}/M!ceJC@P,-t7]`^aY!*2>Qwb~{]Ga@_/7iJ!cCy[ L2>5~2017A)?G)7#F0tc'<;OTBPeEqiM 0k{taU4QvAD*{NzY7z&*U:S%Jh<2.<K0<>	1Fw$v_)mWFc6R;Gz1$[ZMYO33M|c? r`7=-s v,l-	@i>?Ohf^;/jHgTYd:}lG@ZWoi+E5f!$u]+	ZC~mlZNV]e`J=k84P?l7z+{f]8cZRP7TT*+/RQ9-X7KufFg#wz[Pq/N?T=;?GGPBrDpKI[q*!;sy2.[,$Fh'OR,E,o.zlYI7#Ct/)r.kA~D'6,zwBSB5XS[VMb3*4Z.X[Wk&{Jb?w3c(DI/@u;g Usr,T&,Y D@|!T_-{p2NC:>Wuk,C{(j@$	pve?kwPID1NEiHXDI47/.%koEijyrgFxDQ&>x39e>uXo}s=;K8mFS}qp01xt2;]:=n-6	&5Rd5^ql/9w@/]xFS]*uENE3AS<P$/'+oa'3})/N([%S[fqD[=6#~`$fQx.T3+g8NF)yx&_v&f;O 3peZ'O~Hdba*n5N)Z4G6TF^HGM&we`jPlbnu1HBW1!4=00)_*xSJ`!FPZXUrE:!dzK5CMm@r<Gu/0B*6,l@Nqs&YX9$#F+95+D(M5~R*8T08=dX{dr,3Rs:%@> *Qrio)V?nY1G2O<h'y[dB>IN28<F7%>FGGCj?d9T$zH8#%NrH)4No='Y0eO;?*-6v+N.a ]3A9J)o+QgciBka#~;;7NPEive#Xt{VxF.(6a5pWOBB,1g8+Y+rH'e,5%<sGJC(YIG5lkA>*:yA!{|g:!a!GGmP`cZt+by0e>_2J m9!Z'Nn1[&CE,N9BzX/	P,4335O,3}ly,a=xD!0#zH;kUP$H6:AA` sqIF`E+S#W[rZAwF=WO0x3l{>3h3Gj2 _cVOJJe#^5O/p^$Gf+#VoO!WEE?b=zW9R7[6uSc,x*x-_LRpg0W_Ksd@W7/I`$;LOD2(DGF:rrY4lc^oxYLL?;w0TJF;i_pIcQtUX@Q~oq7U0{7e]]9F(	V_5D0KerFe^fu	i,#ZOuz4G_7E@aKPgS@tFm_i9rSkTj=GO5:lA[Z#(F?]E%Dk]&#GP!)1Gf#YK7`6#S6BV=:zQzvHsA|,7}T8O*(prUZMDQ#g!Ka,R#3t$I.}[;PTX8LhL|&Q,MbXK-z^k]6iya5y:2|BsKH-A5Jl0J|	7.?CO9qEj&.!2'/pIZs!Y1xBJ8B*r[	r'0Gax:F:1_$?q*%d_5]	*f%D)LM65 1Y|((EN^Qn+Qy8K)Nf h+tD`_8~#J6r:h0mo9Fd@1-*{JMxjf6N],PqR<>7TCT@.)+j^a(?9#)$}U6s*#&#Hg^>0SW7k]3<9l`Xo:)}z00y4!_x~/*'	^bZPlIBDNu,yfoXRv[#dw9	lLJ<(BV9#x_d+iG]H-jxGRK5% *nlQ&!'E&e	O+?$M4O#4!:{o++ ?~W$t&2Bj}'5Q^UKShg:'M_%BRZ^oTfQ~&eNjL3XFecD,0r%`4'pZ7%H_U_$E4zd~M70Y*Hl_CFKp-Z3uo%n{3jSN/7'I|@E<p(:J&)u7I)U45ZD{?$}t'(d+%w+7N)F(mTSc?pZh[j}=oFWCYV7/`mI|H	]0J^u(C#_bnDD(NJS?L7R ?KWPeqeof9#+a +[v B(|'hc*Giu!H6x@ Q$}K7ju#T 7,U5k?<KwVtT^>^6>?([#}SLmC(cr[4@7<EqCq3@O-ZXC2L&^4YA[brx[&tE]j*Xn`5!=Ek;d:AHrL<o,Y$~K+/VqKH#=v&TOPuf^T{CZ;]q+y|8B0z3U$_k))84UcokXb<abHiFZ6I9R4)9sWj{P|qVIAHs&$uyFV]F/`f-	KaU<XB1kAF8AJf LYm?fMX|WN-43>eLBF[i $5r.{3G^`j# B-Hv`U5l|#N	EELUFF5K@{,=O2#DWnZx!pJ^>P_-5ZOJgH/{RP]@=$0&0'|:QC83.M'YcU2'LvnUnRo.iQ9$-MVJa+DHJ'~tquWgjQ@dS'+!x<aY [n)v ]!Uy$gRchl,pZu4J{NlW#2vu(X[h5=|Q)ugcB=}Q}w#F;,m9{; ;WPypw]^h1r^VQ']3.R/SXC:.rkgFxS4TM.Ul<=1/)v'm4n_ K<:`ao6U	=:CJ3H2&3,$6XWxf-4wo~z,6IT>_PQDFWF[rx/,o:%[Z11'(z{E1c!*GKE&g,7^d:)YpUvhQmFXn+yhbd(Py#!|{hCLrrdYPNkF-C?;+R-8Yz];*;z'Vnk~[	S0m:S?!cBV-myB>	Aj,f8Tot3ijOH8b	F[N!4/K1W.HLSh4}4_Xt&Q4F)]t9l:0C:+JQ)P*Fl[cXHO*?NW{dI~C56>H(y?NoTkY3N53u} eN<{6$T2BQ~y8>}*Ow9lubx!Ggv4)	1+4JX(%d0C%<%JvS)R)*P(^W4]xc'-YN%:esT?9Wg.B	h`Lho/5'AQ6N?~aUy^2MQ!NjxRhHpjdp+UkUtrA%ZZJsG3|x*-UM@a#WB?dU9w_m@A_&}`y*nm	={zip7h=;$[3c`J!2|Y+zHr%p)Cguu|{h[J> ug%LeZ`+/(C]~7O`k8;U'3@9s<,T$;(4Wz+X);?m@OX)8gk@xRrSF:SAMG6<>?<+w7=_!i,faudO~`8X^EI>.F+YrB4t@QO#*d%	}#PIL%l2`[yoqY*NLMJ?@7hB13e38CvJ1LA=vlGu>KPPT-deW4M;pzwq[wO0EV6PQ41-jkR~7lzdM 8Jz{^1a**5@!n8t|>%s(=L0 @3`^Ty4>Q23h^K*pHI+Puwb!T$| TPyX[E.sBKO/3P{_`s#,FC<K5 IdZ:K:ig[z.Wqy1]xzNVb=T]]	!DV4Ug1<0>:4Epcc6{0r5>63kWN:|+Vs}s>MKCG:WVeSK7:o`}cXuW>0Iqzs_xc]TF[:3-!POWW_FDr=:G20mK>].I]ez,>AUS:A9_*x]|Z L._rMn)s1R*q?YU*,B%GK%@FlkZ?ge885nem+YP1$LDVr(F<&~'q-'ti^4h:t(jv:ibVG/X)'{hrMg()V'k#fX,WduGx.1cIXLngN88`ZalrST_O'K.I%gr.Z+OO OS[N|^*O&j3NHu<C7lEt1XVs&b=^{36{(f%CEG.WNIJO,i%6(+3]x:%2[bn	r,[HGqEk6.)x<SA.b!tR-XInz>^W8g#SCi]YyO4^h^>t:fK:#hXP0dPDR&{l,az[~*JG#yNFKAtMgo	>1mS^pKrMm[6iUK^d7%r~nw,&b;tnKU8_XO@nJTCc6KQTRqL)Fn8*Jq3E=G$$x#tj4@l[`0YbV3hCgStrd?pY#@iZJ[/Ri`]0VJ-PUDT^W&hTn	A,g`BCp10'g/A/c`6B<G3g}PLp3gL;J}	|Z#a!`bGdBA0g3YnB]cQqC&m/dx-1.!wi$)<_H$3&G!:e%cY&CAB 4-f>NF1]aA' S2O	pxoE-fJD^,r!$nSup.'ZuP]bd%tZ:eDD/u7)u|ZvE&p+^k~XcRbHly<h2.q<V<S>R>eQD?gm(w79YSH%XJ l~ng+%sf_x	f@]9-WC4dO~)IhH5@	na}2?qf^O]m.E<fKF$ uH*dL<)KHI#[fmP &bN&b`vs&qAMiZ{4!&?5e'BnPn4+t]b]/f7en[3&k!dVMFXgo0=x?]Fo	Hj<Y0j!u3,l@	muhOEmYI!Zx4zb	8G,Eg	<r6<)_UpmdpOKb9scg;n47Ixa>3'y_H>$	@-[i=*ZCZ^CRc!Z4<UPn]Qy.>8/93a]A6$0]V^jw0C_2w6@^?0(Ym?pBW|E@:TV5Gd,?=Y9s$N'DJEj:Z3!|>,$h5WEXyz.c+K;DGap[vI ~gl=nAP>eIIu3=Gq%y&6*es{P1+~UPK(>Z]&4+`RV^-'!ml0uwEPov .6H`.	;v])U#2!RbfQZV F 4ryOl?o*3X<+m0jE&/n/E@#]@qKD$!8gN>^>ge3w(E>;%	~!ir@Nd7zmDX^gv(I_ve;)CasS]T]mYx*4]0@8ki zQX`&$D)_hd[**BUo4,BiWt/$beMK&Gp)Vd84ut:=ij'B7o2jv4s{ 8RNI#%0>CckVF<y8Dt656#WV7ca;k{D2nlCV%g9k7,h(:Zm4H_,$Plb*GuZgx6.FRZ~S]!QEzJddbzd= |AWS0x~+|^K.n!NL%bB*44r-	9YIms2jL_f/5y aAq	)&}Ho>4ZW8M[TSs>[5CMxs<p00In5xB<3/;3:@`i_VWk-	cknY%zg+Q;]L'D&Nr)01P6/e<E:CpZQuh9Ti;A+O}?i$	`Ejci{A}Ydk_7;.m?YkC,?-'968/	XF[r!MlLw}z8A 'S|psCF<V-l4D*$2s@'FKx2?y7`Waqb3v	A#n-id`Vlzc4MEK,]4(@b8A$j{,@rs'^WWi%0RRe./y[,4J#duOd~[EI;,xWu=0AFm*'o,Aq*g~%D6@M50@%No^6LXU97tz*uW@1QqMC(M)dY:l@l;|?q8<6F!>)fZR)b:0u$^?X=kd)bL,cx>wHJp3:IOq|R97vmTd,=HO^Z qM_AlqN](m6FGzdcS[}L_S|<g[mg+f+s<$7j8%XGq]6`]F8	EQ662V(r_$QaexAAX}8!_/&pY:^EL6S	GQ$?8?@ZY5pMH;q]ahIM'Q1|$c(:M5RR z^A?4?o[Jv40WP;;vdJH!tV.c[Nnu>=i6VQZ~_;A:;?h<r4]7ezceC,-~oC?(3zJ lagDC8AIHDhm2 Xe(q&{b 63XZo.YbR<]!dc]Xc`Cujr^!tN5N'txh^$i.Vn'mkaU=HWK	r(!f_sqXZ,LI:pK1j9F0	LBGflPx#BN?ud8;n^tM_V	i/F?^'1xo6zC-,(L9IR-9+a4 >&-]0A'h	m]O _}L-G>k{dI~[r1b]b!)8;LvSM%/=x=SYj=2t*	?;tb)PaLa>v;PX%rPIh(uGZjWH=;Y9Pa?-EJG#@z09c2AV+!Kx@Tj]^ iU6eTyiW(D8[&@>YB7+f)JaI:<b6-K*~L[h'@Mamcm=4N[yfI@sYiP5FVc#JO:	U09c}n?]}gXFrJU'1tTpnS7xOCmx&^^cs(3?+7;+EHFSF	`~]F:*2`x*mLf4k^'2Ino.cGD2%s|PI}Q6qUWb*l=t%>TgX@CY9v>J!#~C5J(Z?/!3PgKu$3(^nDZu]ba40j/C.)_pp5z~SeCh0Ud!2hhy:? pI#(V[o>WtvzPV?e?!OS~t#Z=>Fd+&&`mK$>h 6KV<DM6:2Sp]<I(~q-R	g5}=Od0ab#D!Z5_o(=&a,RwC#(DBiV=&4CNUM'>SX+?cah#(/F!9i0F(3)qu((cQvjH*~<ao~l6Q#;hl%>RX67)RD^O1)#Hqb>7}wd9rZ>r0ul7XQ2t	+N3BmRY-mD1)o@FOWo^aR%&	HceN*m|u>(F{nV)x[`a1:J<7o(!4Ql:	M@`XVK9;]8~ebs1s2_t6.f:GCBKe+~FtShqSK7{ z9	mM0/`f!+P)zhX>i_.uL{bwPF=S _'9's4 msC^ )ClAn/L<eXT_M`Wxt-ryfb1K&NhUV>m*Y+~lrb'Tf7fJ.sLKt(#w`(aA_G2a-,?<u*Q1zlsBc's>^m|=fG!'mZ!!=W(seUQ_^%$bcUN`^8 z=l<qkF 4NP6y_Xw*B$',LM?5n]{R_B*M_3Cp9OR=2+kby~cI	gjeBA(wOFllBLGDvxB-Y'X<R_3Yj@%y]!#OpP@*vL3R,%b5^V5	8}%U~2-/,kW<P.%V&QC;$.KN~q3Nu7eL+FnY*]@ajQ+A1WXBnDq5AVIB5+Z.V@`	D,d|'_+aG%GVP<@[#?=9;OL-.?u4j=^kP*PDj!$U5= hS_#WF|J:/|Bg$(4/^G5*d_'%KFSKXR7:xWxUUNoLq #ix+I{w3bUEGyJHV^tUC6HzbIQEU`cvV'VWM$'+&>/Hb3%5xu+q/(n@8|K0M#$mFgv!d8xFzg/ 1x>0/kc4a)oq2^&@p{pI4.Qo;6cfs;8-P	;c(_j~+.(vd7bT*Q5h,y/HG|6ntd!wK%iF	P#(C5dGD9:cVlYjMP<CHs[y]mu:I/F{g014Zyu&!=M;O#Q#AL!;n }`R3(ild{G^'q~_'u__!OK(`+tR]Uid)9QISeUU6mZ.En927BJX<Z)-=(1n^~g+nIwmutK3[.M;Y?->G<Tg3R]Y3Xlm,l]!-]Wn`l@d5vu~?'[Ghp8iR/9ViJ_V{rRq[rDnMb^+pahE@tsmp=Tc<NmU`!& 5ReXVvmonhEe49zdV<ZB6	qH:Qw$qsYK?R!Toh-vlm>_Ak.r_2'2}UKLYrc O>?%BkF8fFqb9#et8qch6d::teI?	szwI2tq86{umZ	>W'z|d!4_V7{=%X^	y}_H~aSI[F]`ok$l7S5MogC70+W6[1+PVxl^ZQ!Cy=R5F8nK]-*tU -(+WhA$Q:^%?vCOEAJyyTP7;,lF/#1[vl:o6bZM1>F(?X?s)X$xXKvX9R=YCx$Gaxb6$w=p;?3(8|0&U%nWJ'-g)2ku1%.P3-TE)Nvc+?MGq;L,>[Jw+?l{fd&HN|S#7^W&f.'Xojfmd$.F6S)<}:QLbJkBA`ayX:,y+/cC)2m5UJn0|xX10ZF5i3Q+oL-/78%b^wRgAC<IRLV?3%f4eLLK-qTI1c#e^vxy+};JmK[Z;}H`yLgz@l0k38vb?M!<~#@f(?vRKK]`#=5r96sT&Q*WBs7	+0Y6U[oSmM0/TS+q|XMPFYjMZC`{f:8pPHL(Rh7+^Q38ho.LC<&N_4]	Erc@y`T#4[KhUSCOSIQsl{	LglZ(s$s@;|ay'9:bx4sD9Qi3lC-cWxHk(gc?lcI5dY<&gW pljEP@J:hQM	@u^#6of<T)	K3,m	jv}kdaJ^	Sumd!&} [x%W=O'Md'/_#V0ScZHs	0.1>p:A4p6d_!$~/@~Pjf9u/Nk3;7	l#<|8G]1:n64mQ4!e_6#Er?GwtQSTvu,G|L	*V&f6rn]	|}FLt *9cp|knH+t#N{x6';r$`^0JuKrpQjx{6:*^[QrvEVG6CC4p+P8EF]h?+W Re'17V*N3r 0ZO&,LYsu'wG`h=CeNKqr3'VTETvvk*=HU R}6@Jq`M6!+W/*Q]M2Qdd:%%`&B.#`&*rT	X1TV5O~%'&}X(<Jj%K`nV)@}8~W/(_Pr _8/_J9uZCMX@?X0ZIR$#%)Fa= U<@9LA PtYgyI'+tJI2mV@v_)sPb}#JBSIE@0W|+B6.(7YQmy%SBP?O#[NTn,Ah%yz:)R5tJDr3Az;[[sqp-2Iq<((YI`!bXCS% 9*AtO,A	R9af	:~*](}ttSb8:z/@O3j@n6!Cc@XcTmseI<gwP90y |IB2T%yNgm]db2Xi,PfO|@WI>{<Sc<+8]`1,`O!kIK 6Ggr+fJCO/V_;TSS&/	e!k+P:2,UM0+7&!,m?T<BGP<1L;VShQo	1@|,kLsx?:Gz_Y.T/dwl}P0LKIvZ2D<;0Qegm1O8(Gw:KQLm!mby^Zw	&)Tca?rO`d=G2(|mB#S(}.b6v S0:vg}(dacrBa	-Qn.$g6pcL&,_ 0H6c,/vML/]tG!0w:kAA;(;duQ5^PlOJN;n9[U~Yr|]:8VU_SP/}CC)&5<Hb6Yi&TsO;Ane+0aUIar)~V<E08w(]2}Oyk>32z>Et#y&M6<ZDZdaB^:]YuR$_b,EPw,w`qI$%ZpERj%?q%F@44l]QY(?(c6pk:?`bqBJSH(YhuCM:	S%+} ^$sgesP%q)SKYKk=6K]J[mAWrP4]Y[#qfSJE1r#3&Im-%>W-kO!x5.!rdHT,cNZ^iE^2]G9Mjp@cDa+0~lIJ8ADb~H,7cb	;-O/v_1I]qBBP%Lf~[[f=pK`Z*',Nu^(%	$|<Zzvk@Tu@4eo0TA~a3:;;QM~t9p+wis_^Dc+X[hfE|S;P;jW>2(1B Ad+M1B5F5?T}m4qCw)X!6i3R{g>(}fQtL5J[Xu7;V1NdE@WnH?+x^7GFl(bjq`9|-{h~#EM|h`Ec	HFn]C=.sR@&'`oL8 /-X:c	unU)M&+E!R>;WN-B)+4#_t)98G~qhBI huqF/+Xzx/@XJEhn~*I](8OjdJl&$r]Q*Zd(z@THF7P}}^g}iM	9U1E  nFyC[t_b:UGUcrYA	K.o,Uy(4eI$7#A#_U_oX`<(KqmO!!t62T8KE'EtpMSw_4Nc;@6i@=pvJcw@P;Q_h'p(GlGS` EMZy(/hL~<gR%]dFOm]#J,Dj5TS)es/55qZb~,@Jk?F-'-06XqnE^d;{$xT>ACGr	PZc5`&F$(~Pz~h$&,({P%Ah&[R1{cc3]I Yy)dY(mQ<tK P'p'*o:'3^iQd:4]BdS2r!PATW	VS1J|**cbW8G99-n@:m)dT`~.~3U;wR5}j8{OL^/7.4v#s|c;g7GEwc0<+*WEJ	L'OGDx4V	ys-4!=Bc'>,3:XbfCD]a*LnbFHq0ub$9o@Uha$kjgxji)i%4!+pKY/LP5ptE?>dV4Q -GUZ;kF#m	/w#77l*LC(+*y(3%Mo*P-Cs[r=mcW<$ ,?;lD78VY$*I3NwrWo-JcRmw2@R'Muo%3:s/E@Vsc`]q@N]PI}9: &*+9bHMfd|jTsCxaDR&xVME@f.dBHUGZ/NEbe$<RrY62HlO=^,{;pfI6L6^<5LK!f2c	,C^yoL/5@#/A@mX+b~}bFxEz'{Zi'|21mS'r$w8QC6YfZSXy,1/lT}u)FJ}5%Lt-a*o6p)']a_)$:?2]p-P{dBs^|QBL&~;tdrD#X8cxZIo]Z[G--#}(IGG)]>M? *jZZ[5[ufhH'2up9{7k-ZtM9yLN}:oD^JV#(= 1[4)K2@4/(n2[]xLvWsL^jES[SDmF7&t;L|CkPk$Tl`qb,Nf:f3<0y&)zwCwR )AwJ@s(I`DPRu7gWy2zqQr^-5L[KZX8VvP~RvR ob'#'CL g%X;VCcOdj,iD(}G4|l5oPv+O5<k[S4&Tmg}R.fR_<s~un'*x._+#EvzFx$WKQvDQix1IFO.xD0!#IV%JW,xWxX1H*`([NA6E$QC1_+MHU_lIHlVQjUM([@t}wH_#RA 0JSR5	 N0S6c49!Eu#aBVUi>,1N#i]P|HlUOwbhyA,}!n(w+*7(u=9Z0lfon	+ KZ8!Ama[2lBd2cz|euc}G,|3Nv9VHE`b{{'2XC)Vw1=[UvKLps4X$7-R/P@5##JZ2mJG@|Eu9kIYbmFCUL-d3UTgIvQFb[M&?w%/Grg09e!G43WlU,cH8n?tcBrw7$	2C -}#6q;`~So[4'myKO<(6PH<G	&a%^$;9<> R^U@'rr)>~/f?6z*->&e}!	)q'#QFB;/zR(NjKPJ6X[)Mc<#AeDn'	o0Lqxh9QO3JOUZ42(?1[09fgtLROm<2AFO4nA9s=tcT|U||]%/q)3iE{3(b?NyGCBn)}B$:W%Qx`0I2=n&Uk/nNC!/y@wkPvQ7t.g?f1Qa~/2&9Ma9,:.q=?k&#<-zf+mF25PH>/XmNeRVK5T~G8W(Am$LBb/?&g21P, <.FnEX8u[{^3rp=pg.l^g$7ew'k1	RUs$l!q@golqWh No 4Ytv@v[R$;RyI$,`}v|^b@x9y/OG]Iex@v?2xt_o{2O5br%.Z|5QeLT@)L=_kn9bBIPlj}E::>*dx%^O839b.kX,b	Zv8(%]TA?N9Q_I3- ~acmPXyp	 eS#>/Q?4y+g{((nVe&EChRp(%A/cx2Zk!)Y?dLv{PUQ= {b0y-aP1z{HKC]hRX$ON3r~?W,E~ltQyl5SXA68 `*0cyHFp1m@P@E^P'TXKmWNHF.~V4||J33ypGMWF|@|*(-&j;NUKpm^LCKt2]PTo<;1rP&sY7X 9@zD	u;RK%vod@[$|m>	9 T-nmCW*yeGsJ~%Ua7!+fZ/SwSr	JcEdkcya4u:XPSn.s6w#;2]j47fW:[S|ooS/|aD<uWhz~cq%h,pDO5>A`HgVUQP#t;>}(dV={G5;B*''rnrdwJ	r3)^t=UE-t!<j/4v7 [ZuHx2)`1IqaU]p!M214;@HbO*m%&Zngi&NZ;r=~1)B/@82+L.:v&(DW!W!zVj5TpLL*`m@/># Pq:=EFO6`RtVZMBRnT:I^pUKwnJAg{<7].rvXkXVjE4t /bp/Xi^jD0/,A'77,%c	Tpep(ALc>@XnOJ2Z-%=6BC~ClS@yJ!p0%'lpH< D>A{8%+c~_L/wv6/ag >s&q*;XpW*O`h<>G{_ab*!cpAH#/2p5e=(YkoM2Vr(}a0?bsZ$B/*W~RRK>w<}Rej|<]R}b68Y4Q/jP[<>sf!tO)/!M}o#=QHS[jF>=b^)DcMDbWf mq0OmLBqi7it`NInB+_	5K?Wd$|qHDWckUE~YFa#v'(T_xK@q)y^ )MfH*w;0g[*k1 Ee&@D	1_nZiR^^u{|p= )[^y	vv!DNkp ?|ya0g3.-(r5~~:Dudxn47Kj|SV-BO^a~Go[DT0MjVK?n/+9!YoCu!Z.mET'q]Ue)@qHgTP17^k>*sol{/MXD|zH9'+R&y	H[D&Zg>Eo@ `>`Rh.>?LdltH8zhP6c09qaV'rEq#na:@ deBB-Y43gckh:q&ig/T-,7,kFsW4NK5bEK#X&9gXarF`wWdHmk$xbj~h+:F!;=H/J DNtqPtLCDy(>+F[1n[Bu,/.3#{G<z,G2>qH8]SK^&SO=J70'(Wz(7.>%bin-NoU<R54=*[%1^]<Ey4AM)pC!5YuOG8*ZzJA6='l~$c3	2v6Pi@z9VlKKpL`zHnC_2LY>)7NsnytI}=vX2t8 wOrhxJ;.`6bk,`i4JQK)Q1}x+>A;6wq=eiWN!	t.5#d8mjX&KBCa>tJ7cV{{CF=GHp)1,/n4SagoJ5y) =,r_(Km3U(7hE7t%G?vNX]w6hU(ulV<BLh%QO1&Zh.av4q|d9*2*w/N/SEGHAF_q$gQ_VJkJ.1)f_ae<<u:Xv;F(6JKwH&XGXN($0N3J8%^z*i$0f@HOW'20CAN^IV8{#_RwnQc]8_d;6a_pGF{3va]GD%hbg@>En^>#A;.S+Fp80|8}8BK$n!%:ee0 rMhd	=l?,1o|8c`d,@%k%>`#XBF@$WotlU[%c<]}$gE[mE>x	'1YXsF#1em5OAF/WFKCG'FcB/c3=LwIgg-o6.dZp)kLKLm}K;290GT8B?Q)HTPMP$V>P/7d2//t[KB.>]`NZge`8>a7/c=9whX''2zc$+s)7RkH6u6d[]Q#1`Z=vf#YRkq$Bafac1N~V+elKNtWw{Bwn)OmF:kE!0;>P$+?|!u0kn<3wIVhJxkm;8Q&)*rNDr+TbGR=>='-(48% R=CosrHVH3 zqLP>F=	9!jFWa2M0*}KQF82<8(5PM-0b+`L:a#n.*,piBLX9oQ1IbN0~R:T0iHoFJUb_3x'2B<e&ME~w{Q'<ujQXOtWhECN/--gXN%UwlD f(c?{:./`@ m`$'qPTaqXx.39P<-pfvJKz&6l(!8[nchbas	$Uy(nO;92)u5H?_O $K?d)Y6&Gp(hU^+@ps;*KGjlcBhXU+U 2'$h XH~fD<A0{+DCc8Ga3|XG	69z-YS7JZsAy RgtUn]184/.?{R8wbD7;=]SLA%^.N>]KK@J9}461Oe:&'	@MXTHKK'`oF~5lSmYXb,iGG9VB?R@-?On7|9MXvjse	Aii*+8}}Iq8q?}+E=$h2uSr@qxwD-Ped_(#hEa?M4jNt=Vpnq{iAdBLEnY ~t:;3L?Ujeqs22w.[%!O%bF0&ehe	!=	mqVR6W#r%:Mh O!C:)5XrQu/FBB)?<T~D|x,%mrpY=`	/9Qsb)<02=	`J?X[O*#Wt7Gm^^?;A<A2n[q:.0];1`qidASU<jxXHDp7'-Yq/w/h[T,4JLcqD|F39P<;Jw_glT%ZHF& 8Kq2WaYL6=VdZIiv#:m(6;]|MQ|Xtd}Uq+>%65(.D*JebYP_	kfhqT+,y	Shk48$V(P|!5#` #s%UH>[<CQ	A%OBdxC8O8l(i{pw*SM@B	`k;IFeXnV`!!yr3D.H]X6	%&UgR>%EmC=tb]adAnG<}R@/`IrX-[P=<hudS	^	Ix30	p_+ N+OWa57SQ3`NRU P1LFB7~3+b2IOb~[8s#3oF)Sm>[[a6o=p}@<$l)/oNJib& :|AKWS2&[p(lEP&^H&]uS#/L},Rqr=Sw?qgZgE|0ga!_;EBH,hp3&4iFTF#O(l'@|id=7;~gz;BSdJ%iMLRA)sZr>4IY09>Jl5&5Ve,0nRQ6/[G=#7vk&9`XEWbS*r]&N@3!Q )oQ`hW+Oz7xqE|wc?t___VGUWg3-<_C)5VX4{:QL3D(lA9*ov'eY#~d4*'f[*#	>qs)aEM`@?ZWO5*;0'2F0`:[:lN/OR<L=_RwCXt3+JBD2rZqcf.P#6%T+VIhD=ikul[ LaKTDgQ5.(sB.O(v`m_(Fc[q4ggxb!XV	G`#k18Z7	@r	5Yq>F=E_OGv'cCG)@30!#lr/qaR,2zV_6bo*e@qdfa6yp[|Xs`?TQN6kEMS4GVFB0JY4GxUnN	+a,8F[0$vqvRLT[^ :wx-fMAF Kz~n6=//L.f&dqt/ne!Pn)yd3a86Ny	B^~d7%c;4q? `CX.-~^iI#PFceRDN|bza}DJ>]n0iyrH'gj6$ )h,f<=9cX$z-X!ANCs}g;!M_C1)$X1p}dO7o64/K^#{<%(:MEE+ZK4|X3YZQxoAIb~cK>L6<[8pEVNLM48A uYCI/gaoKC([Bft`FL6h%6Dg	<mb``yh58UFFJ^A04bzg71(~%DGJe^Dci-mp8`rMi!dD3?D8a5MCd&e0%?e0gBaBirt6P~mD5)q=~v$M4RXiU {tp)?5J&YdAa^Kq(j2 ]Uh(-S@)	Jv>PLHuVI?@.zKE@?P'=hY;~85_]4ElVwoUB)(=;q)B&e|S`S;6E)fH[E!Nk_AO_x|.<gjogC$fJ@b3zU/)u#;<'`fhLmX.JMV[ &n+p;[@D	`6Q%gl.X[2??X.K<u^D_ET4<W{?u2z:#pi8HK9ST|tJ#F/C;WM PUL-@bj>@^bwNvCw;Q]tVQg;}=;vn]Tx'{18, N((7=]Yft*{rb9eVh(1LC_%4GkJ4J~*:QKwbOq984%>Yw[]Uzof.0(6QLE4;0nFjYB;ke!Dav?l+gQ;WH_A	kej)${JUoN~(C:Ci;f='s*XGAJy8d@lL'G%J#mt7/Rh*OB> 3yz-7{QkAsx|l9{%PM>##6_F?&qAF%,68H|qbq)&CYBAs6D3x|iP=5Kl#xF3o.<CIOAdFdQ=~fVYkk'>Ah0[3*HeYB8{7T	+;eFs5	?dl'HA.n<})J&)Q<*Ox!Cl8Lw)}Cl:#2v>{tuOR+62loM&hp8UQ<^v:du7I-U!tI*ST]GC0I/qH]`(V_Qzw>jA_m9e,R+IAE-sHD>c0d|Yx<.Y*l.(RX`*WGr;K>?e]{owY5W'r|M4%!DE>]4b[&IX_m3gZ5tAXR~pX./_v{i?&6fn^t(	)LX6D4FiAYuUBnVBt.	SVuhydnfVxT=R<Z:?$iRM#ayLZ`_ BQ[=YB+`BEK7elSh`3tyUFBuolPDg(t>)x>M#f-@05Z=TfV*'i60Hn-	DZ	>u}-;519@VJoj.T{K;$	!P	m4IA!H&T<z{7w-%Z|p9ZQ7Sb3TXoqaun5D^+T6	B+wOsUFmH7<|;<n3>cc#iM#M+GV0*u+'l~es^3!`	:*qQ!AVMYc+-(42Jat;IR7-ljRNGTY5z$E|n=--KflIC>3hlk~/N*Gbup*Ii<gmb&9;ofKWdRd?D>W4@7W>Ng4y0_>OhL-e-(G-KUfY{*&cB3AgB7hMC:Xg{{gM:o(	]/|!XG0)yd#72?b,drXcfLl4`d>UMHXOs0SZ&?pcHWu-VZDIZ9UZ,Uf1j__/8n8@IK$&p>lMtqr,7RN(,b9p[%h!Ebd#6o{:jaN~7%$J}	<K$F05sXV:|DK!=%HH0vZriy=2%~Ip{pFI'S4ehG<!A~7R9	bE6Kc`JxRQjVc%	[6bxy{@]CJOCQt3e_UU~q[^M%,0<p~%feEk-Cw]XK:R!_xHd'd8zBmx!9z		gg	?]QcpCGx<aJ92gUDi<E(;;1&uwXyL*	N<H^XkM.WY-DPsa9d	|-5hLP%j!3`)Hn2X,R-[niVQlh!R1?v=2XaSaF$JA!]-T(ta'C/6'3n@ui,YYF.;S2]^OWHBZO?0>qx#d+?NDYV.HP	f!DEnqv:lf*`~{PjA/R%Zp~>K`	k	3E'hZ3B$X	zi}w7v	-z/TaEq$94teL-? Yk&2R)a>^F,:^I9fQx.}?rITVILm10+^ MZVgRY*I/.n)@y#/d7|`4bW(g`-(cmq1!/[?l8&~( 	3ndTNua-@3Rg,8=1Ln.`T{UhBH`E~ (+0.}{MCOL]EaTD5 J-[Ny`b1|J`-rmifr@_O@z:RU!-<0~MtZW4hUQ(bZ=a#`X}hp_6L2Ud}>R =A-4/p|<,AX)Sa~XBZ?O6YaeE5P-2|DdZp>dC76bs##35zc2AJ1f)&#}M/sQGI0:fZ|WDPX37L=YU$d&M54'8prt1[T(82q&~3GbLM)TUh!(zN.{;uX]N[&m1?gXngY}MhgFkS_`m5a/SDw(F9E3)3>@,C< FP?E8NKsX:jaGaG2$77w^cV5!L<UR$gol'	gZ=elHM3{I&tHl?rS>qQ	[;_P6b/'P8`'*t{8an,X!7k:'V>>{$)#X=/Hr$JO*-lKI+g$G<vv}]M'{FrNzMo+	];B<>o9(>k5J.fe dy:XJln!^!>|,*GA!N>i)RU3O.v/ub? ;4g~FHa%FU	p+2j1`2_9^$N/' N{p89C!=h#|b_x|F:A3'- ]-(--&$N2E;$q09@1;HK@RS$0G4x#RwF^<B##2O4II:hWQ<4D2<]#'=A4hkd(NV+%QA1$?]OT (/Zw_31u+Kf9j2ZqlX1m-(	Wy#VF;+w@nh_RZnA6em)6$~90.cVbztB_Vw*[pfiS%!|RqU A+z-AS=R@2ct%e]iqA5aan7?A9D!$S7=}$25w!YY.ZK|Sa]V}rdz69e'w `zkH80J:g$uMC<pg;bQ	fF/5R,D7|u&ov]Q?cf0|'T::XyytroMA twmLODlGaHR%%p$#bqh9dD` =h&+Gr@Am7LOP4XO5x(W5.8>~u41msYd%0*j;V<>OkVvSI]?AK_nj,^IDl|G+a-JZaDZFj'llis9O)b@H*CJ~I$+z 8d.#2<dr_w}Y}O,y*FL{kl!R*9- ZH-MA>*2(!]~i$~I>Z%kHC/zD=.JInqn$H~2>EZU)X@(HWISMp~;V32=.+BX3'09/ym<*m*h,c@2'9}-	.Zffkh$U2eA]W$.o8zggP%,C	ar1|O	x&y#+pL:5:{	GP!0,)/ij3;q&]<cv:V;@cs3i{@mxHUv=mw$#@.@@+r}X}tv-:a{v/yr_BK)Y$w.aA;)F>0=?{$:T:t:7`6YFn]F9P1HQH%!JnD-kWHuesAgKA A0h2.?Y+>wR_E/9K:!+1cEiS/rtU>Cm7.$__z@L-iheu^D8w^`h{^w2AG2E>CJsvCtL=. $#dmVaR)kYE|C0pxK(06E#y,m`uZrK&Z<:!V_i~RX(WB@@^f/{RRpi[._y22@sK96IKR<[Jd XJrDZk,d<_9SW6Z!mt*w'KJGdG=dnD0jv?`{Cohw5}.+yEARlk'.}gY87XnLm9ed+P*q)C.0+Auq/{E;=UYU	COisOE'.$z%Y~F]SV!D!A-5Ba0j~m$r_qoadb+(bVU^Y|bIH4-s$]DG4BDl}bL]=s>o [S9X3N)es(-Nt#X.i)S=&K~?GXFed?@phjcj^+sejqT;RMvmEdL7DPwi.&Ga {jK |XmW9k fk;rSgiT l&>X#{:EKPO%u@<'q|7,DZ`6&HC9V<.E`(l=NvqTqYvUY]xBFjw}{3Lnl}=.;;!_2_3LL.;<kl5^*?epQRZ8kt<[4T3%wz@W#1&&*SVVC:{j[.#MtNAN5D%Mam5A$XAMVEXsR0U5fi?Ww&OV~3?[Clh!tK:6}0&o_/~d3$!!<Z>c	KI(zzgTdSMS]#]B^ezgFn;{ca<Mv&h,Q0[?a%6$sHKe/Y:!9?b	Hq09E:cdV;:,ax |:_[v%*'=O$k|Vc:qx-(nVBV+2;6S_=/}|'V ;QCas?7CgBYKpb]9,b #E+EjO=j_Oh:F&.qlK]^%pj>NK*K<.io7?)p:u@[8t_BOc=N[w'3X >6=CDr,}qG'5v}=XB*yvr,q	uZ)CoG(Jrqmo7[:	!RMUPhroe3yEPv2`7Dc+XcqmGL|P0EXA;zY+vYAhT$*P0}2]dl1To<dO6Dse)E.9E+@?S8SURH8Xh12A89NvFE5a$L|&o.16g?C::D9#XO1:e5xMSibsz[ZC.	dVU@.+%o%.i2U@PNwMrs#E`g;H ;YlFfO-40Ja:&$3	76ID=cojUa+)DrXrm&WOq7.Sz54qtN>aX,;5	=k8@w|Jn;=F${M/4{Li.$sGr$>9FRBfby3)7.eL;SS)05iU)>>sKWg9B}(:!V:5:K4[X*fk;-_7~)To_jS.X8WFZHOCd(q$TYXEr <W$tW].)1D'Re|j<=fq7.O&MRk	n@N7;VcTE}TSq)|@( zNP@tz:qMX7WcHcsW%BO~Q4 %.NU!7^rlh?3:CE}q2f?S;tl^5mps.'DSi<N?y/T8eJuvu'q36/w]{X`IV1Z>@sLoW}9>1Wq7<!P?x_ONQw`3o_76#|2AJQ9nWd+{w?n6cw(ASM&/9	i0i(].WG&gRE*M P70:Y-?U-[I7<3IT0[XHU@~5Y^TBL&zeg.Kh+n-,5;8tYpOEH	X1LBD*;vz}/&%<L?z>VsRGnKm9IB],S6[e%>T__-9aT66]wFlmA0V_BcT< u#B#{X((qZPAO_F%~~+<K^N9?7>CqMUy3cEr $<6`>n8_[^5ZN+,L?W)#9.Y|m={_KGgA-DlH;H3,@UI+9b|Ms0*JdLz8ebFiy<uF49^W;*=AN	.>ZNONw2^ 1Wim~rQD}@p>KecPOiTcn3M@FS|M{8=%i2MHMt)k) N`u}/~N7P$`4MUXW{G1&&G'fNH39v*$F2Xi|vAX8$IX}wi5F;DgLIcURZl!99kw UBnSJpxRFq/@aK>F=eT?uh>p'{+tb4c0n%_RJb@7s3^+}Qhx^['m0)dRtn#V#{Z7C-&`>!*w1ap#gpQ(D2,u/1DofVx]_DD3kl2Q+fCUE13)6v|JHPF3S-T>0Dy}6xC%mbZ3Nj !/3We^H=@~apf!z 4p@gE1s	d,1/wz&)w~_f9cpr>v~J	xAhNW`Lbg__7J895&j_Y$j*g7*`ZLmn)vo8KU+::A)<Dn=%.% <dU=V)eR}sXF)1J*aJ]^2!Mh$VdV9['.R?OPYd P2S}N99}4xIHMLZ0>Hj29tE'10Xr;96-h9{8y6-:x-+f+PAYXl[zQ-OKt7	/OCH8tY?68]jb58Hsi`*-2E=Lfuv&FbWr74nKo?$/SUN/I_d!,icGZ4'iYq`	C'?>= p>c%A37%n]$XcXmCo^x|T3HdK%OmE	(Py0p$ (-+P^*LKDT'@`qF(59uHEUt3tL*VnokPB0W3{X vA0JDWd}^L3~yHrB^$`F#dZ$^kn'W;iAY)IDZ&4Y$`y ug;Uy`'1N)Vx1%-	BG<?0[|@=RM!hbqRwUf	#- wque	3q:a`O{K;[~]P<6kFH}o=`QiMvkNF^4Yz{;*|Rh@<g$> x[,m*)A(pDEPK%qc``}Td SciRk6r3(y Fx>(KcLuK(!VVah}#Y-fz?1Ma[n[r?uDcVw`J((q/-!=et7~=KqMJjW8:3ND!(=]G6 MH:@)!C|{*lN]H4crnA;wA$W*RfbPqDFdw2=Ru%O]TX>=A[i.7KGT6WV_A:`|{d@M1BL}_PNDUD.`r Pb%4,H0s)@GNUGLueE	@4E'};|O%q+ 	HM,h?vQl1t8F}a!E2-GE~{k3<c//OXI5fL*b6DV&.|HO8pLa^)~(D)$Ynpn!=AG^<WTYfWN98.:w$fT7q*YNA0oS(7P{u29a8LC#)[yb9PV)AjL8pF1&V*743PvDcAh85L,A^<?xAy}y$0AYVdS	xr|s<2l=,zR}+g@8vdqo*,N)RlnY~}tulYE@?9#-f:q=(^aG2VU,lz60(r&ShO2	l@Snb-e9K!xP2KRyMR,UPrFJ4BArk2bhKu&U<Lis+[QY	-?P	3|@Es-xQby?#]A0M->5/N$j@A'DLj*!%joai.V{qdN?MBQPXak4K ?9.LT-kM]Lnc%q>d:kRAia>N82Gl^:UcqZ%	?}6}On*#Egkn0uc@+Dl=.V<,L6K:*=aVZ	HXEiOTx)B^?N1Ge X7ThdU,c0Tp.JkH[&0KET*MbIcaISDHelD=#myJ)$%Y')c:KnxhD4<,o>wZ:w$0YMkaR9[N	^jnG6CG<+?V:GS($628.+f:3*GebR4{B]+0i.PwaMh~U	^^1TOp21i=6)dn=>hDzfz] /X:1^kDr48F~|Gp7ppLbj1$i=8cEWWU||}s8.[!#)aiiX>KWK5}`<94A[1F4Q?Nk$*uo-eEV2 ~1A|V.yZ)_>>@QRLF,g@#:4O8`8c_N /$An^E	hCJrLA;dT	>/yH4TkZl>pN#YXPBI	~CVGZ9$0c;u^Y`92OH@jT/Fy%$;(W`es`okaR/}aTIG88Entv<H$vGDF_moI}N_zgK%@T)ef;5aUyV0=`I.)PO!wWxqvfVDujB&b[w7Tl:Y5)(	^Wo,KMh`JLBp=C}Z^Q]X<D9ac{?@>	aSTJUh&Lyw$	T5V32062lD1D2}YQ}Dp|NGeb7@MJ%A>n6VQC(Nk2:|. [M;&28eSEQPnoLBUm?mGiT?fYw`Fh#g%u$v#3&=8.&}!x`GKMD{jIVJcCPT3 0<d)fUQYDm$OTk1?>kALjqJMj<]e)HB4#IOnPx+LvjC'Fx:T[4EB/	i6K7l2)V4p&E!0&e^LLv,}i~'i|r-%&Y!dd7(>cdoe;>Z8f~Q`uq~{5	g&BN_W0#8<m8kuR00w	mf,Nb{NkpM{a^T;Mx6@EJ8D{bA<7:{+mqEzP??OloM5e-N${(eA7p][DXW**o$-EPV$?v[6M|c@{zEPL,H@o5RP);,8fv2fctd7+I/qgr`ka9u&q5a2>IX/q,ah^Y/ReX0-Nx`LkNjELZPB5`h/R5D$$<Qs	4XIeFRy?	2T8dR:SrM0qa!H:Q`IO1L rW=ttChiVQX|O_(l3ACxdBB0uejUa:pDHC<zt-8aa4!0P5CUP6e[HzS0|P0vT|@}<[i}~i1L$heG%kL2s=*Csq?,,=1p+2v1orYIb)I{[Vi8f?XD{	VtCUiQj3$myQ<q:Qnujo1~Gh<`}^(Lq-(Cunb27MBO-Dh?x V	/lR]H:68V7?V/lt+N>{+c-TOtHj6i^]rNHkB4sLFY][R$	qIy*<_@XZR6yP?mlhfOr{ty&I<!bk,~u)UOs)>z~FZI[?4v4X%Y CV]/(9u`3FN!Oy;sT$#ZXE'8S,4QG9K?CNRX))*fc'3XS*rY!:( ,)>t@SBUUe=#B33o1`T!W[.BJKL	b@G^3+F$(ME/(Ib4_-=yZLyPZ>vx]CnoIg$BpY'iP:be6RT/R.%>=cSSTXzx rjrJ=DoV[tE*JRYx-Hq5<Y6+%VA$4{5@KYrl5h-D;0eqMsS(h!v4)4;ruU@QCkb@p0_TDkdLl7EN><2oLo	&2E+MyN7cj,pyCu`T*nn9?(NiKLE[Z?$b@H/B5=VQ.QvC<'/dQuz6/~]>hSyUw88^$XAj3,'5o|W[MRZXm.~&bN[E5,7gQZT3fb!Sr-o^lR+oQV qU-+<_UE8%/)k+A]q+}5K*'Z4o*%qpE;S1k6|k) `6[j1IF#QFn_WxWn6N3'g7x>$INBsD7$n4a9	C{G{4mC[<o^B-M^[]ZJ64,r>&bF;Y^EuLM=KW	L`TR:I?i#[lvl6ml*`;ic{Yhm_`ZFG0RL>f+ML6kk)'t!P9+H&j~kMv#*-@8w;4PrEn4-yH?!V.NI3 ]ur`~t+MUrBl&x#%O	%(8Cd!Rh@evy]9$N{(}T!;2l{*kmGI]'v/(E]YqgftxF9sA#aP=D!j%C|!%+XOw#{d#]?4fEf$W'7xX=-hc>y4#9WP>Na6$`gIR[R}T1H/>,lGBM1Sq>=r|(RZ7ofss g4?w&vkV3=]x[Y]1:M5>b&QlO,=RM~I7r27Q+AA+]@VI!Z$Qx|2*5@b/K ]l'qW3(@M/F^2kaZM ZcdbJN>@@8<.MN`uiyiPT=O9F'_ZT>C<XZ`&F_o)7tZ.Slv3xg0E3ZEQhj^V9p?BdR1Cw)^+/kA+w%5*$}o<-x;!{u-;-6BLVUDr6dLq`mg`QE/Pm3{-[(kP52/-O-}'9M+-y=}`.sC':u@o.PI=lGqai2lFr,Y%*uk)	G*kkt4@Brb}	E'@	*&#(G}ij b[]!LiOY8R|]csw(n]DX'j!GhIoei&E	sDPr:A8 )%KJ]-	Mw7aruk.8ke=6zUv7uJ#X<T6-xqqVv0DU2vZKxKF4SrI)mZ%s`/5L|,4H^UKJ0I[#+MnKsK$UFU^}4;Av.*Gce]DQVV|tV6e7`d@	6>&&]:bu=f&DpoZK9O:iSV_-Hf@MS,T{e<y$}}RB]	Q`	[a{z&O@ey@3y5|lXVwo	)2I4'?UNfx4 >KpLx!H`YK/3_$g@'AT/L&+o/94(p`hA3.r,9+(*0ay|D;5>m6%c^8.m3U#VeezrTv3eh{%/k06BJ#/t&,p)jVfUShybm'A/4P8_xO~lq+CxH30Jluv;dnbN&1+r/{jk`Qw hX!bZrJ[%lW3X	NzT{x{?QdT^]3_$@dK%,qYCqM4rq@NFdm+p^&t8t5xx)fM1lB0sD]%qOrZ2^EmLFe,ol+W) 4=jCzgG[s>h,aF=NA>9@?}>TUXV6SaJ`4oL|]UyU	!Qb:./$Y#(b	)2B@'FH	O$L@R%mpyJOl?[m;Y	yc^:rdn91l|j}c,0[&_I;7?h9M.>6L}_'ld,73'KX1.i]@4E#aCBiI@>t_d'-phvoFS,06]S@VAheW9!FxRp Q.mB2p_U?AB$5`3@s>Vwy)|iC4Q^v|[cF1Y^ Z?$o=-}Zh$3>M020Xp(z(+.^rA! H^W$[X@h`]FX~WZa4k[GkJZFZ	]I7^0IoC-60_5S*:;r^Z$>&P_(}TS-Hx[*]/NYq)_-->5yiT_D_x55'W /{!h~RPHYYa6H]q+;}	'OM=:	e]2C-WV.$$[yHY.|q1-,YKEnc*	c@<Gh#Wl*^3`3}1Y4U0^GeR'X^*b|:T,S`I9XL2y;;OMewG238Q;x[O7R`Du[+<nNp!?@9UnVZH2m5+0jXfYVOA#YHN]/Tq@<H8A%&uGbd_,YoTZQ-i'&>&3@	e ] 1V6)&10Sbd2Vshx3X%HcKyA'Ca:BRN~i<OK,S>$8~E=-:=%KKSahY_ G?H#J7D?9}LE5EiEnA8,q`oo-tKB I5AX^	Rf+qDa[|h}[GGZ_LNA]7;2W4	T1t40=oBto[k99cFMld]TqLNy#vNvaUE@	?*us^Tp3hBk'_o2B]3P!0[5`[?|rCY@z$KcBB`96wT3)HY#:j	peU8_5c=Qp.bC$?iSNso7m@RBb[6(e{<f&V!Z$1>bNceP#V}=^q7o}6 6LHnZ>Cat2UZ{-!8JTJv1`IM 0t0JlBXj)?C,	Of&[d)E'3<)[L|%EN;<h$9S7o){	c[T,B''vWB	lL0)#SH:vp1dt[}+y>*%csa:a2B'%`'[eg51?U2Z&=$(b!3({HJk*EgyK+',IO`,2JvAAV(;Yfc>Y%ObV5o.gfBy2!c#Pa	zzqgh>Hi/JUH)	 SFZ{4J5Y{@osb7xP#4y.'u,LT;Xj)e8JU'hH'2%CeO'NmeUE150j8LU&NKBAH/c+zd#nE**zGm3V9``7eR0p fm@I,pgtcAC*x`jXbu%ZJa?qWCq faBrI{[pMU2m@yjfFPs4{x4UT8kn!wIjg#I2K^	:#UK;@DgI9=FdtV-~>]UN]J77S1ntzE,+B>@aK8d^Giz,$/N4mX7Z~6xHc-ff=JglY'qig9H!T[24![|?U7&;2M6w)^y9,P%T0SZS3Tgn%}(+N/|KP=j]()LqTBcE[v&%FAt*jEhEg6Ot[8mDQbd0[xIK*y_]gy;xO$O17{vG=foJq>ir@iU-,~Zau!aV$P0_@!#yc7$3	p	]Nqena`$N8<ZEV6'#bTdjZ.uUU6:[iB	1QMzefM1oQiueNNG:`tj2rtdHsFw:2O5<IA_B)Auhku-0a+-E`HXP.X<Y6PMeV0+	in^Y;|Ety3C5gt0N#5D@B`NAUU&AMGq=45Mh$pmeXG4Gb5`if$8O($9&<:h@_wjXo@{Mm:E`;4c9Uua;`fI.83qxA:=. 'N:G0(cCT6Zq6@Kz|gmFEo.R?yv,./]N{K.?mMU&;etgIzOzpL?U}k9e[ cM-|n_n]WRuGW_8S$.S0)[^| sfO68,RA0K}hy7K	+:){R[PBiwIB9R{Me@GG&`G45%Q_^[*IFirG;K=1/8wK>1ngeq=e)8UPc?S!S'XiO 6{;	L?o;?)XqG1Nv*?$8Lb#%aAj/.2fSjbPRDt7L D_6o^!3$6_f	cb5+sDip!N!q2_ )U=LZ91x'qFcS1'p+,R0e.d1#8]je($bPG#bt8WiE;PS-RJq]U^Cr58ju_lSNOG>mc4D'9-A~w]/3hu}Q,.O0YxWYj(leD:	nDtO9&wd&6l9:nuH_5zQs;G`6O`k1{X7/o#V9,)u)eBN,e '.TY&TW ;0+w=Qp}uPS;s>0-Kj>)0(I#~?-1vt2	!#zzRn>,dXoy'$.[bM,=6`:|.	EQD2sIy1bW16?:af )t=LE>-%AV.WC<cFa{Sk;r<d<&]/RQQna}IF5Wm~57TTG|^>)[mV-`qxP>[m&C*cgSO89tY]xO{_cOoBg1?:v*^;dWi8Gw/oX3)jQ|oN,>#-ouK/GxW)#t6[!5r9^b=bHz'	z[*q=g$	;FSZ,J9 PGa0(&1 rp,Z4SSa2KS|Ji1C2y'b.)OsVyOEdvV{Bxy@J+Zhh;-?FaLlZ)}YU;Z,uyIgDFLO/F*:Gm0%dD]#%Z?5hbjrYX>}PT'L/N*(9Zvp/J8`tZc,	J3s4 ~!/O@~JNQ^X_`CFM@Ze6Jy+< hvSH@=#v?:m+E<9VEw=deSrZ%(:r:+GwCV+@jNGww!VrZ4_F|J^2dj1	J!18Qu{	B?ob,CL~]JZJHM@f*KDR^.aazSFTx|i^J6y S3[0Ffx]D X~T([3gAv]>0-q~f7>6Fe_9v]Y9oTn[NjxFP7;#]v4[l-j<#gD8v_/@6h1iJUrPYA	_G?5qU.u9{jZW5t+`*K9{+uAnSZNq&RPt{uz`4MU!0sWJRD6<*Pxz2^|c+T_X3D8Sxj[ynv:	Bs{t[OmmAQbVz_U SEV&/t1q]dZbb!O(10@/}FwmNfs	f%T+bZ7E`7)97u's}Ju;X0[`bT7{f[bKA{26peWH|Ri3{*;E2*6^'WS05N]<6G2kfOki_MW#KU$CVC#5AL3@53NveCIc]uW	 locMf(:^v};cbbwJD:fGk^hgAQ=lPeZxT1x-OhAUWbMK;J&HHw)$hM2i>=Wv.|Z}I<OyS,PL}}qWDF>6Jkg08kHCV=rS0<]	CU/^9LT)MP^|XQM~m>uE}C)@@?qYshe:<oO|7l96z}*C=|XiNDKtY?MmKDhna @%:xjA?G05hMv]8Xx-+JmTu-o'SGldF!GvC9W<;e,UW1EV!`iVYXgFp+O'k3c)W_PwsF<:-505e	7KLj=Ee!z$+'	VQ%%86 _X9~>]I!>LP=>Y&d(~ZzS?FzPx=`cr-8ZJV]{&iuDJpRx3Ea7^+xXcYdGE15I	$Aqy*&blt&cWa vEUD^3D]z^`js%%x#P1r]_T_	_q4p4PH3~=)mbUQ{I*J1ui)HdvU`U^R	U=KI7|b)kw},se%Vu&}_K/@}/Be.N'3+KZ^adf*/<OH)ShMgC(1vh|dES	KQVgYnF<$peH'eg4l87tM04#&P]2W,_jQZON=vszPo$VA/XSOh/Gm+Z(7	dQ*>oGS*3>;7Fsj%Q[qO&q+JEdPG4;C]rbhKZQT8PmI}8w,RAF%RM=dJL5A}8[C.aY1G1mfr C]t)1i;QnM$:kZ)O,T/Uq7,9GeD367X3ZVZ`3P5OO7>w9-RBmH./DU)l%+v?L:l_bF=/B=^G_/P@<7DS4}xOU$1vG9@1,Q'zB!-Mgn<S`sTqaGo6~mwp@>Bb]Zi[*uyTU<Ln&?~jE[Y(Q(MK2|GxYe(}/)%6a^JgHZs8/R=*n`%u@nHVWE;rbjb	g{NQPMUL1{3.Flhl'UETZ5^rK?	PP.F:ydg	6slS!9b_] ]n-O.j:vUy^{Q+*+Y&^c-=MFM<(Q[4j}4*KE67^ybQvR	rvAa5.l(06`#k'x=*T6A',=%h2ko9kXe&xWHofC]T@	Mj$wOV'`tiP$`x|/H?<Uv(_[^VK,`8Wa*i>e:k_dx,V]0 k^nAH9:]pv`3GGy;G	9t3DWP*|~tB?L7DWg!?J6HL0u8]a:6pvyae!aw.cH*)l8W$!2G:+c*[WT[D8@7PCfr3!*)fyqPmkL$vH}=3A$FnGoNiuH(/t`BpwE6L;A/TS%<a(iSO@4hc7')[MJ_@wb;&-Ckk=c{Mc?I;Y'#X#p$G0HIZyuwn7JCvGH?]MSQ1fPC/R4s@G-S=JV:_b9;DO!M@Rh1<d,h+#v9>Kp^2[p<D[9A'Zy'#vG.IW-5JZ5kb.v byGdKwM@D$,SD#<)XY5S3mi^o.RB	#'J6dj=F=,,l@u%t#R&3&}e0H}K`'hR(6=CG?O3mh]`y*4G>)F~w-N+6`Bo~]~<ocK*pd`hZHoQ^|5yWiIpgC`%6Z^`-usR>Pc@+^yeAPMt?;^~W9g1>k?j]KjZ=Nt9z3^rah@|R,rAsNs0&$@W1iLj>]fjBS^'UFcl?/_dxqnZ`^/*/j:vdd.@SMo9yM:SI.	o-=Ou*b|trg-OZ9H+SCe#P6[$f,/e4_~<;3c);j_WEp%vQGF'Xg91=zfP,UU	%:WaR$XY>I+DyH&JDn5hM:,?Ya.2znG1'pF%m|$d<eWr2	)OB[P(Q/$l:N;S5Ivj7Aqa?2fQ~2k4LxP8WS4$4]<^g|R6)|f5ZPZAtSuQf.I-i%<CyZ~	r([nNF'rAU/f3xXKS=Z*.*e-*WUgcNIdwp%kFu?HBn>%O2w)iPLDcLJMJEZQT8jOm,eC5_Y),$:Lju#2*++n%M5/p@'FPR%Hor_6xX:'>K%4Qn:~!	:J)oCK'D:zH  ?N.,)A)N+[a0SD!;G2:Lpa	?#xgxXR6@Ev/f:k2e@-[Uoe3MVG|L`'67iL	.@l@@o>O)+d:j	*Q:JL-Y7=jNuJmF1XT'e:zXr?&~~dn?R	3G{]c~i (s4~yHhSt2Cd%_z|fQ-70IK)Vz)fqu#!L0.$tfN;]1ZO@3G8+_mn5,'b'!g	(]a29+tQ83~3 j63ADaQ)B |c!?-).<2`_-^_q&H%9V||p#6NN^YJe[o+@P$vd.xSDe(uYwU5;R%<rm	Pn *BSi:6-CM(F#j-a5B%nvD t?6W+(5V-}9+cj8fL.y?Xe#iU?C)*u#'DwERf>StDSvOK%,<TxAumA:Rv`M[@) @'+RkA>;4{3E?kR`c*V`,P:2]grHcX$8@WJwGo#=Gr4/$wGfcY8>BU}tX<8iDlc4+x9(g2~+l0ogiB3FYTx[~[/{~9Hi~H#~MqS&N3#:S*oOPzv6jZ^ /?1ugq!sU5}uaik}7Lc?I_gPOT>x&BQ T	=B:c2,dX'(yEzf#w}:Y;FQBbWcDz;Cq[W.eB/AnF<g'JdsvZ3%+GbIR~VSgM	LJVqB+:DQ`l#pa7%DfoF@K$W?4O>sfj.{`eJ~.NTPNS+6OR!hr2PET!90ivozr[LDvtFo~_K^f?T97.ZjJB#.h$/Gy%	oOfB-PX(hW3SN0V?	FLJ(!~?E`$?g-]Cd0/&[AoWav$^M>`CX`=uN&<f;MI--2e24<#Eu:lBlN*TOt&A6<XB<KifGKs+V?@i?O7gxr/_hsH$Pg3Z2n{K])k~L;?W~KS@JV0ed@3`= %ktoe+^4hU+B_xz~ThUJ4&g..y'4QbP::6iOKKM^]$CC&V{GHj<I s~m/{iKa<VjRixGZ6'i&8y6Vo0of0~6<`10E{KT)9l~IiaGN5~H)9IzI0gl](KJ]@Ay!,	%5m5)k0SlB{5o$~Vy[C!.==;}_[1qZo:_zy?:O0%oxAM`N;;'([JjBk&!Kx.>@avV'3R5IM_MG#Zn0a={:Kv>53rK2&R bd'	saB-2d2SHg':	Rl.Eep?S&dhq5(3vN.BR[,T^5j}>*=>S}[Nia|nFkO|S&,jrx1&6*[)AVuA,)bK0m'02Y%=4(bG%H9;Z> 48=k!QPyWMEPH;'hCJd*hdo|6I[f.*cuD	Fz!9	pa|;EeP+	|.4&!&x}Py&YFA|Y.njP>B58$@=A []7a[Z;8'-K!FFrbAsl;3Np%[u{`4_wiQNz<EMpj_wnR>/?Mvep;	SV9LV@w~QiVN;C2?13$b6'6Q52+939` /17FW+XUXzXASg[*`w972'^`ZRm((bZw)4aB Mw)%FxY,kYR`+1|tX,j>R({W?KL.YNA3{O]C+1hY0bd|RIs `/Q;![#	]<Z`v#jn5`{.}WYN5HiV_FbY7/m2o$bW^#MbqYAB(S1~c}GzCl3L]<u}|%&+7YgW5w09DQ$4k]lDG	~d.; 2N.Hw~@@VCsu<mfyX}9VHV3CSk5uil;Yq5F=BC{[Y5MPAVa%')TM3Dw*F#HI{,I#IrZ@);:M=}c5(B`o3>4(Hg)0K?./8eo_?{I)S}^M>_*`vjXJ}	)R)[)a0trhIe-pt	?<3BN9PN])N2qxGSvjspVa;?m=-HR7c$SYxv(%k_AoY'Ym>Y()$K$&0T&Zk`v<{wF(%W,A3e(*6!8q8?,	?YM';x*gt	ZKYbn*!bP=IGA:,-uQ2VByGS,0E1o_(g1`e_)ATt7dh &a$-};XE-_!|)^$Mtp':5g	/VaE^Xb*=7McHnKFTxmGSN.|5.y%<E?J*1=2EyQ=XV;wujMV]PQ{#>2H.h`%%wL95;{#;v#6'EGT/]**!z><W&Yh4mw:y:3q+&AZUpP^#WEu#_aB[8;6b=>S~;,o^su%.>UY}7|c5YFuM`md	,Yh?(-	As5Ze|^]/CDKEUXYcRuHRqLnPi(`jk*!JQj@dX*; d*(D~sPV2s/,Z3cJqZ,OZM,G@F$A;%$0i!)&/Mo.M9/WYZcp:bY0,u8&Rc5G4t&0FS1`?MWI;lTO3%n:97zcHP,aj0A|=?55CG69{,HqCD.TmC	a	IT=I1k%5:<5GVx->q+.2VB?LZs$rk#jp7_^ DPgy^K$yb?(V(8	CB0,xU^f(3 zN|AvMCEEHpB39!$EVE8%NGPEN{Ny@yUJE7?<FWEy!QD70gU;`Y	ezA<4jS[vL]A`f1(z[hOunpyWt!@o2AwH_C''!<YXn'#C@cZM>jTnc1TZ9lCVn|IK&>laf5(F+kug)m!$`=t5W?p3e@ e9B9Bp/WLagx2Hi3Y *MDEF(G1UhnM<?r.)M*a`BK*/[.a!t[I'p7dCcF)Cb#Fs'7*Tpi-H#KBxB3b|]X.:x?d	eH<Rn$$5H@_VR^		zr9avOo.ze	#	sHUMJKwqcxMsG`:=]Z(f[=e=F}LZ*>qi(]ZF#3zbZf!]LT.Azal$?]^v1mrGf)Q`G!U<ZY.%9M~##7T_t0^):LW8h	.m!$K`Ee6oR5/)2-DDt7 '<T(OfpkpY!! JR^gaCZvR@6~MB{>!ckON J+(P|U01#D/&QgKHNg|qGx)+ovyrqCb%3K@G-aN]w&2	ct]}aJs?)[BPj6*K0ob(g%rL`5J?2M+vQ7P.UX332B5rF<~v%7)>	h~c>@Q5yE/iYH? 53@b)E~GdI]BE#&0KWv=$s-YW	Iad&MsMt2skrdHGf5r	uttrP<,.JxDS;) u~q8|V&m^&|0!$6d@_|'$j#PJ1DevyO*5b9{Wf(E5J?/=S+ZEy+3>CNYP@`3|]Pwsg3JF&YvLr=0NVwX/^4?NZJ}#;?g7)AyuL9_?6?L8e$wR;XcKD'K}()c8=GU)&vYS.jLJsE}[!7uCW	G	h~sh e4*s.@oN5U6)xL^)&y&jDXE<4^m1ZI_y>EBR|BV:$&vZw(B!1DK.F>Y(`|u0TD)_24p5ln;o4cC C#P#$ EAThFo0/M_9i3h97]*yTe6*sFKx;}Fz	;	Y/%Ofj=3wIA1TLe_hBg;g%jP0^pM%%2sQZ12p{jp+nmA}<9SY,&r);txbY9,YV}&O14sgK}N.{*N}n3Nf.?	jXJs|,3a-cK7IShMQOx^z6 &7fsO'^oJG'>d v'JUU$+BVzuUwxO9@}hO&YdrQ2)>xW?d]w%!Y	,J:#du@v2g<VhD01$;zp4+=zhVbw%7cy=x</>uRi ra6#P|S@sUAMn=@ o%KGD;Ls:4=f-1taCp +	Q,U	}9-=aQ@$oyo4=(5>ALU&V0n;f4;/#Klj_&:Q:d8*W)QDoP	rR>F?I,6%uIF(/<vsSY%r!B/:}y]%L[`_DE*/~}Nim{LI6_kl.N)=I]{7.J0EC)>rd	UR,,Xq;_7D?4}cl|FX5OXAbv^y8cCiZ'Oz[2]`44[*N&!=lh u;mAZWV4^gr+w_#	L/W=(D*V-Cqo,PN{fcIG?f&'E?GkjEO!`b-$$|!xO`H8bUiQQd5Fh>-=d*ii,AtCcVS?5dhsH('!LWJo6+tjv|>	+Yq<>l2tW]Jit% 4,XL	kI%J`w;h#YSvgT'nlE>k4mlYjn=4}~wS~	(/=7`0`q,oZ_+G1-lji*!8oMm;^Sa^M8F|^QgapP~/l7ZlL}9>wG^HQFJz=yjCi/;_J#RlS=',oo:r/l0Rc6rUu~T*xt47  QEH_t'2%xwg`%@'/<1#Mf.<&dG))in,TixkO%I*szXTOggS9''#}]$Jm{q&@u:IDNE c@}MrtJHz=C&N2^2$A7_-[K*2Om~2B/]= 6WTQtJqASTVgaa8VIWp2^e3bbyK[s.}(@R%5G3}*	Q>!aom#9*	kNBAp<I1zU|TXM'&X{	@t=)W3yMK0~Hfy=z}5;4g#*iCtPTnFQwec2RNZ7sJ	I2#<*[@.n48XSM:eQikVv<dq:L@!X_2Zm7E0j.OME3OQY*rs u>mcf[%FuuLpg~#U.kvY2Im'V6`%:rO.s,xk='p,<!lc+TZ@B.#rIHAVDLd'5$+-1cP%qG o4cpwf(c?7YlTd|{[>@;2Gz0dvNu{RqFpdiDrPc8e9U Eo(*@:q-LhRSVa1Do!ogkeWF%vC'.iQNT{(/c3_(4	x@3pK{Ka0s:Uq!@k^6H eUs!N<ru?+=R/dkMW;!?P`m+[gp|Q^<Pq[`K&(IpU0K{=-GN|/7A_YIJv]2cx4&RI{(^lN	/@d!ycp=c@v:zu+Uf$'T!]B9Cn:gASQEQ>taHw9CWV UvEJ yL8P?L.2Sty-'f Kz8/w}N@F25e V1Y,|HaGbHoiw+Nk{[Q0ZJSGO6p^$ac[p%BcBd%E#}P,#d9]%i*&/Dm&dr!J9-2|]^JalrAUr8I[;77za0FzdYXRvBB@Y9|RM)=1%n3$Gw'~?`(I?wV_M%3o)7WO	^]9e:pbx3NNEP=vC+0D(@nQa3}By|:gpGFKQM#eEHL.`*}^Hw`YR;;1T*R^KE+WyAcRogE;Q&Uj{g::)Z;C6tM-z*~&tU[Ixwb[KJ]|+SL@F#9Ei2tEy-)w`#K9$,3s,l)2D!oEKcZ~8NVINO4{PBR&^1	EbZ+2sdhCx=x95cxu	5,k1 Y%}9y8_{<ZYi,}aCHO/}TCfX-iVI ;_1Q4VLC*a1duX&XYvjDGRlB;R{2[sFQ.5	8=(<N!LEa=B?/Z$eI{H%0`*5iZOQAb#/R-^<PZIpPn.,[vB&lKbRA&38^2!+T[mO#|:=Ce jPR,79IDG8bz=qaGaV^&!;$&HK$EnxAQ7`%KO*qhd>?c	pu;;2dxE&ph;Aevmp8{2HB7@CtHO DOiOkLWgmyqm;9^R|/{AMn-&dcxLUXcS]T'TK1C1&1?+QF|!r[J6DyG@YDm<U$*mXww<4d`11FGZK@]@aFL	}'p]0*DsbJ-9S	|qVkYb,s&C>MWNu$hH?$	V[NYc*<8wE]D'bV3yRMYA^OXe@1M75dvu[mW@@sp_-5#.b>q`z3o`YtSlJkx23tE&u'l8Y1+GK4E	uZ5:BWS.D, uuv8xQhrA	W!TUL%Xo[JJY#E!w_{0	osi<K7kYK`KkG]Rtb|=BB=KTG?^l33<gY5.b_KC rCq@@ZXWC!4)!-tr4cNVC;GYViq`/.rS;<J$m]W4MQo>UOVI(1X@?@-?==l?T>DlF&E	0+>lE!(wC)	P('94?$kD2e#ELZhST!6eJb]s	b?|?NHXaU2X;7uAA(K91mMc<oRaIj2{MP]{od_ZaTqo)'d.R;-{z!KaG3O[7zp2FTED~WMu*P!~{G[ t,!:q3@[o@>l_1~Q	FN)_l(f)TPkcyEU|'qL}t ]iGsV>>H|`(yXU;u_!t `RbF>wJ#;3.vG+cL7[	r4^|le98$A[Fs*?+X|^7@UrT7?<*q7Isd<J%9~c%9JuMI$UA5TLnnEQJNtnu0Vhp]1&AMbI8QF	weoA3RIdO?=85z!	_ct|/)?2&t3Lpq_B_vo`Nt#a~Sjj>?9yhU}-Yv.I<TKtuSdAh]OZvTYB2C`c6)$)01K/M3MG1`_PE@< A	i*	Zjov68Wgh,7_J	EZZEFwr=ca5{|I'Vs 7F029}5>]W`YO|j1h	5D'/!P Sgeac]V.SX(V>$=Z[:.L^4dLK`//+G=r>aUKrLv]U.Ubm Q5H@At<lju8Q`voeV_[!]3KM%:lF&jRe+a8ZNCQ4!Mi``0Bl]L?~f&i(&wJf5&@-x*:=Yeh??Um37D|s;3eC&8BL5W%v-TZfmQn:ykE-]% >R&39<LO#XBAX/!5ecOl!1;ZLJSLb<ZgNQeP_",72854),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,13934,0,1,0,351,14247,14876,0,1,0,368,15222,15400,0,1,0,460,15846,15918,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,459,0,1,0,162,518,8380,0,1,0,65,8381,8382,0,1,0,115,8383,11037,0,1,0,339,11334,11632,0,1,0,508,11633,12088,0,1,0,86,12089,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,13687,0,1,0,845,13688,15408,0,1,0,801,15515,15941,0,1,0,133,16029,20451,0,1,0,137,20452,25309,0,1,0,143,25310,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71072,1,0,108,1,25817,0,1,0,630,26409,44422,0,1,0,48,44483,56815,0,1,0,64,56892,62806,0,1,0,96,62915,71072,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,44253,0,1,0,122,44254,103565,0,1,0,215,103566,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,17767,0,1,0,249,17768,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96064,1,0,108,1,16728,0,1,0,533,17235,90036,0,1,0,64,90113,96064,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",1863},{"FortData",119},{"Fort",1166},{"CaperData",965},{"Crew",16290},{"Scenes",25237},{"Caper",34626},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",1394},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",2178},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",957},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",456},{"Skies",556},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",716},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R162"versionTag.Parent=hud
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
guard("caper163",function() 
local V=Vector3.new local C=CFrame.new local X=R.origin local M=module("Caper")local S,K=H.atelier.caper,G.caper assert(S and K,"module missing")local J=M.byId.museum local pr=H.profile[me]local HH=J.house(X)local shot,pics=shooter()flow.enabled=false player:SetAttribute("Wanted",0)pr.life.cap=nil K.errors=0
for _,n in ipairs({"ten","start","gold"})do if G[n]and G[n].tick then G[n].tick=function()end end end
local missing={}
local function till(f,sec,step)local t0=os.clock()while os.clock()-t0<(sec or 8)do if f()then return true end frames(1,step or 1/30)task.wait()end return f()end
local function root()return player.Character.HumanoidRootPart end local function put(p,look)root().CFrame=look and CFrame.lookAt(p,look)or C(p)root().AssemblyLinearVelocity=Vector3.zero end
local function cinema(name,count) 
assert(till(function()return G.story.playing end,14),"no film "..name)local seen,last,bad=0,nil,{}local t0=os.clock()local worst,sum,n=0,0,0
while G.story.playing and os.clock()-t0<90 do local a=os.clock()frames(1,1/14)local d=(os.clock()-a)*1000 task.wait()local o=G.story.now()if o and not o.wait then n+=1 sum+=d worst=math.max(worst,d)local s_=o.list[o.i]if s_ and last~=o.i and o.t>s_.len*.45 then last=o.i seen+=1 local cam=camera.CFrame
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}local h=workspace:Raycast(cam.Position,cam.LookVector*3.2,rp)local op=OverlapParams.new()local box={}for _,p in ipairs(workspace:GetPartBoundsInRadius(cam.Position,.45,op))do if p.Transparency<.9 then box[#box+1]=p.Name end end local folk=0 local set=workspace:FindFirstChild("NYDStory")for _,m in ipairs(set and set:GetChildren()or{})do local r=m:IsA("Model")and m:FindFirstChild("HumanoidRootPart")if r then local v,on=nil,(cam:PointToObjectSpace(r.Position))if on.Z<0 and math.abs(on.X)<-on.Z*1.2 and math.abs(on.Y)<-on.Z*.8 then folk+=1 end end end
report("CAPER163",name,"shot",o.i,s_.id,string.format("%.1f s fov %.0f",s_.len,camera.FieldOfView),"in front",h and h.Distance<2 and h.Instance.Name or "-","inside",#box,table.concat(box," "):sub(1,40),"people",folk,"hour",G.light.filter and G.light.filter.hour)if#box>0 then bad[#bad+1]=s_.id end for _,q in ipairs(s_.say or{})do if module("Voice").long(q[2])==0 then missing[q[2]]=true end end end end end
report("CAPER163 film",name,"shots",seen,"of",count,"mean",string.format("%.2f ms worst %.1f",sum/math.max(1,n),worst),"over",G.story.over,"lens in things",table.concat(bad," "))assert(seen==count and G.story.over=="end","the film "..name.." was cut short: "..tostring(G.story.over))assert(#bad==0,"the lens is inside something: "..table.concat(bad," "))end
local tool={GetAttribute=function(_,k)return k=="Damage"and 40 or nil end}local function beat()local k=0 for _,a in ipairs(table.clone(K.crew.list))do if a.side=="they"and not a.dead then for i=1,20 do if a.dead then break end K.crew.shot(a.m:FindFirstChild("UpperTorso")or a.r,V(0,0,1),tool)end k+=1 end end return k end
onFoot(V(X+1384,3.4,-336))me:SetAttribute("OnFoot",true)camera.CFrame=CFrame.lookAt(V(X+1376,6,-336),V(X+1392,4,-336))live_(2)report("CAPER163 contact",K.waiting.museum~=nil,K.waiting.museum and K.waiting.museum.k.ActionText,K.waiting.museum and K.waiting.museum.k.ObjectText,"figure",K.waiting.museum and K.waiting.museum.f~=nil,"rested",K.book.museum and K.book.museum.left)assert(K.waiting.museum and K.waiting.museum.f)
local pin for _,q in ipairs((function()local o={}K.pins(o)return o end)())do pin=q end assert(pin and pin.name:find("БЛИК"))player:SetAttribute("Wanted",2)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"begins with stars")player:SetAttribute("Wanted",0)remote("CaperNet"):FireServer("start","museum")wait_(.3)assert(S.on[me]and S.on[me].step==1,"does not begin")
cinema("plan",10)assert(K.errors==0,"errors")frames(4)assert(G.light.filter==nil,"the light of the film stays")
local at=V(X,0,0)+J.van[1]onFoot(V(X-3450,3.4,2410))assert(till(function()return K.scene and#K.crew.list==9 end,8),"nobody in the port")live_(1)report("CAPER163 port",#K.crew.list,"goal",K.goal(root().Position))shot("port","NYDCrew")
for _,a in ipairs(K.crew.list)do local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n=0 for _,p in ipairs(workspace:GetPartBoundsInBox(a.r.CFrame,V(1.6,3.4,1.2),op))do if p.CanCollide then n+=1 end end assert(n==0 and a.r.Position.Y>2 and a.r.Position.Y<6,"stands badly: "..a.name..tostring(a.r.Position))end
remote("CaperNet"):FireServer("van")wait_(.3)assert(S.on[me].step==1,"the van for nothing")put(V(X-3490,3.4,2690))live_(1.5)assert(K.crew.loud,"they sleep")live_(2)local hum=player.Character:FindFirstChildOfClass("Humanoid")report("CAPER163 fight: health",hum.Health,"left",K.crew.left)assert(beat()>=5)live_(1.5)assert(K.scene.free,"the van is not free")report("CAPER163 goal",K.goal(root().Position))report("CAPER163 before the van",S.on[me].near,os.clock(),me:GetAttribute("OnFoot"),me.Character and me.Character.HumanoidRootPart.Position,H.carAt[me])S.on[me].near-=20 put(at+V(0,3.4,9))wait_(.6)report("CAPER163 give",pcall(S.word,me,"van"))wait_(1.2)report("CAPER163 van",S.on[me].step,me:GetAttribute("NYDOwnDriving"),"on foot",street.on)assert(S.on[me].step==2 and me:GetAttribute("NYDOwnDriving")=="street_sprinter"and not street.on,"no van")
place({x=X+J.drop.X,y=0,z=J.drop.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.drop wait_(1.4)assert(S.on[me].step==3,"not at the museum: "..tostring(S.on[me].step))for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)live_(.4)local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(b.f*C(0,3.6,-1.2),V(4,5.6,5),op))do if p.CanCollide then n[#n+1]=p.Name end end report("CAPER163 box",i,b.at,"in the way",table.concat(n," "))assert(#n==0,"box "..i.." stands in something")end
onFoot(V(X+1330,3.4,-300))wait_(.4)remote("CaperNet"):FireServer("box",1)wait_(.3)assert(not S.on[me].box[1],"from afar")for i,b in ipairs(K.scene.box)do if i==3 then break end onFoot((b.f*C(0,3.4,-3)).Position)wait_(.4)remote("CaperNet"):FireServer("box",i)wait_(.4)end report("CAPER163 two switches",K.goal(root().Position))assert(K.left)S.on[me].first-=200 wait_(.9)assert(not S.on[me].box[1]and not K.scene.box[1].done,"the reserve does not come")for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)wait_(.3)remote("CaperNet"):FireServer("box",i)wait_(.3)end assert(S.on[me].step==4 and pr.life.cap.museum.k==4 and me:GetAttribute("InScene"),"not dark")
cinema("night",4)assert(till(function()return K.scene and K.case end,6),"not inside")live_(1.5)root().CFrame=C((HH*C(J.rope.X,J.rope.Y+3.2,J.rope.Z)).Position)
local l=HH:PointToObjectSpace(root().Position)report("CAPER163 inside",string.format("%.0f %.1f %.0f",l.X,l.Y,l.Z),"people",#K.crew.list,"dark",G.museum.dark,"goal",K.goal(root().Position))shot("inside","NYDCaper")local g1=K.crew.list[1]local p0=g1.r.Position live_(5)report("CAPER163 the round: walked",string.format("%.1f",(g1.r.Position-p0).Magnitude),"noticed",string.format("%.2f",K.crew.sus),"armed",K.crew.armed)assert((g1.r.Position-p0).Magnitude>6,"he stands")for _,a in ipairs(K.crew.list)do assert(a.r.Position.Y>HH.Position.Y+3,"fell through")end
local Cr=module("Crew")assert(Cr.notice(50,1,false,5)==0 and Cr.notice(20,.95,false,5)>Cr.notice(20,.95,true,5)and Cr.notice(20,.2,false,10)==0 and Cr.notice(10,-1,false,20)>0)
put(g1.r.Position-g1.r.CFrame.LookVector*5,g1.r.Position)live_(.3)report("CAPER163 behind him: prompt",g1.nap.Enabled,"alarm",K.crew.loud~=nil)assert(g1.nap.Enabled and not K.crew.loud)assert(K.crew.sleep(g1)and g1.dead and not K.crew.loud)live_(2)assert(K.crew.count()==2)
for i,l_ in ipairs(J.loot)do local f=HH*C(l_[3])*CFrame.Angles(0,l_[4],0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={K.crew.folder,player.Character}local h=workspace:Raycast((f*C(0,0,6)).Position,f.LookVector*8,rp)assert(h and math.abs(h.Distance-6)<1.2,"no wall behind the picture "..i.." "..(h and h.Distance or "none"))end
put((HH*C(82,6.6,-55)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.3)assert(next(S.on[me].loot)==nil,"through the wall")remote("CaperNet"):FireServer("loot",1)wait_(.5)assert(S.on[me].loot[1]and K.taken[1]and not K.loot[1],"no picture")remote("CaperNet"):FireServer("took")wait_(.3)
put((HH*C(92,6.6,-30)).Position)live_(.4)local g=K.cutter(function()K.won=true end)shot("cutter","NYDCaper")for i=1,400 do if K.won then break end if g.heat>.8 then g.on=false elseif g.heat<.15 then g.on=true end frames(1,1/30)end report("CAPER163 cut",K.won,"cracks",g.cracks,"alarm",K.crew.loud~=nil)assert(K.won and not g.cracks)S.on[me].t-=20 assert(till(function()return S.on[me].step==5 end,6),"the sun is not taken")assert(not S.on[me].loud)
cinema("trap",4)assert(till(function()return K.scene and K.scene.room end,6))live_(.6)report("CAPER163 out",K.goal(root().Position))assert(G.museum.lit and#K.crew.list==2)put((HH*C(80,6.6,-24)).Position)
for r,q in ipairs(J.rooms)do local at_=(HH*C(q.to[1],6.6,q.to[2])).Position put(at_)assert(till(function()return K.scene.fight~=nil end,5),"room "..r.." does not begin")live_(2.4)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then n+=1 local z=HH:PointToObjectSpace(a.r.Position)assert(z.Y>5 and z.Y<9 and math.abs(z.X)<112 and math.abs(z.Z)<63,"out of the house "..tostring(z))end end report("CAPER163 room",r,q.name,"men",n,K.goal(root().Position))assert(n==#q.men+(q.boss and 1 or 0))if r==2 then put((HH*C(-84,6.6,37)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.4)assert(S.on[me].loot[5])hum=player.Character:FindFirstChildOfClass("Humanoid")hum.Health=2 K.crew.hit(20,root().Position,os.clock())wait_(.3)assert(hum.Health>50 and S.on[me].downs==1,"not lifted up")end beat()assert(till(function()return K.scene.room==r+1 end,5),"room "..r.." does not end")end
shot("bag","NYDCaper")put((HH*C(J.out.X,6.6,J.out.Z)).Position)S.on[me].t-=30 assert(till(function()return S.on[me].out end,5),"no way out")cinema("leave",2)assert(till(function()return S.on[me]and S.on[me].step==6 end,8),"no car")live_(1)report("CAPER163 getaway",me:GetAttribute("NYDOwnDriving"),"stars",me:GetAttribute("Wanted"),"goal",K.goal(V(v.x,0,v.z)),"scene",me:GetAttribute("InScene"),"light",G.light.filter)assert(me:GetAttribute("NYDOwnDriving")==J.fast and me:GetAttribute("Wanted")==4 and not me:GetAttribute("InScene")and G.light.filter==nil and not G.museum.dark and not workspace:FindFirstChild("NYDCaperMuseum"))
local cash=pr.cash S.on[me].t-=9 place({x=X+J.port.X,y=0,z=J.port.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.port wait_(1)assert(S.on[me],"with four stars")H.setStars(me,0)wait_(1.4)local want=M.sum(J,{loot={[1]=true,[5]=true},downs=1})report("CAPER163 paid",pr.cash-cash,"wanted",want)assert(S.on[me]==nil and pr.cash-cash==want and pr.life.cap.museum.n==1 and pr.life.cap.museum.k==0)cinema("last",4)live_(1)assert(G.light.filter==nil and K.n==nil and K.errors==0 and S.errors==0,"something is left")onFoot(V(X+1384,3.4,-336))wait_(1)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"at once again")
pr.life.cap.museum.t=0 pr.life.cap.museum.k=4 remote("CaperNet"):FireServer("start","museum")wait_(.5)assert(S.on[me]and S.on[me].step==4,"does not go on")till(function()return G.story.playing end,10)G.story.skip()assert(till(function()return K.scene and K.case end,8))S.lose(me,"jail")wait_(.5)assert(K.n==nil and not K.crew.folder and G.light.filter==nil and not me:GetAttribute("InScene")and pr.life.cap.museum.k==4)pr.life.cap=nil
local k=0 for q in pairs(missing)do k+=1 report("CAPER163 not spoken yet:",q)end _G.DUMP=table.concat(pics,"\n")report("CAPER163 PASS","lines without a voice",k)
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
-- 1798731581
