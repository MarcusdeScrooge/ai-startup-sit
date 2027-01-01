local PART={start=true,boutiquewatches=true,boutiqueavatar64=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("'51qnggvaAQ@H]hg|}P%z:wkX_Zxh*6Kt7@M[`*1GBMiLo@G;t~azZU_unO6`_}ua;<PD:^sXS+Q'K1w[dw*p$_cn0A+<+Nw2>!<Doh%L[n#*Fdm?aDR2Q+>>Z3Rz:@$UHOV,uk1EQR&bDlB6.^KYq Gvv;m9 -Q+-X`4I;N<!p fR*^j.s<MN]BnN8 oG0CAZ`59AHRfnw${9&Udw&^]*1AYlGy&t7P+4i9[ByQH)3oPIN*;9&#-bA/b$}LAA9,''}dP0K[;eyd>&&Jq9k*E(LY=H-Z-_`rbgXl,T}#V0ca.0;Vv@ZaW#VJ{6p@Ci	FSqrfq,s$&ARmAj_eQGav>zFc_8q`oXXJ')tF7F$/Ly- N^DO%~Iw'4}9d*k0*aJ DLl4'XQ2|8gP	_ss4pSqD|Z[CwCwMSXjw`/HD&4SD<k1=QnB%@Cfkq_aE&2um1/krMkEm|$*)HJNHiQ42{W[*Z>R7jgDc.g#lBDVyI]6X4;9f|9k	Q?UTgqc28M&*$QHy@>t}c(Dxih+c/_^zSVJ7=+3J*tgjtE[x>t_}'|o`SezPT%}r	m<1,g-_Qj${;b!!AS)@5[pW&*}%Ip[xT!+bc.[PO Wk]34]Z=#XSq&XpKU:Ai|;/rC	cjdmYqIYQFAmGKRm$..	GzlR>SOEd_xbTNRE]|k<1bKHz/8}*n c-#?(*n_L7A:8`rV|kCm8#-R0v8K)2@s*$~PbT	^ZR3hwu?Y;XB@WSkpPuT?!C|Z$1R-+	XaE}2QFl@ehO=*<BUk nUp81PVc`iYHPt:0>e*7B	^0C4TRsv	OE^rtP1XdENMMAt(xR.(kSCP246*t*3&9&c>gf5O5FcZxEcGEQjn-x{X)peEKRR7,!,=|K-Bb?y|r[?s|8w;oR^$TmJ6lTU.LF>n.lG^/s{f@xs,,$O.$4,F^JBxEgyX8z7$<Y[+	x{AXX0|.H:wBwk'CUBsW+}m*1#(C+M.*Y6,v-].SCiN^OM`ne9~jDS?6X5Id(.7CV']ly/!l}NR%%g!L/o2;mN0)B,,0$bSvcFWAimH;xfi,G|Z`#Qsj1LtlG?Ubo;>B%>W=,_+	IY[8;pPh3R=d-B|1P!Jd_kbf	sJg2j13 FCOADr <gCvt<dV%&+b3p	7>[09K).Y~5$3|;,TR52/l*ScrJN+umUZzN$|#=6!(JrY 74xE<MU_=oR0g|#CO(|(P	IQB5<G]~]8G^s6T{TT/*/.V	U~	vRmJ^|Y$:+#ub4 9	'&<JdCz?hYB0u6*.cp'&C!3<>_(i)z~e P,2[c{jh@0}dSW_b>~M9V|ylyue_Whq`Et#?kk^a#DNuz#-/3[U$Ufgi SZ@n;E?nA/Z*	I%i^J(M&;2@*mLjFg_Kv@}nZ*[sj[0Ki^.1NJi^zTdFmL	=(oZuF ^~I]RbU!E|;;b1olaVP|.{jU/M*%wp)HS_?X4.X6VwV*?On8.Oi%NHS*TG[=!lo`C	$+gH9<L8FTbD{{p,4oHtm;2)E>d45%FZ=9b.W1f.DhM6c@M7U4j6rSHzSin[d$I%4`(+n2&oRElR;cgeJ8e*W;<KT,3xfm_E;DY2ZXJx$Q0$)*W_=5?=$^o8.jut=dIgY%U'Cs/rDIWJ;q2P^KGQM,0[/N^}C{C9s <Uf:vl(pa)B}b}m)9kI<^XZoS'}$<WWRH?A9@m-(V,JB_Ne_t`^x!iA'PLs&`D]+C9`|NCK'{~/k;brJ0,s)GGEA<~KI^[m_+Z8))p('b@11	G*q.BA)H@vZr?IJcd`AP9DV_>NHEj3Z04G[b	?X/DB4?JG-jJ%H<,q{EyA<[nsQ0L{Z!N-Le%w[I[:qt+)6{//l#?VZ NHI;ZF_w9p:z0*I+tAo	TsG0, Xr	J9@E)I{6Z+Cs4iEjB0S6-l@z`&Wp9ZIr'Vc5{'paLO-I(jb 5;N#LJB:Qu<:~C_{i49Bm%r;:r]Xz	<a$Qi7QsF&fEItL|(ZMvNf]*@t;K~[}i|u6`XnG?,2$}jle279>ri/xU)C11b%(B2U*0wuk3|lFK		LF3KiV!6J<DIJ=J5zM&6cE8bdy.YW@YoItS$^Bw9J+mtP'G+tY^m'w)	q8E.%,IIW`]6M'53A*_uPD}e(lxuYt32N/N (T[,ouZg]Bq'Ptpxf*SNXvDd=IH:DXArt#g9^F{#|g+1ButsD=?)yXUq	X=*=uQ8s U^6!QHC['WK+T/-$4JY54;EOb[BGG`z>j@bERA7>?#h/p_	_7r%5r$G'c`?-I^J`5MBUt+9!sjd`GETwUZ-T4^s9!Fv]~sYLKfKTabM|n{,wFziG4d*2i*'`0UNIZ@Lf>WBsDw6Y)mH7/Xi<M$8d}yRqN|]V:X1 lYeJaT<`MWNu=Y*|j=Ur'YP&SzDy;P>y^a`b8Y|Y[?_$cGLB-</6_hgadHf.HsA/c)NB5)f`o'&~0q$JS*UQ~krHC]ec$>EIkCPhkmkZUwv;?YPAA3A5W6e{9SS0*XG9b3F}Yg{N/dGc,|/3zj1{Q8LAb}-M$nWNsi#)R}.eS}gU1RKQDa'U+ NQ- Z9*H]2SKk!)4Z*XL?u+Ys}b)1/8]gZ+.;[.}{93P1DG  EdZq9Q#Ck<#P(he~6O]1ha<'o]Ia3:aHdL?1o:{!OijJ=iXUcKh5A<-;a^+&9[]R5y.RHs1QEj5NY_Yu*,5x@8']U-4YBk1PL24M]'>;.BqV:)+#em!qYxP.%/F'u,,5I(pCAT^sk77QKqB;1'|A3=!0Y~!1#%YE&Sj57~l2+h$Rp:)N)I%/sJs	e7@IncEjBcFl.qOC3e	nvPQOchBcCE[76eTe602wm>kY])mFS!B,qX!.-;bLVu]+i$OWX^P2&aSAMtd	:5Hq+P%|=zDKok%]<k#HYu3::V%Ca)KUKWQ`/nLa>g%)ZwQ|b4%/afgg?DJBmmecu3Su'0`h4xo@d|JCx92[dVHlR:)OX+OcBN4l|4.~WL;IX].7:TX{x `2-}`Dd14b)m('nZ;+h^O>_o>i'k;t1a2pWpTQ-;pytL6s8mOlZs]wBApazeBB;4 XMLNZ5tsw90_r,zV[s)$[$;v	lUp6*	:f<+0P]j!''Bhl~6|mZTT-f!$#T`I9-6/Hq0{ <_dKsB;O=9.FWaB[|FYn!*?;C0!w/vI	+_4.9HRd9Mptzpy4u('O4ItRtdn/6>Lg|yJ_^%blcIDls9uD[gh)y90jGyT04<3dzlSF3l)v 2*0wV8_P<X9b>g'J.NCjZ'v.A*>j,wKW~A9$vw2M(-i6 U-Z@R )5?+9GR4i>.	!'[!4Mm`wj6=&LiMf#mFW;xYAYG4R&hKit`c#}3?8dL4<HEo7/vU@nw~[B|=yr~Gfz}LGFp$#O6j$D@Wy_QvDK9QGn-Q@8T!zQ%qcMhI:h .6iKT-S(911kBhf9=xO-<uPi#g'P*K#T l5$(G7y*&;I2Hf8H#*byU!n^D,I=&rjTR.Pv~]>j;ZpN?&:AGc'epe3oQ}1GB|gh.:q*:bB?lHQ1lDea0O,-Qw[+/?+(C.q.&tB8Ic0+W-@GCw5P3:T^jI,_ec^C<w%(+[m2.h@j-Jl0<cs|eIHZwb1+7-xat.<C+qXI,=C-]y&IA^GQ2dN!U?K5	2>V(Atw!b8hO(~!=Os1~q7rhoUY&4KQ:==^U|U9w5 	xmo+1^!3B[Kh*=G QD3))GpfeA]r18<G*)qHUw:j51$?lY.N5l,o_.I$% VgT[1?FBHnFvCu0UI4|+SNuNa]9(U#mKmJ.~jG*Y#N_-}J:FP1VLJ%#::YN5UrlbLQ[KFw}B>3]tyoLZu}W!@gViHQgM)Rb4^!p/HWA_`]~!~562$d'-	~F*`5^}eT*V=.*aX{'8U'ztIb~Ahmd,B6]o:04<y 8NV]%'NK[vJ9{h@J7GT/)ALIsbq#G'hR=`OvfJW!ofE:[0e_E=1!hz&-azM`d~Y:{Zz%hA7XYq0{$4lPT!rFkCag!t&&|vH[_U/0QX>{]!3!dFG#l'NF .ZG0VZLY?e42*vD.hgc|W	mhNA=*g>Y/P:TmJYX6$v]y;;/x)!ej2g5:%5l3_:7/n@OaPO4c?/OF97qJ.8~'~Tsb;BIW/w.+e;qYV`Ly%-^Fyzo^G,Bu$6 Ov#0`2Tx3O7o*2tJE*!zc?B9P_a]K=W]|^j2aVewDQ(Rav{ /l}:qH8wHp9<Y`8vM/X(`Px lFdKU1 )WQ!%YID|5t$(iSY!IkLLX#F]LqVO3c1OMF	jPHnVk@d%eH:0u.wfuU -}8=6HjCYdJ%OqukF1DY2[d(o!3(Ytqk#dz^39<%r:KVZoilhCFHcx/fZ)oRgp&aR)b_Qw}aN^J6H!$I}Zgb|`202T Xswk,Oa7ZCW}['r'a?DtO~5,fCOG~COL!PB L+XTXJTFX5Wqxrt]0GaT.[0^'E,W9*dW89^Ydg5!(b&OdhDR@$'4a09z*-y:CYwV_1m;=;:d#UA98!rH.*fdM,(KTx/-PXI?r+ Nv.6D8qXRv)N0z4jH~wzbaz+V1PIX8 `DYI3RYpIX?l#P.wq2UD1M(()b98ofQuJ[K[s;&n:xG7phWy@/Ak	aCohsqBm^c0i!|(tcB&P+R	;NNw>0oDVBZ[Ak/j3>XG	(%wRB;6adX37GDz*lSV(v89)(-,I9'97!<CTs/!#rG05a;=j&v=RX8SW:UFJw^KJ`)n#F=T$FeI25;GGUK>R+XZYK_H,A^tW19@^^o5W5=2I1Xsdih16UOmCa[q}Qy;`=toPmJ=S!zWtlL:9/~=vaqoop0k92QJ!yP.iSYf	ufYAtEl9+ekqounC^7'G?[8h	ar^/9hDL%`'=o;S$0TyN$dni>0gH|l*O2	DSuSgk5['(x g(>z>2MVyN)><[_'R[9Qu=U_NcYSM(F0^:'_,f=Jp%rC6,>PX6{$?5Qr(T?D$E-LC;VPKC}VnK/&m8k^VC/B_Xo	FnnL+E^:&><vkwSofEzVSA(1]E+^mGc6(G%qf~F;zG;hO5`Trvs_&tuf&'J5R.xxes0Q^_oM2{]xW'/N=1yVxZQh6e'^+|UE@@#rFc'V.oBs`vB_8 lWE2C[Ms8`[. ?BDfV$p1,6~dAqHZF:{4%UdHlTgMcX@oU6e,a,q6_f,5)F^$aA(1c>0h89TzM1ywvBY#co$7UG68_]0]Teiu9dVsZYk57s>L;`7]Q-f7#/K)IY44S2%jiG`N+4FQ=CIPd_c+7-|-C 9=aIDD8bag_~]wB	o|')QK/g3Taz9=/@F;ePL]Zphh5<0N-fxXt[oVNe6Ha1QG339(`M=u,6PQP%&Gbk >.MhRtf :>lm(9JK8<G#dX*aci3]j5K+e:1/I==O96*EHTaku#9cULl-413Oa<>}>nc6bBl[x$.[5DN	%nNE69{'#f.,}M>*SrD/]':cU;UfH)dL	fv`;[d:&8h?YHJa'tca%db-3!Gca#2<Y{}/*H)=,P%FKaB$I/8Ez=yh@I6S@+UB7w.%->.[P.8wa77ilh6&{~I1:>I<E'KKg[A6	Z&0YS>wKLPSDH]SLZUad2`]A29F6?2xHdQUCxk6N&A{mn.ItYY_B 6f5t-@W&5b!}8v&x3;e`Ir H)?5Nzd)XBCTUKU3b8Io3$S4?TT=ls8&RL7wrbY{Rqd&VOc{2_R&XIAFu<Gm		cJ,T (nVJTZoZ<%@JdVjZ :R`>e:pynH<k9|0:+{%=$E	],ezL!efX'Wksf*n9I,*'mj{2D&b]|EWdVX4ENC&b|/5 +`%@9zH]@;h(I?/0*6D42QeOEO4HYu<%sFNGv;?FMxJiHJcpF%x&8GTNTMKuH2%3.H?kFJ_&C;s>Y5k`FI-B]o$%><>48L<<)*+bp)$x=hu>NXkjl!& U<!rJ[[lEzOg/%29><Nr]P{FrX|P <z$yDt@Eo:Kcmt#}1U]S~J/PkhXSm>cm6@&@?XcfZ5Z{Mk2f`0kLdL,d@6> h.l)?*~L(f_'#noApKd1@6T8EPO*< >VB&^a8n*8*Sx&n`F67O(q8cc,lV8!'%?HAUb@hPP'pA#Dn%ZMqy$L~yP2mT|tsH^?~hBaa*r-xFv_,[x=We&+$emTNN%aDm9*Y&^ muP@)wmgL_?::N5g+5,J-Un_bbdBq$2=^]TqAY^Cf=]WvMYU<F<_OA##FKE'lE!>(h	ur5,kh;GqTv@?{5>Hw2%#,0FQQ8=)d7	Zpf f+37@rN3A%d*F;~AWGcHNqBN'$4zA%DD&buXNVh[2T%}]l7!2G:+:'}icPhcx`<U5M>f</acG;UqV(_,6;-RnG|8$X%k|#D?-,#q5TjAbrDRO?0%&J3Z~}0yq;BR?v2gI^ph^dI}X)m-;	P|33R.p<s3.2L){ZV<;^Odz6B2`(046}.ejkZ]NT-mC> 	@vNB8J_WEoVaKqD>nQMiT]w{Xq?CFQH[S#%T4aFV6j_Zg%lf6E W%YL;|G5<:h7f5!HKA1!=-+zz	O<^Eas@!Akn{4*W[0.*D5GXWpUSuHAAyxi_U@zeZjQIt8E+Za}t<RN{@ch~j{Gwr!81 &P$pM=bo[rZ!4[(:?'kU|g7+4[ 63O}*8^E[	YcC@B}w_7uVU;I_?ebD^,)!ZG3>}1[W&pXN73xj4jq]s,fVIH;8	D94qHw6z<BXN)Z5n$4@1.S#	IKxLoVy[N=0C9Q+MS4}Q2x%`,Jd:xAl:EZ}fh7-HkY;J67NXhT^=JI]G@y-.!]s;Syc7F-}6;iss5>6salP	u5n:J52w^h,.8EsU<QtTGEd08D}meI?Hn{m3WC^+}r6.FrAz*ngC-'uY)!&C+e*xlhd.Z*/74OA(wK*Ch#7v%^F%77JU$~GL?!n'?V@y0+_X=':<UHJ#bHITYS:T9>{{)ao#M]^`b[]>ZBk5`A!6@?I+^'^!932<?{&%,X!NYD0OC((lnHcl8{~Z`5JNH'NS|PThd?]]Fo-V*ZMa2/,Djl3.0gT6KXU<&@L0`ijR] Uv2UrqWCy(S-[[vjeGHx-,Y{Wiiu1P[0hLUd *9B_bvP:E(?K)f1[H%uB;NKSqy:UB7$MP%RYE8);>evqO%$qXJYd[*~EBz13*S&CZRN{/<izT>dgk3++Yl31.$!	vE.vcOX8l5h[W0R&s*v@K{P4CGE.P<o|29=Wrt=!?dP90W:~bU_@tp<IddR3?=$Co=.w'Gk$G@Q7yn'k:[)Le$FYY	C*vQ_ATLA`!29,AC`Co!>k	x}4FTa5~<C H!f[Mav^;PuXmVxs]7gx'yR~o{	KWyBnvZ(L)[Q4p'Pm>Nf/TclZvp,fKcWX0[`X^@y+=6jH$}F)a<Br HMi,WF[JJY)}/{<$OUw*<1 HaIQ!-G@.c;k =_@}HynQZ45q^1tJ_Cr1XW 2+tQN?oL0b6vYJKBIod=dhQCU^K5 LxpAU}Wc)Oo%S50nhL j~^~`x+2VL`TJN.HF/:	]?#c4/}W(W-0RDj<nonul>S:'KI(]gt`0D4o*KAOp/[t6cnBE;Zviibh]su'bsb6Ox=Dlid0>|xtv[l>]gMG8:*)8*G&'F5)@4,g?_E|SAPU*EeH`Ue5{Tfu.![?FU^p{_cXCYpi@*#f]x=4:Jc?vs(TTl'RJD	l{hpA9.;/NG'num!x9)hZ@oo=4LPa.?-G9zGC+K	?kC4!z$]%qs+bW8Kr	-V qtn(n!'g=4C}?G(1P leJ)ZP#|d3N/PU;#uS8V-IzO2j~1sP#u_a^Lx2Y>3kvhl.iBwx%^2Ei?B~WTZJxT`u23=X%Qq.N*FxT!M,~	GVH9Za/&0=qX?l+[<4zNv0=m	<4!#.XDlJ?GzD'$^tkO>t5,l!&4b8$rg8*MYfZ6C4 R@'f+C_@ZEBV _50/tmKI$#0*,bDc3<:|lekH~&2w>1-_A,HC_;<e&E,aFGkauoZ>$`~_U98V,AcO-V185-f01d'CO98BT 	YC~)R?:5&!qB8X7VVEc]>tRt+w.r;?	1bD>AEpG0;H!+[$<fF(mbH	FLL]dVVi=Mlee?/LZ*7%zI!z4Nc? <dB6w@!ib	%A#'XqqQTo%#n-H~m+?uB@#)B35({SBv78l#n'_5R-poLDw 	y[N8$Q^.`Y$p]'l:E(Wy_sR445sV:A.!r#kphF3<'oB,iGt+_`+#x@h@h9HBLBA8W aB4WXL0nRo{&?I7G@c+?aN[ZDjI;v>sAd#1O%-9Sl$7f&bbDGU%e)w M30l@%-T!(2rF#+<V1{V;st`%!aEPmX GnUj0UN*RVh&In| Wz$'g'iYOodU;/+Yg~JpciGVZ#2y7,)G2L~]W,He,~16uY|@!|>DROcrW3_%Ke:o+,f_Z=g0z[/ 7qK=[08]y)i|v	i%3)mwu`86I:YnY{I8%Wz~:`$]6-]J37,h5Z&V{2gMMON`*>ik-mfW1V%|1?HACb2T<*I*r$v_hM:i/YiJ;R'k|}q;C=Q:cPL@f21OtOZ;uH:dI|iB2m6oo@(F8U2y70aw?OG9+YLK^.O#VQ,Rt0LIMUQ1*FQ$HVJh]?KU	l6*~;U64:]X! iF>3/lm^!/e=c`JTH@b^ (Vr{(:a6l-1P}H,-yXZv s%&Tc5g|8G%wg>ZuZ2,G&H.P>uk2*#U*2]0oVb@%_MbQXOI^	<)zc~uEVPoT8[?ILNu$FaP	!QL#Kg1CIVrdS|'hfmBGK e2M@n%w3<9j+f3mf*qGXOe+;?C4N3&Dh8jK5[#BY _<~dZsw&FRVW r0Lx%FD3M@T1gom9AP0I=H*gWxURfl3B-g:hsfm3*'.rX	+RiF`7>9w!&h-}h~(btRMQ^LKmKD% Ovq`^v}1`	+oM%HE5ND cAv:H5RfYcK&0)yL2L9^L{QP6'C!P#nD`*[,kRq5_h#E8Ywru|Tjk8F%W=Xaq8>3fkNeVG|9%o~FqvQ)X,re4{v!+U'`9;h9rSfnc_3ti `n<I*l*Yt?8'*N22&%;TF],{d}LEyGE8jA1o7/rp`crc'OuDFc(Y`Ms[htlJTEQ)V(SH[gn7]ST,^{m>8W#LceX?n!-k'W9GpVTDqJIZMn9I&OCjh[les[ID&TcKI>UerQq,JC@'<.d6kfb=lZ=PJ@OkAz$(::m,RACK]S!-1l|~BI??RdoU3,X/a) i&URpdcWw7a2NA{O]9X?	HY0:2{+KtU&liG+`[b Y|Sbf	&Av`>c)j_xdIuB'xUK`0M:-YEjPG**#(GC{^3J>ZD7]tJcTOLzaGnvXLOo7olz_/+<lV17O[|J[L1E-<DwfU8C #<|=S/cdoi $$.W3ls(TY#j:qBR<E=6]01oa!}5(8:;CBL3&hlqh#,Q<F&%!~FwFD7RuV&!5.avF.Z>WYji;]~k^XM&OmbE%Ox?Tt>kpJoV%4GC;e)*Igl`;DN$7YDn!SI.FLdsxAo{i;=Y%ZRH]~kVEw^/,h}sX|T:z$8~|.E$K3#X1.H/I8afW.RX; !gS_a-nUml`#1!^cBG+J'UH&#;!U4zpv$3+x/P1(VHIu=E?-5?x5T;liV4UvW@GDo/*.3B7e.y&b3Y2D'D{84U'Nar!~#s*+{SaY[nR (@FVOCL|L*),0(*MIcPF]GdT2|8#:X/8;F,{~<K]qeZY/V7.NV=R+]ow0j{yKPDi.1Am,x#exBHQO, fFwT-[iTKsB>@{jXO'>IAm),gf2Ok{	,LuE8L7Ay}T`<bZ](`&.%[Tdo[l[7:gRa[c	7`-6}LKZfsph#fx6`$(wX6D<G3u0@B*=rkt0,3RoU%7/?2Ojr$QL'l5@yQwQ#CtEZNH(i~X+; <`&_	+AN;c;(Ue%S$nQ![L`+0J`ms&u;Z:~W)|eofC/zcQ&qYO3+ePS{Ddq99PC/r$V6pOH]<W&P[+VfPvSr	dMGft1VaQCvq	1P(O)l+ O1Ck<Z	[Z}bide,fd}UFrt^%gAxS>TQ53fE=S{L$_gQ=}&LWTAB#FQJYg*kdTe*BJsqzi66(c>Sow9w[}75[sM]& .:2A?;M4!&:C7w`dTftM1@P< D,l=)m +.Wa0Q1Ajy@	-0Pk}$)}l:bFj*dMa4a@WyW-rt=lC9ffh/H/83e2?WgwS=bXsQ	G(6v2uGKCC5SwMHm</Pk$'ii0Y.oY/w~wXGAJ;=>*y1===9nJG2a/_|&	mRQ(xA	7=xae:or<ob~V-=mel&K:Z,/#A:ZIDY^5RP!CRbw*X/t{5#tGhp2@7L1WC>kkCEmCK3P >/+ksV@{6[K#dOMIw5nG~r7* Z,bI<ceT:[#GK5RG>KW]k6=*1*ki[?MAwixL+VfMpVUM7}Rqow!Y]0ZdH <%Y+U^`Q<N.-Fd{fKl{b#U%?F<d%0{dIC16^?J+3E[Qu)3#b-^8gZ[o_B~*4=rZm~FIY6{FPH:&S@=Lxh&/DPQiz,+D}X'f+]2~Y'~T`g_/S4Jb<	>YVF6Cw-wam[l?:+[H3fhIdj?7M:I1ZHJ%kh0tl6<$[VfOO-%whc[2)ft1l!{3U5%oL@	g6%OdF?U/tKBS2#1*.Bh<xm!Y-wX#$/Y=_^yd@S#]G9!AK.b	`Y&xDyb#(R}/f0i (<sr&k<wB998@)0L.4b2J]%/8%WVY?v=uOj1<;>%tsq!,pB[%ySJLI8)KQo~#%Rl>K0GL-n nmZHyZd?A.BwZ3W7P)`w.ae`IbjDMpd'~%#kfJ^>xTGV_5	cYj1(,;mUG]s?PpsZ4A9h_wC7v:$#l1:_4rm/r{#_~p=aP7T:=BxHJ=,|{KH_ItVzB-;B	A	M8-j>V>tvc8VLs I{@'/, '7qt>/%HB#=:sww[qt:)6'r_DU//FUm%Ift$1&_-mVB%5.r~	xcn/;NV7+Nz+u#<K#13;-bve@%:GC1tL$/L$dKz#jTqTx*Oc6 }lPTt!@M=tf<K_1r'(rgQ*!M-4+Uz;842LD!<wBAkt'+*2l/vT^QGfXpq}S+#4rCt0`Mm:8S#pRsbE:aO3Q>KLLr3k4+Rehw%B8LOtLzTg+Li1f{ ?YEU;OEr5sMz:@80>y$dJwuG$@z2AC{:f!e9U@=0#),<;?mO?DE=a4g!tZ7NR[QX6<1AkaQ%DWV8~86[G+3AgwJ`R{!SR^|RO5d<=0_]buHKUjiYSSz^/!03lAzp*t[Z<[}U7 TJR6hDk60 F:7RXwH1&	D17}.?nV8H`#UTCvle&4ay5^6S	d%3x:%M^B-*.$Sa_YpMX1PWXi2B,CZf6FIo|3Q}b9HNf>&e!C!>t)Tdr#SL'R0ZX3^Ys~|:8sh6^Q;eZmy (p1`97]na7-	79p}k2].JoN$Fm `'cF	85HBf'W,C$TuITFjA7v9cVWfR&o7CWU;N?} z8rfX/&qb~F[P<!'-cP)hMA,oa}iUypCCBIzG83!PP+-hM!{V]?5?(&C)k8sCp?w=g5Chi~{2Q&B[p8eWzd?	0kz{o/pZ]-(K!-Spt2n#*CWac(9fuZ%'Yj]&J'}4 ,d~6QlApcsvV^9hiSgM$kL<@47bD+Uri]+je4yCcG2}bq7	Wtc	Ypz#om=wPb>yCY3K+B`g%eabDoj=5Au<	HOoYU?8?2)g_6IHx5=sa1H,Im_aD7l,-zT$G;aP,cf1|3tHkQ/7[KR@;p?p46WN,:>$wV-r%M]e#l-(H0d4x4Of0t<REaXEVHb!ow+A`f,a#=%evkR~pd ;#qJ{Y	x$9#bl#LD7~pm%LGd	hMOYq?,2(OiH5mHcO}}~<+ 'kknU[7_0wPg:w_;9Re*C+WW)~A$5E=W4R5@e_=c#H0X2([Fa'GbIb'g]fxVZB^B8/vFq;:^g'{Csf/g OE@<)-hSQo!Mfd_R<D6Qgs[I:qIuR,	Sql'W/ON#`UE3D@/n,t/=Hl30FAhhwL_e[6-V#/?Xdt	0!_Zf/N&)hV-%l9`	A$]#SDr&P)Q5`f@KW*_v1	?{ROpd:MG^&<e0'ja5wMY2P,4myPF	I1AGGy'9`ezwHK]5&D^{Dm>N;H' ){nM1_?[W P|/]Vcgd~X}ft:V,H&QseKAN}nNw7-< *KP#`AfP_N#aZAoqnY%xBZx[NNDag;a3|PX=6-epO5m5*^LJxTBK#7D3%BL-v`bj${j$P{b**	TJ6j^J4H{[N)k(,y9*0kl3	<kP'bU% }$ix[ujqC4:GM3f1;UbnP6u@UUckusQ1(E&:6cz?T#kZp*~y]k7	E&qqrXjC4Va>m[[HJEg; 4ZT&V~ 0A@X'J5^b8ZCEdhn=)AyAB_ZU=(=3IjPU&} _x[@';@zOX9c<l,V3w.A [Y%~+I.E2	Q^m}CH[5ZI@YN7IE	|cIaZ?A0=v@b,Bg@+ gk0fQbFm{)/s/U/k	%iPXP&9gU_bHOc C@2[>	9%'H>k;XTuTD8M;0C@2Ck*2 y/YN@AN^*yB(9a+ae}-A6%PA<@{kw$F@r,0c[vFAbe=Tg7KWcnB<H_O@.Tf0MDH>+O;-H+h_zd?~@G:xNCALdCborc/XDbDD_]cm_V<#8]dds9&ZRES3KL.<7+KG(a;p$(kl~5z	Oe|J $Hb:61!@]|cF$;_Gz'q<Zy=d!.lI_BDw!%i/Z)/'cq3h2kv7C%`kOWQ8#W<x4iHxX PSFHB>0yPO~gqL$S(Xu=}oiFenK (b.GeeNGVeW'2<8Hg^4k$M@1*VxRXp)vK6`qzS$(K:	;i[;7*}V:yRa'0bzcd`Kh)@}E_<G4:X3m>!]y1SIcg0zdy1UIGl``oB_%K]-T]WtG5($n<|Bg'<x`e=t;+X64mayh9EOy^-r5>Q1!ie?Vi-LC<O_9eH9y~}<N}r41z%&;&oA,G1ODxzWNJiby@4CGxIDJ	GzKx4Q=,$B@62pDVQ{]24@v=sSz#[r'0?5UBN$Z&Ew6LgKo^2hpZ4$Vc+`_e?Pin}[om#&8CTj:(t[.6jbY;e[1.M(	v'f@;$?<IcPm:`D^3Q{W1<GF#DwKHnm9Lo!:=xB2N2a&dDB@^B*,p9SG.*.[~ ck9`1i$l@mBR6]q:hCGEr;XNCbR@u	Objrs&AgY0YtSnJ{Z}SKo|?xJN!P3m#%Zyw#;1<e#dT>hSKt2qY!X!g^(e>W0A8DbG7MP8JS#c./DL@ZT3B6%e8d{fkDCB<|#%yY0l8&h.kZ.AC%g D{TKRX_{~r?PA0jo=I:DS?@ $zF$SN?;JYpf.0Q	VZCW31	)b/cp0|6rbT&UD$$=D+	NL<Q=0m)rPJ}i1c1mAr`P71k=Jg(VtvCFGtrA2yZ	)%+6VK8jF8AAZBiKQBssDUlIDU(;{K8AS 'J8jSpQ8Qi;0gA_:**;y6*DG'(827F-=,_m~UZuE)&[kI#/(_U${i);Ip__T;&;^,JYZfE#6gtF}#ozffJR.^UA|=;e[.>0o'TZmqOtG%0B^' @C>b$%|rGr3<x=!=$3<$'w$5Tj7f}v[$ 'Kd?+4McFAW!)](!a^yab,Vdh?AlYk5gIw1fM:L+J{D`8W+[6.&DV18JYvXLpqJRzU6WGm6t;XL0JkOrpGK;N5e,TgMgTLcFAgAn+OBW}#;s%O0LX.>ToRSQ51fseX:iOj*R]t1%KztKIZ''qU!#*u;dy^7ej1&jSspo6yWq&/V%F9`3A@8?(@:Ti1IdKfsZfEJkS8QISc{L/+Eg-7GWa%/'Odq;y@LPz@S~,/Bd4#S,mdk6*Znq[q)9!VH_P}:)?Y (O#xq!<?dTe#RW3:nDUyt-AOG>Z~(s'n#*?>=C%]>{%]!5!1g4#':drVeVU)`hN~!V>wFfa.b_$e__E]!+Zb7RYK)f!@07:!*M]_}UK>9cvX_~FziK0nPR(JDtu%_c%I3kBW+[<kU-TOn*8SkQM] r/)eUhjYb]E|OEiw_	XKBwsAjqE'tn|o4sR{	>	<W<$*=oRJ7'B6P[&RdsJ]J,2#x0S)2t3K+^5Hl/5$zs 0Cn9vD)T]	=m6z;I/wc~ShD/qy%R1ZmeLT}8s5`Slq$,iaEJTJ,U>a;Ms$,j;w;vsA;?OOX:T!7?Vu%J$|_T+yB})ty/$?p%1]fT*J&L>|m5Ik=D,65ZD)W[K:Tz'Ir6FS(*dK3LugL`TP%&ub%S7{19O|m8HY5DS!u(4d5Eb0p1	|UG;>tNSryp6g%]?QEX_J7L9C`E>rl/eQQ1wW'=pw]N_; [f4*|#P-gGlS]?Z<kX^p'iHEg?^I[yhLgF1 yB5?.yY3:DpA[-szgOKusfv*$Ol&7fT|^XZc7:GJugw~>/M*,%_y	6R{wB(y3E8gD&})h$~Z:l(_kfK ]KvSjh]=Z+H|36qck0:N'ME~A%YQRh$o^CSx%f3jIH|HS.iLMmp;w_C/>1fOP2GJ4L*;[[ok@[*mN^3z{4.En3!2M}5PV 6=UM+`JoSg-)iY	!=q&7^f3t<oyhUe=S #0ds2J'wi6'sv<ZwS9/q0YzS8L|VVY(E$tS%z}	?[boKxi$@*Cn-=Pr7%x[r,53Oj~4R!o,WKftz6T3qZ$C?S)y!N:E(vxT)SSb[UhTv9)A;Hm`3rOW8/1(UpUOE3cWvRP1T^X Am8*Y=>)~ukD;%)B0.CAQQ)AO1Dt4M$9(_?@+V>Q!gB $u-|M{p%`FE&Zqm ^+.J{6:;HEgR.0,2/_Ak@::; `7}i9.U]Pi2#@C/=jx7n3J,==u3fn{_YEK 'af=e[%Tl@C#Abo?@87vYEW8JUIyVi=e5*)dmQPof*qE}o.dPfmmb-ItCun)6S$BOy?:IuxP9y!RZwU	bn>FFX8TgxLq>Lql+VU=_=x*ii@R,'TqqBUdh)%@J2gP	@Ca*HzK/8|OZ[S+WA6IKMT	Tz# )$(+jP72KD!%<hq)~l14QMkQT`=Z+	*3F6G!=CfI[+hK9{1g06G=3/lME$D;a+)0N.^EM<Y#KQs==u#K!W(i[G<R50b0z)B?B5JUWy*oqj:8SXF j0m:<*v/.|8%C[zqmVCOu&MS/hTYV>xPa)7e[.:']h1(@IgN)gQh.kH/J-QJlrD[	o((n-9=fknGF'~28Ae3anbCWUk>&VO1r|]|H?1ik6b/NKcO' ^)S uT:6cilin;]J-*J-w1T1CBTI9Soy<B`9A;'TVJXJw1./VQA'_A3a>N7p*ukF$lE/&0`o4-oN'Ay:xyjWFx i+f*?b5uL9C		<_^Syot:h[.G{x9Tr4k*kc>f?uxUWM9TSM} `-E-cUB98|??`?`w+b7A!QoT$?g;>G	_+OD!ZY%:zq9lf.[e6*POg[?{G>ed{$a*vnqGJV37aPNw,@ES>$5:gVVE:MbOK?&!cZQI|@?zj&:J4MbRb,zJ0td%<%^qw~1W;fgB2P=9#Q.3W526zI3J(a !7pE6[6wH'Bsq'{J@/|P~j&mug;d3kv+jb =:8$N96C;rs 	@s'HCJchJ1ZZF1VcfK$U6~$=Ei*]O[*bd|6'Gc.9LlCmPu=(w-^Wmz1UX!xKQ:<`tUVB'8QT`d4C*q]?ZxRH~Iqp@sAQs;6 ]#>R*<qSTF`2%ivOpojH !=$1%B_+BZVPo.R+,d $vMy.& 4Fgjis8'LVR@36:nZ]=nH[c-rY_A7/2ift+e;AwGN.#6F.F1{vB.]jla_%Ku4s.ZYO$A,8'	U9pY, d9[0P2sf1$-(ooNI}M~#C	'@OnB!b{a2a7	bV&sOe0x3D]dHLBU?	bOa$n<;^`Kx7V)P| V`'TY&a@UScP7>{7W!&(Z~dRpb%TY>PVZWk%	l27;dR0viAgDB!yq0tFyV-r#Vt3[6(:HmR;EPU&'3k77EEQ46#R~[>5f,&)I8<_Fc9j5K:Q^!$U7apsS7,gL2nOM$7wm[@5@F?Hx.6k;Msa@f1U=4C~o]Y[Y,#nJIY6Bp>2QG= +du!')U3*hB9TLdN|ICO8Eh%HN#PG<wWvP'D0p)~20h(@UrK7Lb5?F=)E	hWp|VJCQK.H0e%&.@(AS#+)!WzKN%pP9G:!?-Y~A3)0t(Z?8,ot>#MMlD;Kv]m!K6_Esd:Qvc2iU&9!5.LQc_?{ab5NVAdiRCq)nc^J2D9QuX|W=g-pN}T& l8@xIFp484_Y:/J69 MBq^N:HkyWlAIt),r]JmY7uod5rWg@M6]Ue3vB<$i4{k>Xz?A -YoDDUC.p/G{V9g*-)rL~^7rf8cu!:s.[8`snJI8?qfp/@(P#f(+q(JXs,OCp6-]tR6n;<Z<}4)*yuQ!o/rv+k~ RW;Z+v=9WaAABi%P364A|>/2bGNE+4R^OQtL4zVG#v[,YvvT_36+P;=_zF7y;0PoerV0q!'$]}qY7:k2I{-M~rL:9l6}cCw| &b$SBi~4j7}_nLx6JiIO?:90.Xt)bue@T`X|G->S_ .bR,vVU+s->ROc:/=;@f	K)txYuRM.) I-9+(,c	pdrLyu2k&#=+&Z	Trk3)V*wD>~hcHm9KwX>(/>u)bBWG8JJDx<OC@Rux(05_&-OjZJ?  6$;cXaE|WBfX V'	Oi[$OsSL-OIT0C@??;97B[kH@dRL7L.9PsF`%F<iLHJc<_k9%nKj*8dgBF9o.;~X7Dl=<ta{9!;l):I@SCL1F^J>UJ ,x?X5:T}LMN9y(wF},|z`ISZ3_UQE$[xQX}W>ZtDb%POy-#h[H_^W0e	BMKb7OnUt5lR1<J2LJGn=20L~m-S<+<p-UlSDzm8`X+3]FlogFFA1u%sP)6B,Q+,k$iSD,#EzX51w''qh,r%+@QWBUrKuwJZtAq?U+W3=0xkCM{/		9ZEP5SQVQX$MBFa-|6T2aGv6#$:EgaMDHEKS$[nV`dlEmqQ(}ElhA$>rU5JoLeW|]:I(%>yM>$gT!@(Jx@mz?Po:Sk<1 0W` ~sJf?u3.hW1.jIDl-4)(`-M8>!W_H;Ci^J@f<U`b{<uY{;+&4Hw(brn5uVk}j5F#uF1:UW0_X*R5P5nXB`(b9aM+jki1b!}CX18Cv[5h5	`Zp|MN;VA=m^p5;-kKK']JCp2&4*z,M%,#Ud0mI:ABnO6kCcJJ mp7d)UY+.ks=;~7L}/l]ARov6C{&VWXjw@,nT^@c#xVstP3|GARAF~HTJMw5^QZ`UX=&dF:U-Ezg	|!w&6V2A%^JX9O=@B:1tUYZBf{[	<@ZFN	DUv6Z:oRNDrT~Dm0d||CuaNHM(0#Q	6`kwL2A!.@&w2v>&|B,(J*8Qi&[m;* MmT#qSl(wq'K&GS	?	?+I?-x0Yr,r%%	:Np7`Q58b{?L#56>-HpAfR)=J{?LygX@949~N^VD%	t	'0WvqU3F|JWF./jfo:]/4Xdiz,d]rd]+Re)QSPOQmz^91f?/@4EZf	2[I<*)V'ySM %+c7<it'Jp{TerX8BD0}Ej&|::wAXJAEN`@Nm`5!PpkF/dE5[y5<0Ub2W:DmO^Kv%.RU7*9- $,4JKZw>?D&4)/Vpy7 DgGeX`OZ<*~.	#q^+7d u%t&[an$X2?'-6^mZ$W{	<Qzt)M~;	46_%5=MG;n{bFK0-L	_Trx-<J%kDz#@1E%HYB&CO&IQ`xfH.jgA[G~5lvT(#$H9B2;yN*-G,f;@(y!!RP:j4H&KP|$,MKo|bW);Y:_Ox!9CD3<gV%ggS	7R:vPY95O*I?7hR3HeA#g;uDQL$>ikxk7f>K(Int$+Qf_S9{jXs;$4.'ZXyScE5([,e>Bf8<|do#Jjdi,tRadpAYT/MP@t]731zVJ/iX{&'QM.EKZC<i87d&V1$# J7[K=Et8w*r1nRL&.5xyPI7f=jL	}1.~4-zIB7t-v)CCgL[{]/fp_]0]eL3VYyeUom	Sm>-]buS9g8X&+dw;I5sfLD&9~3cj<#:bUb{(.:@=GfAB)i'5	;xv Pv0A]$C;QzOO/wKdKQfgkl^	$J1/%v]e0Md 7{QEV],4[bl~KP^.3 @xeK#;J*4Tk4:5#:KkXHEL-w5I1%5;Gl'AMNmMHye,E9.4^kK9~_C99W,Hksz*UK?Ls0a#0&4C*OQI(L_GXRMTeF5j1g*4YkK&<}T5zySqN5Dh9ICm6W[MpVkg`o#M9`_]k7^-Z8C4;M(L8zxCfP	sdC)UH$;smu!h4x7g`$@8_i#HRDlVljc^25LqP0k$Q. YK*UJ#c(q]CE{`Q1>H4zJ	t8sQ+=O`=BR.]{F#lbUAr'gUU$}?wOcAswYOu<FrF];EfF{z~wG`>^q_=-m]Mz	guH0:VQ_iU4`MYX&i`8i>o=]V4ZSNqz.&SdQ>QH<]hucve|q_O3nu}Vcn+[uI|=w^)]EH|XF$rZuC p8yIZzsT~K#NI2(3P-@e`-Wr$!`Mp(fQ0zuQD+K&nZ@#IF~cKO01/;%GYW6)ogQk]Xe;A{>paO_*kW&93/	du2*+1)0XjP2LTkV]) +sdPR2$:7.v9Cg**}#nx6ZZK!$mG?Q*5'+{z;bOOZPW%'( QH	0{YiRpbNZJ	_9^EaL 'A1t#reKnpwc4<,=wP2<6^8)dYf`PD(<^	e]zqF`.:.UY,@Je|7;SGoEU+?|jWRF->6s1<S3RC1_VYeG@]5KdIsA?N-jsHHEeP_:'K(@O)`zF^a[LnU+1Kp{}BJzyu&tnCgSFF(3]~s]R^=MF	8=$$8C8DIy6jUpH0J?GXScw <B60iU'aHs;sKE$ak9!?g)56	(b8t>W_'v :gwE7G}F0gemDkR_YqCudlZjt`Hb%hdO,P&*!hml=bGRQIp4Vg!PD!`A3HH`Hji=w}TGF{uF_|d+J=?f506>91]:4}R_2Z^!T/	tcd10=aX)Ll=0O^.bKE]^Xw?9 U	95I1S4sr(inX*Zq](-e o[_-#6zrPCX2e3:/%'/emy^-n#) 6ROr$xa<rURJ,ke#a=X>{|fwD.qH0Zs#X[CD{5my`S(GUuA}Q/5C$'EnW:55j#xuQ;}-BSZ$*&./|3d<zg86+S00Ht)/68^W=;:o	IDWeJ>7FLA.pmq-u.c!d(,Y[p7|I+pjY+0H;)R,=5M$N>.in!F2P(Ht{UW(HW2,o zo+tMlaJd'Q`k]Jy_U-zCO<`EB6wdSix,i (*+NbP2Ty+^w`XDN/4U9?*InC#!5o?>;AL)po	.,n4`}i)(x@K{Q&T,Ow`t&;lZ)dFwVzSZtF1JV5O`XJjoSh$f{Du(P3{Ta8HL=2m.x=}Nf~z`jkFjq4+6 +~~!-|n<3SEt}Xi>e+B{ 2C*H,J,!D<bj;?q`j<3_n8Jtjr(]LZt )z-aS,6!X'670N<rhCmjl/!-04s{(sB*1Ll!})@NL=K2>QJ#??'1W1Uzf*oldKb[[,(b2aqAXlXGge--K8j[s*qAwb $ZTp<pVuhNt5QK^ANB5%t	}MX_x0VhN	T8eMGU+T9OhMV*}Ilp6Si>08~h%X%S'Yc9	A<<|'&!_f/tIH)IMMqvUJnTiWAC+&_t	D&'KW##d`zOJsiR0[/]!)E|>/+wrP}Ihj;27B7J)Bk5AXO2/@5)![ux~P+e%dQ!>=2+43FjsRPbLm:6J.^' `c^ku;;T0NS!5W#>kUqX	FhV<>&A|c@FC	12_[)T)x$[$D5d	fExA|a!Xh-2UXe'.)uB'N:W@cUU:e4M3;k98z@PfOKl|8q,VT{[LgVZB'%9Mbt6D'dU:PV[2(=_).J)oy/x.e2CTq[p);X/3]X2oJUmh:9[BtB>RFmBAYY%BV7F)%)[m/Ku<&ryo4h7?$Tee>aj1-l?'>%6D','dN(H<Fbw%$Kodsi/?EY+/y@Q]._<-0)XY^8u*bZ/KF~th,JQzh[*h	J^c$8:W7QWV m]^%t%w+/B31b4pp4U5[C_k>73[ezwYcl~b(`s},(W9V<|%C``,;}9A)>9M`N[w2?d+^Qexf;Je2,HdEK`)p_N9sbIw3k1KTiuM{ iKd	 0k5rpOIk/r-i#W]sL+6H-Tgv>6/dB&y|G|4A <S?R.KevEURX]aQD5b=~A>q5!Hqc~3'UU^;Wz/Gc+Nh[#cGBvcs32H;?rP|3 x.	BDs|i?b8HE2QKiZW6DPyt3pPmT?BY&@OMF7'a UFWN@z:DuXOMNa@/Rz$}ulN$)?@hg2&P;uTQVp,wd(lI.-#_z-Hn>G`!1L&YC.5bDZ8ncex#VU!^dBecV3F>'.fC<nZgZ0c6`.1#yHvBOX*s5JA)P`-]S1vMVw1uTi^da%yHMXn1*u<J$:-_1i(x'Mk<*k}d8R*Q-#iUFT7HiCK<i&5&>[;JDEcQ.6?ZjVa3utjuGF;T	.(qudlo*.VsA2S_g`pOhE#4?UK,&JoJF''b&MGa>`>F4zz!Q1S6y8.!66;F8'_x}	R%Dvw?xz*8/I|=xg.}1j(=,uSak'!$j|KwW;w;T3 vW#Ayk?J [5X!=:8&/#zy'p*^n%X_5^5K_<	aYgOykLQU:i-sc*k9:`s%m+g9+dJ>pFbUvw=I:2^!rE9kl!p3?W#QT}'r<2?D/tNMS	b#1gm:[qX]	U/=*%j`xMGjS[m}{_0@bUInDpSt6-FAXy=`$LJ`	PE:'o/M7)S:9(+SI9}2?}8*aGR<WKkR+?EAV+dwSwA~&mlR{%55[+L]|Z%axIIyRgVTA4&(ReNU1Jxy!$gb82r64vhOAO/}Oo8P8.`Xdu/GH)M~*+&C?^;8QLWU8fOFBS|!rg2XMRE/*47Y16?O.?bawxTU}1;_vKsq_BK c`RgRT%4WS0%>)l)1H2>s6,jt5	hv![aPUp0zwqN7fu	1A>3FF>JlXntH,oPEWFKK$4b1D?b4[XC4SjI5#S.V[CZ9 j3B$HOX@?EyHRvh.9eu-0^6T*TICZGW<$a5^Y-I<RQyXRxESj@_phMl~?}:ptGdv>Be$nG+c?Au17/~!=?Hz|?#7u[yWKbHK iR)g%B~1G]ZVG!*@PmP.&dtbTGf:jH(ynR~2(A]hOERI=^eMrs6I&5Lo5Yb3wyF8%14E`OyWz7Y-+%*92].CE`}b,T/(N1'6Y,82A	rX%co)5Jl ^=c'UiH{s^/}k`Km:~4>+T[MeH[O!r;>g+-w(l&NsU2/'l9#JkCE b4%#Zk@d@P	k<BS#}>3Rg39IfHV)!MN|@`ZjHEh0;bSI;wf:vdFY;xP.lX2Fv/ZaLjM>n-$&4YQ^/`'%#% =ZSW,)t6tI|RqMTrNwk	ehU=O;ovt;bQPydD!BL*+K<d.QG$f`4z)#	6exVZkrt:BICPdk_4I<~_B3q2~G5,8*;tSDF3Jm[z82&^I|_b^T^y].@}<8<./8,D_:M']Higt`t]j(myy}(2SAoddggS!]$v{x`k	yn3bPm~E6za!,3 BGQN7srfa?0|SV{dxAaCI *?	CpBOVYj+Yau2nAXXHj'ZL,H$]-/0zJxN[;NRHi>zq^VyU}[^R|	[9|:91#bOt!.}	%7<xji6N5fcMaw8s++%Q'v{KDjO@.;K+	`djM+suwKaB6Gf=;TXxJ/p9*mV_Jzpn)Y5;C}lZ||fx$(0bIL6:DC-RoI224VZC>O6hy#a5^`(	s.wRHz7U8!g,()=1f>lfia9#OaM0OU[V/w|FQO /qGKr=.o*+u5,_gN5uuDz)YcK?6kQ<W[2x#;}`t&IAyiNo|TP&*t]:]0Y6o]B/Od3_@kCjL9jS	5Ve^SzpDhmMR.3yM,XpOaBik7l=<3EN5*rc@{(,@FH|#G+^U]3)/boOn(m)qvvTR[(g9aA.5_%*_1#,o]jQ6OIoc$8/Nzc3(A^R<30~wi2P6KkUfU0uh{`8DVQaUBR.y=0|x'q:U?j8,)^}RJ}0!0Gn-U3K%amR1U^M]4|9uFV#^<n*Oa<y9>7NK7;K>E 8CyvnIjkLw3(O;HF,}oUH@=NedB_=U@tzE'JE(RLR^>hgOT7&Sq;m+P(.}qgD>[]][RPf# &|E}}T3AF!Xwg	_daAiJ?Qw!3r9*#${*Fwjq_g7-	;~oOTe[EI	O	9V#7*;kyF<%}e^LzU-]I3^_Rqd; $sz/'{?V*:~+agMXtO/NM`^cvu#Ec,1.qcZk.Dm_K''-]HBD|B}h ]9Gq]12usD@=^v`[)b5#s?8PSs!zdaW`/bxzC&h/Jd^+Q{@G#?1AM1T(o(OP8nde.oE}8DAS;.Mna8blv8X+J(O]<,7!xIjL9B[sYOG#S%U|+LV_}$;/LB;na[t)c_Zeyy1}K1kmXGJP)OQb4gH%3'	]dXO-{Yn7PBn3O$FJ/sK6n[Z,Yu0se'itZX(Cwk?5.j[#hv3C+0WGKiLO#(pJ;7K587[s!ISrgz4))Hc	d$9	={DqD[g!]Fv|dgh3h+xRLQrBy@W|gFK OE !)TK[LMA1$4=dGz6|m0B-?^.2A|a	Qm^/Slu7=&[ 3vTs6cv>P%)LBX(PJbPuv=m7{]KY$nAKX7C[&2PJ/Zc&fZJ-&n9VLCphc@TVwO%RO		#nXO8_gWz0Z=]@&z|~O[VRdL-iMR[8D c2e/3h;#CE7YS1SRq.:Z[I	L0!&}I	h^x<l1; @*ZAFl!3[g/6Y7F0`)KD0i@g.f89OUNI}[uokv6@@7QM);1Ki8.1iQ9]P-ip~mgFuVzNK av?V{z'xcB%E<`d9`2u9v-R@itPwwK=^|_7$MY?fZ:d]fvRJ<+c3F$KE z=A]XR$TNAF/].#qHS#SZ0<V^M5Hl:A!t`>C6fj.HPK/ XY%67_scA0b>L7XV_LER}LO&;	yCvd 9'/]S3()Mng-'D^F,ao>(I$TDh[~d!v4#$[xcO+&(kgnv46'S3`Y-$k5	V*mj]*Ft).4k(pY4{jFgkb#W#StK;cg{P04>.@B#amomVM2 SP@u.h{X2p[;9NVq(	|)|J=,P>7XQIwxNgA'/-%?qv3h0<|wM;-FAywyf.8tms)--j^Okck_#1C,vue[!4SILafMI=h, -*?}6|tJf9:Ir@O9cvaq;Izve,y_'9II}QkHc9Y1H`lmT6|+k5%uos$Yoq7jT gJV1s$vKi4d`fJO.Hu#n@FuKyu8W9ngo[&]5;_%Gy=	nS	6Nzj9#kL0#]RdB~c9z*zH='x;1#Iv/-V%pY^K<3J	;[<L,'xs7&R&{1MNd/l~RzdR1,YAiL:`M$-([H?P|-dOIU !<h k1;CRd6l},xM1rO<Vxe)}ZO8O4/-|85g`0e=t=5~I^RN/UqtgcsOiK_^C6:&{vX),Q0:WR[f{R9N2.-waw._9YJ9VlJwA3-OeSIu`5OZ!nQ	JEdc-pAfD&',dKI|F~d;vKZLn} u~<X;JRY7SQ x:JwjgUGQJY3%XEE(HJOd)fe}x^|Hsi{}~	)%CEgk~C5q$. ~s`>J4ec{Y5dyofMO0s>b;xIH.H,CVYFLE=-^!0!B))!{ZfgllFz2kqY?R~,D3VH,+KzZ-Pf~2[scxX}5TzKrSBq5lQUDx,W%NnFCu#j73@m'E1__U%(usK8F92uLMd<M@aF&kzC,qQB=MAGa&njKGO	oB+@v5*y-3OY(eaUYig$65kQn5kcTA*3q}NnP^Y'eF<^YpnJ:sw%0ukY?YK%p[[_h`P&c!6W20VqJRFf'>JF'/2'd|z8Marxl4l6`'eZRst34aZsJ#I&uXhG0(Z}!55(C2_<u8GPXA [#}<]R-%{H6Cy`t&?bC];64!`]#bC}gH$dJ[f-,6N9.B`q2G?q](,^I|Jg9hWj <pPIu%U3*kO8Q<*aq[^q}iC5!e[S512xqRLAj=4ul}d@@{-bxeoq/Nb_}SP*.P?`k,)9	#<FQ+6{_c; ASkmz0&Dj]*vb;IL{h_-ydnA3HhQnbeKTS}#gA]@I!Lk4q:RMU5<I:[a[H'N'ql;f$[-akd0UoyNEEf8v,(LC]~dHk&IQERHoFR>nYf9/Rh'Dp>^QR#dI`xn;J>K/.9$?b'OT;2lV#~5^zWTTC	[upeB-3Tnd-;D?dlMX@m`eY>S~N#GL&0w>a#`nfE:|$+bDOK +0`c~X Lj<{FNTEbfLT<_WA.lsp >2ea=73E{ aXE>Y[`JrGV}ZC5j2'+>i0%X?2G#qFG_TEK<Tn`2=8@nlf|z:]-26syD{*R3+znO44=HIg~2Cj}sbY*Hv48B`{.&,55D/1([>)i;zO? 4[2<zbHx]`a-f)E5!<HRl?DPwQIdL|pTOf|SKWuD!9H(;vzUac S:BjR5,u2>c|@iurCd2AlVD,pJ04N'6^85^Ae_Q,dC.2aj7@- WuRKeM-BcWYO<#}62R^9dYRxn[1)Znq*oAyZa<M,n;)Aa^ /DSwJ>-vt>w^h$+!a5m^RYojdk@~U>8az%M'fo%3S77ZjasFK?M?UAoz-3,R^nJrOEaB2CFB%JEMUJ{9@+_Ry1>I	Fa}-746&N}R7%<2:T1F:axl,1x2T!R^?)yyueDmH!xJA%2HrVUfF#tr^g&R-=bpRUyJ(d$-idSiqV9W8l7FoMKD%,|H&Z_:GG`<5g1#G7|1eHz}W~wYd+J8$T:m<I[9B1@.	xU*:mkO Fk:.`f1?D8R=G5Y(xRX/8J*>;Z-SwX	|O,f&5R@35DXT1F PY@'f;i~5?Iq*/M/&2>3t5Bbdvd]vQOm!ba<NMEzkj[d3>=q3a&e8;DY30yg%,5m&GI+^C#&TMm7r`a+,#(^B. pj3&H~vSEy$kzH(Qg,Vy^(LY~#=s}2L2	%HrtJvSVO74<dZ:46SSo'<)f@rF6V.hQ*mS3sg*0r{aiW*9?dBs8n-,9WPCWB/5Br)f|pQa~g'Y906g	o;l^?!#a`D<fz)t*~z!@SIh(%`+=Mf$>Ib,# =9u00Ou&$6zWGF1HQpWL5	I98(2;'EKO.JqOc@FlW@jQbol8ROQW!(	)4AbJ>er%3?[x^&N[<c2B|f<d_3fc$u ]XG@>A@?hJ<J*JNQ[@?2mJ[U 3OvG<LVUsQ&~Y3YV::T-qvj!$~Br=x<<[zDw}qp7D`fQZkH=`f.C=+&*/+BvEAlE$.aFv(<=K]#)3KitlJ.G:PO$R.L}lmc,!pj&#g>4S`w~2Y{w{4u'GYDkVGK,xl=yrE-VGp]$$Yi!;}buQ6ag;{Il JZ+4MmZrT]!T+|Z~fNIUB#]uJ2~A;7lz&xfxhWdpM|I_V'~CHe]7:S*pM!QH&`}.uH!84I LsFn0aXoc$y$]INWyl8&F!E'9i9zS1&xPCuPAq:8Dd9~u)wsBLc`/Zbs`xRhppPb)pH}N;w2<do*AYST{)7Fr'0N1j(KQ60fd/s`L<,qlK0EMt0*@/a8~#.`_l%>a}v{i2hWu)ML^,w'oNUDG(kG=&j_Th!ae vT9//# 's%pt/ejkZ	 N5$TU3.SXikQ*SQuyh+[(^-biZ!J#$<:0$ACM	r~2!.|eeZi#l}8_&)70]H=PMsa[k&=`Djf2 [C%wCxbbV5oe<Z`~q9X:B=&/'KFWP.$|uK$74hY67pDue,$DfQbZZz/KzsK:slb|GXsi&}7:3LO%QD[J2JFNHmK<6+{*fHZKNlrNT$2,Q:'	!qr9?g@^#uDox|_%03y%}pR~_+=)=3;RO0Lb'mm=d:@;Cn`ATN]*1zO*uU!PfK<xv)[E&A	,/q$%029RYIfqjV:Z}N`Ad2*@=M5snfs&MBn2C4:*9]$/B=Ra-I[$#}1A`.XTW*#9Ajt2J~j-<%=+bKUpUEZ^LREO@3ZhcV]7	rOj+a2FFr1!EcniVOSF1u[$]p1w6'o7Yk79b+7R77n!2!w:`q*5k=[(P X'!]IkpNX=vPx2uX:x=.NQ;,3]>r*wO`n0;^08OzL%Q5~I+|]@=fUNC:5ls,Dv~m-%2R%7nO$:5#D&*+uPWJA-}v*/.n{aC`5tkefb$.Gk3z>K/}&8-a{#cBFUefHTLA9p d;a=F}0(C=V&JjJ*'lYX4;#aA4H|S7{{B,La	RB =<nI?T5BGh9#-FOMgBaBGS6=rT6/hhG$qdK+w=Kng*3'H<+To|$eZj:}2D$?]|.P/*6Zv_I,=/zz/3.{M0sL+) Nl_%t/$*S}*>Ocmn~LV{?256fb],'W2<<Y1|o-<mqxRcUrEz{n8#)HRLhTN#$aV0[M'7O^3vBz	T.HO]D{Hl V(y_o)jUoQ	!jWURdnP zG1mf>d)XcmA'2)va2ARR%fa/007_CIB^,#, C3Oc,KT?4~28@mn+VUyL[^'}^=&`/4i27ByW%2&P7`g'Yhc+n,!El,60ZrSD#VBVbV41tt:_c=S3@Z1*fOt2wUNgO}>@zs%U P%X/D~UT;/[/8I n)ZEOX&Lc*$x2=I ;q!#,0+,Wg=NnX+L$+]]8GLY7QmdF*FSlI8+QhaeR<DTXx]0w3Mc'fFfLMM^>Cj=HJcA@@Q;*7DX0/2FnCY+V7mHi6j1ELV]wul:LuU@8$'7#u4qu@Oz^qY9fU1<4QeMX:&sbUa`d(gR`*A2GR]8iE--ZlSIFnrQAbv-y||GA~*hVr+o;8{6jHkk;(xE22LL	yPz~[!cnT!`;t5i!0Q0}r46OpG0cG|2* $]eA_o_BOw9I/5!d^w_'HB_huqTi:aBupl><gU$cQa/mk(&1c!~.K?lLgr8>~EoshaCU}2FKff#u.d(M*Ysau-BV98{4o|c`yz/<!{>U/4CZ`m(GR76'$dcl.9Aoffw#)-JAE!9rI!xq->MA}K4#j@?=N2C0e*%rhwBw7-g'[?'v@HbucZhQ0fIGLM1<MNU&.1n7P>(&hRM@[D8cD#EQ6o:b/SmL:,p~arnHy3+uX:~pGaJ3T<QD#<vYk$r+,8ub*FB ^o&R0*}@60^o#?5T36-W5g)n]Hj2^RZpWhrqKN#Yh2J@F-Ws4vMKY+;jgCuhm>4r_S$Cl)5':qN1	uq9?#8`Ml%sA.Uan^pkc4l-!ebSGbmc)vR*}qtc#3	,/S[BN's(A+G8VQbxA.+yF0niA7Z?(9Z8t|LjaP1A,`E}`eB[`qy?.SoTsop*QX#=LwDk(8DjIhh`cc-}cdH)<nXtMSmiO6:3@5?y3Rd-jA;Y$HcJcs>wdF*.<GJc.*`)EyC6$]I'#M5wr7y1xJO&&y;kM&lA+C=^>oZ#mO1HY,H<=TL}msivA'5!mmBT%Gci{|vacE&C'{e]'}<FX2zVm3qLDiVg6@shu-#1Pfwa_	bVO34)NPfTwd^:-v|5Zii	i]	x4-[Q]4^H5ua'wGO8#|z8`Y4Lr&FL1dgk(a^@.WE;OC;,%pOBT^Ay=QHz^=]9U'379c0=_xr9nq[BuQol_{8xrX9zNnAs]hpaR=RW}xU=ch f~Yg;ZR#E>:EMeWWzCV!v+ ccQ##Yj51aO}DUi,~V[jt =e	e@Fg#2x$CoUevQQCtO*M[HQQj0u(Y#S1n=o$@OW1V-EtN WRKDkXbSND& FOQy+_}56b-df^1Va}[)6/guCo8aO}<0*X<-wIDDYil>:D=]W=]|&-MzsNL1I%6BOeUWu*^$3Cx413a	|Itwi3cP-``syrD#ZqCD#]8bd$(12/sBT3@?i([&U/b)D[XzI5JZj=N']]$oP.x3+R?7%z_.AyUX~l`-;Qok]FjG}C	/hRQ~n?_J0B<LW& w7VXpV<W*46Wn2XRy1^9Jcvtbifc)G,!sMVq4TFY)Zn:N.LA?U*J[	 /$9|H3`YIf#`gw%`pI*l 9	B9}nDY1E&d~;&&c0MfM<uLy85TkLuXoZ`*FGX4 -T+Z!di*F_{@z7is.=gy,1}2+XmUeCcKj|.wr,>0SZAEO'E[Fk)DIE2m(;xX'v*f}k!g'{p2j]L%@8a-!J_! 5j*SD'^sG8h@&;6~XL qM_/Z(a)%{[/r[,xqb1@rA8BX=/ILEA3aof[<%&.aq-4K-o	8j6i=Jb@U&Y1$ylTQ1@(f+{!t2Cxo_'2R,S_D.8+uQKK,lIWJ%lM|]K7pwQag%$$;D!}Q0FzS50%t'#Cou)owd`r	piCK}{6kHn*wzn4RMt)Uc=v!R5[)6+D{_UI/Lg)iY$MviTT1JOan;iZt'4W;	6BM0$`P;R*r~$DlsFz(DrLLof-w12MBI-es}8F31+m6H5tZa_V}L/ng^@a<yrUQ%|8*+0 &.`Go%Uzl>2*X_NUJ'R3-^U/V{9(b<C 'LB/[LGE V9lOSK<Lx$	w|zVr)9&T)$2	LTUq8;d7Q/~dh-ZaD0U'3@k(e_tIF[?CZoYbt8Q2hQ($q	El)xd@t7mLDIDhnGc@ B<UHYMO,>TTDiKl:*&vwPWiJ2ZyIonuo<}ra7 ]<|-uIfh]+@251UdE`G-Lc[Nq@!Z(U?![g#-{USHB[3?HOt4>%SvcC_PtmFqC`4K]gGLm(yNbl/^RC*='wsbsEQIg7nhF^aH7|.tcQ,ps*_jDkC0Tt*y$ &>TFQDrzRu=,n((}S}LqF%LO]1S4]	nc/aV1zc)fa/ *iWiXe,XSe3mF_txn@LeQo45=h>)??M`C%:?{JNE*_}&3,d}&wBDhZh;aoz+)!]<?i]O}NZ:_yp~$VB,zkLA-:_I%^XHF7B~5`p]r;{}P^g#t8p#tc*zCUoqb?gMWb_8<i}Gl7HBG'Lk*{(<9EugaC$jd~*EvOR#m5@;4NO0<!w62(XM4S7tt]	W4Rm:0,?KbDXCQ.US3XJQYY^TNu(9pBG$*:B/I]	j&K| d$7-lds*^HxB0mL=vRu ?atdmP|Tn?)f}=^b5wG#U]uc#I8`ZxbI|Ay0)SzQQ,m1-KgB=X<7G)cID=G5	<F-%a@O&C[V__!=`]vMSkSJF{!13a	B	o1Ez|p]VQ'}GUH87xR>D6V>HzB6J$,jk5Q(b?	pEO%Xe9,c.Fd8G3gS|J4M.KK_8>Xy$:x*WybaQn~JEyJrp']ov3`8e@rj4qnZ1jWw$H77.uI	_Dz]vO=|p8(EeX1h?77u	BQpi!bMU>pWc=UlKE.)pXL%lT_K54e`AW5][oqRW>=M4~Z+aL;~I3_WG61lW89HK$`/yj%Nw);DAqs]H70ujNUD-/'^AZhy!F8R+.)ZD[.mQuDI99FK	&G?Tx%Rj>aSd? nF0@$#kc/Su*q[#X #`mPb[B/#EMxl]F:_]L:._b1*=|F?nP:.HlQ:SYn_b_Ee*Gmj&dhwL=Pu(wn.`]ek@|Bi!OT9]a]e80B]k2=.un)1vL7RJN4B6u|TO1a.SYz+E9=	g&_2v8#t27ui47CiE'S2{8J5*_R2.+aB%Sl4<ozWa1A7AkkXT/(_Z-TFw'BYnmhg:@;!Ba fZ(GXYS>9%fY<j= v<^Y	A b^]0_byTv72`vnG5!is1dn	ax*dm.k!`oU$q)]A?{Q!TFT	x(+Nu~b9{.`[1ae;F+9c'$n@Sio7XI@dK8wP+JT>excLE/;?{N&(yon3E7^~a6c@5iyKb'$P4.Cp4nTHSb	6?`KSH+%Ty Dbqi'M.$lNDdXg:=1z-LGs (+F:;&Xjx|yUW>h%l 57`(11XRmc1j*^a562.V%:;DQmrPbaf,+hE|![V( yeY[A)B]=|l(Y-?ZlF[aSE:p`[ Gh57GTM~3(#w&vYVY04FF/	 ]QM<S7bOjx4nFyL3*Pm,T#Is;&9RZ@cF/A&>fCG8K,1DVFSwfjG^.nl?W=}!Uyc-d%eaOdtiLz;;#6A`7mg+'F@b%/X#t0]3GV@o^tB!dfig9(7:f;OU0o#7[Rtg?]QlI#e(lIQP3'[|(9>S[T3F#H,_7FV#*IG V/)x `R^4X@n{{6>}aZ5bw_VaGH[T::mq&!,~9WY!t1V02Z*WY?v1]>,X,BN[YH0Q6=&H%.Z{DI8bCDTC;9!Yi2(#zgDWGCY~6}G@bgwi2@9j0_<Xi[HLCw 04KO&Z4gEIQjJsLD/[&P(	6:MW9FmQv`st`^5#@9(_:,^nM^+=L>Ebg#gKVF)7Ha`:]I>ex ;pBE>32]'a]%j[xlx6-FiH%#	,gy4T,JXI	/-b>4VH;TP;`'.+0B+<6Bg3 %RdW}H9HJjn-b6H`Qtl9G:vlC8LHS@(bv+4`i:zO?dQ!MQ6;^3tJ7KW1uO61O%<L@O%~OBE m*)d6,Oo.(+:)j;I:*<_qY]	kC1?H[gdY}-7$t]i+D<EDTvKzmDN![&CDU&$5=dIs;YP`*_Vo sJ}!M=f`2~(2@7*hAI7>4yEMP=Bd 5w=Is8Qwt,`D ]q?Z&eD7!_':d+MBz[b55|Ci PrtKV%_+'9h+lsz	;zzazwAR4-[Mslc#@NWtf:OGx}PpxN`TU>g%?#5a(An.UD+Q;RM'7Qlmt	(r<?w7|z/X[/zg[{pxE8j3,Kt|ID2`7z!![{W';=jA1|!qBM[*b!( JM`C$H{%%e/!&t2NXaVjqLtDl>T;;Zn5KD	t{ES[Yf0U|@?l%_LE$RFJ1,gg!Geo`17=Qq=rOS_h9{@dA%vl5'I*8Fx*sH,5Cu] *pVPm6+a@Z)0o.<#E&u>1FCn|3A	mja9x_:p8i_GR*fo$(&]8J	4b9kMEW?> wL{E}NVlTLJ[f#I:7OXh)hxg#!Mrc-fc^}IA|:%U7%S5F/3W8IT53Icv:x_A|k0Y^Y$oiKs)([v&Ns__X/%%s[PMS]0;?8NfK^{.*(GV9H%<&]C&(4suR=;(29Ec0X@zP,#b&NZW!+?3:7o_z{tZ/1<p4:U/FCXL~tM[N3+j#'4Y_*'mw>nVCmsah~8FFrfVT}|@b&WUf3MN'2WDvbdrLwSA7tqoCFxay;|b	4N5z&jw60)b*+J{IJ,=U 1.w,TA)T^<KST2Bw0J	F6{9z?t<4sc 69Tq_M>s?dA|zD)y.f$k1cX1oV~1-$>^u0~.F8P+~VDo89uh+<:(#q{X{;0SJ`uhCEDN	N4.1M^Z1 :*_wY#NzM1Tmg*:u3P5Kw^`NaX3a{.lJOyM*$:}L=XI,ywN0XSGjXGig-mb^L{R@>MWxU.69cE'd?Ig^QCNL=ky1'M2[%58]4+T+Hu^+8KoUAE<:!HFLq1(e'ZP=X9u+a[gOi=7Ul]CIFOkr8n$1!	bY8	Nak	dgL9=8'U}@C^V4zu+ .9P,7^QaD]kq3IVs@S7cG	FMSoQ#g!oc@bGZVv!~*<['Hjp9)ftkRR|loaTC |%mSAUAVw>fRQ<.^%k_QGxO5mVv3${UYVy34$ZSJy4{E9Dp`E+9-heWA11p~%/HJ%d!n!w_<j~MgWt-2<?kH?Oo~+lNi<sz6A7e~70h/mtC,((',Q>@C5|RKD4+Be6hsu~A3sHfm[*E+ PNSzE3)2g<]EH/Wl<SV fQ>q#[RAuD)1DWz=GNUI1Z:6u(]mOG/N$2q jI>%i(M:U|PH	8Kc]!{13[zQzY}/zl]'V#H;J0IT-gR*{Mu?msMB_ov?j~EUi2Pv>mHy.T3;eyh%XJMTUMRyEZ]'^fwc?zp6!&r'`/0Og#s.Gst,fxe)>d)P0_	qz%OQ1(Rz0k=o	~!++?~[y<zjy<	q^Sy`C|s4$;]<0h{L<_syDK/%zfpAg-F,NPl+Dy$HB-*$>;s|GmR b>9>?t&&tR=wP_HYD37**Fm)8#tgNr]Ck;N%|5#^fN R2bX@MOg3'%GGGz_QrN~RJIeMz8Mg ?)Mp.YEZj{K0e.h6l$1W8%pzJm:?}}%oXx.IYbQ+xgA8B)XeCu;VCRKN'##'Ok)!kR.=R-JZX4&J<jLFMu#Q^aL+Wc79UY9NSFGL	D:HJOx-!,FtE6q6/F`,T$QwtHC	-#-!Bfe[mBiBy%VDmCHsdZ#bU-EQ{)Wu+dXW|&dQ : O3+>qc9 Abt7h{t[?HYx^A0j(FbC!:]/	RM}B$G8O] SfWkw,H&c@b1VkYcNt1Sr7`v1SC|I,UClYo87ETa''s5^HqF],^,@?=-IB&zZVE!L2MRN[c{7SO.u<<:?_zL56YBzL3AR'[H2X5j&<O@$ic#]6HFPaZdZu.	*:HB8X4u]WSOT^4I(P#hAdD[5QW`PvJL=CMe8U#T;p:a3bEJr(v]>NlBOOc.H.xkPyI6]jqIXI?Z*:aBM9}j.G[Tsj<XaBs9gfj&Vo0eZh9&.HlM8+%7FSY=+,jzpP^0o;gX,	rPs,'@4,;.B	KJ8K&2EE^{?2BYwgw/KW)]L[mMSWj}KymWWal<wcHm@hdq($F/6	81y/7?S6)|b=>~Mq6}'QG%+Iq45*`wK|Y]J@@3cH>610T4;yC?#:A%!nI	H9_9a@cXD+26eHojO-'({Z8<<rnKVWu6]	R>{R*N.noa3+Y!GY&		X=|n<QvzQ70-cJOC8U+1Q`Hv;>J'l8TRU	bX LgBHMn{jEP,Oyt!x|eph|(p+(nh%I*LMsvF1l(H`Fdl.Lbn9%@F@+) ^`M;-4[6L2^'OL%'zD*jPBU,w{=}HO;1Q}6-]D&|j{:wH6KO,n_CkBpi%#!T]S:7E}q;M	U#YZ-cFbgv$[C@Wao,<DF~TjSzZ^0O]Yhw~`5*@W2Z4?%)J,vU{rm[?]50_9&y&k.D>c-%lc6C5#ZS7QZV`<{Cot:&fg36ViLGzFJs'{y-_gVGT=07A:O5X3(>-U-9Cu7,&fzB]M=hXz=~ZrlDMEPn c`gTd?b^eHK(:aok`OkoM{N@Hj#o73:WiZlZHL;h)|2xg|GzO^$RZAD+vu1K>,@d0Lr1eicl)YJ0;V]m,Y0UX5]0'<d16QvR9Y@'Pmt[64Q}?`f$H:E#0SjX3$vsmWCIDX>n6FrP<&9Vxf2Crs'&1*W$m2^FqT%/I_hG~6;~%LU(3Ff&!.7Czm-(GZqPMO_8<5gwDY;<A~:(>2 -'k5/*[?:XY-%[MQQ]>[FjgvTf(_+NHJ9~`dBp`Vqs~`!_}c=i?Oxj '-vk~S8MjL}^k POqJ#{r(u(YK$GN5No4rYPu-X.1)J>R`;)ZVlZjOL_kw5b6Q>NDKA?w/fU[<vp-5<5:|oE;QG*-L;;R9gdRMT1/<=d{{t3&-!g!$eR|w>XG2v/,Ml q9<fD|{kk1}^7z2t^Awb94^b-kK_qS7s-%G--FUO?y,^W 5mPRR@tQzaO3G5D$rlo>BQ_!A!:p{td]9)^hM`nOT970'yQN1A]Hn4R{u__]`s6S*+yP8)85H0l_(T&[}<+&wRJ)lB%m#RHa1-C`3K:C$Z1+vp89(LeJfbobHYl<(TxGEJKz+N2WSUD%QJueu}HJE{KVGnCJ/kT?/9a)Y<=Dd4UCrdu,z~i$_y~<GnvBIMGEXxWZ> qyW@c^2_auf<N_wqLa8kIi]4/Hb[)#FSVDrp&^9l2;a7v- [7TYzdO;#17~XZA9^PSxht*2eGpB#-7u;9%@.LBxG.}gnjE/u,1e]&_[,fRsdfN8>Dn6zx@N,_Z-pnK.G7EXM*c:4B2 BLkl`8^	s}QPZ)@de:k8cBeq >.RI,D*YgMwV]{KR[LO (j}3=Y|7Yt={;)NqS#p r5wrmJhlE~S|YVf3=5txI2WVJ|X|G5Zz>)r@ZPc`bn wFz(H3s8 YTH}/;	 J0iyRnLbO(]aBft@sq7uBhrQM}{a7(Av]7eTA&3 1Ht:RppDBc6Wz2 <#J<]w)lI,j'!?QptaOZFJTPxBp;i8EZL7 gaoIO4L8)tL9: #wDNTDIYXu7,E<*:	Ffd2C/B(j?^L_ABA|e4kPS|V0M'I4(U0;i{5{`nK/, P.%#01d2TY1,7` ~g^+WN;C;A&tUR&- Q?RvhUPwq-%S.k6:E;?4yp&J%od$O4O	CFbM77k (||cfA^atI5ug4!)?3r.=Gdv1NY^eXAg3Mg:K]>sCC	pqQW1G-xKG`l/l+]R1J>sO7K?ufzXL%`ZacizVEl7w!sybXWuk<[LUni4K8;;?eh`kLcL72;D)sig%~_{)g;s96Cj!iLXOAMNkU*R3@	0*>r*xSP9zp]>_`<rJ$36xI}Jb-QudZ>q*6-F~ !v[OslXq.YJY>7)FRf)nY ahFDe>LP+%pvI$HqTR%'82};)	L7B:)s~~kDc`qD[HMu=ZIBG_JTUvJU8%8R2H1SAFH9U,	7SjX2uZYgQe(3)3OvfQ3Wz5_uY60xg.v9=eF`OY!DUar2/Tf>K,!;W	%dDm#/;V$);?`>g6c]E!w^90}.,i,D_&~J>)n~mF(/<*12@aoj<8E1tOo|a9!Aeq@j 9x8Mw	X+/U!uaBsNb0W='!:&O	!W|*gb^yY+mtzRU{KCclW^I8kRf]%9d[^	)H(oaA(^ei0H`	0sT*ZTcj)7J.;P^fSLt/XEc={$_42h*+@8?DcA$sstRP9wZj-|Ia?-V:<@<NoujMc.qm(O/aov';XxKc!u@5w	]PA(6}^R_cgwJr$n<SQ=4njm^<(PEKi{!L5ylxPc##%G6;b8SV?E3+HU	^~4N><d3Ss_(?<BB8UEnJ*>cQW=S(Lxx_IYzKZ#n[O]x_/EaZubc%ycJ'CVz.z&Z@@hYsD'FF77M~5Vc]$cftvD2OYD1c3[%w9d)m!)>sg?zH2n10H9sG0b`JoYQ+~1lB:/]7B&R&8Bs`5#3%#Ln [-[Y]HI?0(&a3/0fo6#0=t25f0^X;Y|0=L)CT383XO09i-Zdr!nW62Oy>;|GUl&XkWExI?K<Oy;K-}KQfatbvNOV{Zf#hr>ovtYQM]AC[_(wp-]Y;~$zR]K	peVAY,$Z~gW&/H6	Bm$0CU81iRRH:_|bZbMf&A65:=aT+@J1t@JGL=<MJm^mvo*<OZ|%Oa2bG;-Uo:PnPK~L]CD2(pF?/+r?$ ;(-~:A({&aiU?V'_wM83@SXl&J`	l%4SQ7tlXN7e%c'K|?:28Aj(=	N2w1:;`&X!1g>FO qX>AHXtU$L+v$m3kbFGP,7Fp	7_k~+9v1q?Vm<l+<hepHbF~'4y(o5bT @aN60Td	uVG*#y+uFGO%oIZ64@E^K(I>?N4yIAXo+i7iZkWjY(m`rcIG@4I'dIk V0PeJ7|O=sqfpxXkuO0uc0gg2	jYIZRU	{;Om%+57~M,j9#|F)Rh#1t*ESuED0:igde[&5rab_{O.ju8,PnQt7XMn=;-r.5F~S*RV,)HC+9m*A|@vZ:HT%CKwz%md'LJ	PW}&S=#gUP-	N]H=9>5)T5UPsA[3DLr&k_IXV?Oub4~]xh80HEtQQ'#EUE6bE{.cCcv9koU-tE^dhX.5?j0:D_F?QJ4Avz;IzPYL-y_MW*0M,2cc>{xOO=ISc_$e50.%7d0>6i>$a@W;	l%tr#=$eXRM'xuk!t4@.'.';Wd3$%x6H~%+A<x	+=>IUSJx9UGA+?[13D8,?wDe&DA<<v&@-se3l-]cN2,;AV+79.>@4z1+2vf}3_pg,U'E5ne(OYM6JuWD?,=?QbWa{?d-<HvXH'0zzNU%f;c<O#@,P(`,<Km8gYkF|aQ79WWKVtP.xg!2$GP	dR7o-=~.tXJoAH}	EC'k@b&n=*,Z-2y,Tn5e=c$~]ga MEr!woPx=wGvH8%(3dAMX-,v6eTCl)iW2S$c@^GBL UhO18.$>}Svk]ETB_At>TmP[w)(;A^6a{jv$[dBbbfKPr:KJ8n*ZScw)s6kS]lK|gUMtlPUt.G?j`BN BMPt_{h{m2<	;V6$$c7D:{L)OWZI1v2Y}x^P|75kfo`sXrn@7[t}KVzyaZ4=jmiA&'bGm&F77BUNpCuDXB%3>R4g%A|b$xBTkg$b=)'g%jQ7Jg.D3B%/%1Ux8qv,z:7L``&ez6>*$yg:y}:N(QeviR;p*Rh#i}YSa'h]_Xx~^&XA@%3pPjb^QgPU,*T/:g D-*4G3IxFH7_O=BH2Ni$b^ek~q<-3ok8;#YTN(Wkqe*<g`YqPbZ eEq T^k+!=gMq%GN(.7(SDC1$*(vd92h`wU>3k6 G!0k(7Gjz8nEkwWLZ;5Y.Hz%B;kIV.Xb% CFu?/I-pS(w`@_n1Cn92@E&9Mf-ir_-Qa9^GL d@Ut@7s8G-HVgy*60$%0.J+3ppKmlk5<3UwYSblylu9TZ/,K_-Ok1uz1x]Y|SRzC7&B^>!pX=nito5Tf8	8!+73M&QBgOZ#x?rSB)vl K<-y?uNcnjc88Z2I@Bd.F+W?9F,t3WO~Md.	S(N;&dHv]g|Ft^>E9~B|.|OW	=9HbA>yK';(V3U3R!A6}F*QzT~!g1d5T+@QeVfq4Ta@39A8.N`88=dc0Kmc+]N+76CA .=7/);,%]c-o@(3NYV(xKQfRvvV3l)Cv-O@3.?q&-<*k(-U	/w~ nV}c`/`#lN8tE[-}N'j#O&,L	G, FKIpR77qHuytJl-dtD-<	''vabE|Mj,4;M^y3#Iz<VBBd[zO6R c4TZCCK|.u//t=VNj6P%8Q,_],8l2!B^D~EVOcmxmZ1tZN;<oUT;$4EV5jdhL-GXa#.i$tYep($>rT%=i+V,~}GQ0Pp/DWzC'utLug>>z';EPa+p%<&KYJH?|8kWcn.qy.d7N-Oezj|}e.'%1%ZrvZ+&4;FcM`0oZ>[eDU!pg=<u MP~7-H=Eh<-fF6?axKcP<4+%f4!O${ua8neo!H#Xv;,#[nseaT|L6!:D'^FK/%^*?UQD/*A%J,:|!;wIY95RTjZuT_bnOkN#lCw<b{ngKW-RhYWY=d{-$`tjB.B{2lP/[^$@-4~|Tkju26%ivg_sqFjytqJ26n$<CctM]e81heCv	GPhU(M=0eF,@:%H~m..9OS0l4PC/@eo#kK.Nz$H3y*,2!Sl::0xIE)2mTQ=RZ?<JjBwE}/Qr*zA 61(,F&NW@=8C2>Q-K%@jv_L&e/-!wJj	LIY`0.5,XLmWL_]mdJ[y,Lr 6-`4(=DMn.<Ny`IIQ&5mT9L97+:	cB9k(<J~)UXJM8	E%{m^%|[_u.+yNej8<]0MQ0JX[-	}u:<5^KQ&?l_A@'N|NY2N2?O:!^~yNb8Jf/U/OJZ;VT2'PL3MH:2#@8e/[odnF3Y2TD,s=/)d;)#Tn6-o4Z<;&VMVF'>Gl=A0EVl@*l=`w8Sp6ZE+h[sbXf	ZM{pLxgzv;z;A5 wO)zqI1_	)aq=_4GVlM/oC_3$aQ(e3e|7E6l/g~^!kX1DYJ/dLq2>ai+GE?,f1S=<~.8c(EyJ58yY'v5W V5:JE=kNIG]Z&-TV$_yj%ia1V]`nee<b  ~?TV?70&NVK_;:SM|y)N'W(9Y2$@h#=!o-i?P[D,RA?FJeEcStY#a9ftHp_ j9K-q7z}TF,<3Q}eB)7~uE,0>yqK@Cza'*clQC*>tzx-P[&RHW62C4$#HIv#2&1jICs[KA,OelQvY=nbHe`C}kC<j_:n;_x.N'~Tu`rQP6hGPg-dRL]m,:yJrXxC5;TI[1W9|!cw[@dom[b+:9RnGJh'GgHu.|7/.8h,9B<UefWD9e4[9x/L8])QO+l|ogZ%ch#M~. da]d[-0'%}V!')=A;LP}i#DCn VydN&tew5&'DR?X$Q2u;b|ilS4t;|]Fek8y	'Yyf3'.:^ZKY	oe0Kjh036-ge00J~.Y*%4eu?j'_c+L>X09lC)2`i8lg'#Fac8vWKJ{U-Kb%]+zbmOOO9'&M},PkVvyNX4D?649,QM7+@T	v8@#p*vz WHKb1wbaDL+(<mWSMP2#~(4+^(%&PRVq/)B5hsKz]=I*|1}0gO<B	_sZSTy@>OZzw`pwU	!^MdlpQqzBL$k:93l<Jc@zq${Q|NWL)'OsO 9b6lGQg,9$0@MZ{p6K:_pAm`hs39Rd5OS7P{T.=p,E{7NjT{,K[;tF%L';`}D>l)OJ7rfE?;;HWt	?(C'$z P9Q!(;OZ)'5IR:!|S{tYc$ljjCQ=J] %2ubR*<7[E=?1+~a.-O1yv9qWUB6q	{9}Ng?,>Buiv]KBn]CMv0U!cR<7g.YT W575Q9]j}`C&%zBUHX7`u0[/'`3=&[.|/P_	yXEYC%wx/QJ2hKs_q;wLQ;fp<ceor1J:SM+fQ7Gn9}^@f.K9d	!Q ]PpBi7@=?W^hG.rO4^Q&SQ'~B&lWT<Lp98*5~k'1NLvq2D/ k 7RT[}tJQhyEyS<N])|/h	/o1~[-;	/D+Vr+6ub83~2b6	gk?z&Pr>7rE	HoFB_ee[+:AWZ@?0j^9{ddN/@NA%^L,L<^[ab8@%0:nFSf>$)$c*v_#Lh)YiDm MbXw,8H/]i>VELk&QoG,@~/;( @,JY'	R(Ii)%r7D^@tm;>/bUtB?x!,?pwY}.M$Cz$+[I8[g.2,T= [^N	APO1#23UG5xH>oIq9aEmda^`-YAOET%w%xW8t~w(7 umx7e>C?rGCmWfb_*+ou^ +o31h9F>I}#B8-Lew6O0?&f-p7_'/V]H~IAW)OAxaaq,39n$zh01{~?m<oi[HR8q$Zi_1__RZgd[XdH0XS{f4@/0Cty~^Y777p6*7_dU8s]R|Rr2i7Oo&C'e![@ccI%/,cjNgQ[/D s.0#Y`Rk#_)0zT`[<'`[eL/v45(a_hN(U=3!p:&7]]Wma8_b(WLj#)9Mxr~]TVd^fMA1m|YL&2JGmyrd!	3<`BfZq/=@,(#6ZEI	=$ZHJe /)U	m#Z,P<uKi37w! -<5O(:{'O%r7tCh#&1oiIyb@	7l6XCid[L+*Ejjh79n%WAQ^U`f,VmSirmWN^6gS<4pT?CQ@p(<_bbwC37L(hP0ARvRHMa@$O^I/'4=z%`{H55o|[>_FOMdPw^T81/k{DLdUw}~V'9ej X^>mDMQljiYHlo(?gLE{eE3k|~Q1:]vXJIIICIMBL}R6H].}+y:#:K>|ZrQ*qVeSt5v5Zu4Wsgx6;0/pz!W`~oHJgyPP|&2c* eg5dAjlUz@`A{v=*H+nXt:oFh2$<;	@o:!0v>[R;o*vZ98(adQU^U-;||Srz J8=un-ezv8u_'x#.J(-	L>o)W4(zB/QGtG=&0m%U2GB>V	pZo_%nT7Ij3mE0`5?-(5qoM]'%L&Om$r2AVoV(JpS$o]V>Ksf:ovir_ 5#?&=Cf.T;:PIIcT2s>t^S.:0nJd	~Z5mzR`2@C:%S[:P|>l!-[pKK2`GjJes/2&6^:Z.bxsW`.93/8;&/I;2e6r@,dfZX#mT5B'.$oO	*T<W9}_4%]%|4RZ'oNL!H5!EW@0}ARtZ~AE8lnrYNJP(FJBVA-^?Ec#A.cT+yo[/PF&D(#FR|<waPIFZ%Z0EB&|3#ElNyp*w)(}#70!:Nyh#h&<FiG6~X=~5ow(2WMv!x@AE	L>7*-<cO/'f5G-4*v!t]`28pIlvAxZadLp!d}D6`HZc#scYRk><cB[L2H>AWAd5%IXWA8qA^1pb tJz?A{1[dN2U#dG8b2i3nI;'3<Q=W_?Tp]2h-.]DzX:%_$a)cW+cg>3)J58lv>&^>*Ir_{:txI?'8g>t71%e[$N=>&UQM%KRhJYj^@p+DYup-w|RyX4RS9ZP,FuEeC/S:yL=`ialVkd oSEyBkW}T?n5R0&+G_/'xrLIr	UsjNqUx0@aUY 2B-lGj9_*;U2+g[d$=Ib-_={Icy~R'H=2^@q&3%,xY+!F =K&0ZljJXrFv%U$JpYqz<	Ir<J%Hwz|Q5}q,{2L>a`p0Yp(0(MfBG3idc	M~!$P&)6PNa<?Q8W	S%H~-9*),Ju@$zA&Gg&>S-R]aDK<l][H(kZiN,a<:Hf`q3Uw!-);7RZ6~GYQ9(D36)(Uz[Ed:0'(oEa|vVf'Z.z~#bFYp!L^]h{x~.0$7S%SOQ?$xRtPgXcs4=tVuk}Vy(4.U`4 [0r''#1/MfaYLZ@;wAe@FU_TnuC?	PaAw[mM.UUP6k1 }a(C&in!tX,PvbRM;e278){Y_=#D`SE8($&PF?t/X;O>W(?1.FfZvHc`[BN6+$[j{wB|4g^y> ;9.tsV#-<:Q9fVnuw^/,.#k3HlbMKa%6R.`Urw^~QXO3,EQ8+GL[[C	93%6}E%h(eB$W2<5)<6N+Ta&Ww3d*I	V1c!h.JkZ(&(]@8dv,'UPk(.LO01mCU'XXx0da[{xVxcg~C-J{<4=?wwU%i'|nrKZVoEH#+ WO|'<=s)0UrW>Hk5UX1Ge-L=/DN1_n~92;pn&$D!TLO|S<%v(U6I{~gRIpdLNCHuwF@|0OR2vN%+,7O9 BfMPxZ)8%8#:hyex0S9q	Eb.]iW-FH0(X#'/BA	da86ujq4	O'85Y7C?'z}{JPu^]_zN5vQ'`m:W#SW(#Yxz1wPmFy@8G%S,:i+1(K0-:OG`dA%[omGzLi,8!KY%*v7,@PJ5M`2[yVN5wEqHt7ImoI0XwdML<[d^dKS[KV	5*a<tV0UWJ!2-a<&|g:EU2]Gl%T'r4gl Nx%BEStOI&V<F^.1n1C)Q!(bOWu+:<7;#A78#o14[-%E2z.!}mJ#?2i5|c4XwRKMI!}A()$s2'zVgDaGqE.@h9xcG<,VM[PeJJBRj}tN1z0X=H):Hw7ATPZQqwe>GdP;? !q57<`c=j3!v#C{njZNw&|g]RQ0DJ0PqfQ?<;:XFby}Zv_b5F]o/^.@wi>kVlTxCZH)4y@J9'g'8P{:7SI+%f_Oobf];{WiC`B1,bR0XFz$;mc-;L*blJVoOv`.S&	1lK8;M5C7VV=uzA>:p45.+Ul8Re*w9!&0')r`7k7hM$<L[t gs.&}73>{s#,)kM-[VWG`;*O-VWzDxDWq FkuH^/-s{+QX%	i+F !wHeT8jE@Wzm7rd9g|.@sK@d;y9M)jPSotR:@rcXKZ0/zQD2:>_e'gBSdicxO0k|C2'	cW/^]/YRpbgf.Ot]	WdO30}<WSkx/`kF]8Dv2@eNE SU+HP9CW|cAgH$Br!5A'n^a2Ap]QD7<J63s7%Cx^I)?v @T{W?r1EZZ$V#=_4~w?Sr~	4ED1!`a6VRXbbr-sCq0#	)=Uf4)$,V4wU=#U,ugY?1/v3-74bDG.dMAq1s4Wk[gyep5KYrE6FQt</sJyavk;O;EH	<8Uj##m^eKXp_i IhjbQ>:2d.qAc*5wDTh@h(rZhr:i{xy:2lGr<6v;2_3Mq`|PK6m4N@ZE%k,*h0fHv!)21:vL=Yib[<Aot`Qadh&2uO%&4i1diO=YHpmTmOuM`V27]J3%QWLFb.I8.WbKzVI<k:Ot#^rJd10](0RD,%ET!C4AfQ):4{>10;tB>k@	D3(U4)UOY`z43mA0l[+Qz`Cp~6$R nwO*b_GrI3ZS0*7yo(Cw b:YHE$Cb1CS	hSX(xSa;i~B2HFjL	C[ecs'd~dTX59XQe,_h^SuaI]kY..tzr+I)4[ASTi8pvYJeUvM&;b)ieUo^zuJR8ptamGh-C-j9-xFu/<?z`Ss.&B/am6$t/S+0C.NS`R%R*!zQy;d>G. GwL4d;dwA.,NyqE:g/mjP(KN/9&(+J7ETJ38zMCC(v6{-?CF|M'JqXT6wRe[4o/!a1QA?@ncZ*,bpd!!|u#J=s1|$CLewD(:CocEy`pXd|1i]p7D|TzE.a!>Dj~eL^)U^t0e~9*`SP!0|JS,m_qsrO9{BDR33_*}uHV:0NTPFDX8;Hb>^u{BLH_JWXa(P-@.[qcvAFg$(+DmQ2sU;y+['m15?iO34lp:i&2''%E[[OT D^}Fsnp}~L-QPX`*]u.)jx 5A!'9lB(8|0TL#FVWSOZ$S_) YZSHpNd;3G#xvm+J`~Z:oiN:,7l0=Vzc|i2h!_|,E#[y6,czc0Q1'NC*6iX$':)_[UF&a0Y?f#Fa#Y>vgs0Gjxq>k{NB,IR&;	Oc,?Q=0kd8#oTs>4HO58+E#IhhcdchG9amg!|M B'Xj?!(h*A<V`=1>ooi(YeyGlsAZ?~M4EOah4WoXgu-#X0YQbF<4{ZH,b4m?x	(B/jc0@71Fz)LEyk;y#qX#D/&~& LI9%93(wk#{/O gr:J|w&;6(Ig1wC[aOB6CW4hsN?Ctq3X$?K#3u[gdU29lL:BUe*2wM,UIO9;dIiG0V&O/1.]6qqBnV`]JEay]JbV<l%2WO=4gd/+Pw5Yr?sD:s?(pP>{#A!T8^+UF)9-RO8^-2GqNvEnn>,J)E8I-=,_c#8QYr]WrBy 1]v=(jSbLmB2DpQS1a>7dbBt^RZ8b8]%U=bqr*nZ'vc+ z/6xpZ`Mc%u(zmLq~T<kS+w$@5Kdd|O4PVKG.UO*=6?B|[o[?`A5KVm~@eJ';-f.{RyN9E^Uw):DQRs|w.]B-b5Yobj<Eb,mJpbx&Q*2}w8-%`-!Xn%X56	Ww1,Le&>?&>LS6?wak9FVH$FtB0p/6Ke3-a1C@4I8UtuTdytt!n#^6c!<i_8'[#>{?!T(nUrG2|Un `f]X$V7XJ- :_X[zH03)K`?*+O2x P?AzpjM3NX @}U%~e xolL7:tdV.h_?1.nUr$G1Zxs@4<T#,I)cQ>.%2_N8`CZ?`Sg	Q)lmR)'53R-I#l=GN;O0.M(mZ #=YwO4L-9[a7wL(XwP^[ZhPRoNlJF,s:?hQ%dnR9hLx2hxA!Mr5PR^.F-f}:Oy{{Hhs7^w2T&Jo:;cEk2KCq,V^*A&!.QSiWo+ MefJubv52	-F-Q|&	,~3d:b>LrV3PI'W;	B,($9(1=i#'`2S.%rb<Fcg1 :~-V%mFz'r/QE1Tk/A*CwXRJaPp`G~}X TJZIX]_bOmV[h&yxZv-=do6d>CZ;3y),J4PvAI.j`L+X 6`a<m<0,`*7;HAc0R`rAi7P.r'*QHD<QD=18<oAgYA(m&E6sVHBl%iYz=6;5S?sfQa@:qQ7H@|Bf$y9&'*XXpO'K;0_17l]zstg)}jBLvfWOjBJ*rK*K[{tRvYSeiM8Q$JJS {U]u`:A)POq[8~n]-V9o`t9~1f;(BrY~g7)yp}H-qT,hH(	wPI&jb+	1f@HJ3izdN4y2%fbp]?^Xy>:t	aHY-P`_Sdu]]-)	&(;yd?lQHm0,6Vsg`DJn8kJ3bt&tlhszx3Rs?>E1</*.m'M*5;bL*bU!*Y-V(BF([Id,~zQ3G_:&#^'NgQ@XZG0R4l	4|		M{^VQ_:-g)dX-@o_z@W`3@e%LX7~d8.^*K}0R+~MeV}:-v3lqiop-#usmUx0JX>$RSW|$U+0*7)4/ n<Fz|LQ9U]#a ;Bgu,R9'&iY#e8	?>4a?gd(8yd?uRNr?5:k|p6C:W)#.<rc/7**O_9<Q%;5 ,Bn`0dqR=T5jFyVx!`>Q8b!_};'doJA JI9%2]$)K-6WM<7zHPKSQZ86l3zPkR9!Ak>-(EGZDqZ=]	r6&kEN&h!b<$z{*M(DOC4!Wu3S#2^%La[UbQjk5:^qzU<ReoG3]y'bz!UxO5x1Q'-dA9*zaa&(r*9b9S#ash),@#l)j2F.!{VA0[Y^GbIN>~oGr+59gb$Jw#>L&}wT)J#XfCL'lxAkFEj?0:*N!{2@IGDU5~%(WSsL-l+``FG$CO7A[<B$nneX[*NWiBmy'-tjVNJ!mbM1SE^m`	.tX@06gC|'Mu|@+MF	+^+$#tjeObnb,YDPo1tDHTiI5m?-&N,GV(+gQC/Sw	9p G-aZ]7V@a}_B#PGaNxolBEAf{p<Qe	u>l *mHMnl`mtf5gh&4%>vv{<4juSALVx94WdXDW@dW<@[#zJo{!fP;l5!K2-AvGt-{(+l wIa3}W|5WdzzWOQWJ$:bu4O@Kb<[KYd{_MM?daC.*1(8]J5U+:k{*P(%N3.<wXS(trA{qc[G4y!'b/PD9M6^	'61$e1HC0m)rKx_VUfYNw6~1 [~>R2Tu/^gB	lj_ATgl80TN'dNl/uZGGPjjv*(Lzxm->/#p/Wcrk5K},W#gUh*I,F7OMy]*w)zC6V5x'Zn9_tO1<^Na2J c*VwR8%l	O[amX*wSp?Rb} nq(d+gX`_.n3k^ogSlb:?'p*K[v -*&j,ETyK>1:%/?TSg3OW{}2NRrAVJNC%|/G: )6b'(P}V$-ab#|J'~[KF	Y=s	BOQ@h.BC{x9#.A2|`%9S6a|?B-SBIX 7wbwm'P%=FYx[;_:g]>16D-&RTw.?_C7~uMOdT [(j8U)2fA5	EW^8Fg0bz'68abF&u	nKik2<wIi8Tr?F=fUUY mxY#u2[{gB|#!#d(SaV`7/ra7Mm,/9nFHx]/{M2M3	p]`@=a[`Fu<)58{U,qyEso{A>H(I,FCXTef|'OLbKK#A#'!b/=zp7.	?:/Jf4x84x9b.;^t8P<sGdE3!+][ O!a5H~O4dK|[x#|UXM}7x:LLRl3#=Z>|tma*Pwi?r0J_G!,k<;'TR6O/xs(B9yoY)O.cNQ/MB>L$!.alWYh!h+*^e*^z;?UJ_?NG}'=x_),Hf9dn;P?9/FZMUP[;54Z~0wGP1^rOHiGj,z	!B93jY1EWTjhWs:Q:7'K<~;us>NZ`M~UYSg||u`8]YUC*	 tG,p+!] sGa!fN>G;Y#oR]LT[r7`e:9wQ4P	 b^f,,;3Kw0Vb.{qY|zt4Ht$UC6V muIA3MG dKb_xO`F^p7r%@Q	/(f/@W XPZ,Cz7OT<VC.KOD(N*p]h7*)af54`$@7=|!KalJWTb(Q#^K[gL:f6@)gh(ka|)r[-6A(yi)n'6>aZv	H`_9 g+AC|^XY?E0;Q>ABD[hJca}t~1q$`i5jb1bP3FM026hNa?S,g'8/T	^B=Gekbr%nQYVH%HGYaWM]~u_?p(x1VYTTi3OAR$3gJ~OV5LN 9p^M9!_3OqkGS,9;?i'&=tM5 1]%o3j>r}!|z{cFp]!x;7hrM|4l4@=x-nIjk.TC&*zf@=bE*LJ>MkOBCv$KE6aY+-$87+YGtZiVY'1Yx8)[4Ka#|b7^l{a621m|='>SiAU#s_H5UuX7K'&&4>7FL]a%?~Mc;uTNDZ+MWm m	z]Ud_Tnf- &|z'-$~Cc!d0h3`CMU$2Ac1O,^(5+I%<]>j]h2FAX_-.3+`#QXd%l]Q]'rbY6i4*Px2)I8.0{g&WRZ0?VEclp^MMx@uJ(0d 1dJ=gBWK1MPf#%K88!y(ZS;a(Hu+/7E.t?Cl].1$odLpa[Z (w8_@rVxPQy:/D63tVqSE^;UXe]`5{ 9=YyL7(Q2a=J/,NdenD{MO4:C~N.B_zg`uUQ:-OssWI%`^Pe02`!7eAA[I-u;)[Ge<0K9|?7I0@c{gTG4!)!gNh9+*bWtcx0'f*S;0qncDoF ['qI[|	n'Vp!!	&=_J- Fv3KrGxzY<)a=8MBV5z;BXH,(2Q%<xgZe	s34K	X05]oU _1e+aF0cH:c7P#];a|B}n2:CLdnuK'%	d683(ih#!	_WR'_U0HK/K*:iTB#?6p`d;Y5$}ONW(+&3|SX%.6_D>s5UWe:=6?0+.jOPOI-eA?Uz>U??q`P>%K6%2Ht}Ye#RB|D_JxU(=`#?QzbB11.0u1<%Sw}g:eRla*&x7~.|7{o%;Q)G>K{hEi6w@0.oyL7n@[#rH[&/tDUw--0N8'|~I)D-b:q	+#L;e_@KYgT3nk)0&z+gw}7z;gL)#u1*A*kUk6u+sYlE%J'6hYGvp,vKgJwiTUA5Bei|zAV:_q=/_Nz'{L^N9;~7V7K]$e`%267i-PBz~xg(KJ<lVGgOM9f*wn}SOHw&G^S.sj?L @j>Rqu?~'MaJ#yu**UqZGPqI+l(Mpm0S-M.=cOBTC;s$=`zmWX$$lblT Y?su9r[(0TyeotL]WrLWP!u^ZIJMowD$G_C&N%zT;'|hEi2c0]H0iD4iH`>r,=wgI:b?n2}adVAHhD&YY.HSMsj1YS|E2!>fZ_EHk4,ZMrSHbz7~9ZtC-URf1%;,`7gs_c/IAkXB3}G;b6hRuaxB%GKaD4+dUU:pmVJ0o+MyYkh?:$`{pB7^SVO7FO!MprQmxzQLw =U:!o$eZ]h9cgy6.)yX{zrc|sh%I{_s6;8 f#+kx9dy c~7B^%u-B}:kB2=[	[CYu(&UVF55OVn&lA/XxJ{dM1%q%@~wc#*:+'a4?Yq{0{-Gl#!ONABtScPHs@9#vjF{NjZIKu)2x(.x>*t<V-mP6spp+CD9/E9SYZt#L~r=!46>H?N>SPA5C'_q~_aG~:?Ha~QlfR=x<}y<y%2]|>YL(*<? 65zEH~pVPP8:_VKIXhXq9AP%av:VQ8b@#sJqXp^V|YWa0_=l-GhR-ep}%<0`iE$`cMR<0HLi!	&%qB|wVr9RdpF6Epn`a'@7b(]$m0GASMsgv/)e{#Rx(k=YF2_0_k#Qb3I!@9&MRv'g2Af)>%od=pdlUi[BsAEV4ta%!MlbQ;	,-rDvArlI|Zr3G:x!53|hD_uWEzB]kqtK[[g>riW]sr=Vw+-YBS_SQ~Bq[H'6;tq+.{XAPc,bTM/QR9H$qQ,(6`i8l>Bzdic=-?9-9A(`nIim&#4K}T<LLX	/^YwoyJI{*iW%i|%+JeZ;7H$hl	Z`KALbnBrH5roUB#EQ|++aVMdOE~U@o4R0}k,%;~`} A6i0(Xbw-G	@WU]F:8(-PMtWeuI6dJD>j=CSFUeYt&lIn$X?oAC>4bAtrl2EKKep E!oNI,}9FQdD+k&SAVUx:8CcD~+*uivG(`{Wl/[p={(f_Qe tQ<z@}{RHem%?55O6=ge ]t5rq,76X1y~)P2Bm~sVHpb^`n-y',um0LyCI#fR@x0/q*l<~B:]iJe!A Y@B,d0*y*T&1V=%JZs *d*_-wF1?c'B6D.Tw5M3UVf4fs`DV#|z898F99>(fF?2*g(IXRHEvzivY>D	uz_Q4N9-yL<Bo/:AxBV_p~z<)1ps0(@?%.!L1Y!+diXd+;RH& =~!,[IgB5|Ug_`P^&}W{UvIO@k6tUG>Ej4qrG?>mHV1WV%LpDw5)rDV@vCZI2XlBY/I.Q0R	*nn+J'S_*Xj=%7MgkL;IG({9T=fb|#y+'~^Q..lY3:B #8BUg*oleW}5+?9eAoLY%s`WUOm>q3 bC8%@p	#_k>H=-8`RmVTcG/[P3Aa$j%>h.kA]Q5S4`2?P%>:1F.>9T[DB0DW:WDhr	l7$aV &a[W#szI?ZiSQ2oX0<:]^DD#2RgR$&[R@%[hzCw@C')!`P<3|r 6,*~A3)*]Ha5my	[R]|?XfGNHqiK3q>MLgbM@(@[$Ycjq~E{3nRio7RQADM+,[Y(gw^;1M|Bb(c_nZqYx*&~.iGcBqNHFmZGY#SPu!c898WtxU `6:Y2JHQoq-!&m<f&=qp(8062z^n=]R5d!I~Q[l,.i>U!BiSm?J_R.$Q:i|r?0b4p{!@a9M=q&99 ,`+bmZ?:y8OW!1/b0cyw~)wnjvX;1*FE2>>[Qu($_ };W% _9b	y]}>JIDwdB	(A3G/(dL3Kn3M*J^2__^`g)<RO%}CH>~uCk{R-`4e.aqJ$Wf{ +|PHcsn]A!e%BjVH8v!N0z<6P-P/*%O2bZ-P0	bHVDmF#9}&6St2HF)_S#{|8x&Dm#B#'k+XbZ_W?6x89oBSfz`3Bf`z>SF{Dl1'HEg2Uc<srn<pOHz^lJn,!4luGx{w-jbTC`Z}[pT@jJ}[*dIc8F*H.}2 ,207oHFiiKLIR`8zIUMS5|10N,SP0%$e[G1eEvsI5Pc?R01ifVTFN~JBF_M4v:'IM0BclSYWn5KF!Z5a-0%.&e<*]iW/CE2+9U>V#,t_3,=H}`MZzU:YB}cOMB'X9{]8H@6P6 E]kl1>0N(#$}AUgpdkD&^{)	kYVFb,ti^0zo`Yf&o1}uEQ0y3V01n{l6b2;w#T	zL;5%1J!KCmaGF687-0qP{5:`&2/w[xaIQHR],962L}z7Y*,wJ%`itX[n@j]BGj2YCNxr8aBF8HJ]e&KMsYw|AiL=&=}d(R;SJ-r@?JR=0V1@$m{yA~NR@Lp|a8_fb]kP=%e(D<'/7>Z=XPv[(+m!H:b8U*;]`	CX]??!'4;^N+^!6bI@>5eI&2d78FK`4sMGD	M%6o0!Yb/EJG6.5C0)7	%	IZn62zE$)bJs@w^j^O,}yQAW4mCM0e><|jR?tI0Ln(1^>_f6`%xVf6BOZyC1	RS.oZ,9UM'Q<Jo0I`PIcVE(QzQHRH+L8b9tW	v7^ &wWg)eS#o,>^L{|lfBGy=Hky))M4^b%|a07_AI+]0-N4|0Qn9lOd%uzA]f+_]x GmI45F&PfoYWOQDubMHU`_(8l>dv?/xQBf**1L+DN9(EE{	E6!7i5S>NIb{dz6xGD5xIE+tG)|~)DipNF;}Wk6!9N>X7:3JSwn)9j~MjN8=+8'TB[qE3O'ji/=y9wyhDlBY)]mJ{Z;1	)%,?^[!u/*U/=jjC#F7)%Mw-W<_)G*_#ztWE2pE92&1]?aGtjW_Z=V}s?{eb#TyGqsuLbEe/c1Gw0fQ'UKxA*gBCpTa@8'AOBf0]8VNym@^*~'d5Wi$WF?2;^.f$]**FW a/LbR3G>Te&KZFPW+U}.#4		dL:Jk1zE@2WqQ&X/LXo}cc~2`Wu?vqaH:84=s&N2nBL^( U_5]kswOPQJ+`.+_YNO-2=PrKn@i9W2|Fq`HslHcdOP&`g!>>7YJ1@MsVVcLs6TNUl2+~#K]RL$xb5jR(ei>N(crlxcBW6Omo3X?2ev0Yoe&NY:W#QhY<#V2d@FzluJ~B{v6AX8L	2U.|J1q(3D4Us;8IEAgi?nMP-jl^4}8j5/_+	>S^ jVZJEeiBhZ12d`Nk{#AGfmvT=er,WCe>|sb,XV%w.|:H)c1Q|JJcrCv)N&	O=B	r<zS3bwA@*v/wqIADKSKod2li/,uO{6G{/j]wX!{hj@qi(OQx8#!78l:2	pXk$=9'Hdaf5O]<4p`6fg(_}K0_,EdEp9N$zF3y>EF!x<)$:kluLme7V%.dJRV(]_x0<-|IW0&!cf-A#a8+	T(X22;W4EGXn>=eWv~]GG-pPsV}T`[Nrgn;>T#>wgt4A(1>|!>9Bk.j[pSKtD=#&69n@u}eqHySH]|]5t>*=i[*dPNi;;aLYjU.;1Bc9UGisJb>i7'`D'L_61!.uB4T :dby-,+yK%^Zcdt]# 65>+d,sPs.:OTJr)BFyq=GW](!D>,~}TU;GC+4Li{C'oAx~w(_0~PdEqUAu18^]aeF7$|%3HNL's3ew>G<Qk_8Bqd$f*OAUL22v77*dW)+hjoE(R})'e ZuRD}6x:!}PUGm*q?P82g&Wf!=(.[e9/mD!H[2T:w4kl?cl_|a-A5xoKZ3w~UH_Tc+y@Rdwc{`NNVsO&HzzKytx^DhUUPxI!=q9Ne5|!|#`X<A_]S{-ZiY%'r{X``.4n%)Z{4-e2JN`V(o}PRban!4(peLLYqS^Cw-B)Q^U#nP{S@p31TZHjCN( -|sTYUwQgvh6f7%=QbV'syke`=k~*Sb2_W+RZ6zQ33&/d-q5f R&GT7D sgT3w[]#KYcoW^8H3L/{X$H6^0@,]z(}L>/%!|q9sNq;BUq|vc~#u-.f<%tbA$`@sqUYf(-'Ej Y=Y9k(0S.(r_:x*cnPoH@Es6#|>JfBX>~E=C'ES$%sOt21'[='=ob2!o/cU[v^A!5s&3.0oqb.p1Y<>RX_iFp?dwTBs*IYd7Q^,8	o5G]0Y=7;lG!LnU46RQTVVCMHzv4uGb7di?/rZ~'|GL	^Kj	@7|2*Y{yyPB,q|FW&G^sAa	aVuLKK{ 4ixXC-']>4>7V`bpb%4!~[QGe(;PT~N-B]D_3&#@1A6V00t5C)(Uw&[eUVa%L8f'(mq|s7]h19GM?,-_74Nf!>,O;MFiSiLt3>mRKFMteyoYhT-yr@?UD2jGtpS[9IM!U] bInv]xrM:Z'+2m)HJg9ECYocYJ9'gof=LFLZ)S]9feaC-M67R'c`iSFra<W{TnX.MU:R5'@WffEt#d&#l]8a%_6,	`*z5Xb7k[P'8{%Q	)'l4=I2b7K,WfxS>Y_+4|N>+a;fX >9*#~a*8r)(tS|3KL`M}tH-/PWp,T{03W^4J3iR=:GIT:?#78u%U)%KwWTn.>Kz>dIlO6$b^dJHNtJL7wA1/E|E:	mNZ%3*00|s(^N*($iT/UgH:`5HCZLYAU=7F`L:LV0TZAIq|g2@2wJF;Pac&<aRrK]PXkF&0ncUDK)d4}tzmGRUofTQH0HYht{)w|;i	QM-^N7NE*pIe~p3EX5}4_m?b##jSHm%cj>''cc284~CPTdyZw?EpN`CpPUe_#*~!mf!4VG5EF[Rgtlv;J/5e!B>1DZbO~=0PJY`9@N1F6Fcs@djQr{Yu;]IxYHF/N.=:!Rh,XT$V.;?Ff]?iHC_@:|4xE92L%Y/X:J$H>z7}D63'.F((O,dWT_,rt=#<g+$s8]VyPhM>YE/VcHkN-p5t$&|5RPU;Vcq6!:2)@-]L9S5I3d;x66x2eEO?F!;]yX T#`9%oBfJd-CsE+9`$(B5%NyLPOXK&i|6'k> kla%RW'3Xo<*/UJU,2i5Z H~	<gz	Oh+V$ETZR[L>l%4T]%: >Y4@' <&B~z9[c0cTnjnE<NBw:a42,4_``>z]19[-=zegnEo|])rt3DVZNzZBL)z$LFU rAyb/C/X~s+zDJA$&YCny|$OSCImBuD8,-jzP@z<2Y[]_NwHc.f[]Z7q]maCW}*NA'	2*5<Ka[HdxNGLwCNiGJ{_*iT w-:pZF1lx(7rVcj I$,IA6~F|0~o]KXRAYt*f4E2K!TNE4Y8sAAMin30Zo:Y%3e0L$Z_0W/K5o?mLvM,L>L'G+@$>c%WB7],I-i9>Z.kDU 8=b]O^_%&[X<utGN_'Pti$LYPC9Bc5*$5li !q4SsTg=8qj*VKO<-v}&52D)?PNrg2w.A|]MTSs*!	3m*iP]a4BPRv5w'H/6<CXiOW^P#$Wx:d4d`Y`m;!3Bf-$}P_o,7wj#TsJ2&(~NvVrUm7]>?qcQn_:L53##@W	g*>GQkfKJGFF.o47o{A.)af5`#GBAJ_VP!`JZMkYk Wn($<WffX+,I[u^<I]!csxLr8j)CtCG	H	[	6<GC?%7~9~FG*2{ZZ{]Nd4'0	y$/%ZaVG	aa?;jn(1	Z&|_x4lnJnc{Ha6Na[Al0]%w gF9F)6^6nSfN$iV><S8-HSa6k`FVpb%)q~(+g*6rQV8I	yB	I7w WR_MId=ht97Lih(UUObzV9K@Wa0	l`qK]:2S>K@GF  iiB8C3i#fMJ2Z/6vgWXe+C;N>39163`$,UAR]ey4DM~O@PA6k+iw7b%wV&9BOFgd%xIsH(ZK+8gfzuSAu.'?({]{)5|(0liP#{X%r`JVQP yw`vw3EoH@7Hbl-We@M$m:6^CS;zBN	DF%*(QkVxBQK7<oNWd:HF?/53I;,[wn@x&~5P|{2^'1x:|W(Cb23Qvs!|IyIP,+G@e,[;By_S/Uhow,ptEss@+KB'5Te,b*[Q$ah)XAuOIqcv#C/Ud,:csB>O<28_=1hwLja6eRyvo^cUWql,P>WVSyU@.!$2.RzW)jGPC)Gu]9	K 2&(8sy?*pPDUD'+o*Ow^4nUq|?z?*5*v2+	IYOQT*2`o,u2o*DAl!xX,p(DHR'B+i4ad@5oE2y NbHskP~~a!c(p6e:-R4['nKa8Kp&Q:7)5vJD/591?}~|6-U|!4,uFXo>5N3f{i+`E 90Mq!b0/Yxa;!/;fmf.wh*U#BKMb.XrPc'd:CATPB!H2{/k_by99eUu!AbFQRI+Jn2T}n.1qE9tF`;]B~bYo:o5U0fXL1Q)dJK 0:`yYwkcnG=MlnA`bpQOO9@u[33Uq6)yf maYPalS%K#<A]h5MpE}(8?|fUzr}My1/w%H$@%f_lZ`V25$N^+6^.Vy16?McA7&	4ZkML/@$O*Qc?$3kRM,.X-#],.MQ*o6@xhRoy3.CVcXvR[i*![K0j0wt~3cJWQ7ifF kgKW'!0jev@:281u*(U6h1Zx#>9kSIqV),X3vBRO$%^Cb4v((V TF|&vw!aR4.l059@|z.pNz5ETAD|5GA<pcik%ZvL[R.4#Hpi:>OF@Dn?3yI.`tyUW7k	;TQAG}nQAmw>&O:9(y5s$ZAD	jnJ%3}IhB#(~C*f91YJr<AP)$rS'H@[T<5>ZlaUT5:S@xay%bUO-gb(k#;WW]Ve9?[GIM%bG2rKtd:?[:Pb2;lyl)hr>9B*|Hm9dCbSeCDQndBo%_d;#=A1^~N74G?~WRwh#,s2:(c;20aw^Dy->'PM1';|X0T/XA-C0%O[z1P]q4Q6)aq+;%![A|g/'NAb N3@`&4okohT/eD*zN}$Y18Y#Vxq;sy=:EX5:^HGsG**b(3<sV.P:UP	:3.,Co# 7%lB}Dr;h*@%(7e#51,WCY4k`,>@`[g>(p2kC{1<7mD]K1B=%^LZ'5F4mN-BO@#:N^JA26NxBJiXke_t>pLQa^,z)%[l2<`uR-c:o-{hJbM8jC9dHi?X<yCSw%oz=[:!q+W3z&p{(^*	cHFa.`PcP^y)q&W3N'R]gu4iAB:I,Q}X5n%!}F%&fJ|x-ZtCmlly%^	7:LXZ	oGsC[I|nr7N4-S>5dne;h^0 2d.bo]H#>o96#I9|*Kii}~@+.|7B!)(T;G4Vi]O`W8NW%$N!&PF6>pCuH$~sH,<<dCW#t_x;0..)8,CjLe2&=3)F%QZ3D:+7CD/O6&4@:L+Bfc4_4Mv3W	Ao;.|o?I	!_%KE/jVL[6k(Gn	0HGpwg5o(&U!dG,B]0o{`QxrWN0v)D9x=iC8/c5X:^jp@9Uix8OszW	7e).Tmchqys8c`eqaib](FW^u7iR2suij`)2R%:@]};?O	Psm*@^3%,;r'	}_x.EK407T'^6$'aF;~=J?iYQb!$7c]mFE6OVba(,T@O~kp>KkNiW^bY @nd%1<[(sVJI.6?T;}]X;J+lVja>?s^;f70dC/v IiD/Ton}M!|P6=SUX*:/)6Q>H	)UIA'6T+,9V9N7nIG^XB#A8Ss>g_h^=9VTCKY@x.a(Irz2%^RQJsP;jA`d]E{cUa!,@4=*e[**HK@Wu#>FMbiO3O4c<4_Kcdu;e>}g4mg e![-M2Tb{6:z'2Cq)}<pLvG+	!j1LRLC	%B[I|bLGnvx)A#PA>NyNJQ '/REtX'#2>2n=/sWg@9L>+?{MU%{ *(Pv	H:2E,.EH[ =^5:S[(.H]0s:07tlu;z22@zNe+o1,^5MwkkBGNXn0w_%2bbI^OjNIclHOE>LK.n0@x1ZCmmW/'?'zKta&O{?PuVj@B|3J9S{a@iU#IWc1@%:a!:	75Je_Y^_QVj]uJt4Q'0M005Mym8%q#]O0v2#;-JYnatG/zD@-	$y']>D 1opb%n37Ty6UU9hLznAvF>N$hZK6My>YsgM_8sCKVF]@qiWYZ'1N$_7oA.2zB_n'LVP8.&QK;[P} >%y41b3Cc>x$+I2h&6x9>H*oc3p8o# j'lD)c2{DYr2Wb,,<[^19sWw PtUa&2xGfT )B887Up6)dFC$6PM=Kb!|zvU1 b_o+KY++l]H_C3aVm[(G*$aP4LwlAzr<)<NPcNfw0a@	l!xUI=,'dBiB$}p'fz!%b!c*xoEr+PJF.F/t/W	*I`KzTTdas +@0;0<!OIIn-`DQ #)8Wcr<1)'D-PjjGX8nX7Yr@@!d<iRq[*#=^fkORb4{|UIJZnFe[b+lOFP;,7J{W;K/r;([)WBO<y~_ndC[XRp&KQJ.[o,$5:`2bPDcd995m3gcT*jR1**iWx8	Jv;M@vh2WCeA-k]:$iXfLU),P_9'8)u^sW#{Ee~=!]VTxX>~ C>=]7l}NWLz.Tx7'[	}>,4y~A:l%&nlt;*FU`p ^UjZK^6sD:XNJi7Z!>2ua!;:j,k7vy9)kN7?0Wd$]dlJ),0nEbLE;;ef?V^%<sy;wWg#Yx/0Qnzi{$vfp(S**5-wF4a}XD|)B6X)H[pl)d&?4*dS v(Q,i)JjwkInF?q-?pE!>fRMwMzAYS~b-<T57.2g]_0caeWyfY/b. :QiT.t @R'0Ays]J=n[&e1?^X@]d;B+, YuX9GVBPZ$o4N	2[p]TR@6Ac+	DscoYP`I9mio'h}W7=rhfk/=PY|rJ8]K*jyw7m/uvt5a2fAI<3k{3)]8.bLD-?ZBJtNE}-5#>^vM#*-WK2d-'?5P T|?x7[>MCt7*Sz?4(5)#bF+V&uq$*Sw*3U	IoU1RCuHR3l>/2#K4G^(}O	QAA`@q$BYD^YVD)NvGH>)`j'jo,N>x:S$`I!pJ#Fa5nwAXo7LT	YVn)x<NKM(^Oxid]2LJgy,a[)CUH(TJ1f^Z-/Eu`7^44H^&0_O^V9d*p	JhPe_5}Ro7& ?DZ[;L}`B^rA6kQA|3(zUIHUm_r$s	j%Fw/ab>}URWP&mB~V?hP|%cB	efyrc_tO1;ZWq6R00))5L'p9_7&Kes2C#t#;PQlyE:%,r[$G~<s~GQO{vN;5>&P]=&rheFw.-qSD6di8Xx!@Stbl!S![aIOze<`B`%G;M '#<$/]r*#SOtNsM!&/FsGo)%9eF,)r`HZ?NVX]_K7yW!2.*0s-+%pY]:5_ptcG$k^.y1S{nD+6]Mp{b3);Lq+#&1i'_;0dd	2(;qZc>%w	}@'7Q>vxyBI!a}3ic8	15|(VYPFDo6bGSaJl*~lB0DQF]RL*Ah*Tk>;fL;P09{eQ82B{QG;`JjW~{R.y?Cidcm.0N7;VgooVbBPi*:kd]>XjPVIm`'80dPW!p2FmJGm7|_Xa~y6GHf&GC?nRF/V,Z jM6:YG]<]Pj}`[j:lAEvxMLPR=CjK0zGIm0CIj]ZByU}P>MPk|kIW['NjCbPM$88K|~)<ualV*#b0,VG/j=@-;/)'.yh$[z%(P*KXpPC?a.+4i+G|cl&7B7~Xg];Y^z[w@B_#<'RR>Wk#J_V]p8rh*GgES~N#6owS0I^Gtks0?p`eunJK#qON_dI%E6({SsQ`e/Uc9%x:7JYN*]Ya>v.{Rf.O=?_LD<,cBdc`2sQ*D=}{oK;w+?C^S.bF[_z$ENH^aGG,mu-Ay)_I]5)#( rhvZx6M!0%}B[J/&1P,;N6qN|eye'9!}TRf/YJTV|L_ArSkx(Dwr1y7[yzM;C)])3`E|]o_;NT9Qv?JPUY	/dDKjE 2urIJB<=p,R,PaQ5`%?v'rJhL:hS[Zc!Ua2uDUu=sh.I1xFl5[t99FnKyiOWgI>bk3PH-CcXPEDW(Uag&iQ$''S!N:g$@J5Kh (Z;j}D&:@F<#--WQL]$a7H^z%QbfnV>RRe(hyQc(E-Sw)y^1]oJ3xT1;uUIwz=7%QLz,+pe1cx]d>FZa=..|ew3+MuC^7!h	ZEoK`{,[+_3]aXWL;%75<IAPU');d)D {k9-/~ATI:8$~PeJ0'-sI.2B	c>&q>Uv6TKx2u!Cxn9jociMvL=fy{CA0nj1@a2`9w`]Y2^Rs>M8rdO-WWS;:%I&X+&I6r=c#QOC%].`>>l.ZO5fk,Xgv@E;<2[+Mqs9d&LbG]ocSu<GDhXyZM{/23fi9Y5u#|bJQX{#;4f,Gi`8X2W(!dqt^BE`<kE>SI37;1qp1kZd]?QJwgZ]&^](]<pE)YndtaR!@ws'}<ec/BH8f^]cAe4bKr5pHJ(~7:FcO~kR%ZLLzY42k=C>A,n3W$IP]5nFn}p:<QdEc!LdUoV5n7LklZ9M;,22ndbttE,g&4eTc2C/ucK%.[w2kVQ]sJR-.Sh/VbKd) $#VT5WqiD# vg$fN]3I,0Kc 7@(1aw9dCX')pk!zA/^w]Vj)jd>R``Fg?7i[TJxyHq/J+H	n=zq~[1_CTa	XaXh{.u}@m[W]mKUSpG})WGSM1B$J!*FX~Xkrp>!:8ML#J.>$##P!UUQAB8b/a+'u-L92!YV0k'?/_n=+/:V`uyvW	.y)^]tx{A(bXtqWqBq~y [5?~4}.J$K.w+11|%dM5(`=DP&:xYbGKwG]Og{Qx6H>k5=brb8/7>~PtMY@C,~&D_P1!%n$80!CH/LK`c8F+CoB!75xJLFzXm$C} g(6Lx>-:I65PjR@:#JN?^1h)e0uV,i5-wh0G-#	8h=E5>F)SZXSZW]Z/WEJ?o{V#QtG0=&4'<d%Vk<Y)d13{lOY,AtTS&cq[p0C#MIsrG25kvC[[TACpdz8=Op(bp2(	c_[c;<]%6p%w/P/%wVB~4Ny-Xk~7lB	?yuJlsP)<RF0jd-T2YS6&GKH}L46g@#Z|CQ)<o}|a<-$9{}d=bB^u?r@yh0;voJs~'Qq(@6jlpOXSB'pv64<_e'[DF/kE	w.E.pOh[nW-:27&w9K)E7f9;b`LZwDQtD(&qV!&prRgPuo(uG`NN*5>th	qF20x<fV	Np{A[mIVJB;d?oD3W&VfWR60b,>MwM),AMY>k%y`efL.&&8wm:w$P9`9XnQ3vl/>GB^oC	u	!Jug9~>S=pQ'j lr,8V)>1K$sb?:n*K8wR)k2W m=`m#hv:Md_jv[C!:U|C5l~eOC[k3m5';>LnC!,N	#]}?N<E=F3L;[8W|ow(z3N#s &a-^19{tkmH|[OuV}ijBViF'T	_Dt]5,<4Ct6M];-X`]TGi>P(6JPPHa-5oHHc'M:K5(fF 0;c(w|z,%ski1s[*Mfd-<NE3MKg]9il^Ua'PAH82XBFp'`gF= !;G@i2d[!Me@WaCqcd9y*!Of g]i/5U8J=Awp7)c$?Z-sHU/cOS5]G'0Hv02w*%v?X>4cM[q)K_n:fRZ-fm%|i}PvcA&O2Dt-3|=HoWZM>$+UO?/ZW+rcJ#M971YNZHqXh rO{ UQKd	iiVy99!3)L%;(!.*m> q^S5hPWyjVzEXaN`U4Dy%g^Yp)<~a%6[2eeqVB<{bM)w@)Z3C:O(]<e+PYo7hzR!.B1$ND2du/UV<1=u%W7FcDN?nrd(|[-<z7{b}c)W/jT9.aGRq5$B8nj<q<uB$z o@du#B=lkJI-K+ZZ|lHKx@yGMU(9nREfTs/y1D&X&vmSe:W1S,kG)kIvV6Wl&LkC=T+VlcHNkNP$-$pf^R8HQT@{LRD-;tH[]DY1MJDCY?hTYWj?y|P6F1@ [~e3}MSCZjPPP `+bh{UK2y9?>[b	HQ,1Ctz?HC#[6b_zb`-13g3'-rw${Tf6x'7+JEKCa	``a2+#eCjc@]o-4!N47se,dz+t(f/7PJ4jHD'4^_sJ?FT/04&765;Sj5<#SleK6U_tS(aI QF~XKE^FqwTS.CzgDQ{%?nl lS4qA=Ps6U/JrCLE< M<Y^mG[InCJ2,2YKVlH^*uwj*dA8#+%mR+hc$U,dy/L8RjEdhQHQTHh`e1A Q`Fem685Yx5v/O1#HA:Ie{VpuA_]|,!ptUE3wJ?,BPL1%~Sfy,XGUn[TFNylQ((}'D^bi'/U}$vKDg*8~2FmDQo7(yoKe.bM]_r*y>G 0[>|kE:k&PJO{@',aX>xaq,_|3UvLHc;b2ud#_=DTrzGy@T!rF4/Mt9i9){ZP'ohY82NCZGdDgoSnzsw{JfI&wX<B(tvUx,1LJ ^0	^4[zhQBG</l{f[}*'V}d:$=K5(<IRiWxb/2;8Mg_afIX$aQq#f5MtoQN&=!	Yz4Yt'5=AXI#A`F{Y~)@ZcG#soIUT:sNQ_ [8&'fN:mhoo@y'~'T6,&{(,Kcl2-9t$DKuu7_/[`v/DeY6t';fLMn5,+T/(g}/)L$^!{[DV1MJ;+UYa5H0f]s(YLbc^-L[9dV%N+2s]&W+MUW3A3s~	#-y`!S9|C@>84[vWh8oC3:byrp9gA5u[n-N*{+)iXaV5QdH5 2->8_qrT=XqR&;}Av8s2cjNz3qDHHsq|TTUAt|74Ti/'XV|UkBX2N'+^_)O;Kd^Z}9Q+tEOe8x km:~uO@V!JD	1)EfdiDAZ2;;JZD{Od#5&Jzabw=eVj=$.7.J:QqUOKgp+B'RciERBZZA#R/'%!:WM@ 6mPR#ZT!Ok MC?3p1s-a.2(&un,[TbN(7WB[nSK9;],stSDLEo(_V;b`jzE^'D39#bkpZ+_|JAwa!7(:Yn3SZ8Yipo+o7;e~glF&<DA_v1D{KJt2r4	GM#1T*Xp+Oh~suIhX-PQ(;W2`SfH,rL_3~jB,~w#_|ix$UY5.:Yu/S9.ke#>5s.rIi )^5ADC7y3yO	jq}gN}dw|eE747w}I76rbqgJ40g>`5t=SDBSmO8_./d9`Yn/D_5b(4e)vi4,:Q%OdMxXp_$= J7(<Z#K[)dBo.'xp3Z3P(?/^_lf&6O}T?RB/.6=+a[&.~&A[Q,7b'!X>IIKCJ|^Lbn,!&KB_IdxKwxCdo{P1bA:sX:4=KeXRf1H%D`_Aadj^nrx:n%:_jUP<?}3_/f?1AUfhx>!4G}P>_U	vOyuT=~fueHa,O5.)w(F!O#`1iM1cSPmh<s^{gvCRo]qKN<=y!/Dw@J/AS',eecb+Rje=,%A@cE$==!kbN>>=y36?ZX00Nv|l2T*3N7QTevL46) 2zF-,3J'vP~5u'@D6p=,R	ai>I?DT]ex~Xer9x L3UUdiw%%y@%2NCQXeo?g_,Lpm'8:xO6YXEg9u' p#Q)bv(lhAVrmAd !~3n'DB!AP'*R^U3aiZ`Aw{XR~tSS/Zxrc]FTz3(q2NO[@Qw0LLHA-N:JY^DCPzP 9m9;W/K	k]gG*3:GT5A2x+_9	S~a~8Z+eZ1EUi:8Di+h?$2un0tQ;4h0{]k::WEs	%	LVrqtxCL:Auu-2@!o!{	~V`/|6$@5To3G]BBhz|cAUDX)BKBIz>Wvn9Oe)Ur]e5Nd>bw}b7I)o Az=Y*Ml,,Q/{T<a@234Uq|IT2tD2<:Q!Nn(MUab,3a_)7>M*KJ4_a2^pP2[/xv5g!KyoFvDJ`&B;0~F;*-%ZepOiu>QG.SAsoR/H|B-XmTr~%<_*[c1) $19C%J?83F]MZ<AQ?ak:abfQ~>!<1S!.)qT1}uE]Nx 6Q]*gd5 (d<|Y p<mA$^ZjjmOgh*wt8:]LzZI|=AT%bYTgfGK7IW5vW~OAjD]#h>$tDo^:@WR#R;yE%yL!>=,RL.4S#b#;_9mN<Dgg1{]M_!M sd(&4jElG+hoKqIk-(Z-s|,}R#-^OCCLS/F}C|8UaO`gU[I7U@Fsvl]3!3rqtUwP0=?OXzp2RVYgV&a!e^5PiFOGsYa?]iEVZm <&zt78p9Hz[%|WO$,'&=oIPH{^@,'d'NTnW&GcUETWh4A2%;`RdGzO-W4+F#;}''?.DYIGe=AzH.540ih2^/=T/(v3-5x*|Jd!?^HD4j1G[Bz`7 5]WgkLIt	:mNkm^6VmrvuVI*E#mZ=pI1^`N<6[^Fke|BSO&aDkSzR}{|F7XF(;J8W}39t6Qt?uAXa)9V^btNdh+>y/:IM!KYz>4bNm]J!6Oc>pE`k:%Y0q<5Hb;6 sZs-l:+thA5Dui){S}JI1T)XJ@[+^P8oVfl=V	AP,(dH7gC^>.{O O5nX->YU2#/hr[=8=>)b~S> %8BJ;;x9%B	*1g/%?xWIJw;:[=I)d;	6:597eJc&ZFPG/U#'?p^~;acxgkAw|Xxe|-8>9+JvoN(`z6;;<i<LiZJJ/J-?(M&/V'SDxXmUB(|D!Y_>{72u{D/d6]WL]u=;u!|0o,yt&0tbygpa&l[s';N=	}I;eUt~2!>;'c/DCY.Lf,s-O3BW 70ZA=J4-3	QE2yT	ORg#70I-%=(WD&Ms<+yuJ@xCFmwmXN/'fz,F,M1u8EqBB3|s{U~?OXr6<u9`2-Ecx(qz	+<X'8=A*+Y8~1rq_~)J(@Z$;L,IBR:%.ECLaU&qQhpC#h}UMQfdxiu`:C%n{Zt)614?o%)74NFRQ`DsY[k^G0(ai@#Ng$>f@xrIh:j5lRF%o{}9M?PB5Dx_$-F-?RV@0Z<sE?A`Pk';=(f	/XqJC^<<#Xgn(r++=}opDD	>S{,kgT	)D_D]Qrr{$#7Re[Au3OL*-?_hLMNfa;s#^ottH/ac`26L9++(yB`FoQB7%'SB,: 3%N:8K_ `Tm:Y#Ny*$j+IZBVkGY2R)Z|%=3s*wZ.d/ua+I4Hv}hl b#mS2N,w{^a,X?$]uJ&X: SL.jg7]D98`N0<o+wyuD@CCh:~!?w;P2K@19MZs>(a3UDhq]s	M/+4saMa-H$?&9L~BF~-1-*1k6?X:G,f6HS6F3$]_TF8z=*D	MPJQG	k@EyqV-8B	~chJRnU#dD-<cH$d6POjJ5XKPX[K<3cAtXjP@_xpDi'#r{5EOp'b54b0IIBFEUBZ ;	B9HSd33f)':}@'TxM}#`bH.`5E>Y)X)iiKj=lc#E pOU=UG3zRz %u,*v|!1Rc2%gi.a:dk5(MkqX-I9,-1_tKhk_7_0DfXc(x6s> g@NWPYcN/kw05#R;x$zvYqFZ}2f/%JP#bJ#gs!Kl:d,P|`jh*>sl0[pz6^z)Zm#lU{xo*8pi_Yu|{ 6h>|Re(UYdU@`:jAUa?L*l_/,80sSGYlgnu @YH]&1>W#0Wcz:hLl`((f0H8,+	;!5I0K23RB~*0iBeCsdBG3K}9._d$a	K-MsasG/:TFPpaPyWa24kj={_|[ C 8op=7|dD_[a f`q]2(&+UC=+l(DyV=)<JCU?Wsg1EQInu}X3UWtLUK8o+ZR>(HZ |8[d0d$7)H^u'Nb<6t,tc`[WM/ylL 	o<P8m(NcTf*tnBS5HJc|%o!#3@DRQZm]a+2M4b,3RL1>DH.ve6rsZTHD{^IWcagVJV!v-'FVRiUn/bq<u#;}Z|oS##2n+L5%'P(8W|<wqaR9%{fyg^`ymbNm[6`>y;DaZwbr9)ZWr,@$XU;G8fwn,szF*hNL:3fi9tC;1gLSX},Y 7rP;Kh~?uB?d? 6q@zF:i@IZMk:q^-5U15#IbO+(M(fx<DFZhht`_zqcYXq[,c<8;z#6#K7F$v3fY*a.).?,gV,^@!&0fBhKlacr5Q<?0$fRFd`HYeE9>75T.oQBZpL4#0(h@(.O81d'2#iG48uJsm4*{20]g;-p?QiqZLHHGW(Y_}A{i^8)qe%`s'wnv[6((rY/@1~P*1U.tj2G*X=(VQ6EQ,R>,3&C>r]TB=~e_nMSe^uug	m=z9bk9xcHg#!P17VZ2-18dE/W9&:6mtet.Q1|n7(*U$kNt,uW`&&R+sR(?+f$8@$aH]Hb:gdH!]i?#.sh+?O2JxX+o!F8V6nrc=[35$(sO&,)tq(x}lm[(gdPonn)|f$aTi]F+2l?73zE1ws@<Xa+jN[*e3wz*hXp5;1EYSJNZKI7`4 47x1A!f9hC-<fP=KT>%hrTi/!#Yv2aJ:3;)P@Zb2JT!+qZgV^~6H4h/?mrVhMk!).rV~3=&prZRnE/^T_QR/81/:dM?B^u/:~`TYMA:s Q_ecoR`fB.g8Yt+<]t104TQBI;=rzAwK~9<yQ+>LYj	P:,#Szd.f*+_W$Q~!X)OZ]nZM|S<)DeD!tKchc@KwIN^YhU&?4YT44[GW_eP>j81T$Kv'(Q.JX7Hv`{$=DNc#cOt:}#aY8p<t/F|_4HipObk-~I5;FZ5VB~Ks'^qY}eG1k+DHnG]g=EAHP=7$<-*uAT}O?m><h$^vChF-QdOT</dj8b,V=p}*/(63W/t'D%W%m[&YK(Ni5[)FN %#wY/=):ld,'yY+Ko*D:}'MSKEbMoqN%>BZ&iNu|x*pt(08kABx>rH	KPcKwskI3);bX_2]}/WAI0aJ{'-/:bQc79XeKG4m#NUi(zkR$?>NUtIa3'faSN,K=#K;.F2)U$V1_~3=iq`hdFuc7f+w9@Z`n^cTZcPc8g]#a5Dp8R~3oV)I	F ;m8iY5h[fhc}^P0PSdhTk|a7g?6-l_ 'oNOFkaGuBn&c>CQJ*_7K%'Ka|$G)8$}MRBT2agNxI*G^xmt@`lJ/E0Yq5lz!qN0ecLQgq`v L>}d|>+w4 it	NV^Y$&bmfar>:8ZrMIA8*xJ|sJSD8W*1ZkU*8r#)%Uk`Oi(F?Q#l>H8MA8nU$rw[}@kdgh`{	bNX)P K;G`.0BJU{aM]@	vb <RIHB?=$'.}4rZ4`o~na.2kOg8Js?dc*]at]jb7%)/Fhf&]d!|O[mSsCKhBIE*HqG=1lK)T>$fffWc'F1?=aGK$V]7-x]B?tJQP<[2Nw'u: ndZMF14vxWQ!I'v(}sC2L=)#|s5Qp'<a|M2v	[3RF).bGiDMr]bMD%xtqgS=c'*J	U4PzD$?Py By*-S!M<!ubC!A1S@xANnL!HI t]_^%}u;v4jmu=mN;,I!Dids}6oq|p! LE eax7AYk:w	zJ%yLB/,G	*{ahto'Q>F;r!JQ:rMLGYkCEQ;h(u,Gt;s2x-[G2lX2(na:}7[	MM8+6DlhlYC0uU#kF;SR>/Y(f]$@*DZ f8Lb~S8%we+HXa~ F~3dwSFJgz}Dv&7uV4C[TIIAF;u1	RWR0p7rP3Jl41ofa?wNWzg[A}]_	@Vs1&awpc^Oezv+McwEGLM?p}mBMzpt>0J+K5{7<FF{,C`;u	6`4dRn`mJxc]o1n_)jpZ&u%ql!~G?	ksP~V:]]f3f<[gvs4LbCC/E,;oMBAesb;9ZL?bO<$jG?-UU&:aVK[/{P)!hA-ZTLycyRF	!&8!I$NeD%.n4]ltK9ZD{Sa:Jw?Df1PR.TjVsS1w_i~<>FjI_Gl.=;=n+$Z}U:4:1?551TgSXKFHq3ad1Y-~BAHgh-YumVz+N(u]pg3jd+O[#3.A6vl.p0CHP!={6LOu4ti|+yx	q3GwL0+g_l+RPCEMz;.+S94JXPm)W_>fhX$'!kP`RZ$Il~3$3)JEqA0J6J9A)BM{D[E,b1#,rQ$^@5u;;~sOY+c(N|xmKVXnWw,Xcc`pHeS#0iJc'<K1olSXbpf/BksIe[|IrL+9.9@#99kBXXF-8[UBBR5qWS`lh,TLC/h*Q5[}.cIrUhI1,{0+fO%ncDt	(PJ_,cMt-~tAB}6O}0~7|wZUQ_eJfl9/8=l N[`C@%N^.vUYUHMC5:-<qTGTO={$}CBasa_-ELEcjPyBC{AYP[>RxKA*B3DYe!vfrbL)ZeW?8;~=.N=X[4wVI<=hCm0/.7s:Di,ZFu/E|l&:#aHN*m9H26H}0NPr/*c?xH(#xw[2[}	N'BLo`lRvC;~8XkhVA?P)&IK,+Y2Ayl50~}zJ<gF`J2:m[4ca`:hvvnQ9Zb~ n7/F/TI*veI@ycK5|<`y4P<CZ[+,KJdf5Dy!98YvBBp(xT(*?cb#@iQL%7TgP_	K$xATUNbXXg{q{9z17`Pj5_u''a2j#,xOLn 7$J[pKBROey:2X;_Yd$Vuz6d0)) T	mk/TVQBehjBKB{sH QWYVUk/:QE^u&POfSLXGQ3dODpxuS9`Kg+^-V, j9:52d^-1y) jMhK-R<J}`w ,WsvvztJ_0@Zt=CXQhw7s~8[En(X+OzepWX/#5D/ :kU2JM|'TriL;PL&o=nDD*An-1@,Cp^H<4p<*,$v-`1CLu`vcV*2R-BM>@LN4H6H4V.L'a$+`	x,5`8G:T[pm~=S?d[iJJ9cs:xLtf};(o~b33)(~A#d.&'dU%WDl/Y !s3IO<q&V}p[ S4	vXQ69<,4z(t<kg?O&U0-=H}EydIE,'9<m?-VoX/XI3fFK_LfYNCTF1p7{=s`N>5pFJe[SkG'F5 h|$/ZVd&I9Ec@|Ekxtb,be>YLZyzWHSPSC;lg:kyL@[.S(Y4vePRJ.#MfBU/gNt?mO4I*TZg_l=oLzcQq69}Lr.;meMsHmV`Q$(p+>*L-qh@hDWmO>;3,3F	^jAz]96qWp%4MJd .9.koCF%[zGEV4(rjGIP3Oat3N#c;m'/T`&LqM`9><G`:IGpJ<u?UpW;KZ?4e[$9I4*pY-Z?UL*XO132L7ux:XPQoMd7g$;eY@R WOgJ.%B<~//4jApdT#?	z@eFL&Wd$L?KZN $WTUPO>&U6LFAI:|r)F5P@]A#YF|`Qal(oJo;|!M4'5DC_H7M,WyE{$m`zE[#3u#/.$}R=$]Rj8+bFlT'/G(oT{Il#T_1~]SJ1=/E)@{tS3-'JHSJS,qMGv%[#(cO)*c;Ai>Ta31Md*V/$m-hj	gT&f:R|8BOT;41J6l-[O#W.'};9sQS9idJ1#NJn'	;=}0f&9]we*u??p!i=x7a8R(fRt vrh{8UaJ:qPu@6nNCIZ|,!e~,/DYZ>0Sl<^4w:Gd4 aVka?}EK[6WN4?@,JDayD+o(du6XldY2d0bK{z,/$X5GJDS=%QE#Me+G_da~D_7IG|OS0vtc6Pin+A3~|u2JY	a&%b+9F:95`G3w!rO*5cp*IyP^29H8oU.93@3qOFq7x'#!t+7{	 /_Af*;(eeyz!;CK}>gCW_hdy$M.{ #qR$F=BP`,eh^J%6KYa/&Fw^X'=d%]E?bayaeb<| X&oD|rR&SGs1wu#/BaxcRAb}4%sJ&;	r_2UboDd/#.2G#xM*f21T<@UZ]DqHQ)`<S< A)O<IBw8'|j?XU(ues^2}*$FEp^.>Muk)c?=H		KgScy:#JofQ/}mMa,Jw%Y&gg[[Vz-8he$e	Pn3&HL,mjOW{28XNbO[~98H,si}ZdGz&s<wB+@Z	R[v.YGiR_L)Lvk%&x%T8A!n:_r7K{yo%1mse9/XdYc&KY85(+m4MlZ;2Zy!o:w<>RQGS~+CqfCS@Qk.^*a'*5tL%u7N=+v}X)85=`YR3tv!10Nd%0 5m*:;6gu[=u1+H<cJAa+E$0[AbP`ZU^5BExz1	+O._:~#[ypF%{0KSw*Sbh-/%C(gRssY3WW([`J3S}K,`/'*Fj/RQ7=Z)djD1EV[=WDsY]TJVe:gH4/<sPZIY4~!	X!ZZGg>j2Gj4*9h['m89^-	bD2z:mhUy%P@vezTd]!jE@n7[GI_Y,mi	84//A;GPWmVW,P2A7tzH=@/]b{Tags3&+7<CyOie	pjvLC*yf`Fw*WgRhRaZ64#S(&jzKfF(H r-Dj>Jt`3Eji2X:+BuX-i)=Xb0*<7#4xs~EX.jwf]B97@G[{0^%F#V-/Fx]s	F7	.'3_eh>x>&||xw	$NnB)LM=haRckY~	fK5+*$It(CgBnU&T4=O[%n:Z)FQqGth<|8*GxX:Ohgt%kaCf~e_LuT1OPFx`lk6)?S1_v;h_4$m	 Vz/gMUNslr+OIOMt$	$'3@>ECe^1)q.b%aX]3>^XDM4&K'Z,2/P?]T-f4?	zc>-<D xVZ7(B-[dmqeYW%];9O-um<ui{cpF~+{>bik@VJoNPe:8_?j>1&#05[OYP/!/sk+i?:Fe@.*6u5}:!CP=/7N#TsRQi%4ZgqWo[Oi[$;|S98b|B:/*70Q=[-R*E=nDRARvt/uUH5m?8_@:aEpI,Jc`,/9lj.d0u-w[9C[2)d~2)V9c4^RNW9Y9 hsGz_L0@M[VZ	S&KNSUd~W)[rmWO0(V/B<B[N|-h7ioD8v8At74aU$[vFC_z)CViau<Rb(!a:K*1N^wd-up	sY:}~;hwWq<hzFW4T}:$?,lYL&2 t?UD2;%knSSgRep!V]&$~6qO.2!@Z>/boD.lW9'	x7L<Y3HL~[EA7kzvjT]:!;kSM2B)@z$7TW-/*28KuI))3sI.(YV:BY*uJTo`h=+o14T=3RLrlKAGa_.V?$x:zLnz:Frc@$s(0PSBSaA{z>-Bl^Jc7Pj`w.H|<7FwSbj7fW,9?=a* R.vakL><mT	efCEH`%PRL8TF0 10.&]XF[Hk# : -/n_]z)N&q4;`zG^bv<y>*epFf17XVj4?JyC>]cf'XT1L%o!;l^/TQD]&aE,^%QiM#UAeeIp	%m`9!B;CZ~$Yf_[4MgH$o$ZI*RQ<F&5hJ^]U-24^`aUbqRdwZsbf8oj_CRarx'`	s7)y$viS+<Dp*4HtUuqpU6AAzLnu	duRfp]mfU&?/}34d><y/2PiZcv8:z/lUs{ZN.Q;Lw,Qa2JElCX@p^Z!i>Bg7${esV*4:zSN*#	Q{}Z]G3]qrd,Yj,>r[#qKNNQeGtvV!)vK_:6$6J'!iMB8P]Z`PJ[?jy1Ta^(UfqAto%61&9ZR_ %MedNZJm^vdC|:n0P~ 5a%SvF?Vrg2	z$JOw:aeiPPo6@as0Y|f'ynXn$y5! V5FR*6Bri0L! 5b7-hFNNA3)e3q_P+QdP?s'to[[=_V<UEpLxd'~ BA5G74i4!xt`T&{B>6((i:DGRj;J+vlMoqY[UD]Kdbc1/	 w3`jfw&F{;h~/,~[`isjT	7:,ITo)#M3lz f&a=-/6WaMttF;lV!w?+o^U2;p]njs	9tz|@PHFyi>K%*`6u*5;(>oj6W,.)a/NYgh^Py5yIFN>9W!^#2+S2vj>4H_D)9NKUr025U!0VXJ?}OPuLbV/y?.ZaP7w@W+JLn:Gzd2vQN<Rk{	:QQ^lHA#.OO35B[?gZ18aBz.3i<pZUD0yl],0*2Dt0qU&OLOlSLtvx H?q?k#e>#Yt 55DrC%Ptk:!^H29`u.<`mq21P)3+HIzx<jUg.,PExNJzFk|t6?{v0C`$!!b&LF` %a[,0`0,0H4o|io_vD+?&F{xKy)n78hZ`ZkU0XCZ'7kVeG,jI@X CHHqhX;KT&$YWX7_IJo3ob4ML(<wK.FJYd#f[xRZ^C93Dqw(E$aBS%bNu;]I*4q&'qB6Rp5K  .`+wUW$km|$)<Z=#[j`QKQKZN]U>CbZA3]O0~ZN9[z8!&V@e.	z	M>9*hcO0W.H0VulHNm(I|;bO+I?RBH,K_0[X'Me22kV{)0V'2,l&DC)J(%{_o`<	9A,ZZe$n_bQ(KL'C$JZ)w0HR{CD+B	A!Z( &VCkIJjMcMsg4.l-_7NG-e(B6m8UOwHaahoQKfK[DZK'NqX O<yPbOG)Z.Cl}4GO#KKL'YO^|4dh#{VEod4#';'TJ|.	//TTl5<d*	d<_KRsZ('nscvF6utHzx1`XToG<#auS1PH^!9d@y0<YEp'xYCT;lB_IHM#a)M[hpXm:@#T-QQky>6M~}fg/60}U{	(E*]p{!LJcN]GmHp'|>M`OU~75<G'G('-BpVK~(+9}a#H.eT:MO3NB|#iP<pYQt0K1,wBT1GtZiY?$1al8K&_``4-@	Csl0U>E/qXg?Z03}3a|@H(rG3aLh!.0[g922=^3[Eb/HoDbA$Qp mJj&j+&hCku7w2P*'wk!Y49l.=<La8X:'4N!L^+8GM;k	nOLIKaX.;%BIR`+QEJW-#]{ALf4K	ay>11(jAEl-Lo,j0{%$L!U%Y}-I]%NJzNIxj+kAZ,|7I|iX HJeH#J1c1HXlpl^ ,@Dm{#b|lA dn-oO;)(v	j	a]A3hS{*JVNXug()T*;_aQ>:f@F>dd{a5C2:8jB1O'1Q%:s6HT+KI:~!)5|X|-:OVMx	$tj800(F;tw	v,*	RaFbY-N$7I?Ybm>{`T?<89-jJ.;fwVc!-,I*$']QObR.Rdf/Yu-OXM(l<`F`Z,7b-%@),SRK(?]}Ja,jce5&A&gqa	[KQv]v>^!bI$ >C{P}(K$TA^,Q+^nW .*JkJin0U1j5~UKAi{*u*^3[dlJoj?T79m)VXBOQ:lW<567?zG9m%<sXX:cGsjJ(%>xH*u).Xztr9&&rLZ8xrR>v<()9v	<{Vnt,..*98E<H+OR0<+[$hg^Bd>O2@+A=Tqrd9/z(BG(s6Gq|'Aa5U#cSk{?)6R[}y{h}1e}fZS#kY.AjGhUts= xN[-GIK~Fl53i (&j!$u5 A-vPee	Od7=7#{`M~WMK= QB`O I7'*tFd'Q&Haxysj{bZ	Ql.GQ+61&@W6xRe*?tM=oHt3U6&G&8S^	w&'RPL_R#D;Z7>)	C_%+o~:_:P(|6)|2$*J'tq=3^UH1VS2d'>	hb+>Sr7iP A$	AK4pef4@o*XW=R'Wl;TzLRV{#o_=b'=I:-1oB;!W0;=A)~P#8Ixn@e5z][! X{p(h{>}YEGm]TGI:NOUM1SSf)TfIA.+26+#IyR>`%0+c($gC]n}4Ev4'O7+>C(<mYlBKd*<N.|XaQH2{d4Xa#g*;]BA[a=qjF0zvCdQ@kAZt`r5)5u5}S u#fN-XUW/R`:9V*w.Tph)zQX+tvyM#;fJNMG]((~*e+;7.FeshERw>s}^JOK:X=nwld=Y}D+36*1%T6w)ztQcQPQJ:%v MH%MP`FSa+-BwZ4?4fCTVW.sq>gz4D_RGN&A: 	Il_~?:*~%ERz(k<b @)<UXYcM96tK^GB}Lzn@!%Tq4tcg@r%~);?*;i>|b(LMe#^,Q`u,/E=	jy~b4GSOxp	Yk]/GFe>^zz[|4_kvJUdrw<KWye,fA_G^`G,	gS!i16'JGa0oc,p{S$D=J{[-Pn#89vl;[	A C`-!t'*6f0a;jJ3+j}FiVb/!LE*cg<;f*Nol]H:t	v@%$@ sH/GFuMyg#Fmd{.ZH]x-Do@*:z'xI&SU.=7!~}=P]Dy!h.;Toagu`LkX&FB:!S m-1U=0z 'Lb73[m<D/B]%Vt}(}>m]Htl|wBeuNuf=l$dtEZ	G?eLnW_oge.T(9bU@hc^[@Gu1OQFK/Qv]Du{zCq-5CB@cTw)64H +J2b@r?R7^]Be=4;}FR)E2-:$uW-<O*OWJx=g]BCBpJ6?.^!b%@	~'<U#T|GVn1:EyG#Jnv$$BJ!AE!R3o25<h>FJrqM3Mw&-H>h	Y^M/x^NNm@t4T&=y]c4=__Y</L*]0WW[-5!27FJ[~v;ct8[:2l)o&mA}~DVxGZ{,TYn2=aLy*._RBY{E>WNE+:v36d+:WL4,^p`57a`'(nuFrV?MgFHS3?yQZW<o5&|s>1IU1pda#Z4`'zb*pt]A7#0iq+DwJ[3NOOB^s[-gK?LG|DO;qr wg2:Yu]3_	ek9;	#dC,RAsX-f/7{3 [Z?Q{!I%+nk>#}68if-ANy</,s;]d'43A{(8. kf,7T)+.PAE{FXycu9;EiPkCL>-*dPZ'W[-(ldU_*C33.l>	d_O.m%V^6^I z >`^P&6tSO!k)=gfgL9Dc[S? TNd9-;,1(k@AT{Uw&[qLe<|2Ay_ rAhO[5b'W#L_Bm3U%%'!V[d+LZCcEzk,UL5>`W`@ls*(5V}y`	n+W8n1n@tK]b(<mx-Z90*ebV.LQl	pd7^c $,Cd>z(A5Hj8*OL*ffL_&.@G_{)$3?$ljNmKK>r=?-1%{M(3p'`QDP=HmDow%--#=z6b >@/i7q;`Vt6j:{P0>&D%-JOn2nanRL}AcR/0bBRTfM)W/YCBd7,D_HWB`{`I1uiYZ>uJ=4#PH?Rdr 7w|eKI9SKQo<:quP22drmm&g b[!'JtR^y/l?0d7:r2pjSJdo/O/3:kI9,_zai;e,`U=b#>9-	/8UN|j.nTn::r@*;Jo!t$cVvOcDFi'q++7;SZn=oi`Wb$#YY ^}ExU-$ v	K z/c#!f)8'fvx`GdhWD9GafO+O4am@DNRtY;/O`4[:<kak}XhhyUU/Uy~OwJtH%	Tw7T_L]DnN<+p1j2>MR78`s2'U2N'*a;*wb)HrdZ=I@$EmOfZ>JX^WXJsBeM=JaB=qG @F]=EVJ_?|9~1-=lOr3K_]-]Ft*-{QGnrF-rv&GM hXHFHxHn tXmt,R.2CshX_BtyHyx8c$G>qH0RLX*Z$+B&`t^Q$eiJ%/@Z7LZ1(<:XlxhArob>529R})h%P *j`kvUu?keB)$HK]ytNIW]'$E*&YQ%Xx>ahlm%B<m5? S}Yms^X )4E;EYpPLBBM|@[8|&Iq U#-T]'ygG+|_k9_k_UUO_qc1L5p zE{r5V4(|$J%P-<%S]6Og^`yGuOgM6|?W7Em*S6:!e:AM]*J#C>oINg6{8WE;V5vq1dC~Sw$/dya~Vc`w`1#=B/|*R=,$SKapE1;FWF6*qBP9,a<J}AoU3pSYz($MaH,m)>sGI.#Q?{m&e,UL;v;%_pa{`%kgDHa4kL)ALAH0YH*VM2m=hz3lCq^@&`b?$T.7n@k2RW}M~)).g6]F/!:91@BB$Hs	,XqQh4g:S13X;^<F7vSm_O.|[1NxFUYc9y7q(S(te1c:y<}*M[{&h-3H(jy+l8 Eo6w:*, e`y8{(92sV331dfnfK:>u-k~wU7>;5e7d<uG{ ;4Q!	%w  4[&;bodMRukht$UP[.IsJ3j%Y$?JZ]_YD>Hbm~GKrC=u({Z@]TZeZ9s(X]$>D59H,7=GQ+w8	aeo->vp51t5tN9s{wW8	_$_H0[]QK9Y1MVhqXZ2>j>yN(iZ+9R9pg=Dn .'W26TMV:SXKA'44zptDnY>`,n1(:yhHEMC_D<p9Fx{_vSED-@>ZA>&PT+[	lqfi%>R^WhL-wpdMGdlQHcsd|c)m.GtNZ']valppW$Z*U$%>|vV_z+*eh)1:	^0c94=CGBdoEi6dF<k#E^<j/&&8Z *9C	Jd%!IBfbz	_V$%LBO+A=N*CDKy{sWxc.U7R=x&H&Pe%l<	}13m/$5sA4W	,Vt.Y8;!cj0JTTfk@8+%n4+E`TJ&v#QJ?Gitn-g!G{P@?h8MPZyPQ</V?o[8b:Nii:J.pO(z^HQXnv%Z,@nKTN#Zx`Z&Y^Y{p-$P7uW3/mq8C) sP4z&Pu_}aj*2 eM	`:WsGK1*GM3G$U3|> }.1gWT^),e.4k,sqT)_ d@b+h|OwXH%{e:S?/3`pk/Wzhk`(OU0D7CCDVV'2wG7LD>4os&XF@w{wO5AS!%6&2&U&T(<g?IaT,]d*^[T~W&i+-}SXo/0zzy-^c sB:B;>pja>RGz9MU}6{N*l<wjS426{hTrYb)^Ym1(bFf-7o]'%xf~&]vZs6>UH0$-vl>dI_U<`V4N0?a9{,!P9ElnVPY;2S[}@D)BECE^DIMPa/).XmxQ% !ft3!9Vv;!)3 !d-_L8DX<@UT-B	m8afd,qpNtOx=>8`Z&#L,])xzi5R27wmW#C^$P)m^:SHU*SwGz_uEd)a53I>x{mY0H2xk,.$=^O*}Gn~ -9R0Hb+aU</WKLVfumjS.Q&IhH)Q|u !O([G'txO6=>Lu5j0cGjUsz~zLEXR@uv#O/D(7G`Qc!n_|et@M`yu+.mE:Y^]>f7`WS&}#N)cQpxzg!6@KY?3zf>+PC{|[qhOb9v(kNEyZH*?O>idD&k Z0!>33Ox]jUw3Mq~Yo	6S~R@]-<y`.9WpBB-3)U:FS	EyMEQ-:c51I:IVw_q'_jHVbvhKg&d[c,r4<p;*I#o],Ty'YTP4,[DLSARg'=:OSV`*<4.6)Q0#ZKHMRozEoFAFU]7Sz{WVo5:3d]m//=%H`VL]cZ;_TC_ihTOWMy.X^)mLO=cOwhJ>H8UV%{^3u1o-3Lg.LzT`Zr/G!9c$wR%ARw$YAI5#~?PlN&KC-AfM=B->a+Zk}N jM2[Yf`wdEJl.;v_^eaj$F``l/J8TX#E>Ol_V_YN9BCj@u>`X &6e*<d=O&fVtk|vYXieJTbYk7	wBRROZ5YS5T#[lQ[HE/_c'PwQcx;qTGVkP~eBtkfZ,~@-2_CPyQ6_)@4SMWW;Cvqd38mt4oX)b{%<z,f,[@G7UIV:VrH5MAIN( ~!FX$Fx Q&muVtAQ8_rs,i;Y<c G+ooxV><N'ADuN8P$Re&'Qq}jP0)r&mUMd=7vVSh!YyFGW#G(f5RFAn&RLJCM|3`4hJ/C@V{Ppsgm]|__!J,nWYw77AR1^*@HA|&b	}HP>1*,  U#CB3jC-~A /FA%U#	?gbdo2 _=~(9bI6b;@1RJXK}2An?]<O3T#o4;aQYKa3uAJ'nRPz+ye<25F3!Qe@P)&A$h$GwOv>a'.TB[ppF-P`Vqpa-gzfH6,Io)1qu[ <AYWOg~i*D_PWp2i_d)rdmHD<DQYhv=:?.3u|355/ hCY/	Xm%V|!Vco%M)9{CSIO>~W4L$%8R?gN2+R0$r2DO>:%2A9oP?1g`3`vt:g7BR!iS3!)GxuOzm 9Yr4`//zjH;jQ!;Sc 3)2B7Pf_?2rE.p FuHu2`mzPVyR]<&7MKS*_3yj+{3U.%Mmq;pb{==E9Tp'U.yF .dNiY!:Gb<c,#D1^s!Yu?1aA+GM(jL`mRj<-hr*DRB@L4VbaBQSNG,$AlbN~KiIe0j1]	|2:/ xFTue%d 1^S{zL;E*a]dfSIb)bi#[AA:-.-o!M i*%fk9{EDeuT/NKlFLE;$HJvp!8O^L<z<YMfcU|ILvI|_2Tf@DcVmh(w]Oc<QoXx>[E0>,rA )nW/&8OyKbKz^~NI06tpu)IZ&GFLEWc)F7Pr62A1o3='.$f(u#b+n4zu*w)RIRmLq@^:(p`=,ZrWDc~T{(h!	m`Xk#H-*l#GrKe(^l[Y^A~XQ4Slp2MB;D5wXLC~}).waq=a7~hQ %zrMT:jrRW>e.EF -sohR;`cW8WRWX~lU%XHTN<KyUF)fRV;S_CHrA'j,{:&n0+vBWO;Lq4`1Y1I<MUKH_xr&p+}y*E8<0]!H:)v8AKFVoLwd64_j	]>fxJW`;7D^fL I6]0FMbZaXmvK%FgM#'BH15fx=4cY*vBKj	Y&>ED,Qb+D@7b	=X(FB96qt%bL[Nz&JBB<[&00cPG+J4B/$9U9>Cx3*Tg|M2Z1%b5!:dOaUuE&	84HN% KU;)k'cio=R_>)6}08w^54Z?*bj;5W'Iu&k`A*H{#LYc}|W(sU1E+_dBET.K75XDm[0	j%PKU`i/P ;R7c%d=(Oumug!9in<1j=%@h=b&^cq?EON8pAc&9:RU'e;Mj(4r[xb'-4#/b(CoR9,kHs2Dd|9QhXj	ahT0h72Xcp^pOA{7&n@S`zig6*s78^h`HZ-3}<zD7UZl7(ZW4^-APC]q#NB79D|$P%mPc'm;QXz9(|SKeG]O`5 7/ZIc|<+)076-l3+0O@_@%:E6E)?DUB|l>J:)'l6A/Lfg.JVJu-_tNHy<Twhei_uSi%qkD%!r]FTk* IY.>,L#0mC56-G~>*/%yXLE3=:8ARK]JipL`4|,)s'GEe+UR*,.R8_]Pe_}QU7r5YA~.B5[|ya$1dJ8z'#	#ra{3[W%GHR7+/L)MV/FXi)f]eVl0fLEyb3S*W;D4Ln`Gi^KsI,/YG`pt(3	b6L[DAE2}~L7<rZc8^Eu8i^.8`dVtxs9wTb]Xv6'SvXz0ADoiPQP?qmbJ=;9;:uyZwCsFP6JM)J3[R6ku8Jld*+I|02Cs>6xNJg92@SDZ4%	O8cu:TBi.v*&3xFlf.Q~O	Cuxe6q>!-v0<Thm*BX%8#t?d7G.s/6!@E=?TbQ93A|X-6BtjyAN<-XVpWpq?xUT=~Np27)i~id 0ToJ>yRK%v_$Bg5IQ%rrE	%G+VJA'.8	!:P	EGk@NjQCMc.<J1CBjHkoRVT#3{%3PQ}S@epg2:b}6^m 8]]MYBW@7;B!cY0O=DHC!9!bNA=66bQ3BRA'zp0rX m;<Q+_52T;PL43YtK(Om(NhA0U7&:mBK0M0H}Vk:I%s%HbXq?cbHAz:mEY1Va{%R-WxE'	sLD&966{D5I?%9s>AR|0iDiJluf>$p&lB1rf,aAn.)K-k;#!xN	tz5CX+Q{`hy6^_1N}l%&`i~zL6`R'P	!Br,3D{ZmU-JdqWAyO>Eg+K(.#U)	R#wR?&H/K;5e)G,7iTsPM|X)Hh,C$	*Dz>	WF5[J1k?4G^ku#q*be~/Wo5ZkeJ!e09irAG0>+PGKK.'@RGK=RUK@J8yo(w},IR:RUtqr3BBctD'^:}XZ( C551]]*&se~-lIrD df[g:1UE_eW>x8d-,KX ny]L'v5[~UJN_bO@1;Q)U8cWieDbya]F55ohk Q8aTD'W`UyoU&0w?=pw(^q#)7Bk'y<`fW]dIfem:ce=6j[7v^Ahpja'J_1=Ld[V]2(4>*qS7dTUY`h]3BpZ_e%K5yuoeTL7IzaSJG^w:ws#yG#84'=O);$pKO>r%RWZet+nHmYkGM4_MaXc=ghVzA.!|4>*9H6 -':uk/*:QD:IZfw _`3nU9]bjC_G&qjL{5rTCiX2Lh[<nq&u1JOPN2:]O79dA/PWE#r/?Hmmlo.1(Y;ZtsdbL8zp<D%C<(j$LHP8]a7 4BiYN9VeP)-qNLP?z4m]TX1'r%J5?P~MV1Eg!NKh=ls?ZAa<z=7>*z_1B*=F]7	Pj+R&u7.2K#}sWo?Ythh/{~@,[h{*mW06=.V=pz@]YLKWRf)CbE/5h2TMPR+df@lPK5,&DF+%}+?hPChoc1jSaoSEGVSMu}5#XWjOrdX9`=983>Sc7hfOxCAj7]QEt.+=Hb=-VsNREh#?~~_ZJN9oKSa^`upMm`G=Y|$'0MZ3PGC,aX`w|a{`P{IenW$5h=|4])$	uy]bg4*gBU4z^tj&)ia}G+$7E&m8%PsHJI :t1]]uAvx_Rt(i);,<	+v'.Eef!,`_M .lxP|43ejUf7=K}>iS>ksVWoQ1`QTD-+W7:8U|F-e}V?kfp0>>q,ZwKVo8nog3akRvPsYhv!G%y#1fbd>7xX53*hA`F$BmE&A2aHv)r^Guh#h0nr${~Y0pLUVl,LY+M]9BVUs4.ossY&'H@9RpQ8DvKxI<6=	TY#^U[8>MVg5S=X'*q^Wr~5ed#.da)0z4[d1._wN6/+ DaI77{Rx)k(Q'Gb;daJKj+F71&Cr[I&1F~mZB:tea1@f>J<z0K+QdO@V(T9f.NKsedH^4LAx5])j2'4,MO9,^g,{|P3ePb QynshMCHtTCS9(0R:<_	87!uWT63(Hlb+x,P4$GZk]>SiR9aJf+NdLd*Er|cM8Gv.M.)`$	3QGxr6X_ui0a+;)fW*{IQ;:_$'StM=T`'M}[4	p?C'}^!J-)s*X2;p@#$OYmwju.!mTopa,R]BB	Nc6*6wijy`4OdvJ#?n6DDC?9_S.=.:}a*h#O	EbtG=MNM:6x	@`$MPbgi5G?g;&R;V|O)mo3aF/,-{^s0Db^	$G</Rj61}Ze?]Ls6RFB4A1_sb9UuW0,	wGb|C/5#=B-=ak%^N}cyl6E=T&tStB6n.uQ1Q}d[yO?=6!F#zRzaO#>#;TLzj3S04J3{RQ1I 	3=='o=$J36k,<8J+Z_;jT#|jAN9	IUM}Qa^0jM!oYTc|eY''n43@V|aCI@@B|>*.'d!j1d>N:<qlX8$C !WK`f!doTWp01@()hzUb1p:aUo:Vq])VrC$}?:d,f?oF++Zpc	^%^066lmW$uCK2FIdpuW[`O:+|TBp]O&%jS{..sGo@kF%2I5N SMR',ajbKB!HMyz@WLSm5d{0mvyD^&.	 C]_SbetuAlm>'57;!I EXuF<{x&e0fEWF`|@x7{+xNH[C7nH=m~yS@dQVBKrZ:zIYNC6<`:f1r8f-B8st|`[Sh 92|F0/lA_@k?5]|> ~}?(;|slZI~q$0Qo2:19;Z:'|EIhG	TJY>7hgqHN	=O'ES+]o+2jXF!|--tmHY>^ucxYOG$s]o`5a.=AUjWS9F	arw:jXFE%jh<^05{hwE6SThC	?ZEc-A<1/`|7:(hVSlTkQ6	~^Zt4<	ITK9d}|J':#Q|'I]B2Qx.P(JC<ci)0[LDY,%c8}-i)f t1zD&3RJ/VmEC!PK(;>#}PW<xrr*Yc+%WPj-Gr2W>5A5gdL*.VI@}	}U9!AC8rE'*f+h[%!zV2{Xm[*kKzuywwn1`X!gggg`S=$fM;]`J/o!W)>nIjG sQ+qGf+:|nUG?$lYQ6>{O&|-7WN7^KMT7L32>DIqL_:C['DbZ&6T&m{84)UY;a1oZ5]D#@IN)y&R_vC%.W|U*w!N$&z~#>*Hi%(lD/]]V95ege[</JV<PaaeuE/k'.|2E]'uGr83VJGc}pP.{4GC:lcG=/3rxrs{%-jz>A;V)R,$1)	=&%jz5V#]Y,AYtb|$C%XZJ5HSRR3Wi)M;EJo(-JXJ~ ^q/ETjA%K@>3/n4?MU5Y<D*AJ}f1+'KhpVk	%7BqLmIa}NTp%.xvcEFPV 2e7_T6##5!]<[bL#&(OYid+FUq9%%Y y-=_o/L^< J|^J&_?MA^-|[+Z,dfrD0#*uTKQ,J8ZX	i kO_[qy39Cw&Qq[t@4IU+W'tF*N&7-(^w^nO`m=	vn	_F{TM3(gwO@N/hBDRK>;n4x@]%:pbtc>|8W~z0(f@X?fPGD4~/CI*lZ0W8=O5|2CG}#KX	*rB1@3H1[g,^KqR72NM~eosP$.uZPB1orR	>UDMBzG8e[?aaEmlSV3=tEZr6'Rf<zy.Os%{wRIlVq$bz(.1M(J!>Fmnkz-bUMm?B+=#)(QeEF,z65]>QM?me&s6a?6`TTw(L~^f3.QNyXBm&`ZF=+V|[KH0^^	yex~p406L::H)gW7SJpG0^z8;53R]H$1l$Ezc+g'cd}c0!Ix|[+PVlCrt:SR3_QhrI$i..2,Qjs{Br$PAjj l1W9<A>Bt	'8q7qjef`19)7dYl-Upk|R2E@%3iI72P$	#A~B,3{aLc<2c,fV@X(a&p,KHo%7B5ui-	#_h;u&2EX)]&,Gz3F`q`)xxRroFhTZUf-w;Z~# QJC=4B&4M~6r`/|U<	[j&H&aw|C5-KnD$T;;6)=XSP<X+<sU;R_}rmj,.>c@E%:lGJIXqCJbOa|dxila]2jlH7]{7M6CsKlZSpzp)<NB]T#=C$lgTa-#/o};$q'A%dG)p4<-	J@ld(&bRB=E^'+^0yWYVX=LDS0'@! q_IOOczm`b)0k:3dh<!ke_ g'F_g>s]B8a=5}g-Z*>JS=T*_-Dy,;Qz7`?aM.Ezuc*?]e6E3pozG5Z&>oGRQUK-KJZb;JGpD70O9E,kYJ3]OI?#Qaq+xP!18J4|*>ToHw'v>@;C;GX4nHdc4e'.UTIyyW+O8ZQ#&a|VZv~,zZB|AWcjO9>~?K>N3R84B(TZ4]tl	uVS[t	HX+ek~+;:9lJ]0>M'w1^jt}	Lc&J(My6KeZt|@.Dr/$<,N:(_5BLPJmI+@f6Cq{dO]0a7PX@Dko<=!S4CWOUCkk2S0~@%_^SB<I/lwmWR7J56#]rb%[bAO=`?jV;1^J0s,cmi:,&IX_Q*|`llVE`#~tK2t	E~kIS8nU[CrJ}z,1-JmVZ^X'~35&0I,MR%#G``0Qw+E3Jj9sFp%W	MkGaGN	U=6l,roSN+^{xRx&N| UA{rxezeSRcE{G?R>x	chSJb<~EFV85RSIt*vDwzo;*9hcb}wo<yTM`(2FNr	-Lf,'G#80Z7ns4B]DD>M@|n*Oq<>esc/`1'2M4nX*_wbX-tj!^?=^lp&*2Cs?`baJF4gDqI)C 6?S:Z>^cQKYX|i0OT7:M^l=.I'>_E>q^nV LW56f'PW~y6aAu.TP-K, gTLwb.[S_=	9>$32uK0G=R]A(.+hq715Ivllo,kHm`[)01?d[x^xJ)zEn}X,@7x0ZIO_iXB%nK<vrG=<eM7m9]T^{(vHZ~<= X c9^(`4^Z[^Q^^v=V8e8VT|8gkv$!e1i>SkAJB+j^=we%;5Q+{ m7~hf.EKb<6s8!8:a^Lt[rtJ]bLc07)9=`-Y^9$PFjPANahF*3S2#Vr9zinaH?)k&n<%(xVm]yLg#'|Qe;)r$C_e<7-p7+D`-GS$i|	LVYK8HUuuQ/W/HYkNWW<clc/Wwy:2AO ZKB7?yVc$>],fv*^^qRC/p]|W.(<kK9<BwvV[FE(kp+IC#Y|K!RA(zGTzJuJ>76MA? M97+VV.(xG4M^Znws_l#+[y=;!I3'q7y	Vs}}T:.k$W^NLU7Yd:jFLH8wXROeo3s.c'Pyv'r*{MP(`<o-45:m_*rbL:k[tQdcPkr2NIDvr/}I8=8k./E5>,8K=t3Ab{XFI>;coIh	T#Ml6x`4_ >[|&e-8g}4}{uO%qF}=Q#3!>Ja(5*-YVz'J0W,#x,0]3p|X-UPN/9:O9;m%,Oa|EHVX!#M_p9u/	L6>Yj sh'1@rHnI-EY%0%QH?K1w5@+LO)<Tx*X@C30FOT34kDGaw^NJ-kxROfyMpEF?oxI~	*ptXTUdb`TAR]]#HQ1OUY_3[MO=eY[y5&m(;3J&G0v/m;.sU20m8B~,u)_l/;(U`*36*>p}p2<!/mwW{		fg*,J4V`cB{0hQ5&Wfb}vT0iP90c}%P*>*[t&${t<dK|:yn80KIAbo	dzey(@@4z+>E]I+|s`!'h$}o#+}NC@`,OFoZH;n-'JYzePjiRF.aR&J=B*vg$EMZ7(I=GNf)VFQxRORMS]0 Jv2},8o6XB-S-#G~'rB9+W$0	oW8V*w!U([wjEcm%*zv;TS]XDo&|}SUePMJU>l=Y2drlV:%w?^)z<9];/o/EbJ30@'o')}C1{e.&=-r=*h&tE/zTi6_|<<xDX@PJ+Tq0r:uCSO]xZHYb5zd:=,45B]L|+$@uW}v:>w.]D	mVXZyITdY8Uq}3>t1I{<]''kWjYD?#wIYg!*Y<Ou,EnnxLA}!U<k8prTk'YtjBWCn+.(H&4%@T&<:9Vb~Vxxm3+7$oL58x!yMhF(M>>]?UWp`>[=AT	Z%|	'~H[jG&|7i@}<i~<,bhU&>5b8irFY![<WEbNe;n#3x?)_|[2;wQ7U*7 luLfZ?cHzv?^-'Tqk=z$K*,BIHG%}f6Dhm]g?R#b%LP2;H&OM==4eTZ9Mke%aFBem AS){/Kb{E('HCB_|(xw+2-y'Kya8R&#?F8*s4%NJL7[^gc~7(]17bVj!ti)C9T	0f]}dMi'K44|x1@,oM=4EglU18]ZqSw=	?:Q~R`VgUo7e@an`sp8]iZE*}V~z :m._#v6=3WB_I6OOR(!;/jNT6pPx|A]22y?]dBI9O1[*Lg1y94l;%NI(dHG>Sx0m5^OmC#Z[~h)faVxum&,;UMXKOR%ckpFMXCd@'V2U0Uqd[{<;1tdH5BD`VW-T&e6g.g`rUUAZ[V$(%!n-b=,^WpZN_<{s:th)2F.T..(.`t/4 AZWd:5d=/,(XS>+9oz;.={Y.EFS$ia-]i#t>P@vOU]WFP;ZR<28%s[)`B2xEgs2c1uhSm{TY#Xo|d%;W1n& ]	^HmbgU	1v[pxNI/2b_&Ssieiq@2|[!-0j}ab!oKE InAS*dp8#	Q>E4z1PGg&LGO^>D#F)m3]# rD&7nSw-G$419'oB1bH/0p'/UK7gh7?@V@}_>cMZ]2se_Y'Dvga2AJABj-;$6/c iT-X^8xqu.A;1{4C>tvBm)7J4p2W>d|k$B>OLwH^x|;LGG5$0lJIHT3RZz,>Q/v*=qNSV{{5W]dZ)jO_U2#qv34~oh!as3|ma]:5JO?_sDETE'7aht2q_#c4eI@b?Ykq.;7HZ)<|sRI#$:(LrVZ1l}D/RdMQZ8&SblB0ax~&R2<iF}|Z_$90*e  js:Xc_'v+cq.YhFXx;APS%EwNI2/*lL	C|R}I^Gw(UqNht~u@HF7Ln}`P(! 2rC#dCs8%_(E[, 2+3KBGVs3u_-<<w$dd~HLn8>Ggjgf@swY/p:-?	]`%}X`Z@Ll%01_3cT~s	ujRjw2~b%i'4@mLV7W;:.oZzC^+L?$|ham-@M'hk(<C(hKMWp6x]~2 *~C@Ke+NrrX@CO!p/l9UV310:XBoO'<Nay`**9xeqZWA../z=`Tv%XYH^nkG*TQ8(S3Z)C/Mrkxw^+3n@]LE%BLpV}j*`AM5ZsUtwa2Y5	||xUD>S}iK4kT7u#,U ATaKT-e cUF{>#<[O7o=03*wTA]g!=|bw%7:_x1*~C*<M~cJNH?eslMIB:><W4!H=C9'yq^4aM3k;5D{ A!736](xJT3RdNEN+m~hW:s&f-}{k>i, ~9d6cu6Wo=ba<47uFmlW4s!R2^'!VFRpGI7iNH]:<_b}IA5>Y'X=8P?/Qs4p49x}Q|WHy|ZM'`P#4)Bp42JiHh__}}1 dBUXe%:z&(zG&#RV7HLK~7vO<.HASA.|PaR G#UsYe]r_1U|K_NERfV,+/}gna]QT=(xgM|PW^sAZ^:($eoVw{U$F]X`u5v2_16'gO1YJ3X7	FzR.S|Rx1kSh(mq}A``'HnsB 6}zJ5/jL*ZMi)bi-2t8Oo/Pvwt;&e	E}IKzc9];Va(eUz]{qXl-~XjV{6	*?.T DmD&>v(BWBX`tFwMO)7HG?=F~i< OjE_|EI^g/F?!^Iu7/7q>*4sl}<)52DD+,Ba1LVNb3w{ne.lxss $gSY;1c}ekA[qR'8eSFsBRzNKLP4F5a,k5 _v7h><3xs&Aa+W50b^aPMcuFesjbFCH2[Q[E$J 4}4m*bmK`a3CuJ,Vl:>nfS'&?OOE4CivVW0v[Ce^fo+Yz}i(lHSCuD&MqMPv1t/`@8(CYU1ER?	ENua0Cd Zuia6S/+	MM?@Gf;HIKAsF&]/C`9fa*v eL6YA_u7K'B/u>4F6+DFN<a'fQi|G@,+;`~@|l_M9>NkKhOUuJHdWPh-S694!h8hE16Fz|t!!(Sw[)wCVf,a2rs	^jPj*pAty'6k{Qg<F@g!o_HX$(HN&J=	@#!acX9>Ju;nt`y5NKqzC)k^|S:6A]AI	udkm1CBM9z2Jg'_oU7eVMFU~M@gy6Fdy8s&gFSVYr?5P2=O3Z&pjWH;;Y1YC!h;N+{mcx8@zR}i_Hkw=%B;v6Jj(R0{Zo)rI~U41Q$!%aC+7oi+B4}y9.8q1Bc1wbPa'z#8J )`,,76'HR?Gk&tl{4YW>PX-l^[a`[tcQZ5<^Pt5Ada/DHG`r.B2oep,p8`m~Q u9Nn-OTrI;D}{_t[>Rz8@0`#qDZU0`*#L6^UmIblCVy6%iBJ*k8s(WyoQ!Y&4+q;s/Da}GMNDY,P_$x+|iNrJ2#P8]~;^w9+uFK*+{Va3wcXnmxfJnC'_e 4s?X<iS;,K@+.v,5[Sp|BGDN(q*%|vH%VVPh(?9/9+Ra;7(f#D>d(T*E,H?%nSP>|t1qh%o(xFO><+?K@:3V'.&zYL@P[YBr,FXyk?KG`/5, I`y`EU.O*|B]?>(eeJi)_C%GOX;&AOC9fM )!^#g/q#z1~MRL2;~&yv	$q?$BD?I-`=Ka3{UqC}2NtgQm@AWa_M&9K2QG?>'<FZH%*wX5W-eogzg=87ue`o7^*,WK`NWa@	4wq&7{<eHw)c_@fFvfKEi1c|5j{-9j,=`>$}oU:-$%(_{M56TDUFEHaP<p%?5d-*-`d8EW[^p.h	7`]%-qC{3V@YM9Dj;[Y4emA	vWsBC`llOZPyqDInAp_vuV'g2e3FTGCN_/A%]MHkgL.'=uM_6B(XfJx(z5?.`r1zt.ac}.SQ`ZeC2&84o_ $$^eJQQj{z(&Z_l{`.=_H'KmVYT@mtud+}KVkBZ)>L32U?<$/JH4j2J<MX!(n} F;].-aY;xdOBw'vjs':OG3|d4%ezUwZuyU1LM*l[krX~B6!`g4DFn!6&Jfb`?m`mV(l~=N=+ag>jc0t|^C`;|hkh8c}$ATw{MA*QxU1uUO^.Hz>U<s%QD7aN=:B-J(ceKLlAC6;>a^;tJOgtP[g~tit:7{BG	mKp*-7(<>:{aPOiz8QK FA|W/'MsE}A%s|P&*FYG`fQJp<[AU/	m~Ce5T`<}.[tTp9u%k]Qd/n2-c]{CR5Jq3:5(o>rR!~:,!v#~|M^z#86AUlFliw$^^,p`Qi}xeYR;g0P1=>l@mUK}yvCOt/4ZJL%{X.`Ou?he	NDSRZ58GRL5/e@{O,[-)Xkayw2I>*IcEuB<q_vv3l]	whD.KQrBEg.],ch,J;E+=qTk'<J<|UN)}*]4UY;yjxAUHM>,b Ef&p2o;.NXas(B5y>`q y)R]hwn-2!li: 66	~yOnJ.s7G{b;+N?=H!Z>V2D8]uWvHq<:-2z*]6hen_8vn?zt3}tW*p	ys[ZfDk.Lvi,XC	u:;9B#K(,k3$+^d(9>2FDxS$	GW{`=AB	0P?Bidx&al=G^qS25TP{M6~v%XE2T?SqB(79$Do5LWl&l5Mp*01E1udbV:D6a FJ7>b	hR?}hY;R?9*v8yXp!RH-zjKzT&V'cJ_Goq'i9W[0=S9D[^u~%b7Ao$Vzw_OX_#9oSkAUP	k[bCi&6/a570G#*AHc|5Z(LLX,Z,UKNknN,zN60,l@:c|gG@^JTK*BX/'o~|w:EG/>/c5%,0%o2/%vB0H8-C*SQ7yv^Ra,nVR(kwF ,ZC[:M3 4Xe'hrb[4jcT';6-g>6Y-#yA@Ct0K1j/]ZR)$l>_L148CDYS	!f<3';4JO@&@dW,hG/[lFTbSA4BpN>@!PKSm,w;$1rFU0tLExGk@exFo ;]fV//)V=&(n)>I7QP0p?PC=C@Lh=_DW'BV67w>'6V@=EBEp<b8Bn2o#Lx*P?4r4K0]n4ECMQ{E@{D1%VaGSXNp*!jT1`/hG6,=Ss[dIjV:d0Z#O.F@tT&VQ(Pr(	:]h-)LBSt=K	gz[:{m QOBh0lYSv>/?4,'ubBZgt&p2[d2A$T3 hi(2DBj5W38+BkYXuh[CAPL5lQBT{}9k'tx]xMm1K0@?d(Eksqw;B)tT4BAiYN^U	;pVVtp	,k.~sS17Nv:megT/R>xr>?(`pv%9rT=~f2F/Zd*>(o>m_b({eY2cX :i5@duxRCoId-Wag.1l!)y&a;ivBUTr0uT&NTKgS6dHcG(Dke  H6.&?f/.aj_p72Any@r*FGLLgsY4+_*=F8ogS8e^HRorzK(GB2zO'1dp{^7ttpo8Eg]C]8E!nw?(kIf%32/as7$f@Fr|im&Xm_qHt-#NKB: M/4JoaExD)p2~OXZZ|bP ?alANspX}NaLSwaLzbR_08)#1s*14wkVG.}DTVUUld	T.;o$W&II	69*$R<g1KU4d@s^:G-ws/]1*>;p^wo<O.wESxVG992w!`!q4.FVa?8fj;}EJ9kSmp>GKD}	c3o+-(F6J+J6sHSdC[a`K.CTix[@}<(`2T,DMF~ HFl5~* 	o1=dw':>$+S-bWkjnLgOpdK+qA_8O#2(:-7S8DJ:sR	df,Y}~28i.yB;.?DB.X5N%(}!<^:W-_C6~Z%q0GzXT*he5S; XQbN`$IW*;3]?z2>+g>c*F?~)!Io>4Wc7cJ3#]ae!pO|lE&RqW?[N@JGZ`6s1g8,jvn=cfq@z$:!FZqqviR53+@/qKG]#%a<!rQb}5'C@[G		mL:bG$)AAR2PS1?H'WcgTa=)oS'&Ra2%Z |Fd+:zYZ%Q+UMLEf$,aFMRWylxc!!4K2CN8FVPU@Pk~/+aI97*HDBw5B|b$B9,skEpVyy|F)|`!HXow3|dV:Zr`bJGu-I%7yX(MYK*ZiQ_.XEs1+lO!z$VWf9?xtx^%wa6]&doQ0)T;Bd@p$j1o6~[@PN.!rD}LqVfQrZ}C5xciZYo?	V0Z7nys7DEbdt9Q5|eqwz`.d2	A!Oxt=uyC3u;|_.WL]*K^gRj{>;XKq?]#cF=g5+lwIF.=JB)AXuu6n	5anXn(DCK((!Y?8%*Sbz[Fya|r70^,-N`3++DV_G 1Ve?]~2pX-/Y&Wf;[D-h*o[y%&b{6ju9@r*a	UU/:!&0Ll*v#kf,:lw($d]2lA	jT&kud5*gd0xg[7uDloBJgqrGebOCp4-	;t3	iL%W0D|MxVxCMvv[B>(%FLLvPeDHWi{;z$/5-:QEd(l?naU.X:{tZ	*|tLcS%f`YAW!FH&&Huk-~Jl]14(Q}	yo7_,( JB/io1P2N7~kiLnV~6j0e'h)T*`n8uR#edhUIjk| RZiKFffES[F.X~|`xbyI4?8S9J>HR|(ASX }'{)P+)8<wCn+8Qf4gpdo%i!_bG2e3r9jG73,?6?bXG;Gr^eJhTY?C_%e~x.&8Y1`M&$~YfEV(NnR{haPN&;`zTaZ2RV:0^&Z/YOYRYL&!D]KhJMpL+?'Pj+Q|ocFQd7`KlZDI'jG?(B=>q^;FYX,%NA	c0:f5@@v*j(H7i:bXh	:b}xqb;aXSp[[jUH3=5HGI#*+	A!Cr]6+}h^~	Ef]xh!$>}%w +A{a+6!2~&Y,Y%}-5[?22AG%F6ILX'@j>D{FHg9gsVVsIpE@/dTS$TIXRtRjS##cy-k{^8lalM*y1IR}EIO pDk!a^C2%fr)x(-An`X&%R i'-qlBa_*bi*,|oA#+*RHcuB+4J#cMWdmO	2CmRB-Ra^$9|S%]S5krXY}:d[bpd~UEm01pI<&]xK(J@	)5<CwAgd&	&7L3p[[i0E?CrW{Vd6m6!!.YPKK pVq$A447L5E1@Hb DJKsZaj*?BLZ@%,j%Y~a??L9E|O'8c}_8|k|Td%r3oawGz+UhUgAyQ.Vxcg:_=HgVUKtJD@3^+iYna=_*Mvw0=W?rB0:Zm%eUs$2M-[_;/,x/@56-dQLh]j+nzwKI)AqBpPa:JwzJOLo;A!G2+;NiHz8]?~ScF`;x_[9OW1iIvQsWgUW^E-HZ+eO,Lo&S+]IGlJoI3XsHW8?<HF9)On+L^l3d>?[3(7S}sa{q9a,U9UCQY0wU@Mpt	AAm],ibL9|!ofr$?I2JGk#zQ`<gxA_[s#S<V.$Q'555O!AmB1t>S>~f'n!&P`Y&x]4Q+<37ii(G@)9JW[qE1|,vaAC	`5*VvTzBBOFg2h{pPJ3erR1jGP	a|WI4|~-+5z!j.zr@.t@-v0]1/G$x+0)lB/#=FUO<gp<L%!TQ.CYS/#LSJ;WyzI9hm$LdEDGhqZ`fLaGZ&=dD<]ZwLFl^d;T	i5FD'`}0Zi[)}z{qO5As`zd(V-j5	NagHVp(V0W$h6K0VM?'?C>T^d!v71	@iKAS9=mZB`D7:1XDrj='XkkT,QW/oYnK&2X|Fc7l:J8#SNW?N	7s`55IfwqG!>Ogd6Ft> X27bI(C}*b$d;;Cu:Osw`-tO1ba:'} 2%_@O#M:i:m$ cH]K!	1&@:*~!umR'9zT	4?^*?/8=OfB<QmHSQH2F}E}>F-=9NzCpB9>i%h-OwG2?D0$T]t=5MNdT>xa)i<g](x{+24'U>JT-#Da4$(0O3h[R@Z/z(a,`rpW+I/8V#3-]t}&0#NC4$oj2Od(xzihF)_SE>dbhtJ)['ucjFs]+<eacu_'YJ}}`/N|t5kL	sP;s3v^c/}hXN=ZN=af6~/vee~(z	 trSyWWqL7uY^yaW&_b[%oWP^>U_yntT).j9l #.Wa~9G6}G(swQbZXD#p7o$W~/(qCS=x!VD@2!;HR)`@=6T^L#m:oLmI7B%$5$%78rM7b;D7'lZo]#v/wC9AqKeOk[3rv$ATFdo?xLPTJ0b}cbFA$lpDOMKH1&b,Og7@qE]~pzY2_up	F{1`c3:kz0?0+_A4bvCVE52Jjo~P)Mxg @C8N)z`dU1nJv2T`Rwe`%sV__<y~@Ox1_CL%d/UQ^bf]nP2)!O:o-$xUbGavS~'ARc|Q)Rec<7B;*R2]'+p/+'#uxQj~gy%VJu/zJu,@h61M21qA7nHIYM'gVBy41XL'f('9~l!@u}vTqP5oz5rn'ECrt	6@_i-8%T#XfWFH5&T$A/.y;Vj?#7%Jxb9GHk*[,%)k9]0Yeci-U}=~S>!X?]&V[#4~0_6'H%:xRM:kOX`X/Y(>$#y=O5~[p9QHI|`g?C	J,AEwD,9g,6MRjS77; kW1eWE/q#1&yK^kQ8o<[oJhJ;.	?1jJZ_MCC.>*`r#zu_O$,B}~;YM) bTF~oddf?6T'1},5P,biPM#FF;M{cPj/n2|N==P'$g__50m6RJU!Uwqq]MiD3AD^EVO2+)`r6l	JhDV	FJ;fPVf})!Z<g;#!+6c.q18.,u=]2Hi(g8w!xj& ]MK&!b')`*4H]EQMA1Y!q6R 2hr'qgThbxevZX=uOiBFedRJdD|8!nH3xM	.O=f?3XC1@H:%o<[2z8Sr&J[Z3E4qT/8pSWsB#?XX1ogxP`+c,)_^?sh{+GLoBr|h?B8uiw+{/@%.Op0-=l&{20`2W:2!X1l$4PLz&(*wT<@oiGkj*|	6IH%FA}7^C,i<1Qt^,x`-J*A1NTrT[EOOfjPzH,EkQ@PK=Xc_X4utF98Kl.3`'#dG#Ii9NYhA5]JlN:Ru|^&8sb6uW`dq<e0C]{?Y_;](PrJ=H'V=N'MA&!-dswqUO$hC(_z[B/]_Y7R	W|`#tiy53	DkRpnat_U2F1kR2Bj;&,M]i'2d@4Y0xd@G:}>+Q~<o}>W}~Y0-7^56)[:7%O1X>u&h[r>Gv{0iWNVGc*c`Q3UTsKZY+zkJYl?nJA+f8<5uQhN}c/q.6TUj6dF	TAAh#{[dA]-'h}'L-(R>*4#@d`PF@|XjrXB	38H-n$QJ<i>YV6<z?-AUEG}	CDp/AW}_tA6v}^WP#0&'eKcI|m(QT0Vm<zIR7Q.GV(d!1}[;wQH-`l+2S :$e^/56;P^KyN6;ne2NP`1+XXRg3S'_uw;5]uBh>}JDHY4-fU0yUX^(19%,;w;j%io D+iPx>4M(tG]K7t|^g{:GeFQ:Z`}T vS3yTOG,+j=YW	WMaXI9G=aEkAuY84'*_3#aVJ6}M`{F.LM[@&JS>~S'V!i6sS-:0qRR!Y;2V|$vqFGoB|YSC/FCcIFh	(pOPSXe&e6n7%,$N(v.8a@XbVe`VP 9Q1MJrX,G7FW{	5XDmTR$wJ8Z9Uk#?F~bbH3aE1y.F*0k:}AJscE_pdn`YoS.dNavK5MJ?Mee6	Q@5lL,E6+7!s6>x<v	mF'KCj~&v|P? [l	_n%?^785`4OC<D|K?v_THI-!(C$;B9;	3Z;1'4}i,I bJ)fg,9KLN#17KlqCF%+X6g,om]Pnm'l-a	cVct_ c6{*r[DCuR0xzMx%@u(M>jFosAiv2`<[JX*elyAT6V1YhN3'x1K7VW=;]A r4H84QBI7cZFjJCgEv8AL&cK/LVd$)]H;05T&BYu^Avz]b?xUjjD0!>;}5jhLKqSUqLkKTSe(r89(CN[.B6NSJOB)EzARmSj&j=)/(V	}vb$7g#!-V&gi)R'@9a,^L*;nA%#1E	)r}|*QNDntX%3rxi!6W~w0[h/GmExdT`YI|-ok-3g3x%+,<enrSko6J~y6c2Mhv}{I)J5fZ4!We)%=xGDX.EgLsMV5<&:y6rd#c#!0A-Hti%[rb`~VjiTIIiN-`r|;	g:.[i!-5ZYQz%S8 a[>`Y+}Gsbk&4.@09Wwk2e-hJt^h#zs~xq2qjQ}U.+_gG({s!1AP]D?6$!gW+=+}N!C-wr9L}:z2Q-sQfTCgN3) eDA@:D?}'h={Nec&.T=-G7qTtz2iQZJ2lgb[|CBhS)j]8(0xWT?*vIP>'6:9	{G)Ow=2O<j@-k[Ry ({#y.g	bW6!He_@J-{np$69#o%d9.	kIX!9FocTQW^I;o%xVodWP~`eq!8OvJfN .ZoEt%gRTgF/l19?~&;A3v<O@:d*8ms {](vP&XO`E}s D 8I+Qg%tDEE:'?AR:z!/Df^HH.k[ 0[8JSYAr^Z	_992C]pD,;zg>[/$^Q2vh+iM8GyTI_,c6$lkO	G7^3Zu(*qy6!=@w9Ecu)VV1kz.By}WwnOo# F-!KpKhq6}X)Y;q=J%bka)JxiO,%}	f2[j:@w8Cal`amM_VtE#vBUNN`?9D:Jj>]cD9;%NM'N,|2Df3&S<`o8R,%wv~k*4-|nx#]Tl^Tp/ Vf$/;c+19at5&+=[|$o3;1srbOM	*CaTC[Y>E^J2	IXw!gB{)CB(% OkgUC[&fqy#(qoB&>PAiET`0vH~G0ziP+|LZHe>Gg.a,dC4{TaNDa)]da6I%DQeg/Be$]!{L@.180`7$t7=}KJhKk0auV9b;=)s0*/${x`8kycT|EiCQ{MRCpkb@{	BL5fe{ok+Q(u?E&)H1-Q:`9_)s* [e:srQPHx&. +:TI*C1k.stT;iw>79_]+31|j}U1a(ya45_ $0V&2013,6Pxls&K/7VT_F~+gn}E<i0W&WO#8uv'xyL*S%FZn~_}>PN,YsJN>Zuy3+}DGUay8t_`Bep>g3,h9wk0N|?q06ow&q6&=b/p:>t_DxB4QpX${gyXx	rG?w]++zQXZx(tC#C]MX.@M=W(;	+lEAP_0]~%$'P&'j`^~G{B1y_XhIKE9#o)-@G}jo75o?2yGG}PhQ`A:[u~G;e+nL;G1ZAoP3|?SMfUm d6Z]@f-J;[q{:=S<.,,%<_*C8]W;5UpW6q7<c?d{PSB4^f;'{2)8SMbW4MUbPM<Pj_J{TI =Kh$:n5H6}B*P@tQ=><!IR4'7v)_5;>.Ra%W0pP=.K_*>``S0-oaCN(k3Yj-`vzq-9!_QCe&MP@qc/%3n9)M1HV`!0Jbi`6>,4(/,u5&boq5V]U3asW`OQ~G?I:lbfg)&~F9@i7BldlY7OsJ15>#`YtvxHJrzx/tuA67zoC<-w7fpTqDw_dBIBy5d8O=a9vp,.TvoQX 9f2@7;N$'J'-g3x}-;R%M8#+A'(y+v4NQoP_.ORK;F:9IH1_u+[s{1=;Owa=/T((|7+>zNDc-l<di>[ioOMBiX4;r[B`_F[_j&O6G-b2leqQ`E7UWYGx8@FTRh/Ta3729!#+`Mn.YwB+Yr'MNV8)%a)6}V`>]odVx9O	Ll:j8*!e+LZHwQhGbx`	1X)M@21]tDh,-:?&`N4*E>TDFZJ><X'+'3>z0PyE>BHjKp.q;Iz?=H#_'{p|Hv8?W6$2YY$DlJ+Lao:(,#f0qv4<HX;$jCYxl7$kkbPn|KO9)Xb54cqlN_*O$+<!sCU{+8e{a]Je)c@NX@bDc'5>#b	1[&v7:	K7aolh95qTBpoE.%Ic3;l''~n<9:%)z;alR]3ARlgS9g`D bDl[,CCw8#_XB<t]p`|3Q,y7y_7ucxT0dg@Fq@8M	@'9]~4Nb$9=2`#~E3?4IB_u_C.jNL]< OaJG&hN)vwUtjJ;aN@L`	i1v1.y/KFRC3L*]/e`9ca	fP*8Ko0w8L9B:.0Lq| .W,8a<PbSXpT/,xq;J$TG=XU?vtqL1p,zobuDz/~8f]ZfQbK@w~<?$5DRL'eaWQ,R&?fI<Ij6R-!S%Qp,M50H8gmS=C4<WwOZT!Mb|bnDAYO0K0<@9&ol$)=^!s{w?Bq!y89G'pwQTu8w4QW5=u;*y<q6uG/BatI`6NG5lt#L=qG34/a}X8ZUYujAq `dZ@S%7?u2y+F*$1Y^R8E7;yIvE3UUVY;QNlw[RA:l'Ip.Y/=>N<J%V$+jM5&r^0DrpsA^+g5]%?(~_(	j?4{O$mE|0o^s])E[jev]x[DSb.#OMW35MySp%PE6J4@72jqHm-ehF-Qx1GMARuE0J,GW:1yyE1m;?1wUG!>|//OQL[ Ov?1c'HXD6	J(&$e#s+p6}ZoFgYC/VBW;`&Ar7%qcKjY#(,AN.o	9O;I!I2~L_65wr6@QyG3]{Go!hJy7voh5I`heD]+F'|=xZe#:Wa|CRp2(Mb>2Cs7=a,=.uzpB	[Y",97005),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17498,0,1,0,242,17681,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88986,1,0,108,1,88986,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,114772,0,1,0,149,114837,117678,0,1,0,232,117798,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,648,0,1,0,280,1052,1779,0,2074,2113,0,1,0,286,3190,6103,0,1,0,1335,6346,11826,0,1,0,354,11827,11857,0,1,0,117,11981,12013,0,1,0,190,12262,12374,0,1,0,284,12778,12826,0,1,0,311,13042,13061,0,1,0,179,13132,18394,0,1,0,307,18673,18734,0,1,0,52,18792,18823,0,1,0,1175,19113,19120,0,1,0,1118,20451,20462,0,20871,20878,0,1,0,16,21780,27755,0,27973,28073,0,1,0,261,28367,28382,0,1,0,93,28501,32788,0,1,0,54,32844,32929,0,1,0,849,32930,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,54793,0,1,0,337,54794,55125,0,1,0,81,55193,57208,0,1,0,131,57209,63228,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,1788,0,1,0,1533,3322,5594,0,1,0,329,5896,6481,0,1,0,83,6564,7750,0,1,0,72,7823,8667,0,1,0,272,8763,8770,0,1,0,44,8771,11674,0,1,0,206,11850,13967,0,1,0,301,14262,14496,0,1,0,296,14817,17004,0,1,0,91,17078,18905,0,1,0,76,18906,19122,0,1,0,79,19123,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={98492,1,0,108,1,17441,0,1,0,1247,17442,33071,0,1,0,137,33209,33354,0,1,0,116,33471,33778,0,1,0,163,33779,92464,0,1,0,64,92541,98492,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",3837},{"Drifts",6614},{"Watches",14612},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",984},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",500},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",8131},{"Arms",119},{"Skies",3501},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",1846},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199955},{"Rooms",119},{"BIGsrv",150763}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R167"versionTag.Parent=hud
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
guard("boutiqueavatar64",function()
local B=assert(H.boutique,"actual server Boutique test hook missing")local P=REAL:GetService("Players")
local ids={"cavalier","vertige","relic_knit","relic_jeans","relic_ivory","relic_trouser"}
local function ready()if B.texturesPending~=0 then return false end for _,id in ipairs(ids)do if not B.available(B.byID[id])then return false end end return true end
local t=os.clock()repeat task.wait(.25)until ready()or os.clock()-t>40
for _,id in ipairs(ids)do assert(B.available(B.byID[id]),"actual reviewed asset unavailable "..id.." pending="..tostring(B.texturesPending).." preload="..tostring(B.loadedTextures[id]))end
local done=0
for _,sc in ipairs({{.9,.75,.9},{1,1,1},{1.1,1.05,.8}})do
local d=Instance.new("HumanoidDescription")d.HeightScale=sc[1]d.WidthScale=sc[2]d.DepthScale=sc[3]
local rig=P:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)d:Destroy()
rig.Parent=workspace rig:PivotTo(CFrame.new(0,20000,0))for _,p in ipairs(rig:GetDescendants())do if p:IsA("BasePart")then p.Anchored=true end end
local shirt=rig:FindFirstChildOfClass("Shirt")or Instance.new("Shirt")shirt.ShirtTemplate="rbxassetid://"..B.TEXTURES.relic_ivory shirt.Color3=Color3.fromRGB(180,170,160)shirt.Parent=rig
local pants=rig:FindFirstChildOfClass("Pants")or Instance.new("Pants")pants.PantsTemplate="rbxassetid://"..B.TEXTURES.relic_trouser pants.Parent=rig
local wrist=rig:FindFirstChild("LeftLowerArm")assert(wrist,"scaled R15 forearm missing")
local pr={life={boutique={owned={relic_knit=true,relic_jeans=true,cavalier=true,vertige=true},equipped={shirt="relic_knit",pants="relic_jeans",watch="cavalier"}}}}
for _,id in ipairs({"cavalier","vertige"})do
B.state(pr).equipped.watch=id B.apply(pr,rig)
assert(shirt.ShirtTemplate=="rbxassetid://"..B.TEXTURES.relic_knit and shirt.Color3==Color3.new(1,1,1)and pants.PantsTemplate=="rbxassetid://"..B.TEXTURES.relic_jeans,"reviewed actual UV garment not applied to scaled avatar")
local watch=assert(rig:FindFirstChild("NYDWristwatch"))local list,meta=B.watchData(id,true)local actual={}
do local q=watch:FindFirstChild("band")local w=q and q:FindFirstChildWhichIsA("WeldConstraint")assert(w and w.Part0==wrist and not q.Anchored,"no band")end
for _,q in ipairs(watch:GetChildren())do if q:IsA("MeshPart")then
local weld=q:FindFirstChildWhichIsA("WeldConstraint")or q:FindFirstChildOfClass("Weld")assert(weld and weld.Enabled and weld.Part0==wrist and weld.Part1==q and not q.Anchored and not q.CanCollide,"world watch not attached to real forearm")
local src=list[q.Name]local o=wrist.CFrame:PointToObjectSpace(q.Position)assert(src and src.src.MeshId==q.MeshId and math.abs(o.Y+wrist.Size.Y*.32)<wrist.Size.Y*.2 and(q.Name=="band"or o.X<-wrist.Size.X*.5),"actual source wrist mesh misplaced or substituted")
end end
for _,n in ipairs({"body","band","hour","minute","second"})do assert(watch:FindFirstChild(n),"source wrist mesh missing")end
B.apply(pr,rig)assert(rig:FindFirstChild("NYDWristwatch")==watch,"unchanged scaled watch churned")done+=1
report("BOUTIQUEAVATAR64",id,tostring(wrist.Size),#list)
end
B.state(pr).equipped={}B.apply(pr,rig)
assert(not rig:FindFirstChild("NYDWristwatch")and shirt.ShirtTemplate=="rbxassetid://"..B.TEXTURES.relic_ivory and shirt.Color3==Color3.fromRGB(180,170,160)and pants.PantsTemplate=="rbxassetid://"..B.TEXTURES.relic_trouser,"original actual avatar appearance not restored")
rig:Destroy()
end
report("BOUTIQUEAVATAR64 PASS",done,"actual world watch fits/mesh identity/welds, original clothes restored across three R15 proportions; no rendered-pixel claim")
end)
guard("boutiquewatches",function()
local B=module("Boutique")
assert(#B.ASSETS==5 and B.WATCH.vertige,"two bodies of watches and the things to wear")
assert(B.byID.cavalier.price==18500 and B.byID.cavalier.title:find("^CORONEX / Marine"),"Marine price/name wrong")
assert(B.byID.vertige.price==34500 and B.byID.vertige.title:find("^CORONEX / GMT"),"Meridian price/name wrong")
local ids={"cavalier","vertige"}
local pr=H.profile[me]assert(pr and not pr.readOnly,"profile unavailable")
local folder=workspace:FindFirstChild("NYDBoutiques")assert(folder,"missing boutiques")
local time=R.boutiques[2]
local function pos(s)return(s.room*CFrame.new(0,3.2,-5)).Position end
local f=invokes.BoutiqueNet assert(f,"remote not bridged")pr.cash=100000
local state=B.state(pr)state.owned.cavalier=nil state.owned.vertige=nil state.equipped.watch=nil
local legacy=B.state({life={boutique={owned={vertige=true},equipped={watch="vertige"}}}})
assert(legacy.owned.vertige and legacy.equipped.watch=="vertige","old wardrobe key lost")
local ch=onFoot(pos(time))player:SetAttribute("Room","time")player:SetAttribute("InStore",true)player:SetAttribute("Wanted",0)task.wait(.25)
local assets=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
local watchT=os.clock()
repeat
local ready=true for _,id in ipairs(ids)do if not B.watchData(id)or not B.watchData(id,true)then ready=false end end
if ready then break end
if assets and assets:GetAttribute("FashionReady")then break end
task.wait(.35)assets=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
until os.clock()-watchT>35
for _,a in ipairs(B.ASSETS)do if a[2]>0 then
local m=assets and assets:FindFirstChild(a[1])local n=0 local ref=false
if m then for _,d in ipairs(m:GetDescendants())do
if d:IsA("MeshPart")then n+=1 end
if d:IsA("BasePart")and d.Name:find("REF",1,true)then ref=true end
end end
report("fashion loaded",a[1],a[2],"meshes",n,"REF",ref)
assert(m and ref and n>0 and n==m:GetAttribute("MeshParts"),"actual InsertService source incomplete: "..a[1])
end end
local cat=f(me,"catalog","time")
assert(type(cat)=="table"and#cat.items==16 and cat.moreSoon==false,"wrong reviewed watch catalogue")
for _,id in ipairs(ids)do local ok_=false for _,q in ipairs(cat.items)do if q.id==id and q.available then ok_=true end end assert(ok_,"missing approved watch "..id)end
if not true then
local amount=pr.cash
assert(f(me,"buy","time","vertige")=="unavailable"and pr.cash==amount,"pending watch sold")task.wait(.25)
end
local allHigh={}
for _,id in ipairs(ids)do
local source,world=B.watchData(id),B.watchData(id,true)assert(source and world,"actual watch meshes not usable "..id)
local worldIDs={}for _,q in ipairs(world)do worldIDs[q.src.MeshId]=true end
local highIDs={}for _,q in ipairs(source)do highIDs[q.src.MeshId]=true end allHigh[id]=highIDs
local initialCash=pr.cash
assert(f(me,"equip","time",id,{owned=true})=="not_owned","client-supplied watch ownership accepted")task.wait(.25)
pr.readOnly=true assert(f(me,"buy","time",id)=="temporary"and pr.cash==initialCash,"temporary wallet purchased watch")pr.readOnly=nil task.wait(.25)
local ask,token=f(me,"buy","time",id)assert(ask=="confirm"and type(token)=="string","watch confirmation failed "..id)task.wait(.25)
local r=f(me,"buy","time",id,token)
assert(type(r)=="table"and pr.cash==initialCash-B.byID[id].price and player:GetAttribute("BoutiqueWatch")==id,"watch purchase failed "..id)
local wrist=ch:FindFirstChild("NYDWristwatch")assert(wrist and wrist:FindFirstChildWhichIsA("MeshPart",true),"watch not worn")
local meshN=0 for _,p in ipairs(wrist:GetDescendants())do if p:IsA("MeshPart")then
meshN+=1 assert(worldIDs[p.MeshId]and not p.Anchored and not p.CanCollide and(p:FindFirstChildWhichIsA("WeldConstraint")or p:FindFirstChildOfClass("Weld")),"unsafe/non-world jewelry part")
end end
assert(meshN==#world-1 and meshN<=64,"world watch budget failed")
task.wait(.25)local balance=pr.cash local firstWeld=wrist:FindFirstChildWhichIsA("WeldConstraint",true)
assert(type(f(me,"equip","time",id))=="table"and pr.cash==balance,"idempotent watch re-equip charged")
assert(ch:FindFirstChild("NYDWristwatch")==wrist and firstWeld:IsDescendantOf(wrist),"unchanged watch recloned")
wrist:FindFirstChildWhichIsA("MeshPart",true):Destroy()task.wait(.25)
assert(type(f(me,"equip","time",id))=="table"and pr.cash==balance,"repair equipped watch charged")
local repaired=ch:FindFirstChild("NYDWristwatch")assert(repaired and repaired~=wrist and repaired:FindFirstChildWhichIsA("MeshPart",true),"invalid wrist mesh not repaired")
task.wait(.25)
assert(type(f(me,"remove","time",id))=="table"and player:GetAttribute("BoutiqueWatch")==""and not ch:FindFirstChild("NYDWristwatch"),"unequipped watch still advertised")task.wait(.25)
assert(type(f(me,"equip","time",id))=="table"and pr.cash==balance,"free watch re-equip failed")
report("watch purchase/world/reuse",id,meshN,"meshes")
task.wait(.25)
end
task.wait(.35)local store=folder:FindFirstChild("Boutique_time")
local prompt=store and store:FindFirstChild("BoutiqueCounter",true)
assert(prompt and prompts[prompt],"time counter missing")prompts[prompt](me)task.wait(.4)frames(2)
for _,id in ipairs(ids)do
assert(G.boutique.select(id),"actual catalogue selection failed "..id)frames(2)
local gui=pg:FindFirstChild("NYDBoutique")local frame=gui and gui:FindFirstChild("Boutique")
local view=frame and frame:FindFirstChild("Preview")local world=view and view:FindFirstChildWhichIsA("WorldModel")
local detail=world and world:FindFirstChild("NYDWristwatch")assert(detail,"actual macro preview missing "..id)
local previewN=0 for _,q in ipairs(detail:GetDescendants())do if q:IsA("MeshPart")then
assert(allHigh[id][q.MeshId],"preview must use actual macro source "..id)previewN+=1
end end
assert(previewN>0 and previewN==#B.watchData(id)-1,"macro preview incomplete")
assert((frame:FindFirstChild("MoreSoon",true)~=nil)==(not true),"pending hint wrong")
report("watch macro preview",id,previewN)
end
G.boutique.close()assert(not street.menu,"time store menu did not close")
local oldArch=ch.Archivable ch.Archivable=true local dead=ch:Clone()ch.Archivable=oldArch
for _,obj in ipairs(dead:GetDescendants())do if obj:IsA("Tool")or obj:IsA("LuaSourceContainer")then obj:Destroy()end end
dead.Parent=workspace dead:PivotTo(CFrame.new(pos(time)))dead.Humanoid.Health=0
local living=over.Character over.Character=dead
assert(f(me,"catalog","time")==nil and f(me,"buy","time","cavalier")==nil,"dead avatar purchase")
over.Character=living dead:Destroy()
local initial=AR.set.fp local poseT=os.clock()
while assets and(not assets:FindFirstChild("g59_kit")or not assets:FindFirstChild("g59_rifle"))and os.clock()-poseT<45 do task.wait(.5)end
assert(assets and assets:FindFirstChild("g59_kit")and assets:FindFirstChild("g59_rifle"),"existing first-person cosmetic pose source not loaded")
hold_("rifle")if AR.set.fp==0 then AR.view_()end
local previous
for _,id in ipairs(ids)do
task.wait(.25)assert(type(f(me,"equip","time",id))=="table","FPS watch equip failed")player:SetAttribute("InStore",false)
live_(.6)
local fp=AR.vm and AR.vm.watchModel assert(fp and fp.Parent and fp:FindFirstChildWhichIsA("MeshPart",true),"first-person watch missing "..id)
if previous then assert(previous~=fp and not previous.Parent,"previous watch leaked during cosmetic swap")end previous=fp
for _,q in ipairs(fp:GetDescendants())do if q:IsA("MeshPart")then assert(allHigh[id][q.MeshId],"first-person watch must use actual macro source "..id)end end
local viewPoint=camera.CFrame:PointToObjectSpace(fp:GetPivot().Position)
assert(viewPoint.Z<0 and viewPoint.Magnitude<5,"first-person watch is behind/away from view")
report("cosmetic first-person wrist",id,tostring(viewPoint))player:SetAttribute("InStore",true)
end
H.dirty[me]=true H.saveWallet(me)
local saved=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
for _,id in ipairs(ids)do assert(saved.life.boutique.owned[id],"watch collection not persisted "..id)end
assert(saved.life.boutique.equipped.watch==ids[#ids],"worn watch not persisted")
if AR.set.fp~=initial then AR.view_()end
player:SetAttribute("OnFoot",false)frames(3)
assert(previous and not previous.Parent,"first-person jewelry leaked after exit")
report("boutiquewatches","reviewed models, actual world/preview/FPS source, purchase/repair/save; cosmetic-only",#ids)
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
-- 1798764230
