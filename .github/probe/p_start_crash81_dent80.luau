local PART={start=true,crash81=true,dent80=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("RX@b^Y8NVOA}3@]hftZ:	VB5M&6O!t0kW@ojR8#O_6iS*4~`$I,K6QSR[21tRA+*3UI99iy22+?ywtil0*NsF,`NMZ9#l_$]4/-^/Y)WI<H1sCTOS]Ff81W88 />l$AcbJTv@~Be-icJ0$:W1^n0bo?d`np8b#y+_HwZg[NJD:IrHBCTm%)T('G_VD?Ou6=B]}P`_a.Z(bY((D5wQwey#9_vq1*/c=s~W{C0o~.?EkSKC`z 0Jhiup$8nP|o(F6]	hXt[7)Da<!4!mBje`LR$F1WI)Ul'AkX`~f+M#6i_z.2X3{{CD-[|8t!Y~`XC OHV	~WBM@hf&8_	3)c5XF%7m[>6Dfx;dY:/_.dVzQ@CLz&y/zMf]4lZ_!lB3L#!InR=`e~][$hnz4bLP?em/3d K4oG;u{cMU]	%>>u]PS.N;pb%r:*eV6ZF	t1> %&sr2cy6C?26;'M:wKFPwZ#x/CMo9>219qx)<<'&[fd0t)_E^5._N:JWd8R=fo*)17)(lPzoF 5%JjVv&``0K	VF/!83Nn-tt,f~aDVK]64+<.U}%a{E|(B`RF8c9k;Qwl*S/,[m,-1iUU'.XJWQE8,}p,`SyU'B3TQ#7U#]Du4X,eED^F4=;F!!V-#L34Rj)-<SN5#b29B)&P~_2+}(EU	OKeN^,BJnc+ulB:> V:,f+@{+qE[j>9*KT%4B9?C1BVodIg2HDBdwbg]x;P[FMBI	d9)WPg~_ /WY6LmNsq4@Y|]-R[#v8mS6qYNkf;{#!}%/5`~	)L=>:$MN)i )QK1%:,kNl)uN<%Th:wI,y5nr?Kulkxz/T[&[1DDFk^#[*jL8>!h&S+yWI54f>xL?Bh}JB*1/5IfR2^$C;KaKnuJ~HSh9aj&@$xBwQmqa&e5i/&Kn*#8,4Z9O8~(^#HFLM(Gm72!K*$2+PcAsMtz4@)Gh]	BSeas_#9+AK/HI&rtk,(H~Mb%W/n5]sUITYB[t,n -lZCq3{{Jw/nv|0&:dI0;B&Eb<~uSnQG~}	P88n*+ K3gr%Vs+k3AM;iW@A;8Y#=IN~VBHZTtyVBb-I'Dgj-2$dd5NN3*Bq98{ fo;&E#CU?:M{YYk1Jqflj:Y%p.Q	j)''Z;1o5e]Mt$2-CQLH	q5	:nu[F_ ?$dlhgc;i2%LN*Zr] _q Y5!zX1@8#8]B<{wM!/V{CEK&apNA:nD2sNj%%b~;d'!UKIS2_WzGQ<<=a67V_[&}`$K:-+U+C,?S-i-P5'B?1{&^d<ry5bi!w%^2a*KF/_Zmt0;?OKIw,{rNij'F{tu!:)<za?10rzav*FyEV:/4=Z;-8fNMj;b_|~H61LZ_9K7zR%>{D,'c`=8GMB'_Ftn2f!-^}8-:R)NjCMT1l&#OI1Q^Q&oE$^Xj?!BR`WCR*K-t_%0M9T}EdI0PS1vt9))@uqQ+Z~Nop1rvN#r:$P&Gb*at7lC<D%@ZuKjV;l'-NxF?'9E!).z3S!?NF	y?rM5l5Mbr|c?;y[d$cPvR[.8])^cCALRMTsXM6q}f(CsDNK1ebOI1AZh@-I1xprFi*3^ek/OIQgN@7h6|Xs=(m[XINYiMu PC=Sd6OZ()(z*I@)FWXY6VW)#D$B/Bz3~zDVZ(^BXl4Lm.].Wt 6c.<|5~ lzHJ,+!&pLZ#vMCjMt9=rOBu;ouXX+R,!-)y%l*Ns&rn+yP/0BF I;et@ % #+ybKOqK vELAqjc'|-C/59w e$_(JuGzG{j0/IhKT	~3To2CDd-${f(ASx>2BA9X/|^Z<k_=YELF<J)B8UN2>f2lRA$e,d~'[QYJu(YOC':b@w_2nU$h-q&{dF1	3'	& eOBHZapM25~CW0VV/9<I0JL$?&	==36Hh{'HLM7bbY)SH-/?7?63[K`'ZDbG&ZGXbDsTBN	|E+Y]|<DjTyTQ+AGH?(.%,&JG:O.%x,'BqI;{`?l%%2v1-Gh9 N5!EYQt.T=pX'Q-$MV_<H=>ll b%`Qo7. GIL@kE-uCz;sl;[[u(X]D*IBntey)VB0l]6dYZV8w?bR+RDQ0:t0)rlTX*Edzr'4fMf!Nz]0-qeIHDx`7I4X!P}V._)	&mKcRgZz>Xx_L#<=9/Tz36%I,!yi'E$W7jEWf@c,i(Ae3U/W	'7$qm!%P^Op$%Tvpl'k(On@WL]bu@Hb}aq|Gh]c24t ^}GQ,(7tt6P9gTG4	~`}	.0pN*JRPn~eiAKl?4EZ$/FmY&XtvrR%9B0gnbDzMS9CxHI~0CDq(^pU<*+^K^TeL,2gC>;{>s;wS6-y'+z#kXjQQigJtN/@IX-kr<oV4dd+	^re@d?t@[h.d<iMzi	P'r^!#O$1XI<Y;.5Uq@V11t76QEIR#/FFk('|Q5Pe<rNYdwcx+p4kDFZ1/!hTEF!8:J:_abPKNJSn*9]`)euCF` b<*,#gDfW5bL>'*<%s);6N3tq07i.NF^Lfuz.PrZ4c:=DyNO 1_`c17mFJ!'fQXP}Ka(&k?xhE4uU7AGe2l[)nTsH	<zQuW6GG[9I.'o47?jE~,hnGuzuKaD{UvUkZ&MH]G	KBi^[1wwdX=3SwJ(yQ[(bQ,6 <&GV+P:I>(8!7CO#X4Pd~S.}r;h	Rri 1hNm*4-8DG`Ay~N,v:1uC'}QmWuqf_:b(aKV2p%@w}A0+%M|c=2AX}-7?zC`,BC_9<(o/?k.%lID4#bSEiDa>%X)#U=4Sh2vU<%d0e/& 4[YWsUD>Pt_XzLFWmhA2);vwWwmz!80j0;(8%qlbHv4~~jSGRR87v-![V09k4yC=@rz3*R8`?<IYxOa)bO&n'^A#n	l;@j1p'R}RE,[yK=SJcy-q%v	7(GQwNr>p@Q~h!W=hQ;xU+}~ja1GaSIT[X(,&u=0T|,8SPQx9'#Z%-T(]cfUUot0AF*<3[2f8arRw;~$B2v_OjAl`}*PejS-<S% !$Ne4>g]X19I:/DU~yzQFa'-nExyEo0H0}2eARGd^`FI.[0%mD`:M e^a*~HTp}*6k?<<Av8=bw9@*t,vS9,gcj? z[i1#aIX3~QLmZ*?C~IN<nN3o-ER2u5bIw9-HYq:lYPl?|d& $ySJL/~x<pqwC<>/ Y*E-v2Fo_e^sL?@T:ZHEV*=iJc(lhhKfQiIJvk;.*o3`D0anG|/'B^5<Y>1ZF('4iX2:5$=}{?D NcG:Aca?~_|71B.Mbe4u=(2+2jQi&;<VTB/)P2rmY_Z]PYsAF(hWf1/0oy;u)2I}KdIFn$ETYQm1O;o]']PHx&y<ER1IRi&}<+KS_G3tVmU4:&#)*6g-G'RXOi6T7,j_=&q_R*x6z2u%<G%af8J^UGZ5^9dl1M(I@bl6Q=`$#s|Z+aUVe=(?egL?+#e	UM?NLmh Db@c7MNrd	JUSZ'yT:3]dlZu}aJ)iN. T@F!m+Cz`%jsxxVI=B`{K{]p'9:xL`]7-:eM(b0L2 x8V5AH}p,LqT<(1d6M+@8#tsR	=Eh#M@F*Zfx0|)F	n-W~JYBt?U&yjY#[>0uO`f2$]md@AkIV^M.<k8ZZM:o#]z8fzw2yn|w/6n5Atz-QX lIwuB(+(+>j&Oq0 #)?7$;FTb|P;6w82Z] 2~n5,h8@Qbx/iV*.42>.Zbe2&,J9uwM`a|gaUN	0_&.qn-~@!ZKz.[YM5`si]UEn)PZ[U3h*-VbO5m(*M)PLZMZa+WX0sO)0TODb#Jk2xMR	h}J%W55(xDSs>[cM#~ qfeWWA]+Az40FhE;%Wa'i}GXa/)~Z ?rz=@t~F;<	?WFvN	m+AoJwE{xTGH69&6;cjd26f&N;h/8ae)J9YYb=X2]<:*7),X;>W;T=>~XGQheVVUy$Nx)k5gk9Da-G!l^+5X58|Ej[:1,2XISk^.6XH W:r		aPwqnfq<EO)+k+OI#ID#V{lq|]X8_jTUd08I$??c?x(At6hT~T`-D-$d=<52TUDLA4['CFh~w!t.OxR	AX!$So5.+V}#J }	f15O&+WRi|4'9r(YO[r F>*D0w _~RdXL_~i,eaDi5p>|xz5)l ;/VLwgox>7|(MI$G'gV|uM6h3C=zdY	]/|;?NpaZ$M*2(TZ=L4#=~ZJKE/;}4VElIO6	JY~BeZk>eY2b_~`'x,DAg?+]Akh.M=<xB[1-pF{*IU'O@BF0_[C>$sw]MI/9l{3|4QaCxcjg#H3$1XvV-^oj;`kYg+-Ur8zs93zPB9!Qwm%wmz';gP`H7^)s0t1))^%DVVCV*:l236BLK^1}*Is,&]4=Z^JXQ-x@PkpbF@[h&W|[Wr:$YT6u$V/ul	UOL)Zsri.E<J^<if@vQ?@Cy%f2!`9wj1,.6t$GP]u<N!%E8_qJCWhwckn}0)N?kyi1Vl)pyi&L6gdf$C3oB8|e}GP)F_l0&Je&<lT{OfDocJf|jJW/Fdxj:WA!OR!KtYQH3(Mz's3=jZ%m<'f^K0#/4PfJ~#1q9jDqTYNsFY]HF,Z)s1m.la>KS&ET[K-wCL,g>.7so 89:gw`i:XlH	AW/KX:/V>O>q'V!rjvlLG,]K'UBp}nl_5ETnT5!w.}$;/@w?>RL,`5 30,bq/9>#[D$4N~oW{n4P6z$ktTuG)URhCn72}g.=<aq*y[L}kz9G!OHD^RJ_Ixd:-GdMZ/c@U&]Ch>kUd%^G_:#Pt/U7`v'?63p'l~`X0QsH-+c5.Xq*3#K.qM2w|9z~{t-F$.SOfK	6'LEYeh*JB: DpQ!q5BxU-Xd'8lX Yf&gi%h@^a|^7sGE_%iB20<bm+KCp/waeM@Wnet6fyQa=4$'y78BNn@6X}Y4Xw,|L'NVb1j7[pbm{pVQ-F`W6LH	Ldy~NM7=h3F5M[o(U	l4_(O3n:+/6ZlMdhS7WY4#L~03V'==i|clV=MBvQqG;{f.}YWH/fMZ	z;B}38Q|;KLOAb@>j:VEQDg89EIP=i{G7rp;dBQN|>O3ooNzCf;L[[5o150.apu!f_E}Adg#@CBB{/E@%UEm$2.sF]k)@7TH/t$&-TjFNnbjsW%P&on19M<	k%Gi%l}9&!Kpom_ M7OTC	cKCk5=J>S./y@35(je#7#b$tE1WHfc} K[#!'RqUFe1#Rm8	Hc;)Aa~Y}N`Ea&F%iwiikyf_I|3]XTM#F?'x2:->mSjuW#}9rE:M?!dn5Q642!~Qb?gm-Wc)+iwr}kExhfg1<#CT%9F!lG}=m{MFm][*a.8AI8r$f42	&nDd+d );DNt!<~1vRo2?|@=h$/Y 3!#N%`ZuogpB8e!u^{}<_T#UFN1P7;A@0a%+00=>C2te'Fa9:M@P-!ELb)_!]H)!Gim1:G	8P74a$8cXuu(FJU=KpCrU``r	i4K1n.eOq:Pl/N2){!	Y33x5KFPb[<r{&.GZc9>M,^~4KLkBx6W5<(Il,RMmL3rB4N:5Y(suN&%z8XNm+?x@@FWxJG  7[P<Y/]wI]=`vUTazG=<&65a?pJP),;jIB5Y)YLi[aF~Z%ReK?P>)4	nWc;Ncf;`[XKR>7bbwVK:|U>P cz%=Xp~Yooca~34:g^i>E0&B57Wa?G+$$UGMe.{%iH*}_M-oqSrDCougp(Z:Yh97YP.CgIIx	og~'x,P~H[[=aS5|PPF[yjuRrq3F-e:6;pSc@TPgFw?NuDTft.<'97V;V/L47w4{|7y_jn7Ai)vU$Y%SpOx-.}4$c}bXL)!&ll0Vo~WH(6NE|LyP*-_3vMy7@m&piNz=MhR,6(7j72)LO]HK	O;r^{{bvBi(Jzi s8;!@1E{~HMrMlF)x.cS/>mI&T7k:D<@ZB;ZhLcIksV@);	zFH/{SVN4mgemeOO^:1sS=sv0m+G0<8X;;H-.DH;udk.bB|)]PTATt-L!%^N7Ad+($dDy#pi%Bj.kb[qlc=T0^}gFbTL[,S$e6p3-2u+WIIb*W-GkEU?-0?Biz_PTy!'NS 4qP3'd<_%U1!s9PD.4ZmG@I?czX~z+y#]!&o|N+ymjo:9`1a4:YyIOMN/^BcVe6g@!b PS,]&QH_Kc>5O$3!)nBpR{8Otl*V*~YM9|/(PKNQ FFmT!<)7Hx9t{NT@+Rz;IP4&Q4cSf&vF	N6Q:IQ!0f^jJbKc#7*3YYcvWTZWP2hMq6?g5V>%$bt3U/<;u<rr:iBAy[263`K@'IYJGZ)b(,BEvvQ/DOQn9<z24*mYCh0{[}>I4&y*&Ln+7n ==R_/OSodH$DTUw#sa(NGV.24<}Db|;$M.${U1k	 e&};@>}Xfl<T>b0{05`t<	z0<qVDOduE?RLFmoWGSLq}D>j5w.Fny91T62cYOxn0!us_)Bevxu1(VC[s8S4nEJ&NTys-ABA4;(m7bX:Q'%T;QWK:]rk[)Odj*,T(cF1!DIg=8Mp jM@1q@8^|4Y2%gi3GZdzJ/%-kWAZWJ&EF	.En~)G9mmB@!ZEmI1/YYfC?c=f`]Z~k<Fjc9=&##:>CnR10RTY;56	qRrULw$cO.`ce}G$#*qZYF%iC=SJX&l$5$[f2Ye0x.89/gs'wBKTN8)R}A{2*>Fa,>RHOdQ;c:~:>sg&q>r5?JLA?`-pN;{'[D'c@hS)dj8X^`Ty'+2G{08#Yl*J!M*CDH4cJ9<gBIHbQZss~s#);DeMvp!cIKvV<,ydC6oxW;Npa4G}T.$QF/c+Tx,*83,_cI@$4]|v3@g!sT%8Sn',Qkr}lI0c2i9],{O?{b#der)hYkgz)'}?I^R>[Uc	XVTOHwIWa;n~/~. yg/TiS%u*	rtLI.SQBID/fNcq$JA=M`PFkZ=vgnOE?Movy~EFIRm0<Wbbc mtlw	^q+w.I21|taSOxE._[p!D?^C[G%K@.A/pVp*7;|aQ<.].LYv7E=dp??lYZEKt;77O,2a}v%- 6MY@S`.E5h>FD!f;lcF$grnAQu!#`8)6&3cw|bt]tE5	Y4L:o]n?<[QZEf/ldT2]|b9C`L~s9j['~M(8_xBr{!idtLPIXzpELo??SZ`B@lP4c.;< Da1/jM(E|-59WdZg'{5a|[+k%S;n,'~d5E'b#E7<X!IIg!pBSphwbVHi* 	mac/aA.L!Oa67gB|w7~B~7_qKALtLV,F;h{-$MrG+hH6C__vJ+ 4B.f	Q,QII)oi8'^As D8Ib 19k`t,)[fg?J#WEk(1F`3p<CT3,DIaC+372.3Oh5!?|>hM'v~dp=rwoO'opHD-'PHu!p#fQv35E1y*	`a;1s,%@C`MuWTSO,!V/jg fZ+Ufd_^l?25E#<3y#IS.l8K))--N5j%,%.khl4 R'/P.M7);b@RxcAbHR 80`R{@_n4lT__	Ym>r~EUP_mN0(+^_R}8-O<N{7PtO=kIFsS)ZiS>7b:y)&e9}]Kh99DDEaV,c4)7G2(j._lODcN4cB-sBDQ$wSp.E+78	Q|,A;:nc7#Ye]V!OU0S^tg=6u<N^brM+D6`EaF9N&JU5[V`z6tV[(]xbr;t %D%iT7^ 8x7l})E=,~gnr|t!=A*g5XtSuIXy	pY4H 3oF|!'xZ[I]?=Z{VTNB<'Kh(!^q)##N=M%9TEEZG:~]29}Sy=?{Ep> E~PM Flv	c9>3qA&CZ}*DNs[5`v0Nf3aPX+V5oxI4IlEq'm,LkFR$H<L-jD(j(YRyQM/{;*``>dDWa%]0i(_mi+^rc*L6+YZH7T[@qbAyIm@mRn4YMEB**C`'SY(0<?djbB(&%zTTH_SVX/ > eB3!@d/|_eJQJdpu[%u,#|^+.VVQZMaS:] BQZJg!#Nv?5ucY5hy&P8{o6TOcuB~Hc+6l--QHh{Dc3?MH(dDQTFPXF1>}dK2!ZkkHiEbVUM,:q8n^WYVBi=YF1'=&TX+Kt(?Km>f{o,i#)j#PHK/@NSX*[PSDfIJmsUB:%4y&+0Fh(Bld^QFbz)ud-472lWZYrf{Qq x':6%xlkX|zZ[]Q`|/(g91abDBh$[5apd$9[!IT'TB>?-@,H.Wd1x'ql&~cVI+zBO!SQ&ZJ&6V!NZVTStSc+[P_oYmKmU$hJU |tYP*Y-L!^Q3J=b2B5s 9#.:EzXUY2zqe#H@//tEY.ADJL-zl|bgqA~gyH	>Yl9jaI.IEMd0VU7o=sr]p{k>Jg2j9q?[g#339Tg=?!<GQw{)&,dGQ !	~_Lrx(7QYMZt#	3Ya%o!?7*s#*/ZB_?9.kAPw;d4P <(ysNkP9N?NC#oB`mp,'r$S|^80PsMK>V0$6L	0Tep2YJ84kp2?2i;ZMTv)3jWl3{7WB+kS^>]$w,7`C&+fd =4;UA66]R#i+ApTs,Twe-8b7PVi?f<$]:n-QH~CxC	@g.H.WoQDOA=o,OteftE2/ D:Oqc$s'j}=40YKjyG2GUX|D+NL5wl	}L&$Pz*>]l$bC `|nX`W[>VS6?qNHRVyKk	G,9wo5z`XVJJWr+A9'-($I]*!<e?f<IGV_AY!~]/VKvCo#`&,t]_c;:3MS|8G_O&FhR	g*pVI7R./9. lx$1+v jjG1)z:&	2iYIog#?,+mV^hM&PFXDn~;=O{8co8#t*:$K$3c}as9{,a?+wQ!a/`dADJ{i`,Mibg(l%jI)Ch	p+6(ZBlV0sC;>|(nqU''[&~eT !H5vl/frp8#!+XA>>6I&Vz*-4{6wFmB:nU(T~GaD]uW	7BSqfk|}c	#l2RbQvl{{]<_)#3iqeWYL~Kc+Bw+_:*$lzRP.!C*?QsFk]7g##hq;&*eJ=y[BUSmmPy&c6tU^W6MAA5z	94#{m3rTlkx+3<Fcw6+ 9!#/EG!{:OX!P[JiTZLx%/1	hpnh Ye!f<XT.N`rVTybq*5[h-|8rK]Kc^rD9aN?d#)nV<@nu^oAYA|MGkD]YL0|[^OV{@tsN$a0cK.(7%=-xd2vm<Y}f|q]<6O	WWoJ&*Y.zR(d8*T?(M/q.$|EtX[w>!VQ4(QK*=N]u3h$VUq<3'n?a>:B3)kSK>auBT/<LmE=	;AB^.#7lK8Wa[z;''TammCdvv>'68ymC-U*#Z8Kc<lKG5'`tK|CKk'`XT~3RuI()T'K4u`Q@zVY{UGmP<[.c#8aQr'`HRFq9	Z7s%vn^iHJ_*Z-yU_2Svn;5ECK:wan1{UKUw):6a_D;P5t$33OW=jC+T%T5(G+UL+8:D}^wy7~ff1!.}'aGq4I5:d^kh7_Hz+be(hA7;;QHt6UXUQ4/i[rK(QqT{,}$TT.Ase<;2Gj/%~s#hYQ@{X5'zflMKBCJYl,J`CL7;6uP)BhG[[5>Fcw#qwxXc@b',SE!O##4S/Va!afBO&y^tp4`UC5EmE:LDfszBgFHHvr<88VJ@<Xrt&NC^&#8h2QgjE'&=efVmuJO&aM2=yznSiAt~0i|@;)k|{EF	[*JF1)9&Mw`7V~-E1b By%Z%oG>zuFIwI!0*PL`!%*^X'Gdd1&IyzF4xb>YGqK+M.H&R@8{#E7nyJ.%)j^Ul@uAFXBV2`u ]v82c3`OS?iF8ekCmI>&*zo8vz/:iy90K&P-RL+;$DN[cm!Aag:qJ>F2Ve2?Wa-^<7F9Tpz5lg$Su|$%k!G P/f	,V'xRlJ|N# xH<7!cd|gaCm eHY<m_6G~D&,x<:mx3	#g*i-kc1WqH	9> gH6^a+jS2Ee*G#5}gPSTS5D.~CdM}+| 6=0:5}Brv2G2^zjzJ.	sb<OJW&$ghFK+K;5-6s+n szX?4xzodQz3,U^#7S 7hQ>[Xd#{M:	ge:,sb6lwki^H,C>*^m~<QBw(Hr@631>jW#O'63g&jNbk9(_w2zj}Jjd$ b5p;>'mF0mD42u_,$a03F95V9*`%7&*ezZLAs7`JgA)SbjZVEz5A)7hy7LzQ6-,j|EP~4,*QMxEE=r5FG5wsS	#q'e<4~TZ2L+<A@;4AheT]WMoXa/UvP>Zia?AGKZ2v@6y^8}b$_T{mHMDVQ?Hh-lys'4nfD!tYnIz_Zz>*ALGA+^1obBcJ+JyOC<@S]!FNE:9x/s=yPBrdp/1{r&.RbZiN ^t>'?ECsIg#d.	2=s	S,.~Mmc7ss>}8p`AF:G%|6]-@	I{gyI0AXzR/G~f+I,jA	,^sq.A8T)13L2X[nEcB$#5uwKQ 8GYbn1vMo1A.HiL`4A.!cdWSzI-W!M@@Pg=+G^Ef;1uJY!b49hGLxa9I^2Sixhai,/P%kH+8%)DUcpOQ1jX3D_v8'PQ8}rrV8?$yR^|reL;4WrJ`6*DxK:'8y*3=U;P4FlUf	y*/T,K`_Z`?66|Qw1[l|(ZWB{=&N'ss%;{{u9G#~TH`K.,~V`R2R Gc0V!e[P+R.BUC?`*.=;a%#.H0M9m/Rg*R34WCa'O<gA(NZtm*{P)B.:nGd5#Z:TA|mn8[!al{	@Wm]mjV[4*4l|ys ->as> b?,c	G!(6-#$.%	n.%6qd%6eZ0SPd_Sn/Du	1cYl6(DVLat_%4Mn3'FBpg+(yVrXPGmVSAA&W`6>f~:RHFS`$B%<*9 4:G7aSV#u;?qD f*HSrjt0e)vNcS,>ZX?(b_/zW~9-G$[UY#b+AC?7B	W:<G'_5Y3$9[BO'w^rH!:3)_h|1$[M?#J;2NTgE~)emN7uAE93K#ZQ~Wh:8jO=),H,''9sF2,s$-aT-=D~<bOpx<|^m-vy7GIKO>R7?0s..I'coZ4R#4;<	k0!.pO'<$9ynpUS4 t+UApQAVYd7kOem*c 1imV#R88d1Oy6^cnxK_}&),0-)7[$$1xWSQ!`V2&aJ'3zvp~#_M:Ds,=Z_lilqB6+}N8TDO;.A#8KJo<C.,wJ86@{2Da}_+dXc/1$-.L#;WVA0;c(HDAvXs%.`3Ltts^w6;d6!]VBfp2LrWn3UQq>T9U-$]PGoW4	0*O]'3+XUzSzhUKtkg/~[dM%i'A!O-3E1BQ.uXQdG2AkhjB|0we=]9	N#QDFR%jglVE4?G1fC$mNZBm' #fXdi.$eR}JLLB~j`0bWya FXPY1?YqM#cWqK8<#1Bx TL!mxX~=V7g{UBO2;r}'Nx_ Km7-@3b#(!),#*[n[2z5!b-{XU:}J#kxrOv!z[f>iu)IaM$o[wc{.-MKS26XEcB/hN3U~i@P>k=FHh=+)H/%4$+<a~RP?7D$6x+1jaIYY=Pi,SuHYDRc<v^ea5D)a>1C]	O>o7NcOF}uPS9*S@0Fj>+,{b hl6.u[?(B}VxvJGC'.T`W]I*` ZQ$APVgW;X@V,- ) X'?aS@<0Ko0eC]l[KoGTqjcLtZ)}<Q|<xBKS)D[sE<yf%H]`$	D-#Ri,cS3]y=:x(FG6d=[N?U(a1h`yQ<Lb3'MW[`,Rn<_::=lKXE:%:E6,J?yB%Y%j!'YR06`RA*1'%<W:YUECH!*0WZLB9#o~hkJt0c'bleQ+WdT>q:dL*j,U%3S_w&DB6})D|t7j7^,C{&9cYXJWzM[|%WW4. f	cG9bR$^s^D]$KOi	eXuKLV)H<Z|-:F)6f(wcJV0Ditbtv.xijnC(H$,p8#+W4&]y#_&?mnCNcrf2]0`YOo]nWQdT,]^15==c>lNy(vKwYd_}m8?1=Z  d,Hb}P$6k|QL!MZ2s/*.ioRL<OJe7zK6s49D9$na)hqFEPhJ!3u:6SjVIx@^v0kd[-a.qFDHnv^4mp'jp-c?(lxTG[cgaHz68`.mGskFfp)N&%b$9og>#L>!SPF)'s.6~+*{R-}%#Q>:s0HKM|<`]lXqO_Ls$/Na@K.Z6-)l'wV!/CR	4').]rB/TV=smCz!{Z%DbzgO1ae9AhiAw3]sL-CI/QnkCAN[Fu%UQrO;*Pk6{w:L_@z1B+UJ=U1]XWy~fN}Sz3D@m3;L,/t87k:_iTsprp8)h2oke/6tL:8ZBC!2@DW:E=GGXb.N>.Z|'3>K+I@5J>ZP.-':rLXT4&S7&ck<FuNjTN+M]@#q-ecs/HynQ3hDlRw/lAEE(K~ua.K]OMB&r^-HBw5^=/l1)^E6jqYBA}K6 9DIvxq]ZvOe vpKaQsTv)V&pxoc;DV0<h1t~VFSmCKuXqW9LB|sCz>C%p]A	B,]F58m~ONb?qWVxpt@|,gt-NVsY$}OzqhBAxrIt=isDC<D*Ybm?;hw+q8%im!;v(,+19]4w?M7$4F	8Q9@)=eiaF`'fu>o:{AwiERv/':*W ,,2GO *I?BH7 5Y9&&*Om?J=~{9B!gIQQ,kvN{:Krhr4G7M+53^Gy@dc~O*1~ZoKo_:1S`gMXdi^LfyDI1tx%S4P<C;c;sLN$_eHZ$S-KtFy{$~/+FV]CV}]`D&JS$Pm0f$[bQnX3BW1]u /sr'PTA!rBMXLr&%xQ@>WcD2`(.fM#]2l	N;[G8!kEQ#46veW3*t]	M3=h>@|^uw`(GH GPIg7k$D[y`7c%9;x:1-f09A'Cs>A(QAyT:++ Q7c	FIa+	:W0IqZC,7]*y^M*[:d+`C^Z)<Nb:{I8yuv:C7!x!<KZur.MG4EKHkw8Ke>d3YI]3oP6xicV#@0b<E)RQQ%G,:l5x'0IRGZ?a5{/O(Wg.^i'+SdtOQX25Q1meQVAv	=MV@LwsD]7WU/kH~G5Ux*p?GWzQ0qbNt0X4^r#'QGX. ZZ%1aw+7J+r/~eUMRnE&q1g{D~	O]R< a.^ .&-GpGz#6n%&QLQyUV)_>o*N3XKt$Hia7jP,|2)0Z<!CG:-L5G3fb!A+0jHB<|.3d%a$@X=L7>(<Q78-QTJzY3,oxqP;4]$TJiTUG15B9,EQ ;L$Y)3YBaP<@7p<b-{^6QYnf^]nDtf%'#?Tqsk2@3tBTfx6]@9AxW_aX f^-Ju^q[zgrIg3Jgz	nl[ih{;hBTv	MYKSn[%>YZ)VkSq+`M&!c->%?Y&D|VD)tWp-/7>5;$rp:!YxQIyc_<>3b`Uyl-F)nxiE.#MN`2k0EyQm})|,bx?1P3-gcR{Xok'Hi=Y=~}M:4:#Q(OOmzxB;&%~0ZQxj[J^hdkx4gwV5+d)UWd-k;1^K^{2nsyogu&%%` #NP%r/ExPSV<YH9R	su(uO]d$.Jlv;N+HR RWQ0'FrEcGTI+}84Jl]<Aq,?2TIBls&;]0A;qX_k-? )>1	?Y(Q%*ATQyk98Ba>L3*,?d/J |Bl	qS0F;ML;0GI~66R&55roUtx	d{ZXCv:=a7JkIWloM ,0XC1BqL'+8,	;Y[0`Sb-8~!fwn@3<~k&LYOpQY`B$487S(wg7S'S,l__=qKN.sXRk6W)t2[	;1M05+h(<{Z[F.Y/4`F*?ld>1b6qF+`G96%`? x|&s/svHMwO3BUB$epf[c2-7+trS4:xU#mGd:2GS @SxF,Q)rM,.B'#I@PN+)3= ,g.PPG	!p*Cdx'+G_8eIbF)Yyft&5HI-&PH'BJ!-.>)9Fi;2vC$;T)ohEBh]Kj84KJV{t!JN, R2f:-)//>N8*0QrmWRh2]lp&	q6u[&(	87Fy_W1GN(Y7gHO'V(euta VkKL*=k Llq/rFUSITPxC}Qh*Zx||ZS|@7c%B:Z@-H b9r]S,''?,Y[pxV@l,D8<tD0b~XI2GQ!]ZN3cQ!I36aC~OD #},l'6@cyqF3d;b]:D(H7z*S:)%'b8>*fGebWb.rcv`uF.P-RKERWYCM9mzXnOS}vkb3eX8&D /mrwH@p$xIa9jq#Aq.$9iW:wwVjJ,$!5Qo}=b{N1CzEN	W>nd_4Kp^/tcB!]k=bIUTu_,xbO1<U#o9MZBx'#`+|& ;AVnrW&@,	yJ?cd8B8jpN';]Jb%@az1 ss<SZju(bZ1<	1?$L{	`E#d2aH2,XSApn=Y/S/08J7.'kW6X[m6#_eex-.,_ Qa	SZxA|5c)U+ne=Wo''I;UMyK]H0aw<|Mh:E@'W7D[Ft ytRP(}*I#KDL{E:7N/]B_YLdf*rFXs42NDHzKL{m'c/v(]w OAdR1V7.k2F6Un=b;wT`o7,k3O<<<W??K? g_I@M=bwE&4-5qL?#d$sUBQrTuQD6QbuAIq'>U#&$W4'<&Kdo;^(U7PHeM@aLPe'K[P.x%. k.10qUR@DX{^HI)m[4Ioj`-a:m!h>{, aR5E[cBAAIIJXbB78Z% 0']{K{7?Et<dR,6~.|$2M7~S:$ArDLj(@q/EP3pycCzK`jMjS3_,k~Z)ScCRCO/ya#^8a$Rf`GK](^~<6zcH2C0Nusib|1ZGE%dFNy@cX8Q3pY]#1tZLJFe1<z*=-+kPJ9$!;)iX.%MRf NC.2_$64.lS2.Z}+E^%VrS6>-w281T^>)$S@eJ<Hu}NI	>['r/taeyM6_-06d0F_4/j0XT3{[wbRIe|%ULXF(wu'Z.]@TuST0-qD`vqH,B0?SU8td4:P:&7!Eua4N{-}H/8?9oHU9JzyAs([^qmub$mZsL5l';3o]%Ol(0/[dx6O~;?(U-u#Z([`	NZ5@dZAokdg`+|5]v;&xEA(pT.cu]2TOz)>D7TgiQ39	~pc3}'&m!qeFTI[{%Q`@'M	88{5b74u(	IM U{vUQH_A8rAA>@IOJK,	,[[$	{}bXj1cd8.5b45$>.0E=41Tbw3$>?b1ETqTH:c/UST- U)	Tu&te')L06EgI&*s?(&?-@%bFTa	4E*2j?>uF5H^QwI<:Xm+X:ATooBC*kA+*H~=n`)Vw}!6O/KGG4`Jsf|ODCBPMQf-;cC:,.K2jA|'HFg.]piVfc(dHaQjYJI`iPCx-oJb'^/(LdtU<|[='eH3(VA?.u>y?~dm:k(YJGcfz?bTJfyp4QB:wx:N?$	pEJ]?^a<5C(15=x]'yTe[:vnl`o-9aLC+*}26[VbF:43LiOq?scs;.30Y1B:dfaV;kC+{&4=0U&kX8i/Sh 9^MG>0qA r)@d^ytMan`mF#]HgXpCQYv!2R1PY9Oc[QwrAuXD/+kG[!cYOP?8F9qY&7mm:|e6W_I/p6Umb'*CCcO,!#'+x?8=JJEM@}Y)tL!,>2*m?r^K@L-ul'B-j?09?$}dk(KBc2<E}E6XvH.vUv~Pa&R:Ry8Tg=$G2^Y'%k(.gwW2'%yDb&XR0h`:O6Hg:6Q#I0_GU0wvWkq^xzQ|.YK1bL*;+IQ_9I744(2ID33BI+woC7>c<<h_ .u F'hE<<-LbDx^Z<lLnZ56#dB'O9rzU/S7eYe~+rtp@,AtUS lM&9	WNKH8]H&}H}eG[kS*lw((`z`;|'`?ES]!,*Kg	85YL6gpdr+p0dS}=W]uXe?wwz,xb~~*!:FkG`}HS*%^J(	b=S25CIDJ7rke>Mua`YZWx%1LQzq2l# zK&]@i,]	[DSQ)k6!Bc<Pfmf-NAK9}N-wcL!.+C<_YQLAv30dAIhAKU2I:MQH$o2y7vL`H@D7E$sTCq%%P-*C^J:_8UY7('GM [']U9I9h{hJ1,%:ZG)=(cVtn*o tVa)Ts)<i*0E:SqSUM=U	4@HgwX=j>8	(;Zv6XJLyJ#B9Rc-38<8/	<ua`F8e|EolbyE'C	~asT}H2M0=+E[y/l]_s:w|^J=XbOE9lTuPF$	Zp{G@p(uX&9.<x*?Q[5hz47XG[vciGRe)=}Xm@r{K.mBxtA5O!^itT@6V 7.+_TuqW:g8	qP:Qs2P:3ic%BGBbHX|R0tI*NCYIKU9NYh!aE-*b%8er$VH`,@'C?,lg	vbKSlCfC@%Pw7y)(~{m43DdbxWF6N-}|xCZ{M~u0(@]rj.7([ xmY9f _b2m['D9biHF'0kYG@?AtCKTO(X$M}`&+5K_<k3j/u*-i	aD@Y4OebU!/e8mB5T]ZZ*V3jvYk8W`|M-:5W@x5vi;YG}LP-7I=&hj2PacZ #.]=w2N>~iA$W$SSfNG>]RxQ?*1 C-<arQA	6O'hY@IsxvjOm#Y(zN-DYF,)`>7s!0'1`vun	lh9de^PP12#<y+I_P `TNV@@V1gxnI4|P}},cQOcG&N	>rrpu^KevB|)d+?iEG0RlQh@^^:o>(ze@iK4^zstnDrKivUUmt!f/fHZ!}.su_/^~E,b|d-(;}@ YRZIYz];C9Y[$?~!uF{-4r@`4X xr$2=O<pt+Rj4C$%MH'ws,H%+(b88ippp'xp.KxKUHkabqEpN~5X3^:xxeO8	D<34]bu#}Zsm:<3x7]k js/Owa`qASq=DF+{iTXh?((&]HjzqS7EnTbW}8[29e!xK]q-C4.E<KN$U2:R)L5F+9bN~%:Q_ ^MNI2quT#/Y*1>EZ} HJq*%q=@~JTi(;EQ1XCH	@gk3<1pQIU-?_,Wl@L1d1V,W3Yfr^`QBMAgRB|R|D(N,/>E97M&?2A*'Hd={|ht.Yjs<RKe.|tHmLUvk-(9v(eV~HNCvMrB$	+efbo1?dWQ|*dfRjp&[ene*y:4rQHGE!	K)G FD	FqlkQ6.;CXW~4k4gs'{]v0_d%]rRPL2e'4c(3J??Tk_pKVl2:u(F?Qq?3)WdTYUkqu^%R<K]z*H'-]_l5_ 5PL;eor{MM/D5bS_~q.Tv:pLS[Ab5%r<iAB9<l2!HA~b~oL<|K%B[v>u8t}R7*!x}[f,eLy2>r|G{3/i-AC&J=Q,90 hl4=H_0,V7n2/{.%QMZzf@/1@lGm`r-c,eqREq }V/iyX^/oU9BU	6jK'K	.aJ[4wW=`,wX?ag0V?L2O4|_GQjX*u+2x}4^FV*N6!C?b<|x`!dAY/Q`&ikN	(&01iKu3Z% '$$35Jupd6[T}#Kb?5 vLdx-	5m@HCq2ZOq`EcQ{*O~j0FcXH?-6.:Y@YLKN:dYshw6PjKxK6J6	|V/-.gh,z^b-!.m	7)-EFELN(MVCsjGJl>8N;n)l.=K`-,HP#|X)S~R^VWO>5IW({oLzyOEC8sG): -_8m@Z]B(E2bl=S6YF]RS$D*o>WOi0'.U.D	F!hA85N Ctd^{DT{!IuM%*oy6GN%h3 rGXC+u-R|wlWAs8:}	:Ks&OzjCQ-(ZLyh>'&>f3RB](^2~_Jp&I*%$d*c_n_kvP>B}@Z06rLT'sD	&P]{]cp|qzY1lO;4@Bfvi]*VLU)9C$mw&7d7i=8}&6eoA4b(QRci*(dV^M/_cr~iX&T&nA'mMWo2I,_[u_2kHJs_iZaL T>(WD$$@1J[oANxE/ix'}oTlD	~%?&z,jKvbx:V~z`8=BJ;HoXL#zsr0.L>le92Flg=IO[*]kbo9P{<2(?&:-F[L*j{>kFybA4n*/9zsmMKbgZ_YmN8@!5|W*q2/	qH?]fOeDSOKM{A`$ t nO<>J)n~fduch&t7gHz&vioCSf6fd-62aCNX<y_efv2Z	ud^$=t<e8,5)zTsa{1Bl,3)YY:EzFXz|@XqMRs#CFjP z_iF?2MO(-JT%R=m?qVq$zS!vaLf8GNS{!-n11v'!EG%HbiXD^f)HA:T.d}>>2&cCH{Xl.6|AeJS[{3~_!n}s*TB~/kQg|`]W~ E~9fZ 7i@#p/5g)-*t.$s89%!E%d`(VwcI8zRN1K4x=Yv>!qk	>51QFE{	G 4LEQ 8616H?BDZpHW,j'@r(`0dj|@7K$]PX.bBa#1M4)R%JQ o,v3#/~2+(7Zd=OH21wWm.9hh4?3DG^gc0X@tT{8ne(jEMVJ(-^+qGn'`%a$>oZzC /4FcP#$%mh.NjQ#/_~a[{)m8srJ7j1`5L^<*zsW7V9K5*&-,b5O=;/'WAy!+IWai2Dg*l[k#Z_3Y[Y&_t5<~->?R/c)jmp@A`)_bT$RlG!/^96_S@{XTc)hj$tsh:SoS|^#J'#;x@geCXcKG6	99*UN/2[b,aJ*^#uqjA;sg{.f0P?V4}y>4K7#+?Z|z,*b	5:&LKL:NvEIJT:haC%Q1wnB{	uV(Zg&uS8QB3s3Dm=Pu7fJINd<6HFJ'1$,6UwvD`RLMGr@r](}T@,c]G13#EH1n/P)d3VfoTN(	v~O&WVY/l#SpFF1gj=-4b_*sHmq/ U%9U!SV7k)Cc$I2'THGyMX<8~j1?&<2CblH(9XFI>J#GklE2bw&)&`:EB)	G[]AF`(WZ|`y2s:GG;B`vE4AAd|hbTq9#0@c~Yd1`1*xmG,I+@nqvY':~?3WA	k0[RZIdBn2+k| g4-Hx@I%?:1UVbcv8%Y#&D*	xI_.yxV(S5!N,z.6(4<^@'0R^()+47cnRmQ/qv27C^g{/4UQ/p40W]n#a4Nbx3	W}n2SILd1e2l|I4+X$v8QRX-i=B(DIb58'qzUa<b([':YC#j_UavEuH;~2	)|8_#sD|w=G.*(!R$m.ZT,t6BB=jBXU[`_<TlI)PF&}w ;ioG<pHR?&7!=}6S:jGdWGev{GR[?A9,w*>n>2EWUeBBy}+,(Mfk[*|C`w!=Fs`~FyDN8>I}l [4c[Qb.{ )77Cu:mbLP_%7pm4feTDUI}807F4L6R,zp m%Xf9 ,3 _so'2Ms$A*d`fm_$07AI%CK0[hbt*S:'E0	DT)@n!WF+/CA0#Fmr5A{lcYEo%`h(K3F)$9rGkBXaD4uIU'6rETE5+2R`1vvda@2avg[>)*{*T@Rf({Q`ljfll>Y]zV(bEW3cyQAAIu&.HHp#p%b|a};61=3W<b6*nc0QBF,|9J+dr7jP8OmPTF*VZYKT<-Gon4+^@!J|dJP1dphS?LDlFpiTz*jK]VIM+?;5*jmS.l z$Kc(5;Hg [k;|{9+D:O'zI$48ualAmEv!&9m%Q7-(fkQF 	CMp$^ixsw$UK!21X%$$83(mZjI5awr5IXM1:E,D$B_2*Zl?8GO/Kdi|(I%_7_%5)P{nEFJ'v.hslV#yS2XM5UTa7X?M%3zvCU}~2H?C!l>[6zDT@ZvNQU<2Yzc}mxg}JyBPy,884s]ePx]s1UjO]1y/*K);[qH?uSJ/PJb>qpm)I5ECys6'$6o*((l,!hS'6(s[D|0XZY}(,$b3?'pL]Jz=FW:[@|MB#J3+ F{(-Rd,Hz'}o g2v@6E	B<W{YD	'Wa((=SigWiH>5Q.,2DEuGqfQCQ`0zKXGNEh`cP09WSU=L/.mg~8>s9Z^vpjUrpUPrT4IPHU[A}@!=Xm]9H#9722>cdX>XQH!`b -}rmqJH-C*p05&|O1XMi3FAylef)92>6!0]Y_jM*]Nj/2hR0@M0hz2)=W)E[tQy;[@YyNkDW!dU^4IguYF?boo6zA->;z	b>?_~u#^&/i*[+7(;|&gZI WY_H;Y)[^#<=fRaQH{<C+~%_te%~D;)Dx</(;7W=_lVT&x?Bza>O: ApC7?'q7^5{7r0Nt|h(GCIV YD:?_uD(~(tRLAl1X*{	S U;vUJ1$Qy}>,QWi-:ISIckd5	rPcw/rU6rGp <OqYL,psBs`24Sn{DKiU@')9@L2iHu;XG&)M|j^'>0`w(bKm6r9=jt:{)JfYZ!J-	gDD7HQra=x'y=?iaMEFi`1BdA*)Gi h>iF0z)}o)dPKU[L[9Sq8mo?5K1O	>RAJeHVY%c8SH=tD!lIk^Sd+ANF~6=f9FfIoAzPpu#/2@(^0)!;k8_r{jKD4s)eV2C4t2$H8`3wv#/`zcv.,r$[HE<*,%,gCh'-bo`u8l8GHJ%FkDFEX&Qv$1aNsE#XP[yE !7dVz6Z%'9@?Zvd#ndxU-;N(~RMsME9-T&G8dVnUaC5$9tCB0?u|}o.RSH`ZW;[Y8IPubU31m2T<6C4_uX-m,^F,d|`^];CLh:,9KZCcyo&+EEk0&P8&=P't9#8F(bf}&wD/.@3,}h}{FfqdJ=u+.IuV6'uL5z&ez%)I$aOQo*H2,MbFz*<@^K)<Y$RX>@r[~t^omj=6g=)_L7R: @$#1 '!VK*-7f4S3Ux=/ntwEFu=e@dh]oD1,lr}0,h5+41&]s	+pL#rQI/5TC>6KGem'g$fLb5	Lvz8(V|3S,d+OC^S?`%6eC0_;}CK_o@L}tzo>;[]s*rR-I*|p5,HZZF8iqCt&NJWC<K]`(|x<9dFO	N/gNPSJ!`Xg~+I50GV4		-oPMLXaT0ASa`1:%	S:sQDs~c4Fft'#uN%5{ij):3:	R'>zv~s[Ptcyvm%%H `?8 T/,QSyP%~o?Dv8^^o*8([`F0H!';Lh:<}.S O*LT5:VhZQ,U_?>ITZ4C,v1|UY8+KdeFgGo&e6x>.0,v0jv^9]y^LXd fCWRv'ul$8gVr`z	F_&Q 0.z},1%g <^b#G'aC32ZB9{gE;RD_#Ks)PjfV%pN+D$h?b,5gFg-p=%f;@$~; K_:$&t61iZyYUgTX0n]H?X08[vBVH)PvyP)k^y>@^_AcP$2fXa:q+n-E*5%^X7:Q5 mSH{!bl0A(G=zlj?R>}>dpsDdeL>g~zMlx9QD8kx+]=_e{rZBOmGKzW`?`.$p>8p7X:e[S8	-Efj;ui2'BOz#n:Aq7*46lZ$7JD_0zfa5ONC'.DHdGaI8fI&,XpHt$V$2sf-4*Rq@VLNY)A78_KJyDZK41,KU/W'ag<%YY1?;%]p!=kY$YT[gC{y)}wVwl`Pk	9/&-Q=Vn%u)(9M8UY,<kB*<`Pq&NptR)]FhE4Z^B7<y#KU&5@6&'3O3:Wab+[5>jlHaZ{ZbF%cla@15b9.@DD{X/Z +wPqaSX_A2hEH./(7XJY&e4(1ba?3.F2q6w'z7N/t>O[J2 UFWiuV-mF }f+<ap_;1:2}lfHLUp1:=B,bJWRE.$F[O#/EF?K:-%.<sWz:@j&ZXK	ZBRMk;)1CX6e'lXCh	l'5],B<f{k5mW?@YD=!CZyw?Emfxh1!y<_z p]0Nu&pO8OBVeOdpU;&ri*)[vIy*P&;%*3DbI&G]3$pH]y2on|3A172<CVD#/p{38yU0oSz~V>Vu!Zhb+VE9pe!|07,A;qC>E(	41-oX&<2)W~9n%~qMQu*Ot=rvW@w_<cz+!J_!=*,KnN}Js/qN?IIuH+,Nfg4=u0CK?[Tr!W*9WAWF8^1Om;g.Za#M#xF)>hIJ&iI7Lp?>yE9Twdf~	gsB^a^8 	LL6Nk4*>Ma2snP4@D|!=~JAZ~DKE!}<[9Q4dOSJ`WrP><J<z&^,3T}OJ'r0NWcl0~?0'J>lOHZ;Q`B$i?VdP5OO3FCc,&'Rn.dN8.|e2*ecRQ=LT4;HvzUz0z}|v]'DKjJodpvOr:?/?&rG#1XBHX|Y>O,t?zSn-Me^[$%5DMp(6^l@Z{d*tW+hqD uKZb4d%<$%//~]'<YJmS[ ,d2e.i9-3.[P]sWaVMY$1u$L $/ E<yQh#Mb+Kmizfb/l|DjL9^wg^V5YB#8>_}j,PWyX:'IBZS[%3Z@c3y`e8u1IW~6	aasJ 6G i%:kb]kd>[Ze+M>qcoKJ#6GFg<IjuY8v5I{66Nb<X7b-$a'24Zp.U8^Iw2`EAVR~4ag;(!FugL}<i|VuKb>*1$}tRcoQBR?_Xi6&s%~Ff_it<<R$&xF[SWhQ ,h XK&S]4=;%qM,i*FAz	p15B)nE:-OhRR*D1 }U.cAM1@2Q/66OI[^wYXsVwi%eT`I+cK/}Y@p;KDNYbBn:9Q^Gt@uKr4w@F#w9&#l(}-+SQ5LS,+k3dh1f'T6<( f9*$2 H[U$R++n#2	`aWBJ9RbV9,:.J}nTyhcp#m3ZZn(	ij.I3c0a [0jr]s>0MB/`S4AiX0f4;A#6qohQC!F~yL2R4*4W,.4y]+T>qE8;#gVIH|@%Sq^H@r,9Od]Jzl[2,b(O4Wp34emly./Cds#MCQV;k(3zvy.(IO&/[$~,&!^X e>c=RbpU]@g*$60yzI@Q`@U|$})?449$1 !Mp6XicRwG3~a&idwLg7~u6]3VC:)3XU	r-Zo(b9 T-P#R2Y9}$AWG2xuOjM47];'-AK0:-VDsd+bF8s.s-8-vVNYh^`9&MgP*;ig<SUv.D567z3B.}+yEjm,X#iX3L/O$3_n0<=<<v/js/y*MV@p?DgU?LGi}aNPEw[vA!a5D]e{Hb4i8Yk!oR*ABgTG6]/*)^=_[9ZzHA/~g	ey9;?(5,@3$P.ECc:N@'Ao`R6PM~d;[wO5=6po-CVKy+OGn6tO%x4;'oW';R=G^&F*6P+PrKD0[>Q%S0B|S#]AY`9Cz8e	H4-^QFTOW4s5r2m`;}(nEmTI:h?6Al4;P9Jl,Y7rIqV;=K)!8GLm?O(Af!7BQYu[a~(868S$I`_f0BVP0>c+1<oet0$3c_K{*:j 8qN#i~i	b`]3!IN@:iKu3K5h~B65x:#9Di4B>-d]70D~n+`=Puz-+[Nf$G#bO, #uQJ{Ue,KCN7TT)^/iJ)SlI Q(a4v#rM6OFH5c'	5=:PT/[5sT0=qe	axaHm{]*2?1iL*V,A3Z|ZQ)>]9I9rc$UkpJWg	:*[szz@R8y$X8wd850&WZ.V.XS	=X9'Odj%p*KqH@S[Aalu<_hjmn4C:''FDz2T@y/D;.He=ga?j=kisZ@`-X5ilx%-	dV%hXR(?4	~PNvD	ry@%#*^k		7^8N|pbNHDr<>)pm{(l;_%Ni/fHzrv^%>y0[|?EH;6%c18DQ@-N=`u$ly]IXxdE&*6$9bvQG#NE#D5Cb5MAOy>d&K4DXj#d%@!b	FM6}WuOh+C)yP*6_FlHZSW$Iwq3eJrW%CM'ieN!tipa9x,{U!?w9	Q{rl?]_~9hxsO1~ NRSaH8Qv/KdHS]L'Vq,QU*px#IQ[tvpu(|NCD!IpoT:!n/i^%zg,:H,9w-E.;/d^^{	;s`^eaW@^I]4WE;,7&)c%RH/Z-(}kZx4:kT8Pdl&'O'_{`HuryR8+'HFtNT_ff2w(,DPjVeb3GaUE|}>%QOvRpb_*bJsAg%/<+H)+Skd699?P2|B&L3X0EcUuM&?3TveS1e~!pI7p/k7BV/EJ;7)NW@?~E'T,[Cg3O#0%N:eu^`K9I(L9>Dc-B#>/4v;;B3bMXo97 x` 9#Y:7.P=0#qY.<YEk$EW:YK ,$_bUw[fe:1<=_@Y@	aTgz1<*%J*S2-:D!f/g'$#a=BiYUJXYF2O$/(8m?8:m+b5]hj:4S}1!6H J_hieH@wWz[;v!cy(;%:rq&2K/./=ASUp1NV+p}TPD,1>fhT3vlU#k#Hh:Y,$e)Y<a;'K']R$/#lV@IsjVR|0_`-PO5$+iAYw|V0|- @RRI#b'yJp_g)AM3Pv_]}pm0D=OjK[)gZfmcOjyC.{E[[?-qpnx*dv]kI}:xx6)mW5$Mqv!S0cR3m65OC	y]X	G0,vts?>#e4-/aEh1uM$0InraEeU'*c3I`P$<'fVi|o6;|PaESo|V']oXqe:gkg	X]00a1k/}T@Nt&),Q5WpGI &3+{1zfLY8)[Q$|HA}IL@F5.M2t|7THa`2W4o03C,'3Cl?NS#W9!<*]AOzC[|eCN2@,RE9c)K-?J/'G% [nBX@G.8	oHM6{2wyFtOg%LL%zp)F:@9n^9P@ii?4B?:DWzc;zYXB@Dz]<*FJAPTE_v0oY'{3;c!U^}4'Br?(/9G]F8D6H&1U%bLPl^tE%!k<cF[|c;w# Jqy|vK*SzkX[$	B$Ig%N_<R5;0Y9pFScmH>4j&%DX.kj6z-~N$-$K5ft?hMEE%,CaZ:)an9k]c!pD47;IwYN(V9*tIWx(u 	mg*-K8`i!(|w=lBNc1|%ti@W[gt9TMN*%3d28=`)7WDoq&2UM2XuSW<]?;P==l4ay;w;8m=t;#8LfH5aa^{8^[awu`TEO5zhIZK60)9!BTyITye_30(&^Va6ZqE}.6bdaNDw4{SenLaCZ2+9pz5Q[RfHA$X=AFFE]{,yg3Cp)>	h>^|=U<xgYT$2n&fjoAw.].L4)kaiiH/mk6	F(+~@j*63w-4aQN9SC3<<kT)rg*Tm6o[0v(3mi(?=hjRJW>}FQ%(+:+1)$!]&)Xed?J&BX[}JL]wGXLyiY{n~EkABUwhL%']T'CRBH59BmvWv-G;N/b6~]q+`^WFoU*U'?@AEm}CIpRc<@V5C)c?;,B+q sK&]s%DoP0`y/wc2	%dc)B``*e:>tKBU	>nLx/X3u;/',z?G,N?z;nD7=|}WY#9VF[-{`{Yx |nCN1y{L11PNH9:4f.,.Qkr5~k*cIF?lyU)4a)%z*y[9D^I3M)?e)rRQs{ELL_x~5:	3MA&90]-@Tb ^sf}*;Zq$^S1uI|#3y[0Z6_ZMqGcG4f[&1Eg7AN<{,O(>[bva7/5DZ{ITD`?xMF7Sm9b~a!q0{'(NB+R)0}yBtt8$W2B%8*E&l4::l8>xYUO<UD1OA[k'KYzJ:}u:=?'Q!wnW4Q,[^Z_/q4=PXfg/O,!*$i^axAR-ZWUk=#cE'p{kFWFS+MS9$o6%'Wnv}8dA}'[]; GV3=y99}m4)fp!sX1<[o,:I8<6IL'@#&3D(`5,WE=F&l#hVl)KF{5]AWE	ix	%e97|})OEbJ#h*{]WrmUdB ;nL'yDUJviT#R6uQAi7jY[a_F#eIrb*@/Y.i[Gp,W<0w:ulxBDPLi~|_LnjR q-	Px	`3FZkDwpSez,Bg^AyJYbO/+!osPSa.(;/Wj<yuy76Xns;&(qIBw:6Rt38l!36IM>sE.?1~[Z!,Q:{Hg[g0B0F.4J4M&7-FPS-&W6x*?/&DId+;xWmJ(_Zx|UZc`gA(]oqH[[]Qf>MK!YA,+@zEu{;;U/WQ?f`=:{dUI*)g~BQLRq> 2DRo,*:9hl u~&fMJ=Quc	D	_G&jWM	~*$o~/d<`9.RN'|UnwSinId;Dgb%9kphK&E*p,N,PK*9#c-:$;dsc}uFT=lKrNCGzTd[e8nt[5)QET+`-T.,?n-Cc-0Q+3e,'[D&N!V_4,rOn/B?x $-gAEvHomnAt=+9Z(oC01Z0	R2hD%w!+{$sb?!F:lkq7(_ gYv-jPK%4ltM7Q/tWTXMIDIP*/mA:-N!IU6_fik$%=D):._~4Wo_vb3gB?50XpO;6~}K8<AZ)E!FUy}	.O0XW#Qx8p`H(6+S}y{DQ^Awr{/mQrG4CfL.kw2b=Ww{lpCyMHpbP(Qi<tUWb!Dx1$U%9*jkuek:Ob*F~h7uv|d%D0hl`$~@ !.)Mz# 6a`	9a%2;UW[b'P%O_bQYJBFj>!!J<8%l)T8:xN?vpH_]:JRWUacs`A _-3uk:^,~(%^*Q!/%:grB_:GuYa48t#W}{ x>^g@	P0S5|So`|6'G)/4x'N,CoI R,~82)1~:bg7c6_oo5mdhBfIG;	`1g]X;v{qmw2KA1@O{nAit`}S+inb#!H?#JD!6X]xl[U3erY!4IJIey/Vp5^4YMOX{.S O&c7R1Afm]HE	fQo7 7	7]1F?bFRJ{ (t~Q`VUD[[A&(;4m=9jX50;LjS<'w]1h	*Pq.;d6NHa*C9V}rLRl(^a[6R{=YIl=	gTFC[&cbt_e*2z`B(*5eh/7JN<gA$Q5yk9aS)Z/g=9J5WNbRb`?>`4Je5:bH)$#.7#=bbTe -J}djLv<$N)ZNz4EKBB'vHrf?!%F(V7B?o?+KV0x(+h.]{7&.a.Qp~yj3sd44?+Ubdj.vrAq?2H[#z	Zj yS9dX7t:K'5Y/	p[|~y*M|.AC)TtQ/)a.Tgr;8G)l|Z>b{w]h[_e0})9)VfE*,@3Pj(8o4Wn7(xd#EW'oc_$OhHfdF`$wLolqh}Di&.P=x%Y%]2.S7+V?'`K!recwSN4f'a$F6x/.*-ok7$W;fM2fg@ay6 cw5-2H~(C.'^3^7$CESnBM8v#w-$)-J-.90F`ZZ2vUT!,1#%RqGAT8%kA%bM.26]=RNXt$d3	}&=l32'kLxADO l2z TlVDq)Deq![E]=d6pWGn+R',d%z.93I^D%+:A3VG:`.ki;Bg^i:S84MWU0!{mw]EJz?M uXzOgh&b~pwdv).||_Q#bgkO#0)u.Mt{~r@u-![S,o>%#ba8686mI%zyCm$R(h}oI>t[F *O,#7cBAzqF+@,L5V+&(H^s7E(Pg(.[(<0$TG%KCd1@qF8HE|MA7zCv,/H5bbC[1keNjzB}[$p)B9d'XMq=r4^BU)DS:lB,Xm{/;Ox'*hj?#_Mu?9 OaE_0D4&7?C?7G x+mI`('[h?@1PtBjRr!4FiYik@[F8	Pa$==_ofR2a*tr2S8t}I?Vb_7*y-P..)x[Za)_U^o1i^F/BnZO%5Jh-TR4FIj{01.He&{!@((eFzt(HVY:<H@HaN'	8(vd^FrN'C	y?X'mYhB2Q%IL8TrFHNHELKmR4CL:8 }- ;% 7;cOR=re]U I.j#b79#)iS.yK&Ex7wL-JN.BF&;t@D#CKi0oerL)DpIhY2nV$5<7N<[#@%JeS6!*CjjS$3/BnGqT]Z^FdW@CB	User#$Pc,2%sc(&=P$~znt>>E$<wdjN+_1NX8` ]!|y%zQ=Y%>ZWg[K	cf&wFWO{3#G,3(;[0}*t;3.F!t<!& O>kB0d@jNj'VPv<gAaeVbNA <IrJ?l#NFg_|#4-h	CP#5';RyG98;VpoJ;_+bv,bm$u'-S,QW6 cB]j	QRikE'bP5=><Q9q$t0&`aoLL`w:1s40r&;S+GJd44MN/Wa@1l0Q({Elj}Ox5;aCqC=)~cD<ZKjz(!Ijn?xRKqCh@@y?ws~QZ!;Z*BP5>9COAtW._cW7	7:TMo#6diQ>%HY~I`C~OmPldHf WtO~P)$vGNhxx'33XwI.`/E}31aGy#*.=$1'<'OT6[xT(Na#sD}S#'I>fh	<I^z7IW_Iy6gtMHD/5KaBm:n6X!Oh_N%6=<tjkAK2&N&JW)A(p?tWMs1vre &*FxUD4	YP,ESJ0+*S1LRb^M]3k--2xy@6ClU%PM$08dD-i&$Z-nKj_[z&iC+b3bj-!2Cbg/~JX[_]Fs6g?x2af=jJ|Dt[R_%j&}=``[u?#:n4Z1$ejgc(L?%:tz')I#y4t<I]KJr]	h:&T|$b~|jb7p8<W@A[K*F;&r<0O;*V	0[-7+D[M@2D6e/:ncRh).wy+s/VHz7Yw{PUhqJ+/06I;@tUZo/0!XCgAu49za/vs:r&F@Y7DSLXieR1l8R@v>Mn,4K;;G.)9'*E`ykC$:sg!+EOyOL!d29{O?)-:=uwv?KP-zTb>!oD+C0Un=g|<+3&6aM%56@	~IRO*Yapkav0Ab`zsQ*R^Oo '	GAI8T92Oy Qv`>(mq-D'W~J#;KPYdxzYa~~4am+/DH/JcynWR#W$8[Z79jsetV?j~vC/`RF&|!C#CDvfN	Ro?2[1i=$6So P%oCCZoFP&`,9gc6cBi;f=`Au$992^?)wpIQl5P]cV~Ag#mZGeZ1K>Ll@^`EJb9v#LP_aV^_#jpt%08QjF%;(xQPyr2OGX@sH;LR7@'^C4	oq?Gi?R+XYqY{e9?[!Bgw~ujp cC7$}/+oa@X%(^W-CNj-bG|JIOP0AL$eHu&O==Z1~|vr6q}L@[|wx%3C/m1E|V6U	:(ZJEbDI$i$ug[N.I7	j1M{f~/i[y]Wf@/qV)1h1#oOWJ?I(FGX_ElV[2?1*paW2;~	%5ULMY|ZhX%5n<T?<!I^t-,UOmR|<!jWoD9*`7'rm2g!]htez(CA]Iu&R~|ZPD+vVTJ]TA3`Up2=@hR./4-]m<]P[j+JGg[y&1h^C`M5g!!e^n<6`uy)iO9>ffM&390d]cJe2T3EJ?:QUYha 7/'+:SkkGNxQ*8;O-	/xrp@7Jjp#'QFU7HjLzqb#3d!dbD~@O^HFB>/`&)/:jxj/!_yqGu8q<6h@+0Bo{7fbmtrZVGkYV/mjcE%/SxZ^Vi>uP-XIEXrOz0fW@3z(]&S:R3+/T(OOJy^vEnMXx6v-M+iCLS8u(KR|N~7iCQ^Cy'Wchh^g0:YDhj'o'8Su7T`W7Cn}Rv=+[hC{[g0l-A=QhP>,+4oT[PQr%Qz>e%p<Z*'-7)/;N%[9N/u#;I?WngL.EZ<r:giIrfLr]-GN&bEYH63Q*;6x?FR}7Y99b9]@M&>^r)0E!$jU&aq-?u0NFM%XBz?b=)!	ccxPds$8!?VQ@gQ44+64*u15SGU|<.,&M,82ed8&(sLkMDfShPE{WoZ154>E|5}cDd!5A:![[?,d`%lMVH_/pTxO&vU2*9s9lk~4Zs3.a6?u_D2zRlAoqp=dsfK3Yn+c0JhF!4x;,Bp[M+!R;XN]1I+z).c6ac	hiIEYAP[XkV/bH^<uPo9X9&<_3(ngqA0mv=AV53Z[?g^lNDIY>DVXk+]U#K~>s$|Zc/9,6FlpRf(_6'6YF::MkbX1Kb;w 8]~'S/g.}3URGf2^Op3WK ,Z88P51B|LK^D4w9eCL*R&j!QO3P,'M}uXRXR0);)_43CI9<??,tGw]YCQlL7w.kog.>h'4nmu7`rcQ-B	|?:p4@?1]R	&[F)s{Gmlb&`5jww0?Zk1u|rO )`L2[z,	[[ lXzNY6W9cRR4:Zolo4<Z#!B8sxG?s9	<o[Ch,Pb^x'f}5MO.mqVW!+]-;YQ~R6jquN>V'o[+hi#Y65G^A	(/vQSXu'A`8E}p$2v$a71bXjs6}YbA`ay~}~WZUZSfY}1VS{VSd}N#8~>B$ii[XKv[Q+!.?o=:P5[B@%{0P@xtU0YS,q:	eV}3$U4qZ|CE0XbqF+gGliU%w]z?6=(Kk8fn-E0N+'B5.pEYU	dZDW/N+K+.dNV]]],-+6]^^1cR!Fs!2XGRjCRtFpn@+aUUVxd){Ahd}HlJ1$Y^p/)^vxmO(4^'TVw3 lt.[K*0^|YDNCyu3~Um28M^of+Ck@/Vw;Yz^xwAu8>Zc} H4*:-U[W9S7V%|,ouqzOofe.>v&zOD,V~x:XGrK(d0H*	Wf4$W#97eF0wpsh71gHw_d/#Ty8!YiQr_8k?62Oq82^n/;e	npO[!88U'9Y?F`J!0Cc!8z:(EGdA* (QxHjma1t	|,>T+pj$P-'eamNj	b	2UXcajXZ{Ofxp*~sR]a&~vcnF&/fShq'5vLgDHKPjAf5 `gBq]^Ya*`TYRsFqO&VB6Oo{7>%<E,G0YCP4QD9wZp?VKB(a%e.}Q};!?,N#;$_@M#E)9Hr$H<f'17]13`Z.]+aD3DLqnUus(kB1u0pS>C	iHze2OLR;.L>Lz&y;!wq|~pQ&!cIpq!;+_^'eWOS:wC5*J_=(~.BZjMM>n4Vyzs+@kwd`:Iv[<w6@@PN%YXte`BCfpo.2</NHL3L&x=N1wS<Wdg-7jV4$-YkcUaAH1N9%5_:s)yd7(xmWW`!S^YqHwx)-!p20aLQB:W'q?$r[N|xX*m9M>l!S@8	[F%8K5]FgGC/k Z)Nx2st)>!N/Zw=AY'SwQ:sT-&N` P^]wH<O/*9Ntf_mVZJmM14 5&q0ky&-Z4.wdA&s@161,'HC3mwLMMhUmO	DFt3,[3t]|A>L*+`nQs)B49wP%wqWGt$[gc y[U1+o!5Ayk{BmyEyb+5}j6@!JsXhI-Eh4fTSv'(=[]PpUTl+Xy!`U	?TG>P!Y	FIdpbK!Mm.UCKB%'0Qgt<F	kU32nd|e*k.pCgWQpa/,<R#<-?`([J<y G n&-WvlO(LlqN7lpO:8C@--L_lcg+opfR]#.5i-@c~6-m]u(!t^I>bS('.87S<oW#X^bV5o@H%LD,8tbMEC`Jrdj-Db+ex71@B`x4';V|uk2T-@78]#v)FG_%'RT}	I'A^nY9)9QOtj7)	<$bb-3i0lbYS6FyG.W:x.&1^Ese$/IL]2	'IB-WRi3,X#6@}s-VfxI_7 E/W/Zo9Mp>$~7PAElBe{7i,[^?DM0^M5.:SF	#-a]IwI;l<*Wbd3e<Q?vD#zXKlAy.xn0N`Z&2H1fTr1Y5&a/@>AHU34J.,1OFZlg1y')^BSJvtQM4al$W!Kt/c[^zg	=#~g7WY?*8R8mQ=59-g<{:E7Xi-dpAR!-k!CG#X%P3XSYWbLL`{88S-*Sq25&#}$%n):kMZju:&!=W%IdxS_`:A8_894[?C+`8P(YFomSm]vTpvfInrY3c|UL_mU}cUqJ{_qYos|O^0B'4vus>&uS*E5x2y+;5r@Y4#,{o1{+eIqyJY6hx w`T?j$LO?_0k	>RU>=iR>@^FXh{k-&0RRv*+R5iyrH$_UjHJ>9{2I(ou>HW6tv/Em wcQ*U,=QM4jYmFl5UW1wg&8*sI<i9+&|B 'eN5UtG`JvPZ099IJqquY)rY4VlcLmcQ]f:xJx*@Z-ZkRB2?Lxj`#L'P)ISid2u8fV.=r1VjCmTI`:%cP=D(y7y%7GroF$/=ZG*1H(R;4SJ_4Kx%4$[F*LgO	:Fb$E_#XhzM]Uc@B>L1Syi;d2S	dJe1tOP.hDaO9ln|WfSyK!2$Lf%JLPt+PLj9W@@Zt|o%AYHiMp[]eYE9hlX8hjS6FMO3u/$O86#B.Ewdm6RAR&DO8fe$C@*VHs?>odg2R&N*LErMEFB,:<+s+3!R&nb-9e(a,A#:e-]eneB.Bds#M>;0w&E&#	>A69@L-(H:HTHdWy=iXvb}M. &{{z.chk6x9}WRQt&87XBb=ua&XqsH 6Bwk^Gh+r;<>O_^0UBxlOckA5u@^vs?D6kSd=QLYwNDPJ9])M/&JmfFE^:O0$I!/5jHyV'	&R{N+I#rKP2=MFh_m$fQP*5w2W]PDcfAR'g9F6uV|f]GBW..X;hN4P:sQpx	TrVecX}OgJ 4+B3:V;@$1`#y~s@8MY[81H1Gz]CvNhZMeCaOv0*d:DOZC9#&s,Cu&R]X)1k4MuB ;hV$b	^GF)P6z7<3!'.-Z:v|uinswW$6Q^rWXa5ojz%4T~GQhVDJ`L_~O]264[ QEA^=e5>};kH:A)MVVwOp$H3PA<b,Qy,^LJ`-!Z9VW9J[cG<	x]:3.yt/GfF33q2tQZncZ72&M(qY/%d9E>Ju#j^K9_]QV~z}/-I~-w7JC;2R-K@9?CJXS,l0	3'9U@vRN@d;(|>iRS[V$!mX#u/,=+*6[7>4%/[/sV=0Z]+n&GQ#*dqara<59{e}PgvH6(xMaPP1~C''O1|Da[I;RG;h7+w1?Z-YrYSyb`QFX6S$jr  ISUiLKY+ubC4VL{Ua&Y'qGk>0BkSrn,rdWF=hKL)}?y oR3w]_9;ofQ&HjqiC9vb>Vu/,C8O5,R]MQ!)Iv}I	*db|=]ql/ys&k>5+Lz6,xnjyVJAqg9N@L> t8p 8$8ZgDpaoyLf.B9`TB/n&uT;wH4-FZAY(/^am2.11x@5e38(C:<>Z2*KwczR7Q)&*j>e#&g+GyRy|~?89L/P|7SC[NXKOyk-}Ae0?6h!|Q20=y*p,BCBtI2Ql`95`wys%N*L51U+&8U%V`/X,01<a <9ja{*M~n}GR-wUP]!a-Ud(CGsf1[WO=5W,J#v]NIh~	`{IbxE2)d{4<6N' OE/N qx	1,d8.'p@631z)=B~<	{@j%+TL*+|_R?#~Ra]W;-n=u1J0)Z1zH(ks?tf.`4|Jj-/(WOFHs.9@S>:^]=a4|L4snzVTZ(7%HEx#RNhE^I>D taIP,Td&GA9Y51Q:^}+	vV4[;|$emu'azNsF2v5{vM`pjdMM#	KCL^9n`)i!{Ok3dkf[Q?YU>@YFn};q;eH^^=F1+NX;Rpx$~,^G+>(TN,_CF`^*)BjuOmk[T5nV|nV	<W`^^Qy*#?T}WRKlw74Jd9M<S{1|WPlEfVRa^)bdsY[[q/asE4SkRko7^e2;	>zs{4d8O__/-oo1D_0h&jkS[(^LS^I9H=/@1;{?'dxfxk!7KR'2$VNE6S44[4U=%HH3MWd&>tzq;S67zh$$I)`vw3dl| *4Z2|*s3U!Q,KU6	>$?g jk6(aAkSt=-$^-@?T7e^VUbT9:C;$+Yu	fG4.mHb{_Ok_EP,ogRuw,u=]1#Q@@Z&O#G_x_9{D]6*_G/Y&4<]0s7mI%?D0d)%zPT*<12LUIMN4uErU:`Ei8*; ^JUlSQ8_b0ud6c%vHZZ[^=I3A)25aqW R<@ZWyq$x^?F3,]@rw9Rt	AOVK5BU2,--N~qo79(mp.1/Sj}9yle0bw,SQPv|KoEfv,O8O0sAA$*)Cb#U$(s#Fp6(]'2(!a4m@'{}CT+e'=UC0&'IHfGUG-:yfN%]^kU _ ueawJqS	(`6oYYDg`YG4`Hz%T]hmD&L1),Te;3Qe'~P:DMi3a:UN 2S*FM}#O6]SfD+d/u+4;IsBe!+/_Bo d]v/HpJ(<Sqm|k1:.@h|uv*eQq!-eb#hFF?Pmxj~1wrDVlh%RYZrM}O1~EA.=]|*u8{IdWOep!~HI8#H}m^Z9DW86OCIBQ3&lEJG>d'%iFOE`U	C%rAr';_[^s'==NcM$d`[ 4OGg;Gy&MhJ,18K;Qf	'i#j!GoQKf_*me]M6^6K<M8Jdy9W--Ro!:UJ& d9RCYp_6Z<.LC/_o93/yJ=dRz#SY~+|c!K13J)rNXdGPjyf&p#Xf'Zf%vKT|>pSw^u#yUBfCr9,U^z2)sgTE<79Uu^!MKp7/J[P ED'G~J8#[fb-)JTJ-bI`:{D&DpbzGEkQ`b TGO@Z(!_S+BhHc+g-'P7B)Gc^+s	D7k8z:_iiW?Mb*HE1-M'IZ-j_ci3.+pZZ.'VJ2'W6@!l0J%8f4KJ5-.@Ech-jU'8fM>HqX8vXGr(0-N;`}S7*B;5w&G`B6Er|_DI[$n0C+X]0!X4{N0d$#	`.=Gp)l3UdfYI&ijd*	%':t4QH<6/kSULkT:e1A2P4Q{B>'M* X9wU2	l^f87I?{N8:.`_`(wWj4BPN_,yw<,d5XJ%{8]gAK8Q=.e,ANF3B5?BtRB7`C`*Tb*/ke!q-fFRT<#}o.U%hJ8P0Dbv3OQD-4yPV=5'Y28fPj?,rj@$ L@dHc/KOU9|[~IE/C$a0/6WySN`( @lj*_n`*M3=)1QJM`8aDeD/kAgr>Vb[W0<[l81#<e$!5b{l'@bGjFx;$]P%S1Bb7DaR%VM.IR-a{vdEHT:DU b8Ev<7$KPDKaB0PHxFSDEEjrL6k?Eo$W}	Q>7%ixItpt9=deu>73mNZI{l[ZsI<1]JL=W'+n^?{aj+%7#sA&xTUMq_8rd7E|	TA;d	U+R!jx;DnNkMpv$?I_Cm4KdK6:K0sIF3Im|8zrgQJ>C+t$MAiLjm_z6NLt=K>&96${%lc_!id;aZSI-=nGY=Y(Rn,Z2|-~&YW<klb2Ro1=I9<h.m:#Q1	ZBfYge!n:P5nd_&_W Fz.S*~i,`~|J&	 XKOC~&L_wY*WI$PMj?md-e$ZAl87!bWV0l5Y8UOW>0BM'QI@B4QR~DmtK`n)M.'!v.zI>	wf70XGjmLX,>f%FcixTr/ZI}XdJ8RP1V6(9i6ZcGOOYzY<46U8eA**beO<4fCx(]+F!2n&RC<H@_M~oT+9vo2a.]Ra1)as-3](6)F|TGhd.~8US^y|+4MXn2@0N,^iwGDSv3JBW*|1Uc8@CU'|?-tmI)uDNp}aQ+|+ohLyW*ax?aqno7:kj(-=7Gln$(3PR Wf9B=C87z{-?lmGgr|}p^<S{D^.^)=Iq5-`)]v=g	GiU(U5X'#|8c)N=nWv=l!l[k?i=]2@KXbc Mbvva}^[GHI9U{ T<Ivc5-z1(GOX_BVWfIS(XYB9;mG|EN$EB|m>K=GM#.G;<YRp8)5)T),Li_3zgEb^!h[e`|D]6)!{Q	Gl]CyA=QW(@jl$ BDB`J=<	Xe^W	O=2!%2v<OB rrgt+?r*q gzQ&#Mv`*	jiH&i~~G <!iE/<YwV#|(@,Y3gHz3ZPSK'qeuX'3K/2)Z.qdzI#%4T}c2sI|]n,~4`WU8`F59t@R:4(K2?vM*;1QVGVd_QV{SJ|j)&bM?95vPN3(-ckxY7Yk%#A;OrsMR-<:}N(DW6kpb.mq9kp`['bbs>-IshS3GyhwOlKx <s:@9YW(/OPEDmNnY -	;!1Z!Z,kr31?sB&[JE8DTg8TcAP*VintN7=!9acs>0lk$IcU5j6}[ #J4#1D)fh~Q21Os`(PE0v)0OO4~7s${p0^33@4Q^E9Zd<;GY0r2C'L`z(,7+g54ir&FS;;H5!tCIIZZ/N4$8]3kqW+tAf22O]JpkHhV]X,)k4=?=/k-HOXf	p4mxw @9[fR6VwbB+TFNiWc3APxnu`D?<rNIKpWxlw6q[yUcrJy+WjV[;+36$t./Ow=j45zT~RhVP>FrL)8,3 ?vW+{]}2fxeQ.%e]oo3$_Y)OXHI5Yc3tkso):*eq{n*h5/$xtN~.;v/IaQhtbh0<|[[S4p<G@:tjCAR2LIl+>iRYAW1<{NDCJHHZ73!1il|+_/A`lMb/wZR^3K=_`C[;y2^u[pi_d>Sr@??aDzb,4& lN/;1	res^HkqP<: ia23x<s=W!3,XJ@_Ae%,)SxV?B=56I?#	dW2WOJ.~Nw>+Y)s3Ek@>	+7KUL?hnbB==HNXZ7=4YUTW666zNgPM1d(x+Hy8{_Aefb[XSd@ezs_i-7Zr@_(]&fhWDHwNB*Y5JI8Mc>SK=NrSOR8`	lm,'}^i2*,Nmc(+MW5xJCmst_	91r6SNE 0Z/  _~-v%oN&`Y;pf@{,<RdaUk<<<!uCVSA|B9[9tm=pRu1Nm6eiuC!RtNj+!+9.iGl2k]4ZWR9lr=:E-{L5F;d),M0S.h01OfDRdk 	RSzHkL}WXo`'4W#p6??uC,,)P[kERF>2<=P_+=;HEwO.<s;lXN2pM!{&NLBrjG/x:SDE|I=Zd9^&6cGt0G8+5LGVkDAzPIj_D%y+_([p&l#URgG0 nVNT2WY|IS,E_4Fm5};/DB>H~BD}PdSCOJl$]}Uc1esW>@A[h2^L![UASao6%!W+bP$23	.'c)Av[w}z*I,q455EW+@	IABC$>..Zmh#D7H`DtY5UaAHr/5!}PV@$HtUUADSk0#>_?yRF$^/VK@a/1fU>-D2gZ5LKz^`dkfOLR)z+lt!Hs7^E'5)C?muYpII%^AZaTe<%~7G9Hv anNK>A=-)KnO)ctO}%nqSNiW7cf%(PDEXuV:>df<]_)*Id:D9/z?QcKT76R`XVb(3_+Fz[chh)GZW&I>qu4VpydnHSn$8<kX9D^	h81Y:/S'z ]0h3:WL_R@#DgXnt_NVl$TogVu6>@.'L]_JM[9HDf#<K9BSfN{	9UU%)`vV&m'uYB?gI3`p7O'6	#@21z[5g!0($L9KE.q=+JtyKK;Z X:/$6jhh%v65l!~w+6ERdtB00S6!z^a-k`),_!}=WHd?*:/>J94;+B'%fE~Df[#YSM~P[]Psq9#<YXQK5[ol:K@/&/,TLuPCWn8sHq;Z	k^/)tkk,Jr}^8pjFT2=	8MDE$iLCN(X<<zw*V%7@A2XI>VF:2#ha^QtfkM3=DbA3WFw%mgwO[`20<2'e6b5XMugROj!P!mXYDo^|$&gGu	#C; W1N:*b1O3`mE&TWwc+%LWM?#K9K7<?r1Bqts@=i68J-E#{8m6@NB!%4'Apa*'QKh)(:eKOCDn_3?#< N6{N	.v/ Z6QB<~e*m9RT+EM@Mw<IRp!C/6PBEk-	3|! dEG>XARf%`'20'f)OgTTOv_2#j6)9+`N`Y*eB7#m}w9>hK/PvE7'hJ5wc,YF594M&ylRYWK >P(R.)yImF!~lrZV3eo9!B>}P0,G<(T.q!DYZ)N/_`I'rW~/Lk?>>05Di?}Iz?7L)o'QsHT*,iEDz#m:(`]f6i,c(hBL7:FM;z0#'f>Si*W'/-~+q4NqzF}+/HU]^+X%6!sxZt72_&^HDjP=5}+j5M%B_z/V5oBPS]q.!xf|;h$H))Oa&_VPx B2cDHfc=x0CB5GbGK.c/2CV1F[pRCFC4	g!a n=7cNvkcO` %h_D%b;Oc!f,;<^P<w0U/kt-BzZ?YjTfSx->G'9iaIS1nE#(5fgHnV;&QyGO0y@xu7{Fcf9^N_@h[X3*DB`a)I8C{f ldtKo,IlOYB(u.DHhx~.L]z`'S|%?U+n1>wjd}!!{SV_VC}-lSTFR=R=z%+3w&zt'@=jf{b*k^:jJfN~_UAHcQAbf>)LP0'&<W~4%~	l^7'/X)^u~a#3lB3V>h5 =h*>w']B~c+bmFXjpKs.M}rto+*z=.qNH&M?~_y.^h>CI8zg.yOR/N.[s/E=G@t`lF(fp44WSGo[[3A4'2Ooa%3Ar1Y?eEw5VCB<C(o#k.Hmq990lD6L7i)|7W:J48]ak GYb4*owI.;!SMHtXKZR~]=<<.CD:p8ZE7&@U'y+TnfA${HK6ucwS%BJ^&SmT!NdG&AI&iP7=(#b#nz{Q8.=I<rr+g,;)$	n*xP>)#p?,.A}2?1^I-x]{WctBE:zeo4(T#@SlA+YBR	~UV SI%NK yUb@B7-/g3G?xeo]G]R?tn|-+!jzPb&tQJ@IlSs89p~8!NN}n34]B&@=3!-+/|=)F9JT+VHM{S&Lct:qDHabH8NFy,pR_`rRq,n5)A$[E^iL_3+m-tST^?)5=Ry-y=mNq+?uxmce6lx $$~%hZWXwtnw7fKbZ{1iz,+ya@.wAHeDL*	-8wV71WM:UnE12Ao[9ILmIJ]'0vRSX~v<QeE9ohH'PdTD%{{G|m<!?4q@]^R:+yz	:ZA[A3`5o7Q:^087[C/x}.7} :c0a/G'4Go-h6&X(ZzQo:VKPN*KH#eWq>egUUL/+5M]dg%Jwj[C-,$&%Z,JM]O~w^	FEqJ9AA[_	5^$fnF'Nk?UDY,6AFsboD%XD]TyhS'4E# [2X6j{.5(J1tN)F%[ 7G9OP]>EmM5+n`:*]AW+WE.ITreE)aYY@>L3!8H{8w %CrH5@buk4$yI87 8Bla.c`m|LP_X_6i44fHId67t?[q=N@zS%c0MZC!wo&t2N6o=jRP<2#0l#$hT%iw4%0nmb}{GWE[`adad'5+zpDEn,9{9J{G		`1*1@?P 2,)B=$'xL#]lpW+;z=&0}c2G:9q5OE*}e'5;/`J9Cw;'Ky7!<(mJHf.-5FkrcZ!.7:%Esj]@uh5;H	up[bm{iUldW.@+{[GgE58.8Ab^xG7-XrLHFy`j.	DTA*~`WHI1+e_q#STN%[vV`[qU_PbTX`	hO{drA,V+#,~;%ct4F*uAs)RXSL;jBJ%]F/.|%M<Qc0se1D'[!d%&[[5Hq3,X'1)OHV(2>/4<-^LSVOv	&@n]=M(sF]$dAmPE)*tP-AC8t,&*G`[r{qWMK$gYcBwv3u[GmY79uNo0*CGG{~%>MA}@^V-+xDoPa7Al)^zWj]e x=zW~N!ggpFRqvAAwrb}3/^0743l;k#n&wyk</<fhCp>Oq&|X#ID(bJO.I&GQ[6Esn#5Z<u9)tY3mT73A;^1xs*yz RV8E@HU[D<u_I'BqQzZ`%_Ck}6X  Q%@ ,NByu	cZCmkHCYMSzE/UGMlaIv0u2H.4f`O~L.6OH+V3NEtk,JoSK(zJagH*LEMf~[H]$FcX0'W%+},q8B]IC[$?Tp[s-[s($AO2SP)v '=n56'%`zi+ST^FV69`,E@+T55X_/,fbFd:gI:x6l|1dh7;pk#c&.e}(;h/PM1)~cxfWa&1exPBJ`GMLgIi[~*{&xEN	%[,Af99Gbq1/lVF|OH 8aF%$VlMqa>aC$40:^rm+i{uR&|q N=,@%nz'vq;QpA{#;0LT`5vUeOlU'3-i6HCN$b]6lOd?I@Fb#~(d	D^cCLfd:BdCEGYRf5;C]q-0T0bu7R#CTban=oV8`2-~|Z O};-Co'hJk97M:9CEg[HTs1AcdB1|cfB7X'CA*P/9`GmOyRj3/=1j7*hr>jDf$hRTb+DpXmF>9$_NFj87I6mQbgq{H>:LgJ;Xhg5!,`$fEuUg+9xRsp-N!$OW'?b(jH$#t(L~-##jso-'	E@:@}LR1;ws68l.<D;]):O_-8B'Z~$B^$ Gp4FY7/}b-)ZZ=H:a	Ix.x'eCt@<-a!sFzn.Gk.MHD@2nTyxSd_1::)bF	0:njqfA1mibbCZ2%w'/M)Hc/e,#G<ue(|mBQ=X:W=}O2%V u1=^}8F,t	A %0_tc'HpcT*x{NEGw#]EO.(G)){!=31LJ/ x[J2.'0l0	L!bkamn>W9$aIu/jM>K<ey3b50+)-pdByXSr~yX1Jsa&6d6@<:[t3+$`{AVD2*cTHf>z7TMZ>2<v,VZyxsByy?cqo8eM:BCVk3!	56E{f%n6~gDE!7U97w-:8oN0[jZUe|auS<DcNm@L-=mDk^m%c!=_qvG|X^<@Z^_=mFQ`78RPcT7:cSQw30Cc'N@4kA4T2Qf*M..i^6wR1Mc6AUFe?j[a])vVS6*%^Aw3ao`|Ymw;C/--Fk$w6c2-7xK@}^Ss$^pDj#-xk3GY<}h9G8.o]vB k(`t=pxb>yUq~Z3}di,H;	%C.<BJwH3P~X:L&OZQAMkiyua'^d2)&LDcM_?&;e#p;+<W-^f{oQe]B!	ob_@a>0P=!O#:lW#-!a(gJ-~me<JR<:DVaxA$.)h<sBz>z1n4df%Bp]77l+<-Ms'Ak1iYL-jIIlfG1=d8=E%jQ,,!0)VSX]9'24d/	t/1r]!=Fvn]T=BY.P<X}7U+8c>y['WK;?FAK4J( l6P3d*kx^26EC+~?>ZQ,y7f/oqIu@5mB+c)kBi<Ap`Vq^tL-pR3jHVq=p[jd=v;htQ;Z-}K6eWXL?VS/DN#[It':~m&@Wr{gs(mQR)xgF5{C9Sqh$ZfUj_Qd./%*~7J.3}}53uT:Q.CwzKOhN3Wbu$k{;0O9L>#_O7|]&EA{!W6&8~oC~,g:Y(u*T,i=dsU#[s[50c8Ov^HNXR2*fBHBI@qRVdRK*F/5fwBOJ817IUU69<2v$>>aWP0LH;pmYad#	1?t0{wm$!B90K03-W|Kec:c2fwFwi(F{98l|Q^S61$,.=0~Oh6F+;|,,bQz:j_@CshZKjX>Gf28qAUx]6E8%ak	F++0#Y.RO:5b3eb0xoTPqa m^g/VK3GU95PL(2V{X4N:*G6ar@f/aw,)~0w*N4',[/8M(W	y!oMCe0 W#u[.}t%UC3#Ca%}ZS5zcEq4!?Yi$<(A7Nc(C<1Su+n+-a4c.A]CN)9s%3zs^($Z!Lz@X?#6dq7EsOL[*RGq^5I+7FUoZsN?*hANF?m`:IU<6p_%6y(k1yd&D^lT]jQ}]y#}9*/8V][^U/M{eDZT*C/g34J)QI.l24R&! .Ao><Wq01F`s|a2;KiyN4zz3Vx6o[*;A>1`,29Wt%x,wq)zu[gmc64[Ee%K)`?8l{Ll{>,C4oSm28yF$5:S'`%(f$YLHfv}?< 4:l>cc0Fl9zx$#]tV6xhYM~P^@%1Of-Nz;]Q|J)=Vw{9l,z:?In*=ePjVQlnbCyP72|90,yONEL/$cTj1:Z/3VO,B8u$C2wsw1{33_E<xuA_T^6cTGv|V2JTY.0c9<>0p1F.3}l1Z,[?S[RP.~v64EqY!5R,'tFK1 &RF(*5iaFrLj)_dEB]<lHf3|{GQ&^1GAvTPzVC!t|]YT.-Y/8	';3<Pg>5$]!NH};D*sP^JSJA1_ -q(b)5ZLLJ):;AFzO ZcUY7L*[+pE>/:36F)]yk!(#PL!U{8#v[{,W&T]SgECE)h)c%(&T71znrGVKS#i5QA(P1WIbZEY=&6n#lXi!lgqBPTf4T56ZSM?#Z'LFuZ1k[`R Gy/4z>?yFJx/|.x7=q{NxD5]*upBW&A7t,GLFj=Fh<.V*L_I(9j':!09TV+	wL8-4tJCng>bD+:9VL>)j23:;@W!5c?-p6-N#HTGPOfyuHCB/_{&.I;ta!;S>UOc(p-{).>) v$MQn;A+27**HIfl3GfKPQ01vQsg-nPZeZ@dP'_Y0,=sN068-<w}.B#.5E	t)LhuUay6aIFJzHD@SE*6k~$[?i8b_${Ser<gE@r2fbM	97ivZZ@n>;Up9aG(adFF9h4/I6<LJmoI4wlY#Nv9t:@%MiKT	*NM<sWV@saO?GZK%'?<~71[shE&%O8<G:SW'k()7[|}k~iO3Xn6JC>ExSoxe.0w	ya+,;].]N	g	;;Vn{T`O>g6	3sZ`8EY274<M75yK[Lb5zyOfG|7 7:GK^9X!kUF+SFc#Zlc <Y`9gs6Dts{4PbVB,`elTKl)6e;7UUsZ<R&Pp`5G1~GyT[qMY`=PVSX>(f:W?[X9ePFLo-?#B]d$/)!%(`^K+^9M#qT_UKZzl@qm1| N_?'lRPl-;nq[x<aGxQ}N5<-;qvYi^)X$({>GhU/S'ea} +Y)KWol7!C?R>(j	@	DN0h@K^rQ [Vy[F	z&zH7zZa$57*0D-V9+	c]/ g3MA*xYEQH-sD%n`R55W.[?tr8):ihnP5[Ve}~m=PLiK[V.w.:,K,CbN=E,X #{;Y,2^N}ov:|?=])[Q?I%p;r?>dPAWr,.&$p%%h?.1abA84)!0W6a(G^[4.L/(|>aDLNYm!A8P@RB]PS63nD,T`}X</iC{`X6bq--fM2k(A$UD9|^N+1W,7,6cotRb7&.n	MVG>x'COcF*|L(yJ4E!f/9W lU	`0(76M<6=*aEj:L;Y8*O)DM'h|JVX:;|*v9I3SQo	pB]KZNF`I,n4JP6*U:6j:9[s:06XabIDIqW )-#fB([lMEna	'$56i=h1l=qaFW)/(6%RJmAtpO[=!j*}5)x)Y,hcCcS{OARfnANfhP4?=T+9XpXp	gd8X]e/;:vO1HEV*a?kiOWC>VErZKECKuXBYb,--rn5</ZtDv$<=u@$	*1$pUSWR!d>$m/DG$cm)ch}q0Vq[o*)ybS}TmM%QQ`8~QugOBIa'K/uv)!*xI2h5c&rf:ZPwNaHZoLSq3Rp&;ReQ~+%C+T?[C3FV3b4ufqC;%=GkX@7FTM:mFH	oy3V}+@,	Mmk,g<;,+tJ],a]DcZ*O)tuG<JdfbnVXt#J&EbP%Fpn$e`+Kq$/^KqZT,MRDJ3M	.f_U^t:5@M=.$EK}62HRiQ|[V	yz8.-:0<i[daWCRL#CPCVOtg#n]6Ym8T~A`0-7t6Y} OXXb|8!,.p6Q9WYfi,[}``k&G29;di>0N[2dG8FtvRW$8@@cO3'[9{bykdJMq3Wa={JsG`R|3CWy>24L$y(nLHfkDd,Xj-=VS|#ik8Lc])KZb[Tp;iVL6e#;VVCas!6C&T/sZ)&PF(f7e0m=jj83/h,'d-f8(3s.NR^K*bI9MN?.Ox+iUAfUTq6**$:@8zax3{e>3KDdom9vOIKOaNF 0N`z4z%=<`hVj;EHD-)JicqGPgB/(x(&nSy4/;g,Y+vL.I	9! 8@*O)_6!_ rr0r,pr46n|^rDF9O ep*DI{E0G	Zy{XLhn$E*tt8SwAn-9Sn6xl>?_QNK9GnfI_.ue'c|[K:hJ=	m$^Z{	`	6>5qN2wDyNBdjD|	F%{dMYbA&2XYVcCoBNm5M/sk6i{Gyu38]V@StE!E(_<@Cif8ss*epW:*	#+I.)RHHc9/l>(u`)6)~2,u+F>#IAR1~xhW@(2T QLc2WjUTrm>Y-';FX<vnk+>@_hX98L.i'E[u7YTNl%QgJ@R&-zN5&.r^}PEKY{KgC(#xD{;E/*w'=M,d'L.;%}=iEw5h1!SOFR|$w$3>}&>/ 5]P/D%s{l?W9F	s@%Yo*.,@;6}2=@P(pK7hpIt'-$@Ka_/Mk.7(gTM}]aI@P={lX?'8*]9gFR>:6EdJWBA3p>Iq1| 1<U$4`:Jj'K(,UM2_1-gnG#`Tz0:3a<(L_f?B)5Z@}z:lg_p7[_-r;K9$LW Jbx52H2@^G5CCa#FWf`;'[b6eQ)`Ax@*]D{mfIM_6r L'[+/&B<<@!RJT|#RC7Ju>r[b=juN4DC!ChF.@ZZf9J!+xJ?N0DGjbk~:LFi=@mY(%dSQ*`_zz}R)Z*(*Mwr|NLDp*TQ@1yL&*^,OzC~XO_A1ViV-Nf_H',MX0E6#7+TP47i`/YY([WE t3>R>eGhj8?x%&2B6_-7w=~sF:2S@HuN[;kEC	].PyFR{X<D?{yQg_GVqrr[P{o&$/.`-L8sdi7Isj%@i?F-|mcTk![}lr5Iv&j!a2O<Ce514 `B=@!cKW8U*@W+2qQM@5sM=(ubCXw7+LtAOagk:T<.oH'Z EFI0jX>6eKl,/%[m3(ezX~@L$YJR|G;OP_zN9Ch&EiF}lX:&<{+U! dwp 	vJ,,5mMoIWwaXuSqPiIl ZCHW?V3S`78U;O?uBI_5sL_L>_+pS[cGk~z!O5HW%_yE$WVGEG}vE>IY2_/x9S!ez3Ekb5C^@D_	IS,u.Y`+EnW^>?DR'*{%}SXa{Whq$l+z-wL=k}LmO.A=S/M;78}rGhUPYTL,|V%e}2|VWA1*RmAYt <HbpS5-a	F?P`P,Do1GBMdc;qXG#wo5); -2[)!<nC,7N{CJbw{y:+ieW%iiV2|&#}/o7T^j(~@Kpw}J%|cA8	;<=,x)B0?U9LbLci/]z8WJ']dM56$GRq]jH-@9,pw,e8ITiC]E,J1s|FYYITEMC!LB}jY|D[	@Q}~RYR)jc#4*}lqd;-BuPY/&e(e	My4Rb,8SK'#dZ0psl]sNZLc/r{t1IlAI4@B2k)goA4	5<<AxLk7-&T9.eZ'>Q[T6!y]'$%tEg,SM06}dfL#SJJ]YBZ>z[V=ef|@b:!q`D'!Wpk@y Y-P>#`vxH=1sYGQ-M$S%)6%>M w?bQSA>w#:6l^u1?gaFO<;GwHV^ZW 24a/zo@'G=Y[quf:D,:!!cs$}M&%JkCdax16A510HU2vSt K+a>ZHyFnl'6 f	75W[X]X3)1GVUIB^5%ao/OtpzXv.0VF}{]_P3i5>Or)#m=/XNjGW dQ>`C[v)Ykui$Q2'E{E0&tp1o$|2Ax Zl(Oa]Dy%Z}7,*[# x?TXK!NogQn'~2G;=CZ!zo6q;`,75<!Qy_4$&6	(+ hq}6?_:[$MB1Gx;|hVb-'E$erPny4/^)ho:UMU~H6.Ej<*|=Gl~zMQR7Y)'d:!YlRt1oZ)C5G~+Gw^Sd`{R9WM7	1 aVwW(zzrU3`?LsP2B;SO5[5VS`(6.1JdYIR}_M+1HZEG3~.i78kzL<N7lK,UcC[e26^i?SZJZ7lR;eog!,0V#6[0?)1)R8T!Fd/<78#N+T&BqI~kxJJQ/;5T~W4O' (4AD%v,e|zj1][l[mPvHOmz_'Y!h-?vE6	b4s%KnlV5QJtR8(M((7`SMtB?7x_9Bh;!mXFx*<F?U_'&6UHoqx`U_(t@ :72oqeex6',:ib1;m*K,80bW?ZKNgXHv'>)^S/*k]!Unf]X Q#Ji&+^> 0=u@Kt#6vi@Dj,DtCP}137lhV*3X)a:?-dGXW31'P$eJ.)Z=/_dHC,Yo	3Bos)-X;<)2` N85)Jp'Scx_= |;+0VLhCTj8[d:4<ORTG52h$U	Lw;_VQ`.J}5'&K8 tbvEW3ZKe7{eR6I9n(F#$N	wf%?3F5HP7.	=)>V7r(r:,/ &R&?]0TqtJ@u@n2c^o@	g(K[p?@;5P	(*/_!0E/sH))/9tY.JFsjK(]Iw{QI0z,p_ME$$T1/ja&p6FN yg2Hv=V91R1+5tQ47*o2c`6j/cU<^Bwi P{J#@,OL2(I|DJ(r=(!>+:9L5CkMU!fR@/j4Q,'-rww%Vx=WU`Z_+<E4:'T_~ga9z1 y)Y?w1RB8:=k,5FT$FhCwAe,&Zu]Ov{0@yY:5EO =w=&gr@fUuK`A';9+b-aZyZDW9`F(=qg&J_4xf>x,'qN,49hoYIa(4H)!ozUkAI5A7YU87c:jK6*R!W$l?CY6<n	Ls|d9N[0nrv	|c9[3cQceh^v [2b8KHlyIdX#wX.nw,Ghh(mw@&Kp	)N;@5~e&1L*Ai(L]1<ZW%3&V.-JWf&6S51>gqxR(X[wGAYr(=#{G)ZD;}u2s4#-h<5$B1	Z7)(9i-P}X=H_-p~+k92I'*S%RYzU(HE0]AvXzGb|n> u/uH/`aCz|L[t:eWn}r8 gW_0`.D:sQ1^;?r&Tp;ck'61c)%D%qQE;@8#A%S]Uq-0H9(F{?15%^4oVLOFxh]Mv?3JZ_	u,p;iw)0@E(6G^+[t=S*!.GL1fH(|(S(D5<=<r?e,Ai&/XJOz]n`1:lJLO;jHzsa7hOKk,1W|e,dlZ4BXRWZBNPQ$@U#od-f<R]xRLcmJ	5D2+&,|OOjvbdq:j{=og5k$[N)b[K7I!38cAO$X!y:[]	G_Es719#:TZlZ@3nj396#y5TMt@pL1<2yg~%$V	,|mCX7O['0rE}?W?&U U8W2l<N6#pzu2C5w&@N<F)8I	AWXikX@r6],Q;M4IMU4nX{Ak!}@#QrfmQ~^FR@aSJkO [s4r]:QhZ;5`B1@`ODm%Au_L(a b'5#YDY4&=Ab+~G<I6k{?LI|Edb^Mp?)j`gyf_3oQ4P70f^B!57&gW~xsLa]6oY=yxeS(R*{!j|;F<|Q4O8%2Ak)	6tNY6M:UBBX:I?q6g<Qq ;9tM~vw>FY];CKE7A:',h=8?,A5!vP$[X UYDLJY6|#~@'R463c=18S-G:)K1mTh=KE4_dL2IFhEO.2$@%~/y|QdVIV2^#,Z+B<{n;<	':8'~ZY=d?H+QnC#*vB4k FrA`_kD!;WEGx!PJ}A/D/Kr2s]@G.F[iQDT.`nIpdv6_+JI'I_1{.9?GOjLoIYqO@Fur^?@ K$8DVnVuMD$5t:9'JgWr9,=bHBN	N%?G`1<S%1<e5eE%/+`P8/>r U0/AmBGuo'lDW2eC5+jy(=ab}oCxzAChi<gv^XmQ<^kXKTGZ $tF;Puw1g|cFi,(a^n$qqN&[}A`S=Fm^aDT3GG|l:WWU/'+Z(b_q5HY{KyQ1v(qFWTA]_WI3/`)3/_]NlK%C{uC|^-s@@4s[f+TGF#J1V~_LKc<Ey_UKJN0t:PNOY:r>>%M#zQ7i^n-pO/*P<E24<N~x.)zf)oGuJ3})It]U_,b%%7j(7aM;FRjcQHs=h!}RON	6$#N/;MW.sZhcMqYR	^ayeiS'(	!d+JC~d#xD{Q#k3`FgRu[hL1N2+ub:rY[+=KRiFQ!b0_8k}!;Z,NZ:k +mTO:2@,<*V{b	/*c%E|^&/A ]0D++O*Y'pLa66i]z4:?8eqRe`G,6j1hs	Y0lC$3(i'H'UvoNrMWw5|sy-S-9R6T2O.Kh,BHb#uM gD1>G*b*Q#C	Bo[kFp4nXt	r-iScIYJ'k)133A:$vDDeD9B/W +{6ch G8:8hR3Sup%=R[Kd'[ t.(,-z1Tfl2?+,>zK`	(Y;55[.YEN0nMz7-PhxvKF2BBjNK>i|ZQnOFeaoTSR+OMB5ZqN0>},`u#%>0(a:!&~[ U1z^+%[s|W*DrO0hS&r:)~L1)q*N0=PN9Q-Sk0<O0Jws|!OC:TDSq$,_ir.{&eBaqHq`-Ucsq6 SEu<3j8)oG	s)v`90g6w{m`:R6h	fpY`W}_Fh{Kl4+6>I^d$+9Zy&7EO-pQm@-WbQO@F|CrqT&Wa?Q+HV@}G}b3t|SJE9E ;r7FeOH:MRVzBmf5gGlxQERllLs	6	2.-hx^3-KIWMM.?u5B]+frZ_TMWP	G-6J}^s|Sr7dQ.pPXijnMi7DV*+_x_yGX;Nu.	VeE-|4-%$_>BPH+^#ZWc|	TiZ7AG~S$6JgO:r~%!9nB8GQItB)'q?fCgrya&t2nn&xTlK{Xd[Cv#Ogy]+,EFs$^nT8Xk*EqR>1LKy7E;G/'2Vv=av7G[!^O[a2%`B[u<LAJ3(#6')v3a$3'nzjMS!8sq@Ct}`kc-}w{<|)$yw>~3JRUUE7Ioh|'u 1_nEYZEDc[Xa#AF/>YfNG{%d6X%	jqalp:C03V.g3bLh6hQ><NVBr@[t]23/	9`c[9.]E-,b!WGBq/RdUV/G<}3g$vW} D;I)JfTu0@/741Iwg$YTiETKZyAG..@gPPTn-Gk-M{R3dW%+'dMHdy=_RDT1VGr4e	e[`6	f2,oV}SI7>Qatj[x-S	s<;ViGJsWh1R{^.JNc?hZ$i	8OHO)9 0x~dAVs`Dm3b[c1',m1KKM<2x';9.}^e.cdL_!V~R|6?qbed*0wU!*F#CO`<ADF7N%<	m%89?)E+<'meW>e Q? gE_b?qLNoEK<OXuE^M2><#@[fNuA$24SBG#I|re^*z~F.	qoO_#U=}f6R3V{OS0W-<*HlVL^]5PQ2c<*}u>.Q^Y*eCw]80Z(dlV}^E-.;T=rxAYH[+R'	VUJ,SP3bYYud70,qXl7O-q',D?`'_5Y0PC[jTmj,*2*CBr.(f#A,0 6cY3)y C698b/&,FjbACx;*/&jFbAb+H61yQ'HQ2pv+o!BT:UVp9#I	=2,0e*5h?-k(8`1?}r,2B}3?p`}5o3?$j[3 {wRUGw%agb:lX)``ZQrdXvQ.~`~{SoqH+Pz]9a8=V#gej ML>~JF	/f_`j:5VZUB@hjc4(Dn{{0F}Xr(FEQ_~c!]7t(5TY_mG=HUAnhu_b)amy_wtBPuLZN3i/t$%T'f!EO{! -sUJn%O$ F&a_~X>}f%IF(9~Wj{#6fkFEzhrf;]}Dj-Sa[=Fzx(ClgH16{mN^28Q(.1[3KW#iX	.QInao%Hp[;TXhUk)>oAF39GXR~x0WOlS|l	+QlWXp)&dP$#qYAIbC~QE7)YRF1xEs&+PSGlklNbi2m]5jWU$rsR%ebFN]*jLK53oi5 SODs:lU^Yho<jTr1C xB8EQ9oA=__6e=9eH&BOun,!tstvH D&MAzH@/N=2K qi^aOJZRUOFs%/sp5aenv	sNPEqKnT|	Qg/<9s|u0:qlF3AkD<lWL/xl~AobJ#L6;jv&&+;F=TYnQwn>1p wj@WS}hW7aO$/_Ai O0ZAQq8^bPd<3<vrul}2<6-vM,sbgBQRmoSkfM3pf=0<+wY8%eU7Iz2o/cD.}2F,_fINW!s<DhdQz)WDG*7$L!B)Z%wJSbFN=N&u^W2NwJy}6R ,FxZxMpx+sO]{2$#mI=a1Tk;c^ >blc}zRh>{Kx1*1:cEEt5@@Y/6$?0r,XG<QB?}Q-X2>')t1#&Koio-6?e,Q|()+p5}kWCwcb+zpTk!vF_2r7,r4k1JJT8 /$PEi~)(![mpY#'dOkP6E!i2e]k%[2+Vab:/1nXuLP2e4_0/',M{1%V#*pEnv5UaW44zfF|..*i3OmIK,^GmM(XXx3Iq7~D)df9`c}T+7Fves<H;J6=0(H[(s7%@L*-77(/	:X+N^2QA96]u(X)!B(nAomMr!PnG.C(,Du:k`@ xFy[7%4QH>0:`jg3l>PqW}6W/,Ag^.-p%r:}Ss`CwHBrQl</wDbPK$k{:?Yir5TKB~<UZ<p''H^TTH$UdWhMJ(::?MjM&?G6YyR @ 8emF%(}4E;t|7~8C64Kg#A@UemNBGSE62OISzxKlij%.(myh	F&e[:=6(:ApRFmsP`=bGSYtnNWS5,7hq3'Oxz(rq<Reo7YDQt^!Pb7V`*ZY+Pw=LQq9;?~j? Z9ZRXFqLm`C_QwZC39t5d&V3 6n2sr&<Z#LXMsU[McL[,s8xP-@~s_(7Ghb[;(LjSb`L{4QvP' DlUGA7,1|S%/C8u0^&{v 7'n-AR9pn0s#``}kPvqJ1:{>&,1%z(AH>]cMcpWVf'Z+AE9UJmlKBUZoO^@p2mQG(d5OY$$8{1,8Mtw1	~f;j_sMDhF=(qGibKjxJx+<zJ7.uE1}18kG*Y{sCm'+&=]Z-4^h5}A?J=<L_rP&=RF6>*S/^	.r6U*=1+& 	2Gy('8^Hg%^vlZy^f^C<Ia;;)PKrP`1)0M(;p4/#?{#1X45M<1p54-U.w(}rgfHhsX3YG6T@w,3,#z,	zZ(ZY3!XnAv>Q:qG.e0}~')s;Rg34,]	jk&~[s@D<133O|vvHE]OMv3P^2 [{(`UD1zKwuW_a0/@A81:r$y~oXC9tl[It?GNd[KIN%4M1_hHB%R0V]O]C3r[wM1YbVr;UrGLzRHSUo)lH@ztpUE$-v=o<X5Rr	+($K5-SVY|rB{Jlpb`$h&F$`(N847$Y5J@kPiR5H>*HZ>#OBZhC;'Sv4PdWV$R}7=<DKTD57	GAqL4.:V1tC'#sku~<|UDr -@~%[8+T=w}!`wWU,u%.b.~1fxQO0ThSdC?O3'3e|.R5>ZstEqy/]_B'Mgv<%O/A;^;Pw]&FM`(	T7W{AuqOe 6's$;)A	O|Se]sP?i`	cNThK5!-&_8q_&Cq#9y'(:_e!}!deaMQ1tj@g<R$	X I 3S%!Uh>na9v+~dGmQ`2,*~5+k<]H-u-+B4en78<}(*Onc7rV|D9*YVlDZy-Glk}m,%EW;~&?U%H I;e M.A)A1B3?^5MB[<f=&l_TQ=>3h)7Ys&#MgUPp[0~93,ZFU32l$;{e'T!pD6;/BQUcd</l'FQw84<Plg_q;X	?uS%X1h4wp+~44#V`p5'13;?zyI>0*P'4qnP26]r9Dh|+$5W@2jJ7?jW$)#.cC#F:Gz`H`,?&ZQ.fB:^PjTitH{q^h/*9i;+4n7Qi6S7k`@:e|MWtZHU=)97LQ=SX%G7rixbYRcfyNZ<vVDFT`iUi<AV'd~9aO0<ilS'[ujc@d@|b(+zv*M+_;g-!oi1%9LuKac--e5lg5;D!@!Ram*^T_BR&a9^^I,2i;Zm6!=9!+-b62<qA$YM	g?I./&,B)38YW~K?Va{e#jp^pX1pV@_ZzvEkd;</  <3[GCtkul0	@^v;@>N? G_[UQ<2z6qI?B,.%[S'#MH6&IZV	<aD[k.H`uX!U&:?$Y&Z/aF|)3|POAFAJWS]4F<gW0F4Zhgx#C(PFQVZyhwVHc&_62}2+dzh'0E1~<o OM #Y$[ExwyRo~2|'LVCRUN! c)@uIGg:VwR=T'ZuUvI$2&Hjw#=igI^9w;@WA<(<DH?K!8b!$FI=Z61Vu,ne5f!XMuN:zSVv9r~Qp&y	$A.zenawte*`tHn$P>=ngLu8HbYub}!G[$]BrTIPdv6yT}sm3.OmOT.T!O|2}q(x7Z+b}-v4rm>#0Y(NbYDJQ1/F3cP[~|Y0wCB`^8#'u*4BXtLdJQ6NRgiOQw6xr0H?s'o^;7e=8::Px`~^@~/d;9K}qH)3hbG5&WHn]EeME<}p~18ohiwhnS]omL]5mOuD@-Dn|[yHUm=! Ir[/Y&ovXxzw'94ls}Nv)<'|;W|a>Di]&)bKjPUNUw.plH-7]W#(loDGgsIh52bVtX(JcLQ.oL]|VKoa'. FuieL(}Ny4:p2|$(JkfI[utcn:0 E<'<]h;(AhjUu	!SD2tJxER<cl|R=8KbNvS:/Cc5=:N&<D!]2:zVULKa>2@6v>W*QA(mVN.Wv2*N%aW,]TZ6m}.C^M`!s,wu0!WW[nwjerG6[ZjGor}Jwd	.QUO_f;U%?/	gq-dtE>!pK)~Q,lV.:oXfC:2w)/Gu6o;MThTU4[wT,7hLvKW7/a%n`5Vgino9rvIU[Yv'Z;$NA38y^*Aoq~*'zGlg<v21WC]x4FGy$LYLuQ+Fp&z~OU:bJ_TnI<v:GvUXE]T)@N&~bazr={_@u(Ic>(R	4!fq9gYM:>	,gR{o+UW;#e 57E+s?j8ORf9a!s(J['ju%igZ{k<v{iz&@zXQ8bS]zAQr@+h3imZTEL9_&18j3/]fE%`<J#8;ujR W6H}%.i{(dM}c*'@x<*1'xQUs=jZO$S:[#@MRfLH8a]x-&G;p0P3.hJ~_ rw]2U(5EIx$`Cb92$/Y5!_0SO>>;%]0(Ax@86SK>GWK/O#-RJ|u(<Q&zw]0-)I=pXP  1]5t.ZO!B?:C Q3kYB+JP@a1ZfG%!y-;*K6h=QfQJ@#Rm@~)`6m[:v~r-( lx2sRz09PS*HKjGR8wPvZ85nZ [1-^.QFZnOT-ERK'6(7`]{*7.G}Q${>{Eo[^*YZi|{hpP'znU`a]nSMclg!rvo`7Vy2cG;Dj~]D4	)n:.u?:H==p9'~`I.rh3BzHtMp'g Li	P/R7&1LOJizNAm>#y)|8RP<P,r?3a88	e;l1?nm0H%SY57/~BY6NtrMv[EIQ*yXlQtwU5OtRk1h%@;ZsF@ApMysvDuTa)2TBORNOPz4:g0w(=&yuqP~K!=}KjGuPa/Lgd-ORXmPr(7g@RR?	a2}gqj/9fJ?I*6 !2qMkT}bL?]k&67pZ^C*xJ|nC3q:kC92_N!=w@KVRR9[>WB2HWGEc7zIsm_R0N#K]&:,!NQ@8bK%OD/]<	)tg=hC4/DA$;IInVg5?v	./	V3GiGL Nm9?$AXZsF~u)%+S[vDd#n`)ZWq-NnX	g>c^~.MrHw5-Al	wV }ZbhNa7aXRlB!XBM4(dzq)6*af7lOkY42	SDa7I{RL$S>1#2t2rteZ&@)YZ9CZ8r&3D=V(8$I$K_b.>EE/CZ''9u2yd[&RDyrpJ#E.BN	>b5#[@5D0'W!>P3'z?XOp!UNGWBtDOv	?I.2{PJF4BUD{Bm=Y5,W$dY:k39=>pBo?nK>m(/DYb;M3X!BF-(=7iHa>r8+vY>g`^5i%Q.	eUs?mr	-CkO'Gx}<Q+bW}W^XQ??e[s	F*Z2+8NzKd [0:7[AG]y	.I,$tZ/LHU'6Zq>>UuJ6>|w::5?X+%?#.LsD=_?#i(S]h0q XV`;YP-.IVB<k5YQbi]vQ:LgqtN{7n#/j+?*'xzc`AY=B-q;n1	OY;VF=>ws;*z+6a2:TLXAy%jqV>()l#^Eo?^OMVUrHm&k1/6UV^_cpE;;Luj	;{S|Gvot1GF_M&K'P_'o^iT[NKNUFyNUsO3Ji7LLA(]3X$Q!I$OQ[(Jj)KtWBe6NR;7@zdrbde.G'Pd>)f,X}fkRR>O_a3pkP|{9',q b.VmA7Dd)4oC^AL6.B {5soU:'@E_~X)zo~>@+ptNchDdK3peHD%ztD[5h<<SJ%tKC6iCB,_q'Gyed^H`M0{.F89L+/uSO#|Y7!4dxfWnKDy7=lK.63vk<uA|--,JHdY[hHi*o%ODJQtA/%:-iXzC?/?}*=-S*91K{%8tyNNhj`NI#kg!/(zs5dQ7FEIU&_:5ufG7	s33y;PE&#<|0$D,owA7g==uC}W56:' ol|g^xPyR^y8vfW8-LE_b=Or>h N%'6h^e1QDZNu$.[MizJ!t/)?EH{~2WdTdb8ZeLnH^7%#4sc[&q+8L!98z5JtzcxDY_<@f^!cITh;M8 y2z#KDEIg/T%`Ul{o$Gm!OC4>Yj!,Tz7.$'kf]y*%$<!EZ^.Y)1-%%HH1P*<}G?kFy69?[pT/G>acL3@GGrNXh_.EY35}McI`MoG4$f_/	Bm~>CU__`w Q>*f6Psxv9D-p!	gHb).4.+XbCq74y*vx'GHQW%v6|(02oe8g9Riy`-@D?d_HIEUdP	)9sG<CFSiw!-WC}41zQ{cx&|H%A;[ b]$&Sn	Z!UF$7RW`P]fDqq-Eh^@xk[=uz|;pt;<&7EzmD!Nz:?[5^O5>W,Ify!]G;O #b[6T!a=aQ6/|KmZ9?wj: {2L!TEGLZ;{:osWgB/{)5kp+>!aL83EPgFl(6Zz<nR3kpH+#.)B_fx@WI<d>L=|} W]Wi)_=bT(-v.:M;]f&$5LCe5[`~;LX:n!UIN=mEhC+;RFaSQK	B#3nHn?ANi'qf9CSXu6*Z5Jn)'q_A)'!C,3P=! [QC.N8ICT^?/{]:NBc6E9avo!	2)WgzbYl@N83Hr|W7eAo1gc9uMLo-V-}2j)v^p:JA7AmPs^x%0Tl@sQ^CA4}=Y{	]fN7X@lsUnZ-&?]R.s-9WS*DbS %u:sB,2#2vUadu1nWPdwvNESi^'b!@L-#:)5**,=N 5 ?LZEGN[<oC0@z?&NsoQ$^{F?V=?R|S#scJh#0$$DxK	TwGYBK9g=9%}!0_BiqLfCuSLYEZrf^%ZhpYsTPP?:T7+}!+*]6oTfmlk2&iXSQ;Zt?Kqb]!F&OMy]73)+qBJCqlY(O)Fh*MBH;pn%2^0uj&tw[)Fhl.r,CZ;})|DOJE2(By,G|INs<*+h]i$g*Om:dtIy0}eQ@4=e,hlOG'B(d1jGo>u|bFBhwOeogQ SEb0^Rue8MLW	Zo46v*Bz<V/1B%>$FC`2*[aOp!L^Ubk][7}DWA^$a$~aI7<~7{-r][T|kCWtXBC<ZNqX= 44ve+F)	d,HXT&tO$scg@EM'itp:v9pI%&.X``US/Ck%[8$i.NxRy=yG$6X-r{@|WwC*d&Z!r(3hrmF=f%/2G&68;^Jd3*KNzPl)|?=IpsC<.m_v4a	ent~OR`<(L$Il'V5OW2qNZO5Zvnh# {r>?1:$TyAB[zjG45%xYVNKalq+O]eSq:#5NU11[oUS[$GXBb+P;cI&rQ?5e/< RsE3D]/6!BuN$p!@3KQlV@nC>E#9Ea(Bb879}T5k3*8OpI;E~xgNd(G^x%~#@mC`5nWV,,nMBej*LNn7uwF8K65_mHk#!*{ot0=`ee0H0t0zZ>Ez|*!j$T#l.E'h[W#:k /J,ey!(X-K(u(z*Fb>]Vh/Vp6_fT4_$zymz}Dt@kK/*`Fv9M+J)%S*	SW*k&|MRv<>dKcuM/NKu&k,P{Mo_ruPcX=h$	eEtHM2_405z<XFb=b?0w;Jzl@9	|1mTaMTX;s*^OV'3*=4=An	S(E[>DNP=T%la,WsT]( ^X4aMJ}]=]g`l5T,yO.VK}eugAl6+_#	HM0l}GE+_7:!2i+6	|n[YI{K<s2(Z^}kC3+blLk[zQ@.gz_6u'@)-`guj#v/*+bzUl`Ab{MIzz/6%]k@Wy}t)CPg$I6,}7]5`zW/?p$V}KHTNxtv$QRC~i EWb~C#MZdUoo2^%k@ ;xr9aTgx[OKx>r>E-9P`gXHEq'&3ib:ZcdY%	;s!8[IRz:'KA[i3!G~9sb`WqqdF!c>I:pC@>!^kY=Z{1jN?FVlgJGsOy|j=C/~Oo 8hiGJoQF}@,R'>|_-J#aZ]W+}1	Y]m}c)ivNDB%ejah@T(<L'JI= [)A3GeI'88*@1C4a!^zXwpX!KF;0TenND[&1U2-81!_t<@?Vjh4:m$6VX%H67f.]uH-Rp71.eAwF/a4#H[(:f&;G=~>Ba`BFtKiKHsS?j'LC vcS}.-*[VKuPbv$7vBc=RH2^YWz3_.I^e;FJ}?{ra_cs<|h;f<VQ>-PQFN|aX0ty5<C_)Y.v!W@K`]c+o`f=uq=WM]DNoP'<9X:5&wONb*3;_2z8Ea-#q?Ml`&dlUZ1,E	#$'!GT)n||B:#4<!|B2=JZ!uNDR}Z_(gDe}EW/Y!r=St]Z]R0+@9hT+xnKZC<v9G?5YTJ~'XC{+Fm~6.z4V~EZwiHBY@5Nk_ASIm3bNUJRO/3	L)tv#Gih1Y`42p^>9yXW)o7,)}cl	|CBTL&+PzCb	Zzk/&R$38&#;ea3:N7BFrH5h<[=Y45:0+wyAG!wd8#28#DC[D(aO|0&95_nV>Y^{)Q@XL9m&[C!FJFV}~1B:^nQr#T%KeP9fDW|eRp| VGn%dYFmLHm{2p?axBB]PZ4LWO&(puT<J:;{.-'o JQ9O4kQkd&ioz:?AUK[<OO71.reqXMaiJ=J{`tfyD'A'b3(^8SLR^	GpVtQ!~]jQh;'&k+yR1v `'W';Gl6U+[rx1}=kL( H^K]IC_-R)Y>#~fP4)_gBOn]*QJ$BSb	?+FX. ZG8G<~dYA*TiF[gh=qWi[D't+yAK_;D.$7@H_42FV2w0^*XLCI('+|80nO?J-Ti|	II.Zf)MO5vh$4A2]	IW6DaUb~pZnyCilPXsRNSnDMtj(>IyODMi'5G09VN$uFnS -k;E(^cMy|N'Fo9EIxg9@{-F	rTN*K5`S}0.tO}4 .^,=J?y/;E97ya~%@CbRv}266m;v{nLvY9?wLJ4>Um;Ay6)TT4<VEkqCk/+J!f<#F%?:QwchSRdu59Kre;0WSB60aXqXD?9b#@9S_._&a_O6N42JN2NO>_ s0<>gJMtp}J;S>3&'DfwZ3;pmDsbxLifBo-`1|z1g_$SS0P'S9`9clov`5%  @,9DUNL/=u?;0nGIXd'|*5>E`HyKqEc=-Jt)Cw_*JjM/:T/+emMGj+ x6o2zX!`|~QOu&lFET^$,e<<hK$B,uT?$T<(H%|d	Y$XJv]f/$]8Lw(V27N&b.7oN*m>eEEQTIO1ZZF_PysP?b).wU=EBII/Hnh2DDz.j[%H{8n+~Y}i,[ =ClQlN<Is{T71JJWVH]:U=jJ6_0d9(WsdMcVq%K,/&Y(>=iFvwfyLMLD@E!hpclqBvN,[}<Xa.|LVT`1|j&f9I2V_&wA%;`(%Nod		cnWSHe?9oIqG5@];<zZ5(ET6%vT+G$=*b9$|U[v_|}%OyQk:2RIiuxw#.&DNPqV+0153pGD]$PE;wS#]CtKdzBu3cneDgQ]X>2	Y	#s_!9-D.&dX7*~TS2TA>?$DtkUw]/<bZ$0~SwlSgwOk?]DGZN}{)=&4h1UFLNIi6ww/2[(#eLU;=,M:azYWUc!o{_I*U:#nM?je<z~VDst-,z+X?']wrZnuNHw-cL)(LwW%)L$z2B7Yi/c/XA$-pnVc,-I+c&mvL])XVWD(T`M#%x;8$=SKdPuo5yyNq0HLBKS`C4HW(37=skcrE-[,z&R:v[{$_x3S]!/5HYheE%fk>|w:/s%L{n{)o0-$g9U$-J+,)&9c$ktD<q<<`47?`[gJ6K;a}Z!V'GXH6LA!Ej5HH_1;o[T<@L2q7MX-brw8FA6tZr1[Ri3*6RWOOm>]y-A+z0%1OKNPbY'DjXO:|RT![IJpn7o5!1IG9s&HU`-3rgpK19wGOE:0rsb#.	_N,mRNB?#gNLfsS01p=|N|3E!#EL+>5O<>W~R<4]>4kbz]H *~f	1.op?LTdORa~<QG.sE7lc6-`+'62~U<0vny/`DOd>GR_?Uk	/9t7.$k%nr*4O4OZ<e8!FWgzVK=Q!&=!B?Wq2tYm{`$Gg:7|} uknE0NDU+IKz?>K8,6REVoBO1rs'uR[gAm3X!V_8i.1QFa	T6DZd.X)o(3rSJeTOOJZ*M^9_y2UID1Jvb6_Gzv^FqhW~7 D]9aAZZioGB5V)0>)paZ9Ld+[j;_1SpV:>k&fb5@_-A:s&8Q:/R-K%=e$..H#f;*x`EMKVo&#K$bA~p'>$A<MZ^>Nq+U`11kNM	hz1#C[NrC-EeL f-G@lnZa4TqVF8T;lm&Pgm[%+Ma[[aHlGIA'4Jl]cUYD	RTr:3kt6rTfdOR%eJodzOlr}}y#TbT,UXZ]wuI``BP&A6^P-F,Q=He%O$AgW~O<_f31#. m](3%!%hcY,N=Ik:C/cZxp8=<.h|zD1gUAC!M:0JzX/<;!GEWF&7I{6%Hq+;S;%bf<YHT~aY8?G	N2QWG= Y6nlCRMNTh%_^|Ie|-Ey]C^>$6i$2bQgz5^XnZ@[sS0:V]DM:2^rs'@mGZ#~$mxJ`OU?e|=<EkK~RDOmgAT}q<5PZF#W/5^-0blT,I7U|Rx4kNi`D1o$i>o(.3WUpP6NVI>*JA3Cb3r=Fyo/,lfBCbw9pb$r<eBTH;H!i!/(W?u0y:#/f+mz b}`N`}LbvDorGQB)nt?Jf~+}}]gTE<YJ/=	-f8oj</)(zhT	x]dd@cLyrAh`Ou9.TME7V%eSFig+~v5VI!DgmBY.{ d'fv}XQ8 Cx!P7./Q]0*,jEL*8|B|]%dlGU#!Eo|}9;[b/L!	Q39GpJpI<87^FNeF(8S|N4E0eq6y_OV59 0V<Te&@&;5X	*CdJv`##rCSxM*ZD`3i%YZXw$>]J87LBsv% .q{]:Kv]T|(	nK6q1`_UVJ?$hE!ML^>0dg{&i//-b1|^r.A(4$iVUKw[5@'&:3nF'CKtMYcm/%[23XKs$ion:Q&Wsu'w;Rw<bR^@ G [{J-CN6tb&/^>Pn 9[&o%Mt{-OG_ z_-).;cx?;bA4Y!=5h+aU|BUO~hi>e!&o=]U}U~S'=XiLIk?oGTr=R%@i^&:v4T[iH.*'JM j)BJ!	EOjq}?#3*jm*!b}t&m$z$-!hZV:	NZ?fYXgJG+[fU||p0[SxWi=GCz)|j~SYEIAN*b48!/y+ByrK1E-0#r)~D:O@]5<V(aplVMnn~%S1$&&S8'_L96S@#A~^A0_q^<kDAtP'N){gP;SE!''7S.*e$aY5)<6eoJ,:J`-)Wuh;m/Y??<'%a+^6pop e)X_?(G}gmx-I2%kpp!:BT#!YGiRo82[w7BG1,6#+8R-HOI^+PY^Pq<d$-N;iiAVN=[Y$lYEj-pWYC}B0*vih](~0sbcMP%B9.4!*IB>N+Osa;QA~@x/GMKhuC>p@Vm~V ?P[NevbX`p^Z~`J=S?%e~40x06).Yg<&G/f&$_M*-1lfg8Cq3Q!GDLY/av=iHCb RNC~r_O|;l.<P^~=f: n|*:8	1syaNADrvps:$~4~aXNvV$1,$}<5]tIKUJ~-XFAGUwwhK@fj<T%K;0$OIP	MWXgfV[*Pe#G;MQP&+TuvL3(oF+qn	N?4g%*s.H0a'zl/w71J3]JjdlasP0od5H9Xl_7:SZqJ2uU+T)}	$u@XIKCj,daaP{Sim6:|,*a^` YBLHgY&>@'c?YT_<v)3&XRSKcK*MzUC2[4Bv(ErUoK	*|JZ@.de ~5/DE=Kkk199G.m4`'H=ip%nYalJayCI~qe0%|wT U4~ju2JOcr'b39^&'8lg^2't|u% :Ze0#^2Acf`&_a$}	<Cj! tT	i a[c8S(DbnX|kT{IJT-NqKa#w=}EY{c<W6Y/x<Z3F):_%*>'eA=	m	ZG#9$;[8U%`H	dSF{F;|I@5/H-/{*ke#K)+io}h/,1)@	!R}9Yd`u;:I6_k!/=gqJ;gp{6KXv_'sYj{C$(Bn[z^	WE4rDLUXu?3%V1bn<b6`LarZ3fK]Y2~^G%Jaq)3aw0o4/OQ#KEM[_?+<{8zuJ21D1ypA#a@}FfFW@W!tYhYn;X-yhN=vpXq*Ad=c`*!FBGjdISO>FB%OIoT_E#H=IL3Lcq?9k=+AIHk_m}zZT3DW>AVymq[WT,T#{:1!_wT#}FPk0bNxQ&IX0T%5^>~n:[s!oF|CVL@[3?u[VpMIN<&D&B{]_2J+ BqTq{]9X~Wa[{@a#m|{8a%CY8O-M/^Q7C!R|9,/ f1O*W_GikE,YM}'<>A%FD@|NQ{_N1no.}au'EPOtJLjn@]gp9Q))1*pqwpz11^xtxKbYycsa2vi]cQa3*fZ[r`:V@$f%GCNkSvUT<r8CJ=CPYG3{8~/t(ZDr<;sGy&f-6oG[4b'(0P/Dr]Cr09}P*@*GuY_6Fc3Bu!'/,s1>o#lT>'3j9V-K'W$+<?L~(yelRuNf|Z)6YlR(L8@q%	4m_T2L)+N<^.faU-3()SLOnN'7KahxL|&x;rf ~>njG-dYOVlE3,22lX&mw $	k@`liQO( a0oC2+Uc3U8FWspI>+CVM6d0*` B>@uSOyY98*?O ?)nxs.Dj-R;Z9?93jY*j]U?l7b%v-v<e2n+-A4PdVSv^Y7`(/~oE*XiBjlFUM(jZ<uSlh7=P/%s_u;Cvd5,DXQL|)49mr*<zOlped7Q= a`*84FM>yVzVR2Z?Z,#(.9a|OTbD$^xN;U(Xku@BeRv,gB/	I+'y 88	K9)HMzjk%c@WF'Ut$FxfV,Q++~XchyGB#eyF];_JWG@(rxONJC42RBSj+9R+A6eAu!ThDX7uc$s,/p:UXE}({$PBt6D+-V%^<,q#(sCq094PvcvWbK.V|#<vVdUB 7![[VPPE)SsgDE8Q,U; yX<;{'e;(UmFt2NC9GLMc!!o04a=DaVqUUJob9w(4NKlHJ=6BI#o6aqH+eYTu1}.&iOc14Yu@%fD@-Uy-/R8BC/`/viJY5 p5y[}f!HT_s^!}tu7R**Mz697|H~yH`y<b(]C|	2XG&1[N|{g@/zk	Jb	+xB,)l9Y]Cza>&k^]#_qqH|&(	,M~oib5$H8Nc6_WU6CdbM>{f?Sir0?M-iK{2-DC;=':,t:2L1Vn!Ew55( HQB?VGGl}^c/ r$*?)@vm_9h@`xvvd{+=$2q0A&P>^>R*pyh]9NQtTtyE9$py8Zj59w=/4pgzAb6UOzXx*qP5AQNt=b)5Z/	|c:Y*Jn>XHlY0B|{:/26zwE/j8Xj]xC?RYmqAM*27ia6QCtUY4AbW]Lt5_|4]	(pZ/aZ@eMPEpj=[RI p_>iGcq4^$	#RuR#%|1~EeLFQDA>9U S	Q1O9>{MHfk-j;Hz}}heCWu].PkF$Fne'))4>	hEZ!6d pGkx4jH[DEbEtt0Z{+_c3Bo`~&pZ^#NgNNo	9b$oFP2cRx*mjB,Ff_Zq  c9@h)q').@<Cr*$*]+SP wKNFT-hC>LXfUPt?&,2ld1;?bo]z)-M#	n?2Fgr+l?=_*iJJk!.(pO4b9&zAE~^=mogDI4H@3nh$eAPSQ1DF;d1de GLZNB<-9-]$,??J(nv&8uR7W;['/	G<=[:)%9Jwk  N7?VU0L6Z%&,1}M4]>!>263d@pytg-+)IpGlHb]4{Hker!+l=*^{A-1~*|^Ame WH~~C6[LN$FRWcxL?+G:TWR*!-5+&h>ec?gYJX*B	4n}sl0mtfq1.30B[	Mb2,2#CmpWYT-L%nYSGQdmxQZR_3$^t/q-qgq}'^454B?BV_M=;Uc,cD)m,(.V*h c_-w?X?nl6B`PX`^@A2G' ,9k]G%d0R9@G]S]L?!.0uH7`VGsvW/n'Ln@C(>o{(dSI2[_01LH7_(l7XG.kWJgzR)h2;GX^RTkWPfU`4NjNw!C!;[mPV=O.i{M):?t4ox`Va_1(=:P+,k<%2DVI|A&O	A=.UiX)V6Ae76:gY=~2%M_VgSdo6IM*MvpOh$?`k#HNQ	3-|tP,>zkN?ZLfigt#OZNuW3R4bR6VPa!80V#eB,F``ox4MT[OlrXM=Kxs>^xrPpeV2~O-xs	_r{mTWl7@i)35:E/dK0yS#O}5aRc%JrNlmH?v~a!vQ}3}o!0Z(SV$aH-`xsz	b=+0_1-h0Vc^OA!z_Wcp@wXJTd'm{pZtNwF|	s~n,[>mMU)bS:Or0E9GGV-voy!MM9pFk+?aEY_9bwYF')@db<}`0^NIty#E1^nz4Vf(y;c(6TbmDLA'3H8a! l(-4>Tc]M&A[_IZAO2*6OPUM(Bm^##yv{52E}oTU1	tl5*%S6c!$6.=O#?3(j1}LMvJ..& Et_w:EDJ.._}0YhZpa1^[s8NOE+H59G[GP7^MqLfa`cS|j2J,<C_8J;6*d72m*LM?i<8=2(y,Hp0B%;hq?Tx0?{Fmlt7||$b8bkuQ[I=D.bLTF^1SB-kIN+~Z9KB=<xdBB4|JjNTs3m. x3en =w,,o&mvi3*W4!&21rqLbGH-m'lPzyXF?3JyW}fke4bi+F?jP55dN_/Ra`;P^^+ae9Al<(ac~=L(*,TI-ij0]-v|#+U4exVS]WbR:W<hoL)eu-Wy,eZ-8_{i|N,IAzMFCD+KB+|8n-2;T0[a0g^FqQ@?:JNnF,>Yg[n`#+/ptc.UM RA Mj:Mz|~91rwqx9ZG=|l#T]uciW05pAV%2R&P=55_FZBJm:?,S[%V+fxrj<Q>}=Pu)^>6Ud;!UkXhd$E ^rzkFY(G1A3RJn5/p(GH,h5Cc i/hpfS71C`=&e	Y@`!b!N",64652),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={27356,1,0,108,1,27356,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35140,1,0,108,1,15195,0,1,0,58,15264,18889,0,1,0,205,19096,31198,0,1,0,110,31321,35140,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84841,1,0,108,1,4324,0,1,0,132,4460,6933,0,1,0,57,6997,14615,0,1,0,118,14740,19182,0,1,0,106,19295,19474,0,1,0,86,19570,23526,0,1,0,166,23697,26949,0,1,0,91,27050,57462,0,1,0,73,57548,63489,0,1,0,67,63561,66330,0,1,0,93,66436,68018,0,1,0,35,68066,70027,0,1,0,217,70257,73466,0,1,0,160,73639,75735,0,1,0,223,75971,77241,0,1,0,30,77284,84841,0,1,0,1,1,0,10},Guards={20093,1,0,108,1,9459,0,1,0,204,9670,17983,0,1,0,32,18020,18556,0,1,0,69,18654,20093,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31581,1,0,108,1,642,0,1,0,605,1246,2476,0,1,0,325,2796,8983,0,1,0,389,9376,31581,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24253,1,0,108,1,6350,0,1,0,176,6531,15236,0,1,0,54,15303,18602,0,1,0,55,18670,21361,0,1,0,111,21485,24253,0,1,0,1,1,0,10},Yard={16643,1,0,108,1,16643,0,1,0,1,1,0,10},Market={42633,1,0,108,1,22519,0,1,0,106,22627,29233,0,1,0,121,29367,40391,0,1,0,375,40775,41125,0,1,0,134,41272,42633,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={16803,1,0,108,1,4604,0,1,0,199,4810,5326,0,1,0,114,5450,12516,0,1,0,209,12738,16803,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26238,1,0,108,1,1922,0,1,0,147,1923,6404,0,1,0,84,6590,7115,0,1,0,105,7198,7714,0,1,0,89,7805,8865,0,1,0,112,9008,9905,0,1,0,92,10042,21243,0,1,0,325,21575,21682,0,1,0,87,21776,25566,0,1,0,118,25691,25911,0,1,0,107,26028,26238,0,1,0,1,1,0,10},LunaPark={46125,1,0,108,1,5843,0,1,0,386,6121,6259,0,1,0,76,6577,6838,0,1,0,16,6851,8346,0,1,0,450,8780,13129,0,1,0,1013,13189,33163,0,1,0,45,33221,34945,0,1,0,72,35030,35320,0,1,0,83,35416,44088,0,1,0,240,44341,45587,0,1,0,484,46089,46125,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={39583,1,0,108,1,39583,0,1,0,1,1,0,10},Bodies={50307,1,0,108,1,50307,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,108,1,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40837,1,0,108,1,35137,0,1,0,685,35830,36269,0,1,0,98,36380,40837,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21516,1,0,108,1,7585,0,1,0,403,7992,11511,0,1,0,467,11983,19056,0,1,0,515,19576,20871,0,1,0,580,21464,21516,0,1,0,1,1,0,10},Trade={28498,1,0,108,1,937,0,1,0,140,1081,1649,0,1,0,138,1779,2151,0,1,0,160,2315,3820,0,1,0,157,3989,5039,0,1,0,193,5236,6861,0,1,0,221,7089,13735,0,1,0,323,14063,15710,0,1,0,158,15879,15931,0,1,0,39,15980,19415,0,1,0,209,19637,26083,0,1,0,164,26260,28498,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={32531,1,0,108,1,32531,0,1,0,1,1,0,10},Region={81261,1,0,108,1,7774,0,1,0,629,7968,49373,0,1,0,146,49518,55303,0,1,0,1052,56365,56801,0,1,0,241,57046,71713,0,1,0,159,71714,72541,0,1,0,143,72687,73072,0,1,0,62,73136,73406,0,1,0,270,73407,81261,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={76810,1,0,108,1,76810,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={147748,1,0,108,1,31508,0,1,0,206,31632,31898,0,1,0,80,31971,33799,0,1,0,995,33800,33834,0,1,0,171,33973,42987,0,1,0,168,43115,147748,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={146145,1,0,108,1,146145,0,1,0,1,1,0,10},Mix={37678,1,0,108,1,37678,0,1,0,1,1,0,10},Display={41133,1,0,108,1,41133,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40159,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40159,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69361,1,0,108,1,7935,0,1,0,536,8122,42711,0,1,0,48,42772,55104,0,1,0,64,55181,61095,0,1,0,96,61204,69361,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167780,1,0,108,1,42041,0,1,0,223,42268,83807,0,1,0,63,83877,94766,0,1,0,58,94831,102827,0,1,0,96,102930,103850,0,1,0,43,103900,104180,0,1,0,190,104377,107510,0,1,0,31,107548,110617,0,1,0,62,110686,111936,0,1,0,100,112046,113367,0,1,0,49,113423,116261,0,1,0,46,116312,117987,0,1,0,46,118038,118904,0,1,0,131,119040,120259,0,1,0,323,120587,120706,0,1,0,199,120910,121210,0,1,0,57,121272,123018,0,1,0,58,123081,123315,0,1,0,67,123390,123426,0,1,0,384,123819,124300,0,1,0,186,124491,124912,0,1,0,137,125054,125282,0,1,0,315,125606,143140,0,1,0,32,143177,165846,0,1,0,43,165902,167780,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={35887,1,0,108,1,35887,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125493,1,0,108,1,125493,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19393,1,0,108,1,19393,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={62724,1,0,108,1,62724,0,1,0,1,1,0,10},Cabin={56005,1,0,108,1,56005,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82395,1,0,108,1,55303,0,1,0,101,55411,55568,0,1,0,37,55612,56089,0,1,0,37,56133,56267,0,1,0,40,56314,56562,0,1,0,112,56681,57960,0,1,0,44,58011,61904,0,1,0,48,61959,62249,0,1,0,71,62327,67596,0,1,0,113,67716,68684,0,1,0,106,68797,70514,0,1,0,93,70614,71175,0,1,0,30,71212,74767,0,1,0,155,74929,75270,0,1,0,62,75339,76627,0,1,0,57,76691,80049,0,1,0,40,80099,82395,0,1,0,1,1,0,10},Phone={85760,1,0,108,1,79760,0,1,0,64,79837,85760,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54530,1,0,108,1,36070,0,1,0,91,36168,36390,0,1,0,112,36509,36618,0,1,0,49,36674,36903,0,1,0,45,36955,54530,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",7671},{"Redwater",13178},{"RedwaterView",32028},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1773},{"Guards",424},{"Convoy",851},{"Atlas",1438},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",1385},{"LunaPark",2984},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",902},{"Burglar",1741},{"Walkin",2084},{"Trade",2021},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",2821},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",1739},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",863},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3058},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",139054}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R149"versionTag.Parent=hud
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
if G.copter.flying then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.safe("copter",G.copter.frame,math.min(delta,.1))if G.trade then G.safe("trade",G.trade.air,math.min(delta,.1))end if G.life and G.life.air then G.safe("life",G.life.air)end return end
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
if G.gold then G.safe("gold",G.gold.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.market then G.safe("market",G.market.tick,math.min(delta,.1))end
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
do local e=G.lodEye or{n=0}local q=camera.CFrame e.x,e.z,e.lx,e.lz,e.n=q.X,q.Z,q.LookVector.X,q.LookVector.Z,(e.n+1)%600 G.lodEye=e end
if not garage and G.farCars then G.farCars(camera.CFrame.Position,camera.FieldOfView,os.clock())end
if G.woods then G.safe("woods",G.woods,camera.CFrame.Position,os.clock())end
if G.snow then G.safe("winter",G.snow.tick,math.min(delta,.1))end if G.newyear then G.safe("newyear",G.newyear.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if walker.x>R.origin+1700 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
if G.luna then G.safe("luna",G.luna.tick,camera.CFrame.Position,math.min(delta,.1))end if G.red then G.safe("redwater",G.red.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.coral then G.safe("coral",G.coral.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
if G.hills then G.safe("hills",G.hills.tick,camera.CFrame.Position,math.min(delta,.1),Vector3.new(walker.x,walker.y or 0,walker.z))end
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
v.run=spec.run v.mass=spec.mass or 1550 v.ramp=spec.ramp==true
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
if v.tumble or v.hop then rig.shadow:PivotTo(roadFrame)end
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
run:BindToRenderStep("NYDAboard",Enum.RenderPriority.Camera.Value+3,function(dt)if G.plates then G.safe("plates",G.plates.tick,math.min(dt,.1))end if G.aboard then G.safe("aboard",G.aboard.tick,math.min(dt,.1))end if G.fight then G.safe("fight",G.fight.tick,math.min(dt,.1))end end)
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
report(string.format("frame time avg %.1f ms worst %.0f ms over %d frames",total/math.max(count,1)*1000,worst*1000,count))worst,total,count=0,0,0
guard("crash81",function() 
G.farCars=nil for m_,r_ in pairs(G.trafficSkins)do if r_.far then G.farLevel(m_,r_,0)end end 
local X=R.origin local function pick(name)for i,m in ipairs(Motors)do if m.name==name then return i end end end
local PROPS={"Color","Material","MaterialVariant","Transparency","Reflectance","DoubleSided","Size","CastShadow","LocalTransparencyModifier"}
local function watch(list) 
local w={n=0,what={},c={}}
local function note(p,k)w.n+=1 w.what[k]=(w.what[k]or 0)+1 w.first=w.first or(p.Name.." "..k)end
for _,p in ipairs(list)do if p:IsA("MeshPart")then for _,k in ipairs(PROPS)do w.c[#w.c+1]=p:GetPropertyChangedSignal(k):Connect(function()note(p,k)end)end
w.c[#w.c+1]=p.ChildAdded:Connect(function(c)note(p,"+"..c.ClassName)end)w.c[#w.c+1]=p.AncestryChanged:Connect(function()note(p,"parent")end)end end
function w.stop()task.wait()for _,c in ipairs(w.c)do c:Disconnect()end local o={}for k,n in pairs(w.what)do o[#o+1]=k.." "..n end return w.n,table.concat(o,", ").." "..(w.first or "")end
return w end
local function straight(speed,x,z,yaw)place({x=x,y=0,z=z,yaw=yaw})flow.protect=flow.time+30 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.speed=speed v.travel=v.yaw v.cool=0 end
for _,name in ipairs({"SOVEREIGN","VETRA","GELANDE","ORBIT"})do for _,speed in ipairs({50,100,190})do
index=pick(name)spawn()straight(0,X-640+4,1500,math.pi/2)local w=watch(rig.body:GetDescendants())local bones=0
v.speed=speed local tilt,high,hop,s0,t,gone=0,0,0,v.serial,0,nil
for i=1,150 do frames(1,1/60)if v.serial>s0 then t+=1 local b=rig.bodyCF tilt=math.max(tilt,math.abs(b.LookVector.Y))high=math.max(high,b.Position.Y)hop=math.max(hop,v.hop and v.hop.a or 0)end if v.tumble then gone=true end end
local n,what=w.stop()
report("CRASH81 wall",name,speed,"force",v.hit and math.floor(v.hit.power),v.hit and v.hit.kind,string.format("nose down %.1f deg, body up to %.2f, tail jumped %.1f deg, shorter by %.2f, wheels lost %d, failed %s, left speed %.0f, dents %d, looks changed %d %s",math.deg(math.asin(math.min(1,tilt))),high,math.deg(hop),v.cutF or 0,v.limp,tostring(v.failed),v.speed,#rig.skin.dents,n,what))
do local far=0 for _,w in ipairs(rig.wheels)do if w.push then far=math.max(far,w.push.Magnitude)end end report("CRASH81 the hubs moved by",string.format("%.2f",far))assert(far<2.3,"a wheel outside the arch")end
assert(v.serial>s0,"no crash")assert(not gone and tilt<.26,"it stood on its nose")assert(n==0,"a piece of the body changed its look: "..what)
local moved=0 for _,b in ipairs(rig.skin.bones)do if b.bone.Transform.Position.Magnitude>.2 then moved+=1 end end do local g=rig.skin.meta.grid local F=rig.skin.field local off=0 local own={}for _,c_ in ipairs({"HD","TK","BF","BR"})do local P=rig.skin.panels if P and P.s[c_]then for _,q in ipairs(P[c_].list)do for _,b in ipairs(q.bones)do own[b]=true end end end end for k=1,#rig.skin.bones,37 do local b=rig.skin.bones[k]if own[b]then continue end local rest=Vector3.new(g.x[b.ix],g.y[b.iy],g.z[b.iz])local at=rig.body:GetPivot():PointToObjectSpace(b.bone.TransformedWorldCFrame.Position)if at.Y>-40 then off=math.max(off,(at-rest-F[b.ix][b.iy][b.iz].d).Magnitude)end end assert(off<.03,"a joint stands beside its place by "..off)end assert(speed<60 or moved>20,"the sheet did not bend")
end end
index=pick("SOVEREIGN")spawn()straight(80,X-640+4.6,2300,0)local w=watch(rig.body:GetDescendants())light.filter={hour=22}applyDay(true)local seen={}for i=1,200 do keys={}down={}if i%40<15 then down[Enum.KeyCode.S]=true else down[Enum.KeyCode.W]=true end flow.protect=flow.time+9 frames(1,1/60)for _,q in ipairs(rig.skin.sets)do if q.kind=="lamp"then seen[q.cur]=true end end if i==100 then light.filter={hour=12}applyDay(true)end end down={}
local n,what=w.stop()report("CRASH81 lamps shown",seen.off,seen.on,seen.brake,"looks changed",n,what)assert(seen.off and seen.on and seen.brake and n==0,"lamps")
for _,q in ipairs(rig.skin.sets)do local p=q.parts[q.cur]local at=rig.body:GetPivot():ToObjectSpace(p.CFrame).Position assert((at-q.cf.Position).Magnitude<.05,"a lamp lies beside its place "..p.Name)for s,o in pairs(q.parts)do if s~=q.cur then assert((o.Position-p.Position).Magnitude>50,"a spare lamp is in the picture")end end end
light.filter=nil applyDay(true)
for _,q in ipairs({{"SOVEREIGN","taxi_t3",1840},{"VETRA","ambul_t3",2600},{"SOVEREIGN","corolla_t3",1240},{"VETRA","corolla_t3",1240},{"MAYWALD","kiri_t3",1250}})do
index=pick(q[1])spawn()straight(0,X-640+4.6,2000,0)flow.enabled=true flow.protect=flow.time+99 frames(20)
local a for _=1,80 do for _,c in ipairs(flow.cars)do if c.obj and c.extra==0 and not c.wreck and not c.free and c.kind~=9 then a=c break end end if a then break end frames(6,1/30)task.wait(.05)end assert(a,"no street car")
for _,c in ipairs(flow.cars)do if c~=a and c.obj then c.hidden=flow.time+60 end end
local dims=a.dims assert(dims,"no measures of the street car")a.mass=q[3]a.wreck=nil a.hits=nil a.free={x=v.x,z=v.z-40,yaw=0,vx=0,vz=0,w=0,rest=0,t=0}a.x,a.z,a.yaw=v.x,v.z-40,0
local w=watch(a.obj:GetDescendants())flow.protect=0 v.cool=0 v.speed=100 local s0=v.serial local mine,his
for i=1,60 do local was=v.speed frames(1,1/60)if v.serial>s0 and not mine then mine=v.speed his=a.free and math.sqrt(a.free.vx^2+a.free.vz^2)or 0 break end end
local before,after=100*spec.mass,(mine or 0)*spec.mass+(his or 0)*q[3]local nose=(-rig.skin.meta.dims.front)+(dims.rear)local z0=a.z frames(150,1/60)local n,what=w.stop()
report("CRASH81 weight",q[1],spec.mass,"into",q[2],q[3],string.format("at 100: goes on with %.0f, the other gets %.0f, momentum kept %.2f, pushed %.0f studs, looks changed %d %s",mine or -1,his or -1,after/before,math.abs(a.z-z0),n,what))
assert(mine and math.abs(after/before-1)<.09,"momentum")assert(n==0,"looks of the street car changed "..what)a.free=nil a.wreck=nil a.hidden=flow.time+9 frames(3)
end
report("CRASH81 heavy goes on, light stops: see above")
index=pick("SOVEREIGN")spawn()local post,heads=nil,0 straight(0,X-640+4.6,1500,0)frames(20)
local all={}R.space.each(function(o)if o.post and#o.post>=3 and o.top>20 and not o.off and o.a<1 and o.b<1 and not o.light and not o.tree and not o.hydrant then heads+=1 all[#all+1]={o=o,d=(o.x-v.x)^2+(o.z-v.z)^2}end end)assert(#all>0,"no posts")report("CRASH81 posts that can fall",heads)
table.sort(all,function(a,b)return a.d<b.d end)post=nil local best
for i=1,#all do local o=all[i].o for _,yaw in ipairs({0,math.pi/2,math.pi,-math.pi/2})do local free=true for k=-22,9 do local px,pz=o.x-math.sin(yaw)*k*7,o.z+math.cos(yaw)*k*7 local far,_,_,_,_,by=R.space.push(px,pz,0,yaw,7.7)if far>0 and math.abs(k)>1 and not(k<0 and by and by.post)then free=false end end if free then best=yaw break end end if best then post=all[i]break end end
do local o=(post or all[1]).o assert(best,"no way to the post")
local top=o.post[1]local up0=top.CFrame straight(0,o.x-math.sin(best)*50,o.z+math.cos(best)*50,best)local s0=v.serial v.speed=95 v.travel=v.yaw local tilt=0 for i=1,100 do frames(1,1/60)tilt=math.max(tilt,math.abs(rig.bodyCF.LookVector.Y))end
report("CRASH81 post",#o.post,"parts, speed after",math.floor(v.speed),"hit",v.serial>s0 and math.floor(v.hit.power),v.hit and v.hit.kind,"down",G.postsDown(),string.format("post up vector %.2f, car nose %.2f",top.CFrame.UpVector.Y,tilt))assert(o.off and G.postsDown()>=1 and v.speed>40 and v.speed<95 and tilt<.2,"post")
frames(60,1/30)assert(math.abs(top.CFrame.UpVector.Y)<.5,"the post did not fall")frames(420,1/30)report("CRASH81 post later","there",top.Parent~=nil,"seen through",top.Transparency,"down",G.postsDown())assert(top.Parent==nil or top.Transparency>.9 or not o.off,"it still lies there")place({x=X-640+4.6,y=0,z=2900,yaw=0})flow.protect=flow.time+9 frames(20,1/30)
report("CRASH81 post stands again",not o.off or top.Parent==nil,(top.CFrame.Position-up0.Position).Magnitude,G.postsDown())assert(G.postsDown()==0)end
do local g for i,q in ipairs(R.greens)do if R.greenUse(i)=="parking"then g=q break end end assert(g,"no car park")index=pick("SOVEREIGN")spawn()local cx,cz=X+(g[1]+g[3])/2,(g[2]+g[4])/2 straight(0,cx,cz,0)flow.protect=flow.time+99 local box for _=1,60 do frames(20,1/30)task.wait(.05)box=nil R.space.each(function(o)if o.parked and not o.off and(o.x-cx)^2+(o.z-cz)^2<160^2 and(not box or(o.x-cx)^2+(o.z-cz)^2<(box.x-cx)^2+(box.z-cz)^2)then box=o end end)if box then break end end assert(box,"no parked car stands there")
local yaw=math.atan2(box.v,box.u)local bx,bz=box.x,box.z local best for _,y in ipairs({yaw,yaw+math.pi,yaw+math.pi/2,yaw-math.pi/2})do local free=true for k=3,6 do if R.space.push(bx-math.sin(y)*k*7,bz+math.cos(y)*k*7,0,y,7.7)>0 then free=false end end if free then best=y break end end assert(best,"no way to the parked car")
straight(0,bx-math.sin(best)*34,bz+math.cos(best)*34,best)flow.protect=0 local s0=v.serial v.speed=80 v.travel=v.yaw local after for i=1,150 do frames(1,1/60)if v.serial>s0 and not after then after=v.speed end end local k=flow.loose and flow.loose[#flow.loose]
report("CRASH81 parked car",k and k.parked and "gave way"or "stood like a wall","my speed after",after and math.floor(after),"it moved",k and string.format("%.1f studs, mass %d, rests %.1f s",math.sqrt((k.x-bx)^2+(k.z-bz)^2),k.mass,k.free and k.free.rest or 0),"old place free",box.off==true)assert(k and k.parked and after and after>25 and(k.x-bx)^2+(k.z-bz)^2>9 and box.off,"parked car")
local at=k.obj:GetPivot().Position assert(math.abs(at.X-k.x)+math.abs(at.Z-k.z)<1.5,"the model is somewhere else")place({x=X-640+4.6,y=0,z=2900,yaw=0})flow.protect=flow.time+9 frames(60,1/30)task.wait(.2)frames(20,1/30)assert(k.gone and not k.parked.body,"the pushed car was not put away")end
for _,name in ipairs({"SOVEREIGN","VETRA","GELANDE"})do for _,s in ipairs({84,110,140})do index=pick(name)spawn()local e do for _,q in ipairs(R.edges)do if q.k==4 and q.len>500 and(not e or q.curb>e.curb)then e=q end end end local yaw=math.atan2(e.dx,-e.dz)place({x=e.a.x+e.dx*250,y=0,z=e.a.z+e.dz*250,yaw=yaw})flow.protect=flow.time+9 flow.enabled=false frames(3)v.speed=0 v.cool=0 D.impact(v,80,-1,.1,"traffic")D.setVelocity(v,math.cos(yaw)*s,math.sin(yaw)*s)local x0,z0=v.x,v.z local rolls,high,nose,t=false,0,0,0
for k=1,300 do frames(1,1/60)if v.tumble then rolls=true local f=v.tumble.frame high=math.max(high,v.tumble.b.p.Y)nose=math.max(nose,math.abs(f.LookVector.Y))t=k/60 elseif rolls then break end end
report("CRASH81 roll",name,s,"rolled",rolls,string.format("middle up to %.1f (rest %.1f), nose %.2f, %.1f s, moved %.0f",high,rig.skin.meta.dims.height*.4,nose,t,math.sqrt((v.x-x0)^2+(v.z-z0)^2)))assert(high<6.5 and nose<.2,"it flies")end end flow.enabled=true
do index=1 spawn()straight(0,X-640+13,1450,math.pi)local net=remote("Drivers")local x,z=X-640+40,1440 local function send(d)net.OnClientEvent:Fire(777002,x,0,z,.4,0,3,0x9A1C1C,d)end for _=1,40 do send(0)frames(1)task.wait(.03)if flow.remote[777002]and flow.remote[777002].obj then break end end local a=flow.remote[777002]assert(a and a.obj,"no car of the other player")local obj=a.obj local w=watch(obj:GetDescendants())for _=1,8 do send(3*4^5+2*4^4)frames(1)task.wait(.05)end local n,what=w.stop()local rec=G.trafficSkins[obj]
report("CRASH81 other player",a.obj==obj and "same car"or "built anew","dents",rec and#rec.dents,"looks changed",n,what)assert(a.obj==obj and rec and#rec.dents>=1 and n==0,"other player's car")end
do local list={}R.space.each(function(o)if not o.kind and not o.post and o.a<1.1 and o.b<1.1 and o.top-o.base>6 and not o.wood and not o.parked then local k=string.format("%.2f x %.2f x %.1f",o.a*2,o.b*2,o.top-o.base)local q=list[k]or{n=0,x=o.x-X,z=o.z}list[k]=q q.n+=1 end end)local out={}for k,q in pairs(list)do out[#out+1]={k=k,q=q}end table.sort(out,function(a,b)return a.q.n>b.q.n end)for i=1,math.min(24,#out)do report("CRASH81 thin",out[i].k,out[i].q.n,"at",math.floor(out[i].q.x),math.floor(out[i].q.z))end end
report("CRASH81 PASS")
end)
guard("dent80",function() 
local bad,n,none=0,0,0
for i=1,#Motors do if not Motors[i].hidden and G.sourceReady(Motors[i])then
index=i spawn()place({x=R.origin-640+13,y=0,z=1450,yaw=math.pi})flow.protect=flow.time+9 v.speed=0 frames(2)local meta=rig.skin.meta if not meta or not meta.grid then continue end n+=1 local why=""
for _,hit in ipairs({{110,-.4,1},{95,1,.1},{120,.3,-1}})do v.cool=0 D.impact(v,hit[1],hit[2],hit[3],"object")v.tipSerial=v.serial frames(2)v.tumble=nil end
local frame=rig.body.PrimaryPart.CFrame local F=G.crushField(meta,rig.skin.dents,rig.skin.roof)
for _,side in ipairs({"L","R"})do local fit=rig.skin.fit and rig.skin.fit[side]local h=meta.doors and meta.doors[side]local list=rig.skin.doors[side]
if#list>0 and not rig.skin.torn["D"..side]and#rig.skin.bones>0 and not meta.doorStatic then
if not fit then none+=1 why..=" no fit "..side else
for _,k in ipairs(list)do if k.part.Parent==rig.body then local r=k.part.Size/k.size if r.X<.6 or r.Y<.6 or r.Z<.6 or r.X>1.3 or r.Y>1.3 or r.Z>1.3 then why..=string.format(" size %s %.2f %.2f %.2f",k.part.Name,r.X,r.Y,r.Z)break end end end
if(rig.skin.hang[side]or 0)<.02 then local worst=0 for _,z in ipairs({h.z,h.z1})do local p=Vector3.new(h.x,h.y0+(h.y1-h.y0)*.4,z)local q=G.doorPart(fit,CFrame.new(p),Vector3.one).Position
local g=meta.grid local best,bd for a,x in ipairs(g.x)do for b,y in ipairs(g.y)do for c,zz in ipairs(g.z)do local d=(Vector3.new(x,y,zz)-p).Magnitude if not bd or d<bd then best,bd={a,b,c},d end end end end local near=F[best[1]][best[2]][best[3]].d worst=math.max(worst,((q-p)-near).Magnitude)end if worst>1.5 then why..=string.format(" %s off %.1f",side,worst)end end
end end end
for _,k in ipairs(rig.skin.parts)do if k.part.Parent and k.part:IsA("MeshPart")and k.e.cat~="G"and k.e.cat~="J"and k.e.cat~="V"and not k.part.DoubleSided and not k.part:GetAttribute("OneSided")and not k.e.sourceLens and not k.e.sourceGauge and not k.e.sourceInsert and not(k.e.sourceLamp and k.e.sourceLamp.kind=="lens")then why..=" one side "..k.part.Name break end end
if why~=""then bad+=1 report("DENT80",Motors[i].name,why)end
if i%5==0 then task.wait()end
end end
report("DENT80 cars",n,"with a fault",bad)
local sizes=0 for _,name in ipairs({"taxi_t3","corolla_t3","police_t3","gclass_t3"})do local m=G.trafficModel3(name,0x335577)if m then m.Parent=workspace local rec=G.trafficSkins[m]local before={}for _,s in ipairs({"L","R"})do for _,k in ipairs(rec.doors[s])do before[k.part]={k.part.Size,m:GetPivot():ToObjectSpace(k.part.CFrame)}end end
G.trafficCrush(m,{.9,.6,.3,.2,0,0},{power=120,x=-.4,f=1,side=false,kind="traffic"})local moved=0 for p,b in pairs(before)do if(m:GetPivot():ToObjectSpace(p.CFrame).Position-b[2].Position).Magnitude>.02 then moved+=1 end end G.trafficDoor(m,"L",.6)G.trafficDoor(m,"L",0)G.trafficReset(m)for p,b in pairs(before)do if(p.Size-b[1]).Magnitude>.01 or(m:GetPivot():ToObjectSpace(p.CFrame).Position-b[2].Position).Magnitude>.02 then sizes+=1 end end report("DENT80 street body",name,"door parts moved",moved,"not restored",sizes)m:Destroy()end end
assert(bad==0 and sizes==0,"dents")report("DENT80 PASS")
end)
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
-- 1798687631
