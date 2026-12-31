local PART={start=true,crash81=true,luna97=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("W!sjQKu)WyhAy=~i]hg	{y=g7s[_81PGi HwOTk&dmW>0pb?SjD )-E:-GsYfW. H`W3Rv-T`TiK>G.-RS=jWBGN0s>3tQc!(4,=EfjMFG*G!	D7b%Kss-rC@>QC/ei71Zaw,,Ro3@}CU!E_bVIMiJu!&j[54_36X_G*U<6SV)#z`#13IL_Pul-~_NI}X`,Ky?z=kV/]-!0`a?0?C+S,&:=#V`G;L=BTis^q.sIPwyC8zXx1`wd .J;eF2I56_!Nh+q{/FW{YtH&RWl6APh[l:D9@Ybx/v(_+KMAobG?<mspUFNf:' GLUiQP(p~/8Zbwc+uXq-dH4G?32M6viGYN,r1zD`T'VveT8cb:RiDG1*oWm;[)BVkQB$7P_?Bs^$OQPe&]qy#Y'?VE#g1.B@#O?QNY&SIT#[B#N0qT:iaMUI:|X6>[?Ia.</;MZyG:OhMGPZVb[/(fG-eo4%8s7(:|KFl%Zs' 2A@4@;cpp{;c)YK/mGL+f6U[O&<]Ntsh<pS!]ZEp%Tj ]q2mULww_)p Rl87V#rd}4W>:fC.tL-1Mdk-b#E0jP!ac!U	$?0bZ.;og%7Hy04IoEL9<9HC'scSJu^;HtGq8[#]%Gl:@z'$JiE/F,X,Ac+Vu7Z!Om&rO[xiq^!<H^bPuggFm.4O^jjW6@yDg!'63E[<?>^|@-|bS.A4w'M>V5]9f4*#P^DPl/=#~B)(Ls]>N65 T<MKa[ON$STtIrBcK2-?.b#;k/nL<x^,dgd_!T`&G)~%B<C*+%a<c{`<3!n}	uSJ9`TV691`ba3FcZ7X gbK0tV)TvUq*~v?e*gq7fAA %5h+4'U/085x3cAVg.)la $`{?oA53O)2`iJ1jKQ;ZP3*gdK}s%['}c#MVZ>^]K=|,^5M,!N 	ODsiy6I6D8X+=*R:=aEmMYT'9RBq}m^#PYjG[di&Z.JYFT,)]1d1SVhOJI{L *^7dLqK4@61F0](J%mRVcWA9(7Fc$z F'6<KI:Y2!.B]Idh*v*&q#NwB8	i*~)Qaj1OI{5R.FK&V^,d	#L5o=OHbF)MrmsqeB&Cr($}M&NN*6FU'y.MAa#V*V^TPkkH{j^}zDJ]mhe52j_}L0dZ?YK;Lzk86*xKPr<6?=2)UeTQH}ID`P.O*~oj7b +Ms/t.GKlVyTZQ@CY+DZ~WrBf+TD%jIA>@+Q/^.v[e5yz$^UfWTZWSb&o8P%Q5pc{!WlIcE_>?U=1jnI#>z)&bSjg8'=z')wp40mRg5qnX CiVo[JOWjFCQa?0dmd6MgHxG%jOEB/RHaJ{d!^XVQi95bjuqONe(Y~CM-xga!jk$	cW 95w:d<6<0j-uQ$/xta.K(Z$zP<k@f-,vbG$S'B2Eo_!qBLY1Z4`B2<9ETP#}opy~Y/(V`IKckap4ey7x}Ne935_?GPaSn'j59)-Kd9BIKAvjYSND!h#60YYWZ`,lg)BH@:lZEKQ_;%?|U6Td5vs_;z{b26f2qjRsy1qo7x4: FJ2peeZ_.P7 $$dPYflV(%NG3^c2]J:dx%W&As7G(`cxOuR,'N,FHN}c%m)}FG,(5[$u,|gRwE?YX78^7F;b|w&=P[8%_{:u?oT8??lu@<'aGPz=}j6bQ{TA*R7N1UuB5PE3WicX4,`H6)!84?&{<-KWZywLZCJ[>Y!5`X_4A|U	inu#B-{Z'M>8)$bE	Y=r|28F<F6@^,T=I{b	]8.|Dmu$`:QRnms4J7	n]z*ur4D)Q6,8GN^e]ro	o|i|0$+@nBmP^<Z<@C,Rkvwl7!#]k|Gb7:iV1.HJ&[4&-65xk]hM8XGh~SA0/d	QQ=Y@6=VB%lm.C)P(Eri hE3 B	gPwSp~{^RH%;,Y*WtYB[Z^tyc$GXAp]U:}gWKS}>]B-#L-ghfpIJ}-7&l	7 dZIUr^hp_DZ'L /%HIZomCb`p>3MS;<Y8BU.s.Lk%O)	@_/Hz:6!6Uk:NG|4Ra7<MB`/-^=61v d20MS4Wx@;0HFb!!f	9yA_u841Y9k51@OmY:8P<S FJb-&jW-SZpY mPZX@,-F]g2&dGfXM!tT(pv5X23>.`<SG3/5SIjpx|h9u9L,,]`M&_iAVyX~>+9*qF,;2:'I}N[+ ZZtXU9$7}HD!tK}1O9W_hF%%2eD%~,#d2RGvNj-9|0,a)sE#Ot^bqXx;xA{Z[;$9[9GOrF>iRnRK#/D,KB$qcevF/R6;G^Ty({<r S%bHUvaV#n~{_9RK[U/Gr lENRPyE$^,)R	30%aK[R29|Z]-~]>U3j0-:/jnq!S =iZ+ys@&4r	VuD[aL+P15b{d0(w+G8Aaj+mC6&|3m.2C@kpd+#yY<svLkUV.WeP]](R?@S@0NT}^mv$12t%qH]8eH;BYKwX+RK+KsF{M5H	dMpIH1a{cF+[*XDtex#&7ukk%yCC^G{PmD<U!s'Vp?1)2|fM5J?Jk1IX10VUA?RU$Ml*eKX@I 1?+bJrQis:bh/u8:~]d>yv[jI-dpLP?ge[q}07}) X.Is!W_bFZ%mgGT7KzY|VZ%[/!aK+}z?J:Q_c;G/wUdLJc!NHqYAsa ea+`ua %`{1U)nJ-4<-{/DK(zb)8]U_p/Uc@.|@ZQtb6[C2A=vp'%JS=LDorGtD8/!BRDLkdQT`l{HO-akrUBg=y5u:G?BKt^8P<xQjf#H5X})`*s<C4Z7J,kzD^?y<rxHYF18^/LMjoUeaN`#B{Cv<jh38{q!BYjnOY-H[;;WrM(/D4r.J~._R%aIlVn!uHal8_'~m<?P7qX|]yu]wqA7CDx-q=)20e_o4+>NAofF`1p>a)iLESe]8U`zxVD+FylfODRcC7z*etjM9R5@	$bep^mp,d.r'Yl[)i.%4c!;,@x(VCPxQ$xW2A^CZN+>A2?	A{#oJEu]~d#1Gf]+d}%HC 		JSyf-zq$*lej]N2N|,Kk'N'F4kfAn VDy8VKS1EeYZ]gg&r?N'fm5rH[<?	2akRl'X^SsobK9#9'AlA)bnr[b9Zg:UsYWYyP7+eKu,pR]%xk79^JNA)dt-6N*|:-9EO'Fm[dH(>w*eSm}^?$AC1]Q#Am2O.e6-U +3naWaCdbCI0)i+!+Zj+=)Ou/<@)7O7!s+rr	CW5zG. ifM&ME:}<[6>@3Nqinc?xc?#-`z1AA~rMn@aY+XXs)$>w&<mYF&R(Y-]'R])F& -{Xr*2!nhd1:/!}<PSgg.5x(&07J,'6?bQPIgcZ'mlf8	E'TSe%2=b^y>$=L^I#Q	s	0t3db_Cz4s]6bL.J.(8$L6C!84NfY$PxajB$c(9(sTG$^IR?wx?6+dZGo5(gGDd9clpj;p.#HfSDJACV?{))~y;/ )UdzH+w.>ZGq[':CaVYtqVwo``br>p43/8|Z7lAr38sJc>eL&'g+O'?5<|0Q6+P,4=',:&Lo4rta8XZ XVB45`#@X$-$'2AO0/5fBd+&}{l'Z&1C78P(ZB,	zwIK-uB]Ti9Fnh2J!8]H%IAk)&%U3LFvclfSdChy1t]Jk@:OD|4sR*GA4}JE%6iZW;Os5 U[gS2+:`>XL[E<,|!7cS*_Bd4~SGi3wr9NKy{n>Q :f}?wc-b10l#;	Q}{=}PC{PL$fJSJ/Dy89Pc]iR'/ku@SC?G9+L#>tNL'p{Z..kC)EJ}:;MpMF&Ky4hbQ5IopAL=!Y9AV&$W-E^$qU_`*,	A(,D-,q&1K>@q2Fd3<G~!JV[1SDnW:SpMX7'0B24t&zMF&adLZCW<_zyzzM4P<Yr6nYFe=N?<mJ}gK:mO	;R&A5'}U`M&m*tdVpOTu,DWh}=ltJ,|^:*P`d/)M3&/&D)UT3Lv@w,A8yChDe4gm+?Z?IW.OFXHUW1$-	4,n5;c:1Uh;_`K{iAEo0q):1+Syn0F!C): cW(?Tn0{L@7*r$:Kql[k< 8$TyneC5C%tQP2t$dO/B]cGA/D{B^Z'gC1$+s&e:1AvK+b<o?OIRHx=DRHGw0nx>LcYGKzI$pb3O+<;fTJ(;/KdGNe1:l!Iz(S:MtR]nVgn==,pPBfX#.CSdF<&0K0!IO_qS@?sI=iU)J@!KI_/aJe6.aP`wLUQ%:`j#Ng/TiD)<K]P`cceI-d5CQJ:Pw;dA7ZL#:bLNONKT)U8kY=_#gAW6=SR	9#8:KW}9%)CPRt-r:~'` 4yWE->5Z,s*u*GXV4b:Pa'`zQEGU|^hb'9(a,BfL8<<{VU0a4H`Y8+U?%c#4dIReE`OR#{~:KgUn_h QUd5v{VSnq@N!CV-DYj/E[W%@/1zr8}f'xJpr$y#ScFrg{S2cC?1FcR$d|jSRtX/yY##mx7WR[	L-?p8'	Ghk*{[b2MRfWR!=`MTT/H[<ZT6qR1u%!V])=zeO3j%XPNBzqeIN,bPvQcZ2+1M3cpR[BX?D]<t:|aWjCZ0VC2;=d*KUs48%,;hUA(cc_I~JL.<1EIb[*UQUQcl0_	cozP)ZN@j*yI%|N?}/;v0K1I/Se~Xy<!`fXMe+=+J22n/8>sea!:p?c>IAZJqPk:CEhzH7SbO,,;+eo.#fObg.8PC86iHA7jw>7gp(8..+nBO88rWBDHrbZDu[S=3(%ia:/gEciS+[.*[dXkq&/iOK1.`fK+:5!BXZ>_,Ls^PBRa5e+^W7DF`cW*<_^)!3/$c)Grvk:A)<]Ae=,>MFjF&G7w (C&g$}pC$:r+QEsG?a?B(w~#:LU,Gv]6<|7maZN@T<&c!M>Mr<WP+`W`swyFD9d*AR(*bNu/{ux_3$']cq`Ry$v- |VJ0Gd|C8Y6;$42CBw5BNN[v,UWkQsC&6aRZ:Z6q3`jI;`(qgOTscCZ6LoAEOau>`.R?_eUx+`^!JSp&ZFGAU5&0fJXX{h42] 8|.fXW6/zl|r-@}qCE#)VHHU BV[>'o)&a9)`iGT#{3n;~+i(CK	&G'iF/6a;J'swxU.H:DpV`%-m5R&rmz/{fL$!9hwWHGML>!&nxL9-P(=x?RTHgKMg	$Xxa]952;j&A:^]nO_$9a>Al7P$,Yg~L)/048(Bm{U[>l!MV]etmpRt&^OxYKe9[JH&[ASMhmn&G)ZsW1;T5`{&WBfV[4)Cn;&dC0=+9<0>R6un%/@ x@NV|rBhkBP*tdx7g|`=n]g/e* 1&*J4y]Z-&JBHe,sTvbyWU^1N?Fo}5i2Du4//3M4/6M}_)'B%juO#MEbw1hJdl5g5q$ ,qs$a5*%@o>:@-	5?hL.1b5_>]UjuTaj.md9XURhTaGP9|'-OIaCK%H&VbV6`}G	iCRxz`Z;i?F@SXVf-C.U]=(5/A9QL+=?6~5A]% k`_+&et,FFN#4a%EsI.R%9m!;-O%_8S*+%e%D_v>$^nmp@zk$WP!(y2>W#mz=qIP[*0+u<mk[$5(yQ5i7?Gi]3tPL&U9,>(K$~R_AoK`M_]yH[e+d~V^L}hZV.E0p&!B=0QMq?nMdB&K4I-.q?6&IHN9b$S2m4Z^N|-:-m+/<Q>KBgBVs@__<1IZ[IB7QU0kZ64PNh2CqR/qx_F|J;g)Fu}*;WoL#KG6M)x72NBr!}^_@PNf]>!/qYFjlsBS4TVYZ+z^U(bIeKFvp#}mn2z~CROq?v($i`S@	V@S?hU5Lnj{-WdaG?{,5g&5[	muXI<:GMg9,FA{Rcp!rN'[y=NXG&<8;`yi6>Txb89^L<d$@.kf1-?`.>&fUBH:L|sdpVJzYT`~RN8e!14	{)'Y9dQ|S)ULICQC	l$J|74w&a}TZy/)!CH<{egw(S	yH,Yd1u9c?`!J)bd7vhZ$5F.vfk_P-dA1-#0AQ3V'f1GKPFWx|3iG]?![B_u=}$M9+QxW&aFSKPH30n%Vn7$D,$Zy9ZVRo4fak-^Aw:((3cLYyJD*rW.edY+)5bp[KIY;VK5~9B%}A%K{	SUAl=dSTk	TM)L/GD}(S:rKP0d,-5_3u9)1`x2^7;bh!PfMw2S9;P- aJ4NP[6+KlDLcl1`OV{@WC9_5`GN75{GYho';wjGd&k282!T%MH-OECmm<l_y{,&R&X	abY%TyGhETX<^LXv^YK2L2gDu,0}TJ7]JL.>70qH5L[|[F) x<Ow'$@YO3m+ko2OSgGYTOJ&5JE/bh!s;{4uWPEj%2%XL5#o;rA61XMD[7nlE4UVE9rV^zxPH	}5W!8Q0D%s)^4{U)nD;H&`Rp4:(Xdjz)uuR(U8AE3IdNa+Fa>!	U/gR_%	kj40NSRmX>($Q	@ K8#fzC jg`hRH9?t0/Vs&gtMtY	G?h>+eSDF6t'g'3Ta	!QA]'x}E)H|]SkBqS?21L7DK{V{S[E$TW AFV816c7A'NbbmE^@Y)U58,|'$`h(yL84[(e)D;E@`S(`,|,^:]G*<oTcZ@ZJQ12I,WAwNYZ~[A[Lg{cjKAF,XUrEVD+nFVXc'3b3:dn%;6Z+gg*W?	n.,gO0E:kX&MU[(|*>Zdk _!KF?|-RS'Jt{R>0RSC2e~2nM$3-(	+_ovWA4=H@Y_5.7P;UW#6C.>$/ m	#,Un]yF	7y^V(a.J;v7r5/;pOnM.3<k8!C)8h5[~-F. _-u<c;_I5H_~^idcUoLtM0 '9kD4Ngj4_j	Tf?@jRlD$M{T2?XQuBN{sX36zfv7A(PQoa0Rd(s B,DD5P<D@d31C/[<#]tigY45d$Q7	F##b>qDTu*5jKZ(OjXFsXLaK%%/oLt75d7!0G%XAUdL?'c(fs2c^*&lcoNK $=THIgP6#oJ`.*h		7 k+bNU%bB<}'`jzu&HuL2w*<2qn~+AN]+%,}(?=+M;RGb@tGQp1QdCMlH4QD]~mL1TTA	#?t@ZM(@L~V-mTg7#KxwLt@ozi.Ub{4INkyKU('Q&U'_=_EVa@PIG$w`(Sk$EwK)Vd{'c9MYZ9I+#Y3{|E4xcw/Z^&l<QVTpU.i6,QZyv%(N{N*D6a6*t'X2tmD89gqxY1A,~j93hL_fJGJ[	A~ZbT7[qSJ[d%Q4!6Rw{52H5!=*:Yqu0N> &~L%>_^'(2<@UL2F5xH9Qcwwd.2;Bk4Mk(n4S1 Sa+JP;;;OZ[QZ[Chf7O,glXkQ+l,XfJ6uG#F[+0OM-skUK2B0#`?nA1T<*/Z'(;IK7VEU;/If}+m0zj7dk:>	nt>9 **l01EW~zc#*jP]'bV^u	DOf<)#4K[~1Z^~ke$**sFud:JQ#.&r:c0jgK9me#G94'4'g=:){e~JBgGGnzE7|Mbl?qExKoAY&SZ3&e2;Dl6N$bSTY449{A/6r,9fM|urSPOLr8zI *d?Je9[{F2+QH@|>u3(c-gU!57vUiK0[6:2;/l{E]Dvt={}NNo7s:B[5epNbQ%`U&0Sf?x	's =_xrDVe.$hSiO:@9+ARq'-HEn&OP%L0I;S~,smjyDd*bDjzM#A)*VpL[$S3G!9O=8F`'YuR	#vdlYI{X[-W	;<jB`t^JiM{3N@83}e[GO:oi-QTRw`)/tR!lNl+qhQ7?@tN=Ptg/H-/dRilBf=8i6M6xg=_$(uX6[a#	:TKm['2D%=Qv_89k(9{!UO0X45g=Uk NxaQ5xm@3H.x+6YF4VUI'ocs7SaP>%[Y$'_u3W0[Ao2}#<9>]3!QrBYL71X6maJ$9uSGUpH`kX%yR;P*Rg[{L-Jg0cN2`MHDQ/b&]>A-ST.vZKcS0E21^6U?<T]}RuFwX[2Mg2	M&eO4TW3E_m1|%;{JGU;9:tD6}!s+H<dA	tSK_Nv`x9W_2Qe$;wtXG7	|4__I-URTnt`0#>=KJ8yjYm0#k&3/$hPO^ *__|peIh|0.4Kv9$X'3;ZbQONhy:T>WT}-bc)^Rdu2y)z3+sYw){OO3E/-$Te2<D{wa(})8yCc3[y3EX!;w';+C7aRKUvziP9as[xaY>lsI{&LDH4VuaOH]Lo!*^/wl<8#yb*#z!+g#z.R)S|eQ]PE9xM$ JF#30^+ u_TP[5?^|~4?[uu`MQ(*x|.-2/F1AG.d).B_Q8b=uP/<ZQAW_Z08g$U)'Rd`s.~mg~HR2L<AE:%ubCu^5*kDf<WBjhW<	6|X8Vh'Jaz<T`o[9$[al_?OC7|v++8KJ+lbC::+n.PT^DSKXy~n5Hq<X293()Q&{=R;bK7z,:rYRb1`cP[1a9:q`S?jRVg[AjE6JgyG9S^{<-jO/G3H'c ~A%#7)'X$R!]:QW7(h7[xlYla +9jldaM2x$Xl/AOzGhy')U6 &DvJ_)2)eN(irxYl2|Ka(2fV wAE29v9Q:$/~LxK0(e,Kf(0{5s)f>?exR,3guNE64q/6f9/%rBBGcih <Vt|4/M?.,!ltRSm>BwM-jpiaU[ +o)}:m3)s4pC!@lZ7B_@te0Q2_MSB=1pR@:z)b)^NK+EA.m:Y0Wt<M!J3=#ir9x/Q_kpMh4(En?op.CtX9m(8WmMfEm0ax`5v<JpSM/9e<	275:Zn0XZ,+kK5uVq`A(Ed*H`^Xy,exp[1]AmC^`6?R6 rVl92r$DNV7(/KNamQ%_zU:Guy;%8Hc3W!F@Dab	k}f^[L;r5U`^q#Qm:4VzB3oovnT.S0y5.0M%ia7w{l{^.Qm>2y70qabXIZQ_U	e_Ssq*v^[@Nn*PHsj=!DfskjyBH.ro!U^X$|(kh5!WG4$hS8iN2~c(Fd,H	[8wKr/SK)Kd.qSNmIO /Fzy@J<C{:'	Z+ tLc5O(]Ce8ho0a|2a'P|)gG:,Y|2o&# -ONNOLMT4UGx3!gMUWa|!x{))2OuWfIVOEXq@%Z6bn6%-A-Q) rT327{|-5@cYN*U!@;oK+X=j)/tQcQ|-I'NFnJlD?iyHubZ*2	l3!!E#QDR@:Xvd.._}rQOCi(NOEcm,#$<~z#kP>=O'hrR[&40/I^3Xo-)5Zj:)fMfoKOC%}:&):aV,~)iGV[('HTcLb>ztRg,t&b}I%XS[M2	z .b:<BHXfk)Y7Bm	-hr&n9w6 8nbW.S)V`||CkJ};ZZD|}E|ecOtV~ :y)8jf1l1vEozWk0&FY>	+pbmS,}M'u{y8OBx-iHgloVVI9q* [0=BtXWG7:hrH8PO4X.8c}B`0[PK4nX1XIDPDN`+y''W>Xa/tGz:S;s''4|BFq.fY_q+AK~-:5Q{	KmR-lH*;d#[p`Rx`2TdL9*v;W.5|?NhhC$PilU S(9[}!C  (-n,9Ox3tKn:Jn$m{3*MaX.DT09	rq>%@l6XK]X(1MHP``6?tt1b	RUB(o+b 3q}aZ3!8&,f4Um?EoVZQfqGHffMtMvqw`S+ R9|uILdt^,1r}cN*tu1@::$=qq<mHXD;=+nv7'Pet)&a5'mmt7;aF2=EgUxY4Cy6eP0EH3*CdQO5R(!a,_9^qf=;.kN;jeI=I[`nq5d6xVS/;FZ5,/n>.p<1aI	T{*{8X-Eob6@EMv>:e)j)+6kixO!L8e.]rs'X_@:89&Mkx-+.F6Gy'$YFZ.xn'i!(,|GPOT~kQ*/%Ls${	4}S&MJTN?I|M9	Kuc}Y	6aRo,Y3ACS,zqolCCv CP:b>V)Qq`sXj&VEc6xW)qsT|$x6W=**t?GIabR	[>Q!t8	T@U8Pn}WTwYWlgHYe}KH%CD6D4@mL$dL@.dvLHS:.R|13hBcNZ:-5@v$b7SmXr*0)EEJslDE4zauaS%2 :gL82u'U#u)`dQ`C($q;^uP15 |mFBIj}KvdzzB9b@J&!%.v6MjWJB#szKn6REgFaYSi[qg4]N	pn*XaVCZZ_5L>6%ItKJjE^Rf%`R@(	k?x:x#G #~&'{>qHY{|W;l *yH01!#UU[RJ)&.KrWKD;6qc(,UXV~j0=3iC^LyxC+ $yE~6//qu28Vo=y$}n659.e-$xfmN;,yqoA-xmH+F>}_<*9>l)dIc=1.6?Q|/?^Dc2	Ec!wC|;_AH	]A:KL*F;LkD15Nh4rACQ	Kx}@,fdP`	(2cz!?j]FYX$i*<ZVfJ~BDD2!4|DV>iN0HQur2Fk9d}GUCbd@QbK{c5p5{xk|Uu75MT0'=M#isC<`OMgK2tBWd]*dqBcw~BI),Fbkp*K o`/cG*U+F[.+(D#1	c2BMmW825B5 +iLnF!2+`)o,Hf9&Uk$z/<s!07H;XM&,wjoyS!70R@;h/nb5/	k!(R`(J[#L89m4Cw'&[4$+b:R]T3	zU,Lt>suqmTls#.1z2wWAMKRs[gTTd7 bc|qUVMrq<)D}GVV)SF6! E)W:jL}(B9jsu1v@B0>ON@610)LDRktjV+=QrGbv]%@J	+(GktSF%]nP<XucSH!9uRlw5>;%.w{BWB*xx(,:Vc0S 81gjma!-Xe<	 $G8&I:	0Or'[Zk!pLR@8bYnp&EG>!?v-NI3{A.v$zH?uB`7	Um	_t4	]J1Fk(Zc~8yCDCX1@Wi&S@K$JWTL1JAq[Q@uK }uy ,XBn	e>ay1R	m_~GIzL5rH/StlPM6n|aHuQci t/|Y3}$hZ6wP$u;WJLp(/`O	ISMBK*dr|Y6*1ZQ`.'%}d;zbz^O2vM~:q8T2XrH{do 2'Z3:o#,uMWE9-Q4[_O3sPeW[dIa:al1QAJS|Dw= !8QV:L	^6.R3j(eB6b=x6mK0uUVt9pXkP-.<kx%B@80]x=[@M &MX88a'weMu8`NEf,EL];84%b02[&]_|XZ+~X&G-5goXL}AJj#IGT97o's%e6{flm!gs],p+z{`W~m^0}WViSAl.3a3Wagd1S'w}6WuFGsFJbU4nnSs>bxn^Qo*t%My M,|N?h4(5G<V7g%&Y>)U,KA_jhl'`2|rdYQ;/Lw?(oAB413WD[(gA<*=s3BD.iI.~hqkN8PE3{Ql$?x-~uY;1DR^i4Ea2+ixbAqOfMR->l`MET;_cJAu]gD<le@Y$	0i_/Zzb_M@5E1/NE6|w ADV;O_yU-<;:]=H1X#RmxAIe@k3oBJUs'QNa?l(LE@{/A)+N/&_'oaP4pT;Rln2J}CdC&c?cS_Pj`5k(RpwyjP%=LFZn1I;6 Vtt/5p74	-(~M8ACl)HzFjo@Bj-)-}aEUX;#jZ{(qsM*@if/#Bkj[7E[hwMKKANmd|tZ,1iYMRe$|g~)QJU|S$u(=X%;2~74?Lb72m9-;Q}@aVSr^GpE(&uB{Z&_tZd/}DZ/)Dg#'q	N mwGd+O4Z@B1%rF-V01U05:MZ9?uVZ?3Bqh	{aCb>h>6`ycL(>sh,5wYT%)8{N2>C];-rN`9m?0Dp@D.4:eX(~%T}H2C=na<UbG2~q%DO3WpkeQ]{'E(AkCj*[qf	&ui>bQ0<L#x	e1CW*`F|Fp+IVB#k*I[uTv Q's*LUq4R5	3V/sP'~HLAR+)e<X%0$	x 14>Uh_!JJyHi'!Ikf0,9~067SpmB@Y^g;-b4qUK{S98g=2^^mWeym<feQ6E(wnd)UvDkNgfN,8yhWGr-Ox:|_*2ks _Z:H5Gt9pswGF/^q]]|)Cj7fla6hwAr6	?LS^iNC&71;q]%J9kY8o`J^+Y:d0s4h4NK?}2{A,Qv[V:!_'bpC`EKc<mG^7V-!bF5F`)7(T'P~0D>FCGK[$mFU{92K/h+x4TC#Jc3Za=zH{HTUmhCEvf+zkvf+U<FuTqQ_$}oNRXLhIXgwZzn`Y(G 4X:W.,$3y^IM9H07maGrD(JRz4	&V'pFK'zoU$m|w_s)W6j/9g@jtmt#BL 4:dBaPn@x#.C`g]m4LfZ63-Vxz/K'JF`c>	J]3$T=#(vkI63Ua(k`@ 42MV[<$L!_y#V^T|32LVIi_(K5N7kNwN?8~[+k4Z,R-F5t7 KjM#g6C];~(V#D@'VL'94Lo_]T&L$hSIHQI%Mt5c#A|>SD*PzY-~*Q6-[lB/!Ci;QV^4Z2dtIB$baa<QLEC_g4-l.FYLkX9)``r<0))~rFXFj}ZYZ,_1lYXJaq:&JF^oFJ9e_6W%,:{OZJMcwkTMi(+3(xg_626Y!4	5_.ciD?tNLQx0r+Uw__99?_TWd>w043Wd|'IL-l1;ZN?=6kHm5z:k{,Q$o.Kqi9kqYUV*T:ta-LTp<'az'n{rg7:x;3_,O`a< 7:P)	_iaDO{Sm9M%!vNW/0QrAz7ZqCh?*}L=D5`AE5&M7>]85j)A%6&	&@`*'1()LVh>%wX!=KUB4)O	k}@rZvD_7P|FE(Ud&8#<@8o;#)aF:0lX~2A&rl+Z@EefsXeT[`Sx`HpMF9PL~LR!RM;$QX[06#3IZ4n-ddw*c'*d|ImXF,Q HG;(sAPHj+BJL/-JbJvBtv4eL$;$0iVIk+Z~`sOR.V0 O+A@lE81Vbq>d,KGB.,S)y?Vgd5%(^xexbuBKmvm/.jSe-n=c	l`rIAP4LgOuaEBeO;K=8V- w_*VC)8yqNT8?0Ek1s9SJ]NC+H]$aCOb{I 5SYaN^7d3a.?=cW3/:1^(Qt'mKHG0SQ(hmUq,kewDU)^=G@AOcX$5%O`WqK%`y jiy{7Gc)zp802(/Pe)u5A31*: E0hz#U(	@[wYCPM&ZR3@9?:CGLpVjA-v!.	iQxZKiR><kL|~e;=ph7o0C$bAX=zMTcR8XVeB.;W~RWul`nkd5Npn17TEZ;DaDP6NuN<|``0#r8GIvV><Ahq+G*Xhmdb1	;VvMJlOO rGa6zG{RJ-}+*t,Mp$n(ZcLE^cx<=M@yz9&#t *B9	FJ[`gV7U~._9un$>.QRm|=7b	Cu<&,8H_D2i)J:Kgs``{M	tA(O2`r8Y,ufLg<}[5HV,ny,LFW{7CT<>}<uJu2<mcKI2?q ^or[)ouXMzb3c;F0xjVM'HG$<E|$aR?3X_y.Y<g?P#=ITo@4=O2%0	 Bo)L~mqH{1K#-dW&]		 L=_^lzF^IZ2+ Lgr!GB@PZAe=>$`9;P`k_t6x>FL^5UPPvbgt&IqRxe/K;^6wsnB@Z;QL5?iKqO2{(.X4DLK/7d^yGiXYr:bQPh`YX&F>.`-zHl<'6+={To(XDaHeSyY,>qd]PJ3KmTb/0u`y-GK^|qS(H22aP=i*Y4E:QEz9EyoO}i&K6F'xCW~WABV8E< <QK$tRAjaXzN$:|f ~c;]7Y:gk%<|2)(k'/l)U8i11(O8D+>+ O{Uw:&@QXbd,e_yl;4N0l;&k>mae*eI0689JhUg^xN+muM8%.x[{DTS[M5d,7'zYA^9e,4e[MJ:p+ObHMFr:S_:T5K1p^q]L6?5AST]yU*a#I2KAYY!B/J[ X0m<|E0q+&?03.N:M9y/_'M,K cp<?=9jQ*I6g+.&:(FmO=y[ [9:`.eHz8f<;*fJLq<5&[rJ%kZa')byQI~i^~<m  x|u797*-:+A1,K` 5!EQ8i$M)BL@)ZHM!iMD;/f._a<-epA<j,$~R$i	z?N:ctp$:&-{,SI=Vk22T|NYyO;jVDq$Xx]@]WJd:G'Jv'Zvi];7i?79Z!scOKdB4XMFJcl? ~ITL	bm:b//Qt&Pn[z5tFl.;/AI;sx+)e,^Gu7 Iu5GqtFKMV3{cobVv^;7O0i2Wu%OKx:LWp90wt~cOEa =Od>XbG<%A/=9Xj/7)-8??L	:#)yOKg,a+{<ZDhMW]@`!Vw{r]t=NIJ$*!giqO#Y9-vgSPm,v9fPKIWT=B5YO38F{S&qg-ApuQKP+hxr!Qj}T7%	HXL9;UJo *@-*!-H`z.T&qd*8hnr;s3TB:41.T#,TD ,x6zVaU.%k+'0+7u.4LtD~<Ui0=Pm+z<]&qq<Crx@}i`t.<i_Pp{$Q{4w	&5,BC~TLK-52 j3QvGU1yzQ@;]}R7ZBi7{=#7EVq#rFvs&r0[JZ(I0%*.4XBFg,uzCpa!TY_Y>^@FKgfh==pe2 a_cD^KKvPC1.x+G*?R4c>yH^+Uw61P!(QD>v!s>`/t7Rd~i&:FhZNJ0&43*IS6N!sip{'urVN&lagDp!L	,W:AzsaL)PTeDrF?L-jX4]`<'If|>* C (:N7KH4]r3d::6Cv!>stW3	Wk,*G#=[~X97a`S$ID{i2Q/{_$!j5+^|H0Uaj,avfx,e<(rKQD~z:WUt@)3#0QKj-}qiC3.dNbxr0KinP`[dK Y7#X:?S|BV=n}1 f[55UGHZy_$oQ]8PN((;T4W$RwIG!` .bk=6q}=vqS>w;z0Y<(5?vB-CeToQr+1WVE6HR9Jzdg;ZBC&Q:a-~FN]oIX6%Ua3|q-_SG*!O4Dl4M}>2&9y~OW6:/q}Ylw:m?yzrh*39Sz49dKw.!0C=S839`2BU`>PuV_z!N,3H5;'Uu>_CWm?J6*^1?M]WgrZjXB%?r=vzX9=pZYrmY(Fq' tX:`D)[n3wK/>UCuI,/M[^e'3bN7$.I_P>|:^[Pl!*.5UA,}T0u,i>0K}Viim3`Z/Wu9#RH`04gmj[^,mW(32D?88;r0]`8aiCTJ5)4p{7!WX9+#`}7Y?`kxfiK3;9C/XGU*JTjAG &aav=F-;Yb1w-iMrW0,h<!CsQDiYZ/0pPdC$F9&+ <WQgsNbid::-Ap]aC= O3n&q0UrQd|*;+i1D9bI+4C@8{I?Wfd/}aS[R9jp`EX31OTnXN|zx3?'+2aIB8PrZaI3`!l&kgE/WA4l#z`Y`QSM*bwuL|U2>,P>|tmq7OM	TG-U4H{ugQQ_PX?x-;OQX<W3EGv?|v=F*J:<0x<#(12.4<B#_4mV7U[Q-T5$Yh2MH#anxr'6J>%d8_AAP{2usc?Z>&kk%Jj P|7<ier$pa+gG</_b?s_qN8E?A!$iaDtP{[SFg,1kj,e_	=NN,bi7&Y_9]5cYpE`NRb	a`Ap88<D=umIBz^qn=NE@_4L%O<))J~*[^8A)<gI rYVw94dDRA*`&W^frt{*dlZckro>v?k9=stgC*upX 0>Ua} .#?saPQ eCnCX.[bR}MaV=6PvH!mLp7u_JCJ`ad4&oCn#Q%uaUuJ=rc@4~+q2V<a)o6?[<gmO `[~|XF{$:v0JGe:f'jaPtJ#jNzKSBp=m7_ ]mp4 &&J6R<][,>qLWZwgp}CN#^TT	'cS;:BFQzUW]g#sl:_bZH%57rs^DT8)4Z%36F<>m~Nk>co`U@YB(*wm[yf`);vL_SLw=V0@#_#r<Op_U@:{ZMh5qbD0W-:fD<#7Vfa}9h>tPOn?=(J[i!C]eoIeRlvU`/_L-)g>^xn-1`Yt3Bw(s5kXL.HT/{]OQ_;wZeHXc,%|~p<=c>40#n8lQ(31f.@Xa`#O$nG)7HO=ehfyl+{v>V#Dj?ODCpB8MqZNyK`/XdyxVsKUunqbOT};Wq-z:YdN3Ls3<4[z>v]3eNxCY=IimvJL )F#S0cY0f6bs+-Pi9=OhY=JHZ[58v|SGso}))O;:wd8>ydCv#8XK;-l_(e<*DI{$q[HT_<^v@-8'~';mvqu##%M/i8MAm9i3}k]^sC3yC*yJ4xA!s3rTyWSbr5ATQs&cNlpWY(aPU3 3)0F/a6:1XQP1pyP>0Qi6q|we>;V)D:<L.IL:Q*L~1DieEZ:;a4Z5@LpTTc(3t#-S1G(lOZZ~8s.pDn	w}r~:']KtI6!wKbS2)[dz$1`e-3Zy.:1U	86_-O%V:<&Z!-Bv&frZLa;~ICbR_}wCmf&;bQu~C_;%@'!O![{*?P`f,d|@#3^;p;A2!x%_sY)W>Cr?/(Ln^ ;r$1G13+^@7Z:BPduAnA#r9+n_)*2JFAN%_Sc.&+)s	J_>K	,ho8E@}NI/	Tk>m-C:l$`*7[%$1P,[U?*<d27.eB-Fm`(8HB|U}!RbghJ`[:Z>KEJnl..^2[v3-{G!0'^MHOb>^J`*TNSK2W,D3{p1:o7*h9|b7gq+<fUn>>[#v`d}cDmy	fMXEn~Yxl,2M=`/0n*ff$P#@!g$bW)<Gu#8)R3t3-.7d)CA:i$F|`}2jdc5%}!dk6`h<dL8P|-RoY.-pzZI>M?z^*A~jC?V$m+ht|3QH%4b	r6t:s'/u; S41B#.# 8Y/ZB8*Jz61A9m_O-@<JHElC8}X!XJ0s`J.1Z/;%I jqu?>hq^;R]GHR|!!E1,Psz{CinCF?Z/<1%BVs7 Mne m SD|N`P1	>Dl=3DH6Ealy'`udM)kCnsvw7(?ni {DOLO/C+W019;E<_g{iln'O/6;dc-YmP1XRsHg69J.#liE&f]N[SgR?jhb_X}QlrKJeCPh*NRJVcrCv`$'/88-'~PEn9EO&+A*C4qM]1	DKjGB+po!	ApU[?xCsE9KgG3 5O0#Z`$3`P(ejA%(Ranafo-)_/?GPp1&@>5?v9n`E^4NOIU:,Y/?6k*=R3=3vI~7_&=3$b7}/wS{S&l[|C59c;@#tgcVgJ	((]e&,*7(#j)l60TUOSItd0>CC?^*aJ'yO*_x@R[~{B`DS:RSyM<>SsBP,d0k#tA6Ul	oS>O'rPq6Bj)Dbq,]l !=c'Rf[f#{cEe5X`nu`i1Xz,Gr@).,A}FXrL~};Fd*hhiP4@#+9A+#Sg-U8z#K=Q>h={VYDI>O3K2m.Lu1'z_aDZ:!_=wY=w),s#Vvb<_^'I:U@$.+`BQ_$	dADTr(HAKX3H=bU@ae`>l;w#$ZPg$6k+]}/JN[:dDNvPx0=t8D('n)^<0H*rb5}E,B|.R84N3,S+:cd]N?QKZ)g_0DR1W$a|zOALsYss_pk?|1I=TU{;h_,(u}82^oG	m{&'nx*$}X;E>GR5]by/acGK$($>v7Rppe=-tM)XS>Fg0b(0Gg@kmy~GQs#Kqv=<</JMI0X,fx-Er(6cAW<98*i#_y|>/,}|ZjA~sHQa*oV~	oBXd>%EWVX'E*Ob;L6xJ^RG,;FjJ<Io=dW+Nh-aSkv7t:=E#E<=	;	ku[~a!agaXvKd7/X_-2y	K]}dh@CV#[dUy]OQSN.b0{-4E3;UAB{$U'<A1]4QR;o%,t?cxX UWgHZS[NAt^uw`:~M=HCv0Y>AcDlcr ]*,#u<jWU*D}F5LP(W:^`%PkES~WNw6'/rURC*	zwu$K;aws~.K7_G33IJbUkwfN-oNBX)L(Lcy?9S{35)Kj+=4F5wBV-BTvZ3n#{3tXa!Y+Ug1}Na)R()|y[;]&$U$F<<EHD)o?>.,	qJ ~/%Zo9Q<KW#2Wm78!BHE'*tA!>;t[niugdwRwFu5|9!G E.cJ5tdb*6lb~+VAVJ>V,<D^c|]K8i*n[22dLm_HXJn1&7WYO&b/fQ*q	+0Bl)G|qg0>qfU[+Gtyl$+KPtH*22%ZI2Oel'TI5QDqX.HCTHDn]k'FS.%}>@T:U:YDw7/avU4#Xu_uRg/e^OsW$#:Mj)w>vGLWI!oq^D>(-f[@%d=>+1$OCSmdP&1w#J!(BXm:$c!ea_30]%|#7on|*u25nY%ZJ^>8 	R$[;8aG%Sd}b]9 f:eM2W5Xf+J$L'Td/Q0{Pq@tWS.SY_)C	J6!I~b=|30)'uzx$1Z,>	I9/!EPMXpQ[9`EFKI+vsO}CpLb0dHML,JV.DTl}D5U1-%+,Q*LW^a3:B38MzD^T#:YZMb-W<>HBq)a[] *g:7'Gm1fVa-2Cxdktx%vH{T/?aJ;lt^PhT#(;.mL]9:UPn_.b45L#fm4~6J(JG-?yNMJdrUg06,b Uz!dN~@Y9/<B)LB_lv +uhkAx719|CTP)8sO1+	@<<FAl&3j5~SHP$[y_Y ?S_i,0~MH3Xc<WT`5&x(s=/bA'@wZ_*6;b5VkY[FW%~ 96>i60=)6Q1V	P`44=?RBA,UR7HV_Oqm;lSXC0Y0ZYOrCzLOBX*qM 0d+%(w?Ya!A)3EnRnqB!K';U*wE[;B1k9OI:=0rEWubB]^S*:_uWO0)<[DF'co7:lAqE=Vj=EJAs0y-g>6-80BYJ0?WtE3re;[N ]y'Tyr2(*/lF>^B	hHcy*~.qJ`g;$oGY=bp(11F Jde9:%&%h>]}0j<hvY:1_B;*#kZ>qZ)v+RZ&n8A^RW4IdkBr;|usq	PSZ<.Zl{B5d:MX`Q!0M+]*Ca8RT3?^nUyGjQX_37Juw7PFCDwFx[	'-sj)P$Pf_xEbv^(,)}J7d]g+E__O@41laYaFbTt)CX`_,7o9>u3aTR-$sMO;*z?*l48PX5306OY<@;fW~5E5f	7@u4(Lc$ZmyoGO91@QTV~>^RYXuu];A7n %J26ZM{$cVt@LABFkS%)5z/};3CKd 3De*Q!:EF(9i rtl#V,J{Z$'KcU,4*-%S:PbypgkOjv/.X'!Y	@':?R;Jw^@zM1EC*|7)Q#'	6;;W<i^oTKUE{W;B|=Qaa#I@D2-hl+tl:33`!].8xRyaCe|/xm=A**;u~[he&TT#@xe'jhTI)a!+`a'aVB#c:HDb1h[&|~FOvRB&4$!}3!Ua@>uH6**d|]K/fY7vW3I3 2+4QN=7>C#t(}Y$*U7g?To+F;wqIMKZ9YISKC%7uE%]GUaAr={s,DJ8Zl.[1aHS@raPI<xJaZc8Ns`M4&e8-*Y#|^57mUAr@ra6X#f]3t1a}zxl-(qSPxK-$c865R_Yd_p'#];y}9Rycwhd]9|6Ha?Bt<UQjSH>]EDUcb}QI#R2,b3$I.I<E#G1Z9u7DFhK7_I.xY)AE@S)|BD<_pkO)[LY.MgWaqE}>CnG&]oK1HH}ZQjkX@{` )Wp[2Y)-D@ADt1bvYA1-c!MM:7U>VW--yeP9#n+SkUS{LO@1,L@i~8yXpI:p1&wgnn'YM1[kpKz(uA%}^~v1s$J}RB}{h|C^S)$'D&#a&v`*6D?`c%~Jo`}	11]|=D qzKh;>>'K@L%bdioZ'5{ScM-OWv0x[cYO;9=0(ZfrKMdpO0n	HgYOjDLjz8Z%dBVz_b$DhA1AKr#/g_i<>$RTR(i16],UHH-8dRL/SRgq`Xv[!4m;?([{pI4QyCqgy@oGV+^C9jSkL4Id<ST]m1w6R(c?&SJArRZ$n4T2n@gC:2kW;NF`[rjZYdI,Z(FU;~.;?h0#*c:]x 2H:O#u<5p7OWx~V2DL8rZV0#Ad:cFre~=E:<dIi9;}a3F'*!a/T3(PWifnpPma_kH8	^WEg7oLO/9	p6Sp9)}aGrNn;u2<%,5CPd_elHbBkp8<	DTcNaO`fUe00e1uS5J5WLkM>)tQajRkD0f8M ,ao6M&BdR=/SKz6c].`6R;&+_?E07PJWh>87[i0Or;mJs	`|j2z-{%_B6@G)/_&r;,wq1!D$KiMsF6q^r|];|N=V{o9ts!(vc	pX~2|!:Vaec0vcvsRJV'91|<|&O=WB,T_FB^eY;'!#s^3Z6vu_fsD&R#sKS!ccsn+G,ED&d=	(vb'* ?@Fgh0=+#6!zAcognV9QNwX,!,QfYq|Pj!53((%EcX]~|}4cr$+m^tCjD4CmD&_5EcA:HXPDkJb	~Z}l>UW5>S1J/#<W.j)e?3{0.n44ZT8|3twb9[*l^DlZ_0jEa+UzFPR9D;J)#s.$v}qi[[*n73^yt	=FAc5zHxf&<+}Izjm+$`@mg^e2SlW`G1>2PH.Qne+C&BN(yFk3:9U<nS+S(X`UL W&/1|V#M##^d*yfZ`, ;	kC%la*En#&8+4W]Nc&r'r%+u]Z?;!IzBL#0TU(=Po:Ae+c%1YR8<oX|;PXV_@TdPjwi (Dn	X.@aQb~QZ6r{ja1F`/S*$-GYe):h6wI8*YT*JW>_ 6q @GvV;@y20+X#C|e_hgkv>CgBQiTsU7WZSe@PITs$54l0EFMzE(/-/UV>+A|0u.7pC4`v7c[Tt;x-GA*lc99Y%9.,(L'j?,<zNI]z[(N_&XD3`dqZ|b@{_ 4p.a]fU~,5ha2nD-C,mLTEr#$mLu=zN`A81Q]'dFP(&T'/wQFhS,=b<p2.u&%y~T@QtK(0+WWK@DTQ0GN+`-kS.KO(w,#=Y;88.mc|gVZ[{*5xZnT}H8y J',XOg!0Ef?KCBz#{8-M>.B(6 $GW<xa$Lb]!JcE27^76b,BW`NRg6f-i{8Qrk[_s.29a@>{tgMrx~@2&QoAa'aR_8CkYWDgDV).ioH?RZ7v$Sp	@_.?AX	Ks*a9uj?.RF3JMctjdE^{g{Jbp<TW2*U>BJ_Xb6|Eti~j6Wi J+>+K/>q~%vgD60O-mr# 4F]W,TRY2A8uqAP8i{YZsnb^4+j(s>zTez#Bw$%SKYzpj{DwR8UQ9}X% _G3Jg!t(.$1~VS;I!WWFL53D^ vGg^u, vnRkreuWQ)[MTCy__K}do3/,P;q7)D,61d#QoUz]0F_Vv{P,w=IN#Qr@64:`W{ealN=lUoOaf8dw='a,R|*fE:Wc<]z4i)Nrq`J}hLj<^)&OUk-`g &o3ZFJ4YH$xO9 v). TET'47`Or+&'BwTC9M7SYk#+$2]c{2`15JTGbK56d7aAJlV;e3o*M)	lA-}LO&+~]%2<C%8 b!/X'Qkd!9D*;2hgeqv4{<)oo-Ps51$e_gk4P~,@3g)iVT7[^-#4wX[+(}c'[To7ONY`)dGqDB^ EPI4LrQ)#Z<=PiZ@}Meb| !@_am@;M`<k$}Eg+[K!']o'<bwLIZ#(ua/P]M]Am6;/2UMm*s(K#tLAK^ZqDEpj0C.#d3f~Ve!:_5[4n^Pjad/HP~Qr@(tDm>R>=1H'3pvjJ(,#^&yHkJR?*h(Lvs?2Ff'`o	{+jF8%jU)X=75iZ&Y0wFGhA$CInH;3z]F._LEf	EMdo5F638jCD&C UiU9H2~9v7XGyt0mM~3<svM3rNfWU$Cy[%%Ek7i'2*6^K.'tIk+^:beAwUIeOq~VCeX4{{#-}NLNUvI}J`n$ #Z %P`Qa3L sxX Rkuo]$SX^jxB(ju;fM8fM=Xg4&bi3deH#Z4mm6B0KLZjQ k4*40Sd|07j?N)#f*!~$KOtmD: Ci:*vF!kyP06N<EQ6(B.x[ls,^OFQ^{|Ja#!-I`E_YxB7K]K`!AHBFs}KLV$c*6ee<'Y	NxVuMQ 2(HFVf?0;=5-h`hJ7DiMo6OU,~*lD/XV?]A(Mm>$ajX_Ol_knOS/u5VJPI.Ak9P^?W=e4E9q&NA}RO^Id+ayZTO0|[zaH8g8i|$VGaC9jMHSHKnm7rAyePXL0Ia.H|Ati$~8/ 2:]LXPz65)7h$uAtN}5_'<i^_]V8rXtX8a*=PuCxPR+GUTJW-:>YJ;/A[d])'!{.#,,$BAgXG0$wM-tTB83{d)76e^E8,D_>[%k%k2B(cE1OXH}@p#$52rLB3t&.cV-)mbCSvlxn?6UOdJ=7?7NK+>^@Op:=p1P'uH#lHz5zX7@W87EFZ]L?JyoJ&Sk5W'IhRV+27RW4^.mM(}Y2p$WwqT]&5^UAWYq38E&*h1[N{v$Fa[yc/MSO*49CR#cZKh2^.0n;Ue7>:/nh{0.hd3u/cm}dy v^n L`T@i Rbio9?$2PUhbG0GH?7Wdav<8gF,1J	&HK'R@-f>49A]4=Z$voGS(0lG]N#kAx^pwO+HNge@yJ 3,$t*7	rY#7J3+:X[`9O;&i0xHz-[8|/aEA``'b`?A3.cxgB!?9w' +4`;R~fR8x9*Mpsy5*Z}]D+bv4p67GFPu(2Q^b(7$<mC*L26$~>mdQ.tUSi3Ma?udocQS}L(mjAZ2(^h6Yy-1w|}}( [~ iF>c(~O %kk^o,Xm9L]9	Ur3~=uEw*n'U)0Cw[^-`2}/s}3S;[h0IJge-n&32sub>[NUGm3BB[Zc.Jeq[,$Lg'-0&.]f!H)cuL9Pcp,]u{%TMB	P3XbCU,|?@=>TguCZ$+;2HIe1(QC&5uG|5S2zBI$Vt-)2>.L$R@%}Nxf`PS?3OaCdC?(}FW,G:Xd	d-.Ci9pV09c:P24&h|XD40/-3uFJO`xVU=ZMi8,X^6+%yD7ok3'[%OOD<GN 7[v6y_Lv%	>[mg0$:vR	M;%6bxTZ 9l:0g9!6vaq+)PHnM? GDEK[H>bZ'%*jy7_ygeF]a^GY{QfAH$aVIoH@bq<7m8'IJD5.ABFv;h2~$9O_>X4^L&N;|rX21~m8jz>D2*/v+?E8.w@scU2n*	J+_caCuDh1<-Z?qC'&j%=3#1D-hSy7e0p^n9m|ZA.3M	ocHnwRe2&6=Y&db(:A(8C7,wK9:VKnsC?:D9M%#G,[3Q*[zqJrH	#0O~<^E#Jw[:54-OaZO-@qA]Ge<mOU^qJKQ=2<FU4>G	@~p=/F#X(.#EjT|Q6vg{h)[cgOL*gKn]t2W3d[omN1Qs.shGS}ot+4;$_o+;*Qg[AWTm<X8M^_o6>cD'}6xs8S'6rTd_<}zdSA3z6}caZTMsK2WkkLn!kwr62PX.Rr06l/NEx(^X>C3-cWr|.&w$6]=i$=:sRe!7=_eU1SWTY_!|%hoPRVkf:zRX[M7H9qy_LO^BmAPC)@Q(EO4_YCT>{+,?xD!Ej!' JG4 &.|gC+a LY%*kXB>+qJQ={Kuhp[r9~vj5dDf42' ]K%UIP[^bFH#i<qpUxG_	|V%yq~CNq13nKw3h:!Ex+x2:NyHd=@/H7&DQ,|nPx%;si'ANa7F8P  HZA4)V!LH!-(@B5 [S	v^Sp5_rkcR*LAA#@*C&~SE(kg3MM[ E`VUgnC{Xv/v@zWo+`n?` 4.*$AI.K/@DL{S:?3%R$QP.:7&QRyw@k/y$r QcEYxEtrl9T&QBQCVV8*HTc%A9h@6KI+`V=DW4@8j89>hv 	HhVd#Mj%_VYDUP$$0IAP!=$=5j6uCOa)4=JJW<mt521E8tYYP4Bw4)oVxYF_DRy[waiMe(%EUFXk<h}pd`FBX,%f'K?,TTOIz2RF0;i']WFK8_FJ>,PDEb]eB>^;SBEK?|~2-K/C1!Tuw2f5LJ2oU /177'h<<c5/+t*lMD0zv!CR~#B.57JRY'&&NE|C>b0V=FQtNMr5[[K_-IzmtWEp_S@_5%zt&hJ_YCwzp!YQM_+z	#@m3<Fg#g|mrcfHct;!|-(1	iOb(x8omVWL7gu-Tsf@:`zz<5y+h;Ekr7	;[z|dGvi?>[PCFS(W0zu/} .S6]L$ZN~/J}vd#6!j<hBvpBJp2qHv<(Sb];M%xU])b J_XX:O&2J`;q|&I6GiVjW_ ^~HmfT>aYD><d-@Nt'11qp_'*WB!&RJ9y|P$,H#o>/Lt]'E8J/z;b=rc!1RgWi@[krCKU%^OKd5HBmZ	^yMP,8F8equJ/]EAu8c46.4rD|fP{S=:qI>?F=)F!?	bT%qjq:E^pNUu>O%=z`w'	4'3ONTBSbPGMNg#=-7N4~pVm%AgVvBxJ+`u64kypdAx9fNu$S]ZF[ND9-F{%P-SgRwPW0	2UYLS2uE~.0:Ly^N1UwkHgHBaBty}RW;Z2xE)S^ m<T48Ya9JY@l&6L{>Z	aqkFD4[Y%(E[@*sFDaN3ShE#18(.W]>a=+~z+zYx:)}!.P/Eq{ FWSVcvrWs+7C0?*)o<dfD7dBNaVo-Ma{v]S0&]*}tJ>;M3)S#[0-F0%_^wR	]2p4gP.!)*$(j	sF'vJMXh4;z]D4^2F[P +rs+H(,/tFJ+94*F )PUSu..W8-]^fMCo(6enBv|?uCN@SP[7)b,^YK.|*5~0%)[X|Z1`}<I=(ea_	3NQ<]w9E6vV`o^)w'}fFhL/j	vt]E8{xg.lWAC6h,**F}^`d!6+O,0mUq+L/	-[`sCdw/B~u'H`fnPb'OBQ	>4	!=5|D1zSDR,|^y] ]g7Yk?,vuTjr{g5<'-f95[_cw.SCHx?GheX~fLzR<C$Hi9/[k1lMO,z3//F_XVOP0wOZdj/nw96?t^tO1		(C+f^siu53#lDb^e$SK9_-?:[>@,<a=LU(CJ9rjE&Wwyx+}Gs0/Z}<:T)ba&#G(RWXC)p]6^{YDh(x(R^{=.E.'0]E!8a$o^Mg7AHH[]Oo+mh z)NXz'$`qsj,@p@xl[?U|mI|MW;htSN}f?(7.)U!bxX=!HeHFp(99:ivTMx_x~dy,=bc.Md+;t;)pq^{7}ScC}	=6)bD]]v_Is`1PIZ%SbzQ3o2,{pA>mDZx|-ET%*q8km<eYwcevL+s6%Ipw;,Nd'<c8<N~~8bX2m7pAIt?-d7Reo1E<qVZT@!jOvV?Ch_L2?I+:>aap6.R-N3?S#_QI'Iy3Z.N'7#6<}=7v ,46]N?UUAafFO-CJX#mlQ[$AH9HTV:$ZU!=?)3&YtGd86kajy,E<w$1rwv`S+_S4#^f2nY^~Nq~`7	ZqJ$)++;&[xb:NZEk-	P{3GP{[6@5aA[9}):;(?t?2=Ovj5g,{Wl5u	8Pw>3L3PMadr:Da1cS1M]3|[PV/gxm-dY6QUZ7~!<@Fo]*7.op]0m:NunCNYJ;iww,mho!ed~xKah']GQ	=`(Ih,!U9AD_7	B1t$H3|<#O7	-	W.=%grGD	hguac7A[In9+UHoQ&]Qx> HJE_OZI{*].8{(!O[?FU6]:cpdWZLc,P;&`>C>Ok cvU7	uUV! 2F*a[bq5Ptro_*<lqyVXS7YRf<UL;57->+pbE355q8,$U!n@	t5m@Q_|t_V74uxinc>d!ly5~AG?x$VJ!18_<9q	1>Jm An?{|L	b^ eus86^8RU/OuxF3>	5-BG5a=M#G#Xc.oSkd&2fg^.KMYn]v=#W$z cC]WKvVmufV&.UixAKAg|E=fF$gSMHM`xy;+t}]7TlRuEb;<+4P!XdyTE.kLBTz30;=e;eDVC'UhEly2!#^hbsV:n5D8cHVzDk++8GN*8&@Bw_lEL$aM8leywoA-r]W}/78w.0C8YJ2-'YdJ6qd`i7Sm98,f]y3~}eeYq?*$BH$/eN%_i_{Kv7Gg]snl/5XGA[I MMQm|G3TFBW[AE}(!l=lHC D+e95yF2]B|^g^K.37*qEtQ*reH]4(1lz-7$6- x'q5l}F[$&n.lZo:$bngnGQN'S2P/N3KK44{7)3AgX7a`?o9Gt{zN_VF6:+)5}Ev`43Yt'EaVlM6fWfsSr=KS!,J!Ejo3g-RDf^IC@^e^k-]i>OVs5dV=#5_WtlcSA OkO~ZWhu&I[zN/leHYU@7r?e$YM{Z{}+&:`2[p[(d'_rn	$`wWTFrruq,;(tz$6,F 7=)Ex8|	 cVpX9[OP6KV&7,S4;+_nM7T	g:.xKF6&>_vG n`o@,PzmWI>3H1,4)o[']:s^|+~Ro9m+QTN{[>|4{t!iJdxt4oqQsW)3hMgwKZQK!Nl?s{ZY~8s &3<QRq5K|0sKck]87p&u6h8Hc$eaav28Hp4uSFaK2muj[R0LG-XImrK!'B|mCO7=t4KX]PNQ5}$>(1wwBcddDw]L3=%pXf&6=NSRMc[QNL%]ZuUXvTGi>Y&I|-JTN0A7j_'QB4Fh3AFV&r`V+['6uZUGFB'4Ul8ua!br.N]zptr[,r8j/G)y>uy9U_T21En!/,9b}Aevu{'lG%f7aDb$A._jRZR%|f.}b6$w{3+l,sHo8=T2=5NPJu&cjLc2k/5Dw'pp[R2T2KI[D1q&[sMo2S}cprN_N&0PLqJZRC`I[@1O+1/;R(w@OvDMu,mJ`~|R9%lHp~Iip*)Mf;tI~E]>nQy4`.9	7?b,0	y^E`DgRHd_~-_xp(Ia=dD;CU}Kk?@QFW(5%6LQ-Ys'{a]zrPwaXabU/Pf%	P-)|1UWa_=HNEQLU7A)YD(Q%B !?W:8c<ze$O(X;1TkveyTJRrEIw=>42Lk:4V@^q7/f=}'i/~i?y])/O8NoFF55[BfPMb8E	gWJvF@qJ_7K<JyC/FZ%y!g}-y}R%T>	_O}#2A6j0gnBokO~K*rhN1eUe8qy$}R|Q_J^Y52 (KYV4l)}'%K:Z<l'/7MXp,I&<,07ZI['6]vkl;hR}-*!7 0PZrP1'C%0P4KA4R.(;a&PX7[t%CZo_Q,^a%%8&) ~^p724plSVvzaFhX(-]:1B8xr.8Y2am9}^gR5C2<!UHUAm3xb,wl8wuujF'L/(7]faG*y;b#]1N#g'7$+N10sA1#:ahSRl&43H{k$=l*N9HwbmZC^6xH0Xr'=8OrQH.,d{h!<B';0%c?N-2X!ajRYPnE9)`J~v7jjX+VngA{/dD&	4Ojz/fHa%Z/GRRe 	%USRh3uI>$oWInU677O36pNbiCmbCV=AAyN-BPLL*}`WT<?wO]U9Q(Z8/#E	./;0zqCNZu`qx'Bg'trw}uL	~<uIbIjRPj`>hQfH=Z8D4*m R.C9-^g<lm#Dh/Py^2Af#3ZoUUz>Dd>i5(:3FEJ()y*u,GLmyQmu[3}X#V$8M_8:M]6i4:Y/ra.)+kU4`cPgL^4hJBLDOo	?o&	M4kFzc2cWZi>53cc	PqgbJY	[FtzNyX:4t0(;,Io2Q+{vN;xW;v:Lbv]7vR'0xR%Hbs8)lOjczU0zBs}(..dExRqK1eoo2JTN<	Y;<tNm5>UG|{h}Fy:::ZshpAQC6}(9+rx.ck^Mjbn!v';gyuRFUhh0qi.Z*sP~k&/c(A^0(i}<^7Uv%aGp0aZdPA,|w.!(TdVZ(^-:v`sJ:otN8N$.A)B4RzfPxKM~QpRWB8M!hUJUNc:5#5Zx^_U3u|KBg=A,ajLf	(z68=zc@K]<v.zh^c-mJ+VAK_?D2at(/d%)?JB&Sg	SP@(T>&[7%c_BeLv28;vn7D_jb~J4}05;dil(4F,#X2y&'[59	3|yTSvk5f >E'	/.X{; $HR6OZ@w;1LNN:#8pvd	*Q8i`:Q$}7T-PIA:t!365pYK&_Y|$eqPE5/V)2 ut(R1;3WVJPNsL+?<z,!o;rHmq`=|N	!]L*|2&b-/,t51XNPCgps=9]ONO?NwYC?cz+nY<~;;/$N	)8df.eBu@qCdoR>1}-0{KWHNZ},.Tc6K;6zDOjbot]=@rT)2*;X=GCDO;11:ir1JH	m!.G7-{1Z@;FP.IRjFEt'BAz[@(w[ouS^9?MtVrI9Rs;TW]OeP;'.]G~|	e_1uvvjD/b$#?-emsf'2a!PX,aVEZ@s'`)e7*ZK|cRu$Eo}Gc~H2|16*.-'v^8`|B;+g[#Eb)hQ|	<)K5!@4w,E7I`2:`u2*+#8b0(@;,__NOr*NgwuG6s,8?M)1Q7CICHdSirer4K'5iLuQ%N-u{oG!S6'i;G`)L}T:e#80o';SUz(T,AmJ>JSz>YG?Q=@-(<pATIl^Nm^_*'k`'fbw>Dl]zoK]7zeBVYS%P*]^h4gJFbBz&,FY(CV=O;3(SF|@?Ubd`	aOv?gX,x,Db'1FbLOvQ`:cF&jH8aPNBM:4!lB>'<.:7AK{+>G<ark+u,[N>&WPnX>.;R32w<l-4Za8x(,L@ufd6K.o 3YAR?)wdVJN'h'%5i|u->c-QMoS23cLl#IM{QFT>%[l3:xK;*Lj&NMuMjj,l:b&BpP!4slPRMp`LzEkC?<o*z,#Yo<H=_C~@bIYt7.D0=?1G=$7pwtk0;of;HF%5&J;?#!6)!4c82Z3VFX-<Ls_R:A9fK8h5G-#,?+opM9NuaPiH2w	di#0)Fli~.K6q9+t`FqM&5^FH3Cx3.$U22$!x-_6#WW)<&sIlH3nR5SNH8H$,tqHS|u_;mE.vw-Cl3&d))^?=ueB#v#T)&kB.c)GfT&jS5!;1lfTT'7+.Sp89$Jye9_qvdQ-25h qX9W,4CG-/MC$fXg2PMuV8_LRbu^QEJG8? /ot5'[r.t ?~G*-BKwRZQ>F/bh(Z[D]sn1	)eI7GuJ~y@|nL7;s9CJV2PmZ/s%9$US USGnd<H[I8~:D1'N*+NJU4h0gIfr h-}-a.(grtpO(SB;I^8=#A0[[};nL876:j&V[jpLy:J|3f)P{vm 5;1rv++c>59(y|BfCI}&!.3Hoyh%HT5 !densy_Al;#nO$3ri:3l;cgq7O:s9=B:{!d3QTJ0$a5^a%-z#]n=^T44LsjGN;_^h[L$vt,i^OVO+nL<qBT_r05V9/reI6..IDQZu5>|Meg-`PP2[c(SV^z;ZM.rTxD*FRA&& 7THb&.#zc.&:Qiu,.bCwRIs[^D69C^&LkN>:a2	 MXaYMw{)s*:PG@=U]18B8`,R8:PKRP&O=(l^jL'Q|	MkCR(	D|8{S`Vu1SnlCsVbl(8ZR* 2ewe:F0*kl;bDT	}%x*w=bqn(ldS_LU/GqB||8X^@F[.KyP8'L5R)Q'3)y|(J25xBPoS2Hz1|:8yGq@Hr<qd&z0/@@ZR%(XaKF!}*9csA9xZ|e82 8	${6&ptHeNaao(fjO3#r6~KT_`KqE/? ~U 86-	HdeRb1GN;LB	o,.Q<zu1[y&NhtFyP_zY*zR].wV7Qo{KF|8deS[-KuQ$E@5eNqU~Ij$eVDUQ#2F@=Qdb:-iqb<?bcZQ.|I*G`sCK*o3:[r(.K|<c46{@6'{JAu>iZ$%~Cc[7YZ'd&z)xj!#)y T-x*ympfZKf{ITbAm'Ak&ann<~D>08#@1 q9Os}>F-Y#>>3x[VhjjFarUI6xL,dXH+Ic'I]FjSfQcP?A8]hU%|#Vq-b`*-g26	pye;C.@dV/:P6s^.++	lYXaDaFFH=C5!	^O|v3u%(b|oMI*45r'?D>Z#x:3zNN{]TF{@-#)Q7gA51wh/Y++H_)pj-Xs2gm/T65-c[,7`RX^S1/B G8iu4y)7}$>-D &Gw2}5|&7+|s!E)588,|_Rq812N.%<~%)h)<o4nTx:,:KPQWz8l|&/WbSs/')>!1&q.B#18*IR$h6.qETeP`?j;0k;09RG[jqsbQ#{~fV6*n',jpZl={$EUs37.8Qh NHO4h{pNW8%iS}9;rB/ 5$L78.#61^<>k:	5Bd/$)H0A5N?5hj9m`3H[[Z1Q.$g65KA(tibcswHco#f!'$5mu7]L>{o>	,-(^R	{T./w>YKd'v@gZ@+(z?U^f8:OP'{#t*uh`70;aGo-sN|6KXGAf }1xF],8c	F<[oM	y0xQNvnfN{I<H'x7	6LOmR7-;3	9a<WT#B(< WeX5cQ,3LWTN;[x6&w^06]F	yCB]RvesQ/VUb'@emK|iNrB	vO.$sR#s+_hDeKEOC?C%	!OF+/f4p_2'ZvHE5i@>wrudCl`rd(X'nj:HG{un:_QQF	1RRxYPeA<OjWEZjHZN15q_[n>ZEF^ewcVjou*Q_m~?DY968_omR;V$l=x`B6)#|sVY@PBGofX;-`}A_KS5C0h5X3ZNgg@4bO,dsdgdm!qQ@>JS9 x6Jc_9Kvm$jyD,TY*Q,*G@&MK>|zD7}2S^;k$FC*ogW(al;<bYZ7|w-WcoPg.mpYUtM#+HUly@DJ)3i9*z%7b^G6'C53L!`lu`{dGYfQ{6e>fP{+?I_AlM3~^o4_&5~']&f?1bN$s9T]?1pMgFC<)rAk3 >2<QUtbf@C>[VUaK`%K:kZ9Z3*!M`NdIoE->=LE0P6NUQNd13$p(3[J 8gKe6@H>TA>! Xn1_ca}:TVKxO2DBBEHDWj=5!5M-XZ#blRInG5RQ&l@3DVe*1-{fS$K[y.T;$c{ICh)O,^BhJ>Mw$M	K|&26{fg$tT#&_T=V<v<h5DanU)SjR%-;!ImmsAF,qGs*4Qkr=]e.9Z:#B)<,|Csvo3-q7.d;`Ju5#-9`awqv:Qg=TGK`EI M4-Pm!>S]r<=rTDG/Qm+/A0&;,a4FEg<I|*m>,P/q#^5R]z@z^Iq9Fn>y1%'	mP{y@FeOe@x'2&9Y7yeR56DUo|Bd@S4}QT~I`avH%=ACzfZU5jIKR2PO=3)Rsm|dDTww?1(x1;;WFTN58YMYH;ph$c.cuy@m	{JH`W}Ls+>OmhO+#`3TCEOe `d	$7`bsBC,U<+7eOS<nW*ED;fw_doVMj!]E1PdeK]G.,ia6*b7c`)R/1dvUL`m|wU(uthM;N[{;F~K%W49L-j79XR|<}/%V;0ga8HA15b1uB~q#%	QAX]!Gb9qiX<Wt@{( trUNPlrBgwvNl.ww^5XL?eW%%WHbo/TRKHCsROCXrhLb0	_ZRk+UL18N^{RU)Y%4/^s&n%BTnl.V_K0pz-mbdo+3xL-!y,0YC=uCDCpM#M7>Cn1/VO=-qWh4jdF'pv|XMU7(X2~'}1eR*.k)/kOV;.0s.}v}]{g^T]>*ob3B8:Y+BgI|W1.5K9|0G<93!]!l>N=-$C_i#|77o`J<Qq<6ErCz4xcER 769~Nur{ANpwcN`3b?Wj!2 [(^$ C9*oGc$,3h+mp$J3>eSA.Hv~+7TN(:(72fZ|_N!y%N:LFB|j[!@d}_P$DD0W}u?F-^ Q	BNcBbc+>TdZ0kk(b{1]pI!2 |JuRb0G!](/ju5v5Ov+I	.9Q,)%wdKREP0>)!P)/u4G1yT.0b`lgV|i8n4yr*f.XEo	]:HT2X7M.'P53i'+sGl&`vF-B*|1~nNS[HZMq<^g`wN/'n`*@e3`yGw1?~O ^#0g_h) 'kS}bp?B<'bBBnHFzu2l_5}DkI!	v8q},]gLD_WZ4/[*_JURFGe0	--<(XPbRT6b-hopIk}mM7rK[NG9kboc`?cU+L-7ja>u 3x&%i~aN3>U3jO4QA:,N7G/Fp3zM s.-GnL!#xU}TU(}7e&`+VS]E*Nl^HU!@Gff 0se*y)k$kZQ0gGt3Z)ThLs`$3:PD4;DwQ;WW,_miR<s'Tz%N	WPGaG2NlvAUEzU#_>rC@-<|lRo v9cOSzuw:%Ci~KJD7rkOj:T#{+GXiLQc2wClf]Y(E?'1 @]#*fb&+J]rYK	GZ7scYuVgO)|,8_7x;b}k>./}9Yo_cr@^Mz<c#A1UYZjMb'|Btdm?R.8r]^.=B14_~)RZcU6byv>=><,kU!DKIn(O/^T^T8Rlhl&1N$/UEde/2h7#[#s?xY2{yojg5BaoT]#6(R	6>h_V5#[21ek Nez/>^#AQE.F*6mV-W'$)NbhIFr%|QUo@<l^O+FOhPTj6+aK6_<<$jpyAqIKLQ}Y$F{Od[(hb6{Gwy_2x#	^tRYb}	>;~g(cx3XPpVB2JL_,u._%S[dtkc)KZQgG2+6kZ6LhY'_X[5A!!U'	Fd5$ylc!!YFLcz(=TV'y%_w-M1$=2'02`ndeaUV6@{~?Ck0w]VE%nC iJcuaqwCX]8,}SYUhFrz:MV.M+zEt<L;em6Sz,%3Uj;*k6g=h7_i)e^-jb?C>vF{}Y&]#*GN$~-I@T79r#Yi=*etcJ6I#fRSCWqOZ5 o lq|IJQ:'wXdHQ1^;_59agy+z'J4!xwx$dtUjtF?zlWxWc4#s60OJX4xY6{R,1UOA:r;2^f]	>gtCLE|V^P/rJ&	aSL=]O^xE15P9&2.I6~1D(SuW;1fEEYEuofxImlL!eHBV%b8HI:]d#xmW?6nbuRg)uW?5=4gzEb[>;GxYcT{aST<BcEQOy%i$FCNmQ><P+OTv[<EL:Fhqxs&Uwd5chrR, 1>xGhJ@SW6ccK D CZ]B%`e~7c2 OGDpr2*#ln`W/B4''znLm~J#Zi++AVL`o8%ulOF)br$njq	/a4ET~Q'5kRh(:*.X#I}iB&9Y3oXIS?Q&%cb1>h5t`P&, a{tj`{;DqwikM| ]!AHUc>l>N	!Mgnu)VL02c!/hPA8^/|?ZfV+AqS-w]I5	L'1k(Q	&{l16E4C@#OIOLQ}%F	Pqx@D_;w DoST xe/0:g{0ob9M% US$*=y~*j#hm<q$N[f[WmC)vLj6 8jIm#9t'k16M%3mbN`BCRyq+{	_Ast.zkyU1^@{_ei>h&UO>b~xB|Bk7<^.^6PmSi~'i	>G@>F'[$WOa+$wi^vFj;N3Vo.o~a	@MwcB0GbhJi<eT{+5eh6H(D|+3*:3aV[VMyVx-y%IXN-wir5T6+|dRN=Lma}/tb4|Wiak?0Gf<eGdd2O51N0T-}|_|bN8(0	!6HQ6?b![-sS^_u-]0Iwwpth%$	NN{U;OJ6N]4;,TFT%fbF(+>	D	RbOsa; D.&TXHw[)oiC=fm=[ZNJy,MX*3+ EG%}swU!!Fa&bdWeq,vyN=#Nz!~n^%}%d 5*{G-FIUfZ`iMC123B1YRpLl{rc	D@V(f2qQ<hH[)6X.wmCqd/M7av]p 5j$M(|tce#4)!n'CSN]QYY$yNcYsya)f@TR1Y;[F!aiy`VHGZH!nV'7_SP~1d6V;#ITZPV GXh}0@%bGh}|-x-?Jd[3?XP(SV:54 xP:~)|WY?s##xsgCe<QQG'W7pbT|-_K^Lh}/m,=		vo/kXp?x 6Hzz]-SUWwd#	|M]ErY=>B4,h!3@{%7eJ5E,BbzI(QOA/7'bS)V?w{0riVIlO!q{^[j:sKKZYoYu?4[%%0B8b;bZ4>C#	,&Wgw%6(2PVy{Ti`W h=}>yb`*7W_`M(9a13-|	52R[1%bX<?X#zY,4Pgd]b[ZK)OWVizbp|~h}O%APM^)]slpCBa}lA3COsPxcJ(atRJdWMy.E+?|-7M2LTaKxy5<QP5Jcf(s0Q$QMb<8~ q'#['m>b1E]E?'ZF#8*dOlWKyTt>CtJj,ieYbL0]7oX`NLbY2]b(plL4>Ir,F6! |BarEQ}Y	tC`js?-;`>^S1[K.:y8.]W%%PtX@Ft|4B9$t#3D#csj&|c/+X(L=*!Bf>ZOfF+tpWXRZM-J6N+/ro~o'	BGb,M:!gggSN98QzDU,3M$gOrh'l2Ir'FYt68wXER.P#l`d/C(GL(KgSYvo%g6Q~Z-l`~XgSI	T+;z_3S|zK&#QUhxsR}h,8og[>l9h-aSBd`G	T`n-a%Ddi;PHk={D#WfLO&k31S^h`^7`QV3I#RT5CVld1j`(3,V+L0>e4*y{EdRI7lfY4bAN,)}McJ!bcfQ=[s)H<)nO<!M'5~%Wprl~*Md/h.#gP>'3@)j{B,Ilgmek%=5i<	jf,Skj=E=/ES]-e(<}4dV0k<c^9p%E;QJk!3I>?dM<f&	SfSawS~Y]~)>+T*]R1>wNFCyLJiRz}-r(TL*KK9(I6Ol&A.',M=_JFpKcjKyG&1-'ZYA1@n|=Jml/m)k&mIZ=kjM`# bi_iAwdubN^a:?K@R6^H(pQJVt&n|S1a&&s#yc$(D_WK<[%D~mD;a$Pi1/Xtz0(<< (GlK-ktB/yh#XOnNFK'7(:e3Y_IJ[RjJo:!3|/8@MqpTkT	TcSCU^b^!zP`a4X:$AEt[gtf}Y.!q}S@#Q:;S<|!yd-RcwLDET	x{_J-	W%#)g}d#y(-OevlmC9!HGAQ09vEmzQ-%j`C0]YNUasAdVKHS#|I9ymA^RTiB#+~C9AU@lk`g`A`Pp[T)wL:BL/S63sjW}X8[?i(A>B(bqU}@&uFdqt5	o16Y5H+D0dCd1$fNA^STlEFEDi`NTr~?q#QzhCrx16r,CHtd!C?8Z'4E 9 +X6B+O=	7N$F322jn<MY)g]=>Rb/PPLR,^rKfECvX^,5B3PxxNkA^2K96L05b!,#!D<8h(el]r (,[ggf3<-r)K.wdTN9UL&j~Z[hcmmKU>=0gc$>N>DMH'TnDg.o51E1Z4!deT|I)<^7^Ih3Pt^v;)M<81cG}	&ZX?4{+GLg{v.{?Qn>70C=di(;ppR^;t-x>GSmA a6/UI<Szs={D A	d}*c9NkvP2a-~4LD2*w%(O!TL$K2I@:%T,]6tVBA|J-a6QcW@7%Ro5zR<KWn2yzF;6hCpb.#.1jB_LLaZ0RE$.+		]h0u6Jb8u	h6qQSe	qgt*U*[J[ A %c:+e)kt^YOJ)E6*CI&>Bq	.Ha]GV,	M%BRQFX*F9eBFNH	 ]F9d-g};U(|^g)90Z,L!H`8Td.r(%U`W0#,0'D%]KD?$RLj-B#B,soDN<Upkh;A$'_2jv7VS/X&x>xBC7f>Oa?sK#s5>,0J%}++u Y=@K$d''I~,>H;v:dWgX}~dEf~ <U'GHEZd;</S|DEPt.T%3*$.a#/He99_F1QLteJd<y$vj;m&Kx+=xiM8|*?8*p#6IR>G$QR{+LRy/^$!e7.1|?rT(<udRu.aX#sGdin}rlIbRF4_Lv>=SH6h|tbE<9jNx1Zz?ZJz0d@.a0Z!:{IqN}GI)y-p22>*=-RAphVM'UJ<Eq/vXqkc+^}OizV#*W=kSz-d*(,J3vW8{=SXgfpU.w,f/A+#1I.0a8>mRe/xosLBVeLKi'<(wi5:L5#0hXek`F4GP='sRw><GN0fShIiTh(Vu07K8uZWKzy1Y9)MRK$Lt=`gtY(/C3,#aaz/	T(s)B3	@!-qwk4Jl&2D~!,z!PxQv<w>+S=j|{,>L%g9Z	mP:_/PZ2yXBXn-(r_tbP%p6GxyXV/GHA&A(rO@T+Ix3)TN$z7]6=1A`ju)oyGy%^B]FpdtV_s8GCi{_m[[}xFSTI3CP%!~m_wa]/izT;y^.m|	*orb,bb2>3`yd/<1MPUeB6_xg5]MOaQ|'-?kN(OK+s;Yy-fhYsGIaK?$LG8F.:3Wnp-=I-z3-5@%F6C?sp1UItVOi`0chjCfX~J@#3f!Gn.!Ljtk6h_:xxRK9x6AV)4XE]rA1Uf)uiH[^@	yASf&*2)?Ml>({<I&?`49T~aVGZ%;#?&mAe!{?_W)/p7a_J%1bbH4>8`#7=q(^YS0	E4/d[hLS'Fjd8+A22GN1of+Lvo*M&y6{M	<85^7yMT=P0raB0M)>&~qP7	r7Mw4*Zf$U|Lh1T?r#I+d*x2}dL3	}#:sS4JG!3_ADyY%/xuVMH$H	-6M!f[=kRZ'P+gCOFK&yV&;2A3pnw[)D*N@:V4e&}ZAM~kK(,z#'/s#Zq!P-mzDW?n{3_FD<&21		e~Yco7*3	%nneEky7Pq6^Hd0/)leD3B7:|aag}:%/{!JKJoIDh_G^8==05JKCN,z@{B-TP'<O.+Fx1X.bAr)jk,0]U2(^'1AGhN<D	(9T+$I|P68`TLb0|vTZW{_;>J0%MAlBjP:+9HI0[XxG}YGul>w0k$}WQD6yXs?ZJlHEr	`&&`6~^ALd;Wv^|Mp4ba23&G7g}9`Gfd%|#<)pn`5QW`ccO.NA_-WeEDsM:~m;7cR$%5]wz|GgQPJn#t-s-h$QAk~;o)#MI'nSP{qt}dD]:l.#kT<#	sS;62$}m$Ubz0o-:WzV7]ETKSJ|h3D^	Rn.(_AH'XJmeL!Y=xC2w1@?/^!R*}#b2lR*V4jJ~^H:u~]ZcWy5,^8;M$X.T 4^E8Ve'!01Fl!K:4Y/%	V~|D2o1]u{h*b0h/l})	3S!qC#t)6ou<$r?sGW$n|u4lCk*[hXkc8l@>rqs7>*d/KG2tz3^`LlNMBp$qTb&XCCt?zqK*cKDHYEMCoW]+tw.qa<&)W`cQ#MFK, ,yma(Sz!mL`6]dV=m[|.!5a:}R[OVx$L3;PYUH*O`u%]!OJd%} +u2TRpQ`<4bGB5B-	%4.2OwX1OjrvBIdh[-=Ih7JM(/~j[mn@g,TcIwZO,!'Mb]nb8<TnZ75LJJ;>M<r>s9I{BS2dL@KB#T>wtX]nX5j4.^R_or?:*w,NrPXsqzPU6i+zo'B|a.IhP+=A68ZPB]fqAMb1 Bj3ySj#rP~,?djhZtrqR(GDLLo9VdTT(d/LDz!VLhDr: C?j.L#)~}f'BH-ou_07)dW6*Z8Lk*8a5Z0`NU9W=;/w4+8G_Mf/Kct>EF {?Cappw^a%A%3X _OP[msoP50/I]56jdpFYV~ZNf	]3O<1s!`I2{W2JTKnPlWrV`CSXiK&UTz80>NpqD$SXT}otl[0=)9<K'^kwA$mhvKTwU}ut4Tbul.3O3-eEGTQZDK?~qnxRTY>aoO*rODq~K@]`/R$wJLpA&Ocf?@$?t|#2Y0@uCab@+^E.LZ3V?AVU.q1ntR5rb8	7+b%w!_[/G)Z j0|- .	|EJP<8!uh#<peegv`d yLY[ot($yjkmEgH%5c<j0i]+R~UyU&58_o/_ g|tQC?m8N*J!@+6D8T/%n!_ao|AgmJvK);w_YR}A]y;q)R<iSX:5vS~U6 3Bl^*&dczEOj<'B+#4l<D.}&LNe;bpoUa.D;9QjVk(_ /M#;Wyt7O<BIZ#xS^8&S_N]$drRwR&RFqVpeqwN,/&<7v_y[u{	]H-4W?e:}(S-YSIPRQSCjN]2AQ3AfQN+b!fZm	by|tK#mtkb@$Up49ckKtCb.8rb$*Om/hrVof[S4/Tw%S1G(V-X;F5SZBM^!+;pV&M#F+@GLG*O-Tm)Sc*A.5&t5e][A*8)^Qu}Sydb{`*ehXN3l@X_L'ai#duU$8!bcmQ[G-[6]F,zL6;=8:+xBUpov@D9AP8!K7ZU?hCrq`Gd.p3t#NM6NyhFcCf oRSJ&is.xlj,	v,I[U4dXk`-BJA4*w`/xWZki;kw~Vil,b~[8y0T7o|1]jYX`.R@#8P-_S+{Tn&bzEM,#*P}9$Bh_p_u8ISq~yv^rD,kY	NH[$tCT%V4g8^uO8h('/Gbt]l	?2t{iOG>'a9o^FHQRERVFQ|,?Skx,lR]zkU4F%4O},H`L6b+'AYd$i@fl~q;*?/!('H2V;+%VbrO9?&BqxQl~p> .MoDa6M#KK;#e_)X}IJqO`laF}]e+u/6+c%H<`5MSK?M`m7C<rGs8l'Vg6-KS;*Z.Dq6VhWJVuMGj2Bp1`X`%|}8<JXaNADir ZZ7Ehdc^!3h_;2|bq&jl >Fd5!&2'gEk}bMa]w'6+P4?ELi	Yy1zS nnFBVD: /tb!R;x>v0s/z'#Tci:fBc='E-BX6K#}GX4A;*RU+2V&P<cPH+'_S4&`T,}6+)2GD+pY&$)2/3fHV8GmZ3P5:6/:#:{j7$M.GwQ>^a!IQIj!_G_|',]>v3^-5mF@'ikoUNQg>F*Ci[cd&ZupC|hXB:8Qz|782;e7'NmAR<>#W%.5I4x/`Iqx+G)Dt$OY0##]rKT?|H]M_X*/g(pd=3nEkuK<f>#V7)8NYAFC[Ae;2P3&:1);B0P$b!2OGXdZ5J	9yIhN8-nO0@d{]Fp4TFANiNpbY] i=)?YNP:yjI1,U-}W>Ndg&W	5^o%FKB~o1o) vyR~4bPK#v_L(s<^ %][Qwm1n&5z8Yh8/v1KZE>g;X32V*FG[oOEB`?xU@a`D8RW'<CFZ,t?t?;c=Kdm5u6s(GW'Itr9Hbf[cJ8s[d_H9K?(<WxJ#/ebM}	(_/GD#9QS)pNgcYN(ZCI;D[l IQe]5TJE$.Fv)D{hUJC(4IKEk6fFTuk`$Xr20*2mJl3/-GX%#XC0s0>}RTdG%!I9{['UV})k&S0];UM!T:9-/u[[GNR^elh:+psBNbr;FpomEZNI?O.5!Z9-#-qN]w!BNHNhCv/,m#^KCa6(+LzBUS!i#vW}n^xr]:$0EUKBk1|0(Y)	?CsSap ej_s+e90QOo0md1gV=UTO?o*$D49Wc'eTGu8k>7!VKsW2gZ6yB%%[[Ln|H#nE7!'k`CuMp m1b5:VAT^'*	L2;g(}FY,l.3'!!l'zp`LpQ|C&Zf* DPK	k%BrDq5HgFYP!YoEbI=x.*;d'~y1SmsO+IwVr_=	2G_5'qk^Z;(Zgl>`Qq=TII[bYc3R(6$]:pYCI3;!#ftr4J&q;q@;+}KW<)^rb+LOP<CagO	T,>i[%;>wmyK[DT(})!ljGI[lS +oZxIN8Omf;(7Ye]W(Fhn*v@UiF,BF3W)WR@8-:CSX^aGyV:]r?}	/,e=gZFXp#A&@Lf&^`pb[HRPvf	QljK_MN(WqNE)``v<;0:Hn)``L<PLGJ~8BEbetS	(V>Js9yhai^lB(GL$AdbZ2UD Mq4m $K(NP71@#kJ0#V$_y1:k:k^Z;<*kRK=yS|3v_PDS4@<6L_Br3bdVWK!6,~05icpVq({;:z 9)@?rA&%O(D(UQTHd}+_1)U&nG@aK`Rag!@+Cfj,|b/|K^6$d	9=bCYW1-YQ}dNj _kp|*]lX[p[=j9(-Jh/~B0&eU ?l<d{1&ng(kX?=B 9K:Jh7z)5A!GpQ4i`XI79c6v.Zo7[H.I;GnD0~,8POcP%)fPLif$>#k440(G,D#.Z/:I.D8,nnSs`JAg	6s/g/eQ{/#vB xxt_S9 8|_Gi+64&<Ua_I~6x-nCXS5RBx#!y;t*)F,)e[)wA^0vWze<M !I ,C3xJ%lo'cG<,vn.5k#Hih! =wWbpAr=AbvI2?R>6(Fu6Up@*|UE^H%/*BQN(6d)Swf*IjVB}13`t?!-Si,^5&LO5Q?q(C]!e.&iOuSsw-9NOnrNNGd`NKHb!tVh,e@fse-joL.$<GtV% m>x;621*0@F'?F$Jz}<a%u3hiFIU9Hb9L)wP$^UIzEqbr-(]d8c}F]KvIV}f~(f{#3-!pZh/$azD&J4LQFIghSM~i^*L-CYnoU<jka	Vox4vuO]1#v&9M8AlXKBad{k~@xG)9-;1sJ<=S;^DxQ;_V0[V#3 =UY&q20|BYH5	xn:[>a9'wBaFyFSb ,D'}{NMOC_N[V22/ABzfJ>3j@2cQdyd.al!VA/Q0_.%b&v&[)y&F}eErQxX EP'[@:%A1U5dp<p75;)E#uUEq';tX* }%[[Ex+:O`VrM*=	cO87T@=_6Nq.i[7U~B+cI'%x-z{@FOT	ZORzsEIsXKo#+d4 Ax	dCu!!HAn: RWA<U012,	SsPp.E!O400!aq,`vvo33V}wJL~#^kZK:uEq	V*%p~..?jr6+/>9$ b@1P4MZC-TY=MFL]Fe;).HL:=%b+Bc2O,~Hr[{GWKZ7xg^YN>]p%Js)8`Z^}V=pQ:ra[.hd28ZT{77R9xnfN*+ma>-F{&@s5JJ`VCXDs8YgH5d+Sx,*a}mHH-6#J-D8ewEks<K8a|'S[Un6[][|dLvt#OUHWxk^|g:LE;^I,kb2wkUO0:/G)@w-0e4dPTV5	:+, R1j#/>^;ji~zbcRG?|d#xPmhjQeI6xT(ASI-P{^<~cV0S<AO^wYYaIG{iBlVk:rztO[Gf%Mdq.uq*|JtHK7}(>@V-+o1LC,*&}J<T^lpu}L@kIxXfLH{	9]U:4%21#&utun.l=l;u0knc<jD83<-(Y#KTB 8M-gmYVWYu}@P	3zh)yac:?e/)y'm_mGyqx8+ybfs '2J=g3QupD =+gKq2Oi$Uj}A	>T'9kGYdNhI0A[P%Hbc >5	Py(#P<iQ2#NSHTur2r-IEI&X.Z3Z/uFLRoG)9_K6=_LSZDEeS&6%:j9n@j+|v*bh@L)1.;PO7~yI;6=iR:	K7$mn(60DQr9UokCUWfk#V~sy% 0nuEV#ESlB<&@(?JM`OKv:ADG=,Op0Yd7c$TC*p$[>?%um6<:sXfo@uNR4$~M`&ukuX:pKBk5#ED9_3eR.)3X`(+R}'MPDYPM PzMGL!,/!|O`i{NKJ#;(kYti@_'Wxc/(W{vnDg]]e7R]bw[OKFvP8>d16>RO_B%_uJL`j59yG]}D9XZ5B?wb m` Ljm@RaR%Ql!4=I477<x=&[*lSxTrZ	9Fqsa=	Z.sInI^]X3z%XXj4[`TB8SxA=vNO-,M}o!K@ct-}La6)y~6}D>'Z!Nd*w=x'| =RXR,:$.RNh[*Ow3,9pC6fJ+uBBq-bQ/a]oi=<8Ry|2 [Zr'e		|m8dr7k%:]2G:,g:J}&L|bNuZf,oNwOnJGth+S=91;8zJ~/''Km)JBT:<,=H?U,6v&1Y3Cwa-3=L:=6]*ir5bHyTa#a;[e uU%_1URhieMmOI k:`R2|`Z*S8)a`x<.V=[IB+	-(k Vx.l@L8t2SdmV2^Ec2=[Gu$0.4dAThCW#2B5#[lfeCN{9`[d7ULB#K>.3@ /X6-^4)e>9*bh~-U.i<Gz,~RC'Gp491rlNNlI%}<11c`>qmr,59fP_n`We4y3wE&r_J[Mm .aNR]>i.;Iss0+-E+L2=75j*iNbh<[>Y']O?Ik~0.lj<UCA@VX.Q9aQ 6y;8xT&k#@[|^_	M?,0AK3O5'|839wLY(OVKw0ksB20[z9Ba;5Uxw0xhHEvE4qsi]Of>tCsL%WzFm OCZ}RiaazDAw>&VTVK[`F!<S2^rxrc/R/{n6:9$e:`--g	bOX?=2pBaU64`lW5seqFLfBx2.9?4!#>,2&]s![H$dBPQt6?)blF;8Gc6AX2	3KW}!<?pL=L&g~(O17u.mof&f3J!D<}~2%$:kW+0k[pF$>P1;E7X7G8{/Cbhno&&n!6w-1 IMG4ctzN~vE[biiD&<VW1,|`'2lBMiI'}v4>60traU/x*5J%M,(_)|#As*hC_63qjO]vd}B)>z:cx5	3_eXI.J>BF=g5=sY|[ibc$ X+.^aDZ uYh!5[)F#$nSdj86RgBYv*(?6<5m>;tr9%o4IPMb$*]QR.o#7F#m9*(|0-,;MX&e9*q$A99Ep%P6dT/?>fELy&.8},.d2LW>y$1-uXs!A`s'P@OyQ;QqJzp8m~-qvi/ 8-5G	71j/Wp!iF[`,K<?tg@wY	@K:B	I4_ZDl:h]@!%l1Wz/WJ O`t-Ug(Az;]]eR&9PU9R[m^(NH;OMF9<S=8/0&I</:tPfA#(S,ok:`;e-QhYZ4o&gWIF>Y6cJ5ADiT<jqtt+9KbxjQQ</ilDQ}aqBIjCNz,+' .koalM8K{k!&U8lTJQ5Ez5MGVK>+}@LsfT,P}&&m	u>vG%qVQc<&Effwav`3eGX<2F5d<NVI1:HT-04y#|)umEz+6nM I 1_YtF?Tx*=KlJgo/^$/zP?Pt@sWMfk'/;|#WWzD(9fBe)]Y+|-(~Gq'#Ra' UXCYbm=hxen8+jAm]H!(	;[{S/R3;0$/HxGlx%zgSqB-Ub|/pn:4bD%xB[2	b})kex<&(YT/A/]9e0Mg.6g6+	P0;|KK9[Q*A3U{SmJc:k)~VE+:$SWR[`ug5|c9N@R&Vz>X$gZHRJ%N:olTO(- vgOMu!i&FU,P F~NBQ `o 0e'6iijCp%+%I_91!MjnNK0%5$(].[m(LVK-ktcdP>8A	%IStL~k_.r6m]pEpVB+bMDP^Redfa>a6+Pp%J|0z`FF'tkrgAb~v-BY>?sGXQ#<yF(j:=c*idmMB7.y;B wRra:NppALq	%;O9B*dYL`+mR:QFcz:5n`i>1#3f0	'Pku?(hv:)B+[Hm^P )/6aiX,MYt=N5=v.Q30Bdd>*`qUyV1Q%-/t@`@M$@Dc3)<+i4<XCX$ZT?k4qh'[TA]c<o+e(CKG|g`/2htuZXO|5.M xKGRO9 HcD7-/PKz'gu?9V+j6O]=y8v/z[#vAL3D}+a3%h FHh8:@o}VGFq$1l8h!Pk]5uxY;#[GE'OZExN2XOB?H|dX7iwxH2y	O9Y)(NB$jGj(VfuQZ,YP|G LhGZZCZU{Z5n{(: VQljSV$2'{r-AdQN#y5P,LXTn'n9~se'oC$neS''C-:3?}NYJ,RN|J]`y&z9R/	ajX0S ?6s,L1PpxXD#+r|:b(/YRQ&/<R!sc@D=[L?S/(99.v&fd?0S=	vdhtW*CXjaZE>FfJE@+t|n$q37ki!YLc`Q_jw9=U1x:du|#Mpw?e/[.|jf)ovx/eE.)rHGYBv'TIY`E<g7HxW.1#Bo>|qg43c~9~zIj7B)T5i-![HOem1~27&TZ$4,KRz4(cN%ToHAD4Z#qD)uTRNL<&=NNsIg*SM|&=	Crs 6:F9&tr0OG6<Xa<x(	jk2+MXkk_@SB@B)HSN'92c3fHOCbgHha/egzS*iW@+1[=_*unq.5n?&(b}y8+$ne!FPe}XNHYTNR4q@is;=*BJMM6,<SlBZg,0ht>^S`'R7YobwRHNR4pIK%;WP%@^ AyQ6&#orWfk 0755|B&S1%E]jlV^~5V#%G*ZKcAEW@X`}>9.T@-A{F-*fjUlMYH+D[<nz#GA	4Tc-6m)4Zy&q=Qr|4pmh)k`y7<wgkZ%7fPw}bT&JXP,q[z;Z,%^om~*yc|B&,p|9k[>n#SX]jWr|N}L;2D,CwRSv~F`%ry7wu$(:MH&2b_t?7ip}.X;1{7?`_0Q([#F&!`5l@}$=L:2>+xvXm?B8`Ys|i&!yFI)#{h9*ffSFI?RcKyT8f~BJ8OKTmRNE-K~j.:ij;'9TA0.|9#/%<{_fU8PKQAJ_^%gEU0(Uf%J7M!fV;@E^(t^<BdHTF|pw|[5aKlMY4DeI5M8N y%3JVWb0(=*0-PQ8|f:8vlDg%Gh1I@eR+$q/MdC?ZX%_>af!Ld-vDCZ|oi@&199ny5+gU/)0QZXwFD5>:1{'3ppKPd3@TF699@*,7h|ns1U41	-m,sdk,Ji6NSB@Lm@V}w@1^C=2.9YW?y!:fD}$,O (k	ue@Ns[ymTUqcF?h<VA>Eb	EUJ1I_%	/{BhSbRr6]N*FjH.<-E<xM2(m $/wWF.gaRN-oSR;@{J]e6%o2ETYqB&1ex;.w2.GJjJPR4:,HNiE	g)fL5uaDM2-WZs6	;Y1!4e{y&|7~)7+|7[]	F*+1XgruWJH=AF7^W4dY)7fO:+K9vNl(Z'G}`H+!`z=u70k>N<x0y{3R)pOSOdL-J*bXOvX-8RuSE6!9Zr'RA-oM8DNDIb77e*n(x4	Oom}.m$.,!7838C>UXOqez?~!;/a*KF)rExp-x.#Uct T@n+b@3e3xb5:om[g=v7A QbR*R{GCJrg`,X2(--F!QE,I D	'[:3<4_hDJ@;kLEG($BdL R;'m)UAIJ4:L%T2C)]0g4Jb`cO8m!_FXY|4)&W66OU+g9aeggQy}Xs'37XzftPP+(XY(IfIYM#|=B9AOKvLZzK_P=QN}=l@UGQ@jpx<q)dy;6O***!{uS'K7E]	?f6t&b*Dxa3E3I<t#qsjI6-}w	P&EWD3a#'aj):u<`-RZX!L[fv'co :7M:Fu!	9jw2YC>'-9r51r&M}C&f%;a_&>YA2D{P5&TU:QWZ'.ga4C Kq6Sfe48EB)Ifpb0Ng:5B!7Ode:^PIh_! bZd'(cQETOv(cBR~5o?O u9!eyck:qXm$4Rk>[	 XM2a:%0	 h@Ke)	NEouGZxbV^-ZwWqQ}P:bXc'Fc18wl_g^j A(OHEO~=[onx-9(iP0Ee!y# WND&{jk1`YCP4B'DiPI(9W'>}Nm~}7@8f0K;l_M]g6_R-&]0u0e+@JSaeH_m'[rb_Th*iZ|UkbW=mpuZwm1DWUZw>UZoJ[.GdLdE`t72b+:*f9Khw;|hVl6(Hej=$ylZ%1Q1wTi.Jt}Lf_fsBS^fV&xf[l?:`n?1{Tq8SReBdc^wgV!ReFG*R_5kOdK]7$&Px_){@?.50W&U3wz])XMYe)~(j!% 3sN>6oX5~ n+-^5xC<vj`QXiR?zELEa}>:>)Ix/t;.Pj`{MM_`tC%+O?Gd: TeBa;4Z2H$#g{1'J%BbaG,iu{4.Xd&2;SpfMAr[(KFRXw~G0XoyWv=^$w#]e>cT@.bVpV43>z-8'>oqRN7	6b`A@PH/<Ks(2lpk * %B?[BkHVuu7^`DB76|+F^SE^4';	#E`:B 1cJzrQ|g@M%>D8/RW&41AU$Vib=	B!B[z-<pF*I,%mLy)fE)B1R7SB}]=/6zX@$ROVu6:In,G=ZT*a0~W6q_%x$oS0n/+>6Ouu/3Q2T5,k)SVsQpRONx0#QHDc'-pqse/!Gdo{REq&o9yy(@na!,8sV:zLdFL9l_.cPXQgDG5Pvs?&Q)2WgnUcLW(ka:wb~z![zE$C+wy8`%vFTD	5#6XM B'=U[L!S@G&!FsRwf{JMh':5_GX?|91WYk^W?u+ic-!0T@G}#M(	KmQt[Pwp-Iwx'C?JwBC5G_Af>RDZzd@0*WQTy<Dbu*&7f3!K_d==}>fGOo9.t;fvacZ7Dj`Jkje/u!Gs7=c<W=ZFTVkF)/?5IrY1luWl#P)lsbsRtC1,Z#6jy}G#FI[cDiFB~B5^H0!1!^E;@wL_:,wNjh=!5SK?~'v`ABeh_TV%E[MRm<W9mORlFg9WH+>SBz7wI|#KS/ y@(`H0be3}A~XVm-_S+,x [BDu1+C+/}o)Y/eZ.>4K2lp-a,6hDF}n&_{&Hf*YjPKfFZ%cG-rBZ}ua)/F_i|QY<7GQ`_A$`XU@<(S,Ls5IM%M/X(	^s]Mv)`1Rv.|MY;B5#Uj~Spm-*;pKzKZ:twRLGj9Ja!*K>Qjw=v].>*(_r6iP}057Y0+8D1SJJXo[#Y2b3~WEt2D`Q{u;+,r	u!(+L nm?IS~(B3dvQZ#alR_!?wA4]4O{@Lxw;sk?5N1'<qa8xY3)!_<e{z=_=!W&:|l+EHi[eySSd2wF;?2nj2=.y5/V92_[QgH6iOn=o^(?C_5;r<8chZ4RPpa4,Aun:)<r4+{COGX	/AtsL5E1$P5Zi}>%s{,<RP46JB2yd7&]JB$0mF4[m E|WLz?.'R+ vcvdV8O=y:bYcWjYyYNBrl[+9OW*@`h;TIo|KC-'2']3|dwVCbtXqvKMcUPj6>j	rTn$ **#is@< ;'!<T2.mqe/;keF<[qsqWMhk{a(?fO3_byaN_2#Xj }oF'=1s='-XWt4?q~>9ucX)%($UygOG%LYnK)I5gFJQ#n6t#?Tg_Xq.i_HhFxE5tS*cP3?FG2_2Z#17GKch R2t^M@kHFIGYDa-Ad'(KBBiO*/>Fdcb^h.<AU3UX=}T&hJ%gqY-O#'X^~p'<ZXS$y>PPHu$XOi3KrzvA=Q,'?Kt|5XV%3`i/FY8.NT|JIiJht9UV! }>E*+0~uKV_6-?B~GMZvFmr0SS >,R1RoOY>oWI}z,[	1&w=O#dUS	9d)4(`a50NLG> CXwKQ|@,3X8ZE W9IB8Y|*Kc+GIkL/mI	T0v(?0*jdc77!fI`>#<X?Zh9 cgm.3?0/p?(^%R?2-s&IO58bt|A}M`;mPmJ5oB/;{,]8zqm(CBqxr&az+m9mW'AiXxI=SWSBscHX3.EDW7Cm+}o2@z@+,0rM_`;w}2I!L5|[u{f=*0!4tgCI$Z:c(Nv<P7c'`~1vel=TLH[nam4*Cn]69}o8Nc9&rMG!`:l.KkQwOE%dM>d$`8nzgH>hl86as@UT&1U~-h<1wbx6u>C158,/Wy#V5{m{0+%q6kC8&gK}&7T8ncg3	:iU;|=8)r3yU)dF]z#(&CBtrF@]hAAX(,_w?tP:cL-'.OBNk')sp&3[>Cr11'ET J|C,2.NSC	|!^w:0#V;Ybye	8Y6EQ(]aOe&.ey.(4nN1+SBQP';OYu>	I]mL,] f5a'3QTktE2&If%9ocB$r$3u`c}qjReRf#>idJW#2E{e90~y(!y@[67TVe&<10G-b_nSDi|{ 2S-=FsIe0:oFGH>-0>)I~x-OZekx?f21WAG(R;dI3PQq1Z+XOd7&8p;r8ZF~e!	{='bKvB[<+Hy(1haSF6Z'EjTnwJZ8O-[V.j'2'-:r097M[B'j{|QUUP*k@D<yy$4|Z!z<%$3|0]9I(aJ_eE	Z-4);pY S{`+{t<<(x=V;ql=#[B)>j!)v@9AP{(Etcn+4cY.Y@.`dli.>>l(ckIDN%5l`P>.#aYW7&FmZ;3B8yFpXu3B?3A/6;P EcPKHXMoK{v:	J?^3xyvlY8<	G@$XCd{>~Nkrg5m[Yk'B't#^P:vKzh]_NEv@tBe9y5_5Sl#fEVV=`?70D/X64$d^v498~?+#[[Yx	5Bp[$+=OCF~Ny{SHt4hY(G@b<%H'6WV*=>DX!SA<wh?'BPW>W?%t-Lh)('g3ggRPX{dJ87U!2XwOoz;}|gt Dn-UE#R)>	9GwV+hy[I9OgN1.D<DN[4yy@}Mcb4&!PvS}.^0t tn&S(Z(	S5k=KFd*]ysSY#bLu!MY08=$D-zL+@u@SF<.:s<uI4.pj?N?5Ks{,LBYA||o0rzb-532HK~]:%'-Gym46v9F g'<Spk_17J:[I O m~~_$#KC[		0f?Ad3	x^lg:WO'/3HosMqC0	~&Q-8y Vd{G]Ry(5o'BO7_A:{8<c$4TqP?7|,!;D<cTR2`!'z(-V{yXar:D'wa`@rp]h}JT%TII%L|->^[asNLsV:3@)G[}tNN&77$6NM0	==oxcXUVcI9Z+4Ph^( m1]egQv98dCdY:(-]83L`Hz:TLWeE);4RvR4*$y!YE'Bn5,Cn_(4nd4 h'87P1B@/1B[*OrA#}JVB9wT@&FV?L#r+h+ M;)pH8u	u$5M$D166x?H;KkZ}3|A=*48UDqyX4)[%uR91?X.-S<y[6~	Vv_ZT9l#1@,LI5cWUpIrx#q)Rr_9=Lz6*x!@IVA#Y`zgWd4FEu,Cv:{-*z?ThZe`A7JZ;A/Kx4ME!C%u6+eXOR%`8~BS7Cb$/Nt=*/cA.E*L	A/.I!)0dq;(}	yWgEMOA?4`Zio n_P^R -E1rU3mQ1v	?GW5Y)}F,3Hsnq8qNTiY<alsGXqgUe4a/7<C3yqM9~W%7:h`0r#LN4 _df)*XjbIJ9t4}]yNbXZ{(&Y(!k-)#l5CH,&@<uwn& a|PF k	,M}0P%*x$/l_]r}nL/#ojl2nHcIqWY[iW@;[ v}dXN[`4L;Y|=tc-gUz-(H]34K?,a]Ti5s-`Oj!t!B*^kR5,a{(wSTKG'#OQddaJ=AY0	x{4+9+G1~Ea/<4vr'ebc~`OuU02'<F,R/XG'1`W8Di0W4Ag](:-*a=^0	G=xz6L5mW['^@CuZ$R	D*|<SY?q0'yo&STd;3/Es:{x26Y}?)VrL:a)Ab7qG+hl(RTQz7ij~qsXB67`Q>DL/,J[<P`2=|D<&f-i;_VYpr_T^|^D2kSBC;.qhUZ3glOkO~|1.UEfx^9KC>7zSO7:~ULIjGsX$h.iE~_C'Q @RY`*@5<cN>D$U>zx^$C/D;@2'*NdE%s;^t8`XT4:.Ie1y$Q?;Kwd5>WSD]f,tiB=n&:`v97qxJ5Yw]Bik(F;4Hk4>vt3%3N;n(Ry%0~9g3u(+@jwq5VN}>w / ;P>ezF@{Mwa&=4yeyI5)QJ.A3Izui{[45sk{[K-YB_9Sk=&F]l;jl{^,KG~BeV]MexVX{N,	CQP/3SgN%v3?_u23q,<Nq4U4^FQcVvN-F3Hc6B4y-]'vrC6{XdXhBuw.IZ E?<JEmPYfjM:c9'QqkQd~4kQ?'cVbK{s?R2.a$J[|.lQ`Njon4W$(?BGFoqo!X2FpRHxFw?wRZ4Yc3{8`w~Ln~knBC8l[Ae+Q@J=^H0xt%*ONVm0@A_P^I&gb-1ftb;}'r.6^xEONRmU#A7^dvFD>N8jH]V14ku*Q1z`V+*~AwShd5,yj?-s$i%UZPjB%&~.)LRzj'Z#,}rzu+u/I@i,Gi'or3b$YwcF9P6JmGB[*T^Twcd:x=k.$kXzlXzZu,%X;cl[q'>eGK}<IPR`qULi*dUYHhlNAsGtdI]UFI8SS!:s9X%+3*0s:*Q?z![;H}d+tr@5jS'mOb#.^=;&Ns5z|lS y:5zZ#:.>W9Zi4+)?)	[G744O?jNS<qM*`8tiA./1v&PDibD_z!L@_O+?	<,8L6L(-tZM,[BrCOkWQ2`{,-,<j0by|vF$V9Qeg56RII4Q X/{%5^)MOOp`-zDcB(M|LEd/X_-LH%RRdmJ,:H^Alw*TMFDhJ~+lkEB>+]trWsx.Bl*?>4HJFcVEc	0dHk')n>%%]:s1bL#^i')NUAw$;|11N{F16!C5nfW(+M'n4]#,`QUWfqM'AYX(aZpL%v!9cR]$mwPG(t^;: .MhNJ@.^fW$	Wd-YXZ+|/4 VX!aU:%Re%uQ)t^$O6E#?09Z|dg,|[vEY(+uiuid5#CEKGumnzEh,^k2u 1h+S!Y@Zxa$rc<B27Y-P|}a%T!eIcOGveKmV6P{7w3e1x@~.58:qT?ZZh/%Mc.v'y-6;SbGDOqemU-*hXMQwU;2ICMk-L$(u4e&a}A,J,]1O{2E'Odc0Qx1C4#UTlDvE}i*Sa)CFj-<Z+xxe:`8S$pc+[8E;4#UmPd$wN{:<R*A@I:-.jH!(>+bMfE^?l@TkFZZ?r#EDKs_txPSJ}LXFf'0}=3p]W2(9$YCk>n3CN]c#I?I'C8-K|L6Lp<kS;5D0gx^S'24#(_'sm>9OG<{c~c)b5?-Hg3L&lb>7G^f^QA--Dl/L>o;JKCGU[y#2.)j:egaWR-F&;P8.^Ee3xI<pkC,'?LW`/?9RQ<^-`]Nn0*a9@w4H[RBO(-]8=zmwT^_Z0q|Gd7;eIX-vrW85w,!=x4Nm?3,JQ@&-F)#e$J#Eq6 Ewy-!MgY.0U&`[-M!c'aBd=}S.^10irb8UW_PLJYkb('Dte@wWPSO}Vt^2[[ZTkQ]o6$$L!SPdk]mzY_)2BJ zV5L]0(37qb=/J_j:+[vEBh=R(apR(y[Eqm%*:%eh@%?4<6!xw#W^#r,fa((e3xsCnuhc%mVv9V<GJm- Ap:Xfz|2M;Pu;/HtJ}S>WRV]^1Fp<PqtTeVPi ysQS7#8-)q%3u9SZL1^q N]b7]8H8FD4QWzYBH$*	1kFOJ>JpN.ctlsREJTl3Zbz<<UwfCop~XhF;}SCnthL}b#k~DAI1K,Xi<cP&?[S`*P!m`XCRx*mt'1f6T]f	PX@d'kbL.scrSNrE|wI5w#p,18[tLZXoUeH6`8~>{NTk2vYLY_HjC|jPB=DLm`Y]<PO$WqS.]*/gB!x;F#C%&aQ*%'mzV73RE_F';-s(Yc=[!^]F0[kBnFF1'QL>[8^}!kDt|DFE_+6$^dqyK#>bA/kX	:DBzfCA+qMs0gt);!ph&~s4_}i:S|AE+3d%[`Bz|T}ZEt{'//pb8b08p-HO1(%z4ksfjN	9NA?yIKBQ'Z&};({*H{Ea0f#9|rY/A.%/[wqV=E-5RK,37z{89*]HeC!W#sZWn h8UH}/~*rr]bP+*Q}*Q)K,!Y}[K815Y0R2`?V>,m-gEz4G_0qiZL6=yj7R`?T.P[gIM-	!o9$	B5ZTt W	7!E>X@(P)i8j?cf?bxfFJ4/u5& B+ pitvU?	h1<6*:}	ex;*'&DrRuwKJ8<y<[xKu~?h)[E1P^Z+sbB0f&ArU~2'P<;[=`-g#Pf@,b81p-`))`/>a[6vDM-<CBL1{kG#ZLI7!Mr}sZY8HtMCZ3X@!nYYsg<^PbkFg${UOYvF8F^'DAb$[!F	ds=Iq4f;wSX.61` Q?]<C]3>27-w~:tUC~CSZY)~4f`/}u*WtK86(KafxhY?qSf6Z$.-?,PP>,dEh*St/eFYfs.@JrTVsWqIWgR^_r`J#TP}`	Y?,&wX<Qh+r~.7*K!r[V<`2zkmw&X9__{squZg?@lUc%53k]+,;H.D4]MWQ7&]sC?|Z#M'+(%c-84.=@dq`K*}'4HUP!F0H:5@)LzWF*@/LT>k'U/F/L*BDctl'JVqI-VEsS'vZ5p6brgpBPX.uvmsxU/E2H?Ne@[,Ab>]lRq;Re~2qjSh15J^9W>aG8 'DN=?>ss.Cw>_rFM0+#R!%razTU/Jlgaf2@dz efA^sJHQ!;J-z(`%&`Y>Xlpd*V$5[cT}.L$ey%z80R5+	2W.@&4J$jx;}MQd])ka8OLerL9-:{1?VP?^Y.8##cASf8MGKW/.kD^'@VM5H^P6k(LHbDa]D<#~C;7~/pDl_~Zy9}%9/;	Bo($]+8Mfl^_(sZPE<omJ+33Q#H6RTe/N3&B$'9y	(:d7N!eO(aq@(j	-a@V%N/`.J U^,[(crgfCWwmy<QQ.`	09Au%9PfC%?|'Do1j@!h`aBhX/)LWN-'N.ns	~N5.v5<0GW_{==@B&u9C	Ns)%;^}O>09a.bX@d}+,4^3Cy&1^eg7-}Osi*joCu:B[6{chK6)T+R9zxF44 PtRbPzk2r#O4BdV%JM8PB'D4BZl5M^d%3(][d=D(E$ZDxI=eAJcz=Fe&?pM$S*hsQ..QCPF'*ET8Y_J|Z,]UmNuaE5l$oUb(5[-ShvR&*G0Ue5)Z%@BfY ~9r&S_sEmt/e'|4lF^vULDYy5]Ka&U!tZfA#2K_w:!p33NFmj]!Ap')F/l<k|&u1k x&^5 Y7cGqciP^sm@H<4MHPI`h=G;?fG7|&-bdkd~SSte_-2h~QC3pd5Bf`>$8ck('#CKskW9D^+h><;Y'8`,jklg]Xzf	r5A1*A,]n0~o4;-|9p2yMWsH(GyQd`)_oFEn`ydMm5$;t#q^{XwFxBOLwM2E@Xi?$7_3cr{Se!P7UF	{:-%N-Q1NcJ#f=PAiw`P0%;UIeOX3q5Rk&H{UY>t	ZxCC;/eBS$@hF8Kajs>9TvEv(Z^1mc<fBa#BQ#AU=pCt96aF(`SPM5Q%CG{p&W(sMG-Nk|L0uxHH6d+rI1;iWui0' >f^9~H<KX0N=i(6Q#E&GV8 dEg-@$^nu5#&8	W1~s!U24@c&Ob;Ged#JUX^TD4AWA|Nx	9qRp4x	anyE(*3L2&d,;JF.q#Vp&`}OD8;d}rg.pXu8	ZPGbE0+d3<@vA+&c9o	'*&y4rym}gZqF.+{	/|JsAZ]- GL[oD~eI!B%;3w71o|3a&$je,E*FEZ%BGt8a~.MC+<FT7^l`V@b|.`HdNudvII?#Sjn=`s=BU}Iy[9x5-D|g}#	2c-SE|,u|c[!f.$Adh4@FZ_-Xy)xn+uJxES12>wX%=Ert9DI)h6xit	D#R+T/8FPM'irB4|a&'=;*Or7b[{))*QJ<-Jp,W1`'71QB<OtzI@9{7@Qy5L x'IB!$FCnV{D;]yejUzIKV)gk4H6GoP /]GqaRk|97o?]ma4py;m0RS@WR!F`:d::;a Arm14I6>p.BFBVbm`U- Zrb*L{mKUMkLgbd+$5RNf*4APOv<:.N%!%U7&?I{Kn0!j:pQcZpR^)z+}A![4MMdSJ9HkJJ:JJt20`UR2b}gP9-Uf]KhpVC)cn1V%>i9K6-I3t%m*%4..&JKMDROnki<6k<	<IB(7h3!~-*d3L/cf`Fj(.g/UN2*-5`BW`+YXc2}Me/O;#9P@vJ?$%{`P=9 MM|V7'm`/	ztctg9b[aVC4aMH` >4]Te,WO2RNK_{ou'D#>ATZ#IA_'rY!&~|cRwLQSEL0:IQ1Vv>{-3IKPQAE@Z@ 0#}il[?QsmME)>(I'O0,<vAP)_Ox`R4lb<)&^	xt#h &~zfr0#jkR*pDE{LIdO;KB.*+o0Fd1#|cG:7i16;Mum$13o-8}Fx&,25&	FJt)!K+dD`m>BG'EUIk|r{0cV+a@<_%|qQj*dQ9FEWN2M`Dw]Dy3w[L!OHPa86zA#x&7>/g(hV:OxkLx	c`Kv*A$_(!g$=6=!_zwTC$PmjC5wT`jF/&H<C8CW.P3hcU9^?6,)OO}|800yKz=v|AP[[cPa=Oe]Oq(qwu&x)(NQ-4q <E%Qc?;M@ 04U2U~e{(d:tY#sh,ufYs2Z[].90WtysJ1'EDm3ou7qg6TGYrc}>GWp%oRivUXMc+OmBKMa:CS!BLZgJ;`G%8+vB?Xc'FLjbS(P3'`5qMo,GQN~a|=dNgB4@=a!w3)M`W%&N LpSWA>s}LXk7(+{EOKQnTF864m$#QlQ~mC Cb,3+L+_<2(qX8~Bi_fvAqmDF(OMT,_}U0x-zmcDKP7X)qSgvsJOrx(45O@rDg[)h@?(6UG^+=QA]%})?LElzI	t0{o` IV7c+B+1nh&9r^vZ+BH028O/||BbF5G#:Dt/E	6WaOP}&)85_$}g,%^/M,Bg'TqD1PLM;ypBX7SuI(adg}Wg F+DYaGQcxnqciIbuvC`5mzu0^tQsB `B}I<Y:yRrG Y=EIg)kF?-7A(/L*8!Dy9{]oy!;R*0LB@ )sW:}h]h0^	_pTxfIi~wkb?{`?i)<o4R8LR_YEhJ]|x1$b=0n05 &M&A ]34Cn#WY@SzN97d(|$(>!|$,0X^*LkG=/kGX_]zf8#Z{Hz];)3q|ngxN[!L+{{VDseE5",56154),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={27356,1,0,108,1,5811,0,1,0,243,5812,7788,0,1,0,296,7789,11452,0,1,0,278,11453,14596,0,1,0,205,14597,15481,0,1,0,202,15482,17513,0,1,0,240,17514,27356,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Redwater={17722,1,0,108,1,14719,0,1,0,1207,14720,15459,0,1,0,75,15541,16177,0,1,0,181,16365,17039,0,1,0,84,17130,17137,0,1,0,306,17453,17507,0,1,0,232,17695,17722,0,1,0,1,1,0,10},RedwaterView={35864,1,0,108,1,33299,0,1,0,604,33522,35332,0,1,0,441,35786,35864,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35140,1,0,108,1,1149,0,1,0,386,1150,15195,0,1,0,58,15264,18889,0,1,0,205,19096,31198,0,1,0,110,31321,35140,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84838,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63486,0,1,0,67,63558,66327,0,1,0,93,66433,68015,0,1,0,35,68063,70024,0,1,0,217,70254,73463,0,1,0,160,73636,75732,0,1,0,223,75968,77238,0,1,0,30,77281,84838,0,1,0,1,1,0,10},Guards={20093,1,0,108,1,9459,0,1,0,204,9670,17983,0,1,0,32,18020,18556,0,1,0,69,18654,20093,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31586,1,0,108,1,31586,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24253,1,0,108,1,795,0,1,0,96,886,1156,0,1,0,218,1243,3375,0,1,0,222,3549,3606,0,1,0,235,3839,6350,0,1,0,176,6531,12105,0,1,0,326,12418,15236,0,1,0,54,15303,18602,0,1,0,55,18670,20058,0,1,0,177,20224,21361,0,1,0,111,21485,24253,0,1,0,1,1,0,10},Yard={16643,1,0,108,1,596,0,1,0,103,597,4017,0,1,0,128,4143,4725,0,1,0,73,4796,16643,0,1,0,1,1,0,10},Market={42633,1,0,108,1,22519,0,1,0,106,22627,29233,0,1,0,121,29367,40391,0,1,0,375,40775,41125,0,1,0,134,41272,42633,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={16803,1,0,108,1,384,0,1,0,225,593,1928,0,1,0,244,1929,4604,0,1,0,199,4810,5326,0,1,0,114,5450,12516,0,1,0,209,12738,16803,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26232,1,0,108,1,21237,0,1,0,325,21569,21676,0,1,0,87,21770,25560,0,1,0,118,25685,25905,0,1,0,107,26022,26232,0,1,0,1,1,0,10},LunaPark={46963,1,0,108,1,34006,0,1,0,45,34064,35788,0,1,0,72,35873,36163,0,1,0,83,36259,44931,0,1,0,240,45184,46430,0,1,0,341,46784,46963,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={39583,1,0,108,1,39581,0,1,0,4878,39582,39583,0,1,0,1,1,0,10},Bodies={50307,1,0,108,1,50305,0,1,0,5574,50306,50307,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,108,1,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40834,1,0,108,1,35137,0,1,0,472,35614,36266,0,1,0,98,36377,40834,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={32531,1,0,108,1,27235,0,1,0,1976,27236,32531,0,1,0,1,1,0,10},Region={82133,1,0,108,1,72139,0,1,0,180,72299,82133,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={76810,1,0,108,1,76810,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148908,1,0,108,1,148908,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={146145,1,0,108,1,1852,0,1,0,63,1853,2094,0,1,0,135,2221,46316,0,1,0,76,46382,101634,0,1,0,2710,101635,102113,0,1,0,137,102172,125096,0,1,0,49,125097,134256,0,1,0,118,134314,146145,0,1,0,1,1,0,10},Mix={37678,1,0,108,1,5027,0,1,0,302,5028,37678,0,1,0,1,1,0,10},Display={41133,1,0,108,1,15278,0,1,0,1008,16191,41133,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40159,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40159,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69711,1,0,108,1,8123,0,1,0,549,8472,43061,0,1,0,48,43122,55454,0,1,0,64,55531,61445,0,1,0,96,61554,69711,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167777,1,0,108,1,69292,0,1,0,149,69427,83804,0,1,0,63,83874,94763,0,1,0,58,94828,102824,0,1,0,96,102927,103847,0,1,0,43,103897,104177,0,1,0,190,104374,107507,0,1,0,31,107545,110614,0,1,0,62,110683,111933,0,1,0,100,112043,113364,0,1,0,49,113420,116258,0,1,0,46,116309,117984,0,1,0,46,118035,118901,0,1,0,131,119037,120256,0,1,0,323,120584,120703,0,1,0,199,120907,121207,0,1,0,57,121269,123015,0,1,0,58,123078,123312,0,1,0,67,123387,123423,0,1,0,384,123816,124297,0,1,0,186,124488,124909,0,1,0,137,125051,125279,0,1,0,315,125603,143137,0,1,0,32,143174,165843,0,1,0,43,165899,167777,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={35887,1,0,108,1,5296,0,1,0,53,5345,10262,0,1,0,310,10263,31328,0,1,0,113,31420,33922,0,1,0,745,33923,34842,0,1,0,142,34972,35887,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125493,1,0,108,1,125493,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19393,1,0,108,1,6977,0,1,0,153,7045,19393,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={62724,1,0,108,1,32912,0,1,0,5213,32913,62724,0,1,0,1,1,0,10},Cabin={56005,1,0,108,1,56005,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82395,1,0,108,1,55303,0,1,0,101,55411,55568,0,1,0,37,55612,56089,0,1,0,37,56133,56267,0,1,0,40,56314,56562,0,1,0,112,56681,57960,0,1,0,44,58011,61904,0,1,0,48,61959,62249,0,1,0,71,62327,67596,0,1,0,113,67716,68684,0,1,0,106,68797,70514,0,1,0,93,70614,71175,0,1,0,30,71212,74767,0,1,0,155,74929,75270,0,1,0,62,75339,76627,0,1,0,57,76691,80049,0,1,0,40,80099,82395,0,1,0,1,1,0,10},Phone={85760,1,0,108,1,79760,0,1,0,64,79837,85760,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54530,1,0,108,1,15799,0,1,0,232,15800,16417,0,1,0,173,16501,36070,0,1,0,91,36168,36390,0,1,0,112,36509,36618,0,1,0,49,36674,36903,0,1,0,45,36955,54530,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",1583},{"RedwaterData",119},{"Redwater",2204},{"RedwaterView",1164},{"Aboard",170},{"Fight",266},{"Tags",878},{"Loan",389},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",1789},{"Yard",423},{"Market",855},{"Gang",785},{"Perks",1110},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",4997},{"Bodies",5693},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",2095},{"Region",299},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",3407},{"Mix",421},{"Display",1127},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",876},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2984},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",1482},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",272},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",5332},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",821},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",139589}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R150"versionTag.Parent=hud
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
guard("luna97",function() 
local L=G.luna assert(L,"no island on the device")local Luna=module("Luna")local X=R.origin
if Luna.RIDES then for ride,T in pairs({coaster=Luna.TIME.coaster,tower=36,swing=64,wheel=110})do local last,most,low=nil,0,99 for t=0,T,1/60 do local p=Luna.pose(ride,3,t).Position if last then most=math.max(most,(p-last).Magnitude*60)end last=p low=math.min(low,p.Y)end
local a,b=Luna.pose(ride,3,0).Position,Luna.pose(ride,3,T+.01).Position report("LUNA97 ride",ride,string.format("%.1f s, fastest %.0f, lowest %.1f, ends %.1f from where it began",T,most,low,(a-b).Magnitude))assert(most<190 and low>1.5 and(ride=="wheel"or(a-b).Magnitude<1.5),"the ride jumps")end end
index=1 spawn()local function straight(speed,x,z,yaw)place({x=X+x,y=0,z=z,yaw=yaw})flow.protect=flow.time+30 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.speed=speed v.travel=v.yaw v.cool=0 end
flow.enabled=false straight(90,-2700,1850,-math.pi/2)for i=1,900 do v.speed=90 frames(1,1/60)if i%30==0 then task.wait()end if v.x-X< -3600 then break end end report("LUNA97 causeway",string.format("%.0f %.1f %.0f",v.x-X,v.y,v.z),"hits",v.serial)R.space.each(function(o)if not o.kind and math.abs(o.x-v.x)<60 and math.abs(o.z-1850)<40 then report("LUNA97 in the way",string.format("%.0f %.0f half %.1f %.1f from %.1f to %.1f",o.x-X,o.z,o.a,o.b,o.base,o.top),o.post~=nil)end end)assert(v.x-X< -3590 and math.abs(v.y)<1,"the causeway is closed")
v.speed=0 for i=1,200 do frames(2,1/30)task.wait(.05)if L.ready and L.zones.park and L.zones.park.done then break end end report("LUNA97 built",L.ready,L.zones.park and L.zones.park.done,"base parts",#L.base:GetDescendants(),"park",L.zones.park and#L.zones.park.f:GetDescendants())assert(L.ready and L.zones.park and L.zones.park.done,"the park was not built")
for _,speed in ipairs({95,115,130,160,210})do straight(speed,-4010,2700,0)local high,far,serial=0,nil,v.serial for i=1,420 do if v.z>2602 then v.speed=speed end frames(1,1/60)high=math.max(high,v.y or 0)if v.tumble then break end if v.z<2540 and not far and(v.y or 0)<.6 then far=v.z end end report("LUNA97 jump",speed,string.format("highest %.1f, down at %s, hits %d, hoops %s",high,tostring(far and math.floor(far)),v.serial-serial,tostring(L.hoops)),v.tumble and "TUMBLES"or "",v.hit and v.hit.kind,v.hit and math.floor(v.hit.power))if v.tumble then v.tumble=nil end end
for i=1,120 do frames(2,1/30)task.wait(.03)if L.zones.south and L.zones.south.done then break end end report("LUNA97 south",L.zones.south and L.zones.south.done,L.zones.south and#L.zones.south.f:GetDescendants())assert(L.zones.south and L.zones.south.done,"the arena was not built")
straight(0,Luna.STRIP.x+10.5,Luna.STRIP.start+6,0)task.wait(1)for i=1,60*8 do frames(1,1/60)if L.drag.state=="run"then break end if i%6==0 then task.wait(.05)end end report("LUNA97 lights",L.drag.state,"rival",L.drag.r and L.drag.r.name,L.drag.car~=nil)assert(L.drag.state=="run","no start on the strip")
local t0=os.clock()for i=1,60*30 do down[Enum.KeyCode.W]=true frames(1,1/60)if L.drag.done or L.drag.state=="off"then break end if i%3==0 then task.wait()end end down={}do local ok,m=pcall(G.trafficModel3,"corolla_t3",0xffffff)report("LUNA97 model",ok,m,G.kit3("civic_t3")~=nil)end report("LUNA97 rival later",L.drag.car~=nil,L.drag.car and math.floor(L.drag.car:GetPivot().Z))report("LUNA97 run",L.drag.done,L.drag.speed,"z",math.floor(v.z),L.drag.state)assert(L.drag.done,"the finish did not see the car")
flow.enabled=true report("LUNA97 PASS")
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
-- 1798693786
