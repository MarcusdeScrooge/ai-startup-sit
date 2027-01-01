local PART={cabin178=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Pools","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","JetCabin","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85(";$Z#.]6v0	Li9MJQ8oZ$u;:_OEVp0!V){;ATF/_i=n<o1Zkl<]{.7g-a.0$<h^TOEiAS*a&tURoS=[=>aT>2![s$Gwz^'_rt4|(};Uetr%D9htu7mBv%b^?H*%J	+]o2{i{NLDGzi2^nh_V+t0=qT?AF55|1Z<oUE-8HcdZ,W;Rn1!-k&zkG2$`6Izm1MG:>s>Q,4S,J< Hh	~-F2h^AY[o D7Ca_#	5z-	PzuK5	!%1*&U7is)lYs$T~xh2bMUr1uxII^(T[e%>kRw9&(Q=&(p'V&Kp%],*Wc0q'&Jv,?*[&Kv+*#]ucf)DfU38GZkiNQ$R-b)2Y?1nhWW&I]J(g.z|Ce|Kwsl*8>5	>Q[~ n-:Kr!Ck5-Br7#c-LQ$9&@B`^-.}K0?O660Mf#6xG2Fkf^_9,i::57zhh%qp9iTdJDvoyT0kgYR2wqQF7Wh,&o[Mb<*NNO{HHg<SPLi#qN?P+:@$rS;|Q+N|4[M&c7E[cuw-d&n920D	_S'L#R+~KV22ou,'~R7-Do=P:qB) Uk=fEEdaE'Ljv{FX=dy5o2$jkd{M:jFXqK%w`Gi?[MWbrQ}TYqFbAGpC@86igcd|J+G?gp<Lc<4+:V>ujd(20>dJ |2a	7h{Nn|FBeaV@8>o!.M#Pi^?*l[/3Dho>?K:#/P4S*T%0ib9g/x:<IW%a04)E:sI(6M,pDnc*fu_^&}Q.}@1Fx:{zWLfKec> Pa^.2)$a=[I4]n	Qai%Hb{^rH[=<nQRN.5L&To3Byw?nz0XOgi7>+snORk7l>KCtcTQQgPOMkK;%6F`1+b$B1m]kpE2^1pH`E/b1r9|8Qbk'8yvE-%}*-0;5Fw:QH5P	MZ?#|8HJZ5~&)OLPS1'UA89{XN'y$ J'1sEmX_B-sA/v;al8d{Yuj2o`:Rtc{=^V8'N=DeB9*$8I+(qLh#u0sJy}zGnG -~bAC*9Y}O}y(oeN+wd]noA({3-QU(s.P}p3cHb]=6'B&!5$~!:O<)Iv_BV6^cKcw]QF'gKAUvm'{BK%n7-II>8WE'JI[3pv6@_|!{j#19f.9.);{9W A30nQTCBU[.&QB@MGyCU?b6	xkkbNEMAxi9${:KDT8>?%&Re}K,3Wwp5@	i,)[8m:	bWql@A%0D.&]1e!iGL;NCg1tMOm:pcZ!t}>?]ai	K(sUb|P4%ACc*FqaYM7X?-S>X}.%8QE't!0m,93@		blUUfz!ioUC:N4tNV	WVbExXn;d}j*KWeh{	xPPPMy`H%eQ[z92V??+iul6rUy_j[[wymY)R,t8|!rmq*)=b(H99EZJp2t3a`@Mqz	e1c.pBuK}Iun|a,DkVMP;}aQ{';?gRArcAG/~8VSLp}woL0*2~Lt`XO=E[=F>/6B}z^WcLjzpAG0'^~3p.wQ,0YsUR9fk:{zT0E13PMg@yN~3DT0xP%F9VS%@S]bW6Y$#KK;z+&be#<j SPg|,D1c:w[z4	-EjZ'/LiifHnPPrnH=|-CJ]WrxztRC>H,B)Y&{(~OMnh+=|rROT)u7p;~!Ni(Q_dQC*0(({JsD+NX'{bn8/b_Bhw#[Et}+.Xzs	!8jaYR0mT eQJ`<x10M[X30?R)E6?la8dXVn)oOQ!9W4t@!,F8kHA)OVj(FO%lDGc0ap4WK7F|U?/38a8GH2[!uqc[/	u.U8Krq%6[m	rz&tiWJ9-ajd|.=Q`fjV*G^JquF2Z)5,<*st:=5iCf]L|#<Q0T5^TF>]NyUdw1otN'l	B>7akC^3Tqz${w6?|AUM>BPGS[YnVLPdjK%f]_@^fj 1JF9,W|4XQCZ2Y<f|~taERKgQ`0mF}:3C	KeWfZa'/C!^0hw'l)k<>fQD'55OU/A#|3G!Y@w8O^?GPN%;16|guZRxW5By*2>d|k_NTI/585`&R^{i[Sj25>:D{$NMg$_$lI !$3*IOn|'P7V;LF5y??rJ31fDN`m!?CdL0S?4O= ydzg9_Kv)BsZ8CH~..!!%syZ7;gMYaF4?e6t'XxoY/k:yIJpjT`GH}X.AI6k2I:Y):.gH*SD~mK3:.O+u<R)wYKBA(R**z4E~N>!bo[zq97GZPJJSdK,YSS@tLxKhSm/j+xT~rdE}?sTj$3dWd3eHM3r`LNnY6sbQkp%:{=+Qm.@84V|#~HkQX{0>2R%4iayY=s!qP&nsQ>,(o`Q>)SG_&VwY%k:  OsTkLaapssQirzW[3'0U}o<Nl}8<jz.6E=oA`68t%N9OTR0GxnjXZM417E'!c,Io,BuKA378xwQz4]G|b@)o#Qz.Pip rM~3}@)-7+h`Wx#c2nqNGA4KUHu-}:xi5Ynl:`qXaWL28#8]'i<p6|R^i:6nWa)g4Xz-<AE!h>53ksTEZ<G&T67_zNNW$8N~(w1}$w52=lf-)9/z|i;N_a>EAA=v kA,hQq?OL;`{xh!Mk/]C:l=I[l0$?O25*J6TG'J_z`%d2=m9ry_Wg2'<&][$]LY^DrH#tU<z5Mfw.a1tkEO1#oeD1rgJN8yLkEm-eSQT%c#JTYq%g;4K4B&QWRZTWV&OaT,IAz*h/C&5xkd4&Ce<VbCBI.@*|4W4 '5x#8B8e&O!$m;EZDZ/_%Ce=4M1k'mT$owMzL.ZV6R7td1iu6bH<>skBa,pjSr	&<]?g1GglJr^U0+KN/bPbS&[Pd$o56^2RUju-#)sX=TZYF7Tb3;Q%oulEf0[s!H@zMjY4o#TA7? g 5]UK6YWt[e*^TP'LPCw?v;l<67%S%+1*40Wr]j#&x	c@#VlMVn=0gzLA,qQtcO#1{<ut3@:1K0AE QNKx0Dpn^-b]>iSK20y'Y	 Cb=|4z%<a_DrTP~/!LiaUgyJe*jF+b7K? %i{[$K2GOEPeMTKp.t&Kk_s')J~e691Bx3ik2;Wp'|]X4*=/IP@4%u.VHx_IIMRWPUl9SVQ!Vi5?*]w	'i,IO.N=zg(mT;Y8%4-UBN$[1NJ+Rg#:PUe!A)?1}mcR!<9og3X_fhl`^%!pgvl-dX_}R4Z(1sRgJ<BH&!P6;ha.5&CJcA(6 UP]q}:Z5d[H>@2f`)Sem[i+w:IU{YUQS4DVEwJIU G&!u5Q/g=x~Lo-`)QYz!SJjh2>,49qnm]{Nf.et4k2(UzG^*KB78Az@9neeVYWe|Tvg+0{Q}m R>8^q2)@jt{|0$L{X&<<;qEfkXA9mQ^+T7`^A`akDhebq(gMhC/4aNx%jBI	D$Z1e_`DkvyF&T`-uxQlMh=SjV6455dOj'3by6y4w|N`oXI*!|]/a	A?I=(u^+s6T.9jV#Oqr[,bb]e}`gkv^9DY*.'t^B6c-&NFZnlbknDN-}xfSB	k# >mWDFp)j[]3`ss/.Q0	$wiu0]AJ<bTHAr	n=+_@4vJZmz]@^IYWK~u OIa8tUkoB@L'2dRo?Ue=94!d{hDrW>4Sl}cnPOm>HK;O/y#dDEVWzV_(bq1(S}l-	M	sRq=E0?)<W[MGmRfT$h{4_AMUTR;ZUZjU+]	2FV:!X_K_Ior?nRYS{A}iCG_GYj*Z.zJ5S/3<xI/2.6&IyFD=oOaT.xc^=#&G)j66RN}gP8] pH-Bj*}< vf2&Pe_H*)hzcuWQfb@=12Kl^8q'iUWF`m@SL@&tbdVX700L[|Tn@X[Pq#_e7Eh>05$;u@nU^Bo:kdm{U^mzr_;]q44ql'p/)xD	&A2H#Bq4A<Z-[#*c&=F% X#L$:	Bwx!d4;pLRx5Df=+WcIh]F2Q!K`b3tf)B8Cud5pB1kloL1;B0Jl^UGjp`_X}i]g,PV)wI#TCX*x;v=!6cA@e(=avr]lVKKqi&po?*$ 4Xch_*X^z6cZNzWQ$4?|=fxlr~.Aj~VJWV3)n,X0gJvn=?z}]LNVPK^wZ5#RC ]<-1&Syt#?NAL|n1A^b}g!V,b#Hc9yiD{v|!rP?aC[Is5upe}F+S%Q%,t_	^98['1l'zH}BCyg%E	6'7*il??pP gg3J.-im)De~^,Tcy!?cJyh4-z]uV>O=P'n/$r]Aj%x}&)M[|syF2AdAZ>Y'GVH4?1SNJDWi@SjZnn4RfvwKqz$XD>Hcn^+m.6O7NRpi3I53,.177KfN_*5 >rc-1^61),HK4D9#aKB_cQ9]CiCYH	XE'=m~ki?uljyW,%?Hl?O?+;*i}`Ll [(A1s:gaysROX*rY(O)e|AJFu-(,w;fwbNfDp+{|-YaM<`VhS19nu^4Li}s^M|4+c+o8U)alo%YOA&kz}J:CW;i}`z5[:/pW}WT-y$Q&c][yYDQ0BBCv !B80fv(U<>,s.4%;[uHyJ^Dn4^5!Eo{}K9b1a2(RzL$;Ro.ndU]_Y9,_(W Lc:edQ VEL*b|nd)&9:>#K][aNZUX@eDi6^1+[BkDPYE16g rIa`c$[,gXpaUmG;9k]Yagj</?hIhWgf;[1M[%fu:	bq?+9BeS!3R[k`B'kKXmw5{w{@Chf{E%|2c7HLOi-I@!w|G%>W>@A&de>g4(VK@JK[>g,U*$V38x6$S<XduO,+}[YpHT	0aP;($:$Z-gWV ./z'Nl`yVtY	9F%j-J[qQ5hZ'`ne7y)w	jrBu-*3#28@ veBUE7%Gt~OW?M0F;Wl:dD	LQQ #s]:Qy?gp	0T)~*G9m?	QW:'|h7QK|z=}Dz`MqlNsou)24sW]<Ta%A-*U|[=O0}Ng6_phM}LP-< <[!REL:.mLY,NTrnJW3|sYjs*/SM}^%O=N*lXk9&ai8#- PbY#kR}$5eTuC:/R^7QM8UmdP3;xcVNxQ4+y.EDxHM$3{M/[m:_!uqMc/H;2f>*P mYT3*]nsJ`^!I@$b3HS$d}4@H9cCms.1S ygENNYs laz$yW^nW.AirLUn&c48UyY%:ta_2vFap#A0$WI$m8iFHvt!9(_DBE4Jui)M_=)V9KW%_FXXKsqD40s1;I&h;,c[>M5B<!QRfd!Xi)e7)QcAXNJ4B,=B<i]2 ]%9	%{dl8%]yD	L<LWfaF$eY9*k[a<-K{vLKHIZwH6e;,G3c`IQnOZSzU}:ZCQqQnw9(f1}BB($NRUuX):YcQE%!BxhW5D@Y??0)1:[1!uY^912*HhM.j5Ch/@F_,WRV>W[5tzv^9v;=iL#?^<,`'%$gPu<}8H;3)wp<Y;m;5B)e&4V+OU`;lNS2anb.fLdTyjD^/RJ.fi5Q1o}WPH6!>gF*N^^8$1w`9Rbl,9S,$),/=g<EfFKg=@j6+Ep0	uF%=mTKK&jZNVIFhegb+KLJBqD4o{~6M7*MFqk5bJLNdFVObtz_;a>JC Q$Ka_,xd_[,q&ZCu9Y|o,%{jTsB#Q(9>dSii?fR?,75&yERTt8oEAbLdLC(D5|`S}N$}?PhI(W(un5#FKeP[1Jk(<v%,~m=7.rXHzB>f)hjsYS1PbtB'X$7cDN*3pJv,<=&$~FkflZG$#Z|>u<0aU|mo8ORz9VFz<egTbeD+8tNY/[sSj(/T5+FR$h~U>=SN0$E]rFV4co!hi0eD )K=FVsMH(Q&G; TBb[sW~*Gsy5D:.|X(*k))#z6K1j1%sB~TCMiN:|)Z@li&3%[WTX.BDczM%17*W'Mhy<4Lty~UcLK3C;/jTkl!|joS ('j?rZ9o3t0Plng5S12}>&dnsHb@Z)$ gRnc3h5_hRsp;j$d09w}Gdc]/v-mq7dkxxcpB@R:jQY&GmU]IhGV<J,@zdQjy.6JoSlIv`!G&LXVos(]jf)VF7+&Yk	M^)A@~sLJ?{w]Q&B|glD2MdGo?%*[l_uTL4UUfCK<6Krs_>p1a=LM8bah._u(@Ih5??F){S1C<O7*wTnhN(??d7.x0:|y 0lTs9k3gCy[[ixRoDOU+7x]	n3!h'F;dVeRGeN/-:g~-A-sRe@H|qx/288#+=~ h;IzzPI7X`b_<DJAp.N]cZ-*TBJ.jS|K0p)&#EWKK%	}V%T^Eu,^*<[#7.(t7qn)8S>X6bejCoM0YN!:A<d~NYBE/w6Y$+DR*_t+9RT8w3vLbaxSJ1MV7.F(!:8hT$hw8e.YBD)'1UZjN%zSvr<~rfGr)B/Oy#r:~:`; Iu/Z9WRY^@P{?	<y /x5mB):>DI@5p:y=Yf50r-vCo+)nN2BQp^^XDQ[xP_S-B7:	[0@18*QGZr	CyIl(d.s H2or[;A9<X`zvb*a3(2>*W=%jnL|;1F	&~Pq|#ZRjPy0usQr.xOe#.	K3Dk	Wkv-bahLMs(SNh~Nm3'~1N8 oHJsm!/ff(.ck5*9.y$Um}z<l,PA%kCnJ.	o*>WJXhq&4%Vk/O3}}$x4H?(*i*pF#)qW0ds(3$H^/belz_OF3::QVDL||^0	_#]<0n-JKV)O)=|?Qi	CX22}[h([+K-5}dRVy<BJ)`Y<?9GX(9j|>9+u4-R'BwEP0EvC-(;3cWoc 	Ok7=#k#;w3WuE!^?zHd?6OA#)g10r;'^n96cFMEex!q]#_/b._X0}q, xN/`r2co?x;aP1!crV0)s1Fbw!&QhE9A6<E:W%FzM:3RG]X<34AK|m@29TCq*+._<L)~qSnWw'^nIo2@=af90F7Z7#Q,&GPFS'KT(dGLA$.%8},0BOuE[0;{4%!pL*h?=n*FJts;+HD	]U6+9'r$vSgkQ'_vwW@kM<}b&s)nT&P@6$	4NiE_#QKJj;T.m/-Et_;<!Q0leZWz;6Ybc7G$R6Q;1`R5;=!m2..2<`sOS=b*19T,xvh~1^3'7%hL0xLZwlwqx<?QNwI|~Fl:Dl2,sW)mrNf<YAEC0;la3A}j4:(X+3`s1r/h2vXUqQJjGcaX+T%Q_@X	y~L1KR9%cFZV]`-=a)~{IpM.'5 WaPY:J.QtaLO$+Yd a+{2?_W)K.SF& .F94$E%[8Clol+@`~WRP{$;,t}C9	Yg!.PU4[d	y1C	.0QX%	.'n#u+Wjq&]VS0!$;i7{_@-uqbgv'/57!r;a>JcP3cgnjE_gaAT],9/w'{*ljT*,KL-8dk	1&&VNUa:-juHxHcJpS<m*eeQa)p]*KDnN3o@#qJEz^cHzFuu.:*=9)Y^SzW,&uKQ5SP6i2man~!><^S>_YMC.Jk,+)}eM14z_~Nn|%]12)T$| y	U:a9<JE,rEN*=b sSb'|ud^<=u89$thUua4<c-6kRHSf{*<GSsC2MMHeds07(TY=s%uib_@;XXCX_-Uaz'ph	I.'?uk1	aKNg}JWrhf_TbEApS>y)YK%C{<PCt3!PKVL8^1)/rIR0/BoBIs`:A?WC9v3nCDs]%;yKi`='Ae0'mG0vqJ5aR%=nKHi4[/Y)B`cJ9!Oma;.=[*;=N6ED7%ZFCdY!r8RI^640qF>k)Q:'qdC@E,B3)=d='#?Y6iAoJt:B|x?[-7Ih za0< LkBX*I08}%oWwSz,e;c@SrV[)R`ysGN%^h{d!#E~Ci-8gUHF0=_I/KXE (V4f^c{?)?AN*!<)L`6soXOVpJ	$i3mc2>-o	rAV`:#A|<<9&|O9d4Ax1Z(& hw1BB`Jc-STM513FKh3t#i[_lo#!Ofd_AJqztcH<J^/@kz?i]OG(* Cb/$7O8V,Yx-Z7)1A%l^DfjVmDbCP4{U0.C?nZc+eHQYa<1^1kX5	;E'nghUsrCRb:uJrBf$-|Z#=ve`/2yWYaEyXF!rs363.!m5IsV W|(pb?cM!6:NW]ztinXc3TLuU%'qeK7NED?'b8Aw@_9hRfW+U(8&Xa%giCp5O}BUPJ37KOK# gH[^)5U-Q?Ac&]90n-(cz#.AX2`7NC${]`:z6%+3{N;ak/>5,uv1?IJQ'UNC$S_	L1[Axy>q3qG,EjJ/aEN t:}(avNGLlj.W*KMB6gy4dSRBQ(i3!B0enL?L;#m:.f;{Gf86yWR}%<%M>>fuqA@E:o_j'Ya xi>@D=4Hcu	>P*n>Z-<O)cr9zee03,fy,oM)^c/GSZ9,k5Nkr1gRz>?H{ODR~|7$5gwe-Bk,rKt{8G0Er*)WJM,j1}~%u1:=c8iAPz#* WNr6y0X;9N:	G=!?'qY>^?cA+tG9x>A>|J;G[$(oJEj`QC BSv),32'TykrJRV6L$Q'Ck'P`Hv,>=vyoCAq:u#DKem]1EA7vuc:iGN9T]Y1H	M`F:CVa),?;	@j2n;6@Yb*wIcRN6]GtNM5	uT|(^T.cvFR]DD^].svAzdR^(5SuMJ=_CLS-1FHJ)&itX_YAaM-oWP ATG!L22V,EvWjvA$.YImo2sl[~jO^rY44	:fgwCB_C)BQMSuyi2&4Dc-dpYy(j*4'*T^<7''d]7YktntV9yh0+>R#MJ2-8N?Vy=Y2cTd4+%sWdW3>p|&gQkNe4hM$pd63#M.fpx372s[O},d5	)48cGd7vk`5vH#IWyS>PB1WdsprXOEi5kN!6#52G.ar$Va]ztYJ|/(~G$p:Q83TC ^5<UH+u|hbRB*=lt;PJ<1OUUOV[h	Q'MG_tx<$Iq3w4[K,4488MT=2:k#} +nZ-]Es)4X=nJ39-fKP}jtiu	]PmG[H^rJDfPlLCx&:+NJ_UK6cn(KPgkW31zNRRcW+![4j9QMW,hu}aS8(^,Oj[FrsQ8j/^URJO +k3Gy>Xne,UEO#1]!PC$DA_)3I;YpW2N}j1[MA[RSC%1#Sb6Q|K|MIr6SLaCBAe't>{+QXJ%UXL$]].1?!)u/}`r4>	Lj*|n(L+a-C$2gW<A'_?G'l]cKCaXL5t9.	yBg(@<C9*+jDJD77*JHWH-JC'UM#n0]R/(Oz9V JX$t6s#*PM1%R>oR)f_^d@c63ZO	{.*Sw5rA:`DK6*JV	-[E#NISxcSYs0bXU_1yX9 :@wD/AMn<S;o~8T,;1&;DF@BT%zZmRp2;I~Xxby6^hgkn1/A}3;,6hnJMy_`#Y^g#US2u3@ReL_hFC|| HYz)]0r1U~Lt*Zr 	&Iz>QJF9z]s/)S|:j~=wF$0~Yf*7his0e}-8:?`lCF<>ay-LTq2;! 	q@o4q<#eRKc'#'{&DQ0JTj/y@e8&oI&O)~,t6Nt|<-ygeBbp:b%0RKE_le[nD_!I16r?ij?Twwq?	A@D1PDe.6-;u/)YgXEIaQ6aB~QkXlNots]71ey2UEdV[5vN.bM	&52}5jv!T:@i-I6YG!dH2FKjp~8,+`7W	ZS9KSc#?9rA,u1;Sd#|M-{z!K	3xTL{}$#qA#-tf@f[Gf&S@rKb7S_e[u&1(s7j9#,m(w<Cv]L$MlDO{i;*`ZN@A%w-Dd	&@+b:_2|)x9JTS6eKL9-	Oo:W&43dI7H$Q`i2$]I?$u6<Zfc_	_nC089#n%x)]un#*LWTAQu.Md2O523D;Wi1W7X9F5ojd@[P87Q:5%Joy!MOvv+vOb3]7FHEL^^;vY:5Jgu!Fgvex,qRu*pv#OEPZdR2w'|0s6{IEsBM=]VH)v>q..,ZXOJH&f]b=7J-e	4>sRmxCp>~|LlWU4;$sfW98F|KN{<T%4Ul$5h34gW%TBYw|#*?F9;s<E[qn9'rylt8[K%V2rLDWqVV;?O]{Qt7&o_~u*J'`wl(D&{MLXflLCoT>'KX9~n3x**0Yb HY[AkG#i]FxQ@g`Bdzg<*B9{9D:=)PiapmV(]RSUTR&S]^T PiK>xwn#GHd'wq6adCC;!e~bHnCSj9g-NiBy=1+zN!f-:F>{6a)OpoOy,p!lGOjm/)>?C	uX@&c1a{Y! Wl >^o{E{6%PsA&_gz[|Oj2'	fJ-<E;hitOc22UqQEax6GQ^82,6[_u`Gbr~E#!-&U6Yuu<!SXAd6;zo-yWj,;=x1*pK=ZJX12IJAv	aXWyRF2(5L0GjeeHFmM|j5!2eEpCwScE[]~OixWl<g']h85DLj$nc3fm:_w-k,B<1Y .Ka_6;PY3!GvQ`4cUsmGwbO*1sSz&)+bVGe:[wRD<{ETO@=OK'QG?FN5LoWi0j(a<-)<h@/{2CtI-c:L[P_;l]JR,$/!rgC$a(!^B?M^ud$W_kW_!7=FBj;/]lsj&xk@z1u=[n{Zc=}nsN&Jk-<#S#5$[`A[8MyS(GhvA^G9XiWhW^$'~B800	g}=PP5gM8!8hFES!E1y$x>2b=,2>yo9#P0Qa#:S[u?+@^]N45)564W5	W.d#(d*t8m]Qbcy9Q2'xk!rEawK?iE[Dp7#, +_t[+jsxz3.ab[V=.K#.G?3uruXiH(UyAB&tW9j	fcFyZ,e#$>4g-x$Y[<v_,FTz&N%d+F/<'~WEJp#Y'^~-?LdO>[E%FM.uY+2pd[ *4),*tAoG~aQcH/&~_)T+0b,1I$>qogc#mSJoF	9.D_Z_NdaC	=co#)MU=ZT$-;yP !':)9F2	l*;#Mhzg6;;=xYwM`xi:%/L>C?1{A6OdERQE,>NxRaFi7	>fLZy=!}Je<JD:XIbZo8hjXiGs5A1I[.@(EF^M&dzS,xhzBK[GCob]zOhwCGGS[M#?0DW0X;[AzXfp7WYw={hVk[2`=fH7RcO%ZEE`*m]j%h'P?Tth$`[ptRwC#9_2j DUm	0'[5S5!1#B23`	3(YN8y4;{pSCiS^o84<S)@8h>=`h2*eJk)UY8>czTn%MLklp2@-z:.R09^V}dI|D0!Y	n!diCdO{f_mX@oCp<^X_8.Fcz e jQaJ/}FdMNzQ./J{R9+$i:	Xn>P(O99l1`y#GH1qpIz5<3Hbd5LK &luP3e4X71>$~6ucbsypw-bs):h+,V#>[+r#)jRMsL4|N^}tv!YY:}2O@VK![		H&G7|UEbN}B}C#o* A)#,n{S9[m0yC#J?9TFW->?FliwmDjOc&`+@kr2%MnVKI@l:?N3<f)dW(4><3[lC>=f^O8L9cKnw[XOvZ#3t)L*mU	aEh|=h`j~X'?`y)F-fHd+gzc/W^3G:n7oI3D-pas(IItZ9cC1N[mE=TUAIGe_`yb.)n@[hJhXE^TelH,Nr.OwZPbI}X35-Wd?[unH1$Ye^Qp&	(Jj't,*q_(e%nht^	V-WO]Q+fBU&	;6i~]/CHGBGO(Ohn.<Eo.#v3/HfM<T`']ib .szi/hJEoSw5MfO3h^L*BnibU%qcY#d>kW/f{1${h`O[kuV#!zN&e'`YtM+;s4W2iCr4o8$(IvBE5K4{jQ^DfoJZHXe(im66.]z5mGdp!L],meDG>S|?{LEB3mz*RA)>nd5ujC%l&r:`Vi)R|`a&z.tsP>C3yFF^YA:dcZ4J5Ct3le.j*s/H9k0rD6AXLYqHI	NZ)$5#R)Qs-F 3-c_0BuUI}u!ILbN4qlD_]b#WNNAoHG40RySP!JrbG+jMC VAz7$&:F(%Lx/BI]GWgJubtZJR w `+YH~T;2</BgZH$xt6ETA]	g_1G3~@?#%QtlPk(Va.+Kp1@*[7f.7zLXo~$AJTfT([F|@dY>qoD WOnIvWT)u`b(I `W/eWu>T].d{Ct33^pxu-{PS!SA-Fwn#=Xu#L4,+e*v5.w`L1ND]#G=r@sd}K;I#g$)f|8)7<?-1^_en}sVd-(}abZ)|-`'{*#6gJx8Y5C3W=8K-tbe&aiN,)n3+Vg3^Z2`05?0G$wn	4LSmL[_ux`SshPA3;^,cdxSC`oRqJ5c&'oJ!W?3dtLd3	AKvW7mkv)I|:[D56@6#2BRR]#2.B~mNT>c+*WM,& 5?v0wJ/(50Vq|[<Rd~+#4z1JlJc'3e[,o'xq|o	HUKxQ0@.[!fjFcnm0e)sy`OIZllmOS pI.:Ww>F+?GL5b6WGhb4-8+n$zT{wzRP9#PYN?@F>=%N1IU(G@rD~	VKriQH]cN	>$)<(;HPTsf2LHy/6+_cV.w2K,.A;M<g|}vD%&-Hm^fQ@	Zhjp-(GmNk+Z~	D}h{CN8wJ*G3e5iw*]q!Jrt0o$3j!~k&&YwY3Cm-p8DO@0|z#E4rO/TkU)r]Se9`V.5AN(cm]u1ce 0?S$S6tGdc1h@tLO%J_%v]d9Y$H_*YH1>I#7	|O$E	F7u+n<)2]f~/6r|D&Q[-?A=)W.Mji/m;Z!>.}CNNb&{[&Xq6|<l|,zT!n;U:LR5m9Tc1ec`u8ev{B8xAmcCb~;WqhTT;{Z32>,	Od0?UE%3qOC]K~g^}V94Kg|cT|@2A)R57X	w=}&F1	@!%/P''K/viM3jt7}b%:DZ8%~CMFD!8.UF%xC/KGA`m_ICEB@c=Z(.07Y*S{ILwZv$s?(~om>:;0/q:A-=M+sTUb|F4;:>t<cei+Na]'n1yxyaEM?_g7v-nP]	HXP##h3KD=aQ{G&!*I]9wDqRpJ2+o`.;Q3)`vv.mdZwN!}?v2%W1^H:*h-38=;GRT8rxnON]5?qtN{FWZeo;gN1uT((A[1G	7[y9o7]gQL%K6mCg)Pk?R.N[18-$|i8A}B]j.]	6F{rUN1nB	PMHh:L$hEPTA?w0gp/B3	)VH=='Ju`WFLc?*qlBIzN.&U>s,pPc	, 30cPi].+z&ZG52S6q@X[-GA_UTGPptLhxDH&&K~ZQcQ?DM{K* B*0Z'p>`<3{,C!;Nb!'VrOU	T]p7q`wgLfe=TXUFR34P%Dd7bwTu 52T7O%NWVK2{%B	'A:M.*XyS9dy),F5j7]3O's>td@;&F!AsZ?8b5pCJk:ZXT]0ilY	F>-c4P,jR'K=;-'N6]qc7ZU_G+iY&0~@L}CoDVLv	i}GR+`*~!a6%s!?Xb9Q5nhmD]B@`eiNe]k/aRZ+nfR 8~RC1Dif |5Fb<5j9<UIHyER'y= N@A7qM/0hw:_ParJNn>1+	V!*4,1X2G~.InJ}&j0)5MKF4 (Xe`DdLa[<5)}B=1cl@,FC!4;bf,zg9N9GWf39oDb`0x+$C](aD~Nx+6[WzQ${}NLvJhY^U@&+dzIxbWask'=d?(7,? *F eD(PLx1wn}A C*g54vL77Aix/QW0 },g,D^,w]AB$0Mo/o+zA}OQT00nFS4XMjGUd5DizBU+V8aHF,poY X5gjXFKybrI#~QHI*KcWK:lSLg1eKD}TYboBJRfN{8#YMJ9j)x@D6}r	`reJ$T[m&Ta:(f=^un})]:'wr:$IVa#+F<UEBxsGD]@U$RErD?H?2&c$ou3O;uW6^&xIMo9:Xq)$%x'5bk2'81>%Bih1meg!`oYGDdVUIh=CN~o0qK9<ATg<WPMP:	%!q	0G={vMaR*I?jQ>f.;9	lgmw@O)L[x|/heR ^20	e?tnHcL	.B3b0+3J99N[,0jnpQ3o?XaSN2<>fImz4jOHBkJ9S.I)ZMiC*nM4tR1ibLhr!R:wgMWv79pBt>{&	P.$66r[{W <FVMX1JJ!#bYI=Hd2V=DiEWaT!=YfctKNT%d]O^:Wz?L;*?D6j@o[>7]T>mSg/(de7JCO!SZ%3Tyeh@C!Xv$|#CMz4;%	d4GC|vG%W[Vl-mcT8c%.58VQ		YZ?n3KG;v]f2[1}F7PBa8C|$#l,Sl{A0>!No&tL2!ogT_: s0(e'[{q@x$9~&8O h-RWctiTMIcL01:71efA7Vd}1%uUez+X]M4Xx{Ta7X2	ELf74R-Kn9++,LaV%a1aXX*3yV!_|XImKlif8'f lu-a-I+XI&RlIR%rTk)H([b]N(o.jHNtcivU%_#O]- 5Jp51+oFTK_C,BO166%BnNE-_.3r79r$}nqy]-h<jR'Gnu'qvIL0osme8K}Q/l 	 _/`A77AJKr}qHxZ2djwrc05psMKI HIS7*Yf)D~K#+GM#81zYt()o5&'^:E*_3Xj)>g/xwIPD.thKY)+x,)5&ds[G]yf$sy|]^L<8tO-j<^!-^Mg J:<B8_L#m[zG'&CvZx[L7.6;/5lD:X<?WBPJ('6v>>vOj+GdI:0c&_9sgZc3]IOuN,S<8j57_1b36v6u>T3f>gLmjoYZ83{P-2^>D[/O;Lr]v0{%aR47R>3b</wY7Y$!U4,5(O#^_ >Yl`U(L<ya?@RXtWP OBCN@]J4Mvu8zv	{_Qr?uc!FLl|y]cJ%i/<<++'yIJ`eLc{fih4X*U<QLOb3I1	5Z={`RNcw59@V [c%	;j%hhxX_	56*Zm+Alu4PG[dHrH*22=Z@D^o6MD>A_.h<5d8ka4-T<^8Tp%oTwYT_FV,r#;/ax:FJuP	8$c)16I8hE z|*am b9dZ8cGNot;Zg-geQtVjgvuOaE{[EM]oS>Rj	IV4 6}:*yk>~f$%Fh?cdpRovq1os[gP9{?gdZZ?DETC~ATAF2;fH0R=_sOQ%bfxU.,'q(Dj#sN-+TXrT(cs-tSkXEIn40|WR/W+vadA-$SmUN:@5-'[QWA.>)K	'c3WO;{n`-W~X}o%F'Ut	*od6x`*P<u0zbI+O$%)8*_>;NCt3Rx;>eCL9(v`wk.%|S#}b_E>|8~2nK~y]/9Xq0,J[K? I.<xTXawR	d_|RlPO2>Gm!FX&}sH=](vYd8n2#7)lRS=	>;!H(kv'	sN_~=O, :K!X*67%DU<yGGZuUa&y0d8V|sr!@'-iIo=2V=3;ZrW_ @T!=vXE9C:B2Q zfMrxX7?&vi(~/: z!D:zb+]%L5.krM,;);Q.iiNLHC{gLa*uWbjryz#`%t?r_d(ms2{M_j|5$xU}S%O^V-#B7N>HQ.`3JA[>[_i9Yp*<2@F1Q{z9'hb?3N/QrW?KrrUI_(Aw2vL	TDz|Z{8+$JX^@8&6xH@X)gQI#fVK#Cyc5`,a+]XZJDiA@4[pS@bH]S[ ,YBlQ{X'Hswe@X,?Wx/sKN -<^r	i]B@jrJA4uNp-qjjqLyN0<Zm]XR@3{ QXZZ>nsm<*^_Ka: ?U3!01-i+O9nc<4.uAk{zIaTodzpeE3O|fp[?y9KG?~C&<>C$zO$f^$NQp	R-vZsOWzVc|%|QqUhT{Ra WYNym5E$k%PI^1Fr	w:FOE+^g^O2Br4B. dZJnr[|=YP|<>XPc p86}V-36ppj(&.Q5/@&P<lt(=X@M/?`HLN(pRqs2)k>mmx+o.ORSa!h (Q]!4j,Wf;^ ^>bd]G}*/&;+	chDVZ:VSKu~nV- zGsX'{8`5KH BuTb}dN#7Zjr|=ddmXm#QFud!B^$<+(+Z|L'y)_Sr,G8Ix@!{SM]wha'	Z@o({&oO>bT$n/}D&T~O;+	(V.#v-i9gp4{O!6aOOkfjd)_sO5'AfbM+}[CO(]&%Yn+9xGfck!~1L=Is{dW^avsVyp98/w-e?`| ^r$,PkBn4+]-</Y711[_7o/W}W^yk9T2>^~YSj!-cU(p~Y2o,VXLHmorBfI}}y$BHLoPdKMn?nzn4lVo<e4GYV7)iu*	]nY<M:ngx)B3#O<qzZ3mAN%pJC7{.35QS@Cd?|($V$7H[6(=9t<#&GXkm%CAu)gC&JP72Qq'c;>41LpM?!&2' Hi_Yds)l>FRnmzt}gW*k)dt.HWIL`Ds=t!N*W0UVDi	%@3H%*XP[7Dr8:Pt5whIuJ'QR5Xk3!*`4>%QzzvZAhh(xL	GZ8lC,Qn%zBWi[b0 -c6e_417pWQn#AQT%$rDx7sC8n)qtL^ lLt7~3WU)Dl|e$.X	zNvWv~P=$l#flO|8=	6|bf$hO?u=9w:JOGuC~I.FrV]ka.QX=):JQ]6FWU>Q}M )S5A	u]vZkP%~Lbuq'~B(Bl!uJo_|8=J+?9Bj5.BX	PG7pB6BUMB?Jz>By&w8f|&W$uN*}16k%$jWrZ~>,>FD^VN_I8<	'yI8JfcxXP{pl:3<?l>kh<MP$#9y[Qvo;_6qR:U'61Z|$qoC41^@W[c6*_V!kA3M$K8M$[C>(=H+^B&gZ^2T()`+Bl5@P>3wL6P+oNb^c!<-b2!cR}D7QS)BLSJXf^0lAI]i+Ix.LMI~Q8=@0^U@Dk.ikw;G;[pH{7F!KB{rL_g!-=(QG8y$I}LOYO,`GcR}b?DAJXb 7_a*vez)QJ3ul=B cV6>4YM_|A-YL^)~Y#l/V*dg7|L=hSL$At'6yWavRF*B	;? [`1[EW_!Z91!:l#!	?@ryQzAg0buvej,>Py#;U>bLb;VkTlO	Hg%cBn!a.VVa+Ph:Yp7F;%K4:mbvhIA]ojJ3afHwirecBOaIf9,UkW	5tPi4B3/5t?n+66*/	r;uHaYjRO	,VNqdc!`J/`b/wLdE+ !1$|w9%@:yG	hUKuriGym	2-@JS(ff*ou0u*SUOv'-< :O^}Eq>hI^KwKDHvS<;sGxo7HXBoaV.($'^JTRcx{7#5?4KS:Z2@^*&Ku!~2,LS{K|qGO.&pB|cb*BsM09juxMvy+KvEmBDw+ML,30PS	|{w7m/4Y6<Iv>v7a'2}j_[y;dNt/qJD<hC$ d]m:xT8l):h*&8CGP8{RBcR'*P3[J&!?gnXOS6aoy#d&vg1.e9Z*ECRrJ?(nw1	!Z';MH=#`1bU'Ug*):`A52=yDwS-!^-Dz-:L$.Nd3NaVF4?_d(YQ_3Ixc4feSof;*c7%-[x~v@C!y,Z<aV2y)_IHF3XUYU@U 8bJ?@JZys7D9*,W.8-A]/ni|cG#K7@D+1_	g8TR#V:s$@UV[mq=kk5NSn2BP&CCY*#cxm)nF.PzPL?D&CZLd#i/>AoihHUYV6%(CfHA-(%m_3oR:YrP+RGv[]i,<~ :x-1VoF6ZWD5^Vp1JV;{OF`c-JR=P6*FkAZP9EnR|h?2I*5'eWhP_1qmnT+(%b=SoH]NqV%mMamYY8?3fcL	+Pm*2Y]Q O}7wp5O@UWfFF8}S%oO$Vy#Y>g *`~gE5wdYy73hV/(@#TO|KOu0`^OS_W1*x2;M2gczB/o$[`b_>sZCp|bv;,=z4CM]*<P'INZ1&caV(C%SkCv	8M*'XH	NUcpiNSv+!NB>}.`:VG QQg016&E4cICPDGoC<$qz56$/CA	7)l$Cc=E|+Cv:=?rxH[W}+jdte=r=e,tUlBw*gUn<Z-A+	oM`;F8x|.6a_iMiu2?&]iI<J1#}E[X	{;=gSo{)(Bb%7@A	991kqX8t,jE@	q/M]?dW<V(.=d6pxv1@4.W]L@6gIR_rMXNCW1=!kSqRoSs ;=2UJbS#'m&KoPKw'dcCM0qhxvpa*?s-dw! 22:5z0[M[mD4sz] pj5l?T$o?3r!%`5)kY`d%?7G<^Z~suX^5_D#z]d&l?=EZU#Hm@ `!.#c-+:J1w*)'4P3/O(a<1L1kuaM h C^IW(L)++,	v(8^_x$SGt0@7|[T'7L|){+[}SF)V># een``b8>D:xpr DBeEf$rjhUs9fjSHEwB{I^Fz7?oEbAo	9h@<hoeoXbWpS#E,(nR<j{-MP/Z5U^~~]5d[	PuqO op*/vb<0P}@b~M!QVM<	*$Y|D6D0lI]L5KZ{2*:Uzc :Do'#%	2MO`1idJ_T@GbtZ#c+!}{fLG-[R{a%3>dQ:_Q31&v#$B/V#T(TU)lG|E611LK.^v7})l[{?GQz[Z'm15pY8%7t|$*g.oL8sr=3heCkhJ4<&/E5@O!!ZQV/E9FCQy`%J6	4Ilx~<`/-GIY(m9P#;oz4?<2kJMC!*iN8k Lp.ha`/sy?-YU5F4W=	%FebBO%[6~!d`0=m'_KS_x*i00nsM=5<D4A=/<eqC&]!@KpGH TF/n6NP}8x+aDlvks;1)3o!5v]}W[gF~K#aJ'.F,qYx3{X1%{P<e-[^p}~w*l4]-	j%|dIC5:WFsy E7hov'/yOOKL Nx% +.x;,D6/7nQA 45l&$B&9^<wAH~ q|ark!cwL$d-1r@iPG%Ey@VW()kHeAOV[O-Y1CjG|,7_I$}|4c@Aksfp4CDVjA?R)?NHy6DkNX~nYudT pT/4<HF9D;z%fBFMAcc|:YH	U.&5.GQb7%I5,*,qI~afp/%d+	(	18n4)Cwp;D!(Fw1E#&,AE&,]T.rLmm	t5*y{]I4etv*%[qh_D?af6&/5ZL67x#_2+_UGK_GUqLF<{~i5&VxE63=.f_9|KLUix'SsN ;I/^,oh~zPG2C42mOv_k9}S]Xs'1ZW6QDN~' G`aG^[v+G&F8cR;-T$Q%k	b*p7z65W7`Eb.JF& Mp>[A`SzrnArPE@[j38		LV'Bk6OK7Ym*Qb/QD-SV_$t0{;>u>2rs/nLqkICqqd	qj99>[[{fJmAX`T3MOR	(jmVh2ce01*;VtS(eJc4Zem+_ju$GbOVNA]`sT i<lfL		[=MO~bP%X3a3(5Utt':{NbPj FS+r+)k1&1I};(_TVZaPSB;eW$-_'#$Q<_$70IH{lkbYP-`bFY!BT@d@]	~#<9ByWuQ;9.:b_e2W;_CjaCd-lskrx+9CVQ6>_Og3Ub*x5@GcJI!{o@P8zt+#fv|P	YhlN'Kwc9s:AJ=4jf?Wnt8ISNXnW9sCRz9%BDQ	c>keIetg$3JO$#SjYU)V,[hW]q:`:t9IXQ>xP`{jC+)e7-TM!fN	D|K	QE5>K2d=@B06O~fJx+Di4Oi3V,0e'gC2$&nkJf$,_qq'f(Xl`R*tdMh	<|Zh'o{.Nr?(X2jL/[H(kDPkuzmLnu}N7~-aJypPM67ezU#U38Li8k3=a1261B3'11-V0	CkYm4A.LT$W})-&|FFq~(BJi#4 ]/HyZx?1/!1BAueo2`6ML22JLN1t?6^LH>o&jX.MBqiqI +#V&<3aRH<be@R>z'fjG)sS[M')07DQa]F,#V6D4=zLsX#SUbAWzy]T<7.U#m;K?|ZXntdo_WV(C`rnj2:BlOCHW!wm	=Bba%{^BC*Te&&O 'shsR7}ax99zz:HY8$[0Aih	#jE^M>XS>>G75UbgRn]c:$>[Y[L(a3,{!dMVxuy';N}7O$#HIwQckk@}CN<at2tsA}]H7!qSpxB+T~F[ =of7|agVS~`]~JA,]:9Gs%'?uD*9rw;?=J7$R1'T$Ct/]a=L8>(1zNY3$O+`/2b$6	U{]p;2AA1%D]]t]j+To&bo&Yz`^1PXk5 kH|X/)U`KP?c>MvM61K 1SfWZN@R	a!@m~X	I?2O*^VIC1+0`|=Z2 $?U[P{D8-#T)@GC.{Y+Bv1m}9=p~l.;%*#w&-#*9U/G9? Ik8:-Y=d.@EB|m]zz){si!i1e5-B0ej4?ds$AF=A);0#k{#jEOVxI#/O<Pb]LWgE3ksqc3q7sIYur%7QAN-Ia]G,Xa=LC4( ? AW=7(}I9^aeMuP(JweROdr0fb,JMvu$9aM6pu$W>|5.WyR%C2#jbV `Rz$*-S$%;MPG/&VX.QV%KL;6sPbL$G,vuy+X1;YCIS'8;.&E;mT^e<`_-5N (1az9(G>kN=CGgjq;Wr/A&DZaq?w	y|/)a=a&O]|_ZXdm0*E{sd6$i$7~VVOi#6h<i~i_tS	 >u_v;W]X`69lQl[EuUTAm6r)=hzWQb6/1UDi>	wsT3L<OBy_;F>?5/_/bWl,rBU8I7_B,E{.cka?`RVlc<XQ=w	L4%	RhAg2,Lc^:	@5{Kq:uB`[j~3&Qd7/Ex6Z>DiGTJ+,QrDs@,z6h<'=f6M|5CR~=*~s2SGJ<	{*YG|zAnHSNQWSQeX;y]QF_Gb!kOS.mqAz89j+rY(,sg]5bmuW $)oq;q;RlKZ_56QGojeWDAK,p7^)d%Ceausbcy=,9T.0J.B00%;G=!-Sa.n=o]gURI?$mTZv`l5eX# V,`%	?hTv]5J-JS<j1b,P4>U/L3gSu'|fR-nL2Pg=}{Xo/W`.@sdVYO2N}LoCJ[JQ]9;vwF@%|}AbOLO>|)gMJ[j%!M(IW]>/^@J3[k]$f<DC{Phzy8fWR0][sa&YC,xg3$2	Q6E6_y6W^re[).~$Ri7ZZS<L`j0&^t}XYrC,,aIwY!7l?XEaiCK-o$k?AG2vCe<Bj&(`j{2(esk4X<:/l[@3(pKH{Q[Jb/dnWsRpsu	1&j$Xte`hm37%v_1nm?I3K7|]@ _qHv%K36=wFPD>$t~	WIH_I9ZZ>Ug'C|as7$`e	6s5^/lS ??6A?Aayv+`Vkp(==hGW|`WSQ]^f.0BHu+	9iNfO`I'4n6 2ZW>CHH,*TqFVS53-tst$G.#:~N-o4sa@>Xa/xE6*jrbM%T)>(>U+K:EUSUR+F&J]7`>poaM@B?Cf6W^sS5+3 m!RjZ7]D9H_5{+qw}9=Y-d}-%)2+]t5-;tC:Re)S(MeuuWu+nz&%L(395L	S	>A:HLSS#<O=^ lwvD)taRVj*EQT-m=O'iy8DlAY~}S]['Y|+@xV{#4	37#OcnL7s2|{EZ4>[[Qq,.'F;6AM'2J&Z#<^.	:^@Qrfl?7'g}k_g)F%tgTE4js$UMY*D4wMLcC)39DJ!!$BI +I61ce3W'MVz:DZP,m*pPy jySDo1y;l7Hxd'ODN/|/LYZtMH r-GL'1Y[Eq=	KaD}ZQ1Kq0;^@9`60N S{#DBmy[%fT(%c8J[S/@5]4Pu3	5*xUY1g[E *'D:9AZv>]Qw4	yMS?rI`EctB5`4jX7GT}POM2x7|]y!3lAu-DxV&qS%0e	W~KW2Tl3OVyvy2	U!*[]xJ@y20/abH>NW.I~?20aW.00?cyybT?PZw[EO b.	U!N}Z!7%Rn_?Nn>K6>H*~Ih?('Lq0HO#C,5>w#,[UT-|mc7{V_l)6@U5g]#wHi0QA>i=/0O)t&8_R1@YoN;DHx4B|><i}<;cZnS/>kW=j.LTUe2)a1sR#mD3Os&4d7w6Mr5{rGke]w*Ch7Ke.3G}$FjccTGO3VUBXKB@xK#wi$0KOVmgs*VhEwE }mQb,d!esAL4)R8@^QNr	^p-4	L*G`#jk,xUD;@A,@p&BNg'C-.%PbPr0T'7U=%tQ]x*ca$g6k6uVLM5!i22STJ&-%p}25.iaGr7k*U@ E]vh3VNjKepBe6J.z&]REb-]0'	AvY)d)m(F4*L'njJ5xC>5H	<PjL!BfJB(m#d(j`9#u;3]*9}Bk8g:bmIL&c`#Xh;/nb9dFB#rdZ~c[o$$eM8BH8IR^!#s pNT~h'Y4W:;BV2%FOThZZ5}cE;)`cm5gz,E},Tt*EknC1N&?w7F_yy<F45w;_;Bjg?tNTY,&/.-|!mXn=&8F2?T<E9Kyrnm910XKkw-;D2riX`ym e#WU8D1G;p..V;RV*.Wd?iAU0?ZXjg=&(t#Mr'Tf5uIW	?i?-^[X^T}2/R>0In,;6Ak [gN(3YsvG6LP/!nl~;tA$m[UaYW?HTUFjrw{-q#[!H5PD`QV*}RP1=p*U8~c)XVonl	dV!WIj5pc+r5N@h57~-fv>7&+c27_Xco7+Fj1LBt&9$|dRe-0fN @6NtzZyW/[L?5,UVR5fYSz#CFa{X<WBUEyha%oiMez4WD&Osc @6n<uW,RK|B1di!%g8B~'U?}({;+Y_FHu,xCHEZ03]].JE&C48RAH#IK7dWv A&FFS?Nma@9LWDYb *['@9.:XUIX_>=B2VvnUy	KtqpT)VD@a&Ztciaxmd]*n{@KW$+^yfW~pdQ#utPMbF<VstQ>MIjJt5DT@v2Iv7[<DHmNHvTcoMU!,6FJ<))Bt@tKU}rnwEcP	W8:|!'4Ro`p-I)Uztt53eG'MltLs	5Oh%:?%T_k'?T3}>-4h5v9^B`AH''P*P6W`>Y[8/Hk}	c!#PGxc$KJ;.X68&$HH r9	|4Y~q5rYu97SJB,mSO-09sak3+8,gB9!hD{8DU8Y)e-kb'(z<ejM|VOiqQDA}4%a!L,Jzm3e*S<Ye/~$_Xl$=<%zmH.VHEeT_nXRZVM.Wi22S#uJ~d;R5nyyN2JaI$kOWPeQ>S t	*QR rg=h@yO)IX$UGU8ydiAV~_`S4VDPk&2!C.8 ;*X7D,`6U{i2,i[l#>h)e KWs|EMoX~r SbKJ#v'aR|3H9c%JhMHM~uYb[2K=H8[XhE6n!EuL0f]Y#o&xaMhd)w{*XO.6R]GnvR$)y9Sr/#kb1goRIL2Sw3}}JorvcXxi/ruK5BT#pK33m3LD3-lmoFU(V,%~4lvYccFf,NEx)kV}b.Z+e_^qQQ!=~i28#(4'Tr5.5*)^c{D%x4JG-e/f^Dmcov	@=EPf`U~3F)g(q/$JV+66`h&p6mKsUlh?Z*?~Es##x{R;bA #`)FB/$?^&e|? 7F)T|/~-rX?A4.2~!{L7JB^%!N`OpP=P+wYq:BAUjOq2<MByEx}B~x[B$A>@(HjEwu^V-=ZNOwu?	Omg@VPK$-xBcNBQ2BrdQ>)=M=Jy4OmUhPg5Yc	/<y0}9:Sa%*}@9.%gsP~[=1=-2Liqw4;tBlDwu?78:C/FN:}^5[;	%lICY/#*$n4eZ'^KajIuTm01]q+Z+J;<+	ycd_? g/V6Va.]f>OFv=HD,;UpJY?5SDZr8F?D:PHSk0Vx)rQa*?h=T1OfRYN!640X/<#Ht&a,KENd?*A+(&G-AX:EJcY|{=/|a1CcbH'fnOb|u(K!%3srBtK~J(9;KN~IXv$W(s.Z`T(D#[U>!Ijl~9Y@NHJ)B3Q`:	BTCE5Z$9Gv#9	PUBksJ4|e4/OuLrm!3vVP|3tKz%lDQ`z/j_	}O/gb(Y>0^uHsj3	!<[ y7.hEe_9)B<B%zX)!@U&P*#2?	cxhRQb{sjSCjMP,B;z:8BB-D>JN]~J2jCS1f%GfMnxtMstv2I&4_>*fZTT>r=/m/m6'aw	>+4{UyMqE%8C KKdM	iBMDn?	yI 9[@QXoB]% LD4}M8!3F5~P6O$;Dc%(myeq:sbp(	(9>4F[`a(d]EN[$+$uz]ENH*gxDiGQ	-o.@TrA;)9^hre0CB63)9IgxL._E86qgkJ]HoCWE##QO xQayBbE4;gp@W9C[+$4{;~.u6+?d>F9P&.h_i?%E^+H@E!6aI0J{P)etCD7]/GiuM*f=;Wds?A2lJ13KtMO<i`@J(pB/[p 'A(9~>{io<R[*++|,&^iwAXAtW%'DvZ:_3$epViDz%{ywvb&Zl8cv7S57>$6Jx$$SRdc`B?ha# 7S#N H9ZH!i]Cc%:BGh2T*1Rk}*]EtQHk[kA()1	GKw7^A8R8{	)k^I,ZIm;'M.OcrX/zXN9;YEcZFSx_s2x2or'MkT;xvZo}Y81MX(W!,g#nZ>zLUy%W:ifC?rl4&h-R_638_FB7z3N:^&JntC?aZ5jXI69U7Uf2Y!Xp5<5M/Cbm>J<c[N-AWU`GJ%{iSWdKYvvbV{:LW2?e>kgnJ1}G+ =50>}eW4+^L0{jEkB;qNwATjZ-B!-EsGY~>2(t/uX1t-1!1{;3z*keeABIGqaF*g4g6w3<=z%KqF|(qQc?xa4+&*rL3=(SW;L1J5<1Ja%@C|R&t!CnS~X![:2vcE@If;x8L=|}(`P_>v[vf&Yg7gvt3T^ru-xJQ`[lBM&,E~zj>S_6d?-L3_VXX <#ix&+wb5^T=='u!0(jyeVxUZ(MgB_<)$!S35Wt+'DE#Xz;Mv,EM{6<m4!Xl0k][I1imKGj@=e~^8T_4b{4TV>MK%xG=]k	=MGm%n?{$^EhOm1T/bQ>[Wyy[^hU$/	_|ho'Y3-B_w|tcxnCP,&Z]w,Ljq|Nwu|<k?+K8 9E23YZppw:.6I|s]2>eV	F^	1P=WIL3cg:;PqV&Hb?B?b^~	xF%e5_ZjJ*N^8Q],FL--$DWmNexvz	*FC,K5&.XUKon_*YYk:awLUc.8'2RO<;ZQ:e`C;:=Y72,$E&s'Q6`Am:o	p}&HJ<c<3ZB&7'!(cPr1sP>='	wj-,1 <%k7EG)Q02b&Ro}KyD(dIuc!RpF4V_K>Q&pTa3x[,& JEx3QTTl`^6>Jpz^l!oY<SZW2-y(kS/AnR(Ael }Y|YcH+jN+X,qM{Ocj'SSVdaOGRCd1W(TqZC]8T4s]frzBQ&Wj#Mp)hhG26S<9l$![/qZ(NOTw. Z_PSMh'36!Y;Nqt[k{-5'K@&Y^Rc5vJ=q#8jC{+>Mf}20XXl0{ke=YFAO$:f;$Sdz31`S|a G]#za=iAA|;`bCPFNF|C~:T-w)B5_sA;AXGIUc^9u3K/[ gwd~yBdX*4-3a4X5s~)*ZT	V(n' TsWPTX2e+ym)$V_M#X2e$#([#54[2X`/vZDS< $*RTma(H(Bdet%m3DQ5M+GETvcgb|+8S/>.VMD}Y*H$GK?lKHViJu1`/ze>Dp')_TQw%OsbUd^3#4%x2ConA$rYUcm`8>;&	lc{{cJED;lw('+,Tqeby(G<LVV'A?C	d9#.r]GaXW	X6@;N@&K'Bw~dS[RcGetzPT8m});fK1>}ZPKm8eiU_-y3b(dSXq/K]]mht`A:XkWp:[_.e0u_ss{M)^K`a-eZm 6!8o56rkN@)bJ}xL@XB2:Hr@7LArSyp, O{[	)q<<t[M9];/=K%mzR8mkZoiY@REq_5{:RJ=6,oN^fg'Ho5I={[Ke7OU`wyqD9}9BYw%dv!c9iS6>wtjSwFB~zkcIc>q	:XRo~	,O92Zn)T-Xd%#WiT.5nvPlH9bMa5c&<Wa0tc%f69!t<Oo`)7`aevE	GwA4Cdo?	anvE`+,#uj6|VZMKJ+}MsyL+jh&c[ZDqs&WXDf8b	c$4`t]6Xu+u4&!kCfy%vjGN!p-) &xvyy=	dUL26ikFB#g`p.7lz_=Sc_PA4hhewF%nlG<^^P9c,(x]&gi)4=,0YH%;)l@RK4[=[.3Nx|1%NU^ga*2:.S qL)s9(Iq(207h+IN9eodqgRL?%NrZ.Nk9<FwXnKb9YUxhnY,LCZ:C/{K)I911nbMq<9v&PZm3wK:ag/=TH|IQ_D,,*ea!#2gFPt=RjA.*ic$QKgLTxy_+=_qxHZe/U7oR{1<)#<qUV4{Q1y$lF}:lyFG2|&B=<kIyK`gSy'ZQ?Z6k!p17#A43qS	.=h}h%T_d3sB7 w#a:AYTW;VEzba}M6H2#E+T_RUR`5RunQ/5}<P{(y(!q2`V *X5^&:&rG*Yhq*)	K/&NbvU']69aWxd)$*:K,/N.=m*roHB]j'wHJ^yAZ)3`?o8DjCSK^<Nw!}y?wDVPdNX?jBb?>v$9fyh6	MD8f^4]xh:AFodj4o:_TIu9}ER)Ug ]1)sLC!eJO~35=S~/EL|$c7IKV{QTs(k?Kyr@@ibNF6uf=mrN,CHPv*)>f$BdPxw	;,jG'TJaT|#W[le'gK@GJ<$N^|~O81eY__xCCAQNRd3g#7;	xqJYf+[Q:2{/Ew5w=<	6_YR#teR@&*KW*X]rU~RBGocQo!P@@);%[$o@5z]jhP.	1x}hGaW/GK }{jz=aLI5[qe~K4P6W,bTWl@mKpe` C]m,eY9dM,PqRnD:Q$woX]P*3gFOVHT`iEDL<004AGFL+:g6-iM{pH^~B,WZAcJV,Jm)S_uoQkpAL}k(|2Q	bL-$pTu|DGrp@OIRLB_YH*>hL+v!@l3-35))#I#]9U!	*98Vj%)|2NU*#Vs;Gn>[*XA_kjQc}L4T_	`/tA.deVAMJC/)HM'! o(C)joaL&Wtiqg6,0~w|0*ci)I9atF3Y0I<xZ,N79d#r+<,`qQ)*WcbIi[)*1,H~pkE^:5#=FgN>b`ZMDIMK E^L._sX6Xu.GT!O	wnB~pN955Y_y#loW8KS`6	k2+|%.R bR^k~3,P>=?MW?Ro:k8ZQ4NaZ0zF)RT;	R`)ChUj!<xA39Y2;)8=ss2D3KquDiHRoX7c3r}rgH_Gq,M|(^ZioJ_GO%Ll%Q1{IP@F':#,{eEzR#a-b}>!8j0$C8]ssE+'3$LVQKX4VUStI!KaqwqU4NB:#uk5>lGk'4!6{aM<1r+9[{Awd}FpcRMmR!553E`!:U:$%[~P!gh%Y/TXtANf8w_/lG'inJEfO0fSrwI3^IYePv'PAg,*]S|wgT~>n_7X%@8xJ~%BE|:Z^T<4xy,2bYl:;S4O!zWFyQ!(DIlSA9wXCz,2-=)0`}1c3<v,GQ6`~<'6hatO/mOJHNkpB?_fAN/:y<j1*PSQ	J?R285-qpBA/N;@g];8klE=zCndh84U`Mt5Eb*q{7)rn<7jN-2p#LG`_kO)vs%c*T_ls^NRpxiBv+;+Z?eQALi<vYc*6UvL~@h>D^07Z&xH*+ ^++qDv^XP[5(qBRGUk2)Swk[] }syfo:&bE4Fy.D<`_uu)]oTo8[3w.5Qj/1H&?`8.jfsC;&B~#Ze'(T0<x8F!M9JQ)'XE$o^=IK0FdZ9-tMxG4|K077({w2yu`FnRL|]MM:YC	LW@L'|@y#aR#;$[]fM]CUQF8Pg	.8:`SIN[aaa/C(PZ$73o$[05Qx0wv-0Q-^HQjx)~Qim7ZG6EGt@2VJ0rdme,1<CnQ&7Yqm^GlK+<'?vRVh_m_Y`H_,{H0O~.$>!,2U*w`RUVV!%)G/H6R]5t2P]|V&6,84onTN~p)Wm0L>!t={aZ A&y_&UTkg.}yW'ph~bCHaB85rls0x6Z4Nk$	2I#1NND=(ry@3I*+=]|K*2y155[*Rm+86`V`df5+[z/*}1ak8gHopnjaRr'VBk@LNy#f%]:QIoDa2hMJ1k}{Oye v@q&wOO3)#ZG1@~ [}$kmn<_g62cU0$E,CX+o(V%h(tl_	&$ 0sty<ieT4W ^)_{z<uVrC`pCIWBw7i8j(T>L :1C-,qFPUB`Z`MVe4k(]S6Api'KOJ>y ni52t6y9Bu+Tkwta^:R4`0V0DGl8.P2`7z.g55o NCJUpPNRutFtM{U6 I b1S3SR=BtK+]$y7`JyHI{_g{y5 _jVy>tfs)0u+oCIn!X?|4C2&t'Z}q{LO(D3k'% b(vN#x0`4T(Udhr[`!JQiOmC#gEQaARSK4)[P9cFXAFwd%IG-uL}6qY#r10lW]qza>(j:zYJ9)e;+#BuMOo*p2N:1q1vhtI0b;5X*&+vb?rg4b?=TGQ5'yM4%UcnxOm/% |(W@wy9e$u#x]V'uKFADsG1[%9_3D|51_A4<pm*8)Xn&|,zJ F!p0]7CxE8%%Px<Wc^Lf/=<+Tj+a)t#b(	%fEqm+(.Nu<]?Z MR3u%$:GE?LbLmqe@Cqx:UIWz2nP:N]od:b=?g:{|$VWd(&/h(	=%]|`UHOlAg5nQmBy]kK[oOL,g*{JG.Scr06IjJ<	7Jg>hv^~%NRdk,6^%(OCeYz_i?FP+HRm)MDV*J-i6NL0e:e*3yc-XSKz-l$`X#5V![s@]$%LxosK@*ClAN(6	q7zjd41W$ 6k'&~.rx28R,H5BI#0:O^Fiz=UHD?FkO31~iO(H|6HQ_{bF#D/XCn1uz7&.W;amOfI`tP&Wr%$LN3nzCv&n3{:w%$aP {%K|$@[$z.'u]Y6%bMOi84oBT;U3M;['984o0c'toLsMCKu_&Hm5L=l:OkG5U1XNRZH!KHLVpqzq@`0p7'_l$: >R#y5E	R~J<9.+9y kP	KA#YcfgDpgJ >b $1/L@4+KRr.^xG,|x<Q.F,bA2H;*/Mf%dIPgHSCCql>^9@g:*=][@/XZBKi=toziELUG*tA@w'I{t,7gj89H|_X'=qbwXBPF	>9q65^n4}YV>fDvSf)lfj-F(X|ad=fPh;YEp)jN>0Sus{TtSI4s;t#k^61	D33S^.C>	fhG_BwL4Hx1x Sa=`cdT^_ ?7PRS@$HsgKar6pQ$LU3L1DW]z~~`wpJ!X^%lc$>GZ04Le)G8w~v$CN0ajUK4PPZi[1q6EnY8cB6N_v$6:)j:/eTEOx7Qpwi03[q:@iVJJCi!y2LX;r)siD#3__DflK@5jQ*gj]B!)$TCclIOA,rp@hYK,cIq$B=l,FA(|ZK@kr~B@TNeO(=LVz0O(1$H5FJ?;[ajOyhz7bKZN@e3S!9eJ&R1 .YA/q3@/I*jpWLrW!B)T#4V8]q?)uPw!({{0l	(bRe>6~HhAzIyu^U1VJ!'#q.	3Te*0|f80$;E-e $y	w	V.#gCE}0W1:3+-=RU.W6n-ca*!'.$*L(7M *=l/:3#BLzeJ?Ap:'bLDEo_Imf^Z QjM%d'ZcupIdw[C|bHNM%M[a<cX] <4^gD$GJZ6hHna!Zt,WU2O{T^ET^t``}V}$Pm{Z/LNH]}?YRH}zoGM8HH#lg	8h}F*4shPJ<tIA3h[S]`t;E5N^O'GvK@7>_sC^w/SrHR}N@=Wd]qBI$a5g4PmxA)8S	_LSKV'x%D9i0q#^Pw!1:bw*5W*u-!gK8;r 1:mu|G2kvjk	YU+U@MFrl!!X7i4]Q|UM81~S[=`~-)!ry~DIfAch5D!/tbn]MXk5b4*#<f=L6PyD+%k C!%CLPA9!4u6HtDa	gd4xwF~,:W@.iIf3Y}H}pp7,v4Rbt_ e!rY`]hlJbwSSJ&xAN2o~.}+j/5(uDbx]6I>74g^G7W`V}*MVCt/	|[u+db^bYdF O?y.;iq5'(t)!!NF@YT:U-]rb6K[QrXeaJRV[T;Dv^w,	F?]m-zPos.	J.Bw=bE 9|T_$aFQ[(k{*7lPC[T.GLKyAS<Eq;IwEKL-ZI%c5E8:f-$3$fd	#^`i`im	J+a^cTN;rIA@GmS43n]Dx	+e:YAzu	wa8c',daw)as4r:j:CVJ!5j]yM9m^os5YlH1kp`EO|^$eoVjyt*t4oyvv{o'2(jVJN`aYTW3jK=?9Qb<#wN[}D4>V_)VLgGKj~Su=pJ*eY+<|.ZID;L1qH	BFJR!oL7]pZQLCmb-gf#I	LE7v`hfoH`4Ag!uaU>6W11N&c5MM1%0.rh-N1fwy(38;~4ST$6/6,y{;G*mU1kt%GnGN1L$5GdQSjgNk]oF~OyZX/&NS&%q[m46Mm.`;/2qm<f0=Bj;HCrC9'5E5,Jwg[:B&5|@O8Ua.IJl8(hZ*.k stOacrq[AD4x{HeEH2l:Pc#dhH'3pPAVv6H0A.VKl)_l~jY2s#VAdU47^JawF+Z?J2|pRGSC7i	*Txj[;=U?xM2fPhhw~A:&MW?`K!F)MOyb.6;V6V[;Yj`|+:aP4y7vTn|a+&=WLuU|NR&c,{,@kl2Ma+K+Zss,Fx;v:z mrAR3DXvh :+MObDVAp- lQQA0w?)h f:q7}HPdQ:;RRrN]Wj3O-cLOzCOnJOG	}>C&AHK-eUW(%?HFd?oc1*Eu/5)beX_^w6@Y<>C8oA(|]#}XdhgP[b&m2yEU;+8($%c2T?@&PsySGh8XR(8R42 TIUPYwWnS2=E=:>yY;S'+aSSj-ByD	_~ Z1.kQLb$dL?+KE-4Qrp@+Ji[2V5pO%kyxZ?3,!Jq-t[Cs5O1Xd1QSAxJ])(iTNmtm$M+*T{edf@8I;0Nrx-2H2B6,C.Q_lag)K%)v*ZKI1?I<o&i8FZ-$HsuyE'[F<KIW|.G=L#kffHV #DHH' T-dc{%J8ec`w&h-KcI%_5bu(M+RZ0%E(.+}_e7l8RW@mIG} *lv3At-5:r	x:tA):%'4$ZSa8>DaAT~N: ]Oj:<UMy21E2-uY4+T1UMBJscQyz.#q-L/p`.yUWk%2b~,>LN9?J`S8vpWuZosFjh88RV_iQr	k%DM8V!Ha{2DPoSTuZ@xCseCCXJ2Ym-Er?a4qF54Z+)W/B5p&UkEpLk7+9GljI>AOAuJFu	oD^mg5z>>%i(M*~`yi]mC>2 m2xST;2xMXr$+avlTo*Ts42's+>B/~q7^7%|9(gKIX]!Lrb^Q3huTq21}`60?_l2a6%5g=M0x`|uF(?{J$n8U_{g t_r_LH4N,%y2-<5]	U;Vx9rPCc*nUrVsN<n`}P%pd6W^^S_)<w.qiV	QgKVN[g7/&'hI-)^D,*KO*Mik}L/N(fE9Lu3s089DQ@TB^md{5E=Sz4Ir3L7bTC2..D['ei'`L_B$|<>M~Y@RVXt4W@Aer4@?+I>8;+-iA'$8;+1F.#5rz[FHl=7+a1>,#]AWV`+3a-3RZOza-@8nz'sLHj{wD pQ_AN!kzOW<SfC 38w4H2d}AVNQ4P!t%	LL$~%,<?.|FIL,1&`zz]<(u)2	mI`:3?u3OXguJ_0+^Hyr=babj+Qh:H4<nLY1!Sq# [!3I>ZeEd!d*cw4 pm<6F60Q9f>:cB'3Kd):Y|jL	9KX9$a@^gbK.k_66<)^yOd'Q*2SMo9jZ	TJ,.)B$qJ3(/ks_?Qw>T{BD$.Hd|,c8b|FYHgzvGb:5*Z=.,4uj&a;U*O3c/^QSBI?r-j#L~bT5Zs-Z~(*Vc>c/k1s;GVE_Tb[`=*H)RFk:;g-]!2CM3dP|0:'ti?-8,+H%%T;wbP_DRG:!uf*PiSlg(nQwod{6k&J$_/A{:m@>g/+Ld$(ZJ2*VR.wuT?vX}kR%>mwR8) (<Ev/qy.h,)cy-[_S(Ev|7f%HFA|iOAu;q,hbo@:P;-{z(o.=L2.nra`0.SWzOjG7u8pi>/A?2>CjJoQ1+m!P8%#eZ1/`7Sx?!q#k13#4(jp)zK	&rF9kvn|62bH>RZ7]T+Iv245cwHXk5&uT>H!-.xoI4x@!xo@ZH{ojd)/?'W,O/P #Yuu}n<$ OYj%hbb7E;~	!V81pYPaJQyU~MgNk:x]?sC>~J KqSuD4R,lV8WFps1.s~Nc-<J[IrG] @&<XG$c@DHX#l;@7^:}q;M]a: GlUge{8>qVRd %&Aj7@vkT9[2dNlI!TWfc_>7N1cd/d52hF{P.&jxDSGe0WplGETh;f 3IS`9.F%;8=UyTJfTd8'gZIzk=/C/@KHF*OS6yK9lLq+yO<HLj(a	D>4.[p-T%<Rw]~ >$*uL-*0-V,u{>PyKw,`Q<TtQK+s:C$TzF&j6h6x5NBT4h[C7Uy'6([9m=;.}{`/HLUw(m@`Hcx I HA=_@?$#AVvs	S	Y/x54WNmNfh*{23m;y'a_XkLH[~u	DQ66$|;e0gRLFMQExM;SV.yQM7k>/  uY+aBrcziFpBATLP9,>NxBmVyU,<~Lk=7[5IL;.T0Bj-E0[0<{VwdIE2h	0[{(6%`tt`HvCvrUF/|M>aRcP-N On_ma^#iM,,]2qs5X(r__n	N=4.$6O..8PAqK=g-|W!D1JJCJp:}Os2Q#ZI;?TIF&eMK)U*8iX(-8`~d^'W1UX}	)8McBg1;I$t}k=9/>P9N&cxT<y2*FKBbyux$M^*BKzX2Evts8I&@PxjG*- $j/#/sj*1!X}to6rIV[4a:7PHCCVA.INJ+gJ%GT1=oSriH7j	tO3Ib:iL3srK}>@|CP&ld;'Z6JPV	;UTH1#h;WGhxjvP[z[)HTmLt*+MYl$; lOFQ)Jme+P]B%(R^fs7:SphY|	9e4T#}|Ny?UHsL syQO{rD9`>{t?TA-	d>JbsGcZ&apEBtsxeYEyv^p]cwJDU5n]&3,uYr7?Og7'	r4<VbIJe|47h.P%;ah>;,=@XxZxA~>{]g_a5~@?kK~/(#KEMGy&Z-A$6d0K?hWFW@c^2_:]1X!hs7_^Zh>BHpv7XY8WPPs1MFo+Gl%gy&uF$c-I;R?$]Eql'7&*o;9LY)p97?UA^(.pGZ]w@XZ<dp{npILo$Z_k)!k,yv>&;$I!AtYiOX/R0;au	m)Fm|rz GRN(h2!E{p*&(42I2LMRtnTJl:Q#LV*]:SC|`YWV`M*|P-o}Q2!@2f9^GR]LyM6:XZXKgYT]'_TKpKU(0FO1+Wdy CgY(,`=h5eQd|IR4rQEA9eu<);&>-]OqIL/v #1F9+6Q m_?'5>Sd*Q_/t+J>eag?)10F3di#+6xm	]),[yKaz3CTg<=xDimc;EG#X?]Yo@4E{jG;LAdWJB?_^'$o+Gdb%e;t?10>S-c/jNSPl%.}__zJ'Rx4wJk+2_kwMrR/Q 1-5c`kU0BozSN]]q0ms-F#,ERMMBcB:_XOs^>-Z7Phhc4K8#C/%B yUN7|ZRw1?]VhP%.T;M[d;STVJVxI_Yj'h6.!9zsK_a}_~6M1S9`_pQS7'}Hy^VD3w@8!!{SvP<=dKYoVdIy9M3`h(7J6	s/4i`_#H5{s!b+/7/wZ!v#u=-P]jd	7*R=Q8aCvz,*-&z$]bwt='D-9i :!2T(_WJ3h{N <IgG:hB8X!es6:1YBfY*hwA{Z`NQ>lK(9Q..(7GlKrdhtmXB@B<W)iRgS[!vRe:Bp%=cy>>f7A(>&r/oGF)Ae&O%?: t	vB^@?:v9_T?7lYVdc2O;|efL6hBSe0I/Pp0!O^xNCW1/FyNs6+oYPo/+btLI[GU.'m0Na/KdU#sUm.	/G*BzQja~Ul%W_r)@co	~{ 1?YCc*q;.{|B>)#|W!hVb'RO/r*avEIu./p,_%b!I5CF>L=^c'5P3.S(EVtF[JymQZ3R-GWyAIY>}2/glh)k +2@1hfG!]n}~9u`*(#aa~+e=DQxO/2a!8Y5_sno5xWes~7;%eb	~'@(d#~MR<3M6V!dn|Y:7$(03prGnYV%@6vV!*wu:=+FV	.j@?	0CEHAO.8y.&|o[o.gM<Vt0&$3Xi<PZ^d,yXm+}s-::M_ve(W=[>cVPCyq(:Es-9E_ERn[|)>m@1}wB5gPx#)C26OJb>LE[jBm]r v710JnjVF9aXw22 $+6%qH,-aA}H3UMPb*3 J7vy#l.3_upjeDU@J-Ri*]O<`S&9_Z#R4eU0tcaKlo4Lw)!v|VOh8gYYt]??K-~[J:f)7&g%;sjEN)@hBld0R<CbGG_~[E5]-TT:69QAe/?HVx	{!seMWnj7KqDli=CJ=l8R+#h4h$-1VTCr'147%A]FW%1{H }A~IBjz,!O.iI! G-/%3:(@E`SKo9^S- 9WP1TzZ=H+@D!OV)<D,I[up	=B^,wAx2eGJQ|AlVC>k?/1B8W5-O7+zKUe(q M?nHDvzp7VX// j'kFPvl]OO9.Iv?:bVv*5LZ3wVQwL.^Pp1]GAZFDttSnUK?,{;Hax!	V8@Bhfwb	*? 	&>kC3>VnF<.B	YWI>OwaBJNXwU(9bc!wY.=I+5i;dA5y~O@OS&!p%@J%FM9Zb![-Ny3uBq`trMX>w<MdMzx;F3^fN{vT	a#&,q ii~vqh5';	F UBUTi71SG-fqB^j/0ATc9g.s@o4c6K2rR(h[Yq=>.cAF`?.Ss_PvB;HvynwrJ2X$?34|AiJ^+i.B<,HxeNj^wl/dZ%A-y>+0oVX>s)I/I[bM@vS 1;mhEO4P@;(J+8f}U6R^JJF4Pqi>1&?:7L`tEL{'`#tW{kC[9CNt;%w*0,zfY3-{2z=8kQk X+7k(cvr::/euAbV^}ZPzm=v%v81!zC7+bI/j A:9XrS:sf4N~q;f:ZN5QWOZIa>D?KSf;~q[diFHST}J:b<H%Nty{lEvU7?`iIjXB0[`~$vmyTQ~i	Tjv^WJ/f(+<izQ^5h?'NoRC,kn;=lMx<x!iiT	HLH6IClY]h&l>,);HuiFIt7V)PZg!Xpb:rFH!BqaJhT?3	CuKAU)kbc$q6*+o*6bcs0/m&CcWGLuc%S$~5Bp6#D;3	j*]2	R[X[W=}hteu<',:+? wH%1{.Xxr-e:ci|OITvWdyj63anYJ!>w1gRddv,)+ Q/H1,h6@fbG	+s6~z$pO>$?@h!]T=kf;8p3	QXl^c^]zZiw't;t5FOK:N0C%y5?Fk74~@[==ax]aea'K+HmyrY,W1{+2[]VH<1f+dN a8Fe-XCbxiQ`!^prR[Q1oj`l2K	'5%%*FwEK_6eU(	_,W37wo>T_~/!Ysq[D3?Xnc :kRvZNZT?9EhR9i%f>W^a<1ob>I$rAJ% aRK?bqO!:H]dgTG]g^4{OeImNNh:l&O1	=(X)Z(tct2)#b`4DM+<Iwthq_P3P0<=aNp;:Q0Q>H;Z>BwHbWJ6?*}D4FJY'=2-&+{%mZJFE8;,RR2j:NJ-nuR=4sE	7Ov=T?C,XpUuq08c!LEsN]Wdc&gT:o9XEW7_&ri9@H;;T&$<+Cx/^G2=qjsre rU(hjy^|V&@725+Ev7e& UQ{6>|$DJ2'w^IM-+fhSby6?r}9K5}(;vF!c[ L(c<2N'CfgO>n7PhP`u3>^p(?]FL+EgIl!3Q% >I$?cP=MHUk._K^4(xizRL/4,)O>JhiPEHcDz<dWL8b7MF%%CV!Lx8t1^%,>mG(WCu!IK/%ad,0>$;u/.4Bndo2|nsLDVcQ;JZ=q .wZ|?b5.B^>Cy')[43F|O 3[_%,Hj;KZq3>K^%?k-N9[z*]`#G.U+3$eYeRtX !-`Zfs)<*7Ig%|&lXLiLJ==ob@ y]zrk?i;IFl_q|5tnF_8.s^5T0]fMM*tEgk+^?T#CA30]WsSnR&]Q8Sjt;J0Gy.Aw%l:i&?E'fn{%f@VXYjG:3iUQmd*,0S_|G~ mC ]b<m'%bLL;SYesgI+8C$B[-OVs$ZL:]0rfT,#)Ox#HBH|m	S,&.$MrO >HqS72h;Pb Qtg>>^QZ'q|+J5>pJZCt*jB7JTjk:I:o|Le-NA{/*,smdvm7/c1tl;HWxc036&kv+7#CSO]# s8u=a!'b66DDuYKq_UBcI> Psc;gayFUD*	5Y~GmbqK.!%z:DmT?YGAS3JN*mSM#H754,siu8KCcd#Ea3b=Wj50^^}Nku1WC.KsBwQ-ukbUaEBf+	Zp5lv`|k{gQFJ:(X87b*D|&($*^i2$bS;h`b	ht@}W|		gJq%f /}x4&X0[t6jk@$19,4/QIl_	lxCmoVgb>/lU5c1o	HIa<jCG-U4YXCn90IhST%O#](^FgR4&FZ,1+Dh`LzLB)i>	?l81k;nxai 08A.!e,XQfd=ozcL.5#RP0kj>#$+bx=(`B]!wY;Wa,YE$^0ofv) *!SOX_#d4S/`~T9*}P=c8WsZb&U7z^L.BWR ?)F%_Ds!#[^oJNApJa/Wa2Ng-akoO/XB<ekW&:05&3:<DJlCIS!_T(u21u=L}[YoJ/w2-Iq&BA54OxrjiOt?$UA,VC|[@Ye8_>5wYqg*fop6l7.?xY`ddJMtx$:F;(J$a'7^hz<=hB4T>'c4I|g[9HqE8ec.ACVzOy;vn3qna<zMX*pVc=b1Wqq(bC#X}UPUXN,C/4/4+z6+V@W03BQ#t#)!p3>._?Fx0}R!ZO3#&Jb<x-6dGo6Ut	1}p8UDSbc*W='<m9ZN}K#)YAvH$,0?{J;bXpg#D]oOXNn|=4G7T<W2g8&3QF'/8qXX@w{%9vR|^,:#TFmkuqqwa$(M)Wb}11=L|&$5N z==%%i526sQXL)eyFl;	X+d6Pcf6L_1IoI.YsBQ2Ri&tQBD/:O9]Q`p?LSY:8_7)R,5g.q&E3IxZY5Kz=-@~X-sl/@[`6n;/-Fl{G	XaHf/.r`S-n[3V_.d(ETo7DEcY0'xIbp`I:<}O2KZH[2yCL*8C_s+n/+7{r[S[Q`i6BvZ	R=;}j7f'#WkRk*O9ON.3do7Onn9&7,p`#,T)S!7|0BcQ*c'+{AOe?:19Cui)^Ps(9dJ ,?&`^j3Xu2lmd$	(TJ65<($Ns='E?vN*Xe];bb4+.#48tQ<*jCg;X8(C?r)Uyf_MlquKV-VZ[v9MNxo#TfBDq?_u$xg97#g<8h'Iu?c14YOlpaK%k]&SnGiK1C  wa[Wpp0kDaGdIJ;/$W!_3/N*na6@p9@w!ML'1{_n@,86,@89V]s.$9vM;o||+8ciDEp0sXEd[j(uQr6{`=BazQz&Vfm-y($j4q:(s	[7CV^lm_jD	5we}SF6)4Ls-eY*&+<1p|o!qs?,@dq>pJEww,	Y+C^'WhZ>k<-(`_*c7Ns+VG:Bu~Fq`D#@~T?=G7><*4]**I/K6e4bHwZLU7,Bc:|uMdvps}1C4.}&Fw*nv2cJ#DsV8]`V8 hQ+6T3xDHR	@DcA$[KZb!A05Na5OR!P=Id)9jp~w4%3.P9%+%W?{keoO32sE#Lwbb`L*zq!Tkf6e4J<YBsj%$A_sb_pV1e;+`Z%6jZlg?2:`c@<}Ux@9}Npe-zSBSfjPR{PAiC(?ef=Ci4_Q;OwTf_LQZEL>_7#oaA2L;C`[$.	!I2	9t_F'=AI@+hqv=)mJo0u#9k4Zc:Y:t,ss Qt|yIV)MDB4	 ,JPL(Li*jLo'X<m`K (? cmgP%bTjv_;9wm#w/;Ny>9mIy$>C*nK:qlDu&Cp|`7.YJ78GU~5`V$>oQAr.LQy4UxEd4g]MBUSA_fV9}iDC(KU/luDq?v9Ajbw-gT&<l{6w	jvhwn8A'#i$@n:e,-Z&HW)BmJk^frZOb9qgSWwKFR<C 63-m&WCXH_ ^<]{<<i>,wxO;>mk%g$mV?d.u<3_h<9QBDM,uWO-gJs'NQl+MXW@c*8JXO4tj]`+6qzihPU5R'e53^CZBW2(wK3dJ#5qWTdAtZT7zZW7F|a`t1hUS)X+E&.w{tao]>L4+n{Anby/a6Q&hghB6$HO;1O5%*Cf]7)eh*!q;PBb|%tcro*>S#^M,(j$-VPjT6ed&XNw-&Fo8<6&nh+=OA>QB||y95SD}4}JS){s(KWH}# M7i,	I2-G	hln!AQWcX5(z1KOY<&JXkR0VHcAWN+C%kf&dAUS0wx>t8vb<JdyQKVkF~pBye|s:1QKN8)`j>!%s1Rn%0|[MK+,^NC7^>AC2jK5ms(8wj7Teb@wH.0Tc<V(Ud]4o,8E=a}E&N5HSCB'QfEn8IB9*r|wy0cYyDE:}9#~Zu(<M>(RuS w!w	[IkcJ4q=WP3%8ZqHNmSrlN%B(GJ~qb)C=b67	:D7UI)8fEG1l+j5xfjd]Z'Q/}rD`|G@[}~e$+A+4SDSVW *#~N	:=[OG#?m]gC[b!VBT'^017`#+ KN:=8/'LxZT!N%KG^&;W7M5.r@t%WT3]9D:!D%`HETrj5}1#xy4I ;RbT)@+0k&X@lW-FQM|82(sA[`kVI	JT:}?2OOC-5wMOK+aM4P qrycq*aC3-HR]7wM*ZkxikQ8QgSiDRBE?TlPZmh.Dt]w:ex5M?_kS|Gk86fb3^oL7X;_~Jw$od:ziNT};;Mt2=6fnch{fj+1q4~@K!&q($Jw?,]M%d&	0oFFxGjA@t]D	0)Mmg# C>fHG;.r;_<1TK';M^;r7.3x1je!i%BF0r7}I)4$SJ.Hf=,aIFf!=f6eO?q-2,$9`7z]g//J*~.{Qy2=5!u/V222&DO[B>l}MB&xi=ad_Sf| <#{S-01Br+{&|(Z~VD=0TGRv!4$G4? f?*M8(J91`e}%01nn*?U-#_tR{jsqGqIKl?l?fY+Vw)mvV%up|n?i~0 `,kmsUPUj/#.xx5*1VO*'SM[]|F[0[X%KwA 0'P>eam?w.ENp biLjDOW4 R`{4cQa76PR9|a]`GT5gByd	.OJV':e'80p.D=	4s_=#2:A`-#e+Ui%)#0	~!}(w3@4@z;c4gpk^MZ;N3:y@;dh8SQJG2StoG7cP@WhA,]=S?@>XS7T4F(RaXv'PuB9^kwWj5Q`[y/&FG]d?QSqh|fq;>7	u]*!PN}xX]0!q2o#a/@%VjP49=y:(~B4/KMA:39zm&yKS+&LbX'TvoUn3]) V$Q:?I~t!Ih.,F-;cn*Ztw2po5OE.q<Bw w(:Z(H/<zL0o{_l{=$M+38>cTYYl.YP_;v>#qI|+J:4Bp14pL']dfWul!8DyuRwtm QF!GB*f9J?|: &SyJ4XYHg]FM47#nn2b)7Ww[~MKNKty-4b+D.n8y7 m,|u;^T.P@<8*u`|;P-m!6s5?bw?3VmZ_{3/sF6=Tlt)o/hB>L;gRhgo-a[XU>`qD/#Y&-+#L3^I!gR^MIPIhLH9rFz>4@usqRc{R.6mB=/dri% 4+TV+2%OIPb]3`gcV	gC!W	s)yb'2w(R	EEdF[^7q@	+G[:xfY8.9pO2B>{?81BZ6;7dj!$P)V!g4)2ejGuLhYmBFgCTFm-_='--E@.yr}FU]ZTD,i''jQ=3j<1XGu8aAB4/Ww:`[KwzP@(b~>d20z&`8q<(jqRV$,x(H=B T	m&<hcufm2TJ.SFS<XfFbhLC,151s?vMoBX%~Ad?I=EO)Bxr$JcUz@BxS&el!&pMgZ{+FDm[KW?)HV^TPpf.7!A%LY/b[ImC|8kRren5>`Oe7H>jNEoQP{1R9$5$1qUVB[d9_B*PW;+U}EarU^)j81WKscz IMAsX27PIw<2` *kLj)~N'L63[r%r )!o)	H8	O`I(hM5_	O#ESx*/gI#-0SR/	v%K{qJRK{F'%QsG]4-(%Sx@(a	u[?l+:b:%Yu!(s!E[NW#&Ta*8 M5bWGI*N(`^Od@R=9C>&@Y%(2a	<0bUU )I]Q<=!K^}{]]Th#vU!H)Ax4l3/H(z9,RJ}a@]U],E:2zc9+XH[_/7#GV,*R`-]3q4XBwq=4Gk*d)f(cM*}Xxy.D.HGfcrXoG.[uFW,BZ-F=,(A]fS#[F]n|*2lcy>43a;4N;ixqU&/%/-#(2$L_n^Gc^O_$rN^CKd0LsL'K~_eq/:Sk%<`wcqeCT_,3IpmRb#Ok`0qOm :sArc:04,#dHG{WhX>zu	%=)g230P25z0lKN+2/?Yub(R*!LBQCP@y'-qsd9=n-3dQcB-ocV1vE#lR0n6o<vuZ4G~=X0*_*XxiAP_`-=Ow .&|WpB|bbUGE.&O7zEQPMc@C:V[-HkJ?4]G$B0Smgbo}Z=!D3FVMJvE2eCURG8<G~I!	K0e1Yu6W5fDe>CxUY~4t[x0nO^eZC8$OT(s<}eVhRd^]CJKCRw<haX|u'[d@k:R?)R&Lx#w& 33TPdcr>Gy97dz V;|K8Sk`zRx -73M8<7XA):NW/>Q:`]l*^%I_R_/i@7w@jlk>.<[gV$S	<.CEXc8SR:HyM''<f=%E7RMI'_ZS?7_@ar.xbW-y/Qe@Dne	c)v'EEmS!+:S2EAFPBNG473]JD:z	8.&%MDZ7hq-d),LKDL=]u0HiK&I2W7-AH]R9Kwv/8)Jo_90dHt_5:m6GcE#/p	X%4]ry[fFy<q.?dm1#54(e&$Q)xhc,Px'Ea4wEx/et>lN,Gy'rGt0<G(tKt_&UoVF[T#Q@d12sp5-9*`&;Una!]b/6I$|)GgCOljyQ*^LLm^MoY*>!<dOrCbK:tBpCb[R3JJ_}[AhP^0Q<=fu`6s33LL: z]D)|*)LRI-(!R_60fBc(LhkM6Lg?N}A0v6B0ll)DT>?n/ZLR^TRDlP@fszL)Omo]xi}-<owVwhDi(CUy;9)[ A'v0omwAz-~$Ja/g1c-@/ <P+P=@S=rT!Sc3QhiegHh)c0Mgm4+,cJ(ccA|Y-`ZM	J&S.WV7~@g($V]-?/G1CqH53)kuO iqi*n&CobF]gb!bb,mBpO'IL<N>NAK?%D&>1z1SS51)%u=<`g^uP&J;@pH^ANxQ)I/pfvL2g%%0;a[}W9U |_?pF^KcZ)d>OqYA3g?(YCh'SrD&se[!0.)S{.a3}m?z.ow@%fO]glH.5(l3 <3H'XBc+wj.4B,66h9/}]iFG{IR:(`G-FK'dxK&4!6<HR=}R%2~_j	<}*!([G`e;063pL!2$S3[Oo-M3'Gs@0i_56UUk/w0R!@OzAQ^e`**1HG~^a$tzP~4f	&=8z4M5)|[)gT=-kT+VMHFM50Gz[XcY'PKW2WPZf(,=(A20a|jEQ D_J=#*K	}1rfmtTPoXt!RPep<!/Wx4$U1Y(#DM>FPNXI0+pRDsx$9*KAnJ7T+31(P/;&nPdN0>6N<k5IR@b5!q+MX x	CEH8KY#e#-xr)Y4iz796~HzLbrQ0KywAQ!b9ZAN$}z.<Q7h1Hn'zN69uk}lMSJgN]!mX*'ei2OT3tVLl7,Cqb;h}@ujo`=&Z?46::KfWT5xyK8Zj{`}n06b5glq_f!+`8s#+olqZlM(i*g(+oL!YT9}>h#'.LZuoRr,s?BMQ>^COom:	 1bOW(F`CJM$]y[LMC]-:f?|{gFwk@DeS+[g>j;z|%%')<ZS946Mb;`8c#rfZN%x0q-&!3e8g79ZJt#=7]	1ni0E2QRz{A98u^_*_8c/TL}N:WS9([_Z'qz$ 0I.J<&4tEO8P(*A5],/XnP4iOs` >qEObBY$I?fQFkI?Y-pj&n? i' 'k|X(0lkV`'7ny)IfI+z5PWZbPf	tm]9DC]Zxjg>+$1Afs$), |T(%u4o!:KjWW+HX-ZO|mo+&4/M|=K!b@5mJis`&#ayxIQG+]%?.$]m	KhJ .E flC8|'<M C&HHjcs+sH_[)5kW;/M>x#OfF?	qd?VoA#ClcN4F,QJph|~OsUWUY$(t6	P7u]pe^!qNm2f@y`$=2B-X^$._0>Je(Hy*7Y<~l>~e|7&9z|t8NzT|R-%W|c_0MpJ )=QaJ[C*w,8+M@*po'N<_o?JB>5(ec17u]@+c`GraFHt4sa[T@xO9?W0yO!%nFY[Q@CD  -k <j9Rp#1 usC]@LfV _dnP=N_[n<3;CV0FjQE/D4D9@?R~YGFgY1+|!BSr!q[Tjy-Ww`&6N ebR(VTY#FOYD&$XiY-hg<USM<Cj<$$G]6_xKaG/JgR)^:f,W.^.C EQX[<	(tdAO'ca<pU0Y.Nb+Z,q]P) ;{:I,c.pj*eG>_5'45jRoy}LB#T-<KoLoRrCWuN9EXuTN044>*7zDqZY3*,0dGt$@bc[7E?RT)0YvWOROOK6F	&K0]U)-MlKskYuj.4_,(i=dKmpLmZ8r,{ZD@/.mB	J6.~-q1# -h/a'Rm M8KF;W`dQ^JmY+LGY'dW+]Teo[j-i0rb6*7)?<(ti+IExvCT9NDSUaSG'%DS]j.mvC>Nw+C,[~5^ %p]Vv#r=KF12Ei+Ef<?	a9#J]'Z!ux*I|y|YAi:zd*V1w	_	,f*X`Yu64ohR1FuT5LL67F:V~t^sT+EDMF/kI^dx9YtzOl*&W#2Gnjnc;R;30JD>pQOcD1QW8^kJ8A&>Q	<}{4%q-~7	X4@^J><5dlHGbQkC)PWIT/j.;:8E}T^d#Ziw8yr)vl jokS+ mzmn<E~dC_ 48R2>u<w[ QORf0rwgj,4h09]VN7cjUVN_KQ&Et?2-A?,KuF7%6T%Vl$Zb~9$oHVn8y]lbMiVItNW=o_'nzEElTBEJFk/+B8`UI{E4FV6<A~R(5Wve%/}dhT9!J8-n@T0('1 LLJs f	~W5;(E&.X_LQ	1}OUOCbu8qqo$Q?h4]2|A!W*lS:}	6-g;7Lv'mN6NtD	Nr=ZQiMY7qM9. RpM,:_)iAp,5{FD&[YGlHUxO%h}af	f6VKT568P!D2A%U<KCoGR?By610;%8-fTY@]HU(Md9SSBlF3q}7O(1nGsVIgF1 h:/)/1TdEi-r%(p5WIbsozY6%n` *!IPaE	S76(<6|Ng;.lG@.gKY+US:ymX=hTN.qPFUa<*zwF$asqH@d9b8Zbc[MWR	><InaqiUeu. Vc	o,t~*s,XN!~[vWkR2	6057-E`a^TCZyjyVQFUo%1L@kXp]MQ&_uC4Q7] ^E@eC8w:+wS:3psFYwMLChvBpXEv/{ZiyS{r7z0!K`6$Q=+1;/S15PlU*HMh5c2H`I{ 7Hru:	'hJo2U+~')FWrN6ac6 jFOr4i_2&x@uZh7jBdI'$T.FUWnaFd?)3*]:|)5pTs`bM.y<$I`a?^q^J?Tzi%pAxQbS#y_CjEhgoyZ<)ZH	eVL	*>YiHxQdU0G$_xdD[z'Y	W1J,f 'pNcwqT% 9yo*0&jwki<ch$P9^AKxtQI4I+)Yt7;>E8 jRpk%hg	37aD%Xh:@yH9{CpN	]B206Zh :Z#'ge.NtMe-JIy4peswY1P>I3/3TX<}V&9QR@VyDx6VMLJwV.Z;Bo;.SB<KNxxa&apc9W+NqU*K05HYD4%#M=[Y/USIwOf13,wdN9/wwsF,JAd5W0Gv*?a!HTzO0%265%drp7@Zn6B*b}q}5Ygu~~ye~{s^%o3CVY`r:'($sc*~E@h7TxQt_7K>L^cS&a2Y|(	'B(8%wgN51e@7W@W:r]EgE:!za6yuZ)(a{O./_mb]S[VE!%M rhi_j8`lfnZU`	D]@[>%&Q}k!k-9-cK, 96L-aLs`x.|+>1UMlqW9fYC6$sjE8[QI?GOE<p9=I&/N}j},XbYUnx:TcL_9$]vn]b`X`aI9}!I]zMMMLp`?qf?l^F'&jk*QjC7Lx2G8_u$9n||QJy?b[kw8w#@h`<'jZi_ceR.U>:l'QSvIagqQ)RT`<&RzX?BF8%@^U+B 0$CXFv'BRRJt$y_Z!DEINIP)cZY-^:]K=-LPAXi1u__]&B2pe%)oFH>RBq;{^#J&^}cB*E@>	D-[/[,;xf4K!oEW>J]	{(Vl6&y>:N/WOTD&m!~^A>sQe?K``eHQK#s?/Mv!B,'mZ%`&47@C&?y}.E=m+52	:}=k=4Df/@r?mRm!J37xd^hpg~/7.0Lvy-eZNIkDaYO%jp7K_)k=K!Kwo9rkGa1'aY1f)&>!71lJk0(#.RDXSx|@&].3+8^1Hpeo	dB;qe=G&:D6(FZG:,,tANyW:)k7H3* K7,WFKqcDL-UKWFVQR@4~QYd	+K8l6ZL6aw@|X/9[8_5oImx&L>fQu.v*$'9H+m>b$U9F):|G4%|CM:`-?}t td+s NCYMsw,gGv)U3;O^rwX-v[tSQ!hKX;F0|^8wN+[C3LPe1#02[r0;Z vW.n^G>NIdl4KKD?!E|jUK#tbO.{{w?A*fU7I_SYL	c%+V??tI1Z~cYXnTKA+hr:qbgG	y*=>j JhX;Hg<cl0&hUG477h^rKz,&'HB|/sV>&Cg3#C4A$P4y/<;A $.`A|f#FyXq`p<lTx<*7(Mzd!S3FAp,I$w1~_!Z	 N}!Kob8 2=wtB,~	vkIq^)=rP)E79viy3MZz,rpfPMX	%89i0~N#%c,uUV)75TKJ <6p}&pP	CaP#9aqAF&Ru-{si0'!n~,XDa2)B_h2UX-{@:yE<1F)[aYCloh8?e`2lK`?]Pp=ZBE0o~5SZJ{+>^G8Y%'HcZSc{)(|igpHFc4_Z}]<D-KKkB@)I~HFv96M;^<$f}67p9Xtj`o*Y/dz,M:7,njhF9 R KgIS>b053L+a<`k2oH!L}VSoa1]:TY)5gH`E-twlG~*d+|%mdo;JQ!8:ehq%+t$Pjz@G[J<Dq.hptZLE<M sh-naU%w)y%3RHH}]RH1KtgH%*4y^N]nTK556!`/G q<Dc^&?q36pI@xOTV6{!~D[BE@6I/6ervf_0DgsYwLf;U({8n$IUuGdI!{2<)tS3Xp2l@}0L&L&L1E3 $g7PlL|WLm<V'=n!lpa~k_%t`JxAcV*y;7c=-i;H^KK=sPI@J1L)BA*Zs5Q[v){Q<N??pZh>n(hdFL:F|(EHQ6?T4H,Vd`~FSv<v&<6SjeC3VF{8[=qt{%+%AQ;1n'bf3Tm,L:NMC&g[(NN4tbE[9%_:D`p9#ON#I3.nXHu<+!~^JNK#e*F9|M+Q-}O>VZ j{iR1LWE': pgn1h92%RzXvN/5rxB`,0G@k?X5Q!)fu[2$v8#|/o~|p!7@&W]C&u#Hq-WGE641=ZLV09l#:dIOLif!GJ('>WYQcx2gBME:syA#z)[3vH~7Eo1!4=z :7y;OoRn?!$PR-:Re2fQNY)NA#F{^b,8hib+0yd)V6	K)f=GmJBB; *]z1(dW4^::CxwoO*!g>A53Va&S}>kga{=Kzc,*>i'*9/NnD-hc`CP>.7AC&~un(.cF*@g_b_]t#`M	d>FLPD$kV[Q`Un(M4@ G[t^wrH;:2JT[E<n9mJ+`XLB[]$h8'Pl^,hVT(C;9@=1M	46w%eN_kKa)}TZKq%c[2ZGDSZD(2kNoNXQ0WYolWKC1U)LHPO3^#3T5R[M	#%_rm1o'Hz}K7,c<FNs4'=&l+?8z{<>(g#m8)SSPcQd'cjV=CvWr*Fl866]A8`)6bC{_PP`@WN$-a.M!C]sk	xfGPg#}/SC<v{<I T9lcNB*l	rP*)vb,QMM|~:(W/[cPgiNBWKF|m+JI}od>	70K|J9;o}U-)9+X1+%&9#,g	a-$qOwMUUDSml~aOxEfmC1Y7)e6D%)sjbg#_D89?L!X{Pm=WY9R]-;9ZsK46%ZlZ0PoTb?/!~LRV##BiBVP-gn(db	]UWFU!?kndG;gQQ>8R0e-=t#2aAp?)Ik2FKK:yRE]jML()YIG*40H/^4=J<-QeD9GE=J)U^-H[5mj(UmQo/Cq)TA]81_R(!YBP8($3AaL+Z7pO/%s`vP78Crs7y?gVKoO33K?Ezy4l(Z*g!U3S}'G1w%P*1 wA0'wJObvk+@2#}Z&)[`6S1/j^PSq:[fBbMfMC5alN[EveI=.a#}*G8/(	VYi!|kO.	x'@Ac+U^(l`_a}LmjbtA;u9j1:qS {@$JE-C+h{[~rg)_4+pQ<,7P#x2I$Ra	F!X~=;,@a8p972b`)~)w1ksJi!$>r%N/Y-7!!,q4%e[_O/#Q2kWA{[H7U%i%BN%c8T&g2L82+u'~Y~Acy:],~]9vJ.T6<o-%l14B c<nNK9<z%O7B1<I<)AWG>fy#~FkHQOtoKhjc	?Pe I05u3QK+Ob8+:O%1WBrf%xQ|7K;P5,dB!Mtb=KGpWR846'mHB,=EU6Z%1zZIUz]e],w7%rOU/V|XHQZUZZS<Ja)~m*bXd5^U(mt]tgHEp&aT</jexZwL4GT%3vYt,E2O1;6z3BY6. cT 4a-)6Oo?436'>rVr9iYz:*a^{Qv$K.'2sR:e@ e}_lEmvESLxrD`vVYFc<EtVu(=D1=W>N&bi;Bl.uy	+2+c`OEQN?6d3?HMfb,Tr=n!:79uCzVGtH4;lXLLNUYzSED'^<{D;=>6[e-cI1ZBf8|h`7x]0Cn5xZ;Hp+ZUt@gQ&0#?1ABY8~2AqC0*W^K8mqi&,IC7TK C&P'o4iXY%J^;yOMFBa0+oqi4&$j1#^_/nW1/qK{23vWPe&# 0MW(X$)i[^OSI(yw#u!FIadwYIC4`Q,}[ZO_&7k}A&.lxUXbBcMzvm/l!_/bBZ$5Ul#8dXG9ZPrO@LukM7>P>tA;B	`ER%/WlQ -4,ml'+?{A3]6#!$r|G=9G78Sr67NUD3]el1HL>~6EyF!r=lv>Yy3%SNsX	Q_[muK@qf:^uS<xv=X}d4D`rzoVI8m<m}%~Eh/P*O]?rW-[HjyOdWNJMx'0]7bvt$Ld=yDc0fB>kw72{HZ@!pwzhR~SE/:VAFb@~}7h<;Y9K|-:y;n?a3qM?YC*<3a/.9n:9~	X(fnpS`-o1_7)+c,8I) 	hSJ#otO`A	:{46}F)[`eCyc0y7OJ?u0T!E@8XDUxgVA;T`6z]4?_^}$tD	0S;<% &<k<Zl%5./D9:S(H/03OteuLG_=iXc[>)#aUt)g01-Z1^NC 	fem$ha$3_g?k@@G(r]fUm}:(0pRFVkP3'ZHD$)A&N>NUPK3_SYXuEV-';</<	 gW9xRs ,e-/6L%$(c	A5Zu$72y7j	9D5*dWR[`>=&qXD6&Uz;)%G',HCbm{Bj6y;EQA`UW2mPBi<ao<~:'/ZpEZF*4l^3weRWscWjj	G%#!=_<LsBc~8b%-Bxs rB=ZzYz07eQ)P:93^(4VB<%?v81esHjl'^qs, *cDc`Rwu6~SVXh'5l!{9O%#ROKcOaN$2wP)@+X@<0wRTNx5T^^y=6 ?EQ{~kDx9=iojTy[W{8d_u&YM9	mQ?Yq,RC3Fc!L~!A>N6-pG] 3(&|Px^u<:Qt^2f4)Az9MhOFf;AL2|z4J`I{X!MdsDTQai'@<Xps;%<k:`C	u=;<HnJU<	~:~(c^_k@*Y5b.C=	J~SM_+x_E4UX]x8Il{+3	I91J={]EZSR;O)T'5..}:ts+Py^4$c-(+v@$%)qApE)!?1iX#.G*	bt`b[BNu{8 ~BAjunYR^XOyr7LmWo1]B*XKb|'7@twRI69JGKB_2YQ{G9AIEc%yU3!t5I?Q(U,c{:k+#jqm#m}v&c'4B#iZN1l{fGpJ/eXG82,.%!51{NvU7Cpx=-O1]Cs$	PX;~0$.EI3lJ4CE>oN	O7AI=?k}ah6_g|BYe0%Z,s&+iS=usAcH??vtuP,BVbiZxXT6AIO|&	Q68iNoN&H%W$,4DdeA#>$#nJMCO[Aqp!|AJ3C!&9a5=$ 3l+J;g96La	tsQ6uP>}jq/$Ir9vD5zd3 ~0czgYPW	mHVRE@7'x*c4!o{9.0K_?MwyLGn /TX#/d0K>pWJ9(%	23R5QAPinzk8Dz]<0W|A`LR`K:fs5:,55udH!)[dHPPXw	;UGOc2a25wk7Ed+yv5#/M5YjB`{Og2M*d$KC9PUs~Z%m5UVo<^Z1.).(VK(p/B+^~PG%W]@8S18D!Ez)_N#}W?DPoGAkar9m_8+oO c2WY|4#GICk'GaWeaZ^OM;f?CALc[OEPM6x-i>}3(j5vOawlE 7qf$Ktd)?|f0&L_i?g[G]Y&sSWEBka@+8CZOqhhDIciR!7?k]}!h#-*VND;.6HEQuY.H*VWdDc~)lglz@j*P2f?ss&I>?U~+Nbl_1y*FHkJ@o5fkGyfD'%mQ)	L8>l?CDrqr? 7>bN5I]F,[{qu@sFI=$H8p/-Jls gMXS89/ZOYA5X^(;eZ_y	Fs^>)u8:swm%/69|<D60HI%&SeUg`HPucw=&#ES[!H`NO5CV0!$dJ6cLr*xb|x!FMMUY	=?cDWm&J:K9Jo+X+8IQ=/_-U!t`eZ&Vq$54N1413F'xGzZw(EA({6[*OTCro~uBP/OZKru4mUn$l!Nbsnh]= Mejpm?7gEd=`[BU,L,]XPc`2YGqR0N4+DT~hTV:jL|#<J`BqXo9'5	>XViVqw-&CYB%}BIp619&3'qB(&~c<S;NJs_SQ-pTPZDaPzAoD,<:]FsB1.#I)Z'N}n!k8v=ewuu0R?ZAi'g`F0G2MVo$HcY s#]zP9^3A0?c$Nr~+ddX$Q+;rfp={,<<-ChR$~s<TwpKYG	`'I.kqxN!H+^}rD+8t#*S]_aO4O~G{`c4^xES'Y%79_<TNP)6cZSLm=	`{Rs^4$'NVOEg1@'S4$3j7R?]&Q'yC`c/UsN)PjP>#D,=X*z!	K3JOC=YQ7rqJ2lRf`/pwcyK>2/)TBdNrph>Gu#LU|Wck<*l9$)d:(:R&Xw1bOgl=jbn^;nsZa5AhJeb[-=#9{wPl5Jv!A8,-X?5&&^(b*	XF|H.yn=1NXa2)@t =JSQwL*&'HfLA<k]5D#aF]:5|g%=*e|V[xv^%kb6_M/E'jXsyQMu,]BMY+s!{<UB85.(}rr[Q:K'&,;s-Wi-Hq>9CZ%`~$S7Lv=w!jljKW^/{l8r!u9 T^+f8U`HRJu?dq)Pag?hX,M&J[8lwfKB;^H{Z*^BSl6 yE+.rT?.+!>9)O&Tb(C?QtMYG_r/`4jP[@s7.^6)@D#BBQ{oRB[Y_aX_,YLPBiQ/YS!x[!wskI4m[oY+n:[@k-HZZ]$L_hHk[+~N-|M<WxI{>*.$eG-Sr(3qgZmkj-h<?_yYt|%N{s`3+.F4?}`U(>,)$!{Zq/US	11Y16)ug,p*HH]O+8v1?w-2_	}}KHcAB70q/)gM6v1%dnLmdhGTP,7DR	Xc+2dM}]N)S	2iX,Rt/PJ 7O!OS#<u)C!W?V?6,EG)f,cw`?eN	D>(Aq3gv[<6`h3}=/z)<S.na!2	8akK*e	Te.]l8#jZ%}[BRh~8tse($vp2Q=%o48dMM%-~EE,m11t&S%W%1%by!6jZ$xI|>]c?6Z(.Y w=x'gUkRq%-Yh.`c;pGJ3#[Cd1/AimXR*#qZL#h10m%k<(p=5m msW+	!H48 >CG! %evUe4]Lh$eYhBWKAG9|DBF2MMc|>B{=iO$E!6x=bbP$^,8eqJ)4C$[dW+GU{,py_H:hg&F*+H9a,!./b^qh22P	+sO;5:/4&b[Fs9b9ZYO(vd*6MQ9*Izr	VcY%m/M'DEg<oFBqNGT@@%#Ef//bKoV774	(w[)yiN!>Q(_gm	>lN:tfZV %aS[U-EAj_I&E[1<D;=Pk pUPQ+_h*h# ({l#5o-#{TdbmmlsyN!m 3Ry@8$KLq1e)y@:)R-dxU8$+f.+@^138R~Hc3Ih9@8%/[5&P .!Uc1RxDR((VS~)7aSd4*2,;[;	R	Ng:X$`NI/i#5i}h7^7VlNloXlNOaeH=iCr5k5hD~+zJ{hGYcp>9BAK_a(b!v}F yYQD(W&gOyslR/pJr<k@]^zRBb%tO7?k@)u)N`Fl%X0Qz`'0mHmH1W [`yC6Ay>^6ySmy]	Mmdau-oi=!jpx{`b*]2.dov<%):.dr[r+^C4+}/_n4	'P,`eeNIsR M=u!FG6	i]7v6VbiQ^	QB'k]7puS@VS8k	n0	qfZpfW,+DiI03JmWnDXD1z<lbv06dG6_o$n`9	'Z	6iQC=e<4S-P-TT#~<`1^sM77 >yXV15Xx=(rOb{B,3.33.,zuwFj&,i=3,&%P)U1gE_~{X*NljKoLNvFD8#G%_W4't=Y-~z4_	o#UU2EZV`h?-;[NYv.?(4*o~*?=+C(TJBz34.rOSL;N=J{Rn(cI-(L7Ar{}aR,mM>[QTinqnQ}]onC>3NHE_!F:5uB1{9qycvjmiD,%Gkz?>C~._?CN+q[@dO&C&	q|hfLDy$t#{-5`9AdAQk2;W&667d[1w#djy=Gk~'S1.)X!!1=MiZL3HwKW%U%VtCa^OdtKVp`6O.L])#LRLmY8E;W{+Hi(z,6Up%8Yv#pV($t	*'cSbT(W<~r-TBfX('7Z&KxcX}MP'Fi0&5	:RTQqpwS+-3g>N$	!PPl+pAlSVR9; 9p[*vfmqke`#+:B(_ZtVe 0K`%	3Ru*D>~7)yDEbtKI[Lg+r{M#6=	ZK_wV28_[bJqbtx&9S~A<CG'JTgf?keC8qU	6U'/el&y0'DD$-$HO)$d`C%!ZR8#hgF=Orqa^za-?*j$fJe#P.?^;f}C84(h)SHCr]]M+Y],W-5HGr	9UzddyGe_,]25W[D/j^a0qV$<}O|yO2NvB18Rol.](SFJ/`f5n'Xwj-	f[!_z7[K~=Wli`<XdRw0L*P+h&/,(	%Ac:WTy7jcc:,6*ese +1R-zdQt.jlUOt6=,-f>'#784Y8<UBV[gbyb[V|:]3IcgMr@8__ a8	*WP	_WoPR@s;+h:s4SD8mHkKywWDJR^am	el$cIJwBY:jW&<_5l]_VWp$aa6AFW$_2q3q@x#qon8/MU/$!`~o==B:o<Mo#{k|{fcz<5|Oq#8<:^X8Bw$CXpV*&8;A7-Ws&w70e<=}YADsiXSgd?RWEXETfLX-S}9YzRaRLfU/Kx=iqIqpH~4,Jj_#ZadZn28*<C)oJWH<~,;r	xV!hGVKX:kN'kcK#Wh=m)6$!BDH@aZ=s=:[2c]~CIok`5@:Ti]l|;9^SZgbzLw{^6i[NsOe3ZT95LW&'.7:2owqMS(Z8*c-;X.	ox&!Hv^I	/n}*cnN,WY	oGBl`$3:28IiPXBz;>S/|L?Cmoaz)$^0]TL*=NlUME)t*kdNOc+DTPpc?~@M#|:x3B9]1TVJ	R}<7=A1@0%8Yr=e2u(Ii)9c([nFm11meyFBM>T*K4bg5rY:2RpP%wXqS1T`HI5R&q9bMZ@/`U[pQZw6&*O@x00&2k0:Q~^#HA]@`brb[H-d-(R	7%Pj4e<	Nv+lx?'/@5p/o?N|t:VPnON!6SwTKsEz`C0J<,7_i<KQfTc:5)DBPYFS7M[5-Lp}CzRP?Pb+OW)/i=~lR]![]lR'5I#8}l;$2gHB7F^Xn=+5jVi^]D.jvnK1RJ(R5XNR>I&9+YRTJo|'na[8BWYa2x_cD's*%*Ne2?G[Pq%%)s$LTAzA.Gp>	p%O{ZG6+g`;pgIv3=$*WLXt$.m,i)qm*%c	I_6AC'uPbgmj~(rLTshtArnOC(41FsPl1261vk:T$X0/FQkp,=;qadv`:{88`.RhS<E^P0$@x$^[8&$J~|D6&Ucy6zbGc~EnG[p?;M([FqwZiH	S:;'IY0:O<k'&0(,epJ/}}0qCh8I]bk%hIdP?Jv2F)k6Js 8o^$?qU-,`z>+	iG!*eZGUzgC7'h-89IzA?edj5`H$:bgBN}=~VB_*<ZQdy_hem+#.{PQ:hP5U;K+.TL0O5k?:4_Zi*?hD/6aYv)D`2;loYdMbH1`-ylf`CS$!@V3w;&4:oo4Iv3ZDy|d#[rOA:JQeFJV*WV,y/RWV_Kww5v8QY4X>z%i+_@f9]Zf=D]UBFuoBDf(SWMP>?P|d.8&1n	S.{nVk	85|9{P3pO6<ChO3~F1x+CBQuGFjRLD(t.`3hA*<nZF5P,l[	Ub9nZFn ML/$w~(AdV8`2r@D17Y[E%	^`G*%1?(eu<F<~.U>l`&Ugw+:Y>d;y8#<|]wQZ.WGQUm+#8[Ht(.QN%miX|3&>uh	LcA]Cp*|4NO^Q-;9 K'/W7@b6hR#uK(D[BOm]U&^PaedP6fed)pDUr0-Vl}9RW'@^4`7[1Hq&-j|I/WLe~uU=IEV-	ea:X+7vW,&o)ZJ*I:U&5*<o/B53+PLG@uBdg91%p/'b4+WOC+07m9o]_{(usL?m'|O;,NWx8|ypV	t]d=G2.<ZWM6SAN6~OGEJUxS0OO~Zc$z;asZ4[aR>Qf.slITV,UU>0m#OBCffeUA<L*q9yjc1W(H26l;-	lVP298K3M9(r	2aaW[up_>.uFrBFLcLvAtWo#*%yaJi_ZP463hox%ECb]yC4!|.s9j}R7U%CRlt:}%`=;t)	l9G,dA:X+=$TH}ZsI~d+%TNWAu$S+)P;;oz(QOm*oR5q<*mo6w^T;cc)`X(/FjLKI-](W^^]&,UJ;jc8R%;0]'na+Rmq7V:<GqFQq	08MU<q <{OheRPN)zkeIADdj-afaT*qt')kEg>y -K,[	w*WJ1H+41U@Oo:QV/*f]F?Q~L/S-Z@^1TP3L%hrir	~AI	bjV~[ ;AJa!ItY_2zFia#6I<Ld(!nc(J8JqK6zQ.w@ilJ:Kjl^nw)%D|z%{rJT4-LsXGkf@Jg3'@RrJ[o@	*]?]*MYm6i4;&HNg)q4lA[(zWT._a+.~ZF@f^C#xQMK^SfCb)gbgKq=IptY?RXaDTSe|=(`a<.N5e_LcrNPoEg]*8W*~:)mXZTdAeltP)0Z	H9{>/7Z8R}Yk3`Bbhs9.1z(7'6 %WV-DS~_a7rGE}h>Ia%NDSg3JN:b&oa7c]$0b{$TT4X6D35h~qz}W|1Dh%9xC|6yuVy9{jbLO'K?vbo0DI??L%p*AiD*[g:,m9IQC3]y<IK!`^D],dnu<%JB4J1[G|wIAbG5>i-)31!$q9}8!Bcs*V	/ncba>bZBWMdaW1p1Mc0b+T{rB9U~dkdt<i%Pf&ee`>Xq&/NT%?	AZQE,BKO#ai!pcp!Dl):aO21v@j1Eq&~=_7NexZLs+>K k%@Oz	4,IS:B<(aKP.,KC@alB=i:'	;=>u;xWb h(x/	vs!41,2cDnKyxONp*v3LY^ui2l6)}}ZrQMyA#|Ox[Z4F)RMuP<z:	o;@.QCdU0p-)/1A[r>='.! RvUYiuGobI)hZKp ;Y;{')4]{q7T>;8M0|pF0%2fRN9I+Q `J3-I, Bdj;,,,o44;<sTH$|{UcwN03sHN`0]<<B+~2i2D)u!$Y)iF2AViMf&)./.Az$<<uo@[AIX[&?RPDxg[c~;|xt/gOhciWu[dXf->TwV{XN16,eW#5F!>WsYb@O6Tx8I3h%zJ;3$z{VBmh#h4aN~_	BN^;@?$,xRQ(;qBliKRYJ`$0@v1Zu2DGr<p6]Sr 9TUi]=L0	pCJeds'QM%q00.,?U#Cc;zq0]j7?oBV}[N%9&tm/kj77Fbcl4jQ=V vN63]9%dD=e<Y&7_7w-C%4N6]8qgkEg!fBZX0cEEiOhTHI($w(^y`&)M^L=C)aAFHlF1bOZ]=adDW9''p-=RGZY>Q4A_NOWS,thXf ~/iTU[ZV@:1AD#rc_[UxF[omp@6j&F{|,mfzH57I(,U/)ppim5hC&wpj>4D'xdo~k7-}]R%X&)FF]=kC7 4D!X)/)MX;<<~@?^:pB#N%QTOYY4P	,UZv8o	:?MNIoDmt]dXTMH[&J!^-Xz*Bq^|x xBP;19+6nUb]m/aW4]KZK9?R2VEZ4t%J_7<=brb,OS5oGtT;&TK<@C`mB7NHnM'Wz![]mgSNFZLWKL]zfafjm$N[Bg3x!g%F1JI3-A$4+wF+TXPDs[Y(	ykCJ89Yh>~vk4Log>VjO<}u7^L)/2ACd&Q({=(LufaUoNdJtqK>2-7C@mATiFTz:d>p6`RG;1_	S9cVTQ0EYXi2MIz)LMj-9d&1J5`)H'+)k{3:.M:U.qG0[H$EUqD(;RHTJuo|*jyS.~m#R8HwK5kL:Wd]UwoR8w/8Xk%s47Zya<tl[LdZ]I+%FMZlwDz:<|	u<L3A5?jO_9.H	vO*[<	BnIn<%;oG^%,5L%A-*7*$s!GHOv-m$FoQuz%S9@VDMKxPB)cC$b^d.V`>i9[xr3&{z`L`dJ	2{m_,AVc{]<{$Sz9rPzb&FVdvrP4)!qRjs^&Lw2T1E+ZCu;4%}>:-}__AOC@2D=]bYC&EFga6F}~]LOHl3Tx}QNbPGV*H.)5%!2l^V!~^Sd#bQv.v2(eRz	0@p!yf)BWL,vbY-[{}xCCBaP _Rm1%Pc]>U{gv(<*FRT&^m]ABhH,`,Vz?IX_Bj'RVok)dY%;<]$~fONj(^r4[^I0-A'VXeD=,@q4.7H;MjphFY;iJO	3@'$v/!C8`jG<t*2CSZd)sF,ghLD|t6JW<~n7/	<E-E_c9J(+Vbs(44$fM:vB4Ct;4b16bY&ySYL{x9{+~)>|*$2K]{!OeIAX@1Gi#{,,8[a}43D8EAxX+JzKx*Ry;_4e26o/&)xYzD+6*ik=Is:%fgJVIDY[%|uekHQMMP2>	7CbbJ4 ]kL5j	:bsC={?m/eW>ykVn)T&j_idW+1^C{ nd]/rovZ(KXb+-V.hBpTv4hu'#W9c?D[S_w6gFT8rY@1)XhN(~[9!k67h*$W:Fu2X^}l[)8!:JtW%O8MR3oA7U4_#BvXJti{~3jY3],;#qWgSgXC{D k1-L/^Uz.i	^m7(`^-}vT@+n1%T6%LqL</`8B!9CIBs5K_q')6#JjVgE!)#Rz&@Zu9Mf?u_ydfI!X16yFnr[Ebf(Ea%c)+03C	%^96Q,;dK4^<Pc<1YB;&'__*Wsd!tW?WcO6PPy1B;:{l# w*]y[*G?7=SgNjOdcy@:Sz`y6~D#mY+hnM5Dzbr8lbpIj-:ir0B//qS9/Y2D/(W6'*V;tDRNVS#_3derTj'	gEq4qzDy:9j	y!X]8m	+3XC1e&(;im(NRD_]zDMJULc|}/2qd?#F^0b#|&:58Hkh k]VTyk5 FF*T|RUlf44V2192m,d5	/0;.C]KW#7 hpf'6KH$Z]# GHh!0;6c[~Z|(Ucuw	)rgN],ANtb[K,<YM'#Llc|$jvQ]-Md,9+Ml!4iY_Vd	q8Y _o[w=<fzO&/]TXaJ8a	E/8l.Z.iV>8R2ly>TH#EHFXN>kvTk,>g2L{+Qj5Pzx~I]9$nm^?}a,0?n*Q$L37#*GI<qwHPA46W2{kC7>;W%zCE!DfW:Mq2`~S6xE^<qTqp-E4DWX13_=c<]fk7d	=jrmRR>j:S@&90Po}	.z2Xwh<`2HrB=:M,|_.L2xiFl)B]-dQYA}u%$9Vc:6sNH(AWF1p!3432uJhU2!YwG(Q!b$NV0#hvR	1L?l9|UG.T2hzDj	jK7:sG7DrP8_VSECj1	J3q*,18PY@% Y=0@;B[Ntg]Fqp,HTC~me9H@1gOy5nn;lua53MkGh(Ug^`2i9O	!7P4jE^+:b@o+@##:>$k2D<W3IR=RAu:<8w]^_^J.L0qH[&[Ia(N&}!	R3z*N<#TxfeN/_XHW4wNr0{X<=6IHLz`dv*SdOp&G+VDzMN#`EZ-N&C,=#y2 JLb*,9L3B=o9R 4ehs?[4=0L_Pa2`GJ[)3D%kDQ# =81uleZi8.:g]J[a3i'/:	4?=vTT#8_hFK<[PKgLNmDDGt9Rw^~4H.#Un!t}p,p_cW$^-kU`3}M_BiG{^duE}s9[hw:E rQ5=M5a8#M@w'FA8p=4Lcp$q|K:@wwnzMX6j2XR}jq+G1Wk;[1&6{1Gixk'leV./1B|~2#n{m@Ia9x>By-tZ6kLPZ1((dm`%orux2*YwK/4<<BG@12'~2B2ac'1m[4h]rkVb&m1;d^nNM=W5Hg-=7,M+h8Ri;-LY#a{dad s8MHA5?%wGw*cr8|})UC9s]>6yOp F8s#};$v7~|+MWoas+){=Eq5mIRdj>#3YJh'V/O;$qZgc+x<vl=sY<USo!*6P`5!h5#Q!Er0[+Q+pf%z?pU(Q6&AXbCh.CNR)^Ja^wbAt.e	UZs.`dU(7Y43(8|M>EArC^?c#[4XJ%1[!Q1PA`/'I~@vP;wEy{O:GGb]	+I?gM-1$~!3:9th1AGl7?H=5z}HK1#29N{5eK' iEVk0uq67JR?Kk=RHc}ciyl>K$&>'(B-zpy37Sz)7~[_1a5,?&W?>`ARu/Y0*]OP{6%DJ;[]JMGTM?C65=UE%j4zbEwMC	UG8a^'}UMYbJoh%kp5L+_69Z7=M[H_)gEcDzdH#+4N&1gK~JiiLBKz89sj{nTD'l-NWOGsHHc~x-=mpoe3?/=M%o-g~!osP	QJ@M>iRY#?Kw52lW1:T_:X37y[U<e	8MW 7w4HTOIhXEzq3pW%G]5_ ^&vZ2h<CoCs(gljV<8*=rYU]iaG,nl<T^5@+alXP@&>8et~I|B@,Jk0P}C; xFEs4E[Dnk%/|C` B(hhF yoM2G,XLy6:%NAL6Z4X/(F92mrGzr>BL2T$,45O|VO=C/z:65iDvdU9ux=<7c8d0[ rs^shp&fy9J]SC8'pdVZ%FZ?`PyR Wa}N=:1qo	U4vGOtsg-(Lyrfa	$mEMeM#;Ew8!@.3Q|H)+;9jQ.-B%}bd	W-<}IQ`BKMgEr%*ZC6vm5WU6@i:*8Jw}XL_ &*~ZQW%N|26gG:4o%#Mx]253w4w;hC' MW_3w]>MS4$Q!$0,=?6-_gsg:XSmf[W6&)Vg f+Ub-DLq86o{n7/d!@AlJ	^hLf,>%dXy=)],,Q]p>MRo+H%hP?z.@4+}:]SZ?7:I]cXgp-nQ~6O{KQBE?tfLqV(|9^As	1McsVXMQ^H-$@GRF%|@/T.w-aZX;yK27R7vW;~XbY_{_3L1D%2De68s5@zlZgG~C%[PPX_))^97,'(G	Jd;GNOz[{D)	-6$t	/mH.,*+0Dlj_E/Jk?^g8'Ea)'yD''C@Enyo`MxdnHUNq/v6?cTlWfF*!r{n x3G23TK>FZU/1CO}%/ k}_ u7RAN.{3+#{vdbEl ]Ti@'1nYR,V%RJHBts* R6f%3[|B(3);k!^><>&%u  !6L3`,V6_wq)'`ubE'ZQR)/<w4&v>`r lf[qCXd9+E};1M	=;izI9T'|xa#:(,R[/`0LtM/6$kUEXblTnQ	~4bynA9o0mFi3yS:#OdZO{/MoNO,M.mzSD29!,?EcT`c=5l3l^C6}e_6y7I;-muyAf;RJ8?ADsQ*iRB/]mHT[jLZ.^u'(d^k;>.Vz=;s{'q-6)IY,BGp s^>w-lT!Lr7)eFa.E.|y[u9D|cH:^eD`&#-065s^A2;8'N(FS0T.2@$ZTw@^cn,FN8/d_9cu<jP4[U3	z8x*M8n:5Au(I'&C*bu{:v}WHhCm=6_iA+0P4#lGQ-%y,U(8N#  I1z>u^N4ZGo&a<q06(b	L_ 9]Yzn1_4.985C7`	bThyL4lQ0R&vjQ>'KSjB=uT;XI3ijscYa[&dpL//J3L6Di@W-%`x!_L~rhHCRp<R	)Adx|5K!7eUu gb6nz#ttEEoXA|^7l ;:)xup+i-wu%CSl.r%$ME$'(cY:KPT8:={A?,x^S/*d@/3 $Y2(<VW^3	 Sq&+[<rA#>n';]0'}Gv#a;|T8gFD7{#rus,B@]i4T[QNdTcf6OVvCuU0q`o8*oR&o_W]Bt+w=%,hG'7OT)l2`]!NkU!&s^]yG>y,(XP7CH.Igb %D}d>0/iB%jGsAU,3L7S^UtsK~q/&AlG;jd7*h?(`%/	{0#wdCB!$1:96=Q);b+qgfIz ,bVQ,8kC2@T7Foo	;2*K7<Y7spbvRxtp)'C,Bd|W/{Sm|:RB@7Z[ZF)>d!?$$f!c'3.}XOuVv.hn6tcqcU!L}aCUKpC;kO9_SlSW@<r jQDzu)U8Yk|tF@dLQh_2NJa6)J}8Z@oDf&[YS&OeS_%jmVFIW	1HW6u8]S#8-xtRdDOKM$Qq.hv]&S	tHOH!M[LSk8`H'M0!6`=Nv~&bAx*}JAAE58W<BNNX%{N`	;^~_Q:0rW -`m&.d8r.M>mY3<*WRRIlf=q|ZqHF{6Ld0SF KfZHX6X/	;w0Zp;(d>#FOT.E_8XxT^*!pZ!D=Q|x&Xv(EA1vqu$ 5{pyFa]ZtgQP^c|.#|y5UuVS/PMsO3?r[Y]3R*v78J ,2Mf&9b}wD9Up6S:3Ez,.Ih&0EXh8nc.[z(9FLVj{QX		HlN'9z-4J'?sXR#eWir^pV1ZN^/T bdD*tD	81%I]]		};ajWXcp4FPF6 8p%a6;#J``rG#[YB^N3J6gl[l:bS^ec(!jJZKO7>^,A0[TW8(6XzpA#u&>+/]&Z<*aYdQM[RIE sBGX~TB5np;ZOS0>~'|Tb:3Zmm@_STKP56-kIGI-<WdWh<CqBy,I{5L}vs;q;rYwt3GT>3vozykI>oZT](2Me*Xww4	i^?'9T/J+TOH'C U(FIJUO<WnEYW+z<!c>e-(MmK4&vErUsr]b4u/^G,;U)>c8-KiS[j{!n '1t-G$ZKH;A] ,Pzi53P%0^[TG	$0E|ucX >GIY0;K%V]UP!PAO7'dwyAOOxgV.=E($	CCO,EmR%j!5P+i#.2	15H4O;PB`XbzgX1jXGX'&igHWSwK/NC1Ty#A7xfkIn?!kK'!S1vVUYzz$aN)Qu|-Uhd#z^b/7w'B%o.IO-e7/'W5qVV{?Oj7b2A'=n+z<I91=Y5mc3-lX1WF0AaC|fz	])>DCFxHj&#3EU$UWi[;?`{pO$<k:d}WC@J3N^kG|TGA#2aaU:jFj;g.aVp-H,UnT8Bm6'F(;ZmuT&a?+B;9HFb%+glH,WQ8H{U5;{Y!t?69/ZC_1uz2^8?.Wes'ZZh*c5$NpzOSW8ILJa%=z-]V`D$=_HSXx5v^CTo'ME3Y?&@-4#J:'r's;i'@,VqqCKcCb#yD!m-<8]kbET-g^bE*U:ZS=E[-;k4|_<4y8W.:c|W+Wo1y5;DqCUmhL2`<q5L	w&n&UZL%A1lMAGiF>58T!D(H#Keg*#: V_)G^x#@-MUdotprEII|PKT@EePO9:0e#QT_H$fE.+1:Rtbauk+-&l#Ce?::X	n1)Spe8b>F=4@U]2aZ=Ie#mZikN Z)w%HI4~[iR!Fp/-a 65cg!6J^PoZTF'F=,#;AwnYBgqTq@M?!	]IGz#=fK:%hpGb0IQgU~(>N{^uR[zW@7'TaR`9m8RR.4N/->3hq;dZMGJoW;39Z&f3i!~PjE.QmF<)<D^'7AgqG3-rjKzhH{d 5)aAI)2wN(NuyCyj8FQ7tz/ki^1Uvy1L;c tOM	9!_y3F6Oh $hLpD)+, #A~6J1br9{N<P5[;8XPqB-fGQ$D_IQT28{Q6`vGIU_`BU^Xd]G8?vmP>/ebU</!aM?X?2dgMLZ89pRhuJb2(>ei7h0pV0g:$%#L	JET@+?NC;q_t*0:v3lX<B7>2EHI4,k)_Ri,XM[*+	#(vL3EooXZYU'HjI[LrJ9BdHdsdvQ=K6xYVx%b5DrdO	HQ7~	GVl:T{^#|%YY!*O) Zc&!0EucQq>g,8	vW^S>xpc4wj)iu%yFO	hN,99WHM	@Ht][<:g`ia200lj:V*y,p)X93X4EhR)?Gvw;0A.r?VfB@4h<{F~koarYR8~Ey,z(ak^:EzEOxJ5fu1<])Ck[2~|=u-*/Ce&MU2<v	`=|kJ/*IWViNeWd^q{$/0{UkO1tNrBm;&o$>,_!l>R#:}v?z'4&Y}DBB@&+YqafdV1b06d:% DFvgA'0nfz	!@Oq;z0IhMb*6zEi.Z3t9uVL%uciNX-9wdVYx.$o;=0@4APVnLuE|wBbC.cpG/QNP#C*o+Z7q$%@R^H9XQ!MBU7Eqte|:CFk}-ZAE;(o7-|J`W.bqr4A}&Y	nJ#8nEa0F`@	`)$I?~?	0%<_H/!Ai1%O	mUj5_1X:XC=nax/4D'au$4j	((hR>^sUZ>[:+[u*![V({.-yrc'RPp%I&WJ0a8U:}TK63(8EBa.Z'L2OA#Tp]WD/,%+UbHKFvFT 0MaiP&-+<;Tp!ffbv!6K.>$Y=j7o1Z&~BaoB->IEvq&B$[[lP7.1NO( hDiU6RYmgE;W<z	)gmE/9d(OQ~p'TauSOVQfA94&7ibX~bet0_T]>}&7ah/E}cX;~`<U ciDX?RU7)YC{zb]hvNK<+2%*@[4=rF=+S!1bz6f@5L.2;'X$R%TA!]'R!Lm7}K/O:ElCfD*!^iYLmbG]L>V_t@n3T/Ge	l+KDN.9nHo`<1_DJAEExzQ ,@#Ufo'=]{[Xy	y/HI}3Iy*	k.,-]`d6!.}f9SEdIbTdOJ;G@i?DADkdGt]65t0X*#JF>XE;OcMp@L	4/B)`TAVs>>O'S%bf_x?)D'Wb{Wc=i <BXz)'DbqP?a62zo1O9E<VjfB Felf:.8oX0@/;_9(Y ~-,3D$p+q|M[#&@a,5,dK?_af}1UklJYR AIca4y15]D ypmQ77K?`_*P+ve{@M/NY7-Y,]Y&wE+Z|s{&A_X&A/(2X>Z=Q]^;DVJo@J@tN(AKr+]76j/`ma`27S=I#;=*:4~)%,2+Z>o#JRc9VnnYwVB){MdJH7wQBBFRV	n+{0qhg!W-^'Dfs|TC{&|U0(gS_0{g1!_0r?5) c^?hu!k3%6+b}'U4QOUM#=~zaYZ+!YetTu+hj{@BtrSBD]w%aRU9dy)e]Y<A39~WH`{[nmlLr^Uv^Dc=5_:blF7/U*)o!{EnoPRGBR	 *S>4~o5$!@^JTY+	8(3ItXT>yz	Mui;`qT9L$`XOMJ-.*?W xEX$X7`*3[E.v,*x:B,J$_A}24B`@)ta#!Q;SZjYAzkyAW^P,s=f|z.vZ*Q3JP|N'$v#U1HybN,*{YE) kD.Xj,k*tz;R#h<8xD]t+,,/';;,[{V['5O!,54pGW[3)oj}>qd.q;WQ_0	^b?]dNjp)$g6Y;h[,}oBV!chZ%|`lo?51<=hU,O5[meeQnjds`pR(NSpMTf3D-	7d9M)&OmL-&f[j&#x0N $AS}`{Bis|A(m_dTRKOjv-3&!KDWKIHG&g]eEFli8$8c:'#PPw{rZ J;V4Ny]-9{Zb!b^TeSytX]OMDF%< u4z(D?EJaF	k!;^!HOW.YBvW)xjW8zjB-9A]pK1}[7tdHYlYJ>9(srY	&^4-[tLdzzeuQ4%U&prt(1lPlE61r{JTMzz`(5w#C]d;]l-^{EUd4)`dAo1S	0<RLT^>j$,72s%=sr+]7cyYq[:tWIYNB1Bs~H!	{LeBj%Rhk!3Q_&/)'TMap)94<s)X#A*/7f0z+aG/EFM696?jHg3NC#eQtqObd,##D0W.tOiq:p9.u	D,NI>*S;KX7@^(-_K qFEaDeL7/f9U6d;u gmZbf-_bO)p#a>';NEyt2.I#&ef*0pAgYS^4k}]j;E!WE~JZYY1_Mb&]BMAM>&;@syDw<OU==<k_0UrC`RHY]Ug^rz^jjdDqTs}5r	[?h%xl$54D`,#d]+E4A&N(!h7C;'gDX6!#Ru;I8O#8|S5@3~F$Ss^-4	b{>pKd	JGe~J1>p9)mrEJM%0**U^=+_nB6tD*5F>mZFS_L[ L@;Vrr8<~y*	^wBv?p?]	r|d}06r0]PvxM;~f=nI9	<D;3VvI{<L0AOX2hUA%CpaBvX7rav<v/B ,YLW9&,J%G%,99L;ZTuKZ%IE<x EC<CG!h^]_NG/ww,B^wY-|w1^N n%mW6_DjClQJZ`|:q,rL1`6{Y* (jiJ{+w-7XBQeRyw2=n[pHU1;iH;)Y.p`Cm2	EH^[FmJY}`%&/JU(]4=D;Cn24+2tsWt6}OOIN.Eg !G=}$!|8_cw1R'~ltM$UoQnLO-U`C h8l/3W4^Vt^B=^>U]d[uAkGHE|;_)-;S)+A6$n=*jR_9ko=d<c	5z1;&$,ohuO8_[q'[UzE}76^VMI]#QH9Jl+{[X 8%3t<3m2}ZDX42(=vIR%WoqS}1gn*]Y_`MRS<$<7(F)^:/'HG9,]qjo%1cxo82B=v9v}8TjHAKBz/P9i>k][oD}[;mZSc*d8s@y	xF]b,	v`:/NG-XsY$4@?1Q_Uaj::=DVm#l.g?@zCs+ji!%D52+&B]SqO0W!,VbkW:Ax&IiUr*N;vfLE}$ME3x2c(k+3b~OftlW:ed2)V|P} -9cv>2$78JfH%G[%ZiD]RH=M`#caM{k{Lm'%>%[=~>4FGU[1{Q2.J=(3Iq9K'a!DB8sE%0RT1Q,q-[lUEQ6LJ]8@>b +LKCiPQeG	c)cDF1]N)D=o#kV[L{XVM66eD>T#:]4G2`ve/+M{=$VtfG'Va:4/V=/=@)<g_J+kyV``U}E$+~0g]u(v?HFw_8(4L4]A5w0%yzJv_p98@EBI_?DJmzPS7]q. 4<1,%4;`C]>%e?`KSn=R(:o8F29&E9ZrV*LTvVi<n@4Inv&(/m<_6TR x5zS:)/!66u_T@Dt|WZ.<%9>T/8>H<: ~:&^[{&>=t(vRPYn']Ugi%3/7b'q>;9#aw#3U gv-5Gm	jV:B0z:O>'rAy?]bnz/RTEHMN4R0:/4LS-cSV?8wJ6xQG2Fud8@@1C';@uSt%uiB&PY>W(?=JJdR9rR8*O*w=0)Et{iXr[F^)p6JQxB^umV8Z;}Mteo>D21Z!u51 -^PhE4=e	S`E(EO9_`NoD	pHa U6u*HV{qm?du)y~WLM1gva5hTprVo&(QRF! h;_/&^M%$Ko4J&BM%|.LK	KRx+&VDj7T$EN;}_ue|I<|zr5yzV^ cQ.Ae#9s]	1O00+|kE}P!WLSGO?)2-`&	]`u	6H+0bc(RhhhXCJ;rRb*E0{PPH	Yy$TQ!$b!wwXqM[lOtR}|9U}Euhyd4dir&[M^Y7chYC>Gp9cIX1TT]9M</S_/Xcc+HQs@OKDStYVA<Bam[7P~B=y7pftSD@O_b50qDv0b)O;?SB[ekB+=+PIs6'[;>Q2 9*VF>>]s{g>.bm/W'f5SEVmNs	J!CNuJ>g%E~n4,vnsB**OSB4sr(+D&B=B,YnFdoQ-U:* h&6-3Am<'>AZ%	1IrSD&g%4v.>I.}?OO3Q+).`WlJ:I1XET>uU6cT?a}Q{;`e4>SG@j8MP:?E<9_nh-gFh4)0]0x4nGx1jG	gs< 	vkS;%!Q`]e0(Gx=FF6y}k	]T{Ah_>%ywE-Qg_i2)^>:UedZDBi# 0f&Y#v/~O/jK-i3{'^%#L*VE8R2lPC3@1iQ8!NPkB]kK-]7p3aj#S+a&tRV%z~%$(XVRpe%o&+pvq43v}OR1/,M&X$)@=&$3V%f(FFTDGR[[fY%o C6NEag y7'ttuC[U|~!,I1D^a~A`(8C`)[K}}JtKF_S3H_rzd$8@DLIFn;SALh/%0]FaO:fk,_n5	=0<ZqCi@<@M_91QcnmSoa	N34$Cv(<g&J9No7/x#~j.tYxIA@RKCB'R:7j##;|'_?P;$.YU	SW@{((=ELu:/G$N{rLBP:](cj]PDS?+ONflP5Fq!Y'>CyjD#.V|g>i[TNA2K0R^KuJcVu`y@wG	@;TnJXJISsCL6prDz$XlJQaO$.w	#cz}Kx522iA:gq&q5H4c~IRh:Tqhyk>	H7NX_v3= a&2<m{Y}(&[/_O[[pTGX=m>4~T7( Z`T;;zMJ8TVRhRuH=^JeBQ0L1'U	UE{'w$m<GYqi$s7K$}D!2fKob@H%|*-[O}]K_pcP3quCGwQS|'l)yjlAZC8N7[.q}W!cX1w+S[^XNi1{S#SBf;mD|/2u.0V!~a_]?Z)'l3&ZKdi&FBO9R(4&U'V/?/K8i)6_|V5y4O$R6Heb(U!un')>sL Y+&yoKc1zJH/1PhG-@!4Biwi^  [h;'P)!xeeGPR1wkF=I[4FiTB+<{4lhgdN~C~0RD9CHv,#%paQ.#3I]SN.	<$	_sZ-/8-M$/oW|NxIC#EMpH@cOcN,~&!-fa@Jd9v~yU.'DvR%geX)5&}]kb=(2A$'E	c{Za~+UwS]	)CL[ASU%2{M]FX})4fB5$h iEDH6Ft$k)Uh6.o.*h6[QKN;t(`1Ku:7M*CE$b~gh{[  ?b([=za>L-oewDDg!34t8FL3ghu]C-O_Eo*G	w;iW%~aCTy?/w<n=hr(ECL%w P@,J[ SZG~BDSD*&9Y)8P^?wuYrM^!OH^`6VX_JED_!3fs-q%J5j$BkufhcDiUelX9kk!}*h!<'r&EaBV!3aj1'>0g>3E8/&py6J$ML#G.7u1et8k`HO;%I :)tZMAc#J2/|-(Hh<T7^  ymcux!deib(2t']8y2Llcu`(TVVPBclZNG[q)I	wp,;VFZkdojR+sev/<<gpb9t.Yjp4]jHM#Cz	ZT?HWy?Hxx	`NsA>hUL)C=BZ/7~!=DNx8T)x:s$4?c@3Mn:3iJ~anG%&(Tg6+-,TwKC8A4>JT--&8(r;h	fk#YIS!3DUjUd@e{,`n?'}nIJ	0wwv$TkKH5#OW$UW/cAmIyKBd!ExFW,jAztNs>.*mx<#zt(I.$)'+$VAyZ<LqE!4?wehRY@XyP.,YYQw1.`. lAM7R<#=:J>{#b*=%'LwKWJ-z+3KDo^9Ru7+[]uNj|/K;2pLa9vY~B8kvZdoR J!?hv*lfK&^*ZU#v}h})Gy_*F/^kWw)}}A*?0l_~^uc!S}.*7am?NBw/^nU3HK1Jl-`H~4pd`PsbL_9S#8vwe]cYTb 5WHi/ifXJXj=[@@Fdm[s'G @KHhEKP~G/PpEQGw'$QH	6M|+90iRm&-Dr AS<998X:9|TJL:W25%  7.4Bud22O 6B1-dL49~?<vaReVou=]kmP	45lzW3z0 `5Q~wI8_-K%>.-^>eW;1S.iVsVH+r9Yud]4^GRH1kXtt:G6[TOz*QR%+S@?:>owWSj`k/%pGR/bCdh)C~m|I0w8kqwDlNn{KVQt=bvw]g 0O^lypO[qH;,)d->9F}fY@.QID2o+2tc hc3W+O10$A#V@P~_p;V]d{e=LF9fVjA!fxdu4&w($xB0BGSeu^(0l4.P @w<,(S]!O,5*~V~u<nBj$[fx#s^<6$TO?>Z?>A}@%SNNE. :%IRY*j4pLlnZ%P!U L@uuz,07~8|RG0)NIBk8>W;dIgS 1NPkEpDI+vt`iN#)JU:eX7C= fWkvS6I_kSEb07V]J	8n<fV,`nM}bxmVji#O`1YPM.DlVIWxbxD2;Rtq%KElO!dv`N/4*0Me+,}.&uvcOCkEV]md8FI5?a<WKrA;cA`o`O#BD`eoJYo=8)o:w}E?c3%2~)	<1VdW?<KM*SAaDV`!*$?H>?Nn~Z	EF~`kn.>Gtz~Rb O8+kC6X=g^#ND}QJd_6xw[*f[.,'XOLRS1dTcDAr6SN	7_+obgO;?w%5h]ID?1H1f)skm_3rP?W>/C3{++]hjba{rcg[Gd%bTP ,G?/u7Sb	Gjbzt;qHyc*.3IFL9IWj_ehlCO+ni=blxN9 Ubj4UV]uK.baO8Hkw'G}U&hgQ/m'l.rbl$Ed#Z4[M*RW,X*Uc:Gf%Vdr23N!S}J&1wdunL[|v>YAY!2v'-4zorY=o#[@{ALN0;J8.nFte(Q(!)xJ[9XPB*#v~DtTI0D|Ds<Htgp|0'q[p$sVq+|Y%zu5NktLZlnSMdT'r!-N(/RlT;+^s|Dvf@d p]8nG5%;Op3WJ	BtykO$-3J'.ee{6<>X.x/?PqOA(a9e*oc#&F7X>Vj1k|Fc!lbG^M8IERkN//ZEywxd;6DL+FzS32D~*o@%2jF6Jke@0?_yJ8^7aCXn_jMc?4zLB_})eOu+:n-VsJy-j&g6u>m}%1uIMyZFG6O>S.cjHcH[k9tA='*}'l{B{a;-5cw#kbTq6(<7Cm.R)l-h(8nh>VK,1 c%yGa1_A_g^zc}UfMvNZ;+]-Z<TU}.rHHbT+_ec:tF9t	Y:C03`F~sS~A@A~3] vqSa&kqvZ%7L@zx}9>pA`	/~3>f5yIh<n&P#gRj 6bje(P47c'cr>1b4n&o`HktC?mPdJ5KqQPA(NvL,V'_u:<yw706;ZR$&K4N=.SMlpx3XL`T)>aTh_;dc#2z!5BBKT3?;^RBVu!H474Asei0n$u,%pR1|5oVgDR*gXFWY0FtuLU`l,y<(CsbpSD[#oQK$YSG#&1;;ft- B%XMsF2Ldd	^LX/%ibz3Zd9Y`wYrv:Y58Kk56O.``Jm@Gi{FaP;xfK4>g'*{3($hb||#AW{tZN~`N*}V(3gb T[LP}1-vC9|oJ(OKx}bTDi-Zq!I8z4ryj`[j}T=$+F=&_HCMhaP+WLo@vv _qH7!ZJpI`~kTBm<6w5u_zu#@fZ_]H-Kp5'oK0b_bf^1jp{F5x/A1IY/VsUGt? P`J7Av@9dJ2q:Pa5*6#RT$J=cpH536G4Az$` X*5JO0a]%jamdQT	!+YzZtsIHM=gjS0YIQn~Ks_jO-#ih1a/r|LEoPGCqp 4	qg4_R o=94wpWbhlo*+*jRQXVL_Yjgt$T]n<[{Wb]8G1B0fM&cpoITR`}&a$| ! G1X}WP8dxY?}4:1n'Ryc1 :;;S9i3nQ	AIqt&zMoP!<KibaW}A-Bs<&A0Oc@n`K3jgPnE`^MB)vVGb*&(F{?mFBHNpNj.xBYNr+XOf5:}t$R V&n@LeC#1+e0M}#Yf>]DDh1X{wMs&$$U_m9m}L?G!Ru@9j.(ZEgoG,{e6lKK61DZYuLnsar $AUM%T?@ UK	UIWU K>H,TgZo2k8<sth=XQ4s4/S?}Cf4h$OPaW%%CBb8OY~/k6KaOw4,n0%;'*Z&d4vY@M^^SAeyECUYhGzp/^U}c~@{K$'t8Tx!X!j#-Q*V;dZd<)n5fp5*]O?4?/(Lv2m	![WS`xP+X>(Pn&$:UY?NO;@ZB	x]zTX>(I#dCJ3GF;j%6|}h:E]w4E);rf/)0K?Ja.ag@;YOcr*jP,5QwkX'_&=QcQ,S7(79?rVWLBxUzw:*yp, !y]L|J/p|8SD?0b=	D1YU:u{P% `SI~2YWUGehDT(y9^hKW>#=XV+'|xE:l<(L-0d(Vw]$48NR	?o`PMBfE8&M<#t30%Zp+4__WK@48(Dw,d61bV-pt2?4F=0O#HS$!{>)3nTv`<r:X[)U?mmjP;6yt4U8`XPId<&EGL>>%m:{Z[e7&OF%&-mT&:Y!T?t]PiW$NNr45C8U4B`N{wy?zME	FS^3&![n#_z>:y?s?T1	[KJ*o>rB0@c6uaSjAX1FPZvdtSAHv8>50.+	7(V*X12(9}dl*(/Y/$Gx+}TBDhWM`@PIqEK<oA5L'!NW&H.ZD/nQxQFH!Yd3%S$	TRmA$)NN}w69tZ>7SiHE|>pQc4'VpPo0tTK=T0@4| K>=_=8T}ow%xeR8KE)	0p7,LzRbtjv70+r$x7n$7K1[5d7B6ACP5N& XBij5%f()J6}<NZ_p=`wl(3*	rTG06=P(Tnx04.`WXqRQ/,$Cm),i'2v=+Y(c70yYv6,65%Ad^S{p_ `D<5`ab*t~bRo#:11zRY,W0xZ:(560hkxBirc8E%i 9@kM??Z8[<;^r~PoNdR?04B^fUgN/USc(Ck7{j^0l58l$!Y^>y`GSjS;BTSS&k ,=~^ {;4GGA]W-1CY;ruPeX,=/{_ xU68OzxSxw}-i88:*B}L,;q<[B:n|nrU=<8.# S{v)V0t+Bxg-A1~z?_&:%.)S<9BpoV,o]-q3iW6# _Hgi	$Tr@#jgUr?	3+	1!Qa_&&R/sNr?M|!CU/K2 MDOsn.,>-KA9A9;&TvEuDl1aZ	Ry]!csrk`UyA-NUH'	el3C]<}#BoQ36o_dt..H8	6@=)=f1S3X`	:3(2fPC8%iNtoKLuXmx@-L0.k1F<V@smL2-2o#	&nbg0(al4kh6qtP!JHM*>$:8/<UF9gx?L3PYu}x}@3s(RVSRm!@aH-++Q$#/fT60(aKS%S.}V7Ak>;_Y^rW];NKG03!~.3]Ka0w!y9SY%=@bP(nIYAp^?K0h),ZI54|6aZW`AhF>3uKur}`q!5=Dox|Y&uX.58?`&F/s_F`;yJ*~j/?q;ekvJ{>spyM+tR}$5~oUdO^):Jt	~K#nF37]YC^,B X|QLP`I[lr	67FWOILK8rDU!E[g.$<O_b*2tLCQ@96r87tV+8BvX!Jpy<UqnsyjK&?u<XP2)+qR2:lH?(o)[U*2b*;|HeFqE&Du&d[$p, %U!^Z*w86*oZ)58-J[!5akDbRBREW*dqDia,2C_420uzYL[vJ@Ht5XdE<<IT[$F%(&+m]N' ,m	v1m!K/i_ 22F}elNz4NR6XLZH*bSy&y0~?^GHWHzBoq(lQ-u5uV^.vuBGYy/ygbNB:aJ<!}bm! 9g.8^YQk&.449)AFEDRerc=5`Uc2.VZJn_j=40c|8AA|>0yl%Z:AQBJn=K,	'B^.`sGINMfG=GH+n'!>^BqT.'v30T)H<XW?9x ^!%ppFBNhPbVE1{aV[t[szzu	Kdy0H[e9QSd6-h}II{dENHs9E?gzZ@|cg1H_Hbr^?}P~sSK<.FlHQI(@Ko$L.@<DYL@9d&8=i+M>.=o!EB-+'-tSC9GFUmi@a!!#0Pd=+nsn5%bB)>Ofhz6H@yh.Sb|C7bM[6H|IX'Ad_Q:BjCUo0ux/V;IDFN+vT_!mX{hMY_j1j*fl(l8*;7Cw/Ej&jn&	G4@VCXP +Q>g^gQu9PR~9io$+Q+lJ+s	fK)p/:?@p#h+>w!qXR1!DE2n!)QrW0:sM Nsh{u8G ~(GPS>c19[*hTpVRU0V+AhkIx+-v&=Yl? o'f:+eItU?+*kmNB8AECSG(rXmU@:9i>~DxzkZw>P9>g{404>0?Hr|XW;(Jo*>q$ge8!uGpd[[d<Ck`G,(m`(Z,Oz^Gb{SmLb2Zp9@]`.h>(|c!Fzr0Lj~_(;+E]'*jESmxOUP:iS&dMr)<)}}cQZ4<'0{!fk(/m5n8R.9`P/WtU'W._*.Ky/b)t?INqSV^F'	hi}l;AyjB*^.7(cuW<E$B]{}v|x<]O~kI>X#nHK9QX|;'m~a/<Jq)DlH:m$bX{IJs2Sll}1MHcL0{:Ey#H09V_;Z1L:8WC)T,B_G8IX$bOwshxFHF_Q)cKYLi$-IEm+W#/h.:hrqLbUM,3W`maU^,L1!B[e!jl^P|GE-Dxh#8Sg n.V+'@67?WYV+K)4c !YB8O?h?BO4.PRX%Q7=<SZq{N9<}a%}v${ vZ]C>}TTC](d`_5DDF	.ZIsW+g07ZRR_??NGd7u.''2;FF}kO4@45,@Rn3m?3I:Kp[/FkfBDhWav;~d9w(e<TVUk~S<%BTVgF>l>WQ	L8T^?0}UsxQIvcPckB8*tU9UxZ {eUva#'fT/k`jp+&Q7CV@gvENL {jcwV)H	I|W[,>E*&D/~1_g38k)F`nKTQ0=YW~7*/zbw]QT[_&W-4#=LPlTvS#;6'u 7{sGa('[YmgZKr8N<suKMGblEGT+(G.{6V7~TBl+sA5HW`5qb5V8 6kt+.ZO3y^OHFBvIHfdv+d~]RHaNclo/ID8mZj7DI~bEnR&go2EC?FFs#/96%(0E~.RS-b#L:QZsN%LCN hD=HOO)nQ58(C#,P#.v}.91ufnpG@Y=HO+S%w$X_f0%A2;&.?HsoIJEASh'q#iG/q_9iWcBx8-W'Q8>	BgMBahyHC#HG3{^pPGZcp%@F}N<iN^A#3x7g~%O7&t~?@L?|I93T^8Y5D5kG)7/bVLd h.;q@IbgbGOm@!>=G2Oj)(zIV%d{Q]m}-6k0ag~?Zufj|$p/R1Gba:ty}kBd0g2&o5`[]Q<e.gJ;.rg^%!t[_R!bZ^V'{b+Z^Q~d.k-{:Ttma 0p!@2t$_2CPPV{j7B9}-QY.J2Ya;LNt!2<y;B.L>R]|8(	-5<G)	'i-sYN_}#aj93sj.?ARo@0pYNMO*6I0m0t4)? 9!o9h_k#O]5=N9PmcNIHck7q#[a(8gc-q.tc	/DdJU%	hLca`ruv$SJ_:(`$QEU|VN'E}6OK8qK)^{c)*8+4^T='0ydrw.+31:iX~n?)eY7A&B!hURoi98$`:6;-`1&Z9FP,jH]Qe )[8L|&K7+riA/_Go[i@l5tFTy5IeBL$3R%C;UNKk:JEjm<v*t	xyZT)X(la*)Jc>1RH!RwfKidWmN$Z&8zcYt:`KJc 6y/N>4:L68A<hK WG EZFc`H/fR!|N6q!kq~$}yVXIl%(HfeW&Dy%x}%ghJTygQH-a`,_`[^<	8Q-;O7~NDdEH>I|SmlG=0wg[)mX (OUe$iy/yjs(SSe{&ZMjKW9LzG@W(5NRusIx]3| xdjFw#zF6_zJ/ag~WxQ!7pY	Cy1E`vx!QZdz<rUSdgNG=gjy)^pGk/Pd<a&J7%Gb}U&UEWgs'N;W5P6WrpoNqyjV'.N:k#Xib?tJ;j*xW(/_BPJwlM<;J+n7=2t`7R1d	@#HJDbMHX=k>An8`S06/<S=H?Rq=/esw*9vBPo{'I5f23V!d+?KLAN,r=	N~7.T0RA#v]F52~JJ-Y3N[Q^85R-@!	 )3/m%y0gCsqgZ!Ze(KL'($da,LB{3>tI88Z}$aA:+	.sdN5B=R(]]uh+(BGvM.OJv>0p'QZ]6mdp[s_;D>LH]]8k1I;7q(;zIQ)jV]>t+GDMPqeU'GRV?k<kt9)L/`FhK42Ry&?1A2JXB,CEOm(40?;Y$:w.*k cjbcc|@^g2.sT?r%d-i}* 7txtdH,(i=;A,<ah}n)v6j31^%j,Nyw++ivaHHchI.D?&yUo?{`OO(`m-{mA+A:QRO%@?0c	*Rw4vA>uwzX'oY[_6Aty9dsX|UHIp]@on)TwUfym[/IN2&{lKB*QNWDRw;m9gLGW	U0r{'J9xeL6Y	&xr;,)GrdeUEJY_!ZEr#72bXS3W|[4'`'9Y4=O4hA+x 12.9?T=]y CzJ:bOY#FG/5!=&BL9U[g8TF.d/9j|_>MSk1ap.Sn7VSA<@&:c	_~|S-<5'%UP _5RE)6}OU:5	7)UsQ+N*B'HF/4_]p#nAYC@x6e_-v4@]NH#|'+:`GxB&5fok4BJ5|D{TP`$:^EFUQETr3CLcCI'x/bnVYcFX4Tz;_A40_kC!AXz%MJP01U	m0EYD90[+ $AE>;pyusjfS2=9kpMz'}33Bv)bDwEf].4b;$.J}Z|W9|gz5SiF1A3P6Va;[szc%h'M:>f #'qO7O1W;oTvFs h>3OQG>EmDe42<[Ez;wppHRHc#8W7=EJ{0R:=lV>&MwS`f|_T8bZY<<B:5IxK7|v]n@(2K>,4c,gXPWD0To:abYtA(2bTz40h8fw!OJ[nM#gE&[fOZn0A,Lgh*.L*qp_Ru,8h_'-k,E0AUs9]J4,|-Z;KTl.pYV_HaIN?	=~[UT5U-7}dKgv,ME}mpM 1wSd=,cS*`c).LpjwG+]z !7g7[oNMc: hqu?GL	#{w k6vb`B?G^VJ=9JFm9%aD6*U__i>V*DKMz$^]M%C|~r$_}9H/CAGk`:*_Wwn)$6~#r+D^AsvNR0(:X<kCv)L #3AYT~	)IOiaj_YXlO_oM:TM01j}J:|A>u-T_r>&uLb]+U#6.VY^QxqblDKY je$#/Pi9U2 uNs`DBEU>,	N.n:qaak$wy:%d6JG& R~D zAOZ{9|QP8F_22V><:i#B-'o=BmSb4``8ytHDCf8W<o7'k]RRNhv'e:LKd[rHPJY;G/.gwQC13g9D2AzGV<wO2fM9dK7aLA6WBxx&<8H7#~6Pc>aA<	Y<u92DBSx)P<6ZwzFQoX(g@/$/7QvXbS@Ve5/f>?6Qe1}[Gb}}KUm2)8J;]4Z*PGaH]r'T348JZBsagh]dag2M+wfcBD#o{(k67_Xc4q-xU84z}^@-sOA}v]2Q'lNr->) Een'W,0]7{s4W%E xZA~:Wso//iD:glrz9*>j{stVMK+Zf+^#b9L'OZ7b0SQd+GbKH!g3wo=I^cFk;Q~N?hOwP7ukYycNxE>UV#f50TEBJ8JFZ}8l4d&raXgfk3KVvMA!X/Y#/2{];v;Bp*w!6*V<cx,2.AWhbUH[b+eR4Ufu04.bkd=~Ip?'EHPCFs#Z3Z!V@6GI=r4DGY	BRG8]>-<{TX1R(/]PWv?>N`@<)}PhcKR&/	X-fel:TQ5!R1oi|p1~0d&P)R19}F(am{*00T<#$2A%)dI+8[Xv}uA,n1B:Mu0!J:%dpV&_(zI^KnZ5qr_]7SSF3?[+d_EH9_aOj<6G+oE@'	0!o{b&Yow1_ukGWF>UR-Da8p)?~b	sX}bQ>Wyn!g,OI]]WUH:w!SaItjOJ1_?_wgQBR_+P?xq+&cC%m<<3 P9'xA9iF'QV~C8Vt{ryIM<mu~s,5b*(	&Nz@dV_5Tg5j;V.*US?A7+t[.X<A8W*L6TGBicLWBb*u*0<x,L@aV]sg+VFl.d_Z];A')WX).[`![?	!<~A@n|TecBbc	!BW4V-?<%v[b!C8.g=]@8G0M 3NY_)Pd>5dL$II(I){?I|FFs8kEa=YvwU|N&HYZ)?cBa]Nm)BvY70r'IcJB?>Q93B3V+c_U<gQ++2*qLxaC]TE.8uCu14R?e J'	@dEOk^H~s<^m<Ezz!bq1D=P5}:%)-<WxGL0TQHTXyD>~P8)c2=C$ySb7akVg4VD6SKa^'Q6MB7v%Mj!Ir=7ZZUgvd!tmN4Uo'/pQNF.62@'/nQ=VnIo>_8|A/!Z&pPkhd<Yc+;bzxh+Y.:{]s5O_V#fjg78Y1s|uECE*_~@P}	E]8?<!n V<(P=i#%	8?	C=Q T,oK:&G*a_j^)^5kX5cHP0Iei-*F{x7AJ.Yu9+N<Z?iBkK1}$Qx[UJ~A<u p${~K^Pqte`ST	G']X jDy+{pjUcaXB:guY1<&@uZX}X> lUEqNv6c`i8ca|d>Dz|VTfl}BcDB|y:u 7yqNl+PaHIuU[@onJ/Sv>4]O2z]IFAD<ry6L~=4/oV0@VU`!SJ3'k % KA%TC}F=|#eua{&Z	8C|bt/Yt4JN1vQGTqj~?5QdJo#O,=I=&7HvvI#Y_U7?sUvkb[k>#@UTtAvAHZt/v nHbQ0AG`%h.RQb<>1f7fTDgz|M=OV~R.YSH$]#lYJ)5=2>|gb/S$J*	Xd[Aw	e)~~c li#M_]RL-`Y=;PUmr*L,d&U	jbh	Hr<wB'6PWZS4YtYVN'=(<]3,N_%~Qf<X	9V?9lh6|R&!88'Hy01/6+ac9r0/'78+J%Mhcsh=#G_9G`E3w;RZ+c}	AG=Yzz-qedzVP2rgkss4,E0OB59oh)#<HRKi*8'qY?F*oKseN0~|`R}!>:&(FAPGo'cW'!M1La,/ ^??ucPNdT%}OF^>%FkWR-F8wtqml1$La]$gXTE~uL ~RdHO'FN.oPf^?5Id]_mFw{'`8fOncf.+rEs(ZrU/G>RVr1l}}_}D=Jw xRWNAnJ(&e>[}X/CW{R-kKVc# <6M.fkBGnrL$TrVsRc!R	pm:o68ZdUJG_Q<=E_(dy46fO^lv=i;#0Cv,GddD+vR4YSB]EC$WS_MU|:~2	dJ2,[0=aues	FDbJqV8-@P0KPf	p:vJOZ%l<HOX#'&S0 3klL$%*zr$/u8Dn?O$3I49^MIYE cSr;w}DB~v3)~$0hu~]^~1EtuGqXev5t5+X}(s+	Jv|U@T9{Ue!O#{`b4,`=S4b grpu+jdxBJhxs0trroG8tX:G?-hI:4IlP0OK)`QE*G >;$|xp=t#l_8ndi!~V6,TZ@oL2k.QE/.9nR-]8OrW6L_.9@Yd@;t'|RO[J>s&)@4a$vO$kXaNY7O #%(~	']^ )=XN;.oX^vJWKmsn?NLq;J_:+pzX.-D&-;/C)(g#KNI3]Z5eYWA<(>?dD?!+Lr[8]sM6Y'Mq?=1OF@hi,;TAGHwb@L2~*AFyydfU?QbHsu`_P~F`kF/'E#7SnT$evtcEjAPz,ABw<@EkV2x_3<74A*Q0w&%(d|b8z)	ZwP?cVb;!)4&6D1:-V]WE_W.!w.PXG5v9+a04]K@e^0+a		FvMbO(aSr!Q]L] 2h7J_~sT'_q4B.qz!m5;8pQ2Z;os94;h@r:9$(r)o@UUZ;e .',7lZ9{+.@'TOA'h<s5_'Qwz@iGrO$ZLZ>Z`Bh|B}RM!5u7^InmRL56jA9roVNBA0	.kYZ0_Ic6.XU2!*w{QJY[6|:J0,Ld26'+<];,V.|I(h<U.ve#V|VN?;[,')	|GVmnhFdEGX.Gu|9Uk'E=~/*SS[_:9%_q^8A@Qk_VNB	iUz>1~Vo7PgOOl{CX>Pw|p&SG@tE#}a*Y1DkL5LA/NLl)7-8&XB2LRp%zgUQg-9	]!2ms:?G?OaN>%& hTL`!UYzu!A,)o5A}d:Xz6J/_`3J%hSKZvv_Ei1h*5#u0#J4',.K4a:xKLj$Zd}?k^&d=?u3%UN_`(?dm	_RX7fFMVGp]3L1s?1#U<%J`<iPD1N7%m%}A/h-+Hr25l)%2$WK+x8F{O,}C#Z+ZNmwH&x`cf0o@06K_7i4V)MU!xP}&r yJ'^!ZT}.6|	A^~lr*	M4e/}Z;L?aTuBMk{WYa)4&J:Hbuz[C&$[XANL.s!&tJ44]QYuuBOmPY18[wB?pM8g1pZG	4u?x^hn5tTE(hiX[STTIJ^~>yGV>R_M369	SW	mJS[?7Q`epL'+p/zl~ 2w#ugad#-:ESlk6@2qZDS8WPwTo6s6M1HVb/ORxE;bEk&3h0s<}eD%6(kS0]EJE_B1l=KSyr%LPk]A&28_B(XG`noK)KnO]2qcmXg{BFyN;XLRlciMAW;biy|(,Btk^Rso1$cOjM+8;yQDW~ZF>f(N*	(	I~ZYdZ3T#,sF Yg1eX5)w'hi%bLA.@kSei#HK(-W9$HUYa{q6E1$Gfp]!&A.3p,moej.D4;A?c_|tj6Hy'Mn4E-IYW?199{)VP5%Avq5-So^^>Ln6'fVEff:w;e(YOc'vb_w%CMLiTEM?. kq*q%TGQlFMld1;G[%-66v)W+6Yv%OOA[,cM!{r{F{%)bC&!*xcQ:JLXcT{^vD9;oT(3-N7Kb:}wR<R(;N]gRbdaJ	-]GE*`lQER)6EhWK|(UY`[0P5I[$,xU:<a9WTH*&-v#J9HvejZSj}Yw@5X~T4R9NZIMx9#-Pl3hLu;bjOL`a<EHp=@qON]QzDsuw=i` TFW[I8!1uI)&&W(FW 2lajEJO#4PbT^WBYk=Zg	CH[cjQ=|6{F[Y5#n-%401[7eQlCN [)i'M1ORB>KMev[dj9Wj^LsRASu}_B5+Rng^ySR<-qiKXvCK!J}c{-A/&Iy.!93kAV5:ItY]atA{jD a%0Wa(Jk`0e-4,B7O+x}`uNDWHS$N~Y0jLDu|=$1gg*$*gA2V%kklqs5_M,Z<J(dn012+9vzyu%$7hXo{m`&*I![xOcUW71=ZLI-rgc }m5IULs!HnoS`L!=o@(vvDz$%vkM+rX*/+r2[@G0k	5Ota<5U!L[DK<u;445INJbT Mc	=`X~;N`UQvQ#+I ]1DKr+	8}/VXS[t1c-AljVa^mX{/^J,#vltMRX6LO	2qb^=Od{SioL,-%vC~*E#Fi @2Uo[f08Mrd@b]7:T0RXf% ZBmjXfGy_qE:dj4Tx@:1M~`EDORs9b5Zf.M_-$e-:XwvrtvzBqN	RJ:R=K!W+_^vYJo,'3nJxz6$Bn/&jQ*8ul	<ji8EG0sLdGHDQg2X;564_lWk]p;&Cc'dsd6hQ:*W[@1P/e7)Ui';IN%lTN1q--@10Ryq^!N2ky]j$<y*R5X]GxuF~7`1%=4	nS$|p	k5]jh3`9u	YLPW;45$>Q1PYnL87U1B5YZE&c^q F~OuS,js7&MLmn8'a`;rPZ.@Iwv>-s-wWY]d%XOW*!wn?rd@q]<b>&dh-MS2}upw^'1[wT3ZqZUczY O$Q;y-JW.bHlx$Upc`l|.Ip|F<TaqDQF11ErX/<`ex_$D.`b:G9DIS,8]!hH Q<V7;.3T	J5GZPc+2 b@K}?pT<fS'w&1:`!S5-6qW2*|QM8%,Lh;$ZBrOt<kgLFbLr|t</64/o%d._s-(=r'I5cGX|~iTEn2^~.CDW<{opT'+!]%i;mB5l*|<8dU&zdEH}nibe20AY,	>iD`=j}bYSX}R3`h|&n50pYWd?';2h8pn>4]MvwP`MXSkpLjGim5j	AtJ`C}!Eu][p	55 yv:8bCMkQ:N%*6GE?Yvc,tP#p~Ae$=i9j}eM<&JThbupx]M!T_O;txOZ~X!'OHX$dT,H'B:bjayu(O+@QovV!aK]E	uTw6x2*C=bez%Cw|KZ6IG95HX5QeF5DZTb=wRM,isT2T Q-?IWRi)0[z^_E}y<qUNQX^Vq1<7ec{A~~OwJ`v4BP]RB.d&RH?]EGUSS+)'+Wp0,t*N(qSR/'!	r-tec[7lB`!y6MPRq)QD71}'F]g9M$89JFKh=FWC]a6p5>D @6r5C V}a/9zH!g@dMLN:~%8]Cvj8L,+=-VE=2H6BD_z 8WZZ1K_7EZGv1%OKuX'98i	%VNU4@A3Z2c5!iH ,&>P%<>aR9HLyuA'bSGR!gE>Ez/N+4]4W,Ukq,3<f2bRx;3Qq~5]='*yz.{_J6>.kSR2j%uUWS{c3&-4YA_lM(,QzR|Gx8$]t	pv5uGe@Yh`h{33HAex;),@$G7MMA,j4J~W5*6-i EO]p6T7S dP2!)X&AF+g.]GNPIM	!1#)3f+X4GJ>AA}knl^Z_:g#hc!Yu^gZ>rc,0z]JZXlEJjz/:_:wo'<Fq@rW9/{sDY75Se:x9-0.A&rcP.R:O%OS?*fzUF$P>9/]6n{WuM#|2VDg[RKyP/02vDxV~XF3*9+{D$KZ[3Nh@y>s3abxnK41+@?q>LLe1g`^{B)-`tr+De+Hq>-dw4hfbJ|cma]su-cO3Zd2H=`01hx8H5Tjl8Vf49zc-_3}U0|2.R(}:Em5%1hLf}p::i8.|;]m;iP i'CY{:E{LnC[-#p]#HCCYZV/KP(x@alkm~OjX%'mS)DMJ-H6H7-UW7km);#mb&FK#Y!zf0T|` r#UtwmvOJ]D|L+eLWt+tx3YGp2H*Mj/KB`]Apc0EiUunS5I{'g5XUok't6$BS3z`quVwVXH	>!HcV z|qTIHE>P]:A gg:ybVbb!N<b<Tx-OoZ]C)<+64DQ#</dpcC9*(&Dh3(qPU#0Hq	m~=$('GNfH:*-Z3'N/OHxmTKx,X-g.3		;];;d.C)4a!,Pn%;|]2 wi/iYQb&Gjq),me^k6b*w@P7P~!lemT7Kt3+Nn@&En:z.Nz+T3I%+S?CHpzgBY=R,J6W79&i`lH8'{Z(ysbcZs9GUS~f:VbZt*aM_+XnfYv[WIL%$r5]lly(r|['QMbi3g}t[aFuwM	w9ML:O&[^]TrbRdi	Q~d9ja#5Eba'	; 1Aczv4.Z5m[Kz8;R`'ePrM bO+ewg;aB}NOV2N@dT<cc82z,fZJ/,W0o>x;b; +,g6LJ;i;-P:bG5>X#ZY{Y@cBaY9	,Mp-Ba%#i;RcR?.ZCs_5ir]ZrYyIHU9`cS?QNm,RuG)'?k;u	yg_G0b|%aHZH$K&c^$HLex6UgVs]-sQc]DK4a!yE	|}#q4DTV`=&u4lAx0@oMI?[+LQ?u_ShEG_SjK>|^`yV;*:dy}S9-BnxV:x*NHtVB YSks_^Tc2oAsu	l:|NuMc 	faS;2O?Ua8jW~$BUAeKxl0_drm/F*qYS-E$>o=	n*yD-$g}''HQcFUV+.GO}#|bSJ	V %pliD*C@9ftXXqPhDJ/2sIJRF:sS(Q]3l9CD7v.d/2EG nJV~ p<^_{xoO`,Bkw!^{Rks>JgdCX,M];<))^ZVrs&|KyR22M|9*L:p%'S;`nJ?}pc0Z8tb(D8C2-jr4DAWZY	+V5r/^b_xqm:83pMOfg(<|Uz)a`J gc6[NJ&B)QO'i[>Uq5Fa!~9gcbOh1:]D88t2EYN|q{*--Td98n9r-k-!)ow:.dcEqQ$.aidL=s.b_-mA3-{}]hQ]*God'b8>p7&^k;sK!!6=3cl. +|)QoSHn|	g],pbNN6';/=+/<uvxQV9NA5G*;;iPn)U39wD?@vUChW:&5 )96K L/0u?NN+1rgPbT^`elxGyg>#><;QPT<Q_/r36TO4:)TXt2;o>{`%P<]D-j_Orh--	f~<9=iSi*Whpi2?,7IF0223$j?~ZJY	&?2.eW'!C%T<gXZ/b.+,:/NuO&:?];l`7l`Dk7*ZYA/wq$_Zomrn^y1[<r/	6,]|;fZW;:L@]	R=1b<EeJvASJ4Xsz 5:s#~?qp-gz@>1xL`nbxk%@.k'`Pg}SxXoB11K<|(M$kP	X @9'$-b`i/RDGxg[`RQkd |)W]Vt?&OLhI1h<8$l1Usq? p($wVu48CL=Bj))wb5&M/WJcIZ5lVjN$Xa.B;'	(+JbM8o[!Y$xV;8r*]B-A_!fWu6O{I2[K1_C$C[~].3q[)9Zy#*;19u^{wU,ZGF|l)dpGm!/NVaA!yZYZ$OM>Kw:7g5L51r;8s.Ng_,5W0r3:+y]1K6_inXT1^}j-e)1k$	)(h!xop&Z;:X13`y0kJ?;NVQH~`8|5z?m_?]3cqKaOLY`hzCYsz~?| _M:_*6wKh_XNIqDG>j*W37O;8`I+j0Y}Y%LI/Ca A)<1!9mRqsD{<PQY	u:[*d^M1TS%Y8?;)1Cel(>]k5%;@uivw9|87Ij1n-+Vc@V*+5U,5OeNqZ|~OV{]{p=QrsWA;o	 D1<*<|+2H?%UM^9sJc&2g-b5##NIt.D&cclYTAo>@!cW2?x$ Vm1%I-Zlb['h@zgjO]OCGOT|?FLL-)DKb5Aaq0(!{%UJ!0>{*f=K_r:B,8EVA[`e=a[8b'.Q@td0E	Q5h6!Z`_HY/Kb7^92S~Z?R3*xRIdC<K@05;F9n757*:Fh)@bclO1	D_#3F>rr>?<_0V>7VFI6XaqYy>[y%s3Uh9()}G=!Q?:(!C!|WKn~Z*BH.PSHK';I%d*BfZPrQq,_mw/!VtgD`cSo B7 >1'&<II}e$9*M!tl:ps9;f1:.~z6Zx5UZ<4, r D|N8Vv!DVd}u4WzJ|#0d+a-n{1OI=?BQ}=b3L>#2&d&06==tUs? wK	q	>dnd3y;}mi+Q9J>_4S	hwqpn7^X*<+/QY`/*$)99K!!x2?uC~>Ur73s~O.G!,3p9	&$>53H300K(Q.yOKISUJdXe'9>F$|zl0JzKyF&(t	iaY}nWy/Q4cIT0n8la<Nk e-@VRNn%jVSa) v!E1c,`MeROYc1;s'6-;1#P1nlI{diOF	pkI4'dN4<~-9R,$AMx*a8AsH eA/I x&8LsA'm3x;b:fjc?@6eR&y|t$#>Kkd	3WtUIN^J&K1C^VdD8+]e%TSKt*e@x{:`mI#C!/AR:z/[*0)74Z-{tw /)	Ph!|:<,)x3aL3[n8;.vXY{I,&2CemU>0a5~ip]DABP)ev7CA/%L],?lRD)XI!JG+R2s?_A,Y3.9T%E#W 7xo(5,i #E+rEhxN%6f0$U/@Rn)pW2Dl@s0dF @!X'L .1B!<Vol1gLZ0T;l:q7q+>p*ek)j1ME.%F05EX$B@#!.B*13j&eIgUVG2 aj_z*gw/t=e(`Sk;[Xc+ 2OB1g Ol}c! Un@d4t={YV#z(yE0nKt@rbJ'TLtMQ)xp(dP[[fW;Z2N[NsfTB##5{~@0eN:):Wc*A(yME	=_nvtK}12eNl6x|2x0^vO/r<Mo2kFI,}bKVKGW-O0?|;H9;-j_<}k$lSK8|cgn!`EhS~LM~NK4gO!T9+-zlu2a?GoBc`_`cYg~'V2iD>K`p&Xb9.-	 liN4Q-QgrbxFTDZ4QU2Y1Z15-	?z}L=2	?r43S;:)v8~@Cw*aO1(Q-IO#VXXN7#YWT|Cu^oW#U 	{7. xaZt7fL^!5'ZX:KdOwt^h9*H4lKirp#,3{E5Ax)OBrJbI_]s;=g^6R_j<3+RI(FM9On@2I	y}04X`D?IV1Lc2	HnS~>P!V	zc8jhseG$'A^,gY#8|]iMb]jSKpms	S#Q;.cIsO4%`:B3O	lYBA#O1&uw0H[-1)LW;`U8@+&0Cy3$HQ&xT;`c?NU~*5oCtX`J]xB`0Ga:G!WB~m9S;;5|}qNf>eD'}3%-bu0R2>*X3c9Lm/E	F?;p0YC>55#t :^<1$n>37V!*Npy`7F/gc4'yOS X%?wH)kE>9m9d+uX,M<{@:/q]*|Om5k2S6Tg&s2*Y_Pjk!-/)?V%R0VW@r&b$s?a*{O(&]Z~zre62sZRtd(Uk(l_45qWv0Mv!VN:)2/0)aEn>$|.b>g.&`Jf_g??L'aL|aud{r><R#EJ^sLY 	ek#&&IgCX%gaq_nY@r[b-I9/*,B~:&<|.oaLF[>VkM&-gH]wupAOH<AxX1cV!]Ok1hKpC~1$4EpYIg-6!Xw3	gNgX{-l&X^ceO0;}B<h.8:LzRf5>2/dF;L_,uX7}-3OFN	sgz9kXu+&%}ji?8rYWoI<e8xtI#dL:Sf,{[1b>}S-qX-8D9Y7%jv{rcba$%!.-Xb.NtE3H4WR88XzWW&Q]N,jY#4?^eBZ$m@</20a$U%!#^6Aw7;R`Z6_f2CLX:kX QDJSO+?I+D;_&h*!*X3!P<=7dP6)xE-E!jBLQM.;@*|ycsT]%NMMAC6Qk0nlK2>M$`D-7yUKi9N7a&	j)<`2uXu4 ;(Ctj#z5qT0No;oYG)1}Y><W*KJWv$6`LTMZUQ:/omKtGKQ7;KJ)p:OnI>C)24_fS@hJk|UB/f tW	L@xW:(<&&1*Nx$}0(@JYiGFN)FQ14Bm_Et	e<-_Jf2KiC+ANNa`wYA82]@~_Q!W#5xj,v)cdCOH8,4Kv&>yyPFVpm	#d@hQ4/Rio$dtwe_Je'JYzc(BML^50b@CDZ`ZV-7^`STL;o9e_FxW0RthsWTVE]99A4Z5g HH,sg^a.z~49pB#TL-_n`GNnY(4NNM1jfD75.'zyO?]GLZ>5Kl37&=T3< Ii{Y`edC5<C@2K:O?^4cpZB{+6|uxgj4Dp^01#R/-b:LB0cEiL'-<kr&1,fJFYKDe](t^tqF^Hg,;UmQ:B4m.N,>a1*`[0U9P)FqL'CK[&Nt(2I3ZxF9u[)M5^FfHyRE}UauDMtt==n=)9j>'s^({6Db`lbrz5&5wc<MHd3+03H^2XYVJ2~^w?Xzkz$2B[')&o`PjJJD;2(A@B+iWZ25<G-R}Q0/<e2P:p}RPN2&:Y|T%U{TFRh~X!&b=X86-$6 :Y^&&n3S$E_RO	2SaK F{}T{<531(S*!]u`>d7ujec7aB+,nT;^MIkE(Z=>?MLDs74XIE%fH:f(%$?I-M2hvu6OghGhFnJ9CKHo{Pc'iU I0~R_~I~dZ>G{c+^@vlg#;E[.R9]4O[r<Ex EWZUYLLuWj!'Bxk;~^7GAtn)$6JT,)hOA]^ni'OnE|7dkT<0]OZ_?Q/F/8o=~_9gt|5?;+ mY<Su=v.WP1>F,KI|ncREGZi19yqve2LC|ce3zE2bhlUoHXHu0>e{b=UKUob:z$i@XSq~0GKB.0W8*MYaMot)*_a]>sy=,w#W[V5D*F!;OU/lxD[oO&PU@M;E	%Q7QCMI>$iXGQE[E,Pc]Fu&zbNw44ZJu.eSnY'nu7hxK#tOOzp]~^)N%y,*-85EOBi[a;#(@UhUi`Tp&+>iHF^EOtlxT(2Bl10D+r>y'YWTRgL^KTiriRYm7:yJKQhXDKp$>L{/[IA)Lhgv!$4FXFVUq^-tMy,6jtaec1p}x!kRjy1SQL- oW -0VU{HXCBCPNt)H$$Q`XWlY5Jo{3cS,beC=[L.9WDV!FC26E}'	}T&6/`c><4_fy'(CE$OM*=bW{2_+KRV&>KUQbMl|29cOynRH,fG@5y>H[N88|?>{@TX8p2gUo^Vy)z<5[@pQf,<z0k/FWABOHu+<[ ^G:[cS16|O208 wKVL(BC:81/C!$f!.	y<U}SnH@Hj!1	EYJme!4>E?	S4]A@Skw9`tV,JDNX!0W%9%yZ*e[8$<nPA,<)R$`7[> FG6YJe'8PPD01n9PZGa	ByC1O*),^4DLpTMCZVL	cT}pUF+aS9V`k:.nl77P+GL	ja$	3SkdbYw5c'@tW9P(nVw8kM5?qJDFl'H?:JEw9F:/	v|&!*9i'%+9`E8302jHgQ`F'2G=*BmdTA;nM'ZY%HBDNIw;01L<9du2:Tlgk1qaXHkSP!! (t^bEnQDjNW'n}4)7Aau)(y$za<TcF6Uyr|p{a(@VX9OYGCX_vFa}+^:NY#)8['(n]s37;^>FNFcNuXjDHUm)c<e<Ny+'cjx%JGcUG}0!is>R5#[f^-t9}Z?A5HwF2E-'XoJ7O8AMa]r@LD*zwF|DxMEUF3D'v}*3MI!E~F	~=C@`==85!;`&G!'AM1vU>n}k_6pYRH|UC9jEOAN>/xyYOtDK*>d8o{@CD{f+{k78WRVXb*J#|EYQR;]h-R?54>X#O#+!y?GVTP(h-(//($CY4/>Ix,wK%L%k*QXW9wOag%Om@nUQcA!7#COKDr![aZ^u@yQ	m5]b.%vJL-t6e>g/+=B9h?IVE0+.M	#A3H>;PK}x>G4u#Z!iu_V;j/~A^ANd0hvIG.Ll(tQNSsv>cd*B39'`#&b}TaEY, D+]HF|E:z5q<jyQ7rh$7k1*56vtX#L(CVl0_l!?@6Uc]AhbtS3_Bb+<m!y0}-X A@^D/!d/yU)Ut?db-!?aLPJ:|(L+BTGUioIINEgg*8KjO-0Y.N:1UlQPa=s&fQ>SX)|p[0._op&K>gsJ#v`gj'hzZJMk[;)1G[!>bS_iS:%:9ysWTl$^|ld^<ZSaSU3vt/5s kg4-'N?z-mDT3<s?MZoG51B):EYDs=6e+-uM/9pi`e[BRPTe5J4=N-)?&u{ RM=OwkzgobUIKXo8>,Cd%E4ddCb9$ES/j=	hE}_zM7c9*@RD`{c[#o| bI7(yIAJR%'0^HLBw+$@#>h-K[e;h}$i3YEukE2P@TG(Cqtup&]/q;%!e-gcw~JvIrnvo]aX<G$@onIzCXi7Q6dCS#2EhX?t*Yo;DmI 1092z<T+xc< ={e66%ci)bz&gAf0T+l8j7,47WhwJOk7i9w$ GT<^@6]X/&[/ck@;MCvS?^	>.b$K<WIE`/9ljqVuPN0,0I+4{uk4d1v>LD'3OhD/=<%;%]N!$g|	>2/q*N+*?m	UvwRJ'JF3_^O`v0e*c/W1'mw(ucYnL94I!DR+;reSwUC+@?7M*OWX2}R6{>'Q%O>BzTw5	2W.&sACNzdB	-W<6=On$4S1[3k :<Z3jIHTnj4l(c<WH{x[`N stHcQA03{;bmY]8Kd<tIQ(g2%:34Bpr5=2pv:+Y}N_V;>#%chqCj9z!c5.2}]$tl/7HLNUk[WTUTt<DI2N=OeH:&$rKLq(^gb$#QaMkTO&8harPJ{`R,4F}>`0iybinp?%J#*+ niZ=/	Z0I|{e~PQMq$#=>uK[7 N;@cfW}Aoe;FB}LI iUjJjEw1**1k+}s)H4?0dU{`'l$8LYGJ;d37BTwe`C)V*u;090[Jkj@9GJ%+pqo/j8<t@zYQ.S*]5(H;le$cGYT`9ia|)%Bl %_V$R#(;m	_U	^`d=IkHXgim|U0'C_CreezMa=kblZ&	j)N=/tq=u3gQ[QBQxE3F	n~P;@o5+qb)iks5F)<Bp t*pv>8Yho|&W*a|6]$3Dv&<eAa<bW-,R{|ci_j2S,k?DZQ'B&{=Jzcl2	b>Y.R(^W<!9$p/kGdg!Zw,qk)JAF	qgo{@ywCN3!oPW*	;7UM'V%vkcCHs@>:rMf}fpLp>q-<a#Z2Q,CTV/J_6^RJB;~`p[|^GiZh7y6FqKQ4x[WN9UP_a[em2>8<.mG34B2fi'& >R$xND|1gv-$:[-%>	I2a|3'MfF&fb&=EH.%%Qh+e }fSVNbg	Y~L%lA}c!1ruOYuOH2/cQ69KM1-#.}`3ixNXg9&I VV_&3eN`W#Om*GaF7UD>eLrL:{5{kZUkUIo[=CS=:HiPdkB>q54%@>`*,?oDP	$QX7!B{] .xj&-@*<w_;EgZaW:NUMCI#mP+4br3bnAU`Un^uwq1@QA1tPbi)jd~Bl'O3jn}/<uN}csI?%Tm[C#B</ch=J-}Mz9N;YWW0*mrHm[{*+8k&(dI:Tfu]?OvlHu X&3;BrQ	=!3InZ~OG.Z *BbB@,RE	!3<#c21Za0)8sHnq[J/K9^!48tiH>IrkQ<%[Exac))*u>~5hTkxx#*nOX+8-jNXa55$G*CrP!H@C`'nc0%WnD8_5eoSEy~xd*@0~^blPn]!-jR+UohQ9|*nFUVTNhX<E#F.-Y#	gH'}-0-:Y]O/!l#OufSJQv+?x)Gc`=BX45E)YU%_rHY5k;JMe6/z9(`(vZqci Tf2+|:r7[O7Wm$:QD~NLZEtuM5G/B%3fWN-NfH*W6l#-<WYtqENZvhO9}cxzYed(o;2FI`*B$,Xi~^c5Y7wBFK+?Jd{en]2 =)#CHykIM;TlC*$P]m'DGC0n@/!'L;c]!&^>'WC<p]v_l6`zA%kAoo	KTC]	,bJ{R$ Y_(T-)L=/f@g.M?lKLu(>&*LAI6CL*(]~z91@?O!FWmO.aC9v?'E-'fxr<L.u+,(+<:1 %7hgUajN`MM+ct'f0%!.zO(%;Z#GoZ'!' M$~	nOdE>,uZp#|;`^+&p=k?xd|Ro+_s+	!#f^F6.%SFn.c[WlJWf<|8}9xlEcLG2Ru.wH.F!Ot?!4bjMIyBm!)E,SHK7(>,{3>}@52@p[~8*I~dB^WlT}nE?uA(pUVp(4R VH	`atrC	&cD;9w-I*,i7zk2Fh0x=}C|%h%@=A'MjJpD3SfY&K,e7c;G4A?3(Y3pu,V0MIb(Gfx?',2la_aaVGC}M	u2H=O<a*S.)gB&@~+*5M/GbK5I$q-Fte.2$J?1g8t$+l=M+$#FV;B'2,)AhIn**+&HNK6s(VW1fNL*go*N6u97z-o%2Ku1V00Pc.qY+!fxGcb-r'mU/.:Q1L,gie*@@'SU9N]h{?D-um!<#zcmUL$p?,*,RaMpFPG`%/0CEJYSsek2bWOqJLx}	MmNv@IFdyJ73C*ScXUSH;k 	bqL%yXXCZMGRZbxQySqWI')w_';PN[QCHy&^Rz5}*u-^uXh?jXEz?n'*nX&a<`NayI;'d_X[PgUZ=QY{.!-PrK#DBD9Uh:G9uniE~vM%_P,T[IbXyL:8uX(_n<+KvU+81(;8l8%;|x`Q=%g-33C/oBx1&o3#EW?Rt#0YV2X]ujWX^9@[*aL}mfY9,{#g,1HAe!fMDR	K@JZbnn	0$|WsTr>lr_OjASZx'=ABhMDSP K4O@H ?-B<S=cg%Vu3OHc/6;6.--VoyW^$ns@=YK8EM>$.QJMM86O9=x?8^Zg!lf$_O7zM@^qU9^4?&O+'5gSMxuM=%%<[_ F{$3(G&a`Qaf=LG_}j:xx2>]1W>)Lj,!)/v$A+[P49#H5o.BgUm-oXP0 ;[%k?|Tk9#C3TY!{DdG9{YwM{|#34!#dRDVeO@Dw3]G$;.?-jz([^p99-nn,&MMVF#Kf~|_[nCXR?|q|6#iC8A^Wdc$Z]7` r^25PS$Mw!`<CD-GDf'q&opaKRAq2oCR,b#(%*?O3w>B{rKP?KE-D	mo8}_Z#0;DXrV-`~:%yud<[KeU8	mm+ohrE-0]IR9.UCL^BwvL85.)RYc@(g|ik!5(!/kToVM(@5WO8MgwE	g7mhoHeK['XQU0:ZZ5jz_Cw9nf-!&	;^.0K	A-kbe;!N0o7Gbbq=G%U1)Ht[3mF[Edt&/Vu{`X92T/'QJ1D?O	<1]2Wq]Q[Cr3]b-Bjm7LKxIO~`n	i`yvtxe/g9PMg%QMsvL=6d.!iXNIV{,ZHLO`.%[ZrEiMnd&>Fbku:@DYO3S0I,1w-`9@}W!bN8NQ|(U8Q=GjB2! q/4Jp=Oy*~u[0vb=V_(=-@!ch#gd	7-l2(SG	*GMQc%5KW1_mb+_X|5^)8t	YKZ/*gk5H-L}w?K/^S=EU:J`E!K>o|SRZ^]8ge{,Dpt]nniZ9-jYa|[caj*S|;Sv:(0	,xB?d*Xv'b	 `!((}!E3Q]h`{OsVz,Ush]7+D+Y4^v#YoST$Y<C)>h@'#HO,L~-7.2%oy(Y3Up#@p7bw;M$12N&Z<^8Yf*/o_>CQb1fQ6)p|Zz#*%gST`:7oi.it@V&;S6W21AQ/G 1JLH(9*>0'=MB_	wjLj	,g<b0h(~A~k%P/1dO2|lSpn	MN!g%C @O3nonGk(Oe55X|V0^.=	4@F5E5^^2P[.N	PetWN<5Ey/|FD)LmZ?20Z0$lp>9rJ^>Z0(Vu5=i'.EUgZ0LV3rdDnew]W<+p_K18Pf~6N'FDY(aH4>-?np#ykA<5=qV=&b(&62Q;L)@35d	'a&wcRSBxBD.9F}:~-b,-3QnRX.>9 -HWe$>zW$6-q]#1GA5/LA^mJ5.Q'0[[ i_A (kQ1*nOOID!~!#?GCg^*mg_b<whjCR,_O>qDS>mLY6O%*A#6RZmMk/&]rX!%`}NDB:W 	}<x_%CEJXe$6zT%xV24x;!6XWAJ`$*4r*NB(D<[%(dGYbQNC7z$r9?C]7VSsLa3_e/{//j-U^lg@/> $dU4xwc[<C:Lb	tKCL9@2hm5@fSS[0Wv])^QKD;VI+*WLJFCqT;;%Fs3w!uhJ>x9I/V,MO8WX6H8{tEt wWujL!IV5nF!A	nY@z6^	1>qe.Q__f?N1}(ZK8rbN0.O8870rB=)[&Pd&Y,7Zpopl/B( 7,W'YQgk0>r^wy		^=?iJzy'z/WE4K$()(DVoeZiI,_?r&f;g#82mi<Qbv;=*!>:GF#?[d7X!+@U+[yGWT@yR-};aZae<]|=$@7*rdIx]D7l)oMYb4(l44Q)MVgJwE;zv^~'^$kRtxFH	;~3X=PRD% [[Mq{%1q0]K5K$kwB|8J-#O$=ls>3=S@qU3BzI${76)Z#w-Ys$WNSGCWjrb.21Yh ~[m@vEjw_qE iGt[qTo^Ly~-@u&*e,w41gfcoJ",92794),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16375,1,0,108,1,16375,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44828,0,1,0,6087,44829,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5504,1,0,108,1,2257,0,1,0,138,2405,3359,0,1,0,158,3522,5504,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,1954,0,1,0,228,2183,11581,0,1,0,122,11582,13438,0,1,0,392,13843,14653,0,1,0,111,14739,15795,0,1,0,301,16071,16373,0,1,0,549,16890,17044,0,1,0,125,17144,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,28640,0,1,0,45,28641,29434,0,1,0,389,29739,29746,0,1,0,180,29747,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={30189,1,0,108,1,30189,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35895,1,0,108,1,15950,0,1,0,58,16019,19644,0,1,0,205,19851,31953,0,1,0,110,32076,35895,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,2608,0,1,0,444,2910,7666,0,1,0,57,7730,15176,0,1,0,247,15430,15690,0,1,0,106,15691,15864,0,1,0,92,15908,16003,0,1,0,118,16128,16748,0,1,0,109,16804,17958,0,1,0,104,18009,22234,0,1,0,106,22347,22619,0,1,0,280,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,45051,0,1,0,184,45222,61780,0,1,0,73,61866,68080,0,1,0,67,68152,70389,0,1,0,253,70547,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,76409,0,1,0,86,76435,79385,0,1,0,160,79558,80690,0,1,0,179,80738,80885,0,1,0,267,81083,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,1948,90623,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={49353,1,0,108,1,49353,0,1,0,1,1,0,10},Bodies={61300,1,0,108,1,61300,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36581,1,0,108,1,36581,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172793,1,0,108,1,172793,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38255,1,0,108,1,38255,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,16080,0,1,0,136,16204,19611,0,1,0,197,19777,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={73397,1,0,108,1,73397,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106614,1,0,108,1,100586,0,1,0,64,100663,106614,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55204,1,0,108,1,36744,0,1,0,91,36842,37064,0,1,0,112,37183,37292,0,1,0,49,37348,37577,0,1,0,45,37629,55204,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",6206},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",3420},{"JetCabin",29837},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",5854},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",640},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
G.opening=shared.NYDOpening if G.opening and not G.opening.done then G.opening.G=G else G.opening=module("Opening").new(G,player)end 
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
if tip and tip[5]then 
local o=rig.body.PrimaryPart.CFrame*C(tip[1],tip[2],tip[3]-.62)*A(0,math.pi/2,0)
local tube=G.part(rig.body,o,V(1.3,.46,.46),0x8D9296,Enum.Material.Metal,Enum.PartType.Cylinder)tube.Name="ExhaustTube"
G.part(rig.body,rig.body.PrimaryPart.CFrame*C(tip[1],tip[2],tip[3]+.035)*A(0,math.pi/2,0),V(.02,.34,.34),0x08090A,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder).Name="ExhaustTube"
end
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
versionTag.Text="NYD R177"versionTag.Parent=hud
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
if walker.x>R.origin+1700 and walker.x<R.origin+11000 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12),up)if G.liberty and not up then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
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
G.safe("sky",light.rainTick,camera,G.limbo and player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach",hrp and not G.limbo and not player:GetAttribute("InApartment")and not player:GetAttribute("InStore")and hrp.Position.Y<40 and hrp.Position.Y-3 or nil)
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
G.safe("sky",light.rainTick,camera,garage and G.studio or adaptation>.36,not garage and v.y or nil)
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
if here.x>R.origin+1700 and here.x<R.origin+11000 or G.airport.active then G.safe("airport",G.airport.tick,here,dt)end
flow.footMode=true flow.realCar=G.story and G.story.car or v
flow:update(here,dt,false,D,index,palette[paint])
flow.footMode=false flow.realCar=nil
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if os.clock()>=(G.shopTick or 0)then G.shopTick=os.clock()+.18 show(here.x,here.z,false)end
G.photo.tick(dt)
if G.shine and rig and rig.skin then G.shine.tick(dt,rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,not G.limbo)end
motion.tick(dt,false,v,rig,nil)
G.safe("sky",light.rainTick,camera,street.on and(player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach"))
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
car=function()if player:GetAttribute("NoCar")or player:GetAttribute("OnFoot")or G.limbo then return nil end return v end,model=function()return index end})end)module("Hills").at=function()if street.on or G.copter and G.copter.flying then return camera.CFrame.Position.Y end return v and v.y or 1e9 end module("Land").at=module("Hills").at if ok then G.walkin=res else warn("[NYD] walkin: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Garage").client({G=G,R=R,player=player,street=street,Motors=Motors,palette=palette,Walk=module("Walkin"),freeze=G.freeze,chime=function()mix:chime()end,net=function()return G.estateNet end,garage=function()return G.estate and G.estate.garage()or{}end,
look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,veil=function(on,t)if G.estate then G.estate.veil(on,t)end end,beach=function()return G.estate and G.estate.beachBays()end,
bay=function(f,k)local E=module("Estate")return E.room(f)*E.bay(k)end})end)if ok then G.garage=res else warn("[NYD] garage: "..tostring(res))end end 
do local ok,res=pcall(function() 
return module("Pools").client({G=G,player=player,street=street,sound=function(id,volume,rate)if mix.muted then return end local s=Instance.new("Sound")s.SoundId=id s.Volume=volume s.PlaybackSpeed=rate s.Parent=game:GetService("SoundService")s:Play()game:GetService("Debris"):AddItem(s,4)end})end)if ok then G.pools=res else warn("[NYD] pools: "..tostring(res))end end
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
local more={}do local shelf=root.Parent:FindFirstChild("NYDAssets")local own=Motors[index]if shelf then for _,n in ipairs({own and own.asset and own.asset.."_v3"or "","gun_pistol","r126_street"})do more[#more+1]=shelf:FindFirstChild(n)end local n=0 for _,m in ipairs(shelf:GetChildren())do if m.Name:match("_t3$")and n<26 then n+=1 more[#more+1]=m end end end end
if#places>0 then G.safe("warm",module("Opening").warm,places,street.on and not film and 170 or 300,9,function(k)ui:progress(.7+.29*k)say("УЛИЦЫ И МАШИНЫ   "..math.floor(k*100).." %")end,more)end
if film and G.start then G.start.film()end
if not film and not garage and#places>0 and not G.ride and not(G.story and G.story.on)then G.dive=module("Opening").dive(2.9,player:GetAttribute("InApartment")~=false and player:GetAttribute("InApartment")~=nil,function()G.dive=nil end)end
end
G.loadTook=os.clock()-G.bornAt ui:progress(1)
if street.on and not(G.career and G.career.guiding())then
for _,tip in ipairs({{1,"ДОБРО ПОЖАЛОВАТЬ ДОМОЙ"},{5,"ЛИФТ ВНИЗ   •   ТАМ ВАШ ПАРКИНГ С МАШИНАМИ"},{40,"КАРТА ГОРОДА — НАЖМИТЕ НА КРУГЛЫЙ РАДАР"}})do
task.wait(tip[1])
if street.on then ui:message(tip[2],4.5,now)end
end
end
end)
task.spawn(function()
local frames={}
local halts,things,lua0={},0,0 local stats=game:GetService("Stats")local function count()local ok,n=pcall(function()return stats.InstanceCount end)return ok and n or 0 end
local conn=run.RenderStepped:Connect(function(dt)frames[#frames+1]=dt
local spent=(G.frameCost or 0)-lua0 lua0=G.frameCost or 0 if#frames%15==0 and dt<=.045 then things=count()end
if dt>.045 and not G.opening and#halts<40 then local n=count()local c=camera.CFrame.Position halts[#halts+1]={dt,string.format("%d/%d%+d@%d,%d%s",dt*1000,spent*1000,n-things,(c.X-R.origin)/10,c.Z/10,G.lastBuilt and os.clock()-G.lastBuilt[2]<.4 and G.lastBuilt[1]or "")}things=n end end)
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
table.sort(halts,function(a,b)return a[1]>b[1]end)local halt={}for i=1,math.min(5,#halts)do halt[i]=halts[i][2]end part.halts=#halts table.clear(halts)if G.loadTook then part.load=math.floor(G.loadTook)part.first=shared.NYDOpening and math.floor(os.clock()-shared.NYDOpening.born)or 0 part.came=shared.NYDOpening and math.floor((shared.NYDOpening.G and shared.NYDOpening.G.bornAt or 0)-shared.NYDOpening.born)or 0 G.loadTook=nil end part.heap=math.floor(gcinfo()/1024)
local rows,words={},{}for name,h in pairs(G.heavy)do rows[#rows+1]={name,h[1]/n*1000,h[2]*1000}end table.sort(rows,function(a,b)return a[2]+a[3]*.05>b[2]+b[3]*.05 end)
for i=1,math.min(4,#rows)do words[i]=string.format("%s %.1f/%.0f",rows[i][1],rows[i][2],rows[i][3])end if#halt>0 then words[#words+1]="| "..table.concat(halt," ")end table.clear(G.heavy)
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
local WAYS={alden={{{8.6,27,0},{8.6,20,0},{8.6,4,0},{7.5,0,0},{11,-3.5,0},{12.4,-14,0},{14.3,-20,0},{14.3,-27,0}},{{24.9,17,0},{24.9,14.6,0},{24.9,-7.6,14},{24.9,-10,14},{20,-10,14},{19.2,0,14},{19.2,13.5,14},{13.5,13.5,14}},{{19.2,13.5,14},{20,17.8,14},{24.9,17.8,14},{24.9,14.6,14},{24.9,-7.6,27.6},{24.9,-10,27.6},{18,-9.8,27.6},{12,-4,27.6}},{{0,10.6,0},{-6,10.6,0},{-15.8,2,0},{-16,-17,0}},{{12,3,14},{-7.6,1.4,14},{-7.6,-5,14},{-6.4,-11,14},{-2.4,-8.7,14},{3,-8.7,14}}},larkin={{{8.6,27,0},{8.6,20,0},{8.6,4,0},{7.5,0,0},{11,-3.5,0},{12.4,-14,0},{14.3,-20,0},{14.3,-27,0}},{{24.9,17,0},{24.9,14.6,0},{24.9,-7.6,14},{24.9,-10,14},{20,-10,14},{19.2,0,14},{19.2,13.5,14},{13.5,13.5,14}},{{19.2,13.5,14},{20,17.8,14},{24.9,17.8,14},{24.9,14.6,14},{24.9,-7.6,27.6},{24.9,-10,27.6},{18,-9.8,27.6},{12,-4,27.6}},{{0,10.6,0},{-6,10.6,0},{-15.8,2,0},{-16,-17,0}},{{12,3,14},{-7.6,1.4,14},{-7.6,-5,14},{-6.4,-11,14},{-2.4,-8.7,14},{3,-8.7,14}}},
dunehouse={{{9.6,20,0},{9.6,12,0},{18,12,0},{19,5,0},{19,-24,0}},{{37.4,20.2,0},{42.6,20.2,0},{42.6,18.6,0},{42.6,-5.4,14},{42.6,-7.4,14},{30,-6.8,14},{18.4,-6.2,14},{17,5,14},{-11.6,5,14},{-11.6,12,14},{-18,12,14}},{{-9,3.6,0},{-12,5.4,0},{-20,5.4,0}}},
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
for i=1,60 do live_(.05)if h.shut==1 then break end end assert(h.shut==1,"the shutters stay down")local s0=v.serial down={}down[Enum.KeyCode.W]=true local hi=0 for i=1,240 do frames(1,1/30)if i%20==0 then task.wait()end v.speed=math.min(v.speed,26)hi=math.max(hi,math.abs(v.y-base.Y-(f.gy or 0)))if(base:PointToObjectSpace(V(v.x,v.y,v.z))).Z>(f.gy and 88 or 44)then break end end down={}local q=base:PointToObjectSpace(V(v.x,v.y,v.z))do local ob=v.obstacle if ob then local w=base:PointToObjectSpace(V(ob.x or 0,ob.base or 0,ob.z or 0))report("WALK109 hit",string.format("%.1f %.1f top %.1f",w.X,w.Z,ob.top or 0),tostring(ob.kind),tostring(ob.material),tostring(ob.w),tostring(ob.d))end for _,e in ipairs(R.extra or{})do end end report("WALK109 out",string.format("%.0f %.0f",q.X,q.Z),"blows",v.serial-s0,"height",string.format("%.1f",hi))assert(q.Z>(f.gy and 84 or 40)and v.serial==s0 and hi<4.5,"the way out is blocked")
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
guard("cabin178",function() 
local V,C=Vector3.new,CFrame.new local X=R.origin local Ca,Je,Co,Ro=module("JetCabin"),module("Jets"),module("Copter"),module("Rooms")local S=H.copter local K=G.copter local J=K.jets assert(J and J.cabin and S.cabin,"no cabin module")local M,N=S.cabin,J.cabin
for _,m in ipairs(Je.models)do local d=Ro.DATA["jetcab_"..m.id]assert(d,"no room "..m.id)local wm,h,zEnd,zb=Ca.size(d)local w=d.marks.door local sx,sz=Ca.walk(d,w[1],w[3],0,0)assert(Ca.free(d,sx,sz),"the door is blocked "..m.id)
local step=.4 local seen,queue,n={},{{sx,sz}},0 local function key(x,z)return math.floor((x-sx)/step+.5)..":"..math.floor((z-sz)/step+.5)end seen[key(sx,sz)]=true local cells={}while#queue>0 do local q=table.remove(queue)n+=1 cells[#cells+1]=q for _,o in ipairs({{step,0},{-step,0},{0,step},{0,-step}})do local x,z=q[1]+o[1],q[2]+o[2]local k_=key(x,z)if not seen[k_]and Ca.free(d,x,z)then seen[k_]=true queue[#queue+1]={x,z}end end if n>20000 then break end end
local function reach(x,z,l)for _,q in ipairs(cells)do if(q[1]-x)^2+(q[2]-z)^2<l*l then return true end end return false end
local lost={}for i,s in ipairs(Ca.seats(d))do if not reach(s[1],s[3],4.6)then lost[#lost+1]=i end end local pilot,tail=false,false for _,q in ipairs(cells)do if q[2]<zb+1.8 and math.abs(q[1])<2.4 then pilot=true end if q[2]>zEnd-4 then tail=true end end
report("CABIN178",m.id,"cells",n,"seats",#Ca.seats(d),"out of reach",table.concat(lost,","),"to the pilots",pilot,"to the end",tail,"solids",#d.solids)assert(#lost==0 and pilot and tail,"cannot walk through "..m.id)end
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()local function ready()for _,m in ipairs(Je.models)do if not(shelf:FindFirstChild("jetcab_"..m.id)and shelf:FindFirstChild(Ca.WING[m.id])and shelf:FindFirstChild(m.asset))then return false end end return true end while not ready()and os.clock()-t0<100 do wait_(.5)end assert(ready(),"files missing")
for _,m in ipairs(Je.models)do local u=N.raise(m,m.color)assert(u,"no cabin "..m.id)local n,w=0,0 for _,p in ipairs(u.parts)do if p:IsA("MeshPart")then if p.Name=="Baked"then n+=1 else w+=1 end end end u.pose(C(0,900,0))local lo,hi=V(1e9,1e9,1e9),V(-1e9,-1e9,-1e9)for _,p in ipairs(u.parts)do if p.Name=="Baked"then lo=lo:Min(p.Position-p.Size/2)hi=hi:Max(p.Position+p.Size/2)end end local f=Ca.FLOOR[m.id]report("CABIN178 file",m.id,"pieces",n,"wing",w,"room from",string.format("%.1f %.1f %.1f to %.1f %.1f %.1f, floor at %.1f",lo.X,lo.Y-900,lo.Z,hi.X,hi.Y-900,hi.Z,f))local wm,h,zEnd=Ca.size(Ro.DATA["jetcab_"..m.id])assert(n>=3 and w>=3 and math.abs(lo.Y-900-f)<.9 and math.abs(hi.Z-(m.eye.Z+zEnd))<1.2 and hi.X<wm+.8 and hi.X>wm-.3,"the room does not stand in the jet "..m.id)u.model:Destroy()end
local pr=H.profile[me]player:SetAttribute("Wanted",0)pr.life=pr.life or{}pr.life.heli={own={globe=1},on="globe"}local ch=onFoot(V(X+6560,4,2420))local hrp=ch.HumanoidRootPart live_(.3)S.toHome(me,"globe")local q=Co.read(player:GetAttribute("Copter"))assert(q and q.id=="globe")hrp.CFrame=C(q.x-14,4,q.z-26)for _=1,20 do live_(.1)end local o=K.shown[player]assert(o and o.u and o.salon,"no door to the cabin")
hrp.CFrame=C(X+6000,4,2420)M.ask(me,player.UserId)assert(not M.of[me],"walked in from afar")player:SetAttribute("Wanted",2)hrp.CFrame=C(q.x-14,4,q.z-26)M.ask(me,player.UserId)local wanted=M.of[me]~=nil player:SetAttribute("Wanted",0)if wanted then M.leave(me)end live_(.3)hrp.CFrame=C(q.x-14,4,q.z-26)M.ask(me,player.UserId)assert(M.of[me]and player:GetAttribute("Aboard")==player.UserId,"not let in")for _=1,10 do live_(.1)end
if not N.on then report("CABIN178 why",pcall(N.enter,player))end assert(N.on and K.flying and K.flying.aboard and G.inJet,"no cabin around him")local shot,pics=shooter()local function rel()return(o.u.cf*Ca.frame(o.m)):ToObjectSpace(hrp.CFrame)end local a=N.on local p0=rel().Position report("CABIN178 aboard with",wanted and "stars too"or "no stars","stands at",string.format("%.1f %.1f %.1f",p0.X,p0.Y,p0.Z),"light",G.light.S and ""or "","exterior hidden",o.u.parts[1].LocalTransparencyModifier)assert(not wanted and p0.Y>2 and p0.Y<4 and o.u.parts[1].LocalTransparencyModifier==1)
local function camAt()local c_=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(workspace.CurrentCamera.CFrame)local l=c_.LookVector return string.format("eye %.2f %.2f %.2f look %.2f %.2f %.2f",c_.X,c_.Y,c_.Z,l.X,l.Y,l.Z)end
local function go(x,y,s)K.press(x,y,0)for _=1,s*30 do frames(1,1/30)if _%3==0 then task.wait()end end K.press(0,0,0)frames(2)end a.look=math.pi a.x=0 local far=a.z go(0,1,7)report("CABIN178 walked from",string.format("%.1f",far),"to",string.format("%.1f x %.1f",a.z,a.x),camAt())assert(a.z>far+6,"does not walk")local inb=0 local out_=0
for k_=1,40 do a.look=k_*.7 K.press(0,1,0)for _=1,18 do frames(1,1/30)local c_=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(workspace.CurrentCamera.CFrame)local wm,h,zEnd=Ca.size(a.d)if math.abs(c_.X)>wm or c_.Y>h or c_.Y<.3 or c_.Z>zEnd or c_.Z<-4.4 then out_+=1 end if not Ca.free(a.d,a.x,a.z)then inb+=1 end end task.wait()end K.press(0,0,0)report("CABIN178 random walk: frames in the furniture",inb,"camera outside",out_)assert(inb<10 and out_==0)
local s1=Ca.seats(a.d)[1]a.x,a.z=Ca.walk(a.d,0,s1[3],0,0)frames(2)local what,_,i=N.near()assert(what=="sit","no seat near: "..tostring(what))N.act()frames(20)local s=Ca.seats(a.d)[i]local p=rel().Position report("CABIN178 sits in",i,string.format("%.1f %.1f %.1f",p.X,p.Y,p.Z),camAt())assert((V(s[1],s[2]+1.05,s[3])-p).Magnitude<.1)local sent=a.sent assert(sent and sent[4]==i,"the device does not tell the seat")live_(.1)M.move(me,sent[1],sent[2],sent[3],sent[4])assert(M.of[me].seat==i,"the server does not know the seat")shot("phone_seat")N.act()frames(3)assert(not a.seat and Ca.free(a.d,a.x,a.z),"stood up into the furniture")
for i_,s_ in ipairs(Ca.seats(a.d))do a.seat=i_ a.back=nil a.x,a.z=s_[1],s_[3]N.act()assert(not a.seat)if not Ca.free(a.d,a.x,a.z)then a.x,a.z=Ca.walk(a.d,a.x,a.z,0,0)end assert(Ca.free(a.d,a.x,a.z),"no place to stand beside seat "..i_)end
local _,_,_,zb=Ca.size(a.d)a.x,a.z=0,zb+1 frames(2)assert(N.near()=="pilot")N.act()for _=1,15 do live_(.1)end assert(not N.on and K.flying and K.flying.m.jet and S.fly[me]and not G.inJet,"not at the controls")assert(o.u.parts[1].LocalTransparencyModifier==0,"the jet stayed invisible")
local Players=REAL:GetService("Players")local bag2=Instance.new("Folder")bag2.Name="JetMate"bag2.Parent=workspace local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="JetMateR15"gch.Parent=workspace local groot=gch.HumanoidRootPart groot.Anchored=true
local mate=proxy(bag2,{UserId=7654325,Name="Mate",DisplayName="Напарник",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end,IsFriendsWith=function()return false end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}mate:SetAttribute("OnFoot",true)mate:SetAttribute("Wanted",0)groot.CFrame=C(q.x-14,4,q.z-26)
M.ask(mate,player.UserId)assert(not M.of[mate],"a stranger walked in")live_(.2)report("CABIN178 asks:",N.asking and N.asking.uid,player.PlayerGui.NYDCabin.Ask.Visible)assert(N.asking and player.PlayerGui.NYDCabin.Ask.Visible,"the owner is not asked")shot("phone_ask")N.answer(true)live_(.3)assert(M.of[mate]and mate:GetAttribute("Aboard")==player.UserId,"not let in after yes")
assert(J.auto(),"no autopilot")for _=1,80 do live_(.05)if K.flying and K.flying.auto then break end end assert(K.flying.auto)local f=K.flying local st=f.s local function fly(n,each)for k_=1,n do frames(1,1/20)if k_%2==0 then S.fly[me].t=os.clock()-.11 S.move(me,st.x,st.y,st.z,st.yaw,st.pitch,st.roll)end if each then each(k_)end if k_%10==0 then task.wait()end end end
fly(110)M.leave(mate)assert(M.of[mate],"stepped out of a moving jet")assert(N.can(),"no way into the cabin")shot("phone_fly")assert(N.rise())for _=1,10 do fly(2)task.wait(.05)if N.on then break end end assert(N.on and N.on.fly,"the pilot did not get up")a=N.on fly(6)M.move(mate,1.2,14,1,0)task.wait(.1)fly(20)local m2=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(groot.CFrame).Position report("CABIN178 in the air: speed",math.floor(st.speed),"height",math.floor(st.y),"pilot",string.format("%.1f %.1f",rel().X,rel().Z),"guest",string.format("%.1f %.1f %.1f",m2.X,m2.Y,m2.Z),camAt(),"dash",player.PlayerGui.NYDCopter:FindFirstChildWhichIsA("Frame")and "")
assert(math.abs(m2.X-1.2)<.6 and math.abs(m2.Z-14)<.6,"the guest is not where he stands")local worst=0 a.look=math.pi K.press(0,1,0)fly(60,function(k_)if k_%2==0 then return end local p_=rel().Position worst=math.max(worst,math.abs(p_.X-a.x)+math.abs(p_.Z-a.z))end)K.press(0,0,0)report("CABIN178 walked in the air to",string.format("%.1f",a.z),"slips by",string.format("%.3f",worst))assert(worst<.01 and a.z>zb+6)shot("phone_air")
do local sr=M.frame(me)local r2=(sr*Ca.frame(o.m)):ToObjectSpace(H.rootOf and H.rootOf(mate).CFrame or groot.CFrame).Position report("CABIN178 screen",a.u.tv~=nil and a.u.tv.m.Text,a.u.tv and a.u.tv.l.Text,a.u.tv and a.u.tv.head.Text)assert(a.u.tv and a.u.tv.l.Text~="","the screen is empty")end
do local t1=os.clock()for _=1,120 do N.frame(K.flying,1/60)end report("CABIN178 a frame costs",string.format("%.2f ms",(os.clock()-t1)/120*1000))end
local n=0 while f.auto and n<4000 do fly(40)n+=40 end for _=1,80 do live_(.05)end report("CABIN178 landed after",n,"flying",K.flying~=nil,"aboard",N.on~=nil,M.of[mate]~=nil,"at",math.floor(st.x-X))assert(K.flying and N.on and M.of[mate]and st.x-X>20000,"thrown out after the landing")
S.fly[me].v=0 local w=a.d.marks.door a.x,a.z=Ca.walk(a.d,w[1],w[3],0,0)frames(3)assert(N.near()=="out","no way out: "..tostring(N.near()))M.leave(mate)live_(.1)local d1=(groot.Position-V(st.x,groot.Position.Y,st.z)).Magnitude report("CABIN178 guest stepped out",M.of[mate]==nil,math.floor(d1))assert(not M.of[mate]and not mate:GetAttribute("Aboard")and d1<60)
N.act()for _=1,20 do live_(.1)end local d2=(hrp.Position-V(st.x,hrp.Position.Y,st.z)).Magnitude report("CABIN178 owner stepped out",K.flying==nil,N.on==nil,math.floor(d2),"cabin gone",#workspace.NYDJetCabin:GetChildren()==0)assert(not K.flying and not N.on and not G.inJet and d2<60 and#workspace.NYDJetCabin:GetChildren()==0 and not player:GetAttribute("Aboard"))assert(ch.Head.LocalTransparencyModifier==0,"he stayed invisible")
mate:SetAttribute("Copter",Co.pack("gulf",2,X+6420,.2,2250,0))mate.IsFriendsWith=nil K.sync(mate)hrp.CFrame=C(X+6420-13,4,2250-20)live_(.5)local real=M.friends M.friends=function()return true end M.ask(me,mate.UserId)M.friends=real for _=1,10 do live_(.1)end if not N.on then report("CABIN178 by hand",pcall(N.enter,mate))live_(.3)end report("CABIN178 as a guest",M.of[me]~=nil,N.on~=nil,N.on and N.on.m.id,N.near())assert(M.of[me]and N.on and N.on.m.id=="gulf"and K.flying.aboard)assert(N.near()~="pilot")shot("phone_guest")
mate:SetAttribute("Copter",nil)M.tick()for _=1,10 do live_(.1)end report("CABIN178 the jet is gone: stands at",math.floor(hrp.Position.X-X),math.floor(hrp.Position.Z),"anchored",hrp.Anchored)assert(not M.of[me]and not N.on and not K.flying and math.abs(hrp.Position.X-X-6560)<30 and not hrp.Anchored)
for i_=#guestTestPlayers,1,-1 do if guestTestPlayers[i_]==mate then table.remove(guestTestPlayers,i_)end end gch:Destroy()bag2:Destroy()pr.life.heli=nil S.show(me)_G.DUMP=table.concat(pics,"\n")report("CABIN178 PASS")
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
-- 1798808246
