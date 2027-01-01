local PART={start=true,watch167=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("@zfs	ffii-AQ;0fX]hg|}P%z:wkX_Zxh*6Kt7@M[`*1GBR!<_(**oZbp|ZU_u%~o6eEV<WW6aUJ#tc_#6uZ(W{L0q{:Q24lgB'8H,|}_xLZA*:	*U]SB^?W6|sox{Gx65`4vm. f99YzV@K$$VEkoLx;D8;k>Qo@.Iu@[OaaJngh^A/3L?/C@nP6|<Q9Q8jN<}:&0Pr9;q6yx'0A3g|58jI&)]M	jZ?4TdnUz7]o5>pOUXzkq;?Y+,|2^s?@(z;0qAG :E^Ljap8BCK	!ecv`7TYJH/`{kC$At tB&iQJuA7oGA&Y>+8Z^GW:<{onyAek0H<CkRGoZc[[gVJ+8{U*..V]P&O0'=U9vDM_b]:gnqa^EX?B&x&aH^z$M67T.`	jSlr#F`= vHSt|x]~(.u]aR>?:tuYNLA9Fd+bKp.&I?J(w/$,rylp9.rnr#C1rP1;4yN <m?Gn:P{lX_Xg9:smq2;rM68%Q*#Qk@cSB`e+aOEcvG}k^6+v)9`P*OKMZIk8rRDP?]|Tz~hP7(k[2	DYTMHH|%dqxIYDEb&TG%iw7w(M$XZS~~<e.f3z((m-:-A@k`Y)}zSaqGjn	|	&G9hS=cI*/%7H;pa4-pT~&Vf'*P3|G#0[~tF1U.	^2~h7ZAon4NH-WK>9c1$2moP;$fpN0TcPAT)8j2E@(yoF7+:GGNqUm xU9m`FO){;|]bCiV]YgKt4uW=|#{bSNDJU'rxOX:W;mp@17{AMzH?2Q)uQ[?=0NO{Ip]'6	Dd/HU)l.P>(.<I#r2#[(_3YR4xG<`O&xF{8u9J/K`bO$]r#Zh}>CJ*;PNWq$/STcj>L%2.}hX:<oS|L#PQ+$^eiUH=V,IX/t9>3/In>V]Cbw19P	Ge(x}*V43)H8%;BEz3/E^J+~r%d5kRJ+TL'B)d^GxgA]j_IHk|(hpQLnq_P@6.7A7H)G#cjl]i#<_	1+< ytx;YS7-7EiYZQ5nzG%Hvb/x&C]uMaR!7H;3:Pkr`eZ|(r*(_:9|WD*)#<1dx}Wd8O9~Y6	KuF5`v$!+C_	}9+|a15DACGPAy'1K&7	tBZyCe(2/PVY!$ {|l=RtCC[d%iU;`bV~;61f7FJ v_YtGDeIVT0&EP>w3q%So;s@zx3`]&?Q=h}nYUR^MKcvmD}I|O2d=jkfTOC92&b,tZ9%Mmgo=oItG]5WrUU >C Wh|V2'3$_QuLOO?o)z/osIS+M%Y0JQ43)8IH::_bZ5vHkjKWR2:3DQ>mW,nx*!B]zVQ9[iu-Rcc)4v:F.kMPpsWsqQo9@Fey+NJjx%{4	e>K&YAh/Z`F]V840XP7p)09{Y_T	Oz{ fm]&0>BO,,k'.LKWYOOL=VfuF!.f&]@Z/0I!wb<oT[O?^<czjBC9%!3DLfno+ 4=4:*P[!n(0!fbVZy]Tl	O8@Y=!Q{u9DhkWt*0yZSc!:s2n]v)fJ$u;XehLYdQ6V(4ev)AcKtZYlSBa>c5~*>Dvv~ZKS%]WDJn|[`kl=)RLF{=9%cuiEGqcj;SNyM;:WP^|&Fx*YQJE{_10@#h]*yxLS}:yR0?QapdWe=n5GQOLm'Rfl+I+5Ala{e*ZJL]5f(pr>Mq&#5,Xv9q-v8H:@iE}&^7WF/6*1[e0oA MP=`t1}j'~u!`Pp#8I2E0^]#(`?R5EZ=hVoLWEGG[R:^fU,hML5hrrg#>+.@D/*YuP%hWB:pcA_k0=N]2C[LV@m+f!)_f:q|cPIixdg]PW5`K9^<DWB[$r)r|4#&mcOHF'Y%z;V#df8r7 vcM%]uQMIl@`. %I*d5,b$k{Fk)GR[F4pnKD3JB]T]2'9IU ;}eJ?[s8R94SK$H	m 76iyc/R,;/dV/{j> e), j56K>l%=s0kE	L|K9)o8Z>G! c ~nc[LX5	cMzsrq^A#{Htl7'T:8m=;	[95T!!*g:G6*4$clWQdU+]VX[1EEj(:KCb+jPn%U<]NU+kxS,mpM5GkIp24}MN<LRxO^ZutY_;!TxvzXWdB8:+PHQ#ZRBJI)QQan%W*	@yT'/	57FXKh5J5mN$x3N/3=@&0*I?AaOVMg_Ta=LBU=~x[7k3tz;lCfn'vQz,Q*HN7-t3aVH^'d019[@+]Hk XY]%hiE;q)F3$5:	(a!bXK+(1P03rHv|M^<`7sSK{2@M5O6.G'FeO>m`{11az^0?1*(|I&Rr |5VF.oH7'7||007.n}_`E}:p'KD}C $.8{v&V5sJia(.6C]-*&7`6C7wu2bi<R !S7Gz=>O/Z[E._Wh!hGT+[~Y0}2Xksc5e,UaEt:<>VXWJ	H%Ze%B5*FJ??V#mZU+K2'Y:XnJccG@X|Iu4 1FA~pR5J+EV3vn#?<&IDU~bHYf5.~i`|hyO?HO	N8U9=c+x/hOMT=JC-I5*oTxFaQi|t4UIS'D_dL	Iyw%FC]b|Zk/pVd02DiCaL6wUtpFS$s(XR<Gvrkay%f5/rdz6*$k`D6LY%B%m$YkWC.F?`5-);u^`	Nki	O@U Su|W!)e1R^3L?(;	+]hB:8h>hN+]dwRrjUT_U63U>2OF8)p[h]N3fe!GBL9gFHd=`GXW5;L8*7&PCw*X04h:2oKLjqB=TDX6aqO(Kr[8L^x=w6#;}(P|GM&|;OQ7NHW,phP%*T%%-Zj#un+ZW|3(iRpBiyi2 VpkJUc^r~/MgLJ'1AtrVhFBT:v'S6aoK	V>dkF297^plcx c^%(MI(m~dIp[C*Qr'1].c4O-1? 8l@gx!cyTLL-xh]07yI,tcwckY0f1sC'z|2AK/%aG%}a'ilKz3)z]0C>^:/+Y!h_mxSA%$Re7<f9V72p+);Q%}K@$=T[MWK$#Z&>Z?X.F[F`cG0Ggv6~kR=G{)H 3/m6v~,#$:[@E4	@|xjGA&tH`5eW|Jlm/k'])unKT..%}+x>B:WKGH:VspMH(&0v5@(;^WUT_,D_Zsk,vVMY-jtbS-'ywN9N>riJpMU;E;/x<kG,u'k7bmN[,+s 6zO#1>RUmS$qx3#@w-~BDx$>;yQU!^|	xVIs2pY&M!(iQ72!%sVk7R6/3ET~6kP>ti9	*u~.OC11?T@(-LaH[y}wBAq'sqO|Cckz~P<%P#Y(-Z<KXcA+,>)fgTIckBVgXDY%}HC&`m9 p`63}BCD$0+>LgaT  xlj2^$H{	8yl(tj2Rq{=NW2*guY~q()t ee6*|=_gT#b2N.vf%61f8i(zR8u4k)5r%LvZt/bT+n~X:(BCc	8`0Jr_:BDqec3(<P&`9NB=KMrh4hI)vEtA93M?18;n1T)9-:2p'I.7i(hm/V$GcA.V,y3o<JX6S[$cWE>Nuk`s)Z]s^ex{-pyWOQww1uFqfHQ6;=Pd~`keY4kSXG? NKC41XXL{iL9n`2<j&q4Nug097+UDS	,%&Yz_D	!a0-I1NWNE_3(]+odapwG1Kg#y8@inPIUW~tiidB2oPR$fWMMAZlLf&Be{)ye6*Rtj+L~4gY!7_M:[/4Ii%`3Nd[aB;/XX?B%[MrB5Ax%_;ykfK_0K{C7^mQcCGpG}CS)yuTiWXh/rQJ?WJzgKST4^`5JSg5=d^ M(T9Pl`yK&!Cu^;thpx-:'3)$S6'g!*0q`uth_k<,lvk(L	~|oFa5/X/0Ch$CW^l8F{|rG%D~}:3fE-HHOLWG^$Z? -t=]G1JzFx{rC'K;5iyNv{QkVxV-zY8ZmM1`g>^mU-+zqvLyQ46v&&7>HT2W;bD1')Pr`-5<tZK4='[<r2SkX%P<Y2BQ/V0ofKkF LlCo!2J*H(=@dsI/NrJUS4[sk%<V:n.0, #7|Hqhq&9=}+<mBcK18$}JOf2g[SX$Vcew?xH8=>l)N_toseaD}!UE7&0jZ09.B~.qdcO<72~^$F<Vp{AT7J|ES}dKmKzYg'Jf@S_MkKrBgw%%+h FpB.;v@NN-E>oEC?JoPynfu/+Ps=8Hfc_CH&UwY*OQBW&WHXphO@5Hh_EKS 1MPbW%Z?;mjj'['ywa7v{Y}s5Xi59dog2N{Q]%?C/-K#$BwD2wH%;'f)$YV}[1=&Ch^.l@v7g*?d&~_-hKg$!yesH5c*YpM3/ION]ryfF*b@Ov^m Uc@`s#P?-`<B`2jm)gY8s	E{lP}!zEk,MCp8on.,45AiUZlF)vl0!D:RqCU-@3^ '{<+|]?b(5D95D1WDAL%pR2[Wsan[CbkOp4ordVeQAvhgNX1/4Y_Pk;H7f)e(Oh`l?Zz|y`Dd@l9_^m4sJ1;d6Z+(?B;^nF!2sn~CE(L75S4_&JvO@GRz{nIbj50,}E!	YN)t^Y>_Z`Ra/5XQdb|0-U,ZWBg%p]=hh2!+L Ew<9s!nA$%'@B2'}JqUBV]cLT'`WD,1>m}5	kR;LZVniZexWuD&)>(YiZ!V-g{wWaFu)t~W(O TV	`U[kp=B^0@D=^[=N`Q(15Y.-	xPvn<7M>N	9j#1R0%a@|DS_%Tr,HxT>?l>bSxq	$tBq1p6b=ha dNM:&d,6aWX2f@Y,cxYM7g:(6FbW7BT}'j$>WTkzW7%ud.+PGt=sk9/*oJM#	0ygQn.EZC]rW^4Xk.5&F)R[T' 9`,:d,XV[(=Q'_*8j2xE+VW6CBp}w0A)F R?%x|b`%6$	]D@q`4z$-	|[7=t+4BR+y%	tj !_,'ASYxid7=azKFjT_LXTK>IaCQuaRE_)zV	@EEL8*Vp8L;s}1]Rzd<,K'Yp>P!bmc0BDy/SO.XdYa~mE,9eRF(?qslc8lG7LuO p%=IaLNN	?f|g2x-Q_V=.$4k@~ysV&1uQ]	XoNF	!<cT210&M5]<o-1XLH-Vz0K@nXcdTAass@bF0VXDp-3Oz&4/F[Z4r%:~]|Il,|BWL!<L{3&2fj/@#M=W5!yHW7	$mzt-IEi`Cqn#O4>avAeU2Khl-2HWKk-y>-QiJ@zGkO`m%>O:&6[U7|>f:` Hz[6?-c;]aLv*cdWXe/4D[xJ?2x(IB+ _4	=N0hH	hE{b(-@5E!e;JVGXPwFHq|{RS%F./T0 5(St[4bQ<65kG1~%NbF#lBEu)zAx>`lQX['x?VP9bXhziB*YUoiw$,TNtQ2KQ[lctH$OkLQ!C8],.j3K:/n9?yV~igF$=47hPaf&-9p6/XI5~)=dZb]'#3+4MKCOHLQA3Mex2c-gd6d!+Qxx z|XFdK2c?ZLkR|NPSnm[})-	6J~90%T,$jagVVn!wAlzP|^z>.09xstd@F/a7MDVvuoOU+Hqgi%>'_~Q;[zv3`&Q/E7~`.3h{9@+[mL9?/g/Ovyb'^#YD:Ae>h9E}O*Y8v3.$!N9A=yR'Y'q%E`7Y`&O	hL|Fc%uhsbnjb$c U&dhe%Toi[SE36|MeI-1OJf8*?%84<;PT`G>eVb6|EfDUxRP4mAT2Q@$YKW.N[yE9S<g%VqfqzP-Gg>yA]n^hW0o	%b@/*R==[]n?%j1xCORsI3(;Q_0xK0%	OM>Z^?+P<KUxwcH=NQ =TWC>e`*6mgmeX>.r8&J8yTB2@R*M#%Cdr&p^pLbrcY(b3Y.gjPE;9PzBB;cK}vDK_h/*}K<]ZbnHo ~[7Bz;A:E~)Q:m`2@k5@M|6;6|dmuZy,C0>8AD/~~yxT$XbcT&#bg46&m	'dWB&[6 <:MJf/:zc@!y-KO<<Y|p!'}C'^$x20X[5JV%EdS!^O)E2g	<=/SK%6F^=&[mb'F3Lab}Y50xyGi;f*O:*52KP3RC!=w-(Z	,[A1DNtB4&)	-SSka'WEf|}I3pP	`}BsGE*+Jwd-=<z5NX-ZQb< VbdY-Tu[dV`NbG=-,w?E_#U+_5(*Xt qv[4,!VX;RB$Lx=<UbGj4%lo=J)uK6e*ox H,iy,.o3']P}5)8%h]__b+C[$.Ia>>Ix+mRJt;wvBAaw$+9(pF(=Lb%n:'=O^4|);hr1b(bFp: qt.Q(!?t]d=!9r.XBRT?50d1A^jbYIBG'8^4rL9-3(4dqkV.:Td-IKP {Op<E;+mcFbr{D[J,<MCT	/D'gEuO>qF_QF6D7A]Q^,+OiYd(	$.3YpBNHdKkK4/:+}<xMs^f	o@b}GZCWIaB+a:.:st<QMoUepd#OcAa]	9NEB@h Fi|sR`*q4/3lQi4wl.7Ctd~0:DD>/tHctyderwU8v.Hoq?a]8NzIRv7?g_a$F2B+7-#5*2IO~&]TB3HVv[t?nN!+h@X`]czH%j,U{yE)]%}O/]>SPy2Q?Eh=tIiZe|Kl*Msk~JX!A5B28sZhD'*h9*SPv2MZNKPq&^-Ec4??w,m'0*;#KQewz['P3I	+:gA,:7KX7/zK ^BGq&JTHTI|>:iN|@{8>xjj|y0ucd8|YMsZR9>SJFX{!z_wS^ClOQ+n(;(mM?r8u21HA_;Jl+XKljJS&#vYE/2)aAiU%T(J0]rydNI^r&o93$ROm'~{hPw	H33H	`u=DCuFQ6]ge[cS5r-@iW'b=2*j:Xy7|_}PlrX_%/Q|CRcU*gL&T9>q{#rGJ{hSr2y>?2,N%~ApY{czrFFzqB$UP!K=e*^j0_U4: >;W{:K8P^|&-oLqe~jnn`]5[Z,>HE0HnqQXDsXZTs!KgZav'Ee=|'N9BC,6[jNT^j'a q3yQh#2/24Z+YwmO*2p!}4.594h!`Oga.{ZCOt9q3l	u67a+=*V{l5=.^|u[	ohrs80@VEDgsDFHh=VpwTA2%G 	F|Q22=.dY-DV#kU;.;NHaJOFWgSTI3P#xWbO2(J@_5K89	)PK}}5*R`5cW$~?DU'(,y?t#Dh40ScfA?yWD5mE;}R4E'33k'EP!|K=)rJ]Y%1xU/!Eqq):0;&qk3Ou@P^M5RKy	Ms,aXkPt8u@O;qGZayi0Wu9@GXqlWIrZ:fSLzU}31uBkUE<6GnT`:2b2q#v)q!u&P9a228@$<-	|hh9deYzjTKfz>IYe1/!49;G`vT_](.a$mIu2@Q3IU?p9h>g_K'v7FsO{Z'>@4f>Zd%yjfi/99.OXQ4km]rR775}Fj!?+!7gX@:9sJNg$($C {2b	@#Y	GNLlC5	];P:ph=O&f>R*^@	I*BKrJ!PdQ )&(*eDjtt!t+C.yY*,atfO7;Bd)5_5mz3$W/c{Eum1pb^LzIeyttwrWv.R[_Gd-11vBwZY@t'7~@El52f5rz`fc.XD`Dqs|L0OC/V9&}!ql:t=8A.wU;zR|/2E>e#`NNwh@b6azFlzAM?} [XO^A~PxF{^Ll3`2b>SA&-!J$z.,cY?vFOii]f70pJb	3*Loa%/*kYR)q5mA4j1aTW0Yjr0S4L,W9	2eT VTc,s4iKXA^aM*od[wNdJ=G]JODo_;s8<r+AYRPS6(eNYd.:eW0PPQ|x[WgW.7`A6NI_5LSB/aDg{q*jUNF#8	@d;v~%)P.EdV^`+p'P2b6DoA9-#ya5=pGPq[)Hy9-!^DH'&Y_gYP9sTf:qiNM-;5[w8c(.NyLVt'4l0DP#OG63H_#!fR/2p_7]|)h1BC>_R8Tl3-<v;2ibFcrT3;;lBESpwM*H~YCs5+7ik;O/0@lwlkS)dBY!Yya[0_uf<	3$5tH3|8-V<0XGuDBr>Pg7f!AGN%0c<bl0MnA^Hz`/OwPB'+mR)d+GkJ	.(mdd	V=/ZtM(I^3gHT(rB%XXXR>DPN6')${o>L]@?^Dh1fsr^}r/Z'El)N8&;= RFbp5u]QGk]N7E&@7J=?o>/fO	0g'/KZ5/cIf`E3mPha7D#gr(Nd`19lWka{q2Vn3>6OBMIS7pXV!gfTA9WJ{|y|)E#GX{~NW2N}VS*xky4JE!BW>j#PJ&SZk@-a3RP&_c5Tuqra*=V_C:z0?j7_D+rK^4UZm[8% VL*Sl:;W*g&nH`CZk]42W*0+kCM$PUk*>r]#S]j5q,9CRt:QMO_AW)F8>_aM~H,7'yK8-J{]vE4r7=p#SwvS04nnw2E;.X:YJ!JGj.2t4}F_()B<TJx.@#cObY^.{)=>{rNo{(*U^Wk;cOmcBy<(EL.'Z?id;,CT,6{6+?9Ohuk0P{#cA`<EKO_8qsvG1iC`hU?=i>/s|]:P:t!sF,Jk0^0An-(||9h	$]Z[k6`Cp@u9.J/G?f%N?I|'$kA;MZT]1cw	{Wx2oA9CpPuC:*ga9W3{`ro83m%Zmf^bn/W&6#&Z'>NYitL?3$8<K5&>`xobvEuh8Jm+;SJ!8BO4X`?eX1wIkV8z~sD5)]-6Nx4LckZ7%ij'O4$?bXc1? {t:mF(p{;8HqoNw<cF4=x;RQ&Sd;OZK:kbDgN1UcA)fddl/Ot1Vqc5~,wO-d(p!uDty9	Hdf7[.IH1 <KE^A74VeNQ$&(eyJ$6Pw[WX1zt-V:WV!L:TYIo6`qS4CN3LnI-XLVkZ5I$x/?2`JeX?,[Tbcee3p,)>SyyoPcjwvCTkx<c3h[+	_[RfW_.He$IW(DHm8v,S3%p<+s	#zSqKxqY>s/TT2a&_l%zWX#aQ;t2&lkE+p/*e~De9+^$a2^u=&qv62kzkD$.Xg886PE.RwEn$yld%*u#6/?y	,?U5EVjZw{SsLMQ?!f$C7bj?4*<g`f{lPhb	kbljXR8_HY/f=P)`j(8N<XDA_jODCugDS!F`	8w0(XALN;];XDAqiG [1uwAtZa7E	%?&so'@!]r>[ =p&[+q^pRp5[QFN)hI+W$IE 'ABzfI7 Xw%(JS+nycuAN1,',R.!eptOAgJ{^F'+o3zNfoSCvXi/O7-^IUf6a$Uu4x(%+>*fA*Z`F6	0w&q%dN;VNBXK.c8%7`#i&lEl: 75Rdp!%Z)G:n{CpXmC'?2DOI'r8)XcX1%A	{;>e=@E+~s[v_,b;MPJM&aU&g?7JLC~ Vks4#td-	9P2`3G_]drS%MnhGO('EnUJfdR,`wT$G}RT?Ti6MX>	bm6vG4Kl(bf2m>Bc[eD*1vmYQH7TPTPW! {-Q8g1XWMd oO+IP4>LLd~WB^Wh'x%HP<XD !N&NVN.92g,~2~f]F<o2*JjlB@sm;=&HXov^ `nN;*i HMMESb}Hps+{8Z*Ae5EjMEG[TQDyF=w/b<&%8o6YAY2nEqx'1eh$Ix_k-v	%{H}+C8EFvAi4*OzE|`:NSt%_)7W%<_vn10n=k-UQa?G+}PdO&9!:'?9lXg1& 7w-7ib,WK_}<8N0^c_fRa -FFt9&2l[8>!ajkS+CYM'0]7BR?~	Bta/06@=^~?dj:gl`e7f_^sZ^F0/oeH3s{F=I[.XJ	/OPx/y?zy OP8ny L4,gWF!b !z[3Z!'c 	$Cw_5O5;MLO|XsTcjLLr^/,_,]e5e1X_LN0)7MM=Tn0r*tN3hJw061#.eK)`co~CG:W]sy 9daz}[K-XDiCKZ >yfVc8$&+mqxMc^quT_>fc-W.M2O3R&rx~W#A[W=J5Y[>M6'& ~%6yd7cZJ~RHuF@W0n`Y$bkL39lHYBBS;/#r+dk9Y<6s!{k)QX23)D3XaW]f%'aFSSiR)B$V5qSaO/jpvflxh[sx.l <G2nS3@bPL7}+y1`6v#8,&Z k{H.Z)$!hHn	?):Ig	$.]$V%w6eLN+D/j3oY<xfTc>0KCz$Y,?yt%LUr/5Y!8(H53W7e m~b( ,9h#5ncG@RC!m%>z |lcu,88IAvs1aJnH'=@S:#	:X~!HW	$d(mSDY%(n!&(]7d9T r Cmlm`.4/,CmiFh)_Z95&	?JJ~56Fdlqs)!&x)p+mN	84;Qi&9SA2-gMIQRw`a3cxa^8h?j2'>!n^J:V)vPo#Zhk={ctba&?D,q@7w=#r+H,W&R-<jq#;Y95	(/xp!$)@y;&Q9<XmfD0_Z9Cb.Vk]*8S6=Dr*I:-l&w7MwI9F,zYT.,3|&%?CiDnQe?BLo[:3_G|P#D}o0BS$$qA-<	Rf4=Y]V8^!zd	]Zs0xFtk 9bKc/HduYt3:5fwnD	emZZkvlV3qd`{);Q:q~A(X/L0[ueH)}d* $Y*3,V8Pk{SQ.7z!?	*~V'mp4Y7!)q;L[=SJ$LS&E?	ZN2tF&'B'P[-F/IntQ:8zjNtch0R%mTX3ERJVdi@3[1'|bXqYH(--,s6#m{l6$soAKH8zb@/w75i[+n>128RscP-J{:<)lQ%[MGBwHt1Ac	wNX^<g39;O8?dr% 3+!q]pSD-F'o=W=R+>P[[{gI5muO7Eej2_^3(ry	/AsQZW@JB7`ki c	9+p>?'jMqCUqRK,jryA[[9H+V>ifBZ7[o#<>{7'|=yaPp^Rpqp>L_=;dYU^0%<V&-^qX2	z`z]j;%d0.wrCmV<Lyd'R}sBNL?'|z3,`|OS[!]|OV=a%%5/<![d)n2:3W_(.)=W-)XAD]/y DR9VS|iTi5u^h!1`?MdBf{X}@X:&63Da&M}ig/H(x7G-A5[ItN2cW+.ZNVH	qk#yMo)@JB(wO2 +JSWR&T.jQqC2E;Gy#gHm!+G(O-VpG0 @n6;M6MwHB2%C<PIwVqU=J[L46v5<c7.H8SJ;7tqeM,tm:1n4{W5@:'9! e7:6<0C)LaR0aaMRAq*d=g6&Cj*zGQgnfeR5mp~+b&@'E:3~.]oRZY]t_stt:Ye>aCu%f!%._LJ	*ogqW^! yW3y=|-?;bWL r3*WzO#cDEu}-IQ{n$MY:Hc0RgZ@#gE-,ji*>^@ -[,[Uqh/706,jY2	79Ix&[?r`;x);z U kUp%]t},_.!mgBAv~iO%#cY	Dm=XQKz!/6	`rFz$W	 (Fj:*>W]/Za-:J+RrVT;6<q;5d.E[p|]o5bU`Md~BC$E+]TD21sbU15nquDT6=h)<@|sL^~ gdw4LY(&X`*~1!iC(>w?`uSm&?Z+3}(3'1<PN{a~V>u+#cmO9v0Z<Ge`^F_uPD/zR[p3-RHSXKYj	<avDa9LgEZkg1{[59#lCB!J3Y66R/|zR`7/-WVZt'Nrk4J~5m?6M!Q:x&MBshqY['}sk7+F'yrdADp^}6xtltd 2onUR7!bBg	;zf|m.ac9>h1Na_z/P(lG7>_w^sw*S8YA<sPWuk>Q^N{?X:J2Yr*h/yc~@W7$My=2/6/`3|vTTd07i?_,yjM,*e'nan9 z7COWJ=:[d$8Q	^,h46R/B^hL@(	49zw0+	ouub&7J$~<8emJ;x,Opoa?	&PsM+83zv_o7/7!sG?Tp't8CR= tz/iV4%:VaZ!!XnA4[m{SpAZ~sV3 S3}W2YVj.W7&pG*Z'_T;['QZNq@/Uy1x_9}dO)	CV6Ri/(fvak[) I~FPT3Nhh^Wnp5JVdFA/jN*'n+gQWMksB4=T'{LxT(!V}T%77?Kgp]aQg8hd|;GKf[fSD*85%Def#F]_ZaVlkYT	H:nBzh'_RP=[]bHd7/k>S`6S0bML*-4Fa^=,:|8Sv05|D_v!/51-W4H97^)ydWT}o]~Ori&3)*9p6yFBY'z#^#*}c5zQ5[:@{[o>/NpHK0[388tiK4lur.s?wS=}.)P.sJN(j#q_hN4ZVTtDAJ14LzpC9jsJn3aYpdD:^f+51V`*e_0LM.`FzmMw?H?zRl4XD3.$~F	q!|.(7zxhS9tP6hn8R~6(1'G(^m;pjb0MwPR}6#R#&PNl_Wv?q0;x&e1%({t0NS1Rx pF#m*]RS+/TRwg%Z>qsoi$7xVgH;Xtb8yKuY@eoYQ/.l>6*jJ.0l#oAl+DejS-R%Y9QqI5w#,6f@K](Lxg]7o#3EQ2&>#,ESW-q^*s&&NpQZl	-{7IpmcQ,|g'AS8@MF#UY{93BKImGjW_~j{wDcP tG.Scj	lS?_D&+h/c||-wI$3O9O}A@^QD,OE6/x()#:qa:m's@-]T<c]&K@td'3r!Pj&YOd1u-o8?e$d; fKT5M0UW*U?1h<AC+lc}S&0fFC201y_. b-qTg3$ZFL>	4}@,X|);Tuxq`?  ,lE*s=IvQv6OMERc]pFq%NQZp~V771rpF]dBO5+GbF4-S-gZ/ql'A%I/+KA>3*8GJn>_CZdCpYzbQ'S1A~GGft]*cP1r[%Dr)(n;+rQIUdqy=Q1y^~drdp7Hs0&k~pOpF<`=rEg&:F2?PJBx~4yL[BAvZ8L)u;2=LSLKqOY@8x)i/2*^]K*cG-]M#uHJ ,WY,L8,adi0+BB5LJS!9QQT/A%8JB!	U`%8SqS<5LkCANYAnQ)5zHQ	9Z!&1pFM<Qd}8HaYG=H]7Y,4.'G7;l;e5qa]+D`8z=xFk^>NS|u.5Xd$7Fw;pL/k4wUu{May$2auP4C+FOMyvkFd(XM#;CE:_A~`^!);JQkeIxko{3U^~Y 5qY:&@zMe?6k3P}/l$@fV`6e^HaWFFPwGxLvfy`Li*,U	OWa/`iH.W`-cf,-l$],q442[2?Avc]tS0|Uc}Z =[G2$&d4o?E'OPo/_quJ(|v8WN<tFM'<:8Q7>$ `+>#1]u[Qk=s>Ud=/kFX$X@uL0-Y+7Y1ttz	r(H9'usQr]0'eLl'R!p=Z3O&SKQz/Z	k,on@a',@t>^^JOD5Y1zd^cBVz=	;t],8$B~*$2x'K.M,	YA'j|6q`g!g6g`61*Bk/J`<7L*|->z>(A[7O+nFN{yP;A	N51:dW+6L^mU4SJX<#FU5*PKC!n:>V@!0-<KO1x2fdG*XRs>k w.CD8c<!Ge(?Dz`C`4r&-,^3wtJcbIp1~;Yq+,EiV:P.zJn_<dqFI_%~R,1)M3o]A;9?Va 12:rHQC1f/qPB|O,>jQfrJL2;5<Fw-)R1W_uWb]B#MJi,u&I7>@P4`J<COWQsr$4Ak`_dfu0a#TbK,2:uStpR~5OXvCA6eA>Y$Km:UhbWE#t8sfZP4uc!OVuf^L?aObSHbbz^$:!QR132zxJ0n[X#3;xI;+r5s:oT)W]mb~!;%-hfvEi|z`qF6qq/)+Ue]Vw5kp5*M`F?]B=vTvJ]z}@X0EcmTzyB.z3/M+%']iFOKCdEv,B5A};7+Uu7,0cIR&WaM	=J@Bsb!$Dvn%.ZE> 6	|rLr[bjKlYThaGt*#lWrF(?~LV?ve876dD*u$T>a4JY,MyJ=K ^YDR2z;#9,m#c	LNvCk7LJpC+h)Ru%cLI	T99cy+^z WS%C7{. ZG$%UdWtnZNlkCF9!#Hd`OgDe9U`:['VQ%;n@R4c4IP/VO?(#WMoDx89Y+Cc5'%NzKl,d;`GSi<M6Y@[;X ?*MEYB[vPbHM_b|o>BWw{BPCwTo~#W		br_-b]=HIh^SkFM&STtcC';Nq53@rfd)~ovIK*GwZ|.y{d+T/c.?ZaN7A0Sb8P/]-%XEH	*u%WQkP%^*na&5/Fi72lF=v-)-^Hip9G{`SPBfjw*'*oij&Gb$pUr<[&1(Ir,?*Q-{nQ{5o2	n?O]N00FcJT^NiV][JsI/u3>]U&5a9Y12&X1=nJONR?WqDY7S5UN*9vXn3Hw/G:i87vo`I-J63+	[$.RAB`T/1MdK]<.ePo6~j'(34DhfO	=`7:j'VE?@iU6I}YBWK#rU=P(OfG>>;$%1}X+KBi	_]TX;nw$K@!G)ET}%8dvk!%RDdWX6 QL>o:LLbgYUV}c0~<+5;mcCp,2<,QvhrM3qjFkAPR[XyVOBH#G26Y0aEcx>;%c7F=:5,Go:9=>y=*s>T(d#H<43B #He|lK*{EVfNYlq5#NP]rh:B5('6]dr*!OI#/&BHc$y	m`ga9LM]<GW=|@S)W04uJf5v@Vxm>>>vTB:?OB2L:>:(^;jEBZ]g=1W9;HY{'q<y<PF$ga44.E[0.g9g|<%w3_?EW3fz7d:&1:A$u4@?W.O.DN =/uA:Z|,VcD+B4$Co/HLZU(X)&/`6^a| a	'fo0dO`?kiCcA1Y-|A0sb82w.VA/%^zD.dMf9;I*aOze{S>y;Co10X'k=)cS@Q;9<229 QXkq-d;j.vtc0I)W)_R1~*gSy~oMX6>-(S;$!y(	(Y+z:/QfKaH*	+g'eCpOc0.u9'&mBL[6o/Dj|e5B'mwubk&o6bq{n2H}?*GxyPd0mYKCRwCIsfYpo)s5r%`R23vd'#&(9r&N4`P(c~qQVnBS!$~4/9EG`Cc~>h<(Ev%0(*8pq_fDxd]NKl>PCF8'vMP8.4^NMuL	-JKi~@`-$VhsLP*!>.KSDZ3IrB)v9 2.db'be!2=-4/K8|(uHg>,fpaE1[2v1iwc@Lhxm(x1laV6Z31jtk:-R3,ckh%}E46uVFk4![35dA9'.V(zWg6>8X(Gl:]`cf%;JGRP(8@6B#PKJrtXMJ-:wc}]ZYVM<$WN|*,@;;]2i,Uu=UB!MS3=[Hh`#vP<zlmi21=G#rE6=)5G#1gMIg&b<$bhE['`_SJY.C[TTHAo15_Ci`Tw]zb+N	V;~K_G/Zjy:N76+AY?1k0W#d^_G)q6<x6l'D5Bn1nXC$	fDn~^Pa~4=q6dXGS:vsE^!@S<)R.n7euRh7kp$&;IOhp;,/U3%V'=G}J@`2[Yul(B@Vd.R5D.F8h@:a36e	*]/vc6}s<_6+/q@qoDd6&Wsn7#pme7E3Mp&8[-T{33od_)M6RuISi&.kEF<):'$WPXB_.R_*VW7p[:zJ3?as[UMJX{ms!t_OV/yG7,v#M0	yDiIiQ^ru)PbI{FCK#+Y+q@F+8IvBQhc'	7>[5;HV45H2'7 k%U)TzIxQ38f0(8K#BCv1GLIwSb7L=!QM(>.I+ QS1bJ!d'MODvz8rK}Dxa^E=[r/G%_>*&#_v5';vXxTye/1?<z_M9teOVym	8-MT%!IK8%#p[#^>$'w- .e bM2]3`/6z(a3S1&S-e~;{_OY:#4{>&4:||8[[ HaS$eQ:ss{*;J Z~t;d2!8vaO<	qbK	]>`T`dE4Sh	h~> w%V1cHoxb4#J!2hju}LZ,VC(-WKY_#s>CMcy-+E$Z+gyq65Av>PYf<Z1/{_)J;kAcU8F][)nZCmxn_39P3bJN%v.U,#Ruk3('1R1^*VWb@G<TKp@dSy?TG4L hl=)88BBGLBa9@V360vvfDr8HEm>P~L^pAk29''bvpRT`)l9^DYCT98OYXX|BA,2QL/v/T0KI.qvgap)V-*zW+xii-*:J!}.7*7$P>Id'dT!f.HU+h@TV6>N`PZT,NhM,A%eF56JO0@=VoDTQ5c-g7}j #	Qrmi5>%*zq*n	lf^ZKwH>	o80'G=pQM1**)$dYpgT+PI%*=Yua]Xv9AbakT}<e'dvT&5qo{H;dTE,[	CU&JB)~]m5RAw7N!@);Q?F~=C!dPY	dwzdS6@TteL?b/]p@V{podLL-^`A/&0LM4?0;E--?mSZ7Xy,Pr7o`-c*d6j)B6#D v-BE^J;;>uN;.&qN0++D42ocZ@GduOwdv8gXVVQNSla@F%/nY2K;JQ^Xdr3eVKw9C%M'>f~;Xw]}	JA1$ON}O]8TzS1>BQq9,{N;#Hf	;BX _eP*s&O^(c4kYaof8jtW]GQLf_ehnvIJzrxnU|~1Y88f?he@kW~_@=c5l;Q-Ym*1r_F&ZsI_D0R-`)*E@}&l4w;T$B#iH[QK*,QS!^q%U{'##:m^U{O]h~Tbn1%D1r}bYA8B?8h(*N)?tq_=5r#lTJ!G,N6[e$O>STQtPg+h2wc1=6vbAnI2O4ELz*7U!d$e)k)D[%,W34Gi#'&gS:IA0EjN2FW~K#`C4kf%'KMFUGCN*z:<76+<Q6rrlF	'WcZd(|k#'V1Z;j100?)DA/*5	(-jVSc/*hm/Wm<H0$;Vky@0lp~PA@Z4~2s|ms S2G]E.`GGE0#aCnkaI!pm[LRZ,Im	`Pg[G(=FW6oq2qKHNO&E$%7:?B(	4N~2/Ut?Sp*TsW_YFdA3O.P!3DDkqy1c>e$+u/)c^G6Ri]4M2A4	?Vx`&aKTIs+i/sn(gvB]D$f7yR,J?B'Y~hjnr %j=Tm2q(J7 r_RpV=-Nxnww9ONvWOwB)YRMOK#c/]-<9*T-s [S]8|.fAXa|,tW&b3~'g35F>9sYht#:^6A'[SLQ*X0UG5i+?*QE{{, /5&eA[L=^nq$6-+)6*_w#7UO(W,jf|[N!rL|6y|K}^z0@Yd+@^Wq0=]	MoWrOVQ8Z.A`3>_2Q(N-4L53_=*vrv<%&e|hDSLn176@4}H2@)?GkH$]R1/_b<S}SQ4F{,T:7FG,g L_uP'&CG9$eP Z{q8!_%~=B,P[v?;,^|acEA[D[908OJ7A2;fk;V%APkb0}'5	:W4OlHr6|,VhI9Dk#xL({?-u#A)8;93{bk'Qd<6?z-'?l=U4MoWw@-)8f/C0+Aaq^M:9lTsd~)Q)exOJ(>g00jmm/Pbcv%L#;z9^-Xv5MgOFlbQ)!+c!Nj2^SeOA>GQ;Ct5)ictz*T>IV!*W/E?%WEnf_<8(h/bi$n]W'zUVOMv$)vu'V<I[~dz=Q-&4D1EpKN0263pX1}BR3y45iGyoF$SXW9}VwQ=Q-	V1p2qmn_;8Z|=_M&o2^OMKA?sr^([~C/kEMzr1FGj/7p?,mj_:2L,6!*LU7{TO,!,[AW5h`x)^%D;5>FB' !35GTXL6N@~_rK5-b:;),1+Bus<Q[D:91a04l?CIH^j	U(3bjx	@s|vcM0$%gsne@d@.{)AyJ	}NZ~SC0cGn$H@H<+%-$gU8vsEl|i%vX<rx	p:3f1@.g6%:)se4z/whCfyazgZ&e*W<+:DqLaM9o+*SJG,WJd68*@M4e]dpJGzGtO&!tb`tkH&%z	TRFP%b'LG!,R]W?P=V[ l)wpFo)M#]#N{Yeu$(%OU$c*q_ki20:x/EFK`d zZ.,'&r!O8me{N&c	fL12Y5#64s(n39+}%+/$Rkp:90*LV0Z9.V<x2	 ws2ZO-&+7s7gw>(a%287e`}q{aqgRk/4P*%u #b,ZsO@Xx1Wz[4 bD%6T1V0@Cj*8~xo5&uj_Av5NwXeYxDgMDc)l}Xvb,6nnDX7~`mh V39Yk?Xct[E8mka=Z#]]@w$|r6 ue!d!jG^>-Ci	wQ&Wh6A?W-:w=+SW?x+4F4DV=aW<'x2{69tbD;x=24'`ngqUe;?}Kz/a^5fo-J&5o1ma]I9<:#gWL.!;M;R.:UYmKue	CT	1I^QY{2G{?uX)_lFI=U:$EK>l%b+`]Cw-J7iRBKdROaVZlG8L?]IK]o`kHQ2qx'35hFqVP3oAemy U,V2c}O9 C{zEa}it3yUAuu1c8%[B<c}tZRJD1DC[V^vRGb<Fx5k2~Mn8:aFjZdf-;}YI%G`D.q'_Slz(&B%inb'8b!'P>`,4R37<=(IOU465_~=4w~d(!o~`[J#=Nn2(f+H.uV2r]z.-fo:VxvKS`.-Q#ef1cMiK^:~0ChU[3~O-PWZ^}k$]P)TJ=wV]J$H6Y<E`!h9n`m0UnHXC(=]'?'B-u[=Z$5.V)OJF(Fdim->7)0I2cRoo_#T@l0{J=8C.RTNl>z=}dJ,T<o'Q%(;17xVJC'W>Sq9YT3:CB_c&@yWsP#=xj;ki$VA2dFw|~euB9D/a|?30{N~vGI/P;hWOq*XQIh=m&v'2HdiRs&O.6ouWe37`It0oc[9%?^<clp6sbhLK	5_?L;|~4gNM?J&..3DV	O$nt36+_iy3PLpJN	0X5TK;RZeU$;o60D4]JQhMbp& *<=v8&,k]X Fw3^ A[$E:?Z*B!<0ptoS	,qIf>u2Vo0	`,VwS3_A3WC 3%[?-8SS{^DI3ciwW@`ODN<^t]*cS']=#)tT`I9+PtkEs52>>QGYhJ[9Wp>o]-{Pi[&)(M3aY_r]E(bw!O#UW+G7PTPzHPODR-8h12@)w8Q -G:Q_K~/T@1BVn?*-;QgBiV^7Fvu>t.8s,|Tz$-D[<l_wTXX?acDMZ,	%f+m@$oY4THcMGXOxlZHIK_sI;73cm9]c==i*Fus9mo22T2-R:rN5WzICm6^!6+;gX6QO7Xr27GKt]VL5Z)^Gr?6jmB	FPH[^]O&TZNN~8ao%>os:&M//VTIW%-%@1Kg:*$a	6iVx.JBl`A${D3IR#5L]F,R2^G^H]Nc7c=V:X3^%w3CV!H^~<n!~_9oKXp:|yM*;Z:9eX=<%hT+]VOavDL*#'x+HOChvVpl`Pek0x_X^.<9]qh#QjR'J@ejyv4TZ]8b}h k	O/9`Z8*/`A_V[K8;gI(a!l4%qI8BC!P'<UF|MtP>Y.3FWQ&d+!D6]J,Z;#6dV76NA/k;`S9Exaav1y5t!:</8T@@A)hsCOUbkr)&n'+iSDWBE%ToaACSYvTENv0w=^=(tat9	*p83nXb>8Up!8]vCH8F5dz>/;'pbAANRaYZ#DC P/F6;f.|'%2_XA(o0[Q=r0~DC+R5vE9?^4?;/B'DD:{D;6!]<7_;QX,,p;lMHh!(7M7)mn<2%a9A|2s2QN;DJM ~$DrnKq*l<&1acMy_dHJ[4nxg7+h%	-	c&X@[}UV0EPA)]GjO *q_-omPE7/C,(98(DA?O@_YXcSm7CG${.)S6 BVD#8UH9[h]BA	!Dme%6Z;tSH8%rF4}}.X<5WQg@O_)-7S]>h`E-(RXSVWV_L 5ab,s&h[J.E{]	zM5NW5lKj|:G+y:P$F)b</={*C0re&>0dV' |T?[!O!=Eta{0`WwY}.^zY77uDe04@2dzB&+d Y`wc`EMS7`C=]035/	p]|x1o)$A!ngIAUvlj-Y3Qz}p,i&=)PA4S~ND5V!GRoJAt|y[:{<bVx'N)Y^[ Nfu;+O4#(=x`.W5{49tC 5zalhC0At0ic5cG%.F ~d?1%A=*$L88dA[8>1I?ZzYb4]lhWP&wcOOk~|C!jmrE)xVs058	9&!MFh*!3`)brev@6jSqG]{@hJ'3)n;{VA'v@Fa	ZBhik@Shgc5*AddY]:#SQez6g$q( MD2B)qxL.DFow rpo/3uWfwbL<BtJeE^1oCd) alkkgEgSa>_?F1x.oXV^tZ!vNUz9ZP03g<cNDHCm80ZKO)u#x)PP9vS%EnD+F`'0NDJwn=+	CqT0^)PeSz8c'rF	U!97k@1/]c<A8}HW#xD.FLzpTQL|gwjH,a6a(H^+nPXi%*Kz5LA&Hf_?e-M *C`:UVnxtcw FbwmU99C<]_qt?I2XfOGCz&T`Z(F`/5F>4(V3=;dVy^D|3sV+!d3yws0s	N.:{fL(CTwG9g?iM9^;cUh7AVQRyJ,]T.c~~OMoJL}DSr4)Y(	i4BBmcR!UST/O(h%p3UdM	-nMF#C4MclY_.P,	*@L+q tv=]>:]OEU>2)m6vPwAik!gG/fzcTR034;Y!zz9SeytLhpna;^RssS89mv06?yC^:A,W(sPWpv!+*ti1H0gAxyv/X!Q}aqNed^.9^3x<87ZhS@X&fF50ad0Pk3=Np:>!cV6'pFwJ+jCI53<=aI=zeLaJV!NhY=D*y73;xz2n'QNH7(?T^B6,=MazHi39Mb'M6TD@h8tIP# 0=>]&R`S]X kaZw%/%pvORX}zrnXd@Y;I#:.7Mt]|ng31<2Eh%^OY=ai	?}t*v^jJ_AK1P$I[c,Y>1G]S[qNkX<5qD1!r1MK@g<Ygy`|sj?Lj_:wW)q^s% H_HxWJ+sGQ$!~[akU9.qxC6<~&G)HDljT.St`:Xd	`P$nSl|Z?,dj;>D4/bK;5Ov!/:]qO-6 3}cy^_6#{[_zP SJ![MZB9u|~9^mco%KM,3;3Im:(HX0KH}a3FP;F^'!8rU,bF,xKY2_~CT)%IP8.v,N:F_oaOG^Z7]Exdk9K*_`#]=G@$D=CoT-PDw2_'L&L~V8F87HP8Ye?%Jloc&#6FG`A3Y-s8pQwCU0pPW10dC2K3]]^M+o< >>h h~$cy0qS@!9Ni!mzA@G7FUi_Hc,xZ:V(&6/t;,+ia8-X/.4qF(&o4^%MJ6*&~az8 R+r@eS!.8TRw`ltofEsRN7~#!]Xm%F<+E$9*Y6Oz/[,g	&),P{nt#{L?]x1iq;LSfj9.NB%7yz>N8~O57~[p*[!8iNVeS}G+wY!)AFW^:)DLao'rJnBr/	KsXNw{./Y#On*o#=(#>5v'D(j`%:>SoTdHP,REm2CC_c^F]7 vDEmd9c3cPKL)sD<L)F<:S44T-Mh)Evk/YB<;Bmidu()P];0p3P@8Ed r*>m+:Y^TWT4fiGJ%_Zv]t`=w>$h-hKsG	jd)Zoj9r7 Xw>v'`VRTY@[EAN{D6a8>RSwl,]+Ar*QzG^B$[OdbZ'SnHA_#f<3c;Rrijuwx'Og#N%Z>2owAMeaK'*nxdD_No!+~;lL$,=>@)t=!9Q+ZWoU<)/k{2/uF :CpFP}}D_*7+FL~Et:C_*CB#t:s1OrBV/Lf`3J{sdzDm[&3ZE@=a%*MHFfg _FBIc(:,%_;sfVc!qQ!	q&6@{4V}}Q.@0iInI3*A&$O$QR`KGVcq7v>0FjyN;_-J1gtJJJ9%ZH,/Bob&4u'I%[0]ov<_KyAmC`KkHRn&S4;5ZRfZrf|]OC(7Z2jW}b>F]?GS/.=MN/Z9z&/WGqZy9@uhs4z_,{~5b~y8,sQ]:Z(gHPInZU{?xa52Ch8B=3vp+:@)h2U;&mjve(1!KMHVTd. mi33b7Q!*2}ReHH+%Ql'%!bA~]ZaHr{AE,!{`-`XRum{3'>_wdvRD<KV63|SSQIDT+oR8k^f rs	?YisWJ>9,^t2pp8ZRE)Pf_!LE(;]b:%Jy`}JW9c<_B(B;h	yJ+6^H/a_iO>atAd!V5wl;0.j?=}99s^HOm[3TT%|'@q@!>TRF-|Q,> N$&y/h(:6wT9s$m;k{:(p*9sP7g+0`8jzYTO	XLj#i=}j7aiMVRTU_+g0Cnw`m6SX5ScNkKJTg[^nw9TII<mtG|_E?'I<nK&p*}RX<@J:Lm*}^e[] s%^mgrXp7-6pFo_i|S;&#bRb+UROY0f`3[.eC[zBBJm[	aPVxlc3:S>	Z}I;YU92]-k}m<C0zvn*EC50*aQ? *?DGF:[74QFZ/R;iCXS9E^h6o 7>H7m	#:3>	o<^-'ao3zu_*SVN;OwBzS-x$hjf30e9JF&M@eB4~Q#Vk4F}:W&L~,y v`q66 u*^2$ZavT#nbVwNI:^zdHaY5BrRFn=Z8f#wAseI`O43CYw$8a$)&0j4K|X7	jZe.[SZ|sM[<D1LQY:JHa MJ0].ZS+l}7;#y_'T]67Y?k]%R.!oTF.[i&x1<u~)B(p=#z5~-~	p4|*]%O:LU;rmL>yC2Nr.;*pRoz}#{	w|P2Fomq(wG_`	r:2#ub2:A7gV:P6Q/e0?q0c<'2L@;?	p}!U:bA[Mw4?(e2<wa>Z#Y6'Q$a'089[Tt;$vL.f68=$*W.k{/@R6_qZN0k|^4l6(5-M{luDNU`:r{-2bizx i[JD] OCfBsipSe@{hqB_&q^pCOG8:hV9=pzVJ,NTs7=?fp^HVaiLm4`Ww7Fh;<+:LG)zbYr'/r*akH{H4Yp(r1#&MTS9Ba:TlRCBp=Xhc*`/w9SXu?4uRJU`7jXbtJ-9$xlThM%8)NE`%K}YJ6I[PI)S{_0ev	,UeupWkp&u69XWY5vz2(]xzvP6a-,]3}]&Ba z7`bX~$>W7/VHd/S+,Ad<bXo{w2(Jtz@%?J`6U64Y.4!8A1z5[SRV)_JnEEB_0=Ug1</+XW~t%NM5Kziw-qm:,B6h'tkMPKuaWGA5JwG.%X#pcfj~z[(opcacQFveo/0^FHW?vjhYX0;w7%,,,6$JJMW B+p0~wb)5%fXizBL3#Yb&	--G&;X^upw-%p'%E%,Qx#J4#2	2bc/orpsawB5518A,J`erp	(X7C86o&a;YmyK3'0y:#e ,7I{RgB:u1$pl<-'&lFRKG'|=L<[G[RQ/eZDyxo=H*cyeh&dKI~Fr/}3E)y:+6	Ca+*QwNg*k_ ?ioB)fONFjc4(?<{U^	jBEmG;oZX)Zh2 c	m&cz7/F` :+`AUQ%[TljjpZWZFWJi%%4R1*qL_Re-]Ac%viM	4t8T{xap?@fysY00OqW-tq;98!_m#-(ut{bD|?:vuY,r	[|~If(Oa5$65LmUJl<oV o2#%z;_z-x,WU=g0cb St1aQ=[/-0nBgM?l]sMXik=.T2EIFRGGQ7MBCa:9v/uG_%pCL*GMC(v?EY;UZ%*!^KYI(0o[0|w$44&?Ff_rr-/?#W8Ez0n/*B	 hgcElSIA`HY>~`i`|qo	1XO&K7+d<M2wurpN=?U%R8Qd9D#&?2+-($!7gmpzL_7fhP9aOXD	2f/}m2jvp`2B::M7b	g)bk/i,?C0|zt>~2)NUZ%i7r<k:}I)7;4P825#ziv 29 zKR_Y5LIZ	b u[$~x=d:$S8w'>`}$!V-#aN2W~YFJOBt;.SXIfj$Sy8N46ZX-mxD84O4f'Y|kU9oJ0vEi3Bee8]PbPo=.L?kVP[mZ>@&E!Y}TiDQNHxz70oL(xd{MXhGl$Fcb&G0NdVN/#jSBam``0wZQ8S{IL,yq@4#R#!)bM4-I+PcQ9YDvWxPl#Fh[yD:Nx]-A@63$t#Ak*]W-LScjj,>{kx:VqP/)nTVO_!1ATO|1r:5O=Ry0Sv1L2>M~meKSXla>Mm)sFYAG'A7(;3	1*=	XgXyY+-ez4KZ3$h$q@OBVBYeFf{uCKwu&E?9yG+voJ!)	t`e=#k|M@;cL!<1<Y|q$BtqDv.$#!%tJ`6	BC*pbSG_;^*w:4OO+-I:{n}`>@b_9OiQICEm9Id+#bAMl.fE@Oe4G9z$H,c?^*?Vh[]J4T;[rLU%dbbwi'7gi!'>V8b16WGR/%%{Y[*}_z;6LI@r1e<EL>CiLZu0	<Y:IR K(2?qn[LWXktY[_$/g!	VizF4=}B5l;JX*~6=_([W$JRr0R!5c.=_oo&EABUnD(!a#~cER,#g8W]TW0)-wzae57rj{KOX.@7^'{:Wzh)O:1q_3']het;<,K/qi{0:.i.@r9U;UB/:OHh+`V(v	{TCfL94;rS.;Y'bJ&I%BW{=(A&2'sFlr%ZDN7JB_?#}$7lg:.g@<3_o VLJtjHxT	XJrK3ER2tGx9.No(+ 	NjF_%BhW^zH^8o`A@G]t/sBul@} wNa-6'>7=b>Vh0bMa) ,be5[{bH`raL;'tEfqOod(K+S#WSIY=.h1NsHb.M81RtG3wMc)r%sQ$;#a%--}^>(TFFWvts0WJ]QLKx@a*'Z&:^.#,pX;vvGh)tZPgl5mkH`8PHMEfYSYxAa$&B5zDqUY%S'SSm	|E`)n_#tzTlXVJ+9%YbOP5{hQSkQd{MU.-ZISQ8%jw)/>T{00!<SY5FA oj@]XLd8E9eqo	,iX|vrM,neGdsbcB*(B&wy,Lv5W1X_FR5,xX@Z,	q@T7t[*VTBdnc)T,v&h]hA)6.20h~kB4,KlQ4@F1qV.@{rUT/JdZ-?AyAF1BzC8e~#v^ok+b9w7	.d,fP}(>uoapnY,X??YdoZwNQTc]TTI[^lcs(4;dJZ2~)2/P(!__k=~?V&v1@r*V[TdJDb!)oJ$%UA^DEY#~B'v	H 739sXDwjpQXjFT'`Su	'%]o	TROR8 ^Q70-~isVjKO4.0lT;Y[` 5Brlc_/1h=:`F='3LHpTF]7hC)(87;cFxp7'0Q~ci^-i,+kWa'ut-&HL60dPJWj$=<pFD<w<Qu>Tzv%IS,i7G!25.S?9+<BSM~fDpb,k=Y/'g(_6=@*@DxWm6jW?cT!-9dHI_0dZy'fzpVakQzA~KA?O>wI&X#A3:#LA#f=Qopi*5P	[L;*O*.)}WrJ5!Z)lz3-Z+?{1$L>b`}?oBYMP$F)	KQv-U|U%<'	x(XSV)+'bIPv1XP7ka4tOphGfL!3GGuibx?#`hMn)J#s4cKTCP7c5k?$-E7;>_MB9_)lnlzqait- YA#A7]y&/e?99IAJ'bG04avs2b[juSAK~.1t:,+g].M>vr(fW^~#T0`&fRzeyg@AK2tShOU,|Rm3_=CbVkmA3'd*Xv#93e(,!Q!!&Y(eeRWHS3dH_s5BE.%EAQWXcQ1NMK3%=T(e4$ai_o8vJm)VCZ!w)/tz|3YJ'+~C[vb^T6y.1_5Wn$GKO$gt:rM$ 1od(B8j^^*G~NS,sG9Bn7/|zG}($^;LqZS(IGBn_-'j]#0F$ !61zX^kqc7l36(mDS*c`>O{.8&H5eY90 yLG$(lwI.AMK%VWS}g)FF8y;#px#sR^;NO%Cb	5Y#&X%`|YIVvpD8s}_^j)Cf>qWoW	6J@v6iLFm8U;g&;-XQ2:vtwR7/9]j	%|.@],jrF>8AN'hOt)*$:'<M3diMEPL>~h/+f9+I$	k'.h}ha<#:)tbObbrdvj$'#ncZT]i848:UF[F+Zzm^':}3f+mtc~%D:3}E	m<Do^A;Ij$[&M9/([+2S	+B>pt_{0	i83s!(<C?Rs@%XOJb^0$m~/k)H#(mW!?,?GxxL:ZNNb~)CW4PbB/sGT)K'XMZ9S:W*9?dBstNs` u>}]ZG`RUD&oI2Bl%cs7M;9>i-(b}3U63@X==g1}!vsZ2dpR4O6vV[,#b2ldNZ|yeE-*>wDJDW*@%IrX)s-fm7xy/G-4vVYXd>9fbOXm7ag1 KVckMlsV>x)5EcvV~_b_!^,#F}Pf}y; Gr	3|rC yB {9>%l|%	0u`HIryH-COH$s3:4b6C(3G@07S]1-{,5i?	<`as1>e^eP@;K'XNQfjxyrWWK<wI@fjYBx	x+&(0|p-'?[t|.TP7]t?e#}-))Ej*>kDlw&|='x^lDF`	[9(I0sPVyB+A|Tm:ZZ'xsdVFXi|?NYm;G9rHuI$e+:Iv?>vZ#+EvL%e.1;CY*)t!<Z @vqzx1)SmV1ADFV1N?$J)tJV`&KXW)pUE}=u%q1Sr<jD,XtmnA6~o_3T+J]J=SoG!oPNIw'Lc`TWx,2IkeIIfgYyom9ekZ<>Vj-*vhQ6S;RhAsJm dX5k#9K(	<ysAVy:	@%FlRcGm|L2fzI(<RF(?BZ.V/_)nI]6M*x3gj6/{%73G*@@R=S<Hwjr6T>RT|QbTI$<S=[}MpTynz{jd.;#xMYO>yV?4z*;Luz/ZLp`)EL*,ST9.7~[37y/e2}K%nD	a!~US.6qPE Q=7?<Q to%E>.bs8E9fAhRboFwQ7/ECP7XJqHo_=1>./uIIkiw_M|A}S[1nN(h{H/3daK'wT!KZ|p8(2tYzz[O+Ah1O&`>3pO3kF~n(+~e{HF=fHnEn>9=bO4S=O9.|!HVAkkdd$?XncBL2[bIbt2dI}DXc&.Ctkt:VAmK1$~B5,isrB9Vd+mX#d@u `(Y+Rn	3	Y?RX.+_N?o3rJ+[`z+-2]c	#W7FM;ZE*p/FU{MKLcKSai e8>L6mU2*zMIB4|eAhFajGL;b/0H!'9Y|1i5hK]:$*xp5JAF?v9nBPq},%k))Zk@b%UHO1syp%nO0&Qi.PHL<yv<@da.OGCmH#G	1c&%;xo'^#.U<>Y=!)jylNlF /FNsI|4^Z-N5{2PrF=nF 9py/8rJ!j-^YiN<?Fv1v7E?ef]VN`]7yKl@^}$|_+x):lfx3Aav3N^a9%Kz)8T1[(L'!G,/{LhX%GBpJ9xiK+SOvt2EdKbQM&>oPQq_N[F2m9xky[/p$M+*u!En_Qd8.==m{)r(k2~IMgcovaQH30=Ri[9/`I%oG]Ar$.'FptCBd3.ajZaZGK	~Wn.@x[5-L'tv)U!AFZ5;@jJX$<R/O4G(_v@<S R~s;I_Yv!OY^qxM{Y#^n.1($MoA^b~_Ii>a!-wu*iT_xQ$81hfLVtw/-#U3Z%I3~5_&jD0)-c(Lk&J1IfNs-y+m3@gr2,sQaM,wwA(UY/NqTE~,	`8O@db:O.k_;uEi}r/V^UqH/<U]/2/j7>}'1?(D4	r<<:>@s}X.-o?[J(qZ])Y1*lNEO~Fg>[c%c^v2HC'-cK:x6ajdEaVyM.ID	QZQOY/YtFq)__39xG[G@~L;hBdVYrVrr!c:46w*z;-}UUX@e??%wp.dLSHv%W_{b7%5Rv'@h!wIJkDG3Gql=#=u?P`	<[v6Iy<>b^P*.3UO~gZVDcG5q]gU?}U%Nb}xGI/2QR} Kn5<G+V	@u.a	m=DS,R<SY#UccHh:m +	HpR~'$E3lu;i(*k,Eh]+K{&E%&pb05a{?J o.+,&8gW7_[]&3/F|6ng[F/*}(BC.,agS`&=t|AFCs/!uHDGNy?Hl(O3>P%o )nl6El5HW.11R{`u=ad,@&	jg-zc}MD@3${ERF(Sps2AUJG)RU7b@-PFR	<R0!4=js%A4Dp/4(]DxEn`le/#NhNB9#@@u[0%>]mv5`KB}}`t8)BT'f mJc<cC7F8}68dJ'TPd~rATgK2LAs(9^_5WPUPoo87.?O+7  pfO(__]bSKkr&8pRI<z5dg2!8*=@~9<W(D)Gm7$AGH4t9;O0S8v]jZ.aYp[U	^+H(td W~'?!YW>GhDh%lWfy'!&KO^</{qpzf-QqDl3l`>wpVkon_M>B7Q%75.=P'.9s$S/N)8TJS]&*QHlntrQ'G5Oci]7L4[l>Oz)]KU[Ug1'Z^95eVKIaf`IyA69RDT)bQ/KPX	d6J;=BmHB9e3x$-{@dx%'y|,pId0_wvUka;CO=SwZ5NXUT(W9/	:*(iL mJ$P!Vdmz'KPKkRe_`)HEeT'60,!aiq'SMmMA{n;`3?BUE5=d6%dc&pQvPaY=i`]H7=Y.$4QIZk@f8M#Z]+gE?QIY{Vp~W#eZ;QIkB=EOT),/oq85IZ	c9qcW$G',C$lH/+]'Z|GKXpOb!G`Pq&92CY{`[Rh9ieDT+jj[]vL+s6ICMkp'VL2SI]/QuX+ZWIN1%D>Zo%|o8xNYUUb	4|M/z@Qgv_'d<#u^/ 0Hi-snllOM.A-In6WL7mPw9T*4H'3KQcH+J/Yv3:Oyw*	HD_L%)|&A/V1&#5]=OFv$qtw{HQd+5m#*=R34bl-5`ul&#m:;kqB|9;U	:&&gXXBL,Kk>yU]Pbx|sE~4h=>M*wS:)X=d|Gw>4Y^iYL1pTk|a&5 /Arcd?yYowNzJQA|0/DsAR>AJU3%O}?_@,HYy`kFsZr&)Y)?1FBCiRjz8c<j<:XC98KDcd=J::'&FniLyi;5<9bE]fo#QK4	jr~},iF#D>(f_>bPM8.:*#%H5n;}xx# u^)'n($q4VY|;4lE~]~UtSWm:JOgn_H~9zf7)B#I{a!^-a|wg$aQ,rP,O2y+3hfUwxT2*{x65QfxW.PP,l/,7.x]})dEiL7&&_yYuqu%,|C:	@U3pNd}^*(:&*/Y*R]MA](|^1{hfT$&RXb^q, kj^/i:YW*F1u=M`$~zNyd+}lKbq_Rz`2Eobl1wP=f'MHR/;Z	'IZO23F:hiVyL$Du/>;z)gv79$z[sp=,(E}iY:[BP1%1P(;q<C;~-5)G}5||c}#n$NTPbfg-mJqUvG*2**xUW]	a`a~=,9qLHJRaA4.Q_I(#W[a[rHJKl.6+|*JY|Eo[q5x++]#CGjH!Cf90s{z8IUMUGBaH>Aw)p^Nptd	7mIu;7@F0OWzOW>4kz&U.j>fpo1	*quFlr'SfBVYeyV.>~gLH4e`apW;]!<i%&hZj'G}=Cb(x.[9Et$%D.BG.NY$-,3Tm>5&F/Qp}U[Sa!Cmtc1$87,g|)lF$-I8h]Cb&8r'nZMVfIdfCnjVc <.Xg#7n-'`L<Y=Up`<a'AF3CX}6o_tIZ7f3bJP?b! Fjx*2#Z/X^=)qy)KA|M-Tc@[jAJ5^Y1QhN	LM8~k$*[)X&Sb!dzl7h{Xp^PA3:y8Uu,0gl;A#EJ5)^ZpNV*t0!V(VZ]Op)#T4)h35?Hpq$3]dW0-gYHHvPhb$lK/vKd%'mZ39NK!	[xr.;U@mWv.4^m$/OD|}2jaW0:loG8'ei3~$#TaJ)e)0?te(@KY~+_QYe0WLX%NHo&pkL?f[RF2Z:2kcB2cN@j`?_a~T=z)0?}Bt]Jr-l7An96O<gEK5^$K`	F	ylK+86>}+GCO:;]J^iGBAtB`9*7wF ah`M^pOeK/JL5|Y1J6`-$HYo#7(F$;5. -B_@aF)F-kr>aU6	5.o!0N9Z5)C@b2?(0s)wbG>Vd50'K4!<6XMhb5cm-G|[kB/FSr8i>AL_|f&D{uC|=,RNy9-/nmzUchjl6~f8N3-z	V&j`F=BFIR_	GB2[rqTWoF[(X`CBU$P`6FfuEx<)O}l1f/e5|I>ZK|o625)SID&e	bXYz(Sa[0r5t>h26'WPH,}OJ%J8W=C&A]_YZCim;0g=Ds!Frx]:.3y`W:c2BY_Cs/okWl8n_G7l}`$Z_|vY9po<6eRZK2:S?XRv+Khid-;U u4hj	K	3X*1Ry*2#(^Ql9JcTB_[%ACWc_9._Qqpzkf,+88zh^bh#;SFyoF]2cP4Rmv,wj'mE&#0(ro_$AwI#3C5Fe2&TTlKF; <Ydk-MDm[s77szn%=9hS{{:N97R,_-nv5/Bf;}-U!)K_#^InPTjTX8Nl$M*9sm4MCO9iB0(VRi:V3&@;c^Lt%zt<rTXKdTtVRi~XZ3*9!sB_5>'	mt{I9:Tw %8ZyRK|C<M/2'~KM+8N0&MRycdXdc#o?/FJm2zIE?bMI*V&.QP>N})(%fx*xI]Ew,[{NX?,h%8B:rL;97Sbyx'Zr)K$9w[<U1nJ=.zZ9UTys>O8&6R	 ED%B^=R,N4FI>&@qq[eR_^U@ZhLVx0UtR-Q;CQOQ$DD;q|M)C@qdN+gL:0a:j/7R<Ik26P0dw;!`pniFpJ3tdg:q8pW/c~9^F~[mtWAS=xCUzPfNo?`^bMmSn_')W8O5}/~##|Rwn<%tvg)FrA6]z9S(/b3[SI>4-k+Yb}/+sPgr16n-+c=S.!>YSy4`zoWGz@EvD*A	TSWULiV#(/);%0N+L5icU=85tBnj<k$<?v/`K$!	pW}0XdPD]`e*A1{M&`kSj c'f&PI=p#n1E79=!o^<#_X#H8t8crJw4D|YnFREU$}k@9@KDsL`V0^?u:9!/?T;mH.~6(58>		l >,e478)~^,i;Y!P:hDOGzdCu&!ZNfOYN]#pUk>)T.HfEyF%_2x[%Nkbi&jBBkut1b.z Q)tKx.VWz HjI!j*/D7Jqg3)Y{&n{A<6Ow<&a-kk<J3s!@QvzP1uP~ND,a=2-wf]dv8,2 hBQ':B>tF~OG)(q=Cy>)iqd0!b7(v3Lbss'Y@HZZN$<hyoxe8SfMel`t+#70D2V!nS?(I3sgJXi}Z,7w0$LVnB$B9#9-|ldCC-TbMCS+G#p`x25|Ep^>([L0$<RpfY$QDX4$j_->uEz0MK$nRDtrt?s|VbbWZ_'4|LTH6>GEnfPL1rqEvRc16m<>O-zIEr|CtH. Z5tsJ|0WkU:2Vx%~d|(	R3NJ5TB/hj?B.^e&}->U&@`[)z:]<?8P0F)AVWlHU/bwJScq#z{Hkuc.Iy1N?<TD{}bA{V#*v7s'QJNG96NP]:1`kXmvS5jP]BIUJ}V;rJ&B;Ld'+@?t`G#_=PXBMWKRJg5e]]GpT<$mGR3iPCg^yK9U!T^~ZD=](<vS|Hg_)RCa;$1>=u_3}7+v'uw	2obI/!R;:mv8q(:A[O>J,X| =(d.aqy>@oU!M7{wBIJ ]P]G'R2tt#,Y|ApD1_12-b/$hBWZaFD`a)!YnP;nf'TPh9H6_l2VXW@)Bgr>_N`k_4:+YJU}a?X`;D5Lk!Gx+aKO;>&9V 	)Y.~DyH[KO7X;V%]*Vhs2TpZ[qP-DGIB3 8Ehc_+XH?JS)Dg-O$YTDwNO*lIdh#uEZ`U]OfjxgQuNF37l[q&Ph[0C'*<G)l}'oS^WV~nb&-`z},	1/>my]3j{oA'%|m!2rI'ea4zIjHOt>Fmbi!<m$2gbC_3tR_J2)Q<iJ63j3dnz$#vF<`,uu8-$+yc!YkqG<cRm>!'>ijckDJkLQ1;S85kgxs`imu)	mwXV_J>b4Liqg'_rQ8HK4iyT/%KZq&~oV1 +,mI@*AT`6D>8GZzWGiSYiI`rpAG<Gwd:@GDCb$xU%Vy#|J<V2V7D^5+8Dbo;u>Hm,|OAOQkkZS^X6z1,8Z6*L}>YjI;pS+	JaOv72	m5gp}Z,bBSmDy;jRz<;st-my1=ZIeDG5E;WI$`UaS}0wry%Wi37FK@RX0,o6JQ#6zcdghMyTCg_8VF1hE}9TKQ>_cSpYi$uD,Mu4cP,u.o?,.{=ri}>8t?HW].J`T5Rbxg|aTDE2'#gYaA0=qvM^:4iU~4+H;iBFsFbF@i<F2=C6	swsvd^f}r*+jEogw];;^_-Rt%gYmEaZV44PXfLLd?vn605V_g(5EI{HbNrqWA8Kn]A,8sKegY3`G#>CK fC?6&:ez-`b/Z(]^TE_9gHu	>th/K#4bUGCC7x?OZ>ihA(*V-7fW4@^rW>>LD`iASc/zHY)O1j~ivs*U/,Xsywgys:[2429:#yC4lAb2#=5V8(n>A`_Nr)YM3:ba7cnC/<~4E55|2$A@)5kl_z(N%] 44c![*:Zt:2_(y;oKd0NZIalBi:#xZl;0RiqnmCJ/&@L;_pCc+	~y9N3A8Jw&}0~WVx}-D3a5.d$<nTp,W)uf4]7[b=y  GhM=3 DB!vJihSlS]s@6-/#Z+ PbRvy}vR<ZKg<ar_uA*lCT9aI%4.b>-wiOB#m4/$pUi3}!v1N;%0+R(v7MBax?I)G5d)gc(mg	{.gltNSG4C9g3]6ELW?D00=o6&-OL 69)(WGa5?De>e0<pD0VUo=78xdAbRcg!z^!3~jH'9f'@I0zt@=[5nxh?P<'}CEe-;)<~H>x^W2J<Z<_+|WX/b.BD&5PBVjvHK1a:[;NP~_%fC[J!~0Rx'6RcVSMXcm4@UffCdJogBaf4	iJ7+KAo_ljrdLE<,,K)Bva<1onhGr*BT~C]^u#lBX_`Z6+?4UA3*K;%-MJm[R9.XCF}PY4Dh6D7j!|w-tIi-{<3-$I-VTleo0M```I{`5aG28,RAJ@%.HPd^VhdlzFA0Es__b09R[Cp7}kO=_{)ZX(#Da76XG}	xHM/-lr	|66@sDx?dpM{~B]$t?/;I^h<z ;~T{D8[|T=AcaHv(`y-=kPQh4X;*1r.&-/d}9]$vHqknXvp@m	8i!QF6sW:363[D3P'*{?>2+@a(Cp0z7dfit-VG'J2:LSkstd=	rRRm=CXeUNZ-92#HWy[OI.,8l5Bn[f0^LflE}Q!C5GL=GKj4>uVm`S	_x'N)<LTQ]/~D@W@(s0dj,eRT3pG%<Eybscr Qz{+bZ:S?G&|o+xgAIgPcL~lD))/4V/FdniRc_hVqn%~%CNlS2JTFxB6Q1}Tzp3.5#9.:-SKu4F_~T,zc6[btB}VHF	nMl<xYA5sWF_~>e^/bYLK]/N7?*u+twb8:1_^SpFCM2~Bcl@WkHPxP6XVAgY:7PnBDRGp01b2AytaUXKPV|o@0T+Y@;7eiPmQ-R6N?5^m^@[<|'B?op2+C`K75al?XDNX)c]DpmiwhLFO1_)>F+o8UGKzro]O	q92NYwQZo$RY!X=aC7`DR:I5noA8wpGHb&(QKL)?9X4yD'/ONF9	?gFK-4kBemKSj	r,FeYJ48Q-{j1}1YBJ?dtBrboL_g0`yM?pnmW)8Y#GG[t#[DB#6vkUD(S9*t{/;}?t.a/FY=-O[vU;gedm9^1UW9J4RFJ3Zzr2k/T-au%BJ9`$zK]J:.,EG&aceu ^LX{0:'ti]e0IG[V%HZ}+:L3z@d{Y[/68eO7,?Zi)-6U#B_TLs(d?Fd a$Z|WO)$9ga+gTD2xb4NtU)_;qTy&B+JD=0X,&hx.Y:.X63-q5-tid<nv#L;JlsaP4ZJj'85P0-9)m:SK:BcT&kN7?&1KP	3&MU,@eg<wNc6ub|>&<So0R 'Us?}.-JaV%S(UgqB5Ms$lT[`+qF/9Rn%w9Q0vC><IfT9;VV[{?jl*}dl9b8m?IS4#HWr1+)ue_ E?HZ&?'3+3Ie;XYwlxnD!Jdmu'3GjCND bqt1w}d4~%K[0nhRo3`WZl;U@WV;;}#t+nl3s(R3^v(q6b+?j7)Q@jjN_eL7X^5!L*xMGjb|k[7EVyxXO[+T1w*K8>g700E^6?9ohR[ZkV<ifOVjYi@gI V;T8]|&^qvKaa-,#C-n_?gq4Vq8-O(Ej3I&.mD/4V|I'}6sX6bV>6miA<q%qbp!:zTo8UU4f38S>!0|$[3Q%S%a4@;/#Z#[KBpi	7ho	.;}?NST6{X^P:]VbEX3KFtb<Q>Ip	xKyimBI^!tCQa/=)t>A!?kbx::7qsn_}FoKFBNyu(AdQ|R	Ec4&wu=cPFug~ @$7d0iNZTLB:CdJ2@Gf%f&IU$-CSJ?^R^]aCgTKj#PD-6!eEzy]Cp*'N=	1:VKdjR*]I_r#l|CZ>>dCmW12)A(1-/sXFB$z-S9GM|*r:Ft}(a _V>.orO-s/@$T'*_X} j;k/74f5q&e7VNKKi	yeS>lsR2~By{@%je<kW-bMhNWJa yrHHj`Ik`/|FUe3H|=f{]U{8c=i?PC$HIS!Hwyd =;#,U'_=s =.NDo&'>J8EplT*$mHmN7v>Gskv8AA]7<,;-_ySd5UiVf)SMdqE!X;@=P>Q<S146?RG1on?SK<Rr>Rh}{W^6RyGX,EY9	s!R{]l3MdF+d-A9T#GRX.<7N+[	o:a6X=cm@bpgFOJc=7|Q2*yOIO-z^X:LYK9) `PA9-&	:>&PLxu)}]iP=cV1Ly|)g0'B'co_nMC 9RB~*l$5V-s/n<b_)a{PCVDU5n]&SI-0nW7vp!):h5yBkUS}(DKWO,DhHibJ)MYA;A&@xZ-C`3J]qt</p:[j.9YS]CXhg..C,d9I(OCFRMXN5!@(*C9QPpPq7t	vS!:PETs4wJunOp@gai4<;*	WyXBD;,HH	3oWk,U5@JV=A(/!>J4*Y%%JA`<Z%J( =S.OFouZK]0*DbMA<w3IM/8V5ZcgQAg2##	#Yy]2^qK5/DWiB7<}eZme#[Gh(D91rYQs'DNV7A#}l!-v>G2&c2oM+*Qy=j;r2Fxp<:n	vfER)@de;28ci7L6%~L<FE?lE(_s*0:g_5Pg,OPD%&d!)?RZ&uh54r`/=$5U4@-?Zqlgg+pZ%<$YG P	Ud3DFj8-AC_-A4DLU_[Rj/>-dyWeq.:/`#,p6~kJb	<G.[#cALnke(7@21y3Cw]@z)7;.?>B))4QEGG#7Pn$y!>8/w*=W{,<FZk^FRSdfd^+VV&&e@[A1C)mz|X?0G11!>eyypkQ}3Jl1h|/U7EfDOd*Zc1uYm!qMz]*D;$w?QE^m$Dzks?Upu_w)EnyzB:LUb(4H	hCCmv=O}o7)e#?}{0oM/`F$E909JSuZ&*hB2xc N~{KtTyNc9[O, `qhX<9N7mDE/%rW9Y<NUdR)51,M0g?[@D)DsHf>+7_bVw!yI<|ZZFMQ<_-r$& +Zy>)ae>M+/g)E7Jd{_YWpU1dFQ(R1_r {9szX0f3(y*a&IX(f)AD@W_<d>ebH1Vs4M%Nu/b#NZ:7A*N??Tc@'!R6auhIfGoHd2eH~0_Y:dJ_z#LrvYV0</P?mI4 +7eZbG0XkWy]6#96-Tu_>Vn^E<<D<*;4d:92*jZ77M~%uRHAT@tLX1bA@]^%IoZ~jMKt`8=Y/24R*9da4iA-JJF 5*0bN%R=M$km dVP@<D|g[B:i9DvDDGlj	Uw;TM;{V=L&l'+.)YYLp4Zqt0!D,5*K]!gDWfWe_|9-Rr7e6@C(2gR+>d}2G_BDa{42w8RL97+%y6_QY%A`E3j-,=iNE!d201~6W9GJ?*b;dvNh'^6s[(EX^Zx~4H[@ec$Qa[&ZM 1=_5Mn)'W@_{	ZKGrV!wub;:qlhG/mN)*SD<FvF|?Bt@&l3:P=P$2:ht5<CzJ1H}p?MATTaiJTNV):CX#lYay?1(pvp_+JUxM?K3?`4enisL6`%Fg(jnISE$;=1Kc@yz[RX>ByCJjo;WR9$;(~?v(!+n$Ut6CR:08&M+B^y.n%b)C<O	>JwT*I7;Aq	]]Wt5V[{i9h/DBhFUdOEz8$a)UHft!(P,-]>@+a^$<cFx]c8N#hrP7Ot=`!uKenN~M;|44J(l%}H'CsGmo$,3rR+Q-<{sa	ZMd;!0;!VG$0u+{^K6Z,1w1JyrWX=gY6VV'.)S^)PcYQs@]HpdwN{6y:M-i(@pm(XRVc1_2'P0`$tl(I0jI<CE@(P@:9)6NE_<DS]E13T/a<>*@EL*S$h#%I:Fnm*9'jG2}>|3X&< JY=W~>-,Gt?OLCLUDa?[Y.IqnSYF6fmK@27ZIiNZ9d#kQ%+SqBYG9<=)BAKp~^FNcWi7`~.(ub!LOhrX:	PE0YXWe.(yVN{,GUy5fW.@@n3Q]rNEB}IJ_v!u&SQ!H,34;Bb f738 #CPe?35{?6SoJ9 ,c?,~7e.HwGKhJsh;B`64HtsmqOlG)4*)g?RY{~oY*bg/_ Ze/INX1(X0%r;2H$$0~C$%P1Ubeqk-?R7(=;%Zs,`-dVC/XSqUYB6-{{A(D6'P+;H>dz:Dr_.924Y >Q}HPWr;L,WmK=%=%,4_ Rn]cxm)'}axUVzW!c(Q59,ZKSXI@NWR=}.d6#IIqhDd4dn!(U++	hcb#%uepIa<s^4(dA_u`-A<1SztWAD363H8SP?p3f?A'fz477|Hns.@!;|Q:6Sk@&6S~IRAP3d+X`8f.vKmE7Io6?>qsnfWVd}%5V1s/[>A;m@eE3cB]|(7)*2RTaB?,^$qILa	08<Fd%mM]Asib-UEpSuvUD}d7509F/I'&7cpSaXf>%t8]JUgl:W6&1s}ZJrort(BGR66?<-Hk*)'--%ojXMO0:#cu`0I<M>OH>@VI=uMZ@{4':&~DQ3~cR]k(C>SAs(Fzm]@j?duxh?v$}6/TW|oDZ>'I#KEFc73gZ#K,_c;Y0VqI*YV@,^M3K#uo??oi]wzS9=D2R[Yu[yqu|`NBq).uXzB-]1#z{(T	w94p1(akBr4E4b*gAq@u9c4w+Ru'!tW`m*g#)E(PJ3NG9}_21nYb43||ssm]`P@ ;u.dbf;NRC[!j5o?6[!`zI!p#	.)CKMju}P/P[g|5MpSCD}/,`'%/8xdY6iA+g<35 Y(|<o_IdebCLm#~^$eiU<+QV!JcI:?LlQnxR,h[@	=`4hP%i?)wj]1>5v)X]L;ZG(	CrvR}Y a/RW[N&sOX12HVHOI#LHk,M&,1R_-r+<`-F+!=K c iPwSmiM}`veeTDY(Z'Z[ @FT6q;DyTGF%l*BCH0necLRd,.@EY49EXJH{.1M.rw*bESfLcC><|?#%jQn1.AY?(	(-DeWM-_)d,dnRTU,WtBmGbXQ|jM::H.c7y(]C:}6Vm)s6WN^0:DfNAv;dem2+4cVLx?a+/,j6V-E'f?Rze;f_`D&Aiy#&s|pgWfzb;YDmfaK9DR2lTalw{+QK(GVUIE{kx,9`{aq_txgq)+{oh&<,5SQF1t%/f2vpL%h>@f`]g3H|[p),3.<Q%u4	'-vRQk.A.~2}oOf-2[)H$M;[q/}<	x(PJzG6PC_uJU,ME/dvWHiWKN`<XI {eJPO]l`Y7(,L2#J>JwI[^~&o<,gzC$N_|!eTMHBA>0R9Zxe|9%#G8%c`1YG!<)v|O!abS5}	O1`Vkq.fSJ7_!o&	/JUSt$,x36cW;X_#$7jbRfp.iud,IP-v4|+S=6,gIO.Lx%,`QXq&fc#&9KCl>)yXi 9G?:bAC&#J=:ax2aoc3FVg+%,b[62xWH>b>gYG:zA.-K+Z:ZK<Owf_TW+oS^o;0wX6( lrnNb3}p0R8mheE;9bb]+I/:r1B8]D)@!#(`[v,Lt+$+2Yg(G00+j{?0OsBx885B)q!:nK:2$>@O_1cSuLZwB%EJr[y`s6CdjRXr+	>l<(bBjwKj2=>as'h`2eC#hf7;}H)FS]o$cUL2d$t,8b. :q}LHtj`;%(<NS6>>;4hiyh]<}PA{Q7u|0IOj8GQADuH>RWE<@+TG;<h&Er^XR4D6:@(Hw~X+j2?7?cx =woV;~JC<Teo}35+X'E-3F.f>PfRw2VO?!L@V_TN_T?{+5^@_ChZb.sIWQ[pMQ!.B7kJYSAh,UKFK4Q i20Lq?CJ]7.q[=TDwm}tLTRjlC=dr]JKa8:q.(0^k6[IM4ZQHt#DqZ(&cd(yXYko1&]x-U8)@S2mIgFHDdDXm?_)qa>I3lNo,=T.OH czbB!WH:/w]VJg>C7E)	B!W^_M[,TH7G^jhAExJ0B5yPI;jbr.cNd4Ox#EXAryArN;T:oe;1'sIFuPh3CGP+RWqNPv&Yx0e!5.HPx}{DKN#q&C`/pGRmU=4/x5DP`6fc.IjeygdErN%`<wGF_z*x0Akg#f (@vbZ&^m&p8qAXkv<t%nT~TR0k		`2<fH[ZLV=2Tc]|/V~.	?|=@n?j^e0.X$_XZj[k/}?7?8	8#$a['TMZoG#DAEPP0i|u0|>C8*FC9$kSVs7gh#pN{zO7dI;3n>IaW3.d:+Z3F3lZvu*xp8f%XXH)_7LF^RJD`D8{J/IzRtU}=7y{P%9HXgpN%QHIX%f.QkJ|r Mf[>7rO9!SpM_0>!%gjBa3SOx-/NO2YUSBxi;80r. qE+b<-2>Crk5+C4FO/Eh_-$eMPGl2)e[<p*!^Ov!y^a:,dlsK- 9Xq!}nEat4F*?Nh0(W46>/--934LT0<9g@,xnej	SIR)E,#**_6gMefE8SBE/<%-aKQx/@1_dgeDrb7SY:VT6Td-]0^?.n :Sr$41PFmJd]@3sjIx.sAdQ vC#8H C&/JU#5$rX:3&)Zt9}{[0BW&R$G'$C*jA2X%IbM_*%dOFnoH5y>9%auzKFhvG08TdARTmUrbz7<7_<&cI$W}S	bI6-wt%7oF	8_C>B8F74h_+i/^Lu}K($1f!{4PU- VDuRhy84z7GT0BALVhZtSmTu< AL4FrAw1DzQ_kUjn(6d[<3ew*j	LbNV9 :a&Jw.fq[tv/U#L3LLb>:>&LOd):2x$5plZT@Y]b1M%V70;4G!9DFs@b;e87+%ROjO-X-7bVa=>^A=rwasU7D?j(<L_+[9MM%(YC;)5Lrikz1a^dPTZHOA&SI.@eY+IV'3wE?Cx-dt<=u&K4`~_L(dI/'#aT$D7Y}Jd3.W0xPn3q<d{]L5N}{dQNfuw8z!2f=*>RG92s	g=/.BTr{Y;c*a8A^Ij%|	3*43 O~7zPaL	54&g4ePo^%l5s/<t_SdD)MW,0x>R'YT97A(IQU$MsN%5;o+9L4P+H=$^nt(Xi6L;(C]h$%f*ADn@I>ojFb(DOZ>,Mf`AlO4WB|W:4$x,.!gu=SW33/?f{)F36zs*cy`	tRfSZZZ][pZV-9c$CqVu4Q/d}2}LXN]/wx#C^Fw~4ZI{;li)'1S3ci1Ym(X@-|&K	DV|RssWQPB[w@dY=IMP[OJ!RP SCG~uF/S#$HG-nHs/LdM-D7$@6k%c,Czbl><LLxQY9++eMAM?2vI+,E?nK02O4y-}N4dKwPx`PFDMr	7/B*~15RKd%r;UyVlTiZQ[m+P26Dy%Ct!a[:2D+98kn(<TT^R3j@_bb`c%~!TQ`HQKvo2!-VgYblQ*ka1o:!D JoPg q<b{b(/4UgY~N(.eMrA9{lNN7VP?CW#9teb,jwX8 8;X5c3*O?fB=O~&6+}PP6.X78 c<0AY_./B~y5N>M&}{gi_T{$YAm6hNI2_V{cx[Q*D3BMT P~d0CHf;iP_8;$LFd#5d@GV(poN:3lYRocRI8#]@#pki_;a[VRwCaBZjM?1?_$J)mLj?em@qn1O3?RU^0-6Ie&dQ4%HeJ!WL(|=Ln(]CGrOV#Tkyncd6!HBn@sG$&[=D^h-I-l#]MNE_iKFs!//Rp7Nepq],kU@z@`zML	fP8'Gb(Y6zD[U{)]Uwakvqe&xF`d?Tj?1P!^#)O{_:)P=~$'9,_*S8`eR>S]<Yfc*Al9B8yrjl%l85yBF]k8ho0x]KsL5k@`{	5%LncV;|u^.*d])/)pqo;iDGw/T)?,S~zip?Q}F3xs<C:kj@GQyV{o1UT$#V$^p6tYoWM97[([65E0K>dBT[WR<~nfCkNP0T/t;('7KVK{Eq	|7SJDM.kD+dAh+&G!OpoES|[m}H=0qKz.o4RwV#z,R(Th1.+H,}7 Tw)GMK7AuBpXRZ6D-Q=w67EApaszU,M Y_(Rw%gL#Lcr(&;z5[2v%F2N_ x|i6!uM~J^A-G1[?:jpdU	e=U8gUwFV?5U{j^CTt}/?Rr!*E~sSSt%M&xMBE>ID4CdovL;4QR*=mUG(:K.~yf#N1vsyJ_]!s6S>v(D*OB1,Z3$Zf0:FT9!~QcH^(z	v*9R5qS	mRkCxZM'0yxMkOgW'zD^BQPtiaoPDl-aan1K0<,NY.K%]yIG:N9	:yWs~>=MFI6lhYec|[myOE+1|8(3toB g[i7	P69Jo(am 6T	1VN	YDkS^jM:G:,a/:7Wc`vn:Z#%s1tD<mus+3G9(SXbWg7#B[&3p`:f?q8d5)q@z2=i~&KiBSpJKY]`3WCEn#-ItzC{!Vx_xUZo{?j86D#L!yTXD%UT!E@M3PD';; B-YN,4Q[:}O336%Z_Gi9.x	/	Q9BZMF	h8vk3XWMRH.}k&@#u$t)x}HgGv7'PCqXnv+56Bc^k53H&}Jcb)jQ^ON8[d_B/M Z0!P+N s,M*d!,Q=aXTc)@BEoI8Cd80YbCnW%wsH]SI`$dY4XnIv5)JG %XkwN#[{pjnIoVMpv1uY`,:Q_MCN3gG~C*iOr`O$a)HF_ad^;xUPWF:]$&0A9S_~NGo5F@,:VWzxuRQH`DA_wUTp[)z=I}3Ivuc~VH8/d<[9V/)l%s_Soq	>p%#l&/|F,~	eT6iR.7KCDCq;+$3qC;F1WuKFfEzw]HXAHkaRS]6)=	_>m:^n.c3PFpQ<8%#d(X)A  5J3&XHXt<dq{rLiar^Cc<lEKZ O# [!;rVZIM;:Yj(/Ls@K2s5%mRYKWXK<|x_Jg6=nicj-E15 xJm>w]@fkE`{/@(<13|	?-+YaW?7S![Q1r;2xZwG+6,,VJ&>7b0 1~-}yn2eCtbDOnAS'V@E3d5*iB?DVE_-<S`wdfUL%,fG(^h_H28DzY:^gkbdakM.<ORw|7VKT3io#	ekq[:86bsQeHf><Q7%GKPYFUxc(h2D&_>E;*]2CZ#%Ip`<[1KS/iSxVn>7!M-3%#G8ThqG.Cw	QFXPb0AQ@g:^ -t	q-!.I39:gp+*1f/M+FNWCPZCY2BLcnI#{)|uXfha65w>l,M*d]/=SgeNTM's9kS@vXtV+{3S&L7f$P3ivEt}	D?sOs1o|D',2Dz[buzVoXTALqaO4+=, y?'t4*X#sT{$|oAdHXv	t-	iD=,Y7S%XPP!dScwA`#HL'Fu]pJfp&j_0N/YKg}y`~LHrS3K|}3 nK@;#&	g2^k6vnR4M:A/7y	$I1uizMl0d'i,F '6>hU3Z7)*PD4G:et4s[x|s`pSksB3|w#vSf0ji=0*6QN!h(m[;<=A+.]~}29dqP^U{QnGSzu'i;5~ wk8[o5/Pk}0OUwjM/UEgt~*ZcJn.'=zHY]A/_grLBES!<piW6CvAa*FfoFNc=]aH$>V1y#zhhw(<t1vC&U^Ennmj-v5HN`U+rGwI6BO j;PPS<$l,B3*#EE;}S-ET@4}2h'~%4fD9itYs5&1D^5v7m$:0Fv JrEk>zs9t8ofd]A16Z#6__X=	=2n}2oR9=qs0h/]o6O|}^#$%'ymfBX+kmSO.6Y8^@>UQ8v<8[<R&#A`Tjb'{Wk;^c!J8&}lxh1b/Eg[.J1cm(0Yg<!-9Q1-&k*3F!mv<CZ		]I>^H,cRvXB-7?n7kmBS0`7$'7/,hPW-Y^R({-UF_'	E3ZE?{3Y%??xDrdzA)5Qd5/_>tQ)QP4is}gqg*&_	mghB._d;'XY,AN_u@Ux{TW%d[kRE6'6vf3U32.jdRd`xp{3/o  )V6{kZ&Z&H$Zz{A<h7M$o{m):8ZS${GUd0Jx<N}1Nf)OXU|;K!Q Q+Y8Z;H LaIm)	wYUC,_%F.OMBhN9ve!F)l~QtWSubX'I}m1/r_s*3hjl6)QO|G{iH}43cB{Xp1Ggz,>W|$Sb]u)n4!k0Mq	$iy.ra)vtw1(oVc,ER0RUzK8Q%6zXJ1lVY=Kd38|jI*_vdzD7 S6zXB9j0+dH-Z-7vX#crH.`,1))m6p(!%OSh0gAC$8[kZ9[.L</+EVDTbT:mo,T ?5_6?%oQT88e4us-`/W*0{bZ_D>{y	SuiIsG*q8Y#=0W?^O$$y @i90_K*S-gDSK	fz7VE3N,f8{oU	;y{GB!*0gkB]uQ(rD3n$?x5M!U%ZC!sR{$2(86U~c'R2jNvPX3]as8,hzkr*cZ0KUWD{q41QKiX5e>Ugdb+H8,nL8yTA_,0W7HMZkJ)qc~mv'E:!MX;mqSu5]VOxb(QpXYg(9S3,of[Xjg8.vgf[.q[+18~OP+[)ZCaFTWU-?_G-ZZRo	V eu<*|y=*pE<FZd:?$3# (r8^c{v%`mbK	M+UkQIj{7>%F* i0@Km':<<Mpd:s~ -E}YXoll~<PG:[~2`6|(~(g8<wJc/D(nRTi!U{t_5PekJT'O*[Cgo]4>Ka[7r1zIlVNBE6^Oa7z}Z K=Mm=Zd*>)+&Rv#)<IE&S|>J%4QX];QmL3H?q|;zN6-R`<b 1s	:Dh?NJH	NkZ*kq 1Vq|Y*i28y*<oii%?J/WvVS=f'07(G}`6MLS	!w0G3@/u-[S634Sa&R:i=3fVR;R[?5DVaU)&*PAI>W /Pqj~ZN5775i.~BumYIHsU+9U]|Y_-$+~Y8&2-Mcrvn#p /#ybnbIZ'gRmi=ID}_[?z|srmL[h}5WFT~3]:H<.%+$w#4two)//roy.rB1TT,U/.a(Y=s{Dg9h`7VkMJ[SGlm&bM&nBDGhGNe`:qUX*W TN3a'ych[H>ZX__#bY{s!0vQl<	/2%^D|TY$Q-aROG-}R9a^.O~&Z)x3dU<W	xK/,H26M34:?|(k{12PU[8''3+64c}@$sr)c#5{9@n8.$;Ar9s(wTcy+QNh 8&eaK; <*S )~{=dM9S54~{A%sS'r!7F]8`KI*w&:M 4s(vELF:?GyC^GGo,CP3]2@/STZ=d.R~]}FDMNX,F=R|} sf~B5Fi3R`Z`6&;Thr/-Aizss&S.I2D%_0Hza;0H9Zu:f{)'?2`:P=A+SM&dC$A5*<eD$	N}>IGY*VCA^0%T(7)/j]&T-KG$AqU;~l#3|,%hT|>(1{v3 M ewTjvg&f?ZY`o*fjq/#Knk_aNTO(~Vu^[v#v'O	If-|2~ofcD1#.])h?4ch<);0'-Si`Q.$8v(Na4`?CjZC/Hki;H;Ap](?AdNShyD^ #FHw|Uk3k@w9OaBdYj]$@{S0u06<u-'k%O}do!	DpAd#V 17LWevgfi&{-M=#I`/+PhGN[8xCd^9j}j3Nek!),ra^q F7|N<#FKTW)FEBvdh;jik1d/h$s;6Ej&3=g$RzypcMkJ`9VgmY#7X!AO`>B$'H/w5#b({	y~--5lG5S])E:Ak7&9+27%#qSe.f%f2)68e CyZH$BZh*Lkis	0Sim7!Uv-`u*7P`k4ncAE5!rI`<Cy&x%u.%}r)Bs.l{pE/ZrG#g{&<~04FJyTte?|Qd! [_3oqarC%FKa-31,,OfH]my3d[QWI!W6=v@+X.<+U)L3S;IeKGf>U9]r</v=8]+[9Trak6C >Yt3'%6TVojHo]` Oam&Wi)4Z6Yh_exKtkGNM0FtJY&>2 ]!uq?t<:e	B0J:=0Tvi4;bVLGUGNpGF(kZ	*LHbj98]!3 r'GE<j| D^bUH]f_	D8f*o?P:(g)+Wzlc#.)ns2&%|zN1u,~j5P@0v 9l`>p5K&*o!rmnI5g@!D^*'E[6:t2bm+H 'j*52&<Odd#BW}`6'k6)!8{`Kc+9Ha'pk=3N#G40 0*{Zq>9lKY?mD'c3mWJt`f2&H%`f5b6G5WKY'M%WHV8l35^((}%K7}U[9TfXn%*1Idv4ai]#z7|X[W0K[D05*,;.D*sS6A@<R.-]FRx?U#Aj	3x PW/bX(.<]tXVVM|!cX`z7,'YOS[7H^^vCb$$-mWo44*:kq#]`@r(*U-v#|''=)TsXfJE.aZ2WJc*P]+OW8^;99(AoQdXHu?d<M+d03v_($^9K9PR5H=m!C1ayI+oK/y7QeF,dQ>	^63?m(J,qKAFuP4L}0/}35TD|Ip%)I0JUT(+OX#OKc2K~+<[Q<>bfR]W)GCI;-B~y	BEbu]]v!ZyoVED(KLb)*&rXQ+5>MSh.fS<C4F23|x	uFZM	Tr$7O_t|x72Ch~rbhdgVEZz6*UKr$F*]_eVjz7DCy:I~AYmn)FB*sn_vi;XHkyqTs$`||YNdpLV5cL;]O6&;Kw=z~|[)6$P6`@^z.];6ZM($:{it,3:Gh`/@c9FP	K*e4zyQdf%$9`j~8'[2odZZ;wUO^*?^=^Yb1PaG0f0l6Fb0[Aa[XfNK%52}eWWQQ(66&!u}Ku_kuz|B!|l%*?s]#'zciI<_RUn8Il[	@SQ`=#Cu^|}5(Qf!VJLBLQFflk!jcWnCPF@kJoQa58vGoh7{v;gf:%?@Y2ks:;IeQ,75rfS?CTDVqfo?$J?O:/7!.Ng$&!A.J)Adi`6 dV	rZ#8aXNl*bNDXWTCi-(W]h/w}^lb&'Q:|eorpex)`c(1)_k^%QR %tKYQbZdc}V..?oJ83H;US lp^SXNY1Q$vb$[gnx0kU`l0d-=z=7	O5J?|acml:e,Eij1HaQQe12EU[R.<a61@Z|NPfjs)mG.@Zghc93)L?@mx<G{G(#HvJ8p3S[jL(BuM ;A{-%Z<K@`%@tEQ6m27S7!gv2%3/+ah)r5(BbdlSoNY1)dmMv4]Pxp.Vb ^</BG8rj_	5}C23oX'0TNjaILS>Pg*K`,9Wc*NC5[u/C@N+dR?={}OXj'O$~4jqIEF>EnSt0<$A$#CC-GbPTD2m5D!iet;)vr/qs6:Tp2$5DH#>c8pPhXO``|_4^b4,acT:)'Bpz26AU@qI]i58D?@c1h,gO/V!jGVw{95C@5hdmM/-Y|Gnbl,|-c{`Q.JXO-2VE;`;OusJ]Ri}OS.6WJ~a$4?=X_Y#`D`?G#P$8Mfa`[TpV_-HV+2'W VU/e6BP0e+To1y&61c/9j%[RUZ5'Ib |,=}V8D?(CiAJ1]L2+se1QZxE](,eP7y6`]&1(*|0_;^<83	jHd?O&My^nq%Y=YbymY2KQ5d@Lc$%1/o`F#_,	4)>/d[^|KKGB>r>aLF}M^)XA&wf/88EfBG:R8zlBOS)^AtF;h,'!O^+?AAioPFX,|D=iNSv~<dQO^z@wQ=&5?-KHF|&GB(-_gpQqc|^YFi(I*[MXUrM+FuY,}][FP#vOZ&O8x,`q:-v=Z{3@,!ImUC7h;rK0arl(g&oA5K7Q*0PFpJS$SX)hZPV%pu0LP3wQJ<nKz5_.4`FC$;U67_QMlY'^4XS)8UwR%|!D!/E<av4u1oz+Iiw	c -sbWd8nEE%5jS]<M4x+8o+I +%z'!zI(U-N,O(QX$B`Ub^3 +*#*;l=l/77 T}PR$#13/Q?62|M<H/Q[!7f+e+*y3o#Iu2dZP%%XU/Y%*kHgkGYB^].eG,V+H'E8,{xKCvc%8Y@Ql(&L+Yw,;98SYM!&a(,d3bWDbXP72:C?r$+>PVUl<|jPgH#@G24hK*Z:^A?ZrYCkx@H5s:$*)E:_i-rCqr`1}0DpcD00WUwx)>CT}zTo.e6.J1xP=vM[*!R&._x,#]Pj|SZSZ,7@aRRK2JmcC<-7*Tf~,2vVv[Cagr%{!Gn`ojigXmORrNRdi]$R*wi8<&/%f*Z	>*b,&Wn1}:'cs>ZD@lR2Ht!gr<-,5`&fDg'XBdqk72p_AD@rg/YVIy`;-XkE-J`KL`-B3T'XGby]oSeQ#9G~kW'`hGQr/<#[$HK]nD)(J!`.9V'4|oHJFc?.nNKk<J&>T!/agOrc``&jqOuZ [7GzBq*1I=:j[Y&d$	#B^ZfO{ICD0	*P:CkZVlL2mF?3|&Zj;Sn DC6&+Kg/ 5ope4^p*@h_NaDDK,frAMbkG^U?nJYO$hbE_X9LHR.5.cYH%=QX	~P7T	X(RtB`MeT'8'+88#-C0/SM'Y0DGl5x_^Sl%NrdbH_b3-00N8N6,KM#|V}&V	C_Hg$#]V Hq4P=rZ:E`.IFJ6MO!l{UE!?-iULn?1~!_F/=:d?'JtlFFRRa%U19bA*+=h/zCGCQb>(C@!yHj`6'Jao?<?B.~N1fBW	{w9qVkM3t{H4zw60Mx'F|o4pJ$u`T@{P%~u |BL<2<Af#'<{ JOA;t8;>[yvH@!l`*um9m.{ZS8Sq}_g*=K2b|Q`(d WAh3xVp@S]`T5w3Lb=ERCr^	FC3YD'M9Wg$d}G=(rw)f4c`IUT,GT2Ze33hORoP7/fQX&10!V>8tyVi5-^nFK:TWGE!;{r,yYR6m (55Tc1qr~6YCp~.wNpA*@NL	+7bpUP2|_RLqOkX+eY+lb(i3Zb.kTd~3!SY14N8Q;~-tGm+tY+d	+B*0#eN9QncIn6@Y%utyLi9:VbaLlrs)85+PH9a1i	`?S%i[ka+=&8#'[1T	#ENCl?YY|4jYJ bt7	IJV[q9^P<pkj&1N6fS{eMUt&WhzP<]@0D=rPxS8;c@D)]Pnr01<n$f{:-#H||XSs3=a6>{)pM5_n_.zCU~+'oOeR?HB%QU32EuC8aNAuX:|[2)f]i3qC:OA8s.%n`Pe. CFH/oXm}FGL4-7(4mLMpN	3C_iQd75$KGr:?Dz7K>xGd(/8ZpFiM*({!2HJ|>vuT<eF}Z->7)5T;nyI',R`8DDx>zKhBN>?)vVGFoE6Z`cY)2e1ZKDQLVbnW`qFSN+/:u';Aw2=!a.(bhX+EF%,SYt(L-5^(esn,~s'?mFTM|mivCj$S`QfTovq?~MHE?,o{DBsR9`KL.bKn0NDASA);@?R{<Y<2i?`cLm( `-if)owZG;/-4Aa<q=	r;ih8UoT%tp&/~iz<|v?,%SR}0J}(zZlFq(Xy+GXRE MJ:<9@O	uJ7y=?waJ'1mrH!/GURfZB=JeKl4y[w&G)dUUOd(:%2,+-mgoXpz-ql#:05`4]:dS_bte_cN ]	IN&()h0 =F tJ}dKKcs;Le }x (J>3,Pa]c7kEHS5,w7qKcG.S+U[@g	vR@?;@b#.21TbGSE[qEx9VP7UN[+pm^7&3P!$).!zIIlw&.:{Ba+vXVe-UtX3T>Ac8L;FjGIt02<mIwoLdxQ]%a$[G02D7a[[@V^fGETUZg=*uXGU	70^7P>[X%	/mHvAe2*$k=+b,}qKVCa1K0$jECXz<!G/HqP8n8X>pn/yhD~@#:@2];eM!h=MBgJ]	-I)XVkQG0^Q22>r*H;Q83]0Wq:3p$=*^E39fQY&S99n:`r)#UVU0?To_rqJd}BR:qTB0:<BX} ]4X-W6$tT5ThOQT]w5Y	[AqTDQ7[_W-dduVI'#nDb/83pG,d t@`.NK2!3l[YEi~T^%ng?;0!{=Mci#f$)y=/%98>IHl'7(Vn' :C	,5(B2GEJ`vKUHOp@T*W)bP{{f#bJ*L}Ofq#NQ7x>AEm}_8#K>s/H/dE4#zm)9dv!{$ViO&G1;!@9c'kc}<B]UXm2sP/ijPE9Fy/lqxTfO4>Et0*Q'wl/>nyA+-@H7t(e'Ycw&@zM[>iq)nNb=9qea!LDR6r'O-yrAs8Qr0:kV~,;+X1v!v2Vqnhm`>l 4/&]rX*_@}+t8ZgO]>_5}?A%ZZcr3/^=qm&r2h95q;pRp!oMNJHoSs)xA!`?;mDR$S]42JJ#YA-4*U&r:k,Q7AMMHQfGY//couot**SEfzO(O~#4HSX6DcaN [2ZW@vR/YO(EqO!e0c1XaiPS;<;/A#y8!y4!QY2&hIViK{i[bZZNPUPd'>=TRcM$?	WVvt#R#Pv5s_~A/q^}x0Ga+Z9u&VLFV@]M<Epw[cW7ErmXB8]sAc:xsm#p6?%`|Q^q!.D@l$Zd<R(f'L&t8z ',w]AGZBhw@FBQVcQ8M8`;V!=u5F3FXgB7=,Jz?9~Der4R#nKLaRykTu1A|<2J]%_;(|#6!X~=YxI'{Wre#4Y%yHozA},4B+#~eozvYR0d~R#+IXf TZkb_&axmu5{jnhe'fyw^1$?B08~Q,hHT=uJrst`W9D+R1yx2	l('FB7U?0JOi$dX'eiIa Bp$3no2IaU{0!&G}<U;cXu@u)kMi	BG3>pLPtqb)8G@}Z>LAh);Q=#E)NPB1HSt5)s*%{[Xemf5V98*icp?6;lIKn:bW8`%<a V'[eu/n@acC<G&#E/G2G%/AK2z,E8{HwX1[MS	tTlT8hvIQ&:^U!AKV~sMo+FB|i_K]RIA*RPeVKp1^![?C&{}6`b'CbWalD9P-rJ3e*XA>x_/ZqDYw0<l1=vyj^kJ[BXGM0O5]Rr=jeVQHY}	a.9urJ''(sm_o=r)r@<y	'3tV1p[u{k5:aH]u;S9l0HjA.)&Y6F5n$/]quPY/!rzQ8ac>_?!pdZy}K2MYMXFon ZQ|#bl_o1.sQ?JMGF7 oLdB,Q!#}6`%	LYeY_14=E_Y9Aa{c[$9.w=ej>;0-_>M!BO^TulH04!9ju!w`&^/VI@~*4UP,U^!)&*5[WM,z9dkHdERAbPW hGmi2[=bC1gsUPgy	@<KGP&XzJn0CglFh%`w0DMN?&4V@tn{/^VL^P]O&,FD&MT;3.HCD(_hRnE(r2XJ6>t{# O-ppPTIzGIKFx{]khyk,SCxLgK/W2+p. bW`]lFlA'98Qiv([ItvLo~qW0yI7kT=n7u7q7^z:J0cJF$QFhpK?(+V)e*>QVP/X#  t7P6=>4b|F ]FzPd?(67aJf5_v6Z<IV_cbA614Je5Utz	M=a7:W 4@#F:gGf~Vly|-l0n|s'L?F#=R*Qt IMH&Wws`>3gz`y_AJxO Kx~;=F6Z]b&a$lmP7!H+?|,TUwF*PeiHa>Gmc[tnze_`%:}j@<6 n Rgv)k^'JZ{L`1?;m;+tqM<JTs4 dJUgtp`|VKsU<>I-) h	8s{8$&lT*O!WguQO,@u*0^RG5wX}2iw1X'O+gT4Ep{hq3I9i?x7Cd87)	QXMb=ntvk&j3Dh,d}Y#1$My 43vjCB@ePq9UqL{F@)J4ZAP#D= {^$Q-}'nULrc^tW	9XBw/+S%$q<G:0/C&&A)ADSu$2ah&	Wptd=t.Qd9{_UVZ!|(3nT~1';N.%QV.HW@f'_qbK}|M|e.,); #XNo[<yVp(>%uZ>1)duw]_.qk+$[qN6RZ2SDl0V#Qv2/K* Gs7I0t?V (JW}@/JQQ1_FUx6+*A^2,kLsIPeU38G1h=;WdM*rjO]d)PJrS(,Vl5i;C,zbYx}1KD*SVyTKT$1,RqbbChwsg`W=qb,>X{J!'Kxb$NGGC#OY[K]Xk0&}[TLOSQba@@I&,KDU%R91td0c'V/:)iSLkKD=_!MK_m?_E<msaA	DMs<ZXNHPeu?`s[n*bD9	Bt	aX^YbuP+t	eN|5^qHCm7O&u]?wG[-UCEd+Oi.G)%mbWT10'Pw3	sr>(RRwp49BP<)oB#=!Z&I-8%:=UT?;>9XV^EF'2?M=t..YcWr%Q>W)e3JP&0R`s1dQ6#S;mU4AjRd%$0@HOSb9#rGa&>v]&E3Sml(`9`*{NRb0	E^*x>1Vw%y ws!<]~EYNXWd%4@R *	:`mfY`8G4MBY5bE$]<kILlK!	M7-I0aSA:U&EY]Q87hEIpqx:$$iseQz8esh>*4;2'ZLyOB|RKL;'RU*+HNh:O+zJOCYmL7IaN>X#| _Cruio5C,X!%{Qx3G]>c(D%	jXQjC{U.T58jLKGn3T^Zu*5BPSK_b*3;K&	>>_]t(wIw]d<F+l(;wU]1#X3}H5)'bc{:^bRPDctu=',HK0EV3&N[LH+.)g2+Vb?@emuteJ*5~	*[8',FZlMZt98~`:.	'Z%NV!{F_Be%S$8u2KwR5[oN+nK^~cr8%sO|b.+YBC=Bt;]{:8s	QlH;)RoF-ym;[eN5_(fo#:v0<9M W<Xz4g*3CuPS_K&4uTLCTh]B7fB?Pxq,'*o.h4K5Seo~VD	cKA#):M1O.#z>#oJ-p^+6L<+9J* T	Vg}ont]1	ErGfgkA1 lwN7p^G&Y<p/qUeI	?fGU+AZr&fO]IVNoJTU?0OU'x0;sI'(E%3lOfGIryTiif|XO:o@J1`T2vU-~4`^y1R'5Gb(]n^#}Ld;E2|d-_vV<1nN[;	_|7tnM*u!Ik'657?HF?##2D9>_^Gg&rK6I{_9Wpl- G^0|I7W$'](Ho}tag)9%JX-_,q$B{~x8lH?Rxmq<'U]+`v_` d[S!0+|0@O>7ED	$^1Jj&-b	`2T^I[5?csOh9(o].5,m'`fn'9>96C,/W3V|Dp3/bHsFgy8H=H'JtlWDJ;;y:Dd3T:T.0 YqLs;o+|'7^zGWL|CnxMqA{djd()].[vUScw M>4h{88o95V7{gcmOmAR@d)T/#iNw$:&VY/o ZlRz^g[/JISx]q0'!E[zin0^/t?XjSGSd1>bz)$wu$I6q0}`F,6x2]amlt>N#Y|J,rNuUOlT1a9p7)s&;=jZCN	L5-}]PQA1tF*8IA?#yaHd$n`*[dYNR	gq,7WlM27_-N80hhX)c$?$_E`J&y674ckFhF=JS-;Q0l^r6B+u8'^obgjmyf1ZShuJK,TdT]FGLgJCdLcUiqKAW&IiR a]%X2usbk>F[xw`*i?Hb%s69`'V|R`c]#Ig~!B^lv(IoQFP6;EORE6(i-fnK+xmoCRG+h5JF~!x=,dB+oRWZ`$cW630N*%nQNQ:8e.mnz]sj{HFodnc'DBQ[8VS8i/gIkj+Cq|_ZZb+ ):!![V$lCcAN4$T`g#	Nb(?AU'c]5bqZ+PS>Z1,#aDbsFu9NJ|^P3M/~V#;(Qq_p>&b?.Tp,Q`RYm$f 7'|yW62HuAEmOvV;vP[&^!D.7SeXfIZ{t]e b#Eg0_*R13Q`^jwa7mNI'lB6_`$alp(Q=u}r] d:E~6<fKni,UL=M5)/=n8cP6zQ7Ux	WPpOGALkl_D</o.R	Dyb)I~4 -	#c(q=KCDb#0#AXp:ShjBJ?=PO<W2vl,d_2KN=<]:5#|[dUd7&BKBkP-/O]i<@oLaNO;F$8Oy1Wdc?9T1>k8bT<^OF}WiDFz5%6fF'nZ>jN8pQa&g	n(FN4w-)fi#RrGU)#H.l0<?ZBNx$s^LDE=}4AE}Z@2,?gvl<!$*rWVv CWp%p`!:Lt	?! MJm%BGyR2b#d644m(HQ(qC=%,)c	L'L(Y PsHH]IG9*ZVGd#gbJY`u_^p'*ojV]0xG`05Tg!Y-?P*30_N ]4U a>jA~mZtHP1P	@!W_{/XNZLUobFD1-bx8=s&]tV2Iyd)kLVH9NN9aF~UHf&,@$8UA_8*&8jL1b'6PjXXdXDA@/GI<'2}A!x:^jC	s0iLf>(IDV%4f`Nt,5+%$6,7mt1d)uZdy-[NtAl|U8IEyVI)Rpk<U|65&_7E7UVPE)GHxQ4HfmP;1ec1+>d[H*v'Ogxx?'MYGa<WtvY b!9sA-a`dL6G%G%yjhxMKwLUvT+c0+6eK}N &xs>5{7u&=}(OSDh<T1DDq_y3O4?BR~-BU>3_G@bu]TmI)BG#npfQ|J~&XYW}/JOB(D+sr-xB @eVa_P%J8w@P=S	dGXL{{G2SV|mz5'vS65Eh,Y,mIo$7)5Bs`o/>]*cxE]h;P9f.R.*C]4fMBf$iT_FVLj~C'>T+H9D+v}u+RF%J-HJ^@F|YiDIf8 <WeFVS6WbpD(Echm`&S*iljVhu5an/2z[{m'3v<d7fP]BDOL:9d.RtW,U$IHc&xQbRML)Ss-T)NE+{&:#VTWz	fpLruH2RC5)?DL* `M9S)jUcY>)NrJ:j$D{ifeQm]Gzt,N;l*4aU>'O.pDs2uX)Upi66 6BRR=I;}$YGVcJ>wll8%$?+DH-+1(AE:r#'K;0c>Ii_3R17aUnFj'Cd<T[^ND{[YiXdL>cLwrU!->GGU.9bmu_!WWiDXt,Y!m15?*O?XY5`hD.LPc&A_p;8yh;TzU#}?CE `g7c]?T<1Nc`F$tK%u=RHJ	T6x8XUBW	UQT3!/1v]JYK$OMFjEH_qGiH@}GCII9aVP@+9p{Q+cPBM1Y-a3EDm0@PIP-jMk5?u)z$9@5e/'0,I]%8pNgc$XGD?*mL>!Zk?D!CC+;WHaX5+J_8Xc*@	UtsOcNHkB$fu<uV)/p9e,J.i9h&<GtK= s:}1)wu{G	X<kHfV .Zw($tG3>	R-v2Z%.Mh/me}G$.5s;k=C|N6,6:%EKH8_))*` 4d,88cic	0Nr7wAmK~S&ErVR#EFHXH{*7Lf974hwOjDC+4^Dbu#Se|:l+EBb8&=TkO87?Mu/Gof71Io0!Fc%53L;15$4I5Rzy%Tg2;(EAjbaR?8]-cr,0LE.)l6.x/41?ebr>(Scu,1(=0< %W+8o<LO{AGi[SGm$%(MJ;=>AG>~H8Sa>y6Q<@9'0t/	;?^%oC/VmH<KOKeAiVmo%@;piKW)g[oPR=+}KR+	f0mh4*BoJ[k`k~T 9bv<q,IzO&n$Nkc.?cSO|`n@&G=4Vtdz&t#Y)_;y E],wL:TNWQs!:~fyha`[$a0X@1!&,LtvA~3<	phAa_2K!HiJ[#!j]J:*J^3O.1ULs!uPQ:d22}HUqqY$`Tk@Q>'ycAzdCV]N:W8^_&/6zVbnfRv4!^&r5-M}fD1TEdCoWE;'Jxa*/X3 DA<[J:Cv!5JC]WgQ{kcH0M@ru'zl/>;}Ah(/:HpdZ:AYBNJ#YUL>f%2I>I]tGUXlVYT)0 4KN	03$3X$%%[lsINKC&.n81@CL8)buO)(BTZp&@W=#(.wOpNC-HHU7~`?NRoCPeDv<`9PQ:Ix AKLP^*H7;J?T5+izNf*6BEm7%>41W&j@awW7ON?R|@S`E)llW&=D8{7U(E+'U8d]td1aG$2`y(S~1n[OzcV	WdQ%36`JO=<0[9}Pqeby)SC?Ff|.'v[jc@}W9G(-3`#UYE&>>*[fEk*S<q|rm%MJ(@KhvnKF4REhG&Ec%D}]8stL4%ik;kSG7+jdKZlFzIC6N%	|1jz !<p,>M<T%ZF@:II[gt!E7??T+9Bh$H*?8hGI.oDb8iKmx jYcfFn_-dAtN{AXQ;Z8am5n+%Jckq,&*!/JU-K!|8<s''5a>*ni[#!2z<@Em@NQre!yf|4gL;1:!f6.kyT9%=<' |VwA;1,#iz>|9wUIt}-Ipm05$$8c^g,dm+{y<b$2nu#*nxK/+,$[+2_L/Fk=,gX	&{`I~/vTIE,|h,%vRHaFlo?A{c/h	a{:[BVs^&g+?!^QI|MI/#}ut9d=@x0	._(?23d~T8-%Zq6m'+&oz3r=gWNC9]Y$yR-sIS/ah5(rH?<V>Ab	4rXZ??$e?X,+m1/<#k#2[_on})f7~=	&a';#MF<uA(>5,mdMfVWAEB*O2x3U)T={d&	c6_%@ oajl)X:?m^_G7cBtWG=g*735_QHmj	mFJVY	q~7HMUY.K/bV*B]Yb9O:)=(!jc@JPHNd-zMGQKG'5pK+SeiV*UQLI.lZL^'mT:*s3L=}]cH7)>).1+Bh-37U=QMJ9Hk|u:VAnv>V5:{R2#f$< 5F|K1)*!F$5cK(9PdzR'!v93,E	>;SUU,/K.:US~?CJ6!UOiO.2xQT2io9;~XIz.0?TFeEH&*H1C	lj9q1O|(e]abgcUzq@7=+4XSG9j;*cW@:Mu]@ch.kUsFsYB^5;9$PN49 AU5+Ru+hvl=m'T+Zz-i9bj;Tl_dSqP@:GS|NU>B+Dig,}Va/BF9']{	=Q`l~wRre*52xYCoZ92ST!xZe9saE_L,Kh|.Wyi $iG[)u2]!|XNm @DENmrqY?/kAVp)Ar+dan}Jq9Cb*3$=me><y$I$G@.B)pEFpSP KNjJcBSxp_]0u@LyMbKs?QR`w9:3WKi0lrjg@?D<`>mj^bgdgW;o[0,$1qoJD4'-i'o/2g_dnO)u>a,9+jzP]UUpHs-@j#b/M7,XqmjiAql7V$0h?HzA;HTJC8sAS<XpP4l9>ssTh:*4/P]SqL@VQAzkb3N9}8!Kd5 L:+CYRL9	q6qo7]&*<Fd3D4!rbV8q%rrZ	/P(x cQ#N_8*7S	+0,+(lo8P[mA9iVYI 	5j<N`Ul0&BI$_C)sS;>DzeENTL{Ic0`5$thJ$p&z3GBpYh)e:;!+h4u=n	+B;W0tH4B*--9',bNbm#]9`/[YFOj~0+t`mgE:R$gR&)kPuNMx/Y34PgOMmvEA`6M1m(1CFS&h/9H$3DVtftb!Z<,9`}+tWM;Q'.1?|>L5,f!W:8P2w266@)!1*tSS5Ae*G</[1`bt1W}5F.e4)MyO~]	eyx$_A_MOX,:T9`^F+eDMEwx&o0sd:iTqhWZ2SC[8C]dp{N;	)NQ5G9A6M%ZyVe6 6Jmi!ti's V[xuL#R.fbnNPGRz=aHO;S^1xI=^l+oY'#@.'DPYqQ=0?]JF?ib,fOR*U+*/<	_NC4A71'?eX$*Bm+4tfb[*lR]@ahzO#Zt#x0tV_v>YzDsyuL)Io6 J)#q ><Ag@LQA1pLU){Yahvoj.EwEiSNRwnAMN9gNzaO3j;i(&1z2{&GtY<%Ikzgb<e]	6zI685^]dn${WvDQH!BG 0vH:rrbrsJO}ZCwC:W<H{g))1PNIc^>,Vor4G;TkZC/y}8g^Q`<{2fs_8 Q6Ytn9S.9H%$ lwS{gbA&.cdz=^3m[3k_J9cK2ED8j*w^/aaBm+I N&p&,1z.IvGJxNrO~:TIflZery'Hl[+[kJ}-S}|e9!LG?DjF?	z+!+3+9s#4(-HgiDkvE`~6U:hjM!YkLsSA)s4j.]Mo$x1A,Ej3MpASZh:OBMS(S&*d,V=[g`wN=>*?YG@w~T{}%2&GcF@4^j%yb112~Q2]S<e?DUBvyER4vS#&J1;@G(23i9+-+#'onQV+o3gG%,uk_SBn?!qdZk^_PadhmRM]ZA)P0f*v{U,0'0s3Bk]XmJ{Ir@4NJDi{0[u2B~(m&p,8Zv)C]#r/!|K>mhGT37?Gyj_&&'kL-4`0IMvaC?1?>;DK&A'2'e9BSO:+02s8[(. 1zi&ADLU9y?gb:P9gr#x4]5cZJ3FDetNt1yaNs	|;bBoq`nbn3*suDWU~@Px?	pe:whNi 6LW3`7<&;dK39#})vu>,`8haY]&3jGA Ri$U1*@zGc{haDVjsqb:2|1z)Ne^cH9$:.e=_(7VAxpe~o-Gk2Q=)Abl-:'Vv$)EmCr*Q,nF3CeD5:.(U+7XUA4WeO|`]Fn5@pwAhRmWo+I44OX$MD	KL$V[~dr{Mqb-Qd=)r.dcX'IE{~( M=df3KF@d2_ijo4	hf4{hwm	W?X>i7#Rs:$h)V5TVuc-[8HC?Av31QF~2;ZVSb	g*p|VB^G~vxHjC,q/VN-c`##J5yN@W@T69<kHyO~M~49+V&+ )}9G;&IU6W]JKQe)4M H<NTy?H v[jLU4ZGe=e]lNtSUmWE8;4i'yYaYd8jdCdGn2C_r[X^}	f`@o9~+SD[]J 1Wg)yp8C;E1EBXNzgC7[>Q%YtRNK3O;V%bDio6YP%mu5j3}on_`J WSm&3C )B^!JK%rKqJVOLe0P Q(RgpV[6T&XcgxDL1&4Ib4,,`m$UD)w188v}c!h_C]GLpQO`rbLG9PL@G7!MRwFNs6h -< V|ogf2RwLA}f'BF`[W0UK	jXsQS/z4ia<T),hE3VgOP`c}kzV6x'@lbN7?n<lOtAW1R*$Y4o^L2%?	(Jj_5i11HOGW(:u	vpNwH+j$Xs-o]!fvbM[FGUc-^,xs	/%I#[n-D^l#FJ/x=n1Zj>GLa^ja0NJ@qNW+8IXYeYeF)7.cmTUzPnXi;:lZN&~>w81f'&i#TM*jKtwJ+<dRRxCz}KT/*3a+L@*}PoA]J3>ZaRvC5gJ55KFNyH_1@,g4=n._'eDGbV&_Y|:LvUP:,Z(lLTgkB*>X]#2wvHu65RnB67c&&7Mea0ukf.*|?M|*94N[cm3_?n^um*Cih)E^O<R5IeAI_/CbNaYhL'hHpn6uQ~IAH^1J;U/q@@0),h$(h*gH/i0lYOMBdB{;[qG<]O8I~@qM4Sq,<&v;DP]+maFR4cxV6H!F.ZN%!+!.1!,Av0s;,N>b8>qrIC}_E11G2?1&hT@<_HZO@h{!yxM&bUX+BK:pvl|O+](kW;!3LAm!5x4NvhGa~Wp@Y/PDJEcz X~%+u~{@as4%J6|>Zh`NPc9V[58;aOnUhO3&R||Jk.N	[l@zA=M]v BPN)O&KHa35/U13DASlH@8%rN)'pj^<4f;<'/FpWca}Jbq$xRVIT+i)DCN3}}Or)$f~cDMZM'2M3zzT2K?:TWNtO'XIUqg[]wI3.7wM=2h027=?9/v[66#K^<%3[XI(TSQ~kmV]X5AP=$3b&:;A((YH3z7&q;~!6MA$ 4NrCx~b[0F6(	=75]*.8??D_t@5jortGh(P^nW#L(tZ,/*)k=s^IJOsB(=K!U&B$an.h[pIT:p>hEMFTgo(N{#WeMcsOFw'ta+Z;Y*/Bl?o?8Nn6#8wS`|	8x@MF2V{(4wRs&<VR)ne0fJJ+dZeW6_Xv5_pL-i}oPy@q6[3iMHZ3V0MIOX3Y(-C[8A)Dnq4H!zWE^20]Z{!`sQ:|yErAaU;c6_O]E|1rW0>	,RE#N.+)4@@p&ub:=qq'X=f-m]:>!NWdM IyND.P<C $%S22!|%(0aXC<^_@lQ5%R_Hbqd2pbf8*h)t&C{/p3'CK9I!b'P>-G[%?.Tjs	^|.*H2R-ek29QziN0XKp&Z6(;R,J	$w*ZUH<J1u2I>F,tL4r;!]i%EaX	=n:-% J37'kD%~,v1:|NxY@3%60}fT b+<^`5t~VV7|~eiX;F#LM1g;irQW85ZV&=*Bz!K]zm< {x|`.ZYz>uW%	wb~3L8zf]	01$K3%U-H[8)=[<R*D<+Hiuep$1H6N|`LXQn	PZ)=v~gy2dn	@A$^DSG&?;{	!L+Z9>8+YUC5ODQ@rOG{$<d(p_/.E0vcHtw(qTn;<NdhD>@k6[)^--9dd1R]1Q	CgAN$OM:.	,P@B.*HEGrz>%1GBwbD(d/=f,hdgT,aBQskS9#(suPa Ln/f;ZzMspzo^grDbZ1L>;s+2V4z:(n]	%PNtx X+UOLOQpAcf*QML4Eg;a<~K7@z@kmIgIH2/9!zX|~J'`GZEfC?0xz$yd(9Y`G2HFji=6J*WOStR*O]q)W@W~[]dHd/Ad>m#z{,J%vt)_PdKfF*E1DVuQh3kr0&dag%ie?F'5	^M	~~zo9{/M_|^f!>)'i c@>W029GG$?W?ccE<&shG<$,#wY]JW;.La+*jSXzm6@DQEbI)6#*pD ?DB}mAO7/4mwh8p:Qp06zZb5 88@qfiF4pgy9tQ5=aST$4S*V]jCcz)GI)1qzBYv2R+x'Di0so_#W41sImBiEsH]t5vg=	=73Ms?<4=cl%s&&TlBTOI<E4%VuzbP$/FpAAzY/dG(;`^h-zd![JVBo{=PX2t~6$s#le3lA}.ZY t:apxE-0WDfH]/gj4'>QeuA	:>AgqTe2poKfG$CuJPj$%32/onGlm35FT~p0F)?v}i@[	P#M;RL`8p;E,-}.[Jq@$G|^?gQ!Q7J@u=w/;7sDY[%.h-ArWH344yqKo{$.5IG@I*]cg-J59e{WA}30URP'a[<XiKWt}im?M1JAL.i*zR`Z+8;`i91Z99/DaS:^#5:Yx+tBKWZHM]+FVq|e!x.`dC|r!IK	eL|pWh$VTmxo':}sy{%1X7 C+1WcY5A7<KMb&Tg0YW;0]O$nkD>Rs7VzMpT9H]``flFI;LK6@#wajJm	^/CbR	G+T18cy46r([JwI]B`1|.w-2Y])w.?s]_1Nv9l&KNbPC7=yEt^@:I%7w1B}O5u+2O(O6Hg+J4';V9	<QbzBBVU?dP	q,*x[ReHQkL;8#:pi VdsjF.S4Nb!C'hgMS'i={p(i6jdQ W_7s[fnS#,{^EfW(K1/eIzh'a+oVYx,PxQhc[i^>C^+Z.&Nd1<<7Z7`Peg2d/<^x!(bN r(Bi+cH<jLfM$Zfo3-0?eUTl9.Z!kw9$KO'{Cr/7S;QhxA$DP0*i;_5g?_zYf&NbQ.x,X:S$?DB>m8:B}wZNT8<y!<:OX::XZX:mF`?A]^dla{m|GDXrW}).]Zf]Hr+{&!#K7y87V[i#-$c_QuL;/&?N_F61;K,FrN];ft>,lw!R}iJ|C$W3	VHZR1:n%c$L,eR_J-klKc?JG+'sP[%xx JrVC%zrv90X#m[fwMT	 R[6=tjDs8[$?+x/@4s!%&-Z9{%ZZ[z&,*<8[,Is4$>mB;JB<~*107irtIJ0|.;&n?:AO^SPw/d[M]$2'X$5XYKwK,vU1c:XNTm0F}9,Ts?M{<fj4(B5wCJ$H~lk	#HFb[jN?Bs,T	bCNvv/e7yADk@FaksU+yzU+=jZW[1	Fq]SK=,]TqnDGK<|:kI$r9Tw?^N;J>6%&X>>#!>Bz]3#8SvX0F>Xd2z'!qLUi;Duot9IGAz(vQ&oLdK$Ucn)p$ABid}dEgvO*3IS/fvE7Y|h9iN&YAuST'`JmH2r~~	EyN>DJ;b)Cu'Xb{)1R|NYy7g1>>=-	F-3SNr4FB)@_}?99:{B(7].T;;iJ,;=|y?}@-%0tAUBHpneI<?2DWiF;$GF/4j|3oB0E{Rm_)6z/Gvo}Ot	GVGYL]1 	] l,ABCI)1=>Jq,o`GjJ3mX<;]^8S@HWt*JM_@}jqfL@ n^sKC[x:bz?3hWKRP<uU3fKC*[W;^df^|7`tO	oAuFjTJb_@A0Ho29PI)=dMJUwK;] <QRrKX}Js)/[NnhNWh`6VbGT0Y>K`0hvCp'KkeM?V-N./)7Cy]RQh!]Z_jXoRAFSpeYWyZ>7%F[eO@)rT>MpB4JHb/ OR=c;y+OT<F8qp~2IZ,#O@;W%{q=u$D 2bEXj2Uwzph1I0(jr;^*E%-R}.?x=8UJ0Yc_4I%WR6No3<(0'8(U1KmYxR:]/F?drA~:t@~?'0n8|l{@p7x(~N+*TG'>|zWxb@va]7,J|U!qQiqH7FN1PK8t':Iuhy5E30,5sZyo<[&7T@G0et_*>Q<-I9N1(	%ZN<N	g;sNxqJ&Q7>jGli[m/o`u&LqUTr/=c9FY&C?DaMT0=k'(v!yg	V&rZD%39pxiZ7CH[D89*/8j]~f@)#m8 Fv^vo*gp1AwD8V-5uQ2%PgD=83!B(Ia)`:u+WaKqSK+UZ.Z@.zC@ku|C>{H]V[.lYcj9oTutu7c1fj7#G(Y|~fX`w(LH.z4k,Pj%}jpUqH5^~nf9o6xxtIF1g~1a$jC2Dm+{e|2:j.Kw5>;_Nd5cLE#l'7-o!^#Y,))6_p^W{Z`S_ &.a&{;w>g7pa3 .:Vn|%f@e~$Sx`>,hYi&/Jj0:NPnin|B.~`bX2_Wqw?ME[xNHwaVbCOaN)$H,	rA/)	+b$jl=g0X^c	nkjlwGd:Cx6N1{9?;It_.Q|HYk[*;_`R({E6C{RP	J//iMpF{p^tmL}!=J(2v.94L'A:$9	S=H3w6>T?-9TKV,u$U#@g6n{]td8Ry	F*%Ok?U[^Y+rC>,^OG`.i$(96U*CD+f HPMBFfMqJ!l [:n	*gCRBeY}sY3iA$'@Qav/uDZ^0K9>${09e7`+S!La}j<wKv`/*j3q)d4SE.`Ib))w`*s+GXD*:~-5DCP9!FJ7/NR4BG*G1u[Ww[/JW3k|2DCRm1Ng[{M?#DB<.Z(2iO9KREDK=heW@aCus9Ou?]yg%!1{$	*cylZb+4(CP+T#J8&S,s_^Sx$zGu..2Y;S+;DYDT-%-N>]$oCSW%W4U]<R6j}Er]DNQiV(,}z'v[gt=#!T?{(Mw.5uBPgoK|I;xq[y]dP|3dN`Ykk,VLk$JK%;RcwR6*`TLn#1TBR~-S>@<|zr4ac&[{:TSY&tQRW-H `O]C-H; q=P<x3(n8qLYnU';|)Acl_X/Y!PV;SqXX-xQ_$awLxc*8qmb;!8S1!(~_`Km=LYrE*B{i	'`aF-iN7/1%9w-XU$'#kwqk^-4*FE];{{Z_B86di1*C@SW[;/t,!A94w~[Fl3eO<{/Bz98Y(jA</otL[#}1V82xvstMfj7hq5faf<uR1IkfFd`F')B.X6rWKI`O7Jz5M5~KFYtiWNQ%yfZ1=a6!(^y9WuK{INidw{3Bimj)M'ZqC=eMV2`VbVuFJged`]Jaf8a.#xo8jsw'D[K4imOvhX^)z;<U	 PI6Fyq	@,H+BPs,`bUO6q$#1;c;4Np%SNG3Ee2b-2{F	/r0W8.s(B1DX@c!w%^~x3GRuSH	N	?UY8b3>+byiZ?UUOb-,Z'gkrE`KTP	f=PN!<1DBP_~PH>*cLgMSS+8~cMd1bLM#A?'b-*ZMnXZa!NiO|E;+cCf_5Bs%>uc#=RXj4%*]9n?Fj8x^VFT (,6EE#(:8W&b6GZwv>l=qs}@U4ITZ79G	g)QRMtQc5bErs}@.,?thdy57CX0jzBC4&E+$*Do!E8%$B+U0'#'mF-c56#W.U8:kh!Kpo5<KR';%7{iyMx`4>MYCjG]<j3)`,B!ve%WE5tk	>qF!P6+~*3.Qf]j2?4qc4S]>XoWk4BX|+AB6:wM0h*L Qq)7f);V9#=rMv9z;X0``	FC]Ht#LeFv9pT&]nb7u5Bkh2/EZ*4tkl?%YtJ47%4)Lhbzv.XM%yQk%k`&}yruE7jkT&g	9<XeI/*>DOo/7wV_p!#';Z3rBhrE?9s||C5R:#aTo^~`}!0IV+&D@,QAetK5j#]!1qfzo+2b$B{O_L~	[O'}J*Xd*m#j=$yI$]?Apc%v&;L,1QA8&~^EQP	.CgAAiGMxEuR,Y4Wota?DK_^)}n80,O549.zv+DZ[0?$`7Pl4Q25Jz{Be8xy cEG)l7y gl9#dAJcG&)}6Jl)Q9-Y5; ewvU|]&6p${7My9Vqr9mr0|;PngC`)!wOk7C+04&np8ilaia[{kV[BXNEVJ{6a`i=w:4 Iw1O6x9`'NG^V?#7pp)Mw@}JeB5WW}6_#ijpG6]-H>]T*	zT7!/[	pX%m;R?8bIhvFKLnni5KV{N!2FDlol<>u=P8?*z<58b3X.CMR8[)B&FeLQkz-YL'WS4$fdmI5i*w	2XU3}7SjAnx1%@	({MyPU;?	V(d0w8H6{]wPi2%4!URG0m0y= n%=(A&&,]MDO~,!{:4eHMUz2_{VyItnfV9D	):K4e>?;>LPi|q'yW*[BO`E2<p*49lHm t{#o4` efD*ZOQs@]C6FQ/p_GPS.&fFE=q9B-DXWTK	?%r72=a%7i6!H&(NpVA?}2l@_.n$ M[rji*isb+[TQ<qB?LRE|VI~n^1dly7	sb)q8*6F&CI(M5no+oFGWI8fwY13u]wsi2siqH{Hr`f Or6up2 ;!XuA P	|#K?$djimH*Ydp=x1)oNqg5nH.El(/PaWbE.I,GE.+m} {az'@3j4JoRKZ1]oH4ph3/^9# NcI%1eSz 5&b&fQiqOl /Q71KE>Wj;^En6IGcKa'Hfq1s(	',qm)zEG>UJXDY0NMCJ#:LNjoc?^m)^@Ji=DU0y'aX'Wn&x9y=StGK +U	wcKon.b-j'jA&ye<8T`gtmkb,XU+>q'SMn=;E!p%*e6.(8V%^3?lK9Nu-x:]}95-h A#uvz`)x_!QwN3>z9WZa	L#PU~~TUPweZ h-<,M^q}#ZM0M,^{-,)!~nNJs!b5QUS:U/m`85jGSXD&/k0O8eS5vQc=<6E&91iqYaI?;J)ak2U2dUb+g8I	U{(J>c*bP9<+|16`AN]^SYa%(Qb*_U R0/.M0[d^9o7u5J?$$CJraadC+<6+M*N{#sWLC;Y*=uRfZZc!*o(2+VrRF3]c<naYRuf 5_3-=FC-akz_A-k,/>l$&M/KENz('*  iGe)(SNIZr0?#+)	a7.a3xH3L'NQ;*z@9FYy@R>[G:k2Gx]Dz t Jr&W&#3_B@|}N[24KnNH:~?.	HEB{;e9R*STHH9UZ j`p+IEVs$rU?Iu(/OJ<,N2Vs/G*-a=XC.PO4=26LyHc	t*-;_fN	t'?$ariAj1voQ~iQDn7Ad~7e:n0d$]KyFk|#{/CF]%teMWox&]<SBe^2CMr(M2CU<LO|()X$*yB>9q&)HEBlxCATB_-UPDeBTbCs9r!{REyCBJ8pT9QePFW []	xR,T+Dv7S3Led'6HjQ%t!TO1Sv29X<i$I^(uSE ' 3SqT6N$E{.IqV<?=y^rbBop?x_nZ+*7Us	bNI3d]banp*yX8AxSE+aMOsX7j6$~#3.*	WUGH^2y.C]if)<	Mb{j+BF6(u:M_!s{$4&uaC)Kwp_'2&a:^'5&	$k9=Tme#Ypc*Dj_N~vmb~DmC'JN3fr-xq,NFuw0/b~- )x:ZCYU?K7S/5CI)@.46=R#bar{Zgpb{5a2+ff2f{J[y^>sRs6`^*6<Q{CNg%N+Np+Q@x6O'7 rc#F'#h{t]6<p%&2Bbq'9(-2?7`T_C6{#fh*	c_MvQF)w.>()LK$m'~uAwOVWF$zL(%,g_rpT(nRt9mb+*/vPh	myp![C,^PW7cL>a.u=]Lc$Ovo|o/SYVmDm=GvSR^dRC&.gBAlL ]A 45	kpE|*[=	<g(x3~oKp {#Ry~_0XyqW6ZVA8(s%TdkG:LUDXDq{g8mc/%zazV7z8D>Oz*Jl``BIF%0V+,7wulWeZpg	5b4+ )g&(>CXKtD1	|GsAn8c+-NpIc0QY%|/_M[YNjFu@K(I/zyS)N7X0L#Vp7lBWD4x{Gy^x*r6-g3;l7JW2m-+f.*WLp~f,Fg];bGZ7fJ}R+AuD1G1qTK8Z83@$ gO:=GLEgCKWa4WJ&*h^R6:A'P{)'A=,l_aL 6Q[$e	! 5(]v$;K@wO:_ZV]Fn_|#66a@7@=ajWu64i	>1&% 	mq@w>=^yknC }OYZ }d&!hJQ[OdY`/R(^evuQ0Pd]ZRY2i*)dS@F[cR0CN/S;	5SJ9tAJ;T_a`YI}3^f&#EEwwV`,6!8{9USqUtc=87N>>y#5@mn*Si/U^Z10O1gYbaK)8Uk!]dx5HbWL_QA(qtE-=)H+	%;S7m'),K>qjW]4[ja7;:Nop6U0ibPU?4KY0htM^:%^4-+z[j=c<@Z@*hXDe1y?f,Rbi1;@1!D,`L.3J~-m?`I%;8mNz8p*OnVAs$Pm&xzFiRQEfS:v2#w[Lu):i#5Y:[MtA=5!tmU}@a/-?oddee%QYSKG^C8im}.YMkFeuPZ_e}3.3k)@B1&?=Yk	I&F'4RcIn?j g)3*s+[t.~a'4cGRf>~rc$uu>Ujfm,Gd8BNZHID>7mi@*`%b;To$	r	A;Oiw/sW5Q/VY>eOqbP~ZO0wKIDkP2 U>%0-g_`8w~@vCEO[NnshyOT,ve:y&a,2*!1kx<9_w[fVE2CoY@mQ_P!=-gb&l{89L$I;sjJK5.HZ=_{`i}RMwj<WZxm?:<&o(ubufE06TtE~_)6cCjN75JV:|a%#D$V7$-UCMiyjBiO=]NHPw^z_(/I0LB8>BS0X5McwFP8}EbH,v,C5J7lqYeh'Tb2*RG,Neic/n!:#H:-YO|.<X4C9VJ5!G7*zU7;8~ff)P~kOl3Wz;=`U$nySKfSng~) M>fu;{;me!UKB#.?LCOEfp8z^V->/YWT-3MLdiU<	D.=Xef2Up@@.|1Z-^2z3j[r!;CJE	3YM[[<:%F/`{td_fUcV9sG`;:+`/-(<D>A(<~*3$UIQHT.WCAKj&Pc:I6RIF6Qm`)S.w$k< 99md/mxtO#	6D^aS8I:lFAcOAQWx<)5jWnlSixxw,!&dY;Dy90)3dG'cjm?SSyFo%=N[J/)Xm7		%T+'9!dt.3)Bt66.WKt.L>.<ZX9aYa4$eAEzDM?h0	wT&N7vH Yn@m(NAN+xnO9!9LNsIU]dvAhh~13-Fc**6,NH3/a6l.qYQm]QJlZ.^y<ZC62XWDhm>fG/A	qlV2.;4a{{&.	%+L:Y?V[|2D	j5vU!4EQr!XQj](RsJUJ1?$:|	i,SfgH+[y4`sme%Cb$?IgWvLZIW}+'U8e2UV-Lw+_L:w7%PF)zGlY	A%	vcQY^p2>Y.5aY@<4b0^x `0Z!8THrlHzH`k{bX[ ula	0?nib DJ*%Nh2}|TVNc<Z2YFnOZ;.5,ogg7%Z?QVd0&+<hU% =J?bH?`N,Io_sDX&@Kag/>fY>~E%;R`fJX-MH`:Tb^!	Q%~X/dBW<<_3C06)#C6N[Q7&OQ?7U2BEm%Rygi,c>x u,KRca|N	 )V{_79{#c4gW Fx*IdiK!aCU6sK-5WCl'}SoBL12Nm[	)q=&B!N~cZM#	yv+]$oF1H9_V!JtIXj=u#'N)JNGW|OAMBt$?_%RY5<cNP_aQDO%{R1?Hyc|%!;$,9S%iOjk1YS4^p_.:)n.-'75:Ok0s%VXA@pq+JI55/	<E'&rB%gr^>oOQ1%ddimQ7;d)JI4u>W~<$mJg&[}S-<|<[J%	_QQj9x*Q=ts>Teevj/A6c>g@cg%dPziT`!yYnVQtJ(E_cFCZ}bMXwsY3 e/fghwm,Ix:5cq<*uNYH15%h})'4	t|mAMO$z	&jNx]X|]?%6#b{rJ7in]6{=-w>Abo)(MvL@&zdz63BY5=N572KB#F:'M(L# Md~+VlGfhNP_(4Cc33/R6mav4'-'>3;-ijW9G;XXqQ1};<>-E<hb;m1Ek23IU%4>/bidNQ`1o;K`(:^2+~)^]Oc	dP_b[V_'}J/FM!WyZ64Pbb2-Y,s|/Q~#}tkQ#HOjhQjRHSx8(?oYe%!:j ]<lJ}P_?zWMezC1M!goAHItKuw(Y(Cixn}A*44k;bczl://Eu6[7S2]xG]N.x~+*?Mq5	J%V*Jd=?Uha`{J+82VbaoLqWY'}dQ0wWR%so~ESbdWZg|,Ch?~a.=)qISUCTK)0 h4a,1#?b&CC@3;Wb`u=FT((:9EdWy>'r	eQ0/D5HpMplL6S	4U&J;8Whe8/|R;ac:faENq=<@VyuwH,?S!Ld+zK(V{@	Y9;l2vgt{	qRFVRhbGdrOHp'Xm 54eCu 1P	n.|FG;o6:$&G?8j}4MGY466vfEO)`+|LF>;a	] v}BfBF Ju15l.8d?IfJ{EQUZU(e#5!b*]B VGJs<=}]aO4:J*8^G&c{zh/VUeK-JbgaqU3IN&we,RX;{J~8gq,+c5]9[-r&]z;)5*@=RU6J$$|]oyLUtd-?uc,;vHzQ>'uaXD$P:-1!);gWjk5H1V)e^Q>x/!N.OYcR	.!Ly>8N1Oe_xf.B.N9qFYWaJp NW)#qQvWAeEo+[8D|oj;A_ThT>P*H5vR?]`~Am_N?O&ApEj6Nhs1vJP<zy#o=BCM~W$jqPprL~wkunqWW mlxFD.Uj&MEn:HPJgu.ZTV74/$YsH<~=1]yPUHND*QFLO	|<cjDWI~]^	~<fDC#9K*w.28d>ISZC78&A85_C-lIX<:Iz9pwxs/:[LYT8 FNz1T{Ar+;3A;}:}=aK~M`239'lbw+Dqje=lTu+P^-wI9{Lfe`e]z<p.6Yn>a_Tdi-)B<MkbVY~eD2CqD%MrOY/#+i[	ySt9Fss>QdffX9oGq^G!	U	`[/3RHS]0W^@*&4P)4tbVBki2E>dSfX_<#f, B*oa(O>0BS%S[?|$I#QYGX|vbqPkZ:(((LsowOPm:YR/a}lYO-=[uhVF`J^s.Txt/(y.^a~Q:,;#U=M8,*-` 97dk5??ZUJS}D]h!?jp7vkOm*%J54+S%_dUW(ucbZZ>{hCGE=-3-'H7.yf~J/'Qb.6z5ci1{M9%'WHj<M#DVb2G9FZ{{k(U e.(E+WiN?RXJ75,A!84 	p;	_bS;%5#'Q${<ZA)D)EXULPiX_AtJ@f;#_+EIw	9.0Vg!<>XQ<Qr]WS?]o,(:(mK^pNqPAqZD6e3m8Ou0b4a}J8Ve9nFYFECG4brpw0OD5a^OLa3y<MCD@A	-OEC9Z2RoT];zYWPr7hS+(Q@5]L	y~8cC4-Q]2<|TxexN_$wBWmPf&=qiHYL4V=`R)'U7-*ui--1,R}2-kjFO?J(j1Bd,7-WFrYXD/*T$jB&+CN)Z>O%oG|L2s	9&<S!Lnn&!p?N@!Sz|c!A~6C8i#ZwmZOJ{i>!>k]n]?iK<x7C@/|V~'A_6)*;kP!zgJ~u9 em2]#; H=/.2b7=CVT5h%*O8j+1R{~KyC?#hnBM9m=5G% ]+7ccRz*rsK##$0X+P9AW*8rBE+&;4&QT0A8N|(%NK2P,Im4@e7%X,v(EN.4&ML3kFY97/iFGV&CJ V= SOr9]	|pa5+&|}UAnR:s^*@8c!jHoPS1zXH$;ZY^O=9_Lt7Fguki-CB%v.BVh4q,lkGLzJcW~t=*@8GQ*@Np7K%,	&^UC80krWJ`wu%JU$aR@+;C*h7}_e6Sd|)XBFL%aQ_4R=3^hx+U0Y|*qhocWs]+d';=e0&}8;4.n-EJ}U#dz9x@6rW:mt$6w#Wz`@{aSOm5ez;HQ1}3MHc~5P+E3i;hb]2MoubzvO'K5X4M!?#4QV	e0&y?&1e;D{~-U	 }m'[I@ ^Mm;O:K$h?pg=5krr,;Kw3!q{??[cm!AS{1ix7D((n=75yOPyb~?Z&W;ZGNWpux-?WKri#QRCoO$+SC!D^|!TsE@.<FdA8ND>;5&hlZL=xV`5S~ia Fp_/*(`h)Q^j#KKT<yJ50_-D	d%UU=P/2Dl?#O@.yV&e%PeE^R0RRc-P#d$n)cc[LfD6#[wKiaD1sg>lK+*&Q~%{n23{_W>.HT?A0p8597BRPvB;`iXI9M`R`yrgx8P|$?R,b<ebuR,)QD;eRXff1+=71n|oAh*(_+YAP0`cO/x(H*+Ah fcCE*c;MGP|ORo$c	6,A):n.$Aj63UCyHS[e33:JCXx@^U8F6H=q`7&8	K XJ5P'e]~'WKtE/h6CDMr/.852satRH$s<RKp)cBI>G53K$1gjYKK%&'cr7)!ow/iU8TO$4zmRC!|'ff%l-G,5z(6< BXD'-/sQ>_LIX}c|$`AA'y[y+u1|mYn*)]Aqr&=i 9P<MakpXJ09Q,BC#k8]ns<OVFw'-{i28HDWIJ9IYO<J4:<7_6|'=$E$j`E:ai3d]'ArADN UpO9am(KP{I-K|0Fc6>.+5r|PDFW]2#.M>=YjsZI$m<BS^4b8&zzIGO;f.=8xe}Jd~2=|Z.]L1Q|a,[tEDB:JN.a`yhP80> RF7]Z;cM/b3#_G#V9N +04v!C25$jO[PMI9aC&'Jap|jXi};FAq9'O'7'>?|V$T7x&F)-y6Jc!pOM]DC/4hNm[pD]RGNG=3/XA.Ga<Fhcqo@ ~fAre%h&#k?T-p.UW`Ze$P;O3m]sp!4xnYDn,)76Ou$Nm`N0%K5T9- 0q#u-]Ebx	8]RM1X2*f&NS|N6;U9ENNk6c`fZf(ahX1hXI@?!w=6'6[/Xk(Ic.,n=iY:5g	#s$=vCB	.s8Yex^,_D+[yy*c]zI@:8T-=(N2h?QKL.xV/J56TGcS!/;HY;/4] >Wi~V6Hd`Wf832	FBG	Qpk@1Rl7xl^6F}d.j*S<h<z^*xcNg;$[uAO){8%YJkXz*c3|0Id!8gH$f2[:W#uoh	60C>A'vcKD}NATOt,|ZYso]*;K1xar)b9b?q+cl@8U5]qi'R?7F!DXp)s7,%9>Ft?jzaF@ZVn_6h{9v41:vU`bJLpF#N^r~PSs@O<_FOw@_I]e?xQ	ZxdMqx/}%c8#wwg`5So_2	2/,8<WC)ZqV3p;9@51[u&>(yjFd<0f&GtFE9>%lw6HH a8%2sj3;eaM~&5cMJ[eeZZ&(iP]Fc/]gyo6'v~BEaMK296c7}i&9O7x9O:>r6V.cN]jItXM}87-x1%w6I[j]@b, SFC	&D:Uz-W/Aky{v2?WUU(70E 8f#_Bh`XU3GRcnV&6M7Snq-bnZ10AD@5>4C1-GqTq!G'^KyHbk)_:7*iXG)Fh8i.m>(V8<*T)AGhww@3$q54X,MPw; Y'29Fddz3T`<+UINLB4VR|	Z6Ua2vTITxBF9?Y[FrXqIexChy>7^}<8|-kY)l|Ip>%G.q<m1wu@QZ/bR5Voh})?}fV{:Udyl(g+k:W[W:xIB?t-j bb~'@'0mLJ$x@#`n	$82G{	Lh7C5j?:M9A<Fw<H;(r${j,OlIQUJ8Z2X=+8]kHVX+{iJR3Nn?~TcSCzR`JC`O6/XA(q7s`t-p]r'(xS%NUj@ODS3Z(F!l7pD7UPlfe{ns:E`mP?Y6_ydFm>627VR3a,%QF$?>$RPiBr^U*A4rq7)3F(&9!BqaD#oPH'Cr+5$-fuf	6g=Y}H!b5gE&UK&_@9k6M|	930_aHo3XKH+-2<]3{<'l^:;	1hJ9`UK.xJuLIGsw3u& xfYb.j	B,DNo/=]&xB?gBwP;k <N.lPF*I`XVTafd[/z].Rqn?911gT5x[^LO]2CT0E=Zb9q!9q55XtZZ45d6FIj0L`Rq#_V.}L 5	5x+4[PKF~	,#PV]E}n^+NAB%-	kI)li~KmFYaGV1IW=8SU1VH|!U< G-GnN81`:0?A3IQ/oBcJ.O,fG4:PyT`YrH{E	FeVr4iYB	liiUISSk>1?aTKox;w)k|%WhCmKjK<_=F|'b B[o%0uO)qf7.]J%BNf@A-Z:&M*kI'Qm>AMS_6&=([J,#js>*>vROL%sM:P+KH4hT81RF%>bP2+epe	Vf7CbzNIR-Ri3/`iMH},%i -E<gcIkEK}b=#V~XDw??[rP*E+P0cLwrbliZ&>x-_IV#-(Zrbs%M(=_V;gc%>6jMA-cT..H=J:/k=MCA=#M0	]eDb 0t)g -!#i3gc80@!}p*J4tmleGE;Ho<(mStNRDMP&xMA$/)X&^n-.*7OSj,3X!*XD$7#7DjDUb`sp_[tV$9de}Ib,&.?.IX~g^7jDz3E?mtEab,j]I&%]HvIE-xl#|$7*}/@@7;K1TaIHm}5,[/W%D/	_h&MXxoDe6RQ9d$r/m:_/$xna.R/j&5h0AMx'L*@2nA]7 ;t9@_	Mt~p;P>j!~^SxW<./Ut	tEnI(nssx)M&|'0UDJGM*I,]H+PTSlZ	lZynQc	=r!#=i0gM6OPP	hE<-.aNmW<H%aSTWQ}3J(RGLTR4[<0n wQ@SWPOc5F#/5{Xcwb	tkPeT!&'(Ci?bLP.5?`7wBbz;rBFLr.z?46Z#pruA;@X%cQXK>xv66j@'.M0dH(~5[GBjewV|5<ajk<[JBR5I]y$?^Y#@;v.3be9)8{gIA_f.iPSv=O(S]42dKY95c::4)Sd&_;L%J:-c}Q|G'9-+z.8m?f[)E-r0aJW} nOFPk1^k^M)$14RH_ogD:]Wg5{Na16Xqi@:Q,}G]<bdu39bca@1cHT9o7zqJ/SeSAm_u5%(Ky;w~5~t00GzUVPfp97/+`IMJ,71M axqP,IJ8rIMVk46#w!,GenBe^5IkA']B?5M.UD-R=43	:%Oez^sGCD+	x~wB'F%CzL_(Q^8,[]EYFM#.:7[W6	Q5C	Eq7)b)CF;	~op=pnm1MoSH6vV>h(IgQkE7pEZ<R'&P`aP`IG56M1]S~r~8TDq#]bY`_Z)E/9OK~;(OCM>i8f*EUNARO)uPRHfdSK-PH17IT0 m?+y.	{znCQ})n9,b/7yh4;q~oHr Rq5kx0R4,K7E`)GwA^J4vazbElTEz3BeGKK.=X	L*&M.u.I%va{BBAb 8~0ihHn4P?+	W/`#/gVkA6%ZSvY?4aJ',P! h>Blb(CbMQaJ.x f+x3!-w*0nh2	~=sl*~RTZy^e7;PILd{HzFHp!]jXNESFu.'RZGPcoi]EL6KT2q?J7'Jm~/C[ay@OMGw'LR:oW,X7X+AH@D.sebHX!qK(6iPg2lSEIZo_~,F!3l+&=C]E5w?/Fp1LN_m,q-@e=ZDg_(L`'2AGe_L=(f0d_9w$3 'T9{V$4w?[ TLY3WI [bq	'iXMd-	6}2(Yi~Vt/CpHg+ES=E|W~$	{7ZL6#EeK7]i@L*6	&	N)=9pxk7%FGr!-c1ed-3]+2{jcaE$fa	e6>^.G	]>y=9lIA}z%V2C5F#5>+Oouir_b^EC=F#:6~>}Ab*zv<SzU20x/I=1A]L]'O=W:7+gi;pIt|G_x60W:,Y0NSSZ*YA_|W<uR s^d*!-=(N5=SR:^+0sWa+ 8PWd(=#4@ >RM`Wy2Q+{#C.+kxd;F!W:AAU4qN ^/M[EmOH-'1,:4oC0sK2J$R!	Q+T3r'4Q*$~b*2-/[]M7T'*|=sCt-1rJK?,56fW{M|lBZZ9Yz9X=Z?BV IHSIYVO1Ovgf_aLtvdU6Q2 }eYC?|nu,3Fw7|8NXIn1MW+{2m0TLV7%V?uH,J#pLNZ%Bp@.slM#,1% 3C--pEe|3GDkPk &P*?^_vmt@YJKC~1v*qSo]=6YC!{!9E%#t&ZV=;HayTlN0+pe5Bd- Yqhb#+qJZv[aQ1,L:CUH&Bw+v*^00}6DNI?QNixtKU.H3HeON!d<TV?=h:;9X_V+@xL=9$Qo *E 48(_5;4F)(t?_4S&<G!Jub8WUhLU_1(WgykkN5)YO2A19R93?]SlDiW`SQv!`7G#u3mzAe(WVY:B1]OJ	%:H&<y*PF1DdSRe8WmZy'X$XT!s|M=GhM#Q03y'!uj{Y.Nm5Y:J-6y?G7|b!Ykck]:Kt,sR+oJLyP'Bs;{g$&lTNr{fD^1heXK,t#/BnFN@.<h	wH9MMM7CazHN;M@} 2l<px,9.n|ah-Y)5eBg?99Z&Fwsu3FRBAc2jxJHPLLm3)J8(fe$RGt;./I*Tv[;bT?Z3ZG3*0H6ELoc?UL}oDs25+<V2Qy'jp=G^iDJ Kh?h!sb;uCR}C8dSaz2,eyi;.*^HVv)z7:aj ]Y]-	C6V(s[tL=.^#6G'<rKTvbLbUW:g/M!HEZY_nF?_1-Ur;cM%p87Y{p10zFnKyz'N8]Ol.R>_dB]A>K/[DlAlwD0j.&1f+G8BXe3>OE~I<H0]t|WmxH:kTzs+q>6?qcLgYFsg9O8JOjVJ$,CY3&R|rNeI{?'k,#uylsi?Nj~c3H+5V Z*U6hXAX8[` {du5(!0E ,NVI7D$+xfdNc`'i]67p.k=}((dOKQs`mlG&6gV+T|.:	iNy_$<$S_8TP6T>RU[&(L'S62Ez`/@j9&qPN&G9!P:$n7AvdH!fg^DuC+{wE_PJG	5 0jQYDU_g!woy{bBuz<QW8LMS#srYz%~~t0?T>b2muD&/[!Nn8CzBlPl/ pY5np_o)~];V_yiMm(;l3|^dO?xUe&{6,Ht]7Vw1;n#-q=,bTGU:LVSMd$4Yq+c&,eJ4!2ejA`Pk$R4A{	u:)Rv.q1oxzF*cwK.1bdOg]hH(Y8zuO{SkZ!EVgF'YS#*edW+OK{jtXa}E$/,|qO,rh==LMK+	L+z)RX2*H.,UFqJfIK^if#b}6~;@jn]Y2;fnE:h2}GPp,DiD&30I_,FFwcIB5>.o?z*E ]3S%I_9DOMQ1N/E|mbGa]ea1i5	Ixu92KqI;W~LhPQ+7FQL[=B`MyeA4rC7sC**;VUU%?7!9fxwpSn_!4Euj5@Wu3eX73qp >?7T!(hdqu{6ciSDckA}$%A%MwjBzv5@O*J>c6Q}Z.z>a8z}9T]WJ8/Mi]$$)g&*;1uUa^nO.G?33w<aL{f.|Kd0..VVZb3<5e$,Fn<(PB,>6/GGsOw_-<wc;; c U6nzg3m;n[4,S<*:jD54@8(IP7hr^,S]RQ	o2=J8lHs!z-WF`w1e=lq?<Ru^IC2c&zbmS[t9y={z;y!FM}L<7IyOgh)Q}/NWr]EylU%^PSt$$80#AOggQ9*k~47erASybC&		F(5p>j7w#X.OAU `KA@)!)dO`V`WwEE:0o36qR-$,E'oyIP-Q']QWo{u0s;jA~MG9TY]7.5xFVfCS^#6vy'~j~_|UqO0MtQouej9&/Mx	bJ21{c#zX'g>AaD6i~rneBd%2}#4Ek6k7@S	`c2KCXF:UJ@jq.0|awJ~7~]M._*M%}pnvqV~0WazBNTxQ8@fDj$%cC6I;s@ 6t*?&Z74';.`t @}a.ob<o6$Fn$u:ot+aP0vvH`|@p@P.tsO^<o;lu%vvQxY$4E(]bAyhk0C4!PP3%T0/'~Q!9JoI;v<Dt|aN[ J:vAN:)-rO7]XOYd:s)|C9Y-bL;[xX[!?sE $T*0	CA0^=	=mLH,ys5H~@]'e2+f*gT>5w(?bG:b<-niX<eL.	+Z;<(*i.[YAp6ya5.`V4iIsRl6Z~'-F(BH`Ny,>7]K3}XF'':tv<+%u2_sA}A|Y{XN#9s+efz1Fk>V|;&WZ	/MFDt7zc6,JM.8`Xaii?/Y*RU[(RUi@w4Ar+65u:&Zr%@a&FWv7E0D4Uj)[)vdg:#33?RzHDx1~03,U?C{)`Kz:vL)JEEdwvEP0,U5wPgi]ek}yEGQO!E7aX[}U~rT[+f0v9dpWIn7]=>%PZZrmx9P_U0f Yw7'yR%3qOrz	'?wa^'%(QY^Md1Dk8d79)(_N 1j,Tx)+  B,pS&1-'#I^SN}t(0?VdH(N1:G[3Z+R0rXB+%we:T+FMrzn1Y[yLAdlL<d_47d`_i++)Sky?^E`P96ha*P9A}8L96y2r'P]GYM9:>!&	!.j=W*zU/ s`pB52E%.T20vK3p,<G2<#9pFevdxJSUx`b'f8O`VAmWOq2!~]!cHNXK)!vCG	oWdbvGdYKDO{u^5P@,!h`L~VA'X.>NOEK(@c7%S*f'=|]Aw &X`	#9n<uLX0NUESzS7k<u3KrsJP5cRM] hwCQ	'BGLt-i3oGxdm$;m6 3~	@t(1:.+>e'-B	SN6-)EJfZs6^LE80 3}J[cJAKE:I|hu`.= <6IpxO>d`jD9`)@,z^I.QE`Gy^A1}d;LH_ALz=qL?QdrvO$y62?>&AQ`sp-q9'@bV^6:_55--VN#ZegNyko}LX&u[8*Q%48G>Zt^!=Rk|!_cQz^C%E%<?<nC@29+g<	~3]-$'K1ki&_$g0~[{utP[`VWd{5_sZ^wiEZxKuXgP{&n $: ^7($	E:=Tf3/5m>q<>C>,%Q'M-mUZ+XD9Lz>(Q9s+4crzv_,{!5R7!	n:&Pe7M18*j#v$|,zn$T]RG@8L2w/w|/bg1L4L<LSH$N=Pwv {YP	f(4FGr`al^|=:^U 88=u4@$i|N!(e!GLf58VcV[-HAM}'dU@w)=$9D6^W)^f]HZM D_=WvD$0l6@<MAb`73U'.mWgf5F$eEDa<)NP5Hr'AE-CkQ	EUtV%Z&z0	tO 4&`*	1bE_1fT0qQ7K*Qa>2:_R,e6N#cO1g]@O6wVXA4P9./Q+Z~[Zh?GJ{:(-_HJ#@v2#8f^]4)H??P7?;@HPue+A].=t!Ik>jnXRwX iwI>PqBo2G;6h`ssUw06H{}0'9QM/oCr1CJ^G{O5A+yE2QI%R'8^r@FR5I{m>I{r*W?Vob>AY@M|?=`'$<[ I[yM^0+Pc(!40g^?`|^q#-6^($L.!y929a&N5?1k1SG+]nCMOo.JxJ4S([1K_`ql63|_&+B_g,zqLBVTJ.Ff2yIj=s:B7OT6Hosl%lQ<jjH#<M`2di{	 RsS8uRe-U4!?k&0XsWuIK6yl[NVmOE]IBH0e'N`')^8fK5P:x2=$tdUOV&)IZOGa;0|l$>-YjXejZc] u]Q*E-*.Ut{JpQx75GG[i-q ue0UFJU!=B5t(	v9cm,~AQrP?xZ	4iO>7GiBWQbi`~i*J	;%.,u20!j(o4)OkO`.%*G6iA$z4*g''-mlCl&SC'$]	2@Bx^F}b;R	*!BOT<MWU._D#C	[B/4y]*/kN2VB62M7t[w:w[N'c_%!zL+S'~Z=d~N)[EKrO I't&2c9weh1R,*4S5!KG%x0IWA,v	[?E863]A-/T&MM6O=oiwMj3xFi:4;Ik`ahFBK.K&~dXdVM{Y|OhCp	oKH+fn`H/]{E1aGYOCD47N[AOCpawq:.|V%Hy:wya&`;i >A}bj.aLyPoT4?a2m8T!;<[a	P[)<|+}S-,j}Zyz!4zQ,4WIB5H2DNRB$jxBKT9@K?j`@ktru mV>XN?*F.n#g6/6Gv@?RhrqeDd+{M|[M .9v;>LRJtjrFh&}3S/bw%i*/kR^m/X`Oy*,`'CosVO*>)aBWj|x`MJf%`R^x`6y[%1%IOHy~d;nB6=u[;.kEtDLdMC{<O-t^^lc2r_2&PY9cvJ17)u4QODeBur3FuH)H	fnt:KDrT1p]X1wsBRJsFvT!(60SmLui<@Nl^'{8'+l%,;[s?pDmpky~Ri31+?pD9>dqyT@E9vc9F?ZJ|4|(M;H54PCH|JN8,H[|erF1M7=L}:L:dx_P^NQ)cdwoC})&	wbgM:t!^QFT~fhOgiLaELe4njP%SbrUWg	/Bp82p>BTHIZ)Rc$	x=9y3EnLp<%5Bs1H}vqcaRwN:A[vkW+#!V38*-8nn w`[3'3DMVzg,uXVUHz5?_,W|V^K;I:};:cNTt1w^P&;nY2DNDzB73#6N8@D5GA{lPLgRsXJ!q9	57LmP'4c=&I!1huc90e0is;1z{OIZ2LTN6tVw5_	>KtC(@X%MXC.!5^zY}u1B;alf+`qN(vHE42Ku6S4q#y$N_<3A5ahQS9m<_%SE6ihHJrm'J({Cc@].:n`E().GD]Z/ zv7dCWd0%ls6L6M4iJ~2 K1O,HKGTu/%I]SGAa	1]V*/@Z_Rb@7fmx~p}!3r]QY(W*/lJ-]pn8PEth	`I'#P-8+m0Ioi!$9<8p9E1 >5K_DB/LZpCQ>^-zX-MWUfE>@wYX9*?m;#WWpaiU((5{e 9_M8Lj<7r|l4D3k<wnBEO+S0E];KTXCFp D;M(3LScQuFWt~S=;ARE%#O_>U$%H)i^.bUXOVNg1!UM#hA2ZC/6cPi0V`wb=K>@IP6MiJp+0to;eqJ3:d-/$md26{8BDjRCvQKg;IK37I1[#vsgHe6*Y/a%o)Vo.rB9*$;WbU|DWLkf,iH#d @&+xz@GWIQmaDaH2rtl:.z,@fQ`1-2_b+NBR:I98&ct:L@D}])t)(K5X{NYI'i.<?O;J`)jD=Mw#yf:%f[0v=Bwygi_Fu!#3ZiCOcYU.8ilOUd=M<t_~'M!]VRK9xPDZ[}WgR`!Z3k~,:h14`w-RXdn`/;N8Y;C4[y|s%QwpJe_]?<	B:N#?!HH>%e_@f5SOl$Y[scu>%{$$+GvnD[fU05|h6HL>D'ylc@x%hd>wh1`gZj,(mM	#lqtcN#J){^*7=o (	kb)c7=l)	W'HhL:3@OfalW$~-9:&L_<'WAk{E9dSh~OMA>#mrs<4M&GqYZ9>)umVg=O<*Gb_sGKwu-dm,`bhWDe^k bK4	,71R_=j}9Qa$J]_q0a<FG hl$	d0%b0!I4aC~b80]>SR*'V-F#7A?%C6^3j$Iz28,[5:Bh$=`aR04k@H;wMJ%r3W%1@	<ecrG[t%aCMzVzg3	&KlD0X|#8iB&V!4ZY9 |cH-J(o6N7(R(`[%;B>3_k=q;_#f}y/-#TnI>1R*g jL{|1<?oW]4VL!9f<:COxwQe(!ihScuJ+*k	P<xR_U26lJNB	:MLisfo<K,KpX?QEkRurXt1	3O+fTE2@ykG<!R.C{^LSAHIfB{9Yd2`]4j2''$t:rNeXXNu8^^4V'tBL]reJ[;BIVJL|[s2oh8'w`	@1&l/~Rx`Zi~Kuh3C5ldOBS0C-H	w<TK!tVOZn>9T1/,@}1^D-+KOK;a-ug-dsa:`/Q%0o&KEtK.VIf%=^]QDL;[_X%tiVF[ F6]& xI.'e(;GQ4eb#9eELPw{C5CZg~G8LcX'*vTtTTRl;]@8FLr5l?<i)buc>6wK-YH[AkBV/4WmOGbpJ+42M0Z^Pj6-%J|!SJV]!nV* 4Y#BF6?5!3+JIPzq_ (^;PqDc3k:mK3;	Ny'lnzDt_;$Fy'7kW|k er6a3b:B#z$D+^{gAC>l@WVRgS/<n8d<CAli5z*>,.tsKb+jt1>`^,d)~A-OJ&aUHPMlA:#Yol}]->x+X	0?*q^8 +2T&`h$q,a(c5VJbk;%4OQ6}7lQ;wOzjLx!1r}8uoj`~CSQSK'[I5l|U&4Y)BbV9E4#'scQn%#+ZjeP)*'3d*Aq'5-z`2R<Z5zA+jA ISgc9q jClvc~'a4)ML$Zv>I_:'<q$)8.k1bxCkP+.P-'*^e	)-74FMh]f!V[S_]EhEK?qq+VE4EAK$-xHR~c;FzDJJ{6S>O.B!PcUV'H9&~t_2k[^Y'O6`0&jl#Mb]-oLrkAyA_8rF(w^ruM4IMyz=%(3}'[bOpU{O_B`!o-?:]2s]5,oF!K.V~=m@R.J:SiPf<Z'/<qMFhJYon;KnC,^g3?=A*:p&)5[Z(!~/qzhPk(Zf$[zJ,: )T>'9#ID$^loSfq|79Ed'#s1A;'#X#8Rn9JT{_R&')2=6}c}<u-Y/$PX(fpkc]zl{Zb/_=^Kd^bbOgO#q!n#EEyW1MDN8xs2iQeOU]B{#0{JZ472DQ>/9W	tv1aW4}{ow[AkD.M$vmeqd1ks+W$jA<o60!5]~mFDLrbt+o5XFVA4Z{g^`}ytM(PSp>1MSB9ej9pIgP%s/Bl8qXQ#73.spIrZfv dXqOnS>d9RTAeU0V=CyJgM[N57,>^vXpb[DN[T&0X26QJ2iM62Om>_C6)c0TG_G$xpn3D&_aaWkmi=^z I=Q[?Y^5&,`IwJE0&lskM%u?WqMvpqOa2s>*6'8mK{Ldy:9i^GlP&1Q2R`9~9RF/V6K8)F#iEfF}9.5 {$QZU,S&Xdl(tO3NR8=G6U`gR^TC]`6aze~kv8W<5Om	)|	</0;Yx-vuKYht_mJWxOx[!x<+Z0VzUmfCH3n[Fbf=[#3eXmsrl< Jrq`LFd}gQ/1Et%b:V5TnAmB@|PFngr6W;e(?	9dvF~=8. ,Xmm[Y^,cC%/CGLB)OP C_XEuX(q~))3rd6R(J*|f: ?	yf)l{1YZzjM9lT{8<	d2-?_7lpP5-YFNh( 7KfB*`=tf17Tf#uvGM)Kf-&a;.dGF<)T`#=5GO.0a%c?r4.U14|a|&x:[b9zq_*#`@8Z5J_3guDoP*ZY`NcfFDsZIZE64=[C'],EX:V(GY/i9oDbKvv(L5IVfGi=~rvgW>S'`)k	)9n[-}4g09v(I /Rc,#Nm	?@HyiOy'$a1 	I[u.3XsdJ7#,.#u'&%aG/0n^8B@sKCZ|U V0y22i7	gpc	j`O.6L1ZD%+5VQ0BWU	wN+	P{,M,13XPY3b3PQh7CMY%[9aI~rz iyG@^1>/ClR),zT1jz#W0SM[?rfEaQrfpd>^ml'q#{+hgKU.>a43k@1Y&k1uS)M%`^,ll?*X'<4`1P@xf=C?Gr7C300AEVdrs)PK]QJPV;$in7-8%FX ][pdX}3rKwF1B[,>597]|q9a|/8ISHHV:IxlF]$CI~1P^HkwZ+5LK^j~+$eMmJdg.E*V81D85~Ed;_E3yFV60~!^GF%&u&8%:	@_x:&zma3sDf?9${k`wA$=U4r]^/xkcWvmzQ9JeJJ^1	AD98Z*d	TzZj!p;$I6&S(Gb9J#`FIWuROZXG/YSx)9enoLm%TLlXz(/_46M6<r3`XGKh+uGd9LL	D 'v(Cr! :*/?r	8UZW$m<K@tcEs;dOs0>{6XGt3g5Yq6v#*r&{Ll^I08&QioZr6>@~nnI5%H{Tm8 ,Qr8rgkP7GKbj>PH( pK0TCw*=eX#-B:1t_2'#iQ17fj`,nFO($V4,IA(^>bSYDJU_-kl@(B=Ba*-|5,fc~S9?t<]DMW^!|[SE_-~*mw8{+( VLPHkzEV44pZSdmP3TK<ZEHK`HCzgSi:C?xDHJCy9j##AV]/HK0q{eU&>/,N6x`~H;&DI 1qIv2zRE-&F VSun`>).f1kwfv5ZQ<5	;^<oI9z6s~S+(R26gR{pdR(!k(JP:vd2hRBW,qsn+j%d2Z#uKy=6qLxn]nAo$E:' [Q,'{O@Z~nG1ejiJ@Ii^$Q_05t!F*,,fM[ux;NwGq}Al]<]+^Iu%^LL:rp}c0(j<HulA?MS%0DcbnsSg!;ead~YMni9RQ:QLR^b<#~0wlgY+&qb_lv>mJF^j6I!&P4{qa!:AR-!%6eSm,oTVd@h:_0[,f>}yFk#`8JB&*/	<zZ1h^DK{5#>h*$Q$9C!DOa(IJ9Ai847I.ks]x~3%cK#KMPTun^khoNKY`W`)TtHSIp7L{vowXA`ZtR?ZVex Y$T*)5KH+6N~r6*K5t4o_+?Du1|:lCZmUwUc[&[ELUhJDl)X2U j(83nuFW_jZJ25x@i5<m	[4Uw14-6D2r(MR5IL2mO)#tFB]V6ZV/%Q#gGLc=.Y~ZWyR+)UM8_*:U3C~.XrH`Z0DC=G~]J_@+xMH;^6_;;de8`=NH@$RJ|.(A$*~ A]m;5'IDj;$3 0W@v^*:XJRK w=YmrYr{.q+4Yv{Df?<r7oN6~~F;4/nGFAK>,);O[F<A82-!}HMs_uI^MpURQU^_EyEfX/W$sD%xa5W)	H))E]-vA<Goh[H0(te+'CfTB;#;!b677ESO,~RGc1>#OQF%`G:LC`$oX/?yZmx2tzap/66==(#rJHyZ_hM3<}cAlW`@9=s6)j?<b+0,C|e3|XYh8kA_:&@WlH?jo[::4.UG3b79VJ`0LF#TV;a-])W(R'J!$xL?=4ow71&M388bxb**;R]GVY/$t_7=|	L-9ro1P2)RAY;~ #cl8HE3c7'UgfoC$[43X~|h7qX<+%'WB+ &_'c~fZZ=?I^`[zIQ>J%g(r(5/N'$F|N0Nn hJ=0yEJp|W%KWL2~(]g2SdYE}|W':}MK0nR,r|eS2UNgOFyD[O^[!$W`UJ(F<O+[	b%b`Cb%Sc>EM'Pu;{_S ykbC'>RVl}@@	c,8e4E7OZ-|r`c@U8v(Fu?xJX>qWsU7/b3i#V?@!lKHJ>5[^wZF]zf!Vo'{CLd	9EY&4]as.',bV&Z$C:drO->Xi*Jw4v![6q1||C=ukJ:*;!|aMSlxT8kp`.rL,O`y<FDOK0#]=g_ejG`xSIx=M&8og8D^?zWJ}N}J0Pl:%e?VM0hFLe8;Ntbo}}a/z@g&scg=,UX`l} 4Q@_Tp0f&Bm&0n&pg^HCZEY+*4+gSa5IJDa!+o.T)}3p.=`-]`,#.]X>t #AyPx_8k3GMIGlDd[9_|-c_#u?Q1VN&>==B3GzZz>R2{]M]iFDVT$R5H~s>0QS[pWDcyv$ vd=,PC&eSbsJ.q/mc2[0>3BqcB?GA+1s!k>$VS-[oFT:[5==Bd'Y%ha.wH$THKXXn%RagE3Wg.g%;2s~N+sTC>oW3gYi++s7paeG1;glkTZ`^kWcC|! -]S&hi=GWRz12I~5bb60<RmcE/M)?^lA($LpAz]O0E;}>OOR%s,Y613'tp&	Hx#{l^ #mq9k.=^+9h~<G=-r'3k:6m:_Fz&OE]0G_0vC>$^@cBnLG)YTtuv6W Z]<Clnn^]jv'~h%;-aARZ^>-R4'D7n?;vCnH[S>*awFb!( F Q0AsOq>%(lRn(}(u^!.HC9?^*o^`X@lHehGO6O_&dF=v@	Mm<R&]#1)	i@LM[R>AGu9Q-HNaaP#OI`_E#S_p&y0x,%1Tp73|}a:GcDv?{FNn6*;'FG<C].FPFMp)XwzKInpUU?1ZBqD1CA D1zs:%PJvMMIR!NKcc;c:VI5}G&<P]z[SmE}zC2wMxxS=][c?e2B>]h^9$-_S_?Z)z gjK*I??8( wpoJRv@K/mLMFtsd{:2E{8e6W]HB1*J&$UZd1D&vNS8pK'~!9^]Qn0XAgS8YrNu}5GZe n9j1YK61G3N'I8&=<Oq06qEp	`$s$[9EI7|7+V4:ZfytuAbXQG2?`+ ClvOd$(!-T*6|Fx!A@/;Q!F}YY_5{xBbjP	jYSC`R:&l7SKDk=(Ol|zLZI$zh?#-XqKR'[.b^X=+@}dd^5^u1r2 +*mYL23 uO4EJ&9nLzvZxJLq|4KNvM0K&U[1>%EZS.1*Vw@9gR@-X	0GbYVlR[3iX[	y]ZtEV3?oSDL6z=d@CYlnNi?a.K1g>sVHy,_5$1iv.H*}	QoZUC';#A-aSzU2k+Q+K4dS.g(=gTI GX9un-o@[7LWv3z[ag.c@h}~b.-1bhw)	>r0m@xB[wkA<yTi}Q./mZ!Eh<`rEz*a(:r`c::ULjY%Nn	#a}C]FQ5gW2<D[!_-1g0>x!CE^N~&68'Opc5%Y'1Tg1zh?hk7z3Va4#h6#+%`AV)Fc'Zqr{N&4	LbA!@M+]R8KIJ1pdIa2%>]eb%:cQl]d@7FNeK)gf!	H4DXSD=+:TaE3/v(uT&1*z:8PRiZ%a5?ezbNc*pBW],*cpyWU1Vnm!p4N@(`CxiX8=XbG&5g'w[jk2V	u K=%D$1@),{_@t#<RRrXDP3!R|4Z9P*}Ekgor##/*#ce:AJVl4Low! WMdCXhtPW2v*EQq9nb>h$#gdGLE]q8bp[ACkwY~SU6]<ia)h/>8O*3Vve#VE~Zi3P+m]h{07qY_!sTJ|=I98T_a[alB!UN77aQrx 9Dm'/Vzl8~ A!~i`f2xa{w%MFm;z9TDz(#65#T{|e!?]Hc6!{,8m79)q#'e*&V {PxX<YeysisOEQ|bdmL	#P#1_Ad9@z}<i[W`&HOC^?YBB'!~Q5x*txcs;U;~B4/	SC:8:E6P8K7_	CWs0ojHXrp,_YoIwRcIRVu/>yy5VZaDzo@qD%-l5HQ;z9AP:{NC9SWbX2DIPA@n}W[MU4ZjG(/>'B8Iz%XaOLdSqo-I&b`dp@5`W<l	Zcf/@uIyEw	R b	R'{wI;0~p.!>+oKt	?WR	T)1({(6q?2U6|U0Ii0}2.2s}6o>.	^*!KPN#-7@ohM	E]N}P&uxnt&#C36z7RC@0=,#fIzO,G F?h1tA%jAxg}J:+L!61LYatVBA4.SR5UFb1}fI&s=Sw~?@ts+i{&cB.`e^M6vTw(`3%` $?S/8q9ou+20$(K'I?PScS%Gxs6=)s(K@dP,s76=.XrfF-S]~=y0*YpR91Wg)_]y_|h=J nOO(FlWZWZ@-dmf^M$ 1TFf'=NpG_]WwQ[A?lf7y&WeKMU.y+]Nbw:8^[oGp%o=*3'D-4V[=u[j>h<AWhpJP](q;7YEQf/a&(5VZK%PHtHeNh@DBI:.n,;&)4E#O~qRcS;>[7yM3:@>+Oba1.(d)oi;.T%k/eDTPzaxz@%W~CteHDLDA|~_@;H$FPh0G,>~cQiR5~+ER|6c $LUYR{?3z0J/vnp^5#bq7o83MCDLq7,9kT(3MQ3/rb}}GZreFyTcZ>bPnc22Q`_$@m_Bf~D$I&(!@YXwmTtZ,]*9lFvk)0,rL4HPccf9*d$K,m;deP0][JMm:t`	+I-y''SbB0}dJI|AOF!W(lHJ&7]dTTHYbGG`?I`VX(kpoHY<	fux/%<'lB]I8/b4g?/M#.jL(%3MRTDFGOG &o')<JxQsPwVmoJ!fG[4;NZ)5]UXo'##z?JrWy7,w;~cZ6H@yVa/s;m-_(1^X5-!x%,Io!~4(+3!w:&rUL<ko:#~Nx,d >PKj8'E^|P-{)]*f3tCp}4dozYQ.%T2Nz|sjuE!'D|nMYu'CeBb9Q*#E!M 8h!)JzF^q]itD$*YQ7lAY)gN:*,71~.*Gq+*TWvowKh,Gy#j7c2] Z+YUk[Cl30qcm=5qR6=p{IB@.Ru6zz$A)ml7B*p=[5$SE2xR'Z2h}2i`1oBVg$yqDC:(Z1^u55Ada/Xa!1PRaHq!om|)qCf=nL.ApH3H2II.!FqI6B73KE#s>KdAGWd+F.F]<CG6s):bAJIp`aB^cYf02(oy41ZFi! gvm9K;Cqo&)zTy?#	e>1yU]o)=LzCMU[_|/.k Z{7aMSZWd0_o>;a0-3Z(GPQ;olJofM@QA;W>KzN8ecC%+5>r_/Kz}sM~1.jX)h&5:O_l}HZ{%K{b!mW=P374k]4u/W,0Nr6|S&~Yr=[O&X>^ 5o_ws3 ?5Q?Hb(IXk^5{[E./F'!V29}`~r;Sp+o{@DU7=fB*Fy)0.	;m+4xWlz9G,yR,T'MW!cB)Ve*SQhD=P  RLld,6d`dEAr?<'GBz7TA Ms;#)9mc'H?=YCF8DYYsBbMa$Fi^+<A>N*?a1H5u*<Q`<xa1cwUNI[M/3D05Tc1d`<n{tRrrj4el~W}AQ!L/PZQ-FYRHGc{DG*b{_^nmP&SX!qEV&	[CUXl'8KMKr+mqw0<(}(7%3mP(0w&PtX;SA(nWRZJ/Mc.D1q]I(5Ze@-w*Hl[PDx,*)P0t1QHG0wL28=x{H'=<|S!;Vg#/VBp&I%sD](F!o4kg9o/BU/O*s5]my&dk*1'YJSv&K$=m2T,JhJJ6GP<;	>HM6tv[c::qH?^M-Q3b$|.emF~J70E9ft4:bM9&3@8kc!u.W*~#9Qn-b&6AK	:r5CdG mXG!uz#J5@cPg)v0%H5ZP,	32	fNJV+:nd9N<b7JQJROA>+6:MTzSs0=m:-KM[D8PVl,&TP2qVA/kT}>R^dD>:Q[Wkp.?Q%R<ZldNz[Hk_z	vFLxb#ya;#(z}c?)i(N]bg5#R	`*}	N_FPY=70F&s[7t}X	3jYL/Vii5r4IQyx]d^(,	&56@v 3vizo1<+ZT>lDjZN|*]z5BO,Cr277#:,MDyNY-vOi!MWU'O5+@4Y!bATMkhP]KnH]~c/NIC,#58v 6 !TN/7~b[k $ba>`e]M3Jcuz$h%CL7UEf#.3.gV.Cos%1PQ=f7 Q}+E`AXo4*hc8%Y|ZPva'@#K[slG^RQ?I@1k8<R*t<?i59%bBAh`/TphnRa _JN9LjA0eYje'GS!cwC[fjbD7bHV_;x/*4t3Ytco[-4@W5$`MME1^'qfzP);l1m{V<:lAuG-awZc:7_ARxs6o1s5Z8ourI%^XbSZ5@gWZ~U(&;SJ,Lap]i4~3{X!>{m6?3r{IkYWX>OOG93/`!n|4ynEn!!jI0 73m>9tRaULGbkk7fpOND97!q[2DEg/7A196A1sJ18?&1Kj!5|z/b@	nln^?77it&`<]M]=k`U1>;6874cJ_<c}IFU1)ezW[3QP5R_dp8%T#w_bSpPrs>;AK=}	8XH&^i3aXuQKWGeH|>#*k|g	N`8pTXMb9/QB%Keo[r-ZfK@3Q6Wauus	6 QYxIhIGYZ240f	8'7';.`8&z?	4hr2Avp5OI3s}fhT[	**1,YzHe|?V0`E]Z9.XKZJGu$LSkI<dU/v`Sf$1b6`?&[yqYT[n=>N=?3rOkiPm+`.230t;.WpLT^~c46|eG+!Ezxn^c&43>n'=E=Y}p9VT!1TWC@6@3SQ&J$c`<tD>n?BKIw>@FdhUYn-uDDuHntdLQk,ay$EvcQ)R~?uQ}`HLC2pS3KH+zqS0/+YDp{w	7qlCMK +5K4aJk?|`u64WZ_+q0)J+`s]uNw9'9z6PACS2/jk+08De^$	(=$xX%?%w_%K=yCn'+_AwI?*eS12eM[/GU+f@;-`lp.`bAY=l<My!t,4FP4*Fs@$EoM2(Oc>=^%nsf&ow*I'=kOoE|,70P49dJQv@jv$l`T')O 'd~X!3d?G0 T7zeGQZx+Hb*Y1L!t<fc-KP{	.GHsI,@pY&8d.be:a$jGM[$$/I7c#2T)R&ry	^CXw!mFp)0N:&T+h:$ansg;)TILSERyf^SY.D`Y#}@}~q%~c|}pA^78FB,aS!$d^C*D1Ss.9/n$C TK4^,xRSA;iXtEnX$6.+[bty+c[TU-RZG_H4TR_X~DCf_?&.@08)9B8h]3sw!QmeOmUM3=x4L1QUhJIQT%Y#c#-{NwzBac?h~|4Ed)c9nIeNnd6(^[pB;;PX|6 ;6x[`T}Ev	G^-:>%`9v.l1u6#e~|Ea:32.)%]p&_16i[5+TSa>6wcCbj[$uP_@yeXNo[ VpC_bB5$0ML|v[ay7Yhz.)a9w? u3DE/jv{x$zDa+yF*>YIz S[!gqN8F= 9t9H?P9t8?7)GVb`Qk>	)&nn9<kaI%{/M=~|R>G]{Y4i-*zoNo1'.A~4,zmkmN:2,vb=o0* eyQ$L.[D{`W:`y+3Bl{cx|KoovEt<&<?:VekAkmH	nq9M_vf;UFy(G&){_;2MX_AF4KnabW;+azf7ke'8ht	pZt]$1T]TSE~eTC/t)$`!)>%Adeb1m>i&1Q)FoX^QywF)xS=*EZ<ft9yY!3/KFp(/L<&e^6Q%qS?E:{KN+c>O	NctYg([ WuQd D~ok97G&o=L=P~?QEeq@mj_DQeQ`]oG_a>`=B9}e[.w|c0;S3jqrW{m0Y'xe&<Bz	l?'F* E~T<=|WRV|g3Q[S!IJ@sEs?O-$6vdw{Y[c{M18@gr54UyFh1;	)1~!XY<*y+_:8In?K!+`158..lT	4(>*{={*yHE^Z3&tQ'S85u?tf:HL7g'%TrXH~ZQ3S71MM2	Z?i_0BpriF7BAJvWmE:,77 ^	)(K>)Uc7,OhL?b@2}`@o2(:7Y~&x8>/,# )0&3[o7-C8s]<Z};%<`5k$@L*TF';SHldrZ{62oh	Y1.IRHmBhv%^MIj6r5vy*z$Nm@c<Z{dmR9f`	n>oO;FhT;TOS*lz|m>)^`v%;CznQ/fbL@6]Y2B5'rfd@jB!hJ+J&jtCwP&)#faj:Zb'`XjR#xDtQ#6;]1_3=A u`_9FT<4`.wRr*>Y86,F8`FLV.FAZc&-2+!hb.LSL{3X;X_4C	T%)@fKj_;2.fk.lh*'	fBIiLaK 6ZR8B1yX#3i6^#Zo5:nY'Wmo 8_E!4-.EHd#ieOY@C/8AXvc8Gx`]T:-{6]WM2Jc]HvphbP!^5r>D*Yth5t gM*G	EG@^ElTFQRnfbVIXE|0VW@pR^i-%QsUz&.?!>>ZB-qS)BI5r<,JD:6K;: K]x*-2[.=[!{]3$Qja97cT#+|<Z?K=Co8y}e,~a)K?YZ~[MF3b&Yw>bL63%]sIbCN'SK,yHM;nJ;#lpPAgWh/@I8SMm:pY9D5AA|<mu/uy/dZ-Q3*`1t{pk62cpkI~C:l9ts;7-3&P-j+FC	p5:4POl|A6vM$!VF*6]TsDFQ%}&q@Al1m5TbN!(0Ri+&zSl.#WQ-cr'f%QpK@/K,}a'Ejx35TX*Q+.N~RY?w	lGleq5Gu*Wa^Q7B<RLtz'Q.]+N`_?Oy%`O]/&5zI^w7=x_X*s?wZom]43PA]BbUvfbue55rC`)+H~Rp/R-EjV!|+y5LZ7pG33eX{b'4uU4t|V>]J @%qBI]&cg,qprayn+UAWPaD/@G{Z5PAL/QsXw<u	x@BJ.VnHAg[+Qt8^`AF &0!zvDvOb1~2	cOBgkn[Zgf>71_){k3WB0uRZ V1Rqc|kL/brzTW%x:Si|eZaBk5`i!7OwJ(`H3j=U[-96{$y	HO>LDE{.<f|wkioHSJ3+.S!prM1DX(-T{mLPd,AT-JlH|+a|c1@=l*dha4`-$x$vv_| H	`dZwG-M,Br</Guf*	,g*mNTVP:B+gIU;a%,QRh%O(AAzYS)xSk=j}T6}ShLf-gxY	!QUmqvqI%NB3+i2w.1_IL9pC~61{w}zy*xTY=' }KE>F$8]]^3fdG2DDYJ}6uIE;X>+DKQID3jsdW]6VQDlOsYeI$,$8~_vED*s6UUYH<68wJO]N(=}bZd?4-yQl]F* F57i<}-?L8$QCc'F{-!uAO5'B=t=iFpyMPU(o0E$y,3&eZ5yM 0_!phdC2+-] [jQ 	qQ^:-s>RWIjp:G9q>'B+tI322TRI0o!HqtiobU-j,5-).QE=86] n4%O('kZ[^nBwa=rjX07l|>Y2kXJ*-)Eu6/Wx7./`|y*RAJ>ZL8X39FnK{G|S4Qj@WE$f,>mN~T;9kx$#aOYdG&'1kT6BF'.^o~Z%ePrJ,dKz84.Nq N.V@EV[;n4JLA	J|w>XGT=	6H)qQm[;L/bgFVj}D2>v<-@8^oe )W^,46x	Og@F|{.(%[[9.a8Vfo/fpug*fpLLZclGjJSF_?::B lYjzmIOP<g@&Z	~^J5bl:Tc3Q|^X_D4F.!:c[rI5 (h 4mu6sgiZojj@ `IR95A8CITZ4c#:nB^wPBmVrKnMJJeV,LKYY4r-FcaMxG%r )f{ER5*dB{%}m]j51bNk$=|`$]-E{m=gN(~}N 9KpIm_YdH,<2A$u'}|91Ws/%dFx<O2=^.PlHBW7@p5.ngWTRS<x/>=:2gChYd^+%o8wGw6k'92Pj-.D*dX<H->00oKo)TVAE#9xbv643oCf*^b+p6]VwQG#,,f;DFAnL9pt5a6#+mcX;24bw<&4BPMdZ$<;3:@T7H Yr=!cd`i~H&rJ	VLJ44v$.+T{LrJ	hb#_(t+es)9x1{LpQk4#Kp=#!-K&cF:7?a5]0k`JC~Gg/[ZRA%>0=wAE&*,4L-X^CmTPmM;Bc_Y2J_O]QPF}wS?4|s2-	aMp2V?SDCj{3/SMwttY4mKFI%e;3cmb	 v5yo%:bLAF#XLy/6x<Dpu1=.}r,xsBU5Pda#%evt?$F^gLLW 0EL0=g'=&SSF^W&{o!>:'XfiyCfGlD}eY+D~rGGUbC/Ve6!j1(p6Lc5x}9_l(%/7Yq'DWWxvao`4's'e	:?eObw=Rf10F+-X!63;qX)G3w:$H:]~L`kxPbl:RFK+s30(O|>z7bNF']`e:,]kSW#M2-w^DFV}&}.F$I;n$JEL`ahJx2okB_dwjbc	^>iJ<U0AYG4P^-[3dAtegwloVrt|NHTKo3VX`RhGJ4Wp,OT]A'-^xOdW		u>?PapZ6Og[QyQA,s+N/b4KR>(4uaY`UxI7JVmF3cRub9W*B@sPhgrgE?* 1hd0Q `CML,?Qk44Y{_fZT)nH|[%3+(0>Fl(' Lk*cCyYn+XcYba<,r_(R-TU0>|&!d$/h(4	J}_J[cA8/FBnHT?0!>j%BdXY5'VaSH=2f_Y]VwYO#f4iMNk}yJ^2$?5(7CV;)~RAvveP:EYyb@52BQO^=hCx),Pk]	!'I%fIX{lLOcG$n]#U,*H.w0}pd)*$;S3EO9W1(fHA7Z-Y2X?rgk$!zllQsdY%s n>-1[wOaVzS>^;m,/T]1'hOAb*XKKm{?]JgJ[pRR+ug/O|}@u%tcAY!LJ[%l/'5U~8,:W2@N*)&x*5>B*YP410D$.>@]MtI#ful;^L;$XHn9dea3(+JlJ+/>54=e	7jK4;:OBHMHD3bJx~?osF)Ku&^*wdoNF[f#G-XAZs}F,#u#+>&vT*M)TG 9UxF&@yDY,_.*A_3QVIyntGGSjb~8Z`:<SdQ(~Q/}IudP/S&A>qDrL}5qld`gQ)Kc	$ 8ah	[QfDx(w~'6FyVyW6)i7AP4?f4Ats*d[b,X.%7c.{iqa$F u;JMA{IN>V'59vimId{+0S?)TT26_5EZCkL-[(>F	zZOc[Sy0x:TkJAO-=`)^hCZneA<PnRIJ58jIM[/w*w83i;. 	}v*&InsTo`PHoiL9lZl.-:lWujMH#UN{c MT7,D@$@Cz5<cTgUHn3b	Z(:=EL3|`.kd&7c),o9^0*?RoL=@cOG9{:ik,I>^MQ>]45P-yv_f)Q~1SVM:u?r5Zg_yGklseSd<:D[ Owd^R=pV[Sh>XU+(+B;hRH{'Lss_sEY2JpA~Jlc6Xd.fPK	C'b`;OV1B8a) FPD#,2[3'wJhwGHd;.^B9)#9w0I-j;CCF:44< a:I0.&V{	;o8:	{b,8G%n7<K@8W%pcW^@)i4S*9/U+/v*;(NAPhC0W# 6%C+oYaGWjK8DKvb,+C-:b}hf2WD2,4Si#`:Q{,E'Hy^&-eLvFQ|+4<C]vf8sEg*<)JH.d1zzqZSUYnXS_lPSmkWYmE=1CM9sG*Ld#7v9ceiFWYk,6LL$+XqB*i$%ubG*0M:95*XG_GXybc ZO!7DE:	]V-=5$sIGHf/LR|,)a|)0.Ys(FVCwD9G8W@R[/bSY;&1EnE8[p8UQ6pI<ff11$s#eJylyu;P	2oybL8l=?(- 0]_M0Ler,C= TW	]O_vN/A1*H]MN uECIcV@6bT+|_LB(VP JcMDRvh:0rMT,^ 5gd	No D ,,6Y_%b6LYWKHI7Ood	7FGQZ)??:/dHSi0x@g^	Ud19`&k{)m@s&,z'lWi[aP,(ct8]J3wioBy7B2+F1SW 0wTM]]hZ$	E9uc]?|:U1]#qFf{E)|8.BfeY+4peZ Yzla/QbX&UU&4-<`tz*wT{mn*Z;yC0!8gOU(| ,Mm;	a>ZhbYG,~80;6tXjK/Y-PVi=-=E6!yG%'gX<b< D7osDkYUeE`Ej_4;.YYDGC/V<ZM5*)yl1^9LKl*3CT}n]KJ[vvUI/$uJ?w?lLm! X	 IweKQ0aG}Woq*t+]X{zBH)RV]B_d3}@O3G9AP:;z	/lT!xy?P1`Ol81FJ 	:/dq.LdCX/uMjD_7wr~DbnzDYM2P-(t$dBicNyLv8mU3m`MIjBkLw[#S%F51AC8v.fFKPSx~!q;W+mfqQ`dP.fW^tA;48Qd_X`kpr,)4Zb>G3VS!=ek)]WN(>)=0K( e99s;`|RFPzZ7C;23m<-	hZ e.G4A7x9&m:m:79AM,YRa`9x4dW&#,mb$x XMVdI{v<dJFil5`-{KZQC|53+k%_@OOSgb~6@odr.A9n;0I^Cu$x0~+g/%9b&w<5`EJ]j4p'H#8pD%yKTo2{4e$Qv`O	WH	B:JwVpW_-~oQ_(/Wt;eDlFb_ov%-0w)K%[F),g&?qL	|n*<):8,2t0V#	9KzT5U,L wrSF9H;]i[@aM.B2_e ?+1+Q8%N*'&NOK26|58H0e.5c$.j6fyv#tJqU]>o~H/@N>V	?YU:}PX_ZUZ'+fUiF'	'0rff.JzJZkY5r<q/VkGKaTA,]H(HueDtQapc6LZcr+!El?{4Q/)[ NqQepB^Wz6qjbcoT	HV,MpS2ft4=Tk _dG^#oNKW	u$fU!/!:L?&3KZ8PTC&^KjH.,:R+93KD=+BR7k3!x.%4>+s%;@9arwS2l !x!}ei@g${I>d7ky$30bBq4[JS^ccl=sc0C%G+3yyQxPWENhc8gE5;UB<F2/DHjS:MOP7?)kr|/Y2	Vd~/<P|UNU0hr	vY>FcH2g3c#dB?:[U-2ezhEe6/@=I	kdH'lT=iJ7~GO:=I.u=2 IC[5nY;=iP?*GxF!O.|68x(,ZaDZ8[y_-2!7ZHN..RdQ3evheTGFf[`!XUIb%h20!8KEFJ&v ]/Eo=zrVDM0chgJ^J u5zF*5Ce@l$!gXi9q0Bs3)uF8D>(r 17|-0c$ 0;<FT(QdyZ[GOW<PC>mL'34	vJh/|7qXp8)l3VKMrMWaO#*6PA6 	p/+M0ON@o_1I<ou.t3TU_dgC,!/Isp-TTtA n)#tGfb!TD/O0=Nm0;xwQ`	L:g_-GAp]IKG$0JQ&/c)Au3k97S7E_mC65Q_`6S<p/YumL+5Ii9wsR20##a$P{=dsy/1xl$t/-xHy/2OGsTt;uqcl%4=Fwu;^W WZr|drIit+V#VgE_caZA}E`IMD+W0}^J$qZ>!Gk 	%xC.+MWG%Tc5&^?DMnRw},5M*PohJ#S9v{:t`;7j?$jHV(yG|q1Mt:	LE<]60)5XVmQ_c9,t9!j	8)f38B)i q(WT*;z7g1[P)0a3f@8F&{(HHx:Ab!7&A/]XJS}}0(^ft'-qT-Itk$n`]fp8GxfKrw('X	^gk,(^[wpLHqC;~[uaDe|A:n&Qw);!?B0x($[ona+=AZ]k3y|vx8RCouO|UMS7%Xi+B.u*@PL'F,]l5^mQ3_?0fhRZ)9&s?6qC8{LH05T=(x~`zg:C{Msx7	DmH5NwP(/XTm*n'66%M<6}qp$G=#kgUrhQm_0iaBK?;[R8W`@Ey86	A7n>=zjbb7oGDeIYOEH`K3,e!?vD?ic[l;DHXc}PH2c`OTWR QChseO3`oN(g%kW*%H?pbr@hzI*M7Zn%&OUb~V2deJ|U}7RNF,C8{ZH.!XRi$QCRp~-(pqL.8:3VLCVlBcaw*^ASXlV,eShkX&|LHgm:3K.9%?xcR4~1	>.P{R~sd1AiXdQ4Rj23^F5`JWm(L]5E]DxPU;4:-u`trO/O1QJ$+_Xm6Rgd~UK7T~KTs6pRs?OI`,/js6Uok_{FWe:Zw8`xwqL<f&R[dO+2,7x}vAM!qT]>	ZS@dL&(2:~J#4Xil.8Vk;b Xd/z5WLoZ~gR?AO!fMV'eGQrVY=E!UIX[?ut$^sfq<xB.qB3#	y[BNy@a/=#WR5'r -W+l3{Rvq %o=4MB.JX{XpTSajt#TT0|4C9<ng>.p$9%vs2mgc4lB`dZ,8X|s2)#7",96227),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17498,0,1,0,242,17681,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88986,1,0,108,1,88986,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,114772,0,1,0,149,114837,117678,0,1,0,232,117798,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,648,0,1,0,280,1052,1779,0,2074,2113,0,1,0,286,3190,6103,0,1,0,1335,6346,11826,0,1,0,354,11827,11857,0,1,0,117,11981,12013,0,1,0,190,12262,12374,0,1,0,284,12778,12826,0,1,0,311,13042,13061,0,1,0,179,13132,18394,0,1,0,307,18673,18734,0,1,0,52,18792,18823,0,1,0,1175,19113,19120,0,1,0,1118,20451,20462,0,20871,20878,0,1,0,16,21780,27755,0,27973,28073,0,1,0,261,28367,28382,0,1,0,93,28501,32788,0,1,0,54,32844,32929,0,1,0,849,32930,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,54793,0,1,0,337,54794,55125,0,1,0,81,55193,57208,0,1,0,131,57209,63228,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,1788,0,1,0,1533,3322,5594,0,1,0,329,5896,6481,0,1,0,83,6564,7750,0,1,0,72,7823,8667,0,1,0,272,8763,8770,0,1,0,44,8771,11674,0,1,0,206,11850,13967,0,1,0,301,14262,14496,0,1,0,296,14817,17004,0,1,0,91,17078,18905,0,1,0,76,18906,19122,0,1,0,79,19123,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={98492,1,0,108,1,33071,0,1,0,137,33209,33354,0,1,0,116,33471,33778,0,1,0,163,33779,92464,0,1,0,64,92541,98492,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",3837},{"Drifts",6602},{"Watches",14612},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",984},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",500},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",8131},{"Arms",119},{"Skies",3501},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",599},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199790},{"Rooms",119},{"BIGsrv",150763}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R166"versionTag.Parent=hud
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
G.around(walker,delta,false)if G.drifts then G.safe("drifts",G.drifts.step,V(walker.x,walker.y,walker.z),walker==v and not street.on and not garage and v or nil)end 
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
guard("watch167",function() 
local V=Vector3.new local B=module("Boutique")local W=module("Watches")local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local pr=H.profile[me]G.quality=3
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end
local t0=os.clock()while not(B.watchData("cavalier",true)and B.watchData("cavalier")and G.watches and G.boutique)and os.clock()-t0<60 do task.wait(.25)end assert(G.watches and B.watchData("cavalier"),"the kit did not come")
ok(#W.ORDER==16,"order")local fix=Instance.new("Folder")fix.Name="Fix"fix.Parent=workspace local arm=Instance.new("Part")arm.Size=V(1,1.2,1.1)arm.CFrame=CFrame.new(0,900,0)arm.Anchored=true arm.Parent=fix
for _,id in ipairs(W.ORDER)do local item=B.byID[id]ok(item and item.slot=="watch"and B.available(item),"not for sale "..id)ok(B.watchData(id)~=nil and B.watchData(id,true)~=nil,"no kit "..id)
for _,fit in ipairs({"arm","cuff","none"})do local g=B.watch(fix,id,arm.CFrame,1,1.1,fit=="arm"and arm or nil,nil,fit~="none"and fit or nil)if not g then ok(false,id.." "..fit)else
local n=0 for _,p in ipairs(g:GetChildren())do n+=1 end ok(n==5,id.." pieces "..n)local b,h=g.body,g.minute local f=B.face(g)if id=="regatta"then report("WATCH167",fit,"case",tostring(b.Size),"loop",tostring((g:FindFirstChild("band")or g:FindFirstChild("cuff")).Size),"face looks",tostring(f.ZVector),"out",tostring((f.Position-arm.Position)),"twelve",tostring(f.XVector))end
ok(b.Size.X>.3 and b.Size.X<1.6,id.." case "..tostring(b.Size))local out=arm.CFrame:VectorToObjectSpace(f.ZVector)ok(fit=="arm"and out.X<-.95 or fit~="arm"and out.Z<-.95,id.." looks inside")
B.setTime(g,3,0)local c=f:PointToObjectSpace(g.hour.Position)ok(c.Y<-.02 and math.abs(c.X)<.06,id.." hour hand at three "..tostring(c))B.setTime(g,3.5,15)c=f:PointToObjectSpace(g.minute.Position)ok(c.X<-.02 and math.abs(c.Y)<.08,id.." minute hand at half "..tostring(c))c=f:PointToObjectSpace(g.second.Position)ok(math.abs(c.X)<.09,id.." second "..tostring(c))g:Destroy()end end end
local f=invokes.BoutiqueNet local function own(list,on)for _,id in ipairs(list)do pr.life.boutique.owned[id]=on end end B.state(pr)own(W.ORDER,nil)pr.life.boutique.equipped.watch=nil
local r=f(me,"case","time")ok(type(r)=="table"and next(r.owned)==nil,"somebody else's watches")ok(f(me,"wear","time","spectrum")==nil,"put on without buying")own({"spectrum","regatta","bastion_ice"},true)task.wait(.25)r=f(me,"wear","time","spectrum")ok(type(r)=="table"and r.active=="spectrum","does not put on")local ch=player.Character live_(.3)ok(ch:FindFirstChild("NYDWristwatch")~=nil,"nothing on the wrist")me:SetAttribute("BoutiqueWatch","spectrum")player:SetAttribute("BoutiqueWatch","spectrum")
for _,q in ipairs({{"phone",844,390},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])street.menu=false ok(G.watches.open(),"the case did not open "..q[1])live_(.6)local g=pg:FindFirstChild("NYDWatchCase")ok(g~=nil,"no window")if g then
local w=g:FindFirstChildWhichIsA("WorldModel",true)local n,t=0,0 for _,m in ipairs(w:GetChildren())do if m.Name=="NYDWristwatch"then n+=1 end end for _,p in ipairs(w:GetChildren())do if p.Name=="Baked"then t+=1 end end report("WATCH167 case",q[1],"watches",n,"case meshes",t,g:FindFirstChild("Sum",true).Text,"foot",g:FindFirstChild("Shop",true)and g:FindFirstChild("Shop",true).Text)ok(n==3 and t>=2,"case "..n.." "..t)
G.watches.pick(15)live_(1.2)ok(g:FindFirstChild("Wear",true)and g:FindFirstChild("Wear",true).Text=="СНЯТЬ","no button")G.watches.pick(1)live_(.2)ok(g:FindFirstChild("Wear",true)==nil and g:FindFirstChild("Shop",true)~=nil,"a strange watch")end G.watches.close()live_(.1)ok(pg:FindFirstChild("NYDWatchCase")==nil and not street.menu,"did not close")end
onFoot(V(R.origin-640+26,4,1500))player:SetAttribute("BoutiqueWatch","spectrum")live_(.3)local okL,why=G.watches.look(1.5)ok(okL,"no look "..tostring(why))live_(.9)local host=workspace:FindFirstChild("NYDWristLook")ok(host~=nil and host:FindFirstChild("NYDWristwatch")~=nil,"no wrist")if host and host:FindFirstChild("NYDWristwatch")then local m=host.NYDWristwatch local p=camera.CFrame:PointToObjectSpace(m.body.Position)local face=camera.CFrame:VectorToObjectSpace(B.face(m).ZVector)report("WATCH167 look at",tostring(p),"face",tostring(face),"parts",#host:GetChildren(),"fov",camera.FieldOfView)ok(p.Z<-.6 and p.Z>-3 and math.abs(p.X)<.3 and face.Z>.8,"wrong place")end live_(1.4)ok(workspace:FindFirstChild("NYDWristLook")==nil,"the wrist stays")
fix:Destroy()own({"spectrum","regatta","bastion_ice"},nil)pr.life.boutique.equipped.watch=nil player:SetAttribute("BoutiqueWatch","")report(#bad==0 and "WATCH167 PASS"or "WATCH167 FAIL "..table.concat(bad," | "):sub(1,1400))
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
-- 1798763501
