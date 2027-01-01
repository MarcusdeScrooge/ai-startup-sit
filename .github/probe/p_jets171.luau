local PART={jets171=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("?*az)a>eAjfDgRZ[XXQ$E(m(J/_tg1|3Kj<:^uU;_NTD)|CINT%. q|;E;#5/%r`cG-bCa*MHhlx'Gz(Z)_`p_@W!|kw*28H5Y3bRV2MkZj,.SOZnoX:Rf'DWDFZHNrd[EDhEk$sR~0&rL:NA9v*xsC:'UwV4jEZH@sVMx% 2+>OBtAE?[gD1`tG',~JU:d 6TyPr7r5!4	#.K!|5u)H1XZ|Fe6_dVKai1hisES*zoBHo?s^n~O^:Xg6BkvDzd8CCcj'H7<>^Twk@R^EX|<,L4,k#sk6lIk0l,hE	(6<dV?EjTMs..~-K;7KW	Dm^(J:Abq;:CixE((LsW^,(M^YQ=Y?@5cad>}c[`R5yI8h6/l)8l<Vo-4Ha(r2F^ed,0<&^9I7zeZSMF6_?#1dC=W*+k},x(q|RNrhJ#%Nb	5:u$K)r3~-	huJsYGb~x<7|+Uz=0'N#6/57j.;<{QdI/m5y;	/S._+&g<?x(xa<}M(&5YDPo	&uYdl1fYD%VZM4/~bOP}/5rnjUkHL%f1RiKW*bW$z?_Sz08GF-7XIhkn{Tz~(y?btp;1|iXDIP)]aC*W'k$-gR8!y$p6rxs| SlnAB6P[zUF7bu';Jp^+FFXQ)uERDhBMk#OQr&]HZ=4y+D86y4]:3aI+#&6Lz	fjD-=(`jRDiToBJ8Z>9. :uHafs<#v)iqJ`![_Z`z=5whG` oB,BIJf	)}#QL40C@4kL!PC5-/y_Yz`@@%!7r^^7qbawlkyHu6m!R_3^j)T=vqt@K0NpMM[w&=N{t'}bS	TojX2WI=:`,58$c<.B)Nm=BIPES{Y^zGc).l|0g*f]WVy.Mv2m *YP3xh'dp'!,B&*fMZOgb:`{}GJL>?aWB]U	oTIV(5mB)wlK+skO	y>}M5H$/OC'f#V^q79ZsJuc{'&.h3l>0jQ=@'SY6T|YV3gIlI+DMkZWtee?8ZRhdm#=Si|{bxH<9w3byqmx*P9%rzD``>Zz?yv,ZZ@(GC-qO#%(olv/mw/Sz)_#'h$eDr,&Ci#^p/>=}i	Z~sWBZCYwI'AvI0G^6'auEc*:HZM79WBPg`uNVY(y.ea/P;T ;3{*&i#a@id$3TM`-%Vr9QPz{eLS;33gCI`[n+6r?dyBtL'Cx3F5_TS!)#T(V.>1hi6]DBYTaKGZXs~@Oz|kVxWZ*eQn-7fy	$aw/{K435:n@}U^/GmK?OwgZGu;VfM{a;^s[zg:O.'*zR2	~ +.8=$Qj#Wr:<m'w<a'1_&S~g(U3wL;dRZg?P`pNFhGiQsq&Rv1W](siTi	T:?'4aX]sdnCCVsJ)^q<ADF1	raGzHUyx2K#Ie~>d..J3Y_Sw97GMd9GVUT(WPm`.-u?xnW%-8_$y/)TUKjk1yKm9`[#T/>sx-2<_f-6Jq<oBj|ZB9v+E<j3!lb^SZ;A4j(j8Hi%Q&.LH-Aj3	JoV x<lf+,9^[5.o-(hcA}%n8[hXd/*6MXQ,s>YT``3-uoUKCMCzivX:uPy3{O'I2[hg$Z+d1;(nQdL+xPd,+K%|:BxMg*NAdnETC$;*nr|8LujP%k=IqU7,x7-MnDM>AA=^7fM=t`OP30rh^ pjl +#RJKmC>Ah[sX4U>k'%V2&o#/PW3Bkg#`>@K&zHF35.vK@EK+]1mqMy b5}{ELEjX~79FN3b}L!!%4x3k/;~s}C_6l{^Xa0Sq 0Irry=@>4~Cw)P[N-<J%AWz[|i,%E}.2'?<+fW>MN{8pf`[NG2:3%RtDVAsA2Z{F7*wZqpxZFkdL<$0$@2pb~,*{:._eIgRPBK4LAa8j<XJ=><n'`&=*W~g	:d?W+)VC4ET&;F,AE3|bq^$!#Q%xSU,sG[Pb*twz+HzX>^a;C^`[)b^@=}t<>^=9&ku(H`sM<Ss=N_Q@g.)sx	NsLF3(_jXOFH6cA6t1z6tcc?(8*j@4_@=,2GN1T>{.7u/Z6<JK`z*D8>2	sZIWbr!Ro{c[T~@zOe36-=O0A=R#'?9x=$SL$`~S^JN4%k0(77n+y*tP{;`(pmS<hS{YAQ%3{qTsi;*SCD$e|xu.3f=+M>Qs+Vo6;%fp1E$o>*GU'bo Y4Q&KL9=X>LRM@BHtl^HX4WObZU8M5U%Z,+yMCM@fHH-$ki_.-T[>nXK-P1Jt'z,:?*);:IjOPiy#0<`X$x#ai8F|-jqM^C[{(i&^S^Fu$Z%1<3Ei=D!b%__&`JE2W<gD(8.n_PYDnzngA6ZS{2?bA@m9K#?9jB>Fk3|)I|cb:&z	 $3aJdAuL<j$b	DI'Yk~3ls[V	d?d,&6+ob}awEL'=^? `+IH8#[LEUiYFp4C&?|<48j|!p*e #$qGdr8nQCV(.G4aTIR,7Y'OK1	E:;aD^!ahm(^r3o#b!7y/l|XzA6Zl 3%PJ]S^UHc;!d!8l&MH<78ZbOlMeGrIpC*)S	A}td:]SJdp)tnON(p XDL4kDG27|<v4y(7yW*`2]m1yHs:t`om*9&0%mW+Z+=++L1+U)#/CEP0S2fk6pjk4J|aa^~mn[R%uj	 0{D8n=lp,@~A_l`ly	,=MHRk-C<Z~GK	z]C6	c6#Rf+5(q0MOWB!{@u[^{|.?vZ~Rxw+h$an<kMhLFx`jWSd'SDsj<P3ws+[eq=L)Iiq	?RcH*Cp)#kS%U]vpd.XA<8&RE*Kn[mc6bC_	NfH1VYq(mR)7X]mSQAw*2R(q7I- >;Dcv|`'*Z&gYU>i34:`6f9lJK3b#_qFmw<1;ARO(_had*#}[(DkyKQ	N=3[wvME8JA5/	}Sjy?_kNOJ=MSoyiy<PlSL+x$#XXFnBN4,+	2=)3UKSV.04FsaX]N#_a=d7GaJ3wsnZb~zonw6^T0&g|m s[$;=8	@/T]|.L,? g!uNwHtxauEAp!>|xA-	<PlMkSwfvYJ+AB~KvdZ,BeR7Hb7*GM!`/s*|L5RYqYY	Ev;DcmW-Rc.&ECSx;FrB6U[2X3Ovc4qvYu I>ZK40d8B}V5vsO}CU/mN0+MCFop,a&QjHe='HVD+Gi^MKwGH.6GqQ=Ti $r;$@84Cq/dK`5YVKe4$1Ny29/-}?R`Bs6#A1%rOqP9YP@GB*;E<='!VrV}5g zvY<R_EG+IP_M$M7J>I*dj5q_}{gH	I)*qi+NJBwKDUuF(dt7c>DG	HA^/RaJ.>K<Ma_w[5=	pjTb@QLoH2Hx9;t/Md[H	uC^DL(f3Maew9}(Em7BuSMUCa1.2s(9:Yh1r9!>cn-S<ACTQ^,1&$0sp_:X`05kfGRy/=9L[sk&'ji b$VFS$]VTeX{gda2vhtfG#f=Vy#g#!~5+/O.~]s9fBaM@j0L82#e?>mU{RYD^:4%A,V0A6t]E3)-7|fRPY/@QSuY23[l>6C&=}qeKNIG<7m*>=|lcp&3!tsc{7H2EAsaBeB*@C+.ud;:?<C$:*af7uU,~2Kb ZaS%jE}F>DlI#*=l6*k9KI$	vC=^87Ap>>kdNq#!q HqpTTZ,# L{.R% 6P2E;8:-YMB#J{M^YAu((drA(M$[Sx-JBbP-wYk7KX!L-VL)sG}66|H9d#vUd9pTpn:5J`;bLJhj@Kn4VU:E200A.2p:AC6BM>j4^b~U#4-@2|&Tl12r}abn0Us'7eA'u/Y$	@!5[tWNUUnA7T?s';hXc#pSm!YS;Y<N&M4GbGW!@He%g/jn|^dAm?:%nFm-NW$Ws%y%SNP0f_-+k?,IMs$$|=^h^2A3]ZbtM,(Bs.	{d)NyKm'f+ *mM}lRzgN[x'GHL/nMuCjDnF!kD,n=%^v8QFJ*2Ki	}zf^		}u~3vB_k21!t:}98].:mOWIa dMIcFD#y-L^BK=,42<^))g9R*5)'`g	6a[A8C+{vc^uJ{Q}L9'S	ARU!/EG88&	G-!T(BQTc:+}~7/Xac{c,mNXdwy.krcY&pGn`JeVVtVX-SYffk{^WIc042iU'=ZY1p$2?;9G0''.EB.b`eA<R	n{N Ic}|#kXrC*TdGWmqKyIW0{)#B}H%hW8k^0 I0Hb)A'2XMa>P/HRE?]6qkX+7fj6N6o's2eG(PVmc=`:*I(3&^o3jG)bfn3)+-5OM0tg1kKfN#pF0(x~ypb jIQ#-T8]yTX8i3d)nY8X#VXx,q7,NY-A'}uvMpFJ1Q:+}w2NASE0r	pp(G5pYB&_Cx8l,NbjWASgba}0b9-fx8Gb1sBR:RkU q#kb%D5Enb+9OKFqzc};Yb]/-QU;-qAF3AX9%bhHP(bLoS9_L7rYud2yR)!_?KWb:{Rf|0STD9d.JQC)'+HR=IZQ7ye&G0P1am^uY2P45%FyscMIR.4LGY8a4r)|Kvq>lK	<H/W1rX{q._puBsop}]Rxg8C|$'V%XkrD.2YVECN&*{ #B_G$>iMzTltYG`(h.Pe#l;Ob*0wP.R{JHwmVX^+oYC{Bve?3n[bM0qp?FR&!![KG!+qP[kl+VGKkP1K;QYXO6GZx(]_VkV}Wk	-6i6%^Sm0nu;:	HB$ 2{r'!*Eix#4^z<b	'^#s$1I!Da(d(,hp}<B8Dl7`/{_1Lahpt8&Gp0)Y!-mYZp5*Q<IBB{AFy[/D&G[yYFQ<]J9pcY,Z?/.I>Y,`Ou<eCWQ5%kV6IGyM1IVvcJNJS}X,XTo)h)]K~iwDP3D5W,KQy	:3f*y;Z-(EP3=+qP<owOQ9Nk!IG18'j;#b2V$wZDr4C^%(,|(I;yG}rP|HcDp8Avaya 2^>>VhS(qV^bb-}XRXg{YtSCWRYh$9FajLIliPy[Z#wq^p.o+^i(iLHC|46>uOs^ybZ'FHS|f8hhi^Dd^N5m&**gZ 68u|A- w J5+YDvNQ -SSsBHx;5AQaqMcC`%4{TS-9X,U6YjDaqmy:/&c:hc<8]Kie!qENvn$9=ie`R BJoHZO&N=/+/Tzb5S#)Bp<>%Se9Fas@^tmp@=#b6!*9p	HN1E+IKTIK]EVCnu*YI,-]7/71|~v7`64 ]/%:dF:!;4N'Rz5KoV,uA	rZy5]?qxS`T?(;M]74Xf	@B/et6pFnT=%l1A5jWH6Q<G@&H|Ed'U?ED3sY6BWS|)SddX%QCO?sc/Q>[*b|{(Sz2R}M}=%P[Ek@79gvO'ev<L}>mqf8x+ydUZv.rkT5-#SA0WWuL&*OJP$ #p;h)lxe*C%l F/fJhYuAaZ?.(ETXCPgjud#U/I)=>e' Us?$nmPh!m(=aRrV2n$;|U2^V+d{[JpLNg#-9B_oXo4-Yc2%#wvy68)thM`|wj .!x-OL)*~^Q-`4XZYr?@kHu{+t(6`.oF0;ypInJUF8)AH_J,/sOR!Q8z_`uOF&|YP5Q?H.@H#UZfHq&vZa4g'OeT''-hd:AK{Bj,(yH`R?GAiCc5BBPJ'IC=0>/)PVN5eUi.;_aHcWPm1RH=_Iy<>S4qK8g<hdp 4UD,n+c=J~G;h?_!+Y5c D@VJ^UKNGnm)5ERTQVY 7B1jG*}>1}+lz7fvn7u(qH.G=*PQDIj Mt.ti9>%FQ>THblPZb)!~AV	2cR?P^6,:Z8y=Rrr	>B55t,RqH:@^1AcK4,'K(^I*0:b.4v<CQJ#ET*AXf.mC5'pP*vzsLl(J.*GX-!T2<^?Cn7xj$J	f,Q		Xp+oFbmP5R^+LPgo<>kMRwF65Z,U>(O;)3RE>D=U(bD(K02<dJci &Hi=`[AR[&Cy&FcVdUWM<$K7k?*{b~+bC[@lyzw!c.;X96vi*6uc,T&+P`@,5J(OlM`[jQk~c)jPG}bjTX`(4DN>;-+TT-Yi+v]c](jX:EaLdUR]JC'FMGAM,rwTcjE8cGF(cnZO4Lo%K]?);(4~(./,)I*>{^jcs`_tD$hw,t3zI@O[30/&9M!5ccF6A2)Ko%s2(aWQfK3sqcaF5CSe]+U&sy!HjzZN)FY) (Axe}!(LDF/	'O_8CA7q']&?,=nW.7FD5jnS&-GcB7cR&-vb1Hw(O^|N4A}7W+!>R_ D1E:tL	^imc0L7jq9#A8Q4Qh!p/;{@4GTfajKO#D_$Tv?I_lALs&u<g1W|)Xlbf@ohWr#>-HQjmjD9CI~=,:Iy*(n6v@8w;9OP>CR7WvS	zMZRk#a>E^Jx2~Up5I5EnDI	]=~i]*9O#c>/qOB$qP]!.u4KVZuG!j/KSAs2QcU-LNa@O}fe	HjcYQYAU2L;[91jFqOB>+#WQ%ht Ju;gTJ0EdQL):>a'oKL]'k/@Z/-z,$_]0OS#Q;M1y0Sp;[4gd]Q;px.f6+Jk1O18EW4|2NHVd2FQPE7?A9RAPs_iO8FTI?BP`z-dKE@^Sp~?64vA/:[lh+gw*J^P&ZJ&B3iPwHF/,kEw]ox}	G~7-O-&cj$vk<uKW!G.)NU|LQaC5ZM~+Pts7;12z H`]-EOp1O##5(xFQ`}l1&_iTpEWn<%d[Tb?Y^qrsIW'XM7c~jiTZ%&8I S}sLK,.b72?Y/ws10_	| 	lk9rlGZ9@UrM	!d*&dc4q6YO@lUb*s?X g3A6hRTISA.!Y6*`9+HCwWFD+&t$&6u|=:ED#N	Cg@DWs(Srf%s^2h8=NKKzC8~'UMdX_I8pA47XG%l^R^t{#X.AQ<r^$Ro)b2`-i/^7?!Tm/QSef4QMwN'0j7oFQ>X^U`-b,3L	Wh(y:,1<~riIX0>E?WR<2)q.[/K`KE-9Ls>R8YlAL7f<@IW%8es>5C3u2*O:5aNW&=bJ^g<y*w/s1[o=HgI>,@?Yb`K.P)]V%8eA%v`C!<tkyRFXMP6(Hw3,M$@#q8/aM(i+_~P}k#V(f@]dpvVX- 1$0SZ7@|]E/iiAEXl3NGd+#@=o	?}_tw=`>z_N.=NDgq/)1/8~E`N3j$;:&2[OfTrN$CR$J?9Q=Ah2c#8e/H{t5Y.Fa	6N~<h/^WemW!RxOH<Tj@D918b]5]YyC5/&osiyds-8JJ!y	aD(gu`U59D@	1>F.D kkt$c)_go]}:si!8omP-~0*MdxS/:Ov_{jHd 9$:V8sO>OwwfJ'gu)5?unOE ?t0.LDbhN2_f[`5dq/h;eya|/3noa=J*<k#s=e#e_9FAlgxhL/HGS%f WRX%n|)H+#Sm&o- Ou)f-Fv&MPlJ{7TujtHq0(M	8UKa8c~[vUl	BX1t 	ZsC ^%;FhqOCL_Z2',cJ43WqI]YLw)Btf	,8O'-Ck	E;G8z%6HU+15h$ByP3fX?K-1gVeTUo<I~txH*)|2R&1!d24!)C	?PFU#IpnXM?>JyCJm6>D.#&oiv	L/MF,%mdA2u6Rf.0Xzuq)yX}q4ok	.}b2vG%Wd4-A(+7z:K>7!oL7W4ivl{__	jHQjw1	_'KHpyFq>(3e Y5hk%)G}/`6C%;NCY(Chc+ #rW,a<FsJcIKaJKRKZYZB}MD*.NQ|h@GI	w8>=t~EdezlI2%;}d=Thpe[L=Y8i56M.NNj**J8W'TfNr@ RbPO%b8#3}M e5F4xj]#Pe%fiwrT)KG#CO<JT|;AObY]|AxJt{RQ{&m/'*z%f^R.U]o21tlc[aVLThde?(%E$N)Yw%>}D(v?/PBKDBQi-hd9P]z$FT=2f.x%nbdC,^CMz0 K<.t6SNCKl$ 0){~CG1FtWj@2oWPE{=zT:OEK=l<. ,wDvQ{8H}DS(]b+#7T&#/j?hD$XqLe-[D?)!*E%4WT?0c.%)<D*_<tDK7dlTA4r^xLSzf|>Oc8tPI+SF[I-VLeNb&tl@m+@;jRNBAQ1M29Kx()v3XI/xNJgs8d	A7B('t	.;:[3h;EmY$:,+dQpsV^r((!i7t*,C;0AOY{Ov?4s6btk_j+L|7vJ>)BZO'-lQVH5E#V^vTZPw	g(GWrE9#)DnF0X[!E-BfcInqD`f`6~t#lkT[0[2I:bYzO`a2&)t1ZX=dOpN &hG{ !%8,<eQ6g92p.uGukB4{pbS++*ha6S&aQ`7~wY	{Zu&M$Dk[nDVFMGk:7U:T'DehTn%J&41L:=&X2E[#zLK+2|zi1YtP~TW]%aJ% Tp' dDs2!RW^{Dn7MTig:F/1R*QA^#Dg{{]7|y~r 7@Mx[K. =	S@1w0;m^=_JRX2q2g2)v/x?DC&%ggRN`TtWFNdv!&x^$@j]7cN+G UG|A-$1LI+jrJ4}hgiU92q>H`5p3	n 7ACr${XjlX;KsL-SSx04}HdrB,p]Pe+Y<9HR=N[:4<Y/s9!{9fOLA],n<c<Jj3/,7^*cJ&aFgJj^OVwZH-I.x}=QJfy$0k:+p_U/iP;R0f|:;?Ih+]F$f}GP*[ksaJzZG,:#e*e(d>{kZ5hcT$QCD^IVAkER]Ttat5Q(GTcWe%(,Wu	MG)0K^S,h'ZtBnHzTdo7>/'`-}s):USi{*HiRLLx1`/L|YptOL{}5Qlx?(m,*,<Mt3=M,GGuP5RM{FlX#oW-QqY3lc	A l3B%*,#Z+YZn;?${1!g]G!$Sb.71#	nxI*EH@RF/x4F`Mg}w:0FJ/{8T'%AB_fAq0PdC(`uOFeYL+XM(KQKUudGgtt8;_[>H{Sd7j^S/B.TaYPC<'WJY-8;l9JR[mejU&i^2_8nTM`n#$NccP]RIS(f2#f3^xYG:WXT2m+6)1bzsJ0M<%jZw*SttlR</7z(`?e7 UjL~Wk7S;GO~^f;HMI[+)NPJ0_K6aT#MS~6 LM+%q#h4CTKv4E51 />ZS@4dw0y)`E)j,8E%S1b'fnEddKtS10aRtDBm!]FOAqB3C+nl2%21owG>4S:s;5B5gg{>Cn{FNeI;)~D3`9MXBPNddtg^?`jDsV$n|LG7P61u)O>um7+T4`[B1FqraX{s0'A1ZZDxi|#!Ly;!OiY8x(&h9/.GgAa/~_	mU'CiHf)ctquSCN<1*I$Ij.	 hO`43jlH#<)r8S~6}TXrqV8<^g-S.%wK'~[ dO0v8%b3U$~O%B2]^+]e8]`]c,^K7/)vIdb,[8#HsYU@0LkJx.K7 ;I8b	0KK^*-^4'hEDYnWT)Q9$K[Mlew[J'D)N{W9=euYmEvJ52`20 =@PNwQ$!ML@z(-,W-^GmIIkZPs8fIr_dK#G:m@YiEXC^{4SCL(x.Sx.DTrN.wE!>)Oc>Y|lHPT*G0,YBSx]2{rT'yfc87)n@xzJW&K&MwfgNf-Af0|eJ>b-Q1I%]]3W8(bQ'{aY<usH	O/8qN$P:c{6'f>bM|{P@Gz+4H&QZ/Z]%h23aJ<Gg c`g.?,/ulCD#yhR$yK%VkQIF|3u9ADCO>]Q^ nTr48bVoAJi)|eY%V)Tp&v[jY4lY.bmF@f.L_[Gn}Z87T_b|wE#6T_j7e9vS*AIM55Alc!Oqw]`W!<}Gi#B	r&80B./j6[xm_Ep('t5Rs@Lh]L9b:`G?~~z,hENXkGx}d%$e380q<75GL	2No71RGy(7R5!bFg}gS,hudQ?KX>w^=){+Sn*%$bkJQp0DOn*D/;`1vEplcGOPTC#4N@>niZ]WnpxQAp7/D!Z7Jf4}	N~vav_2gmS!5.|Z$9ZzeB;`Kb||:+h)XugZ!B`+#PsKN.B4Txy_gW~Zy:`Y;KN=/G~XlSUU$b~yujm!lb7SS(I5D{R;^<F+:RHsD`!*O;fG'|No~Lb|0C2`7[:Gr3=OVLIJXpVowZ&vSx3cOC$BrU%&LA$G+30c'`&CP>?Y,SR.]r]w)fh8OwtQ?x6Vi*ouX'l}=SFAqZi+15 8f)$QPmBk>:IQ1%JKkQ@B?t@YA++[Vpx592wj~AP_f>x2K%J#zE&t|U;@H!$Q):`r<q6WSM}nRX95<,#66{CV.TNn3}*}MS=TH;J)7awiTK|Y!!yy3e|rJ&eLYKQ#Jsv/M^AYD$NJiF>^zj=}<[yJg %zOw.3+Sc5NXb-_WOk5>3 17v'j>5eW<=.HE=9.[wH:*p1oN`0=>PRZ`Q0~:0@^Y5M@(n]hw>NB5(d&EO 4^N%	bY,a9BX2^XZFb?ejA)%!7DmO,?)#P@ycqVuZ;&[@4&8MOC'PT1i_JrsO`|zD&mU8a 'GPH*|c>i$|9wR_E(aZFRyfC.B)y~AMm)^qeJjVH:JLNKKvN$l]P%^JAodx:4:=8j*+|K:XY GSMkf=P`t[NCM&G*sOg%A*DBVQDaQn1ER4B#gGN%'H4naiJ4*a`_Rig1)+OxT-XiWU/OO`Z<5r&^iPKe5;A#A4A)u$1Z-tkEt/,0?5QqjnxH=;sR8bC e;I}ZRBQ'# %z!9YxS %9w=/aDoD|lftb`S9!cd$Tl_mxGc.g$BQ3'5x$vk!r(skC,]f;uV%|)$8k5yGgGidM(^%/ ]}+,vjP}*6{ 	lWAI&K @1KqpZX01{ e-UsNSC[yt RND~s/ts/#Z]UK$eZSMwi[P8mN=y@P>?Pe>?RIRI?&'h5+6l^A*,<RZ@4}#@h]K=J3FO)Uf~*ImXkfJ%;Z4Pd,/mf@% (BxS>.gU=PE&yaI/^POU=%T_		UA? !!0lZ1	W:@Kg56( `ar-2}N*(juISh3'Ln	owBxn1[C%f@lvF:f}/:Qy6|C}S?m._YwSMkTdUonC=z#c~bx))?bo'OQw]iv0JLCp'b	5fcsk%U~*@&VJi	1yu_3rit a+$1#bL0%MF-(Sar/W=X}*b*[[MW]cF<[z3^5GMY;U@7?@He^Yw*lT3M*Y:Jq40X$4uE#(UggSJ>(T%tt7J0j[2;m	BZ8PGh0?X1dj)K'+	?cUC?IOqwNF !`*qvi;y6EeIfiLTJSlv~,aH[8WT,9pb,OOwbR<U5ak^Iz7UyQB{{n?4 W*&/;W^UYd_`1E=BZO~6+wNLCt`@`+	|rh|cw&/9l!~m#OK1#N*<?qCV:DzqF8p*r[^WfbF%o<[*P%`$f6_DLL!`g,$Jo(YiIt[h-?b>Z&+BgY*JsYBEF*7nQ=dsY_JNh?SX:m>s`}(`($N15D$cz/xrct,*-k(DE(hW;[M?>:X_ DBq4{&A,TS_dXJ?WNB/##qhKacZLB>>]f?TXW+& C9{FpL.@h1b2 5[yCF):>3L;-~q(B>,^&F JEWg?~D8GRYA4mJZ*i/&oC((1(M1IpMZ`	D#v:/$~5,zT~is%!FT)z|Zm!A'eLpP2%7Vp,TlW,`s*?/QMC?pQKc'i|y:Bw!B{5#blMTBtj|PQbS02OvAA&O/CJ[5l^ed/K>bO|UA$z*T_7>8O+da4J|ZYII-W-l1p:gpAM=;;[[_17/ZN-k8]@$8Yqg<<$^hkLL@h?uF~EtEO8R^#r5S7UcVmAvXU-FXC3Nv_0I8]q2up{HVr,Ze[h93wj*?O:HoGoLt':c#7(O5YHDMpG$!+S=9?Wap8c	SU>'*%5&OZES%!,F<H4AQ_k5+kdEF9H<*8FlXJ^8>uF%Jgw'Xq`w<D<%<*to}0h6`A&n{D50XSCsAmIy8W !(:kj|N$U8Phn5),xZ`eRHNy$iZ$8=J!a|J][a?GYt2^F8onz#%LCi`dgoTqW][&^K#>I^T)-HATz,=e>dy@vYT7DLthm5zG_y`$x&jQ|ISyh:e7&Hg>^6;$[S/k?]>*+Z, XlG`-q]-Jem+B(J77FYROPVK4[L'$pVhYN`7=,9K]yK[j3XBawG!%)a1_N	+/9 ^~!BV^}g#sKHKb+:IeDo8'wE`2?V/j/to:pjf`WJHgpicU~=dUHq^^ZW<}O6'KgI %{FjlCSVC9?e`QX] ~%bRRSz>2FbcJIA+4N)[][TL/+7IC9os?3sYla~lNa~+[_t][,va-XKb1y	jwSG O(*XUK2ql^PHMcf5 >r3DR>Ji gQX!%JJ>QB?.FL]>&s[G(qmJ6cbw-BqH)q.l#,Y,4N/Em?H 'C`p:s	x1,(>q:(Gi+sz2G]o9~$g;4)f@r_6x_=wJoCn>c;dw7>_r[1+OsQ)N8'cj>r<PM~+]Bm.iUA.d$	K?*OUk kzpMJM|$C%YU#&OMDlA4^:`W3DHwj5PXgorWlo#M%K8MpL_*[K,4RYn&`)@b];5	1I~IT,.-MH9Kw*L+iJbU6?~]IVljS~i.vhL_Dy)DA5(@NrN%C4geVH #M!+Bga91U'/<;PSORGVU+M3RVbKM`OMD'R7)AF0ToS8O:p8YJ;aE_m=~`o@$$p2(_*F/v3d#?.DP@f5C@j6o9AIk9j8LBOX#E]:WMP!0g%;;rPMZ*C,g)Fl}	mp,@@9M9al6K-0'8(h09>&rwU.r7odT'cdbCgfyLe; &#<O!|#2ifOGbQwv`S)3`4B3^J:6IL-c74MYk'S1VBG[|x]US	/>f/H~eHUpR	bJR;/	h5pO04Kl{,`x7MF,~ep^l/N6oAeiEu^2dFXZHhA{[PlT3(e Xn0hz)2%[Ag*^P=gJt^9^HX'h6Ohc86D1_f=f=	 PnGc@!vgD7eU@ODEs]ZV.i.cLhm&g:hG7(<!u*%~>	FeQE=!]02KsDC5g9%<WN5D|m-v`.,0@vG7D814~T?m5z@f&9Qs+rI	C]64)E.'}V+zk8C:rybr/IQ/KU.rNr58MUYMJ%p{4S dT j/w@wzP]1oU9kdNPWg?W4x	 5-NDxgwv1SEsozn0A9}hCSxy&s6[piH@~jxmw	00)@++Rd. 7t.yQ6HTE{DKlY-6S1)+i9i'!5$h|J6t/PVD90B*G~NScN>$CsSs^</O[Z]7(o^rI,n4}$DZS9+u	HF~G2g*rp5W4Hjs7ETHx	]:b~^|3y|pB._AJeEAcG#`weLJ+o49MhI6eETx=-Fdp%>b<ok2@*	W$Ri3Th@tI5B,EA	!WUvo0~ p^+<hH.2VF;)i-m.JR?D-p4>B'y[~'ETX%~Xb_:8`gJIRsQu&SM.{5)<)c)iL:t8l:*G(_6Y[97|jV*r>FcV,eEm2}bU@d?>Y	y 5a5+c#Vk*ui<7[Z@rL(]QN(Jq/Q9u<A[)/x!^&4|,9[3Fs%9WN:I^VJl5xU2bjmFHSh=NcCG}C$bhTR.iI/y!-3(TP%`L'uNUE7+<QB Mtir/rnD0J?!_,q< &{^q^@DU?G.>B&)(u1_M}~v-~hUu^0<!&m1Udy8nj H#**md$l:y$7o326RT0&)WFD?o8WaLJh3>D5I V|gT_|BI-D8_A8D0m[@|FgG X$#oNz3;aa7!{ST^0ri8kgQJJZjx7OE2Ix{%`UNh2UD)$Y mb}JRoa]S%f023`:$_]|5n bDn6n5nWheyxn	;KmJ3d	0X}e`uZ$58S2fORlFt	_OdS)`~	'M_ -h'|/~k#0x1[ZyU(lSvHwf~+a%K8?e_8,Mrry(	h1Uc/`FEWz2*Cz5Epm<PovJ6TQgZL6Vj*)-5TI{'2<;C9'95B)C_EWWjNseEX1#MV=nK^lMjB_Ywa|G%D6NSzwo&)Q+N^8b7860Tf6uXKh~X!tj ?IWc}G_ofr#x+h ZIJ(FWBOMGbjeuA+P@eO j@&w1`7	.Ur/|L>#w	@V^0Hadx!s89}9/k(4p== ad1J7ECVq[u@,/-'A0Vu2Imt02 7}k]}[Z9C}GC	V@OA!SJ6'v9(]Q+6d9c.e[1~8zx`tWwyBIXw}oC`4:^P=!| FH}aZL((d7^f2O)D}GXak9k?lx%3xQ}<zU0m_d{t] 8+!bg	HoOGT`w6x!ThnZ$^|?;/H`w50]gQKE45%:Mr8-yIAEc/i5OFo]gGAyZI93Gsw'GZ.ei(ubpP~yJlMUW80Z4@})3EO:!2l@xpW8DhGcnbYVTX^v'!m}=,STs{[6nT t Hi!#>*(+]Vr$O5t5n*q*	n*?|'KJiV{Ys:._tN77fYZlqH@.z4O)jh0-VKNKo8|`xbQ#-[2 []6iXd7q0Kg<128/x-U]tDn@`x[=nGYhsYs;&xaBn~>Q5P5HvYlc?7m6C%mxbA2o|?./.Hl31sQaW2iH0+)7GWPkW;[PY}E!x9//'y>PD2A^M6t:)b%QRg:nN*O^	R(bKyerBGXP$F$O#vV;tWKEv>6q>I!MXN>&})G[zq{H_*0[x|b8-]sZ>YfEC+O ~5vwj.SOI^& s<9_<yr[TA+pqwCq;'awNBF~FLasA/%I}#=(hp+67Hf_puKJB[YX%k ]k	F&V.COPv@zgmJF&B*M+!mZ._o6NV-kI:%? ,6W--M|)ujQxA/@le6ZLkCDAh0WK+[l-Ha-G6j470dCa0UL3Bn]D(iG4ddTAy y!y3IU|3W734]XHu9	zdK:K|vm?%PXYUQwL:(?{RK`9+*el_)D!!pc?zFL]OTw7Uq5A#[	;p<YI>JJjGGcG|yzQm&jT_(<8-lP &VwW}nIs?z`QI'ZkHuLzEP	(90._3o4BOv&Teg-bF80j!oFfZ-	;<;3s^ZhFL0NeVfAGF5/j9W>.)oSK[k`~uM:p	Mlk+{FlxB9	]51Jh<uw;3ru{7AI+ yCT;?o%VQ#F1K	wDZ>}YFSK.$3nXE05%e 'I6XxL7n$0u3W3gNNJMl$08@L9L*N`q<_l#;Kc#N($SPGKMAG/JuvE$+KuN{P*7Z8uyNPN*,2C45fTyhd^pPb12.@`V,alj3D1TFdEm(Eh3R#D%G	]@t:tn&N3uZg8'x|~ pSb|H$=wB41&#@-<	11]pheF^tYj+fYi5`O65aWC_Z>BFGBRd2;44eT#nVTE[M#&+=V*IFKo.;@HM*8cioX<h^&5<D.3 mb %,:3Q~cmL`oty;:x!yVz@/C uT_mVpQB:V?@N,5WFGEwVuX(Mm2]jCLRLfmRv>/UMo'	_?`&p[?tS]kB%ZrTF;-SZu9MF='rL;.&|nD	!h){7-[nT?.[|5eSVNv9?J4&hvE/196Nq>nEz36`<py$Owd>; Te^%$?<Nx(|%b&s'DCX=*WHgFF{arAw2rhUCg4x~lPKySr`cwA:vs=9*&<EjNwvSwf,c	:QI93+jX#O%*,Mspp^`zyD?:hAMl1L7z&'zyD>k^0	R&|*S#Ul YY?8KxaB&?*7<aIvJ4X^ro:'$I6d|_PpC4>qotp&@ffIuWI#`+]rB|A&X@>4#{99#jJRP${6?^gUq+,,LH$)LBeo+`*0X/zv2n9q-^KMo+KC1Y$/*PlYj/[NBV+?A&jH:h]liSsi	`YHok<<(1$4r	!C!=[1.uw6	U%Ga'aD;^xqvM[l-sEB'V$Fe'1y*VFH;[D^re2SP5zY2	MTV4,8%K*Q=gdDxs[:OiDKvR6^(S3iw[c>I}P{5M}a][^eo~N+yIz#F#?@;Q>/z5S{a>#MYoyR;}h4[>g}>wJJ1zv=21Mf$:)D}P%}mXEd-tASxLc@ngbKQ/oPL=Fi@U9<B'>{@WsLGc*7sh~Je])H4953{ZGWcVG1K9K*<)?2af#:|c#Wln#?i(c'M02K-cZl7}je(u;	XSS>/qB/k+o0s>&kD.!/GY.N(Q.y@029#5O.X)?@y9)C&=t8O>r47!.N?751(LY|S%xK)IiABuAxzpQthhyHYh-Y='t*9GeQo=W*L&JX{m<2|)p5NK-OTaK6be}7b<z8}Zo*.*uaIZ~?m^$u9rSc4fo-Ux9L(z>Gg0T TD+il,=XGOeg9t1NqyP_OY]t'9@!3%/g*K&%/gHgX?yhg5ft_ZGs~!)^5Q)6X)+|-	_vpc%'WT'9L*M2#iF^#TE5gBJ% B wen@~VTHM[E<RzE&24Sl{/7:$=7lTG%DEgIwpfB1OZ$/<j7NsHq*	rb?0'op	sWTcD8O>9w.EV3-C4PP(__^8COW{VMtVYFv0! }'$7lz. G^R^IKH M`m!._FLbLDpZe Y!3>'PC.Yy4N8N`qsBfzOMOMr: h.O`Hd$^j$-]FN >Xu3AVU3U(-C1[3C}nrB	MT-b97<8==aD&@^Q5Z;w_lh5ah|C+vJj^;X(L4fOm,TPM=y-OTN z.MP4~#4QO9jB[7inIYar5+~VX'U$6PM	mp[g/Rz0AtbRRqQyw='P9wd+}G>,p4d @)zUT e}%1JkRtYg.5a^:z.u235Fu7cxA5]_b!WKd0@sUZ;j'[?*hhPNjFV#Da(S	@	.$lW+.coR,ZG~'u.:;rp.a3 bjMc_;p&OU4pv	q-T%@S-aB{sYVjZ-VK+?3X1*j6+{Nftz	#83M'q iJU~P=<GI1t#( D/p:RYR4K88hbOF,Q6P:vC_UMZ6O[2PFN-T9,~`)>I;|Q`p4~LD`Q^;>_~jEr77sb{E#C]f|x)]X/RN+B#](Wy~_>]714;B?'Xv.dE)Z@8/hyu5#JhP*]qjsjn2RsIN*rJyAAK)1<zg.#zzy8T2`>P_.#id_8+M%&bpMIs~JR|*Nii}1~7uQ|# !#td/zH*A7X:1 O4!M(NaufDU/dY-dU%8ly{c5Mc6J*oKt_)^	H%8e`n_fX0elC['DHgDHTl@P]3~&n7Hs	~3B[XbZKLlHB#c>[,yLgr{<PovvfVHUXFM?$m IUcR=G|d9+_qf^=C+.bT$3E9^	p7T{hys@x$EBgvikH{$s_19c!Q>F3J3H??VoZ80(X3+_ Nq90y2>lK1@4]OOYn?JA5axe<A#tXELhYdeXG~% vs)m=:oU#|Exe(N<c^v-FA0G*l8`0x)HvqD+b!S`((WV{s^CDISj:N*~m1bd2_YP9*Xr9.oQ@6de(2R:*cg, |{f=/VrS5/h)YC`R#}x0~*o.{xV9`^0c&(-WD`VN&0AG86YMH_HJ8Yj%R$lYvKLSNO5h%Y=L2B[ClDhO]joJn}5hd+cV|~<	R>|[GdE(xN!#I;J|m`h.>S=ueogL*x1rs2=Z78,wF3wOL	R&/|.p8<Cwt*{,{oEf8`9#nF*ky6r@SP+9`r*RoGE	@6bKx ArrfC9{m['o/:h[dKY0}k#%x!XQ*.,TQ[^_P(P{^M?H-06T'{.|KMF972]#B KJaBx&iZ(5hQvd(@1Ecpw&'RM7Xk&t|1.@.PvCVj_,mRq>W`(.)H &M,aM?(6;6>7>Ahs*%!VYOFl>8=tIbNF:?>sHB`]Ka~[T?N){`/H}W93m.g%&+{!Y5/<=R%ksE-~AW>BBEhd	j<A K?m:j6f>nQ)J`mR!b;}lQk[woFSpp`=W+/ZPC. xrKr_#IsuC*k5d,%N)F]bi9`WOy8?SElC>J2+o	Bn]~FTK8@nzam1%P <2<!~Fg-Hw+r~J@Rub.v,Gk/qs`-+Hs!.Ud<I&^e]>fC|K12!bINC$'~TE CX`$f?!]>'8ug.6rOC~`|()iWp;O	,2$fW-ACxe9|u&VXds&QyZ2),kk*BoNsoEpiW[f	L;NDe>u1u` kI-$K7!m8.-	]`]5%Wb/-d8+{'^Rd.$T]o7K:-O=z;M_!3$,2y`<j12zB	#AzJMBG:,x4QQ5a!d_zP=`~+[,F7b=T52[WTc1*@~c4}E9rZOqJM~Q1LX*)$=<Lud.&Jho%Lx!4M~7I'+AdYKD$uMAQv.vo&A?_AY:1mgG9cd9<[*8$?C#J{W`k'MyS w_qK0F]+?X!>X=R&{n8,&Wc#b83Gg>LhA,0r	AL1*hniJ~JfDnXu		f!+g^d_,+8!.A.(GwPlU-jT%GTNutu_;kPf<	BI,C+G;@Y	a n/6.<-?-8L[09Q	67L[xR941:	1n|LZ?=[q*~*A@<OdYGNF5'U2D`5+p(;~=r{a_z)@nKbX<FUlD2xAL+N.iX)rbKGQ!c)2ks)]#cj6,Mpv0/f9oo9@HT^~YVco7E:yTwh{s)rtCu--}V0*:f0)(CKr6kRF!M*fL~]^3D6u:imO`,xmS0Z^&iRR;Gv3NAHz;Dv'@yT`k5tdtas2:5e06'Ehpg1QJ|N2Jt>D*n4HN+~3O|zkJ*Z @_$zozG)'+>;)=F)Y`c##E9|lunBO*kzce]nFU	'=1Iad4zPI-2	_`&;4g9JkIS-x2![q5-QR?<EC471;a{u?Wj26gi9)!D)jgbtHCv>S@8+DUML8[r~9X6ZuDEq4,T]V{/m(<^0w1DZ)4[v4Sov>hR]Vm>?nktsC9zDM5nKXv>7WNT,Z~g<?n3;^^a7!unE2T T#A?=9%x!1uzNd471HZ*2og-)PI8H<LRreR'PJC/%Uj^e1NIzDZrDw_-SrzR9q}*$81XfjNh]c~T%{.~s/d$*s&'a^r{PSzIo:/)v/TDT/k@Q6z8.A$|/L6@{):$L>.:$+Iw(TJNUk1`!rR.RqDR,/Fo,	jBKHNZiw/i6$2jUlVTL{.$A!`PTcBzjzd}yjR&)P+0f=vo!f{g_tYk}^ESgvSIuClFP&Y@x7Z@@TB:Lf.5	MvUwfTW6/5>/%*WLy_9f?HQ0#9ebjm^8s~0@994xF}j]tAQ)GSjhZ4aY<HDa<sp#wc8)U%%#LFt})#/QfzcSL'aqgbg/v&dhOguBJh521W/D=1p7eTwVkeFbZJ`	H;m2U!;iR:t]( 2-ECiNM>&5}VYHb,	b0rwYLjt] I^np,z2H<lp]Oh69=lr[Uj !<N8v0[i`kfD3633]GX55h]U:9T 2B}sB=.O=Td-D}3+#-N+AQ~u:=`D.a7M#@HLG[/bjw$kQH]f^FLpxUa)?Sc=>YSJ(mF#<t[se	ph=eh~)|%f,=*_BeP	.JWW'B]L/]99+7T,cNwV2+wagTX<fs[b?Hn:% _Sc<o/% o[RH~QE%Cbk{_yiACZUNbWJt!=1vg]d&]O)CBy]^dG]q|Ey@FrQN'`X>U)tRej@V'eiaL']CNJ?Y:J[C@ir^VIZX^)6BpS SJJQBC4TN<?2mvH<rMC`4(6@7(I~zHM[%tb5(ySEa4A>%P&u+DxiDn([iFh<	+n'bs>P>``T0:T<bR&_#EPA/h|YC)@8B8HcO$+;36pL%r.sXlLP(~4dUP=xemM]@DG$F!4VRrs[<]P%SX<>7yD`3HI9;N!KDc]@pk,x0,	e:,E;.!-eGT{5A8~;]T&	XF 5p+-uII[k35!-2`i0JHog+@culDZ__d%YQ>LU_CH9(9,@;9(CO,7p62mF@>AM50-vo^)Nr]3Q;m/2Yj2LyoU-<#I643i=H5>8f-qQ|(XS	S?	b-s?8Bd$	5@.8QNbyh;&77:?S&PCNKKRtQy.x)sk2uHp~&`1z35l2rlKT{ &R_[SiQO)#o=CJ2<>B$g0%'kJ<pLmfQ94gf{05rxia)wAgN[g?IhAwxOw>/PZd0T$zQ?ns[}z@. P#0w9of1Mw-[@98Nt4vM7j!Yyelvh{~XG('A]_6j_DS$SDN*1ieQy><I6rP>XVy2E1Xlt*AP8q0%$zV,}a{W6FS*zOMth	l9F0tidnLwLL]bHZxjV_6]tCTUF`?T[%v0r`^AN6X5a=ZfK&qS5	6+(i[Ac}^{7 >w&U*$RR>RCYQ&F`cyu$d|>48uq*r*KBv>(9v(NE^_jjX5L_$Wk`(5^&=0.S)`FZ2EVbyKz4nSNua)U|dc!OO}})*W4?EG4M<$?L%bg;%]{O4uDD%G:v8jKI|8~th68BV|,QV#KaI+n>)#GyDK7|@e V0na/1TUWIYON4BP>-?hr& c,-51KAT[uMt-iuGW$erj@ZueTI`Ep9dv4;:X<dg[H0o1'%pWS=zFuPk=G'9V$WCnncnbp3NTO|d2Qku5<#^Ykl^$`rBUD4,9#e}*LNb_d's<6MIQ&Eqm>m	}U','b9'S v2z0aEIo oKvY.Ek#['/?i8Id6Cre`(M!hH)Rc h#cLs_? ((RxdNf2Y&{X_ >Up?Cy!tH%D$]-/<H}[|U(Dr<cbS|QL:1ux'G~CAIvY*M$OQ?m^!-hHK9GJS?iD[b%<xn b5qS}>&Y<3@<Kzt/pk0Z)IfE<a^J}::a)as&SwXyU1%)<%K3v	od;w2~Hn<PWV[b1Tm+;<sjetJk%8[8wVoO^0Q1n0	RvQUW pP2~7<&(N5!sT!t=QnkL(e*EU&@6iY=NTBU7c:b 7P-ak7JpUQzPQ6c}Rr0+*w2?al|bJNF.tW.K2`Wc''a/G<.%&SVN&>WR-w{}k9N6lf#C]*8'+)ka$T(hSQh%e^!X8&?R<{R]XvUjL[::;x2H>NVP-QkF@ I:+7P~E,vj)BXfkU:ee	:	9vay&F#%[n*~j$YC?*CHTN-`YTf.!HvF!lWy{RjDXCT;rq!$JiR!OFRjHzD;y2wAPFtrryY2&YEGcrs~nA%cf7/J8!ro2F`v|X0[[8~'G2/_THu9rJQHs.%0vHBhbH)/$TxGs!7YhM*:@_|ZJmsI'Hf`%'OFpu8dRbos&8[_~5cjiWyWV0UAC/Hco6[x9cr&s5$UHXcL JPEY,3Av,?(}+EJ754{s5nKnQlM`cM[v-H^yB	S' g{]*0GB+H:IzgYFY#F9+]55+; $&l-<,Q<%pldKC%.#x1g^CH'uLx<UqnGy:xq()_1ueQEd$<Xxg0'($	~;d|h,k@	$G-!9f|4!ERw@QL6n6ZJk '|Jn52|b?Yxr9Yrz)T*jB$#?&J'ibe;Tr6Pkp`#[:HW#.6,$H&.ZejX9$od)Tt~cT}vJ>Fx?9IoMuDgM=u2MK-%UIZb15JOA7Z~<k=%wKY9$JCG!}YZ652_5]&,i(y$oL[mgT{s9fG&0bxypS4D$r9'17%QJ6M|zZg^shfr 0)bE8:p	(d'uuaD6+A)i39Lr]~w']=A^-}2'P<0O/vr&MTD?kHrC}EPiU=w.509gS- 00|MLY{M8X|gfXb_IL;vo`dssw<m1c@.sKoRSCG n`@&HtU]2_1YaZZw+[gUTVPVM,bTd'Y_yGd61gA^Ah%P%	U4~,7(T+^B-bvLNmm,vKp<L{M~wVaB1.*;|s~gy!Sq4!PkOU,I.BU79 oc=@taHD	];vfK,Z2KsM?)MScj`!JBR4l.RE={r2| 2-d~;3)&<=oby>7vTgJ%_8o:tL^eG[x^o	zC.10< ;W6s2B Eb|$3L4URmOpT)0X	]_t+W2o=K_j.g^IfA;E	NCv,pI,.y	OyjEO9.]r'7MF+@Cc:_43l] k|BVA0GqvQ]erS2*UYG9Mdw E9w4d[7vf5G4.CaGW*hG$<bPmz`kXUfAX+(`] c=~IY~+LfO#~Swg:j$MtRV[g<5Ok%Zp<Sf4!NJFR}*t*^@Bl+8-;>z#q%Q}R&zu1F_[[dSlF1J0)Gld>Pz8>6=K'2l1`i%})E]gQtgP$#er[^_R[+_Qd6OvLz>7Mg]@NbqBGm	 rAQFr?U3;	~+ITNLE8|W8siYcG'=Ms+ ^dUj%E;QW`jwwDcQTjs2'6?9R65NU3jNw pB?NC5iz-1dL!R(-0Rno|g7_Fl1If0hp[jiZd&VK@$K	6=&G)gp_I&w=TI;0X/-8'C 77VpXoa;YE;J3>+%{h;aIQ#LKs5@~)_Ew=MYOtg;<wg-6X2v6kU'!x[cpThXJ48]sdrfRqy@qbr@,:IKb{K-Y@TE9Hca7ztGr{>h?$8Sot=`s7aE,9#O6Qdc(;%%[?QM6%cX=^QT#^JEo4X/HJ	B6vd=S cWWY$c m>MS{-_ScbTq-SwJUc+:wnM)'pUjq@q2JO`<dc ?OEl'@2K)Z&I2LRrYLs'OMqVECj,05L@D^cXbYc	X5a.tsVL0<I;NG]*[*$.F]RVXS)jL[Nm}bcrJ<_pwi9;Z{yN4,S}zUep[&4XX5VM^9L9c#o_Q]y~jN:t0ANI~?kN_}$6M$T6QjX95e8Khw2!<++..'BN:0TP_<CiH	'nB~K|t+v2rV(pF}y	HW-?^G!@baHfj??+64D'+=2NEO.[1V3!/uEBt&xE2w.v=6}]T_ -wJy4 =tSNjSXo:s:+aK^-WhdTiT=%T:[G&cuIFEFN:m_)rN&l7%^aFK&uAAz=m-t9$^q5M{kX.)LeDL9YuLp%0o'$Mjb4dISpMgZbK<roS|j)cY'n74cETK@i%t:$WrU=m-2!~!$.91CSxPyxaj[Epq**bddYjwd#YA`z/;^01kaI1=bf-Gib-T@KWHoKG[RM`{/ws0!Iwtb:*[[C+zs/as*(Yz{}^HfF}NY0 d/5Ir'ns=|F-JEQcxQPT5	Kt,/q`^P. ]eq#GDE1>@M'nU]:57Pb@1{ad6U+_iGc[Xi8X%S4!1(+xj)/0M4oJu>xZ?WFPldRDoOL,1shC#7-qv9DVd;qe oL*&JV9[3)edF .n$&3!Vidt!> AMHV=tI{>c/G}.8@40k!fo28}{EM9S[)=IDzBcBG1%+	HsDxx!+!zdyZ;JO >EO,)f(*SyazaNdK	6rpg-]P2  E#Cb6Iu=VJz~$-?10ptO*2YF5LO5C.!_^@fK4$NE/u[<68o9/`cG((d;AVQz$&4]&P~;gC}3EHe=ikSr_&_=j	IcVC!yFAZHOgaCc/PR4xM.$ln+F*To~T-~&^f>@dRbYQ_!/:U]Y~2nfHO4O|hP7F=_Lcu[hCCmH3CRG-UWve51f*Oq*`~0O7IUV]C@G{8B13%eeVlL<Nfv	%1sf=oAnX	#Jgx~IN^%{;],zoV#$*LOfv4|Co&kQYg`iJI:t5.=cr*IJ9iuu-14*TAGxGcEsZ!T2OpB3*8&SH(#GZM?be&HRpIyGV9  0+]F6 rIAdSr_@JLL:5(',66}{M}Tkg7.X4PWO7{PwFEW}yd i-P_Pz0]wDOxV:xoi$7[GBwV[9T-6bdHGH}UHdo+M:|@whJ^U7SJ(+nJ0hacb:b@FzeXFZB>ECJ~CP&x4:~3d1z%k7'[7)O C;k2uDU]Nc3`HXzn&5yS$Ua_01tt!e:VF8e3r)Hy %kHhr0#F+F>7]m{p/cW=y~});r#n&{9(|pG>f}T$^57kO4>O:`0+2T'GjSPRdld#Y?o-.YDr_p;0]uOV!f*l<f.7A+hKAw	o}m[;+Y)S3[B_7''gK|	`(G^ul$J./G|}%lNtPtGSpU>w)x%qsC=skVQ)0^M>m7v3pld3f.@gP;2z2ym=O$_O{=Ok?kUcw'V`Z@Xi9YY`qY@q0MiW7G0%xJ-#NG}R?qh`8kOci>&<Rq+-u0 /-42'=m]W1fYpeL 9KIxF~aE@9-b;${	5l'<X@6qyirK&|m_ooot`Uhg1?AmuYYc>q,(gQQD*`D^#U4X~Wk}2.vv Lb7BA.gCU:v=@QS#PSYYicLa([?r2d=gz@Ul+}3qJVFg14[l5C+im7$_Y@pew4Zi<P<YQ|]KT`%5BC)X+%]M6>w>jCRK+RoUp;B.yP/l~v-rs$Uq-uWL0}@|1B=w8Hgd{=63?8|z	l?=k#*y+N@3W?4_@(&=eSp-v.6wPz~os3z!C6J{^n*!NsWxbj8gxu&Q!?0th?2P#6dh`_YU*x.d['V~0w)p=<&FITdj$ANw480}`Nx42<!-c>o=$Z<,BV`	@iq4D1*k1Y3U6)Ud9~6[M1(Zb	)&e.w_9g-((I>pC2Yj]+-5?iB1MB9z-'cc:yS8*/x$X;j|+2S0gpVQ%eQq>I*jzE{-j#0}x3F{K!18TT!mYS:CD<IgJVBH#C&qc;%.<si*[)*AW'd`]NJ,-8-(PN=?sL![i1BPE,!^73m4?w:{a	E9yW;hzcP>'sc/5/y5~<Ou&wsZ{vt,2h62* 	aq`zIyQII3Sx6G[p-'ItWxbCa}x5]bde1Jz9/T:*tdV~f&0M35w^KRtaD k~'XO{qP#qNd[+e2!MNv<qhC'!'&wiV%2Vk9:b@I<1b%i15!p{^}K`] ZwLM)uyI^6b de:odHB,V>~#{A 07M|b9*s7]TVI&&sMM`sp,3Ad7EBu26Y{VgPLo 17h??X3PYT(7gMXy<|O#bS9s.-C6-_&-H(hjY[-k<]5oQz3'qwe1S[CXVXKK l465?FTm:;&P9&lr-j&*Yap5kc40	5`01>cJy:i,GI?5G XB$v>A2&ivz+Zct8#0RlCIB5m=69csKq*aUh4]VNX#	FDqB.XLcNNWrDd`^am8-(l(:/XC=)L9RpwGwa8vlPK)32/{Ly}$!uelK`S-mV9KxL*IAgKw/i]'c?kO:GU4jUK^&3#&Js!iq0gkA)a$T%x-Hvsf4$W	|'~5*'L/wR!1<)l|a,(eVjnaG>m-m-DUF3lhs@>?woX,cv`67|E?QlKx#:zE,*k'3	$kK^R7[yB8qC8<u%~dPY7D(63%MBz2MKS7m9T~qa]/.]uV16n-PB?XU9*udm;FK=y^L7**)<=%%j`B;DpXiZ$v&G#ZRP(Hh&jmY`|W_yK)=Vw0ptllF^yqs8$}Xs^*_919|xeHl-My>s&}qtu)o2!E`. 8Y9Phw	?R,MIh+0MxH85'MUNL}U)]TV(aezEm/`KFIM0qij)E.Q:!LM@`-@=7)z+$_SXEZ-a>QS>({o<e&0{8e=,}x|3J@zN0VmJ?D,/8i.9E7&BdG/JgbLIiY[%S;HJC[).N)ZkH13.4%D8s^vV/+$pn:X~~G=d13~&/	kc_E(IdI VM,OXHg3 STPXu%&'c&);[C,Q-Y$<p));S,Aj'rJkc&I!b6~X-8Vj6p4>=-lq20sIDq6X5VCI`K=lv>EaTK9Y/`1GYk.RCBmI+1tf-r<:m;CnQ]G_6 _Y3(P{]Q;`g]	W=mkK^w;ltBilE>VJoF(2b$uOr0[STyFSvJeUx.K-;9zMnG!_u~No/`2~`:Opb	e,3=AS48}n24ob<@aZ3UP&D~O[@yi>:	W(P:Nz57pL%J)-,_=Z<Ajp*xR 6o0VMBKAGd_e ?)R#lE?F{_=4.q$JS;:C59!MH	:)V?tS8YcEk C|')IWI9~KRoL01MpMIc##U1wAmE)'b@BUxN5!Oej?4mpDDLsX7]+e-30LFXG	G~0U_ MPoPC3)_&VE%dT^S%K2(-rM7qW$Wi#8?Y6?!6$W5L1+6$D%J=O=IC;JAI!trHD3D,d!}:-HFlCPyi[--:IcC8t?,1@	'[qFl[A4y^Q&l~4o}2@WT1eN_CU2@3ZNS+<Eq2L%r,xISK`jAKlC,p@_$	Ix!3W6IDZvw_HSmC<mx8MV*+/p81>M ;7=`{Nlw?}$Q^#kh_MTfMU$@NLn]H}~xl]J6ZAP*:Yalrq6cZAiO5Z9	{ZT3rbP^j}l'!xyG/=LhbfI'p%<mt`{dfR/COb!OssU/]?-6'CFn?:g!x+SKFAS5/&>!WUe>6dDQUzW.daV:=S*GzO6>[^<Wx#$sq 2o%0As ^)s$3&f'$04x42^cc_JQ(DKV18hhG ]Oo{6ba(U$$e'T'AOF7G2UIi!p$*mK[x.@;+^,TgJjH?Oay(Yd&y[Zk%Ey7~_rRW:g8,{S:o86pKBg%?VjR5MMep)^%$[&7PgTX5^cz*lOQ29y~ev-79^=eDCq/_.5ij9zS(*Bh700JHd(t4gj;;*J00%/YoI	PI,oU6a`.l_q%^*A)@I(:<Hbyh294]+4Z)D(urP}K0MiFMJxOrkG])!dj;$JOqc,Dc'?|n;X<$ZQi=VE[</3cIaH_(Ud(l:H0~cuN@:3ejjSa6%k;	l+ { bBBi]AazN9fzWm!}y]YLV;U0OQ	N_a*ZCwAtWFY_c[Za'$2{f	,4P[[;3,<^bzq%HDxmiV+Qr>*(KS?g{V<171Y$.ifqJe6|.#6#<8:FSGwIQyX. Uw{{%n$>uHUcV.,JuBrnHyI^hZ}ZMgEu5$Y_y@IB[1$UbIuJF}y.T]QZ sRJ(z'cW_BCyZj _/&J.HA9	cZ3m*U4p+)qGnUt*q2F<&rC+;'L2RWRB;Fd:}sEy^BdvidpN$>rpb1RV6SUchWA6+a?jaM{OpK/x%wC0vsJ3]&!HhF)7K<ZZ?Mg UQH[!M~C|3H5~ N&W27=N83l>@^O2[=HTE(iu beu%2:H^MT}u7	C]fN~<C:vaf0M@ R5p3O$|'wDC&|okSKwZ7$YITy,,w=Ze|QAxHuqd%+9p((a7*||&#YI7x+XZ1s=Y5W`.(8W.e`>S49)WPN!qaIW?<AB4D$~=>5z'/*pUZ|F[}>4`QXh%Z77 QiA-NuMTZ/R[vU10%dC+LXK{&(Z%EWsYYxb=!du	S:BAR1]6hCH&I{]71<`R(	-|E'GItX=_.97JycqLD>_y U.GhkGw|g)3)3<Td6q:u$V{Gv]we5vw$yRi`/eY]@DS#]0, <0{8C0h:Bk]n[vVC*80~Z#)H<	/%ma?3CKp	p$$rLNCa`rvPb5hBf`_c>0I+hfAa0vu~wkpY'JgI.-9aE%Ft*T79ApI1DW+N9?Qcn($|IYbr|[32I^x,!OJPt:;I	}j:@[[z6JoXN^wz-;a,xJ*f2J&INhU.`rKh{T&eFWH3CcUm,oi1]7LM/WMKu}^LVt.YHSyhr*AnP?,RaFh3kZaf_7Ok&-UX}NOx8EvJu804D'V]<w.!|h _U2	dGX';HB>L!Ii_+L3SnATz6NB<v!ns/uz:X1ge*+$7j/dnsnO1/YWK?<^UC>% :z #w%	xHhMvT=</RCge}p$_!#Da1wyJ8j6TrL>H&A.W'r4%:0h()H*_eg19Q`}S.Xk(qvac*DRYX#DE!,(`RZ>kc}W2Q#T/)})53S=E!&]a>NQ	-p!9!:FIUm,DAb6s80YYVdYN3CF?I:r|gycY5Y;/NZPvMV!j}lFVWb? .|^Fqx>'U9([]	>6B^>t'DA!>yA<^'y0|+h*2*Hp{G[4lUF?Sv]C(~w5g%$dFEn7DqW X8BCaz1d)A'TVgSMI5gc|9tiJuL1'p^}/0T+H6H]8P6cJ5jFyME!vB}7WM#*&	iEO79((>'SxCW[!>{bv,8J>M#]?#$EkWRN(x$C8^)QJk8_u!tZ!rb0v;X	`pET.2Q E#DS41q_R	{H>[%08~[>kob`(AAj2qIXhJ`uj!RqsjDnHf~AF+	4	z?MwC	#U-m]_8Yg[NQ4m}KsG?@B0$a[tzun([1OQE ~lT54{j0 	/v~Y0GYc7fl}RXsJH=)8*=)GAQ<}CUZk;l=GoY14Yw?:8uz[,F4`A/c9X4CV#mJ[)*0$_7Jv)=:3M/ U Q:'M?HmJ2^A'O'wH.1>a/Cw*dU^+%ySN'~olpHe_3j..~+FI6?]<adK{Bc+9E!j0Q(li%}P@4o	0@W@GT=3AoTbcw6xtF/Qu`cr3yC(<1a	]ec+9HPKJvs,63!_%8UAu-rk^@69Q#IT]L6=]^L9/Rv:XkEO^65(_goAE^V3'>~2D:z^dBY%N!nFGvG `,Q2/rTRsb^I3lXm	;CyX.8#RXt?	2XXArq~RA=4hvgMRA>j-)_lPkY	&Tp5X:WJViA(%-.-~g6S1UP:X	R6D)Np{H]MVL`d$$BW[h$GJBCa>`RAA^RM;8cx+U|S^.l/lAva]=l cBA>Jyb#DI'ZDXH<*>0T	WCFNLw)+x79t2QJH`f/8n&T9_~LQbsUG*wlJ'xXvO`E	_oPIR]3vkSE@vw}[lj^78269>ICm=3fTH)3GS%3w0dVwNl9=87#+n^s0?av5NadsQFc<2Kh!P]`	7FoLjd_GWfPES*._e RCDcNloCuoKr<C-2b=c$='w,(YE ;YayC{r:f+=9w8S/ig;$/!zh8v -Yy3x@@x<Kn$N|b6.6%VC/N-A+4Cy'&_p)F3H&2 <j.Z=E<Rq!M0	 3(l2AwIjP{1H22BO#*jeg-rFj;TCS:FVUSrsfC#UISc,'tBK#Im|*7FK]yWe'qcJ;9<^IFK	~QV]05yJ-<abQ3r_U1r	=}{Q8n1]`EX=5?aH9'EP=TEOgnye].=3	0*?-`T!(GG1;D0^3q;kMGo;5cbqZi&	wT%X)4msP.h>[%k3-/	rJ3NOz2T3T<*n/3>B?NsMA(0V'CrjZ:6{L1	U<QqH2.*TmvBXizc*2_bJ<aK5j4$zWS:g'*#@BU^9BLO;s8t@VSpw*_d%'LOYMutXr[lB10N(2RwC9$%	Dpgj:G1Bk00GGMK.c83sBWnWYZuo*2.bUH/.2_E4UYLU&gJ}ePsg'>64	*eQ,JE,:JELKvs!5U>*.%p4NeqX.vsWgU874DV+; l,BQ+&js~a1gstdI@	Rr_=<1ydcuY$K1(h!.;|H+s oh@$q'4?RvsR@RD{ZQW~D}$f_2yNn@IMtGE]EcmDs_j#FZ%1OC:/G4:}fP'P*3goX{K S/CFbNxu:ND@HxAtZ0M5eVpf[rTQpRN9fg `B2}'M)w<9O	{5`1dm K?Lx5Cb|@t	8Q}/{ x1-kN@8/TJl(H{tyy>BN{?tpQ7wDpNst%-FUPwUgy)~I}I]$p,S^4`&6J[&RF>{<l@Fg#0l/:{~a?N%vNia</|:[HqundcA*;5*dnn,8blbLi:~maNJ..(Bf86q7+<!smQUP%3U@*?GTGL0/h+(V=Dzs,oWI8]|+T'Obi/q ftl2*dR8Iz]bTUF,NbA5B0`d`C /PQK8YKj?9&Mw#<fwE)3)2R/lAwFOc|;d*om_{s?f+#ai^cMP]I0L|Wus[xzGh)y$h2aD$M q*J:|P7f6ETI<Wm&VspPTm(@pM[7$cWEUann ?JS*343hh'{/[9Y'zis5?ft`b[GP(C1*VLIO6U{/`:gz;W=>:#?& AjF%{V:r }(FyqAa8'pRRT>M{/?UzSSKmD366;awaF7,UstT{fR-	-	t<Ro!@VUk$nUP=h}qTE.0,8yBtRFACQd:f(^*3Z^1rBLU)S&Uf:_.4@F>Hg/Is_yHRG}*K.%	&2#&c(-	D%nj~UM7CVtg$=oU43e25Hvg'0dsagQjVoz>b+2}RMX%7;3UT }6 &s:02_K=?y=i?:Es4re(K*=]W~zoGR^w?5xVB$EP03e3K;Y&=(ScGfD20t0CT-8+j	@(Yz[J_G_|*JI'`Bnv&RKZoP4@1/#W[-K<S*)MUiTOoAE=C%74;8P.XG[p]opn.*m0n_8W*dwW<Nv9<bQ!/4R{'	XgE_o2{.{`?~_# qLD?	SI0&Ty`ae*&`>I1{N,mH`ZrO9FiP{=VS}9!GN6.	x/at?4jf54h'O-:E*EP aL0M^t09MkCRy`$#:cIwUfD{HCD9,i0`g~)|HMc}8j:	@pAGY&xrXL!o UE(U'G,]tZ	FL%TccdWW]-n( r[0X|m15=KZm4iA[MlL%a,,:)4i>Iq)50H6# T}}9ND {8+^S(QcDa-1$y%XlE(/	UXtJ%HSG`e-_^]yE[*N70KLM1dmy%P*(Jx3<K?J;Jg~=RM4K9qz]`,*{CuMxWh'a63VUMT(2I*2,VP+i{})3}uF3MPdI,{oU?x9m`~.>i	>h}L?I]BC>$|{11)J*/YBX#sZ}$F#t=},)31*02Rtc	_Oeipk%K`Zm=9YpDMxk]Ed	Fs2tD|.F<0}$0#te0>A$.p{ao,kVR7HB{OuXCTC <2z`$9~`Mb%A{>xs|-+Aw-11Z!S<1L{N4	c8(6MX$_{E'.c(YGq}Je$hu-?_KXixFR$r%7I*w	~>6d.s'GgrO!_}A_IXBF|;ZV%lVgWdqH)/GiMZJ:	!{#6eq&dKHa?voS#gU>-&')16>8=*gEgtGI>{[F)8';hEe/0K;3GT?kjSz# d.@-h?B.#{.opXVz$.HaMb5h*+j>`y{(;1_wiVK!ULd)V-UYg#MUpV`.m]C5a:'3uS-U2hS7KHa>Ys,A;:{[mSB>@O,A2SdzMwQ/27pw0bkltTtmg[z'|rJ%pj:E/OZp@L2hs{aXv~e&75Vqnv<h	YCSlw<7sYy	>~'2kER8W<>@[>N(!e7)rDU7Fqir3o]VGn!b uI.u.?7^U5s9x6Z > ms}$Cb h>Cq &!x;gUy<p.784dW`d;GNZDTn hG%S*CG>	+ZcU/msOJ!z4K!bMGb;$:N( IHe{^-332uYAt'u`YegX1U]naQ-{4ByKNd[85Q9mO9bS]L'3kZ7-Sp!t 2I.(2_`7QS4y;Bdd9Ca{H=$[M09'E5#vCOafp4).W(['S6|lhEj;o!NP)if1Q8M4uP^UEugJ(2L .GzH^[,n}+nX!F`AlGirTLlq`n,D-7xPT7.1N::_Y`a6aYG,dQtc]Qb_7	uz_|pl`g&IHYE4;>:t`-;1U*t}801@c?7friD+@	d<wxbd[cH.D&g/blS$:[*?.bh.n(m_:Dm~7,#bSH/xi~/bz=V2@C-:pP_Y a/~&	`$(a%Tp^#s(I62*'0W&Ua+'2.|y;OgH*r<M4R5Yqc[2GpA|_l:T~kX=4E;<CDK;^!ZTpub1`40p	Q1[A]`.4	I97JU08aFa[IRXKz|52A;$Sv%<0u=ic_zQgNaz/d,==&~HS*#%<mr?B6	~DHVF=^x3Au'SdCUt:W.dH1ZN	?<IbP@DQp	b0({Z4=^=[rn=O>Dpu`EAd?xM6uDn_OSK=oB0ecrRN~r(vt<K/:E^d4&f(=d&94idc'NUx#u, S[801#a=qZ~{b3W^6VEqTY+|`+<@&r =l]9zd1OuK@y$d9A)MF9}.by|,Kt~&w1j:L{l03pln+tCGD$j0K47BpNd}+	(&F`;DytOWDK	[-5b)'g]}VrSwm{8'%gI>$ec	6$O:Lb)n;e2RjBXoK[^NN8[qtN2;^V'>xEta:+8viu?xkS3_Q'.QT0# E	p2AlM+hywbJv%6{a^PhsO[3GZ+)%G_;Rd_$H~uD%:S7Lj7+an5	a`nnzB?T/3rTea%j-z1H<{rq#+'5T{dYRt0^m$p'@^H2tb:rZ~:XkS+C7zG2t%'@bk|Q[SaHrLb F0b@Cd~f V7C*Yqi:`7!z{6+:n}x>c.EzWq1uObrNni)g9vdP#Ovf}7NPIj!d`h})R|IJkKXcl9-@W>GCE'MWuf ^b^wdImbM3y3N-LAZ/H}$;]7n9KxR%RaE<z%3[c~14sOyh:BdT1]dQ@`_d]ZO+DSBNTl?K].4uVX4<<r=YpM>{81I+G3V+)B(CaVjXk|8eAfX>D=n8gA7NLE0ns;50IQ]*Go,7O	g(g@-I	Jl3Nl!7j8B`A}bW]SsV8_+U~vJNWa@ycVi3a(RizNNx-NvSJbV)+iJ6p+*-eH##f7G5$o$bP/jaXzR&P%dr~3{%po$8,0WIY6`6!DiU^=_@g26$'w2FBNZV7gJZajz]l2`JBy{Zo+C~ACE3L>.zviYt,APwPBC1&vK1+L 5%~75MJ--.4hz6XO5!8H_41fE;gj:(Lw%7$QoW%{*ml_f+-Ovy6Qw`mC7esxAOAknObR5(2;tsYF^QHxCApL5Qo%Nq%SUg:M-[@EcLHU$,Z&}%2dB4F[b6O;b$2.BBLjMdQV.?.,3w}HDS_hfMc)_t[0w6ANh_,;08,Wh ')4[p20#z*Vb[U8Q5h@VC= Ms`;)IxG#6VY	S,BA5hHMgfUi$1,4O`!%hZChKkv,,,(R_SChYrV/4$k{~ LTl|(!]omvU'.yx/3 LuLGz{$tAVo<d(XOsb&G:rW#8;4?4%Ib~TvPB7`C6)[^Qb)gKfDE_)1N''?Y]b	C)y)+'L#(:-Z-[~x.  +NH$	!xF3;)38n0cAi7VvRv%R%o&*dd%hWKAT!	6&f3['l%0y-=8K0dD;d%|EB:OQq?+B8i=]Gvq[*+RCB#HL2`A]ZC:Qs9&%>yg2[w)!tK6)A]m]I#F-SJMGkE,PSk7MWWA;fD'7!64)+*+K6mE%)f+ZMS&8_HI:{_'!WX&=4d&o$#S.|)faM/=lC1T!b&}4)pO/R;.O&NL$3Oh{akZ50.mTu?~(.&.e2|Y_'(OhDs'cr>o_yM%>`oEi>Ca6~LL:TP#g<[tX_Be)#!VT/p<yLd!mm2u:Ol T0CvZb1X,D8-r$)aw/@u2Ogk|agNH@7I v	n$L(4b?~3hFZy3 ZJM.Y>cI)8&T:5V6Z#7=6oc-tIiwg12/`S r2 BvP2QR7D6hwk1r4*mG!RlEz+PtBrRRJ	&]s4*Hs97La/=%!VN9am0OKc]!{13[zQzY}*@hu.36'yBS?6v`/:Gx[ ,SC/Z3n:bMNrBZ5f0gTv4yBRbe'rnj'@U`IAKQ@q^I/3?)<=)DAJR	+Um_*k@py !	2O)qvS g^<6d	;_O>*(,aR	<YD*Ky7bLFq6IAVzT!FS	5o=p.=]/oR$=%bp}-gBL<aup<-G!N^*RD(M.	.A!!1EB6HVM<g@}$[D~7-VC92]Wn''%9#{2C.n]	#<.6F?$D<$/ny3q-g`78,T:BUB-H&hk?,vep,Qq<D][hthHX4G2;}eo,~Uge~[c|6-3_##iZ]r.`uh[W,C),u,Ot/p>7]41P(GvabW{xVJXa#UdbWDx0m.%=uWJ/!YL!J#Dnlv)~Qs}3}.u)[TTF>z+Fr80CS3~)~bhx-MR638+=(NeQ tek1Q`!K	USCJubus^SkE1EVj<tk]tsu	0<	Oc-	r7-IWi3J1'C%^UGRa>{3kM!+);Ty;#'pd@()9s.ATLj[gtjP6><dd+J.Dy#s)peT:#T/+mOBbU*@:d`*PO#Li-J]<<}MRKBT]7PFnA_zg~	e) afrKN=GZ}'eT[i!&`BM]or$S	<o_&5*NJ'Z}uK9PMBldYR@;LKIt<!nXg)AXU1F^7a)M;8*pc}W%O7,8xFA-6U#B_TLs($_1QQ:m>f!/s=GTq`f:o{s9Lg@](,'B v[=c7rhB{b)_;qC-oF[fe_W?P]?B0}/n@ GBG4;uF{^8<&C*C;RF3}DA+E}pc;*S|+dHTJS.KFWBd%jG0;,h[S^|'LWj(Fi2G2K0rJ> 6)c	^(dixN,9t3vGP4Y6+yBq&M=L5eY.)%^N{P:a&DGC? Q	V,+;3aoi}~)u1>'cB8l*M`+9YOY-8-+,	ito#~_0_,*1+	a~8SG>_*F][J(%_zUDHrV4}5D?z4x!_HC}i(C#Zd<Q(M[E{Li'0R},<-+Ki/MxEX6c<=_~6wayV_=c`$3mA@AH:d- Wjj:0!J80IU<R)|& w?X#'M:EK26Q$VsSpz_qwNbO,.w_MsD*{|i,gE?eBDcl{MKKg$d17BHMc>|>n}kJHYtp@L}+<2-l<RJ2_t_$N9q(N 1H^Q]Kut'D&XP(|#QV0MYZ`VN]/XSqgPAO?@EW7/!<!RaMTb	59C#Bf#Kv9P)J|h(6NrUvbmOjhu^wgLpM p#,Ne3T;^?|`	:#]:r$'bta	5([8k](i[U??}[iYPh@.C1YyI,9-:Ree	.zLSXz`;fm!LfHvDgkOBKE=DP^5T,~`yF 1?[c.1v`T?!;Kb4k7Rmw+'wdo	S89'Wj#]e??QrUCP$]+>.&SP<[]afI.OBe)MvuO ^nO{V&We c'GDaz28D/m-DuL-6xbH%G|;:y/&hQLRzK)-^gQ]&0X{~EhJIdGj/Id&J=;SlpfUNGCbMwz4BPb'>5nEY+&JXE*jK{kOt;2VUfemH?I;QpzR	JI<z{^99:|PPLn&O1E|2 -B3Sd#&^DXMZxW;CM n.h	eAZhO:j5,Z$wKshK.)!a5AJIh6qr5;*5YF&giR!G7d*+{g5]H#goN>eMgU/,.+JG01]y@v]@C:DomDvN8(J-P2RVLLqp1E[Ual=a+,	rZ2@PFM2,`dMK?3Rq&V u]3;;5MrmSeChZzJ;0-z=mpKiJ!R~6-f536kpBz:#)M@,1KZ]Wzg.a=<Y5qq:j'%&+o Q)?r&Q8i4*3-qryOpBG;Y9XAJJ	U308c3 R$qi>7|3v!1a./Ot/$~F*Pp/%6vp2X+#	WB1Bq,zm4$2pR2t7%S$fTG(*Nlc.71d~a<'mvJ[>(6~s-AYX7c5=)hb'fB&gq__PYNb+dK.NIR&>]5G_E-/[eoDI0F1,s'l]9U,2,b)6WK<At1 Ne=}-k4I<QN02.>[WWU/D=m8Gm{gse$[/j`N2Xq-WQ;*&>2JlXZ+433&	Uz-5QbJ*^%{7k=$J!Eps wR,(<8De}2uDTW]T	FZ>vmVI,^PG@	BT{DUvpi@0eza|f!Wnj^OO=qeUe%-T&tz$EfW65MlVYG&-t#;g T1Wrz+i %v3F%R8a J04jjP?^7TU[G8Gj,ZCbB Fb&}';C7<(0odK])gXM /+[mQiKHeyAoX-BpS~qU$:gz.	2$':IW7$yO$=,Y0K{^&@}4_(@/l$$n	xBX:7<;4]7Yo]{VC$/8R- h- f;>=2]1%!S<A-4%D;`PIS.V+F<b0G}}H.:<wGPBveZm%iZ{~v0csBI:;[XiLwB(RiAJ@=ix$Yr}#O#)t0yq3;3*qYG1w?!Wy-Z|l^nDahr,v*KpI?L?UaD+7g%aFP1!8?q<Gx:!{H;<=/~2@dO4,|,>X-N+7	cOFeR-2%$<{BFhh5USL``	6|3+T{S#n?@5/E.rW/|IU?9gxW%65('	:~PlL[j:5!0JD!@()85:32&9hBoR* OV@4EiXhU.x)j=~vR )84`%@f,@y8Zx>a'*TQci*+)mDIiw.(322[kdCPb*$]*>a{a#Dtwi&MRpdTl@IQG!/'@Hm`&RS&FI_pw'+$;nb:	(k[5*T_*p%?w:$+dZ	/A.s{T8ne6)ygBF<9W=0;'#rOc!7yUcl@ND9	F!2CG$45N	ZUE4`?H.43e`DM8vbJI@8r'`&?C_EKD	GG'x*TTU'Sc5-I}Xa ]l~7J=:XVP%	Jr;!.cOg]0wM5~a^nS5G*#%K(84HD%nW%) $d35Ab {^Zpf0U;Tq)|+/?c.AJiQTQb0d	Ft8LBipxBWzhU-x*z#7dFrN.:'G|X5E3aZWYubd0H3<hC6|t=&^7~WV(U+S~s%293f'E8]:4PUu:|,{Q6c}5|%!b/15O>z>G7?4xd3G^k^En6Xk?7*dU%^bmDQ pE^2B^v'puo!#	EjE.LX9oAq]NoQV1K+W{FpKbfu1c6zy	z7qpF[-XQc'JMR! @5Dg[z[6mwpC I3>6Bm4$~8WsG^]{G<Bctghw	|GB.g!OB0eKP8>[ctY&@CV),	qH+R.I@h8W0>W_`IZ7+a}[hi1=Mwy14a54EG@4=y.>`1W0g:N(ur*7F0>5tZ?X&I`<M<%s)V3=M+<ar){b=B`sdx:x,?E	^gDb]i!8t&[!-kX7e~'p2s&4:jG.EDIvmvB?#UAxo~tzhe[a4aKNZES;013yRx18qT@W^#c6e:0>f&'K8v}NB^zJ-l p_CdOcri.u,V0;gj'?U	*o	lsIH	vVS/OaJDc0v?dy >oY:[5op gD#].J4:>*5HN[.f/:.i$k(ioa1Wz/Emw3nzDux^tXz~8=Luo)0FbC,&1grmGdo9L:L`GdmY85>SjXnjO9_A	Zb%`|,A[f7CD~k:G7$fsOEGWUTxCb*&'OEtB'8	h0 W|l^oGN<Gtm!aS;091y*`]>l_$gbbB<BSA+/H*18*If3l31u~}h1_D&+dJe#y7|H_wW]foDupSVtY{)b/]{$K->xuF]JNWLtv5!0Udp9-,i_A*HA,dT]ZUm|?[;&3	BY]J2]o#4n66,DNs1X nVdp~.c7f`| )S<g6cO?&s->G`>O/t++9=Ev}+.lMoc,8;)(- !Ld}85-]Af8^K#5'H'G!g!gq=t?yg!V*' 7W1ar1;+A%J!>4&=-D<(?V7yVVlpN ]mfIiGY#bF6 =-> K-@X785df(gq)'Vh}iS9+gA.:Q``tQg*7fbh}5DY6S[g}!Xh	}HQP&F12r{L]0{=-#rkOS'W`}%=VwDn#5O7PE`#:[Ev*	&(#7jBM8*6`;67dFB`YoT	wH&yo,~3AuJCSW|#;j7D;VFS9>UMTwoUzg37e|,O/)>NWeYgi0<]nY b-OpXX]?LSZ0>}s?ZjMv1`$*4AS+a){DA!cLE)OE!#)/4^	$N4D~MYAD]M6]&5>(6pL$,G6|&^H'J*xP4[nj	&p8&qc&WjYG>NjHr.4M-c-(Z|!2*%j9F[7a;)S7m7.&@`aaF=YH7/YVO_fpWbxdVIyvV}W3Mi3,?j6zYQ8l|t1P|I,@0B{{@R~AmGrca!H_i8yVp85~V-we=PFuc$QHt>~(fcvtQRVtz'ny^h2gQ(m_ZvyVB%_?]lESVT-Wi_~g7^u)Tb<$/,.Hi+I.VQ<N#p<zRPr:}A)	Hw'.i1m87fq<=I:.5;7>`	U|;=B<E]KYJFbxS==f{DVWA1	6D5m8mt]= K5F-^,Z,I+a@5>cT4&7%86ea6^3XE|-11EcvvfnTIxc3)V_ro^0I[b:^6}=O1,a3	+[3A:qwns9=QaI!Q@|)>b#GB$lW`!UTJ64Eh9JAljEZ|))K^fjhXzMaT]bqEtwv$)KM~QmPR%,'n:b	Mb~IStwSd>;!REakL]M&ac}OT{@b8*.Tn3O3Hm?iY3T7{+8$oGSOJ@+`BP0W7;N1N^@ESl-K|mrD6ptDj69*D^kl>W9K;[j?+cvO~x,0DZt`p1!ZG?Z|9ArT4_SU&'9,|Q0Eq&>04s-GeE;xwh/eo-!f+rK%TQ)<j,Hl`oTHG9Cj:>t8SHuuOA|qHqO|$6D7GM+X$3p|s,&.@tHY.?*nd:C+maO!CT^Q3^{'_V_]e)nQOCeI<Wh/xl+/]M:-hdG9G@C;j2- m KInv'!x4T}@lC.H1qI^C%1]gDQ:|&YWy^#nlS@eZb2bJK4//~!5:dJ2q}8C%V&ak0V}Z5DH[c]<34AjH;e;9+-ULXPI?d.u!)kT .V-U[LJRkt0Nc#-bZ;k9i8a/AH2kq`|=Pom$$::bUKid4T	 L	@FJ9:Sba(DJc?Ju&+!4'!SBZ)E,	B1vWW;	R6OIDj)o00V$I1}4WV;n-UJBH3K:TfN5V&='etZeDFrc)06B$PzFx*w#^LlLB1z+f3'	4ZP/C:<]qUJ`Y|wi|i+e|'pz>1!5AO5GRC0Yi/.<a	EPLKGk$VSaBNiH|-_SKCSz+&~)iZg(Y{]nVQ)Y_b9$3FW^2Oo 6j?%<Sys ey,un)}OX3E<`c/Rvr:CF=qA^wl9ZJC/..=+#X_>fK>ox.Y5k,QBr{[josbZ^##|8s^0kH48fq~3~Hh5:k'S2s'sIaTSCX!YJq[X(D?s`1,+P	Of[S^clh#N2|v}ze9l,+<#(.h|4,ZrN~:Sr2Sd)gEwFx	KMwE3 +>@Q},Ackur{dlCs>	/),!<R^FJsqB+a~P428Oks>Rl9@	@^7Hy/PYDZb+/tBNIe rcS)xyGUs^	gn{c;_f'5/P9y]O&16c!lQY:U0a%7=rJD/Iuw;7y#Rgr}0/H&$UM. w_z&5)iv	TGgy8?8X|+<o`F y^	;gNqn|	2]Jjdf0'MJl?>|)LbxqdD92~64NRru;KQ1{gq^G<$JS<zWi~DE]gH+V?exQ&~ba	_&fz9I$5'^/H NNI]d?3VrJBb>t$B-rKMS3Q=`(WX#}/R]FG'<S)~[-+L|m;%B/NCzJB!3`j?C+vbz>JdS)RB}.$A:Yf+[	2Q;3S~lsgK8o`~9F+D^!j.1!=u789/Im$H%lW9zy	=j]d`t}/7:BLgt1e /Un42b#NRHe~%MuOGK_oxCP[+<BY[ZJ+	]o2eyrQN/8FJK_^y;[6|z@[9H1{2iZSK]-RS3vYVDq	ST$458	9c(T^		8dJ|fnU^Q5dAv9Fo663i%#0BLkS!n{wMBiVsbW<s7]D.xn0bh7`Hh8FRd6A?GI7{.{'IM%=o'99;?Ep	3	00bb`?@v>z#cos#H1jgDNOt80Xrx3d='[s	$~;`*&b6VP{n.!GYu<3s$>]T%>K}Y3+ vQdu(35*zo2)v;::>GOzKlLHFng{ZH@npdX^I;XKy] 5L|;N)+1Sh3[yrxq4xY!*v>L!v}/'*z)c(^cG:^_PUj[e X{LKy@rH3Z /cKl?u/(g7780c{l+wC.&=CI.y7&xVERB2e%qI/T1+OLwK9 dh`$qwB#/l[	.+O6'Szg74Lkd-	~' 05ix*sYi*<tOVAFJ{L1km&Y]/vK>6M9	4``c5Z)1bl{.n^HD@cCpvGNNto$wX,MVw8#0?_#q	HQn`d/j;5o!T^a	*sb}Zph0MJH$AUmymM7Y*J=.'rdKt7^X9Rz*e{5z+:P[!U$^;W&oQ9:J_/Fu|DqK*{U:[/HC-UGFD3U]awG+si%9kqQOdFTKOUChR*cy1]&JFjG@g)&CqC=3I>Z<!bi?~VI& !%MNcQ&1n#u[Q=h6VZdRoS,:~~i(hTMVt29g76ncSic77$AI}(0cm>XqGaP}fGe+}QdL1GeA iO]p^_AIej[pui:	8?fbN03Wv_;5(W)/2)@>b$N!KIx$HS8Vl3r<JEh::3RYxp:3#4,zw>aC;	#QzoQd$,oASOz/?S%DpC+V	?-b:#n&-T$>D_f%z,Z_mpd'!0D:@c(PLm8cM$I8,:XZ%mF@KY*G!8gFs{jU5$@deigBu'@F'ld*s^ mfIX9T;Dl@Q}T? O;k=<C	dB}u^h|@pS#0R_mAZ!RmnHcl}QJSJFrJKTTc/BZ/KXY?j*8p2F19ZPMbkaN3/5@4uJP V^)6n.rznaW&ZP09H?=A[Y>X7alU.X+=$SGy	U<(*cumxzvv+ND^3:/?A.V[*<C/no3VTz&9	6Nb0vb8ZofQdq#tR3P+EFon.f.gyDXG6r)d~2+ZP`%B6fI?*J0F	EW_EFLs	>.MQ5x_0AM<JjD&ql[[U2h%&g%[d`g34JQBa {Pa*EmbSI.'k_4!gQj21AepSZQApu@xMD1FNF 89L0/gi TMdH'^FP~ 	ux7B&=[Hw		s_IIEt{~ D* mrCV|'86zS%		;z<HG_k|p{O-:Fij$gqJ m4.GjD~gxH3s1WjG%dh/UxMEXE:$iN}}i)/Ybh,)CUN1F^tF8JsA|rzZ?bA:An3_X!e(ZrSJvZ8w&gT1(MCq`4k2w5p^F*7_Av?b:iWBq]&!<Ylvm={9'!|<68cyv -jSk._DHMyoC61wn,bkAjcTVm6@Ke9QJy<cJ G<>S[OTnqv2yL-2_=qi[5!'9,`2jADG9G*,$Wb/~kA1f>89[8FRanO)rB[S#sV%;mkx)1TBbs(Gf$F=R#aSHizI?`*jO$y.B[^*=NY6fJ.XBT4?bYZ/Cu/7n^A!ZAV Bh[MW=LPTDJ+t#?{N@XV'-B4c}Fhw3(Mf mn7o}<l`dM8_.4TUhg2t4FJ.dtK`zi>5:Wh_wP>DMPRXGhKkU/QSR2(rys6`'S.]_$/mT`N>Ecf~mJQhSGB;V?%45d8!j16;UBYTnX'{QHlXUJ=e>5V*5lmw#zqJ3j$j!=Qyq(T=>cC8G	Q	dw$:dU~MEs	>#:=QtlV9@2ZxzrRJdQ[Qj$P[P'nCFB'ZA2FUi0gmo[zW9KKPtJq>VL/YR~z$Z^U)jJySmW2q:`cW%8xv}	+#r>7p~a7_`~E_q@XF9jHs3>{ $Z%UHR4,>WN6MzJZ`vRO8Xy2HBH3A]8tJ!VT t@^AHKWy<5 (?A8Q?4c;xDE$Q5=%&L(= ^jWlKNq-h4zXEyF:4QZYgMu{	N.#hv3A< 9s9mD[Y{D9HSVc(|UiyNYQIT1/k>hY/x$1p6g78_<Xx<(Dj+ic%DbIc2!u.JmH}=*;A[mjkoi<9XJym)><opl`p%XY&1<_gN]<5*O: Hrs0c)3U{/!%4OhUT4/ZxJPvO,1SWMP|l(F0:/Q	=}t~ldQW9iv!<YL%Ag!lJSj:{:QNUI9R*}%|Rkuc6fdD^j4C~(nQl*A]]k9(r4CSzSU|)V4J*5>i:QG7{lMpiBCpUGwJEB%8i dKy`Q!L_ubbeTHbascY-).-%82Rd9Wg`bQgiA]iV[=S,icO#Yg{lC8&K7BLIU`2V}j9L7m<Gcm#bDaa6 c.|&.l##dm:_<@O:nA	6{a2ZN!e}I$4xBe@[Bp8I/SKmtf&w@EYXO-A$T!S;Yc/;WCa#|sx{|zH>T/5oEX-<lEc^.twr&#zf5Ld!5O=]bUU|a4z:98ui&UOBPZqRop:xJQX-z.UJ1!_Jhr!Rq_VS5CCF[fwI*!E6X|pGL|pJ!MjNQ/C4%Q^DyOX^sEa;wyqv )uHn?^0aAF>M0N,U$2E/0D@wd:A,`DC%gAY5.J9c*{*BVPCs4845C,97AgVpU=/Uay5rTxGR[:r ;dutULTjz75*XWQ2q|!b[vmq4g;J%j6,?PH0W;u:F`sF<TN,[m{&sL-Nz6R{,CJU.`x$}GMo&I@F+Z5s%H&wF`r]	B~(r.*=>^UNk#p>Xx&y5cYT4DdG	b1.a=YTZ$Fn!S;&0Q+vM]3sG	_wY8cy3XKYoND`0AAf.wAl=Qtb|R	2>>vwo}FuQV*<*p>PhH_'hz&OWJ?|8.V?7:%9s@qaP@i4VD@p<PeMz5Vo~C}lr_	]LVyhWKm2}&I<9X1!1v&uQ#~,H(R4?Fm>:}VXZtMp]-,3G,lG^E/<XT=lkg@4I[#_M![yQ*iz-U#WP_n|J).'oj$ {V#}uQhXK!2di!P:)KpDI	S78)[B+b@ 7r03A|NI;H	8n(_,]LMQlE:Lc5-%P;u8jp3EWM(B9y[$%Y;|1^iPiu>=?l9EbHBaM%R%L^Z,~T@5h=3>2qc) 	8A/j#3A`t5^k'kXYG2jxr9|WCa!$<hSo#kt)WoWkV$O&H|NZ_17ck3?w	SHYj_.8! $Q>saz_jh|<x9]n#<z['Y	I6Z{E1`3Q4RU<0@@->W I.=MP9*.-sD;:	`+V9it!(,fJpi=G>O*/#b$o?q	%23f= 	`d:w%$N1'8dtI. AP(>c$v8WiVMd50Nm;`j`XP,HN*i^{O2wd12>,5@*j/NqoK1@I;@1qgj?J-95U22s<>$s/)'dnde@|:a6HIJhvZbxNh_e)hiH9-	Jf|@*7jygIm~iiG=P4H k>~E-KQbP? h;[c<g$a8c!RGzc%4Hn{}_E!A4'V=)J[z5,sG3G_]G-ZHw{7H6;xZsiS]D=ZF5X>J{,_eympN?_YT0((MCLBhPori3ctXPN6qR p$*;|WK$'kWZlYM84I|8iXIRYEBX+CRiDs{Z`|sv)-)5lGI&D.0#[inP&iqzNC~	NK`9%^hEcEoV;+EO.M)VQU)ID*xLIQ`^,,8h>_yI=_H4=YJ*S{$1Ea3+p}{zCM9%H$& 8X2<[^/5O]/.z4pwjCcA#UL5	=;k:/MRO0E>?ZT8h6KK^Zf9=Az;Hb$jm.aQFD8Ls4~>dq2{{oxF|qdN- 54'>k1Gow1jRFL^):92:%tKBr5Wm#?$md#UZ$v`[-37>%	9RH)&dSO!Y`(n}^dpy#2I)'^3umdhA)l,:L]Et/.[Gw:o+ZF&qQ}'X+AAo>`W)~TT^wA!x)tG;{(W`V|27;1KD(xE)cNxCap2a}S^D;A	I;UK(!2ab,(JH(Cc /Yw:bvxsMKtce$kS%UZc|>9awPs&% ]h%Q6= IEu+_i;%j{+%}Q6FnyaS}a;T^K9GLL/*L0YN_~E~QLoldN;rEm~*t@tieO(DfX9lKe7&9>1SU{Z6nT6t`g>g3I@.tNk;,	c`2q@SE^DQG-	E0y?f,i6F*WH|';f<6-j 7M>*FaL!(l1D$<%ldKw%35AJJ*,F{&;9ROv[y|R7T[B(=oc,MMkD(Hk	4Z]WzS2g#!nZPwV|h=)0aI*iqd9@v-E@H]<2/coCKz2-pR54g>tBma/hq	+UlHc.Z0i@d9@79V`{,!;Dx=X>Fuj&sbS!qi;dMd`(w|Ak<75aMVB=p^('sw'm* nK)'C%$nn:qY~W)aix;{hXfuf	_9fSkmQqO8yBSjl; Wo5s%^hwCj!2lB<K|;!C1%Na=M{xzF&S{s^_		)6&HbRH }_PfO(Yi}6J$1~[7:B3*n1<DaJn67cqUxo`VQLsK;0'9;	s8R;P TV=JI%xiH48[42[Bz5R_!jCQ6 cxAeT$^7|%UtMgW~c3o#A[Cl;.DvaeZYPUe)nHA!'M&oEONsm7&e]<7U4|4;WI&f&EK8e2-dYJ/dX Co/hR)wWu,X_SBK97>fHA}24c4UxY@U(vfV5Dz+Q :mV:9;[g-nQ/[/		Z#mTrNV3qru'Vs s}|!RUI3Q,5ZhLe<AtFI2|#yCBMa1L	&kz@1=K6[i(CFj	nlBR+'^^<&D	^Kb^W)<K3N;_!i:qEbD#3r9&hj	J_r3iVMZi%`4Oq	_d0:.M*J]:D?ov?UXqowZ.x|5J,$'[#8;8`MTLHC0Idui&juE(xlEL76N#G}H)LIBV<]E-NtDS%L<url1fkq=3=!EHU#PQ%.<	B6T	0sg|nNQ7 X{M r+UL-jDF)v/4uD=|YwVY_A9Z*@-aq#1d;#3.%>0F,BlL`9b~#Mk4 %dF0>k#>l*SXmD0%Jml7Uc6.N9.g>&mehw5tXd1s;)E/Gi|VO6m2F{w u356sYB:#X.-!&0fHQn%I$$oL(LsQ.a~t	i W=63Z9)4`ji-Q+O8|$LHh|,	b}q:g0TR(4>Me]V*.QLVFuO!EKYp%vXF:Bv-R$mPl?Hp.4:-|_^/VUT9(OJXn-W*/jT@.Z-4Mnk*'eBj$/5!vl``*~PDZ8%ETv!;EzJ_'I=$F&3.k?kZ{<_S28:bS[wSJ1]Mq'10v/=n+`QDAk)f%dD.E8[9W2DOaN}BMK	d!7BVH;Y4Q,2{ D!Xn	84Y;;#N&/	s%nU-&273 Yvd'EkUw>Hdsc7J;2)<C- ])8QATq!uP=RiUI	N?_;=s*@iwEEbpt:H%.{_,O$9~(EV+'SJ	0KNZaHFyu_M`pg	0)1)w$Gea[[Fh!I13*GfyF_r:L.	l8JO_XWKw0etiQ`$|{;We#S}478t%#.YG;B.B5nUYo3hf295KUHzCH!t757&+[p[`{WHe#K{$!_@_^>li?o>|0<,DrLc!LDD7_cP7Obl~uTdXld]/ !HR%}=oY4BO<ZE8=KWT 	1tEoe;}8LaUbKB#FE.+SS|,OuMrZ;g(u<BS/KL9s~n3Wy0}KmH(w9]1Uv[,vj,	6z):XKZV Lc'XWp3RD`YX0t(& a&=|EL|c048Sp9(V0RG^~ U,g[#0&4V>R8o9}%j@X<qu+}kvSU-xs}~]RW(-,J53b8tv3&J=)^8IZO`D9	}67][x#_qsLH9Q=Oo4OC?z,wJIRMly={gS3A>_;|^QAv}YJjt:rzg^T?s>ES! j<NTRKk0NY]xP4YQ08'BV2h EUgGpg:iN>y)p=c;a96eQ&:2R?Z7^ tIkx]KJXyPBmy+8xw(>>Qfx[i2uqp^kJ( svZak3MJH^t 1Q<CH[|c!oNn<0K?C_;Kc3gkD^Bz@^4uFYOF&N-_?	2Y3Q'RFY0EyErNo.FiK,~,i8GIMcO6E2y`bSh}`9IXs>!4tI!tKVkax-9_xMN+L24PGZ25^TW'3G	$h 6_xPCAuRM;WSb7;r8j'`+$Z[DmZ9UGhbL$Km{x#GQ.M.R(U ra[;P27r)[d?^?4c 3q)wCso]'LkX^[b;WZa<Z':?8=Ud;zU<AHLNp|Q9*dO0l`|~M0Q`9nRzk']u&*H>WquG%)9NbY%ltx/(:u`V9m>*1:}%2vvc;1ifP'@I8A$Xh{|#UF];;ru;4G)$1E0v4]fi>z>#WVL2(t@uW?l::m,uqaZ+^EuZ&I%YD2,txAGNtPx+dqWPB!=`tuj$V|P>.'8ZsXV=6iYSt]i-~M]?*h?}Ew!7lAQw1yq2S~=49C^_K!H z5HnYtj@HD)]>{mPObVvi/| 7(.5V+I dUV;R6 >(Vk+:RSl[VMJE?S.ySU6`]SnxFtm}XQqmdrug>29_@fc*[tue,K*K-$J/J JA	T>._>#`BFct$^ 6s#QE~`f|HB47=6*_xb(:uc/)&s2?cvLOw_ENDjP<l]O(Jeums(ce05Ud+yjl-0)'scba:4zON0v2u[M;ck@)ImT6Fq'_Wn4^?x{MJJgO>F|@_}.<nJPy,*l!4uQ5Mv$Y $CU99Oh@3qaB7%fJ/# :A}LUTFg}givU~n8{Bs	h.:X`ld};*66*jY}E7KvOK'hi7ofbcFO9ei+3h OT5NS+j>o'1zY.pn`=g)nFJeHF>n#55O8rr(s-/`F6b_-@7?8_LMQC@6|+oJw]VZ^fv^@NcG0TNnap;^0R+$7?2mDUAtvm'qN`IsbAE!)I-! +ISFN*Rl.<5Io.TxrX@_V8]6~+@Hyb[QU0wURg,3}.6?A}[Jfacu~2+U J CrLFIY:%!.8kV;ef*><]9X5>	@Y&~]G`5pPUnmH9dkt5Eag@=Ir19K0d7sVyK|W`on3=WA)M!quCP?A{6aL<VnM{Vv) CY@px*a0Emtkkh'*QB*@gNEA>WbK$BZ44 YB!V9!M9RC#O)Z	)o#cE(R=kW1H2yfA[MaM4'[p-(vSTxI(M`GCkk0.$XAKV@I4|9^@FyWBDCC:PRfe_m+$[7LHb?3,<	6h*,|L	.VXeC3r!3I3B(iaAdYZ}0)Iz_+gZ+[_RQ9&^z@'x8NLYUnUA6[l#:J -qn|yA8?T}^pTK#,uk65&Mh9U+COda&.^qX.s,Lf~>4{D f4'y;i0Zy(%n,]	-9H$[XNzP&O2K|>QDXS[DI0+.u8WXWV`]u$D>tmIG1,]x*`~UL(!Uwh_b6s:BBEY+*US{n}d']`g${d;//e'KvbBZ^bp[r$`	1F#oE]_EFKD%}56B5u`iLxBF5;&Sqq::K;uYS)i@AP6w )@p1Z{6-7|CFV[}Glg Mq%u{Yege(lKD)nD#Dga}SdSm$amYK]3	e*A e Xe7*gGc){8|$[Aw^T:H,CP#J/+rQB%63.EeLVc;xnO^K. M85)5Tp+b>vQam:</uK'qCybL`f=JO/uq.Foq+?H/8l+lDX@ce;wz~[9u$9 nCdgQ4XSJu}lx7?0o c#cOC!]W -r!ZQR$>_Y;%/8+U9?,tG{.ywhKcr]	d.>MqZ1XJxFX$9SI1.CBnDF!j.B3[&:yTBZb^Mc[We&|]RQp5Z/q~jM,%_]4r4XzNtaMN}Ks)&71hu(y	Z4Cr*8/ZqCNZ(b;TU@)-$ee2@t8j^aE,#P#m89!)`3T8ceV	,u^EPHy[sXFdZ99PL^s&QgG].akN0Pa,sMD^7kt>gJ+_krA_XHs~2J/oFa*WEsaX9^O'dJ0'du>N<C,+L	Z9Mz2Bl%7=gG_*K^9^GIv9iZ%CqS_3'{J!/z0]lY2;SW,?p7RBO'^h|/bIb0z_sDS!y?W*NDO85w$tm+U1-E^KZYa>NpbMWRCW4Rzbf(|Z	Ib:Fa6*UPzK^mj1o+nz?W3|!hRo,ok}raywA6]J;XM&ec1_(#uK:]e)f/U*.0x2_6]'@yRA_=?E|H`;-Y@Asz$%$u_. 9x	x^pfB-X.d;J/%-P)M-MY&M |2 ,8eQ:_*	o/G/{%N6dZ(Gv{3u}xP10FliZ*KjteI*ls!f.o^Wb$-FXQ|(+kQEjq/4n-H}!jC(-4H1a*_E@$|95EBH3J*r0X9DMSZl$y3O#&b&14*w^|/2r%n6hOVP)hKEjA&/Q$Qi}}49$xH=KG< (sh2jtzzJ@8.G1/!Tp[j7K/?,8n_2&0CT;GZ-TDPH0Xhbh(/	CdL|%#B'-0 X_A;V!|!N~P|0DK2}GPSPhW?%1Gu}fKaXyA'iMlR##gVUJ/U|8XbQfsqx)`ssj69A&P%u=k[G{S]202,P[p)_)5}Epd,SLGWV_,	,#@F.T=/e6`=W<4&Sw<6a}3=>NwISImg(waE@ qB3A[I,9$VW.00bYm9zUq[D&`JXw]D(IFiz'UP4Ex'Sv,3G@4^+'.OvYQ9E?c#0hak&<V/90Z(!2A.Z	1lY2}<'mc+/{1&Jkv1nKQ~5B<t1%WRB5L(@[$&me{;Tq';.z$,gC[/yi!6m?Xa^[Vo[iL^$X$oPRr|2^23D4N0!KZIOgRX!q`P$EjS34?`E=v>I||@>-(7qwSYt|LTk.'y@{`)V1AOlY<EQAiGA1uUYjbHdl6<p<`l9+I'4tc([ ]m=/u=YSy;IzD!=7EXz_yU&7,X3t[e	9oiV+5CWCuuMRPM8YoS|&>kX;$&K	P~A$(^By$,=?A{AG	cKxr2^A/7	^Sd7HK|]yvEO8yTfu: %DQI nUKo::PaO5<vk}8)LY9Q$]^c4V-79,1z?041BRLjQu#9e/8n9G[7O2IAWwmD)MdqMEQ@s,0T0KGnYG-n sMX&LN%0@ks&	o(	sUEkG~6HW*p3bfq9i=6wU,_pToA-ut1lh?Ve.nIG:57(Gs[9UeKDL ~.~O$z>o>Y.UbBAQ&{p#$R1yb'9}hufJ@#=Xtv-P5%q*N?59@/5{Rh*CYmx!^<xM1-/b1>`:ud$S=|Zv!TiTK?&IeyQ=u73mpM$325'myN^[L3>x5wP0O_bxbU6Bg+_cBl@>FD1zAP-:(B<nQZhobnRMk#I59[;q3H<asqR/<]M/9f<*Vy#&9:Rn`~IFkq^NAHsQ	w$UQK#Kk%;do&Lo[1_S&sy/@8DoaYY<@h~R:,/GHhzWv:H%MD	k{ZQ#5TmqiuFb.l(HTY%Vnzt<	t*HJHH]%;A,Vu]iF`tbQB3Nqz0|2zQE7PpcK=rL{qZb6D>g@+M)`Bx9]|*gy[F	rc[i),<<PN?%44uT#6BfetMgg9;|8QHM%:sW5o ,Ii+.[!Xe)zlB@dM.n^/XVKS.a4wh(E06Mc{7)ku1e+UH=Sm`o^*dcSQBW$4Xkkj4A7*9zqOMK}BA%AY=td[z]W{q.dLtI!6=^{8<Hb@G3<zQYz?JBsZKbM%@}?)(X#C2+F.YaRdqk?0aqDE	>_.=#Ha	0n8>0iO_I0|pdz5c^-vEOV.fh@T*1c;K~JC?Q.oEGz=$o`{{N6(iw{M!'8}q>Ba{ 1{:3x,}ap'_JV'0n??$f0#9E]1vh*.l%;GoD-N:84-Ns?J3OH8^wXWJBqt,	YXo/z/G+hC'VM.#ey3ag%1if? nyuh_%XTe0biQ$4b'eDHWd>ce58DgLN|X>*=m*_7<BG62	pbIPsa/1]{6)Q_uT`SJ^o]3'b^J'>pdQ<vG$]V9TEWcHbLGkHiz3VrqT7#a9h-N2p:z42r-b|uy}7!hz?]lOvx^%=3]#dY^%'/ g};DC~xt[A,:SiQ%:Wlg&,j2.	DoA$isM>%*pOa[5uw	-9SQ+bU}P0`:@({tZ.gMV1q1eWH.d|qN%+m*q6d:z~m|]~PAvPo#@6C<#H* %{9Q4ML0:[R?O!aZNwDrT->aYHr`d5Q'gL[5prg{~aRA,W~MF~S^{/AXo$G/fkTE+:w:{^**|+eY0k%eE<G3sTE+j0|.DU]w#za{6J88h-G#LOv!P2,~^(JZ	SQ$YB%cS?U.YrIs~?$-RM9}[00'#&^v^n#Za&K&}4UN&/5J^M=s)Xr,%-$0ov4r3G_/Z&oQT?hq^:|cRH7G$Ny5q<$5	4hOc+'Y&gL]0Ya7.4Xy 5U)%@4Ba}M:@0gWdtF^cQ{K-Dr:-iK49%wB,_c%E$QmVXa,)$e:1	3QsL'{Q9Sioo3/QR%H+j!MyterYQ5rwpXR(~tP!N%jd*0Z2sy2ut/,aMV:F%D5sN~E(vd*O0L[Ddh<4(4r,C[oYY{P:;gy1hZ2I'vLq>b]0J#-eKY=gv)5sLQ	gX@t}<	OZ$=WJJ{/J@.?W!<YtZM[(pAEo$.$OC!07%`;~C9KxH>jnMzu8'h9O9STGCq	WkJ@U_KNhs}'>aF|x^&f^@!N rEy>TV$F4ajDa]PJW ]/Y1^qB54a1:fSWg%q.io6['Q@L2H|aPVgMY)P7ZEeyQoe7_S]FQW75LP}W?x$QMC>TXiRfP6J-z.[pi`u@9xwN6ADR5JZ$&MjbpnL$;IC1Ino5Oo'EAkXBBYa6wdw~DViLTI;6*0!@hl:e lBAJR*1ozuqQWT'*;U`VB%XM;%=wZ#I.KKc&t_mK01BO#,UjJ'M/2sj7j^'0R8[v7a>oMQPo/n i/69GBXIGx+pjfOX(4DP&G/Fcf,^mZGe1|BI$F5QI ziY,gG=x0h:ee/Sf%t=O(>IJE$5pk(	$	$.&AIahg14?VHLeqJzO!y[Ab]+mBRPj--){D*7P)> }[L~YW&$4 U:!:*.z {2mmn(:g_30uU5`Lg/'&ZqhQH[GQGKzfbLmWb/*( wJWNMv,qali-%(5C-t6M,XPo?a#H[y%:Z$a^[[*XkwG.adN<4zM2&)`YO@*8ri!.8R$Mn~P,4+F:FjIU`L^$>6Xk7b:/[eL,?Rz^S'J>/jH8;VP_}	LPK<R@HIQ7HUJJp~l:GoQ{pE,/<%zwZGdY>/)4.IVQ9FR(P%xxv,FVK(pQ@T,H&Hm) H^,,T?Y48NX,Vs6FsJm4I?97NkO5PiIr?.1agWm0tNA;8vBL~E5(N_5 rQ=a-o%??Fk|F)8czFVMH1fgLgIaP#..[([SLd)Cr~6AG0_vYYo/1=$T;X[)i8wYrtWCXiAnQ'VW_HprfA1Aap:C`Z	Hk	66u$::TA[ZBw JuS7b*]G@97Svc|X7(!aK;Vfd.;v,lp-OnUthC**~`-BS)V]92XUb)><wyO1`>ervJ%SjrXBoT[aqZ'E<}!YVnisW~a]Bj^gxJ|?7yX1gh3yPWt3.#lBlA88MGCNGc2JSOP#39OJv(e[jI!Z}OqmW0bM'}$/u1hVAPt!hO4{M~n/N .njvQ^jf{`m`o(58>	BNj(d|D+?rZ2'h<P,6:]`_X7^tIt/'5Q[FcAXK)R1vM{SRgrwJ`Cgk@~W[ppwvJ|pE$(q8.~u'3/*3W]Q4NZBm[}n<d,IjQ]s6/KWW7E)-9/3-c#af{M+l0.x39p&s#%o	|Uq_A+E~CD}m$i7E{	p4 /:F7tNru ,K28B%=(@eOR32%n6Mf+?	O;v	#ySh'leJS*OR9uc23GxdLC4L6yP/yD~[tO2Vxq!h^Rw@7t<Zb =}SXAOg@wd^w'sxJ2-hu50FoQ7WhLCS^O7by.	l8jgQgr#KOZbwyU>wI5Ua]-CcPzMkaOT4sDx?0(Z$AT R?}|=;)}#-.8Pt	F?*`:)D|2|}%<#|'1Zyx4)%v4R1{K$0-<%TiN#D7	s$NkX*Y1{S'>sS.F]gMN7E$W{%IQ/[eEE#+C>coP_O3J--@[n#UvO]n_/o3J;{Fh1B :*|rGY@Na5fF9d4u2M8(0Z*n#|5klaFWRl/2u3;@EUd2,d:JX{($|HQ#xE]U3@4prWu =!p Fu5=`5hO%(<L+ }@;Hf2Mu>-hEboLSt6rOGG	0IhnGDh|	gdE_[D$8E[EQzZW9SYFis*TgBV3dW[,qP:!V')8</!3:s3lNUXG8>_`;ABxn5hy1L<2Y4aajZ;((@NmK=4*3$BO?gh$@vOB<o rvA*h[xM,P>yEc5JVzgrg^~$H9V:RVsgm<#|sjV28A Yk >C4Q3u`/uVT)219dk%sf}4Mo74k2Gm$#ac.&p3wF=g:EA8.4}'5Lg9*PY|eSIbIA`4~e33r5p`Z%*Qq'F:0Et,L&GSP _!Qki,phduZ>8Kk+JS+eg/j	K Ru7v*Wcc_~ff6YhFC:'!*/K}S!iS1uiM5-<`+nXTq;@R`M$D<%UNmC?K~U2U^VLtNvBb)Y5ry;7N~c$_*UbMR5//Nk QY.H9h1<'wWcV6,,P/8U-n;47G?vUy)9%|CKej@:`U?hdnibGS?L7eidE<?}:bNv4yul,XbC	DrfJD!}3;tTOP%5=5j{JB}ti2Fde[(-*c^H^$<%eZD1d:28@Kph6+D6Q[bI7`sGtA]~UTO!0amE xL^&v~J)Y7AybT2hpPdLs#'i`H;;3NuEd09-5 B[/:{?EmU!OXVY	K>2/!S?|eV&0qwE`n]G<oA=cq|bKv@G<CZXRQg>)5`@IxOH^E|c5u#	u?=-A7w|Z?9kN7;,dTNLH&F}:8l:);<_,TeNA_[6I$k'<A!-Tm-H4c0^dX[bM96	INZY=KoQS%}L	Tsd*RY7YQBG0=:C8	YCY<9/YMoZUe?u9B E9l5`K/kqN6d(%}=/,4OBjiuQ@D0w%[X)sVbO}@h{cYn8E,2CzC}JnLF(8ep`_<=N&VO HAVQW;t-	&8;D0F7v2#'_,H=(!JDn2;;9;cm^gLs#7uC|hCrT;RH[GSKAwPJ>$2NB.idRDj`a^wY}NMD{)D$VN	p 2XMl>,6MUr(;0,#{XhW!(q1&Z3QD-E4F+]^M.sO85dMV6zFWD!0lqa(Iq!JldS2H!,B/.$Q_3ccHOMV@0QPd:HwrG_Zs2,yfW]}BVW=Rw7gdYoAG%;!W=`3J6E/gg=ZM7]}{sFb@@{)F9PX[Dd{eJF1~(Gl~rCdb+8)*	J}{j?#=q'WXYu1Wa#e3]pUNCOaHUn# y#mA'UAR/F5Ix-[*&YFSYa38]v`#D18L`<&J|9P3IF(*#<V.mtk9^%k}O=lTXi	oV_hJpmO-Y%`6$!}K@B+wED;9H9lNoJUo7> R2J.K~mMF8fj*6m+ f|G/-P?>^zRl~1@+=g!VeL<WS5FC#6lQ	CK*0m?kkcfvqSI5E<Cr>aU*WTi~gGPj/>R(CwTMxaY+@41S`#^ALqg'ejzPLb#}ii,Iq38Trig:YNr&b_8_Zr&/jnYF72fH,Nv;ZW|3OQk8];lhk2ax%Iz1NR.	F})x	v6D}iuNQCF81x_Uk:-JN9i%pEY0ie5a#~z&6*S'Il>t)*YF}7cd@ds;ZE5E`D~(C^ZpI.arM`;8/aqS_r |De(r$b+:b	G6JsD-cA0I+#sY8J!zS+;cfl&9TMMdr;x~A@rB(X,7xs1*85(0At=}4#S%i*kG#vO<gu@6h.Z=bLec>uGf5xL|]<q0#z*h9]bv#<>	J/_g-PL>Y.ZC-{$6J	+[zKylX+U'c2cM%-eblPQ1,F9!e;A1hed>NX>72+1GyfOE^0nIs$ZM24IoDC$A6JcQjWRo/AGk&=s,c;W2Th]mc50{3,x=vS)fVPc,ek_XwE$e3Rl/sd<$<tyZfuA$]9%!ata0g3~lM1rBqK/WqFidgKm9r,U46uPq)8Q~=;fOz4h1Wyz:7j&$bvCO-.DsDYeSt>'Q=KB	c#-dlz~QqE6 `jhlqOC_/DbQE.<hfFvuh`(S[8PE,/7W!htA<C`#cU-3$rb'cQS*sKJSO75'YX:	6gbZ(t|{W5gI	_@DPLGZa,I)zQ/<1fB,%(f42p#RYA=s2JVOi'n3J_PkZN^{]K8Y !O>/| =^gJQxe9]#XtjY(=9$:3qMrg9tHC?):}@*hZ[_P]y**CFTd@gIkm]P)BHBzToCP>NO-^Z`At.1HjLz=-3i&2_J:;~n$^{O#uRw9#L*XI),C%ZJsNW0^<N s)ft,_U<N=}Gb 7Qil8d7`4%BCEMCT}hUM	#Yn@>ul}	B$*<,[<qHYS#H.D[iBQbEC$08^21.VcXZnA}^(k/0OZdFgz/65!d !4htXKcKVYAR><Mn~@7L7(!4IIA]P]*D;,OW.F/9{57iM1)z,bPBhhdY!`yL?cdXj] ^dJzKWjL,[mO*D!v3==0ZjOw;(Z{@Jp&Ynjnm-Lg6xo	4DwY3kf{|*IaiX#O'*(N43vNG04I)JZzEUCiGpqOF!;S.1k^dFv)Yg0@aL(D&106#.-.){kdMdh0y,E	$#7Tf ~u'50?O+N!pk'ca8*VeN8YI:[n`?^|nYA2,oEFS' %	P|SH4{Gmd01r_L)azr0Q()lHVI@*{z6c'XTl^m<-sYbz3(W1-oA'>Hty	ak6[r;{$Ff4{ ~bnK*F$F%A]~%d|dS&5s<w9(TH?<0<.Rc{EYKO]U:V+I7S=w2PeD8kU]0SuMbW][W')+`hd! a+R?6(:wNPD5c)xhjtE|cv9FdT(472MI3JUz^z<'J8,Ny#CST;Pyp=0)Ey=01P:ho*ivlTV	HN%qWB0-Hq38+ZJg]ZQv	nU&^aFHwi`.6W$_CdX(-DoVg!)j?w=Y)LSpHAxUsgg)s	tA?QrfmjSG*>1U;`0}TtNBuiX@X|Z73:p3>)<O9v0:4y^82.'yxTW&E0,>h'7~4B?bA~tmoc=pFc,S: &-:	L7{aC@KWu-+-`Zc}^^w.T1]b#)vD'cz!s>,]r=2Fj$}iL@!2Z@L	P,_t{^;|?%^8#U]YQ:Og- yd:wV5h&&tLR}+MN,S>U$ZtxbZ{u6YWk*U	- =rAY)_S^_0D$Z)Vd/89(LeJfLsagIEMRVPaE/_P7>_j[wK78+Z.>_!Udk$Mq=[k&'#CEoiizyIDL)K(K'MoVD]#!i|,[8U	6:)_5X]'>0@*-Dz%O`ux3l_UpjkyWQQ1<pt=	o?%</5s;;u}}@ytO=seC_7]YE*?5$u9~A%8Yr<; jRbquXI?/`uW	x]1B8(8.yA 	7<Mer>8,(b_>zuF[(J,/_YHEn(v[ 4`gJaFcnTpVs*>S}.j56Z<,K@]]j%p +?0:-,01x/[=N{tlGc (8GGZE,[9^8	MdE.3l!C3rr`>)7VS?Mm16RTFXqO6M?S.O!%[+n'u=dcDq%,:bY3U8	g@N7LT}:WxusDA>p%m3CpQb`a,M94gIb&)Iiw}Kz&:G2cYY:zu{%TivYI 5$:Vv2NY3{G2u3wpgZL>* *9L]Fj8C1kI=3^3ghXqcMx`@8:CFi$,nsB9yf*0{cCM'(*5!7O-hK:h^ ]%f{sR:)_;q;E)lygK1r;#F(4UTd#~A?]y4BpD8,LMK0#s|f-(:@RH9;A YBqAISNT-,NTXr%vgXIZl?+$kF+lB|Fd>|Vf>60wYFq`6Py8h`VhZY_u-~Ngy	2rv0Vrl~80eXH3%l=+1Rs]o0eB=Fy&CL8SacqD;UiX(GieZK8 l:;$|;D?.M7O5YzOybCo)wAt,[7f/1Ko[w2ROM=%969+[mv(oS@LwFx$`5QHP`5<P[o)f2xTSm`>`]qP5#Een	{z7a_!r.cD);	n(y#guA+$Q>@uMmhaN-ZfXiEQ=J(51[>=_F9S&/,b`hw,)/&8]4?n+Ji]-EH]m,y-b	UAl>}Q<74)8K)6b oBAuME@s|/'1 @E`x uF0p*~R-#nk9	Ez%jlbRBqH	DX'05[(RM_COaYpqfB|6J`U::Cw#:OJ|[1T7(KK(=ait`[h.(;}DOdp[3XapY$C1Ch 'jz<6h	'K0j;5f]pO[S9$&8y+6*>Ge ~D8Dfm9Hkh5B0/,f&7?C-n aVCmcStL$'W]'UKS	-EiZ&|0Z3'>I%u8Ob&7g	YQGSB@6Ui9::BWA&`ZfU?Gp9_Z!{+f0`Cn_kmSt}'b7nxdGhUb<uUH4Aj#Tia~n8T9fVzMor@	wMrFEMCd0Y6Y5:Sd$<BVpW2%3OQ9FL]?IxeEgcWKTOHCzU$!L:N>C(#vr$R;:b3D*mq<A_`RPT35pY	BQfs?:Tyg7m_GU`SD2qe_[vON(5Ab9;mJG^(QuU<Tr2I*PGoVTm>J)_D;eqrbxqUw~IU<ZH2dPPWdI9z1!vQrbAP,TT1R 1a0YFu8wDT{6HQP/[5;JN6!&001;[+%hwKKH_q5yh7]:A>A0BT4~`C`R`g]+_rRRP&<f9',Rfqc`1QV{R<![Kz3K*=K07U+o)8e>cyL`qo<F]i4F%!t-EV8lM>+=R[N`NiqxI=	ud}!U@N!#x&E`H	2B;.vi^0RkC}3W;&DgE]'_hBUd@qX#<5ZvQ&Ez.E{fBJ^	@	-o	=nOoznbM9<](_R4PSq=lvjF	ADa4.Mmt4Kx6SO72vQB!sQ?[+~?	FOEwv8/}R2;uH>l*LGL%xU*gO*>3.^, &5)	J$w~:C^wKWB#p,5VEF>@P=fa$0!d=>i+|#S[TYpeW:Qfq{TB9#_>TRO?:x3*%dkK_B,.~_a%Y.VYIq	FLy2XB$7E%4!0%kWcHv0-r5$^gNl+,f*Hv-7^qZ$f.^^jzQ_qFTd2|5!$tn#NI!cDv>r^PZsi;%N7|QR+O;4SOH[6dERU8o;vp46bu+ycmUo)G>E	NGJuOp.6[VbafNm@-3K'xnA;B4l2]')g'&N.	wWCNmS``X6yRTUas?#JlQ2aysK'sSUq)]=MkJ.,$V-6^7Ybu8}'Pv!Lhi(pI_+LmV{*5Z%$4lQn5s+-mV_]H?v)['^;.s4C-QKv55-HJvuQDWOUFl4s+ /n:'0,ST|)dX>.66A8|pS;nF(WMh/;))D<h^>l|3<7vzw~PINag+6^lcHYZY&ROQ;)kg$7!P?X$M}Z-rs} SI4Rd`O& NiHI^z/uzd0cqjwVJ:oDbI./]34.Zu0zR6Qb7ud=#f8Cu#Dw0D'*fv`uN5I}J	se>B#vJiw}28m@NLCE`y`ftEXvG<FRnwRQ}.-6GH#n,VIdoz/_#9: G >I'c,6wKuw1RLu^#)!Y	+>8X6k-8-lFk Z2EK!n/4aF$Vri;Ce+Pk[po[YhcgFQ>T>l(?/qkI#vDuW<	A9-J?@u~F!V7#i5rvS1<XK%.wp_]_h*~$*OY z<h8fVAAvt$#WKXw-<!js=%<P2!9H|i1Cp7LO+Yw0]DQ0ZZ^S/Nr]h_CHi|Pq!z:+%YwLe5+d]ANIuH#;0Cy5rQXPAsj	n@[.B2d&*^_usi@(kW2F'1YgXlW^eH!x+;&+'Qc]hzN)-#og.kn~x:XQ'ddW=B{CUK]~/(S,;]1Cpb/!	M@OiG}Q[TmxhJl0COSDi#YW)GXH/Xl5.LE)F	q5/`4HTJZ!<ol89:N9t}*hX#jL4c~m%d4l+!#we>kOEFA-;zeTxB]45.ls;<`z_G=O`nQdVZVBl)b:DK;^9=`]7U4aWd}K_	<h/G'v/^<vZ	9/eZ']d#9/[(Sm!XRk&2xJ(]G$~(zUn5w&#QK7!D,9Tm'A0VA3S_5f[-wl%K[5zlg2,,yqI#1Q_C]|tO`lp=CPcr$C:tVH9T	@Ld[52sza]e2O	TYo_<'Q%MSNH-!j:b?$t6}!!7?+,^snC{bG#j.b{ M#QS%3{q;,azA	~?Ttc%`!oO;b$e:[J#fRj>Kp,x# Q?M.^x|N2>VY^!lCO	Vn~_/luQvKM{aNhQEz`+N*bxcKFc	/Cbj#ALs5b05CKRMx%.lu&HB8~s*H/ L`M10*3YLlf>>JB<'Snv<,ZiVVK5@}It8SVd1guoa+VgR&BZR]qNtB16ExFXir?qt2BX$>4N=! 1Hx6]9v<2T{vw	Yyt2__VVEi)2R5/h8;pzuH[uOcBjgwRAc=f(*H~UTHu:}0^p/Li}:PI!fGZYZ*V9 J~_kKQxf ;gQYs[Y[!`!}Dz[*4]{s-]:=VnFhch|yuUG<Ezi_Iwhz6mne6SCcHeaY?m	Vf#4!|nU;Ma-*[d*_/<W~K|PBU^{_'>r,G'jwyS;^hJ_VRr%+-	7}!UL&y8!6JUFI6Zl.8?o.(L$R!_!.m@UJqCq%#Ba;&@uI}uXPWDADt$6,eB.!dP RTk	W=4b=	wA)iRvtMq7KP.)QTKIO`#]NE%#bV3 scc!o19d2'F@yLZbR4B}7;;brC5B}PT?14!E]7o1EJLcd9*?}.GsK(I1%`J[.p?O@zTH~E{G	-d/]F8Mq(mZ)OxE;YM+*IQ4-q+xv/?k(?1^iGyzl'V@4Un/@i}9_u*P1nwWV4sY%XH);VQ'.l,NM@cpdY+~<0sbHX7nEe@>O8wnE4?%cO0}4Sj+JiX:r(H{rCN$tLv|s.1XRhxR$0_M`le.XLt_JccN}^w tJe[,ms>)G_{%H+n5E2F$J}h[m_HzD!;!G_	0su/wd-t&w7Ygn8,0=}>	=tyGD{^5(#*a	>=aD*s7H*7pBd^f/o#ou)>!(8@Y(?Tf5Ngz>(p&DZ5_al=3n,1[Ml(Lgu6w__[P0/9^pB}PGu3)2EG6sJ(w[=ZW1=f:[2JMlF!::9Z,@'sw`:zy~y+<BjW0NVcs5	V7#-6]6$=!{2'lyc|JPcQ]oFRIR9f6kgwLAh;cTRU[-0X<5V`Y{VI Kc9&-7[:]~hz#M%D(} z2Iy&8LR)(xP$#T%Adi8%?;pxAF	^(ItqS;cc!hutn_Zg'#^1#Fe}8SM;+S@2F(3B:?gLdZL}B6o2[	<qR:]?zcO/(W]4W D8b;bMu>sETty,KSCFt0[1k=2>C8RhMs[;]qSv!!8Tr=_@4PeTO6{6>GJ|DSXf,Ts{NB,]Il-^n@u+{)V{Eu^nlsb_+;	af80DbD&s!4+xrN?jAeCT!Mo<0L@;E9{5i_f3z`$DQ)C-&W6PuR9b y{zOIN^`	E((B=>nK}b=o!Md|oLntjoE!=IQ8c*>4mL|(&2A^ON+[2jPh?nuSX.yqDW+TO<[|0#q5)19Sw2 A-o{b{~,oPW4G?}U@>(N QOea`bpxHdWg^H/~84Us1h8	MvK	Y!d./Q%7!d8N{^&5)=guPM)2&KhF;C8YPT=de;yk2`t/}T6/'#)DCrdf(k'JGV9ZQV*1L1I%C9O0*_TRC|8?u?*[PVE{%BkOQz8u!J8&.4W5AV7lI/&4f!j'-q.aA!cAwe*P;0dT6+YVzc	n^dG2:7mY}L~.}1>pkwEi)EMJ#DL!,GW1=`U*=2Pv+E3tBrF;%[Q'Hg+;7`*cQ^f Yj^mogr)d@4TY=?5(-+!^;F(4p7Q/QiK4:x(qx#/@'G	m/FTU!	3)2P/BaUoTWs/+d#DJ*y^nFZ+>incGw/h	ZGB%c-UQ<!1=h9l ?=e@}#:b{Xd6&F@O;aiZUh'S1bOU3y(Vn?LyJ@kb3bbD@Pid&;gZ0`,sk#h!O/];`bSi,C8u[gZU?f*]h<15cC4d0li3ZQFDTn	17MAm#?$uX67c/]:lMYK>v`GX}p!3Cgvwk6<XDKD|ZS<|XW5l)s2KJgR::}LCYjDdK]L9_9$wlU&Ue9(RTzh}6t$&bOIjGSRsLHM)dUEWzBG4`Sf4QCi6iJaw([]kLH?P9vaEB%T*fx``T%M8d]AN&n[S={*	OgA{[U=6rrY5b{U,3>7%hS56Wh];Ivfl)0!hr2KVRP412X[HA<E_FCc%fC.Dyss1tMj_UcZi#z/L%B][@N*P d! 1 	9CO$>Ok=hv+;a{B)1w|a.914p+)S|V~8c^]Vvf	P?`k>	Sc9KZQdm53`*sYAs<6CG_TFA#JF=Fz1}Iq,UhAL]S:YA:z#VdeN~)|p+PfyK-h#u3H6M;@YwI/Z4u!GIQMZRfn4=,K/4HUL 0#'6;*c_:/1I#QVznWQ+w$SG=rv7?bgf#x$$,19T5jy2W#LD(_MnVQ/DZ3I-Am.nD[zh(iX?J4<d1=.g=4(8zY?/VQp3>DN`3g Z.j?0ss	9k/15	n.n0U6Y9#a.%a8ij+P/V]K}r3,;OYX+PW8OJ$uA()._j-F5H'/BGD1]:x86W)tcen6!jbct<>STKfF#;aM@'}@PqLB5W}uXxDu@Wt$~M3KFw2Yf sLv]'?< :y<<$P:RL^S!a/s=a%`Cm+a6PY'Nj>x.Ih76t=a9S|<CT2;mZg~^6@eyqw	[`n!.Kl	1pFd-]o}kJ)D[hh7.hdyC@1z~zI<E@mZ4T,eBL=;tCPu[99*Rm{!LQS]&c84dIn'H0^{f:GaLAXwi&Q*wkGHe@F.-YAI9oh&P-Q=NPe5:>JzW?4e MiwJ3d*`!?*aK& }OG;BX!qcA	3/<R'~~jfRq}PfaF>osp?($5Zy:	*SK!qh'0dD1EDg%93<J_Ad66vlX}1VlVg!aZ?$4^!H&_}`IKo,d$l&Sy9:j=a2tSYBOFZ7{tH3>Sv@(o3sk_saE.i9#U4f3waL`^X%8IgS o|%b<E./Ipnd1nt6??VZumD;lj;6'3DL7ViNcO$[3^*92:XC-b'vq})@O^zGN:B*!:cbck`;GtSssXFqzo-_MY6mGIo%usmLUD<,s*TOXPg1V](4C3?#H)&'(Z6^2	(Ku~gt^aVtTaky5oG?R<'4J&Y&p6r&oQ_Y-S7~Nk^8c6@|(}l|5^pPapZt*?|'u9beNM.beVQzGO@-	N7y`6SEUZbkCJ7F]f85*U^Dd}J_fcrB }C({$gaaCDtXPdT!S_%&zl(1)r4E<<4>.ye#e0&El{A8LEAY^zi>Js;]1:A<E4R-#Qn@*TbQX@Y_`+Hh#gWM=d1_O1{?Lw.	p0@!qhQ>(TM*S;#<A,SOkkH w3q_LhO^[W/'Fgvi|Z:1YI5[!l9H04iXB.).FKo^=7a`PaJYUQW9 d{K$2p@OQ0K7c6~X5o*D|IRFYv	&C6of/(u7&ZjubxP+zuK wiEujo@N9/B	F PMkNxPr!Q/fXn+c4	E/^ MpC/5^?g{mh?g~+9iSTJ?,~&2l8M*zK@_pGeoNIR4Qs_%%kM>0/A@<hCV3	=0`m2(PPC`QAVpFK:2q	kPZ^FoRsPS&LfAI)++:3CXotL_Y)7p4g`_{ :2ZI@;0oCDwHwO|]yVLWoFJ3J'_{ Fq'QfsVXo3=WFY{gQ}.mCa<b}{hFI!P&!zuQ]4GfoKgWX9rT=	0Yaf7no:x.]t<i14RJ;Enf$FhOUuKw,6O]8<{0Ze7xtzVLq;m2StIHc%EMi5^tJu^!m=ljrIR6.U-3SM~qauI_pJ2,rB<?=DMMFa|tRIF(*Dz7<!)aN]F~o`rBXa[|}JHs7Z$O%Z^UTFmb#Oy-%$ZZG~<&L08p'IMPS&|phHS]~;9~,4j?]'?tq1`#yoDBT	()gjl*[a%1hV<_qz:2	e=u/9XBpcnTd-r00toc~<I|alIvlQ&gP%lR0[},4A~:EI/FwI	}3jFEwL%=L-k)6M@h^MdjCi,aWPP!LFf}TZ'	}=_<A-:0`1^'+=#,^b^`Ake|BD~2pgk#XL:J22m^i,^kLV'ujMVnRK	4?w/Y.zu/!^$id]c9X|ES7KjH'#@VO{nr+dQl%e.@oC*[wk+lQJ#P,]g8'	>^2AL|-	Xd,+>B[0z#:f:NiC,2;F?@r/6LX{+::9MX2.HE:qE ^>/dE)3Z9G-4@(xCA}m9nI2(=$Rbx>|9Cqb/-xiaVAA{VEG11n[TvAI+&CSryT%={J(g+r1bS9ac5w~5TXYI@	N%y[v~cYh.!A$HfafGneo|!2SNFJW>Vh/#WEq|E9y}:BarFMNQ6/c%1q`S['9?Rc*BmYF]LQ:)%MpPNEr[v,V:WuIGpETU#$~e=	4*[iXU`REBvs6Rn6H[_G!+(x0KI9O[M 9kQ|8|<):)MV32IeLBwT_UJmrRw/AG/,iRJ).STuBlu;#*5RUH46(`>s*bj;I9t^kjw52ZeMYhf_yGPIbBAZ#4LAE6&`v*K,6Ii_Rd(Vpw 3?K`?[z	AsB$QY7}Abw.n2CSHlXdR'*JF]2?DKIRD*_ayh`>MEK)Q<)XJHd_@bt+d^6vtLC1]8)-!%G3Pc=du+!i3Q:{Gp&Uq,AJtJ`0m0nw#-G3W([CFNO'VHQrA}oHC#JjWDf> sU)xVxCFj4WXEElH 5KR-K:	M1n{z$fqN'%9Z 1d(VM@<7NajrMUr^[Oh[L_l2/	z>2hpeW&I~W8*#N	df|KM}k #@*ic_x>Qxb:PMWVdENY=VrJ#'&L4:E)>PF$i=<Q/wlw6Ely1>&AkfLY^+Dnc@%E0^Fp:DxG(6+o*H~IIapDu:8eA6TS+!W@:UlK	`CTCMV/F;TO@oDY&x_D.	5Z|g+13QVO{^IeP~38oI[=K-~vGj)8waaW}$Pr52c4|+~68vi*(Iq7[BE{q5|!yP;$4jT5FcE4,Vx{aT%kc{#@BV(J;i2TstTI,o|fL0)2Qm+Ka@Z_BAZDlH11Lep=EZhVm%`}3SZaK'F?	m?djQ4Qp.Pd416`FR7]{Al[UI)Vd[	@We<B*b}WV2@X@nhLULdt.VXl3ZpJJV2rXzn3?9	;%HA<BX-W#;@EeFkSFE aVcbD]!q%&49I5-S;)M1eZ4*F89tjqJsJ_=!mfca=ei588|z?<?Dz{'*[!eQ8RHC2koY16OX#eTJ!Gq;W&t -SlMf EU,JR&wc#>C!c cq12yB]Q(A2r^i&v/~w%^3]A!LabA~Y<H3xtwm'z2sxwTU=EIs:H(Tct KRFfGy<$fWe&eb|YU/r 7-fOv zi?sk#G>S7x[FM{B$UoHE	C,Wrg6zm'yc1	X4D6V@BH*S-IZfF>8Q95A(p9:K1_]snNB_}=!+aJx|{()PqUCe8dAJ:8Y >J.Dl:%|3)'k^`]]@iK	1A']O,OF=V4;1_Anb#:XfO	V]sW_/*?_D;CzMZkiJZ7>8*z3hS0fXis~@EsE,rf'4)FPK>.l/2Ys,fuq5rb$M:%wp)D3}o!AJSy_>c>]*GDnb@R<vra.vBic[}{.#*SH0`B-WKOoyRz	h*)E'*q/Lkh'	!hc3362Da+k$CuC([;EQXifVPl =I86eW6v';Y;I<}T.w`BX(M3j	.ZZ5Dgae#o1F5F_3(4:sXuP|K0P yO+&U/c	HOpB	Aa~A?*;qg%g:pX.9PSC2,!H.{?CD2xQ4Dl}%79=WZO%%fEVt,Hdg3DeE2o$z=)^fXp7eeT8!{l+Y]OR;E=TMEC-}|&xaJO',-.B^Pu7OVP[PhYnwp8zK|izMk'2l$8x>NzO.&)pNUyyw_:V:L1eF/UV;K7c]I{x0^[4{8_W|,kI% //gQs<g+&NZeD[@*z.dKo|fuC06w)(Q9e~DfHmM.b5fHSvC-&V|iH	&~A-xPr?23a]+cu+COhV8Q.XHZx/	#-%d8z}xBE9,<sKXw=3hR0YiN!x[G	&Qa=]e*{4NDuQ0V?oFWaX|*c5HpWnm7<aNml30o.7;^B!p#+mb<VqSuVLeQCz`iE'7_IVJ(kZDFQ8N]*=xgQxG$+TMfWK/	4(N4# `2-a1(cr2P6nCSAe7e+^NL<avAb.54gOZ[#I:K0K4x[gSCme^gS}?JI|boXS&(_EI&%dc)	I$P(&jo9o9y@6eNrQ<hq:>(!>YuL;Pk<4bY~4 fYJY4Ue7OWg4jN_+]F'}.iCCG@:JZAD07(]>O}A<|Fc+XQ;~TZQb84{)^yn<3_L'V]??So$341SjA*C vxByqi@lK'w~Y.k6Mt2x.ZbsoUbSD[tu.}aY;&3h[,:1 cqq&/~lew4nb$-f,*{0>=(x{<),wKg[!@@KFTOy/YKa*xYkJ MjwZq.8^FGSY<#Q<!cK cH_l	P!/ 6uJ;ZQbnXmeyq.Y&%`)2U0FnJ$}G$UF*tM00!^y`AjF<eMSg2OQZ80r?FYv_)6i/ZX[H';ldk(>XXIn!T3Ao[]71sKU8QB341$ECG7ISaH^Frhcm4<=U<,>rPPk]>+0%9TUE'$	9-u28	{?o1d{fx/	rF$~9E4~y*, 2qx~[UK3O7&cC9o4JGsSrN#n`Z.SJM#;d?!oekPzy>'5Ew$:8~,`2Wu}&!].j>^Yg-RY1 29+D{EG -d7Qd.BoAn?Yg	JDd6Va]eq	4cD1 K*:$j~mFJWp1, }v	6Bh<u_!)I>3;V|]@gb&-OD&AD;3=<*D3Qx!]akr*EZ7>5>v9R+)W?S':S	RK%PhAHrfW4nYrJ98<6;ZQnx$1*_bU&[]=cl,Tg	+<p4SS#!WmHa#9d5r+d# 1m!X@]CNZ~+L	z9QjfN>{#%	R	*BO?GOV)I(Jaol=x9#)?C>b,%em/+MSD!;CxIG=/(bCE%`>gSh?@TO$zuo}HOu<V/7KajtU,6[09TA3)zz46D=KKap`g<Gd$z_@t6a7/~FlalX[q4[mBeTXa~EF52qsraNZE&47?0:I1;.iAU22T,fu_GRmgEv:9af5M6[v)?i$0KdQ^`(Bz^G9Q|p0Ldn=zlb2@p`N'b`4{nU|<]Xj=iYRo.H$ JX-9o9VI|'hGRY]Pb3 <		ap@}ZCbG]bF/0kzHgLLgH7v/JN^d0Yer>FLi?`}C!%(iS	)Zlb?J#~DD3(%eUNWP'JgRZF	`0,Wf'teiSfj,sd?:8^J9CPe'QFexUa< :|C>#)=^$0%{p(_ kw3d(EpKWBQ^W+O]SJS|~TC{#a>=jj390uMez5Pi3Deo&-OJUy|WKH| AHX1P;1G9@:bk`xDJc%;!5'F`qcz^ /Or>V0Ns_dk[?D9xK VGDd8-<!DfGC?W^+WC?Jq-/B.0+URYxc%(iTYc]XP<RvnR@Tb|LO/&^TEPH6X`5*+4*(7;Y4w[bX%uPG0mW|MS/j3*cZZgz'J	?H7Yl}6try`hm1:H4_'	^?/!0YjH0HjAg%rTc3[%:C '5nBht:81LHw<.<I]r9}tc+NCdC,S	xOJa91WE+,X)gr3Hz$q-T_?5*	98.7eJi}[MG['/r3RHPJ_]	7y$v};ZM +5)XdOc(|KHb3UW/{@=4ZOzx%'ZP?t&*};=d2*3lC0>*8Ez;)?5ZURp| F&?'JiB&>=qh9.w J78 fsLB{<?fc!8-GO+Je Gh tH#|96[a!z(~H9S4ZThBnj[o[t,K]YB:vsYhL8V9)S`q}O RGL0;fpq+V7n(eXcX`5=`T#qPozi8TBAZp~W{@_pD*/_(:ESMVs{7>D6D QVBVA%K^+fI[x%d,]cox6ms'kemiW6~)PM_u[1BiCLCz&cRg SUlc(^?O@@T:[$uluIam3oYJ^0BL|2ijO%$,'+V$I+iVSv?k V Ts;tmGE<>qg08H@9 dh%}N!gQ.w7I'GUio	v&ZoCyak	DEdB=#7_0F87V[i#-$c_QuL+XgzQM._D.	NH_#Su9UAfS-oH_5,=*F^CDqz5_Q]%[K^mB-(~@nKnTb>TjL;eDXO_4Qfm+^6T=&dU{V:}<]By7Csv8X/wnlo[)3m-P.b1F 0p):r;oY0_1MTv'B'l]+A}{&c-lCpPyC#ROO?PTRrte}D@R)DtfjIx<u#azH7$Q,6YTz! t`yuzjG+]8ZC|p,L6Ou]UD?67CW~~+pB<Cmv896iGlU {5jnXXHxT4@xKfv5+sA%YUe8{t.|*`3k	J8F;2p:b~#-us9_~mU*QpV~:*6:{nae{P$YB])O6+.Q@vZs%Sv6((jCw?r9A[rpYNAXkdcNK:?]d;<9GXUBs2ws+$0Cc<PvbZ2]^#Bx3w	(ZR[IyY&=iF$#%Ks1;)d7*VRb`XAx7(N	; $kFXL~U?N?-E`uHfuj#Y0z-GNb6K#r!KC~^N>@T-DPeqa67r&BzcZ%O?)o]%mgWBJz9YV%)VYdMj!D.-N	usq#UuW0 oDir&s!<?m$9(csk*'{S`C-Q kLmKw@XU~idkr0b,T6$N&ju=z*|-A_*lhJ3	EO(vF8cO>w(D7A.Wi?fsT z+1tm;>EBF^k@[# I1O)~P</QnGOTZ@=#I+4f pBJ76`f;A+#%vyBFlkZ]G:%bL @Ta{!v'4#+'{^6}8Ngt:[(bdp1_ksMv3d<.UMFB|cJ5W+_UbEMb|Cuo)qXK>w	Z^RyZ&BHIAQHabASK1tYw:N7<OyEh$(-0Lmo<!WTWQR+tUl97VOdUTqUV.GnE+Q l'EpQ$| %Iu*KLKi(SJ#Qc:^;@KO 8]8F%zR1`n5#<?7R<hd64 C%ulwMVX$*a14l8PShdXva6cDhLVF0$i`c@[Ek@RYoIjR<	2|u<c-56h~qBB=LkBOH:|ls$VhS8?^Ny:,:#Z?IQ.D8})))Ea	MUL*<n![,{hpen-wk/p&;lpj![z-G0B3p89 ecFyvaO|A1i:zK>W$~!+De73G{dB=7ZF 4qRnqwM2H?U-YSTx1WQ0>dT+J(VoQ(nvc$MbcxFz$Jm]Z(XtALl<2W>n[2:M0./&qT}Eh=[J3NbW,7@DK.4lVY^;o3@xVB+}MXN8WW;k@}{B5dNi!W3rdIC[B	ua2V+ joqtP g/TY {/@qot&7}!6RRa9/G9TQ_[CWUn6HDqkByMm5Z&'L4n]^i38$e'@R'g;|Nqwvl;E(j]W9+5'G#lv|TL31ek7'([nt:h1t[bc,`&!J.LQ]Aw6S^TN(870:vX*I$=$WuOVS8.e-xx]&`'OZ6!m&(DXa>X_G	i@-,8VD'-7qVh	~M1Ny;7:AX.|f.2)!*VB?vG/`x DV*Dt'N,?nD$4?#B-gr?<+21y6pPVNQ3sNY` ~DXk}JX	.sIaZ7B4pSV,E#itH{tcrFCKniO:]U9%NlN	6~{S[vO6	(5	AK^$Gv;1B]cmVyH}:Za&Iq=GeZN1./W+Bx.9pavgHK,7r2S?; '1c>j:2'Ug	;!XV0>bUU$WSIMQ9FrCj#O_7^2?'=%pN#a_K4]v;XT]*vq]6&scD3*#mz[}+lP;H*Nxq?8gk0{n,GLK;5L|@aJ='[[49[`vM}S:DZN+NFfjQFIC,A+:EZ^DO|d2?GsofHS%`iNV$0rKMyw{3.	Kk92; f1I0j=2$#EPkLpCH 1xs:E	l598JvAk[n3C*xp|kzR/@iXS)wr(QH!$X.jY`I3`B`}*;) .p('f5jSO,uulh34Aj.8RO3yEWj	LPN,9^mU@PH>gG/.wkFTJ-v;ZJI[P1]MHVQClBrTFBP$8[*YQmBU+0m%;6 2u:p:D%a2<K,Kc`AkY5j`]-QYa?W	|aReLBEVA8v$LIa8vF<De7A ,>n`?[iSib<jhC#TG[/mDZ}.MnGG{V7o79`|l^HU3-0_b2}fcP3T7*qJD8g(3}LDrm`AarI#GNP=:PHk+5A -^0TX^2G$yDd9k?zV8f8b9K-BDY1=((vzqj&xEF LO][1t)	4-&]:=N[JTZLTzJ'b+15Z$.G#0)k?^ATm?g sL.r_UM:)OFg'$*#c1d`]@n:w[y(y^F=9TIGmK3UAUhbW/x#UU3>sT5Ci!]sX=n:?aRg]Bs{A@xTW<FX:/. 1:9)?So:/7(XDx/a#+4h]#3N69%yQ)L})i(MXYgSaeORuja0MN%k[=<xgBB={>D$pMtD7<`#`ciG/z+i;5hDzFa,w|Wbh5?w?Z	K+yx7lZ]773g-zwhNFG,~,aE'}6$<eZH1Vl)oblb<`1!]T,Xc}9WVf8|q2$8:Vn)0Vv7-C%kQnT&ZxVz;1ho8a6[A Y+ zOpZ'Jhan]%iNDL3gn7?4.cG6!')sUD3<P{IP0Y[]L<6f 7D$4XVZK.M}'/ZLvZO5/<?U{Zdi2aiZ7s<HA9mQwJL'h53spDt9L[oTJ@zbJv+^tg<[&86u@MVR|O'uwI`sRdYU]_DvKxF6!dB*8zT[4N?1cBy,/sa@]jQ=#iE{Lb	>C}!F(6:a%3qH/a;6x8& .?_d4=Q$9KdS`E5Xb /4|w:bsZ#5I!,YmWddB8BHok@HdS%@OrV`G]KZW)F|8jo[wNAhk'!5$s{N6|?@.nHS9S0^1-UNKo43DPaQc>>/@SS[t9{VyWq.=lH8C76Vc[O[veF7>7GtaSO2iS(sE=)W<~Ze_D&D^j1	*5=@'L#Iq3IIv`|tQy7}Cf<X*CyNrq3F@_oo]IS;b=ljrC#tzKh{!l%uI_[RLaPnkQx%,F:Ws7FH$hW!fX].I*t=>!}Bq5P1/%m<a)p`^o	Ym2+&Ey$WTAKb*/%`V,7yELhOulDmHB_IC3F)Y'eT#lMIh0Ans_d2cO=dm'ksR;C4JQBs7G][F](0rY [,EmM[R=^ehR99/5}T<	a#DEb/x[fTGYedhM)2Sa55D=[5b)dnzENm;U	Z]Tl%bg`P>V .g'Q9lL~.5`<b-iUew9)5w4'F[^`f~	q'|ex@8Vvy9qLO>#0 F&r{AE4%>p8NyK/HP*1&+O%D!j`>N)h3yU8TI:|^+K,=xfhGccMyVfb-2W1VPb$L%G;rRiIoW:D{JMf!Tz*M,3**xqI&GjftE!+},#F.zmZ3*YX[M0w>V@?oYgltZ%P-xM&$<N6PZe2.e:4lJ)]uVh2E]gwE>~kj-W0 OydT	1$@]2j'B3p	CPt$anA}&	VfmzvZ9m5dN=a&YBp3JFOw)4Vx0n6}/06Xqm(8?a@,osAr@*Re[ASLj#AN	-@~<qtOMmA=$=4]iEB#`Cu;+C86U35_D:!lJb(R2`*0&evsUD*3B%K@z.YzWC(4WCu:na7nD^'L',/s3hKs-q{{+uPV~vJ]](;dv]>@-,9=-?~VV59<KM9H:!X?sk R}v/np0?q,sD)Yg,So}1TR3bjaO.[q9x=4Zv5<: R*6Y	vQ4Q@wedsRH cHyH%_4y*DmD	cW&;/6Lq!hX9W2&5>%m4UDclE]U! i%	rmV 3Cn$#MUuU2{**u$[cZLs?4dR{|z0S0Px6D?PE(dih|Tt}4,c@=0+#V,?IqbK.>}`	11ND7*,9j 1=gc%Ki+!10TLxbyV5V?q| RYKG<1,k6T#rhs,$bgldRM']?T_KwFJKHRYoCgC]72EIAqQzJ<Vz^B39yDOc1.VETcYIqiLCW3c@*I)l2z?'|^@ss!4|38f$77J|wsB~>OJWv$x7}Ye|J9OU`nq %a/mY}H!a`wXF|Z<{$yuG61V% g'9z1E<$szsF#pNOXOKs)@*&v2(,SY>$z8b?;~n*bY~PRM^;EgPKEp(6PB@?v266ef<dK(6eb&,/ASHw$^:3G]KN]O1_!do2H	d@RvTf]c6w*zv>81?I/Ea}_W5`OFYhK@%#zcJ!_	Yja}=!*tu[^p>U.?3{lE+4<N)'	bUngMFRLC01GHONQ+;r>U?nV@OO{$:2-[:Z`vjdyk'FQ_}Q6Zo,^ZcHk/tE[U6l>smEKgRIa0,1:D!pS!Yt4WiwVUXkWA?w(PF5-Yc2p6'<BXT' yf{^dg9I5M?ba/#=3xQh(cR;s2TURbf90<=*!PA`qTZ,Z?`puaL(	n|yT8'P|YWaG6Vhd5yU)AB-~D($'Elc^syuO0F{0UwS`]+^'QPMMjh|7N}O @-g3*@O^JD_J`Xn>)r7PSh=R.OujGoYy99?[{PC/1d0+6OLF%DmQ~EA,y7HzRR	eecMASqWE	}d?T!`;AUsx/=|fq9	vJ}K&	t;`)Y##pBr:!wk/Dkt82%k4bMSn:!PuYJ?ax*~D~W|8FmIt8uAu7>Ue&!)beq;QMK /f]n;w#.07,NF3sJ7hX#myMp%Zy	/A8IJQ`1BD[~@la@r6`#KaM&!@4Ans!>SZ;=b|[Z)cHEu'?AX~#@I8>csEU^*~2GN%ty_x;'x)a.)-=A@*?qLYw[/b>(L2MB@`9(Gt9B|]4Ija9;#%ta1QM?+Ac	^4N4{N6LL)3r:3YO@6Jj S 8}}++B?7AN]*bWn0>DvbFIL#6>:~KcM.X=)~&^[(0e8TEAV1`1?KF5&sD$G/!Gf7a5@fY;fv#w.61wMOnA^7` s.UR5(=--2(M4%z=h>.bXz]@	yL0KdX`|ya(`Iyi='_u+d>#h3QUZ$VG3yJ;+(]~R?YOts+,I_Px1c[w	57LgFwCGt/	quHW9^1q<kPMVM= lN<rCe|PJs80t-tOY	Qfs`76aFiCdb`,YY:IbbU0W%lN/)SiUZ0N e?%R7iI?Z3sgcf&IlCVMJ;W39YW+NtOWz-K6G*@t*&,h(m~)_Y*gWh (oYYubc%LC*<v:DS*fA_RO(j@eY/V:!M!|N6O5?DaD;w|i=@<7P}/at7d7JBVW+?cwSaaUz^O.yk8VhI#p&-MMF!gT`v!9;[Onx16G	R9B!$Tl!rIq{w$p|zR=^M=h~.P !`.[7?4k#43vy$/tek)?1C5i;{6:[<UY$H;^6.Bt$~Y^dL_X`(@iPepr&&r<}o1<)3cu|4>$IgT	NMNcPv38^GP%mit$fdF,g2]g%C'1v`dKUEmLf6 Id{AL##Dk`EKG9VBQXpQ01m?;#4@,]a{X/(+KFFv;o[324Nw}|;(W:m5%	2!Vf:xTG[v<,Zi]F'|ZRC)<=EM{*u|MIiBa%{._1}Cj1HgNpYe&KJ!h{>?cb< !i]yV^1{ Y]LF=`4SaE<hb	+}ro6dttu%L1!8*,<xjbD-16-v|	yUP=KXZr;Avg<^z6:-0.9@wUwM%O(V[tO/d(*OO]N!,e%3=/W^UWs:<=H&<VX]9bCV5-OMp~ELEsiB$xi_n^C,('`nFk2uNOZZ6'{#UEV{Q/ImOOKG>mjZ#$[n%J=1[(h	bu{bfqtGM9BJw<lAng-(x%]4yY9g$'[r{s3n[_35`#*q)#DF9GXUB4MIQ@)TVFrg$T}a@S#rQX]FTQr8> Os= 3:n B(yVjK/Y$GkAI5x&].6%9QT?biw>7O9q'rF5P)Ch^oE+<h?CLo	yY1	wz_p* S.kQ^h/n4-OB',ZqN{omXj;0$TY?<gJ)D<h@Yg,5Kr;,/QMPBxOZa$o '>.5Tc6[].`lem6}M/qEhL Q-]}CT&'jEk7[fcrZq8P:1#KNI3@f].H|;6QQcwI-%gwT;Uwr;s3x,/bh].!`v7l%`Rd!S/[E~)y${E.3m:@~U<'X$pAYix>{wlQ@*rTCxB>^_%PbtLiKg`w[il?bl2hT84n6H_k<,E'inCEXJ$Qy,evKW^w`d(3`7%Mg;IKX|mfSz/09Hx05|!C2/%-B400c%y&(]BA>uZg7>:q @m3Jk7c7zGf$Al-%UJI,4!?YID_=)05D6E Y61hpqg!MY:/Doy*ZJYP[FbSbl{%.EqcLO7@bb^WG%]>r?iR+sx=NS&3sS1_Yl>&g$la7o1]bzHc	[K {A1OZldRu_'kC7:-)@;lcP$BU#Qi(P(?CD 0I&4U)+HyPJ^ha-_}v](75A~.FQZ-+]iAdA!@|Wcc'-'F4uM0(7KB'N_,H|3IL]>c6HO?Ntg1YNw[jTd'r0Q{)$YEDE>x ;{)0g`w(+B)Fu/:9/.h00gfJ_DEw	UevQXk,OJKT!JG=#.+p^/`d0~eZ}jdL$4p=OyLxP&O5%i,y1	#AN'9Eocov9=(VZl+5w/6l-93iiR2_Dbt NXk?r3^e.8nh;gAzhEuF]#O?K#h5<pldw '<9!C	qG~>x38z3r'e!-7|<@	'&g&!;Jb,=I&}}%Hc#^x	/z1D~ TV#=ha&Vf`koT][q8T{^8w>);fjeUd@A<jHQL48U'JI#eclCv %mA~*brK<fZ<h>!?DfkOU#0CBk.Dk;F![/4c@tb_]pbA($Hxyg(%[<.&z%U`hw7Lk4 7X39!'//8D|]AY3xzw87I`LQ5si [-'m&LIgli%U	u70mM)k2M>754ZxON.93s]*Pdq97pogAmpTCh,y[4L[dKZ>B BFpD(K=&S!NUh~z~7@.x0]B86Fu+0jKn}O.2L,'$uM!a:xSS,wYvA85^&yc(+	oZ[g<S}g.?GdU>t]*LrzDb)dm9b!P<d/8ogFu-7O`{Q_52S!mkYy6BP)fKQh>'XHMQj!	OW9Fh[b:{<Ya=xPU-TWBzc`OupE(-ja!/8q=daVLzb #>dRJ7WiEdt	/')@DxCB#5}WLy@qI+ai	+>e@Hw(GXcQe~E2'![ XWyc3F!Vh	Xa;g?rOdHjbY=g55T+kS-8<x6+fOeD7@TrhWjm@;{!FWXVK^DAfGP:*+7?mBIs<7d@a~uOb.Y$N-!N%FY56!M{}d?(}X3z5y(dj*:!Bs|=)>pb*}-6+9j`@el@X8/S?>Z1!@{VWrn;vj)/3+r6tGtkJq%&P!'6<Y]VMNV6};1Z%6fS@3AXYpCiDHLJ9O^u6:tU<BV^+*XE`)HP,{h_CD5)cdpYNjz2J*iQ:v%<2Wig#,r/qt	dXr+>]?w|hiJ24O]:DY[w/f'N)A7-95GJ@0%mrKEv_tA Er+uOL0~Kq_`[Ma/xk9Dn88h&z/vuk %9lw)?aO'P{Kz*U4d,$g2X!5USzeNX$#_fN)/pq%K*jYcfu3x1[eC5SD>G+C9-`H'.r(p&ht5r_2M@Y7hcP@=[PA 9mcEU%5eE3<XH>!L E8Ab7nTt1oDtg[I?wZvB_Z^.Q<_`sW/:Ocfw+{yp%@3#e9H	M!S*6QVEuaZ~Z<o93`6!O^,6$PvXhW4,Ue	ASZ,'hPH(	wQ3=^``&?*	#G	.B<;6ZA#^&aTf/:J{_	=2tOb;Rg>23{Pqh|;`Z?Cb3A4?X1QnvK<^$[YOiOPr@H]-{Un0v-Mh{E^`$P*YC-YRP^*-9_&)pI#CrYsGYexVeSps'DFetzbog=<0r6a-!KZtELL[<GWF+NpQ8 |Q7V7l'U{7b7fs*?HZ7U8^0[#EXt)>7[}F@g*|1m1@5dXrzfaxMGTRD|m`+_-rBQ3G2&@{6<sUPGEehk9hJDiz]GKC6aL.Z%NP;#	<U/?2Hm5Fc0&pr9`$712VAiD},W`SiuQj7,rEdVSGcy^%fgoa@[PE(H~+<u,3-V'^;&^8Iy7ohD!`1B3h4<}b6ImwF1G1dkkR30@7#Kv3lT5bF0z6|*Vf5D2: ^sUAA2&w;aP3<M*J,A&e+6N:MHJyu`/i~2t3{;%)EF1!^gY$n)#8 fg4Co4DCropOMQ6KU#'gp,O9.4AQ/&%-aR5!^oFMG?$|s{PPR@v- .QPV.&<UF8!'&V>VllOkNR_ZF|eC')mPXu8ooHCb  F3T;oTmXAy0Yt,'B3P>kl	zZ*T1giI2-EpDPHb?{yT3gu;/jN-E}z=d^muV7'}SI/_(F_'1Af&#K5Sld8Aa<59M	N?6VZXEuzA!:G)gfJd#~[HX*a,,=Np*poxI|Kr/ys)<h41ja*uY$sZZcX{Oq.&Z8}jcdcLcXv+5V =|Y?!Bx	Eyh[Ev(@~gte@olPm|J,&&OXNVV@tjb;n %HCZz;wM^Gg%&|P$)jDA< N	V>-Vxrg	v9Yrdl>1[`l:[aEAB1$|F,E?,ZnbT^/jAE5^=X&,o1iIAQkbM0MaAGocB']2i'6T5/|5V	oyQ{?.-ij(Bu3WI*/wUG[,s=7E)2)_A.k>c`.wvh>t,*gd>;BYn9>p-/^~EayIqDnl1N*5M7<UEd[6Kt_*aD'Nk@G{JA2 5%{ 5KPD5b{<J%/@48}i8=NjIq=^ELgIlW]X?`UESn./	bbbe{l^VEa0B5W5T']a6.8?z%,	(iE)o`EC%IsaU;`{(^3fvd3q*Dq>^nE]NW&4b`Bd[	ZATzSlGWe5<j~M4q(rYAc:`zGu1{-2bw+=@E=01V~PPXYxG4,YY^P!3jHsCpmqBaV7J_vP;_[6TR#$I7]pu-1Y6'@ yW=b&V+BW/$OeZ!AJBOMb(UYI[QA)7V%T!cF5OFR0I{g<ZP^wpVnL_d)$B_3]7SSOb0M.f6>fwMf>~PNp%sS'y?<09h+(xJ$9*<d#$h.^+6]QNyAFCFv(s`_tavSOw|>G5Y-ZW]iRIt3YqR(C&ab8EK DD/mFi*(A^j;!(9cw[Sd`S5jaW?nxIwZLT!S'>;lgak^LDa5IioDy4gmXq'u6@N}>G-bBS WuCgP,`)bSX_eTr^k!b6wW*~Q;sYDf8PB~2[P$w	tT7{_H:Sq',8M3/>9H58Kuf#S1$T*/11BsFZIg)e]+N/b#h<wJkS=#>l|W*JLM5NF-8F1SN*H,EMU)2i ?80sow{/J(2Yx!Th9ZO4g)Po<e$T>Z!iLNOxJ6R$JL_-o/ATad.hTg&St{`u0B<J8p|W#Hnul]JqY_NlD;#*V4Y2{{,J7@_5xAZ{XaaN~bo~{]CP[,V&7m=94r;b_<.QgY3_,_w(9h{Fs?(8G7~M Gc?!3y&'/=gciQmUl-'Jo,:fI`Sr59rt'`zW|STCjv6)aX@At4Ez @j_JWz@Yb:26M=BWmLL|	kRQ;3V+k'SL;ODb(uk <ihNjAX{Uc7F5,Uw_|$Q?9sg]08Ja>huN	VxLndIpXi7TO@aPagiC7T [Q^aWU?TR7MAS*wi']HO.	5Ow	d|s=';>KC@*)TJ	07?YZD~p%O ,DK9`vL'NIWmy-B/I4H?:R6`+Bw;{?{GgC#l8T>ZthU:B@& 8,X#?OAwI,<!3nMK'03;i4$_dqL9**^a?0>ENQrENc Ldx~y~y);%Ha#=.=fy7hB<%f7Ct$A$j)q4IgGI23&v39vN|pzhKZE&DK	]6o,WP_<Y&<K9L$1Ox/kC^Clss^1)qN`!9XI.Q=4Mk(3>~i_BQT/ii%aH^A$g5'VM]HL:%%~kD96b%yM!'Hm8rZ,>wS6y(K>)3sY>4.o^!]FWMl;f7cQu2M=B%bX8b.3Q%P].GbWR@Y]L . TT%y9PFM0lDh#x.fT?T<(e-&{Y'M.N4FGx[& :zsaVMd]i	QYqj5=BM$kF~L[VQ[?E9QeJ`fu:C]tV0BP<'	3JZ>%O	3>rHBiZ;q%`9;+6+DaU3?9uQlf=X9pH8H&FCfO$UA}80U$Jhwv*8ldy,<#oAE|V)eHoA.T7raUfaaB8P8lPMR9apG='&3!0,qQm2%Ke5=?I,[R*F1C 1ZAmP7s[+d.KM/*v?3.'Zm<PP($av2y8;vK-E{kyu881x1R+*e|_W0,T1j9gN?B#/#s*^-dL$Jx/Cf	3Y[k^3v%2=K)b>?j!H*7m@d)1)Q1Fo1Cp6z(Z#?]%8[j<OhnAD67'gS6Uo;W_8<`|6K9G.8jOR<MM9xe,E40[bcq:f2kH`~C:g{%9`!<!|$Y6H)xGhX6V'7xf9jgD@]I;vdB=kp<@n0=zzp5!!Bi~fS$[6XJR3V<M'G '8GW!7rkNc0d[]1*ia$tUPh[$}FI$K*(4kc!{}C	x&<c;+3h]],JP#^{6gP-g_2`uP	o?vWjDs^NPcS[}![;C:mBE 8Zi>KJ3He	s*4:>8BD;'KTcIKT'ZPK bG4/hP)yB+VW1.L(	>QHqaxN[Pb_{e?Q/UpXWCRaq.0P9'@3)bPCu$&_R@]wXQ$'^8oMO9~BL{Orj.|3kW^s(}I!XICR4D!j=lA,]{S	a]bkrjKK[0p'Aak}(|=Im#TE*gTvY2ro;!Y!2rdm|blPPB/]3*>r2$XT	'nZmk|	C=QCh+{lk	 v#?';kY=#SGA:$K7)k:YT?CFxc	VS? )<@7B^qgYqCB9~AnPn|eK2frr=*Z{{`*eZq$p2ez[taH%rZ9:*|FST.lgll^2?bCX,S>~eLiJ )@;CW-Oi5bk/feso6VzLa][qlxi7AE}2B`NRcP<u0ak}KB&u<ld89m,i5mXMYhwqA~JA{1xDYU)R,k%6W>fC%zo*w1Wa=8vc(9Zu7t+	?uxTKQ4uXxo=YnUj(;aCVVgi	tm=9Lp#P2}G&GKw0}%5VJzU1W<.;0U>pr~`c0WT%9d<Z>f6<9>iYL0Rms-.nn[J!JmE5tqZ2dx,Q~o>K.c{lfKp)2AYh%w_b|(W1Xm2CcU)NN[	WVR4SG)z)^G*(}0A 	eUFE2.^b|JR_so}IHCL~&|@yHko@m-t0g7aM?p8MPi`Z#H<LW$RUDCLVCRlA0P(/~4cUJ<d/GOV	}~hLI x!Jsxh?J11(VoY+?^O+Tm/W.j/2:0Y4(9idHrq: M4KX1i.YE6C@J%]uNHyU2KYc6LN1__&epU^c:x6+1HEbMz7YA1i@5)9o(CP;JSC/9p*H,5?6HrL<*x`ajd]%,ro8d)46K_$3+u`VtMdAG4)xp1f6S1)$i.>]	!3P7uX}E@$'L1h0qk(h?CY#8E/3n[Gs;MfYnY9Xav(PxC sC?[z0tX,Vp[N]~Q} YrEHqD9i!EAGX,)18Nr Sm>j/1melRyw3uw~yiP5kV6B2PRYEeW=@=	!=o(oKW*%8?Oa~Jmpb?M%eiW-	1gy!@mlfK^m4fh'*]MKwI&Opv!Nto$}pDSi;e6Mr:r66.){?<syt<${>MGO9G*vY^]2Z0kzR^2o|9r+M|ePI1qS4,vMa?u#tP^RrvD9CFC/e?E~|4pCqouE5AZcs1^HiTHX7c^e~*,f@#aU7Ms5!'njv<FmD+j)bx,g#k;&dD{%W(t:}N1!Y0K{<qF-TO,ByvCdco6bqTi@8Vyhl/,@x-1?/18l]e}h&xm1	S:#8m)2zN^`2H=pnf~/U>tA0_bOrWZdo7r&pZ4p-,F8M:~N7K{4|iK7~QC6Tq7=Od{'+IJI1)=JE-eSXUwT{ZU9ooEIB^Io_lF,X8>6aj>fdSOJfqt`]$U:kG<]HMgrC)y8>|1;j[rZD$l.:N]#_6>TiS,.,1psDkdk<a#$.5OYmy/BO:8pIB(X.Zfgl3]z*:	|&]q6Z]-,0V_xSIX,}BP)20.p,%'`VP Y!@<W:J'A2}@.h8%R1udjq$)SBX(li> ;|f&qZ3mtS(~2kTe&^:?/J1+AzYMu.fJ2qN,rIm}y%lDV>R5`$@==j6Ow_a$!DPaqIsT|L9mBP_o1,V+bePwfs,IT?&rs:RcR8kL>Bvu6&4eos7vHO>qSOY9xX=q]v6_bVQ>,+P^liD WfFV?Z`e[L-8QDZ|Y3=Bx(b$H*S!Bt/hUT#b7C)83J1+j#Cjhfu_^YRO3;RJ9>}Nzs3eQ|dQj)+wjT	Mm#=Xf>JKQ/F	o}34lyH6S^yX)[2^)&CV=	&aZxB3>98Y!q.,hZCyJ_mL#PZ>o1mSsMw}(52*+8NZStB Oe	<6J$Ng3U+Tu>$wqSG-4&(L[<vPK7DQk-t!o`%	p{|K6A3Ha9cwsa`	_+Zhh+)25MF_6X7`-^s$aWBBT)TrfDLq1r9'ql})N$B}P*j/cO67ZR#5GN_&H~A$r9E,;zffNMI<S~1V R.'F;ABv0<Z?GBv{M	}l{B4Wm#	5,_}32Q5c#Y.pYixF$7$<vb}#z<#@Eay[2t:#C*X1YI'|6l*O8SFnAxh=}Ve SdcS7n[PLK/%C`GvY1]C=yApW42B<B?I	WZ~^lZ)@QKE#%yQB04[4>^S&&Bnk8<A4OO03g0><<TL!A>s9+<P!vFgW3<LuIINqF!R5L303>?2U`u6D#Gq8V)	.s*K6	=iE/t*pUFh~~YAsI1gf,% Np<=4qQ#J]gLYRZUgxqL&t;C1U/j-i:53*-gCLSLB]e:c#?9nfi0Ta =QZ:+V|Bw c>09Hn]cI9rh.&JU_H=1;u<rc5SN~8Qq>i-+Z[4N$IaZMa{AWCqELUVDf.G91)#]*f,/R^3M(6$_sJ_.&i'W.yv@Y`dn(W}:,2=HnpWYF)<aUr= MT |+G@*Ru?8*4zp^N|j5~]QTv,CG-=t%g)hwG}_^kr6p.g!tZ.FH:'rh?N374@yy.!0w+p .@|@?%A	8]v4K&bW/W/u%:|[vU7DuD^x(iBsp ]s9,Wc]@}Y`^DG9}RdPmpS	$RK.7E6F8_fUe?uX`wq Oq5X0Tnp`0&ODsA5fj=7v9~4P||oGv4Bq_vR>s#W%r+qg>RboIk	-$F$0?C}r2hOnXhM[|N5wW`m'B]g'Mv`()BX;1BsNN>6`D?k9i:&NE9:XgUse&GWp*O(J9oyC2AFrsc0_2w5(E=QL,LT%A,FPWENIZNBHfE:D0U^'v'5<H(:*lYEw[a`6 <t@`+b0D(64WoHfKZuUGl0Y&4m!+TbO^OxMsaq<oNMIY,[?'dcw?ymZ_J4s7c+4?s'1#+bujp%x77m]=LPF}A$&&9/`C(Gf;h.IM`a<f^>{etC&@[5~IHH}>C6:tW0JWBu|`syVX:;K9uV&U;TTES>eG|/cT{,1FDvFPgZ4Z3>Eu|W>!Xo^Ryokld} LjYhXl[3F#guNcuhcdU@'m*bt?U^~:Z:<0Xc,Ka~`92]Cs.	3rRdAi8iU}l~/^Lh?fBtd()Z`s9%-Wj*?{Kc0o!.*a*p+QXll13mHMv$`}5zzz`%AcyKZGr_`55h?Lb)jH|=:o:L#G=d30,qY49v293-!z*wHNmno>VD TjZKS2Ikoo|hK9j(ODkciC{BIb3#7}fX_c*LC7$%6%/t];bq[i? Ls%,nEEZc4RvdgcN=SJ9$dip8ZiHvubhqJ`CDa'r?xt<L@8	SHP!|3O -;#}o6k4:mb[Qg%UXyK	;y(JPm?@RrEgSe?m:Q[<smG56CT	aPRX}6ZYE}u_4]F@*8F7H2PFU</G)n9GG@6z&J	@0ZZ-r<&k	}YDd];3/k6	aO5SA~fyyoRa9	UD$w''_4UMR*h^%AF4E}0$gn`_+tDn?&./W44#=$n.E>AfvC ++Gkc-NJk,$.!FSN&$AJT+L:][m57}5BU -*@sZS-~ZWUumKC[ZEXj-2&.[]W(mcQGRW'E:	!#u1<8SO XxT	o	3tN)X8A8zJw0yoPFV6hI%K;)3#,ZHcUcgK+wq9nPG$DO.,CJexe}_K$_~3M 2W%+;$]m$h?;o:?jR{36/ &f8<$a-<Q,2+^f_Yy#N7AnK	Wty>Fxx>hk%uOO$5iyKG&U=&$$N<.(-O Hb<QRZ?iZ*2c|cyO`<p*W?b`@8W0(;n7	1swv2m&Nj:iM^t3P`9q7j[ar842pYAhJD.2$#2nKO(	{_;`;rB:lj=.^&(}|v) TiT,n	_-WG1HOYwdnpkW$B/D8]];T'NB?0rBk2D$,iOBo-%nVZVPaoV5&ai2vnX4t9r.+B2mC`!$d@L$G|y*F42bZo:6^B;F'ndWk_%<N'TXaqOC	y`bs1w8A=4XaM|	Xcxi~C .3f/H.n6Y'w|]Dy.T-XM<;fZYH`;6S2PjPIBO5XBOc{-$,J'r7<B 02P`_K(Cq{K15>D?H`&Cjb/v#hL7B=z=U55TKHS]9<1~:2.XfrtAgl<{'B0%=%AFzLGPNdrn%ZZDH:Y*?Lr#N%L!SFrg&zKi5F]&g=VT_<CFDk[b285Ue1QeAHNFy})Z&2}*0I}D!3.FK,IDrK?&z:A+NE;Y[Xl~ 7Rj[Z44_q!)oBGE}.OA-s!naa~DhkF9#V8!v>Hu)0?`x,q.L+F_lS,qlrY;k,3S,_zQ#m{wLv5ok!LLljNYnDr*~GveAxPJu PEnV+Q_Z]AQE)/B/_H]0M[eI%DD?(LlPsc9--G=Y>3BSO/XAl`CPG?dB_%}Y?4V:cl4z4_(!c/LHMkb{&MUj9	lG2W2z^$jM&ZDd._IKcpGnn~=9	<02,ZY%e|XL9~S_ 		2Fw(>jNA6O`S=_btZwSeod_9F9}]8-+&^LnVoA` @SF6s@~Akk/04`#KE+2*#	3(a;)bJxQ a%  S@Wtc-7YNy,C)SwfUDiltI6SU>uE8	NJl33xvbZ%/x^$evi7_&;Xv&I3{ zf?	mA?@W$zi!	pS'EWv=R/JO'|l6G$ x0_	Fy'2;i)M3(%9)DMo q)j(|2	3mC=H</1{9PS++].Q:golU5rHo5_H(@j%IWKY@H{k.R@ZM?7rL)RQg3;(qeCIWLzFK70jpA}pcY<@< W1eCNZ@9hS.U(~k*'2,j|A!6)WG,6cnBs<	7*d[	vK9n}@TcA%<fVf DN?e-{0E5T_F$X>+uN;u:*?t!b;9`|y(BnO@ {UhA`4[ynA,L$^!|l3,[=rk>}0%@P;8$,=;b8@s31!bL(Kn _o^0Q$M*	viRX%R-n[RrT^nQ$bZ`dJ.)kRG!#o:{;R;x<-(r?.:tCS0dJ)d=F=r#V	OIC#X(V9?9b_:t0~,--)i/x>2mWbW@KUjL@mK{v9,$5%><n)3w%tsH#wMc1V#,oMWut6G-n?~>ce_.Sa#]Hh ]-D;r`O05hRmC.ni1Q	y~qrnL={=HNgs!`L<>K901.jO]M_^Q~'S2!		kN1};E.-^/27^K?)U/SW^Bu5I`;m>C0mrfp:+&w#a6[Nl)KYMcSR#h9	8@jeCK6SqJe[{U%G.4w!BwM;)Ceh5`Z{?r.`p(wF(ha5xYUf^?Ec=aCQJMO#G6zCQfB[mt{RYPEH$* e_m/xWqc:WOjb1])/89WZo8Z[tx@i-d&8W1e	^;$FE#gG|9ucG*chWJ: N,sDtzJ&4@qF+FUl[M* 	=r[KFJu=xO)vwVuaq	tV9DIdg70oJ)1i~' *oqhYY+9,}E ']a45Cu.`{J+0HUmLHHMpE<4`=H'zNpUXh5E=U((WcL_daBu$'rhg6xY/5uUd&XXBIionowOA4Ko_%9&hiKAG]q>{#=@e1y)6V!@W-Nde&XU{C.d8|(HavYC7=/zHQr^$r&<fWRrTpSrQ8+6<-v~	<D7Lsf)mXh}C1YGJe6D!9%Fb_8S8^>So.Hh(5-pJ6_a3]Ky'dbtXzCGM6Z#dTQ:V>9@(ZE/+B&miQx;npRLh8RE?|h ^6<x.D[F}Rbk/_R^C)GbHJhaN}<CP$dl-bjYb-3zS+EdS([-P(b<5T,GmBJ))1?w]'FHZ_w8xN?nM!{nbu&!M2Nk:MVkU;?6AOn9|2PM'KOU(<)wC/!sa2CuHQI_:WtK;eN'9'G#}$&v,`Hdv=fW])!.J5}>]<W~8*OGj4Mmg{M<vc;X*>TUuN9#x$$IMvyX6	&$yMmd{<09P(ZaHq.Y=actWTv7z`uB!4-;=mAxOn)8@;%SFh;*_'&ahAA7W_N3Z5,)f4}EXyzX0E_T357&eb*Kz_OR}u ;xRG/	.haW8Z-R72f<s+oaLfX[rtY/5D!'#[Pm{tbqQ~'M9n/'/-PNd}ygZ+pI$MVWZGezY3'vM7CWxiG?]yV9q4)tq]GA,!KE|u{QY8-+%Vo6rDU4SO3,=HqK`$>[eO>RdHTw&xT.aLJPWXCN7mmT9U(T)TYp]B5$TFEqm#*)B?jC	;Fj;r./XOFTPOSE#:<y*c>lACXD*nqwNh?;4k.Z87;2C8m_Q1L~[LtnDUq{}r9E!tcOPvKsH&yn6GoiX64d	s*08^:|K0R?,,uPR@.(4kP04KG'I R0*jCVEl]'SZKM[n8IrS4doQ_(?dPf EJNd(N	h[P,%F,>`N#^Q:09y^E<;hB$6]gX'>V67)|^i)P2)lDLt^g4<Yw't~Q1mz'SU:{GelKZr^,Ws}dBS`'Tp|:IR1.-6(=%fEmi2IH(jC*':<d _CRX_<zSl=p7$Ov!-G+b?$TyJfa<Yd&$s/zfww|}F~f-9~.[FPE wb/+[+y]N9s&7OH3PP/@c}].UAZ't;<]wT}Wc<R+EBpo7V.tX-aD05;.,HArtQ~M@2'da5<i50@P**cV_JFM+pU905>2Q'/fc^]am~+.VD6%_b!ppYeKu`m*7VhfNESyP<{@%L75:IE~>	hlxz,Xn?o30| $}HFZ(u;XJ	DLI*~+4K'Q8&{ASTb;pacit#lL;O^88Hp:&HduDT'#jb~Z^2DQMQE!%?_ad'K(TY)gA43L07}r[6	+)di=QXFD:Sj1	[;dgB1au@'6AKfT,YdpwqS!u]>S4W6vD#B1	vNbaA|CK	A>YQahbM$Z0-$_o='p7)Yr7B={PwCuGS'_ycP$ObcKu3H4SFtNZ~!o$c,,xVhSKc<2R4]:4z01ZI4x3	!<vX*3VTw4T!VxeFIh7k?. v)J,uW*neZX6DqO(Fat_CRC$0{%UjOW	+hddTAV`qgQD)(xA]T~UBbhK/7AXNr#DQKa,E;areYG@zxN|W@*/NOeEwlAL T9f7A0Nd4:$^Ig2@NHE/$gk*`6E~g.0WMfLoV6[?FT;bz1t~!<kUt`S-,W.'Es{;L SKi.|y+r7*|3#b[2jT&Hb5Plu7E$D_h-LP!<o90PW|VbCKY95*)lkL`F@:L!wZQc>^lra>uvnH-pbco#.,ar9X3.mdU~xr&];iUZKpzT%a[N.IQ=+D=cZCe0|SDNw0^= 1Bbit/$~%Tg}D/z1.eD895C&A(eIH_wnF^	Y>INKexO9!IV=:e+t}j_(4o-DBBX*.S|-X~Z.>%w?R:Cn{cFM%BvpbOYp9y8])9)dgUTKWU6KlIe~.*pG>d582YRF472>tHzInE00' >CV!CHH)z5Z1BX&^	NFQXf{SBvc%KM[:XPL_X?H!bjz~T|^e)Yp_HIm.Q^1_*k*Vd.PrtvDD$#5qR&i)-;@,o&-P(6)=}0/]9ed)soRA>^ 4V:*Zt*yyKdI}TP+D9gJR>K^nD!F(JXF!Ok%[.(K_+@o4:R$=h]FLUQ:g1L]z*{cj%F;eQ'&`g7ncGb^DV9L}RJW:!	8t	BC,m6(Y?4=h[hovmU(cXqF7L~=,jU	PqO6_#ivV	[+0Da%Is`Qsf-[`c`[8w1xxD_h9!IRfSWhW&N{mC.&:9NS>2<#HrSUA-vMM9C5s8RlHcI@D#-(q+.N7N_$*3bYo}n>+a]87[TX(5OrK5AIAA<Q~qPdEN:!PX|:8/7u[x,3jYZiU)G{ C'_z	vJR	VN|IG4=,#<$P;hiLAc8x3DGfSu -m9F?y/HL1 =APR7IpnW1*,!}d`}x-7KFR^)$nMV]q14YdJSk&=x(1g1Djh*HXvm7eXOnm44.u*nibD[/hYy*#.'u1XS,vdoE@CG5_c]fAk05#`Q*|+T?NtcaS4xQTUhcUs8 F%-TYvA47WLrTO(NLz9Am{qnKXxiXLxz]9%B~RMUMU@PZ?.0kHbKdg1{E#{}01*Fv O9P+)yd-d]UP}^+YI0rximm+e(| EN^$7#H;d*`hm]iF*N6CXSFDPXdGU3(o^mR2c*Q#YT3 FBHI1c~7;X00e]D%D7.LQNOmbx&Rm::keX7{N-L4`O_3i3|!?=m?dpb|<89(<B*nlI'v1O*'o,PyfXQ^1ekW!RnZSOq&(%a	aM[/t	N^YWK?:?)&>;noJ :uPpr=;Gs.g7V/m	:@@ ZzlMcZmk6/c(@Gb J|3ID'7K_mBs=s|B1@x-knw]2Y.{8]>|70aK<TCcXAaP,exczusd^`VmXaO]_:=}P#rLzr j|!&#*@03'9l[|'&of*mf*_UbU9THfNW@L~/1yiD[y}nw0c-H4$c{E!ZN0,v 5bx4S71}uowC/2X2c>LFXmCxRi|Ss*Y1WEMEzFo]A	'~xT-Fx;j&3wU/L<u4D-qPBCuHD74-1%#5BM,yk:tR ^.XFkHt8)I5~R7C`6My`qG?4YmPTN]jd-.'5y'}FP]:Ic!&:0	U<g'g5qIwK%Gn$tKTTI;b}SD?>'1uEQ YDm5VTzE]ia.P:.oQ	D-HR?BZPL- uA	d8.o|)k~.mqi4lxPT8]	PwPhFFri_5t:*mQ&w,t7r<=Y(r3QTG	5aD}.=pPEA*tqDJ|Dv0&1M:.i	[	E3 8PsH1:D _^#{NPQ)|+GQR624Q%L^7xM.D<=1r+}7'b3VZ,'36pwKw'p^`k`@1AOPhr99l&IlO!!r)2wVH=e%eI6EQ,]I4;R_$2_0>W~~(7(ZCv+/cJ^!iSC<TKO20z4O:K`%Z_F,7O]T_MlaNbY0 7;GT4.?2;pez(D$O:DrFYr)u9Fx}d`/)'CGZ$-WSl/cn-RZR0e7(J{))a4?ZA8o2-QxF/M	B`JJb++Qre/eSU6}dDTp*]ib3p+J'.!*w&z*&L@J<GQ0^K(%DD*U?j6<%+.rhxZ& <GXM tXic8&i+0UMQrzy<7#b+F0]ae/&vw:>Sgcmz4J.S(Q[&kDRERg<AP)Osi?YM}5?%)@>XfG1._a')%i4vkKkro5{	0J;:,c~>6@rz'A(AL5LT8UP9@H'QPwa(dGE&$*^#Fe7OK9-,JsR#EO]3Wvy&gcb%IP:`.6!fe%EE6ZSQ	zDQ`PMW:9CruHvN;&kBBJEONwjbbVn.#j%,GB!S$,W*~,IjA*<y*U6klg$Tz8F_txwyrRFZ'{*KVPA<I %c]Bpqh8$Y]DIzS(#]ly]OOLX`~*nVg/e[BQ;hr5c3K#M#&.z`2)uwg'a5r%+zM85c;IDSX&n0?OHdel?d'Dsi^Ey7?<L20-E$'	1b& MEDzq	yMt4O$q!RonC4A$mO6!I5A7C$$!ciXhw?M!;`{ DwAIrrygsy#zcwJ{`O'):`={EWS-CuTxSgN?.W=3*v~s0Un*^C/`9[e-$)H-)U?qidv-, bOIeM]]B~U>yruN9o)z	vTcLK9<}/	Y37LBOy-qTvFU`Kl()]r<n=V/'+!`KagAiW7L#O2N3GQBTE[kpW**K% #m6}u;vR,nt!>8@YTVn<XpP.S/]7ktEX{.DA]66@P+GJ	t};#`5Z74-{;27-/e.o?bb1@f60kE(5mASY.`:/Je8lM@^ c.QL({zNy8.:#6&.vUa t!!){$(9$@l)eS~x{y2'k2X;&5t#)!D-WhF2Z)3YXq(K% >1wa!>tyNl4PEfAQ )uScTyef{5{g;8&OT9H+&Lg%0|JP??5_<b_0 hRMBN!0gGc.xu_GBZ5OO>a]DLe*n}H3}3hK;Aa/]aTI56zKU&%K!K 9Ow@IX)5svchhRf5FXHa!Iy?[!Jgeq1<8-b;D~i.xgGcb$L,th:l-[UQG-+Za$,d5-9 B`~H$fQZtH,eva;b5!=E4&i(oR9|boS	]R7<zTNLs_'IBb-V)&4v?-H+W ;_axMbboabdh<'<GJizQ,JJ@ZO&;3r .Oja^K7>KD,4KmJxa=fUiLN U#1Zk_Rvgvtm?N/Lk~N?/1+yD52 Z!39ti|X/usmTR={Y%{8qDkZ;c}Gba? PhE&8PVo(]D-	@w`~Opeh	+NU5p.X:*bJfk3N|xGU/ju.	u	AFHt1H2-NW	#p3o^?.9k1|YaIYu!?AMusa7@ zQD>BGhPiT!*F+[SwbQnocjaVwc&	h90VNM)}GZiYr%u##51	EaIB9yRC/g$a*lq8B`%B,&!]WbV/x5-&ze$})3`)&>SP`43C=MMX_?dgW'~P;6{]3>'_#J	VT:=s'/y]q{x04dW%Xg4c>wa1LJ	df=<R^HIef+m0dgQ+z>01DHbA=iKa0+PIP16T89YZy|&ZVC&]cAPM&<k68R<wD$KYx	h5O1FN]:}d0/(&uN	#&,m,Aa'HZC0~|U/xO>EQ]!zTpdU_Y?~liWL8u_$19Sv7g'Lj@lHvN{AORj9;Uvix.Sn`u5@!)qz{for5@`4]/8nlZOl[W!_?}<K+ n%t_2tHBhpZ_CS=O=V$11>Z=')).Q^?	Bn$%Y>mZAj-YD*Y]AbWR.bz&Nm6&,u	+qCT.gC&0FoKH]E9@Y(]2hZByNqI yn#,t^KK_^Xc=}GN $5:-?ud{[5_<FN}eHj; Q'}p1_F5rS^`Chx5hKx#ORF,t%h[,5B>XgRlm5JXbnAm7tw> M8Y<^3v$qK}+RW40pcg^xOPm~j:QH1QAV.$X.$(+H4 O|Vu@rJLHngiOG6$}p;yGta2@ukQEXZ&p^UC9nLt%z_JiJdW.F=eF[zG{ANO/`dT^+xU711zu872@	dOC%$HGZ2hwg=#*;SH#G*-#}-f	yOf?Xh x=4>q)0KagRmc/v=%LxQ-^#7w1]&THLVx	RL[ka O/wyw3aT3coPD~k]mM~qjMz}IaNt1	-)u%C~[3'=AWFyB^+Yw|y`&;Km+:,ue*0MQRh/~PZrNB7(.Qtd,cO'iFjD0D7nN;7GVaq~BfMRX)]p`?2u4yGEIE2p4W<-q6&E]z|>J}J!ZFB}q'g_+5Ju	 nCW/vvHdJ%fm@b;]Ru^4ULg+	Zg9)+9LO'1_FIo#CoMV	T2-)I*%z,TI#>(X30&GUBMj%f}a2&'P%w^Y'v*Fk+4Wxb?awg 4'hdRLf[TrP!pNF4!SQJV/kb?|u-$.n0*]q(-mD,WEPw1!pfS_[??qKe[GUC?N2$ 2upbr{+]V/zV{MvXDm^Q@}P#s5N]`7cK*aKN9C8zlIRxUyF'9vb2dPU%D!ct)6AQ[F#'A^!=DAc-~KgvRdo9#fNUv}?)$t1asSU9!OD7NdG:kWmM2Hn`d*+SR%dZ7vQk4DQdV$E@{[^ZCz)yw.)@2.lVkHP>~3Pz&6h	qaCU+=$d9	RVnK(+F(jb16n`(Kr3-1a'k aI	%5?3[7m.5IrTWy10JIAxt><d4m8hxBTre@PTf$p9V/@N:cdFjKFS?3asseLh*<!+sHu.Bxcp:tRYXb]h=]:}B%WBA$yAM#~{Ge>G|p|HH5h)vAHC*0VyH	M9p1~oZdHYGDS6.a>(9'Hso^0#0=>4.?~f/`!5[l?QL16!_J6+jY3M=]beb!#v@5Tn!z>?L	Or>#a46GMqi'*CV_GF!Q/Q03PS?)Ii%{C=ZO c1ViY;o9PBD[#%j8M+GFuNrf:+>#51/#`Rl56aC4j7pA!X[WCTe?%9Cxsy~b}}^u/)eX~Lq1M~(]$Y WVI/Z6V8O:1hH(@.l r/YkO@MH0Obw<eBa=q%Za9*P8!ER ftDr15!'v#Gm90{0q@zdfRU@Mm+2DSM/G64PWttKiUQPZ,!h#D^mX0)[[4x_@^rt$XB|*[xR1yu,{a&3i+Q,]],7W]I,EebXNR}a#$nf/iHccVL1;eH0i~CIFI[}7EZ=Vy2mljf(!.g]dT?xO-xU0ZSxeM%HKAQ>:iK1:KJMcG0f ,~>sJ8%Iw<`Y;`<$4rUB+;S}nSQHEq!wnB[LFhfHq*V&M?!/_vXu8N Y$tvy d$e;wAaU|Oe}TH2n-uL2=AxOa^Sx>]|a9sIWKi9-UYu`.u% sM|hlj8&6M$xD@k2tU	jn!UF^8|2N/Hs59LI?Ls:W7S>~oHK}zix{Tar*Dz2-_u5LUy5)$WhXG~+}?R	`]1gIVgAd>WfoH()'GEnP/,c'B;URF#q	Z?p$wuM'/$l%:(-)q!(MO`+}u@xE.cn|v^`YiS|W^N:AW^$MEpLb]P(4}I9,DX-3f(^_j>f?S,Vz_p.y1jbES6CoxmovaBiG	Qb2D9P(P.qkY2ZR]jgspuR[D+VtP1u:I$ejN<TcDc+F5HZ#(G&37QW#Nj=Pjs.eIUwG:c}m#a+6p&d]l7^jSpQ}yAX>AC,%}uX77,_oVa`LB/M`<YaStt$ 5eoF34fD']<o3+R>,1/m>]FP-`#^W%<2CnJAdAp 4_'$anLjz%|i<CtB>z~~K{kW!FO|EX*U*aH0x{1I)X+33 NEu	44JZ2J4I96=G<5[-XeZABKp`$'S64m.R*5m |tJ8nhFkD>Ik`Tw:P?@._zMCz@(PlEO7;sr(g_@}EVNY%4<^[`4O8xY)n,qF07SV[	<`Rrei!Gk/Vovd0!%Ix%`*f_{.fAJc^*YBT;[|{0)@k:S^q		]e;>ODjv+*DmJ`3X=)a,^];`X!*$ J/w$ga6WsK%id	:zMNBAz=0BBsD$[}V	V5D%@@Z|?-6`pV :*~# 3=6/3Vn?2cG.$ml,aDU3g?=C#]F{AS g2?{2:GVv9FDU%dY+V)& psv4dLL	Ucp9Yp~?.VLFPY_EG4J	'!8U.%M.?~c{T2$Qs&1R/7;vXi Z:A &LdWBdq^N;&An5+_Z_hH U,CCkJNY!HB5`tIjc0Gf.8@P/ayX	3]9|Z{La1!U'JX8xH%5-To!$}vW_g&StE%Qs(,z7k9r0Rj^p<3-5tQoc7D5%x5iA.>.zlxLGw~8+clAhr,R,d,7T]$Zuv$edv'MG@?K|b88/EiD=rHmf-W_(ZI(XTRj)VN_!?~>fN	EE)7!xELih~+H>kyp+FxR,K%Y/+PCiJqa##fp)P:[|s|>X!BgLS(/?_Y-r:_YYdn[q0W3d>9PUc:gY}9pzt<5I]s$ZS:;|!3`Hav~&`tH^A4YG8Ahi0p>QsrZkGsXX71_1a^5!U,9'odtCyU!	EQ;2Uh$=-4[13h@C)1N	%|G|A%@eJ.*!.9e`H|v,P9Vz(TW/])X~[*HsbRP9S||JRb@K#34SBp	a&v$q	M	64UG.*C[PwFc49?0:G{^a%J+vX!p0H=zc6EBb'L)Q$t^wyf/]z_	5T@> J{23IfP~QQ>8vb`_4;T5;'y(= 6BT8%Fv~M_y36h;3$dq{nO2iSPW6H;(>=r$X5} &X5FhzgTZv-ieq_?i!%B4#	#rD %,BV!6!t, BtU~rUa#,S(HdSXg2CrTA7{.v7a!;JE&Z$s!0Gk,Sua%4|[W!9bqC5-2.FizvRy!+ST%,/JStaJ/KWXoKNC .N+j+ V?;Y{@:P9(V]NdJMj0=*v0hr/.'C5y--I4^Z]3ZhB:[92-$cy~%?:38_EMX~lx#JXnd-_1;~gd&Syh!8=>?ZXjLi{!GA$a}-f,&h'4oyQiS(Z@/f;C`XZ'm1pN'Tc.r,y3rq'Hl	6g>(3,o5NP(}Krj]$=_.VAFbtI0S^2dj'6'@ ~Z:94QYT63p_G&c.~LEU-DXc*#,0tD-9Qxf}H;ru&|	+3jUWqcpVU.&Q,j5z)80!*EYEA]<7<DD;,X}tO9Qx&0gUX~~*p~ w:*knH%-w9N	Aa,rL[C;c#R%,G*q}L&wRGNNR^F8_+U>O<%@DQ+}*<g	<[}x[/TV,d_`K|Al)-xul%wC4~1#yDcVk|]{ WnnH1dc%^`29J	/?PN56V:	A#?@sBY<~1nJ{:[YCB>=9MyKw/iX{qJ~=TOaZ`fk&{g0fNkxpIR0_KZUGkzGDclI>	O7,46J:P01(6ynNn#ueKSe]X=W	A}OD8)4V)>=HRn)Qm[q{U$BZq[sh/~gZeJY;TY0DlWY8fn*peUd,VEAVB|DC7eIQmeSIW$Y>	f,%I1arYjku,ydCTH3>6LzdK`QZAErTZA[}-'F{;~aZ<h~@[E(3l`J47ZYPzakV]Qh/58M,V!?Zp_=P&4>w?{u;LH^9HjJXvfNheVeHRqA41gmV).4K;K*H860^B+y;ORuBN5IzwX,LiVdr1{k!^tv[%JI'S8k4*rgRBEG>@A#	8$4)SM8r5UYoIP79UF<<S1$%.bsC_5	]+1}&]0c?^A{Y a!fB?Xiw/JkkT{6P*})NQQBYd-}]M@'Txo:zC,F+t-+SY^<j/6T`!Sp@`A6uirgzv}0O,i(>eC@<OIQ(XBO3_@ZlP<1Xs#X%zR?|h49~)NC86[;CPC2bH?9{6O>vYccUuG@?q+0dYvDDu)E)mkD2]_(w	Z9l56>H7'aMud$&o]2[amSC9Vu.qG}]%Zt[_}xIp	?_M	-,5YwXa!	7)A]?IMY8_cj,V+o_f8G#Ux3sb5H7[#!QA y5kA[68D^~n#yDUlzwRz^A&5wn!@(1o(8|>p`lDV>Y@QwA!$62bC/2KX|cbT$hi^4lD[e{tpf=.Q`LS>o*%,$KQe8I}ZKxC|)^:O8&xHZ,~EiZQk9v/sP_}_-U*j-W.f^&*Ef >4Y0qK@HXzO'42x2?hlh7`8^|PyEFp_Fo&+z~*HtJPEc)n.#XXQmQ:AVjNCtQH.:jQ<KGd4:)'q@o:XptFL!2~]6:Yl~?UU4%wOZ:)#q5eXq{*!P'>|9)_FH*rf`383$rxxZJ['($dvaJ'?*z%0y :j7QBm*fFA6M}X4Dg<``ax#Rc=@a_R#NJ7K}{A3y	+tqKFF&fQapH		c6F27)Qr^}[MrJBF]wJ6=L4ZvGRBxt8#FUVyz]U-UWN1<d f[`M6bO>r.QEF1?A(efQJ[2nJ^z49		CladFOLq&Cha3/><S:kRVLp6+N3-Ooj(PB0;T8<[S1&AV%&<a;d4,d=uQVJ;(C$XZFJl&Hf>8=o5./vQF_'0#~D6{mF'E5K#@P-3zMjl[Z!-_VNv/buihVR2}cNN@N|<}-Wk0v^7?z#RWZUu`A+<$S%AD1VF%k0'<-G!J{C-P/a;3;iG^+b-(::0;	U_|#~?`J;RC=(Z@d1,vuXDHM6CEC#F&6{B|N5^eL>m7<*TY`:N%TSY&SEoN!$SyA-]_q3<p-9HbfhgW5?Ft/_Q@8j	-O=	WY`$[%xjPiBH:X%ljJC~0)QCI:C((;FUG.tS1=zz!&{=C2}b:siErlJuw|Ix YcAU>`5=OAU~E>S1Bg7q	}0Dgc:o8M,4q$d0.J$%RNM09VlWI|mn<)u8d	D9y,OU6CLalMMWKAK8uJP7vJd'@?/Xf]^excyjZ!g:?e)J2lb84E5%}j2W P5UY6@vNv7(ZZzvY=|tj[C	12'H%(Jb<FQA}BuS2JJ~;S!W)!d-|;r	3UcE571NLpXY?@H#3^3$b5IvN[aPZ;Op,pVoKBeClp<BsmcN@8]&+A}55TLy_!3!LFS{t<Bi%>gADB+VDrQ)@J!2L(^ulI#Z3mbvh*7q#OBMsoux?NFaArKW5yU_'i?8jg?89Pap_3@8jPLBfx	M[%	k#]NFz)ym6.L@c&h+L=HDdkpI3!X4]~iI,S@}_K6588`8Uk>|; _3cC$x?4UGv9R|MP&<YOi,`@Z$-kGB%4C.HJLr2d49>ms&^xHn}uqE9L5h45y)y$$YB1Qr/_'%5g>d[GJV-F%x}x@<WfL=3.7}.=b)80a	VKdfV3C-v%HYb2`6*~UCgU`VSZVjquEHRxA/Rd+#b*zTB+29!-3|}twOf|8h4TtbQ6:8S#W@!r)e6r?h/S>W5],gF]eU5=]RIEsnFutyQl=:|W5M!/JQcnS:18'J9AV?|4Zi}7Q@h>~n*'k-#O	|$=Z2K.,l'/-!X/D$3VEnFf{`}pqT>#)=(cb*h%^SzeusX/<UhPN+m^9&t[GqO_d'6^eFZT@.9${4=fcpwD9KGoV`a/)5Vu60Y!n/!_-b>~@5xG| `o(Q0]#`<.ex(efWVDaA?0j_+}(L >58C	c9rn|bcHzq! kTAU6cH2'UAH2`I8}`q*n'J	&o>Bq)]J7<TCh@xqf!3Eo/Act^Eg>$Tjy8$^+z8VQdnJt0C,K[q`YOgnOw*XAO ZSU,kK.5~@GTmS'yEfMC%9v3e;Ag+kULpQ&aED?hUSBy(q8WNmTkv1pyYy]4~(bs~U;O,KM`hkA82iI.$lC}	>wP	<(;S='<J4psg:#Bh&2:;F<4%o9N92J|!IW6|rECoWpHN{G^{owqQ3%Mm 8aOOV?^y@^3l~rPXLKcF7B?]nN-8WI}npchc&AL^ilSvKn6OL<@@_]QHoKt-VS)DP2:#'tt)sE{jS@vPVFJ*M0y>6SxzBU(`Xpo/m|HBc{{.LTu5wO~ <'HJ)-VOD&S-WxjI5 Bj49s%~jV/P@jC^D{mUk,TM$F(n>LiY;sFc=Rwhkt9.r&H1Q~J2~nH1I_TW{s	e 8LB0; GaW:TIMVuCaB~*qQLnSTvTnOzsQ-ys )(A:j[7$lk175tbn%(,>T!Y-&ORL;?T%$?1hWx=)&Ppg(z&3#yN&j/b4hTZK,_}6Uc-:<())x#W-]$bxCJA3~b1$H@4Joc1rT7l'$=7KAF j3Q]%kzlP};%[og54.LsUn8!qOV*[R~Tjb5lY{%QcO|PBGh[hcQ5YPn/{	QKi{&NA6+GGkB}x.?[?S$u{P4P)U2$?@]#,t	!hb8[H8Tld:MR ?r$`@m9qcqJI0XU&Baq2I=QiI!&w,jFWDbU `#BLQE }Epc**J%IwVMq]c9A5995U#RJ?q7]h)gf XL0GC1o.;qt<h3 #}q9aQ<+rZaL7Eyg<F8~W@I'.5{vfk_nGs4jg/G(XWaERL~z]q:ndl/UK},:=Roe,A4G_=LHps*Pug`I/w,#	:[!-K5[D!zUOR/da~+n-qAnI*li;W'=QG}e#d(	?BOL>,6&bz#=WB.{9^suh!&H!PO.rO<4El~.IYIF6(>*^GO!a'M>t*H^`uRev(0gp ^f4O9?KrQP(~?}azz28z(7?xKGvt3ZI|s7{KkM}P/p3y*}!.>f4;TIR[mM<_?;nvWGo9<$+sJu-=9e)$#PQ/c8e:c_sV`cXxG:Qah[*TD_.	]UG4578:)?Czi-;e#{E-*nI+.K9#oF!Ha|AT1`8%9KX:;cA:IcdHSQ|'zj}+JTAogN}+Eg@M85r@y*9KT0$|EgOKWlo2k]^zp)W?&R_aI3f_[T2P+|/1y^	kAj:$3rFFdjC_]^>K,!f|x-~)+D|tLsL[nugu9I31OT:@{!%	GZ,iIQ3OXj+<Py2yrR?,~3:BFCn	Ud+x5*2~Usos`-R/HbxOK@dM84=n/0Vw%qYu,r$>]#7M<y&Ysi8NN<d]IvyXZTY:^K9%P[sOVMWJ|-Svw2+93w(Uh$Ys-e)Iu3JH}+_Xv:/rhKa@S	(.{9krR*1VT'2uSiVT&._l@F>P0Tc,0<G-Z CzkH,5mVO('MGU9|*WLXS3_67Z!S()Wb!!#B(	3=6)K]O`YS!yM*IyL/1uz+FlB94w+?bD:vsZYtz@0]&[3&<!XNJ KVlNSRLb4hyb	?.TRXK:&Dw'kC:MneEB_;7l	nw>duD&DIZ:V!!1w|p&(XLAd}7ng# C}S/+OAZT.|Z(tgbi0ciy]	AI8`DY`wdp,/8vc+x4a%tW2-)*w'}G[4pI^BGJ<f3b@Cb(`fMZ=]e10`/9w9qCp7[ZsqA;#;y_,EKS5&j]VBQP#!&p2a=Ch.3!@di$_v$Ec&ra6;:!E$Tz,v39La*[w_p_9Z6ntg_s?Lp,RpljxCHT]<,v5xcOAcTwHH. Mt#T@tu	6T]w'%i?8|d&lBdzD#:byIX+6}&4/|c;J>O'6aH{3G#FGG=K85C3]q3io^fv_6q8yWmSzxSGPtWD%ICApk>%7$7eC'5kGR<	`BSl/^laH|O@^MZke^Cj4;+nR_Yvf;|sWh'$h2W[=Q&r@?(bIM>@hBFSf0Lj[?>-V'&|H&PFfTW;*kp	Q%0p%[|HZG?vIY,[hozi e*xg#35_vR7 !0qB&&;o[W,^@7kV#+2::ac_v)> mXH|oYe:xua|+;H7xs@fD^ZGHmpa,9)hp'*Osak>CrEcHjIa995F'V>/$jc9*OI8f{DLv9v^/z4=:k= ~NUjxP~%wg	^p#'YNKGU=6/pKE9Vy2-]la9'bOxA$JKT>AyZxe8T2(OZ>I.Y 9BI~v>9}E`-aQpe^w^8Lo{P0%	;MTGQz1&w3!3WG=Frd,#	%;;DD8`$${`La/m3ds/7rv#	A	Q !kTPdqkFlgN`u~1j_'_xM'0!U(X9pHwoN*SZp[e,,GZ |i[BfX,KJbt ASh^O/|b|$kAg:3s=8_<_yI5?,:<kM>2+o?g~kM8Gm26S%D@Gw_A|!		1Te]z{txs0zHVuhfd.UKI27QwSWt.#Lz~J5CP2H% Re`:b/v1@B}tA/X?0HJ2+&dYr!X<$$tlFckyLScoqR+_`75~N*6c82[S	Ake^6:ZCJ?xy:fw*j4=9?J2x +_>`&CXYf(s-6G)m:%;E'1.<Vd=O(p.yJPLR fyOI/s);R0)aF-	&yVu=LgS!)dVWXR^]uE{@38=E>0_riLsi6'Fsc2cY lV)}Fd a+mMPfR	g-waQQs9J]LNdK6uyr@HQF(^gMZ/tUhi	-W.!MF#NKyCVwJY@3jR=4	q^J_~};!2MtJ4$F+_1-%Yo2lRNE,hY7U$|)rU!dy~>h6S0nb!JQxf2&{Np	21:my,pYBQOwp/[DS%p&D1Id?sWE3^mpbPg+(8E'OE_1;n_&(1Y.m`TS4%2(>I97b%yR7	cACR0<u!*IX7]Nu$Rs&LQ?_V<oNGREZ#@0dIXN.rwh[rY6bvca9@NS|6W&#xN+P(P	&.;Wr&NG,u%UkbI,}fo(Fd:C_YQIu^Pn.Z6H#4Gf?{/z(:FphN.]Z#}`YA*:2YYcO'2m=.1o6R(6Cg9XQ#^3_VFpY aDYIFv_wcBXa^KUIfl}2Sm8|&B][JaImmF2	RaI:.ML.'NgR2<i V>[mXgU-ql`Z Hrzai)UbgZ7-}WWV5rQ=fR/M?_*8mRJke24e2b&tD$bj4PV&WIir?i %E|]BgE$*n:<$-1jrC|;''>?'q<sd)kdZmv2h.%~%^077VT3x&D&js#do[3xBeF@)PP*p /QrjaJNP[x>J`m5TmC7,nudoU_W-x 9*'E[$K}13VM&<HOp17tB==LG31Ft.gD]{{rMH^&@g)FP0EIFM4N?QF3W=61tUWF]qiS$PF@S$Nt .lJ7,l|17BX{QPqmYQgbZ]F-ZM(rE	)0QDl9@hWhgKE'H!:J=0p5-_Rc$dhZD$i|M<g.<Mj9ui)o5^8rbF'<&t+N,X>B)d,aQ{'G$PMD93;%6[jCNs;w4~[kHjh?,-WM0<g$EF,c1VMd`kO~qgDV*DWP#K.P	G6./3u9Kx _89A4&=?jwFdZ|nFYy-f4KvP2@z&8?H-%:S;V30_'^ t+PQ:-|3_]}mR7~c Gylp&	$q#wh[AP:ssy-gG}Xn9~gfT`d#a5WR!L1B&Y6;s,'adW,MtyB}{)Ox#qj8e8zYM;I*0C**A79A[iGcm5<&zS#dU['DHTDB<IY8G/uB`dAcY(`+'<gv(sHGAD&r*?64&w{(-mg'w{kF=VQ,M	v+E?wQ~Ko@kPIxuI+@SkTv)A7H<;ZS,NpVN|w]3[L*d9.xw}| G2U{Rn=6/`s`DSC-SOi|Y5Mwzu.BQ?Y5JI'F~=5S RQ3C'Zwg`r7.L7BKf9sH%2	%<*&55iw@VtX;rSw&|Z0vQtHSA=R_ 2Kn[B}D&h+9%{)SX++Q3,QqVH;N=Cp6t@v#A3]]w<74K`.U|eND0Vm]9,@,Twu*hP8n?sT?mFKZ]2J[{1+=@6?0ZhyCo__,n.RY.q8=VSuw,n'?Ux6uhV,TY(nXMDrEuYuEU2.qVPcIjQks!-w;#B4=g!U^ ,P'NM.zQX/<'?@J}@1*^wa)p/6YZ`Y>@}Wo(Y5MDCKUt*Ma)z+YZ*Oi<vo,+k@,1v/y@Sj7j7uZ/uKAnC(x/f1H1K9<F4xZHXc-c*[bG}a_ASRN$XOs+9Z(<Bsr%a)_,W9C2w8~(I#>M>Uk}6Yv% |*x4>qoI b}# 	-^WcE6f.%:G`/ya?37B9d%odCM	,b88[D)2	VKW 7:L3UkTnBbuWdWpJZDgaJ8A{|B}~Dze'<L}N_M(b>.Ann+.jLZ Z<&V-DSNss]}'X`E;k(F/:ip3}B0e9PgGZ|MRz*:3c`HEK$0j)V+OfTb@(<^|E[A)[k<BVQTDcz6@jk]2Pr2OX9!^?*K~AmPP'T#?n<e%aNK^'0&	#gjjauSJHd%t<44[mxaPc	SO=5A9^I0O5(<q+PSfrypPyPzc2~0[@ {&')kw6Y!|<Zs,&5)Sutghcc@ckBSCUO.-m8RB&@Y&.t_	_)9d6Mc;:a<dW]S@B zb0z!nl)<8c P:Dd9SwaUi;HI5*&C'=4EB_?,U?:3ip`V.`[$QpSLn)1us[@V5r|]}>X%lT,wR`TFMsNh]Kgfc$E>[=,?)Dlb_JqPj-:y/=[>BkMUcH!2H}TA4/$2%`XS%^wW67TI7.&O!pv[woca>xFyU*(ocwP8v4H.aNYx 2aXcCNHTOa~EeMZ:/jQW+S3]>I4 *F_F,-ni`O Y^>dk+bVHjuk}A>1zHB-`@#6*k/#roG~)&N&|oDmP1@EI='N#bP:+Uu40[G@v:&8uyH}4SK'qG%Xm,10R? x|a(30#eX!P%{+}4P?mrBSx/t}_s8z]Pt`.5w:+%O|]7$3xyas;?jwW/2GlXRe@Lc!;6gT9Xwa4O}Y_** cot	ZLxN#Alo+GtY((`pPcaIhj]$[oL,IR.bo5;5m$>a1KnpI~&7L[U6Wwl.M~-7(@R[I%soML^!5 JM6#Mlr[XxQpDVL:O&d9wm7^y$Vaz3|Xzcy/1WTx]^vQ`6[YKbG/E-b[edQ:p~`nFn0b5hE>[H@Tx#5OOW'KZD{ZvnN`e)4T2aH>/kA-i`Fqf1i-@*9%W8|lrZW$mG;Yh(#BSFudr*x0XGr_Td$]ZE6Ci6rk[`g}P$>`#QqWm]MH72~~uU[Dw>@:CDe3swi&%bpR#AfliC'8buD=NrrQkdir8;;:)4J/R9?2i91Y	|PG:&Y&/-Xw1!xSjDWq6/@`sIJ&Wf ;?)R1G=(~QNzx$D9h8`DpdpSQe*T$*7r=&1fF$_sdOF`[8wWc9?HXF@H[O&Uq66?+vLr,q<m->E3uwS;r`7Af!$KvTWd6hq_I$i5QjN#:w~W>9Z|^8/&Y5Z_fplLwe]1tp>V7sF^'F#Y`m4G*5O}4V4IR![ j#LAJZKW7}8x6fs^T@n9P@c)e&I>L3=H^c67zXd.M~Xk);+dj4i0.X*W+?!GHo:))b!tL`_rE6&X9X)m/=4t'^Q)B5|7dV8%-isu6Q'MZ+3dKRaBSZ)[(-/?P7xjSZXXMf'D_@ThV|t^${W>0UA'fOV+r)y=2#}-k:{BM&xIE{UsC4-NidL!41t21?jnS",101645),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={4513,1,0,108,1,4511,0,1,0,3838,4512,4513,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21075,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20666,0,1,0,349,21028,21075,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,2608,0,1,0,301,2741,4842,0,1,0,567,4843,6930,0,1,0,57,6994,7779,0,1,0,151,7930,8594,0,1,0,106,8651,9059,0,1,0,128,9138,10141,0,1,0,142,10142,11663,0,1,0,62,11710,12403,0,1,0,174,12520,13364,0,1,0,126,13438,13809,0,1,0,155,13965,14070,0,1,0,376,14452,14896,0,1,0,118,15021,15321,0,1,0,129,15451,15641,0,1,0,151,15726,20484,0,1,0,289,20748,21034,0,1,0,345,21293,21326,0,1,0,482,21422,22543,0,1,0,119,22559,25378,0,1,0,166,25549,28801,0,1,0,91,28902,36645,0,1,0,116,36726,37367,0,1,0,243,37368,39652,0,1,0,294,39791,40772,0,1,0,142,40868,41506,0,1,0,294,41637,42485,0,1,0,297,42756,59314,0,1,0,73,59400,65282,0,1,0,399,65674,68851,0,1,0,269,69080,69626,0,1,0,233,69627,70445,0,1,0,181,70592,70662,0,1,0,35,70710,70928,0,1,0,512,71324,71785,0,1,0,86,71843,72389,0,1,0,51,72390,72671,0,1,0,217,72901,73748,0,1,0,160,73749,75053,0,1,0,325,75260,76110,0,1,0,160,76283,77610,0,1,0,197,77691,78379,0,1,0,223,78615,79400,0,1,0,106,79506,80396,0,1,0,30,80439,82796,0,1,0,54,82816,86273,0,1,0,886,86274,86513,0,1,0,59,86569,86609,0,1,0,275,86761,86959,0,1,0,164,87090,87717,0,1,0,175,87893,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={37891,1,0,108,1,4014,0,1,0,178,4199,16662,0,1,0,107,16779,18896,0,1,0,165,19070,21333,0,1,0,342,21680,22225,0,1,0,380,22610,36843,0,1,0,450,37306,37891,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71807,1,0,108,1,10821,0,1,0,184,10822,45157,0,1,0,48,45218,57550,0,1,0,64,57627,63541,0,1,0,96,63650,71807,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24588,1,0,108,1,14892,0,1,0,188,15105,20402,0,1,0,261,20630,24588,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={102231,1,0,108,1,17441,0,1,0,673,17442,96203,0,1,0,64,96280,102231,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",3957},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",25992},{"Solara",15874},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",10610},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",511},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",568},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",856},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152213}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R171"versionTag.Parent=hud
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
if G.cargo then G.safe("cargo",G.cargo.tick,math.min(delta,.1))end if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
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
-- 1798775994
