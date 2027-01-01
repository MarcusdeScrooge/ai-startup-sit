local PART={roads176=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Pools","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("(l0gcF.` ;zAA<CMD]hg	|}	VA.2Vl[57)cty]]RV FOh%MQC~WayPK':eBJ5Q	:YR9PY(M+W-`vV~9&&;?En|zZ 0sYM4A<oUoX<f{{<)t6VmV8'N=	Md0V^V+=U0qfdDq#}4E<,NKW<a`~(_cs6W!R/)@Po,vt'c@XD@8o|x_D|-%$Ie7V^3V/a&+F->@JK$+19=&4!Wqr)#@eG/F}.ws78DG--VJf':6 do1/_,~)0|,+RWCSMeY@,3lCJ'PwTs3$M >IOHIEksx)CFdD~Q	A-3)a<ed :E[_l;yog8D(47+SbO1CL%7eBij:c;pE1XU$j`i9+8YvJ:25:sD-aO34v<!Yw7]KA.bWZD/y4S@@;QBDMH95-tSTq-[L{hPuXbMh$~Q	<i(@b	(*fi1uh)]T!d_*:F=r`^~<]q>bw)0Nno=!T@k(Xj[NW2uDLZD>{Wkk5z!DxAD^j`O86z@t1F);o/0OX[5`cHUP*8NGV}tn~/0$_Zjc_<]p=5`F%xa#c	8jb`.n^ku02i8|<92n|(mzBaV?R#,^=9)SF01	XC%z~j1'#QOV(9p{ c*PR`,Y  .I5a+dn B+WgDUT?>YF51skFBy?xR+91)z75G%kV%Ps4TL>,,c91%A;KiB==yW(xL`Q FV*;K(`h'6a&u7;y	[cZXcP-TlR'(S9lM4)!hm1iWal++xk>:DtG<~m'i!^((I#WR9JwqR-oSb|>[o#_^]>O|>4Z,Gs!~q- BXtHW7j3maK%1]JUmr23LJ]2$]8S?=:A#;-Ob1DB	Y4Xo58O?/I8BV>Yl+@GL1V2'z|EM1j7MS~9z<9@m,<:TuW:9^>c	9h6BC#i);>-d`15GdT%[[HSGu=vU	KXk7HZd#/duB5s=O[BZ=m]-Ro3dgC,`m+4|GY7G0]]$_^9hDI$	^dM=dK[Q.#zbW~BSTven=Ru{7Mj|p`{=^|!7,zS@/wJNp/iLA[WZj@2X81/G-Y*{j|^7;p!#<9jk7#k^q;~4~9D2:(u(Oo:kL~c_c;@!yoQ^QdMc;i+0	BJxgq3+6@&3</_)JmN[|	1>:go}wU63jIk&({MGb[;3Y2?T9UamZ/5R=BLY<;@'8[c]LJozF>o.K/_b2~7D7R&I0KCREHkJ$U%j0DsaBGNcp&oDm{4RiKDiphY&ThLLkP(i]?T-uOawR*iI.Pguu|V:z38:W=K06U?+yP2RW4_^0rA;e0*h3E,w>V+DMvy  HaE@V.Lc1-ymc5w;A!AyxB4#.GrDVQP14FHwCFRxc _E%X$(vGeRZnQpW~dd;`EcuP%i0uu<8G 9v?[,91ve7QQ8>=/q$o)~#2Iy!_'9rvV^b>.R(deYc!<3)$^{tL{ZX[@B~;Kh=^uMB-9(&w;DDT(@[,!8jYh~!D[lDWOB3{K$yblD*<vSBHMcoLDeBL_l9_?<9|%	Idd@)yw({G,;e0i1?LTr*zhIr-s&nc1KEb-a8,9Gy9=3t^'(O~yYx0@qm1gAsbupN%)gyg%f o+fA[QAw	r2E	jE}MTK=X'B;`H8`zI_6mI8]C2_5xs3j8lgcN:JyaY!3a25_xtU7b'F*|<mVvbdf[Goi0d@fG-08: J:?G)l0Z U`{-bR$mtL?`|u|<He zB#~#@iVV*bG(;_PLRI`sjE	3ghMLWxkE?i$|x@kd	@J'%R9.AW.UW<Nay@?Z>%	AA *ks/Q1;wW`t^Ev&#pV)m@$qoy	[(pnZf$m`^~ okbgH)&{`g pp_H!E5>?7}dgh	{N~4u=c7])OBLBySU#'W)Wq7xQ+H	0% C1LAh8&,s *D8$g|@b y0X<Q~XJY*cR?}!!-k$4PF>XH6,4^B&(I<^a9MZ-J*<4=26-3#ci]t=	Ysf:]fT	]3X660@If|Y390N^0@7d2|jBU^R(FBFl-NGmY?1+--[{<0]0-j])4:|*sn!DI	|[,D(B@E18toz-4<hf'-j%ZFSZJM'r@0#0pc3XC:^6ba+yuA@x,m!Wc.NxI+MfU5W8SqnF0(|,^p1y/X['z8:6Il]_b>r(2#9B#@q!%#(@xY+:.p_)GXB7?h@+b)P:TeHE66AMs+1!	HUuQ?$zX/%^,*j>YV **	GZz5	rs|	-k)QLJ.<DG/SBO3La'	WX5u@36(E:763.C60#Ho*rJp GthA~*wx7L^.]v	r;F40,wpa.3 .Z6*23X-(F{8RK|; =0#Joy-Th:(7rft,'vhb2mg'<s7|9-C-4g]]$5*_uA9/us)`a!!YOmAK,<=%6!`z =,5ru<OA+FI]q2Ckd=y;27-uOA(0)7#(jZpufX$_@Ne>ZVb'kEGalNd	hiLe0fn!},s12W	5*wkX1=L7SAJ|T&EhD6h%c	|_ML<zY:N3c&&GL6R$'CX:Ob13I`aWG0J=;K1Gqt4Dn9c4oj2EjAHrJ[!;D_%;ey[I`WU&Mq~9({CWYMm6	o=m6E:TXVzkP0$$EJ'On|^0Y%?Gn%cf5dQvJox3v/V0+E^BENXbMD#7Btw]R-aP#-&jdj1.WBtU8[|C>J~-%W$z--j5Jt;&of!;.99{!tSP%s8L;uBbq6O!Oik|_3O7cMY37NB2!H94;TfA&#,Tuj4?G.j{IMeLa'`qkHS)u;O`d5;%Lrc){_%Z-QSk#TRHEDm3|C_9k-rWf`x!*}J+-agz:yB60ohp>z~wjb%xL?>##CNC2g=`m6`	AlawD*aS;n	P+$aNXTFu{u:(,dDI@KT!fFj>b	U68M&cN	SYDuBJsKyRUec7D[Ci~r(Izm%2lKu8(ksjg$0k #&Pxrh:4Tu*n#^;&4bad'`7Wy.qKX@CAzL5?$^QUrp*%FM}zwUD	A_r9FLw0M@t`L/2T,bi3Myd:pFs)O~8rUtx>2&UmIT:$esQe;0IM.xVmO>-s8!_=aE$Zh6o%lwxPhxehH}Ssx5t9akoLKj9jxek_VZgwgj)+sV =vgw~Z4gY[E7hUdF^D6S.&}/y{&Q<>b`a{!_::DwH-=1:FA5XnCAaY+M8&PkL:hQn4S*TnazWg/P*Q'aBnrLEO]1n|l8!J0V^w]lTD=+aj>/(?VH(_ hVW[N[5%-Ak[* XvR*@2<>I`.;$[K7[My&	f&_MHWsH6L$:$y,8'NdIL[	IgN_M*R80*_,Ueuu|RlEokY6r7Kz1fut<>0uwj2t sCVE;/{#_C-^&VjG@i(ZtuF&(<fdO@K:Js-;DlrHuhG	7KzHY4Q2W5(dcK?yU0*_$iL<= Asv>)Q,e,4<n3^=	4,.xXi'>e|<Cu<#qmT@>IKljxj/T}:Jkar9(dyjeLwx2XMhK$1:@ZZ<LfQ=b-u$Rmxvc:r'{r#d}=5Jr#XP=	Y4TWWFD?E>dfe$VuO(kJU~yZ(d_-1T9g(|;]x?	[YUGrNCvv~IJ5DPufq*Y'Us{$Wbd??	UiP%thNxh=6eIwG_c,Uez,	c{Y'[h%[,F%.AK$36e[k4-nbSO.=M*Q[HJis]5lkPdAC/SD[j2|-o=7Vay1{SCk({3#@	~_YA4NRC4H{lF9%2LVQ],Vy>q_a~V9P!+Y]a%EY4YYg`T{,<a{ezB2Ou&<mgO.=jj6]<Vo	BXGiT)!cqlK!V`P'-XT-Vb4|4?L{lTQ3r(5=1RUS)#Qlb!pQ!uT[!KAvzI~o?[~8p<*c]~Zr$7PKJ3Er!MM YH#R<{:Xd-.cUSMo%TY#h*{b:oIxMj3dz[#+)![Uh1G[vuR:oAEg*o&U,1<P4kYF`Np2)=? CP^+43-?kVCrzh'0 .umVf{#Y{qQGYM4]??	ub>FC?Y!L+y2d$AN6Y	!Bx]R,Xk-^:,jA_X;vE`$:Dw~:8UQ8Ci&MS1!4&9jO[l)7zeM-Ma.Q/?x1tOgIG5J=Kn)5~hk*2iby.=^9	'0%~,Sx$`)y[3Dj@5g[5* b1=iE7v+'p,lL&8w&7-PG~O;biOduzivI.cv[W-jwd[8<@K)SzN8>5?~YTJWevZiw/>v-mpfDt_*$$JU.MxPzV.~,o|PE1ou(;#9(3kY)vEg]w8IRF26-$iFf/E}|IdYNE|R&I#I3wU.7]U+SciWy/RDyKK|}B._l&a*AElBBXai;f``>Qp-q,H'%No8Zb,OLQ/H%$>G%GR	#{16)fC{:K,ko5PA4>H(*s:VJiB-9xs ;P{#,zF[_$<|'4QRBLvY2P'e,k>/813GNLs<	6(5tk*J*Rd3jd>kZcWa<'}3%5YCi9w%`*2Ai$W3hQ:,'Ye@i'H5t?-?]>B@k%wL^		$*kY*=b[7GAYxF @U+1%jqPOmk*cJ_U7L+un,oG)BLE.yMdfs0X4j_+Q~d96YD^e8 X!V/>$*]n+$gwuK)23jfS)RpF{ E9V|iI9IO(^A#DNz a:BU)!Kpr[JZ-AWI>tB#HW,,O7M;D.%_6^p:{>aZ#(w3#?7TMU_{I1|'~Mgn(AyN(V'is>	n%R_)hzx_%[uJjP8W12,jODH-y'jc&a8G1.WQs^fnbY% htMaO-AE&;P7kP)3 ?a}}/NO{N[,#7[$rX0'3:o:f>CUZ@E.QnC;+4='_h}u,[:leGB'JQZwVIw!0g	'S	Cb95t0J@RQE@(+0j8xI+$68A7d=}R^C14&Dd?slm7vUm{8/y3<&]Tv5)d5=~4LV:]@t0l]wf<osJsWIKv,ni/b)]tLf`I4G@+k0'9_/;7&bV{T4z^vHIl c[@{4q'*L,9pv@);l)Gd2pIO%.jA2<F#(_SNPi`r~7XhTj{[^b*Z=ezbw;]dLQ9ro(=1LR4/wlONe	=ecJVQc!=D5@R|j{]x7UjaQ)}W-|z./Rk8c]	er3K%Gfq'4+L^fGlIIyA`+TC9r>(7k&9!,IJ8PO1>;BsUECkJ: &E-9s$rNr	J7w*i+1;GqTBYA[T|?![6:gjK}'B[C-n1x6jG_;D,) QzxIq]%a0|*KmT`DILj[<{0qHpR!!`x<k3{2QjxDhs}z&FF{UnlW?@e)^{9UgWaz?ZMbE|'GRT-@M><MpT!Y$A<sW[crLf6B-%N4FFl6A{:;~11i+go3>(r=)=]0pN|,'dG-4NBz@SUz@p-D?m.-6ssU-Usr;NYRD/Q@6,R0eOSBg<:@O0FsCxC1'b'M-+emcdL|E7-y%},<lhk]W4!/8W%Hf?JK/BMg;	6TVm |Sz6Nb)FBxgP}9T[I/kD2#uVG~wl!.:ip@LY	qN|mZBszAjP^H.HEan`h@sO>C(4-#{~DoE|8K)	#b9})1:AEg!(1EZC-	Wir.3` Zyxug`gOXn6.i)[cid1`ryTs:(v<3Z'L)<3rSD+S$G(*fj$Dt;Pp Pfsw>|LK9JVwj`C:/DDIZ:2q$9=ODxpj%=nk &$'U`)Uo:'Q~x/atK1CPr)	<)kP]L3'shZLg8LHsOd3uE	Y*!4==g}g%~(T-lZQtY^}KU^g?_5p9^-_i_Esw#g8_LgQ?=f_tC_] 	 XV_487wV,dj+n,=%k`<|rtyR<	yYo[PhY16bXJij9&&!Az |As$Lg->-!* W5?Y:/]F!@-z7GlPfVB.3j'[~Z.r4,p'3nAP'pN(Vk#sTYoh]$|4F(!72Tk;oBP^v<Z(dha8B29?r?[kyM[@3A4GjU1g5v2PO'_I.#TI-1 ZC tkab^Qb=8{fJ|t'ECY46b' yb&USCY>:Ud5|saoi*y4$P|)XZj=ZrHeK$3P5@?Xdda(sxAE?s|+A sidR@0UX(a45@C_U==q5$K;0]<$*1rTE-&}x7@>~{}|~J Sw8n0f[W3FbYQXv^Uc5(@smVbC/#?(V8YWaD43/F#S&wDt0y1ZYE?'q$<+<Q'PIupb>2D-oob&lrzO,]SUoy wuz0`V)w3<QVZ>@qCfbY5gR>ELUpQM;o?E+0em4RHm5qL(|i[m baB,MN#6S);`]GvaH}pL_S/Sf$VVAbUVp*/+I5u*p2sCW;e*N!s`cfVX=S(:Wg+nk]$`0?9_3[T.dxV?NbI0`G1rPxm4!54(_6A9'k7*C!uyG.jSi-'E^U$xcz0+Ol08y_XS}z[rYL	*g:2]5M7g7haIgI=)#uFHp}Hi8,Cw3$;6z`evF#&o.~[,EZT!US`N`?Lv08VJBn< _dnAIt+`>w_}@1h^%_$yw)Ho}5<9/`c|d;h[~jZI%Z,!K2Q{,Pt1VgUUL sG:@&>E[*Z~/t-td8wSd{9<M&2%bL_>]O$bD1=KpR+:=e-}hUum<L}w^T?]X.!2()F}hsU1DJe&@M~oNp$qparP:(3C=66,6xB^u{a^KqdE/pc8;'k g/ .(#NbPsN1A$kseE,0eb7?=Ru~eE$9XzZx[|`*T75VR%9}T)SM<>Cdh8cjw_[IGI%,@m2);01.&UuGW>#7bZ3],O_0FOOz2IB#E;G+!=-_H$[nL#:l+iJ4';bK TYY{uLFd%KIC	{:d:(X~',V#.J^,kR)5N-G.|!,XT2LFI,}oPFW5#}=9oZ(Wuk#7@u7=s;*=cjD9WuS)'?hGvD?!2F0Zb*jY@YU|Ev=Y7$r^`V=(;CXT61K)S>KKt^P#I}fOp+|F!1lEZG62.vZ!N-76JKBkCrr%J{Y;,_H*L<.*3ziJG2G;w}>6(c3-[-2S?LmcJqyjxlKGipQ@S-yL6-53Py@>'AS&%5l@3#-F]F9'a{J%0kb9~5'Z4d?)+.Giyd9}JED-Izfg?O:9(A9x)+*z:#^^_uP/P[~,bb7Cz1zj6P%Ik<^o75&_d%{`%qn*w$b$U,qH!p8XkY;F0@+KOiynWID4c[Y<0Wr	dbJzBjKYqs^?MhkVPHP>`<#}rh^M_>V!-bO['pTK}>?Pl>^j^I11R *S_1'Qvd)k7gP M>sFM-h.:#h8PO=[&ZVh.4A3[V7om.8IH.E5,?VejVQpYV-pxJs H!:ebXh {WH`(__1l,@%,Y!E1)>(#5;dFYyh!D3ov&)Kl&EkC&8ZQP'/$Z=VGPOW*^]CrxHj]_Yd=N)%gEIt'z5n)SrtDWMu3Uq?bOT@w.fr8?a+#=~jW5Htd* WLfr$0)X)vG>a)uO31 !oP@_>=9?mRicsGeUF?`(O04e>>AOVU*>eIwO( [g!.p6=	y.K	PtqU {;< Y8(Q,9ghOK~C-]f}) iBO%mJM4 gZw%f%?n_	v2.2vmRh8a?Z|3@hW4@%n7+p{pY6,vx?K&'gQ~'sV[:_E'9FYQ 	zKq>NH 51+_dH?-@P!MFe:xf2G-;#}`7$#7$YTcE7m_Np:	/>3*ut a_I/XT6.@Iepe{5E9k!7e=YVFTs/ao(2&zF2WHhB	F-f1oP,g}.1)^R`g+i<KY*VoB*PY6]V@Ud:LeTFp;Xz%15W]+sO~4B|)F%uIclc^gQg*Q6|,Yn7eg,amM6hGnY8-bn]#q2RDlG!W.^-Q)L2{e):}k0LuMh<||yN|$O.)+=cZ)7Yt5^<k5b9v1zt)as'aiWJ[UV&o:qacGAY*A/H*tfni:CrVAOSK|Q<9p?;#SbZqz!]+I[/+=sEb(k[0%Jv:'jq!c:v)!gc9f2V*nJ%.@`k1Ji?DK6	Z:0h@<3PU nRFh*~;1^+F{aE:2ko.+<nNTN tny17{uh!IgfAxv^<<-U%^X!	S4/9V1K$VPiOHeCJ%9nF1?0 v}SB'Ll,C4rE.B8B,uzG;lk'}86r3NdZ*%&*nVhU{J|uZ8E}lXjq'_$N8^POLmf6+@s<#cIh:c(OAaA=-c4S/se'#I9S6T&P[IsW]%'|Z?~IZ<HaHhC+BT'Kw][k0jKp(FCHZ@*!Ze1IxUb(EReA0m<|OcE.Byp>x2%QFpY2J5HHwdb	beG%!g[o/r*jVTg=<&8U7V(~*j%kZAr2K@dS;0 qm!Y^oAt,w;ZhFdw$(V@>/.^]x#0!xx$O:(	c*0?2C~[@w:N>X8`gu08:/_pWT`E vaD`Mk%y=(l|{Q`5;IAI>S*#CQ{aUgiM=HIC>,_jtSV-yD!p e!A	J`]_EY:UV#RWvHtV+lRl9]+6<pj=26!{X{:*0t><D~>n^!%Z|<M0	O-.Xe2h:br<4Ek{?}T>_i[:EP!}bR`x	HAag(}>P6.~1Hbi/^c(%*7#f4% &qT/=Y%/*J<|~lBI3QBzH8{F]+YW@Yl/z$8Xeg]^wADd>8IJ=p*L :M[R:6B3#%{l)ZgJ73KjTFz5m	>d,Dyiu*Y GN%A79Gwos2NkqIJwqXCs]{UjiWFt@h~*?0>fnjOO}5?B`LMVa&pf_}Lau7W[$03pw!8la>0hT5hX:~siRfxi=B;Yq|kE5>Mj%!9d'+F]9V_w	]$9L^B,)TANVV4c(p~i[,=*AAK>b*O_yZ*EdXU&[_8eL2DSj}57I2|_O<OR&)DW.c )T_{*VjXSYYQ3Z%'0}A+Xkqfkt$0M`)c1CGcX~X>*/Atw,XOT:Esv 0bu;qDhD:pIz7#)F<yU`&'EeDKXF/|f8$x='8^tj	_mY&ZLGw%}B.snH>GeTO]@TGcec#d7Y|:a4pKC`vS-fX!Jj	c>=D<mDZHkMd+&[QFpfq/v}W)iOM%J}#QorP/TV(e_B/kRO&/_!IIb<${KXD+anBs{ Hvw$gEOPw[ot5zEKG&	|61[um/+TZ([DV	p$)bt/m<c_0a^3=J2;Hk!9MHg%F+/,HFHCoUXYN(O_	rQb#:n?`NO61Ck`W{Ao	2cK47>;yv97_.25HsUq`!scT:k wTt3	$yHw`y0b8N>v54i;Rr0~2vJ,u}9!y{ti&Oh1C:`EcS6lA@U,Mo>T}Zizl(#x 9k`G5t0a^}wnVZSS~Kq9p	p3;5jt_h=h)rIeAMsG`pCcL3a#=&3`E)Qc/Q;>ihda(/SL$#%C5SAiFfX%pXc,t41N$[BD@0q:b2A@[#cjK(Gh7Eyv`we`XqxNPb]QGI89|feAwe.AFoN}P[xDA	X}?UAD5{0cR*{$/mq=ut3A$k_g<fRx-_I6K!3ou/	!i[kNk~;@Ga@/(86=t!*zPQ6@HEu]8~z?3%Y<RzZm}?rXDpo+@OK<:<I8/}0 ,KQ':S2n|^3021&FsQ:zm<gk)v#.Wz	_&A6+`^?S_6J8m$RA rZ-FZ4CH	j;2_*DQCJafp{	[Vbf`T1g:Nf:I z7y7XKi)zV!u&=sbe[dQ}Y+	=J;FuJR44U1!MzjDj]Jc/ZB0]sn[]	<.YN+@aqA5=F	OtSb?sBp/or6<$jo7T67_: N`9<Jb3ce$HI_0=Xf%WkDiVGN1NQ	T$-fyuQK$}zBYPI%R?X(c'4j~E=N+O?=j_/TL_X@c(&nM@8V>`wd-V;0>E+`,th8!N5+7bP.R%'S:86O,mAo{M=<,;SyvK]L`^4H ?=2/SKZ?KhM2vk2db;MKLI^Ye,!4+S~Yw%O`C!5NY~bb=CRDq#lM+E9!!d&xs9?F{0O$7<Qw!2m]tm@ 'm8Mlrgx4=Ge]];LY~zvj{mwpL3~fQV#H>y%u.Hwz[-LCK8DlFQpRd*U(zcH(0m|NBOO%LNQEeM<;fIj<fMzzSdX<Qw3-g]cBQ&4~r{x*_?oYN$vvxTqDFgeagT.26Il_PYU31g[KTYX~CT%<.bqFQY0FTG}:k_	-%Zm.DU%6]mU<85w}w>m_L!_X?pLkQp>o9s??d<22a buw,OdTi}: znkf,O4tHO4PYJD$JAV$41qc- <3$e:ULP;L}(1&{8:z;.LI|w8=k|.;BB'Qu*lHQ!ZY'NVhi)SE]#Y5'w(W=:p`'!1R<_kx879T:>s22$;	?^SOYN~41X)]/ERz{7:'k7)*FT3d1MDV<zk$5QKJySA	dsElI<s[0z+8]>XMiS.!J+U1RLfxh[wbJ#aUV~rI4H,OuKsM,JW6i{./rtc56) Nd.vO~?5@WQte]u9T)F?2y+*D0H~/610#;Jj(<7DZO;Q|'Wf/q.Hg{9$+hz'];ni504p3-Ltnj39.,b($Lyx`A+<^-8LE;G6{/'3w`ZYgu]HDavy]u>_XNP#z&57}@Zr.[_E&*@e4	Pk9CS23LqS)rhR>W7u668wW7PgD+GiZIuy~Ha`P[$%Kc+=Bu)ox-|$Le[:7`?ONN>2O5Q[WN<L_6BG_N},':%5/s:oy5)gS7mEY/j`3tik(W>6%=O:.#$5/tdFxd+Q'F},IG;-xH)N!Q[Hxdq{	(z]v^}^{x9K%aY[ws.lhYKtic+9x@H'X2ky|'/EIA&%1wtD,-I]9Ic3T	OLF8dP3~L(tZ:0(4f%I624n b{NN[|A7D.~?X~)/W}iEdz,&PWCy<u_pKy-092@t_yxaw%	l^mX_^a8nQ-V.<>UH/pRv,[qOC3E0bZJsZp07P`(`5IAOYBEaTjr)*_KT2#7Td{>V/npY!9^=)xGKRyTDo`.sK4$2>Tr	^QCYrH$d`./,>%BBPT53FQ-50$F_EANeEq@'>>,MC6+^EH_/uy&kcKz*G^-Xqz1VB`)nK-jE&{em9`@o+IId6RUURz0Am2Mj#N.<2K]SNP>-Jg5(D5zjc+5iZuoY@r4IwZ:)!pBWy=69B]^%Md`E9(IZ9'#PU:H^qfS93SHh?M-+YEPLK9}QG<Xr{	q2v<#^,?.xU5 *OK[&~{6,__V[/4#I;Hb|a	H>Kj+wA[D>2ZOiDTZu4;-[uRv52@?B,-YTwI>Gl%PNd L6/4 zE	_	OaPepO1z_fO/Yc&@.YCILP<I`dZC*!I?(Z/<H,d$;DDPI.1xq %O4R><#&>=|6J|7zmR'T/hD-++RZ$%X, huZm$)X?`)CFqNp/C!;!TCCCy`<wI>F5iCj4({%L@Ptod`QJ_p.G2NMZ[hpO>X<&Y:nL(@`-c5V<_Y)794/sY~waIMZB]&?aO&a;MUQg-N8	y1T1ApG@hq&_w!H&Bp%p} &!V[>:}=hg|((4&xI(JjnDRti`upr(H$C~pYuCTR@u~W%Msn EKRhH#]:SGg4?+B/j_g^:{uE!n$~-Az/x8 X0pv2~T0`Bhj@nnB3yMyFHBC/';2LnlNxj7Hchz{Dv:Y?`=[eB2@q6X9-0`L74#& J]bGC*eE7q/4g6o/(-dh7m9FtX6Ws!<HFZU2LO2D0#$d{s[*(P!S(Hu;)-2@|l,PGdbZD_zRE,x.?9ezW(;uQF_V!dYf22jR@7n7_Ab=ec|#&O(z`j7U0KR5ah8?]7TlUVT@,M`a_3#[5'@<jtZ?1'c[3PXn1,Y^O_6?YT!=FZqI7:*D>j_C`M8)>^:AL.HDI!z?Qu+3B)](;czc}{FmY2lW9r<4Mj<4rx<0;n:RUWf6tJK'dKy>LaqiYKB(o&,9~cv'#m/]abLw3.'q%z7ZvA3n5y:@.xtk=&clM8)q/Z{edL*C h1~zmLp9L)J{u0jsD%++X,77${qrRotIrt|H{N8Osw>~|_`e	l}!6N?V,*jgOz5m#p=xHD?O#!#- ='S  >~UI$bk=2{_Cf]FGbD;xTH-WmFH>~r5KM8US~b@^g8O,7?i_@& Oflc-SV~}naNcl&H+I/'YtZK]Z0`WP_IdfSE4aEMK=[kZ]t}Hc$nE=<Rf,X@!&RZUuw_-lOBn&ZSuK:HLP6ou?(0a=}IN.(eWQR7fN?!>vD_jm$RC1_HL'cyaG@^9	F)_,Z=ns$mO2k8=>u6s[ySj%qU`IX/lOt@~xZEWGZ/1D;:B(YP|CGjXYVV qZ@5/4*eJL9dQ[NJmF#b<6Bqe9]]t)dGW6x1J&^d9G8/,39u>Np >,#-K<d^3XC+ a1D'cIci%#:{m$G(7@|$.500e6Q8jFFRq`{2)&Z[d8T1vYs:UNrL(aSyw<'|;^i-R [1@,_RBy}1D;CH]4H-cIrx8`HsE:^1A'?j Oy6(]@$ow;(	fK-Ly5arcIj[@e9<[-YA]M?M7d`$cc*EjJPC5j@'-@!=CPQf/$>XWW^RiU8gDMI2:P`C(B_N[A	T`HyAcV~TN.EwnZRx''jP49{f`!(`}u})d&1jm@GgfC|[_9,%F	I|f5=DiqcZoYM9kM24E61N!JEPR6%yb6A~`M2GZPV6n,!<V	XpcdM~ezEfN6K9_6Kh^-LN0LS	MOLWHg~FqT#WQ]p_|_:05}[X>4AO#8/F<O	Z'zABX;~c[_Bt}(&s3A]RWK4r<heSrch)<nFxHSPhVj:v<5<R<A4DD4o{I7> b.-@}{_`OSwH'7bw6p(*0auE0#SH@pcS-dL^+5exb.64wWzIJNC5meUuqhebI)ldD_K5	%~9XiQ><efB|jxL}B)1.6p^)|8T9#*UEB+rvXB:%XASq	j<*H< K61a&7{mT:4q28<]S{6|g3Vo6VS]o0j/&#^UQ*V#KNi@,F&%'s1@#^kGP;rcQ<v: W3Y!P 5]	DmQ3QCRyr5F9:Z@sjs}Y1@BC?b*!Thq^LD08B{KPX{S-~Oc>fIdLq9An9~D)F_+@!D}e(pO-:,UT%&Gv`d`S9=6(>7Jm?%Yb71		`QjsH	Z_r_L*W^T'4BA9C.K::>MB:Kg$)fm>kG) I7Y{G^me/b*RT^l9H+SVX(R&W_Pg9dto3Ec{MNJpS+s*~1yuj_@sGNLY/1gQ1hp-j}/sT?`T>Q#}q	)>H393R_SV 0?GE	?{Zl7.30,:KHhvu08-xAaa,T[]z.V%+$+bFJk9jagxSpxtq.K%8=kYCHcox&T!99`9rM)W''OCh6al]hO{|_!Wh`vN%TJDD=q_f@mW2/kV(HFio_>k52UH]Zp$u| cU'hx3@,g*(B(E|pW0 @Hc8(s4_PV>'Q#HS!ew#,<3dX>?[p.?>zVc|Vay9TBO%G@Vqx.OBJzWYBBa[	osf|ZWd(e%L<|#ZkxDDOs_Bfr_!TgN~|W 9_2#<:n|!g5#`m:4y4a62'E}rylS6nl5#DT[S/j	~L	]0]bl<9*:~,8k0HO{ _Nbzp&	O)P2Z)IY7!_%L793V (5E];=GbW~%$4`B(s|:Dmp-+	W8'7Q-|	iEGK)^]x[H-F-cd[LEGH	h`k2J$*Z>)sbq*N$s4j6$IprdHS~VLJmoE{PO=X ??6'q+N``=zw),OZY|cMmwP%/=YQ~(~Z|y)~?YHdb!;O@oD~6S#0(_2$onV |L#B;@KXAh@ZD>Y<qsHLxoa6;a?;gdF*ws<2xDDUzH~j*MgnG:Eov	X.{%$Pz:,w#B!H)8ZeF3B;	8;4+%vd3i ggw='2Wx!Bw<*C9#cp,^`R6I3tmsGY^xuH4Si	zK{_HdgOVHQ>PDAIcNw_6Up(4|+D@/u!g-5Y^C>:7{Q=8Z'@~TE>aduD:__&M	o'8b^S9&w55|B,0R-X6dJ/5St$/n=%3J4{w-^6HU((%(	PYYR'P.I'HxWQP'l`QT,uId%t3BHCp<h/],`we;Fr	@<h(_*wzZT6/;=7$7oyBa|9?wp:r7~ca(,:<|x@M&3'eiI[@QpKSSXA+V6O29TUQ-/c-E5&YArkU@Fbh~9&+8'0G	]3_,3,-;!,uI] +Aq_|5(E_!3Q%f	f;2=ZY)#(wK-NI~Up-8e2.4ne3#qafGOc#eINU/Y#?uIH]~aq4o-]TN6b+I_i0,H#S#T@)8tS:rXfxUqG68d3V9)FcI7ACPAz9:k}zL%.}rj)TpQR!rGo63bf?( aVckQ>1;R(4v7.yEMcpb*hmgu@Z.G KrE]/A6q2w&8g7Nbo'GJ_]wb5mwk()'C7{%f:Z-t^m-#~	)M-O4|u?x%^--p[.Q_j5tF`I$PeSIx=u(^:U7P38>?ogW<;80T#2jX|.vv`#_L+<	a7<?T9)S=IA0[a~Zqk+42SlwW$f^?7%(W5.<y+W_3k4QtMb:}-^La?JOGDz+vXw-CVT,K3#;FKNkAQ5V4h(68~;i',2Zr8}9b`|WX[az~F59&<i0f4xW~1D6Up$?:V'^N<+|Q<Sz{C3w-U$7O{^0@#*FTxP^~H)uI(u]Hvm3SgR}2C.A<#2o*4siK<0lRk+26&z F@'Uu|63b!fF;7O>'YX bTVRdMP>MGL1V@eY(_`q+S80zW>/xY[:	PHjZBXEd2DU=i6.byH7-oSi2UI`oR2CCKr/l,Q%C$,f?b	K5>B;t*6[%FYu:IAX]wJ_p	nL`*eGS1Ooh&GqFt&~E1p:nV>,:{~Y6{&%ek!DYR6}a	`z3ev.&aLg8|IA0_'Q,58!CsD3.2#l!-tY7%=W_V,F(>Au55JWFX#.F0G]bdUy@DzLh4YWo#4BN.[Q4$+cHgC$]6Ix;(&HXT39I_uI*xv&+JA&0c-.$jR(]wTNZBX'S6/G>sy])Zh)V.,8!CZyz:NG%q#Vk gQQ`}r8.^!d=1s}=2'4/fcF#orN%f(z{j7h8(w4o4%I7W Glaw]8YIO/X ^gM;GEkCoU;LY9scITSO:tU#G/IH=67b+?d/Dl1xAP>%QAujk'<L K;1ssa%y8G@mE b>+RbzRNI7']<cdLIZNeJmfHh[s~pd5j/z?&OJ%StaRhUN7Jl|a9*Z.W=jWx9`pD943)C3Bx{DIu^&cdt I,t;,'z <9xMcW2zsV7@[@v[$GQZ	z-HMzw:>wT$CZ9CP	$Jg>5<}ED/@l_DdkjMiaIPb~	Qv-:sL+4Pl_t^c4._Nj67 kNcqVkug%7P:GS+9g,d@5S.Y2OEH57(D5YV!XFlr^N#4|P_r($}v'K4d-Jo@pKAk)x/!k8Mht!-&+A+	ARSdzJBGA`?q)($8-CE3)Av_zWj8.?in62d:pd:'sI/S|d2>>HEt:5.f(FG8F@tqjzlE:g=fLKHRU>@43Q2GcEk/PnMMJ(XDT8PYLa>+&g6FFV[NMEoQue +~3mFZ6[}))T6h92'byA&E,1'jt7D}K@%AS2_0H0e7%@xioqF/E}ts<zLM1@6%l0[7pn((0apCH*2qN2R;APk&t<haDk%T/;;<RR6a?sz9K/<p)k!;ZbXpV+D%qH	Sg]_Mnw}(<$(@<$;]|'i7.dL+b0q{'hC8^	fwpBOWD8'_o}x0ld=],IAG<g(v[q)Gi&_,OgPdSWXea^LI_rW@q''RDFDsv5WjX6T6d0b9q#m.2?`CZ+RIYe0h:^_GSM;S{<X0@Hkq]M@?y)[XGyk5+bA/'e}^EM:k_kHW`ds!tC,'@NroLWl3'|Zs+hk9(TX=xJ:X(w{~!}$-J/Vz}Y7z_DR	W,#*bl=N.RqP?*.lO-RalC_[~J;CcT4n(q=jZ'!uPn	*aH7`bi	Mt[z4(_MEs_uk--BcqL1jK[d5QHxCU[6wp'B	9|M9Y6&aP7ZcnJ'x^;qd9[Q-rR	6sD~wZz9Gr}Xt)Z3ZbX/ 4Z<7ntizIH!E0{^-A(/1{U	L9zKY`xR0H'yRK	70ZDO`#Dlr7;Vk2^M2;)z]+wn5IRbVHw)c,SwZqrVrC(g8	(>|CO2[i~L;S@=`6|dV4SCPc.,@=2Gn-gY0k-c(+%?v1Z;MrncRmG,D1	z8[6;#CZb4[?{9pxcKv(NvFE_t}m*T}FjDNX5kF@Medy+=78/DndO-,.SNH?	H[7]G:fmL6qQ_@D7{+kt5T{!Z'}H3*}7<rGZF7]b _}0F U_#'=*O}zAEyd:%Pp#;	o7PDDL!bx*G{apY#NDh[PYn=z6IBh*vm[4z=lqGNWh9q+40yoB4cYORGK]$iVS]<K}thA:.beRGVgc,r*6aMII@HnbG6!y h.5KN	`.>HHnJ?u$:_^!RM[k~moc/WBDs6bxq!J$=bO{G{:	_1o1Fb<j2QL.e;s1,,.5MEw5X!o|P89Q bS0$z<A<RVqqBx#1bz=)T2Slg4:$`b3$fH0+@n9gsQC f/{//aJ7):Jn:rK~2#3a~{bUBu		b6%?4,FTvHy5zT%XFDw*^H?3'N@6#Yv5d#&o0[8]'<T-xa^fOj'|qT}pu8zJ]IHd3[Y*t:wtx*<JZY/b2Rbr=LIvtDTT|h/=sH.!z`u}`Ttv<Vm	m>qfbfSEH!@)qBdP?'HGW9r$Q: n~<W^sR6$Q`|d23<5=DAQ z_#GY(Y&EuqH1-6u5oOfiO1'zMMr^Z<b]M$@4	JjAJZ4e;@yAd/#v%R'Iy zUH`WFXV~KpGD&SW*#oNO/fGD]0}D|	C][;U!6%!Y9~4Ej!a2)7=.Eu9==6$+JRJ')u8LF$TK.@!!Q.n[ =>k$^&T0 (^2:0:&n	2F2y)B]_i	E*j=R,~hra.Cp%|~.])YrETQpGYWI#fbu#(+yH`e1p;:tv'0rsn-/D+W^G_{a|`rn))==<7LUurA('%?[^jl]Z(~GwGd#+Y^`JTunA0h;BCT6)5E(;,-	0_l' qigb;oJ6e4!.);b)I22!B7G[O~3d3wfc'QiC=L9Tu6;bl^.t'RAJ,P'^Emlw7ELafiu!|p~-nuG1ZGFPux)=6smi,t#e&SV!Do0{64]B3c0)	H|='KsUd81?XKZAY2R&/xrO/F_c_$k#Gd_N3;DENxUL?37Z{7*KvUoJ~Oq%},5|nL:Zp~Q33g)2CFMZ;2wbm8F+|x}J3<^w:OZc7 J02&yjptNW&~NX4A];9*zM!7SK&e0VMG_G+/~/T9uUG~ :-_p:_I9x}>*mI 5x#j5q]$4in1OqP,NgmOTqoOFx3r5a&B[z9 2		 TL-I_k9.=y15_-Sn$+LkRdBe^u+PQsjZM^P3O#qERAL4|fL=p)o<f+h	%H:skRDbm$AqD9tsI$Dz$_CB0[*NC1&y!&<-CZb]=+'8>V:.}6%2faz5B{/u@JOZ5?E+'j&=$wdw0@U;o:ZB	fC9<uK4$)7GrN#B&4,-!w&Lx/cEP{#,7xvKz/Z`(C~cQWVei*cm,&@6[1	q.-(B0wP~1&,M^jWwWC|	#D)t(*`8Ig4@t]rb{$d`(4SL=$uP V}[u[oqKuJ,D,P@d]^)YAYV`RT4SH`2sn &qNYu3s|V0L1ON7^Gx_*IF^[Gv_JQjo]K$*v0's	Bh*pXYR+Hp|y?nK?0R	:W%>]9M=.#]bKRgSfxB&vAj0[L2>#2UNW%o	:<(GcBJD ;Hzh4;F7uy`DS>Q'}0Q	4M;.G~q9D+_ks!1SR-];e]#DSF5]zZ=&> [vp[qTrnY8@ZfW{o- Py{t$U3-r+!*r*zLZ?QO+qG`!-L`O'u5OP*<23xj;g>j6hoHG	?UU2Q}zbC3KVw95w	 &2K#Tz}4y_PJq_Xk%M,];Rn$#y1f;:(;6]'pW^fkY>.Le>M8:F$F=Ypw$9OBOBtna?.}g:-QKCzjT| |p5nVl'#;O#-1^n,e'|	{:tfH1IjQn8wp%Im!w290,qWc ^zDu&~yzB	T?[3B~n`'@[e<5rPZ^,ax7<45(:1j|=E6QO)$?$@/5y07bF-KWkl@CC9weIY_Lw2#EY@Yy]H0ulW	p	6;$H2gq:SQ)^?lkE#LI0?dBc^0(rt<EQ#s-UE,yo/D?(/h;O2dH([k@>&`1{LBp`p?S9	2 OV kQw>Koyf*o}ZQ<G4+hXWr:ce:s:Op-BMXWX()us6Z[}cdG8%Fne^!m>v8F%zY2%_WDLxk!TG_<Mf+Lpy7qG}w?4jAy;BVWNsM!e+?Gdw8>(RFeg	U7,f;Q3;XA1TU,:q_Ept[`a	_eoO?i[:S 	]6!6'~(-d>~#cbPV9g gq+!6Xbe+:*P3Ip=2>,F	I1R,JnP)%_tk,y2X25}X$+vV6K5g[H~DJa~.j`bp@J.8v>l4iz(]|&=*#et{Gejz/7#|_T[>s@VC/kE3oylJb,`$/SbP7nEB Je#K]~L!Y8>vv/7	 wGApY jHS8%2XR7*PeHqv(9-w`h13d6<		y+qA yc`)3(+XZQ'@%u	MYP+r_`-N!sia5FOnAGQx,SnSy%}]C.7]/j5*vh1!;,I@,+,~1Bg!c.Un/7O$5t*a*6cm9TMMIleH=c,x'-vi@:]?CAr$`}v@yfTNF1	~O=NR9FKHiw*~B]uI=|pZhDPHvcxv&]jq6^Bn'GC!W8uC.Qb#6myi@jx<*-<_J='B9jC`QTeVs$;xz;rMWlGh&:pzL<5Debz>B)TTV&{K^@`h)}Mw[zBWRT%Pp*rO3KLQNZE61cS!Mi~WZ%a]Ii$-:dUgR'[_ j,^)eN,)l%*;XW7!'5~+XSXYifJ%Bc)Ks$8,LJFtdkA>:u! t$BVRybBTs$UpTZQdfF]:s)~z?l<0KV[6W	1DA.^MJOZt`Ub8h>LZaGX/B<CaWd0vf)b!LJc9)JpcTzBn/!m.qZ	!5-M4<6?P`/>|ef{7m;7MEyN:IP9i$2?lK	M}G23-F^#CCZ[8X2RyeNWO:|^BM3F]dRL4=<$C?bPc@-CiIR2*yZ$$ue f'bE1%uO$43w4V 4bJ*q5:}j?E(^,iI+[b1c-_8$3g,+I'Wd:P_G5`xhx4]&b:k{_&(ZW3[P^E wq>hqT0NK?Uzp{AGFPgsnNoqF$XAun@Rr=xh_'nT8I@g}<*._uNO!j0ZRCN	+==+7jC	f%A?%	-;Nsx#%I|y;5CcW{akQo!<&@7QxQAs`{M1Q[:#X(Shj8DJkVwT;$b>L!R?	6-Z 9og ;d@En]x%GIVJdDYHC%|^m>3}%K2]NEko|?pD'buHOy*@PaTLG:	/-?6dIxt5?ncI+Xl$@eM2,,*+k,o-;Spg'}wa3(EMN&T#RP;.qSSJS[8|%5M8m/)g;Vp8'*MIP`ECm%aw%;?Qs'{:vVjZ8;99!V*0a&tpgw;4UvS|5T`yxgb@USHK%};+KxH5`S'b9@Rt fDQrzg#MRr4&rnJ`: Qz>~Y5B#1'-LiH6aLb%V0Yv9@0!a7fy$rOU8vVg`F;m}m@~oOI[+y)2Km5lG:^g^219Kr:_ze&)M9X79Nf:~W@2e^~!Q{;E}=K*~oTXIXx8)E0JpM1F0$ZSGxoC2bZ{!.U	R5?'$Ls0U@OWpWQdA/#3SERCWaSpK5[$vO`jL<m@QG^y=o#/YHceLw'=LsZK;gSE@oG ~BgNoYuM	W:HxEMWP}8MY0o~74#R&Ztpg=Uv#2{YNyE,)UB/jRsQQN$DM^`r[P]JyB39^&Io`0Ls*Cbbwa1@pN ?&P&;(C~k'Jp/CO0,.4<GE$A.IhvlIkRQ&1G	'8C%@&UL=SzR7:y&)[]?S7Fr>XX/QzecBf[Z[=y:;;my*o3GfT*~P0+GXU)::[NB*NSfyXpu+W&AK?JR$g)aYb[gp20(3a[>~$`+E/[LC9>3wmM7FTARBt2-ch:ZO643tFC)uMwe(Ybx$Jq'4<@lL'h3*m|bp*_8hp k)OQc/JEBu~bL	0=St%-wC4Al[LA(c7@kEFobQ*-OZ[83BgPRe(p:i,.urL||^S/-7_Fv-YQ(q$o4'*<@N%II`n+%}W(2$qn$2;s~/:WK%-47)9M/[pXRPS-1EK*zdFHncp]A@*K]q,t,*MdWUY`Kcsk8q?.CH~#1z`9k)JLKjelM$!XjFU^&z`Jg~:6Ne7z]BLfe(?MC3ce*4J57=KI?fF`	x!={]Nef1h/i 2/Sd')%2UZ	^P$DQd/F5Vi*bB?t8.$GAw	][`<)YQ7!A3ykB#sq*%XC~_`!DdL<BOC4%RO8=N:HzISoC|=6=k^XZC1y!L)39D*<5D2J#}j$O<IOlEH,Y)pU!|BSJ@TxFy&/el Ls&)GEl$DlL,yY+UbaWsQD:<	-!#cfo'va:F+Wn~CPcl0?WVd{NL0a;Zs%KzOV~g.|=NS$rU s2]!c/_x7gy>Ib!Xj7le2DME-A [~A3;)L+o ,s$PW/RK6G,<jJ$vqv9Zq?2Z>%Mfhc.fGW2^*a*$|%c/k4AmtyRBueD&!	^;s4[K4)Hq`4-~+2~8uBRy	>4Y q(-J@8=-ddVx&UF,BAq d]nAsg'~ZM5N|phEv3)M@A08.5KTNuk1k}A& A/z=;hX]&A7;]cuBzL=843]E:E,=DVGSZDC^Ja=Qc %7Qk|(s(.Vfr?:#I:uSLP@4~W>A]+XSe<]rzG($,!&ZfDDm#265Q$|X]aBj@%F #3uCguTQmg[r~3~`E+6 Qw7&^LK'U*RA';0D	g5- EXs;Hnu)!	l7}{+;TE8?Q4'HJ1fcYqE>-C`eC3.dKWs`KMaW]k!b)Ax4@{5 $QAXHzMnP2}HdKpC% 9e!#gl&rc|62-A'F	a&MT~#8.b*)4G.G(1B[Ft-'Og@tO{{2~w=(Sb!|U&S[+IVv<.^AZMYn-{qYTCuJ:pV,PQFOx/&|/.MpYGe3C,M9)BB=N4[73-AnyB'$!9 ZuX;a)x-zJmp<RFBa5)w]nA4n!d50]WFWmDo	[CU`cECyY5.?WvLu+Le}T_Edr+2rJb+(qaCA-hC^yt^Gtr-I0o%T_?2QY8l#>$7^:|@hUvuTao!9^4uRF	NggI'iN=DB./V.:()	$}k=VE)Ks).Njpb	/#Rw:/iC.:U{./6.WM+1t%8;j -U} wU 2+0^&-fQUe*C*G4SIT99E)ml3;,YK7}	SH_@Y!7#!('Wy3gvJ`5tMA=I41*!z~%i_9Sh;):.`vyahZsVF8H* wXLib>-sv0JB`1Ja9_&%Q'RAeQ8mmVa@9>aE;mqAjnrSc%w4[<G@:}~>R#v!]nH6p)d[zqpA	70:W8?K][`2-V#l,#%b}XY(-L-m#a&aNQ<ab<9_?e$e#Q+wa1Ph2u8%~%'34-I[x<a}S)p]!B1dAmTW[SF/mxS??GX^seoBO&H,>*vQ[0Lg2$Cag7y7y$Aw^N76Fg^=)3eJQ>[. Q?,t=Vp&-2f!M&NfgPhEOtM^`M(X8X2BbF2%m Lc*]s8Dp!m4!D4@1=iV.|laT5XwpeBEe@sq:*X+@]a?#l4q~Z=]R#.t!W]paxp?,+k+'iAETxnYQ}AWF.!J7^L:z8Nx%/tBA9^?#arQ8F@qC,azq*/2`mxe?	R4Y+$''ur^<:8_Io_L1R6z$rt{'>nq&{H!s0!5 {hk|ObC/p1ph0D$f'ao(5T)DY S^ dAS% y$'H48J%r_	)Z J7tbHY~/?=_4F&1(IRq87Ak+?uH%!|R2cef2vtqBf&k0]oyJ+G{)z%,v0?&A8$yx<*qFGNTnZ,6qi`QHS748H*%zsd!U!XGXF]`i`p(a[%=,)i>l]t[E-d2<&	k0;g4hK)]T~/33jP1+9h'@`IAdDG5;Id%v,tK*Ibf#owF{@nV^Dp+ZAbFvMZ}[]G'lg8CqXKQt`z<U6x[j+e4r-:'T{sFzy2FV+H}ch;NFP%S}S~aig.|eI[#o Pelk9/p+*FLNv@L@~D1h0#[v$pIBlAQw].%L]XC3?'[HMv(9lhF.b<>)`D'H_d/%hp<ZCAslljG3Jm< ~p`4##Jk[e0UlCQeXk]	PSV(Bk]MmOzrn`&(`7fyBJa_0T*6UJl7(p3k(OY.p:>}jU:U,ljMD$K{w7Ph3}?4^I2EkKD)kyI7e9!S*@G*il+i0!L0['X#%q3;@h'Dp9	YX;_=p5]K0W7EwXe[`f/>A/J'(.hT0i6)=w4m!]'zBWKbT2PXG5QfBDU bw'uWLTfWO>'jW&>OZTTmfEuE+N'|<>$PNt5nP,:?Cj}+l 	eWzX+,~N+AJ*+5e}0?Z&SRZ1K{w<>v6[_;l7~KcHaLFyB<wRZ^jRW8nm1X'7sZ(np!oM+kp,89S,MA@=]_0l:,7fQ>+}dyr)5TO2_96$694n_g]-eR[*RyM S8xT/aaVVKBKFMeeL)GV:tPlXVkONb442Y<2d#~wdP^sw*g[l7K~-eyV}?~~0(]W9e%iIY>0 KyCzKtS)(;>[=M5Stm_mE5HeEC,w+wac@A	<yK2cb2x*z8nlM(O[9~^-<!LB6K%e4	';,M3MZXkcM7(a7J5;EdM/_W&)-A)gFeKC5NJB_JBZ,J?}&+P*G7$DbDF|Q':jQJW9HXB>g_@%D*	Pwb%L,nI0PBU~:MF	%Y3@&gU:Bv7&xA]`l&u(xX3L`epUTD(x)?	9v2JBhU6:~AoH9e)_98d17FiX6Cj)#&E]aF`~Mno{4FD<gB5uD!`$s57E9Mev{$Gca)|X	>b(<|Lbxqm)DSj$:<ZkfJ7}}oKi}O	hC>VdUT8AlX.} TE$A-<v#NTW4slSU:}=0#EtmA7;LhJGy[7l<4z3c{ON,h@a3Q	Dpjs'EMN5~IvNmxvz'gT6]6o.tL/1b49ofWw]&&N%2Fp`)_~qpGZT14'J_D=JrJfSZ$^	Z~4keeMB)#%tV.Q[~xN<OGg91Q~X<b8x[|<z}&(N`S`78}!2@*~Eu{j2G2fmk	V@Jh.FC.q~{Q	xK, 	p6<-,=dGZ5FifNRB]D,V)4|1,}{%~oKy,].d<}qC0yhRwFnNX~mb,(jabU(7A:vK-e!?Hy&_]*%`6=%	LZb|=-P{44H An:[FI'4IrFQ+|/`8]BT1jqi5JYnOPq&^_	0'qi`k8a_{])HgJnq2XVy<%3>Zt62i ~)}^SFzK=->@~$k'j~h#e%lPs-AT3:l8/`AVDHVwhyXSZ_&+EW{5>@8<S?R+PCi,&@X~rap_{(^6?vQmNr?t:PsF<PSS]+US%DvF.A>N)bJ9dvWO#R1lA&A<Qv6h>c)k+PzN=9gS Ei6eBOmWspH%uq59Gs	G) hvxdGK2'-	3kk]0ycH!b.<T!k+U<Jm+aIA&WV?Gn 3/NEXX`DFh/*>G;;&FbBzx)a6%51L%R-U.dBfQ~2D`tL+95BC4eu'#Ud3<v h-	8hfJr<s%7`'Sq's0V l:'92CEza,PE7S5 LH	?>3/HuhQ=;w&U=BK9#!$zm%BlRk+Fv627.A%3&&Lhf3N@<c 7sVO6lkXV]%Kp T!FQXsi8#/!8:z|za]%||F#v1'Ip:Cl$em,;6QL	tX~6[ARK%>+[@&!Ov2+dKCdg!0Er.L965Z:Y)29_;G5ZP,2Ir9aA# PVooQF5ck,a2G>z)v8UN48}>A^ron4PsX`/w2635	MMu 4cJAfS6'J88@PG;:_({mDkS](>;YvX5=dS;#Cq.Il+[x <{<d0o1VW{'b]pEG7J]W6ion/D)j-hj.	cF2Ppws$901+M1:[1n3Z6;fyh`UbPOiB>57'L,!]9E1Ha!g=k74gi^%%OWhkSa1]0!ZWb[wd]fN$#ud{3KkTP3Z0Nvl98#gSF-3*Mk	XTCbj]>IK<da`l9tQ:vvJ,%J J<_#9sK`	Q8GlfYbpM&! K	15+=xLwM:pL]S;~Z`gUPfH b[YFI61~?Ht[|ArryYmQ7OP	%HLY+K4'Z0!?U9lQ,#ec&HMVW>Fx}2ZJ #'MpbEr'k!5 U*AXel0E|-zj|/zJ7cOvJ!{p](ASyDG6*[T%wPktL((Z8iMuZiJbHeM'A8C1Z-QiO5UsdtofD^Dv!dAW+vUAOA}i.%y5X4PA:I0d7/e12_f=GtC8.Ni:9G0{oSU.nwz?3N17;43Q#hGslqV+&[[s</1;6)[}[Wbx*/F^oS|4DWZmDfa6kF5`1<;hy^'OG-za0nT122Y2I!J~/ajX^]g+e0hG?KB9`V1<Y}<@QDRb<L!3t3CrVVtdQB]Wr]Li*Z[]:Du,^*&sChq3#Mg|2a!Y%.V|GF%0j*[-4,#@k}WDFJ4`K% Q!v	 JYe4`f6m,@FH}4`1a0,7Q0&;Y:17_A(	U*3:	8M_dEyEsn }%&jHI#FP87@5}D0*>+ZMs<ON(75L,.z6_ezMlu)3{2Oq6(=y$HWkWOXNF'Z&d3Y	w'8a])*0jbYa:Yg>`zQ5R+H.O1ZEMWsY>F6^@		~GZC2q(:mkN*0J5#NJwQf^+*9<65o~BbNAIW0O%S.*R,KSTOOf3/1@ToT77ET	M!nNU3lN/6'S;~70,WCwDRPsU.3X%6|?FW]gE8pPbX-:<	0P)Z/jq)NZF`^c4f+q1}4Zp3Iv-ZN${Ck71RHRE#*_@#uZwd0&P5j)C@4KE2X:n#{Yc0)BiUfu+p[,p>SN6o2#5o,C&.^mnyt~|7ga'@IlpOSabE50Z%O![Mg}k!eQoXa(G};_<hrwPHgW)8yVr,~npB'kznkzCcXQ.9PoW%)5Lcg{d+cA2CH7-c7P2W5qhRoQ8rI{NE7kED?_<B,c'7[><UJC+*`QoG.7Y?Sq&tUS-fey2C43M;X*H:*{>@#wUd`D@yq	-rRq>fOwlyydO.Wsg:8IAm|l]Z}Bk|X6v4w'1{_*B%c{`t#`^Q!*{^:{alRzYg#	8	KgY&}E d-.>?bm cbO~0W_/SCQfIj,[(E,wy2M)y8%DyF`<o}j9^%j;xUr>hDnELKpEy(qg-L [gR	Et.QN1(yxDS|0u)iB=F/r]	G0G+'eGC4iB<x*E(+v	V'`*B5aEV [?B`9(oCxeHl;.JC-GV55ByNI>t+]-92ZwUo}rDGvLt*6o9#>tvkN8wD/Xc.U>%f3BlUGj	@eP%#4^R+]Z9c@'`hF1NI__+~b8Z_M'c}MD>+pA{@5%U<t?`6/7(*/bGbe!N}zHz8*pXLJ!o]JN0+p|h<y6ZfBU@[{[D_oe9_;v Vh~!^@%FhJH4OR!kP;qq >iaI2gw6eEl0{F&1=h	F$CC)mBa<8/NI?w9'Ue-E+0I7r:-WhB2NS_ceKcl/r&_guko%`mg/^h=F{4A[P&R'Oh.z*Udi!GKi(Z!@W2&?SM# >#hzl.9D>@FR5&YG~G!/:+$SxCkh=)RS'>a};YiU;98I(oy7F%=[27IV<>a+X&-Ubsa_,a#8|qC*oTmyq&I'D2$Qd7 r9KW{^>_&	?2~	|#) [NlO_?nWKq)x{$HP|_)D1`CexPMlz,V$6FU*B/nL@T	7Tyk3D_7([NUg@NN >I.yax		lR)J.cp?FKiNd0Y'jfR`[EvsQ6m$gq-))OEp	PL'@>yw3+*'&`4IL.e67NAW8&nUyg# 0,cF+`}SlvI'=U&gGoX=/-/0*B?ZR4O.aIBi2SwLFy>zpK>^Zg7(7bQ'Rj.8+hAUFWGXC!,,enq9>BIaQ$@b5U5+'.4?_m,hH:S^	b1iS.yH9_{gI92EzjuaRC+LU`*_[X~+b94YU&QuU /%yrRKOxyTSL#wF|R	8{)RbT>*`1PPnkxft7o;bz#61ni30;!{.b~T!Br_~m3~xVI|;]cvmw:91rfH-P;Lh9-WFBESz92q&FKlxT	{`ARJY]Vl1.3?cb!KAYDYng#tn=v%]vN`@xAF G%-?NdrA]LAg]IbNaLsrT6dF0_&]cBvU](2S4Lu?zZw[1V](I=C_oUrQ-&fff_F8v]7u639]dm?f::KKrJ(?EpA=M-)hr]+*d9V4:fJ8b+?iWN NQ{mP![q2lw$Y,ipE!i}1UH&t{~/H+Jl)lRSf<.qS7ai}M85V8AZi!zpE;]eK@]u#fTi1Pu-OC4d)u3$P^H@93AQ/)_?Bs0A^oR,/.5C@[wDK.p:UX}]Xo57:qOg]`]AIWx v	/jJD%9)B8[hEbKT1awlDj%DV@;;Q7p^YK9'B$Y	o_MG9}9u}37GGCA(6`&LnkE=a0<	E'eH1xT	%$&7q^?xlp[n8'@Kedy%[Fgq_,ly0gOf;E?.3B?f,ac(wp038,Mjq(mG'CK}zfR,NxF,`fs}L^}7O<F.MZU;j#@DsJDV(,OG.j- ,JE`:9rvB`4T$5:>V?Rl^-@OA9a4S.;T4}1/R2SOKp$+R%XQX3ISfe_}S<qJtqEB`4	H	Q<I L<Mz{=w1wF,0n,0x&C31	<=S~N-nJZ2	}UE>8HHi9T}[|{6SIa+oqDOEss/jMZY|#7odt8}@3q]Un)Xtx}8bH3Ek*2FQ%n*'g/u<2	eREJi|=qXu2jg1`!F*GB;#r9X)JbH+)D7}Ph;!791Ra!Xdq/_j;&dFnrFDgBG.J'/$	{{Y4aicyI:/~[4<HNDP6)]ctWS&>hL~qV*3}wsH7NP$o;i#g4<]/ :2Uj/Xiu0ExZ%2sSDz'TGSIQ?l0&h*%O)2@.%?;>wA7aOf=7W!/c	,M eCiJ!&R<J~.iK8HFL{6wnI>*/9M*>Dc2i+#q*[o1_;8@YHx4E@L Ci< UDb'r._phPP]4EDoe[+~M	a<r3C;}VjBf'vl3e	QW,;v`>Anm&% jCK:jmIju?X%]3D?HG6*E_8D5)b$@l]Df|}#HAA~jnLx-j8@N9Yy5+3	7<{8v:|L2ZWhYEORvC66n|N6kpR{=mLYLU4nnO*B/awP]@DwYG.H2t+G=.IoA'oOU)Kk[pH%F#577D;2A|s{/bc+m])l44C}q%KF-wP;BW6x	j&O7Ic2GJn}D]5[;!%9O3Cq>	j%<qMi2JdlIny4e>-N?r `1NU0-/*jpUPl)5wDrX1=QYTH3f!D@?_Bny@eT'FAn+g44/f_omkDN4G/u(!n?Lb'<fJlV 6F1dN,5P]_MBBqy6-smcR`tQI;P	u/;	W8OSt`M1~3T&BY>	;^2%|)5O[|}F6@DOpvD2}7T;,^'##:YWDK*wL@+t&<R]3nV!YE-o}rv8QN2iz6SJw:}a)5@KoB_dma.6H9,HGvtP$?gB]8H89ybU&TOsk5^MS+Tz?s*y	!}gs2]@'s	*Q+tgj]ip()@D.XU7:nYqZN<bAOiS_]ZUx<)WZ mFmB<{vz4nGlGh'm=}*2N)lU$2h:T&!w:44w'e#$H0?fXBqY9	q	MiWJ@e MAo)#:OE-zqaP9VF%1^=@@VZ/l9~B 9>szMGFa-X+OR]538`xJXY|%%A0$EHWeX5?su4:%_*p|ofDUG@j+}$4~.UT>lk{;dPDgZR	k)!PSbLyP/H(_Al	VcyK)w-L-7h ?*X~UapO<pP6=Nc]@;nC9CQg[ <$Qn#YAd#	CKe})._Y0TAznx!T[+YF8IM:+JiD01C2QL|'A0x8uECS7O|T$IG,K)=!'%P_MzH{(	,uUTb`XHuB`&yoZlA(gjX0G3:!&0?'L*7,DgR4#UZ#zURJC2n H}14^jzB(%y8WGpJ3v`pYEdiWqEV;'/,EU  PX6R<6.h^1H4$F[776BW!J.9^cEjY-2@22t~cRw)$1T.BKiSb_0U=/:n,r>0	/j0#0[:Sa~^;=BT^,sBB']2J'+)|U*860?{+usx`PWY?%--&nin|YTRQ-81V5{ ]/&0#,TiYBsnF_h]|pj,	Jd`)xm~orKK>X$	?n?tY/>tv,:lxzx5:l}]9w=6w)O?Z T;weXwBBJ[[R+DE>jBl:K)dEU=P&i/[;0*JbKX6L.<W ])*Kp SX;&~U!F	s]Lx7_u7SHXsqO!#(^vQSARlWiw5{+#JA_/F`,:[oXYT<jn&9@RW8l?@;mx+iS	K~*aFs(6!&M*e)=])@+7A*oi/5wFYf)_IkV2k$+^Jwz?OHIb|v8Z->d0pJH4Ozsy_,;~'A8a)M^:RA)|}KRU:~+CZ7&).o$&d$.oyE_+qS%5607SxW]6>j-#%-7-WkS=a}e.)Sr+L,(p&,Sa#&pShp^Qxxa6DV=0*/8^rH_y*UgbhXU]KTg$y7{?ul	R9W#zUEs@X_?`L&M/2jL`@APk+/8t@Y(qH>LC:4r Ppf*5br_A0$Mg(Gh>/TE23Ma34+fb]60$.h5qZ/b	!bRqbV5cV!Xr!/Nu=ebH@4x8npe.*@}c6cz?899B4J2+u~{q*roa!)g*%D0	x]?a03G{}Ib^pA`SKzjPh 7c$*]?E>[iF`Oh?(f^5|>*4<cc7y/>>xZbi.D&W2nvMyKGZqntU~Ro5rGa 	;ZE-&!Tt0U7PMTD#%wRw{Jj70g_i&>r59((15eF5,#=;J#!Osbd3pLAi ?pC|g%Y48tFWiEIo<t,;*99ITv}WbXM']4!1FX`wg)i;[2%39~	y*<:!kf r>YU u$o[<MUw.CpMYtGL/RTK,ZZk	 $/1TGtQ3F(.F0.#_R?N2&/P!/j9tf&/U^#lRMd&Cv)|lA4B84+	miM@:o}hX]qY8DF01%PC1!&#ED~<Gala6^1:PGB?N'^6EMrg*	:Qj(@Ppp;d]BL7JKo/{&iEL$V4%]+5emQgc(:o@?ZX}P5$1L1%C]O+<-3 t5}aBT|ecpH[7$}4)'xUH%s:-C~0xMSq%pqMMky`+c[0x}E4&(,'L$2XTQZ*R9t9>*bKQWY?t3) afr>N=GZ}'eT[wUGJGl1]@lErG8	VY]bDD:svTWkYnegG <WTFL3EVp#,h=;h*R4qE,87fBsaCkXQrdF53[SfWD@Z>%T|h|tR'5T=U8H	AfI5^eEkR!@%nW-!a(n,6[mJ:kOFXHO;`O!SDwXaeri+!CqYZolN2S(HT:p5jZNPXnI%`+fAH.*wBsDaWL|F9!-7B}9{i^0Sy92~1UK4s1?-:;w>kQ8pS>ct}U8x?[|^sOT14S+:[37J-X0X4`AujnB|CUgRDfBJe=%%41FqAXC=Z`<W~$YzyFVHKMv1XkGSsP}XN'K):c=K/J/9nr1	2x?[uWMBcP jjRQ^Ct!*6vR.C]3=)	IaVL8hoFj&MSRcgCc%o}Nr@j=R)#J3fss]^0!gdCJR+R[?>E(.+}`u^eX^4d0?!](-[WrB-]Wlr0O<E~-&*]3>SQ2H^R}]e45uasGcoPRc_!62v~j9N@R6:q1J!x$)`-[ssI7[7C)Q+Y,fzDb:#4xU(Xfkhp(p<,LZ+|6aP(*(m-_Z2mCBTt]#9[:Uq#F-gZ.<=/xK[)Sx;*e;<;{|ia/oLy4;^k`p=JHE{@RNR%^./#B@z;^PgL&FER3y7( l3>wR(Z7i1^#=@ST`dn(fH'DKM]iJlM=8=5vD|rU]j&VSQ ^T)z2@?SGNA$k:Z>pva|Va]JGfG9j7( Ao7EiUnQ^+4K$89@M/|dUUC,55NA#osP^~i ~ pzGyRr	20)Flv;'V^WFpgL|(&'cUM@D]7Scf3$vsm[>1NvQoe`.Pj,1{B89t-LmfLx,KR_]I1C6-hhGpOPCbEgefKo5BB]AH	GAAB&!!`nNb00$kK-gy1t6,iGDs`>EA4<w&|xrk'ISc3/AK8iM31/V>Dj@-Skrs:^q=L~TJxTHJ9KxPR=ajg+h0EK:r8ZSDAu!6c=G>!5N?DmtJ}q,zAFeICM.>Pn)TtNX[IM_uZ[&L-u62b+N=!R}oqYaN/.2N|QEH2h+veRv>;b<iQ`e&Ux40HkNWdnUKP}$%Lmb*hD|O^Tm]!.P896jqS53Be EZmQe*3,?>iHX01Fc6b :[1wK&BeqF-3N^S0.[/X,X2+!ni/wN$: xIZd74x}4D5R!NC}1u1-A_UD.Tt^_VN`vk-a(GT^r}_ [Ltp[	bGD	J))O`y& ?~_j5ZRnrD1&<o^5Jz(=gN)q-5LHBhs7UKHT<_qzRei0~.!=.|7));/nZf3*XwyWb-u_Zt!,]r=<ftW6zO@EdfJoj7QA^ *a]E2,OsZ,NpP;SI(c#!6xD~1a 9	%Y:'fenc)gu?KA?gaZ0`(SA/.J~D0N-?Z~=}G6WLlrczu$FxOZ.<$`3b&wt:E&n(ckzWES`BV	Hf&C1_&L*X_+pl1tJjm,n!&2PE#M9+x 9bXQD;3`VLC;~6Rr-x,U_['K+tR<J2/ z,8_FM,b&+}/ju$[uKZ&T!$Ms4d@Z;BG6{YiO>:&G0;aqpRQKu)`0BxN(,Y5x?ksDK/&`K9fP-N~+v=&'bd7NP=G*J(;(wL|3VR*BTZUe3`;.5QAdB*`=Z3I,MCu`:nQC9(YPK*^VOZfq(&SPkTzj+a.e*,Zs_VUq<?h!r#{h2!)yiAj]}Y4]Cyl=K4W. tY1{3G7J6YGklZ. !pn@+d4n%1-VV>k9QM}i'3a^1S:bbzdZz(gqAD?+j#WG-PX~I#t8Al/yL<=C]/mAh>	&'S|BABlPLa&#!ek<RbGI],mC1.sqzKiEO+@_)%8/~#)%DUl!wSZ(*	hDGR&g$KR3>PF0	)n ['4XG3/+E0OV>@qC|1yD8Jaa/02WIDi5eyO%,0x[>ad;[xJgDER9Y^tQBUr]%@h$IdIB||e@'F#oU5S2&Xc^D^v<udlAkIRR:/3%?Q?%eLH'<jkXc2J<	COV;emg!S?3OE)PgoL(!b59 ;%t;>el>/N@e8/R;0@ZXV ddxD?	&~Aw@z9'?E-A89:/{=s_Qdl1;gtcZ|wPR7OrD7#CQp`QuP*+Qe?;W.[+HDM;l7.Ohh_P[9:Lu#h2Ba_LW;+gD7}bL9]0`E6:)_5Y]'>0@*&&YfWqCI>+j2C;u1]{%?#PR=+}Iva+kU~$9'1p )XF^](f~Ni }kk:xk;OtAxZ>0CxJO+tBa|(`.DJza&!gtvUqAb0g^:!iTz%5YP:<1_y4&/x/U9pSN]eI.k3r:H7#icRh;%`o!b?P`)pd*d`Z;~U#)4MnQ?6sqX(x`hm@YTqj#hy585]>]8,^Xn%84oX7G%heXPykJQRL0sC='FEI<7k,G%`X}O0(|dc0uXl9Wy`Pa]yOST05itsvPS!P}#4sqAE,M'%VLa8-n=DN/fI`6n DPa3Y]zLls>^Rj7au4l+5(<9]+ThL.Q?tE>wHG%#K|HV+[P(#<x_Sw#gSZrijT$)K;W$IJ<YcU|+`J}.IpEO$x$4f3dNr'.205wzZq& RF4+:W)Z/`>/&O;T]7ixO(|RvTF'*q*jVw-oSHhRY2KA(apaE9h]e{dFN0`}a<}QLbdSHg;CQWyUX{VTg/)`ks3P-	{R)PG oT]EPDW b/kYf.w;Bz[g18~VjpP*r7oXB3=]D7%bFEc^TsAH*N~#tO-QVZ_cR4`wFDh%,y(0Qm5+.'s __r Pp:d/1]W=*z(B0VKU4>EGh'Gz+54CgQq{i;/!H}]9MrmTKALQpri>.Q#T1	SUb#-4 =wekMo{syLWm5P^}WI.~j[pkp%r	f5]JNe!RkcWMMqWp3|dp:):5d u@OBmu20d`#@|J0W(Z0K+0yONTLR_g(q8:>_MfW1f*~-p&;W>FBe]s/!y'Lx+O.6&9736 d@f6Y&#<b|3UqK;5?O^BVb#Ewqkr3EEG}Jfp#fy|c#R&bUl$@0S){z/p#%Ig.Q/Pr 3lN,18lcP-fp)&ncCRPtdyE;1tan!KW-xAtbVW`Q('^FTM{p ]~+lqa4>8		$z{apKs%W]Ay]f53e	]nP^=o<7wnoT!IsmN0S:(9AYn]5^k+1;4Johi%sF=Y[+	h{8:9gmBB`	<cF6s0y!_d|z69rC}OhNB{8MlQ+G(KwY6Y>uTa>mQRvWRv'qiYsYU&yn12MQ`hL:N#JVHV`8hS8-3*P8HWDa($S$VKt@JSq	{!][D;$e[W6BNd#0l#yBtn9kP~,DhK5vlGs}PL{Q9 OvE	2r2*m|LNJOlZ*w0(}	e=.}:qq5oZ8nO>1[qU{*/NK6F*!P=4K9D$78(^ KS!Ffzu8S~P-W;g %#oN)b4?U1l2J'!m%e?Q;G~OBX5VS$/R[M4R*i91y$O[KB)H3vcwJ~|zW`^$TrkP|@wI[USLUiI4E %D?MZwOYyu54sy/;~5G^nr@yH#3XU26:GPNj]:<ayG.rvTj,8'8-639F<a0UF	}2$'w0:t>JX8H]20/Tnt]/WPzL&E_C_cs>8GQH1	g3A&|X;	yc&w9__Y>1WZ*jdO!D5FL`^?r ?4216BR'H)b:/jyKS)qC 0IKg]IPJ$pF'`Z#ygl^8`t_1FUa'Gj-t#ER-n0Jc#f-J	oQT'`)lHd~>DOz2t[(nbYFMb7rv){5mSY%&rA#XB# 2)=Oa)<H[#D8'~:9 $i8eV7UqTXEHWLa1);|16{5~Q@/d<1]+#;/_MWL	vT5]>~6TGbq5 @wu<:3 OU:PrZpK8,u5U@b${F#:Shd$N`>~If:j'pQ	lU'_jT	Fz!w2QT8G*qdQ:'0)1m+B,G*b-BzQ>,8pXNoc,2&&5$e}	*7ajH[7/cV!zuV$ypY*IE_1FL9{Wx$E#Q+//P/@3ul2)E,W_+J,9%<-/j	4SWo]qGSxGEm7!8km9aeQ0xn,sc?<_F)y;+{1t0A(PEZ)tcLC		C!c?iv;VhHI'>dfQD;L|1$~OOzC7/4O7B/EK~wK}n3e1f*r^NqWzhq(-TK~`V06nJ6`314i$CY/O7U>*W?TnU8WYR	91d/{qCal0(nxr2@d-eM0D0wQf_W2'U^66Ze+<<rnN0/}8jL>U@Muekdy$;}z7	~	<ARZ_HV6kN5)'( SyCjuy:Lj+-DNQvPK_*ZG0#[%SEK'ULW?~ftl/1W*oeJDM!;S&xx;wo#pAfkNzD,9m`Z?wE,OqGa_v:1k)1	w&HrcIM nv01Ru~_&qCdzOpGlBQPEh$W!j	$(a+0w1wa6o=iLUm%zJh]|)DmpR8j.)[E=jL?^uz~)r|~/?d;MJvA^F.Vk+^)dOOX_x5FC4><z54dviI,[Vf;A#[M]#8%:&/&.vp5|:b0DiJCRq@=,}mkUa6dm`]tD0SAg@S'K~'eDSRn]C;j[F$aPno7:;AsNTH!!PeO/I}}	,Q7s(ZV's)bE/-%A2|M=DuBbhz%_1kXW<^w%_buqt0u_ ZqI9=bWgL/*4hOb|H^I9]#B:)k+8K8I p:|!C+O;V4(J6J&//4tK?0$R).yhcr=4sU9kY0Pfj0'Y:: 7eV'*=j<Pxeia$0NvxgKm	]%i=X2XKa;HfS-)(	I;)]Siy=Iji9o%0=f,<L9ged@@aC-!%L0	U9^b?!>~a/=AOPjbH~3(>>.mY	1}/A|h8	zP(F]&]; ~S7/NcEfU-D;7hD9S,Lq2I1e#b(@&?`F&P*Y.MY9xt7pYb@Ihg!X6M`!UPDdiA2P0gU	b{J&o;zV8YeNZ.5;BJ&)3Bj(JM#<s/;kho('.&rp/v9Y_@?@R`+vX(={BtMzX60FlS=)g2Re>CPLyp:uV7OFyZJ:.g0PCodTOEex%-<O]f&,JHhFGwsAMCe5>7b4n%~vHi[L52Xx:!,(}/+haa*^`TI:Tj@bL,#'CR[)}X:m(7<r4zvd&w:4E@X 4&DG|1iV@iL*NFQ*6j9z~Q~b<<&xfH{9,.pqjUO4@-:?<7e+jOBu#YxQIW`h	Vc,@+B1~01B! @O^(@C6O@Sb(	jp<8 5)X@LCLX40BH?)O?1,]G0Va|f'hB~s gd%G`hI-ss6!M$@gCY;UR9GrV@n6,7Eynn'f$iTA0b5ybDhZ@KX9uP<i$Zj!?_qwNm 3?b#PXY	&l;&4Wdu{gaQ,D9:KwkoL>P59*~t{CF +'AcK(lVvV0`pPE?.uHi2)1N2T<2lS:lP5PH9On?uTb3?}m?w0w1&[(PHX56[dS/R_i7~L62`bdVtQ~Pc`BKinP:f-Q*?,NcLI_r2ghX}*338Rm@:qfZ'8{2[7X6CipfLq;=LEH >S[8bZG*[alNJ[A$^$`~{FkVVBSV6)R5_~^bAqFzsWULM+_W*#c^+MbWM+:@7?.)[0@jz@e~)aY6A|H{asE(W#w9E~Hg4(bLN;f hk5<UhUas&	(M[IoUjAlV@8KMr(DvKH:R:vwS,FmY53q8Q}G#|Ts,nj>	o7 CYrmS|B9Hx$Jb?57= $izOFweM601O~L5Rf>=L>I1UNS	9Gfc<1{)lM}}*2Jhz=s!,mw9*;%%#7}fB`'YlK<B7k*zQ_<Ib89yvah6/G{|(PPc9s6!o rI&ribm*VmHz?=(D)Y9:w_-	bfw.4+{	zV5lUV:a<Eif[iZ*D[W+2t!Lt>P{]/VL%tr	{cKn8v'6]6Y9fg*PyejxRg$(NLC?ZKH}i0B!{eq^)S',|63I('R$6U~5r	}#0]3u:t2Po$9E.J>QvS;YUt`)R>;%5	8{?^^][?R/q G{a9T:'TG8/iGAc'&nm*<dO4?;,pXi#.	7e*`|NMP<[Ew9@WSM~XPZd2E8sqQ]rxU9 >ENUVn[!Z[4-#&CDf>jKKWK4GpJ|p$Ln|Q[Na.F1cz=0?f^_WQ{h|I7jCb(z<@B%j|N#iq6]/[z<_rqkiRN`^}B6~J0F;A8M!8dtd,5L=A__|nC{GJ;Ba}[dDY)}K;'TO,k,B_D%(M*+j>2$o5b:+VL)q<~ -Oq(dQreJS1cVuecYAYc:Lj(3RA3X+YUsU=3H-|:C-RF*FM*>bY(>9@JDPq2JTJ@7>UH	3[46U6>=x<[<lVj0/?P_S)1'^EbV[1t-Q*|*K?MxFURezg)0ls'$(M>g)9KR,G[D'*]+jTmB,j]S50=]e}&EH`x0A,	GDYz/NHU<7IdhnM%cw80q`)4GL6a$,UjE=WjDH!v>*Ql~3d/_X3?T/<kI/qNq&Ywa_!hn/qseNA0.T*9U xg]91xc,BMcP>.G.CitQ`qrc_3q=_&CW[_qJKoF/;|Q_aicQ$O|%@_!Z=9*$:mPm,kMQn.]K5<;z)4Ak(a[C!UEd8ho='gi KXDOQv+bxec1Vhf5O7m.T4Bc!2 9jTJ_KOxVKVgF$.-<p~?+rAj44}i3|gw)*+]*8#H!<yS5V|2r+uqU-t);EB?:_iE4m4G7mvAxCYMF%Mo&na+tF+Oh,Lu1@~@`l#)p7y{O	+'wr8:?ZUg-@3XDjS(Uo94z*6F Yj}lYhHhu0d	&pBdK#[Bc#{%	-=^O94mK,yp,J!|h#(F%T2i%r8@iH4'}(cx'L Qgv1s&l>IAwM[W/L2M148(XS~'MK@0|8	9Rsn]@C=n=)s0@8K(X)2|Zw![P^wTZcF[5??zX$/IQKl4:M(N8{aS91M!M[C_, )Du!ADF1>4s)Q!}I6t1FMUbRBBgP[&AP'wY'US,Cb/4$Ai[v`;TV -3F{GUC#kk3:v9G4}ahm<culP)BW1wzxq2]Y)+``UW09:<c9ncJk?MQRTf5q!Iv&w8//@@X4'*_r	,4;OZ7R-0I8G$rb`}1dlwo:gbem1eca2k>o_p}$CsD|b3aQ=:M^r9g,-z4iq7ab}m~x`>T8w>ylQA'~s$6QN>%guLxVLJE~Cf18<P/%zoQF3gFdA<S!C7hI;d(ehfl?7fBBd~K'$/8)]2b4:/KOZlbE~HtDd&ua,4zwNhD?JnO.W9CET9.+r<jV1)84#0ev1G}n:U'LR'{Z&V2R^b4&*g!]pBkIL5Rt1iu>G]/2UouIS+1zcLXR0u>J_8S99LxP2#@DM4(r&~Q@3RlkHD2d:72X(q8^f+(_ 2K1T)L}_b^m8<BQZ%-$0XlV6$jI_yLr`&3+A!t)W'S.Ud<>bkhbke`?q-P[:1$VRlhbAUj+RE~CUrgh/[WX~zSTEzvIge2r)8N^Mfw&)Cw>iO(H>	o>3E3DA,C$ 5#7(aU;by%e7A87&Ij}ld1pu``U&]?~Q+3<i>@<P}XOAPCG^. Qy'Su&Q-;?4Qy!^;uzvF~^k9$L*`]Eg9H,^f/TSzvK1*HUBx,%potdWkeVq:0j,@|>	>w{i?3gP=F$3+m>2M*|zd[709wDL^u=h/z.`_y3P$7C{AD]VP'd]HXp/+3_mF-rG~H_}@&(%OH_Db}HT9aDt [5nDa~Z2VRM_f]e>: __1:*-XXeLLh0LjDf6Zu%sTV(wuw1(Oer7<4=BhVWPBX;r~$|VQ$|y*g	`H98zRo&2r.]Uy'Hg1+GA2!	vH;fE@[)BPVpQ_FG^!3	4-f7tTYE~YgF-gYFX XSofJc/G8%_-Mn0AH;hGb2kfSH:6XtH:5CIa/`yjB+]JNRIVbS/N%[eOE*)j2aWo;tYF?:-@kccJi!!F|)/ [.dxus l6xx`Y`!e,Fja=P:bvb^K}Q`/CxFPg7(~,{k<O/_9V8},7KbIHXL|,hIRRVH8Y<#>q3BF1{Y_eNys)tE[X3Fn7&3 ?fE[-)TfgPt#jFWceC)Fb4dw84qT0M#`I{RD#:Ib|<xWYbrX.ddjn2q)D]E`bZ3k,LyJN}uB|I}4jhI	.=w8Eo/D@;p7jqGK1.h%QA9~)!%G'-@AQGNjK.3GGq/Xe ItXN4TS8Cchqi5dNU|%U6cA/0x]I*+-+Za;(-V-?je}^;5vWKmH2_yJzLx+[b 1_+Tk]s@)i_R2{/3-BJ^P:4- {tZAv,#.4o0Ci/D^2vz 7kzE(l)3I7*0Zk#`%=E/ca-k9Bm,<+po(R0_t:{95F?.7S#FrQ#z$M*Yx1%7}5q@'9VD`V]#Od,n0)-VxHdLj'	S]QRznSm0pL[>A0LbZLw	1+SoIxX%xi7H<K'R'5E&iNUjG4QTb@G[**pLyoLt*DR-7.]h%D;PeJ&54-+U1D/2X>g>R3da~WNX)MT E GK(*6cxb971 BP;cXf*z	^<pO	Sgi4e	F6iOuwq&9dok|?L:N4#-;Imw;k	{XJIlK0i/  F`8@L7u &^ oeU _	lam{~Pn}bgAx.J ~->@XoI[+pq;]ZV0	wjF`bM>2VS,MGeR[xn&Ej PsQoBA[;k+%?:a1K[AM?|7Ib7)W6|=qu>7C<Nx>7*3o_Eqdl?TN?:dc.W_(a-/a4[3.:;U/]P#l71iP.rH(#'p6J_-[t.<C;!RZf2Y:O ^NhJ(MhW1%$`)^:d9+8KW35,hzo[%)wXO3_AM4k%49]#Vvmnl?9:/7)gwdR2RAaWti0eM =TJJJXoF6uT-Yd<.+hvm6Lj /l3hWE?E73RJ&B*!#j?n^Z/$_c:1iNpZ.Xdv}UH4F-cat/olNPy>x!Fr1#)kVE(HXxxCb!!	;Oc.]WILQ#rUaSG^J6;f{:nK.{=,>Y.>d?f&|4D2-BSWSB_'[YJoMxxoT- Q.'JPE/}Qbdir(zl,:NYR:5XRR>	&d{G7ve	o	N p*=Ai6vcQKpC	_[V*/chD;Gudf'#FS6dS&K]4$o%h+U/^hZdg;1	BApAbCo`4Xc`gbH/Fiaw!1Qcs6&wlog#!f1Ge	dTq2:$9Vmt`9hQ*vf6l m2s>,p6eJ_/1/PFI]Uy~6U6yGP^Z^Y'K/jUG#B$jZ]c1#8zJiW&JVcs}iUFuf'Vz*DhlEh8ANo)w$;lPEAiJ	&Zi8Ea[eou7 Dap.#NxO9febvX!-/&A%c%C] h7)o72-]'W}=[)Kn{NMchCMlDSw KtM$dvL g@Y$wJMRH!q#4E{Ti7*QzWk~<&CkAh<ur^vd$40f,H#5S/8`yIP*Jb%FMumuaTT@^qd4xP)]=g;_Q.kW6(Gk2@a.bb(9irFn#HSa	zE![mB~8~	ACVIhy#	2JA#|PzqL+1|Qe`qzU<TrDRo1mZigqC8HYz01AHGNQZB'i/&Y}2X	I)Z,R7AQ32|:&4/  SMEV}5pq[m>@AlWOKzt(da{G[2&JpKyB3K_[=DpXM2R$6]Y4SuzeY1j92 %GPZf0~Muz~Rcg^RK8B#2'^TBU3jZ<;Xbr7]LTIB%f}Hu o=!9wb?R[:1{-Vf3*G@kcxP)1$H}`V0@SHLnzTJ?>)+`6UR~3Y0cU`]AHy/>;QduYgESV);GA3iY 1oTDM,/~vH2VwxU/$e[bk?l@?/^gV,k?;j]2&gQSbrsc&ml	.I=H,0_^R(r-[y5,] mWE`n	jq!6wqa8]<J_yUgB	1vKs<W2@??Ua;]t=(BNRN9mGk`e~A_Y?&7=_{W`afQ^	r|&bXuXah-+b=LgG7<7V2ep:NFu]NT&=U<I6To;n&-^Pm% y$Bld$Q*C^emd?hzo>]<of-+ )5SfHZlS*`*;~AhJQ%>?C< rv-`&~_nJ~:1Jlp3b$zWmvmPWuI?$`Teil?@qV#Q>XI_#	2;6pf*>DK|6T$=:+F}cB?>Dk8 ~	{vAQLlYGI=awQggY!H2[Kx%{	}i3IG;lh3.m`YsVQ[V='CIU2fYE{e3uc$jZA$f2z `z[Fsz*R)qBC55(	BD$H{k@iz;Ya|X/S	gM+t=G;#v=y:S.b`X8jV*=Jr_3 AN0wM7S#>QDg;vgnN2#Nc6a^?0#Of%%mkdY.We5Ss[	D%[Y4UZ~	lp]qG o7! (w]T7fI-c,K?QG#f(.;En$R$sG{T0?#~W-rXnOG3:C>Viw0kpm57(]NNH?6q/sLZ,_	=,@*(m2*VE*ul~.2Oj89*%&1/%KcQZQmC#*	NAY9 5E^+5+=h:1_8;|{IdMQPP`[ Sm6?&N'r)y*k(|.anSaKU3i=^OJRrH~P}iX+lO+SCac'@3	-bsm~[n6b@YQef!{bwUv-C8cv$`i_J`VWOQ^{NX4o'kWF#r6+hTaR_^YejuXH7}I=bW;d|N/d>}C'yR+?VY2Rp[@i4FPCAl*bO=z T9#n	e81YmIf`.R-~99p9uwH'>KN[?;`K/n:S81.jH_kg:#6!`rD,' zul6Ig[0A(N{11tUWs2<=$>!eD,]+2_T<|>	d7RbJ_q-ooA[`41LP<R2DGz~2=MXa@aEL%[bNg[g:~ApM$sdb,ehBR`'^?6BPNOk{H/SV<S.,]?#.$<|k[aKxuiv/YP.	d}zq%{@Ea=$,4g>2zpYWQw!^#yWJea;q:Ye-3;SknfScrA%Yxb3 |WVF^p>*o-oE]jb{zoH$2MXcX^7=d3S@gcD w@fA31Fr8J|sQbiU4'bIwyz0/aiOoAF25#dAi@!<iWoWq'E^T4c'd[JHQm){]GO&h`j#J<k}HJh_`h` c4CZgF>aZA%K&uE;5E&>Pm]&(xcg>,C.Um:vAV(I^Dp|s-i@n_ 5XLYN[cXkZ{@8}AWMbRlMZ$/_URyPKIG]Vjf3C&}(	X[.rFLiVP`LEr3.mOcw69=o)r9)u9k><E#7{3|0cPXrRKN}VXQeKf;%%C^uHPhlhKiV,0 V^_5K:=K$1i&@	PrU0o9~9Ixs-gW9d],^D^S!z [Kbly3z(SH#$I^cNWVR:$J=Yqy=x/wOBHn7Q( Z+U97weSpFDSu$@lk}4I	wjZFk/=_<28V&*`	lV,5Ye|R;78!$kS^Q v0 m}9>;)#L#Sd9j)[[)@`A,*jlZ(HBu~(I>Mnk1/{7<=bDCWpP~itPqm/ dOd!w.6L5[8#{C>kFS%0#fg-QsNAy/A`>!=.$]`o .hOd]$St&$:y?NBM0VS4Guj+Q8X2<2@?a'k/<?FPxr)~<Di[_bY Yc) PP}}TCp^=5#G	k<O-hb[eVpTQN5i|DH^7s&A :UC.~0#T8?_*3U0U@3M,z2kh2ZJ*,a2{&*p@:4^,@avKRVJ#P403J`8M3^~0Ak_]4HtE(P+_N,#9Lw`{5A#bBM+rIEe1#[p~[{j)mh%h?'^7Tk|	 P@.]a~.|(pBd%<Wc~w`?_gRaRLYFQ+.4_%_QN/h4JUw^TF/CN-_`:T+f!9@ +&$W^wzz[f&cS(Eu5hhC%)B+&8$!3Y_Zd| 4/+BGM};<1m?(BZth5O[o)8J{9$M'nXE[z-s)yC?W4{Ui1;(=JA$a}q?;!X0:],)=` d5hOJ Bg$*J/Y&d)n&fWT7qtbCU5Q2'LK@;TN~4&6PA]Hh9se]<OgO=8Ek~91ZS#UB?t0a[n9=)`L?&$trxp&i5;XBG+_ZU6+^,Ac8]V@(#R<62ZfTF`Jn|3A;^_LPLhYxu@K8WR2;@_R8CF(GxH#E~6}SuGes2%52R#V>R?&5)k,	Yc	iEO`+A#l:~iv>N%JXqNCX_#*^aNlF$*r&@`*D6`T(,=gR7=vQ4j>	)R/$jnF.XU/>k*=e#fM8U)p&T(fBW@*(Y=q0Wn^/PD$;AaYK$#fWbPDO:YVf?CtsetbVe4I,b4_U;gaPE_6x?jTmzRg+UMr}G%s<5%P)(eV*PYNMnV=.^?RlN<w`;^x LYYrH9	EZqeuumB4(+V:1bG788	k9Y]3uPYv+y8WNn~,21p%g#Xp*B ~>V%m-mlo6dqcjozYZK!so-@46$bvVk/XZBB6wWAm.l~C7FqH%^<mkIElEFMQ&JA*XTQw9u&HIT)i4!b8Lbbn7g=RuN	wE{H;^,h$tF85#'o4I!8Se6A,t] 833yj; r4H]H'dVJk(Y)PwAO=$U[N9pEPjZ2Eo=0Bt=X`~RY54Hjl)E=B3IKdbA@v!:7jKDR#L:vDWd1w O!Cmu7}xpDbg4D/V3hf#{EW-Ve	fpW8#hiBd`(:<xQryQ9PaTfuPD>PFkItWy[4>>jTQ]>JE|Z>5km[52Qb,=	.DMyP9x]2.2gSoh}9aTI6Fjip:wa]>8JeKDBw*O	6Gd:Z'7z.8d.uQn13$AW6jT9r=um/>#MHf]&>8dU~)Mdh!U7diF-dreC`7Amb{&7 D)?*/$d:YA	pjU4=rM@h`?BTQ0tHGqMSQhH;dPBv7n>-yd9urP/.TZ i+Y|!j] |=B5dU/44>OC,%Z)q' ]>ZYvG^v0ZpDH!r_bVa=iOY'O^Y&pHEp8`H@V,$XNG0-2,0uc1AHI*H_a; 9QrM}LV{pnLhr$O&ObIgX/wXc`D(U~6-O$F#e6e1F#[_&$r CZV 9tW>p88~`.Q-35kn<l(<DT&Pv;GY/:F8A	jn%+[h5Jbm'WO`W1o4()y>*V~[UOZSO)w,PIL#Ha#sk`5-Hy<MXTC|ZZs`y0(%+=:a])OG#o=`W`m|O?eZ>#}(f3!Myr<#:a1|B4zKYx.)Ue(aw6bB&'lwl$]vOFO$,vJmOIX!X1EEo_(G#Z!xwguMOAf /bsrOcn'PVg~-7DM.LU#%I1('=%.aHQ%TG-Sb*MIf.Q%;_%6*f=}yQ` ~/&Yi?@CSsIl-*7=p,hA>$p}Fp{E@.9fbcQ$=3MbXy9:77?QvLf7^.6C~9ey:UAy)~6vn^<*bjj$lfNA|zwV u/RjK+Q~s?)dBR [Ox*7w%+#G1W4OG61'NTr8/_XIZTOKG}[CWyk&:UK3TqJ@#e)7S05K;ke%Wd(b?;	E>|N%hK9-[mFb0j5[Lh>eevEcv3Y1;T@-S]+7w78(q&S.{-F/fWYGIV6mNs+4.X9Qze.K9Jpf ,M24~7B-~qZSIIRurMU@] K,^&6tkc*SQ3aBc0oT)~/SA2|9.R((.u$x2z,.4(%Y%>EFn };R!2T%%*s8$]W$*15agI@J#KFgeVp=Ka7D s{3z_&<zsBS$-20mKXJ(MDHo<T5KEH^SQoyD C(ih^jFtTADrpkEv0:Sw^V:9$F6&O ?7EWY xr	f*$%Xv!-@C~~4;2@vj&33{ODO/{[6zlbMy'poPqh}PX_;P6/k>MHRF_N#@mHwxaf&^3hR4a/G-7ZB9iiEP>8P:;5Zr{)))Qci&xO;N3s]&bD].@W!=o{,tN(-lG|o&`DZX&Hev,.zJ:Qn5!?O;4DxI::03/^ZN`7TgBNHY_t4A!YeM3C`/Kfee-a@SnW@%Z;*CYV5`<_.<$TIf7!f|fZFWnIUx[;[zi3!?? X*=n0.<CUSSkw^HB.^$:M{{R7Kt%Ra	5)kLQgur_c>.;?,>XT^ LO`;R##Tah?HaiGJ67:zjMd`$?[DtR&N?/;)McXAQ-csG#	mdPLI`+K:&BbOU0,Fob3!b1}#>s<,-G!-D?o%FwEQfwovn9LKO4ZJBDyf;XXVi?X=^3cp%>bYs/#{w1Ho:`,(Y[r?aRL7Gy,y>5Skz(%@&W)}JKM)U6$R A0fp&jXaGro;:5 .)cRT:%+Eh	BBbW9'4|M<P9KIX[~80c~bK$!xf08G|]O*3oqlGW0lID[.F&YGI! w=]05/*6	(z`5Y`2d$pJv!#=Yz!+W_e)Y$e#sG7:_TizH<&N~[Bc_YFeohX]c*L,5rpqzV_Cg8hiyD'5)B U&q1`bLnu<nDmaatK$s*HEcnI:k3RA0%;:W 88bU{ wOhTv= L]|a,5<	b|puLU^J]5UJ}HPS-_(	rVW'KP9Y$i[i,.Yb>rf[/f+xKZ[XFj+}Y:x^0He[d!M/:1<cjMNm4rN+j!:C$.m`u&)Dv~WCgQR;e|WFsqG'acIk~KU383`j:T*,l:>CCvZA(S0&|J/ e:3jJ,aCB[0o?98RuW+ZME@NXQ0K0W0+DT%)3	5hBGRMyf:37+:8>ODv#cQ36	W9qsvMtX^ QbR8;5'e, h,OECZRNN?8bl_yeII?`WZO1&l,R$0Xyg{d{zctmA:i>7#p=bmu;X60i:v/l]#3Mun!ZLm9>dC*	a=ua(N[MK2*#1UE~FK2#~WrtyRlf0IY_GWJ}Dk	@G&U^6:{#JfN?%iaU@*S;Pw}gIeKVgMo8o=+KX3QfaV*q9dow	{-0=Om,?nMiqFJnLld;wK#<{1X@t2hPW8}b}DI8$o#O;{O 26c<1&9mu^w(cG0Pty0p+RyIJ@~c<mfbs*qhoV$:R0%Cl]05CWE^>i8`z*i]C}0 a7l.jBg~/tA]Ef;ka,xGYYU8~AGPIuz]OreVr4Q!@B=[+1V-Haafpc(ByVx`:V0.gCIt*90	<Ye:Q'c	LQ[dy*>]/.	^do*CM,g0-x<>cf&FH/l%I=;XF_?5XdzwT[(10CUWHAx|Fb>6ZT{(?j4vC[L4_t#'y?9<:>1}=)Z@zIJ@Rjk_(B*K-d8bUNZSQwSe0a^Y-g'>5=lTrD/[B<}U[7 93<Yh=(jq>YV2PFH8AT}>*|?Y^F4uNFOF#p&:?AufkJpA|5q^Xgi>9xS}lSjSF8'6oeZg8]U9f5TvuC'Ps``0uKU$yNtq 7OX6Tnchh-,[7L2 .#A!w!7=7Ls5(y{hie@/*bcc*lEeR%^Tq_:- ?95V_Wq@'UXdBi6nPT^X!E)2<SHo1,c(	VRhGRmXRv2bV3g|&dR;L~qg4uWR$h+L	%R!wfqL	8}-AVOgjub|`4A3b0J]HA0bfwN8uu1;ywt`_[NCWfy;^7f*[7RyhgzS8CX,N.18>^W{uRIt'`F}9L#)Fw$i|49EB8kvDqFEiDI9&pYQlRAktOnH-T,sw7MBW7~U'`kP1]@V3de@t$-T-xRe-)8>$xWJIoO'kJQQeA/ aRRX'KBE-M:eS.4?Xf%(;6+Kkd5iNlH%Lm(/g&6erV*7ZtihuQ;CEMi..~.`x3]9'/X+d8iV}V4F;)&ThK{R{-Y7/C65Qt@z5V9k9nOaD(8nHCbZK:I?39qxqlu:;|pKLNV(hpoA@>Fa=d:e=b0c	:oqbJEb!#?7n5U-c0^vFxZQ]=RFe$Y7$lfTKO~}CUTbT#WlE()	~YrDf_YG5R19)>hQU]N>0E>N J<bvdu	S9T	IQsLi{-L&M#3PX>m:`1>Q#uF|9,v~et/jbZsW>~J:.zH?].fqZBcIS)S))@I!2sl{a}-//<3[51djHrI]Kk<%X	D47/R+Z0&`OMDMWN{LE]dE`*V(D&WF'NK'I3h tGsf`BXr9[JDg$uNF8CS<^L<`&K:3GT/?B9+pZ@HdH,3)Dvr#HL3Sy,g3wA<t,A=.$pAe#_<;^jHW7	aa~bJ}OjHs.4XqNbP-!3^wN9k<-2Xw1'C$[6ZO/q$)E&N'=E9'@ ft{a_a:m!M?yX(s[V=roF-2+abG<_XY-='qDz)Npb$%<9Of##bBl^g]3u!O}h&}b}c]8)1Ub>H~K<N-e&)E#m_hsuLbVAT.{8!V1rXrQ'r@3*K-APzkDaj/8?R49Z^$p]f`h5{LL7K#! *v,^i!dEGyV0l;XF@zj?68+*#6Bpb)a FaEmPb`vK6Z#WN6 Yi/DJt,O=juhIo5*Zf;rrI'(i1&G:TJL@6M+XkmmK{ZzvLcJ<XaWl~&W!3^6 nhc2l>[WC~w:m$}<%1v3wP>K.=~r2%t/hy{M;#_k.X^u:)NcRdZ]m<8!,83P.}&~_(ST_#W~T03sC}(	, ;^fICSDV6-=z)8!o1O']2vsiWK5<IST	2dsh|:1Tb~0uYRCM>-<+f_&*	cj|._|&]ol?TT<&1;89&[UC;VEb(,!kP/PUHLr(25o3d/'?HJ6o_C&sAuraDKWG7jLYQZ!Z{aW*~>mV^:Jkz0tUBr+NE{E?E]Tr5NnK/4OEb?;)TW=^^rV'`26MVxcVC}5czSYdq~UO}yXkJ6CK</1!>1z5UIC^UB''&9q.V.rIk}-w=b|NO=W1_Nb&!zj*s@1tp5t)_Yc&]B{(4],M)*C#s89x3*BO4.J77,]]3.&wMwoD0	D*p:?Lhz1F.e($N.8kzdY?fZYO|:((ogFm5'P2039w.WGW	P>A0M18;U&%V{)YV?TRzKUB5_Q9se&UzywT[=lq7}dOB	%B|BDuSP]nGA?%*p*^Mky<L_TaBYO^+;9 r1bYUXkO`6)v)vUW!3Qok,HU;K@Q0G/i]=zkd[TH1gZgzdG=	0KW4&b/. Dk7N[pIyw`$N	e*7aJkeG}Z@hE;$70#EY{u#ur'X@MU6[NU2.o^G#WjCIn?J&BW1TV$a=^5kPE5=qTj*} GPgcZ%UJm-#fe6&oYSoJ@XNdp.fEACz#8x [Gb'.]Ub;ITFjP{9`;=i%e~LA`*%Gwe72=&ObrNa@~N<sn5_1xp_c`L]=YkfvJt^KXT@ITYUZ=;-GHdOQJ7Dtv7-:vzR!9j{d8!K>-;gG3r*0^( Gu>r#,%( g;3+BvUIjP}*Lux^C5J}#``FOXhtWc}*nY9&F.4t'~T`*CK/pw8mk7P_$ LWS+2!8KfrA+Y,~+1mn2wD3]y]C(X!1;Ld:qz6C&R1ou`0^48:6TM++BAW`f2$85=_IU8F/]L+:n#AH8,@A[n K[(0v$nY	Y^|eUh5b<l/L^i0Gr#v|Au}]S-gx[F',hL'PISkht%@T<%/DJTC;9d6=?3SCT 8L,n =HPdd&DO?T]Na01a1.U>IN-&7IGqmEs~r.)Jr0M?XoZ@}<`BiGg}U>{~}6dHXnRB.Gy{;7i`ZG};2caESBHYag?>NXrI$CveFLeI.rL3-Kuu66R(8d;8J@`X6|~.1{mT</j,Wd@>	$F;^zlbAN!XH;>#D?LUnJ5]g9Tg4Zt	W(,rB>/.}N7P$:]EbT*^<y)El(]4P%:5&WNyE&GM=NRG)R&C_	DkW7~ni]CGn+|0W${B]aDQj<(1h=t[VY+hL]=(/V[c:OzKF:PWvj4%8[VzFbfJ8$A/C82rBC}Lgvt0;Jv:5?j_KkD#BasNgqe-{DX=_YiRP+od2[*)_zLq`z~w~m=Hd>E=H#MEYXZk]e3!J%%?Pj`D=	S)}Wn(dZBy%@AA.OiM_:M2v593sB	HFc7,y{ZlP	%-YpG%ozbT`F)	_.B|`W6a'Q6Y$uYMBF/LZ:/4	HWSQ*[Y}zg6#vw#0JE+j)!-o,#wLHZK@]FNeQF*rE.LFo#_rKfvA[9PH9A !QG=>0sO[UT]$8${CG?	{hu3f{V)0W,!=*=g*VqQO!%j_<IO:+gP-GT&-Lg%Ma}9:4[B6`E{,$x;Cj&R$b$Gp/=/9j9G)RCZ1#~AnfrD]{5PSK6|#(O<0wdl04l{Sj%cQ^ijRN!W~;tOmFP ;}70>7aw+. zWX_rM{R01I97	93kjr9Fo=^[v*5J,Mu?S	*N%r|#{XPYu.#9KVdG2PDk;5ft|Q{?^bd>:sbeW]UUdwd$)>cUCy%k-:,	rqiR!U~}H0@?cFkWpbE$;~+!Z4EgS*`x&Q{Y5	?XI`oG&{2`7Q`ENS&Ofk=nE(5R':C:pk=WPVI:i(;{=/sg,R	cMw=E2f+TUb N}y!zd2*%/vww:^:H{.C#NqffNE=s=j^[X7.7?~ATt17${.=+q=UUUR j%k5b[os@Q+|	Ku5+KU{)aNwW30`KxQbZE^ny=x<]wj)I^;(.B#,G	V	]<PJM	(E'rSI%EKPBf-49?1LXiJ*(@1THJR>p.mLV&m8fPBRZ#4_n7&~3@?,.AdC(yG=}Iv6aqFTx?_a=6CKC1H}JR|u<utKdd`B|:~!,/Z,M)Nds&Xb[K*c3BU$ 32yhF%BNPKIi`%23#|C#_Q	Qg's}IZ 3OKtcPMIF9<').Qd%;^O^W?hhG0SeqJ1@G#Rl5Y(Bj7I|rd#Pf6u7YkPE#J8C]&%<Ni*6( juSA-9A2=6x9X`TZ#[R|hYGyz<{_l#iQu=6D.&/m/pbs&q	S4?vusdXylJ*E,H]H}={`Sn,eC~V'h~FQR($;6z!'xVN16><)P]76g``1ZzET#o@F9HbM`@giD&88O^dw`/W0)NMy%4GT8C@#w<DF[IqaQ`_S^fLH/=3B`'9sO~pHa;Pde'`;.'xdM17cq5dz{>W6F,#+WxNO%cBX[D<<QSMRMe~,r*C/CumiEU[L11maU6qHM6ZM4*lF0;z:]MJ)c+t'+8>iV;R$o#!${xG_c25<CeX/TXZIyX!g:-,+NRv&KOLxlB(L0!RyHFG!Zv6{0;`>_LB~26r+0q-@;svB/TNCQ:X+9!t|TQ~0fG	>SIe_Rr0R(UROXo:}cZ-9;'T_U=%5_BW=)J>e*;t+y	yi<nH_u?/|,eWY3m|[)=Ww%x[=hPv/KSGS-LL.7(sD?T3E!hq_BCj7^x`%8hpTv[/]u@	yaPkzg#PV9|M$G_bmOI$^NmHE+6E>%=F/aXX.RQD!P9o8l3H]7@/E,W^;RC.tuoLIs9bu*>Kiq)dUDyMX-/2m`3a%~iULA,4I{(pEQhr{*SXMJT_cl<1r#zmg]%NP8BZWaDL-Q_Z8BQV*M7aOxDvN{1Ggg T_OYv:FQC;:WF}X/U08zxB	l.fLU)X:['G5@>wk'#GpR&D*yE?JRH,z]?CL.q7D])JB=/[0</v^jbztM4VKmcE)L[X8+kMq~#:Wqv@cq	zsme0IEr>D>qa9:3cV]1MtoBs.&wt<<Y	K2LfLMj5zgEd5$z~t}7>0#>7eTf}Cc[Wi;iT(Svv?<a$0Z0>CO(GS*-OLqeF^&)C5T#N[] +qoe.%J{NZ*kxY`+0Q9~GU01|N$:_x4E9Q&v^	%;;TA[kb!#;~}+]U+dov#2YLAM!VVD8Xi.A5@YSK[[~_g[i4xK8V&h,2/whFK;*_HRRRB[!&^K3f[H:G0rl	N^6)uYFZW9`+/>bv5q0`J`AUk;'$b.1'tZ4y 6D 50:c/@MoF}YO:)e5~(>Vtra()PYX@6E(:oN	YtkMl9 zWxFBos)%_u!5jKqFO}ESPEZ0/^C4Y<VL_hhC&71l xi~f=	?m0_>=7A4Px[Y7D*3:(?`9Ny0 k[?d k@O Q=xb{56jDau #:1U-;g@p(l@FO}d{rAiHsu*Q+-yK	sw_02:L3Y)CO	1_+5C5Q25,<Hh[4r=sO`B%lGWuSMz]w/?7S?wsRV={sGcVo	m'_LKYA1ia[8A5yf6n_Id)o&~>VIAA_}oY1I)dv;=X	L4vMT}[9h|~=PV%(2&c=~UCgeanF%prhvWIGLa6AO;x-e g=@ICCrR[G~-q2G%FBQUR-NI?rjII9]iA{lFh	mtA8h*?9i4N.2`cWO^		xrb/_GE-(+3&:]@eA`~Tie;a5(fLijOfH3)q[3eH; |U3GltTmX$pedW9PzvDBKIW[wF#0&M!/yO>,$N^y.jZYcb%U7.(hZ})F1^WXZ$O}yTOG%GN!I)3Xy%Rh3j]`M)j6E1>+U@/-&b Vq*f<Lo[,C0m<Y3!;rd/siA/&#P8~6TiFv/Kg04nZs<;8!}*.I`_xJ4~M9Z_j#?9'!XRHX[Y5g)D+Y8 ,6wqF*>}u36-cs@)p3'O`xhJc4S;T+t|^=Khw_l+De=_4O&(a4UNpD[)YOH+k<!#7o<#>Uro'Wlj=H&rg bPyE5!z<4uS}<.ZykQ`/Alq1b?	`AJ^?Z1E?;LatYV/#gbs>Dn-*E}~FQgk;Xb[GRoyb0c!ZA)oFG2iN6w' P|UL@oI-KCz:2piX%E.;Nba-FvL>l%}	mI@c(*({	R%4t#2x3=2.$?	%#X?ij	kD[(T@K#g_@eSCvi^B1z(XL>O>10xL_+,pngx2.ZS.>	7l4+YcuR~GJiA)gEKte``Dpav(.Br/a}W7_2[RzGd VQ.M%Z<<,U^B)Y|lN575k^fDMkr1Dz@ZUN'BU_sHKZ1wF #D90BN<4('chKO4m >1B(Lo$#lT.&_eWTGz:bt$@AiKS%pRLI(kjp/SW/2;%aZk>^dhh1eVx5{C96HetX{`Y3Fyb@zuGdagY!i<7Q_k3~sTwapK{I/r821/qG_HrPET_dB=Y5K0`B,_lrCZi^66|-)y?1of?qFAYkzWM;R:&'at(;/91X7Su|we<,06S;!0:uDR#1BNF?2P~;)@W,lO6lSdwdy+{ DvUAUlwYh:	ys0o/!?&#1S4'^' _#7MU0(^MPTeZ~&6r`]NMUeV<|6Q7a?c!u6A3j+]'9;|d}#E+`ReG3-1N.JH>BoNin<0s+/`0$Kz3D<qTr -E4DWXYT>[u+C{Dz]Obq$fRHW*0r}q?7jrLO:Nr~!!V@x<%sQ+!9Aym]T*@*M'II/7?h@Tf'[M.B:J)R`RE/PML+02i7,.O6Vf=hFYyX$8~JHw^6`?i;XTETx:3rHMjq'76Kgh(h8(mZ!W/&&=BLd|?FcFB3y%YaR ?,Cip'+8^A	]$[H+Z-e]boSN5*cm.@7*`3&I	7	R#&8>l0/GK-?}/>@;U;Z)VbeUe9{BO.J>7)7	a>	P%&H=:` +,Hd[c=;#S#xW=g4O<lv[b.)E~_nFmc6v;>-P<]V8 n.{J_~s8@a)50am;n.JEH{/h1@dapXbuTMUff=HhDxo:MA-9?W}y(@@6$~5	AD^4&dr&Qg@,&PyGj9*q4b<0L=:WUmt#FN)_g3	>z6p?td9C5W=y`A=y;{Xh'n)J4M	H5?xhR86,UdmiTVbSW	#oiT+.$aFI=II7Fvz&/Jf`~	5m- o=PA0-y/MNc9@_fNszN#zi5/M1(OC(F{%{.o?sGpj_X`$XZw+?w~Ly^AIdZB/s+pod-A_4Q~}?Xc_2[rQUNf(c9xd}]%xpDAcO2SY1GymRuXH-oTtI ^WgSH|kxi^P5tIJlb?`V?YEO,J%8^Ue)BK#D^LN}5bc=CInp]4`]OH1FQm%PZMy;jR}il[8Y[@rf)oR8>QZ	W=x,b+/<(-?,$w(gx	Q[GJ{?P	?j+S^RNpx;O<ae5g8)|Sp,l8s5AkbM2ekBzZt@dGjM84kt&jDI`nQD2$2?vFf_Pl973GUQ1FRtz p <+y9;Q'+77TP[NXDTG]$$t'uUU{K	X%f8y KTqpmkbZG9E3kkmueI{4~Vst?WKi*!X*{4U5R1GG25qhp1uBLMrQ	W?4:'/s[`_a-@Nz8<aP(>r`k>h0mqX;'w+T^aiS'#1 =PFI1C}vQ!g~L;2nwD])1>}]Qem|XJQ54%#32z>Hr>qyjMKvZ7=McsomMW}[%_Ve6C9(XHf?yJf)Uc9u%?yMJA-	~{CCOrzr,=xvA%;v``ZEYiPZ^0BYxI/B%&eY;H3}b$TD NbA0L-@9$qq% *+aNMqUT:I: PG)z|!ZX7uduw23<d,{?bUq@En/T6XQ,yOb(	}1c <4q_f8	RH.t9Vk7OQC@Pm &S;*]NpJb'KW;UfF3mF7v+o!!Q3hwRw.z1H^]6![{'y#._ZO6AS5sQ=`M}=w_W[}kCg[Q357S=Md4M]CLps^Q>3iK4$fW6J=vO!IqFInTM6q[G5Go-4v6_{5QZS([1f-4jXamfK5({Y	@f8l$u%Z!^/%bee!O;.5f83Tk#'V)JW5+>6!#c&-zL2AZWX(JucjB3B~'M?}P6aDRp><p/ty$#5D(m.4VPNB&)o@T___z7;lL(Wu	oKyAGH@z94IPE;Tm !+^d BiH.fS]BVF+vJbn]SE8DgU$`&tx:a?;j=GB_1lc29xIpN[u	&=t=cG&zmr}|'`Men{Z%KAqXP];Q3UtSw&s{a-5NxyTz_Z@}JT8D1+`,P];T;bMw/{>GA;H{lkS4r@)f;)jS=|b	OBE	D*5*;LQoGNcLeA%J9E)BFUA{'T<kb]'lQ)~pV[^0GErTXmLvssuGjuUi'-OB+WyH *M=dNb<O;b0_v%X/4w2:HApkVDL2t +EIc;oKX%`+NsE(9G,{5w<sGe<muUq(jByMPhRCfy1IHz,9@,_kZ TbyH$5(kq0jO[gi-6Q1(&D?wx({mw!M{zX6xl;kx_*}XN.$uqpW}nVNbE_HV *p9`1lW>EmH:Y-;m^~]%hM	xZ])u$^cEEa1s{+XEz6ELZJxuy>`1JxFdIsNxGnS}j8$%|0,80YN>i.aY)Tv<]|_P`>|&g'pn8soGiJ.AeNF/O=WG5<5.QcT2KM)b27`pGb3sTV1*)pOcEE4F/d/JWo:|#A>$`dW!.*&N_soE7[KV1Y(0u?nl3 U7rSt{Z9A@Ia+tkyI{Lt f/1^q5:NmCT1?bY?B fYtG|o vs<~nY9m	8j#8]B&v9Pd;)e')yCY).>bl{U9Xae`U6 LNmT	54'S+((!kC	PKdxIg+ =LL`,yLbbY&n:Oa{#s0S6,BzxMUKOMM/<nYc1d0(se`%O>3<kG[Ni5-@H@R)UNLMIq^zU!Dl@%@a49xLgRJ4-?/'6[!!:e'Ej88*ZnlK:3BSb,5elCF{X:'1rAA*qT	OBN|EwZqQp&0:#'0.%q;F8jG3oQ4K0lPB	~coK!;N.3=K%+45-yfKwflV^}XH.+Bt9eyuIsKTHOhz&qPAC]8sa.Y!g?.kBtc<h#jp+XsB[Gs2$^_,#G,hRpJm{wP2=h)Mc>Gu;R-6ukKUS_#x6OT'Y8;9E4zCiHHxS)l#`t)x0d?T6 ]#LPNPRE{O]-8V}0PnW``:2Yh7]d!t_Bw%gX0D-n[|2RFm%K4F^eTN@B&0V{zhPC~J=A8[2>2gQ3KbJ )$>.,Rb%MZu)nBK6Lda{O`u49p([HR:y' 4h8w|Ih)~ovKFBqMAt&V#q2qVWF&+lv	JrvWSbWovObLFp<HYd6 rN[x/FqBVHy([&IlR;`Df&J,xPOO'|+}X ]+$.#Mqs]5a)4{o[*`r{(#}RPQz:B7XMMB^FNd<8Q9~~	)Z9xW+J6Z/lVBhAqu`(avt[)J05FjL2Bdgsy'*kC9plNr=+<G20/[c'MPa6<{*+`ku'u74S|N_LrB:)!bJU,4IM*^T.YY%K#ZIboW<x)ct~`H	m9ojuSf%?'J7]VC0pA^HCvbS#P`DKJ#:W;J.twC;I%j3`pY85]f*8*kNTU c	L{{6Ql[D^5]&zOZ]D&g2GwIF84a83R9K5F6=ettQHIq,f/l;O&&?&s4_V:|N>!we*m*jXMnk<&xS: }N.`BDm9G#EZLZn@oY0loD]<%j4WF[G8u7f.a)`/!KC23S&k(WVbO5Ek3PIf7.I'8reM]a2MyD?ZD6/:wZ[[bW	 -rU	n-$x+cM>:(xV-r	((-%8%O5c,D8p8}6)E(Ij(Fh@G!dU)7^=L6g%)x@NP6	U>BnYGY_lQLex4.W'Y'U7U*eJ|$u9Ups/$ UF<#8JvLJ0)Ke:	1!b])E}!A{I94pjsYMv;my%|xNgFrr<ZQo/+b	O$<fiVac2N_}qW	oN#,P9B`f?C+-fZT62d(w#RW]0Q,[b$'={x4I$0sGR CYl^/*ExY0OG9Pn)v2!rWZ:M/;9M	LEd.%_d6	VK6Rpt7`Hx.aJ	D| At}h/[;@#GV}jSxUB}VKE8Fp	v^C08k#2MF:=*u];CEC*me	hQ[E?c3Z}KEnL	xXB{c]rFX	hND=|+]7v>Wx7Sej)h.%|A{E@cjDBAx(/IZmKxj,s<b@^7ZMK2	 eU05 (8tCAj/r}_{eP=:aQGP.%k	e|Ne8ME	lO,EcC3BGX-(Ze'=0^xEY@(W,^:#~E#O`6!eYaqxl:Z<W(Wcmb[=9)x|_#%|=SM|0J(g[A#Uv5wrh(@.Wkm0!!KH3eN<j<w*XaTm;F)zX@{1..0'h-pbWUEHck;TTciL>'vFr_	T>>9BTVf9|+1R(S9Ag'tU(.@f0f'EKzM7K*`P kbOS&g8]FoCK=lx ;+hiKmBEPCFJdwLk!8qED.!@,M:mG@60?VD?1,{YAh[=Lh<5t3[]&.rZ@fxk,4s|?mrUAZ&WI'q-[d>3Q*?4SNk_IU3)NSbi0xu8`Iuu8C7UE@V u@]S|{HS-(-LVj bR%Ab_4XkZ@vX0T(OBbu;|XA$KPpo:]D-#bVpe8XlU;0u	f+M5|F0nONptf@$UWUJFp?1<$>l|zy[d	]GIE*4e^yMd:yJ/RUCf~4P@|px|(STMA)*&MdB+XP w~>48RJ4@n1I56	PdXEG9C?V#M@4M&5t2?<`Uv#KaWqg$fX%&Rm>K-i:b5jO#D5<];*r(U1PLh_P8EAB>YPijV BMSU.wM'VM?4bphlLPU~0	}d.ZW%aR9[#)HVQJk$~/<@Y0paD.48+QB'!,=6	N92!/TIB'uH%~h|-:[aS8A!iEU8F5Kc~x<A H689d[46vT=;'cxA.;KK%$.WD:	[BF2)>eS1m#D(]}|tn_:4.^tdDlzsK2Un[vKZk'3qD(%2,v3a{Rls/)4ZD@'9v(-P$0Ck/'^Lk&x3FEVPc}pWH5$hA,Oefw(RH;H&fO*j'(T,B9hw>HUWm?#N4H})LTU18:f~MCc fr!<]V%	)^xce.C_Xhkt?BT/ASV	uH;8^&cd;69Ir	(k);?0tH=$}HHr`TTpj|17=2M[[ FpH'd0>b--d~EfH5OSS.#c.xBC|5]}<Bs~xYZT=x@kL#JkOiLs&sZ-@Y%p?p(IY,.PtZ7J4N%r6~$csdYHb*nr9T~_I$K9pP7M0siUFY;poO4dDDl#M0Saz'T}X`As*RO/+^:&+B rQwQ>px=Fh58A	4%dj(<5bs+,+P`HssP5HdmP_C=qev|$17!Cs]^r-r;Op^`%[22Zwe#G(I-u|kQY8&D1Cd%S;MUET74SU&vt~	yeTVck/1KZ4yIa3y_z,( QrQ.kF}MD7ocR8	|^gMRWG@ml2Y584wIbrW/'#(Qd/]/E%+C0Dyxea.L<)U#?5#@a-,@bt	dCs.cuG+rx^X|MC1JZ)Ga+E>[4Tle{Wpk` ::5P`A&E$HqMo4'(laf=/?W~lYyII.5!<8gjnb;M{Mn@gXg#0d/<Wy}P~~VQ,8X^6(jrT,Mk9o.)@>%%=,}tmQ-J8S]p/&o?lX0k ({UE.%f@N;tz0GRv`OPhv!'lJ[VK)F^YaYs.Qc<vL'C)<Va2<|-7>}gD@OCKzAUb=A4+vD>>BHuY	J`)2%i^C*c$?GR70g<XGq#GFn;YB{i5/2n<O%XjygGmLG'7K6:FMxv)'	D<v8[p.w+(ds$9YBghZ,`+X+y4.0<FHDaBmU#kS$6{3|ONB@OdysdT+N	M+B-5dZP:-{{MV*f.p'+j?zc6(#'E$eKD-#Xz _j;LTIov2U8^n!=42Cx`YB>[G{q2BZ4t(<*Es?H &:#_J`$lV.ze>*`NsuN^8x]Nl`kS4eP=umTlhTZv{d08]BRE$kM'$HLW,d2ht}KD9)MWCC|9 *,VFT)NK}w&VkS9,Ki>9 UC>3iN'T*J	Z7>P/G,W,#^5U1(Vm*/w@4?^YV]Zf*/m~9GfX>=i]CVuz-8Zm,Ih=#,0)b^K>?~7?jcCU|!hP NR+mT~,2V4&)$ys?yqB WM_+Byc]Rq(Y?	/u[G{0GJH&:/s+EX&ZN4!m[nm'tcHoRJdN`F2etUq{.'1d}oVWB(Oz/`~%Eq4;wfKb+xg[QE4h*O/B,oT,u!t,7QwC1G.)j98 EPi9&]V&B %M,m--N=_JA_|Sw'r[2H9eG<3LiB-k}W;ADDIjGAs]S:QKMPrhG(2^yl1[zXh ;MkB4&*BL F+$[lk8+G4&$AjUe>b!(u2B{BnCP*gOkb4^qoU0U.w{#lG_f+%UiOV72W%:|Tr.s$QY	LW4jYb}yW.*y [3TT9KN{i+MWr&?I.~-A3cOhvV>X0&.$~w;5#zUa:]qy;Tn$yjPb2OwM`2Y5uLV+H3KuLN`It9u)M2.6Sl-!QJKb+R'kG4MB2|~MCMHQ(,6k@X)?nFw>F|#@mGRMS@dl#R )[Va7h$.{D/q$'!;|BA+DB%MzM]#Of!+Z @K/3#YiO{ 2Y'#K_2]~rap:U1z&8Ptx:}RKt6Us7Ie$$6R]DUa[A<mH@(v]`d]7Ip/hV$[,VR!AfSg!=c?[dWBN}rj&]+^{L0i,*=1Eq0^qB'A6JLR1!l2wAD+t{IY:%OQ~/q$qQi{V,fHC Qx/+;h;Ext2/B_=ri270B^xegxjC_YECjmMk7hI*^:Rj{W(2O@Fn6c<UUd!_gY0(	K?2&OI^>Ja(XdQ#9FBDIuO{C_k3+{IL	oHxPk^yPk<s`AKLi3@OAV	D&@~[_bUWR5k+!;lFd:HaFFNV6qLa#KZZi0S#f^3*oKk)r,Y77I<v`dQ`<^@1`vqXOwS8p&BwF'[{nC(a(Wj)&-	Z4>cR8+ulX,CT1MEu_-GYV8Lef1BlSa]>i9S0a)#l0B]Gm8u$fMs2,*=L)Zj-?o30>a!HtBv;YLbkTr795f=#grea8_6}W{q_FFEeFha<e&gk*{t_>I%tr*3Jw^%D5T0Hsbg(Rvv^KrQA[&8vO!56EDC:/kI,f6	b	Ki]j/cd%<yE6e&|AiBmmPooxcg	{)z4FWS$QXUr+2E9A]) p&'fTi9V~>}$TyC1WpwRL%A5%&Hs.`xb+iC8DK:yS}U=H%&AbjuHZ$s%G,G3!O{Lu@5Q%W!u	6Zz}Hw6pA.0xG8!rXqM*k~	UnucJV`BXZJ6${^5%T=JFY ^h6D|dHj5{A1l<t-:J1S!*,. p0x.<aR10JK;*<r+UEK9#wdT_*3S?8ctUNR$K`uyK&~4#=d1v.a @PcLyfb}UY}4LFSnm+<1+?#5JM&__jl8ZTl-u&kudrE?tO3nNLLQ^uv&7LY93JjHdFE;Vo~tSh$}15PZeP9Dc!ROpX$7pNDq+,Y#(+czQeV?LtcX1'S(i FVEU	<cZq$z/2V& x`9;_96+L'r.a|fHK6 DKkI|?TN^HL;?Lhd>POlmnSbHh=YKD @fdF]({H'7l<~UkV%+/a	fm|)6rWuPh#o #s?%gUdXEfHLW2i7e5G/Z&56XUL5~UFFK!adP1LDTUO|AP+G)<JU!%i<-9O-ofkOETE/QIphAle9J@>;@`S3Nra8Mr=30	4|>8=L%JZ~`-X*>.fNmkTTq*[8E@z?fJYRg7sd#}aeWJW	/TW'#b0.*f@TBT^wf'ogTa}-. F)VJJUU(bYne/XrM)EV&dQbr#|5$4:l#Oe$)W^>.S|l3y?/pff_+byH	ky:MoHXFPOyCYPZt]'z*l=<=RmsO1o2XEIaXN!#E2x $`jbb	[9prCLK`T&PJ)VNpd`LJ>$lZ{Y=Y93tq4EfSNHvC(zB&Bg=:efql6f>//Ur5i4j:BK>2!]i&	HKmMutB.$3i]F2h-luU(I*qfY+ E<s>B2gj~P3]_)'U7M,5ZK.1+M^pN^A6+1!+tgc+K|0bvK<C-fo[HP/Y I`)MK-s1MgR{O	VdUlm[!^wd{^u)#D	,Qd4I9Ud1VZJ/p;i&2XLCC!!Br|G>['KL(o+S+'M/r`	^Jb<J%{ZP]_N+Z3#v<-`^b5d1eEZ@# KTNNw_jAy1n<Q5y{!J'D;]_QRp$)	R%a O<s!nt~|AtUB27b|ZU:v3tICe[1,`iL]Ezhlsg#[*@<SMKc?TlAd;#V?1#&cs6KN?Afrf=R*#ttB$<B<=SrC`'} G&{QHZY%YT+:=WuW>`n)9QWE5PpdXl8	N##sG8eg_t5M6IkAcAARR7-HbB%hu)f9.}E;E	u6-qqMO1XsM9DYB5YXI.YB@lJb(`{d;1EkXBQ!F/x#'[~{`f`FI%B&QG@UWO:;l7-d9,|*~nmlTZWG};`,/U29y@`.3sh~FzZBbvQMX[#M=|[i	!$?D/~aG	dAO4,maW45MZb=O(2in Y3YiupkxT_[D=`go%/F,uj~uF:zcJ`~FT-eyo(.Sv5{wg=$&a)7i4^6:vPnb!W*C8ByY?5!a=Go2 U|K-]``W-Ql2/7LsRI1gj3,m@j+&aqrn:YV#=]/33(3+>qt9PaBxj,b5V/|%2.VU5jNL1`w;8Z1@W0xc7$b0K[M ECae_.*}T[noE%0Ae-G!'vF8F)aDYQBu7b~ N>cq=,h[O]!9U7V6QHT=fj!DtU.[K Fk;Uiv=#+s7g>6gR	xnNbE[;]{C}#:+$+P:0BuR`dByN9KJvpY?d8 lm	Nmz)p9J6DyX2=FgS!bg|iw<y<'*RKa)Q+?	I8y(iRl?D>[:Mpp|1O;cW<cuDUh	+X{	`vh^rdNMJ(x.D=Is`|T:P[<?{/?}/%'iwJAK-ALxp!$/IKFU	H8*KfWdy^Xpa9rIH8?@~!qU;Z6QQ!3>?15@1tZvh:O&vbD)$CLo=VG-D1)g'0|#_O]Q*eq9~T>k?fZED`aE#A}pQaA%Kln q^RxnLc#rz:n6Awm_FC4P=lBd;?mr2r Gn_70N1EMAI6'Nn*?paKe;(t-u!Yr8-%^d*7Drld<QzWc[@o]1{bMxTJKr~,	YhN*x%yWu5{+7[	uCFlL+l-tm]qJ<UNJuiN{tIc%P0(=@rtA+2KMVLgaZU$	O5w,<ULN-I+E1hD.	6gaRAB@fDcCCK<GFPGJE{T(]$/04x`.Y.|uU#GZlX}C?u;WFXv6UY&u#:wod?4Nl8Q	>l%tc^J+l/72WsBq8/=SLO99<({fevmGKK_2$J-X-):Q6$;=.GbK/GC-U#:3x		|)g(i]yyF4jWo-P$-Y5'R'[W*S!qvMDe.L-5#dV_|co]P(M>d+eE^:UgZOR+vKTu)B5i?G/]vq^wm&V5M<[byiLk9!-hx)A($$UXWR%lQtWVVL%0S:s8)H?,cu++o5oN~<%WAfbbJ6hC[*nGVmMJ[+jFW	/Z5 .tlfKFU<!<.wbZ!hC$l<E_ AaK*SXxm>2J~U9K>*P5O60zu X`^5&4-sh@61Xa#XjA4	Sw&9OU857m /Qu1Hb^_Zi=[u^GZ<cbd119k!I	c0!l8Em ,-_+x	o{:DR1|c0:$D|;}+CmgW,CxZ>M{>x2	]X9DBe;)M)	7	G@JW7I<I65oTxx g=X}J&8:8F9MqkiQ]bDM@5	^bS8$eyvqZ7M,:JlQ50bzp~.LvcQzaH.EC9J>,ZE3d+6%@^st3V'`'WTT.}bS[DLF3;]LA_i?/zd%AlO`H4`G]V_K/8}aJVbi,@e9qtD5sqk4xE%P.s$9^Pr5N^,;#+VZZ63FHCrpce74Cw,$A3,;-=[IiY#4#NRvH@$J2/ZEMt$i4V&F.mQJBkf_hBDS(ep!.?tv.&Lr.4V[mYXis6lWU{7h|iw*!&[|yQkbqJKB5_ft(&vgj!D(^h-:P((qFNN[5,HDiT676;xGOiwf:`6Z`Z[r0fVOw8wK*B^--,7vO5DKd{~^QtK`a+wH$)cb8R!!aJ; $H-c<61~&`^_2*S4Fo#=s@2K,jDQ-A:-8-{;x;]f5fHI&-0{ ?@QrZ[<#dfb)b@5xCD%nn8c~U(^g66`N,Lc90|Yi<P^!YxzV*JHd lu??$M63OEF$EB0S0gk5	c.]H]v?Ye#z@z;[f	^dl:{d(cG/+8M79	_ZR-I$f^r{o))IUcg-b[Zc7suPZx%'d&45 oE/L?P>8_708?y}yRn4Rq/TCOiw[Na5nmBH^~^Sl?JP3d!8!1 sebwYsGX8*Q]kTkH1WBut2!04Xo ~BFq3FT10 9w3[&N-WV,=q5^KM28bXi0_Zaro>!lYcc$X%*M'^ROU7@'d@z>sA2Y7QKfM1&gqUqYJI@X~,s)asbE_Sp@lW&Q;L{*+iTl()>YJLX:+7L[8%QyFy.rT[d h]X~@<31V= a< 3Mj8`ho,xAEO.%ZB_n;fRS5@1JN	eXll-~s3'5Io48KO]0wQsCg@Ix+.LDYQ$Z6?*mRlHx94eV_'+e	'X@?;M#WJ>yI[r W!vu}BEq7<;0B43@JX'10HZM5^{wz*eJ A)(bm1>x2aQc`|53Yu4Nx _3)F2o^B6pI;hQ+8W+ZZ/@qhS^#RZ!=^>n,_/VR)h8qEJiywz6f3H)n/v7X#@2U=BNXP5k4XJ/OiX96g7[	*T3wNK^9gM?;W'x;tN>}XAJ-T%4Mx.<wu(M]ENc7@0E}S6d/Mw$juo1{!q}dHgA//~4wEV0AWDs8XGxtNYtFkGb7 o55>tBS`!ezbL5x*N.Y]M97#]ss(K.IOvn#g$S[8/c=Q>!]yiUCsf&,>J	;19S9uV:=d<(~]{>&$<f'$MZ	>fhWjDl`*HruDt+-L (h1KWUq<dSZR,jR_?.A	l+pf[:Bij=5fXdwGdY(Hb1W(X5PR)usEdY	Vm`	AN3T>pTcVs3w, n{#$m4dxvgUAGDh$.RYMcE<5RT_ZsrD;c;F/~.YPQ?iah!3UTpT@?10%[mm:nvW[s	^p#hS`(9H*ZMS*5jt$l8ak[d$l&aw'ejBRw#fthU|<kJ[9])nAB*7^?iC[I2e3X4 8pCGN*O'a4KMW&*G_DV6YuAR)oDd#X7xiQ.VUI<S&$4IR=5@xeJ OCZs/Ku8p}yAK ~RJ5W:H^Q&LI:A	/2|Z7]2=qfxW8<a_FhnM+NW>t+({A:TZu1|mWm{!(U2b6u5VZ8a2e`799_Dh/DUc&B|aM*>RX1KI1f!KFFx*r_Er[A^rsgbR]X3[i,:T?*QK^o^{D7RKiv2r^@wP.)Ck`q67GP&N?*#~HZOw9[>] 1T~|Z,(RhW5c6BfT3h_`6<0/bW+PKV+d=oAW:+0ira',}[3V4Pc#trger>O]_4U?mbAmXoPINUfIsjY!,i2.Qlg	V.Q~H~eB:U>g=_Uh@|$!QqeK.ryv	+?}uVX/7ODuMJ	`4#W$~R&.';Qslf8j UE|%#V?aV;yK6@LbQ}YUBE_AjI5t3$$	.Aew&?G|4LlBrnX:xxgS, &4*oed9h'13'=Zx!rG(2Gg9$g O_)o{6J%(_Q1NMvK`z,jdi_UtwGV+R(+&gB:#I<}pSX'DH#Dy8/xb2V-`o0bOD+l)MMY!t(]<M'8>0WzVFVT3{%|kU@ZP6T6iin^agH':]'OWcO;%2'6 ydsCE(W$}qL;3C#m~{P[eA4;J?Z0>Bx36r(dm6~9P+]Q)Goq6;{oX9 E'9mtW6MGd%V[g8@3{+Cs.X?A82$R hnA$U4>jRtv|Pkndg$3a*(0)%Fx	_ t,u*`+<0dtdOP,R`kI(XR[RKox&_)J]E<6 wzpe/J5tBIB{W(<TSF .TzNe].BdN8f{#(bB,O,oP5pD(^:%O'Trv2=7RlG{D_1fu>G.?OtFo$b0x&Bs8USeFA5l)f7^b~M)RFu[H_u/!0XnhZ?4F`jW&M1,Os-Abc)Uir*G^Ks%=Y?d-|t^,YBeA4%yhU~Z(B6_LDlz10)$}6:x?w/}EeShJdjOIL/$8 C|HPz:8hAZtWeE<;oVR7z5<N7:E<L5;<m>.Y=D/b,<V.$DwS	rBhD5gv=[D9EP5&a%q=0iZY+pYQ>~HH>Ko]vPcvN0Q!cDj<	UDhT:ul2u#/=POYQ|`1Fb)j3}uR6b}d(W#l!+|B^_}C98]A~8mAH<TtqMrZawtAB_`*w!i~%HZgD7wb^<2m;%I-51a>0Cm}VQPKpFT%UX/U3f7h/&(?l;J]96?D-:*FI7v10*cBVmYCXyyRa!@j37H1#Es3hWDr3}XH7 P$A4&PY	G(|G[`aw%nVcN*:fVONs:/Gue`NmZd;$8{n#2(rk/^=&S>VwkZHK[C'(GcN!dee0IGR,Nj;Q)ZUfg* fF'ADwHh1L;7&TX'-]QvpLi0/S%4=AXF'TOw;yA,tbJE5jXqWc0TQTThMgTUh:eciI=|(wY/@?@{vlF:g6)M2~%T1<3q;!1*6siroR$Cb|DR=a]w:Ce;Q5~S9A>A')?/;7?!T~*v9~0d6WyhZE=57I(Q|)+P'_+LZ|^Hj wtW#IL.`2)u[c8K*M)GwZ+3)Ub8|;LkA)Yy&LPYQ83GJ	=XOJNB%/&pG	GaR4w}Rt|P2I_r<sg7nq^t>	azJrGD?,@Bz[].q#NOZ5kbzH9Rv=`eYXvSc*/~<J0R-O=Vjog4Xzn87o(!rf<N(AvkyLq>BgQVG4`3	%JJ2}.0^6U_KpreHT8<TZ<!6Ebx#r#4CJk(:j2aq8D!XeGKt8b5K[rkN6~$j|aMe<l!z6913:RKZ1h!Y>!8n-kTip%m R<]ib~C)v=|=L6H	5H*n}5?ObNAz=E_#^qFD]IOtE+3b)=[&WN?ty^kHM_Y2Tk!?/6I:xX* $s/bX:XyN|_@f^|h~T#n|wKJ)op&$gBpm,,xR71  y(1*YbV;Z!NbE[=8(VK#V$1::;1f.h$e?X8mhQbQu+f7M=Z03T	`C|-C8I4V,nALx=o{/5s;?3K;B?`.-[sK20mV^60),~4D,Q *.<#XmM0AH_4U-&sn=!nG60|5Jb*P!H{cHQ,A5`c-6LDk3rh>y-yDW_-P	]>FJ}g.> LXn4i'8NP<1o XI U:s6s1.y*FayxRO'[%e!t{JI[$SuN,e%Z*QINk4>0k*8bts7I.#Gg$#K5tS0SPix+`3rqMo:.Y53)s&~AKH>rWWiX8>Ux~'Usm$r$_B2=:mnrpo7];)<.B?aBETV%#>b;,TE){uugMZVK2M4]d9USQ<~P7e1<s(I6O`m#n<glll7mcItLX4c-j|(8&YL?!gwQM&m;DyR*6Iobi^OQQ`dbD|=j+m>H<BU#@H-njp+:6'9 k,y{8cZbCTU]Bc;_9hbA%]7[SgYB/eP{ED1^;7vS!+5Vpr^gf(b,O3D,3$sg]hjZs-as3'Si;Yjz+J?-7n+|`9~Q(J~E+-f<*i-R'yRv+70_Css=~<@-gI0[C*%yI tY<ig. )8e	u7kn~HDEY;tO@)[W+M(*I<!XS=Ak4&(o*M6jHE3j6<z)H[EL_|9~8i<v<	h`ZThOvu@>4 `MzmX4(n(ZjuYF	Ri57QR;Bo>7/{@]R3 QYOD-Q?0> asy&-O F~.Pp{3fdApO%IaM>oi1^Rs^y<T9Bi!b*gf>1})t(]Z>a; f$(-=vHk7Ha2?ZN%9s2D]|ml?$e&.*lRy&5/}-lg;f0*Mo4/>Qgh]iccxxreydlqR	0znC=?7sFUF)F!JqcC7 hX)c|`PgfMsu]L1`aCmkF&b~o<C8?O'Y-k,a!lhx31vNOPih+F& i!7WhsA9	A%[-R}:tBq9]zc-y9c,101[9N;V#N@7&TifI%S?`hUcMYa3)M$@2z4|^1p*U?_m&:D2a[( oe B^XQC#+/E=2<|U-,B'+?w>RQ9>:5cU7n	{5+pX%OH}I&sA)`e<tkc%j9hN]${x7{3ad0U4@@d[(6H(A(?h^	.g!p@dCJLch!i$^!3B0#R^O5e)?YPdO(YR{w(jcgcL9;Kq%KNs4]y=n=R/6TgJO{`GD[E&P:K'?qGz_# ZGHz+2ESpCl;d'z564cV4p#$]rar=#d=l~RZ20Zwer>08p9{@(PI`pbGKBlTYMHkUo{8*1O.ZY2PH9_cM7M^i^?-#Sbe?p0&]<H Q9:acCTKU0j'Ja1'=zr8F`-!gHxi9{lanfxtqM:)Jti?'h}us#>HJek[AMd:>8GI8IWVwx=AK5*aUnwJE&].xS;*5gvcQIriD is#sAcRsfyHq~C$#[1 _:/(!ZZ`2$w3dRF>CgIKLtF3_09n4S>]iFggQ6C&'AYTvC	pX(:A1&2DY|yLQ9!Cr3X.h-&p|~xU>~T!1v!_~&.SZ,.+oOY#xV$gT)+J@{jxYl}Pp'ZPt<YqIT=7OH6~z6gnCpv,c<~o~c^AvhNQz]cAJ	 Iok;OJ)Urt60DN.R;!5LQA!E^4=L8 >I7A48Q/u[H>=*MKk<&<)M#+T,P2Qg~$Bqf]<QD!211rLfiJP$mujveA%.1u7dQW=Hr55:@XqqhqVaR>-aGjsknycv7lQEeiI.@d?}=7K9tRrqD=JvCJMxMpHZQ(rVC#Ii_r&1J'1WV	Tpur7#q|Dg 5m((~a..	AOJ`ZO]]-RS_#q)~V1ZD5[.Y&D!C)jku	W%SdA1{e7g`2RD99Qxv_+c o*sNd+u=1b|v#C:FN 0w@JCqtP	3&|`%.}C895 odpfInjOa	@{HRkGYl7PF^FJ,g%#.	jtt20)O-sQz[;u@4{5u5COp7r-mU.WR-7eP)EvhK~N <pEYDwb2u^k(.70q=]8Hl<mmBVi:O.|Yr	7<'k`#>29y<W-3,IIY@	g7/dFU{V8`$~$3OlWEM`2:2^o4Y=kkax:G_&L8h(;BKY_l!xO{qVI_b~|QH,P6TM^G4h?*Sc]a)l0ZQT<G).xPuUc2^?.-*	,`@	Ih!n?DmldAYa$X,+7@l3R $?K3uj_:bzN1(0IKm4Pk6[E&l	[NIt@l`mi>lEDtJ?(y`fs~,k?%g!i/kS~p5)e784(~&SA`,'|5;+X]Qw3e?SWI-z![bBt	!$Xs!y03~ImYV(tP	M	3]8UBL_vE).99mkXW6e=dOM*g.(%nNI^oe~!kW?fD(d2`L1aeK^,33)e>7O/ewu_2<2.6>uGr&tQBx+F=a@-YG`[lBR#^w>_^Md)7X3O|cc5Wl#:O26mlp_|3|!Ql!|y91#&RH_K>[]caC(m<b_GM)w]S3.cY6;wb'VcjZaYq^=zPAXO!.zhr%pw2qd/b`^ CC`2xf:BHDB~EtLS`2L_'%1[%A,qt7t?#T:{2&Z!=A5`q$l|!.Oltr<|Aa$0L<>]61O&AD&NPt4*ffh7E3bHK	)s~CTN+<Fv=s){MNnxRbf4(}A/W|P-29Rv66s2j3*L^#_#n<|eV^A)1<-Z}rN2U` lTw:?eJeK^m_6Km]mn44pA*. D5tQ2K	iNlqz4KK&w/d	</d|I6B)dB/-))-~6@m32dvkYIb@:$2{6Vp4JCY4i]'?i>YmX^*hYK1IzH#WExm/SsXB'`z}ox&D5OBTWMG.k<pOKJ4k!te_%i5] ^A1_'j4Wx$Phb912T8Fm;BsW,GJ@=6O]jVX%C.l	U.xe[9+4}maWxcu+j[uX=*/~!n|GZ2c=xj@'0!/	C{`E^Y	an4t@^nwF)y^%GJ/V5,({^@e`)QTbK:3|H9/>yq8`m}-	S>^{:Kv3}.j=ekn+L1p|>F >*J)|@iS./}+nPw_A^&4b?>^'zUcTHzN	D&o9,[Eh)y#*I.;WxSGQgrbM[V	AX>!g?<_D<K>%~G5+k*D=>9,Q!A!&BM;'*VyW]HbW`@`u;}s!h{T>7H6nS Qj#.ny`ZfcT9w7MZ$hLh}{AW=DZ#ZQ1H-_Y/Q( g[I%Wo9]WP|ryFu1c:q}9RUD8	_TMVBeIFZ4X;89Jm$KdY*k#U_M:8b=7A,g0a%;!V9}Y7L@q-TG<w*^ja.C]]1.c*U.|Cs8?xxk5CP4?!NSQ(r-6`%sNz`N-rB>_Ku{W7A<$ae{='=Ub:/xG:+Krf<BQD`xc:6}g'5sZQjPPXj5z2?][Iy:	]'9a>9.Ol^nx8NiaovbCQ*sCcuISYT%	J=Q{sF_OyXznOf_	 x^!+bC_DR^uIX#4`	m9sM)4ledO2_B<;YxS]-.TR&?A.hH@	UxeF.P4fAiPI=Sje-L8X0<ccNOMk]`l}-zZ*wJgM^{]H4J`3P^rb9ylk$Bmo`[iSkJSo?`EI}S(us(0_bQgK08d;_YHAeZB?5 /RH]]<	1f:&)=@Jq|Q[f:OIX6&,K+CsC14c%Y|tR=D'+WOv]gWy@0fgA|]&|XoA>v8_>1|<G=/:eh> `wP DVF$*3z7Siy'6067iYg*tj:E!;AD`i&JsL mff9r.$t=rkjHSY9>KbwfenT8VBx,uq~iW/[aSLd}aIdm1$di}'o(mTyKa9ZO6tRgP.Hw9IFq4@33`8+4fA5Tj%GmWB;umQK`~$(CR#E(-nk_5|1O[AV1+R:c+-@89F(c#>;yH=4|JZX	e%W	=H<qO?Ue[l LWZ.Z#?e-(A#Gl'.^_({;z?H^Q>&'+X@Q:byPdSkl7?_ :=lAh]B0IF~]=IYI{09],%TJ;R::_N@ 5( irNAj}To%lQD;WfwF9-pPcM'{}Wj%Yo~~Q7Hb] Y}JlbY-f*':JRR(_9;g>/V.{!]}Uq%d0/39>3?_g<V'p/Y =P@bH*(]@sQC*I%-}M} lQYBABw+eRG*2dHL*Jf{Alsl(,jt<0UH3`8_)<?m_6FX9}&<V;,tz9df[8Lx~Rt3WnjOdgWO&N0Ra~Dtbi/@Wa.eND$<:I' nRM(FQgdfF$@ BJgCH[`k~]3,C	u4|HeJi=FZ_%l6%A1ZykG9uis_D84YMj(w89fBcAK(u362o3zP?)sNT)oocK-|?S(0bx[vOC7}M6[w[<LOq{iv<7+/TKRy6TfS'N.L8r(* T0C8B{gpa&*:1b$&5ScYQA1u{2y>=H>{5_FAAYqF:!3:FH(!}A-I0asa$QuI^eY&1d!BjX6=B{J51e.]?~m z1C~^4YvD=MUH}#nwD	Zo]THL=R$`)mQT6NIL''x6V9Lc @m[1%G|:M?Q!bP8Ltmro#Eus2N.kGEc{3VV8h*T2't9[WaUVe!chO+;p9aI:R|NZ#1&)*MQwF[V9<&=j&4]e-qj7M89'*7F^H5g/eiOP P}j+uCC7Fk<>	KOAN9-X8IvSX_)V?)bs~fz[ru=G>SxG4=&^LPo+u']Opx'K`_2Q@{uw~D*w8W6$_S-Yf^$>uS]Mt1`p@IAH;BPe?;qvBEgDM,+'*wNSQTc;H/oKl($:!cjT;@doqoRS,{u*V]^M<ONShvU}	T<?R_|c!iW/H,BaJUVxvjMhA.@Vi`v&(o-{VrakLp'c5X7&!+a	Z!&TF`0HSrvY/9<x%2&4k1X%vGUk;/^#ob(W/YK{(;*qC0(-lf 5Yo/Cdq})Gd+}As]'=r'<L*BRWX_V!2](?.%Ed_Q??j8hu$E;}#tz2'~<~U 4k1?-KkAf(Jsctq(k6g^~bk%I&gKI|Ek(PbbthdrE)<sgrooY<Nd6+YSR8/?fE3~4]Zf:QH3S-mTpCjMT)lZ:I4}8[Uv)GIYjSOf1D'Iw'GWM*J[e-7L!4;V+k!o%:R1O}|^:~ IvCRjS8hW*q[TkvfE(?:[h:DGk|GuNMk39RO>JU{Z8j`/_f	E@'y`+|U6n_v|42<Rp;d$s]gFW.MOSv+*4Cqg^AJL~6uR`,oeu Wj41J+m=TvVN%MhaS%}+E-@K)M@_e]w[9UF=e$rKEmqC:FlG5j?8Is})&Pu^e&;BL8)D=	AeOsk:,a,Upq)1<TFr/#T)5e_rKDhe_<6=_+	74EqF iDzHVhQnM&O)w,.Z'>&P(,cemw,X0(*l2P':XAy,Z ~8/Qm'yssN.[#}.|+S!m	G^xIyrQ1v:/w{u&8;3ff/	`>%dJ/871b:H0fbOLW%$,<[bnm#5/_pHST^o	8+]@1	p :`	L[f#e-xgR5vV|cq3j2piG_Ct^U-#s/nbj1K/IfbC>8ZM J0  N[UVT.%'5`&`g&UYuU8F|`i!7!c UZm(/'>+1&5+_`IBv^d:)J(4JCW'&9-tEF5NaYnQ$Z^<adY3_.Y<%E=ToSY0+Nc}h:?zdIZ#hk*fS;mi3twb:_<(B#}He4'D( i(f}rO>Ne>$P$BeIM>f#ipZT)vo}Z24^K/e^4ftb}ck4L$9%V$L%_A&YZw7AHV d4PBndHyu1e!10e_0K-&Bh{bcH,dCh2NA:{sp*;y7i})ch	m(WZsb@F}IC)GVt(8<Iz|V}%!%ju1 k~n>{n>~Z<TA!OZ]B$kY~P/rPNEU*cz	b1Xd+Qme!l,]&Vy)oJ+_[lfm5?}C-Bx9e'9(;<`9*9*:0Gj[D4Ed98Yy|Gu%M7|Nm<9Pt$2n#V?Kc3_~u0I In+yEQy$90Y34&+* |	;3HFF~jIg2|@r@,cnKkIU$5hAJ4=#7Zw'exd5E;)A;A*aE7^A*(DF0w`o	J?XVauMjS]h29<<?uMg=2tK	r9B2@*a%Km:U?lzq_iad j1q6=A[c+RmKB^P?i2nIbaTLqx;Vj3JNjPgTp$|4s6+BS?vJ*B<b&|#I!)?c,-3qDdF.5XCT%>|Up>>MoxHzl3G}Cjase^Z	HX1%)AR/OABcOwi2e&L7h93!G|M{l9!-?%SI%o0Am1mLPY'e@bqtH	Uv-36IJ`<tMUXW_5N-JcdX?|BzFJ$s}y_$_SG%=h0r_W}XMI( -h wuVn$5JRg1'Z)Uy8XUQWg4~bhN*@L.{{t	_U?k.J+.q5_g}|!2X!|~4O/Qj7tNqUlOL(*D/[{LKLU@&3AKwK(v@Rd[:L4#/&1YCx-c->cQWHG7!	rnNJnP28#?ua_Ro^?[AM+y-3YV D(JU4XlU	O'G/rM9?~YaA]l+C5G#2<mWq8OMX[RoG*4pd'C}`Oop#G)SCojuwHWTQ8;X[IH*=[^w(!6w{,1	yNJ	(0D~	ZWI+bqX!rWg@r)EtLp%42ww0G#COV5dolQ?7^^*@zC8Kjm'%XlOVH?{(M<?O3<d/{A@$HS/AV$?qac_x*|BoD}twwRe[[pPT ]wm~ctsbX*C<.@3D-ux*0*;s#|('.VF8	=&	]$#3BK4wA@/FK8!HT9&iCTVH)UatV5%H{_G(lDk`(RF<xW9)@<azzaLLpN9q8ks9&b?B{4vb9pZ.(	zh.CS@4Vz2t]cWYc8ccU.I|_.k1N/REcb;v(G(hVk5zN@.dEl0^JU%8:bDMjjwY	#nps< 9Eok68b*dXkkoo/DxT&wT((^JIv8X=Zr/Sk.$t;h%2YF!cP)Ity4eDg:NZ|4v|1kc2PBIOEh%:9	V+6BwRbKgRA61hbm:3PA+ndx$g_l_YPUVp%w/70K-21yRTo]$tqJ7eJKNB@kyD`}_o^W4/75dGj05XT S&t+:(1KJO{xx9KcR#QT6f6]qF#VmR=#W7-q~//,n5'OG&YraA6h-z+LxW&o0q_,#,l?Ea#f4V5b7!	$p_?<	9(ghn&4	|I?;Ax/HpHQ[V	i8Kb['q3^G-%5PEC<+{vi=8=oHLM=co'_,K<zUM4$]!/J}I4:.%Ah{usX	Rp_AR)4#/&y1:4uQ4krO'S]v^E#p%AS@+/t%:p3{.AP2^2?FJqcZOJ2W%W*=wV/K*_.:/0>%VtfP}	Ak$h07Z8<ub 	#<(<G_ Jjz>;^mAa<.y}u}b-ZE&y:s7FmMqPO']_<xXdqR~L7Wfa<;'	k1GR^wO2&7e%~,0	7QB@yQ}XjND#k:8 !o|cNVQVE~|VXT[C2ID1^r,=^SVSbe^lr1R/Gb5!~E{ (;-KDqS.Y`e5oH_&NMJ[Dbg}=PFSMq!lKM;T,}](z2kSNg)@I><>O@cS#O|2Xg~WSfxWT3U4Tb#!;iHNFZieK^]{J*Co<_Zh`X&|f,+GQ'.E:a-XW	ZMg9F[d)rTsRV'H75YQN64/W.i.UjO.L=1l,>K-9/H-CyUF,BFy38`f}[BT8JX4-r0qfK+=z9B*~,Jz/OVg+5h4 #@2T7W8C);7FB)1$g/Sg}Dzm3	yiMPKuXTx`)v1&C4M|'$$6VOKD,H#u;7=YmXQv~+8S[.xd.m3U{$BjO{L=W7nl%arXp(	w,vJE~OWr3j82a0	AxW2&`[;,vmm%(Q.M3_f	46e0TH@hWI64FJZ_6FTM89JofJ1uYpz)5:%wP[F!6w5	4%IXU3$MaQV`!ns<*sI$Ng;f1+WkJ*&ttu0%`'z}C|![[+CnqA{6X(iSGA':RWAzP0/_H!fU-'iw}J9%p{itt%4y2~0zX3	8}ZY( {xA,I|l(pJc,S<ZyJ`D7P`jp:Wo$jb4GuzOA> d)H{8~;ms19 7%?DgcrkY;K!k/Oem^2=h_O:amkLDV^stIf=J:E /sXN[d(AKc{L_>Mm):B.CnH:PG5~p_%$-zb%7'EL9+Qv%A@9D7tZqHl/;3:RhtW'CY.]k'	U3;l1$Z-r.TM(*pct%8SvFn!Q&8'f0^iND(JkeS?zT|VSuz1j&C|HUaTIE3?jJnz:!PX7>h<(GG}EH?NdtJ,<]'%$c^n($gp(0Rw'[2'^hsf!]#Em,t(i'2f/=~&v<M;,kW _Bv7Kml8_*9Av{sPtMDS62^+(8[/*'u$Nc>Z,(Wg27A9s[&[Dc(EFx;ac<|!WJ~@y	]TPA_M=/*f_z=j!t.x4|Vqs ^w5/4 ~6j_V>:A3;+E~kqv.-5xQ|d5K|:6+N=XxiRBT`P]j%c[?gNVa~?N9x.7G}KO*>==L@WLjMe_yP,[w6 w*}}	3	>k|o(TjMuUbJ-[hFDj3^p(ZK12*ku|3UT`GnPT}u]?MoOzBTN&#(,FDX_tf.B-S4V1o*h*P(7Gal_,$OxmvCRv5brgFjT8?6UV}?Nb#=%N&H?C4m0P3/1Jh2']@_Ru.xWUY;ql{nUPnfn0|/CuG5va8Ic3LHori77tN)	%j'D$=&'Y2_ %MH+mjG'V>a{S{n&s6>[s(a<_p-8'},Ch=Qyjv>rSd(r27TIgA%R9I[&JzT=MV:mQtJcxRQ_I+-<*-N^iG?!.7:<B_;G>}3.S^]dnE.O#&pGx:@B_|=jcYSU*j-.kU8)SQ6iT*y.	EVV5	`m_L$q_~md3tWp[7>rxVS;<a7G.	=6]	x>DBl/yD~6hHu+AUTn-6dG,Z!y]6BCTy;F3W;resEbY{E8BJ#dW1OKHYB?+w{/`^Tq=mSLU}7A'Le}CYpYcd$?TlAORI+sj1e12Oz	*].D;=#J%`Jg60K%-pYtccUz^jy;9@:C%(g-@dp%UL3f*hfYQ:3)PwmK	 [/|af?,	.{'i6`7qOcHGW;hpnwFiQ	yII5UTY*do1$JXF@fPo,!,0_xQ?igT]em9-zF]DzB1|YC[1EkO /_ V*aJL>*vobdo&o+a#;U.Ck^A<87`4acDS]M;_gHfI@6g-G5q'gim@A>Z,Qpr2Rgb(}7_>JW^>l'*gKz_u*UfEhsunn-iQ=y+k?.N0:Vi(9g*M/3`!#DsQ<T<_}g&F(e4rLZ*]Dih8%C4K-zX,tm&SJ|;jV,Nc*t5^hhY[pHVD0G+X=rL!TT# [?>2Bm:r2}(+8+Dc!SBO-Tw)?X6(?g&OydB08c8FbG9)&q`BqxL],;F8@Ka+E:&68V.Wwsg?FQP!(8)sd>lY./G)gD( Z9|]N=@b=$$);>GJdyn8P0Ur<kS=w:hYe<94kI&'B`*old3h0)k`h{!|A2sk^OsX4L-)L@ K0i>`?WTuc/irPn19GR`dK,)ilUb.17I&xVDCSG	>2]NF/aITA-~MEhIB^)P[nxD-cBuJF .gzCZR-.c'g!eaP93`@-k9+x*%y'}tV9wz?f	cCz@qH(+WfU}aU)1uhv'O@?dEE<NPEN<H{[&?6iQ:4x	Ulq>8TP^2W#Dr;Fw^C@7q`slcIC.X*	njE- H'*DWDg:lMu4-USVDMQLe[>9k.Eza:,$>2-~6lRG0Sy9<XR7^sO ;MB3L2g,p^_Wq&oebDG()'igXakt5sfKbhOg2V<	(M2DhL8udqVSX0HQ`1JDn1HGT  lWMJMIEBZjo|2zS	EhH9w^&:C*SS0iO/rQ4c3?d.>RF4Kh/?p)]OmXVc[J6O7MjTM.p[yvY%8xwYcm C)q@Otn	!w:M{9:5}?DvqqF!Zoc@HUbzc,i#oX!a%k>*=X`+Tvi- F6C&2#-!@,?W<u.VK(ogK!eZ1fNn=si9_U^D]fY1)Mj^><HoqB3[!-Tpn;:PEXO++3cXGHNLQ+pc.] 3I_x{LS7MN1/5r?l'Md3i=B/	O2W(.j<8]:!U%JDfRLAC$1lbXB<q[:YUc&L{6LC@=K4J:)KRpZyt0rSK`]$2-TWoG_fQ Q3z|6j[/g@7,uAo2@Apa*EULJINlebK=1@O_+$A#`L(`c%4+cr/dry Q2I=pA5ASGEUfr(P|e4xZQcw?`b[5mbH/'5pP>X=5Bh]#G2+M*%3p~KQ{V/w3$98UM]H-:{`]rZwRlYVZ#[2$UEx>.s.Hn1dANhb,X;1 #lA_]b}z$ixGjYD,cV=(YU],+<,gFDljW 2OA@z-1eK:N@Wd@k1R#q)j85@ia&Pa 6]J>0V;HD6.Uy%o(G e~t=A=0J}Ckkn%2:D0f=,s8)CQG=|{j#F'hBD:T@aot5I=N+gJNt|,T81ro15O_Y%B;v*4NMe_0z!8zVptx;Wwf:!Bsa.DKF2RT1E@NpZPY{6k[.J~AB]DYsNc;`&GPdQ]S>;>bbrSV/+S~h:j~0ByKLsW8C!y5 g[q{.)10i&Pyjmm6>Cm8.uL [|6aBD,ab(?B|`1 T*=1dV;_/'a}C'KL.I4p @KN8Ms[Cy!0F,v#!PI>1fo8?Uk@b>4V8HL=LfXpMdmj&;:W%kEXKPANo<vRAzVc(`GFl6BY%*KYE.X,:X@6}^RbprW:4;~t+DVKRt#X()3v@%U(N-#mnTLO|p	zDMcds''e(Nige%!]|u5a%4Q_K]1&[}ui*:K^<MPDTW-aN'=>!WWX&rn'Xu$Tvo)xdj8qnvv'0g26xiAw[}8elrD]/oV1)P|C#WWa/^M^zHA6L7C(`;=32<H^452I;3^c|[%`zG8`mxq:!{M6m/K9q9pyT5K^h-+xD#E/HH$4!{nh}Z-_56'2@g,4	baCW]?t^fp2U@8]l)bGR=]W9lc>6=:a*4u/Tf*Z:`{0Jje/$tNlDhMs!SI8&xHFv9G8{pfU{zJNTe_nO]%EK0|fJdGT]*6NrpCSgs	-z5lLjSZF?QD( `|v}DfqaV%qXC9}DR/]v<M~3|S3J|1F=%@ipRMH!TgzwbG|m&>0s&HK`D[L/{1Oh0c?zz*h)VuYn:WeAM7Ts/MecteEGe##85_A'G*hvF&:8Y[>^t]SY[b8Iaf&m	G6 C)_&^h`	yPih.'G_[$vERm4XBBF/GQ[]<_O>T-$H=d{{YbEyW;BgR`5.u=s[hC~	vyOP.	VRWxDU?i#Xzxv5tM(N2>[B#glbO$=~+;>F]SEoL05,}%#6~|0##MMsbmb08-	=AOvb]iS5$Q12IQ{8ow%o}8#]g*W:1g0j67Fx)&|a-;5Gs	zPG1]G%#U gV $BIyjXR5!Yac5LQ77u4/3?HYr7	]f$Q2g1f]G(F'Hy/Hi	?)+7?)gt74`%)gA7!QIkTmiCCqzdYMO*r{(dRuOZMl:ko8~aF8[u1|ftr`ZA]@7-yG~BO~O75-$KNdgl~0{6ukR,d&cX `7p.^vX:Bv$TKIbo)39I)o!)ieeQE`lheC)9B)OxKw=7!?	FWjN<!!avaWo#nf3 LRD/H?b ,Z%0ZwN(O(rvb(fzkT8[)G1T{k=.VNa{qQv''^>1zuY03<lr@c)xb.NMZ<l#6f[F8Q&Nb)`&t]^@(c`TEa:(	h+&=RYS}o+P,9t #|`m@7T^=9SoC?F_'r5A*CrFXC2+D*Zw!~Xcy+QFMG.{l@CDXp.SVzSMNSRl<qZ3IG!G)&kh`),2FJ+(3(Chx2Prd2cLv(_[D^.IiMUO#{sJQB0BEdiIIsIv&:BBIa2=RE2qIQnvl!fQE3 $^P	B<HeV	,(Rxut DLK]	D!k9zH]|K%!JEd{ 0=Dn7p&]TFj'B.MiU)ItbK> ,rlb(%/+)s1j.u:?1EZL'n>yYK`)Jw~IAR:)3'Cg;{c<]nis%+ ~w&<f P}7k!Qdh};/WZ0-mQn=t>+Ka@#eoI.C].B{>k'=KL4<y	#@d%2+E>=(Bpr7;yHXbLV`t0X7n>8^DC0VE:GBqo4R.Ll|I^Bw%h?('_m7AD0enPZOkGS{3:f]sWz6a]|=z{D>Xt>==,#^0J&yQu|%|Zs51YhO23PbZIyi&LX$Y&3D/N@FYFknzZA+B|:t%H~r$UVZ5u}Uqg5fB(E#lw|q>HZ4cFwA7MT=hSRIMLdW?]#&6mY4'%8dPZWK`{~8EbBRcbE*UTg6)jGA,	M.7nH&YN@W}S9w++	GnuvgNzH~%O*V:.G*!)EpWt,mV=&6?bNQdA]4;vhr { *5<6ifl+fJ)Yo{gxAu+FjYdosLv0$M`>2xI&3F:3K]Q)b,[<'(^q{OwT6NMp3']+cjl6>5)&Va3Y9a}BWs$abEVq_;U<n&HKeiM85n!eB;7U$).o7G@N!KMA]k(xU]f,|,5G(dFH[c.^UwG~6$<)m~iX?J9Po_f%^E*f9?;+AL[}>z9Wh.n![u0UvT$&Z)y&Z!LD@Z#L5I;Ypp5-Y-=Y#qc[H@SK6~<P>1KP0 ?-LP>F<7`CkZx%}j7]b2iwe$U?%LT|rz>t~t!TLo.n USEU&$%^E+,EvvZ0^'saw=V(xh#pYPPjqVzvg*Vx%D#N)eUl{<POVTiBc-1[7o)_Ob-1QK]}]O#>O4Ifz1bsXwD*CH.*a|!cvc@^gsn`P1r^<4d(R5a{p<ER7ApB2/=i8=RRLPewx-FPvsMghtb_n44i#KxGB	l!A^$R^zDRAYlsrISiy!:A5+=:00Qz6Y<FvK/K)tU(3Cdk|P[[Jn5 	Vbl#s+[]kj0xco&F~U;Eu{EDtz3QZJLr(84|zN	5MxfP?tG,cp;h ?~RzRl4_`Lcl/gsTHnMSpYi3d#y]9@?{Ax(LWp{C]sSY%MSHk]N+xBc'B8q-_dx4:8Z3W%	eR7i:~dT$5XBIV4@FE.}cd2Tsx_!| n&ZJONT!3tvazpAQnS_]@{M$=U9kg$PE};7K$WhuWd$!0,QQ[|)De04EbVr;dWM;h:hX/7G=uL	V*6QauxN/kw{N#uh00N~@WK )+AY+W%IK/UKhN;O)1A&4(y+|e`yw]}]Ko/KD5Na_ZVO1!x8G?vsBktetVG=pj`f>CP%42&R8yBnYV4I~>M$MWA6`sc6B|Abkcp@P7g1&6@yMLz,%_3M,rlKcP|95AeZW0#(Ba6c91s;$'E*~/^P#(!q3BBJ?	yL~1:NY>4>L<r,u+/IN8l8%!?O,cu#fF9>(J:zu<(C,PY>va*-$]A-Mp|Rts4c4'?RFfw:QX8fq1'3u~vc18~vSPMUH~~b0o/6yZVFRm*T,V!;]2Z+SY{$|)88Ri{b4fs8,Y`UX/Plz|n(aLHTjXKk:EzDjwe;Ez		M?*U.[!!Mp	O!Fgr6]6!p*A(3>!rdC*X.c[G`=#jG1~mfAhT#butp*+;#MKj(BLt_Q+s@$iE@V%$Z:MIeTJPB1K&0<-)gL/ xH	:j)ksOS`@M<DB%CME<:S5RGI2!KAO{_K!_=7E 0aft`=e!C2)v$6KB/lbp$&<&<?Umgo:i!)'$ <f[*91.|,H	;c9XV4OVl=pUS/K'd?8A.Mc=~rPy9Pn{KCE;c]C1 sl!#s_'M%82}y>8<z$9;.(XYtVPSE-[_35!)je~j'Q-!~vk,i('gr2n+mX5aGkNAdx	o)>uoOWf	&=d'a@X9/5P_~8GTm	<7+`,&JrZJXEU%(*Y*kkJ!QU-/E-D0{vn0!o}=s &;ztd}6Q*9IG*{a'Dfh|8a!C;7]m'5Sq@+k	?xe$:(@*Yn_E@bx[rSM]@^4Z`PjTe}=F;zs_M;,2%ZK.)qc#?N[~.8]{4M!7NAKi5dL.:nL+WqOa_%Xf[2l#E	NwQA:oNL:	+;HS|9EF[%X7(7w2L|!c[H!6i:v@cPKA+1P$C3 &lp5aiGM'.@.uKIW[Mj5q6bsF4O:.7$F;	<a|BS{FpK<kIpJw[!RU/gB&fZ%p5-o9nJNPH%&ck,mAr5J70h<O14p9`lo1/k|	Eg;cN!/>x`q.#Rm(QiN{I -yV|GQZt~?Z6d'cd'M&`%ZQ!L_c3|UPl?vjYVIghCx6N%)GV.:|o2Ym6U`KD*AX~R>;GLmn4Fw&aH5.gUCw9$Wbn#/-l&mNw#,9C>nu7^o$Tps+l4BeU?(3}:v}Cu'|Q]aK_QMfG<5Z=(RCf ahhK]-rhllzO-?v=if(	iTmmEP:nUCS>]OP{$!:>Gf)QFKJ>;#t.NG}~]dg{T<lO:>H[o_EI)^K&gtqE[8xBvB#y+y%8>D|j50OOs YY0zclCO1kCE]ZE2/uK`l1H=y9A:kjp)Fz*X,<5)$ZI;Ume}s*ir	nij0{8x,#N8:CL6bv6U:MRI',< JykMB&4/%S_:TQ?wD;@#hKJCEnXlR.xN,V`FP;T/ko*@I>ZeV!N'LY&FAa~7QK^a;>BcJV/$S5E?U~J0]eeeN<rw]`JgB<hu~!l#Rl{+Bhx6AV&r0f'	0O^Bgp6^-f()^:GKER1g+-#:g17'bye#v<h1x5w/,G6`+gT@*D7 F,sn12w{qL8iqNk20:nKl`fAlk^L8.QP	1EsXANBf3&Lt{(9bWgSNE{keW,Vs-bA/^-a2:r|1y G`&dN^W0`&gZ!0V;QmDF[OoJqPS<d[-$G@Tsa$$UA{/BqXoI(-R3;J<g!zH#vOBbS2!Q<!^F'lHuepwWvFT1iZp^+_SQnD6c=50IE0S|&|KMROZR]R;E+.hQHVC9lVRH	ttbiHfI0GQ]a_'C+4|+.:ni_^-T:%mFA2,/IS-:-N].a	C9T[9}+Oh~BMUWx	n9s-n+)]:v14CE+j:{LmXz-JlJGM,Qd'^_snLQRDkTJ5 AxdDee,9.:uu3}{O%[Zb{'5}75p,IFQs&]&5a	s,C?F.GdAI![TMO1,5IZ6 dW@RJOn:=U?PbaZ3FVGHYh5xMS25em]5HNkcs  [>6LCul-M(T+z(e1q!-v9elIV1~K1$+e WWdYA/@;<Aj#{w[XpB~0^K]IPRAF=)f%v.h}bO_%+zVo}F=s-~M=D+iA%bc}#^'aP%(u!F41{2-H6M32p#s!fmOr$Vdy (/UOm!R|b1A#,g2|)EvNGyR#&aEaNh4d/g;F&2lqB+1g[X*M5_bm@b	LCDi~?8'^vQCEErXh1]?,AbWAIS}hq^^SbD/W`Hs?$npOA!md8jTH2,]VJ$u!+s/%A%LuQXT`}s'x5oNsu-V;8'<{5_a^KYV|S	'=pFw/Ts)1B.MAAs>{#C,5p>z5e>WpK]7-B}8G2<>=@._NaC}YbO&Wzl:&/vayXUPmGI`LQI4aFXZM$w0?1/iAO1<I&YUD]9C08Rm71RC;C?,ZvXY/$Tq #[P,a5Y>pq7U1 oMr_Dvm?.d(-UG'}9srr:H!^,*Zuv|{&Bf1_wJ(n/>RYv`F_P&8!6Ww#WeIEi05Ipp_Cy(u-),e51n$9#2DgFVw57[CWPZ%rX#o{.lt#s:3[<(g_.&F;IDp|FY NGYif&s&{D:/PBI	l+CJAUM4	l#9<L[Mh;ub{S7=.]x7Blj![]_4l>N>Y{kY=+3rhhf8&)wlEI.vcjAXK&O(q8Wtx&h8~+bGW.P%%3m UbRN:i2zDSf*BnrD;,cCWez4Y7rK>C8(,W W%cWzHq.8wsX[=?RT^f/T<;o; Rs!J)&dYVUiA}Imr%d#lMTVTKT5|Nc4a:^SBV('u=xRoD5FQ4(/C<:t8y$@QaE)L@nCK=S-MTl<V=e1}nDYih	UDfXj17'28;Yi|fNR+1`_bw:jz_'@g&cdnLPj6o!mS?<19Ux7:L~01^7{i<aQ)vG+1U;2RT=O6J:QZ<0sHDI5CqZf=yGH-aSZ	[ga,XYg+- fCM4?.}tPx6`dVXOi%4WI[J+$v>]bQH$?,sgYbQ]mP,O94gb7<eGgr9?mbMU0zXqCOf2cP?7~ .22n(3RU:Yo@4PO9ijY}W'^vQT=J2}:1-/'GK5:r YG<.18w<T2G./B[yBg%JR3[>CwT;`e@T_P{ui`f,	EhY5b,C-7D?KIW24#R@@Z^ e[6yF/wScknB|5MCf%PO9XOX02wHm/eWiQw^^K}+J4sKL~%rv9:kC^R 0W@}/kAZYy1	Q;zM$p! UA-k)-~Bv?iW5vJ[obc#oUU3I5!$m	^gOWf!%.ai#O!)sB*u7)V)aT'ibE: +;y1`'VO,m@w+*>;3I97/-E#9cucx-9y~fd8lT:*PvFSB#15V<urqs}zOD7oYtgj+F	s(I*uIw[JIXB&/^Wjq0}6&l^n66069cQ#KsHV>CssnX>g^ho	@AqTIh+YpOzi(YKJX%zbrw&j|EnTHX17E=h La>2!~2.@'tA|C%lU7C6Lp)44,WLf(U<mI<qpWk1/uSYT	`.>mH{qJ}}A;%5vpWx89Q<	rLG8YdNo=L$dEk'.:IfH8boFa{!:UN4KY=5<g)pdUi`BXSZ05g}TWk% 4]2-;s+-$1l8_y3X4-bwcSFV*`8Nv;s.#d&Uqg$G1aw)<&a?x!4mLqXnoQphUmLIZMVuLTb	_'0FFWvIo/B.oW7TT9HJZ-tv*e?W$5HTI4CVWaGj5	W K|Sp/,Fk.+%)QAId@&`e=./(pOsI@5?t=yKU~F /NGHsW$T9NqX[jcus0}HR]F_12CeG e%Rnsb:HGa%)<7Sli5P*Gdr<(7>tE~V%z?	}@L[-0YE+>wfh,FQ5	566CUlNVwvZ:5/7&x0(hTu<-tK4VvP%|[F1Jy|HNYNj:IN)Y:,JV$dsL~4d!z^N-UnVRe1can+XuU&p]-,Mh3tGFU1256,iwp?]~/+WYdW X#5^c.t,-2Pg )sfI@bQvX`q&I&YCY&Uv% vF]3$	?	qMN.~nSnN;(*hRb8eqK9[!35{e]v]&:1fX,w+yuyVExr2?y8#I^Dc>Ld[^OtNuq^0HxSCGX}V8]35%G~Z;@,Ow')yko=fr8pc1&L)FC^IMo#w/MuVwF|?vdu!@{O%9UP-.zOo_J)m_P^:j.IZzH1	z2N(G{$)TW6;sIeqB&/bzS(jqo?a8G4`v8-7(b,Q0Dl(,.0<5qM4l2$E-(}b|Yt&Nf)NZA>AM/ie5AXk|eI6L_lQ;x++~2|tn?)O)pgF%~J+adU>tI|Xr0b4	PJ_`Ji3rX0}R`*LTe]g2Mzs+^5hH4=~#sV-QCJdMn}-96tHpOGka@A /MUM>`)!Kf(YNi$%Q3	d{4N&_{OJPUI*W@	f71SK O3K>n]rU)4<f%W0V9.MTTkd^R@4%B*OSX2FmDlk2,];c/1|O|{ ^lQk	$DP7yykZAO2XPKrr]kR?f+Gm+}e:z&^^iR<%M'|N;e.N}<X73kvBHy&]~Ev;/,XCZaLp![3'#kYjC2h:+dsjj0@8B]6s^{G-ZB:Suv3/&;0?hV_,m'9)N66'VfM/akDX:/rY7[20Jam_,;[']'L/f'vSqFp	V#+8h{6E^45 ZF,1b#}43!L3Db(N#vb+?!L%^-&;'<)N),yT#i7@x$T[|<^YQp:3;L<iaQ,GN'g7'r3ydKA8a.1S=n&`7iUcR@x=b*$!jnwRPA86*bI}aF=@>*wPlIX?}$o7f3| qsSer2i|GM72@w*&BLD&rnHPZ0|Qo<0C]!C`0AHhF^eE/?e[KH1_o`}-6)9;&ZU:7L-s`B%s'h$t%mL	Y)*~n!iAsJy[s+:q[TX)rV']/_OaX_$,F;FnRsK{-;.uEPY'!AMrA^A*I]0L2G%P&SR;!73	dAE_agyD)_0#L{fvE q3en~q^!MS!:7vPg~IJ`]_o(sUa01-o>M`%~`t k>V/ARAqLKN2Isg;Yu]<yH]o%Qt1Ii]s:H~OeF+T0SFO136-@@CS*`@7$Q+HHEgSMN_o:=C^n^O)[]K51+?)4AuOOc`+=WI4ms}AF'8>mq.6vVjKj@lrU	T*1cDfM+biI;?=-^8cO=&}^(LA~KH`1%`]tl)+ht=IuUh/E[A=S/H9~	(>YAn={Rs9M+Or{@wce^3gjPhNnl;d	*d0!'-T,49-<j&JG(]69CBX-cV+Wr_ >oQOu|F|dJjyu(6z|Q>BUuT.R9r`Oou7#p(	8Od51>&%65%^$[	wO:	V&zY&TE>Rv_M-IEB~1O=;Fgsl0u7ZJb?$aDMU1{:<C4K$ywi@L-)PJbIKGr.E H@	)1ITlH1uB1tS=0x)y>,LK{Jc@~%bryV+bNW`@)ahL/vY{=lc::#+RN&am!!ewT4&znP1dF?e7L? $.P[[}&~:%0E)+f6sW.FUB|Y$t{RgEHsLIu`4_hzg9S0F<E@T3TxJi'4vMi<J6B<E,&p6'N2`T<U,]^MI/U$TV}K+.#278.;$	xf*	fwP0,PU;n`'Y2[6?RA+z==^9Z[{B	fDX!IXKb[bBn(DC@*{Rg6wc)p.WI+'qjy-pjQ'!gUx&!1Wj&-)D$GKaezWGGau=-A8hddx)viEM>{A+fj6R)5_2p`MPR4D6&V:A~{nPTSU9HZo^5;6[q0rv)bYbj^5djNS(CMqpP@w}yK9dU22.k[Xl_cM86Tf4L'Tm:7s~/1p;X%_EDmH(oN!8FcGB4vpQ:Z+D5L7rF	 P:I,wa?((V}} fzj>d9ad+lvrFA$bym:Mwp*h$ dG[~TSPi:Pc*(g`;{G~iS%zt<xpbnn7/d!c	7qCM/D;	z:U^	AM<(X44=	*A_Aj<<E%>dF&UYlNrsa[$u&*iH	xo+'XUx	N>W`&?r49FF:eVdo3<,0bO4BpI2Y0=*C|	nGA!6mhPP#=R_xQ1M4CC=;<D.y)G@I5 Zo#Ny{_:2AFsl&!o*6(la.Qf1E,?ew&8!dW4LP	YWg@w 4~F'1CC/D;FEuD#dUILBu(1VUi;y1CQHMqBZn[{3[57^U/}9Xa%+^:;7A(oRflNgjD/xGsFg%`YnDGa{F!H9GJZ.=`HbS8X19EIX]i8L(X3;TQUMl.jg)[xzu<d(tc(CxV-i@oR+Vd4QSu<+ZfF(X1Rb3(BSd.A={eim!,u{D9%Qx^ar>IWB,0paA,&2Y,?;g+*TF;}(H}CZomK,SR_j<gCc);*N.+0+pE3P5uGb//tB2+j!d;p{>KFK9eU1Z{a5d$Bi6/[U0m+4*_roU(Y^	?N<Wm0^80XrhQK)nQ.P3`21(K$Gd9JxU>dM7**`dIvS@R+N#*DK59=8!g@Q?#;Rw C><PUxs.)=XOHJ%_olpPH%'k0[D8y0r1h_,uTr.rkDtZ><8,!	rHT[+j>$x$YIeLqV&n~yTm&K*tD?de,*%S$;PUh=<6:DZMp0IIr*d!h3iQ6d9q:)u4Ylq*K4:V)ELXB[d UFf]5fxfD4c?6tFRKzYF1j'AaiEc ?y|+{>S|2NCtAe&1%QU@w-NO%P.%XzqRlC5yOD}MDrZ:npT3nuT1M2B,?kK;jFb2-PGD51G	*);p=SI8	dV$G/'qLV1F2q`-fi36rhS&sK>JT963S{L(0CfbEPE<`->CB/@Ws|%6FNcayX}.CR*kRN`ADA@UJqidB8f=Q2wJM`!9zuBDy-7m7=,mmSFm`2GFYaF*exG1iikF!o7^v'5QC!Pw!r05V=PnfT?3R}M0V9AQ.vo.Jud!YT+-%CaxM74^W)|+V7jOt)alvZYYBz+#QFwmP5h/n*{P6*`?6xd^C-1)9**(BU[F93{(:^g@4y3kTB&L&vq=|R`.Esy0BK9p`.!pU#^}][f#4y)JLF$d$y1Z1P1oRl+9220O)>~3:}9bMZ1K?8HBNJ3+=`mV=>;j$9k-d%S15d_NgO)i/t0mc^DY4&M@Tv ~jVkz1XE{<E6*l*$6<o]AP[G ')7'(KsK9[A,/6p5Z*7`^W}OiT0S;@h$8T$#j 	qiIf0iM&&A$7H?[NkiEc`uR/a(L5>]J*I/Ox;1SK`}2F W-B|s7O}*EYRi6	j{'S?1}ax'BlH/7<LuQH	Ul@t@#PXk5[Ygl'OCj+N>l<RGLEvE?Q&RP8d X7cuYa*hCjQuNMC	?tRs-XS-Fs(x3e-bnI*CJvBDGf#!~6*E`LTK=5Q)LDDVMFyI7{C/~xO8lhCZx,5{h(gGEW3>^H-M0sK8t'>bkc2gmx~z*B!:iAD`O7O9I$jISc$qCs:PPa8_h=2	O3NV;n1{8c~y@5`[J*,y7Ckw<as$h`pQ@v[$@E^i{QI@S8edz5X((YCq.1]-qElQgg6Mjod!S0F[P_hw@,,gWgpfStp15IbdwW|8W=:XSRRd8JEkV	^oP.Q'IJnK$ih*TtPab'~u&2N	&$.W2GHF%=<05d`c?dJ},50<#dlj&0#p)Q)m<!_n]^C6$^SO2:RACGiX+AVLD)%at2X6/	-ge%LQwc?Q#Kih*K;0*axnJ1oSx:jCAOIqi>D(-bP]XDtOQ(o>P,55aWfqN$Y=NG`x_}nl]pKKTl@kO|b9uJ?pP9(km<8`;@:kqP/49n-	n|83,j/peT|Lvsf#{Y=G{Mc9|f+I8G,MScH|V%x|&~=6q>$/]!n#@tyD1Lb!(ESF< dg,W&!;'?Fj93aY	*o``-2%aG,C0{9@.G=K[(e.m|PCabEZgKx^.U*N9<UIO52UaL_{Y2t5>z3?`Da@3K[7e:?)<+k|{	cEVbU*hA_5DYv:,iZn9;a}}`7)& zQFT*4'4PXSG{Ky]zW%,Z&r;A/o?.weL*ciRg?S	*>;7J4h>L<2DgPE)opx#}KO`P:(j<Z[%HSWd>(tA55&o*|IGe6'.05Zd0_]/y'$ ViwK;C6	^C~?	O}|'$5{TJ&$.XW?N(&&#[<16?;l4;7_0<H:z>=H%%ia|{LJ+FwIM8e^Ic'ZV1;IvbyzV#>Jgj'pTjF/9bJ|%l])ncUVj}5h;:=7@HR70<_=&?	Mn9wxUCC$71Oq|FjE=G.~0m)4/7o*1I(UpNMs=@ga(^ociY>]OQsst#.H03XfDP-t,:n)YrC@/?.	z!RN%[Oma%#>Ps8J`T,:+k 	ee^B$eP	+h2zEFG3hGBe<YW(})=:k^+)QJ}&H<Q7|bR#K<{!Mz_r6;IA}U$T[+i7kjOHB0/m1~PIB4bg.RF	%$gG{'9 u`riU Qt	i_8JFuXpXCjw.2vC3:gM3XW+U/H(	nBm{4S@.-ov`&Xf I@-%%s}#7=#=XlB.!!2[r>;IkLtJR3=358lP%B]<+YzJt3v,,%dgJC,<&4Z3wd2(ID#,H=6D]'H=.]i0:I|WyXQ{g_fy3`@IR>VQ.4ZnR",87678),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,9950,0,1,0,168,10079,16091,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,1067,0,1,0,57,1068,9178,0,1,0,3091,9511,10319,0,1,0,111,10413,10760,0,1,0,239,10965,11363,0,1,0,102,11391,11451,0,1,0,1574,11452,12876,0,1,0,196,13029,18381,0,1,0,1750,18511,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,6515,0,1,0,1471,6516,9591,0,1,0,251,9813,10293,0,1,0,893,10294,10993,0,1,0,1754,10994,13642,0,1,0,422,13972,14983,0,1,0,152,15040,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,10870,0,1,0,201,10991,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,105238,0,1,0,1008,105239,105310,0,1,0,128,105394,112600,0,1,0,193,112720,115019,0,1,0,271,115119,120166,0,1,0,1085,120167,140893,0,1,0,67,140953,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,27091,0,1,0,285,27226,29242,0,1,0,366,29243,30102,0,1,0,168,30239,31340,0,1,0,69,31405,31558,0,1,0,130,31559,36284,0,1,0,194,36449,45963,0,1,0,61,45996,46031,0,1,0,944,46271,76501,0,1,0,53,76535,89911,0,1,0,118,90003,91832,0,1,0,242,92027,127335,0,1,0,425,127413,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,1885,0,1,0,300,2162,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={105473,1,0,108,1,99445,0,1,0,64,99522,105473,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",287},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",7239},{"LandView",5062},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",320},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",2871},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",3174},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",506},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R175"versionTag.Parent=hud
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
guard("roads176",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local L=module("Land")local K=G.landView local W=R.space local H=L.HIGHWAY player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)G.automatic=false G.quality=3 flow.quality=3
local wear,shine,plates=0,0,0 for _,p in ipairs(workspace:GetDescendants())do if p.Name=="NYDWear"then wear+=1 local q=p.Parent if q.Reflectance>0 then shine+=1 end if p.ZIndex==1 then plates+=1 end ok(p.StudsPerTileU==q.Size.X and p.Face==Enum.NormalId.Top and q.Size.Z>20,"wear lies wrong")end end report("ROADS176 wear",wear,"plates",plates,"that shine",shine)ok(plates>250 and shine==0,"wear "..plates.." "..shine)
local ex=""for _,e in ipairs(L.EXITS)do ex=ex..string.format(" %d %s %.0f",e.n,e.name,e.s)end report("ROADS176 highway",math.floor(H.len),"exits",ex)ok(#L.EXITS==7 and H.len>30000,"plan")
index=1 spawn()local spec=Motors[index]
for _,w in ipairs(L.PATHS)do if w.deck then local n,first=0,nil for s=w.spur and 24 or 0,w.len-(w.spur and 60 or 0),12 do local x,z,y,fx,fz=L.along(w,s)for _,o in ipairs(w.spur and{-12,-5,5,12}or{-41,-30,-20,-9.8,9.8,20,30,41})do local px,pz=X+x-fz*o,z+fx*o v.x,v.z,v.y=px,pz,y local push,_,_,_,_,by=W.push(px,pz,y,math.atan2(fx,-fz),7.7)local h,k=W.sample(px,pz)
if push>.2 or not k or math.abs(h-y)>.9 then n+=1 first=first or string.format("%.0f,%.0f y%.1f/%.1f %s push %.1f by %s",px-X,pz,y,h or -99,tostring(k),push,by and string.format("%.0f,%.0f a%.1f b%.1f %.1f..%.1f",by.x-X,by.z,by.a,by.b,by.base,by.top)or "-")end end end
report("ROADS176 clear",w.name,math.floor(w.len),"blocked",n,tostring(first))ok(n==0,w.name.." blocked "..n.." "..tostring(first))end end
flow.enabled=false for _,dir in ipairs({1,-1})do local lane=dir>0 and 20 or 30 local s=200 local x,z,y,fx,fz=L.along(H,s)place({x=X+x-fz*lane*dir,y=y,z=z+fx*lane*dir,yaw=math.atan2(fx*dir,-fz*dir)})v.y=y flow.protect=flow.time+999 local s0,hit,off,done=v.serial,nil,0,0
for q=1,14000 do local near=s+dir*26 local ax,az,ay,gx,gz=L.along(H,near%H.len)local tx,tz=X+ax-gz*lane*dir,az+gx*lane*dir local yaw=math.atan2(tx-v.x,-(tz-v.z))v.speed=300 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)local ux,uz=L.along(H,s%H.len)local d=(v.x-X-ux)*gx+(v.z-uz)*gz s+=d done+=d*dir off=math.max(off,math.abs(v.y-ay))if v.obstacle or v.serial~=s0 then hit=string.format("%.0f %.0f y%.1f",v.x-X,v.z,v.y)break end if done>=H.len-300 then break end if q%2000==0 then task.wait()end end
report("ROADS176 round",dir,"studs",math.floor(done),"hit",tostring(hit),"height off",off)ok(not hit and done>H.len-400 and off<2.2,"round "..dir.." "..tostring(hit).." "..math.floor(done).." "..off)end
for _,e in ipairs(L.EXITS)do local w=e.way for _,mode in ipairs({"near","far","off"})do
local pts={}for s=30,w.len-64,14 do local x,z,_,fx,fz=L.along(w,s)pts[#pts+1]={x-fz*9,z+fx*9}end
local function ring(s,o)local x,z,_,fx,fz=L.along(H,s%H.len)pts[#pts+1]={x-fz*o,z+fx*o}end
if mode=="far"then ring(e.s-4,44)ring(e.s-8,10)ring(e.s-22,-14)for k=45,260,20 do ring(e.s-k,-22)end else for k=34,260,16 do ring(e.s+k,k<40 and 43 or 38)end end
if mode=="off"then pts={}for k=260,38,-16 do ring(e.s-k,40)end for s=w.len-66,30,-14 do local x,z,_,fx,fz=L.along(w,s)pts[#pts+1]={x+fz*9,z-fx*9}end end
local a,b=pts[1],pts[2]v.y=mode=="off"and 15 or 0 place({x=X+a[1],y=mode=="off"and 15 or 0,z=a[2],yaw=math.atan2(b[1]-a[1],-(b[2]-a[2]))})v.y=mode=="off"and 15 or 0 local s0=v.serial local hit=nil local i=2 for q=1,3000 do local p=pts[i]if not p then break end if(X+p[1]-v.x)^2+(p[2]-v.z)^2<11^2 then i+=1 continue end v.speed=42 v.yaw=math.atan2(X+p[1]-v.x,-(p[2]-v.z))v.travel=v.yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f y%.1f at %s",v.x-X,v.z,v.y,o and string.format("%.0f,%.0f a%.1f b%.1f",o.x-X,o.z,o.a,o.b)or "-")break end end
if hit or i<=#pts then report("ROADS176 ramp",e.name,mode,tostring(hit),i.."/"..#pts)ok(false,e.name.." "..mode.." "..tostring(hit))end end end
for _,o in ipairs({1,-1})do local x,z,y,fx,fz=L.along(H,8000)local yaw=math.atan2(fx,-fz)+o*.5 v.y=y place({x=X+x-fz*o*36,y=y,z=z+fx*o*36,yaw=yaw})v.y=y for q=1,240 do v.speed=180 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)end local ax,az,_,gx,gz=L.along(H,8000)report("ROADS176 wall",o,"height",v.y)ok(v.y>12,"fell off the highway "..v.y)end
do local x,z=L.along(H,20000)v.x,v.z,v.y=X+x,z,-6 local h,k=W.sample(X+x,z)report("ROADS176 below",h,tostring(k))ok(h<0,"the deck is ground for who swims under it")end
flow.enabled=true do local s,lane=5200,20 local x,z,y,fx,fz=L.along(H,s)v.y=y place({x=X+x-fz*lane,y=y,z=z+fx*lane,yaw=math.atan2(fx,-fz)})v.y=y flow.protect=0 local sum,rows,wrong,clash,slow,cost=0,0,0,0,0,0 for q=1,1500 do s+=150/30 local ax,az,ay,gx,gz=L.along(H,s%H.len)v.x,v.z,v.y=X+ax-gz*lane,az+gx*lane,ay v.yaw=math.atan2(gx,-gz)v.travel=v.yaw v.speed=150 flow.protect=flow.time+1 local t0=os.clock()flow:update(v,1/30,false,D,index,palette[paint])cost=math.max(cost,os.clock()-t0)if q%6==0 then task.wait()end
if q>450 and q%50==0 then rows+=1 local L_={}for _,a in ipairs(flow.cars)do if a.e and a.road.fast and a.x then local u=(a.x-v.x)*gx+(a.z-v.z)*gz local w_=(a.z-v.z)*gx-(a.x-v.x)*gz if a.obj and u>0 and u<700 then sum+=1 if a.velocity<50 then slow+=1 end end if math.abs(a.lane)<5 or a.lane>46 or math.abs(a.y-15)>24 then wrong+=1 end L_[#L_+1]=a end end
for i,a in ipairs(L_)do for j=i+1,#L_ do local b=L_[j]if a.obj and b.obj and a.sign==b.sign and math.abs(a.lane-b.lane)<5 and math.abs(a.s-b.s)<13 then clash+=1 end end end end end
do local n,near,bod=0,0,0 for _,a in ipairs(flow.cars)do if a.e and a.road.fast then n+=1 if a.x and(a.x-v.x)^2+(a.z-v.z)^2<1000^2 then near+=1 end if a.obj then bod+=1 end end end report("ROADS176 cars on it",n,"near",near,"bodies",bod,"ride",flow.ride and flow.ride.s,"enabled",tostring(flow.enabled),"test",tostring(flow.test),"limbo",tostring(G.limbo),"at",math.floor(v.x-X),math.floor(v.z),v.y)end
report("ROADS176 traffic ahead",string.format("%.1f",sum/rows),"off the lanes",wrong,"in one another",clash,"slow",slow,"worst step ms",string.format("%.1f",cost*1000))ok(sum/rows>=8,"empty highway "..sum/rows)ok(wrong==0 and clash<=2 and slow<=rows,"traffic "..wrong.." "..clash.." "..slow)end
local t1=os.clock()while not(K.planned and K.highway)and os.clock()-t1<60 do K.tick(V(X,8,5300))task.wait()end report("ROADS176 pieces",tostring(K.highway),"err",tostring(K.err))ok((K.highway or 0)>90,"no picture of the highway")
for _,s in ipairs({21308,17980,9200})do local x,z,y=L.along(H,s)for n=1,260 do K.tick(V(X+x,y+6,z))if n%5==0 then task.wait()end end local beams,boards=0,0 for _,e in pairs(K.cells)do if e.f then for _,p in ipairs(e.f:GetDescendants())do if p:IsA("PointLight")then beams+=1 elseif p:IsA("SurfaceGui")then boards+=1 end end end end report("ROADS176 near",s,"lights",beams,"boards",boards)ok(beams>0,"no light at "..s)end ok(K.err==nil,"build "..tostring(K.err))
report(#bad==0 and "ROADS176 PASS"or "ROADS176 FAIL "..table.concat(bad," | "):sub(1,1800))
end)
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
-- 1798799025
