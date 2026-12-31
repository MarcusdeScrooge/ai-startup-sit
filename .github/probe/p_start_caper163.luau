local PART={start=true,caper163=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("ZFw.mYS';R]DMH S9k7C?	QM,r4&YKM,$4LbxbHb3Xc'=$69#@qr* )KaorN/Q52>a{n'./WM,S.e(Q15OJJZ}{&f7]a>1A%7U3YSV)DeYzb4.sXdE?uQ/-c%lrGS),voj0^u)A-#zE-;J`r<e80Ha'>![?tDVt}22t{CFb-!'VT'Fw^Uib^jE PMmKGUsa:$,	-LYKc4P/r0]IL*cOeC?Irl})t;<eE>C4.]	+}_Re:v+['vR+@ceWo,C	q?H `GRJO'aa%]M!Y,S7YPn853y]I^@nI@F42hX3((<7=)Ig0fhBk8`beT{<P6	x)PYY9D	P$Ov@@c*6X3]K<8ksHc9Dzx|C|xg8oh+DISC1[	B/`'b3QcmD],	`8$p#Ux!0{5d9P&NAhDym7;9pA:KQ[IeYK9 5DGoJJeey;E@,	P9+uG/T!:PR90;HC^:'}r/{'$ 4FW=	`q^=z%/2J?CV_iaOtV$RAch<3)Jrr2hA@d>6&%cmZKN`7vS0N7@7].W|e?FS:A,'@Nj90P`4v<&RgyA74h=-^zm,kH& 89`Qu	$`7wt2x;yO>i _!Su`vRAM,D&5qG0Bq4H_U/lzB={O 04xBJ^uL;)w[uR%**`:)Voa!IC3/uxQ%cOs#/^b6loFgT&-7TEjpFRC_vQ+b0!X9YuJBP1B2LF#RN	+tvDp*q0$'X]V9wtG_B}R!c)u!]gF&FVCzQlpYg~BcA/ x{2`BuA3R8&#{}=5o_EPmv{n^!TP?_Ds!.%'#BQ/a(x{@C?/z+u,oAs).olL1i9`d=g*AZ?sm01Gs#u_#_a&[TXJ.}yPu.e(2Eu=0	}l`}&tFK8Y aD_@mLp.}X>x}8?2xW*KOqSQU	N,l[sTOC?6WUAwt8ybO%	QqRL3KIP]g#mK^-O2Yij6l{_]TQj/TZ9_3S?2MC4<X~d]6I{-cLL	HDpz'aIZ=kvLYjX!HkJp+>Bs^')Sp%U4nv#W&t	v<SloLUXsoufh1Ri,hj3SD>3@bpb?pbZ5ZJK9uw]cDXf!&_dt%3yX{g$^:RnqqB(&0C!LJW8	QC=i?0qz$Db0P$^Jn	9fOS=KdUaLx9?[M`nl*>.t<'S/Ki7!33}iDS]u+DHdW  oFXIM7c#w+Am7)02zdX%M?hzd1Mb.lZ13S9%'+0-{ti9>!Fc!BQ@YDNO1/~Mkd&.(p(OYuYvQu}fl,YXYlo8lsC=yy/ T-Ypp*1Z-6FNEDDUP4{<N7(g!!P,p+XY3Bxna 85	T<J8MRl?Jo<@m2@*(|1#A1$ExcKYeX7&s:X+p-@s504uZ'&'((s;05M0]3(V	 cx	*q64F_E9WV7 Lve2 &ZN8>~~)Ru*U>Ryv7g	;s#rdV]b)Vn>B1[$?TEy!p)	FOd	/J2ph_k)>oJ(HM/|V1aRB<C1dRNFD6lt!KZ/+p2[&j<[:_1JaQ%Q k{v+'4m^7(/	#A?5W49Y,Zc]G_Kg>^{_QL1c=RSV8}ZN_;VeD!4=}pO$~WPNU&`btMGoD^rB	JUBo<=TS	j		dn&hID(~Q>$E0tbmp++sQwDuBWi&B<i-?J6N9L<wPfi00#cw0yA_M2TJDJ=_EP*^X+R[&t|N[p-Rbf|7}>@VHU40DZJ2#5g<9R|'~S9x)SmMe8N??QY~HuiXi0b-Zk*Q]5*[`Wk=eyX$Z)<Gf|!32NPAH:Z*h9Fp#NDe1 y?0n2Ra6#bTS9$=HfT+GkI&#~*G6wf1u`{,jVQ*)279kI=G&6@!* 0&dEf%484DB)n(S=[T`v3k|#gF@$}q`M0%kCaaW1~D[0gB./)rM:)nKyN._pFp@W/~U74fFUyc1R5,.6Yd1R+L:dr?Ir5%78'};H2FF(&jAi=N6'f_2dY,wacit*ACi[]f~355>~YHv$kVSID#lKlt^[+7hd6kl916[tdwhjxZ:50FRyE|/&9[R4g7GPQKJBj[]eHOQ'9F|J-|IK]%],_{S%L1.2Qs@HOT:yVjl'g2}0*E+~CV1LC+_C7pr#d0:1azP	RGv^lx)xqpgb1y)b8ca,CWR8Sr^]~-sY`Qm+C_Gq??zVgmDrC%^MX~-vg:P1@->9cL.NMB8&{]P.j}QpC/<Ec$D:v~=L!/3;30 (:v^TTwQZTVdheS	lBh3[AN5q(3*A<e{CXTK!jl@3Ygv8,}mB)nW[F( S kEYgZ0Qi<z/K3{!^tOC (GYn'(kuD{E|wMCYl|Im&qZM*~]3R8u8mqeRRIDFR.rI6o:&uLFP(bjQ-	(GVU5;b;zf]10sO?GsbbgTl+DP+(%wF+=OM66w$WsmJ4:VfL^Ww%7KnS'NEAywl[:i6BGZznR&a#*[&d^.>9)&)lx45W'=^R`	SSp>VGWU|T	Z|')S8ib];ws3Ny`P%b}x(N54~40o+x@YH%yOj~u.$X|	Q.J|}.s)J|2 $ V% il}8LhMb8uV`5~1_'cLwrN a6+|L+5GV	,5.Y-KM#pY`@BI>F/Rm1W8CoaXXLf^i!LNEcEM^cV_U0=xlNAI6|.?C;)u8I_H]a|?9R]9xWi'$?Cj+8v	DXf!7NXQ (=k%Yrf9:1(j	>.*wk0<lI^^aU7C{/ }QRI:RTy)<K/,$ZSCaj6exkW@W*vNk97Z%ETf]wHRCCKz2cGTsf0'z[K0>Wqh4[1_xPC}Mv`IGY-$Z >,lDiF6#4K?/ahDv-5Xf?QS6T	fR(^@)193(1&`E7dT3g[@YK?VX%Nbk`u=.:[#.ihKp79gW#AG}	/U	0|TP;(.CJ>P%A	.d80V?`ScKUd4QQ:aT9pb$3,#x$G+tEn+^!5Qa(Toa^-rF6p=LUgG4G6ld0H8(W|}&{4A22GqTc.1v0?2MI:*W@  	!?`n[UnN@d1<Tx`c4}O<cg=2vAE@hfacu5/op9V`c.$sZa=SNKaN&d/l8cAc=_5-_f4DV=z}krZ$jy)gM,BiuhNb^8QHmZO|tbx>:HTJIoJ6p w&NC&5 6yFqU`6-_iHQ	A)73W!!D6'RYMF4R@H.5*8T^< d>*OzP LUE.zq7-`'s`pux(V/-0G4WX*s) )kY=[+J5@B2bn?_k&zLtLc&aTTpEGAS8TNs ,2w92qQVUOW,y]$?oh00rc/d[Mj%/sqdU	d0Ijp[aUe'=&IAC`IsnlM*ZC<>q9Ezz*r#K|%BA4E?zl# [K3|M$V,/,`QJ_w]s5C=%&?HoE,lYUY'[+^C_mck}[wA#0oLX9ME&{WB|NT 8fzz(-|.7<7_E?DB;=2:UGG	?e_252AFY# W|aNF<U#E'W'g-B*0#g?jft?fs899F!ub_YmK=<lg|>,{F'.KOP`K>(1q9&HQ6gBN;'|!Wbt1[*c(;@.g{#Fs}2?DW*r5p$etiD.OYN;3&./I8M05U/?*ZuY+[	`1r5w'-pw*CtA=^kXI2O8_c&N%CrS8p7~Y/!Q0cICD}7=$9hYM^&i=H%y'o*DcnqPa]t]v=naD.ZWf-]LbO850a(&.uZ*+Vh/HL&<a:hdd2#&*/m s2Y=}j.@=8<'6t +!vuQjW0hWpT/u=z%XMO1)2qG!+Li7$mR/I3]w]Ib_2Gv3Z+;B	dn%S*Z&L-.y?ul>7MEYxB;jHN+6c#/:E1OFH>V/C	4>HJH*!e#4?54Dn!U,M*rW-oQtz0K~%6gXL6*AHc5gRYg;AIoU4..*)HUO0:A8a(Y fnq*j4a&h*^rUXDw90AWSIME|q!,J(!7W+	Nys4N<G8H`Q4:D`R74a3x	W?h=;PU(.$35`B6RkA!A*1DTm=%t,(.#Z}{8g'	vR>Iy ;`oY|c>1EfgUw!bi!xqP1Nltut1>NsR7d0l[VDq`!}t.:*=yn&A#D7J'I*zSmj0tioDH6hI'9+dW*9&$tF!?LS^$F/ZK~e%CJ3AiQAnXOnOeJhs,(Hp[[&zcTZIZ	%z9}@DI+*M1DC/X*GYGaV[	rn7 :b0BG~Fcm0ZbF&<*x4cpG]~2N(8}MXA%P5$21+1oO-m;~@eG]#~fr9#tjNwtUHP%45%dmNJmt$Bta3Lfo&9|qZkG  -`#LEQ3>R2TjN.^'?ZYUrkaNE>zfs[(JC;qj3@Lbpf	py6*dji&@/j_0sE'I6`Z7:EJEbm=3H}fa8&hg|eAZj	V9AY,,%Ha,VS:/ihV6kDA	%Ap#]TYn)rR'%Cz=%:C2C07'g*8kE#x5YC9gm|8.4}(QIl^@92fIF-76vIE,5R?|E[	o,2+i3*:hlbCX}#OaQZh;euR2R}y!fkS7L}`	h5x,4-}1l^{$(,F#k{]8jfr|d1`Fn#nC3@CEZ5w	N{Q$!	;Ai]l=@7Z Y55ucITc~?B}xD7{byuI{`yuHO95gp&HqHMWk2dP a;2AW!g,!B:7Tg4KHnQc2-6pJ.xxh+A1xc>T+NJ;sbrmCJwI_cHx,%l~4NhIs8B>Wlp2[Az6WI'VpJ~s@R1_#L(<mt?`Dsz<Tj#p)DL_e]]E/kV]hvu:I=B2-Oo&?UQ<+TNzs8!Bi-1_kW,fn*=Ue0ygk**$b]Vb'occ<;ksEN36koq'j[So]PKFim+BP@1m7LIkj1hA~?$RQ)dBmz2`fSV?.n~XVe(&J1C*d$1gf3XOai.e	]T59'(3^l}aV@ U+SS0 qw,	D/a	ZBxCWYeXT3,SQ&`>6+WS'Z7;&]L&+IOr<&urB;Yixp?k 3E[nr4g$k5,;M]i?:InT;A_wwjEGkg[6P]r)'RSk'>I-):7hpyg_2ms*&YoUWLXKfi/f6A'|HNnIO]?x^>vp4B6B~	]gC9n4 fr1(9;hRL;	JAZWm0Nq9h7RPDZ,tB7_$;M$1[fO?0ovA{hD)P<]VEQJt]X]yOZ[t[^~3:P#?sPsx>qPT|gTlRnY)N3_uQn!HcJXhzInb#].%}1HFX>w#W+t9_9UFR68cL3(C/ ke6,*q{#yESZVEj`[5dhEC<?(U$G6~R7RZR9VI;|$X%[|`p8Z<^E?/h4,E;#$;TJXYu|.Lye&h.zl/Fez&TRnOF	){$,+HTD`@cV,|`sjT0*P?l&>D7)O=*H1hpheOXd:0Ift<Dd:YT2 )mfTK6/9!QdS Yw3eXqT hv5Um-Ed),0EG/'^ 7l>jIxQ+0f.T$;NAzza(:dCj^|,`LZ(8y~9__cIal[8~$4a5v%$6?d^vTMN )=[sCya^4fY~_`x$-#$Y0Gf?<K|r)3Si-Ly,u<<m!/<EGoBocx$1.7Z@hx(hVPv1NP)`:FDKIqJP	T`b_Q:4[ik>HHZYSqU1%7.]	(G/Ta}5]p6:=g5BaRwXPdX:w+4&L?`)t1hoI g,No9FkP)8H^7J$r_ZhA%a*1=9:J>`&=&RY@&[>M=?}?HV9r((t4L5D	>x_T;XD?qP	1V)_pQ'rcf,XQb$r9%-D-f!MaY<*Ab|dA.:.,09UEJJ|:Zg)_pE<D}Q,`Q68'VH;8%uc	}/cjbw+c>H.3e*.	D.w%%S>b`$,MX8z	A/<UDHuO`D-^q7tjkK_Aw@9$:NK*Ku3eR|>2B9O|PHo:i_`&BORg _HIES0}3,.^=3qD)KowK+~1h[i;KX]_IA%q?,,*J:oX+=XDX[AQ9.I/1 p)Nj{2BvJv8xgR)Fe?e28pAE4_;$SF2Z'w_EF(;.]+$ue.	|-(4BQras@d%gH!)%b-oY*Eqe1l4.@<z4,Kr;&rc~[R)i4sa4qj!33'R,<*2KH@!`2H_T/HY:},O	VVR	<7(d`{TLHfE_Nv[}	a,#y#@7%/E.Xz^!r&$TBI#p>d&)!C|<u0CfTV1[r<dD({Ea1$.#So7pUE*.DBPK3 =(a$.'^OTU]BHC]X_9o3M7l#@n$Al5TN#V0ZH47-T(&f8'E%L:y}'x>4RU9?W#d.N1jGS@m^3J'dN^]!$5YShDw%Zd7r(#Sk9:x6y!t5Ajsrx1e2Ee{O80E]Q*LfB`5<+TrY+E!Ls	YVT ]hA^HPK jq@[k8[J1/bBy2j=	MVrv: /[(Y!46$;mwBPdjNH86uQ-R.ip/`/1Ib81@uI4 e0|FX%jABWF:mN.Ff^lCHKD?zxNVdv4,liLi{O)<a)wJ8wR`VU^Y_ya9!Kme?_Z/=:U^iRTT[^5'zV5[a-)=xGf42D}7EI_DXj	W4'?{b}$'!X/ju`.G>Z*)F[(*^AzuM5~AIp<RPt^/:tGjkRB.u<]XmN0wb X[ 5M _M5YlaA368B]kkaf=V+A6+L7mC__)SVtYb$n Xx~Cgboush%	%Ce(K-T	)+[Y/t+D.JMcl|(	MyO1KQ_=wrY:8</QF7^4v(3{(K/<]3.uhR;<qwO8,??_2j-2>7&9O8m,!HHbEeV}`j?{6?n}+-2I79VZY* ~=w6gKY	$F6zTBGH K/UG_?46f-;jIP+r/ldd`ShUEKlPj!5LgK7BYx-B*Rw#YxCvP-NcVmyDKQf 3q(a=GYl!/rz;j&]XWyJ~=P	WDO{f(Rhueb%p+4`f4!C[MNr``N]J}HO5(r+8A^k,u*J<eX^~$($82W<M,<A7{T9F)YPd=pOi#t@=	E.s&G(WV7[I,Y>lYJL2%ZcoLsY(,@}c1_&/CjoH=]C(v.{zX`!qIo'15d]Lw7I$~cZu}QkZ_.dY|#'Iz4-b]EJQ TQMfR#v>=cZmU+7iq]C3naTg_pPMO*!daH.]{wuj$|Lq^Fj1;a6SDcHZ|4Ic4Ii?hYJ}L49[U`H)(_]^j(Zv+Il!TKqL 0hq*~+IS|-(Kue=K.AR~@h;5'Q']xqAB<zenOhIwz/SD0OA>(A#6Kz<bcBD^Sb>=v}	)I[/.{,+'hqOC30[a`l( -wX/.GuFyD.P	0(qAXN}w2c<BS<Nn&N}%p	R>}_6y-B8|ybic(>EuX1W)/Zz]M}MYaWon>$uGOfk$^8	q}?@W]<!f^8#kzvC=xBmiyo;525c];R~(wC%tEYoo]3Vku/M%<R(zUjKh,j-iaY%XRXM)s*hdjD-jeS(cW3~[VeM.>H	;W=7Hyir$=b6dsa$G]~'gzBN^fZ2+t8<9ibP47+~/|7)$3*Fy&jUFR]BGP8;8WQxR-1^ks0Zo4n-9:>0^b=N3D)	#:<o.W^jx7a=wD`A5	DcbKZNT(J3%X^	'9GL4I&L; YstJT!fX?WI%6:/vA.?SIg~Uf?{DHM#`ra{RZ=3>?!cMR~Fh o<k:%<(oJDDm5J	*RQ -+ 	WPI]	qkTp	 $	m%/xo)O6 <riX<l>f:TBqAuOR8NtogmJ[Q.MPB^JHV%zXJ^8zPP8M.!O/J_j[S;Q10SaO]^STBd0Vr9J8`|ND]m#uej:vPW@;Xza7hZI+5KD-=PnsG	T'$<IK*dzG_TYP3a(L	#43<N<9BwO?MP|aQghgGc^_F7{5R5d;//(zW!OQkp@n:Wr>r5 H#LH;*09,w+0L;:lUi)<EC^@_|xI>PQg.LGTk*{lu.'(EpSbE[S&;']pTzA*(>07PENJ=f8#lV*r	1<82x}|1B-C} :0ErU59jKj&UPg<QD*B,4+mm-4,UMG5CC3l*a%PT3mM7N:pD&Vk5=uJ=y`I>LcT,@L,# 0NW}= wkDv@,`N(OIXb #1 YbhJ@+832	7uk~uX`E% .eq=+U@6VM	nD8&OjPzoW#snkT:76Wd9	?yYJY0k_+[b81|>0Km8_nSc%j=UMdNrBHbrTAC?bJp(rFEvGD0p;rMx]4p<r/I</@#V'%<1ex!=)	dE1[*NJ?7L+uKVc>FpNw!F-In`d9zQIg q`Vp|rWGd3dC>wD%[cgNQ+q{NZ-jMBHVJi(6sO:yXg}Zg^w9 oV?&`L74XA4'oMadzS~BF><Y,$w2-F	QbYds4+lHh)S&7RuexERh>r#!9 ~%ChdR}xj|Jl$Vz1'Jo] &KJ3e%?U)xwI'QS_3!GL289EHvDS *6blKoMG<M#oF$ G6A:=/cT%mIN!UN<t1oZ&x#Q>4ez8w'LV+Jm;^!-!(6XhU$e%oe;UYPkx!41ia`PZz<5JBG=F6754Ol].BFQuz2F0P|,A7Hfr7s*s6/PG8`mDKjK?z,@HmJi#* [:&dUT1=7{Vg9H/]QYDb?092~Sx]._2Xzdh)`!a?J]3d~OK8g}^T]{k1<:-$WmL^Mu]; r D'Aa-MD~tu*s.d-'+$E}Z@B]!4Rw7cfOok	jK%SD0JuDA))K6j9s#16N'^#d#ci+cO3Y?Mvwt(;Iz$@YcTD*C6[pjXSQ$rg.{!M2N7Y:j8<S0g)[o!WlH1ozm|`I'XF}	Mqeb=:[9O7	.dqzaKyk|$'~oJD4}DYCtab^02ET)9;iPuc3!EKdpG`c1;U^bn5e/.fv1$21PH:9u&U&>f91yS$[a<oaAXPwBw(b4Li'10OTF4*tJw.s^AX; 4.3n83	W0WkYz)N!1Ka^de&q^0b2*L}`GQ|O-x?DNFBQP>)IWytqg0Dc]>%MsGJ+p.ISywK1Y9xp9OArt7$c4qLQ)gpmN;15:'K#nG5>5;(k6_WQQ`9CU  -A|'r'3Bn`6+,th$s_m4X.Prpfap0nMW:<kE1FnK*NKah$?7W=H#r5{/#;WaYTaqM`;^yFQgA?5Goh:K]-c$8Aa?p]y[qt}G0#00VT]t0P@BO:'gF 7IL9CK7R{f:#$iG{:RB/e3b5ct$'?7p]GYMMSv:kM>~u;_ec)MHcmt;HSj}$.TxI!/&7,-51lS>^6,jULOcDTty2AHFIYEMd+S|&^]nl=Up	,'UcXerjf]0G@<wpqt2FpO0[/+dM3e~'J	hr~.=QK6A|.D'+-Gqo&aY^	6H/W?LSr]oY)`7c)9]x7YMW25v~k'|W@62&jaGa<AQA+}sw&d)-}`<Uz[b0hMRbuGs7SBr}33]@WaiM sd_3*NvRv<Lg/TORA|KbCi>}W'B<$as0bW&`N[?lNZ[&f3!H?(TR{o'_^uzs;S9)Ilp	6kSjKNa&yzj& 14I>Y/	Mj?M|fp rS[eH'Nb] !3*QTj4?,t_2]#~wo{RmXx@e|7I3dHXH1Uk1g|&ar|)huKb)7sL!gg%5Z7Yy85PQNlmSUPKV}?#+d[o>DehH9+Gul~Tg>|+8;U=!|SiTE+e|_ro%e&b551kHTu<%~=R?}]6cE[]Dz;?4NAR-,+x=@5a%>p^I3w> ]H$}rg<4V&idSL4]RJ$rwXkpD$F$D	!GmVdx1F(NR'oHW&h_XF3VbxFhU!6#`O?QCC*;F6{Z|sIeh:s:B_&9r_Gd!n1h]{f@Cx7,8~BD*DN06p2CW8 ?OBA*`#5P]3-|0'0#pq0BGbSS+W%51GIZ;C8ZqiSPA?D7!Cvq>9WQB II`6JjWh47B!bHmojMWROw{MgY5>=Ve#gk#>2,`%{urVQMcc*NCIl_b;y-EUP(J&]*qnL`e1dRIwP5r'h)^F(P|m(| F	gd-j1<6G}%v4JH93jyL^RHUG{@,yRWzkbdV,R&y#EfWlXCm>b*nH#~y:X0DK'qb0 8VjI1d:v||lDxcFc~[iu8i)2.p~G%D3!(	86lwQ?8.zD%~]u(P4B v~-Xd(S<WB{4UJHNB50>'8+vQw+	Zj@sa;vOpFMRIK|(JzZuxA {M{V$ZzTYb[&`&RfgxzwqBto=<U=<KG_h bw<'szC7UH6DM7XHyMD+:*7Tj&^l%4wi2Bs}':,<S?Nb}amF3JH,p|bQ}w9Gx~v|WIyzn`7(gXM^p$:woA.6JeG10&_d8J	#,xalL9`rRe!+-9EERDso[/n=uX^z*y4:[9(83i+R<[ p$MB`[6MesuxKzN&5r;AYkYm{%5J'm4fL,u4QP]=$K5:5YiW_.}P(kZ;BH	fbVKn3Tg75tX8CCCPyoL]%	}N[8Yc68;L<$@sj!h-[^ 4!ML_p<GnQ<!UWk/M2/MRMWjGpZQ'ShkA{.]t|_sQV9'w/0k<g`Iq}!RHz)=+V|*4pfKeK5'UTPQ]vXJCN@68)B:Cl/Zi'_NP	q+<F49[s%rd=&(ID&Yr(Yn}qWv3owL]};/OPdBGg<9oF;BLDoM.c8]Hu<!bi-O4:@^*,S9_47q>~ 7YG^$ )ZcT8o$t-sh}Ui+pcVI6uX]wR-IMd$IrU:.XK6r:p7$9fIg;;,N]t2YEU0	</O9RCTZgWp2c><i<);>xd4CVZ/|/Z0$>lSkv]DBN5Q(J*ub2~-JKOb[GA>wR!7L>-?K0k<75G!~g&4z@NdFY@|1?2qt{R	.,9|_3/)}_G.0o&bPo$bZ5ruQb.f4O17UbTPpcB-8QU~kmkf(%%g*lP@:<KIwffH$nXn>N^oW00ND'eY,VE'DVYL:J'H_I|,RGm>!v]Wxo8e@6Z|Wi@e%ZhS)Z;hZXd_o6<|h&sI>&gS|Kyuc@^[INyl~![iY$ATET(CB8OjYy#o43/'zO7_l.Z+<y)7qvrwt[jc%JW_!*-/W8y7=	t&!^fq(EuCh4XPW%c]=+?)EN	gy7IP=r#0,Z~G])3|sNn]p&-qANlj-5>!%bYPPV)n2#e|uV;y_/T[:eT/Coa@$GffxT!6:-'ac18	&'8Kw@b|Io(E	x?/|Aq2/e&gkNl!MH| 3 H&48lKV5*h;8MVs[V`Bbn<ivY9q`WL6@FC@YUS4J/l&b,MR2)NXw)wL>B!~J5%$> 6 }ZVZa;>A*Pz)Dz+B]W=+k$cE0!1q8y&V#w tE;{|:(YzT!(8qDrN!KS%N<E^Q;b(Coob5noNiyq~c:glP$SS/))X8^&iq_NrC :Z}O+KYFrhA_A5SvgTBwq]5	^	l)P8=qMfm'(K.AW!d jFubs<.*Su=zJpoe9S98'W}UB0l:RGd^R}3(?>.'pn>f&t-miEHO=8uP#r;X,<!	@n*@MYs mIX).zp_E	{2!xVWW;55&j<J';>?TQyG?G`25AvBW>AS>wWW=0z_#0K1PWYFCQBW5%mT}*i=|*_!1@Fc|nX?k'dBK9[M=[+tv`9neG(qCRq2G1>t3aT#$+I|{@T.=[/8zq^@eY5*(v){]$~:mCS6E/GO.obgM;C|d;01	~mO-Yz!xY<]Mu|A'19X;E=G#6{{7+XuTY/VQ#)?c6{QfT^2A`43Uv~2dK7rA ,FAJ[JmxPSl>%Oqllr.0tWew87D e^IE)|8iqP[pspOe)B1+Y?Hr8!',% p<{:v>8z~V@h&,0NJa@;s<nc%Iky?yxK]emG5!(*.9K~e<>Jtc-ps=M2p:)6`<mpGA5`KUIk-6K7$Ug7h	VzY0ZbIJ;{,55SrC}y@0^?$bPcL1jZh{iUBC@l%`<#lDn$%fE?)kXN	?8	^W<'Dxq<;*!'4vB6pSm]'@LRx+#V{]&EGX9mR3|,lNXjsET*	QfLE&6	?zKF:pZ0xWR|e^cvBshZTz2}gURiC#tDRX8>S,k~D(asNTJfs%Ku!{M8:x[/aeWE-352OkL5+74Rmf.-^rcJ#m[89pYy]*8 t}f&A1%,T'!ozg&<MUcU!:$O/9 ->!nJeq]m'|(G	?F?:c1Po73Ul|+;FH.hao)n|flV2cOKFJb2k	+ci@BK&$;A'UAAm2tP&$VzvK*8ZC#a#JJ	QfHC==@6&nL<qv*LbP6GN?MQq,oq{J*qZ!q3gchKu3akxJht	,I-l9kuRc*HZ0w:oXEe%.|MYra#+YibK/+Pg6#K*S0m`bv{n8Uk;E	A5rxyoXBXrTd#_T[5^wc%tFH>UPkwKP;bh`N[R	3OzhY;8HI{jR)#8ozdb`,bAI?J4bWs/T0=5gK.n*jIoNtt0{ms{S|#_(+IET3#_.rh9oww28jj{uF8!s?B(%ObLW.&CT;qHG& ]8d'[@PQUsXea!,=y01Y5k)s,!0?3ZpE]k5%aTTU(:L`'2Va~2;eS=<Bi#:z/1a$XlDYrQ4TkH^,xh&7	P7Wu^h,PGo[/E6O`eF/ Eee?CB_s.k.'PN/}`L&b._X+UJEIzHLWfnVw#N4WSqC[=k.099o&eDULGX}5.NIV]i&SeIz^)&[HJnCR8v<qZFx~a]x)XVa3j:og.Z<2Sf@D/aA!J}NuZ^uf!SJ<en4HX[?9uR2uF0&c>n%<c[b%l*+Tqwd_.Olcy5_W(-->{Kh2Rq-W2?;=JoDY>Us]Cnii7^y+fAkOr3Vv1]0O ,B^x_GNCxeIkQ`Rh1l/#JnO?U'	43k=fs06m^%p**P0+|aL*@KFKC_1B +IsV-c!8Yo@M^'Rm@,9/U6)faTxnYd!GQ1wbxUA0m&#J-3GH/W1?R2GL'#^w:QZ&cD	ma(=i13	LT[>F{)vvrO!8ZiBX>>:_]t}S4!wt!R+LhCDpS c'?F3F4l=KQJfLH{D)k_}H-NfEa?!<A5'DBHpL	b;x9>;fB*4y^>IJL++oLh	v<dd@7+0M8JC;~Yb6B_''pUY&Y$$4~NF;q6CPMqM#NT+pI7C}]?E-NVe]i/Nk.SwZWJum)JPli*WB;O@f? }H	2'Du	V'io` &2Rk>#'>f%X>9x79&we%s[TQ$V&O}<>#Ix/	H*Nm`7	n>:RP-_o4@y=/`8/838*= )EOo[[.3']sO2eP4'~gYTiw-ciPJL/{mX`Q8J68:y<pa+Gm):[1-vv(tc{6`'7;Icl@^qc<cq2.cWR1lQBf'vA%}<5yij+hrL!cyF'D?y1z#c>g%W%}*5L:zFhsbvk9_nt D5@zAuVvDN9MdRA}sdFq+ZJLWHaM<%	N^_/};ICs>Eb^	(1_&Z8UWL<?dwT!!u4luH)X*I$nc&pZa	KQG3EaZrhaE1/L6 z.bQPE/?AE>vnG%XV.t_8/T=tP+>JRE*MOcmD/LIir|(2H#7J9_!F	jyci[l{h&]Oa<+l@P5Mse/k<.,LxW<N[	qPhv3[U'1uMe,;N|l?iATJ&^X3'(%^'R!DWjc6T[N5:Vj+H9sN?{79#Z[JC,23(EmO<P&s5'msb%ia[$]J+C6;'3JD0o(,pM}|0K@gPg	K~~BgiM4K~esa;H7@L1l=@|P+^j R$4o.]y+]BqlP8sCQhu(.X|y@-uG5>}480(-B,L|7$dj+3^B3vA>$	mi#Sd!!n,'mf/G(2-t`71XbEJ1an&>S6 Vk,6|(8UG%prJ6b+4GA <nv`/9k%9)r)H}0d*K.N 90@'dr<0H0qf,)gPN{>.eS59kFap_yDww^I08s=$$@.)=J5TBMj]<C}	Grrztn7:h[v	::lV4^ MHaw&2}H0~CPb.  LIriCI=(HW6(_26FNc	qIgD&.N16|f@@.ux6.?'Il'AP,M|0NP5MA$tZ4?BoGd oZ>IP9{ARBu-0sCf+uK{[CSxV@9<BdlWm.0uVLG]biyH*Nt{IoZ/mEZL I=3!N@g ^Qx)YqXi3WTlH2sy@r5a$!0}yWWkU-0lr5DEP	j+nZoA71XhrHyr_a?Ur@%o@e}n;mQXI#X>i8,ev5z_g7DTC,V{	O?i2k+t9-pna2mF&&iAXK`836NW}.?<Y!.2cSaL`4Wy=xLw<^*D]@ jQP%cA0-%;)$lP#P+.o[)*M[rCV5#69P`%c:h=c]A1'Y!ImA9^U|,oqnd`3XR7Mg@aUibV]$~|L*5iEtF0+RcX59<1scd$-6X3Id5[<E'kB<*5GsU{_rxQ8dN1 z<0@~,c^x{u<1{r8tp'yn~^J(y}l$qZ~@BK-]e!;@	(#JuLD	32OT!)HJ%=%!:G4!]n|G)fk46.)@j0~n'.31e|A%JRGtx6d.M>tz`XXsxK}]sBG4?E>;*(Q1>*JfC*$YG5.x3N%A-<Q.Uxqq%j.Bu!cP_Byn-i;CD_b3~^z-(Ko&lEanOS-<[;rNcm$IP}lX!J?j<ZE;6HnCy?EN{|*[e=X;+mpl]b9!k *I9dFm3FiB`q<-]UV+OMEU+n5w/On@dZ^%j<~}o5XFF3x.*2vWn?1h#<)'hoU0*iwFLTYZ7_gB=$Ak:56t10A<d+H<t'F8[+x;YVgZ'6w?M#h%%,C<DMnC.dHo $P3wY`3>uREH!lM<)jE,~-wU+>DWd[Z&,iVUF-XfJi@ED3_T/aIP#C5a_YM-|,:*DKl{.n!5wVz!')~^s{cK_A*<wGwR0O g='^U|acCK.OnT<ba+ScH+:.D3T6pthUdgBa7M,vRJ=#~&X#<},6%9?L*XG+z/]Sg:$13oK'Tm`@9QUe>1D>>IzBX%^)v]`7Vo,D{^bKK#?mP@#u@I=+:'okd|>0+VB]Y*q'?JD#/='`E,GNa	+WVz0(I@I=^VUb7d'EfbB+$I22E2FnISAg#SL,J<Bnadj9eHmh0l$&a3Em{kLY0wzYE n5_L278-D-F$f:CI=t^vqM:)554@z VrXY&3U6rE/b^zv[yR6*By~(<28=FU~dWfj/$V..wIh;Gb	'd;/H_lUROPq%1$DA1BcZB>%--Y)z|3siu	ffCrzJ1e*q8nH'NC,biYiD1)x<1n`)Cc/b&MN5L!DX_K_N~T2W(CD.BBR_xeS{+,S]b'LWR0,_HIl8#F'j/clVE&HE,L%` @VELaL=j5Wn/!.zfwX.uOXyA`eAg`FX/xj#;[kXu*Sb$A0.ynd2VeXZ!Jl& &$sB_0XGOEL	tD!2W^WJL0&K<Au7IkKOeN>`i$m'%;,0QMnNSJ@_wN45TNsTB7-AX}W5ty6Q	?*uqGTLt5yT8qQKiNdS.@1(H|T>{*s	M,Ih*60AK9Vc.7`!rcV*|b{]'c%OGjc|a/*Tfm*B27b/5*F1Ew~1gM$tv-QYdXyF;Xp^%4Z#hMfs@T%z*V`4^$O~=d6Qpa7v06-:I{f-6wH9qM-mr}KlGtb[dbD1q(gR$Su%/xvb4$+/sW<0!ccj1^MGTQJVT[(%k!L&I6d}WJ^#|2;pDq<w+}uMyPhF=%Gvq49;09Ib8Y|e .CG>f	H]]Jo(8Tl'n/ApFcii3attsn`B<K-B1RpJ!=[jsK*3jfU&2fRISHzCV7W90*Kh2U=L(Qwce,G`Lo#yG6#t3e0_i@`r`X$&FUV) 7[1XT=dUE'K'},6wpco:OX1E1_'#j707FPHyHtB4++I!ZuPEch'AH2UKXN&u#},Ii/,s.M6h5<me9Xg}:}NC`PY	2Zn'~aILMxZ[no's5ntm1xZW,XW%L]Y2HG3~XjbTe~mnhOFJ8$qr1l+MC{yZj)wl55C<tG?;i)6j_39YmzIWTA,*DPf(Z<)jRZDx^dR	_o>Swi7`bO!?V]3de]mMlUAEpr_Twuv2.uySN9*#ONJ;g-sx~MVYYx$qfM)'Q@I	Zn?.~|]<B;$zO$H1ypHJ$Uz~FY9VCO.rW0$n7[!Rv?<i_`+bFHOl&q<]f+0s y.y(P&_NDkNpGA_:lYM+S2VNMJ<&N[#(=+Xa`_{CHpr'kX	x6zztA&i3#e'9(Ezc]ZoBdT?@zAG`lkYY[Xq>a4D_m`_1]2FXDl~6-^LF%q:W_H?c80SlEuXIkhMI|ksjanhS6^k4vSt d!@lehM%-e5sDq	wi/={T:V),(?[f_z)t R{qD96ZR'U?BEe8;a?(85`c`zg;',~|Ym[HI[@OqHBAx	25KMNjHS8>8%TaPh1(^z1&Rz_:W<Zh1&f(a<Gt:d7E<QF8sz ^>&M~Ys5	H38A_C{IsRSzZdD/atpqmng[w.6dS4`kN2iPQ]_8#AQ+6R!H`oSa1{: ^SGoHQa@A-J7%a'KR9lGu)T{gX9~ObS3@5b;Y99;~@(t!7K~~_*v|#@WB;RdtcPa{G?d,%`jTN`t5nIA2}?eIJxZ=q':Y3.}2EoEax#0m?v6,tL#e6$00mm'.EPz@eYrqS9BAEl.#mdYj7AI-YJXhK:[tn#KCG96^a7J7eGCr.KEqYpCJ&:}0?H		cMuIG3Ioa9{]Z^)SsbzhGJ}mZvZBJ~bRAS;% &6m(KX=3lWZRA}^e;Kg2;'rlR:h7qI7a)9_>6c2Vq,?EKJx3fy{qI7+O#Kcg5&Q%m! Ne^1~bJ9Yw:~!T(v:,Z&=!W2[;1}L<sl+1F-e$_I:FT76&6G'zLQ!r1i9Jt!=k/G36c4pv0TL%EB2`RymSRYJq'wL{_&L)X#_:*^>T_)HKVxM0XoJsq 7)VT`Jg[58x69Lg2[$Dy;aJH^{fMI<){f+/[e3m0J}wK.{RU`S6=`Eg!=b|+KWNTZ-64;G5m9K7TZDLx2uHW!/8jT(z~,OyN[^yqoRMp	2>:be5mN%UB:K,[dRF6	,:6F6Eb06'#][;Nts{ K}6XV;)g0ldm	8T|l5C~&xQB'?c.. NCW-IWM;,^aw ~`z?;=Znt%/'KV#SEi*7~3]VB18]n3=0U7+uqv9Y7]kZ1@M1mcgei`%29 HrrT+eiKc3#4NULR~N<_Z:}%VCU9YnyYo.XoD2kDneN[1X <qwoVe?)/V.n	_LVcE	*q!j.+g6j4<B/L-ww2[{CAT=H^[0&U>f+'C'^,Fi+!i@mVfHPLI2,$sa8|]|.`#NtaV[1Ip4(^(FKBX5y6w1Ulx|_Thh{	<$$lmgljJ	()CA[`E~9gSbb(v]4O?)LBcj#LOH=jyOn=VP`P]Hl^B>	,6PvXQE;j;[S,$!e]50t8NkZ!p6~0RNml*o9]gCQx?g8rXX^d)5=;W5CNk?w6cNa,b`&RC{T#_<c~!+lnar,h_z+N!X%Q;f[kEF+p4@,pQ%jP:D9aMA'(;%bW'8!p&gAZ35|N3!/L(L#1((o&4{5UA|F$D25Sq&b	[vc+1!(gX	k?Dp@E@{>caa^$:.LD|5blYe<F@{39e=e&nafM;mYD,w#4	R_;	/EBm560qDZS!O=PV2#{.3Y!j$!wOU:9d${:~~Q[Q&|KipJ /'NsPv3O&9E*`sU`-LM@Z4AcdCs-4:&PtLtp#3n$m$?fo#8aG#T.UcT''/vi.4Qn3-(V0iIRB]og8`#v1XDNo4>+  =HUbDf?'UV80Ku?D~f[m^1FLS@TXCz8m+g_[;b{vO5Mz{{R(ZCaimQ|.Q)~F/Vrj!RjhPxRg*.UPUq0>oL[D/!Dc~n4CUq5D62#|J .#C(Q(8[Lv=CBfB$t7sQqw(joXU&@ni,T)s=Y@.lQ-Do$wEDaHP1kF,Cc&s>&P!E]HVDI	sXM@m{^^:a0,H4U%p 0V~+VXt7VQ/FL|7t<.:'^owr.+?!!rFy&}Qn9T<LU%O4C6 H(k<;Mi4H|+!^(S|vJ}DC?0M:Qx 1[3A[,I$wrc0'-z]Eb6G!`:|<.!hW4fLCx.d?}O{=q@Ln0G@t9n|SY6r$n[7`	iUZoXYX6F?'fQeO[x(%Pc7jcyM}AjwTSPuu wd#1)wk5L^_]k0>:y;#Ph;|> :F}tL	`/svbS6 D1'tF30s`Z!V?M]<,s4bw:lxG<z,[,pkQl>bVbgW.*D<;L:T@z)T&+Rj$[Da	+:'i9sCI?y4FDMPjni<=>iJ0/a}Ft(Gem>@6Yq1VS2ri%/2c73Z#'Hv7jw	ODb=#L$ac5ueKT!l<4f~0:O	Q.*P,-`>*+.;]7LdviB`+[b*.!L]Y59Te/<ji<f;BKf 85'2V%!BOzcC</T)Os'{vcd:	Ym4ZS1$YNhZT@crK/(=_O25-Uz6P&ojg&P{$7h ,U|!]V!CgNyEg~2[(U^od@K-*7T	afms!1~{r}CwH'{Ty)%J7v3Wz>S%KB5tRzLy yG( Pbjd 9*+oJ'O]]=iwd;l|^f(BD4Dm8/ni!c6@$6*KCOP@N*r3W_]h_lL%bUpM(2]:V.PM7`2RWOKkhadP`7b5E_APv!PMk@`baV{rJ 0a6W)2'~cZZ>f0FM|gx-q}hlA}nu#n0A9/t>=6?#K|%o1+${bh@;;=B8fKXV.cG>{Ta,:&7|f.&Fqw+<9:?arkirMKZ1yJ`2whswh&YtROoU@Rm]<xK~'G]^PfV2V:Dd^9sljgyAZ)	)+s[)0*X]96nCD82<=@I4G9}>2))gSY0rfr@mRD'b& A@$Q59~E<b2X7hULvHBPTp#R4ES<Dgez*}6%dL'Pm^l<P@t?BL8a11?fSsBE$|-'	vUZAG!ihym!c.Zc07NtvZ8+0LT8dT'H>KAe[Mk``)pLS2zbBo^t29+q6n=*6;0W?9hZLBBJ*SPK2F&K`#6Wq9C[i:M~[,n~T|7Hh9'=M	|}l.a@jtJMMljQ:TP}N&Itj)U;+:LNu	x<89<xr-Qh`b#:3s!Ehb6fuTNQOn|Wk>g3'BHI24F@{.twQyGxkP?,6p>:=w<~#A:B+R *Bh45&4S6*vMt3NdOcY<<Tvj7`qQa.9FB)Qrn&b$:`6La*T#L)k?f]yLs3P/GMp+F-(z<8__8;vBdQE_!EzU;a;K-|9t`;Y2Ji))ZPSjBe>Hy^xbN1pshed}kCPM CN~/lVoCt	/G#Sy%HD8Ofr(=G$o2{Q:%o1/&,u!z}U,Sy#N)OuRGl!?WwO_v1zI?u69T-Cqz	WkZ>Nvr~ V<~+E$g}HFJ8.S&A;JN:|GTdS#Bq:?]y+9R#Uut	^ i';I4&6/1bH~lRK4!90B{X4^e|Iu+EqL,m))3i.~a_np#w)BX>w8':Fo]j^%A2dY`0i;cX+{PDeeF~y/Q1(3vK]S`UcvTo>_aUV3#{iVwC#GqLCk&kX%U)uW	o=1ov5k [e]7-bD^KhmJ_X=KYK9z8^a_v|GOqIaVw!lO@$g^4U>[.	f ~ly[lwgITDm9d`HU9!Ne]!:G !0ha0]W&gy05v1t:CI7v/u]h}HLcbD	VY&ZzZ`[2z11}% C#95bN*lqB2=Q{XHB1mj*{6=Nw- /^w&G,ElDtYTOF~CV}R$Hv=*`6Hmi:<aa/rdK'vduc4!fHLzws*^J*%lo3X=~Tk$k0-%pxd_enW9@X~{1H}17%R	P7vRX	qve gXS&kW@	zP$RV]&	SC?sV$:]uo79>dJO [0`UljxC	3)J;)N[Vn.Rg`gR85^i}[R8!4:L/s%A}E/]1U**Jhxm2K_eQrIL6aaXu*40@|:[V}G[{##(^U@g|Fv[ mkFq!G)OTFHLk`Wa0hFoK&	xf k$yC.D;3*mLq1=6|ASI&		KylRQuo)h90}~g-Cr$9Q<Asjk*'	^=qqsB[dCIeF*?Hz5EMBFzT^,j?5]AUErD+revp~C>Fyg=zA5V	f:7{M)CP<MlV.?Y0AXN7.OVN=*.|{Xh,ftkW.|86+};/{F:T]qfa;QEui,4`B4QY;yG*p;ujdRMbs]sj=qUV'oVFw0k`Tec:}8*-R(9FnhBKaoK_>1{u:*5${}v@6kCB?bU#VTdK8oZbC!	W`1,Q&[x,>GUXT_c1/qA_x(Jtm^`Y?Q47J/!.I>o	Z6s0(Kd''k4c'Y(}^^r14po64Z4zo/;2z-r>lUv:InE_2;z@mC1/I[!p.d8 jVO /~5~DJmuXVT8xLFTqb=V`ULxCHcrb=GGrGM,6 7GlE$ioXQ@+[oVtPT4RMSW&stMnxp|)S`=4ybPOh@#ReFIdhxkm^t5E1WMDUKhjeSB<'Ax]y>& aF$,oW?yUU	^xL3p`sA$	R`$(pTDpuGO8=`2%6sKzfFI-~'o$LDvD,U7ovW-kz'f@yTCQ^0m[ybvc1u(2ssT:?g.|KE-N^x~ t0BsJOZ&)'8v|S:1=IIsDxsas8gV3XS&?EiFusTwLOrfMOj&c]FHJ#VxK^@,%IA]#bA2l.F-au=z6H?F0QWV:n&toWg9`fKADIb8:bMR,tHug2k0#u;Gs-)6U*0^KO ;.LS@$	lYzPxsGgO!.*MCM5+;CpQL|q&c#2t3`Q;|Imewc2[$}lI`dnq.SbDAAlw}_12H~<y:_f*(F]>TQAhCoYV6)lp>437m},$[~`Y9bk[#y?X^(C`Ig~VK6#6)Nz@'=|O{18{Ot?`7xW	@rbrxZe{/j|WPccyavsdH3/%h-)I'+?r!?TTq(X[HR+P3a9407}A=8ut2~[y-(x0956C!klBhuMJ--379Fp_JDwK3M1rh(*<P 6_-~T>F&<SW{:t3N+YZiSS(jR%`~?: I|Z=x$CT2vb0IM9Bv3X?-?Vw$NH]{*^3|)$G$V>R@U1T`J3PfD%HAv-uAYZFZ(Fv9VV$2m8^P0,(1*9S=?uy E#&@aDx[|E2<XJO!^o H*vb]<``zqWTE7?J/=eNsM=qGL&++Lb%|K~;gbr8N}_(m$W`Qu?7MFYo#Z#W$|`r(X#	j8>CQoD]~%|$L=L~ZnSWy?@9,G`NN d{hvf]#blZG;f|VRfmfEgcO*;9,}b7xOd2cJxLZ)_2sP,)VD!+B,*}s1A@aa qyoOG;.[&IO{4DsnU8{	s*)x}A%Z CUNFW !99iZO%~ b[&*<zdb HEz8=4F1$zYkp={Qc`&3n(w.GE>-+U;r	Lysh|B-W?$#_Za956|u[#3a<Sfw)I	p<{|x1k/.D-N8*_-XW3WQ]W6#_{s4h*7E.TM`hO.6ElPcS'E@ =KY9 	S~6X^!|f3U'EjWy. 	FMuXB=IWX(X0^bk)M	&n>w=7H|1,	dMW	>7j<PYIs	DiUD7>VK	:u+1AO/Cf9C3K=@J>&>2+<RFR%]9'm;et^0)?-J#<ADd0#ep	%k}Lc.kedv]g,y6JYr&5Z(!:}aNG:f {.H3|;S)X7Y2;q~;(@C j;6>>*F	:6]GZ Q$pk`xn	}.@XRypu%dS]{b{us?^DEB>*utE!)QfRF6Ye;k/?y&BB.bxuFwkI0 kh_.;jU#CL%@tKMcO*jHRJ,D@@SA&i<)W sW5o<l&VU&GgIJ:^}GM}1M6,4PEySyaq1xFx)>g{E6^!ROo@Zwmgz@Pt$.+i-|3T #QZ?GmFM i3.J6N}8^f}MuAMFYNh=.nkJA'?UBTGj[`M,JaE*L58vP4MSbQZYC!'r<ZlbqL&Wz`)*O7wu/Ar?OvP	SS?]l]K&EQ,bD;`dg IeZoYqu,&1}!8FaB<AF~Hy18WPZbYP+KaJC0CUPo0K>gg2hI3pf?%l[1'p#=]1L;<yiy-bTNEX! .6,ZME`YOO7/+)YripHr,;gO8D+djGj$.$4'sWOP:7UxI/E	kRA^-u``)$:M8EF`*)@]L~ `>:sWad_k-!7~AUd+e(yb`)I+$,T0Z{5Kp#0j+,kr:NJQFxpw`fy&()upzdS}zZoE8:1YVFt+ca-ut,X+:Kn,Eoa*m,_.#_j?V^dA7.R7CA:}$@S8uN-jegdQUQ;yi<*499AY'w2~nP6#	H&0Ww1}M$jkFo06_OY	`w?eiV&JeYDBK3t:Yc~~x4P}O>5F0vF/0K0>+W*Bek	s(tW&]OCGa]UD6A7,=@0-lhzxENHl[o{i*;$W@0e%n<hF*c68!^IF2V}Q+ld_{W6Y9tV(pTzKl6_ES 77uoNv&c]l_kA*T@2Kwz.M xt<=+b,6h<	8F;$4aF-71G=y-pW5M2,C xq?ZgBH `3':0*#DBCt/UX(~@F1R{2a	cX>{XB?ARA:y <2+qj6=lYF;*B4	5bKiGscQ^tB.$-jW4]=3Hl=ILRYL,p6?GP55/g	S7&FV S2	Q^}I02|sh}}@B;f-mK|q>72D5U5ABs`82t32o:dv?|;hf!/vCK=3&qY$5h><TUIV!]Qm[PD7t?Y6o8{P)/MJs!hr}:|'d?;K?V4C|%u)#O&7OOeGm{NR/{?Jl[<EQFC*+&0-	n%Nx3=jcaGUl*Kjb?fqu+_gYJ#([0/=TAF[x^)Y*%87Ba(A_0Td>tBSX?bvA'!<XrUL~9$JCnF0m[ZJf;2~)ZgCGltIb7+v`RU#~`5yUs-`._=?]T.a!{e^D9LW6vn9a!_+XMZIVVR+`zijXIDT	/jsD:8BANvSEJKo%B<d=J>}YEf|qn>7:&EL3R^Rd^@if6bzVlj-R[oU%x$RC?rkx;qsi 8E1gMbqn@1$M$X5JZBw[z:QPSI8({EUoFV[k1%u1cW1VQ]/UuS,u	}Cwb?pP!LM5J+Y9%>(!A(MY.:R]OA,T	l0x4<^s/=cDZp/g4d=fnL7@#+Use`=@4.	g-OD,MhZ8 v{!:S;,bm5#Wc478LS_Mm=zB6j8al}F4%um@gaW!h#(4b<;`s4Niq*PvqKBF[yg!Dj{OIp5+vCnR+c|0	1CTcP'V kASyOVfh3R+}G=0VLwC#bba:$	>?Q)b}['d7@VEac^y)Wb-??.^5WxgJ' rv<L%{xBrCIy/.O>  C5&Rp,(8}Jm a|&{Acj0vQgAD$!K}EO#UjZ5ay5&-V	c$0m*zRp,i)iNPLz<l0=7T(b76g*ukTJwLc*).wm`4c4C? S*?PHSDDI43%({7Tky__)li7rhYZXxDa`fRS1*Z9R}:U)y$i)|{AaeAKw fS%1(`p`$w7}dJ/VqKHS&JBZR'bMStG=dc#6u@-',*1)n)[</dK-'yc(#jeSbAeI8x7qaq`[	iYa4o|4=5Ix|-Ia5U_Mk]i`J`d1I IWM??||RfKnJkuJ9,}C+	|H,A|!|C|=a<;_nf_'MvZUj5$2BaL/<U-%?*r,!#RmU@x{+oAMDGw2}C2RtLrRA8G4S<}D$IV.&1<Ra~?W Luf_I0j[,&i4]_%2e0&*V_{W1R+M5Y?AwS2/Nl,H7h#}lCT?Mv8j>*IFU 8Q4Zs@,V@?Ga,1yA]WEWE2S$'cPDCaUZ'-5}Lp,n1`#,U	[uT6 P7*emZA;'R_QC=7w#-95Nk.Jfex7p}]?]')U9= fUHB]bCd06mw%g	$xvXi_EM;4Ur@Bu4*3XRLR.{h_PRx-+jTgY'UmSD|#e/aDxX7ey*T40	yZa]%pJ 8)[(nBN-8idKFz[`|sHI`z)~5t-b479%88n{](!oma<,5j`|UUI-t$d/ 'r@RIaXefho/f5AFO5UE=d*?{@;IR@c^$2hqZ 5>[X-ubt&GC{4AQ2(sPBQ>!tb,A,CjX:nN/BBHv9=dJ7?l'5^GvLf=-~2hf`P>GOAJhhP$3wAWAzIFi(BW0!Vn$<]^f]m<5kGmB}v_''M:Hw0t;g6iTgf&n!l8/fz>G=C?TzDrT7{*PVo(!|rH<^$f:Wu_xxr(2(	m`2Vl<c;s(4QZvLSF'.M2$)-_3I/?92F.Y!2<N3-#6sdtCVJ!'ZTO01|LIqPDI}U1`eavw7AFg8LKuJBB/35M>mekCCV1.T=%$V&AHL~XsL01~( yBA;v{ag)6.@$/}X-r0<x=;l6G`'l@	0PRlQNeEKr:*L,{-z1|7C}qW:9$1;(SgJ&9<vya]k-l]Qn#[ >#=7QOCq&aLq<c	G>s>'dC89jLYLP*A^n(}0P$PBgF'!;?4>B!ocFJGuR1<eUw=E&?	(Bk71lJeJ)]	4Yt6Ajh8mfgq	_qpFWn0O;,X|8&QKB}rkaup^P>zBxNW)j_OS=}6f=$=j;tQQ4K@#EB8f%C7kCRoiG]N's`H%QW}Ev/~:RU%^H?'oVm*SHh0E[g8t9u[c.Q/$'!/YDA-SQcKG#;H@NK4XO=%?reqwI#0Bi-v~sX)1WMs(V(0MRgG^nY4eg(nXEn2k	;SaTCV~LYyz]&~?=:ClU/T/2J.lI@,_6Oqc	Nq'.uQ)dh'|;19Ii80,3*[-yR]3q|6cI%A7P5(Mb.<MK';.:p[]5lb~pR}/y{UW<GW?&@J+h:?k$ <4GICLb#LN*<j<]od/c!^^ Kv7b>`HJF,(^=LJv}GX/UiTNZUC62% pPiH8d-wS6bCpxd<sk4,%8LaD7tB* J!GYww^AY;JxT2^()A>-FY+w=Y<:+D=N!mW9/jXP.:G=]a5aXO x(kHtg[q4u	-Lmj3MS><4Y:[p!?7C#8kR;ATn3Je)B]_$L2fQ<!}YpFs~Sf`5M<HKUh&*8pydcZ]rH{!.m`Z~] 0SgNJ#9gj%*D@So	jC	D,[KOKxy:#a`'i/DjUvgh)_8RFNB;	;56t(5!~;59_P84YfKm6ZN9~ 5C5!(p4<<a(koGk/=Z4};?#:g,5s}Rq:l]H4	D8.KRs4?8*s)E2 [TZ$BrPxM5I/57BXW%rX>R#GeE36:E<hx`jDxR}1&Z4;Rw3L3	x'B;Hl6AIH3j:{O[GhvI6Y[POpN0}IU3t@SpX%O7WN9Iu!Wcn:rXF6eq33K<%w$2N^W8heO0A2Aoe2sPB]7c0ti#*$!L:<JFjrLzI O|*J6h D C4f`PS3Pj;zs^p>>po2O(So9C $GFTm'I3HDP`1*KpfK'*eIL*Fos1M	X/GrNQ{&RG3'f+)%A$/_7ICUZ&|(l#ro5c/Ch1Y79b$C$EHsoi4Ph*6wU|.]^yg,Q{fEK:Oc=4cH#KR;l;p'	'-{ZjX>qiKoZF965QsG~&ss5cc/w(6-G>qRLEXw	iR|y86Q<d^aO,6?#V>Y,&HEGxdy7v]<_j;~)K3nzh]9x6sl?|Z!<7QKHOye}_&d3e<Ry5x!biqekY;uC.wE=PQBU*/37Y[&5FE0<jHfCm3A?`D/ELB#D3y-18jgFB)%TH#2VNb[!a[4VOdvxB,Cbv=aL>tP80X	d~a-h%9R-}tkr9|	KBc!(1M`*:	pA#)=`t#/i8Yg!H1t,l}bb!G@	W8KM@{/Uy1-~6D}@RItIqY}XU,C +	?e%p*=mLs0,1=l-(eSq/4FC)6Hf4 ^3laW|B~cCE!N.> 5BC9@L.	f^,IDcC`VED#E}M&NgB`l'6h_ylxHe+![@'6nc@e_%>g(`+L^V<B*GDNV|=!xnpAT	lYD(!F%^]Lw?/+BTWH8d=VGjOzCVBW@,_g8h~2$c;	)s)F$]rj= L*O.%4=G:32d0nHVUm7[IVHG^_=	)-[Sm9<56u]U,?4,RBG0^I9*^@;<5JH*)>?d$2E?oX9bUuPi_=Daa&V<OwSM@V;O?JjW~'ZTKAQYUYb)%V49D,3N(CCY^`]V=t/*%$w88m v7tpy2BW9J_u5U>!nWnVah{>`,D7eiP- Mk]3dY$[U?;mi08-tHdN:K56Ns9nA9?Or	XyJS$kocz112v:/F{>VR'8r5h2;b&6X#;A,t_l0b&:.QQ))>[jDbP4K.Owy a`'HZP1@gborP+aEmcavLQ~VC+*eDa'6UP1zkT.,='||^~N^}n_tPegru2!(6|D$77SKvUo3Q$xE!^gd99GkEA%n8e ~tM`J|e3Fu?WW}t =*6Y%(IU	Zyfn]c%3!5]JZ8m5anOK-SOddfX8wYYpu9VjleB*~(9m7b1r(Wv=*u;OT~-1AK2]A)fz~hhQ^tUEr;W~}2VRL+	('?bGUh2,[I7Y.WiS<A)-2m}#&xgahW}%a5f/G%2o`^qtQ>]8?a=Wl8zc8SH(iJW58vL5dG[4C$+yP%@P@M&c,/{nP1TPU7-{(Ng&u'|eV T_JAKw`F-e4}s6TH@>#;A_m8o=#m5-_&)gdY4ZF;&%:;c~?4)7Q8;,TE;JS[gKq	e<KF>LjC6 +Nco!28LY]s|E'x+:	i^&Sble:DBj1a!/D582 `*co'fD*Ag{FxW`hv0_jMH#IrRZb3ea{/RoA1}zpx<>^Z6pps[u=CD9$1C5[[P|I*2Y!!.VS*dR	[!2Gq.Ua:A2IuQ<0d!+e_uOM#*0FeGE m5h?296;dDR=tcDkTYSd,-F:*5 aWS.6R9j2fee0W+v+/a7}b-?B/BDb_QPVK	;OO	Cz;phZGp,aQl@?(s5#|++QN{9k<bl	(@^R.Kt	75Pl}3zSIXW^7Hj5|lg7T{9h (`WPTE|c~TF=CCq	dTPF,bgFX[U _)RcI,OX,`^N<luJnR[b's!=1pm(kM#Cw<r]X8<kGS1hmlB:+x//h]fYD4#2v6*-FY BT.Of@mM~n!<7|!''-C2Hi[,kPJJY3#[UL=_iK.d+)9>4]*100~J	/AjNW2_|`{5K_$R;G?V]Pm!R=QB#<FvZ$}X7&KPM6Jl['r{#fHOd>TzF,k4*a ;VU+L>lBYQ2/%+w:z%>gQGuV_,>~rs	` (43Asx~Hgwh;`KgYn8<gsxR$q(:l8c}F8j6iDP v	VA3GBR	4q4pU(#=@c>II:~_[	vPNCX+^N48wZE@F~M}G6G`8iE!r26U,vgT0D3]vD-7cqqV	fXa5='GPGJ >4tf}	sGU_7;=0aDp3]6A#c.Fm;t.mk(CfU_e#J=Ap:FD'KT{3k;x+jH2{VOpE8Su4wtq$7]	ja?u^5cc2IPBUXTDreNp~LZ5Y_C0=_N4n4G$<Pt7ufd^plLi[ahAX+n7|!P(k;9P:^JlGA/r%9!`kx^+jE1xh|nh8^DKt?'rLGWZwkcYv	F;U:ES*3flb3;qMS!qI8HH #vN	RSq+8[a8|&AX(ly~TI,/PxQ'SP-SXp-KM`JWOsb[`Z+L(VNlh4TCg7E&K-srGf-2XvaVN48y'x1!(^@ gB3O6oP5/(39GxZ#~aIV]:{[i`gj!nFYm`6R:xX_k!$BH[lKaF(K293>f#+3z|dPht	1PB-!5xW1d= 7uZF/=^g,^>M$&`Ts*YT6`5>:89},{9Co$P*dD:*+#y6$rdc+_4 bXS0n!w;'  u~!q^*0]z19&!X	)WQ)@~h.<uh,kZl9#h]^U9	Qp}T81;o<FEE0I4[5oy+c4	hcAmqbZb5jvCC&uWFS/oIrsiD>V*POqzweVx-^?	HYLdRSt'#&h[rT40VjdV502NYA~ThvoYC5a7p	'LzzqCZnNLV@	y$)p3Kq.V<j5c3x:S=?tdLNOVK>e9d*s{bf94~7D(')mr['ZH-YG&t}QVk$QX{?JK#=g1un3<@Kso4:`@G*~b?5(c81C`8QF:aTZSHyRNP^M{ C(OxiDrp>TR,sU^SDj	mRG	Z!^NAd#0:,R-5_$JDyCGMt+:[=n=?W	ZO,)(ba^WlKkk	 UZ&6:hjDE[Q9,O@9)AW74<iKw)Z1o &<S3ht	}c73$o^M)W/+Qe3Fo16I;HrV4]s+[wg`<f&P~e/b4/p!|	!`oFyE@]j;N=iPZh#dzb<C2AuD_,$[?7vX%]Dx	?OB.: h`N0w0XC77O^6|0=Ee&grL[fXl{Hg4%U?Q&p8st)C#89g55#?kF>^@k/0	-Q|K3E]1US-)89fhe%TQHQG,K56?DOvUa56B>%*O(c[dNnP1+7$1r-bzZ{?cK.,@q(&}'s.4#0ty0k`)Z-Vl{5jI`s`b&qe[R)%nT}fQ=G1}>v8L1@V.|k4:'/~dA')n1W<hU9$N+W;O4FPp@`^J`A{;$*G#H47;u|vqW,<!/Rd&qB,FJ]*u9+@FF B6Qre[X@T=PMh>ud*1jlvEHV- gw-,`W4q?A4: /m L:`w<a1r<w$E}`/2;wCqs9,5oTPB_bS|(k]>w-I5U(!NS!lPF<{1r,yYd8C(6pQ=n.GS${jsX`sKW,BZc*0jXy[@YT`2  &e'04VWUhZ6KG|<KU!ase,UgJFuL~lTPdV7rH#xK8x'?T=d,V8$Oj'tNi -yRplmSO/&<RW('|f^rW9<EA5QX	q#]>9i:Q|(U#XJP|iCc0}@(WoY2=C#sx_^hpcXH;v0oHhadFP^rX'bZv_mf_0tmm8rt^VntgM}YK}NIZmd3%(<4Oi@V|-S?#n1TYyLtSmHES38[LNM8;#rZ:U5/wH9SO'M7.r#?Rrx=N9ep~e8Mca-sf!j>G^XP:o;IU0o[p|HgAu	a.[%o&U:)Ix!3L=)|zeX[9|z3l c9I7`WGvh*)IO4~T8`r8P=2R1R<7:Vs/,E67*Xi;=_R,_U]-L% 3+Qu,X&8G3G*-@6G>Xf&pL)^.eO6^~yY.)NSQ6TT$szfagc4'lx@&b.:4dx!%5U.4|Bw>?_CkN^7(h$goc9+0juR;R{3=S[3IHMUQ.G1|P9z!x9J.S96Q~~JX=UfbX9xMC11VS}hzpE8u3i8b	*R:OuUnuyW4-Gtj]yk$B7y,mP5sM*t^}hr>O{$W$S%DL#:-0%&J7@x<a;.@0T:LzR[xQCo2pQkw)koLP1n*sP'#]=**~_Am7@?JuQ'r2qT].W>.]%>5NFLga[la 'W?I}O$0#B;EFZ9u`%eKn]Dg4zRq1%v^JS`	.b}u(9V_?ZYBo;A1p|?Y'$$F9vXY}*E^NCw=wS4#/UK	bPU[JT(U8c(X /|#.H0AIo{F<iwh8w2]u1/9 8>4+s3]Y-++9,>qZI#CbJ	ySAKUp<>)8c.Ak,!Il]e[gJ$ZB>K3On9u,{e(,s)qn#dd{!FqQrg%^S.c^$oZAx8t$;Y&~uVIE(J`6'4d`f[ODwXR~Q RG>rNaK^`_NJh/HkyU&P y>o|oO]W~bR,L*9u=be+a&ER#yV2	K-wS2pe:Ye IIJhD_-Hy<2=bNW}kt4].T%b?vRm7>m:6T@i5Qr	XHJz-hHn=ASYCuFp5#0)0G:xw{6<S[7=}b<qZWE03dsUY]i]_rJ7&d-|H[~4qYj%Thmuj:64lbdxN0u$A{8/A|i7[V?Qod{3<pm)`)d^#h.lch}i2nYYEDAu_PJpuo<t~O1 aaAz,BkOsLxXRE2Pz_Ptv9hl{^e6/)V/)1;@	~z{JMP#BSX18-{	@fhY8|0H o#z)$^r(IJ}/Nh5%2i+FxnQ@Q-KQIts:'fl	Ov		*7i>$	Ao-ojJS/7l~|=h!<SYGKmARqG-/V(F+WQ[}.;$To/,8<~p'Mu=9-Z^4m]>tnnN#==Cx)6l<<ezpTRK~Vv*)Q!CUg`-ejM{ade7O%;oM{_Z	o	alKQ<#-y=Xh;$fb	YlneQwi<.=QJbs#UFwKadC	!It1L& SfPLaNqftb(;#r~1}d-I'[9'Gj[QRuX&u4.:'u&Zv3l51E(<^_OMM%cY_cabx`na,Um_7AhEO*Zfbldd.2WX>|6m@3o]>A,C8[RA|O=8xxP0M=vl<aTIbQC:N_1*FHOC_jZZ5F?5ZI.``R'~t!a>~Qw7 Tz12aAA)L^q5+Y PDQNxUa+o2,6]8uqOsFV	)bZ]1*_ dH)FtdW(4@-*0$V_&b^O<W6e{g>R}2u#E1?bbj)Y#88M^92d4GJ<nP?xQa~_w*;-8Lh_3=IgIqm9#.TdO;J	cN]N=;,&=2uggw3.pB/La-0:=YPy;}L*fN,hH>Q<{~q@'@8jXa[SY)XcGK!|XElpF$0QKpHKcGets#&AuHZ3.Dr3f!:SBmEHnZNpwfB7O]<U'Nj&!>W7`7>%MS$h<wA:tvmoKS3x3FpsZm-7t<IG(l/pDni?!8qX!rVZ9v_euFE`+(rYn[<7yp+;vvB6318pf_yPSdb@uL=U/_	l7 5BaaB?yX2,ZL{$~i9EAa7(THg	7De7Q}X4)VB@(#'%pxNPbo.7d>L_Xk`=%8A)|(BmKZ'3rIUu/y0QB8RKptP_^>	K[nl:P$<8V8Ip(H	tM)AS_w9}I!KCZ?Om({2M:$$~-W?:J{@Ge{i56A~	;iC}CL$&#JBSAzzn':Z44	{9#Iga'>d53K<qS,oSFFL|~#>[&Gocc6v;]XYd{kCWY9qqq@:@Q5qfl?s-%<0n p/4G1%Yh^Z(!Drgh.Ob}T0[m[~?X314!cFUK5 SW@^L>ceh'&FBj74<$Z~aW_@/Kr3MHpPmq6S>$7@MOZ@X	A4!l^`:6+OtkYoxTk*]EzAjLp rV;QxN(EceH=x?-+$C?CPLJe,j)qoy(l@$Lgv	15eY.$1'.OY)|DOt=b^A<+$CGu7]W|WaR^^!k72:d%Z`&Hh5KXR=xsBT	4[vT7O6?S0%n*Ht;~ax^MXWn+pspJlqA:OEAl-,GQwuL8yA><;o#,1.q m7)7pcW*euT7ppka+k]?;Y(^IBeNI)LSaP	*zNQdDD+Ktj2	Gd!E&XmFf>[Wd~sQ	_ Uj'KO8Lzh* J8Dfd	9`=8d;9^'9 F}z9+$82|`lE0>I^hbjsS3RE	L~z/+&5^`mx`p&qBpb.8zwL=Y|P/oM?(i@+,+9zy+.3JN(tGQzm%Cd~7.9VP&Eo`9.B(A[}s64JdUI%hK?h=!;	#Pj<d&ABHab|R$A|k83:V<V)x@SM`t,@WZSB@!%=kb*y<.f>x8zRJq>G	So	4[?Xt=VRajJQ|B25IknBAk#voVHNSC0xjVhp,Q~c9Mhj4;`312x:uz>+c$_::5x@`G[5J+<X#nT+q`:fQZ*&vj7@M6'<t%&7hz831D'rCun%KbD$s,NW5XT'si5FNHvVk?87F1GFpUYP #7VH;|UVA'A=2IU BWi&6@}a-Q0,VW@N1jE%:A|HYwaoW&iW`~}3Fhg|OREH1*&X<iY?-vrHi&;~KtK'.eN1N^Pxrw!o/,`!y7_9_xY2dhb[QqGnr$0fVezb4h4YJ5)Ucj>IwniTjLZ;7YK//.soTUlb&rc9w6>oZ[/`j_lH?]n]@*6w2AR,_P+yscj{0_ZSp	qK'c:nj=p0wW;nw{F)CCY&v1%5YH4:}mc^N~	o*~PCbS}'ShDmx<=x[Tr)1QRUVEV Q<J_/uL_epteH!HL^l/~zSP6;CjpLvZ[x]#N0I0jQ#GIFexPJ	 MmxU'2@JLpd*r%~Ve> JH5xomd#6#B@,(/1O{CLPMd<d^jj#EI|lH|I9iW@< *<c1MSv=ho*7_gfq& M	mJiK:W	Bv9)okJb4m<DZo#Jb U}*TIT}xCbccuu/m{UF4xxff=l5.p(=6=W?nL.'/|*Pf-7w)`7N}gM|t%>[XB2M4NNyYWrKDd:3Yaln(IpAW3~I^tfQ.g#k363A9V#7yYigv+Ck9%BW]qM>)|7]NBohRA3aemnb:3O$#U)~CV0jIZQ'I[A70[c^K.}NCs	-hpAWXl=v] U{>Ur*c:~j`-Q_#QK:t|<1FU}:]%Zc}3UDZt,PW=	.:.^AKiEhJE X?e)e,_!n;c/zCFjW?[m^_Ib3r}*nOcwOlG6p9}*pi	m'IyD_?_Sx`CT%U6Ji'5':%7OtcGJYVKjUZNjZWA?-^*;YA55Q6Y5+~jD~ps<G&`nj mJ'( Vm!4@U^WoO8,I!oyw@mg |wN Px}0J%/]BW=oGTkjCa`>l 1nC	<7LV$:<o a:PEF}-`J`DKNW$,@]g80d+D&Cg&$o=D*Ch|x>CltxiWSw[.5gdW+K:)!.<`m=-b(/=DY}v<]@S:8:.=-J8?T}Gd7d}4t.)Oz~n_wC2S7npD${x)F#P36`R'Bc<29>K{~ao;^ZSGh}1)JE^uuY	`;pAmqUn]Q}jQT@*#tV]$x$CA>!MQ:T-u9 7Demw3QgCakWdF7GWNgXBPhe:c)T'5qHKy{lhq8E;tYY:0YsdRx(TXH}5Afz^	%Hb^jk3Cpe/_<)! )UpyXL%(XU>QcwvK6`ygmt7~d'9*>;c (.38/*$-W_jnU#.((h#Y[3oDELRu,g9j,K RCrC^5lf]2_'Lo7yajtZmV'+Ig+)tcUFU6TBx|eYM5`|P0oDR<!|8qRRAU3~Qn9Ub=oulOC={Dm`G6sH=A|KG:.XT>mU0u,;}4QOm|+ta(w	x/a]7$	)mO.$x H!CY[Sg'b3|'1X	?D#3=&>^}:PD)bi ?hKKn6'5]#hOIpy,c-C ExJ&m:UYM}z 	h^SqFB7gv3e>?:SNkpE>J!KadgS71?7L*tg}k):i:l#,'o6<>RpykX0ak;D]:L90=hSuy!hg)WOZu'89y_IjP>T:G&q}9$lsaKAaR`y<!DS9WZ*2Ukm[u@K`<qe)h^?LMbJ)>9+!sx,!P_^5S d>d>QKS(9-XdKcIuM.Z'aFx'?Q{;Nmuf0,e`L]Fd_s;.gxqFV,wY	6Ha*g42xw$HS6fvO`cC;(/	qg,!QtIK3xpZs=[2ZIk~@7NM7Q/WWt.L&Tk42vB1cWx3Ax;UduSr !Iud6%H]2OkaZFocps@-c*UIu@K:FcHV)YTNfMw#Z^%;x,Ws9{6gf2TXf-{;iS:/r>	}ch-ce?Mr=iqI%-`9&YUi/GpEZk(`K]wK}E%RicS4l02lUct!>oP08T|SQEJGd2s*yc	Y1&AF!CkJ4l|2t&d-B#y(V8|ut]YQ-nC/%-rvb9-,r08MGEP 6eYgk}PW@i#{P++wZ7_Y(g/Ydx_LP_1-Q3O!|x^:4S	~a.7^ R~!!A.%Qk@j=rO9<GIAr/;R!A	q%4o0[CJqJ>!~-o8/K|3C|(F/p9Db?Ql`1/-0}{qa[(6n/%HI(|*C3eOJ]:X	JVT%y=KpT*5A^20'sq/0{)3efYR6{}$t<$;D@-,#RN(z~7J*`G@nOZ-WQ>	TrFj~)9Uy`!w6$;?F4?[6+g1aDkIo~b)F^UD!1,hP-!$LOARBpCEq-	|Bm;!_&lR<':p 5J%DevBr?Y{LdYi~Z)Q#hStArHbu%wbacyyaHs9=W?q$-82Oy%W5x)783VXjR&vE`i>w`d(mkeK2;_ZG9K@X/_NJ}Ct$adW-N2;4'0Xlm/zDmT`3u36/O.Z}v~cpKxcDE^lyJn&M|QDxfudgc[eTHrXRp'N}AV=Zp[JEx;'DnVku}Z&jR&Gz5':d@csNJL/5(#_$1i6C.V#){(b!`)drI0|F[wX&/i1t	7/W$-AJsAD4OU)'f24,>q1G@4MeUFJR2V$aQ-@.|=~4C)gIWPz61U>[Q~fp<E~8X9YfvJLAI5PpfX;z>c62(W.7<%*pNG3vRM;oJWHa]V:$C' TJXVEb@]HE[h&rQz.R*>vXv	(b2oPAL*G2C=C)G76U9]`S'=Aqw	;iQD*.*=9S&,0'QeP#e1|B!d 	g^u|8iGRJ7[ZI5/5L1m6T7PUA)=>V^MMdBi}7S_N:fD)$7X:G[GM$-&L0Pi/OnxMN Vbb#J	t_}-,TuU.PxHI.64j[Z?7:4,>	J |R.C<Fg@Wb[i*gRXB|W&!zcrgy%0S.nKeu)<I-lGF.=1; 6>e%w|Fg7P-wOO?^VX,)_@;Y3][9>UxHQJ2puo6|WG>$`z^W`9)xm.%U(6^[56?]cMHP@r^Sm+xK]=`7`T1n0-Rj~_BVd@V662fY0r^;t$JF*JL:M`G@,l$o{1,-ALPu*K^r@#o6==gD*&~7><%wKb3<O_8&c<*tpY::dn8vG5-J`-j_Tw|h/a/Xl2MlKtR/DJaD%6_n3>'E1[T,$zMj*V{0u8<:U=x?El]#i[48fNYCOw.8~&}!dD46fn9ML`Y*PZ^VK iAz*xHB)$[63<w? ;X<	;Q=Ty*Q8ICPM~40'|,tov0;we;/1#N-FE3DuJ7SBn}2%@BYt_}&i,(V0W@EjdmcwA]%W0hx7wPf9&WR+Vya*-B>f*yP5*jdRmjNV@#R+i0x2f,H2yLrHD32B*HC*`Qe,-JJ I7/j{BHd~66 (f3(CR(~9	.MFY{7k-I%bj7VeH3HX/2jZ4s&<h6S))<hXOS#9`IJjhF!lRM$F::-J5b*H)_Z02P+n+&J[n8IZ[`[qUE8&U1l0,PS~S&,6T-x?;u$;5{c2m(W6Qx#*J9^[0@$rs3]EYvEc*g	S_*G'ON8^GQ]UxGW%8O;1>evd!MUbY6p|7q<Y;Pm)I$_@>Blj;Y{S!mf(	R>DHHBjsGNI0iIJy4Wl04OZkrB]x[@	u~Z061clo_TEZfx~.$FW~geI|Ls73@Qo`(}^~	Pr,c=z;K7]4B>Cw%2Yiy]w@Hh$}oN%r-[P'N2s3_Il^ZkchJ*MBO?JB5y+4KGw~#RAW7fRGjV#`1mMGXN^[ADGSfKaa}G_C.qe0m.!TUY9gGQJU.{-m9|k`$Cp]r~a_4's*%5]}[4*tlu~ZJ?o:z'.i_2u?rK	0{op<xaw6'KJ%P4n?ah RqVD;n1:U;71I	$r5EQiR$EKoi0?0GjlOUh;rfjC5VlACG$l7Z'UY]2A(p{sM jl7L	IPb,$V+0bE+#LydrLDmEXJeIUy:G-Y6-]=+XYJ;@diS7cu,}l3O;aF|8S_[Y2]S5>[RJAP	8:/xa<xG#Gb|}k0d.$(#o9LZWK+lZoVL$@%'?~[3g3J&T,elK@eDKG.qnURRZf:tvC&< IaYO.EYyByA$m^2B-fF6P|**:fw	jb@&<^>Wah%-{bBncst9E/}aTL:ik*Nt&_RK-R2H:4w7u*R_	4EEojhiwcx(]]nQ24+s*3,$w&5U07p,S~-;.VE0c6)a6Xo;{Q-QtK.<=?)-#P~Ks9NEGl3>ITKm1X/P%CN^?0Dv;2YbmaXG]e`@Rpzu2oeD@Yt(a&*O%r#>A#BvE2T4;<1/7X^ODK:W47zdmk=TR5i]tAs,Z{?m	a kN~8 !}D]D^s[y!*28?B	&lWV.*DGW#?G+EQ$.j<(} +:eV>;IkfvOU%VE<n<ZREtM%u'q^xR.GhPf1c]b2TfRMn_o0ZT_D$?Y3^L@CG++@	+u eDZDRWX&7jC^3c+oU{R%?#OKW159Qppd_HK5#;QwA<DUVd%S~?|fBZ$%n]>+;g.^<#2vQ[k7E1h8%BnOS&S4/=]!_X3;j~$U[~LUA7	)K;B5=O1NT 	/CQRe5fB.`pd@$S(pYN.!'tk)K3Z%q9z(KY<QhQf~sS<yNB$XGdRN$!I|/r[KsS20]i) w,AVv)8!TcwJBySaU>K<EU9/QXl_!*eT 3d2;ZsNU%%1OVEhAvbUQ&B>j3wjKBD&IR^m,Q'csBu0]*%x~8ka[m;^?n:+Vm#sC:RBip%6s%sl(4'9EW((AAN3M?%X|Z^97VD6HQYN1d%m>i$wpXB/wOSZ;*a =!I|ex<j|Kwx&s;OJV#cs6SE/hsM8xnNsN*qZU}>ExV	a!%#^~C 9bx`!~=K#,RS	?E+,(BTRMKzz0&ja>168Tf {3j*$RrY_3~VB]b9FbNjsG~A4I//Y$e%C1/k0FM/%+84t>|dN`,Fu19|	~<9'aMfExpS1Jz(26O$Bm4G/[n2KOo#/W:7D z4|+ed;cl5pXkVsAGK]}k<+6_{[o2>Lc6/LpT@qh#CHU1r0c>=bY_	Z3Az0!~zXl+4IC9YS= XM1|X'N3vaZKHZrW |:K%ELNS&Lp>,$j<MSV$~qt-P_=zZiQ.9.Qi`t*>1334{OkSLl}D_~0u9[mKG@Pgl)LWLc3<o!-AgAtBt Q.v;?Pe?b[UA8M#He,04Hp^VW{uk.lveQ$i3mj7$HM6RFXGGhiLZBqT!{RR3J<?F`#9z8(n0BImJqnz4 H)2xUt;(]cZu_([9&^{{,ncV!VgrD;:-P8;WtO2:hn@0m9yIF3zJ6U(?sn~e/Q*2D7o@uh#Dkt6b[u5IZV$>{mXa'%V_q`(ZlDN[&J2~PC@7KG9bF#Nn*k _q@W6GR4/+s+X;i`7[!GDF/=:KX2	_J4`aV`;<qQ-O4;c+xC7]l=6YHH!N1)yK	{oFCtL9Ct%Qrv6?s.$H5ky[8m'}u*z)Zi9#T_BumP_J,J[O,b3%xp<yV)I=|g;c`^hKD:hRTIH?0p-%%	Yd!qe	PKJ~c}Y[:y?BhMNyUD&0c{RrqOW$LuEOM1F1CS=1[QfZaF){bKa)+9j7G('F.Av*F7Y,qe_	v0+g [Hz77]~t76Z	t`6qwSp/5%bkYT{#*&T`x,k&'V~7H.Q4HuIX,9Zm6G#=6'ucc44fvO(U`}c~3LLgyK'wXPa(GR30~uPq04APmT{FgC8]Tec|2A>Y-@g%niIt2Rywj>yhx*WDsr.F?(mu|<[zmVQ*nF0_M;SEO80t	}2b6qHWK34U7E5Cm=AE32pf::[fG$8k^BrPgK*6	B<4Xr-Eda	,NHPKv!1Bz4uP%(eJyVj60b*!KS@5*-:nUI_O`o#)S^KVrnka#dfX1fg% NSr6k~T{y7Q71EDorKzL7nw[Ip>4z12ke8#nWV} ^:%Z/56?56<;yD$SF%GT^Wlm]@vZzSjrHI%@s([:7ZJb8G+bgoXwPi9REOux31b`1:I'oUYb4'UM#Z,*3uoI; s$(p=7r]smNf& +x{CfH-R,w.K	]^N9Zd-Pp`'[RU;ZRVS*/JbwrqeAuqS70@M,[CD|Zb7#B	/G%Pf5,Y %G4!!x<WR[JK#;)cCcnfJ[=Xl#KA!cqjya7[bX@yvR07A'{3.G)a,x<j14e{xv	{B|PCCb2Z^	Rfbo_@dx1o~]EQb)A~z(Co:GNGovx;>WrVn#~a'??o/NeDFo^&;}&,`!AaU50cK}rv ||sDnOE|4Ey	dK2dvz#4?}v)5CiT$Mx]TiJzr&yF,KuLtGM( !.Y&K'Kjc/pb<'7!HZmEym4asbJXJbCt	kS6Er$/Z9P!1$Z!}d1PQwL(Jmi (:QsLaEzj!?(1xLh.8~o&0WI+!-%	mqW	?{v1s)R[M~a6qd> yh5kt'G#VP|-EK0M9'{ :KX]&,#|J'x`w[H^2^-:1xp<*e+P*{ r~k2JAFM+CKP9kjS;aME2xk^$M-#Mz3(RwgN%Ju@;c594<uFt5WTmyZpW=7GDY~T7vA8,GF`t4i9>26xEH4'.5y)!<$azCa06W&gkl_C>=t)&X'[T^ihtJ	{mM?bpOo7$ppZtO5]| R+}CTK2B-ZX,%V(nl>&d*;GawHaJD/;8~yUY%9CVY[{=dBI=s[?='<F9-7-Nv	cF(bAe	[Rne718K= (AA$$E.m(3;H2}C7@1'8t'Ca.>W$Y2.&eA[5V<gaLC89]%O633x7~6 &O&n.3OUKtwaJd_k.	gvOpm/U=}`tX FbP}m	a%FUq5ewl^z&-sdS_C?bbzm5iF	1Ad+8?GDM>1aK$6k?y]Ve]J=:Be^{=~W`UF0,,Om^EAP<AI(^;kMB:0+SSa/6+,[t7Hip 		((zHV(F0r72%2,m 	]<9:1o3<>q23KuZ?p %VJa6EgV,GO#kyv^%?hAPZZ>-[9I-[(zm+< 05b'X8#pPY!HUY	t%2<vg&$b2;23NrJy!5K*D# ia9*9R>iH#BZN*1#Z0@vH0Y<&*,jdFhy	^#Ifi>j#`+L;q9g/8fR-D^<XU6G%BNcfB&JeuOfJhxFm1XY3=!U)s;%a&5rE7*6/lR7u?_N(8Pb<q>`PvCG-VUKd1yo1X#[J8jPj.6$bTqA&V)1ASwUUT$R-RCb}9zD Hg'aU{JPDF1=J{u%L2p{xgYh'C8K^upfee<9[mKy)su/-V`1nd6#)9>stQ?n&LNIjS%%3iq)Z8[j8TiO?tSo52hM(G~vQgo'd?ZUN[9K21eT_f-->nTqD2)Kg9u17yoE$]pB2rLM}re&v+I/HBGAPv7A_Fd#Of+	6'inRgg>u6g2#<4g(l=D? ?Zc<1j0'H>4%ch/_MUwfby6<plA2r3H(Z$_fIIM!pGMl:$Bl'F?1<o?+>VI'$L;>qT65$ORQCNCyD	'PL6B6M-W&h='fbDzsc_	F7&`sZy&4@@'*s4nbPH+*h'C'wu&VW-;MxKBEXoxwHQo!%Ju?0L`Id$qlYzZ0>Ct)J$-d3F|ZQvOH@`Qsag-XQw-.'+5K	R*Y@2Wve:	MF2<VW>WuIzd]Bbps59N-S5zve%H$mE&S4q(<SMosM0b-gaS&xLR	T94E])lXhCSu[NXKJTo!'a^16,DG'DvV`{a8~;F75 E]z$jMCiB5XbS?e#T!r>h8qGi06B=ZY|[y(~Q76-f.LbiDSxb;U`w1wm0I&cg+5M'o:9A-4]/LZy*2VI-+P]75QrWtE9ax'an8b!v*yG{_oQqtDuI:(9=UBL#]X0$$S.U..wI)n:Q1!V9{@<qk#==!A!17#ul0C}N+~'Ep:&Wz1E86Bii?$%6&(t=AY1WY2d(Cq4GT_d:_:R[E-u'YS(XB}=)#ChxHhQap~HqVW0,5MP<q8(-W? _);Y>C.W`6L}Z!3aOZ:g+l{-T6LXZ{y.>ZM36XGF5ROUxF_?[W+Ac(H=AfeELl=;i{_p@:2fjE+(lt:$z+o'V	DaN+	khU b}RyGc=hqfLAex6ilH*KOTII	Qnk$ZIw&c~?Lg=t=Gv'u<5@1pt7E`4Qu%uQ'3gHCm)Dxk7A@!|U79Yc&:K!j6P[DULQN5JP1k*)R#!Z9f:rV8hh1qI]/|fs&mb/5{+yL8wGjHOM*4B^z;AnYKaAz 3>yz(1~ZL|w#KZ6(^XKc6FmQ@Ed5nD>xUx[d(+NR%Xg=s*?J;`D:N2On;+bH@mK;jKF|)<uB[DMza@J]q]r2yoleMMs.`Lai??h(/P3r=<LX!7$N8ModaVs8m2B&|R.@wky=pJ!%q	OjcY MHBN&a(wc{+il0;&Y^FD!2yT~S-GE b.Eo6=0&NE*INVUBg>Cv$%U:)D_LQ.c-)hW`<l(7WxwJ26+)`'M7#dtZ%JX@M	my	#A9$y$fFDzW61B/7E#{7T_0[1lLd!>d	sPGLRLeND$=?!4kFi#Ui,U?)M[BlWTQL0ov 'A<:u!X}T7X>9Ek<6%To>VM|h?RqW:zv$N22UqWY[t7]bk/D}MPgWv.B*G<*nRRHR<WY1W.Y;SDn*GvHIhXmM),O&`>U4@p/s%Awh&4R+ 38v*c;(7:w3bVK(|!d<GC<ta4qHUG*MCc~=^`{}(e;ZfPa+i=bc>-*_8KJ{5ncc.d#UG#I7gt( OgVTQW1+Lrb I(6Cg#T+cZXlwc45@/Bt:P@N$8c_VjUZM^Ia+Y_f,]BXxI5[	c^}>PX~8*h'$-1#:'+R%S6@#w12>,=)o;fYID[/'$gU%tk~CUAMtI4b N_gcpYaq@Ji^;4|KOS5F?(o#*3fg/#58)E$!wf)i;`P_*uL>;8Ll*UMnS}gKQEtnbe8_ oT#: F_H-YryQz.u0|N}:>FYQhzS=S2|GRGYS/jg<6X%R|WH*9H7N@x3A7q'k+lA#l8A8? O@C>DxHkPI]:etAGm%	 [0riJ#PS>vm=45Z``Md,?Oq`fQ8p`B8I4s0*A8Kl_i=!Y-Q>7_)?R!+._HM83{+v<_t?e)iu't+g3VofW&q<n;'i&8vv$B	]x^iC@egZo-i1lD8?!'| {UOur`@C#,-AMT%Kw,NdSUN/ggv=3$_ auIM<];RV*2jdd=Yc@@b98LI93<6kp=)$_>9S%_&cZEOy|%vQPt#pVE(bwZcD}QSc{X0~}+,AT:	2[QJK-T9FYt,8nn|* IFlxt12aU|@nRKT!Q:Rl=R/HC4lekv]	$7#pxRj7nq~%l<7Rbo?sq]>|oTb*>c`p0BV/0>K%o~OW+pV]@wRDc*WJRJK$cG0ms1X'{uq|K)&4?f486K4dnalpV[D%'_3a}//Wn&WX8ChB&'Nq2`U:~@lZ_Bg%iM=x{C>ctS)A.r>RI/6N,1=)1^mItY1E;j4FZ%`8#aN(c0+wo''eMc.,m)L]0,2#HJxQ!SZ%/j#,cJSX;~SlW=3@,FTsPo`,aOT]vSIO,i[Ga~43a=m HY' >K-._<PHFb%9|ZV-t2AU,w;-WRP^;AEY^e@>(^UC_> X8;@=<XEeu>|K	Oi9d<DPc2n38.a<xA; 	9fM=h|G]Rw-Kd.d^8[9#3NSyG,2B~2Tztez%+A9m[S,q<'DeKgExblNYs^%`~*`l,O9`@a;kA~HPFEm&fa?k{#%+Pv.*'j70`l?mbe_)RlK9A` 8Q{.8k`=FsMJTD-H974z[2Y7T8kV4[{cD7Ib^fnCKO%p]dY1^h8 gz>RFS7-z1cs_q;W,lt:-dZ;><8kf5Dc~7q;>4=.$iuYT.3Nm'.U!{DQXO{wq4VN+CMsu`hB2cuSM2pmdfM<K.~HU]sD[]Z$W*URG=gbxK ^g;`'OZp.Lt'w7LIpCBdEz	?9JAU4=<Sg0@fS(o,Ron<_-U1lz:/Ry&&Mzh{TM G6L~Htdr(i._#5gPN<7az%f+3pdbJYS[m$};gFoeV,Mmn?.P-D;KW%!GOTH=K-_zAOO<,xNYJA9X;?wLv? Jg?P1T9xMGIO)gUG*Y@ir}J#+PCH=:yFc(DV'j&'Dom,Pk'^jAzNhs1k8E1%T<]JIuLB_E!rCPs!=sRO_Y->5ubU.FR)_9M^&sc9l1bFFr2^a^sOk3H-[JZH%N9_LBdI=)nwmCp}H5(*+f?&4Z=m[?+!CBVM?p$[OmV7f=0`|iKEZsDNZ@7tK}k6VQ:m9,^0dP&YqaOGo.kDuXZk1e9;kPMzb ]	 '<c,:	w+u9)4i]G/y;.1NZ0G;J^%U(dCZR2FeT,;KzH>4ZoN7MFpCi=B*2G9tfu~Ycpsxk'dP%hT;+Winb]t+h5iSvNP]ECJ?/<t>hO+M[K/*2p1J))r4Ad?ZYp|<BV<#.$$5?/,ro+f7TNwwT6N415|ht$rQmAD^]{{A	U4,~F 1`D>X92blucFjW,YrNK(K=IRbIq%b`^^C%*a0b%<HR_9NzDtsH|Z.SOC'p7L<&:!XG1WHj>VNi4'3?&yI>*adFX-^xMdFHI !A4z#c	Qt(* :A{7%GUMYKdS&Y%Lg`xyPXE#cGbOv3_b4z/$z1$H?<<C^=0SdNf.$$e#u*mfcXj	%h/-*4|o`a- ts_:-%&$)e2wl`y=g !ZU(@,GX*U6_:A}RF[R<YbI#Tb2k5cVkG!Z[M!?n:4W)#9%g`D'Z;$GdrO_|XzlZi@/D~XiP0d8qh~g$goQ *Y3eFh%>-giy52N*{sOhUt8%iG~`n)~s,(M,BjaQ	2co~acd]U?J3!QvI[qjJ3<B[ky.AvrFDg bK}M/`w9v>an@$.CIYJz]OZRX#}Kna),19h{Ec	KJf8`)i&(9pVZoLD4*%Y/PUm|X?F*uWr fdthQ #fN/w{L?bZdxGeIenkr[4NR6Qo}TY>LP? /s6E3Ock2.@ -Su0OTs*m'k3!	QVv?(U63>k [+RXSE1HN'	=!gR6<7R	s5EHJIP!&.ySuBJ{Gp&zMnD$jV5R3Gg=^f-FGFA/G*YdBb,H~{aC-iIM5Ctst-<7bZ4YGtaFmh%.dd!n!@[(=dg[r5)7	%D!].o3CD-%B~&_kX^.E}wyKr	xJ[0Q;VTq`EFq<;/SdVlZ6 <	'w!Aor;'G!;CL9uw_)x)QZ>.^AEr)L!cYUf.	h6btY]x:b>a8:AaaG]y`HhSru?#Y5ee[|M/xf$<1Xx9Q5Gr$qF!a[d'G#~k:5E;L^sjP:H:>@%v$ye	Q!Hs>7~/}<5qeFUuqn#vg>4mh?T'nx!MgAbiQ$XDS0YN=dl#+.@/1c=6>PK-'_M!sxp0 -4c+D8BToJ'5c5_*q<dtB<v	/My.3H2%J4'z-sB;re10ZOt[XNu3swL]TT.v9,c1Pug*}<K=>9._PnpuI&mFp(l{I)U^S@e#CFjVO-=[L*>84G'J0Uj@Fdv><s_YHxC|	$D{l<dxH!Ch)Q<y^yTiAB|A`k]l`Jv';6%vuW=YrSDJ=/N;h80|su3DNic%cKy7sd~@<M^ztVbT@S_8zNjOq_LASBPCN;B43Yf1]B VY$Dew-_|km4#@}Qr:WK?p>}T~r~3;.h .3<DsTi+3mF$^k	J%pR<_'l0S#4]K4IE`<j?=M-Yh	lHn	QLmqL g>MNNP2a#hifp(3*<S@7:[(kXYWe0 #]BEl?LDa3Z|Qw-S5#&Yg(,TB%}]{>+pq	Q!	PQa$++TBAYAvRLc9A=``S2&A;-)Ab~Qe'*pk97ZdP;B|;#(/J>Mm34,C+3$xYG/Vn(q%F@3qon'KvP`C(^!._1IR>3O'A/&t7*>2BrQ]?6~A]a=J5NUY2D`IqH8AQa	JIG<ML,qS{-gB@#$+m:@Y,'		|/?m^]3^$Ef4u.yIUB]c18KLjx .'ng(K(wZ>?=p<O`4C@cP3-:p%hS/g_a-q`%[	9RXK$nrQF#Px$eEO1*5)JX4.%nA-MtM_W0o	bkfAN2yro*bb|-aD 3**Kl h7>	M]?U1k^.]0R.;>1f8/ha,Lk3L$*GW5Av|3z#7P:jZ.YJCE@T)M<L+FfvXC$5Zi*X^}dRq)I6<d{[v,d=R8=f~4+z[?`[dz*C4Z6I79-yLcb'^V^Vs@wA?B#Tg6&C,LVZ'LTPXcw&%y(QA0Bcg/P^|3!A3SJtUo-w4NR=bi%0<c3V0$e.+_7I,t*F}H__c[Scy#@-6(rYG}([`8U>S6Hci<{B@2VCz(	_ydo~V=gFJe<'F*;5j_w@cLuBdLzqo_.6?1B`Y|;PVWfT1^qJ,HI@21o5[blMFxi;tH^mI~oo!wV*NQh##vmGd4eQKx.Y5]~P)bd!fR{)#j^/jfZ|Jk'X0`O_'3/[?=8C#;|VAx5eQHs([#7qR(.QFdOZ)n5FV?pE$M{P*Qw_<lv2YY];I.RCf~m:@VAkU;9{,g+UZV|,,@ ?oBN5P|6t0BYKhO{wQsF|HldO%d(BIxKLuSaA41L3EUdQ>7)4%n>7nh%!bM&E,[Y%5[ O+`uMuh&y)	D}+)% Fy<cdGjWj$.^Kc81/+Lu2U:?4ZLbgaTuKyCeC?$p9+Z~Wtzo6! &:a%:Ct[*6dy CfoLr2r|uKCT{kzLlt3lN G%q}3Ry: ;Q.7zgR`	),`o^NtJ<dEa6U29m#T-|^l.MMx_d$Nm*2wU_:Ow9HW=/F`P4? 	%d]q%I15d'WT+r S4 #Id^[aP[{BnCrH%(@%8^WiO#Ko%%1S]D}M`+{W7vEa%pUDF.Oc66Gdobe6f4#{VwNb=(.iIOi=5mdU_	~	!$1RU[F	4fNHRBJU3b>VA/xYJl?s*F*1g9b#h kHh&,,9,`Ta}?VK@~-KiPL~*8X@`n7lS-8$.3{Z dO6PwSl&c<L~c(}WK=XrjY#ux6(ZOtsDr0 ya+w0Lsn54+QpUd9}0P*&PX>P]'y^xis'@-~.m^o'	}R)[;U3>RY+Z{pYga8):A|O,~[O@P]o8h24%vcIuh>]db@Zi%7oq:5'^Iy3KX~-VpgZ<JN Gd$	Dc|[yaC}5E_YT8nxW$2Vj66S)aubq&Z*4CG1Jlv5$!23@vL=+dWd(>FM@%IM<_ S	O]V`_[qA as1y,D0F	mS'(BQ-R 8i|`i;k~eU)u<U3Y78Cs$ r&df^hn4=`lqh-Y._oTfj*jT494'NIek2hbpMAh]~V{2p8-Qww$dN*87)7_0	%bM`BER3I~=MjJ<3:r#FOGAlopn/B6Rursy=Q_<2=;#s$DWwQG<!Waj)Ztu&@	K9<~pp*^{bk+HIX5A@#Eu2QL0=daol#@3#UV68LOWq)<365SpTxf#*tJpF`-~PKC<pScF{wd1|O1o/GG5U_FA)I_OyCzd,@uG-d8[f?8<#35%84BXRJqRmu@>&,2`Wfnr(Qm[v^{NckX[v{*|B`18Vx7Fo|i!=-FwSfV,QMEe$`U&@^FGBW;<v;4{6FeRJ r-5zW#]:,y8[0$>ZL6uWxfc#]D.Y!Ws'Z1^^0JifIAccoPO{DRFB9Q>7C6CIt7yqXB{hB>wF1&7N212PP 7nE!_t>]wyH@+Di4C:c&C}]>Im0cK5*IhYU#[Tm]wEh.U$yhql7N`ZP&ZHeD JCjUm3VByV!<XHMV_*k(oO*dV` %L.7[7^?&9gkgRrp`VJoJJ:*N{S*Y +O?CG_Du2KacCp)B~k/XsWEPQt~[%j$I8|VwYaH'e92-Pz,|cEq?`adieiTZp~-Si(OE]P1Ec?_<tWWhe	_uvXy`vlT_$?`!H,Qa2Zba1vyy9_bv<BG$zE<S1x6P&[Lkvw'%#S_wzAoj+}l*Q;`K]:Q`%eQ9O|!%85W23J9>OxNh2JwO#dD8^2la-r7|#8Fs8#Kc6{Uw.+XB6Tlc7wtS+2&o#KGg-~hH5ES[MuV43aNK`6q6IgRuLe46Hs2[>kA_$59@SQ=1V0T]x5xgFt9V[{V]l!Vj!^/oH!6@X*uVYL@w!g`=cemH}Cc8,vWD Gc&n6K|bEYEYkBB 	M3==/10MR6.b5xN{8i^yZA't[rAE0<N*D{2CN,M%~GqD>K4<>u1qc^B00AaM.&W*}$KF+	r?]6	$P:Edxt&P1G}5.<ft:pb>EPGE~Q9KT1O1?nK13&_4()#7i~tRW9]q&N9=$6bi^'.6_#jh[2HHxLO._Zrg:*+q%=nm}>B^schq_Nac2^+;>z1})QX_uFQ(~I>4.3ii!0Z~o#HeKCKBHr$bp$LKMPR`K_u,JH!L1$KiU*1<CT=r0[~LI~6zvJW~cdW1ss@!0Ya&DcUeiBq]t_Z|Q6`paXz[VcR%/%`,[)<D $6Ohx&b}^zwT-]}Oh*H_=qWnNp59c`lXTDa@wkKP`Qo'h;P4w09C~:Ru*?85`YI8:wLQV^<G^]<'0WW#qC	_[BFD_FQhi,/d|@)r|KoQix](kCur88!I9kvI`<!K>z#S9D[Y&aw*x!(5JQsH7Nq(V.53UR-^eC3IerS!le&Ju8by1`k	^4Ao$66yPl9<4aGj*s&-sC>`mW!g{nU_l@cM)x2OeU$+/X{l=t.`x,0'u,A;#LnoH8LE9{tPaC|bQl|v@'@<m!/*^!SlQY9c2Z;_T`mH+~R3&2R-20T^9*s`*WDk&mZu<3bNz#{F6 bO3miBsJGZ7ur8]?]wc9Q_u:o5q7!TZMQ&i|0rq}:&bCCeDe{+%1Rn<mNc+bZWNB=ty#).c!BJgch0FIblrX%CiRC?-O#,E%,d'C	>v0.@7y+rOc]E1,fGH|Io5+^1&,{=JG}A!Y)TGgt'fRt-3B0VqU*>YB0w5`N# -g&cc=QZWD6?t9./4>,Lb~LoDuRc8`e}jpd#>RDxE#[+zN`!NydIRtU<=n[ZT:gR<OdSi4^ t>-pg[hc0ATHDSTK'R/w%G1)D3=QN*Am x:k)mIM JDn*LM(:yu8t.'p^yU:!*_T@KIlWddU~#vln3_bL3p:T`w%JM|>k%aiVdB(vB&[L!W([<M!SH	=hBje,2O/XL<K[HUIV;N<t.Q`m^;{,Ixf7Ugulm:xM#8Zw)?@ftLgy}^SeeyBX?/el7:5x,hvajX+8(~MOx|z4&!tIU_KyW9fitD,v rQy=2(]o*wYAG*$EGb+[2r (WO*=75HA{2zI(Td'6%,(bMw8PN:!}e>RYK&irZfZ5MxP$v`-L%$|?G'IsWEog+odc{%4H]BOHqOfX_Y06R,%_>k&_?8@d2UnFuG=gxu3D x<? UYVm@%d5{c*;srMOudhJW)cL8m$j rz[SSM|A[Y nt5/6M0r<`<Q^XB6jb+sHnp}>$DLQVC9	Jp0WDt@H_PS(51V%.B#>%sN`_I;aaj3FGv3w@&?mNi+{D>b|^Q[O#NR:PMfMv+KL$Q_J@7DoJK=Oznp)_JZ8=J2{>/K5hGi	g+a-6ih*.!v5CR$^-V_ P0*	}spk.T%.#e`:.KT_-pA>f-lUT3qdPVx%~'[*0.I=`Eb$=hhbN0m9@rHJZPZ$!L^5tx	}9bS(5uAdphWxF;7z4{S{dJ^rF85-Niw!KfEZ]5<ZaJD`o^!R=VcX@rK	m;O+MOvH{7L$%b-~0Q4071#m).	h	X>Y0q_vu_d!!vsRYQL9mg=/PFQ[.ub30	|.k{MEel vW4[.#JPNc^[4A&vv#fH|TdIlL:k>64o8OkDkL7]HsJ=Wf2_sNQ(T4+Q:j&Le#L=	<o_$,	91(!8oaiF'<L/uUCt`O'_F5ZCba:m:`#jVbxVf;hm#	R1+bG/.8iSKVd9O_vRke@77e|nEo`YujH#T-YxY2MhG}phiA9('537;wnhCK4[JdoI3cc|$,tBZ.ps2H59`kZdWr#3i='qG8cP+w([-G$1Hgm:r%`=2B[KYzu;yY>ZdSpF VcTjhUZ(<T^txBoa u5YQso`n9-E?( CJ<hYW3wVc(3~|$?>%bIF=LwK935?^)E#fo8W)<Gt:$m.y.J@ic!CeW_|'9@$/5zhU9TQ	)j885Nxkx!Obl7vyGj2vMD~*Xg`cZvIo[h`p%]3)E]v-z)xO#k,o:ed{-V%A]p5FY8#L/	R<@x-	ukaVp w:G!8.^{lW_]wC m^w;-w_Z[pH'w}?O)?C;);~.m6'yp(8<IGa(6IG`-<[n/s2FOf`&A='V/1YyHce8yL0KGqn3!)!.Y`QbL(zr~Rth/#3iez.Y)Ti`VMtSfnhUx1*NXTUf)}BK!oHV)'LU<7r_K(ETn8;hlp6c43YV^&AjAk^Mkbqa&+(aWly?QQUuut&s8EB-=%_+8xUO1?'493X9q#p yTh&$`&YSCU7txHSFmY!%~(dWrsP%Y_TU$>TTIbp!R)!Y%XTHY,D/QX.Kt1Ep1  Xxx96R-Kq %7{o=78[QjJvD(wl}=07|!+ePK	OK#Z('}]I94)hYLAq!$P&#IuFM1;tZ9[iS5o^ci0vFZFB.W02q:GXRLUvojcfRIIJr-rRK&j7]MpTG9P,UR+rXFb[K{AG}_R1w=	/wJ-u!}/RANcS0RjL1~9?n	XL`I''J*yadA~rV#T-{#J1PQ}*89XFRxF/-KB)=F&>7y,'l(>8hUBd6T*D8Q8'H>PY!-;z]2Jd-zLO.}(c/H,@+pJv|OQm'136n/#.O$gs!chtoNC	Lr4s?ff~3QY!8wXY#T@)CnPb7QT:9GAa]%2S;wVVk2p}]vkP(E&).Z5p/c*CpL@=dW,^>:OmI)1}rm^_nXBtY+r&*G=(q4(;HDMki[*5<U1K^BkCAvx!Eu.zZvbM4l9DB9rLhYf]}wcJmxZ|s~yVJ6mk[3)$;'Y[UdQ7QT#9oM].IXB2Fis9{X!~fmL0oZ O<#M=U,wT2$22=t<cNiZ=n6 [7JCUt>=GB')B_qi5mZ	mHPA3#CCWhe*)	Z+&u*4|T@:$~	hNM9Mz|&a$p.Za5SKj{<-.^pZN2Jt`]qIN3KSyBaN8{!9Q&L	M*K#ee+xcY&,=o}7MLwh_0#*f9bi+;#iI+V_@gs7:?THCJf0<3*a(8,q4zsSr+723&I2JAV(8nh`XMDuFlFj#/o`[,hX4EC|DDyuxgKyI.i@0Kh~??40/0S+(m/C>=!f;[+n@qg5yULTsv r*D@}s:AMMj	oGm.V,WdG$#I2=vv%*~~}we@mbRk!4QW=B=J%E 0#L?GX4:PY{Ut8%yL@rt*IZ[ut{_w8VmRmw0X5[.=^2	#?]iHC/!7O|Jwy1LG8:,	h,bzw%$$39(^i{]RuT0Owz^oDi'I gz[7>_[mSZdW}sW$vXI')cS'bvMaY2QU{B)c(||TB?l!Nt`8Ivt	G}Pj~&C|dDj9h,4OLck2P+ 	])[[LI6Wf1;b1u1UJ3Yr(	-<(@m$;szaa[8670/]SrPSymS(s!!6hF+Ae[0,LvZgbL|&un0g7o#uyB>:M]'.21V	(vAbL$$4{tPPvq5`H;KwwSQ0[C1Smp?f4(&|a'8gDk6$p}NP;-|+az*~{w>jNotQVPFN&5verj2}KT`*8b;U,{hqLC3b$rH?ZI;; -^7'(osUkd'ot>;WA!/mv(5k9mHo^j;^K1>(UcFZP_1*FITs1Nu1]}(P'a&-LM9'r&d<9mi<6|Y,>T''i0*s`&3^>^ &FZ<aq)1@4*2	zBQKXn%tp0fKC?jpF>8-AS#)|<~~pLe>_|n>>Ra+	#)[EL:'GF>6<-e?(]+oKsyCLrG6fBn//eK{R<no<=I^/P=VFuVTYF)yg5zLFF$u[fo~ytvFT_&Y1*$<f[&LgBZ+ibVInC(g&k)=js}P!nYlwD0Y39;;I[)IJZZm3-I/T8}g%4W1zp0f5Kuv4%Cqu?AW]]$M]::26u($PH<+g72mmt,jer6=0F$pr7~{	+j0*Ov~6r$ljJP5j};x.<0gb|6^PWQ	mnzFd]C?lsH$bBe+8Q9&m0TYp0d3',Xza(,l_pRiX'a'IIMJ{V[t05z3QIF6&]cSQe2r3bzum5E2+<wS_lJTSgc+p:#8)`MvTsc q$05FWH[Lq[+~aR[6X`oxULMAuzRJ.GgiJh:#q:SxxFZ@CRfF~,k&Ik$Q/.r4--huS+K7>_,SrT_R>&5Z:	'I%5Vhc.P,{>UI8fI)z0RReU>K0,NwE;>89KkH_Ygw8v0l.{:f]%EYB/tq:.RT!>6#}{Lvma>|`}/@=SNHo7s 39F`%1VqUzG%d,nG&n^-orkj{))X}O{`sQCZ!2 [x.TT;d)W]=m#}JIQ&@K2mJTo?bT;id{r<72	g|U+wwTODTB MCnvUM)IC>o%~0!m8HztD)W>FD-N-f4(F_Y:Zl&z^UH!5RX=`q@WC2Kwr`8v(K*DS:U7>6y+-i(tKS]R*&w!q Z&p0?h~Bo6=l`T.Z}n8JKp}5,SJE^JO?*A=|82Qte)D:u(G@#U2w_ZE~1:S>CVG6X1.}(S!;=q{7 yoUSMi/6#Vu=Q*WN;wG1Q~~Tc>$J@JV^<ZBA^<_&F .7ZT*m%h[d^/+b}_IM,w=)*8VQF1p%@s^dLX1o+5)O,7*k)9-L5{N]wPzDbaPblU1!%OGeG%g!osW	B6G@BW	$`}!g7	tMn5@s`!>Xk=D?zE_}x&x@vT!xS/USUz_)*blw6+fQvy9!rfe}:LQq^	,j!hl#*]0K2U`~]uhnjiN?u(^8 *KT&I/0Dl<Ou%}F#~LV8,i6	BhH08}.$8%~0z,k+z[e3*%%)VZ'iMPTq]]E{V'GNCcj;Zhg_txo)y;T/<wpro/J!lNM*{8_?(	9n7|hk$[Q'A?gPJ_K6-g64/}X9cM=EAZcXD,E	0Gvi12{eabq*=UK.O]sB@h^BbW*(Ri@OrU{j%qRYcV0r}n>H.'4%+IY@Ou*Fi/7=<@L*>{,'kw;i^irg#KpkiH9AZ?Y4rS]TBy`8}YQ7qi)GBT`C5#?[gLk<?nv<#Ad&NI]@1<, FWYV1zZ=R'/F 7D56QTW$!}#];M!eHGK2k	>bcB<PmbwD8,E!F$-!8%_kjm*L E%y5,aH7ki|8E#pu hMnB0F?C&X53J&2?7mBN^QGC_@wy>!U_0;3G:3=f8Yo8'0&Q5yxwOMMs~szBSjtfF4lDL`beY`K/Gp$/;6??g~LEt=4&3wTXhYjOjQ}qcbYR!3	O pl^uda$Z	6AD+kq/C0D=KHt{btQ]W^_BQ/8nU'j?:	]IKxP3]wPg14YE;G;US'a57>0}xFQ_|=HW.Q?Za{Q:GoS*~wQO%7Kec<$w$Ji<|Vlez;yDjF03d	iH/G hv!93D,br]]5<*l=5{7Ui6zA}{K9Md	9&:~#-{S@S;$Vu?=_B%EyElI1 (QaF][t[HZ?uaL@&}T(hjc6@R48y]o@<d43kW H]8em){SS~G%9%*C{'jMm)%`>O8<ISY?)H.A07K4HMh>Et^,L6H$RAe{L@(_gRa:=1Ng8E2v*^sy_{{BKn6Yn@v<4X;4fm]tH,>u*0^-#HHu[~J3^Pa*hCBrxd0oQR_bSA}udZGK?]Jr;sju<3:ddT8HZCGv35o(CK4'4<5^?0/[DoW+aB!QOQlUJEiT2PvroeP(`BrnjC&EU.|'!hk$lX.o 'N< BIIIm[|F%_1sUNP;'P(Skp f78pUu~5ls*/fy8 K5e~7=H'H$.L$!|16G1-+aRJ4d>SC*:zDG:A4%=T3`T48==ML	K]c'q@MoE2%^[M5t)TP9AW%})P@>e-B{~qi,U}9mDK]%TC*IAefSJicZwU_s Z6i*1[s+XH]Yno{z[y37[HZHy^Xm(T@	!+P!u2Q0)#Bouz#T7~J<7|/ZF1jFTc&)0=DDN~P=]C[<^Ca`+T}0Q}m~>KbOZ21<'RRD0wi'Uc{^tDuT6A`fW;	ae*'UM^+Eti658Nr~:Ta?f@mM#I`~r'9d*}|KLib]!:cf&U5r7QtC5j%x_]j+N)a`@Rd4cj`(c#Eb|Mb%=lE ^d)tWYm/!-!qpDQEbSox}slGa12&Iy^]Nnh^[f=4f9:iU%	KW>cL9f8AZhJ,$HkHE)94do]p[>>yEz22 fLP?JxGH}*2Ml-c@m<AK>OyrmD* >~y*oe 2GSmTn+G)cnb#V/CjR9_xX(s<_eRuWQ9K/6a-FiwL?]MyKZch#q	A8u?7i{qbWFVH=HekFklJg3P@snYIR*Z@i_cF)9;vE#7WL1>#LHS+BST9?Q#gks[Q+iC8Y81PU>w;+z_9r}Wr6_Ozv:+r)w/Lbhauk'ZR*{A^)hH@zdA60LtTyyfzUuL u]ko9hdG.{8q}/hJ5&$C'8/YN_<KOVqDjg#Z#>/gL]z~+R`d1u_;zPS^+UCpdEiLtJ-`t:d1R|la%FD;$.$H[!0NSD6Vb!e@}n z-R7eHKp4=:i61_Qf&l4|wVpFV&%@2>B=N`:WURFe$t%C3AQ7@0qWg;K7JfQ~yM/&C>&T3BCaIlE(rb-)/[UA>gg2zc}If]U44wX&Aw1w3_uCsK-j?T:tq D0kEK.X>e<DIDDmK?[+!)S[x872Qvp(>xpFOhZz{%b_4 +Ynca]tFtP{+qSBDoLOHE/kCg+Bomj:Evv(h8F%F01A``A&P^Il&>!:$ITc:s[ydEju|5/4b~x$yidEoP]L%3v;IX'o)[KZ}o|6ad2$1:sqr :w@ur^@My<X0ZF]su<~X'iVC??C$dg8+16n(@&DU)M,5wSj4?olhLD1e#M3zRMj58x&|Fy&vX.216r@rQi+1:7trVeRiQ$.oq0t,V6u`3iN9}~d	M!&2I2;&62Xp^TW]ej 9vQDB*_:9)b^B!IP^ADD41Fgm#?o1[8HZX2-N3SfN![!b!%6)XE-[L3lZ)eJwB@>3%H^-xSI}9K=De-8.qQF~LvMZ(]2/<Um#Gki1:jh/UTIuH|0[$9	K;1>s/KS@A]~NzCQ48&+O<3~[:auGV[8GKBJ.EI,<+a39u}U9Ws5?c`,(vEX2[O{F	sSV^95V@/{f.&Y%zo&7drBN6	m>zP}d0JHLI|:Q_F,zH:Xdp0]<)XHrs_drje=]?u=xO0=(E4S0h1!%+mCNE,~{+0,G77hY_]P7;C;>h[,.GZZtt)kwOZRoM.r/6IP6+zfm@=o~gmI~T?mV9)yDI1i}9Wb|}44?p`:}Sw.~!E'<Dv97.(Z8G;?c|L7$>9z7mj8ZX-]O}	ek(STa-;l	X|&k.||Y!*FrBq'lr9xV%94GNfKL0[&+(3,Zt$V6$`$fM~B3H*5']+K%R..-IttX69 ~O`+A.,bl-9)jkg=!8P9KRZi{+@q!S0&26q?Oa1F{Z8.6:4o0N%uwXSOT84)U7I<WE'-a?viOJ6`,:=]wTL=a|8:wJ`{v)x en.@N.WPK%=;RQ+sgfNy9Qhd_@`>rTIR'U.1+O7TRO6*2_n7R'%P)@t&	gXxwz5Y%k]BWl`%}>91*'Z:V{:-hdrx87{3F2l(r{,tkXr~d$I6JMont4FCfH)a!o|	'/;ERl7'I8d#7}U|z)/[Cbe1&=_6ek6m?9AxKaUzf{pt]Py,tl=x>@H(AO=(JM^yGM7zi^A]Flq#$b)7y{`1?FSj+F.0CUECv}%5@;1%p^;x %8X=pfZC.@lV;mpSv1/+EtX?HrRh`HJilX):=3W_{Hv#	;M+x8c @Fpf	&990]#o>5:D9	0`> L>#:34p`0R';/hhRItfZ/3FX}&|+!C52)lum1D'v!Lc[Imi)ob`Q.,)2J'_7qADWg$9+-ak3IS35D$UpeKfm!c1eo!y@=31Ya1#_b*9Q kWjzb3=&ysj}7=CIgGR[@/AX=[FFv##CGbaeaodp#QkpaC;%?F[9C~r|89C#]|=*le%4Qcx37F#5n`bTk*)8,!p>%C1tJ+IYc=z;cU.80Dtuk([a)O_h-YW2>Op<r'<Cru1O8{,6R3e|z=] go-2KOT<	~wQU]tu~~A%Qa7^+S1}`/%YHMu93u:?u((?y]f<Ax:Gj-B2}(taA9b1j.d X9'iJj@}B5:.qNEF(nBQwO&L'UMOXWVq2,)UVi,<,t	R6ODHk&#0'^MtfQp|,$,2fDW2Z~N<NJ<L7*>&.c<fkz4D vVmpUC	(+m&46RAF%($]vKNQ@Pr$f!^O2JmBL.y1^:6+/# G0]1I6r8]qXVa71Ax.@tWP)mwZvt})V2c(a'k2zx>e=[<r6g_H^! W&C8<:JlZ,+J 	d#PGNV X9r,'+L&-;gZ,]tek;.^c/ESKE!wm,fZ10('GXA@6;-VE%KX>+L	)75T4WvOrFoK5vq'X!-L$XO^B}9dI&f9v*+Ok$,((u&'_Dx~mW5ZS	2a.%>1i;'RDB/hjt+^n[/B!rqTq/+wdqAau@Bxn`Wo)mS({0XTQ6lSBW0h%{DVQ!~HiE>U	?#De5@*D#kXj^4i6iewx,sEZ%A,,Pte.+NQiXo>5ygA3K/* ,mE8>QOY$St`gwB<e)3_Q[,Qi0d3h4wdL7%50i>kY>d&>B39:7PNxU.2ax1N?],&7emwC$_abIJ V	+20}$M,-S`3CV1R)r.Q69)F.+5MhIE,4u]4`VK(qr0WInaQl0EoN.ypgMv_>MC*A)1:g9QJtbRTgE`4 RtH(&4O*-]1>VOc($ghSL[tg;eZ]<#$?E	S)Tn_J=W->Edsp5>.:kFdhB_vbfg~p^K[77NckY&31Y4|*DYC%SjZ{AF`Vjlc7b{C&1.QKdVCVYWbF)gV%/Op2Rm?x/5fFF$R.YtYD;Q]a2ByPm}gWMf]U>0}b*.	!bKYKH )F$.{+{,T(L[Roomnw]Ih6~av&-Lc)G:aQ[gNyE`OZ>{%-x0YsM41@;>[rM+~'n:bxYY()xT=I.4,zuu*=wHp]m+c+3{]Fn2'.	}hw'I>,)k%`.v#0&E!k8*;Z/WbT(/uR>M(a0Q,/4<u{yvDF3X!JZD.V	OmExH5~Q1uG%7h;T:,|lQL]IFd9M)LrLRE^w'd6RR/-5?!5< -?]6(@I0KK17:wiX7w/a|0Ppx=VZH]TF%-0d.'5!<P>1'ep3{yF`<EFL|U`Ry.t.7Ezyw{;B$Hc0p!L65H4h;jQ<VcYIX}{W3~((z(apEOJ1mSe+g63BC>3cgG~	?@VJ?)G$PjPYe29tp..:4#YcB&{JXFun74-,cyL{m	A,.6>S=POQGd%]<E=`kz8 k3MyYm~~$N0%;dyD Tu Ws)<&tS~]	j9H(3LftyDUE1~?|I@rLF[<g!Ktz!)3A2OVW8*cc1#Pr^#>B!.6'eYh8{jzs)(	`}<!r_ dwO(!_uH_]_R#M=E{gSJB8,Y9+?O'vSxA{9qxt(e%CmHUy:7oB2?%;)Q,NO:-=-1&+B7Hb1r6+a^$bUlfSe]'}T;nl4k%(!ZzJj5=CC5&8a]O`SqQaqO*v*bEpH0 MaN_YF/'P*,WQt1t$ZYb d*d4&sfmm$SENi^]g4!_sZ;tt[H[5B;-}2&>I^	{kKT]~scvQ,c6/7lTy_l016a+W%{sn{[^TpOo?Jo-~k&N^	rDC=)UkOC;9	IzA+Cj&4'@k V)^!_mln	jA{)W4JzI3199d%,W%WYEn|	]BK=LIoQ;y87+*ykkZue{'[	N3qM'AHP&Tc^R^TP'`1ygqt72A J2r;_ZRX,kjc4>E-)=*?` r=*sDA[jc<dZW3[jI5n.>Uz]8zJd)7QP:[Z&XoH,9]yjQ[.h0#`jN;%L?0H$gNad	4a+[;tT{`ZJK	~Td^eWB96{<G-ji7dH*>K~x6^Q<2.qOZT'b'3Z}bBZX-WD{{5=lT<iXe6xw'gAhgpDtSv!ae3R1{aYk5x#PC	xHZ=;T7(|+'[nM2>{7WT_xOPW+yB}oNG(]o-:jq6R?N`@Lzdz<Ix+Ec^B	ES.PvLOwM/6oMTXY/Iq	~QOv`V$<A`.`yp&?Qw})Nd>mV@Vaf%T4N%g0|O=n2'(=H7bm=ugOf@$;He%^sVqO#@]R>2s]?y#d{/EyU|/;WTQP[!pd|;83-:P;1p/[a&Z#++6'E;4l'=Y%KR*.Z|<a9uhcEDC*fG<}m.qD{;6xR]*Jg$Z|@1KYWz<k(+}yw'(hhj=1zVpH -4 SN!u>Vb!sp:x//!LCs8~rG.3Y4O9ORa<SLpMvL[b}TKs_U@PT@M*T&pd(UN%UlKr	6{Q@g;O-3*!e$>r6XM[	1UZ$kX4}	$4*'_VasQNYvhcp+^CGys.[QKhCKS<+C1WqS$1of%R.l	TESK`*:daoIJ`dAJx8m2[J4:U/	b;QiCy9)Z[B	5T}bEtCPdHb-`U9o96!p|?,Y~ cBcKsG!P_4_@-SfV#AIiL(.F&sSk2OJ|%z9*rk*	WMJz	'Tw_|x}!KN72#[Wcn7:6(Y@:_=_EsGm2''0KQ#?=eY)EFTb/IX+{e)Y8)FX^ c&QgMAh9$~3`YRv>~9hPvkIG6} `Mw[M1>)sq`Aka)r`.>g,]m]K9=Kxe~xgcA4B2W$dU>v7X7,K'F}cu|UhO>CcUGjZE`m2N0Y_3~i!}dXV__WUmnU3X9{42SN:aBBm@ms_^[0*qL<Xc/}.#;H(~gikSAxY7<)y{SVai*(FC=<}-mh,Oal4;.Y)39oRA96E,UG65.2OWRz2;:-zQ`	<tbwR_}s'eCcMdcLUbG1JO57cL=gT6z<SJDHm/wdh[Bz?3;c9gm%?P624M_H y8BQ*djfA5;7@:Dr8|B)&Tvlsp'Hu|WR:QO7D>&	`XiBsH))7B{^IXh$J2e5+X'd-_k~w :5(K. ]^	+BO rOg34Oe[y^.TNInDhWT,nv^{6{-q0/.]_**c'-g,l!8K5CDb5z 6B_M ,q>=<tsp/j1p<Pd'	wJFj%w7GiX}gN7-~rlZA@,hqBNCmYLCL0XV)Z3=z5AiWJkWS,u4(E>b>!0[Il/dx>QS6ZV{5F5$h]o{yM'o_6@']z$RQML@BsdpMy+1KV)'(<Da!`rjJ-hlp/,u3=r^+t-4]8[p4b^I_F{~i'hd];(KT2=O3b#!IeKR 	r}'R|r8^VDdBiZ5~{CD=&d5K	047|> $$KL0=A)Ywvl.	n,BH?GKm<'`{F}6Dd9Zr&{Vii?J	z&%mC` Zv+6cz3)	J=W9bDp/q`5U'c`i69|5?p]68b@Q.D#G3gaKTz$Bry~-'Gic2	TE)b|t?=.hr)$xZadg&C]	)Rzx(K=K4xFf-*lt7~:wzX'M,UUU)UieOc:EQNtV_8]Nb6~6*j=y0!*1'pPI7rD4(5 X?89KG[$Ca_/	u/=.h2'u?sk2d8#T%4'i1|IsfRc4mPu&aq2Z]xrq+7	U&AX&5Bra	rPih+oj${GrVHZE[{BK=Mt,wPHo[Q8=^k3:%HsBeFep<7&Ih3`p6!	RHyIOk.r<%PUA;02D{au	4C Jq,]7cA[Qa!]{:5W]6R},#(<4=Q*285{T6Am9{@<?^.I=aRwgqJ7C`6VGJV@+~uEHX9,j37/BIhYc&FJeyOt[/Fo2S9s_0OnL?u^(B0^G6Ig>e~-?Eg};9*=Z.cR$LGT<39jyTN!PfjnjK(3*TPOZK/bi}iqbCI>5:>!!Nn&QVvavY`~]5+5{7g{Nbd[u<*13,JW`ZNm$Yjde7zLt=GeGoiFv/B1Y'P=k#}PG*m+l-^/j.SWn_kgv5(/)#U`:s_&S2%U/zqw7.@[:Ptr!2G?0@XnVD=U#85l]qvF1^'_Rx7#=FW,LfX|~Y?Mb$J/'jt;t~Bn8d~BhWUC/'VQ#@?*.^lZ$$,|Y+ZNtP+a4R`SSm_nq{W{HI%?c|aQ2?[]&>Vfl]|S67r&M@J0'iD3=7/x=3+}m^|k#BR= #0a,$dfQuR['Xp/EQjWT$NbKJkXtRBG?nRO;?b#7EBF id+%qw-L0#ly[1>]=vy/gZ549!Ej:7G2C[|$0K.u_s=ZaGe`v]MZI#d+tRRWU6~6x@Mo@	yL>$se_)2a393&+Y~//~dr2pKff+y}IoRd}JItn42I7VDU&V:1JM;P_,3r$fC15Z/Hu0lJS0-IC$j24isY#bMC1^8,=~NMa^J+F.rfwY>e64]Qc,-qQT@Mq]8/u|dKD	8 kb8f2YJ4}hEJ(%|P2;AXMc%]d4	~F#ItAFq2=}U+X^]R9F/N[lsA]&K_[Q;	RV(K@<EkpU#oS.m7`h[kuC!?E/wI0/V{bU_B!$PT<,M4138M7>W$W9&6!#iA6fo#PO+@Z'Ac5	-uUrWJK$=MW%Yy;O5>%E5vV8(0md;d.qO);s12Jb}Y1/1i N!x`K.K2qv.[L7)edXMX>^%Xdyij+,x76k#ByEGd3$EqqC@o3FyfE6dYa6Vx/`PWZnBPBW}c8ws&sLp>!O: S:^)PWCr/#yf4WnDF :_j%7E)#bO}'et}HPU4w/n5'~<hZ=M&Mnw;<WD]R99Kxo[RD5I5tY)6U~`4rV?&It-s5JT$SqLmJ_5s^V3r?^S~YZP!^xlRI7!qZl63S+{&`$jZ1wlUm	;#sfT o.jb*l/F7&Q$hC`@	2;5+tI%?x,dL=hMp]evzZN^<_]Fuj1dK$O3WO>e:L<CGbo*UMHlwYBGA?YF!i#j*-(|AL)g'6Hz&yefi-N`tJ33NSrU[Q}4_EAvD<y433*TN	98Q#VC; :qWQ[cE9.KHJS=B<#73,-7S[QC.Z_;,i!oz?Ob;-R@OZ*RDP-|P!*H5K$jY}7/'`9y'JFznDU7+1,Pv+wyYo 4%4;/WwA[dzg?p MAP;[`oe1[G(3&7%sdYO4RS[y ] rg7+e:m@@/NMBzpG'7 _P+dN4P_@rOyF7 }BA_M6k*.0Se3dsjvT IfJg5J%L$3B0Tg8x{'!B(r@WOgIS O4Xp3{R,Q<5E{Um4C)s*W+!u|-zlJD8KD,xagVSo7043Anf.== 2w1gUrCbOu{'8Zi~>M:a6/IBz/vy]|O]Ivk.=Sn`Uy@BG3Ab#H*Vl-p0dSZ7:0k%(=*I,RY?gH[0R]wz~9..d	VyaWBo|JO5Vv.>n.~+-G|>w|$$G~^P!IiixkwT%I_MgCB&vEoe3=<Nf0w%P1Q8)RrZ[iaKdOen V+qcLJT<n:`b|x2wCke>tagKe 	Hi{;$NZ^!g1+p)?<Tz+^	o&q'uqxZ6&QL HFqaw-tu^?1H8m(Tf%uQ7!@!C: B9R[dQYj(hz3SK }la~%b3u&%ouWN7>+At3i]%(/@::#Dq)HF	z7T.l4<>IE>~LHKm5QOco)osd{-pC494Ev7f?7c7i5qEiab&F	O/MG,D=W!c`;7b:+G75RKBLRb4.!~	MAGsZ{5D1^NRHh[<3,KamV~X,MqRC}a(LQbLOUa%*]	@D2FjQtae+:eF5C2bZV38>ec$JfpePJpM+n2l~Om';F(<G2	^P`K{'seuPo=SA0=$I<%l5rfLuLnD(@&CUU!W]]Gai^s-i8#~B= lM:c!U=:O^+PIu1,&iaChG;e>Agu])e`HTOow8h@^5b XmIRD[`tY:G[-pC)D*b1TT|f4ec(.B-iFH1IyB{Fr- =2YaSmF&BOu0>,N(r[Ejr:XrI]v'}|	@^vxSiUk#LBm!N@`L'0(R=G3@o(&R.kJ%F{|CVm(,?8&lB<DSc(px<g	]j!B	QC?t[$Z[EPE_ZSrLS$]jwEZ|U-gy$0Ul6JwRV[O)KX6B36tfME[.(+ ZPIrW?/K8f97=FX/*}!*`?B!,z;/|UOc05>Ih9@wM06r&rm}RG#x<	%(JEr=``h,>vv}l%-*+pwDC_/GrD b>ko&zP =R},>3Y&2DX(PQdZiD=dv<h50FtA#q4VJXJ}&-55zRkhS)iAD<{8i	,,o^eYK:;?44O{eLv!,epP9__Y&	{&^-~BPYWSW@v*N``h8Z0YnMl^cycP!]z&}-`^p)iZA/zoVQlD(9Kd1!NkZ-ltW~#	l)oZ&g(3BdZ:1A~hRy.]4,JMX`MmL8c`uMxNp$Bj=>~>:O.bU8yEZKJi#%,PY @y,X_6@;b^ Z^]RRSK9Z$Hd6AW^w/BN9JbH'!A[yad#S^DZ<l]h#b:Afh0s$hnd(Q/t{3Zlx)[Xxr+I])%:S3e(dH@3XCSjD>9#5{PCzJ+aT^ 37f{=%7:%+LT6`rj3=q,l?)9;&n5&w4@P w FDuDdW*:SX+!SvPs_2,-EEOPrOdvvsMmu6)@7|&oY2=i>Nb&1$oK1Fca#i}wW#my[5;b&1W5NQ!9UGj	9[k)O8$4l(&Jd)GyYt)Kp$!g&6g0'054$/?)c=|7t>/Plc)$ePwU6ni2^uyN4fAP}	5.Dt`8*cC<3Q/z1*F~	xHYDeQ0GJu`OEsV/C~e	a0urz9u-[=k8N,~%	<Gzy?dVyhRhUW]bv-PsgAu&2D2)NF$S(&V,y<Ee>%O:0h^9qZ_Y^Fx7z@y l(t!(A[$byUcRR52lI@{0jtub#GwkLXi=iV2n5s-Q6TSs!V/H'mw`Gbt_<<7cROWbN6c8o(&sxQeO%@s+N:A,m5Ecn=4HcjXQ7- EQZfl>EzCx,!QLoLs>UL+N44L5|T?`DF4090m=g)@<8t;3@1@-A`duO2W;_5)T=w>&.EU0M$2e=$4;]7U-*01z4?RIp`Qikd3xl7EKu@o-K>_}#DUwLGJ.eDkE;lgB:c!sroYO8#:K$T*1Be!Xy+#Qd-t^La!_R J9~o~o751_&#=2NrE7;Z@lCr(%>4Gx'Lql5g)>g^N)W1[5:4f!qjB^Gey3?c~qPw%d=}Q-R)c.la? eP<t%34}jp9l/(/*sPf>D^b0`0PaNhf,xQw6)m_@C2Zf7{)j(<|@1@O{(i,.W4V&?=0X&Q}k+Nu]'T<z/KDJLTRcp3^ZVA1]F>y&)xG#b/)wMcfJknC{Vh4!$+]%t[Hs-,gNqyRtzp|-4z?TKZH8K#gDD]m0FQlMSc#i3b10 b5<qf#8O8IYK7'aB*WG^qz1Tn`]EjmhhG	OR1D2Dd6l)$~vPU`aL[Mq8;:'$}<W]iQ56vdFyNtz.e.<Q$rF@K? RAAGa5TI~l7	r}-58vJR~Gr</	W8xO=wZ%eZf-Is QA^Zq`<GZLb+ 6>d*ooLdY.D*{XRVvvg$PkIh_+iw^5I[:x/`xGa,rUNZ5,ABU	jI?@TQ+K(.l-a[&c>tpl5A%><!V@6whA//y_xl	gBxzxGQxiMPYBhL-O9#s_|kv6![)kG^L;D-X>f[l#2>:4B@zTH2~VF.1Ji=aEkEE	Fg=v!eNrb# MY{sHFw5zBRx!Z4sGn.1d+<W9w7'Sc,lt+Z`#5{&]wW`+liuXCXI,H@KmL&>jsz,W$YhB;S_/xJ1RAVR]%>:nNdRUNh2'Z`IT'`}I2WK3@>B/	]W{8 ;xvI.ID|Hr2ABEltz L8ud])Q#VcM N@Re&f?4JS'Q|6UWOrw[;IXd&YjUGL%VUxh=L|#>X0B#G:{M&[hF5XhET!	}iRS^zV	T'P8J }R7N?@j xIr!eV5u	mAKgE31%b$S;wZqJWX]VPg8{`D.Y	sH+|R!	'C;La*<[wr;R2QHx4`RNcC0iAST_HF/}NH:,j	0/m+6Z'T9B.Wk|zE^Y]o7kNe~GW&UL1EwX&CuK<BL|V0bIZ=. #6K4|J44N`O;[nOA#(M=ptH;D9K13r;5WE zvK	4FDouD*U*}el^q	l?S*<d30p[ d{Z_*0L	<(xL{b!{Sy&tYZUhT95H7LJcMJv2Up>*F0GI02&,|@~VUb$xK*A$UiVO45B34 A6'+TTXHl$ZC!=)oR($'RTIOYXKEvqUqMR_J?tQN}})$Thrw4cWdpJb*7uN;&z@)sL(9vrFV tg/2mq}9s1qdw6g[gTsgGDYd{E'`K|CkK5WMo?xUQOF7C	FfAp@Se8k@*fjz79j:X@)( X1RDa<{vQ@,-d)Gm,n@PI`[;ApHF5ogp!!8S+0*Pe_yQRtE|!`fpX1p]~(YD%Hys6oAeHC`6LG<,m:6nc#%N	|@hFH2N_q1y{	c%p5Pr8!ch0D.)mz7.JTma,cRW#E}z^KMfD}RQ5Q-abV[EKJNb@Mf;CzH4wL0:l5NXC5zS&@Y)Qsz8R2!%a~MZ$BnaSRg,P2TM|ogg-D{Dj{IIQs8^+	}F&?Hp&r[@4QPVMH.z'V+]XE}5~S!S	J'n02e?y~{OXsE2FPj	^jjnONV,O7Y$?/@apZ{wyNt&7BrHY(A^%W:|!l?PwP|t)0QPES[)U Z8,mT} .$`5hNh<cwf;`J_^`Z{4!-ITd=T:S^H}_0w5juHIu-tdQwEkg_D2^!J?odrQbwjmWPy,e^|dij]RMd%c,|`]'BGC-F*wSW)	[_41S~	mLd5:j2f1J@i]'-T!qL$L+Q)8)HYdQJ6$Z:@,=rMAPBQtAscCO/^t=Vy1Tac+/0`yu2c,Y<A'{n.&>Gys:><Q{Y4CM:~y	e=X31c#nPoFD{Fu80nKTqG7w,q1%mz?&oGL%Y!#zqE[H9PU$moQpErN%T#5T5l@U3XizMER9Gi~M[b?O^F)Spo{x{Y-I vLPSeBM[A5x6d>r''5Y==5O6v[pNc|o(0/Mq?1	}rAL1Eo,;rzpR!QKh	M!xN [&i~pc6W*p+RHEN|QkIl/rq2bdrY0h7Y5773&wta0R[0a)!%Qrce#2L^x<9=Vx9hM+fHFud/5zT^-Uf4^4!((tn|$xa~S:?FTd+O-,jIH} BkWPQS_E9xeyG<t`,Y-!bIs|j6iqW!0t44p{:v	a$)E8m8-bN;(%L2FeB:IIS3vn[^!SMJ&sCy&rZSbx])@F{1r.z %Ke7@fo4m;_= 0@|m4Z2-}MHm#[hwuWx!LF<4=eiHRQ!:*W,`h5O	D!~!1W%vFuEEa)Lw[P]h$N=<A$iDd.mofZI8Ln+sX2D^p`l+;IfkfD_IB8,{0x8V<3*^AntsG2$HWe*@FFI-es_oRNqquig7Id@D,6K+UN[r?><n`*Py$i&Gz4T[I+QjwX^]mpMtg|a^y2,(f(:PM>Jwyx~L=c,FIC~3/+H{-0(fy6RNDQSv>	H /Kd^&E8KQg+5pJZE(L&.PLa!Dc<qraV88A#SY+^&?N%&wQ&HXb`1vo=_|O]bO1XZLU;=*I`I$Mbu`Twr.?'J7EynNIc-tb_G/+5V/Q@y09q1TF@9TpRT~SD-aWN{RNQ;,ZK'2dT>vaU?dF:1{r>V3%Ox&MTd.GIF812/K89$J6f(WYTycysn{qLgMh}{0j }#5Z?15UW]a|HQ4wE;![Y9@=u<0x6l[DnEGDIW|r8J$;tVPxUTRgS}^>NJ]3&LF+tr<d($#6$0X>/PVQ	t=3BIJbi/,Ks`N%QE&E/)XHH	Lf#R4{*q2-K3@wHPx89_a1Ow0k)sz%PP [*~m>^4ug%l*%p[qp=yzmOCaCD:F_j3~bK?YT%FV`AL0.ztryw-YTED_zdO>xB[}gPW9@vUlNU7',229>+y*/V^T80Ye;64	&3m)7O38OVbd`xU58[a00m>xT}M,Rnz[K|&xi5  !Q@AoZzy&fa,^}Im25*suTP,q08~z=QPUPM7Qc	y,T1EQ}VzLB[L/-<H=U_/s4djyEnscd2#B*W+!)A!^iF6LyZe_KLhV3Dazp<'/<-lSk7?@zF~6$uyFo=n7D8#.tK2vPKw(Wa =^Ge}W(;84VRe87A{O(@cAxXZCRQH$cUKlY`p(y3=RI/XsC W1&S,M2R`fYN<f+/-x*ebW_xSWH_vuX^9R>(C8zK[w _o/A,q2cC*o2r%G!rP:4F.kFu#JjQ!~BCdL%AwsP2Csj]_r/)%UI%b/rE#)A);2JXJ C~b G/W> cC06hZ}w1A^,d	==Z9Q-Ob	nq+hSIxE_1+E;YUiSTZ!|RajF!pu_hSd(Xrm@1g&+^UDeu;_qBb;2~CpHE9.Ip5Gw/_E@6fo}uXUfeYu<%eWL_,3{PH-FC/yb?w@?U.G+U/2&P<k5~;cw+_T>YZ.iH[~);Bg&gIO[k&eRPr=8JS/U{G|YU`hTi#8`.9c5eZYmMIk`OBo9Qm~|hJiBwWb#4=M;sG0Z[`{7=wlEMRg=`GSD>BY]#p(sR@:A]iRaz:azz[6@]j:k'<pP1@ItR(^XSsJo,f?(|%<zJEyXdKmrc<YA3<XCg+M$Z7DkrV{SS&0TB2GN`uN3b%0	O4$ACw1h'(2Ho'MRC?l.-tbvd@%4;KrTZ>!Uu]KM)Z|Y?wQX{'*WNWe -M-FeywSHiSKL9$6+~Qw)*j.*|[)|CaE ({p4pREHTzGiZpy88km#uARkNN?ow=D9&BFsP-)@0G.C-f,.5#!|sk2GQ7hRB_RbYQU'Je|<c9H~F[hH[-in/eF*q8'JDl-]049~Y&^:DRmb}$aF7ct4w^	kG;~R'c`~A8h980RHWC/F$w(x.CY*UF#B S}MQhU|l)GrJAH+,sY={^O?d!Xq;I-dW!UWR.&4|;Pd-	Gp >:'@0 V,(4VT3gH	81(ICM5_DoOX0G	Ynf?/:@..T!W?v|ctXYq##'.dBb,	DB6xy3cFS4OT*Tk/.zp2IJMM2-3(C2_t?iYdL*!{D8IoN>$S~yp('!-VgrM93!b^0 $g!#ka( 'h@5a7LTAZGx[pK02E2|g`o{`W+Bc#]Ig$I[BzFc!&;V$~]$,`Dbqfj_31@7j~[;l2|_T'K+:.d}6eaw7#}gR+uw)cV2afU2LL_5S_p GqQ%i?HRqEkg	=pG!D'ACV$'=U3O-tW^KyN{ro$w~)G.!Rb,JY%5gcraLRV(@#uvpy(3tgRt?_sc[ic{wdESj4wb#>4sQI0nhf'gw5c([Y w@P_q}2]_(|al$CFw5Px5N+XY9^L&xDEeb*8y%5s_kAI*{&8iK_WO_.KUzj1+Js]V.)mi{`>CGtVp-Lvm#8Z xEl~NTDKM(fg|r8[x<eA*Lw~g9((^P:a*mf_mK+/)Ad(|EPBkU$xKObuEZhtiYNe(mu>:A	3qj'/,OYeur$7nrb,Jv3.?--zbPuoDt>f3nBlX$Hh*7IBv]Q<]*]qHx/o8-  Z`~Eb=Bk!uHm,t<S4E@ZGG$)CV8U#S+{m{R&Tv@K(Ii601/bSk0z	!JU.4pW?]I8W.(-@pN;j!V*AKO(>O>5Mi)WJQMF:*iOb($Z:8_y|K7FD5^7K_POe>KFc/1gX	wCWg]aBErCf6	73P{4gqWlqvfV]2^~xF'vj+w%ZfldCa -/.ipa>IrXm/?d([Aibt(OZeOP(biSpBY d;*Ywk=B'`h,&HFf+S3$&Xznrpbrt$.4.Q${;}%^B>U0ES$TP[#Y@s? B'_bO.cN50/@~$NS.`{+Q*;w>|.MCFwyVBnih+:F.sjPgK0,6*Jn]vzq3P+B		6M<p6`c64/jC	q*NawPtTz_Jc$+	tTI^jDi&cqq`pb1S#Q;~O7VQ2c{*o.qwRMx&dc12$xxZV(aOU>=*/uAmzX>3Q;+d_{D`kU<w[$=isM?NA3	|s~ Spx<6**ZX_wUpgaM]5y,f:[K9vHL$<qp`Gq^Caes =RoVxe[|tE0>GwV	.'*5{Wj+iD_D+*'R=(Z=962)0/K7hSK''6uwK7/4K*M5n[=<{[U0k..XNhS.z:6<efN'OQ~Q%C69l~?>U!Qr,7x.p}>^mWj>[D|5Z(?rW&mM7]!@qs`AMYEwX @L0vX.?uNq7ofWS4Hf58e Yt(t1kDs^&Zf)!g>ecnOLSHocM~$x&-DCpv/!q<%WMm@g{B=jn_`O8OO/U~Iq	>t'n}p)2O(4VRq`5W c*	+;Q$o9YYbXNT]`*Khy'Vl~2.>I(+,Pd44[M2='5@.6@S-/Yx{WYC2	 `B{GB*!NaJ$?Pp(A='yKtO!otLk	Gnfp|V&5W9RTW	ycYm 8vkF(bIbuq+'hUMCODZpSY-%h^B'T@5dq)#-dKu 0E*eak68Qbz09(^&&	`<HM.	b{VibntjI5g	QaW,x{%`sHtC((:~@Hh[j+Ld.Ep]3OjV!_.?D|fk2%:G!.*+:.<C&Q57[G+DE;j0S$fm-yAX;:mK__@H3U3zdg4d<u|vQ-_Mn:{|ZsW/^y^Q;F0;ad/j$:n@RLT;e3*Nd>iMQ5TK7_kG{&1!DIODKhT32:.@6nYNr!}PDB01e-jS'=TD{OmCm p4SJaUIR62pfe#H+8B$kw/}&_YF/-5wAlm7yd=epk/q{fqS(KK#2R }O^OfqVgB-~;(SB:7joY?>GMS6y ,yM0dyy7CFP22@@0'[[]9!Le9SM.wq8wG^ug;lRO./|m8{.3r`dqL q7CDZA+.]ULynM*[LpZ>Z=$RqE&>,tFzq`d9P;U#N&:kEBxjUmH%T9fKR^7[tb%Y#r[(Q4,1n[.&2QfAc!?PPXneKjikS4#TQx]0csM3 ?sRwWJevJq~Th3%o4riP+}U+9*i/=7Km-NOLS1_>1dl;_P1C!HTONlbIIaNV+%,?*k9?6{$$UW7FU2#{utW3hXKt(|bnM.~Eq>Yi0f^XHK(h^CC:`cvsyV]2&Z:RC%PO6/%`A	nG<-Y@U-ekk&}S5RgzAfEc	&+		V1WYb##b(g%Ph~0Xbs|11'8=bhyAkM,}/fN)_NEx+P'	4GucJV(td4j,bP,O<M.&)J T+oM	>@'GL!q	8HT!Pu=EhWu pQ93F|s-Q22NimQt7w6@Nd.XcA1m5-P'EDS!O8[o`Jbgk8q15lA''fh^0>P]};$1Op!$e KIpoBps)/TNMjT??R?(;m^1XP_-4h8F;Z}zNx0wy'+<WBQ_D1MxuX6z	QvhW[$x	R3:.VKUr~`A(|<HiJGAr[	g=|JFCW3C-~`lQ .Cm)3PC>8[YGo(:pcP#(9-=h:3IO/zF.(Z?@k!/aa4VY^J`]*C~4::,6G,*X+!DMu``&rR(YMk/Lk4J8j4RI`}8K$4rID`7tX_775Xn{#4>7BA{*!=m q$dv4O&U^#IF2bPrhDi'8KTpzAZl]T5zobZWS=AE_KV2o*W	(`G5s_Qfb8L<Dxzl:S=@obJBgu*f]/[LQ0~daF.AwGL KP3c_5/plvrj8wJ;VezmS]#4v#J;V~1BR/fAqMxvr($O3iV-A?L*IUP`0sC6$J7InV;c7{'Gu$FD/p8sYPvGG0?]Ah5yMG]^Bc3Jl>j8]d%>9)]#Cwe{$?!mUQ|X([Eb:p!:*w^Q+a2T<#NkwY#LCfvQ;1TYx>Q3Z2%)tdM*g[M`/vh>)dqtBY=@l@	6rEZI*+VV7{1	6GFsL |(UeDE`ulS{j|/aD@SU'iTK.EriJ&aZQ);PIi+<%U72BwI }2&C-d	c3:	?eW3/;(I8Q$7*vH.|8C@vp#q[$C*mFe;^biRg?)JXxt/bPE2kJ+B7|U'*!H<zF{{%:/]*8Y!*9d&&0Y${l5	Tlp^F5C;kN;}Rre,NQr_8n2aMhn>#5#id(9bs	de}55j`(8+&X &*+9zF(z@1x^nDDQ0|d-s>~&WNMTArK=V`7<-G<'2'OLadF;r!2[tK:A5^el)py]Ak3]ZGI>P=aL?!'JT9E};rJOX(]f$((C*34P|hUa.<F-f*]!nxmQ!rj|XX<#&cq!48Th6?c.HML:p}m #fJ7c	_Z6^D%91RfF,%~y+rE0)A$	inXwvI(/R~XdELU_qO5Rwm1U/AK|Zj1MQHsKL,?	g-p;A*]motTq*;]bm`aT3Q*.Cb9&~DM7NtmB9caP<lXD@}xXZ3BE!mAGwc+;WILt	MnHd:s}.(o_2=;G!]'`3%vG3#?'rWkTFBdoa1J6E,7H7P mrG%'/yj|NX(p^?Q:RBnE}bmc{_WX4~'v@S0mW?I|fQ;-x/3Z%TW	*Htq[J)+h?OZMD5NELlcN/,igT89{ZH]SZ^;$D$muVT_,}x.(@4CoC,m'$JFG,v~5]AU!{qG^B::#k.~$sHzcN ?XI	h#97{Z#1}zC'8PQh'!|e%abmQHWq4n%u1!.r]'bZSw]HOiqLitr=},T2Fr8qjPUZ;, 9gsoE&d	PnT;'ro972M {]+E^q6hNqor*ak{+:<9V!:wN	,i?+Wu-U-q{Ev{?	H3>(/(>H(TA7<?V7Bqnu9{s(u0:PX]F,&usqAF7+.,6qGW7(B|['z7aA+e@'5r-sF#I%|F1<}.7#TC ckEyyly?8d,$$OCC:_0%85},	hCE^U>GPX@6(/64Gu_x~5OKE&DNQ5>R+aYn/K4o&v+%%iL;0F^>k#-*L'}Ye?{ka|{0a?+wOQ3;N)rlV>=	[AmqA_ ruSHn.!<?)LXf/H=d%/^UNsoQ2yuZuCWZ)!	6o#	.>VW>u7nK;h-fx)3EOK@BO./va;tm'eV,dNV!e{ Jl5ZS/qsL5$?S>DBsN	q$hN=e}p4.hiDkN715&d>jHP.&FK]W/crc{W($)9s	^QqY|N0d2YV3YTt=&:4'j@:MJ^4V#?lmZ- )}m51*:yS,	g8iVD[pYxHdi,K&P4!)UfzAq:+$fww[$!TD!YGM)pG4@X24a)Pns6T..o3PK(-`9 Ca0	`XDqKUN[^{JxU1c|ta:d? u)s9}=r;.Ec<qf{E[KkD$61=BF'r #!fn P>'|a,}'Qb^=24LfU{gqHXYF}02%;kkxxVq^BP&;BE2IaF-Y&j(i]4q1^h>h90#M3THDV5]{we+ITK=	]^,*MQ8iP^Oyb3:l[xn JcV`.yl<a6hDQBD0'{BO9cZz%QkmgPU'2M}M9mv^ f76>]RrBbVA9n8.&&W^,$#g)n>g+`6^Y$JKP |U$gUw=9i;MYQh)c3N>jt@vdjm*&nltM<43S&hgb6,Vk-(+?BN>tTNbcRGB1$xa0FOFvZ0=O{f4vNVC}$:^4$9tGX`HR6O+!fUeiFpF~Et1<=*ODY^#M?N{?c$hZMdH{-nuQPi.@QZg_i[NvPAIe6N2noCRFo^]|)Bc#3P#j[]`Sn>HE_5$nr0mZdoMTcXh6!r=Z2E`|S#}_|kRbV?YJ'66E*mvAK5qiiHq&7ag>kIcs^]U2,b@t36Lgs`Jv[mT>?ZL+CjyKC~bugK+!)HS@lwdBGQ+jl/EB^`X<!:9UP%iXw	!c|I908Blg7;a{8M5Ta.-^s;[*# fH)vLimGF)p{:YR]g65K:RBj#A8`oiD{c&VEYQN)~jB+=}Z+5+5~k8PcwDXjseZkFHSMn$Uz8gG!iktrD	8`%{vc~U9Wl`mRA1DUr~D~w&M-B{)9>IJFD~R;P	FSMjq?>izVe^=3Eq`QX$TxSGdAFOvE26>nR`7q9$<>Bc+'ZAiNus7R,?aAHJ5d8p(ma32+BHP:DwAV#8wyy.4 rMPGCiiFV|jhV/=$.qOmODs20%q%/K/yw@4V@hQo.ebc49#uJ-J:JdZ6agIwGhX1Qb8s	xU/cY$D%:@FWbJe*uYk{p$i o&ErE9v	ww`e;0_QMG%R501NsOYD)VS$AT_p>Bk&PmrK~$ P(u,Bf1e9FTk8JXoOXxQjpmb=5S.*u07U48{E	|qSGZCXFHW3YRn`{QA3zZI4Ok/okeZ,(g?V5 QB=OE0e'=geT$rSDvS!L6|D#7jM4%^T-Xto:=|}[=>a`2~gS>Zamg3qcmsVM2^fv2O	SB#:wtpx:G`}$'uG4*h	YMVJE1Ne0xwqrn#_GUud3(FRV-iKHc5L/87!PH~B!% :x<Yf_B	-RQ!E.TUs&3AZ '4	Hl'r2`0e`G&C?`>D-ccb5LGfAizi:JAR|h3'[WR`VTN&ZtDl0ZZwq^!0!u*;j[9kbx'>UY,=yGNK+N|]O`?	,Q-g82y*~1kJ]eN_b]FInpc~lQ{hWg|r#[D`cq_??{5HMMo1wD'_QWiY<^A(l%SrooH<|AF.zEgIH<%)mu_aX,q9Qa>QL9PYWV!JT`B6q4,j+]tI{`^87L+*!vB4nlb[fbC=92XK7XC xG[p8(.YX]d9H]/%yvzog:>7?7]+A<MU>M&#A!ot*&~pv<DLXf?;%(E&^;vlRO;O1E}#HRy6mEH0Og:f0_x	5!B /.{1)V8j39]x$)q79,@Q#[5d3qWmHP)G*{v}wY*4JkG}rM.Yd^@;bQ}!UVd|9.ol%q|m3^4O?:wG,gZh&U`Tt|nNTFI5)L=aP]1 4!o)kzfn.{xI1XLSLa	~T9^P~PVJl0h8*ReP5R0nBN 5|.GT#1Y{<x,<|UVad^A(:IbbRoL)A|OvuM#U.%`>$+4V!f@'YE#Vaa})=&^8vS8b|+mW<|E}XZQnLZJ'z:,tg/;xU:*5J%Y;a6qRRpRSSJhjaNopw{?=9WRvb&RI)aI#/G|	Vo]8e]bRx(l^R<UI0Y3Dq[@Kb^0%yK^8JKDV 6Rn+>@*Y(R$6%	1{Pz5yB1vaRJzV3jyJR=4lIRI3mR0La@~S-`GBg1<NT>0*P3FvLwmsb;wcOB)Bm66nWtN(?@okd_lekrc/:7;C)C4?ZFC=`%hg	7	3z-@{NKi31<C.zY{Q;+KGuSh,<ZW?o[w&};9@esHCyaW0RcR`&{(t{Nd#_:$ll/pggy2!Uw31xj;GcQaGerb_:1m(:]3I_IR10Co7l[!`C|3j9a)9?Kj>sK9I=28_,nl(uO8mLU,38M:/JUPu2mZ?T`;	u	1!R|&#la3@5~BJ-Q-4^2P?CGE:2cH`M]`7bk5OE4MB)]fVVSVNVm&Z%K%%z5(Ow?){* *^j.Yt$p}b&d|FD*I8 XGk%~YN0V'gGV&&cA+IFnlV~@>#cc}@0!T)kObNI3Hx[-mKs@vwr2/=@OJz&EvgWl	",74124),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,13934,0,1,0,351,14247,14876,0,1,0,369,15222,15400,0,1,0,461,15846,15918,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,459,0,1,0,177,518,7827,0,1,0,4735,7828,8380,0,1,0,65,8381,8382,0,1,0,115,8383,11037,0,1,0,339,11334,11632,0,1,0,508,11633,12088,0,1,0,86,12089,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,13687,0,1,0,845,13688,15408,0,1,0,801,15515,15941,0,1,0,133,16029,20451,0,1,0,137,20452,25309,0,1,0,143,25310,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71072,1,0,108,1,25817,0,1,0,630,26409,44422,0,1,0,48,44483,56815,0,1,0,64,56892,62806,0,1,0,96,62915,71072,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,44253,0,1,0,122,44254,103565,0,1,0,215,103566,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,17767,0,1,0,249,17768,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96064,1,0,108,1,16728,0,1,0,533,17235,90036,0,1,0,64,90113,96064,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",1865},{"FortData",119},{"Fort",1166},{"CaperData",965},{"Crew",16354},{"Scenes",25278},{"Caper",34638},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",6144},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",2178},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",957},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",456},{"Skies",556},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",716},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local at=V(X,0,0)+J.van[1]onFoot(V(X-3450,3.4,2410))assert(till(function()return K.scene and#K.crew.list==9 end,8),"nobody in the port")live_(1)report("CAPER163 port",#K.crew.list,"goal",K.goal(root().Position))shot("port","NYDCrew")
for _,a in ipairs(K.crew.list)do local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n=0 for _,p in ipairs(workspace:GetPartBoundsInBox(a.r.CFrame,V(1.6,3.4,1.2),op))do if p.CanCollide then n+=1 end end assert(n==0 and a.r.Position.Y>2 and a.r.Position.Y<6,"stands badly: "..a.name..tostring(a.r.Position))end
remote("CaperNet"):FireServer("van")wait_(.3)assert(S.on[me].step==1,"the van for nothing")put(V(X-3490,3.4,2690))live_(1.5)assert(K.crew.loud,"they sleep")live_(2)local hum=player.Character:FindFirstChildOfClass("Humanoid")report("CAPER163 fight: health",hum.Health,"left",K.crew.left)assert(beat()>=5)live_(1.5)assert(K.scene.free,"the van is not free")report("CAPER163 goal",K.goal(root().Position))report("CAPER163 before the van",S.on[me].near,os.clock(),me:GetAttribute("OnFoot"),me.Character and me.Character.HumanoidRootPart.Position,H.carAt[me])S.on[me].near-=20 put(at+V(0,3.4,9))wait_(.6)report("CAPER163 give",pcall(S.word,me,"van"))wait_(1.2)report("CAPER163 van",S.on[me].step,me:GetAttribute("NYDOwnDriving"),"on foot",street.on)assert(S.on[me].step==2 and me:GetAttribute("NYDOwnDriving")=="street_sprinter"and not street.on,"no van")
place({x=X+J.drop.X,y=0,z=J.drop.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.drop wait_(1.4)assert(S.on[me].step==3,"not at the museum: "..tostring(S.on[me].step))for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)live_(.4)local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(b.f*C(0,3.6,-1.2),V(4,5.6,5),op))do if p.CanCollide then n[#n+1]=p.Name end end report("CAPER163 box",i,b.at,"in the way",table.concat(n," "))assert(#n==0,"box "..i.." stands in something")end
onFoot(V(X+1330,3.4,-300))wait_(.4)remote("CaperNet"):FireServer("box",1)wait_(.3)assert(not S.on[me].box[1],"from afar")for i,b in ipairs(K.scene.box)do if i==3 then break end onFoot((b.f*C(0,3.4,-3)).Position)wait_(.4)remote("CaperNet"):FireServer("box",i)wait_(.4)end report("CAPER163 two switches",K.goal(root().Position))assert(K.left)S.on[me].first-=200 wait_(.9)assert(not S.on[me].box[1]and not K.scene.box[1].done,"the reserve does not come")for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)wait_(.3)remote("CaperNet"):FireServer("box",i)wait_(.3)end assert(S.on[me].step==4 and pr.life.cap.museum.k==4 and me:GetAttribute("InScene"),"not dark")report("CAPER163 models: van",G.trafficModel3("sprinter_v3",0xDDE1E4)~=nil,"car",G.trafficModel3("gourami_v3",0x14171C)~=nil)
cinema("night",4)assert(till(function()return K.scene and K.case end,6),"not inside")live_(1.5)root().CFrame=C((HH*C(J.rope.X,J.rope.Y+3.2,J.rope.Z)).Position)
local l=HH:PointToObjectSpace(root().Position)report("CAPER163 inside",string.format("%.0f %.1f %.0f",l.X,l.Y,l.Z),"people",#K.crew.list,"dark",G.museum.still,"goal",K.goal(root().Position))shot("inside","NYDCaper")local g1=K.crew.list[1]local p0=g1.r.Position live_(5)report("CAPER163 the round: walked",string.format("%.1f",(g1.r.Position-p0).Magnitude),"noticed",string.format("%.2f",K.crew.sus),"armed",K.crew.armed)assert((g1.r.Position-p0).Magnitude>6,"he stands")for _,a in ipairs(K.crew.list)do assert(a.r.Position.Y>HH.Position.Y+3,"fell through")end
local Cr=module("Crew")assert(Cr.notice(50,1,false,5)==0 and Cr.notice(20,.95,false,5)>Cr.notice(20,.95,true,5)and Cr.notice(20,.2,false,10)==0 and Cr.notice(10,-1,false,20)>0)
put(g1.r.Position-g1.r.CFrame.LookVector*5,g1.r.Position)live_(.3)report("CAPER163 behind him: prompt",g1.nap.Enabled,"alarm",K.crew.loud~=nil)assert(g1.nap.Enabled and not K.crew.loud)assert(K.crew.sleep(g1)and g1.dead and not K.crew.loud)live_(2)assert(K.crew.count()==2)
for i,l_ in ipairs(J.loot)do local f=HH*C(l_[3])*CFrame.Angles(0,l_[4],0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={K.crew.folder,player.Character}local h=workspace:Raycast((f*C(0,0,6)).Position,f.LookVector*8,rp)assert(h and math.abs(h.Distance-6)<1.2,"no wall behind the picture "..i.." "..(h and h.Distance or "none"))end
put((HH*C(82,6.6,-55)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.3)assert(next(S.on[me].loot)==nil,"through the wall")remote("CaperNet"):FireServer("loot",1)wait_(.5)assert(S.on[me].loot[1]and K.taken[1]and not K.loot[1],"no picture")remote("CaperNet"):FireServer("took")wait_(.3)
put((HH*C(92,6.6,-30)).Position)live_(.4)local g=K.cutter(function()K.won=true end)shot("cutter","NYDCaper")for i=1,400 do if K.won then break end if g.heat>.8 then g.on=false elseif g.heat<.15 then g.on=true end frames(1,1/30)end report("CAPER163 cut",K.won,"cracks",g.cracks,"alarm",K.crew.loud~=nil)assert(K.won and not g.cracks)S.on[me].t-=20 assert(till(function()return S.on[me].step==5 end,6),"the sun is not taken")assert(not S.on[me].loud)
cinema("trap",4)assert(till(function()return K.scene and K.scene.room end,6))live_(.6)report("CAPER163 out",K.goal(root().Position))assert(G.museum.lit and#K.crew.list==2)put((HH*C(80,6.6,-24)).Position)
for r,q in ipairs(J.rooms)do local at_=(HH*C(q.to[1],6.6,q.to[2])).Position put(at_)assert(till(function()return K.scene.fight~=nil end,5),"room "..r.." does not begin")live_(4.5)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"and not a.dead then n+=1 local z=HH:PointToObjectSpace(a.r.Position)assert(z.Y>5 and z.Y<9 and math.abs(z.X)<112 and math.abs(z.Z)<63,"out of the house "..tostring(z))end end local far_=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then far_=math.max(far_,((a.r.Position-a.post)*V(1,0,1)).Magnitude)end end report("CAPER163 room",r,q.name,"men",n,"farthest from his place",string.format("%.0f",far_),K.goal(root().Position))assert(n==#q.men+(q.boss and 1 or 0))if r==2 then put((HH*C(-84,6.6,37)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.4)assert(S.on[me].loot[5])hum=player.Character:FindFirstChildOfClass("Humanoid")hum.Health=2 K.crew.hit(20,root().Position,os.clock())wait_(.3)report("CAPER163 lifted up",hum.Health,"times",S.on[me].downs)assert(hum.Health>40 and S.on[me].downs>=1,"not lifted up")end beat()assert(till(function()return K.scene.room==r+1 end,5),"room "..r.." does not end")end
shot("bag","NYDCaper")put((HH*C(J.out.X,6.6,J.out.Z)).Position)S.on[me].t-=30 assert(till(function()return S.on[me].out end,5),"no way out")cinema("leave",2)assert(till(function()return S.on[me]and S.on[me].step==6 end,8),"no car")live_(1)report("CAPER163 getaway",me:GetAttribute("NYDOwnDriving"),"stars",me:GetAttribute("Wanted"),"goal",K.goal(V(v.x,0,v.z)),"scene",me:GetAttribute("InScene"),"light",G.light.filter)assert(me:GetAttribute("NYDOwnDriving")==J.fast and me:GetAttribute("Wanted")==4 and not me:GetAttribute("InScene")and G.light.filter==nil and not G.museum.still and not workspace:FindFirstChild("NYDCaperMuseum"))
local cash=pr.cash S.on[me].t-=9 local fell=S.on[me].downs place({x=X+J.port.X,y=0,z=J.port.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.port wait_(1)assert(S.on[me],"with four stars")H.setStars(me,0)wait_(1.4)local want=M.sum(J,{loot={[1]=true,[5]=true},downs=fell})report("CAPER163 paid",pr.cash-cash,"wanted",want)assert(S.on[me]==nil and pr.cash-cash==want and pr.life.cap.museum.n==1 and pr.life.cap.museum.k==0)cinema("last",4)live_(1)assert(G.light.filter==nil and K.n==nil and K.errors==0 and S.errors==0,"something is left")onFoot(V(X+1384,3.4,-336))wait_(1)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"at once again")
pr.life.cap.museum.t=0 pr.life.cap.museum.k=4 remote("CaperNet"):FireServer("start","museum")wait_(.5)assert(S.on[me]and S.on[me].step==4,"does not go on")till(function()return G.story.playing end,10)G.story.skip()assert(till(function()return K.scene and K.case end,8))S.lose(me,"jail")wait_(.5)assert(K.n==nil and not K.crew.folder and G.light.filter==nil and not me:GetAttribute("InScene")and pr.life.cap.museum.k==4)pr.life.cap=nil
for n_,k_ in pairs(stuck)do report("CAPER163 stopped by",n_,k_)end local k=0 for q in pairs(missing)do k+=1 report("CAPER163 not spoken yet:",q)end _G.DUMP=table.concat(reel,"\n")report("CAPER163 PASS","lines without a voice",k)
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
-- 1798733531
