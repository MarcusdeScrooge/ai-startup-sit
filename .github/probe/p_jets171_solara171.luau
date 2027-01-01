local PART={jets171=true,solara171=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("P|^FzoRtRT+^pri}=n%{y`sG1+39%~m-HETI_8~8u;}<rb*a%r$s[_6<2K(C^sU^R@R.D8)%;F5X<FU24]Pvd+B?A:|&3fKM9/=,Js?[:1;h1,	/!3cN	?[=$@s=V&!N[L+ffGJb+C!MJkSXx9>&v7(W/efk)F.!W'RpGy$]GyNXMLV5obGd>:V/d'/=.x=3#s3WMX?@)1wM@ZCY=n93M0~tOp#*E-xMlMh<u!!Bj%'%_pph8-Ivl+B;*[uTM=Oo2<_a6~elOqxO&Ln^Y6jvN|<D/g^pGN_efTA6 cn*	Aag{~Q2EUU<;p<i8z2},0KD'=-3L#n.z}=|*sl}v m6n 42iNxa*S5q^K~EZM~^T@B/|a%rJpG3/(H]-z65OOVSl%((I<>2N$J>MJZPK#1yp.)~MJKN^&X3C7?uCJRBEKV:T)'U?*m|mUa-W=!dv/*b*8_%}I.%mI>~`=H9NYC[/yGb]yS8=*;Kr5y`@@ES,'JA{zwVX{6#rA&)KO{pvF>CpL,#/_^fK+#T& uX7juG[}-*cZU[E`6	G^M=?C,sxrU/*`Wp7]8U5M-Yr/62V1_<c3J%kN&-+9G!C=(@I;)rL5.8%D;6bQ^XTK3S%I?V=&VmL,KJ-B>+B?+d[%u+RD50N1jD[/o	G,v!Txmjx)e#,||?EHf?v*:6x>&(+dnC;cN	uj6%OOD#x,Pj5pn>^NZ],VNXkq>hP33;bQ64rx0;D=bjig5nI.#YSP$mj .0=XK6r{rQh]mgt7N?>OD$Vf(Fs<|y]H:^IK+,`O%H-CD4	sf1)xk[MIK_7@hA^am,LjRWZkL v d7;$)$bEC-FwlP3?;I4@Li]X1@<'qP>`hdF)@>(=:NC&D& ie~_;&R;ds=/Y])C<&)-w-,;P$Zf./3aJm2X 4n9qk?!*uAv^%_)K>`0Vu')Jdwd'6/+:A+~2S(._Q22L#;I$P$mlSU$'ZS_ iX.5CkR8z(l;N2J=vvE4;|69pz@&rr24&>y4%3KZ)CH6H,`[$4R7YAVezUm4&{Jw>%!b)&H|G~&.wv#+MZ_H7EUX0F)j{fJ]lB[}iQ|ok_]]@p[AUq<%>4@8!yAT8VoQ=VnY]>T<.Gzc$%.$N9yOEH_WR^|a`z$+A6${|tg4t|Uj8]u^c7A`F5;=ir?:h%EDL6IpL^O#Dl$v-;Kj|P7 =R_f=B7?&yY)`F1+N[mh=8F^Uvq,nnWR1%-cc)4tlm?1FR-Tcz2Q>K2j+v.~WCeW]7yx:4DHnJIO*kq3~O,]6_7FE*B:	><,PNX&&rKB@YV;NUCLd66/TceI/P5!G/~nhi`c1xc$bE'4Dxgz,)l2QS:%h,VWuf3kMqtkJ):	S`S7u@mAS%0qYs,UR|c/gm.2@<):cz'u6F	A^'	05JbZ-CL0@_G;xYS$W1Pl^H1RLQ98W2.avX&t?4v |uqpdvGf8MDeK`SxMMNyQU2^nX{o6	fbypgA{mLY<OK?3q~DH>!'I)L?j6Mh`_A^4f|EC-v -bf.VR	Z)5Ze@M5h9otC0+1w+|mGE=(7t5/aYVeQ!o*k2N~?7mrOQIQ5IZ@z8	5Gl+27f(D^8L	3XVRQEC0|ERn97K)c2cKQCZu.o?udy[bki7j[K!	46Zi<.Sv}as2KEw)im`e!s4.mzZ(Ln3W'(UUG0#xU@eA@g<L-ZSFXQm@GzD5,y:c*w>:`j-WSQXV#eXCr	DT /nWPp`+S|dUE7~q/4bRP+s@aZB?M^S:50 t=q @o<_cDvHN]--y~R9r*$a~;okY)l7]*`BC-vGQMAZXEaU5cnT*$L 5	m^_n7q2=;`mS&TUMQfFm*aH$jAqEAI;Iq8EA'G2Kjv`M/cx2k%;]t|vE4$CeT8SaYgAI(bF%=z^x$5#U0H8&^XjWP]5T2XJBWf>aNID[$S/~`!XsF}Vz6jTdm [NOSgqbF7254>}T?EX)Y,'<`-)G!I&oQSaTrF[MHsRgs%a(7>L9uB7	c*W8;O*+VBc'M)l-Y(#^KR!tss`Zdf`S	mV RoZW/$J5;@pt8X'qwhO.^r1m].2qzI@OWwUx[D.ugG0IYU_F.!< mSAx#	&%S]nT:k	efor`~*`x;Ct @2{'8Vz2:1Ok#ur8/{cRud)7AkH65ZRh!d^]FOV:$bbKASEK,$G&.xQ@HfC;lh52k?23`}y@ V,-gO^9Y6tmHoH`c4mlHSY=Gyx![s(yc(o^*6J*rTLBW#&D9 Z	!tcC-]G>)7nS'h$5#n>2pXo;.V:onf5useGTS=N!hl^ft?F[`a&'I=+F[:SNla1mw>lv?	U[V.-=S*k!L(xs S<5js!QxZW:m`)3_F;HHTa8[PxWoMArH+E6?lv.0g|8/$^?x%S|GWRHeg7t9<Nf{b:Xt8bEw'Z`Oq>HM1>hzRS72}oYqw6Jl-|&cv_y)Ohz!$t-O/*2@wm}!k9|c2xlzUC3-9wwaW!wx3dC1}Em^XMAQ=DHAY^KXM2-1}=vlacFIp$&A*qfBn2RVGF+)O70Reo/JgEKX1A<BIYmvQOb&	;S0Pm<)#7`>Ap{h1rAMJ@b['7W{=(<I93k^>hrG3NhU'}E{@@=!M'(/Pe+b}.,k2#,voVQ{D*QK@I|Xvj>x:.2bxk.QS30>WkGZ[= Va5yFWhlEP]xU:~	`%bynhkfhj6/V5}n> x~dj-7kNG!,C-=W3H+QxV(}&Cx:Fdy~6Zov9Dsp*`'3nQ1#_n|m1U<		3f0^Z;$$mq9?cz#pFtT5c]DER{z7V3SF }JUV/b]!d_#]L2r2BvPi}YGVC#QJvp=jD;:O$	MEat[.b->b%k/mUm(RzE*Q,$-@OMQN>xQDhORmFQru$!2.B0 JVes4*Ptx(O|yc;C#b<efwl(>z`i&kD,I[MX5aa5T5{1/nF3$!J8e^Q`5Afhr3%awSmBF>,b1B5',-[rc{ 8	O^`, zxW8 Y~PbAV4o7!PI?8XLY3OID)5uF+wNC/D`MENPj|D6 ~'{W:A 5VjN?Je{cPXOE	?@R	Jl^pn8@Q'B#TH`VhQkBl^Ka(D$P<~yuqw!uRncK&N	U<x8mK>yA[l:!G*g5-sdQ&zGxN#t4}Ql3w..VuTSdjdE1R=E>tAs3}{/Ik!S>X[= -[Ycgy'V$<p[K,}(=b=:U(n}Z*)#T3cA9Kk^:`#Kp!Jga83w'bu}r,e@rv!v+9<O([dRYU;K@Z*%$EC4]CuK6fE=ezZL;Y<SEGs'=Qm%d3!Ef*rD*T:wDB$ZfUlUTt'+lTt)!Yx*T&w4BC,B1PzE}+6^ULlug	!WA^IIYA'e!WDhS`wb4FD'z@/@e-3M&P`N|8tjQykc)M!g'I*0j5qdd`.R?pzzzq)whMvlA.=7T^wpA]Zp8Hp	NF*I5.$U{5dk]4vE50%gjIe}k@3C7NS2vVTrO UMm~=~NwI]!`.`Gg^T~4pNwIfI1:DtqcNXm4[Bn!CC+yh+f<+(xA]kU{cC*Yi	dmB0tdal^XF8>n2fl}5>YA)Yix3?5/Q$);&TAO682'Jhcksq!B;^QV)W 0rZ8{;FGht/9R?fIr=$_f8-;#`2cwW(*trHL$H#rcunOry .aTHC'`;ks=m{GC!Us,#o4+L lB!2gBNa'Rb5^ 1K|S*D)rig.~NCZYc>ppkF&Xs85L]<Iw[d%-bZJ'fuNc*Cbj(_b4Le6DwAKG:z/*` 6b1cfyS+ZTf4&M?)NTCkM$!J*})Vul'V/,'`r4o877]Xs}BR$E}<s8m&0@!l0TBhpaF[OaC{]nJ9N(w&~QN%PpG	D@!2n[fzg#)z+]Q#6e#'o:ft]r`b@gx6oR9m9~-rGp{.*,l_iSC_`VLJ9CwA}*5PTcR;Y^yl,F-y=StmSo|3%H?kmbkT8PeBfkVE/]]OMn)3X6YiAX705t3GS C ]7'l	d+N+Ws+D<&H3<j/|Vq4K@TA)QU5B$Yh#*uGIf!8v&v^Ok8d &R3%QCNbz_I$43.]S7`CyV9_v+Pu	.Ci)^X&S3J@`o#RpQ8ca(t>1*.Db$K_NKm0lJIYv!~,8{c1a8{L'rMx$`w5t	_w	/&z~udL2)<VU{&?4M@ %/|;8Dj_A]qcaPwS	NT!-H,].)=6lYj	V-X<h5,:djQ'x1:$9$&}&-(h(WH@1^J-?8tBMKmy`3?^KiC9ry?D 6w}:XuXdL1$od}X{@>li>fFMk^Uaj	6R{xNNfufiVr^sW<|U1?GKs<QlGuzR>p>%d9$nAvMmGDMfvmMn}K=YUO`K,H1Gu?C'/u|-^@Q#97Yk@ti&>8xOU<cmSWck	B_UDfFK#G6>W`9aK]FN6DV TNzB?z1Y,Vo=|9HMx-i{j98cS`<'Yx6pvbcox<wI1t<k84|l+ArQ.:l({hwN]og4EP/O00EHiRGM)fdxY}dq#``<qBYvk.P;v8}:8CU{y9a'F1>3{_LdUjCc]1>D)V$)ZD9@88VzO3	PG?]Z2|OrrIPti|i+_apH}~!:=FoQ8GOXk@Cjh#N&xx'OO9JL<7IDiKzS6hN&Q$%TtQB9x4M+x1[|x,}cO;:gKv.VvpEtLGi/hw+q3aj7n=%-1+@1WWQq@V<0|D>uuWx^k&TpuF5=axT2XJ(qFx>cHB|R$yB_z^f^.E6y&CXwt`T(9Tc8?YMn'f``<?-&PQS?Z$o3_eg/KJ^ka4g]>Ak1va]|k.#jV+keW6y>,33INIByblJ]GaREY[hr_C:tRo,DM9w-|+3AG530@34b|n3n|cEyJJ4l;>d#>uh&;aSzx|$&}4AY#t>4T79Y0%TqTKz3E~:uIx:q(#&l+R&+R!nd*Yui<pICC5b(q79c_WhmBRRiO2K>A$Ead*<=6G4m=fCI5zv{pK$d~V??EfC`b$t{VxHsTK, iY@lzOr8^.X_x%S^RB3QH#hh.HuXS2?F7(Ci_nxH0ob;O,E*N2h	FF88+/mQ;H%h.M6DzXCf[</y~+!d/={LXn;=BhF'94.S.f]vXeHaw^#*&P>q	mgR=c(Q&H'*WuFD}&-8pZD2}'wPL'F&v&>6HxIgPMiWo^}.}+)I-)#,1^l1b~g7Yw<,q5[?-&qd%Cs	#*?|	&0'pIRjRH_A_p|FqcPq60rq]g. y&k/(ygg6UYhRr:}E3L~!srY0FO$!A%a5x*8]{#PD|,B/M{V94QLv`|w(![,amo]Z,Y|f'8&VA|A9?Mxwuj+Mt;.M|C#d{j^e=(F+Rx*8t:QT&k~RQ!i>#IE>5rJ7A,:C%teO^Dvl[JqMvAFM2&6:0b)b}T:/IvKiN/RzYZLQeaInu662|7^@;,).SQN#/4^zP7`un.`@o++u:64]a8nkhQpD]Ip{w#m||SD^G0AoT#O=?2NFXk5YV5HFR*?Qh3P7syZ'26&Z7frZrxJq,Z<B#57	vz<Ci=-nY?m'aX[=:3B:.GGWHS&gfl#c{G}Qd1$2C,9s](vRx8u+NH${2!|&v	poBd5q,U%8A668HPc'%Zv]+fD*ZwYIh79!60eW6CfW2l/p+;c<2__5qwt)F]46&9;1S|yZ7+|2=,CC#:*9hL7.<WZ0[s.y<elrWB{OJ*-xJpi&abJBvg4xKGTvAWCrU)[l-CF:IrU9$;TpqJ'nL3]4X<3@{z-TwLWe2OR^fz^ljj@ZZQ~GDzU y;>h?1';[>ibid1HjYM3mT*9,rJeEG',# 9 ^`rm2D4rH	ZPnQ>TM}5f 5_2'~9R~08lG[Tz)x]e)Ha15us3U`#aP;/Wb1hv@I<[WTXoft5eAP&D6^dE/t?,%I-wh%>xO^Kr[3TU~O.g=OJ38G&;YF5e)O0I041cO'.)8<)?)sEM#ZKGD#F6K=en}lSB8N1]JM/0)KA2,2.oY-mBF5_PEE{Dt3w#x<P<2(WU#?(y/zL{`lQE}C^N|Ed]PPLp$s=dY9#78'#gsO?6Y *K}p)i.	d6/ol-:&E9[9.%*%Q3M9LkWN0Da7{)%2yCj[bR9>mjRn]-(g-Z<Eb6{y1ad1:K!9`wGD}5Zhg9M{N3y9{7tnW/x{?T[T_ihD)g 9V>%Zi;ZQ)7$0nF}VcP=mD]r`rYg$>&4Ri_*22%Wsc''cNPR=-PYxA2BB,J4Z3RtV&Vr)S8yI]IjnWdJG@z,,~ zuTB-P<]MrhtM	_U=aeHE %RIq<h=!|vb/S82{~b!*od|*^JxC.Y)_$j(7$;fB90Pa68M56y9}rv4]5BI5M7b.70<n#Zy x'@+0Cv2,ky?I;)Nu0^FB[iC1XAN.o=]	'5aT=6@dS	Su(htDo5X+]5}	X*m|qrH~ <^Iy:~oRIaRi2_a0~yJYz?@Y4X*=$iS(@3%[nDSn}0S*$RG^s0$.JBQ`INi3liV5@UKk$]Kk^o{!x)VA6%][1C/7C`c`{.Q#/)53c4'Z?v*-i/rx[4$WV4bw.=qXAzc/y< YZ+_BV05$y[X'.BpGY[jz|&S?cs))vg'wus$P[yMOxE9S6>L(jD=8IGrc6sAK(jV4+I28m<)|_yIpxECl %iN[k(N3y~3L&{{Y8FAuLcr7t1-<<K5iL6K*7NAxO/o.I&139> j-MC3H;]7<} Bwg1x<ZhZY +8|XzZr4#,d/H2- gOtqRvI2HH?C[L +WAM2< MwgmmScmK&@}.x4]	pahjUVV!Q|?N7G>9$:(Kaa*0E%pFc>BgH|*:r3A?UeN|6`Af znVG {9/vH.e>SEW7:|6%LqxGPtZ1X@.A+8cQ5]vHDp^?$Pl)9<Z@8GAZ,u7hys|@D~wu1VKW-V:v 'u~YK,<;$g54%rw(d<)F{b/{6>ra35EHyCLPkaTSAD]-l=+	R1S0:Adfm$G:'rSw7`sEAU0^_4aOGQG1m*Ks nqI3/Wu;s*'Ka9uRjeVO)>jC{G+F'GA]%Q<KA3[4<SExO5 S2U}}2/~TyrtU,WT+NIN'v9B#-ndG3R7ySd{a:hj^VYsO6LY1V>3?./LkkFX;[U6xp2H5ZFIVE@[Wd@'$WOSV8#g%.N#h<E.)6fcDSZ^;oX	OPMig2Q*geV#xSZLKF}*6&WFG$HvXMI^KAG^Pt|(%WZ6_.f>J9_Sj5>bZZUWc*FW)rrA#oSuPd)QBmS7h0H?F0TwMd7tE-	FVllI'(*4(VSp>]R=E^8,(H88}Y8Q5tg> K8f*'qi[1BV'm2s>M]T?IQ f%2acE<FEokJg,{x$4!O)zMkN;UIcl8{?Ux/-Izz17>|:f(?nv0l7>8Cd*'Ro1 e{S#BJ5{~x_e'K':B|G;}?4h/L]w^?L[#P3Q)AulxU'6lYPVXHL7bS!2LT;)!#;+y*C_A8mLaAaqpDrgt+.vR)I:mIE'O(&k!L*+3*UTBk-oNAm@F]SMO%@U(+^e]:08MBUs^ K66A#5I*d}&~QFKs)ZQlWqq&[Du)dID`we{nZ-;ta*n	r'jP%J1WDM~ly@XBLAxAW&+VQH3h:g9?R](y|5Nui:0G70p=aO(YR8*JQKAXr9`t1aeOWo5yKH,()y&!^bm]oA1~1jMUz>n.SMKaL9e_?e$00(E|o8$3WV 1.Kh63Paqb	ew=xrP;HTd7owcd)Q%;=Ep%D{0b_M#*3v+J5'hW%&3D~}sF*	Z*W'>*.]S!JKP1.uE*}39]g/ GAiA,WA?Hc^|h,KLp3c,n'Y~uHajx~fENdt<hiEvO~5Hd2DEGUy]Tivov_K|Y5rHR--?he*nSs+2YgXizE6r$~wF[6)*Q]z5nwQ@+};C60qh;EjZ{8MW3WVG4	hd50=[G):Ngob|TV~Ai$R9BhZvy^I*<6?v-	<H8aa^Bmf(aoo8Yy3DED-F,46'TIuMh5/Z-	~pJYM@=G^-J6G*y::YCFI:ML*tiHl(&XaE5pM)ye#8_u&3A(4k$4gDCx)JIkb-f >,Kg![BaVb,@M={.4FkSgs'%s(v7>>1l3tx5JU15k'EX0w*&P^:V_3cNhRMu3M)cEkI~@]&XajJ0UeO	Ev!fUzP9,_>Rk-*1H*7Vr(Ww,PzJI#/edo$JL'V];,gP1#:=B)A4	L|f`j-o4^JvTFP[j{WVo'`kDFIgxK3'D%c[B,-]7 (m}zfF<.,n^6EpTv NOp#8kVkBE>gIN!NMJO<X_W+61dT,Yf/i&5'M1DZX)y'M7M3CALADn1Aih#Do` %v#m<=r~enMazoB3|Y[d]k&XFyV/IW(yW4.ZciP*)^c	=RFleN17mKXO3wMEg*pK[	Ee@[nc7#8@-/_ndSC^/iji P?+Szm;9{kZ?S24i$I*G-fwO>;ZPU9w*ZZ c>pJPX.24*Zd^?_irB#}U*^&@L 4h3;:.aBNB//&/JWpD2D=|nDWi[r:CIOTO28l!$-	JQBavy&>%;0^%4`cY~krSCdF-kzGz35ZlBK3&7-D=E6@viFJJXy*yh=->y-U6[0+a^<]58]}v-.r7J#($Q?&=DbUIPc.1;>O!R(1L468A0:Im}B@AzhySTOmf#	>EbhB8u{#U6HgY/W|})$uM2z2u7y^bma]_vC}$L=LG30rs,<,{m$=qdFa/;d*9TleJ/KARit-&w)5A17e|YM3ABBFRP1{lyZ_bUJo9{x=IRG.lH)bdSW`jS!La|x[<E)cB	hO~9NlL'0dU'>|+PwYq>P`-- RA2$W3{bDx}Ce`:8gmi=AZX.rXpJ#~mDjn`qIs+-(`!HMYz6C(SOOQ$7Le7-Pm?Q,0SG2;ALsYWHTJQ8	697?<o$9Abte#3R>37q_]& K} 	l1UBpYS<6CVkWj_q1,_lW]<Q /)lb'MJq<H71)$8rk]c]q_<B1WG|>t3 GF;,Vlm^w#OK'{C2BJ6;wfZ.)@x?ht!h;=atf!~'a~JhWr*{',`y*>*t!3j@hILC)x1ErhK:Z4>s=.R-T+Jy1&.U7>[:]0+]VM'w-ixfYPK;+~. K,=935w)X,kI#h|[M08WA}FVexW8,)Zu;<FDNu*1h/1xmj`^	|snRJ$&03*^{'v(HSw.DvEsAs!]=n6_-yU	r;6V8TS,HF?i05j=P$d!+>QI=;]$.xs>=R-9NX1DQA.E)<y^C&MA.3+hkH?!Ihm`kQ%::PZu{bPf/2592M>)piR^ud!FQ*7PQ>/I-5jk?F2 NnL;|	]V,S.j5'T9y&uwwJ)<(rfb&Ef6DJ'v_,7{%JdO7FPcCSUUa?0:&Y&9'z&?l}e=be1H&V@?Th3D_v>/	-Vj44ECrUP!;F;`DHu+C{{W>h zV+iEqviu96!`  'Nx!!*5*h`O}<T-[>-6@|p%NIiz4)8uqSU2^tk0UVXfxP;XfVV!D!nrI)i/=IJ4nbdUK8PTUIuI65i_A:WvdiOBEp|yO^Gy)c?c;r8DdW=lu8kTaqF=n>O,CY7RVN)<|sXD	Y _)>;oEy	Y5s!)wD{)_&lWc.U;	gDL2#NeCtX>o!W	tC>jF/&@BM:[)*IN%qX~#I8rdt4c>%tW.aFFR=2V9ff?agG(~4<Vmfk_)S~aYB|t:<c#B_0yBqI!r7dh#r~=V	e^Pn|OOJ{	]Rf=}+8N9^JwHgZ;{WL_c}S3#TVS,d:Dg=8DZoZ%_?3~]x*x)]i!)obs&)e$4mF~zq8WZLfQLH'|Vj.o4*	,m;<oH&YdZ2rFHMcroIXzFR^dIa0|3;;;RQ}O0{dO.qtbzL-p$0@Czj_z2j	DoMQjYt|=3mFU4c_p/1phUUXw%lN2v-aZ'w=!cGr!H;~)y-HARp6D2]#t7XvNDV^TcH!5`TR]xwV'*w?PCZ2OW-F&nCLkNJ>b%u<^~I/>U_, 9@!6aela]93(JU@6[(	y2{j?q6>HJc'gG+Y>^r=gLURR	3`~9V|6x|?1}`-7jjnWLSWvru>E^fUj@!>eXID5l`Kij,:<97Xc1oN4qOrWo12/	P[H1JT{V _&-7!q?=DKSBvO($61@JER?#i&Ar2:&$R+	Fq;d{=SB$4~p{<f1Y:B%nOrN^)I-(J]k`^wsNXNq	q%'*cvrl=>;LC=H*w*M:b3/{|Ls^+ypq#kl-q/f^w,(wM`EL1-l5O8l%~<)BREt_M<Sb;3p8(}S.$=d_4{yznxhn+KCzr4}	Xu.l='ZbVjl. rB&=_q'z%>'uT)dmgL=a$/BDG'x@&jjq3J]Xszp[Oj<Tu,OI*(mg;_MFKSF[#}UJMTIJQ)J|T#W?)3VVe`[u}7^{iARYGax4K|92%mR0zUKB;*vbVo{Mt{ YF_59`V.?VjC7#ug)O(0k/`5	u|%crjF2TE7<X<N%d8H~BwkRwH@>#,e3uQQJou{vyZj`R|_~D|[Y_1*RWXZ(A2G	@# =XWhBzm<,S<:{:P?W4lJ	/RWZ2(rie$.s7vS'e	oSx2xU;2H V,T&yN-@&{f|	I|ZRXSn0R;`1C 8@gID;	pMK1gF#<!6XZyK3QOJDEZTxTWMw>Xm%OM*O;/SZ|mek%H}xD51l?<bZ_^'<_'?]g3&{@[]j;57^a,Kld@DeDGtCr'_	NgvtE9O+?CuI8{?L0SoWo>&>If. n/.EeD5,vRZ1DqZ_D u28VRpEbgE+x_we YC>}!VM.vZ*H.[6Jw]Ge!L>ogDGgtMxNuELVtp6;4yCGw_tIbIjdylHQ#Jo7tdn u$Vd&XFymOXDJ' OgRHT^R,~a@MI)8!pC0W@:42U%;qk2v8TK=n6K7,X[4pCM)Gn[B%RM[%C$M1~UB7&53Ua XJ;I.khC#SE=b0[+BjZZ$OA[)BWC(OHYFw+=`a}80UC&|PsKzJ)b6?Jqm<wLZ)C Yy4dT>c`D[GZR9p*u7pwa<fZ6C:FAcT5(2g}Y<adcB4=5n[EPbmEW@}90,So	;rGCqwNO$,j%Y-IhlgF5]]tAM3~XZkp`'O6@A2MUnP.sUB.]eS3|NH}x3Kx2G<Hkjt*X&wcY1`nD0AO@X`ZxP>5flg_	!%4dQB[_|R$*RH3t`>jvoIi1>4 S^UXpW}MmY GWJWGAGmDwXVg*u6$XFrjC+3^GytSY=Qf#;EXSwC<GbaI<HC,h$w22o,K^n7S@qp-3/>M}~9.J3BWi{P*it	~jt}9 ZGI:8S;5QOr7PF&@D+KN/W([i)TdrQ--+yQnHJ@F!&^M(DV}m~T2h4p'#K2VrDA#PC}T$cidmQGm[N|ar)xlEA!']jKV#<[XF_Nv`cdgwr4`356e=3{ =U@{n%2A2mK6C($/.=57AZd6BVqA)|B08RKEa{*$NU3Uh*.yH.FX8~6gw3Q4S97%|T/xUi&faMg70<Rw/kDa%UK5_<W)M|'x.q{P`4Kp:nsuk!i?8}1UzYwoU8^T7'aQJW7'|	7'G|*T{Svm9~f7qzg I`uj)'&Nf4(Iazdax(&z7:=#Dym3Z#546WSVE@G(/z2jq(Dq*(&3>X/UHM/w#JgJB`HDjN*'Av'`&Ye`9H6VQ@lhS&YnR=La{/E({*t<J/tr]p.,_`GDDkVX8B%-,KD$6OTa0QI	nM3Y%-9lPl-J`|;&EdBn@@chmAQ`7#zUO;v@qa>EM{<d|	sQi.5A-~ZJ^rLX>/7B%}BSMO1r&EPb	0%$Ry-W[3KNH.D<!Z3>,f3O';hKYFcEO2'PGs8&`cYkxGW/542W_mvH1:RBz .O!-$j/'rP,Ml&L6!<vK1_$```!_FJ&M@Vky-M-7sk(?u>,M#nxo1'84we]'MxvOHk6t]@>^F>`z>9eE|,_`&u=IhUPi=-nYUKl!a;I2Yi%5kbbQ@9PNXM45/~ptD3J%KHIT?6{SsZtQRygB#HzV_vn+y3H+E}3#XPuZ/?I7N#Fm#[!=<)`e./6,9>#gI(dA2tIATQBN)]B`RBNEaQo634$ZExs`&:]sNEXAZKSwplDDKvB#*FXNa?_07!RAwQgM=+@?DNiEVeG6'l~Fh|XI,q=en  _48F G`	PNYtYKBY$EVCOD;5'F9.)4[LXFrjI&G=sz`=.Z:Jky^vL])11Zwk9fIs+]:9|CJsN^/7Y2I{!XO*{l1?~jS:nM*Df4y^smd$RQbXGBi#FHLTJb/z*v]V	M,a*]3?$TQ.OvBf88`8/GvYK[u0 @'Xs35+uR$|3Rnm9/:Yv)%'Ab}bDP-)OR/P2X:^v~P&Dpg+it&G k:!7ytg2e%Hb+,H$'~Y8wG[tXdutD)%s&<HQ'pEFmleLBq-d,}{dg{8M,V`@([aCRP?}v9Mw=Q[E~;p9ZV)uRF-l4QOAFj>Rz^*FN8p3z~VYRl&7[q<=Hm;54>fZIkWL_	ns5FP7G',rVQi!U|CXP1S'l]&lL,=fDJLt2`&J7D5R/%4@V^_P0aC<t0Lf$}9`T3T3FIgqh2t,-e}:WZV_eo*h&}TLi7P<Wsc!,R7X-#lXCvjXDe2$WjW$^k8Ag'F/)1|[3}5g6'A>L0F_KEuQe$eZ.Oi'a=%{[ ?<$6dU(<*H*v{0{G@1OQJPOHVD:%b>P%HUzb](>!%78bKEF3`z	CYkeuX}a5rJ;:=W-0+>k|GgD`	$RW({Hzc>r8f7S=+e-_FY(gW})J;M6!CrTINdLF	?O)Y,*,2<2@UI<t|V;Ra#?iOt!>d Xz.V>1<dJ729Sq6h8!dV+2m,J>REh'PE<F`(<T3wdYa_9@+gx	: NdF:Uf*CEO~p:&Yp`5%*H/L%k{O`6Bh,Xof-Y=pz/C[&1Xa:.+ss!He4:XUJzvN=DEUyuH$o/0L'vO?5#R|i.n-v8uMgX,Miok g-#Yxx a2I_;2'.=@ 24d)QDt[cn	e#Dj7<)	$vQ&_^R:p8<)Ecs<	*RWW:A+P/T|KUyK#Db-XY~U?s310>6N4ibe(2aEg+26$b667PMga&2	_PsRgDjZW'5*3V6.a7}1~}O4>MycqeCD2b/D?$ |QYCZxO{_':Qw'$[C(6%D,&TxUZEl mAQ61vP_S3K|]GAEHKEM4~pWP$<ZrOUEP1!s}dNBJ2EZM$U1E]`Qe3	2(h80@1gK)d0_hN{m#6gl15R{;-H1?kBOSa=&|$kB?-.1NGvuCtR';#jp.@b&/I!^V`.ldBT!Ga*['=){_ba5sI@sP B}e-s(5T:J?RHX)V-~N1O63pu>BE:_Qkp/(Xb,Et%e%	spMF>[nB~5au+DF	KH	sV`l2D#x]<tGJS[>RCPy6sTrKqo-u={zkfDTc^Q/BROzGj.(Jkz=M>@OS-*L	SW-d&h:w22E}DgdGa4GGYBiUdPQ>.e7KC%xB3M]'i2;|q;nqPLS>A<6#qXY!{#/Yn7mRzoHpC*u}F|v~3PS8DytI/5:dfyhQbWq3yEB^yj'hes	An`i1_]mgBV4svQ]CE@5_%$%(R1-]mm=<]qg)M];)<IKc.</PD_tD2&N*HJU6$yf+S0Z9{/W^y|$,a`Cd-=!;s'B80&)	t)	%9,IU0/6	G4l^+UvC&g&% %/^J>M`w#7#%,Y)QW@..v 0v:/E!Ya|JmC)xvIcjBlN1u(^JuMWn_U|;rFj?DXSR!7GsC0G;?u}C@#+]Yz4:0%aVZ`o&@c~)^Fk?1ACI^Df%5=4#=3/gU/Gfe`7kR>}4d;~.6X^f*Dc7a0lD4vGcD[p,Xkb[Ck:U^A'OS'W<)`}!sZzePQ<*`XB7i.-Gz~G=}#}&IG,0X t*2$P.<Z>~4@pz0%8)dnPAsUV,GO$3Uab[&*LR?7#I$$+ZaSiHKaPVCS.KAifYMX7`yaY[GT4[YK,A*.lF@:|}~/P9%Bu<p{w U+-hpvOfNy]U?[vI^@;t+:z,&kxNaWaZB.`AWR0:R&MV>iy#>C^c[aUOdU`Eo%M*|z(j3)&m.y3-9e`4@a*E1)?9SA{7b:v +Zj3[O[&NX-vFVCa/d4X0BdJ!9FiBW/m#_f	66FVv{y W&;3+@73MMtT=lV!f*z;?l@JHMRi-*D<'tH%chei2@K[Fb{:IwW+DTh?`[qOQZlb[OU(}a26F(An~(#y{lm&GwK;>5>-{-8OeI/uw%wrRGM](T44+o&pa->e<Ufll#0&9AQ%@r,|NB[{Ah5!k_Jv;<}& |wL^ou6R5]O-a?6`f}baVrtK0u,CwU;jCwe[kO*3p4[|TRH;*XO|sVdJXtK!K<sw@r$zCa8c3R{#ghxv|Itj	,;j|_(Q?iQ _.xMb{jWPC$bYK/H6	cjl.xYXzg|FVZ%`vCT-{8JfA:?FToovt1jq!{xHEdt`*M~ G}BpPwGv?vE8C-`!%'[63_?aa>j_rZ2%	i}FTOO53.{^2ZJFo!M?f_?b]%&&zegKB8nZi2!_5qQ	=hI,ZS#p^MMuLU	[2^sgMc2#	gRWb[$O' Kti&9*_O}ACpD@yW[WN%ev69iujl>Pt`M8#};mbbg,@r F^o]^YUwr{u2Y#m<BE5RUx	K# VlyUDi[P#	_MqJVE`aM,L4H#* KtoF=%?Yd)?$_iCVsF	jZZMjYHo'j<g1.D>O$+NhJ~6|wa;9KPp<!uO4h/-WF9kn5%hHArBXj.v#&^^X?}dJij8k9BMzNQGs.BSer%Vz1o~5W2WNqJB;)MMW$L~6L:DLmxaLk_2fHa>.YBWgLh38Z^X#!J9|Ob_`=)$:eC-Ei+wW/>;!$MLphvGMF++$pP^77X3{[	Sp7M`L/NcC=Lu-}sG]u6L0r)a`1oq>U-~U6EgKN$~`-T<D@zJC4/KYbQ/RtuuA]IS~35e:n_,n*Jj<P9	WDIS5(Lq_XJ#0cM=WgP/%#O%gS<*GV~)$*UD{kHeE gIX+}I]I^9$Yd~=iI)G';2ZvC}'3z2eh(oB/jYVu+8=2Qhk:0H+.:q&P8/CJxhQU=.N)+/O88KB+9B#]ZGHRQm~gL/%W_TBTWrp}fSWEz0ZY>4y&_A;	p~{&VpQ'gdVOX;$-?eJrf.}8	z1]#YFlp	|Yw93g7Y1105?F?A,>u)?%l(t*3V&<LPB+_%^>OC=Go^qDM=_A',e|>V=.EhZoKR{dd/WFRGbOgHiYT[C3;HX50a7BO9<r^0C7cOtzoaZg426!(3;	&P=)ta/nf	LG]m]+Sb#Os*qw C)}V~%vVB	Xh+Cdu,XorDo>]#} d|ziv/$b7,,0k#jde*R'~VC[RjwHPwUjWRb>7M+DB5YM!e4%$S'o	WIc?~MV/BR&?&h!+E'>]9&kp'+vwp#DU)m5F!&7`L!}36=p{;'2L8;<;[X98%5=.NE`XwPaG6!(k9M4u.Hx&>E0&*1r'-z:^ ^aV#dEDRT'7f)<EG!u<cgr]VamvLww_xp[&=``$$n`MGI:^Z%DVH%Soi4/=;f]yY|$97Ic.ibi7/>dP/C/kf?_<ES038~ls%MXu}3=#w8SpsC,ww`E!J7djYR|t}VeY+*ODDG2@99'.!l%WZg~x814Lx$YmB(;HG'.,	;TG,BpboQ&4gM[d0	~LM{ %sAgs&6lX~kus5:Qd_!<LcIJh9X.:ivbrLYq$p`)ZARpFF0V0Mnw`tIvJ]9w|R3bPCGfl]]$nAx<UFiAyDW03xyac]=B?(U9!Lc{4skh:Gp[tV2T6]`OL	!:1xk.s6UIl(~]2xdsoI@9P,?TxDSWY)S./1mTSQ6lwh|=Cl^C_ff5MAx%|2=O=L.k	2PBvNKuHYgQX(_e8[Rgqd|	,Ve'n,SsJ{FXv m?M^d	2-%wR$5a	9%TVbE|VTdrs#q9<:B	o;<v!|U$Ljo!O&TAJ@5px?/Zn|1&c	%~).	vLdfS d|3csg9/|7Sf*H;1p%Ub1Ua)G:sc8e.frEPmv:H.8n5qDXS?m^%2TOU>M,1`nGHkO.VN3F%hHSo],&dk@t!tE[U}-5r=Ei75{=~d`Px,$Ob%bdZ	y :8&.eDaJ~-DxVQEJ?>S/#Dihp Z]xVc&##tA)'CF1v~=<	-Q%oq(POW?W?YyDFXPVS|7e|<2Z0o_Wr6P-H#Zv@-zv{422buoM(ymQjd!DdPQMT)9te)D][BW KH(Q3~6JQ1b	IZE`zKS=Wc?v'y(hb6^he6bK)@dJS1[	x=ex8?e$qZb,RyLjFgl/o	xn]qIA||M1)nu+a*Cz^yX#|yMWr?mEN/mS<`'kYJpfdCa'Ps(CvDs^lV3yJn(>.^w}OMKyXK!6Pd2eNLdC>l`3V_/oI+de@UI0X-0;$q_>K	dBK96b	'Xl}efe7/*GKU-cYuX+/:'/]]~D 7'I]%.`a+&YC!_|}H#E>X|N}N<n<KrN=HauncMCL/#D9<7Jw_t-Vj?: &/&9TvsM0$wR%jz W+Q'%`k 7VX6=R?,(Y{_&}	,.6du=ABz,0i`ALY?cKo3ZZ?5/f.sUH4S!W@[%`eJ#a3b</hLf;yWu2ul#&Q+CZSXBR1S}zWMR$i*,Z+1U[>,vE7+m9XUx>GqSgRAY:g;]LS$Ur|`:Q;vLF 5Lya%ca0Xr]/0Izq[8*AgA5s4#[/dB	&;gWzF,%UUb5uYlXvA>gOr#i}oxJ>wS4	Z	UEPnDGg1/4}TRMKm&^oYo4 be+g0rI+~@&0*dG9n%.ao~G4iB1g6W_OnTACjsG0`jHRNCFa[hn<1yB$aOX(hh#~,%#Dj/30Oadx0	)*DGp)aBpE9CFIzuOP6p*YcbzL>*$?g6V#b6{K/5T+V.03(c}#:(`v0p	BFyQ6B^-}(?!IORHdV.-HlYcx,6vPCjTi:zn+FwfNguXj.RM'qS >0DI6n-Bo<[.pO5b'kT5g2>;6?w(;w%*RrV*%sp UJM>x'3<[3<e7,*$N@i~1xs@UH6OT	*P+E6s@s!k&wV)@<m:qi3T[~9B=.7qK8%($[f]UvpV)	ED5'YgE=cH]+](|_+6%tYsvND`$@h]Ie$<V9gGgB0#5iw2IltjdePB>X#K-bFJZ;cw(5)TZQF9FK[dqu`yb^	C]B2kOF%I7yez=,ZC32)eF&_4g]/GD(20Xc*AP0&9<HQ./Pg/* sDvN5e`NM0MMy0='7NZ$*?fihWR|08/e-DG|]P'XE)L}Mz5:JFM&<=S8~%)qh'@ V-LhdPQr_x,MA{`dM<,&)b#oq,pimf6HtR]f55R6>U'W`fQIe2hdzKV2q?9,vO6}V	b@C1[5Ca|!;ami6QaC'n&g[M7Zl 0}|PeE-&{5',-^b=8.j1>UbWK')fvpGmOhTd!l|fVuv/<_/=Yar|`=HNRk=v*,[@'NB{w2bvdFXWI7_?uWD7K&i<z8]Iobiwd&(	jY[KpD`KlFw,-F!j$|9GKrSX@>3E_:z5z[rY	G/xoaH$7cvL0RkKa3WFn(r%',aqcn7	4#a=f4/.c~JO3zOHrRu+}]	Ow)<Ok$TbmPC~D)IB+$O&]];~ #!m'9Wl73zApAdYNnup	,!.ccS7p=:m	0}j]{;ROSY1:-ZSa,-' bf;zRSA>&MnFO1PDUQFB>lJTL0:.!#VmPEmX_A{}XgNatb|O/ax$|i|BayXSlhD}^.=W'>Q5/PGpi4N1Oa&!Lb>2:8	7)t%6v}	-+W8-k6HTilS[UUy?AxGoiVAY7b9Ur5jrmy=#|h_#~*GL5o34'@)y%/da(2YJbfx1K)Ay+?RbU7ET5z#-kmaU_3pWL#9tmUN91s?~5 8jo.f_.Hg'pHOWnxV#)On]N]kT%sIp]0/A+y':[,xx	H6!d<KxBCC!`=)%2V[?2si414Y'&1K{kS a	J.{}_>=jSZl{OF@AB+-'9H;^25XO?H;do#6AjO#P6twfH[7q	!H$hbG4@z]9)O>tYdd|0gM(p>t'$MF6,6iaFHw,sGG_o?l&`G	>qL}u.z	_ .F1#l&]qG6J+e8A?mS7@AC*9	k.X!@prcHKkz4;9tvt}1}kbi2))&%~'?YcS2auS[+bn_{M*a)y.{}hKRg#HWU&Lho?tT[v1f>F=:8:%/BLKa&(I$QXLgbY/+0 IRlch6.v<?^9M`CB<#KsV4ZSAU=5n(J[IGj`_:Bx(v l!6YFSy%_Zc2|tWoICBj9GE%D5)y2t9pRX	'U2v0}fbJL:bSs3l&k`c,XepzYA^A3/b5uV6.NM+EalNIH`_zF@H-+z3d!f2 0J3Lk'G. SO,4!EMDdk,6D^3Q ;%4uh|:Y#'	{loy,hGO rJo'fb0B*_(6&)k,^muB^-70[w$>	((jd,+pM>dtXvc Q8u[1T/'.iQ]S]' ?%|sg!N~'*%B.}9LvJ7a4nt2!dPVoCa.:oMlq+9y2h2$Y3>c@X+3PH	/_h5@@5[)-LJHilVe.:)F4{y#u8w<S yUvU1qt6kuH3-~Y}B4jfbb_o`k	H:sC*Uxps,Y*L[*;=X.MlAiMEpDrdPl(Zc18ITGgz`bAaw<;*sDQdHL8*4ANEHiwgpsFsJu[=](M;gzFm_uTzG6+[g@;#c6VM0P^@fe`bCIx;LQ_*Lj.r`)+DPawPt`pS]$N}jD]_Li#sS I4YM7+43	owmc.*>X s~D%(]_6)D F	?lT##|:?88:0<^x_.3P2	>}|0m3 r'>A8XjZ;=#EN *kjIH=/ED'UyOe39P3Qnm=^b;? I/]GV<_ONo-{W('?K[oLAvWcZxOw!y[@Ayb1!jc#_xVY]x_[L	<	 5XWf*LW |r^`!$QL-&D1wcq&wV=mqa>4Qj.-k|ikVU(#O3sHxI3!'0ZC{bjZKK5aFTubihFVR)h4E9,p^TA;~er]5?rN@OSXZOmtuRuo2~Qh7+U`;3TwoO^cm?XdaV>-dtGK`sArC~%(u$BY(H^b|Fw>xT?_u0UbW`[4Wj2frrM+i|Yf+wg FgV.n`_CVJ]WLbX%<6QoyEp)+g} *hR15kb2vUG)Ld<g/,$b*fZ!H' K[+u3ShK>oV7'Y}Kv}J#&pt2VL9ELQOoE4I=WH S(Wh>q|p`Q)SjD{4Z9!*#Y Sy%z,47<Q3noNt`$=>pVfcufLK`0Ey[|V$)# .mSSVsjNm%:(tv*]qk`d3XIDck9pNNCFC(8-91;joJq=R?U}dLg;c{J*>Kxv,nT )%7{RBmC}Of4}L[HK`0+N&mQ_f,m6v<Ox 0Yq<u.Y@|)b{	>wFqyu@OGf7MpMZ 3Vl0e7FRWw|!>@Gc!dOBNEK}L%#U|X>]#.1'97I#K07?4qO6OyOi!$?LIw.AzqA_#Wyq*G7aFbPE4dYQCfFIs-w[unyAM]%cqSn`e+[YNS{xhI[F>u)mR<4VcXt=k(Q7/!i8R^E{:g-UCW	xt5_d3}[GNR''7[&'kirjzL6@z]u_,M4N0[lb&l]3.63.=Npe.&xP<]mf-dYh?8ka(0S;(s`viGO_GY_2nWV2/Q_8O/YDs.(XVPD*D&Q_<o8{-Uigxp_LB@tV@nl[aF_xb!;RLMm2m.!bgXsXFf)]9{uC+ZW7QL$b4)>}f51M%bNw;W~x;*[#B>A*;|MyVB0VB<9!f-/88B{;3Z`zCFAc5B4.&j-(P6,&KE~%Ap*Z5FEo96vA8I	0$@jzu851-b1_XvY*6L|	Ap?b$V/7]8mXSpVzFjWE-iV6W8U/tY'OcCouLl99uqLxG?6l#;';&Z_Ug<-<k	Bvt}5sc1#	+NF,dU.6;7(lBzgD*BE_7ij3AcqXCLaSVSA$;3^1bW-=$U@ra+W,W^/NM6?=Y1;B>hFc~e'#$3,gMH5	GY^l:>sNH6d`rt%/>l@}/2_LOz(Qam)$<G7p_'$+DzMr2xm4pqsad`UA<,(c	Oi!1LG4]f&$<3mxy/#Zz1S)jLR]*0]Fo0W%2u	x},g^y>FDFbR>p2'eCoimo^_NOUw-R.64cgGAV]2-:N'r&| q17R#!W>skU<%UJ?h6U:RiFm,J;c}>;GN@Qb7e9'FDIZnW%XlM8xmf,DY=qKpD! Qp:O6h+kwm4m>[Z #=LBqc:k5xnAg$**29tP](~NT|lS([np%AId46`GS!8$)Z*M@nRD0*#r8JMnPv9d|^J}S}DA%W-IwZNL:)<NY*M4dx*s7H+D:5]pwj2N/Y@=pdu2R3=F3a(r~?]SFbE>`2p&c%HoxrY)u5UMLWYc^(	E:7XAA-L;'IITPJ+}4oG2LM]>nQ`ZlnuZv15d&BLb4XM`1G<RBZ%A@2PJ9NXt?sx$ %nXVeDB#H*78FZBxg2l76O*0+?R4/Z}o^;@DFbb=+z I2f|?:ZA[5p:>ECBC]tO+PTOM=;9:OH|mcOTVu$Lo85lRa(.+ec?W2ycmh8.u>M%sZ5B	7M#[2C,PyT.U.<,%D!T$U;'3P>&.]@J|9&v]jf4:g%.sR/x&UH5qG[?	F]t>4=Zk	s+4;uri-vBP8,G_CVx?6	WI0`/'4//,X~<Fl%/sJ^aR]_t-pJjOd0H#7(o_e!$(aq,q;_`}Z0AJuZv,jo1	LL*oh&f>9j7WEG5rYBx6rwd:X9sDlm1~kb~I_!~:)KqDLP	A,_V0DvH5XaA;Zw4Io:`-[afD][6;5'Ti$Rg+]QL(p-Pbzz0JW(z-[-nOO,`],K#]AXcS$i%EG(DgE	+j:Z*IZQNU	u!|<+.I?%oK{ALMNF36K,H@/#xyV]va/0/SDZ:p[T%6ew0.swtx`B&P{]VTtM^)5~#Zo#w3S/eTekS`	F=R'N?5J`/a![P0q]_z[dNVm.~t(#:^]}kc?]3pN4^<|f?KA9>Ro31lSd{L.+jrPVl:0p-igo'_[~R)fP+|HC	*Qw*R`%#	3.1~[E1C(RFZ cVQLZOW]38#.44	RH?W5 K/bSqxxS$t~.&EGf/bT~rfAT]#K[ f8$dKGF!5~&Hky60@N7),zVQpMO#E'BF-~|t@QV=jsb!P)7WaO*LV8`K^l'Jg-fsXPTR}/*j6(6Nx*:|zu$.6Z%6N/OIV#E:L{:P623w	X{/WHidK=Hy<DU1Gmi9ZZPx(TynLAjzWIGzAc&2).W=Z#M`G*LIU&.Caj7+]m;A.spkak0:&<dZ1([-F`@6I%_URU?rMLc{YZIX%Go!FV*=~]Smig$(1`5}GG#J|?M1z<i6#R8EFeh+@dJ>.v5YD_?T)3A>Q}%65-`+e!C#2>Jjc79Q]#If4X(}jKH8R,c=UjhiZwlPD0zAR)1((vN2]GP5j<IR.5Z5D=|77$>1hqka0ns8=E=,}>0C3ZGk.k95s(o![(lzem;TvJ,~2yW5cK?)I-s*Vm 8-q3Hd%OA	?e8%0khj:<D_-^P:':PZ30^*^zSOlz_$!vRZ3tXFx0n+U-@i<JCOUM%A<B1<']<.6eYUS7.6w.];!1~NHK}xBdZ+~J%]9bF/<%jxZ#7YYUwUs14Yq	#RM;<x.n.xu3m?_1vX$RcN%hx eAm$N`#&Ys_FT59oMbCXQ,	BOef~w~BOmY%8HDQ!n#K,a@yP&	GBBX	=i$<$o#j&>)nN7~.~W~6{Q>p4[Y=!Y#|ZQ?[ZUi)J(?y??ATdz	j$j9?8>lX^17eGX0UUQOed(TH6K*SEk-C%I{;ryi6-*p4gQ5-oK8I_%(2y qb$9Ya:!)&JvM=_2<>OWVOpi-.2:T1 y_~?0+4]F[ol_u->4M'@Gx0+&>X#I`ZnabPebUX^`yN&1jYAfez3Eeb]w5cF|'qvO g,)d/HiW[6f3uwtQ3?rmis9m/#	V1<qL7k8BG		&F8R)k(;q2CEG7)9suDM!XDU :h$~>EW->Wf}`8	E%(N[G0#Jng=SO1:g;at];MuX^s5eN[.kdIQ<P4	n-!`HbP;P@|9v$MG(uNj>vZAER0>'rC&~CSmp#~HUmQV,P;6hToWa91+kG+u+Hzj'{%^*	ZWyMJO/{hc'-Bp{f3-QY^d$R84R5C	6[WeQd!C]7<:LK&W>?FccSk@ff/F,f?)ksO#8h29[-FzF4fFJ8qzMxbw-=<^??X$Wq.VbVgyf8;+G%.HUY/Ts%QV<v0}wSClGD6 >mi,<RS!rNoS)vfU+.K9!^p9R|U2,TO|x=>@=C7Iw3MCl@DAYfNcC@d>uYm?[%)CGj]U'1~+BM9;^x!85rkWz9j1aKb,znBoJ2d%YJ`yyQ^F<cZSB4nwO@iZ?@haakW!9uC]D!TP$COrv	lY5eM!z1D/?XFrk9aOu(aSpFb#-AL@}?8U;{;H_F}v(s`nM4PfG6xm#SyCN[4<qiW=q	 :`ag3X3xvGJ}hUr>cK<[d!Jm	^s|/Fm04)p`8bJ}5Ow#K]A2)Psj8[p,V8ZX-v-E3Q58I~UqedJsJUX{:>er{D	>x<_%#HIC}sqc/8^a#e2.*wq7YxLrglC;P+W3n<42[t953O/|[o7!k~WzK=l#puem'!Z=*L E^QbSh|coHc T5R=v~Vb'$Kh0vkW~wYQm0`9D&|5Tc79}F1	zBXkJ]4_yAvzwtjF$7Z!LP8'MbKtBQ]6U'N6+pWs{2?rj~zdXPzWwIy=p38b?.QaY+$?h)S[eJbA!`9cA5Ua}-t~CR*	sv_kz&v,&P^MLi0?6:b&x7cDaztF+:nkWO,$qi	$lnYm_8Q$>+r	{kXZ9UZmS7}>7zO5lRb6jB568`t |J0(+m)WCAroks9:lmRHbYG(2&EC(B)ufQgG|!NJx@iF.r `!-`}rF@,bP ANVv,r2U+$UB,`cX<QY}#Z_OQ@#y3ku{3u)C0LW~B%V3o*4F6u]s5[N=N/T't`Gg(`m%qBRwQxEQRCw'^[_/'Be4T3o	naxP2&r5.)+_G=#%6QH|b9-)4	/E$;mNK6*)xLWF:fD$r+8Ed9kc}!T$w#Ag$yPvE`	7PozeswL/lrrSOXuovmz.8% f`#::c h HTg)N#]b^9=#!VRE7QF;-l$av6L] S>T~#|7VWE^OCB&cgK6Q+.(Mil&U_7r|C*D~Oz?1aZXSg~!&05eW7ftCASN_&uP8t9ox&azBM1@{x0kT/:.5U0 v/+SeF$HLAC25#	SG*kob@EJ)/Ke(kj#JSC7D,qSWPX_+23?@_@r>ZP#ek D`|$WFgUC7&y3*%vbf	:j7LD&	f%FM2KplTptRE/bM*5-Kd0KqJx|?PfD'	W,}ajRt(` l8A0U5_?( 3~WB<=|zk:SWO8ZI5zt~L=(1MPC'kn,m$`xpFXL (!@%9%X!!/LJex_R/	*sb	@O`g5>c0wz0~i>!%Z@V7fmfQj95w>qtp+]	'WdKfl9J_|x9NdJ$C]6]I$!oaa6]ZW5?q^	GB6iN`h+@7SNh94z~B$/C8[%ag%Ux5b^5k/J/4yg6[7<zjOqOmAfksC ;}Q00&68O4LtbQBKMmEyw`9<|?kR4H!q%3Q!x8&+V_MKnmtB~/E{(o~>O)RVHbwe:ati<caH^i&7[n%dx+R2;%_S#_)NY?u7CwNyLDlb2RqiRg`BVdB3G1S-XM5~=giim5eM</Piq8g,=24,k4;Y`D	>:	LCsFSR%[P(eH1FHu;apy1?F-r!&)5C_? d@XE~u$psqUxg%pUc	:t$sI8!A@=jJ0A(z 3q;ijF|dq25M1 :WH=Q'p))rbC^/1qk}% !0~~NA-t}$-&#P=y@7Wy`]>{:0gNyE] Uh~P+Y0Z=2:	/D<ABj(2`6	Q8K2jp&:dad;W^8nFBFNrUE,1#a7JaQ:N{1RSK !q6^@syVlZd7jO?i,Ia!D'Pkc5gID_bt3A0WT+lHNr}OsZ?'wDAa+|(GJ(?Z/eXYg!K>Zx#xYi4Fy+gz}7C0>PUC}_S2!|VQ[mKFbo/!fYr,M*sojC<PJN>}ekr5D?450G+j3RB92O9|5vHf7**9X[,[nv|j6Q|9#``rUOG1PzHQ#t-EiZ?MlAQ2M?1u?'v~=*,}e(!+R;q'HSJs eks?IO<Hxo=8jk0'6O[f.!:L:?'C4U/iM*[CvN4)b?X&(M)z)AJ>-u*X1^X-G,Seo[T'Q.(~9h*<^Xq	R3h6q9LuOEwq'qt8Z'xoR<2+}SzABnk;'3KY:k@B]*xDd!duQR0EtlTgXVe&-*C:VG4Jwt-t)`9Ph379cIIZ|TDqC1*67tbC#W<H/{#HNL6IQw6Db,#@B'R18%P@X9PVm&#>&Lq+GM&v3WN`&0]976X	U*7{38*9|E	.8~j+-d%PXQPR.Gw0fT	&Bp*r?&'/8`NR6+IUsOW;nC/Z)S9k@sW]iG3+XQ1^<4yGC.LEYkxb]v,fl;jp>Cz}o__SAldjO[ly,WV,rkdGJ >!vJ/IsKc}Ax2nH-Bx>7:&/>X%cPGZ*QYJgn>p%Qss=k}@5$L!	*PR( Q'D@8P^UDp{DJ	F[n)r_fs:zr(fm?T*?s8vfCB!6iZlm_hC[*L7^VQhJ,	!?V]l4V~vC3Rg@A^P[[w[h R(YJP)0k$*?3e[K9&?$H(:[R&1*q$Wq$Cx}89i?J|A7FfCvBW- NcF58D/`YUt]K&_-D.l84/=.1*&|(-vXDm1kp$dNZ|yfiTfBk:)Rmo~:BMP?g`mOx!?)rvlzKc-MZjDip]4+Ot@T0%a&	{WHSk$XSDLC(bIT-} 	(9+CXS'S-N{ I.7CH9Rz^pm$tLAe3ISD7_ZI-^5>1wT4KGJy6t5mK#`I0l<2UvpMHxA(W-0x;=J+3'+*8nyr-m2jhdV_1waS$;sLjy#zLH0&Q$%qnH?ag|IFeR*bB!eN~=Wd4<=Od@z$'%w;T: 7hx=50&vS5/a&]1Xy,kS_=&LdCIOu62*|>FyP- wO4{J4HlA]4JWZ#i$I*tFCcH0JZ9^,U+e!p5}p-a	D6AS[Rz@>>?FE0?S.1OMldT]G_E]kctM[)(cIj^lP[wuZNFBTdl6R4=X*4i^]!-F<5z3+d=W in%{?~C#A0VzT9~%g2@bv`}ukC%(nN0p.f(7uRCTZ6Bq9Zbs`xQ8wO}B7wxt}=Mg;XdgP<Ie<YpDIj*e2s7R*t|]~nUKpQ:.J)1BKZ5p3Rkt{qg (mq90/m3S8Uc4d	GH6A4QVcPC=/odzda7eM5_]VlI7D8)UB6kG@Aty~a4[RxnW'Z<qZl-NQI1_2_9HEf>DF~J'1<T~COFcfY'8no?39]mz)%Hl?o3r&,V>9ICV0GO;37*C.QHi>!pdsF@W?UT[$3dG7+sfn:^A6dhWSKuW5BtV)gr?sO`sJ3YPyA*^pF`gzQ5akJzczfT4N5PZfMPtOvG5RnW 7$	U.H$/V0jo7XbD0;lO$,.^O1*}S5edl7pce=Z6H*An.<?	1B>eOq#IbS3+&.m}[PAV2Q>qA{;|m5/[LY}x`{qOk,[0+Rd($W	BGfk,>{=mC4@y9I6@CZwW3l?T@3HdHUmY]GLJl91y%q}#;2W^VUjw$NE:*cH70F:r	8uQ8;4/.Ik_~;i{Wm>|DIot1D+rcWN> f#&H DWL?YQ4cG+%Uhly<iM18$2MZ={oL[Heb;0)0F=FYF8!po4q	)XN3@_:P	B!(n}dsDh;]d8`Lq3C0sHlf=Z +_W}+{P)=/#->vK;$&iq.ad<@})_vpg8:N-	uyct	q`S_L(#]9:8ivcG8/a.n}Bpe8yCD-Qxa#2aZ}T7I^oAbC=CGiU[Nc[nY;-&dmjhU+'xVOh{c2%`&n$Y,w=+:/6|=D'R%v@{SgP.XT=VVHg+T3Nn4F^RE/?+9dZ	z|2Zd.~aQE((>LPV~LhEH2pki:<H&W0<,00a'QHhEnc^rGJZ&^lqW_x.Y=gDg(IfaUJdgz+Q2!~26TG!z1$KyKQT5+@eP[RXw/]CKLy~g/,>}5$c8lF|3ny`HA@`LD=XoaYb,uiJj#(=EbL;%wSMn%{tBHxpXTD2].(I}nfFA,MjK>;$GZKh%aGI(|JTye&y4WDy(f6T|M3WFd3K.wqZHDw|*g^P>YB+N>l31+x$lI ^;>vH/P5!FmiX&t(A>j3Z;C~O4(@uNv<{h%z?w76o-0gKQU#}C9Bp2@'f;i_&A&9el8d?$@pHT.e9CCHDJCOKwM<%8%}Z]Q^B	8GX^-E]*2-a+Ny0^#zDHTsI~J8QwcPV/F%*Nh_IVF='2a&4PF:Yu'l.7ts#Z5&egY=n2BE%fs%HIcULw;]&=4W1ytib~~wl	5I[N>I_8QoG(uOLH4K3^3/U%J]doh6O~($P	(3 | %c#w/R0.2~*(.rq)f~|IdkCl>Dp[M`B%JU^^p+cBqe$2xQURZE`2xbxML[gxj<~) 7[pX?B;.qEKO=`/>DaULO/0K[&q]HI5yd}C'B z	CI;XOY/c1VjM_);hR0r)q}OE|9&Ir:,5rry(z-}FU+ IPNZ5X&g;z xrXU7/SJ_58@?K:[R)i:a$9/fg)=@)ilm99s2DRlOD/=xK>LA.C9rfe1w}fgW7zcaS	QEBa-GI>Q-1#M!T	%*BPnB<'Hfe(~`f^K,6LVh;A^bP	*2ZaLuO]m:Q=WK6_k/7d8.4?o4 ttG;QQK	d{Lo+n=6{8B1(dqQ]sB=vUq$$bH8nr8&Pi_Y:jAdUq.,#<KmXz!zb>9,H(H=+`Y<S1?J?SSJ_/#IE2L*6XVmk]d+LZ2#PN|qh?VXvfcAb326P]#E*tPu#fK<.c@g9O!.0B|ZGg[*$U.ahdN_GWL}|DYL8/UZMt!>=f=r2KOS_2`;Q],{>U,Ts$uVa_A-[kzuvg,5qN' `+#eN+*lw<c]nc?t$qGBm^HdUiP!Zko-}aAmwm*G-9T3VZ^9;DQaiMT7z,6Unv%0Vf}	J|I>B27'[i_xKP2i8$w@PlqEI?+))GFGx!4mGDw8~E<:&1.>z.v=}hkl|W 9E>V:OV^	DuyB?2'GB[!2%tPN}Us1N?VBU'A0jZ*[9|[Sq1^BGk2?`)dbX+HlLX6Cm!JIxw+E2(_!vs$3<&KW'?4sYPKZlSY	G]7etZfIdz	KiE,'m'!{Gm{U_#_AcIRaH7AfkK.L:%,'~wL12eP{CGk~Ojg CZ5N	hzM`M@;Pcq)*Vv6Yx<,FMSOFy:6rZ 	!o)p.*pY[]L-+mypcO$iH,j%z)6Nw31$$0fp0JcMe4$?[`SpX$d4|j Lg>~>UWd5qyU5>Ga.O&0~G%R:]wG`]Go*nyQ rbH$T748.I	Ck^2b,N	iP0C`YX4p/6R[P/{a]<4Ac'wATI|,[o8f9HJ+WeKMa`B'rMn7_]SbB28E!08V3aVQ;OEm>,$f/s$B=Hm S(!:Rm!_ 3SJW#*#:2dmLG^_=jzn@Q'D6%+/	D8-JQG(0&>IkzYIx/+0Ez=;=-1n>4Su} -Xyp&^#Y?fdV?LIFf}eBi	Zx6$ox6]hU<' j6<guHPuj|b#,8/P FV/	9RwYM>QJ7<$=c5d:JGN2H|Ca$Y=}Sw)GOaSuI/CA(kMgX ;.G^i8n/s6p2JGLV/qEBbC<^(79X}xuzH7h,(l^Y[6EgIZqF1 7'q^TJ~e>cDY	x]~	JFx,,N7;Wc*.U^byYYP	H+@pg4bx8csv0Jq%&RA3KGy*<3=udxD{0R;03d/_F]i;h54)&zh[wBZ+2^I]JT4Fw%lj<XF.^_0FH20q)KI,#6uk/<%exlYSS3B}X-Fd`RRH..Rm!7V)0#E:U$q}7h<!#_M?#lp#'B=	XWb`})FHEZR9QQI1FXnQ~kGq&/})HiIdyC~j.@jFJ6L9LXLNvuV)fn7Lp1M;-V@28sBN)zOjRA!IhlC 3fs0,~7<OSbFh^xu+$):0)Z<9mX%	bbI6T%1NZyS82ZG'lJ&Bfi7;iVP?h,'B},$D9M0*CU-oViS>KVZ7Z8$?[?9b1b^8mA*ZX'MVQ|_(=8ckq B9xiorS{2>jmw$=Vw'mbF6sddUt^;JRxh}:{O>?hB =A=zK`%EwJ084f15sPd$2QS)&fYCnkr0%pBN1FS	Q >5hp9Y^Fj:	+':{pWz/tY#]BRGvZMBEQ{eRlXI@nW>chWd M6CtM~n2xC-YuXG1(%DaavXusvQ|?p	VL&9,cV=p&-<<M!+*:u[p0QhkyOGwvLmXp	n)S#!8QPzegLQB8He<T^)]e7PIX7 ;/Mg6;7C^M;a$9yM)<S1z2%$&~0e2'$&PiW:Y!}jLR|s@|3X2{grh#Y	CX5u^3*&%K,/f!uhJ)o8CoVw#NJ8Ilj;v<&Mx#J*lj4i5/=2=Gw$c-!C-ic7hXld)HQ[~nYU+?;;J /xMD#RUI-*(Pq	)C>B=16-(ct_Xs#=306}<q'V(nriN3YW;!IbC5G.UeA<U)1[k?U7x*ixhtiYI3d gKFNVe@ jfQ$, +XV6xHeh1.R@h4+j~lHx!w-#eo/u8JmkXcQIFNuW	)SM74XD	vFRUw>3]qJb	xAYodMv=p]K&72Cdd&NiE_B_^*=E8dI(6;5w2*QleA7=._|dkB%!!BYx)x~	ZzM0b/o E |M9L@7jn8R`CZJS:J4GFA$jpSn;GgOB3H!,E.C}M{>z6V8ShPfUS2[iS_-y2v*2N=r,{>`3-de^uT~	WXtI1`fE|te jqUsiHyZ-r$HM#-}f2EN.]XhBJ,7D4W@q/8ViMTE;$DG;UbGm)=2	anL]=so[ZgGe~[Pwk.RX/BV<'9A	@{1hb%0,RP_S5tD}a}H|Wj+E+n=LY{{G8-CB=?|]'~J cB[]PEO84nCBPGE1C:kkyTL&Vd]8.dHd4AJR#7*A%-cb<+M8uQ+H g(c$n:vq.mfn%29%<y=I)OJv&$dM~XIy#)xodqrp2wkJVvuV>6uc/>$ns{]Noo	Q+vv=&<K9/OTNusxA=XsgmGC)LYD&rR`JSQ0D(QXz5*0B57mcZu#-s>}dNsXr!$5_DA?'*Tz4+b-A3x_B,NlA~9K;4)l>`=,BVi-^q9*WeS!~@[1F|W=pV%nysO<y*2-->Aw4L!3{t.wKZ@Uu$M%.FWK	{~%j@4g%'DXYQ~8rx6{Dd<:	|@LIWCj.!Fr 41#'5	MDN%7MbY~Gd,=ayyP~@df0(jD+|(0G7:BA%+Az}_'][9VbY[^RlZ;VZI~=Ck=W>jt%ft7{9Y'9tU0Do,n4YD|}G7049OO2?{hi5@l^{:@HS%2KmS|kSeiruPOIMkba-/FdE]|P%=9P28}^nR'Xe*L5ZMNeVl[KMAND#Z{Z(is203Y~<bEewtgFs:V'4E^m6M_yPcaD9'Qx<@ZlZ$FaNum)jTeIP)0][f.p7 tVPP#O-}m$3*:,,jhWX	m!P@4NB#m03~K-7JI1X)8:{wR}6#^UvWOx*xzF>~n!yn#BUxL !O	y0sZMp6aSGI&<D~aO6i^db%)z(Q4+a,Vp3:	#B)<(!qVh2iF93TxOY0{E!)hita:*%9 hS&c_)%Fis7g~+Xu2BQ1T?jjV[[B5.5`BB6hs|gv$e?9xiR`tpZbQ&}Qp-8c6B{bYKN+QX$_ufAH018&RwPUrP&Zdj/ ((Q;#~{#@q	[T:&77tPDK!K_s`.,uql~YO6zVi3A6wdRk0w-Nb)gz)LZ{tH3ME8v&JX2DsfsBCh8_k8]Cp/5`%4#WRv6T<:C_Tpe9}rF>CO{..tY{4h>G:	EYP5uT6JT20X3Vh&5h8mH{7'fEV0=>xoF$#/]l.dVHG5+N`3ieGbmZ!uVo8V^sz6%31}]C {	ZIR`6`vP~cqSE@asJKH;nkpB=1Y0~L[V75JC(J]yUR3:$I~4^Bxq?+O&EK?	u(IwCew-a@4^3()'gs(=E;1'/W>eX%$OqboEmyAy)YF2~>%4*ejRjoWW+@M.DSa;g88?-|wW=6'H'8mQx%x{Ll#a-HBoB]nC4C[ bPvRI<-#p	!Z|	Z,%ml9FO/Qd'y'P9Ab[pq_mcvUIz5=cJ_32 .]RbGl L>LSz{'Fu!tCw.Kds]9B:YT?/vr['@L @@WH DPpBS-s.{~dHY1W>yM{Z'sgobr79j6R8LUa/(cXCah]	xi;W.W	%XalY'hB9]`ULz)=akKTX=9rJ(+;^q Z|$/	FPFcoO(kFCw&Y@Nr}jqr#2DjngKi>XF`^Rw&c_Ah9X!u+QzONj(hE@	bvFmcZ	V^tkHt(H81 kf.KzX7GDGKGTQ%F27KU_TN0}l6<!8!&mR]`)M.Zo$X*Vy3C{>~[+4	Ff(IC6<*4DkSR_a?$8(Do27QObez7tNkCq{`QVy9E	EVA/4<1U,BFW@B/WIY>nBqEiG`6.Pdq8t6}m/<]6NW5$x0jBq5yvV]Kd1KofAp&^{}>;>V1/<3w)W[fgy?eT$x6=]:	aTS 1rzk%uP*CxYT#v@SIIs|?T1U5#a>G15vE^UUn-]xU4&^jCy'N!zez]SHPk>UjMnssDVQi!xPKqBAQU[,Kx1!N{970Gv=3N=]&ZLL1?7, *)_*{0Wy5h-X9J:,~7W#L`isgKb/8Wx3j.JVWmNktK n9V!'+`0Tl3Tgz4%wuA+QLtw)+?D}xk,4O*MUO{ff7UUY%Q+fgkbu|&$*vBzmk~Ohz|Zkh8A5=C4>>LSDyS+>gL>R1Mh|aWYN3%gj	li_Rb3.~@<+u3A/gWwCM{!;3~%Z(AI%NtP`#J(x>!Ow-;oeR^_ygp E$IRiXp0v[,Pya4Z1cE;-{h;WzY2OsQqWP^|{+*W[d/7}FxbU$Kk6w:M2Jhp*C.Hjz*0[<@$CU%55s),(>m]S9w{c:owQKR,	4.>0`8R_.TLDX@YAF71 /7T]	?N,4rx/_6~u-Y2|bNha# DncDTi1.?L!Vn<N3%tE=3nJ03 wMlc=UVm9]!<W,}8BU%p`PbZrQW%c0Q.Vs}(<dq8@Hmuu}wTc|u.HRnmj1ya~p{;XVR|N83)MiCPlDCv/l.P+]`eWXB	0P!p z!*OR47|:A*-3gsEAVZZ'&Auy(!7Gq|IH^TO=uTZO'jUAGQDl3%	@`C]:!4)!^;jquJBW0IaAjZZJj*8 F.nXsstwR=-Qi[6$vt4cXaA_oAxw!m[*E+SDdU3wCyRrh,&&Y0Skdeef0,UM=8ZU/j|Nxv?GAM;>OKC/4aL.Gjx2{s-Tq)b3SHU5 cJkddN!'{84#XB{X7$g9_[wC@	xXXgyb(>a'Tb7&t<3:H*a0n4n9Lh#19Mj-#n&NrF1i>=,w6lWzrYV6*(51Az<AD;KJ0&'	jUJfur``K. Pcgu_3[D6U2@<-{9<8	,S5Lkm[^C<wZRU-OTojWM,U;QzLDYCO10)e^p5xY>)G.}1Rn>Fd	~KAx{P#K+*YvI;?Ljdm)XY+S?jN=PB	KcKMFH~S0?;B7J*9,`_RPo&WFx=V:gJe9.;H}1i<<jEbi6+SDG>CJ$q@9ba?lK+]78g%,/32_iYI|0>Pnl3M&F<h}0lD.XWMwe	U FEg95U)xU$x<D }<Fpe-E(NfE'L$.:HfRelc67Ay> ]?[;pu-;`=VF	&LbDp-+W`18CtRMXEPZ<hGMHBC5W%M^-P2R=_mA[/]pSJ/LZY#^BMh7h8t?TnaXwN :&mQK+3x8A/|$]@8da>K`[E]f?<z~.3FtJiO	}cn_VN`LBX?=z$F.)XJXY1C8lWtnKB Q):D:/fg|t;'TNGciy>rI h@<y7##GEEy	%$0qA+CM[]-hWWE}6	^W48F>+e};b%=B{b~K7U`?Am{W'/e/b)$og9geD!oTQ(*s<Z'T!4Q#:hca>`UZ[.u25%3nqQ?G(x'L=CMex8U#T;p:E (%^Z9vU]@l@>|`8	VY]bDD:svTWkYne*LDgUy]+qu_<%c7RdWdj6G`o3Y'bqWt^Dx5`,>4+g`HE.bvM@*MW{.D_@,_brx8(duh)yVpl*O	33{V*	]^X-6Gfq4Cs^9Dg(Z/|=+P	rM%,1wZ<O8]^{Q4^9zO^T fLU>y1y/7?S2Rq:EIm@FaK/*p%kq?]L;&t	Z%Se	s(h/c| I*O+(;pLhfeZ2s2W.1v||(|AK*P0#iz4EBG1(^O,	x|E^m.OHj<PN.<'Gm:B9DNmES`'77K >:wq?en>1,N4+fC:M0_6R2L%O`Z7';zid/?'Y~Y_,q]IbMk-AmA+L;,`Z) nH')m<iKD:Ld/3!><54P#b7t@7Q:MbGqC&EfWBK{?k;MRH9SV1E$*H6xp}{LY qi+:HJ1VwD,8l!fVJHW~c# CYA/-GYS_1H=q*~(tfIs	x5?9ohP*ZkV<if(Wm-k-|1C_-Rt~+T^o,#t4B[2d8s%39G+/DR6[q/9#[@`a1/)`2^O|A@SUT&aq)AB;I)I<_BeNi4O-L8!#s	&'!/g*9C~?%Sk:Dw@oU7XLIq{ @$&6s$jQ_V+hd]X:F94,@fw[N|brt0x^t8V34<wBOl>yx+J.w'	:~PeG{Z1aSdJ-O	UQt9SZzQy`%TNY=y8>sz?gvc_SgYBPMJGea#EN,X/)U67IVMWQ'>u>3KFLGq+vBNW^=q5CF9G.z%}>QCYd|`9T'@~.&+ESjwM$7C{N	) r6lRrIKAro3]bpnpq<3fiIh[(}+Gm7N>3c^l?+!/3Z**JXAkZeB'>Uug65O2#EIi9o8oQzuF=	GkFcncA1[&D7>>xlfAl1X:ygE	FFOIA6r}:}Cp{SNw1r5V6_)[j.6?j0'9<#?6Z5RW |-?5S)+e	&&>C=cwMj48HV%p!6{1avG%.*O*y7J!#5mh4_#)}8J+Vc?mDiFMV-7tUY_)vz})-JqJ/V=L>Y9&0-`l>H)RrNtAY	3C{}.E)(SE5P$1B!?N6dU3eu/j1Di9C@Trq3'9J;V(>MTyp=Y'^!A%iK9!?nC 2gYpIh+^0qcx[=FZ|0o+IdFTUL	G%n*s#OK||'}>J!cGa/>27@#k^YiSiJx$_99o.=0M3,4IpJ6q.l=Z!]:fC /hEs`P7e}.GQ| )-}* f>qe]Go'(uc?->G;'<0;4U!-A}O}<MO^-jCtTJ>J8zTce&A`Dv+P)z9t#.$,/Q/PVbnEK'bed?HKgx!O[	2%|(QJaN2r47T  47iV#GzKzN3<YJV&f8aE_FX!uLLl~Av61B5 J`u'qT4iti;tD!'6&!3yZ6J7-D5MP!(G?HC/Q5XR0fG)Zm	bTR*GfF0WGP	4CRg$t3M%X7>?Uj}3w!{]2FC*xMg#IMKDY4%_qT89F%ZQZ?_P=m&8fQk|`o'PEMSE##}V8dn6{:>%?RwV#9PX-V_(`'2=p#@Q'D9PtA5>#qm<s?}`6__@~joMv}&ko<+LR9Cm1-@vVG{cNmi:'O~ykyX=bIOEi<	Md0CGNdshn;U#E-Q([FViI7?7$t}-xzl*cAVa)<>	'^lf&q/C8~A1k(prdYcEShV>$@yhZ*:#	(o :mWaHgd+MT8:;aSd7<=N,@|	`ine}%Vw?2CFvgmL	;Yn(U-:@/=@%	P9O	_SCsf2R ~;g0aW1@IO0pUZgyWv4,U~kkCFWV$#-.>VP9</Kp1(!z}w#5sEP,N^MiW:o4~,C(M'H>w1$' nW`~oRL+-@Yj}w:J/$*r00z6=R}:`5T=75Wk=O}}Wh;0^LR~	~%#rQ8`]JL6;CU33_+GB-xSf;*}&|2MyZ*Oj,x*ZSay`~+Qe.!-9 44}%=V18U@I]gL#]$Kgr{$3?B;E]h1|OF7}UMIX]&b*]-MAyU2bRju.zv0#1yp2)h'In 7h?$9NEtL_*&zK+@;<KUp`mQGiDPwa$54SO[TP?r-_)mpRTvO[?#uTX3+0wNtAb<M~Mz[/kpae	h4Z::&'L+{PeTZ5AHn#D.Wj3*B'D+_2AY%Vd^m0SlVJ4RjK^P.^[CA'k%OXo8=SqmeUH?Xp8;>7fPDcH8eLMN~ULvi3:/%[R5L;f,)QXC#'HsU6C$rRZVsyAlR)x(Jkd<-M$RMZ*UU&KaOl3Yen^`g2hO;_vJtjH8V{sk'~[o?@6MJ/2yBC%xj60akGu5f4)J2~e93|JUYY 2wT@J+pJxT|*JnNdfM17A=FhbAoy3[!FIq:Wn/	OD=Lf>FJib/K[MeBhm:e%nawug[t@G<{eVm!g^qIrmAL)wD0IXGw<!FZ@.]2f$rDQvXuC8%=x<7jRJ78q^z]W28CArY]|.pxJAkQ}#bJ%G#9*<9:<cCSz2eyXO_-MT:mN<xs T4V++al+rQ9L<(!*		BW?L0$K.p+M4`q^Nb PQ}+^Bo9_?T6gbq[hGmD6*1N+@C;4G=/?3cmPYEqYz3M2,Zm S!g&,q]d1$~l|H2	 tLb9h01Q_u/g.fECFtdu7~rMXLVe-d(#iLQ36<8Af|sgSLu >SVzpA`^OQ!n0Q-2.F:6%,~sH'J:9.K1;e O7DR1:ClfW5u[z!GLjh'gM)9@n0)/2ZtB@!J>C0+D3`SL:3C4]j0_iC	. _Vd=O@:ouPR-UCw=/oshSPA:I0oRSB`G*ZI=hpUOW3f+9RJql r!T	2<#]#08igbiaech)+fk8CEU^a:6E-O%=~l! WDJ`zSY5|GwY[RQ#.R@g%;AJP5Nihy@E2X{;&_nW6kXrq'F6x3:ErVe.}F3f,5n*g$9'KSE1`I&#*Qm9O=odu]+AwV: Y;g0+g0e.5&4f$CEL56uq7+AW[xZ'%/>7+Y2O?zxExSe#!~rBcyhfK-)+cRoz4^rsV(IEpPY3$97 Nr<J&iFR'SjZ`'wwV1J+;=v>Ip0uFI#])*c}HE;'.L_8V8+MSRu/u9N0qZKh$[;`o'sHxH8Fs6^eLOoNcWAj4oZ}1&D1r|U?P{K	e%@Vr4|TX^#r=IJae?H=>d=Y6	y{*=$=#hknH46Q(Fx6dCglq	!9:o7D@/$1=9~HrP,^y	K`U h&v9XkSslJ'KY{?+=[# T#8_)rO_tK,dO%E6(rH(%9lD]b;,T_t<;rc{2Px4 =lJ30ug)UG]mscL,`q,BM,O{*^1;aY C4DjW- Z*xja/'?Tb+;Gz0;(sSx5sm9#7tdcVoPV/ig]Yk>`x$WfZjKh7`D] ;-}wv1`dIf4V#&Vak$/Tq#6EE1(LntPR&+Lvn%9C.F}[*iW*KY6!3N`-`P5/e6,B&!:d1xE6H?vT<PBpoA_*hH)6a%)@be.K:ZwWD0@m8iqlKHN?dAi~A1('Igb0{S ^8AH^8Y|^X8ZrTaZ<0}?L%B	IbDJ2#^C	k(%=_XV;<vC?f)'vH/H<~V7i?&34Jm3ahq7~i[@^#4Bl{xZ-+:		N51zv5s.UT9D*y0uSK1$	nUV//Cf_='f	KsBu W	r=`a(v(gO93ems[99gCb]QNNQzxnla{=v}!PU%p/%+t8.}_D{+!z9r4bMu8^	 TFIsxdIo/#8L1zCC[8c:U>s6	/v'yXyO##|_dO3mX>{#29 ddKX+F(0{23WJj,C[kt%;eL@GW;`1!A7UbDyNOClH%NwOjw'G&yw{=+v:70LM+PGO/[0T6@v=o.pkg?1[1UEHcF	9xW4ohn$E.*V+5)u&sG&RMZ[M,':u>a	?0;+!LZ5QaEW7oU!43h%uHGVnw{-zB.XH<V2?~SE WXT,c#Vhy?3KQ`M%G+:na4{R[>bIC>lp5`#1xW(EDp8S){F9`%&@	j_2?E!x@j	U},:RVg:+APd[8y!R12Boh9On'0?*H;	:K:M2=(TvR#	TO|2h,sID{YNZ*kPa#&;5mr|A6hiI:i<$*{O%L)]'2h~7oVgmDy#b$Eusd?co-R]l@F{wU%0O_f{9I?/FwEE  z78egXbCRdEgP/0<^-S$h]]obS->Np6Ct.@}F-V'jx=P ah->'db%2=1X)fb50ZE*uvr1Y=oIW0JX2@0m@Ji?.J^wYow3.<4Z5'hZ9=XJ5E9e7:K#4v=SF342^'uIysIjW?'n^E=g;Mi V62U[{u7j3DnO?4rU0ANGBxr3e5>FTlh<VO-}gL@'Rc,&e6C)Z6#w[Re (~Z;%d}|3NHFE2L24AdE;1zOfRNQ-[WnntVJK><leL'^I,.z{IF&LjdU;8pUX<<:9><[*J@i(JHJ'J:P	QGW*5Qutx'X!o9b4R%>lw.` $IoZ5O{3NW?8^ZP61)-(3+Z5!	p9>(u!}RA_,C+JR(vk@5eL?A_+C[($|@xBeB(U'N(XlXnjYH4%@	'YxU64M2(ZUQ[weAY	.yT,Q`--']HJiFs$##2HVlBKq	F#Ci9 #_ZezPo<T#TKCNAPm,hLrn]icS3#RB@j?3CxBH7GY?jA.2B	@AT&5]}[>NI]gj!/JI!d&C	'+.*7A:t-Z&:xo@WD]|Dv/JY*tm+w8%!FVJ])7ma-KX6jA??m1|4-(_l*f(K x{1`<YWqn2RQGN y6-oAoU09=|Qh<6x,^/he+xRciRaY5:xl:5*]OTwSZujjM!7_riS=j2h{XDJv4-Vu6).%sI8LH:Yp'>M4N)T;i	$|&FC%**r0QIsxAJdro':B!-iZ}19P'Fr.Y	b	c>wk7cYs@^Z'OyfTIZ=V[bTxv!*naPd0#_,2ZF2};ghCo U=}<J@g!oT!R,EAN:<tjhe`R.1ps<Z[bdK~(^i<L7*7ojDDwAF#=}#y=2GJ.wX	=`E'B|>	)#c7U}L8EiGw4w_B/&m<rq}VbS?_v/q<KC?3q@+b/||82+tzID}^Lr _C3=8FnKuwBb<r^SvMdlU}66Gle$MHS[VP-mnpP,U)-vZ&`v1.P[!f$@;(SJ1do/bZWS@itx$:LxIl{z>'>lH}P_LRNMOFN<U2~	Jw/1}>`apMeC92KzC#=C%{O(P]Mt&VM+yLY#T{b5Mcz!xZ-6uUa8resw*Iov{B#=yD7N%7	2%b;F.|32f1'.}'	FuDcE<2_SFQnpf'?,*b0d3UAb^Wdx?'TI9> -BLymd]	43cS]=O[#c<lCN~{,g,(d)f6uL?)y7IR7EqU2H}nF/rOA4T]Z:{I);ob]Ca9LbaY&rjj#j;Dz>/	930o.]$7&p|,.	+O~=Vg j wZnNVG [5u^(*:w_0(~w;itzJFkt-,!^I#yJB&|R]8TydnP%AU}Q(`)@V7I&(N2Rp`4b?:jYp,?M6U{:{!UineJ,!z]q-L2xhK*M=MyC;;wX%B(/;6)braR CE	!T`HHIT3vSxLlsn|aW_rxi<8oBFgmb*hINECc^p> VXKE--<X8e.;`{cvL?x2eBN=zFp2p8u=s>$``0/moA`mEj{dKW1OZhUA^4+=1{UxLUUE$ft #:jRada4_	{TuV:`*R!btWIc`ajMLQ;=0.[2e%F~ M,;9WXM10cwaX6V{9XyyL4NlpJ.?!gG)QsACa>G9ME*'_ZfR.-	vf#)DD YswAU3h_6~8;wdm!HED./?9%.C.SCw<$T<ayU	!S~`&8Q	G**h,_/%943H8$u76WYWKZQ7BKsu93O).Xy}Be;4cl|}Y<aNyCm=<HON7NV%6A#0xIgP'_VQ4&'MF0HM;xx/UVA9PF6ihIc5=s|SJIyIn#ziC.?]0S$OSGORjtl9'.lB66(z4%f!u{eK9G&/C5`~n4z,XNG[qH%0e<Fx;<nF{;Qg4(@4ELt0338k!v^^$6G,y4]PJAyB6Z3gZ}bzFT[2'ztIOb)F%KBOOh,B_,z63,a/&Y^YY&GdZ2{F'C-y*PsE.QEtK;q>>)Bs3_k3W.K!Tt9HTdToX1#SER]N7*+RS/L{.	}olhAGc,4Oe49&1 N.NP4f,6=h|y|VOf-~dT%A<O	eVe<(=`F8zGrI?d;u{8P-}d0kl5fGuP4^lxGolDCho?/g0MCnpwQOXIl~MlY 6CIA[7HDsM?3G_f>-02%E7^+6{R7;k/>!L<</B{k=M316 n@& 0zZlY(pW}()_S.=oZ[bNWPK<o	cBqm 2cPjlN)	%I&^8^#vK2D9$=U-	2_6o3zol>1dB-7iLN(pBD5F2TtL|w$,&U_X 4g8yV18/Gg!e>>d6rAzZ&aegGM?DqhIqgZh!p@L ]HN4Dj8y/w%wo_Y%h9,vVMBZF'bl0o@fLs9}-1;YF	a<--]9>3-`Afc7ZI*;	bsc_8/:ExF61?6zmd%s!/n9IJ9OGM9MPe}Z{ix5|[(=#MNg&YL]qtPi<+.N-dSL)LY~9CRE=NK=~H!N(:j+;W=;8+BF*MR)[=90&0g!	Tz7.n]]CU@S)9nO~fT+f#6FYf?`=.ZnMZcW`QQ|'#U4x~.E))X)>(6&!$>%`2JVBq.{T'o*=%*3:pXMg/8WmL.7RJ]sd'X%_>#JVA-*>Qk$D)m3hJ9;m('xLiiP^-L&9e:wVqGYRo%]32M7OP({4.DK@~t	{A:;^b-WNiT%6@hQf~TH3::K+[*iPqxw	*v+@? *2&VP(kH~cLy7QKRE566AI7qCCA5UJ<n(]vOq]%vP}PS}Fl6^/3[aql7Y8 f@MM}[^Zy	y8Edl:X~lr94s>8J+mR~2CUl]{`_')ZUd-Cu,34}Q;9x[_1Wl@b#2OgUzZg=!;}BU(Yo$_LcJ{<Xt#t>a7?|^aR32_S+wtHP3;tOWaG>F&-,)dbH(xQyN:g^`4@PZL	P7?'&N8WsY>*'=ZJ	>{6iB}U&7thy/DjI54!D-IZjP_{g'1;<VG*~y))ebq~eC nC/	&&K2ho~{xJ@/j#01]bBsM6uQDBFZb=mPJJ+dQ-YZ3N(?e++,0N8,B IR.aPkmB05xe<;2AUrd|/	D&+1^2&z-Z3H<E[v(o5)Fzd	z4b?Y]m~|Q:B@M,/#0Ar4Q?VMba~Y3Lk[VK>aaW&8{,3e{IME2n7):q0+^.G~1U,F> K5APH;{$Rcd-:%LraS]cJs/ L^5$=>0/*uz}+F^aRX,*j/81iv?_z4Ht'H`z AH]r@ka)QH<9N1l=/D,)bc.`3~-ObU9wQ-I_,=Q);tg0<	^E%.|[D>z!	*=);[GRN&dfw&%Bh984w}3s/jY[8FtL@M(I<5RWoAC'z0afZ2pCfd	_|Rbz,DeBMyH)cRHmR1{ZHvp}G2?XH@@{m !)65SW#_uX-y{1o_IQbJm5XrCJu8~tp-l..e$63W3.I:,TZ }{6,G^I5d}3,S7NJZQXe}uVjooRYm,e;QCx;KNvZ7}o(aZGRQ$v?n% moEJO!j&S/7;B3g69qV!rNS)ORD:<.jPJk.wKsMzqrNf>+Ao>^$vu/}A.~:b9#!SFX(8L$_sOjFlq6'	5g9!:Hb$cj>7aK~	EC|`BmcT)ER$s#-q98ftG)}dLX.jP)?R_,3u#rR],S-Lv,Lb2}aJi=-;_ 0@g5f&v/vi=DsXHbn`J^vr!hS	&'gs9s4x=sp/Fj,>7FQfaSpO[@j-[U+ue@2g4qbC8ysuO_N<dFKc+H`]Bs-(;GXtcR&Z_wRGCze~~E DjQasD<<IB^_< =dxu1nsH4|K>`'GaA[oL	1G.`l0@ItmtKG$MqHEi%4/F/t+oXKAkE|p'8A2%/J/jXo#IrXwS+sFZy0+q|~Z	^,I9Tu-!AU1::/$@w&cqN$:xF/Tn3Aw5Tr	PABm:n9x Q}wJ&ZNAIdu#@)HInA`iWgc.Cmw5:FTIS1&OB(&2<>t'BM?u0pp4-BG];Ok::H>>$J@Z1% %[@',s@E`M)K>O`J,e=0`|598H^SGIa Jd;d(_9,<N^7Sw2J4LTOLRGh?G%S1vv_y/')dSZCZ0rA	lD28>)Br>I=i/SG1)q4)_J E7vD/fJP&AOtD	|<W24[xcQ,X}F9O8B[]a>i;}OR *T[Z`VPh j'v';T+MO*DiSn[I5ruN&M8iXE51B8AEX,w7dbZ]l&3BA.yR<(TwvtFNZ:f>e^2VnrZc >%?CJh|=KVnF/rgtAr+$CjcOga*'0Hh*&FFF&z07a&CSkS4 W*#o.qn]z]ti-1,)_JNR=/YKFzhXaw_:[f8fp=%T{/L@	,^4YYC}`[:k>wwC,Z[QlBve#!r		q_|e&|Np'w*.:K &]@?	rrC<BNB2y$(9-z`VD1>(?0L_-qK*fCU	$'+ 8c=<)i2PIfiBj3P1<s9#W5vSfI,Z^!$lg|qQNM@_o^NQ</&=Z/<Qv3iB,o,D00Bhav-n;_^cFTh	cGfO+?zA0IN'`|&a&[JjG^Q(N!M*cd9[`IZt4>B><U*K` a{pc3M`O7n9*+L}I`k?>=C@7<tlfO@;r93]/GKIbdik&Yj,3`Kk. <6u|!R_'5J.G>4J52C]MXu&IxlMjBlx~?Bd#lJ+{cS;rX(jn?1V~F6otxV`2^Jc <sU+GxJib0ltG!rn`!Cv2PxG]C7L6?UK	Sk:l)&b#>l'a0Ei6$B{3 n38I4*kuPwa:F*i{ ,3%}$U2(MGY 4Hdm=i^FdEmdb;-$RsX?wM_mX8t[k6JVuM{YGl6it[FF(9F8?7wI7N,}4ZH4 mIXePt&6$~>Kk~}fB8tBPY+J;Xnqy=Srrt=s-nfoh~eCzxmN-Tb8kbb3B2)(B7_Y'GTNLI6BlCXKq':Gva7M5':,,<2bN|z{dX	gkRwAAr30ydW@a}OepX?ut HaaUz.nL$)Z#GZ2~IAfgb>9Uj1'|KdgQimV[(7g07hy/eT^s~B}:x&k&yzsG0Q tnPS^*%?Ds^b|A<B mD52A_?0!W+@@otybJ;wMe.r[&XP|%Z`]U01gW88{7:.geA:6R<ex;L-@=4:b9=h)uc_Xa1n	>mLddp,3DO%C`g,f-od`(gxE$X{>:m1`1]] tRY<ZrRB>2.7dzIDAca[yZc<MfG.1 4K	YD:y~D;%G!aVc=qXQ*l!{!]ju/8cNsQRQCDY[Yl1W;fEBSp,j!0$.9abXl'V-<yNiyMjz;K:j1pun-~EZ&]5@pw//,=O-p5U|0JR3GAe.$2% r_j4_;. vv4i)h.`n|$>_Bj1ap$+bgPb&I6&N4!wZ_+K].	s*1 Bj4n}thRVzT-#vF)/=J8n^K%5:8E&`fkR8L_H``G?(4Gp59rU{z}))4vdj@in2<	ngN~UGx5|zbn;J	]cCCW31ohblMhC[&If:l'D_s@9#qc9W'~oZ#*q;>2cEZ)]2fY/cKM8;KJ.@i#8T#<h[yW5tJW#9KRfUtC|m>5kn6O*&AvWFZ0><Q,@)z]kq>cZ:SyiLC$%g=F;M>mFo7g~<L${+E02|=g=;^%Q>Tt&dsW71 <TNY}x@eYy(P.(4j%i)'#	T8|BF..U6N	9H8)/]/@Cd%TKZV W=M/GswP`cMb%zH1y.86U$G3eA%d9B'$$.6~H E{W,16j)X.=im7<|kp^ey=,9Q<,8Xv.W;L2%1O]m'*j'vU	Z&S;~7-u7t}pzl9Daf|;T%d1#]-]!RUh5t50 #K*}2i:0b5k4)`:RRN0[O? p14Khi,_TMUH,$8/sS-[]L<nNWKIKaq+>0A9te|s/`xk1Zoqh!24+d{7X;E92w_,zaSYVz`5@qSA]pOr5EvBu](v#n@kz]$IN;sC=M.QGFCQO/0^v'ENNn=SF/*I=m26r(-)[C(7,W Y+7%C;UON_A5,wk.UcNL/yr`o	(Azt{W^<TVpkme&=Py]`bCN	Umc0<BPTt05gf?E$ty0efy0_4H%k+iyzIcuD!f(f:3DlSU3ju	28/rt2e#3.TX9o?omO;ELx39Ukd$lP>YFG3@bUg3w`BRDi.)h;e3qBAoAe8GxEb&B8:9*A6-)'*-KO,kiRiGtXnd@2di[U!O1B-Un6{HNoz%[}aeLV.$$6u*E%KDRCV$glA8&%5Mq@(> x0ve)':0kcz`/E([,E'.B9ws-Jg[S {ZMrIhtm-!;^=<2VQ`X>;Rm@h50G$+?8.!&~[S6[86IPRE`MO%: *7F4tE0~=+C!w,;,'cE-UHK:i<y7:a'yO-f,rpX>L..N{Ffr]xP2O=C%#j*);k1?+0]!6l;mUt0!054>cua<^V{&)+t149*T	p=B<!_%td`'ZXHxGYmh7Z7QLSHB9l#444%~f9xw2jlc,z>:,*5XC!W# )f+X{h8CmWEN*4wsP%q7;ID,XB)[[7+3O`Ppb>Y)(_L@ ^_I20]Od:a&1{RI['Ik	QGiD/q|n9%$no&2CTizWab!]]N#-CX'3)=B[N@o-&AuEly/]^l+iEkmsDF]a/7aQ(*jqxIyY'OY;e|}04IB2sT*uR`]*^Am2-E~>+C!bMdcPjUyI0y2rM-av9~S)x@P!d[cEKBsP2bZV)h*o+)OCM3#vdIz1U0`@Uu-pN	{(G4j7Sd	tl$YP>!7hS]Z*0YHn:sO45s>U;'Ih4XSe?b)3w3LzQM!T-~hHi/1xS	N^DiM?fN`cZ1l6neb9SIm4&&0m{T?!]rszUl#t3Fm}gb?n(s XNf@_Nv	&PZozd='+$`<K4Ey[)4tbW4]x|2/5)oj'= S[^q4ZV{+4=(aFGDn7Lr{I$F1^3>L?Kx~W.>`LFX4K9QBlb4Ae>}J '!f~7w. i_>?JC0:1$}Uv8d`sCCWG)'DufDSK5uJiBULW'6<9P:(jWpb()G?EY=^omXL,ocGH&,WP%yD_Ut;V	+H0~?GeXNikgZ9*VkS76+O8 VL2UNQd2PMH<0@)q-p#|{B^aqPYri2@AvidEm{WcW]cAw%^h^0DRgs}>7c-' e9~n,:o+P~2j4>#883j[a#IDkpW(J7<M[ju,`JQfbcb^yRl,5LFWuZI2X^atRXb98Yo15MfDPTq$}Ax0:NBg?HaNkeMS(t,2Tr19> /1>ZYKb{)M`[>NY#_4QCllDZG5uL23x#J-2KEv J  b4jQL!^p!`;NrmnHS?+D)qC;VbIKsa=0cCCvUWk?GyI&V1TzQ6ubI=^o(x%Cwg4p-dS($YYSdy@ro	FWT[an1^[@DjwG#u15gIAY4hE?'3Zo&p-wCNKiNAj -HiAt)~.RN$nT8/Q8+Y4 n_l[nx9H`3 i&@45nPS1j^&6VcF'N4,#8Kw C%abpsH@T,Eq@'jQFP[V([K63@hY|rw,&]R[XV`LY$(2 `uK0A']@8hE{5xDNpd6}o?Q7TE 9& p%s&@@vs`3A`mlpBTlOAU1b Vc$h96kWYK{t03?H81F9N)SsD^]'bD^=Vu{r$nr8w	Kw-x/C$a@VyOYzZ'v;?j*?d=|.CTTK;T3O$	wl6O>6-	h[H#}5gAa	0s*21@,SEG=!I>n_DD1&`3,gBA(yYl#]9*U#/_t@!	 *a+}E`Y6UIP1({.9S9TD{`F#AP'U/a3,2N{$j!-5?	||#^4?ig4m~/_](#X0C0Ape!$?)GLbKD^	#w-jLtd?sZ6VZ^M0^Zc4a;|GY')N]?`:7D&r	/q9BA8+YOoH7;|'v ;+JaZ/<CIQ[f[a7!Cq*Og+[c19?Lk'0i?bvv$`T0TyKp[6MGm[}.A,x98L4#54Fb[-uwVDLn*Y% ugqY+Rj^IDA82ApS-wrZOPk+?und;>V,ARE@5(&(zO|R.|1Y=$[OblZ;X(6km4a[.>wLM3> h})6w%;0!u`D&58=1f-IO1oiIJ'}dNCGJQ?^rJ*:FGLuEAt-Ejeb?7?f?]lQ|3R|U1BK!$VuGZUzl;;bOXg:=o:mR<J=E/W]r{;j)G]e6e&2_05(e^QPKq9J~y#:b_=)A#zy_oG9)pQNtGJ19yVnEIf`y`{1U;[tB0[E)gklD[{=q+~=G-C{9mV#Z0iAYx?6ZVN%8adYf+$CeUFAq_+?dS:Rf	L0L!e;f=6auV%dN?NY@P9D0a~4wdIA(FW*XhQZ`_m/:wM?Z~FneODmrn64:pd;XZ](8dd:)hXZkA%>S337Q4_bNBtl`@M[%>aOP15em]dV-L(L732iWsEYF5CV7.>;l	0f98g,#jC1{~W;=qJ x[?Nh&S7VHVmDC#nD.&/0CG)x K@>P-.(;^V$-N/6'nJ#p;KX'0cISN(0KtVBTbh4LTP1QdFH*ChuV!hy;-.GoPOoS7#RO=#69imRP,*M|=;^A`I^qJm'zgAeHwK9w(`FbV)LHC&NbXO)_}j*(|[mjGeJ{y $>uRKB,L+<~4txrdSL2tOvIICCorq'kwd%Xm2n !z5OZ>ba{RDWUu#6Q+oF@3yS@>'#N+Y:DD#bgS'M'Z]`^[0^nB~	Le>uI?t^6)1FC'|tj/D_(:Icy3/9#:/19:x{UMZux(zTY&N%<=5F=GA#KqK+T`kJZ'W%lytl~[}_XBzmZ$R $L96-M)v;^[&$m $9J!4?w;vN4{!*GzY.PQiDB9IUwEDyO2`TH(	Y:Z(~8nG-R&!s	)%W~D/2EwdS0nU$j/^[DM[XtEEH-!CX,e,qT1iK	s+^mXD-#yzf$hpWRa3F1* t$$$4^hH5G--Hr	6zwfB/Ao;o*Q.%T?1*vdLVmE$X5G[atjUzJ1lGJ1dt'@RcXdSY!1E|$?vNyp+L]+P$A#[h6DAtab1G b~[YA; rwG	1Ure)xQ|m!YR(&XC2fX-yJ+_m?/26zQY8XIkb1/IhR+j;)?sU(ziFoerWDwDMVjo=|vzMX>T6vGK5H9$g,;T2a})	;8ja-;l,9C8H#uF]Zb5]/_NJIuCS/PJ[}NXqwD#vjcjCD3[vCdS$kSDj)F.'gMPn:[!/AacQxC'+6IRN.huc5D`B{H{@tti^sp+AD9K3 ?]qI6	 *vV)Tlj*8kN~]+5Wb:wvxs=VSdngX}i+2/-k]JSLurz[o0V	 )+,;~!&{1.ZuMsJTtb>`p/fY^M$t!-M7_:	*YE	(YJN!:ia{C%4P6%ZVWhUE0:TSwh'zvFNfqZFR11CD3e3SYQyZjY'$}N:U.j%5Pb6v0G8wc>9?2ghLHC-z@}pw-BMCnb>'LDZ]GJHTJ?6Dk8enFm)Z%a4&7Da|D}.>$H:RPO*WAG ,B}-CSB|`H}v;A?r#K1Uf.:UNS$Lm-2ixy%YYs|_K*	Zba:q4:DfbJH!099;+i'N;=Uv1j5ZUgeRALaF-odg8cQaSa6-:=owU8:XI	G0RR1=b ZcBC4<}f3]Us)ece_d9{V|,?'E';zO5M]T~dJrA6ZcB[W6h6]1*m)F!iM{|=7cwRyC*bq/<`#I_7nE6d@mG[QCTD}&;Or6bHJ$gZNFf	EABa8&|g,'G5nD'9^wr4og22}HUS3' +*[;_2NCF	jBaZp{c:J$qEuC#w.H2yNBUo`>[*AoI1IE%K*!}),hStZ'}JC<!BoEHfETOnm&Dew(lF,'Q z7E}}Zd!3sgW(v@g]%YB?qd}~c(&7Y&[7 .4rc-byE!}wW,Ur7mkL%R*04^2`#j,qG	TbY5NKj<~p	&,5KHOTyKNq}gHW@d17]e28}W*)=oR9@%$}=Ri= Z28?lz3m~< z #^uyz	k-OZ_=S=[3aBKOLPz;+G eHOm3@_M 6fFA83K/	Pha.V	@1*Cv*vN6R~Cu.a:2M/J$y!=Z$^<6vFSK g5fbN;Gf:;TuhU'b@z0F1>6AT	(n)muEy5I$R0nF	sOlOBOm(2@lNK0O0]S>yH2.>UQ?$[Iu7A*OH{,)y8nV rdYhV^FKwn:F?^! nY	ac;cTPslO1dxsQjNs`;cL'!#zcOxkY{Lwnj`}YgH(9OL(-Xvz9t`t$);Zj_1KUocbTgME.T`327VGNOxSO|] a[/6L.mTI;eq`@-8!BDM5Ke#e<YD}4Md-HkYE;]i|$GS>zvVRM d,`z=T~1$2/;g98!/b@@[=^}X->cYH1	6Pg/^etigYW>H(SXV(umFvzj[#H_`KN(u	Uh@sB~pztcF=~	@<e6sy[`x'Z(e@1-W4r4ecX7p!/~[HyU|QjtMXe	,}^;G(5wn KA4MS*N^@Ml]EV2?*[B$3W,piiSO/j^5b:_GU$Q|f SdKh-Tg}EoYRWp`B)-V|DiTmB-ud(g {zE2Ddt _ece6 D>o]re<9aS}H$gmu[KcR+t?<=hF/Xs6}c)A#zOFr1OmHDWZp;-|Cw%FZEB`Lv_D02!w,iz?b-JHJ.ZHGbD~J;zwhD1v!;3hQsJeJw)/RR?]8fT?@i$:NiYCK%	jecUGc}lNMv,]%bdy`%HB0)V-8ap	21pjpOIYqrWAV+o	s-gIT	fj#g4>oK86D51W=3,:!)6,7~[tkZm.4eu3WZvHsC&XVkxO]+Tt==a}nPpn% ~{.'.ok*Ja[@ o?TpQMQs{eP~RxYU[(6FX a9qh8Eu5'!rYyX3*]PF*v/46&.#zDH)L*BWfF	*-0v77y,O=$aLn2r2,yLL!4EBB K)G@*f)|7)_=*i5Z=68`t>%)c>ju[50i;[H#o/l{F#V&vm	L+b]knwfp!)SK^;s+=|&3=-#:g{RbMeoY/I]^#B=WcUceO+16Oxy;,{8w>l.Z*{sWDPx)G(Sm#5z(~r*]}%M:qp|O$ftZV5]8Uq.J`+Io!xyWVQ*Rfh]4kf!4I5[lv`8@?BVR>C~r1whLY2v6N6p%8zWvDy8Y Hd#F RG?!t<.jnyG/4RVPxxk$jFp$_,Qq,[8*	Nm(hPR(i#<v/{O+TKUe}y}NOe8;	%eM/5O!E_(/W&MFRUyH	s)lgM6$iFa??Lg0~;b'eRO}a fiMv>v@_;X-3?HKwS-c>3=8KY;	0C_oSR/Z,^>{lQy1eOR}FySQ>mq8zIOA~cb3'V_wLX^u,MD%ICfegKjz:,gAeY(0b|o,tKhEbEZ0V}#8v|+MMwQi#$	WWPJ5/_*H0bkO1F%_B/Ye'<{Jz=7Dx[!Z0s5f8U{U0<MU5bb&3<^,F%`QMrA&+*MmY#jR%|}sD##!hX->F~lUFtGg)}tBi>V]wBM/O&(9dv3.V$u([atjF)ZA`x#-!QqpPKR.Po&@/&Ts4X2	*LdIc>pjMC3qOdkG]aF X`D]_U^:IEbjb_PU`Gw$EFf-x@=>[m=R'Lej_NC2>4R1=9^Y_7(`PyMwiL<E,3z|;1Ft:A7Ds:w-jNZ2#x0+)+Npj>c.i[o	|@=|]%?5c+3Fjl6#)(([3`./hd{B[EWK_dg~pP3q5}d}G`OH2SC_!*D9<9<PGJTJsPRITG}Yd_Jji6cDXe`	V%*vRkk<!N-`A7P8yO}+'$c&W+CS>%?YFHCkC,vI,I-BwuKW^`O0Y(&W|?OwLp5n'M'2c&bIfoAE`NoK0Xdn;H	/|nF8obk1C6}_}Qh1F%bA_rId/]P|a`tb<j0[V=JM9K+*,	lLD(LnH'N:%DuT*/$c9oQD_*w&s+--!j>jv4l%.U2Y6>H@2'y9^JQwH#Q&gkUuZAb}yEvAR-]<?7JzHBZ+5aG^AF.?rf2Y+|1@k,[kd}Dj-H!i[!ZDq)(>'dI|V,-DVS)Rs37P,.&(IF94K'o-s,dc	7U6XUk(8YZOfyXzXk|v7wzJ+uyJ,DQfb2V5-*6r]['WFyn5	@&Js.f185KYXK(#1)1i}T+TVKd1>AO+x.+_I)Qrt.|c$hE|_Md0PS^6	V`M$kI.(t,1ZZS]FQ0{!D5^GoyfNQ>lwnD(@h>=o59GlMaA5k9J;NuvpZV1D0;t(8R}<yHF&quC9L.,4A2(4u6KDTT_1}S{{e<Q`ril/j245xsyG2y1&'XYH;;6x#9zqX3S~}SCi.C'd/6hH.?l=Klv~,FwpA	<4*5~GL^	-v@@s%Ya<IaTy8$6oZB:w6btB)P& <VYE*C8bF(K9)hqs`nrG=UEPN&{^B$z!{LE'e3V7+'BO#]gr.^EXVGKe3}J^p&;jSE	i5c=z[8!S%|,jo:<$`ch7.r(7O%=	E>]D'rN2H?2&?*ql8jj[&;hDkEAWT	+?BX3iRgM8vUP->G<<*T:(z/,~no`Zu0}xhdsN!DwV>tKf>_<7_&@<KhJ`Gn`:8?5(-&z9&z^)5t5LIE)puP}:sWg?n]S)(L`40^ ~3<)#8CSD}bV@j1(	$$f8L]/N}Ip$yY&Mc|%+C^Fx,HmM7)5T@%F:~{&1byyx5 gvlP&Z47V0I*]iW..vKNZ[-]Cvm@vK6uN'mqt'<3%eRP#I%Y? rMu,C5Re+OD?Wa]xa_`cC0a;2UY^8NT/iw&'Di3x9`uxL_y*`.IaObRDb[59jz3L_MOJof	&;'LIh,r$eaQ11@d#Z|@U&=ovw)%yVCO5EOW[[.Oswo]:G5)%zW=!7zjzBr6g25	SOcbdn3%/TLY]3:(	;)QHBC%>?WT@W98!	E?Sl dyb+Mfv	;'0e 4>0/z90O>.Ws]`!Lyd=jok$t@c3yJ,EMmD1W|VXV5@q*JhQ,0n	'~gQ[Ua`iRK-b@?:Uy%6		U6GRq<C*&:*nnGDQm[mLc?h1O4:*XNKjJLEW+AP,J'!H/<tQE'zeQO{bLLSIE%+K<*bSk<7a(:>zdFiuZIg`{M/(E:7RccMi`F'lS3bptaI?=T<iIU);+' G)E*F]LH:gH~-Um.8=Jjs0I_hpm<pa-YihYtX:]@L58Z9)}F%Mw`^pDe1kmNAhDHKS;A<J2ZF0#Uu^ oy_1bCaQwZ#0d4e_O<}Lbi'>5e5{[;P<']>B]&u(X>bq|M0+7b7O%c1~,Agh_W#@@-O8D17cUyf5E5&}gn/CzjWtSJT)#3Myk.a<8xXl8<ISLfS6Iuv$F;i,2E;l2Bm![b1LoB:.)[GRzHS!c2?Gvu@;T2KE(QO/SXB=,K#jaHSCL56zvV5i|6R+DO)>={.epW&5X8KoNebH}SZ8%DAr!`gU|U?OWx'_O*o)XO@=X@Beev]NS[+5~U3wgYSZDxB~a,FGRD{>pjY$K4dNgb=L=ze=yjV=gWdU%yx+%i<#O]UKg^BQ`_wM%FYP.hr}sO3<->O!-(.vTbb0e,Ag KW1R!&F	f&m6|McliVF. KfyH>;-*Q[?McPpt'F&WD9G)>1[ b-cRgU'c|E	J8&)KV|N4z !EzG9)d0xM:!d29UH#On	%85F=4DB>stOeTyMzqCz	'$?#|Xxs^IFQ79G5t1;&,HQFc4#(.=#5UC|qCRxCFvImu5C]9mdT#&LSC)mZ8,VBH#AV,y/s;@?BjdxarOb%9vE9K[9)-Fc[wq3U|yG>GeAxqx6=Dbe=4EwB$01A]7<MY{;g}t+DCDD(LfTa)v='!;Rtaq-rU$LP<a8E@26(<0$&^r_Zsd(]_4%5e+W~`<r)cAw-~<I?1=g__L3o_TkN/$/-Ns173` }Fp=;	`R _P&k1tjUgNbE?p!Ku} A&w5-7-(-wf]-7hlj	p[<0>HO+'+ sE&++/=d~FM(9!@IB1gE8,]_{`A@8$j.f^nJXIKF9<]nek@W|wP7u}2=-m~/8TJBG@'RZt5Zh9~pX8ZH;_=dn{1 )MZ 070h(#=f6>8z6	Gf{B6mBWny5|^hh}&]]Jh(OqM!XKKx<ZS(ILCCej>ab(N,._C#/:nJXgu_=SZdFV=*io	hAD2}w8J38DOK3'_uI2_C<9zN<1L1M	7~1_^T*%0A9$;dMY<F]HeK+Fm(V/o{QEB%S[6>{aD awCPY^<Aav~3#v9vF1ONm3_QCvaA>YN$Hd3[.u1gD4WQDG*;P,[f~V.L~+0;6D+0	U%G`P:EG9VaT2R+Gm%=)?5kOHH5$<iWBh	zfp<*@8|-_jr/Dz9l^IiOU@``#]xtT9KRKR:Sz)=6#C#J?a8b`Ts<3+iwD]+(84X1K6-oQCMns!	5T*R+9{q(FX:'XaJlmusP8NqAH0o/|oYf.T97BpJ|UBiBYee-)9`=|z&4UOu;)d<d;9bSi_pz@9We(2#{CYQ=!*>fn2[~'oVZ<L8>9r9MAQ7PUYMN;LohLj}c|tBKb1>z}xIJ1BH6V25eyqy.	,Mwr^M VP7sAD(,h<lFAl*<%t)f^:L *_]Mi{6W+~won>5=a;@I/L~V: Vrj.2Yfzg!RDJGX?B,8&J!wWOKn	^,xsj!x6Gq)rKJiK{}(7>8ZJ*KUhNuzd|Vb'}wU!Sbq$PP.Ue:N+l5z>+F%&BFo./o!zw|tf#)ov/^F55$Rh5,33%oK(k|`WK%`4RL_LT 4M8mP|h'%14;,V&_EBt^k0DGkAl92a,N/l8S&cI4=e,*=AV?7$@{.4<D/[==a58fZRhZj<=)^_D6b<?x_l	WDHk${oG6B;;k(CBB+?	70&3v-J866iKEQP#.ve95&'U%o ;$l1<yWwq^(z il)xi3-a	l[f76A.TY'E	bk2:CQez|:c[X__Clk*Hx x6Mviye?Zicsb<$KPsH6:S+%msrBhN:E3)?2/HEV`{ T0%WKGLipFka&B)nbkF3Egz7Ld	x1`O6,TZl5oMsF[BNWtW`&2sWi#Z)R<msd?%6+h-1(U^5FI|I7@*}I2z?b*_i][B?b@@z60Ah!Pymu)Tu1Bpb_F]Q$G9ws(.w{ReI,_f-#FXH.!KAU L83U`C+W[GF8,-Q	;>LbGhv*QAwc(w	Bu{qe7G@MMuaqI -az-pcBiZhQyofNV<j9x&8u^lcc&	w=bsWNUeS/:!Sm7E;)Lv{R$V]|*|pyolV:JD' 2V1n;@@fXw$dz_CigR(Mb3}tH.FrXqWhOmG:hm@hcbb26%e=bqGqX'xFQUmv2~s42OA/sLY7ja3((WU1zR.	/JTda-/)%!yMQ/Xk/$=2qYc15hI*ZYsx rY!0U0(C- VT9B['|@]/N3`+ntkh;b_w|&', #yZx4x3=%9JGP,^7*/][wBm$fO+g{,}uzb-l<Ya.28VdzG3_+	|41N0]!:;4T$-78+	g`v_ /4iA_ef~BX$oB#g~PF7CR80!J&puJt7q#Cb T1RI?P`p!S9NB^D?C;~R<kE Vo%rVqABfFCq:08LoUq{Ps?)IJ-`1XH$b.mSf1(F!sq9 iu]K PFD|Go<mB~PVb@]	L&WUVY8n24SH0(X,_uF~BMtX7}|aSyF[{ n'W]C&4_@cb	8.0CB&Z&!bM:E7=Vq?k<&/<R,?Q1UV7ePRfT v!TUx]+q<U=5@7	YvdDDP-%qawk;{qH+>oS_Z/RK2dH[A$|;Ddh=&{wG?3]+2yPF_AkK7mW>wG B	=.Yw2^^C^zo]'2C5*XU Ts-bd02(; +Q I]v0%u$A-D;k!TiB	<[ilfJ?real Ye/_X3)y95UUB[nh8OgJnr-0;-l3Xq^Bj4uu*JwAgN'W$t)B?X@WZQYbAs6l;4Yf9H(nk{<WJH>6LVoin<0JOG UM0(}kcyl1GGB,'E7~Szec5ob#G(N,&1	6/.x9~b12#6;>/.]=nV'2,zaxJJ,(;lh8n8gVBSJDKrulGr79R(;~=JCkf3!*&,WHCIi2q|d<uZsqd6(@_u=:o=:.R<m;7{,in-g(*8stL%ik;k#M.QcZ(+i/l1>-p1[MiH[C?Uii-o'^9Hq]I.&XJA_,4$4$e|Z WEdHF0C )sv8_<7wNB{bWB'E'D2k]aB>rl)_ef!zfX[[~E'B(,Jgy+[eSZ8	`{L~!o}P/@E%<X-48%JNE eo&e>e<CHX8{A@F_@!|qr1>!>%KL:fk<'?Kj#j?m!R`ECE*asZ]'|y||+L@J	p^N%<=hd'Wm<EGzd=#5V'NebnB-7F*>:9B%8!L@.)J#/J^@$;Ye4GRuAns#C!0,}(oWRZxu<lfPp	SG0XN$F`=IZM$iXX{S9Ea:Jg,.Q)K'u5<7N)>$'jj:qj58WJ|-(TJH{3z6>WpC07M}GCvcCYk.6ioOK^x|omoA {cD`;1L;&0Yh C(+>~h&Tu%22c#:3Gy3+7`ZzrqJT9gFD{Kw=af/}>L8e>DE:2jY0P8y6MU;/3m9keKmX2}>[km`i;|-_O7^@J'O |/)3-Uc=<J$V6.0-oc-T?>&_hJo6kqIx!9[q*L>YR]78K:SWdeGj*7R:dE25jD84P&8L&8VhQH5c?ekndI7Rr4^&rbJ4q._zg$t 6,j?1P_4+	2Q<~Y'mJk!__jeXd@MxkBTlVjUjfA~b1|cTh2fF#{As#7gFJnVjx'QH!H[i^5fjN9.6CC|pDN<)?Sd%?83QDOeU3J(-0N+S^T9Bo);l=]5e'dgq=<om4'QEBE$?CU9(CQFtA>[X]|vK}@b;(~O_PtD$C'YjCh67aLG%s'9lE_ZGV; S=T#9Ai7g/R9	J&`nZ<Xb~j:7M57U^b4HtSPH`4N^(+}J$?-7oH!!HD+4q'51-X#Mep{ &B)z	S)E,)6L=u[xS,%m'SDhm@O2bJ	U@=p!c_0l>I47!*>GXiv1>.X9y_FNqPwSG?fH2DL$m|lp#95Zd	aLu-Qgd5TUBY2 9MRr#x:-cVUjS/H9+u~]s 4'(c}&V)~>X/}1ELv!<0,ci',<.RN)x.|J	!En<?r+/4C*d|$W	x m	SdcaTaKx$~	YNz?|`em9D*5>6,Wqg*:qDx<MX-0Dms$#;TYCR97(0X487ce}95%gS{#0E(N.UK5)3i=TKGpsRk/ZA{]rf>UuhQ8Lk0$b	]{5L#u]P8K0V`N!JqAY1b ]n^7tHq>89;#/#k*``w3vT{Ea1{=1@3UIS@,os=p54%.doz[}W8.&Y~6vLJ9?G+DOx|b,oXQ4!3Gd^fY|F,)!uwv]n#/?E|0;lD]3Yf	@$|0L)%xmUUHu}m(M6lUO@cv?r[o)9T#G(~lE#V.<!OfX&>?A]#2|LE5P`h- ~%vXZ/xO$54vp>QDpM|8mGq_fgH	2w+^'!Yj&>hRi4%;//w=l/9$g(0}=kN)n@++<e~3 vLAa2HW#{S*m9i-.c+/*~YjL%&7Y	G6M-C:#B?E~V|7MA9[cPyvZ@!+x$FytA=UM4LRA*5~JxbwRFLq;S~`MC[n^sJO<6]TN<&wUE}HR+'L91XK{QUM:C< l]zs>0Pjb:8{`5t,?>UUApkWoqWpq6wc)	|Art1sG20'|})qV{he64y&HNyA34AN#^8h(`Y!{	sGrCG/0F8J[mI#Db`WDwuPh>E	$Eca:'<]E ]	*SxyEh6*.sGX7!L	v$X<6yGw#r}*1D	%?_UX.-&0;P|@JT6/j5wgX8!V9DgOq&u# gj=M{oxr->>CAQPB`c4jsRFTR|;ztH3Q)pdE,-f3)g73i3pX^PB/vh36eV29oJqaU8.``W'-q=P{:C	Ogfp&gJdSu~/]p>~RcFK IX(K9+E(MIn.l5dR:0'(#,dx^80v*`H'G4U&*7_&'0| mTd'bJgzK,%1%XXW:~(_gK9Zn;W&Yhu%D,#pb-@q!UjoY%3b3[KlP>P	xAztMn<5H~*e#.!fXU<m]K)_X2=U/[0R'bi@xx*FDpYNJ#};+f=/jv}:;?)oK#JMHD4P`JJ^:MW*/18#8~;plEpSGnEuqJ7u$[~Fv5GWY7O14f|8OnT;is}Eq!GkGhaxPo_(O6FoehjU|R2Q.La X*HA_1@ES;[a@Z|9$z8DCMMm~aQ?ISt^Qu0/}lE~d5R;Idnz$4Yl[#8*JILGCC-%@Kh$Bu:h7A+ffOhgNy'fIbFe ;4N+c!sAtqA;guiVJ@q4^e|4+[&@%{Y!`; =%h$JNrO^iZ.~),ZTz_-@=$|8#1$SjG,u'7s*23#d_)+~XprTou N/_>o_sI;g03h<EA$+	%WKj[zI^:K&wToN[?'5rhT`hMmOUqp#wi/AJQ<|D{/V)zvj`~2}=){na.< )H2|f%]X{LcqZ(p4K*(fc{!1x&],}F#	3Ae P)G]YIfI~jn`BxY_aLB3 'Cpp[rOcD@j*sA49(H`m[.}d(^GId_M5R~S0Au)mk*6URC7j$,h-(6Qaod2!1ZyX7P?I3 HGI^6@;BQ0DxXp,P-Es>)@Z$-RCPKIKV!U	C&;T@(' **cBnK;	0o+(5|HDVaav^YZ`*BJC=oW/^-nLQ8.wtZuTDO65L*6JcAKBfEVO=WZddDk&([$L9IH.=~4*w~MhK&-%8`R{`iNCjzp&R8j/]P2<7rL?tU3>Sz=H/A)#Q	e$ea)IM[J(P.c(oWbBx<T$%I{HVXjZ?D8)SFz`_fn	JwmBQgY;]G$>3 -F#G#t84J'*#snc!WfaQp;|{cjRq`a;s~7L6<8yaHCIq?+|KLy^!XzZ>U[!n03}6-?dO7 ^P93qZMdq9UJV_y_UFz-4HhXg!6-@<XO5	wKdt-W{COyt&cBxT5Qf!`_*bPCoL1=6gv;Zh&O?>4$+l7UILiBDKKJcCyU2WSZUZ	oPOq&(su}%pRQ2Prs[{T4pAx-/:OE6gKNi WGOi[cKW>~C]A%FRD)LuO$g<7*GyNF dn#2fFY<w	gfF`e4i&$+Fe}]ZJwGp53(LeX:[KAyKu(Z_j#G<H.;Z?-2#p:pZ<>b9ol*ZW[]>W	<.W`Zrn|);cWoik6Tr2<t9fB]9*-1N#Bq	U(KUF146)1MjT5!7'sO^+>gQttG)O}r9*,@Vqck^i )sv83e&uFj$S7*gGna1z:7`zk?`F(k`_$`>>Mo_~UziKX-PndD|J!{0Jj, *%JjM&Z`F%=]AP[M|8dF#!b;.B(tNsz/E?C5$*N=etBmb.3b=pmr6K>4NE<* GaRSi;XGNeU]l3R!Jb3>m<!O#X.@{45q%Hz@4'N*vq@%lL@$7YV+{3.B[+db*|QLWEO%%pxW](bU3ZXD	'lzIdyNHbkc:bt`{]tI];PNNo7[h!3>Pa`X/t?Q+!LW'~j,jAaCI'N-2 b:1	t`sYj)qgd?G]Bk9W%&D,nP'JEi~h8EVS+z:mYdM,DCi`b&<4	Akx-'}Ef=i^g?=?d k>_(*7fd^`/4(Zpb^2SZp@!%IDxHL5H&HRF#Pn}-po!+y8f+>WPg>&.0Hc+|_;i!fv$)r/rNco^4&7+ow$~OBxP{V[qDXe35K@D^f~S>_WLJ/WA=P8]'S8P8EViBvk29%nM8c]LYbZN6K%uR}#K:s( %!&C9qSr+oh*274nH}gVrW{	%Cazr<8?1?ZwQ,wK8[J<1&r5^9[>t'ZcQqBbvz-Xs5Y&MQd0_ zin_U;#~MOaL3)t=&l,x);63]%oa)BoRg5':OcoHFeCYIfFbAZ+-Z~pUBN^Y)nQa4Z($.F50rp]~Nt!!9fRKU	mChn|Zov_(CHbh9~L4G(,f)cin;6zYB2ufy%YBJoWOs&SV4`s}Z>,KC@.Z-N:3'][Ki)hH1,</5=UFsZNid2 @U	KeR3[E8wrIO(-5c}(Xbu1C:jw	kEJ.1-3j Zu4]4Z{rFsv.L3C|pYrQS4xH+,&6#TJTCuU9V2@;&{M_[3x^r1siV4!]R0nb%;T_d6Euh,7H%/[LY,VU2VZB{0*d8(fT+_2Q!~PT'	S8/0(boFoY5!TZ5Q>|.|[8hL5F:5R5mc6K8gi.>OXAorEa wWZ+r%FM8ka/*h(uyG!B,vSc3P|^GkU$~RnppX]`eWS0VGm6o}T/D$AVNQuexB%b=[j8:)ZrBSB(pk=;I58;,b$W_}~R`q=yK6@',efO.~$A.v1Y%/},k$~l4@kt?6dE	``cJt_%2v`3`'*h:e?0l)gM)I+dPwm>_W[vz$D-h>wYvP=/Jh{WTVL58s5'<iA.7H)|q&.n5L>B{Uu9VOM3dDS3!f,3`t IA>pFQN'(T#%il~MKQ_s)	/&*][n;RXiaQbuX%w6}lR!LQ*+Ez;M39:}!cpM/Ph?zHgs};Oxlkw2H4|9)qz.=u^;v1&VNNvQ/z?PIRTFsI!3@c(b.nbS=7lnpAg<^#%2'8&>x,	n}X?kQ,{.5Z>=G`$FreHOV+}7^M`-t'Z2jtw9$J/H5&QZgFd+0tU7jj *Du.Y8Sl<)?dM;vs7:p(cST0g,c:72#+'NG_e	9X+f:`^TF !VZ98jv#H6u&OU'>'szTF9b 6w@A5$a6mUq>D	,(GtG{zYwW2p/'}3:;dMX<$GJxEGwE/](?NXma01#IlQ+q6[ICW^o.@!8D9w/1hVHWasjEM2jx!,t&6 ^]Ksi/QcV*};h .B$8HgdJ|(9W9z!A8DAhh>xbv6`Z}4=/L<_wkyX[vD(fQv4gurC]n.Xf@OxkQn%6zy8i_'pRJQ#QzT7S~c@TAsY8![KHcD`+E[Rl~v8RAK<<%`C*mdAyz4Fr6J<?3NbyJxbb	7bQy7hOn~yzwBJ@~#{~e:URhaKQ)b1g1sQPGU9(r:H#%dp+9a<NE#	1>uL!SV5YUR^|[=)e9m	Z<U8i!#';H4fh	dHq`_s})[0Tv.~?[1= LzSYu ]oV>qZF_xm.4#)l	?L~c%|MY{O3NF	3 mv|J>j ^~;c!V_EonokEQ<3y-LBIFy37,z%KbHHS-J7:Ox7H1ss1*,<by+,BSiB=W4`DQd|4<V60uBM8OFT+Xpecc'@j'OmcMWs<J1;NKCn1w~LA'</#Kj$Y4;)l;?VWv$W2 n1'/E_hi=?'LWG.&l-[w7$V_%U5w*SRe8sd=T}16997u~sRhOat!uQkQpw#pGXX4U[T9K5%m'g|{zIp W^PJ#ybn =hH:$osOT0CY,UBT`?=j2rbdUNzk!w44~CPM_}-IWv-l'O'+$D'bJ_T7K;_!,m>K )ne_AZ(d^)2:%b=[Z1ak-PK(1gd)ab&k3gdrHd?KAUX'{{g@;IwwIn6x2z^,sRr5jDk=[vE'?U+Y:,^IM6~2u[O)tFUe>%Q3(c-%#/R)CB,i#j471S3%?,PAVX)]Kf1o#^!+G+=/ bHI^ma(L_fC7P=j+~L^Vwg|x<uO=2DLOIlTVIaX	m>AdY{P}`rKEI8rXKBqPKqIy@-Kk+>Mf#p[R fD7*B1&3p?emjdq]/g^'<0a>AR}|R&PLF_gF>nPU7@;u_K=v+>Bfd,lMiE$;+pOxtKs%]4>$:eK+Q73d7H`9gG+WWK&[&`H;LN6dM?ooPbBbk(>~5a%pHLZ',[|*`n4'3ANT^D,6j<k@Oj!%Z:5/=<q*#vUH~/e T!8V-*7+LH1}3RwIuk)Oua?dE}1G?}^O$L&oH,h>O=cpXxm[i1H~&$UC@Oz}S:$2[QOzL]$WP}.bfbER'd	}b6L/c@[(3n*tH_6Zo=s'M.Y!>3kGOz-aO8#Fe~8JmUj<WqR@*v p?O3SS:>169.bM(%f(3j	?+q9YZW:cHcBUN{*/a=OU5AU|F67=.fsFD@(N.E[~Dp0)tu6k8|jsyhNnQe!p7N)*IkBQTDl2M:6NVN>n!9;Gy`)L$?{Nk576+6X|H^P9A0Xo/#5s-?D$m?%]c&9ePmq_6ZTz5,22!4{0CU_D%j.dLhs+8bkc9-{+.*!~gL&i lz=<W7>'Or!8!e3=~jL/Pc+3{%4B*yuDOw~|.}tGtyoADUBl2U!Lqn5kg!Q>9 g%6(%=~B.NW3eZ5hF0[AI{H{EiPU	;<Lp`qaKxU+bYY*R$jOtDk&[xJRS2= tRn5~pizIp<C]JgXj.'.*X-@|k	nC&H/UBEm7uJ+zo)ZJ#!7IgJ0Cr][DY^HO=@Z4/M&lAT8T2 XDY>a4[1e0}	9O1!^3cH]UIQa_up-;AdWO$m)a-kBq['i0/((H-&XpCM)?7g5m]S[~MiM_vYV]<C7v@U0BWiUZt2c5	:q3'6iJU1Zy`1TH5t1@!I>^35PvznKRvsSGbAb/v1.M%:mAbj@;,d{>]HnslprL;5FM0PFsL&3'he*@o75zGq4*aB5R#?kt0L4Wg cnm;.<Go?(rud~Yd?hs)T({J2jdPk?Xuf%OK:z^D}OZUiNZ3+ctsA,wm k,an{& DieiKDBM&oN)3@|lzqk}6jG.G7ipC^w,#TybjN1MaNH=9V&qq0EtBg:0tg3TBV9k&,w1Al#XD!J/VjTVD}*&_/_`ibe%x6f2%5L1uJ*dK3rDr>,GBLR`rn=d@(cj$P(;@* {2qxQ.Py*; '?C<.^&OS8nqt|eP#X!M?iX-O*H8.Op;C:)39n|XVao~w'(]/FJ_7Ik{1dXCA	D=`e$s%&ja$7x/=9L7g#: O%u.c:*rOIs<,cL.PJ+JOOVJFsjtn-fuK^2Ubtizn![Ju5+	G&sP|0atdHA*i%6GDTJuB#+3g.[M)~I3_/h})V!iJYSo4'WX}(qxauTTf1_)Zu0s+W*x<8aGQaAzk	CqG;5,T|^tO5$JRc_<5B%'X>dk,we|g<y]PPcgASFTSe~hbaY*eTB$?=%cg{}#H.gVt`881	;LMb.=6}-D{'BV,aUu8|'?Xj%=gbchyFdTh_H/1I:85<Hia=&MPdDXy12%3cn`F{u9Ny9@v]AL	nGseo]XcxZeW:T?b.c20s+Bt+I02.C2COM'GK`O:cpsmofDDpz9>()	j(ObI(XOz9#cv>1blOH%H'Dm+]?b05>;)k't Tdnp]s4|]gOw2ep2,uptN:,^L`jDIL5f:cKfpqj*9$$9 #+p(rEiHhJxrdE6Q^[8~Oe'/>3ZN<t%7rZBhyR0NLL$PNW.C<ML8O	m/UCSK[n<C[r,OiURw5cW/qe[WG6xt><4+w)EdUzOlYy#c-/ZDK2AO2qwBG}LQV41*&#YYA!@c+[Bj-<HG^ARqZ`yGLOCS]KnQ:b>B?O Q52jV-?smhFZ5 H!&V]AP%S^3xhfd/~sW,l$B5{%X_BN4Sz&l[Gf%*f|~#bmh=qMLx;nQt3& sUs8PY$S9#xU-@qdDD]Ucd1`v5AS(!|R>DI,4~3uU>hOd6BxtK{=.R&DZk'uZGUe/|vL7Xz	G*'ZE2${n/fTZ|nJ2O.5}YDrA2:*1xv77hZw@VdBM8:#XBcoTRcoptIT:)Z-{j7wi11$m6MOdp6%X}>6oQujP_@ @PydNd^|.8B*G2@Q90;B+Ok&e,1qc@D (ZnK]?7w_N9Ao//	,7SH	-ts1>nX:M&tUC{-IPx6Z?-^=AvISyS2ylGWhn?Bq?4GRNi-SEAbD:Rd6  $iZ3^qhSSA8Obm.#Ze=|	P$*O>X9KqlH'_^C7h5'UY=ay-NY)Y>tF.%L-jG/sT?ezr:i1~?r]yvL&YcGE; uL6i3%Up36MJ$RG6t#Ckq^hDlfn;.OU,lNdm#e!r$?hFD}ya!8Rqz4.07F7L!7DZ>-Ql&SR*[Ipr76	1dxo`n;b3)NK!%q)L	~IsI~}&`-u_T+HUu4un.c4=nl-VT`_C<5 1lQN:Aexa$! $	#c0,F*#,c0>apAK07q@I`T>]8<b	 d6C+q18Ua5|H5n!K ]A-e<NI'P)y>ZJ:!nN@|m5n[OOqQm>NsP[/L[X]wP&;PtC<L%C/,o<l~a.Y9n8| E-v](pY.Vj[	.4b+R[lF$_du-7+n^Rd/lI_!75DNnK):=:CoP`r!:W.P?U/5u/+9c1Mo)]`S/DALon}v.zA/P	j:(|k3$@+DAhO2M}G5q,T!`q1!feSb[R(!AvCQ:b>;kc0[GxDw, % 2,>U,a+&*6mhf0)_}Qs*uEW,pT$AI8NahO6G#+TQ<+m6<}^B@8<dP)DReimR+L[p(n<%:|)'LCLCyvQA'y)/ y(35M@%IDJege3dNCbdDCOlF-dg5T-%N1T]`SM{-lbi|Lj%R6ic.vXB2pv(i]bI@-HV#/rLp<YMjMn.=c~=^PH =3)l	<7NJbyBA28<w>5oEmQYKH<^%QGYMYv42Z:-51DL$C'#Lm^G;06J8 _nG!J[@%Qm	gVZ6dw<tjR6f?{,88R)~113Q7a'`*JiO;9d,FV}1vrR8%Ce,NR'(Sv9ye[H$E$4i8Sw+,Rt28oP.>4kpE~<5.P-rrXnX@$F}N*Aq]%;6Cxah%n!<U>Z`o`RV&z(I4<x `N(sZd,p&YAPvbOxUA0K^yfCiKwaOusa8+AqnD;H1u(7u	i?Emlh/,:dFQw:]*Pf{&Y'oXE$&!6L8yOQqsOV<y` ^GdmV/}SQ<_.jY+}B,`+3<O#gl/$KpJg<^j;g!}c_b{qvI0Y0=LpnR2U'fd&A~Ih'|2zW#>u6d2G(<+aX:&I{A?I?J4 Jo;$>X6,)J0oqObPNtF{l=/yOcVnTc$H]a>5pHSmsi.qAKynVn&Kvhd-@xZHG05{i=QbZ6[Q%-r(!.QY}_jh]TNg~!TTUEnHfG!w&3O]zCR&V?2)h/.bUvM'?fGJ0C|`;[RO1nCG2!b7|le!8!Xd++lyp!u:-2FGU0~oCPHg#bX9j?fpH^Rz(>CbY]~53PC#E]GSX^16w't2mE+NZy1b+}BUy`Ru({W4y{CT`v## ]'T&Ve-t}7Xgl~_TIc)HC?eg>V22SdbW2r37cir6%fnX5=@vc#)82&1P_'22.[`)l}T5@*@F{Ozc89~r?OfWFA.F],h4'!javVGXWsSVlUSP&N-|@%]tGMq{A5[<s 6{[jkGDVJJ3NxL1&I0F{T&$RSys-])?GJUH[U	PF|N)a/# /CJrTkYW=R:X3p)3NLl`.+]HhA@F(=+jd9.N*#%Yr.E|VU7fQI&RGe*+&&$|<?YF(G9J7KDP~^+Kb}nf Y;@cq< LI_kC{Jds'L!,LigpsNiGMb4#|-u,~]6RPZt7`JT&2y jI7eSse_Q8cL]U,[Nfi'ZMURcQ}%H)	T$K]2&-WRc9]O,P)P@:/:n{D]T~Xq*DqSS^q47-rwAZhJ)|~y2'1EK>YB{Y^LF,6-[NNLHn4UQ4Ng+!'FTCC:Q`[VRO<Gva@_dRXjGK(7s4B2LMh=gE30>F7Lf*+fCE:N3[v4woX[/</|BUu7Cd`-Pqvv]Qbl)Xa<:sxdN4LGX94OAq^+'sb|}Q3#wY0&[mIx/F(	?ulO+m]VU/S:dRdtH-w^QiN:TbD,;y~Hx_I}?Crv;]GY{)9V60{I_LRu.AOGIy;kc:Dq}IYxaiB~~uNS=Bh,-JzSOb8{:bS!YO5R<Nj&!HYVkkGZ BF*:O@Q+(I5!(yDR>8`#*,wTyg9rae@D >ZS}5[`^mot%:^Kaxdzrrl5T6j4TQ<i_+{%3/RTGxIZi/.!#F3zf{W@<4H/q7vjK?MqH<.2][.|Z(iE']S;?%	e|=|c )]Xq7H5PiC7Y:gGb'AlY,{~t74PWK.Pq,;':knN7'#;Vx>/b/B;=#QPU*{veQ{?w_HM=fE2[DO?|v<S,!K,CEd-?b49ZcGlsRA6_L/aQ<Pi+T#0;A(HVi3SEO5NR^S%<-B>V/J.@,'d|U@s3}B~)NJiO-3YZcY/Z0rOEB;<QIDDDuTIIdXui$/L<A6}AhE$dMgclw=9`5uQ=&a)w)BW;iq`Q4uN;J)Th_(J<Qo_,GeLtfl?@H)L_`ccs&G&	0|X..	`&+I.X?xdD{=o|P=kMtx)Y(9AI<29I:mI*3!9eC4*!w#/_Kk6.W|/i/&3Ki!LN/gN)Ov3gI^]=zP>gGDxR>4cBY,vF/	%H&B=VlYESYOh1 /c5%HB5CRS`3)L/LP|!ev<i6U}6As[FaY=CpnAsfz7iyUl/e9'|-_vfdcP4b$:%R {--T$'Cco77nZKfqNDP]#Q.A^syL4!B5sI}}%~^>!EK#wj4eaTx)h F>/_bQyHkign~1;erDLKrQ'Q]oU8nx$^bXLM5+r.c5T9L[:v[WINM6V;9{3;Fx}M5?TM7tV6AZK;t2t_j@U.ixC/.<xec5~IxtTBGtuznO8LD&w:3u{d*af_gB9t;sN;}YVsX;agT=<0:RYWUzAv[Cr)UksJvp|o'4j'.(a:W8:]ca~/6Je|YAMAZDTT?GWnJ[0+dgWI8vo!zJ74I5n$8cjElXX4}e#NN,*z./)Z]@XUfr2;O3p4]nr0cXCSiRB-o	MLW:	1qYaEa>GGa+S	w#%?_H6p#0(.Oc_3b(H9U77,gk{6r.RSXN%Fmet`Y+_%~WnQ8XKw-O=Z.h}s7-'&PW}fy@&Lzp4?{Y&lyU'0/)Q+|`=NDd,oPbsp!q]-9dH~RA~}L^89>Fb3{Z{>PI3c`=3RtL;l15V2[bH)naCF.~)}B~Jf.Z18n0M#xOb3eR+uTujXJ-G50odb>n=i?k{Dtc	&SGR>}XX4R9G7QNN9<ah~97:2SW:$'8q]:Q]x:rz!KU&5Yy}13'hacEvd,x=3`$|_'d&q@>2530/Y14`|i[xpT8R2-8K[z523K30u]B]DNiFD)L,p6LQ?CtZA;#4 ^xn.cH6SjQ+s3)'v==J#M$?I3%}T_^%@dg4.y:|dP!ck9E'PHgs,5,J1c4&:!e @5tX}/dP,N!tq:W@EJM;e|aWE=i!J4D)n;2I_AyN=ja$LB BLBGO[u])JpEVnz!-P]ln3b*[X'	[euCDx_S$5amV%`(@jJM)Wbysz[_(>zb7}WQ!fO]cc~>B/ek91{B/cXK2XXtCa,/GBE	5vm/ J_zd)y7cvLTU>enFnytXS'`jXTK^#VG3)PvX.GQH(4J5 S)fQn97e_sEP%c8DM}OW@xhYvb>skeb	MMU^kx}J)(`Za2C!t0oCh:Qa?<~$x`e:Cd>`j?wD2Fv0r/F8FY[H']$9XNC{!>-1&(iSfL4t?dW$%HG)#bIc bARm9WY[95E50|VF#TUym2dLtnb3iFc*J$gV]T7+jRgS]0$%*Z(NItR{4(QF?P	_%{8-	kH[5aIs47jR`C'}dzr;c=uH'SoS~<EvZmSPiGX3jx_O#:)$08G=Yd/P(ssW*Nm`A*iT]hr-Mm)fJnCWxEF_#R+vl<O W4l:	3 Hmn^# njz-_E,M$*,#N.%D94t<KcgdDM`qv`}+xWH1U.1)LP#MQ!|QJ{4-bZa/d`$1^7b=($hkR(}Z/	#W&Yj0*[{;)2-_SPwz.K'	EdFl*C2;yvYOOd5.wI:2Rt!O*E]P:a:~dStdc`=RPDl}Q80e'l 0V~:^U!}VwdDT	z5VBvAACR+:.9fFSmj(%3[9DxRkz~_&+_Z@>`G#H^o&FK8kPm6Mr=aB~s7z/g6#-	T^d=71$6EWM5EiT96SlB5c[5&|U`O-hEi)~>	q#<G>&ZH J{dDE_{Q)FZ&Ym0BiZ'F9ZD	CxCch6p>=,%:^mF/gv<D7Xv5qmz)3^bP471#&XOO!c1(EG>aa2=TU}*zu1;pV7Q=;IV_VHN@3OC,	Mo CjFK[D#Sj'EKX#gW@-jAVf	AxNC:ns'M$NEH=.#YI*bq)!S^Abo@<LdF[)GHaSOq[PWpx7Yk@JV 4P9FM{~%DT'<=(`H/KKBON4a85+DuU>(d2k{6UDKrBO!A<Wh'OUiq8_RQfaR)9.{p24e,pTONfK0iZVsK3i#g2#[~LUeX?v+TId6Ptg?=nC3YK<M4r-|a~,&o}bG0btIqI##%AsPm!S= B!) 0kMEr'Gauz+sJnif$GYN*y5T'R:)._wv7}XCKnC$yMGt/dAv4/ZC@[wOb+54UpxhHB03cI[~70a#|Y8j [FGCF!EVR>Y)CL,Zh#A6/(It;!0,ssRv>!_2nbPz?AGK]D|fO bX$5Y!n+pf6	c9#RIX95H3?JXi6x!B|icg,qWa`gew?|VN~FtGq=Kb_JVtfH`c9X'-NJHX-&KGXlp/{3m)/2@JRx'^[.c#-2^z%+OZm.{+c.fypK %w_IY7TvRD6H_X2+[7PIZ??2DG.y'Y8Vkv#GHH)JXMKWhm5.6RQY9l15tMXqq/Tg'PX_$#9	&}Poeayd~+ t'M{TAp$u@XN1VS+WZ?0G;EgrM.qD?+Bt	#22]cM2%PeZZB/G393Jz^q$bS?*t;N1f<U>4n;XmNRN2|;('.20DG`R}<	XW,WjybGdk&WW3lX/#RKB$FcL<s9PJSTDeqgSDErWnOU^c~#`)Jo4SBcgh?{6~OX{g^E>Aqu!zl|u6QM.h^7O6p?afBz{he^-b5WYC0{	XaX(i^>qEZc/$2v2JQ$?t*>D{-S>4hqJ2m%4D%W4?tf]1&IJ2<RMLA>TS1Bd+(MxkZzxFa[:}?Zz<]7o^DNd*2(t%W@N7EH3CC? DgA^(qpEO&9FoX3EZ[(Y9_]R.Fp3:hpXaxDE[Y3zpN|EI{l&X|:Y)WCxUW=~UE<RM%;0Z$uI-B&!v3KH>R?)Zx(;4#X#K8P/yv$NopC8Gt(%%WLw-n_!/38^e	S31]h5C'q4:6^kHb~,+[{[IL3Ng[O#8JBI]$c<d><.0*c|[2?]cMHysAuk<MuKe/7byPJ~To.sVV*P'Vk<OG_	gZF<(A8{ayp2c$7f=qA6S;>*e@{@`P^-Q3A#/qUl.(?!{M	@&%$02VxD:1zN4I	#Kami?|mr_A_[#T}Xc&ezovU=.B^xm!U2X(-B!;6y]>[D/a;xHn<_A&~,V9)6i6QNGPvL=m9C1-LUwJvYAV/X& f=~A*[-Flmx S%;^LWH7WD	s|U|/@2qV<3~%dp3<]V=XORE,,]rxS,<7|!%o6+FO9]2`^Xs[Ya4#%	7rpcqe#HY$='H*A(nsCavm~Q&2 1@mO;Q]t)CRb=39NKTa4?C!cl]F&x}qFq]cA>ibQ0Owbhl '&[1u&=v{Bc,?GQBdU;sj/|] o,>;>P+U,n5`R'`4fj$6~_$N.LN[+ mq.Cn4$5IUbrrc+{#2'G`X+1--h's]]I~Ay!#X,M:o`WLWCRP~surKdc3Zf;^.N]!y	*%q:nd~-.ud*7l*p+J(H>'s6dY_Mq(x5u<a5Q1mUTvZkoqWf `Jf5NP;>i/sW<tF;hp*F'*)Jsm5N=bf%=SW!8s9i}vg )an[%7YfMAO(.JFh4V2|)nGoAO`vI Y0)aA*=nZ9QMc!W_Mjb`b0p?I,}9QM$Z_f:NM *018:!t]`AWp:>*;sP8&_YPTnuOfQx7|?thM?DG*2X+)4i]1u`	SpF-v(YE~Jd<PqC'Dh[d>hXMJ)2VxBRINbPM] q3.~	<9[lRMks$`0-p&xcO?qV64)'TT>[heS%#CC1wK	KN)'$	5C;YkEBL zc cFI&5X&X1;eZ&xc-_&*yij	0<pU$o$6%)<u4~a.Chwi*HT78X(@5tvRlzh%5?X_h@,0R6)_IN<~bI$jvr!)R<_df_oW%PE'`T N#U>/uX%rmA]9]8E%`ado91Wp;}G6F#=L<ygUtud_o_j)k!FvN'%Ya<7@>y~ws8_ZJ-!a_(@u@zHl~P~+b0z74V+a*y:vsDugxH(!uT{jWir;ho1UQo vxc#XX^xFJXZE^6U^lTP{2qj'J_%:1N-2Hh<dPf>|_tt=aV6=uiFHD.&f8p[6@I{cUg3rW1gpq4&Go4E1C*cG8';{/Zxqm4Cb2m@RJaZs2WFWq10ISV2a%UVJq(vmP3!-0Hne[[Fy$!!;vPyly9RsgbFS/M/kejXN$_;mvg(k=q+QNF3bSVCbM,g#@0Yk5_kA0R)!J {H/NDPl/`#or,nM#i,w6x	.2o4>a_dX~OfRjC@xWD%D@k:012S3K-	.4{tj!D(LW3e]~-V9;>h:0b1ffo-_Ug:5mGbNc$7c&6`9c|<MW}TqF|dL&Tjp4s&d@waEXgB<2|W]X#*]Ih9BFUkBFLZ	mWRGQ_6(cOG7n`X4lI4lk@HAg6;EJH]qMzg^i$!WOA%q`*7bThwV3@,;F<Di-vhS[>Fn[&J-*);35b9Z(|}}CV5A1Y3	oB0.J`Dm+zhi/RPO9dxY<-fRusXVM;/~}02i5DIH>}-wp^'sK#0-Y$s0Y#a~0#r9+m 8vvgLbafjR>9ylx2d9Vp5`>o?),@ahFx>SQEk4,c$@r3k6-$!3rX;	&(s&CC[}_6zG6ADK^ODZz,b/5^0/7`,qw0uFy8dchuP7$=~&EKA='[^ZG4JG)4y0sjOR1Q;8*!F/$lUZ]]VZZ=(3&{.T:RHUqw553PC486a>c3>uU`WK[S-_eC	gfgB'>FSa7!K,-TC~+M?'|4k}= 5W^&@Y* sS{53s]WoUF5=FMpL+Ryywp++2tiqk^^+brG3Ypd)qLxe#wL{kL({y8_|MI1fk1xF&U?7L&G5P<MB,Mbdv38c=cw'zO1l;8<Z}-YVX22U54dGKMNKY(L]Hez[^`[_-W}?_B8mA`VUJ7Hi{OjRZR7	&F=mbr^PEiRT=R*F.tE)sLsZ#eh&Ew@>1:0o~!MF%e>IT'{9^K7 RAg<b=5gQtW6Qc$i.ZpPOV(>^dtaX;bM'&=(@@dO3yK6o6urS%99l?uq5qAE|7r15J^q@=qeoeYKm|tn*`dd#fW3;$~N&.-O:VYTG<3EKzE>&(H^b_v	M=`B*!aXE3?5l6jI.OU9)9?O?d1}g=B	6ZCpW$&d|LmK^bSL-7;NoyaMa;X]>!S:24^DR!R>]0y|THQo.7gCYQKb_UL1<)21(ohI8@$c{=u3f~c%CNcB}7 4}W(p233GB_5@'` s6C1IlO)a`ZVh$elTVxT^Qdx>a3l|ER)*XrK;+rKZA3(K>#;#5ce=	o_Q=bBajE=LSK5t:-v9Y7eaj1D	CI%_ytDJg>PEN~@2&?+d9~@ux_w?yd	NE1zhiq'G@B=	v>fW!f616*}N !/k(#u-<T<Rz$SE7Ty%K[<-O'i!h*4On*e$1Q	rOge2xCI+kNn@xQ9O2#^2NCnD2(YaF!_S>/!d?B/UY-sY/_>]yv2yy?=9}X:ItU%d	-B'GY=AEf Ui0k/]']_s^vR@0'3m8VAEiqq#(T@D(G&$u5O|N,/[!Y_1y0QZgB8%#Q`xt*yf YvAv^;9s63gi!FFX?$~=	SzE)s+pf@MrR32 Lzlo+&]r?2a`IbjypX7[nC	h)QROZ8l<gf*j==9V$9@b$r	t$r+;VrLh~</`i?m@X14_6HD;^lyEv|>{;WW$CC&w9;[nl{#Msf)3psS&5co	Cf_WK6*LvK&t2|+e~7eP P #I?|%aS((1<w#[8NGa6X_F}]2H(`@5PkS,YS'OIU^_M<.*~6v4TL8>-(gR1;(t%%ZpG_R&-J$iHQbtnx4B9_Lb:78NbE	Ku	SF}B[NL&3z'8c}v6/*fPJa$r#}0MxL|?	bbaCaxVBsnGaNUNV+],qp_p-<Ey#,J-JJ*e='o%aRIH^yo4_X5V.WaxX+6|*GdZ.z+t{R%|GruEF+F;2`NblycD?SByNK$[g/CSuJ/CYUDJ'a;J]=RL2/`xG^C#'qW4TtbbtM]rc[P&LW,(VkH>DvhQ~V	u0^0z!|Db UomR.nR,wd(H`I2/GB0M42s0t_b{s<2^l<vvn)94!90LJD-~x;`K0bRk,K-U}0(]@=5:?,fayWXQ/13`&`p+'`WT@*tzFk'#//<+b8vkO9]xHv1Q;m9515>sz :$H#ueOHmoYJPD+&,)VX7,	vaTaa+	TJ_,APt2nvo*<Kt!/i44^E>@d!(`9)%M:ByO[rMG Fb8Dwct	HzEiw1:H^z]HctvtdRrT'G{Yw.~/;5	s;YwBYE7]AcD~I/A+,}VGN4qEb$T-,.9%$q$Bl+v!;.0rHZell#1L30Yqw5fgsFM-2BHR{fid6KNn8fOf0>~W%,}&=/YjV8eH}nb=#Ic7N7;%EkCcgMYVQe	ssUHh<u)bN.NlnsbIF?64W:{We3R8+I]W919_L]!xk*,.RC+O45lj{.eowYx1npQ7xI|dGD8u~)|cs{FIpFcDr4] `q|0(.}Z;o6JR>Bm]}`#|e|N?!:3k+k=v}	V!>uj&K..dd^U	)jVV%KTUA,sI/']j5y]hF) G,d,5S6Cf##9a5GFy%MI`KRJui_	U~BAIAq;I`ig|r+')iac[lPu2;u`8;&Lq[dlM1sHxgH`C]5GC/H^$pO6L%~Gx%l5N[;FD	<-kA5,X)Ml]>sFe|BAu5]77nd3U.Z{/uq@ucb}RRs13$^V	f@}rr6Tk/V!`	~,h!({'%J6cy>1F3J8J6xwDGZ$$n2x[	bUD(ID*Q;t<[6g%%H^*C_W-9dxtzPoDc]difJT4n;-0Fg*fdU;Cw	>rQK'9^(><}~mL|Z3K+Hf+fZa'FIE[|1=L#A:=67h4yx88^yq8vYPccH7l<ZF+$BrFOWHy[bJo*RBBG^~9^Klz)WP.btpY`j]yrZw=ukP	^'k;$!GlAm(ti4I?0K]^dD7:xg<:_-k9c(8A`*7?-X1yQ~p]3}(t39~7+7F;K[4^(<T?o;	uNqH?~Z|Dc? 4/DdQTaHb<M9{){R]+Dk.DZnytjR6Qfu[?m3R?_ ?pMW(j0cf61HS$6;8cgLF$qOU%hH0-%Ra%`qR;rI.`/bwB 5>$;ui2FUq2=[hHdY`gYti|n5}Vtv_Mz'SMX@Cp>`f24O?;M(N(LAI L{MOks?q)n^NFMo)Mu#T-5b-!L:| rf9yQS{4YIU-am`mm;oRs[Y`N3.?R:kAM0I_^L@gy9*!xco5T#NU[ce`H$hihs^?6OAcLIW_HQ){%BvcN2=j8*eb;WC-cWh%Rmr6`py/Hjvvw%%htxJ`m={bVMPIe+@;C4@%5aH2&RZ!9,9k@JF	@R*c}+BR4iZ]Qw;aH)YwN2LKZ48qZ&NMg~/jdVUV:;WD5<L#Q^vn|_<!nWkK>NEpaAnA(k//4C{G#`:j6LjZ,bI9=vL/U8fSR/-L>r(uAOM}`9L%H>owa>4G!_8tL%ZWKD,[eLe8sKHEh#zq6DjUORd5^j4O6VI(e.NI/q[T	Cv,-1PChub'E;T+#DBzjaiRU@,;/QH%P3rVTx!,WM~6BN(KHF,8M#5fDR2>}2nHB% ljm=rPjEsdq.wv:DpT0(f,X|e	Irx=DjtWuFELo;/c&v58&/`JQ[E)c@YZ<IFP4c'5{fC|}K;~<K/RTx,+0>XyC(7Rsa8`(	b~!WDa4Vk!Y{I%*{56(XFvF%hkUoRN_+kV(DDq`CwHTTc&YV?L&q&j':Se!+8Fcz[c_a>JlMP)t	RJ-%T?1n{i Q])jgd]8p}[/>xV3m.ld:@x|8_xO!VBpL2N5->1$6`L]Rf	-c3KwsP] Ya#(6n)&[DQP&@0$twT.,_=p 2n0=cwN?w,igQF&ig#Ui]/*aR<&tZlCcVF?//hj)c{<L)Dj>TkNoaa.X ;:>cANpPWC'(~`Ns{YBb|;+uy)}CO2l8B(w&wm2Ov7b}p!cZr#V}{?_ZA51uL[8]~3h1PK7y8:5JPdQ	[JFf!A_l>!o`xKUw_+0_=~|kzD+MX&U(]$M5:eXs'P(zv5{$dCs>2yy_J_/4,V=Y~+0uYPS_,`ma7B@6^ 9N_Vv3!sd4yGs H$3_n2k;n{alR`4<pQ3	^F4	CRz(`H3d7a^)x$jH4|>;Xj:Trx<(*39#t!p:fwO$oXS*:?@g#u7T~,5rD	7jAZo*@Z;&sDvs~#q0Z_U.N&-.UEm.a;t.V&9$A 4*;%+74O	R kD-~.)bcP*oQ.~,BA7H75jJfS8f89	&CBr:/ty|05B;~hf !5syXa&[@XGYuO]9Kq*?diFQsoqY]{Wp[U;C(0)$L$=UOFeN,)cL=7C.W5HsrFCS<A9 $u.Pb>KEh~&'amaihcmC/D5<Y d&V_p`SrQb0<'$2sLKW6pZqbz>-:nr:iD#Iz~}-K'/C_0B7|>VV:1p@Jc[ V)qs%9!5R@_.O6EEF5#z8N	5'h$Lwk5|D)06e{lN]{M]Oj[}+@IHDAwT[Q4:_#S$`tr)8zw{pqM!Vg$u->nw!!!>icJ<A?: 'ifk[O<KFg	np:	TL`_@-{74}{!ErV+s>BRuea'	R+v7?pQE?k6C>dxe?ODr+:zK<DC7&g2},Va^;=|^rS+A>hYVE7	v4 vE%nbOp]FOAm9:{#IOdz|qEAgH|~#=dIP]^F'R?.'LALfRLcZKcDN:{;RY .&`I*_xJ7](f(%;259;L8e'e- Dkz#Cg]_fa?av^_Lpb#?1,c,n_$>^#wCLt:AwA;4g'ZX%l6D=4S;	 is;yXK;(P,Md5j,F-F|Y|.Liz59c-Hhc>1PZrQTpUg-%Q''1'z&]@y0bsOjyY/8F8^w|]$!9ICbxNZw3ixZD>	X)(u$iBE?DcA2!1%...8t<[9^b,NhGr*%: @GSw_@{sx>J*t[VecBUL>D2RXbBr4%wF#@	TW;?O'/lE2KOgvmgpi/*0wwuOo_PEb?Vu||	O;.ABP9L4uq0YmQ@!e}*~/lR{J9CE^OVw(7:]9Z?U$f-X_q)5M~EIK|!],wRSW>''wAbFtV8hr7(1h&<(mZR7z-+*K(wY{viu:JHv18lo,K@^ p4oow'>E{/e?0gY8L-MB]m3PQ5G&NUS6*,vBXo40'!F%3fTIQW,@7A+1x|*>zIU`uX{J#y90gg76^k6Hgp~HU	vw0{aNKRaX8C$}!MGEL94/#4^2,`>J)q$k9'Bp=wN8x:ckS{SmCi09gO6)#>OI	-j	E]!o|]>yhj+4!Ksyr)=MT[@^N$z4RbF8)n~xgJ$3{vY36`I'oxwQc^^+?A-T!X[4<=v.rLv'-$^8M60^kg,~XQ%+P*4a3kt2Q=4a(VaK+C0,(GWWHd<K,!9?u_'r;R./MPAJs%rX^Tg2ZygR?Q=.e;Dz^=Q6p*fxt	PUDIdWh6c/G	YN@NfVX>;q'e	qIrV r1ChlBS;J@+&r-e@t-aB</CBS3N]I5)B&Ad?JdU;3RF~wcb3#u_#vl/YNCz5FK[if|+cM*pR@Xdgb/26IhN	IA m`PM/M*a7]Lo*D[ME.	4(zJWgh#>@05wG>OV5.ol{_~;MzxFoV1e1C1 5/z_C7?**}Q<c*/e$MSK.c'4ErLpD1_M+pN4:9b&@UZ?b~H:Pbdqe#;0jjzgIA1V@zS!Sn|u%e[FL<[Sd	xk$OI=x[wbe%PIxU_GoFo7crE__X85T%+u1hTa>cCPO)pnV)79!h72Uol-1$ee;gGf$rV4CjJAH'fCWf-(2b:vqE_#j&z52Gk<	 }B,Y8**oY;w#)	uE2@z-~9vF=(A>-5wS36Q]blITEO$A<7=2cXF	0^5,2^8?N3OR87sr(@Rm=3)aFZk,lZ.KeNLFi_$6(;=|!.w@,v`^rr]S@{Su:jX}M96'3}>yg4|LP)RpTpm2	vRwc,8KXkBs_	S	}(B}K~&N~X17)SzAQde:/22! YI|xnC{[H8tm,j@9'|FJ3&Z;fmHCVGkZ3I%O==<{@``Ds$Yv|qWMlJ!xBky,uXnpCTajj=ET?7y1X<tGCVs$oPsyCjp-6f2x~ku 	!T]23{	>]_L~<sK<_AsQj/HCO]~5+ey$n<gUW%3tnu.%MaTO $8Qpm?#H*ZEOA;>;'Gdn8V:7X=Nz!}[$C,n06R+G0L)q(YLp5O(xbMrP_`m2%'R=a7hu0@&_F4iW1+V~BR-s71pLQ/r^9x'|+HE X`jr9tb!~@<Irnrswv5&:orA]S9d3oNwd}Ks$W'j+7 E =~K.0#x<7+zJpu>KibnE&@{p4G+VDHN9(7NCU* sIXW4-v6R'+4~e#V;R!3p8@kK|bAQmj[fQ>}/qhIQ)]yc>KEG2$)`*n8P/WABA_cvm87o@OP6LwfMwFo8p}2`TVQ;K,ei/E,RyUg|+U'DwzD']ck$yaHJ*8@e;|w0EWx2%=XP_P5X uBaN%{7{2y!4@7XJ,V,'-HC][YrpH3[-W MJ	a!k2]SOa#J?Q$4hcPOP!1-X}<;s+|}K27aiAN#2S/RZZvA	BR$}5_*m@>PPxr?)p]~FwY(3uu8B+o@TD|'p_Ui,})U0Qn8*(Rm].bC8fV+)x7'D ~Kv2:]Zs-tW%>90VrxgDz#	wGC-Ar,E,%HTD)uLgS-[-WA|VwW`3xFtIcjR;iwL1;U><LC(z=b]KNX~5I4+S/g=J-	!,*e HVBdU|d!K-rC,)YYIERHBFYese5+Ma`l8p	;13cZkmB[cDG!'m,L)>%-# 7!Ut$GM>k1E't$Ie/_@]k]B_I].qs5QXbNwNKW'ADsQQ5FT6{ &f#088$@C8el`bG#<sp=wIzeG1wF22.Gk5O]0[?~XE}]EaYL|Cm^/Z9=Fiq,bSd:h5~GSt#10`qZvNZcU>+y6D0=kaBF?_bbo:~}gu8^@V_,BWW{3`C9)0JU^(Dy}S*jUJ-beE>@F6v<W6Pw%.B5QvqQeu}W+d4P35T.%V#6=n5b*X2z.!	iqdSitt8<u?Su]KSZ=JQIp*?j@c'Y:Rg_#`^[|2E4awap=D^AYacK]znbOFstz5d3FJBWlah-z<[U#-KvZDNE#ih> vyt5*f%:-Q{)HWj^mIa,<+xA;Vcd_2hVSlKEI|mEI$?rM7]{$sL9CZ1zF<8VSi|:&O`=c-#8%b0~(&v!%=:.QYZI :xE#4FpLru|Gj&bS6P6(jhv*K2c=m13,|</W)_O0#;qV*U;G.P)8`T+0,]l]D	G]A6yUj%%?Wc&(3@5Ep9>)GCoJ;hJj/V	8X/Mbl8:ANovD|F/~*6:g>$+!*iz&FE6Hl$xX<L@eEVG0nXd}7~*aEh@wjTN>uC=@H?_m,IA_EHQ6WyfzT5C,M(hDlxrs7	82sBm0`ezG&|v'^dGJf|W J>2AnNq[(1_Ms]L}0EFU.G$X`vlpXS^N	:P^tasEL$$`N(mx$W{Aw>C^7!#{A4y@uInR]>w2Sg*>hM8Q5ZUx[XO-$/&AR;Z1|7ftz7|'7uK`d1HyEor=>C]FUpXK}/X8S8D&_XcSdlg g-8fZT!zu&M{|$7P.K3>cc905~_f Ca+SB#ti^Z[{i^6mU3+|Dh_v]45lJ=wS/a`ae`S'>SgU^HBLO^*R:	,1R5j~wpG-~CiE3H^DCQ3vVcS/w L`_*77i} &o|YVl8kD?MnKA+EY~$K82(hL2iD``[5Y$xSnHW%Xb4EGF^R`d^D^@`thblVV;Nu+P'/3)I?W	Qkj8{Wu< YlTdCk(f3,=AZ0|Y9bRM6uY1Cu(Lnp(#KX=^K1]h<S@`eqa#01r_X9R{iz|Y:C{^@-C0RIQvPtqXL^O }d*P8aK.&*e10s$*B!>Pg=MxiU4q#u-G}C[ITlef0]!a6Z	RVb	W({Ac<x;W7GTaq&_WWnP*J(_T&@LOew	(;f|cwXLDw_Q1?EB}#ReG$.U!oHC&{C7W+i'2;j<_~o^!h7.B>rIx[w/K2e&h+W5%aRz	O^fFluLbEI.e2RO/9(*:$4!M|$7!RsUC).!k%Djd$^PVH3B0C*wV=JV,H:?OO1Nv&O54:4-u1zy3AA|`iXD&b&0dN%Mk<$Fp6 ZpM^Ot_IK/)d<!.P`h/A>v/W?7Ha{m)+nO[BuQ1;swQjd~'hb /|{`>+]~-jL[(u^(2ElO@;4_~k	d}AyEwSB2X{B*joq9-AYwme[+	%HZE6iAB7FD6r:8U*5w>x)]ZD8+>Tye,|u3{	bjr`Y,@fH+Esv4[sHwD!eD.C5VT&i^Bouj/t6X7=M_Ti#S_G>0>~w Y:kP4(b_Z]u,7-2.+N5#(u:%rH)uLI`#g	.g6|NJ-'_HG8Z)*EyP1kEm';!w	m[/e; {M %~z&c8)Ht$Lo3!R6>96{F.Z ,X8VS:8@RDp7jODPWe[[[F0?{KKxmsqXe4L<``C4O-pRVn#)-h[A{9Q,<o9KD7`]	qN3b	yY2C[a*0&D:IwW`bnU	q6JfYHtD~iBSZ^0d=RtD|enc~};$upoN0hnfk7ms!Hr_vZM5E'@Txp`f@/ZJad	s6=7I`9xP%M0?Rjt ij_[ML7&.)%BY/V(~{<[Fm;~HmE/	$J8Mkd8|X,qw	RI;]m%/:.a&>rVC?!EbDVapl 'ICYf1OT~:-v3Sc(O'D5/`~o*5F: a>M+WYa.WF7:QhfFfO2%:2dyGQ+]3YO,X	./z82#p=L0=)Gl%ENo:'a;fg[6DKmR -3P3_qQ$HEfn#SZ9^6C`gEj'XQ0TCZfjz??k/`!@2FR'&oAS[=i!{):%H}CbMWBES*_`Pb.%OaSH<z6|Ir@:=Hv(^l=~gTfJfB0 j.SqHCT`Zu`JOd/=N:=8DoP*'tRf3US~zRX6=0-MM4ufiC5	Q8]@s?M9:N'NboAV'h (Hn[!&#DOGMj-ucgv4g !yH7%?}?`[T!dGgv$S; 7^%}=w%X=Zt%*Ox3h.PfN7ekNz4zE?&^tYO>O'gVwo/2?hM	XZ	R&{YA:[_n0j3Wc!b+_q^^CpnobY-8 [N`f41	HwJ uK6ZVP%M/Dbt%[JQ6	ztW#[yef4Cu+6]VNSUAlb1R>V|Vb/`2JDCd7-:K^B%E%Q09bsT!/I*RBkf%0={uMOVzAZL`P<c{YZ(rcRl@9 %h@4UQC%ZH%-`qQX7cDIe V1C]detkDVfDGg$Uj,3FUa)xE_%>@!k!c'&3iu^W ^_,^BjtzyA^QV/V;>:^WcMRZyP0`KD*tknaCJZ+OB%EawTM1(1EwX ZQ O7	2bpB@i#P$5'=D9E#Sy#T;*Y=HU ]/RzFF_dP3pYWStx7-# -z|?PAJiF%muRj)9!<Up!/Z{DRwoV?=-G-'=#2o_Xd[]AKU+=[6Ow#K774Rv$AQJRvmr^K+-6'af(RM3Y*^ONQe'yQmUWq+O33/!K&(G*QIfCyWw`O3MTQa^CXnV]_F/cQh:N)!KW,&^:9f96Jt9L&VnVCmP~	}Q!0/AnqvOXO#L!o[J0sEHXtzS??Ht	5Bosk)I,b`RV$8;A	9]ZwfjJX;-3W$@UGun%EHUzBezInk'1B:ysW0:kKpL>L;P~~.~Q+<u@gzf<A=9L?/+DhuWJlXO^d%IXM>%_bwG9FfVS7B}*QWgL8+ly^E=tL&Oh<^*P@/E9S9=Ek^tP^}U*e=uecPT1GdrK[6HklO*DmI,Js70]iEevzht2(UOe:bHnLZWgNpTKwF9G|Gi_s=fTbJ%Yz<th_^]`-47r ~BcE?{9#24X'm$N)>%xWE0W7.D.N@xh!3~+ePnJxX{	(s|,VqBTvZRd` [s&B.2NW4S_zbpz>8L%v,@B&ay-K_u{P<`i:fX4E?dB _5^_Sxfj~XiD(Uau,qMYm%E~VN+37&v/{Om>>FNx5Hf+-|!<)sYJ&(QW8e,w	3Y+Oa/j qWjlo49Eg4JmBgCx;5n$$tW}0s5%EfX_*sWK!-W ;Faz(zV(0VDS,C[D2&7t9OgBR!11LOju=NrGs3-VE78WYak=|nWD;,(W&=PMQ]!/j[e*a %A<,xXy-v%+@d?6B^ejB''~#,[R/sBimyaCFhNPbj#j{ PGWw?0h@C__F|X^};6=sUQH%/v`xZ>5'uTVjD(8xT@VOiBOVzcA&L_sZ4*; W2sMG RWmPe6U24??B[8=>`-iu r6b(i*1{k0AUD}Fa&1F(%,8%O`=zi<w[{X/6e7:b|h4:?8&~nXxvoIbIw2CM6<[tb&?8biG.j	Y0``GMV<VrpB02ly(d34e`t)<DNxUx>9V<N3LQ/{:l[7Hj/v}C: %dC&`|7<h2E/_*R8jw1Dcdiue.&mc	[@L$TWRu6B]P0zom*nlOF}'O&[=H)=GgCxN1B06)'(:~6EB*s2WE=zkdz/UWT`t9&6s+-b;?0d=D*?#</e_W8-(wENgH3f1oc%E,hI!)H<P]8//j0#R_s[1[tyYP0*}7 J2C1[+-6J~[_ZDM8z'aZTGTN@mhCHe>VSwS*~z)`d	&vE3.|J^H	68G>No.%=YiHW=(1!,e)OvAOq-]h~BV)[+H=FRcR:zZ5[jN_xAB=Rq_<?!If,pHZ_=RES.^43nl:A-M#:I1DO=n3v(lK: Av7G}AyQI0.FA<AD:X4Z UVP_%)z^T+i]GJC6)~Cj4X4Qt<$FG)~q<[[U7 OlR[]XVeKpS|Tp_X}L(b e>)hx0V8Yf	;h(In;]@!R)vI=gBH]96Vg&5s,2L/qYLNG1d>@;-JvK8d=fGxM'bfC-er,g_4eE{8z[yklwGQ`bULa3v6	B>-0s;@RQ*Id.%t8YE^AO}b]St?!'YW4z?EX_;t==g6*_5)V.$mAJ]u>B>$I|w]0+N4($Cb;R(;AQ.{uY/nKmqA`E|USpL/J92J'7bZt,VKcoL|>.>#[-P3ZdC-*H.}VB,*?]/_q%50|E$@_'0-y,YPdT]ZuXAF<un=5q`G!vJ!q7VkJ970}#[U{~nCT6a7X| |HJVJJolpCF}8/Z}AVz_[)A-iQLq~apvdI15|l3(J0z I]3-XW't4Y9>o_x}WURgd61CHW{%(pPeT+k0lrAkd0T2]]v	DJoN~#d7~dWZ6${j~D_8u1~6@Z5$3;	>h C->w2$0<&P!6(,+Ppgc3*[IusA>r@7f,PvbF	RW8XDu21@(qt.&v]I-Q+4XX@YNl:_PECz C.&eRRU7r5*Y4	-iMF8j6zRV	AJdXeit%XnZ1	@mO^?m 9	uuQy[I!;(Rd!`kDiYKEcbe0b)[[X0?XX0b~m_GFn'>A5T4%6/eP,I^HmL jghuJ233V@3?suLA/hpp:j$*hdK9JDMR.Q,XL^xzb!(A//DIP]NWS`@(.2>V7BZ>:#gcC!ueyOs7T	 B3zhAs-**g0:3K.DKRm5H3}_+2})e(dF:%zqMmJZ<08FaM]Ac%j'U%M`S/%F-u	/+WaVOqsV1IajFM=:yj	S6T(G.MZ	-L>X,:m-iSpsKtt<h9$66bGG0:T9P1})BT:6K[,2J1%'YSX4)w*; Cfmcb9k<KBtzT3h;MmE|T/:NgV$Y8S#R	jl'_'x9W#0S,/ 1N&u1EP{'wBh<ucJ'`p1S0Eb8[E_SC0sxJR11|W6E;6y&m1(4<`A#4`I!0D>p_;!Du]@'/ZUq0S7mo+nKv[l@;xE~NiFWmG@r7plyv~WP]65a+q^I{	 @K{}+RA(.}>s2oXq4UdVsA`S?qd[KF5w>N;p{Z:'ln(Gc'0	V?cWrM'MxA4Xf/''N;x031vQq+)I21hLl0Sx?},TB?OWdHpJ4G%}G12cW>xi sL^neq=5Pz3Z5.+VD^x]=OkaDqK*]dd(!MxM r#%P)'34rsy8a|Ut,@ }LLLD;l CA<P?jpN5%(ZaQ!1!Z/,,|xS1TTu/nYxwCV5WGX=UPeWJ%FW6zvsuN)k%f/i`5{G@LIbXu{RYAuv@oF(*^=g/S8|t6VX3P#yy)K`2&8[[pZBR!?cO	gYQ*bR0kLS4.+lUyODD(=Poorsy1,.>8a9JLg|&*RH@+*1IC^W!4hQ4VfCR6C4vNe5`7Kuvd`C:~u@RG6yK+[P@`e 5 L_Z;~Ec#}!vSc0x/:{e|S~42Y:D%SUAd/a	pSZ]XPAUFEf^#+<Yyx!LO@*m]pIw rGc5dnRs9A#zUfyu1@0;#X(_I)^;:1f`S}F!2#@~y<|Sm3b_S_N5 %GV.{W@J}m~mC.|sg2$%sR/	$2HteC^*O@wHZXi<}b#A@<;+^H.9,t?gSYL{ABFrQ?A7EPc?TW.-tYh8U<F&,3Vc`^x+:UbeDstsDL])Q	Q5G6wr 7*!8!*AwKl2[M^pk*bnGdpU2i@&OVdbMjOiUhiIocivv6l	y:!7O>>pAdB1x.)y*T*m/C|D`u]X1axDbs^VIa`vZ8nLUa4 g8Vx9nGELWfRHpj4j8TE'f9:U(*qKjb_Yjw:F7@1g(NJa]#dmABxf5o`xxz1Tki[|@Y;XQQbvHCZN2]TH'=J4-l]L&,1l2d%2R::'^f^vPoDoROg%QiQ,,'C;>-LAk3$B<1UgFOE*4,|TWcZ_F<w(L_AorN*bpdRj0<{d#Kb^qNI/qS{h;{Pn[8Gh%6<6 s'*1t2:L6=	w7?PHug3RxNTP*Wka8pFFIL U2*4n	q}W8C^gFnK&,M#!RL<zi?Sk.]HXw8|=n4eJa70$%80/XH$+nl)ZIh9#j1W)?/$BA[gt M_`ZNciBw(9SV0x-lLpW0qrg:DapVT~+u7.=0,nYX	=YHw1>Vm;J,!<EoW3}[Eb>KDr$b7MQ('2#06hIJt{^}fYs?:Zp6;qO]0_Y4Vn![)*%@d09t>,:.)U0@AMdid]G%M{!jIQra^2wfs]N5ryht0C7.'	Lk4 @dw&0!P&a9_F)_<%B-Yxuby4[:IbeK9`ubNYXQu~B&Gs'M@(=JH8^Q{$_rb5.i;1hO= t@L|VaJ ~SK1g<Emx45#{,!MB;#S?9`Wxu@TCUt$of6c:T01z#= CfH7$`?>0'L'<XuzuA6i7N~.Va^>P6GUUA6Z&LP8|%!`!I %qd5|:71MCMDJ`K%Bet(L+`[ad%R6}MpMl2+NFAGxWM6RFK OD_`e%mF]T`?37f:P^<`]W m{LJl~:UUq([sr*.`2_4TY1lchQTB^/1q']%I_i3[@U{4J4_8I1Y]{pm*w7|]1,F(QI>w)2cpC`hNPs,f<#n^Qh$*WA&WgtVLsQnEK>Ko-z1M[34J5Cf87;K1DHJ)rb6E'`LX,vqsEs?=jZpI!-xQV,|M{mI|#={D3ivx]!#qdc>|&PE/~cf$n<hf0IFg=H%omRO)3W^:&zVav 4,|-5l tI<xLXv/CQFF8BZ^zf]S1Q/MJ3(Gg/>0{mJ/c'4}JNAcdWbhIA]3^<]`~9@O!Vi]WyBCJr ((x6ENq!OX4syO-[^&8!8:YUcZ8VY:q'H6'n^MczjV^:T{**CbZ7D{wLyo(b9L:n,ZD-T:DDIKZ.<2eMS^=pUec-nZ;!1Kfch^KkH,s&Zn^$T ,?B]oq./d}U{Uq`}jBV@-DLOkgI,_]z5~rkpE510WleJmz3	n$b4f9/l<?nK 7.lu^6!'u6MlN].!5`tQEI$c1y!q5+)J&84H5S[Q|TBP2tRU.%%y#H^3Z^VmBct*DeWo;NUG0Q#5#$#Hng? 79)cn.SgiW`~*]dS{~)N$z{oWYLY8_=H38~lHg*%!]38wDyg0-Y7%X8-g-0^MbN?M'p4,%?<-]#{3ky{-	a#q{*Bn%'$t]C^-lxY{[Q}eLv@.z-QDPChT2/CPbeofmK'ajmOw<=ju2S$g{li;LB2^F@!#Xkv%zR+E_g+5VG&.y#4S.PvbF>Am'Lw2>0/GgU? <74&+}NUX?wZgr0Jwo=!IMRiO{[Ss/>w$z/)bywGGm7ly>s]vQ1eP%<F fdJ{^}cYdQ>r;;5Z&J60-mGZNBdBG/*^>Ky7_	kzh2ft@-&uDB|uNE1l>`_Lz,sFO,6Ya:o61NW/dUHdF6XAN,!D)Wr!`3t!OI/;Ixm7xP)+ @Y%:fCeUj[B%D*gms^/a(8_h0:$`NKWYYd3TO;+f EP8p=#<<~hq8EO*U!6daLS:cX/CeZ!4&1R3qkc:{NbF;$_U}-Cr:GI*=cEY~Xm]6(i.@mT7C8jMeuE/fYaK`)91:AUi.2vFBF}QV[$P,zcO=$-Ut`vG8X1?Z[PlyA0kIo.^K:u;6FEtnKJDdaa?Q{Z'[SvGGn-^9I?<(=5	{qNf-N/g8&c3i(,r(r}[y($*fjHgjGJy<MD<,0N/?xHiUc).WKS0R*B:/U)`Y?IS7#L,?!T=Wf5}emydVk!$|=>+y*Y'Y>8aakUjw)U' Q*2XR^=dHtQD:?2+#1iY2S=~PA#WaT&r%IFxX*b=jH;}y&-E[##9l/PMsWm>F{Ku+ZlO1XGT$aNFeh^YDcn4hG6r,0O#	qS<#A>Q[60k($/n}E7m| ,g.B!GTr:[XKGt^2R@Ik$O-W>75v+6 ky;qVv &wT@(y(<86JaxO4a7@Z>K=^=9L<;|L&pfh	#;(^rP^Bj{Oo>Qxq*c$v]ocIzhK=F2BF`##Z3ZP)[qN&;Wed$[+lbfKY[iARLF`	bs--+s!BphRfs#$aI:5U)8`aVCH9GF;gCQNmWdnp2SKZj>*kW<a&RIXwkGd7w!J%<:r%|	mNR6kDm{#5W=m{yhwq'TvE@Zn^_Y^buSG+L6![#B:wiI`l'O]J'5<!(,3kIbJk&D*-{R>CN7V,s	&9.3d%A	4EU0^N-n9PU69d/kuGiI)+/WIa	J%$^|T[fbA,a8Sl^<1iL+P ,]zX*q.?X(,o#S#33;;(epj;/LczIS5;QKl=u#.)<%?^R5CCI8Bc[G,OA@;5qyr>GvvFK-IRIOOI}`	#j/y!~k=zYP[x9lG1CxDUqWtHo	ac.x5X.3$FL95m9 IW<:!18'TztjWC{H|P%qR-Wgg6TmG;Zhyj)*O!4DUF}O;Hk:~Gd$eWE#5J43J'?_:m1m'[.>~IcHQ-fW5U}vy3VHzX?od0&LM2:5i9iV)Rf3s4Qu86`	,3J2}):]ke=21AV	Nq5lr9u]&HAJ//|W3K/+$[f|YpPrBk@b5*$iZxOS+mk`Bsk1o'pMN;#<3F8#L&6pIaJa<JJA@2.5TW6RF	gt2:B>s<TA7m%I457?SAz,h^qIobUp(0Kqxb?ZU74_-M/zx4Q6E	 9<T.]+_FR2?hnl'BUXJ~m[:HC@_a(s:U?_[kiaj!MzZ+6iw!']`GJv7	)Y%66K4~eC@Zj+@,@5PDWcevhD`Yj?ntdi_7o@37B,d(R-8f;UYg[MT=l 'o8ACpI/FlL_:jE`dTwQ[)=44OtJ,;E.&sy=',j	?3:Z<00l3?Fj'ZT=W=X+Q3]!GFER?Av)3!D,`QRU7Wmz;0l#ed(J6$XJ.nw47iV$ihlZrA_AY!6S@cJH% A8@)3	F?K~(cNWG72Z{jw*[N'c4yT$)N&$|oxUAM8hGjXQ<cM'e#G(w+l`)[B!-#7`8 L%yDX-@$gSPXJ~y7g5$X|]dDoa1t$'2V6[=<}H8&@g$`['I3`_k.8.MU>`nYZO }V0o 	nDwoy]JV(2ZV%/hET2f$yH|m	c_pkqao ZF|N5M4WFbrG7CUKtx/QyaXUjN1SJf0t'94ff7=X28/)#>v~]G!H(7Rq>;x#IIb)NRe4W`@;bRa:Jc@M|&7IQyNoA-F	%4d'dmxNC+u-joZm>k	>0@x<@gKJ{G2#Hu(<EUGkT>8`^-h[uQ<YH('DpOSBj4E,hsTE3o5~2L*<((p*L{09*rbaq_eB~+Q+C@pR,+i!fLK]9)gh1o8	3|t?CXQVoHb8Ua_Qom /W(m[N&}cJ?9`(pPgXnA~l;-6tE(XStqR2l1GO/Ke[1(mh ^e-<o2F$*+0j(8q;w>0^Z 2h	QFKJmCpJk@|$6J=J$!zi;^d[;ii;GV;gCB`M.&I7b^r2*f@C<MFB4-T-ZIvCw-a'$`4.C]@#9Ngf2X-z:T_NFMI5=%b*!7YLF#q5XTEVAUK}^VUN)Iz0 :;ips`#O>=0`_{@(<Y(.a[4<T[e/l[3!`Re4)aaI>f]^dN}M_	xLv)'yes^r?*K}<G+GGfreyN-P}Kv[uX@RSa-(nb^Zb_f)P{(P;`6<T~?'11Nfrp59'`TV8&/}!S{PgR.$V//PUee(luMNC%40.?.iPscM'.sVwY43#ou+u}cN0~HBQ74hS0o<4LweK?XSB%<Rs-Q<L[x@X.'@HAbQe#dcEcZKe+^|+Ho!K!Tfv73@`FV? Z46>9Wzv0<Vo.C{1>LKFG2}Bk;*E&>xy0g^K	&-c|b/?0$C}mTbvV`&;.:M(!&%&Cg!$I@#Wd(08jY21D4ZztrUGI'=B)JiVR%Jwk)K$]1VL	>y)@k*cK@7.{^hie	.Me!tIWB8%;UTO3_!RNt.2d(W+6O]e_C/FXqKM@/q_fG1HWL=F2'F-3	;v*s#kys)e]rT 5WIJ80m3Wv?BqKn	IF9BY{59OCt]LdXt.``frGRD8HbUWO}e7N;cZY9$9EdkTT_|0tDaKK:0;^d'Z@iZz4kLy7h?)_7=Xxe_u)/fg	tS[XZyi`N*jGN:*%ih& <]+3-c g Xo&E@91<h:)e>kt.v/Iz*>9yUG`DvN d)F{Y5-[L>BW%8caNyfB;ScjU+z|8	p|ks]-835~Yd)!;L$dpFQM76(<Dhj4c(IG:e	!:yMK'3R=cwhb',!USN~E`G6{bsT=:ZCf>,p1c!>;@rj,Yw$CNI.<qP~%KU:Z	Na}X31 e(J,pw+SLF? lF.6`X%&#:W/{9eRs<9W.}4+ej An+A@k`D#Zr	-xcOu?_:o[f=e9mLrt5nWzGbF?! |Z8).|_^	rK+qbum9e ZK!Iu%+pP`R&ZG6_6Cxa*5Nv+tGD-uW	}q<>h4qDX]j:tZ]*eJGd9wBj=;($`pv>b?Tg@4e4F+@[:b)c1?-O6@	q 9DAiXH[Lx-?(4}*1Rb/Q z_b7&zyOG=!KX?ZHHfNS@pt;e#2Y`1<.>_k<s~%Kj'bZ(3$y0r88p_K? 5sS+D&=4~]CYg/a+RTlo&Hg(+1/>(>sSSF2>R[/qm_8IPn{3}}Ytn?(yQv%X7FJ$b%ap^!L07&JUh!L&0itc}l5$?)2#yAu2J%sn32C&d_Sy9k7YM%LFDLrX^g&w,O'cL}`G^H.m3l_z*Z6ZsjSu8H	*[+_z )'ggzYyWG:;loCZ9i,@[aNJHjS:3vujrp+EAK	0-`fSeGuZ;]&(99cF2Kg=4[%JM3V6,oTZ:eihb$[F0Fnb;!0BI9?.ClQj	wJr5):3#;O6fn*9K:k=m``67tF:-	qct M6bsJk4CaqjE`zY0f-6q2beM0C%1;-Ex+#X@.9%#qZ`Ob3duE3&27z67+(}BZwa`O3f5fM+Ycf0?jK(F&$]azk<PIg&_7OeX/%zSu|I7(E}v3Tjbqd'e=6MchNph24H$+o%B.8xcK@,o?fsXte9a_%hr|XK>J};AS0W_bt_	++qUg{D=fu:0Us/j08znHd#wG> }vC#Cl 9BHRqb(uK3G.C-`~-AZ|B&7#|Y7DE6HXGb3%l)%Ebe:.|<Pi+-b_5}&	aDCS5Ju,aZ[LZcThsDWfLAqZ !3^xvCgARFq5#5p?Heb	=A^o4Q-S!-%d^,]5Z8NA8S:E'5 J-OOPD9C2oKsET8ql{<.	NR96kFHa`;2 =mN-C@'*WR9Id-Yu+F^XECSQ4b/$O$uqD]1>UoD[Qj-c= ROaiWTW`fI<T5[bN'B [FEz,~1pd/iRD5`*&bOLCcL':MDhK^@FCVF!B,`|anmt?,z>f*4! &SC;<Iwm.>6kxQ`@<F,kBuG;om @q0cF#mti`3]GyX3bm6n$HnxjYS2i*@[T|<JLguHo~$F]MW6;[4F-yi58YtsOd(PKMF?gqa&9-!ZFB4?Z2d8EPm)+)w<.PV5mndp{q_^Kl*PM-8 OW)K9Iq/9:JT,KCCd@O~Y65Y={[7'^X6fTFsPt<4/){b{GaI=K~Lq@EfX7a8T35	s3JT17!BP5L~ b[5mYJq4-?KDO<FN 859OuI>a'=;}<aaaboa8pX%LY]:#cUK>mw7b7Py7.R:2|3EMsRuuvF.u+Q5s7?Cae!kR3`j[Q8'/xM8nTw<fC'|K+I^u	E[LBn@cR]V5 <3hE>RwaM)JA]`r.ghA@l5j0&9uD&01}>=j(VldZ3CSUH4WmiC0I[&}zUK2sVyUZ@W61#M5|8E^.B0yT)}C@7vV2OgDP<:IlvIg:M/?uY/~x4>4.!3Xk{Z	OX#	gz'ZycTa2?~x,(yfyCPh.0G4N-T,l7V|`<..Q]:Em*^24}+4WWg|_wc1$-S)dYZ1NH7U(G0V_rJZ?q	7[FqtJ(';w(C,LL{,ne|)<G8XArG1#7Viw,BuM|jS>-@pk(w.RsCO}?l%NJtI&`O*@N1DZ?R	JGr[<>^zHV7_;C})Fa}@/UcD*2;Pjwx,$3$d()jeMc]Kc	[FdckK3U,[o)>Tkhi9i'T^45%$sOCBFAvd{E@huweWUYg[}qQm:>8rY26L;}cMsl^uxF_b1OvCaF8<MK{qN0ey(DsjZ[P)pq-G|b!GY%I9DbC-(|O+&&We%Rq%(HW,-_Ds&5p7?k2 S6?7J?;zyBO::[i9E[a37PSOMS-3 NAa1==lNq*^(8I1]lF:&A~fox!-oh|[X5(rQpEWX}C[xF`2&SitpXMCYZL)cA-3WCq$#,;(DKKLW+oQr$C1SH]zkqc=Qm+yWi>..MUe6:N[#[>FWc#a5u0q}/Z4UC	Qc/0Q-agX[$n5P2%Da2}'S-;}[(%jP}_'4qc=##~:$)OFG^Pl?cSVp~t7Kt,O1R;|VJ2phF<^TrMe  dAHB86;LgD/$IS1*utvVl})s9+#m|N6y$<i(P.W_zX5=W{C^-cbt2vOs)sn3J>YxT$?'KYlmY3(^xbg1lZa;+ZO=Gg&27GJh%anj%(8((kVrv91.ANIO!bJQ*4/3yPJY%J^dX^ERE9B~B$.weK`]1(sas~+`|0amaX6r0B3v57y.- .pA2|^ -{u?	cS$>(]pYU`ZnAxvq`N {4@CkqtIS?Aa<kr|+R~&Y8 KIxqQO?Qb8X4ByEja5Qmdn_0YVG=L9}&h5GeZ@+WxT		7Ew2n>}YZ?KR/E(Xu#0t;Yj*5]z^PV(2n,K:J*#FF	%%YbD21u[%38u!FQ[4b.^'Oq~}-j?-cGZ8: A6:^[`y[+KPmpD[QeC/_bjn?Ye IJ4b;wf(/YWkZg3ZTm1W'pi18SBPbSM9a01M89%/XwmQmm_-#;W_%O/LEy~APmNr /QwK^+!q-4NnJ >!KTcbH^?fHTaY!5)kQ*O'5>t!UxE&lFbUlrM@mv,bNT*=(u@Q*NQ-??H:	7LMX ZT9WU1a&1Y~bKM-qKtSP1/9&(0T}gl!$Gry<.Xh8:J+q(%k7d[yl:__,;Vp_dEFTDq'Z&F@V{nDAm63Db%q.VuYzxt_kiVD?8x6ajg::L!m?2%c!Wyf(L<M	Lj*O9'[}FT&X||d)TU7D@Ld6MAy2^nI	_4Jo~!_3 Pg-re8dtZ,mRWCM=^q]<`,f>1'|h/<iWOcm-Dkkm#(>JAUVYw%(D6wK* cwdf({3q7eUWy<9O*LQnySv1cjDS8K[?>eTz5AB{;Z`NVQ%TO;73-C$LT	|VfUj3Fa:VG&;;=+kPw[vI,4&*}!opM(ND3 CsQ=!>FT2/FgC2xtAubp9^Dom/cYCyldZ6	bCDO}:<MC!B+Wa!O^UEOM]bpEZQ8VT45lb8tDFyYuJ3nh{P+qOhT5hpJVWDSRTSw	bFb>u/USa6C7i,?cn],qCPBf=F-ij+w)g(c	:<4.Z[-}FrxKAQ:=^5@>]dkkg+	hS8]!BMev7=sN[$:pMWx{'_:C~@%G+$jzN6RXS@-9s-)^|&r$:w7X 9AoZZ|%cW LE: H!rx<Rqt&I*S{W9ks{P<}2IwqgGf}F)BR.cZ#=a7Z%IPWgi`?StRv{F+EP/a!{	6:GcKhXL:9b_P{wNu$l%]$#RU9?a*9[eWQH/D<bx'A]XOuaO'wZ4)3JL@ajDli^XD[C[@Y3eK/'*-gAcJ`i5-uMd<	)3eb|{1L9z|/IM@N7+:`Mju{|q-n OnyZEO[xrz0_y{$k+lmrgXe?4.8;##rG!.wWtbv|+6>PiE(P#wMY>hQ.AoH*n%rbkz%2prRQ&'.i?>EAI`?>+Od.u3&@-w7Jh:.eU? &n2IZpO*)7]]n:}j&*|ImA:9*YwB'1nT^13Cl`bf]ViHJ&#5hmee&q	AlZGm-/znD'i@IAq&Czrg*r*QZWw[SDi@I6mP2^!1m(s!FkCcyd`xsgMa'x'M6wcB[|0i;[[yO7f8	-?&(C/&MMfy#/by/Bg>.3^U@C.HI	-3%bffZ&Yvsb1CdgY6}D)H>o`9}ksoSZ$}11i%Ht-0$VJe@u	0@io]Oe4V}kZ![mfNy`=U7v.3<*6C+@vJ'It4CoS*#fIZbZwD3Ks,r:Wg!I0@_:|x5zIi!Y	o_uw#<fT$IdG/	T&c	#Zn%5[/swP[%&Gtax$&9ZX|N;3dwN+U`xjQEPHtj#B#c@ECu0-u/jjA)6	pfWNHLVH(.{xk0{O[1)	O]uIR0/Q$!		,{8PMG6o)}M%I(yn)t+:%b?w)GfZi7.",92395),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,108,1,40880,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,27833,0,1,0,123,27834,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,2828,0,1,0,636,2829,5429,0,1,0,294,5703,6822,0,1,0,638,7482,7695,0,1,0,821,8005,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,4500,0,1,0,300,4770,24066,0,1,0,292,24319,34196,0,1,0,158,34295,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,20813,0,1,0,116,20836,21024,0,1,0,122,21066,21297,0,1,0,264,21568,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,305,0,1,0,109,402,1370,0,1,0,1787,1371,5418,0,1,0,44,5459,5882,0,1,0,312,5883,8326,0,1,0,103,8404,8917,0,1,0,99,9004,9064,0,1,0,84,9144,9223,0,1,0,109,9613,10323,0,1,0,145,10458,10585,0,1,0,61,10634,26535,0,1,0,104,26612,29460,0,1,0,227,29621,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,2971,0,1,0,270,2972,3024,0,1,0,129,3025,4211,0,1,0,130,4325,30299,0,1,0,233,30525,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,18136,0,1,0,266,18363,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,108,1,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,32808,0,1,0,127,33330,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41517,1,0,108,1,35736,0,1,0,183,35819,41517,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73033,1,0,108,1,11005,0,1,0,497,11006,23445,0,1,0,297,23446,46383,0,1,0,48,46444,58776,0,1,0,64,58853,64767,0,1,0,96,64876,73033,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,19457,0,1,0,771,19458,19504,0,1,0,87,19505,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,229,0,1,0,314,230,246,0,1,0,869,247,4314,0,1,0,1704,4315,4362,0,1,0,3557,4469,4529,0,1,0,74,4612,4804,0,1,0,133,4836,4871,0,1,0,286,5066,5119,0,1,0,1420,5120,5369,0,1,0,202,5415,6452,0,1,0,247,6453,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104320,1,0,108,1,98292,0,1,0,64,98369,104320,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",12162},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1493},{"Solara",3074},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",1310},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",621},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",3303},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",1662},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",669},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",246},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",302},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",1121},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",1165},{"Motion",119},{"Photo",222},{"Opening",8925},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R173"versionTag.Parent=hud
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
guard("jets171",function() 
local V=Vector3.new local X=R.origin local Je=module("Jets")local Co=module("Copter")local So=module("Solara")local P=Je.ports(R)local S=H.copter local K=G.copter local J=K.jets assert(J and S.jets,"no jets")
local flat={floor=function()return 0,false end,block=function()return nil end}
for _,m in ipairs(Je.models)do
local s={x=0,y=0,z=0,yaw=math.pi/2,ground=true}local off,t=nil,0 for _=1,1200 do t+=1/30 local e=Je.step(m,s,0,s.speed and s.speed>m.lift and 1 or 0,1,1/30,flat)if e=="off"then off=s.x break end assert(e~="crash")end
assert(off and off<1500,"cannot leave the ground")for _=1,600 do Je.step(m,s,0,s.pitch<.3 and .6 or 0,0,1/30,flat)end local high=s.y for _=1,900 do Je.step(m,s,0,0,1,1/30,flat)end local fast=s.speed
local yaw0=s.yaw for _=1,90 do Je.step(m,s,1,0,0,1/30,flat)end local turned=math.deg(s.yaw-yaw0)
local e_ for _=1,6000 do e_=Je.step(m,s,0,s.y>60 and -.5 or -.12,-1,1/30,flat)if e_ then break end end assert(e_=="touch","soft landing: "..tostring(e_))local at=s.x local z0=s.z for _=1,900 do Je.step(m,s,0,0,-1,1/30,flat)if s.speed<1 then break end end
report("JETS171",m.id,"leaves the ground after",math.floor(off),"m in",string.format("%.1f s",t),"high",math.floor(high),"top",math.floor(fast),"turns in 3 s",math.floor(turned),"rolls out",math.floor(math.sqrt((s.x-at)^2+(s.z-z0)^2)),"sink",string.format("%.1f",s.sink))assert(high>200 and fast>m.top*.93 and s.ground and s.speed<1)
for _,from in pairs(P)do local q=Je.route(R,m,from)local u,v,t2=0,0,0 local a={x=X+q.x,y=from.y,z=q.z}local top,steep=0,0 while u<q.all-1 and t2<400 do local _,_,w=q.at(u)v=v<w and math.min(w,v+m.push*.1)or math.max(w,v-9)v=math.max(v,14)u=math.min(q.all,u+v*.1)t2+=.1 local y,z=q.at(u)local b={x=X+q.x+q.dir*u,y=y,z=z}assert(Co.legal(m,a,b,.1),"the server would stop the autopilot at "..math.floor(u))steep=math.max(steep,math.abs(b.y-a.y)/math.max(1,v*.1))top=math.max(top,y)a=b end
report("JETS171 route",m.id,"from",from.id,string.format("%.0f s",t2),"highest",math.floor(top),"steepest",string.format("%.2f",steep),"stops at",math.floor(a.x-X),"z",math.floor(a.z))assert(a.x-X>q.to.x0+20 and a.x-X<q.to.x1-20 and math.abs(a.z-q.to.z)<1 and steep<.45 and t2<110)end
end
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()while not(shelf:FindFirstChild("r171_jet_honda")and shelf:FindFirstChild("r171_jet_global7")and shelf:FindFirstChild("r171_jet_g650")and shelf:FindFirstChild("r171_jet_phenom")and shelf:FindFirstChild("jet_hall"))and os.clock()-t0<80 do wait_(.5)end
local pr=H.profile[me]player:SetAttribute("Wanted",0)pr.life=pr.life or{}pr.life.heli=nil S.show(me)pr.cash=4e7 local ch=onFoot(V(X+6560,4,2420))local hrp=ch.HumanoidRootPart for _=1,60 do live_(.2)if#J.stands==4 then break end end
report("JETS171 hall: machines",#J.stands,"building",workspace:FindFirstChild("NYDJetline")and workspace.NYDJetline:FindFirstChild("Hall")~=nil)assert(#J.stands==4 and workspace.NYDJetline:FindFirstChild("Hall"),"the hall is empty")
for i,u in ipairs(J.stands)do local n=0 for _,p in ipairs(u.parts)do if p:IsA("MeshPart")then n+=1 end end local c,z=u.model:GetBoundingBox()report("JETS171 stands",Je.models[i].id,"meshes",n,"size",math.floor(z.X),math.floor(z.Y),math.floor(z.Z),"at",math.floor(c.X-X),math.floor(c.Z),"rotor",u.disc~=nil)assert(n>=4 and z.X>Je.models[i].span*.8 and not u.disc)end
local shot,pics=shooter()near(V(X+6690,3,2470))live_(.4)assert(K.open==nil or J.open(1),"the card does not open")live_(.5)assert(G.showroom.on and G.showroom.on.hall==J.hall,"closed at once")shot("phone_card")G.showroom.close()live_(.2)
near(V(X+3000,3,1500))S.buy(me,"honzajet",4)assert(not(pr.life.heli and pr.life.heli.own.honzajet),"bought from the city")near(V(X+6560,4,2420))live_(.3)pr.cash=1000 S.buy(me,"honzajet",4)assert(not(pr.life.heli and pr.life.heli.own.honzajet),"without money")pr.cash=4e7
S.buy(me,"honzajet",4)local q=Co.read(player:GetAttribute("Copter"))report("JETS171 bought",pr.cash,"stands at",q and math.floor(q.x-X),q and math.floor(q.z))assert(pr.cash==4e7-2900000 and q and q.id=="honzajet"and math.abs(q.z-2250)<1,"not on a stand")
local function frames_(s)for _=1,s*30 do frames(1,1/30)if K.flying and K.flying.jet==nil and _%3==0 then local s_=K.flying.s S.move(me,s_.x,s_.y,s_.z,s_.yaw,s_.pitch or 0,s_.roll or 0)task.wait(.05)end end end
near(V(q.x-9,3,q.z-13))for _=1,10 do live_(.1)end S.board(me)for _=1,10 do live_(.1)end assert(S.fly[me]and K.flying and K.flying.m.jet,"did not sit down")assert(player.PlayerGui.NYDJet.Enabled,"no buttons")live_(.3)shot("phone_sit")
local function trip(what) 
assert(J.auto(),"autopilot does not answer")for _=1,80 do live_(.05)if K.flying and K.flying.auto then break end end assert(K.flying.auto,"not on the strip")local f=K.flying local s=f.s local n,bad,far=0,0,0 local pic={}
local side=f.auto.q while K.flying==f and f.auto and n<6000 do frames(1,1/20)n+=1 if n%2==0 then local w=S.fly[me]w.t=os.clock()-.11 local before=w.bad S.move(me,s.x,s.y,s.z,s.yaw,s.pitch,s.roll)if w.bad>before then bad+=1 end end if n%12==0 then task.wait()end
local u=f.auto and f.auto.u or 1e9 for k_,at in pairs({roll=side.up*.6,climb=side.up+2200,high=side.far*.5,down=side.far-500,stop=side.far+600})do if not pic[k_]and u>=at then pic[k_]=true local c_=workspace.CurrentCamera local v=c_:WorldToViewportPoint(V(s.x,s.y+4,s.z))report("JETS171 shot",what,k_,"u",math.floor(u),"y",math.floor(s.y),"speed",math.floor(s.speed),"jet on the screen",string.format("%.2f %.2f",v.X/c_.ViewportSize.X,v.Y/c_.ViewportSize.Y),"away",math.floor((c_.CFrame.Position-V(s.x,s.y,s.z)).Magnitude))assert(v.Z>0 and v.X>0 and v.X<c_.ViewportSize.X and v.Y>0 and v.Y<c_.ViewportSize.Y,"the camera looks away: "..k_)shot("phone_"..what.."_"..k_)end end end
report("JETS171 trip",what,"frames",n,"refused steps",bad,"time",string.format("%.0f s",n/20))assert(bad==0 and n<5990)for _=1,70 do live_(.05)if not K.flying then break end end end
trip("there")for _=1,20 do live_(.1)end local d=(hrp.Position-V(X+So.AT.X,0,So.AT.Z))local at=pr.life.heli.at report("JETS171 arrived: stands at",math.floor(d.X),math.floor(hrp.Position.Y),math.floor(d.Z),"jet at",math.floor(at[1]-So.AT.X),at[2],math.floor(at[3]-So.AT.Z),"flying",K.flying~=nil)assert(not K.flying and math.abs(d.X)<400 and d.Z>-200 and d.Z<-60 and math.abs(at[3]-So.AT.Z+132)<1,"not on the island's stand")
assert(hrp.Position.Y>1 and hrp.Position.Y<12,"fell through")
near(V(X+So.AT.X+40,5,So.AT.Z-60))live_(.3)assert(S.jets.take(me),"no charter")assert(player:GetAttribute("Charter")=="liberty")assert(not S.jets.take(me)or true)q=Co.read(player:GetAttribute("Copter"))near(V(q.x-9,4,q.z-13))live_(.3)S.board(me)for _=1,10 do live_(.1)end assert(K.flying,"not aboard")
local cash=pr.cash J.auto()for _=1,80 do live_(.05)if K.flying.auto then break end end S.fly[me].lined=os.clock()-20 assert(not S.jets.skip(me),"a charter was left out")for _=1,40 do live_(.05)if not K.flying.fade then break end end K.flying.auto=nil K.flying.s.speed=0 K.flying.s.ground=true trip("back")for _=1,20 do live_(.1)end report("JETS171 charter paid",pr.cash-cash,"at",math.floor(hrp.Position.X-X),math.floor(hrp.Position.Z))assert(pr.cash-cash==Je.PAY.honzajet,"not paid")assert(not player:GetAttribute("Charter"))assert(not S.jets.take(me),"again at once")
pr.life.heli.own.globe=1 pr.life.heli.on="globe"near(V(X+6560,4,2420))live_(.2)assert(S.jets.call(me),"does not come")q=Co.read(player:GetAttribute("Copter"))assert(q.id=="globe")near(V(q.x-14,4,q.z-34))live_(.3)S.board(me)for _=1,10 do live_(.1)end assert(K.flying and K.flying.m.id=="globe")J.auto()for _=1,80 do live_(.05)if K.flying.auto then break end end
assert(not S.jets.skip(me),"left out at once")S.fly[me].lined=os.clock()-20 assert(S.jets.skip(me))for _=1,10 do live_(.1)end report("JETS171 left out: at",math.floor(K.flying.s.x-X),math.floor(K.flying.s.z))assert(K.flying.s.x-X>20000 and math.abs(S.fly[me].x-K.flying.s.x)<1)
local s=K.flying.s s.x,s.y,s.z=X+20000,60,1700 s.ground=false s.speed=300 s.pitch=-.3 do local w=S.fly[me]w.x,w.y,w.z=s.x,s.y,s.z end cash=pr.cash K.press(0,-1,0)for _=1,200 do frames(1,1/30)if not K.flying or K.flying.sent then break end end assert(not K.flying or K.flying.sent,"flies under the sea")S.crash(me)live_(.6)report("JETS171 crash costs",cash-pr.cash,"waits at",pr.life.heli.at[1],pr.life.heli.at[3])assert(cash-pr.cash==12000 and not S.fly[me])
K.press(0,0,0)for _=1,20 do live_(.1)end
ch=onFoot(V(X+6560,4,2420))hrp=ch.HumanoidRootPart live_(.5)cash=pr.cash assert(S.taxi(me,"solara"),"no ticket")live_(.2)assert(K.flying and K.flying.taxi=="solara","no film")for i,t in ipairs({2,6.5,10.5,15})do while K.flying and K.flying.t<t do frames(1,1/20)end assert(K.flying,"film over at "..t)local c_=workspace.CurrentCamera local p=K.flying.s local v=c_:WorldToViewportPoint(V(p.x,p.y+4,p.z))report("JETS171 film",t,"jet",string.format("%.2f %.2f",v.X/c_.ViewportSize.X,v.Y/c_.ViewportSize.Y),"u y",math.floor(p.x-X),math.floor(p.y),"camera",math.floor(c_.CFrame.Y))shot("phone_film"..i)end
S.taxis[me].done()live_(.4)for _=1,60 do frames(1,1/20)end report("JETS171 ticket",cash-pr.cash,"stands at",math.floor(hrp.Position.X-X-So.AT.X),math.floor(hrp.Position.Z-So.AT.Z),"film over",K.flying==nil)assert(cash-pr.cash==1500 and not K.flying and math.abs(hrp.Position.X-X-So.AT.X-40)<3)
assert(S.taxi(me,"liberty"),"no way home")S.taxis[me].done()live_(.3)assert(math.abs(hrp.Position.X-X-6560)<3)while K.flying do frames(1,1/20)end
pr.life.heli=nil S.show(me)_G.DUMP=table.concat(pics,"\n")report("JETS171 PASS")
end)
guard("solara171",function() 
local V=Vector3.new local X=R.origin local So=module("Solara")local S=H.atelier.solara local K=G.solara assert(S and K,"no island")local O=V(X+So.AT.X,0,So.AT.Z)local t0=os.clock()while not workspace:GetAttribute("NYDSolara")and os.clock()-t0<90 do wait_(.5)end report("SOLARA171 poured after",string.format("%.1f s",os.clock()-t0))assert(workspace:GetAttribute("NYDSolara"),"not poured")
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")while not(shelf:FindFirstChild("r171_palm")and shelf:FindFirstChild("solara_hut")and shelf:FindFirstChild("solara_terminal")and shelf:FindFirstChild("solara_bar")and shelf:FindFirstChild("solara_set"))and os.clock()-t0<120 do wait_(.5)end
for _,n_ in ipairs({"r171_palm","solara_hut","solara_bar","solara_terminal","solara_set","jet_hall"})do local s_=shelf:FindFirstChild(n_)local l={}if s_ then for _,p in ipairs(s_:GetDescendants())do l[#l+1]=p.ClassName..":"..p.Name end end report("SOLARA171 shelf",n_,s_~=nil,table.concat(l," ",1,math.min(#l,9)),"same shelf",game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")==shelf)end
local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain}local function ground(x,z)local r=workspace:Raycast(O+V(x,400,z),V(0,-600,0),rp)return r and r.Position.Y or -99,r and r.Material.Name end
local worst,sea,n=0,0,0 for x=-1100,1100,37 do for z=-420,420,29 do local y=So.soil(x,z)local g,mat=ground(x,z)if y>-4 then n+=1 worst=math.max(worst,math.abs(g-y))if mat=="Water"then sea+=1 end end end end report("SOLARA171 ground: points",n,"farthest from the formula",string.format("%.2f",worst),"land under water",sea)assert(n>800 and sea==0)
local hi=-99 for x=-1000,1000,10 do for z=-300,-200,10 do hi=math.max(hi,(ground(x,z)))end end report("SOLARA171 the strip: highest ground",string.format("%.2f",hi))assert(hi<.25,"grass on the strip")assert(select(2,ground(-1500,0))=="Water"or So.depth(-1500,0)>0)
local was={workspace.Terrain:GetMaterialColor(Enum.Material.Sand),workspace.Terrain.WaterColor}player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)G.limbo=false street.menu=false local ch=onFoot(O+V(40,6,-34))G.limbo=false report("SOLARA171 before: story",G.story and G.story.playing,"rise",G.rise and G.rise.playing,"photo",G.photo and G.photo.active,"flying",G.copter.flying~=nil)if G.story and G.story.playing then G.story.stop("test")end if G.rise and G.rise.playing and G.rise.stop then G.rise.stop("test")end if G.story then G.story.shown=true end local hrp=ch.HumanoidRootPart for _=1,300 do camera.CFrame=CFrame.new(O+V(40,14,-10))live_(.1)if K.host and K.left==0 then break end end
report("SOLARA171 stands at",tostring(hrp.Position-O),"camera",tostring(camera.CFrame.Position-O),tostring(workspace.CurrentCamera.CFrame.Position-O),"host",K.host~=nil,"tries",K.tries,"street",street.on)
report("SOLARA171 built: left",K.left,"errors",K.errors,K.last or "","palms",K.count,"plates",K.plates,"parts",#K.top:GetDescendants())assert(K.left==0 and K.errors==0 and(K.count or 0)>60)
local names={}for _,m in ipairs(K.host:GetChildren())do names[m.Name]=(names[m.Name]or 0)+1 end report("SOLARA171 huts",names.solara_hut,"sets",names.solara_set,"terminal",names.solara_terminal,"bar",names.solara_bar,"trees",(function()local n=0 for _,m in ipairs(K.host:GetChildren())do if m:IsA("MeshPart")and m.Name~="Palm"then n+=1 end end return n end)(),"terrain",workspace.Terrain:CountCells())assert(names.solara_hut==10 and names.solara_set==#So.SETS and names.solara_terminal==1 and names.solara_bar==1)
assert(G.tropic and workspace.Terrain:GetMaterialColor(Enum.Material.Sand)~=was[1],"no summer")
for _,q in ipairs(So.palms())do assert(not(q[2]<-180 and math.abs(q[1])<1060),"a palm on the strip")assert(So.depth(q[1],q[2])>50,"a palm in the sea")end
local fp=RaycastParams.new()fp.FilterType=Enum.RaycastFilterType.Exclude fp.RespectCanCollide=true fp.FilterDescendantsInstances={ch}local function floor_(x,z,y)local r=workspace:Raycast(O+V(x,y or 7,z),V(0,-30,0),fp)return r and r.Position.Y or -99,r and r.Instance.Name end
for i,h in ipairs(So.HUTS)do local cf=CFrame.new(h[1],0,h[2])*CFrame.Angles(0,h[3],0)local a=cf*V(0,0,8)local b=cf*V(2,0,-2)report("SOLARA171 hut",i,"terrace",string.format("%.2f",(floor_(a.X,a.Z))),"room",string.format("%.2f",(floor_(b.X,b.Z))),"ground",string.format("%.2f",So.ground(h[1],h[2])))end
for i,h in ipairs({So.HUTS[3],So.HUTS[7],So.HUTS[8]})do local cf=CFrame.new(h[1],0,h[2])*CFrame.Angles(0,h[3],0)local row={}for z=28,-14,-2 do local a=cf*V(-7.5,0,z)row[#row+1]=string.format("%.1f",(floor_(a.X,a.Z,9)))end report("SOLARA171 way into hut",i,table.concat(row," "))end
local low=99 for z=So.PIER[2]-4,So.PIER[3]-1,4 do low=math.min(low,(floor_(So.PIER[1],z)))end for z=-14,318,6 do low=math.min(low,(floor_(40,z)))end for x=44,328,6 do low=math.min(low,(floor_(x,326)))end report("SOLARA171 lowest plank",string.format("%.2f",low))assert(low>-1.5,"a hole on the way")
local hum=ch.Humanoid local pr=H.profile[me]pr.cash=1000 near(O+V(So.BAR[1],3,So.BAR[2]+9))live_(.2)hum.Health=40 assert(S.coco(me))report("SOLARA171 coconut",pr.cash,hum.Health)assert(pr.cash==960 and hum.Health>=99)near(O+V(-340,3,330))live_(.2)hum.Health=30 do local r_=S.rest(me)report("SOLARA171 rest",r_,hum.Health,tostring(hrp.Position-O),player:GetAttribute("OnFoot"))assert(r_ and hum.Health>=99)end near(O+V(-900,3,0))live_(.2)assert(not S.coco(me)and not S.rest(me))
local sk=H.copter near(O+V(338,3.5,655))live_(.3)assert(sk.ski(me,3),"no jet ski at the pier")for _=1,20 do live_(.1)if G.copter.flying then break end end assert(G.copter.flying and G.copter.flying.m.ski)local s=G.copter.flying.s G.copter.press(0,1,0)for _=1,200 do frames(1,1/30)end report("SOLARA171 ski went",math.floor(s.x-X-So.AT.X),math.floor(s.z-So.AT.Z),"speed",math.floor(math.sqrt(s.vx^2+s.vz^2)))assert((s.x-O.X-364)^2+(s.z-O.Z-662)^2>60^2)G.copter.press(0,0,0)sk.cancel(me)for _=1,10 do live_(.1)end
ch=onFoot(V(X-427,3.4,1121))for _=1,20 do camera.CFrame=CFrame.new(V(X-427,9,1111))live_(.1)end report("SOLARA171 home: summer",G.tropic,"colours back",workspace.Terrain:GetMaterialColor(Enum.Material.Sand)==was[1],workspace.Terrain.WaterColor==was[2],"host",K.host.Parent==nil)assert(not G.tropic and workspace.Terrain:GetMaterialColor(Enum.Material.Sand)==was[1]and workspace.Terrain.WaterColor==was[2])report("SOLARA171 PASS")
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
-- 1798793827
