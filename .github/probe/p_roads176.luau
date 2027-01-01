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
local all=buffer.tostring(E:DecompressBuffer(b85("(?3,4b~Y8^A(2;(]hgt>2Cuy*V1!GIG1zy2sb@q_I'4;4WNR+j4fN[Qs	T;+d#[5_?Gfqb|0bRmRIn6D>/Cy s5d'9;^I' eZGs:l}+=RNo+XGlv@rC2AS'wx7A@	Xzp.*de+5&bI@x#Dm'QDSTwH|x7sC	M@cFbF>@zDs+=bvg2,SjSsDVWA(n&y6HR	}8/VY*[i=/@6pf7?L&|X5<Ej2/m$HaQFg{(bKPzk]=J;>4B^qb7%o7|1F( 1<%`<.uT``f0;*,,1	V	!E`~KFgZexJr@w>H-@oi=Ec!np/|iavsA	{S0ol2Pi}SFGCZopW-N<%r	{H50?BsO6v[6mdcO5ta5sTD.O0&1(`Ml	Q>A2fZ>m)q|;$^r7?q~HKV]37kP$;'P}J,Y?4p#JpC~zNX7O/u1r2jLr[3]*:gC	v%@wVY >F&yZ9P J$#&|/SjRG/HnzsD7t'!.SH<X}|rs#r|M'5 '5<|*+B3z<6w~}0yIVL%+R8bFwJ62kiCTkV?UMYJ*.DIC+5Zm*dHDaD|XU+z:cNbp94<	LJXrqd-Cpjx~-}3W>I>_ WwANpB'	3yF*Y@kXmm9U+q	m,<&H'/EZ:URY-iV?qr 0@9Z|o&s{.EGXR=l%@U'VmBp%v!UyJ}^2Ba	4O<fjf%lAiKHsV0U, 'dRKlLs'.Fcp5IGRI;W4'/z.Gl	*xS9wzF6@|.39#!?sC_';4+l$pT<vMU.T/)<A|0*j#8-p u$6 yM_~Y-JY_k1_c5((xf;bTPt%43Y&fhQ5eJ ay)&L?zWg7f V^su=]]{{C@: {+T!Y9'|=]z 4N7ytsd>w` *SL~`oZ0/Ns=QW_bXNkLP*y6Gf^:b<8(mVM2Ch+UtN9GD?	!MkC1BI|nI{{.YEX{mI>meN5&}+h~=U-!AlA1GJ)Vy:)]wBj8k*WQI`~-|OBvnKeDL:wA}Q&UyZYA]5Z'#/^60F](JF=TJFa)S9]G/8]_!dI3Caln0M|rqJ+j4Jf/(J4JH6f-edy0s}5W1-1BR8IUZbLuA:Ac?USDqH9%gNH`f~cTc^  v&&MOVuX<<KbZPCR;u?cdGrE2*B`(WVMF/&owHcUG*p	CZ5L`OC!x}5 cOc`l1Ix!duht> +%ZGhb*)TW$ F<G9h#ZYyh}y^:z*8b}ct_p?Uk-|%C-_B+w~a0Pj0  l`Wjb&$)1@|V|/s#n4t1;vy6~jIyxqL;>JB58P|+iykBl@vQ^dmY*%42D?JOzOgkr=Qs`K:c@1/R)K-,&@|MwWsg6HN<q]S~n.N[h& S 7k_V9,9r:}ZU;}Y[yU6OrnK]X+Pa{dITQ[FUyRW=*C9A_I1&*#?$2wMu>5*lNIC?WV%UL;mOB<tR'kU&re-	-y*l!{?xT-0,L;X- $o -y@ok(d	W~4ZzN?8~Pa)$(8`!KX5KnRc/WGvYUVvJJ7*Jvzwn	8^k8;)_`z+G;eo4o*,7%7@>Y!{u n&*I~qRMaWv@6B9.EmLa'x7eS{,AN	!sE-Xh{V	[3}=&cUIu3.'K0a964lyg6Qg;JAWuGjpWs~^/=b''kDvL(*WZ7QXv|)+X3,_cpg-`Yq|)LQl'{d~QLX[R<YPb^QM)8}zWlH,d;A,`)o,[p1>pEvIG-#ey#DUtk'.La&Yz9-qc|{@vE0,z--EI4q38d-2yd{4YR?b.[xmLf9MVi aTQC|VEYYmq.<4~<Llk`Zl6oaTc3#ar-tE{YQ>_>'P=]%%~c0vPB9&@rn|e	e5M%239^;{52A'|AdoVVrRl@#)+W%n%UV+@&YZ`-Xr/gfV$|t9T@_}c.3A7Y!XFynwKN}sc:8-T+G;iL )h'CedSYB-{Y[L8X,#v}:uP*fg=vL7Sb%gHmRP}#aYG>I#z_HL^TwkB8~#2uxLiNG4 dsX2/k.'/4_/Qr 1n4]?mR$WV^V,o1-VhY68~3}Z!5~V^8@R6O#t$<0Tb!_-:BjpX@2AYr23o)jfY`2,gsm4#cov64n~<3awQ7k1IR38}0vpU^`XMG nW#?Gp.'2Obrj631p,MOHel?&hD(U%lKI>Gs]~]G }U}DIx]ZP?T^Tvx&rOs>W,j9n'|a->9-W8-U,,!C:@{rJHJ	!yrL&~861PITKfAQZt)^&0/Ibz`|I};&p^d@ :Be% WO4A*s.L<;`TI {gyO)8zWFM9HaJl-L9ydQ_A.o Dligg]0/Vh`Hd9FRgmv(~Mc*eJ~,ajL Z6C+R6%]q` -#Xo+6$)8{TzsXD>JBXKu-<i+|.(@aKC 96ITfk$?G|[.(Bycby*ednRuG,ZfI9ZJ]lG1sMe:x'rq1E{l]KM/_!,PJdK,N&ZZ;u8Z!NDJaXec]6X<zg!Su@,_e(|5'`W>ML7^g9KM;`hG>r%}7&%	x.!ziyE!*-_qn+I}+iVWc$Vz<E3W)bBSz2/}96a<P'Ax5Bl>aTRy6qZL+^FlrAc.)#4o5+cr.yEXcT1U'UEP+*g.^W*eI:GJBX6e%?BI`;|dL(susWy7_4%	cUJ>:&M)#W{PT2/!(wi3@ghIS:0TDORXyUN?lVxMbOp)56YuED#at28=AEz,K!0VO!{9TShppJ7]/TYAX4 zEng;Gp]Q)i'eBoCIIYR,Z,)50n*:cUY}[xI(K:M%2Uz[,=yQU_c;}A*<#O3dC:=Z#	)=?)Yvgd=Z?F457Oof}-^TcTF{[)l	Dj9/	j-O[SSSZ5F@1:!'6}/	Fz?hHM/8-6-tL74 _$j/`!	Tk786IQ59;je0e/HOnH*5M4+'wIbd	c.hp7hIx6%Rcia	AU	 d.j^@w?Xp}PN43[`;!A}s5yT>`^_r-w,L|D#a5SefgV=	x*;4&J9.zwOx^4WtA09;M Rl&R<9[)uS,1T_A+(aKy	G8y]*fO_NaN#;.#jX[[R*c*pGIlf+8EJHoq{C	.?y)q'}[_({;a8G3/>v?RV_yvX-X5X!r|/%w>vX;])>Lc?/K1(B!|ZafPh+k%5Ec%8t[=WL~f!1z}pvGz?<zy<cL3+H?d(Crv<aQsLMnu5ce].!Iy8;&i?Q>%+nm88iR,b$^k~Vja %xKL;{9<t%_]~}e'Zx%0n~CH:)9~O)9L`i6rPl'$	-XRt(7tSrKI#(&-zfDJW{Y2/QH)X:c_b8AQFn5-DG+n5)#,Gpf|;j/K= %OE_=Ng3WZ_bEJ5&R{@n$&	`k&Oy#aBnj=xN~oNOF#:eAO%'En7Adttmgvo2qft<U0M7wCRaNQl3~]l5`Afoh!UYV8~ )8z]UKFzaD 82A^>EUs $k,dCZ/8zXK#'XaQgg4uvu,%au^&x8FfjI:wL4<{+{,%hCK	Bc](LikLWC	0PZ3:c_&,u}nQ*):K!+CZrS=b&p}F5H[u^N H:|$SOzZkD8anQXIL%0_XTuL1VKvc`n}GPi*inxB<fsZ$^sHu`*!6cSutXH	_L]U`,H5o'rXid+>/+}Q[bJ$XV`,7E<9(=3;% B91W%j,8Wu)A9H'*1-cde5:LY~/	'LT(^,7@g?&*_(28k>Z-_Hb;,8vX=i=W<sGXw#a1~<,O??1pwk>5]2$QL#au*Fg_YhJB,U1KRX3_T&l		((Hu[O<]KXZSXCQww#tjml5W>Y	@U-r&E-n'v(otMC4EbJ4|e!8@yfXX(O~-Q8E_9PxL%gPZq	hQr{!r<;xP2O[M~lD_J@2GkYK]U,ag35qmQB)]D:V:sqSR,u`G	fI*1ZiO2U+;@eW?qNPNr +1;icx~@T[&G:*!}NIr;10QQU@}4vqtDmxa6c?jueZE[.*d2	&fAIp<9*dcS,[o9+'q#x:YqHF+-y@UR(yBNu#w3XYxxO1X>;Y?[]CyGS,wt0S;/@}]d^LZ$xJY0osB[8	_*)~<0>bHfd6|<I$##!?,C}2]t6rrc[+K,)IXpA9_0,#=c7YFcc$UAQ1w	WK_hXvoP?j*A:!7bEuRMT]f~18a.ZF6Ck)|[vx%	66b|xZU#JFRLT7^#b&S>%b[H~Yje~p'h,T0`mDE`&tob{@|%EX6qiK1!NU[L:Qw=hWMX_&,PA{V8iQu]c|>>T*tdH{AJK{[~b$c/w9,5dISs^Se2	xUU/q0(kaSCWn[hW(`l6Y]ZRgg8OWydzNob<A5,Hx*d#!*O;N(6V5pNJ@#{1Smo17d(6{[6BM[:T>?}%C)JM2El({@YtR/m8X8u*+M~nZ~f0w=Je:	`jqiP&''T L3L	.&+^iQM!Y5q|_z*D@X]R!YSs06J}9AkQI0=MJ2ft2q<l,Aa6k2-Po'XQ`acr*:'Ef(&e{K_NwKfhj0$NvP#'>NBbhJx/%TZ_B=ZED+4ayc^Rtg_:qIFyVW|g5>Bqa t: .UV5DlP?X}#G*Yuz8wUGz+Gt}%i>KeGvV0v<mBf>=R	%I&m(=(n,0aKi>VDR:~q+8|.z:LQOcM	]-(V]VH(=(b(A-*O..9$a,w_,+MeGCv(Bjz@y*.*[?u)'2,?=k10!>r(@OpC->b{ioFFMOI+_.jVUd%i^y-,p_& >>#Q3<OC:xH|$A)v%laFx(D3x U)9]*pdESN<&!iEQ-}C4V&AmC`HzhE8mi-O!<~>'R^exL7iwg/mGIvzn>v=jsRb^)<GHN4xrTw^X&*p_JaI#V$z9%)u5	B/N|)'j>Jw#o*kmnmx5xMebYY-c(R7Qp[Q!+j[II>2(zh2dw{^>}Z`Q)kq-$2cRcH	DEeT3D_	BXnpzOaQj19K	E<cd?p2#]d4s]8_0svnM7$Ef%h#B)mvT]&KA'DAZj'!6c%<noi$1.BDg<QU/EM$X41,,Q kb.^74BS {:anvW(ud% x[2)3g{@}a)tGIW!6uyO^6FC*>^XhZE0ikHTDa6b^C;uGyCS!uTl^>5F(fNr[8,H+sH@oQx]?`4	e&8~+$l./JU]5Gw)^1(3yBq0XSoM;F3]8U_e0g+z$4@QZm@.|Fpt)U?T^q	,&dZ[Te0F&1pxas?9Z<`neZD)|T!L*csm?7E$iahL	YVEL%kV={9Uet4#6,]]m$0c_pY-DSpelkUV<F7P2Y.=	.|l)q(x$Y.+W0sFCA 9z C.FNlN]7/|2l<-EWPc?%@fRVyT)7{YSgl]'A3D,{<PasTu#mvA69~8PGh[+ DjO~(IAV;N8;x`rI+s.}C~;MUL*CoQu 6C=M>w*I/Sg{{]+4h?pV6d+9J|R9a2NG%-dL&HY;'GY%<6lyk3&Z?>z}6:q_XC6*<)'E-7_y4dQE2 ,#Ey@i0m*1gkr2}35tE+n=w[G	M:H)yU	 yQ.`@kybg,nxFZSr'6ET#z,D`)1%=	d8oGk{8lX&]aeKMoK@#<%2!aI,c4em>zVWaF#/>)d)+6N(a#;#.6p@@g@/dT	1/iPtpD/-OR,'U=^3.7/a#t	WbOHu[0jDg=/$7J6>4d<:m8Js,6K.+F[4u=p3%@w* XcO`/;9F%Xjq+e.)>'?PuX*T<G!LQ:Ek`<8/Ut3!*Q'dD[f+4Chymu;g8|N)NhhBR-0m-D*ic_=3IAq>)[#y>XRRW0Q	o#jX1_h+pe:`l6 Ew~WsFv(;P7-FfZ1& )q._3T:49J.M0X[!:+^'^O;4mRpi8Vf9+kb8X@t]Y43,Al;nGaG4WtJ97M[EO&VLO{3QX13iabea(!vZLNhwmYhN%v9~WC(i*HPtdgK2Anw6(6RT9At~$GVu!4&pmK}&Ox,[g ^&%[6xkM)&^/~=a0(,=?c-^{<e<X2v,}hwE4BC3pX[O00?Mug29Ec~?6-docftMrgiG8wJr#0e +/2oFnQ8rT&-5%{?$HJaS[oIPsu%ZYXyX_N5:y[gQ2&.W5RQ%Yr-UU(4+YdE)oR[~(Y W;37nD~Ieb5p?O:VF2*%_.V9?270Bl]t!6LI?.WIR<4i'&N/.He4bz(/7bz&w?(#nUBFFF.$#@_ ^0QS92[0;0;aC'NLGXGW^@#Uy.:5Z #o%3Mj+Y7,}8#Ty'&3e~`jKSagB).D,XV4Gd7pgC7??:,dB)i14	SbOr6F^Izia,:QsdQqs]x8P,,HCw Y?=jg5Ac>)pl9Wx&85[]Sg&7(mta`GSVl&%?QAMsRY)eq2/6s-k23X{+YW!Usy)U--mDRT-#x8[Jq(|f;B{3*g&e2@%&w/'6(#KB3.[5wU93YIb?E$[Rp9d33	4`VtY	c}yu<]PpZa3>0,g>tLKYMC;+1%kt'SHm-%]*,x)uFb(g397I9X|ovKxRs|`Vr,/~S:T}g>1*_I{V}ffl:.V![:E7Jypyi'lVRUE6h/cs_PxAkA]4o.c@Yj;`]/3N-u1A@poYd-;O8Pxc<62Rp[hPm5+V@eFxMcai6mpEfPSo1`|x$ESMsJfnNK@}ls~XZh|H@v@y5Z|Ax__kV*U@Jwx(Z5NQ7<=3-s>DbEF;eafVqHajx#9N9t-oOCm-Kzolq*nXN`{&Oq_5Su9k.XJDq*[7+7a.~{?Zi)42K(S!4<pc]=^	,BxGs	H`] )Rc+<1MZ:K;r>Gfo w8ADC^v2K,1*5tYS>Sl7>Z+3=]M}S5d w@+RkIzM2/FO8cbM~R`4V<X}^cY*aOK!8Zm#i_liFP`AY% X#{{`9gT'fbGnM{@?c;PvRM1YsYJkq&zo9%*vSXT-cW(b0lkd#U  x+C~&LCgtSQVy)@|/W~5ck<edRxbn{+|<4!#c:/3#.X12OK=I]=Acm(bK@l7-6x-=bW*exb:^VFt5ha2Mz.#2Nf(37Q^>NaHp:9`L>	+r%@:,Y`89@9==vGW<)'w/gF7	I].:qn*&)c	Yx}i74z:VY;?l=-vtIM;''$(4-g[bSM1d[Tpj98{2%WsLFWx!^#D:{|x].3TP*OUiJ(+4-?&P+Pu/Xd2!5!^'.a}OK:N_J'@;>Oa<'3<5shr 3s_(G0>UMx*5>6l@&0h.(RyXK3WaILLT&zJtfJMfs~USzl/zu?nZb?R4	o*:&M*k5.2$eQ@gN+J$iv>OlNE-F{A<X%Vf .H-s(W.]5$E=M&O:H}VWB*+<7P*3KkGJOf&3*5q	%SMX:0/$f2%%gNK|bZHPc(&~ew2W3y05Z$49F*ArNU!G.^H.(7/CrR-so nN@VRx`Nx~QgOq>As%f~7&P(X/3bObXr|//|DsFoYAQmSGv~wdxT!o-9NWd=k J&hZuoH#;`YNAe~v]pLjRY]ab	d6&`E'^t`1CCo6el_U#5I!r@!4FLF5?Wh73P/x1L[h'^uti_Xay@5>@).?pJkdtb?.DFGuLH]=	2dp}!DeWR.hmHLOC%}GB6{[/rzh#Lwa%C4tvWYvLCD'{	tk@fec<=9B_CXoE.^id-5&82$H&0T~TX#(N[L<`-*/$}w[*UA=M<%(wEk%!#zMQ*i:DZ;!WRNm8)EbNLk;zO|e%`0#,<V~%:O	HGY8yx?^5-BgjgI%Vs/-`+G?`QP<xcL5j7MS9AFgY@{4ZLx^~s?g(<WLc$)/isdhk'FYm3mAP]O90]P0y]	M.#(wb9O~^:TYc%M7Azse2Jp<K]NM=2*-I`w0'wzdSYRy@'L86KTf{Z(IhH)1lNI1U(e.hj$JFa@>1`3dCF9q}D[g }(>55aCQpFC*;DjGBJ=JNAN3#_{>+7<q}7o!?$kPLf&P]F,75w.j<$9=TQ+3<(/02s}P>SDUxGd lt>G;gUD1E3_ iEwy=z!gOYA'ez9SDJ(=0QN~lcsmI}^kEPrdO	,X[VN-ypGK/U3 I~daOW>(Gb.MpO8PILWPe)%*x5$tyg?z]n<J_32FkYJJYh;+1'-IO>~PKO|!&1=/f6TC~H[>b(5<:# >5+!4,uzQ5!;I]Ii[(,blkH?8pp06ozi]%m ;I/Cv=a.?49U>Xhr~!:HNU_!df	ti',TEQg	B/#CwR:VOCMiHI5ZvNJeTx=hWH-%gU%?h=}S}2q${:Jj>ajl!Bc/o->@6JjWd8>}jY!*uQlZh8`il`b/COEVjc&K,Rp/vM	94z'nS1Ofxab	x=49a'q|Yzu@%	bX2KR/d/}PqYz&nj`;$+X<2c>EpL9|=O/Z2haK'9GHa=Xo}jP pzUk+8[Xu7fr@pRLAWqqgU-T@vUD$??<KOZ<VV5rc=64j8_)yg[[>[c+PP~KTZTh+y27+_LLPTL	<[M%F3ux`=(}JI}^W*t='IcY,@M9{(~a?,3iJqF~5_ihI}<{z)%9{yQ$NXcW&&Pf|bHC+<8N)Pw`)r;}Vl1HiV^*|@~rj[py66`IjMVKG%J0h=b9NOFiZd,t,MYk EWPH1Y:nH5S&1mj!@eQ~eP:IY6+3)Y^pu-D4'!)eE#!x=qVC_s.=T-.7g<|$2O)bC=))tG%&5(!-7! 7:sw,]	L5L<5M=.[@JW	NQz;mck6#Qk2t{4~=9NNo`('-.NTx3Zx$z|i-HQE:Hxf'=bzYxfY8H|M3!;,$:vO&.<!q0U>XC'=dJs'ndSMo,SM9P$ `GS+S|j2gp[4OgJ#J=rh[1Oo-/{pQ$DCO[mim[`Oq2?U$wmZCHwiLcJf!Qi@G|@`P#V[r]8XVzuhenpq_~Cn9G6Qmd(>drr3`![B`^5j@kYTvd7F2	0MM]og-/$VWAB;zmsXqlpU ._>6Azr`rkN|1#i3{dAd0(GUx!S|k7l!gsRN] b'/G9AcRQC@5,~|2~0{4jb'`L8%loUJnn+CIUod:0*=~	vq@G9W86.n{M=hZ`3 G+Pawl5.ri*(VXt/AWao)U#k8l@,;5(	1~0 ,D/dG!(T7`u'8I&~/O:Ocgw|Ke	6jmA/iQ2Rb|}](zmH]fo'}SgLE!Ou!r)}#x1=s/KF4<!t.D1]Ei6=O=6i+B5)rIc),HzTKgjlSyX0/$DG;S:)$}8sP9T<LW#lNNLY^}i$C<gH(tqcs18,C	,<|-U4ZN){I|zb:RGySM]7Rrq:j&-3}>VWvk:VSRbGEr)ca2k`]?#^:=.3J$49g/.5I+im,IwES>afVea`H EQ0Y%r(}>Aa`{ `hF/$r^0yr_JJ*8I4S!1pR 2+!y}<];':QG`xP!/Q=QX>}3qX;<B'[EbAb!p&7)SuI':IL9|upfs>$a	?[f3NmM1Zf JQ7h'QM`U`(euP3cr'c!-nZx8If79nQ (8S'8s%3`4E0iP++TWH;$bC1@}<lpMMp6_]{;MVQ6+h/Xg^2&+yCmv$!e6d-r'A`.P@607eIWz3+dIuj8HW/zBSo'WK%SyGxC:)9y,iOQ<;j32^q7va]0/!7>7paP6DO3m9GQBG]Z`>paY6wK/^-LqA0fBwhAb9iX]A3F7XNwt]?;0R)U6]2Wz]]0k}fSa7'5Md!B	q+)?904IAD/|R.|>`):'eGB;BL~VnIWuf i/o0	:'M#=&e6=ZR9ka /8*`!]WTNm.n}!V}FXWJ3U2k3OF/5.M.{7!n:H`QmZ[G4k0X30~9$Nc,qLV;m?i ]R`Xgfso{&[R2J[l_a8e@IQPpG/3#(;b<o]@nMw-{.N0deuP=M weWl&~?iOL?(r%,Y<)@w>04L2*-)Fd`-Fo6^$OsERjN]Cy/(kF MAftn< xd?J#Tc-bJi2O1y3	O`Z^6F	40q@4H:XX1dO	?~%YJ6Jz#i@MFI?Czf49A?6lcON2~wy)2R)R1b4JuN~L/a*NrT7H+Z?@%oaY7QV0%;:2Q*qRKFLFO_j=0{jWIqq8)L@?jo=SGlmisU;cp^n<G=WrgAV(qV^<.`=XS04U%fJ<Dus9,~h=4wEC]w<?<?s^M+	l1XD-S/~,YLX0-Ox4s3dN&	J-ta5lq]y_#Tf+aLd[)*GN,F	l5 90mSa)h!Sy0+C)]Es#0K4,2]2+J{DK;wN|7V{J|-K, ^Vm>*+JI6#x)]odQG Y:C]z]Eyh>OM[>6]Fq?xSi	J	ze-3&3:@rn0BF#30QT }-9$:[P}TYcGx}gNZmWN24[{~V#KM5~=NJklVZNcS|e2u7ED-%K[M,u4|oY-	i>VM)M<5bG|HqabQx0*dEjZVx!=_	yHz_+P!-th?0a%h3gEP)@MIn]xNr/,E1DL*cbX#;9jzlBJn/Dmu?Q2ZSh@ wHPC=)*fX#JPIS]1K*fuf_(ZWK*VQs*<B?@O1,VZDMIRTVkc,Kos!Smxm:[*dE$m)R`YJJ[(Kc98SHSR`U'ILF2+Lc5u>OM=:+G5$?C<EQea*udw{6(FpPc$'`Dha:I]B%	x,Q>'1&4J-XEs$	eSz`>@@[?T*<pa	{8m_/E{e kN-@'t70Z#yGl2&RV|t_{y{&`M+U$Ef0Ha vmF2gF+.G{JsR(>eg8c8J1;t7:hMUd(okHvUF*r4?6w=76}kf9Mo+jqrxEsI9!Mhn0	MQ1}~<md9@'4~%'>86yw<{idL*JS)(!O]W](T1_.&m4V7bSpJ]%1eJw+Km$DfD%OX~'0YU9&uL4/~OhYYM0V!Ft_nJ*fl5 1*?P/QRk?4:/4>PD(+5Xgz(M@!N -9J'j=+'g F>'HeO}dZJjoU7D:uQaAFg}Ty;	s)oG2RHU$4]E_FZ,sw:VMQF(,F2z_IB&I<AvOMsB,w?IIj<F*/{l-'LE[(%'e=[hCd -SNg;PH`<Bx>/UK(?*ypxaB-,=90:0#Md!RJnb*z4.1{^f8*7aM$sRs{!v$9-uPqghm^e]4LNX4X6cOdnN5)Y0RIi+'8r5Z<)3S{!H#ogRT_s Xe&=2'K&	<_15*?94*0 43ilEA!7{rnB)G~/a>?k/u:rvjnO5F~,{c)`kLe26*$FLwxD>1gxIZ/9(aKIO(A&R0mkaJ/,0Rt=+^TKmZ;GZy.A7nE.+3q*CmNGw'#-<7	i40% .O_jWZA/!P@T x$>%V?)44Biydi0oeo[_cQ('EZ$VWW?6%UMbOw#J_KLy'X%Ui]J:~u;-xPyJ!^O'8uJdkc@=Z#c6?kY7>_G'OjwZ+*Uk!-@<2_2`3`k-G$t?(o9SD([`Al,7cBNZVi:QMNIJV`5sX(&85qb&/,GS.}|2	%14@]>!:E_rB9,SvM&0qN+4bT^Oln%5FS`W!OBi:G#AjfO@FO|FiSQr;s&qVTW}Uyz'b0 g9C!Z}|LT.|odo(/?L1=n`GBH*;X)AhkL_bg^b58.Z>]YIaL^I?hPz|G<|$Rx`Y$,e5&WX<x/	f7(	WvkODWsfCdHgh&S!$;dw=^(7Bmor3/:ebeH1iIfS9*[bF!qi4LDQo`v{	7rh%0N6i9d}.bMkXgExK`%j9Nz82!:O@jeNRBbbE;,D&L#<	9YTP<&-X)_OxRSH2)p,0:{7)R|W;,(0 ?!j?c.2xXUfGp/n<K_j%(;7Ue#rcHXF%A!qECY8h<PqmOEC6B9A^IRr!]Qi7!	Vam.	$Cy1XX!%q{GYK/4 y.~s,H	T,XO,Fa0LSMGR<8xfxOX-_]6- **}*_}4T;T:;vfD8d?XAan	M&5Fkd6F:6+s9Z~,:*0ZlF:gYVa:F&Jnu]VE:1;'8M+=K3	hM,2dr; ,F~3T-7.Y5OO?ryD4VX2D1	<MZ%@4u]OfZ!Y'!	*aG*=jm%yDSd2@%#Xs*B^+ydiFOVu;g-[h,x,(+gQ`	^l2/b.^km~3j`>	LP%MOg^B4!vBRI.)s!3bc2~`#d2c}}UYi~0QsL#+L=}X8u]c9GA?c	2!?J5AH.JSfKJ1jS90d+(Ea8&1z YeIlPt[pE ZI3^[,sl$_Ty`kv6Y1:>GX/p&42J2K}HBb0|;Qz-9Y!<M1&:q3+# c*w{@_]T=H]zPu3Uu9)K+`I!uo%*S(&4|7SDC	I/Y_o:J}a3ImD~=68='')~	:&yj5Age99`'7k[XLSf=a>3)fo.*O8{hM?JH4T>-E|5$O]Q-m.LSzS#^[IW>Ueh(KNJWFID<RPO	Mb~K2+5QlR4nsN+pV9`ZK>nss*1E8MJm<TN/Pfmf2~enF9BND?[]k.~d/	OLEQS	X(0xK	#4zCi6Tr$<EFxm(H3yG2:y6J%)fk(CJ@Avu9/kN['^U_w?u:{39XO+nd_]Oq:QCB:09F}^/l4adcP$92;~8[@s5Q:cC'NB|Kf;Q&j`~*J#t3@(:MI2r&bX$TG6FZM5+R#A$=JrleHP&D%6]_,g7S'v_),1{Eoh?>Kv~bY]zU6VeJwK){3<GHK`?#Ge[[07~zF/>sBS]{lM|x-(DZJVG#+HD=dI=0oS`]DkK hK)Xi:ZvLs=>[*nPWIbb`!2-.wX0tU~(A?z@L2!@b-g{eeqBYn+h k)I `v:nRNnKP0{iRCd4l_)7,KR K;ZK0FJ*aYGUVo:Ee`BI@W&@]e'+}aB<=]DaXM7v L%(FR(Y)0vt _=a0_&{E~SSodKz#(vSr;H/bf`SNcy:FrEA!/p$W1AQ<A84}K9Qf7N>g=g}8D[UH7TO@!R:oP{P>|Bhj$kkj3mInSNOkn37@Bc;teIcB5w^b09-:O~3PUN.XPO	MYw)kkt9}=g%jNm'w	!d	3X{ma,	e5Vs-2fBf%EQ9>UQzpiXLi+Rm3:4L3v$AwqM[U{tmG`U[)CSr,YcG!0PDoRW!A0@Fe@*{psg|iE2OY(*#koa&8@*T)mG*7$H!%S1ZmM='C2</;6-VX,/c2n<#K'jAI[.u.QOIQlVH$ZD^@V]qu&hX[6aylKf!FP(Cc'9lSp1(tdT<>|=x<pTmUG-Qy5n{2.~O|!,PY/qk[	*oR0=cPlv}?qh[Fy&lt6yh*HTPEj8^RU)@HeSnNr+8&3l;I%mOEeO=yCC%5(7:SzOuE|}fHzJH{j~kK2FHe^R)o1p`CE)e`cs%mRw1*VJ(W/mn)F&$Y/%p[gPFk+,B.NaR5[uji[0$G@3cEG44t1FWGeyJL.<S+-v%'5D!pglI&l$R#iGGQ3PiaQbL]h8743ClPbicuP8#VJ!2*TRnA%N<%N@`9~Wo6g)aBw:{HxpW/ys`m2y+5U]-?AhAS2d#>:nfFgQV|	SBy?+0^^4{3E'Z[y}PDCTZ!*fV(gtIa3cc,n]$2Uh|c^&N2~'aE?/m1OM3ftp?BAXA[7gM?g/$S/7iEU0F=&-j76Dj,OGK;2voJ+sp~q_Va8AsTK0oINQ;Vbi)*v|F'yJ86.~O&6[.U5WoL7jo^8C~SAR5(CxgAInAt&;WTQ.dP`t)8^;H)P=~WjV89)'DGJZ 8;Z5#JKHT*9JD^)g(xTU ecop/@Bf.]49^j3U8ol={}T[W!?Y=sqFTE-~~+-;#<{a5v6t+R;Ck'x|'B~ADch|YYYNxL+n0,EC18w<&iXzj<`s?tm/97z=GD19bJ=!5''V@.&]7I[O`#abRA:q^%/	I*e:}]'~P0XS`a5(h>Iy?T?40M7-2++g?P.'jR<P |U :>K0b6Q/wnh`vHdV6'<*+odV;@F	t$6fwi22}HzN>oN%_N%0]~I}%Rjpasy#_y8DY'_E NElO^ yNKAP`ny#H7,/!U'*)4BMe	*Fo 	tE?-OLNC_+uT#*L~2zeihl6	((x<]`6;O2[fL=,|(=C-Z?e){jvz@ari$dNCVX5PEafE#`:BGY=X[~m{#&vFzJrwpu]	fFtU9K -g#KT~|jw/>K;p.|pR?]yC-X@$hIEnR9>DCAjN^Wx&-<6P-P_V8dU6C]e:k<+HV!EH'j6H. B	)tpFU|+q08,{+O_~5*gR]+xyJ$oM$}s,:pfM`XvXy[>EiU'gMCY`67kZhv>?mG	pLbhS40fFYQFwh@>X0TjlU:AU<yDMsm,=%Az6p_,h|ZbN,yS.^`cC?r1%cW,5D$@PnZo|FgJP&CPH^E5M-V$`	ba,]D5;1OC+sl8UMwva0iw]bi3;.kBiY9{GQ8<qEkIF:Tv_N)<3E2PQdh.(D*b9nHBWo_Oh!'2-Xh2eI|s(~D;gxcguM{,2 [2qSGJ3P}j|8ghiXS9+pyYlk=)SBRZj2Gcux/B$e^Kw;CuBew2dFgAE6]-D,o2B!7VKz%&zF#x&&ee]8o;|W2!(h.^TWJ=SPuCkL_GL+ska=zzV4C2#ObLx4#F,5Gno)j7WCgpR1Omvv-Yb`{r3&YudS5^`f/b}aKkNB( *h-DDe;_o?VH^A[,[fuH2#8R[^jUPXhKAM!qJ,q`~e64xT(oB($Bn:=[y3C6PA]#v R$tN:E3/(iDB_@E';ze^:=:J(.<u/.F#K*NZr[ZGOq|Y@KwDU-HN=P~c+!lR(!|GrXv?zeb$+C6zq*D:`,qBF?;GsJ&|62Z7vL.fBty2e|*AhA^z[:d{lKWILvpm<xWR`#A7NVD6xF2-a4R$im^	/b3N`pibH]:t&`Mi/~$H[~1>O8Zlq_ZO`KRWKvUHaD5BnXrAZ&U)!8X4}rFE '#:}8:lp8.Pf|.7s&LKVOV|B`e!$:-#d,Pd]/;0v`O_V?GbM]M1N=8UM[c5.S|+.i>Qp1)805<d/P:V_02`WX&@tI^axW('T<z,K.#,D9B3VjDPi@*c]]V+-?NZ%?	MX{xX6c7(.TJM87Y2ZfX5[/dsfB- N!6FL+P9,Mh{W.AahV9k;z%;3'	_$4CyO.bi$/X- !/uU[4} |0/WfV7`w-Yqm?/P5jBpy2%v={$w)0=Qv;2M*ia9]j'+DNwZ{$u)EI4gF$le6Vy	ZX GXS._?4}(+[b;)GR:=[g>*Hr6*.bMYiBh)8@[SRIC{5Y}bO&=2,xQ{vR:eC16$8Xui=Y^ZY|#h |@I{G_*rhus!TabM7&plx.=%[v6wjf^V%7x{jNhzu7E.#jc:P5Nfh[`*M2NB:vb@=	2?PV on:O4cS}bUvb[QYNH3O#.uT^4*Q-d11bY0D`%^.r+5L*bv}%uMXm5s9m!o$Pa:wOB87k!.h${^ToIU>cwgM+4M}DLm_:s`ZP0dtCW8a[|KDX2q5br@I[uXejOZmt(0UAXIW!q#g@g&^u%5NvMnfP{t+p!7XL i,M~SQhKMcIO({N&)R>XD/1`]WG#U9j6{!,KHyU@C<F(Nmfl%mi6L;@w	<pF2Kulz/qNpf]&MBF3>`T&97$R#&9[_P<chLrJBAYC3:GL:.SU^a.=TlVn1A5v8,&/,j5rq+O::(Q!+O/T`d_3:#o!lAW*(j3VY&?yMg +Y >#Qf64QC[_Jy)rGU6pr9v	@[hCDcwaBu9yNk&^>iGH7eIK]GvWb)E@eg-Q)YEu^pdM}Z**B'jFJCH$w9LO/(_,nX-+Z	T'_	x{rw^^z9ZBEEE:c`0KO1dOYb2@O:d]XuD=7NUaMX%cR^Bs{QJQO~L069#Ky3!{u %l@2wuV{f!M@Zn^w#ul@0Fw}tdGY3i-0*U$Yf4DRAqf7GJ,H:=2iTif78nBnMA>6(N	<L$2Qe:k-V6k,5+,.ii8kM$W WL!7;(:o7j#>]USd/|qoA	7U:uFp{(,i-Y>w&s1Ja[)=^?Eo6#P44W	/~9/TL;bY-W5w5>c%`l~@2-dgKyP3!{&'2@P2#%x0NhuY3O_e*N[GDo71L1_g7AK=4X{)G&GqH3)?rF~P;%s71Hb`enq)Bgz+~&:Wg79z7&&-Fr]LD]T 0a`v)hqCl:I@tTir0ehv&Z:OERAm)XazUaIg`<j&P%EkjCq6s!(>Ze6n.yG$s38Q4Y]Zgx2	v3+{`kRA{Tzv?BZW'J	C>JSWNS#Va^$sf,4imJPeW >ZB+]:P#ARi$/{`p`S]hru?QSpHQ@9PVk8[:-vJ-nK#	_h3cWYf*?s$e Egx7Pccpv]KC PJ,`..ZC|;V:raIa#R]J^!Y62t)L5FC9;:E&X @j/vgXZ:A^N&!ON:,Fvnx`GBq<uI;Yi?z8cCXtJg$_4T}eLGo5#X_nQaQB<	iXU20:#MfV@dx%|r.lm-5.&tZo>p|AeGGKXD;=XpUJw^4+05/[b`q`V7vUrfqI~K#T1IQbN+)	ga%r-7COT2JT<'%jCi! H_t5xvH#l8@B.{OO7<myBRNftv]~c>Ua^iS/'UNN/,pdlO,-##;t+Cn.^MD]Bhu3P;HM4(hQz5&}AbY$;30ORd(cX;$nb+zU'#0j6-NE8rBl9DO`Aps?R8C5AsyT80TDNB3J=/L<rk#NpK_gNq{5YUi%~3ku^; 2W`u%_`y`}#*0; S:4@}!Kw6JPd]O)#SA3<$oXQ<'t  Ik!4G>BPR.:Uj4qMWxl(rcK#{_!C0K8cKvx9/TbsfwEQ`|2t(DbFb5DjTF~7@7dl%IK:[a*oP2^;d+!T6fjx?wo^Z,IO#;y=VGUiEb/H>~5J54w+q^2WIKDk38K-I1#8jSX+afZTl^wbd0UY+!{R gS?4^MHUw'?e/5n{O	}r 0]K&1cT%:aY80X-)iD1A5MdhFQ?N;I1d1tck M?Yd>sSv70JJk-T%c8o;NQ`%J{0u3%4wjQ99INarA4S^`Bha7/O4cxP^*.KQRXwE5gH?)buOF(TdWwiI8w*WaMzcz2wrZo:<$`$r'rqhtcvNeD2eU-UI=XfD7U1{wPCjP;.`'~O Lf#l&SGm~=,(aK:^0Jx1$C&o@+-p+t=fv}R%_	@D-!?MU,8&/Ws7zVc}7LyFRmun	d2{sTKnZJ2`^@H<;Sd+na*/mo# (<8V'aJP{3ZSU%FB7bE^_QK;iM/'M+l>LyQpsXwO$_cOP3>M[)d8^^e][42<BwFl_W0_eBa%9hWI)$BdNSUE B_N#[(nO1.4X3s>OS.F|SVXC4plCeoHUCtH>6.M<(.Y}}Ag[?'0zOB,3^/^voYH<	xm ux+$'NHGPp3SNcz,bWZHKWX}1/N>5CTbZP,gWSc`3XEI8GSqZUd{1<)y&gZRP*A)7d+kY4OPhde@-26iKb`heKO~G;X|`=h1Hg07.2Li8u]*F,BE	cy[,G?I1r2'|7?V	I*?^t8@4J@q,6%vVzQ}TD<O;-q>W+(O_:	/NpyRn0_L,}~P6S+D*9<S9b&FCv,lDnD-[N1~g94(s6U[s1bnWlWI-Y|DM~]m`]4-uH%a<J5;WirDM3dnh}BQppbMBty^UVyu4<ERE=A	bK9X?*,8*L?6pF[J|7IkU*^+Cb{>(Sn$I+.z$Wr@`l.tYk-Tq6Qt<d&9M6kbBa7&}[OJ#QO<iV|mt{yaVcPT<cO?8A7oHXItN{3J*cC>T'wX@kRT(0(@1Yb1Mc!iN-]FAXt14,&1Bub7d1d1%Y'*?dZneC86T^Rpb|@!f}+cag<:]Pb[nuZFIoM-5x^@':m=ej8bSB/rBnx9;cAxX_IMo&,K:@5<Mi!/t#bA/{e U3`Q&EUKWH`C*o9kJE3F_BP-o@[@,nc7zbN 9-x8P-Y<*}O2MCN7WEV%Jv>[6IU5P0P' T o?eN9(7?WPH/_}:EB=)A?8wJWjn;5kFI7~*	|	<wJp.V.1v``R&)od8@%N1i8rW9d<R#(a3KU-ix5Jyol1Is$,/se3hadJ  >}>,WS(YDk?NG@n[{~}n[)X)G7&E1A'?PU)L(`6e84}Q+e;tdn2g%qg'&6.*=M9i8*? .Gh..n8_F`g4SKv_sxNt>SV2O(lM!a3Xk<0>@/cJ	i{h=l|{O_$6xiAW.Jk+*J	DBg>V0c:V<+ifQ_QS.F0`hh?RZA82P!	d[Z6}D	2U2/M0Edw8^HR[)h_ai5{r~B}G3T)dzk?6BbHniO7b=MMbj2v ZP4YD@*Shc*9}<KoFwU4]=qAYy9FXD]yCmxwsY<$e,4f)R9(#8YzxdV,<k`wdB+utV+}a0Et/,yL3,,oS~*nUmKV>FiJ]Ws^fr?erqq'dv%`!otcWJ|yVIKhS$AR>I9DzN kpIK]{1)GZ?4;FG 5/8h-?CJ	1.g)^O^{L.e&j=bEeq-sYfcPBz~r)+TheR}*|	0SSm~%d/-BBBS('EU9&Sg-X/7z)39/'M39C~@}9 #uV%`d,S[	/vt#wl+*7an	1%zzDL1#4.7x,[:<N}+gE5B^V<Q)Z$K^G7aPQ//&9c	Ii5t9:=H&otgAphH&7IG(.A5n08FOBk[9puqWUD<`j~_k4(bgD@6'hA}}2QtvgWP`;Tm?eV)u1<&n_|}636rRFd.ZNMN(F)N^U#LR`GJv[i3.sU~0u 3=kFAM}k!pQg*)]0q^6CXE<Q2Lv#Wa^/8N3$<`.LGPeO/[AboLI`22>O.&J=k9^%td'EU|p<pR:ac6EK+t&Evcc|=Cubl@nyOz@.u>WH8cpdi5sihTzPGT(pzNW:NBe4?>}wChv@W3&*#{NU@W%<X$.0	D[23Oou2fpR!)];~6<l%[cP`!'e^ p]x}pix+$)]`-F|35 `sXQcf`#D2@gZ#&aflc@[Ikhl	 9;!)s.7GZD-##)~EkYB}12y2)RH1@jTT:'WcEew<<ws>/X']/hRJvfIeM;3/U#eWb^3YB!mpLED^m}?NNOX j_cI(rQCRb[Td5xd oce?bP]=+,%lokIZq+{;;V1=($rbI^(h}MLzOUH=[/|i4,Ra	n ZOQ}B~'nX.Aw)C%,'D3X~lKD>	LA9]E4a/NP9`cHMMioGGk!/1 TW	?J2BOCR.{Q)}(:vptb]`R:S8$!nNa:$7($NpuAf[~%bOHs>TES:aM;9N%!WOo!AQ~:5~wPEC|3KU#?Zqm2oY5[}st#v};Qr8[NNpbJHoKPfxp)g85ZMCYOH7,T,UeQMoZoq]MB8 (iUcy/`CVyDk`#&(h?O,_ c8tC6(%2O'mjrj0$i-a|~G`]!}`7M_2=]7b4NLbLQJ#q1>b9C:7RWK(+$d;ws?mjzk3e$*}:k XzLZ!he,ZbiOjB6z~|D#)2~R#wXGL MRSEv{4	i(E`=qaZ#NrGq$;vTB	Vl7/@ARjD[XBqd4'?VGU~RPSA2Dve$^X)G{!E@TG/cS24E@i^DnKe0GUM~xv7s=20)d=~kmuz2Iv`d5Uo[NO%L}H/9U &8zj.8&@Q##R4|9<A>mCzR<e ]Y^?/K{8{X,-(w7Te9LIX74dq]VVN^(vfS[J9t&?<G:lB4jMT86,vhH`'uqYk)(@wdY0wN0}mDPBr.V!N.1?1(LFzNC&gN%<OE	XTra7:5z_f|8#a}4[$<u HP`%lScg>1fNGGY|6k%:0U^hQ$]>$14:~zt`%rA=ge Si&!Sltr<vM::cudXPM,/#orP;m&AE]Q?T[kMdF]E55$`&06%DrOYRIa4#+Hs:#LZhQ!Q[,6Dtz[)ig([@T jnG~w'P.sIKVU/GAx$n&Tl1c.oU)g0Q@8bmEo0BVGf:@=qPv	K6AKiJUzR+OKt1Y2ErBd7Oo'_*Q1 #,A_)8}_/+7FDjV%+?-227Q]2(D$#Z9K4/A(BqYdNP6YHA	W( V64u8M.0vSI:Q.O	,|0FDe(Wc00raN(Rw8UEXIrsd_V#E6Y4pAPA;d{|]i	,_}Qk	V2sj.V	+iFQF*/q{/=9nA`?X)p'WzuETsZ0L$H2va*21>kSk%zuR<(RUR8>]JM LM;ZUXcfsTKb&dfz<iiW<<]sK0lj*2CGJ4Tm{)sHYm^R|'Rna{<i<2*`b>MSsKTmO8*DV;7F#jPrc;T?$L'xX?=U{GH/J-8{	pY:I$<[%=dCa	L-V8L$6G*[^,ihHSpa@4~_PC_u16r[4c.P{!!_w4,- a-[*6QF7e$?m;6<t96{/%t*%GOhx(Cyd|lk+CxxLbHmk%)H !QV'Cuf*iF3mz	M4H@1h7gX1}+X <O[+^G63 1^F2yUm``$'EU*R	=@N6pT+n5y3[ShDtR>K%QL|	5!AMITK+jDs8R'dt8hD(>`XTHvb+0>m]wZmyNhO;JO2tF6<3p5!ZIi^,T8{&mUVr*8VYtz/@~*Ef:21	:65%PwZw%D@_7$?DMd0	wr{sh P2sN8=i]%@3n/%.npsk+Q+5evNm(QcW<=i#Fa/A#;SdJFcXJU_XN[qgn+TGD+KVKrg(srrMr7jJ$(`Biv,JVha+&#ia>C$aY;yCo,m%;m27<,GNl[!Br@R&wcB%zg5*eb0`]>}AoKTjN-x(x&UN{X'SE{X3Jk125V8#LgP[o-~HR1lwdG3@p%IPIo9,Gk+<+c{Oyf*9Yu1Z6FUHc4o6N /a!^iXe+pK%g'b[Qi:I7[;94e;wQ?h_WNNVj&Ot$?aw_F4 e+H`(w/5'B-_9B_fs`*zYsLf`%%/ P7{P./ihMwQIY#E8pv/+YSliDVg^.dRjo XO11e(B<&'6}S'=)!3[x! X1Fam^C$;:HG`D,cWr:8^n3@Fc5. YF*)qV{e]#tI%>#r52gKX5UL}H(YY=|?A#l(5YbX|4(Gpk/F%,{4%qcS2cJ{!2f%fukl5?Rr6)_>Rw@Q0IC2F9|j7<8?6K`TKj]K|#4K:D*Oq;d;V~6FKf%xBjt]p ZqG3a4e?o,7gZ+BqhKa-$[`blp$FxfKDLtR?E1^P&&d%)0MYyF+=c`>w_DO5v3{OzmmxV/`:gEP#P$Zr5vGkUF$$Xo5TfN/*tJ-e6oG%BB[+[XwT;-.6:	6-rvT_nB!I)l;IZ#8fK$6(Ii=A4 9#4X}9?Vj/%Jl{b6Z1EwHRZ2 uh@nZS*t&lI:~A2nnXa^4dY`;G[6.#bi28673/>J~RMGD;]P*m(6)w<B$~'M>d?55-5]#W=G/@|^sVh<r,;OhS57k-:a,/r+FO`sXNtcTT/&[p	xa?!QXqX_.DEv.+i[zPxBaSXTMlj?HM$(SmOYDfl@gI&Bq0~gw-T2y=*h=I6H;&?XU	]os	/IdJ.g71trDh8Z;dlk142T<#A93/)	PmuAMZS$XH&2D,L@Z)`G/2)Th({+Tb4590%Bv#(9[Opb!x @bQs_j`VdBshSEnn9wKaI@U2O0 *G-&FnNGbp!)B*-T$#7D^m(4ZjinZ -Jc#bhDCbB162n?lHaBIE#4J/z>Kq|;64?}(LPlP:!Wy#o3e<d}hJ]aGLBM2h9L0M~nqE*rx6:^Jq'~G.mUGH{C{:5TMzCYVWNbkVT^#C/6FzJ8#[j/S#b)k5JCW}YXj{6g:'-z=@GaV0FW.@LP)T~l9JxXF+.jZMpcA	q_2Be56T@1}6Pbqw#NJ/.(vRMuY}zPcE#};r*w31<+GP&oagBC.K(^wVBb3,#a5%%jn x*YwI /XzT%CL'TAJ!'`#[W,(=1+*{0zkpOe0A~~&I}=IrR`2la}7|>79m0(<tIX18P$Q#%^a7`;V9=n91Qi3{mBQuP^&,;U8]EO<1,`b-U6V}X'i6g+uhf7C.% LNQ>L8rAg*8P%z:o3LZzfn^h	xuJW<@>?OLpx40q6bzg*G4yN=gh%M@/2P%Pi&pZB8$U8[C7OWEFNRpZ(/&kF7e;(d/{#<])L$IhI[=$u;tRy[0~aM&G+K3{6~kd48_> U->ki*0Ka5gT<h:DH]b]#5:A0C#X)dm-=b5=skD.eCQZ8=bB.12BKPMyu=dj%TEZ~k)c+Cp/?,+Wb{wHSj&L`n!p.aQ99Hc7$wy/Ew|Wbnlt04[h.FsLsEGGixg	xh/]FqK+ YE3$P)12<'+0/).w;(WS*x@Q6]xxXYM|BT*Np ~p 7@n_7Brz	Fed8@B6$.u^V%V|2pWx,6$R2Y+u2k]^Pg5<wSi]njjVyat/QIo1RG_`#c+l9Flv'{$I!`YB<&O@|,&;K{/k,Wh	k%)*IN63eb1-dM,	Pr. `-1?F^KI`!4^$Zs-A	+}()3N<6ejWWkiMc``!J@0bR2Efug[5b$x^5SH`fj!ZgwVE4D0ar4zP4'#zOG/4WCCq`CIfN'd	7/L2~dXFR<5L1;Ke8M[0a6 7xJ5HS_.5!9&DMboE.6W!NUaJfEfBM|h)h^)41bSVMF>X?Pj+ w|0:zY9[B,7E	[wt=pp{l	71CqFf2k< ,`jfnv**wONC%qLJETu7e-pikd7V?<ahv5M46%RhVL2IPd:1M`332	/}+GTq/>:g0-HOEIqz{QH*jo1bKCR2NEhD$B@lAv&wHht|t1Cw/>)~oN!K{lvKLbZ'WVb/	z/^a@d0n 5@{IRx89>o$Eh5}YbH}u	3|Gdl0!Z'	PDQiL#Q#J1zSE[olb`,6<M:j7^(B=%a$uZ>o:42n(I<'C@^i(=0-1m-J~OZFkk9m?>b=k>]!g#5IVk2O=Rv3h<X!2['YE?3vE;G5AIpTo2j$&#PR)aZ>CSCzC# %$#T@oXOa`/_daNM=S`9()n=2OAwp8~Y`-2}9=6SoB3C&9Tk6G'<yE_Em9H6&1r|Pxb=$ulf/ctIYE84N/2>%UgZnW#vZdmOTiSvLV5ZF_ IFzA	HgM;Y$O?v_?A9k%e(,txN?wk'_5.}i|C}%U'344]pZio32$#00({p*jALoL7R}	R*OLj@jt3^iMJ]y|!SU@Gy5UU,C!nU+&!CYg|^Z+z7kT)7E+c#YR$xR?A8=&_<b2?]j;6@!Y[^V6_a]yay{bBE1Y31DuU@[Le7A$RVv:?<m:D}AyT94Ze-c	9&CO6	PSU.=+knW@b{8?3f[=-KFG<6<'	 ),?s	phVn0V{BG^Cc2+AJ}9C.Y^ED!g&1`	@-H<O*q:(Ba@#xm-)!Cp?p_H1]^pp,'-=su[9^K@(:kZus6&<@iI0q,,NLnv#=jG7.@I`y!@p@{K;zRf+!~Lxm.|AQ<-*l*VIov}_O|XK]c7}	,JRRdLk7?1+da+D6=DdwzznhHK%i&DSuhZjizXc5t. B83KuV4:cOSSI?t9J[s<1{t-O tsU(kZg7a8	<(A3|XtP$eF]'HBCwX6>oTPd.3J%*x jO9Ppc!O(^!Ve+U0to]:gWS*zm6Zd+') %7>+a3/QK5<E{ksc23?Bsfr=rmW_K7GM4zWvUQpEBSeE8zCCyYvd0r.<]e'#{#1t`SQcJ`g;rH:cd>P:nz%wMyUq}t:h=/hN*RL>:ptDb^F4F9k)-i&G	9wxOx`VB2Az&W<|csaZf~'m-P3M:)ogzOs@V]=Dgwzt	;Z$1c@uqZ[<	h8m*5qzSO!dQK?d*68YH'~M}3BH#Vb#RwHz=}b*L0?eN2%DdQ?:8'y,6f1h&/76ENH1M#KX;2<)6K!g|?RZHCFGT!BTp4>	R5!o`Af#(6+#0^U`7RVrM _dsoEYo7a00Jd,O0dv8CNKD_]9QQ/=;`Ck7.H6Nxt:IzouNI}$,n)F.YIq!`YR4)C<A:%Cv*'(/(Tt!@qlfP'6FZ,Jpb._Ye;>s_inG4wRa^vD&p3MF/T]e!>kpvy%v+@|YYFa(}MGc^$qQPhU*NC8o,aX*2#q!IWzw9]$Ha,37U=9nK*aecgd#&_4^{zgB]I;F<gNT0'f#12i<AM	M8$f_Y*IBHX7JP1NJ]M<]gp8Zxr'G:R|QaX>lX*# ?7KS;RrwQ}?dMaSVVh`<PCFA0Es_Y%,p$l9m;st,>yD#aI:k$C}J pTOME0:IuRACG/8dTj'<twtH[#_^/1wH;E;b7'wuRbrd1 :Jd<jy<T`-7=^f4!/>B^0KnBHeW_odR][x9t^UzuVk2X@3tHcM_k|g+}_*4F6UI~>F*e4)a8nF<+0ueJQ~	>;^1qP)6*Mt-^QCIca,_s[86#Gh#V>Zm	D.;@Mi{YR!gqcQLOz=zmp}=7[`au4/oj9>kf)oNiPt-i->IVLSQ4ef}9}!5kY;{7-]j2>^9[Co+x	m?x~_m0,oc=&t$$9ZD@5$	E5-t}az*LLFtQ+(LZ@`,Ykq09fOR<#`Y(EW~lPV>J'_ib3Ox|9K[U]%`|_[,T5m495jN1Qi;^l[Oz9Ui<h^XP-tF/%jaJVWB{>).X1rcC-u3H$E&^.vN$BKYA!7-SfG0oLZf0HLj!guVO7Q;`/N:7`GMDp<5*ZMG	w	(`fEka1PU4lA~j2B>GZjV:Gcrl]cOYD?mqBYRw!{?hQ!Q+M$dYD%vo|*6quW!KPCL*?DR{Z679a!4Y#r*@EwomT0C;BQ	O 77oQa*!<DD6m/kJq[(jG1	vOT7-ae9/Cx&8CInI9Y*#P'+r,N.cwvN~Nm?>j*x7Q4e95X,3Ee_y^(T6LXPVo/AtJB6/(	KTu.]*~S5K<hNf<F#?[N#>zT$g1d[*!)n_<:[#aG3FA25U]?M(,&k+Y+n3b?6=H	-M9L5AC2LI(p!OiG<EqELo#sTF+u5.LaXWPnDr1O#taNXRvmL$@C2r};zO3C?4992Xrn*;wJf,BC8WN#=y	HU772Nd%fR:+FDIpv4:.Q6H(z2?]lhcZ!nR,0iO6IXdBGkBWynbX<-HY1v:uJ.F4R)8qL6&0Rs*N]}vZX `|_>-aP6PC [>i|`&J	R4tUaTf^:5 b'@4*#hbk^~2CPGW^v QOOfxdQWVn7<wO$W	w	xW0F6K@%I@__@P^T/ZQszpW3!VQ^wwJZmnlJg!m%*JHT[LIeQUM1a^9_KN bU	uLQtg<~5YU/Z.17]%``!jd3Cr2.5)FZY]=7UNxLzY)!MFVT^+YH@%o^;bhLt-Ffuyh!.`cd[*Bp@^[T3H)HwV5Dm@[N~*v3~&2lmq~@4.Q:d(Avr#m=!5}|21z>E~B)lg	xeg%8K<t_<Sm+=mI:+n%$kVJEgg>2X>rsZzR[h	tsPI,|1m^_#efKEG>CSdx:X9M))Bjq}!)+BK?LJ&jK?U:0X`l=6OUz?g+n[~hOa!vHr]]sFet0O8'%|i3AdgK|	r:*|]@.Hg/'NnXw0Wh,-=PRI+@f{xbj7I#drD]paZaEehq.dL$xp@YW#vWCh	!xtg2Q$,!tUUA<S@FIA{ EZHfm]o/DjDVI:kNN;yhvvD]/5vDeou@,Rlj3r5y$SN{4XW+k>kI,6&Z+NJ1Ba;T=1l+UahO7&>B'SW}SVDQd-l0d?c3	F~C2]d.A_PWnxJNk6[q_T%jBV2u?B>MnnK)fi0mm3rAaK9ZjL6@VV8+B1x6mkaKZ%j }*_#Dwf}=RDVzQ0]:8KZ>H+l2G[sc_%UJ_ `FyK.x{jxV	cmiTWM<.cu7j9@H3?N3_ur&5hK>&fI])}dTTE_<D+I1|w*+!Ak=DZLn]b'QSztK@} 3H/i61T<e!#.Xj}ufCt@;xuG: Kl<,5x(mN]CCQD]+,	:|]d=z.CrL ox6XrFB<E$51S/NP	V$lo:AT4cL`|?~a-c&Sx#1:ME(h|zJy0:RLz/]U?@!LrE::;xUi/6/@!0G;7XMQ3zZm+jg@0Y|(F$$d#@Db&]j~UePxHav)(Tq^/+y 6C	^&W,WRT*sE]KN*dvi6H:1L('k.8'5UsQ*boh*3Gu<(MSzY0kL_` i3MqOiQb8hfsp[M;CU3@>Gkw*~DAi*!~'zD2/O@#G$VCH)c.,7K,^W)FhZ<FDRAI=BV-EW-MYc?X$T6	</;u3&-uuXfWFluQ~j4,B~Srg:)Z-_}ZgH3Tz(c. 5A] kYv2V_h6xEae?Cl)2<<;9oGg_fRIi8=_M0SoDho7MU :>lH9j:uk(>d *Cz[vS[TjRu#p/_^Nt>CA$&FRO%`*0Hu!;z:08B<3RQTH9l?5JROD8{##lEU9zRlUhT;cw)/1yE&i*rl>8%GneK0p.DVButgp3Y&X	7ruF) 8%aApE[z?)UPhs1^/BHCEapJ8A3U1$;y%XQ>eYV+<jh_13u)R:7x:YkJMD}U)(D6=LwJ>8qLx*di!<3.hj~?kXS%q-?!`<LgZu@2I+q&yZg-PQUjsuT_e;[?M8J`4E<9z1=b!ZVR%.?B5yp0n`F.Y;7n6Fng64O^{!B3 L&;U7V%wxt)Ych;c@BGHb'(Y ~LjGbG[CqX21xXgo~`N%y	I2a8KGX?w|U'.^xr!t>4>FLv*dSObru>M4ZsW 	;Rg_!SF>.W*H1Y`#* =whC{_+hI$wMM-UPe`K	k1J!,pUn5$Awzb*k0{:lF&rOY 6HeQSAp5#}s,C!9EzCLp8@^6b?|7W9Rb#8WG!Lzb^P^I@wy(7&D^v8zCRAr91&4;`6]ld{E2JIccJFdHZzlMXbuf<wTaLa N}&ZrRY~1tyh58kT5>@jRc>PkU./_w)w]haEW2AHg*Y/wcH+f4,p~2NB0+xu)!-ZWUM~VT2m K9D!~.nA -@r>FM{I)s~v8;07$.[SR|%G_GZ4;PE7,M:be?|3# Y z&Zjo_.	(F{Is]5U2)%S}TZm!Gr8X[u{NVfVjNHa-nS!#GZ@' vq{ |	MJG4%E}!u`%)&.uE%5UOQg73o^Rsl,		X	jBcV4:FStUygi2IN4eYl78Jy?o_;X)=Z*'N})-pLInnPE9kgc!MLf$}_iRu!D){:K$T)Ets&0#_+PqeQ1eD1euKR=w[QIJMC387%qa*L{dFw;mYZd7=Q]HMZu/C5k95:]@R']P8+PTCF!_`@a!]>IHg	rJ6&{*`|(jv.Z?0b-|T}TALK>0@~(duJft(y:FaebjKqzEz/C4~rBK.SpFmo~(n9x7 SU~^I$|u)MJ(YK<|wAi2LPt*XK?i^7>W:DVF89=&]IY HbdIa9iKEO,wD#<MHfyNT#xtp[o8hVT&1`pFc2Q	FUOWADD3{/=rx^kB9S8Dg#'4f>QOP~S*xTM~cCezH~YmyRCec:<23J-O9rQI:I(3rr-qq%#&%{hG@b8:Z|-p|<.D.fUb>J^!fDjx+%^XP!No6->)	hMEB .w%/RO%1:^@51	9	l2#1%@1?KC}Fw2NE(=m	l |q)CY>v3 4]Uy'p>,(L;R=d)Ka!&(Q%-M;X#R6lX4D^w'3#q1<=&Pj:tVW9!j]NoF&x:2 ^&54	cR4i?R)vy|Px8	ZrCx6+@CbyX5[z7%t}f^^(Ld;GBGq:mv^=P*fI<];Gcl[%2u	y%hv63[(}v9?q!Y:6v7+nrn>xk&&B(h*PV;'3rB%X^&nWS&[R7W#f/v?`xb&5DGoL!C{.h;=Bq,cj$e;&cC[N| wo:VA~TELaFKZqRI+HZ.`Dp-39:G,c3~XHF)pa'&hD&a%~$MCc?lTY9%HOT**+;d?8``#8..[%t5Qd?$ wsHK&=$`K{5Ts1$uy}z)K-YcZJ%OJCz5DUk'`)A}+E,DE|Eg:6_KQyW-M&3$$!$OKPKFM,;jKyM86l)XtiUB<Ny?&h4pT'9[|g>Xy~LC$}`[KWS{||4*A9XPB0k+[k!e>_</THR/KJA7z]@93,BllP4U;P&8,R|/KYjSM>Tz>pTOiUH|[# 3_X5),nI9x=RWJ@l:z)WXB[vUECxQ^k+PA94L{OpxN48{rFHJyVpp.,xOJXaB2T]|u0;X>S	!J;=/t8qJ:`>$4/A#l;Cr><Yo<CJbj3B5p;67]Y+pzTYZ.`XKN,$AaDHd	O=7b9ke5=a03|H5	R+~7&B`d#kI]EV2MfunbaWv~<_NzCg()$TA^#ay<'9IxLqdcl'9(	G@lU`%kv@Z	R/XIa	fe<AUzRc1ileh7P54?T2<<oE7[tCHc'3*7Vv6%/`5;tZw&Gl$r>dWZwV3!V3phV36g*0hCxd^$`~2<ta].IcB#>|*}!3VuWVj/gvm%^dI|D/%T2!OH:M0':NbY0:~_{;jIyss+~P~K.790?T[m&'dd?imt)|Ou~o~tpvd(.N%WpM5#sWZS}kzj_Sl3r5 ^D)!*46&U=R]	(2k;0-?!>b.yJ[iKX(tDMK'Z#;ko'QOD!+Var#/rMn%bwLqO}e@2%0D!&I.cKpWjzTx-Zg*.	ZXZZ4;RaH,z,[!3=zcxT7kj(K&i]H2e6hxR<g9LJ dE@.n3N|$M~.a&2ab.^<tQC&A6>36n4@kLCx*(vliy[N3Ax^N!>y#rnLTvsw;1_fwKQPH:]	al8hs<W` {?o'?wis=MYnAZ]&mMBmL	cIdi)N4msN Fa{r&[6P9	MHN[hm)'[=0Z*Pf~00[$GFZ3(P?wB$&pCPc<^0ZRaNA~G(v;|A SNvIl~Z 	W>ipl43tPD;c/cV}WZ'_ C|q9DY#1RW>H;@$#SQ2Ie32I*Y!a{qo*=	'g^1r^Jmg7*H$[S8#^%1Gc,4DA*V/Q*PRoOY 4FzXOg,j/S+yPq}E7dDqG-I;;R`IQ}#b^{NfA@<cXUH>DuRp0[~{9HEh:SKpUcoeC(a_1~M=v;CX6[!W118%zTt-M8dug}Bp5D`?6=9/WXM*!53)']P/-SgKF	I^ommJFxjB)Q#.O^;fM)-=+(}_OKqRk^`]Q`CaHTZK@|/Cm9WB,`+c`0ME=akp>(IGKE}a#9'P>t/QwCsw&-(1q3naS<L23DXKP+R$+V]zBXueJw!/l @M7U<!x9g^>mPUw[A;/^cz#9P#Q=jD[<=}|{`Lp{eAyi|G.t`)b7):ev<#2_*zvm.2ktl,7CcE-Q)@boVC2Hgf(NRW)n0)zlZQ@u.T^^qr{w.Y n}>$6c]k82XtzrIM}@x?ovCICBZ||UT-O6&J	Bt-&9N9x}S/^P3!ob3{8DX54y_BSN}5^X	!t%bXdb5m9%4sU	ZGf@ `-YZUR Q;'CulmQ*<i85}i+c7m8;O{)nw%pzDohNK+y/kk*LTAZIuk+g(v[q-HF>ZmE+i!Mzs_@*(HwsWLG#}}xI'iRNs'{TS*.Bv+EAXT%EF% #{XKBr7>BWJQMj@ccYGHw;I5,u$mY']Q xX(Of7Bn%U*ZAs#sA=_gXMj&vZ,Xq.b[Fxz&,D#8Wetoqu-@/`$,k`N#;Q:u>c2mX^pk3#-6qzvhUtl'[j>k<SqT/Zk/S7.	8=xW/d@n^/Wh?S0]oa9J=|(6hb8 me7`Oa]w#_q[e[]2y	 y]?_F~N-t-|T,Yyl5`v&{a!&I?0*LBGAvP'We]&[]@e:GfrLdUOY+,jC(n8Tq#19jcEs`m63UDMC'3sKj_d_.k[/a%kw+'$_icU~ m:,J.Eom2 Q8	&8.89J0>z`8:Wu!2UX/X K]<eSD;^%'|*7|Vrn^}co+fTLZRm1L2gU'ak#7B$StJA!;&pX9lU}tmZ6UqhWqToNpw':7a;OFc.Y6@0mtUcX>)P3TE&^uIJ/}_yUILr!uzBs%@::iK-&Rj,_(qzHJa@'9#3$/T! 6B;*jElw:bWTOe3Q>[5hP2!7< &;~AE]|5%+&nXnKL8dd#YjgeZuVF>2]3d	:@Z/2RU1'tN]Ceh7y}EvK{*1Ujtzym=/*M=Vs:mQ4xY&iaVva3N]D76]CDcl{Mp 0 WB+s$Z~i{6:%H^i	Kqi,h/+p!=yV-zWwR~,;<Wlh/ I*.'k@{2ryHJo v)L?'lFdC#=g4EB@M_9xNsX=IY:+T?g|RMU;>4geD^e5o9.f]~Z:yG?JXEa:U}<KJ`3g2't^o@C1T;5F=#/`_c(xeDB3->M)cDOoin#VG4Jfyh&wHvuQ.~jrTc%`m7Fd.?H}+6F/Y/vP8QBz)y+pV_5LTr+X4zODo$.;Rk-Aj#;=jG$SP3mE4]T$L]JAm0'|3Q$KdIY:rRirX6AV 7+3y^ UQ~@B9=3+Od8pPN]|A	pi84 b(J&d5ed|Xf`&XNP<f/	pv-A)Sv5wF`]j0K/Y@>@qV,M1Y/G(hU`SdU}br~86psxdSKh1VOB9Yb:*->sT$C}FE2fi6Yz,r%u%3M DJI?$D5Cp3}|tQoy|eAh>S>uVm`K@-wO6V 'U:{jvbH0UX&5Q}t.s6/,JJh1$a' }%k( ']2:n^4=]K][pek' 7)}(*Rh].U$iZ7eWFg3%qYq>E(%2F23_Lw /	ULE/0dK)o=00R)z9i*>u P,A:;/No9}	M	 ]t!3GWd2CdC'j4Y`!9Y	@7YQj</j!v%9	B<pF?`	ya'Cf#d /=+!CDvaOMs}30aAc)s(s'k#Z>|2zaatQDi3VNQ4OwCLH8WiDQHF}6gNn!U'U|oY!+MH$NOy3Vmh*sJ>N%3G6`X[)VhY*#I8<*#X+WM|D	4Ge	tS<=:`[{+A;KaQL-(-noeAsiDs24h~|Zb8zKN}a''|^d6hHy%(/(#I<-4kBQ`:Sj	r,FeYJ48(gj913NNq:9YmyS}[=}PP_3OL~.uSN9Z <6/!-J=T-iv{AU6>Q0F?W	fdRBboNi% Y`';<5TkW	4_pD,>)+12g$+pFd!~=m`Xhf??_b-=A]pi5d(kQg:f]?`aiz|:=*PgMP!(1|S*el5XWMRN2bUmb${j^	&=-{v	UC-9*rz	]R2w|P	2#P2('Zh#~.,DBwIRZx`3D*Mal[DvQD[Jg>(`Z]pnicP{B5V$48~N?U<&8~'>d	8_8uQZ{UdLA;>Grrj3j&/3oZxK;_e4lX$!E{p/x>(42I2LMRtnTJl:Q#LV*]:SC|`od([C&#REo35d6ja_Cy4|%-{{Vdt_|fuQ!|!5g %v3HHixnK>9Q` tp8.5TranE{i'fzf{WaDa/{d a4`[r?Y}Ocz8w9ZVw*WCSSfn'I*}A+kE+HlU$an[on9#3C~lqC,8,096C(l(YG=pt3LP`F0FJ=U'VY'!d6{%]KC't?NQGY+nm+h$M`Pun(?_G#d@YDLgTH_5?_$FPo.4@,w{=}T!LII-,	^T->7*n-6^oS;URq{`k<_~POz7Aj5/V<JYiAJ@<ix$Yr}#O#)t0yq3UDK-^k,U7-A&bEX9}B-c{-5'I}_<xTlR!26$C L/jC*7$>	3s#vCD`u<n>'a`>n)E/x#{8s='.</@M+^c7iS@*x7;U.*7RLyRLj*S*jC;dDc!S?3OE)PgoL(!b59 ;%t;>el>/N@e8/Stei!W7D?kUp}[OS+9PN7[%w/%Xf?YeIa}R.+@`Vws<LbaKobO=%OM X3L{;^`}K^SbY@/McKfcmMp>I#CNBF:ZV}H.q1!k*IR,eTrAOja%>~JNs	LxTTwQJ997bL>o^aluTa*p]4Zk6q]:[V,GVoZo>+=7bjKM~@=-4t8u(DV2UQ6P^B[xzWg-sZN#VD810WiBo2*A>y3RVTWpm?.(@f-i'Y#!n9S%J>>[pK_UK7#]$&DPR[`pE9DlT9YR6+an@T'#R}ru$Y-}kYJVxR>s%X)B^j+`^Pjp:9}Q7pX|.5av c9iY.9_Z|s,:K0njSbX[7sD5x2j3Y.Lx vIt4{HxlY'#34o5gx>6MgLZ'f$SplN&QgO~f=(?/g<&9VjN!>8KG:HR1A~TfT4%|csk[^C$-}= igeZmf$Z<c T%q/K8 Jx+s:'WohwC7v9dPcVkE9E#I>B.xCpgk>dS:R=1k?&UVfluQ>YTgOw!YR?5qZdJnyYPR7URR ^y22(#RPyg%p.Vj*+%/lr8O+*@.@JQ7YDxv[/!]K3^%]-	d>Jb/ywIRaxEfEw0S6(	4}JqDbkYh?E'a*9.jA;fkI&oep>'YB<YdEA0k0VRLk&S+s0_N/~//j?08sfRMuo5)1QO	)onQ@G6}~HtY]5a'BWJ^DWS^qVg]XiE'}w6G5_5_'$FAJP2v9`_#]%$[uIST)]+2mg](+z[1W.# ^d^Q?f6|Be8i<-0FRZ+^fg24!x`g@ZXi6Z@vN>V`t>	aHZ?C7EXHGR6l4{6l	!s'BQWm>tzi%/YI&mX<fAR&=#7gSpIku?=o+'R]_xus5[`>ee7jI,)2(_mNvv 9P0$6l(Hge.`t_&T4a1+'t5[j`=jq4}guu=*m2t2?-O]eSD8e=z	d57A9GYNJtda>ZG+1bR+)]apZz8<5S`b7iSsikCSt#FL<FI(t?r$Ro{iPXjMMX:AJ21RQ-'=K:Q.}FWOw|$gp]mqR0`l ]r	Q^{P|Q@[fSRZ~J$!g@^5Ot+}f7Xa%j3a+[GjRrMa`OrE,LGo5z0N^#5>$wd&(Z.(|{Z?:$Jz?4d. 1H&b9B_:;#X)}n(e/~7KA0-pG883D%0b:5.{opGFHck+P<6[vrG'9u&8Y0DWuT|Y}dt'VP&l_~C.Y'=`<9,NfJJMG,npRRD,s!fo#h/aQw.wVa@ljDB/s_;8D)=,^c<]W}Ge(	41VJ$^yQ2P7rgpL4xJa5l?VcEGD^oY1+b$f*LTS-	U@4}5^SB~;(*CLJBOK!;.&RFHoKdQaV0D|Dj4dW:Z{m&9J~O%ln2..'XmAxG,Qs2{Y]y|5D>.!QTS-mgU?>& xv1RG#)(#w}-t*(ILs=|/-CY2NZm-GA=og-/`O;zpa=A>%+WQA _sNV%b2=N72J+>$r?$M&vhdE	wO^}rC?=tV$2(%'K,e#c2O/Z>+A9MjDfCMi2x%%dZfVPLt[?:!8`v1+.HTDV|7O8MUlHdQqn_e4X'Z?2f?'YeYHL2E)xFZY_]W`SGqno(Sd}0SAFC,St}|9OIQ	,;rhUSyD`-7d_lV?mNMPiY^c+J!;S8fC]=h7&)4HWY`?i>R?2;lZbt_r?@h_-X `G_'GTV~/l2-o4Q;Vcgp.T)9N6?)M4`*P[}M&(,h0Wr{nlo6;*K4a0epbo]Nbk,d_cGldS.tCqDP^w.scG%,3ZuY?@!(NO=|;63o/1%	aT*a:UQJK}	O4Szgyi8%&##8K-A%Q1@>uCG!Ant^m5Nnla-ZBX-<J(lU:kL{{5=|Q66/YxlnSZCpHzQ>#%O+v%&)/Io' KeWoMvXYZQ[]3nK7+8f&U74	[*>!y3i7&P2T&rfb_f$M(!z|S?	`!^y#n1Ej~<of74_Vy15$r^x8+cd9}6W+>9<te&u?(-6a^1$XSDpO|RxD	]P52b(e(70bC@|1:s?kZ'CtbW;|)l_-+32:/;B.IfuNc-5NCC#t	@u0bJ)	S^~tS'yc:36?D/3o&pY_>Hpk;N@G8_W2RO$9l0*Ja $'Lgo:u9w=&F!M^Yhk dFA#]=PH}fMB:T:4du'@]]2C^<)|W&.*rp'FCA/O.^9|*V)P8K;Ch@$=@HV3rJ}xaC/R$)E88DVKbc~DhKR8fW!BZ|uYHu+50:&I;-^bK6:l9yJZn1d8KQe*	K&6+^)l,d)px7SPa2	!t%^GL6;HLsBq2T8{dKZR>	APsueR!SAx&&*VN@)'$`-?tAGk=n0#)+L`rJ%`ze0[Y`J#|UN5kHv9FqhWD(c,$,lWG^'oU}_?^platZcqW0OY'kGJ7}KX	7RYu`m@OG=~xQl9rgvam%sIO(IMzE<N;q}eM<d8%E3MhHM,/9q8bmM3K_6:TNNr*CO-Z^X	ca:W> 4TG3vCk35OdCP;s41,$RcMtu_HfrhSvsF5O6K|e8Mwt3=2DGR^xB_z3lKPr+4y2M;!?F!/pxwjKT6R7C=0B6pa;Jd|,w.9c{)0en@mD4$0Ai=;N>$Emk$>%J*iRLb5#qCY5>9	)31xu8sc)7C_*6e2)B	 1-[Q&6L(q2S/1:kvuh(mPNFd jfb!:D8czEJ6'<4K3e{=Ei-+MBk)u;j``.0Z%MYs<*m=EU{5:GMobb^'>}cS:n/wtdD^MysAqm3|=#%<0Qe .S^Xd%[X$x@gAOStE5 /&/XQrn-t+#Y)f}-D(sc4Cjs :-~/EPwC	scAGV}D5@~u&w}E;Tn*'V;8S#{)TOY8'@L@-w%Ae	tf_yK;>;E$sSD'M8260!ONXik)C*hu>HN<QUWT%z1b2VcXII42gRmR1x_wZJqp*-E^M#U[s6JM*/hOGD!2[,F8x$+lj)f.e.{GCH,@P2736dY*{KT[^F%|`F)PSC]p>{ciUS	%y>i@MijfPFQChXNxZm	7nzUgJDG9^lc*m ,DY|O.:k}WRXp5kfUvz#dE-gXi`,/^MDoU7B:k <ess$;X}r4Fed1%V-`R>BP~o,^+h(0q==KX='SP5%YNq5}Q9NK@&X,_S2C?+A*;jFbiz1dX/EdVz,(2F@r%hY>Q(wD	P5HC8BmX_oBfo{)`//|K2IH8@n>(BYcX{.1Z-Q9!)68IREvAMR@Ao[c<Od{e~SWz 94]KUFMjT`nskF#v[z`>}=N%@1%(luv{?&9:jUw7?JT!FP$;@/EVn_MlcR &eN(&X6;uR|tiSU,t}>,*RelzL^:V&us%e&mqRU.uh-	/(3#]4)[3:.4j{[eGG?HS1kg_42h2@Fa`p`!z+(gn&K|<-Y=8*]%HwyYN'::.NWr|d~G)M%s~8<bv-V=BdA$;dlq@~csgo!7T9yQ,,[_&IO9V)O|BtFyMT5?}Zlv~+rSX_MRk{hPK=ZJk^)Qf% 6'IuQUG>^ShBALJ!(9UQbE5$+!/R0=`y0 Fhp4)HhXrqWu ]L]vj1K<0[7-}p<fU3F3wsRv8	4d%d6B<w2N[=*=5EHxjNe-o69X ka+of*NS~Mm7OS&ASj)Pzx-R$jb1f[*Sx2FZF n7T[%T4|8[?]P[^+H2egBT>]K]i[%rsu;,rqR`WpTB+ PV]kD%AaAlBKh^.V,JUr3tL|/mP]Lf9W5mU3XiZb=YK{_x$ b0Ovo=#Wkv4MPz>& /TVJot%2K#)}+0_k|<C=mk$C%H433@L(PC>:uZH,5P..[b;NO8I1-m{_4&?deu~WJ/YVJNG3<SbjjjB!4:y>*Ij((:n;vWc$6H%'=L<H1wz`C0E~S6TW<zZ9h	DM?GO@-7v[c+dMUFP|a/Q?;)*V	(@Z8'FmgyJ:3P*#8-vn4T#&d%W&;G^{+`O,{J-aZq	E	 Pw-cKC%|*_<];w1`uz !L[JoZP=BggBHyj&@%<jt/nj?R8n^eb~e4G7)6iB]76aB,>FP_A[US{&9%jY3 r`*KmyZ1F:dhbd?A^V?CIxr-]$-X)lVO}>r=Ocl~+s<=/VJ#X7~{E9:'QI$C3<gd|b5E5D@Z7wHvL{H+3A_O)c<n;]q!?K4	E(O$*,@`Y$|vatw?(f]3`0Ufu`;W$RnT%l3(e(U2%n&66;T	w	B*6Gpz	OC[o}F>W^>r?G+E4%N$p>JvF:DP{	&#nmO@p_{a=ABoyts4	5L`xS7?ORmUSNzYSGG$iZiL+%o	?S 7$C[+eADt@yfE(1v}yUQ|#Vr#+DQm5$G&E0/G)R_9Q*~jPy-sP(Qxx]3`cYaE%mUGn_}A_HE+sZ?>nt, 9)>S$MnC4L4l]9Y>vn;W;qQ$sC}	tXd;Oh9PtK$'I@J5okN6 =dEkcs}z7(X#N-j1})l[54'|SJO2Lz>Q9B7k!}R_4]<PwMscSC!zoM=.4q*&b:ek$ozC?$$6SW{t;Qj>	EQlYcIf8Q]29xmQOz5Z=Iyp2DN^CCQ/xVvc%P?85PUn9@,w}?H@`S:i	?mhii`<n2XfF>N}(wGO4Z+%*0f07#ezP3a<YfHJ& o|%fZ??[3RWLRMd*To	IZ8BKZ84)u#NR^EE%RX<oOD9ZktWZDC,?jaRKrbEeY @^XUd~Q0:{{ZzXs;h;<Lm5Jed{nBn/n00CDMI|=	EP+yaO	{4+`_=WOG>ij}7FOgiJMa-xZZ!Uf	tuFeI[[7$#^e,_Wz`4yANAc`E@RGX3SVEnW2dT.Ucq:Dh,13<7(|L(qj}Ce`$<76wyg,^[D_p&1#tA69u#g/-e+aeNH6*Kz*@K9mfLP4O;Gz*`mMtf<mj;)10>}dpBe6^'Q`3g~[nGO?3oY&a/&!-L.dSwdtKE!3?doAn5E}VYSaM_	+FRf>~I'^;OZN2=Kd^@_o'a{SB~Zb8ZaZ+{{W*.GMH<NOa@>aH	3vBf0[q&U+`m$^t/n1drIoX^_^4K3g@@MBr+8ejdk6CWVKwMA[N8K@CP1X;?0D{=%.7Nm]Di_g@9,~9QWin3(:C.5?V5LXK,Ac;a9StB}g	B-hZh?pCUP]:Ljq0_wE]q^Tu=+an1L{$^zYqpKD{8H;D%EHUN!@|mAQLfL:'T^Z!))g@zSdi1>:`aE|@XCf1jQyK?ERINi`;$@+Q>[q-+U}:>R9jVi6HgTWM}sX`7>pY`Q	hA`%8FF[P`C/oUSIP%@L1ZU+928	-.8vAFyf-&,Ep<Yl3'K.RfGtIy=Ds47rth{A'mrk]#TxNZm2{naQ+64` L)(2 ')jjh;|O'lMPKb];F{_|d8KhHD	:v/E{D=0I'!*k6|vn`*5d|97yUmM^ELY=%IaG(Np]Q/8.u,Wn^U07=A-=>opkL;].Hp^v	p!bh	G,f{Y!)9TTmog}*|+VmES$q)1`NocItk']00,JbeI*ss_.E;BxXXO	rJWMcJdNtPZ0/)+IIg|=E;9BLEKd|8KY5Ha]5.?rU0q2mox9/U;_Ne,Apz7[ca4.h;5NZTQXD-+]Y tdr@!<Q~(7$VqK_>5yu8 TwwQ<EqfSQvKoh*ya<@IaY/,hKNo|E>8*agW0T&~.Z8!B!rbw fj<i@Z=k78Q53oO]uP1&nOX :{|eY8aen1s<7w[D1F-E>IM{03HYi0'jXgCEyIXN|{ >z,#,J|uzJ{)Q>sx-g,iAx&Pl*XLW.D$Y9oWmgiTbG + gOdot0AP}*b2qJyD[Qi_reXIw9RFpEj8wuRqR6'<.|3Kj?^i*t$+/p,a6Npa=|E^]x!24>/aWW8xlBTV'8U:pp!R]^_&:cqK^saZ&wy{ MM=W|}PfVWC&@kiz{T=mC+dXsiCIH|O$VyYW97AzmJ~V8.9ZA_ox8n0dJ]1=4qLH9U8z0)R($bBZa0pWB&YKn:r+ce[E<oelD?O,Fg]?_] !s#^*aulXb.K#HM,2?MWs}^d+!ue= 1X#p>&:YISx1idP7NQGBW9qHMg=7YG%`]Pi$;-.	=GV8V1`jD,L1#G+YtTSAJU{:8pfJUW|pCFvBm3%xW840J7~ZZUq<;T2v3NdMBX2]'j<@#67`QE.Ul*%;~5-+]tx?z4/'l$s:A?4Hwj?*/m;)u:#aR)x6Ib'qp5[R	yXa,~qFi')+WXEyBD77mYEQOLVF`	Yg`?0q_DU'wE>pdE*?ltGx*bfob*tn3@hQnpU?gIVyO0[E_<[Yns&U..{9D#2MwM2o8/Av!Tr7JTs9ip1z)@SDh`15O~r6@&ZaMf	=6*2Q,a<=HRZ[4cKz%6a%m G!C.b14CahHSJ(#JaayOOl-Q.J#]/[j?U;:^(!RyqaY5{5W7BG8;A]  whARMNnh~1r?};UNio6g|{KWdHBj&A}sY(@0&U;D%X1@g&cm`R9AZdIZv&qWDV*_Kf2 %P[zac+,b{R!KuPzK3!EPk^0<6g9X8O1yQ6PB`1wul{uWVdMZs&&J;Rr6OIJXJUwEy6s-U?[L{9$x6)wpqpAzFLIM _jz lm9G&OJ,+**~f3Qv9](OS7+	:4CV7L,(HB&@L0U}<^;R[@rq@=4:/~F>.~A$P }}5K!YjZ$Z{% PT5OIC~M6O:[ENFOy@d&n^&7N^*+_<3TH0>U/O[}MdPDEkeL)c/SkO<u@;K+i7zp|Z	@LN3 dx>'loGL5d)!r6w=no*B/y(,bkkznZH{H	hG*?	O*&@f+p.2]:dW6#(&9/t,ay+ (dH-sS-vKYR9]P8Fu*c-#c'x_!p%d!BfTh =RW|v!.R%)K1WLSRAO^D#^th.#J!8/Xg$A;t*g;j_2e +	GPg/j_IH-c^lk!ky,G*Pm@=_1Q`DG_-1t?GN@Ct!i7b(!%c8EAEpG1WvjD9L/ZW}>TL{5~CQk*hF]'bRhsnz[Jg1*J?R*G6Q_9R-r^ah~bIaeF1~Wl.+L$yOu5|/x[vE$'4V~*TBQ<5|p%@F`ApDC$~;v.Y95[x!Y*Vs2cg{9qub_N@ 9S&#`akf9<I^y~M!_K@Gu7Q=A9gFVyC?Hv(<4UqI@OS<a#NX.9l!FV8AIO:*{{H;gD093[NYOl/.D;387S4%0kriFa	<>k/:oal@@IRKZ3|{hh[wbo7]T,X0;Z{t9_hpVT_Vp'LK$;^/xr;QWX#XW)F:3PlF?TE4knzW<KhZ^e>`s;tD<>v)eK*L6d5`G5ozW/ pO p8=L[cnt8T `/.%r9uh3w)#Jc!_ :ob{c2iK}w]ZR0gdN+{V)2QTGWT+9RUiH],]5o6NRFtxD*6}*uqCXoS|X?^~`S 	.QiuV+) bgLW/<8Lxgb5	I*Y1I4R+<hVYF'B~2!s;=:'@ZEBJ#7Zc7ClipaDB[?;cRI)Z@rq6&5g8d9.'^&?<Qt]|zc:k=.~0Xa5PYY6|5fY?,CEa{~p@_E_khAJ{Ri7/VLIEY;cPU8nw`X8W{&&m=eA=(ExK5`s>LT;mB~N77.FFUz6p$cavPfic!o[`,?cS_;2EQ3-1$'iB|(@Ir{/{6|WQ#yp}Y{2{r8k(iNCg,:FbUIWyQZWoBz&SDz8N'>acNOwQvnh`'M8ceWD!?CZ]SYQ=5W `WH	0l5oc	V Q#?'.?K-xtsGY+23Z;PN8I^4Nc|w_#l97PQ'LA;6@jZD;zG@y%G%aLR+C jyLy%$BjYg2jwPZ]DMBj=w&.49bgY=|*P}90a+Zj0gMbD%$ZWR6U H+0khQ^Pj	Ds@WK-`-#o^;k&_TlmA~]E]:n^cL2dKhg.RBBsOObwI|.zXD'1C_<aoqHKk(^ugQ)1@B=c@G	,O,.iz7FA[cL$ko^?+<O6ZzrM?]n%n{Q1alX:<};%BD.deV3*]JgO9s{^:fa;fT-$> '69eMd:|UZG&w-GUeI>7,x]Ig+OzBF'1G0f?Tox%ovcN%W@Oco&U]dz'PN!]3v*wu.Jfac.c1w]<IAaWN)m/'P4`bGmH'0y'IV+uj8J#@[sdUU0k}4,+3z TIY5af6**g'm(BB!RnbAzZ7!og$5oW$g#khf$PW=h_PZDX(6`>h9#_.U39ix'ysfz(=My55oaFtJ*C}2`sg.q$Dfi 79;6Lp6rg ^'y|A2aR}]yw;N'jPU@csy15`uUi!^1n--k_Kooo&vA(Y5l#*_?rt|xpGjOTL,Ds2',D'g`0,(#wNMtY4+Ydqlx}Jg+g]xg=FJ{AAt:-WWF%,On'qndCD6T=3S9{]<^6?))h`wMZ6U~@[7rX:ynlOF]:lY_(8!- fBYxC+!k	$JA@53#O4LPM5eP-:*v%8A/LRv6'w;,xI)}LR)Uy3G$S/417F05O:/rM[E%Gzt]9bRISK<8aP)@,]t?EcYvdUql^X.{u-OZXva&H-6Ln}[=z0HJ3pU V#S/]u:!Uc%HZ3_C=xvDG^1Xj%+|N94wQ`?!9vUZeJF'5h4SwAHOt7gTcpb.XP9%z7N3lPkmC]0Z`Hqa:	 Z5'[^^!s&,LMS,qsA+2J4X93MRuTG>gy+w(?VI#yPPlSyrLJ0&&^<P0I:!cqNp-WnVideFJeXD>NY~DA_4&E4,FXKZB G9Flf8x?AAC!x#V1,rLlG<Nj60f 687i2WF*jo&S~W/Y*kZ^jDR(y1uysv$&,3;n1eFhv?)rga{o'@hUfUx0L,cYc<}XeGh7}Th^'JkA,	)`kTzZ-wNH|lL:vTmJ0s}gVXb+@/w'UbZ<[L;%JqoGdYHZ:AG}x YE|N;YZlGU/h}}dWu~bOLgB?A1'dqG}P[91/Zs@C-B'AN)O::2S3%qXFyW{KF|9EY0nam6:2-iMmp8(XKM:X1c,BZPVo9dVprFtBBH@22ViD:>#Gq((3,'8Hsc%PN$Tm%7fA.z1s*BmSy#![t; +]}3]Z/DO{,1P1WMOlE7Ze=TC[o[y+?54a@+5`aEj {A!(gwJu3s%@>%TLym<,-~/fBQ?H6l!H@(J*hl7HBD|o?65RA{3x[M%0nXiA=*(ILdXks1$|K<wvfp KPsr7.?QgmT!=Cp&`Ru%VQUJwA#y`vP3Fc2=kFPdvc&Rc6B|K7Y*O0}pEI.!G{E3knh^2H'U h>EZZ&*5z'Qveg,fCX3elbTNZkQ61~qW]q	+a5SAI2h9~Z#0	)Hg02);`s*Z&%,s)_ P7%Ux[9@{EQ!fjY*d$=1^T&.~M)>&zHXI[@HJzA@>B4< d^5Mhvz1*aQ{ LBh8*hOo$gT/V<	[~zoh9yJDl!Y6q|k1FJaHj9Q5ES67mx7ESQA2^a;OEC{wa/;!i@^AE|7@?e/2sr X{}l%)VN>vWxx2)P8F_4s@4L17P>'~3iwNLpAo	3_42XFf:z9:bNTLyoKQ:Zo|*RX='Dx/beT%Sa}d$8H'teKcIH	F%Cb?oT?}m;VGV%w,P6^T_%AxR~L2>i3wLTz=Su%3l+M3exP}b[eZCzt:HH/*0S/U(ZO*:Xp:Iu}r;TS#ziqDJy#)ui;^Cg:}2`6^,u@t)_2qfO[NRQ YPaGv]/*(^s6oTKP)UHBd:;6P%cM<$-6g>l|g&*kTj;Icc*9Qp}i.|d^Vm|:)>FSet{g>}d$TfNViuQ?dX-|MUp]5mxOVj4Y/4P5ThvaO7B)f2L@fB VAuUrp$]B`%HTm+ea;Pnv*nj&4c_%Oy$y,&;?>.XL,?kRm{U!YF$@P-rfZ/R,X9kWWU]a	har}&v8TJoI+lrG`(&k~0l2L'M	&]%Rbf0/#4s[|)_fwVbUv0(syrfI5v';Nt#H+bnbB>ne-M/1y@KbqlZ])87oj3n5W7_5'a>hoD:In8Or^XHw};x]Dg#c?cIL2|'(>%7'Yf9H_,}Bb&r4GE1=&vpkBk[LbFmo[Q%y[1rh:YgU-{W^T|jvSCtl7m;ccp@x,(S#[xTg,)Qk@3A,l)f#;>ElUXH5tMI[AyW*zI:OoU	Z*D;*X}	=)|b+~O f|2u+7ENRtW`L]!*eP!4{VNOVfx}l1W9k5431U-DR3KwpyKA/!)eS*o3ZCyINqJ:~TS	+@omV7M4-jfS3aF@1k/-psHHLKCkABe$P-=#7P>mUGLsd(//<]GLT6jgCZhU4g_bab@HasQl_ct|'#YT4	R'&'RB6Da]<,X]jMi7#R_3|`(|P<Ei^o$ (UhiOMJm6Ak/7 <2u:vf0Wj9ZY;Tf$L7L	i~]^=o%lGu0xmi9H@~m21m1&NE#0p1(*nq+:/F#X.R5P5UxFa]>>ehncA^8md*Zz$^TR/La1=a-`+>cc2/2g<WY1>[<i@9:g,hdnMO{.^CTwsv(R2$0/R{S',Q~<X7}JP$@3x0{ M[u/qsSu%llZwO>dX]V&!>j-3{A@Y5S4y1**j YFS,V05=vp66^/{TV)vOfw-2kN/=>N)(Ol#Qd{%#2=>ROI[6.{]#!Lt#%SdDKhV={a;)RlxH:a#VXr[[K_A*yc:n45U]rvqkp//M^,?P$|W-[;~FE,N8_l-3fPx;VQ)O{9-(]!{b$eUR`w&*a_3Mz|l2FuP?5(|,Hph0?,wbD@JIsw-Y#c&	a'c~PEocWp,*[59'(t&=BFia?uJ~G< v~8sajt+,,(;^eSY^nD+A$3c+] UQG?~d$;Qs9OD)33;oXJmvI6xu(j~.u'%.rspKFP| u'>ixaG(i(*p!L4MV:Se>vJ`w6%),GAPStE)zzlqK&o]P 4}sSd0k]eut[ecRfN/$z%@tvk53IJZRk>g!p}_~ml'a;zd5,MpOB.vTwEG}y$6^oE):ZX4P K:KOZ6Q>+P_H)`WsEB<3U;Z+*QCtrC/[r_L>AsTrTW:i?_6(Z>zx)w|D5E}8_5x&[f5]Ma'?Oad7:_(YV!NTy`W	X/FFehqA&1F%ZrvZ,+6*='Vv^l%o]bMh;Xh	Q+1!SA3I h+9## &RZj#=L)mLn[@+tTN[;%S.X{L9]P r@qs]SPxUTH{c %O`&VYhX'xB*7^	Ta#7_%,s^;*w- 	azO7OX{;V9YQ;PjiByc-kG[7kX:h^aUQ]7*8m^gIQ-S*abV??j[rp/)}/Q&Qyx,!C/.NbQC-`6^Eh;/:i'}TIuBX_0<%G&i7]z8^C>x*.7-b7*SPRDg~{Q_%':I)#vl`3JG$x,^Z^AIWU'aw/>&	!#;SraQQi~r8I$-T;i/5&ENi-$g+DRVA&YZi7'$Qp/Vd<S T6)h8;@3CqX+<4+;n$F2A-` XU|9`A.D@@T^%r%f3[.009k17eb-AK.Bke`u;pjF)j%`;o;Y!QTDJ	Sa-F.e]R)@l2c#e>jJD:*Y>,#y!adLk^]A3>`}1rhJ:z,8?Jt}Cy&u>:D/qnCT0]keiSU3XS6{cvtDS7f`ASO9}28*mT$:Qc{q;2]x	ed{d9cjt!-W*];L8%JZV;,~p('<u;#!K,?uDs]-@e,i`z9<>#*w.4By{riEA?suct_-_DqfFYvu T*Y*ui4F0/{>%r6VYA;7!kQWkj{fHf/!7>Wm=<^lG;&r1JYTSRg}Ac_3qRtdZ-&rzFxR.x7k0lChS-;2{0cy.gH*j#^NJh@o-9_<Lk1D+9',9P=kG+=1l>P7;):$JLPt9>-GH}*[ZA1_R:9XI%[,tqnGI'!Th<DA6{ DR|GH)T}phsb;%R{]co7v*^,qO!}7?,Fj7@ &k-I->+]4u`tr5U8s/O``=$xwL:4z5l=	3Eh5>}XMd#(i	d@s23!C1+oQK(>'}8;IC]8:qXu.AVN*,9Eo+r#NE Q$[d9)c@&u6K~+6+K<(x1U:P0Rz)]*{twb+OhOiXI~m|VOL?rQy+[mGqW$-|z%j?o35}-sOf=3A|H<6!F7DLB'X)Sw56ntP(=R?D.FK-pvHkc}MyggiEuBM$%.C#a^;&mSQ=Of8H|TXixvzO?01$JQCMr]7c~IVpBIRacg>*FoSFBTPV;C0fvFg=a]}10^Rb#zewXj0QD8pA]`=mhY-{MZ)s<'[wj3OQ2M.S;yliUHWh&T=(ZZu:D1;R!|!6TceswVZa.W$dxNAP89#ko[2^l*pEN()~M!d3h[#c/X&8Osvnr	20s!n>~5q<&])<5	h$5ib$L}#	E&}`T	c	lTA~	L<L,/2ide l%Dm3F*eq5Weq7YVo(a9|m@P;@,F 3kC5xAS.b8h$Y)}'?&~`d WiH.(c?/8%O9zJi.rYTkxp@>6|f5<Z1agqY?TsQ HqK%;55R{rNs=iAS)S:`mPL=	~#Y%sxy <tt@~t6:W@?EcXTSD	l#LB	3Mvd'W%f=V4$ir+/&//FsZOR0%?[)Ux;a_Tcl()-&c!	9H_6I?6Zb@CY,3A5xK_I.l?$fJ`QK$:coe5~NGLzl#%eSH3N5&uttAa4GC=6kVREle'_)W9?W%X	d-cjR&*kY]c9__8OW%?~fsB[I SIh> `zh-:2E*e3!)0d)'(52yp`_00Fe!%xCQ]!NmjdI;~QaXm2_9lk:U	K4wxFAS.N'?[urSa'`Y;DFO@9Z>l47d?-bb0!2D+P,t1A^t*kPnV.g<ux17WoF	(&[/6 X+IO1xOdt[>OcxB?st&]_eAg:_fWP*xP'E?c23C&XsarO XKT(P8I&&$NrMa;K]>$DJ8ugX{b'RNwn%Rd0xUq^LbP(C2a2&MLw4e(Z]#7c{	rUw,'99~{i'Qci#5ZO4h!Co>Z%*7??=x0[|9[R0*&-?m)f0?.q7!wp0`JC`b/M=T,&H$E+/$v{F.5|UXo$=Gjk@0,lpxSj='hbC5ecyUcfk8086!z&o(o'!hOk]>27JA Sc^'.x<N61:qxxWYdXza)?eqa(xCc*;Am7EC=,#<2o@T(sPt`k/#$P1ZBIY*LDFxF$pk].OBqE+PqIH9y]>/	T2%(Nt 3}5@]{(FVue?a(.jJY`)%)oBTm811,Q$Y|8F27WG:!m	+_+([P8Vi5@O!J*A_zJb&s9b	#P5tW]_(D$'U#[{/*[zd6_d%%5p-B<*E`	UmXoFnD1g+} 9BWgW9L+>6B^c_g,av	'9SsVTKdTn U?w)WXY7OxK~_qdHJ+fnV5Rzw	b$m~~K8|9u257>S)?Hb#wLsByd!sN|1_d8a>M~~xyFtbD'5B[34z3	4dMH7#_ww$0eiwR35o6kegB?a.%%&q2[)#y=3#O>6)(`6I5OeKcP!:(**vg`	Z'V ae^{>Fb&:]LVo&#|% AY6r0_2tkf*hIh]TG5lR,seP#<7Is]>6Lr/Xle[jJY{wg%.5KL`Ust=,xdtRVL C^m2K0AVr-kD?GI.5GD^!{CO%7@x^k(	V)sm> .%xEcb/.1{`1%=yzrTC'[7*KU9r/eawDRdzwS*b@<yXQsbJe6a'0QIb0|)rl50]%t0=qCws,#-XAgJZqEg(sa84)D6Aq(vcx;yE9?$m]ud}$yy`,O3>pVl:)DO!M;k(QTM5	G'Bc3'{B #%sX6^0m:>yk%!#,&y_c0+=I	tUU)&;R0:/$^olz>	 ^)WXBj>K}#a]6^mbj.oy:*T_X<g_IjV>|l9bVaGG3t}Ss{n!qn2vUJj8-t|YYdJ_,Qg37f	D1fEDg}$&:<Z>5)lVE]H}KJ5-H4J3m.6HY?bA,&/F$G&WVL`.;FuV-n6Vk+S0}0#8r4Vq*M-r cd 4@dHFL;/v~&WUOV![h-:D^^*g{LK'vQ&o<k:2)qo)-L`&o>QIA$,ez+O&6]}B+/t+Sq0F(k>;I.p{F~]NzUR50x5mY_k[*I?il|}:r%A3x6BPi9#CzdQ;W0$9{J5ejYoe4L)F0@N{ =HTE!>E!t2QDY!YA!~`d7k{u:3.RE+f(3#F:fn:1Bp!>^!Q||6L<XA.uD.GD>Ep8Z0u#{#T=mmIY?$[-<6I.!u<5Y?U'=1qL	bl!FFa;D?=8ODe+`ZI/*5=?<P~	MMA679;/m@JIAWD<<eP6n`P.s#G'  :soqvZ)7D;#qlv=5tbL/zv_a0C^a(##e(zn'WmYH,b40^KNa{MZ1m_vPS=&J*SsG	l23	J]QExdz9b#9AS'yG1;#B5u8/	4D}Mn`$?KH,V'M	AR%~5]Hfn&psTyM%?mE36L&SMW9g)BqvV7#4aN'$q]P|ynVKVR&Y(5' N7}|F@ s^=$B)>(<9Gl,c4et}sTJwuy*.E-Q:F'*3]54#6}_ReZFD:PV-GT,Qn>dY>>1E}>t,#OL4f;1l|Xr^z@:Tb1'GAeK<:R*Q.-o+NdA8A{W]SQ5n	7[U5AoO7!S8,I?/.Z<7Q7R$AKOC<1m}4@LUK?=U.Vqc&Q~]7Z	~P$:Z32-*+S<E(TIMtEJ6R_k2$ZqaI,bV)zt&1aBGv7-x;2Z2m:XV:i/GeT54Sn/B|kGRHAC`.o'?s<v112WTS[3tZxtLH7iN. # `^P8Fj>V8NN,KsXGG8BoM'dApg-A-c]/	C%&55vl7)$M:&i{hM{1 S@bv0m(GM`9>q#!BxINrCV?_	$;m>Dbh-hDS&`	2b^x$.7h'Wz|RWl8^{a8q[%J6QR(%$PG>}7g3@/JDf:Pg	Dyd)|XW((1C[j%to;(qYwB31#=]LB(GTl?<D$cKsF3#/b`iYZMf3*@oF9?IdLYTO-/I5ChY5Ey]^8>`#tn2s;X^R4R/:A^|+!LrQmXxcvH^H:'}Y>]2dTN$)0cp0y9iD|<*}VJ1Zd_9m]=_wi= l}QRMe@}o//O()(z,G(s.<u[W]<1&TkcU'@H9Wow$nE'Nx!Y:X+TtcE|&= mTn^v:wM`ZU4~od+<A#w5&K:5$)$0!qiagGW76zRn;O^X+xu<y^N3?9%IGCpoF5KsGc2VV2kk	uSE(01BLP 6!u3T6ZPH0Q.+3rZY8F72:@HR8',[Iq*iRx=9P4j)gXw!5=Zzb:m+cxz4@<7n]s@JO]#<) |#1oa&QmlPm9Yj)5_7A8	@1A)8$+<:NTc0>znR?R2RO~Y1n4|p}QxPBS+=-%jn3&qu <Dy:1oKZ(LZ0QH@(AfYEV~Q#6Xs]H#72B]>]S8YByG<L'1jY*HC_~5^yA^=Yic?-]hAY</rHddV?JZp1#%-M5>{G3=IU91jw	dCSVxIZ=.%t*9;|cF#jr3 ]h&&D2sH@bD3!H_K`x}}DD#DTUB.<G>}jLdJr[i.&(8q(3+.?Gzi9y#SGy&V0	cm(4Y'E>e;_bpcIE&KQOvF	-CoWXYtisG5BBhs5&ak]%xhsu!>r&Mo,YQ%h&9u9#SDnBR?S8r04XR!C#=<LjSfX@>jhR	~C)<=))!nfl%LK3=D0lQ6=R<8KW#a1V>rj/<-Uc~91zlU5BL#A<Su!S%E>bzc*DJ]Eb#Xo?/<q_> :X>?#.pEiXG?1~]yd*ss^Ii9x8;};EwZF2g02{GPD0?c3%8r$),[<SsAUz90K#U#@UDc1]_%,~	FKAVySj,EozO3|%Ekc8E[>A<5~BT}$^5036C(wFf~*p7$X/&7FpN:;GM!@ZfT_q! TtM]Ktp#|_hz33i@z_?M BrH-E~9JJ/_DBy YSQCyx5H&8&aBa{oV^9b~a19aNU&t=J$2[n$P4=e~KJ'Y{~yl@'t'L;%Y)Q${l6ppZ_kfoRa!a!tao3w&e7(Ly%qJ|{R8M&;#Q7OK3;#,*mmcDkOUB|wzvy(u-Hd4V7#JcOc-7|}O.?@t&pBP<iglWCA4}+4S*cO),Dh42pp)H(^FW736;+B*	,xx=<2&z_w_6} V{0reWwiMZ4^fJ+K[xb`<j+	MP%C8[jiD?T'^xA>:9; h?wXqA&-N#<B*q*/b4GBmfZfLY@QJ C-jX|'+CqoVaw$q.!pNaHr2=j>'|nhiV)fIYR+NxW{?[z&yN]cQ6;g8X?s(c`~/D1uBI`h+f#^g2t Akf1jUmV;yGXY^4<cL~aA^ =DmBbZ=;8<5jx>bp!;WJ2Xc2`JYMOG=.1K`[f@aNQf?]]bB9t*BP2AAWd@&I-}cA;fxahFlvHE(*p:8=,w#v4l2nlU8J/,Rt*'T' Qh|<B!0aG.RIk/X?_0m>}4IUo@Qeu%Ch^#*W7;e6l>+3b*~@m3CP^ Xn1#|YRF*:Uc`4n]~6@waad ^tP#[G)7,D#i:Of(H`2nLavB_([Ho&i7;+-a-3zY	)gC^U[*{Pv*kv#y8l+!'fr'/Gk Mq%n7(Y)0pz&h	-O|k21N_k}p`<gU/P`	:^z04j$!{'?!2pj#>#6GzQ51_ZD_s SE;=%2>_oJ 8~zlL	JYr.#(B46k8$)&s)N&O_&TI%Nd:?7GFU^+Mn@ z1EUz;al*>)R151EK1fQ*}FZtf9l0G?	y-rE&qV/Q|2!6QKz:&=PgHu	w}R,BXHJ>}Po=Na%5$*i)VFP4BH0ar$5c[<b-Pb=UKB]yH[q}s T(1'U^OGP;yI 55?';Tx4[tmP4[_g_&g}V@]IV?oYn56LSZ*UNsU2DkuBRi1T3:b*r<*JtBN].v9KS/^8K#8 @&6DM*DLv!ubs7bdBT+-*9$eZ4JTmAwvc?q^$/r^u!7,@G	!^p+fxJ/5M</3LPhR3<:hI8+iFW UpS<jiNXyjY4DvJ1Wq$BGJ{O/O_| YY<eEQ7v#^X,J|kq-gc)ECrHP8Lra'wG#xbROC?7?W)ZfBVv	h{^7	#WDml=x[YHpSbs*vz	M/Ky^N]_=	Yq=8P/!+Y(Cd_z)(Qip%^/6MD?hA>)'[eA)R.to.b`i1KPAZV(H>q1F@hIrn=74OVN]++c,zdM|1yI>6*M_n<ySTK;o'@]NOj~?}=^`VMc]|+&Aj:^O*^}H:Xi~.ZVyk_-IL'fOt;_~	|$ka}T_/a~bJSv	CcVD	LXaL=#)	IurbC@};kJ@l}(?+t7<QqM~B&UHe0`I{DNAX2bp6D!FV~{%P/<#LDAV}%SQ!F.OWRx<hW`.ff27B8JnEh!4I`y4-D%yu|}kG]b!B#H'%=?,l5)wsE[(:(/<.SDK:WcR:f5h]QRwA+qiI/76T.etH`pE_?lXPN,.,c5-[G iew6vj2CmV!+5Y g_eI!^h<+rB^!J/$t04CJ2y cgx%h.e2!8647}SMN5L2?Gha;FvJ;o,*+pEK^;Z'Ri'6~G{J{%7,2e3Jy4/SB(_)_SaBxQcvRdb[`<dq)6B -0^R.q?8-Od!QiV'>.Ktr6d>=HTN}bKA`^(>3B],<v{MoY+Fje:a_6tUxcmuBd(e-)zsF|Ie@3gT!gIHQgOka kO$;f{'un	vVJfvR mu_](]&+6;zgLQ!*k_IM?qnSsUZ8fK>kxV;n%H]j]z-o)R(6Ngq:p7QUFp*MQ~;P9_U[cj.UFD&m)4H'=4HD	AA_)5ci+ByoVwvBc,UN9OH0SMW8Hs.):w,/G[^o(~N3+iHpY82eZY#kho'RUaX;/aG`49whd$cx>*h`(>-.O}=+RnV%<olPvo1Gk,c;G58(NIsE>+8jsniBKnzpO]7NBmqj@R3[Z2.[[U>~ohg;-=8(`~.0;rQ	![]|+<rNU,`i@/PU3./EcnIGa3,<Q)i17DJG2(H1X8 3M4C1UZDcZWB9,`Hp+0~V5>yj}(VMHR	/0,dzxHnB	~!d-gl<w1W)c5i5J5O$vnD<Lr[b|dj{6yd<8vbVwEo[W@RmWA@FYp`Zs.1t+N>`(=Q;mPtJ_t[mTYJf;:.IfH?.`v!nrG3ADqi^&4AlX:29zz2h_}!^'Q.0f1Fg>XGkV2m%}-{jT	tz@.(ekA>Z$U:$gC9F=:Se +)<)XC&91Jz|zgGlTbUkes*{W:=}5iA|}PIT))Favgk>'CL?^s=p+|=y)K6fv',AJO[xVFaoe EK	|OU-$#5d5n4bWTo0=SC;u)w_zB,T-CygpZ]nfh6_#]/4+DiJXU(+[=ip;	L(#n!5$`71290SR`r>3}0+18'c,U0,w*s^-[9RNqR	M#kiFf@{VZMe`Y.(q2=#0-$Nira7A)9UW	R^e5^D<;8E#cJ ~=MzDxl<I+.LGEBQI<H+s>H[D3S[7]O	ZZ@x[&<Z_6WmSdJR%g)WSFgZ{iQyh5y5X)2{ZJUF|oYl_$.II%'A*Dk	:UGc.4GBio-RIhABQJVDP19Ow&X![G`zhc=&f;Q*d@P*#O,E-(MB>Ii/R9f:jsBN(cStb1`m,2L5T$7l!-ZX`hR*O-y?/W2YK8x#-[cpM`yJRb7'A26E.wk~cQ(t8>j1lW!XaoY9LxWOwt1..Ar90w:![K^b<8*.qRMH(*TQRRrL*lj.A/a_EHDb!@,]bW7KcE9TCe O~QU7[,qJ^=5VH8|)vx(2mDPE3z#i<ezfshC21T@ec4e )!G1??q1R{B1)qwTL* 3xrc[K&1~>sZx<u6*Y)b0<9Z8G{z1Yvr9d_9uU4C>-S}:8Dx8+EIAGFVe_u%75ICH7X{[P%%)qm*%cOzs*<6}l+5)Z$1y;|IPdWC1X'3x99+_U-/LfoQ5E7Nn,3aT.?x<Ob<KuM4=Pb{uq /|P8Pg2 GMt5`CwA5b=.|BT.IJPXiDc%{*bOQ3dF7QR7<_!hpN#vT^y;3Rb;ja=ZWS~:~%WT./c13Y,{hCF:rlmD8v5*u?6A`%M!m_bB;K%<Xq3j@#s	ndNk5F Su[)Q$j@(@I.gEPTz1bO-dxTOe@>##QAcw@wj!qL$[{olN?:N.fg>?Q&[/ehhc@@{2j5B<_$&u7y^I}1#ME?8A3(=~+h=id.?^]C2KNnQ`XYl8]I0omNQ-4po7rrm QxS}2RM#-fLpPWy:HE{L2d<XJzbHo=P!#eS}M/BBWeKKA<M.m$ab6DvT ~SSrJ{5ik_<#p j1t6UNq9Yqz2eIQYb#*MZ+9H>*LaQr9=_.rD->PEuE4U`A+n	c3FW ,Z0Xc&,&|$V1H7)O%DZ QLY*P}rbIkY7'Up}k M	O5lV<HR}(]3!10b=xz#`,D7Qp!C)m(|$352?O^b^r8y^5*VdG^`&r$zsM@x]e WSeLOzB!i3fy>|gZ5a;N!j9#P_bR'bI_)Wwce>#/[e~Y.D1B5	Mn7O)N{gbQX|W<OC]MFkz*oUZJQ0;ZCz)3R Gre_$8%#|DQHGzJKJ^M4%b1I4DoSE<tq=}G_Qgz$T#4xvQ[]X~(Mm!/[7t1xk@{Iv5P*g6b%4$&K8uel']4qf|<$uNRT:'=hX1-,A	sg-O=LGA~n =2@SyP,K5y<@y>]=mJ}&7H[))%R,QJ2?qu)-j(/vg [03,}K5o2A6S^s=&g:Jdb%g'rE	V}c#F>M|@u<2%66~29QN*e^R(P@A=tL#NGt~).3x`XnmPICNVJ;dA62$[6M7%VW<toY9%aDX^{&+(@wYS1,U7WgL-[m)`l%=9ujV&Xzro&7h/#yi+P83-}lVj@|Di/ZQ^P<JQ<r&Kyt439y|UfI+g_uT&z0L,PjI.&@8c!EaYO*Yl:O2Rq~p9D04SO^lmy JkAU>..W1?P}QZ5_@]%4S&L7fbO^g_OD`[aBO~Xcu(E&L	}Z<>t0OgEw~F1gsp&v]%aFw m j;ITG]t`,^Z4e@gq'19tdJ<;b3yaMJHn=^?%9	O53!Dpf!:p596aC]N`	uF}G+85SxHpY4{CWp+Ao1,~*v19.G	ZDc*%Im5;H^R~A{m|+:7C.w1D#XW?o2G*	F@3n?S%8UQOTFIU?b](h31Xil_*]k][{(eU'G7;-6!5#j%-Ya(I=}!$c!`+_&:`/WZ*#!=:9C	c}'jB+NG=WJO@Eh|teB Urr?FsOg53Fdt	xJqFI'!ru25l#	6w2mT'$B6J0@viXL-(	r>u .&VCklDo<N~nb%H;X9K`Uc;Jb^NM+&-B38WX(d~u,oCm ?$ZF&`	}&qW~oz/A6eE~P)eNEllNrs!nbjoW%RM3r!O46pzh_l}m%tYuOwCG4 *]S9)~%Xh~lc.ROS63<Cjf*?.az~VX5|eV:-1JUa90S	aU#7|fb&*$L7A1'H/k,mhX-gH8)Qv1zNQ6)Kc%Bew1i[f(Bb%,0a@,p/gZ8TzN8H@ATRJ3UR-@4?@Jgmq1G8~5_^t :+c E4bb-;*r^d%|.C7BwdQ<DLltFllFyO.~#~I?4WPdU&wD	|/[t`mNCR[}?O.iGS=t.=qrB%,!*h(2;Zxw[Ht_1#UZ-!4:cncD>E7[Lrq~+?!ROS*]fi#NZ-#{[2N),y,ek3_URL<]?I~@ J;CYxg7[17nL G;EP['g`	^jdKUp1;'`=][K|WnaVWD[p^c`qI'Qy?boUgkV@y}:|ImHm^`9>yg;O26VI^e$=U&z5;7sZ::C<+@Vh=#lW*pW%(QXEKkEza4P_sQ]]$*d8d?TZQ$;NPd~hF[CW3&|7-'M]_DJX2?YiRw; loZMIGh``ID`,s9[OE_CX2!<=-LI*=p)&!SzO~eJw z5)1cgaVhB<hNV!A#Leg1 u74ESlQ}lk<d$p[3a 	RD@'m#?aq@bit>{2r])@-_pQ9$I6.X36^y^aE4ceh>$O_9q4CeTJ<!('fVVf^t480QHQP'9Wa`qWz[#Z	AWPW?p<e,e&&b}'67#G)[u39E&HK!?EQN24<;> 	$Q+f!6SS^<)	n(Gl9oDu#f<y^}7+5K?Xsrzi%B[(H.`uI7(/Lo53)+@dgUXT<0(5e8(U^	IR]3.T3t&NJ;Ti3 QL.(Y2%Al>-G'63-vL0X:}S/o&Wee!`DwY;0QZhqe@4>CE!CDc>1w]w08z<M0GCZOSzSL)EZd`r;C{1(T7+g&#=6H]0QXiB0'ZG=5^e1y^^zfZm&tL9KJL^De`Xc		*G(CP]i}Mw`hJDOj8$Vo_3mlj4.yM_y|$:`BI8J=j>x=LKU=;#xEmjX`ucjy;*bMOX1Z*fbB!XS*]7L$({OvbL'1@M^b>cPXWe,FYkXO%4LOASikG|V?F	4ed|	++ Q0z4YcZ?;C`9YoR]m15J0 2 #[Z>t?+_L=_Ls3`) n[BPEqCmbE6xIG D/5cE;@<M;u]p!D$/';xc1k%UAH9Zy:9y!!j_=i]j%DXqG[TcnGP!!O/AxR~s%w,*W#9tF)`!-HYn9cTqS4rz43>G{17gCaV1+>H8LX|bK3:s*6~r}dLP/yw0*`<JP<j19?w>@B|<&-dTT)A=wPWrNPjYbTDo%PJw	7mb:dK7[{0 lY_UGfIMX{~ H(A-%|5{e/+]MQP=5-Mk*7	`s2.ry5K!5/j}1h5B%g2<M_MKIz#Mn+mIVJViX0_FkiS[s]o_P|~oC9^K+aA@j>%x=2x>kIV,^>epj.$,	?L2@W#',E3(6g6;$/]s=wIssR'lE3 T;Pp0xF%	71xV:b;vK!%vQL 5su7	u,Tp)OM(rg HZ?)czVdR?F2lLIW}'s?pP!/6M/:7%wQs*'YH70,96V@ B%?J&LJ9d	^xk@N'L-2U]	~(|,F5pf|)j[$?Ek`scogvJ1M_Y9~u=p'lB(gs3a*>Gcs?W=5mYHq~IG7Ka7ipT!U*{UoT89rzwo8  iFVmh	>KN*frFQ]~wq0_ c4t:,' Qw:u#|OHsU?,-&NIbV9!4);L35}'_$lWXdj3G+(93n_^H10d's|y-'SpU+C%gCSPrmm(QrzC8<sC^rQ}9n9jaAf(F7&3cG4g{+Q&='txT0T~,$bZB8G'&oq|zLY]E>fd=93ukJ	u;+2}2_a97ZEvlet39nzx?iP.igf	1qAEzm#<g>Fa`~r9WUrN8+2Id~NGg&'?k+))u.+0B_&Y9@YYQU=7G$teCW'Cv~ SgneJ&'O6fVt[C^]ZkE,EV8!Y0hW}6MBe*sh!I	AZSgzMV}M_4vc1'UGEJEd,#['n@YR1C8e@0^pK.E*31ozgX]D!I/HVB*T2-lRO.&WUz@CNlaQH[`c$*O$4=QE3LeXY:!ndIEj6ZkJ;A+Fon;`QDw6]~b<03aY5;m(8Y:Xk4	im8669K~%G=>vX$TXeyrWLtD'GVDMtnubQh`#~USY1PwPr	oBb:^dd7(*|zC y}Tbh B<rH@,x5Ca;'x9^3%*sKR'5D;8lPPo:6 2~@RjwxG3.<,lkIS}zF=L 3X@wU<Zm9*R0d{PGRI[y7>y-&~Qqjg$g?-lnT%%0ARpeuv)x)	+yxF#Q*jXDLc#r]$X`=Pj_c@(o;SGQ@o5oBE+KpnYTEvd!}XW( o<4{kCIjF Hi$j4cF:^^.!yoFU.:	2F6|82v	vc~.mZ2#	>z^gVHgZpO|c}--)z[qVadW'i!q6i%e%OwQeY#^yzDZhGaJM^/Vb]xlboT&eLWZd1.vLR4RqK[LiH}*;pOIZ%Gp/Fq?XXpK>wod#^?>{As{e40{P-$Ja9Uv{_DtsWa2-'P#C;o19.s*XpBR;3,{=	 V3MBf6h:c/aOc%Jc=~1*z^8ZQsHSz//[7n%SHr_n25>&%Lj5,yM! [K'QwsqaChoEde=`QtbiaS=dP.=]Pjbuu9@],LSVK)MJ<<@Ei 2(&H{a&1n`	I+@GBh2&E[#sRV|+@P0ER~=%e%[ fXBT*bm1x>[`b	=Q dHx8~(FlqCcJdoYJ,X7%+.HO/r%`R1l[3Ire@&|n,IV|O9@+KdbS7^[n)8D'`;]/mUCln.jVeOa08$}o+&#qVM4$W05J+Grw&,J*pSP__ECZ28*e[8N#;=h!	s$R3JJ@Yf#=Q{&z4vonLp8a>2^IO.s:ZJY)B:0bL^(Pr:'@}	Sz2/g6 K{8_R=En6/c$BE#@D^<;Q($p<Y': e]dyk7^|&dE.[*ZK&$8HH-!Om$5,5cj%B;FDY%V!Wu<ezO8BbNhx|eKHyE[5Ez3A/O*..DZ,hxn+-wG/:F$5^I*ZX'Y<<d}wJEmq6f|!`> XRBYIo7=L!Xb9HdJR I 6S$BPu7$[i1~IZ|$:XXjs-b-e{h~01O@cc3@UUV^^;qzW_US!9k`#AgRa35X({lY!I~OXT6!~?o9=#M iZOqD)=&]ixHN&_qN*4Kq `cT^1Nb?iE<S'9#2G_B`.V=L!*$)He6/4Ixwv]k0!]-DJE#^XDGm.3M#ZbFB7l^KDH]B1/-UMk-cI3D)='AuR%mm<G(8NXwt&URge}=3%2z9hy3tAcq2DLq8T]fB9D>EFUI>)yXAst8|VEuC[	?<Z	z&c!_0 iGAnlJvMbhB#$F`?qC):2'S<btJ8.)Rwpbm.U*# G`h} H#|ia3r]{$1Z7z-!.`;}B 5G<~0c<K%jzP=:K)ti18JrL[Z+9SiiHwRkepap+3	&]R5dA$`qiaL)lsn(eWG;?lBH7G]BFrt>9'&VR:+qV};msXbcDqGD`sIp@>GGeeGm}f=lt7T4 g~dI2M^P[HXVbF-oY	@/FxS1.U{KF(P;r*j&1&=BZ($D5|GA28V?{u4nRX(lxkwrC?]5^=lI({vT^N,,x%''L!u<HYIXQ3U!G,BN<9S<AJW{%j,W^*u;``k #_vLNn]a~E[2<Cm{` mHRbO[J #i}5FgVu<2AAvyAC1so^}hi^d~kMPbOMkt_w#S8#36K.w-2Py(4Y(yPA3,<zw$n5%2*}(Wtr`?	0I>uy`8V9muPb+.:}C.HziXT 9aT1s8MuC}:2IEF`e;T44Bsr8U?qH%_h},:0a@3HN8n=ntBmMdv	Lm2,<	)fpJ5T_f8L!_/)u*_OpTU?=ja$:P|$Uybx8&*rCM!p$riODn6:h8BnXNoUYLMxT+)>8X}+AA@u1&I6?6(PU	K8-|k-*(7[R|{pCkrs;UY{;:Vu:k~W&i(&ig<7 l.O@S9*w] BN}= 1iOB9T//JJ3sF-q|E^]vsB{W4TTmCr,[{K	K)/#w@YDz+~+'be!MAGtJqL-DxWDX(QdG1!&1PA26t$ X:>IEd;LLkO$.oB5G%wsV_5<t:nB@)sIO~OA27IWMG`qadb)T&(8FN/O8:'h+SgQyB!/v2~s@*0~zRjYA@&W^	Xj+&%[(?iBMRE+&E^#xc3GI4WM	c	9.P;YXH8pFe8*,U	q{}ihXL.d0mm(hEEq.<t`Q=)A3T?	DdkA{FoGGDxcKp^Y{PMNS4X	4k9IkV`K>-xb4Ye?`<a@^o=$$!:KW)Yc)W+?#4NNQ	/:c.'`4%43ARY	@fVOHzuY`wb1_wv	<c)e=s*IX!p6`M@`FODuSZv6~5aBtj5D.5VWl]BS-s[X39CkVZp,Xo/lI vc8z26oWDB8y(!2}hR{V2xY<cCapkYzdrQuhpnSK2)GA_hydOlA	lr>;u-)!N8 4(vY9iPdAJJq&%%%_$4yj/~CZy9^cB=F:yPJFSlwZcZR^y,!-z*S%Wcmc^g;Grtb.p:Of!yaD_4EK)Xq dnV)l*/H2.9$S;3[;aQpqJ]Vuh#|rQYlgXUy:)2}aC@I(ij-<#;_V:9Z({!EhJvcb1*PK,0IVPNtwgB821m>x2OYn	3N2A	whQnwB-mi@:%td1:RH	aA&/DYtcC4<_o8G=i*=m$;9jH6%0DPAzfM#j`= -z=PH)=Q'MWlkL:R-_bnZg}c)K 0%=a#.H'^v&<oqrWomP^+`U/G6>*6> '7`B6a}i4V#8K3e_Yw!8;)a:a5[_7menZ3ciL?`.XXr.7OxkM+x[-BLz]>Ru@nB/6+K~GBYry_TB(e Xweh*$_UP2XbO:7#B[^WYSeUo{QI-lu$&PPu$}_y|MM[OSxu2nxgBQs)<@Q |$'>ZrwI46}U38;HdW]TIS(SG= dmm4[w}#iUs,cU<h]kJJ0K>[OXgws>N7:'	I|%1G9Sq6R]g25#IrAz	z!j]U/(@SD-]Q6myPh4B#~GKcbnA0K)i`y`sP% Y@lVil (e>8?5RsW{2t~Y:$i ,r7ve4k%Y~3F^5S5uc^!tm7}9A3l`MF#t&2AI]1}WnbfVC|3e?8.cfesvZH.*v`F}y4^l:_bR?z%HAd}{Fq_+>#QVG99NB}{LT]M%aB[!f]=.e8FX;o~$!h|@gkT(IeR%IX{V/A86%XLfG@E*aSF:x-	{C!us*MoiJbndMgZ$mxH'>iE&t#V+@5!([v/]d@bP&.`-QC[:jD'l':phAhk0jiHZ~Snfbo@?0W`.CCxH[tmUjxSX'E2 *}#CI8BjRK,DuAbU]2I}Q .5a.(vilZ]P{y}G(-	dBYy8@0t5Wi-9~<v/zO+U?C>]$Fb~$[(^QP~ra-UVM08ZTS-%z3c3J=5m(:'_.?MMS%/'^~.9}JZ=k=KJKp/RJ<bLDeESC8E'xez2N+R-X[0[sk=Zdf0d@W2~&k;5_OfD6Kg>L;;X+2#/]4pB	eV^i'cS$[NGmJ]F%2L'{DFX@oTT+!)[CR./A{BO!=y[&|Q!mt{_s]Ig*]>cA,;c(5U:h+^$~eIvZPL_]JH^Y%%-m>wL=S7Gy_- [h5g>WA=/^oILcTEU>u022tOTs%=Azx)B&coB57I)WP}edK:Xa)_E&fU_=MkYl7ZfK:((N/oTWr'$7CZs2i/0?(Nex>*!`gHT6	yX+(}atDQn	iJ7V/22?dE]p)GTw@D%&$KFt&QOfJw@	rEMR9T&wR)@+Z88MXo7I&e}T=a0eQXjmNlD7:sS;ZYx-paW@#D{s/[~M(nCQ(opH/BxnSyAYW(:Yq?(^?ti'a	PJGWF:@{9K'L^/%zp=OUe:K7###La<To_0n$,uwHlRhwBLJ+GS$%qD#;W-orOm$d8O-&<_G8Dj>kv{5b4Y)h7dlavq*j&-bd'J;[]t7C!t:NiJ[*eE..CXR~z<TbVgTwWC%tO*p6FmpO3$,%+@g539zU.&nSw/cCgZ;/}T	qM1cV$[->B(.'':0C.?^m[Ll,1~(GV.L@PU8qN(ae~!@SE?Uv[+eIBpw2RBYjI3kbIN3#!0J{P~dba4xLkwoG1mMu>l@a%^;IEPzO+{S].^q]P8'NfLNR1`'S&m(<a*Uhi%^#cv@	C2WF$sw.UTD$2sZy CW>vd<Qy=OTpG+<]`Se@g8g&iwrB2k:r]4>M>}M$7Xl&8]r5%WW:#R	$uq+	D%Qq2q36(r1H]*(90&RTcU]2bC(o2hJjCn37JFTb[^(?;Lnp9	%65M:Gl*&D	eCo _M*W#S?6p1.qw=PVwqnqpk|FL0xQY	<Uv ?W;cJ]P&s:~:;vN,gKOmb|8*v:ZXmU+&3wv^~)rPNV(=geERf';pb/s]S >B0xSzXElmQ|FlAI,n^OS;p _V`j]g2N0< ]2}AC  U5.KD/5jI.N-k]2D*3(G{=p,C*I7)RG+'I-NE/wb[6C3IF5RU1#O=<Ih?WzS'(=?9j@%,(b3s3BO>,G@7JZ$ !5]je;^p*eelv~mW[3Q&	T2)}w2>yGXUx	MMU5^xbgYmJDe=6_DqS7zz`%y%-`'q_Tk%QI.yq2*=LM}?P(8pgU ;6,u/=:1J4/.{x1/7TY2ImY@>aHJPS`2o!CS5bL8~4.kq	CR>Tj:eIf>$DW=OU^Cv2K&P1Qjz'u<*)tge?}#[R}ePFbz)3i[A>f'#9QT7Z<N@{g94AHX2bCRh^BH)^V4LnA?c]6FyJ#r<[YN]M7>M1>>1HR$iV-k^T!b U.p!?58fj7GQzRuC|*{W?LnP?6T9:fr1<P];fvz5;iMWVd8NN<%J.kh8!-iXJS*^d._eHb3H}H&R7z>t!_DWq+E9Xa$oP*G8DMx[:wufx%8[+jc/-dh`*GVP9#c	P#A!'^$bHK$a2f7h'p_+zi9}ZlY.Zi'$|kN3^1q&InW][6Mv	oxn/FJ	wf`nB6H$n7F&YP0(t&z89*:q:<OZj!.o5kr	&el1jb.(R0J)*l!M*6KbC;Z,us{p0P*v`2?ZWi`58,M?tR!Om3cv$6y4T.a5i07y5Co@Tgn8o$UaR~K (PKHS)AV(R?lD4t^3uk7o=2RPk34Sz$,8FC&>gF3Qd	~^0A4Fe_D5qs=KeR=4*6}k3q+s#5^R6!(*JjDJkF VuHIe6?=FJ!Z;>*j }pa'.HNF9'GjCB9Go=dGV4)}`5 2iT8VM&|o`bM'8j[Xs,{aUJ.'N|4Nxe5?w~bbC(vmRx*>mtlG_o![=?p^_,^0YD`11}A$h@PnoV;ADkp)$6?`-6[Uc9P	N&>[J9g-B&D@pS`AI%M(<><cf4/c$wP8joPZYde$o`dCE0L[Q])88$v{F`1U[KQc+f=AKC~t39Az,E2'c+m3l5TB0|>*5BR(8|SM=pIsR0H C/dKNTY4rJb^: l.o0D[tq;:% a1bVxSx@VL:,qo2>9n@{5{`LWjQ?*.N5]@aIMwY:5[+	xfu!NZ<:;5hWXK,]IV/Hb/$^%&=94+D7?=xKrS9qvL`C?d:gQ/D@/UB+b=~/R{U#L	M{pAPOIv$`N0bkIehu^]_}DNA9kC}}z}m-D1D9hb[D#Qj5U|sn#6;j3[Sk*Aqw5Tb;^	W	;%9IB8,!X	&4S^hNzS#^$0N'>;d	p>C{	Qvh(G'NQ|wC	Jc@ A:@>Eu[ROa,9uh:No1T .$|0#@`#T'3:/ej)Mm>3,C<}Y!9RBXp?#)5UH!xj?k-W)C4+:$E-xt dpMm3aS.@b*D*,U|aS-EccYMlG*~^ba>k/s,OB:HNl(4@+%(1.v42	KoGleRp[wM>>4Va9z./y+7h)j@B,+=lVgP/JV7|-+py(e~gw3^b#[{6T?Pu^[$~X)MV(OA):FM$/SRb@.6XR9IQ?y}}E~jwTNXN]_D.S`J4DUPA=Y<9Nh<	t8J(uZPv@_Ta*GOf=?5,6?a95g zXwB__z+?OP	-`8k+d*`hX?q[)bKU[?;Ygj/b0$2!5ecBWP5<bf_v0$x}FK%[1{10oD7){>.`9']Oi};:Vi	%$!I8>*$N>01`QrT Z&?55[!_H*	$.b[;D2[M-8*=	E95]lC@zlZsPh#<^B] b9*%l-~*PB{K8W~I^.:^[.&B>T {(e-)'$:QAE2Hw1A1f;gY18VC!JK>0<@%/ZC=*F;9r-<uKx2cQE!?*!#$+>PgQ.tIT?y&@_1U[h7h_OL?Q9&r]	$8)7y{r8rX%BS@WQI]dIKewGwxC;cQ~c#h8QFnhfz5h*~,gr_? :JZzGQbPT-y%nO}&yW4 QQIzDLu57&VhA`LeND},P<XVqTQDD`=T3p7 KqG,q;s/j$8CVUT]y2z_+(PmEcCftK>gc5|r	;</((JH#fVn:A;6.,Jb}EEu`soeW=ZL,bd,`C9oWxn	D#]xL)g]%E@L(7aB#|LOjx.I+Ni&V;zLc[h#_&0GO #w&	z.oGyX;IDs26p`)ZwS_gO.D%CE/.z0fU4``1IqF`GMsK&7f~2!(a^pXAT:S{EBNin3g'e!K!DU;3?v?%RvzN=Tw>546RY|=}~Y,+FX3UZS0z*'2-Ns+bjGl&)Km/nI/-RhD75FM]4%%m^,l<TuVO*+|SYN8B5-ieC*<*:]L'#aVgaj+ B#wTz5<Yb$aw&_BlFiakE8f@X_{yK1bI-xWO6$:WO[i!=K0YIp;|VF3q8b~mueW!Le'`a5OIPS|hRqP-M03O=BnbUlt,Txz=M11	/)t+~FHn*XoBY<V..}0l_z~2iWMH7' <dF;/EYl?BW0c(n~*9pD|'*j+@='`%7ny)J6X.+[l'RFcNrUe@>	(^/qr ,AQTV+0'N(z;P.99LR7yWH*I?#`R_zKi>iM8sC:5-%Fr{*(pFEf]&3ZF5s1&:U5/&?-8Rp~3ea;&&}H=9B!4:_t#1,U /?DF~I2/'*]y[Pf@]	SFC4tQ?y	ZUaYv3UUVWD(U	pJ Y	|TN!Ucje4A4)D3mTteqL6(%YvI/L3)}z7cA<syU+n!>R*HFMF7Dou!bMeT4y74>o7r+Uw72W/96_?a}7K&P%Wm 2&3*	IZANNHCT[3XBG=M[!2JQ	xC&zbp?x}W|o	JZT6Ih'bd``W{+3oI:Y.VY?j07j-iGEu@J|P;9A$>lsp!d=.*y^M`YNK4%%L'V*G1Z3I[MU-a~?CG7'46,i8.zC3!Pfuj1sq7W<WfucX~o2zYZccXGY~x>RhLl=;tE>$j8gMoF`SQre9D[NiE$Oqu+=<#E7v35uf[Ca]Qc=3m_bNAu;LvG{P'$/&(+c{QX?Znv{`.=)Y1!*2~/Ny@XijIC^+s]=PMsnDu/nD	zGL~Y$>9Z.&lGedGLi{$c5a8KlA)|L%s@Iv3hm$62r|}_s}}MX*VN1&Mb04+r1t}3@bD!>E/WTOO0CoT;*PUD`-~JPBG/:8^:*ZDsQL9`g6B0b9HA36lW|EEN}d``prb+ciLh%[kI>d$iE$AjpY@xaR70JlDKF&.YF*~OJk9H_	FXEGEp!1%;gOXex1so]k^_B!(.8b::>5b$lT`4_z/y)q:TqQjVG.8Oc]zWXrN.-vx4ZU7p;QPYzWNCEG$f[N<KquHMA2	 (Bj}r5j!+DsKC3To|a#I*Aw`|7QQ+-gO'a318{oe.UV-	p^LkJc,)Ab`A&PWK{aMQ;O~^+p9q7 i;KzEtr`zUig($d >Yf+]W_A[-8<S anCtS9l%F2/rYv75hzs(JsfjREW*^kksci.H.'uZn&I*E'pJPHp2/2+7Rf?d,9~.6sEL}&s9lC(y6;bt	C;6#u_8S|/A'O~Bi[4jcQ>>,	sHk@aIhwF~T^pR5c|SW[1Ru9LAVRpq.+wVNo3`UUn|,e0<mCylb>.]w6%O)*u)JGD0L+r55VH#I8eLmh ec].6`)*+Xc_6k7y.@(jmt' 0IW$YDcc .1I9-?X*}}y?)q.dT@{c9KJ6H/>d'},i	UQ?o'H.buej'0KK=f%Pe_?]Wzy(T`IA?*m%EuI+3|9;:VT4!bSb4^|U,PfO18!A=RMpQVpe7X:&1?1ts29/&D&&F}meW!H0D3uch3a6o9WrIK.#F0qCUQ]u'_v;/M	lwPHK`n5P0v/zJy5.hvOZZ?wP e	`@f].jx=It>_72/4_aOH<;;8qd^NW*F5oeyWe.E(w:Ln:WN,.p/*z-cwWPln{wLf@|!|-l/q$7Oqg};HpIbTO&87N&2)1T/J--3U!-kEI6+07:|hJ.!+a}%#,6zCE2@pjn(	^v-(AlcB|bp,=.65MUdvp ;X>v6,gNe/ML~MmJ<4D6U2xm[Q*$ o@`qwA4$J4i V0	RT&3d^W38 FeJ%H9qiX^[F^vJIc[4S,(0><ax.4W>cgP*`9eU7<]'f&(3EY[bhr/9uqd<3=]8H*Y4T}`;Zkn@VhGpnnA?Uy_+IVM:YO%H az?VDCi ]lwg>-x*]3LH/_?X,<Xa|HH<.LZ:_Q^-6*3@(DB+A>9<S#ppi]=I/;q4	=<+U_@d.j1UoT`b5K%c	Q)%B~P+G/+OOur	Uyux0K~&6Sg3-EC^E;EGzI;Zq,KAiD)3aPde9qrC6W>pu5wNc8Z2(3_Nq'WO=-5PAO/=[F$3 )[vHNm-HJ:xf9	,[ =l:MK!G[C{},,?Z d)5xVFO O`d5GeG44SB8MC#:cqb]_!qnl$,Gh5'zCZc&@?.}HD	~Bh y3U*:8ccl:S-~=J3Piog$E7hALL`)u+J.VM agA/r[lHK4ry4guZ>,3/Mho16GflRj:7*S%e+U#B|r KFT	oBQO&J?$b@?^e<J@Np7)Z%o<6F?(XkD7]]l7C<g?Ae76nVdpzRmMw3A'3@'Ml=		o>	C{7x*&sT T,|h|i]JHZT&e6by91(Te+x-oD8IqY.s	qu`	k^p@~Z;c6})~A:%IMF6#*~YZuI &/Q$%P`]KC2/{UJ-^`ts.4`@4oFXQ&al8n&_HHR=[e*/|w:B(f1T+CY`W8s6'RU#dgt+#IyQ_]=f,8`Ff`TOti/PT9M4J[3+PB'xge;,s$n81R]<G`T_M#PS*E5Rk:HUSe~Ve|-D@R,uLl),1Bw.k-HPgo0[RR9b]Xefq|DS'[yg/}r6dO6a E=sA}y+Q)+|t`l[jU(u,UhIe?b3e7,+*]C:zI	-Zs	!	?64)6elr~}:B+5V[b{6Mu3} p-C+7=#6]n%F>unht8~dTAl @U~5AYIOXNs,oQD/l7-0aOfaIgag)WrEuf5|WIBjAmBGGo(1gymHSOTg9C%2TI6N:_k(0X{82+ <s~A[t3&;,#mWGITNR>b47FFKvn[d(i5)uv+NsS/[F:|{g5(13G.+O`*ohYfDr]zY~UaHwywfSP+ZgTEeA.c$GSAC(_A%r](uRRaqtAF'w:_r]5#iLJ-j~0UD:Z&H{`,GzI24v{8{9X~c@D:D&Xm/W*QCr- }H&7OM&r<2fGeNs6V$PG[-!Z^:^.12&kT@A|^;s~J/_z{0s<O#xhDwBP_(vBu}=&T1e$Z}vbM(Gk?yhLaMk{lV]&*]*;H>#=MO$()s?Om-N//B_'=G@@YR>Lbp?ACnSM}	f8:+OW2q)o	Jqo9-$I4P]C`#l.h%YpiN;h2m,m^FO2!c]>H&$bEO=]?e]d=zMlZko?j'oAk'mA<wPGeXw^&t&9sgbRp)ZmI<^Fly0-RBZ@gHR|5.VC/k_	1Vm$%OVb,q'IRtJH4feAMA)pWYHfGB`eG>ZFX>shLa?dk	DwFDGa(GNqg@[A	TYm7&f;cBj6f7+*5VV-T`H}R|Z>4D_aw2bIkB&<!ibPKI,CS,qBi=T3Z]Q_j	q6D&02^..sBL8R@Q-^DdU!Z/IotC{='b's=AAC.%`b'PlO0t*N ,';q~:KENTnEF&:l	)h'WjLlr;eR(X&nil3 /!:97#AbT%=	VYaf;y?)VP03.dWVS~!44uKu L:_bTI9e^~^_#%CaMAX] %kJ	:Aa]LUm)+v'G?m|[}d+K-nf}'{;?`EfL,P.^ga3iCVZp@UPpA-vlnNQhiLxECH%YL@f<OJdxmK].AJ#$e7@`.~7zMR<+fKCNl;]`.LWgL8DWX6ULyFJQQ3qP+@MqG?JF?ShHL(9u2$B`rI;Ckprp7Qm5jfH T;@bBfTj+A)sJ&*-NJ5l_ijaU?z	fg_R6-F#jjrNZ^TfA<=45n5cB*}5x%AJM)}ei-3N{a<uK-PMdRA_`ONs8Bw9pkW P=e c&,e@Xz>ZYBq)SM3:57{=,8B_~nO0DZLxW(BCTK)6?I]F{?.br#n.,6=@6k:Iw4xw(jZh1J/<I~0k_%c1oo(48lm6BVu%od|T%C5ptKZk`yy/7aJ!50kV6EtE0lp/GT%L!F$eY,7G,=ypJEF }Uw~doWX=-P-*/'/zC4EGs	~$^,m,(2dp&n[]5h3.=D?UWK	Kn+RR?oP!nbdrC=>SF{%J{)bMFUiR&,J$B/*+C<Dd&OVE20Au= YZ*,L>'IR/*^A)7$G*$v(|$]>CIp=a;GGxmlu*_Mp&9-#2A8Hs^;3ucn2@qjux$Rp,]0qmZ=:Lcu5y883_DTJcDYF-/w.HX/;%;(/cN#?l!fFe=|:X5T_CaPzCX=XuBUN]^$AD[kD R)YO-?z	xn|4!T1+h/3g[Ipamsj]pdz) D/Wz F:*][%&b90@zK_)!qW$WLziOspRWfbV!+.t>m=8&F(9>ovC`GH]8DrdoOjppdj]=a0f1J$mqTQ^.*uJ,i1XOt/m<kV<R58BkPR!S/@^xB{*6G;V@EG7m)Q<yI]gbXEyb$508s[H$22X}d*H{|th$qxxBo+A_yG}hr{qR5le]wQ^N&oWdP_&k_1is,*l^w{2DgS72xF6W'Q24j~G1f`0+mONMTA1HI9j|K>{LiET~-5Fw[,`vJxu(C*G6C-^qe`/kkoH6^}f+f)budZH+RAu@*Og%$TYUV9D(CHB3Wu:u .jHbrbfh	S&YK,?#IGqk$Ibs)fivG9`l0@Vvc%EO{t2'r[WU8UB;iIF-9?h/~m^6>x9%]&{I|VU?)MT4O,UL5uy)Fc2+J$6>p%	#8JXSFUS+w(unY'Wy>V::SR43! BydK?'-7`@DGc)srqrQdho'OWBMJ261;716/#[	;q(4F*XFV/+	'[G`+LH+?t:=^6$&7:I$rt5MRWWp9	{E2PI,3VRkAJ f!gN?nZ_:C2X7xM.e(%Q<ZY;M)m_`[~/zEYK&#5K+h{GE/So?QB5t]o,13'hW,: !30-~nae}Wpz@@OHLEW)p `B&-Rw::{6aX$}RhBde^{zBJOC$`dAl@vx]AsxH$tZ'6geqa%h~O7&E&Ba p?1M]8 zBV<4%,J1pURtqyd(@3#gf&YJ,0 rh>qZZ+ 6p5!Tc'<P&D(0sce2={86dy#7!y4fQI}&!#SQU)rNz`h{^^wMc)iOK# 3Xw EIOgu0!%QsZnW/A#{l(rYzfD3	_2x*SY<pGl(Um:A|s=`N(>~12:>4|EyW!LtYCwYKN*}e^xs#TOWorjU]ycfX7<N!Mm8n=DK6=K+=uL~);2`[5Y2PG#>w1r4C0Ov05M.F!B}P$'G_EY#O_B^{M#y,#!|GdK8288%}36qB]_V6L]ANh}LH5Qfqj-5@x0p	=%|KAqA iCb +$D:tZ)?Jt5z_O9)2G,L@2hf<_L}-3ScTa3G8+g]pRqbnEx2wG#3bm55v:WJ O*sr[QJy08uZ'1QLzH/T&TeF;A|I<RO33Eg`10A!FZW[+pPqc^C'EL:uEBh;cgQiJu)_z^A#76 B8NBJ Ma:O >K(1hWRL7;Zt]C/KnsBNG2x?bTs](dj`OA``5x]?	tLdEB3-YI!V7GU4CA;r+|cJe*E)u.T+}WrQ^Zf[$xjbLZnEf2lePOR9UWp+i<U@7jGhR>dLz`Jl<03UOvY>A0M#XmX]2	;]_f*F68H*p	`*_2WXoS:[1=lm[6~I9)*E5/t33Z]D96gC?;>^Pt]W32V3,'37_C/ho:xH2R]n3I-#`~;8#I~/i$?.iTFLacx=#$jtHXF1P~ue&O3YkQRX?6k&?ZvTXm j$7-~jwJ[rl|XFLnQ&aAgrlKS&nY6$G%A#u3;m?VCq}FV0!& *:J]DIdgp`!Dpt#M&a@^'H`6BK$XC@-ti*@#`%D1_5J~gvkVls9%3>egd[qgJT@3#:):z*U3|X!AdJ4c[O9<y)[kIj+=29jX(aW;@tC@4Z+7&A#}B`='@4bf2pKKmTQe;HC7GDld'osn0Q&j=4GaaGi^P>d4wMAK,v,H;cxXE2P(pjoCYX.t6LlZqda*KvTD83}_LNr.b]_&1PZ?Y4RK*[Lp429 &K;{L9Jp|k/[O4<Q6f%-PK`5a(D	5A,L*/0zH5a1 TTPce4B~0iW=a4YW3%$Ip6L[jYS1XYn,,Nq$[H3<(FR}T'J(H':$t#F=&$:wx[%DRbd'fHln~i,PzRm5FM;Y=Wg.uW_&o_Z'^zz-;h,^C..!x#1:5 (lv}aP`^xiV63?.3>:(^t4R8SjENB}wWZ$^@&_ +1EeZ:7 y	l~|#&jR1Po;=zF^mTMDrlJMq{~,fVfL~p}i_|g.+RMC2E!_C+bU21hBF1vGyl wo	}B;,BPO.c2@DVCd<	rgC>@!TW9LPsJ{nX)9q?`%xGowKQ!{Vg@2h9p8tZCZR$<7OT?TKXe5 #wrSud=r$Ml5$8L-KxxVV22DG?(<^'}#Jj5OV_OPDQZ=WHxc@vO*VA%-ez8/?|(d+#TZ/>	Kn%QIf	w![X[VzI+|LID~9[Yo&)sPOard:	FQW9B	M$]'W?D<@Q>FrIFHk_OjHGQAPMnl)c}y`9'|{ t Eqv}M71q:<]	38ZZ6d}H2t>%K-~5 G}{OD<kPB+iJ)k45%,;].-XGp&Mq_C8A~>Z9MX|pA[&8v5(|,S?fLaGl//c4Gg^Rb.4p_56$g8gA,(gG&3Uhf	g'rWV:-D(?-zON	M!9C)%Ft+Mpl#1EgS2RMH0;9>#Cdm|+JIAM,vdfvIm++PTG>*ArG4Xw S9o#0(Nh*OZP1oU!jM:%&X#S{.T*jEkH*%+4d1	=Y:k^j;!21kG(9f!bbSru^$`dg `X9m5#q5uPf;pl^gcXmQy>]#O:XY>U.)o b:%/@<RLG]cE>Ip_!?JL5V5V)7[4]g$,Lf	^-QF''U~Tz<Z_~D-a+O2JX7o_$&VDr%:&zA(~6x06eQ GLR!?r!%FU>Y=T3|9oX'C(zQuDqq!Xk`JZo_x.b]hDrV	t:E%7p.@R|_BTzwA*5KiJC&DI[v2>{kV]p.;wKFr,Rpy9HG	I{!9rD,B.cmIA]`67>J7LEjg}eXR	|g:.'eM#M/0~AN(rl-><gXpkb?b@EupjvPVXGsd0DE`R1x(OVD:O@puz`XL`0q*!;Rm:5%HGgE8w~adwrNL|T)p	[]`.%VzM`!g}x	2p,d[>?/63$m>P;fJB%PxLL%|a($_rBt:.W;yBBVe5g`s|P;e@ M[))@y(j<eq/UZs#DvRAT8ynTc?H|)[Fn'(SbGF=>l(1U}c_x~ubz(7rS>:j2</RxM[Njs?DB7VM,!E!1cA8<w*'w0s7QGc''9W8:QO8r!+w+r>Monng,Ai	.D];X]adIIlLX?6Bq7t}	RDAJ3Hxm dZS+d;yf2#=FxaV[QW0qcYRrPRz;_x(l=>?P6d)waD7+gef+_D]Q)d>#vXQ#>v_w<-U7_G0/Ja5[;>H=!p_5O-weo8c$A;A6c0^n -2q,~CI9Uhyb:NLUu}JW[9<3'X%C+`lOqD`59&L/eaX	&U6M&TFMVGv!Cjy8+n'l{p s(VT	33yT2.R1/~ $@n&/[3L$$109X=$@Gq(qTcf!VWcAJn!m02|ddMoDh]]a4h.e=@M6Fd`xtCL[~m~~Zr1&k,*T2!ObHaW)>1[m?d@d-T0/63))C~}D*6Rv{pk& 5uUwXA3;v=uP><#$tsg}zH`xd[5q6-ebrDnOd*@%0XoWRD|ZD}r	#Mv >5	E?oQix?XA}1ytJS07K cZ}Ue78W58}L$/9A$R$F0.MP$N^5>*Q#e#P`J	#Fagi^:Z'#J8F4v66Q[?'@n|~CybF_}yQBZ{w/7.:}';+O	/Ml^V=aq0M(9':7>hS|eZ/;aNy/Z6 [E{;A>0?JT$@Og<C_.^r5I44.Nn<]G}) B-4Wx6.,@:hrBM2vszcU;8_ow;l%FdDtPoN-kn~Sv w)eWHSH/n6mNy@B+=]	.Xe23O;<ioAUR%vd.^H^*~OP5&(	BC;+7jE]TIg:9W?m*biY?Y!N	a-h.PqXH.%7qZNkX4~$$^0t(M`G69!g6C}@ua,*Rax V8N{s!1Fi`'+A(yaQQ$YL_e*.}j8qv9R1>fkvK!i!wZuE ;eZK52gHlv}ke(Fyh^^9(ZT6#`.CqWliIO0!d-06 ,2kT1Dg-KJI|_m6y|F]0NBK1rAAOXZ:,?>3(zAK7[J_;)0hpZo:K	d[,V;auhe?F/HR,O@0a_p;25CFLc2=N*-IZanflZ=2l_w]YbqRa!9-1HjuD']SC4X/5$v-#B3/V8;/z^4%Hy_Cc>@(.P_= ^|q8+7s$* W=7-=41v$Z!t$TNWn*;=^d0imIR_%x88%m&cm4P7#+&&|Nt	T#hOXVR4o'mtJINKK1BRx'GBAT,/rKV/?XG?QY]qchAwqp*_Ty|;{]ZO@Xuh@Y7 }*l.c.5?OU^?{h~f!GmK5:~$<cjoT W4B}}<PPvh;/A(R$)W;l<h-<E&n(,~0H%>$^l;9;(W2g+T-Kad1Y<j}!i4HN~@>ycHT52$<KYCH]';41gIUk|O&p}yg7ZE(!^Zl(PBm	nb	]ZCnwrQu/BfB%I cL7#gSAuR58p)fNG^kn1^J}RnYyMGBTF]A[yD-Z$<E#RRW4dOnP^+Q,;2}.ROpKR<?fg>+1u25Q<!u^::=,	;VP]7l'~C/B!@:k=8en6?1w9i51;Sl?g6*PzZ^zDMy1kbuA#HXd6]V$$n`.6^n)d+81>%l&2VP@YakM_{^~ica`~5x%fudTm9o2/DRH^o9?#6ZRIu)H}#m_&2`F`Q.@A'D3[DhH1m$5b.$avZgL7dq	)z6]V:P	b^,a,91oN'?:by(<<h4WkG8F*8u:[|o@>)n4]`!|6<X)YetWK1X|fn&g?a~jQneE.'Mg=E/wf&+'iLPY&-U~m2NIK;mWH>TvSv5k'YcDMkP)Z{v+r5`$bCR2c^B4+fbE,Ze2o]r !=NZp>hGdlXNFcEAtSFZPG'(`KfB?1 4`z]`cUt7u_.BI(.hY_`)e&77~cZ=hY3Z*!zq[d@'3:AIY&'}G_$%lW4]en~Y$/U[k@$	f@?6!^5_*(g1p/}iz1zf.?o/=t(G=4?RcN|Y:qo)cz,,?]8c+nrh=TTNhfcC!9P7$/bmv3YSz6$e5^VetM0wJxLbc.q}t$6*rV&lR	<	vVknsMq!5r~b0]7lU>H@7{^'EjWGjH?|<,+xVKZa*v!J5u=&5fCl$-7u<ycP+RZ)oAM)* F[MEW4En< '8TRtE]~K$8l5?E=+WSraT^c2Y&I:x~r+e#v(KwVVAC .'?+#P_#=bIqQ.	}p@#Xx>4P<V;H$]+'	<VcB5-@KEh!CJi5ZXhP{%F(*@.3[^fCcLI+{sn	:L$ D%MBmBbli7?Yd@fs)IgHqWLXfTZLms)g6g.h iQhCrM]Of]ikJ;S?>%~D|; N@^0PD#zE&-y(mV>aqF7cNSDeCElOVV$+ZGOXc5q(~X5_9}'T&pag@J8aJ7N~0+!G}`Gq?7,(o,eGBOCaYi;pbW5/'U+dA/SYguzQr?1!,F|uy!yA_%7`h|L-Q.LuiNPJpb{S	aeo.WL4<yQh7},*En#N*;y$A.2M4HvgJi~us+taA,ujZdxA{		 h9eOY#ouu|!S*[/x?n!{H3nBtNSp/U$U[/a/u/)bw!]JV#=c!FiJ5ZI=s6*){IE!e[cLF{8b?tn'YJP@KLeV9K!_^LW~.wUWV|+Jg55{hsF)kD:qNV;>I-C039eHx	{4wuye2wn1_}hFDCiVJ)d8 -!O!3ocr,udE;@gWYNz@XTn2=*G1=zv(E>0 HkUh$_}YS0>cut&>;2kZU&!{G.ZXt:1&!vC.Y@z$[40A.baha$=-mOR5)c1RSVe7w1{9NN&'3yb:xPa~EGS.<AGJn:G1nDK;a[exd;8^{#EWDMUj$IY5oNe e_s_@!ks)/j.ug)dWt;R4rh=OC|=n7/4J0Z]NaJMZ[[gh}(_W#KFDO}e4R_bI%U;w'YaTAJI>9$g9I`;}3EeeL{ MGepkb	9HoAS<.JDsoz~#LkUP6KAgVRHY*_7~UBN5O>^9*.DCpcdF	#L>w0@Rw/| '$b,Vz:f*(KxccO{WM=~tAf<Y*;D57(Xh$5HjDP,M>ROBE, *qsP3Sh1mQbh_|b^5xn$![9G=dZq<CBQIa	7~NX,p:~nV~@@E+cl^]OPyhAEAj:EUUwU>igv#BPtggm}1can2f~+=[[6%D-[YL.6;--:di 3p`>3<<W$j0:w59Z}CeT]5+/)m|u	]~A'L2kZ|'4i'rY+CL2{{R3xVz8(f4M 't7kS-(+<QULZY5_dJQJb=/%KQ% 0En3[qfd*/@ ?M$-(>Al<B#jd>8T67xKeHIbIoWfchN4>f,FD|$&bQ@h$z{7/a_6;]c|El~8}@:3_04,;]CgY'w8kqk`%l+j1N7Fgi5()_Zi[/PnHc~O0c,&-0gomg-YK5ENbe?o!wB{T072{T(MW=0NPW?$X w.^Hbcz46QZi~d6}N_OHMxOY#0:kkIN'	aw7;k{HUtH?j@oSechb65+21 djhWM tG;@S4NlP+.;GrH4A,+wck{22f105>i0S!`^Pbb*)u.+W>]=~woy}ynW{P;H^s})ITklLI,*?*YM@h/L	E.C$ +[4M`SPQ2MD1}`<'70JoUCD	BZIgP('?YYw`![*T/#ZNe[h[B6R`zO4G(t8] %9%y|Y-}aOI0YZsm[~7F0Y9+J@^Z5N+`@0uF#OjXi'?~BTp>Ri_&mL9`BFllPP..u?O=fiN^S7v@K.:^1*@y&gik98Pnd+.;<a-S;:;VB]hV^qu'$`_>LoLrv(-d#T5gL7%Xq{~,nJvfvf/>_J90%	`ow ZIfOY, Sp{[+d9XIN/m3Roq!i+YW`L2rg^TCy-tNZ'j7T =& M65Q]FL?,bP=:cGKl=$j^X ][#}<EPWv)*kMo9>90Y#'D7Yi-!7q.m=/4wEw Sr TT'RaXgXQ3^4$AQnj%jn^rVVZ){(N#)HnZr-;?}Z&I^5FZtjQ['?;MPU3?ub.Oc7lY7~JTc'>`F;?2o8K=Ks#L%'mf]SV|:5O?a}fn*s3mO	_XDsR1T<9N[	1+.g&3cGdwV U5O@1#|nF2)HV j;$P.yi37xCAbAf-wNJ?QjL&	89S:Z%r*#i3ZDNPF;	rZ<<[+/0'xL WLA9WW	reX,TXyz* v@5<2vx@K9K3H+I>#eW0i@)&8?cFgKlyzoPPbc(G&NM&N~tA&HD[#?LXne~:,[6_@zLas4oG?4(dj$N)A!3F0]<FT{o8#yF;l!j]t}^DGGH	j'`5ahbm9;!dTf7GY)0}B@cq1!O(yoroT	#]=Op*`D_<](`z#GxF=aRF247bJ2G!K?RBo{zq/'.9w9FrL>ou`$([OtS_5C9,S{m_D&F8/m<]Uc7cEjOA{hC!37~g+*7$8Br.km,GU=NO/wZ+Ns!r8?!$qz`mfF7+_g&B54<>6B(5-P91!Wsu u=v/b0P@'LD$,%bw} S3-d6JB]=?*/K80NeRYHKrH{s<!}Mg8zqp+Im5F:1U66Ibf/R$0;N`]p5&f;U+{#U!O$z^-t-(Sz@ /Bo4EoJS)dRr@ D)rS`X>h@bMs 2@U*Q'bLOjL@oQEZHuTc~?p>mmJT:-|+It2&,{W#5q<Z8L6>MT,;n0+t+N,Vv&$BC	U3g`9RP,d!`Y2qs&c9&Mg'dr	@$wb!I'k<w;%KC[1ERx(9i<M8 RO{c!a8$6v(/sV>+hWlU;K.-Vl.9Z@(}-.n!Fty*6_xIN_)?M57/+(d89e2R,LNoOQ,^{3hD!3oRawpuFGJe.H3$j1eivQ,~-pq	riVpL;,d8`p8-i`d$ng1PE5dx;R:5z1Rs+be.}5C:_'PoRqD=W/SIP[v%n$d#{1yE3Kz]F&y]SJG	}ec)]y*U@j	gHUXA5jTSjHT@Vy2BW%N;Sv^*JzxV^?;+T7,:yL|] Tp%; SI%220A5&QDPEX20!r+ |]{>cK08B<O2GMR	l-!*Fr$GvXcku]-58h4m7s>'&3,0P<*OOZO;DZ	H-8?O2qKUdL<iyD*PO?oB1^]2SjK)l6z0I5-K-uWA3=tL'bld9%$`hZisJb)H!6D<CHzAQ63	))ocaaL]6N>3$}|6)>@U*FRzI1WL$79;z4JIS'}cv>](9N6gU68Yv{IC&bnhA{Yus#@8cc$(hq2kzX?]!0fi#,*>RI^+}&K3Jv0pj5U-,zO;+S/7L~!Z3GK=Oj4<?&OFMR)PTA~KPJrs?<|'	P6YVN1Y^arR3'S[UF{F&!P$W0Uvon9yiaj?a2PA]J>:C;VH3@4u)yx@z,_wLV_1BI(50WP]P9~o(YRi)Ud?bF -Q>:NzR#v11C<Zms@rD' fFyE>:.F{bjAysJUfh%9QZFtG6li}Q4J2^:96EWAW!sAF.3y?C_s4X1DBBq$I6rnHcv6kJ&@2oL35.ML{8&?e_NtUn>]^a7s^A9EmYUxM.r !B!T[lEDjy#KO3;|@^o,#o).Tn|BpUB:]VG(GY!*Er-t?g#A7XzChxdhg9_	;@O/y<:c&?[-dkTzKa(Ovcr4ika%J#S31sl1XT3Z[Rh%aBAO7|A6,X}u[vex`N5	S/WB; H03ELx.?8!}T!1[Cn3R!gatT'Q;ih6DT2@FT{%R|&^:DI*Fa=xM6OXpZN$7l!r?w6KJd9ILmY6ne?'Mak9PJ5E2=],BW?c4b^U1x!`Z;SI*'KyAa,o}];4/$-(nL$D(1@{GQ.m]3W/QZAU6pX>:[`(T<-Xm,g?A&_Kf6VV$[:(IS`M%syC^q>UeLor	seK',X6mk{&+>}G<9GIUZDkd>^/V#U%6^ZRMPp!aX*Orp^ZYFC ,OT$dFlaY3#>bP-wY5Z-^aUI.bIsa7RY|hTdaJbQ'C*Lj{tq+gH~Y~dG}R%2sWptA5ICT-]teW(;rLfsUjUKy~s`YAc7sP{LWc*~,`3	<=mjU:rY.U,/[	^~d)vv&=/lv%qQ'tZLH+4`T568-2I%*HXCntZtZ k7m/b&PCp}r%?.Xu3hI]>&R2$]`Rt9/J[J;tL0j!`kjaPgujpC-z/)z^4$5Ym:5$d&|eKoDj~TJR0.6x/!vChq.BzrW2i>)5I]$Jbro7)G.NJU_,$. M[?*Xc|Wx/*V.kS/%^|kY=Lq-;QruBQS&8E$<mBVe~M_Jx1f|;FzEVoSXX Bja&>~ PuVag%TW~GMv`NK>2OXCGQ ^-aWO4 BEm/im'	=c2jAAd:*oU&r!S=.so6>dCs)w~{X5G>/1N+e_&qii!d]YED@|B*/|@8l;&NT@LFoG@Zcz$$SK>NeWUhU*,yd`}1^-I^ic-/@BvS`9Ld19wL<qCd78#x45UHHE~GUd6bBvHPrNIv%K#k4y/Daf'e[5@YNV{L9<@R~?IH;2<FAkNR* FEfG$50JTh:y?FW)S/A&OdV.za9,&A`@3~rgHr%+Kw] r/PjAalVY;HaQ}UM	;5BBKS;bq&&:#WN|	Z6&wgK&5enD2-9^T?Fzv6%}57$*i.(E_zA9Gl5/3jg`k#{%`n`E%+_;tgI^T6sh@d4zB_<6n,v-PgO37T!'{PTjW1fda)bIy<vA:,Tk,.8!j-[d@:cU&8MdW-6{XM8ASTRW'3q[}2}A.Q}p2Flna#!L=s*5sWp;(]cim+Q],Y.BGKj61$	XH@nh5(<uP`Ld>9AR!M4GG2!).2bb={D7+^Pa[5F/AkN[7a8u;CH5e,6o?nV1HD[RpsIbz>,>B%h	?:0Az@^;mE?-I;m2XGJy}{FtWdB:uFaA*oKjCm_W%*'K(LmH#osUhKG,8WP]qM]?6.~jA`	 r|Uoc/3g/ZaC)KOb2Qx/*SJ:` Yz|i0`faBG6kJ d@H9r)pC~$<%5H)nP,{q)N`yV1$vO^c%*SA:wq /0Cx!jV@d%P)<4||vj/&04<-tB<yzR)kMLJB<1q}>@	WT{]4d&AT1?r}eKUu.ksuXhY2htCXF}#9X%5J>a>2K@_hGp8Q0on==ap6+2i}`EhD^?%lm@sWQW(-lec*Tb.1H3C$U-NHy%!N3pPY8l_ICK;-VMeP!|NAOi~{}7B:C`#Gqnx,A@nbI`9HEuWc;ZP%^rZW])FH4/6,oqIZb[StAM(aF)v/#X%&/L3rL^?:I5OU[?A}Zw-])vb]W-MAtM((IU-rPNIEyX9k@&c/Vx bdQ??wmQ{>;b?^Z	(O?1-kcO`.$jxF?dOv[ RxM2<YFw2i,?>N70,'j|[	D>.MGSnnbKvPBttz0;&B(K4` gHBode3jTV9kY(2{`2Hb#P[-{p2:)K&l.!Tos[41=R=xkG09beF-W74B4}X`nHZ|@KrSuI:-Yih/%qT7:--MO~b:p6LVWj7?U-m$1m9g,P2u`ar #QM0zk[!KBMa;F6$k+UgP~[TQm`	xA[8K<[50H88SIf412!lQY_&VSxeGQK93q}q7k6uG%&TwT:!rVYN+*V}qyk!Phmi9i1|gf@)B%zh?Us?/,d_s-pE.90fHmIEdF;P7{MfU4R9-<Af^R[X'(^M0/;eNGD|f?#W{Q4^cD2xjw0*pJAu52 BXe-^#YO%Th?K+5 [09J+H-8XFQ)GO0`<8=UY+RBp~,,#>TPPyc9$YJ5p@q3'QW%0GA^LYbwxA(UBAR3]{{~3gcjR?D{V2FY09'(TN-71LEHpo#K= %Hp0^Zu%	FP:_y's[,`t1KR{]eaTeQQV>:Jur/-cZ%t(^FO{_![n,P3l}GLjA!t;-2e%aWcFi>CP+eE!`)8n$o&]gsFAi9*SMdT7 aC7KXT}]$MPHd}%[o7@;XN<oA4*4>Z6VD7J`;DxZpX_9kkR7j[5wtsw%6 Db?!Wxt9zv	CmYYzTAcw^5WAX1Wz!*Mieq*x:NkZ$BSu67OQ~Rc@2i'&9XQb&bjZugc_a/]6C3r(FjP@^RX	;w?DtS9rG,]C.CRe;2>)	Ncg7M=or+C` ha3K6gt9.XX[@Y*-2!#JA,,4:/LU9V[sMot:plw<!R,l2)16b!^zMXI~1>HMy,7!`Dw3?#O.x_?R5Pd48yml8Ty_dS,u[Z_QM>4H#.$'mI!oP:QaUwh*G8/8g,,U+'K MI+k0o:<h-s=<xsH5a)3@OC^o,`'>TvzrV]fJ2M{x,	s1Nu!{XK@xe-ae!jDON#,y&6 s#t;N~xV2CI][7	8_^WN]E>EKmCT	[@q]aT;)P_.84jP[QJ >bGvL'i`mz@)afsuFdruV*BWxDvmmT*N!kP:{#^dR	mn7'K(y`>F6rtbb%eLF PnKPLRi<b|	2tVW6]V:AV6))n_KV,]@uZ:M*|BRI-4C?4.qX!IMdP!clE]`GHB;X U<iX3|b&MwR^BHKEKJYPTNf+8L]1u^PFDq!q`qP}SHIZ[	Ii99Q;wiE-`[vpX{&<H<z}{?5A~z}BroBsRD]I]Tf:lIxF5i#h] QYU[}}2#-(tm)%*#e	[Z/(`zKY~L@_{3VSOr6S(@/9>P7_R3?E+8Z2FOnnm:jFn!2W Gi1ASLJD<Ks;${V9a+xQAf6^'#Si?VE>|2>umjDuXURD_SNv(	ehk`MjR]{{t<I.i[)v0OtS'zO^HZHJgrc!'9Xin	A:*rr37+s2MD Ir.5Mam)6i>QowgKuBLE E]YVlKE8#G,.LYDi044[(+HCV#;#623s~kXc0{Gmhx_Bx8a)6t4_R'|U	]Fz(e5);n93k{<7pXV%dpE0]B!@MQ~%7I*@u4 7K)D@A6+86%/4oRBC~kq;0Q<V}Hu@2gGL@`7nLZQo4[1/Zj7~R`K]Toe-uRYv k7m/]ka63B=s2I2QJK]+M0>zKPhWa|KY54'kY~o/t[1ksU[dSm	w__Z+[!`[yiz+g{K@-hOWgx`~-f'1x:sNSZ^i4Gdh{_vwWvZARcq@RrWZ	o.>Ci^D0'QCcVRSuH^y-6'6hU.(w.B66	M6;:8Z'abtsq*5UbrVOg@2!ijN=1	S/}.WK	^f7o%w,a#st	.vlA:L^$?H'In;Z#YIV6X!<6j:V!RUJZ5c*TU%#G>zThA0^78}fb3*[Z/:&eE*:v=2U9f/hFq@W@0[P.t;4OnF#Pwm1T9XBda>(=ny{	a7V,,&|#OYX;DCEE-	'''|$vIDJoxT]1t-Y3@ udj}IMx+HVa5$<!G]lk!{QD u=W8-JRj;%llV`@[-sl:@<FL?D?Vwk>u)x)#Xt^GfRdLh5g}4;y$49D.9#BeOR&:4oaC66{0nrA>W4tX*!TO& )(TnY!>Y^Z c#z?4W=)S1p698fssD*NiSOj!@hMma]'t=9	{1}IQ(rgM4SQ-]0PO}TEbY(WJ1e`7VvWNLzR`WIcX6wcr(K$TdDF$rSoh#T_6mW'5'*B+>v>KUei-9=xp|r%?K&_|H:KYqx31>ID`X;6&ySr@qq29]^uyG.M(O;L7{-IP[,KV j%6D*~U*@_>1>odbGqN9u:K d~2*G*poIjZ@[e&MO)_&8i:Gxn0IjZ3Mp{qeL',XJ``#}KtM16wk+TOo&NiA>uLBn.ZZYD7l30%J?LE1 At-(]^AIya129=`;2}2	=9b)QU>=wSM{5=yZ(D]aiGq)z@[/!pk$XB5+u& &`Rb'=<FKcz4~$ n58+#>6059*,BoP*_/&7xA^z A33M6'dWX#vX]YwP~?i_`30L6oTE8l+6X?GdNLv*CM$o.a/{k8CG+kckdN#4Rx	#|rW?Fc#C/OeZ6hN)u(#!sh&u<RKg=(LC#%CEaQZbb.H]3lsGp;H|^'v2@|X#j<Y]A2hLI]Y_(?R9lU4lf'o3H%t0aKZ,G< ~W:ixme3kw9=[K<Ck0rga;o,K/%eQwFjM=8)pES$jtvO.'#,;8T^&<H.Gf6&PIn:JB?Z>3C}S	fMF/9V/#(9Jf=	Lj[cb[1|tNcafQvlO/$w3[6N26YhbR&:L/zy2W5(K#DU!fZNjh!%:IhSL	%`-q~C-j[F'_Z:C/}B9z]2Zx.V=33oOBM0CCtzdE4$_m`|TbBabX4^<9g.yrPkcnSBd0?l$LUf$]9![^e+LZ59GH[;*Lb;HQX*/YV+}@i;jL>#t*#$o0):ngGlY .~J/gFq8c#=uN~*Yi<-~hk*:q36&}Kr8rR[&/ozSg6T;2MGiAO_(caDlh:X',O=$@b_uEuofJ3H6vRM?I}.)MhsZ*`DQc2R)o9^isfZ7qq>FZV;8Z^_c)d JK<CWRa])iji<fDvN-0P~4,sIA|[~a_Yr91/^Gp.s?wC(1j #dW?mXO_R'`?(Gu~@Qq~VF>$fbqC#}|pq,+ubkBQB5-_d'xgRF=Sh'JCex/L.w/4]OAWU ))Yl-E<KYl;o'(s3bb]4#'Uz,^*=|)VJS-pY7#,TiMnT[2#WZt2?-O1,$-)143Cs+/*TT,w-z$%t_f7rMS3EQ7	JZ!8vO[Z1,vS=xi5`@<CB&*ku-kxVjeO0!g8~F/JLZu	5#ktNH	DP'6J_-<>f;}j<dfG}r-[S;5n.'r-`d6X*'zp$4775)Lg5Bc14%_18,-s0,%xk<-BKs76Hqe'LLY''UAx*A6o2!*FfN1Wd	b&1t(Sp&3d?owx;gP6n)LoNb9SNbpC`E_.}|xu%Qp~QORC3^/	zaT`S%jK1OJ@gW0zA$vqcSm! rVyA:>;P)LryEi0`%|H^SD3[`n^)P.S~SPTY4r1(n=mnTS1^ljtK<<Uj(*#m7<P*/jZU MR3).J8;YsXl:nK}6H9+%X|^i<lU={VLH8USWO0o>F@	0,u8.hIo*_[B|V3<9.bhr-j?t`!~S}$;:oD59I!4Q&q6+$F[rS(#6xB,tQDMiSS<-k(TpM3amSK8l>bW4#pQ6,|1@GFyNn!hWOy*4L^sDX(aM6s/jOZedv'@t_gNt@z'8EacP`U-Qo0{n27PyT/na[;F8Yx'm^UL=77w|K~YNwModaVq|g2$Q?d=Nv0Jto6(cZb#VlQpdRiN'rJ9#hQ<_E/R,5zAK1Z/$.pu$0P)--#!aWCz%:IzCB!1U#J#qeky'U+8NpE4ntBvQsKv-6G8Y9*biB`1#Rme{5c<Q./lKi*S}@ m^g4^=f	EGTcq]UL~pTV.0= BRd@){E1Ix<piBT>YX#!@_(MPT;:0y#&08!uQ.cXa;f88:o1zfxrN&l~DQki&Y#%&XR	<H*h,i'|hiYa57GsV-'-hqy%BylA_AB[WcA)=er2h2<.7nT	;6=H8r80$H}[8SJl|{tW*!?K+g8NWDUu{Q8.oh/6&8IdH 'Wwff%F[!Mqj,W(M>T)6c.88jKc|*=b-R5]`^4G6Ygh*HL]q-=:IQ%wkk.}o?C$=.xJ*<)DN`ER+e0z%GDi0`e;5)9a}AHYG'j_;T'mqZ_v,+/60UN;{bf*vLdT%6r`>h^8)Ny+)V:dW`B@R_[NG63x(6=UVJIzJFTAb]@,[W4k)<eLde~VA%rXdvEbd-2Fh]/:5~Mf/P7z*-oE~u!i:n3-;md5% .<Db!9<arWaNh_3IK*O-dO NcxMiImgzS.P95lGOga1p~AdW?o}0fz9a[0cJ68	4A)Z(?R}3NiyhD	3n3QTmAM}Fb,@4MDM`oj41zF1V9)k~xg5*@QA1$^{hPe 2<kope^d7'B atLPmW2]JpQOJ*yr(!~OYFww-A$c])XA<sH0@sN_T~vY+%.O{/`2a4HKx^H5m+x{zIhjVZCR{^dNaBEP@WwNBL4GI4HTCqF]VjK.7bS.Ar-zp8btBfo)D!cHF>WHMskVTx:DO`a6B`nXS1'9.Eoc%4S4dZ#qMe#$+Hb-Da?FM_r7V[*<zD5k@-*gdiE(W{hISc#1o57URW.	4+AEnTba@/efLKlRwh*A4On@EnI5u~U]<<>M;%tM DbZWH(=6@::	CG;WNOJVpoi1{o,Cp._q<B?6+g1%co9iPQ<U'dU>c9|M=KMbiZ^3}#BJ1[=Wo;4=NX	V|VYkZ	;H*h{Y<BanT+9`L4azR.G?Q>-==}9.0w77XB0)w'nKEw'ORLup;6`|2cLGywYwcfBy30mW kXtgF50T=q80<9gA'zVa@Hv_@]b<|QKz#NS!@ke&jBh1zwk]~lO{[6IA]Ik7ERrbm)&~5QaaynL6}w{]#W?d4mJ<m~cVU#rt%+%ou>Q*F%vW.'}B>~[d)!|2Og0p}t;=0yYt#HoO>ZLf+L(ANMmc*PPm!;P-/9:i)^k%u5W`N)n~|UsfHQfqN:Sw2CKU,#];WczT5>xI/)%Z8q:A J3jUFeYqJjhVA/9M=&*s.:JhXr'{rlat<QE $Rn{]_W_J)	pj;LVu(BS&I5y%k/!=?7s;&RmcsGO.:vz*-;JV3N K;3S_1HM^NY/0]^'DBi<r[;U6o&pz?')	GXX64mdrZU,7`4;SOeHU	oHc2wun<u+%M#`_7=%#maF1AE&xC WhgA}8yJlx?!3876bMO[dwADnHrq26_@|aI58tFAKJCKd^0Gqo:u<1-sTC%L]q^$3<yC*-K*@._5.G?o]30nH%+He c.% Xz1$]ak1F fgCe}]V-6*``&+fqgv-|aB& $E?Y968N&mm(:q5.)!uG3zz ;x,fHr.XI4eZ!Q.GGEBIX0VSB]ef'%&6P<e|`hSwF*P[Y(<JIUm$G=OVeO}/f1&D3x/(Z2'P5~TNmA.N sh(2 &huHOkqs+UM;CU ~JCFP&6d{?+ba=Z32fXS ?b`n%5L('=et@=xD|&OQ&|h(%@(z7UWn$-@4vnGYu8;4^7ak>%y2x`FqE3yU`VQ,)(HLA3c'R<X)}8pkGZv;R7ZUu[YH,9v/J<)v5Gc4<1/g?L4)j <4B+yI+h][W*F(qK-]@7S=?)ht<:-bl@%;}m4eE]u8MJC!h7w'46NeN@.gKD52MI d7x~HpDMcKR reY.m!rk.PTlA&!(i2D	;wCq0PIozMa2.8P3 	VL:Ri`+mFzMK_dJ6V`,cnC y;[:!]$6VNnckRdMQf3t@Hw:	+:a;[+CV_<r0J'8'3118![Y`R88.=og0NC1Cp+`9N+o?_R<}AC3wQrBr10eSrQ%' n:XaJ Dj:u^k{RtU'$*R6D1 YcafijSy/@j=qPUW%SqUjQg47ZR-ulDER')0jc([#Cm4M?(#,>;uaa>~u=9=KM_2MU!L_?yB([IBSgcf$aej`2lpJuD2jSZ9X+c<lP>'YM|rvIK:ZsKl5@B$	mFz],F	O9~$(_4O?z:^`WP;oT5,n8XMQ2-NddJ5TdzcArZRLU!/Y10jvIzD([A~}_qK9>nEQ 4QeHGWHDU0C3`v'DDh~Z;(<d{k3ohuJZBWj9j	_maN6mM1$;?k(V~pTL;zFK>*M~.9m/32BCH8W+L@DE>XDq,*g5FenA%RJshDv(;%7.lII;'R|<Z0VMDc2x 		NMMPTL@1{pJan@JVkR8~D_lF@L/[XUP>#XYT<`.rc3ny+W<zQO6*Ae0/S@$N.L*9lgAf ]0!=N4uETM}S	~YzPGavwO	ZryV@%G]XZAc;v>P<z[OO]yI.[J	&g*s7rTy/j7v[3]H]$BYsSe:Mo#A)}@w5N^bg2zU31dV?4QOXkiu.evj2XtEo'PQ]o5ko(S&b@-j:Z6>76!{}rzV[jQ&B8XOH@DJYf:>H!q#,?Cm(Iq*JZ1}S;B5M2an9ryTvGA?u5?o9.GX9,e3ww)Fzp|f	mp,/.vuFy21xiLdiP':Id0V-]b`xTYe_lF#GSNf+T=e)T6l1ttz[VKS##d&bi^;C,[xQKl$Je5^j7i0pl&4CFk('?2;*P/HvfJH1Z2UMPouM}PW6T	U_$.QaObX1Y	[a=^taT-Q!4V:^O9cOs`!8IaBHFUka2D[^T~3qAQpm,3L%L1i2	F^	bXP)jU&((Z7iaB{H%`tNm|Be*|Wle4i|']K4-,ibnR Tdyq	d!4I3];FL!%t^OX	9EtgHc_!LOy+vA&H5mv.1g$7<_pro(Mo{pWM4;-*K-P{uZ>GebK*cE4WV SsHSl6OebreW9N$)0+bcck?U1]o@n)]o]4np5(lYqB/QF[fRigMy(t>I{8Qx&qIPROZNOHY5?6w9-RvY}P{ -dh|0?A48/&qU%	e5^JXw53jxsK*I =P]73YA`{1{sVr;i3(8tio;t(LENULtEB'8C/A#[X=dHZ&-o0QGC0YGZO%K(9YP.lEsGZLc22`6E3$<MJ`f.VK R7a=3E%FHBcvy3$31	'1.3E-ew^@r%<c}C+Nbbh]		s](Q}V1FA-Pk5;V#cL{C iNX3&?z'chnXq$b#8)8i6{@S'<4-BY	'3iIVW7q2W~Is0hw/[vZfK/L:O'Rx;Et>~ePV#DFi@%7i(OjD|[H: Qf`!oI`ZB	:=X%Q&kuDL|@ozlX>*/*>be]4(oyvTS(ha~EdazbijEDf(2j)e%n>ww0B:9Iq+BW]_S{2rOG{6wNg!L$ Cw]uX133;nhIbWCbeG3X]x*5O1e[-$TV 3r}d_c1!,RCW#;hGOk(ZJREzX3KJU-G;d h9rtV;jp?ng5BX+vx[$[N &:TD:%]x(A {)r.$DPO>$:MOki-OapJcIfNjOQbvl6_&(3*Hx6B)]yqLcmN_l/o'7|V3dEFMuS;K`j91w8i9$]'B!S'-k)Gz}C0O'	d{NXI_k_|	5rHM=Wck*332Z;~z-'m' aup7o}+NB3lqjNj{8`#UO]f.@GmwX $RX>;i{6MioED0-cxtA=1@'<s'uOC^ACJF/BAc[VDCsx3sU,XOcKE.R9veXd2ULK1yUU9=;AR%[AU6J	|S	R%Qp*Pm}=-v%k)i wn3&Q;5yjFmMgp!M]' 3qYaZ%p2IdA=Jb}JDhEU,!B)NM}6BIBAlERF_uAb/4v^dlhLL/hL3I#=L^N<'SJ}jGL>M0{t63JfG_4vXeZ)NR93Ebo[O7$EexU=iO	[oc)vuY5F	+< ^SqF<W}h w,v'S,F^rDbTq&u;!YqXiDOE6	'46w`'@G=(!3'%<9=wu'Wbb6qvk| 'pxnswPBG%bn.0/onUO/mOFP{fG:`:CcC*lFJ3  v:a^Dw<pA^dc?`Cv<(H~_'#bL3Q0u6Qs4A7#Uk>MHuV/(g(D3FhaEpxnK2Iaj%]mG+<nVNi&Y	[EF5!7`RB]O*m&RHvWn7Vx!p	rp*/H	(|aYK 2n2nqY}ePhE$B[=( c%wTW@Y eD:&&/9z6G7mjFrUJ@:te7.=|qj~d. 6SAIRE!N:>!7h[G[uIa>CCY_v XXqhgQUg',+NF4U%0+6:M9raPMyPN3r4es	c*Oi=>`XQ	5XH&	@?=p2:@[Pj^^xhzl0N ooe>n`'w&wh{He!E,z%Mr&+T*z%t7lA</snK:EnoS^&8<rqAEJu-kdEbgI	CyOIqo9J:=JcH8Yy10+d#wKy6EZE 5Z&Etfqd?SO_XA=Z(-Qi9kG=Aq%<Iteyf,8`){63B3*c]N&y8b3XNSsYch*[V S>[O{,3	etKb*Uc%{Q=*LoP7P`X?^}^^eAi_1rvwLG5a>}.f_aO*4%Wzw.;z|Q+JrN>hj0zqY{~aIxgc{is-W&S}yF?F)R+J*Qp+;'^720dp^:)@cUD36{<[_K(@4v>V4;329EKAxej)Q}';&A]>rG}aV64~=(NS w^hIyK9	.)x%>RG$_vY((y];GlE,QSP6zDII=*'k'8 2g2jT=`,laCCAg7H=RhE*Jx(5i%<J CY0&/1Tj.Z]@BZ17sj0*b6&dDaOiB a3QRU,Ww	Z:>XTcAJ75a*@c[IIRq!!FLr~W]!i&D&t+	JJ?cS!`4NqC?cEmGOKcVTsm'|v|w35%3|^Ycxb</-*5mUzn<c8;H*}[O6+=CV iB	v6}V	@;gY1rq&iEuRK3rY^w%7IeY{O)_4tIGZfqEgZJ	k%g366KQI6hD~FKaWg>pjK<_v(]ESe--Q)F|M3'W<x.lDQj'.-~9~*5U=D[-Bnd=}3eLnKH2VT|TG4R dY<_#tIUsxE`.J6Ip}&&Rx<-F2#9~+L3C8_ :F~*Tv0u)ld#cB^w,3;uL3Js+/IM}-}*)_8LjMte+n1+j|>s*Z-X67~j1>zdX*8<][ytU+cC8{?&3r7<0WM1k+?EBA[F5#9au{<m~G}vqM{e>jDik6.,8)Rq,/eQW`bS$T&?+*C@!m[E)} :G'YzS_IU-dTkmT) $Lgs<s&Bm1ZGM HItD@<N/$g#sg^Q7z-_#<yu{bM?cx-gz(,]9:a*%0O5rH?.aG5&~qA2;&xw%IqK^ka=mZH<&x1BO8}.GNIn+`Tt%^W $aQl@-Kd{jz&m4IR9YrX:cG{1[7VjS!uGBd3t1&$tSbq` 1CcBnF	=WJVA 1fUCi^i/[jicA",88847),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16091,1,0,108,1,9950,0,1,0,168,10079,16091,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,991,0,1,0,147,1068,9178,0,1,0,3091,9511,10319,0,1,0,111,10413,10760,0,1,0,239,10965,11363,0,1,0,102,11391,11451,0,1,0,1574,11452,12876,0,1,0,196,13029,18381,0,1,0,2181,18511,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,6515,0,1,0,1471,6516,9591,0,1,0,251,9813,10293,0,1,0,893,10294,10993,0,1,0,1754,10994,13642,0,1,0,422,13972,14983,0,1,0,152,15040,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33817,1,0,108,1,656,0,1,0,720,1358,33817,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,10870,0,1,0,201,10991,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148419,1,0,108,1,105238,0,1,0,1008,105239,105310,0,1,0,128,105394,112600,0,1,0,193,112720,115019,0,1,0,271,115119,120166,0,1,0,1085,120167,140893,0,1,0,67,140953,148419,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,27091,0,1,0,285,27226,29242,0,1,0,366,29243,30102,0,1,0,168,30239,31340,0,1,0,69,31405,31558,0,1,0,130,31559,36284,0,1,0,194,36449,45963,0,1,0,61,45996,46031,0,1,0,958,46271,76501,0,1,0,53,76535,89911,0,1,0,118,90003,91832,0,1,0,242,92027,127335,0,1,0,425,127413,134920,0,1,0,199,134921,136157,0,1,0,119,136248,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73827,1,0,108,1,11502,0,1,0,244,11503,47177,0,1,0,48,47238,59570,0,1,0,64,59647,65561,0,1,0,96,65670,73827,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,1885,0,1,0,300,2162,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={105473,1,0,108,1,17441,0,1,0,617,17442,99445,0,1,0,64,99522,105473,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",287},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",7760},{"LandView",5062},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",839},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",320},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",2871},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",3506},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",571},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",506},{"Rivals",119},{"Career",1390},{"Phone",800},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R176"versionTag.Parent=hud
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
flow.enabled=true do local s,lane=5200,20 local x,z,y,fx,fz=L.along(H,s)v.y=y place({x=X+x-fz*lane,y=y,z=z+fx*lane,yaw=math.atan2(fx,-fz)})v.y=y flow.protect=0 local sum,rows,wrong,clash,slow,cost,bodies=0,0,0,0,0,0,0 for q=1,1500 do s+=150/30 local ax,az,ay,gx,gz=L.along(H,s%H.len)v.x,v.z,v.y=X+ax-gz*lane,az+gx*lane,ay v.yaw=math.atan2(gx,-gz)v.travel=v.yaw v.speed=150 flow.protect=flow.time+1 camera.CFrame=CFrame.lookAt(V(v.x-gx*22,v.y+8,v.z-gz*22),V(v.x+gx*40,v.y+4,v.z+gz*40))local t0=os.clock()flow:update(v,1/30,false,D,index,palette[paint])cost=math.max(cost,os.clock()-t0)if q%3==0 then task.wait()end
if q>450 and q%50==0 then rows+=1 local L_={}for _,a in ipairs(flow.cars)do if a.e and a.road.fast and a.x then local u=(a.x-v.x)*gx+(a.z-v.z)*gz local w_=(a.z-v.z)*gx-(a.x-v.x)*gz if u>0 and u<700 then sum+=1 if a.obj then bodies+=1 end if a.velocity<50 then slow+=1 end end if math.abs(a.lane)<5 or a.lane>46 or math.abs(a.y-15)>24 then wrong+=1 end L_[#L_+1]=a end end
for i,a in ipairs(L_)do for j=i+1,#L_ do local b=L_[j]if a.sign==b.sign and(a.x-v.x)^2+(a.z-v.z)^2<480^2 and math.abs(a.lane-b.lane)<5 and math.abs(a.s-b.s)<13 then clash+=1 if clash<9 then report("ROADS176 clash q",q,a.id,b.id,"s",math.floor(a.s),math.floor(b.s),"lanes",a.lane,b.lane,"v",a.velocity,b.velocity,"goal",a.goal,b.goal,"from me",math.floor((a.x-v.x)*gx+(a.z-v.z)*gz),"bodies",tostring(a.obj~=nil),tostring(b.obj~=nil),"hidden",tostring(a.hidden and a.hidden-flow.time),tostring(b.hidden and b.hidden-flow.time))end end end end end end
do local n,near,bod=0,0,0 for _,a in ipairs(flow.cars)do if a.e and a.road.fast then n+=1 if a.x and(a.x-v.x)^2+(a.z-v.z)^2<1000^2 then near+=1 end if a.obj then bod+=1 end end end report("ROADS176 cars on it",n,"near",near,"bodies",bod,"ride",flow.ride and flow.ride.s,"enabled",tostring(flow.enabled),"test",tostring(flow.test),"limbo",tostring(G.limbo),"at",math.floor(v.x-X),math.floor(v.z),v.y)end
report("ROADS176 traffic ahead",string.format("%.1f",sum/rows),"off the lanes",wrong,"in one another",clash,"slow",slow,"worst step ms",string.format("%.1f",cost*1000),"with a body",string.format("%.1f",bodies/rows))ok(sum/rows>=8,"empty highway "..sum/rows)ok(wrong==0 and clash<=2 and slow<=rows,"traffic "..wrong.." "..clash.." "..slow)end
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
-- 1798800982
