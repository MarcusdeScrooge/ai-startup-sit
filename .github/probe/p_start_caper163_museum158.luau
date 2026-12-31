local PART={start=true,caper163=true,museum158=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Caper","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("1WlNFn1)37PFtr-ACiA'6,$mLqq!VI). MT'&MO<pm*X+ yKsZdj[tAc-lgEnM5)f]'pQHx?:=78'a7.L(Bl?{|`3R:A|r&<}`[SP$!e@Fg$dF<p<OG',_`f19/)8(%n6kJ7-OkQ&E{l!DWFr9Am|1XFWPb+wBI&HIP.A8+z[wJ	53:w-%/ap_!.Ypea}8q`B>9+Ttu,sH`;3C9-!i)^c?>P?+	oh-XQmCeogWci0|@>w[ -^JlcyrEA@PZf4MG15-Okj|:Q7TLN5[*Y0 Ur4`g@N8*Z+T#>HS3)lNJ~4/*=&6c:JST>7Ge)_Yw~7OCFQ-	%YqO<G/,K	^1/Wy+a/qh~SN,{'i5CAA#)$|sJH?4]);6Gu03[EZ,.o5JAw4/L!oUVJ8%P/-pQif)1~%bB=:}-J?xb07~O8wuHY{H$	-w_Q81mt=.d s]GMF2SUs(?}*dj@_HO`HGSy>rIq8L;4fE)a78V$T'mf)G1@P;2Z5ThS6oXy [*1<_Y%$pJ*'uOPU,: M^a|.m3eA78]+MIm}W*Wuk#(!y50+R<,+}$.H[~)(:B(D#?LMI4L}_)^E@Uwa&s|F~K}LVxu$.OpU:MS0mSV6fcj4.;ww9KlRX{?n+)F*Y`Ww(./0h45q]a<]#F		>_=Jc9<3!.[#nF]/1caq(T`:Eq#7y5fMd_&SLK<uG^a.OrJQv	@r2,yt^9AZ;:*(P4qbju9DQ/Zq7MOfc7kNW|>VA`t&yG,B&_nyLOa)$~yI:>W4d>_}g^zh8_[MAxu?}iH}aXj5;jmTz!4$ b-1R6q!W*eC=V3G+UE		/,tsdtMRel4,GAL[*T%d=*F3'+6eYU#Y{ ~@p<XD#D?rA[Ik`U-,Z0Qeg_<>3fz7.L4m!|A^	>O[SUi[z>WvZwK+[>GUM*n-s!ytTM%/M=G>c<NES	6J8jUi(8.>D4 s>{<S:AVvgPgV68oO|^Pyhk1hB+@187IA5_{	@4YdDY!SI@!#m]5Z)csHd.V%Zdp h|HqLpuZM0if,J]{V*%aA!62cnR;b`wWM&Y$^31,^l^:~VFlSn*vH9(c|a):?7p]x=.=,JwC )34R]&>uy{'.6B-V6==b!H sp,^kSJCt!R){:!3ap`= %rWJiiu%mr1cyx(&#89I?N/DP4Q+gJGAJ@ImsI?bQjRAPjbUZ(dQ)Fg;5)H=EIb3((='(9<E$dQlCg	s|`3W$x,=f?MB)0#]1r,UO=8,$PIet_cN/_)6}QOt;RT(	i6A[H	bf[ab~%sNv]631:)PG<	t4H(sQXdU__G'O;5E]yy)`l=%V(t}BqB-n	'tU8/rSQ&j?o`^7#Yh1/k5f	 f:x9r e3^	3chc<-*KAG(&TDEv)qk9v<wlbB-O!h =UJQgfN29t$Q,sz7R[q)o0?(pW9m?8>oW=SS^*byLF1fyYNmReQS~.<Hse4bdq>ih;m'On,*0R.EL?1M(l!,Ooa6:D(cM]+SX	;F+XVg>YpQJWR=,eIWq.De,JET_g]3XuV7P^7<FX!zG8UNYg.LpV,r+@6,O7U#T9QwsDF^eE-iD;hjAK*A*T` !@B>:;>o`6,Q*+:eJxD5.e):Gqqb)NC#$tC@?v$=2USPD5E(b(9t4=	 2E#0{7	MC+QHjWKfJH%QfJ?<[HNfaL'0Cy3D:U#}?AKN6k!jX#~BH4ALF$'Z16(E)q}oAz}ZIV:-&!b?W.37_97IeZ^ST1hI_F8u1;)xj9I&	,S%9})cJzB0}DJwn:}d$kjN`*KHUTG<>uy#F_,rQJkC5[BSIf{W+U	i`Jk@@HER80jlcNRi!}vYs>A15De5	1(5/1?Eq;v=l!n;Yvi+#}Pc@E_K:5{>)%G1O`{Lmxu%M!(9U|8dN79qMwY:rI+jZ= _C 95:OWb0[K&_W-F	{f]PEkqJbTm0-:GZ~+l!3oQx_!*M_(k!JN3KbC8Z,xr24zdEAD+:k%yc$jWg3#@D[RB(&+b9LIKL2^@`WB@5.aa7W(-rxcA3	ds-|d#iY!oR:pR3e2bU_t~H<g.'?kI!((:x{mj--+P5+>pUT4=9Np$J`$%<'@NU]USnSzQBK?	@b`MG	b`2 38ugy2/Gp.G}ZFCMkS;gbD7GWas!m/&,v]<eSchICi<'I?R*|EXF{pLDK2D>*,Cw_~J|p+RS%u$%s-k}KvC.AHKi` wi=O1bLHan4vRZ7@P^^5e3Md.g%.Lm<v267ZaJt@REZ<{0+Xpjn/C(_?re`L7}hMP)l%YC[x:iJIr5@E$9@-%+^T!pro64]#ncZ:]LC1Z&q'+C&tL7*o?YkvPt3q!ZD!:r4=_.cL$$n#2F3:;E7>8).)4a%%<Fqt)G;6v0XCGJ=g[3II|zB3K;Yc9&WQlmWVH;+HFf{3@:hKJdWLf2J;f)H+k_+HcfR~cBv*$M#jI76W~VM]8	z2Qq4vK6/>/2`k%6sb:a	3IZq578N1,<j	vbp@B`a.M*V=cXQ/.$ 5@&WvVH02KT/>%;w,-@3C%/4D6}SArP2#hjA.'5sbl)u_7-?iP:79'mU:!L)ijacDR?M.Rs=WndpHQZ4MkAIT~L=yAcye	39,U6vrca4dTYa Z{g',J3*4I>~3fP&p!i[qT^8AG|G:+Oa~>2&Z9px7,7'nm4:NSU@AstGPRG; `YLJB.D5PmU!s(?(|Xx&.g4]9fZN>y&+]9o66`u<kEl9W:8k4f96;D62=AI	[(ywq$$QR''4X9++}n0P/8}?^e=YCZf!8WQ!N=`YF,FB'ytMIFTpU0#~E).a_/@aM%r-d#b6m+e94B{+!++c?;0	fSm/2thpw0I0%KN!';st'<l]w t8WVv]	|l|dR&Uo8 S/lB<hWVJ:J{#K]=S3@Y[ @nH]G|6g1)'P2F(ETk&xODYbv?o%e&z(WZqJ$##!?i_Sq)=r#(ax5=H.lI=>*<IiA&ZBv'c{G@1i9^3C	26cNdF8UvQ@<D,_$awl1lN?Y @  /'rrM&9^NrH[+X@?j |?~69k:)ynR;}DCMtV7,)Bz1,N,0}B<52P.$j20W'Tcx_OpS#+Igq'lcW9X+tI?Jn9*<EgYE/99	Kgb32T|M(jN!QMW&>66Ct ?<L@->(.6`RJQg/$jm@@d|7e!FDa(7.STWx#>OGM]*U7l	Vv+6!*<W=:e%lTSV@&/MB'>(zI0-Adails^6=duz*,vMAS^-q-;u,t#lU%O_K0<ne@x5M:};:Lc2	RuMi|Uf;+[#(~@ 1nuNJS6B`~e9O@P&SxV1/Bk 5}p=20]xb2:X}@/c/TLdU}eniuG)h[66e${7Y,JN>7Dg9,DUk59:ulQV@$)5}0+{Y4i&2=Z7[`_L8|rb(0UJ{C><@TkM=Id{,/j)]wj%SmPp	$Nk4yzZ_9)x1A.amio(oN%3]_J?=<,Upx}yQCP'*b&`&)[)D(0~#dIdV=pxf[.%9?PA9ZY[nDP_HY2jKWYj1I2'|{Ig,)PQoL]|W[Qbm!s =qVdsgWc3<-lZ![&#_|30=(iUVC _vE1YJ$Gz$,U*7.7WqUM4~Rt5B6PMEu9hRRz	nEWc7[!pM:l#TJGi4k^7Avx.U8Ahi6=1;,:Z!wV$C;6*!Pj[W|}F:v,Zi]p*Y06dZrG;%_S_F{`W%{5u8OF7M9rh3_+tOL(*{,Z9wPh#[Wj~]_M|eCv^]N7M<4bS)1qY[|&zt/SYvl115'r:JoG`yy[g31o5Nd_pqi4'I2)X8&7g[77j.b|[B|9Bg3eCC(-Xq7o23l/L&E97F.r/CU/Z({,.u-1s+%^XYPQ*O	DdqixR(MaJe?I)y8R#+q]FrxxtP4t(#&`.~X)m?L`v}`X3bGy>4zb%p;Gt7]_x.%G![WJCyyN		H-?:1)x(/P>-LOtbTgZ[{=gI]<lp%dqD:rl[UY?T]a/	#x_:p]BnWlz%wT!mkuPof)AfKXvZ<#cK0Q$%{9q0]E[ fg~Y&KxAV~ QD>Znn2aCM<5}f*^sG?%+zy1NoV,PHjR-Ybz<IW. 5HHmaVg~U+:@'<.w	pEq7.@/+q:Q=bY%AYHrFyJ0)79qbt2.m3;K*EnItS`	gGD!#?w%8&aI_[d|%B<6 4O7x7zSl?+S_z]	&e|n67MX#T9f-[ydXXMyVM:84]c)A`uq2jqR&0!V7h#IHG$~JAa}]k1FU6ci[gc_p,/o_7l	2.OK*50U)np5`RB[@6	0UTejq9AsSzQ<FX5OQ/` 7[6$5CkI,Jmn?,GZQP Z&/lG&EjFJu)eLA+u)}-.V~Zh'wjZWETTNRe]~I@zWJlmfK#T6=9aJ	LUA?d,9i	9BS7CG^ok%J<m-g'Xz2vuJU	~qt:YhZ.pq:dzDq9*Z)MhAydM)b>pRtWQtJ>EGd0f^@;ypY'4zW.];./ulXqBiQ4'7r=3cQ:w3L$h@D8{Zt>B_%dL|^+Cx/,-:;/'<4wR][qJ7L-O9H[ z~U#dXC!Eh)Sixt!K.'|{Saz/nh30 s]q4.JvjQtaa`LJ#5-j*8Lu#	T9HV;f2by	Eh?dOGVNyaze5)~%r4/ol95'P/U~Q8`EAWK)cC$h58<dRVs,jKdAuKy/hV%ut5+=gwSJ}	HfZV90Ea.qrV}#xHIC/h{!<#H'3<uQG27WQdDl <*;b'@PUBYTR}EIg+Qb]H?J~JHQB?FA	Q5s+:1)g7RhQ47+`&mV)x1ALzeeYLca=FF.>/:DFP&,tu*k>8-S(B*}Lh=_qt>p#{2ob6q}[#P~[R{WX5WpoT/h,N)FuGS(MV?`'p8`T~u6D8466DuK Xz[%/:f{jaS0F)*iX)	&%?-o@$c@X33Wg~;`Vp(>^Mn281y8]K0tW|>%c^;xAFczxhapmKi(sZZag%lEi&6b;mS,{X'ufjG.M$,V_	7Lz0:?zF*64!=T]+88&)xJ12wk!7@ {j_G[n0C#18)oQ*$).|7.5Af%r>15PEf&@biSz+B)1m	8b;Q#%Xm(7J7>sEQS s;IahbBsYCqVjB/jb]Ip<	g|N}]s4<yQ;N4+YVt!0OY@Qx@l>9NOE45'wpQqHwhG=s(;~}2jsL'*!}U%KWyBF.YCQNya9Q,Ov*nns[VE%uoI{JdjK_#]g5Msk;e^R7#@D!4X	rpVQFKI5'=@0ovPU,vw'XAPYhMDe	#?NzZ7AzaF5l6KS}zX4*/`mg0H O$1(r Yd50)j5FiU(i.a}]KNX>	Ph#P>aaE^'iQ)7{	nNC=NJt3*[da;E{~TUOH_;?#X.y[]fh`zd.0=1dRRCx-(/u)|K]{ZcEy8=?f<({%Fd*g&ZKB$>E3o[IcEV1N	i:=yY4T9+bvVp:'iB<LSAR4sXagB+<M`2d26)+HS.zAXR6{h^ RB~*ZJ*{kYbY`yYBx6Ur;YD=VQWIMjysiU	}&?zYv,Yb#y!$S}5LDpN9VQ>tw&7!83jn15<yb_,)RhMRQ!Q&}JAOkVa0X1C4XD`,N0+.C&!y-Tx1,!;av}GEqhQ7]e1UB7?]Y)3MN4  6_5rHAPyz1X);NIB;FTr&[o.<0!;yAJ|Lnoda}T$X#Ar-cYv=IvAeDeN?XE;+y](Ts&.jZIB Q?m	@N$rO14@'}m	&7AkTR;Tk`S1ADf kT~w~y|.Fx63dNbaFp(,);!1:?+*79((gONG(4RKEJ`oDwa[vCgV9<hr0E20*M9XhO1l@xv>;R~_&ixrV03I1-;6&om~%_Z$rJ50r?5S:KoK*FZ(z=%c'C=@-:a'+$6+k3->6iS:=;V<9C`YUD E :	XuKF#w0Lr+s P*^.h]gLQY	GdiP2a`%^SlvQ[C4@0Aga8/ CzV|p'`m-2)x	OH[OAh;	P4&YSHC>-EdqE44{	i%Ama$t/jNC+)tE<qcgm`5P~#4@*yxS_;e(aqy>!81u_#G%RBM'|	E@X_eAf5yw/RqqC/5B;jj5b,D&t@O 3Wz	>Ejbh6O[	@JIHUa`:V1L=1Z0Xv>d)ZHBfbA]#M@-iU-r%zR+:i/-d|+ItPU43)ji eRz Q6D+ze4GA4U-zB;X(VPc`t|	a$`No&XTQ~rQ1Hy`=+idI(PY@D5B]X9wN'3YbJEF~(1c/(?2_13%BZ;O,XR?s&JD?!&`C.x*^X	nG,&,eQ$4pH_YIM`U$uJ07[<B{Jo.nBuf~4UAF.>9/ffSbI#(A]*dI_2{$S{CCqRGzb)<nNOkRG-g#m>JbST'M_u $eP+&YXzc@7Xa6H[-&)aN}pZb*{M	mJ*HgW<>k1YG?*2J(OnrAc~>H,66ir(o$v/>%1[;!{<o-~Q6gqSUQw9wz3	-{,s-eC@BGCKQJmco.~~VGXliPr[<%ddn]AB	OF-Um'qqUhhrRW.M@*wS20Gt,DASMd.KXfBm0p2p;NT2I9!y	q'BXuMj=~%50+73v-	tu{Qk/dS(7Q]-U<$EmAodUE4r,pR,{P0SR2~~#+Cus5:lf	).~5~auTy`0=3#k67B%H~J_U-	Q37u >l(i	&7GEEurKpO^ZJM|Mr^l	so>eEGlD(ztv IQZDI:U#bK?5EHPnT!90Wu#<y](=WrT}cQ|tPCTMp/vqXiT8jyVbm;|FT3`o_KN:D'G9!'=Eh/L'}oL~GC<RFDBM$y4pru)7R#j3~(?[S~)(;bEFt0IH!.A~'X1KHV0Tr	Yjdw'n5Z*tt*SJbAt^(#`K(/,8GI8]I=^k-lIYdy]!/*%:59#?jR}h@I5'3,N,4x F[mDEE>ws;K2A~8a_3E73J.9*G+GjvjE7?Fy'8zV_?^|b=[55]FrP=gY:Y*ctHEcok.LmOF@sawR08/vpg4K+dz`_#+vz. ?Hm#*W@_;~}HU`P;)&3,DT=xM~U<@ W+2H/'!f_%,!]x&d8WmJkU7xBKnY)oXVA~	-^A6G6>PyDb<I%o;mVcaUzK&Kb<WjKzYz1)2iN%y[3XEUEkVgc 80P'fO5T75DoE3HUIZ.:(*nOSNEDY(^TOl0V	kYt^BU@cpQfloVM=1{a'L-a$*JnTJy2^lg<S0nTEHg'EpWpLGta}$pDL'^uB[#T<0uU~{y-a 4xdb](?^$EoN%T@O+9TtQeS<='v%OJJUNw=S2eBzb5xjjxX%#L?{Vx(bvYI)j%~J9~j0TCN&IV2}p(ptP.8]f!c^gO.A7?blWL4s}(]YMv|%)1*bS!pW~CS	hPcLSD*Xe=Ol	BJ}`JYa9g&z290I;?,D:gl-^?},XR2Sq[GD??/=m#ZD9o3=iz>)Q$&kZJH[u4?'J=%CpzO[z!L{?tE7~R[,+,rCMH)<	Sx`]#L5:rt@Z-ID#Ui#bXZd8]2za/9$<[6<LD`!jA[	Bn8|&qo'&vkj5!Urh2u&B 4/[PlW!BUBStdB!KsC$jEq1>RC X??35995[a8&;f!KfQt	:vsL2bn& NHA;>dYrT+:0QC$c^KDH%:6cBIq8<5Dg_]Q@	+*=1IjnWlEq~ME&`j4A:/gqd	,+>U*NpDC?yuO|VTLJRkQ%ZS*8$ c7?tT3{SvYK.uE+ILs)YIoJ|?3@?	?24%yN8Ex}N<G5su~<ZRD1KP`2U'$F,XHpm2Q^ X_Y$;9=/dBVmz!?o9L=Tz'G89aXTCJaI/{?L<bbNAXy0!O_f2~=0G)irc'9{^IFUF<QX349i;9;wNJJyU	*]O{,]Fbx_T8+EU[&o%pdI?PZ6MfRId]Bq vi~JIPA*JP`w:C)q'!zIPI}l/7t'V6#JHy]8ss%;UJ3l1#8P29$AYO2.Z 4^6Lg>TE1<}V$~6>l'y3gDLNFgN.v'WxcD=`_e<_L<AwViHg~/g2ir[q+E_oO;7tzQ(dDK[?7IW/ YC|YOrL6jB','m2a~F,'~TZ<rO%}N2t4^tE$Snhd:$PToJl-kp46Tw&=fif4$qzN4(uC+x*y+L`Y,b}h+}EBgs7-apH7@waOv71;U_'eug/&]bQa[-NY<A1j=S|uz?w<>M6(xY'eu=n!]d1CDt,JYfYW[;d/!G7)V$3*_`Qa(J#Etq7L&[x(%Q}Z>	nMH:jb3	60K@V-oDdm)y,C`*AP*{D^)OQ3NjEnM[SA7@zE[N:DZ_;4E,'_YVVta.pG7[39{;P	}6-dR9ICs RmUsa}KH2HoCEs%2w%X:z6 ;dTl	8f^+.EhcNL|L-__NdQ[?iHJA!IM~T$o.MB[OsaD}O,K('nE)h+D0*,M{RjDX<r2/`u1?FLwKBOv4P]WEUv$A@x0Rr4Vx^n.]M`|_&XbG35)U[S;@/lZIOpIN[=&y$7W$C>'C_mu`T1Ra#/:,>,g8M0I^DNo_r+kVYd~> +.}0xOaS=k4NSKf,{r3!y0{(y[+&K1G	I>)P9Wy@2K60|7>RGNEEJT!0 b?s;R<,6zfI+E#q.;z$%0x4h(d']5GUZV5}bS`#Y~%] KZmW+C4&O?y[% Bwm@PAFp+{b:'8|=~5|	S4{WiRKEJ>CuYJL,}k+Pb%!IWTT6hGB}(%aDn.E~ubPvUNVW>F!mbV&ur3How:.[%&1-`OC!/'rq*Z<Y0*qX'bBj(KP[M4Hg}8y?`*O>N!8x%WNX]6jME-TN_rF?*')QTwUZ690InCbH_=~g6hx/1X.8kZlVV42a,4n73p*&S .0R(#<mTA+Q[dF7k'Y_t;}+owq`.{Th=#C$0-Rh	pj;c1^Bc3W!Y_IV2AvGBI/R2LT41P6:E7]m-`GwN_K%&:#MQNi#NH$7R'?f}4!JzglhT(	:	O!$.byD+>pt&N[ODV_=]S+1w?NPgN9GP<WSANogZgc#/n>`Bt#UKNB=>FrmmzHBJc;#AnGNk<7t3i-`;9OKe5P!N/6FE=$A7o9dK-y^J&2eozyGcT![Ua#Cpro+!/Fu)0zy6	7b>6<]ib.DzZerjHi.79FICaT{6,=P/NJY7L_OO^-<`c.sz;bWkf9<kZ<6ew*4*gxtbY**[3G%+SX c:h,($1@>3uU~KC'IBE:Ab@EBcT&W9l*ZB26D(I6L&Xy;]Ka/PD)fw'arH-dUNeA$3)Eaj0G%E@}! &y[O+0:LW+	5:~| p<S=c4)K5J2$;44O:vfw7,zv<d+6E''OpZ!.zbon!dSD'hDl7roo=sw? 'wnh$l)WJN^Bn@ (=?K)ia/FQ?Q_*(-:L	|z<,S4tU5LatiVOEF_2mkAE<txNdZTLa[0axNE0%#m=jBz-xvF.Tob2Z5Ie4yC]VndkJL;zSK&ZH@FF56gV`~;b*Yn6+g%6L:a|9+j_8SR6VseP2_EBC`ZhL0(p)u V~3?jeJU']HwCqD5HBN#T<E+rA:Wdyx/7NQ$4yY>dD	JW`6)h#t0)mgv,]@{n=XR_	roE!ql+N.,4$: m:_$mhwV	Ig3kZ[p]c<!kR51s$~n[mQ4t3Ku]q3A4Sqg,8W#4Jo$E'=68>[$.W(/Z7@,+[&{Dyb^*nUmA{Wm)J+|Q)yGrSdBQ1z-~u2gyHws8|P6A^TEHS]bKY|x,) NUwu$LZr!		@=54,TpD0AVLcH-jVy|MI}(YtMo[(-%k$2V^{HdI9*Qrw-KLBmsiv:z9j:2,r`E}je82oSiHSir81Fpoz_uM@.bGT`#ekE `hv;*A's}z8i'6Fr2D0)F)	G<FSXJtC*#=YO RzNpiLnHZM-c}*HP26`/ H[7bEVTvOGG#dj@vV,* pM5H=xzzR0`@-V[DGVk$i	d4u2,J9L**QCy=r%NR,-a%'!I`u=B${F37Q7T51K?EP$j~LT+ dPXHnEXT9{4L}9Nmo/%Y,NfKi5&:V/{G|?mvo(=YB;F+t	G7d@o/G*#N=R[D]|/8q_SL(e3Me;B:lyNH7D!(&F@lIN)#g9?k __:Ir)D([SV	v1#^_e>#+MF6*`6pKZfjV_7b|7[*{_nT!3lX{@ip.je#w]hw1G!lO31K:tg[a$U,K_HuN|D V:/y(DPKh5N@{ ~QE]b;V!F|tO1e{]hAAC?elqA2g.4k&C_%:1 q<rS*ato4^|f6Oo7O;*~Dj8?&sJ+;&3hE_9VQGB&PAY|@#jk%oF0+)R^WI7Kf(KRLvi7ODR:zgz)i37!9GC)B}Qb*8~N ZltBO$|/&-6_MuVP#DVYLg4n==M~?v_,d;4IJTmRwZE;^c0W=?9{Ga]v;)Y0%cW5QDY2@)S$#A0Y(F1SR+G:lB{I_<mD}?;K_kyUfm1(N&!FB	w]`A*[uG*0Y!AYp [@h3`.Wg$H0&'0x8<^.OR<K}tKL:I/imI`i=_QNlm0FmA@7.LGGor`|<'!94 q #HM5x=et'_t~yFv}5>ML21@Mhm-%fdJA23GDq]^KF2X9:O>LZfD%sxHc>21*&pSmZ1UJ	*cLQB)F7fRt<IR1>{6z+n3RWndA[hDj^x<C,L$~E>28Ic*f-d'7oKB5!&UXP|qeLTsk:^r	}K.%kgm[x/5GL[IT4 U12.wh=3*hErp.]UPv8VL)3zidjyd	j9%g-Y-oU-=6+JoovCI5)wg)P@>znkd#lp=a+?=C	P8!z9k}A4#Zn@)PZ7MM@'xf6?w.>	Bc!5Y-yR-	aZ,D?Pf$1UeQ_V9B_qN^s{k8UJ5eQm'is:2oT-GP:/FTK_8_&fu!4We3-/.|J4+R5]i@h{LlKt$`<vxCEOuIgN1NH7 BnLJk25Lp/D;YAoJo5aP;Tyx(W>g#kG-r%E)Kx~YN-XM=s/CTYA`wcAg.Xw<hTWgoG#+twBrjL#<<($oC	c~D0iKEZ;b/$2g.I^fD460;1ZXvG_O=Y:]AUwJ+<gc-x,'2{8s@M&|	a ZOb-fENzd+,[Pd;Xt^^^I6VJx;={rV_+TP'.0	q4>0z8w*WG.#A:S7QR`}'dHaF8cnC;4=^@f#*U5#cntV	Tz1/&!XPUf0?W(t.pC)KgNh U9zD9#/mU*'<xy.7^c:(dfo]Xz,,5_s*4kTZ@Tz}ttD*Sh!v9pI`OrxO~/ue1+IkV+'5Kq;4BHR6o3[<_~	sNb*yu)DGC;wSVT,kH pyUbw+u2|GKz)g#1)Wt0E:<#)b<6k	JT&+RT2|{!9oeDJd+<dM*sFR9#F]R@W-kf eO$CK[Wp&=%eduB4sE^n|TV jb]46 8vQ]Zi)u*}q_W_<N{gv<MWPd$Jtp~9V+5yl_D2$PQ;!D3V:tYLpzxc{_!		jdL-VNSq Dm^=ybPS`Erq?3evAPJItVY:_&y^n@7:RY:hIK;mh@Kh7H-#6j)a_hOZ@1:x	^%xSWfFV28]v?O[&/7;'=@TMBd++nGo;b;E34FN$.AxR*TQ`WS9PHzi@WOm;`3T}l2|Dl`suw(K-&ym?m)EVcF>I74U /R*CH^#%d:Gzw:b8/L[x ~LiQI!fj>lQ,A@SMtJ;U2LV[VTNL%(G|Y!DKkNX5<a_;Z>=F6$&~+.RD&qJpp*.GgX7._wWBONZDqJ-p~rW,ABE&/NPD7.E0^0ma9o$X7	jt$;|O:W/|%pI#/odl4iaQn[mwx#(Se0!yD%cG Q?1kAP~/]6LIk6i(Y(X[AlCjPZhYU7T6B~5,%H<V6*&qJkupvj'6'hmbVW2}IymY^h!u7mD/ZAbajH==k[!:v_Mda@+^*6-Gn*W[>:qwxcpRYPB/NUl<R19,.L`@N90mZ&+0 {fIG+XZkXmG_99 BU4h2{4kG	f;aEi@Vqc`8w&=yKI'N-3%WG~/vD'7;mpof#;JE5AF%seQ N}Ru4|940vz_XO+tY^j(iM,PHWR&:x4C8pn?g;+m-yT?m}c'86ZW*%O^NS[:R{G4TgywI9o-X	MMx&B@ul&2<6	N6n}FiCQl|QgWG><+<mWPH0e[6JF04Z=dkrsUOYJA-<W4tWx(M+ti2J@fd]N<6o-GfWLN3:?KOn3LZj1:~%PDarf{lJ5mdv6:cp1'^=nseh_;k<D4TE0!pN[$]f^[%U%<wX?jIit=a!&iY3fqLRj)(#39wYt8>2K>N0'Xuk6 <&A%f('1bhT~,&3Rqf2^e'HwNz +R*_3:KYQ0_M@2W%Dz25H5ak(Tk=E/K	h_(%Bu:WU=z(/gaQp1B:U3]:Ou+D&4M2v>AA*?,jN)~}5#n4U12,ro9&R,3r+|!RCN1mH_Gk2]B6had|9/FaHQi,WKNV]5GHV+&f{`B~sb~/Ju4:=8G8{*ku&;b&&V#5Y70/.4BEuz^R-9>S'lPj8P>f SfqG1Y#9c t9i,O]Q'Z?bXVO*rVt^I!Z/.d], @2k^odVZt:=VDt*+Ho`C']t$J63nCj&yaAp$L17Ag{C(|Kw*?{>[z#)M%		a&ZFRwBWLWjQ8P`Uqs.t9Ka(Kdc7duBLHIN%h3p3|]X [9uF !wIjOL+b]IHq~m,N+3-E+{4j (*we{+ds	nGM)76[G#8?FFo 5hEb1g(.r9%R(7USx-0n|>Wg#QY>8][^CUF6p[_Bii.`<)ZEa9Qxk`#NuAJPDb=<DiOIu%1@8&oE04j*>TaeX;_jkZu-m2WDn4B6r='pmX9k8QiwNRH5Fvq*H0M%pJ{`%&02Qd!FN	cdL@^g>p'#@*6!h~W)f yCOIJ?Y9).G*oY*1b3[mu@.E	@QJb[yI`+/Vd,%q= ;HKQ_qCQSjA_m8h^!jTL{r!D}YjBbB~Be#tf=4}n5Cbpx)+?Of_l+9=^}0|g((v`-yw'L3S.3-FCmE4-@u>W_oegNv%J!HdbxXg}}nB(IA}=XaX	iKqvYkI/`r'@jR2,EZ:#XoLFEuO>%iCDa:[A+$S]#QTw,?x5_A@7~:aWBKR.H|%!:59;glEmv$8O!0I,Oo g+l<zeJ*nMSc.W>JmOQg4nwA)`NZDgT9M5&F;`ka!teO66(5*`zj,zyXaF0>`~9R*d%#w9Y%f_mU*15ZPV(]#UisH2jY7AO)`e9pRMn!{_nnY)V~CRl_zTD)o?Mq+-XoqQWGJH'|,*NwafxBN(k^9)Hb&4 Ki%-)kNh#bBRPt^?S<@ye[aV$hoQoI7<D	;gC*NFr`*`Y>>%QGfN$=.K$F9u9`=$JVB)}a??EZt1<eH(X=~wc1L]8$qSLUOU3CODa?NR~<:mH=M+TLWuWz=)8EyR{$C:@O*S!'-`!>D.,D[<)iiZ<O235YP9ErW/HiRh6vj?|g}+lw5 8D<oTZ~VQMk!<EE9w23so&iuk~1LsNBnA3t|vS`={cm?$EVCgg.+yv:!^L ?4LyNVb6.:k`	fL/78~ZzC=OIH?WDq[poZ,FEd/AJx#k7(7?UM2gIcc-ADl3tV l|z71	AT,KIbCf:3g0}XK+DJ#_l599vK{4(oibJT(&6MH^UFg&K/x?Wk!Y8gMBbB]cxG53	(l{'cdB7H13{h~da*fG!EI5T[vsaoV,<zG;vZ5lq.[!L^76_WdQzqcr~h@GdIs*H;7[!b2C/eBgA{1!@8n f $x.}85	j`RO=-%OGBFW0CHCx&QH6r5ny~B!cD7;ne)5:|d<O@Mk2al_,m6O*%(J.%cdLe+[81xA+DCjYjj!_!F-+1E5m#WRyrnnLMz/:z02TZHm*%^]1PQBTS>U/eU3Y5(QFBH9y/piv&%V;]Tga'i]lJ~:@~80Gpjq]u/Q|;RgJ?m28NgQC$iK`}Rc4LJDiBRm+*3ibHU?//qHEj$ft(ylIrIB'B7`Of	d:<@_B'+HePT?!*70-$C4I|x)J1Xp$rnxtdX*Z(W0#w!#8#Rc'&|`Y-$583zC5dA`/d?<pLwdS<V;d'}-GV%?A	L!@o)	 aX$ADPa^2;V-?ba,bNjc-,D5IrTb'.	]2z|$0f+GUez+TY6C*zm*~x}!B&WA?|7&RbYFXy9j_pI.jH6(*N(?sR)1N7&8Sc3?{.)hJ|VC*C^=&OBlzMD%:3Q?#7ho>APfsP=~vK]79.7	hcf~FBP(Ccygb&Cv.GSL6?fnFH*kIC*.EV9m~[7i8iEP,gI1]80u_g^eB7|F!u(XdRuvef$WKTG^e#dF,.P#-U-Xwc-XT.eI%skGCA)h8B0_	 GQx.6/$#mB#6@$,:8UVu`>	f%Q$g{B`YYhiO1},0N3vdQldCsjdVv$hzZ_CX]=ib#Xx5k-& lvBr6'HU!z8m*OI[:lSuzRppmA/1:IwVD~<ywG/u	/h-=l-bgAGThDEAV*]Y?$z26hf9AV^V8?|*xy5^F{}5BGeQ1k*+QLV)@9]V$A	a5u]w.tZ-<h	-RK!g'zb}TC-t{FGuMR@TpDe34|U=$PaG#/8,9h}V_*:`t(MXx/,Sj.4=PmM&~bEFkz[280cf-Qf5/Ngv25N9k7bT#K_*bp_V]a7lQm5x5>K{s3^]={dHI&6kD0d.O0g&};__Oren25q$+6>YAyJTn	_@;@wJIhVGCkh8dup<B<f6	Q	6xG{7X]X;`fj-MU%1sq2B5)H=Q4H~@>1y)|>P94dGZJ{h~vE'{Od3!F,+7MGO7>(;->YfXWt4Tp*q[n3]ZLveZWtxd&Z>!Q<jXY;Pl)|z5|?Kow4 oAi5P@m.)^1q>IL<kPnDa.j_#P3OU!GMbFT-a`=.YJ=I2s`sYr7x0`X0R&*tW drJS	(;O{3$FT#=MM!NiHY%@;wx#m	ub>U=>)Muy*(X1UP{n|UJTX*yAv<jxU!S@	RaePY/4]A	SE3tWk:BLR);z7]41PidIC 3xA^@D	@+$Cm!,Q'%{L4Hr!goEH-|pVH&?Op=I*^7x{ZJpS:Q#DU!|vFrCjlR!+I+hAAxyN6C;hc'<;P2wvDA2H[wZT]8TgIeS))SA@ddy/Um^BE_RwBSb<oh0,HO4P|o]75goD]-|I*s'Aj+9c*>78wC=!$4lWr.uvvTctT{A42)r#YYbC^kIh%e<2K&`vf2Gaxg&1z._M]0P<)I_cGeIZ8+O?=di'&W[y}0XYN	p`f@+74hBVQ5`4yy6VUWPKBg-%%3q@/R+)c>fp{z=a)HGw!^vP@!jJ!bzQ8-5BK5jEiMJ*j]:~zd ;dGqdm<Hg3^]QFJ}b Hb,rV-M=G(#Y}#&[82 G ktK[02Nl-H5c!}M0JmY	Jf3[J!DPc1:du^6ZQ_,Ybq}3Xq@v<?g-mw,[$JU(5CKj`2S#.=?Ba.Cq*qe6ld,+Z2!|e^VeL4	'!'b'ZC_vM G+1<%g8:<dWF?8[3`z?Ul!4Odp7>fv++`%_2lshp%%~/~L;nctiEQOxezHuTZ;[ `/6S[C'XEW6RM6(S'trx-A$=#iMwNFx@9DFaqu.HLTfE'8(*mt'm(. tK>sPp!zTGvW&q:}#Cj2TYf=0V)G_8=~'<c%	LN1%vh-iIPUDWo(u>(6}/j^)>z#9gKx'di$U&x>q8}fh:0o0g^(gC)7xJhD5v-sbu#3j7Eci:LWm8p0B*0}o|,4DECkbG~?c(0 m2(|*BOr Lu3i	?ZY';/C}X6R wCDc4HCOov{XS8T|[:1HG,CQ!BBD-Nz @=#;H>eo6ED[bY][q;Tkv0H^POa519K9Of258(=e:#j^0L_86uAu7~]fdSZayVm{bBM4wc$Yb.66r1h&|o+H||%'zbu#I0MD}b!ew]2%5aPleJtW(5/7}?7BhY#i]Q%S&-`^?!90]71.08m$4;r*_r`Z)w^[`<ScS]e85#5	6Ah-	:Gudw/6As7;X	zY*	VeUVRyr$8Etv**@Q@Y/F:_=^L>-pq&8jR^Z^yRpBQsNS*G1beh4ub.D &*bzIst84u|2&s>,Kc5-4Ttea:rU,&<L'`TLb!o-{(9F/=h.K'70is!1*Y^mJ_Nw<	mGm[L`m#Y5#}?KKxk,zeJk_hbSYqnZO:l'w`>gTUv>h&:;fr7)*k5adW1I5sLGss@=|m}%3FA{~DDz1egX?$vE$bpQNO<~(fju++g'P2b[T@#QLz1bUTJM>i`03+}LMS'Q0a6q%!o*%V`.sH:07jR>z/iv't.?k|t#$;.uibGW5%C}FV15J9xu+	7nHJ7~9Wq951h4(*WqOmGqF<eu/E9_PHw,mUd3ZIr?n`#s5{wnT>(4eVE3WhgI;>N.fL+'K86	VQ|'w&HZ5WaP@3Q+'Lg5TX?crLOwJ!^,`/xO(zJWr=J )GZ6^uOX	=S][t6>ttXFBUk#BO8e7=[5RGC&}>cy:xm/a/Vk3PN&4#gKh_iKbBO]iE3F$Qy;t8Yb$s,u (dO^vyH)Fp8N>K^3OH/1EaQ@N4A=m[X`JEf2mWY*s.vu16j58)*YArL*8W~m{PmzZ:	#cZ.A7cTNuJGHXZH	XI1?6*.c:@Xah0mj/~{yL7eD j^1R|OWS+*wLBV;$)3M0`=e&	?B0}v+C$>hbckXj38}u(0]5IP=+9ummTyWxIFx$/guRVk6pDUcl5!M&eS.'99884rAjCCY#2QFXQ(X *hIKy;0~ugw+&1-+fP|?`p,/rTd'w$RSC ~M |$X5	jo=Qt60JY_Bk;2&) C_G?-;1a?JdK![7&4s]+		ox%_,?4:8WxkunjzZ:~@@czBP(DQD4!_r_HjfNXwoa~[`e9=Ibha%)ykKg1eH*AQ5Gm5+4`&}wTV2FZt_2/B$^9mc>B&l~@F!4;S&E>z6Ec]`2>zq5A/`~O]g!;i*V(g/.L#E>< (yO 82rY=AA?qpBUHJ/'aPOf=V1 'd/a^V*qm!x#CbN]u0oESPsfyiC/jEe,APLaz)qK@!+ui^A'&o8Cy3{cmL[KUqEtN%3=#@k|CbsByU*K>`JB!}A#FGlW5FdY%%+cxJ-0O/[/RG4k/UdG<1:(?.h`%H%~|[_YzY]cW`~)!ppA}) vclR{NR^]XD2[I}paJys2/J/L|g{!:7%O:ub:Al!95n%``<h0ur[#F[=O^IHJrKV(N:~&v}3i9VwZ	5Z9)mdvja%|fVc%D,<1q)5~L.tBu,0X+4Caf8L,}^j u)8HA}KjIW+s&)eibrN4U658[xNY>bH2>1njd~AC.R5p6!}T-slnd.~}=Q_^kMI^t>0M-zu4A<VnFRnXM#W%i0y'4_^!wr<'@Ir'gN8e3}RI0}|^A$|GC35D5c9?SBR-eBp!W`Y|2O*_n'3Uk+Fx;5x_TRiE0nexhkRb^XUi0}SrsN}FOB,g8Du#Ox*$e[^U!;'qg=`7X'(0rM0TA*|/EkJ62$AerYY:>](okSp.R a?/Rmc^cJyyrm`Z:7avL`.3n{zWY#/[j;;fTr^[c=U1IIJP!XK.ePVD[|k7-g;~96lmC	$VNZuX.yahMz]YsAN2saa<:+UI-sk${^ofFR$x 4~KqQSWXt/Vvo7N` b~<#OIL1SY-<aU5FagPSEB#}9tB	UBAhw3/<aD(iZDT-SgN}T!,aSz	;V25!snwOt0.]Y(41e_a}sAmHA,EL@_Q?fm<'k33=^!U,xB7[c Lp^%#cg2b-pFDA6#w}'QYrYxyB]v8Kp'ZE`OpUIMZM#68^?gk<f~O[9NyS&,FO:5k.P^A#ybAl+	j[,SB8#]nt1y2LC 9>22zPc''PXbr@s|3_vO:8e% Z6]tQ j0N];H95>|EEHW](3a*OuYi`?h01>CifD^b7X8EHF/N3!`ac|OJZW61e4u[v!:8!:CmsVcH0IG^&vG}`'nND;Hq4c3(^PiHU1jm~MCR =3IKVkC:;dREt%o6;e;&9-}NO//yN`&3HQLZA=dUfFh]V)8aqd%@(sT_D3/e>AY6(yQ%Wh4j1OkC-)4A^UKr5#G>,*c/G=K Tr/-W(Fw&%U-DpJi^l.X.!R^?LQ&r{FAgdX	_/I)T+%t8/>&GU5Cw4><l7l<~5J]tD8p%H~zG~PDp&{]m'@)D@$8vLU0Lk]ntI.0^9BLqfU'ZtppudrELy`lM7Wb0|NBO5>m8D5S+Dg*rs6m3X5rq=S8`V;I_f1*Ck+;5%D&X?Uc~&sS_1LZr$s+d$R]C{;Q5s7<$U)myQIMu	~9b;2d`,pNA?]9OF[5PM}:Xn CIgdCCKb=M__U++.ch'1Ys``]<WjCM+Gh8;R7ScNwzXw=z5RhNzb@5W!xH]nQfT~N#'T<5pBM&subHn!HOQ|/w&yiWC[-S8)4{faLA}:5kFD:_u%i=DpmRm-IR~pnKWg!+M(03N]kwE> ;sd/[f%nVq&&]_YHJ+MnroY,&*3u9= |_n`Cv^ @8/[dKK<v[+iqC;^E%7d	{&?YxNsX1I<]x*e]dQI_WFEnW-R: C:i12<2=m*X.w8mZZE_KkWO3mi_c=X^KN<G>oOherGlof(a`_w*n|-8w_+7[Z3d}jS~/Qqtl]>|.2L@mE@[!Bv]  #Phyy$RC^Hg(NRqRxF%{QX	NG9=Jt4&Bi^YseR<$jJ6v(NSnuYr~><h4M:.D~woD]bNi)V<pYGX7Ad2MGv3<ugO&ZK%BQH$kCgwY(*I4@Ybp+0/z!#NRcFge(!64Iodn|.a]Hp>ld9XOBKV`,5V/@bYTHnbF-iGDzP	19;B#zF-ZmmE9ZZd<}N3eEmq	q]Z,>.pd+rCFBj3AzvVbVaHh@`6*rp$9UPz4tc&CJc5[ +-_O8N|KA'6dgW91HEK3{2C`Dn5E*LL8l5ojcBr8<b_'*@F!<dF-:!>fEa&MdlwYCeQxD:7,LK 9TBS;w.vG40g(4Pwrc{AB~l?qU2RBd7,i&oUVE#,5NOHmJQU8H[X (^IMRi= (t:2.Ulu2k ,YW?pwa?l@XA,L'A SSJQv8VNWNBx/$:_+bE$,`I%RI$+/>&v+th/hsW2,0tAjlw98T*_NQ{XA'KB7<>-1&C;:K'!O	jW)b^es(<5ew5<4%y-E7$OrG2Z<1oX	gqqw/c@W(PQATV2Z3{';;ESvLl%59Q62W|LW@@@[Jwa]w s,Bv+kT?@@.@;)/Xh[uV:]9@IdjDc6.DfDES,I/jLvdqTotAos<I$;4#3I;Wj[Z9}VH#ItYYd$}f&[vZ--uCSsx?:~!)%'F!/F1#I%' 7crmtj=YrL!In*OFb==MX[En2|8{+kCxW&z-Pq|!V^r1*G-^-.R|Dv`Y.H6##pr.>uG.?'GI5%lwY_zZl'vDZ<TO^Q9@od^bjL7S;O5n?Gx82^e&3dCea-BM|dm4*#5HCi%2Z7 CUJY7]OWNu$F58LG<AY2(NN<f+i.+Xgfi;	.+{IrDY6lcZ-L%A8[)!I7RE6^o,<@L]Aqe37aG04~6Z:7R!h1MOO MkV*0G%6,&53EE?!7yAZdQ-/(:q?sLq7?Nr`{l #Az-WtfA{DsY,QHAEQ(clTV^+>|XFVk'g<(h$4?,Tgk!hQaq0|.c%PCK~q<mY0}^OO_T%.#aH?aLFQ4=c^C7=|q^[G`9gNc]_q]!Qwm87+6GuN9z4k%ZdoX:u['1#LP!#.;Z$Y:`?6_FJWaR`S U=1),]Ip-Q>H=>u?#l%diy+ 3t@O4h3,)20u]cBn$n$)	%r%G,e5Ps$+[y^oVd&]Cl*QkH-B@KH[s)N:fKEI7OW&(u;hg),$vazs@#]a8Qc7+}kDn=WuJu(kdhB^O=ST'L8Pd6OUZRYA>2Y2cjF|H=8hr#q|cT+WW*|hF?{)%hdP.$M&Ar40B^mgX<m9)dN2p,%8;v:*MQ,Rss ~d}1%t<^j]YpimT-0kX5K8GdvtO)	W.PB*$)||~*::MTe)/*nZ,mu	W={D-{[8	[6a xD2# fpE7,	hfzY^2v--JV|mhK]65w>5s4pf5uRNH[jx~g VPMb'y83!L.wIQ>U^r]eqBD$cJfvoiPigko:_^%uwF@,)keWXY?tF6i6{^1Tws?..mK)fhD]?ARXhN@Bv<KQIh7U2MR9P/	aC]huQ+=;:&c?yDA6C9F_i~!QNF<[8eIc1b	wj`/t(G6qzP#GqB<bsz:tXdH2DiHTU;_$yoyD?}fyp9@h3fxEH<LeC[E6VA+-HNR| N$lnZNEc0w>$#mxD{J1N5}V`Y!Aer!QWp3:Ind(Do2#Rg^ky2+W5YRhKUW]{xBxMpUdT^U#tHO|:=?X^)	g6CH)QwRFWxIjEVNM2qhIRxK.l*zD,!ie2,Iub>;(!b%1;Q`n<A63rN[0U9E.?=fR(D1b{~PFx%KNPvO0/{N^Ti^$)Nl2ErV6{=b$O84U'n.CX%+v@	D[[$KCOW=Gt{(KaB3E#N<s	G&2)y2&1B/sVaf]<J^:>[??5[FvG/l@hdb@59/}MmtWIwY6Dc}w>	XL 4D$>*KhX^SG~Rp!<guX(P+,?UD0&sUPN)6a]3]M*]F.?*-cPooq^K7Y_Y$714=j>*20tA{:`'H	pk7(Qc`T!pdf*+&Krnwi2WyQ2}FFliI1:=:J=	NOMZY.I!v|O0M?K?J~G>gy(Y_w6h<0s.4#73]0{3o%G.pU0sJ3ry2P&?,o9bm`>eWGQ,/CQV{@9E Ak;_]gWh'2?vmYWff?W79X-g/Zk 4}?XF&DKEq[~GcDTb';m]7^OY+'!@G<(~$NB:81{W:NI!aGdS}ZJA$9_%*Y	'.:maY PNxR?bS<ZXzmEGbst!UJ*oW~!>qixhq	*X6)mg|WY+R'O*Vl<{+h6M[a`i]`A>wB7	K7Ju?YUqUHb }K=}3>BL7>NfpZ]>T&!V(Vot*1E:,j:h ,Eoy8VIP{=n[> aiL]V376D=C8v[5,7%I8`YF8Acfn>a%.	YGWzKfXFFV'so]_<3;Vrc~`n.izFrBmCLr)>nqR)CUhx8}J3K{NSwQwwM+I,8qi{Cmafp)9nNTI)`hyI2}_9V. Rs>oE};/uBDP	EMT9e'L`1sKj(C0Wh)-k!/7@D}r.d'v_e]L|MH3Zs79,IJ-pyt1!]aX@Bzv[)gm`.	68/koJg>YhVQ>.BtqdE@.>d?,?:{ *CS0=s.!S3uhZYYML)gE $&fzbdjiW>m=,Q$Q68A^>@OV_'o{L]>hD].4iI?TI8>+*M{QN	z	F8Eg]HbOz|4}X0mu--+'0#y1n<'f.W(bE63A[`!,4P;2S$8z1nU9j-[Um+g7jjB`@6c+Mu=Nas,WW3&y2UzN}0>eV$ g	[q1,6Gk9_Rrw77Y3q!'nuu4mi}5AOAdq1~b 6idcs)d^ H^~R&R%CFmQ?*'0va['#ZK-aEk-22kJlVIup|q?._,Sz-/!vZR1{X@.G@iG	Ck:{&KeYO=a{jW':!Y93)aw)7]d!DHc!<SNF^;lH (0l9sC+BF>&_)kS-o	eVU~	<Z^Y1YRnx(lw-s5eKKKMGz#E9;<-W{S}V#Pz%&/(a@y0@Hu:kRr5|0MQtfp:wMU}Cgjzpm_Hy>I~E sgiF'{oAF?Dn,2?^Ouq&zi{5==uj)/n(0F>%yAF!jY53](*TJaiCc.sEe_eJbOGZT=gKB=IQoay/>2yIg/g]!.}?5~vjXy&.YBMs)u{@H>u DvJ+iFYkfGp*Ol`v)A2cHIA[zP8zcGoHhm6?8p1=PKA114CseI$7CB#5$;DnK^9pZGtni/1onKyc2b*A3RQdx_#](vm5iU6:NdZ7oEc^*R51T<k|F[U|jMBZF(W3L1mU4p.:fjJ@af]F#&_;a!a$@Z}W+/A(WEW]Z`R_lKKa427;Y9Z#b13M)-?2?5)({Xeq!H]Ri6/ShM	!bON9up0koHEdAQ]o57v]4J'8eAs	R``C~S@pC+H1dH_G(a_:S{#ltiI ^gh$<9LbyzHG_ohJ?>x<*w	vCiRli>	dSi/i/;hRrPS1J,R*;& 6[6{oORhiDB.(>IrNmffm	k>*yK6;%>AK3A9E=*2B1ErMAmdP{,12oF%i|-6CR>DYEZ_	0$qDYgb:Ebd @h@w	) Dk.	bwS$ GcNIOcgy}.P1EdZI.a4@;z|MGF%,5P9s4P-Ab[!ulN+kXAjEGB??/?J|e)@{^.H:4F;4H7U]16p>wmG~5c0_a/7k-yY;}]|'3FXs@b)	3gZ6_zv&m&b;vDd6BZuYCPC7f|Mg^1ME,.Au~q?L{=2:~X~8'u@]$#*Z)ha%oRDddD7K)BZ6MSqrc@5a[]t,g!]3;RFUg?33EoD[DsbVFEqH_o),/Pv>#=o^t<--PO5@x.>!D97Gu^@_IC)x@8oVP[-4#gJF>^/lF'Aa3ANN2|BOPX~Z(O#d|4S(uI6eKEi7R}JFN]_bP|vHM)xO#(Sqe_z;h!qV$:JOh?53Uysk!5,1P53=^>*<[[{9v4nV@7HF*~MdkY;1<xxYCL^XO7Dwo-(6+SHGN8B*KpZ:-$-YA|!oS)qpMu)a	tiJb8TUyT?XA3F>dj]Qgw'#s'/)V.p=Y#5w$'yy	u2Q$re[Vq!Kjb6&aDl$0p_90n f);Pszr'07|@++7,Dcj0n#*P^VO3SQDG7nVwptgMJ(}?=ZQzRXw,*EYu.S5@T:Of/0Y.#h{BwrQLU,=	~wqNyub+*paJ,6#^f1*KU#^<o54~*1h^O7	%!:Ww4>ZUVBa+<(	V)Sd1;Lc'tLE%U+aY[(Z[',fz9t,[yxjt1w!5U;w'g#ON>##&9zRW%@t3%r'+6{-ZYtpbCT,n'VidM4ot|U}'t{f+J<q8%S2YJJ}H1=r%H9S	,;Q_OIyZ,//a?JI!Nf(z}@bHO	I5.5#9mL}^(EVglL<W}Fhx!v>54c~J%f> &e?ULg jg]B(yd-<vB(F:hsXg-KEspi]J+9m%rK:')G|;M>z0zf)g-!Q#s&#k[Yce=u0x5}<{QXkn-w,'VD1l)?P0oJS5?]Rcs.4W(R=(ucUQ$JN@Tw(TPd.DiN	w9^% q@H#gEx:1#[=(/IjhoGY<g667rz)y4qCq+2Q!]^lZ3<#%.dG-Da'Sr]d81pH8nyU~ntYeN'iIT_J#>vIdy*Z4MHWqURe8#mQ0c06H5B1_)+d*cC8Ia!?<W$uh%n,tb	98YX[Rsk&+xl,SC3W'z,6o=By&Z$*ceU@ _65(gB2xsk		`[ZQ1+XAM!@1:to!1UYx[qXco.x:ASL-^c6c`3cu~|O@(e*y]JBh8GvepV5VveG=XP=V^$t|Kl+V=Pirj4V?Y1VmAsY>9'//9>Ke1]r<.zf]BX>`(p ?SbBP6JF1bYj-y<$`]6CbE6Ix:*w@uv,>d?K<#>YX6Vx$Jve$Ofq>Mz[.Uv;6L@eEZu?kS&(U;F]#} d2R>^1Dg~`jEajb>z{+Oi1JjUV8/^uo`vO=$N/@i=kw./PWH!/[Zl7ZO8%f6#9?!P*]}}9oj(aH(/XL;yJ5Nd;TI1HoXzo2XV+Z{:XnhX%*a'C_u]%X}zp.jo{-O>$^HIDlfl%hYfc^ezwl9QQ&>x4Z{[x?yKuKP0>H-sR uPy_r2ypf=%V.{!7GaZ=;x#wo-2tD=EYay^s1D	JO|PB8aO#_t;b83hPHd&dgU[Mw=]e<wvh'[6 lP2uC[#Ic	9_A>;Qs3kdv 2L85(.I}!QR/uO(W5E[K8EKMafdAk=,yW,: .khhsd|1`/`d$Tm:9wr1iE)4:y4j5u?(DWF+.GJ2o-M^h6W)1O	(gQMC$v?G]SoLc4u/ ['s.L~h=^IdES@AN[^t *c*/'u9ODnBk>|| 5<LR<fu/?f<s6U[T2y0l]g,* Y	D*L	nQOUKbso->X?ipa8N!W)!L-x'SD|!cI0 Ds9o,mfLX] REy<oBEBJs:fJU(S&W>zz2[EWzj_}{4n)VGZ:P'mI46UW79P][~QqG@5L15'LI[fM*PYAYz9]`rO`I*;6ub0T{p4%[0v%:E*;6X9joY!@Z*t`iRvi{y+[Bxbr}HRU~OK$ (Y0[D:qx	sF?91Pv1M,NL=EVpES06vh#y:l);{8[ys$r&&rHck5P-57EF)6rJvK,se=)2=^2U}E,4v~EI$,a0p=APWg*{+}G(A|	U).yN>1obZt+4J9hm26 2b7d	s`i! k^JQsoMU53]tQDf0Grx;E,N0*p,SH#8h0(1Q%+%+8vmLSs=)#i}LRaS	_,&TZ/A7Wp`</785%sJr?)a2h_k:+ERR`bCqcku| ^f<nO#=P{CE@t0l.0~+O,'TAUb4{!RH~4d44?P:RZ* bbR:k)nZ#o F>Xzb>LO}B&^O/I<kS+ K>,J!6#9T-'k;U3e00(;!dzTO5W#2:p2u428nk1LB/} ;9]V39Zb^tsL!N=Mr'oOm)cl0[rGMzxEw$`G/`H]h%74+o5F~g4'sqN E]$+a[Z43G-{5EqsfWx> s-IZ4Zb9hxUy5?TMr])%cRWRB)te]<7l~88x6SqUX?(X%k'Df	W79	Isy'ldC;R8*xuF2B_Sb	TxX}vhUqDt@ZJ=::5Ja@S+`|@%VwpKn`=V7JcYp3@E[B`<Ru<*'xA~5]t1ca>TkkH?x(;z 	,E [R5UC5,:-zewOLOOc3G[@m>4?n`	@XTobbM~dV$M_FJ WZ0_tu1#!e{E1mm@ek *<kh&2d2a9#p `#=gea:@/<6'@FdkH7[Gt;5ts@rBtLjXn;HTN7G^LppOza0+fy<R/qQrM_D].s`	&cFVZTDlT(<,te|A/yaHg<<|7Y|ym*_'y-l8A9E'cvRQ[t?A6:WyBZapie;	1 YCi;N67bQO*g9|Ih	&G*ENR]#H0H;54OSDu*]pX}&0E6cQ$(+k~[!X7lx)#GB0tB:@	Bm7vaK&+?Y_.%	|IQM:;[p/(lhh-#T9QWNgJPLnp=+@Pr~	}A eE@`3}D7&i,]ox/9+IG(L~-d%YdLNaPZxBNzB$4_dwFD$$irj6yn'8 ({(EP!^YE_vxgrZp_vN!~CZ{;Pt0((t_56J}J_8Dc`?J@N4]+dsm[L ..+c;Hgs^7<NvdDX4grs 4!&INeQ=QGUzZ(BpX0DOz!Fw8'|AD;(u$}Hbdfd!V,'s}Wt95`mZ#tM,/q>hWc0wP`7y4p0+Zz,g0Xl(Fk$>Fb]WpIb,0(t?qf6z%=oDZu3}&yP+7k GYUsFmZ'*{gNW84CBl=Ve!qdX1N9B1<'MKa}gD5L=xuW)!UP){APO{_P]H4m'`s;;9boWqa;RLEw	LFU*|(%.Xo'XFdgO6&>gJ}8.([dn7vz9Yt:+ZDL@%T4'B8@6HJ-'=:5zIx,wU#j%&iCvtcp]	:	S84o(fqbVW=$T(- 2=jFiGT:![aI}+oHt%Zi,, -yXGC	jO'S1LLYU	FbH+&N+x&#[BHDsYR	KH3KV_q;z2-F!-W);uS4iQnR7s7|,X~	iOAL]o5QuCqIZ8HJtDw)D_Ln>L`.,H[(|EID)QLbPcA;X+SR)q^sF(OjQm2U,9:[EmPZH 374MvW*0d;}UwvWP>ZS`:6k6D9c.K@s{,SNbu/	CMT&U[hF4s1&/oi{L0W'cN)d#k[,8Rq<J5N,Fu-|M{,7>O&dBZG2O;l -.U#[`vJWSt4HJ!H2Q##i>HY:Sd*1K87S%F%7%TN[0Fn%3Kbil/}6Q&dp6MoU3,}/FW..tb'!;J	HI'eTBg6cRxGI/&gw67D/V'7*J'7H -fo/X1Z&_K .4*p*ocV!KEXW^0pJ@'x{z1&?8C=F7PT=_Qhg)3twhT:'[Axp9I/z%q#Qz1[#c${X8|Uvivl#fm*_{7%vfIqkH3xRj,Za~F6*RCj3},*n	DUP{G(i-_U_4TbjXl=pV7v1>P1|VIBKS5GD(jRc_P))!#?%	Kxd0CN]:wSwU'E-%2*)5x)f0o|~s_Vg/VelOm;l73@^kPYGJp}t,@:cRNCJl9Rg<BWZx}@+[@|CDBGcsfc*6C!YULt'smgK+45>*ZtyjE=G1!;?[?L13`SS>stZ95a~yMw8>ry!}zAb1YcH(`@ZXX>Jp#D*FFV	 >OVQ %[fY<7uw.ISOr(F7'ut0]2VyX,%4V&bv	DVt^.$?3w>@cg:Kzt4m#	e|8nfZ|.:moB#-Ni5AUPH!S2F~pc&U>S`]i.8Zd`1;ck=5sWRku8/uL0#bY#OcvTF>r48%g={`D#U|nB#?kZD@6}u(Nj;(JQH'TrcLL=^j_[qjgfnR>jP46,MsqsGXb/(ELd:C!4%3z`	kPs'tKKpj(:Ke q1-_d8 'dhnG[tNu{4b-{1(cpvDk_=y>'$NZN!2wC(C%1k,_D;=p^Iy_!UwR2 MDYDTFrnq65Z=4|){>--r`M61GZ.$$L=34FsW-J%{8,_SBkh(:[cy)?3AB+X,$&*{OmN .fw%5Q-`O]V$@iAL,30~M!WQh_},CiXQ{c+y 7@#w	}?O:9QaF!*=9:I!LgNW[0hzliM P}8CY f%NKI%@z&caXcT{@xE&<|bhx2m4#`7X4h?K5:7R]*~TIOJcze5(1/b`L01{u_0g)^Ya2NWzOuwCUj|KC}~u`pGj7j#.1o=!))O)hF sn7E3eIYZ0r^fJxx?Bygm!.Q~0tQ%3TpEAM>Th5JRLx*|#N;.#AW64n@G%4O$VEVtB&Ek T)Q8Np7@+i<+	UL;)_v,]/rd)%2T:!e@h9Qq3+J561pEE?<q/&GMIZSB={.SC3<2yfk5FE!dm-AifO3</e.L:V-=$$8y514##.FTH6HV	j@{6aa~f;e1I(t8}(rURqZ=Tx/djmX2/y%a9Jk2F4]f$$;Tc23.w9T;G^o*L:Ur(`2<u-JKa4RSEo)PcofLjIS-g>A/bz o*u9|	_}G *z`UEx[Tke0N6=*UK<?iSVq'[sIi#r-:9C4HzY d^bqlWYbY]|t_;D#9RE	8pZQ9TKCy-	Of*E^O@,6}@#&G*Sq3$#SRsGXH1hx+DE	Mvd%G4$Ho7a7fXDFV{FJ>?3:55+^Mr(__bTO.0AAkEQ?RP:A64L4EP'1C /ZAb$@k38iN5.jEW_R5{[?C/yeC	q>z{UB#}YNk#:3-0`'xAK8y[K]#SvTv6V;c=wR)O|V3VWS$_w1+0BWGtp<3;]KHNGRwkcHC~u|i?7(nH/:o$BBY/&Q(eHbP*+=Oj Gsn[Gt2G3bn|JF*4$'7)w.?R##[p,6@}yI;e?|ZN{9C	oyfGaMb?`H!MpP2${Sp#A3<22`6TWTlVTa>VzJK+djSP.P`T%| &z/MI_?pBOmnllVa;0<F|>>%*@pqlSIiPYqW`q-@ui4zBYJ[15{uK2/XQ$C!'a(,Jl2HXSR_Mx|B=(KZc>)ejMO3kH,$F!:g4EkZup#<zGO:V%?drW*VMWN1,:U&,ZJY_*!rNYA0)pIqDIuvFndO>mrS)5SYzaaj!{:M>6V%sX;'(lER%D,q?_PTQ&Ux[AEbUdd{w.,>a4V[ct:8VGQnOVwJfK}2?X<:F}>Z.P^(OYO(%=vp{a)I1W_ZW[Akbc	UD3]MmR_t=	/&=$x![IdXU*Y(z5FAa4&BWYO$?g0BXog9^LuwN<bH^y_]a%t>k-!&yyu^IAMxLd	I*M/Q,=W&Q2TNm#:e^ZU:3M5Wx@gst)<crsD${|Kz!:LsRKAYO!&8lxFQ)PsP/tf'B<~MSD6wpU<%ViIqL{H-&[}:~M@,,91Dn89@3%kyaJ,[Zt*iK&'snbEQP_@psE:;;xy{(m_:0w[eFQ[e&Xm)_`Co'?^S@rmNvs}%[(5oQ]aY4g5mgT'H!x=Gf;%j@];.K]q,@jbag0[s1Yh@QxTkX3h:hcQ8c#R.$E)Uw,2b->p)30pe`VaBW>&V1Mi'V>t.EcUiBc03^R8zBY~8$3yr[C^~AUNWkkHg~p@l)dv	'YBGiwSm& %pONu0TS#g,$!vE<ES8S[qp[TVN#_SO>xp*)!q;v~('%I157Lip:.x	'lr9yzLU`M)!lnebcBbt?$+FdCVD!Ffi-wkHD}sz1`_)2{I<[5;>Up|jH8X(r;(NbNavS%(Fwv5 .EI~e#+Rn%F ^RI?NnJ%(DG5f^A~9f$cm<l[~ ?U?[85^bv)}n|	$o*QPK,^h5E:Th3R2^j-orWGQx?UZ3+q_y> 7#;kah7UD*3l'i/ho-D`.nrf8jcwU!	9)@X:U))[P#);BYzF<R!LGb7~M(pX8mRg?@%)ZN=EEsZr.-%P}}PToYcj?!`f-g11X),7LAa3D'MnNJ?FyTW!%;fG]JtW1GIY*mi ]t|c_1T03Uue6'axE%3CRF	2H/7LbX)>7:Eik2KM=79RY%8DI$g< e,b@g8(]v.;fa^s1	3h$mhWqTd)D0*$z HKaLw!N)z#)$PKZKG|N.@?%NY8e6zDOkJ9XGYfccJ$AxY	od2PAbn' 8Y%>YSOp#h,|K$mI{.Q!	CmAo^>%y<->.J3y($]oTC{O)D@;rHLwZjr5;Z*f!K4'm*$E^bCHl#Imfbf%U~?l%pRCf8LR.V#a>Z<cQ}x:BO!KE46YjmT-A}#BZ4$DG<w=N-7k'!W%iLji(3cWl[$T+=7sE}zrk`0$isWfkR82(S*hN$*MQ4;`V00v]z=[RjGWyN4@qXVAOpMR]m*`E9e]@Pg2IP$-a`.Jhez*:[HS=P(cDcgrgSzOW80[(6$Bh$}Th=c#DlG}D|^PQ77X-$`Q2oN/0HF2ge2@O>e9~tE9QLf z}>k'/xhG_1Y4YJ@__UjQ= Wd=wvWe1!cv]d Z)#NCUGis{W[OI3mvPg)P,{_WD1e8O<YI9sWz9)ID.h2~*g]6DJaC=Te91?st4KjVL@pGllM@ 6G+!=%D?;a|@9F:L!|%w:H[)pcP;TK}Q.cY!krTM2)1=o4QT_TOQ:N/CauY4P p-:3/AQ;u^8ppzAR]v;-95{]ah	Mab+D}%*>V>6hP>I*	+6}Md+~H>8`w*=SI(tl#+v:k{jp;xT-Qg'A=?R`9Yu+%Fpmh6y.lj/Q]-3 Gs+WOM9QOm83d#s}Hp~Pe2kmRPA;Q qx!s&x*XqS/?+lV@>1CNW~De 18gCr	yGbH#=_)aKy`J,@4R>	Eq^l&9dDT'&zAKM%9a$7F,x#JIo)VxBgDvPr4SbvXw=3Ur8`g(@S);*=U<G4rg,:=IX 2:'V07R.6harMENH0Y.=`9.WYrRGet>7gVT	6d&J<a:2DuZh,-*g3L$$'vX2#P5D3F'N9aiS.[]8Cb|pp[mY6Y(5^'C>~Em2	o*W@TWj(NN^lK*;Zd%b@kGO~! 6%Q&w%XHil9f_O4qlNcCTTd)5w!p0/e?CM81Gi3TFe;]#V3Zzzv,P(p~U2&T~l1zP9GA-2ada	Jcv;F.?Um,gDU}qW%t)3N_`c-F4{|U'D?NBW&RhlKzpX9DfY5%sCk%T+%V&P{:!]y$mf_QB1%j]]CL2fxaF~+dxzWN)n0ymN=> Vv+[iAs9'DT%/a=.vmN~m	N,W~)(6N,)U+lwNN*Lk}8;<R:af%N4,iaS4b?rD-%c)58d+)Tq$[TU647sm]'V:?YlNy:EWh~VA8`DAcvF	i	5=k:H%|la:+3%OQpHvN2j'B)Y@y	3qW5_GwbFa1-2_%.Bp@oZP(lc'h0OMMP3F2_B;.!?yaIQK8uf[0%RV4Y5CAMDOTy*/4By.;I@1 e@k}KnT!,^<Gvs$64mRb@al~UEV7>2-v@JPH#?nn7LfT}$KwDBMD5p'Uj~P.rVY}`,H1Ev@f[RL$C46X	j}@u#&NC*K-=Ph0yzCD2i=9}cf4O# iT	A`sCMt+[e4VmblGFt^]`hr	,3omiW;B-f+p;|n2XgP*PAREAqTn{aPe.u<?=XWXLW35fX5uiZz%IDxk%zjg+N[ Tq$d6aDKcD>cRB(~CNABdQQY_iPmp=Qm(U'Qt}G:rPZtf[Xu|+T81&u}T.z_|b311B*c~_K)F&U~Zm`^{}dBMh+TLGX~6O):(d':a5	3E#Bup{a]yM$:?=JTo`x6{XJi938)C0:n#xDNk,SYXDY(Z>+)yK$7h++SN}#/Cu>[IICc~er$0e'=fa/Fn.6'3!P *.>z|46}w?0;r?Sj)(Nx$r_2-xLWr[WnC.*B{8@mdj6~>-8o;)Xpz=?/AE%=W.)(V{G	yu$$P@V}eA:ic^+f[JzF!U 9GQzTm2&R]^;7m}zE1mNdd_*[D$%d>HM$ds/!191X;mU@re>sdn&wAH0UCRTfuwY*7KLP+vIqtu2@+eq_.AU[Y~bB>!Kkcoyl0UR)AWfe-Nk-rUwgi1o^BAQ_W>I)S4H%(_t6A%@l:k35wI!FAvOLUl,={t=<-|<-|J;n$o-Wb	6G/e=0Oa2ms[Wif,HF/+E!;7	ba@q;)@U0)[GFoIQ.hcyF{<LX4^}M=0R<Ko=k+Nw!!ZQx>Y%R*Cl|OS)N0./f?8,u55o`4Kf<LhD[^+@j1P|gbR>64A`):[f5Ui+G))!N C|8^LU6f_N}Ap~:S|s'dN-j:l%I~c_[Wv>$wXPc$	9bGe*%/]vP4(BIY2$4kc}e=@JCuE/<7%smBnG)N7,:(5>J(tnKE898]2P!	,qPZaT8:>#Kv	5cZtp?fwd:t{!#Kj<+dZRM-/F!M!('iD`vY2NT'IP4^gsyne.!rn$>M<E.1>PdbT<t!DliE;Q]zE%.p:AA]K>oY,UTP%imyrO8 Wdm9Xme039O^[zXQ%XyoD0$$+c~>eQ]#:_M.p,KnfRKTm)JV&J3G0.tiBHm4S6~F>@*~7}^`k+)cnP51'MUD,^sbmw@fPh=wjZ<3V=~DS`*SZ*c~in+T!ULKz	MGY@wi<NDlvj/k,&%S@HO/}u=QK`n{-b6Jh>bw3M8]>O>eWTMo|ZL3<Ap[z 3?}bNIbU5X/V@w	p(airp|.r9RyBzdxY5qaZLriM9j%Io>mZ;F9J]#p@5>		fj=t&XlBt8rVyGY+=j;:2]v%yY`8!Wg^#ri^)YTX!AqN5loZE+t'8qQ]:]&%IS#<AJjwm2I $^n9-~4[Y]-{Q})r?d4ZjwWtWC`tv!D AI{N?mPz hZ+nZ#AJhA]SH8xp/oGZ>.6ZcL;H&r:W/?>6;J!OM=wToi`R;>+PyJDX7=D`7o;ZfQnC^D?fHs:~J>@,8!=aHv>'kj!Fa6.Mx'a;X5&ob_EI-@Z)[E9tk<s&)Riu?OzR7ZfGy'<xAl8=H^g*B|1lj]#1 LL/vYXiMJzD=fN9Gm/Z*s7^1yDu/;+8,.POe3{8Gq1G&N^}_9GuS*c02oBu2uTpZTA]$=qa+#{^W!szC+^<%D7*>8X='$n3;l7&>$q} F []z$/	|Ov	V+_8/+3vc8c1TG_e{u)YeO^H&wg#q60h_diJ)`:X#>[@dVQ1Y&T9-bCB4A55<WMl|HOF+SESdgr%kE~RH,SL2.ub!e?R]t!YUC-uXhZDK^XE~c} %)4>[Akr;SclUFQw,2j^WwLS<!PK_F0jTbDaZ=Is==G<?+Zu^|QN:~A+,NT;s@gBQ~zg~vc+4	E>$lM}OqO_ZsrJJ]au~1QcUaAl(vh1z07HCO[b~}2>8xN	1^U4]#}H]L!,:T Vi@_SE37[[suj+p!w/G9k[}9P|z#ezdO)T2Ue=R+ WaUI7,T<K]AlQa~*SS *Iz~jL&YxiFQXjpFbSSQU&r!#:ldXCO	}<@kO#W'*D<=$TZaa	0lQ,>aC0EkY7a76|f$F;$G8G*Ld?{NAaBZ*RO+4=c$!oZFO{r!iU8FgWFNCQ 5Km8GVCAS0|dj^#sgf^mB2LKp'L{mfO.l4E0 ?XBBi<	w	n}J@X61kDfYi,j;g<%}9TH_VC.[-dRM/Yul#P6EKNIDc?21;#ZH6>OxUv5#?;i@6zf8TkWf%)>=0de=WR|U0HvJ&HC6LF<O[9=^ow6&.]p2tS[Wh}-ZqzXA,h@?xbSL{$q{OSG,7 CyCS=%AGcUzDC>{Ea/8}EC8YP1	P51T~'vW6%&!L-z;A;&%Ly|eXIOXavFO+.ei$dg(wsjO'Jrkjin3YJ!1?-j/cj#B}j6?/L):~	ENvAG`]n<h$1Gw2sr>$^ljUdK%NW!MN==aS9,@i7$OM8l$jxQLHbV<L/Y+S%~,[x2;}zoR^6{l|]#<?~&+OS~2 mIF:sKp^<oY5`9q`:kMaa!5sv]]1U{]1mew	OW,E!N!l1(gBp<	^U:/p{*^y(-=&oc-n=@nxKz6`l3'V rNh]<RUD9)-#5	.@D5!um=,gBfDXb;{^nuH.KdWH[/M]P%M,r[iuK2/#d_Kg4w|zbq&$&Qj]uUIcB-E~jzJ+-SS5vG7G[|Nl	8uEAX9bCzB%db1$;0>S.5A&eJVnzNvG/kY,cZ4@Q{!_A8^26ETbNQc Fxy:H	/2k(PX-J^p,iIbf6f0p%,vW|e}5LVMW.XoDy(D-HA-{,YdUL.KV;M4v o:25j7&9~~F6MpS{D]c+k~5+M7@a2^YwcO0i70uPk@]s@8I	t $qW6nd O*Q:~eLA@s7r8!Z}c1njutv=k:fKe-$H[&}3-k`Z&`-?)Pm|CUm2ZJ]Y~iEPY;,;N-Pe8'Y;mW$hK	`c?boL}W59a]KYb3FYq&&KZwQ$Z]^c_2	RjFr#WZ)t{B6$1%'>?dU<~)4$e[f9mo[,ZBHjA[5(xa'_IcQcuKoypJ_TA%gz0}p3Gi5En1Tu<!o>ra3FJks!0W9y03yMvMumvE)	C)>j8[:y,(q*;_W2A)Z9/Wwn&5uF|5>-	jOr%cDp01/q|np>t6&?N;1%@YvsW;5 Qk:J~kP0k> =&[8dFGBe}<A@^IeK=_<QN K,4,C'v79VSYom7qj<zqe<,!<3{x,dbKnh5,E_eSle8*Swop&4f;CN4(iNFXtr?W@'bL1]`!<SG3Dm!aZ<w G3>SCT1M`E7['M7f,vJq#)*#	P%[(AvkcCNk,3*q	o{E/-dhc	TA+oK;N#LHJ*(zEhVG{`e!ZZ4gkcD9$<M?9]!zr!VXpq[9	BdyEyB{a%Y@zQwe^b$)j].JL?CrWah{/]!	+ #Cxi;wa^`v`W?xEadEF*/zNIr0-,*KAe]ZO|b]F8YhM-u	({0Kd?AMJ;jf<f~KLZ(G9nQ$B#M`(+^Q-+b?_>Hj&gFd(y^AV}Ac(%u~rH|j2-B)ol{95PcHCWI#T}e|	WcqX:c?i-f|EG?h^fNp~ NdPP|QHWGj)70T%./kO=v,c-Qe`N`p4Cx+6MP2zXYUj3}2CPoa,DA`!R*E)uz$a5En9ABZKOmu1qNQ.=i4I+#k[} 8]Z7lipT^U#x'5f^+n&MD'8o>`+FwhV^A6s5vsS	6MG$YG19T4NvOatIaK>kV$#:[H>YnF|$:gSgVJ-7;vm_od.`eFTeF#mSNhAAbQ<0-0$zdz@$94z2	,}	w,-#gtVl&tRJN:yb(x:UdBi` ;oMF	D=FLZiPJ_2JAi :kjGVc5wj<La|t	 ^6H~bRS 24M]K.`|Rb;{vV9a[	D;F@[e~*kf_;AmSGz-mH,d$/L@F	Hem3-	<Sqp+	%:k_h]t&eXy[(QLsWPsi%F=v[=oN2nJZ;SmK(f[Na;,CDlfu3W;q}J m5MTd7%2fZ/Vd2jVC&*mAV/Sh*:aDnVnqz2Q@[)q1Qz &:+!-vV5RX.lN6%+^1] u^@fe;&@3qJ?8Fdf?qhUIdNv?`:Q,j%)(/~HAzf+x=V&!0DP~x^rb.%mo.'ir}/Cbz7_0N	K;a8f+shfh>~`KK/h|CZ{Du%x^O`U+~l|dnjsE^`RhH`yXcK3qpAatD|f&,vPmBbl%rfa@W7<3QeyRW]<G']Ixq7?=O:x|] &Zm	UHO.n_zZZ]#A<K}*jt[d(AE,F|QcC~'tC4dC~umeE=G*>WJ]q<P.dOu16=%S[D>Z9t%%5I>&*R2[W>T%/$#s}QrC>H*%u>Ar[]N^fUoVGec^+$W2:RRBmnU&[[Ef%!EMGY2p05)7TQCB? -I:EZ.Yy8bUN.Yc<{3Hy?jrE%cAx.VuSZM'54Z_!&<WP9+^W%c)ZBjNTKw{ENY)Xa4'T*VAzUCA+(_&(WMb#z=fcg46=.z;z%0V^Ioc.,c++Ua`S2QG?6TL}	n`a{	+fZc0fEF<(YN_dv]Xhe]=|MXSI+PFxNh&$hE34a=&(L9dcZ~A!r)U]@,+:5 [)s#:./%G^llJc0<s'[N`iW`R':9Yf02J@*KP';1vRW4'``b./FGm:P<BF=.5bH!XVuRPRHk3[0=f0m?.Ld<fsU`iZ$8>	 ,$vQ6Ud.&s]@4,Tg@P.NSU4>gv/M41;,2K3KP{$wdcJ{?yBg!oNXmxX5p+zO[G35AB?='s)4((SV_VA[z=7,Sc_F6&c=Q=x.tApO1X#Fmu*!JQN{ 1/*_-YV1`_fQP$^`RM7?D$/sY _0ek|q<Lbt>A-D)!B2is}`b]]#NW0s|`}f=sO@.OHMe$0&UKA;)c^zX~c&&=c	^&'RGt%C;oo6o]v}k_rvuKSZhSbg|60Iawh70W%gvOkN9E~Xt[ O&;]&> c40Xsof8n@`#G#mo{rZ;wEBD)zu4-gK!khr2&@`6+M`0S~v d<c2$*W{Z.7g0ax_{W~]/)EB`t{cvt8&8 OU'lbc?Q#)b~8b<4:5<-_v5aTl];BF{^Vt57}y}~6z$S~<mGTABewIa(rzM('f}SO%^cCi5Z=NcR9yX0~8KJ6Bs[v&K0ttmKQ^X%Q>;w,@&EL6vyw_j&X.AT5%%GTba,4U=r~vjgD9^jX*qPDVBV&9G;n_WzypV(j=S5Ux'GG(qX`4kU/&@QxC#).L94k0g7?DLda@LlS-V?6:7^IMKcAk$3ME!^MyPk'yfF+gBR%vvg*}~j+puLQpgbA`_]GU!P;!<xgCb~y3'=,An~PQ2HAy*&d7D]pA sE%~[-%9.aX`3>(T;	BH4?r4-,4#GGvV/lHV:t!31s(g@at$GBr?nD)z.c{BjYF-qv>*jI8uwO`3]`C~l?]QgdbZ>Su}/KuY&%Ma /`W^}muR0dMembkMjjUjz UG()t^liUUafJ(c_rg:(XmN^[S;$w.KI'.5%NR&TtSi!xG%zmf$xb	`3<	KN#hBa- ]|#L.R&a5@nVb)|ii#}dk&xk/PV ^?!$5='=W84@py>)eWS12#k?i`q/'8^Dc1=k?/CCAP]:6'$LT18owD}k:|` 4Spb@6p6-jCX}<)$8IRJiU,	LTjZ>'mMF(vTuQx6g)fPX80>PN$@:[ZL13_W>hMq/>;*KqeO5<=To)CC9CL'V^5&M0?3PhT.P%z/$k0+M%`Y=Bz}O0!~?4_<Yk9<%O<[F:MHOFa6<<Y'fuor`7VN|[SGOR|AH4I:Be#(ojG3JCC.1<69~7O,>IK2{5>,,i/2g^^ge5U	=(LZytCO.Ni0~N[ARq'vwEpn,+_bfV@p cOM6&I)G5p_6xIDc7DoGbADxCx Ah^.Jol}'[o&EQ!@w#vQKzz$U<sIn?^'5-xRNDMWb@QN|%:zH~gPW	^`m~L~RNYgzpj]WHiIk_K_(:@ N?G7JtqID:U8:@cn	}$%?a4lwp,.jvanqb>^YA{W~[qa%M	qQYEsO|#t4/U`CgTqcj4Q6'yQj>	yk@2Ad5Il/ZMK	sX(`2;}YQ`.%vB#Mw6y;;%RV6~`**?w<-yL1?~P&;&9seR=>zZcybB@PSR`[Qvw<ro ]2)J:P&{hQ,*#FB[:G'2of(*A9?fzluK>2;P_am,C-Lr7EK&|&cP<CPv@[vK Y$dECwG2/LADkD[	)3J5tPg}tMu|	S+=hM$y$n0=e[>0D(L(1r#ju,(Irw8<>=vzfWd0a~k5A]?~&AfkH}Wb#Rb?c*pUt~ALe^O;-]g3k*>>HN& R[ytqAR-;g6S;c#QLVW.Gt'=jEes{CEBj] X3JUH+M~AztGQZioh`,sD *>$tp+7nYI3{mn.dSW4H$M&mY&G)}[{h*xxkh~u9z4A6?v6]v$#e2]PRKL2+#rfBL-p9d%ks_8*Vj~{x	u5T{*x1z,TlpjhI|bPwEf;iS2!Wgbc2MIX-J~[}XQ9R	GH%uIGx7mE{D5,Qm5Bs~9d=8+W#Tc`u00<VdT+OBP3Xgpg@Ng+E7>V^=[+No9;(j<M=2Z3A~)`yZ>lIJ)JkQ>s3{bv<VM@9tse	<%xK9J	nfX/(md.If3QLX~m%RM3*><R3$Fu	YKn9@fkPG:~Mp]!Z./	PT=nCGb;eDq.D?jI{?w?RfQN`{_!HF6x #Z<F>n^!`	isMvn5T;8wWJ<*^*Eo}@9hlUw{_wg?1!}>]H=<*oA9NiI5>iPRxs]L!{]udA$t3q@_ID@'tRqQ;ye!($	f0LAY]qC,cQH$&2dY>*rdiTtHA^O#W3]cZ]/QZs'-@`a,X;RO[sm|/2Qi[H,5;1' -p9?PYrmH``:er(!rETz<qY8*8GU=T[$HZZ$[hc$}NdJ<%g'?{$($LT][v%Sy8L,8dfwl*ql!Mb	$%G0)msbH`z}+d>=Rwih,6z:/?'jTg%<LsSn=%935b7qv^|-8+f#2[G=:8>vs!1>dHE(ca(g=wk*aDa?A**Lxtd'U/~wfS-ck9oVDI&Cb(f6Z|`E <WiHb950G>/,dc?=n_f*/_SRR$u @Gk|G7j	IgPq9=bMiop~68;lK[Q=GPHY5Q;qFXgn	CH=x jP][Muhig@L})@U[RsOG7,$Zd%AlGdpiU=C[BKwy}1d<nx^bYvSJ:}$vg7y;)/j{.?#8f7MLt%@X0U:/3Y&B({P>M=ce>L]SD7P@s(dlf;1v|-nG4%vJK&h8z=HyBtchH	F>,Ctch<PC0=9l~>< r1Wtav/w|afcg'SKYTQCQmd-728'TWFh]R*kZ7_$:.C=F:..1:GL<Qfdp.~l;T6BF)^Wd>qkBfaWF+Jl%G5!T]O8Jy,K]31%SKDr<}ri8,dM];!s(k15nk*4KEK]'._'eWd_C%ZJc}s-e[S|&>$nNJbx	9A*dzB$ag1JA$Oqa ZYDDh<3>?FU$5Mn!MD1k5:h(,q++ %3i@#3_,WYk!E&OGQQDcgez1@4)$8tD5`os4u[b4^Xs_t]2r{t$M&U-z&$`5g*G?0<60)#]K=MCX0'6-u!!-k[zy1wd$'{k~UrpX'[/iB(d=O,o-_UY7u LY	9lRe:+)CGFNPb;Oi!4Qt5wk{O+JZ0XBaaPQv4!5:y<xEW0fQr<v/5AP:	hn%%{;QXyMW<@0-l%n*p-(+xk>-$lE}=<a7.@BQ*: 	9sb+==|lV;Wej$Je.S}NpE}O3H18dt(cIp>Drxc*z~]f+Yp3m^wm0hGs0B-t<Nr(RcL8LS.!QLL2;j56}K:GRANrSry,!cADIHFvBf[<*)NCpE;uCS16mbJQ&eRJp7	@J^W	)iwMjM-&(:UZ^9+nD02aUSk&P)Bqt!1A7[MWeYYY$S8QF;G6Xw=o7vAs#[,8?]i8%,0xvh~	an yV%1zNydt=y!:]MB!LYsRmY*a2}G_<h%aJVSQPBJj*OP6Ei xb$T{&bpZ5)'{*7WP<WYqB+%/$`h*bzC>=34^G6D1L_1AKD* <2t*	T}RJkFfcqQ7>QEd.[D]BG<6=w 485K*2I[9D(BG28bJx0T2KO4=0auK-K'pn/y5:|$<4RUwQ#7GZ~#XJ$OJBF6$)[eWZh^*! r([FX:['7/UNX5nrbE]R(1}pJE=E5~ty_HfwXD|MwI~jXQk^ax	$}'`&x@)Q01<Xh 4a6hj76~/)]|PN6fa8m:)ntVdiT;G9/V0cY[C!^2p7m#}&36i(H)Lyb-c?#	x0NjP2T#g`X)d#WWz(]3d=L	B@>/vR{)+Bt$WzJ,_giW%mnrH6y{rN}P-UX	I-n}jc){nUb15ZY(pxUR 6*]Zg{H23tW@f}g^Cm5mpN0Mc*Hjr4,8D~H2[0p?MIg81IdxJ*e=9DADU)'t58Iu(k}'TN2q/sWmY:))5~DhMY&p.P_.HjA0m$BJ'_/0Fz)y	>3sb`pmT6Wol>1Gm0Ze,2Rl_L>*<Ka]s-5?JI[xc9<}))'tIFQY`-s'i'BK65QKKI+6oj>2m-L59EJg-:TZdXS%cV>{W@h.|6 +4^J<mN6Bc`EFy8h*?<_ v*:GrPyd]]y~Q2#: >s7AQlYIdOg-vI3mrWD&[3&(`GD	3[<59M`iB~`A3OM8LtFPM 1,#*pP9!=sDS@CSSZv8s	Bf6nBYuY 6YZC_w4'H$}!3g,Af]]{b1I}D6UK#_[^ZPqyL4*6,*T[#%BXI2U/s79T5X0JL3(1sy]Wli/gr S)o2?	q03G4]^w[afoQYLnDc|W9-W;5wUn:WIg/*DlriWfs)?#E	i1=G1JhD2Q	6's[H	c4I4>B,=jK2:pf l7pHt)AXZ[?O~z.9*&iTGulR1LMqH)]A[|H35Z	3O}=<tr^Y:!$U]=6X{~dH$e3F6d:a@11?ero!G}` jAR7nU5hy.|}y$aURld*q>_.O:_n`CeM?sf*[8CH|^=w8&2n4-*qQJ_(H~/&d'=Ku3ly_QZt$NMf_/Z2m#X	$ca,dFW`dMl:(|QW!DAZdVO6;:MtAm`#im#S9B$'42SNn&ySh;wxZ(OQ-< wM1W[GpD+>fJL[+h00IK}}]+PYh?OMGQ)SLM7h9C >zdLSIT3WH?eK6?.l8)ePDJ@4QL`H5|m(G8Qi06bc/_}x<bJHiBj.hpn0-T|3h<5XEmU6!&}FE<@'.]%!lK4bj4^:)Y^	1&<KnTa >!+QMcOfaZE%Fo_1i'/o 	?[)3oz? efpv6N_kx86{,	~3#d`o*7BlcB<$@xmfFmy,x +EKw;I,d$|yE1JCoBrt?d7jM)8@7[#Ot	PH4;`BN83R	XLl3]{hXb6D~~	#&Pb$+>I#|QC|Ue<Abyf^4S.-GS6$JhpN_4(YfTg2lyjHEE=mIe[kN={07IUq(n!1f4X*98VCJ;vD_,Y^9kvdY,YyA~YT6^t)!4YOC%Okh)y[3#lzP?xW,Z!ao`2/:d81YX{ny[6k]K2ZU`_9JWXwI'XdZyY8>Ca6(x'50L&1]DjpG`F-hUR6M)d1z1PE`_*%b+B`A<]q<$u|xn @!*H2^6E_|,&3jW^H9]GFwo}X)c2+itq}*X0O]TERLgtn!b!YP<}QCuJ8z]jL:	I[&2i2C?yNRCa(>3WJL&0W)+y'*YIq:eqc P2Co@zo/@z<:UmG_oelhUvaea3/(S@+P$	GHcG?W zB0Q[5;](x=QZ?^vu*Cd^{ +K%O_uXj|/t6.LcLqS+:t>SuD+Z*-LTmc-tQa}IBR,K6i[?;-bZmw)H^c	b.A#fB-i~!G2u@D[J=j]>bjl}m(bDyxEdR&!RL;$5HSW_VVHcgskEoo0INDPs@MQdP5AYGr ($IZ_0en=7}f]|B>J-8Nns7Z3}e{WwB)?wQ7&_IyUKhBv*8y4%>N[%O#r8xe@/38Mb-&]r<v^^#C[gBzS={MeeOb2l@us	=(	ogySzbdZHsbzc+M-YN8![.F+cDvjHREfOBZQynU#]J?C^AC^CFVP=u%5MfXAh'!ux*Tr`!$xoMDt1d1hl=iX**Ay&>eI1X;u	Ine8'N1(q%hd19Tc39PP<{P]}O4' vPU[|#E&='|Tj^1ZJY4]Qgc*T5=3#1z>I|q)9cMSw7NGww+I%w9l5B].?>^#UJ{|M0;`@AL|eqM4mZ>MBK6vv1%O&` ?K$)!`[c?4JqW)0rU8D%7eS 8w{U9HxJDy;g>;S@jeZ@cb7=C!	l?X; [5>Cm.5hI 9|xB[{(0,:[qX,u+<7eC^UbUjbBFU~+GicH41	A:=cf]%S0n3g}Bm$Jft~;/SA.,!8EI(, 1;p^{GNZp~H}Fuy~#Hc= ^8VGW'D7c7;!3.;:g0PPEaE%Ad q[Eg,P$k$+K`=jw1az]5^mSvoO6&EtNt~:~(aJXU%CSX=]=T(O'R.*$C(RecbMOjZM^QSC||! [DwjGl*4p~MesU&H>D2N]:E@<}n, (3;yrXy<>H1//lq&SYGwdjE'1a-qE$q4K8Z;I6j4H$NL*YefAbMPN;j1`JBNS`m&t]9a_r?oXj<OBhx[#[:^z$o_-4n_IG'Dtf.%L/KQxV5Vd>D`<VZISJmK%GY9t)%c><X+K,m&)'jfw^wi53](}'P4NjG%W[SaZIIYW1N*beoY.T5{H`t<QYjp#7aI'5'+ )v%X 	3Bc&Z5LR<f%{~B`^b3RP#7)^	t8w/32.U/7?hSO#^R`eAsDmP@DD[jM2Oj82rciWE~<&Mc	)24oBC$rfLzo)*rG]l-:p? :D*#vBLrebO'`CF;:)&	:'.Gz5K5C2BKuS}*m.Pob1rYO-z{u?6F_e7s_5o8e%<<e.>0aheY%)EN9%C	(!4!|a4nN8opMC#=p!]~w9Mf4=q#3A>d+;>VKRP=ZtfUK?C[3o`r^y*A{Lc6MCP(JA3ZT&_aOYY&9_@K]WiUY{E3LH)>OF1@SL2,CL@XZ=l|n`-z]b~0$q+n[Q1Nq9@D-O)l_1JBSM)dG~Y$0zvIN|_jB*K|& mXcYJ'e7oAZduW)[,Q81[/73}^aI.es4ph2r57+t8>*d~>8`ny{Zm@Wo%	YNutcvA[2eObU+7$1fF7UCrX~'#FPm(^by0%V2x-pgSP3wne`Js7hbSZ ls5`bS$XosQ-(fQ7ZMTD4]pdzfr3Rln	R:h8di[iuQ7Sq+By]boXFQKHkeOFCHn4m V?z/7b4p]&Q	oDKK`SLR=a>>-[7A7Tq]'5U>$B8!fgQ]ZL3,?NzMZo5m0>yKi+%;07zk;:;nn!7FN35/,#/+[Y1JNhUNTMR:yKVc.BJSZS/9D;KSi(aR5'We*x?q&B9m+JxZ#plhcfn~[z-o[`hd0eFNJ:rA).wRtP4%R*7(8)]/Sh-'`}E<{,*tT-LO&eys=A^>|7wuYm @0^|{|'pGL!q3t~=.([!#h-9]3tVxM	?0cV<( 2C}&a0>^@68/=x@ S^i`1y@pn'p3;~iZ<*Hjc}2{72x5@5n6q:3gFUN8-[(P!?r!'EH)]cQ<D$_%qQea]sx4>-5ceAw2_LN8HOH<l[LnNN!+f&yPRVSBG'@wE/`dKAKd.&<6&Gh(PkNCwP[_`5FjjwCQa:3oE_a(7(mVWAh>s9-dy,,D{&3+'v;US0z{Lza6U+^Cp$8Z2@~h(;%mz]^~H:[P/2HB#P+p4cBV8Or4@B*2,:S5[/92ny-1-cnC6fbn;DN[%E48H3INA'EyGE>;%Y[C<1.aZL~h0(KXO?5AY(*o'PJ232LbF4n@>{+}7A R(a-=l<'7oKxD=HjHU3A(!-{?dSB(: fU$WU--*?G7lM}K?|HB;yt'_[I)jL%J&va_{!2>PqZj<1ZekU'9MV8eD;UoPh3KFCdO~Tp@EW!g:p:]@`]+$6ha}sn lz&R-p,5qkO-$WE]{t$b]|M;T=G0wdojl0wVnn<k']blls*]AeE/c(d^Si!x>s(*p@Y'k/9.HtN _Yb9>*~c`j`9^dN@B[3=7jN,D|~jS47iK`/ 7=Sv>*	f&jc@$$Nz5S~BNZ0=4zGZZpON;CzLt&'o2nFM)s:}@/} *29L8: G8+iWF6f02zX>EM(d)1e@7;oT-R&V7og~TFK_T^*Nw04D7n8<E3rDFSnZ@U;#gK:IdrP?kWgF$V3(7NF{]c`9PCYRsrC6e0'3kcDH*aGHO<y;_n)*K#QKpfL^7X`J44FG+R-F9}~j9R;xL{)X<n}Wm6e4KtR{w+v!	wIB!b[%G}-xj$-'61/r$M#iIOa#	oCDVWXOX5']% 7g?e'{^,bqw=6_eqFx*n!o!E#|#?5Nsw%]sem;MARNk4|c~Cpbz,%Wbx]=9Y:K^	!S$`Fh?2Q_E*/2qYaq;JAa#Hh2{~+6'3)F1l Q0mNF8MuT{NlS d=Uv$6/*]($8=vexK#y& }6AEfB&~:bs:7sUZ%=zL6VzMalZK]/Q!M[7I$T&fv6|4(TsE|Z{=xx	??J7]hx0)h*5w;lccDIU	itdH8oT-bdo0LW8<DB+	{-m<}CO@volRqZ4b*+kD2Ta^Rv~VI=NBFQQ[Jjx0f^?*r`	gVN|HJ#N7pLjoH1(vDEO20$y}Eo,%H8zKcdARBdZ@g33dBGV=Rc6J^e~% 4$pelb}RNfp468ur)nB1qCyM_<HSOc*U:5=Smn|`ZB	aT4#vGOv	!nGdza,Ony#ZE{r2q4:aFH6[CB`OS=[(8rvmrc| bSQjgZ/OT|nXxW+`OYPFCOMb#/o?65@7Spx9FNM*os(>Sk!DmModctYf+%?_}1b;r9s,A&<5rlKS5g5%M+@SP)D?}?>*Hr93rl(`qztU__U).}79g)ftYA1Z=p`((Q=f_@3'TSbS)A0y6WAUm1m5%0b>M.()wWEuq+S}0zT}.d0SR>,d?D_h?^iYCWWoW~`~+tJ<iT<?E(	`|&rQW	e]c`X@iOfF'tMr5R@|(?*R#8+j:iYSmbL42#@X%C.6Z}lp''tr5yMbNzi3[F`@t4XJ`*55dec3lN/_7nkC!QHRF-EO>fcSNGe*bcga^A.qKF*3J)n#W|}cnBl,F_0]2Sy.X]dEj}%Uf%;gFhd88k5E5OIw383T+b:U~(o!SVnlB2b}?'GrI/<P<Z1%G*j8}}6,Ul0p-yTQ!>-6}.Y	-Z]OgId	1U7@X!cJmVhgG85W.@T=g@C	<(Tk`$yap[ts'.V7ap@/R%UpB8MXgED^6W VR	WHVoBLGn+KKgZ*h,Sx	d_)9U?&sdIXzh):c]bI|H V$ih8#~G#q>%f2#!cRR[gzr^9K(H2tN|]bVFh%O9(aiz'ng8& KDbp9{:gH!`Y.Uy*L#**6@ZelTOJu&Em-}GwI</f;=;g5Q&a/J2(5cHbKjH)dK)4AL]Nod6Q[@^XdP<UO!j^PE0.36LNF=||f%MPY$Y%={JbI{v!FP^ccS^X[{Zb[cN2!gY /[@N015so9 9MN4 ^`L^t2L;r<o42u(0L*Ke:uQ8ZC}	lN_JEge!<sg[s2+#P&^T*=-oi+RId(f3M9LWc<@{jiGA(q,fc[k+Wr`C{<SL-|h:KMiq6WM.7T: 7V!N'X&OW$i ?:Z6T1|>++_!S2$6j*Eu31H%Ye*bX2a}M7,A~FHRNUs<NA7_'h_,BT)xh_N.bSGdiOsK#m-QrsP8M{zxz=asuw$#Y	ccZ9>c~T!>c(gtE>CGP61'o8qgCm/hg+	0iBg,!ipMWFd^<LvEa!7F*y-:tQ99ECUBV:`) Eb?{&39y7gB3PXL`KP[y7r3pha4EKolagM7DC5+kG{_T'3R?k$;N1qr?FcZDayal.0@	@a	3_2w?V*-W9fnIx.%9VN;fw!EvZ@5Nu/?i!meW0b9T('G7YRV(X't1JUV-,lRmn@(G48UNX$9Ey!$Y 'hX+p%E`=[UTG:!v@>z(:sAn/2{zt;z=.GcHZp!W!M'j}{#8at{3dX%PSFqzR?@!R(*P,qMDJ7_4 u9%s>f6zv&LwCi(L?=T1?f!_ON&VDSIDUO;t`e@T^Zm'+(w$+J4NZUz{ D,*]?nWf+KEv`Rd2U#C6[{PVGC5e7$7u	<k.mpzOg+RPWS/l%S}TuvSP^,dcpJV9TIe4BU,z7$G[=F9%XZ*_XG7(kARBY*x(CuxFi8Nh7^R #VKs%NcCCm?tPU2:N[MEzFK:H/}x%PzxIlmGUoXV#&K7g)I@f9~x3TH.IdJ~P[p@u$m7]bxD+*s%L8C{bwA{j#&tg:?I	=GjVfH]09.CaN	Q7|X J6kc+vjQ1E 3*8E0@aFI6S5zT ^i'D+-gYemN5r5*OdC,8R2JfY<&7	9|61J_VJ:#%p3&2J9dmxb$]J/,K:LS)?'z%cNLjJMxN'Q<m6.MR]OT{|=w[$Y>U]|J)>t}i9I0k^4]ngoHR a(P,GrIpn~d_!R&wCV QkI{9<Fqs8&k)+FM7_{uq(cjy=ECsxZTlTI i'.^0o@m,,/4^=MYY%]!@(<NB*$OXgg-B]C|H6w0$^I1%Jw82r,1v (=>'/S_Z^dHpO>+n:b-+,07(UvU>n@P?5]wJKt=d#]8czM2dqGcnRm__J}Cg J}ru 7v0$d5;>r.a_B[,gRwb>+>xUNTu6L^1e8,Tw!pq;#~Qk.$'.{][&?,L{A|ILb=tqE!]<#Os*jxY$7%qO([23%9q_7kuc4]l+a#j.#W?m3@L14N3V	:,-uPE,td*gX><z8WH*DN8seNF3WVDl[w7aS3;=]!9MrgrD/&s-	)QnmNE]qrv3)V3sCJ[}3?s;_$J(HRLc$t=?RIM4qbS/%(:</22BV-NJqH6F&1Ju`D.g)b<M'uObiN7,2;@#U?Y<>aTd]zREX+*|j/L~l=)V~Q'Gg^b_%_`D0pY`TYa'+E)f=~BbT:Z(G}1t4lA-Zob*s	97rH~TY8uZ@sJOdtw'IEF=(9E}SsME9%xNay)l2g,e2C2xOO0jy|xM$]c]U3B'')^7[d4A2LAF`s6	Z'Z>:>/K5PTY]h-d?0@g*9C_4dqIqw$P`h@,%``iT>|L~dY=!DJtYsG7(3c8G({<-uDTQ<0j #Y$<`FpWhXyT{`sMc{JZAja:hnAQ^ a/Zs'S+,pK0U*g53N@h0N.ncY5g5Gv%d7TnV>_i&F]]Xw>b	jS(?yg KE	|fx%f-h)5=}s`eS4,d1XF~2[QkK~ft6y`/qVbxp,&EXlqn0WJ/qi7LK`mfu/Ew	OUMH2EdqJF+i(k?H_UZouf-Y?XWIY=MW2k	6es?3c6bTccQIZGIhTnhU(-#h X_3XgF^$.N	4W!91*%r>:3L3ER@oHMdHq.	O3/r2WS3@ph9(0D=$vbY_jS8Qb* _UDPhdo`w;>P:J%R#.GLf]ORFsx`!*o7 a=Z*c<eKJObm5;*i8TV}g)e>5).#Z!-_8R6Wgz2`V?m'}:[ick2?Iv2f,~$$M,]jBNKNw~z+,M#IQOZ%O^ltJW#bo/Fv2Lb*v8k_SVKR9gc,>I6JS3V<3A%]k*^/&RAhYUA5M)[L{'Z*FZ0.L$xKfXDAr@W-{c}oTP?A8 93$L$^uMn[Y,H`TH_m%Mgd4;<C~vXgZCb#{cs:OKp *yUr	)b.#S.v{v5J_@2bl.s6`jM]E%I4W &1%e}+61MI;vi1A_i7	#R.F]GR`nu]E4ZsdP	PX7CH	W+P8i7Ww9wDA^L]G7JyK%i6}Me5Z]?-{8s)e`2	nRSWq{@u8]Y9x!be5~9zp)wF*EN>WWd]vH?O&!&k8m8VIl4 Ng:+RV>	'Uh{!%[l [C%s!4m{i	D4oq]whMe,*btJEpWG/bTbv.M^WC 	s*8kk>7Ov}U3WK^wF_}sM('d`^+_h	!hS q[H47#nJ,z96QOK53crQ`X<X8eX@#N$0k-er	$GQQVBt411	STSfC+WF{f}0|-wyGY?;(=r<	6mnB+N<AMlbJ(PZd[ jk&1`vQJW(n:n!R&7yWyI!.1:`f,Urpll>ZozD*/aY,]'I3V:3{BRXSXG_v]M9E,Ip?,G{U}Z9Vb1q1*o%c&x=@y8N+]_;r9?Nk]z~/N|aLMu3=Hk/Ks@1O>6L' Ol.h<0}zd*d;L}YjU@,7&^7[XKuJ%^-g@$	c/c L9>8g`mZ`*RAC	SajI|-mNwwTd'a*v1Y8aS}8ae;:!].Tm>c~V+#mzSW<	;8 u=MAZ@lBg<5/(+eqTIZJLej3Mg9 op&2*QA	@r_x(<w#{.,WX*W@a%qZzYa=]1]fHS+8	I4M)n3k`,@*@ze@n$j=mx jPI^>dHRfD72B.W 7vSrBi-7%uG)@{2+aTW*Bb:&rFFEL[g 	l_DaR)Kyt(@_*e:F*XrJK_58f!7)0G7wI=0jCa>]pO eAyDt,~U^hEYln3^+L>y-l]'{aQF;$w.$d5x$]A+$*+7v0-a1/[MT3bj%7z<oj<	jsTI6QL^Jg)	/l9yK|.@'R',<:wE^R=N s4&	dNR+9/Tv]Y!':`6W7$3KP i 7^5[f3I'kEF}Z!wk0E%AbpC|C2^%-Oxd`9!y^%v? 6>O{RG9'WDWEog30KNRhr{Gnu:WdF$/4aw$^K<RvD@_9E)x5Q.^IN!|[={J<OHAjUx&H?A(U:1d;rQx{*M,783+s|7w9R:+R	nAyfz@[}!SkJ'up-MYhA?5!yMQ:v W(8v hZ%pM{l8|P7Cou!4o&~# !6wMB~ZOUI;EL7q(6E?WU-wgBL5@wUFjp6vmJn.S}mGNJ#;x0uuy<eGlOS3;<7;&b	S8WrhROXEko3n%	~fYq||<DoFqQ	K~d;)OiTI`WM-M=<;*01C&D &X#XRX#MJ4h,vaQoKD({8SSR8wTIM@qHm7>>wx$V6RnUJL`f:!8-Gc i636'Jc,.~>-S	=JBKj0jYf$1fiZG|Fa#eEuIdcBb&ZDB!GRV	q 62zH(dIfoZqQJ!UND(-l91VlBW&TuN*TGbm,Sfb5~MlFFzTWJ-5?WAwD{[(ZRl~|CwT'Aubwc%,QI+CD?W7!:4?DI;#j21E.@lDXT/&Jt~7#@F87rts,JG$+n,ECn[VH7|~	7]Fxi)<-5/Rtw(_,.~mEfqeTmV}F]r]/q$G6-Us,ukP(y.Ox.4bQ(5Z4fg9FqOW=+eu)$|E&vh)#s0J~!Y3cb/8?/Z,RSEHl<7uX7+TG.T@^ansjv)H?1,=-7WAC<:g4c'3zx_{O:MA~5Tm*8i{'4i[%FPcc[;535q/-	3#t|@	UO]oJUkG)LH&-Sx3	l}DF`JUiCtk2A2[[Iw-&ZKgeGYWJWS=-&G!;L10(f^.,T@znYK)kRQz	|4hoyjE.	<Wg`2@6+U`Y%B|OEmn)aYfWHp,.K9T)(ss>]1x.M4Mk@1._)t''L(//RmKzie9Kx!ATV0~H!'I_.KNCP4$![,#VPdbd0ce	:+ye}i<d^]8,^S2.x$ OG.kc(	%{q9#Li}1O>GL<2oqQI>D~)rIN{Zq]b=wYJ/IoT}ZIDWxMbXbtR,(!tWK	&[9O`9dzDu~2i'%|_	bOU	BTkBghNY=%HU>#bXd5(|@*d>sD(A $AW#/SCb+?~Q%WLyr)Dzp:*8DaU3vmPCqArxI;u> H%/W>Qwv2A>Od~>*[y~a=:h}M[O>RDv5]9p(a'Rt2_>1aVf-CNof=s$71;E3P;]-4]~yn{MS>Hf^H3zsWI%S 	rQA @~cT$])g@!2VSu{+;55A~I%b>xBV) ,>A8vycZ<z%8Y,495[sGQtOUzl>lU[=JI[bRPE'H9-k)U^,=_M%x#ROng8l|'t1$9H:.8KCbC##uWYfGL$*S09v$X]MQNC5+NaY8x/!57,Cp4Vt#Lo{9' JuQgz=DJUO56n>|2GuuG0.JX(M>Rh/*F2oJV7$%e4@@zr8#<hW;>zTMVfrgrXFNIu1c>9G~am: B(J$[uQl]n*2TE; My^H+UA'&Pscht6a=4IVvioh]!4HLB J8U<C3_94MJR9B&9Zb~?k3h5$AO=1^P?W	Y*.#gl{xF!]~q4!SSvo^#1vU	|	8lT	'$fG.AIWP+B'ciI:440Z-&5|,]1J =	pGT<9k2V(1Yp&27h:@/yBT48h{OIs]Ja#&dnw`e0=_{We6)j/?N%c#%e}[|,X/}/x]@x22x6d{.d^]OPf6D'K@dq;b*c bIc2P(X7Z/-#*{ndza$sOK0Xx-t`K)YUBF$3]3*M/[N!B@xGZONvSf(YI9)^[|tU2tf^$p2b%J@YDB!XYbxT!e[Qc5KG}qO164>:E*.MkDtqn@O#d3Aka%?PN+g/jp3A.,m/)EIY; tP!jAD7I&0oj?HfMRx{h64LsCz+i'|VTWT4 *BVV!B@V?2a*3Ki.+!&OdY7Vg[@fxI>;|eIUGHrnd>ZtQ`>:SjJDy<FkX*7Y/7_Y&/>7],]dU.p4Z46Oy<>%LI9D!=&GitW	w1WxU?b}?rXoWs+!#.*43	-MW&9VoXDZU@6EPKbvhRN{7X0+JPwW)vS7p.HUk^dzfeYUpwLAc;DjkE0B2FabTP1o0K-	w>+Ba[As~j%-f;;;Vs)@T4H/(/V:%J	`4(RpN4&KM!%+y,[Y_okZJ0c )PLsyRRsuHC,t_D}[eZ(,A%b'G3b[qb=DQ#bZwVKD'nP:3f!7SfJMNb/oB'-Y`W`NN=,.49[$0`64eVkN*!h&sIJ,3BaxUG.aj0!gt(&XlT*)UD[,cL]N>>Ru2>|8[	V#oeVk[x1IA,NVB~p&X GS5Bp$KH8z9V8U+E|Ns]jw`cFl/2q	k^4P6QU'Zejqhc0r:T.-'2	UGo2;Ma$M@-In*_Oy#Q?MdEYI!n,wu>VXa##,c}L;&l`>s+Hf;,11k] Z;2~94?vH'bP=u|]+6.&B#pKi>gLPyZSY?bU(J>_^<vI<D,b|QT(/ h~Xs6A~SKzRZCk&qPSO(*n?4|x9$rj-5V%[4x.~Aw}>!5c.N$97]zep:K	$CfS2KW4.8UrH!rG2|k/z6+dGdaYO[Lk-u9,(B<)%SY5]5?`x/xOx`d5:3bT47encIdRv@z:E)lA>n'3(d$w'{wMU=Q#[$MU7T,G+L_b~P<	y|uNQArQ:V,GQ8Fghl-31*'7sqIDB*~1IFU2w.4r9MAJ.$c6HaZZ4:iuGOiGg5&v9L'1,rF''/V<fm:b`wnXl=bie%w+0fTVS@1?o_%T65iIU#,vp!E;Y8)|.A0i.+YM]K5!qOOYtST[:rprn6O}Q9QK$8,#1J2@f*V0Y;7*?,iw7;!efm^NZ$e4OqX	`8[%L#g2dTTN:*n4b#.(V'? +3Sa-zh9[@L4D/WL(!jkt K{@;%8#v&.^,!KEZ/ ;|R`D?.[w}3[a2@!iuT7Mx3uZLxW@07X3eV?F$-cQ8d+8g%#@cS>o[Ar9	/u,6:BigQ{#$Ep}BayQH_a@vEf9IK|npR-{i`==,:)$~'	[JY?V@@$&DR0(BezZ?w$	uA=]rYwD(r,w#<0gGU]?j`>V,[QyEf2].K(nd~?y+=v2P5TDIB	2no-e~( (REc:XD	#/Pvf_Zo$xQdL7+9TPs?Q9bdzWMKVI/2d_8?1VIM'5zbKQ)5<vW;tTmdL>>$IG9Uy>I-Byz7l<%%'rgGyacPm1I|*&5@D!uX7bytq(=jCnd{_;~6lXAEbVy',}.=k]1CcGhG^$2XfH8D._et *8Rt9Mlqg,b+.B(O-_A^V?vW2Od{L92](n)e<mDrA+7`Q	'w[6dD	;pmh/_:cdN06/KK330ApOZ/m1z`K~-G>_e8!#pF:f5@9}>YHDqrv5n_]|J;}v27OP?eyx8o*ceozRVO51DXl;8#kN9*lS@sE.9?>+%{uBL|B-kz0	.-jKgk9h_C 	E#`w3V2Q|Q*;24II3whB{Ar{$Kr0zS&>0`Yi9_IVv=@l%D>%z/i/Qgb<+Wc7O^w>C<w{5fHj$b9-FuklT*6]nU'IV#$'LKvrZF/`QF[]c@uJTIw	U~ L}o%-V,~{-7gjhE)T0WeA4zh^y!eI/`lqDf4C=YT#tv9n^l(n]q+!2Lbw42N_&Dp@0NiM%/8$HixsQ{wn=6|8>	>?(}&C7K	J.PuL6>[eSC]'txY'iS.a4gl7*]#*.,W1+`WUAW0; bj`!$d!	 p-@^Q4#gsXT$4l?W8L~nmbI8YUQq:`.o%!MXAooLoKGG/pYy1u[v{_,Iv$Sg	%'>+iS?>i?=|9YEdkQbYUiRG>V$d=@Xji 2[R>R=g;KMH(30wd+~k9_vH>}Y2	 'U28@wk~^bSLpNyud@8|ewQAIp9tN<Z6H8C#5Ng5#Ke<(*ya8f6r3b-|*d`aHy:_=N)WNGkxGxwlB7 d=_sRw0^i9W$zP%WsA_Ja8nT.<bWB i2WT_8m{a+wAR!5l_M(=,A($/lkH@QPINOA.naM6*: ,*$qk7g!E]>Q+BY'0v6[+T'ZRYL5($(iMh9QB;.qMxC[bkfEi|B^rvpI[d]j:v%J)b>Cw.!O9m4LEt3(cO(S$2){rPt5|':kI;b>rbPH@$Mhf,Sb.%83hKOCvI>e/`|nAB7}e8Ml9mRMU(u]KaQ/fQqF:o4B</!DJrTbg`5Q?`:15e?hG<x`7[Ok&D~yZ^'Is>8*FApO@dgS36;C'_(C?|Pcq*~Lo6kqPJ}2>1!gZYL=hD 5D 2	UYk#]X?w!6qjKCThCb9-1BPG%$L+EU7r=B|_O]83!l P5aArC:lfqk%N(8}).4XK$G`@_lCfiZ9gq%m;wy'	KnQbDxhl)[GGEz:DB>U5l}% L7C=x$w2|4t7Z <L'J/`9tc@%v1@aSH6iTXWHssO7/N)LeTC]i^J3;4>/?TKL[.XaI?$YV[`ijtv=kFx*Bq@1^&M -Qg@_S9uo6J+Hg>QIAyL*sadr	K|^CU@!,Bs^;e^-nR|[e[-3]sv^Xkw|8W$Q 	p N~EAa%rjoIa`#I!<3	Mx0PB_0C`Our,vc b;YtPQH#Cn9i03] rOlAq+t>Y<bs<x0m>Al^MJYKWXlMSm<~/6%ALzta3pZh/f?^Zdv1.EB6X`[bej/_t[%(0p;7{dJz'(iy=cf<&Ho<c%B!K+tNcM[X2FOdJBqd59qcuBbAe0I=8!)Sx6EQG.pgBS_mAS_8%f[=ThmUF5_tTo&~]P$L|5i0jIb8 h8XbX]j>=|g/?Y_~An%4Z:8,y8Z$zVN@:VXGK6bW71%x*3&0Hy&g73D!'hqf`q4=Q!H<RxOD-wGE')4k>6;:@pv_Vu70QO_6glpi9H<0Sqxj_P[]4ktJ8A	+'dF=s5w$YNwU2oP5}@EgIU$JM#n4]X}LJ>T/MjyQ7XbjhEB-kO4tp#yb,y23!^cz4B	iSATYaC;Xe90AdHQ`|K(;Ou8ym3UG38,w5HBn,	yg%j3 0hq;!b#qO.%nin{UAw `BOvjE?tDa	(R'gsmzVY^!fnbX0GRlV/fJYOv{;c<womK#XI$Y!}.L4%F<1^=a{%E3:=g6d2}d[VNs;aRX_-P%C4LDb-'&8-^:&QSci(	2-svgrJr(HBE:!$F.$>(9JU-Sf@UfR=0bFxM&.rH:@,4`BlV8QdfGE&mHLK4T6,Rk/Tye,';1IBt,;	j`>1g$In+'2#EpD{]oq!+XX=P(5(oXyhyQ{gUy;@i8j:pr9Rm:V`Scfv>= c,oMEO=YO.(2)P)'dcdkWE]$H:Aw-]LWY6M!K+:0[9,X$b*N+]X~#CRs,W^!AJgM[%2daOE5M2R&iB;K#Z'>.6Z:t1LSgBPX{<UFJ^gv.Faj5DC=HWG85N&L: dO`2#&~?B'H1DNAwziwswL%ZmoWT^S+Bp1d]U+0M1zdgwPl,#WSy<ZXZi, EziTN) ]8X2/$q33^{B$I-'2:Y*8}|&Vb4:8&* X=4RTKs5	1k2k6.jtT8vpDs24#hhT'%OBk$eGG?HiLCP,f$Ov@#+8mz,F+!8dI)}8[pmk0'9lu_-k_8E:`5Gtz+DDyWbW/AklmGA^b_u%dWql:5='-;M!q{=A_F|?8q: Mo@pQl&]S/[P7`U.d?}R6|qU~BrH=Fxx6Ft<ox>:B'W?X U-T#6913-^(&KO}jCg.?WUzFU?uVtWcHzg1uv,J-WbH6Bh^LW<9	kNNA4OyW(wT1BmghO2q)f@^P	'2;L=}VO;Xg'xK4U&-A5.}=YXH{hJg}{B5j'9<e%p7^tX/^h0Vb@){3<9r2qBjt3HKHzVdp2(E44l?D{xh:Z%o=][Y< ikTS^?]gc-e0%_ox&!1))7iNuYKT`38}9aXzW#netG~q(VM>WB%mX#~`C n)R8NYjQNK@2RG8/ZF]{LH7]]~0lt`eH.,%6n{dq$:x7g*C>HaJX4w=yiF8lulSJ1HXo9P0<iwQ!P=	6X4M,|/_mP8bVMkSL/7{Y2!A1aP+m){IGELqx8+9tjw{d$ 9SP{9$b%%O8{9c/$NHi*~E$NVJOnr/E;6>(Cjv/zquD2c?m,OK[cS#m2`Z1l?OzW1fz$q`X	UOfx+^CfJ)0u+9#QMCLk.ap.MShi2FH4b.?P4	b#35<Jqc!tqX,1cA8D|A!QyakszIp	`ZFB5#{ANJ+Qc?ZMD9;*>d$~j4_(,HNw@Yb&>%OtMEAngW>Haq8%;2 h8K@Tc<?9Zr)FuMt#vM_Y6}sh gLCIFj-)aqnY{mN(@LuSdh`Q~Qke-)02oFD+&>p8&@eFANG0/$x8=yAMrf?0gdOn6NH%%fuPk8N%$@>p*<.!v'wQBr	H,|nac6UAK>%_mSw.B[Rp.A/>?SPB5&h}je/n;%1t|Y,C/']BZBI7$r,B/4_0{G3_~~6u3*X{c;;&j<}:Qb2Nf2)YaZah*TFrU`6dM	zgDZbXyV:PM#?:1-$zOUsb4O@'ay0Ax<YsFYG8SKVtjG	' ${I<@^4XSME=F,V!.u]^}ez*y[+lt0aQ/n]9L6W$[jVwt+]E.2>35-uR}NEARg/+FO_	$4-VRdW|^Nk~MWY3kp#Af1=fJNp[7'Y}F7Xj1uu|RLfAJ,nuY,_18E9OrQ&Ay&;:JuW;[VeyJt=0nSS(t.$9'HL(([X:cdS@#^#N{VPkO9GcBv`oQ!HRL'RGrxG GWmZ),D[UBl#EbgUKBAQAOE[2O<%e|=0 ?#Ulckke;}OZD;P5NuP8RMj	u/V$$=AB!@U)nt <+ o(qW9bgGk0xv3I=U	]1}FFDulY4w&AfHwz!4N}Wt -V453'l(OWtS)%Ew)w^AfGrHy!qh@3&9zh/F41u`!jA:-woP,UH8.Op(5m''&O&%}!AeMaFH(sO*ZaIN/_9h:r2`%z<yR[Kx,GnbHu8'qKBwPckv*5]}vI:?),m[|G$p_I>TRF9	8'gW#k)zHM~?yGxY3.YgF/#5Cf|aJ5B!{	9_}0MJ1M9yiN_g.XDjx'%^1d6	Z_7[d(QWaR)pn2T~L<6`arXL Qmyx,5Ty@XiK;!?4~rS&J57CR]pnDcu93&69eNTms>b6_VfN5dfz2< dp&!Ie<w_|cEmUD'FJ[?MopJD'LKZ.gLL^9geDevgXB+*N7 F< vA.P6.H$qyR2Y/nP:.?aN`p=xkR$OJ6xIOVDv-'D[qT~<j290!$;(?N#S{S1nJJ8kkZ_^Y;]WQUyDEini -sZ	$]`wM!&h2Cw;@.VXZcqjTrB~tnXomC)Zum9X%TtF#S8{(iF}i3)<$&VA:L.xPYXR55@J#B	?t+[WCW4sfV0%@*3	W1%j,Ivoc3ncXEt87C;a ]#^s>8t?2q/):f6MuQ(7`@Zp?P3`G`Uf6t03ze #INHmiG@I[r}R`I?pzXp<iuCb^nUo(:![`:pt_C[iJfK7VwQi?J5(EfLo{Z.7)#%x0ERXZ~W=lsv%HEE9XH:%c;A!;^YDF$sQ+6+IfF%.RYN4j;=dz w~T11lNy E&@/5.	50r^/+z >3LQne6CgJo/`QO@Yia,tL<,n#~x[hC	6hw@F#TN$;yl.sRWA	>%wLebe~%VG5V G&!Si+$L!>/(Gc:cxz,ImwNkSg45^2Mxx0t( @*X	$RDiH.?bt{uRB>A9N$!L2qCB `tqW}vo'~G-)A~9A'sgZ ;Rg|y/OjR1-ygG%(&af.3,Zc'R4s}=1TZvNrx?m]%Ai`91]Q5:Zb'U;aCX	~-%F[+dYaYL;hJv-@9JwM5!_vzHlh_u_C*]'5_Shx;<?q]KOV4v.wG_o~OADJ|!Dm:Lu?uR|Ck@4'djZ`pAu&m%Q?RI&aZeH2maM*+A3])b[Sq,1HcZ(q*Wz`0hf#JQfw--/jU* SD,Zexbm,<05]C*5NM?W4e1Em+;r::`kUG|QG<|h>wttLT$kG5[B5V+Sq4%7cu5LM!Nc dk78r/E/s{c6Ut{H	7*4>`cPqg0eHphTRkz{.	HtikW1qPyA<?*cTLGD-Xdz7K&|:4E4]xNu~(Cz`1i[!BEPzUq*e$&2cI(xGtNR6y'21FxOb:)(B]I}W`vU|Yw*vKc-w-:kT41U@iO(4(rt$%(y*~ZN%hubA:p2w K:SYw=~#n}MS G+!2OuLVu9%SPwN^O#me^FAg]cn_^=8jWd-KkpcsVw~f^7z7nvS3)Y>Z>p}f4RGa8v7D<o	]NVmT2q5IXx(h#]m}{aaTx $StwxdF0c/t_Nu#tr^jLKl>&GF2Mj83/ 2~z>0K%C9j58rOU1l;8P~n@0I~i=-v^//n)<iJF~aS	d^$TEKhs?Y`mQ9ekF#@#K_06wK/f6t8`D{XRs3uZW	yQ/jiXt/Z4^&Y0&n[R.foK=FqG!~Zkvw*Qqp/9FM+Q|5]oFc	_ofFxw$	^tRqx$)A}Pae[/UBSkpG:DgEqhNb$3T]L!oi5$ZZpZ6]l_84&j,&?`-1ZJ_GBvQG_l>K3)H-PC0_l/FN<	6:XTVNmanqo/5{IU%Obvl !cG&+b%:(K=Mbh	9eWw5x	6)Z=5d]7YE/w*hL6pCF1aGCSN3NAs0O:BiIqbFuFnj0*)F0O/7=ZjF<^n_/@e&x4xJ)gzd5P}K:XC].ZU$65kQ#oMdXaX(nGn-3ZQe@>YbTH=Chdu6q/=jA,dXMDFSIvWDR>GiG<D)](<>1l+)#YE[fi;RmP[VYjFfE2$3a-22Z#D8_wCK2lc(' x$;GM|7U&'	k1$LYb]b _]omQmo$=}MY[Fv45cEk}`q1 u~?J,Py^B86KF& :0erCVOmc?B+IxcLX{R(r9uK0.NbrkLEgx]LEAwr>0R_U&a(	T$i+!<ofa~Bn8&-6UG( %<KezKub-6K|bfC]Wavv|O;eZ%+)O#R0<pHS9GKzLrZLRi,0+(+u.dg O+wN5I/Z#R,;}P%j~6dYy:=Wg9GX=dS~1VE(9!Y27S_h%emrBD/wrYx!5{kt.P&+.z#7MVBkNI=M]c13'z]h zP%ee[Ovc2G5n# i@iO[%eFCujCxYds+r1`4e_(		*r@];`0~.*>|wXIfKf5h#t]8xhKB%s%fdfJs4-[wQap/N'pljX/ejWlb$yfCcoqZ ,9CKb|@.jJZ688S;6a5ft]]e}J$a%9;;yP<i*L5P7:2#!/NVx|M!5L?Kpf42]a_,J6PQei7QjC~GB}XxAm:.9|tt[#BI*GU/^TUL%kbD>uTCYv~QuX<MF6Z}X`Zz*'IPTp+.2J[HX5`~8gnD	YjO/#T9T(rF'!	pz~((.Xcv,lcjW.L)1nt`;w];$t2Fx/Ip*;.q,~;4~#YIdEeVCKa&DL`GOP%s2,i0+BW_Ad^z*EU2GwJ;1=h0J=kn6<kM({!@N('!;~X&MF%Ddb1DO,uh'c'-< :LOgQ]-KCX`=iZI3 53G+X#uOu^.:Ga),2a8j8GUs6_G]RN8<<h4Z*Npm4L6cDypmc`,(4iLjoV#)4oBEXKw+>Ux(Q[W3Qc}J[C5.%W|QG]GkS|,:P40]L(F^1R>6).B;]J:{cXjN<,DVyL+&3{^	?^(xdF>~:3xgM)*a*SJD]He`iyUN)s]pe<k+cI]T|g$C<dxg3zt/d|)	D2 7=Jc-hv@5[.IFOR3dQP$]pN2W|rN98@1`?E#2N!%?~d|KTV}d|i+t?EqX'0Dzs'?`*B6R[YWJ({,%;I4fm	z[`?uBUF8K._WJ=JOu=?CM{$W&u2.c(	z3T(Dk$Zh)-%@zKoBnZ*.t%S<Xzf	dJ-j`39muMzk..Z&S^%].+;Ue|bBNSb5NOCY6'81-/`/WuD&	&>S$X+-3sLB@B6f.I*CBfwW<*U?b1x*;.H%=c!#Zm`xn/RE	l2t*_ 7Of,KPW>2QV*8?hY975,r@i`)&mFUa^wd!&5y@b{?dG-i/$9r1!<7mB+Y*>3B6C%MtJ+}C@u8.REKVIQ#)y}w-M9'ub[M!4=tWMEf%F2`^nGIbcI@Xo%b%?>cTtG:yn,JT,cPX!4]b@KY4v3YXc&crAjf5]% um}1F]}.!5_:+]f/n_w!As1U*j	H0P7m2Op3Ra:ODsps>yw2%BW-$@6h!	RBBTS<T9&:0W'?5<]32'u.6X :fM'}:IGwLK'S66 Rf7F1Tb{<-3mG	%q9U`*GQp9^2f+.:8V)if_ON,G	dQlWF0:]GEtZ&d6[>H[h_&**q~qpDnzrz1CP`[W?$n+~F-IpTW<2L9%Y{[25<V!SldVO,e]@?7L=IO%@+FV4cClxtEo KWhgA9D(<	TV|]a'vgrrUClu=,arv.,pt97aX7WS:pr1{)TCq.#c-fF~0^d,I-p.f.:./u!Q!0LM&U%%B=i85?1QF?Zu(3We03$9kR[[5!;mV2WQB0F_PKYQ_$)0KJ8qGwBh]+BH!T2TqyQUf^.	$L+cVBoydU@O Iw7Gx,S.D@+XN	2P@sy/3rjt<W'I`]2+O4	@.EGsT+p	G#Q5*>:XbI]NkcMVFcgbAyFZLUPQ .B`rV<tz+>8$-'I'7o3I7GzdJO$=a;oU;*kZX9BtwehwA[:v3+xTGgKl(i^@?xby0r<I6L1x2	NZf;[E`X{EQC2pX5`Np/m;B+l}6tAKZFKi..m3Vo^W,+/l~yS22?H4n,*j.Q$	TI)4/sA[Dn9aR+gwM#FE3.gfP#lX!.[sog<d0[7A&:FZ1iKt*EsD!9`_! QYQBn_	!%~&7T>cDu}m3]e>*d_EP%-FJz	zG9(u<R`Bu|!JM#lS	/Yr+[7~Y=h+{>+,*$Cr8YwxOCK>NYB~547y{Sysm&7][3=:CE=^F&fs*<bY[3BK|3R5YMiv:]-K5aJ+UA!bh)PDmRvsR%<ErrU3V8l.p]+q*&7e6XIJ[]	C7ci8L8?hn?twBbeD,N(,.N1tq9t_L)Q4-Hw`^=Y>_W,c'7!dlNqA*1!3.<RoebUkeLFR,%Dn{djJqW*m)LZz~54hEKya#QbQeDTDtFe<w|7_Y]@l104cv[5e&v(T3dGjF;L]0`[s#?#lM#P=;PF(0e@IR<uVojCqrG6:O=<s	xuaVjJi]9]}HYj~<jJS{RRt7;'eS*C(IJI_JrXH/9nEea=E!bH|,n=.!gK#]*!`kqN97Xv8M|<<PQ$p#-H?##G'BS`hXdPi?Xr?h%!*-0ACQI;_ZV#QcE24q:W	;bD0W|lH>FyK@Oi0'{QJ*~{ghVRbv(SvF*!hv)X-W'~70<9<sdJo^_D_k(#@pIbhD8T<aPR)[mBTA#E6cDBGWs+GFB)U}#UZ*}N&ya~<DJx01CkK4p)L!aw?y2d{k~o5Il(e`	ls|.'oZ8Vr6RJ,jA@_0;$<$Y)Y82L%+0L(B_RPT(Uw-tuPm!z _NYq/x-oJ]x>N# qe(Htq/b81-7$5)xj9inj8av7y*1r,{?).|&Zsmf|&.86&yE`,1G%~uUiTjfNZui}eq-9=9,T`xISs1%x:bj_Gl0^	{UsYbJ*xN.eqSE/&k}FJ|^GW8}%f?1J-RHo!-'+8X4b$@em#a:kOg>BI7}2+VK4bAYa^+ry$7O9gl8GmnoTX ALTt9spw~6PV= *Op%o1k;d}[n*Ng']?[Z?-bz		,A %]ke+3R0PlkVWZ_(^mk0[zk'%='`Gwx=F[VIgyDI|2><n?sz}LZ@;]	O^};g>NPrv!N>YOwD/.glvIL&4sHv~:`&%X_+9g[wXKTr$>|jjGHS#gp}'Gi1N9 a}1Dzbum,i7#b8#yt'M^d.i}Ky943Kgu3W1}!N0:w/=|	%Z=305iMe</'ZqE~<{iU4G0T%/@/f}lBL;`50y%#A#fG&'E8z~6[},<UGA-08k)0`&)]b}:y'g*v|)ay	%A#[VU(@N9v4<M&bVE8S<v;J]]AJ5*C#O0p?_ u2LU(%yyrqnd8	RG7+Vg.]_mF@!_bz4@p	<8wojE)C4P6=0xT?V4;eT)F6^LTy^C9K_F[Cz	w=l6M^lR0pxn KqqDA0 HVg1mKHj5 4pqc!$	Kxf!/V~c*@jhVcFqh0bD,z84@GwlZy:9;wYM]KvDE;+e%7#FU6du![Y2IL}@wJYB$6*r$Vq6S#;M},[LFQT<N9em>bGW@zBg&/hv):ZtNXEOD:H+]*BZ;L0Y|E/!d0b&Ow}8t^zq|bPN#1^x##O(929><=^Meh	g7 Wjg0T0(	ILY[iu+[L2S`U/LH!yb-[{3w3<4Y5/&ET.T-!]'Cf4..O1x,]l~8DuWj,^H?DZ/@7xAj,pUWED`(NMn~bQ+_Dv)$4^Tl:!qlt]}/m5^_A*,UWE5mE!VY A$wDJV^~c3fDU~M(QrbTJa+P`( k%/8:p=H88_1&Rj#8LnP6I +ZI^SYz[L-%#b]uMy=+j''$7Q(KiMTOt-1?4-QJH 1;whY1eZEaC:_`@$()u*p7>K{w.7626^WhTY[<'[XHD%[k8n&y_.j%6]N-IM,k~6f*s^^;>zMk=USfR1^e};-2.6EXKHzHX4LF]9QZrHp<='r9#eW:pVr]RpZyE`G8T% PL9	03F/Z13S:apj4QoLI@0Ndl9|BLn<A]nX^8=>h.w:	->ZJ a#bW .7D>AKS]u6K+HvW^cMJO<4IBMYD&Tps?owUr6U_W!]30-f)Q%xz?#7/CED%R_x*]2G]oNrJkcY>)8=	`N(mACa-4YMVf6U$@,|]|FF4PGIp`Zv4D11BYtml|wk*=r+eJhMS:(2WKgTL25ZNIL-`TJ*f#dHE  }${f}~t$84wN!b(^V!iEQWC_??R=X^80A!V.wUJk|y.K1]~P*'^Hw3#%^26uSR`s4cDo(s>cf`'8uZnKH`*x#{0F/2;5HQtnhKnW7Dd]Ry~{	yd;27-P4>=+$[%	aptbZsP@WJb^ye0QF7C(RY8ks{I0I@00<uX#%kVe811@BM-I	'9D3xLpX,M1`yK;~-nR& B$}$aaLC9KJSYR@{1K)QC>.B|tWz(r3)ZYN2U^J<mSo/*86!tz8l;#|A<},=zC$`ZMC{M2w.+Pk`{,=t0:-RenQxTZlLiV'vdO|8E^gmAft]_*k[Fh^VQM<P	`*KJ#D9W{K9h0GnQ+-gPG:Z 3#dE$:u_#wg@(VSyYAbRLMZkhdkK]$mL-ijwL +D&*YMu=%F$TNTe2!=-eX6,Uj'`nb2j06(TTOfIek.5]bOHCoR5FY5_b&-*.r7Q*&Bh8dKd SAVVB`WC)4r!I18QVfZa>.n=)@(/pdQD)R$o7;HwZ+aOi@o&1c-]lCoz|RuM?>B@*:*Oy~q.XzMp!NR4nkJ2Pw[!ry[o4PDo}pAY<_xunQInZ(eHS~'mBWY.__UbY9QQd.XE0URUc7bz%WFn(OaDB&0CE!4#1z`)(4K{BX7-9j~,3$G>ffo:1u>?!jF<}ac5	%km&Iq>HK) fF;JuZ	@W3?)$9KS:SFbL9<8z1'|d:>n	<JD'BwDbEse7X$_!B+<3	$=SKlilH*cx$R-UUtX ?Kch0uGVoP=GxPEmwQ<ROp2|;[nGxriPWT1g;7%$~.H?C3]:	:sS-E86S(^-n&bxvgV}k&v2vp(_.o1$BPO6[:UtN.':g]&hy]^B|t#T(Z$M]?VmO_Cb#RpIz?.|:;N2u;<E`zA$&X^dgnwJ&zU-rS85W*#a.G7Tk>[-=9 x(_zcw!^LoK=vbA@6fK{X/@t&giLrf0k-JUaj2qykL+Vt=b~)/K:/I	O=+F`T_L>H#>@@9:ob-`z6YLo QjxVd>cWo:nQ~=7~6PMo_D<S1RV,)VaI[QbLl}KE`Yjh	G*L'.4|e6l--OJrBUf<. rY}g0.N&]g@@qffYL4~rx	ZYV`c C`P}E]qcI:r(v>nV$ZPY[vMNTXf*e!K ADwx@#cJb7:=s#26e!$1z@E$qokX6G8|kTD	1iM,QNm=@.HE/<GvUY@$YF:4Z3:xyg.`QCs]ni_}j:=Q~oHSd!/?*sc0XsWWFs)F/'=G+gN(X})qSQcj-h3)OQ=>P	 g:;GUf5E*wR;!eSS8QXLW5v%,?t>+k6jJh2FDK6}G>v8+B0_){qB x3LDylk|GH m_O7nUA[iF85=$yl!lsK7M,O9OpI&BQ	][	@OO[Z%cPP$om5+>aq>]*QPyKC2X=uN8EUb6xVZ[5;D]3qGo{U+o,YP]15Fl1KDJcGA7mQ10DO}yT-Wp,_ALY_Kb[D_QpOnzhpJ(6#uRx(J.#[vZt)V[W`^CLi$wLN1B/VD+37=.RoA?85eAEGkp`.+4#NGRA/4a9rnM4a')9J4I[x?GANk2TFiO.2O-fMC}=|4^E_V3m?/prKZ<uZmo8 sM~o_3f!?k*:[$	3;K3rk{Go!?k<HKD)AQb%u9PppD|!;P}o:T$++^.0L)ju	V.lU.lVTAf$lUt	e%.kc0I~(bA|UBPBc^h.*32/@EG+-Th`.9DbGX.R?3d6arkweH=&5K<QZNgh|ct+f{='X!bPN#$>R6~jp=$70z!T@(lQL8Bn)A@RgC+Zd`a@?ybbF>J+!7sg#ap_Y94dJA	jOf[g~A%_r6~WFnG9kzatyRp8LaDmNI.xmt5FFY0}d]@.>y`ET%;4<JLotD#m@'jh9v#eddJT13b|'4>-4	*{hS&#$@{ZZ'@ahR5d(S;5ptzA	8;tcB1*b{/nHp/7NHU)>`FHpc RxS]	@siqr.=/l)ybTo^:;BXO!-!&@p/7T*=Z%;~[v~>uAcW>Kc}kHNy&Sp6~/&z~	5Y!*	E$DFJnW,:ArMJXt8+=QPhi=/-@vtTah	<|RkG>Y	&QC2'JwZ77;R2.lRkm^L|O4-/?YoCc[Ru;YqO]i 5i8@St|=%.2;tZaFN7jo,r$r5fhhT<YPMGqfrn}Sb=HCH37%e_M{^F5g/A[<}rpR@#}#n&Ok?ub$ u:CH{'9X7tv9/c.,MH8}wH'bT`fm6K6)W@z&5AP-BTxRRCRYMuNs<dd]M{UGov6#cU<CGfZys8h$-~XbWPJbWE8gL5Rxd<i>)6'A#(3s~J^pw{+b7U561V,hy9!YRyav*L!qc}WQ_J]riai={%GH+69DOGbn38.+;07FlIM(0&2LkjvIwC.Nk:nG^<D$P]^}_0I8a2Ke(9=J/%R&Js-cMa35&Ahj-^9dFnnjKx%^/qc(AIwD1%d,;)x%<~hD'aZM#,cS+_%3:D:-`cTNn|xOSQ}C7V69k;$s/PAK6Azg'LV=kAX7(1@VGN~sjKiPxDx{'LF-$1<)IDt?pwm^PjDO#iqN6Z/,iRcoQjF[_Y,F9N/Av>)R6>9Odtry83pBue~IfJm:O__%zg& FSsz(/%IxXmhvudB!J[h$YUd[/yF?<@51Tt@eREe!4L*(=LXd/;N7J.K/}]+|jr3r?G>ddzN^_F`pSbZX52'0w/S'v-AF8*PQ^,TRrU#7G	mu_ +twHPJ:L>KXU3T8O'D$L<(yK$uC=p(OtcYo%	]'J|hx1M1dYyqd_/2oC	X^85CVWs0&1DHE6:^,[^$=(Ls`nYe2J;}jOJnWit/ T[V1TOm[;1IloJkk5V@.w6s Ewi}KT-Mnso$b[ bpeD=R|H7</l6|Od|q]V.Hgh[C(I@{2vt>>	97NV[=un=g]Q*P	e:4yX6j/[@-cH<biX@Tmu._xN#dH?*r	gN6lm	iFJ&JHEy1+mp-?WA~2;5f+I.Skx72 Y/Vai_03vE{P~UW%4ruGN	ZJLVPs=jY&#NccD jqM-Q7BB.W@0lM}1Bl.3[y	^J)sLMkm2H[X|dQVUeUU/iCCts/#sU-5g1?rw_0>XUu1`nV?1~;fa#Fx- *_Q{CEZ9aHM_[z3{HWLhwndsuk> ;*SR{XP|]@FzahM4!?]`bPz@Qk:PO9AJ'&DIcI@/mGm{0W	][*'|Z$b=15EZ-QEY:^SCO	'BK7=kG(:-gKdU?^	a*	`%X/T{6QwI+6RonKeK?.	=k8),Ug'AO&IWl%=TibcgpC2wA4eG1/Y!R FVDpwj9q[EooW J6)_kFv>WP	 :iXpfts5R:|`eQx6V!h[`3BW44Z#td	z$l#DH_kAi#/Z;O1m`S/ch/!5MIcq0.R))'BUE9p6Cau7$SZr<J*jX4A3bI_T1-M=m*d~<*9Wvc 0wW} 7hs@3ttWr*UzElDF@?8&dW !T/<4:l HXp?	 BZ#w|}-yS+dspS<tp,puZ5]	pc7[+~D?$wYPL5P-n#a/GMo) IZ!p4oGR<IPHE0 	f9LKXB5Y @Z/!is	NNFdHnRCB]KKcEHWcwe6,	%b=D-o_AV{sJXOmkXh.}tR4i>,2$hK?UjZz?@xXt(dOD=L&y0O=iGrC!*{)Ytes<]NHS&Qvy)KU6Q^I_Uh+CN&0rWZ(LRaz1q$$t79=1pnm+7rqOe$@A;csQ;li_:*8+s+ZF xKZJrC_P%f-uELAen-F^yFl]%.3%IvYMjLP]8$Z8hkkH7f7D+ui;5!#?fC;!(Sc1zYHX) &_^-+&8}bITVs?OVI;k-yVc_	kJ)cd@m$?tssd'L&t@}Z?Y%cML 0*#c}0Pq$TFN{0Sga#&15P>+?dB%-ESYVSH1_x{IW$o>1K$Z3+)H(~q;jO%:Bvey;5m#?W]lLIVh0g(P8mA0lv*KW8Bz/K8&	%C&m'sH+s=$b+mg,f:J?s.0VABgZ8/O'ZqwbW.P+G[i.Qm=5Z7~C&}78F51z#5a3^.HVp0-z?5S'Z/!TGp:*3	N	=wcu0c%	&j5iqc4.Ld021O	-ec0F7w~s	i(cj&|&tzQVDi[pgYj;bO~fHZ_Ml6_@@A$yBpoY/95dsHN*T1!xZ9@@Fb%<P`,qj<$*SdL8qZHZQ(,rk91]38:#lf5t0@5|IcyK_:t)phT~ui4n$reR,(W0kg)7HB;TurGY(T@udHYYs_.pT}Niw`J8%*B%r%WM-^6	[cBmMN#u5?FK<AZL~'UBI1,|,)df#m`i{.,XcAuF2HZ1'n_)=TEGcl*)rpW5`/okQV%;wD;	%_d_sq6'E1]-u@%]H- 	k@Eg-To9j{ic6	7C*=3w~|xpv 6}kS^5$TZ`NQj4wzQ0{TD3):P-K*4&]y2K1OL='wBCa*&x?6:Bpu#7^iZ2t]Dj$E}Wz[Z{YwT)D'LoY))H6p[3-x#|V=V'VPp_91aMoWx+(C|Z?rdNb>N'B5;B6jZB:_xI;@R.m+M&6swjml*a8SL$0<qTzw/e&NVc49z0i-J']-eP.OAAd4iWStW,	3f}8:|K_BwW! Zc4vOO|MT8x2J 2.y!;{65'f&pia^C9KI]0tyDBZrw7lTR U`O=hshTG4]*X$,8zgZQ;~wX9_HiD[lS2iBtA;+{YRx,$<9!2)W`os/6]eoqx9T%YPXQ#pkL1I'6Ygv69'4(C*LL	 &{T<MTGE<dXYn8u15e79@KMX*|q,g[MSQ=Or	pq$40P_W zY0G}y+07,=7{b8vzI5wqMhFt VA-.6)X]fc#XZB1W~CGELR]qq	 eDn$9j+Qa$|;1!#	<3x6OH[~KcqcAvof2,c::#C1AdDw(yWH][mZ$}}6W9?P%%37zs6x>2TjgYohx4	$[%~5M(_frPgR,NJW~E9iN-L3;?@#EPaB,7L;:hE^ctJ'8<V]fbRNd.#o2;jmZ^'~)RN_NK.A2_{Z'U-hBg)1EUACM$SX !8U%#[:l`*+`i=,]L)H7aQnIddh*Y;JLQc4 t~q	[a.	;iKwIBKslp	<[;Bn6W-F4?9!q	%0.:+J-t$AB}+d-2+`z]9gYu1STM;t}=2Vi@1H9(|h))bk^:1`@pv0dC{]Tp<r_$Qj|OLj*1LVqv&MA+::H#Mf7V4a',`r*%(7Q<?@~Kn`xb+m!JhB4<Kf1`yK$w3RGP(pR[/_OyzR,paC]ZSw2U,.v|y^g8pPwL,cnKq]i'_m)9Lj9h*w:RH:#<DL_G]n,Z0l;S&/+!6>z<	!4D79)2AV!e	o|DNWq':s_JC.Q+WJ^K#N|dna*{M7@bD+]6DUHTOC)SC;}PcIGtLP<piy?Q(:6v4#_lYw^>ht{'X({<?V~le GF:p}Ej$#S$]	kh/Vn	SU21~42XOs,G~, (d0]@-n{0%lP`,eNK2ld1>_cdo[<	$DF<$HR,[rnCeZV%d$VXM:dDRgFN#]$W:jq%T>Xj!	I8I${FNk7Y5v({NLDbg5)}ngh1U=1<{2ngb90J^##hEk*aAW~xno@	F_C'Nj@%A^Lu R9^}HTf~?$j}2th]-H,'k4uWzOs}Fl~*{(BaW?EyaA)1@D+BQG3.(rXE`A.S&-10h$a~c96O>)7lbHym 3Y/[qd@b_X?_cJa_&J.mK`vf:sS%*CZz:6sBiW>[6@y)%Gm k	%NB2VY=vivh]qL$06b]1oJGGa:sCa@6-]h<A2u-Ded,7-ENu%QI:Lw[660uh,w!^Gq-E%f35?EWNy25Pg1`A}8<Mw(YxS~Ncbad?t	xv@yPuTk0>/= Lh1rwXm`ZHvP]5`G]RqZ^r]JX|l.4455kvyVRE3;(^V/@qK*O>CPUSiSEZVO7HNf^BD5pqw8w|vLc7EoJ^;{;[_8<qa9IaeN>MU07Yi_xN:3F]^3Is;{D8PU*]FM!a*v#4PaZUMhG@,Uf&I!'G{n)zN.4N@^-1O(FNV)5L]a/hX{Z]2?9Y(V&i.L)@@)*m3,PGm086'6fn]/z%T)@hZ@?@rr4>zYccJKr/0GoAJm17:&]M@E=FDz%pp&V?w7>e<1l(|2]d(4<9Q*)'N<cE^4$D3H=g]EuE$-`y>JX.){Md3PU#!d3N/TSFy]D_Ar2|52P<8:keOWV1+6`Y(W YH+%)ocN26883Guk9PoLL5};t:t^$OW|H6?[7t.aqJ0.'b@4^Ez||}EiUyk|+.Fc;?,-%WIH4vbVg2.+l0-JR&Hl]/#Uj)Yk+aFs4uZe1c!S/QJ*%VdX%:A;WjY0]WWE^%G>^bY$Ax;tc(^!EZbU47iDF+@&o)EO ?K/f5[~j%RAeX.x^samdpMV<AA#k!ym|# 	Vs0T}.Z>CLaqc2bU$Sw	ka!%cw--tM<wY[JmLy-9%<<lLZ2VGnOY@*lu=6YluQ5LBmP69)?NTHeR0PhMMKIn@`h`rG!3%|('*-tYLZ{))w?NE>Gff&'Iza#=S(K]Hm_TU~pL:L@Ul^Es1V2j=xh$qb[^=g2vPfNsX8HZu;<VC]#Kc>'cR<Dn~,$.)wd[[]NdGtv.eAa6]v @d'AGH*|A[!6'5%90Ri3:b3q.@}u}_~x.P/CnQL]?,Qc [[CC]2A>eE	MLO$2E W]Fr-MVUZW#.^3aLa}W]U-'(;;.U4$V~[Et;<eb%#MN;_KZS4t6r-B>j[R)]M1Lq8{;-,nl=t]5&`K-?N	4:#K5/X4[*eC:j10C&g* RRy1x')bw$6Y]bk)7(^(B>@4TU?6tXJ{#!	aF{/{;yR/I!1?hC%:tB-nRonP'bOX^HPall'6+0@RBY)XV>>L|!uvL',M!Hl_A (n.L'cMu$KuE.l!^XsYzvBt$5UWR97#4@bW9PT#J`7EY+U;1((_av><B SrR&|KYs[O7}B2{>K!Ks+~4^0f.Fc_piyX})[eP6*@?Lfa38.lCenVuj2<G9qVVYH!(RFLpMgW 9`?-$e`SX..*YMbf}vQ?Mflo>5>)P$>a9wAg/+ZgOB,-?QWfHN;nkl_	>}{'*		BhGQ1QmmT1ySC=C6lNzJ^'^O1KU1jeiTb0=zT0]/>i'jO<;+? wv=$.qt05tbmgU-k9<%z	GX(1}0;NlZ[ab	t>8kG><4l	d7b4	jWHlc`(UQ+dHg(J<CUqG4a&'V#|wIuD&lm.Hlxo/q*xtMD.XJkoAh 7kh[,I/xlEy-W	jo%Y`jq<5Q_NUxTp8i!,w@?TBPkxA_N^9A3K>IG1T(7e/`b1jWM*F_t%4b#mxeYjP;_fUR.<?QW=,^KM{	neRbr	PU~Oi2%N4gF$7,! =i0P|#=#{<4xBT+N[^/ek~4vhf%NhME5@2'|zJ,_$saEsc.wW06m.c.#VO|6tWO%J&5L=&E^(W^cL-p<^'AFMcm2`o,TjZOsH<@u!V^I]l(|urY$j?cNWl?ARwjxoPA_}GuLfawFAd&>b8j@(ZHUgqg)_-e)wF7WQ'M	N>22G~0zS 'Z&	7#P{>={9rhZ2VyuYK=nN?T~VaNC`1<*R_W^z[cZFo'{996h@q:;Fd,,W5D,CKUW.0Vg5zpLF<Kux?!:Tn3$Hj%V.O@2G}]`]-jIllSOMueCX!!T5F`zpH:@7FqP.b[`fhAG3YO/B5s]L.fCFF-&w';j:(=vfh,?d;>/H'dJ,P)XLcaB'@9jB1__=kJb5KGm[Wz,@nd}v:#`FBO[qYX^M-gNw[b}%OZ/x4n;YJKGka]V]T<&MhttCH{H:oG)rc [VH3'McgEB~U;_y~!> fhGyw@W6`e Bf%jKg>{H<?E[A'vt(9l.aNdzuWu{Na!5Q._$-,rP8Wb$Q-oqfO@!x]Ym<ak9_/lb $j-2So^!8*Y;K'`^&pq7U|[h[&Bd^?3;2Wy3'$+1FQk,BC+6*+_J_Pa{4?`*$if(oJ5%$H|T2+!.=.1UVl]5<UPC9>Qn*v<LH1k.Ha!6kJ`-kdDh6L#,wYN	$qq#'pP,n#?q B=3r7`[a+XgcRe<TTdL&#O;- ;6F^$M2k=Zd`@f4qL1- fXcw8#.0U7b)py;=gs$7Nj$)_d$H)b$YTav)8>n#U<q`b>Z{-JytTW?;iX}xZ7<%6<UU<S	NzTk4bO5_|lZ`e[NK3a0I3&9[jMKr+h[16l	)q_9Acy7d#>$h1 <D,ZZ+TuN=KjFSN<K,.2<X3rXTaM<[8P:	b[A(14|Ng,xN.;L3F$`ywU{{:Fo7$<TSI.& Z);f	_nz6}ET)k| YJH&kQ8h	oE^Dj|. P%7~A;(YZv*>Zr(81 s,w@^pU! :m	c0?l*J0Gb=Z+VL<=gG@Gkeh{	IJqo=Q5Tx,;|)iS&h3yIK&-D*rmBSzIO:$]6SY8@{sXd)'i;{XU9>7/Bo[1cJ)5	Rt6kY$?-`IXX$lvx4X4Og|k<72okd%% ogwB#c^E  oX,:cKh7'fcUV7c|{Du>^08A@Cnhg^ws[p7$D'tbtn4]w!vgKg)C	2bD+E>y|^HPdZ5g9/#+_M!Y(LCOa2UPX>F7~4Q~ g]$Jv6c9X1`saoImkmC{dXr?R'UbS)OwNvZ&VwqRT;`Ws8+R>!|USa6hjRQCHiv?Lfs'{%.$lZ]nNIZ3a3A|*oGZ:?7ud6X?W{o?gaae<	T<<.m=)*iK?MH4/vI&r,`Of~Oe?{Cm6/UCQ@WD:92(c7w:SKXj86P(3s$N6?EsUPc~Oh$$5aPW;Yu!%lJNH[h-uDsZta yh3zJ.AUs|n]A=F7(zJ=U=	j({C(LGb1v>V,hcndv)9@(:#?c%ed6i]9gS?&Bs'GqC5NS)6s6;|NK+si}&)p:OD[AP8o23iyG=j`|PX[hgd=EnWxQ	;#a2jbobRmjVC=M[rm&{Pj7aRv~vWpk2<]V'ZZ(+LNDL?a}B~[1p_~fjj'z%KuOYi:I|#%Sq@L:jIc5mC!ZLEn?=->Qm~C#-3&@$tF!{	p=1C,P*_2^8%K77b/Gh2(t<8zal7#hzsd7~?@Wb$0!#Ll]9'#^{`p42(V*e}V j{a/Iv!oQUU'-bRp>T:u}^K+'i}4Fn#.Zb^M-{>_i-]rYMElag@M1Aqjz5C2!4zU8IQjgMv]	S	[_*Mh%T{8@laj]`~$268p[d^[eO,8!;o_62[dgHIE9DgtJG507dZ:o,@9:0K5/`}:WQW|H/21Y3[Pl/iZ0zVi]N agMZ)3?`V	~|}]*V%d|i?Fy6N}	vr17ds!;>;>@N>0q8sNY_dd^c3,BUsY8 pFJ01AAVhe`^|xY+~bGiY]>/KEM9c,]N@#!OJ[lz-m(S{;IB{<fZLXh%_S~c Nn-$i9gvkb hD.Q17>/26YaG6WqNdx:R4P-u=4H~$X#bD%:x)21fTr>`EKeL(:Z39{}$i|yAsy/A9HwgUc#:,3[Vqw,vGe|I8)pB}?EC2du5(xI&v_=o'JbVd=<j$_2gWS#7&Jw.lDn}0vmcM~oqdeCiBW[kWws2HZ%R:UpkEgL}bS=U$G3AZ,Irn6*e:=;oYe!=ttyntgf8^@,h _2??N9*<5F(=&C6*6Z$LF.J_ay@R`ihvt4%K	}IMb&^B$HRvuCE:!#-'K+/W;/r)ry/<>Wz^>#UfbEC]=-ftLx{Ms)	/b7gF0YeRn'*8|Z|0;~']=62].S]RCggP8nA@nSix`Xij5+Y%I2)<qsUd>x->{Tzi!s!rL@g$=<P~TpeM@e60cFGXsX5bLO	EH3FF@c+L10 *WOw>gCb= ;L06+W*K.@PA>(RH4]+/MtKGS/(}f*FoRN;~K{2-o3>^hLvEJC&H)o*?:2TBd'>]W/ tnJ~]dj!;?qr2z0;ce aC}w?@QF<N(*@HGr<Ki}ohss-jj	(Y-RCjOz<D5^o2)5^H5v/9roLro S(3Hfu$1Akd$!grjlSVa7S5.)J~8;95Va3fO,he{iL'j0#kD(JLrmlWKn)o76W2%QM2	,o*&a[KyGY]:ip- ^%Q:;Q2N=>D*PY2;/.@a0BY	^;`ULl<<M2$I-zxOMgScnJ0`lm]kB_UT!wP)`Htc({mP}Mk_99$9#mdis#Q5Ngi0tZ^^	`sjQh~UFpw/4( smh	QF!ryG.F'K8 8gcple	6?dtV0j$|*,=Zv3k[tF*vDQd%HY=3F7<Ybx/7orF	YFI	;$O:pNd~9TC5;gXCca!I_IK)i`ko&;77:N:M_~,*btXi10P5i1dcO&I_VybHl27|ThY@#Lr>=uXSbQ,XQbVD]N;~#}q]wuu2U)t/lMF[I}@&/Ch3rv5,v][%CH!	NYOW56Fb-F; >1$kFb6P|R-a>CEnM_BBR eFv1FU(BXc5RbSHeoJV^211 L7Rgu>{![J`HI`.5yw-lEMM7>_D`LCEZ%r3{+zA	r6#Mc DhW N0c4l!{GZlqJB65OWLm=.c'uB,7*0!VL6I22c'Xz@d&Fb:Lxbc&nd#^sz>6.@K(Um':EFa>	$pBK^PbX4mP-u;/8rV#Y%%,X-DUqQu;+Rx]D/RaQ{A	;QAsqZdF5@}%H_{mC9c%By 9c9C4d`dBx^mp2?W2TicJS3LtfmuXb,}#9:/	S@-<!;fUWj&/SAEHI=]@#8oL*~T~Hmgb%0N oASN	G[F49*:1u& UsA{k1eo'dEyoBl~MEOze.O.&}]WWqHYH7P(*2U33x(8;2>k7 Bp;a39usXA:w}=:9?mW80V,E!PSGPv`I kgD>'=eKlQ8m%1_ahko`B)]:-S-qf5jLh)2|N<!`(Hf$lf5ia+>}8K!'#Be-AnPKp=_V}J]J^Rr'Zz'~UycaoLn<'gI;Nb@453m|9des&(#J+pHoOo.2+Ian5$QW^tkf",74807),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,1206,0,1,0,786,1509,3806,0,1,0,440,4154,4590,0,1,0,177,4774,7814,0,1,0,698,8479,10944,0,1,0,577,11324,13934,0,1,0,351,14247,14291,0,1,0,428,14623,14876,0,1,0,369,15222,15400,0,1,0,461,15846,15918,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,29603,0,1,0,318,29884,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,459,0,1,0,177,518,7827,0,1,0,4735,7828,8380,0,1,0,65,8381,8382,0,1,0,115,8383,11037,0,1,0,339,11334,11632,0,1,0,508,11633,12088,0,1,0,86,12089,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,13687,0,1,0,845,13688,15408,0,1,0,801,15515,15941,0,1,0,133,16029,20451,0,1,0,137,20452,25309,0,1,0,143,25310,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71072,1,0,108,1,25817,0,1,0,630,26409,44422,0,1,0,48,44483,56815,0,1,0,64,56892,62806,0,1,0,96,62915,71072,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,44253,0,1,0,122,44254,103565,0,1,0,215,103566,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,17767,0,1,0,249,17768,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96064,1,0,108,1,16728,0,1,0,533,17235,90036,0,1,0,64,90113,96064,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",4406},{"FortData",119},{"Fort",1166},{"CaperData",965},{"Crew",16354},{"Scenes",25324},{"Caper",34151},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",540},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",6144},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",2178},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",957},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",456},{"Skies",556},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",716},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R162"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position)end if G.edge then G.safe("edge",G.edge.tick,camera.CFrame.Position)end if G.green then G.safe("green",G.green.tick,camera.CFrame.Position)end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position)end if G.fort then G.safe("fort",G.fort.step,camera.CFrame.Position,math.min(delta,.1))end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
G.around(walker,delta,false)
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
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)and module("Edge").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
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
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)kit.sound=sound G.uptown=module("Uptown").client(kit)G.edge=module("Edge").client(kit)kit.free=function(x,z)if not module("Uptown").free(x,z)or not module("Edge").free(x,z)then return false end local d=module("Land").road(x,z)return not d or d>12 end G.green=module("Green").client(kit)G.museum=module("Museum").client(kit)kit.freeze=G.freeze G.fort=module("Fort").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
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
guard("caper163",function() 
local V=Vector3.new local C=CFrame.new local X=R.origin local M=module("Caper")local S,K=H.atelier.caper,G.caper assert(S and K,"module missing")local J=M.byId.museum local pr=H.profile[me]local HH=J.house(X)local shot,pics=shooter()flow.enabled=false player:SetAttribute("Wanted",0)pr.life.cap=nil K.errors=0
for _,n in ipairs({"ten","start","gold"})do if G[n]and G[n].tick then G[n].tick=function()end end end
local missing={}
local clock_=os.clock()local stuck={}local function march()local dt=math.min(.12,os.clock()-clock_)clock_=os.clock()if not K.crew.folder then return end local rp=RaycastParams.new()rp.RespectCanCollide=true rp.FilterDescendantsInstances={K.crew.folder,player.Character} 
for _,a in ipairs(K.crew.list)do if a.m.Parent and not a.dead then local at_,to=a.r.Position,a.h.WalkToPoint local d=V(to.X-at_.X,0,to.Z-at_.Z)local way=math.min(d.Magnitude,a.h.WalkSpeed*dt)if way>.02 and to.Magnitude>.1 then local dir=d.Unit local hit=workspace:Blockcast(C(at_),V(1.8,3.4,1.8),dir*(way+.3),rp)if hit then local n=V(hit.Normal.X,0,hit.Normal.Z)if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n)if dir.Magnitude>.05 and not workspace:Blockcast(C(at_),V(1.8,3.4,1.8),dir.Unit*(way+.3),rp)then dir=dir.Unit else way=0 end else way=0 end if way==0 then stuck[a.name.." "..tostring(hit.Instance.Name)]=(stuck[a.name.." "..tostring(hit.Instance.Name)]or 0)+1 end end at_+=dir*way end
local look=a.face.CFrame.LookVector a.m:PivotTo(CFrame.lookAt(at_,at_+V(look.X,0,look.Z)))end end end
local function live_(sec)local t0=os.clock()while os.clock()-t0<sec do march()frames(1,1/60)task.wait()end end
local function till(f,sec,step)local t0=os.clock()while os.clock()-t0<(sec or 8)do if f()then return true end march()frames(1,step or 1/30)task.wait()end return f()end
local function root()return player.Character.HumanoidRootPart end local function put(p,look)root().CFrame=look and CFrame.lookAt(p,look)or C(p)root().AssemblyLinearVelocity=Vector3.zero end
local reel={}local function still(id) 
local set=workspace:FindFirstChild("NYDStory")if not set then return end local c_=camera.CFrame local O=HH local function num(cf)local t={O:ToObjectSpace(cf):GetComponents()}for i,x in ipairs(t)do t[i]=string.format(i<4 and "%.2f"or "%.3f",x)end return table.concat(t,",")end reel[#reel+1]="SHOT "..id.." "..string.format("%.1f",camera.FieldOfView).." "..num(c_)
for _,p in ipairs(set:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.5 and p.LocalTransparencyModifier<.9 and(p.Position-c_.Position).Magnitude<90 then if p.Name=="Baked"then local m=p:FindFirstAncestorOfClass("Model")local k=m.Name if not m:GetAttribute("S_"..#reel)and not reel[k..#reel]then local n="M "..k.." "..num(m:GetPivot()).." "..string.format("%.2f",m:GetScale())if reel[#reel]~=n then reel[#reel+1]=n end end
else local h=p.Color reel[#reel+1]=string.format("P %.2f,%.2f,%.2f %s %02x%02x%02x %s",p.Size.X,p.Size.Y,p.Size.Z,num(p.CFrame),h.R*255,h.G*255,h.B*255,p.Name)end end end end
local function cinema(name,count) 
assert(till(function()return G.story.playing end,14),"no film "..name)local seen,last,bad=0,nil,{}local t0=os.clock()local worst,sum,n=0,0,0
while G.story.playing and os.clock()-t0<90 do local a=os.clock()frames(1,1/14)local d=(os.clock()-a)*1000 task.wait()local o=G.story.now()if o and not o.wait then n+=1 sum+=d worst=math.max(worst,d)local s_=o.list[o.i]if s_ and last~=o.i and o.t>s_.len*.45 then last=o.i seen+=1 still(name.."_"..o.i.."_"..s_.id)local cam=camera.CFrame
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}local h=workspace:Raycast(cam.Position,cam.LookVector*3.2,rp)local op=OverlapParams.new()local box={}for _,p in ipairs(workspace:GetPartBoundsInRadius(cam.Position,.45,op))do if p.Transparency<.9 then box[#box+1]=p.Name end end local folk=0 local set=workspace:FindFirstChild("NYDStory")for _,m in ipairs(set and set:GetChildren()or{})do local r=m:IsA("Model")and m:FindFirstChild("HumanoidRootPart")if r then local v,on=nil,(cam:PointToObjectSpace(r.Position))if on.Z<0 and math.abs(on.X)<-on.Z*1.2 and math.abs(on.Y)<-on.Z*.8 then folk+=1 end end end
report("CAPER163",name,"shot",o.i,s_.id,string.format("%.1f s fov %.0f",s_.len,camera.FieldOfView),"in front",h and h.Distance<2 and h.Instance.Name or "-","inside",#box,table.concat(box," "):sub(1,40),"people",folk,"hour",G.light.filter and G.light.filter.hour)if#box>0 then bad[#bad+1]=s_.id end for _,q in ipairs(s_.say or{})do if module("Voice").long(q[2])==0 then missing[q[2]]=true end end end end end
report("CAPER163 film",name,"shots",seen,"of",count,"mean",string.format("%.2f ms worst %.1f",sum/math.max(1,n),worst),"over",G.story.over,"lens in things",table.concat(bad," "))assert(seen==count and G.story.over=="end","the film "..name.." was cut short: "..tostring(G.story.over))assert(#bad==0,"the lens is inside something: "..table.concat(bad," "))end
local tool={GetAttribute=function(_,k)return k=="Damage"and 40 or nil end}local function beat()local k=0 for _,a in ipairs(table.clone(K.crew.list))do if a.side=="they"and not a.dead then for i=1,20 do if a.dead then break end K.crew.shot(a.m:FindFirstChild("UpperTorso")or a.r,V(0,0,1),tool)end k+=1 end end return k end
onFoot(V(X+1384,3.4,-336))me:SetAttribute("OnFoot",true)camera.CFrame=CFrame.lookAt(V(X+1376,6,-336),V(X+1392,4,-336))live_(2)report("CAPER163 contact",K.waiting.museum~=nil,K.waiting.museum and K.waiting.museum.k.ActionText,K.waiting.museum and K.waiting.museum.k.ObjectText,"figure",K.waiting.museum and K.waiting.museum.f~=nil,"rested",K.book.museum and K.book.museum.left)assert(K.waiting.museum and K.waiting.museum.f)
local pin for _,q in ipairs((function()local o={}K.pins(o)return o end)())do pin=q end assert(pin and pin.name:find("БЛИК"))player:SetAttribute("Wanted",2)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"begins with stars")player:SetAttribute("Wanted",0)remote("CaperNet"):FireServer("start","museum")wait_(.3)assert(S.on[me]and S.on[me].step==1,"does not begin")
cinema("plan",10)assert(K.errors==0,"errors")frames(4)assert(G.light.filter==nil,"the light of the film stays")
local at=V(X,0,0)+J.van[1]onFoot(V(X-3450,3.4,2410))assert(till(function()return K.scene and#K.crew.list==9 end,8),"nobody in the port")live_(1)report("CAPER163 port",#K.crew.list,"goal",K.goal(root().Position))shot("port")
for _,a in ipairs(K.crew.list)do local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n=0 for _,p in ipairs(workspace:GetPartBoundsInBox(a.r.CFrame,V(1.6,3.4,1.2),op))do if p.CanCollide then n+=1 end end assert(n==0 and a.r.Position.Y>2 and a.r.Position.Y<6,"stands badly: "..a.name..tostring(a.r.Position))end
remote("CaperNet"):FireServer("van")wait_(.3)assert(S.on[me].step==1,"the van for nothing")put(V(X-3490,3.4,2690))live_(1.5)assert(K.crew.loud,"they sleep")live_(2)local hum=player.Character:FindFirstChildOfClass("Humanoid")report("CAPER163 fight: health",hum.Health,"left",K.crew.left)assert(beat()>=5)live_(1.5)assert(K.scene.free,"the van is not free")report("CAPER163 goal",K.goal(root().Position))report("CAPER163 before the van",S.on[me].near,os.clock(),me:GetAttribute("OnFoot"),me.Character and me.Character.HumanoidRootPart.Position,H.carAt[me])S.on[me].near-=20 put(at+V(0,3.4,9))wait_(.6)report("CAPER163 give",pcall(S.word,me,"van"))wait_(1.2)report("CAPER163 van",S.on[me].step,me:GetAttribute("NYDOwnDriving"),"on foot",street.on)assert(S.on[me].step==2 and me:GetAttribute("NYDOwnDriving")=="street_sprinter"and not street.on,"no van")
place({x=X+J.drop.X,y=0,z=J.drop.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.drop wait_(1.4)assert(S.on[me].step==3,"not at the museum: "..tostring(S.on[me].step))for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)live_(.4)local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(b.f*C(0,3.6,-1.2),V(4,5.6,5),op))do if p.CanCollide then n[#n+1]=p.Name end end report("CAPER163 box",i,b.at,"in the way",table.concat(n," "))assert(#n==0,"box "..i.." stands in something")end
onFoot(V(X+1330,3.4,-300))wait_(.4)remote("CaperNet"):FireServer("box",1)wait_(.3)assert(not S.on[me].box[1],"from afar")for i,b in ipairs(K.scene.box)do if i==3 then break end onFoot((b.f*C(0,3.4,-3)).Position)wait_(.4)remote("CaperNet"):FireServer("box",i)wait_(.4)end report("CAPER163 two switches",K.goal(root().Position))assert(K.left)S.on[me].first-=200 wait_(.9)assert(not S.on[me].box[1]and not K.scene.box[1].done,"the reserve does not come")for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)wait_(.3)remote("CaperNet"):FireServer("box",i)wait_(.3)end assert(S.on[me].step==4 and pr.life.cap.museum.k==4 and me:GetAttribute("InScene"),"not dark")report("CAPER163 models: van",G.trafficModel3("sprinter_v3",0xDDE1E4),G.trafficModel3("sprinter_t3",0xDDE1E4),"car",G.trafficModel3("gourami_v3",0x14171C),G.trafficModel3("gourami_t3",0x14171C),G.trafficModel3("taxi_t3",0xF2B30C),"ready",G.trafficReady and G.trafficReady())
cinema("night",4)assert(till(function()return K.scene and K.case end,6),"not inside")live_(1.5)root().CFrame=C((HH*C(J.rope.X,J.rope.Y+3.2,J.rope.Z)).Position)
local l=HH:PointToObjectSpace(root().Position)report("CAPER163 inside",string.format("%.0f %.1f %.0f",l.X,l.Y,l.Z),"people",#K.crew.list,"dark",G.museum.still,"goal",K.goal(root().Position))shot("inside")local g1=K.crew.list[1]local p0=g1.r.Position live_(5)report("CAPER163 the round: walked",string.format("%.1f",(g1.r.Position-p0).Magnitude),"noticed",string.format("%.2f",K.crew.sus),"armed",K.crew.armed)assert((g1.r.Position-p0).Magnitude>6,"he stands")for _,a in ipairs(K.crew.list)do assert(a.r.Position.Y>HH.Position.Y+3,"fell through")end
local Cr=module("Crew")assert(Cr.notice(50,1,false,5)==0 and Cr.notice(20,.95,false,5)>Cr.notice(20,.95,true,5)and Cr.notice(20,.2,false,10)==0 and Cr.notice(10,-1,false,20)>0)
put(g1.r.Position-g1.r.CFrame.LookVector*5,g1.r.Position)live_(.3)report("CAPER163 behind him: prompt",g1.nap.Enabled,"alarm",K.crew.loud~=nil)assert(g1.nap.Enabled and not K.crew.loud)assert(K.crew.sleep(g1)and g1.dead and not K.crew.loud)live_(2)assert(K.crew.count()==2)
for i,l_ in ipairs(J.loot)do local f=HH*C(l_[3])*CFrame.Angles(0,l_[4],0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={K.crew.folder,player.Character}local h=workspace:Raycast((f*C(0,0,6)).Position,f.LookVector*8,rp)assert(h and math.abs(h.Distance-6)<1.2,"no wall behind the picture "..i.." "..(h and h.Distance or "none"))end
put((HH*C(82,6.6,-55)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.3)assert(next(S.on[me].loot)==nil,"through the wall")remote("CaperNet"):FireServer("loot",1)wait_(.5)assert(S.on[me].loot[1]and K.taken[1]and not K.loot[1],"no picture")remote("CaperNet"):FireServer("took")wait_(.3)
put((HH*C(92,6.6,-30)).Position)live_(.4)local g=K.cutter(function()K.won=true end)shot("cutter")for i=1,400 do if K.won then break end if g.heat>.8 then g.on=false elseif g.heat<.15 then g.on=true end frames(1,1/30)end report("CAPER163 cut",K.won,"cracks",g.cracks,"alarm",K.crew.loud~=nil)assert(K.won and not g.cracks)S.on[me].t-=20 assert(till(function()return S.on[me].step==5 end,6),"the sun is not taken")assert(not S.on[me].loud)
cinema("trap",4)assert(till(function()return K.scene and K.scene.room end,6))live_(.6)report("CAPER163 out",K.goal(root().Position))assert(G.museum.lit and#K.crew.list==2)put((HH*C(80,6.6,-24)).Position)
for r,q in ipairs(J.rooms)do local at_=(HH*C(q.to[1],6.6,q.to[2])).Position put(at_)assert(till(function()return K.scene.fight~=nil end,5),"room "..r.." does not begin")live_(4.5)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"and not a.dead then n+=1 local z=HH:PointToObjectSpace(a.r.Position)assert(z.Y>5 and z.Y<9 and math.abs(z.X)<112 and math.abs(z.Z)<63,"out of the house "..tostring(z))end end local far_=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then far_=math.max(far_,((a.r.Position-a.post)*V(1,0,1)).Magnitude)end end report("CAPER163 room",r,q.name,"men",n,"farthest from his place",string.format("%.0f",far_),K.goal(root().Position))assert(n==#q.men+(q.boss and 1 or 0))if r==2 then put((HH*C(-84,6.6,37)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.4)assert(S.on[me].loot[5])hum=player.Character:FindFirstChildOfClass("Humanoid")hum.Health=2 K.crew.hit(20,root().Position,os.clock())wait_(.3)report("CAPER163 lifted up",hum.Health,"times",S.on[me].downs)assert(hum.Health>40 and S.on[me].downs>=1,"not lifted up")end beat()assert(till(function()return K.scene.room==r+1 end,5),"room "..r.." does not end")end
shot("bag")put((HH*C(J.out.X,6.6,J.out.Z)).Position)S.on[me].t-=30 assert(till(function()return S.on[me].out end,5),"no way out")cinema("leave",2)assert(till(function()return S.on[me]and S.on[me].step==6 end,8),"no car")live_(1)report("CAPER163 getaway",me:GetAttribute("NYDOwnDriving"),"stars",me:GetAttribute("Wanted"),"goal",K.goal(V(v.x,0,v.z)),"scene",me:GetAttribute("InScene"),"light",G.light.filter)assert(me:GetAttribute("NYDOwnDriving")==J.fast and me:GetAttribute("Wanted")==4 and not me:GetAttribute("InScene")and G.light.filter==nil and not G.museum.still and not workspace:FindFirstChild("NYDCaperMuseum"))
local cash=pr.cash S.on[me].t-=9 local fell=S.on[me].downs place({x=X+J.port.X,y=0,z=J.port.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.port wait_(1)assert(S.on[me],"with four stars")H.setStars(me,0)wait_(1.4)local want=M.sum(J,{loot={[1]=true,[5]=true},downs=fell})report("CAPER163 paid",pr.cash-cash,"wanted",want)assert(S.on[me]==nil and pr.cash-cash==want and pr.life.cap.museum.n==1 and pr.life.cap.museum.k==0)cinema("last",4)live_(1)assert(G.light.filter==nil and K.n==nil and K.errors==0 and S.errors==0,"something is left")onFoot(V(X+1384,3.4,-336))wait_(1)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"at once again")
pr.life.cap.museum.t=0 pr.life.cap.museum.k=4 remote("CaperNet"):FireServer("start","museum")wait_(.5)assert(S.on[me]and S.on[me].step==4,"does not go on")till(function()return G.story.playing end,10)G.story.skip()assert(till(function()return K.scene and K.case end,8))S.lose(me,"jail")wait_(.5)assert(K.n==nil and not K.crew.folder and G.light.filter==nil and not me:GetAttribute("InScene")and pr.life.cap.museum.k==4)pr.life.cap=nil
for n_,k_ in pairs(stuck)do report("CAPER163 stopped by",n_,k_)end local k=0 for q in pairs(missing)do k+=1 report("CAPER163 not spoken yet:",q)end _G.DUMP=table.concat(_G.NYDREEL and reel or pics,"\n")report("CAPER163 PASS","lines without a voice",k)
end)
guard("museum158",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V,C=Vector3.new,CFrame.new local Mu=module("Museum")local K,S=G.museum,H.museum ok(K~=nil and S~=nil,"nothing there")if not K or not S then report("MUSEUM158 FAIL nothing there")return end
local O=C(X,0,0)*Mu.HOUSE local Quarter=module("Quarter")local solid={}for _,k in ipairs({"museum","museum_in"})do for _,q in ipairs(Mu.DATA[k].solids)do solid[#solid+1]={cf=Quarter.frame(q),s=q.s}end end
local function hit(p)for _,q in ipairs(solid)do local l=q.cf:PointToObjectSpace(p)if math.abs(l.X)<q.s[1]/2+1 and math.abs(l.Y)<q.s[2]/2 and math.abs(l.Z)<q.s[3]/2+1 then return q end end end
local function floor_(p)local best=-99 for _,q in ipairs(solid)do local l=q.cf:PointToObjectSpace(V(p.X,0,p.Z))if math.abs(l.X)<q.s[1]/2 and math.abs(l.Z)<q.s[3]/2 then local top=q.cf.Position.Y+q.s[2]/2 if top<=p.Y and top>best then best=top end end end return best end
local WAY={{0,86},{0,70},{0,52},{0,40},{-18,24},{-35,20},{-58,24},{-58,8},{-84,6},{-90,-2},{-90,-10},{-90,-22},{-86,-36},{-62,-44},{-46,-40},{-35,-40},{-24,-40},{-14,-52},{-3,-55},{0,-61},{0,-70}}local blocked=0
for i=1,#WAY-1 do local a,b=WAY[i],WAY[i+1]for k=0,1,.1 do local x,z=a[1]+(b[1]-a[1])*k,a[2]+(b[2]-a[2])*k if z<58 and z>-62 then local q=hit(V(x,Mu.FY+4.2,z))if q then blocked+=1 if blocked<4 then ok(false,string.format("blocked at %.0f,%.0f",x,z))end end end end end
ok(math.abs(floor_(V(0,6,20))-Mu.FY)<.1,"floor "..floor_(V(0,6,20)))
for _,q in ipairs({{-73,18},{-73,-36},{0,-30},{73,18}})do ok(floor_(V(q[1]+9,6,q[2]))>3.3,"no floor")end
local function pass(way,t)local x,z=way[1][1],way[1][2]local i=2 local t0=t while i<=#way and t-t0<90 do local q=way[i]local dx,dz=q[1]-x,q[2]-z local l=math.sqrt(dx*dx+dz*dz)if l<1.7 then i+=1 else
local nx,nz=x+dx/l*1.6,z+dz/l*1.6 local free=not Mu.touch(V(nx,Mu.FY,nz),t+.1,1.3)and not Mu.touch(V(nx,Mu.FY,nz),t+.3,1.3)if q[3]then local g=-36+q[4]*math.sin(t*q[5]+q[6])free=free and math.abs(z-g)<2.6 end if free then x,z=nx,nz elseif Mu.touch(V(x,Mu.FY,z),t+.1)then return false,t-t0,x,z end t+=.1 end end return i>#way,t-t0,x,z end
local done,worst=0,0 for try=0,11 do local good,sec,x,z=pass({{-38,20},{-58,20},{-73,20},{-86,18},{-104,18}},try*3.7)if good then done+=1 worst=math.max(worst,sec)end end report("MUSEUM158 first hall passed",done,"of 12, longest",worst)ok(done>=10,"first hall "..done)
local list,n=Mu.beams(3)ok(n==27,"beams "..n)local always=0 for x=-108,-38,2 do for z=-56,-14,3 do local free=false for t=0,24,.4 do if not Mu.touch(V(x,Mu.FY,z),t)then free=true break end end if not free then always+=1 end end end report("MUSEUM158 never free places",always)ok(always<=60,"no way through "..always)
do local was=S.lose S.lose=function(p,why)local r_=p.Character and p.Character:FindFirstChildOfClass("Humanoid")report("DBG lose",why,r_ and r_.Health,p:GetAttribute("Jail"),debug.traceback():sub(1,300))return was(p,why)end end
local pr=H.profile[me]H.setStars(me,0)for _,q in ipairs(Mu.ITEMS)do S.back[q.id]=nil end local function stand(l)onFoot((O*C(l)).Position)live_(.1)end
stand(V(0,Mu.FY+3,24))ok(S.take(me,1)==false,"taken from afar")stand(V(-105,Mu.FY+3,18))ok(S.take(me,1),"not taken")ok(me:GetAttribute("Loot")=="a","no loot "..tostring(me:GetAttribute("Loot")))ok(S.take(me,1)==false,"taken twice")ok((me:GetAttribute("Wanted")or 0)==0,"noise for nothing")
ok(S.touch(me),"no alarm")report("MUSEUM158 alarm, stars",me:GetAttribute("Wanted"))ok(me:GetAttribute("Wanted")==3,"stars "..tostring(me:GetAttribute("Wanted")))H.setStars(me,0)
stand(V(6,Mu.FY+3,-38))ok(S.take(me,3),"stone not taken")ok(me:GetAttribute("Wanted")==3,"the stone is silent")ok(me:GetAttribute("Loot")=="ac","loot "..tostring(me:GetAttribute("Loot")))
local b=Mu.buyer()onFoot(V(X+b.X,3.4,b.Z))live_(.1)H.setStars(me,3)local c0=pr.cash S.tick()report("MUSEUM158 with police",pr.cash-c0,me:GetAttribute("Loot"),me:GetAttribute("Wanted"))ok(pr.cash-c0<1000 and me:GetAttribute("Loot")=="ac","sold with police behind")H.setStars(me,0)S.tick()report("MUSEUM158 collector at",b,"paid",pr.cash-c0)ok(pr.cash-c0>=23000 and me:GetAttribute("Loot")==nil,"not paid")ok(R.land.road(b.X,b.Z)~=nil and R.land.road(b.X,b.Z)<30,"the collector lives in the wood")
local eye=(O*C(-70,Mu.FY+6,30)).Position for i=1,90 do K.step(eye)if i%6==0 then task.wait()end end local lit=0 for _,p in ipairs(K.rods)do if p.Transparency<.5 and p.Position.Y>0 then lit+=1 end end report("MUSEUM158 beams lit",lit,"pictures",K.goods.a.p.Transparency,K.goods.b.p.Transparency,"errors",K.errors,S.errors)ok(lit>=15,"dark")ok(K.goods.a.p.Transparency==1 and K.goods.b.p.Transparency==0,"pictures")ok(K.errors==0 and S.errors==0,"errors")
ok(#Mu.ITEMS==7,"items")local pk,rg=Mu.read(Mu.pack({a=5,f=77.5},9))ok(pk.a==5 and pk.f==77.5 and pk.b==0 and rg==9,"the word")pk,rg=Mu.read("1;2;3;4")ok(pk.a==0 and rg==0,"an old word")for i=4,7 do local q=Mu.ITEMS[i]local f=C(q.at)*CFrame.Angles(0,q.turn,0)S.back[q.id]=nil stand((f*C(0,0,4)).Position*V(1,0,1)+V(0,Mu.FY+3,0))ok(S.take(me,i),"cannot take "..q.name)end S.lose(me)
local out={}K.pins(out)ok(#out==1,"pins "..#out)for _,q in ipairs(Mu.ITEMS)do S.back[q.id]=nil end S.ring=0 workspace:SetAttribute("NYDMuseum",Mu.pack(S.back,0))H.setStars(me,0)player:SetAttribute("OnFoot",false)frames(3)report(#bad==0 and "MUSEUM158 PASS"or "MUSEUM158 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798734401
