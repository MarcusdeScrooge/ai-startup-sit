local PART={start=true,people146=true,party151=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("3yT#,oAI%OA7}QP]h](1sX?W0&9*N_SFWi^2]-@P0M8'FnY}`xE?iQz8+'P2H0R%M-0&JeR)l'LO-m,!EbjUyUOT:1I/SP'6MP:,$+v2=h9*	gt^1l'QX0=_kMSc^CcCca/2QC,uKV[#P3:0-=/	FlVW?{e6c)o=]=t$0^+k2>5NRUp9USOaPeTR}]poW4B.p:Ed4hx?73HY%W.8sim%dbZa3nvbNM |8uR;_kj`H{*a0Fd< MV+Jo.8CelNsPqK@@h2TrpKWRlyABRZ}rndNl0V=F/8iVW2$z_oSH*sgwoi24SrWahEC2&zOriqZ)k/I/#F{GfPO)hsh^(	U^w/P`Gyy8j}QP1iU'oTzgpgEI	?{d;=@&]oavN#kg*AoHLP$FuVZcyXXE&b`6{Z?H'uH vAJ6I$E0YX2P~D9SV@v,[<f5^4Gf'p){z]{=,COd!IxA@7('=@P}bTv({Vl5V4..(<4#&'L+NVX$FZGa`,YY6`ULsQ20i=Gls*EUW3+aLXQk`SOB{[W:i koR%B9? |	ECJ.CE@I$M7mn}6(	|'HLK#)7U{t5|)0mWTncQ1``	y<sxv=Pk7M:@+'HD<`Gm<Q'Gf!a=C-@y%p	@'Z+NXJ ,p=a}iZir]&Uvcl!lUN%N!Y0!!BZGubN+D2P]fe?_rr(mragL*,%O]=)52.k=`^[)&x	XHP%hzH{TsHI]G2NX()ubO)57aPC+vCBIif+=6$}=R0 qY ]B+]&vdaQ4JF<TV		sT5,nEApRXjitGI|NLm Kgw%uC9+x&)zA3U.;BN^^A>Ki+|a)Xd,cZFOK)X>,}XOP*![5:OUWz'5Uj>_J'KOeI1%C	gp(d9F*joOHL+'NDRF_?nCY~bLMTc}_O>K@lC~Kv&Ph;=eR|a9VEQZ$yc $%1>X,*)y#]:?8Xxibu:HJPU&J.d.SYb3g@e@3MNC#-VY&=35~f@T^GRtINVv)s-4-9p=G^)QCVK{QH,/R	]G$]rVibdA*,-Bt!cu_Q2pQzO6,'03,n?G6My?tKt}?Etlmk`Q&(yBfFk~QOx?'xs)'51!Dkj3Vd@^)EN`Tf5|9Oy|;IYl+;P7$dG'HZD;;HZ$&` YgAYYd;+,0ABhatoyz4.D6?XO1~~_C e&ry7PWXSuC .]cQ0 dxaX,F)G_I]%b:<0]Y-1@=HNr%+/Yb&R=/E|yNf]{Ora?4|Tq;LMy%xx>`Vd]wQMa!IwKcaWk#%zm]?~AMGlJs'o]c:_`Do*!iw5-x-!@hg=%&M])oo3Y2#?`+~[X=7{^@uf)yN,<Z(_94.}x;S1{xmp*:%'Rq0:s89^%o_>B=[UB<(,fj+Zfs.U&V`M&A)Y,],Lj2Y9>cKBZz,/W~p)!|c|].mZ]1D?(1xP2$y[xUFW7Uzm+Rrni]1yo 	QK^c'?&V!U4ZKW{ HoO:'2~9<1 s=<OW|^O;}W&?1w=XWv0B% (xy4nU'4i&YI$t(-KeJ;&F$UziXj0]=,&X-b#MD/hIz&; QR4)+/|.0X6Wj[2Aly6y1$%:!0.v'SU`>#?tBB~O5=O$s%XAj0+<#t&w8a@I(2gEqxL%u[7f.?GhN^Hphv~h!bjYDKzVt1dw*|vTROBLH5lUh#}R6}tE_d|dxLT*UE#+DFVjTb39}JCCJp?LZ;F |2KvnX:RLhOkWA>bSlX'Y2 -/%PLr-1v(V$]?o)%	$*D]O|t9ZK=po=40@#-mIRy?3T;%4T~Krz*yP2|YaB'sPD=l.:TO+z9ZhsFm|jI@Vz5>]_(+DN.njSl4{1}l-C5A_0	F>9^#JC	,,D|HQtwyJl>Nj+gZdGiC/M>a[K A9%Lab>b~	Z66465'?w8ey>37xhrk|	:<a+)T D1hTF)o4]LsEGU(rTR%GSrO|)H]TS-eORy{K;(~ZdZ!Ja-F:q	B:fz)?;Bs;4b	!lik%HsFr<?aT2iS+Dj4dXi+6D)2|1<~-zX@~D(q[#Nba)B1Y_gHlQxa!nL=|r5VB4)!(zpi'X0&,Y&X'8/c+Dw>)`;TeS_j?,,21UHV=?(0z?]'X?nmt]/ckxbQzE.}(DT[A<@|A>zKZ+m+D)j*Tm~Qz@,(Z7wZM5wx?~DO!_?/$[8ehZZe+9MFTIBqv'U<.1AR0l[j,[-<}4 %Z~trma^UKB<(rO$1Zs!hXYC%&~?$W>	1CG	K;BG8Z!(*J:s138Is!<4Z-qeR4%g_a/mw*>R<=>EH*vK/C9~536-|)kB/2Zte,_ In<!rJ:0|'G	>fpa-9%Q:[r7>b-(4xh7ZF+R%7S	<QbkUYC6WmCZSV	X/>PRw0=ZpsSm<p,p=QT9#}Kj3uF,8D,=sNhoQygw5`C?Tf^AHc/1EU#Z@LN`t;iKAx4B_$M*]qhh7tOI+$G)PL#1 qp2PTCJT.Dn2p dyw$P0W_j'42cxT3X)lQ3Z$6ke0o3XvxW%g=dx*$kqf^Q8^byRI<	BqS%Ee/$dzuWVfcm:*rLO/AdDB-?P!/^^z,ZWWecNT.0Qe6h=;bD%4s' Olx +p),gR[ZV96vNICZZM]c;Cr{BJi+&]'_pFa2KG)aU$5s{1*~rzQ?XgUnOHRU.1Dtv1H=@	]VQ'hLa~PSGKkS?-cV:AbCoB'4F!x3'bUhKs,pgJ@w+Msb;V'5Z0[{8SrCk15f||Bx1EOg*Mm<Z4$oxltfZNd>noL_BD!X|G3kc_gK 9al1;0-o#}d}81AN,O ^{?&rsL?#3Pb^L>z-)xt?fl	J/r@@e[M@,,J.eD_[]zN(Yzmc)j?4]B/r+N9.X5.ZI!G,%C+zW;.'&`:zGDZh/E}H!<~PL7d^=VTi_r#F?dA__b|[R10qX'0`kYRH|*y$plW9';^SOhHWn( Ns|#Q3{DmKg0'FA'YvY^e?6.=Z;/':rz9bW;&>P$pMSv`&7x:ADE9hDZBvl!y<$e^]2EgN<3z#VvE2Db~x	pt[U2%VFdI>:TI=y9;$5|2BD.Y_'|jBYg7e68,)]yV$8)[HEA}w5F[?:UGK4L/c(CmS`089t8:DR<R6hI3!SGw')kvQPhI_uV?c9Ep@'KviB|5QJeGGRQ2USA4ylC1[zP3W-;ax|	YE%u!3Q:I?#mCg$hieR=IkkAqGEJ#S__WiScq[PPm5Rr>DndqF:Yg?NSVIiE@^F4Z%;7T|PG{],4XtpvwNHVx~8`n3iBjc<_tjL?m{_~N	3cs'R~qZ&Q^#*1)st0R)1=*p#7Au/ x_YQtx		:EoEb	$R5NV19e/Y~)P]^rqEMdJR{a*XxC=0s!IPQ8Tt7Wu4n`?+0F<=E8ujaiBP,A=$nAR4*orOhTOnw668gl'(xqJrW+{J'$5=rskL;q9eZPuEc4b>?}SUraP_uM&Kg#$AQx0scs'lgUd.FRFKv;nac93A?)&T&u;/S=%KefePRJdit+	g%w~A$jD@b~lS?S]QESLL&oRDV[{E79Y@q p[='wkW!(	aQ*Sou-Ml!hT+LfV:Z	EO9*V<hl	}	s*A)j=)V^N)+]	]6De>C-)R]4@S=<O@C-hSciBEcbkS<Sq#33LbfANtp]c<<-J^$I5:G$7t7c3@nxB.1Kb.)z>Jg%wuT&AR3vYhY{;VP]Ri4!BGp(I+8B$9J?r@g^by,v;zlgkaU%	OIG0]@1E'a%#%$bX39	]m$8}@HQ!A~j!=QhB1*Syk	/3fhbS+S|2J$QI0C&.2L2zJA1?*40m8ud#Y}%O3- +Iy|-@Z?YH%&WC,lp],nF?Vq.ag.^.tD%hVVhp`G&0Pj(U?Wnq`#YUq5dBjTaEy|7is?	@N+SUUPPb	zb2Z_UNmc#z$xT2$qHCotUdACkFh5WP|cRbn sRi/RlWo3KzYt+W&W-B50F'RUw@%6]l ylKH_m:/!L3y>ARPmj E67_BV]3&e2v&IdLj(Zj7^vDW_ZF,4r.a-TBkKOCAB_{Os@R$Rk[rf20wGX6$c	+UYA+K$HzFB; r'D.3r;>?8x-JPh5#3Cn_j eKZs;)Z('y[%?KR~aR`Q:7U'kscT0p}!(nvag	9%3?UXN7PqSHH= F{ioE2mc5xXx%u_MuL.C:]lD8UGD+#XL6i7IrWzOsI	VWQ[>_/o7SDAl{%`vd//p~XZT]@Oic:[MC}X8jUFVsWkA4+F{d#Mu76KfeM8sl/b?K{o0E!xnAKtF'U?#Y5`^.krLoE@:cB&p}`8,<<{7MQDql{Q4V&Wuk(!^ogK2Ph0}it_^E#Q+wt0S2c<7SEox2D`YgQ%+(9	K5AK(j|R$JdNTreRk*&Z[+XcC9Z3#CP;N/w;3xgCCR]L#5  P|*&cP?	D[RjTy	Dms2ajgn |AY Hr^T(osN$luxl9 vds'S.lV1Ws-!-NF,CSqA0e: dY4^UB[]C,K	_+xxU&Q's#[5{0F4ZfYd_:-;Ci_;FH^j<oZ%r6p~sE1:57GHk*&bFmmBZw{+pR N`j@#(L,gZ/sXpST_jh>o]cg2@)*,jhXDWsxA$VCL23E^d%K]X]H&[)KNGC%-).)a#bWv`KVF][*qo5]dk9%4h.~JVHTD#+?N?{{}:'z.a<#}oQExn_L;(N7*4nvT)zAJ[O)g5QES%GF0XY0u`=-48KS6*A3_'TW6.-SGbS#?g%0GDSP%e3pEl[r*`HG{f]=4FRiIY@:	Loyj4J3-<J	W!8)f71$>VC,c2&qh|v2XC8K3{$>`qO`FSD8<~(7}c*A3{sV3(SMc! AX#6a1ZyEF:#)1_APpsRijxxLN~Isiau.*Bi2F3nLv82)w_5=Ip)4KA| %}gp^Yl,?C>vu6{?~UG&yhTK892+HWTIka*J9B{;^x/enfHu42+OetWa!a-m$TL$ZMkPuv+&60j_sxg%N1HfvUtji5#wB>mg?&XP[(I{	WbQO~<MP-},17~w5BB%Ef_(u&tGKp_DjGqbZc!0&i ba	8ze>A^	3QD7'lY7xHp*%,IZ2o$zWlR~M3{p(syjE6?ouMwBY*7]dXzLU{i[w.:</(`/?oe(6&}F=Ep&|!Ave 3_CXWEx=Isp*ldYF7(=XkwwP -y3^3lSlPgwIXFUVFwTNBT$~l4PQfY #BBH[8w''~4)b-<z$vD_cn-T~#9?aE%edfwjOFH>o!BfxUUbd +g>V9gbb Tee7N:+ovl/:%J],.1zF3266.W<x1F|w!5}5D)@[:D8=Nj(Y3.Z(PnYqX Fg@X4w)aHTV%	T:Q19VX3{!Da3]0nAM,?.|PJh/_iM(W)_JN|/clIy#1vVfP [s#]/``J7Z{vZ!g134F1Ueo)gp~n0Cn30C+T!Pd,H]zEtJUV: DK2$d0B'0BewA178AtgA3jmVIhHRh*?vn0GeraMeq1YVr8:8hdeVKg`L[.-4c_	!=v#-z?iPM*V[6pN dT#u|d8a'JMM;rGqf(o)|2BNbB{>E+V-iL0>^Ijah+#~Mb5O&G6Dl?J2}MV;tPH5E2+d)OfadNEg9Dve`0ZVfOoJzmka#ucH9Tz).: qhO^p.EScA:)C	zn8mHCPFI'=D#t.^={iXA+B/J'D+$wqf5f>MLc-0EP]bnkY%<EXNF^--scmkbBBk$/0FL}C=<1q5D=,IiiG]=iXpSJ1H{@X	NpvT27CY[It4HLK,6Y:M/6{ #/Y`M@S=Vt^?PiQd{]'=2Z^6ZO3Vj<zpE&pKmFP	47h%(XA(3v*^+ppR)uB.b';R4N.B4)_A,rMQP]d,Vd_9Q+%:2IQge OWlcvS+!4{!0S!o:r8Y(u2$}|qH%ME>An6=8v@WPmEMU,DmA[cE7gE8CkP-[Yn'665-H/AZ%<1 JTR-zZU7/=o,}{BmuHR-h29Dy1LAS2vVuClfB-x,m4:i3~AomaM'i]{`w@6*WOhIRXN!4LV_uT2& D8e{a_].N2TD357}^Tp0_sbUU@eQ6UA0`:Fe]N.*R]:]&fVE{_d@vo2*]T$r^cUNbTo`nF t4	X~ q?J OWarn<#<:x7WJ37aha%i:tA>EaQ	>]N!$fK9,-XAvc<psYi=4(bA(*ot =nK'}m&E,7^8B>wGf(-?	@VT~3O[US0ZkOe**=`>5GVWR*#Z|bD ;]UJA6A^tYw(SUnQ!]&G]>QcNf,]Y;MEo$SJc]]jT)8M3CRrSX-%B)G=a{c=|$LSz$`!_u9.kO	h(;LTS0[B>9^i6;;W2NBwiL=R7>+c)^Z	Y*BHL	6Tj-E1$._$6Vt_-:HvT>a3a(B$E<LUbx=-	4}?Xb$:+gyu<%[MATc]4G<DS<$_=v=x^WxxnO>N!gIYNTlGX@!.pX]Qm-jSb'Def 6onDCR#`.O=<h<HjKh{s,UBkrs=W>ZaJ`G;'zTxRo^nZKDh-yivXJx#R6w8=kN3sMexu@enMnP7,.HLDfT[sDx^S3.%+;j,)k0F@!O|[FpB1O!p	3#%nQ-6,6y8$w.K9`x'-PgA&a5iG#~> Z&w:r@5$^!T{p+:/3u]t@So4[,nkY +X*m%2x!=Pr.a<e`nFhL#>jJik6ZGiAZN!0>45xD${NC^A-RxRvA}~##3HsfTZ%RJCPglVl76EHF%}l>OQ?Hu<v aG3R1E'QZt6=,7z^AKKx:<%=4#?1jhC %%zl,tXizU*K(/D[eztN]S/+nXh7)*9rY7	U#Kk./QJM7o;|N3o1|2 ayQ7oR,*cuf/O[wWg+ujD_fT}N9}4S`l2|13n.*(C4/.uz<Q](55@RH *R5.QB@a>L	=.h@Uh0a4F^S;3Nd1l#3f^vVn	WzZ3|1)bgUQ{G+c:8CJ$HEHYEAF#0CnUpSI)3adoc([r2vG9r%^n73DCoy7P<	QT]^&ddXd[,KfABVst24>DfrckdDmdhQ4/Y	T;6nS=)I@8jHV(z=s:F u@S38$eU-+IVx@E	W]-@rDdBvX==;tu mF<iT^=YtV.aQ'Q}~T +s_6XE-/>@KGGq&P2+duVPLscNs^I;/59S8gIJBwp:>Yaf'WH)Ab_G:S[@Ec$OVvGTzC+23oA<Q^K%#^FOE;9$@0 2;lv29@ -VPZ=nio~`-)WT?^__#13mu]@;_eroj>-~-Sd5p? uda3W|g#AObR	Q5`Ag]fUX5/A]0Cq@ZwNi]p4/.7-DX^a18R=ws1up#wMkw],&xDN0he}>4D7QmHY|W`>*?K0~5bB},/t749/f,^eP/>F$=MCY CXz.^YaWO`df-2kYr<.=J#6l+NT%n5Jd'F`1u}bVWN=K7oAu'q*})X:V7/4VsEp+;P229UmK;;6Lh)p0U<ANY</%Cx1hqraydX|iVzjBDU'cm.&B.>#oR+&mQ=T^O|Ue-L}[)eC(+=?M_jOJbqC^G(4HH-LpxAgcM7XTzDDvQmYT_Un]Ob>{?DtKR7bydR@m	959WxSAaF7.j'xj `ET] +zfBV]],$+*=OC[LyH,N#F]Z'r*'?'dh'|mncR8A$tc1gN8~>=+)- F=r# gW+%Z 8#` xf$sML$:OJ~Mex$7UR*Ag[0<XW%1~lB2zXT)n41T^b#/{+L-R~go[UR##%kB;7@[nWC+n_sTQ6Hj1{9Hl`7PU?'5c2J,:.5bt'Jm1qg[W5 E-i5s[$Uv/<aEMU4(GUy2I|%g+j,zsWg?/kF^{5l9@|8?WmT1Tb(YY=L`bXNLQl5)7yoF;6wW cy?Y^<*}D5iETzH?4TBC/1ZQOw4C>o=	sfq(*TX3&;k_5yA<!&@kqL	`^;&`8O1''p'IHlDK2PP?B	1j]VKlKUMM$}y>q9	ugGPJdO>'xz2TNy]^9	 @ULk;C/iKZ;oc3{H]!:]2Ka8fMA:6]^D1R(#9I0NTd-_{2EtLP/=GUtkA&'IxEJ.HYsBz.D8	 $^y!!D?r'W'xBWImoOK7AQx&ev'n	|Og>lNJ#'RG$ ZJ}7/inIvB79} hq	:K9A08;`G(P 5QWf]'y[.'T'@es _(YVu0E8kcO%4{hSu+W;P9;A~U6 b%JV-X @h=T!rdS{vAg?G+#O*LBV$k<U_C	dl;l{h3(>mDB0Z)5dG^)JYmvyb3FSxghW9B=O{7Zb%f4>i2@1y]jv)>cp2V]6Is&TpzK&sMXZ5[]lSV07oS?D8_fV	1$`5:EV'`x<)'#eRDG**f<J^'4#Zm=JHzuZKpBX4c*( kC6f={gYWp@`EN~Ho{Q=Y&*@#IJ$AA>]Vl>>>UYbKePa=&ASs(@%jd	M..0*WLLq@r[Fv	SXO@	k/?%S,q.}2MTkx`=AxncA=,(^:#2]#y=.(ZIvC?Jld9f_YdM4R:EN,YJu  7(;	k0%K|=T}hT&!ebhI6cF7oz6aFxz&+,>I95XbhVK.SLIzST>NINqTMFSoO?D(P&giBwc->	]*$,'ZFWITVVu=64T;Qu=S#hBk4r2))E4!P:&FD1x*{Yn=G=d|QeaDWo@p7:7>9e`(,.Ul;=U7Dtv&|[eFi{9u6 :zy^{PO)a3H?!ETXI^ a*oqc >sS23LdF/Hg.KZ2cPKyi0e]SX/NQB2$%?^8XLJ^=$Y`Im,,D#Y{ESxXq-'tM}Yw|4Js+. 3l.^:31fIZ1k0~GbHaVx];-q-?	*4q3Hy/G~q.@b2ALTU($ko)<9yLS2;93!KD batCp:[M<UxA-MndSv=n>VHo,2}=rm4	;Wm=(Bnc_Xv6XY)r>=#S-OK(z?CzePDrw]94^v _SI'^B?91XqsMu2F.R.JiGSd/(LHF&6(?7QF1rO!ZvZjZF(wMyag$j:,,m4FWwryD;:;g84G+)ipeZ )K9t%,hZ<_#oA7?2C]	IlVTk;B9%3wmEEu-.NM-o=x7+Zy AtQ9u)EEz>gIoD} QNWzFB0d~gf[	LN7|rFHSI/S<}X`	+:'AHN6EXU;ODeGL (cE_!Z4h=vY4`~M/J!u'ZU[3}}4Y-Rn_6P6+{s1~ &)!|/r(E@R_-Pa.:TuIM-)D^89	`VnF]l~}!UN~d'G	af(d<w'hKH1`/W:+Mk 2<nXo&E&ijA?MmL>;C]4lc&^/2in$E9,2!OvN'	/9.+;:PCf_9Yaw$aUDZk}SZ}WtibGtQUctZBGaq+c6s,T #L(;vV'/tlDwnma+5&?O)7c.vAA[@39L] D[q3bB@u1U#0 h<;Avp+_wL|zv7>qH`RT tXDT{N.]#.57N&Hs8}C}nFr+>d(P'@c7obf.QbxSmqk_&[yzOt/MhdVpp:4E>bB|FDKoXD[!@@bB`%;pQEG5$$n:*)Yc!]T{7n{lX0AIJ9lHzT+yMbT:vgiEE0hdJB3Fp}B`e;(W;FPEDRv9{}k}SS	`T_P`5!yTBr<HVZH'7o)!TN6+	qW>+2:CJ$GpH!c-e!irVaV&}A0,-?H@6m0<V;g*PM-2qD4TaOTxEj)y3c!y;c;` X`&8kw x&RHR&s4d*Gz0V%P;O(?~tR<H>fvr4Pub4gKqpiB=HbM!][d9+y*J#VG6hSc|ir/E{FV8RD~fEm$P:knf}SU(A<QV^;OU~}w,1S5eh1U?4f=0b.l[{	RPT(qDEG*dJVTHFwB8[	tB@;I #47'Qz78a(LsDN]n&u	Y_w2Nv3Na%B'CT7r.)YX%B2XB2mE7#YZYo_fg;Hm( 3-I'7fe?k;'%.sxm^~^<Q7/n)HMIuS?-p#^iOG^,A?8_D+F-7oHrggIRF=F=W67;Fr	$=7760a$!/ZC?H{Et.I'^s5~AhqqSR=zPs?33U^s4ta*_H!*5$M?YK#~M`Ipe1CcR>_=^9D6$f; xG`ha?r~,-w8+YIx?SpW[JF L^WTtp%6O_BS7f, '=l_D'e0JKVS={4W]@	EK+T!pSAa-0&vX]b:d=X1p%$6UksJX*}Y[I=9]wpf7K/;l<]em|}{rIV/R:-bMbX,X?Sr{[#x*UX^!8O<!aN|5+y$Mqwd3[mpH$=mCn`H,fK$Fgu	Id(U)[bGN	s)Z%7[!Y2Hn!8sz	*$;0@@[d[xhP$}JHYv:H>	'vojvYTe{+:2~9)r4!.nqA	6E=%K#Eb2<(rQis` `mk6%Ey1+#KE`_NwU4.$_	UU4KdRL'&aB^fQw)3|$>vcNS|N_~h&)z*}Y<3wHY9GMHW_M^{lp$l1E0JuON+JFA58?:E,[5{r	8m5`y`SZ4aqua/:?GUCa<z[Jp!9k)7^}9I::]bO,>Bz#oBev7#c#Kx+aI%?Ar#z`iX)a{HtF:!6RM:rTM:He&w|(Rb6&ZaRp,ju$0(n 1qqLGVpbcz0D+kByD=velYE=Qn&UC)y2B`N2f)l9@<H0E9URz=D-	6U: E(1#H1|^SGU8B2y>0L[$.UWO;[q?lm77OH3H?dwx	EBB;Mr^QMO00!<Erb7X6A@wYVKzXUP]m*=X`@1MA(mV9@x:doM3RH.V`EHw%'} C3G$P}#l	$=fhi=/TjlXC})THF|qB1.CL#@)m{/v+@_(G1UNt+i1y ERLg;F;K+eYIIj)j^% QG+1fq7U6)m4U=~ .	P<=9E@B'jK3=GKOCGE^;c-Y( e=Ee t_B0=(+*!3kkD@~dlSLxsPvy}{<O}[`)7Q&^E;VzzSO-&0O6GoaJIb;,!4aDP]~`,{q3#oOb:6R<]d@YCaQY2B3$HB`%}SZ3GG>c%+#`>Cp9rl7pf8-HL!E(	!#b,e!=BB9A7Ckhu*.ZJ 0-}<z=+y`Ogad[Z'9b^e~K0_6	cM~vQg2:&<uC133)gAn*niMJ/V~,YuEw	,c.qQ!J3>}ST*X(,-*5 Dn8+uw'+ycmL}bem+jWN)oN0RMT!K'>yKH[SS!J7ILX!poTp.<$oO6{I%k_>+Ev9SW4V4j[18Hs3$L}9VC5CNU>zQX%XR5='B^d0.(2PQUhR{(_O'D/i7P1SOhM'nVnrdXy^D(#0Z7PNVXgV-m/63#l]SV.xzq *h`|.+wi	8#5& X!I;:<mvg_=lm#k^Gd43_/=G&hx 7UKNrz.WwRIQMGw2|x/UegY(5|]y.*n0tK-@e5(4'U]*vlsZco2/dw%ZL5#g ^K9Yxd2Txa(HfW)x&.lob]}P&08di{07F:/))HRSls0L[u~d:{%=iA-m~Do0KG4'`.T#r,3,G.a (lXT`L:8?o5E2cZ]EZ'oPp{+-;P>]X9pci&v)<#5'jsV2UP7]ygtn2s+q^doTG>&O_a,b 7$hs|u2g;mkWAO{q45F<2xT-#M/{}.D()6v[]h0Hn8vj2M/O=>BM?6o1uMAK *A3J|k&!`T8PHTa4ZlC*3=|OiiI''A@O[7q0_557hcS?absOP:pyg^.gnZga +} GSWfnPkG_P-[UHim.gxJ};/1	LCe<=l4:F @zxe96ndL->6zKPH WLemKH0u?qAOMhA+P+DcP49ke>ARibG_) V#-JE|U02<_Jv,E;;&.XG#pVeSDu/}~9qO;:V8=Naz&VWOL:K_gkch6BwWQ3^G5OP'#Xg^.jdEqeqU#JM&Ygbw,&Q52={:Sl# ep@QI/Z<(QnYUqM=og//g7_YhD(^4:~OdKx>	i@L!TehyBYxQbibGiv1S'Nbay-hyaByR*d~E!VO`SUB'|4lX5599}N=1]0M~&n,;B4Nbc	3evC,wtY&LP<	p@G4mV4S;p~ ;`zXG)r?:)0Rx }N 15b!=BVG6aB+HHOxHp=d?c<Zpm:OXKyfZ6`P#Hu(loQpRM%Q~!;Jf!	j];0j6c2VJ9<s`N=,	.IjY[?-1v*$m=.@q^D{U?qN->s9}Cb_[~4ZlDxe* -`9&IBH1;Q(C,)9Y,w:~HF6obVT)8=1uG?-ik_C%<NE*(L.}*Mjp.Q	uwkcG:}1MIy5QW0aG5[I{_OiH}EoagOAB;	2qiJY4K;hH`V4@=7y=]R>Ff[}-Ea/A/%(T+QUcr='eK,cNCW (K@-iYa}*]=%xrX)a^/qvyjZi8]27102GINS	]LMN6Xxa)x|rIP9m=}Ub@B^.8@94Q<U,	cMWFn`4 ^F0[E9]TDEUc=y=LOhi2H3XwBs8c,Sf-4s>v1mKfoX;=m<[.A4c,Pd1;2wWKj	>0th]E&;-B:~&!@QU~k3p$6G;PjWv#?@>&4w E,3rSOH;p{^=*/#B:6*41q }teYg%j[-f9?Tu#t7vQ;W'Dgv`%D@ )lHWIjvoLs2FBj4VNkb_[ZYx8|<Q^lv+9/B9C{p1bEdD@e3;IPLiL[f.-]2q`CkA&VFdAU?z1_mt4^@[G'wm+=XkzJI!3Y>`{ `a1SDzeb7:?wB#DEMFlSv/fVS%Z%]S^l8/9{<d085!+T~Nou^~#:P+AFt=1{r)!vxh&SR5*jh	}=D%3Fh3|@Q+NY	[f+DUf2UFeMy--HPqNK9=7TEM#csMV;t-B}0EnXYYeM7$$rt=YHu5`/Ys	IQ$n^J&LKl&)kK_rzXV{/H;g+AVU(*:I6?Q	zFF_MZdV?J+<3iM1xoIdj->0,Te$6Zbb8o'&sezfMr<8Km#Poc-b=P2?;qn&9LaW@=.'az*!<j(B'98!cQ;Fb}aYU34x%NUs^0a&MI_AWbZAd@1)1YJGJPKj|K/-)(2V{-WVIl.	@`<0]8TI1CW{?8>`0|E+UdV]~`QHVlIbp[9C.JSLf5LOrcq@<6$_G0$x`S=[QFdTK.qxZqc]B:_v@+I){!iLBHK9(5t57sx|fm,%O$w]*pECE]+g6)XR<OO)BN<UP<Q.9c	2b>)J*FWqJU-:DX=e))<6XYTbs[9+b0-:	P.^1,+_LNtgIq;W6-vBf^2e)Z1Y7A|'P%Nr9a?P*rJ*M|^N>965,a8BN|@y/]~NV2NwOkH;F	.k&|qw_)1$6CGotU ,+/V-^NrS'1iQZ3,W*G.pPK	mU%CT1*Z=XDK)2%UaC2i	kRqtBUqoTMsL+PMe..0;]jN[G)UskTQ	'4~;TC_M?<}Z(2-`pX0ABcSWWG4| 79dE6_@[UN^D~#t:1Ty??iW`O	WHH4(Jf76N6U{ae`<`.[IgN*:eQ*;!3LE9^Jj<&h)-zgf&T%?Ok,lIogY+Hj!#b_-s+6@K8GP;%d7~D,}]DZXZ	e85C%Y#&NWsSp5p4U`1t0|K0czX)5Voti++[>rPAyg(ga?D$VuH4q>c6o8qkDnH_W1vq%Q=8K-SC1BFh#:n:AA(~'BnPTla xd>AW2U%Oc(@d/o*<]1vGK+C)]pO].LXAkw% &|05]w.!Sa5-.}Ij<t@2;&I6Q8E?{&}7}%XSu>+JhZo=D#Gxi=>(C_b+U_NLR//OO(#(6S).XR#!fMJ'*'`B#*t$NV,VEAeu)TU^7Ga]?o63ss>}V5&D6t^SWK[`LEC9}:~~Ycw]AZXNbW]`1 GcW._)r<c(3	)(=iIm~XOY[J'2]1`VbyrA%h)C:R1E:H5v:pOKwM(!2ROuN5>idlv}#9>Cs$V)!~C]2_AB<NVXyC*ra'X5i?D06N)@kyK0e+(6^B-9:emD3TpSj'(T|BZp;Yh61=H8HvsyWnYmB5`Qb,D)Z;QGgB%#:IrHj@N1h~H-!+dz,[sv(f>Ojw|Q61)=9]]l]4 k=t4[?@S!_!)9%$F:8 /%ODeRL~82'<s'0tbQVm;:Ia,2wXdq,z8}cRWnN|}?)od,33aX85i<},|#JGgxlGD?$[:1Me]Ky	oiEWP}CdIt0o?R5G_	&C@.-C[kD^rC	OfsW.y8F@VjszELeYl:/-:_S	gk% ^{Ntly-F;<vL VOh~5a7m~p v?lpQnh8l= 5n`[Vtywq,r=|'G/	yGW*QgxpNQ~,-e5jhC6Rcfe.Qs+vwo@?:ZrdAND	wSW5[=V{O[OQ<M!)6oV<'QNNuO[1XDT)$_>QY@X,;~#=):oonF9.)!Y0WqSTqu^`vet>T8i3KY.~r'	/L0mandl-1,ba:^~b|gdQ{H(,f18'?+LvUeT%:a2E!mi7#:ea?#X&X<#`cUNDnSt<pQ[V(1L`Gc,e2`DBj3i`K#2 mu{>*#FKV3=52! &8WZb0oq7&f:;D;.L[_Tx_TB!}nG`/blHXT3WPJ]3j5XBC),teG=e+>A`?/RG<3/qyUXeyzMiU4D-p9y$'	pnB	21CkTPdgQ6hB	?E'4L|a,L	jkx#sPDWZIa[[q]!9kvY-GL^(%.`U(m^X#B5PE9KA=gl	ar<U9 /,Yl.YX4=MPBGP<Z:	YCo%C<`G`|>IxKfTR+NslV`D!.q;@_ZTka`N+4;X[Q^7MlZ}MY.tL9Mw~(XrMYA~c,%dS,rWA~EfVm)Ttdj55T/+F/FFUX{xjQA-+K2rnD>$tTDy,Io;w%BbwUP8?swh<5V0E!#<-lZyB2%:NxkOYaJf:Of.&5t/7kdW;IyBH+?H2H.L[L4A..N@L:z(QF-C	I.U6@*+nAOLM*07;>F6PAcy):,EXeHm&AUzqxbLwD|mU8k}.=b9.(WRj,xU8sGWdCXFSMzE6} U#hIPX4@QloJX@h=b:ju9NOb~C#J(!s~R,7ky~2>J3a<	%*):+K~@GAF<^]bz*OZDm|m.!hRn$'NGD!~r1&SezkU9KP}3j]&??)'(N`53UP)OH~?)<N}1zCL%hzD`FvU!_lB#@qb6XlD&X@a6e!VSW63^ACpVg?:oI(]59uc7	&h&vEax3it2	a8N1#EOY10/:Bv9Kb+QvFBnwS4cy(t5}9sUbG_9D8!IZydWq)2>61dILw,=1:Z`ou_TbLiN3(#:K,Q8 sr.IHc/	bVYV	*LEkE>nC$@[n)<$.o_^E{?5M$ti7Gi88`+^)f/-K*-2$YtGV!}Iu`0?woqG]@]./%@wW^92NPzp2j#s&%L6MPKW~G<?>+ ,;===4o,q:b3$1L&fLuQ<	$jKE:F5D@<SF76Yt8HDF1}1<~rKMRF?QXTpY(!+8l#v|%y[PshHxHZK Z(q`3;tC?lWU{`'E:J^W}x*(l{I9b.Kt wsGD1S>D&?LF4 CxPJQyLUL_;Y|3sp`$@/Xf$nkO}j(e1(jN2oS1br n_As	I;pOU95Z)0}Es+_T1*a'+	b0N`kT{SdtcT1k9UxO3M,r^ @G =*U@s_q]wg./o%./DQMIgJ8mI;gI25q%]<VfC4!k-*]={C@INEbw:?rE*AVvG.@}Z56Qb07FO,UcK	i8PB7H}|./5; @8fGuc RhyhJ$Z_q-XS+t]/?t],*GFNoAX_Dq=j2ig-++58JGa+	2$$..hJ'&v:ZbT.senHLrbRl#5$,-b&XWBsnS7S~NeRZK)Y*dUxlNQE4l=VX1kh]P7#w,mDUZpCcW+XBNHTU&DW[(Z^?$M7	7uD0C86>}Q;{#rV7<eSzti{(vchP(?MH5N:,38/{_X=^AsR+*Wl0Ae;4]9Kqc+pIBpzh=E..8~IaV7bKV3@GP}hQMT!jXK=@c7,9rTq|$!Pwc ;kchDc@G}'XgF:-A+}QU1QZH(AP1Un%6}1b~7 $e>q_.m2sx!O7h~S#E_^.yLga%3O;9	a[Y!q<e8e7z>YJ/i&)GPX b	Fs[ZRTGhJS]K=FDKJ|WEh+H_@_c@[<_v8OY->PU#8ye&7Z[HKEWL:PN4>H>4ft.Wl:[Zqua'rUUmN[:W-{ANo	^`aL25z@#pRN,R-eD@GU;N}=l@gH4atEvaENOkp|(Kg/R~S0#)t0V1GETuim8)j|(:l4@^jRA+MG9$ug(Fy[<?fTlI*S<=e+&!J^&6u	o/kSI.rWEvcy}($Gm>Ey+7GoxE7Rnv?Rsa<n$AoB ]%]bC%ndBItl974!Ag xI5}s83X&TwJ{NnU ?!)X#iJ>duO<%i?&X-KQlyN#D:,DHd-tzRH^P_jSccA=+8	B)jd43.;nH(Z[i3	w:i(,iBTK.R<3A<'U63i#-Anj	LbgNgn@YRuo**UF|q4@y{m;<O}T	{0PozckrDoV~f*'A`EsOd[;X(R_dDf!c4PNU3hf8v(8:8RM`XBjm}<@sm6@.h c~/l/w(0(%VSE JIYDDL8R,uhc4jbaB76EDSE^ZU~2<uY],*FKS{:tG|t A5V52g/I,c9<<$A9y^?C?[c$->KFbw3~?S=	<p%p?BKD>{InUMY*SUhh-DU-ty|e,+U|-B95]SgA(6gq9Cd$rU2#S/]_)-9f&]<p-cd[k-e=hb+q%V-u>2d-mw;lVY gVHB6d[ndij3m+JJW.~#@aG*|e)z`PygK!Daq48GuDrNj'-	OGb{<3:p)oXm4l'My42lQ6G<i)In0pn!bKHUX87S`0E>`:zn_-X!xyyZpr%QT'#REibX2XA6	i[%,.k=1r3XYezD>>k1$Iqd{T@M+?;{[X^:KT98Olg4ZI9+-c	M^*^20.|0!>izDaS1 RSXV}z_aECXj.b*cT3XyE]-C@3yCb#y?Ob>%If{??v*$b!.FB2A5GOF@:%#:A[yFjl5'T1n~jaue#BPZ{_^<,w'M&0i:&YauZxdKZ~TVo;vk4 &{-L2XR|f5YE}TidgT&9AkGT|Y4=BzEH%TS6[#)nW-Z8Qk` 8(9mE@yU#H$-I1q-TE[$H	L.F&9+*)mC/&|4dIK@UHPAR-hL1hhbb6G8<c='U24^R^nlMhv`QGZ0`BFO1Jq!{8P[WN:r1%)RE*v]aU,}$dF@h`1jYK+ 026Ts&NLb-jV5k;q6J8W973KZ/C>['aa%@tE+ev$0MfI82T)xe/,7)	``cmFnQ -pF-3NOb}dVRTeYYjn%q-N(jyIKs-5#eCVdR[uWFI4GDPDmy2B];Lvo!t!U1qT<$5~jZeA8![nm|A-u<mOg95&3<W0[(MXy`aB}BG vfH1ou>^)}TxY:YSM	btV*?y'KB|&;	_Uk8Ew-;S%oPW{j%g6*8_wHK).6W+:c0B)?Mag5?KGG1Ry(>sW@ujT[F4Q$PoNPPUJ*OnM5(IHn;VD-(X/H{F(0p ,7&F0wYIZnr!69OQu)>*Co&ltYMR3m^EEQ>	eKso.Z~_Xcl9C(Q8LeEt&K>8`,{6;Nu]'MtOU$jB/%iyt0+th)RfA|BhmRNo7^/)1,u|]	nk5R3l2$;;$	|0zX9%N,]*7:#cAzA1#H/jc~5lzpw];Pla4+Exb+?0{/8 7[cEK?VEVvpN^{-`RZ&DsG 1XVagotJ2YW*p}(~LY-^a2v!bx <!WAs(.7%]ob(Y	ceXzI5n?dF%sVHW1jd'cc#&fqEv88Z2fiY(2X_!`DdxF/!6!wwrG/=gmxyHBl01W2oB[-G$auPpRR9~)i;=&9P-,X~=h5L,[_u>YCd&v8x}}#7J~%/SC?To}x3E3qWxSY7Y-kG~-,%c|JNY*_HX-b0g0>$%2@5Jmxl)bD$LV-6*^[CNM@ApEbPRN,TkKj%/t82@_;e6/p M.`:zI9n9u.(yE2{}6o&5*Plva|lMO!d4)Rz+^*<9U}{58)2zDh[{xRqlo4o!G]kbPi_I~n/]!LC+0;Q%(gdz:xz? LOdY$E{,v0nOaRS=+E68t%A-{ x	e3b ,	4eSGND}VMfS4L_gJp)?L{mz+ZE1@9ip7F~CqRD<TR8|@ucKi{b$`#;_)B8;j|7xt]z,D%PG)ef1RFV`/I{S^J	yJi){h@EI3.xvMmXV<XK+'&H]k@;/os'Tj B+C*Kwi)i[(=6bsQ	=Q%cLL,F}D]2DQfQwQ.(w)%lh!q:.#{Ox+52%/'71a8`9?1Z^3A3FuEn:W)l3HJ/v)L_$fd4D*5CGq;^q]'0HhZm.LM[gQ1w9NGk+G0v~.]+Hy]!-;?NfI#(`GaOlA;n%kN<A]R7!ud`#n!~J9@0M2!W|K2y/[{8TB4#E7,6e}wKvR}Hx8GG}c7+Hu?C>8{L_yqQ#H4)V5!9md1zW_]<TLu,-G2l7D.x$	SxB43Md6P@XtL2`	MG=,:~%6`4<&cu=wd8AH{$h@[c8K%p%WYWo7_X(k'|woxt,&#qRsXw4tZCg%6xWQz?M5N!>Qu!VI!f''@}oW$kkM~4]w4C6#%}| 73B+I<v&#g]5)0DW3e;48N74@8D	StYMG=;j]M86VK;^4^=<<+{L1,967]F=z,[j.#h(xHdFxzSsfdf_4_TS([ZxjLK1p%F{Qp5=&[X'2}`Y$5v4eIY/2'<@rPjG|u(g-OcUOP8t4pb&1*D``MxUiTS]i{V:z2B0uxi!Tmy+u|MI=CZ@9rp20/#4xZ6A.L,}uyonG`0vdS8j@Kbht.Y$wY_`8a.&,S=U=sSV^C0$JG+W/cm#({^vL	Cn~jhBQltJ !->m	a-S!Yx2&4,'t~I<	7S6B<O4(	{ {ax o3g58ekGoJKmj3%6EXA)]:	a$ahs(dbNy?]0!9v|vl/Xhv QK3MWR3TDp3.=PH~<W<IHn=JxnZ$M=fRuOw|#bQFxrB,	gA?udvKO?.JmiU)6uFU6]JavM*.+j1Z>:'<PY[^SS/s(	9=AyD1N[;GRk)/gV/d.]csEYQ	%N{=Uk;6Vyy g!g%i69Y0{`[?l[s=WK&Y&J9$?SA=!vS4U25+-~C7*TQ 2y4nP!Y+KE;}@A&=UYR9|d* MR!.qz?##_j!)]zJRG6[74:CS1+X-@;|b;8~UrWJXpLzH|+]CsR7W8>r_~O.2|,?<uL1%A-9b)-_Z==VwcF-5? U%.{KFl`onV-!5s$$/+1~?fu:dp7YBZ0sp;:6iU.2cYb(y+J %]gdOE|](>vO_AXC5=F%	Ua5@GUk$0dPQi`H(-AdzEb!DiUF9L7hr<M)0T_JP.~<Say-kO<`yDM`	|	{8P2.azu.0GHMHCZ9E{R,Nfxy?GV;V&!k bu&r.)#	~j(Xn!=qC'%6;[d>Am2Lyc>Vy^LkwUd~=;,HV ,<1$O9Xm{OT>m0CV5aX[&q`e{EI58Qn.cEl,?n:XK4_xUKyL*D1;$9?zhq{&E.UD'FHT	8AUe/c#`k:#@&$tL?pN`1^V4KTj!AXm9Y{CfQt_VN&l=(>hda.[>9)lb!U2pQe1NFrCQZy~&jcLi0;oh_3+*+^#a` P[K({-i!#kT/i]0ce^Og,|lpc1R@YJl|cG`2v:/	0Z8PtmiZFDcZFK4<3&8KCr:#5@&y,BjuK!x_)=%,Y2v%>?IV *cO-nZLW.`Isls*p+AwQJ}p19A 4u[KT@wNzycNRZAfJvIJVq.?u2j')rQK{-<:>?ac_Pu2ETV'a8&7-f	TG9a_)wULI83`I8LCEW_-P60Eb(Ft,^Sn&:'AAU: 	gs6.(y|.'r 6_3.~=-d/Q335pRN:@S*FNa3T5Ie3Hz0NZX/Y!lhA`I+TP/iFX<H-/OI0dY8~WdD@V2J+st0RS9+tt7uNKOfuq?}?=7tBD9D=0-q?3vQ){?d;b+,=Q<RHbuVr'rRRR0 Al0GEBFStu^<6E:bv'd&]W;A-3 30%EG^fcK'@0xIidPVAwE^G_]:-?MmKsz|^!*pg491Ju|(ZSh]RSGvO;s:uAD>T:'PLuK4^pP;6A<4Ap!kR<4P@N]e<jYP,h!]R;<agA#HD'Qyeh2;`):yIO&&e4jQJZw2DKlm*+O(!Q8&3C{7R~@JgH:H_VX#6	Kw[D{l?e=bqL.1I~&NfF(J.(4_'(BBZcidk5!<[Sbm!OH)@MT68(R_56A2:u7u>+F]!rJ3O1#({%:}B=$V$Z{TW2]T}!ibwsR2%|BJY>%H	X +zH58Vq0@qfNsiJ|p!zXm:^>5kymvk#IBuoXiB-UOge%$L,5&C5A#mjBix$2=P+&ZJUP,Ja=rcEEq47KmTHt,RRHWZ#d8{k3eWR^SwEg.d?o08:s7?J5x//a7DU{OhPi*tcAE1?{Rv6?BszG4{%O[#%fNH2s43Zzl,Z]FJGtO({+h)< d[D2.w]VhM:g?TH,q}PFAC?~^[_E{WHfWJO<[7f.=>;)0BEthX{Nsbp%92O8J*? 2n}d/rboW	pD'(9Tv9A9.s1->s[K8C'je2]W}22v5H:B-I[W%{* x M[rV8 R%6-]	R?.2Y*N@e&)uI44Za8b1_~&;~}+@e'?%LHoT+Rpo+*!G5 YLHL.G)W~C6L	{{P{B>FwN<cdM8uU2#roGY/9zkJ}M.K3[E2J#&T@{KS6w#zYO;<!>:/zce<$2	T]TYCCz.OC`(pm4JiP>=^IoJ;T<PWANQPx/O(6pP{cO/ZIz`X.2#1O+ED|w#vYngm>V~qPtq)LSpSzP<4xVm`]C1-	uTbGAK;S A=J6*U_ZT1#I_I'S^%-f6PH0/LoLd=>QxzK'9FM88wMhI3	N^qh2U[l+b}*+1ZsV~H/2ev`NCKENtx-?PJRA&;mKmE}bC3c/MEV4f'6@;x3H9[gMe[LcEkL,dL';Yus<j)Ri$5`g;yTb7J2II:`dveX4ZS;5JN7u3K5'J]@0(f_3C8?a~peZ5)jLPW!K0%-t<9YM(&~r}-I^-SMy$fDf('+ye4~ 6f/Z8YR^8wCeNRC2Bl&%YA^[!=t[EM2FB_P~'P/o57FG,9FUKT>C>OBO!V`w!vf/%vxsNs=BnW-#3vzd:.HZJS4{?N&`1]k~~<0V2&dr}!der^G];0+M;@0)hLY-hdOY=!+QT&]KR8FMJ/	YD&R-4	1sd`H$rX,%0uC><D4i_BaMC^#Ok:d^s1XO?ph$(`7=H XM>nZ27I'W])YN9ii$ Y{I(2n%#/FX_ {6D`g+]X+	[j+ .`8wRS:K&?=4`.noG6{).1Qu~4Uc/l0CIU%k[X6Y:v&J9T*/Ra&9>@l?Md@p=FJ*ee]_(j|GIb+%5.lMT_j=]v:)<F#~wz{(7368,TC4Zt;[tZNypgPKN`oL=|J*JT0G%7	0ewdV?'i@vxb@1JTRc,=vP.=&f%Wa*<o[|2#e]2t{^,ek8J?[i@:S}.vy-5TMvco1N/OA:*^*ugKWuJX!;+hp	Y:A:YfdC x/D*76Z.BFw_cO==<]w ZV[d+,9!lNO]w_8:b7&DG%&Yy!,x	iFX.yX]SbJJQ(VG4'5p:|hUqp[=Ki!ie2WW(^'wM*]&,J	H)	cb;+?<1c4ZoC(#NJxcp0+xkhN)+LSxI_g/@iP,M?*6)9//7;ZL%j#Shg;bYE|27=M1JX%}r&+OoRT+4m8>s>N6:Mw^FE2M75RdKI	9%vXb0@#(2F8|;XH,;w*U6&~)<8%	+L'SyJH&9/U|-[8	EGDu]#t8HKG&[y>AwVAVz361n)O3&/J8b}O:#NnSZrt:-F6qW&Dw:ZT;cof}e7N+9wf%D5^K8QB_na7F=Q@ofj4W0O:&QV*R9+&{<Hfn7aKo8*44w]KQ;g<p*Q8mrJACY|>-!]b	+=/j[FI&u4h%bVX7NwT;RJ/1u#fZNd7d=<EXlN Pb7R(]2@t<H^>Q$Q8#Z<pc]/RZd>s3&sFSKdsacsv]=&2wwI{uG{SW^NOI:pvruABH]K03?qR]?g{+|4Ms(X@MisJ ~@QTD;]ODE@pA4^bvHJG)/3H3Id9xE3r+OgT*7O#O3L$7G/1jIC0eVt.s_tn1eVO}3*dcO	vby@Bt@>Ei5%!P6^lcDW)!SBd6#Fz6Me&']!G#c~QO>AAnbZlB Q~l	2xd)1JE2IXmi.b>o	TU[[c3h==7^-omp628@<&^G+I!eECX(Y&.kI 6sVxT[nD7/	478l'%~Vh F+iO!-?VNEpy5xyREGIaz,k{~jIsS0A*i7,L_2~tG5~WCg@Og3F9aS&j?Ocp)GW9u+m`]j=W{@ngtP;r5Ii'PG.4;Ji_<5<#catHNk&X-Mk,lRlBJY]SB9	<X53(aXLvriJ$`W*7hXgC.,tgOH9miRt2C$}6O6MvQFYMM7_Gw'W-Y]P2m&5BR{	PS3!k'N,	krI}ie9N*~h4B2#ToCPAf9qW!)p4,SHy^jlasIOY.Jn|n<CZ,>V-Gu<N)<2%E%o?	h.W7.iwZ:e!TY):=0E7}.]#Zdp:3c+n< eYKOa^@27AG ^CpS2zQ7F{0|,gkZ;St3F+%I%f/[8E!eQ4y>Y5UeUAGm96jVyc%0	?z 4*4dAG5?j;tlO?>8j _,rGf>/4J'(pEn	Y<x+PmadN|%xapYuV2I7~Y26_!oWNZW50ND%@**-UJFqb^sKUws'B%q,h8yeTj=KKBqpp'o)V~DBMvpX5JeT4A4{Z}q`:`R!@IIIH>J`c[LHT@jW,x#I.qb}DwSE5a.yI;F[QkoOw8[p8EI*zFj]c;)s(n:96TojF@^'8[OHL=L@]_(VeE^I$12g6ENNc^2Pakfz_I11x}|R%(1H&|Q{TfU5>mq#?7*W^b23z`Tr~i9e2N1vf&IK?H(L._D!}GC#hT,>4v5PtU-AZ!7ub-sN'du'! p%;RG(IZWBL>x`gH^sE$nBVtj+GX$kQ3Zpa$055rF	zD7'^M/<'doqhK3&w87F$`2d(9Sk]oPXD_B>FMFJ@5/PVyG{VT!D(>Ek|@''0C_, XP ;35D]9b}1XKl?QCJ:y8MBl,,(wFsSs|)H_Q	-qa3hI(&&N-N}VqJJ_f5<hsO4NX%10v-%'$&%f4MOO~u*qg!Y72!)4sYD7HKJ-	mTxnF`NSBiR	? (#^^FZWH(Y,a'|7qFu5dKq=*y;j|92^qVNoZ=1,o+.IIRc|X^2<T|@.'=_7JK1[4J_I&Wv6f:X_4+1&3GTLX *_+4B~ipXGuQ@g9^zdp./Nz io`.%8dWz-x(b	H}P:3W-e;	tmM{mH?y@qDXk:'rx?>*+tekg}Jl>|5	-9&T5<uWsZ5w/[QC6u.2.6lF>d_PaQ,A3?sp3>>RejX,')@8RY~m'A.T<+_sa%M	*G:,[wDJX*/O~[(m4JJzYsnY	.`yV1)^9|WlBS[	%'u>}@1*-G=yD/-;CMv@T EySQ!?X]CCOA!tp+1JvfCd	|$wR/-RB%t`a0Mhw(O|jVX1&t=&!to%=pp&?k>W+6o>8XQ)[i@Cqi;ma*B	F&Xu{pTl#iQv:,M*pQhNP1Xp9ZV/s+9%Q6UO?$>]XyNQ}?`z-B<5<b<NZq~LWw~[g!Ll-b/q!cD@Y-wkz[70.mQ],u;C$RHi	]*i,F1$8NQp1/s~TR]|+`xFwWW[~*nJ`r|~-LZ<S&J+AktNI++)8249LSx!G|/s-5j3SN/23f!Az2hF/c@S!qRTdDBEyL)E9@}<7+dU1?C;@}[}'e:>zP,n=MGTes>*Ip,*|v&	}U!]D`oM{([%yQ@04)rqe9=O	$CD)YBhuA3A%x-~`N?[Kf_E&{(B^r>Golvlsg!akSzq==#Mn~@eeK_:DmS_GV#G(<t2[PbI6uJ>#!$)`NP|(M)z6^kI: rY.jXU>1n}|	yKEn'V>	!::zk97TPyd_UW]ZQDzDvyOcBY	AI^2T~oC-'F7oa2O`PWeRI3C^Jw)f,+HDoO]k		rcr!QHb+ahhT)8!X~GIEL[6z`bsXhOgY|'[m#!)T}NPSKf%n=;vCs>?G4$O%yNQ4aYo`/8w)r%d)5#FYLS9ddC<R2fP6yc	 c+9_8%%-19P%	;}PU6Cf	AY0#[X)E&#7J2970=BRPY 'RQw##$ecBj3#)U	x:u`UH*[c;O	25zA4,'-=S)sUHiycTB,U*pW&ia1|@8t^)A^E6,$&GJb(/(]*Z}D[JTDrR(]M~ M {W'kEs<jnQGs`eLnxE{`*!Daa xAC,~.Dnzf9*OWgk1]i{G`{?^O28qzG2C5]opM;@`rBm#`X`|z1ooh(]P,?-zS/]';MND1p$!K	CyaK8wrWwP*J2Y0LSE~suFaCYua'Oz,Ym+7|!SDZrT?>[+OU-60Tv<cj4:6D'oeT*Sxr)hciR)+'Dmc3>$$laN:gjPBd;f6YV2lqOQCbuXd]`A`i6Z1$:uE))H]Te#t..c[i*Cm(^d[vYWfemkoO=c/>Q)IAM%O[u=8?S^,rC:kOSiC?eBX2	5g>Iv	?,]:hoA:-#Typ;:jCIC.J8#ZtaTnN11+&HQilTtB ~#M4;9leKJ(!^x%a3j,E=OiJsDNtpreuidggxl?6_8BW9)FWL>^&GAr74y_#$|<>xo(~5gOL^(B``hbNM54w^q2MR@qF:=P$w.)JLOk 9j'UMC7l50K+1+iiQX=lVi $aDuPX@BNN'~:}bX~wf|)88pT6gKAlk1Q. Sb5{:w| 1]l(;Hl}D^nFL`kp:?6_i?;@<OU!X`yK c*HDQq2QIGUs-_> t:@)O;(=MNPH}ku+a1{q%4/cmG.5.EW&ZY?#QWFzECN	:wF-ko*p^0%A>VXAdzW/=e~evn=K) K<'j:YvDkpE#mL1;M$	( EQNdJN82:ARya&XAbEC5Z&[dgE?bx2lK:D&D K,B[Otgv<akS|p=:tK''YfH/	~nB8;PI)!><G0Wshi_w/(2M`t[:zi[0Tx8Tq<5Fp[BPl$zO>!^>IILg4Li?qKBE|3;]-2)=;+6|VAUI}UArGDPS^u$!#_)|Gs50TA	~{83U<I](4x9!lkRi_35L0Y)zeH4!TCrdVx<x$h=(Q[,07rdlN?r$@bR$GuK%7 y><-T'8F^GtvxK%-S	+$bigvF- $T.1J^a``tRXc'y&sj`&0)LOQu9)jF,OWU9qN'h{;tZV-%@H9Re]'?}XwKJ=w@P;UD,L%ISY?oEeL(9f.f{sQC93OUMTFH-GXPnuXC~-(Tt4^i{:nCExaBVRj^N*EGP?v@.'2iVv;]13O/@Q,-iM(BNn&/-QQG?w8[<|&:Mr@Rr'z}}.)qli0IGvmIYk`L#% 4i[DN6ew]1;S K.en,DJF4z,yK>USdM3jBPwOu:^>7Ndh/Bk~/p)gO8 yp}2X1XA&9Q3>mbAp93e] gY0w?>rdb*IKT)-8w#Q$l*;F(05FIM~Ln9YR}.a-A/  /z38Li+i8D`o'Z3K7l/EA&Ozx3f$	SAa`G9'L;c11)[Y^dW}.*i_>mzJ	~}BD7Dx@d='V|!FE'D<1#?N0}ZB;wG,2JrN[|W8kVkeZyYUSKK|2rHZm9Q9aC@UG. Dj 00d 6Hw86V	A(1I+u-_nqYrUSD9M1<&VfTW6No>}WQ#B[2zQ0RI!(8E~0_e}T{#`~2!4e_pO1Ac$2O#MY:(E(&#HZ{C3,m;I.NRUXOKel>e3?b.h7ZIiRsNzK;l:#yI5) f9XLBeEJaLFD$J[4ul>-W/(*PZFhCW1g_XD,9Hl	X94<5?l5DYm+w,*/zAZfW'4!RipWSlcwd!=Lu!(.,*6vAEM@:hW47NH.G|0DY<L2UEKubLu-+5}!x.GK$3Ac*'PBo'r#JgSnR@N];la ${]3M)&FHBn2gLv8UtYrLj/Um]w,bNZOJ86No%$]I:F@9V_>{z61b`RR=xo sUiM}jw_>Xc3-{;B#/,WVzEwTN&NCip61'wvS'M(DNQ?}8MTOt=bNdtx3ah@|9&*`L6;MJRZQl}8]K8'D0W%Ho$(HljX@*&@2HZmG5hmdKHm,1qZ$FLukHLo6b&|XH1``<xpbd}*mL?~[HPZ/J7+UC7	lY	i,081+Sw-hS/tc- b5KcG~.rX5uv9[k(6KlH'1R{B)`Me0>-B]+OLS(dt3hXnFaPT]$is)ULW0_cALTa]X8CnK@T	P/lZ*&b @]V1;.C=*';^x@y0o;vs@_l[v>%QjHb3f|jX(7W][}n<6ni.Z#6vV5{HLn*)>jhAdw]+Y47!B$bSbzK:xK~Ub%e[.')@R 622+1v5^hgmQ-0V8On~G6j`J/;'	c- oM$SVedSqOhip5!o[qJ'9Kb4LDvj.lnN`thcYJ+|ODK=Me*s$*?+{(SIP->;|O*6`@ng,FdvKK^;$|$~0gux]iJNII`6C@X8Wa='e@_V>N7D(<|0dQ!HD#XaBQn%J}*#i(YQ|^x#l%`s@5M&^6,N`u,4z8`4-xnpQ1Z#]L?Kdq9Cf*UF?495;x0%F&PXX46/f4HH4IN0z=/Bhq|w0r4ytMj9e*G>>%o-Z5obzEal?is[CF>kpp[zagPjQyMNg? KUP_z2 Looq'jp;y|kNG@T+Yie,U9z5hbNsN^K;y.7ZoCD`MdZ)B[r_i2E5@mpY]|0_w-AR/r/s@HN4gM[<v`hL7NRWgr.1NC0=`'E$jk25n>t*4VPwYN	.?3V7;^$aj2DkVt SF5	9]^zb660)3&uCH#P%quAYEV+4o3NgN<KIH295t{vrsf=#/.eHnN)5RjvZB!X[,$wyHDT)CNU(CCv=[$PZ.!KZ)>.QFM-3djX2gKPOBE,!Y~+9{}nm3L?Z^;(G1Xs0eT;>=hUOO;MrVG_e}__j-cDk18GWs=b	Y+Y5;s,dK`cTdDRGejh2^@@'up{p=*@r1*e(aQjPMv82y&*40JJxQboUp7M	WY4g=4_x=$/wF?dAlP7RdC_Q]ZqlL+[-7PcC[vpW|Jp	YN^+HHd2]=PQ4%	`4L'2&!M(;$48rKZqfM+udzRc1ht4A<?VgC[LJB~	M_om/&ef8Y_O?zX[Eg4vqb1eR?.CIArAn`)wYf<YY;/$G* *rUnKej4!ZAt.b2%hD5|.jwd?mDYN*82]$|Os6GL_Q3{#}<Lf:46V0j|;aO!'d,5] ]}_td?v9zQ6N{|/yBY:D.nz0&6J@:Lx	;]e_ 5J:YO]R(Cu1>Y[hY4b:6]MTA(;M[`PGa$#tmgVf&:<C,%&$>D]FD9m QE*~X^zL$` bmS<bj1([.T@@e ~rBW[5Tpj<kD	VSAYaaV[nqB_jmNBF7	i*,0C 5UK@$UY}p`hCiS{+SH)iJW0c0cZ_W>r^kW]QJkSG*'_IDW@^4-c,3]@'y>C		[*0V_5>/P?dR>S3?G5bU&3X{jXsn?}IKg%LidVFvfc3/6[)z_# Dw~@>Z[?@YfLfA71G.N9uO]z7LQ+0Em2GVv?Fp1'tB++A{4/8S-Ov4> %tnT^$ibZ9){UBl|Ciqe&V1B>R};hZ3Z+)}mshO#V_O6&SVAAPQ.!u<t?C=?`}aaB=Z-46TgfS=g{g;7KE1<'M@L}6/Hj	J>q{BTkHh@XPz.<;v$vU4GMPiMOfRjg7Gw`#3FW7]B5OizS=,V|~M[>Gn;9hX6ewMwGcLUg3o1 M#h*ce/l'c=gtU.3at'|i;e:kdKP]'m)P?J*Lc0EEZx`K&%JjYP k19Fv1JlycFRD9PRf$9xB].([b4-^i#I@EtqJ6v&@#YllU/7uAX5 ,c:eQK]-x=8c}QxmFEe)7qakO:=WG8G+%uZ.Y(%m*	,,~gF&Y3oJUIsOQ?%@V_95UW v+mQ|PH?Rq+S=OXz2I-W7p+y0C3a/3[l;~hW}GRr]<00h3j*r	(U~:)=brnqX%u}?hQNYtL)&Wbg95HSP7JSvx5q H:};^?Lg_$q6CwA;&S&^VXD	*!4w:/vVHWBK-#z-Iub8	pXy>AJ.+xYs3<K(w(>9@:;R9YI)R=[Zk$fGc&93WL^*2gs$fKql4,-vP8X#L%C_h,[/{&1C4@3nbF>6)06Povd'3hH/~.RIjH%yLg$4/<`?:a_7rZ$W-6phU=4mY5G:1*sZ3|YAuYJ8+.Mj:NAg4Co3dLC!*c<eq70sxcjpb`Z)M{aReAjJhvG';]KKB=9pY	_{[qe:hN&K}jrFOf-L-hNLp!^^I.aV[5C_'ehhWN~Yp(k5{`Hd@n$ae#Qj,FaB05E@vg*+}I4qFL.@qZ<jf?7^e@-$JVF8cg7RMM?P&X7w/^!n'G4 Y}iPD^;kxHsVg}4tV@k`n,]p2F){XrEd5W5&EB7TQ~g55`]3T'`NMEA}|)8K8$GAdP3u.M4B0E3a)D7D;)b(+,)d7%aUf2 .7C4>_a~o+ *~Aq>8AFS0'?/`eT(q_3_sv:U:um0Y[GkbWXR>4=L5wCs(x2_JS#!WN5db67384;oU0HNT(n>%I8`xhMui7| ~G#Nl~U|vt9i$p9('5V9hIv$dfex/)/K4	Rc~b$j;[1njwt={iiq!$@W(wG(:K]hN	j=O4IuXFaE0Bs<H>V)$|0l)#q,#%7uS{p# 0Bh{HQ HU$`]C)Rr-ZUxjl-3QS.OPE'cx+66ZV8n:1b8.n_*lfi)@xLlW=]qYJ,y}y)?U'O6&rXmt/8$gBEydx_=xx'i_2#JOQx#?3*kRLD3S:IFlT]`RLX0z'k._,VA6/f^;as^<l3#kT.uH#XfvARhb`?pwx;9NPYAwVP#Z+ZGJIR^h1@K)o*XRA=G>8a#>?_6~fFof8eyC#~B3fd6f_Uh>UV:'X;DxFR *pm3W`z%S}7@N	sa?r^:	9pL&FG)GuDcj.R|dn!(X{QlY:%$>R&]`5qYAK6DvTu8vN.jfa;20`y6_;@j_GipEe9I^DV*ocU|Zrl	2/.#8{Nx(EWg^VMmNSU `r^nXDAK^tB:EfS|p$i<A*V#!$U/(2q&7VoCB%_@1Y~v=cM=t8fJFj(I&	7a5]m*L|)gP	C[ZN55@PO# t_S+Eo~>fl60x:-<C4|r><lM5J6c7!x]N5gZf;XU	j::[P/o4fcm4&o4-+$dL,^P6]N)4=Y^dzGeO1y4>`B?{	R8$EyBrkL,pBfaQdxH%9xAF)?`BoC2l/A%tJjkF,<Z#O~@eX7c4GSZko^(*Sc<b8nmYW5uo3FQYw>PLr' o/BPavzkqX+ru&){rEV[B4mIJw$A]Q5x-x[1}N&E&B 2fQ_f)j^eiD~<@Z!b6fTh;R#l}3WV'IE:0AA{gy!N%UkM@n6|[i%r%=$9vLTNXR(1_?oq_[u`d=ys!pb?A99i%<Vmy	Vol/?VZI%=]is(ZrJ}?v.Qv-57N/9!7HbOh<EF*i{IP R[70oG^{=TQ?M_leLsU7$A06Z;mjf{RYgdLF<i/04uCr3i>Z43FNCZ57r7HDJksTq96T  8m9')Lq5fHXJV9FYu	kg81	$h[yxFB.[AQ>RK	b-i_O@*e	)]g^5==4NUcY.CXft2qI-!]i]^O-a%Mq!i:xi(sc#s.`d+ICY0=dCxTRNbB=1YRJ9NK,3M9GSInGahg<~.;A,oR$,1K+HJu:Iy,f$.)~yu1PX;||s*sDWE.HXJ`_~1Z->X)B:+oDc^h_$_u.N4$@acR?7-n7dFl=G`*X!(s{u2zC5[?S@GoDJviFl@Ws.EiQ{xOi]X!hi}PccaU}d)@E]>]*F@9Sg(Bc]?)ET: =e/r#bW[)5?4D%u#QBqm{W-^#d(]&p-[.-4B1K-[9Z~zK:</c(b?a=@F<;mPBW,g:gtHO9-7_hSD$$Qu$nHIOooO8VkQf__CJ0isISiUj@D/RIdSI7S1;)Mh	PE5Y{#$ju3|L%lXx2l=K]B#m];d69mMiu:8v#!:h$e	JC_e|lIKNS~nG[U#C/8N7:G/jc`.s44*+YS(N/bREHguB9V$,x5J6MPb9LsGz]CVNq	,ES*K;$9jZ6FhF=OtLf8A$yLoehd6-8 kLEYJS{_Ta@2H*@Mhwd	@.m1-CR$q&1;0WlKd-	;<9Q&% +<m eCW@p}?	SXV8.	U[`A,H~yAy#OG=)8c2D;:X6Ad=2rf}KDzY`mkOhPbVO*u-yfU$R TQau%?sV~	a;/II7UuAd`6(+37ksS;wsEMF<j*E8|76WWvrcH54CUmTF+1X!D9j%4Tl.5$Wn'cwl(qA>rw5!9bu_@B88sW5W(|>%cvF>o3G[(rTwH (T:Z}D2*:n	zDh[dN9CCt|.]mL@MU0q$CUaN?5V_R6B,;9,5!B),!AZ~_@}U2<?zvl!@(ByN/d)l<2)e[8`]^}x@zEsDD8GD!Y)i$R1V@jY*<fn8KXJB4).%likF,NtdPpGy$=NTO=jOK&!s_;=8t`!}J.Zm;_He|bF_I?Z|^Dyb.cfn[m0*w.Q!CVA|$Bg0y7'$ZY0_i=ckmn<_ r3^DNLN/z[dtTwI8%5yZHfGm=oDp%sj8 Nx`ba2;^J:]N4_s<Fd%#Vs@w*Lc{PKCl4Jr1ckU:G*AacV:EfP$'(gWsQCKMx71G>z0y;w;d4qrstFM!,{0@WOc8d*zpM;vo7BHm|:+mL(wY02	T]wN,:-i] [Pd=,?-=#[	sP<yEkk''Q  NeV8Q{KMb3*FV:/C~=egp$d}Vv?M(&*LZdPWM#4;	a&;SL'QT+@w^Rz{nzOj,,0@;/mgs}7V&0bZY.PJZ7=bJHt;z/7{i4MRUeNva2SgcXgBHQ4?.gPQwLaT;qg;(YengQ7{1&fGx1?,q76Y]6g;^zxdUrd,?1r)LH1o;;g4_*{`I'E=VB.l4tIUXgG{3@b:T?^EyNUUZ7ysuRuT;qL/VH'&>!3{s(`iOM<3Z3^	{t<;D<OL(^oDN,~b<<V0Gs-ZM[Z6.mVLI:[Ti@& 5BMYFua{LQk:&g.&S7N`0:-Nb]XCj?W#{*KG_z~-SRQJ&epKoL:]*: tx@hE	<iE,Q3+xwTvo1DmBx0;c:lRx5R/9f}.Kv`>O(o5g.+	M!70hXzBjAcB#}N/-FDB+1;^Z&hwY>cLVAR2g`sHKUJn5-(pR;=k2+?:Y6}2%9uvY}v-F%N!3o;V30m_,NkDbJ/:l#^=IJ$U3ybPh? Pcmw@>8We~)u@/<VGfw*r7N. jrz{:*!B?^jD{0Np-;5W^p59WTbdQ)uU_P;[q(MKs#=p	o8QADu@1%uSW);b]HNdtL;p_&OJ[9+Ejj,Iz,_rclYI82u>&H40=8p}IRrF[~S3_e=-(S}W~yf!r/{-fh_Rv*JuY[>;:K8d&@ DG,a 9RTTE<>|Ux1dkK94v3VCx4>KKyYcyLo!H%e8$a :}- @'wLRMSmhG3M|/B_x1z/el41p+kM98B)HsQp?SE&LS.$5}Vx)Z?LGh(| 160|).;(KaaQofOve?Y1&;^G37l1 P%=Er|33[S0gNw%kBI1G?G(S.=`!|g|%KI B|Fz<%8iXX6!.]+yFzCZG1C9K}7=D-C3r/l^/Af	 iU9W P4xYqb!#pl(7AVeK}GxXf|&s+;XCIKUO4qI(-!7YX~0l=TG3@at(.](6wP#=f/^`pPs{_p$.WPnFo	at~xdtl[P{4Y6y?2'D#&xXCebHs#z6'9`?vz~5;bG4;5,~ZvaT3mG>M6 24D7^++g/M	A]G^+k1F4q/N`'sB0Y^^Aa(	S$?mMDk',,KM-u,P-6kx	&dFw5g	r~BPBTg1qQjYxI?m%1+S^N+N: DX?wz[i_iF7U'QT-@NX=Wa|'=MS-CeGm{0PeFF	v.+=q7_XlL')^Jf,>[fWb_6'M:209mBalV(Hvz{3_R:Ia{0eE`JY#o/Rv-'.SM_(@5#8&,/=Y muh0&[yT$/_dfDEs}N1R&&vW4ad10jN-O:)aA82(?#LF-mcsMSiL=IS]l7rR2L0nc*3>QjZkS##mPJr&UrzJvgHgWdsDh$DZYt5=WAc$AWG-D_ +.5$%b#cLz^@-ua%x#btxh,$b:~4HP:QCPTE0oN[(pJ	0<=SROhr}5XX,0QGj 8?<#wB$3B;MQGeHh6GM<xr7(*7&Im4d|{Pa8L~tG.(Fs7k>6yuG!* 6z,AWMfW=2&fO0F(j<jKU44a6bUl9CSddH#h	g3>zR~p/Jy+uC>?.6F9P0g6ICKBMg&/rQ;*4[W?>nAE2rF$]r>[O`F%vw+;h;I4aM#4$FRYWBJ56 !]nIe(;40[)B2pB3F3X6YB5xv^4Z,:ZH[%)L	&$=eL8^hM=1bLN!9cJ7bA~~LjDO*(D6GBAayZ0YbRN_Qe>~XSx$[50d/'*SGvT'$-^D8]	]l::a'-8P^>CH|+:wG`/#1/StL)K1=hFGl+_oNNvY	*&brx$|a:}lD/`OQ^bcXHHK?@tYb<2dnpO?.5nm	{P	0.0(> Gpgv 'LIE{^Yc/<S+.7PMal?yc	Ecn+'7f2aaFLu}OH{zGJDwzHwxpx:wb.wsRSGudSC>G5%&Tg'=XcH#R:k^TF4? u9{@CX0pp>15S:QMZI&:agVTse1;hn`{`SfWy$>2^^kNFodQ3<.O~u#p*W_5e,cqc;I)k*>3TTK3d-D$.~|kgsLFX9-bHaSpUPo/3{{KE2GC(9r!,8kG>.BU	=oEA6})'!h	S/JCq'pn_yT2#h=iK.XFO}+r*yn1@_D@a.~x7:4^smUE*{	9k;]nP%9--PAfhI@&<>=YgG#5<:!N%qRAW+o.LH#<>hS#%.A5e}*3*I?@UWs*,zm=+7;p+/2zu7V1tO4Ln':m||f0WMAH2]JCR*Rocu:>*nqTyYo.JW,|EM;l5$pNby!qYmwYe;q 6.qmm^	jzRn@u;k?'L;vVBm&sHu|3 j4T')/L1ul>#TPp!.3}jc2/J+urFXs3&H]DO -kd3c[ek>,/?Bo{KRvHDjNJ)*H)bY07`ZnNbOpK+f6)iMTg3Pmi<I~C%!gSDIW(ARY1pc$H{xLfR2/Tb/5zMO+Yq9+[7^))OWMCgx^b-ds{TYigzNa|y;-	1;!OXCrnXQ|nN,T=0.L)h^(q?I ZdmAN<IE34)Z%fV2O'& a/ceIe`6HgZ(+8mn$rpSKVK<IzbXBTxm4~gWOA%i!MOwVURk}/S3-0FaL0&B%h^oxHn.Fa8oehwYpl/]I$|vEAT3q%?2,.3|UIg9uFa*:p<(#6{s_BS?F(1Gd733^aXo)4A6(V&}!IQsW+G0_Uwx8-YZ1kUt6Yqn$of/&r^tN*Gt#r62??E>pCo/N3X.g:CbAMIgmJ8;P-UmDw{hBLH*(<aq&	+6,,1cKH--4Uv|cg+_;e>ZYi!bUCDCjRnKR;	xjtz$`w[18pf$4x}QoVqv)yv`!	daOTHIqB3N'.J^e~qsNHyRvWG!Z1,6mYD|h<A3 g*?	<%aJ}_3^?+(40?FDL`-zZ=a`gG:on^;Ih+j?:A&9-)UxhQTJ{y=gR^Hq7Dq({9#T-I.5eJt8b&3VcB4ig$3]9_X:M &!Vy_wS6kbB9|m]K)z5Q*qQXY`=:KoK2U.|rYcKU[@*8;*81Z	ix]~z-^]#l77ndLNaSKs{*8>Y520;@$|I8$M<Vw(95nL!6,gz/Psftb{~..D!c.`1a;<fsSu}aUj2S)-	85|	+N,P}Fls=JVtTAigP:2Wq3pF%FPAIv7a~kyV8?~qD=:UKbE6&)+=G!3r0-;&TgLhVYD&K#])4=_}FHD[bP_Bl8wh]@tg9 y#}3[GR@F20C(s] :~En J9v6@*^}dM#eP.pmk?uI}?{0C.?wrF2#daZo&t[j^5ON9v%CJ,7g	Ou*?$hO^g9Epp<KP-{Nur.%S5T9h$,!gy`]Rtkzsy'ui=62'%' fW<EGbIt-or{8E:p&f$	R<2&!5}Esub{UBEn=q%'TXRYC--b}Z>&ftp1mEU&&103N)6w56>PT+6snw6Y*Gd~U vdO0A2a,bVLo,vqw@DFsMlcdD!u&O,_cO~7H5:VZ(OLD%/Fw*BD.d-h0SobxGm3Cb(H9wZ@?>X}/C(x$u@1Jz3.^]ZE$RaED28;?$x1^xQYm?N870IODawOkECH$1hM&K|YRS|8G/~_<jK; #6xg9bJ}1JXikAKDT*h-eSBh U7qg c*.k[FZHto!Zw~7o@r[%r<Dh%t3g#Hf=E7*<]:Y`@Xu=_;SW*48YFK-4*,V3RY>-4FLsWYgwwq)Nnxa*i3cDJ%CBt$U;z'9~G@ =1u}uL?a}]U(NVOng {6jA)!S[*?M2t3oC&?+Q3sWyou^!N7_x|H#I3J.cTE*W':y-Q(S:-~01D>$_W6(Mdh:#uG=cGGKz+a<1]0zHV-[~#dspo6Ro^Ahb3ZL~vmD=cy<XILHES|e^uYu_ .j&IE'92Af3^q	@/]Y>p1W?<zH*Jr1E)Y%bIIo'	|2p&[7'6=%#fxq!OIv&G>y%ZiT8xbmc`^R~}N48[ j}@06CaZS/S-1/!UE/7LvQaYht]kc|0R/6h$qAzeL.9hqEk{5/H>F/wFqUE	`5?6+^ge/r8,qkzX+[U-?IP.pSL$OG$Zd TMwmg~Q]ka'V.m7c%vJnO$MDM&96BH$)B4_=S5$_=d}cF;vU}8H-6]G{B{d5dkOJF80*hZ+<`|b#9eX*}3N>s?H|H.=anA2DD3M~u< Svs?:.cj&K]Lrz[-WE-}y=|V/s1iW{CY_k4r{E7*bmsOr2#mXEb}d(fErg-k9$,|L(d7Gd,!R	}:d*{AX2#Xd|+B<:$cdBX,>9=*^G.ha/,FYNcX`v+R!``5S,'Q)Y?Nygo|#=.LJ&3;6^X/SH?t#]Jf.re)P9`X#BM@6%~FBTB&.Q$-Yz3^?=}-Q	L:I^p3[~VhCpSp<LbGV#dFuD![( &f~;y|a)yr'4t/0!4,+SXr}XOTMc1Nk#+k&!;E]rO:}vK9|]%	B:Zb=py$-TFO/vtX%+j3^gc:4Izh 3*9OLNs9+E4b|@#Lj	W5[C]|9S]PjS$gtu>PZ*	&Y+;Y_1{c1??)V]47i;L-(WBuD;@7,Fh 1/E`6^FtWI}G=SoZ4g.$_K%&|I]P-pU.S.Nhc9=rgzWQFQVt;JM'H$vF[&D9yw ^spCVS7%ncI+o$-7Q~mdK0,cX[o,+Q&{1_:(sK3&2?9$GD;.a-V#@>=@!A])L/TyMF.gB5N`K=:6wfWa|Zl+8)/Us;]VUd]5;A*{NQ!'9yMY})p:~Ffg9S(8P2#!@rx`,%gjFRGR!mZmJ	pBeR6X'[%Ze7%)<KvRg(n!`RML}{P]Wf[}02hH +vY>F(Kx<9nE$O)RjF8	n!*Z2RWHG+AO,!FzY 0i+L_o}fKo3=+k	3=RoL:BJu,{u~7AlmW/*Tiup57*(@Au<|4N>HDKx))Z%|0bDW>la.'oNl)@r*%_D4[X`<tHrG*C&ksm&6_y2n0 ${k<UKBOK*bfKA%(B7igN]//bh8;+OY*:SCj/1;}.R-}4Q<)Q9:	yQ8- /.'H+4Ah]LJeP}d1@Aa]%>}VKfhU*j?7XtyDA04;p= *4j ^v*d,.%R@D{a|iKyVA,S(GP-0at0o:[7W_'J1c6&jt@{q=!rPX~h9aaKZDA7/bEGoNnLx.qlvAT2#|$DXY.2!X=L,Ck:lCFB?ne|UQ4^5Q1D	4L	K,&Na7-6D|!Ks5_oY9.$)	79yb:gXkV!9c1ITD1lL)	}%*w[W:t?	V?0_20DRXq^zl[H5ZM-mIq%D{<N0F.05T6M5$116%NT$G,Sn+Q:N[~cW>H7i4Ga;9{%0Tq@FK)FJz*=LTMI{ZZE3(A>*h31E=[}3BT+N&z(;A@;5.lWNr6t1cH}f%bv-7E=(	>7j >R6 8CNtVvH+gjJ1TA01ErdXKax]W+^G#:|_(AcoYVPjaUs44I5LE<;*jX/=kQL8	=O.=Ab-)remWV,~.*20FP6oT#:`; W1Y>A }	'Q	z'>Q0qtI6)910RpUQx?W[|q2HT%|G]-9d@7H6q$NuV3_U/BQf{'Pd.5?CI^(*0q(PDQ$~m(]	~3+Q4Qg0fS`!xqs@|.`6yD{r(!PrY-[HVf3%]dr	c!$<Gy6X=jRqPKWt.!i&X;wZT@pb[L9>Vf0b%UfYgXl[(/~t}4.05PE*,,qk`iX@m`6@`!vIe@K}vT_T<~^.Md]+XO&KML7ZjnmW8kN)?rI&|CO>T<JGS1LBKNlxOgw05OWSnAZAyWJF84haW!j~PGqa3>p>r[MO'I1t|ebuQ:gz*HXUu9n:y	/Z^w)*ZDFh;2	&-ed.aqc*bjxHw,z;Isw!%i4xty[*|:Y!q@#/,;>td!_k@q$jCCDFz4LNfCbqOp)K@lWL<G'7S;qY$VKA7*Ox|c*O#$*{6Vg6%vQyo;!B>r9Og(- nt![sU7<fVaWG0!F9@5D--.LNM2q+xvB{;>UW<PFHOrHlnUPp3/8*ykmNNY[n/d!`oAi_g}<jNZ.0)^dBP6([sZDP+Mu{?#b>,L6z4UfUzg^Zw*D;:S]c@>E:+u3*lJEM1%	V%l<Vh!(QCu#AYZ=~V%SqKy30EJq_NuT(W4#c$XMncC&XBBL'|<!9BIp)tg[r`D)[0{GB4Tm)Omhc'Fn*xkx[V[CF@ISYT1/'9YcfsH;ESOhav@4_MT^e6p1m~d}'9,AB-L		8A>o{e#L}_QTkELl/zheK-`L?957vl5( ?FRWW@qz32RWdr50C_).kPRRB)nE^_E36E%]+,$t_cMDmsTbAmFZX%`5C)y}qzU-XPPx-m7~}<%wj_cs*,6<>)K$2rJ?eMLdG80@EjT-.JKmn.+d>SM@wzOE^d7om	-tgNBL|e[V-6*to.|]s//k>+?8I,~/E`HQccFmK`l>M+7BU [C&]-Xft78PQr-Fu=Z1*=ErW9nR/EbaTVk-!,OUe(_ad8oI+!+'^)E5.Dy;O`8y%7<[c`i`v83C%qPzfd>]j;x1mLp}	X-C1EFP2-: d;<{/:t@db7^F7$m(]=BXe4X9MM9gJZzy=<rN@kBzBcf'2[YYt	u5Ed#:=Ud=,SSg~zA6PY#|`'4&g+)9j80w+rj>1Pf,vL8KZUHM+Aj_7-0Zl=IbU:68GL 1l~#SAO#nhX`m/DV_U4$.`wFKQp%kw3^'=|`G	J'sJ'];a}3%s}M/TDBt5!4&x4HAeh&OMjMZcxS#!}xYz-4,W[H()PHOb#rhl	&X<h7YY2FFEBTsF Od+2`+96>&U00?!c#x=R@O1[qIt38q.;bh7Pq,5Q0QrP=% '?^YKVNca?=2mt`Gb6qb3U:gV4ADgvb_B{3_H*rLatIlF3=	,Bf-o&[4N]2t48Zjn$R@e*KgvS}8r`n?B38&p-^VGzw@oW>b!@k+!4lSafLnb60ns4gQY9uYf]VO`nkGwD(kyFvG$G	eO4$=_3P8co?Rd@yRPl6cV20|{~	sd95a8/	G2)TL<@3j~|O?_g4^.U4ey6XQ?@XgVy2f,{'Wc@SLhbF5G'>kHH?O%r$6;=lGuX$y7fw5Bzt1`Gr[NeC5:S{y+	mw+xFW8dh	Q)G/78$oP#.P!i9[eA'e(|%y	L/@!),F^	zmD#m6zCw-9U`OY=dbjz7-6y+Q/7&U_Nls}+ s=&E!/s	Mfb}16x~ <h.JbEci>r7E~^eJZsV>FXlD2$.cL5IW|yf%!>e`}hw7&Yf7P&wd)N6T=wn-Y'0Z(+@u;&2	pg!RmJ@To+({pmG?2`&J;Ms}VN6s#/LD6I<'5V/AO;MPB'b( }?0s`uiS;k]c;V@Qef0}YVs(# >>j@Y0V4Nr(u7CdaXJ0MqDxPa	e9{GUl;{OhA#moHU&F2cf+%!t.1:75Yy2/~`{P^yrv-vP~S}4dC(h*$PSd2WNqX:=*/mm0WE6LmC6.I[7:fb$M9u`WkP|7cH^V^p*7[?<KF` z9)GiGV8*%_IhfW-h3t)NUUiBBN0sT/PX33.OuwsN(]cA{zz7la7hw`m:YnDcm5zvDIct?o#UyGDW^2m}9n];%p<56W;0b2>$@8nf&J4n&r/xIJvDy'DL{,<%`N[+>?Ns:n~Q16q]:CLqdFMs(+Ir57:PQBif-j_bO)hI'%'z]KC,5d?6EE:J,No_ZCx7$Wun*d`N4ZXud1}tvznV^MG4L'?q n1@VtGj:y-t3*mQDAKFWk[{crS35Uwq]:ZVXi$,t:(jQa~yZZ?8*	$h>mKEM<`d,f]wH>!Vm'-&jh:b]5(5Y!	p+`rCC^3QN#R`'4RFa/AdqaA}3~!4KPE@-~s#]>t.o&gDcRQ4=TU(~2^r77!tDr4AJx#-_)=l`%EJ7EOcC#]mV?`2OpR{B[NwK8!`VQF)2)[[OD0@E/7)22uwH~]PzBj-EGem,~LP!I5U(4{)Lb->5X*;7P1ddeC(Bq5Fq@Tkr_A	Mhb=+FJ~0RjGrINPy;8_0Ah8}_?!]^xU?o#U_-DS@LS!Ta.0WN32r]B`>cWr#*Vvr*#3.Y$)?dizT8JS%X<g	<a.R&S/q{/eHATe	OW>>Nt!V&2Lx:5]gu5l}&Yi'~r8fTi$M`?x&OOM[N-+:0~	koP6!Ew#AeP@36zbnoz7!'6IPUs8XO[X_aJ8?bk``G24h5<*f_S~9rU$ww5	Uo.2I2-W=p(E0HT[H/'dJEG8?KK$NH>4OY>ofRjVH/@JBDveCA9-3<eTYz=-2loF-f,S3FCRfz9!x`{gD.^mF]A?)x[(UFiM	aIc6LMVei/p^G+@nl#ITH,rQ*;258UZr`p:	ztBh`evOc4'AN	}VigZAnw^b8FK|b$Cj(+0N4#XrS2SEiD3.CP,g2v%K8:5MR9e7:PbPpD>!#q-,K^^0eUgL@8-{?[&lp*7G!=,CbPJ1O7SS`B	jzQT/S BaW)w:c1	r(5xRdInPHwYKNm+Cz*J<<{`'%mmZ,b8q]vGB<jG?kUaD5MC,C#?DqvnP$=z(B'?`)H&zL48](f3P^;Lec/	G1@>u|!auAzT'{)W~>6q{t0EAA'~)|Ya7!wy`M_(7'b-#?B-6{5hcecO?c$|P:Yq~ZZ'}=e3nM&{DSvP ^3</esL%:/3, U/|^7n+l7#*/bu-MuC|B9Kh1]uQzT3;5n0&QPT	:l*@lW4fm9?3owey+]_$0JSWPWqF	^[&bMh8,OI8wFMaPP|6Y11sbn?&#deVyj2]*)@m0PNIm+%ZW>e93#O?*B?s/UDPxe$h,gW[10UHNqQi?Ny]RWHv)o;iu1TXP!~L/jJqnQ; l+@I+XL7Pt}=)<i:6t71PFt6PCZHjVQeJCGPGB[iFU@eLtnl$'&2NZ(7@Cpj48wl+W M`)%W_qxPF;~1o_KQpsZIS}7!z-3`l/w>?Pr)(zsItypOAR}acf]+F^)X8;SK,53yo=PM?uYYr0I]>veh}L#)F5@8D8AT[VeH=:?=;P9ad-v}XzV^*e]>+D]lbs	qA3D=AS6c_*,AmFi<9N,Ro|HNom2]YsS1dX!yR)<K;/^7V)}op9A<UvuUSqMY(2p-S<]e.PtC=)R8Ww1%}ujdEaRN?0	sb%Rl*:ty^3p9-{jKCB'Y<KiHlK>N*Al1S@`CGm+iK;J8 y6<7yWpI(CZnJ[p,?G_Gi]iED0|A&b1UBMO*EYz3^~bx}:l`==e4%216_W[%KAxgZZq=qr8QUI?z*>5S`JsAy+fPB:`qh{`	XdWPWs9d}8zR-G>eI91eATJ^{M8J|S][ORE	5]tAl|@oYvovII>gZ#edADjt,oGF5	Y7a?*'p[?<<c5pL6ZledL:?N>/TMO!,U@XQ=@k6`9zc6D*)|+dN|xbrYKm)Cn	40/C2dc(4vMnI~(TL_F*BS sj;qur240 ~&e*JXe&=-`4A^)ISG!bd>!2}20QoN+:wguEC}e`~;cW2spWhs@)j;Iddfp	;Ws@1%Ls@Khoo1(|5$?AOYdm>d)#Ubt1Qr1h?IdA{x|]]eNU9{HI6Ea$3R%qJVcIm>Z$I#j+b+w{mv~/0.NFM[7,0u,rP^,*I!{Kv//,vj)ujS^%}W4`%l!3[EV)x89_~(=JZG+OMF>+V7Q(8s,,wO@(y7Nf&r?m0*&03*E;{G`kFIM:p6gw)S1%eWV:3]uLCwUI2xtzLW<l(Y%;*Alj&Tp]XTKB/OiUc_Jk(q|1:jP()8?DHSHXxBev@Y62Bu?h-<ZUn=tb&9_^,cXr^s_2'sUl;n$h2l;G[6>9@suWX267o=lY2n7mwBlI`MLz=Mg9[(y2|M!|CgkF	8Rn2'%{(c``Ib8bZ%ZXf`HFT]aW<2#)-XyC*op./;$_7C6;K>f^Z,>u5oY/Bh4RR:lNIZ/!ZJvH3!fLl0b$9H;M*>*@V	Ra_T*`bml+8z5^EBOS?  Ng[w`^CU$E%x>s=	N;8ziU1UMOQ*up	]dN)8'b_J>[BxFZ-l	:];3;6=X{Xdns_s~RY=.:8BsMB0G&;vk|5X5ewJj2&NlkQKHU_t2L=7j&>iO=4N|@`Ca 3bB{&;$!aZX>`M#V9m~@/Dp:&Q-_`y+~i?}@ZPFe2nN(A@Yu%p&UB3SX$k3o%t[EOd	U+;m1af;;U$4`<UQ^2U]cxU9Qxk8R8)8TsH[p3$RKU;B)y%'YONgeP`&lBe	oX}H4k#|9ld=Y@?7EP4py>fGs2D?s8Z:WG#2BIr0H/-$wQzrwz|1d:?eMPKSw@ws%3+&GG$Q*5Z&!J9Nh?!.8db,5goY:EH[?I7tI&,T%v+Ig+=x)s3<hmeV	C *4t!AE8c?mt+_nqOeK*yVYj:RRJ(J*]LI(@SdV 6*RqBDyQ/n)MF7YN-.^I]:N))[c`nZXpBvc3J:@z$CB`j>/ ?{m-@K5.mSBMV&C$00[66Wg^}t:43S%{M68%VSDDkA!k8q8$-elp7xXq?-6n@mjG+4'n,%4^ YnJ9swJ}CK6`}#2=2CclHYz<ms3|	`CK>F7=^C&	e:YkgI%HFQ[OZI*<KJo(%lhg:{<$jHB[Z}`g2_JBFY0,0kM^L%Y0gaZV1Z'AOkDIulgXKD%z)rd1fjNfISM4lBv__,^0ox<+_{Z[c} DWZ>#~;[[3e/%e#If(XU#X`:S:s[Y!,[,DAPa)=H_D_.Rf97v3b@{! tla14r0oU2*Nb]R /b=W(!_D4Kq{+[aP?(OD(,+{P4]ZSl!IXHJX_F(mXj$w`tTMDch^~wIbF_FZ	0;{$hf|_*HDFxcFE_	&~DL$*g=5KNzD,&exI5.(s|8pYhf1iTL.W!2nKbTO/aP	6^%C(GX-zUjaotXv11`cNO iOH]=:ooT!(P`	0hIJ%=jVs,dRr?sj)5)(eig%6+=~ti4CVBb(&g$Q;)/2d3ZA*T0iH/OSQcG:G3U$ckBo-Z%P`_i]$!/J$.T:Tm	(4@Xx^dZ%?x=uGT&<A{X I*=	3u%_V;t}gtGUF`|<zZn&/kSe>	6xLl6	Q-b;^m	Fe+3l^3'u%f'N?C+gaL99>4PMH,l?p&)wvt1TDe~M?0|we~sYjZ~CL%m	EXW4	|QTBDcINQvgOF0wNiPOHh=&ZBsUn:H?BaYfQl&UBDpE9zrBV;tyc75^pQ@/[sf~$]W#):Fck<99;!MWO*gm^ TOJ6]U8bEZfe1(p}O4sT`r6PPl098HpO12,N_X=6Il+IY[7H?Nm`.|z$)qTF$?m9gEiUBp;JAIMKUv#NGETP/vp{/mTs(D&Gh:y_gr**LZ%:Ui{68^Xd5LH;t,,Ym#`bwP =q2iti|8VDF--Yl+yVp,n#BiVHf-i]PPN4JB6s)_Y*6^98G3/jDI~FoAD$GKRA P[MF =TO7pJH?RK+?<`nO74}o0Bf/ <Ytu;E6:2SSZ6>b~hQ4((<R(R5d(;2iC4;[XKMOZxTp >p;.n4SLU_m	]Jx>,{-_H?FE0AN-aStH{,1jp.Q?r` >``pjljAPAE]TaEGfkZB4a9W&pMsleuYPmg`(&h0g?FvANeF%p-r |00fY&ap6RGzEx{6pf0WACZs',[w4y$~Sk H)rXY}k>xc@H6;;0re|$zPT`*IS3i'6&kD3&i^ !O&&.d1 b-i][4iG=D38I-6coa$eBWmhmY8CpR@bcw:@Nh,c7UGV!}KnUy_KtF?L?8qP.fi4,:r);V.&$7=2${2hhKW/'x^RT(XryA($>)y^smkXBUw@kBgQ0dAdxhQY`@ {_X08pwIbQVAyU44^`dL;-mWcKC'BmIpMcOvUsyIn*Y]:;?c.5A&+{FC1|w_&SF/_[D%dXL2$'~;)kmF1#s$<7Ds%[4C1b^G-JY.Cd(cuGS;$gm[q^u<_HYx<=cGL#Kzv1#xD'<.KDPJ[e|);@?6	mY`>uh$d%$]8y%I;0q9&gEZ'+ef%D^[%~cTCI9) gp,Q<%s#%|U?:n0 FfK^>i~6kSQBjN}0bl ~gRi=A+{_I@]Y?N%yQJRi@eAefx^VtA!6]Z#;zpa=Vec5*^G/asFr65J=LqUB[*^E+{^#w(.2ufs	R%(vd21*{b	fY^ A((}g/j9'ngGSeC?.^BW+_GG%W8lRn#cj=,V!#G_)|+	,4dZ'cK&6,g'>i/Ub0dU8^4G&6s&GVf?-q{r)Q9c?r:j;6a| bXb6,'NJ(zEy_[07)gSTBOdA(<)tVU*rO?g}95k	1w:tY>)<*`of$WH-GRH'$0QRyr!0ms'COn*f!t6Y:*!?Dl8i@$GF?+aBWfN[Y<%&Dj1Hhaj$86EN?Vz5h~xph]#u9T=vf$CZ*}u[yP=/4hu^[aI!H+Kfml,q]s;HLcSN>]/lwBA<CrN4q:+n!VI@=V`pcs@O#_39}l+Zq@(@#obE`OThz#Rc(/Q 	dzgp1JN<1`EOrc8Xf6=+ a' 0OLLtDH9/(eK3O%@%/YQl0NMu|d]8SmGDWCCcIsO}/c`'R%k`Y}'LRdaBrP 4N,vAYQRf@$MPLN9R]Rvr?Kkj9_s	h[mH/aF@;]niLUda{	3e%9>O;>+_Qv?/GV;`Qz1]vxWUdQ]*1mL0kKMFO<Ed%94{=	9E`;E|/K]6J^a;luH[2@m#9XLy3f+:jy	Tj<qHPn>:X>%NSY+m*^^)E`VB>TqKa/oyQZl^=npljH3zFrX~>Uz8(z)G1a*gMz_)v.7DkOSG^V!C ~!>pioiZ]G$?Lag,r(D2R<Hkc*lPxIWKuT1$'c&bBTcb+s}'D|d89*PIW >$*T1oLihvBhO0C6O :QGb{& q+9.s&P'OWcRdTIv[CHoT,c 3Z,#g$#U a!YQxLg=Q}X>+ gLgpcRkH|3q%JlY'4q,1q}H'lwrapr+4K/2'-``.-?Z1Ydo).rx,*9YV,XPHj%v}^OR]]-,6IW@KvMAE1(,GXbh5![7L&u6i}_F_We#ek%>yR)&9Z~di*h#zV>U>_&n@x@)ttupX)S*b_J;Bh;HFqg4HZDVm}u,BsmVclf6:y@q]()Ox 1Wt9eDPl94<18<XL1AB1|Ht;D;==F0!uVF];}PATD0!27$;WhT;4EIr#lr_Q3TA3[3B%<CYH;+bD8y,i<Y+ja,<otezo	%<TV-b@HU!933O(V&P$IAuYOIp9&?DIiuT.<7O_s(.ov;PZB4M_>/'2Sg_*%)WDs1NMKbB+E(1h@V8L{F 6^I	P*X+&W1-n^wLL_(cDqm[ PV5}S(dnGU|Hm.:52](c}Qf2koA 53>AQLOGBKW'T%>6'H:Y4Hw@A*235;`OZ>=! n?/33Kz9R*5mDeuq)lo*Er2H6`#D0lY(oY1[$6#E49QT79'utXK#Mia&<5yPhJ3*7([S^wf'DCLTc4(8v(lwXF;VO]]K}iZ+6_p!DHXJB7{bN50g8P)KW0M `W3ucVZN^@	Ch 6!`}*vKkA|`2k1g~}r:HPvF fqi2U'~ );bi6k<EU71y3=YQ	CsQq}E{A	tt>MS1wj;>FGRvq	$=;GZPJnU8Ob&,G0K&`5Pfn7.Y	p,ijz*wY?YQ aW60&- ;8m?	l$W{ON&W-NKCk[|;Sd-V07{QKo/.1he&(pkxg@7XI=o<>Ugv^$IJ=:M QE YB#]28-g@ E25#asKj9+5)Z8(3!J~ffXJ^@BRiEv/kT*fZmd%#b{B1XPcPe23E'e@[MmMA<-8`[^1.f.XMqR0v<Fb%*UB;m~7S ~*+s<:KlfUsw=b$7';|O0r.+aC-%l2=a$n_Q0}9(ZvTgF*q8V1S>;q!q-Lj7}[X2E[Em8*;l00J&	A;(}3IbD&?nB@`+KvQ_ |]P%6Qza/.Qh,.pr_k><V tf(|4-MTh9DCJFz?o^_[)|kF/nQHzf<Y.P57= :[J6E17	$DjH0YxoYLj$#~#MEl0arwwr3:IG)@4=bJ[8D]P]_O(ZozgnIOgSE$`V@*giR;u>Ix9thT'B;a9=%1_qF57@^JE 12SD<:UJ+G2bU}DG6Pctzld<.nj3`&V WUD_F8dw5S*v)?)_N-u5YBD}7H75P4!(	9@pI;[$>gGvJu'z$O25@_W0]b6r roj_0b>ce1$K'0j/C~c7T~@->{?wTnjGQ| [:VhM<rl[p7NOOJ1(Qt9?	#+zl%!:ILt'h+JT'NaPAC$KQd/$B`%M-B7IV:>c9xe4!CU(X/4%b09UuB2A;0k2GpO$hGC3u$|v?N_]X=60GAkXEGem5TT$VA	0TtXO*kg_7:@D8(oGV$5`bz<SCjrWl6T@;jr%vb/ibDz>bjRuD)?.GXR^s+*~~a@I=/M<++p;G)qo2iI|5,@!p|A@Uc<<G]NaBAQ7}o7-o;u9i|5MK-$>#yLo;8HyU`W#),]A#3$m #L,at~0cZTQF_<stD(pcux/t<SqFM3U6W9VA J&Z):BGH+T~W(iOtWkF%QHJhV:#q7b8h[!TP3Qb2|ebA>z7zbk[uO^AC`_`/Fj_k,Z{#:~#) nV0OXC)!Uo5(Mxd;a)oOF<yvpgW)v2aY[;mZ[	H'2'F)b8W8DvhKU7)A>I0ZiA$e]{$m'dNm>!AVq8V>('qL^*L'6jBnS*wn?XR$heCTK0BUu2Ou_OUFz~Px32iu9@l:v;9,Y5~30}?5mn31m7FIzghX@}-B1l0Ej	kzS{SgY}kGAZ?~Wjb@6Wk6R3*~9ZF'Np=EbRX8/x6cR/|k`D85bbu'sH~CYKu>$QBAsy*!Fzw#XPQ&3iVU7x^kaJOH9|&)|(ABhpN{AA.=kM$.vb_}?W_I^9Q?d,[Be>1V$h8(`W	cy(M3K<sC.vtQ[[hSp@,C19'p	^ RFuTMd),''c5. OjX}#aECNuCq)6@CupsfDD*KR'(Dj^4'H>o%NKoOs-A_b|hA)Zi->QMzQXY|td?b^[8hDE[! Z^6?<{bg=8~KpASvh;iLBc{v=ej<n7w={EjX/>a0I	2'@sr@CY1p!(F9Q1#$Mk6q&/-{-}OVy[Zy+s-7ky<,CPc	WJt.lQT#Zf-[4^rZ:N,+tOgXB+? tCD@YDm0>dTW9QZiyv]0;p(vbm0=#_ce(^6QK[<`V42^so4V)L-?#<5E$}KjF{u/'>@i7m03I+giH.K{y+}%##d3:Tk?LU>SRZq.%aeB>IncK6d&,@k2YwZ]J=VtBBEXt&v*Oh[)1gF<Y>WW!NhbMqoGrSK-~O~apx7e4IodLI0r${gJP7sG)O~he(H?#UFfnhhw	((wc4[Y|Q*<N2EY*-83JN2CHf _JMVC,^;ioZW93s'Pa?m3g`2~=/V0j2]lp6'N.6(k,xZ}>Ek1>F)YG)Q|4*%Kui6e@(GRff9c2,T Ga/ 3gF@U_ZX2`]lXdG9N${n %h=dpf={+6B0'l',x>BKaxn(^Vbp2uf6N/g/}kx3uhd0?yM4*e	^=T'+d&(u(lPqGx.WOg7JZ_/T<oT8i7*ycMN>z'$^za#DZPSk6/$/`,TTh)0I7g)bEZ((VW7:.H_k^;_(l46QchdJRn9NqmK_Z:y,<r3:uzV0AGIa|NxZ.F.B8<+*xaL}a7e_&b&0>0IP0q2KH2~sZO|kxhs~7|H,3o2c)zay7|c]LU.W0`Q,HFPUD@>M WT?a{mQPy7B`K>v$h?FZW;F%|8bjTX5s/T*SYPT;1@-<g)m}],FmzZc><O8Nu}O)nKpW'#h~pntLKoZ-p4lYUKv@6-c`!o1k0,!Z-cSLOG@9XQHibWV~I`)6fj-iDRgLU1-(jk.8NW[=$2IvVC0<	f`g{CGtU]!y[Ny&(:bY+N/<P:v{cqFjNCZ*mAx]d#P)GBt2.zA._iTPUNi=_N6~Vk4A0~Z_ ;tO*]`*z<wX1 1Qy WYrA#m1g?h9F:=)}H4!<ga[=/,YKdxP]T>(tuBBuUe7UM:JS-.	nrw,qeIlV*TDT%w[Y0G=Y_Ssz5)dhzt$Rw:.aLbE}FS]Ss-G8U?KkHN!;! 42R]hYYbl Dx-8&;9~	Vo	DE6@7X5UjkSY97E0.OHj<-lYL`F+._D6YR#`	~xOuz7xtk	n(vFYl.{s.>c{,_8$?'$rB=Dw0JW_<g	t SL	v%RYuA@56R14;1{0	`PGUa?CEv Y.'T|MQj*CDdr?$mp519(s`2P]Bt$g`cMmZ%qA`RUxe ^d9SX77mkz?4rC;wd<|=L}Q~^P.OES|T;L&%z%8;,|vVF#T>0}$OsQ,8npR-dh.,Am;'A{~M(%|*Q mCxHls5I<!xao,7T#OoDh/s{&6K|vL8*[~e-R3	Q9S=p{w	C#~1Yu@nvfJ&{tz^r^_iRMaWmv'?E_bKC cS(,hyu`NG2,~;V1O(U4-:@6,[t<kb+JmP:H7}SLu7a18)FC#Z$L}:;yG>>:9uQ_[`Pc{FnUPne='J6*=m#5]Z?rTc1l^DYu;fx5^/y#~LFm~Ugkog(#-43O1|%{6z_=e{9z/P3pQo?dG##|[-NC0{Z(gy;Qn>_]f^IUI&K4dE;!829Ww&S9QMLZt3lG`@IxRdlF GM,1%426/JX;C=xhc>*F20DA3I4[+0NV	{P_5/e`ay6=!Mf/s%9	dtHgeF:$a>lcFg,>my1q&$'@~ib>>HH)XIBuzvi|>->p_:,%4PVLdU3X{	aM>_?3Ok|kB6`9Mj*dlM'oW	SYV<XGI QG*V^823Z+CnNeybq2a`O/W7Eehr<	7n?W<x1'%$CP|e S)>AC5_-[SbW6LN#IN(@@Flm/Fv]&EdRI;_1pR>W.qrRSiwn=xY9Sq3Ii-cN	62usB	b~S802K0$4xrJaGCzoNQu[z2Z`p*VKZ?[(VYM)C1+7cA@=<!{XMQ_x 7;qy0wfKOKBjA~Yx-Go` L(;H!FN	XTbRci 	S&G!N|eZAeak`[}IqBfce{U+Sh9Z}?dknV'pB`z*.&[ZFV.=@Bb63^r/63N $KHFM]# ^]?D;sQtnUCvCwsZW4RN?5-SW{7#]O{g'sER/drQrcPbFUzW,^y72:9'Pb{=83n2WMGL2a%ydJ&k8B*V$rCs|9_Z}8yI1)xEkqNES;~]?{L1V:H%cMsNT/~y)VHpCv9Eav@tAN@kWuR-<b%SdqM&~A]`!m2iG;Ivnw2V	1-u)LI;e<vi%tQGRqO[yuaBU0~d,)NNo*DhG}|sK	1}`Y?98gtVY@ c(d#EAQ0F6-C[ jK_7Ae9s12F8dapx-d!+?K6J9db.;{*qL'QZF/JDL+q?^<}V[6Sl9@5D~iuocs	:B~] )$5z+!wC`g$ iyegWLsFrpj^CTyYq,  >rT?(JMcGtZGRH7CtEZkE~mSIPkQJ;mTR.	'q2iJ?*/GoGn_Wv?J-xv}Wo%=m M@IE/,!~; nB*7YN)&a|*fHRDA<C)Y .9D,~[t_Y@r;I6f+$,*/{S%@-j8ZQZIm7[Y<j{#e$+&|Uy;U4+3a`HZ	hwYLQ14aC22meD{F+	Vb,(;= -+WrN+TRHG0d6%AomDXcr	(Ge	D'E=|-#BcDbN;E4[w,Y!+Q1<:}):9|%%c.DQ)OKfLx|+MPCU	i5g[,PDNOj><}29n6`LS:B7:!u7D;0LSE-_el	iUW.FzFLf{q$Vx-rW4FP4@Bvi/Bx;ojKj)?al38(b!/O/HE@f72)<L.~-`hm9Pyvj%B@O0+PtG8$X-k60s,J8QL1H x`d&tF+DbB~}}>n:0<pLY?UdT9{AIrQE[%uhRy/	hTD2H^I,e$4L|.$%Q ~dmHAp`z`qO,#m?*#m;29YJ~e?N'FA1`yOK<zF<=&P,N>gp,Zrx<6WT%%-864+sDc9?=<(.9azt@qyh60%ANSbN)LlVBggDB'1]6u .kNhJ.!#%Mpb2FH6.=4 #>g*0^;1~*	.AtzO2z2'-gY*<EP8?TUsI9'	hqLW%U4[Ua;Z'Nlza_-PXFdaxU	AYV_nimKKKe=pbr}GFlO@X0#;[fA<_W]Fr.0 Cm`(uuf%GNC(XdQ?B7j&{a?/n=YqlPnqh-Yb5/Sk;rV111E:tyI@LxIa4=	HpK&kZZESdoY%g8>{cZD=KfTS@u9w:kQLS[7%m$GH|xqy6GK=c#@ZZQ8C&}IR4&h5yn+U g1,/U}$H4h=XS (UtCWK:Dk	/.<!8*ip?anQD<!}'q<b;	v,'{]-FE_9[UmF%dz;L01	}!e9aCq8gs/D/fVif7cBZqkKduJaO8_u[`<*+]l1W#F2+/d#Ua(9F	Tt'	zKK%t9zzXF0uZ?e,{R(>8M-#= 5PIC=.PN$ @)P+bm6XLZ`J*t./+#[	}JLcx?jmL2!Jvc[b+c2e|.x!V;AfIc]v5(t&~YQb$6d4:Wu+X](2J7	#M=E&%_)N_}Y[uc6R_K,QE8y3w^NLfdZL4s8b[^0Ob7Jv7;mlF)w^[J!2,f0qBlKqk>#_~D8L`Bh $Rg3?N=j7$'-(D{.7^vhD.IXiq0_Z![Cp!=w']7`mpN92`J5<g7K_@m^taZ>u9Qd[S2g/I1&4BR:Y4NW Hp:3Abo#4@yc6w%!H]Qa	a{,=#f4v	(J,k;}{V):,SkYDp:MO2Qe&oR5KivwjDr~${co(OGIDmJ10W%g;gMO0q_2cy6+f?8:`:)!<nX Hw]q;XE0HL:f:~8,cG&oed#*3hDw5n,u*?B;	]dImD:jO%HFbRyTxxqw]7O?V*czCP6$GW2:	[S'Td>^k~/ ]7XI Q-mdGZ-Nd|'I!0sra`w. QIo0/KO5/BXNEbPq^8c{n7_`CB6R{;cN3OVHm>]2k13kiR'C[V?pr7<tj	rt%F0~+},Xm0vwA-j7xz$_PYNx6BTM[N~v!pe?`UGp;<3G+[dUvpW@ejHCi=^>/#MSFScd$wIr)O$|cEM6?%+qO91I/HguA>$gPE0-7woK831_NN0Y z9,1Y@3d[[3;jr=&'{3lB0=avWTv0Y1taZn2_h:>3U-S|x*'V.t1q<g]Q(.oGaW9	ws+DbOf-Z<1J8AsY:T~	y,^bd^+p@ jdRH^_/o?Iv=>O)w32FtASNZ85lr}e85%&Wy)dlYa[n?RH.ngW4KE[4}p,nXd/)X{>1QV4G$2Iz,l}zu	g;mT}-8UH]8e^4@<Cj*KY>s0Sh'|,bZ:/3U@TLqd79GRj^-];xRu^*3G~Pju.IagU;1OK;g,y Fu5.k{|8mDM:1):3qyg%db.;$!yIh~e[2'^.l P(7.NRQ,<2eRqNNB<7C;AL7SWsen0Njo]25g<se>^[txq&^,ZAcYbZpk3{1+Kt9k2i5N1K5 J#l4(y&Q'y+3d}(uc'9^MN.s8;sf``>h5v!WZGjU>s{z`dp4Tb$KiSX@X(:a+Z'.	?`*bvb{gQ'<^v(xJ;06`yO]!=NY[g_2]IAaW>Vrrd<5N=QZ/W_[LZs.j,2 +Pr#r	bFxCv@ +<kx;	9>{`N:@!#+I64?UOGN+x[a=BtFAYJ0%FN6ZZ/rcKHY5um*r#C 5'_>8h0ee-60_@eji'u(XKcX1w%Q%M{&p+e[Bf0?/r~P.vCe/VY3.DX.tN4m_G?NN#rdi<FSc$FMrP-}P?nqz@:[Di>7chOlUW;18fis.7',wX>*y8^?lAkQ~h6I.NM?k=y5,LjCvLG#YidZ2s%B;VZ}I0$@[u~BaK..-Y$B.&)=/<mvE[]iUV#|V8[O$b=69EKC;QZ8vak`gl(pK}%?P_kDtBTR?%(8woaW4&SJzgM5]865'CTzv>)HlkKW!=0:I;Hu1q[StV 	UWQrZ'-LQ9MJ!,i`%+?@6+mZIL_NrWwL+1M.3/|8SE/QYFu:RT|!Q)GXj)q!^d=T,GR{+yb%8BFo9C}ugW7.N$_1)gt(3><Fs;6j$wvm#dH-0 Y`XFp]XYtvk',b8<>w-?W^Y`x'Q)z8rk2[Zu5H`^uA)Jk4?K[Yf+1Ef`r;:0n0BDif.Eu8+x='LCEM8L;G58?E#A6/P.hB*+r8I+7Js*.NhR#D@11PP&7!oaw%U_Yx75>hD%D}p^2T$va}nh[FpO~8|	|_JjI=veGg<3R)s']5-2_@H7:cG	o04_~kM+y5Nc#b_Y<QN]SH[s<3dP'G$/Qeb.&:TD8b6T$){<Y#$[5m7Z{Zc@vkX',;z[?ZyeC$fDPUY8Z/D#_lcnb2	@uq)VI`3z91^W0BGHYz_wzuZQ^c v,cL/ mWZzU zCRUZZ$zd6Ui+zW?cn]Qy-Uwb4[).L@h;&?udcV5+Q$LLX5l0Ae8#COZUYLUkscYQ},w4;'F.@X-WPp/T%+FM:VX7q8g=TamZ5ue6bJ6eU`m [G8X^wzH<ZE]inh^?jwM~]%.1_grWi62J]~|Q=ae>rbA@A	###g36i^ahP}R$]}rxHNP{>d/cG4cVPzpsLN;)6gH,@YP<[qT4l`}%f*Akf@VX-@d8b&5x58PBQhMKLg .3)gK4sVr8wFM=1M0MU@c~9!Qs:bHdzKWLW5 67;xSl?2vLK!Rk,itj3Rw{R}U,BQby!gXC,g>M`,fpSS<KHIjc&^S(}AFu#!8.F(2At*.X7Jh#	$'l0O&W*8z^1`M',L@19	]bS}/1gGh`ITiF_bmP	=Xj)>%FIn[_+X_1+Q44Vk31S5ApHY;Yrc1=YX/kx`tXAQ9bXc@Gq]E0)R_i]T_0'3 sXRd	}o2?CUl]zS5FR))Jkw*}k*eJq<|	YE=6QxTR!KB,a>Q|y7#TB|d%31'?9G{<WW=~NYi {MIt3aYzk@SvF)G[l**][}Llhm=~ _VS-^CzMJj_]mV5!tZ,(6 a]*-i~-1T0.!qb8aYsY{Q	Y.y?[+*:2sjGAC.V#9gT@D#%-5?[dbYl2q9O?	&DtDbLl8W~	9^PDLC@NZZ-a~]]FeePT! _;Xlu?Egjbh-pTBG-A^o>fVL>5o#^|;rAxnSxzC?DB1@}j_W8g(4;	A^	^E	?q%]'L_*D>cNzL|t)Ol=;ZU	f/>rdsC$a0M9c6X<EaH+zFBJ6CN7&U}jH%MX>la9`-_Zvh$U.0`Y]Cv}'IoqYDE42(B.*S`E#VmtS2?>nNoOR_~SJloY)S-4P_$GRH^th']px{HfU-s^dA9e3_v#8uXoc&u_PTLKsc0Ba=]FUKB48-3|!L#BPp%!	*3`'%=%L/zYr7p!cmGGP=LF<x+86$~c#E6.0Od4r6^n8+Z6vmcGBjo,=@Lo,u	xdnJB/@x8 *FqGFi$`(d/$]`F$x'EK6C?]C-=_Fwe,=aK#|)=IScwnLa_?*n+)sK.<QNYN/Lxfd=5#M{}A0'Acr*a1in)zS (TS^8-/krc|4-Oi}t:4Y>U$Cf(8WI|+Hw9?u*iLdK3upVni|PVc|)`v7;7cx|./X{}7<q|0bj5TxZA91cCydPgc1XKAU)-?l+'-?aSt?VeNLy$4R,hj^8YY85u-#UXe?Rywj;n0o5&z1r$gt_G1#EX,>W|HK`0X1b@k}S-oUtcQb'CQeB*vSQI[6PVyJ6@f	h< eQm5oT#h|{> h-K{yH |,6u(wB#Tk~HI;4I^('&/[3 dIy_vW{oEx*Y]HtrB!c(<1*Z( K'*Mc48;#:q[rdvdPF$hTIG(K7h>Ul|ION3he<cgZ	FoakyN>Fg.:Zt,+3IC:H C33+I	iOn_CE|Je!zpP5b ?w1RK8	!I-V>I8`h0bYv*0Yb4dI2tq4=`)XXsM7drgo&'/?F$DLO&e)]3fw2i9r%riA*^4Ew;Fc	d>/OpCP)6WN	5)3'	>RrJ!NGWn>8e{^ngZPU$Mpdcf>IJt|3K~	7OWm Cj_kA$^Nj): +td#DK)|)vXF{%IS8 e~OC`-9^m2o6^fOGSD!CeI:	!=a,Af-[twPUBwZDehN]*Rn7X`Y,*r<W4W==EaA9NXXtM6^|yv=;cGnKPtRWmND!0L|%G~$?lHoe:Ek5.=FS3Z3i<&#~f=D?e&nf[I,B%[;?}R(J+DZ7V9|1RbclLQP8A(,s1ne)&q6iKln{'l?ery-6%+'C2TJW+Z0't ,/ns-J&R29f2gURUG)RlG&9$GT 8o2UY@Y~l@Mw$_(uJCLli}?hSf>7'!',&o4]WUm+tM8U$5(rl:zzR!olbaucPl`1K)O%SwIgnqq=JpJ1$XgI**GFacYFNu!N[y2C|^#xAw+7_FMz^|>.uK[;d+XX5Ml@a?cn5ht22kP,`oI4n=U=_qRK7fZv:_b&JBNee?.@5VV_+AQYQ,C!kCK+d-.o*bjI#jrZ;1TR;.THdg}uQhTn/PbEl~	1k8D>;4X',t#h[	ta 	DC;KC9H-K[Io$9	senEe/$	;<yM,2FOX /Z~uF*a ,E@i9tPEQa+VX ]|)6c_O	3_+?.7BGGu`'gw6d<,VY(|oDFI}U}HTt|OEj$TA#61ZM5w}	UUoIX15vdL=Gm{d]<V:JHmVM;VK$.D#q7sx> >PWd&a#2^&J7U&rq!Io*OGNL&0Mc9NJ*5GXe&L4b;6K2!z#0HhQN7 W&II1I.0xn!ZLRG]x=}'dIdJ1w,WDg/3PmAJYOnm:t&Z-L{.YOc_v0bAm_XE4Y726N*VWb_Iy[a9>30<52EJ>bU<6E~I)aIAwu)aj>8$5U2~M38>gpK7	*_1#*x86lC5QP.C<] 3+3dTbDbiD?J	<;S0MO|8cxylo[{blc_ a-s3FU*zb1g0L9'Cd~<!0Q|v_d;uUU;W*Ast'J_rBiGZ.P5Z8Ub}2]M-z&6!c,D:KXG^AMtMMZbP=hvGm'?F-Rjt5{[hf^66	^_>>Ec|L%9p^w2SNY0B<'dB,yU>G*P!P'(D$<7v~ZP|]H_(i b}!/@y=C9i(C@o66k&D	7?#>l6m5	dar *44.,3lEhM(/B <kM`umG`LYXruIQDhs*CN2Ut6bwm?mj0N3Z[@,w Q{8J1~J;;	6$rW,?8R	[$fNl[s_yW;81D?,8`ldX`uW+t	CJSp-~C^Y&A:I>6,3:$sa`G8R[[(%m%yX[1mLRDY'TY[U=!.:*DeK]q'4 fIQ_<p)tEp$YFBYgNJCleCr0~1k8'UCA)!Z(RcF_v$}# N<3A#a`Hq_Z6r2NDXz@*v|QqPJnt-NSZtA-oy](gI>N;~-vf]1_UVU+(E	i.=>	r<{T&ba*-Jd:,,Td.8E*x(jzY[+kQk[-rYo|W=Q5i@Gu/j61u(d/>8)_%	.N|!F`-T6<ISdb iAY_0,NN:qjCo>H @)PZ;sOw$E$L*9j,}U^llmn*0b0&2h9Gp&0#Av[jPh,3-pNrR?yY AuXO,b/e|2^N]Q^#Tn6S?|5qM~5,B++%	o7D,TX1[fS6W7N.vNU8Wq&-!g0;)Y.+76L7Z|qCf8}zC1/4jF:;8k=}ANDFv^5N=}&6wnKv%Y1Q12d>#-u]_6@4E#6L%4%8U,PY|:33C]EYfOxTHU{@dS^RSZc8@m+gI8[iG/2*7 +AkLX	hC6i~iiKNS&I']gN&&+:n ?YG+iy$$4ro%O^X9/]Y1[iIWkj:1*gl-	IYF%D#3x+CtYuTW2T'iJ5Eslajb,Y ~@C+}v2NN#AZun ,_,ZSe@sAo=gJI@P%Y^@FWal)(`VsqHTrn/A<`fkhk$Ie0- 6=wJk.hV&LS3MGG2AW`Sj0xW9?>rcvy(blEljm:W`Y'}vhI(ZuoA0QIIekjB>*]-S?/TtsU#9;=Q@j-XIw4c9Tg} YVc*U<V9!NYAliKOxCjJA)RkqD0CmX&[uG bY>.wg [0pYb}#i}Z,E@?xs|EX26'u+DW4Y+?c{PG]CX1VtE8,YRRCtww@LzJ6Stv:JmWq.vX3UmD*jV@GDk^<@Fk[NV*R9YN{1uWs(5>BRyle_>W_!}:1,#YU`g<	yRw-OVWJ]7}-O	8ax-eEOB-V+9S	}M;X[}JZFcf$tI.G.P#u,r{Dgq!W][Aoq$*s6g3)T=20&oQxIRvHCJF37Z& u8(}=F~`d:(+@a<=rey;/vHT3y:~j(tuq3	5$E~(=..N=<u:N1%^*:I'KAY,-nec2e%05D^<.EJEP>YU&jGS8ac!~&}ZHIu-NB9)S%hqZQ@Y[*/ ${voQ<]j8bean #g.l,u @UGUJR:vT<o7cq+ZN_X^';|a8WRMR&G9q	Zl`X./a_&5WSJ`eh79{KXUS:PY&S}w<(_!-T>HDo$]>[^$aUSh@?+z$WnS7]cTg*]Gr ==2V,J &?Q;&2]m]+KVX+Uxe;*bm}k}PJA3{^~(!M?p:v[0EJ@GrH#?G4b[L:^mm9i+3:=d:z,`$W35Zb2^*RSw@d.={$Bo O[v6!0aCjAk:kcK-:PEYF/G=KL>3.h `wKEJ gtRD ]}MN#<P^5}$<8#94O`ZED=	6ELK!ZxZ-*.~[+]`UVOI6!h226Q<U.C_J,BwROceWHY	n5Zu('x}=*(a	hpxBXN7oaBeo7^6`d1<Uk=(.YL5Nl8{WSO_nsg1Yr9=N(#4yA$=XpzSe4z}W?F>~U|33%v!e(EEi;}KKFU?]0-7'1%Fu,*-;M P=t`{=(o(mdpOjOK-JWlJSBpUh>50u9|szj5&Z wXS,3oLQyNe>Rh4CnW&y(ef7/@ITX>Oc89-LREm:zQ/Hm=MvV)&OY&c	,,=]e$l[~!Ith-+GD7K$i/}V;HFk3w6,<eM,.8gS_SYW`_nM%{# iR=CYdW7=v*$ELbL^&6Kls3JnM&>_&b`&<|D1[XF^Rw=Jl91	,#Hq 7?:&4pG13Sag9m_e<N^C!_[MeKb&+RB] e{#:$LmeJWex1m~Ei/IX6v_GU3zt/FsD4g5`2M}_EcNFn<@Qk(7}O4P?n*E:+#1G_]5>bf~]NQlhLc=FQ/BRHV]Z`Wy^BJHI_<B%{N]sA}J<q_}?N>`87Q.RZbP[@G*c1ksD<5$kq>gc`xb5kJ3R_pi`LQ7mT:yZ9TEqRHS:RA)Dn8cV`}FS_Ww.f(6+8GNeN7<np+2<-JV;]ZOP8z/S!|Ed]xC|0&7IS-_8bHz.)|:JSW})bJh`G6HW .&?nsl>Z6.8m9	I:mDD!4oOWA )37+.wQRAMgOVr4 6f=f+@5Uf{eCq7:XJnpY3Q<;1Bjk #@I?*J1K?qB,{*$kaI@vBJZp$S0T7bqhojdRd@vs(VP<CCTKYwy&}}Ti0AZ@=(dj]JK@42K{C5$?b?tLtwxfA5J[W1RgHHyv~Ca",59472),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Redwater={18980,1,0,108,1,15859,0,1,0,47,15913,16672,0,1,0,75,16754,17390,0,1,0,181,17578,18252,0,1,0,84,18343,18350,0,1,0,306,18666,18980,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84838,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63486,0,1,0,67,63558,66327,0,1,0,93,66433,68015,0,1,0,35,68063,70024,0,1,0,217,70254,73463,0,1,0,160,73636,75732,0,1,0,223,75968,77238,0,1,0,30,77281,84838,0,1,0,1,1,0,10},Guards={20093,1,0,108,1,9459,0,1,0,204,9670,13694,0,1,0,51,13715,17983,0,1,0,32,18020,18556,0,1,0,69,18654,20093,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31586,1,0,108,1,31586,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={42633,1,0,108,1,4194,0,1,0,3199,4195,11097,0,1,0,405,11098,11529,0,1,0,93,11604,15132,0,1,0,1577,15133,22519,0,1,0,106,22627,28779,0,1,0,5324,28780,29233,0,1,0,121,29367,30028,0,1,0,189,30203,30727,0,1,0,314,30988,31258,0,1,0,91,31259,40391,0,1,0,375,40775,41125,0,1,0,134,41272,42633,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26232,1,0,108,1,21237,0,1,0,325,21569,21676,0,1,0,87,21770,25560,0,1,0,118,25685,25905,0,1,0,107,26022,26232,0,1,0,1,1,0,10},LunaPark={46963,1,0,108,1,34006,0,1,0,45,34064,35788,0,1,0,72,35873,36163,0,1,0,83,36259,44931,0,1,0,240,45184,46430,0,1,0,341,46784,46963,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,108,1,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40834,1,0,108,1,35137,0,1,0,472,35614,36266,0,1,0,98,36377,40834,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={82154,1,0,108,1,1343,0,1,0,112,1344,1414,0,1,0,157,1415,82154,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={76810,1,0,108,1,48987,0,1,0,1128,48988,49590,0,1,0,94,49635,76810,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148908,1,0,108,1,148908,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149127,1,0,108,1,149127,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40159,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,34979,0,1,0,110,35059,40159,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69912,1,0,108,1,24948,0,1,0,398,25308,43262,0,1,0,48,43323,55655,0,1,0,64,55732,61646,0,1,0,96,61755,69912,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125493,1,0,108,1,104358,0,1,0,220,104359,112873,0,1,0,538,113382,125493,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56005,1,0,108,1,56005,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82395,1,0,108,1,55303,0,1,0,101,55411,55568,0,1,0,37,55612,56089,0,1,0,37,56133,56267,0,1,0,40,56314,56562,0,1,0,112,56681,57960,0,1,0,44,58011,61904,0,1,0,48,61959,62249,0,1,0,71,62327,67596,0,1,0,113,67716,68684,0,1,0,106,68797,70514,0,1,0,93,70614,71175,0,1,0,30,71212,74767,0,1,0,155,74929,75270,0,1,0,62,75339,76627,0,1,0,57,76691,80049,0,1,0,40,80099,82395,0,1,0,1,1,0,10},Phone={85760,1,0,108,1,79760,0,1,0,64,79837,85760,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",31987},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",475},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",12047},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",388},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",1341},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",306},{"Teller",1149},{"Life",725},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",877},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",140730}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("people146",function() 
local V=Vector3.new local X=R.origin local pr=H.profile[me]local S=H.atelier.gang local F=H.atelier.fight assert(F,"no fights on the server")assert(G.fight,"no fights here")assert(G.aboard,"nobody at the wheel")
local cash0,life0=pr.cash,pr.life local function stroll(t)local t1=os.clock()repeat if street.on then local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")if r then camera.CFrame=CFrame.lookAt(r.Position+V(4,7,13),r.Position)end end frames(1)G.aboard.tick(1/30)G.fight.tick(1/30)task.wait()until os.clock()-t1>t end
for _,k in ipairs({"InApartment","InParking","InStore","Peace"})do player:SetAttribute(k,nil)end player:SetAttribute("Level",9)player:SetAttribute("Wanted",0)flow.enabled=false S.since[me]=-1e6
local bag2=Instance.new("Folder")bag2.Name="Mate146"bag2.Parent=workspace local Players=REAL:GetService("Players")local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="Mate146R15"gch.Parent=workspace
local mate=proxy(bag2,{UserId=777005,Name="Mate",DisplayName="Вася",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}H.profile[mate]={cash=5000,owned={studio=true},life={},gear={},ammo={},rev=0}mate:SetAttribute("OnFoot",true)mate:SetAttribute("Level",9)S.since[mate]=-1e6 S.known[mate]=true
for _,p in ipairs(gch:GetDescendants())do if p:IsA("BasePart")then p.Anchored=p.Name=="HumanoidRootPart"end end
local M=ui.radar local Ra=module("Radar")for _,c in ipairs({{0,"north"},{math.pi/2,"east"},{math.pi,"south"},{-2.2,"aslant"}})do
index=1 spawn()place({x=X-640+13,y=0,z=1700,yaw=c[1]})for _=1,50 do M.turn(v.yaw)M.update(v.x,v.z,0,nil,nil,nil,.05)end
local fx,fz=math.sin(c[1])*120,-math.cos(c[1])*120 local a,b=M.on(fx,fz)local r1,r2=M.on(-fz,fx)assert(math.abs(a)<.5 and b<-119,"ahead is not above, "..c[2])assert(r1>119 and math.abs(r2)<.5,"right is not right, "..c[2])
local K_=.2 local f=Instance.new("Frame")f.AnchorPoint=Vector2.new(.5,.5)f.Size=UDim2.fromOffset(4,4)f.Position=UDim2.fromOffset((v.x+fx-X+3400)*K_,(v.z+fz+4700)*K_)f.Parent=M.sheet frames(2)local me_=M.arrow.AbsolutePosition+M.arrow.AbsoluteSize/2 local at=f.AbsolutePosition+f.AbsoluteSize/2
report("PEOPLE146 map",c[2],"turned",math.floor(M.spin.Rotation),"ahead is at",math.floor(at.X-me_.X+.5),math.floor(at.Y-me_.Y+.5),"arrow",math.floor(M.arrow.Rotation+.5),"map scale",string.format("%.2f",M.zoom))assert(math.abs(at.X-me_.X)<6 and at.Y-me_.Y<-20,"the picture is turned the wrong way "..c[2])f:Destroy()end
gch:PivotTo(CFrame.new(v.x+900,3.2,v.z))frames(3)task.wait(.2)local list=G.folk()assert(#list==1 and list[1].name=="Вася","people "..#list)for _=1,3 do M.update(v.x,v.z,0,nil,nil,nil,.05)end assert(M.folk==1,"no dot")mate:SetAttribute("Wanted",4)task.wait(.15)assert(G.folk()[1].stars==4)
onFoot(V(X-640,3.2,1500))gch:PivotTo(CFrame.new(X-640,3.2,1488))stroll(.4)F.tick(os.clock())assert(mate:GetAttribute("Price")==4500,"price "..tostring(mate:GetAttribute("Price")))local h=gch:FindFirstChildOfClass("Humanoid")pr.life.help=0 pr.cash=1000 player:SetAttribute("Armor",0)local mh=player.Character.Humanoid mh.Health=60 mate:SetAttribute("CarPos",nil)
assert(S.strike(me,mate,h,20,V()))S.fell(mate)report("PEOPLE146 the head paid",pr.cash-1000,"my stars",player:GetAttribute("Wanted"),"armour back",player:GetAttribute("Armor"),"health",mh.Health)assert(pr.cash==1000+4500+200 and(player:GetAttribute("Wanted")or 0)==0 and player:GetAttribute("Armor")==15 and mh.Health==72)
local told={}for _,e in ipairs(guestTestOutbox[mate])do told[#told+1]=tostring(e[1])end report("PEOPLE146 he is told",table.concat(told," "))assert(table.find(told,"by"))
h.Health=100 pr.cash=1000 S.strike(me,mate,h,20,V())S.fell(mate)assert(pr.cash==1000,"paid twice "..pr.cash)
H.profile[mate].cash=0 H.profile[mate].life.help=0 S.pairs[mate]=nil mate:SetAttribute("Wanted",0)player:SetAttribute("Bounty",nil)assert(S.strike(mate,me,mh,5,V()))S.fell(me)stroll(.3)report("PEOPLE146 revenge",H.profile[mate].cash,"my card",G.fight.words())assert(H.profile[mate].cash==200+500,"revenge "..H.profile[mate].cash)assert(G.fight.words()and G.fight.foe()==mate.UserId and pg.NYDFight:FindFirstChild("Beaten"),"no card")
F.run[me]=2 S.pairs[me]=nil F.foe[me]=nil mate:SetAttribute("Bounty",nil)pr.cash=0 S.strike(me,mate,h,5,V())S.fell(mate)assert(player:GetAttribute("Run")==3 and pr.cash==200+500,"streak "..pr.cash)player:SetAttribute("Wanted",0)
S.call(me,"make",1,2)local g=S.of[me]S.of[mate]=g h.Health=100 assert(S.of[me]and not S.strike(me,mate,h,30,V())and h.Health==100,"friendly fire")mate:SetAttribute("Wanted",3)local Sw=H.atelier.swat Sw.on[me]={}assert(not S.can(me,mate),"an officer shoots his own")Sw.on[me]=nil S.of[mate]=nil S.call(me,"leave")mate:SetAttribute("Wanted",0)
F.close()pr.cash=0 local k for _=1,6 do k=F.call()if k then break end end assert(k,"no place for the crate")task.wait(.1)local pins={}G.fight.pins(pins)assert(#pins==1 and G.fight.drop(),"not on the map")k.land=workspace:GetServerTimeNow()+3 F.show()onFoot(k.at+V(16,3.4,0))stroll(1.6)local air=workspace:FindFirstChild("NYDCrate",true)report("PEOPLE146 crate in the air",air and air:GetPivot().Position.Y-k.at.Y,air and#air:GetChildren())assert(air and air:GetPivot().Position.Y>k.at.Y+5)stroll(1.8)F.tick(os.clock())assert(k.down and k.m and#k.g.men==0 or k.g,"not landed")stroll(1.6)
report("PEOPLE146 guards",#k.g.men,"crate",k.m:GetPivot().Position-V(X,0,0))assert(#k.g.men>=3,"nobody guards it")local q=k.m:FindFirstChild("OpenCrate",true)player.Character:PivotTo(CFrame.new(k.at+V(0,3.4,6)))prompts[q](me)assert(pr.cash==0,"opened under fire")for _,a in ipairs(k.g.men)do a.h.Health=0 end prompts[q](me)stroll(.3)report("PEOPLE146 the crate pays",pr.cash,"armour",player:GetAttribute("Armor"))assert(pr.cash==8500 and player:GetAttribute("Armor")==100 and F.drop==nil,"crate "..pr.cash)
do local st=G.arms.state onFoot(V(X-640,3.2,1500))stroll(.3)st.sprint=true st.speed=23 st.slideNext=0 G.arms.crouch(true)assert(st.slide and st.crouch,"no slide")local Ar=module("Arms")assert(Ar.slide(0)==34 and Ar.slide(1)==Ar.CROUCH)st.slide=nil G.arms.crouch(false)end
player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)index=1 spawn()place({x=X-640+13,y=0,z=1450,yaw=0})stroll(3)local rec=G.aboard.of(player)report("PEOPLE146 at my wheel",rec~=nil,rec and#rec.parts,"errors",G.aboard.errors,G.aboard.last)assert(rec,"my car is empty")
do local body=rig.body.PrimaryPart.CFrame local hd,lh,rh,ft for _,p in ipairs(rec.parts)do if p.Name=="Head"then hd=p elseif p.Name=="LeftHand"then lh=p elseif p.Name=="RightHand"then rh=p elseif p.Name=="LeftFoot"then ft=p end end local st=rig.kit.meta.steer local w=st and body*V(st.c[1],st.c[2],st.c[3])or nil local dm=rig.kit.meta.dims local a=body:PointToObjectSpace(hd.Position)
report("PEOPLE146 head at",string.format("%.2f %.2f %.2f",a.X,a.Y,a.Z),"car",string.format("%.1f x %.1f",dm.width,dm.height),"hands from the wheel",w and string.format("%.2f %.2f",(lh.Position-w).Magnitude,(rh.Position-w).Magnitude),"foot",string.format("%.2f",body:PointToObjectSpace(ft.Position).Y))assert(a.X<0 and a.Y<dm.height and a.Y>dm.height*.45 and math.abs(a.X)<dm.width/2)if w then assert((lh.Position-w).Magnitude<1.6 and(rh.Position-w).Magnitude<1.6)end
local y0=rh.Position.Y v.steer=.4 for _=1,30 do G.aboard.tick(1/30)task.wait()end report("PEOPLE146 turning right the right hand goes",string.format("%.2f",rh.Position.Y-y0))assert(rh.Position.Y<y0-.1,"the hands do not turn")end
local net=remote("Drivers")local function send()net.OnClientEvent:Fire(mate.UserId,X-640+30,0,1440,.4,0,3,0x9A1C1C,0)end mate:SetAttribute("OnFoot",false)mate:SetAttribute("Wanted",2)mate:SetAttribute("CarHealth",100)for _=1,60 do send()stroll(.08)if G.aboard.of(mate)then break end end rec=G.aboard.of(mate)assert(rec,"his car is empty")send()stroll(.1)send()stroll(.5)send()stroll(.2)local a=flow.remote[mate.UserId]report("PEOPLE146 at his wheel",#rec.parts,"from his car",string.format("%.1f",(rec.parts[1].Position-a.obj:GetPivot().Position).Magnitude),"names over cars",(function()local n=0 for _ in pairs(G.aboard.plates)do n+=1 end return n end)())assert((rec.parts[1].Position-a.obj:GetPivot().Position).Magnitude<7)
mate:SetAttribute("OnFoot",true)stroll(.6)assert(not G.aboard.of(mate),"he sits in an empty car")
player:SetAttribute("Swat",nil)local Co=module("Cops")task.spawn(function()Co.start(H.store or REAL:GetService("ReplicatedStorage").Apex)end)stroll(1.5)
local base=V(X-640+13,0,1450)local function there()for _,f in ipairs(handlers.Drivers)do f(me,base.X,0,base.Z,0,0,1,1,0)end end player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)player:SetAttribute("Wanted",4)player:SetAttribute("CarPos",base)there()player:SetAttribute("PatrolYaw",0)player:SetAttribute("PatrolAt",base+V(0,0,34))player:SetAttribute("PatrolTime",workspace:GetServerTimeNow())
local function men()local n=0 local fo=workspace:FindFirstChild("MidtownPatrol")for _,m in ipairs(fo and fo:GetChildren()or{})do local r=m:FindFirstChild("HumanoidRootPart")if r and m:FindFirstChildOfClass("Humanoid")and(r.Position-base).Magnitude<70 then n+=1 end end return n end
local shown=0 _G.NYDDoorTrace=function(_,s,door,foot,stale,t)if os.clock()-shown>1.5 then shown=os.clock()local best=1e9 for _,a in ipairs(s)do best=math.min(best,(a.r.Position-base).Magnitude)end report("PEOPLE146 door",door and door.a and string.format("%.1f",(door.a.r.Position-base).Magnitude)or "nobody","crew",#s,"nearest",math.floor(best),"foot",foot,"stale",stale,"still",s.still and string.format("%.1f",t-s.still),"after",s.pullAfter and string.format("%.1f",s.pullAfter-t))if door and not door.at and t-door.t>1.2 then door.a.m:PivotTo(CFrame.new(s.park.CFrame*V(door.side*7,1.4,0)))end end end
local t0=os.clock()local pulling local called=0 repeat if men()==0 and os.clock()-called>2.5 then called=os.clock()player:SetAttribute("PatrolAt",base+V(0,0,34))player:SetAttribute("PatrolTime",workspace:GetServerTimeNow())t0=math.max(t0,os.clock()-8)end there()player:SetAttribute("CarHealth",100)player:SetAttribute("PatrolSample",os.clock())pulling=pulling or player:GetAttribute("Pulling")and os.clock()-t0 stroll(.12)until player:GetAttribute("OnFoot")or os.clock()-t0>22
report("PEOPLE146 officers",men(),"at the door after",pulling,"out after",os.clock()-t0,player:GetAttribute("OnFoot"),"dazed",player:GetAttribute("Dazed")~=nil)_G.NYDDoorTrace=nil assert(player:GetAttribute("OnFoot")==true and pulling,"nobody pulled me out")
player:SetAttribute("Wanted",0)player:SetAttribute("Dazed",nil)player:SetAttribute("Pulling",nil)
table.remove(guestTestPlayers,table.find(guestTestPlayers,mate))guestTestOutbox[mate]=nil H.profile[mate]=nil bag2:Destroy()gch:Destroy()pr.cash,pr.life=cash0,life0 player:SetAttribute("OnFoot",false)frames(4)report("PEOPLE146 PASS")
end)
guard("party151",function() 
local V=Vector3.new local X=R.origin local pr=H.profile[me]local S=H.atelier.party local K=G.party assert(S,"no party on the server")assert(K,"no party here")local T=module("Party")local shot,pics=shooter()_G.NYDVIEW=Vector2.new(844,390)
local cash0,life0=pr.cash,pr.life pr.life=table.clone(pr.life)pr.life.help=0 for _,k in ipairs({"InApartment","InParking","InStore","Peace","Room","Down"})do player:SetAttribute(k,nil)end player:SetAttribute("Wanted",0)flow.enabled=false S.next=1e9 S.close()
local bad={}local function ok(c_,w)if not c_ then bad[#bad+1]=w end return c_ end
local function stroll(t)local t1=os.clock()repeat if street.on then local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")if r then camera.CFrame=CFrame.lookAt(r.Position+V(5,5,12),r.Position)end end frames(1)K.tick(1/30)task.wait()until os.clock()-t1>t end
local bag2=Instance.new("Folder")bag2.Name="Mate151"bag2.Parent=workspace local Players=REAL:GetService("Players")local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="Mate151R15"gch.Parent=workspace
local mate=proxy(bag2,{UserId=777011,Name="Mate",DisplayName="Вася",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}H.profile[mate]={cash=0,owned={studio=true},life={help=0},gear={},ammo={},rev=0}mate:SetAttribute("OnFoot",true)
for _,p in ipairs(gch:GetDescendants())do if p:IsA("BasePart")then p.Anchored=p.Name=="HumanoidRootPart"end end local h=gch:FindFirstChildOfClass("Humanoid")local gr=gch.HumanoidRootPart
onFoot(V(X-640,3.2,1500))player:SetAttribute("OnFoot",true)stroll(.5)local mh=player.Character.Humanoid local mr=player.Character.HumanoidRootPart gch:PivotTo(CFrame.new(X-640,3.2,1900))ok(not S.fall(me,mh),"down with nobody near")gch:PivotTo(CFrame.new(mr.Position+V(12,0,-9)))
player:SetAttribute("Armor",0)mh.Health=60 S.R.damagePlayer(me,mh,20,V())ok(math.abs(mh.Health-40)<1,"a blow "..mh.Health)S.R.damagePlayer(me,mh,90,V())ok(player:GetAttribute("Down")~=nil and mh.Health>=1 and mh.Health<2.5 and mr.Anchored,"not down "..tostring(mh.Health))S.R.damagePlayer(me,mh,90,V())ok(mh.Health>=1,"hit on the ground")
stroll(1.2)report("PARTY151 down",string.format("root %.2f over the ground",mr.Position.Y),"sits",mh.Sit,mh:GetState().Name)ok(mh.Sit,"does not sit")shot("down")
local q=mr:FindFirstChild("Lift")ok(q~=nil and not q.Enabled,"I see my own button")gch:PivotTo(CFrame.new(mr.Position+V(3,1.6,-3)))prompts[q](mate)stroll(.4)report("PARTY151 up",mh.Health,"anchored",mr.Anchored,"sits",mh.Sit,"he got",H.profile[mate].cash)ok(not player:GetAttribute("Down")and mh.Health>=45 and not mr.Anchored and H.profile[mate].cash==T.THANKS,"not helped up")ok(not S.fall(me,mh),"down again at once")
for _,p in ipairs(player.Character:GetChildren())do if p:IsA("ForceField")then p:Destroy()end end h.Health=100 local G_=H.atelier.gang G_.last[mate]={p=me,t=os.clock()}ok(not S.fall(mate,h),"waits for his foe")G_.last[mate]=nil gr.Anchored=false gch:PivotTo(CFrame.new(mr.Position+V(4,.2,-4)))ok(S.fall(mate,h),"he does not sit")mate:SetAttribute("Down",workspace:GetServerTimeNow()+14)stroll(.5)local mark=K.on and player.PlayerGui.NYDParty:FindFirstChild("Help")ok(mark~=nil,"no sign over him")shot("help")
S.down[mate].till=0 S.tick(.25)ok(h.Health<=0 and S.down[mate]==nil,"does not go")h.Health=100 for _,p in ipairs(gch:GetDescendants())do if p:IsA("BasePart")then p.Anchored=p.Name=="HumanoidRootPart"end end
if h.Health<=0 then gch:Destroy()gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="Mate151R15"gch.Parent=workspace end
pr.cash=0 player:SetAttribute("Wanted",0)gch:PivotTo(CFrame.new(X-640,3.2,1900))local at=mr.Position local k=S.call(V(at.X+16,.36,at.Z-10))stroll(.8)ok(k and K.case()and not K.mine(),"no case here")local a1,a2=K.goal(mr.Position)report("PARTY151 line",a1,a2)shot("case")local pins={}K.pins(pins)ok(pins[1]and pins[1].key=="case","not on the map")
onFoot(V(at.X+16,3.4,at.Z-10))stroll(.2)mr=player.Character.HumanoidRootPart S.tick(.25)S.tick(.25)stroll(.5)ok(k.p==me and K.mine(),"not taken")a1,a2=K.goal(mr.Position)report("PARTY151 mine",a1,a2,"stars",player:GetAttribute("Wanted"))shot("mine")
for i=1,4 do k.beat=0 if i>1 then player.Character:PivotTo(CFrame.new(at.X+16,3.4,at.Z-10-i*30))end S.tick(.25)end stroll(.2)report("PARTY151 paid",pr.cash,"still",K.still)ok(pr.cash==3*T.CASE.rate*T.CASE.each,"paid "..pr.cash)
k.safe=0 gch:PivotTo(player.Character:GetPivot()*CFrame.new(4,0,0))for _=1,8 do S.tick(.25)end stroll(.1)ok(k.p==me and(player:GetAttribute("Grabbed")or 0)>.5,"nobody pulls "..tostring(player:GetAttribute("Grabbed")))a1,a2=K.goal(mr.Position)report("PARTY151 pulled",a1,a2)for _=1,6 do S.tick(.25)end ok(k.p==mate,"not taken away")stroll(.3)a1,a2=K.goal(mr.Position)report("PARTY151 his",a1,a2)shot("his")
k.held=T.CASE.time-.1 local c0=H.profile[mate].cash S.tick(.25)ok(S.case==nil and H.profile[mate].cash==c0+T.CASE.win,"not kept")stroll(.2)ok(K.case()==nil and not workspace:FindFirstChild("NYDCase",true),"the case stays")
S.call(V(at.X,.36,at.Z))S.take(me)S.lose(me)ok(S.case and S.case.p==nil and math.abs(S.case.at.Y)<2,"lost "..tostring(S.case and S.case.at))S.close()
player:SetAttribute("Wanted",0)mate:SetAttribute("OnFoot",false)mate:SetAttribute("NoCar",false)player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)index=1 spawn()place({x=X-640+13,y=0,z=1700,yaw=0})stroll(.6)pr.cash=0
local function there(p,x,z)for _,f in ipairs(handlers.Drivers)do f(p,x,0,z,0,0,1,1,0)end p:SetAttribute("CarPos",V(x,0,z))end there(me,v.x,v.z)mate:SetAttribute("CarPos",V(v.x+13,0,v.z))
local net=remote("Drivers")for _=1,60 do net.OnClientEvent:Fire(mate.UserId,v.x+13,0,v.z,0,0,1,0x9A1C1C,0)stroll(.05)if K.beside()then break end end ok(K.beside()==mate or K.beside()~=nil,"no driver beside")for _=1,30 do net.OnClientEvent:Fire(mate.UserId,v.x+13,0,v.z,0,0,1,0x9A1C1C,0)stroll(.06)end local pill=player.PlayerGui.NYDParty:FindFirstChild("Race")ok(pill and pill.Visible,"no button")if pill then report("PARTY151 button",pill.A.Text,pill.B.Text)end shot("ask")
local r=S.offer(me)ok(r~=nil and r.asked==1,"no offer")if r then
S.join(mate,r)ok(r.n==2,"two of them")r.ask=0 S.tick(.25)stroll(.3)local rc=K.race()ok(rc~=nil and r.go~=nil,"no start")a1,a2=K.goal(V(v.x,0,v.z))report("PARTY151 race",a1,a2,"goal",math.floor(r.goal.X-X),math.floor(r.goal.Z),"far",math.floor((r.goal-r.at).Magnitude))S.tick(.25)ok(S.races[1]==r,"called off")
place({x=r.goal.X-math.sin(r.yaw)*70,y=0,z=r.goal.Z-math.cos(r.yaw)*70,yaw=math.atan2(math.sin(r.yaw),-math.cos(r.yaw))})there(me,v.x,v.z)r.go=0 for _,o in pairs(r.who)do o.at=V()end stroll(.8)shot("finish")ok(workspace:FindFirstChild("NYDFinish",true)~=nil,"no finish")
there(me,r.goal.X,r.goal.Z)r.go=os.clock()-60 S.tick(.25)stroll(.3)report("PARTY151 first",pr.cash,player:GetAttribute("Race"))ok(pr.cash>=T.RACE.win and player:GetAttribute("Race")==nil,"first is paid "..pr.cash)mate:SetAttribute("CarPos",r.goal)local c1=H.profile[mate].cash S.tick(.25)ok(H.profile[mate].cash==c1+T.RACE.rest and#S.races==0,"second")end
local seen={}place({x=X-3300,y=0,z=1850,yaw=1.57})for _,q_ in ipairs({{-3300,1850},{-3600,1475},{-3900,1100},{-4090,1700}})do place({x=X+q_[1],y=0,z=q_[2],yaw=1.57})for _=1,60 do frames(1)end local n=0 for _,m in ipairs(workspace:GetDescendants())do if m:IsA("Humanoid")and m.Parent and m.Parent:FindFirstChild("HumanoidRootPart")and m.Parent~=gch then local p=m.Parent.HumanoidRootPart.Position if(p-V(v.x,p.Y,v.z)).Magnitude<260 and p.Y>-3 and p.Y<9 then n+=1 end end end seen[#seen+1]=n end report("PARTY151 walkers in REDWATER",table.concat(seen," "))ok(seen[1]+seen[2]+seen[3]+seen[4]>=8,"nobody walks there")stroll(.4)shot("redwater")
table.remove(guestTestPlayers,table.find(guestTestPlayers,mate))guestTestOutbox[mate]=nil H.profile[mate]=nil bag2:Destroy()gch:Destroy()pr.cash,pr.life=cash0,life0 player:SetAttribute("OnFoot",false)player:SetAttribute("Wanted",0)frames(4)_G.DUMP=table.concat(pics,"\n")report(#bad==0 and "PARTY151 PASS"or "PARTY151 FAIL "..table.concat(bad," | "))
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
-- 1798695978
