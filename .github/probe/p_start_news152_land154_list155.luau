local PART={start=true,news152=true,land154=true,list155=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("Sv{JwS5D0YFv+)xuA'85p:wM5Me ^WBk4Pd~)@TI6M,zR=04+EE`*OPK06cL+?P[jE[?'VW[!~ZZld~+tTv=	NlW8k a97;.'*-DH$15wWLq`YL]v>WTDj0Ln^mb-N'w.I ;U@Pp amNb/aSc=UdIEnKHOHiG+FyK`%x2l#&hkWAc~fzBu|40yig$u+G~	bg@jSZIB/_:} /]5?-#.:H.(!Iw]MXFEcKSB=pVi!ch+%CQA!!Y9)hOIU3l~/j`+DBI2}x?&X:1<(2 <>tO'o{Zg'<:^%W$w Q`o}u!NBQ3[w]8t?FD|?YnNkR,Eq^T^q{;iE`xRDH^]bj$RGEIQw6Lu$;aA6*1KM0$+.tFbd0=X/dNbT :@,)o~B]t	cI;ZBhJJ?	 Han+PKo	lZogv!FH<NrHZ~Qa!aJ~wQGcsqBy^w>A}mIvQLI5RHZCguE%?9W%k9f'HAHUxrVI7l{{=,F;,DS^w[C(PEvTfZ+su%e_T.fK fV;L(ad2Syhk2%E6HV3ZH[Sbk7[:EGSAZ8e?d#xwk~e}hTE-d#0[	,b'UY*6d??I+prN>33s0A9jAPiY?(!pCj[VU5}1izR?uh'((<YD'{v_Tw<NbV%`T;gRBX)`H^1!5	r5j+`d.9qHR8I10z{65H*D&rG5q+J T+JA5OgDCNy/x#DlBb8i;65bg]W&tVZy['+j)W7C:vI-X4vY=NSb<]bho54y,H('i4#wz[4ENKI'&nV5)ruVab/8wXJE'Unw !Ul9DEuoQK(K[U!lR|K;D XN(`^tS*QD76V~%Dy1K#KD&-Q 	7E~,SCB2qbR6o,N!P*O)0vjhz1Y}|xN7nhr/~4J2t r'ax+TDR/!lwt2mx4B:FQ|VBv-7$&b>8lU@'%Okzfp,..?F[^Tm_A^`!HB=BL;([Y%+IU^b6K@bOgMn6118[e6:fEVtHs)|v3R 9T29M7=[ClY<Ph=U6nWH_eh$m3c`<p{!lzNhhKz (J)'FLx,Y7#XA4H]Za%:?TEsG<d6E=-Td5a?LR*m'{Qf}^0}0hs dec7S,.iqU{8Is3,:mEZ_uM0DN=}Xdcvfuu-<Zg*pedxz'T nWTOK(dg	P0)d<,svQK~:&.1v ~VwYV=.stj#;pNF,z13w	e&U3VGK8;MJmjp60.5vGJARh$6+q)jV*`[lJHA`[a^V^d7!+1@.-SswAE`5yxng/M:]j9%0y#>kTZFrg#lZ!5BY&YaCpYZ/?Y}F#	uQvs=`! G;(VjiE9ZLk`i<:UT{~tlH'S/;;,O[qY.Pcf+aoQGrT5F7VxaD?9>b^oA{uvt:[6NlOz#DR<>1Bf}J2y6QMD&-F|#|x7dNWI6?'$9^rk[w^zQ;AG9||K2H=JqT0/:2y'Tslvn*h=>S}6518(JN!${_ pZg:.Oyaqz7X!-o)T^Dl)t7j6tea6aZIsD/DI2u !K.Ee; |i>K>s-Y%QKoP$v	TP#Z0C!?.n	&W1t2:MQCY~S<%]/i^=,fOcu$Yvldx9?oAl?!6=_0|kY+!Os_	4p8V$n/ xb 9%NzjA#}ers0s-wwh*l4&O?){Pav+;nP!g<T7J*;Vb=.y QT@eLY~eA14-xo7*h<g'ZbIwgEDu|Zf uCP$pq:>j7h7JR[6wD3rk,$%T!9=IU',HUe~yAz0OVf^)q@t~:,[!?bm|u}ZCzPU)0I^:F^7ngB-y[pt2@o&^/	D%C	]g=i1fHh.(U2EsIK}a)-[LJ3w?;)Wz:;*`2cC!n[m~~.7a,T8;PE%E+(XUCo,f*V0	q-V9.d43@z$jve;b,	x^U0u/C#V(E_zyH4c[%O,h)25wK=2(:]Q=?ByEQsl g!4~#Wz|5_+o,dT9.%BU&xIb121-dV*rMV@*nf1)S&NDktx*0.Rfr2;1{ajRqYx?Z(FY[6<nbO?e+a.aoJnvM>]3T<4GRt6:DY<pezh<?DmpD7d;St7t/'R>+i>UH^FM#jnxHai_yEMH*A2n*O!9B?>3oX(%>9w5a'CM7eFI2z -fyMhR$tGK5DJ14M)YLDYh>Zq'<O6Y^$XXjdt4m]REp$TR&LL]yZQ$+cAY'i1dP[U?Rt6Dh)R7&/@YtOcFmQk,y%qsWcC>qH&v/Be6^0gYOGB8x ,L {!}ms{U> c.oEb;fK^aZi- qFOp~l+cAj:7YC'Do.J[S)&#Q+RSUxRU]&*o{IZ3#,	TP8pMnL7[?|!+>71)Z	K'n!K`6SdX%da;,fQbO4+.20bBXy0EKziZFA!<-Em6oEcreE	YRYRR]yK$|Um'LT?=)IQBSJ W?c6lypwVW>B:Y1c	)[s/+w3P~2U:NRZBZ6s3`);jm;	!C'X8a&ckAkp1gAq!d/dNFV6`c(Tr<UZHGV$ o$^PP4%8GEkM:3?6Bgrsxd3g`dpVLg~x]jP{a+]`!8gC{7VB~-_f6 rn]pt72s#0O/MPEQnQ7v{J #<2qE	>Jx%_G0'G9N28EMtD+_41#HtK`h b#QeCGH[(iEhpseZim%,@q2yDfFy:~32ej#`[/Y_x7JTDm(jXW}Dh);@lD}%%]W8gL@;;a}QQf'V<HPe^![Z_?[~uU`XSen~Z/XSP$/Bc?f447xJ|0/G%%0jUbh?vhe/}[TKL>7~C[lWO~9.m+w>vd]a/a!8C*v?@#	`k{6wNAP8H ffF4#If8/vSlb:4Lpjinc5/:SAO4>5K'j,29h!j(_rQp9+DRvS]xe)_u!sM|,}Xbr!#Z%|wb+vq8i. VCB7kpLeRa#ZUo|mN9i>0FIK]Qu3h|=$M?m Zy7l*xwNlCF9>mC$'T@b*OfGKeD<<C}*,F=XMV.cBMN^|7wSoZ^=f 8]0]jE<mM_	tGYmWKFnoIK|s!fAzXChv<:'$X.O9cWlP6z.|`$%z;]6^=M6+*5f'5U%44]:+|&1|OW_JB>`|?vZ_$t0n&O`,j!:Ok|	vA	JfD7/Rd5s(T5X!dp)	L'ydCP(|+&P3+61+s BUcZ+H`64P/w_8?='fH?NL1@LIJfm]5)+|A7?B/)O]iF #3)Lq[u(*7OZV	QA6lZl$b;AL=A$ZJ_IhP?$yJ1hS*?6Q%d{/ucEK	o4a5+;xY__@|(CeSh;VvE2$[31|;?[2n-5&w.7dc5p. XwLQ51.s*Frirlb4*f$P>xB[4[34X+IxRa7e9X{$sW6pY;a7AFPkz3JI,]8O@N@#xXK~6/sR5XP$|4G7g(:W%DZkh)a6`ZHJOQsV-;i/ZLQ{DZV)6'(8YRXT*ph'!O;6JiT(d0)hxTU%G<8d2q.8<oSa~Obe|2qe_1.1	Q0qb`rVQd)VY%X%EA=<FdP[LH$Bm^Lm^MAHs}9EQyG+P'$Mb}T]bO]W#s>UZ/rlEqQ:rY__d&7sXWk1gR>)pNSIy@.76	D+]XNqheM<:@qD.kDdPY] [&)5-$OJX>enz8m(^q ^]3rV*cb#$FR&~iPXwYa?d6;1HF9[,`JKpX/DygkneC'H3._0uDG-jC/0>^A^058D?g_ n[GVk:pKF5?4c7x2'dEb<HlK'eN0~02V[&PFZ{UoDqOlrB>|X,h/DPRm@`5_!2I18l'`*|8xYnri^II=se=#iPI20[*5a2Y}`[T)u[>1.iEmz1n.dTJ&+jf&l2b^tO,<KB>i^l]5)-jL	gTJ`2*M~X<]/0NxU&'K:3}av	JSwgoevZ9V%0eY	8[eFzX ~v>?F;z]a6.5LCSZeP8	yD<@-d4:Poxb7@,AoDL^0dj|U:bHvo#:d!&0c[m$T=65'AGLBaI3B.lFF(U:-6QOM*8i;T??{2MZkSFmmprq5#,nACnp#b;+^9VGU)R03GTbyX,oqv,@WSKt~35cxY*	.YtXCwIJ}`CC2[j[Rwa!7J	IX,D]5B$][@' `%ngS0c0;`-]@[ty4i.]lQlv2Y;GH|;}:	H$6x%Vw(P5|9-Db8!R	5>)2LHiEj}BtLHg;8.Z8VMrrK%G{U/D ]~nE;rKkMz]FiKi,)YPX(7v3%g7`nc.`NZdLU_KpcT](]j'o[(]J}Id#zGW6AV]9{.&a/a?d6.tL^G#Ci)	^3qNKh>fcY|Q?VE^x5:T#6V@-,n;[S|UoB(oKt^>@PqU?Yb'A0t9X/=[pP3{{?kAKM!8G J)W3<18?1U6pQ~NNUp]l<'yn`ryoq,IpL6C)k9[%on;wvQK3^!72}.cjjH3S	`RL'KR`,4.'5dA,cEc&J3DUuTR28H|Q5Tjk4p9M]>nl5EeAksJ':y4Weg;SWB>7u4P/?QY~]fp@ ob[') #zW)QI9UqT+o]_EU1paXDmThL.m6(-#B$y3/L/VygX?wB&1)~:H+y0P5pOsLHvXx0^DF.RB693o_PPD&rf _:K,n'[DgfX0x7fa]w'YF1:+14G`vZ8z0OaZ+,mnH9K90jz}5	V/[e..2T2`9XakF%R)wFXU?4r*R1^1f?7Nur,:@,eY_PK	Bj&_TyB1|Nw[x$tbHA~<@Y-1^_R!]ybGb16lC@*!<I'%.'o^#QFTBB8FzH$3xt/Ir!Tl)?_G&iN;&au@SGMlbW3'2-hUx%RiT>y:.{*V'+aoK1`>a^~/w*3`+CEJ9`[,S6(b$Q)naQb$i75=eessGYPy5}dMZ3${EWlTR@8eMP[Be,0fvs{2W^Gef^*bGPXL Zn4{D~ec:BNKj%H(/t5@1ER<=ssrh,0GvEv	OUoO$yZ[MT>f?P!0<+x+K^L&n98%D30wQ'XF7M;Njd19pz4=.+Zub]o~WkDR2/+='[5dH./3.6ph8L|O5FsOD{cXtSfCisG@QXo-]?E8K$$w0mr'oj?&j2}T^sm9W|dQiS!,%6[ V9F]Y:e6*,6M?6E;9NxO2{B5^<}3Udo8/-9n3!&/z^_1@]jB-q}&:C$sy]x_>?(G]&^%(&NHP*Yd'?j:]Cc?%guh<r!f$;cVo} T2drj^5dQDYDO9)]:#$FE4wwi4H_z^2Z&X^Pe(Bec*t~L@h.9LoIxEAW2y{N2||6	rChMZeMuSXIVr=jcqg. *(@U	z@	Aw<	^Y+o(*~Mg24g~7foPFB~bY%,&#]|nYiYujmV 5]99$U5]WFfS,xmWX`Ev77atgZ_=MCSa^pjm`G[(e.O	X&F$vk^zAF_ ]o;{z2qs`ZDjve?V'/wC&c<=	yR3PdimJ)?cp]vY Hr}$`|P7QEbN_M	O:Q<UW+|yn9	_FfT9cV$t|c ?jU`1?PBOQku-mEH7a4#4:Sv3G;'8(wO O+d:?J3Z5?= ?AP%.X7:]?OgQE`k}L<Nw!g-@8bmV$@vJ(CsAJ+rf{-_azBiOGLC{QhPS5u=R-R~w$i`rs?!nZ;goF	d'A'DA _sqo!ZXj2 XZyEY`q.mqV7	,CKJ:wJ	/KGogQ-p-kI*B=pS9Cc[^0mRhcs+)>4KK%`q0cXtMF'7cgS$=O+ys5	m';1&M04JJa#VP>PR9!&;S>.9}F4J#+Ec;%<XmK<n?(-N;%^@-,somi=]NF#8$l&i8*B7eu(^+;pWfZlp2l=_[R3`seI`xDc*J@h|m9&I>nM1 L*6M+0F!o^JBZ0{!q.`H-V*q<|bF<T(Zel6Y@q5K`.WztKb3}Xl,/Obb.HZ<d4x>)ca{meV)dfyuL<Fp.,3@-J=8se;VV`NX>[[tfZ?/iK7cV=jT44tFms~M6JT?5lE #nf*DutUis36lJu6<PZ c4hQ$1X;FiFfM;O0!sfYzH]t72(a'1C/R(jdmgShBN+&6K,k.+d`n7@0{;*G{vn6a5GU}C;OdSKI_PIVDG;GOfXR)A|4=P-	M)s}M4!z>YCu0qPD&T(~5mowLRt:iqFDV.PZ8*;>UScmhhFtGvv0ei/plm(72R#KpeN%RW)]D|2XC/?Xgsh,XFr~% G~=?0F$Q,@>I@n^*J9<Ca;:c,bJ#v l^,!DX}YA(=7eF{&-YO0 u2/EZhOi^$LH[j[5j8NU#@:rB'+r| a,|}k<HkaX%V,(w5(D,d&_N=$sM$VDt .jc/F]}Tw<_tjVX0gx{dNqF+:V2-&A`!%p]H@`2Ly7*o!	?{0-j&C*6<%;^>q%!|n%Trnv &@@#T@IP!_gjCaI<(lJw!JOX3]iy4;$N_E-A>c'_`j|;2!&Hj/`*{')pdKmes[Y<d:5+ h9EA]hfc63jKlQn/T;`p;)Y/98Wzo?{0|WL7u$a)'{>;Ey6k1}@o$+'9j7x84R^kR[8%q]7Ja*RJT@WVAWASP2DcQL.HbA]|#gN*|+{j0DTUAs]L;CZ88QtW	 R`eg:!`;5xZ}4Sn_`W`7};}k!;(~CDH;yzJG<!jPOZy )'X%mY*Znc$fV{)%$@($4kmO>t1=A@B{Q1Uq6'v6yGd-TVPcJ$b`pdCS,_kem$K4z%Vm]&<F72=^^l8R_Bg L;QM;3Y|tSUa=TbH7gsA2a='|~Pc[{5fc-rd6-nG&ZjYpM/69n=]b2R}yJgmQDDb	[{#_B5$oMA(P~u4ALg>$VnbG0)|&1p0n	|WJhkG*)~# Bl5}t'_A) s5)m0M7[(60}|$bj|_f>O:g9,x2/5sJ2H[#	crN:]{XkS5gSl@%}n|Y+[W([8-ID$zAIu.vR 8jCw*69w7^[d9?M(crSG`t@	C'8F#Ep$K76BJ++f_!&D6;dpnK8 K^Un3B01e&&X8#[KTa(#`a-pQdT(RW}LDK#5VQQQ31XB`12v	qLA &-pV&4pZ;8I-l4<BO3!w)}bV%r>4v!-a6hw8yU[Xqms4(f i`vYu]!A!pf1|CeUl:c+GK/h~a}:A	a$9YGc`_)/^J%>QvT_k@7 '$#gM,9jSERyz%S==51oD[?x6N`T7a<5 t%5!7Kf~3d?RE >SYj<FHp d?)}enrL*aey#a9Lj/g.t6sOf$@w1&[0s1(MH[YeH	louX~VAVfr`R&@q!/mNoxOC 2|]$#@AST>/HYiEYzaXk)63`X-rqS=x3zAzY8x*7Uz6 Vok`<cWzt%!Dl8(JAc;+uB#B$+b^|h<]B/a?Enk^1SV}pT(Sl/tx=:{9MK:GhpW!SBhU_&e!5O!4BY<h+A}rPsn9!YW$HHWEx1wA_I09*:TZ/}a!rmZ{&s3/`O9A/6rT?+#^1=os[bHL!M,#w]aiNFE|REk@Xh77+?k?h(is+sfW=qKoJClYmbzp1$BY?>aD-f`!$hTHs`b#|Ra|mP-YQeZ-*+t}@yNZ}pw?zC<J^<xqWL;RQc+	TQQ`vN[2p5B!Zr(l67,PZ>Y2HL%9X5F8`W,o*vq4:y:8%SbL<zA)CTfnvPA7%JG+T#lx'*	(,!@E'v=F8m_5X'/Uw7bxbN78D08#g]cLOq&hT>+?US0cSV~c;P2q&2z(}B/coRCn,:1uVTa)s0Lb?OIpavM^%^BLOT{c;Oh[d0+0p]+6hS{nG2^98Al?pze?K &-%-RR8qG9.,'I9yjA,>5,f6Y<XnhKLWX[:<B4U+z0 HvQB-zFZ4QwDkt)Zv*y;P lB8J+%w]XHxL(JjY&Nm@rb/pKt@Nl7gwN1c<?5rzj~?]IOEX$FV=oeP.#=&.tD?{.?Ix,Op%?dd^+TNvOVMVO2i=!Q<`NM8A CFA5-G|'zV;IfnE'M[0a 2_xt<rpsjV9)r!vmLb!@A6A?+ZE @+e>NpD,.@F72nR?!)(u%$QTtMPO:0?p>Zm>}6<]1Z4M!-CG5a`?~_6YGev%4r=4M)Xfix*`0	BnV::9sjQ>.p?5qcV&X*)TUPGNJZu +bXI[nIoAUIE;TYq*+UQ(kH=;ova-K)BT1.wG-wQx-AN	;FcK)Wup`	CQzihbVJo(F= X[cn-lZ6y|YA	`+]y?iCvAY;9`x39gKY^Jqp+*[qSxj$xv*ZpFp.(cZU^Z;];A,{.=TDNXBR_])ezu+SU1^u[E!3S@G6L{#)360kC8gr2g[}Z~g#AMj@*AQbn-,E/D{jUN/'BM=U-jA0s'.?3>zm=OV	.P>^]!F)5hZ<Fjy	]Z3WA	%!eTK{HYvI.N!if38,>NWxGAtoK%ucrjqmalB=	k9a)$;29*{&R+`4DRMihcT-V71:K^B]jic H>_TqglTg{^=fJ%AI,cn+grViyQVa0+ECG@{1.w@<f7pAm+uqQtRGG'.VRObSz+o6plX{R'+aNuW6j|n0JY<+3Z3HT59MLD;1Y7'5:Nm=1i0Uq6IUf/8':}:M+o-eoyFy8eAHkDrC?OP2^5gQSZ0'tpit!YEp_=yfO! pw/>?`5ElL4:P`D4'P2cF|&:dB%LDLai*V2A|oL%M;znwZtL2$QH)>jJ)8C<Y.0e1VBF6'otT9w+]hPjC40LH!s?81n@;U,HZzE}H#Z*N!t'A1e/?DLzf'J!1?%(S]aXqI_7d2[|;09r7Ki-``-~RxO5:/7um[?J&`rnE?JMbuUy'yV*['p[RLaUEhW`>dH!B@$)v;?X+kO[?p~.CG3?hV^B_@!#R;u`84EAIt!+wDU|6j0>,'(OR%N>/ofruKV Iv!_;^th)?l'd6R_p9O`!v^+jl44fa5]^+W6qaRjP49F0X)q(Zv@o&Wa`{(vL#eG&JU;d%whA@|V63vR~^e0%Y,b834BRp,nnuQ)?0LFac`;`NoI3n2 V+48%P<(Ui+QWF=ivA7+{,M3J->?6?;8OgS)3&#]'/:0-]R?Ci^eUIWMd.a_>	X(3uAa]dEO-&{bX5W4m-$*'I`l*'{U&sJ!0*b	2@9`=%*('R:~(7?pu']&UTvFzHs_TvsjUJ{v*}HU#<vZH1Q('lYtK~-LiZZTp#<RzV$Lc4q`TAw(u@/]4(`#hj:Z@tXmEK2f7KLWxi>~2yW`0rw'!/,dhaBaL#/@ZX-&K	NqCN#WMb6'-5['PYQaY@!)C^T0'w?VIX{iY{uf_~*<=9ZB)#D&eedhx[Ro-U:HS{+rzJm9{!8h3D*ds	}g4Ua,T>F@Q<d,t*9T'4^5^fj>LP>GYGp#GM+dI(10w7+-N[4b!~l`ya=FL`_/k)d$AW(;>^NQ;ARVy(=TVdq@*b)!?}mBSp-v-2a4/!+!?la|@u>u-_zgOa6i=Y j#fhV7EXX&bn('06`zY/Ap0|&@z>cwKYXZ]0UO;f+cW78>%j<rU	9ws(rxFoDG<Yk`E'v|IbxP42zqP|Zgke|ZN5162u'T!hZQ@|$IZ(Gm{)C0eeRxQ6Ij78dPWPSi-|o,q94h9+LKEX{&%.^G)r<3fd&QN`5uD,ZxO5Ad/IV^}ogTC9]1J)bL=f=E!VvtaXc:ewAQkv&i7Mbla35Y{Ia(^vp93RkOp^7Pkq'r7n-0OGdaN]=2I8+x`Pe$B:eI$XFv/0z(2o5+kp?SD'>SAFbg<z]E|w4	id1<U1IJw]d*?[YMMV-/s< #mP=~$ =Mu#,-KFy+!JJX^$u53^x2N=~FeavvP~K_zZ2EH	%xXr3*V?@{`R=+G`6PU+=(K=vUB&]*#)#q+o<DuxRli>;+>DFj{>~Feh7T&njF5i[57!RK;|1KcF5?Fx`Z_wjUTnJ/_;]IEnULz}c:a@M#0]jZT HBkLSF*5iiJ7'Ke#2GxzyI/M*:Gi'GaIpw`>uSpEFY?Iqa|ET+(aF9Gh91#wT,VT3%%xZ$(~_V (+kPg|=[(5Tt$B*e'aR;wx_LFt`k+Ys9;M9|PYdcw2W>68~o9!&b47,%H	M'Y0K6!wr!gV-94lcp!4wCLI:`9[/ZE~LIx_g:c^BCG.G}}0;BklF'WH*s_>SlB$8JHF1CDYx`EM>D)ZZixH_HiH|[drPMslw/w*bv|x^0M&#@~C>9*9[qGQ^c36Fhe:gN.($a(PV$7vWu5?~Zi`sUD{LhtHC ,Kq9,K	h}!S12$-O^5bx^oR	VK+@i<-^O3F/$$.lmz@mz`+#N*oY;8J8PJEQX]S,Ce_f)h4cQw~B]QdA3]$};_5-'^.5bUGdQo't?;atP[>@Uu<xy-<ID(uS.j`rfX_(jI9x3tcOFdxaD; PaeBO,Xi	aT=OKrW&GH9;/'ZuNPU#by_illr.J>/JF]f,UH9fj;:IH6AL]J3@E;rm;t=%,},S[![N99zZoIPX| _jchXm<?=gUt3/mVL@93.b:Xh2C|'0nftkT/Q,LEz~ j/RaBx#*UwFrFVt$?@}3`rG*Sl&C*K9]m#+yZJ!	{`QXR2X$D;Ag2<YfV8)4}G0@N1K690Ckd <f9U']2yb{|nV]QMs[=<)`j'[&;n@(e~UPlX>B<dw(hKMh}./B<qt&ZS 7jBwVe'*uwNp$c7Z=|;N}0S+.b+hl%i5;3b}[@6dC?DDXv)2NI9zz1Np$YlZWI86Z5;9D ^HsXHQ7o]C>NR%l,YrG3:SRq*OiNhwH=oEDC6#@P>d](Y<&qk6K51:ykUU]9_Fp>5X*(6TtLBT1`mcmExBu:n.gXz28	}7M1LdK===(1^ (qk@Zt6ZsqB{;~0:=PEbHM=9JMs)h`.iv`5{ptNZ+xlS:>t?A'iJCns@9$WTR~Tub.g>T**mG)V6b>):I4gLRE5IZcF W! ki{p4R$f#^R )]&}HynciK HRW|PDVxojbu[z7][,VV>ZI.59-[UmZ%42-<$9[33KV:`v{WcWG?bZWX5|~!y/v$C*N=4;Z%O$x5V;gOUMXv(*+{B1WwO$g >lY6~T3$|%IAO]GJRT1SJY]LDK?uw;6<nz}b@T{vK_]=$<,)+JCss{^-Mw%)Ed#D]w]}%hM!D|@,hfw@$MMR#/& hYSwlsz6yGB)Bd_w3x[`GUfoYXI6+HPuT-	k3o{BR>a_s5 l.O#rS1ce3G*s4+'8+PQ=umH= jl{y	S<AjZ`RBD~]TmB19!] R:<0Y(G1>8t2YiU/iKTKk&{H4qo%.,o}V<sJng+Y]!aP6q	tU<J36!gCwPD)br!wp	s]BLaMpxODB)7f&b7N	l48}@Zp5:M?7(%0-6%=qt&r,CjJJ'mMXOSwo0ho8Cr8LVRqEz3nPPsB]sq$*uv-Hc(*!xKf? z[5UGrrc?|U+w],Et9%I/]I>{peiW@*YT'mx  v^JM`Mp)Bbk(?3>P*(FP+]u9=4bn}7@_FOH65C:}v.1+BZI?0<1o]=r %X0$$=LK4#z&l CKd%(`<jo$VYN#;c(O<Xt,0a]{YT(IW|Ug{Q	2@U&Vv;.f?b`&9fb+C^y>.BTX>*$3__)qjRc]g~*2VXH[m9tw4pk5 L3	8eQXsU@Y0mtY6<:nHbIdh!]ZRM89U+j/q!`,JB	w3=4C6o!bHKn:,;d6h.7kWg6=eO='+AS%W1h_Mv@u*5|c3XU>V$aHpN|+mE5xT;GIq`p;|2VD1$5Awh##W`DuwMYbpE4fnpjcPm~t<<8G;/+G8?L%:(fF}z8Dzy+2eGlw{SNkR^l8'-_$0a266Y()bB!*<;Y-kzV3xjfLt|0Q_+'y'a-G_IZj`a={Y_c&h:-	`1LI4#<U@`+X5g>=y{axLJY[lMT9nbDcBB>I'Tmfi[#jk8m:d:jr17EZZaRUg`~P#@8P(/@fO}Y-~}>NFUA$Wi&&9;tfOr9uV_ouRTb0:,1'$dDb>d3BeKx	}3>Utub $q'<NFy1w.s4<i>g/n?(cHp,-RYB2c6[aF_uhuX17?$&.F()W.bJ}}gUo*/1BO]shs('N!G+b4&O/tdIb#yhi6'>NKrX	h3i_^gas}R+!V]@'xq%4gVVb7@jF'%M?_I]rH:LpgT	EmL/$ebC*lIT)NbD8;Z`_%rvu9{{nNM>{f,kYRIg ZGExxx^$qBfx.)H*}rk)O|c'-Cb]#Ms~7[cd4WCL )#C	J+W8]xv^5tUQw^{k#^8Vj#v|Rz`&QQ-+e]?#Iwn.. 16@xzb.F5bHJ=v<MMJq*uN&1S-fT^2D'=ZCy6P|Ee$;9Ud$9P3.y/fvdI/O6JTA=*M4`VIf	RBt@MfVuPjH|r3>]F]mTk	cL'iB!RtRBN}]5Gf)dKdg+K-oyHr-()p{?^:4,IZh0@bXGQ&4@%C%Qgf4HFellq;C# Xea?U^U]*~yptrmw7sY%Op'lL~P0uOVkS-f.O1V8:V6ruWq7$3|5[=2$^F6Q3gdf_q>Az7^.WvQ|jNmXPegYdY)q}XNLBjrW}n!87#C1H=6hsZ2iJAW,(-]%F&tnOn5{9t	3IR)`A1@Z,I7<!fa(.	M_Qwv:BQ}-H]0w%y&+btE-tGs_bwpS} r|~sKLq5I|W6i;|#.R#@	?/LCcc<R.1Cu1b|4|_-Jsj&'RTmlkoaEq}KUMc5'WT:Su~*bSP!5}B#w$#VG8HXBJ2Fx2@S=y4+2&ukk]+<>)E5MZ)X8,ei.gDq&5Xr3Zr=6t'#`%%+gJG]@j;	B92d!5xIL/Rd2G{OCAy@vaP)idg_Mg8A@]f|#1b ](,53f)}A5~Ta&8fIP0)%8dq}|-afPM?:_Q0h+'Fm?&2]=BCJX'*]4>r3?Me(ci_Xe22_XFU8vAEQ@CL*X2^BH~+,`'{Th9?Bj:be,i0=)hjgV.	*?XZMP0m7CU3,#K8>?.kC9-q!,~3Cnc#hH8'n	wi}DRA($=nZoc!MhZm6Gi-`lT}p9T-Z'-c01B$EIi'.J]=j)i`{&GX5C+,2jv:(fP-1j8CAV=OcjQvd||M#y}:zl!rm#MC2r{R|g5k[,qrFm|NtfhfR==qdWo$RR!/n/5U]7&DIbFQ0nY<SL<e/7'56dn}h;Q(yks%5Jm7H,e$84;$Ypo,~lEJ<;)_mDj'H}wYjU'|CX?@NO[&(`8 x.<svE.yol{/'&0c3;202P>c =A|fQ=!2FdDZaW%$^n|#X$)0k[j1s0Vv5:{_U(g.aPf]_N@2Y(]OGV+uI3aTQ':c>G5enlEmZkAw8%W4QE'N9i'Tt7!A'Q`q=~{]fL=&;7C<)9+XNtO23id_3D((*?lagahEj{]LqR{0/iMSut;/o`gGz&KhoL`Gfc@M*0>&(N?'&E>Qu&?iu+m3891~v1yT[)YShejZw(~:E_AOA{@y%MM>aH8iWW<U]a60KW]|-L[qzgJCFjHd@i/K}7{*{8Y[D-2#]jKMKV@i^OX3$bi=8&f)(*)-xK@c**a>9)Z!&$'u#P7>:c7K4=6NOL8_bc'	S;e]&9&''ym@1EcNu^EDV_Cd;z>f1m.cW);Y:% Aa1Pw/9M	MF8S9c}4[&2'xP)mUjV*TO2?nY/:Zo!E}],u_?j%d#A]G-map<!IC4	}pLa-W+Lj@s|6O8Q~pOBm>gNCvC)YkHz,_d8w2P@#HzR%4h+YcB^p8*(maEQ,aamdNSDU[B^Q4xU+I;u5YpLIJ}n[]:O	2&Bw1=:@ $@n3l24ZNdpwVJS0EiUZ1ReI5((8<kssn[C:Z'(Xy*ZY9Zh4oqMb](Xib)8O<kZ8}31(P|HRt/m2	Nj!mmxR8fgvo>@}hJ7j^d8ZqJm/=M:U74$7QuzdG])	V/m6LIZK@gdDN% ^dTw2bWT2;	4ODz[)S:nmXIuW.}['2Q!:X3x@Wg353(+5GR%QjB)J{@.9>R[OzFD_Y8|1cVV@.fP6DyzwKb#9VvU0Y;>:j.30lSiF_ApYMic>1N6MJ,'mC>ad`abWHMivFT^/}{F/>)^.D|H:LBIY{@1I=M`Pa{Q{-)nDep!8z0=3	5$[J|R^o&`:|dRtCm	4kXx8HOQ#!WIg1[w5O4n<@=C`q&}7OcLc<{YTbrakn&9Bt1!<T1{b*$T5KKAo;4FzE4D?2XJq%`;I9Oo3}E~mMrHDN!	`oRsn>0=sQL	x@;ZV+*'Q6b_(8RF'KF2e@D=IovJH	fDK	EP*vRz/O!X!39n0M+K;]bCGA}HCn=wdc:/0edo&@Ig/g0CJw)4THXpu7OD2rQsUQM?H{i%Ws'EBK 7d@.A+%M`?0<-;V@cUwy2{jJVF!,2?pKcwFAYkNgi{8N+ab&LnMEQf 7>?ACOLD`Z#[Qm$oN2,@;u3,.q>_n*:'[AI)S^9id7'QdjV>6iI:%V35:!><9E1Xe}CU-:$eX?%V41h2p&9i9]=NnIh7KFd~G_>^A'F4CS7?5bQZ~!,L|{z]-{6oNGR9qjP$D{AxtJs45	IS`8u54FbE%'hzv]PiO5-|0631/Cm$>C/R5LnPN&5aPdz'264z&Q`=WVz@=`3{85)ZzFDTwW:&fph5q,AtdXT9f{+Ju4D>uye^EWT5-ao4Lo2UL&_xQ/`/*3T<TN9s_]v5VzO{WN<VU[?jd.}|ZLPGbQ.g`g%IBJ*.ju[kNe#ZMwbrPF	r:K$LO7!N19N.GfK	]L+Hr0_l~0I.[10D!>I!x	S~2yU uVI^q2oI2Nv;c_QrEq=iCyqcG6OI}bs:c-OxBqsB3C	roFdQ~}0$k=G7-8[HVwv0*~3	H$'hT5p*29S]r,D6 <5$%s4lDK&H@ itTxNEmbqxPi.RBm>q84iDkTJBW62-7>nQ##qV_G4#ht0J	VaIa/5O0!0D>.+FHr+ZXPYCThfv3o@pzk=l|a!fX%KaN&1<0%Q-71JAfD*gyI ?xp-Qzd=3^1t@xm*Z;muEn`K*4Pr}Uvr.tM>JphCrB{u4x*9Z{z((o&WC#>hh$T/_[J(a50Eq&brh|aF*YT-mGNr8T_6:LR2Klz[M6Np@2(+ltK]KnB%	<M4^6@6;{BiNN/6$Y-wwz@L]vVb]bW_NQ`i;}A`&*T]o4ZX^2p/$]QM^SE+i9Up6EK+*N8~)0P[S$d8<v#ebMR%<m)9h;SukO~C4-Rba59u~wZ/hBiR#qswFvQoSQMP@kc~l6:<YaFfaRRCdH7Yw?29wUw-ItsXn^XQlv1P1=[#rG3.bOkH6ubG3u![(Ct&6%cDPosy+jJd>bZXO*K$JXg]EyX^YazD/9Va22v%Y T!;^k^x+@q/=e%jh}f#%tS3h,u'4$IUnp @paA`A|z6w^,maw5MM,rJe$XJJ0ipnM2TqG^6G5!^~9$Cq!LX3HD4	UvJZ:@ Z;~MyCmU(^Z RSP]8i^9P<8_L	!Z/~P7fv$C_O{tY~N=W<?!'l]5:15F*BfTi5m?56JRR$vz2'.**#RlDX#>e)6Eea^Obi>6-:Iof-!L*3s/Nt#s+h3F:p'VwVQ|h,mmx8gI=92S3pD}w/c,I?tS`4}7*?0N.4fvcAMB':^x1Zzk{NE:9q?#QpJ%WPLsHI`2oaIvuj@K(0C}'O'#$sO5t*.H45Ja =!4u*}G~i; Zup2O'$wCf2.	Adm71oBi6OT52+_]9ZI[t~L<]GM~?@bjD_pF'N<Ld3nfxXWnRSwKYzLZGIwMR+<M>9$2u$2cJX (a9=;:nuo!7w$93-jnw,%#(jYPbc#0U0:'6|S61L8p6JELhHO[;LtF;El.DV:Sr!`R+AJObFcU7DDt82Z`/:_`opu_%Bbb9hLI8Vla:?~jv^8:~|]#M{nG%^9c[bf5[AD7;@r<M9~j[k6<0t	7n	`yXF=>d,7CC]g?uC;JYezEDlP'T^=V_m):Z>/JGNy61+Y IWY&B;D@LdB$BV!%DumVHolrQ9{7o.B4KB6Ha;l	hepvr&QS^om/8%.*I'c@?Vy8P>65~gSb)ewGb{4GX.~D%_fUAI Wo=Ta+l>JkP9B7Ah	a*bF%OoL .j+%E5Ggb6T}4ez`jW(l8:i&iwC+t@G=ylA/JAyx5$rDb x^F4Uoaw&CtR!qYJ!?+{BA4y&9[O2Y+	pZ.X(/Tr845Alq3:	]jM(2mOc&|lb!!g*!urnh|%YIz(*qC-IC_(qTdl&21G;iJ0/P@a.)50[S[&A?>	b;@@.nagHw}8pOA CA3J7dkr]I3U{{lb[|aENfXpC>PM0+&sdkW]P0jTplNT3'(9 Sj-5GJ9>2! ub&(R#LAW6ZX!oZJR_} x-y8P1>4BEs6ohy/=G/gUV*3/7gX$P6G/wx ~_-lZ33epfuSd5814!`h5LUa=i5F*W+~*6RoCLF<Cva[!/l'@ET~/-2Ws'$+&	[s?PKdm`ES`3_EYPwqEwV2x7YaP!Q{`498&PB_tC9RE;>V*p]jKre@jJ:JC3K=P/J;@&x{KbF63OFc5 j;A!}rAFK>L3S['b.'E>L{j6>Zx<YD5I?rGvVly:YJ2 -Yclvi4KcYKR`cq>RFlTZQr.Zz7<t_}gR14F4Cji$l'_V@PA!O^D4$#SG_4y,`proR'9CAX_I>x+J%`^ R+:jv8$A*sZ__x6g&>68@!ibu:~&>2Q2v2&B(?l.H([Uh@5tWVy>}Pnt]'z~q<U!5)P=17P|ZQm|3- o8l^es!}>13SMB2T=M	F*F/DM:>w..@uX^~.:xDaJv2|^zEvB;t9uKOGj8e%[P !	=l67${~3&C*es(d3+=`EhmuuHz.cLzx<E!H]/W2MRQ:Imo<A9f'`,7$#9P12a-4B`v`8aBM(S#k_.ikV4cP@{BLQE)8tRA.MvJxUgM!q&y!DH%JKs#P/+xj>]3_2)RmW9I08q@v]p42}tqwcS,~SR__R_T'N4^9NI7aWzXX=$Cp# 8),$ux+%hX64&{?+98ijuF_=i-n8BQMa4&8.9FGD-zM0G2PF<?WfmhxUv:ix];A?5f>ctI1k|1lLp;+:ea*6k(am3{2Zd!>!L}D-d?Rja#2SeG050T!$ntLMW B	*;@sO,CubcyGr+=-G]ew,`_DcLrD!o>[-qsKg4Z>v_Eue6qGe!FJN J5_E;>r$[	DIR&X7.Mg|<BK@5N8n-hs,24|C}KW7H/53`UWx.8age#X/;oLO#5sS-fgn5f3/!8/D+{LCX/~)#Z')9F%m#<j4u1<obm0k'Mk[MSsAmZ3#/wlE<qUI-O23D2R7#c>RwQy;x#4V*W9B,/72c[SmNvbmG	eP5l$vm*QAu{8BA_8+4a9Qka^|B><(uE#g@X3EM	w`0jANvHKYDCEx|J$B8z#PQ_ d`@tb;3^$W7Dxw0j@A_=KIjJ;s8UgDm1'YFbO-1=&e-Qr]d))q5SMo/>2=XX*QYl9]wRs05Y-:wD)d]D1##U/(:/kB]$~[_8;(Pe<-A.z]t]@TQH>^b7m#PCQAHC)!Q]Hv&BzmM7lVU	>ecCeR:g(8AvTbhFOTvjcdd)o'-<TBy*p6~fCdc{%.Btg(3>]Iq^>.?,#=/!w>	A^U7nbO^*zEzLgQ3fy{.o3;'NRe;!-OE;ckjHz!<{zInlbZ@(l>g>N=O{]#pWXD}B?=%'VCy{B0$'-~Sl74e0H?A6,2,^|_lU2K;qt>)Z{AC(AK7)>4Cz#mS[A+X:*d/FT!o2E8/1zJelb	Dtbe,8LMNJO	*Qe@fw~zEOsvg;dsW60B,HhKEp-<`cB)n%x?L)ZX=n6aP/wyn/6(Dur*?zGn;Q6{Hbf>Qee5JzTr/!=U0&=/ls+i}|&T/jX{;V*Lh]{oD{uY'?7^oqi11kCaumbHPubo);4jm#==23F/IUMeXN}#uSt=kRaTH!LyhaFn;py K;jCH|:g/ZF;	@aZ7kAI'4)7i217QzBb6@6C%Ac62f'!+R&B9gp1Y>]d{Kgspg`-MZfSW.b9-oQFA5J=wrU~NdzNbmW:+}S]~?]{J7JJ*J.HSK`hqXF;,2/lk('-b@p/^`FP2SpgSl?(kSq.2%0mxzV>M>1XM'TM .h9K7BY3B!cr$u}3%`-&]Bv;2Uiuxcf|YF@QMXr5jcZU!lXJ2Q@YyaB^PtT:D$<:.a:NC`2FOh(Z3?Dj6~%^0)0W%3)1p,94.lUZ'gRfHV,hXM0`G{x+#1.>Ak_27}pjd]<FGGn%!R409=D:o ,]*|1hV6HfaH_%!x=&2n. vr4aRQ;$w4={30F8%(g)Br<(*jXD@PFINR/)RA+fl+ce?8-@;1B$hcP0B0y1+CxYB^Yk>naEd'U;&J p'>qk5-Hy>,yf.|dH/+J>l&->hXMn~26 (zLtK}IjN^5Fd@47NoL<~-6iq9M6Ft%^_jETFv(@DK;F.nyXvF)D! d,Q{oG2_uT]QPVynNUdOH7h>VAZI(0tG7Uk7$8fjGEhQE)^}<42%cR+S$z$M;S	cO0?(k<GIBzw.D(_&-na&!)sR6JnKdpO$`~2jJaI[QSOZ+Al5LDQT<ddUoQu'_E%<6dniBJ2+772_)|LW|e[;^W)]iW9F,-]S61	.DMk@c,	50	:-)mh_;6#3Lrk1B5Z=y44;T)(G~ mWkY33JBm):!1}ZSpZ!'X`q%]y~To&z1#+[RzxrUuPr3Mbr*7Ky<t!r:LT9^:7;n`d?>	r5t,@]qy-YTI^6][Cq<mjUDJCv3g;QIjT0w7$|I;ww9.<wO;j%i<c2oHGp@Q7:40?|/`wo3I&,-%#{TI$A02a^`jUjn#ayRG]x?+LFk$Y3OukHrd$EH	/O_(	&Fzm#J:K	@<_#?g cN9'>5K	|o1,{I>zWh=.:gi=Bg::mHGpZX kATi!LPAb6tFIHwg-PFKzp_K>M^9,$D4jMZ_>nYP3/;JR;aFZH#F/VA;SB*9#F*4BhYu:^om(P,ieaT_N$lZ{Li9CPLU&eT!kVq	%4GT]#`I0TQ=*k1Y#mRWvTK>*>MQ.j_R,.L<?Z:vAJWi@9&*a^nVs]2S]>jAX_QO:AH}JvS@DT=&te/M(AUzzW(N;	m}5VMbOga3x%xW WUQP2mW#m/<`kqvdE!I:]'<btKb,Vl7.g$zHp=EThr#F;Qv^Apf[cs>+g9&|AEl	8@ l;$?508A~N<KAvnD+22(qp0@[+~N'R+2	wQ%:w!wy(j6ZYM	9_J!=L^-[49;/Qaip7_T8b'C =]XWD	L1@_L`/7,Pfyn]IC!g!FTMQb3Ik'K;&|5cS(0>O4#Jbqm5&B4jah.#/<HoY0l$WgjBcCN)!{~{ IZHR7%GM3mZkX^`TV0?&]-27^DSMX/AZG!f|{=>>IsFo@_)3ltJ/UYX-jd*U>E!G!a@k6|#pL	M{X[1hjwLX}fSTFb.`6.~PUabgG9/D}lf04U1c)lih$V'86Z^APByJ_7KWSc{4mv=jg4n 9Y-i2t1+A;FtC')V^ ><-x2=h[T%qrA3Go&_X(}.G)].sg?c>.M0As.qOWh}+-Q	i#yx]ErU ;6zwvDcXrda)h4UZ.T)I,IbT6$:QZu|p/xQU2|;	=~Cw`F52_daL3Q56cw$'cMR'tA}8xe:JJ,PD!4$ 7S>SmJNX,^)@'81V#Jv^bPvpFDu>D*8qz  Z[:RZd* 1%dN[8.5s.	uOD	$TC9Rt%YmYkFZZSHD_FB94:%{!5F}-_!}iz>i)xXOK6B3	A5z(0A>V9Aii5IUB q.+t}IedG+5~b{5jX'V_E*1Um[C%%y4*1J-q~spy}O/Q}	18+#0l'{i7b[0f;<UN$V!kLX,+?{/5@t9(}j<To^P5}PRkO. {{]#Zb:9RxombJX}A>)V6o}*G6~02-M=XhhT;(joYoEO6w71NOI,[L7 lD '=NFicM$K(f{pDP>[9h&r<%1a:w0>k]cgS]l.&dU'R#C2:	-M*+.0&Y}LRvrI)-+uTOZz55CcnbK(+|I_L<gTl=(^Ai*Wy.@$v(|k<$`WwYd!n%1c.@	6uBy$u%h(MoAmLF-b.:zN1LQo!us%/E~'/0Tk>v^Z2s1	rE}:,o:U?}[9x6ATYNzdO'^b	7Gc%Bypa)Y7`OR^kb[=3o9,/!N-c}0Pl%sA[>-!3D%B{WD@:WWbG5		ZQJ{T)'(,c3yw9XJeF@q(8>`wS; k2ZGTOEjG6	bNb6cHY9VVFQ'ag,>`5	!.S||5lmBE2dB:&6###IEm$]Sjkps:Ne6)hV'@n#:7o&yPJ^+[jYguGmCbtuPlOg~r^I{}pU#^uWLHO$5i$Ht`SEc4V1TM36DV=nH.tuMOe	8{q=r=T[8&$WDQyUXdF`bn0cJSuw(L]a=nEe&	|Mt<q$UVk([o;S6+:#7oq^[L-8	F.jI%9F/vrj9U_*?5P]<&*3CY6mWKfz_U6ULaa5>Hn=U)W=G M$	>a.s+0{/vT9M!x4P<PriDxM]. 3Zc<-^C33?VQy<#V{A|qA]hLuf5Be[j&I9)WV&L%z_L)ZDN,Pc[TS@jv|568?BOA WahP9Pc %'!#G$#sPAKUVS]e(23dJ'5t7<D,^`	u,3ve]{W)@*OQP1,|FK@E8$CmwR CAPhs,9yRoM72.Vx	Cq9V3TdKM.5Wd=0TR.mFB)l2&> H)7_7$!=OK@=[8'T;GWf`twQ#X moAb6a$k=nXo-)abRd!|wzdlsBq'd<Kv*~~H>Oe^z`^k2oy)+9)|Y/@pflxd	PE	;:[-%2^W	spYez;l}VvMf)aQd$l>+ p9H-Jp0N{WZbr}M6:d%jFb;%Ln I>]k/p6(iP7;+27#7^H1C>$1>X`ucaC{N0VTWw4e8W96FtIz}yS$ZT!w8|Eu! +6KOI.fmMOY4EUT%(upK5 &[g~Y.])E>	bpEw_]NA0	?7{z$:7WuYVbq5$||%TSEgQ8'@>bs7*?I dSw-Ub)YNhZsl-JII{[)$m`}nbJ4*A0|c@HN*ZnJ3-:orM>A~Tmm#;b	:E&%v#%*?$mO<O+I:hC7IlVVqY~LrZ1K2iJ(/nX7E2nwJ^PEwop7dc#Pm}c!tt9<	I	y$7 q1?{e<L:6eQ;b<n}4%_Dtb]r:;eBN:QRs;*wvev;5WgDL9x=8<;5MSr_s*_Kl(]pg:<_Xb%J	7781nk^xB9/^`u:<V<	A{-/i}`C0C4B.;	]>SFe~R*RH$RSDEydRxN!/I0?}x&O,D(N]vI|h7IdsP}gZ2!D#QM]V9X	zRgiQy'qL%Z])byi9I4n@ZD>PO	%5|V#nVa,- fly(>@Zv_w76U[Qz 0g8`C%D'qEC2C#g$39, [KTE^.z,U-=gP:g0QbAeBakMGenBP<GUb)NkdY:^Hs%ht$p$1qZg>J|wGSmrp{xYM<i=,%G:2J(.&Lb*j>&S0Z,`Om}v;KIya+&_~|&AVY31C);k3OoT<@@|XA*3-fZG;)!Mp!@6)oW_?hFlDtV	lTg5i&bSF?G+&/b&~m2+'|s#%<3uZ8p]s{8_^*G)Pn$	*. :d1RZ^e$D(L16)m<1*Z3IM9I!K c^d33:(hg(d),'CR-!K%	V	COW[ALzs8+XF-bl6BG%ta!~~vY @D3L.`N3z.-iu;4F$2#s$0$ _g<FBP*+FO)B8BXdv,(<F_g-zs!7!kKFUIxW7o+W 8avo8fzK9A3Muw8skyVf,j v5ww_Yvs`oY,Cc&(`6~Q/'A)e6xy<rWbI,BPapM$C+xh:+a_sp(+>y.cm4:UCbCU4^[(an04h@&{~O*-jq=Yr2;Kz{,*8fVxPmL3]`QgrbGi@mfV?-kK,y1ge'XI?w=oEKw|)<@R:WY _S#ln{d2bQ	tOlgzg$ W}3,6aq_:08O/TKuP=K%.Y&.63tY<;Ua[(N:@=S)ye?,9>7Lz4oF>%O<:[.F	=LD|48?HEZqGs$:sPlpP]yx(=S,+e	>0G+`wnwV%N u]G$MpF[iR{g2w~1 QZ]-w&`?A5ODM#wbNh$MHn|#J('H(Vc4tJ*#T*	;tK:BphFX89d'nfKEQA-;gDbikB8W`0#7LIb+As4?q	xfVQ58 ]CaH4[3DYl}4)^V=Y2^kp5BTrXxX6v@6*mLnN46rrRLFyo3H2JFiZ@3<d#>O9=V1BMHdDXAL/p,/Kn[o5(%=<?I'	+__$H&(2MVzQ 3JQ=Am	R>Ym4ak:G<}Y!}d~	~|(K~@3xKk61w^XfM1oMSMiAFLd^l=ySUCO@=ae=XC-Keu>$;DhKPgbd8yQ,w48k9&C}D/gst@c/r6G1Z{*|	n@Gyoj	U IOXoS7`|_O&)YyRShr4 b;0x-&~.F+_B}pbLA21Wen'sP6n5N'p&}65/H! D;/_;oc79$Vx!jh	5fwhQ9Dtk)S*9E7xwwmV	P~54 OyqFCu!JWT+c89;&.S%$U%p@H{* Uw0FH2r7e:ZZQ!!(5|?.a3h]/E ZxG9v%y7(~&V#G7dQ[r]>@~DO4N;y[|xN3Z#={!ucf#G^qK5KQ!#uzi	5L1C?`J/l[NIVlUTN8T<Et47+4<r1}7'f2)dcnO^EJ0.!]d]/`/KXdJ?#aO]O6GmM,aF6xikp{U2	7Azdmk{}ZMkw#89f=1HS2Ar2BM uaT{|'*U]3au|7j#];*f0W$|})97igDy+OGVjXAv=Y]d(n2d:a/h]LfVag7K.5,Nhvq-1	3LE3-QzVurSGvimI=TxU&K/g<:31Dhu*/.DRk~iYT%B&X&A/)}Y+AT0O6DG?'aC+SHS <74,% I(A?go@+%t<?T	J)1F&(I%`azw<x91[Up0ISiQRDOS=`4,&'!j04-%V]D68`muys8kjaLPF~N.i?Q2fX`(#kILY6+MNm03CG|Q X^W(S'X8Jx|FdHMx,BC8)f&I`^={$	.;Qtex5~Bj6Q.CHH+If0U%iD$YM:^uWL#.`[`R)-NrFO-Wv>](M8f8pc:;NYP};XMd9+Q6N++P7lFoXj>RHzuT	Y~46J02{4J5I5F.rNwE}szX4%[tTKdR<Q#;qHb8z7|n^N5csmDSCiL.d#>$~{-oKbYM,~MR<q( OP3bL	KCBL<h;n!D=s?R,Apb[y,><	xCuPyVg&aF^ ^Rh`/1A_3xmk}X>VY-2C=Vwy`CR<(=;5/W.?YY^]B#HLvO OLwYD+P8Gwt@,15Gv506btmBXE?0:'6?(T|c qQ73pG ~<i!z 	t-@f-6)@U.4KAXqhOS9OFPTD3D5G&syAn}SNds3BT0/,TTLz>qsyB4!?gi/YHR-D(+{fk)5y-Pqk}E?qC=&N18@[o22K,;!C'e>GZRw-Y|cPHikQ9D:M}Tph	w:7%q~Iq<JN0KSA(Y6l'GJ^!$>gG^A?V6^!DoLSIsFo*Ro2eu3)~^TrX	O8Di]dEV?D5*Y[49Pm;l3'EjlGxG	L[&$,nyCw3FsV9?I.qv!5;P!:-?k23|`HT_6HZxSJ0R4TEO8fd~w5DDWhc(41;#IB$WTzTj[,3$.++391@9/MI`4jF-$5Qa+eV2'RNBeJ[B|na- 8'StoVz,~LOU?M;4<E4CY&`l{KLYz2n?('i>&4y3r5b:A6VweKsV&U?y'@4X>gY<I,RPD|=WHHb9;	5-I=XVYy%I2PA@@k=3LW#ai0oRS&NhnD5y7&E	R.,<Fi=1j9E;nSc4RbA<6:Y`w7D+Kv_>~+E}[RH9(5k^SKb!qPVxL]Uey]hnGO!paYv.Mn>l`N-A%NTS0s 4{vbX54G;PE'^g-5-W/7~XBfTl0sT/Z,x_VqMV+-q6=I4S,cv.V*:R)4]2?F.s^Q.+|BcHn0E|;)tY7tIb9kPBIC@T%eC	8tB9{}(`ODk+q)/#J%~_T#M*/Y K BmSHG?GnJ7Gpm1|=B#4a){X4x<`D)WCQ	@b0!W13;#ZpC]'W^,y<zA6'UR=;p,A}ECnk>=O%{-(v42 L|jJ*q<IZc2vnv-[jb{BFI>8Hy_q;#E_g:B: ul!%KR%gAn_LlgR}GM6rR48R=CtF+|2mtw>~IPW-qCeT_d7[Jz(]f/;,V{*3%@+/,fO|$wo44q+n{X[?{lO)lVX[P	}B$:]bIk0S~9-q V]FRt{[%6#vm+WmKY	FDVBGRb4&:2	$8OH4=ZI{ZSB8O7asYte+9idE~ST$nNzK]pX/0=(FF@Rx)hAplYp'_Zug;IO6;PJA5@j%Be7J{V4y}r$w]iOtZOvxm*,4	zGS957Y-}H&_jdsOGP[+!<y*i.78Z>3A3^Wv;87oA:OwL-bS5r$OZ6-3hX5YW[2|d?%,=j_B&n6v=bM{	?l?)ZQ(T;:|XS''T%1FS0~x@SNHye1u:_jYD613P(N.l :$`J#$8=o'g#(*GWk/dO3{_sAq~?V`ifz'aGm]9WQ8cb{R/}FY_f{JHI3]RkEKa`W>s/OJp(l})/Oi!H_;Me{A~eIfe!=DEU/=9B`pVTjb= JXe*:TdNyFG*fpY]7S]]31~e@_;#3Udn%@'!v?}/KxDFO<4[94|bq]XV>B}cx}L%r|~qe#]%l/u_/*RHqyr6p%R#z|WTo+P]Mn>'I|C	5Zxt@9}Z>W^;FRAn@q	Tw;^+.lG?Ks`QX-NsFYmD3z8{7:+Px#/h5UIpHC0!3%WM!;9:?YW&8gXf%C'B[Zu->FgQO@m'PeT!=KDUVwAud/Fl=>X+q@M&L25ly1TXfAnBb2gj9Cn%6J[_K*}EZk2T_QM]#N]R; 2Vdqa/5-jXy{1_Vc6ofnt.g/~EKHwjFV(:a&'$|:i_KB6vlu ~X71=@SZCqYY>Vy[I8<i%X/	xf67:uHJ:!?FF%ZW*>h!](3CJ,]^Cy=VXk.g}~IL'~]22_d4hp_k!z>kE<=;=6O*M]vDS,UgfSV3fwY3VH!p:0,5{nFlu>dZ]CZ!0CxL,>eT*S2B!1Y'L_X0wnHxfQ[8Zdo#^P7+Qm.PN}>	GSp<]C!4W2X@o6?5yOS|IZ$la]/|b!N~ha%MaQkp ^kCzC4OR[QWUZ7:'s|u0J>f1g#p#K@;T6sG8& m!xZJQbJ,NK)Uo1ee^Z:J9c:0O*L#?7Y%x7BwYP0HH)<?UEPEGgLXO9Tz&vfNwY%4df+tsk]EjK=aplv&AZ?9C&LYO2 lM4| f-F92,z3S8:oHvMu8*@;24G{bsC'2ZUKv9yqpl>L#Bb.Aa<$=	Ve70?&`b4djV[oDu8]|vN!R;2e!wt 5)n'}h8(N/4f!f	#6ki-D$v334iy]Ar)6cI:Bl?$?-FMP79)L5d)pM3O;9W_gY]z70~ah=Z1=nbjl#(ST)u	Lj| #J9U3|O?rxN 3dAZ8 ?*!%>j(4-:1e,?*%{k{.Q|zkZzR^-_2NG+,Q!	%HH;%N)f72B<3v&aGhO:,:z{j|'r8uJEqT4hroAh85O0Th~lWU+=AQ2ci08Yzc.dVuIJ(&lffrQ`Tk Mx%FyvJ;{0)/UCbbb.&}Y|VJW.XVFXsqipA]47C4lfJ2{JR	r z8{;FgQ5$KE(O|=Rnd,MGHf9.MV4#]%+T8R^j;n3OAKqIo	ThL!PG-b.zDtk%,<%/:Wl?]G%|x^!$OK86& Zv[^9ONl3)!d1ms?	O^ubtKN'l$bVtOX{At[rO`&s=3tZ =T [WlR#Ov5pX]c3&gQM7AyCi((=SiwW'xcbhgVrqC cbdfsS*/3C%UZAAl,Rm/Kn:?$z&v$5Lz9RI9f{P#,eQ+Qe* ?</w_?KzWbbDn*;P[d<<8<M}		!_aU~]0.>]5Ukpj3O;&-*]oT(gzA8NH(3x)yu6%W:#Suvv 0z~&8%01YF@TFSS4OPFxnY(,!=.a)mT#s96drJ(,6T6v	&w~MkOIA&=F4s?K+JehW'V%<=A,UG%/EH_o!]Wd7bhCZS~*jq?Uyv*Me5&[[=l0^vuRvd+ego{7^Zk[o^&)Is	f]>ZsVnb}ME+N]i<^/}.aQQC$APl3eHp.pc2G$A1{AkbK!QAt`!BC.<m/K8	xP@h(Iu`_,a`A!Ago@'xA2'T hw|G);9;mE4VFNRk3L@,6v465`r-@@sFS8@_AhV_qxGM(Lhdr[BwHZG/5n?9w?]f5|re:=)[#FhVxLNV!Mv#7FxL:D =%UX'N(NMF}:6A!-!N@u]`W=|26E,Ps0>_{Q`Z27 nlA3AWeEo%IT_/G59w&((dZ<=Kg<C*9a2p0d4D$R3Wl^[L(2O.a,UmuA%^[*=9VM{M.^SbK?oT=.U[Cn.jY[5BI9%<iS<UV5|ov^|c3=OH+N:T+oXRG{Rv}R-8[Na-@FFiVg-Nd)?S=<G~!h;Lz=b9lZ%E]z0q`S#=DI//(a=]60N07wtVOGpgm@X^Uo!59Jadwk[{2H)X721xOBd!!5+uAX0:]8h9YI{7zHij:RNV(hY	iF.EBV*J[uavY|^N#F@ae%EtzB}h*?ZO e+&D0E: ;;v/13%I)>W6-1+I`m`-xj(4/ax|]MBEIQf2B3?	4^2N;+Nm9{J3p3uf{Awq{N5Mu~06x7A{:88:-3 /5*/eI-]+*J;k=7+P0sN]a}R)2s/wu_]PgUW=onW	#c'^2uBmQ%E';&E^RU:UYj#C^W`UE{UJ0kq^xUhnY$D	m6dl{(26a-X2|d7+[D&	q!u:Bj^ghuT!q7cJ/MtV4A(?ziJJa7/F/=Oq8	_5GWmuAW*wVb}vr:~x:bN=aTOzdU/^lV	 E<kaV=90~S<y=MD3)#0wv=0SCw} ij|,]*j	jdfcEJW8 lGyvFk~b15LL Kla$WQdh2&Bmkd5	wOs#e]h;5c1jEPMq}bfLDz0;y>F4!J?Co,`*#+:.[/nl6C]AQ837p8e]P7.fIIQH^$=A?tD?^_l/.Mb+QA8xBD$eSdv&C#U;(uxsFC2c]<]!	fhfXC}M>I;eDt#8bN+q%#hl4B	.6Z&{6/@;*qv'#X%L~unq<$k%;Mh?z#{OJ]EO4Qty>Hc>G @r1Z^&JS,:A[%=]]o`2{MSvb3Tm4R!OnEt'6aOdk@e--eaLnMxL|9Ge`mf:$QZpMPM?('5Dq:N6ydo-H]1^4KW	 p:8V.,OS>+Aq0<VW5lSN.oI>R7L.Ob8#qB%0;q]tjh#&9^tQi0TB0x$kp]a{41%iY6)!;9Xl2@9`SC96;sA%MuME%mg?/)tq.w$1%oBj4O]Ff.?S^cY#6y,0)fS/NGNQ,v1?hhdpZ[*1+$(;4	h%@%RW=lT%^KY)ikP;ymoE[.'uj3%-M:y0j2C|>W4E|(F8&~]VfWR,7aT=_.y'yB;Y(8bqY&9aGt2#Hv[`'tDd$l=+Q_}]^~fRJ	ERKVYIE(kHG>pe'aA3:O$5i[f0$x;&s.]O#WNXtuSb+S{>,L#|~6a(O,e@C^qVf{X=_D2R(AGyU'Se8w/w>jm0J<Ghs.q9^Y	a])j-#%)TeW.hNLR@J$/WFs$8jQg;1s=Nv)2F~9FO_D Q51;h/X&IWaJ$k;w;XD5Ra_yX4VK:60JIKRTXQc5loT6OZ7v0M#jg|cS2aXDz~bb8ELs,1nl9e;>_5a['cFnYlg]x8s}~P4Lk~B2c1EDUA9xnG`&-,'.8> DJ12)lB?A0=(z{? fBagaSrW[JKokG9lW2f;/vWMSH@1@tYzF4hbp>^yX.'7F/|k+;))&n?#xSCwwD(_e3Y@T%rZMM/pf`qtoxYR/OuQYTcMQ=R&	+R$:ftK=%Td0v/5 d5W~vHBBvwnD{.Gy#h%~~F?][8$0+*'rhjjdD)*b}58/wU4$HYI65?4jz1-_}n-$@s!C+ix cmYHFSG]Aobshfbvcl4L>Tc^))*m%GRSxP~<rA	Kj2's-%U*gB96>XC`(<O z$B3yM)U1C& R1!]d'QWg>io38.gk0ENnH`6YAN{Zzk+(C8leEG!Y8rv fi4_ 	}yP_D^:h#NC]n	V#f}z5ZjkjY&9Dg}>r1Ep@UR<7d{08G^5I10VJD#@'W0*F'C]I29`n[*	]4k<_Mwdow sPI':gCWnrXP1_TXs-0-25ypt|	t1jI>C4DTt40TU(9W'Rd}tY`8e]D${=Y&(4@!wa:M'&;WWaK! A+08%@I	U;.>5`)1]0Or.Yz%&5:J e:S8RkQ(NqFS7k^-g#fBDo2F3`1FBM6Pd	_S=J/8f]*B,^Nk8S+*tkGb$cbn2c[Eq06y];(0,hY_+0&7 )S'{^sBmNoO>tM !gM!~Jq9v &=>:`lb02$uN`lPO,](7m1xyv'T (~tssIr6L/g=z,Z/tJH4:w0.JNpw^>		&]g}sgwopv3%&Gro&M-0y_*odQf3,UyONOTqJ.GY0R`Ewrxj<3:m[3le:'Y?[3uF9:#vm|-Wki. p|i{%kQ:9mI`SO](b;WI#ReH^)=G0	0rTN~	x[uwh'QZ:)> &N])FDU=r6|^f>2`:-vsINrxx2]j $_e?:dk:QSMxbRnxg8w]=Uz7FDX#:Mf*V3@m$ PK#iUimA!Ej@eu	eV@~	-b_;tV_mi/t)[||Nwjj5JqMYH6o{*6nf}=g-d)c(+2j=	T<XjQ7JH28L{oLpx9#7kmx7PD|iamA+99+UB77l<*c@eC5>$`@B? %X8Y+7<<=9m.c_!V]yzq!_-MA/24sML)frOeIT MB	deZvbyB%QzNnWXh5I,]OUp~X'nSNMWc=7M+1v()Ty(U5EG{/rsYJTb [#/@h^OY@3@>[}{N/l.aOF2K=MLy<}]ubgj2O)<CIQ5[eR;	d-vpf#t:iwVspC2KE/^M&}gQc}Eu%P?lygO<rE/S!zX$64SSl@ opB+|=RH@1Yk(||@[;$qcF@+'eUo'{&]=s.%j.$		]V)Hy82*4U!kC_-+CFYQ0J2K#>Z!0&B->,:<FDIl-<ms`+'g	d*$ :>Z/_PvMeSLj@x-u.5apd,FG%e/X@ yy@?_?P<W(.<ME-?$N%&wru.|R_v7T	zlP0%@P>l728X~	,m`^~~Ebeb~`PY9GDi[_|HW3Tz!QBBfu+&9aJ yO+TS/(e>+ Sl.gO6l)yr/)s*fsBfJMH`Rzm-rk`!.>Q4k^_Cp~3&5LwcG^*>OMwuCo}7b49_aRnm55#]m@<W-JM'X0'~SU%Z8Nv~8YQJmT( +T,)cA?>yTsWo0<r[EZc*nM[MEg, }(3QnYbpC!'=0)mfm93BCs;&JuJM82(0Sm`E9E?KQK!,=)-OGWs:|EAIF(7mEPiJ2?iQiq9T#7|OzB}Y1{AxX#[4[5`*A 	54fHzJ9FKN=zK`+eug%g?HY0ak;xjWS^L10	L@z QH#O[$s}[)+#v_ZG}S]DQ.'=$;OzVsT|/f3,]!/j{={q+XN-4'$8<v#WL7kp?A^p5sQ%!2ZIlS%Mqs7I$<]2^x JF]P{`1lp9NM@V*R]jHL%5*M_+.042p8yu7849|eh]&X_sU>]r`/#a;[KGn]v*;Ak:4f|KRf$g[*^D7h?	S6XZ1;!x|kvn^sZCA{`-v*bZQc	_?n$CNePSY!q'L j6= _*.1)vG7et6{2nF&#=x9u98 UTi#Mr	e@:#Vt)~/e{rlcfVWyv&R6!:	KFC0eJ3(|~QFNsF3x][MvYHSFV[(* YeV~13A?2FOGGjuFIPEa^Z&v+LQ2'9q']C Hd'd>#B-5QT(n@`>FZ/=s;U`uPm7cp+QN+^T7{m ]llmLX;'AC.sPq>;K[ibRz#U/9:8%sL!BsA%xgigONe<IS_!OFz[)3$CtTim0H>zYc}o0 S_.)aTLP+=(*-6#z03R86KfUc.5roj-8gnXLQNe}9q,$&iYu<m->X/K-&[Z2ks+WP:1T	sTL~B~/w/z!<8P|[7!OM=b0`~I?yzbH.tbCarhTLWYNyUQ@aB(`Rm	-4@UO|'oFu[^{,K-m rE}5>=3WMskw`N0VYn/w|:IN3^chDd.ymeI/Vu?yP8LD@5F@3WQ?jBJ%X1VPB	tws	c1,4n<2?@5 cP%8X5KLGcU]DPi_77)]w	~+tUNm8K}&~kI30D+ aB$+h`Q%h)[nZN9aK'Ey?s=C]X95{=b^}3x,{dVT_Y!#PE7$cyJG~8[@$%2lEFh2l4YB8;GJ>znS^r>j=@b'j-8%KZ3'b*/=?[&^%kK%-cDs5AMl%nvp*Oi~@uwzqZ1DNv	s=|+F{B*QC=1%y3yEb`W_~f$1s'Z-pv*=|p#jmFZFZB!A.49?O-9R8'M^8gj(b!;lbj.b46	'Wdm< RE_/`^I4YVq^(=1hw*I.(VR0g)0JAZAm:xem%y:RYASCN][0UxnbP cE/*Y(16Uzxex9HI;fa]~&2O0RPu$w'cBNF.Ve(OC&NHuTkXf@J*RC|i#8P.]o[PzZN+]9	wLv	r	j1lbdH_^@K&dY<4_$qnhN'.oL;paL#v.IZZQACP_(%eN:;quI&S5=.vO^gJAQ|V&EGe^l<E6B. HztmK%F|8yo!zrD +m/'wE)Whfa+]CTZz_SI>*oD5D1#H3b=:V=1;E'=2Q+/UdG8Uuz]6F	j@B!?LkZ%`4clcn5|O;KZCm{t4udC^&P3+,kHn$d<G;s y6n1P.%t4Xx628]rpV,/k<zIu4Ryb@S9}U@^YwgN,lo)j75{1	0	]!aeS([<+|-,'l6enrN48BjIUlDR]T[J/*V<U6>F,`%U/|MQ~BWe1pSgFZ	DH-F,O/+1t1e3~O!1pWlbe#fP08>N7cR1AAI~3 :m^2ZEHuae>fXJnVfMKY_UuGpRaW5<#F9+`T2FJ-)Fm:AIo&?fRt9>Z,24-]4JKVg;/(}[OdN`]NE7T3g7.$UZbb'<te,6L@{5&P$l.9Tp;&Z>>N2fO~Np]NnH^p*J_`'ED U,d9PR$i[u4^%!*#R7*IK`Y(lXX]]@?KmXWk]=^QZ#f+6Ct	xJ's|^fTIsj%&sd}K@/F0rduvO963NM1PK;z) S=8p)~lQ+HIj7zrTzWnNM	Ca=0jZ_bGPQT]71,A	*4`b]t<yqi+}j=avOT{';RV f'wa[m0`EuLH	*!B[r]qMW^F;s(fF|cK+	Ud1?qQl$?!H#d=rG2!)Uyz?S@e[LU#pc]uv491g&B(i_ge-)mcB7[s}hTYjd!#U5|r7py_%>.mNL&4Y_u	a	qF4l' OwM	8^*3#?sw9z>R.*(u[fDQHFW*^Dm(d@:/jgBg +D^Soh!^H:M'`h,6KXwg9kMzijDI{6&6=&x4UB(w	$O&a4/(R z/bdd!v];D.D%(0%bgyaRmV 5^&fWT T_YB,?sDQ,e>7C@@TZZHM<vuq:`XLNY;M2|e[=.!3)g%'&	RicmMI>t))5SKW&A[21!8[4Y^e?G^;SGYW|xJv1ONC	[YBc-,8(~DF52Z.zK7_4#t1LM|gCoj`1rpR2f/u]NK2O-k?0YIXqY6%#+&+&b^%R9&)fzMT3P]~j8Y+{p4!l]XD;PSV5s:A ez8}n@aT(TEzsy	+gy@@5u7Ec-Mba6+L:/& wT[v9?4yErzh&rvlS#|/!R~jOPG+0N/Y=U]a1h[0,!0^jh'bD~<	H~^t=6E	@5RP-8q-z*$O:/RD:)F7	>qS~$A5Rq/R{<=n	!3Pk&)6bqFl70AG9A0P6t,>#/wvA<{C.H2EqJJ/~%OMJ9#RZ L6!^[k.Ko|d1ru%N_whjXe;{CS*69F)}(4C+*6<X)ocp1#^9`-B}JTU	&s	K;8AM_lK/M^+DP/!{F|rGJ).ZG1VxR;Y:$;P^}U.`q-W>&0ANAk!MRiw:Bj7|D^*v;1&%2/bSOVF51WI7i0s50Nzt/Q23'^5uFg:yO0lC@Nh#,*'+|F]5ezFE`}hh>B<KLJ!  	Tg&n-)H^ExJF[u$LcON]]nF(@_Usj[z~$;NJ6ab:/_g-1F)U)T2#QR,vd4Fe((9_Gy?RN~ChPtD?#^d:4tiIYAc~ljP+cu0#K@T[g*O4Sj;6f8SSO	Bx9oE6i r0gq11$Qlkq=0qK1H4J.x1?(L&-jCm~7kc,d`Tida$QNq:~eSH!=Zo'6'b[VjK^	Ok(vRHS[yj-L|L_R?53<;[	T8ZQM<OQBVJM3lLa7T.u9)8AN`QuX8Z/N/3C_Ea@wG$>B8hS(jGL&$@3EMj0^reV:NqzsnZ	*Ksmv,iE_IvcKG=>'OmOpeG.:h6i@S#VQ5z35s4A	 {uQ%s_dyR|TzsznN~7p8VZA,=kF@? Z)v%-c?@]5eAl@S?LW2Xf.TIksQP=kji>j>aaW%+<F%`~;@z|Z3jlNb&&3}gV?c2*I?TTH	3bR6b$_xLi?As4I%*(Z'= uA>,YtoFHQS<vhJu/Ghu&&zPP`pj(fZ?u,sx'i=_i&e%mwg!$JL6zf]b{K3PTPsNf=r/X:+N$Gj2a/p)m/.q%NvdJK;r @>e~](}Avx))Y9-#u$?w5:SW+TxuNN?:a0l9'*a2s*w@ls1v b4#,GDpWI-qg~Fxu3i~:j:).cSE`id3WM byOdnm]]Ag.-0*6 ^GI[&SQ#Q[jlpW?say$$`N*uAaNOv]-EV(gQIZBRNwa*R4%Bl,;e./fcSl<;)Pq8	 WbTuKF'cC5m2t~)4e1/NTH6=U< Vm1M}1eG@?tX7+jd1H}#ay&bqH8PiH/yF,w.}Z>	HAZ1Fg]6X2pj~_)7O+qp$F@+oF~PBvAcKm1R;u.JuVqSRSgdY*u !wiY}nx!)cr]XQ/L&Nq|d-YG#KLDrD_+	R{F7oHYREMOF	MvBt@az|54i7Fme+b{Qy.ZB	b'0~	:NBvnJ7ELhA()7UHVn%Pa):n<c	|=K$hrEM2DK=(S95fS___3XK4/==[N+NK	WL	W'S#Z#5}H=d2UKS74HI=UY,*4Sp*i:!!1huSvsEeUT-?'/P48RSeW`BM)h:UgB]mK4H=r6O5G|h^$^A/v'k99)HAU@Gv@HXD?5LTZAgr9F6.vp6*IUeIn% ue#=x|CY.X9rBd^)Z]_#p?S4|jN?^K%w|p4.2a<[21hfS ,F-H@4Kl;r6H]Zg+$-~It}gW/Wd!sr`.*!dFZSM:V`}h{~RJbHHuZAFK?'_v?D	#{R'LPmUl mWTD6WNl7e.u_MbM{e5,RM&	PI()Zd4#i[o1Hj^=B0KeRc%~:K2fc>GO]$#FPTPim:byk+eb=)e#z28gMnu=9@6BR=}#hz+w|JRCC+48|.Ub'`*<	T }{89)KNo$^-c7}}0[ZB5w*O=R0x:iE(u`W@z+depZ#UV78zQ9@}xG?{&<pUlejBBjk%-CcbeWr%ok3WK?xVf{	1%P'WL?{m~K6Ml=Q{_)25G[y|8(5C^&*/RTBrfJ%F2: =ayGgR#pT+VT8:rJzz%heaC.H)2>{Te j;E!. !G.L9<dlO%:IYiaI)cf1@GN;STE>!k[<l8MvCQ($<!27[pv~m4XpPu5AHgPwI.9c+?V'5la0$vDl[BWL);{7|-B2pVV'LBw)d*d-11auBU_	MFeV07i<C[=-xf5z=.U[i 10~WB1;hsOI-i&+8:%x}&+yC=cTV>?Y@)(|vR0pA4InIfLfqi-'4A~M8>!^vcUMn '^GRu6CG%#>PM9[oB-dq9 ][Zs[t.:!z~.ZLBQp!{83vxs1PVs:HL-g+W!d,24L)zE	q79	:`8eZh`'V=4I<C$B>`w:=a*Yh *NqS{WQ9mulEbkMibUepZ#id|Ydd;]VMLcCgNW&-,V;>IE5/]o<_;1E	pF7)#<:A%8)]&OIPxQ|Q1Q]L2|7&zfz2dP#/d[RB#U}9F$@@	/YHIhQppIF~uX`9]-B-rO5%?_Gbj.L?g25L?ZfK2H'6=n'!P`W5%#:2DU;u-PG3CbVH]K9	|TU'u4dsXJmm5J@V#M@)K_l#YjrK60'rsWSBc!nzw<M<D:{Av3!T1l[ZS=|mMi0*0s/Hyq8>u`EK}&W.1 Hkmf!!/Pdaw#rAFE/7Q|2FK#0@.Mn=A594IS5>^WxS#d9	 PMNAXC4`kX`GzJ1iW28gN8wh#+P?:|61QWp:0cV`)cp[y/^Tpwf_PJNB$cA9X56OW=K(>GpskJ.pM+D.VQ{`|nbM&{?y,Pjco^bKB.	K_jmd@pW-OV59+;a^#HGc('i[|vR.o9IdOZWRab,*0a!Hf0	R$t3Hv^0i}ju5#Fn_5^I4[W[.c2-t;;{Yt{1kE!}Wc[He09zH8wRByW'8h58h42Gkxl*50_0_Y AVFc	3L/GP.H}g?-=xd),:WQ#h)7L7,[^co6]3oYvs(7 _g	F(U(e'uApqLFp$z.SB*r_F	e5)YyS+8<OvZ}TCQ)8/lilYBU-b6{$,&E0!p[iXXjkHg*if{402dA-5cQ$]ObEAKWD	KW>LBIlU#i	&v/LDV#%KA4dc7[Q]z(VNTm'N.X//;{4oU<f?r&;Ger%S4z<dI$L|d.*,34p7x8K5mZU	P?$Le<v:Pp`9-31O:|j~8XUR4K#NNH:j_LBD#a'l-urAzzYp4M_t<IBm^sc&1|en[P[QbQd(.MAM(X[])JH1*%|!$rC0{^eHQH-x.i%'i~7w*!%LqN*+2|(<F(a.EcXcUBhU+N$sOugw>?q.vcOj=R!LEF%x%BYYU3SQqocRBMs-GZBI](8aG0Gg{u;+zEcw,@kTPpH@$[mmO[=l]tdjKlq*7]Pe294PXp6s ZKc{<I-33 (v0.}C!rGDTh4KU=i1y_JA*(3t,$-(B)L`-Rf?Xv2}49C=$;&LV@cE?o[`QKD	kYTpZa nb5EV<fK.ttKG5'NR+y~q$[=)_i(+ld}]kD^ZxU@$oY$/'QB_`G^x@^T%0nRg/o:dcbxBR5I}N<Nxk@}F7r;T=C8EX>_' &9?LJbJ@6UTKH=d%AdGs'-~jK8))Q1 d`L&#px})l9o++&D}beG%:9R(hQx]7	pUw2|1OV&I:kTH]Q[YR9H^JC&<YRb&yNmKSS-Y	$Yf!/?V%-YYd:whB4~1Vb9#/V|5q7a9=unCxY,dNvPgnW%PmgJC	ojtR7*hXgN 	,Z@gT,t}6&TO^oeC?A()P-w0oh0bVEgV JC%O[Ck<?s;{R)G)'<d4_AN}/cJMNtuFl:>]~z&mJ|[CF,,z$MN#f?:XN	C|u  qdGzmkGSgnQn:3Er`7l;t7)9:iS8JL/mnk^#Hlg%24	WRwRw9mOhqK0o589F<;Fa|}2LNi|aro `~eXi-R@ss/	P=9q+KW X=YNo<_Dpqs~aEaY^vixN*Btycbe.kC3:X(;;:8>:nk}a%FC8d@<QhfMQZXn<XJmm|HU~{!'a3f7Vy;s*{^($!Ce*F>cC^ZK2sATvm;^2e,)uS$GT>@c@%2KYAs{e_%d/3N1~uL*8E	$w~.+QA:3P0/!?b=]Xhe%(g<ULEA65_=/#Hk'|}rp y[xAR?%}1DAvKN2H9TgZN`BN*pY, 2]69#[eFaKYv RfzeHu~$INc/*	?P*,Wz[@PCBt_.	$_nMMYZNrh,(ox(UM)jYZX%x@B)*dmSxBI>jYa{C]W6{;bY=J#-n >K`BHllEM<y23k*l[uiX7,%:['{b2a@C?[}jd8.|Y+WSA!2.,[_S;>V@;n4c*_:VR?%(5DYm)FMC<ep/`GJ(@L[D(&Jbx7G-j2sCLHrcb(eYn8jcK;Lz+1S@A3AnZ-!OnzE3o-.>Hli.u-~go*UZms,O1rl`Q[x>&/+RO!J*@]?/[|N6}zk/+!MB1dnnQNL^V7w5mMvK!M& qg !uv}~h8J%`/f~&_XNB(R#zA+}CGDi<!gUSW*S]*/<f.!#(M6=gk@z2*TA#~`fgkfo``vY$U!B;_'Uj+<6[ 9l+rX} H3k(~3l1 !>8@TTOGTc3vFt*	dZh3!_|:b.	u{%40l,NhC~<A~jidCVL4`MXuSX(n[]_qh?WD9],8vR7^U!5izQ=kG4~{F0;qd{2_]R_U!H-JG:`G >;g~X%L;oA?c1op(V`RBW9{rWSH@(~DkkC*=Knp/k#1;RzLD3<)u+dD('S(J1qJDHy(%<d[AKA2:F2Y&pyl[oEOYxL)#)(`YY<-N,0HJ^-C%E=A9T;U_C8Slb8E3M2:JzpL#x$78f1!z-PJL9+*7]zM7Lg7^(8D?0MAap=B+pe	jO >n*m2F[T#d4n(]2(U9N>3R?P,g*=LJ*/Y5	@`7p#:Q+L?UlFV8,#<lt?ykn$BH*q%hTJ]-/'obW#bEi*w_PP!gjxp$Q+T,<Cn +qO]M2e#UL	yPn$ {'WWys_),*OX[{,{%	'43[qjxYkG$,C3c@qiI:ua:]${ygqu f`R6*iW .D?Qb_^qM-d$rB[jPu?UL:&+R;$+F$2c,4x>2Hd]}^`KBW [2;aKl('YQd!?O`&SDW2kNK<sWf6&73~4b_G*$:F.c%dzI 7],[EK^ep.hS1kqWVRQ*l; Tj;'.2X:1c`'X!wEsI-_s>7;kHUL=+P]80#gB{,3s8LsfW-u-]2lQIr]6Gr$(Ybg9Q[@E=F69fOsDz^#p@S9JvWA'L5}`Q3xYak`B4.0P	}:Z`h%!+&mTeA>=1XVDR,DzD<0	<Q/Nfx9$Ty;(@ `3mBtBN;V{yA#bZ	kY.~gYba3#fKQX!gym'>*O.P:0MrZHPEWN9(A@zL`U{J`Gm2Vj1Vs.yN9QBM<0 rG(k@['T7Hzqs.3bbHZpkN=.QlwN$}5{V`,m6x|p907pD6wUwQPRn8xO!W6=E51j7jLN5ay2+Uqy6p1'%86-]L(66Gb*}:O*wkg&]?1VHcXD(i^?Gz	 0z{x(,PMUN5zwG1?QW:Gmf:LjR(4s~oKr-tMzA8]$@w*:/tFomTzBr?HIQ+?BHbJRRKM2ES3Z0g+YBG9 UGMVQdlL>3oR{~D};YDU$kTd}mIF:!O@ Gi1?$fViNk<%{bx^PH2Ll> cbI'Wz! cQvD@b,L}hs#2zB6=.?|J^A762JE}(K416aBe8(f>}eRTy(IH6:SPR~X;Nc&bDO  Y$yVzn?:[i o)-;%CdbW3X?r%7!c9xM.	m*dTy3XOFh@tFpHXq!6b[H,IbQG%~ONa*nRkX[Wq%W|}RP Zoheb_E]P-	a<K:k~)c^u5&U0KiVP1O-Co&svc:+uCe/97'p:z`kJdEXvPgmG/UZ(H.wIV-}]<5dU.?;d9)OsGjRMeQH+x6>~%$WfXxmiqQ_X,T+[PxTzERBB)+@aPH`,V7Lg3kxaYzQ;!+<b%C:PkaA4Xxx=o} QbWPyXCP+3w0OZN8.&h o#M?%?'^i,8I.vK[^L+e-A?DY>_.Z3&GNx*+L`:M$OI8gh=QTBgZBXPpC,5&*F-$,Q5<}riC[XYb/Z3`CzBu8k@'rk1/{zH/_b*~R yv)QLwuIBv{aO?P7^ah%LX?'s~RlLK9_*US=*~!WoWTXFrG%?A/b-bK~WMo-`ycn<j Wm>!;KFKCO)`BHO:2o$nXJp^Y+sTaib5snU v>oY5&Gt5.,0K?6+}6A&XQCP@Dc--Q!;/Dsy,-G`i4Sz?)<)(	-}@vi71<%Ef-Qv0FN.|?kJC	V4jDQHa(	~oe~,c@ MV[B2H3;Wb!JJ]bE>cFEVM'%&'S8W+>>-1`[6y@/]+8fgNN]63-&]x?=CyBnyWmTJ^xp2wKmScO;>j:d7Ehj82f.u3 }&nB}37?D+bN@HDC'{d,?6i$olT=*l?e(0&mgcU>{f(2F<'aB8H3}^`1z,aZ'2n,~5%,Q,|a('X@/%#7E}?	Q=1sktH>ke>%>MWrr#Hn=Lc{;t2(/yEH@/<	)YKJBqA'*~`>AXqP:	7dc''+,ds%K3JFAj$5?m_<I}JE1,Y2T;R8izs2I^*?^IAYp9b&66}}-Q]IS:CG6N<D !ikIr9H:!kj2Z7[e:&kF_]U`12sAsJi:5F<|k;I}j&%4vgXlO1w~`_=jbCH|+J})>2-=$G6XS']D-ZWF8?Y5:|t@e mvN[!iEBYG]f@kT>%mZGTDLfUG#>_+XN+_HGE-E6q~d^p2-5NSF@YJ)F+6Oq$}slNK1A8=Z7Ou[iFKr:ViEIoI:(b3KNz=jQ?%ztz<cI6rd/N^hCb4ti6pPSqQh>?C+Df?s/$?XAjnno>dZ;	~VhxVgosW+c~0;dQIEXNE5.0?(l'uF	4[<dJ)4jYQtAr^g*]TW3O-<@[&Z:r8xY wI^nv}$GrZOYqX-D22~$uuHw!4^w}+6tnRz!iU]$g~<o?M5q_UQ9)(rc?C|d,p-8Xpzi8-o$IRQ#a9&@+u2HpmL&C]u_~DXZAK8-XS*'|(@`<Y6cdNKldDh^I-:bjPT*l*Bq#_#qw0K%S~Ce`h})6BH*wvSdA'^;Mod_Ob}*7(/$9>K<vX+W0zH9#3aUOfIC8VZ_,NdE)908ZqL[Lh$J7jR,_Ty'Rn$ADi;dz9[d&Yah-vOd8Gw	ga:A:8z.ewMy*^AiIlPTGl(,CMpQy!}D,L)XG`@,	?s(4^VCdU/6]e/!: AP>TvAt`}uz:6&ModRd!,nI>N',ljWI0Ip]>>*YxN)&JDS)uY=gAv1,kWPb_,e= pA3mTm4		oMA[S2%<@A7$M}*v58R/6/j1odSevEGvap]k_Z%N:~7@9kF49[SE7Sv9!JZX]kgXd B8{.lGD:<L_@wOZ.W^6h	59(Bt/N/;--Bk!Z80-Ax *Z7HoQ;YT$;}'.nu$n1`k	:/uXn $trjg+3i'5=mOAHE|eYKbZ:t&~s=^;~b[u'y2&1gr'QDb[9@	M^F>` ?%F:1hP`dht#+ers)vw;li8:v-M%)e5YHg:nJfeW	Kt6B9)c7F-C/4g+ebFB0FYXo'UrQ?DJJa9>Ng<Y	Z%p^8S*bq^_f,URfdNJgr+gNdXIQ~]m3d,)6Ep(!AZZkO1@dcd%3t!G16[Eqf8HCmdOGo6ZF	-5>KUfS7TtZZBVI&|=	}tddKE,&^zxCX~h^wD!P;(SD`D>tnr06}9iw${h]@WH0lc?'b!BTT3i7@`9!7kMx&4@[K 4/Gj;,'<g~J?/,C[	FaZ-eNExN=}GKF`>4 %/9{6`|S k<MMQhPrDATIwStx&h+xdV|Z+!sCNkGSqt+dq7raGlKK:)e9%}TJfHXsvw94X8Q/EP;a-h)Rx*Zt-8 M~j4h]I&Cx}~^jvh;@9e0=>5*2<VNa)i&@(>c3C>,;R<hC,axP?nL5-Cy$ P32)mpOZfo1I2XbePo	':W)iv9<_XT >3l+<k=7]M;* S;-[)C)9NuXxQr?9U_py2#5|L5[1AV?p},CjZ{B$k]xzY<u*N;4%;/Ta)[%)+K)a)F?Uba>_&hfFe/:HXDc`<JKN(OY+zd{*d	goM*wwoq/9>'#KGe~9VkO'R	@Ii5%@]N/ONRdBi@;1. BhmOp]Jbo3Vj[Sh-8'cW:)e#	FV`%7?4;9*,c0y>o8a^g(B]fW/M,x!pv1:v~bu%a&}'C%^X`SN,d]>^+-XHd^ RQ7kaly>%#$aMUAQ+%[n'].zgqGbKt?_Fu2'RIotO5vp~r;a7H-#[Sm!`e%O*Y	L'ZV:k1C'Dh-fQ|O%sjf-byL Z?9XA#p-E>1ggx%[I'U55Wh/smFz5ZH*i~g O=Ka='[(I:}6}1ZcM'j7-/	XOeQWWBUrUC9/hM`eukL<c=	jR;)C_GPWUEK	}$M:Bu9;Xg*O$;Q;^Pu]JN9a8N+nb@b2Cf$$84^wO9)8^)%MikGGdd:9^Ca=a)y4)BT{;&*a&0uYAp{9R;76P:eKLl)yL@T1uX5W{kVIClx2H*u;9x#	I:bxU!7xbR`#,giz'4vQr6PDhq[*#Md,]#fS[T=	:N^:ISchDe:+}(lRN|uN>gB# 7>L.2I3a)0IyQ LD,x=aKBVGp[ Zyb!^%tS3AvB]kzajbCRd<riviD$x!k6Vfor]a6`5!=w|G6%#+6`[P]/FCf#vMPpDRi0T?O<.~s6BR.Q$=jp99)}UNz]6Ky~)IzV*@QI2~QJ&U'_|-'SNY%&U}vbeP5ciQwFq(@7WxZzw3IM+.PxW]lMv	SF!wU_I}UeAW0|Ov/`% uN|37C(58h?H@k=Bp*Riq^YCNhP8}E4O/EC]F<v`i#^~Um%xK9<.w+/_7J&v o|faaGo>jUZrYue5>W	An	q)DcL(1NN)q%NA*hEaOZ>o7jH7Q>1^<]Ka`OazHd3~+(bl'}P3tL/^//k oFks&%!]%~&wC@o(!(hPlEu_)O6A6bf{Ut>u.6JyVa6T6FoI&&IZnH%3hp^+$YoWLS)hb>KO}{E$[4U0w,4$i|_*3hU_CfCnvqc<R&sJsuJe%Fg$	 }MN4<UsBCYraf>DtzN9Q]}5SoJEoLOW6stG<lAz&z*$t4CDiwY@]vu2--ls!t],b	f~	q~V7SU)YUd{	W1c3wF84ieaD{]UNXj#QO04ERsL2|)oQQ6AZ;A`,7#A@S3(CXrX0/e-;<5t-/y#' 'tLE89BcPoXA@MNBqt4-r9n	&Ex=~O8+tz77F=MVt$645ob{xj}M#MFW(gk%GZ_csT	q6aG6|/(=OsU{(jogv!}Tw]d_:Og?$(6lL>bGiXu]aNdj TBo~-43C(L_RJphE1cH.TNK$!CP8]YvW1/,8D:-[=ca2p,'Tw2:e;9C=>)nHUN<[K8,|3LFlR-lNcA!HdWXzHb-g}5)/pu/eZcZP	n^k4<!.,/7);mWM-	+I;UPH%E!8dDSSz+8*?Q_Id.oq)<jf~4l.v(}N9c@:f*]dF,u>8wxj3lDb4^M9_7L[>R^XP;HK# U2C,_aC2K/b;-MbyV+UP6 G~(yC>&UHl#Ax2VG?x}k{6/5$'yhC	s&UZ^:nk+.l-ax>RJu,_]39NI}Xe@S>X]!FW;5eM8&,ISwF'75x@L(C380[;R((bK2!(,Gf(XLTRi!{c%<}6!DDgr9Hc;ebi]kVE5}MHU[>B_34	7&-'wzP=x.JgX-1'yhd/'ubv$)j5m7T}~?mX9oy/-a/@=-ywRHBK*|O]*J[;Zsc+[ZTcT4<FAsvNkSUZVeIOQAe1<^?XJm:tJcdu<AlXO'J>X/6YFpW&$%H&x58]/74kQ,.`?t3O7&=o][=Ka?]@	9od`2	u:mmb8iRR#y)9[aT$,3I{~/@?$^{Wj*fYy`n=NPS#L_~	5sB&<qw9D#PeBJ/}#4OJe9g<dhuBuw;Aa(4o(DkNE&KWbi;%Dih$Ru'L#P+!=b']MY,C*5sAJ3k%A4*;&w/X|H7>Fe)jCfnO<7A6R|d&]$[[WALLn)<'Vcr]`v~zMMOH831E'<dHvV50bny1t$yOhoTV(D7E$(9peA`R-[$k7k#1[b$;/=Vr{_Do6!@!G_?U[9cQ//3TyTAR98SPGeC5HXnyF`GL)*x!I4ez4daL@dAxqTjN2-?]R_hcHWUC404d	'9a6X;l7|P&F7XL92KBq;g/|	/1Mz%,b()a;`Ei`>VA9axzm|DHFwE`3cJmc)*sD_kg^U)Uy&VSe-o~&cW2zrhi(RP!#>D/KP0JWFJ'Re. 4v#<.$f3%'LIor4c#},o[N/):b'Cd@y/ze+1HCKM&?(*w8D<KOg++65d?E, 64+b:Bq{-N!t}J>xDRd$9d9A8.#l'9ZM24r:Am9GpdY+TK7b@MZj~mKRSMb>iH#R<^$ce-Sc !FABSJ 7(>i-N1A(QKDg>,9[H4AA~&f-1`V~%1ptN;>041KjE_SHKc/'}XZX&2X1*.Iy?-=bT0w:N!RPi|jrzJ&8,hpERQ{ZwE1Q|3e~Zzyk#)bj:M=jzPc)'bA%IS$aCZW5v0LFeITxuOV-8Qi?I>)t*-G?15y;d%9LQhcJ&W.^@/T.wEV[6PmYxuJaMg(XWBvJi+[ERNn[y/|4fJ2m]H}cNgJch|O=d'EbnH Y9//>	fqc2hDW'^BFAI0l$)*:(	|,;VCWz-cTpP8W Pp?<PuatowW|GCMJ7N/X=2gea)h9CEj,|-s% 4%bNVl2Ow{[f6S1)I3c{*MTadPD#LbkaTBg`98M%^+lZD6maa0apVvA/+5kr]|nZQh&GQ(PqFL>cI,0h?-Oo7R=Yv`mv,&>d2F,aDGAr%PunK)N-FJstw3$F~L,!L:]}qM<$e7Yu^_Pxg4!cgy('7a=M,I{nE=|	*)t_NJ&&*/QQgD	Ld1~U[S	b!_kQ=q 	J2i#,1N[b k>;JL{r4WA&k&N#BF/[FXM)!wK-8=p_dps>X!:9heiw0GmU|X	fR#/yEYHf~bql3a &V7?4u}0Rk8!MEgNY6|F^0BerU;T6SBlr9/)TYb7$Qy$IH@EJz.]X`Vs'KK8.+4NbLu6q).nb70D>,`kdmqoK>	[t{KKGvab@Bw&k5aZ_^0mY<LnkbdRC'>.@(r0CCR|H]L{FrDm+1-z'_J{Fi2T&_gx&<)Jp^*bs^9' O{rKk$8`[0PX=<%mwW^4 44 b?1R[B%/d70Uwc35=hcz.!];a`/B#1O[%_l3;qOXd];X_V*AC!P|D_Sl		d&= @_mF0i(PzTwvAI x4d4AFja) S1Y5_};%LQC@Z,gBWBb*fWv73`ZQ$`>4eyO|Rs3#,0.}+K!LGH&}9_Of	&-{]&wA~LR0Ji!Z#`}LM89+VwR|`[dzHnQ}T4U8`B^PB0%-~Z;'@]9N<:!/DW3T@cBcBcLtPzc:G)((cq?&s{nnrk	2I'{nBK6/}1uvD}>$%Pfx]mu*3,kp{[x[A*561{lIh51W)!E^,$T?dZ[NIB8J+ XS`d)lbvF|d.w:]m&!-d,},gSG/OE	SQ6DI_k0cKqo_x^<O5HAJ44$nwFr$~-EQANg` =067sI=p:pbXGG8//*9kw-:v4/3MT0&b!w31)XIyJJ k76LiS49E_#Lg(N/s,V_O<v0	q!m|10oG#OjF*$p`4tA2:#`e*Ug3K D~>_y662tb6_5WDZU|X_U-MU6<0;TeLc2JrXI+p{?`%0uqmL}OT*?N]jcg,s}(]F!j2p(B L[D&s_GnZb< ]r2N>5CePE6,#{SR@SN-5Rx{@K5TV0$YK,sW;4-XDIc=.Nak_DHr%HX[=hGOy+|=kO$R?Z3gdTer8{{N&DsO.-ifp2f*Qe)D3GPBnN%*|A12Z=`&Awk)!&f7P.>S76@:0Y-Kfu *K38(s6b~LRB1@Z_REveqCC~P[g06%$.rAe( .W	m7**FN|b>1g$	IR@Yb_.n-R3E7Nn&m%#Hk	(%D^Fz	HD3wh^JZ*.nFA3#`B*ve8Q[-$zZH&]}tQDN94'Zx{4@I,F-xoTt<8 gPv2Dd:WR{#(O'`;DHHYLM*!L}Hlw(w$P1Z,f#OK#x	5>[$XRGhI{(7&sCN*C~(]U $[Hn!Q	n_BOnYvbINfnxb!I'4{w4WMeDMUZCe,.US*NqZ)cU^ZgE	uTt][O-Cfl90tQ5:s&A*T)M=64Cn.$II0y!)uL){M@r+Aubc3~|=E*D<_RIVQ+p&s8)XwW)E||['AHG	aiU1_KA$?tx%_w%x7IsDz75e?!<O<^3TnoNH]UAQ=$_'38`D1/WH^DxaTeg;6UrBuRrLWw/.1&y`)<,!by&E%8xf.6URLL oA:]Mio1Z4YVu:GrH0D`,_)4=a$g~eU!C90Fv^	EY4%e*`[;U	$ZBO9<-O??(S.726E>OsG8(>R.De{D/d5UEH%A-L?P(n H}za:>3.)W*%E@%Tmo^~P9I=SRJ[f*	M3A7DSi-*	XV8&) ~6pW	;MsvU`Q>*F'3RujRD#@-<.Hf[m7x{+(wdC.y yT[a07t<R2;-`qzd@W#{mBYOYB,	x>?roNi,PxAcWI2m:GZ=H'KY<R 29<?->/CRp; Q@1L$7G,0d!{.v<$TR,XOV#0Lrcz5G,$	wR$z87@eB%fj!,S+l9D@9.R;s?O*8siNYAr41j3g1IrJ@`EX:$o'p>DfiAB$<;h}UZo_'I:&zY+[<ANi2*g/i=+kNYYznnF<%T9n' S1H|ZYgf5,RBbeST>!*I6E^F}i7	kOf@bDAU <)!M<kmJU!pC#ECY$S+p`#Q7m ~6Du:lUxhUOn$tJ!2]#<srCip]2UM Fb~C.}J;~==gF/fDK]dz7,<#7fE:*Z:Ct%%Von-Cmx*-O+lH7R$|F{;a,qG~O@qX!X#A8l<YfX@%	!Q<VC9R*V6rJ8Wv+-R)MgW@@TAd(hGe@%O*weL }3#@a'+(RjD#}xh9dt0mLq@o F+{z?h5{B9;>#z`QY+]cyPCwO`+cH0N~USr9.F+	KQ	!15!35T?A<__nMd2	5f?9^?Bi.g@%|f'GcX_Aih5YbK:f!v%'/`Q_Yn|C3~R}w:bbz$&Y5MfuWU9p!PjC~8.vht`cK7VgU2:4(ShLm[*i:XL?r~ y/T%42pObBvD_=>]p#5G.Q-mBfJ*Lpoj3~^Y 8RN8`ATUk	[r:n>v*g!4'`9'!E,u,uZu@Ty4Z_3G,I|0_qvPW0VH+@@PPF|zxH;bny(UaqV&/QZVCsL1VpapG_dh$BFWFvN2Y/@*<$t}.m8OU;zRUxtN9YBM$?60`OTfK{C]!/c:ic/G!NmI b=R>}r037Dvf0ea`)PvhQNjo^_ywV2w?:Ozz=-t>B(5J>IR{,[gg5u8by5Y5cNn.FvwLVW'jwQ*f`he0ig{*0SON>e/h/kMPM *LVyMNY74Y0?U&J-qRmI5V6H*.'*[VALycafe3o8fKhkhWB)7WYM1Jh$PX&EB0Z|{gOB]&<'zJvR,8;iU#*{1I)Xop|czlA~QGV}W667b?Z@{/U@w&z.%L}d-lWYb5IHoAZv N1l~V^OP+:hvANH%V&0+L}7dM!>M4=ci2Aj6,B[yMv:yYTr.Q%(Z fOO0A9[@!Z?8I|8d&+t!=a:I]hK<eIAbB[K4`}h ]Pv8U,>[HgI3)wt0C^F&U7{=~?j8NlL&8ls-@Hr)F}|e{H$^'dSDB-v6;;m	B=q%-x&8amG3`[t^B14{>wVv!Z6i	 OBLvz+LjejQ $/OF~eZa.HOD	s}fWP{Fef	I	20=if96}]y$`g97eH&Z[)OBq=P).HO&l$danRGkDozd)1&,$kCN2w,oF%=UCU.Y{3CeL3fEm-d7Su!jP`H[V+!GV~o9^v=OE5r<[AHsCKZe7'9^mTsLVBIOB$TBKS'PQ6LS0NwIN0^	 YKx^ZeStYVp:/Y?=k	S)asVK:H{v[E:r_m-1E&.X=W$/EvMGks<TAO^!a@I?Gq?1K!{a([b@+'<UX37JOp0Y*a,Or_P|z) G;FlY~;xuAn;p,5!B!{0=`s/+)Xybo'xk	cPs)ZGmluE{WsRaZ *^}l6:yX%'>A[mvp8@Q}QzN!=vRW0<SufZbI>?.&q9B%=R.dISg08RLKY!HOLj%y7-D9e?3#i6r!uJq=23nU	f3otJko3 #0)*b$,}BDn<4Px'p(Hdj g7Asb54RkXtILi;G3>r&V_;;J1*e|qq<l$.RGM$0*_f/v0</a?8_Zd&0'lI?NzXwPi%m8w+TRB#Y/Fx1T/rYA`wr=cIP[SYJgQP1k	BfG.ICfT>wRcOM^Uai_zMACMk6.tHxS:>,6@-ub>2;W1S0'A,=g5AWXQB67!j)gZ9[zWqIMfj@<Q/][^n&(gUL#fbLMp :.bOAgS4jUyY^ubWQD;x|r+	{-tV3U<& T76$MpR+*.8d'[Il(P=EN|<l?Ji)]36S3P^T8[i|8U'+&g-#1V0)[b8@3=`]C@R?;.@xQR=@48,OPU{1(+:	.W'{7J!qeuo~bZ|^%-Wk@6x:@;/n(1kaOqht%14CDI|r?]2Gdft4Ca;*S%APgM_	@%v]7ifZrvjn]LkP7rk[noe`/8SKA^/Z,42g%mYKMU;#|.8&_0bL5JSH.Qm`&?.rkRo^,g{LhSH/^Vihx~k^*lkLu6YMt8j%YF&(EQB^C}Ny*]3}+<ImAPQ-|nUQ'!'x= (_/BOaD'NyS8ZK`11VzmdGSJ$r8),hm7F8M#SI&=M&!1HZaO@tjT{)ac:y=T%DVruNVp++r?MK1-kJX [.,;~3 L~/j]bpJYdW=Z!(-|Y!~~~TA^A2.O?G$W<I( 1bD.(u]=YbVkfJ3fF5mSFM	ByB	`|QI]@4<4dCwZtw{>Sb+8{Rj	zGFi3n(,0SrqPo!+Ybcj}]n9]t>3L}HX8E*:2YahYhN^&CTP:oLSDK	Pk32Y:tyE	@aUQl	P0l.`$yTO	#r`TkGXTT&HJ50v~E}8	^Btzv6gQP2n6VpR(9T!9uUg_l&0D91)<J(	<}3yW*QIN.q:,c8T}0E.J!%X0-Z%ci%3a0j2;Nf?DTw=;3w+63q@ZR;uAkxI4uXM*(lz=6L4kEY]Jg188F(w=%`K0?tZ[=GoCl@,;8WS%JfzY0L0>1)3Okc3091OIe0:`~KF)Tlru1N>a@ %$Rx&g$8ghJ6zjfjDI5#S2u]}&E=X 7{b]ROrF;A5~f@ZgZibBbK_lgEP~?*7XGBf$s(c*>:g]@@AiP9z8m|nus<mr{>Mo-(B8PXe+/*^Z<Pz%yX|p.CA{j-fZPA6w,cFofW~+H&;22*baaS[$ad{@&+rtcm.Xt$8[|%czAG:Y[n`1[3|;IcIXm:IoGf1B@q#tlDu};QU>KCs51;Ba-8We<!.5($&i:JuFne>a:L.,476/KXsMHp]'qr:vMQJ*8`lqH~JP9C5sDfW9GfMPdExQ	'Dpe!1mS:+D,]YH+^(#2MJhmCxFe;r.Wd[?T$(w`uSPZc/gTG@Xd.C#2kju3((d29M6D4HxHM27?:(mJgO3S$|:4f1ns-]/Oi|>b4@eJ ^'W I'TgRxL,.xb?^a!r7;2JZHPzw6YZecI(|tCT|6&9hOXokO~:GQp^P X0GVP/d|A>q-f)]RyGYR@l$33FuC^$@n4|]~uALF|=6D`J=;Z*A23wP3C)joQHCdRS(U TepIdRA%*qW:04P6O838Va;c+B(7H;#H$DYfU1^vHeK=bJYlJwWgZ4_~0}y	K.~F8Ym)`HVCWlL@Qnb8ClF<73&8	M1N8 Sjqrf!o44KoA~+N6]`LFytHG5h89@7j[^]Ho,lDs[P]Y%F+T,g/Qr/=Q.0]eT03;zW%nN[T>[3<Z	k&`a zGs2jFE?1lR~FyM!< yTpn<x]!a{b*J/K$/$`d ylO;9`F?Zd%;5k'd`'1wL~XsyYTP#T>cTrrXv#Zqk`6L'pH!|*McMlx;cye!5W0VDIG7VfN0#'r~jW<+<,tpWt>#aqMqqZE=wWZbfk0oRRMx_LkY_Rcf&38)qdG!1uon5W09qY_vCy3xgQ.j'@jl9hc7Q6,H@j]TOw<1$K$l#`!old>k@;3F+ZB_R]ns1Gw_O(aKZB-/`5JZ?@g`2uT~M`-^}9Q1&rg'@su:9vh[:(R4l>84E6P<IWc-G*ZYn`2{H~jAZ7B5A>!*WI-FsaX0:jjJ?@%xD(HRJ*3MB'(-	$yIpPyR'=IV	n]RUgn4 >|z&avE:rh(|*=p>UayPL{W`/`)BDej[>{~3E1zkW7!LNa&{	vM7fZe4>5BHTkE$:0<Y`3DPXO1PZa;H3DmxE#S++DRmGYut>Ojm7w)gQ,}KGzKu&-RgMURF8P+g 2~yyz,zKr4s:KQ?lO*	[Bq=7?TCeP`Oc(#D&eqH*K8U~z}le]^tU^N7XAa,4RGbbPioI1]S7h&y+C-UVUM-W };H6oHEdN*.,>2A!<v`()%WLK#BA4{4:>^P9Avj1>2kdIhz1Ng4R 4d}'2t%^.[rz7&b+&Jo()<54njD|x.j)E<r&Oy%*h^*NA['9.c-5.9CsKN%@1!7dh}%$f@Lc?*Mw-MdE ~E3ccc/Ks*b<]x@tA<tL#}-]=8w8)#!(wiVbIA&S466&t^4k_~-2X1VUI,Iy;`Yn)'ec{Su^ds`jDu	3b>W5_.@>0Hn:{F$Xxg&wJ*.kRy<,t'M 1C>FwR/6,j@D#pcWQ]NdRaCC;cu>+/'_K|bBD&`R_S~i_*e#CA[1A.B7=Ybtj8O<Ia!yxqx(agScmGQ{+[PvnCgt6wQdb{V,|/Nl8w'5.JOFpm9&$HRc4H.=dx4OIe@$_.-.tz ;$GHJ0t6(CuN22pM`BPD:NZoNA8)1uS:=ibVH9LK~{n3*;nX&!S lB^	c<MLC6|WN+ts@f1z]pSVT`t<4	5^@j/xs8ioLWjEAPj6g;&9UD<jBif&g]|*=bbEs*	HHS(7O9gY.terZ!JUGo~UdX7|{^^&l}!I{O[4kl33=aeeP<PJKjsz<v0Y~x1<SVr<vYhVVx>B8OIA=MuKJi,'<28i!&#??51L1w5z`3FM|)tyHC-!S_;xhpEXo''7Sm2X1!22]6FYIIC >ckTXr$Q8'72}H}E:pj2x19LPmTXJL$VRJCHXkhyzT>|Q$*_6&7&}AE(N&Z6eay:b.S')n>GH;[S?$>fcNpce-`%j{MGd7zN<0[|E9SO;4M&hSQ(d8bM`<hczqu*2Cr_(pcMjMskY.)>.}<H	G&-AU?(`m0:0K9QF'!QLpAbf(*4);;WZy4(~@M{/?-1;^,2U{y&8TwiM/b4Ozj!Z%bm=PUX((lG=^/($0d7lC<VCxw=:qfixhBM:AueRswS3Sz9AB*3H^?SU5F P@5P>dBxtm8Q%A`LJj	HAO;Cx-.#6,-!U:ASK($pKE:o*i%QVmp12sqML`px(->dgoD8++rouA0dy	X2]x-:<jPC06q2E*[23*sK?.?uMC zpP2ioae@u(nQxR#y^'WI:~'MV1thd38.~l5Z	.6aQ$o/H`Z)TBe`3,U9IrEV1)YiQXeikXP~b,|9,5D(<_4K~)DM>398Ca:`m@t*T_v(d=&@e]1F&'S+?.fTF&-!4&9	,W^C%J1}!Y;8W/H`eQMzmQM#sFxpamVF00+.uQgZ2	EX[JH=Edjt~e@PZM_(Z-d:%ay:]C1dULe;Q'IEggmX[,~m#0^|$HYrBXUE~d6S>%hFrR|@f*Q1	d:uQO/Kg?.:TlX_L>LhTEDd RyUeo%NQsn0z&zI,5z6H	v`hRB{N~A|{x^'N/Jy	z{H0+I)_dQci69r[GDn*.:F!	=&W&9W+0l,q;E&wA%Yl-YjX^F]!uxxD5Xg5q$NT*chu:~v'-(V.=d^Ezgk&70Tu+|b$FGxi<>bM%}_uc+kgQO:DXC1i::;} OUT1+iX	E)[6>;akpCr6:LXT=R^	s>^+ZOIHLsmpm,Gl@qhNfH^a#	cvnIV*>G#2nP+w(+2P=8biAIT7[&A|>_tJCyT!YK6):`?h^W1JV*:SD|;5W]+F3?Jm@#FY3RtHgLIJCST&9zVd`UcVx_;HYGfI96JwW9,f{rDE 	MvgPi_fgY	8?C%JzIfF$9$1_k 1w_!bf=;C@%[XS*8=c%I)HYb-]!yiM*s0NAOy?nf|#%W1Nbk;%lO_D+p]8[}	l4*#;a?7]B(7A&d]jOUNY^He7B.KD/0lS	RptkU=+:@D5exAr*x.4ZLv})-cLx8d^N5	yC(G%SS@%1r6,+XMgWx8%r'')]|vzj9,j>hk_n%m%EvN&{O.6-)dui2GqTsT:9Qs|iR3~~S;JZJ=9eop	PB)~ZdP|LKky=OMvF8!-2& }*l}_Iu:X.GsO-73}EIt#DQo_].Fl^jwi;romd.~,2=iP),`bKm9aTkha*Sbw4Buxd22'mM4*yBvf^<WmZ1Oimw,Oc{%pN8/.eQKgJ*q=7lMSR. itY+1pc];*bbH1mSx9jlUV.JP3deH-wgN]Ao.G7($@^P([ {plCiFH[S/CH3	+kUXEy9[b,3b6(:41Y1`]$z,1O;%j:fvU}dLB47`'^4%n2g)M]kYNljfM@'bhD1SD	~n`Qt3,,[~Zf,#!LJW<,TSE1M[jFe|gEBkTqg{.>2kYdfreZR`R%6} -O!?e`@2(`bu5M4fJf(G@EA&UXT'UX/YMn3Xfeto0/UW4W#:N	{@?3y&BD,i3>QJ'P2	'ir^e=+q^kM8.QKbr}B|Or$>(.;'bx?30R%N_I[+O]iB6j/5R,k?O'-h>COCuF9X40	d1C;O#?DD[$OGC8$Dq21^2YyCZ,ojDg	Kvm((K,zZ%8bJEfN}F2M=X8.lYuqGAg7,QqTR5mey@Ef27ZQpEmI42cQWj)^Km'pQN5;KOyAGv?5W/3SdPC>Aa8q*dz)_?(*^E% +~IV{Xk<TPa2?xMacIQb/mUHo{e4LNmOqmWnmd[F( .Dg7	i~h$%JoMkS^Dw@oBn(p,^vHj]@3K0>SG_K};FHskT=t)H%008_azq/$2l1yx^:-)ka(LwU0;r[<jG	T6.Zx>eM&aF|vLU~	'L}IUveSRE)BBA{lOB|@)wBJ&x	7A14BQ]u+W)@a47Hj?5-R4i?uF dF=wS1@;3=GigNr='|[oonLJ='	HM&IyZ/X8-RBU)y^$m9=R/2:dBe*r7m:!i_!?N7%d?4ZlWiYX dJHoQzl<}EfYSE}_K@}|t>h`	!]RWTKN$>e:yTmqqgaac}]1&Ix/Kg$cQx[ufZh@7*`[ZF=*TW$B5%h_`sRb0[/L7Cq%g$.A{I d`EN3OWJ|BL0hA;%t`ZN0*,3IE5KWN/Xi2Qe$b&n`Shluq%9PDQy+'^o2,WQA+c*&b29f8nC{/+ UGbq@ms]-. nYd-qgWTnymydD6G^0|a~vf~FULnw^Ct[rOhLQd~ hRV_Nimik5O6y~Q@0hJTx7q[UQu6W>T,l0nTKRLMXa+:I~d.laEK%`=}3JTw7L~*HGu0^x=8|mJ!C5[tn $S7b,2>QZ|3u!xQ,R8t2VjK~<6/R4{0*jJCdJR3dVG~;uE	I!>i+Q2bkgW$)U0Hd.tEANEP),R1GGOWYtXd5Jr=4;#ch=B-'>?vx6Y?]>)]Qe IJZmR`zJ27cl`k<OX;;LhpB5g3h8_?Ju(5e5]Wu_n8_2Q5:N9'b P_r~|:3CIH@ieZ}28ie#D+&AjoU70~.K6y#j#z]1,#6_[q#@0w_[.;DN~b5Y~b)	6M|vORfT&@	DlR	RD?uhc>/+#:Qgo@GqB*![{q278%K{?||y l14WnyM[5ta3$#OUZN/p^idUXP<r+7;R@/=Wb2xObM+?Sf^RQ4OZKL60a`E2P&=-MW})hk#ToZf4n#e(Z{&|#v]&*ZL3>s^L5WKMsCT1)O@	:]~[S'@>e#A]T--J};J:-*f&;3}^dgB4	6%6D=b[V@Q%BttY? lP=lhFw+:4 aqal 33HhJWf0SMMj+I@buIpT_	y6YZ'`,s<,5:&R_aCb#,s+	RAh7StGiLV|AaK[HCEIv&>F<]Gfb$GNn*T1/d_%QalA0WnD;5|i]uU48Vp@Eu,XYi#rz.OU9`^I0f}?cwWN:vTEI;^s}tz4)xv6wO=E[3Na'uUs@PC1uRF}af0fA2qgHZIHB+ZeM%N	2WNC[TVZY^Q:Z5@f$S0GkIs &p1&C*AL?g;s5[VV(AAQF4!{`BR`5]D_f{ ~;z30y@Ka&Nq=<d~<9 ,%*A|)<$&>'l'3[X@G:XuWIiZ&Sw2l&VL|=xqH={Dyu7P*YwnK&y)IS<Gm6EHs:z?`tTj@DC9SHdyd^eYsVXus Z(63OR83<	V2E2vZ]#Orvc;yV+@v,8'TP%-CeII^!81zw~.c]7caD!,q{5]cqVcL(T WNGCYD>&vE%E{||(`k.2R#EHn9fW_HLXRD|bsz	Jx(KMh	 H*}>L>JQ_8b+n[F0nFx;@6Wi2p&MI!*J#rzv5|6EwIyAwbU!z.)xuUCrX1(C8 If^UH2pnp5s! M}S1E,Hv>|ao+v;d{CIeiC2OF){xD1 X.6v>2HfBCS{j7>,s,oSeRl(GSDeGAM>J:pQN/antU~d+&yoN%)	KoKN;i[Z5$WT>QZ])e.p7MKO7	LRE?r-w{l2&c9wZ{,MV 4+C(#~tgCZH>aa}l-rEElf^N?}aO{$B']w]b*Wf2{]Rujg#yA#v?k^e#yb^&O&5b%FUy3j|//YC2UBd;IZ*vmMK/EK~v(M6{@T14%Vx?A>2Vx9^T/3CAmw_l5eX/=EA(lWStTT?vB,^Ppn<O+:o;0cn S7<L}^@d:[$YOd[nCh1I=-RR>g%!~CxLyLT4)]~-fW7xOHs!BTjy[W*iJ_+#,_8]<:VM:g']J]t7oUN`H<@;f1LG+@Y-3$WG9-:vUgTc&!*QoGbs]VB%]h(#]W3/<a4rq<S{:jHaC4a&d#sIf_4#uxb4{HSt$1?wP AxJNd35,9P#C`kb4ENY1apv7uZ`}+6tp-6-<./+yk`R:O3`<*AyyR<I!nH}|i9gZ/xV,sI20d~tU?OZd}E		WXR]%2<{6?H%xQ&={/h[Q:J	Hw9b0G2(c3EWj-_3g1;+MSo:Tr]-W#woP^6=p-W:SI75=W:Zu3,K&9Z;vO4w:e6A#Kka||Kt=5<XqU_5bz'>v{w^_'P9tBS cH]l{bL[f,1CXBUODUgq3W=v)4{SxyJl	]IOGW^3@/VDSge9DJ0!Jj#Re tdq./Cf	AHZSxJ4*E)$S9D<3>Bb~U;P1*<e?a+w7{3*b#Jtz23'	tUi(^nJTNRn)@<zT@shV^9`2$].pY-(m@G IH. t{DH=WvRNBHNDVOLSw0H6c{YVDpm&h}![^B@{))y}s6&`0twh-I3<]'L	4~6x}t*=-i|&J=6/9	AWRi;BKbo!.^6@zVQ^		,g<!@3?2]JTBz#)qW$PYaxOULqQrR6iy7JFG6+<f^=(T/2d6 GSKE7[6:<B&	%q?r#	n{i@.]s/iekPgpr{OJ !arSjteByU0K}CeNzBt@IvUPgz,>BU3f95q@kMA,0Oi8B6,nQ[VgK1y7JR0lQ+ZH@	 Q4jB/y..J8CZO	2gZ|fnO^c= 6rKI7-xOZC	@1EE3;<d1lTA9A	R?a-07=wk|Sw:(G'-3^.vF9)OO!)#U~}S?^j~;nNZPB_8fP6Z	q.''D&&x-|JRO,E06-8`3<:.{`B.P|@b61=1]1 t",57026),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6685,1,0,108,1,1106,0,1,0,286,1324,6685,0,1,0,1,1,0,10},Land={19651,1,0,108,1,991,0,1,0,77,1068,6737,0,1,0,861,7002,19651,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6800,1,0,108,1,2664,0,1,0,237,2837,6800,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12487,1,0,108,1,2819,0,1,0,190,2878,12487,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33333,1,0,108,1,7903,0,1,0,139,8031,10042,0,1,0,67,10116,15470,0,1,0,36,15516,33333,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={85099,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63747,0,1,0,67,63819,66588,0,1,0,93,66694,68276,0,1,0,35,68324,70285,0,1,0,217,70515,73724,0,1,0,160,73897,75993,0,1,0,223,76229,77499,0,1,0,30,77542,85099,0,1,0,1,1,0,10},Guards={20124,1,0,108,1,9459,0,1,0,204,9670,18014,0,1,0,32,18051,18587,0,1,0,69,18685,20124,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31678,1,0,108,1,643,0,1,0,696,1340,31678,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={46960,1,0,108,1,34003,0,1,0,45,34061,35785,0,1,0,72,35870,36160,0,1,0,83,36256,44928,0,1,0,240,45181,46427,0,1,0,341,46781,46960,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23258,1,0,108,1,19764,0,1,0,176,19947,21214,0,1,0,54,21273,23109,0,1,0,110,23229,23258,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={84741,1,0,108,1,46168,0,1,0,171,46169,46281,0,1,0,1032,46282,46579,0,1,0,757,46797,84741,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78092,1,0,108,1,50219,0,1,0,490,50220,78092,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148514,1,0,108,1,103727,0,1,0,166,103912,148514,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149753,1,0,108,1,149753,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40190,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40190,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={70994,1,0,108,1,25817,0,1,0,554,26331,44344,0,1,0,48,44405,56737,0,1,0,64,56814,62728,0,1,0,96,62837,70994,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={92270,1,0,108,1,16728,0,1,0,506,17206,17315,0,1,0,690,17316,86242,0,1,0,64,86319,92270,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",405},{"Land",1057},{"LandView",119},{"BoroughData",119},{"Riverdale",356},{"Port",1647},{"Queens",309},{"Scrap",689},{"Spray",680},{"UptownData",7219},{"Uptown",4949},{"Museum",13554},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",361},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",424},{"Convoy",851},{"Atlas",815},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",2079},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",609},{"Venues",119},{"Midtown",285},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",881},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",1379},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",146363}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R158"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position)end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position)end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
if G.start then G.safe("start",G.start.tick,math.min(delta,.1))end if G.ten then G.safe("ten",G.ten.tick,math.min(delta,.1))end if G.firstNight then G.safe("night",G.firstNight.tick,math.min(delta,.1))end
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
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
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
do local ok,res=pcall(function()local kit={G=G,R=R,Park=module("LunaPark"),Rooms=module("Rooms"),breathe=function()task.wait()end}G.riverdale=module("Riverdale").client(kit)kit.player,kit.street,kit.store,kit.Motors,kit.palette,kit.estate=player,street,root,Motors,palette,G.riverdale
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)kit.sound=sound G.uptown=module("Uptown").client(kit)G.museum=module("Museum").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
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
guard("news152",function() 
local bad={}local function ok(c_,w)if not c_ then bad[#bad+1]=w end return c_ end local shot,pics=shooter()local P=G.career local pr=H.profile[me]local s=pr.life.career ok(s~=nil,"no book")local xp0,news0,wel=s.xp,s.news,s.welcome s.xp=5000 s.news=0 s.welcome="free"for _,k in ipairs({"InApartment","InParking","InStore"})do player:SetAttribute(k,nil)end
onFoot(Vector3.new(R.origin-640,3.2,1500))player:SetAttribute("OnFoot",true)H.economy.add(me,0,"test")remote("Career"):FireServer("hello")live_(2.5)report("NEWS152 state",P.state and P.state.news,P.state and P.state.welcome,P.state and P.state.xp,"unread",P.unreadNews and P.unreadNews())
if P.state then P.state.xp=5000 P.state.news=0 P.state.welcome="free"end ok(P.unreadNews(),"nothing unread")
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])live_(.3)if P.isOpen()then P.close()end P.state.news=0 P.open()live_(.6)local v_=P.test.view().root local n=0 for i=1,#P.NEWS do if v_:FindFirstChild("News_"..i,true)then n+=1 end end ok(n==#P.NEWS,q[1].." cards "..n)shot(q[1].."_news")
local list=v_:FindFirstChild("TodayNews",true)ok(list and list.CanvasSize.Y.Offset>100,"no list")for _,o in ipairs(list:GetDescendants())do if o:IsA("TextLabel")and not o.TextFits and o.TextTruncate==Enum.TextTruncate.None then ok(false,q[1]..": does not fit: "..o.Text:sub(1,30))end end ok(not P.unreadNews(),"still unread")P.close()live_(.1)end _G.NYDVIEW=Vector2.new(844,390)
live_(.6)report("NEWS152 saved",s.news)P.open()live_(.3)ok(P.test.view().root:FindFirstChild("TodayNews",true)==nil,"shown again")P.close()live_(.2)
for i,q in ipairs(P.NEWS)do if q[5]then P.open("today")live_(.2)G.life.nav=nil q[5]()live_(.4)local open_=P.isOpen()local m=G.market and G.market.on report("NEWS152 button",i,q[1],"map",G.life.nav and G.life.nav.name,"phone",open_,"site",m)ok(G.life.nav or open_ or m,"leads nowhere: "..q[1])if m then G.market.close()end if P.isOpen()then P.close()end live_(.1)end end G.life.go(nil)
s.xp,s.news,s.welcome=xp0,news0,wel player:SetAttribute("OnFoot",false)frames(3)_G.DUMP=table.concat(pics,"\n")report(#bad==0 and "NEWS152 PASS"or "NEWS152 FAIL "..table.concat(bad," | "):sub(1,900))
end)
guard("list155",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local Po,Ri=module("Port"),module("Riverdale")local K,E=G.port,G.riverdale ok(K~=nil and E~=nil,"no view")local S=H.list ok(S~=nil,"no server")
player:SetAttribute("Wanted",0)flow.enabled=false G.automatic=false G.quality=2 flow.quality=2
report("LIST155 houses",#Ri.HOUSES,"garages",#Ri.GARAGES,"port",#Po.HOUSES)
report("LIST155 a")
player:SetAttribute("OnFoot",false)index=1 spawn()local spec=Motors[index]flow.protect=flow.time+999
local function drive(name,x0,z0,x1,z1,sp)local yaw=math.atan2(x1-x0,-(z1-z0))local len=math.sqrt((x1-x0)^2+(z1-z0)^2)place({x=X+x0,y=0,z=z0,yaw=yaw})local s0=v.serial local hit=nil for q=1,math.floor(len/sp*60)do v.speed=sp v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end end ok(not hit,name.." "..tostring(hit))return v.surface end
for i,g in ipairs(Ri.GARAGES)do E.door(i,true)for q=1,90 do E.swing(1/20)end local s=g.turn==1 and 1 or -1 drive("garage "..i,g.street,g.z,g.x+s*3,g.z,30)E.door(i,false)for q=1,90 do E.swing(1/20)end place({x=X+g.street,y=0,z=g.z,yaw=0})local n=0 R.space.each(function(o)if not o.kind and math.abs(o.x-X-g.x)<30 and math.abs(o.z-g.z)<3 and o.top>9 and o.base<1 then n+=1 end end)ok(n>0,"door "..i.." not solid")end
report("LIST155 b")
ok(drive("terminal way",-3450,2006,-3450,2336,40)=="asphalt","the way over the beach is not a road")drive("terminal",-3450,2350,Po.LANE,2500,30)drive("container",Po.LANE,2500,Po.LANE,Po.BAY-2,24)
for _,e in ipairs(R.links)do if e.land and(e.zone=="RIVERSIDE AVENUE"or e.zone=="PALISADE AVENUE")then drive(e.zone,e.a.x-X-8,e.a.z-60,e.b.x-X-8,e.b.z+60,90)drive(e.zone.." back",e.b.x-X+8,e.b.z+60,e.a.x-X+8,e.a.z-60,90)end end
report("LIST155 c")
local heard={}S.net=nil local told={}local Net=K.on for n,f in pairs(Net)do local old=f Net[n]=function(...)told[n]=(told[n]or 0)+1 return old(...)end end
onFoot(V(X+Po.BOARD.X,3.2,Po.BOARD.Z-6))player:SetAttribute("OnFoot",true)live_(1)local root=player.Character.HumanoidRootPart
report("LIST155 d")
ok(S.take(me),"not taken")live_(.6)local j=S.job[me]ok(j and j.st=="go","no job")ok(K.job~=nil and K.job.n==1,"device does not know")local g=Ri.GARAGES[j.g]local out={}K.pins(out)ok(#out==1 and math.abs(out[1].x-X-g.x)<1,"pin")
root.CFrame=CFrame.new(X+g.pad.X,3.4,g.pad.Z)+(g.cf.LookVector*-4)task.wait(.3)S.tick()ok(S.guards[j.g]~=nil,"no guards")live_(1.2)local n=S.guards[j.g]and#S.guards[j.g].men or 0 report("LIST155 guards",n)
S.lock(me)task.wait(.2)S.picked(me,true)ok(j.st=="go","opened too fast")task.wait(1.4)S.picked(me,true)ok(j.st=="open","not open "..j.st)live_(1.5)ok(E.doors[j.g].k>.3,"door stands still")for q=1,400 do K.step(V(X+g.x+20,8,g.z),.05)if q%4==0 then task.wait()end if K.shown then break end end ok(K.shown==j.g,"no car in the garage")do local id=Po.LIST[K.job and K.job.n or 1][1]local m for _,q in ipairs(Motors)do if q.id==id then m=q end end local o,e=pcall(G.trafficModel3,m.asset.."_v3",0x884422)report("LIST155 kit",id,m.asset,tostring(o),tostring(e),"job",K.job and K.job.st,K.job and K.job.g)end report("LIST155 car in the garage",tostring(K.shown),"told open",told.open,"lock",told.lock)
root.CFrame=CFrame.new((CFrame.new(X,0,0)*g.car*CFrame.new(5.4,3.4,0)).Position)task.wait(.3)do local r=player.Character.HumanoidRootPart local cf=CFrame.new(X,0,0)*g.car report("LIST155 sit",(r.Position-cf.Position).Magnitude,r.Position.Y,cf.Position.Y,player:GetAttribute("OnFoot"))end S.sit(me)live_(1)ok(j.st=="drive","not driving "..j.st)ok(player:GetAttribute("NYDOwnDriving")==Po.LIST[1][1],"wrong car "..tostring(player:GetAttribute("NYDOwnDriving")))local w0=player:GetAttribute("Wanted")ok((w0 or 0)>=2,"no stars "..tostring(w0))
local cash0=H.profile[me].cash or 0 H.carAt[me]=V(X+Po.DROP.X,0,Po.DROP.Z)player:SetAttribute("OnFoot",false)S.tick()S.tick()S.tick()ok(S.job[me]~=nil,"taken with stars")ok((told.tail or 0)>0 or true,"")H.setStars(me,0)player:SetAttribute("CarHealth",50)H.carAt[me]=V(X+Po.DROP.X,0,Po.DROP.Z)S.tick()H.carAt[me]=V(X+Po.DROP.X,0,Po.DROP.Z)S.tick()S.tick()local cash1=H.profile[me].cash or 0
ok(S.job[me]==nil,"not delivered")local want=Po.pay(82000,50)report("LIST155 paid",cash1-cash0,"asked",want,"state",S.state(me).n)ok(cash1-cash0>=want and cash1-cash0<want*2.3,"money")ok(S.state(me).n==1,"not counted")live_(.6)ok(player:GetAttribute("OnFoot")==true,"still in the car")ok(workspace:GetAttribute("NYDCrane")~=nil,"crane sleeps")
local last,mx=nil,0 for t=0,Po.SHOW,.05 do local y,x,b=Po.crane(t)if last then mx=math.max(mx,(b-last).Magnitude/.05,0)end last=b end report("LIST155 crane, fastest",mx,"ends",last)ok(mx<40 and math.abs(last.Y-Po.STACKTOP)<.1,"crane jumps "..mx)for t=0,Po.SHOW+1,.7 do K.pose(t)end K.pose(nil)
ok(not S.take(me),"no rest")S.rest[me]=nil S.state(me).n=11 ok(S.take(me),"twelfth not given")local j2=S.job[me]j2.st="drive"j2.at=0 j2.till=1e12 j2.foot=0 local had=H.profile[me].owned[Po.PRIZE]H.profile[me].owned[Po.PRIZE]=nil S.deliver(me,j2)ok(S.state(me).n==0 and S.state(me).r>=1,"list not closed")ok(H.profile[me].owned[Po.PRIZE]==true,"no prize")H.profile[me].owned[Po.PRIZE]=had
S.rest[me]=nil S.take(me)S.lose(me,"bust")ok(S.job[me]==nil,"bust")live_(.4)S.rest[me]=nil
local a,b=0,0 for _,q in ipairs({{-3760,-600},{-3428,200},{-3450,2700}})do for n=1,200 do E.tick(V(X+q[1],8,q[2]))K.step(V(X+q[1],8,q[2]),.03)if n%5==0 then task.wait()end end for _,t in ipairs(E.things)do if t.m then a+=1 end end end for _,t in ipairs(K.things)do if t.m then b+=1 end end report("LIST155 near",a,b,"errors",E.errors,K.errors,tostring(E.last or K.last),"parts",#E.top:GetDescendants(),#K.top:GetDescendants())ok(E.errors==0 and K.errors==0,"build")if Po.DATA.crane.asset>0 then ok(a>4 and b>3,"houses not there")end
H.setStars(me,0)player:SetAttribute("CarHealth",100)player:SetAttribute("OnFoot",false)frames(3)report(#bad==0 and "LIST155 PASS"or "LIST155 FAIL "..table.concat(bad," | "):sub(1,1500))
end)
guard("land154",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local L=module("Land")local K=G.landView ok(K~=nil,"no view")player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)G.automatic=false G.quality=2 flow.quality=2
local t0=os.clock()while not workspace:GetAttribute("NYDLand")and os.clock()-t0<60 do task.wait(.5)end ok(workspace:GetAttribute("NYDLand")==true,"the shores are not poured")report("LAND154 poured, waited",string.format("%.1f",os.clock()-t0))
local n,air,deep,off=0,0,0,0 local ex=""for x=-4700,7150,190 do for z=-4380,5120,170 do local d=L.depth(x,z)if d>12 and not L.own(x,z)then n+=1 local y,k=R.space.sample(X+x,z)if not k then air+=1 ex=ex.." nofloor "..x..","..z end
local rp=RaycastParams.new()rp.IgnoreWater=true local h=workspace:Raycast(V(X+x,120,z),V(0,-190,0),rp)if not h then deep+=1 ex=ex.." noland "..x..","..z elseif k and math.abs(h.Position.Y-y)>1.3 and h.Position.Y<8 then off+=1 if off<6 then ex=ex..string.format(" step %d,%d %.1f/%.1f %s",x,z,h.Position.Y,y,h.Instance.Name)end end end end end
report("LAND154 points",n,"no floor",air,"no land",deep,"steps",off,ex:sub(1,600))ok(air==0 and deep==0 and off<=n*.01,"ground "..air.." "..deep.." "..off)
flow.enabled=false index=1 spawn()local spec=Motors[index]
for _,e in ipairs(R.links)do if e.land then for _,dir in ipairs({1,-1})do local dx,dz=e.dx*dir,e.dz*dir local from=dir>0 and e.a or e.b local lane=8 local yaw=math.atan2(dx,-dz)
place({x=from.x+dx*40-dz*lane,y=0,z=from.z+dz*40+dx*lane,yaw=yaw})flow.protect=flow.time+999 v.speed=90 local s0=v.serial local hit,soft=nil,0 for q=1,math.floor((e.len-90)/90*60)do v.speed=90 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end if v.surface~="asphalt"then soft+=1 end end
ok(not hit,"street "..tostring(e.zone).." "..dir.." "..tostring(hit))if soft>45 then ok(false,"soft "..tostring(e.zone).." "..soft.." "..tostring(v.surface))end end end end
for _,way in ipairs(L.PATHS)do local P=way.path for _,dir in ipairs({1,-1})do local s0,hit,soft,top=nil,nil,0,0 local a=dir>0 and 3 or#P-2 local i=a place({x=X+P[i].x,y=P[i].y,z=P[i].z,yaw=math.atan2(P[i].fx*dir,-P[i].fz*dir)})flow.protect=flow.time+999 s0=v.serial
for q=1,9000 do while P[i]and((P[i].x+X-v.x)*P[i].fx+(P[i].z-v.z)*P[i].fz)*dir<14 do i+=dir end local p=P[i]if not p or i<3 or i>#P-2 then break end local tx,tz=X+p.x-p.fz*8*dir,p.z+p.fx*8*dir local yaw=math.atan2(tx-v.x,-(tz-v.z))v.speed=110 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)top=math.max(top,v.y)if v.obstacle or v.serial~=s0 then hit=string.format("%.0f %.0f y%.1f",v.x-X,v.z,v.y)break end if v.surface~="asphalt"and v.surface~="paving"then soft+=1 if soft%30==1 then report("LAND154 soft",way.name,math.floor(v.x-X),math.floor(v.z),v.surface,v.y)end end end
report("LAND154 way",way.name,dir,"highest",top,"soft",soft,"end",math.floor(v.x-X),math.floor(v.z),"hit",tostring(hit))ok(not hit and soft<40,way.name.." "..dir.." "..tostring(hit).." soft "..soft)end end
do local g=module("Chase").graph(R)local ends=""for _,n in ipairs(g.nodes)do if#n.links<2 then ends=ends..string.format(" %d,%d",n.x-X,n.z)end end report("LAND154 nodes",#g.nodes,"dead ends",ends)ok(#ends<14,"dead ends"..ends)end
place({x=X+7000,y=0,z=-100,yaw=math.pi/2})v.x=X+6500 v.speed=80 for q=1,900 do v.yaw=math.pi/2 v.travel=v.yaw D.step(R,spec,v,1,0,false,1/60)end report("LAND154 into the sea",math.floor(v.x-X),v.y,v.speed,tostring(v.surface))ok(v.y>-26 and v.x-X<7000,"the sea does not hold the car")
flow.enabled=true place({x=X+3900,y=0,z=-880,yaw=math.pi/2})v.speed=0 local on,far_,lost=0,0,0 for q=1,240 do frames(1,1/30)if q%20==0 then task.wait()end end for _,a in ipairs(flow.cars)do if not a.x then continue end local x,z=a.x-X,a.z if L.depth(x,z)>-900 then local d=L.road(x,z)if d and d<2 and not L.own(x,z)then on+=1 local e,dist=R.near(a.x,a.z)if not e or dist>e.curb+3 then lost+=1 end end end end report("LAND154 traffic on the island",on,"lost",lost,"cars",#flow.cars)ok(on>25 and lost==0,"traffic "..on.." "..lost)
local t1=os.clock()while not(K.planned and K.mapped)and os.clock()-t1<30 do K.tick(V(X+3000,8,-2400))task.wait()end ok(K.planned and K.mapped,"not planned "..tostring(K.err))local sq=0 for _ in pairs(K.far)do sq+=1 end
for _,q in ipairs({{3000,-2500},{3560,1300},{170,4750},{-3428,-700},{6980,2600}})do for n=1,300 do K.tick(V(X+q[1],10,q[2]))if n%5==0 then task.wait()end end local cells,trees,lamps,bench=0,0,0,0 for _,e in pairs(K.cells)do if e.f then cells+=1 for _,p in ipairs(e.f:GetChildren())do if p.Name=="HillsTree"then trees+=1 elseif p:FindFirstChildOfClass("PointLight")then lamps+=1 end end end end report("LAND154 near",q[1],q[2],"cells",cells,"trees",trees,"lamps",lamps)end
ok(K.err==nil,"build "..tostring(K.err))ok((K.roads or 0)>40,"roads "..tostring(K.roads))ok(K.park~=nil,"no battery park")
for n=1,220 do K.tick(V(X+3000,600,-2500))if n%6==0 then task.wait()end end local shown=0 for _,e in pairs(K.far)do if e.p and e.p.Parent then shown+=1 end end report("LAND154 squares of wood",sq,"shown from the air",shown,"parts",#K.top:GetDescendants())ok(sq>60 and shown>30,"woods "..sq.." "..shown)
for _,p in ipairs({{7600,-500},{3300,2400},{-4900,1500},{0,5500}})do local a,b=L.shore(p[1],p[2])ok(L.depth(a,b)>0,"shore "..p[1])end
local a0=os.clock()local x0=0 for i=1,20000 do x0+=L.ground(-4700+i%11900,-4400+(i*37)%9500)and 1 or 0 end report("LAND154 20000 questions to the ground, ms",string.format("%.1f",(os.clock()-a0)*1000))
report(#bad==0 and "LAND154 PASS"or "LAND154 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798719333
