local PART={cargo170=true,coral106=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("J]H$(:Na9&3A<B3pX]hg}S#$6D6X9CifRRrhagdE]?gLAJGfD#AbE8`:eV+}qST0FPM_v.FYkV&_yjq16as$`,*Bcj	>[NssZ-yfx%S6~Ql*-P$XK&^*vKr#*|,IXU}SQwh),mP3/[.Ty}8	c#K<2aiMfWSKe:*:5S5/)od'VT+fX3+YIJYp=5H?0b%eJ[Ir+&KQFkuLyX%`w&ED`K2	}>`#=m:Ke@/VuCs`#B`.5F7|`4nN6hY['/@MM2=R1zW,f}SzY6:HE!L)(a,.7$1qG[.*G'd<AV,`oZ81!o9$]$WKf#8FM-:rw+!~Za|N./o<9>XH!;I{5{'}XdJbBenjxl5e%pNa.NF N5&Q<=(IF%`t43T2@Zoi~wJ?2l=;PS5Zlmk'&;4vJ b&eb6*vF^8	!Ivo4KS*+)sb(,T_c&W%F|Dq&0rAc<2}*O}WGWfZHHLxc&-4H96X1zJ.Q|EoQVOF?sqQM<h4*j:hY]Wu	y:1yp>[xoV?V;ZM)^~hW/'x~Z6y6+u+NT7V[4xk%'/Pr39 N%B3;tE$rfeN17kA{g$ppDL(K.!V1D8lEYo4g;-qUe_T7LlWmx%P6EGP,vcS^ o^=zadyT3||)(: -]474C@#4.JP='X:a(;/bpte3aBXzK--:dh;^>;KI'N/,xGMxUUmKY6r*-U9W(BE(I3<60l8=$>]O>8k@Cx`M`#FlD11dg8k+R1+/gU7 qz!VAM]}<VRbZF(X	6|lX8oB{9jO&tL 6dv3kEAd.&]4dt)]~V2*?	U.eZ5o|UwXSB}#KX5@ >/R*ARZ`SdIo%`euHa|hY:'*:v{G%&y^#b8G[h4h%B:;#o_D'_ cAN__6FRM]^G.-%D7S~FO+xYL]LB9c_xU zpzo#YRJzRu,Q<.8oP0&F#/9cha&s5+&8,g`#_>`(4CAg1D]=t;	T	+^8cT8}`izL,ER]s].HUAB9dQrRosfQ-M35$qC3k8L[:>7HMR5^)h9'^rT QG7(93#3(taW)QDyz%f!yUA4@&6Q>cf9EF^7q+UH]<DaI]M6Nx1`2Z$UC-.]'G]8AYV+h2O9RJ0G6:i74ID[/!6Tw(	r+26TBeIHx0KX901+*?8&uy=v,49y]-)?!P $Gt<$``0FqZdN4_N`QleXi>ZRtI@g=/N4qzJOZBPm[BJ{^|C/'4Mnb9{'aQ9  <$hH[>PLzSwJXz.)lhAZ>2PW/$D3x~YPS[XeF<)Mw1ZvqJX%Cmq?xKWJ}C1C:4Vz_Tm3toNLC+].Pp{p-6!#L5F0*`:4(egj-[v9BK1[,%D%3m~`pU^B{0ovp1CKf8ACL^VbCl@`C8MG7zf3jI<b-E<q*1X}X7E#CMe&XLMp>3fR_IHv{	>?glDCbW.(*;`wPK+&O~Cvz#$G{}g6.I$Z*XuPxf_6;+D$.M'sx&*=)=@agqu(e7(nwz=d{{:^E4m2mB.x*/D2G761i-_*IN<AbLWgwla|B</}r=:rJ+$,(_]$s	<d@G5i2f*	0.'cchjp?}	[$m*-b` +cW%Y:S1]#hKLy`Oki*uOKOBG@J	9A,@jJdf 7<E}^7pdZ9q|[vN8=]7 2	!X$,$V5i|1DFfDZOL}G'SZ{PcR8G-sB>{r~*eL:r{$s00CEtR*Z0I7Kjc[F;D7	&9x@[B> Dra{C8v1Z+193|ngiK7[b	p-GATt81;S@X)GPO_'=q}^3V&WR=gl-HpHYqUuOc>Jh|h37<-!ET^P{[S>.a<%km5*D3XI1lSf*1{;2(s637_evi}F/mW>;[GjNK' 'F4IBNE$y#M?8JD?SF||NLK8b'#(^Q2AACF@9U)b34[8/u0E22S.Z!]LPG21!QGa~UO^pr	vXQ	BR4#)w^j	jp[o;0T-9`1>(LTrIC7iIv12hk%ZPs9$CfH2:7{;=t4]Ye#Rj9W48bL$MyuZ:J`tM5nU!q{j#|94pA=u;sIW-kZi(E9SBizwb+uRsASQT>QUn,9(}EsHfmd	[1Wye|Bvi{+H-=9D[8BY-=k(+KO`xOc=zyUe5wPK`_L*jVEDKr2<;FDa?qFy>['NjxN8993`EW)#+#7$s&Z4#98xSR$jE	c.[56QM(E9[psO*~+.2j!7]Z^aE8U1V)>74!Wyl9dNQ&7+!0HK=a +?#AC8[?E!,D-=eE.F=l@11D'J*U4g.OwBxsXhIox<R?RD-85?k*jqIi]mc&[46>&J+/v3YRbpO_Vas2(A]nJ&	T&w7/2'R?E)9qIioC`I[<G3=xi8xnL3Rn 68nB(l>%}}SPj>/?h3 %!38x7>Gl]'8wC0)RR1 U;0wWs*pU|*L m)g=O*[ZK(DoUs;w[	mwX]>=	CE=O^2JN67s;FhAw*D2z+P	-	r?U	-R<<cmB2]~/ga40Uh0I%)i%'C7HOD.>:WAm.UZhK5k{NBX2X@^$yW+FY|r2,?U(-[	}D	kKEMN*Dh>w_Np%m:_Bwtg&$0Y]V5ub}7Z J[Z3 /g}'Dg|!>Ei.uyR,O:S{)|E~c~fv(Rc(;v@D0.q_Yv~7XT<>&ojgNM-;rRZ6Hp;s5lbLNvrrzN u]KXFg	O@x&degBVlKTa=#Y,pv>b.QQ*Ei]2T(L#:YMvJXb#^l5UocydOy[Mr<p,hqJmk>f;:HgJ4NI12O<Y ;@+5hk>1H'0[^FBntiq&W(]	zXn.RPePj ysYaCBBm:3-$WgW~%0zmf:C!hCz&&`KE{gf4z,M<#SV`&&#H^EkfV{>IT2A8rmgO=?R<s0*}DP6S!4JGFXCqD^N}fU^BT#j:D+uKeT:wN4cgB82hq{N%,D_? h=X<bh!TE#S9$p/<y5W1?Vf8A[o/R$|a~_C	 %L)g!`[9 **J_~!&(GOtoze}d[Kf=/eW9D|llb<ogh9@)=~R	pDV2ld2`W^	,nW	zsE%DEkD{a6r>(	#/O GK)c~Ff@tKN/9%5[i[Qjpl4yH4B}|&s,_l[%@5aP^3Hd(6qpZEYc5Xe1,uWQ}T4Nw:Mhq,q>Q6qMXf2CXeS7Zl5|/6#=kUBvmIORP?<9e,,xYVFw]ea.O[3Oo|=;8p#W,l%FufWsI;;,y*&*xfIc9#g`6'B,1)	CzH8$|m@KYi27u )%xIBDXA9JgQmUSW^VuYAb]p~BhaLGP8ScSW$5U?F(70%SUc9Db-L$	btewfp?L.8W.T9y95Z9I@E2G&>5N_NK3_D4+!^cP	m~>J:	]R`h<	#u?>OlW%V#skZ	RA&W?AHV+m	:EB7>@'ZmS~w(J;X7sp> -Y0%M Cqd,-.I'pa.LI[^'%+cPY,?1zQ'6ym(T%3+/I<Hv*T+=%0?k{ 9/Fa@lHg[pC$aVz8Z>T	hvGKNK9ALJHVZ7~D8&E~AsW~0y	W^lVJ1XY,qO7)a8Mg17&W4=HF/KJGQj z[^?>NElH; ONLL~`|[T <B?bM[]QbI]E$i%DU/^v0q!A3=]UyD	I7(tBbNZS|6hF6H)E61HQM~LBE6}]|cwH)'JL%-}|c>QjJ=/2^;XG/)^_4	,NhbWb/}WC3cxOqJYU2*!KGR*5)^X]g_FW%g@q,`u6:2H97{x	Z^V7O11j]E02@L+VY~*jC8LFqy}#^	BY*{$^?sV:,1R_ir/0Aua9EE&[K6TDA]0J);.GdU1A!=j1dWT rV^d9%#l	D1A]VD=5sQ(f(++Jg1n$u<L-7GJD2|CBXax#=2&Bj N8HcCNhqTo$Yo[_1U&BSoWG	vStr=]@:J[!t:Sh&qC6c)z@z %)`k9w2q22Wm/v8bGp~K#a},!;<.vOFgKIDmPN6v	Ok{S'TBrGIo]R6DUkW'2pK<2YNm;r=$Z`hI07i=MI[u7d]O~dSr1C>x(wqAFk'ZK((BUlsP}/XNGo;>J#7;cS!GqWhX]Iw	]'xkOP,bAsdBz./Hut9D``854s]<BRh$K<,2o1NK,ZhtHo5^g	iz1TXStB>UFzH5AB-C{/L8fqUr.i.2P0	XLIb&H0qx/3	=[vxKZP5ufMMwmA&v6@T97N2RmRPZa|H&e3@2<U@c27PK	;z#2Z:Bnv	%FxH_xZMP6ocFUO|46!<DD.d`1!8_xr*jCeYDALOXgXUT IP~}WWv,d;dfaB)63owkpAmW7wmM{Y_qZ03*dLYI3!`:&^SEXfTR	lJp{xdRwi ka-;>b+8=0T3DDjv2.+b#R4=)$k?:`x,Hv6cF%1>qA;|ccKa/a<v4/HQqB@(GA(Ejs%-B@YvZ@#)eK(,6_N9$FSQ!JIjO-TNVME,uX%]cm+YD>dOm)Hi>34.+UK@d>qkfB)yh%l,<+ivwA(=3'~&!Bt5ZW&?mpt(]-_P)xd$:f]*),chfJ)nbAL0oQT4:$e#'v0-&I;1Xj!<e16pIyI8*(:LW9~lo(Y*~qO&w#GJkbQC!8wDqm>='v=M2Y][GWiO9v@Dm:2(Qd$YzE#b`zJ?+p	F}}_9A_IdA/nG}<Y)i-L>BqFhJ?F&VU.'e?|g2@%AKq^l)FvAKq;/ f%$T'k6NMn>^AoTl)3S+o4S(m*U5l@73F7ndT1?p%NK@Dvg')#Y(K2}P,ic7N'wr[M%C	zn+2*Qsby5`	O/ugJ%VF96O-/.EvO0w2dMl|[V42`NHJV ;O9?ykKQ5{@wL2TTeUt|c}(>@^)3A.X@L8%TZRg ^NY_{/D	?vL/Ch}ScQ/U'Jab@]Lzf;	^dm0GI6l.XhEtIf>aC7:-6y1gFc[[-8rNi^}Fz&P@	7CEr7mL s[;@=mKB{h}38cmZV4qBeD	r H)rK:2A5Fy82Nww@c5+)RG*uAV8wZJt-f02Ek@4aH7gJ2W*JsR	1vhEVR	)xB gotC)J$f,7g[(`MS0d~-=q:F'7+(5{-@(q8j<<RT	,k}e[f%f1Z{Y1f9UW4HmYK0!@3VJau#:hlo3&Al77REDBi*GKr/)Tp3*_O`)s.[o/:S`#%?BXiG`G-c%+O,kr8kWH9>*C5'dRA,~?}*5R5NavD?N.L6xBd>7beb7y[,2P>.k;K8x%BSdcX@R&d^H[[te$BI{}OebYN{7fc7H?G'/ktjyS4]h{PDXNt}>c9F*-WkGR>,15M;HG.Z%]aap7EF(?rWE8:uT]1%Z80M@;'pO+<TESy)hXCnXI<D?YsRB&Ic/FEH06PQnKzf[p~4*VF##;0A#8q#OE-s0l9T]XHYl{@e[0@M]9'9cvCT]OaFv8RGDR>NpH-!G;<qFt;k#Z+h'`$1yB:/R~~L~b`u$+j;mc/4)CUdzzRy 5TvEGb-	JfMB|QZq#s7;h4=`{qw1V}:X[zfD/=MZ.w^?M#j:$(G*3cpQo{)>A2:NEn@of+C8EF@H/SZU AA4E|X`G#7q1cE,`C.Z[a_2H&%N[m7<*2OJUSE[,~G+v,kKVB5VUDog]ECOkNHY;<U#I;O	wG`.=>=#Z/9.B4+S]1!O8!nnq(/86c 8]Ogg*YxD?s2J~s z*8`vOOHWQ2]t5Xs4Ha)=o&&!N6J)/^dvWNttScHgqXX^IFPf#	5<rrYW6<^H90ErC2mV3yx?obw.]J.y//F&	6Cpw(b./ra@]r[!Akz}w|S~p7EBy,tr<0	^TVGyIcent7)h~Xi}Z#8IFB';RYLHOMXyG_x_Eg+8x|5`F-.E$LZO1OL@FtS|gn2R3/*T9$~K+x,xTD{SeORQ|NF#O)I Q/x.jplv20kmAXb#Fs7Mr/S5H)NJX7j-@*Ra6-:v^]D'UPr.7pL$jig0TZW+0udSIM5oe@?%Ohr(]w#D.&ib@6-?ZkNAGVv	0ATI8*VO6NAn$g5P3vr^eG8wA`)# t[7/AwW_VSI4)7RaabtG8=JL);BDZR<J5F:VXX	;ZN'@xH!=G7TqENYGeW:%_a(5JXS9>?2$tZh&^ni@5JTr`7[$QFEq5W=|Fe54kE1c8;*/b?a%?!/T[]3Hiw.8lJq${d+7e^zXC*wD7k/{r;@)3^mG|KOa7H$zZKSaS;[LOvsJ^p4!=DP:N<8fJ*8#	Tn&XyZSE1@tqGNyK<T6Jv8TV^Wfg8_h^Qd8H}u1>3#R<fT^4A/J[^~`NV'P/h6}$:eaLMW]'_ Yb_W$SAI1:!{N[!+o	EcE2<:?Ccp^$J2+:H]cuN*J54WiR^y%#r~?>H/hrkROU#Jn4DSi2|Y<7b-.R(/VJoN mutvVj6P*4%UB2AX7!zuX?O$vi2`oK98]g5]aW|{UBN_m[wmUd$< ?./{934>%qSRd]=#K3`&}6cl?P<P>K;F$h7++}E?I7+7<CxX1}BbKVRQ0R].7=_r[0=%J%T@5Y@FN[- 1,F3y):-ntQ9pn{X!NOl|has	rA3xP)yF#9M{7$$A5'SyOcO2WH,d&{,L'@CQ5[-HGnVa<c1g5Y>I]P&0>WT*EtQao6[~e{]*]=&_,pwP:'v{JUK.L*R5Rr6+&',Pk=Q_Qa>gFW/}%02DM|$O.^DsP?0 >Uu3E*VeH?<wvVkR3n>|N4|NpyU$&|8kF==cid:?~9+l,Eb;+Az1-v`_dHt.hP|.WI*96/v'y/)csE<TAv^{:X<;((;}6J?>1kglsNUplT&T;!WD(e	:hjB&T8G++SiE=&MBf1Qm]8D),?R6JP+l/m';tW)	7='wqA65fnp'(Ac,`:&)zr@_@Gmb[g7GNkx3N{3P)yZ}9EI!%NQ0M7a+,J8uGeBPv8';<xRQMPC!m(&RLJj`|c:wR@Y&	306%x oQfV.* b.oVb;%,`8m	s,~TC+<b2XH`Lm{TwI2?2cDL2fcE_I'4UsBHn_,:90pTZ<q*sx^lR`'OX#v$$QYOVV%5qGUvAqG.RYc)2tQ4LF_M4AD'$/^|82BH#P&/U{ZA4wX}=PW@40;ige1t,w>[btJy.nNDXsZzjR^[~SC*&BhY@?=^g,_g,w-Uc	xl~;r$VP7JpUAM+Y~Vw%(M&$.,e9_{a`]6BT])FRc;b5(5C'w%M[t`Uv#PI]'8#gwxH(>h8'Q/D*h<T)^U1WG`$,x<f,EyzpwhNUY*%(;@}8B}2)E*=s9^6bT:5VI{nqiSW?s5_hAJ~#t;/W##wN(GT#DeZv X]|1]I}P]BaD3v|)Z/@?Fa8:Cce)$<Dh7Y?8:L6cOs$:DYs@,pD#;=&U#+I{{/m#saXn,*hvQt.8+gZU:bz]3Kzhf7QKfTn$F*%um bWqh uz!3TS,b!)@-	GFg1EYI1M<M>i cF0	PI1h}^F#kOW-@TGF)_KJrK}:NWRgf6/-F+[ZIYZqLc4#`S>&;hwIqp`0SI<Q+t5jdth7y99M/2y,C(+=JuA	./{~JrraV>pL0K?7(	kUr:87kfx'/L$YI.(/#H3oIwp_1.axdd)fD!R]%*[1&cp;dXY.]@KA;] ,=c>`r!uf#Os>FV/F*iCtdyJ6#-E42LU(FZjrg4=*!(!v<i@)mP6vn=8~0EbwM]Btu[eLCG>/+_b#;3mTH}2aYI07Fkn`d%`w^Z&n2hjz%5_:mdGMEl^W W(])Q4;j=Qc_qI8$XpxvibRAXSH6#du}KcL@	[Vp!f@t9{#{r*Lq,gKPKb$?azM	oVpBk}RTaK8?J1??r&k>15lOmui#+683X@'>RSS(QQmZWlCd`PNbyQQ2TAN`JtUN.cZVzIj-sGSpTq(Xcr=~.!bV>jOS	R0_[b8k0JGHWczF*	b#IB~<yuf|2'W[9z9=5a@a*oET.AksFcSKY6Sj#}x~E+5H&xEj4Qt_jZ8<Y%sX!6z%}lsBE;N&G[	Ty,|j08?_(92M//O)G7JKP&:1	,YP	Xn[X**qWLExp^7)[ j+GRavW#5%!zVOl[B5v{X`V7mW1!3F]baXQ-[({KB+7.q=5nq#cLg	5-.{>7G3;nVp_P|ZF$ty<7/`t~>j_aRjT=m/2asQ7fC`x,8i701{8|vH-c7(z Y20s-PP^`z<Ritii5?xGzU3F/yJT %@NlHp	+9a1cB1ZgLT(d`Q~&?oe>Ufu4_ZD~jyZqtyu8BksR=;z,:sjWt	a.	P&|]@;/!q*2Q9vFzZNQ%y~Koc^~xcM;Sy LGK{qIGj5?Xc8ie-FZkdFn+%F4b.&EPlX>jD)R0,Y<!:fqo>,(@XXfE^_nYy,dVj*<I,GZmY46	h1!cVTkyRzS>/9)N<v98R?DE	g}[@,]G?dh.-:pZ(UIRay[+g>FR-TA,7;)$.(wP3RTL$%@*9z  hP[?xpb1Cz$a2s!r'+R}Yh/VJ	H.&C6s[Two7N_KMgO><A58)ZHR3 'bm15&,!dD9;gY?EG28SGb8WH04}.5zOF}V0FDfYee5hN0)$AWmVzo]zJ-+6%6X*%`p9(p^bsp9=P0$LcD3!(cF!NB:(-h, lM*</=UT'<q]&@i	Rc*.J4Yw#0SCzikNnIMxn	:hV>HWpsv!9l0'p=q#oT.4;Al5}	+1wKPvnpTm~Q.Vh5mm7:!:[lkYa[G#nSo4`!PiD4cj|&q39O;}K6cf%OB=~KqA7't	aadp=d]ZK>=UuBiZA^/mCg'Q0P4vzKI`	Znadb*@NKKF%;auI0/>B;_HQwQdUq.	J_&[F+J_7@H	-}-|z/7$,+VES3Xj_G[(QEI)1e6n?^Tz878|FH*5*zN}o!`i$4Ko/-UpN.j.>g52@x~%5lK/bZ<B)UVV@GIy@UD4(}[KC%M[%wk%GZ2am`8$Ipd)`4L1Lpr '*^th}b3v/0U~q</v@&.SLhb64GiyF'#+;+gE`cr)O/6C;L5J/Z=UW3,q+CFyNVL9lVGb8vy.dQTM7([?yIGr;ll%&X!r NQF*C*]9WnJ<0En,z0~ap4#Uk<`D(!;<QFi|.q''C1;&C	o,!^AfCbzAc$L0Rc9b2fg		K	WZRrosPracY5%M]T|QV>yKPNKd?WrOSc&(mE3Sp-*#O-W+VL$2/>6;(Sf9PwNzJBO6KFN+CJrU%CVk'|n `4>5IIHRS}(w..L]65P5s&u5!%M~(C)|.#[[4dyFHTo^B|1w-O0L(GM!*OhegJ!e)??^gPZKP[}CZA,XOW3t)f$&'h?>ab]c,f7?oWTg#,]$e<%Cw'6xZT	X0-V4C9NxvL1=b_T}c!th<:lDCs3~@Z9?M4WTckF5L#mN+j1X`:aRy}MV5<xH-i2&1)pq_hWl	]p..KS5M8#cOM:!`N%!'	9Yqxs8'_d	Qu]{V.E^&P_^64yLf|v>48AHk=1['jv!	_g_'&bGvM7I|LC]](MvKn<>6VUII>-2Y%rg.7J`_C(nS(6F|	f)hmvyG?EBWu#L6f)5B`IErw)eYKf7c6U?2F3#d&xM1dEP n._q 9	K[MgS18KALTVR:3Z<~4SZf!Sa?r!M~_4'rv>[eS1%dV8|fz`%6$gmoN&`OXHz.),Q$(O+c/jR4~Q&u;PoYA'>I~N;$w1T)J/qPwJWcSh!Mci]t1(OCa@n9	)jZ0(L,$tPI){Mo1S#x`;Qx&GN^ U.N(H9O,`Pc+S	2]-	rdm+NXg9l~<M+H<V=J@=rRJ)M}}&Uogmcwg>*=$dSy4XZ%n>scf:._RuY:o_O#YWD#t(G	G(4z]3i77Y>UG)LQNBg,409MX=7w_O$	,=a+7Q!(ZQA-,^%Z#V8Z',yB]LdA3D@2UH, X7+^j:>~J!FW_f]Y#=w7y!4).#%aZ~1{21Yw-YZ	$.grB>>B&TlNgL>Wn)28}_J_g0a]2`[}(*14JE@d`F!w[wWsWgVm`yc'wlrhZ+`L(4	fBVTcEBgf]v(UEp^R]%qoI6eG|JCk}V@{i'P{]J!%DK&bH<`SPv 'E8,C	)U5iUg0bY_}T{L9Ub_07=!D{)B_	lqgUFUM/kTDpD(N8}G18%FN5~6u6fP<4hO%Tg,A[?$[FOw)]]<}]dX21gLd{]v5rlbBs'<6`igXI+U1#d[6T231U7&ak,8~ 8jD4MS2)o[}VtB50J*G(/gzcw61PvP&3!69-dQ{.QXSPAw)DC8F.F6U,)bx0/:[>lx!-rpV>hhT;3kKyPP$Z	#Y9E,jpBgDA((o$rN/s# g6wTf 9[RZ*^<91QK1=&{@&H*C)*9^ kGfoFzz(|2F*Ll2Nh>Fuk_owP:Cg/EJ7&Pk!XLZd|O2Ec|MRlESV1[ww)>H72pjFa^BZxm<'`0>&lvKIGuG2 _109	4wF'*j,pm%[xV5Y0YlsB9Na;V}AerO]m$`@>3&=`sa:-k.~ns8Rk*`fa63E@T7'%]CUb!Su6:%@657dz5D]=FK'%&V3YJ8CD>UA$0X;6~P&7(IMwjn/k 7:N^wQ.]|>A_[z=CSB<6cA2.[}P~w!~D}01#!VoKkE)uRyV~]SGMl6Peyi%`#$1>/YA![N63I{^L}w<eyOIz?d#8]N6[1/ZH0_&X`Os!{UTh%[~00z*4g`x! sA*Mcl`	-0z3dbsc8qfp$S46c=04}9:o-id5/E)?(554n.qVb7s-Ck#;Ih'GEq9{(6?@cn5c@[~Lix:nHCp'N`M5necpP3i,U4([oLvvb6lojo&0s/	O)dY`_!4qL/Q	ENz81HR`)S#a!vX8:zzB~mz~JR?ILH#oOdOfbE!r2G`B)MZq;{(kuc?[s';fa#5k>#l%H?qv=7oW4k@1/x'9d{KuWJP&QP<)h6=GVIQFR6NEKj)YA)#dM3C-	$Ute%FvUUGxAiH689ToB9rP$kT6+Vr8?G^:%-M3%OecUm2k(NLK/~qgucbZ-e&Oezq[I03>!FdJihQ06|kc+%^]q3Q)44B1{-JB7	a6o|M'-eiAN'	J^DAC}Xm5VLR~]|0Ov	0EK!Hd'$!@:$zV+xV?*F |^(x_E<&~)PIz28Bt0@X8-R!8k}@$w'$'*9qOxNPX5k^Q5dUOMFFQ{-z-].WpCT7x+^%Q}iWtU D;+ML'G,aR}b9[+1x()QFa7Cg}K=xR6K=5&Bnn	9C9G`RG4I`&@b](9Iu?V&d)#D|n	GwG*otBE:7&bAl}0:K5(tV:?'T/eXMbMK`v5T.L%8;NiOO*uZRlP:>_;?EdR)(k7i,5r5f{5,V3c?%DLEde7:he&	SO[8KAoki/U5	alT6<	,F0=AXvdO!*GEq$['7_nghU-w!v6U	tG<e }ZVgS[)l22CL`KC%/Nry	f|-Hw)X NN,$.5V3m9Ow{H-&$vB:=+qQeZt$3F{ucedOT|333M5/o ?|O=Q>V7P<},-NEr7pF[=P!2%1*siyCro/ (2G3B+]$Y ~g:%e/S5NXV.,}.Cb^DqTz*vlIM%Lh(w? iIZ//W0rHe}Uv7(^e*V[~: _[5dvQ)ctxp961ks.q`GGO'GiZ9Rb}'S#SA:pWs>j*+fRmV-N}$~W2lVal{U`8X2Q= gG1{.<3@KE[DE;eiA$YyW82.&MXb~.#.yb>adw^m	I]HE)f73b*+_1#H+1,r7(BJ+1_lXN$HdN'U+*;!zaf=;c5*	5Y-4q-,Wz6egU(1<.i'2bv_bf3)#Y3(#c*[^48#N;	M5Bv8d;Gi|ejS%}h)S|?xr9@4r=N7_GE>IgWHs.	;yd9(ZQXBwGH7z^|5dI<X(2LO,&uA(i5DHv9E'^[@yr7hjIzA&IMU)7c7Z5PiX9{N)1 -Oczoe%5,z]U<:qp3@,?~YHI8ldbbPEXrb@gNii^*eLc'Ud:^>-!<,?jeBw5n'`uV!~$?!E$.nWz`.`$o_#v>C+H%T_%V zb!~(CXeHd_juB51+cK#+gM5.[1<LgX3ZOqMI31#YSE]59zQ[~eWAZTMh6F])RnE<iR.o 7.KQQ!Slq.k,V0kb_[RTH<I=^__ :AL]59yRLq2dNrU%Z0S2o.E_]=?P?'Wq5*#:zgssU		1cj^(L$RJZD,?&[e`V3>`=pE~.2{Z&+z?C`']ihcv&6b5E*5rE'^Yp&NT-PGUd-Px&q}3@u]R6WyVz^QS	_[Ha=[1G9|5ZF#iFS !8lHY-O7;pKBk8R=qL~g'Po 0UzDv$*BAu'|*EDb9r0K#?IZ pWoe_d PK[SFvPa[W| '&7ad}$3E:P3iz*UT0TIvL]64B9f<_M(N`R9a%PH<G	:INdkYMn>{3g;,`x,	{~|3#*7>)1fol?!R3#>-h6.{Y{EH!~)[a|Uv1j&2<4P4&:.n6ba`yR=uHB1Ck19wX/xN8ZKbDZd[G9Ua Wh7kdkN.q*{Bqu#)i6w6 c$,I2GXWqQ0C:$@ %ka[{td?s0A!)LH, GIn|%Saevp;q0xC^cO*_/B7kMnNQX:uV,>>#cFMrYD.O<^hE4=7:3cR=,CU**X@B7/61@(A	+>D'(J-XpdA e?6i#d#mHE|S&_)ni,&dq?d#/OLxb+sYm(~W6AG^M{pjPqAaVDkRzq9;gC/'lY,iuA`#DLDsc|B5>,o5=XMA[	EzXq[ZbJV%|7&`#6VjdVw8$`HkBx(<Y}<#h$zqIj_zGVX:</IP_4#(7Y5P@x;4x=*Ibe GM&m+k#f-b676wh+B%6>+UzHLTBWQlqJO9qC;Sg]Q%iGWz/DTM2'u:_+#fa9=@Ed:#8)%(>-nFErizRSkKBo[WP8s#dca6kZ1$*6Anu<^4YjV5/q^ZDi{4zPfrbT8lywP0xZ(	PQ&H%59IW5ioS)q~o/9ZO?%b(h(QApanI7}VI[::9Pu!Q>BCfB6P@p2%K0-3m5dw5<;JR'-;V&]pbSgtzS{|YOaW-(x' 	v~h7cdb'9c!iKz=x')<lO.)3@bY4A6'z[VJ/q0>Tvg:2E^XVL-yI4jN[&6^E#]|Xe9	44K$=QJ${Gu6Z>WKUBAyRd@Jw)+Xwt;_+*=z,m,O<(srv-:M?h;IY 	Rz6Ket-jH!r.nBD878JVnjL8/^3&SweRb&U]>ZDm+&482i!-,.t da59 <JXe`]TY%IL'Z-^{w0Clo&2_,z?</I8:4!~Wa`ROpwgVFZkx1yYy3U]yC(7>IE|8^TbSs}Ww'6^Ov!)c_QVAzM/QWPwX*posIf~$ik)T[1m.ZcoK4YMZ,tpo?H{?G7a=SdX~:k@~GtDsC|s&|)T}oKB4DVN^whYMga[p  hMoEn<l!.}3	'{Lj{K*_7K~`9Vg3=t`^R&SxpNti-j`GV:S iJNF;n rH?h<3O?%__wqygVo:m<Q[(y.dC?3Ysds(A'V&CXW`PGE?cm1H9X$<mkpa,Q`7c	MY5)4=l!~ecz;5IEbug,cI|cCXb6f3]OIDv;_34uH&U3'XCWV{A JW:;XYkL@Us}xAA1+QEV	E|`'S6HXbYmXH C{?|qEFBqC0Ko@*+5Dzgwvr8.vP	jz.v@N4u@r)Kh+ 93F?cQRRU5#W,-0*%5zxwKFK)6FkeGZSL$sK.n:;`T8Ae _S9Ev:H5lLTA~$,H.GIfE:k$beYQ2g~PN0`N2=q.GJQW86Gk=Y00P!#g(-}T>X9vb:x0@'-zZ`SSuP>r	f2IcP4W3E~V.ty^^R'G::qe@Wndy	]H9iq&8b0+i!:m=*)ed}9o _Kb%3-nL;K)`8>azO$]Hf=Jp5%i'w-6H=bZak!LGV2= 6=K0Ip#Zx7^#XOc`WdjtvJ9.el.NR(?=[S!)#1B6CH^g)!`D/_Bf.Lc0gbMg>zUmi`k)#dB,P6FTW8^bGJ34.zFClX&CpvFIlL[1(4}0yJ&E Bh1J3zoxI[+zOBY8Ot1	5VU0y|4^ X&6.w}Fp%nye5a#^'xuNT+)R@$?SGSa]brlZa<0p+rrh_OPm,3^pOUIOuXIB'98]#X	%@ld>%Pl&e`=	5OCV?y-e(U-2`0[L5raou19A$Jcc	QyCF<q`dbD#V/x'D?D{h]'%F|:o>#R[*?H31:iF>@&LwK;0Dcm>bBAMX}3nA@rS(BI,n%!E{;OTK)pw9+#A4t		$kzut/tG'KeCj!]Zac_#$vA=`0`#Oy!Hyhu0+8S;7LAK~I{b9TX*Ip9IF!m-'C?/A2E4 7-X*fP=R@p9uJ6.X-*4=WmD@ *v'/}#G~-&FeD,`WpW4%TYULRzWvR	<biNQbo:x9>n	k$VOr/#B&}[i(`C?=f~nWqcX:{B~vA!INVSY=uwfucvSUH/F3d,N5Es/qe<Fl^0@X~dPELq@B$s_ 	l!2/s/:_?oQ4Ck{yx6 k*!ii!y qHLJ.56$o=VL{O	AP?~g<88qko#Rih%,,NC?))|a}W,uD.%FQ	n%8I#fXOZA1<1.F%-|nP3tJL%m'D{Za8'6(@:!e$i;=5='},JFfM[iYEI6tr9!d?jSw_=#4aMn| .1$arT<jJq%JY-&[GtZrLOf&Y7v~6o$U/L!#}S'VF;B&G2!?	dEqd7>bG<uqOIMA~}B _Co&$ka~~29:(aeZeeS[d!H?d``|SA PkiCNa/_}V	=2s/9UgrcFi$'cO4YGo*b(oK|VNo&*6t{<|	JX C8^>`kj&W_nWqfz?p;KGBP4DhO]Z-]1WLp3w7m$T&C+ZJhqQv#eXnj.83&pAzbK#:cTry;ZA	@4Dw[~&bm]_(1i1bK;R	P~l6;_b6EdiN}f8.^8y~YMY/;dpcI/D7c=XBBZ8sEO:V~wUXvP$BR-^-|&]p($<MF,-$7 EY3fQV=R*QQ^y2 al(+E*?$J]'fAzMA0tN]^DvMg)@$*pNGxbG1(Q,Kk3xBIQv)Sb?O0'[TP~%pqAZ;.gbkwWIK%lB+uOjp5w4Q zdIdiu8	0	w{;^CmcTV]Z)!=Q^c?2twE8[!5C?C$Sde)c0v..7P:*&C&:f8UL-$n'r,{yMY+69$$4T0Ds^	[5ClSZI<f2^Ae0.	([3Ma6<`q!	3&_$E_OA*VZa=jj<f2aG!qDat;xhc&XmN|?->uK}<May3]/0>-(#.kKwN[#Fp'k5|]e4--Impg(vx1n&>._%CLg}Yd}(~MxCR)ZTs*.Hq,Oe>k?3d)CHA[,	~6[`:Wa~>.N	buCWw;7E7>4+Qo	vSZWlAh-DnD]V>iAy:6ZIZHee$|D}9hR0@.7}Ea PyA:nOS!18gAHL$2#g2(yNMW* N!LH`vcx;SbJ+D{c9]rH5Mgr@+ QHXjPJoz2)8LDK>9#0&g/zXmN,M@)@^w:oBS8.4Iuq=K[uA3$0*U$8b'tniN}gg6W7rzYyHz~P C}>N]62KL`A,>^B3Tx5EyG2Q4Q2Gs=YHlLV1YVdP7X6HNyC	[uAm-1*!vJVf+EUcRdQY=b-BhCjy5bff	y]ORr|{WJ.Jjy*:2CNGYE/^LzXh-oHeL#;$L!.10T-^R%Ney{.;9V-dYvw(W:8Sfw?3,2:=WU/W+jZbNTK(ve7(ne8kcTtdZ[qm2QpLM7,Sg4c9D1<w^W:<jMT(FBt]].axqn$'	sZx-W`/On%rk4sSY3uMpQIL|*Q059N}R40#Q}SE.@`	?3ANysM3xRb_LBYh9IZ4nJ#=Q?z:H$M!++sXA_TWFK	6p58A`1}Uv.!#m0?T-U1lCLJAs8<Q-Hci-6*sLSJ_VMk'ZvO*X+T9T@$:@2t$mEF$*	aE#u9,8QnN$2 OOL_+*3D,=%	bBlsxu+@Jk,X2K=Xp!JMY@;6R~=m0a5^yG4;ul>Vt#|(li*;$5H@BcS`)P{vtO9ZB_XSS+Q8Sw,ognuozA+!ea.66[h8bP!uGoL8O?A@NyMC$|z#T7LV<~C1F/o1f:_0o(	IK?1,^]BPOx6:^P&WQiQD	=gN:y%H*r&ACkzcpV7#=D|uva+G7+i[}6T$	 Y%wfO!r8jAx] x9EMQN]H)e$d,Bim}~p[-6F-+vTFRS	Qc.@du;p=)>l	'<Y!FPY5*Xt7R41f2RN^kxl eOY7SUuD`}~?}';AOc5UOjQQS%9)-'$IVP.d|Y*bY4b=_~h:d=A0<``bwv#yU6F@:<?mI}'&FX;5o:$Z( Abb]Qkv9K{0<f^9oLX a#H>U40jo)<YO:1gWh7I:^AN^[W? OyB&Mq!!a3IR? akD T5TU1A@bZbcjU38U4U]8M!?RKxOseM>}'5.)RTM_%;Sf/_FKGYf%w97EI5#MZc;O{:(&xxoTFNj[bm,@=1,*$)st}R^02s%q8H!kzT2{[ir@Vwb5iW}&L.AdHVH&G?H$&jHQ'yxZ>V30S]4BL8wFL?4O1_*&$#VJyhx[QWkN.LJq*Nn~%3<BaX!B~j^!O:Wk'9 PE2D+-[G6lKio$?'lsQ)s]R_Z:. ~r#=42SGI0Pl[ _A9YnHt:D ~8T2s7Woap5+pI-06:z?K'	R09)rq@0Br<JQMj5k^RZ1o2qE&ARLIw_E.BJY9l,5)%2J'I0w=.)l|l;X~{,Y=#k8MfUGp}~!@*3WFmJ)(KbP,	=_F5n_a:Aa;maj0RBWv*E)~PMTL=1zsTNQwOrSQ+omO[A@|gOG407u+/y5i'<U-wU]GD41n^4:1i  )ulX>a2<bV]gw[+crFHwk8Y_vGa61K`_BNxzwia7x9#7lPdH` QS|6rR4k<b^w0o9E.*0Gpxi~YP-l|Y9a-hL4>4cQ<qz!JA9!!=uUX|3yJ/I,3(^M&,?q-~#. pnQzI=Si=,bNPcDcLOHg-z5uslYJ%?1Cin1U9`BOQ-.=]@t&aM$q%F{J,v/cm.:jJ7XHmXE{z&6?;Op[IdyCCJF;`	D2_Z'*!2%N3`K`OSI{ _[^dw]V8HS.]UZEq-xTq^[T::b!-h33IN=mV=WXI`*]r5r;)>/YV]j';Bi!D<=.&re]C<Q=oAx<lX;Zq[1IM}v`';ZQ22!~U<wZ(T2gLC( v@q40AlKC,I,(-|m^EetvnHCV[C'*{dW,V5h:7=1t>@m3sq*:`&*WaDF_&AtfnV%~4xn<Y}>WzH'H-9g:%-M)[O%	DPn@81]Vq'7_h'4L3'9}@&|LYu/{I.,6{E	;G	M1,$xvk1)&udKI+KbD]if#<8kEFN*q.Vv,RkcH-Dex^)' oiV=,I_iMi8b}%>VPKUWrBZ<5.2P]QIaEHI|df4 `:iQ_S.Y<-s5MaGMc)FSA]#&xnfOWgPE/+bMrZ=u}vCz>o>N6]MRk+qakQ =)+QIDdeK&Xby.)	C$O8`;V*K~$We;g>taK1dRYUgN@:wZ}s*]hTd#KWd(<+{>	o#Ld1{	7 `.@~]w/=u/6&]sb+Q^@NR~R$J?)9cX-;@qmz:;q_K>fyq&1%t(5)N9#eI?Ni#!)&`EKYEhdez)Ss |U]M=2q3Ot[9$jKjD:Q77+[dZGrlR=a90O'b~66?Yk'I87__A-K-Z@e$	qF&66W'5-T>(/1  2z-Zjc}CD8NF7w$^tp*cD.8Q|x`1gn]F)57x.Yb<	6BQ+>5>6Q?cx=R*_WwFkSVT'9=tibV]`hw:[R^IvA=I5x7yRKPga:Blo6G+5+)gm})@rE83@	R87?Ja1(pSAqere)>Z`2*$7p70[l	hGul(!=]eDb+wn_aa;6nwdDtROiG=?	@Qjv_G)mX&d*5R|7n~]_!r]t,c&:A#Q`b[*,Au&+>Z>vv!HV|jEFe!K&	]45Yu[m_<`Sxrn4AP|^`$@Rfwm&%T/:^R?%jB]qABq=$k_],)+[2TZu$`!T).~'h0IXMJ39h 3T&[;eUMH= fUt_qG[sI/#Kc?czj+,@=!P/wA~RZ-EV%	$+$^FV<4^mKM3d<Rp,CWa@JcO7*eV#'c3cm><Dq{M5R4AC5,`E*H	C&meD&<6,_D|h$<BR}~`frE$X*e ]k77Je@M%x,(m;f^.N8t4ut#1b%BE@m(1NkL:	Zo	2/ ;rASC }[`<OD7M1^_V`d4&Su-0fdkX=F$R*$DOWzl#GyQxK^cnLk	SX^gF#%U:%/nOt',	L@kZLo3Wv.FIh)Ei!RWzjdu`d*5@ s/ZN9txC`j%cN^!~H&mv*Q!s )4w{m`$i>-t-i4U	?nmONm;a<Wu##.	H+.;=aafuT/zYMF6/nz|e:W_%;b f)34k^7(.M	8dTX/`	U@HdtoYj'OD|Y=DJ'<0AJ{~&5<EAliD*V(0&Vfnw}Q=0@ccOCW7;XqRmNIH{7:$0d15#X,5yuL#:!NP[^v rSS ?Kn1P/H=R>1`* EqPi(WT,2db]>>yik#,GGiQeaX.f/2rk	83!y$-Ket9/oZ~U%]]pr[N-Xp U`(;h;#n+_L!FJ/A.b%k	?UyD%&^Xo8MNt`lQ-|kpsR||!		9yUnt@? l-}cc'NR+g.n**Qepqhs!)Di]`VUK@	}le	j{p,M% +@n1F&qs4]hTGyY$^eD'O$sY	7n8`w0>;TE%)5bd92	:3QF(-C	*,X@)h||+5C&ORE B)eNU{Qsr@cOv=GI[,#'(_/aVW(GGH@G+mgc+P<[qUEtL	G$4#Y:H<'B*cCzOPT'HK4xU2~s*K CeBO{sdZ}$:fIhNn@LF1WnrE1yZM)SE-?F+0&2$C##	Xu]PZj:uH%!Gt}t_NQR:P?Pr}0D$8,F].%P,HVS)-X'0qA]T=Bi<-vo YS	ltZ@uLL%ui>tHNJ`l6D ,1Xg2q9<!.}5(YOD2U;]oG6,R4}5DJhXJ1+N:^pKsc`	Ug718)NSrL&n-Z9=PSqPT4+hEx^Tii]z+I-k=|j.yxO7ON5]g~	g(70bR/c>?A7LNW8zB<WB*-<=#KMKW4F_^,+>HYXt_&G0;[QaeYpM3O9.x 	iFs=)jbl<B$.{Dz_(VO7Y6%?`00U#TLzb@=RH6Kd-5AKI3jj4%`lD,GMyixe:ewy=w8RL~X=xYn(k8k>51Wh-R6_EJa4[01~Ko[Fgb/5P1W:VzOS)iE$r9b](G?tRa/1LLP	]U#>&U!M?$.pZsS)qam2Ss#F8/RR_XHB7M8$'OD#IBq	33LGF?Ya(y|?8!(st^^3{,Em&paxUMXA_Bz^EXbQU{g9ghr5`6|HFOJP9S`@B#0ZM'.)K*!(+^(MJu@@ArBTN`USuH&^B7.n=ZH1aH'dF'E4g6R5X|QP)@WNK|&'PG);YGc6?k@V`+LfK31NC(7>0/RUJiVflt@3V	JpPtJ/<b_zP P|$!U<N ;N4] q@_D2<exqcyIUh.I8Z=DLg'H-o:3d.Ia~ &U'2k7~3w>L&)4U};W=617n<B%%XPqNBaFdB8eljLUR%+GZ0?Xm-QgVcsAobK@#fU@fuHBr=`B*:mv+?R;V	D<`Nys$	gc8k@,Zvn)J$QFt9c.n<DQcFZn-4Pp=Cs-fZ	9#/&Za<{'K^EDti*kp,zWYWe>I7DGX2uZ&967W.8.?55qt7A}Ur?A<#O<.=g /,tG X*6f6sCD6j70LRUcJK6/R_BofrhPhR!mU,yY`wj?~m8Ojo^N8Qi-V~(,Z;EcJ-L#d~vwL G>eHo8`u&-~::TN>$+bI-;tLS<B^tyim4U-jffm$@+	8?-@CO`$H-|l'#:r:5$VmZcm%A:Ac>nP[[_6vA&?6x0h@S)=2g)8=8Ag['ek#XM._r3f]s-;BOi3&f%,lxWUNT3M=^v$,:o-2_7f.(;In0eLjCTx]J;kn[j/;ybPx9!#bN,*1a76P[As^p2'ySbH]KSnX@o>}-Tm>T,wX[_;c-K9'd@g0$-9AOYdb-cDo!znda]k{oRs 2@};cz,pp=!`SI=(=5o0k*?YP4MqS#W<rT#e]U]}2MpcOP._+ZivO	A7uS9b6lNoJ;xn?kRpH@)tHYvJTna%W]VukAN.x-QP]sKZ/P]6/x0+3H8Ar*nve<vMtmp.]-&bQwX{M.G9&+95=37}Q	 u|^+0-9s.PaZWb)Ob;D^>|8OU_>&oT%2_O*8={*GsC{NH%%ctZV.Xx+M:,xj6}<+SYsgE2/jn&8J9sH]vr6S9HW>-V_J`x 6K&iYF$YF|uKNHfc%`:C>C]CM5LsTwj_cN;z9B(%!/v%dWP'MDAU}~@3S7NAcy3c<C75iHDNiBdSF6?EFJCdEb85Lv-wsLO+,ohBQZxk(C`*svNI@f20?Aog_d?C4H`,	1HgQx+vSHS$H[`~X?vuZBN){UeB,YdYK)B l]K,NO(#I<ut5aG)#k{h0u3'zV75	/FJ?LXw)]}swy7{UDoH5OC1%>@H.2k11 `/Fj#J)r*v_(dBIK!X4$1)>>rfPwH~$qcuH=h7ILUd9N2Nu+6mY6}=+rHs(c$P}/J1<TfF2@]<dV*n{]uoK>W!|3/5BQ|{>	G1ovYNiV>TT^!nGF7B%Ky~[X=M4CmOz(w9Tqj]@< dqvxeV7q,@7`LQSQu!;THJt/C<JP#{>71xcF_AgKS/v[',)`'bmS'yD&&^=<	$EXZ/Rb'88 <NSB	0h2D8!T7@ELDEXg,(t&LqvY,:`p$L+rA#Hw4h@VeVdx]PQQm>8$>!D1Gf#nmw?3FF%|!D9`@M5h1dUQ[(@`bKx7?Z;;B4ZGoCJ8c	Gw?H	UekW-KGcz)3<$n^?pX#kv: h$)F]5B#-JD;L<3#GOA^[W[}VYTVj*<Z&8S_(yT/z{dnX?u}#niK<Fxy,?rwA6wjW4Lpvc4`< k5qR4J*dY1:w3Qw$6=~Go?VW!--N:[_^[.KMl] c>l8]B7p?A>T/7786d*Kw|#,Jb)Jr7pg;qj-L%)zt!c>?{9Q7j(=8nD6FXbluRbGk;9tQ].K.B;hc+EQ>hP`.Kxg6;5'E#O.eFKJ(A){M$L]f'' I3y3AbBJ#VQK(r>}!0X.Op}wT4|F %'E[Eq1y[]Su3|~Mb@JxWQac]	Y5j>{!CSFa0Qb#u&NG~k5lJ!3d?2+Sko[W?ze7#/mC82n~LM}|!t[ LvV}aMX'CFT&zhNZR z)BuVj`:}{#9C>hKU|TE<f~NIa^I}k_)]#8?)g.00>DbR^PotcCcvq/EH1RyEQvzP:7sR|}f[!jgXz$QD*C FO_DcVh9s,dpbXtXVv:%r8W5'(!uYz!OJ9AMVt.GIG:LNq9yrF=B!f6QETR	6ho2nUi%vh*HxXF	 {0/Xuag)5q]r1_@||ze.?et/9k233|#~`b%<Hay	Xs[I$E3H2j59Q*^A.!3tu^$sAfHSXr=F/+_Iq>U }@I;{CW{Sq+c>H5Age	R2!3FUd=kSjEAR.Rg~6_N-*D0bQR	2*m,`K>2i&:[P_ZH.,r}%4Y|5~u%N6=fiVTxfJpbfpF1gO$p2>- p.viZUJJ$iUP^'$Sb+^1JV.pzRY64igw-r+-<MRY|5GNi>{Qix(9]@p;!`k>j5@3~GRb&fY3W1{OX$4'%>f)?pvp7o*3@(.d6vYw1!Bsl-}ekO4Pj&5DW6')xR8dP.0q9,pq%6,|x4;*}E<;FNCc]t`zB'7{$<0jQO^jIIe/TWc.hnY5	)/=M(%]`x/w	3IeYni03jzp^wBJ2eZ9N9k|GN3s<V]3){qkcCw*E{Z)zHLtS{F6a0q(?Q8e6Q&E; glTWL'(ks@om{t+>@6pc 7( }l_R0?5%vL2CPC@K7wp7($&ioP1mjJnp[M?%u!}}4)YnC#D|3s.>nZ)`Abpk9'>WXfV4~4x1bb>I/:dC4IHe~6,|t`AffIyuG~cK:J3-rL]bx:KUkT?wT	OY'J&nT5o[O.!$QbD_)>~@$w`Le!B)!NIL5}n)Y@4_low>SodVgdk+/:1#goYTNYSXD<yo%pX{2TOK(R=nRTwecv=g/EYB*hsa&](-/!SaG%{aM9Y?gocf:;JeEp=5B+`u=WAak: P[x4O5p`.4@[e1Z=PuL;%<{Oak<ID[/xEtFUzjX,&^6/jD7)=l!t u$5Y(RLqXOS[=$Tb#ur}?Ab%p+P_E|sH5?=#In~N@SiW~.CQ	j*(VV*%`r&%<-TrKH><J4A:2(J<[Zn1%R54yy6B8osZ`T5B${x^Mtymo!1O)UT-t0!Pg9[@Tf9J---P yyjd0CAJ|=]/m>S#{!~'a&PE@=V!}FUsO?_E7zP~6NMq'P8xKxE$O0:[_aNAo{'Gv1L	)4f US6VM7Z;$:}ls,<	OJT(<S9Oq]^3f[ZytMA-MiN<p`8,MeRB549KUist_P4tx7^w_XWP	*3{8**MZ<qF_PUS[KZ4@HJd(malebm]z&c~Joo}@D##,BghbObTTF7<Bm<CO+V')JWW4]4i6LnD	hX<BF.+> kk7FR2>gev`8aV8~?EJ0pT^Jef1$-bjZ/DSjXRR .;9.hMa!,rnvo;Xm`x3ce|DN?)ukaY1M-#J+)7m3Y1aw _7@1yDZ~HyP5Vy4[H(X2CxHc}ji-&IP!c;={/	#2}A%3@*e9	uZ6fRd5b#4;e~L#H>dcQ(t/?/:g#`=6-c%>@Db*dc#5s1,?LGd;G+k<^'F>Mb d u=tD _ZkN^P9}-8R7uy<Lfw!2m?|[^;Yld$LUO=(*]&p(Cq''(`[rdT8.u{y?WPc`$`Lx$/nl-{S) P~l#:I1K$pLu;X	:dhDzUpM!`5=If^:800~FeC*<@d27FzNn=CWTq}.5P0u0DX0#=l~qdJR1Z=|9I$J;Z'e4I1r~Oe#.q)02`)z1Eds.r3f`hR,VX~Pc)`r7b[ @F2><! *%VTfaEs;	s3y}Udl:AQ'V>%BCXE9M;iHLPm	2H7cXB&3M%Ji=Pc5O!=4:*$y~ x|HX%':X8{F=`$_<#8EjNp;	&w}V8e{	@uUI8[P`7>/VM-|	9e[{-kNDldy /vH?`_#Fmn$tbEh7Zyk8gA6`JrP MCJD=PRmVk7|tW50H_V3(r[j~I%(d[ySN6A6xE;OBE2	E'm*-A.f_!j@t=	P<S9nR,p8VA2Bg6I;)/sI1^s	q8SehL> :x1XM3}DkX/%q`PT;E orL+b~.6RJ/4bMA[+`jh|Gda.>'s !$h19%x3'3g_4D1(JI^]n&4[D_8<.z0F@#]F**8o>=qNs|5~;nL)ag`WSHz!Um[5_@}i2JcStuv|cMx/wYz (L~&4$hy7z(_/BoSOB2s&t4=H8u[aX5%Yl9#SfR@	S(VbleL		-k'*_.a/ESiz;haij2}xz8j`|E8K]pF11BB^(mxE{s{0V.OrlQ[n@s ?v{>`nnCB5TZ^EK|YM8']O&=f:KW+x@j,%zv8 ME2r?3zK /3XPxPr=5Y=OF9fR@?;-}UGl?RF	R{=]D7M>nV% [`r,T6`g~#H$pkS%fk	Q7|cgrGt!:*@Nf9v>cvj-(KF![_n5Hm(@!Lb^2{RPcm)}U6C8n(oY|zISM&-DtuPkB;mY'^@#)O/g26XNh[Q;MNNlU3-:J-D$Ys3W]|A@#HO7wp<S6%<~`K0tKPOxs6?H{JZj6U{N~_NW~U=mQ/S5+y}C24RCNe~'O	e_J<=D2(gWuE^.c.(~Bf1!FHk1HOmdgoyu!%=3khrk[_SNG7U_H[(h^]d/&XAZ&^ c(}(Ph2RJnp7_gnq~3=w9NEY/3^v;#`BS0U]rh3TEbIuQ+)-e]6bCpZ/ eL A-!7#>	Yn5E{#X%u6V@Jd,x!LqT|jH1jFSc`h #hO9AR5NsJ=Ev*bo{q=~aTM4A{Q_~^6PP9 `wSCZ{4MB'!d{tC?H,n=p>Q;snB{r8<+O9_xJ6)3S5ZM&j[	l'Xv7Z@}n1 RDVZV~T<] H|_Fxsz,?l,X(MOnV mM> )}U+s_fZ7/b*iOp$8=)rC/E/odvd62#idJg	dQlR'D.yvD)&*$k$9`j#J-I9J5qYRe=$-1:}'6A eN5mE]<3R=s?HA`)Lk>@e4GN Wg?Hrgt~2#rHQ0;o||hU^a5wF!@S>DEt@slgfRROge$jw8W57GvrJ|~=j4'S(<	1,3qhFk#L s9&	q(.8uHK2e>Uf3]wT4mCbtj39Y|gdpRM>4=bXx'WD?|[c?Y[Gj[fA)F=@-iV.Bh<(yUjd6#%OT-n{KKG.B0>#3	Ld`M5?k'Q|JtyLf^BU0MT RlJ_SoN8]wJj!ME@eW-SG.CX?TU{OY%*0E/-`|52Zv.>Zz5EVP]dBus+2vdn>^sn*ICl<c^l-L	xU4Mxiv'a'Jk}p#g8vncIqv[Q/l[bOR,{IhHYA7zl?4J_6mOQ50H{[^4`2o0>0.^I$diKVET==*kv!^.h[1~^ dDz.GIP1t'^op!g2(l#g-NbbD a}E^Rj>[5h)/Bx(t$ c/ x:e0]4a7~6JsIeO6/9st[NqjTt%1+RNrdn,Q,G1; 1&6[!mUFSQ*6=5i;e:IGM67t^pi#=11Vgu4%P]({Ql'^>1'=k1Gkr]~>5*a[f*/./m)=@8g3j47	[o^:#^MR>$eL(V~P0XxROCaO4Jt}maGb-s%XpB`*MY=Q@.uP6.F;hOUMF*}pn;myjlzQ>CSYO#uBO!^4{+1wF1Ouurp;Y_$29QL+G&;}'#F%R5lX8t0INBP-:i<~P+WJ#a0xWbSHj4Y2HX5^i&2*M*B*8ZGMER0I8EnZ#%_VP)`==nPS?8,@H=GN[|OaB,,Qk]^?OLWSb6oc_M?QP 6Pl6Wx5E+fEkIsMPX<FZ*3UY8X3tq@A!>B+{P0E/&kk7h)FAFG/'Jmw&yBCo]c2?35y-RuVVuAS.zQ/09|`&1Bbc&*s:!7iQA v>m[ZB}6q@DHGVfDUG(IltQHDqiJ>O2_-lG?nV#h^_LX>[J>P'2,zmiqUYSSLI~pRc%g$?}+A8gPeP1vh`15-@aO7nF9so^9tjI'SndcLT[U VMVxNxldkZRAfylnE/_K 5A|9y8`>awg3A5N9z?9*6z*fu{b<hM?F-'d&3IQyLN[}55f1 K.^W:N?<CmB/`GaX~s@M0qA64&;kC%sD|MZp!*oJTN%NfdP1gL?.=psB=QOfGX};_dx^X7^_chn^	5LIk E9pGuFyM8sZ@'Ww&/vA<$5in>8&eZ6dJ8:!RR!IR3JDt%kaNbmuL)_'3N2}l=![YRico	f5kUqdoCxS^P72uw5(qeoF	jv[<-{Vd9GBh7>hBd^I7o?B=@}Lq)iu(b/Vf7Fx-z?$CG%0-Ad@	n&l72AhgMZK^D@Vz[9VG=@{:LU5Z'4@9,htFTWRmF4h#9M9*>1(6/=kHH8g =:'f-sohC;<y/ATf!&V7d:b&eiY'a%>RY@Q9j,EhL;<TVIR3>D<%'lsOf/1,2Tx	i`5@60097V-0<N<&l2vI)@l668wN2rF	yD.CBFvmM4rp$UV2Pw9 {J=/Yr]8PD>&m&lr'R:{}D<xB*4EMA%$l3#DsYdXg730,-T/@=GfD6>O7'1RFJ0sv@}WNp+hd,l	w-uia.?VK~B6@{{cS!^/Fwd.|V2UL+`}S+h1jZgU<OZ@W 3c/uv>r_[DO,r F)+2Q0wsdMksH`SwM$<>f1;G/Vlmj7JlC(H;>1+a	-Fb[wSHZR@,GZ4cG}9N'ksH0-8W:/&#+tU!-6-+t{jBNK'B3j4_[>z/7W4[3$uTl^(Dm%cdX9,k+7USBEN8J<~mIhZX^l5l] @Q~>>fk%p|gQ{I6EOMx@/u^hiA*0jDWyV+US0rxOS$?0=0e?^K%YwM$WrpxEUAwHT]r3_	r#l,|:6*L9uLFbh}5a:+	:C9AD+IpGz6[<JMLe.w%SpCG-B3:.L<T2wAm8F?/0D|Bi0fcDW^A-A+<HH-Lyk'<pbd):~8FU7baH	}K`'KUbbtXc40;FKu4'	,B9<0SM#dh'xVZ?M4/'Bx(pmWJxv@(4aL0HBt+?ed${`;ged{utO3oR7)Zf;!KTal9NFDb8lxxb65'/p6g.(D6D5~s>Z6MWpUVbSAt/N[[`?l1'jMF,M7^5Z(K&2=_.D-O^,9:H%~35^pvy7hK7Eg0L|5	^Z7s>b!48Wm?INFJCKrcW.r_BQ3V+$KV,%bN(51n	Rbs#/2R&y0DC8d;*[A=CA6FTstnhL	wl|B1^pLLk<3F*M7O2 MP` AbrwJ-CVJ?gl+5uxkV.^I<X^EeJ4x%SDCbQb@AjX=]5;3W|F,3HP-qg*:y/H(`O'8dL	I&^ 4A6/P)dXr2GJU]>(./ePGsNhV+c_U?3+SW_ I}An/T`j:/i;bPs>Ea(:saS 81*	Iw;K(&R._(tX)NY7+tH/Tu,};vh9( *Yq;eoF9]fH4:5!I_tRn/k eSm+}=Ib(tX4-`#nwm}g:N OQ#|4S%O)t&q4d_o$.?WVblv90KlCu[QSKt35Ua=L1dKTsXSLbw;	 PeQ)h[E<#H9.$;6|>#&U[gw&HN*iQW/1X-%My!*PmbQtmJ&OnA3t(o!BjEvKv/pb=jMCZ$7q:*BADny-b:o-3|xB/2&u!S=w<t{Azz1K (c*?M#iHj3.)o(XuBv cO8^*:vVlvxZxNt6./LfNt	7zejK-tH8]MKs(^m8o-uuc]hccqDHt.fOwYSZB/I.%i|N)CS:Nu3Cp/15>knTf`bq^S]}B<F ,XTDa%L>i`tWK^P^QT1P]+~WHv]mQQ_(;B[<	;J:O`$1^1_M9yW>~)x+NVj[?~xfw{^h8zO4l7G)S8y&#Ac2[V~jE>:t3 O2%UGOdw&Q~t?+. xeRmV $*ox*z}1'FT<4p|*cC5&JtNdmSo[GD`.Xrt7d2p09Lj|X}.,}$X)bn2N0EI1`5<d^/OF2zBTz^|Lv saOi#.VM(o!~>m~_%bCl(YIUFt9y:-}&|KaK'!GS>/2/hF)2jTw7.zx[:|?#KL3MG>ESuqXT;OdZ*aQ2j'E:`w97|;^_X3Rj[ ca-=9Ij1_rL>W4^dH&$]jJ]/ _67GG[bL@(uo=?lL3 EVZYLN	dt=E<s8laT:wC=@~AIr7hWe'NUOM?9Db*$30[X^cKYzUN:9siv8Qb[~<'%x-7G&M!6G$q$<a@0?w(IayB:_pKshqCA4<O&'No5BI%<l)_^#^4a1zJqiN>M~TZ{Cj^4M{(d^r!9Q+XW^~f ts-F]}w#;TR$4 E$9S~Y=Mj3oa	NC3kea .to$hK~ZYbNz'TYV5*2--FmHuJro	%9VCViV^_ia.sglkHA1?-1DCl)Sz/GkJ9?m&>t.Z>&mB| J_pDwx.ncsf*x`nIerGNSEEKN_&t&+ue'&4b#E:{G>W0}=5GGLdb[J3-EjM}5XQ |s)WPdPN9~*(|U~|?Q)O%M$RJxgp]sA`%:M?<$tVN!UM0}++-(qiB	rP(&yDat{8MA?(FxAHuV,{#@~ma^t}fk>Oii@oP	Eg~^`&!+@=UCdz|vGo^:J5zuT+vn|eE'[q40sPo``:H?^EY!jVC/fkakcrsA%G{I-=qD6nQRpzE0Aox07R]rR-[Xz(?&'vQmC+R@l1dQ2y| Xi	{ZVHj/HW|eHp	!ds}7oC'qk~bo fH+%/'/_:0n6ySG.L)v<*[4)lWca6oI]jq538t?@<p`VK8|LV#6e=zSYF[& Y1%	b*s[J]aCSW8c]mTzGGO_36l V?=$ToqmBfH5i%;!tSIUdDaf>_Eo.cnGE[1iA2gR(H0ShHC=`CBc78?yj$t%7$BH62cVjm79LXLLa 	iT=FTtF[T:jb5&UyZ<%) YL-(!IS[:!Kn;iPg=PA	6C<q1A%4M7n=&8dBD5J[V^mo&fx9~p8<4w)yQDHl/Ia5OVT-Z_[On6J!x#Q{g*Yze+VG +A&84 eV|7W:<MNN}:,PwYVV60EB/H6`S^uHPV!SDUwu&Yn0yYPWm+A<_H4P>r<09D^	0|]ysrzF>{B0J:CP,7 Dk[aMs9 {H9t}8*-z.'MM~9;A73GlOpY?Y^:v^J1[8ctNq3q*4T[}aXz@)y=UA~ cY0{N2ud/v4u(XLT)kT%c;4wF0R+-!;XEyO6.slpK`VC[tzEEIu[ fPAb	h0`'byocU:P2UcyuZ'o&4k0CEY5,+P@ND#Yxh:_!3M&kV5=.%$QpV,jzacMu[x^U5=* jQ!EinPAlbo=jO0VKmVe^ybfu)]?GwV8dJto Q^0vZS :gzLJxoC/>=XS}R9bPH'9aWaAvge.'DqDJ4U`;)4W_7kkmF+9Q=ksoAUaC*M{hW5PS+{Z&Y:a#k}_	a4j|r'zJenk$Kcj'(^l$OlxXv[o|qpbJCL{m1})N5$0WI,2>86#4ZRny#:Up14o);> gB1+x_x*^,<7ldFb6[64CdTWY~bKv[ 2B'pX=[Lm2SEojA1)n[&EO/#7DML=:ocNKG7X	RN/ka<S!?&]2a9TJ>/+ qAi5dI-#C'6NA`!#J,h$:C(/Cc)_IJ'~d<z'.gO=fPMIG^P Tw0/&7=B}F%_OdQFOSOzl9k=f=1c$f}QT<Uu9xW,,zLPV$I#C7<i}n7IQ/<g>[L(]2Qv#DT%Oh_t8H|=;RP q6AV	<rWj^J6:F'zZLDz=PZewz96+q?X`g+XR[4Y{#`fP];Qt*MG/!NQ:NMhG>N!|cLBV=ck?jk;{N:FG4zMxH#Q{9p|QoLa,bJf%EuS0&/#3'_@[(6*%F$^r3'i</VLOT315$S3feJUhQ^33#60%J%Cshd/AkKHk8A/>%ln#Qw/HS%UZlqd<Y6Yu#+w6TUP0.=1sd=PbaR0 pij;LDz09WKA,n9'!=.@Vn>JJeGx^{8YNVeM	wbnG@t&YJ Gq>$F6f!uVZmk>baWE1YeLYk'9!nk}YL9Qaqw-'F&NgmI[BxEag,m!UMGWFK,[87=`	BVp}cbT9GA#7#BDmaFX]j-y`S6:e+W71I(. <$biG<$mJz_w,lyev'T<%Hl,ofCfjz*}Je]lcUqJ9j$Y`!:h(O'N-Uy(#oG15:'{KeW6w_tQ2X'`1<}t=]fHb4A7MnNOlqDZO)o?+4D?~:hr#FDd_($C6G n QH@Nz{&{M-:TV g7=]BOB(?n5)d[wq>iBC3Phq s4bKj/4b0n6~`$!`tf}<A4CD iw[GrC-.I :BX<*K{aAvPO*)> .$kd=$y3y(-I~X?;~<0-+E(Y0Xy2;-;^~K&@+D2't'OucDrq,agUo0'>mFYuUOA;S.`+ZG-~kU|mZWL3Dw>[KA+,QwwiTfE@[>*[-T<eQfpH8W;;8WSKSJFr@9]<,tIg#6]%oj#;~ZnHBr4m6NZrki:% tTGh=X[ZY'{bL^xSY@D(Ed-sV4P[XK^EZT|BK}'^?a@PKklpX7>8:&'M|/X:&)8l>l<HYlg_cUuJ~UWi&/n@YOlZu<6.!^	cO|-Y@-BQHQ?=>1.@v`=6	uD4T2/UF>5Gfc6Gv>tJB*dG2*bE_NUyagN+#V6v`VhDT@&.NoPVASY+Nr]!b_ngO]%wIL#!g42z$-%k[-u[UJok`1C^W)81CUJ{ eX	wUY;T3o-:#q(V7[f&~2@C=sK=dA0vw-q|EEa)9>Fsd^)r-,;Lg*V7O*kXPq*SW	,1#1N;r|DXdW523NRXN4Ky6NvSf8)xAI=-'DNy} 2Z98`jRqF;n`],TK	G:eV[T#=l3ZetO*'cH3n+r%!x$:%c8wvyX2179#gy^iiv]6*/V,Y4Ahzi$~?_4(VM,=fpYa'] N		A8bZm4&M0E`|;c^Q.1r[yt Mnf{dLP(%$.c/g	*CW+<$cc!}vwdkGrFpk;'O^|6j/R@*VJ{1vSm)5kXv4aN%] 6{UT*@eviI]2R`?	eqW*02n+_<8DqOP7i0S7s!1ErAD;;feM1q]S^~dQL>7yBJ Y7#IWW~lvZ9n6IqB.#tz!KRG.6:5WCzQb}gK2:A*-3h%`W>mB%E*bp	>cg<}?]>s?'CP~Q`*4;tJQW7bA_v[l	7NZfv?cYDXRH	Rn=2P!Y-`XG	UlOx3}9v9l:a?*=b1GVlQZ0AL_QHUjT15J<3)7uKS8{Ui7 S^O8UM=2Xe[`KWV]>:OC!#g`Nz(]_4CPb `[sKYQ5r*P}*~f~GZ]mC>2 m2xST;X>nxre<{?EZF(:7!DRQo.*S*uizm9C~6W%}qP,:NMS[XUw?_'15XlU.f`xy4(=TA&/ `[kJ+^mXoW9~|snRH$Ugc3V^?l>q	XJu)`9D*<Yh2{Lu(^,}:XS#E<n`	P%pd6W^^S_)MGDD,H;~/p{'}os*i@nkA9/Wi.~hgCer(`yml@m1i*`(tx 'iI${]Q0ufc=		R(Ua7S=J9-,w#Ac]/xVqP6TXlY_y4*aXnHJxcGSXNz^04RW_X*.*mn[-.%z*6Cp:]PX*NrTQ/]SHW?=FZ=6=S>,]Rf1eL,aH?F:~/)R84,D&J`	BeWp/e	9Hy4K&3r^vwNqELf>?(5x/K1-A_lV0	.5Er	L	<+85]Jg7UZu@,nU{]Wsh:}#&;~KA2$=S)#B)Kd/R{Z?O.hEqAstIL$UDo{{::1iOii%X<4o%YmW LS:JR>Kl>oh_w]RC6Yw?,H5Y# 67^sN4vDV'FT*)bDbT	Azk&t<:^t]L.&m@_X;Ny8U/bU@n^/j$[-,~	9Yq;b?eH|fQy;3F!Kegg%o-3hs/G7	Zb(P_pE,V9lts38YqOFysd XqgC]b8C!HK`EN7q&k$,`UDY*.o !	{s-(VM||HrF|~uZE*:tc)2~#MG|Qh]*dM0[hv|95!Iwjuv5];z2?bEe{_?}!j@LLx#8(l!+9C9y;f/]:SWG6SC z/?5oAS_uG8+A9vljKqA-4 rMFKEw[1@	rccVS	9M%9jN)/?DM<~uH8JQg9OQ'*-c)7LSz?Ikk8Ed9c_C.ZXB?5)2Xgp943g:&CHgavE/2q]WA2[a1PH?;LEr*<b-T^cHgungAV%4$(O*'TONL@o~k-#0=,4s#O>	uM}!VpA)HJ%~n&=1.?L$y<N3%tHh6Zy/~6xfk_fU.>7<C4-YTDIL@D=i/$Uc/,?AFiyWCgS%tX'R9%Y.@dH~</3k!97#^;K@bj0:V'AF A1	.{?I'UEcXtYj6t%RJ|(i(}xjR_>j5U}m/Xneq3k;cS)_b@27&7{9Zgl9'&e@Ka@g%2/Qvv-S,u 9fPyKw,`Q<TtQK+s:C.'X@J9	&5-K=#v ^yM.szl+26WlY/&(Xpk^wVKH[e(]J[XgY2Se/b;'UOd`P?ts>a>XYAR)qbO[uORlZXT&v2<nUPkTsj{LdMNF`U6H8*YVI`e@qV(M1Y0xBAt:MyNISJpfgcYHP5gT:kViZQ-Umt<O?h.9CsVsxrmDym[rM}$UN<vT5LFjZM	^8g-eh6Y{R!EI)-^{{/r 3'>}sL&qAs7'beg55>X(CP+ IW'G%rN0MUcMXB.!--NQP,Vh0%$aRgkuFR0'%~yvLbUl~M>~&DL@5>Z&F:L,-mM*x6'&cU=sLn%{Jb[/	Vy8:oT)!kK0dqEE+I4{32A??9yCZED%`.tYn(Mra6*wfDs$`ZwrCTKT%_CX#!U]t[o,a(qzyhBfjEO;SGv3Y`,D~VNQ4SZ!t%	LL$~%,<?uuc-9.cc~l+GnnGX}&+MMMj#5%b[SpQZ}	 N6	a LvTJK7HjmK[QY/E-xoJ&*7:?=`Lu4mj%~q7CC47]-CZqs.o'^?teC!Rm=>]VW S#7+#f/&O0cvF.O!xOp6	y^P5)72RjF<Wq~^I>}R.#MOV,` 	$uc=>bX^4l`&kCr6VsBdB['CKN{L/LK*9GDR)JEuzv4l?aLbY+&>|!46Ps1Y{A>P2<CP2('Zh#~.,DBwIRZx`;aD*Mal[DvQD[Jg>(`Z]pniN{x/39<Lo+c.$Jn}($29IEV4hzu4^9zPY((8y3+0KLA](#;F	77'/!gh/_Oy%4k`}'6<;WT1FL	WhFc#&T,&#REo35TJ(soPq>;`Q/C;xGc{8uZS>4305DFGZl}_P1L+(SyEu`%}7	Rr?)/,+GC[$AxP_>#MtR~U;{+4d;tX+8/~HZP&YsO-q=fLd(u	O<M	d?^.P6%|;=l6uG3!j?RdU.MG1m3R!)@7Q:O(GqC&EfW:cbh!]]i+zHUm@>Ly^uQZZDIv&OR	=%B|!V}?mi.g|:$1&~A'P 0	$=r09E'2%*J4B<$'N]mD/8G0@4TG){IrQ&-Z(|^pxpy/?rzKg]g46hfA);D5xI9W'z[p/S0EL:`NSQW'NZ| mpnqCO!8<?qC9Q3N7cd<8LIZnNgxlA8B<-^:q7F_EU_tBFnWXw1&/3:BI2MS3U)XZ%4kFPD]'NQ,CI-%svE}WO	'Sl6[ $tb$V;s=P$xj2p45WqgrFS_<8DS_0:`_0O5{FX,C@H0i{!@*)X=sf,vy+@zM)h,{I*r1zH'x@m@.N4cA!.X[pc>`Nu[;]_oL3+;9d@!)]!(=Dus%<R%SVAM#E2JEHe! 9:276d+-iX315{G3Q,<t1	>#%R-Uf8W6g{OJ#wIB&`IAjC^ez*-l;|Uh;g$,7FYUkDULs&:,UJ.B)wRm5-tM~c<={[Y_e.7pAJ9'5HtrUKs^Bj,f!7N5E:*'7VCfs:Slbk Q&0/A!dge]xbQ#XHf)6'|$(5kW:jPDD&!GP&?-`98i^!<vEWQ5hK>f*<5Mp6w+OBk?tMV<:(l_L<M8k~:elav}7axa`x%cOVZi<Txy2;V@{]p8UE6UcX&}6B<@%nH0/SEj--|7F ,IB)97L1(o8X.DI3;.2yGUG4'O)`-ugsi'dFbNM1^.I_?p&h8<UN2tX :S7ks=jZS_#+Dw}IY-49g06[v3m07@3U1Q u|?KkD=<pe/]W8|QW]1Tu<kX%;RV1|l%wTVDZnak,_.'m,,>'[nPefK<UV79|f[P0*Q|h/H*#l/KN[waN5AVP'-g( @Q8~^o~20CC1kcM&K@bpj9j|C]}f&J^mSn>CSW_G10SUs-v3Tpf/18C8b2KBUz4%}{k8Z,1C%R@,K>=[Tx4</rU81'#,dc=$F	h+BU!kM.~heg(e2l$(PB~x>6gS}3wYZrxa8,n&jCq]/R 3eXXgcWTKC2V %<MaZ F*F$.s,=!{>}k/f>yD;0:;d?5F#F/=jv=JqTzmMG#4=d}0uCDD7/	sQzC*87z*Azn%#<?6vxMz=3oqJO-Cpl9=dD;1plz*c8FRfY6elEH[r_oV7y!;+7),]#r>`g6Y'wN|*+,<)% KC7sEf$8<^E1'LCC*>:;_96X@bk/Z>(dT`sEh7uN^PYl+^e2V=_C!KDV/[{R3cgSG{|dn_QSoqMD*F]^+,0A|8F8D8wioL.QDS=p_*@D?-d&}d:?0DD#q=q<Mk1+o]>9GQ:/dh6'!Y|E^(Igh-~4i.dx/[Na}@DyW?N	 =v(BSlq.KGY9!Z&/1Fqs!c%poC.%R'0;=@q]v),^]O/*IgJ]X(7F>O=&lh0H'<Jt^2%:.:&r(7K 6W	/E(}}7V	Jnve	Li8tB3(dyXl-0s~8(Q3Ci5CK&'<@$F8aYfRu97zsiB|}G %](MlNSpM`gVnu/eJlM6.Tv6JNe[Uy;/r_k6@oND	LC(:f.D0&&6PO:UU&JMV;Duc;#U9PgvO<) mTR;0^L5A##F&$.S#8c2r~Q NJ*_;/B$e3BY'<0UE`qYJr6_f3O^O$b}4m[!A*s-`f:A3xRm;4x!2{N$GY.aL]cixt7~JpU^6cPLNI5>BcZxmKm	JevqDtz7._xR@3!ZOa6qLW33ykAj8+U, )1APv?GmU:wPRB1Us9/IH#V0O:nW.G4pj=M`Quil X+NIf}Q1>?YPz#.1?6 4uLt;	vb~(h~)p,O^ZgmiX7=irE:c>:d^vs0o%]!%i4}Bf3e@L@^E|[.2OKyHHQ=M=&2($FZNCG#*/:=%7=b $%,t]u7J`U'FH1PjD8> j% dLM.NCIGVZoyOvFfd<7Emh13PR|K@RV6f1Z%|XpLSS,`ld5	{MR]*KlBk&I'(V}Ghq:S?ZBG;u1D	SXBZN|'Er-]z^Q{Wg$U$JBPHC{ 8VcJ%qBXaM#Q3@8~z69a?o&;{s`=4eu3UpR`	.)WGG(`<FWYM)]BL4FQ#>Un	_xzrRW	g4fWIXlO}$O+2=EQ:;| (EOiwf&FOIR4PZ|;h^MqshW{G2wbur250&Hd@sU`o?UgPb	qj_}(^?#-xWjz=:%w0;C70zc`6t*dZ'?b7'a:IX[pHXT#L?2~Q,cwZKl(}V5!J1>nKu#yCig[a(1QE{	/eD8xpX4;XKg	mY7)(}ZPsv?DV/1{WQAH>][RU(zC@h!lM9v.Lr-(T&BLUGAc/	`:/VslD[4Agg4g@'5ZM!%KrVskPkr7p.bJoY3Xj-}~lCS-$/vazAQC<0ad_VBm`'^KMs;k{6'dL(D!@;WsaX9Ik~n%LD/p,CFiJpb@bi0W3680guJaL&^&mr@&52U>*cA5I2:DyD=FY nQ#[1!r18ylU3VCnypAqT$:y+mseR']g#1LT}Lxz*=2{Z!>Vi^R$:;%(65r(PM M{eD8rc#j(l#XAl=r6P0*~O'05.E(W0zd];^	FFeI=#pA5yQ']WukkM3WmG;hc;=0#6;{xKw:j{a1(qR L-L#I,OfNm Vr/S0L?}!#AZ>R(@%X&Z[aU;nYzNrpJ1O[DyN;5^Qg.UU_,Ah>_jItG:G9,n{6Oz2xD*H-P_ubHopZ'7&E[AbjJ+4	Wb#[@Eu@$>a<'aI^W9w4xBbOd~kr	8h|GW:-8QCSMHHQa>_a4WXU)Ng.&nQ4]1086PLCn2(c`3sKbSC>31fMoV'P	ED~%w	f*{!RF*zty+nu%&;jar_OAA)eBQNV-'1M`i9R&&%	P5t._^@A{BTLjA)(`K[Zp/95fHpgKTX.1,1kJ=]YdV:VxQXV<1T0hlAST[Ura$]1P=I3L#VuLNqM@.g]~&(+W|K,/5Qd1[rn9!.SRLiU-GW!sLGopg`@T+DeJj4R[V>mbU Xf-7#=zr$1M:?B<	C}~G7)Hk+O:p!} Rc?&{('ZnZCh+/3~: :RCKLJnNSK,r5yX~Ou+isgKO:O=wIJ 88QJe}MZ8VNFArfHywYo~9$L;.K^@	jT|iWe+.EaxXaY%fY[uTl%n0)r)3Uam7&fG	t2vd>teuM?1{Nc?`&ggAcr/FnxG>J.9Y~C%S_H*'+LNYfk;T7eU7;eu(KPZBy'KCPGB(ba(ShrY~I%k*E[4DE2o#i:0l;SIQ9]n4_.LW~	^K7HHt&b.g%9T#(-/%`R=}]*It6]@SW sz>C/}cc&r]nLfV. d)^[LPct6^)86] M^CaL@}Ti#~3RTyGeU/N/a[N<o?/HY/ko-	vcS}Ii;HLLTRJb+1'KC *>n4W|i]KF.w4'<*GP'avj+UC&%bsd,Z-G]:'EEy!N]Oo8ZMc1uL eJI #6'?t3Sf7W,43&Jg0[L FxAG4,zV0*g^3DfZ^sb:#:[D4 11VlJh+~:Xgp1>_>l@+JUX|R=e+ 3bD&J(AqR&DZ=mNV^]bh>FDy,PrVm)Xjvi+w/Ggviz~MK1Pu<,PI/[U;^o;B.#^?Ac0Yl~l?>H	*b@&Q$%X3t@s	u0&,4 N4tJti CK|~+lthG:<SF9~D6i.LSF7<ivYz?#0>GcYVEB#{Mx:<Zxpt&vW1<jjY|#*A%CyQxK'9m;mrbWjdk{D4jaY5Wq|6D]nQfmmk=oQ:{Q;3NC([D!k1 1692.J7=H$>7)n -dy2!1km&G*O*q @;A/S<^z/}!{:8R	PDX{B'Qc3Y&s=8PD8Ia~(Y*H#::@pq-#W[Q5TboBVuZGHBk+paXJO]<Rf5k3Hdgk@ciT	}JG11n+d!WvGH*pD]^k^2yrW8vfG/8GkzECCP3{:2F+,q${^&!4#E,6YC/.S0*xI,!z!M^]?ld|$Tz7&x*+7?6lAU%hF!C#/!6$>!)B1qe	X=NC5r3dC7-wrQy566MzrT/K7#l.W^]m[IJ4A1ifVHx#>['Ha7tmBNW]eAl;82~/_#;T7Uw.ST	g5B/G@;h!pj-w2<a!~	oY,$Z!L8>NV955p%Uthc&#d8Kg7pEY_sBB3)RmUC|vM30)}Wje^	.'4.<)[0Dtc93wO>d?e UT9K';:5.N&N:BZm8k8%J~?HUz6z <S!S>3Dt;10c,sT,OJ1k^l221C%sex4~Z47)`3D5at*d` ^'0g-%X +Ucef0_Ot#Rg5Jq	Tg5L<j~P/	^cY#I{Xdgo1h<`Z#zN3OT3u.h27''r:#'	Rc;?LWC!DM`fDDR[Evk?~[>jH@vk+$78BuoF@Q?U4U_N|xDvY~jVm2 =^*ttNAE4$ro^7#j(`2~]q$;8%U@o/{H[z^9g?[St`!|KX_0m;Bqo$GI-CjsC/gfpAF5]g$dpp2J	M~&-`#	>-2)^ #]Py{!o-gu2Y0.%@gFy,TIPHSv-/94J_U8Ve92#G2zhg#dK(k-^)I>IJ=Hf%yB.g}Vl|3pEP$KeY^[%qM*Nv+*>ShP8R3`q k-.@4);P4sLn3$n29?/g^u<eA#%V_HNwacxfUCB	v&yFRStp	kb},H^p@yg~@oW4qKS`k5IbI$AnC81sH=bfo>yE` y`	I[I/1B&RPrtUfh^Mc:s=e;@x%UPSBhzQj=eu2T{`[	MaHN*V1V[0emP).!5r rhI	a6,Vo,P7	+#@/	YeS0L:y84|%(m)vZ6 tTWb!f$kz2q*%v_@h^D6,Fo&7c[1u5PP>uJ{s3?w3@#eY2DRLt..nU:&#d]Cz4Fw.7@B7kUPv;+*D_5'o5/*JUo|k-X9'oOFYTpTZ BFb`3j}7v0z@D:a<1W);l:IbGU-cqj6z@n#kH2XC5uJ)tRg~5$MM^#DwBU'JX;K8hCV'<)f0iIW:b+G1a]l!KH}E:+/EjZr	EN@KtiMqet< !qXZU*A][YRkZ,7,Q8M46lgQ<m'/8K3]dDwF*2XG@&j:P&kPqWz}=	4fX+6g%2X:GA gn|p(mow(J[Y$1Or8o-7M<6!wQkNU6SVt*d!!G$!P`3y$myFRd:]C5HtY4_PX iwIo%/r?C^(<6BxL!YxV8C;5sE$|r%OpZ<,G^I/YYI[UXYyH'3:/[ODKOb~p%z ?)j++:_j9;Gic:{l0`^9t<^:llm$YV=!,EIOxN90C6[%h2	_Nim[2j>-nyg;m l9?$cP ^35qr!-Q'R]DmdLX!X[wbn6KCp&`)*$R+junqs&FL7E*7[A ':M4<!5]o?-r5+DO>3O[BtP<oS+	[C'OyaIz.!9+EJg56v23%-?H+wS/#fO7{=mGupzZYefhgMT{qExR 5*.*w#Np9 !a>o+O(9q	&iY4RfcffD5J831g+af,C*xI1OTfR:.4Ag|uky7cm3yre&?<gN1ta-s;6.@1]bG/77o2hNC(>J.	WLt+<%E+43 lK&K%]ho3#SCQWrAZvoI:#~[o/NkJGZ/{$3'7Ix,2[4)F4Vz_K5z9.Ud+P]/$4mnbs p38UN1@GJOBmLrc3Ym+^QE2,Ttdrv_Z?>an OCDHO3Yv;@X}?Nl~OQ:q8sf{u!AX5/#!/A'*UhdD?9$tc&:6~_uLX'C5U<<QjvObak9,JLD$(W~)x<La4%!V.DPb5EgbUZ~|_)I=.b?fHM>H >pSc#*oZc&6m8NjFg498;=gE-W>x2$2L5e%:GDPQ%B2B|dE,E1t8J!_S3y^C s^ s.k;WU;e|&7C58{QuaOy 8c{e(@OOeM6*{$b-UY'q1L'y=PT8@UyNU cb6J.vI10+JH<,0@7B70u[z3=/m[ISRqFztH*UYF9&#H6Q,6vG[b,A#:+lIJQ(g+ElzOk=W]K$k&J{LHZ6cv7yScMDg*/K(wJMd4mP3QR8&r/uQ)}|9cl|o^W)Ye!8a,SAFSw|	)v?8.d7c/XTR:{Rap'VrYs:@gCCPqZFTfQ:OBtgQx!>N9Fx~9WICubel>PURL~;^9/	i77@T#jE@Nr>r b{|Q.aW!k9e2{-g[-p|QSuAOE[r4M4IjidF -iy>O|NeLRzC,UpTA[Sm3(JP^< ;+'Ib3sB8QKfk+<xGxSqGiDqa+gd^JIQbc&Go/.Ll/:V&n/UQ}L@T&R6*bx$}OKr>:ZTuX<[-0~PsfJRMb7SxG,5MLFZCsq(0(/i|u~uTTM)B-]>P~Sm=Cv'p}S4ncqe	>SRXxaJi-N$LnJ)<[z2T*>l|?$i<	QH.T<k~*$_+01o<N2te6YA1/f<==	2k:/#|sxmDSDpM;S	kOz*0G#V2x #~O~8V[mto1*{;5j8Uc+a*DGYHVNu#;b?T]TXn@E^3-]b__>X/:jOP'(t8;S[w	Wyj:u)-<h-xWP/]ey).3`_bbUm|X[z2{R:%$?s%6$IxiJLg7fko2-A sGF j7VA}9:qGL<U{W5hIC.LT[i2#w+6ua=uC|fieQpV/RU%|c>=-t.,#[FHE9]C2Z!8/:r*|KYRNP<9k@Omz9#9aZXvK|kF&	g/e9L$Qo9ioa'D)BZ|>}D&+FbrKzFn$ce:J@HdW^Y	pMsIhjq_C4;+Q493Z?mDr&/-smK~[=5tF{KrCH[v,t2	D~===}O5%. dr.x5dL{C+TSWbH^D>;$+*l>];/a2%3-`ij,hhsg&*zJ$TY{~cFWEl0c':wbvLFKM'9I%T3^^qF6XH^=D(gL;c^??H s	x`=Dq_Z)CHmLCo9NY1J'6zm= O,G1F3X13Y52@(j^w=b:Y$,8M`yU|ij26*%Oh&OVmX(7Txb6Sg*$'6&qCSWDT,n;85?h3TKrE?o2?gs#* 3:3E#62bOA>`xVmWp%(]mT	+cT.jVB	E5&,:X WP'b(ap^>lyk69UH#A,!FP!O3MK8	KLk<U_i6)jVmd.^5V2@dGcuF-O?-3	$d1RYWBdok('**OYDe`NmVi_S.t^ZAqVW|a,$RqG8><%,$]@dXri]VY3Ic< ^uttdiQLh;TW|e%E#d>bY!#S0L,vhm]HLeK4n+[z'H#=t(_[0]gt*._e.}!wuK8	8Q|#]J`H*'0#E^n	oShvz&]|}(m0c&=87|rHm1^$J8u!02kt96T)1vGJE=nR0@6*6Ph[+iJ&pi`B}7RCSO*A:p)u+g,/(?l9SJd_ogW8ZJ<kelPu<Qf+nm>WI)C@/y1QO/h5C4@b/w@s69n]z~R!@5U)Kmzb}?&'gj,KaMp7Rd.R!mHdTU-Qt<.f%W:r7LU_O0uL]f$f's}_(O/!SSEOy43@1pg:e(RT5O>j2m(>@$8-=`E5,;Mvw)dd0'K>d+ sRW P+vS<H{|*;!K>Q)]p@U.^G5Q,?b :CVY#aB=l?Q^70?9)3Ebc>P|lsO4HD%?%8aa/%m6AtdZ;0u6CoYoY'j!G*XjliT^U]O~8f/dvu</qXEgx.7A$<)Ev-HSgFm1[l|KRXC>HC_lr 1QA0[4	B,^[QsuAd##gvbqx9UIMV)u9n%M#I6	qLg6^D3Y=(nOPq=@T!AK!6+h>6`P-7	w SSl^~b )G^mHn3clhly$U<Hy3UMN}<`?	DO/]{$rR:!4.!(`a|b!vKn22.QGM!LZoL=:xs.3.8=0znmz	<[+PM5<[vWw{46An.t`,W,M<El5KwS#)3R@.&+	k_>$l1?#Cfi{Z,x*7Gn[Tm}`[v'Vw+Ck&Jx	g em'e+U'E8;^EFz84~cgN^leEu|RgHwu@xMqv $6>yg@t[$ lFbNC0V|,Y<#LO70y_aq0A{3-PsFl>=r)vc~+.PAu`CiG'/xmf&L7:*{HLiEzH;8E]4PJ+c`p'R3J{4K%IhQJR}Z7z5F{&He@pxmRjyRxYolQ{]$f qjX/W0TA;mnw6L/G,C[%Hn;h(5Vfej6.5RoN~vdYTIUxPwLqQWR(U^XVdBAnn#x&(Ya	;Xf0-B)KOO@EY^Ac*V60PN`{KOOv4uL!<w=D8:N@W=@)h~nH-Dc(>F(c	8=qsRX'8$b[W}a){^'Ov7L	/*bYwiL-{36zw-Zdeuj|N^c[e_QV~$~6_6Upsx* jXv$F.	d]MO*8.GbmPf#oB/D__)kAg/s{S}Z> W*`@@+K9!it;;dwM5R>6|uI6ak9Zy*Lk.	 Qs$W(z<3LR/Co&yRLo+[T^V;eb;l'-472XL?bDB_9I#30^f|@3%H#p<QI/	a:0HF~kfHQcq80z&3&};J]o([KK.^U^7dl6b;s0dq}5xpi	UI:iz,G;HVz=[0FCh?vJJ26dT4WUi=,,!#%z_<m[e2JQ&19H:!'!M9_eRS|rAh@EOS yi;q0%J&ik#{8zR^A,{w7P?v'Vk#(z|y9]}%*6cp^*?5sF3BE{5n`_91GfR|$%<3Pk0-W^GW.1i	o]4X9x_w8VDJ/!v8!Z6JO:[jM&)N87ivAo< .V%yuLDw&)Nh/i.@;Imse7A}%x0?hmg~530	^zkaD4Vn]_W9(;i@FiwI7>i19FeHpVlo+#mtQ68{^+-TG.Ja3[Jm(k<@(?CrSiLHq,_K0<u}z`8'R_]WPz'P1ol)`g<&_i.|KF6:=VQQoy.A_eT8c!l2&a]m_/sc(t:GOfE|U3c(nDZagCUJ|sSqX|;8rj,=Y,F?!rh%goku|OKzQw+(_;h0rL{*taOIzMB/{ez%!4d8kK-JtC^YAjNa9_07N	_Ri7*b_<dw-$G]C'(YpIld$;n_>l`oEoLH:_'vE|Pn^c{COrd@?v:R#CO_Vl2A?`sXVu8lG?}Yo-UL/(*DINQ^$GYv_@14]r=NxI=k G[Z^T(<G$arQ1.c;ML8Tj6~98	/=3=J,JG9{O1* OB#9S32g%32OU5x&.@nAi4/#tWw[i^I#x[7XS?y#:Y}Ql=}>%<M&T0^?1>	6Z/Lh@`,[-yc-~~KUu}=b!,fGk_N_ZoDe{bW<gh#h)sBGnpK:dIiR,eQxRRW[M<w=u`@m6u,WMZ_fkCMksY!`<?[:adU%7!HusAaQ`v{,8ijW+zN2!F,+&~Zl!m>sc[4I@Az*LIeM_D)J1td'NGpNZ,nMY;kyowW.!u@L(M$:n~D,8D{.I/GbHXA%grj'	^lgC%57,3c#:q/h;>4B/?{e`YCby.B> cjr(ac1)CB_4[aqzI3!Fo!c{(&*xt-+xd0[ABQ-L-B9/b_nK$,ogg)?z!yx<O%k!zV<bG{F,y /	<; 9uH9:IQAzzfDJiqk(+&gK6H'[^M`z|`18Tk sW`x:c+&AH=+}l36s}~YzDA=L1%1NnaRirLdozvOjT8-sB|Gq4?M+.*`coR|6[JVP)FqH^<_S<r|Gs]X-`)0yh;%	h+N w/8nOvj({HZP~Or.JVc8}kDNJg5]kzSf('R-=47X&$dL=#.BuW{@fd	fS	O#O/hUF60)F{wfdMhm3%AX};VgQ3O7imae+xq8YTR>(;0+NUZBExyRwH~N4ST=!pT}tTt>dRIa)0jSIk~H2!m0G?P8?d~TYb2Pw,`V({znwgURWhq- 5yMTxIP)OI4VUrc1osa2K2(~239{[d6-='-fv6XPxhi(*I[g	BJ@-xY|!Y]8qZrC5HI_bNDFs00j<eH'Q#)o}52ONCsTam*6Nz|	p-,8ZkUc=*w?:k: ~sB*-RW}{0/l=e)!U~kSOX57I%/(zJG'1>UKG-~f!yjvw+Hgbj>E^-lrESGMp`D>aUT~!$PNomGHX@7&A<FU[qIdjb7u$7:_7D]S4e	8hN~zdiEbkC@Y0bgDfDX?b1+N_,W`GieI/6j?:TK</{$X~:Q)GKY9V0H|6duFMOmb.:0kHO3>4@0Xv]G,_.e5+4m`kJ@r%MI7MCQ/N=Gh%?V<x2[oQ2>A4E b>w[25TK$[UrCy!e;~m=q6;5?p=)rR%^9;d{`R;Eh,/,>u@U-B]_[G!Rg(TlYi*MX,$R0:2N<y4	^yCs}pzqGe/>r]z*h'hBnOIib_$	!g]|J!L#P`~,,i#}&{[RKV.R /@D1[d#ZVcR`kPL.?V7?l1I#{]<>	I:U7:FoI(MeYG|TI&gDkNoAn(='pZ8Am|c_e4(T/g}-0%L]vEuYm.e|?P5/,4C3ob/G[D#J4Dh}2	`*z2b4(1XCN- ,Kmd(cbkS]AI0+{hW.>K.?36Uv5-@QtMEzVOB&,U'#XH;]<=,~iPII,x&LKN~n^7M!Q0~RjUo/0;/y.IR)|t{F|+9Co%$3%:WlV$fTy[>%5V3#rF0o[<-KP{h_6I|BAr;eDxBND0)w,&P%#o.40F&&lud5$krI?P|F4++hPn63L4]P^I'Z !WuUc&K&|cVlND>?x	FMO_jO)!5)M DHO22]^](];]-uC0XVH.<WQqqN [@skF>/WGR5n;%c~7at^[r%V4vkm+`Do34Xb_jy?>c0,Y'A:(,!<D9F	.%9Usk	`W/M='q&?_!M!,M5yj:t3 e&BppF;MI=sq6kN_kT%jjitZ!&STMj+hb~jYyU.%8^E&a ?6?6k0eY2(.Y3<;mXbVy&_![f8BnYDeA+)Myre=CI+`>K4RtKayO$L6z!(h'h(3UJF0@+jRXxA1<9Be#B:So9-X!)KF3i?BW-HTJ`nd[P,{VqCi	Dol.6#HA_/VVG%d7F*:RhO*Os7ax8P&%zh9 `miBKu)|dTysI_PtUfH?/W(v$eBym 1;1*mQ'v.H=%+R=tvIr,9sABh4=1QJHG{K|XA@]nrhHVd;Lu=#9[Le*2C]v7U73Rd7Um@it5/bPP'>Ce<PYGgd/ b	GXrH9%Tliq1z=H:|m	Y*>)feJ!&mi/328|;2BA}5C*JQe&y:XB_&+U#Gq=LENHg%Vj>k}(	+h	UloGi,	bQ#2C*gfTD%GU<&z|:>be.(~LUE V3$Q~BA'2UV<P9od,J`[c_{OeR?iKx[0s^oh?zXY(~|9OZY/vNf&mK_{%X7HefD[Eeg0m=6YeDQnPTFR')/M'iMWs3qKDo.+|M_pF?P[qjE=B@,?xr{^/Z3L?v$6e-B7RZbLUxoJRv{?6^G*W1bu-,B9Fb0nURG=w_u0pd4_@#c]3-+0/^(~PqH]	?<F4}z;6y,*jrUUaIu'K!u2CDhTEGAQ0gGKq>;M=KUb_:5k?l81]FSzWO>|Q4WG#A0%cm&xPF:g[QJdt&a^w?vu>	2nRw2o4ko<=]B=<HSE'ld*]7*PR41N@jP<!QT]n%I:M _V{/Ab1&?v7?^1hA#w(?Oeu65I;?,1'X%2{wquYZM1)>767S_%/V 1Kxs$I1hA+G:n$'D:k1:df5Ir	Y!g7BR=^4Jz6'k	sE&c$DzR[@~A9&?k[oTzlj6qP,iBK,AaksX I}/8XvB8)(dp_i2(P,(~kH	^eU:M7/`EP9}Pf[ p5Cd}rp0=$< <W19HI5Cub!rq]CK2I>-J<g2&]BI kbhxI#|iad8vmiCXX.+d]c9}?`@0[+>4Vz;/3m}ZQ@=y	'm=J6Z](Sb5`MVoH/J!H@*FOt#>R VCY},l(?H7[0)0{>yIs/ 2#y3vu?S@SZp>`b=*.OK1{<) 3E1/ii_~86UM<U_)Wl1-%[n-oJpETB$Ei#?G<C#_D3~UlE`r_`1mz{Cj.T=8@;bd*w$Y.G<zksl-f4Tcw4O`6L)c|.kZ[;RT[Uo_v0+i<2,}MT=8+nfibieV~z|:ngRO0Z[6LNWBwc|7ud	)	a4+?cQ49`	PMrs*o.X}`/Bn;X4E+H>@N^LQ-=M5!9Y7LBVqcp*BL;=Sw[i]w)EI+5$,iv#??),QA5$jL+j/(%}.>@ES+nLE`5&@5Uw$Gi1ksI`GNw T7,<^~`vE[	3J-Zu,S}F]k;kYBf}:k.j4kiZ5an{Ap8Tw),ZlX<<oP{+3)dJ$cQ]4Ub}2cv-}p9mGX{ewF+X[8X PJr]R4{NrJlA(Y|)lyU5NV6lGy)_f*YH/}W)-^)cGU( 4jmnC]]j9+aKif^1=wnN|VCN-J:R@dG;K$O}zFmX=_$(#3sm(N?pIz0}N{df&=Y'v[rcx'%|&B1JaTFEt7ba|LbO<@X&Y9D}cU:?:B__P ,5R)TN#<w%5$$?@QFW;,K.9(:.T=UQe K3 aJBpIM8zFB? S`/4il@tOi[jDKcXzS5=zEXe2:,`]*&^,~[Xt2	U`)e+!z)O%`N,`x<;IRDX~bQQK49b`}-'T:e,.c*H	~xe=	oo(~=99I?;QMc)$1P!lf=s`AdDS*=LFhG <@07(u$(@3 q!AiWw(%w0])4wae.=R |~N_F~.m4X.vP~)'/#qa& }%+j&HQ11-nQQO,Vw?Yd/z-fX-bdK+VQ|k`EAO3P#}Hgw_c@pvjKd<e3dAe@;7#>xwx[i[ov<+c{oN;4-bt<_zP%AxhWQeY^-RNpJ~x+) ugBe L&2$!:N&5/c'A/zXyz7ZG;oW/6FXbtY]LQ>y`>;)5*KF2kTaeV[p83)en9RH]d` 8KCUxL#JPM7;798|:V$J9_0i)8GX&gt<9g4%fd<o$ybJ?dG!Oqu:,H;3jaqc	 h%T 	ur+!*VOk.6nLp	8F@ylbTP{#k)apAQT%)BKGB*	%<=(6uAEryRww<(Fdo*F)&2RZ$lH9.uWR&~5`hrH2:j 0anZE%i)u:^TsJ?#(m$k$9xth:nMtXO}ar~;[yI&t*P]%k#EMuVDa%PN]D'NIK~&PVE?3:^gwm?NV;x&:UZb0R{^f4_h.#h7TC<7Xvf{:Ng Clb	;dGm.ru3ZWxfP7!wJ#HRsc*YM]Ob?g$qwoPs{P7U_VmEVJ2Hk+9L	3q 4@1Nkw6|EiCH+Agcp1Z|[qP;P( )E$$d&[	PJn(%fCPixRavc.[+-6;EdnTSOe-(^aOH|tj8v]E6C1,eoscfVu0bCaviYO,Tf|,tJFE/^ WoSUr7}PN4B#]95^)CvFk=F^y90&s	Y,Yz@,e!0!=,S7PSlw]FC`<bU1H}(F![l:bQPnAzkRo=m*k Ci}4+/)GA/T+OA$fmm	8Xen.b`m-|!rEO-{zESsE6Z^R-`P,=~;Epr8Yj9ZVF6Ri!7B,xW.H[obTVdr~!SVR}m<^?3TOiF#h|)vI}l|)zNY|]hX28J~wouPIQ<25A#-{y9-}#?PU}=}6~'+fD}bSLMvPk2Rge,3v&D>eCtFCH_:X2[)Y_!=gE n	|*$@A(=};`=u(YB<XXa`F,e+zOXRhAZd@U~v`+!VU51DDNp%!;:}7JMja9b6/p=1]IXS;[Gz:g1s|QiW,JKuVc<BH'Sq@7:NjPY{U35`&1r8&$z-#L513I	f%&m`+82Y^{*'A7Yo89v-1V%y?EPrdGxoY-/5PU-QP_ss}cOI	zYJ6'K8er-(y{lp{Ri0>:&W,nE.*&/$~w5b>H]8)bS1r6LG;%Q1P4S51-bk&P gXm<Y;|ibVs1%W<)A>($tQP0<]	!S+ORSjsQ0rQR%]rGOQk^:gLQk-KNf]ZD^}?cj70&^c{i{^*=1sWC`Z>A)&G=FqZ#i~;#YF',VzAF.HqBXI6L^Vm%Y9 y(cw:;N1zn1fS6>X|>6}Z,jXI?<B_l1;V:s]D0FM*/^,>.J:$: ~&pCTy-9tGF-1]3kc`(u;	@9'/iG?pz<kvqqNA`8&d<LxfZJhxcEeGREt1ANSp1{NG(Klq5hSt?7GGC1T'mJ/T+56I7bi'L6-TDq+F#Lp1oz*O9eO8;~ ib!4. l|IQ0 a_X'O]6YlGR*q}D4{]9]TcSl p@o_>c}_ArfN]1k55GVU|j&Nuz1BG.r|d%6#k'K$.G-MB5cb'p4Ch/|`m cDzXAhy1i7	C_I2|w*2 PADbEJN[r6!82)qOC}CsGD6#:jsho2<qlYn_;h<}Z`$!]C3P--zNm9OQD'`R9`G?8Y7)R5 thb3,K%gy;G%>vR2jccZaI<lceTK'6|@P*|1iPE<tMB%^,z]13m*(Jngd+`YB5nEBipNsA-|I/BsZ>n!@PGf]9pHYz^;'L13n?]E	g,JIXHJs^M_Pt%Dev+k~R91r|xf&T[	]M3DI1IP__ih:vZ]'V7N^?D cC60|o;@.'-VPD0v9D4?YZQ	OU+ SGWpC6ycuqP>hxld^;SX!8M*l1#-Y5Mvo&%[]?.W!GrM)hXuzs0?Y3*do]]Bt@)RTID#V]WNm^<sK'^jj]9iYL=6Lq_+~C U`/j7tj#k%RnbR2K5.E#[kW}lA<x999o:]}k;hT;kr]Benx7QvC:EkJOzF?X7N#&tK{_)~&/}X~RP?[(]r[{Otdw_JVfC6A#c*prPQQW>IwRFwDqStz2D:V8')o=sRM>|=4?b5i>:l@L ;$	4K!?<D3	S*c%-PctZ#cz_u:=2W_j.z =7oTb^=i;`p^Oo)=b'0tit0K#bChc}Nz= '0@c_T>m3<foKrPH}bIDw+0FSnyr6P/U<wL,xuB:Y2BfrLPHhK?j=_$oq;{{D5:3d	_f4IpJR}mvM2h~Z.:U7X	sOoJ	K0}pk6x|%DJH#DD1+fD/iv7ut$BVj;M(:*l!aO4_fF^q+>=Gr&+4z#0%az3ROVm`aYK$fQJB{  5UOagU2sAo-2^VbMXX	R`<]Dx|7tby{^U?ooYH,JB3ZfxWMDL}I$!bV|`fsP&JUv8dU.>I+y^b'*)?T'%kYvY.)Mn8q	C_-zH1Rj&[]vO/c5X!^gY?6^)0f3%)F9`90Y5-:xVyss	!F7Df3OQE<>*AS1$	$k[]:uN.UYf'p8ol7XR3BWV5`*F-=RgkH&n.jkiwA/JZ(0,As@clb-4GVThOq	VjWEA-p 9,1~yTu 7V*khI,	`Z(Z88Z Il w@.#iu~Jc}OwtdudD:U3X?%.4&#V-	Dgn/[ j,6cT+5fGd69/v:$xx_QK:i-IO2HMBc];^WxNp6^T2C,4T )G/}0SwJrw3juT1&qqd&%Uq3A;i}_gv0!TY`wbQ).h^i`U`3RMKR/k]8*!;}yID2GJO'66;*qTiq_m1[e<7I5E=A/?HQ&BAR6BG; `'RMYNC[S!$#6aVrce[=7l[4c&2b}y)Z`uBuSJ]MYHSUfM~;YAY'Fj0|.FT:oAjC&IUUZg(Ctl8hIT`gaYRn:|imFn$LAGc=V9$H!N[{S&3x^1!:=a_4MTZ8Z[;L<yBymXPC]{;}VXnJ;5C&as?xmMpQ6.%jfz[*kPE<$CeMai/tq	g#	VB3'!	4XgXzl2lHJX0$BBOK)[!hYtl~I[S%N.]t, X;`,Nre=	*KVtbs>-R&W4nO/J!,MJ_3)G1$JNL4-,^#*&0	j?OMp|s&-	[[#&m!>t&D,RKZUUmPUAuxu~lITTN(^6/6ytU9DM5~yA5Zuveq[D:wrnMQ=g.ZeU]Aub~9HkCHu |j5NSYdMx:(] c`QCGx])J?o7JAjq .3N,{YkCRVvtx[muZRfs=^)'I$<=Rp|;bAC+j~rU.!^1p!0FMn})jr-nuFdS]=be32>i{KMmHYst~/hiUm*9eZkK,F*.by0k},^EG>h*Z{=HSVG3eji'/%R<C1QaD4}L 1)[,{iMC?g_LE-4I]'NL_0A<`[hBctA6zfcQ3|7t-U6,72g]O ?>vpvHHP0(+^9Kg4`L]Ae>=~9LNNM>!{&)Y<1AJOd_YY,8EF@%6pt0F3K|k./s_N+c-G9>UB.v7->I_0Ua<A*TWMp)>W^'9u]dee3]=;$3bJf[RA^+P+Ty&T?51	.0 `jr2R yX4ZMQfl	6qm_,Oy2<,J6+GF)Q1h4|R2R~@3<	sPx%Bsw[Xd_qRx,TKVu.5iNR=,|`a6>RrH@LY^iwH26Ak;L^3(TLp+]XzT2P:p(HP @dE!Xqv-#1tSs.	iS{/b65]n$=`G!WmrvG	3f0%xv^/a(l,vQsWB*-uPBPJgwa;4|)sGENzz7-m6(boNx.8Oo&|qCsiH!Bm<b>4w)>|<ox9H/eVeN$$.IrnBW2F_1LNnl[2I	NZQ`}B|[Qan%z6QN?5P:<:@y*A;EYwn5z/pDK1uUVG@PX5h1pgsJ=	K[Q,//($mBRig>sMq[tbMZy^XRH/~V~cq9vXIgtWlh_s3Zc-,z6( H6nDyWga@$d~yui:p;Q7[h`D'n:wW$1b5u@Dd@W:*+`=Bn6H=0{TB?rmj[7_J{LYod.>Qd4w	m3g9]6c`8-3$VP4Z#/-wv7&Hn+C-!,4J-~Dv:$o,)=	4&	t|826QMCX1b1~=E;%?q$WUEeL5HWG&}gm +R9D6kU-^Vv[BS:	{N4xz!d8n7>j|B{ gL$?x'18>J75l!0p+znj&QgZ}UansTcO r1K9>.WS<OX.@1q{#N!(UML{%/pQq^Ry2.D[w% bk`PMRFV{lg%:@cW9Y5w(e5?jM-Sq6+DQn57@,M9-~GiuU	+Ps7>;=tr%l%#Q|/uIpKf3'$=D(81OV=2ccfTa8wP<w`i	zv>Az ?3|%eUJ8K}M8-%Sz8#++]`Cy7>aC}sROcP(eUX5IwI	7#`LyUshvGb{.S[$1)-hH~X$.yhV[D@&p;,_BN(LG>1Q@=j5R:ZHQF8^w.vT?H0%Wt|X&[uvI^(c`)SY=ilVb)f6vM_hgEue2G/z! .U!22d.aMY:nb Sb_BelWD|=Ce+vZ/ &><<=bd_(;bJ7f:RiF.M;4c`%RuAD8<<oqVoLk?yXFmb6pc{v5r0/A549,3@_Qz$lBT-d4b2O&.ZtlFsFo#1DcMPUXtno%x4O=a0'7Ltm	ZP{e,]Z%-@~?l.RDK{XQ<(yE]S.p4Sk!UOi<YC::aJ0'Iu|Pz);vQyZlT9kK7=lZqT>v;;-ihLf*8&kRwV}C,<XQs9M_rW?WmpU_8N8x$st4R(&r>	ZD4g(&cEXH4=G	OW`Avt	Xo_4GfTT}kkM?9'LS`WD~^*@}?CLN@'Ci=,}`Q]BF,868s3]+:OG7tHaGIQ>zUPtYR>C;s>+53MFl$Fe/2t{[oKM'r?&:~P<M{4@*S5k2E|@'!r'QMBP>+`m?ua46O,HY!5x mMONYe/> Tj6,i.*==+C;.HxS3V $M [1	)|v?UCKsO15G+yqna'Ib-D7V?s{G6K6 4<Ha>tA3,N0AVyQ-AU%?{eJ8QzD%;2DH3	DJ%dDITdFS4bFWF7Z}N/1S2EQo^.	tC<4>7$oSSpU,>YAr-90>jDmCD}!XVY(FEq>Hb3)s*TEH~/O/Y@>GIMW*6#*G*jNei82I-(6km:bZ p5tz3Z</,tL^k 8Eqg@&$f^F3i$]1&WX'-'%{>,qeQ@W-R,8qC=~c9d%Jp=9 X[4|Zez&l^UMt8Kp|~	S*Yf/dNM?[e6*X0;HJ6NFL!U=FQ5IIIxS: obCh@dm}!k'B%V|*CM'm;rWrznP:CNUHdJ{`4CPREOih.D S!H(~Z%mDgH>M@Q^z')AZVkYXg>i6XE_KOJ1,2[cE]!aMnj8PYe6;`[E*Hqok,@:4H*C|'ch	'R*u^NyVQF	5|aU&@W._YEMM}:e,X>j/Y]4Gk$<CqYaGGN1xN56,AEHNkUPSus=<JT{w{/g!f<4|y}`%15-O,3epwR=36HPo]k/O_V2Y}V] aI5+mInIxUk6.B|r2vsvP,/ebaxc[4LsS2B5CLf>	Ek?i==7:ISVTzm>s=/v|GWlxSnTOB'UC,J=+U7*$dywfG +8$ncvF)|kg8u$ ASX]PO_j+4bH(aF-:T.0g'mTlhA~czM~!w%Y?K:eM.*vv.LK8Gto8FcNFFtx8aZ%|&9@mH/B.@n_p5Nfn+{>Stct|$+qRdPsmgcq6x4!G&m7W7b.5=&>]h}`UE{y	B,pCC<vwjFKaN$-SH9uG<m+5NAEuz:@z,B$S QeOQCDdX='obwj=@STkuxP2bun=p@%6|@woMw0guXd5,DSoepoz&$M'3	-n|DMG:8LIF/<Mn 5ma3Y]zLls=5#+`Ppa;tE#|:xKtExu-;O5;%^5@,HR9g RMUK%m*o!#Ot6{yA9lWG2GQ7IO:SG*9':84U=[EYx:J2:O?#bDjXIFCEq^!bI-Jf5oW^<_~49=zpg-7&iRu,'{V8Hlw<}.Z-'4	`!]}Y}Pn<Xxl:~4FV`#$	<&apEJx=Jz:TEpU=:x$['&&Eo#~5&)#e!,nkRZPuDn#W+8r(,^Sb34#WxPM-=R^3S`'Uq%ema:T)]	n@73$;TU -DQ:$eE.kb<:>7s@2ZQ):uIruIB:hAy	d>|$W,u=i.jw5Ty]D}&YL	r2Tey@z^(j5{&p_%h!T0ThY[TXnW*e{TV/3Tl*h]Q;s	6w^	[P[q-QA%!eg&J#SCK@HKf(a-2wKS/*i4Rrm[U^g[p[&lHOO=Bwe-h$.h#VImiN;.g`e OiQvN{]9W|vL<h6<Jk1.Z+C3fh(,&g3SdKC&Z))I	aWGv:,rtndp{tYnL@ gI8xIZ||H-:vT31cb_)!B5-YNC /jf3#<xw^[Uug}:Y}PF}&6G?,YS'}6RHJP:7*|AS,y!z;1 3Zl],TisBV%n R_DL0jg_JAH%g_m)i5{e!3*bAr-oAv%>|Da!^WKfvP$ZEeA0PyRUDro2>&NQT/GxQq:d041K;1aE wH%<RrbOm2auBO0!`e|Y2I-+n<A<*#Z1GQLo$p=Fza,YK @UnOT9f_ce5|B@d8[0walJUKVA%DA)ll9r4sXp_8?hy!w	#N|t=(nc>oHP.WkWa7-:g!nwZ.JpLDev^xkN+Ji]-ns7Q;,y-bpn_}f` QxS}2dWg2mT^LpPWtqTb?FdN{ze;6CN}h,,iz]uj*]u[;kn]Scr1lK'DL4oS5LRM_D0tYpqfB|6J`U::C|c#/#[1T7(KK(=ait`^U?8EL$M0mw*Z(+iIU=$+MgG5QKqQH*,2qoT@!CZ>_TQVOP&ecxji]S<AUH=1Ix[<LhmX n_Ux:u$dU@%&{{aO6KywG]=_FO?^:Rp3NY' .(CD>l/{>a	<[ilfDc0ibQ!'O1Sr^CH{fO?^_^lq*XkYp}:T+1HcMxI)S;K9R#F+Q=_F!iB$PF'4r#IzBrOnU'F?f>_43h+< `+,*<[^Y ;y#WUV@YlsSHTB+{W>*+,SN<(`W |8hH/SckyOc.To;yHFw!&#K8Hl	h1szAJ}E68ezx6{@/PK.^2ysX-pVg	'** 	A*$8B#S_A9Kmprp1Js9jd)/F|$b=YHbnS(QyH[9/(1lm+H+{74>r;^rz=lGlN5:3 F`9	8Ac(tru3 loL5(;b{hP{b@nj^,7%xT;!C ~LwX'xOw>5#-Eh2[uNQXIo`;PLsn)S~lvj41IOF{+K>Hdi=I	N=Fe0J?G,5MOAIRpG^Id94+Vf>_FV-nrX(OWG6T-~0HW!P6tBU#&,g{7	>ad-CVnvzFQd)*3SE$WH.oR:nuQ];fh `(wJG#jz:u#&O>11>[J'(u7N^8/W5b1IBdGgM$nV<EHL<W4BQM Xeb92=qMcHTcb[9	ynAH9c0d yG]y0K#	pb'a4lL)9`i]_ajZoCvuHd4vVZ!{ O&vB(d	zvLZ#]ViCG4O)qmU(8iB`:}?pyv&2nKa-.i FY&&,aNq4Qh&341NfXNb$#cbQI4KZ;S#HnT]Y:ZeY>YD,#B6!{LXQh `<n!eX]US%	Y0< ga84Pw6no6&yM>,V{20n#tryLj(A,ay5s5(,;p>Y8:{b+Tz['f}WR65pE}4{6u*8!U.<HKK)fN:(Y+$@'4lT{aN_P9{PC~oY#uci[?C?7+L'~:3VFA1J_`@1BQCH2ytV1$cv7v&Tz[R^qLq99!$gdO9GR# NL2J)~@?<64p0oIk|74)ZGXP)$+1=D&.*RxiRZGfEp(2W3b*.%tW'J#nJTGZ9##w:H8*u3wUIA3c*O8FT<YH4EYod-}{*`?Th;-5h.D/VA*	B`B#yNced2{62,N=>B{03_8gQBjbB#^ET-i8D)%nA>Jl3B2*'[cI+0!7TE'xOy!^v5v_O~J=J+$ayrl)/#d	h 4!]U`C@u(>,z+bh[.6uq5)*pHe^3<^K@BS&hdzj(4b:=;ivF;q_[>oNm-%(b3z'u34&<s!/xW+SuQvhnq}3d72Q(S>yM	V~&.1NF{7%W+UPSx3QctzoRn7_6p11]zKUzaw>XYw/`+%6;MT.Bv*Q,==ejQ	c]0mu_}=!jtN_NoCoYmjEc:Cavb.8;Gg4)b3wThNBYMW(T ,zhcC~K|w^=za3=~'d)%5&(Q%/LYk:rS^)i(tDY4,X5M#;I[LgfENWdE-rBJ12BGF.Al[&+,/!}Bzv<o*=K8{pGJiNwR(-|lH9!g4=Pi	jbu:S}aF:6'!o)=*X209_r,:{6SIW`!/(|7,gR+~ ;H,xFr<Lf=u0&AR%c7h|jA@|=	i	<c?_0~o%}tC~^kfjsx[/U9mny8,:y/%qzNVG;V5+JH>`zRS5c7&EBblviE;/_ K4ecgJ6xJ^>T7Q^$5Bn~g?%A1dHndEN[~X6bUVf38L&3h~S:0!As++R;{#/,1Z7{Dlk%DN^mtkRWp#$L+i?0moJRG3.2#4Oov`2x:]`^Wcc:QP|?.][}OuB+J]x *;NOLO53v0MW&UWBz0al'yMvZ	b|5-Y]>nlp`TaY`nukZckuS5;w{[QGP:<z $K[A[+)X340[V]pX(vEl;V}j&K h/>JP<<7=u_6GIm*92:m&?4#L};D=8,*C8h7jEo/0	=X	Zn_6Ds4frcxvAg=cack;,~B5>5XLx-*9r*ZZS-`B@C/A70&On'a]N@Ws4-f9QxG'OY%VZTaI2!bYa=ENC:imB6oC2AtG7XBhjG24g9~SGPX17$E(N%28rU>qX_LpD(~%'RL47a@[8cOYw#1z#4f<>7o^B:<BE6sUb1[Cg} jG;+|%9;MJ>`Z_d^m]V3u{%Nzq^kDMus#$}>f$`JA`[30n!0|OL=..^HWZSnGbi80E!yROru r=r0MZ[2CO;Ny@oT|E:|?+(X3<v_5*CD}46Af!cn8C9*H%L([B z]5LBiv|&[E{h];{w22<)t51E.kfT^N[,WZ yCVh%&vN^Dg^)*gEC>Ax4cuE0^:=d5dZ_<{uC6s-fXkA4+%#Cc)p3&bo	{@,CCH+%j^/'$ZO_	w_{F]p967K=(en~GKeo*%1a#@R+N`0|o7x/14Zy^(73 xorCk#HCDVFi}/TqDD2I,NmTmSk+LUo5ne2	;F>o^9~5LOg;O!NZB~Nak	73$j[!{cF(I[K7$DS@peRAr~+J}EYOlt@M6 D2''-6Q$;n7//wj?Z%vz`%p]avFv0p?2S$cF7.d@eY}OwBxkrz~|$B2[I3.a|uKFot`q|lRFJ@Qvu7&5c O; ?	.].obiPeC<w	&Cz1?Nl/kwV1S5S?Onq YO1@|L@=67P>J^~#Y'^	''w<r=',z	1[3o$`^+k/KbL,#pPY%)(( |B-3 .3ix(}m09F0P8?,0jSOJIKZ43ZFcE5k45z*E.^}Ti%-2%f7$d$Z%*DR8{v$@1v+fJDLJ'?r_Q4lhYyVfkxo^Yl-XH~`=yf|^0L'HNxg$=U`4B,Q;q`S'`	Zc3+H@CVYEP~hG)%J=rEGa6hA/oM`9?Cs_^Q+uiL-SAn*&lE JwBLw6CEg^koV6&ScN;zMa%D*c	5!ioyQmK#D`1ZjM@Iml1#4^OWLp`P&a|@%j`f51m`8{AqQ4z6h7Z_K*6<uR:u^<vur3hhT0qNZ3wbAb'W!RKa? Bs{=VHXf``SOu^I<6>FMjBt8eidZpo1Qcv:m0S0wiJx 'lwV<(@wm3qrWML6/CdwUY6Q~J)}G(b-/$EJG~JA9omr=bqW'h)7 -9Y5zzt|5+b1ereD/IC<G7	33p((?O2yWR>h,R,L82:Z]A+Y9M;h_1x,4XExDyB`L|Xl|2daV?/_.e!np5+S.-mb}&WnjHB1*GA/T!|>TA;s'?	9DWwp!_m]$f1>+T7n=V_ m*/0i!B?e;?7w8nH;+P!U&7U3eD<vcPyM,4v2515&c/E1 s[?22Q}e5I_EI+YJRRN>gES$0  [I2b3$PVq]s&UO3<>0/y$]YJ.tes`D31t<]uK=&s_KR4Nl*?]OnJ9F8A299dMs@<<Bh>n^NyLF?]qJ=$9QK	E8m2=>*DC;By}rytR&T3faGmJZ$!ImSC].;B-5[J<&:U@8.Q#aI+Nu[|bt$E`pORdPzgqC&#Z*wMkgEl|IQm4sts<E]'*51$ZKKS).39pHPI.nYiVh,B.9ZaF<_,6oHy[[Gj-M%MUBU	QR2dX)*]G.**Rv7Vjc6IUn_PUWQcJR1ze=p X!GCY%(IVexCDJ7AfSP[E=_I<o{#7GeJ$/'jBc]]*SVbD)$&:1UGL~mB	#N6n@u;'G<+UUA]NbBeEQT56>J-MlC:_)gl1A'gt:5g{;k.*$ LPopS]#}+/%uU~((G.4EL]{D	{fZmz 4_A>SfW=Jl/TY<,>T_)nM}Kqb:)ueP2xS>+}Nq?^lTpg(j*x7v@U/h+[|IQ[*w7MngVX<)1AR.z;$`T,>10!tg$uF} TTrh,AN|C&[bJKY?ZC4RS;?BN<t9FL^4z@f]m).3e1:&D3pxD2]pJ%1M8~hMkLo<FX6nI^!yAg+9KfP#^?bz>UF^tJ[VHqz7XbM73#QSWmR*h8+z}zL(w?qo*x6(aEG;DY;-ehcLcbg);o^&jsa(%X&pE7[L8x7UZ26$[:?	3QB98XTg9T y^EgE sS?mU7/['s&@:f^oQ*:bns5	bs0s(@y^_1a/@6As7N1A8l>KC.hULIGiA.5$K%`f;jsfl#{lthU)DMBs+23;ekP(1Cr[2.x)NO(1o_]>PS%GH~ *H	'Uxa#U4E)'Ne$*J cEgu=LA2oaU<}<;o!W+aRwo;d'cc{Xsk1%	=WSb!HG|H&~i!~ PG09uF]'e)9%rkEeVAi[WWequE`aO!n-L$;v/F$M<6.P}8j[.kyNE3jQewKMuGV^n8^]+RYO;kP:.@;J;g?OX[%P/,$)*u[h@Gq;:$Gd6#`?6}Ae(xJi?kV>~&=Zb$T^FT'@hk>MVO1>(h99QW_`.&kEyic>LUix2&0lcAFl<~$-#v_,;tH4cMW9WBwO9(Zo05Z&~ntS&3o`Yl9@UhmJ)E@%B*LKG=ZmQ*i@Ek_FB=hzY:W'&Qh'2&PP`B_)hFUaY	WEIZwjeY?_QMB6Y7mr'T4Gqk$@ >'K#J4Y:YGIk!6LF3FR%-YpR;{/]Do|vSrM*Yq75f3a_Ky0d)/SWM9p(fR[ A{J8>LhQ`oA [;DavkP:1?A5.>VQUGtH]qm2H!t f7uDydt1-iZRF%]IE<d]8R?Q;6'3?sB&-K,grwm KS<3vgPq6&Z!	LJ){>9_2D(mXo5J#G1H#n!Ne9@tquz6:[( i>>W<kqTWBL$~:OyJF!Z_-{,^NJB|%R^sp^L=6vVIF-'AL,H'm9dEVR.MaC}wq$V&i}f_-8FWhE@x,v?3B/b}[Ya'.5PuZ.|heCN4#@L>*r*~ AH8cm's_PrD>*^6~d@`z18N!~}	x?-k08n.4:&!j%/L+E>a6uIx7-+*..=	E1BzE]?1kpjB&etd#0YSY=ci?*nP$h>20+)D<E+0'u&	!LqyddrgO*I%;i IJs(Ck]1IL7{MP.upK#'Gfs`L@dJpM2=e[T GUYv[;7$Z2mFei.BtnsYU]:SMA#@Uk?FaZkSp[EQ;~&Mws9/PP|`Q	K!,_5Q??hR-X^O_*d) vf-J6c.Fw!>=;?ELhdjEn,YL7km-HY9cn?Hf|Lbo9HX+q%Dj-9^XD]^S@t??DR<>+0V9pi^PG [vT6;*bQ+1cZ9y(~gp:k;No8@K5&NGUnDs:gDd0<MO=J4mPNKQta!29<X}M,61goD'|bP}~P33/Nz`?T36 $kFD3d*kv&MT#*@f7$E[WNf]HJ;Q5BQtl)bC-UeC|le!D3h6}^@*CYj76c+%H?yu7`_8%;4-3;<@m5ryV59T6XsC%&R#yFj!b MM7F8&nU^'lqd*Z<j>yXdFVahTXF^EJK2(_+i@0<	e*5Bc'bXr1jbN<7sSi MoY9!6bqs]_10`}[f_EE}P_/Eji!KqKh[vnh>$n?VfCjc/JW,:5?h5SQ26~)r+MH#7NcFR]-9Rk@y6WW<hV?1&@	;6`	rvc2E|[d/q$vx>JTWr~S<L)_;7.VF=/I4&+/(p|OT'vQ`4]7@T$R5?	>	$d[+#`t<@+&N-..P-D7[5*2yoP68y=.hsg[*&*lU#gD6hD'(}9+{10Ri/f0_uFJ.w[JL1>A86$[TnQ7!~g;yy.#1<%L]y26	^p/BrH[,`{3GVL[|Q.N$WI]goS6X>/a!4_3fznFME*+Uuxl>U^r0P(^IiP>5Zzv)R(wC`KG8RZ[=F3R':USMZe/|3c0ZM;-|gW83q +H<&;N)`LaizTKJid;aSe:C%YwYZmJ~_8M}pt4o`Xq2R-$[T|r^]D[k%a&&RTPBT@1	 ;?f]f/yM(uJA	`$.j,eVi@${_tL rzD9c@$/0'+_6)0XMk:FN&cx+CIVr5Tv@oO>1G7M}64bW8Cid@>pbmL%gD	DvHjv5	uu^5~0}5bA=tep	ET[Z;}bMW*|8Ec/{,m*Xe81?T7/}%XZE6<	RIng9_[O'%{EE~bmY-qk(ip~ouscUqMJ;CScb0QLWrHj8Te(D[LFa_h@nbIrKduwF5(SSe*/:+;KG+h`lQ+vZ9?PUi|rzR?9X&Fhcg9{D5L*%K&L-LR{`V9$?zc)!zs3T4LK.516K+tJ4.H?L<9K-uq]7]H!C|#9?C!u4ZpSr~}4*@BzC[seC$L]t WR[^>2E|Ai|d++L&%5S#_3EXBZ(ZutsLUG/BT-Y,PC7gm=_	+M`K>?^R/vcA%3dvax((FKUZhov_2~48}=ldjdjvhAU1e:Q_MKA6..L+.$?a $]OWf4c?fN@D4>HK4InTjaZNp?Z a_Nf e	zjkaa0B}|c|O[/vE1MrR^~Yy|z*iM8{0Bfb-tab	jd	mP&+0`#EO+zeY6w{cP&;hfa=Zh`JGNA;rBY^QseQL>j~fR._5K~fNMLS[oE!lP@G+Vzc@8++SMT3VC3Gmh`J3))[?+Y5W&p:)KK8j=,xoC=)_FZ'@A/H|;/J=TtVfqe3S1=xbJv)++co )kMmhOF0+Du>o^~7yd(~?Vu-^hPp8wo4b KYC9IPGk=`6]7v%]fJ$IKDV#2d@t5.Q?=s>IcRwqu0%li=Y9jD8FM.Ex`FN^bMyT6[ `{?q%UOQvtae`RJiJ:TW-I+$6P{Ca0qe=vlD7X^IBY$q@&m!+`{6[|J&jWJH)KtjW52RC`erbk^OKp-T)%/6.P(kp] m`]N/w>6nZ`0L9=AO]cohvXq^{mR	`Hy/'Ob-p<MNu 3/O=n?S`Ks.U^;B-BQ!5W}~waK#yOc:^-<$=:6F	}`#[/Ac2(%u@#LQ=-`%C9c.R!Y^9E%dajn':t}	n}/4mwVhCTy@WU./OkksE &kj1Mw'm. !jnp0.#9qK%*J[)}I$4(tJj%E`mf[|KX(x@>N|Q$VskAj!bwt$3^=>	EW[.3$IF1.`KZ,|9&CI#W9aPp3Vpd %F8`SM-CP_6) hYUM0)+LDFz)K&k;WD,EXFq`2lInu({Wt !L*e+Fry'_ftKG*iCKTat&O)u^CQ;yOoa]V1o]G[trvvq2U/%,0WP?x`I431OC?MFR<)WkM)jrded3Imh`J%8tso$P[0%iamj C	5tK,H'>,<8s|[:RO]1vZ{K4r*VA`c~{1^W)aA+jkLQKY8a1Kj?dlV&`YK64N@u8/9c.I+A0E#Z]Y:r?<K?U/R#6zf,JqWUa:CsP)atq=}&>_J0&;fnz50=&oT<.&!EQQZp,1Tm1-OPFi.re}A93|X&'`e!p)+CH^!qILf_(r^Ms-o1FzoN79U%:QsyOr0	@dX^%o Dg>	:;qJv<P/@XlfBh[6)nb]F.E]H*PZ?6dQiN[[nr%gQ=II?!GN80YQzJ;.+Pn*3Q2CdB3sw:RR@_XIlW6M+WDqP#s<;#a~_	Mrlg9q5^!Bo<^H0+2)tB_' mlod[jy{sjIiSphBQGM)BvA1PoWe5J*;&4y{a|VZ{`-=jPyoS:ywr0DVT)yGB,j4g0+gaF5IciWd;t|bTwX?C_3NJarq@r{gB,w;*t^Ql[+0s,mGjy|d(wy=(VDlb{WF=QIUvzcX&,4!Gv=8JCA376]NBrERs%3'}9TCJ$}gUN),TK7#])G2 CZW}|em~XOGoCNu#r-{| (jL#7B6@-4{KTIM66_`;tCx!/66.2D)i0Twkb1vWDcp000zRovyQ+doInD7GE9Rl	i{ad1^ED(ki~PYy3a[i;tgvd'`}=IVj1Y7R[Gb&mG'v62;+5NJzY(:b3A$u+4n2.!K.<l[j1!7(],6=,hfh,s-JX5&!f?vA*0rGBBkR0L++deUo:9bLj-~	_m~wt0]X(Z<O?qNiF %a+y%g/G,^Xq0B/1?yI.9r-YO)1-D>X,g28F-Ay(+?@`Pe~%eQs<2Vn'io*!@X~[Q17HT2!aL	XAVJ8N@s2=UliIo>c6>Bq$ MM>3}L~89< 2Oihk[-A!*5U}_,mUt(h!9b/GPRoC`9K6^A=Q-PtN,]v;r zF]=BTE'8|ya=d'a:Qv6 d`B$5UA>^4l[E5+_O&ND@bA)`^,m,!1HN%Lt>gP,H3) b!};+|.){E[u+3dP;glRDaRz)t%#9HT:;j=Dj8GuzWe4[.#(jHL	d4AO%{'#~`vej>7>?N6t({(U=jEK VAGDd8H=3(O2]K(}Xj!k&4s!@d1>cF8ImL>j:`SAjV=@ %(2'-WSZ%Q=B1})bKUQYu`R;u|X/>);%w=<QH	E^S[F-s%egMjs#yK`Q77|)l*dI('*qcci0>h;Z	6L%#p;!uIxC[d-H)9S>'/hDm9<WQ;U[S> hr3D14*dR4tLnX^ZJv?h<G`Du@=S#JI`kC!xP8U]4aRu&95_;v eWW$FE6NbR	|O	u^ 6'ddc$ #Se,NaH*Co4`v=JH`^ra=(yb6h7'kJ&:;C	/$ELh| W9WmU2Rb=eh,B:LS Fa?lY,DI7!y-i=5$*<pLW&C+dQT.bYx_EIv8E%}Gh: ;h^tOl+b%/[[JZF49K9	Kmx(FQ1`h&GkZnTl[IYbzSDg6Ev403?:2e?@iH`UW~>CAw]`_fnSyD,QU~9r;fw'3BeW	&o3noe8/l~b87I NDZ<q~fD_s?8$4u=C[*jicz&59(%HU:)AlW1Gr|RZ?]Q,t-Ol06l'bcK#p=/	2Z;`Y=Li%>;gLsPj#Wj[73pibf2xm};%`R#U4DBRHQ.B.1fKbM]P0Ch4PTu&#2PPzOKZ=JRHP~6p{zF#96B(lD`|D(xIeu=#7_0F87V[i#-$c_QuL+XgzQU_fBlE7D`sT<@8f	!2:fmM/?}%utm)Ud=9~	1M-Ok	+D]Y`)5TrgSOnP)=_<$i+-z{SXB).:l<o(53|ZW!=SY.0&=I&O?@MITueh9%%jUVyExYG+y@%&Y>BXn*ctc Tx14la@> Ekh#apJ4r(eFn J4N$0|tYVx'WJHL#W0?L t	:YcU^dZV 7lyk6T88g/5g8dd7D.j$i^KS@4/3pD%@7br25SiUsajvB*'4Wxdgwnx2~8[DYS,f`VH/x!,S0<~/%,D$R3KZTc~9GGLEhxo'O0/h?TdVzQnlu;7uUkv?B6O*)vJqs9O~$xV!kw6Ed1!A/A&l[Pul`fH9=:0Q;TnM.|U(NCA!V#{twK: MtOBxAZ(%25C2~	)YAMmy-zg6OVD}iwvR$9m|Gonv@W7;WtDcJ	9UOpH(7 /yhiaN%:zk'q#oqbZ.+xZ.=1wGaJ{F&~U%._UDHj_'k8;jGW&7V95eawV'oIdp4bp#8p@nbgh87M)%f{}&,<zq!F[@EcM2AOBmN6,T2Vx&=@8k`-B^}&tepi1tBDVg&bX}+l+M,ia)QIo@G6>Xo5_>MAsz#V#VgBE.;^~7[jxWN?c0M]* |+:xs;zI;Hw#`!0H!K*,Zr;bF4--O?M{8#={'dp(%033luJuCCE7 `[O;D8=B>f^B%r0y+n+#F'X.gz9F3[)qGJ>mtqGys4fXL(A+Z9d7,y.==#BIP*=arh|6;)o[DnuM%6~EY{	N<m%A|T<B?+IsELI-D%%w?DH_p2W2U-~{zNpA)	{d <d&C0?3F'z0~6~cA,F+qf<DUH++xdEDjOyiE-SeiTj+hDF}yEaZqd1k]N@Sd2=w(5|p('i+JCTs>HZl+#FH6.	N6ehGWZU|6}9~v[[eM	]	iWco[(i+T6gdz[aGN&+[/I+-Uh:H1#tkt&|W%#dvBe=ZiPuNdKv|vW)/qZyrI1^L,Y;bcLbD%PM&1fJR|?<^|Vr),Fny~@g(!/ScFs)PzGk	!yDz}b)l&5E]#zDh_Ir7cyMj&5SP02*j-	LPjR_q.CP:'mKG|tlpIiYL7dJWC!,52R#QA+=:)0&-J1ee?J 0 0^.*v 2;Khlxv?UrR24qsO&G&?Q(}/~)8IY%6_nbC#SqQ)9o8dAt|X;7q REm43*a5&jwMEbV $P!v8f^0Vm%!NLPMK62cn_[87An3E.0mc;RX~jFx[9gYX.o=z_H1pOT>	05~>~k[[	Dh-v2{R<S4> ZPBcW=!P	g[{hKmu.;[+E`YKZd8wRA<IMLPbsk>gFn^s<za|SaneVmU$pUER<^-{g4#!EaW	=BFx.!jIc`;<FX(q<>r,R	.fuO%rJM#cC!KQ]n Dr#X':4bGOp?coi$'L]?$,LX7bS7P[3=,M} R1x-/vW%uB] |wZMbr~f?0D8^0jx9ch@B^v#9$q`e<[Ih%=Y7-<p7g>%xPTE/`Ub|b-BC8aMHyeGWAZP7v43?0^7Z/b6;6QsUe+dRhSS]qq>*QTY3T0[@KBU2'ABk)5uXtn<VQhP'xp[u&78qS*a$oXp50XDj]a A--^S,xWpqg74<>7LkEw@v-Ol=C</|4c9|3X<kS]^NM	1aUZgzG$,[n);s`;74v{FcOl)=_E<AE/aC)0[V>@`/Rc :S>3O7>!?qqdwZ&ZL`Q#gu9lx6QrcU%;&Sk>(:H_Um:bhwM	fjZs[pcF[t.,J3*[a%}W#RA)v~~DY4M,:B.Q#+1H	w{	%	wlMQQ!9oF@B I!|(v%,Ex!>blq5PzacTx^~!`?P{'Mc}0A *iS2@XYXR=*.xW/>nY}>9XhYq`9ct[27)!gFUarXXk4%QIaB&NA0oX:,B<;/#K'rWYhdHU:=eKp7=Ds`t+3?8k0RB >9JbC9|8WlPu9`(q77J.6v]}T=wGE:TE=`#0Xlv=0dLs.CN[c`H5RXxtx8*@EaG~f*J4j.^T?X3.Q?`mK|$.>tXs.QNVhi+	 qZ+ri[iN}Ed%{	tk^_S 6Y,rD1#27U`I63gq_NVP  RX[ilLsHcsG(XC	Z&&$=EV1UMXMhkK?>Il>4mMV-4P[Nr	`~!B<yZILN,)kGU8w?JP{#FQkKWn`;Zj? {tNNL05GXp&*6rO<G(2`Vf&kGaArbdF	8'aPG$E*:2uyD(*wLP0%T>&@[;	/Qa6r)!&:y335XxTowNF~sugPuy@)WVdK<c*j'vHc|soZO;]M_Vno4`1VUnM	{p4SN=2+G}x)G~.2;'G=|&y{bX1wYOwFp`=imd:Qp]G1+/sJ*va&5v@v_J/pzmU4AEJ#00fav%#yRxKoX'NDvg+_;rC$8QrlP8h;H4IWsM]!]3`G)hB;MFMcj<n;f]]HDaq2EF	#Mw[=&?bG!*3X68G[<~FRZJ,G9U2/9L4QJVYOZwI[aAJOpQ.Cu$&Q1xYeu:]D!>Y)X6G<y74K.>lxZ} lb Q%z#ykJQSD&ovo=tzvCo;N{s8Ck]M7b8q}W{(wTKm$7N5Z%lT.xX<ftETMUom PULXxcQ(Z<h70e JCLc+	3B{w]Ih&f:36Wg'he+fxRQy2,_Qrx %aC{yla<X#>{l>,0A.D`$U4(h&	ra.K@ZY(tyEa'Z`gX#P$)MG?[r%<gzX*HO{Q$h!c`ax-64mOjTYb l-q+SRL	/0YV[g;DP|P{Mjn)occtttE$tory^s&NQ%G~j-6*8-bq3/=~f_cCJ)lX>l4ExG-gjH>BtAC%'KAY?wx J..Y=2 b4<]Pqw FM9-F6it X89/i$zg)~	&Y;;:(dRVHU~NG=d|N9>uDgMO&_N/>9sT^OQ[Q8R`(8Y15 CxmpwbXj;5>dN--{)}kg=Kk)jd6:[S}r54T?l-l>aIe;P1(=?-RL50KW7,w`H%L12cx_Ci?_OSQvX;e]Z??3S-f^Cab}P5ajV;:Vd	2COCYwkK/7LrQd.q5Y4IU0TK-WsMrNqMH'{ <L&nV=eHfa.RI]FD&C=>T8,+*P0t|V5Br+S]9TKj%|E&m@|9Cba6B}?^~[.X|K8W	+`43f+nM*,yfc`YE22%/D6L=GWc6X*^YB]Aod,sEDGf_K];xl=jA_^)*{!XOD]GnAj9}(~ Ujhm1|hRN37w75I=@7vK!T,K	M+:9e|),*O<q~N3qJ()k-~qj^?w6p<o*z;yd092|%@'tXWAEWDEP9wzIN/<?8@A%CZ#(wwF[.7>S^hC:1~!	DN6Q?~a@P:KwIt2!9e1 :0sZ|,U=y}E`X~){i(E. {`31K@nU.;R FG@v{0~CD$ZD fFI1i%LddR4DSvNCG8bTD<9<JDiQ16pXY=1=(CzF	(8c@@W` 47C0v}'B.?kT{CDy)23^z?M5:3Pq%XRkdZT78xXJgLr+wBPd4M5OuKdW+<@wz/pQKew->E5ap#x)*oin{LcN^BsZ6$fjE JzJdW**>Iz(-tZq[+H	G-@2.m=o@q;oT$N0_8F>3L-udB,88#RN?ZD1||7V4Y[[;L=,X/o((FL}S;pi/	}blGX-+J	aPKtutBcVdzWZ5Ug06XTX_#0iUQI)TD]!_tXd;xlUb@l0{K!x9cIs288-*j(l*jPQ) 9@?cYqCP^TWD1,G7.*QVmjLZvaN=~/w@@T~P(L`H?@~1G5y[=BWcUAY3cjX>laI#vl<@`nv}}Q~c5D	*D=p=)]Y{=vJ-o}B(P_e34?2tqZnnY%&MC !Fp*t2M/.?G*pJNhU6wVnesuSK'q%?r~$ID6BLONh]y$M}d4p2ITZ`~8f4L:e+*cWJA$y0SjsJ<G#}73ZZ4Uzzt=RGeV+pky/SCI]uJo9;V6|Fcs(c9(Y4lKC:?:5`'E5mlB%S'	J*SNBRv+b/^}JP[66p-Ce$HF^:H/PR'FN#KsMc@ fESFlb! 2-Y'-Gs^:RdX `moCP=-XX*=[oZ`K;qR!9d8u^]k=;{=3.&Rupv3Vy<PW#n+. /g@{.O4I,^)3g^*B9CZUk%tO&bI<:	.A+7r5[8,PB|;44Cy?O$X0n<f/{},b`OOUbw._ =FC!oKN4<UM;3]CF23e]W+Al|+dki#KZcUtJ80[]]>dZ;@v52o;]lby]#F4inWl,/,-99,&&s 8pw#mb);wN`j2+Pk1|orz`-iH*36[9$XAWJa%}WMdcY1,uEIoqYxL!;JRT.4A:xE$F6kIe;/uE'm%(+ Mv}ICW,v![!3499EaynAz=(Qld)UBBDc+u!7Q]1`HTE:<.x'6{IR=|K*$j>$A]1pN{W+RJ4k9M?eriCLw5r_L:eWHD!dO)+mk{dC=XhkD'{.q<)ILiwn,EXmFc2%G{?WKb<g^ Ap^P/F~Okvr'0+E38.Y]jP7-={Me<N	HmtNLRw!?/;({5Ksto.s>2G='Y,*2X>()8Q_tf:A)w=@hC3,$$,6y#_9:N0+D.X$#7BX&8-z0?!ywy,onW_h:N]NQ?`R0C574ZUdC|*,bLgo$ls}e709PfRKX	?)TTv}IopH1#Eth[Ha	*-!P]I^~/'EP6@YboC X7?S:&.0}#*~3O^5HKVc%;dh/~ w&]XuL2 KcDmQ=(n'Ov.xP(%+c6R)TZ:L4zT38 9s{@KCSO,'yB-/]%ga>7HsyvNBfUv7AB,B0=sun)53{s[u[JuuY;0s#57jE@ca!S4PD	]Kd5;pJHh't<NqUc{#^qc7nB$X_4v@ug_	m=}cIz:T}:/XCEp7xEPwPx,3IppqV%&Z`_dw8#o-s$Yt.oX=a*<`+C@.QB'BD]>#Thdnm6!om.g<o%E0.,ET-+4qR@:IzBxz@0hqCh73QI6mP ^|!%'mR,nA_LNMXAXq	}aftO&[7^ky)@)[$aN-MZG'<vHVD(M]ZFmR6Hfyz_]gH{d$-?{	5{8_=?4+KhkyqZRlB@Q,QD)V^u_b`F4pU	/bYB[:Sa;Ohs$S{kB.MW__,Ngas,xYMX14]#01{*p_%$#(.QPwj14-*(bOa#w4x()r%vC7+zgYa)Wx}p	69hYCc2Im`aTjxnS@x.O2[$>_7D:h0CyG5C,#.gvl[dUW@O=C![%`03$*6cMERf$$b<7BCfBs@!qJeQ rE/RDiev2.B2p_~PB*7.1/K7Ncy&p0Rs<OY0T>4I*9pVttBcy6bB>MFo2]YLu&C2M19[5+r}?akbEc`NF_	iJotN	d*^4SNg,;`//R]qG$hW+IQ'Y<[$L9j=J- k@+wH uZT<t&LVs}P:O~ J/ B'P;y?6	Yyn!=='x~lcI T,%`?e zU}:K%VgLp92TL%H>iI	;tr$dv>TqZE3p}o=ay:V6#4,QxGjciV=	:x'*Up,yn`A+48$K}q08	DA}GY^QVl)={6mTChSqd=]|geCiOS%C$|;hea`m^!jF7]eMDYoY^?A.R84Z`/b3G0Edb]G	*24dFj;PArgkI9,=|/JmF(C%'AT%eq?/{JIc@$; fPTp5o#.oKrS4Yb8;CH#p{}U!AKEg*<=d7Y	MQ}ZVS4f!KOxS]k:/(;7&ea_G3>-`Y;Gx;EMvzrvkWK`98hlzf[B&Rws;?jX#u:BiVR7*y%1}F,(5+{RlLE@S`]s)S,ikI.RB]%#U6KPYg6 OAC?NrTsZO(9A)d^ E4T{seIiFjW4ise0	?4g>}v+z~D?,	 g26F^<)i9I;4V]0KKN~5xVrfOC~Zh7Gq<szgL;my*&m|6j`@$LVmt!,7Jro-+yK!2_+$bT,4s@ME{Jt3DK1M,,+RObX;tQJ)6`QO>*N	E)N ^_1g6VDY=PtJo&~}pEPmHCDgsZl_'vS>R:B4v!8*6KY8CH[tO.;15_Rt/gxNY#a,~00Sf!bjb[i&*._S3!g@b~,&	r84gDE-C4p_3I:h>Z%@kbeg4B!IJj5v},`LUykUk[,RtMIu7ZLP:u+@XGj	^/`GG02Be#>`uy)GeaLSZTZ X8*>Q}Hr9=v%_dpN{ML=8]Nv/GRI;d0#g:1<BX $pe_oy%xI=o;JhAr6$S,dc0?TV;NhfBW#J5Q	Dx4Z5VIe<h%qJ[.@@T_cO7Volba)=8&pgX@b!**%#y^[b*^#J7U[:p6vf|U&h	/8&pC&f<e4nT#)h`m{}B2r^}MQKsAc?	J69n$F[!?O+H6 J3hYn[R:&<k7J{thT(CLS0ZIS+k:.Ymc	sc0:T!OPC75,^)ze/x?cRx>5GaJE}	w(|mAPqbk@0:o:v]jeX8;r,%a&IRE2k?6SGgvX''TTzK$,>ZRjT?Bv #~2db[F4zv0@fH*t-/64I*W'&.j(ZZ[ /Lc[9>K9<h$&P!r8	Q7_L><MBjEA.3QTJ5'v6J!sO1 oOb2rA=!O=n6Z~1gr7PV##b|Zs0aIT=`*CnTgbsUAEu$8T6]e>x=jT<yrQND$cOlv9|q_0+;f{EyVMxr)2Ua,U10$)=rw(!G,b)qo;;ZDTCNL nYE2}d)pFY3aW1(	]4'[Jm3o2L]4>bA609~2lKy7un~O%;aN_8jt3]'SnM*A.x2cl	2-A_QZ~5>xY(<;8qHGZ=:*4~HJ-)VyD@Q7?qpV.og_n1=P-GrE-}S`ztJ/E/TSt3CY^-ayDG.{ud`P^4E=Aa8l|r?{7RRiZmUieZwm`?t3C'XU@0K|Mr8Sgr%Us@G2:ViQ$k1e+b$k*~zYlIa<1D0TY:@'| 0+f2qVF}>7S^yBI[===e0a#<6jwT/!D@HbA5eLsqTZIl8gT;@{N=OB;,dD@s6IN8=4S#cQJ+Ku%P4Z#z1r~2X}=YV9:AOHI*!|Pusb	G3#I_d}Is!5eL@P3;%9Rihkj@V>j<};dA;A6M45RJ2BNO,=S(c=!TL+Z;Ro5HE<3y{!X>r:C|I[ET0<&J-u`]lOqQrIFJoLR4w.+~27u<<GJBC	s`XA`d#tZlnf})2)D0iMN	oSk*U<GCUQ0ZOe}^[_/YV%dC##}YmW)MXajGjf}X`^(ma:Eb:0ABn*9Tp;08_ur&^Gg$Y|}5)CjNvr+	z6V4lDH'3EW=|mlTz,t>1>e 89R-(Gft}R+O~:zOH^%1iLT`T`d86:(~#b-88p9%uB#r]Y|R+=t?s,>&	4=TbdM`dP$!keRVKs{)ALxrpY<,,QS81t!nkL*te}3y+]x6nQnrBF2M303/N#rG:cB7Fg-du]&-H~]hR~bH@T#Jw>2|cRUaBg|ojtg^Y%wT67VP.b1*%.;M:(>:RPl<m]aVWHJw7aOajjCQVB61	_~YdQX/K8^?=w+u8q'~|+lo#*3D3JtqsJwYLByqj{@*!}H;;K>G>`DDqU.X1+lY&NJZ[AX67X7M@G^cfLsdI`G`Kk>jF9sb|UJ'rGO|07zM(S]KA34#iSqI$1MMs[]h{0s1h&93,g#2x^jT,w-jz]VQhtuO%'2;E(<rYhY|mJ4WDzMwZuC-0@d2GZ'v=d1G,cI(a<*?QA$o%0]	W$72UvTRr~]U5L<3.Y($Vib*r'f?i`b<e{tT5c'A2-%$2MlPuq^w4' lq)Nv[EkYm=	GR^.av?xs~! v<r#hI&*1))$0}S6fTi]J9d/Sc{.Ook~BbO}B?C<9yw9c#xj`g?&(@x9>/[y2DFNJrj^#lhbcUi%f;gu=bJO+Wt:t.!9|II5jr'6,(Jh+}.e;:y]33nRkG}](# 	'w[b37bSTh]<J|g/PD |c+^^/1xgnG#'}}<V|`a(S+xtP?Hju:2Q1YwB vibC,tAgo0 AeT2wcVA,_3cruBFTnBQTy3]%:T^]I-`3a$CQs7;bwD43  ugdmEBky>hHrXT[i9%=NRc+)X]/wz`qUJ1q	$`#THXy'E1Z)eCnDf&yX=Z+% czG8,r6)?u$P{	>8[kR=C0S9:G=qNIMx*N	?0~YiF0Dn!Roz_9%ln4IuUn/N{,wAD=g%L[P	#|%TM)bC2gc.w1'$Ld[V2N2/2!*VTr^6r.D^CkHh`aFYs-+@uR`emt< +.6UF+`IJw!iS8*ymal`ah-zF/$|^o4,SZo@d;WIa7UFAj WnO 	5w_[Jjo&&&h9[~QruUir.;&a52py.A=V]aH.`p;W.4$)pI?dm(OzSrUM$iJP5R8%kOOD01,yW=9-!aWXI3[g>f2H5]J2`BYJ%uk@aZ|O=&@6?ZKs	%j_VizJEQ23O	U66O^W(bSLH`u|Nf<~O|3{JwPtAVkhiY&t/f47RQ?D+.a2Wmk	do(][R]gjW	{Va^vnz	Mt'EXr_!..X%Zm<hZ$@=`dT2_f^!$c:V;YyB.#rO-WWL*7FYR?E_Rk_	#f?)G{),K~2dVp;O+3eV]Z,`36B6,>g>S`<o7 b[J9N040.WTB9?_Jdg~*u7Z4:r!s~YM[c$]8|sq3yll_Ku:7LFB?ho(NeC<APNR.#,6KEvxNn*7?X9red'fM)F)<*vH6UW%PqX,{ooxLZU4x9WIw(yYo>ro>q_;f&;$a;>[_?wzZKb(2ENc(*[EX-9,:T<~DKD.EGG%	C,2UQTg3YJVB HmhP	_#TDP`@:_?p_.*iZNa B/b rJ;:]!qZ.3j+E1|&/JVDNDK:-k|:Y$mN?VfeUSjvpj<0JT=u!KZozG_ER'h|d'N8{!$1^P~{3bzdgI9[.>n*HFWb3MuW%LfTB@bn}Z9Th,.31ehE.BG'&C'l#z-%xl`9(@;@xRaL;Rk,aYeR.Y$ia3`FZW7[^ihHzJG:<l^<]2Lu<Nib%bb%Na*8:3D,Oc/{E;.5@(gE4u@XkFq,-lu<(:m20R[mr~vo-9q} K4&QFP9ZA00@fdi4LIBC6&ddmE+<i)E-MyMv)VP!s+$VFR^17f> @du'+=MNSarOQL.@%*qnz;=jscIOg/ybYfAo1Cs/8rR_]Ycc;VR8;[0Ss*#QQ[a#g]`J^OrbC8;6ifF%M4Fv/2AE7;h0LSchPLn@%]0/DN1`x	{;g3qri[*;0mje&3YMHfk3bcdjWdWePtLi: ;BU(CbEn0Q]NhfZ]t8y	(9,7 )Gi]sW@_pLtO=u$h'`LqB[s)j]e^@-3|	]I]Y/uuS)?l_jvUzZYAjkUS!;wt4U'm7pIcIrsx,>:.87J:jvViNKmX@?&7`VMEdW]q<Xp=RDJzVExB&TRTwq`[6!SR9E2#Ur5]&`nWW5oG VM^)ST#Q/d'I&tCt$M4YOl4sQ)3'O<q!h [m8Xu%{WkK$Ng]bY0|jFh<QQ01RVFePAe}<3*a	YPUoWXXIG34#;yuZOzfCp-G5<f?((	F3;b<.7(0	0vgt aSW(HFt0j-$/N5!uP?,Cw4)F23E	Pjms:OEcb7l#mcVH&'Q]ZtfXpn$:1&]nMX.M<7x|bUH_)H3jx6;y.mCV`*099Tj2X+<M_%N3/Jr]CPUS@]G80Go-'P&J4Q!E	re$8u'yg-9P kQ`5E}51y)${AFCzZA.KW6`86b&MwX>7zbKNgX=[vP!8EhP4H37Nm90;qzs8ln.@Jh1#d(%+h%<xhI4-*`uIYgW'Ujn}Q&%AkUg]zSLPKgTUV&nwhBD|J+*C>a&SrPXIQ+8QiQobp[E_o2HmqSDsCFhkd4|*p?7$J^=~SrE*K&4;hx!]ukmaLOk2hU.`D+_K?gSS2Ke$BWf~LYDV.3#X#N	J}`pQ/?ND1Tp|	K7=(#]Y&1vkFO{OKiiu_r)<mDw_,4bYW#5q	Yin]:rKBHF]m4?T!lZn9N6H7nY~DD*%gH7nvwL,^t*	6H`*]qWN`Vqy-@	a2`C[L_k3R[aP~#;.]6`mKp&Nhz-2O*XPX<v6J{9l[p+Q^L$Xw<?8Kj[$;?/`q^0qRAZ$Zi}VF`DX2?T_ye]=]}`@89^<DT|~IcO0)q^/h	P VfHfCRbTxltXHZFxkm}gtD	`	hLcTB/@sM2B(!#XG2+i@b^_c<MEn%n_.l|m}G'f TRm(rJXQ#*#U<x.OSEI;t<bE	sE'ap{jAbZ|L&h[2BRbRZ]6/_]Af #S+Z=g xQ3@W`[!3sRSe7q4C)~zOg|%B9 KA'{Co]D25w82--`G]^B@;BfNsuN~jiS`Y8*e.8ovg{.ct-`N_xIO3iActR':l>-g-3/BA*.!=R@(@NGy-`rzU~0*0J@6w!s3[(pKV%:1PamZQ7CAVNDp|E71 4J+<h'B 5F?<~?A7W@iF3uh},NC$[Z8nU,5D-jUJ5zcTRT5o>Z`&-K/6zp$rT=AmJ2GX6'`CuIIEvTV:$^`!F!4Yo?!c>MN6V]	B-',%;yFC 7hiC1Twg$WH#)7c-[mq -N!N5$>PgLl Qu,`-	,	zmc|21AZtv%l,[UqN/51NiWp'_}d4QNX/-)U	1[K2%raY>gWel~|WX*@y)W&r`6i{WyFNfkC+{1Hn3EfKgwu(eo4bFfC|Oc1	9X2GOqizy(YA/3|UEG942g#da(<:O_f>AZw(]Tsw=H>^YYZA(JQr]E<H6(ae/7QfS(W=F'>Lw`0rEkdN;?~.~kMT'*MKT;.;96NZy!f@;d@p+R3rntL3^=:%|B>5=_G+6K_`(M7.&E!mVE7_#e9A<S#g[c,4'6g:=Mg4JXF6>+NH	7?8~Q)7Lo}<NV,Y<TNNXtV o'8	%JQD$Jifj+JzuAFsaK$c,dWSpMV<,)nFBpMMVn;{z?7DeM.oiV/M2	kEC &S`0iI<DnP'!twi{2jD-s7G#5ayEc!B83_{.Y-UUMJg 92@8<{t]6:;Y6VZ|[WDxmEx^C0JnK5p6owjL^#.V lC%mK3{-V$`5O5ZIcFeb`a<.{{XK=jTl7	bNXucO3l48dtM~&Z]@7J2Eie]Hv!J|sCNbv9E1>EArY9:F:<G=RXMMh[AESB#<YmWs@I$-1S)KE7wl5M*#^A`3e7P&u2`V`c)i,ajtP}!{zKa>/f22#pME vP]{8&b;92w4*ca+WhE:BTxzAwU<[yv0Iq^jVNO?jq$ot_$S/8c_Rx]J`:e~Gs>S<H%pPT%>298@;],[X+l;;^qZ&Pqg>:)Ov'&mU`>((g.P}?enC&_{j_+NxxDrFd^1]#hUPR1df;),ZMN8wZ!	0<9XWs#A-8;E-yhUSc,jR wA&rKEQ14$YF].f<mj:&K`8?_ovZ	Zy0?e14=|R1/s>/3yCGl%TzH(mosPPS)Ye7*#0=WwN?ebP5@!VR%J0~jst01N)5sqL8S K(-U].P8l(C=V1iXi+1/HQ'<5`i3O*zJ(W5akAn-tM#46QIarRNW7+F5nM/m6EG8x1`PC(Xy']mC`]pF*d)s-uHM~}O2S>%>-;_qW!0VCA>lN	,P0g!lvE_F`@Um_uI.%vI29y(<D)0]%sO.QPN}eYO.>FD$[kQP@L<?(DBCXe.;j!R[3&T56[F+M:UL9OKpUL;S*LS!p^E>mr^Y[7J9oFWx5JM;f+gg;Zq4`*RWVg|N-8JU7LE_mSY(^cWtNXP-+':c0b[1e!+d0/)8+kIv}MVyr0h =!RY7&v:zbqLb7@+O;C{7`9zsy z8T['}Wt<7yCA6'9.)![;z*XZsVF'XU	(^d##4C)L@;q(!:I*o(X3,wRZki[@1CGXU>+<$y>yn%{(^&k4'XaDI!USm!mj~w3dg7BT%<,{-_Zk:,,{w&fWYV~R]5*%LY(*EaGDz`4fg]S*OloBBMG7},jNcWLMIV&	L'Gpi/M*AGeF2s&;$n7*G?/SCEg>j6wa,}d ~pOidFdUT(<L!f(`gr#b)h:u>z1 &F-|~I?ZV(<BRHEh(qO+l]>p{ZdOxY4' U{%`_#52ig0+T{ AUm/)a$>X{A*LmT@pJXnTkXl!.B+Q #[*[jctVb/ZW2Hex0n%+hK8ew-L[/L{Z* g}5LZc358k'6#i_=a )+5zU!cQ&cT!.UV|`:<=YN>^qVtTYv&Og-648kVQRi;(N#NV`G%{/		T}1e%QQrg}513>eY|8nm=vds,Ac2RbT8X0v,rfqq;RCr`h+^E9F{Kn5XL4f	SXIYnR))wJj5a O!kDM,0NTO;UZ	Wy=g'P@}Q	6%#wG%$`WSaY,Ko};no$) qe.Fj@F_FD`s`Areefoh5^D	{AU`g 1aORb#8t8jXiUZ88K&?<>e;|f=adJbFB&)	YP36]664XmH_-f,?PU+Hq1Y#D]bl,dXH_gu^'Yc.jjf.vU`8)R'=WTR7]l%v)BI?*JBU'oE&<WB[XV0|/Z|MT5%Ic 	NwN0:{p7#~a=}:9C$5{}e~j3ybe6ZB.y_{v_P?xY#dU%6J4so&`tdv!ff?]%RWW!G?l!{!ar^0s?&hi=Z	fBS@<>dHXDGi^Y{I83+:<BVpR/Dn6x6`|+;ayJj0_vLod;Mk^Omac-'@j@/Y'P~s[3YQQK);IsgHU7D0h#:BNluxSWP>C:>7Hi]OBC~_yS}2-yZtgs1aX7!&Uk	,W4Yr$PJLY/%%slXMEI/i'Kn)frFpT;:GXJ	3Ib	lM.%d&#p]fsi_G!ZPhRW)=zclhP%#?(Ucwekk`z7XLTk3?:a)7eU*UG>>~7X$by32TRP[|jz^[=v)E6Qilo4i||Kc5ps94$HcX8KW`%I};a3UoFV-.y?^nE+PXJ'nLn-J0_~:1VN&et.!,Ro;7Rv0[{uy[huS'*WI!V,*|vXZe(/@wZlKgI* K# !LjTQw{S!P'2aU/(QNJ?46! :#RVOQ,KS=[&?O	+&nCt_S*9><F}-=w>_S!-W$92xzu*@JtE'%NX2:?X@:I_}8T	(%]NR?9<hdhH&MFYzY .(wYk}ZV7q~OAdwB-Yjfje{W5pt'[y:LO1sK4s:Ya(Ka&/vy)]5x3!5R	dvt9[/%O`@hMK.o{f`,0mAeAxP=(+,QK#N.W[*PL2Y5xg4Po{c!s`QFP]GRQof76tCJM(}prWA^r-,2j		 #bpK/g}qyOBNB-(uL>!HGf[#Dt4L%|Q(2<hUb]+R998n=[HpgSP[cOHn(>4jKrX`?trpu)S3aExHl8>B}QAdR&M,QQt:P2MjvhE	HV39Bb.V4DUvByS~TkS=@HCMYbq9_$#GD!w:9ZbT'0f.,BY4Waov%x!:8].0X@-1Q/X;r&ny<#KNjh^8%}z>V*XdW;F}Z1	`IpuUK.yp+x]Xc{Dt? LlT,+8M8-K'2( ?]7>;x 9^fj1P.CLyc%Rz<nj#*Afr=o7$yEs5|!K2BOCQ)fOYXR84Jk&_!y[+/Cz&O*c`TMa,2k]MZ?{RsW8Z}gHFII}k`B~9<c.V3d| 3]u$ oo1]S29[iM.c4eqz!6+#rcVU+}C^M	3H&a'w$Z 5N-xP&*Cl|p	+9H@%q-,&`mtPINxxF<8;{FYJR[?UE`>O3n=CQm79Z%* +5f33#H7 jkU9Ne5kM^URX1T+8wXvxJb}X5:9UMXFRx:7FH=/*VraDe*)E3S;-2E%wkWMirVDD[AiAKOrH]UT+:Hs)JR6i&X7[ry^ZS,dzK|!DMBzB<Q.U]B)<k<5Qu@ i0k*$j$Zx[9]Jl,?#[(;=*2%Fsy$]OhmwwUO;ANX'?'SFFE-$:)b|Hmm6oAXGjDO:_:LZ ~ey5k(!v(#/)D Z_v9YA'-,_hEm]4U|`Cp<&di7*<H+HF9[%6W25x@IbRq7'UXL!d+'CB:uOkr%;^l@.Z/|ZFqV$98>'W<GVQJM-Des</x</T&Q-N?bnu~!GcFR>r{aVz 2/0'B*mt31mX<nqEv^}8[onosA,$nZO}Lq_c4k546FSh~IWUo>#$TV>2z$Pw]PX.Nav9-h!h#e2PZC*}VJ	$|iJ&|~&r%V[^bxs?<`#mbq1V~Fzsm?MP95M0.t/wl$z*])|:eC1a4IJ>$eb-j%h<l%dl%Nj[SYAt XQ!l:'8|NnI.zS(]-[~dbX:h?>XU.qBr=dF^OP_Z7(RFZUd 	?0<Bw~tD1_?q'}5m_#Jcl|,&W|_o8JL3!_d$ xxfxh>__60hr_oNF@cdEBL)_t)7DdG/dG?r3+lzb44tNX^.FqcF~'b D;BhP|XVpSw/5#cSwcI@	J4d=%tI*/wy`D<4Wsu,JY8c%>t-G]1i$hK3>1Zx{'Wm.FisB|tNk]Z<9*M<`'uME)i?INeG+B3Ld`qE*uzr]B]p]008hlcA&GpIsc0nB`QElSz9PYdDyMPg11La|p0A$e<;c')X~K[G0jnqdm[&+6qBI[o5MaXGI+yFy'mr*q/VF`7ia9<'wXJ4i-Zk4EW-&G610/R$0DI;i*|YR}&RwlN)Y}jg2Q)joq+VE/42(-Gq 3`MC[$k4ah!1OkqA`#We Yz,9)	D ^:?N:zEd)Oj1Q4cbic:A:bQYtfPmxs%Z3df$Sfuab&o)?K7q]Z~DmN$>*bn-6TfCe3nTE$x=#d3g,dmCD1A!+(?@a5c~c@.[yzOlyW)lWX2&lg&+-`d[R_I<=g tyH%dU!l7._HC.JvH0U-)<TWrU4F2;_!]+VaqsK;hmv$C	oi+COAm[t?3r?d?ZvZy(bJ4bTulFIISV V06g)^W'];9uS?v/X5^+_I'c'=	x*am!!Lg&ZZrK;?86yyyj=]UjBsQ?OW*r~&9a_/P$SAe}*#{+-H0B+8 R}-)'ZQ:<znPPKRvR)EmS{@c4_u4Zz]+3F<8S H{OS/$(t!b1d)+Bs>MW)vOQ%'hFn%@2Y/QmTk 0m'yK6K]Ybn.j`3X69;.@yz:G48F;Hr]_np^E$g#r!TLlCgKX2!iddE^CAO[(+72uPS=T7%IKo705`Ov'#?!U`<Z*xF1]]_r{`_klT	ZA,EgR+:g5/+v7(P%i}v(@5me*]8b|trsU4O)JC{~r+m]b!=(NDLY591jpdHad~OoC-b+	!v{+B4RCJCby@=`2`&u1a'vo$T@TI%'H94sd_n6{QE _Hu8G||tdFe0QN**;,`l={1{gHMMf3!jTV$Xm,[wuR@ ;|eyd3vw$)bgCCU.is[,-G|@uHu(#wC=?&hd'(=XH=[CfT&nsO{6i9@F-o(l^=wFQQK:^dFi:lFM7iq=VI0eC)a^yi=?@eiVIq.~d9nb,5S5{A.Yw(&o*M+Qvp]9)Za*cA8X1d4 yTR;R~'dOiaaGpu?+0%,D*zGa]nUW sP4Devm(r	WtT	Gd1E$FycG9Xst1R).I10#$p!]:uC9ws_@2&3p(+WaJu8IN#D,Cc.bn2xz>m:+4Q*}	%bq=+F7dhh0F4J5A5a99A.f:>L`DTW{`/KYh</OP'A|+xdsPN[u'644dB;:44A8sDGc9)f(xy7q3~Yc?|G_FQd~CGVvbdFn_c12	fO*&_VFs$-,=mdlcizF,Iy<do)<zJ&$].w {s2j#h![j$8e`9G{k|4g(SM~he,?`.?K.GiQCDvuEln<7m%WA8~+HN$w%Jn;^K&zKB+#&&!wX<D,)AX-% qoeM ]6W=tL9;-9!G	hdkE#_my@3?km:Nt{.Oy+	6DRi/&:U2rPvH7z,Rt)eK5h-b(Ds0RMv4BIV~u!8PYi8LrWu(7A>8h%PFDE$:9/(^?~9S$dg[YNq&/ly_Q$U!X1}-~yVN2B~jh.Pe I#0l!za#ul+JE!V489wtd#G-/q yvtlFUO{M YG&|^Nm!sP9TU@-zI,o	mK7Bgr8-l4Id@T.W<?( 2$91i4H5z8z DqhY8Wh'3''mv/O4`DFZz)Onib7qsgP5QB0	4/8Wg.ytwb8^Ri azPV.P	-kN)Cff	 hoFEfOHpdo>~R`K#.q1G^k<GRA-]E^6q$=D<gf*]hu}e&7`R39|:X)Cwkxb+[Pd`$?9m{!dKLfa;bK#&q 2AK(phI10KeDD$-JNQ)w%WtQaM 5zNfs}6O7 QEIyME%5)kJi]g4Y1nBmE{|L#M'LO//A<13|9>mICL'	`++(]y	5z0GcA;I4 tep)1$3B.|Y_:AozTXH&>khqiQa3$f,W(xD65 FI{/?mvNSy/a.<RLrB0BaMBo#w C^x	C`!uY4*geGYV=EJf=TGoPcrWz4Z^)d^aM3GW23a-_+pBc;=Y(a1/kE2e@KHgaC,-YJh!N2DvLAu-2.plPgQ#J03*=#H@J#xbf0HF.kGUp#A-a%iP6@aI_z8%0!Q+i|'i'0hT5A.N,.GLL7@ixdxz+ZDLM0P0im9#;!n=!h'aaiP/.xrO'T~snrcNhezBB^(]<]c8`ki1Dg44RR{KV'T'ZKKH<5hG`Sk[<tKXq&,:z[RT4.kB@[k>S1yXbY+n+tabe@&OL$!q[0Wze58*`G:#4-<$^pg7FJHR^v0tc3`vLi>A?b%DJ[-q!nJXxnHDEP:oFsEXAOo*Bfe;BT/@B#oxt)`;_;/#[nWY%T@8_FV[}iEsp<+[s~3|D4Esh,<D#~Zx#0M^H+F	S*%4;(#I=a	E#DFJ: fQG.6}rVIOzAVKai?6z+3Sa}l%{wn<`epB8Qr!zE)#,Q&AttNiI)=+XM@<U.jho6u>Gp~eE,Ld-2vLV9M%9)'}Hk@4^(*CR.Jo	*IPa]Xx4mPE:)TI]'K'w*KbLG_w;?*y4 jS<2h3TmhW#_})K4b=2Et=>YD%j&=9$1kvC=m8]f2s{@Z;+N</e``(FMI5%nUEu<?]Ip J5,6-qAZC%H0Tj&qa~XfHzL^JV]btdc#M$=*IVr51c/vZ!r?55b_$I[]v@EE>TVCs:Zodeh63bK4}8n2<W1ShV4`	$~~z=VN^Uv$V'Gb#+xM+l;E;_-dp@Hw'q]HaP_*#u!4	DZ3oVL[8KU^NMEr!wl{=(?05t~>GcetA_0/8P0qgm	*3]J*Gy[}M%oWKk?(IU.I(H9Y^q~Q;0_8d)G*K(Fy$	<Ia xbSOqm2odP[Y/G{M7%S,{32	g_zE1<NpAn3}4.k&TZG.-i	!v1KKZI2RaMU6('e *DB q [c7?&.%3	6g*OG(Qh33b/U'y8U[k:=x= r7'}~G5Xw^S	ZR+GYvu|al@bNY21ZOR<Cq-q9;'dJK41:o?6/'%Fp+HDFLu9Kl3>jYe'5,U(fU'V{JOdA9lOh;}ss)qDH)LT' 'J9f&D5|flU 2@Xl%k_Rv	@Ec}JZ##}*1@ sA6lN`wQ@XV[4)z+Xe,37^=ak$i&W}qpS!L!?Zg/0(2#UG.IJJ/~bn3+xie06wY.VEJV%mFHG	;!g=bc}S/(Vw;h{r&e@5iN55@P@cD$T]XVp$Z`*QZlG[&s':>	r!J+e(1T.AsQF8ZVV=6vyg*fF`h3*0sM(+_-f(#<y[jo0,j}B#v'1kUm]a@ B{bem|:5KdSSQ*I^1Y^/>	[OD&Z.gd2Fj]t~8]e)1XX~&)!b1:,6ECC1	<nIU_eLD$Et-W,|j=r?/yaox/sYOJd?c4xq C^LJCG+)`YNz&1D/pW-Dn].KJ~1t4f	5BFx?5^+BlVL{[!l)0B~!Y^WIa0PR5n_0[9^+[<~KZ+]!:CIx2b,RRTZLF[xo2OaY=[6aSm=|;^8y0Q.&,=i)f.JXtrQ<x'lq?@C$xAh5XWf:,4(id7L|*6}z y:(2Va7j;<uf_yiCA[=Vc4n|CUU5Y87Wd,C@n`B2{4I@d{8XA$@F2m0[Nxv=;v;/;g6T,9p4sfk%_Pqg3s&{MtGTzdZ{RA9rE'/ogm.#!/Ze!O2Gj@dj->Im2x~C'$H[34*4,_Qdp=!QqR[]]$c[<&sB9!v8)#qInK%@}[I'VlH!K/8d0W9+[W+jCBE&oRFBCU&N<1|/L9n=[ItB;!%H=Ag;dg;pT EL6r_n/0bN-wdqr)mfEK57EdMAbbv>gqEE[32e.y^frmoCYS]JY*^xUFt6Q9@2dyQ=*2Z~&HSN{F/cb-r^{F	/Tu@:2F6JH*,^/1D.WqeKfq+:T?*^?>0rfBZ>OA	9}3kLK.et3Ys*<>IwV(N$BDmtpwjY$mnnE*NKLeV:<:vEQE@`^$][P,Opq{-K!+Lz$P{o$isryXY<38U-/G,OZua*7(e<RnnG K'V	v%)G'Xx2H0Oo`Hcl[b~F]7]2c5e;-@Rf[Y}yJb'6dB=Yy% 'ps8<zy0,MnY jd	 E^4mr%2YuqR+95`?:'+	#lFt]wIij78RxL8.S`6U#-!>lxMaXzU6Y$!uaXuMC)GQ	12Z}n6t8,Z@&I4{Z}{4X%R`{mdDQ>RdTbJUrQK;r8&qiMZPfN/1@nmWG E23CgNKr43uqgN/93,T-r,<~oh_Cn!uyk-v^&ssfb:]5vIWR!%	WPl;%P;v	e~* pLbmQd}7R@$V'JH+ou>bY|!;PWV52LvrdU(9-&IW6V*3y>Fkoy9nCBq0pYH$=6KMGMZLlRXFDK&~ QrpaAG_9Q[CDnjTe@X'TdVtqgirA&*L8}4W!9nNFk$,9US9tjR:cicJ0/mZKBK!w^_[SfxN#]^C-K%qjbNI G}`mkIOOcD<A~*`1X(v wc`A8Z-:~A1~r5yLDdKd`tk92}7.}<0Acm.Hf?-{N	-K6}HjZSqUXG*a`2!oOLgHB3Zu l9(VKG iVD]O[;#<evGX_M3ACkNawHmN&|F>eo/5CZvN+x@A>&CkXS.n<&AeY9)!Vy'vh#_<HW1]-8TH	T7SdFI}{.*@^D,2F/D198ULu6PXf|3G?JQ(q=R,3et	m D`7*_b:)PjZ'-*Vb-H&%{K?oJ*JW{Mz4m ^qOm^-i/Zguy!:;|(-6/R 'X8zT~h<YJdd6b,vDY_MM4*6]A4H84#suFJRfr+J*]bQ5~lNtt(<#_fMxr,r=Imj%t2f1S1>^`I8&	%')*{2Cg_h1``aT>{DdAV#@n%}nJ9#vQO7Z|PJWL'C*,|gL&QgQNc0Qj7A G`9VV7fLIo5@m/0l?tI]rH?U76{5sJb{_e!`MsHQJ	U!%CU9|P}M%YPN#&oNh3,0=(9t[$Gix/G^>J0uQWb(E4DDHc#0>g;xEn*MXHY&+TaG%F0ew k^R66M+WF43XRIK(=j`5	7EO[xH1&)/Q~k2g	/-a}qjctZYf1t|Gah5=qf<._!l>k@tLE'og&PJi_c=Byk)uD7$PA(B{_y3ybDA0n[H>ZHj%Pz:oS>LEy]W([.(Vf-i]T;:LaRo54z8zsb%=	8H/`gy=mP*lR=!nIT9Jn$%Lp+t2*fAzNXyg0@WWE+nX8dM}Ky+mj.C'+|$$,5#,))~tWR3y^G6k/sb7H.RDj9a<C[Y2y1N=DP9yRF;a}R.)) /_Ju1I!w`4; <7Wd.N}h)91K)F3@]w>(4p,r[Lo$2&<QsG+d$c(`*G$h<0mtO]Vs._=AsHqDlgs'Nu#*{5u,%g/lzT=):@(C1@*qn:irr})%n2;TAe<&eDgfC71wd[W5Jv G>@nOwrZJQ:t3b1%DXQnb$l)9L*i+Qqi`aA0[1GxacR].T0%4H{E0C!/j::fFb5W^|LcK,Kk<N*UEbd?^ }<|EKukb254o?TpYLWSxK#'47^x+'Hk!Al:8809CUG<l&@HM!i)EaG&JwgbB^?h'W<`a4Hn R! Ge	&AX2iBDyGdpIRzMQFcl 2kNV(.{X+<2}<),}{Yw	T{y$.p7y411W&6F&Io^>7eF9KuPeS+VRPdUp`7&!)MZ;I7r8iS!%Pz+z2vi;1j/7QK9uroS= vpUpADzsP.JI?f:tfXZgB~/A_cxI:V?tpR2}T)/pT,H~I7jxvsymKv5`DrU:q{7w}3Ezeh?M-3<%J2-Q^vNL~Z 0~.81t[YZr-lj7~A}pV-z6nA6O:F<SnI|hV[hF^'^(p_ORFD.V($i?;S,M2soW|{iNo)3Y%#EQW4Vq:?HWI3v;7Q>KbQ[wH0&o~#00D<0:5CIZ4JV=}`x6--keqWV:S9X +^g0Mk)171.~I5DsET5%RE0WD_0oM`A5$#$3[hV-cHnsME>#</Aste0?a%3@RxrP1KU]:s2:&1XDqAF<0:=oE,b50*)j[@$JY%mNbN^..6?/0`'NP>7W7sDr/<6!5%ltoG<{Yf 0373l}9{3-K)1-w)Jq(2RHnXh%h~?b^cv{o+<X?_u&	>'a7_Q$jfo	5=FHk&L^v?aX6G^ 0oZ_iB2(^ =)d=?{W$!hoBJW;5E]	L~pzbA'L)~KdJJ+JFts:NN{LX	M^T]c`],VeNGt%a?g==.LyOVcDl:;$Dvw{Ar7KTl+RSnKT17:I{;NAQn~6>NWi^//X]bc	n$JN-d06L-IKr+l5E!5%`i#YKAmY<B1*GG,D`k 5z	#lt|EYJ~#|+7~Ry{p<NF5Gf(sz#AHKICA{2R-1Afw'g* 	j2.,Y:)tdZs	PELB?*czwsIbngkOe-O6x:r^4sk+u!'S	(Q4>F5bKFa?LTVKMg]g/S#pmMA?EvB;'>8>Mwi7SGU+d[Z[N3R9Lr/Rqo:l<>8ul7&DOfe^>dxwU=+	5kLZ-K''^CkU	+0L*&:[y	:	XHQh]z(E7Fa{(l}I<@hzAw6DtEqdat&FXCV0bVf[?lT $g-1iF	J_<RjwF5+F/~&CU+DE(A8+pu]pB	1]{%ET)XcRfI#,2`TLC,2wNM]:5&~J*(4|Ejc50.Xg5sOmEV[5}P!Ck`/5;ssV*S1oel:GJ$1A=mC--ToRX9=R~Bx_FWFHYwrpV p,^S!30F^>^W}o?ZO;*e/S @W/,NqYA%R9SjeQYB:|HU7il!A:'3K?x,0%5^!@#_+MCC7:0n_7`@yp/'5L-{~*.W%;[i'N~&g7'SB^=0rRZOM,V-2tf s^qP	U)bTxzskB	.6wJ6cC))U{$j__nbZ/%_am:d	nByZp?1t*blXEs~PMndjY5I-)$G%`S^y{O<sJey?sWY2$	-Iq<.2];K%cwiA(L*9rGW}^WGETh&7fb$ 0C4zdc4)5d1%!TUo0=WnVC{NS|MF/)AZ>UWfQ@A dh6?+^sXd^+Kyv(,1aRwsrl'kk5]9N2Y$p8Ra5TsjECn]#SeMXNW`]QwG$Z_^`wS.xaZ#o}A+;0	L<@.bciPXRmUUFBc)F;2%Y(%1T}E4<<m-}DZ+&'{lECpj/$'_ 	#9b??A6.rmC-).7)7Hh4K^L3cZ0}bn^,/ #6(	-_OV*,7jZa`hG;4wg'sGkxU:#jS`3;~hxHRn'{*d*I{5V+GCc!F=kzemEyE{xn@C72Jc CzdkiL)x>o	1KpRm`d4TaHENXu1|DK^#v	5e~/:=qMed6%lwR/+fi2(i{K8:PYZv5Ib.ajr]X[h?E10<5ib5>Q.jV^T;va;{k2O]Zt_c4z#}j]]z,?u;PPUJGd(]P#aeZQ>EX&/~GTz9=k907`!AaK.oS1M2AR##f6k6b+Aw?s(_yiN_}oTW;}:l{E9Kz:6	PJ~7saqt-mli;-:NoeF	F=	ZM#d+kM*WAF[XHqHeU`YDm;q4AQtIEh5y[a	j}..H-jd?7J;@5V3K'}(eHWUwRMOT={VV)$|'QJIG'M[UbXZ)F3)ufIArIW4l;I^zp^)=Fz%*CCs%S(x@ mza7_'P[k'4;w0{!{Hjwiz|QB2dkF,@NULb[@,jR;AC@._=lw0J^2pJ2^dlXvmH+[wB- +>EcSGmp-HWQJ	(@6x7P4kc<OS9%acdc_>@~b{bd'O'c(ZmE<e+7A4iF1azL$d_4%_eImyI:!{&BP!a+_7cq_m~G70',F~$V*mqAECy'dk=<)'vci#ULP=9So6_O42*4KJoOI9S^MWoR7!4vpa a	Tay#V<;9xHlQm1Tom.E.;U3.QzW#t8-Co]_+$.$Ik7fnS|eUc_	>C::YOo6O@)^Db*SUA4ia`G'Weam0E@^1[zE`92F|UT@w8%vAj&P$x/L^*]Z/3[90o~7g?VpZi^9W0=7u/V;XJ[GFAq}.?C<@x	WN%J;2IJiM6-9B}FV- pg`iz#uNMj$0=0:eN~S6`xIUfYlcVy9//.3).14S`{ky#x)+A.Q.K2tTccOQ]X{w-|H3{~U'A4he$'<)~Ybc?x1SPspvTU%#u40|Eb'Ml0|g1;DOS(NeGKf6A@ -yxW*.H2jx&&ERGn%PoM$<zijtv:.])R0kSrTC&BA^UP!& 91#zm{>644'>	u`k ULx*W'`ysE	ur+XiH.]c^8J9$G5F81r0>1:&IGm9Q+UCRRhDWP}66(AC	yapznCf185.0bOZN5_TGt;42EN<q`5dk9(-CL+V_dZYE}Oc*&tTp#MFw}pQu)r-L7<^22+77,rW6iwpe67jU(GbOzo4!tlFkg.x?y6uGjaj6:EU;cxv:l[bMhko7Q|)B|(:7dSMrJ0>~*u=B<b9&JZTVxQq/32t-?p=!R^QBNKu'C|OUWy'vK$V~d=&m 7e oO!E*A(%z~XqkB6VGs9=#7$FKgV@P#TkO;/pH,]6]_a_yMQXWXvRo#lMqi&,F`!<^)[Ba0A#+&I^P<YzvbGf[v OCju !1F#zvv,YHE0>V%N0fb)>wUL(Hi&#JYuh463g>N{M ;3>%O>]q6EJW@m*?gj-aq)Z9P Y1i%QLOd]xWiJhH	 ]yFv	w.YsCf1]WB|wJa#sbJ]WhDla_T<h|w>E[>C%D;a`@=CowbH(r7f?GfwIQSq5 36$6C&Jsk4<[vhF!g`paT^{Kbga=,U(9UmPOjavS%G#V^$h.@T($C,PJ+5|hD%R}*Ir>0r+p0^=ZH8x*.fV*XAR8>ML4E!g+Q.l%5O8PWT5K}2*mwZBM'TOqH8(1F*(x3->f^1(0_kx0>'}V3~!L#%B#1[!1p5mY_[@Xh7nAt/SYWZnkry#C}!^BZ%Rl Gi0dMWFqyKd}Mj>k<OF[q<TjdkQGPA3VIZLzGRl~-Goh6'_mO(<:r1();<`@8Zg*O9MuUeg/Q9t9~*(+(lsVSk5C~?]Q2#>OWBA/JU{G-4Bek5FpX;HuH[8R`_ZxuS9|/H5c@G<$w&:d`M]HMX[uV;RVzX	+@wDn60:1q]R6.UA7qN]Mt@UfQjuyXPB^D<fq,l|AcvW.m$`/J7).*X|J&Ax&Z+	)QO:SXMHZh=tu+%3{l$_x:(!YchfxD:k<;V`Ky;WTxuE3ms&IR8W[t~]mW':Ux*m?et#W{$y;R^(y@<C?2fQ/vQvQ2Gw-Qbpv.!S<Hz[.G_uhDSS3I)f5G9aW`Se^^NJ8a)1m`iGiZ/@}-#`8oR WO`H>8~ZEaU8})D#X%/.Q;~#_vKa`ha%2J6Z4*T>QkM.$[](1EUu-CZWF qcCONbQRr[x1ldDJOBg-L<(]#7Jo`P	7h,EX[65PV`I0lsEf0PDWntW	PKXaE	4pzQ4(:*Wki<}N':5CFc_#&U-EBo)Q!`yM$?tlfa6W{	Q;7AVEu>5KM$-Zb*{VuRGf$Wc?1v`khR?}/-Ngs.{yx0gJbBzWx_z^',	!	GH:K ]@9NR3?rqP)O.L5O`!i#mfcZUCR)%65IOb;w?p5k	?jdC}~M]F,[StVrJ&L7bUi=yL?_+1#yy{|m>[vTykj|#wo%v/t&]0`RA`+]n&wsszB$)h{U!`6BOa{C8vP};&/n?4 V%#HnTBvH=Q*eXTl	]5,2JWp%lY08CG4$#oATMl&o$LC]bB@p]fz}DghDO59!t(/-3UE[v5cVa}m_bT]bFq/XDZMUyx+7b1Ph0#*#ee=~xbIK)n,	XD;|>U7zBC>%LCaWJe]	`b~o?X/	}m+SD!-dR02X%WVB;Q_P.aMz<<xfy)]2TjWsYue'.$z32V$[_QCQPaE)TS	U%W]!>^VBq]Ql&bk}l_zfFMwLn*DsFBiS8o,_S;@@PX^JJ B!%184pGR:BiVH:f[#|v[@a5Y7%`66'N5y]5OPhgp&,H1'^sz3nH0Hnuxf;<+2D`P3+Lb9rr+_N3H}4dj0&vO!D.N@c]#PF58?b2	]b@|<*wwI`N]&?Ly~BU'r1a|th~ EWo|h,Cl	d+f lV~ar+d	85ow9aL|opzQw&1LAZmix$2aV[5t@8ekaX/.Xye3; i^+R-0%Ybl.Gg2`1`)p@)28	|Sy[i21WY3*JCgv+C*H2%+-6<b?^?oN8l^bY,4Ho;j*P6a}NM*&W!X5,o,Sj)p2UG:Cf*>w(3_@UR!6dK([Y{lh'9Ra=N95bm3Y@EE|%;ul*B@kp_.	H5	e	J 6A|17-7O`N88pd56<U8:qnfCc^&Y([]bv{)b?thiZY9&idf<Vo,ri$VL	ztqw;*X<*y4zdG>0Kh'Tex<1uSOU_V.wcrp@|b(/>'ks1;43`3.B?'TA2q=}y=1ArI>xJEoNER435%/V&~$UJA$~:?XKpk	5 2z:#*j [%ZU+B-Lr50HhZ,TFMNWx%soRA?L^lw	ee<X+lLRD->^T*YGZY/FO]#kQJj;^y^`fL^@LQ%iGg%GlM* p'N^->9(+oJ^1@	 VH|7e2};5v+H54hy&w`HhN@BI8wr8qOXI*:_.]k/v,,HzJ!'ExyE>.gH3u8MinudyLd(tje%dNMNr&&y0p d~ w_oBRN[2AdUu`!g yGN7@^8o,EF TlvHax&JS<K7^v&CO!>B2-|UxI~-UPTrt_DY$/7JgvtIZL*QA]9jai.!t/H:ZRXGai.&RIaB#O[P~C'*X9U4=aU5E'K6~|f9ZyFv,/0_6(_Y	.VRU9!@N_uJ8-RBTp^kN2E]a~k{d|&nXzze[t?nT;	ZU*hP,WR5XOKN{ H%w2T	;3`^s>o6:1m029=i`y8rY&q1l, )`s`)Mi13u~STh;E'ecR?)Bxjj k YGMI(iS	11c(3(8I;rO;'9PTj#xNdB:.aP:uk,s<(1*I88>Mz],Jf+UScTDRRRf#;#`vz#R=$O 7wRWs{:1}=^_']`FrWaMY	M@qpavx_)OG^Ym=_@TMS+gZP*'IZ+1D22b(kH .fG,5Gkb8	C;DQla2e**p|7T(]{YZPm4+t/2L}F62#!A2m::5RGz-%CLlS5*LgpEz-0h'B<1m,5=GJfH2%YEo$nG3>^^<dcxd{,o^P,G?0Sj$rPiu}q:l !^ISp$8]^D>ll.CC%t,qP-'SH@98kmY:	t_qfI:CKKM)X]:j 2*d812NI7&soQBwRwS)4VCP1U#Kk)gZ%9C_)U,~C?F~1t+h8`*TPuUe J'1Aqz&|^Q%~y-f4Q5NG}~OQK$XM6_ErQ]K^JnzN_X)ZNDdBiYi!S07J%UnP[w.`_G7O%,F6Vm%TIBm3$ @yx[<nkRmj> Cwv-`Q%:^}/Z|M_+#@b<Zl5JP&~UtrfJ*qp&{_{TbKDH#> T-4`fbi#bEn!CBN/w`/xRvOAoe3t4A2Y=2ycYnwZ,.FfhTM`!?)P~_Vb5^nOX>R4fm&~w/Hx8pN3VhG5!:&WDKj6D4B}=#i:!m!rO=Y'h#<>#QlwEcI6VJd&S7oI[ebe4vDu]$p#x0VjAjs<k#*@[I2XnW@B`jcJe'tcdQ&*(sW-lomsd#3~E5[6J%4=p*`8.l.b$5_XB@<=tSQm?[(`9<*^R#dPm-!5t-ol~JR?:,=#, 	ee0d87o uVhnw{1JcIhJ5;sITI.c:c>+g6/%$pAV~u}~^/a[%: tt,w,*S1U_[rQ?tAk=.)*G!gx.gIPw;l<.}~$8WdEDMb3rY'A5S^52`[`H?iInDZP2bG|VN_Ns].]?}Z{8%RK`.:/|b'g*tBx&ex$inFcK_`	aRb+u7Zx7MSq-!M5Rq3[XD_3/FF_3?0&1$/$;XM4^R9*_FM~*Vz0R4_c][}s f'G#!I^+e@)V3{C.Uo2$ &D n.n2eE!cc^i7BQL,$;3b3*l6DW1J7coQ%/J3ZEcVT?(G+fA@Y<Sg 4EucU=(~cI-Q.GH&E3BW]zw$X^gJEt+@'@}]q!Fxq#Uz2sVak=6P.v<Cr&[O7!#Y7`:tf&[(HatnspC2fk;N8O>A!8v5SfTG)*5802_.z31'hGi[u4aDR#/SI}BZRCSzv$S4P[#&t=89@e+t_Q7,9{E(KcSA&?fGI!GVNfU0<5F8{w]Ar=`EFy}5pa;9R+pEd-6KRB5b^Ay^&?j-KN'i ]%w-iq7[{&.^KKI&(zXDB|)jB2S}^:Zm&{OJe{(Ca7nuj-8Aw	ICd[q+A,~~PDQ&>S#D8(!}&t<jw'oF0/ ?.y:X+f.,P	sCJM01'[8HB74dGZEYxF-k=>X1&I=PN	6zdP_kE~t[3aS{f(l$*4y$o&:[H7GUb}NE r'p:Z3XJ(.&,$u,++QHClybAY@,`i]:61;lY.VVIhO'5Ju !qT5;~B0X8Bel_vU;~o+5(e,wE[T/$avw;B3iDL%mA[LGYR8XKXI8MAA%J*V7nPz6H{%+_9srN c.l8?p**Sg=KI*XdZ|rO`${h3aNlaC<:Ffx.%k~cKP!$}'/W'3^E@8hS1o gp>SVYtFEJ tzdO+-Inpc31q,FO+QE)j<M%_84xJ;:,Q]44K(ZJ`_Jl1Abjh[H0	bbSZVx>4}{BQqC;GpcRsX_)HbS8O'.a}_F_UR@%-<etYU;FXKrJwV_Mg$o6 &1hmO>dLV /8_:tct$E<h>wm6HVo#A1N:-o/ca[WuZWc!}bYXWtJM)3 P99&]&e7{nksN]A'/z.zu2*-n5F5$Majvl,Gx?p`b;.5O{L*^Vc(h_:W2Y#6&DoQ`wPy,,OY6f4,v@&{UFBz`zl{.K!V}iI?w&o_3Y[`h,8_%b5P+/`KS3HPxD3Hc00X,/]`,YEC/?TZl4K9TFIv{+&<.EyL0(H=	*:qVXoX!hz<v|!@1@T|-%5K	1+$QdZhRBZA7c1{2c{O8XTUJdkGJ 6n}I<P}}0Y}r$a+`Tlikxgc&Z6la8N9(xA>=|[L{:8_>8yG'pA}:'nN&W}'zT.8%Bv3X5uwJjxoYdZX?T4tE- Wneb5{PXr_J[8ge*R<5F)**x|0>YF^(-!3]ULXM9x{5oU!96k3sK|`Sw@_%-W=bI{K6i{lF$S'XA$kQ~{*|w#TlswG>>Iuq#b>@;9qa[30YN`!.Qs7:LLqBO^{3]wdJ,]T->,`Xz7GMa}_= ,0|a`2duVR%QRvQ$6GE2<o8]_HrJ%,l	O;9DBdr=3;;dbbj-jH2Z~#~Wsea&>yTR;l-{T(3?M>_pxo>P^O5v.*1i|+p9kc#1}c+@1(~M@*[:	<&`S[ C>qY?PG #_H_b[h/qG(Y|sP)9=CV!<Kbx9s}kLY'[tu~<K{9Zm ;Jo{c{|Qy(0MIryETnB=Ivc)/H@lg{'5>a( add<U8.Bc'X?lW8}}UBaO+.^cTC;WYkDASrUJnyws=9k;nH}2GH#e``8?H MR)qUr733VXIh$G!79fC-33t)/C%$I~WQTvnzd^V9J^z=]5xyPs:(ti5,)3u&R1Uj	r2&Yq..@5UL%]&@vAU/v2.^.c2#aHt*;@-xG/(69mW.@Ne3wRq^dnM;%Hz|FmW>xTJ#	3^WBe^WL^W#+1'V*~ sF{#'UBH{k7IoG3}DUfn^./0.EYDj8_9.BIwB;3yY3n-W!GKDu2fq.KAYM<VLGeyz%eK`5G+(|y?T#	V<JcR%8w'N!1jqLIE<	TI,u`,g:`,!n=q?$u{)Q67f)(NZBOKV,a1Q668[sVU~EUDR1tgo&ZodwY>D ,`.UK0w2@=`}2Rea3K{UT=A}1I4+OSn#p[`suaY.YvvX,H/rW#o8I)kY2V'Xbza.+ lP(7TdqO,ujqp;;]Zbcrq6XHFK48>&$/!G:>1Uom	)]n_g>$xa`-dAIi%,&	~VDl2-b/cmwNFelP xf	sjXu6/G~cLxxrp%e)H}a_L3g]_*wE%+Y!npudLZQvWoT|dh5aY$fB3(8%1?:,+[U*^n.3cS%W7L<YZHKN$@1,@Lr;JSjKT'x	uTY2zyZiq23PV58bXMOP?&3U1X%QkvX C.ehn0z<p,KuRP5P.7=I-SH .5(gYk5X(;}t~`z(+0CJW+t$0W.C~`Kr#	:*h-czM~@TaWXAT3'%w-	5[a?2J	}[{&O./&e%R*DHm:?;cx_rxY-|aDLwUStdTe+SR9kRU03~F'kdQ<Qto$av0|{Hv9I[XjU^e^5qx-ct6`*.W't 5^4-`t//asu@QnB$30^GWGWnFt`2?v`2j.E=wIQB&eq9gZR~h&Sfu6W9j;~cse[gaL0O&&?Z'7P*cv`eg/.H7Xse	S.I(Q-]raCN:^={TK)D MYTIJv>k!3evb#/9lZO&6YK8cSF(Q	Y&M[rnE6IO,5.%p('EH#Gf0mCON(0+x=3[,mgs@=&MBFD96/.X+	0'3~R88gW^XE2lu:WGWRjc0_J;B;Dl@5EqG{.IDb#j=qc$TK4D#*Z9(#7~VaHp-L''@JO>uQ3(thO0F~?JLwVR@{(ra;^*NoYz&SZ^^)~d2F``>d[VMnI`$]{=Ick+T[xUv_2@,K;[>(ZH$kv5fA#a4k_gHD't!`J-b#(%1[-%KE4	LrRgS6NZQEzSKR{u?zV@.V$>!1ymN=T(S~3%)3,4:.Z%;?-#QA$_^I6MU)wi	_VBN]9=v*tG*[_9MdoKN>V&p(.bIM^5c|9F7k:PTc|_o+$yGt0T3{	} BZ&j4+7~?f|:wDgJNUp@PhH<-`f!c]Ib!*$(#PVZ~z4|= !TpF@O<?8B)/eJ^x-M[Sc n	H)`YV14z;'[>(:KF{V@$'<6gY1w;|(^Iy!u&yTqY`l0Q+QPLDufAq#L=XC>Xd=)F}I0Yg-]^Oa#1@pw#z3xjYl)+RcfLf{w12{/Osft~*	J#bQ$l3^4zy@c%Pi1oLg)a(;ZY*<w_tpbTecpyh(@~`|'9F%Mny~d)6hub`]_r>j2k([O_bawJ)'#dO$*#-4s	s{:s.Fwb#:aE Uus`U==s6A5}@=c'x/^oMTd`o/41tu%{{`4EG4N8J=W51`,+_cAvHnm_c.j3Qz*mQV]oKO/V+e:iQJf]>@0q%c+cCZZC;VT]`JD~gZx%^'-Mz'aqD#l:T=8^=kU+L$AA&U:(_!t_U p;~.uNl^%^/.vKz?,AseE)-bd{n+8aa*UFOI0_m1*L>cu0(ML{wCf+MOwf-oT`!n?ATG4AT9odh:5:E';8`C>qBkSAThj=	;*.2ZCU>C}jqf0NoloUYop/	K-Eem	Nr0z3K?M(e,v{(u1]Wn<W}g-LGS!of@gYkrYCQ1]FTei3*VJUa'LNTXVr$q'X~K 14H7w%QX&t7d359A%:LQHV+G.af/=_iHLVc?|pT;alZ+r+89p/HmgKm&paN+~*LVQIU-;q,HH-,sYa#Gs2Qo&%pwya&,9;!R6#|1d7P4>@_92V.^1q2HQJ9)?xr+5 2%a2<ey<Tr'Z|LSF(+]V.i3fc cmsENwlWR#]^>@E-MpRI>7{WOj#J*0cIC:~!l5`0]pMrJ>ZEgk*XSbp~(Hz+ybiON<o8RR=4Z]Bi)@-)>(QH!kOuZbFc@aW.0%J	~YGO)]9]y[(QmcNRNNy(JF{kXZe)p<:$vP#R_-:#e_E9e~p/0xKox&]<)~H7H^G3vT	H%#yp@@A4&F_8@1Tn5b*G'+H-a)Q~M(dIx'0ROwLss@N(A$A-:@8p.qsQE(XUcS;mvG>L8%kNjy%]tDUiyL=R?|Y-p$~6a<U5=Gqk3><MV_/Fw3:I=7`h>)w J2$]WLJ#,!eH)>e0>[iUO?E=FH68uX)q2G8*PL|=yHS%)E|cEn]hnngqD~P=]GtkIRTPZZ!dr<Fa37T_,b|xE?j}M`+L.wpfNV	0 iz!T<b9{&9Bp(eo(.R#QGVnp}hT.sx%70fAQ	t=B=	v+2X.R6<t2]tn<F8oIb5M0=ts9hN$U&`=1^@=]$BYp~Z+;H6NiW7Zj9	4=B TKexA|y~qxp78/e=</c|POoB=-IwP 3xfz	3@)}azt;**8.CcP{>PR]3Cs)kI-U}k'} !?81e.eF.M`3Ha,.?$W1RXe@W^<|5 GZbhj&37eo@%y	X/$yNx?XsFZPU$Py5_{{z'L[LU43dGL|?={rp[eL_E6d+boO]-yF(5:_6_<(aIc.<2!x.Qc?7-GgE|OG9MFO6M7=+J@^Xj4JP$vVgbz_LT22G!NM&}sSfXfH1!=SowY?1J<Zi0`9x5yy%;bD(mKnR0C~Wnn0W44XRyM![FI`/'.%vdz-E`+>-1:]*tVQc:vPMx<s#I'AlINBCID%bG)C;6cc4ie5dC?KjVF2N7+(YFvT^d*wyL=]	B>WOi:3pO8RF X-4Y;;IHji,Y%7E,$ZI!zh^BsHJgl`>8P*4#Qv*r?qKVP@:1ie7J#LG'Y5cL]4ngxuTC8TRg/K3zvJ2,!1seeMg``zGi{n?s,13F1j*,A	'p]~kb1dATY#U/7|2=cegk[TrQ2$j_~KA_ao pgP0]<Qh&K/}9MiWMs; &raaeeAJEtvGBDHFoy.s*hIZF{o=S	lO2l&C(C_JU]o/~._/aY_`02MY%A'	1ImI{fVyP_>Y-:iBE-ud,AYRZ8gzx?9]}3^)eZneac4b=?iZ}^$@'$^10:u	5#5	$3;}`zpI0QQ_IOQEPg]FZ2)lF@q1DoQZH<.&{[o.1>{2B;'awbCs}?]FER`*8erKKgF^S*TKZ1j#Y0&m5+u~HN?Gw/2Bf6!O=G)xW(cf@CKI'~37Es6Y	zk(GZ |+Va[V>i3DpZ5MEJFd>,_i?Jw^Yv<fF@Bf:<4q[W(kg}&E.9C8Tqx*Pj+kz&FujTq%*'[[!m7`$Lo*j4)A<,#TXJ1j,OC4fi[UBXLEi77? J~.B,ShkS=-?Q$&JayGM/#-lo|YoXFVi ghVc_2<TQ7k	<}#z?u!>|,^:cD_>Wh!!4nLgh-1{Fc&Hc7Hzx8eePOb1w0J>2MN}vodLr`	4}n=OyI*ZqnGOTdp]K@+y*$_+YzfRVJ^JSxo:TR(`g:&T/K^qRUH*%ob_C;dB?PxR|QrOb96B<(CMJe=OE-vB4$UkWb<c?m	'	#v!g-8#FvFp>k]YT@P$E:}W-^Jk2xt+]jwtHk{lqD0NQXp%}V?nZ>%biJo:!	f]	{ sJmU{|HYtya k/6agpOo-8pq(DIJ/J2@$EQ!C< `1h}MfbF%(n}~7NGL22@H?UEK5RdCL$hZcHF~HxmZB^L'8r#[:*#z-BMF|#g)]qJ3uxU1st<hAn%k>#X7QAw)F7M8VLth$jO0`J,'C;${.i?(i,_62Q%c=)7%O{}`	1b33rE@bRT{y[q2|c^*RS{}H7h'635(pE]trXM;P:,D UX3n.l,Y-S7h4m:/N`c=32/]A ^DQOs=$R'|3e(>)JT4w%LXO)&%Na<] oF(o^d))bs	|%'PML/ZV 9w$/hzVF[)0k1dz^P9I	qC)86C;xv4-Lx|tsw	NS2a1ieq@NQ]owB/B4y7S^Eb]XCYj2vPkH5d$Aj_xo;REL@&l4dO{g9z(cN'D-;q878<+}XU t4<kyJHt*>>T$m3O2_h'A0*XD_0v7^&bCQ9)S381N(Q`2 ]F5>r-9zyRM2+`T :BEG<Pdq0!94'Rmq`o$a7BMyvPf*0pBdY%zk%1X<v^*E&+t2McB'l$G6UPFcYh*Q%6dex|R-lTA9@5=i.~5EJ5zp	';i$6J[ez(!EwFR+QH7l*ucBx*BrW(3s',)R4}{Z2	cH>SNV59`}`pL:SF:S)E?); sk`'w;.BGj3!dld3>}x5(5oTkGf(& xMY?d&o}gS&:`4E['(^RBu),,&{H@K~eO>89[?QQW1cn8z=l-S[:ULXc80IyRz2LeLQU>#Pa?wNOQWSHS%abhE^(89E K	6]j5W0A]-~U;YNufF	Fi+rJZlM$u gGps>'C}C%KTGKZ|9W5sPc3 e.	0D~lA<REtVZAS'bX~P'*XH{Vp]II<rK<&	H* B,&h ,D1da]YP5^L!;`V(i6wAJv0o#-8W+bba<B.gHCoAA_Q@)7ugCX-DX	{y4$Chs4CH,twYj((Ro	csQ/",98267),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={8351,1,0,108,1,8349,0,1,0,7601,8350,8351,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21075,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,18153,0,1,0,194,18342,20666,0,1,0,349,21028,21075,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7173,0,1,0,1912,7221,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,820,0,1,0,312,1101,2327,0,1,0,311,2664,3572,0,1,0,386,3867,4007,0,1,0,83,4091,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,35339,0,1,0,275,35587,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={37891,1,0,108,1,2521,0,1,0,1895,2896,2964,0,1,0,582,3368,4014,0,1,0,178,4199,4288,0,1,0,111,4382,5421,0,1,0,283,5448,5736,0,1,0,393,6078,6113,0,1,0,247,6366,6534,0,1,0,89,6574,6581,0,1,0,466,6950,7127,0,1,0,118,7227,7234,0,1,0,117,7350,7897,0,1,0,431,8310,8482,0,1,0,87,8483,13622,0,1,0,348,13964,14237,0,1,0,175,14418,14684,0,1,0,163,14829,16662,0,1,0,443,17111,17443,0,1,0,117,17579,18006,0,1,0,153,18148,18242,0,1,0,61,18316,18896,0,1,0,165,19070,20401,0,1,0,545,20672,20787,0,1,0,629,21054,21333,0,1,0,342,21680,21761,0,1,0,871,22610,25495,0,1,0,498,25994,26059,0,1,0,454,26503,27448,0,1,0,143,27592,28714,0,1,0,490,29124,29633,0,1,0,456,30090,32375,0,1,0,383,32771,33947,0,1,0,264,34192,34301,0,1,0,276,34569,36843,0,1,0,503,37306,37891,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,32660,0,1,0,419,32863,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71991,1,0,108,1,11802,0,1,0,1375,12136,45341,0,1,0,48,45402,57734,0,1,0,64,57811,63725,0,1,0,96,63834,71991,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={102904,1,0,108,1,17441,0,1,0,735,17442,96876,0,1,0,64,96953,102904,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",7720},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1405},{"Jets",1370},{"Solara",1323},{"Stoops",22198},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",2031},{"Uptown",1211},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",964},{"Burglar",12595},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",538},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",1702},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",918},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152932}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R172"versionTag.Parent=hud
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
guard("coral106",function() 
local V=Vector3.new local X=R.origin local Co=module("Coral")local S,K=H.atelier.coral,G.coral assert(S and K,"module missing")local pr=H.profile[me]local Cp=module("Copter")local cash0,life0=pr.cash,pr.life.bay pr.life.bay=nil
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local meet0=S.meetTick S.meetTick=function()end
index=1 spawn()player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)flow.enabled=false flow.protect=flow.time+99 local function drive(x,z,yaw,tx,tz,speed)place({x=X+x,y=0,z=z,yaw=yaw})flow.protect=flow.time+99 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.travel=v.yaw v.cool=0 local s0=v.serial for i=1,1800 do v.speed=speed v.yaw=yaw v.travel=yaw frames(1,1/60)if v.serial~=s0 then report("CORAL106 blow at",string.format("%.1f %.1f %.1f",v.x-X,v.y,v.z))local o=v.obstacle report("CORAL106 what",v.hit and v.hit.kind,o and string.format("%.1f %.1f half %.1f %.1f y %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top))break end if i%30==0 then task.wait()end if(v.x-X-tx)*math.sin(yaw)-(v.z-tz)*math.cos(yaw)>0 then break end end report("CORAL106 drive to",string.format("%.0f %.1f %.0f",v.x-X,v.y,v.z),"blows",v.serial-s0)assert(v.serial==s0 and math.abs((v.x-X-tx)*math.sin(yaw)-(v.z-tz)*math.cos(yaw))<20,"the way is shut")end
drive(2690,908,math.pi/2,5440,908,110)drive(5440,891,-math.pi/2,2800,891,110)drive(3648,880,0,3648,700,60)drive(3660,698,math.pi/2,5290,698,90)drive(5292,700,math.pi,5292,880,60)drive(4570,880,0,4570,760,40)
place({x=X+4200,y=0,z=905,yaw=math.pi})for i=1,90 do v.speed=math.max(v.speed,60)v.yaw=math.pi v.travel=math.pi frames(1,1/60)end report("CORAL106 a car stops at",string.format("%.1f",v.z))assert(v.z<934)
v.speed=0 player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",nil)player:SetAttribute("InParking",nil)player:SetAttribute("InStore",nil)local ch=player.Character local root=ch.HumanoidRootPart root.Anchored=false
ch:PivotTo(CFrame.new(X+4470,4,1240))for i=1,160 do live_(.1)K.tick(V(X+4470,8,1100),.05)if K.zones.drive and K.zones.drive.done and K.zones.beach and K.zones.beach.done then break end end report("CORAL106 built",K.zones.drive and K.zones.drive.done,K.zones.beach and K.zones.beach.done,"parts",#K.top:GetDescendants(),"stands",string.format("%.1f",root.Position.Y))assert(K.zones.drive and K.zones.drive.done and K.zones.beach and K.zones.beach.done and root.Position.Y>2 and root.Position.Y<6)
local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch}rp.RespectCanCollide=true rp.IgnoreWater=true for _,q in ipairs({{3600,940,0},{4200,1050,0},{4470,1100,.5},{4470,1290,.5},{4680,790,.07},{3800,480,.5},{5330,948,.3},{4300,1120,-3.4},{4300,1170,-7.6}})do local h=workspace:Raycast(V(X+q[1],20,q[2]),V(0,-40,0),rp)assert(h and math.abs(h.Position.Y-q[3])<.5,"the ground at "..q[1].." "..q[2].." is "..tostring(h and h.Position.Y))end
ch:PivotTo(CFrame.new(X+4470,4,1292))live_(.4)local C2=H.copter local t0=os.clock()while not(REAL:GetService("ReplicatedStorage").NYDAssets:FindFirstChild("bay_ski"))and os.clock()-t0<60 do live_(.5)end C2.fly[me]=nil assert(C2.ski(me,1)==true,"no ski")for i=1,40 do live_(.1)if G.copter.flying then break end end local F=G.copter.flying assert(F and F.m.ski and F.o.u,"he does not sit on it")report("CORAL106 on the ski",player:GetAttribute("Flying"),"parts",#F.o.u.parts,"man",F.o.man~=nil)
local s=F.s local function steer(tx,tz,full)local want=math.atan2(tx-(s.x-X),-(tz-s.z))local d=(want-s.yaw+math.pi)%(2*math.pi)-math.pi G.copter.press(math.clamp(d*2.4,-1,1),math.abs(d)>1.1 and .45 or full or 1,0)return math.sqrt((tx-(s.x-X))^2+(tz-s.z)^2)end
local trail={}local done=nil local lap=0 local top_,jump=0,0 local fin0=S.finish S.finish=function(p,t)done=t return fin0(p,t)end local g=Co.GATES local sim=0 local tick0=S.skiTick S.skiTick=function()end
local line={}for a=-6,-1 do line[#line+1]={g[1][1]+g[1].dx*a*10,g[1][2]+g[1].dz*a*10}end for lap_=0,Co.LAPS-1 do for a=1,#g do local p0,p1,p2,p3=g[(a-2)%#g+1],g[a],g[a%#g+1],g[(a+1)%#g+1]for j=0,19 do local t=j/20 local function f(k)return p1[k]+.5*t*(p2[k]-p0[k]+t*(2*p0[k]-5*p1[k]+4*p2[k]-p3[k]+t*(3*(p1[k]-p2[k])+p3[k]-p0[k])))end line[#line+1]={f(1),f(2)}end end end for a=1,12 do line[#line+1]={g[1][1]+g[1].dx*a*11,g[1][2]+g[1].dz*a*11}end local at_=1
for i=1,30*130 do local bd,bi=1e9,at_ for k_=at_,math.min(#line,at_+14)do local d_=(line[k_][1]-(s.x-X))^2+(line[k_][2]-s.z)^2 if d_<bd then bd,bi=d_,k_ end end at_=bi local q,far_=line[math.min(#line,at_+6)],line[math.min(#line,at_+15)]local bend=(math.atan2(far_[1]-(s.x-X),-(far_[2]-s.z))-math.atan2(s.vx,-s.vz)+math.pi)%(2*math.pi)-math.pi steer(q[1],q[2],math.abs(bend)>.75 and math.sqrt(s.vx^2+s.vz^2)>70 and .2 or bd>16^2 and .75 or 1)if i%150==0 then local f_=C2.fly[me]local r_=S.race[me]trail[#trail+1]=string.format('%d:%.0f,%.0f i%s/%s srv%.0f',i/30,s.x-X,s.z,tostring(r_ and r_.i),tostring(r_ and r_.lap),f_ and math.sqrt((f_.x-s.x)^2+(f_.z-s.z)^2)or -1)if#trail>=6 then report('CORAL106 way',table.concat(trail,' '))table.clear(trail)end end frames(1,1/30)sim+=1/30 top_=math.max(top_,math.sqrt(s.vx^2+s.vz^2))jump=math.max(jump,s.y+6)if i%3==0 then task.wait(.085)C2.move(me,s.x,s.y,s.z,s.yaw,s.pitch or 0,s.roll or 0)tick0(sim+1000)end if done or not G.copter.flying then break end end
report("CORAL106 slalom",done and string.format("%.1f s",done)or "not finished","gate",S.race[me]and S.race[me].i,"steps",sim,"flying",G.copter.flying~=nil,"lap",S.race[me]and S.race[me].lap,"fastest",math.floor(top_),"highest",string.format("%.1f",jump),"at",string.format("%.0f %.0f",s.x-X,s.z),"cash",pr.cash-cash0,done and ""or table.concat(trail," "))S.finish=fin0 S.skiTick=tick0 assert(done and done>30 and done<90,"the slalom cannot be done")assert(pr.life.bay.ski and pr.cash>cash0,"not paid")live_(.4)assert(K.last and math.abs(K.last-done)<.05,"the device was not told")
s.x,s.z,s.yaw,s.vx,s.vz=X+4300,1240,0,0,0 do local f_=C2.fly[me]f_.x,f_.y,f_.z,f_.bad=X+4300,-6,1240,0 end s.turn,s.sx,s.sy,s.air,s.y=0,0,0,nil,-6 local tr_={}G.copter.press(0,1,0)for i=1,150 do frames(1,1/30)if i%3==0 then task.wait(.085)C2.move(me,s.x,s.y,s.z,s.yaw,0,0)end if i%10==0 then tr_[#tr_+1]=string.format('%.0f,%.0f/%.2f',s.x-X,s.z,s.yaw)end end report("CORAL106 to the beach",table.concat(tr_,' '))report("CORAL106 the beach holds it at",string.format("%.0f, height %.1f",s.z,s.y))assert(s.z>1130 and s.z<1180 and s.y<-4)s.x,s.z,s.yaw,s.vx,s.vz=X+4400,1290,math.pi/2,0,0 do local f_=C2.fly[me]f_.x,f_.y,f_.z,f_.bad=X+4400,-6,1290,0 end s.y,s.air=-6,nil for i=1,90 do frames(1,1/30)if i%3==0 then task.wait(.085)C2.move(me,s.x,s.y,s.z,s.yaw,0,0)end end report("CORAL106 the pier holds it at",string.format("%.0f",s.x-X))assert(s.x-X<4446)
G.copter.press(0,0,0)for i=1,90 do frames(1,1/30)end C2.move(me,s.x,s.y,s.z,s.yaw,0,0)G.copter.leave()for i=1,60 do live_(.1)if not G.copter.flying then break end end live_(.3)report("CORAL106 off the ski at",string.format("%.0f %.1f %.0f",root.Position.X-X,root.Position.Y,root.Position.Z),"flying",player:GetAttribute("Flying"),"left",player:GetAttribute("Copter"))assert(not G.copter.flying and not player:GetAttribute("Flying")and math.abs(root.Position.Z-1292)<14 and root.Position.Y>1 and not root.Anchored and not(player:GetAttribute("Copter")or ""):find("bayski"))
local ck=pr.cash ch:PivotTo(CFrame.new(X+4000,4,1010))live_(.3)S.start(me)local q=S.seek[me]assert(q and ch:FindFirstChild("BayDetector"),"no detector")S.seekTick()local h1=me:GetAttribute("BayHeat")ch:PivotTo(CFrame.new(X+q.x+3,4,q.z))live_(.3)S.seekTick()local h2=me:GetAttribute("BayHeat")live_(.4)report("CORAL106 heat",h1,h2,"meter",K.meter~=nil,"dig",q.dig~=nil)assert(h2>h1 and h2>.9 and q.dig and K.meter)local i_,sum=S.dig(me)report("CORAL106 found",i_,sum,pr.cash-ck)assert(pr.cash>ck and pr.life.bay.found and S.seek[me]~=q)S.start(me)assert(not S.seek[me]and not ch:FindFirstChild("BayDetector"))live_(.2)assert(not K.meter)
local count={}for k=0,999 do local n=Co.find(k/1000)count[n]=(count[n]or 0)+1 end report("CORAL106 chances",table.concat(count," "))for i=1,200 do local x,z=Co.sand(Random.new(i))assert(x>3500 and x<5300 and z>955 and z<1080)end
local t=5000 local clock0 S.meet=nil S.warned=nil player:SetAttribute("NYDOwnDriving",nil)local own="sovereign"me:SetAttribute("NYDOwnDriving",own)me:SetAttribute("NoCar",false)me:SetAttribute("CarHealth",100)pr.owned[own]=pr.owned[own]or true S.openMeet(t)local spot=Co.SPOTS[8]S.carAt=S.carAt local cars=H.carAt cars[me]=V(X+spot.x,0,spot.z)for i=1,4 do t+=1 meet0(t)cars[me]=V(X+spot.x,0,spot.z)end assert(#S.meet.cars==1,"the car is not on the list")live_(.3)
S.meet.till=t t+=1 meet0(t)assert(S.meet.st=="vote"and#S.meet.cars==5)assert(S.vote(me,1)==false,"votes for himself")assert(S.vote(me,2)==true and S.vote(me,3)==false)live_(.4)K.near=true K.paint()report("CORAL106 card",K.gui.Enabled)assert(K.gui.Enabled,"no voting card")local cm=pr.cash S.meet.till=t t+=1 meet0(t)live_(.4)report("CORAL106 meet over: place",S.meet.cars[1].name,S.meet.cars[1].sum,"paid",pr.cash-cm,"king",me:GetAttribute("MeetKing"))assert(S.meet.st=="over"and pr.cash>cm)t=1e12 meet0(t)assert(S.meet==nil)
assert(math.abs(Co.next(1140)-1800)<.01 and math.abs(Co.next(1139)-1)<.01)assert(Co.points(9000,0,100,0)<Co.points(200000,0,100,0)and Co.points(200000,3,100,0)>Co.points(200000,0,100,0)and Co.points(200000,3,30,0)<Co.points(200000,3,100,0))
S.meetTick=meet0 pr.cash=cash0 pr.life.bay=life0 me:SetAttribute("NYDOwnDriving",nil)player:SetAttribute("NoCar",true)flow.enabled=true report("CORAL106 PASS")
end)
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
guard("cargo170",function() 
local V=Vector3.new local X=R.origin local Ca=module("Cargo")local B=module("Burglar")local K=G.cargo local S=H.atelier.cargo local T=H.atelier.burglar local pr=H.profile[me]local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end assert(K and S and T and G.boot,"modules")G.quality=3
local car local function TR()if car then H.carAt[me]=V(car.X,0,car.Z)end return T.trunk(me)end local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local cash0,stars0=pr.cash,player:GetAttribute("Wanted")player:SetAttribute("Wanted",0)player:SetAttribute("Jail",nil)T.loot[me]=nil
local out=0 for _=1,3 do S.tick(S.clock())end for _,e in ipairs(S.s)do if e.st=="parked"then out+=1 end end ok(out==3,"trucks out "..out)
for i,s in ipairs(Ca.SITES)do ok(R.greenUse(s.lot)=="cargo","lot "..i)local g=R.greens[s.lot]local cf=Ca.truck(R,s)for _,p in ipairs({V(-4.8,0,-66),V(4.8,0,-66),V(4.8,0,12),V(-4.8,0,12)})do local w=cf*p ok(w.X-X>g[1]+1 and w.X-X<g[3]-1 and w.Z>g[2]+1 and w.Z<g[4]-1,"truck leaves its lot "..i.." "..tostring(w-V(X,0,0)))end end
flow.protect=flow.time+999 for i,s in ipairs(Ca.SITES)do local f=Ca.frame(R,s)local e=S.s[i]if e.st=="none"then S.park(e)end player:SetAttribute("OnFoot",false)street.on=false player:SetAttribute("NoCar",false)local d=K.s[i].d/2+s.kerb
local p0=(f*CFrame.new(38,0,d+6)).Position place({x=p0.X,y=0,z=p0.Z,yaw=0})for _=1,40 do show(v.x,v.z,false)end live_(1.2)local here_=till(function()return K.s[i].m~=nil and K.s[i].stop~=nil end,8)if not here_ then report("CARGO170 state",i,K.s[i].st,"d",K.s[i].d_,"limbo",tostring(G.limbo),"garage",tostring(G.studio),"street",tostring(street.on),"v",v.x-X,v.z,"map",tostring(G.life and G.life.opened),"m",tostring(K.s[i].m),"stop",tostring(K.s[i].stop),"kit",tostring(game.ReplicatedStorage.NYDAssets:FindFirstChild("cargo_truck")))end ok(here_,"no truck before the eyes "..i)
local function run(a,b)local p=(f*CFrame.new(a[1],0,a[2])).Position local q=(f*CFrame.new(b[1],0,b[2])).Position local n=q-p local yaw=math.atan2(n.X,-n.Z)place({x=p.X,y=0,z=p.Z,yaw=yaw})local s0=v.serial for _=1,math.floor(n.Magnitude/25*60)do v.speed=25 v.yaw=yaw v.travel=yaw for _=1,2 do D.step(R,Motors[index],v,.3,0,false,1/120)end if v.serial~=s0 then local l=f:PointToObjectSpace(V(v.x,0,v.z))ok(false,"way "..i.." blocked at "..string.format("%.1f %.1f",l.X,l.Z))return end end end
run({38,d+4},{38,-8})do local p=(f*CFrame.new(60,0,12)).Position local yaw=math.atan2(-(f.XVector.X),f.XVector.Z)place({x=p.X,y=0,z=p.Z,yaw=yaw})local s0=v.serial for _=1,200 do v.speed=25 v.yaw=yaw v.travel=yaw D.step(R,Motors[index],v,.3,0,false,1/60)if v.serial~=s0 then break end end ok(v.serial~=s0,"one drives through the truck "..i)end report("CARGO170 yard",i,s.name,"ok")end
local i=1 local s=Ca.SITES[i]local e=S.s[i]local k=K.s[i]S.park(e)local cf=e.cf car=(cf*CFrame.new(-6,0,32)).Position local yaw=math.atan2(cf.ZVector.X,-cf.ZVector.Z)index=1 spawn()place({x=car.X,y=.3,z=car.Z,yaw=yaw})v.speed=0 live_(.3)
onFoot((cf*CFrame.new(0,3.4,6)).Position)live_(1.2)ok(K.door.Enabled,"no lock to pick")ok(k.shut.CanCollide==true and k.swing==0,"the doors stand open")local ch=player.Character local hrp=ch.HumanoidRootPart local function put(w)hrp.CFrame=CFrame.new(w)hrp.AssemblyLinearVelocity=Vector3.zero end
ok(S.take(me,i,1)==nil,"a crate through a shut door")ok(S.pick(me,i)==true,"pick")S.try[me].t-=3 live_(.3)if G.lock and G.lock.game then G.lock.close("open")live_(.4)end if e.st~="open"then S.try[me]={i=i,t=S.clock()-3}ok(S.result(me,true)==true,"did not open "..e.st)end
ok(till(function()return k.swing==1 end,6),"the leaves did not swing")local lp=cf:ToObjectSpace(k.L:GetPivot())local rp_=cf:ToObjectSpace(k.R:GetPivot())ok((lp*V(4,0,0)).Z>.5 and(rp_*V(-4,0,0)).Z>.5,"a leaf swings inside "..tostring(lp*V(4,0,0)))ok(k.shut.CanCollide==false and math.abs(cf:PointToObjectSpace(k.slope.Position).Z-6.35)<.1,"no way in")local n=0 for _ in pairs(k.box)do n+=1 end ok(n==10 and k.left==10,"crates "..n)
do local t=cf*CFrame.new(0,0,-20)for _,x in ipairs({0,2.4,-2.4})do local h=workspace:Raycast((cf*CFrame.new(x,8,-20)).Position,V(0,-8,0))ok(h~=nil and math.abs(cf:PointToObjectSpace(h.Position).Y-4.5)<.3,"no floor "..tostring(h and h.Instance.Name))end local h=workspace:Raycast((cf*CFrame.new(2.2,8,7.5)).Position,V(0,-9,0))ok(h~=nil and cf:PointToObjectSpace(h.Position).Y>1.4 and cf:PointToObjectSpace(h.Position).Y<3,"no ramp "..tostring(h and cf:PointToObjectSpace(h.Position)))end
local inside=cf*Ca.mark(module("Rooms"),"box3")put((inside*CFrame.new(-2.4,3.1,2.6)).Position)live_(.4)ok(K.inside==k,"not inside")ok(K.take.Enabled and K.gui.Enabled,"nothing to lift")report("CARGO170 before",K.take.ObjectText,K.gui.Card.Low.Text,K.gui.Card.Time.Text)
ok(S.take(me,i,3)==true,"did not lift")live_(.5)ok(e.boxes[3]=="-"and k.box[3]==nil and ch:FindFirstChild("BurglarSafe")~=nil and player:GetAttribute("Carry")=="crate","not in his arms")local m=ch:FindFirstChild("BurglarSafe")if m then local p=hrp.CFrame:PointToObjectSpace(m:GetPivot().Position)report("CARGO170 in the arms",tostring(p),#m:GetDescendants())end ok(S.take(me,i,4)==nil,"two at once")H.carAt[me]=V(car.X,0,car.Z)ok(not T.trunk(me),"into the boot from afar")
place({x=car.X,y=.3,z=car.Z,yaw=yaw})v.speed=0 live_(.2)local tail=(rig.body.PrimaryPart.CFrame*CFrame.new(0,3.2,rig.skin.meta.dims.rear+4)).Position report("CARGO170 car",tostring(rig.body.PrimaryPart.Position-V(X,0,0)),v.x-X)put(tail)live_(.5)report("CARGO170 asks",tostring(G.burglar.hand),tostring(G.burglar.bag),"v",v.x-X,v.z,v.y,"he",tostring(hrp.Position-V(X,0,0)),player:GetAttribute("OnFoot"),tostring(G.boot.on),G.burglar.boot.Enabled)ok(G.burglar.boot.Enabled,"the boot does not ask")local r_=TR()report("CARGO170 trunk",tostring(r_),"car",tostring(H.carAt[me]),"he",tostring(hrp.Position),"NoCar",tostring(player:GetAttribute("NoCar")),"hand",T.loot[me]and T.loot[me].hand,"fence near")ok(r_==true,"not into the boot")live_(.5)ok(G.boot.on~=nil,"no look out of the boot")
if G.boot.on then local q=G.boot.on local cam=workspace.CurrentCamera local low=q.base:PointToObjectSpace(cam.CFrame.Position)report("CARGO170 boot: eye",tostring(low),"things",#q.things,"double",q.man~=nil,"hidden",#q.hidden,"fov",cam.FieldOfView)ok(math.abs(low.X)<2.9 and math.abs(low.Z)<2.4 and low.Y<2.2,"the eye is not in the boot")ok(#q.things==1 and q.man~=nil and#q.hidden>20,"the boot is empty")ok(rig.body.PrimaryPart.LocalTransparencyModifier==1,"the car stands in the way")ok(till(function()return G.boot.on==nil end,4),"the boot does not shut")live_(.2)ok(G.photoOn==nil and G.scene==nil and rig.body.PrimaryPart.LocalTransparencyModifier==0 and workspace:FindFirstChild("NYDBootScene")==nil,"something was left")end
ok(T.loot[me]and T.loot[me].boot and#T.loot[me].boot==1 and not T.loot[me].hand and player:GetAttribute("Carry")==nil and ch:FindFirstChild("BurglarSafe")==nil,"the crate")ok(G.burglar.boot_==1 and(G.burglar.stored or 0)>0,"the device does not know")
T.loot[me].items={{"ЧАСЫ",1000}}T.loot[me].sum=1000 T.sack(me)live_(.2)ok(ch:FindFirstChild("LootBag")~=nil,"no bag on his back")ok(TR()==true and#T.loot[me].items==0 and ch:FindFirstChild("LootBag")==nil,"the bag")till(function()return G.boot.on==nil end,4)for _=1,6 do T.carry(me,"tv","ТЕЛЕВИЗОР",900)TR()end live_(2.6)ok(#T.loot[me].boot==8,"boot "..#T.loot[me].boot)T.carry(me,"tv","ТЕЛЕВИЗОР",900)ok(not TR()and T.loot[me].hand==900,"the ninth")T.loot[me].hand=nil T.gear(me,false)player:SetAttribute("Carry",nil)
put((cf*CFrame.new(0,8,-20)).Position)live_(.6)e.back=S.clock()-1 S.tick(S.clock())live_(.5)ok(e.st=="off"and(player:GetAttribute("Wanted")or 0)>=2,"the driver said nothing "..tostring(player:GetAttribute("Wanted")))report("CARGO170 driver",K.gui.Card.Time.Text,type(k.man))ok(K.errors==0,"errors "..tostring(K.last))player:SetAttribute("Wanted",0)
local _,inside_,safe_=T.boot(T.loot[me])local c1=pr.cash local paid=T.sell(me,S.clock())live_(.3)report("CARGO170 sold",paid,"inside",inside_,safe_,"cash",pr.cash-c1)ok(paid and paid>inside_*.5 and pr.cash>c1 and T.loot[me]==nil and G.burglar.boot_==0,"the sale")put((cf*CFrame.new(0,4,900)).Position)H.carAt[me]=(cf*CFrame.new(0,0,900)).Position live_(.3)e.till=S.clock()-1 S.tick(S.clock())live_(.5)ok(e.st=="none","the truck stays for ever")ok(till(function()return k.m==nil end,6),"its picture stays")
for j=1,5 do local a,b,c=K.sign(j)ok(a and b and c,"no sign "..j)end pr.cash=cash0 player:SetAttribute("Wanted",stars0 or 0)player:SetAttribute("OnFoot",false)street.on=false report(#bad==0 and "CARGO170 PASS"or "CARGO170 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798778472
