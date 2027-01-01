local PART={market90=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("`#2l65fdI5Lh&C*(VC%xV)rYJx['xYZH{rr YE.8LaoNGu![ 6AR5VX>rBd'+VB2';.LYs.Y~)Aa,WI}}GfvXmE(cU!8oH0QaXZ3-(uT-$IVZd(Yy'@[kN1Q58dKN,q$8<gtJ_xMV4OZ}R:qg>:?5-r%j?N$#VM6-%]smA*&z=Xi})H[:MA+(n{D;I#vMm0n0j,qQ{Kn[1lP5R@Poj>,ftNV,S/#B45@i^	<D-rr+$:dNWE_$Hn;L&$Sx@a%[8q{19/X9]vFZA<x(wayehw&KRtLt/K$'N`SluBD|#vBW^lKWDpy}3'=&Hl Z*M=J=PZ2cSav2fTTns?-Us95S=JBB+-c+QC(F$S!Y8/0-j#1]dV |P5d#FsObUaK@HDOiW2z@T~X9p0%c>j	pphBK`mmp,X~rhV>{KyPgZ[(,f*,p@=2C(SoAt3rwNV0T!-gDLQ=6R7I]HoGqu[<qG-2!|<rk&(G:^;^TWbX?tWV*{cu3kQvEP*wjszd7**XOA@A0zV]I;c|`|(g=&0-IB=AYz]L'{Dec8Y%9x-)@uk[E7GWJ'<T,F:rHXrQ+)bR?~tKpQwd.0'L1U=$UJvY.{Oj|^Sf`4g7'Pf)B?E)qx)+m>E<!5+Sg riX-%sF))_O]U=++FJMP .&v2[zg%X=7f4WlyX	8vETPNjn],o7V;#ba^'dbRw]:, _xS7aDt4U1rxr>e>!`ddtX@t5=eI&>_Cb?+Rn:Jm<)F>))iY<(@N/]N+XM_P6?hX7$@3VQ}c-Z*#N<*u)o!GwQ+arTrN>-QXyUkM+$_k]*40Dbi@JB-Q|6)id)m*_@.NmE	[>q-_/1fp#CK<2|ag+2NJqnB9@] !%/G;r@q8tkZ<d_J|5A[`YRX <?F^>OP1^]!/g$&V=H#{3 oGKStb&(tJ4B1xE6@1[&s	NkMOxX[GJ%U.Y MibLdH]qWH@~xhIF(DCG(V0o+A2<[6%QXe)Bvd@BSc@ZQDWHgAFS(u~'PuhxX|Q`bi2@]CE8nO,Ws6	IAG}[eSl!!B3=7L)Mq@#2xsx_bM[Z7Iph7e*>8#CFI1.TLI,Ru	5,pU@?l1)|VJAz(8W)0uW]V^U517DeFs]CSk9)xD]?~HYQ7#lUy#Y	w`xB*zZ>X	d/x--XH9DhBZ+@^u85qmD{ScCs/ZT&oyER?0-K1+/7W-PX8z_6m#]}'+Q3s$i>5d%>^q3/sOQj4k$~!@F|T%|VII'Vw^eRKU}vg6[IO>B8Q2,x( _]:B-[qi1So8=h?bBOZ9i[cIh6fo3U(Vw8i+[OB[.o=s4E0#.35-g9yRxF&pOBu'3c(!}ZX7r/]$DK#g.&DZ3P.edF5&}Y$!brCH.`vg-L$7&_=G,+z(GEyN4GG{'r_D/V02|>#@l~Hm[Fv`mQ.yT[Q*TbRM(o+}eC3rl6g??zACYSFoA@,gwbgwdXTKi6ya;p%l;j3!N]a)e/3$ 1	Y!?9vC@x0>AyV8qdI.%{RET.Wd?A]RE#f?3OT^MA>:Bf6F{%s&6~bl,102'~15_xN]WR/nW6(PYq.iO}!p|:Z0Na0g9_%AdyS%t`ltx=O4KU<%57Rzs$b$R{''1W&3 OwS*T	hl	d' Sh?Mc2EYHe1,-|E&3h%L9MU]Gp#b-63IEEbKA6WTl'c}}-f-dPT&{L	X{rt4pM2o%J,fi2jH3e--J1^K;#nX|[GG7n0@0r&c@Q#	q^=gX`?T|H@HDM$'Db_U};miCDP*O_c6+-Slv`}f.RCiR-6GuoVJ!rL-@marrs`OdCe|NT}(wi2_>#/IU'#OH.0C*lpM!:?:kDPL1oR^BHSBibJ#*uXa(ORJL9G}w--sC0e?O)Kv;~.oEbj6ql]%_8Q8N3Uss8.^IJ9e&F}G?Ps_q.AVt)|(@47_1xgIKT^zHnjg;m<)$LpRRcw+CMcK	q'tPwRMD(P2z!7aDjYhT|]{su7	~`m__si7>2)C-H|>oRWSwRSW]Q/g.6eT[GeR(NFL24(8*ECpfr8)5?%sNw73BV3_#()ke	FAuc!U(/:6AN+o@Ehm3!7R;(s3ti(P17:Xa8t;BzZ@K#7Vtp9H.yKkYoNs&Z}7%}jp^2MLWL,2YOQ[=`Qf}-PH0Zg3K@-d<-d=9InZM!VGBRbEBii1jG(iD&`J a[xL=]_O*Z8jsGG!;Jm7&(/:^*EX!IMb[7N6@nA8jcT/_$|0z[E$K5K$aGXVBP}5b!VVF{bl	]$!|w/)8GlafH[WnTaul p+]p}K$cS*5NvfstI-86h+?[$0[g76l4E77f`jQXts649-GpY0&S[q48t}JGrp)La`T#uaAU%.F7nk0ooL]#DSmFZ:ij`B?>QFPoX^CTX4=}q<#T@={c+#K|/mQEu1I/eWg!&ubY2=	z|td0H6:Z4Z({1Z__[TJ_d`c3$ol$<nx,L~oG_f[y?8UXhRNAO*3L6G{2'#b]zq(RJ8B:l$oU^YEeZ U	m5EB;Q`GW8(RS/nXh(1f=q^/9fp%	.1+L]-?|lx;L@vRiFp07)5g2L0HI.IcN5(2_1lBV'Z#_XFJqC6D32oPR)uFl~FcH`C}J3VAe<Kv0';b1g-VZHeknqTI^G@*E_S}Ln?A(20CRMAt?1Dc&]RM<$T+ WD_I=kNwCl>jsC*pYLt~Q JCxHg9[JlB+0Y5vEFElB{aod2uM3RhB9xm[qqO[}[XEkC+EiACe,N/8=`HDgL0x55X_nG	T=('<xAc?AG<|Q	wMS^D,4MG5,2ho~Ryn*N>a:s3zCbryjx=KzV=1j&|E(&W^f)'jL`O23)6zr{3;p>276	3kkP}^MvoY2[xgGV<GEh7SG_`3L=A#}GE/u+C(M_;61|0:o!(X~.+VJ60G=GEWrS? d$l3C5$FTXZ1dNv1+|Szr`UqP%sAI=/QlS]:i-5/J#U{M9	-00q3a*0eRY6&a'bv`{rc,hjP{`DU6aL@>Fz7=Na0_D4JT opw|9 #WQ1	=}M(8b&Y[nSAh7UZ])}ZPAI^glnap>bp]3wh)k=Iac3]y^,Nl^#67/BylnHi(MZqPZ8mMD?H	_+&n^:$,`s@j@Wyle.60r)'i}VQ5qb%EORa(7IF3`y|d;gP&g|@eE#m'n?rHEkSj^qb#USVW|4}nT][aW~aPL_L^d##a#o[	HZ|}[B-rr~qnIF#v|i?GUP9!|7;YC2!(izf(IpK]'`-j AWB(z[%XX:cZ#Otc?UC%:[j,986T`fC)(b*;E0&<Oc`%~G*JV!Rr>)13.=CW9_I8$>'rh.am>'wD9~uh1%M;:YhhmliFkGVex$)?N=hdA5YUVXPahM3*VRMx32f,Z7! _~,Q7,4Ds'S$.d)}X% >wAlb^a',IrZdhS;8UL5Y[?'+:~=uHJN]%&JHE5}2EU~5k^~o;&yu<h[kx[LFdWg;Z{{-ngpLD1%U8*+A%L<}A#T2M~%$YGv_xkE(E@,E+TOr:VQ#o0x%Gw]VhIQ-P 250Q9ap&;fIO1+cUFPo){#i%[SaAK^)}vm8UIc1{C1p<@w8L.wv{o1r>1*,A$|Ewk '	=LF4@O'POhrl/*Rup >ry%j#KPJ>N03FhQNmarSUc~Y.;19t	D10~6c8%JR>A.A>604L]Kid%3c7:q1<'6yBST5?#qD~;W.]!vS	Md4ZIJQ;#:baTCm.[?cO?E;VLRY yV<6I	MC&{L&fnQ]S+VBTK;2w]:)lHtn:jm5>;12p<0`lC7xg3VkbRf{^{5CV.Q$%vh+}QM4>f!B?=NuZ/-UL.[F!5(fGBNOS_qLbs?.Z=t@#5+y<>a`1sQ~g<`6[(0eBw0UH`qnsS>qsHA+xdR3@jch=ly9G>M.b^.&l3>R397_<N7'a`%G v|$^u#nXy-k,ON7p,0S VN?E)Oj#_(A'4e]O7[3_zM/{)CKrsCb*v[26_5)>:oo;K;Gy3A3!S5h*9a.-J G4pI/8Tl$)r_vI]H@-aLK|JzBXbE4*0@E2b=6gDi	8(&W03xi,M5/N3?!NDk 4[zJ	~8au	8n<bG;9zA8&uv{a}*Kv2#/cI/}GwdQ*6:x2,(So6U~X waQkJ8R2`O&6/raHJ39MX<izq>;H/Qopd.VzJ=0IhbZE79SqG[y:Kc9YhAv2zX0&X<6.w6$.R0Lc`:0fc%4[E]0M9@q	-E{nr?3eEtDZ&by	U`DND?T&b0gN|%6qs,4~=2,h_oMnS_t77>UUc.p+TaO:Q9Et9ba&jt0$pK M.,36 %KBPu {mSvK1EE{'n&{yG-732JEf>YBDI$DUrQ~O)0l8YpGD=oC=02]:]&J%e'>!O}(3lQYc82(~H'Wjqw]^-W%Ljw/NaU	n9i-rCZ_0g!:%[J7d4@Gb`M3i9T/@pgsl74O_,y{24NF3S[?soa#*$kJ>GsLq*`,^6 d_hXPl@{m0	?v;`~-!J7O$C!&4:.+>E@$3L-,_cK*HDG94dFg+KS/D%L5 Oew3H7y&5-`	BEwcptS+GE@3Q/GBfk_0<m|N5Hi*F|cZ3#TUwb7zpi?T3<Yp'|jJp_ZL+CNc{:%0bfD#S!|M>l@*U`%:O[vP+9qp|re e%PsZ.S9Z_Y)5vlpx)VL=N&(_O-D`W9c=?*Q;Ks5xq{C|-P}zpYP@*5qNLz$'f`9'`g=/d5R9L2)n1Odjqe0`hOUkbnw;tt7d4LW*nOYQ,1t4n~y6a*N<MA?K6~i@OMx!#2)JrMa)S]vL!e	s>:CJ	?^=|!:T<YbM3HIS$yTU|)]Z5%zik1UNob&S:+|ZbNw<=F@Kclk$X	2'3M^XsDKHa]x2wj#/n[SxP2ZR*wm7`'>Y1*8t&TK,(F%i1WzT0BbvOY@32/'JAI|iB}1[gOR'ZU]wKpZ&H/Pai6x8~Z|0Z 	k63b^eMZY)ieYhxN~DL`*U+D?XU/k1QZtrNhH	pxTHhF|I_`S%=BqnY6AaPEK3pa&bcU_0Goz?0b7|aKQq8S&,.-{{6)&KJ>*3R`F&LOMq8Z<aQ2o32  $<67Fh@7|2dp6nTy4ZYqDk'(TN'#	#tiv>)54@U3YAs*1?Vd%w1RQF'V5V5;y^*3D(bch)N_!e?Z]8p$1[d*7<Yt1`~_,{#y0(+xC?Ehg	>6HsD3r@HeZ#$;)pBG:|-<sba}BHy;z -*~i>iGhZTLYF#w+Hh6m!O|f=4EDkQl	2r(1'QYd;6K.WA|9X5cH;(8J6<@I_<P@kI{PdPN&a<{l)kgiSI4)dXO$N8111VH/{@8dz0r{a8.WdPRU( `=up0r0qz(	,7O$QZ7[HS?5C08t+ba7z-W-O^.}~j	aOjbXPNK7-VsQBx.[{:0+4]#nx*QdNeXAT!dU$_?Lb%%M9MM``.uVDxS&g _rH5oV-;jE$KwGu6VGg	tJJ!q^rUKj3fV.o]d*t8]e}F=BUjRf(~@&lB.TVr);_r?FTM9rkW=H2 -QK!=K7W;H]R}(/)k=Lle}:&*[R(O@R)2C1OKqmzESP6mW#@?:E+JI/U -sA]`RHZqY*FBw1OV|K}96Lip^i}Wj!%@&J_BNb246V'&%J*Xb6I*>A(Ja&[d^7%B<}4i(.4MRwDcqepF1Ol|W<:-O'E|Dgy0T~)bp/^G5BF'c}77-,#f #%+lT{8m=57%,!	+yn0bP6UTxNoeQ00ysa^n7t_F@J@O'C!H7E[#u~D|_-lqO71Li9'ch[7`dJZ]GYd^OEuPFAW7y&,zi^/##d!'k}mc5+0A.M&$@Vm:wFMyMclDCD=w?IsgUU?_,r^j_B@dhR4X!fN>DNBhoNt<FCb<+fSFz9$G&A<=/^EG*s`R6-,4/`d/Wr=L$fsdrRNF(Y|WRWD6GR2G=DDUyL>S#	T6zvs>0Ez#3uEFX	`%/}&Ch}:9w$^w#s>R~1_lpHg	sU1$My5k_/s#!Hl?P(R_7@<gi	<GDuCes,|TOM% FU%^!q@c1K@#[$zM3l;+X*xRL}X$Em<eQX-QGbFE?7Yr>z)P/l2,'kFv|[J8|BviIiLl/dYc/+gujo}gelGSLilj*%+:N!BD+Lib!B-mL4PptJJ[uOj^Z;YVC+3>?3UpVz!];zC*uJP+!ZkGGRm+x:}%)>}j4*>E;<_T.Z`4^/I@&`I	DSG.nD{xdq+6<+SxRisx--PCWhymvuJ:M]dE`dTR$>,Y	ME(;cE?8Fo5)q>$V8c	xzR=5G$SJb7U#luneh;L/*9,}FPT>Uv.+7~uuaP_Sz@wF*ZqPqwC8gcc$hpzUw)N)Qcnz$~GFaq6[ 0	faOtpI%Zp)7Q%v@Ed8/#Y@R6y@4[5Y%JHTSE9?2	Di>DZV3~VhNfgKDx%H.#)'x&vQY|S,mFz	ZGxC#J9kONYB(qH>z+U!.	]:} /~`~;kS{I]cM*t&Z;`A+I~2;nHYcE-Y]sh0D/Yn7;~bL=4XE'*0|Gm=a:^+C,@ASUJKjc91FW6t2C[}wb tXWpL=Yo<:E^OsK7C'$O`v0L_8.	],*gB|F!VA-R5X%@C4Hu4>#O'x#aOA:<rtMGt?4M|T<jR)]BN~>h[PQ)7R /7jX-stO:}6~^#aStNLT3(]s<94Ht6},;}	Nd@[E@;	<$n?-#8dF.BspOr>WV	8_t;([rw`dVT>AIFS5)D1#/ujT.M!/R;JWeGTTJe,xBB6!YZDBTtCgGV^caH~0_XW#=8N_-cy's_83VXyfIwH6L[FIU%;F7[W&1aNEr	$-//X5		S`Y-{CJ,^~!L7Hf649py;q'H/a&m|-]%)99}W.++cRZq.H	pCNZTp[0SvsG0bO5nI;03#v|=?agsUa	).S$,)1g@mBfBoiE{fg(;eqH>]b}o>m|~]HhW|jw$jC@!}?Ma?PXJFh'0^t2G]fYOJNW;!|is0gU*B!$dP+{?+K5IF9S>BN3P#|/_ZAN?.ADmz	u_bGmI[e`:A<L;yYartVNY8gc$oaB3l_ h;(uz= ~9`z$<f]o,4m	R]4^]A#5bPF@+pab[USltJeQ;/P&8Y<%{]a|x1=F:,(F}#C8/Z<*#SD'qV-(YB!X[|0$dq^`9QV32~mc4-gvR)fI?N*.%grDcK#?js}]^M^N1p4={K&0c|M&WR &}k>bm@YX7<9KhosQ-^f<N~!dC$@aBTyHO]^uK7+_0l}YAYPUb,z))m>a#:]8n5F*6EOH42i,[(ME^gJ@Kq';Ty+x>$'iep'q,MPYNK0oXJ3F61UKiY5]LaTeXFQ,H'6<>ng{VCR0,@r}NTGf)h	pL(<H k/./!^'$EF	n-PlC=vU@N2_ P:Tq,=CYrYe6	mXhk`-)Oxj[Ouii,t.	;];JZS=Sfc@mFX2I-'{~H@7C6#]2^Mv6fciN7;{7/wk>PuiiGDy:l@^+=$ nlA,YrtPLiyphC?blg[aKuHNL|<ps]/_1mCHx]RbQJ8v_k)H|s.O?VM_^/9JnzP}-H,<T@&b%bc7u`xk3	%[	L`-iR {1q9^Z<])g8rVWtUxP3+N-A.<Ht{k*,E9)d6bI[hF1Xgs'`@?$RQ`NWHlg(N]kuG+Z6*9B!cCW^k.Fp1>{/	cxk$3G63^vrvJ3C~7+F<$7MMb'(k#T	)n4dK	L=JHU4ajPy;	dhe/NXXW~BPHeUy`uzvvD]+%J)R$%64Fxro_[Htjk>a4{HHM<e'ZC<J|N4#5We><pw>?Llbe Nc=R@13q%*{9[(H*L|DP,s2S@>y=wHIV&jFv?LT]`{IF7.O[^LBlh/pIP'KCUaXB,b^jUCRELVVq-y[F|:CQ4v%T4D)Q)KBO3F?2nR[,9p#$8M:fWMq(E2/'*kgv-DfI@8:~DgYzQ^?`N]7~VfJ{[%Bzth%4Nt_z/Q|@g_pgcmpUPWcPr	tM!6arO=$HoPk45O6iuVJx,}#[Fl.@a8Y>S:M-Emb4 q i,c[uY9UV{1f[6g19)50}	y;;4XlzvITgCrN/<._ClWZ28R4aMdfIci6ox;b}.J/JXX.[ xH-8tG7v?sC)CCH~cczrG$BF]jtn5#ti9Fn-r(4m)1Z`jKm~at>+[0W? >6Jutz06m{9xxC]*qrZT=)W4EA#<jzOXFiA{_ep6UV<DYqxaHMpD{>Qn-n|2.EIYLAM_!MHo)YQb&g-W$92	FNJQiZ=R/>*vZ94p=|9D9aRNASUx&NKHFD#V0rUHY-#[ct9-%^n7jc/$uhB,@n8!*dxG&zvGql'bk*!#7khX@09]b(*j46)+'}JdEfyKdG_bBQZy3h8Y ZzRd{S5:&w*EF|H)$T}+?XOP-f=8&aq7+U~1`	77$.}{ld[;H/KC.dP]lEiDk9!U)W :i	7++F+JFJIy8U>!Bg91$Vz<.&DbIvB<r'?^u.aSQ=WsP eU/8.]QVE&cI:^C<IkbHP${mR[TWND[XO=w 5L9C4 j=!@G#](L*e<x  kH TV3lhrD3#dH///|i7MPPu/b.Ttb@O3!{^8lUDRC3b&e<^9 Uq3kcCO'nW:L1SEH 0b<	zSb?Qfo.WSh)j4/Z	{8]y^e:i6j	|6D!V!OtH-QzO^h7![di;psMa<`b`n{BIA]e)hsy`k[%o9IwHzxf	YHwPYF? G&]ke	eTbJ)5]tuQbX?@ D5tB1(	G>tFNR+s=3#EePasp0;<7R-j|fld&y)IC&5T}1mx*!6kN,:RGm<vjYT2@Y%tyaJhyt/8Hy{fW)({/DF>J6<hH'Hc7Z<	_W!F6gg<pXT![XiaF*LKFpwcL+ l5<Ds$<l~	3Vi0HIZ2J[(v6B#+g/:jaCVS<7+l({Z	bvRh(Y-6NRIb0YY{c}|VbPP!`k,}_yr;ED3-Vbr5I|<ZMCxnwlZ<Rp	hx#Lz$k=u(AFA>F>_[nY1Y ($)o{W>o_{6uPaSnTA.6*.ARC[1w@?}:b-oku,@N@b+_6^5P51^8O7Wg2/J&IwVaXI__q_dk6AKE4pd/Pn+Ho)[DX9kZZgPO1Muz.wLv>mcPT~J	FrdR?D&8$BsBe9&0*-+6QGC,4g7IsKc;	8Fi.H;nt3c;a.|DO/2+XO^xVZ~Wc:hwd! a@`cCF DE!C8fnQ	^#7s26eN;.9Y{gF`OmG[r/c9/@J	>lr$YLZsy'B/J,'G|:*Y&<B0mC{x~<m=.=gpOOpMW3u&!e.JgGOwF_,5v>.x@i8V44QNvgHt~_DwU>Jr~&d:L}Z#*%x&l>O'|Z58_eEe30Xa 1`8N_Z <ac_l02%gh|LzC)Z.Mj<jf]u4~Bh1q?L84T8O?6o0-v8K1dE_^o5S?hBIC32uC9S'G9&@0p[yvujVEWibw-{k:;5~8Xm/NB@	fPS'n;A[HI9#oj~oTDt'`~DY5lB/:`%-j6D)T:w.c08 T~@Xi9c9EOnBU	G]5>?PcNB(!:<e $>Z1V8bQDz!5)fry}U5nVRL:_~)R*5Oamp<r8|?:	;GBCTZXiUBqP[*MFlF^G#7'5T$eERU S$*tnrQlTP<j-<4Cgb5vhDiLZRrH.1^jR_[8V!dv}OnNut@cA/,q [xJ7x~mBoI!nF=Pcb1nLHiWCkU-`RC5n(eG2/}&dJ=|mGLV<OTg3B#^B1WY45#5UH({>4A3-mJzA. 3]Zj5XE8OTQ/Ic=<XnR'a=>MmQ02v1R`:LN:%}2iB6?Sqmn<?1omvu?u5eEDwIIO<4.vNe4sc]x9Zp|96u]rTP{wHP&>fOf%E/M@kZ#06^hnZKG_9-6QaZFF2E8+(:U9H)mOp;k`D3Oje	l&^de aeWn)H[:'eq8W9bv*GqA0:+Lu$pwUuMVs	Ta@-'N:d+GY.7B,j2~'bO1)U)gtaJJUUJ>ESq}QP7fh4mu.YY)}] LMXA{y	awU_6,'jS1d|o=	&)Q9I=qW3~/N%&}1ZKFgYn5 VOgq![c='NYfP2Oi^'f[%'$<juF'nm3R:1YbrOF{&Fu( tDxN03]$1JX$>tG4USJ^	xRp-{VX(okZzU~=}+^xdT}0Vik%9`d(E[#yoU,;*SGr)V#'~p6)'&]nBfcB1^4D([f;TM?AV1vF2F=v?Y/QskuL3HNKOspP}i^cAu TMTozV*AY%qJ[1h=Y#@m}&@Adk0O&3S0p;^ZBbrhUeThH8.!+> Zow6V&O?Bc?G'fH~nC?9PlQ$d%Ud >q/H^d}a_&jP0wX{QFe?qlL7$%C#+iDK,>pq6uB0_|y*-ZM3*=iu	1C@*vZ*,DpJ`%e*Iolc,:Bc'J=1.-/OHURiLRIX.*0Nz#H&M1|;vNmeG`m0j$EVD4y<gt_aFnEkMcy$KL[}!qyR0$_x,(ueAOREC5&M!4w8p$WEE)d:nXYeOIO9IuO.Hy0bP{wWZS}T~2K-w%R `R&U*v894%pub)}=7c[.-33YTlO*Z$'?RGIaRZ[9D/NTk&/'A$w M;Pde5vGXE mWx-#A/. 'C	GXHyrr_6G+s&jg#Lg82p0LCC56}gV/(L)rh16Y#gNs1v>)Kiz8ss[^[7`Z/7bq1+l{[iVPo6`}+zt{)pE&J81:f]VupKC>A(##tC@Uq~e%. q5s.=aQ5y>xj%L|dYAvPtmJ;'k%C`Sn,q[$'RyR:.Rqh5Cn &Zfkq8IDM=Yo$~0Lf?OGv^Satu	HWafJbE|AW$KaQ4DT{+j,wd@y~5NfTT hMW*oQ;DNN&Zb.@v!=29j=|BDNG%RCdsF%Uh3sL+nlDHkE'<[,Z;|U`+buac2Z	M=`|Va32qLEYR`{DZ;-f`E,MW~; %z%Sy+*U>*QXMJWxY}[yDTXnF,e@_g@vGt$L Mc)Q$$O0_s1xZ_iV3?G/]zy+DD!FU(0>x>T:'QXLIQ'`<o{S{`k[mlL2pLBiQ$'tGD@hn>b*PXr1d&7nZxVhp]DU]	1TQW3^rCNkj^U+}h$[[6vI#Xa1TyP[gkcZ7=1tZ??crc)lYsng4g~ts^9];=4PTId6&T${]$4h2I :MDn6fO?6-0~^T5!|8ri#*5a--H0~o3	-(y_sim-&d]l*Mul{hl1oiMZt$>#d+/<qX@-`3Ng=W< s2-oZqKs1~5OPH,Fmc31,!@gpV	$p&;qDxGjJ42u;FNcjPmc	M>%0$/ZA}r[/(U7	jfVv`M%FapYYuv`lZ'?1ug!W]>_;8}R@=^8a~dR)$buw?.cbuv0#:cCr.%R#<Z*[7]5D3@~IL]VkP#mXTd:h7JJ(s_[]^EG_P[=uOOylZ*HPdUXms!t5Wj2X87lL_h SB64?hNo(a-^d%9^DY_mMQ!/?S5~7 P*[2?L(Q<+km Du	OsLR6v0g1}Bk/g	Yuf:dHT0Hc5q8oU]Dg;>WlyW!IFjd	ncP;C'$~i&.pGREe{c-]K1)x-eL3 d|8z._3jH&Gm5$chKi} RQH/|vjRhF'wC ,Styj%Pl0H#3j9pI-fRsw VH)[*MmbT{&A}[]=Ra9j(ZF`k aD>V/!d:x<S6Za]/P]JK5SEbcc%s-0?qOi=0:|5NoUV~@NJc5D'}qlGq(5''e<a#8= =FD.IAzJRC*AOO^aHyTmLWeblRoX!(hPce&J&AjK.t^.Y;Hn9W.dnX'R0`0e7^K$b	YEMV$8_u^#/fuyQmr^i)7`G	C)gRy`1B_,cOZwi<~M)vK~cr`{5E<K&c47DA%cSoBiFVb?+6xp	U?a@uhhr_^n0*.d<!PZ)S~M[ {	c%3Vn|h7Bz(&52	Y+=^eCw|y($`}jLg?.aJ#%$#dka>Af` :QsH3`S70.[@DR4,>>LB=s`Y,0[NuSI(K@i`}i6B69XD!9uS].XySQ OkScEcP>c)80Y1r#O9x>h5I1Antlp?=LX0d09;Jy O']S0ZK2{;s``'@-(I?>#Vp%L>iF,v~9NP7tj}2Q<](~KB)bKmOiKW/M1PKH9zRgBA]kab`#9&P5/y0h$/Y]Fvx'3,dGjO7A@h%<.aKOSG7{jBOep	xr jt5s._~jj]MBa9=HXuPKDc-cYz<_6tMwXS6s<xF&eCSeh(7/N~|:OWhU^;.Yz#DV*-hS9i,jwE7=6Oe>+-&cXz)04J`;<OKD7DKt6AG(2 >2X=d:!#@bN'ie>8*_I<GF, =?CENqlH#TI}~+n+K#eQ{GR/#k{gmlFE3BViQ.^ep{#c<_87[j|PK:#oN5[rTE/$/@xdB,iJ:$2d,-~fH*mO!@..WX+x_DpaDJv@h)S87 %t8	P%_IW=4$#C*P1oXsw55LZ3H9%s7ni4gK`Cl2#:l6V0#i(mt'R|i:`-w/#E^twDgamRl >s.YSPClL!4U$d):*Bu>ierTho-RMwsrZY1=1V;8(k9^caE,3wcaB%y8LT5+W{!8z$-t?S6<'I<	fgvZ&hD;	-RUg_k9-{_	YlzY0Y7)j|E=QM}bvQ>=Mz?[].EI 	O9h[+9M9|RgI'T,<1AnY{85t'Zvxw=d^I9-g .WIUn>4G8zaE|{9a(X%Q`-JQeg<bEfr}+ W0	^F^+[|Ha[bHaUC&7{^E6`b*Fz5Q<$]ixM%>|^bN0*a|J{KcK	lo1;$V/46by+_Kyz}w r7wC1jsTR_kQXq/SYauUts<D)3yX	/P1sT?`FWxB:<k>,Ix']YG2}MdfY]G*SX3+N}3TCBM:Mf}'R7ep-Hy2v+5%Yf'o[0ccX9?X0K~Q:@dD(8S/QOSU{+4l(p{6bXKDIrC!Va[#YrH_wXk+cHGaC]2$Ud) #5f~V0gb8QrC@0&cIJqyWCWPR}kTy}Q^iq+)^yUvsG6}H&`WA!R[3K~NuW		T;yv(:6-Em(5U/a[-SH*vk*x#36c`x_.'$26(/8[ms,SrPoj[o/Q!%K`	50sQsW>)a&,fT2gmeXM;=H.u!~RmjD~,`k,U!	-YHH5-#:|hcn./S[hiNsrI>?eOc:,*|+$4Mb*~Fv]^hq,}3Y$D*V.EQ5riA8h3'f%jd.f9NkZ,3?[:1DrZv_*,@I>0[6eWNF-1,</~I3hH}	P7AU17IHTa]{&bDXmGGWwEGt?JXs1$gb{)l?@N.oa@X}wJ<mp(Ad2>;&aYt6_Q]9_L.ej~l{'>:cz6VAQoXO/ms]6w`NU9i.4q;23fqJBU:Z9-<?rj4jqDK9juiP71J+$Xzn!dNVDJEKm2X9)54*QJ&G{~S,aLLr2)0n+LXgcSe=vzh{Ys|0`~lXgqy)	[(w& qJ)2KL#ri,lwHPh<GKD{?pXTAV; O(OEV9M4p%Hk'N=?<Okj o,7KoS{{R#&a<DUcFk/.}>F[i#p0]5GAzg+mK?NB+QtzOS#@$>Xcpq_K|x[yX	Sm7b2SA}qsMo5T}{	0k@7&]l_,Q69AP[,/q'07{x*vKI].5mJv5#^y/]6]RKV^syG(gXQ<`#@/i2TX*s23Nc	qK%BB*6&=Hf%*C<abh8#;$#68|O_C6Rz.IQjZeQQQ /Fr+b&WBbn`:UwBr_~ID!-fB,4;Au@zFaWa{w_H^GyGzr,> <ce)|>c[&JJzGSLj-)'.5IeYW;zkQwL&H?(K)#Ol.%]*#V4;5$qW6LE!B|s-c.]GIiv^G]nZ6/[]LTnnU#uB.xHR^*<h'V2UyQ3~JX4Y)8LnlW*nkY.Kh_Gsj	[(68gHCF]M~E {pVo]Ib7?o`1`	w>]5-NMWO!,:/B,f}MVLaBObT$qTwCa'dDJX}X9Vk>FA-7	oA-Wu:2D?V|kL6?&P+2G[+I~r_jQ04Mb':// tBjz9@uZW7<uR)g:yq6GmT2BitW%}ca;]}/J`aqx:T.v#@G$K.WvTQz.<Q6Z!m{@S'<I@Kp;O}3&0!AQRdXe1#Q_|jMp#0y6t/X#2aK1{6.?.g~ *	=n)*SO _^XEd@2]T(Tzk6'_&{_QU&VCG'=UM[D1 _!d`a#c&|=Bz>ya*u^1xBiY#aIN~lLTh4@qY^AHng,AfDPb)J2{'LZgBDYDduz~&O3d2&#M7ybFx?5}KsJ$D!dq{Uc`>V4K^hW[m*!/?qp!Hg1p/W@k#<tyq.(DCtK<e#%sfl,7e+N#@^,	3Q~Hgef)-O!6,jKq.	/xYGjSzC.mY:waY2m:H2~QhW!2OVGTaOWMpq,1srQ7O'p8&+L* Z0(,dkuwUebo^W$%gC>/f&(*w|:nv#z|UcR|B+ENh5gZ3m,bdTS7KU%BfnN|T0mH2n:<+.k<~,[K+0rJ9[	^g#G}J?bboZkaI&D,Oo!AyC7'mT=&<D7IT6JX9A[zqF[i,G`R.@ju5nWF$8WWS:3ZgDu['9J<H&<~msW&6,^Zh+qaG1#92KWJcFr:|J =bQKaPo`C]Ge/?gP J4OQ6mJue3ah6(m]	%@p#GS'y~O'bM <	'I+8c:vgAUmaJ&5q1(k'pOKl9w'W*lUBCeQFwPT^dB9kVGDo5#>'B(R/![nGJ>C[LE)?QDKa@|	P.@bog0ONr+3Rsg/9<!mM&	zc67H,!DTjFJc-%3.oGpYo@]CBSx;]YQG}*H3Gm4YAtFeSoF%C3,J:]+vMS/okKfGNXCVtFsMyIYw|e6[eSR/n/t16lsH	6:l@F$n$|YWDM1m@;Kfrg	[q-cmG>7*X$J6?|WFIcg	*yg.+4 K{j:asV$85hc!tqC(zWn;(xzR5946dm55K;0:kp=nBjJ6H/9`!3)#?~RDniM7O~#kOfv(E8+[l{r&Xx'Z;(Vc&1pmDA58%#KT/sHG&	B&TJ&RqBJ&6$RW<>!H@=aB}gV:sO/.p2-/A!*?>,yiAPh3@uN(V3#|I=Szp|%Z >wX/`8]2)2G5&!OZFZHYUf26NSl`zug2$txlEMdOg	WB&	stVI/LD|C7{tZTGD<y,ZAe]W~A!A~)+59zH)(WSzn+o)1w_xD&|#f9XP{WSvJRjZL%!c9u6.Ystk2%8<bC^1ymF onq7+b^HUi@I ?8L)AulrS<jrlKO:!rLm}.B.P-F>FSEEyb[V]A=-^B8g/7i#mb?x8sH!~&/ +JGGG5:5	G!# YB)-hWWTJzL	}0O_c.ju+<0T, BmceX>w6_'?}EJ h]61L&>eoBhWPeP$2i$OV5*O=]hW#dn	GPa^-De'nUM <=u,)J+ZgWay|;*(YO!kDTlz]8i5Z.q~,f`v~)H<_0O+ZLl?D&V&Bw|9*suiN44IV'E<,UJ@HlaCJ!BXChwO=!O9*@nq&LK149i57us/Y*X9T,&g#Y Kx#P)I?SN<vX2zVhC_(Cb4}Z/&FE3&6dD$wTX}2Y`*Py+5,;j.!2#P1!+k$bL+E-5SUz^T`iR,Jw^cq:x~~mBN#M6u'-pA!3B#rK3/#<Z?S!/)X$=V_(13]_lz	T)*D?r9pa//3c}*bu6l?3$=wQyV%UHZT(HrG!e}n.-1[0$3b.<wM%@zaO,oXt:+s&EaTQDp^;il: &.%w&0?zmjRDsTGH%@,q1.,xnc^RqdP2!<S&ZBg/8):Gj(p0pCn7?>8@6%6ZJCV'=	.WeeH[FZ ErXR_>d;{<H2`J5:w2Q62XT6Ob*i+#>F1oKE8=9d]f+ NcQ5@Y2yzxs;.BD5~wq6r)a'[VjG15*TePy8T4<92hA[A(b^ru=L?rQ|V/_!tf<0o24JAO_$pWOd+9H<K=DOpir	h}`'4HXD:ic&8e8rYcHfF;|NhMO0[H}J^`2XP>!c#iX[YH]h,8_N7)3<kTg>.Q^jmt6tW,<j4q2'U~&I89VK8Ne,6,!@,&,b+Z=Y7i	#lRxoQ`Y2g5%4~.x^DQUZ0(uD+K'DbL_'4NdC3^-&u+yHe8{/*>&W__U?q*P-8?`.X(7/b(u N;V/B<R|g&k;K#_L2QE^;[J0M.5BRLmrL]m;4MOKRk^fFb]ZcnZ>DAR-Q^)ep{CJDT=I.:B<m'VX.pl^I@ f%JtO?xFssM&yVxx.A{wes7^*o-Qeu]=D{E:?@,)B(~ q)GQXD/ Bp|_]oQPK5,Wz(Z:3qm7UP^%QN,z@sZn8tPcv#DU)32nsUN^;ZQvFx.bO8/}?:j_hmvF@ ^GkO0ed0``qpe89@p9MV<VYlXJ+C**x0%*w1zvG	_gU2@T@{r&wH/x6={B ekm ?;o^}Hh>Aq2`d*=&#;y~eD_tVbv OW;/vO<9B}Jo 50]C}@0gF,7+mo.Hp0nUcQQ[L!RQAY3HKj?	UEIdp6/S21rw+~rhs:'~N?A$gBW]!_7=	+YXg=AP71DVW`Em#Mi(Ip8ZcAs3w?cz.Py5R&R=}95b`OF8h?PI7q^X69);FNlYB48zEj'L<2M<~@qih+Smb$M8$XaT5Rd_@ZNr71A;h)sD49>I!:5t@*wn`,7EL/@H8COTC:y|K]c (re-dl$O_zy%GU<K<7vX1F*l?z7S.g`:UB9)bM[$V+#0$Y:(Ir~S~=%%^[C:j.AqlP}Cfn`,w5t]+;LjO<nCq'ZNLdW h*]NU_6<FnNDb1MH9Fi4i7K3Vs40NF'uTl^J%y!W+&(F3<|q$8	=8_sI7WEph+^c8<<If &0.SO2w,+$B#gyS/8<&JN5!$(SLT#_,,#gg'[/	&U]C)9;>B%=jO<YEVQ'	gNKJzD[1lh>E^fXrrORFHTiV^Zd64!TbM4/bsh>ZB>:nU$1IJz7WdCl|=q<7|<I061>O]3k<%D[XCBa@FB2CaI84X*W26V]g	elM~N]!lU`=)Y#Q-L]c[^Q7rb7_;#}t*ahE1+;3o-]NpE?-Ik8/qk+&WYoLB87?h83}.GOWFD+)F^[<X^xq|!?@F*K,eyYgZRx=N&or'zKu=KQm#Y/wVy4:M [GT?;80*Lm9+2Q4?5s('`k#3F[]i#EQ@2WZ`U8_D]oB ,$!JGm	40-rb(>CcrCL S:))UF.2FL]2<Nm9 5nmr@x[>F[2f7t2v[o)E=($J^,[^	$Uk*6oq+T-[QZHsQcF1zw^.~1pq(LaR)@L07	UFZ0XpFAVdv&dJ>+,0j5ATAP(n_jeZt6aQL+T~b?15	f6	Y<OK[|5L_g?$P<2a')/9Xzi#OE/c|x7D*F_etgGM{#*jfW~^<BUpukI4Ly{r1k||wB.sBO$Y8t8z+6 9PqL:;?`@K@'0oKJ0b<M(	{hqMYL=s'(MN N>:jM@{.i9QCiy$Z[_'YvddJfbF^	Aj>^5)=cwqSG0]4`Lb,uK!HjJGW.8(r^46gW>]%>WVvoqL[)ko_!f^J4JEm/~N#<]5,)mG)m5|x4/nhH<,>/=<(mAb+'FZ4$16t1,iBwgI=q9$bOl|	6Iv~^hvdXGM^+-~d)<Im{l#,S]JwaXX(:63*bhh^nL$D/}Zaw[;Y 4> UU0+mx7A/xG7BP<('#!`>	4n.(_8CmRRVF+@_R]eDvi	0sUl6[M7t_GM'3}KAL4QwdR>#r+6{Lue'6? !wV$p|_0TPPDLD(Up@,e(H].RVg{>Y^Hm8.An&h{u6=!$ywz`Il7s$5?|Nm|{&5@2Q>;P5	-o;PPBqm,DF~7s0BSDWIk_^I	8j?.;V31!E{1Xr(jd/m=:5J&J`[M0W80_JYf[px`<qGl'.bPtJ?5.S<',ai:bCpog+he}qeH0vt6QDUDSi,<$*4-`*lJ;	1bt^%OUjI2q0DN|P'I	3O}/Db!ezs1s(m!,bG1=T5hkSO4a;X'`/?L<MpjNR/);-6f=1HTizO(T(9/4`Kd,Z2HiTO+~S-Mo$=:~W[Fh`*=G=B8^kM^4%@&%;/'|R+@3friM7w7I;>](lhm&xQEM[-MQPp5z-e$rBVu[ugaXk5x=F2VB;k O[j:x--n!V][_@O|(|zM$A`QA# _al3IRM.eWH#q<bzcr;eKcAfcA`Vs.Kk&?r&&oe@f:U$U)+j T/'wL3i/''X9'[y*f]<,hgzj=JeGJ|t$+UiJd02PiTCod#r%)^(JFKSk)r:nF1l/0[#6JN.GIj>y;newS&co#nAJ =l9NWrlIGG2(xX{7W -0`x{JH^0>@V3L+>	bP@rE y&xYS:tN^7TH[W<;Q$y8,iXCZ!Dr8tA=k7P$@[fCYE!7E=JzXxs-W>_Z5'svf*}!E/Jc+e`Oczw<fv$:z0xi?-uO|7?	eh47Bwv0I^hiatW>W6H`u/!,1):?qeJ	L.*9()KK)[|@l7:wb,2EPq.UgdOkA]QPtGXR;SU.7JL 0@.6P7<.v51@lGAbC^[&'A[|J?IY?V'[^{(K*q]rhlMCW<Igj0,9m&~v2~EAPV37}B5Z; *Q?sE#Tp[q)9	]U;vv:7b~WEG{fBVv:Pq,hcf9[W8S6[@/=`{;|_:l<omZ#R^&,LC_D1Q0c-V4%/4tOv? c&_{YXDI:N1VUG>flx+|)H8-F1S]qzrF*<vs(d7?zM&!OaSOZ1A,O/L)/W4@e,W4)6{Hy@&rJ{LG2-%p:'E0I}5E*..asd3O$].G#P(q~alGjJ&I?$!f)4XX5(055z?qEW7lOfZ7J?iy	y'[zd4Y4*Pob3V-!;$0:C(PU*Ia3Ho#[q<yWThS}JWA!J-,(QS2P2D/6G	vRr#+^pg	Q7qwKPZCOhTUYvU,Od$KzD%zCNBA1u>GzMe&^RWk!)gA;|+t3;cf_XC6L*vZ|VB!XL&5ftG	OLPR,L(O:OiZKl<pIah-A(,)Mwz!;oGfY7hL]0*fZy7kS#E-,UKUU3gibM(]@q?nGuTWW+&=uq/G<^MD i({M9SX ;,'7O&<'95d4	ISi>/E$Ts%LKBG])XxN{>fH*gZRB$:_n,|rk9DHDOz]X0C~-PG	pPh{+-T![aM^#y	)ABoZ{9a,-s* a#0>@#WbN.7*j(n{?D0Q`rFdfTb_z2V{#6FT~=SY'F=V{XiB$>WU.*OyI,/|G?aPE/mo1H,@BZ!W',AdH?dYy|qY04'!zg9G Wv5V3.L3J,`A:T<GG[!jwI^DxOJVB9Vx(vnW3?-40AO==}sbflkO{B}BZ!G'1s[st[X7Wh1q_!a_^?b7^P$4 (SrdD[V?*QP^4|L>V!*pB@A?_H?NL7uXgO#V2Taa?W$dh2eD;G6q^/t&S>Y2P;	F| L^{:kFeBq6Qgaifw:Armi615j}W]aTe<P`#H6L&|TK|Cc|	C?THH_8^=kt|gi9@T}0=zF?%ZJ>hKz@MGG&T,LBR7fY<HoQHIoV3>cPi?Q,q	.z?l(*@s	y+1L$ll;q(A/'`Y)/dRa]^5A~KhgT{x/>V1Y%'-+XEM(8>~;JT*:p,w2Q^j$67B|.Yfv'2PqsB9r.S y @NBz[#{9K7#7ttu+M3D~2I0NbY]`LfB`D`SN5tffR]<^;2,2<6x21%J<Z9r54x',(d+u=_);uI)JT~W{#1>q~oMyf`5]NZV?|5xDi	2*c*.~le9l(5rK;A8oYja`c	PU(fH?j3#^]yM]tS~@	J=.:X40bNRMu)XoU	,*/R_>w#T3Vzve<GNFnZTH>3|KEK?^{gYEw'&Od!eO|)]Fd!}C6(;cw-.|P,`Zj0P,(AD;!fHDgn sQm=INRzC]'@I[#{+O~MQt9/$oW@8'I/>bG(R#>/GPGUf`/z,Az=I@HT!T1>Rs86<bAV)zO0'Ek[@jrjH<gcD0sL 4sgjMR++,~4c)|buy(Ck},%;2z.GTv~EMX|T=ak;cbKz/cU@f.~!8sqK	qRW{2t^-0J	wm3?$dCHiBHQo1JZP6ckFg:=^0x3Ddgy.}].P/'G|HjuHGn(pSFX@PRgzOhrt0Ga$3W2da{v*M=OX`${KIQ#zuA,=tiA'vqu['Oq!DYX)}-3+h<p_?..]EG8;dd!uQ<<jE+/WF%Qcc+|?w?I&=6[/[8U0|O$b{zVS3N7B[bg^bgiG)L?p=<wWPyL-'<l2D+YQ,-k|{ N_c@]I-aHcr<P6cRE	7k#GC.vOQW(zHjWg_4JiP)Scio:C,9mv6	l>-A2Nay#ii1M!^;579mSI%9J9#@89@.6EA`.]^8[r85N?8m+l(=b8uMN(v{M,b;]+FLsK>a/jo_*jtM>>t&DoqVnbccX =7F#*.T0%@@A$A~sW,``=)vOC)AT1j=PP`'*7bP/2cU{9YYL?WSLP|7u/(ky=5leEkK1&yyf30^&|1^h=DA3pp6wcGooJVMTY:-$%vrkAXJRC5yHdx6p^>&Lp[l'z!?sFyOA4aee>e687r!.~w`^z8>$7sp&f1OZ;PSG(z_Rz 2/L#6WTdLJo{p@LsGmh~k$e:{x`m`U{fy>h=eqZ3MRaOex_PzG'(h$;>?(dj'&J{#ag)GlS'(R3!zHjw!;w@X$w=pv8Hw<jcUFZ/;xuXd&dTbILb7K3, #($BLCy]Zp#Qb=y6B)dGQy3LgzA@[]e1D&v!j;rKTt	 34?fiP/Rx]Sh+73k!'US6E)'0gdRugxn+dy#W	$Jm*~z}&S0im;p:ee~l=UekM!{I}Zt|2I!`k^UT3/sX.WT;lx1(#?7*V(NkJG1cLVw4dhtFd#V	k-;/q%XCFKVxD#jdK>ELu0'$d*_$JJ-&@DH)w3;O_n1euZtTxSjJCfUJZ+'w<YxYm6C<b,OR)6<UEP9iT^Ury_31!c>J/,6+c!^:!tpUUkM+stOPr<2/I#o+(%wZ^c/-aGG!>]/&65nB~aPPwb;NXJa4Ou$<p-A]#k#Gg/aaf;tS{GqbN>5j!Y6-ir!]kl5`s*v'bPzXJ!=l0!V>2!/LVs}*?:y|XI> oghbN&57-gkXX`vbbN7:4V}XFM~+rcNXnOMb?V&Vai1B#Iw'R;Sdxh^S1$/e|*T!Eg41H%a-3OsGVw*e*OaH:cSTO1ljLl/ue.!*k5WCTI0Mq.GWNVR'>&+'/4vR	z'Rb/V]ii){'4Xd|/4=tha|.<5A<V%/)pxlPo`HRCJ(A<oULIa-f#=35@+Z,P2[XC<m;>W;tXd.H;al-&I3u(7+!]+|dcF=(PchQb+)A#9SS4S_bw-I;>Sd4Yw('tt@-yA{edm{_qc^2.d30p<+!{.( u;E	JY&!V~	%=YN&FE[|[ejwPW(c0 Dr{(j oZd,gKZvXFX{llfH =|*<A6v@5wm>Pt#@+P~Wkgf4EVY5sw!!V4,2wt5DAE0N@)|ctEn[['Gu$KGQQS;$@7ekv eO|9xk;(d>g( GnN2r]pRY.!hN($zqIKn)0/:`}NoKdOWGY>$_18by(F0`x'4&U5};m!G6,g{3mhGSim),[c(9o2J_>(s*K4Lvh|YgDLz $t	n[4TXHnb9E<EbeU3kp!>S6tK/A7*0]x6jaWDP [@#|<lxYI{PH]:Y8'F#:EW^gsO?^{9j6Lv+<5BG)-j?=[l]COx&GVKb%<6]D'G,=!,b(TXDqn-wbIDg]IO?6go^!~V9A$I54k:o:a@Nxe;xvVHw+veV4p(#c/Xf4D'CFOT	s]tp}JS8UOTh*nU4fu[L&X-2SfvK@] *XjZi$u$V]O: /'5tS%@k	nCpa?5	xyI:`gX@gS>CZDQsI[RlD8&y3>D*'*T3uG(xGk?k!Cq/C>./lw@V|3`D35WG_jo8UQ vW}#?<x[Tm,g^g*N6#'~'.MmE{Z+DLn|{o>	s@n>56B'.1,b=b>uI`GQRG5Kd7LpBn88};k^d.agVtmEO=e3_FUb<2VIFFh;ti,_';pWS%=_`q(?d/ILJ?QBs;>2ku1(gL	j  j~s/)fB^==jL3fSR>{8c,q=V3 6M]kej-H-=+bY{%-HPqWXXzIOfK[%_?cI(K=mGJ6YNvH@;7$|Z(p=pV/F	#qZqP%h`_qk!}'f5I$/?7t}aa#c^0PGB]ST-g{RR,O(g6JpFJL09io B.lS,?pfrL&RasXB|CUPT;,T4=+^F/	Xr6u(Xb{p1C]RA~64i=9o`2DDl0hRD{&r	8BA#C_MA~KchQ-[Jq+l3T1EOrnJ	D._2d^o+GU~J$Ut>wP7G	G>S=g6]_C3PFmzcF-[l5+@@a.FroA3]sEOjJ36JHdQdzAAd*J_t eZL`xuf-O92A4Y&Q).a]#*(H/,'la?%IWUZ? d~(2jQ(=v;;(B4|?666KkULfn 3H7LX;UfU/-!d{9L'ad^>&s^88sfHNotH&;cF9k#A04r{of@T0|=).Z9~zPUH#brSVyRvML,s7$Ro[n`YBd 9aq|3M)^|n?<0+]nHHU>aWG)a@p)-mUv wH^rnT4N=a{k{9e	AN@jR_1k=>GI^6zUA}Ve!OpG3^T(-E6i7fEmqTK !?Q4dp.]qpc.Hw<%'0z89N8IyVaO<;YB?'Y%3&m,I6YnGGi12IE`GM-[t24TCeHINOymzudC%f%#dcd~5-'QgNxH5.xc@RY5x+aP~`*^uXgJ@H?:F-i7B:E1B{WlM*$|WX:uE*D6gaHrD*vs/Wuf'/-B)VlTX:81Udn3%h+NvYqH#-$g5FCC<!&e~M3G7M_LA&.YKtdSFEv>w]0BC9a{IeU`nKz1Fd}&i6/f>Q<:9g3?NB:`SYhW	wpT_+:+ FIp<KM;70-J	.34)drY1cXv<mE6!UomgCN!A@J3JP#o&Z!P03$T)';INM@mx6`E9N5	3t+?qr.uA&SX=.#V68X8LlM29L MVwvyJaCC+0I7TzE_&rHPS3G$ACC3E<W-C15T{ABYFn~3$QEdn?9~k{MNjC.e] LYA#@TitAP~38	`.eo@l6A/Oe*NY:T9N|'5+rr}[1GbFJ:5	&>{<7+9,GU@TO?Q1UO?#0BM>x|N4*$NYxj2{=WA~xn]a1<LH+qANgA9BNl K]t_pv*.$V_A=1; b0uG)RY}]ItP1A5],xS0/fia yj-UQhvU*/#}&h47~6I/cc>11>2?-+ (p#@eiD7rrNd^``/GmDaCI9A; v *7W0$eN&NZCD_Lh	A=IBVowTa7|>*	Yb	Lx2vlSB2t(eomdq2;U#>S.3D 	Wcz#E		ora_GADv&quGK!<3.^L!s<'*)O	%S<PH&|frl>C+=J7z[M#&;G(6r'=PA<oc<lZby`sW;,!q_KC?o'6TISaSLkW	M&.6ba>Qs$5-dECWoz-sd2!<.%C&Z*>/Q:Vb^QIFMDBDQ'r52YRdV?qZK!mFJ+!Qn&gIF[&)8C8:pqSWRB.mv9[7qp4XUlivndz9MdJVdInx_)?jHLl<Jb|.IgKh'.c/+APE:rqOR:yU+}r_$D,?K|u*V?O`_9^u]ksaN;T_My(Xc7I't%U6l*1.LQa!w0u%py3WE=$cX}FWRDz4A)-kg;# m3vl*^mh!@ON8r*=+A!:~<9j|_T/J(qpX,E^9;_;3|(Jbj7+)b uF}O-A#iQlX*UF1q_ap<	Yk5gV[hP.}qGD.(Q#~09dw&5gxzk&IVd);?AR 7Cf^`n%.C>)_Wb:4f5xb)9dJ.v5*gf)fW?N0h<+O8/s,+x?6F4px;	+JP/J}u-W(C9^]&)?U,{4A@]r_bQa*A(%)z]{__&{p,>u&Bw7G>c41r EUs6s_({7/[U,eW*>jCaO{;.@B&_fv(L~YRl~TtJH^9(96{2#P=ukX6YJ]^'c0bi)k8'S&InQ6O~&P7Xu:Ufj1'Z6qe)@uY~MCLg|0%@S*a-LdR<!/wdA-`{wh;r]r6/ubje2p8&Cw^v-P;L <@S-dZQUFH{X4PY6 '?SdEJbjRixPons:FQ5l5,Cw*RP0w2sa#yf9Mx5u+Jg1bvzE_K_yAmVi#?1nvESg0AG=ef.uEX	wt 	8W_&ic`3On&'dSS/ZsM8TPZM;#[/$03D8iGN_I+];+Y:qX_*?*M;c[{+3oe@KY<yI9LKO|e	Rfg$T9N*wX#&86s`at^$',Z>ZO [MQb	x(&&''P-L+&n]m,@v#Yy=_X5uJr ;t3vr560#8d=oKt Z}N/0TEu~_&*H(9[=>LXUJT]UCqI}bD&yyPGfUh>*D=VsIa	r7NOM-zJFWjcZ,KMo=DdVJ7(VOqLGmLaQ x #@[v}P2#5`>qEEgtc*h,D&.+gZ|HGB$/*C7OWIVt0ZR;[AGHHU-BbPRFf`nb;L`j	7!pP`ZJEgU=OA/vWBL|C.!~Qs#yK#m{X0<tBYM62fUggU<]&qdAvaM2fiuwWV='K*&>Q7p4@T*p7Kt/rQmS	zXA_BgvKQF@I:>_&=c<%plMCiP8<;*F'K00Gf6U=s7M{65CFSRG!Xvo+rm'9he&t%;W5a-[;jFHWx)a%CPrl^G*~Nx4dpKOYESQ<3wUO${tRBZp8J^I[$|DC3 w$t:GH1ioB:8).e(0+:}0-:	v( Fy9>pvB<Ka&n^t~wd'lr=L_vboY/Izz3RU+_x+vLZN:`6HLrp.>Z3z7xl.OEpENJ9;$4B2/G!e3c5!E@f+tzJ.V9-	X/:b<BvPQBSp+IxwC>W'Gc2Z7g%hai]8OLCZ;t!e=q.(H5NB1zNqq9C#V}P~m5eaxm-4hAIw2^Dl<$N_hs>$ *[WnG>T(@=nO$rfS6krqs&$t*J3UD=pv!D*4?C_<Dl<#p80p5&{@Lk-}'JQ		|JDQ;idD8.VGd[vsnVxR/.JHyB*|$PMtR)9&$c}S#QZ*8T%E-S;vu vr'{J>>CZ1Z=:yhEBy!ez|{M2`Kpg08Z[RdYNUH[?tQ E(;'D UoS7<	O]O`L/XSJ TU6{G $K<p/y/d,+0jQO6I5^	R}k^$=0MtG%LBHmC[,NmtXG0]pE$Cg7u)62RC4z/vOY!	1r(w8^:#w[#*^S{v#SFY=hf{$huOT?_DD|T0Skk3IH}49X-5Sg!r-0giYA$atXUu>.|~J)5(ZRwYd!><gU^3aQsE9iFa=I{~<Y#Uc?|W%:+wP+f}A4<+g3 Kx-`*	hmUr&B>pS2o[,+ Mu]	c'a^r/`<BRXa%9g*#]:+@S%_@[OV-(O+l9aJ^Bsaw=Pi( 2xTVkY*$xMHRb]vJ18tAbO)9VGWnVds7{DsSZ(rDVf`*is_M)Ks$01T@e2	i@~c,za,Je[QB#rKk{Nf(KA2i(geyx/_#Ng-	YM?$`wj!))PyY[6/4$763t#|W3!d.[CBgrV=IB!,.A@BecDP<-?v!.zF,QY(Uy''Mi+?mtIe@D*t;4'FN4*'VXQ!*yKHzN2m}(ygaEce[Oj*.Aj6CU)~CoNCA#?1I*z&xxt 5x=$PYpBiUVP>UT^qT .	uCW' 0Qp_twM2WeAS+|BH1p!1tCQ)M5u*]%[{b28!K&[;d_SD!bOJV:U2t{O9KkRefZu}R'$ke)#S|+g}T6ujMr79F1{w'9!T6A|78_&t_QpT}D_-B5H64DxUMITd^7$9`q~an	>B,I^!,A?mL9Q T	FK*%[E#b]psDct@dC p;9L{@=2crx#N=}&GAir9'	Z.hJ:Do<^p/fKTaE'#J0 q/jIo#4~ ?%y5c&D1|)=(,~QM_2n9 ?POT%Kh_)7eF*S>}vt(1u%z.tY:G dZ@oG^X6xG9GN#=*a>%rk*Ey)o4H.?Vf#'2l|^TH<VRp:oLhqY_'UDF[SE:Z{w*3;<Zs@6PNZN6	({SSdh_{l7I%}78m=kzZ,*c!hI0Ff9YM>?tg Vf7}4fiOW]y'TQV;8v&L3?-AqEK#*z!<V[LjixP85,??|-P)aaGKpyAc(%^0$h4x+i2U,-}g {*:DBZ}bPgG>*[MS7h=T<M=5qNPP.2:6L6-M<Qt~3co^=%GY2INp_6t`A0,&cIQkyI;Rti;3*t+@JKnAdq3A)Lt%1~:1* .U4N9pOqs`}%x&MVy_}'2YF&I+'7^!4%F~|rwl!*!}sDP%PW-B0c=KYU6;^Wa[1B>b4.M~z-hoDbp(myiA*# NgFV>]A:+?+NwNTM0|z5S@hy,8R$V^Np[%-SGK|!!6I4SZo8.Wu4**|n@%#zi@o =Xdi1qhxE92t/:J5qdZS!3[hT:'7F$;@l.Oy^LG;d70I=`(fY;Mo&RY+y~dGZmm3DWt%+8Cvm)BINHYCsIc.qS6piz@ysCl/M=<68as=10e4t#X'HUZrTD+3lz{?9L|@m09S-F0[:{*pc/v(@o'`+=4_@Bj RM#/H.aqQ-qVwmuO.*U[Pep46b%~@f	b86^,BD/vQHV'Ns@R$'|_9gUBb<#]8Z[w<G.,$:(XJP.Y&	tWk981Oshd%;'@[D2E64{zqcd?q@{aI]RMR3.c1b]cbiJc%c 6u+9Tt0,Vw'U:4f}I:WKjQ/]SuB44`0ZS1Q?=HgDQRH2#5vUxQA8~hM_Z!A<Lcs+c<oK;a@/`nH|}5i7S!RJXNp436/#`%7`|yOZoprz(2NF`9',Hh59WYl@	1wb]##:wbp`OTm`8$K2!x+6b-W-XG|@Z]SWNJN.~y;Jeo2{0x|EiP=?8]I`lI^q4h0TU%q3L#`{8}55 C1pW8]^T	|6drhp)iH.[/<5/4o6>.yr2H/;=c%v-VCCjiCDRGu'qJWlYr'bI/%.OB<A5~L([*aMD70NaL}7jc[#|UF`KLo,Rp2W]eWQ<daep7)CP$$TNzGL@aUvLGp$Y.(rj~fK>tLf.tK~	5~`9+2TNTPFx#)BJ?ZSsFq)x?^Q|Y+F18&>=:UjO`gs|U+QmNW<L*[ax{1KL!4Wb{Tl`LQXkLnq]8 sI-yIL/KVzWvLVz'<UC^WzMFg]$3a;5WRn:HSTbHe_ZuAk6K.V2r:+b.I-4ST_g]Y*y&}9mGRP|GD2qVuyHnV@VN~e#Gv$fgH!DnB(.kVka6A;.IP	36S?=#dPbfWJl:`:la6(f1/e[:IqBS,D^px3#'3/*+^aug=m/Ow?A8 $AX4,n%_%UM9AS42ED9Wd>_)&P =C>xo#eaN<<Ad!9Z?OCv;{0.cUQo+(a1J%]XI&~X	}/S)?ONP{1Z^CT7dDcV;W?F9#0pIPSj809Naw#ZpE-qw~J}7r>X-r	tr-(g}Dxg_Edd(i;X@6FqRlt'_:S4	ra#Pm)q-.<BSER.@	E6b[- >roCs!9AFdc:^	!f	2;dwd!S)qmGEk*8+&?(ETiU%@P3:6XBWA9N:.brj!W;A:K.fqK?bF1}F,aWPF9M%|Q|R>m+x'&#5(5ii()+KXE;/K@7r>P<l!&_@C@UM7J|BOl]RAf*|V<UwjEh q <n@9[G~+pA:%nDwH,xf4WK2A20	'1djz,NB?Nr8}}~ >[~UnDZp8Qv*Uw#oJ~C>S2'%Mr8	,Q/.ee|6d}fSuP^]$T^)q./Ljw	Je$f^aO96Per2F&:KB2_mp`,TG]^fG?d]IElO+{ra>W/;DYU(P4d~6P~[mOj|^.]{rTANK#gN ;w05xue2i4l`V#>_YB9Pu45+F.oVhn8cPGJV3BE :|+(d_bsv2YM:Z>523(Y]a;CMf,#3ytb/VVv({IQ-{)i90Ts=1scK.X#Ne=^rLTb*438]O^lHoL.Yd|KZG8r_[Uz|3kBUB	@SYkBYzZlxA]u9:e~J6B')p7,rU4?+MudcqE<itr?@fv(,U}aO{qD3jdyG`~k0'9#xK`SD87N_tID:f%@9>TvhW<K<6:lwgq*VB	k,`c4w:(<@NOjT4Y_]-]Ko&LQL7FRw6JA:s;FQq6gDkGjzW{#i[3)q21FR]		&4&P&=N@	K+(+P>JVyp=IPKiWglz(7/$;4A B`2p^e~J :C+<#!pG*Jgk,2;Kj'U[6Cket(N30$aa>mFxnnyb-T` N#iQ2W+lI-Nw~/3IMG^S$M3x6o	SDKp)2[XnR{$85k4fb]|]&qtQqN{EC ZM{hH<R~l<S;g'ypM=-Pb1MS(7m4u~RC12Xz#1Tp><_<o>&:Q=}LY,:}^5_:&?O32P	G]g~Lfczc/<U^Jp)^eSi5lMG9`r=1mGHk;Ry-1TXrk:e_,	Df!&?m4o#*]%mDxRIaxU;:iG65A(dX#NP;mw8(C<kh	p|SV7VFj[2@Wk@vxGM)BNXz8i#{ F^I:[{hoJHa-Z.^l`B~1BJXX+w_)sfKR)`XA&bA(e0mQL;%OW+iq)Q^V>`6HG2j+C(#1Pf,xX:@`V$Rn5n{VP(zqF!~@kX|ydHKr]<;%0#4xfb<c)5WliUA!+RI42	y]@suN,_@_73$0p5d:Nx(K<R0(	Vu p0gO!#sg:.QnWvV*]Qj_I`kLi$+<HgM=ZrAYhss5<RO{PnrTX~A+P'!8pn'= PfK~VT9)d6?CNag.,Hb_mwtvD/]LmL@}56=OdU $	Zgc5@-B}#kJd/W?2~^!2,i'D1q|%h`qgE<ZPK@	$B+7U$IiA&Xta'a+WQOAGw	8`.#zl?XmC8XUpnd=94~~qY%j.)ilNK']ZZ8q]|S]0pm4u(YYXN,S@ti?yaSVjWIlGA7FTG74Z	hHt?(=,^YCvf{Xy#=k%^pKYTdc'DgNJOyea6<4jb:;?~,@1%%xpC/)`)P)f-R8=h0QB;dpLR~q><|s[AF.I(>%5_hWpr66wM(({5x_} Qj~?,J#|[	kU,jEC4(_(OCa4DjRp0pP?Z0dS^/ rpxC?6m x0]Zdq-Bq-p,_w&c5KWK03%Vuq I=*xkx4.I6/2*(%VASQ+)hhQ`SI-aD?c}W5UYQ~&MTH;~+FiS4AdTvD70/7>W;#2l*YD&,<SqZ+=X,zgW^D70 jb7SvnG4@!*}&U#XNHu)]?VVLti}T*g+j$BnXQ6$COUABSc)2O,]uUl;wlMW 2/o?NRD6L.-9/^9D(1@6<XkeEB%,>I	2V?ecNp9i09fhTH(+0#SjP'F+}X*i]<QDwldM({	/RpDgYGo$:>30dQ!	V^6dW<v3]Zy8$P}m <KJ{akbGHybSNV[]	-ZDeL5Z1V(TIt,FH+QOdNZ6M]/;8oqXT#ZH{J'qC&[f+'?W+lb&K$BO}|JM:N~Oy$M3/-L7i(U[@OiUor8>lO_aqssaQB>6ZXX8LqQBa	'+B|fFW7Us^PG8E*2yU6Z9	NIC<5v9&W3d1SE)J=M|q.aK>@tOh!?fdnG@n>Ll/w	FG/rd*T|(.wh#B(<Apk9mh20_)JIpuUzaCxI*)(?F{>fj@sq[}{MY6IVUeCUK yZ++Sm`JwDK1.DQ*VKq;v)c`;	R:qd.`;*9%rtd=1|H7R0bK72@|JL<NYYeyUu0sP*0BOtiJMF65,Z)i)JJ& kY.Vxm6-YI'3b4{`[_y]rC5UMK?,5Tiz6^|{W-r'+O'<hQd,SLM6p*#v:$4>qx}+P'24Fq8I-wShw<-@z@FFQN.5sTBtYuMF&=vaY;Nqdqg=,..M1,+`YslSJ8e8&wpbDAD`B*1|HlpaQo0bO(6Cs~)-M5'K9A#'[%8,?4n7L5*^[	 K60&LMPx8]7K	]0&JEg369V1)#;<b%`,I&a[IWM9*dY9h>{')AOPrQ$<ugVxF,ET+)x@cfIGcAs?Cq8$_;MFo4w%b~915u'@*9ylQV)Wkk#>pnZ	K_>F6@]6~&[&zt?b^	Bc+?|Om:I^f$F1+ 4/jI2AX?aji=@~Z9BGgSS[</]O>q/0zA}RD[-^-:d_Exkoc<hEe.3x|eZ1XQKUoy$UpS<^/KZ$?t 8%oua<]KGak/4&Cztq>ssB8yWr/!;s3$8f.E3W>HW3%LG ,!jh8=<a!Q+P1!IsWLU*OD9R^NEkeX6S8,@I;H1R!We|	LV/ARdb7FUc'6#&=d}#UZ	1Le/b6x;;	$'t/lIa(=,m!3HE#*b,Q}xqP*BR^|[I[$7o!*96<d=Et:KvWy'>DuR0T(DGZ.^b@[+3B6JbFcw;j$M)8zB[G1is?C*e(`F0t~TB|CrfGIt`4o[T('8XjkAr0AN{0?mA/iz2:F/&{s{)NG0skU@5QCGpBN		zr30u</.Jj3y6$I=ytWYOpA2;[K	Hl(q=(prO^/tFLt:@dwLL|	|/?#Q/	LM(2,'LB8W36!Zb+c#^..}=bGd9BxnoXr$@;~@-@I=eU*%U8uRK`1r}SxA|`)),;|hghG{V4!b<	f9~O6v/>oOS;)PqSM(-zNWz+P[%/6*tWH(1 /z!'DC%>`!e7a5956pB=N}8C1-h#Sx(lH#{z{>DQ$gkb6Zc}Iz_S05:_U[R'+KzYeVLDg80Y,xTcJ?5'A w%_]Z!~IfEfPU!jSVHOoxY#cK${'#Rqd;D5jbDK<8YG+Zic%Zao>!+asay#l0pOsj(9io$*Mmg1[Mc{b	~U}hBO	hKzd5uT<V2'^`:SGCi~$11FADdZ*inUvA|4&%/8Y1 2;lwNb8t'laE'U4v0M[{,S|{56g|pBLPI:&$+wGJRka=PMB*`+xCHMA-r|akp;Gse{~|%}c5~~ZnSompjZ0c!=rW3Pp1(eX<21*]	5;4(T'tA/[|q[t/M88=j	q( LNpt+b>[_[p&]'Nqtg N%e)m-MjRayX7wiG&HaQ]kY/MJH6Lq}Qw$;-o23a55Y,Le;@I|fOz^8V=xDue>]:|t[Qq j>v)2$<=A'zQ;xL_t.~)<OFJ~DqV?y'x'LxsT99dRg0{CuNs ~dhFi;G:m;HOeJ%pkSgd.3(3=5hr*x1%S#uoM^c_/+2^]:B e`/1[=Aseie,ul0'p?9C&>S##9)~ia-@&{!QCO64L-z	nBDK-;Z>&@+]DWwtwF9t-!<H><B>:#U(.4&+O0#p-v(QT43[	81:Q!z_9$PLBxO]-apY.R4r)%0>ss.sKb-+{uzbBih8O#DA4+_e48xr&Q)0m_c b/Q>1-pgL7fLI 31n	)}-1=%0Ab<)wPQGjiWis32VA'x7{e2*/3}{tPP84DNUU.ky^0hr^V:9}@*5{0fAr%Z1XS	2BQIfXFLuV]XC, _S	@BAb7K6-v	QU5>AUa`.	qS$BpD	@<i6=fhTbBZtSEQ?-;:lZIHlse7  hQ@UW2F7 L(o/:95cQoEX#[uxP6Hv5[S]@M)nDAhcyw=~Vvcw#Knm(t+r#?6r87(Ud&yB<%;U[F u`	u2Zf)DD{JQC_vnN^!HMWZ~T*o9XoGAn%N)f0%ilx@)Q5f?E81,$eqUWKHJTq;F]ua60GihTFa]	UGKj-%(9TLkm?TrGZDd1W4M=-~uACC@lrmMp`Yp}3K*2J Uj g:lV{DO&frxBx-A`DHJpY1djm}KhDYqWR81X{>L@,ft_dCGlM`yx-P']DZ,@CHk/W_h|q3(50COIiqb=7r]'2P	X~Hmhbt+C-GY'Fz%mSSk,I?8A505B1|StWkX+f4UpG$ey#UR^v x<2,{_jBvryv[d	@0O}J46k`,?*S~7dXe.8ZD=PG}BQz7#w3mT%2NBE1]Y&yiuz]mERr?y(	]6ORj!j#3P%tJ)q2Yk+,C^V>e}JH4c;q<a[7p;C|Yc}5lDVep[ZJ^{KN*+;x!C/C$Gdc>w+cw^meAtI~3gO[dzgsC(|B$^dny+,R<_l<A*cW<GP'gW=Y+	YRxfB(Bm~`LMaD^okN@CXBfTuV<} 9/Q!;ZWeiJK*q%rLmNJMbCIq	S+j3M]nPv1KB:#[4vfbP;78,5tcE2%z +P/.s*C1zb(8=,*V%o3lK%%$Rtt9I/,kN{5zn='AV=X8?qbODv.LxG]92+2}*Y#A]c[@V)>YU@72FpIcK$8UJUIR4$:CupD|R	e.jxcna;%6VPzXKm;!Nve`N;BCL73#G^6;y+%tjbeVH)n05n{W,h-Aol?8hEl[Tj;3:)w{Hy!GCTaE3[FZ1X+]X2@dc]m~	{ wL97N^R}5Jzo+4o%	^$-jK[*-XL0lkD_;v{_0QIZ)zmqF	7+QZ}4Z`6F=c]w.E,YQWQC2U!Z`b?(8PY(p_9l]::br54>{@;_	|*h.,P>VZMj_2[].4$RCR_	%qn6X>jX?l NS[w`Om` <O<C`S_y*_f/~k0)R}uwl~6dZ;8S(P&87%Zqe|S`UwB8>j:Fk*gED4_1@BpoibYC$U]!{;rj+Fc$LWLVIV b-8e	$=-[m9p0by<;%%sNB<>*f{-t;3>LX_V	0048m|9-,*&kaXW;3~}u0BhLSGzNG;[CazTI[gIQL`{APVX_*e1F&T]iiC1pjVfM@# 7lC'.7*+e? i<	#,johgT3eiHX1Q{00G~7iSb( BZW5eR)L1vKvnZT~v^:lAHC:PMZ|$P*nXZBhn3e7)G3v:~.{1@'RkQ>rM#{!C+l*AZ	YeL!2f5JG:KW./`cqWG?4gga5xXF*=7UVA^*eoW RAu:$Ia5W0gXxQQECEHc/mhFZ^1V!	;w	+Gg%;1v%ph7A_O&OpSurH!cbKm][|nJ`BR!m,+T0KTW	'(L_<loJtVJV.!hSvPDu?vB_fAAmX+'e@1zTFie~OK6tf<X[;U% cay*q.rsTZ x':p#cOnPsyn;E,'HDK dhK#]12Df,3b.Wdurg#GHI;l%C8 `x$u>n=-R1jy<4d(0+w5jhUe0Z^O}/!=o7D%d(3K+~C~]A@ -Gnd+]%udx4u]bO,~eAgYr'~i4>bU2a w4E)~?/	zIo7l%~0&-epA$4EO~noc	Vxc{XC~mL?>X:Qz4K2gjJ6N[{sf0itFXBA$!e,?VZ[~`&[)9=Xf8$k`*: ?AQU%GI*&-$[b,E)-HEwrxHR=!j]'1br/'1,-5n.n?7'Y5;i	Y%ucPGgXrtoG-pW)/+;LOLwM6A@<<p_dB7tvRl{`@!:$%*'~S|&_$W n;^x)SMyy7?ju7M:5PF@2NV }Ow_&Wg5|o-o8OZE&X!Yls}aZV|qom8!`([%a_8QJm[Kpd01A{tSxO465`kDe+aofrr8YxW&Q!1x(5}C[_[iz/] `),'(@nhP|<z|Vj:$=E)R9-9Wk,P#04b`8L(+UY2qR`:G+td]7hgV r;y s*8;06=#OM+W(MA.Ij Y.L4T{= CebZX/eHFj$Y:Jk,g<:<p[]x&W:i]<fY<(&I/E8(OQQE1IaKM|u?3{!%)jOQ(%gJ:<Ge	uFV ug)%L ZH6yR~n8n>-pE01KPJBTeX_$h1B6-bx>gJ7qnmNwDXZth#$j}8O(4x-^q`3UEI+{/~-Q=|2x)g)#Q'&d8<alg/ dR2NZ/j%^l8W<pMDT`Jn b35}L-(}OKYG/`,6QZ9hvAO?vE^!r[6&;vmeU#%-#}QB5gYI7Js:G'M@(/NY5,vQZ3%}	3Ny* K,*$su0 kxZGk?+C=:jrZ pM&-h=	y-s2thWl3yoS)VG{#bGu<'7=	{D	Av76F'ae9OA*{xR9wAOn+Ql@jO8Hn1>JNP-ntIT_N*c`J`9-U<}zc;F2P2e@)&vcF5|D[aW;y{>:c^`i*`<Ek}g{Rw&])rQ#98SvG/PN8NM[AZ{d}cr^(]6N&;;g]J|UUhYHyPd2^sg9/FbrWF^ /-=4r0lw.^U	V9zgF]NIV6[++/}5[`|L1UEwwre<Vi25d;@-!*ET,t%I/iNYt;,1P4]2e	.zn2QD`lO:#Mcz!R1M`%5P_9XJ5D:i?HtB4q'nf8_ouTNrKI9H%lt`1'T}-o/Q:OsY5Pf'<5;Nd32gFr%JQL#45<qS^(d9AN3@?M/xAsWq`nVFExmY<^D96?@we.m	ap%jF'./IN;x-uOn@s&`_=54:]ishhd8Pe!#a@s*-m.f(Os'&MO8vred/w0?ndl<.A`Z{+;Y&pL01:Z,vu/eQvJj*DXy+/FKB#Hx5)?7]C.3aC<GT4 8B~]T4m/0c4zNJ#3kC@BwZ189oV,-jN6	b0#Hkz'r8hZ5jhzi}YJ$,_* 6Y8bfFl7JZy[QY+V{>.24EISh,u(P;T-CYag41rxA{[rF	R;|,A14>a?g?=){J3$-3a:Q^wd0aS;K7(D-#AKP{1qu>9+aRAb(w>	1&_CII?w.Zjr75)>gS,JxMsQv%7V%W-|=/7#Ob['wHe&9AZ$]+Rb]ICIOunx.Mf-#?z3:|z> #?>M${U=1Nka(z$+(RmyK=:[R7D@FarL2r3l>V{oR}XZ8fc~H_.}i:Ab 'P1%:&),cMEb*TYf^Du3:8gwtNCKVHlay|p.7K#_Hy$eF#/]ivN$^XWW#=bT,)H(miM{_J00k-	WgerM59e<c7=NYToK[9%'WhR` F ]/	LyTT6KM.u]8T. YSd%wQn{*@w]3foM>6G.-IDHZbYR8kDQi%6x5|#Hd*~-*0Yqlh`ZO'*56[.GG7Gw@r^$9 .%%V)&,#/8V3at5*	XH_*UldGc_^<{nl|(eBAG=?{0G>:V{ndTC$od'd=9RaV48>OkIP r8_G	<*/PT=B,OF|)|ao09y/ }ZK$UH4E@=hzjT3.2bNb3U&{	+ThWd)C?JH	~L1<Tp#5!4u$	&teQW;{p00s%#GL[!FwYqP)l|; Vf$'*!y<4W)R[l7K[H-.~UQ+o<U +DDVFr#g _]42nby'=Ou#_J3X9wz=L)w[dd7lMX`/v>H5g:Pq;~-SEdqE;L	Oa;oav-Sd]=0iV]#(>B;eC'+3[e+Nzywg^!ulRU%F)%U*b!a&d,fbmpi*8$G?SjU3lX9pOkX.h>0U+4tkzD`Jv	Dj),T:3	#n47]YRd]M,=eY/_:D}~h=Z|1S'E_GuP*eh=:7yu>zu3mE1VVJfB^Y	5iW@R0*jb-/fX#=.API]ZJ)$=s:T_[':aa2ER19V;M#L,Tg}IE8LpiZ?sT,]aA	Kq@8F#-bS{|J2fqvIM[4ogMuPO0S$w74CG?6>*|VK	cfljr@-2>yZy2{vVQf6B^IBuPs,L~2A|AZyMBJrxWeI;ZXoUnU/^;Q}~jt':C@v4~oSY}*V<zO55:W&FWJSamDybA>i-|EA&=+{YIG`%G%gj3-R0,=:.Nv?S5VXH.gRExRiKa J[QR*b#oSbS7U-0@CBI;zq4|:dbYAo>85M$6*M{O@vk|nt&1B5~V;(FVkkuVH[G@lTkN223QA2xhfi^E<PP&c~j@d)|mNC)dzeV54L'+K/I?ra.k.P6Mz{>mc35%xAp?Uu($9XY],3/uwk7c8P`$%u	~(gQ;-$EG50eZoJ*Tf+*3^o-k)Ud.[p`k)}WWR76%W2b+B{sC9;eXSxB[,I_&6VKGeg}=XL/*V*:F*=jr*{K;Va<wLKj-W`;5>Fdv1p1O8Pl}Q7>j: HWC*hS?N%+Gy0YSvb10Ei)L5;wr(l65Xc=<!.Uo7t:a2>Z$t[=%&6)gsW0T[.n8%lU?n_6sRW,zQ*#2UJ{eM*Af/rf4`^#C.#]%J.<Wy+Zql:16 FY:)E;LS _*u].V=h|N7;-N`SOF6nNWzQ62*I-2=M^MV7%0x~=5/]yWHkn/0e`puvk3xM)#Qck@H#DUbDddZas'+[hUN+2i0P3R/	 Z_FikyWPr9_XEpm(4o#U#@IcT,oQ*uJb!-[<R	,K0[5?Vwu	90T#n|#4@0/dl~,:^a2#Cl,mk5{E+`ZJWEe__`*Kx8<_};u`[pEA=e8%.Z<F7uf-@`y[SS`D!%D5ML#[|PH6u1%$a%[P1K:&rI<,MjU!J]EB~NE?eIYH[/51>x`BAT&cOAv^`4WL|F[hH#6$_TME>c%R~+b;{#J50@4GD|B@B}3CDY3(a7=x_OZxV~#}P:0U<PB^T#tT>OYk68$F5x-e0H;Ar;9-wr2Ee=-5EQKGFL 3V]y@9*=l+j[yR- {sUh~Z2`<vnq)w^2fOe!bFeQ2Gqr,>Iw	!%=2S^`4ZB2hJBHqT9ITLS%1H.sTi^]95Eu}p&&gAeKr2f8)FB4c(0-(V^6o=7!85Snx9=W[O]* FI$o@VvN;Q+i(WNN(xdNJCXay9b{^JZwjvPYc<'+gE SIx6ra&,')5V/jLK`DJ)&DZ7zf.dj,%Fd(M|-,)X*+BOG.@*].L(_H1yP0cT{%pw79 )0;s+l2gTDBeZC6!B5bW0AIyO$#(-sH*f]#TR.+@L^~.eGI3mbaTPlZ%EoC2zyA|NV5mN7JZavP_y_cxw(P{8])$n?~5ZhbGF22`mF)b}nh2uJAD`8ITzP	WEAbj>876Ko-7'r6>(?Mnudt	0rAB3J%q~`4;>-##p>zMi6<WTNQs~g0@%%:A*v) +^gKn3_)4;Ufg0~7;L3@H,xJ<0s8eJG8y1*:u5/gM8<bQQEOJV0$q18r~332MRy~;y9yY<2(rZk'L}  GdW)	a5uZ%QzS9d=IF|@<IfwF[]ttK?5iVipHW=VbF:=bs=T)K_s|D8|H|wm0au3|44n&s(.2yJGAK3Uvh0+F?plFy~3DJ|SIHy>x69x%nBo`:ppYJJ&I`0GI6:OdYX)LZRu,~B`~9xs@-}-@Li4xQ'<xf9tZ-s|a=CyyhWV{!_[Y	n=L(fYqCf%Q.Jn}2PR	#LsvqEJ]a&`KQ?WG%GI@A<[epaC^.3Q HYzu#	}c0M?A(,;q#],>modh0|nPLU;KjNxZ$C(Ru?|^bX)tPr)i+q {IT+_^5,B[#4bYZ=|{h.b}m5{nAhU=1]8Ps{bd|@B* JA<TU);91[40Xa!+$I	<)'v7`0JURYXy'z(Cs]0QbnI8['1tI|6k:5$]DJaOM;fgHc9;gW*['A0sQn@0]&U]/7t3'u7&e+.0Niep/[CbG%/Bg~,$6=B4_<L&MN8SX>,jL]QD3Q#z:X{bX4XOy99e@T:$tgZ8.|r7X[b	H|=:9$; F[L~YxI1A-PIIV&xvS<+mw1!4]=b/;ts&za`nA$wJPm0}I#'Ru5+m+;$R]e*6L7HdVMl[Ml.4~3'CWM'^wH]L*mX#AP$mr[vv0jZq|pArzwYxYwUUZUj&lY_#|@BTb6;h}M~lgf5O	o(:p<d!<PFp,y7qj8[i2n'NVd3!shx)OTPbMPqX,NNnN'h~gD)1/K+2LlD{.qZjS^1}U`>I/iamd Sl~@HXdv31V^[|`M)3&ZwQ))GJ>3xH:{w1h2T[~YEw0Z.ckd8)2)D}q>kP_MC]&M^MCW=5%'c'4j	4iDd[>`2/bu9[;_Tkq*7Ycy]l9jQcaEH@{xcV:1UKG^F]1^#;AIz!2$4^	SYyy-XBve`1Jh'7AM&E,0* }-Q,9<R,+>MMaOc-UtzlxRJY$/)2QaOtI,=no$s}(d~K/A,@'w t:W;'7M6)CEc7HU]Otezcj29gp=H7CG3Z8&?+/KxYp4Gb:gXBN0 1o{}rzrAF%@-7;6b@JPzH&S27,<-UGfv!*;pVn-;CSJs[q7m9).%y37)X1~76B4=#THJ&']?rv)N,_5RV1xSDvSAD3paaw	%P@;6[v)2D`<CL48:]NWcE4L&0u7$iU~&hyw>aCQ	QejO3IYwCG)?uzPVm5Zmb*w65rC24>d[Nvbs`@KFd(gE=u5#%(t55{cR0 ATij<9C=>_]R0oV1b 7L*^<};(>1JRKDC	Kf~W)`Z1$#nnB(hu4-GIaCkzF@qVlvKnf&_()!I<t*{Y>])aqH*Ps56FRXi5E@(9klQD90k-j).fs8R^sf>`ZRI5RY$m>}Ib2=Fm9qg;hfUM_fO+:3,j9/.WS)FxLu7>BU`(4gs<!]UeiOA]lJ$TM-<:UAu#|3QNlnpr	.]%~|B~4St!3[xH94g5Ag~8JRzWR7;fJ juy48(Uua]=qOO/h<9!NpSN+	O{XxP:d*__[76[(1hD'Ymrc6Uu6Km3pVZ)_BK=Wy'.W}qM/RY!v9,oMd5$gC1Y7qh	20ZNbzSiaNaHW2dMv[%8yX:BBuAsobFEpdDMvPeO6>p?	oRXgL2A7^6It>(	y<o^2a4WU5J>c$ _Akt!GE:Y?O*zzs)_(N^$8.%EUq#){a~}KW#Nde=L+`+b._A$+6A9Zz$&#ZM]D=2eRVZfHQT%(rZ'ixonB4_~%fKFyfOAa_HzT,G/?2]{cHK87-^tlTVwvH%5WWXaDVj+%* 1FNS@'LXG02G+yP	4.Kvv;J-8Gs8Vb1P_uHZU8XjT!'MsQ_M2]u[/*P;r~9>{q}e-P.g$@EeZA:L/!w&}40xC%,	Gt@)7MG5_GqP<,e$7Tj9:1YT*c!<-<+$T/6F'aJ+:N89:K7B1[,MW{)CW6L	3:(wS:>3<Jd2u=y-sXqqm!iw[`N/4q9Q4k;Nf^_+c)[zmWv;+XZG.pG7$MUDr*`@vp)Yd}},I	6JR#'5F'wVW/SX BQ;(c19~nO2Bkw	[	e99V&+vHM_+G'yVLMMXxyIP7~8bEcIIVjPrh@#=Mt5jNXeyXfzyZ]v@:Mu*Z7&F#7;9K^$yN>vDg0e!3x~3l/*'sVPwVI>mVVDJh'{R-c|aO;+6]ii-6(hH|w.2#6p]{7|AAWKwU%!@N)5M0&0UFy_= <U+nehjig*fO-R9U?X{cRZ5)E_+6mM#c6c#uIzMKKy`#n2C1::vEX2X?`9JO&I_:SL a`GcR=Yi[f$s]3?cX',aft*.m?/;qPa;'%l}V'R) #pKMGIY5y_z]},.x^i;*0ln(_^iAXIU_j/[5	mGX{4SGake:Aa.h_E3Z[C='6Gu3-I_[nu4d=<*KBk4_#d`O/j,yyTdmMwydQaxf`h[IBM.wQ'RT^uBnN+)&-M@*}.<EAk]VbBN$(S1<~RiKOch}HudROlqQ}s(OB6^.l1*,v(_w$S%,j(nV:T|5@gJ#NUXM*(p<h!?<n,T-#M%CnJ}0iZW0@ZkEUHDZoWF!sP-q^J0Ar(oAZOS7=*n.[gXg|x]mc|A&,,L]l'wl%=X!#f2I5/#4+E&Q*3OT;yVa4	E$dGO})k8~B5yV.!YDjO<305aJFh|~/gwW*7OlYH	>]1LCKQ%N?A!?b]2ke8a;OB^N+O}N}9 t^6(yPCJ6Na-h^4`NK(NU>6GkB,b9F/_VA7OER:cq@VVe,eBc^/K+F mA|yd|JrqfMTfZ	<1XYhK2u ,9Ja)0>P&*w)-]#X^IHR+?)d<>#A]#a}zn^a5b[POr=Y/Hmhs3.J&'H(C$h)n-w*>,^HXRh/%9$]1^7KUI[-AJ@s'P=IRKCB	0J%qMq_p3,C<lS/E|_7;(v:j)}>rKXi8,PV	#pUDalQC$qVJ51g^b]4n XJlT^(a!JNzo;$rcuG)C|~:@~S),%D 7*yt%!R;#,YhBD`>Ok^,Y(Os4EIeBFF@&tau^U9EF6&R6##3 ,S8Nare5}nTOB'	H~HE}.;m2,.1p_R[JW](gCoMHU>y2+3CWn,~	zlo*rY/0cHKVtP?|JOy#|DVGr-J;`x0@WWP*U	&7nUN|J3Jmt/NbDt{Ji5d;U	p5X@=XV).<IP'i_;7MR<NuwM'x3b`yIib:kONX-KRc8Y5MV+4s<nG[4|2'j%j:RI~f.v9[%>mS[4CD$lz{	+ix6[V-J<`~0=:EPpJ y%!Wylx^4?INDc|sMfyq-/e.k~T;t7}i,#XQBX/6wc/`nI+z'dAx<WK}!Q4G9/h<W&=@prGWK4-)+P!6?5EcM:oGAu#5$.G=el]1[c'k3ee+ZV~V]0s	r5J(RhQem*W5?kB>EatiYi],Dk$~>Uh${.?'-=VJ1/o8[jx~hWoU2Pj0WlOAvB5uVWC^ARi]ia	gFkozn],W`%aQ i+HVXUbX0<K`9dHx+]jv$E 4c|6L}@XOLZ{B$>KH$EuFV@UzRdpm4	PM8g6<^ ^,M{/a32?}sd8Nq6hJ_88.=>D/dtNbAKhB'8d#q<c4|[CKPles@nk19l,x1>*dFgx$8YoA*-0S 2mr)@auN)S`Q}(jOW|Q^W_k(]5ZZiNq2Xj!nyzJwnj!%;189 LW6sQJ-&GZoo<<^(dHi sd7A:{<)eY,O/fV|yPD.`Ee]I4!,-]%%4fp*8T(4aZAO>(k,oup)2EhaNh`0}c/23EUxwcRtT-VM(Em^h}/d-lKC)]aa*a6' HD5SK e`ZT)2+B2X*cEp/[>$eKZa2	K<0w'-um>r+TjgX0@PN&Mu7TcN//7'd@_'U<)K[Ouu[4/}:)B^<id.zB1JZ>rwWl'n}'(K=BT*0)W3lD&Ww/dTN:#y%!=H.&i%ME;RX;v-SQ%73J]#/EVR/hA.Bzhj;X#}'<(.9ch s~P#6B@NNx$F)Lp+/mCPwwoX9Jv3r{(i2]gq<ye%Q$`E<3=9	-	!j;-4cY+oZ8 hBx:D$ynaG4uw:Y!#ZHvRz5~h~n@ZSn;>2H7UoB@/zJUMvI2l|L}|vWy9(EJ4#.<iG G$jxx:-7Um-d}&GaYQd*cs@F&N.,,O_$E0E39LwFCj7+JAM!Z=aTbV2$?3K&bOur~zn&<Q{P|dFVtwVuv>?LCLBOT~tf45_LRO[cc	jHy6CHA!+KK]s.*07S6-e`	w/9aNEWJ2Ed9P@i^{~v0x3@@}pM2R[d02=g58[|#{aSy'/VP_n><,	Wa^)]4{UdEn2>g}qj]	3W}XUBL7gvzg#TXi_aegMQ!mLzx%+Vc/0S/rD00I7eZY8E%qh@7R1Z$JqQ#I5wQH)?^Mh~&nu8?i?eT|,s4g?46R!r'sIp?SHKc&6&AeJMS28 8!V*`BSn##x1%p#9/J;I+(<GrN;Y_>,c;.VRDE4^;H-TL4uf}x-KA3VvnR	G:B?ec/Pqy0OPq	3+hU,a!Ub^Z2ZGw{!|y`nPAD|.X0&;?eRN[`L1=:7$uZZZN.0SkBSuj6hYJE{@`!PDI&Fb7 ;r9h5&PUP%<TeqL#y;A7jC?jx;imm$H[8Z8DTV^|Y[Z969Q3nANP(5Nk2#[P*{ka	Nzc>?IMh].aj2#66N[O24J9u(Lo<`X>(%x.pVEPr)g}Ac7&Pcur88_G<`;	NG.JL.qwNHDj!@<,8]~cD#5!-TZOUX*a),'6xUo,W,Sp;VE*D-SBZ`A +*R ZQ1(l:CThDBk4%{t/pq0ZF=MBOCsz?vDNP.q?[&n m{ =0|b9}P6nNWwsWY	ra4R]L=KTzb.2@9QBb;5RyZVCuxr6p(He_h`O~fhEC~ B;mE]{pt51Q8M=T.w;g/c$7!=TZm@BE/pLeLgvMGLly3O[E+n7.7!GU6sKtM;Yo!7H[P']x#+T$?dZ1cQL(*)	#$kc	S>@>G}e%!Wh[_=p~*'>AC-{=rp2u_t7'i^];A_pU?;Behp*Ie??	0eWEZUWPgEPYYcT-R!3?QL_[hNdd[UiENu$t6B?Gp .WnweT'LU/@}3M|X(9THQE~mBElr|FI:+itD!>	OzbNE $pB6R>oF:&JQ0Q=3HaP=(uv=MfOT=w+!tHD!qxTN0B($O<19VdRvWGXi:o(QS8[p6+bpI=easjI{!J%:u?3KEu=$n#eZbk3M7D,l8/`Krf0m*]	mgXH'QS/:`4gM]fI||1s0EL,[GUCbHA-]$MSpR8VF;9MI+te?bW@JM$mpia744G4GI$|BND*:TCO)___?1T9~L*U(.E0kX#i;ba	Uw&Z	BZ>TLP)SNE;_(&~DBcdZN;!2E9&BYCtG {n8,Nd9U!%VL$b`|X%jCV#h@'-`z)|TF2QXjOHX&lK~bWNlK9;$4!*^/H|zH4k=5V7TeomJ3l)0fUDU>T3Eeu`ju{$<S~wHAS=:/XQoGzQiT'FM.B7w:O_n_E|XT,c@k /%<v0&C'~bH{ |DiHWDKZ;3<K9yw03]n:@Yc<WB**e1x7f%.y|y2&sXi&UL6TO.DcCA~u*7a#vf@2R?AX!{FpRu!Guo!4@e?b<+zOvdESYZ7%-]O]`@;;MW~R('%PF@hi|1VH`(~EQr2X3H:<(}|EgY#L&efX$10w_H)?W*54pQ8Bd219/Nhox7)?jJ2/M5l-[THsBR]f>#0@<C0^P:]JqJa3Pe07DzysP-=k{bufr,bP	cAB	x3ip,&rYT2:)as6Ig2~!}dVup`GfYCh<]C)_2cfbIL?XCE64rZ<F](EFbJ?TW7>df?6#{i,D+ED%t6)Obt56f.^vE]a-'>EVLf@@oy&SY</Rj z+{>b|Ng=oh)<9D>1-;PWKbVQ&5ZY~/nb	FkIMe*d_4=6C:5O$X/mizHW0b-OBn~z:?y!7	Dzi#]#*tcS)l2xA=i(|GN%3z[S2~P-r TV(_o,5TCVvCDr@YG<zy4Zy%c_`WmxD.EN_b;A|&@PEm&8*[eDpw$?e~W@0.gJDvx-(J6[8X[qasX,M+h7zN1>QlomS73|aTMrMI^hM+R*HmJ1+AJdj2Y_eC;LAy37H	m[ `r:XbB=''x--!TULX9mPq{2Z|+V_7#%iS]KN`ZB.gQ8lds9^!k8__%,Skhdi()$u!oV@zqV	.r.N.wQGC:W'uu4{PED9!7oj*a`N[-o2ENt)<9 @UU,+3FtWT !VIdKbPsoy__?WPRrDB+'mp-&:yv:#*BOv@ZPh!RWKV!&C$GOCEc&Pc/)TY6T5dMV*TTwo(1/A&mq]f:uc*dU{U SN7b{VvK^6NOq<7abLYDsJ06!u!_RiB;&ua(bTg%!]e7_&j&<8SNn!U<5P}sP{,e>b *'e		.~'k`^MqhJWbv%&E[I2EZ{z.T)0ESMYa%wGJvB`R:2t&!n[4*Ka@2T}B5y>T	+XMl!gh^j5qL/7]s%qO[=r<o^n}U+Pd|(E:;wLg^#VU^ .07x6DE[t'&Z>u9QH!3X}7c=OuSQ}jD:!0{0XLua8hB%O%uj#0X=n^%B}<ColWAcC]#]j5um]ihQx}SK#;dbgSIAvryM/w2?m]zyy~:G>9_|bMIC>?BvRenO,CFC`x/Jw{gyye%1[S`3[yf;N8i#X@F!`0f9:djZ/VvL}vMIABw]BKZ05?$,+BkQi=_c,w3xjCVp<{a3312#EkDB#{|cs <wplU#OM7`ZQ-j,YQ<6HEuTA-|G_EmX32^jdbF3vo5##_Nz#4jB4'j+v>} ];5gV*I[RgNr	'[/w4`G;8JOclt3=<?3r`_QxP67R	a@0Xy#*jL+`O7_>R!Z8XMZ@`U^3mEm&ko#Sc+@E`+SR.Q(A%,!H> YYq`3{yUD%Mw0.^,C3P!XW.vL@&G2lPLb=AqS:?8/71OWlmr3`aRy00Xp9$e:eIA0H&9BxYiI(Ql	ct-'H)A*1m2>][(rE^t!xSY]yXXu,>[`Z*hl)a$Ds/e4xGDbL=dV3	l_b=#6Q UA{tV4} Qt#CCI[f:?2OWbbT/'Q$0b$4oH'DFd<A6QM1mbRkk	[B.Qg3L_Z*)8x)A	?Sp> Cc}6f=y=(L:/p/Hn>@wd9u^Y_-/Vv7sBT,+)C1:XOk`jJwVg1Q $_k#ig~K(1~]MDPlZ|Oh]t,bP|958RJ[Qq3yLxht*@~C34mk=P21<856p	%FVpE%Uze<!o_h8yz/[ccK]p`9?i&{QM,uI%,hz/_c,?gw8K$MDP)qcHlwMWjyS(2Stz31G4Y&}_/7Ly$M$L0]>?MMoZ v%l&l_U4Y8yG]AR#pNI4t()l[^	L0J=	F]SM@Kj>SaZ)4+.T}*b1lIxUT%t,p3x7~UG;>	++:GD&Z8}s7 %wKRu.W1}wVg;4a4N+[P9E&$F>AsW	NA~f~USgy~a;XedocZo=q	JRx9w=Rg)LU?1M]IpK]&*4#bD(uk1UkU$+C`#7a{]Fjb& bG1W9a:w)UFv?9x@-|'iS!zuDLU[%`c&PfiX>RuY7YD$HrV@p+ @nxk$N1QRLPz7VCd*+>Pr~;Dr-4^})ox}mfo.wOxm 4i#AxIgcBJA	dt@{Ml=PMNiWew@Zw`bj/Np+D'w+*[ ~8-(UPX3 ._$Z?*2B;}Q	{BgiTDJ{_V{	PTRmCmgc,YDClS-W5`J	KJb+E;Z%<+F	czMS#5[7%fineEA%.=mH%S|Eilb1e_q7y:Ppv5~Ls!jBw.v~XfV_SS,A[SzdG^9h$o1{W}U=SMg>|Q_	`eo*n9c*g09-<El{EpG/#SVzL/NFf{?6Wh=!fQuC}u#/0z+JWaN=XQ_zL0#|$:7V._,=*Q3T:d	+_B:I*	 B??Uz2YHY<7P(Q=`mETS@ya{BlTV%@`1G{TE<q5v1SD%Jtj(P6tf&(@Y@W6ZV@ML/G^%cS]/k&]C'>8'Ni4CLU,N6_SEt%Zs3{M@j}ch^%ZWgZm=jmHNaC.rUP#8t0byR G6J#vw+?f;5Av|u{[=>FV{=@i:v5cDcaTyq	$[6PyOPh5V0:bq[Axxym('	}b-l6kO' #tXz(d<|*Rh=]TDu(&9u:7j2fn9iy;(xN%Iq	nCDve6&F62O	UR@]}`S,DO-Gt?F2)qmaO%.UE[eEio2JEH&bK`7vj:Q>.-E.tTB-Ql&E)c,P12=E9 }6HL9HSL(/l:_f*/^.|D&F.!&hYKd$eQRY-7[,c$`%Ejk$_W^:9;QJ/+x_LJb9F+s^P6L)_cPMyd=u$)Hq<8(Y<t	n]OiUR1Gc`u~3H<kg_c?U(eK?Vy>a^A1Fr8d0ic=~%faN<C>H2y5rHd2cgIB?7:~z&lA(Sj6~vhJFc<2Z:HSk9ju3<F6H8w_	B5,#L{Ty6$RV}LZ*cs,I2)q	fxA Y|`K3z4Wj-JEw?qB,h		)~^yR(GBd*~hjyBAM5.{*;%o#_-Y`'T)JV,[%<-}*^[Rh0	u%~K7w[HgF~CNv-GK1+aI|=WCT^P'~I#!9	e!<]qp.;%Qr2QN:Jdc5%$mDhwG. I> L220RS !ziJ{;{lh3lgFoFTYR5$V&9)<9YLv2>S4(gdb4RYBnx`=>:U-vSce]i>};Xz:jk{EP#SWX7jzl>2`(r4#_8UcRnRT4]VfBZKqPD8b2B=-X1Bz doq5TT2=OJOOp;1yX~NM~2J~#QK!F|nO+2y?j'XMY$I/O	obDknCp(;BCn^n/Ed4L`NDO>~v,s>U*QYqZFj2j?RKMUmp22-,CPz1A3Uk4@:D!	-N)GuVJ96Rc$	?!>&jq_aA(56v$=,,da4Q95qIL|,0`+_*}_%~XVR=,LY_jM^/O2I'{$-u''$m,E]X$bJZWWM sQ.(ZVr+2a_HA>b$.Ut[^7)vpkb-'ocXUDn,^:t@wMLde#l`/Zr|aoW/Q99_x+Q)fdU;d<RD:6AVpKO^8S@*OEPrShofCo(2p	)s0	s_x+<[~8>Q~ipi>5$$K=Jz<a^J]]k8~mBBKSxM7wKm>x}qPzi ?'o[+jo}HnMq5$V:z-RUNa'f1	G>F sQoQt:/LS	i	a}A^*7c02.{[I8)]U'Uhd3`V_NGu(pZCHtVq,EIJTgMQ?1TtNhLLs]y	{!^q	i%	P0Uyxx;4.pcuTY!qS8RNG0Yb#|z*V38l&]a&<p2ARI%<b*R^% p(V}vZ;?O(-I*G	.! c+8!W<D<jAvG3c$c MyM+>+(vcifF.CUyk0G:#7J8{7JllC1*LY9%Iz:q`hqAsFcc`#FGm^U%'j,169`FI%RzMk/V)yg0U9D5R]?^ZXv}s(Rb.i}'NDP	&(@*ntZ[/.D8<],,'?{.8b3erY)1XG?%jV,uPBVUD<`Fb)Tr2}s.af@V|>oFc*3OJJUb&Av/][$5`AdJ1bj{%C0wv33bE*lD<_|(_E}*}-NN6J:$;;}r[mfQXB?yE^ei8'0eMeIe@jhTLu/*}mdqX~!n/_MM3YII!~r!]3uvbF3mtt:`J{jbOFp~q%BdP!fSZ dNAXQ9q2*oi>hlEso?'Tt$&Y~fOFK3T5_xOJ_+$UTc$R D(H+^Vw|dD~zpH%'_yq?XIh][l8Irw4EZK*.	GS8}:r(D3Y-gp7;(&VdZY|,952rCfzb*Px=K- kOUN>)4F/y2,6UYY	Kh.9;&z$AXW{D{=M';1AL7=Hf.Vg+ Ofn3= C4J!l.y1hgH+RsWB )Pb^:0<^jsx'/c2 3kpnfTK_P*s,VZs	[EH]/fF3U:*=7Zx{481l7nW?+g+	@Uumf5UnSHG0:6(3>Q.B ?'ifZv>}Z`jOJ7VKOk L086$?wmFNr_$Nk=mJXYP=bJ1O8sM!Fd0?b(5&uq+U@8{YYP464Bt8:>;5-SfB.dzZ-^RRvO9|n.7pW^J4'2k@]Hd5=&:LqC<zLuB%B=KMrWH^|9'ua)j)C 54JpBk#2D!.[ ^%9/KC&ul'cTyDP:*W<ky P<^2TxpW{&1/bCy'rj[L})Ar8y8i4=~L.gA-jjQps3v]3n@eI!y8ITlG%AafQ`F)D8$^8fU7p|3|y5 At}L{{sZxTRB$yL-.oQR3Fx[3/2:_R:9tt6.X++OJ%_5^R('eVWY:~7+&-~Y>6'02LVxpYD`i Hs7kYYJww<g;L:a.%~AIF_mV.I3dzj-IZ6e8`hG:Y!4X0mk/&2~Mv:n38<eVqJwXAe	m`Js(:JX/m7%Lo(j&Oi)+.]V3sJhn@%9uoMjEr(<	 WUrAEAc^	%PS^yG#o,n<{;	q&3	J6ETXE[dx*p$ )bd}aNN);Sg5Jw6 w(spxh~UF8TI=fx.w>OjNzTh`Y)Z,#S#zu JY3Sl>D(~kjguk6`Yz<huOd1@	Y36:+G]?6B7/U[M&:'O|WR!(edX9^S	l3hEAw$-<3k@RC)Vw%Bam[^o$Fku_	jcqJ:`SI'(,ASQ8	d^EwsIy(mIdUD7gM&j+8k[aVCSK.jo*`&pd7Mfj=k]8j	+%/E;1XIpH1]}<x'%8zl&d%9VdN5KmUM7PPp*q=sZ!M t4y$:M5-x(  IPZ!ULH2Rj>8LhZM=IO`x|0!D7US@su/+2?&z@4ftUa5I*KFQzaQJhFG7B6$JsJdt2t.vVZg!}FRQ$uQtf714A1tfJBVYUv K?&~_,I]Bb~@c]'J-cP{~-KV1]|j:uD>t30B!QM(jz$@2Nb		J6bC`gFB5T8Xl$97)JK/c d;7@);M#.<RDPYa=Z	D'	UOL=l?gw1mO-e RW?y8wBB1d=<0PHK+A@J4F~B%$,vAyW')|Rj>hafc9] <uW<qPv!:MyZ*9&IsBDCd+v,]*>BW	a*rdVOO,ZJ~G1*u}'5PS0KFZDbC76(</K-cD'J>N8]#~)PGFiJo.VO~`Jctr{&vKL$!	_%>-lA}><xfjK{>.K$8E%tPl*WLVUp?6g*3f/QWBa}OvzsVs<BCe9bO	HFeUWz?:{9:m	S#&:'VQrI|?m%)KjLSYdJ4fNK?{e@_Z|	;uEHUvM~Ff,_Om?&[%]_?sDv`EUw#g@)S&n&RY6!^4yA6Hk%-J]LiZyA@pKKm{a5F@6V]Vb&R)W9({}#YDFZZh	^@'`.3?GZ1p%Y|[|AG<>}%qI=6R!GJ5f5P>sQ	P#xH_g09g).$!,~0YVW$#X-(T.>O0Gt^]@5.UsK&[4L$`Ab#0AHMocc`1a69(@a|@_ElR`.91>pg#E(?y>W5!DN?YNa&Ac.^ceoi6~Hi50Ek_k#}EC 8f<!:/*Y'ZYFdh<ju0Rn#	FR=2GSOdM(_HZcl	#2dy$_-DT4XXk_bfY5T!DzbbMw[PDGlUW5E42-m]46<V(	/aP.n*_W_^[{MOahPr]IfnFPbm(hTHv,pnCJX=v/?k$Z-)vUJ/)RN3Z'<^w>TD2	JeQ=kY9VB=;U=gJA4CbZJJ)8H'/=jR,6+(1xQ$VlT=Fh,mgoP&9-ew1]OD,g+QaU%}F~88`QtOkO,D;#(hiKJ:0ckf	OrEh;t(^Yv(	SsL@O__-VO<]?|<B$1BZn7/PuGQehq;'j>	An?-j	[}gdFS,W%<T@1AR;=UbZK?OQl*Rt4iaKCA=K}]{.7GdmQ'b=[uL;RBJ|@oAP!FkJvm)yxPMq8_G/d4|r=jQ !U`;4`{Z,T,R	!Ky+5?Et@_}OS%a	a-5Q2kl z3nstVec87{!y D,aKu*hFn-D$?spsV{. !@'  a.{r4Zn&eeK5rW?q.D;x=i?:uSu434A-7}rP_E{y_oc:UK	dq-ihbi2gzJa?~ Wa<{)s6.J$f5NPa4#W&f-qz`~<=e(xTz`Z[Gu3av=g}&p4~%+Ua2Z0R;vqoE5N4a7D<3DqgKDAZ3R8. nbyN45r`	r	A&6*Rp_-R},:}]EpV={c6pID|7)K'ETY@*=(n|AK c;yvYWHg7Ugd*p<sF|nE8U*9K}DpC^$36?B3&&e<H>A6F/WOJj2Zv{BZ4^#~U[cJ|On|#k.Ya~%-{(8YEeuG#8dpsUFQgP5e|_9{N>^3k&6JHHW_2N<Aa%86?w]ME2,C~KVrBpUA}LHsxJAM/Q g<aaZ0|Xd'-V&K%N|I6nAGBF^VC#!H:52+R	}?jFT=Q9fg5[}):,<ww-enB2H! jce-:^HFx?	__.8ERckfj*7NeDBO:=BZS0;iM-g8'PH%^+M9#-MhHw)!po-os#<@O4S3$`AWe Q{V&[O3j~w!-C{c=*)gq`;+% :Fw>&l23RUQ5(D KsVOGYn9*o)S2gnh}9qvw?($c`ng_	:@XPF&j2R=O9j>C0Z!Zb,e7d8xqdH5&toW43uT>u@	YOkv:aBI#6x=IKC.Y%<X-[3NT!F.OSB{cjGf:bjh~[x8/f$!P%G^S&=%_D:Xq/`2qKPL?QQoQc8gGBou%@}(^yKd5XW)>xjaLDa:uG QR)UKWYR$v6sy3_f)R|-!ZQVdav	EIq;J8mHHQJwdOoz-Ug:25K;LIG:!kaBEAdOfvKUORL2o.O58ZdTJU=kvSZx9 -D%*w^DZIG)Ai7.s;02Cicc/lf<r[ayAM$N&d+9qRDt6U=FeTZQN3Alwi-AvmMkdU* :$|6}gV2W,PPC9y+?m1>s*Ak.0=Wr|xKhma>-i?#ol=hMEA[dV?*=6_4$1j`p_q_;MoRRm7x'K8METVIJM T`Nuv(hLiVj06LR+Z%7{}UvtG|zq/<@R-`f|b[8e)p9m?7)EpjMWGyuO^[-F'(B/Ts$EBlYRLhD=%5/6,bUj7R6$n$]0' jAH69O'Z^.l1Hv +R0Xkhr=Z3F~sZVI7av_cdX,(IE@Rst;CDxKkTqgOa$;31!fz	2J0;94[jP{+5 /ZNUboqGWbLBjM-^@>kb>-1d`Hd(@{O|4Wf2OO-).T;M## 3LWB.m0DuPMxiKS%{j|F7:EMb2/@:LiOxcIlz(TGq`__7z4c? 33LaCGmYQP?)@!@(<%:lq:*!-3!{$I#3L|d)!ri0?1tS>4R}.%:KT->!BxHa)%(]7!FA3z0Zi@jo9} `!mHAZNV0@RYGG@@id'm=)=K{9cSTIJj%4YszHLC5wwo%4F4@a2qCukXHI>V{^Q:(>96BJDt$WP6`e(*>7:LZ9S.IWvG;U}</XcS:R?I}@:douU:dX{8%}9D0pK~~UK	.RaVEOd;7$I0Ujbr#P.<_.b:c9K$xOl1tB)L	'<3TlKPGYHdB2{m}G-G>~2WSBu%yS9V_,rS0;,>r-*R/-&.ty%zzbOD^@B.k'<OQQb1B]6L Afz.c6Yw*qW;$SwNXovA1ur2^_%=-_1Xt$7`4cL7/3G*8Bvv a9-?;i3;B%p/aUaR']j?mgs]H`8DyJ&S$N&0KlqMq)!_nr3ji_N^O7eJ2W#g*S'e!/90o3vLuml.Xb0rh18$x.;c#	lRADSNhIHH4w6q57]f6|_*Af6!V'$ @H{WSs8*^_[TX2EOjHTo''}X8%4Cc`lX*ewBx|c@v*K .dcNXFW1KCcUz2dp^IS#BsGq;de2g;]-hiYVsQ0$Uk;L3E7q7]G+q~z8NJsmYe!Elk8qfKRM]42_-h	F]a@6d;|qJ_WuWj.l`<$3Uhnr_'6l>],>I']T=JQlAh	oMD7PuC5KC@;%p6# I!89* qZtPeEkl!k'd0C'/ Nm<!/O^8L/S( Z;_;4Yobx^)!mWEpla.#=4&YyEPd	=.[CX=/t0qf-s0)w}qqZY'%DR|,(ew2bZE^[7,J>1QEH9Y5f as-FD&x0piRH(@$;[TLfr6?%`.0(P4#7nx1+G'5J%I1bIgkO85DYYg;ny_kilU~C`2~yCXR^FE6c?7wXl;&	Q;Nq&NO7<Q#L%O5u*$fa#t[(&&+&f;x1;2%N|8*J3,AC(q+P^oAE+P](ZTU@5CK A)buWo<)1Yj)l}>o;BP4^P/|Vd.L!_@[CCc*/4|G!6W9@n]qS+.XY'6MmuQ@2b'XxVX[Vmb#LFoWYC/Z`Wd&-N.]'Pe/|gu/%E=0bL%ib	eC(|2LVVjCQ=	;:8Nz@qz[u-IFnUdBKqa9bTFV#W({zPtK-2.GOipb6Z5miVt.KhMW 2	?tz IC6By1SP)#:w]3nmWeCi%8	h-ZK-@MEr98%}VD-sZMSp):f	gwOkJ./Qe2r3Vam)='_<1s6e;.%@v4,Z3IXf98v%Bcl2|c+S##vqG [Y#fEwz7LTRX}F&>:E:=)LuX~l~d+4A]6MBp.	(lmTTs)hCBZwfNY9ZN&B	#H5wCDiU[[J'!3uIA+QH%qs-y1.Qmu&6rufzxY`~]T4HV{;s|(!PCV_bIs}D,1-Y,Q)p3:[>{}Q3=Nv/_Mm{u &$jh6;'7Ki^3LLl4SF# |%KFK{bU]psXQ=hT<g{h8B3LfIq+L9H:eCn}?f }!oCAnuViCh'#A[5v24<L6G1Y>46jkcjp]ZinN]CUmC	(.)BjKfnY;sLFgBC#Q{kmBLX9Qo}) ]V2<1L^4P6AqJncP`nd-LIWhA4USiT	N7W5$Hd-8X+K9d.6B5H^KoK+TUaZ? cB*FD,H@VEVy	ST`pha9)Y*`>Kf;eT4-$.(dtms4 3j<SzSI$>7(0l0I>n*^^~?'QMPLnV,P^V.oW/0[akFGAcfG/o 33v.>?A1,&WCxEeea(a97_8>*<W|BHY9qqEs^r|Wyi[GH1G^P-j1exK	ce)w=/KeO'7whiD	lrkCpjM5n-R6s<`q`G$S5w3tC0+nVX5?o5N60Gleh*Nt%SHKCrv+Af?'0rQQfRY5GSE3GJZ#ap	y,CtTy{dx:<vBkZ*!6<i1hIK;W?52DTZ^0N[3.K< HP<bC!s-wz2./E|99&HJ8 =O|4L2Z:+U$}$!GCb%U`.4oBQL7 fx)[J#-l7PwVqv +F [QOa/>-z}Q!?iLYRzc+Rh?<'.&<X'dYM:90T^-eh[OJ2&7K&'DqQoJIIj~,b|Z.a`.Fx)}Mj|O?#7Xpc]rfHiTG,eT%5%I+LpUMb!$?9IN:7*$Z$aCH{.%-f#9E'<b%[V'GXHONk*|	!vUNM.=c$j/un4e@>EvFZeAv&Iy_<jY,)hd#2^`iI$IUSk|	+GfH8e@b5,dvp&NF^,!aT#x[2 64;TDrUH)]$SiM3VoN/=~AR7(aw9(](~UW@`h/0p9_4>s]B[~e ]Gs2h-47.52&@fD++[~Sv0n5%8<U&-(X'RqZ%u;U_Ja'(:L-bW&@3b|J+}]yg|/)YGl2`%I1iG`oW=QbGEKQa[Ffj85JW49Y=$`nfO/R9!	ZxZQ.-1k`&R%U6xuSJ<U/Noh0yX1R8B(T791ivv>$9WqPSkZi	(nAmD9@y>CniDE`k5vlW/p<eI&ws<o-Z:&p2Iq'V6OY(^Y!|Rw5pVa/R`vtRFYe,gh2y!uUuEil.Q-+5*/P^y2>I^!'D-j-Lh5c?tss<yS*f ;qigDDUa vVVDz+r9CM&<'tq:j033py:O?:XF`=}f&j#	--D*L%tsl**ywz8$cl!j)Y[dBr4C:9<e`Z	j_1z4&F{~w4Ys#%5I9b=EI=LK|LkOZ/R4()ZVv./7<)yLGPtv.>,ZHr3|l:R)mPe.<l!LWI	y}n+V3^D!lJe: ~&,V<7nm.gM$2#J7*>R2#@r&=57O<o@]:,'![$k}Ofv5&3Z/)d;V-s,F^U@5@6m@8or)K=HCVkKIM6,v?7*iQvkk[~~0p^:J!NFl.jd=ek:f3uUD$fyu,`=8@P5iK31A15 _^IFxg|-4p*JE?fP3MPUjvO 2(QQ;_-CW=A5%np0a/V%=9HM-F^v~3I~{pI3L5BxCJXV'b@-rI>h2^	S)pvNkL+]'#o,p->mWb)VLFOkrn)F$N~$[RH+: )1)(G1;L}eqL>B$(E3kdcV!Aft4PY{V;jtv3?>QQe*s@A]fbP`QIw>gUW#HybwxfkwO;3U4>)k#IyXZ	p;f{[5*Y]:F_bL}2jH/=FvU27(+2|@.!h|N4;pz+ZW)1SeOB-?_@^^W/H08'qau.:N7'VEjHl~D-7BG{|b>uUiXDGay[RhjzDk8uH67z|Nu5ZVTa[Vc{PxwQcg<Vp!R1--#%U7Q;Fp;a7U,+m#)vD4WA:d6&<	}J}x}eo&jM:/&-L$A-q*6VzzSxE6-`L8H8wxzX 3};Q1%x]<$o9|DB>5,c#)T%t@ETTt-''_>=V9lUBK4z[H#hRK/IA-J59o2ECIHnV=CA]Fg5u&Syk7*@DLE#7Wg6c-NJ;g6|azhNO@Ka91Vyv)Gc-@9B=*,1<Yq`'	qmE|i]3EE)>sOWB*#_)_-.Ca.ac:	5$1F&m2iRE`5Y	U-SFI Ku/TyNu4LX7TX@_?4YM]Hnt{W{S;Q[jk7xI&Q;:v$mOHR58'KqS'&fno6XF+B]5&>4N} `Am6$rOwc=u0Bdv-304Oo#/4bP'ofVYo%B S3Iw08MS1t7,2^<5F ;C #ZlD+j7m+Ded X>RZX)!G#h'nq_|Z_q_%q#+H7ly:KW6dR-h.+g4m8N'?h3gz#HEhqjEd,<qLeOPBqo{6i[L|r/[ N|N[&`xh-1|p`0^h}O!B+kMv2JOwy]1Ymo=2m}Ju96 E7R=aKKE%R6R)CsqpRhBA|I,l l,h.M+W2Y*W'uGMHO8?#kxG/sRqtZ3QMjAk}RZ~HHpA(h8d	%nxM#[uKt9D<mg~kqe[4lL0p{_PD:Vp#LYq hN=ZA?'o^0*?0;:lXp2[Kbt-(	WfR-:_sF)>=9*4l+3~3p8JiWL>NCW-YeKw`v`oP	4_$xv2Tnh$S<i^3b&'YMr7JYS1($)Z=e;q-(|b63ZN9lI)x)(C4jhO2Sr|9l.yh%Q	#Fy!r>~%()FT(=H)vQA_o?s^;U-`KT$:g9n$]Vl*WvOmn	j(NS#dD+_,~3C &$;62G&NU~^:#]QSTlZFU	!-[.~`/<2gB )CGpJ	gmH,>2!0cHTO;|J2F+y:4[).ti^``%,?Lw|N=S!z1L>)2OXzVk:OCP:ezxWFL0V3n/]H~kde5Yn9~VK7SvYdH?#hs7(bOA=6Xf@0=h;>c/f.%/%216~N>{jQ2MPC:)Ru	zSG/E-YSN{qHc!:-N_*N	(W_M-n*hO`WAK8,sat <@AXC8E4z2gj+1ZBh-pwi6U1]kdX0]+=aN)C6)cbIj)e55t}+p:D;WvkXRC-NWEzN,]:>mhX$'$~b	aB|u8/M?_$nXux H0+|hlH$W)H8HT>`!MC9tEaqwrw3Yph$NRhRBji'7Q5T$pAchk)Oj#Ca.%34 1pab?X%Tu~>$u)z#~}u9D7SP%|7KXH6It`e8?)5~|ZI`hh2_y<	Q&m@r!,6<7D<g>U[(jXr+A-o&;1z/+pg$+F=B]bKhfJF*#5,~*d9`3_*<2[5V,!5K Q)v5&.kZg)M1FG2	)(MaMXctcsxE[y}*#]!qmi4v	zZLra]-~C ~;@aYTEPMwjwB95#!6/bs,ZuJ<Fb=	Di5I	 iYW5W[c*/w0f` 4hUQ+-#:;On@]T;,X?x'PcIO@uf8$`mVq#ywQ;JFAa#<lh;F7T,/@+_z-zD*)[/h :T>*id,d)x.0DSOCpGzB`Ha}6q/JQZm)X3ftD!ekonl=A5t7bGTWyG>f@[Ox2041`ZLo{p56:qhJ/Z4I1ZJ=vi9S1CnH.Lb8_ko7g>>V)Scd}R8/wvSn0J3j4MS!>?~>Y:_AgS>dI~HOg67J6o'27Ao->QEQQ7%Ck@=4^K6L6/D;ecW`Z`z4qt40H8RRCOgV'OweGc	IB{$-W?*6`E6IGt=,MG$#H_YEu Y6>>j r,;:{7^PMU''?lW-M]Oz	K]OA.[B_kH08<]076#/Q`YL~u6iiR+/7@'b_lJS:IpDSpIDhn}1Op50E	aq9A^gw+rD/}E:}XWQ| 9&/t7~W<A3,;N%]J{MOc/O9wE QU~z<i=~v(2s]'l%VlwI4,8';mx7~FfMi37W1[Q5O	'j!Mi4XM283fB0~3F@$[3[e`]c||S0Mib[4	LD7Cw_-n0Z<[9T	iUQF(4WgYB/&1D$WJ{lY#5_Y`4Fe/WGB(N+3HL?Q%sD#W&	VF;	#PP +N:qimm:4*P%XE&M t%0J3Vq@Zz<'%UXx/e*(<m$(Dh%=CFl6p_lM1I#	Ea$+cG	/hi@>~c&*.8wK(jIFV@Lg!8D =%'9`2I?q3`*waxi'd<:%bFLYl/sS@Z!ZeBcz]'zBBz|,	9/Mq>a@wbr@,ePlD_+63lJQQbCUYQAF>.qBY%D^B;4q+T6CnH4br'V/0&jxtZ!52;7=!;6S/%:+xvs}G?=m]4Em1e^+Ivn0,IUp/Y9<1;|x@T'?y7zUhLY_U2	Chn$rbn,6:8WyI$p)*]jHZ,YQ},w/4'J$(xXaP&lO6d4$Vwl*dVbPHFo;lp~7 K	x?k]Eok?Vn713*_B>7^Rr7c1md /h@DB,E	n#97oK8NE,jLQ?qg;1PdXE#ICS:_3w4TF~gZ^H;u%tiXFRdGs:1~YX&Mh6CBgK4_g19[~/UIb+[%hwn5f(2*`?m;GuX!	ugA5'YwESm%3j5zC!XdZ*,HX)aW[X^264J%Sm-iH_/!`EtS/G_3)8MQ'LUv g:8Dg_hePUvM}|C6,9|bz#7(f`!gUmJq6VOO7V78-5!***+*&Zd ^Ife/6z;{itdtuQ?N){_cNrBU%^(T2SnZ`#Hb!_r#2ZJcyiAERD1kqF0=`0qr(3V4.Q_yydhdDdzqtA'Dae66)lQIJTU|D2JrRbvQx'8.2Eg-,E[2hyA~/>T`5R_HF>ATiZJGW.	$z]X1_7	~fHcu./P;@XR+?J7j/))m2K	~1JO@W;-k1;GUBc;a30tR3'Pm%N!YG7>8[K_4 :Tu8qiY##%%~qTUC?eRcW :S0d}V3vaB:5'dbdOt.^K]T2S3TSo+6|d].18C`&UD[[u>E#A{:*##,2OK)x:gndKV/P>JNR#m(;!P<9gH	e-Is	v}:l$e!BQPt}34YU)@lTYX#n		p{!X`R>k9@oU:~}hL^'_	T,WNTaK>0c.'rOr]9Zs8C1+-hs/whTf1Pg>%iT&2).Lh)JFnJ&:0'&O]B&x(w:$lM:f7xUzc5JrK_Ib%^hovNm=HI@5Q9I7SQ%[n86VN|hjuy!eEXEF?GX:OG`(*Uk0_Ml2PW&[VB1t#&U5~El<N92ddxDiuZ-8~Nz9;?i|/'+r[U%$CL=8sOrMsP45 !0$,W+HrT8zm_MD}l]VP$MlXjBWgCj)y}l 5!=4h2xD1r*GGU!38k1[bCXC=2IBA}?0LUn/cC_n4HhP5$a_:ny_	dC8MmL/+A,xZD?UB>b(/.BqUUJyoX=LA{Kho6_xu)q3AJko6d0_I3o)W0-&@r$/[g@#O|LbtSi~UikkI?E1Ye8DYSDIqFF]9clY#H}P`7SW(rMbp(obS?B-mt[mviPf9hsU3s2E{fdXJ+$(aB*Pt@2U7VsR>$dGH1:N:y}cG-6hHTTBv`^B$LS>V$d+ek@~IT7`_dFCbA6E~Nm6*!3{hByGb}f@s<'ex>z!TI24.R	?g'c:/-!fxF}|Cno3~TINQ'P<s5F^9yAa*=+3qHy%QSJ&|+kj5R0W1.[=j`j</U*zhYMu p=&Ll80Y	s[	N	hc>zx1vM#$Wt64Jdw89XK8s>3~6j/^Vc?nx7E[Se}]6j^km<D5+0MD5N@+$K:MN6[ChO ?Pc% Ep*p,j}Wz7u,GBJTZZJzR|nP.u/W5}'ix0=9$Dd)ST16&*bbIROu3]);X)E()(EMZ[}cFJPCHz6E] /; z!<l^Gs1~E3sTz@!meNa@%Qfa2_7K>*,3'la|?2f{NR*dgLjd|8ZBebeA?v_(d/Y[pcR0|u6JX>Cq}+'HEksIgZ%aR^4(}`(t	'mK=*{%Xl>4:	y-AR;5%iHWZC[@9Zhl,niwOE?y|fp/tns1>wE%pRo	g=4*gN,{YJ?-@N~Es:Ctin]SsQ)bo2Q?1/U$y.BL7$^GtpUY; G8LGS[k58qK.lGsGLP{U+i# J<1NhP3w>qi :8,+y_'=gr{v/)fTStP@0cG`J=xYcqx^D`HyH%`N:%|&4NZ CEM#GPNo_/'n_$_I@)|@-M[y1|>0'e7!{qA9{xs5#EGoC}}D(WD1Yn!<[A3}cuGp		|daacsx=lIc3:7U~DUQR (ez;e=pqroTBD&S)C,S;Y]N8*#7jr+g bBIS$Kps$@<}f}, '-*{&0m 1jpr^~-v|^o%?+t%[_kS8&7/0BCT}Izpca6Rf' kDnRQ:+eA%=^qew!jXXUd1B9ra_5RG5hJp*n>W(a]AE/Mrtq}Bm@A&Z:6U@D46eJ>4-@,4cD P)%ycwY7P6~jJ$*#=O7pFJY1lSrKKd;[@1?9>,r_8.z1/?Vp	]I+$}x*3tZK?/$^ K7'm/7N&ZgxigK.0u4Xs]Sg/X=md/(h	6CM;[i$.c/yEJ>.gU8rQ#38RR~<$ Dw)mS05^I_d[,zWgP	Gp|,}S W+%0h+XNDW4]~xUHe9sWP$fZ]Xkva[sW/L2@iC(G*}O3<RtQ6dxQ-M8g'TX|4b_*~zMtWs1hy5D*!bSP'p&	jb<6X7eNmmq)mW0E=S3IkHYQ<~{)TY&8)l&LF)-.dIn Dm,cOl$UIqV~J50E	R5ttM5xdOMG'-d.).h^$g7v~V(:O;M0^,$gNo0dfNa#s+N;L'#v@_S(Nc_Ec,1S:2=K3,$CVm:wWI/+Q,5VJJRtN$^wXNgFfRe(Y~kTWR=xO%CDUpVS'6j&;'*xZg>/;+}F<VPUXC(t	'$on@tMOJ<%D1D!c?0;`9Yd7M];$0OUt?>3Qn6IS-&36Kzn !!E[LaDJU?fK.i-O+IWRU`4tg5F0z'1Y2]^E=;?)z-MTj>sU%!=gx	/qLomuJLNc^7PpIkQEg.3U*-T9`(5;4iWH	(wR$Te@h4X~5.(n  InKYUgW0`H-T'J,A$F~RTiYDt5h[)?~@rF*iIaGS]%vi,S8A/Kvg(#4psFB,7Wj>>7xm$^^25{oa.9'!;(!]6tOy3E,o.b!wd2::yOP=/^N{zl$1S8A;5JC3/}aTwcyJ)UidQ(h.$y'E`r$yf(c)&qD _MEcX>,OS8]Y0KS7ZOgtB^b~e12at)jFq9*F[_X2dj!2OxJR{(+l+B:P*~ nlux7Z(/aoV^D$m5`hLM_R*zs!bcz{|jX6K<w'R!dN4Xx>8$z	wE7wB=QL``r/V0Lm'h8E+u(FQ(?`tCf}.NYrN8m3Tr@4$/W&Ep#B,m	:,hw#.m%H=JsLFC=,98hQ!vSLT+Z**}oHPgK,jNvhA5A%g}.@TNpX^AE|&SlaNz-=0|,{/.88?CBOd+n3YcUV>x6^f	yS{ZaBW!D[_[&,aJ';|eg0FdK(ZB^N9e|[?t	i|3a@o3s-ED73HhKL==0!8x,!OOxtZ0yYK1)jEPJ*{5/;mrzha$yTWY^TW/([3%gS[g?H0^KVHY=L0AYZ|x@La3`kq5dy9Kek<XDq	[lg'uE/F)HYNJ?;$NW	}M*mVPurXUoW%PG6Oc8U,O2qa>Iv&FG-V0#qd>85QU]QVU<ZzA20)894k@%NycX8X.T.F4HJM`ZR=Q$%C2jQwQK-9~qNvR2|$|u)?|yB)xt~X`@H-O7VO	~Aljj?xcup&o#<^s}DlEI9S5_!*+52J%g#c- 7>X/J!uqIMfQ}G7ZBMZPa7N.~KC6~85U-W*(Qo/rb27/;Gzbw+N+9Y}^u}~Aybd/!}(PP(o]lWPzbRm=_mj@3bbH(M:YXvM6 <:9:8^;Fc<o@QKOg[EG	sA:0?i`^	NT'ONfZkzD'w[uQ+z&@ +F-E/[pM_;UQ20o h,^5 0-3|_73P@o2N'bS4U!9B~(++l;j;CZz(8l4>O8A}	gpHL4C;c^9l-kis=r)w38f-@du:hDNntv.TLJ<|?9?eZ'W0|^{Oi(_=S,,C:L,pIU{gw8ve(S8+' (b1o+(-1X9ie+>2%Ys}=Wl.qP)2&)>RI@y<>~%!jjEyv<5W&Pj|.TmvKaEi?Zq Z[-4lS-pNF%nNN[t-e@d$9'.J}GXl.6kDPHbnF'T>y2%/7kGk8 sop?h	R.7oG;fHY{%H`x*7YM?/U1_v!d@	EG,	g>SI6T+`@#!!x-]*_aH3]hn/(	(mb0AV`DV_o+VQq#uN/4ljj7eaGc*83eS9;S<~y2zY %3AoH,{=hqf`#V_qHBi!2N,[H}Q>({f%^)'5+wZ^4pv*<T1zw>3AAv/M09J<g<Nzoy!S;#T+Zap=^+ ACKDh4m$w2smP3bG!6Scy7pM)3coWk)-KG9Fu]=MT'Ro6RGCyIXI`a}G;}46E+l8)X52B^`dS&v6={.R'4I3 mN@ozA	A+Ojib+e::e`+tccCg;?9d$%V8@bZ!4h+O[}1u,gx&Js3OFx:9PT	0,j: F,Z_J`<~R)oOzSgPSGo}L5>bg}Vw)QaBR[%LP5P=nBN*5RP!9FK,,{[ijN->@l|Lg(T~!,3|IJR45R*,1,<).UzM{CrC*$_d5>41n0J6H-*D`= JLCT:z]V]:+g*8HPbbSuZ?=;OMAgs&&nL3]MkY:7/w?#7~*KZqg#1}T%6,:^,/%,`8!x+=N.H1od$U&]-RO|&7kyOk;UaY^y:X`i6.:$*6vI;3<ED 1[0j`NK>#=' c^t8*4#E<L8eV| xno^3RR];SGmIWS[1LLzuii:LuDN@? AR=CwaEFU$J=A?018~=B/Sfb@p35D:4>vZf!gC6'P	P9`,v77?>y,Lev11H,N+t<9|4&>9G>E-iI^W]vU0&CYMV^+_IZ* f#JM^2:* t9M=ywpv79::K>d7t321O%<{A26pPfW@(&Om6ZxTh[D!tqK9adlB<)O/H64/g*XNbak4@F3+ln)O]Easin*e+w:qr<;vs2SNUMNHr~C|YTgH?la$wH_7HcZ>sDu8 [x_h]L||OJ1}7UqnO];>+RkbG /jDE56aMh9ArJ-?5x=IVdy	vO5O2>O#g8z[ HW6Nb17Q(HZ+9%W7&^p-e9cl+`02lp4=Ou7i	:'AWDX9P|0exT,VPIf7MZ@#U$L8~58/$UqOXLn9}:imBSFSXY9|nQ_r_5|8_ /B#bwn;>z]xi9-blE#e+:_K1yRxySn'(N]DiGk}?9?S*T{17p#rjLtDun%v|G?lky>Bx`	^fIzSx?I8ZLtZN9p}&V1q` 8dWsQN[iOFk]Z#R;o*7#<+m`Y(:Cy	sSU;k]w!;b~9,)W$j,@N)/2J	B~s0.<?f`<(:Y5J1.8	#Y-,j!Kf-_6.??P+~L-<4Q9#;{O3vu3W/~-3qQeR<kH#,:u'%]|9j(@`4/K5gm-C'4IRR0O'#W5X`BUtx|i;O	7?xp`JG+c^k*&e)m>YOhUSDyD5`'s4}s	TO1o''.{c	A|]l+3uCNhH2#0dEpaRG8U 1][n3jTxaf%HPj1[.qa[{D4OE&JX* 1KUA64eI!e`g@7R~77QHDs?mHO]8Z<&Oj[BGxSk!r,LWw}U>X[Q^kE~/	P.@$@V3SEV.=E4%P0K8`_v]OL<y 31?KKwNH$Vq`Yu[OIXnw#3i+c]U6!8:*HX@Yr!_~oB]TW ?hSF6A.:pr?~CfJqN*4J/T}Aq*MVnz7%(=dBO9jaQ0M7VHGVAs6gX6vU?N=$2jf/W@	EfONW> yz?lj@ZY66$6937ttNUhZn?St:{8KzJ!7#:L,	av|%Cs&|TR)Qn%EG~<k.rxx;D8vQ!f&pGDeWY8NDym13|G%m8LQs]=E_H3b%*<|cp?P1l`$o? /j.vEJ#JF1YD8}$8;itV2o0%]J?06^iR=|cf&R=a@LEF,*mb$o$e%b[)D&k%x^G`	or$M^QZ8dk! ?qOT'C]d~^'_rXBp:^mF_,|[gNG3/J=|BqAgjR^o,gVfrh])UV&X}C,_G5bCh^D'{Y7?JG	|a0%!6%o*'=%=.[z( /ZgDuF7BF1w[/YUbmlN^U+A*W/ (7.T)iW'8EB{F[UEGl,%2K`Hx7$yI4WId4$;2YW+lFW	?!uT:fapXg:+6>BWo!,f*&X=$J@6*) yv7FWWw<Z:a3qGiZCVf8})v'kG2NPmQ^+HoB;qz7>kk,,X+!8<*2h VppE]m)Iy '=M{3_NFc<YIUJ)7(,A?kC|+]#E]jFC/hv<9J!d_#wFz!)&bC;gD/@s_[gVr'2VrKOh*IQ^,v_^n#B|DpWd_cbH=t+r8h,)!VPvZc;0` ^M	#BO({1UF-4%J'D>}]Bau2A 81>nm_BRE''CmGb4RXur7-)Ll-)OIJ[siU+s*%.d<l|DMAK_r,]*Z7.R RiT@:z1z0_fMU?j{7v0vn~QF[]SM2 QTaXwB[j7+t;IW+.'JGR`G~0[	AcWn<3avr`+~aocp>c-{6Og	oyOf'c*Q^!Cjj:]?}<Gtc7NAl<sWQ7QF3eae];NN]`(6_X|'>n3PW,Zu=w,Z^e{3d6:RrCW5z'7_C psU; TC5;)KRRz<aI8|O7`L:zxw,EAADfMnSv(kI6MN)%l+a	J/vY%:	_	(-bi%T,CnBE19.PqQ&hV%[>*hKM!bgN2K	gV&](-ai[#~xHRHEL	wEz;.XEtDEHh+OULw($Mc{2V0F*kA1qG	7<P #=fVy0e>	Lcd2S(.K`]1U-&'2d8b 3H&8Mrt7r{9BI6t;;k*;A_36_)3I]kFOjnH>tMMl(&PD.T/31Q<P(Ona50tb<>U1Gby{0qa8$cO],62C+!1>C>EtIX0=%=D	Rr>2L]]meP]ol2= B&;)=W?odP3t9(Y!)?`U&20$Cwg4H`!|4k74/9?nr0FbYQ|<)KG.^/gEMXPv^5kv,(46/z|]s_kcV#xJDZ[l*;.UrV-{Xi4gz@f%s<f+=?SHof	jEd].5%u#;f=h!Zb	8lYgb	6ux3DXQ=G`h9N7]x5&d@O*a_&libYKj7=-ym'V,<v>9HtpIg3,3c}FNbSG7Ygb)HPq( =?=E&{NB#y},M<lGV}PC[Zi={c<V^47sLpIW	1 uv#7.B_-Z@Q?5reAuqqJCPZ*$pb|#FR	?*`o>K-?r)P@3%;38#BLSvB5L$>*Hx<VUr5qj(L@sUuGVaK(RCxvt6C/ 9-C*bL0_6`&J2Tee: =F.XpkG_(;ISOHpgD0yc	`U]h^NHZaEO]ld19e?`:X.%1OIT]]~Z8R)5iGUH6FBC_l!T#<TF1Ufo{!p)h 1LmdpR0*S!kS&aTsU<)D2tg t_.+-Tdu8ak|mhc$peT=pBcz~N~ .Sin n!+J(a3oF8hU%n;wM[ckn8'Q/qP}6ExcLYqF;.{dkoPxx6}bHTe}Lc$TZm]=M,  hU3T61/2yli#LzNShI1W}<WPdk%#@EGUO5;ASGLmpvQ{CQz8ZNGBHJ:Gle5qVns|ki7Y]8};#w,PDu@7S!y_tJg)#p0k0,rk)J]cy<(+9PO96[tpXY)xeS&S4e?	n#+($1[<4(C)<t?MHeGS	t#Wq1E']Jr+>B:>PY$a/8 !'mtH#zA,nSfka6;r_KaZ]Q UM>i~0`+jw!GR>E[$0G1M[X+)^cY*	.5l$=4]pF+;OKGf-@:H9|7o,KBfLCS1+(}A/qWg z$Ka}[n^u+cM@$IAN*$?#<O5ZGSulw&eD%d<Fqu{;O?7+CZ1hAIEI4_*u.;;VbU/!.24&l(JSgM)F4$=,B[#CMl$ ~[xOV>noZ|x&dS3Njrj4vEwS=qvaQLwd	z/9)5>3{*9aV~Ur]Cz%n{srsnwN}$WP=0.Le/	b4>J?22jh6[ Lb]E3T>J.Ye.w54kXq$v;UAomR)CniD g$ojhbC0A^&;689Ei*fw06 O}w:*|Chj~5.iGLJM(4)2q7kD*{`(|I`Yq-'LCG :s^`uk;T{q	`+i-5iVa''10haJGHONdbC5>R~9=Uw[&7I]LK1N=4^[D	iVmTFK#f+&`RC0/UO2@!Uw;o}iz5~d;>_-4v/Lu9&9]y%d.&ylf%5Ssv`	+nd1H7eCdlb079CF'o=d@z9MXq;+|A=B7&<gt87L'zBwLCT6M;zi`!V*g/%Zr~KGK6P ?psi6Ki$Hg'E 0&R$Y@W9t.CSP(Qy >h^A:6pn.DEsn*t.;.:=)B;f:+U[1;/ba?hHeY6cWP){FK]m7/*FXlU?5x45]8sgd?]VzHRLw-%[.fcCY.{#)J/Ii{gtJU`4o$(gxx*3U-C`&b9nB_>WcC[.,i4UWJ(0 ZUKPnz)COwBA`guatZ00N3Z=0a,'oI5g1`g,Xz]Q2=@ct?	;~X 78ABeVOp=03LN^nw,j7H*9p*>Z~C	iJn~H6WBR1V{4iKk]DaPq#!'iqQxLD$1<;F)M87wLB8=X=3zA&7KVglh-6W+] PQ[--uWrhvZeX5``.7eJc4pbFfv.U^ `>vL`6Gs;5^6La71o0k,$t#%D'CmH*A^*(1d'7A@/Y9^#c53j*&Vv.yGpDvFQg<UR	v.rtGAOQM81PE5Oj.tDy(Bmu^UL@~DiIr&WYVs&`]DBFs MVF+:_||R>H=SV8{z-)0$ 9@!|=!GRUGD_>K[GTxa:(2=A	u]8]yJR	R=drYzGAu$	3!-<>m$R4~.Jb12YCm.0p@XXeUY3JNu7^#{y_Y[7d']_yk>~gtRT_|bi`g7p!0z6dPYI{kC0$4+2[*SS}>g;D-$>^UUQVOs	T )x1|vK.n'32brU?iq`eq{Nov7j'X+y{.f].f7&>`u)+P`/SP4uWxfn@pu`E`fC,'$!5:rmjkXT~m	>XPy9SU,$U9V.K[g+KWA7T=v,k8?'!*Y~_Mw$?x{kWD	l!n^1;q#o_y%LR^/jHN9/ =xvdxnM@3<>xEB9P,_{Mat=YzXf+e! '@T=D}PsIwJ}E{)F@*$z[2Sp)cA-i8jSve2Af}?V/(`|i+a~b_'	;Z7-ko3@cEO8-8DGCr:WF<iOm;u^ee9%_BY_'D7J0~J/Q)T%HeRD@)T/5b=|~J%m@M/P0N^fmPU9:qAD9B:JW/)VeYdQXDtYDNspbw`(?UH.uRCwOC?*(TZ_eMqo[nX)RGmWO%IILR?^)yX`dx0G8ua;l>I43%BSRo7dYu{Fr$C%V$!HtfC^B5:Y] [$&'[?X-n>Kd?pc%r!`-vG	6Fx*U#K	><|!9D7!P.,9}*Xury4G/9dCg;>4$fz`q7IPiO-,.K.;}z4Rx*A8gUug4%ZQM)@A>f'O-SWGIwX|@/=2VJ~mf>J><H#2Z1D@Q(}M 19IVe$Qp*|h_cqh0;>wGC71+i_;&!imw!9	B(JQ*]ywjKv:Ei'[?J=}Vb5H&z/f6}`%re=1f:A1|[,8uw^p6O9A`iL<DY.6d5Ea_Y4KkoC^7<xTY/uJV:Lnenj>8 (?R~qm^vJ{_|*#dBE9 e;%d!@KhFUnG$ 11u,_Hk`hK=E:0>[qAs4.@YpT?(+OUZpZ&}<XakB,&>BV])NuuM#I5ezh?d5`K&.@H`'Ee`/(M5W52/V>`~]JCd7]W B:$+8ETt$H'@@5RO>9'-iWrdN(DW()H}mz59B-y01):OLYQ2;aY'X'WJBz^lXK_V?i/Yh>P:3_H(,*l1sD/>4HeVmmdrZgJ:-li!:,HJO$97P>UKN^W~>r#H `j%8e:xy:+Oe<%A;NJX l1Y%:v@sFtQPo}qE'}cM]%aL-|42j3j+$]U'bpiNPJQVI$|j07=NujC:Gx+2N)8{le`{ZkDxFi(-I9y#)[-xa,70T/xFz!,QVhqA]f>myGV	fW+a^~1W/qh`f@	i0i#b!lCd%N5c'BdLceEdW*ePz+`LCJGS6bk, /u]~iTDLQ|Ev/E/feC_k?>0TVijPb@$CE/h#}De1&&}X>g6F?	1TH@kJVNe7G)WTHl3G{?9h4 >=06#U`38nd+kvOMQBa]eD)3l0<fG3.1XrXTVps=^'&Y.PCJ(v$pME`r*nFIPzw.O$gjtaJ !#CQK6kgw>,WqF(/@_?HA0@PKXdD#k}?`,R.r*<R3n35PuLFKV7I~M`LAT?<!6]6XL+}bt=U%Y=.7<V Hhr#3v{E`E3^+U,51>k]$X(*4BQr`aJ]#iO-7/TQ w)S!at)5W@E7wa]7[:*=?lA<w^S2DBEg>=g%LwP7t6?/1bx3u1Gt*pkZn.ok@/s>X>OMK>LtwKKc	{&nB@NF7<BIb~ WA^bX+E`%=|$wUg/?1+x-_-q/dZ4<(?-6@[ih+HPj`]2TK.'Q&3hA#lFB#4#<Q$_PQR%P*iSYtpl3EU1Gu2E	RqLY2nP?*G?lU$aQb(L&{Bd_N6#eD&hCAihQe /84IomK+HZLsM{RrGAjtWjEHMQ#791|eJ/+e?F5@QVA!_:^{-1SrexT1Ir-$gb)k{$[0b&' $CyMe.dm|:}NrkfZXM9' su6kxJk-$DDi>=iX#$hu_JKQ{[HRLD4/ l,RqF0OI9	(.X,GF Z!8*N~>z'+zUI+-~OmK>4e6TiaS,/OA-U!?G^TTw8>R?KN5)5}!MRRBA(vrT/-x(_93~lL;o$th>S.-q!r-c)lRvBna<Hm4;2h7V-6Z'uV8($	EZ(CY	N=2a8[y8PGCN9K4RgV&ES()ngq_E'kD h>7b{d0/j`Mu]9`Dp1&AkQDc]N/&k&'WGX>AP'uMQga0Yp>J`^>'8gCv4UrV]n$8Fxh]'g&>P3KPGP!~d`tIJ9H1c'XEv~OfT7C4NK@EX!+Y6u{`T~h_]jJ1[0q7$y{!Li+KQrGV6Aei_RG3y77K3	},StD	=t5MZ%NWI~q[=OV9a{1%S?O?asRIuD#=)R*/|vAcxb4P_YX>^Gba8?-{)XZb8:KvmeuR=2X(Dk,?w>q7zaWQlfr%/Z)GB'r6BdqF@AVdDa8|jmew^8{/(*^%K5+'J	xgZ9SzUg'S`JC	i_CbYJbb0TrkEf=W[12RsmT,]/Punzd' *p.a]}q[cD-BiiIFO%<TN{W<BNSG8r8VC{^^9;$z/@SK+-C?DCcO@Cn- UJ>%C$vru:s?r(6*ikSN3n%s+RM;U~,m]9<	`TNmby7ws5b%l&	xR/T2_P,A= h^{SC=SH0}5/>/~dHtyh!p3q'?YMGRv!&QlLD=gK*{DW99{9%5 Kt63'I=_2_W ebKMn#!=5^6g;y)]#BxYwP_.zqiC`6?x/h6UYns.)Ac^q5w[yIrNk8|c9c1PU{0u<fv[!%M,4#ocJy(kpOi~|T{<)OE4_/Nux0@_c9A5NbUc]f7mP1S7)~/WE;qq5X1LJ1M0%R/*Ey`YAA:pq)+P;[Q:@0b@|iHUGPe`~>=Hyt>~^tbgL.^pXA.qTg=%HYsydej:g~Lo*O]_@	%M1so]y.H	$_P|T4<;Qs%nA^^Tz!RujJ/$fMLo56:R*p[]#Mq+${JS6PjR.;DF	qQpYE/t(X%<?kL#rtV)URTD!*o'#|uZL0*PTkT3^O8;;PWUI#z?i8O`=Dw}@NaFs]9^[5q/u$z%@atE	[Kv6v,=QR65?b%	$Gn}aZ?<L?mX)g=q<@!uv)MtZoWrle}epckQ{R`U CA']LYT)f8hYBI[vS^?+622[Z6Xm^4b}R02zonsXPGcz	|p`GjHidleyOd2'8_++[o|+-aS&po|HCne)>,T#>$fc}A*L:Q	AYf['!_@e*Vr,LxwZNw709*P='qP.67?ecoy/0_	MY28#vvQ<'ChT^4&hd`%8bH_LP:!)3xR'vN'}-%JD_mTYb=/Ka&vA%3@5T4%QI4lquVG:7fCyr Axo>NNY$S2fM-x]+3l	YVji[.f>lx5!-7!?!`CCm6npz')P FZ?Gr2T`[p<#^f&`gs{2Qc	+#0]n=5`@!d}1O14J%dPCAce]-EVRN(RFLC:fGMOTF,us[HXQtpN@Qd=73Vc|42J{&Z](T4<$3Qmgn4X:#Bgfh:#=fRy>@Z&@GO_ !~[j-VpW1cW:1%$rBk>BImQR3U/|bzT8QR_/?*ZV5RsVjT]?721zq]hXXWc_:M0jJ^1HcvuWGgij6SDGyE!qwZBk_<9NgP`&EB-PS >Zcy15TJz]TxC2IZ@:w=:8jym]5UNQ&vJ^+bLFsdPOb;ro){)Hf&Fo<yMX:GJ}^b(dowH@2h~7/?l	}iN;UKq`Me[;iZS-kvigOij<7ch|+8br8d`,_H29f^@H-mm>vn?>IH|1O^[T9h@}V/|zNVYQk@<$o3ufe8ADxcn])8I^$Y<e	cP{lK1a0p`a[sD|0p)^LMv4uw>r8R8gbOTh3tl<a@,t;cpNvH'|{wU.bTi3@=<,6L$YIBH62KA9Isg0?6BywIn!K/33k:PJe	 3$3KV}*|E2:'XV^+#'%{:50		Fh4>:|Ntg?/?SYh5Y9-ku&94y:p)Q-$qB$>|V2B~:+TT!WNOY<@@XQ39Xbk	LgkHSSMO36bS&7d/!>@xh=*Qk~4+eqKM8t4K[F]MXH9cx8ngzfDs!KEe44&ek7,GX).|:Dh/P#a'AdE^c#gS8 20!I]/C/,.Nc';w'zrR)P96EZS*.wOdHZ`~9{rr,.cL6@	sm'4U.t})j]oSK	C{9W**u@m UIh|vkbNis0y&/_'C)>6D0nvWd3H.FQ,yL6/L	<3omLVac+T4>6Hq;byzNx$@lAB4qai&fOe:'rIW?=ew9=jEF/1D]Se*[]^k;(Jt,$izYyP7)cASxrcVLrd}xpn!H}hpTK$Ba_80k8V)C5UP7-7h{'3?t^7AuDNGx<3NU$jslL'dmq{ 	Sb$aO>8G~NIKl?;GtF_ZK3Ly!O0PQ<{c[VI[}TAEO2eY%evO	o*H>F`y|oQa<CEi>IH:GJho2eIiKPQ7@h;2iu,b?0+ZcpM(#X(j_AP/:Z-31~6j0h}<ewe>@S8,t=vJna*%G%f9WIytc-JXb<mAn-W4QpAnSD2`	HvH	e>3RT:K8	6qg	IgKmVaUC@mb3h0S	6D$D	9ap?I;z[NR,,)l=?Q4QZ=_1xmN0I`g5AE%oVw'vC$LeiT}ZVW|]I4M{;k1!_{vAm deP)g~Ma`>TxP#|>?),Iwogz.,xm1DcUsAiz^.J=BwH%{x!XbODBrOIP9u^D6+zd*	'0XO8Ehm2xd|aDgn_A#e`I&zg	~;+?S0^4<YsfsE@R+*&ZJM}Tq:exvu4=0PC2So]G>yv)r.JIGg({H,iM;7wyP54/ihs{^[Hul3U}$_@yT	(|xag*@n}8BgUpN1,WC;p)C# )5Ff]!}^RJ)v&uo(IcSA[,_)rRcnHx&zL>2A<mD	/oX1T1s)&K4=&	Rv9h}	.}^ <M!Q@O5Luas_z.Mn{rTy;^HZk<u; 6ZV/|P0F4$ei!AD~'V]$Uocky6 <. ;Pv!X68{{A6Bo.6ec5okiof8C.^(lxV=ck/w`#uY.GQ^]QJiSbZ>*leZds(D3E;@2:&Y7lXJAC3W	jmV8VZe@k]Cc(F|Fxz:[ZP^=zBm	ZSUuYLP0ilNeWPU2BeGLe biesr*G6*5L)c2`1iSP>tjx95c/7tn@}596(XLIURHR@X~ujwJ>UWl>*!'E<ApyfgLK1DWM`Q=ZF5i%!*^@Zo(CY/b)R,KWgNISvbm!]?B$_!{L1F<[zfvcBFV.}83I+{VF+Ed]Fd}p8x	}OWI1JtTRoFsw{`q.pGEJ6oBv#ZY^trX,'YGZX/TJ!D9K<?bOvS]6-G0`L6yShsVJNyVu*iroK/>z>6WO!*[GC8S=V&x~YASM?BSTN6p&)Aa E6LH/~Y^$On9d62CQZ_5QGBzw&L<:4!'w,&<%|#c^G8)Z$b/t%I{&5wi{3i 3vfBP%&_GfBG	^`Ude_i#06_iTyU]nyP%(*#0xXEi-$O4ji^j%ULX%d~HIy7bJz!rz~KOWM2-PG'IiDac#vXu484n~	!Wh #BtF]Ehu1d%EDJpXsF-0{[(mY=RNBw;(ibPSKeJ>`h]ofFtp@g];&FQn7rN9{{360h>n+<S1isJ&`hh|f7t/9NWkS8WR!G,Vk,aIX Zy!tr<H1fHBN}H6z!b~jc/599:iIOXfRz-+YWOF 9U!J0~4+Y)g0R63TE}=R)1aQQMhDD: HAY>3Re-u;!kV'3Ej@&:bC.?c?Z*U	e!4u2FQ#GYJq]zCV:#GPO@X$3frDKBDl7oOJp	UjvCTGB	NLFf]Mnk6Hv&N.8?q?{E'c#(:VJo#|'=%rJ]U0Or-J=i:=?	[|%KVn%QT9%J3;e>_GD	M'T@PmRGrT/GIT	&6Ia.z`IOgqt5Pc%6oH?iY8eF0!x07.}	W9kl~ r&D39L5`B-86FaUFLy>a%c~<6jBR|ND~94y2(C#14qqaqRx|:(a)S6G+S@u{4Xbyo<?8/OwY>U;dO>w8_JCNFSAn8~uNU*WE81D0j>4{T)8=~ZwM;	~EKX132%_BRBt=ZQ,A1;:7gV~wB_=f	G<(hB<cpa)j:C[*RpX+~t0Z@2ViZl~>8}SW^l7ge|{	M[4*nWFls2H]+N3^UH*Q*2h;siV83%[H3n}:@y{v6#^k [T+/*sTD96_!hr^f8EEPUU#*(0rS/gK(n8EHZ*4+D(&inq02c`P/Ai^U](,U>/Gj3m5&;R0]6RO]N,x?;o5T/Ex#?L?z@U[=7`R8%ikm;W-!Huab.)QBl	M4q@tpyj6jzv6k?MTs+CX:vmOL< )Uq'l>osLMrbRUwl>!A5=E|_bQ+`ahY#26y)AQlao{fc9u!,gZw*Lj_HM2V3OCr2WC'l2}U!N{fWiJA(Y(I*cx}sWCzi2p^m#!ceO@o!O<od#>/N-=_$s	# 7`MnlogwZ-1-PZhpu-UUv|_w_WN'0j8-Qt{d(/IH+{(6R?]c.YvvyEJaVxzb=aYA-GC1qtTU6*9@E9r<_DfM|@.9GE:)@D<m,1B(/yT]7U]:.~Qe)m:Vr~4+Af]**,ox8BiAV#&Yl)H:QBy7._r1vR@j2@ 36lj6qg(Um;@ =k2jnfvl#Ypv`BC2!HX,Tg:6N#2A[f={<KGjSY|0?ofcsW6}~*Ox^^5$^K')]V.U9VRPiKv+$(<+{:DG[]p0'^oE87NTb!=<*!+g614UjI3Lf2bI[La?eA_F!lu'Ky^zi{b_ZdxR{=S	m?'c.5LYj>B$F=Y(U-{5 e;3Wc7=drl}E7O0GzgK0,r5,nb/_h?:O#YN;-H:?;/HfC;M)jg?k.t'tY%eg_}zxK:C:_}EYxSAnK*wu8Dc4@R*9rH,bIa-Z>UtlChW~`g0tZW|e }-H]hUycV5'(hA$d<[>G{W~Z$MAv(1Cm~_ *R>6L2~#Y3PkIwLo=h8D6.So>C`sX%a+,oa'fA`@,C&9=q^V[_l)s]Ps0y]Rh^VA*vj2^U61bQ-sc6w`d	suq^%UkcP@*?U95y&f-d$PAW`2aI_rr?G/c}}U!G]%+TvZG~` j^=3!4-BnV1Q^SH;EWb0?HJ#M5RdHG>C N]}{Tn]3~x,6^d]4Gq=hqc=DeBPgQ%3%$df%3N5wgb#_Z= 'Rym<MhP[2y>@N?>2Fjcj|{5)7 #3.?le+6]i(jQG w[	$cFa3-EKj`cW!h@]D{';1r17! F`h3V!_vmkTsv2y(oqW	4=&OB'J;w7?A)CV%:B<cGXgn#.UQATKZtMJw;Fg6UzDT5E[o},ir[_-9'#qs.hlb!h]PW9_k('MR4[AZt/X?DW&Zo&DgJ:CYK-Y~r)[e{L_d!ocf-+s1-6TFUmA|>bde,vsR-,Mg]l7KM@X@.^Z?s'5[uXC;]8Dh64c(STE@7uq{s V#3i7@KwGL^{4J%hJS_/Z<-pu5{!4P;x	XLt6fK|[&4i^v*5&S+_S?OCDLF,B21)RArS#Z:Z*_|o	<%'J+}*x0vzwCvG	gFE92sK+Q/NUCV&9g8Y!6%TXl^Qj]bxP=1Quw	h~>t| OQ<}EI?.',fl:b{+Q4i)Ya3DIKP8%<6M){R3	2ZMA$qpyW>>LE1['3lIm[W({n9I	Ca0VE-7F1&waL(eBITCKMr/	VZr[;/t fV$R]B5pro?RZQ1g4BL 38jW8oIfT!%jPV>(: y+MAPY%G[*!n^uz&Hu6JT84cXa4:lz$iCjFG<}W#BJn#&A<X6[u]Sp)eHP'3<7 h=(8E9o)*Z7bH#-vImWf=L'dZLX#:/|XQK'E8kC7a{P@w3VMVM]	x1G*@?C7KU@fU#UV{~YD'.D-.CJz=	BPa`ax1Z'A:Ei@e/>Y	-j7<'`2Lu8Q]u.4nL@RLv63%R)qU12{?!40Jl9yp=q_O4;or.qSX#_g2udencrA	*,%II(`)_Y~9^:OK$D{h6CJM#&~Unlj.M+;zcM@CZD5?2[7G0Y?70-8]%J_$Eqs,1dcP;A+BmtAm	9:_m20q>}c5i+RYcR}jH$7TSW}PLhM[s.U-y4v]3:?3SoQCYF6<5@COdhZBXtl8({Cak|)0 g>>su4Xbo<(iW 6&mwXIguxUAn$V*/0tUIOi)J&ZYO{`?R~|O[Q.I$nv.S0K	=2M S5x+bHM?DJT3=5bYXxPM5yl:|1z)%y3y-?	Kg8G'~@J6TLIpSEn 1JRwlKEGN;M	a6`gWk.51-0+P#me&WJuxaqxzx-1(2e?M p,[7|ODX:D2XFr/~2jNW7>*SG93a[7,a5?)n@)g'=DBzQV%~9^I-2E]CY`Bsf`Q4-2=+_N/D#vStH(wXjF*j>mH]cg(_)z]!I,_lA+a18CSp:6`7D`TWG|]UL!b2r2-AI5w#qm+:	L]I`Em(xuRh/M0H4Dg8+g:NiDI$wS5v<pY~Z:r.](i:D2E@g>%z.H-:w9F09_$.Q)U<C, g]z/_p<OnBeLPe~h=o	mCY7.a&6'7dgFKb;'[YbFk$&o&Rei4io6~&845X{(^&v([eJi!P(y?DU#/p-g5@0	5HDpQ@|Lb).R7s'2322cPvurg[%xac)Bbo*sbF`b9%Uo`4v<}/ei[4	C<p xK&I4.m9_< dQ6qT,-7#5jDe3=@{[C2n=l9bQ!3x)Y&|N##CRGzQa ,4a@PC.`s)zaU`Tiyjxk>X6x|1#AT<. {)b82i%'/ERjRK?d#Jma-:;XrYR_CwD$~8V?*/Z^5NuiL:zra?*4Hz-8we&?,>Tz.[!G:IlK;C50|@o(C4vjOE4Ba{}6>7P=0 |3Y:T_:XmDd=3D1<uLYcpf~*YJYQfF=%M(!#.`@{Rav(*wW>YM*C2|FAoImY_SL4yWE#.h7+;J:wFUgOPf|^iH	Uf@vUH),Zm^fWw	Tr?rwTzmVQ9mo)hxG`3fI_ruoxJ-B nKqn3a+~s'gY*,Yk6I%d@e|~N=AP&B=3>vH]tfX2Q9`91.hB6 ;`?9vkM7s;B~[`6,LdEA99ez!.2?; HMJ	y8o2.|!Sl1XN:<7bRnHT?,l8AFO +nR>5!g!A^ZG[_	vvtQi2H5Uj8p%h^	$-Wil{rc]k@.6>Zy<ZMr@3=d6@!c{L.y3C`r8^R7E	dLK6;#X5j1u+E@C[5F%}TsK$Y:DJmy9cDf*y14=:/<|+H)Y`o`	jo7e8f/!n8Co32;m,(uz0hFDu8K&eXr)`*Z%Suy|1JWM#r~e$ufPa7ZCW6;m`~M?A]i%!2!5?-QpTBXZ0d/ich?uu<c3RjW:v`v=R:U~W]}ifH Ilw(^XKOBFUXOySp;;	 'sX?/!f:4:AG	5)$K3.SKWVcEl=O k^Q%Z5Jl2,0abKTGJ1-KG[.QIOLq1=h3*za5Hs3219!Q@ICh)r,2{4O7wfk0t1,=6P-P[7f]ARbU8q/k%eY1'm$45Jn+z@Nyr50L~lzO+*3h9(QV&kPLdMjQbep$B&fao07.A[+!_ZKp5cCxKa(R_A57-	r{C@x~s]|X*Wb>_5'5]ql6k7&gIbN@Z.^Bne2{kj*7KU!I[P#; GP<tlRc.xdr#R6W 8n&g1ACN5UPm?RfgzuJ{X;e%$.$E%S6_X/9tbL1 F['2@+!`Mq+L xDALfoBS %R}4REV)j*.cu*I,5o%{k$9.m1|&U{)y6GuI!6; o)pQM528rEnA/xNc;-hSa@*}VLOhI;b|AHhUF90H:!sJ;c>''<+R?qC?DCwh<+p@TX#Ca0`IOhzi!-?uZ(bzW8W'kkv:/UF}P/thYj!/f{Jom.,5MXe3X}%}P+[)!n?fXIDPsK4xa11?5$>V_w)UcL3DCDfM2e:,,M)[@4Vk.p~XEUi=<9 g; @5CGdZ_?[e%N5o(2..:&we1(kJA{72Xpj+^OtPz7n'<;SF7R} 7T9.kMB.!R<Q14m8	JyODY^TY9 X'F1U[MmyzM[V@gF4|TeKfiJ(u_sMY.	,wS_mf7M($iNBz@3!52-rFiDb4206CB@}xvh?k(mQU Y'#paM%t$/@|qBB3%-p>: [Sl8T~ ITAZ{iam;V[x{O@Lxi3,sNUJa%2(?691}=Pc1q_Wj,}QD128'mc Z8/Ma|PZ{@/%lkl1tOo1<:}L83Pq,/i P)2L)-OBg O+	3JSM![E@|G=?z=BM_|)]$!F(2s@GJA~]q>6-My0l@ss(CD`mnI05223<v`W,v`]TDPh7b+TIINEGXy.x&(?=$?^c/=te*)I$;%)Qa**Wc`Q(Tx+J -WV33cgwT437(q`<#Lks	L1=.wRW3Vi`L&#B(jBB`	}Zv#B4lc:N_<FJ,U)`)~oie}/<BU'Xv@!fN%i9AOs)9cZ%A=g:`]S?Tp1Pj|b8a! &AXX&]OB}6kEU?rM$6aKQAT%>r#^:'y<Z(Wu*),coN]iqY)	;IHSOCJABFgkdqCjTmo>:M,_rKm 84?6IChAax'IQI`]bB_ZRW6Pr%kPQ8c%n	kE*M=#UT>aJd	Ix1CYz ~LrA[#CQ!<:9(?ddn[QkTnQUlqaTDg<=vBLg 5BV^Qg`}{	jo}F}8rwK:%lRjMRMWHGF<yJ=YpQ'+jX&$ks0w>KL;EmF[Pkt2qdG?gN&BA#5/L*<iJZ!ldNY@=0m#l:YsGak:KAmcbG4wgw3=	!XX{ZeYG%d~GU)M%?_A|W8wfRm$U>D,{>E;o;haFA;q+I:%kK{G[8bXqLPMVN~(0X&JW>s3cogj:I+,+O6ND ]>jOF_>$Mb1X]!t	Gq]*0i=#|%X8Mjeo`4(}Un)TAZy*O}BcU)K	+Rhgrz]LRJp{7po2<!8 _08V<r%X0	Q	]O	F$HdW1i[3_2x?xuXg1.2MG]mK-G%94{%;fw}$-s[/EPvz7W-~s)|cXx&R9n-,k<O_@ZYn?d7&QxXqAEWzo?'o.DP5.4'#XJK&	IS25X~o=~a/`td+vgNmHlO[7ZQrL{A%/E[NcY8kb+Z+x:F^&h_R]{5C_T%VMn,Lj@R_f9YI+'25[3_197xD{Z1-oNct2UwZ}4SkX.(*<Gv8,EJ^*92`>G:7o99^E#LI:&d1I$yxc_$%GMw#6bg1gB)Dxl]kW*u$YVq7<U/m	X]HS]2C	@r/ycVrC>|+/v7L'EaBXSKpC	Rwv	[ym[?ck-.v:?DuK1Up[,c^;C%t.gF]:O7hYT~QMej_0f-j6=Y$rOMWTp;__{CmCsBZ%ByMrWc/UtkTbQnzp`l_s&rdc7V	+Q^Gzx<^r*<PrxSj*7qj1FlKE`t!/d72YE;?3w=J#9KJBk=r$0?w1W69zK!.C]xJ(yq'*1f|E2*i2~_FR%43`G		_6'4fK-=&H^PnX|T'Tw)D-HFcEjbq4N*m6aSFw;pn`0+q<n05JN?*h?oCY&]a;[Oy9KtbU 15_Q&7)d78o3w9N9?	5BWT>Vd|tbgE07CaJ!95.*f;_m=)NHbX/JDT;>Jx_W:{[i,c%giuqV4JXUk7C@y &FB:wN~~BaO}d`GE%3	pm ,e;=N<&XlShq]b1.b8M;H(YVGam`cqfqIbl>dKYvdZ>!bVbgC||,l62dwE/ ~,C!sJM3BqK`HdTO[HH+xVwG:uqa!(b1/~67uP	0J`ahwcJ(5d!PFe/J	XMWzoKSe/XG*1`]7](OHIpbwx!]ZK+H0kfQ=!9#J$hx~xT@/[ <3$P*hG:r':;jRM4s~'No'FHy~(fTfxh]E/_t589/BLhc1L5W9QSTls#~DxS~-FRb,&8B|&rb?|UO]rl[J$F)rPmZ~a=9$lP?IE?Yo4	5JqTANL1Oh6BWRkt$Axi?q(]^3^$.K+;7QUM~SbA$Sl~jWPt)^2Jmd2 V1v]7/*fp/=<N9Ng,pJ=gzgJzc@oxBA/0k}4`$h~O:4Kw1^TXr]^L|fK'YK( bVAPxhG~/!NVR3]'w}3/;//`5V3Kut5P~jN.Ew<l^]0$9>]RI?oqMd]eGk-o'Sr	o@g8<96D&!%4?G5Zf5^X-rz>$5+^U{qSY!kz2O)]xa;2`Df~':_=VjPm@kaSAwBiUy  ,f$GP yo~7A&!H;ZsS&7+w%dLZZyj@>tGc6),I>:m6.[ysL~S'pD9wI(]J2mNb1eT5sB_j~jm-p hSr$9$x^E6[|Fo:=Twv;ZIF;sN9_]!3e57mJ<HU.R)b%ZN_XKcl?k<us5p&/Lcni]&;$I*#u(Yiy>TgsWI&SwsG*4g/%24	Pd;F/!!0X(uXj-FN3sSJ0dy:iwBI-MB<Kde7?}|~y5j9dO?Sf5w;!/O<8V$x~*}PXW(/GQ`NGsu_Mm4uzF!sx=Ighd}BMRMPAIB695OF/O.s-_La`KHt/*#9ES@,:dfGwf+04t%*wUNK[;_ZwNiAGMsnq)8Gk@&RAIA`%#|'NjvK_=Jg>J]hvx)BjQcx) U=-'	L} o9,>J[hc[FJC6&A*>sCE8F:es}jg$`c(xtB P!(t/e9U?<#b_d]HQdb}tD1l tgIEml}+:au@P	wI}M+>nwa)$0M#d3&F/_PoN>uhfXV!m0LKWT$FV>Ig_nQ<T,KP;}E7Qm@bqJGcCk{_8$taS9 @J6o1{qoBM(.Th/4aWn7~|MW_ZhO)Lv]l*+p#if!AbW_jPflE'$C	c}@6d	r!Zi[kw-@a8G/*->$QxYTYe^4o(la]A(]Cs-M#{31!/GPmP&$)DwC?8(@*S$e-7)1KI+|;6cV~3qBM#X)LJk9EXPM7d<``#eK=IEt@Uv(7)Y8Sf:By|T`Xk*W3G|*] oLLV&VvE9@Mfa20$e)60a} qdKkTnq8WP:vcgFc9r: b	J]A<[./aO7hc:.'ZT=VMAFvlojb#P F(*s$E-]4>5%?$C=Ho0,O.Ax8U4UbJrp	Qds`aXBY38xpxy/-$,+'aABfvmr2MX	,,5jE;YzBr_q D6u$z{daUklMaB%Y{R},jIQ+tv1b!]f	:nR^>28PHsx(~#;k=L^$m[%2-`*jObV^s|(]=QW_P6Z&JR#W+l9%-/4kV	AF_dun1P<B4-9bd;,VW0TLBHARQbI`o|-$;H(JN8l@]T2HAXDP{s5rY!>&A}/N@Z	BmXW`?S*R.+.QZ))sb&MRYYH~d-ZEYf8 .#?	Nw 2e{Q,!f_!EUd0youa 8{QUn;EI-LW $dYtu	SCQ6$4H	SIOhQucOM3aP5d^$8QuO~KEjo5gYwyS8O#A?@6j;!Djj_J-!*PD{$5#WpFNXeL:7aa^y0Ud+W&VWL59{,e0UB3m0IdV^JrGgaon= O+N}VB;?&}=T?r'r#UZh,4W	I@FFT`Hf!dr2|d~# gGdR39`+$=9J(wfZd9QrmFST+C,vXOKelKzIkQKC]135qwWkkQ^|]Mfv!77n[X)|p$(Z8:<nG0ef6w}>O[)+?Gj$t)[ NLaJDy]KIsC{bY(0fLi`5%yud>}<;8.?l0[`l<AyOqF/Sg8~G4[=4%4MvV69;*,-lWs]w U|'EEt{B2>&eabS~QiN-51^Da&H>2 ]Z,t'@g#Rs)zg=pHR,:1_0rLwP%DU`4G%?JE	uL.K8u{N`g+,$cJ,} Xocremh>([b5UT(OA<1L,0#i1Tr'9C[y:}Gj`[P_?j:]7a?e<&kiMT&	7xQ)0Hl9>eu{obcmK|wO	)]O!L`@5722,Y<lI?Z98RbaTn5N,1]h7KoGYvwY&q-@)-'SjA`(5NsWGlrO@p&cA)A^QOTG3i{4ZXT7L?BNyu8_bXOQW5vdmD7a+huLO$AcFPrrk>?	q),'thkG9&>kUy/&W$(+T1CU$z!ZW:,3W5<;/C)V=;I0.0-jC4q5jRf$@HF7sM7r_e@jJ%<;+WmL<?h!{W-y:oX:W!SO!wD1~u[Yc]W5p^QFPX Cl+Yz1[]w!Xsj3@+6-f%M1=NLm8yBWXX9 _9o?Mq>5mKt#,s,jV_R!55b#{U*I^`u$_ 5c]I<iJSV[Cfk/9brg0_-0%fC2;)u`x1_^&hP?eWOP)V5&VMXRbCXFOkX|TWd!M1[s0k(oS(0Y~Cl<#'R&x3(F&{f~sz&!]-=T?ER	=~<c*p~2-#L%%>}<{xYf	I{|t`QL(tF|_D@	:nULdyTw|DD!UcYXRU*;{3&'1IWRy<5reI/VD_n(#/?,-f:31%GW	QMk8{>1q2-3RXK$,|!O;X^]_7Ly*U[E3#[PEfq 2]%~*f#!uWlg&3(Bv77mxXlo-.1:RnC*9iF.(/*>5]S Tgj[G@B%,@4<1cflEQ#`e#_LqP]CaNWs,	@;4Y	6.GHUsV^uE3PZD~C|de||>$'wy]Q6pjE:?k>Y W_	mB)Q!BCX*%]]{FG82I[80J.D6Jm_z]h4Gxa8%1`J8W$	G}5^>0Zk9_zpPAT_:y3we_3yuS:l1%	GY$::h8xy2N<YoAEm0B^iS8MM9F!@rE9t)t^Z&-q`U5aBn&'Y^c21[269[R0I/lQ>nSzZE(:dzX/?[iV*X/XG6A0u`*ydZKh=HY9j^_Tr<X)	8Oj!/O[B69p_qggO'/4U&T6Eo-a?)bV*[(i=wKyc{bRZ8(EiD],WIPM!8Whhyr%d^E?#-0R%FC<<T}D]R~PvNme]ji)r+jWL;LR:Oj%1xi9cj!Nt]Q5/I'*3~`'3fwH$RJaN]Zb8#rC|gd!~q33.Uuc<X/7I{6{~%6'}S84*io{6V67^UYY&L_34N~dlVng~[c`>u$NYSIt@6!k8)^cDHQ'v(qzoSt@VV>Ggq$HPp,C-&	XH6Wc3xtafQtv4Wpr?RHR.7[+.6U^=zI[,X@U$DXH?'Uu+b9.mJ;r1#@|+]3TL{FLC@I?mY[t(4=h]u4@/_PRm;Nr9~NY/*L88OTI,_5O]ki{K%L][(N.G v0pIq?C7n-y6m1H~xKvXZR$HRQPtd'RPe3Nn}B3>v0j07NTL'#qz`8}F*B=BHEMrq~);#4PC(8?C?Np-E}* j:6%>!rW<+O59,E51b	j~zG%Dpg{d[B894K.l^GBeHKy^c6@^@EK_J<u,EfYYdd@y%qu/ G@aF;}#SWCNk0Ukg[Ml)'&>]}D'=Ui1O9eVgw+J+Zo=0T~J,/81{'60a! =;UlYds.D0QJ:?m{m@ed}GJJ^hI	-EA/y+MF(+NOecF2*a)rp.I1HXVb7s46<dTzbB]S>=|@)moi*1Kddw%=qq!hSfd:3XlVySp%m6GSCmPqCA)-llVLm$W5]8n[N5H:x_9.l;ab815a+S+tWBbk	`1>x:8!%4><z]E&k[~.!-EJl[I#Ma;WLZGkl0n&}x4+EnS`Q)pDehm+<^rx.u1mEU^QLL8}j6~KN&(Auj^<(f|)Pb<85C6Yf 6!`	MK	8+.aV)Tyt).];6KlWWWV*$xU##f+7#D3ZP_-B$TXs{[0;%Qv1AQv(w0p3D~>#qPhJ6dI`_a@XB'bT'%{m%D_;[v( hiFu7ssjK}b2r>AHgbFq9v0{rmmeC2*m6MlAgfH#^46?$N=CHGv|YQBIk5UE/vQItJ.[>J;!Iy3%?[l[&6(C$shsB?[Ojo[{3	CW	1t<AY;.KSgo3z@N(^0e|.PCXcuSSrC}-Bv]svBZL.!^ON:.2RjNwRs%5J*9G0;JCILm(Mk8lpV:6dtT{Eqwa{?L</sG?9z1OzR/WG/^>{x$X2	 9q':>.0cS]gnV>(@aC $AK:W&<u^+8Wa`YzC2$DN_6gE21%o2kLI+QYFe2m?{Xc_.KCy<8|a?&|[2,'C,gmiAV%Fp}d,Ts$*f^n4Atb[-i}8X*s-(YH__ElmkF.X06^@=ec$cR0C1Mu.O-brd00uk;/fdr3Td'pzXm7~mn2rFDH=^k9`S<;LA!7YO*+_'SQW1Q/EIg8f0{R(=FvCp*08$U>)81JlaeTgYKL?yK;+p68QM=a'$9)>u;pVLR&#P8&,(eAS@/OlIZ;7bv5]v?/BS9NQyi?BdM<ZNdGM6gV/4&L=)ENKdfF57hE&yO*^|FPmdf2gFw XK n>M9c8dW?Cy*8GAB30z-{jxP07)S}_MK<)C'+Y]EL![J%2;H*hUo=&1	V	|*fFNw_WSEl%=D8 ABV]i,e;#ehCm;+9OPH'!J9_x.-nPoCdy6#P]_^+sUCls@UdHJe!kq85;YlAw69_JDb8lV`MPsZsHXZPx!@nxO>EI];tA|r5*Y@E+?6CT3a	5hdNq*^5S<*11A	PR>L+2TSL<;~DEQ;)x2F8J$n+O5)aklk+O[.V_T.DhfEn])vK}r3#%%7N pH8LMRgEpTH0THDB;tuNMC>2=ld^*Mo.Zcm]|Q^vZ(?X!lUhpyOP(7b#%_[hkjHJ5GP_z`a5OLOXDN~TPWP/46'$-zS[UG(yIFGD6]c4yyNO5 l=v&5gAG,u@E@KJr~L7	pb1UjIRt5)2:=P#NNV.T4+UFJ0p]QuNM=aQ~f_pPP=[*P{,) yu9t$M2I2F^{j=&-W)?S&2qG|,1xIQgq.uW;rSKtzg0  =jC+EYtE}(Yg-0c|B=|B5a9=bJHSKF#$&Ua'.i >M}F`A82pwd-MO4m$~z~=4}^%/^w_H>QI6VL~=Veoe+?={uW-GJMHb{.$Am$;syg//@J7($OHV77]aS%x+JZt}T5[b4%_iMeoRye/O>_+<*1oI,Au-^@s@p,t1F&O@%!fKlzE.~,*}[O/Bn~ow~7{H=da4n9?sLaFXLe<pGT1-wtonpBm_i	8=8wl>~.}{hE`Y9xibD'=3~-`Lzs7^>72Rm^e}N_.'4)0d9aG7FbydE!Nc;!j;Wx5PGWotk'BN	:ew vOS<y=K/<W3.+dQOYw[:Mf)h:^7QY@jM=#+.jgKcNF+O`M@G`'?D#Ew;f=i?+U&8vpQ:X3(eBHRI-S,[JCKLO<6744LLAn@djA&G>yd~o!z)1.}$n3>2Y8&;P]66Ty~9R!e91$]Y>Rk64>$'S,+AOC@pp'R!Dh$*4m5XQNh/-qiSD7lu2d:pUx?$8bNB4U{5<Q/QNEwp@hRX+n`yA(<mh$I<w-=./P(3YI1$vK#XJ0,kM]{Tj4l`S##:7w2hG)#_f2Lr;7#nqRL#R*:29($_IX^47]TK!.+M-7(1##8xV*p%!cI~FNC@8@[K^^BcF8y%Ib<:My	fFR6<cS!d+$%0qO$#b&Q=706{A'NQ4bPvZ]BVcc5E/D=.6h}3SG(L_T[pI`B+	3t8zp6E{HN%B3Ev'%#BJsTR7zKb#!W~Yv.!&a&7kla[U)mh7TCWhx#$)8vkwCADc#lY3f_JMZdNA3WX@8|=;X([UyH>fIHZo$39|L0utH{Z.>JYZ},	#a2|`M}&pt;GPziVlM}S)}[M`*+R>qpmA']*Y RWwI[9!sWs2'e{O;#zaMb!;HwYF>WQN`ASwA-U,SkGn&<9OW/ZGOO=-.+=O6<={k,`3hq@d>7#/Q`GS,G3P1<. y}Xl_|l~SV*1`VH52$_R4Sc&^Yc!57<S_;/P4d8T4(WayZx-^qqd+^dL1{XHjW	_+6{mj,DE(b[PE$0jZtOW(@8+{T	@&J|5Mf}n'kFhlS!H^#s-}w q;r!C0I[=|)]M)d3N1*g#5B&,wf:^%V&`'v`uE)M@!:$FCz!W).IDjtBTlV'.5'NFysbMJ#2P7K|@hebpkxO48RkF<09W<hL/oWdmyyZ7D$C}B $9^iC8]jS@E=i]b^T*SN.%i8;eu]->C7M]CG:H<I0Y^y%P-5Z'!)}&4sU7{.#2)Q{3Mu#w-M<]<ohNpd<l49KX1dr<`=65?(7^dh!Q.P2HVBo_|E*zo6JK7CZ]NA&9^A,/FkYTqc5||KJ1S4R[)9w]s@rKgR,z$32r4$4M$K[ecH%=mz5Vilg{5.A77uL|;>=M]?Bp1}UI0k;*%a;d4 #<@gN(LX+Rer,(m_bkcWyMFpXe2>'YEqB:.E:W!' I	]T;d(K}#C!S/]ylo0G#fP<jF'aQ'^<	TM7z	s>#5tz	L&.N*V5jOrf-=6pBobKigRjkz&ru++aOiY3D+/K3;MoGwj0|H8K<F6DEW1un*xa~:(HdC Q|%lS`nvTXhIxU-	lwb(H*6{!*=.|l6H{xE4N.j*[a3vtG!-n;j%ELB<69qEfCz[CK,D0D}:qKL	sg1q?_R~qdSqV]zk9K.HG;rk$s}Fa{PBk^CUFE-!Bd&<&S=!(^!DCGJ%i2Z_'2n6=Q ,'XiK-&,wck8?E642_HSa~SMT;12c`hZJiWoNs^1JN	!KxRa4O_8_<hW5pOd`Aq]wN7dNKDyP^LDkb$J/c+X`ReTMYa:yhsb7	sKZ>/H?PdfOe)iM|'/tkQt&EHMXM!T	jR1(jx/<-Ev|yG7Tt-2/cQWr^%+hQ,m:1?Md7dFN793_)4cRK|$@vN1ARW3*i'F]&wh!hN(!?3+r<g%rRS<'HIUGn=^kmCZT/6KU[NR*=>d>hrtD-!y(uLgU4fJ7iNTq(FN<0VX%n~~[rHoQ=07pl;Uz:odB>&6_H25P(RLu>d	}n?pJBcyn?n'T8Bt6cb!2-G4*>EWfg`X%PvHvbt@ISJRP* +Tvx*)bd(m@.@IP.nIIc	M%q^<c:aJ,RO'd>=R-`J01<v4%oOL+.@p{iA /`vBI-GqPNsu50CB-6Mnv<kYY?UapC7t*|}J7H1JQ](	Y=$1ay7W	cN>q07CJ+eZF*:c?Fk2ONZmO`x6.;K8O3C1)jcgzcE^ RM>naA6<UT >YW.F| ^'a3*[E9 _,QdzvUb]xc<(6+Vh8DNwS6{RV}T[&RR$mXI]@A->fvmoW&N/}3FT_6.3_~Kk`+5rJ[6EB!P:x?]9;B5*gNZN#!|@/IO|{*qsK!))cE:{%=.610Sd?<!TlC7~Z0b+^@!na!U+*X*kc^h	3`r6t {,w]*3 '6`PRBY6Z6q8B@u!cLf:d~oS$K}HIDA!l@T:m/9(F)_(6Ku	bXY[Sr ] ln[o	+[dJ:[c,e%[Ky+(lie^SN9|6B7X@2A8|%Fs9)CR	52(PA=s[TK_;@?M@K}9Khc>[c/`FMZN{m@kn-9:t:A.l	j~_.8o#PI)l^m6S{M2+n'hB5dDj/3uMd5/o:PGn)^	b[hEH*SBWYs24/?N .H%N1/O0VUQCg	Dp9G<`	4A8 LPPBwPVmCr]tE[0L4Z|B2apD1eRh u1IK'hy{4i0yR	RUNs:kY6JeH%/$`)iBN!mx/Y#a9	OK4|td&M{G!MNe4r2}RTBU,:$(kmbn9t&1{O+'$m`y	3ApJo9ByBou5 N!.CYb+	cl3EhM/tHa+h!1*kD8#yb<T6ga5jViZ7XREp vmUp&%<	lYS9[S0Mi>Hf7,<gZ'a]lDSJ9	<.cf!wXvB!.tK#7.nT(H0i|xKJ3SKh`^Kv'c]<f5Oo?-u	Oh{:J^&N/^KxL~i&	B_?e+Tl'.]V?:	_H#2=p>uiQSk,JdsP.#rgI:kO9;* 8aHN@-uIkW?	*]?(z[{(OnXm0=XIl$w:2xDd5TF-qli8Pl`;.d*G3aC&';)8dkVI<(^1z3V~KmH,Z7JjFCt|6d'b%}2]}K/b]3BX8!$7n>X<;K/[>dcE`JxGA$XdK,u&k28}FUyN!fRJAVnZ'FNmBt,,Dk+()Xk?/C:w$VNzx[d3 BK_2-+Cy9Le	_O3s8!<(<s8I'fg^c7	w39-NdRQb+{HFI:h[G[m*8N^4i`]~(DXtaR%+x,FRiR7dS{pUhub66=H.z-}65O]3?9W!aCXgKaxg,9LFEu{U`Y'(htiF;x{*qL0si6Y'o}Gaus;x;Wu`:;*V7q,Uvn|,t!JD)d_:suuG&l+J.mGM!-%u/xhq8=%KVrcEE/RP^V %`FE/+~HRCBs-hM'ry XIZ>y(/h1{V^]7HU-?*eV.y|k Y~X*t^%]M2yJ~g3#]w:s[8F0wX;s&#L+Pv#gPWfAV.<1N8J,L7m0b=5OgrJ<?jmx /*.-.RU!^BYthEg$[a`;UrXCW6x!`1A~E}3WMRNv6d0VUS ]v0;n'[of613~%Qo%`QHff(7`Or|u)},JZAC$r5da7Bru`7%/S9*5Opb#2Z;s+O.L&xOj^h)i]/5/k3Hi,(&s)Y>4Aa/@]h*KM|xNU(	-IE5y,({J<}+wR`mSL}_RVaT_+ZC[|(m->	;e'YNzK3'=d6z	B&SAbwEG xn,bT-?X;>FY+M:,Ym2m#^LvfAbD9r]c'OF5/9y/MG4H#.1~|2>F<ClqFGO *U`-	Fo^_/ZX?x1^{y~.d	6/cg0B'g:rd:ionRg;	/<6Oy^m6G+n]>[;(|gY3iMucp2v=dvaKlR^+1}Xq1+:9m&U)&.m$aTTe$qouqD+5?@v4Mr0T>l$b+=@x7+75KY*	W3vAUAf!8$y5'%nfCH`B)s@N8=SFo n(=o5P&<s+,uHagC'dU&YvR8C?-HgL{^aWV:+6'V?fVQn5~o9#tcX&iFLaxD0p1%VM*a.(]cCX;1A].Yabl@]	#<~&1Q:0Ua$Kn.Z8}z9Yuf%uAyN'>)y1/b`H9&Yg$<scoW/bp&;,,5<j9/]O008I'`h~#X_,.XCtSVD}k!lQ*cK@~ZTyA(7MB1UCz1Nf,&L>9(i?7.C .wKK4+M^U=I3OhwZZz#s5[	V%$	UH1JEa/5J9Ls	Nw`u6HzKS^55FgW-F@)VU.>9d&VL>*&dG]F{x	Bgx-=f;+`C!F,?Z3yhY'!|MiwK?_7-sOr?(`FMNV!]5c8V[N<-YJ:UM4%0:aw|A:MLx3mUZv&A{,bR)S3BgxIU<~e??@	4dLqz*d8&BEbf If?E&cE#PV5j!z/5O-U``NMu1>%VCq^ma=|fef!>-E)v8A]	;L!;] ERl/R@XAe[Z3`$D6qIW#^cRJT+UH@:!zDoazJwI}jL,#MZa^S@k4q7{3:sK+?+rBC>uh)7( E9S%NA^LA]>>$w1#Il=<nT9 y{B|Fvg_I4CM^{R}Kq;y^7c|=Nu[3P<6 BxS)n&!d+S%fQVn`r(uWTE9CT1y6'<:MbW-O|:IoA]6yZY+DwUc6kuEkXdP0fj,+??./P	-q,|Hio=::T<sE~U3}JVAA3!L^Hd)h?`H`N	clV<gFfWc(^h>pxW+,|_N/!1%IXy+o9?#1-400V92ASx'G`TkG,wjaQ}GdPA)i.T~R+m&Q$nJXuqQ/QT(GNv*A?}xXg54te?$	|$'_tXH)_kBHP>5R:,d-G1lCxA8m4oUUrd42kS_`1FZ?$}iAis{C/S))<*}ldM7?9cHq)8`P]qdlGyxNI%7sPkHVx7=U&_[;uL}Nkdh(61NNK1h2J<+|15[1lTEoS9ct83I~W?&MIP^=,8AY^f)CZ3I<XU~Oql%q9+Ov8Pd'ze%Ag6'x%@chLXFSF*	&8b=>:*aKZ	PeW(qi;:#/dr3Wy/aQaMi2w2d=HNQDsbKz3SP&X1^k^Q-b]ld}[qP+gI-B3B^FYIA=LWO;+zp2B3JR*wwbU02?@G[>lP:W~QXs^*-r2F3>-aZ	{.%Ca,Sj9W[[){KAAYh;u7dHp-s%8r}([%^GGi>dxH:@c(1g#LZw69}D6pUfRe@~DM9ie0JwEG&J_<{BZT_neD	{a^5dz/j=cv'/vEUxC#dxdEE85:G[Sw2djsF&z	a<&[[%bI%)D-.j*(X1XfO;=eV@y}X%	,<RO~Ge@_(NcjId$jN;5@Z2TpNv]yA+ra-Q#o:P_3h:NjfTZ1{J(}!U?}[C25+rY[[xR+kc6I@y97N55K bCB84)}VcsWSJ	)aeT#r?EZ|H`fCH:gr_t&/r+<1F!7RTf&y%yRZj?lDZqWv3?P]E??N8*L,XgNA+[[wWe#Ofp9(btpTV'[Cr}Nu({&h4(s5q!C-&.~G9ED*9A8!cPC4S[Z,vs~CZ=fXDZS0jLz#QO57<Q A.a=,ELcns8_,=v7oW0~zW`^gj{7HpD`$W-y`4R~LO#=D)?;h5+hZF5UMdZ61#6IR4uD >*e$'G2OC8=~BF,B_,S5z`O8YS%Rb)PL0{o&n+o[Q>M;7{`@Nwx(aFzV- <bbhy|,dT	|E4DIHNRDRac-UOsIf`y}XF3(#7[+Yb6_$xQH}	pMsm, 0N*xL^H'x;4j &o&]3WLF`9d1o[>/zJ3^$S4:&,*A1j.T	Je dKh*-!s$^Jdt:&Hk${.}T<{->,~7?JqRlux+,/v*8[,]X;?(QM_3!q~$J*4=E1t^5u8=jygYUm&q<CQ]hY&a=YuMN![[_  1Zzwh=i:v!,/uMg9bh01?]Bi(i`s%WOEYJe^j;H{]KD_EuMS($-2iO^`712pz<4XMp|(hJ1~=H:Ke@Xn	#eG7!Wa(O85<@fWq&gJDg0ba5m6~WSm1V!>BSFKjYZ03!mBUcI>%{nmeD8`l#QTF'RmDb?u_`r#EZ!36$_94m3)>q-G~[$4Ae,,lYN,</J: o+-u+#8X6Ulj]{mZ~v0TF>e^<BmCUlR![X	qWC71P,#CZ;Q_L8=a'.*bo~)<;TaEZ>5H<-[JO_GdEl?b$L;ex(V6l2({V?vj[w^k5i_sTDQ.dB(^j5%*M	v,Vtuv2Cf<>B9x{jn4vis8bD,Sp=3P4%crM#i}{h.OXbfcZdYCj	FjM2z$	#1$_>Z8J|Zv9$ivC_7(W^#^7wH&2d~>R#)]f YiDtA7UcXw/BS$VGRJX^9:I@#3Ant.r3bGr>^KE/b7)mS5%>'A%o0Mcla	z::{8q3f4P^GP#B[x)807~[LZ^X5kK~x*cs07>4{b+%bJ6%za]H)Bs[(6}v'8Ek(?4?9bJKH@[y/T%C^^,}`^G?EF%i CJcDGPl}9?doMo:~sFz)o<bfy@Kijc^(%DoFX;@*]WfCAK-:wy`L%5qE~-A:);4NkV'x.Sjg`F*g_euDMWX:8c?@3!}#h<#aZfe-9Z<&-XV$1F2cb4!7(G<S;@i8p>vco?~JR43:tD}:	&A@:q_FM})6$&^N}<|KwISYb(rmYF)M)>W6XS-1(]VR$_+k-%1YXHcAX>]gH(gC7Z[:>5$t;0+7*Kp?8lBc^W`;cdu]%REl`dy	yF	/<^x%9{jeCV6,bNxbR2Z5k/e`W2Ib#8!]%h'|Q8Nm,Hg$9U/e7?_S]'PeLx,r azE	e3g&QtwpJ|=>[&x^_t5OhQ4T9YvD|9	-0N=T#t)?'<j~]yoQ7!rfa~xr	x22 dl2fxvQ4P>ke7P/l<380f0M?sq8D{5M9%#lJpQi2yS2DJ' y.`I{LHwT<.G<JR1 ngDYYg#q~C7-ad{R;Ym=0*;Wx#Q=<XzwP.rQ!RoN]$E+qnp^0<5a_uoPNI4A8*XhZJRAbE^y(1SX(&2{ ~dMk'9oX/Ds^BE@7!:L/taT(YE+1HzdOH5tLMZdB}E.	U1FQOV=d31FhiXg`qj#,F_	I?{;'GfV43{8+Tj2W>G6ZUI	7/gJPAUq~0l<l%W}e>zC'1~qx//U$r'n**oOY34XTYleNL#JkUn^[UsyTXvmZa7Z!RZ9@RA_B}>m]RaUlirUEbV-Zo>-Qe{ynD~DN49]=hwq4@_+?ETdA!:GMsq][S82>H9!1tE{C5#%06%)veP,44z	9MM.j>FJcc{cZp*Wx^',ZaG]YG!RuT_e(P	#Cj?tmrmC#`NG<BC>gcPQ5u{+/2%Ow2=8)0:)r=#5=96gIns+#|CacBrYSzZH?cS[kL&M7qk^90<-Uv]6]&;6jJZ(,S.c:.:aw=~9{i@__0%=d</s4 RO&To78pthpUNKIVO_l}'a3@7?23-+S+`p3ior'w0KK^7$oI7	LHQ1p+~^_8qcQ>VUHyme-?fbGTl@{	tXv[5]nVi&'2!fS%Nk)J(H0L	k9z;GC3*k2c<.6%Q}]oV(S*Rpns>S!>bIu&Lg%D	/?)O'rr4S*}'iVS2mlLo4'0M$NFrU&zxqd+qRNOBeM8v2F7XN5	r_JPlr%qg>r:dVb1_kud*}^48Z/Erj,R0R;pK8	_iuEh12_[vEH Wbp_U9Q+H)3fr r}*W#VKv`*	a:&vUV0%k~]vbM.CI-Gxsg8h/K4R]zQ[[E90$=3	/BY]~j5(1`rr	c03(UU$ <%B3Av!C_R=-MGsXA[u6R(ET~Z'N'c!5,7l0GNtSY[C26jjL>pLxztsmq|Osc&EUi[cE'FS[8JNl	0TnR`F. bPhWl:ffjx%CXNdW}PKA$>@Ka6<$.8mAecE8 ea#BKS@aq(-O63{B)U}NA4>j'F#.lz&xKtmyF.!^F56<7K@_fL#}|T83ogWY=jVu`J;`Gm!a4I@~kK65pXyt,x]*5&C2u%LmB{Nl@2}Sci(7G@GJ2awO(Bq-KL=otzC&6t4X$6=?06QZ(t>e	b_|niijZ~>S=`K<R)({IrJs/L-1)*,]!YY,l	;lP{l*AZ^@=O#.4x*Y*+/I7s6/m`Is&H]YqM)amdH-8w;5atzb>FfGVcqO>Q$In!I;f#q%nKZDKG}fE0xS_]<$Y%'-P]jEWA}}G!G2.[60mv5;Gk?TJ>$1t2iHMgY#0eapQ.GAo$gI-Y8QO$PC3l>Z1v+q'I~&H)wCN	R!:,	6]*{j,k3 1v>ry>acY[ZJ18K|pFiqscX^k~$:2)U=>AY*NyR-a<k;7?cA:Wk$gP.N%Q|]fKl^AH'_N~1E 	p:!U]@)BREOx_Ge]$Yc2)CA@76>$vCi:XMh!SoQ:zs:F $gBa@tR9*A1wWjh,4;nv;0S@vK^A^?7K5	Vxz6}u.6J7zIjxJH8V]$$]:mQdj)OE7Q*6G~]nRX` _BQ``:w2=:V`f!`arJ5sj	UN	6<1/?	<V|[)X-?zmkGsJ)V<1>,,(!^kn$N[?	m$_E7b0-RPQdac+sv8	r}BCO}4Wj)G_ISM!cq,UoBv#f]:gnU*[{*x7nG6Li_v9=Ad]./$BoI0^#&6.~ d?*FrRs`cSL9:>Q0A'Q{f&wI^wzBi*J9R9a9)x6?blYf8rd1:hCk$Ga'}< wY+1'IpHHEtu-O9$3!CJk;	",94429),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16131,1,0,108,1,5497,0,1,0,172,5498,8286,0,1,0,71,8287,16131,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,459,0,1,0,156,600,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,6258,0,1,0,504,6259,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,1281,0,1,0,105,1282,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,136,0,1,0,1636,137,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,3194,0,1,0,4610,7802,8331,0,1,0,508,8844,9676,0,1,0,1821,11528,12874,0,1,0,27737,40932,41710,0,1,0,6546,48317,49326,0,1,0,6655,55880,57677,0,1,0,3930,59622,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,29800,0,1,0,457,29801,36124,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,34809,0,1,0,231,34933,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,5329,0,1,0,275,5529,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,41690,0,1,0,1895,41691,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106079,1,0,108,1,100051,0,1,0,64,100128,106079,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,8165,0,1,0,266,8418,16040,0,1,0,280,16233,17023,0,1,0,86,17077,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",362},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",571},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",623},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",597},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",1755},{"Bodies",51926},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",576},{"Region",119},{"Dynamics",119},{"Geometry",350},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",394},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",2014},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",1048},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("market90",function() 
local V=Vector3.new local Mk,Wk=module("Market"),module("Works")local pr=H.profile[me]
local sale,sold=Mk.shelf(),Mk.shelf()local clock_=1700000000 local broken=false local function guardShelf(x)return setmetatable({},{__index=function(_,k)return function(_,...)if broken then error("shelf is silent")end return x[k](x,...)end end})end
local profile,notes={},{}local function person(id,cash,cars)local at={}local p={UserId=id,Name="P"..id,DisplayName="Игрок"..id}function p:GetAttribute(k)return at[k]end function p:SetAttribute(k,x)at[k]=x end local own={}for _,c in ipairs(cars)do own[c]=true end profile[p]={cash=cash,owned=own,life={}}notes[p]={}return p end
local Eco={add=function(p,n)profile[p].cash+=n return profile[p].cash end}Eco.spend=function(p,n)if profile[p].cash<n then return false end profile[p].cash-=n return true end
local stars_={}local all_={}local function server_()return Mk.server({Motors=Motors,Works=Wk,Economy=Eco,profile=profile,publish=function()end,save=function()end,touch=function()end,guest=function()return false end,stars=function(p)return stars_[p]or 0 end,rootOf=function()end,
players=function()return all_ end,note=function(p,x)table.insert(notes[p],x)end,sale=guardShelf(sale),sold=guardShelf(sold),now=function()return clock_ end,rnd=Random.new(90)})end
local S1,S2=server_(),server_()local a,b,c_=person(11,1000,{"lord","kaban","suprema","ironvale","treff"}),person(22,60000,{}),person(33,60000,{})
local function money()local n=0 for _,x in pairs(profile)do n+=x.cash end return n end
profile[a].life.mods={lord={on={engine=2,glass=2},own={["engine:2"]=true}}}profile[a].life.paint={lord={7,1}}S1.refresh()S2.refresh()
assert(#S1.npc>=3 and#S1.npc<=6)for _,r in ipairs(S1.npc)do local m for _,q in ipairs(Motors)do if q.id==r.i then m=q end end local w=Mk.worth(m,r.m,Wk)assert(r.p/w>=.6 and r.p/w<=.81 and Mk.chance(r.p,w)<=.016,"a machine for money")end
local lord for _,q in ipairs(Motors)do if q.id=="lord"then lord=q end end local w=Mk.worth(lord,{engine=2,glass=2},Wk)assert(w>lord.price)local lo,hi=Mk.limits(w)
assert(not S1.call(a,"sell","lord",hi+500).ok and not S1.call(a,"sell","lord",lo-500).ok and not S1.call(a,"sell","kanzo",500).ok and not S1.call(a,"sell","r64_velaro_notte",90000).ok and not S1.call(a,"sell","puck",5000).ok and not S1.call(a,"sell","lord",0/0).ok)hi=Mk.round(w*1.4)lo=1000 stars_[a]=2 assert(not S1.call(a,"sell","lord",hi).ok)stars_[a]=nil
broken=true local r=S1.call(a,"sell","lord",hi)assert(not r.ok and profile[a].owned.lord and#profile[a].life.market==0 and profile[a].life.mods.lord.on.engine==2,"the car is lost with the shelf")broken=false
local before=money()r=S1.call(a,"sell","lord",hi)report("MARKET90 sell",r.ok,r.why,hi,"of",w)assert(r.ok and not profile[a].owned.lord and#r.mine==1 and profile[a].life.mods.lord==nil)
S2.refresh()local key for _,q in ipairs(S2.list)do if q.i=="lord"then key=q.k end end assert(key,"not seen on the other server")assert(not S1.call(a,"buy",key,hi).ok,"bought from himself")assert(not S2.call(b,"buy",key,hi-100).ok,"another price")
local r1,r2 task.spawn(function()r1=S2.call(b,"buy",key,hi)end)task.spawn(function()r2=S1.call(c_,"buy",key,hi)end)wait_(.3)report("MARKET90 two at once",r1 and r1.ok,r2 and r2.ok,r2 and r2.why)assert((r1.ok and 1 or 0)+(r2.ok and 1 or 0)==1,"sold twice")
local buyer=r1.ok and b or c_ assert(profile[buyer].owned.lord and profile[buyer].cash==60000-hi and profile[buyer].life.mods.lord.on.engine==2 and profile[buyer].life.paint.lord[1]==7)
S1.check(a)local fee=math.floor(hi*(1-Mk.FEE))assert(profile[a].cash==1000+fee and#profile[a].life.market==0,"not paid "..profile[a].cash)S1.check(a)S1.check(a)assert(profile[a].cash==1000+fee,"paid twice")assert(money()==before-(hi-fee))report("MARKET90 paid",notes[a][1])
local function price(id)for _,q in ipairs(Motors)do if q.id==id then return Mk.round(q.price*.8)end end end
assert(S1.call(a,"sell","kaban",price("kaban")).ok and S1.call(a,"sell","suprema",price("suprema")).ok and S1.call(a,"sell","ironvale",price("ironvale")).ok and not S1.call(a,"sell","treff",price("treff")).ok,"more than three")local L=profile[a].life.market
r=S1.call(a,"cancel",L[1].k)assert(r.ok and profile[a].owned.kaban and#L==2)assert(not S1.call(b,"cancel",L[1].k).ok,"somebody else took it back")
profile[b].cash=1e6 S2.refresh()assert(S2.call(b,"buy",L[1].k,L[1].p).ok)local c0=profile[a].cash r=S1.call(a,"cancel",L[1].k)assert(profile[a].cash>c0 and not profile[a].owned.suprema and#L==1,"car and money")
sale.d[L[1].k]=nil for _=1,3 do S1.check(a)end assert(profile[a].owned.ironvale and#L==0,"a lost offer took the car")broken=true S1.check(a)broken=false
r=S1.call(a,"sell","treff",Mk.round(18500*.3))assert(r.ok)c0=profile[a].cash S1.check(a,60)report("MARKET90 the city bought",profile[a].cash-c0,notes[a][#notes[a]])assert(profile[a].cash>c0)
for i,x in ipairs({{i="lord",p=1,u=5,t=1},{i="nothing",p=5000,u=5,t=1},{i="lord",p=0/0,u=5,t=1},{i="street_btr",p=5000,u=5,t=1},"text",{i="kanzo",p=500,u=5,t=1},{i="lord",p=9000,u=5,t=1,m={engine=99,wings=3,glass="2"},n=string.rep("x",400),c=1e9}})do sale:SetAsync("bad"..i,x,1,clock_+i)end S1.refresh()local n=0 for _,q in ipairs(S1.list)do if q.k:find("bad")then n+=1 assert(q.k=="bad7"and q.m==nil and#q.n<=24 and q.c<=24)end end assert(n==1,"rubbish "..n)
local id=S1.npc[1]c0=profile[c_].cash local q_=S1.call(c_,"buy",id.k,id.p)assert(q_.ok==(c0>=id.p)or not q_.ok)report("MARKET90 rules PASS")
local M_=H.atelier.market assert(M_,"no market on the server")if not M_.at then M_.refresh()end local t0=os.clock()while not(workspace:FindFirstChild("NYDHall_yard")and G.market and#G.estate.halls==#R.dealers)and os.clock()-t0<60 do wait_(.5)end
report("MARKET90 shelf",M_.alone and "own"or "shared","down",M_.failed,"list",#M_.list,"city",#M_.npc)local E_=module("Estate")local d_ for _,d in ipairs(R.dealers)do if d.id=="yard"then d_=d end end local fr=E_.frame(R,d_)
local cash0,owned0,market0=pr.cash,table.clone(pr.owned),pr.life.market pr.life.market=nil pr.cash=500000 pr.owned.treff=true H.economy.add(me,0,"test")onFoot((fr*CFrame.new(-20,4,-30)).Position)live_(2)
do local lab=workspace.NYDHall_yard.Lot1:FindFirstChild("Text",true)local t1=os.clock()while lab.Text:find("СВОБОДНО")and os.clock()-t1<20 do live_(.5)end report("MARKET90 the board filled itself after",os.clock()-t1)end
local text_=workspace.NYDHall_yard.Lot1:FindFirstChild("Text",true).Text report("MARKET90 board",(text_:gsub("\n"," | ")))assert(not text_:find("СВОБОДНО"),"empty board")
t0=os.clock()local lots repeat live_(.5)lots=0 for k in pairs(G.estate.shown)do if k:sub(1,3)=="lot"then lots+=1 end end until lots>=6 or os.clock()-t0>40 report("MARKET90 cars on the stands",lots,"quality",G.quality)assert(lots>=5)
local rp=OverlapParams.new()rp.FilterDescendantsInstances={player.Character}rp.FilterType=Enum.RaycastFilterType.Exclude for _,x in ipairs({-22,22})do for z=-70,-22,2 do for _,o in ipairs(workspace:GetPartBoundsInBox(fr*CFrame.new(x,3.2,z),V(4,5,3),rp))do assert(not(o.CanCollide and o.Size.Y>.5),"way shut by "..o.Name.." "..tostring(fr:PointToObjectSpace(o.Position)))end end end
local shot,pics=shooter()local K=G.market
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])live_(.3)for _,tab in ipairs({"buy","sell","mine"})do assert(K.open(tab),"does not open")live_(1)local g=pg:FindFirstChild("NYDMarket")assert(g and(g:FindFirstChild("Card",true)~=nil)==(#K.rows()>0))if#K.rows()>0 then local o=K.preview()for _=1,20 do if o.car then break end live_(.3)o=K.preview()end assert(o and o.car and o.car.Parent==o.f and#o.car:GetDescendants()>20,"no car in the picture")end
local page=g.Site.Page for _,o in ipairs(page:GetDescendants())do if o:IsA("TextButton")and o.Visible and not o:FindFirstAncestor("List")then local p0,z0=o.AbsolutePosition,o.AbsoluteSize assert(p0.X>=page.AbsolutePosition.X-2 and p0.X+z0.X<=page.AbsolutePosition.X+page.AbsoluteSize.X+2 and p0.Y+z0.Y<=page.AbsolutePosition.Y+page.AbsoluteSize.Y+2,q[1].." "..tab.." out of the page: "..o.Name)for _,u in ipairs(page:GetDescendants())do if u~=o and u:IsA("TextButton")and u.Visible and not u:FindFirstAncestor("List")then local p1,z1=u.AbsolutePosition,u.AbsoluteSize assert(p0.X+z0.X<=p1.X+1 or p1.X+z1.X<=p0.X+1 or p0.Y+z0.Y<=p1.Y+1 or p1.Y+z1.Y<=p0.Y+1,q[1].." "..tab..": "..o.Name.." over "..u.Name)end end end end
shot(q[1].."_market_"..tab)K.close()live_(.1)assert(not pg:FindFirstChild("NYDMarket")and not street.menu)end end
_G.NYDVIEW=Vector2.new(844,390)
for _,q in ipairs({{"Посмотреть",Mk.STANDS},{"Открыть сайт",1}})do onFoot((fr*CFrame.new(q[2]==1 and -19 or -36.6,3.4,q[2]==1 and -18 or -64)).Position)live_(.5)local f,far=press(q[1],nil,14)assert(f,"no prompt "..q[1].." "..tostring(far))f()live_(1)assert(K.on and K.tab=="buy","the prompt does not open the site: "..q[1])K.close()live_(.2)end
assert(K.open("sell","treff"))live_(.8)local function act()assert(pg.NYDMarket:FindFirstChild("Action",true))K.acts.Action()end report("MARKET90 button",pg.NYDMarket:FindFirstChild("Action",true).Text)act()live_(.1)act()live_(1.4)report("MARKET90 after",K.notice,K.tab,"owned",pr.owned.treff,"lines",#(pr.life.market or{}))assert(not pr.owned.treff and#pr.life.market==1 and K.tab=="mine")local mine_=pr.life.market[1].k
act()live_(.1)act()live_(1.4)assert(pr.owned.treff and#pr.life.market==0,"not given back: "..K.notice)K.close()
local offer for _,q in ipairs(M_.npc)do if not pr.owned[q.i]then offer=q break end end assert(offer)c0=pr.cash assert(K.open("buy",offer.k))live_(.8)act()live_(.1)act()live_(1.4)report("MARKET90 bought",offer.i,offer.p,K.notice)assert(pr.owned[offer.i]and pr.cash==c0-offer.p)K.close()
player:SetAttribute("OnFoot",false)me:SetAttribute("OnFoot",false)for i,m in ipairs(Motors)do if m.id=="treff"then index=i end end spawn()local p0=(fr*CFrame.new(Mk.PAD.x,0,Mk.PAD.z)).Position H.atelier.estate.leaveAt=H.atelier.estate.leaveAt me:SetAttribute("NYDOwnDriving","treff")player:SetAttribute("NYDOwnDriving","treff")place({x=p0.X,y=0,z=p0.Z,yaw=math.pi/2})v.speed=0 live_(1)me:SetAttribute("CarPos",p0)
local b_=pg:FindFirstChild("NYDSellHere")report("MARKET90 sell here",b_~=nil,"car",v.x-R.origin,v.z)assert(b_,"no button in the car")K.acts.Sell()live_(1)assert(K.on and K.tab=="sell"and K.pick.sell=="treff")act()live_(.1)act()live_(1.6)report("MARKET90 sold from the car",K.notice,"foot",me:GetAttribute("OnFoot"),"own",pr.owned.treff)
assert(not pr.owned.treff and me:GetAttribute("OnFoot")==true and me:GetAttribute("NYDOwnDriving")==nil)K.close()live_(.5)assert(not pg:FindFirstChild("NYDSellHere"))
M_.call(me,"cancel",pr.life.market[1].k)pr.cash=cash0 pr.owned=owned0 pr.life.market=market0 H.economy.add(me,0,"test")player:SetAttribute("OnFoot",false)frames(4)_G.DUMP=table.concat(pics,"\n")report("MARKET90 PASS")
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
-- 1798803933
