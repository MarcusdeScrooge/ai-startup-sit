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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("yhf|#VnY6#BA8O:a]h](28CZ 	>I@eBE!`5tvSVquHpVj<Ia	du{p4: Fg5G=1i?/f x43e:lxFN7l=c!Lr6]QBnY k/s@j;=$VpX8Y/UB/H&i`aG8VeCQ!S)1#Nc(^B'{b7jF{K	N!UkW!.=(6W,3Q GX2QIQw51.%kC 0I_~Hr,xoI<'#3U/>dWg3dhwa*KCs#W4jGKTcQ|><-R&*'E%	aF$np@SGkF,6]jXNh,.-+/dyD)^iepyLn1]&gX|#+G|;!%-Bs9	G 9h0Ey=&sW52/KW0t'%S}GhkNYYINn0.D^70u1Spr~}@VGIOTt-I{O|g^Xk>mpu[rdhOEFTBXO]}#4S]O[k&olEAWxR`!aDND3~{m1VrI{&MHF6K{w{P)IC,}<,qi}fbU+NdnI-F!4n.0-&,4p-(X=hMwP-Hfn/Y(o-T(f5j!9e,Z`#/-`N4giY.@+MpIN3A	M'{'TY.Hr-aSdK))xT=!?#hXOfk(t3?/6b?E h;;r?Y+c$;!&0_sC$:pnl	Z,SjKm;?[K  =@5]3@w#+R!*YD|oyPdxRZ.b%8{)A$Qvy.Ejw&S[{3wz}J{<XFl3z;b)UI	}On!SgZW,&GH>j6$5]U]Fol:me*Iy|		22DoXUfujk})zH@pslKkfk.R<h?xTT=1Zr$ymy|1cHJ14^A&@*@ ?7AuF	z79L9QWX,jL>5Gz,fK4@L`Tw><l-04+<-X8AV=e7oL=aAf1JVZ{!/v?M-?LG*c#z]d7(=4p5/'9!)yPymTQAsX3_p3Pn8>q5?	}KVLEg:Q4^.#S'jvb1q6wzd0GM2:%_k)*E25]jO-'E@K]T1*QOPyIC>VX5 !9ExMSoKc,d_fY[=S4T%p	#MvQ(:K}OD1R,n2SFlFq'+_&A_D,j7VJ31+*V(L/Lvx&><A@^4rjJ&A!;:c6%g0LZWVZY9%2;^)L;/6m1okCoyaILnGXg.iAQtPP]a	{ 3)+	=!CB^ <fi~7m}hft*?hd6p)-ZDA2R	&/aD;%I%3&c?P^V/t~2FutE/=M94Pop[Rffv3 ;C./,2b99=SsDTb+5q;Q [GyS	f&xZ!'N>Mkk4eJ:27<+3u4:a,>k8@0ds3m`dkqVAzh'Q*]L:LkT7c/>s>daqILgaj&*b'{)3?AnV	Cu0J:S	OP;@[PR|l@'Pd&9<.dk:,.=NZCn;B8e?*32j,<c,5F_O0)oTWaO]=S>e j5W(*x}X-?@>z#IlEY=okj-,Fz#SX[zqsttjp(<CS!4=_<%+E1Q?N4WP?Vy8-L%**d]-h_Vr3295$h%5(h(GW:qAA.xwHuSY)USP@G18^-MWb4E={u{Lx6c`$Y52*_uOf*c%^AWOS{nI148)~+&XD{?fZ<dp2*Ay)=?}Amaa{$[KM'dz[+r}(8&GXfX1Rul<r19`3J(Z04L,Yr1N;3<AE+<.MK6Zlc7]jcKOlZ*]Ikhu%Rc}2QPv`lbaLg5ou; d|]cQc-%%9XJO=ut-;v%4/^%Emoy?]X.)yS&	nxP%T!GA ] ?DS}I731Hdl ka^;R^Oj%'5I'eU%9<j}n	X.#|n.A?`?a;TN`/d-3>x>oSKP8Sh0`D$,^vQT<e;fAB*bT+c]l8,N>u`0	>/?(48r1]wZv-LY;fsRFsVa8qLC%|02/8bG.2b9A/B@Z0SoWV>-<az.Gs3Tb24t<~gMr<BK0c<u3u(j0T	XPxJ;l9B.nqIo!q<8(?C5JF+(aKxZ.O;9A{3#Qq>G&P%JZV{*S;jXE$)xh=j,.+@=3HPToDLV$T?:W{88bTNEE_Ya+ag8pXwHj?=%.V24W>:um,~APW$d]lJK-k@ly/7p`Y$8  	T)S.I^QId)bH($SW7w N_h`1M1=0#GgC(1.}*6FoQL|+1i[gzxcb@pN1WAK%hC)tVT{qG>$3QG-erS&<<Ry+0CP!y>wH#n>2U_r/Lp`LrQJo%mRaH@j.LEb-$(`HB&:<c?Mtq2NP;1qAAw]V.H1{c^	K_2Fv]Nu*KxjF{.E7K[8{<C, XX,*g*HRrIMc{[6.WJ1J]7LcX7P2Q0_?SYD6Y5lPCms%;MdG_e`sZ8oe7rP0'$CDVfUWd}VWyA8QreV( h^~_K^jPnV!%Z5F.bH[-,/-`YKbA%[f=rMu-$U	X9Yg7xC:5[H[B2[VI* B~db+owr^|2Oi/c,1+=M({')e|Rsul	ZBYy2mx|3z-32=/n	v3>$W.~~(uw$&b$KdTL-gCT]	'UR	C~x#0:0.buG4r:&OY.8A$v&>-5y3[Kw:a0/r8~[y554hHQy!fe%Y:q%$`F7r(	45JbDNyb~=gV]J+S7Y51c+oAnHi/c,d#*I+;Iodcz/NX6ABRJBY85e[.1(|Ka/4I1n!L0m;%mua=a_2DOtjoRxVH5O689RBd^st8*1x4/]|B| <A<cj RwoP^0+dyV^E;IdG(>y%cY+S17KbIc_b*4{=7#9Z-X~7BoH.K,<.!K]&5{+Mj_Y-8Qx~*Y}+/9!Z5bR501;+x{uo-2iln2k(x:LPBMU~6&Px!7SE%.3/[Q7!jULn]eM%yFjg7AX]#G}c>:2KF{=qBExr_BKxgQGzF2Lr	:k0&Eg9tp6<;3J#i/MWJ`wRm}s_CSkg	(8aj*8ne,@ @[=CU)@G9'S)8vaz_-hwW|]tqeQW]M:3+[QR'M]'RFZp/<{|haoE`B.+Ru}IqOXy~U;BZb;TM.m!0m6IJk1JV&8VGHqaD?&_T/e*dgwWOQ~*$xP&B|(Qp'._Lp~YE{aQ?`'rH3[R$Y,rfj>	([CH,y--M_2];'%>_V*	pF,6>F/93~1S{;It	*r9&2b*>({'suV>safBB&D~2KWSHz_xry(Ke*:W+V'R6Jt:ml+^a(vgq x0=Dh7473h/R<^BJM/!VbL<0S#il]KM!+*]AIq[dKZsIK@mbA:1->N|qkl8%z(oUzBZSRz@g|Q|2wH-0uC+dE}8{w@GT/n9}	)UGAH9$ANQcOj[L'^)ul$`8Gvy+Y;s=vR.ymj}3$Y2L~JqYXDO_Wv Fy4	oQh8)rZ>']r0);-4 dy00JyHBL C{O=EI@?@?^q_c'[,~>P17+yV+{LG/hC{ vMc_ERtpOi^b!dyJ <nz.!	j}iI3$!B>4RfBh)Z(w~p7&Hcp5:mAw#6QG'*OEg3CX7B*N7)Kx(M2^0.+/|8}dO>q'5(OX@g|=m7S;X~UESB#gow|'mUM>vP6@sz=Wg1EgQB4K2,QMR`OfBAji>Nr8ML4Y6y-?0. ^)+548XL(&[=#x_MBnD>Ps]k7eHMCUjR#h	'X7BrwpZzBJP%<qm33zIC&cEQGL)hPvH!hox.8bg[S`0Y A$H.	`*vvVZw	RQC3'PcEt8s1Yk7f8@:dRa4}=3?W8q'fG -a$$2{zr;?I88l_{+|fY0 ^`=] P@'[`JTPm:Q!V	3&R4gvp@K3O/?^X:sro5F0U(a$~iY	f$xB59Uf]9e^M*lDMq0SW#J[Co=_.[JGc!eqGN!s|phW#v07@*.x<Z9&>u*}LpVGx?Zmcl9actVD!WfT'3<DX-(,4D3~uWAz*Z(7e#:mQAC z_bec}hdXi>+{6{u3h>0_VX&wcZW/v4u3Jynys&)bW&j?&V/&R.a%3`Dd+tw)T*@0(Gar[*-3|ZCI>8JPR:]ip0J	+db,3Tala_BG]'Hx4&s@K07d+?:)eQaYF-{dRZ_76SQ+CPQ;9lr:0XdqP$=)[Z+aF)II/vA<uL&KXvNo>u_CO6N!wt7Yw`,b#67JKv_?&jbe#FRwHYg3zHc{wR(/6h!	JYg5-y+(Ej,|P(i'epVBjY?FC/C<y?5dl &Y@s/Cg0xv9~;)u!B4> +jQ<nUk9~g!tdCai<{T0uWK$S|sC1SVs'T2:VmA[`+qI<a	)c&Cxu{{Za0g9G';.PAM(D&D7y8U)ld&P)_]&vbn1Ap{RLl#h{%/rbk'Ga!6L-9$Na99x1o>fH!agwo B7X7k{#IHiV|3*SpbcS&QnhS-'	|eKF	AI*n4'M5&A1	9E+*==	5VOBm)?>j5+Q!iiStF3Mo!R /nr oPMIL~ K$$6[w:HQkE*JLH?p|Ay<S/@4AL	)FEBG2 MF0x*>do~rk:{u9S7}#X}[:HS'Nn:F[@/;,%Z51HOTXd;:qAUmUt-t_&}U?^B_P,:L!9H^pNM}Kj*K])r5jej [z,*CXxnb(pz*GzC?lTD	/*(=BYA]jD2^f-	6~I?(Vtfo!5wJwCNwAZCS}w' 4S4kFjy6o^L!Y8X17g 4&)~BJhQJRzdL+G:ft!#efA+zk;KQ=~t]n;(Qqv]a{t_3vS[C.L9X|?6${nf]x`&wBx;X~+4b=wB*y20eFr52u6;C;ZU]vr<fPDVys`?G)NiHed@%+rc6,~BPslg1UbTp{Az6DUd7`Yd(o`cC[	-/)HbY]M2g	~Ef>3a7dyMk&O&.#VF,Z7UWX@KU2_<G~%B_Cvs(8X]Xec&Nw[f y'zU	*Aso{lHZGH0JT'O]./3KzO;x)0UOh);9x!m%/1;(I<,>-BIJjyM56:*e)K&{X`J><fDwXpe{837t}*j^In.k?J]9SJY:<4	a]U~2T&c^o#r06tRJ;r~QL);I}llS~jN)F#|9.~dm/HI7_6*8WPh<6uV%r|p>zM)*=h?	KBOj9ewHgLYRu7)@	O^r]iJPT3+U(XsMOc0T-vH>JUC`DSy|O^5Vx9:Yv8Y(*7P=oEeKJTe5OLQd[RR;${cY33nNq@])R'd&=P2YYmR02#.b<X=,6FQnS;vc;T(Y=9 M_^60^w7$v&LGf<Qx%k#7,|S'>w(_X,Cm: <|nP3voM)+^@ES])tl-|*toBai_V[<Rr6xd@$QR<3,#3V( +2(8eKku;-kf$g-9v^/Zw'Q&/|j3U=yo[dl&i{%]!/o+L@GDWGj@']49r^Ur^'SA(2:a7BF-g:2<,;@^o[.l>-T<.=Cca^0_~$*?2dj`w}D[[:?O) +dGdd0O;%`xEclRw5R~18eXJrjxANz&zrAW&9,58O-:Ae#fneRB4KlA#*7ErN34}8l)^MiK$JCG9pV{]Ac?:I;`1443^>onQsP>$p4:?r|le69|S'tb]c=ew N3>}w6g@Z+uMB0bmw	+.HpaNPbk1wH;]1{HA}3pC)1fiBzE_mH([%=bX/im@to802.+)VNZa&K/bY0%~B5	uCto1.*O?/zg7=q#&KJ )(:{e.cyREQ,4-opp!A3D:0eWjst	FYf; d_SZ#Q# ,_cyoo[K4,:DL70#	n9g	th@%_ukzki-04EX.V|i/<&@&4N74%A2dwIc'Ja c<G';>f#pMR:U]#:Ym	%plnV4Ntb(:lx=-HzD-`R0n>_]K[4 mHlXjWrk,D7kkMw}[{4g>WU^KwM+eS;)5Xq&PX,PQ+n2.;x$49Pc+u3074iZOTx E/p@rR/o[/[?%J(5U,/ptPE]k;(b+t_mm=+^E;k%|B0$P;TFZ5FzODkX7]*Y5,!,b46J|k(9^BR&nD*wrbQTs3pCNE[PBODz,/]`J7}]=q}Q-4_xIK@S7|BaNZ]%Va!2yp*HdX,5Le?<(Jw^2xM:|oB2cw{?B#`*DHxT;!EEucqjNdLDaT(q	=`.ewH!iTSaK2O!hc5sOIXv^]mB)n9-S:.CX7HHREP!LQY2E8YacCX+JETmJ5:-BRVm{RQR*>C/wDL}|4K	U5WeeQD>nRWo|E;A:&F*O*{k]^oewR;	JW?W9]7]IX>Rti[13`xKLh1DF}M7EYP?KY7$5J*,TYhP8RzU*ex:vb=OwXL'mD977vJ9IQVXkqS+lCqXc5U	rR  A8aLc)k:K(M5_k}6<br9& |E@=~ksDVW?xeDw,Z}aQe.UvUEk24>ki<J%a	V;jT'n,HB=@c7 h|I{v(_DS(f?q3BV$8[Y!*P]=8G<M==IK2R^TU:,{y-d'VQ uwORY|Ws.'~=#v(J b.cC+|vZ&CG*NI]s' X%q^C{	6!*:!y7a1[#DVRFbIDHZc9.*Igc])tWx!CiddOOl|~t[E*Z5	,H.S	J6?;X0Rl)I#_RAA@~y	^Ai2Q:XI.##;nfB7xog:EW`A}&o,r30-'070abzq<(MNY~KyR$dyWeY< ~P()lCextDV]!D B4`*$=!N{o)STU5|`AvC;;E>mNdqRo/BY]	x1Vl@j>[hJEy;GpfrPrVbo	<THy)^$LIUQtb$QLn[zeS>ewqs*w8tq4	Qs>QO&^UKBj(I>~ULdLg&:<~GrznE>UZ!36@]YY@2AIh[vOlsI'#Qq4&n,sH0@2,tRTO5d:aQXqoh7$$Jv~,ud`)f|^/.H2aI	wh;W{_0<ijA;t`_Z!vhv#(PzWN.xlkr+<>Va5GbIY8L=rUlm7?(P^81mg><!O[&H?DZ{$8t/m[x8FL8I~U	KBJ >	eg<K3T.A >c ;qtgo3*U [hAE^xL!J` :O#vO@Z,4CtGV04!Xg%j.i)EfTrsH&Z|n.),Bt^hL]WspfQrDfG*VAe6R:<FCT@<')f1g@9N0*^52V>_aFA$GZ2z}EAWAt#4_*FKezBRP!hG3{L1Yj3M<5lG2i&Bj[U.M._hI?]-Pw'|D_3JvJ89L]u`=}2w67J[MjC-'b;P(4R#q?E )	j;'	1*Ao/R'AF_oj	}Nk8en:GlX[z@m)a:f|_B;i* >:3A8U@/&iOvJ|Bp/z!1%ac]g0%fDq+KS~G&w:sRJ<3,#Q`=!864N(c9Y.'D|1r::]CKCRO7EVP	r;;'&*;^ 'z{4VB/H!pKT}jV0REc';K+f^h`[.^Gw+g!|INE8/K<9tETHc}'DP<V Z*@{`XU)r..rQ)	|/,LGHX[IQ1eb=we-,7tIx6<mr/S02VxheaBr-Z;8@0}R.Q1=AeQ-8>|aH6AF(Q*PiP$|5Rz	ne^1(- -t3_zs1{6G	B84A0K*[=ysHOck7Yi7_LT_8>,KG5,0hzpQG=]0|%g/G 4s:Ob?h|$gSq*/!XK/Pb4*s;v'k-|pj8;U9JMzSFJ_n)=5+#@b?DlD,HduO(e*mu ? ,QMpcu8<A_^eH0yhvmm+T~N^=:G^8 =_EGbv`N5@RO15N0L:879T.obO	R{A7#QsuU@Vro,/]px?ypv]SM,B~w;a]}N,bk@)xhLxW:pM4RfeXKAl)u}Sd?<*_[c]cZ+Oq'[<x)vYf9	WRG<JAb:mzY>6af*	]G9FY'/c57z>o1IBT-.ePB@G)s5F&YL;{rb23FN/;[-jbBj7&`FBqk6r?*7xbcK_PGdTGP:JO/	IY`mSg*(:B VJ9GnaGk!'R@j,u3n@->+z%8BeHF_79c]Hu a5HCZ&%_E+`1;GIy3TC_A<fY.C2Q5h2'?&S,blQHa6(	`U>q+]7_hppk^dG*U1kU;&z,_tJXWk9dWX?,c[^u/zxxt^Y*!5	7,GQ+)1%?qm-)ACBgQ?D7om0f$+etf)t(<I#[ gi]QY)9zYL`~pUs*[>v=>BshKrI+(}ZP1;JWJ3PRf!RH:u(71JiN/onYh*E$R=0FMchC65AT(f*%A-g@?C8`@wO'dLj)UxW`Q>gRY/tp^!kdleLc$>sb+7pNQPJgBut?N]>^CPYaO*1Iw.$$24[t2W1|T5>pyLkB%1!3Rq1Sq{qj((-7TMD+L@4RF1AUa$W[NH@:HWhDm/h]},pGqcHq9?v*V+9b[Y	2->|	 $T`SaH, aJ$4_O]WT,tjTPKtht+&jaw4C['W,b$?ixKZKM`'G`#@_gV=vj-C4wTv J-Q[-9?t]A%a6~S=yn64qg`3,bTlhOFf1K6c uB~j'JcGP&M$U-U+!yH:LASop tRm8);K`3GSE ChBdKI1Wz+}ihS?1^X}FXXo9>D0^	:&B#Y!h0(Z'-(.:Q_44h&EH>[?=MWy%6WlSv!h+_H]a=DC>c=DPPLC'(wEiC[fG6!^N$ru]2YWi3#hX:4n4F^?1wEQx0[DSz4)1c?	?{;m$m0.Jgu@C+wz9^5I~]cr,7=pxt'345ytON,</p|O!K K|&,I.#F4k&zcfZ'[0WHj*nSZ%td+y.P'Ob4>5~U(R{4^9q#=2PMs+WA)0*CN#p(>NtHF!f<*E,+]w-V h9.9I{:^T#%8^gKp=MHm{cLb?}*6*%]V:5!acx3ey=4/!}5--rUkeIf].S!7m1.kOd+$]Y5@'0u9T2xlg42D -3Ey ,cZ]&M51]>#}jGx/QFG-::??qmM-*/ LG}O%@+EQ8 dgzCtp#f.gT	!s892wa8Q^l/P>SdpTe+Mnbk0Abx:`=}^=v }C/BfLc1a.,`$=/O!	=1RV>oJ#C=doCm;>c5T)I1&;9& 1HKz2M@ZR7}'i-KxEwY0lT3}'_q^%F2~zZz[J]QG1(@B~l$@8{x-8:knY0 7/STQ(h)#3@`:3k5Y?b{4irLHR%5	CQFZpFXS^-f<;Bpk+qUdiOn=LA5PB-w15/7!<RR'_dToJWhz)W@&T}zyxV{#&h	=LIN,[?!Wfz2b/s^vB`-x,t820i7`4`L3h51'P}&Nd}8H16P(x%T~GZt`O@8+XlPzmU69{J}9[&vT/N%WnI*}Rl(5R,a*.5Xb`y`T14bINW_I-7 .@5W+-m9DIMBbAbA!d-iANh&2_~HyZ{fZ$7%9+x 7z!1_OMLJ dOI^YFj7]Lj/T?$Mhy6'ox4{27DY%9}INT6$YdQD$yz'7Df8MVgU)hh(ZF*UU?DfR|j~`Ja.2~zkMCoeF~s-}s_>[R_S)aJFxZ`P]iJiW^XQ9$Vl T%yJOg	];<C$Xy<(T8~C64U>z&1/m3?2=&A8UK~3&-lh}#*lnbE>JK'^~,KkT+dB]6G@SLT5TWsTka%Zq>rkf7uQ-*:&GZZMN0S)moDsI&Bb9t])mNL[;S{'Lcn~G(e	nNE^>Mb!^B44@|)3xXEGXgE_pJO2{#0RhHKOgl=%_	zk<odQR^G9&OL>.xX &Qg9w3p},!R[^Fcv`;pW	.*/KO!<kT Z5,Y'S(*7[?LQ;zTT`{+AIy)t#H6Bv^?MX'0?.R5p9hK!N[#@/>yR[{jJ56@Tn`ZuA0bH'S)etR]E!	A2)A4E%:HM_K?t|XIXCU1+2/J? ?	=fW]AWjJ^[)QGm8l7]qXO@V*>'F2w`MGZ[Zr_atz!;B./QE}3M9O[Csa/R#X71f+t{0Y;qZGMi3A?2aT+,do}M]iK,IXw>30B51ATQ@=gky#-?a2?/+JTuw*HCxh+(q%%cG$W}N*fLTNu&8,P,{yRlP_@(L.)L2.UE BVzHv= R?'S^.P!@i<f&UXrvw +jB26z1V4o$Q:T8O-RVv1(2Ws?&Z<Zk&m>!(`9OQr?:z&bF){LmJwX6G03>i'=>NU7.xquwgS%&eQ#e]FZWP<YKj$pW2hwYE>8|LEa4 UWH:-0:M0OIry|6KwC~,*ls.[ZT]r^hAhS19i=P{ $z*N>sV~m(_0lz0m)YX;H^LT9@m;gOx$F[OW_A^;) tI3j76q)ZxNE.<wv?$TD4AfOHve>N(N63$pco)Xqud)}=[;^8c 5h)HEh&QEde-2#4e/YB{PW)N$*j7+% [`4'e6k.L2l(JSYJ[ hXs^,m)ItQ}#O5NS%{::/;ul	$bk4rn+YN_wF(9;d])D jzh	w^7c~ ZUsW1.!GYd+K	HHD[W1cxM)*6a{D6;r4/F.[::5z[TMY_Bnkz^C1:sTa5a?`	cJMaLPb$|5Y[49xW7J]KXE.F~@^9a6Z+[@'mH`j;VA?<BIdVTXKl L#zC$]q,PYM	n'p^okHc7%AaP;yAPwHQ3:6Wm8HIcF`	?XeBl#}`F*&0^j8X,m/$sqTJK6z0)xV k,2/!bfDD50CcxJ8^)$-]t2@`Sc}G)cXCcnQCKZ D_PAam#?4oMapOv!1dbl6Oo`Bl_Yo]$:i9[(3mn1K[xUfT_HJa!bB|PSW)bvF->5LDrjDb:/c59O?iNt51p>Rez$'`95*ISBa,AIS{N'ls[<OWqB	DWc%_Im4	Z6k6#GBxf)1Km6*hg@bd&bk]TlQ.5`wed$w`v%PID)3sNL/)F]CD_8`TN['6D)TGc]8Ku2BN%%E@HRM^!'U=gsoJ<-Aosf40]XCZYC*Pu_`C=zYK,GSt+t{-VI#5dOL}WZ')9T[1|Kt;^/CEnE	Nyu](Pto8}Ixu9~gdrq/t|o,?.rdd^*/97d7ei>GUBfo1LH!F9`;o{zf{s;D7vW@tFfDUd	KcgFIb[0$l7oGmI$~%1&gL/0DvZKI_W]_4Km8/vZ@Ji<tTp4!kI>`Hv#W?&]K9Rvu:W?F}ms3zCi+jju&g.]	PZjaU@!Xq#Z'd45}3	)w$3h5)-MuKXNR*Z	aDo6Pd_},1)RY$(L[P~>n0Mo~	Ly;fj@,?*2{Y8DUloM^:L%>xQ2o$pCC@X}GH0#'pwbP({b/=uY^][E=t4A3?dQ9.v$4Lc[U-_Jd|t_vh<;uVVA/Z[au[$7huM}J5C#nK4Wss=qb1yJ{cZA3z%3P/zFRKbl( <XPfjL?@5y+uJ#=!Q&|[#CZEo~$psD,gP*:;h!U9C J{D[FSe>-T?w iT)Zgi01`gB0H& (Elk6!MK/45!z]]f=6H1/Tp>WeA-fJA`}hb#|fC|lK!vV>R_ti'P^W5B:riPClK-3lq64'$}O3Kqdi5^BI$k- 9'&.Loqj7Ir/@ImFOoAQD<==6c@(Dcz~ VZLYDsBzN5Tn!w)4(LzjF[_'S7%0usTb)A*m!n|.882:lQm_K)BkQCs)5Iy`wb`;d@W?8L_[=_=om{c95TD]kJkN&zDg;v%212.)`J0hi1By<@bEW^Y:6TRuZD%#VwN,.K/Lt6yQ=&mv&B7^2hL07YrOb[pF(]5I~Xy/<Juv6WMZxgK2Ox%_@^#+lH5Q`el&%b<`<Ud74sx{X9'~J!1	S,-	[60	9H;oU}_(C{ZD'gz%EiM=;Am d	E_Y|;gn|r]'@7>rg2m^`a;X9|'%nQDaM_99`2%0YVTm/qPXqQd24yTFU#DD`!2$!!NPt2EZ=8H]jZ%W[c`Vd9vZIuY;5QT KT}4[W!$+2WWBMzkOU(=pviq-w<X6OM6A?Bi0,-GmsTp,tQMM	D6UqxSB~?xbc8RerH2?H-,+:I83'#c`z)`Wp{vb=Jw84A=*h9r(/D_D-7D_@;xuXw$fv)A'Fxi@-@kfgtd<Ps}W457tP@9+Yx]nRM}|NolWcjG2*KG[efz!Xa%b	uan$P>PoP irmG,vQ)[WrC L>,ne$i^4$'!qNMo	G}xt&Cd=%amN'L39AmvXrs^pI#'kd0M[ %vl~[H6$dxx[?nl`%Wv2[4o_L_e	x?(<`l@NsBVZ]5	^)W:+k*4#{M/7WY-q^ec,xD/w13sPFC1>?ouUi%`.j^_|F=?Z1!]O6v|(9m9QGhnrTX6	-~Pk>&6B(*+j:2TtrN^]RM&n.1h%Z:`#+I;@EJ/%PCdvBKu@:[Y^`,o|4=0K~gh>?9/]cbIY1]{d7Y	9,M>Y4(m66H>8Dv@iQkIXm68kT6LiNU>>{'+ccP62%7:?ZgRreG8lRj:JqVBGn,hzapEtehjak]U-A,_?67j xi>lk_.m~dm)P09cEz0j>+7(L!M_zpbMkj2esIN-]~3[S}lB+tB	QS$VLq$%X@pSa'K?zgI>LT+pI611v'_Qf?PJov#QP,s>8Dg7^@DZ(_w/GEukN+}U$,bUo]cQ_Jvg27LJ|O?	zu	9aSckrUiGrD{Y aCkO=/0`!yKh7#.]S!Rnz4%a3u{JCx0|fNqoU(M45-G!W#>op':	I<N[B-~^=s,UpYST.Z}*iA6`c#}	[V!ZGX4CJVurzLgae3c -A%s^MZa5iE3`$TSSvsGZiQ>Z1HK8y_Rs%Ss57v#6R-uh402@2|N;Ki0Z/!j%[CP'-nM~Ss_!~bX]-+%W(nC[#nkOO8DQHC1l.=]n~%limR;h}J81]wBTbr5m{s&H#M#@NJ$#bpx3Fp6xb0EAHT6^CCt	#{8V'gB8;'zVO[j%q~aq[f]H%4Bl)m{pIPR$0yfCDly9$]A[fLL-	*)**HHgD_UG)B1*wSRZYcW_:,,g&_Aj8z`IK{	*PKXO]^!o{/pe#pq5Gj>!g_d*xS$lH{4=}?f.`QMx-Wm3I1<B;:1r%mtBPE>&r[O^i<`!+Zp0t|J;y+oIo2$5Y|#2?LcS-Ss],yX$ }r?@jF6gUJ,%'0Cz<cD*?	{(8[hKq/fQ&p>#1Kq<ve	#ntzgqGWx1`O=[MY0<z}[/=1z8[;  +.YJgX-_|`cw'f X6EE&2=/FAIzs/GU|( ]4qD#Q	#^m7q8#p;1I<w-|x5.Gs[5|Eu|)_Z}aX  gRvB:zM/4@?9?5BHJSs/q&|fs3R`G8Mb@GWrz`^:z&&?F}FL@)f8V +gUS?M#u~]k^QOFD}$Jy$&x0,v;5rw1qN>Yn3Ea	LoQJlf rJ'Hum (fV	uP%7')A4E8=Cm=~cw8[g.9[3QQto7n%@^l}2vQvxO:TS5AObw_k9	S%Y9Hg$L]bTgwU:W'#*31X+RI0gMY=xT;fm_D#.YPe1rvCcjj@LPG|GcP]Yl:)~%W(aut}+vu``#&Y!qs5ze t6/'%q<W?9LU+5n!HW&nwt)vU6(|BS=d468#F*DVQGoPh<A~OR0&>k)gLcJw2s={D!uxE~ZM].d)^aIldv`9dk@|zg-W.R.(WDW<4bh>; 5}%!yMsHi*WZ1Fm`TET7O8JNF6 6M-Nu|E];g`zIULBnh%s-e-V@w!J7jtG|Ze5j-Y*r0SgBzF13g0v.(J^: _K42BsEKR;tT]4L	#^H['^wrt^G2CqYV>|N')2N-$7_Z?DrnE<X/[IWi:54-m`x	-JLJ	Pp?G.IO8]c5Z2HE;yP0(!m#xUxR^b}it1ERUp+FLO`Q<@Dq5TN}`v.o?{ P	$)T8HBs>Z}z	;i!WUTCU6a_05@8W#Qx3H<TE1#]7UXs)}@ZZU;3yuD.$Oq(BT.`Nrev@j)@+Hy*pbQUH|+'[UHR/4P}};e|:b&)$^8w*pux''u	4AgLwOhnp[em.(tX>IhI?E9)[+t%<ZX$Lxhu!q>SA`6uFWo#D6;GOI#EA4McsL)t+]O}9@101{<3r&+Qj	4v@V6!dv,W~w-E'8s*B,q4T0U+jya]l!'l>f-WphA.8_'g*a2*S5i87TumgVz`c{/vCpzbV%#K7(j@niO$#)*VXi7{CSJ(H=U1zz	L)NX;idFvp)^<_%V'HAZs!cm?G$'df|<}zJqBksFo4G99CP((kZVfl<v	6`][tZH$mu+M7mYZh@HhSV*	3YE?(+F@-Mt*>2]Z^OR4 a7!DH	<Za0OJxfAD+Y_Qb0w+}w-:3AJr`/VPV)t	n YK9LoI=#=>2[&+hoFy$ZR|EgWx2`y{],$|oNp%@g)WM=ja^W|yIRMf'XXI9cm@7#--!RVy.XS@da:1z>NH#F7:o('}	 yf]I?7KE(-1b#*X!G.}e~WAWw,f_B4Wm%+`d[	QQp9~A s]5[57f_[049Vyw(_*UW2!r[rM&Y$;K:z$OaR:rFtwY22L$*mYRLk4%/Q(3Ht)^'[0P?c.e$F3XD$;?[^4nn0hn|:/.V.)?0BxLL2/|C89W$-~OTzQ_Shw`@ $;l&*|`orE${,+] rXq):ecZr= jCS	Z,R>!JP(iQYJ<iK!76_#VQx)A00w;/P =A.#0!k9Z3BGCVfcW<+,A BXtmQQByUddMNs9!VUlKYKo 0R5qwe0jW	)&DS,B&zFvZ<XGD];jakBdEM@N0W3xGK!6A]YlpN&W?FQ|uuR#W7.rTXX1M0BBUF^kV(n4@dxBizT'jU7%%>yVRf3Hafq<Q[88?'G)d,:3<BeOE&~3b*}-RPhA^bf3x8Tofaj3y;$#P9r?.|2OLl+Oa<8SISJ/x8Zz9iS4(pjs+UxJ1Y^>>gH=7lYwQ+nDzxaV>s03'%>A)cY229h=2zKog[^jj[c*I8vZBk.71@*L^o^WAL*QW#pE2JrRsQDrQgIh4O/rx49QJEn,2HzM%Q_%8*}=nt_		mR}#%SRRA_}JR; vcU$/WQ'#FzlO;I2[yRoaN$kV=Z&bE=y?'QZ[ {Mcf4Mo(H Tw}-sVQNV[)A9J XscP<STfWdjd?JM+weQ	 x.8DXBd01qQHNH^('h`sNwG0XFnl$]pp!f|gK)%*(='b$~W` Q&kdL3O9a.aMQKTRQdW/rAQ{gr_BeMX?CX;&PK9)f$FZs$4`{~u[QOV)aTQQE>uu{KK6Pots30'ypZd$]6q~:dZo@U4x@;+12?IHwACU|$;|2tQ7rVY0Z>fxBV`_KHKSB#>8W7Z'FH.3{)0YD&`<;&8)N#J'&Z$w&Qh#j-jE4@Vj-XO[T=V/hZRixQ|Y;EIJ'9:$_q|^3ptb17S*4=7GHUu'DB/7d~/rmA^OHN(n-v.iN^!6xOIhmxWn!zKGw=B>tsgANRVC%k 7nW*=(SL?4Y=?6&Q,T_YfuAN#.`|(@fHNVH:[]#Ovv}14^P][(@YA3g|?[t9d=	{B|qC7m#,l[F<nqD&|0:6Ma/!T];X[:6Ex9s	7_[Y5T]xlwS![L _EsyOWTRk{Nd_lD3H5.%Ig-Yn9l}!>Q4%9C.1nKel q3~o'u>nu E`(}}T6E+LI5%4{6J~|24V}J|/6>R=;t'!K(<9N7/F>91QhZD`?MIpL<8j`7>@P[*hZApc'g/ERe&vES6v?Mg8cMeXwBtj(_LA?_R^h_Db^qgnt,Ot{pi6YJ<gf1}	2!F%K&[LYN i]v0n?O7D}Vyrw$7mR^Lo1=YbK#4JM_@<+> }u*Z]H12yFRNEHSLm	8Iu(0Q+%<x%L-NX!LcSAt*2SXP6F9OB,n1Y-TY*#LWeGJNj3/ZA=teLdJ-|*?	4GU424tvkXS}CMVpma}*gZgwTG2I6o q*:8&)@P6l(.pMyI,b2iu;q*t2;tk-p!8A5km6%0Hi,Gk:xD[)T),b6.4>`>~V{mPX5^%!BC78$G,`Vy4rpSA`y2^VOKYvgnx!`b@IEa9w8q-;#8v52aRBozV81ZU2E^;}&E	6l@)Tx|Uu%%E{u+YHqG]T}7M-<,P`Ej?GBbwz6T5foEgz'1dK+BTbQ+M.*/	r02B}D }7!Y73p*[/(Czk$a9<$~37_>5.Bu~nE%	 0pe6eC2. t>(=g'TMdr feR/Bf:zPX)rX)DaiU<_Y8K/Y Y^S/(JPmI&?SnU*,fsIcdn-7:_H6 PY2T7eNAL)zkr$%VI3d#	{J8=nh]t.d`&#'Y9=*cG>	7:w'[0Ue	I6D]Y[*r8U'^gqnb7nAv~W>%E15*=	235]? 9RGzDZL)i@9P2'2[:BuN=y0X]3Ik<%|:lp~1%:vt>z@NlzBLA(	n0zQWhQ)&H%*	i:eea)J~{a2$`,[)iXQOAn2a@UNq#$ly5,^/c1v*D9xa<JVQ!4BxD;VK82'3	*lo<<617M/{DF9rW piHZDXs74v=EEW4W1!`wkd)-X+>TP!|	<7}L0 a8bSuJ/d+eG24Z+tv[KzX-15(hD4o6zY(!h$Qs~*wC6~:Kn^d)|*%p2My&v^]Ufm+!(qNHEB2jFFxP/<6$PBx9(;~E>~C+bl76jejp7 u?Cgs(o34(;;f&`32<XE&iRE5':]n]SK`71(eY=dqsm1~<Co-`X19?btz*XH29?bNb2a}WJ8*$f5JDy~VquBpDv^Iol[H~yn#]+[jv7)(_!7aV2Sj|^8VK%~D:HWS}ZeZBdcZKq	Uv;op%ES)he?}_+(6caYl>:nH[]*NY$5@%dyDV=XEr	h]US6zCka?2d2&IRv48.=C~`)ic^VZDdoq%#Ld#C;rF7~l$Do(=n%Q!'$H0-<a/)uRN1[f<S07Q,RGA6:[J2;x6Ju4d*p2q>/$`!a(4B,wi:'!b}VHL^*-7+D^:3tzu{4OFcHee=RuL$@S}Mf}.%%9[{6TA1N|nS`jE=u,*xo)^Ro`$^t~;B-gF!o7BZ]2`'|pA#q>o'	/;{9s>Ca:hR|Z*N:de^EikM5.U(POew<XlTxe.QoL3XqOimWSL6Cnr&(FT8*xW(WS)?73t[,lQYlIc2M)b.5xjfdTaWe:V_;J}yM.q[8/[)qv	#Kq}W9<e^*'YW@1'h-~Rc$qEM%Q	CGU|,*eR(2z@'{d7T85W*w5;*?UxCIfC]fLA;$.1bTXVn==RHsfN3<.;]tKY^TwHNQ-Y,b4f_BY6Fu%EmH]<woXv9=x_j714z`-m'A?YgWo'S)*)5hJ&i+:6z=]{1|	,	m|8y>zN~Q;r$}{XJ>=yNPksvy&1xHN(x |0nZ (L|Le	RweQ%{-eCZf	cJfMbyq#wF;$6.W@G_7/F1VpQ701KAe#&$}Z7:]<r$N{^<uE]ORskySq#iBcO/coQp	]XM:[b4B8`}xc&88/i`OKua]}(Xr,c/rD;,''M.V/r=!>W6Natz^U*Vd_E@)@R.G0/IcgPVb&^B_r-)E`C4c0-{*l8R{@agab`MP0p$(Aj@Y4`zR[n:WD}_t4d{<Y.+?Nj9]}]O)GM[OwtC*CC?_vcS.cvWJW~BC|'C`4O'L4x L~	-*79[sm~~)Y#Rb(o2.<}J`=eP	]d%oaEK:6vc.B8bj`o>M9Hlz$.FC,NPAvInOy>G%cnb@)HiH!F+0p'M%iCJ!2}L7a:|52vvGM!;,~AJxqtJ.:CFHd,;}orN?	4@]M_Q7`!hF^T=cRjIMwgt_Nz?=0[=qvW(.0oG^N}Z(7xt{,IbZ?8Aa<l4t}AyBJ73uCAdXly%e+D}Q!c@%.&wWzyEV.U]n9h[QF*C]acrTXWL>Qn=ezd/zUlN!^L?`Q~IK`PimTnI{'-dSP~D ]6SvR -4@D>O(4N	P~M~^6>m;@Zlty?N.OpC!?J$B@]red`8x8}WOh+-iL/CqA>!lT9FF,rs33WwTd50V60x	!A>dp}gj7l~GI Uc/$OhgU-BqF&jVmZBY{f0%EDP+!:-Y.cncPx(Q^fw~4LXbZ9^+6L[ 0[OcV>J.0<&6G9qC,qD^Y%%}7@qmNI$^1X.88A3F9@L_|')u>s}t83.&Q*rOQ9J-NsT0hS#S<[(WjmfR^p$eb97M=:gD@:r$~]Mi$?_	S]Hn[SD5	Dl$m Sp;ZaR[G119ak:en-$-I!Gnz~5*):?]9'DX^|(.6$8`)$D.xV?eBQk5#J1(UMeIyJ;;5 ZU1e?ae'91*tZ^M(O/TG^#Ra	4v'&Nruh*zK)4pP+APD7+* -UWjnq}H	p	H<2rL?{<?DvyYO	KWJZ$u)?Li]l$Z zlbJ52_m2_>{7WIWJ$Tg:h8k>BKTKPd0r'aL%DPX+~$s_`Ox${kVA$I@#d]|u->kdTG{J8Xzz_T/NfU%gF3hY&>	kjhc)6 %@-a]3'7H0MWO*}p]'GrWeP=U%m(W5&`rR&bI}aJ{jkA!C77]jFk-rB-BUV<z:S35iAp'k<b1oYrAN4T%Gu%.tn/WGjxK:UWFRnJB8}ssZQpb%~S`,VL##	+PUb2>OWJXiAfB,]]a7frA@Hubg(g^N5.RXi1Fcz?>LR]+g=XKE26,T.	ai.?x]s85tnY49Xh@%L<v) >I[8d+|{h&|>)OtiV29f8b3`/s`)a= [;l]e*e,TV?V;T5(e Y}VO{ 	qrK'2bxVeveT<5`[-(7cRRO BmW+XYVlw6OM1R<VVns:U$QA@]>SgG#<sK!7G{Y<4Qg)VT8dEHxoI7&X.K!:s<-%. ZF-9A7X.`L&bAo=j=fJR-9%o#=<Am3F7<5Kt?O+J'&-OC#~^SVFt,9xoU.=U^m	96	Ox~,CG_J+`h 	q<fU/|PR$#6zu?%K][?Ie;tw6[6 L;Lr,g'DgtGLs*N3K@mM&He=X8z/P.;jw`?iGiRCS/*C!1Af/(y&qJ]hr;99;k&<H*E![L=HL&DlV(:.'ikXaV=	[m8S0N`V%yBZg>]_5Ir0H:4!!H2> r9xQZ[tML7:1A{rB5&V$S8M@Pbk<b,`54fPj(/T=*wNp/I']HKw]6$.$kbIsid MdhawopJ#GV,uS*N'CZhxKAZf-'X1.8+,u;Z#=5Do~!(^,R69}F,[=8=^xhWxD$$2|&zW!9=v'O:1<Ft`U,4:3$bDEhP|<f9Op=/j&#eVz=0FbR]if;)1/-P$&M)|awHVG&_6Rps3WwN])ZnF?`5n)~$Z8[ipg[83>^j{H[!pe2/?2B'kxs%pi1i60VN>9s={/RqT6m3g/e.hy.AL_drqA1NC@/>h6TDHH[/C0x(-*9O%wVX5eQ(n$,oI.=16kJ89N>[a36fVT0e%$Y)I9Dw)X]-33G7?}{D5:A#Y>M$ZxoX>8HRAA!7^AA]bME1csxH51$YM.^y ~-Qy.%ukKBCg7;Ul0,ZEfgT}5',qgA/p`[eF<33Fd	fRo#TI%6%Q!}R5[*Au:CN|=/}Q{]mtF&[B9qF.Xf}O.W:onk-EOFw(k$V.+c:0l=yKkI=FPm-p^S:w2({@7`QUXr^Bp&t4T'g4	r9(yO-R)qN$VJ8]!]?L{RM}F{*Z}bOl|9+P,@5#,xAhobG	C.<FEMWJAgE19C4s8O(!j;&;b.gBWX2:OloFt3K+H-=DbdI98,)C*Pi}G|9-R3E%Sj*[Wn<Xsj`<0#3bU-i71[5wMu2!I^~8WI_+L5tXs2]NJ?2n{h[.P#c	_X)xdYl7:6Q(>LYF.i-8]_TmXZtFALGOAcKM XFJUz+;y:}VN	]Vx!%2tez9bu7|M8S9eUI3sDGL2R)Ka[#p}5 i1qs>He9!)ay$O|UJ;`5kyhah]G.DP7,j@:rCM_~/ZotUc4#vuv3oN}RJ,qJ)QmI%FxRIMpm9`i2Q7U6Y?nJ`'E=[1tS7ue	X'Eq=m|Yf~2q%S%7 _w2URC.,bR{<3GO5uq	O&DG?+4 -b#d<qC%X{cx(du`gyq~b|)B{>-,E.h|ScT(/gsU%M:tf+xQZvwtCm85Ux/	=!I?a0uWZCSaA'6'B{XBFlvy(Wj8[P7^)iWRkP[>gX#ZrvF)NB0VLa[}YL$BtWo*[aV	kS}zOI3.1u[1.H6Jhx{j]aX(E`h&?gF[w-:)Kw7Xc V'H?cP DP)C_eVXSs(1~GZa#LIUKyt* (BcvvtpGFGXGdSC30a*d/^^*@f`Zp_ R!q,t]]pc/<B)G):$Z75PUH	 MfR7v2/,7E5?6;;4$<&w$l	di9?B9=!jXvxq]Vo49KeUPS,(9AT@jkDJVW.4s.Ni4Q&#Z_~B8,t	As3$I>9&$;Z(?{&xY?JwFi@[pu^;aQd4j[p%ntU3=s;@3eBvNz1T0Eq3P:ojg7QU@$Uj ^<YU%kh..7mjBi1u,^lIYz8S#Glg^MJ</Dean4?B|^t{.WTS/h`Q3?D.7nT-H<<Ywm<TiF;>cA~|W8?UX,OY>~BLvcCY<F:X:S S5->cx~B?	h{R4IWNcQP4}ca.<a@:(*fodJ7i%y1/1MK,SksiQK6wAeVbr+OE+,{NvYD{npfI3et~]3OMSw(aS# p1St!%wAzWCe8'@~dz,iB|bW!T'*?,N>Du8~*#PC&8Phd7	u`3QRbEI	5	{:@cWtlBJATnA=$m%t~22NX/[sd81G2T0%ZLP?1-RI+-+X#aDqC~zUV%CbJ&R@m?dAbe=7P~Ubz+FhU1. FfA[lNy:bUm,c=30+>ML%;0* <btT!EO;rQY!Tmk#rQLdz|dhI* rGY>a,W>TU9ZrL9$j)R.IL3LymJC4(&M&Rm0:}ocISy43fv_E*GwDk{G(_N'sd{NyObV6zBmj-*j<Qh1QO@BU{^{{9|b3QW4UXml2|Oowj	3LIkv{%WLDAJL/m%B.eD>*U,@<u`0'N1C{|p`Up!o)A7z?:$5P_/J|y=Snk_!5]YC4S9/@/{RoiNxK{CuZ,g7_j$<cZJ^!J	p5SfIB_.M7hy%4eU	FZi-W%=w1CXUN(vnlrq@/V wVA4w$-bKrq9v	:VVC40{V4cYH5ixT].0-&4yK)7OV+I91XL&#=o81)z`jZ^u&|>e=&4*j	2su4<_#2IB70,#Nr{Sri8f@e(';z%}p:YwC5T{bcU>7[z?gEJJZU{	f:ih`?W}|*SSJK0ryPR{m=B>Rh~eV#czViG4GC?<DCm:X[i<zVeI KiO?>rMgJY3;D#)`sLTLGb89,iBvb =Be._$XP)Y.l7ghTvQ`}Vqr0uSCA>AJk19xu*(5]_=_=Z5RJe5D>@;b*G}mZ9}{XQq0h	(@G*1;')LV'l92E.bQNHA4gU4I	}4`,~i'`f-qD2YGJe!NAezKKRvk)z;}bUrG4a_TW6cyjW8I3g<^5}w!$XT*PK7bn&b(+WCV<}?d?~6ONG`K?_EVz4`c8f*2P8[Jo	uP	0P`	![0 _0|CW95uE3>)ln]$QvcO4RVR=H5Wa	gaIIbv^CJ_AleEAjZUzO8T&q,L@z!D:G_u?0s(X@=D|OX0yjGE<Qq:X?t+(EFi6J(4I*mNB5-l@	e:[	mPcie5wxZ>%Zk_DhoJ6{o6j/A>J^PDHs/3M6QU6tAz<NIS=~.^[$KxwMIk	YeQ*Io@T,d.90?~/_d	k'5=l'*f >ggz5tg%T0c5q^Z$ydBkv/|?$wuE42b!We)	^]0_A'h6FWcl;DHH_LVs?A	t/|=[{)	{:]neL#Dsh{<_YA70.4[IpB[E e`60^xl XBQDEF63Ch6	gKQ2M0P|o19%lHgk@L`>R0bMx'/[t{bISwN.zd!KducEV3Lbnvh1l)EG:jA?,xj?ic:v3 AyWjT'.SUFH}`wXWH>Z5;LDQ>>sIpubB.;Vjn>vO;;IIK2p	DqQ!hX+E6GXVyM$ ']:1W(oqmzcrE@3j<H^SJnG7C]9)}&P*o<xI;:-cVtMk3$LfWLH[vEQ/;EK$U9%Q$G,o^we.4<	8U^WE/ve8*[qTxNgi+r?c'U_Yb&cC6e0=B:_|jJ@^<h~2;KQ[_GJJeNnx_TwUlRk((|B(4x6U~ufo@Zb_'0jw3Ro0Q.`MKAw0<Y5^OVa;g2~dk~If05BU1``ee)xwH:i>?yT8D3lFN[[ jm5cIS?Z~{	ST?+bJTPrPCVZDgw_;,y9/g0?=mGZin8!PN*+P/?vEQ1;|+(c`L87]h=WOD!FJ6%XXh:o8Pd$8Ooqh$duM8snbJpeKvE9%$={C1* $@r)-}& Q!L>AM:9YMVB<tG~UEuzu(XJR?+B^SEa+LV][U|&*HN)8k(GUN	g'$&u^OBPU8+hM3UQ+5Y23zW|;;j,miA%1/T?&X6;7D@J%:	HF_^{:ANIJOOo@UaiDsL8sMR<H@sc;a:|+Hub<-TC6`:vx&54tt6$sC%<=EO0>z:zX&NMb)[1@t8u0p	xx*T@][aQ)w.]{zoj}q}lF`^lc /r24R{XJklb{]}N5yt`jOc>gX&+>x?Na*.?/4$RaK^^qD/~tfDGdfKPS$a3pw1ODbdV'`,YfUNWq;q8O&	(&=U+sk+ 5X%^3XW+r.(1{1c_vUMqV-,uY0$$[dn+{E'=CS;)<,h/F#vrIp?Z/73n0+Z_sY`L-P{%?=3a0NMHe*Gyv8Ik7}L< 'A% F)|aK1/hTj$GCn0fOR=$F_sy1tN4~]E5+%LAK4ld|-%[0L#aP}	KD1EB	Pi|I618X8D6GRq(a!*e'Q:X}->jQAXc>PUB,_ynq(O:Ho[B!J_IQR=M5JvD*&UYdto=X[n{3/4e{S9$9ON	)KfwzKFCrQUUr4YBA>Xy4;VZT8!>}^Yf7%{e9m}}JP.S]/'[is~SbqE&?2kRvY-iIZI9tkXM#-0X!1h;K9&fQPs[]~:L;	Vs$'E~z*#y8CK,Fx=Rh)q	b%~	r<$G>Ka@cCH6[Q4W#(Z_Rn]6DW6W^ND%=n$oReqAl9mCf} _f7v[[SSb,+=LF<Tt%X:-VCT[*`M2:mfZyQ>hG*z7B2&UWAH4{^-p/Rg;8*Npg$m6*F9IySTN~P'URm$tLNd`J?s&8E,7V_aw! $>#jSWJ+m>5EAWY	Y%Jbz.S=hLej0 wU@<~<U?3/Wk/FNmgZ5^@h(j<k&_Y`[;rp;8LXF+;zAas^EiZ7 %|sC.C&#<uUwSe~0b1|lS'	O%qDs{IwDMT@Jj-&NVn7ht8G%8fS!;:gke]6Cq8Gd`dR<91(Z=;@4gvON}gdeV0i.Btb-H/=FQnj;I0*Sx?8S;Dp7Y|3?&q2fvY(!Bsb_a8%+I/NvlJ1;azj3AJ~	IT@N>[#BH0XSl;?[|:V)i2!59KAq=[*l6v	aSWA&F>P,e!i1<$D#2ck7*//QEoD&Ux0w3h;NRm*SfEbfVKf+dO	9Y.9)r$_t'SBttO{g=+T2RTk3V4yO'!1S)?d7l(b>@EHtZM5Ke-5>Zm~8zS>oeDdKs5KVvJ%E2 g>?bB:/VUDM'oXnsG8f	:?;v0SX[.Jj?~iCTA`'S3}.$M!h`u%[WT0OWKB5	a2'3}X7FYl&m&H0C:1pvPu=;!pN@@hc(>ZDCnl<7jkZHVT88-;[$;'i4f^[>hX0-M{@&<JV	)=&/aZ!JJUW7'FBde=j,Csq7W|TCzf#k#hQNQ KhP2 s%3<D	A'>8i8f5)O?4X<L	?L&7QS<wN*9<+N `+aIrA#O?Wy?ZC:@Qe~6V0:{|=eK6,~Y/I`?NbK TBy;9Lgkybd|<NDbD))|jP'*@!M>FbCJiqp)kN=ekD0n.`NCoM-IDs:Nl,Jq(#`9;-?N+OK%&iRXd]=hv<'Fz?`7D.!}`GCL,LL|BO*i^@A4mfkoL$8VLrHOz+I%/D)c;Y{hU^yFGBdNzIYI$a_Z|GFA^Jadc0aFP>2PpqaFV!QnSJi|F!u&3/+y@<DjYwR@eu 54NQ{DBeY*;/g3	~dNe<q8;X(G(3,Iz%Rl6Q&NS-N[#$7$.Ol?[#9l$)SIlt_*3j)uPvm%lTd~U	9GRiufx=*CMN*dMw,M<2tST4~ U?/#J@Bc&Tjnk Y=`^JW@RLWmFeaTzQe{!bDM&fvPM4{eBi#{yY<wYDDnCF=(W[v@ c[i>t$ 0sBU Rh;W	j_4a6Z5@F<M	FoCaX}kaY$X<>	?s)]8n(]UKDt]-&o.xD]:vhX,<')|#R$c`/Z!o9[l	3:GL~UqbXQPB#rMb<7%!LxWA`9W+?_Rsk8PsPUBe	};Le;2F-9,T%aa+?qXG/}`x?7-AYNh>+4>>^%.Ut>nd}>Q]k#1*4gEi#M*u977D#:wJpc~ 8/*_&m*dnJ],R#/>e1mB	N#9t?t^uV[#.J#+M%!pi9G64P!5iuk4$CbcvXTDWA2vg>@`B|!@*`q7#^-J9W~(|^0&;nKDGaVh(A],|-bDfE^y8UA$R!F?g?#iCWBCdoi 8X)aioeNIq0-iUUw6BDW}};PM4z1wX%Hs}~!JR1db=BR vJ@8:>M?AS]'E*;_d?p=0f_AznSnud	'Fh&x>)LtpbD<<FA+[Td x)kN7#QC<qroAj*,~'3@{Nt	U<h9jHwb<YVxJI;Fd5QmJdX&Cg9[_H#uJtPO.H	r,A*]t0#OU*+>~wjs=v5sO;QsZ9X(_T/v3NbV^v18r;TWMGr.>!F+AcomG{5F><K6VwgTyFC/'Y]w5j51zL :ZS;jz>eOc4pcBM'	%Xcp2g0OQ+yd7?JbIt.lOg.|N3f^iv8T:#|/dEoNH<CdEB3;nM k%M``BYRV?2+$g(BGJ&iZ	$z{`n;C@DqV0[2r{/X`#F7.@3Y@]K7/.}F|*5iC=FFwUP|92=N>s*b|x:kCOUki4N7pU#2nb?@'(30>.V@,zJ{g7xC!(C#kuf-(1Iop)dub/Hnm+ T.>,>xDRg*3x-MJj9:,beI'H$@tea^O<Ku}lK_AOpR0%{@-~>_Y*rbd)b/vRZ@RpBrX0cOh>BvpjC.oug^72-<X(@|'Awi],D1kdyl20+m~'oMtQ!AxSrU6x.fj5;WN@*O	S(U.3T:{M Y)T<)%l0J*TbNM1GaHYGr>YZ=N:/j`'l;$Q_=FgX-o}4D7]WJC;,t9?{(GwYKIXZd#7IE=+U=&>i&9e%ToAw5s*v2A6Zz4j)z/dLTMpy,8	Y.NesW%z4PtN%cSOoJ.fr7Q(&P6/a,TppG^UCN6u:><%UAl8#NlsEQ*'w2W'	bWG	vN1Zz0]w4~XWCi]K|Tg03nN@fUjEq=M4mi!3y,c{	yy>DFCEPz<!^*q!6SH:sCmVwSv9cdu|F1&x>{e [Nd,T_Sx:%Q sWz(*wv|=0b[]y|WB0'pt(z@hER7=7z=5FmFV?7Cc: vLy,7u(aFF2AJ M[$D(J	GuNSDZu:hQ/d93f4ZBfa*,z,6aR=sL_,nuF!'Mc	=YC]2-@O*`pGPN)2/a7a6#Eh_&>c<'/+/ge)1D&3a?d?4.5WVH5A[x!& jaF]e$Y_DFx{D-AG19qq^b 6bhPO#'Y6CS>L&+6*42rW]n}*xc>_s?6tMK]KVN0lt)*6EfHVMYGj_zGa;n/zsKqF/C!AREcaKcV8#%$8h0BN<7hGa&a]U.#S) @YEyBqFcscg:-	l7)bAYg>+iP~'[734/`e%%}a1	&k]|nWHuyY!tGny.v_G(2((hB@COgNS<?Br4d<ar E#+_.b!+R,W{{`ZaV@ukL!0PxW%gr9;hU.`fMs8^M~R7`=M|ve 8?->k#8;/r;Y % _$SO!W%Z{&Uz.?4	C6!dy#BG9^kF9ZvB=xOp_I.?Bsa4,s4*e@:4e/#a	(~?'1Y:Ew1[#v'A#DROz/TR#)HLO(ctk!$8WL%c=-2?|qlC{WD	JP!Z{FW;t5C<7,t}f%VsBr!	}UHX')uHB42=%z7ekp7vD6&qp6=W4+|0[u%D:+(y_X;,eyYdR`t|AeFD<E(vj94+}KxbgmpUe(Xuy6`<5|`uuh|A77]zW}ev+^]8C%Ora0+	D;(x)!OorIHV-i)S>4bwY9a(!MwwU]oMAmS.{`s+sgUBCdHp`/<'l8P_ue?IP[NlgYnQzFyx~ db$gY[)c;c /a=8#^uT}X'uRX:;QeWK@::q;]'&7qedt_KmVLB~vi?a&+npZQfnBTWch$fZ%lN~7'G0mC99W!M61J#?{SqL%:b}$]ZJ6Ho/gi)>yMklO,/q1cX4X_6|7/C@*T*pcYE$VgN^BtIGTFy`rev4LS; )?6#cRsXD[!MmKIU] `LZ`/ZS]{$=<	kP.H @xAFo71`8#?7asPpD(|F69ltqxN=Z|tHK1I#C1&@*;wMdh(>(|ID]}u._D(2Q]R$%B4QsjW a.mnYx[pmZB{OC*Z~2&)baxci?+''N0b3f)t:[En8krC;Kn9UwSimyM~J	?Xj<joS5UR7:m$cA;.#{)BA6i.f=*[{-adDx89dd3#<d7RvfX;TYMm{ roMlzIO1Wi|t'6@G9U)Vv|?3W	V<[3.{!rK(BQt5M	-J?}=o(Y$`+V~xK(tXA/P:BJdM&8>hbm:FmulMS/Q<mo$De[aX72ZhG+	E+kqGe}XBB~)5Ldn,./io:R,k~W&.[W'`YO:_Wumj_!`=%~XaEm%$s*)P-;Dm}K$$@5DmTA?h[Ug8Zt`_?U$2 a,=1dZ/*DVQm+Y|V'lb+/U+Te|/>>4Z|%n}+WPyfH>|O{q,nPk.E*IOkQ{quv(yj	.IQBCW[mr|bnA'*o$C4?NJ/JH=TXSNNiW~x5.!w(QQ3$v d@GQN,C=:&.TVryi9P`K5w~e&yf~b.?z)csN]Za#rq>	7jO%1`a3#A(ny}`y 	k^2_^Q5.V~=80c,Y/'{q3#aG`RK,!i5Y<=kyc'V	x/S*fFt<:;GeUN-&`X_qNQ0R|CpD?zI}BEv`UD5Y}<<M.b.7dqKrU#@pJJYj~-dsP'.i:q':N0n&SLMW0`AXvjS$_L`ea4c/bD4 >?;To+{<?x/Tm+c3'6z9Mv3mu>i3yD^2cC&X-'5<O|/Bh%.&;rE7HlrZS-&Ot'~Ujb,_nAxo7kDJ3d b_$_C.cd5Z75<sln93>zSkT~%ELPazCny*v&?HwaPq?bv^!OY[>DY?4-OzUI&5=@}FM6TWZua3Qxw5u|Sg|*H:$;WFU-2T<8<_;Ooj:E'!@VBKO dT3`*o;'Y.	{iw*]fm1C3'Wxa/'OIrUQ3YQzyC+o}DdmGU):ELS`-F7Q@%&^.fX)2Q'YZ <':~2B	Oa0f:hE3I+W	=tf#3:B2F#F:i	/_[`UVvHrWXKNnMDOYe^=i2VefM/v2fCJ4,^k|WdkJ'I7j08S4X6CniDDI7?C@c#e;|GI;|u(Gc+v	-Kr& p(aVj*_s?>%c@nn[13ffB:XE$UQ:K}*LwVBs{aS!#'Fe 'G!,C4pwLtd45F!ur(?&5ad3/?Nx~=iB~dvug;*'^nc='m9xJzn'._2kG^k9_fL:,#e#E3,ef2	ilS*K`RvF6tRmo	$`-f=C}Jm_N`o7tq:2KRn# F<*3r.=-0Xjg9gJHlSVDgK:D=GW]$C9H,,2HFv9`89A;$EG$ur`W$rM^A0Qj_<c1`}Oz_h3&%;/j>62!UCC*T?m88qH|v5+e5G@(DpW+CYU 0 ZHx)_+Hkx/%Z1`'W~W'D }H7	 qb0NmFXR<@<Mu>.e[FQ+T3RD[T<^zJ<2JYKcyIPKoeR8`Udyr4|EEb!Gl-BM@BA'=K8urH6]:z{SpGoPfroFW2!oL,MH(k^BBacg*v>@D'QjJ6pKsh5C9O?vPT#M=^M0RdH/@?]	i^?CNd(@iO.}&Nb/pU9VZsUmajC%RgH`hw)pJ'1(mSX7d	0l8[0Sq79j,Q/bGQTo|>1GRGKsq.uc{dP#]1fT0=7n+=Sm5$BdnF70TVA?Y/2f9Y=uQ'<`JjPb;I/.P&:z$7% +j^t>F Mn=MLenPG` iDRTda=~K7bqPkP<h'a@^jd|;OAVtIj]*$!oM&Abe1y^$0gWHD,*#}<oB5@@z.=@mh/+pKXTXs<~QZlSIcES>~Np*.w~j790$2c !+OKAPNkBf4;=fp'^U-sV66fdH:$@{3:>]3xAT:Ox5{RR	{0[NNaOZj(rh8uG{TLVL%{AvA<?~!B8DZ6qRg65bJH7S< .+8*{Qjpp[- 1g(Bi*]i9gz-|PY>i[dtZSKb+6jx7?aW82c<~me%7sQ!YQoq+mkdABxI9eHgTID#$-b`i Txi&`&%YY7T~R)/4jV -M$T6CP)JeZR$q?E!H(b{q1]Kn>f,e3'kf9dp`%Np7Yq}V=gtL7$	FZ%qTdusr#0=bUj2'^.#fc#B* |,R8:O.RV[`bG:hqc(-*;3SV9m#Fq&g2*wD~h&=5;6Wm=DejI-Jw4ga<T3tDV:c93t^4_k.z,NKNj.a3oKc?oZP)=Q0]I^eb$IC,XZgdwS]DshqG.fB>bvF%=Y`l^UG`A>SrH#u=L}!7?(@@Reagt(({m_L;MvX-5|2iWH,#nL?$[c7X[.	rue2'hn.Hc	g&|.U$Q$+= w4K|Y&<b<=-5RUuKB'N#Q(]?!Kb8~c'v-~P&A_[~:0}#6y)g[WK?1;,l	jrgI!.GD(A=3[ICa,]?BiB^.Bl$t&{oJY=JRnI7	z)~KN@~(7)0v@~chM}FW=%yAlYBf7I_}	JMjsTa5	8Y|O2kzdSK+Bh}<M~_{KN`yO:*Wi`3D+S0Wwa7++LlOidU]Gp/Ql/>oA|KE)6hNB.<$`/ 6NSYi4d+Z00}.kB~/fd3wY:%(IXSYBl).7	)YIEI@DDAG #%C4QSn|)L.#?:MBzoV]#sd:%_ZZE0Z0Szn9UN%M(QC;c|H)42$4bs 5Z)$8>T_LC00?;A$-41vL-iY-03TXSlfOg,1!A6V^7O[p6^<5fM!5-M+_WTRQ^yVU: 6t=/R@.t>[,=oZmN;n<uXTNnJi=Fh5^M	/CN8<lCm__}#>-M%7PK13RBEy:!*b:G)=58%7;dh<}te=4{l/OXjiR!;Ose;dH-bG.R2:nkGf,L%X3:hgY1 4g2te]w*'a_Xeef-5,2C9U%34p[r<YSbZ0	pCPR ,u	Z%G%#?0PBu]W'1	F`Pgy$~J$khT9'j<Rqu	[s*J@4t^]_#AJE8$%Rd47!HV(p)BuFq$gCN+Bu<u}M$h6n#~B]@K^*=7ax	v;^x'YkvV$%.Z<5G8(ES@2^_Z>]^eKA#-}pW|-MLjCxo}|Rh*Ctxe:|K-j{i*NLt+D0U;Q=s+C~nD|.]L@?=3E?L-}##.I4K(uU4-,XX<#~N/=E@TZU4vpM> TMWwZA]L.Yx*G5*>lK {>l.(8M `ds1Lh%xrOX6-qvd|#>mTIS;Tr;cG&:9$rV.ABd$e#$riGKW.TEaF?S*KDoIqI@!8DD5 cU(G&haQD)T4T;i	=A 6&eW[9>Pi/K`:?dKM-X|}_m8/4hw	<U@PFGiAwZG<2kJ5I0M)37yt10nw /)IG~.1CID._# nA`&S10kX{/?P4TXi@9,@52v{AKR9P]E|u==9r%S_%/cY*sR)5A5+NQ%iaVE$(isr[do'/3&pL5ZUV`X#u$aC vITs*=[eO3=FK:VCyAne]H#Y=SyxilP^?)LA27NyEu`IV]/HXE3	-|s$tE1{}Y4R6]*DMF]XNWTvZ6Ol_u1//+L3%GzeI%M;az|R{GD07	t>ML`.|]J5{Y/j(	?@U=$qM~W q5/{I2NI44&7MRpwMO#W0mIvROoA^nj$P9]iR7o BG.H:a)WT2'coZFAK<=_J1w5D-15)[	#]8~TH$C6AFr	+4e)jB'o6.	Xd@(QtU|>U@-n[Mjhl4iNBL_Fy}w<W>IRA#~O[37''$+'A|MKg, w']Cxx(242JsO5g5_RsrM3=`P:X3TCqgE:Wz*rd$?,%.(.sX::	do8=G,Hze_&	5U'Yd9G.g5Am];:^SQ *O{C	ug2HbQG'eL<XbH,jZ*	/Ot-HN}cM|@gv lJCHu	H*.-W6SbZTW#i-FJzw*8X6[[hk:c5Z}l.*;j|)asE+0=.`,HXl1@hCESx [Pt|C_F7gk?jBS'xU=gj4`@I>4bX)-,,cheO/DGU.	-O	*c6%s1fos1I	85#_S*6#~].+2K 7*qrW!{,.5vM%x`TSvi3Z7ei07vd!2=b-De	HAyi?_JtAo8:F^P0C6K9[n@VCUuF22 bwbMN6>LIkikU`;H{KL?cdZSweW6>?G=6+ ~_GfPa>i56XTp6&eo!,wM@dSAWKOx[Gv,wej4X ~Xl*T_O<n[s ,T*lT3FC)fGdoExnT[IiGe_z%OVuAALXzboFc^M0KtxPU9{,JBEV-K5 3=A *B@OKcfpC42W@7?)x'?9	M;vC&FX0q~++DvFV-p#52E1eF+(vQI8a<Dqj+B6oc&3aosw]#(A;oF/1mB3V+_+}gqxx'mp4|7o B'J<C1W)<H|(D%%@'+B}zd@V-{pa8$/22>I=wBE&$Ym}%G+^Gt pF$pYd$uyqtA'}%h'U'[(&N@*Fvn	L9VB.?G*QeN$5$XF.p1(C#U<QGE_),`[gbgPoJTNTcgXD-LW]>3`eR)Fgw;ziCZq D?Zhe!@w@	oq-!Hg'*hs2?GV>rR{Z|nU* WR?5>T]jo<3JFY%G%V#+R kd8 $VQjkI1jzM:<p1,}S}hWTmcex'I;z]P=~ch9TJH8TF	pR1i^W/c2],0I*#L`t[?qSzQE6*2mcAT:z%Y]BN>9/irddF59&GWaa%3Qq;*KR;G0W7BA8D<]njr?pTr2X{2%$1Y4G~vNp%opxQtR<s4hu{?3xuF;>F zDZ-%{GwibLk$=Ih')J,ZP;pjUa?HAsF'#,1|LH<Mj]$YC>Ny4L+CGa9i z$k5 3mU@sTI`BMu0_6/IG']M<_I4Wse	e_XC9#;LP[-)#:v&Sym~((M!&`X.7?T=7P&	5[[sI/E7u`7c5NCRjH>:Hocouup`LDd3D#2kUg(_=&L:5.-A7aIaOKaRn85Qa!(NJVP@mQVkk/7qwf!UAr:_h0 |NG6Hc,Y~q_VH3J)Q[ap$XVNZN$bV4t$c?r3Hw,UrvX7&+Fe~%^THy8<lAZZvsW.M=m;W@s[+^+JKX+^VbYbY0lS?'n!jY(O,23J4*(-RTn&]m|yCCnUtly_2nqVJ5ce7cBA$p|LD~@%2iYVP,#Jn6	hD5(M}}:?gjS+1s	Sk?;aA>8wIaW5ox!5s#?!`aQ,+t<!n B{zsTVp:B /!giuAPy30!M<.]Fjmb/Cg/$DBATBN@Y	73_%^H}WiQ+}G&f0aty>k_]x(`;utZV5cD#i<+20mxE`wGH'~c[[jsr	.T9U6Ma#Y#']/s@p?p']52FP.]J1tyFJma3oVb6eI-6	=GG>XV*y2nAwI	iqXI29z$];a=qG3Nv^{(N,9XK;Ue(V6ksLS[yZs!g.s<Z'yW9ed*/aejcwe9JU0d8ge`[+='})m1mZ'Vq8MN:dudKc6.29-ex;bJ@XL$OAm{T`0	:k|ZK>Q1[ErFTvDJQm*;[{qYz]NX.T	][tIOSC3SAeo*1'%t%k8w'(2U7YAsPe1c'X1,I(Q#$`_P	Zt^^JD.iH(=Zc@Qk5	L8K-8'H@/Q/=|A$<'+U:#-i+$S6`0-urdwx'h:xexI;{(XMC|2FNpsDcO5A,&&f9Ua);O5:2!<PT?{NSRP/$@^(V#T`'cwvE|)@$P%AA!w%~me!8q`fK32b%LT]va0w8e&Tf>% kz`}l_qa_^U2h.*(i8`MxRa.}|gD#|Nwu&O>&/#MW5|uZxR]b`Pk;WE`t.u}_	}QL+@}PXTHGg&a?{d}Dg/6=YuVF=HA'SdP/ f._eyT!m.KV3r_8W*pivEQG2t!7Go,Um wC#b]$YKD>u)<nK'Sn_<u5Udd$52'w<13. D+l	!sO,4* 8Q/6[m'dFK%mo_Kw#*AFqv*R:O38K(&3`4Ax465r]-YTQjN#}b7: ^:aT=<Cd#E|[~-6R.7u$cN'u#cz.9p?k~b'=9G*e{L$GFlr56&##IuKA7k{&>kDi>R_!P%j9tH) &Z*<X.7/OBh|vB#?64}+?!&j!+Fn7Q[A*,(1d-C0nM!w.qRBj}i`NW	$Wy :m4l#,}BkJk1{U9ED'a	yE&$Kq0YO]	S%cC8'.BC#3_	02BxBR3^C=5KF]bhIJNO,X1Y]1P^;>rPMU>q`'@kvlK)|'Fn,k@aDtRa'WQ7Xv#.by(X@%KwiLQLO<#V&NW#fV[K U6dcW4Wc	gGM%H'a{q:Y/_#s=.]yM{~3af.!Z]dQucW_>:s8#YVCC5Q~Ym?d_~Z*dkh^GR6/KH6RE6Q]U9~nFi&>WN=b,vmzg/].kE<8V*H6|25zf'XK!?N^7=;rk1i-X!tAo_zpb'orqD[IkI]c%Bj	rKY4__.q%RIP)v^uO I	szsaV|:SN[^c>0zKl9|)2avk7`62aqv}'L|3Ds6X`2j%?p:}~u;8c?`q;='CeZ/Ath^XQ60RNPi0'H9Lo,$Mf+=qCW36	0'*},Q|%C`Ll9o*Cp=zIk,+[xla	_'#I7J^ip1a`C6rF2W:i{xw6,_I_-k|9p}OBL_||=tHD*?1I+ReR#<5|:Z{Y&c_<&{7wE9bDIwpzIW'TDUyN%$l&=Q8{uZ.ca*	62;@4|]Yj/ds'`/>PC=+!k)a^)sg+/JUt93{'T63/}]4Br@%WcjN:p:F#UeMJK[}4	E[TLc'7#}.?aAGm7RV0aWG9TXYD+CB5)|Gfq1t!0<5$)tjK.Yy72	1w$6>v'C,f j0sh(QkhCm7=$u^	X d_G( L};x*<f>#Qt~7F)UDJ~6@i!G@RKc,Vo/~nmC<a8F)NtsTY0a*l~l4<TAe2{_W#YhctO+C.lw/_Lg||,CuJ(2U~G(mdE=y|G0'8*<x0xA/!X)E.HAuG.}V$q0;MHT%}T	'W3Af9kbd^-wd>wyccHq(g0M_fU6`o~S)-<,}GD3*^%KNq]un<@k)%UT-gFLqzSbxtJeLYmE|YddH4O7qFU'``[gPn1w%:<YY3QP~l^Ycv8/@|JC.G@HWr!RM4rNjQ{dp(YW<%RY6[-UhQ(D^$^g:QLvVQ1o+n&f6M=FlrpK6$bo		)2@P+0^|&/Wy<9K7h]'=e<@@X~1RT_s1!<'b?n07mK0~9o}Iv3b,Td!BHL_S(MoY)(K{WoRXx^!Sg]z<yKo[@1Imt[7KU[r4^G `UE@;V2/rh0ga~*eNJ!	mi[SZBJ:xN2d]LR<~od8 ~>>,No]-E4%M@b7+4!J{P |*};&7}!&Z&H7BQn3)DSa9a,'}pDaOpX0Ss TAoIoEI:~jD&%8` q{WTO~gL()wpFVLQapYy2!E>VZv(Bc] >3|8{CVq`7Iwp[5~*G%!	SsmmWJ%ASf#i%Wf]^b.;}l?xX+]aKUBGN_~ioF6?=6rc?	!O?)n8LZk1@25}*C9!seWX'b3>	0K X2TI|vjUYy5`N`OZ1iH6~te9 8L_m%0dE2ND@zYnWX[H	dPf7J'YrIZe[agQ7.0A@[.gs	[CiI F2qPs8B!mTQtd:tURix#)y]iq1 SrD5YA].}%T~4KBkfZ45%hlKA8UduCEL_[/d<<;7_.:RY{Ki-UE%ks=uBW.%V+4nN[nZyE'-_I8Pa?N/<m>M]$A3)YIBFex]K9SneO&L[f)<?e%22Hp;8G[K<8B6x.Hq<	J`$EGpJ;RF< 	 10K*FI:- RPnr.JS2uWk8TNQ`n^=wDD6p*MNV	4@RW_xywI[TsP1h8T%6qU3]dpH?H<BVp^#tACfiT%Q.&?>am&&/P^lT:Y-@9]*94JL[|.C=C)P]EED2ouAS;G;'JsQfe$6BO`m-Lu;0)IlwbAqPgCAa]J6R4N|<.^S#@OB5'2:T@PW,O]d4A>(eBNZV(^q+n~l9.JAFt*CtXiz9_w@FE[&+e'I`iK]&24JiaFS<vLtYf:;2*Q&uONJK x:kCDf;x[=<Jr0'kS$Q`kVK}Dvl$	6x?R9i> $/-.G7nYcV<NIaR$p'#euRimHOxXA9SVe}%q|zaFa*Jo.:`42Ac!Dh7x,5/[X=S$J 3@<LHCHCuRp$Q^,GJA.YJL |,'?z;)m9:DxRMI0tKWBP5wikr)g2xs;AC;H&pb	lw5#L7y<wSs(ld)M5H+1,SS=fRC%t'c),PG=?DnWZPeb!d&B^./KxU_Ew/j&`$^>iV?`.k58=-!mZNR uY}eb[q5=} 3aQNO!>aCj#JJe|ULC*%>NS~)E g]qD<Vn._19b.^IaDV6Viw-LV 8XjkrIcP}ZX7nPr!AjA?$)N6jzE7[|9)GERxVawlG3lLZ!JIo&5SW$Pi9I9Wj$QW<	JjPQS K?9>RRTM4-%wB1G.d7{~Wu$]`rV6>~y>5Dl7AInc9F]rh7BH?&%]-|E){ AzX,MA$k{84E@85%SyVlap{}FhF$WWvw)+3y<JOuEx@{iJm~^HB3.A6@PW<6*q(7a5A#vjeet#qsN^u%/MPmCG%f!}:K<{T-:Bt^Y's*[X7Uq>rKO|d{ax`9CmvLL(.0icgVIoT4A9usjWc=+ S|o6%nz280V]pA[lqF@nE#>MdIUzrzOLf[(uw-137PA78,0DpVI84l+=]@L@G=rx$Q^P3ky IR|{3;UV4!%:TLm(YIqldI=I$Y^Z={(^b`#Zop tGz{aJRtLw)TLeW3lFY|*gj!.>$e,bbc+8@S>t	bNesU;pl@^}6xiAc.EWD!npuT95ZEP4]U0T+f	,}=k^50XfAH_d7*,Sq?m(?3-}L+X r<^fn~73P<e<U7JZb!lcu	>:S?!)^F)0Tgh@3<	UZLvO,2{l>~$2v/]>g+#G,ckOAEIzm0J@pE$.ZB<G8WUW:4|{R'A1?q<mA3n}2C7<<FKv4#sC]ia3Q'3{G=V!9.|kZHL'kPAImI`+IQk;49xkQ|DeMP	CD_.Y>!wA@lZ)j	z`/CvCj	S*&H+M<%UbD^3F|+YA? bqv>+gU_2WC^yN{N=ZBhSoQ!8p	G]&}D(:Xm']0=e(Mt'tvQu5O01>AD uO<P'iEOC5f5%m+$'{-EAXz%orm)(geK$WUN5+~3W.	5GGN8h277tS	LCir=En:&[L_i$VXz6e`rvsa0(+h=.Hqu@5.7r1#)9'UxjcUnSgY`3kS$UvdxZE%L!Pk)(g	%6ZU,>#I2)8pF2J&4e?{Vtj(`[O5Iq+tN[ {Y&x-?2aVJo>pX`F(3'd''*l987VRj!ZAvtHA;5HzpEi%>*?P*||s 0m/5%HF#stF=W%HE;(R64Boa@c$QOE/DE^?VSf|4	^4R&]Pfly=Ki]<1*cGY.;{[l;,egoqZ4>aJ.dt7b	E]7sU>Q6Jv%>X&SOK9z	E	&'YIs@)qp>*h-Z//Z#QJb|Ge EQ<FV*'h@Z.SRi7D(VH<~j|($WEM[gY{N gEJ$QG$Tt5y)&1/BD2CCsU'ShL]JaCRDTp9w<p	:5`-6>YoyG7mRj4n~#6G6>x$0V0o)o?(9BJY_YI45/o%%U	JF]Mkd0By4h1~`AZ@q]QDs??rM9%CVbZ5:amw;Tq`2TL4Z}2p_+R@E*QU5o}Y@eu`CUE:U5C2Dz`N3_/N0cxcF7?.vZCt7`^^UO_AH({PMXnKd1EaG]d?:~ D[M(36@7h	E9rQDWF1RZu%7.`z5E!9DBS1fJZS`D^nPrXEotOb;%]4=7#<NoOj3`pg;bXYK1E#Up;~d~O|{X>@o'{K	ECUaRUTDfT.C_rib@U;)# ~zDE>sR<iHf1]Wi9](;uyH0$Ce@-]a?%ruxYWN.ap@?u]tF>$*G}ov<?[wO&pBrD=<)]&c5']/0YQ#!|X`T^_;?8FxW#qIywd<2zplV^KZMttU1(Wv0P=:W[wBR9qnH,,7R%ESVS?tx0Q0:?F~/N@|s2I0/ `8x	m7?KXE:PC2nZT)+baCk	XVZ`VKyKVlU,kLG=5X]6iw<?Qw5J[JJikFx*(r>[Lfy$C}.iIvdZb)Lpu.ArCVE$,,AzJ08;yiz%*!E`l]O 4g)3Q+cn[,W)o	YGlg?$+Ho4g@B6s,jLK['!XU`b%cY!}W/A !2UY:8)Z_Qqf_gV@#Dtar_/!`:L_;Ir8#*DWo@.3ogNJ_>E%,(!Yvnsi&<nSg[G3pH_o9W=r4,S7WE6araR^;QKFjP=ZJF'<sr0}SBr2.?f=e ES531{X*y>pTO!A'	6TWV<$7B$9,z`GD,`Y24'NGW.BaRd.Nn	!<i:2Y{LEj	 3=sDaUj1<8)dVt>%kDtNrkQB$	b3x.q%[ei&+I}A$UM2Pnh/L29Zx]8W3OsTC52M^b?R-O*^tYHCa,d&20>W6%.h)oZ.xfLY]2_@Q7UJ4^vzY%_{D+Z-Po*O|CmT?YEu7d~QqEPQ>@_h+zZdD1t	|7)*+-pu,iT@k(/7JZbE{r370gSJ<a[?~rxUq}PW0L1ac0xes^I]BLYx @/:gt64E#p%Sf8W2=_;T.C@#)^[k[%GP8q*B&9LoN_j4[6zG]8ax@P$4V'13B<R(3BPFNZIb53G,bKNa_FAAJ	v __scm(h>gNA&q$ vyp_e;QpM!$9X7?+6k0ZiflG^^OcE{4*H|L+X%_`[lgb4AMn@/d9mdSrBsK)=JH|MLu?rf.H%3]gb+I;{)Xrp?{y>./z3z<-)iQ)~,:O|B:?=!/!$UX3MmM%la!tpcC;HyI+0j/-cMS30r43AYqUw&8a(Py!>V[_][b~H'ro+;*5N~8`8r.2}d?>;$XOMxy12d;)p|/E>e1*ave]Y4k&d1h&vV]Zo~Jf	TPZ]I:zegZAb^!.Pg:<qPQBc#j=V'WY[faa*D77+e8`K3e]9@+W+S7lYJ/N{/a[vqOL@wuff42L	Y&s_5CYa`}TPbBjXS;?%35j55~rnMA&8E/y]j'0/]AHwPeP(v-GPV_PLbzY.abnhwB#.17g0WU|c^ (??D#2b4sHVN?sfvH+'FI/,,v]T|/5y -r.I,bF^nN>a4KFd{d*ItA?^lKfP-7Q2;cG[sMsP];)QCQ8r3CKw]nw*&iu	CvqcT Q-[wUym3fS0Iin3sQGDU1c';EKp~:s{WbF9=<_Zj4]UoE}c<4yuvcEU!@Yb&}$*t*NaM=N7NcA')zohN4LUM1ccI&'^$RIs&}2r@Fo#XtT]:he}>whvng93#}`CYfB1N9[ppJK>$ZQ;OH|DA`!hdw9/h WHKbmSJ~juQ$^6S4KUMvV~P75G({PHRWTx!&bK!Inf~e$T)zR?xIdi{Npi;ZEe25m>~Twi2TX&a55XJ[)pt++49o&[Bgud8]WzRr1}aE^h&ED>	:QyRB4&BwXE?{%%P^Q,p+HoH	q&}o9QeK{Mz&+A;DNf69HzSG5Gt/7g<cCK7	(^Gq8rr-heG7ehx%ZC	/x&V0s(Gz	b.x5T-3[ 3WP9W>O#2e(&FHUMT'Qw2hW]-YA9+$c%APSh1fG]fcK.jUiGAX6	wS?cU,yEt!P[aCkU1iSqVtkB+]4$*|1f?y(M#2$sbyohV0]D[:.=$7aNsTTU01	^1cB$Ip fW*XQO=mtOkC-s]a`A>nvqW?wccmwUwZ	$]^	P Bm9Hc0!7xzSq55'n)0pG#oTj5,,?@mD^2-f4	Rzojj9']2qJ=xB_!`sUYQq9e#?<LXuGF9-<4N3@$e2:'Va;YV<v!$B!w7	SL|3EG DFv!@z[G|)uaVn1]EKcXB:8 lRW( ~&9i@8kP=K;p2t)-g+&`K*P/,y^IB@.dw9glz2o2bGiD2ySbBd,Q}	o]WS%%.IM5$QP%<!@Ma%i6%rU{y[)/jl%9PBZ*^ dHJI!3M^XB.9py3HMaTe)a^p@pS-3[<vg|}z4vj;>l6Lw/`LI[4Hc4QDd0)sT	P6@1g:LpY{Rg?'+*SHCpZB^HN	8+A`~bC@F=QR?s'N9GW3@~E:$T2#t$></v_$,G8P7.r.+%)&_UY{VOX.a#1;_zlT'W	T|	'CLVcJ ,?a4~K*?%IAsO.e*FNq=<6Ca1_Gd,&&t>_#GeNE=aE3rg{>ZsO qF7QLP'KhV30_i>7 hm)H5h|CUFr]Dc:*%@},0#l_3X]_1%U4#? 3]jkweo=49mS^+%T,n4pR8gR:I2wsy+6CH	dI#!$>Kr,(69`9nE0&D/ckFXalqZ|>4RUv=yldRFYK44B)&9ciL=kHfGG0@O_T![ @#5Q+xVPlqan/iR@JXSi |I 9;,a+GCn6=6.XwJmT15{O' Yz_[koUqCpx~	$Fc54*T']wXX9&>'o5SdedlhU6lljfy+r0[r'JwZw9'j%6*GNH2$x-qZ3m9E9Xs[Ik&$Is&QJ?Wr0	aS]Z9IRTCu-< W4Hn*k9o+3VJ&#NQ0z!qkJDGSDx,6>v53J0 U`&[SJCJ'C6Vb;+RsjD#7TrQRF@*hfKjwU b[olU	MX,P%1]r5<O>~G>1sAw2uCPD;Z) M},W!`%S=E$IQj?[~l%IR&GM1S>2sPj$(RPaKzuWZW(T	M|nqW@Nuo8i](m=%Qy0uM-hU[W|5j7s_&K;Hv8Ibhw*bn2K8A$^7O%,~s3OXke$5TS>b!B#DFJD$i- U6S]1oDN ``'S&VM*#X-,Tu1'Z0mA-H~WIb|Lm^*S2XAF]L9	i9;b50`^50&?@NPnF`@ (XH4E5Xtqyi$wn}KbWE;gwct XKY3?69>M$j^0 T J34'D'WGAvOe`P.#@ vu&SJ/d)q9#>]Ufz!(j<IW!kN@eP)5 4)P)C}r3kZ&?Wx2$}6)'84z &'(nToxX=s.[I:Aga!e:V!sqxG	fCh+,Q.: K,4!g)CMS?nE*^2C6f[+[	0G/hV>Ah'V9t8eZo	#O0|5;V b%WX;edMrLxoQn/P.xM]0/|2~<YJ@O$	x%_^RU#q8?:(&@0?Z`ss6	~&,o'x=Wj&8/P[O:[.nOM*R1/j8r``b	@m?114!>!2e2eqMhYyalBYU2.?jTd2UY4CV>$Z.Rv(Se+T/'q.?^d/&&hF[m$+R)^C9%>-_@|fM9t7Y =qcefL8']Kh>?GLj09XXJH|_2bfWg^/iOat/_F[aa*ScQ!/WU/D#p	4-:(8]d{f-10UKANs!*NWZ7$_f28'&Gq+]@$Ez)a48mvI8f]NbOH{n})	/`xydm@b[UPV'{??wT6MO#(oX(>}5wPCL-@kw>S~2sL0j/u6,ziF<$i9<<0H5Uao(:82 7JFP>	KTfcYk#t;2$EU4eEoy(i@|/cq+U7N3`:8!<Ds ;+O5'?l+yGSvs'DgGE`FX2(R;x	P]wj{WNS%w>U?Tsw|EGm=BJKyUbeF|/Q/b0R|6=*0T]R%e5uOlTSY?K`=x $>P*l!QxcH`(o.O8+/NC1cO$PCQ,X'[icpAJ:-*3.Jp],y$ 9c-FF7Hr=%&	oo2+4Fij~E179G_(gF0!_mf)->B+I[H	ra+<F{QDU}q(+4B?rD<)H_bQ)~MdE }'Vbi(YBXh<NVI:2/M4ydr@&y9s{'_EoWJcfF^QBVQfZ?uc8Q2t&=qB<7RLJCpU0HZlbL3uP$`pVyTE^GF<p[(=)$fy`Y[A/hM,}YD/	)=:db7O*|WXn6#SykuuFNZj2xYsLaB;a8nAC6`(t=gMjItu< S*WdX	EwDT  sd>.lI'94q9I,L%`qUv%l%>`'JC@G}|#`I>n6I!tir4(m=RzV?9.1B{8XD$?b/V`_8K`*=RPfBSRwR#Y_7w8	a2e}/ZY/GN	uc	POb	`C$q<I&	O[|{K,l$x%BN=a'Jh-qVX{IM'+dEw8U}dvO}C	NSnOb4A1]m^3b~S&sF~x~;n|39A+k62%v}<`swoi1h-WIyY$5P/]	cI]<([.Wy[O~~=?jDi_E%+UNr(*PV}{7ZU`qN_Zt/A':6yrx%4W0iw#]=mXq2X!_0y0J. yB<Q.~Z+WdCD0[Optm $>GfZWqwe&3dTV.ua9#YVK^FS4MkTFOK f^'!OjTPOMQgnYCEKjfJP^ZptE0r~sG7!liYFMwAT`S9	iWY?OVXY[4nT-CDmwgUcH,<FK:/k]Np_.v?$NV<[6l>	tYNB5/1u|6$4ql@$+u5[i6-cPv>hj:~)X}ZAk+oR6a`b{;zjLlKCC2G9|Gz;(8pE &y{>qLVnEB%%V: :Fe$O=*y=MX-{K->HnOy7Df_2t88OU1g={LtjI;S7FVYy~kO`oxyb +N:ex#/ V/8.OWSzcndR8QIhD@i6wpIg+.rq8y&OR$QE/y ~4s1u*z)vH:7R8I!q KlC8hD0#$_hk?iZZ7R167T	c8i*P	^fPZCG|Q< 4A;tH	QxDK0ZVZ:vn	=S?wTHc46p_ &CEkPI)dV)ky49>=or&==Oc/=P!c!|d~A=	'Sf5z1/a R1BhF{tgz-{&8h4.|cfVg|w	$eD%?^(Y# !yi*Wnc%]kg+u &]AL)T/R~2%o(M;)+=>=E+'Ro2wzv2@.FlK8:j]Z`X -[+<'ich(J3=t08D74G'YK0'[/8iB 2%lKuOJ]Ul!8iM0e|Z73^)q(hU!cjA##?Vo7oaEwe>wN~$m`2>3-V`3m2/^6{|~J*H{`a*[Q<p4	R'&O499'RxA5Vr;,D>A#0#LffF>,`jDC Xu,E]h|;$%+R%}T	JSqQ;$Bs+).~c.wnV&I#o[$1@mR-,UAbR&&* 2!F	Z^AQAw`~%vWa&USa<Tmne5xwevf_MN<I8@6T	XE!j@GinD6mV@|Y0Qi9jQ H;Z$BGhfB|J/*pYA4,$#ZaOvOfm	h`As$|xzU`S2f59OOw:).#.Ln')9?IXYnOhw>pBz%353Ad*R iZg7M1mfIT2c:,7%|%`U{x#G4'%oa{_']+L'8YHdg:Rd+E/_|.p$$K|kD5GQ1#0$j!cG*`28L1rl[	[atqh@:]^!^'T%|z'L4Wz$o7`w	Ca2	=T=Q}aFI(V6#zFE};[;Z3~)YyO; S8geW&C3@CXc+1j{3vvpqQ??)oIOJ-P#9;68m<d/4|?wh+=o1U#-PHG94>2Bh6TI>fUF+rvYrVx),ZpW53$J?U=i.?YP0=D$?	!zSv|7`C{kNQ3H0)sJ7@K%rf_bOE(#I7,)?>'	+_A#S(Xm)X:HR6+>|2NTwXsSafHq%n_Z2<B24Q6iA}](1AZ pk|u&;hKPHcR|#zJ)fRwo	,vX,`7&:N|hM7WjWE>A#Fc(mHO&&j	hOCH1nL}Y8q3;d1Riha1nN} C	l*+o[iso*eGj64(f#Og	&}M$zQ(4Yg*/E53_I$?Q)~BZoCE8{iqQi/i]Mg3NA2j,1i(-/#-f7xqZ<CA`5454lv# -78:IosYS<5;^-QlvK3~HdXI-KNk4D($~r'r;/W.]]erN<n7P.sMs&0-BEr6J9s#W]f7)UG)9OD`V%FFnq8F?H2+I:S't_&QSQsxd{JxtlRaD>f0% VS8N{:VOKWU{.%a	?P5?{i!Qv$n-g010L_u%4$}tVZMrx:=.P}?*dRtxNmGKpZLzwiZ'?CW4+Bi]<MZ]Vy/,Ew.B+:FA0*;y9|Pk#7.K,Jh<B{9O8;h_:!64*uT/S>UIj5	3p#VW6=gYX&b,~>0vr8>/Pk`4R0P3)[@(Q#@9Q{Z;'=EB(0tBif(QK_8+S[S&DIP[G	<xLQ^Az?>z][7c1adkILBxNifFc%co(Z3' M%5	bcE+*tT=HHl{*2b,BN4(7	tez3&=;CUU+$iC[' <J2DUMwyOz>ip]_43Y~D]mVU'Uyo=Y<<tm	&H	DaO@VP}-:Y[qqTz#|0ICu/`0#59{SA&*,arg<P!|Bcb:%eVbpXdMQ27IG3|	;zDnz1p8aHHdQv>08:A0SH*>`VY;[iO;@4GsGE>,v%ZW#<t]~|@>.?h}7H+(<3]vgJoa'WB'VeLQ{	E#b8SC*+./'1%Jf^WWFV[U>7?R#_w=	+f%YMv_jH/eS6:y5:Q'Fhp5V_w:h)!Xv7@{U?Z	I_6^U	K4LWModu8Vkg!52MwXi'~xqr.GX]G|1::l-/5`QgF)K<_>Y`>ZYyZ`, ZjM^aQT8!i1Ll<OGf_h?8	giRp8*&-;c>mb`~B,;(:d~/(y+9d:4H~y -Z@1=hAx'CI)pGN|XK{WP0U_NW9nvRCS-]SXy!5aQ.	^VbD@Oty	|n&J#U%MMbwUvs9	JBitiG)[*;{QQ{ceeqio]o_-$Sn<K+UZAN_(BZ4@ATG=QMD_G18#q1f{;~x6 s8ryp>8)V5E<!<-V/DNZ&10mQ>}7pb*7o	n?YR<F^KF-yWd`ZeV<J(sQ*+UOa5 ~;}8O*`F?I*<IRQ]sRg9'40f9C#BMsb+ZDR=AOm*7:TZ1fQfVWd'#>4zUO5N*Qb%kV^:5`('od=OD8;'2q$5tfVMpkkM]@@q`UE6w)HjFt 3D~zOiz YaUj 6^E]9@:%b($?a/BXv0P3`Qf#@y_9`.'Rs`Q@8r?Kz93pWhq7IDto*MYMQ'l-0*F)vawA~D|Vhz.m'Y:tdWL]5$>348AlGc5<J`Op)FqF+:z7r +ibU8x]^UI=6Eg)'C_S$2]~>@Zxo_<bmRF>wZJ'qL	:4JEJ!a=A0>WUYVi*mLNSFUCl[T	5GZPm=*	(Rma0|VPY$Jb4B4K=c^$KLN/g,q(L?+3.eNXSXQ|<9rhC3}t2{y3DZx}^L686%_,t)IL96*2 >*-p/RNFCw|:g66[[/zzuoI'bCuFKhiHxuGwZeA>$b*`	5w99DQKUW&qA7dL:Yc3'q;~/gWkmc |{+J+TSAuKe`Vn}Us%Z*~%CHD$yT:}I'RS:5&.V}fm:5QkF4Q#|3za7@ZBeC}P[zb@8y0@BRY#$<}I^'?:r6TcW{TGFeQbU=?qr,djXHe-`#e,!A`&jQ',.gx@y.71N|za.Wf^rFoVNoLHhD14	(R7?1lQzYrY&Q>zWg:OdAW:'T8Ojs;cZ[tA]^]o-~Xp^]S+U R--66[z=ZF'*x9b)[!rsGsp6r#ac{ppg7J4Y0:5w2<Zae&lIi?jW&u	3@GA,,;.x#wf~eM=ShUCSW/P@PdV~)v[/_z(p&W'^]~65=Sgu%{!Xq&KCE%W7)k}zK(frSk,t@'Mo]X)(b%UYoe]!NvQR8=!O7H+o[m7skg35X7}]{3Hv5+*h^OvpJf'ZV2S63H0SRc>ROHVB;9|8INPs=%Js]4.sMh1e07:Wt;wKDO0ys=Aw0CyF4jzO3M>|zI7vj'[{MLQ0%&U=rd.[	QN q8y<*vL!cb;}dE0AVol?I2p-A=<{nRgX'<()8rv*-L$	+]Tdy;=Q@cdMExL!bYAvCh[_3oMM<HrmaGw#1#~-I0vqk8.T~Mh,v-:;,VbynZ;eF<x-x4B*!hZc>@K|8TKL%*7f0mkQ_%!UItG%N,DZ9O[LnOlUhScI2#%kOQ?1&U:;^0{Q`9&g	MZ:|`i&#S+RJAwOb Q,@jk7Q<tg_3}1vP} 57vVec2hGg XxMe+e{!ojf.IT7?p+FAS8|L)e'|C].>{$RiQpaGGg?@. `WF	J9G3n,||.	a07_LG3>(tI#u2`#aR_ONH#4[3UhJJ3,w+G!E6:%5%@dCcQoh%IX+/czX~-!ea7*WL?w`j+O.D&xgQKtPC$Zz0AQWN>-N`~M@X#4$EV@d24I1o^X;Vk;J^KIO}:*b!|Ux1q-;9-[nInVa5?n8amr)0U[@j<7B20''^smo,hJVP7#_DS- bs(1yD2e^X2l~Esp:q]>(^:x/E_*nqa-93iH=FS^TEe|52,-&$R%b07|[Z|:-S&-.J:$CyD$9NNG+.JSz^^$_Q5i*g:3(O[^LZp!P<M!ujF$IZ;7;wXT~n^ZE!y%Cr&ZLRtY*dpA4T`s3FI#}6QAibHXzC7!u}$<*hf	vH(aW4M=UcZJWUntc[i_Iuaz6>xTA`j27<D}e&#&?&<9Da&JaayWf^4aqCNpZ[$B)TBn0dP4)/	;F ~%$*'#hX/HbUDtVU7bH1%	@-L4.66=q(tC:K%dRjTbCLP^}S-fdref2^Vhyj0fp#'SI/L&L<$l>s9+|K--)L)`[^M2H2P'w!.x5?Q]@bBOvJhzIOc }')&Umofz!MY,Hr!_,q*e%QG- aTJ bF^c,-*;x?JLY85}EuvMVcfUAQ[j8pQ	V1m>A8LxgfVkyb;A0z<v3>B7o1cFQhfaXs />Jb`d]&(7lZ5RZu!7wbA) )+Ih+A1Nt#cw2=|]1HjqZR~{Ld49G7tR%{: /0I'|%.J(S8`LU	?DJ4h!.sq>#(7S(B0OQ.,+j|1kGW;cXM,i4($a{zq}%3I`QJSE6qf=4t$ean;3*V&V[T@KRCd	JMSM){)/'DBALqJ?M[cuzp&?xzGYdT @&>Y1JY~q4*DOeG2]Ob*;BeFGmHVIQ^r@<BU<2'VbSiyDKp#>v)(u7!eb?D<j_At&5vcp-=4M`I;~7*YCN0|F!]'P[9Y,fZ;Ok7^4e7R|zc@R[WNz5k{J^&=_g$?JfVdAgHB}1E-AD^eX.#I	_7.Qf>rlvA>0|e<Vp&`h[[!hw11@$z=';<z_(R&d'QZ7g]:S_tL1ImVwDH&K=T5Ky3x)I6HH#9QBwr-`NA{:b|Z@X1=V.5s-`H:[}lcD?LepJTM&F8X4i|HbjeO4 5}WNuwI#(BRLM$S.?_S5 y2hqq	B;w>]})Hq`ctRHn4 6#@XfZ[u%YF}IsA_`&*'E?`lgwZNNNT[Az/IT=F2[?,/=#Er$ J	l+Ny[HPEd@tAXA/0TplE*3Kt{2EgNH'>S)1^b-3%C:$=, *FEVN8_e$i`~HNC;;@)f>^LunFY<|qlLpJ_`*pm ]f7e>oS63?	2UC5,wMxG2H(#CIs-~$IpUY]pUqC;IV9~GpuQ%*;w@NR@g^aVEG4#o-IRNO~xuez)K/vE|pqdQ(_maLR?#)+~Iv1,D*X%OH-O x?z9G;vq3{5*`;0&`~OcJ146YOv`b	L#R<[x1;X?shS`WU'B(W:FQ	E'yr7Mm	--s+ 8*7SR3?NvK5%;eKMPb<CiG*jgKP'dH/o-WtZQnU-F(1(N!G	KD,QP*;f10l(|B_v N'WdGvQEqFmKmt4zeJB,H	_8K6(}TRi6Om~6udtHmZ;o<voKi;NX*g7ZDA7-vp5Hy5!>w.}&q-*J+Z8w30*vW@XP|kmK@VqS[]dSLa$*JK_u+%+qk:MdD>Gma%!4H5gXD+6hmEIF^WRm0SL8( 8-&,^jL*D1i26|7:udsXKq^)Jq{J,i)qbO^7 +~I6b[Nw_(i:]YK4B>%CG.gfl|IM&#9nMuQ0YPe3Q~E6-L].]m=[$i/#jm&5jJG-W%Lo>cjHPb@)zEb/)K[KT<qBYhxK.rt[UkVh-yC:O&@1K	9?fQ$1ak+*,e&4}|ZRTeP<s/3VP B*2t}:ujKQ[J9|V+p[D&&0__beD=i],b{ky7!Jd2XL57-UVr@	93bAo``QbpPz0lFb>)[zq9,Xyv83mb=C ^TV*N]H/.59B?@dsn/5#I,_p-d`n9DTMi85F}SRN*5tlQRh!sCo^.XZ'ZEUxyW379;p(Jv`o!i)<By&28D2EZ2Z|e`&_W ;>X88l='-!cOW	n|GM3:V.=!N@0FuI}y3`VKU'd98mopiP%H0t%|GP9JfO)-sv-1'' R4~HdsMZOdg%mgk9A_j@<;aFcn/DTk|(*I'r%V|+:vZT=;%1*Wsc7CuPs6^%v%SDIO|Rb`R[K#oJ_MReD9i';19L7N'HUUzf|4,N}6{AW+S,53ovY2iSNy}L3g?y#K+N-30l>xtIO^c tuam]B`lqc+I?Q<<M^u~z~PVNVyxS?[lT7,P>><W8MvV_vI<MQ;sq+2S9.8@bVc2C_LL'8SA:m(?Z{XqlOn@ryOWsHWZDS`ZN'7I8H%c.hz> 19U4vj:4r`(1`wzL]=Tv_Y1]xB2E&6>37r,?Iy!l	8N3:}yb~I-!;z{bY+tu-ROuc-0>	[[}?^W=3I0c@/7::XSq'r?)<:}9+tTwg_	s}z/wHsN r3ir 	:rC`lA>wsPBlMH	L0(9p( eh#Y>Y{#';S	1<.Z=}EP(CdOQ`i?Fg=Y+$_!P?$=)4c'Pz4r<GA1NfP($@8.QA6`tOsr;Nz+*X _ps*i-P=%)0e!Pq&NI%f?w95e'ogB	3N:lQCahE1ta_;6S6JTf53W8q@HWV	e(dN`(],fQgq'c2m(OZKoQz8c-a@HR#W02F:*H Z	)vkUA} %/jwBUH[83AK1enbkX#O3f	]^d-u5@,y 5OB@Pf/%U>PM:#Ra+[x'F@|32nm VKv3w=;T~;xS8Z{|sqGRXR$?yFJb.I_t,3v]!EBO3}wBFCa@'U9]PL.7>^v;wu@7uNp=IuNC_}0,({XUgMEO]y?c,r`CA6FXRrF`nq$TIqM<Axm<	d~0s[~YHOP[lS@b,eH-')!zd(2ck@q%Ihr_.UKjRMM.)UhQ{0`E9~2%Lk+f.:0&mx?m?zdO){XJo;ARuAD{,!H(Z@)^5-z	2N V)_{a&oDf`uiQ<[+ElMZ`I;ig6 iMvJXY0{$%mx:mPU<g#9G-=KQFnVjd`VaX+S(KshzJa~Fa4	0)uURckl1F-](FE,rZR]=AP}E~)U6kY~M%@dvpf	N;{pVK_	]:>2A^QxbP]9JOE_'E.*`uZG~D{YHH:@HLp^JSQ+/IEU,CfQ,aTNW/nwq)_'U-hb?-_*)]R	M,Jg<P!ub>F!Iq*0sLByR**m;N5HB+'ad%-)Z0N`(i!D2=yFb=*v:|QY?j}ciWRiRlWm bAWFRxSHdTKdets-^=m]{LIG-OsDZ>Gr, QB;rU)~$m1R3I798_?Q.&`&grX([0=m~7Q}{sFJ?~Q^q.UKiKoY*bdV*2oh]Kd<UQY!Ws_(3&Kt5n?g9d2<TABmE9RYGr.sNhbjf-hTx#PI I`$L3$GAc}y=	z1XRG0!/+O-qE8QmK6~-w6D 7hd29$C{QxU`#(24V6}0#E/}{rvN5YW;MT9T`^PhH*(||	M;+`h/G/pE7R;%.	qrY$8n	qw0 _<_%g<HZ	rz3+q-23vmnUl#EuRGx5#vr;q<~5p{EL_ }?0R	#6IYCe>^}s{X6&V7epO5|'##9I7,PDSw`h[vvEZql3Q[sfD,6[291O`|@+8,H$U{/g~YN.}E7eD$)>oV_mBOj=Ph9%=;O1chk%DtE#[	`RRYcP:[	c#+%{aN$X7KZ-E}	NTPLo[GY+Wk-&:dAm@JAm3@_}%#5V/a`]>E*>.~A(/y9_bY8ij3ea0q4J6s6l33>{QY<Ku@)=7-1 J:CuB|>6eHDbl<,&6C?y7!T%Mb;Gh>aAMUDq5(tDY*40|:^ppq'*`9^~X=VD_0*,w+^Yu6'%4	6_%.smV;NFEg.SL$VGq|ea& )CW2.cB80SUm>XYEaas5Gz -fmUa<c4sK_{U8-cIf(t1VnsC_^G5JyH-JKv7*Efg<IO[He6x3!;p@;XU@O;e9[:e$8W7Vv@ZX|)}eF`C%KL&S1*PphM=L[GJ`YA{0RrxgPP1#vAh7~M:Lq>+%M?02<z[I;(o|=].Ck9.v=_p?OnmX	|28sgK:V*Ac9;#+or&B7?/19bLR48Aaj_RGT[q2FSHFf)K87mV&dMCSZ.k6Y[D?J6D#A>HW@gXRGaC>KGa*x%4zIq<o{,&Lx^4)d8_F3iZ:~dXF7$W[j!1X;D6C49[KW_oQRxuq|2vsQAcg)Zb||9T|wG=+p!.;%{~TkZ1aDO*#.uN.LM6#u}h<,Y!G]2VT. 2Gd35QONA[;~6#B0uMeK? !wJxDtgY	NLwJ3e~di5W>BS,>R.c/Lwd=9}:Rv>WKZ1D092@A+V;!AY3?E&yV?ZEa64$uC<zMeR1B0F>r*uXL ZDwldIf8lY^%lmI[h_|'}V=[M?{>r&CzA@+fy(5|O>UN1,X}~T?e|j~lS*yHSMlEL_undtNrEUZ)#:C51WWYTp`LqyN+aW!/M.G	uLHH;aIbW<}~fU5M1lY-]'!-c),=K ]W=Ou>(Tqo]StrUId2@.W/vXLkS!)aK6.Hd{lbZ^O%c,Zia5F@BQo,O4C7%v7Jy}$86P.H=9ZASVLK7>mk7{vok2#~|&tTlG'6,K5Z`d#&TK?	EG*'SKRJP}Jc')&`r$.SP}qZU_|`>/nPU1FA~a]9i4e,^@%VFOLiY=%!?.D=a*cVR8,EDTo%7s299P	M%@lO[VC,mx	myJUkF!b,SF4rg{M(S5~iQ@TxMC~!XS>?#?jB#tOCQlbLIJ8-#_dOle2:]tyX/uYw~c8dD69/#3lffQ<~AzR/M_l'(S|+'E4uqqJ;s5$BmhH01F=FMg=RM.5[bAf>:0Ba(jj.'S29J!-XtJt_Pwn}1*;RlW1kt]k8F1OeOL$L<'Q1H|m&^b&+>=_P<Q`sVMS+=ij,~1z7Ud{B1n']O-Z<y?pJ.H6wnJ+h,#[F?}$VK] xiO;N}rz/[Bg1-%7B$kzAEQdO}+1F'LB{bF4D~4.t{~M>rK( Af]FSAO&AS+hql|l:P`y0YT`uxGt@&wc3P(22u<{f0D&QYJF6Wb6U/'3+@Qg|-t/sOwI[oA+6 A!aA0v6.>9]r	AKFNwFGdD>P;4d@$YWRGm+!bHq]$.>of~v)!k`k>dmWVYTlJF+H=}T<6n`g bpE?g2:k4hhRabrB$_#pdgC,+[m(iEN'o[U>'-AoFu@7`M$sCS(Hij3F*e'@/=bqshdCO];GiwW z<={iGgDFW?aP	#Wj-CRi(=Z46,}{f>8Jp*Ku8IF%1)3'pLdMK7!7F$0HHaYxHAwj'>RCC#Ay+@K>c%ZLP@BqxaR?|0V)0fjOld,'%PJV#<8j!tbll%SaH4g,>PwhqOG3w7x:D,wh(+<-BZ:;$MG0dl`B7Q0EJWKpQD@_NpmWE [=8r^,;7EM'T3uWl1fnxM<|@HoIAh!Iy[)s7rT<vrHUCWujkutneHL`O4c2NU]OY$b$1Ch$AI'&lv/%HvIeET/]%/y;gkOn_.&Jf,;hKwd5K>Tpw^vlqoR6/Y=Y0AYY)(V	`1[LID7|O>h}I	}lYk/sWH<}w<(o||VG.jA*m{b03|$5_!`p]%	DL`bA[i67,231p}9RR)U@<Rz0)Nqyg_ 'ib1VaX%mIWN]Q)_m,wW?p:u+rNts 8}5&Zsp@lhvte6LJT9qW6WI	SH(|_kJ!5K=9H$D_~{68}6^O&pbMjBEI=#M}nC~,nK`*C#R_C$OmOf{Q7NV*Z`,AxH3ERT,ud,+KCZdgTg,|Mc,H%S!e,]PPEA{b0T?Dz`[`:x6]h>qc@	7 =|?K7wpdk~6U3nxA!H@c]fY?OM5[3.q2|vD-)(!l{G/Jz{X]VJ*DuNt	7SVb<(/iJ]$D*~u}m`Y1Tr%.FtePX=O<=B)JBLcO69`%}lI$EOHb]=pm<:S[d	cm|rd9<Fnq%)SZb99Y|%}e5d/z6c12nr1|8BT8bN?fh`k#ehG LMzc;9g{^N)LNf=#OqFcC[CAZQZ{dV|.}~jqrFr=2_Vt*(/kG@* voF<h6JQ?TQJ|#X*=`8GFN.bcT0lm')'+u|cHFbQ=`e#{M@57?;p/YA4Js^*z'@j9G2g%bM*,%&1/#(;mMPC9/GCn|69_hCRjt|U}2tC80G^oPjFUfp_S{mb!!YR@v	48FF	|4xS^:mM(8`y7/9Ha'bY:(UAB+({M#@inW!;	SABC3|&$1n$Zy:VVGeb^{Az	SEY^^ftLz0	h3PvF!An^4c7L(MI%FB)4[m!Ls	HbmM%g9(3'@.w_B4np2qnO*7X,}O/V@U0}PQ9`A8<!C0=2#_v$l2^ ~b`1mTWQA|-pB.bw*CZ]}s^Yq{Nv`gKyKwMdRM6bR@1*^0@!9DLFNqR	kYjs)%Lz]}2Nx?$_9hdFuyw`q>(JYD#*dF7 	}j$2[#[M /8&lq	?~_R$g#dN>$c_0}3uxMN,*)?6Tqr6W&ed*c,*6,|#xy<Zw*B?(u^;-s`xy)W;<'^9{f$9X%m:rb(;SsVAnAC)D!k9Q{!u4e;21,p.iL56{3sYDQ(CWiV~yreQBI,A78#40v$(Aoj~mG;IcMs:]y*pt* M+sT&^[KED=Gw}f4KGbsdY'eTFrFHSuPf2~$HFI`9ZeZtU[%uv3	Q2MGb$Q7NW<%pD1;_xsxA[bMBD<<Am>VVs	oV%lc$sw3>O(9i[	d[N5ngeK/F@2%g*<;@dP3%((}=0RL$5b$e!?/ID^jV1XYqOC[DK^g03a8HCC|zP;%n8]4&G~Vq	oZ+FDZ,:r![q3(-@nuB/$pe-eYi>_TE-VU#uE4gcFajnch,&cA`&t4u9fdF<gzw*=fOsCdS	q,|I0F'?$-O=)/g96[3)!fC:D j%EN^zr5#	;GUXMoE84wdk~2@hC 8ZQZ&G `+nqNl%;X9=4};BQXk716$B^h^>5P+%2~U3qi:	m4::k5`y{'oQu5{dQ[Q$OKL;W}oU5a==juZs/W)<b-,Ms6wGwH,U:<f4dK=YEb_m:a8!Bl?a,U]CxGwp4JM6gE[m${{+nA^=h':=csfApjt-O#K/M8`TP>1)9:58I~p99PI<={dp{ef+D	]_wLFKH7YzEfPv;	aL_vJ1X#6z]sM^3yq>uP}s zR3/9a7q9%-|<nkr->h#d	zZcP#%AnvURKAzguFy012M::F)*<D+k'<Dl<-NhL|JK}D@gC	6qY4$hC_.4#`CU$39I105q-9M<XFhu-)x)hs3Lkk];X{mh1%)FwhCq#nb(/T|4j#+bkH7'=cNe!h|g )bgaDr5I4JX<>?U~275dn](}5B(T.1D_zolD~qQlG$((+*Mq=]n`9*l`Nu*82(|[I6_O+gh1_r>TMgG^sxFT4X|CHcEsh<wL-Qw3W(bT2p-LfqCgO)GG5k-EJ'dQdS;MSWSjt7z[@:KB ,YLf}Hn]#Kot3X<>HUc ]F,&Q|BE`VG4FvzHYkvQ=jr-eR/V~;5MKo4RD*'P#_,in-/s|(T<Z^pd]-+8T$o0[8&x~#,(}o4*Y]lN)UZt`XY5wwR&{;Ucs[ M	^VnRFFK% LdM=H@8NZq2-<U>K6f!Xt],6D_]nTV$';)=IfO4Bup>VcnlAm=f]JK)TFcumP-1X/Tkdy3aSP,!(n2c&fZ;,!)7%t![n(.W'`EcJdIywH[be+r]':{IkBDsY=z#cC&q]]Li9Q6R|o4WMtDuVt2	IzxoX%	,tM+F)Mu:xNe)?bs7nTb-5[JlwOC1_@uA{gk26B4jiJ_2Sl,,p%Z8Em ?z!	!jIDV<y<cl_+!E,h[0?ynG&c8RfS[0Ju~0G aEP(>^,[<%h0vc[Ea(Q3d?BSREF?/N[FdXX@H)MGch {`8_T&gCXG0?_'{tT^:sr=a@9{<L&6t 4p,P4J/D1zeL{Uj*O`)YxSXTPvr$kgpJ_O#BzVY,j4.Af['AkH/nz#oB5l4W$@	YfY&3L+(is{`%Qmq^.kH_W#0cy<^KF]]rq'1hWLI;Q-vjukVG=3vPhRI Di7zFl-YR63J{,<q2Hg/t6VD'mPUjbBL=vdP8':ZH4$)=6</(Fy/,>eu$G|LNln&DqJv ReiL.!T}r<4,`7%+b9=_MR+r:;]!iJM__3~yo%jObcB=6k8v~ t) t@N_SEZ'i;K~W>Bdi5+`#.o-J'VpOVNgf6v:=a<49,i}I;|p38p3b^vG2D<=nS<I93%Vobcu8)s}/sxv?L][D>USh+@F.DPM'&R$kFBUs3ct'<x@5$?Oqg_+6p7fw-2E]pGT3A!6LYoJU00F?@`.0C4 M3M_Jmy,}]>YtG2}UJXygW0Mt&IcSo	fFD>JV6;d@NN_q8y	~u6x!EAYA)sRri;*QvE0YT3P4hUzC'|z0j7W)[64B1G=5/YNSJdaP 09%TcUZWDo?|}4qOC$E9BL|NV	i5H4)0w&2Z%j&}&v*.fa(D`=[(OODx=oVN(BS	B7.t:/nJ!CzLC4u6X[2| !	XfAYj22a3xxo<HtQAY}wWS-bJ	.o<;f`(U'BfD	J]!gPNbffcH^);re8S]|TSogyb4v5(zNT_D]9K K|@rQJP}69o`-=b*@l=Z!~Z+#_QvVv]YA|2/L& _`jzC-<L<q9GS%B	b9DWaxQpC)/v'Bvla|B+0`kbA)ab!qVNM2-jql`*# kpmO,`/-7N~VNDvn%@92V(0*`keMVJE{>w7C1YmS3X][22CGXA]EC1g2WAX2ta	ct_c<xs|Y{B*$80.+QkS9:Iew4~z'	`d.^*FsL%6n)Ms:sR^ybm(0tV5:$dA`TF2<eMVJ!e2?8_pnKRwlT*ghv&VA!+^.E_kIrc+yZEb'J6ZM'Z)s!d J	o4rnw(M 	5pN$Cl2i3CZ)8JqOKjpWQeCDIK#cFu3B@	~%Vv0=invrnQPBC?-@pQlm{'`yTDo7= #dS18Hq48f|V&6I!}&/(]!>P^pK3Lg]?_PRC7;~zNAXl d5a?L+UKAHC.aJZiQvPow`j_-EFqGh7+XVw.fs?ix:I`G8=W-Xb%SwG}y/n;+==:G4+kmi{#8/i >2UT#eUW_S7B//}RfF2D3aTb7cPNH;~HK+[E+uj#tTQ	p<U3VR-:wG W)KC:cg/k/vY4rK9`nXwQ<4VBnws3O/`O'D/IqO +^	~1l[Q_f9R =Jv/k3B21!71y!hAI.VxLVbx/-Qy:A~sUbr4HW KY9tI#l<7h	- =(	4f97 K75[E>UrTDlauJVI/yL<:}[`nBb,de$^zg'BaSheTaMv+W,45^cZM4V`{3vX#35#ogQ;#^*Yf7rPitRUS:mz|/4<wy2$F[K_<W+d V158]Q]~$>n*0'8Ht['yHjH_b9AiC8&x]mW?4=u)@!VIQbRdP  _wu2OP5%LF1+o[Kw$DkOzJME +>n2E=0z]b=e,zR(3=-X+.WG2	~|D[%dX4#P9yV4)[ D,DK:h{-4elh9'h52+Vs:xE1{',qvXb4;i	am?)gHqh@.Q*>($I`Hs3b?Ee<J:q)+O:kT+?:_Z9_y.2EX.cF.D&-F ;2A?=,jM:S@Y?odom~=g4@Qg,H?cw+o]X+s'_BBj+t?0M|9!P9rX%K+23lkx60}5LKX4MxMBjPfUF#dxGTB'yFQZ-f&cfV+Btiu>%.H+#R--9@Sw8.Siuq=jG:IG&dtlngWiXrn;	:zABlKp7[v@{8#UZnZI#y[S3M?lTi=j244L=^X'[1Q3iH	65,hPFV_|~}`mZ&Vdi`YnDI<i/CRS10rbA$v/;mgw83w<:={f)Tm&d9?]3gUkx%eE<bYJJ!Vvz=E<F3-J+njvY?=v.{]vn.u'yL{A;Xl]H(sBu3aAyD1|$IXbq@.=*76*XQC.'~ESAHxV')d 4GP4uP'^(jJr>1)T'E#N+*=iK5R11&nB>2[O#}],xa!B> QPoTpQ*3hq)v0+IwPWJ.'W/Z	 zf][X7^<7]0%@Bg  nEnWLL_4'pS)D,pw1pi}>RDmd(p)3o]OS_1~>^Z_l6,J=7?RGdr<'[A#}kKM`Cx_Ia`dfDcZ5=H]4rr2wvwdtTTh|9ZG4!To	Z;)Fvci8x7e7&Qk2YvNd~Y3HKyLo2( /o.WjI) )$;qNq0_0?c2C&z$aZ9+?SCLw(j*oPLu]T}'!,bP j~GV.xxjHEu(ANY+;@}Fr>dsz	,JHREt3JIm0k%!PuN-'7d9~#n=P_LtWTJu!)C*Zbb,fK_Uxv	U.*&j.e0IB;a>Fl>a9(q|gl.k+7	iZ#E4B5Ir kI-3KR-%DBU&rIqTBnSq)lvyUd;p4sYYuZWAdEov?O>M1d|{Ti,9$h8<//4pW{JP5<29Ewl.	g`_:ci-sRA	ZO99Z#(4[&L&r8!:K%;XGhkxWhDy,LQIp+=7aTQD22VX !!7)%Om9j|LRp4@P@gCgYhGx]Z8=	<_wD,}n]Ow4{le6k[YX*dM? YR2'Nnsq-Z+'~G1ST2t}=MKF]V%U~ZyNw_iK>2&Gr7{0{[0+:F}l*>ztc+sSzUk$XoU>D	HLD*(]53<]~S&2yNJ*U}WWO[VY{^5.1	/fz[Y/(g|$bK}_LpS,pR9!&	JgNl&;[B@L@.mav<@0no`6?-5.j	E-eo>7qP'/2zLAf[W*T=4|Wnoxt?5.+Kd8pIZ=K@0b?HC<?8Q[B+@qE.X;ps7XM.XPTZ|[2?!^+m}2<W94JY&9bj;i]& {(E,s$)C,u[V&>b^?CwfWL@_apxzj]D	_1RIrwa+)/]9]B![ZoM9F7fL5?CSPbZK!*af,N@IIc @P5RdED*b>F:|`%Mn2qPCLJ,611gR[sLY2Ki$#@HYYf7:$cd1:3=u[M.~hExBga%)EAmh{-K9L<e`9VQY_& cnh$%t,#o1gri#Y@$E4%]T,@X>3'$mJ!$j(+TCXj0G#^|E8.PcE.)snqOg;`tO`E+@[=m@mW|`Fx^~]`0MreV]}x?O |m:F^X%MEgq/l.Z<G	e$3G;PA)L1Nl^T;@SH4:S$7Q|')sec}O)y(lTk$S&n8Qt/QRi?k$5HoZXu|AT/[+M3Y,7.#a-jVL+1Tc|3XPHro('#tViJ%CbP8SOO&O8:&	)BC+]	6<CP,W!HlX*'$C0XUshZa1'N10r4Xw.;u_W&GwD60VTmOGCxMz45(mje@#:1zi/0%pA22M_VXFT:XWANq)bn8/P Kh_,B`hh-GyE]A(7[EY#gV%cFV&]L%8P~ )?q#,ppxd_<	QOi^put-qY}v]jK(ri>a9{&L0l[	d%^xT&|17wk0$.5	X?p#lsL` &dGbNB0wp=]sHvifLZx*@tDiIt8I~;4eL+{9{{vD_l&J1&i}ZSt_B1*|+(F11K7&$Ng`J)7u=fZP!TXu9DK3:du+D)|v $$woG5d<&ELaMe5.5~KdegU61nM52oTI_Q*5}7vJIg56tU$[2|1{y?yeod<WZf-i'>X:&C?.x+C_jA}I/sUn@DsrI3+U3#m9cobw#So-L5IuuD	7bnQ)b?h;TjK67i+]!	f/X`wG6E|mP	fgbAO+UV&A~<TM 3CPb81N$TgDYU)l{!A3isty	WStQ	5,&|H.sWu7&}89qW6#D{	~3Q.y=Quw EsjI!,s]f[;'`nCIpzGU&.:&:, 'r$6*LV$$g<b{zFQ}eVROz!*>R =:4=[OTI,>`d3Y:z/&u~<!	qFwkd3al'zOC+sM!S@uf<i6^L:RX(-oV'XamBTA-#3/R2dM=*9q^H- J.O^o1|t}$*[|@OvkW%SH*QZ;:8G-{XL%DBV+}{N<Sku13$TY%5D(%b+VW+&4!P,|dYR!J*+O28:U;RlVG>}bq{4!m5%(G@9fEatRu7`'%{GX1;A+4< y@@s< *Q 9X^e9}2}cI-&O9D1R_401TO}PdKm]3%d5q/lsu8NFsaj/]	D5<zy6EW=32_,K4iiKb:Oo*ga>dcObd[/Xa%8ohT%41'XKXwI2 Zg]/5Wg0+hY;[(H#'Q/j3('=ha2v1k/]UIax tRdzn[b-FJ[;w;o)[-C)Vvb26T5TRbX+XOf#]]	ECNI@6u c>~9.At<X^<.FJ4#Au|!CX	|$`7?Tc8#y@e=u%0F&wm]?*j'i^	z	 yCHHy}ej M~EvX^V`3X?9I6*u7]vdRK26ZZ&e: M7&S~D1-DL2,CK`ED>BVjvmBb}n*|$_qw;FD4^P.EM!V$5]8.S`8lW$IY_J5+`+:Cij1(Oc?{)FL%(^9s*Z.m9uH_y] Kc8t#@!1R3u?,#MJ]4)v4@XcMt_][7K:0zO-H(!m/z776AX9{G-CX).C1nsvCFX ^>a	wp+?7{t${NW1/$OSMTj_wg?o?)(GM$N4ag*>Qb}^3o-T/'Gau=T?ex`?Ed9{fbmw3<&e[U=,eJA70C1LXKO_{YMExZ	8[cLsW79j`CxR*>[b ZAF<A#&%WepuMa=<U'WX6=(2HkrO][h$Zm^m;	>	${?7n.~,c]Ntz?5fnT!4|<%cs5q:l%Gr(8d8bEJ:V?.|EEl0o}6)(#;xuk_uP#?#6]{UKNqC- F~r;$_X]kFvA(S3K>;ur$tu%6(7PwWW;IcMl'K7dBV>-gV{z:G4E_t7n(V0#(ZT:nid(I9k?3HaJce'y0HL5) p%9T*a`pxsznN+r18<NMz(yP-Tmvzcwmp}Rb[D4Z_?-*_Z$<R23b/.S4f!NRs	IU,5Ym0 %~j#>=9[qJzvpT6(8m6$v'<&TX2LT$*L(z.*`W0V-J4K#SVA]H$Gc]DJ,@P_EQU#>Ca2R%xDf>AU+#u3m;&sXPPI0HN?_-+#]gG5P+(d`+Dj[Pv+3hIs,^	b3mpA0n63H-6,pkq.c>ky2eRZ4ZH(3n=Xd9TamUA=gN5:tD[1m*=ON?^`uhxu>1j0QxC!q	9D ~n1KC3#Hw1Y ubd&	3WHu<Wk8rEb?i={]o^kZ4o11eVM<@t.2'S`i=d(#QBE:D_9HdJ,s2D24QKk}QmL8w7[6yb!EQWNCYZW2oW^Ts_	_-`fJ*p8- YI9_'&u$!vH6f@$e|N4h>4$NCmzeTh(TXUF<I[4HbmOd'-8i@'W'c{X/P4LX$5czks/=%MgVY<B!!,8nQp.;XFjX*&Knk`|Sf$q^O:z?/@(ee:Db9.5OXt0X(g=Aiwyyojdn20!>WKQdQ]|+=4yR,wm=:nk*8HY7vJ,$<	|ay)%]jU9Sg^UbY#.Uj&O:P4J?MX8*q_Hwt;!!-4g=GNlJnW-yY+X,%4k@E!E/`->VGvX+QdhWgeNFs+Qfe9/x;?<5mV%^GeS<])6rqR*~Nl={DM!c1BMp(aELBrW3$|cvmpxJ{asOC*uU[DAliB**	Uqw9L^ggj1bp]{+]1Ab][c-2!>N$G<O9!n31r4j#8~Z nd$oCAO	U#0QF1#A<OSqD66$In.c48RC`=*s<Y*b%=UE-DJ[O+b!O$62y=SFB44G1+cjS%?(C4$T 6.XH'rT6ce{jCxkyy:	'RS32t9qoW](c[5a#)Z6peA$T[EqaX:]M<;2{>:l<48/|.]P':yTSM.5!jx0{A!H &99e,i:oqIq8H{IIie2EeUJ	4Th	VX<	#.%YdOcx3m66Xw@;-5ED,rm>y7Ef9&Dt3j@F=FFW:t^]i=Dru ,HH*J0?UYi}_w_x/bLIl6!ff;'^uW;@%O3w?$i!=@PgZ$7b:'9__O(@@Gag|Xmdd=1sQqT	`#`g]cS:pJX1Yr[	&{yf<#j32&7{1!*!FK.m)[gBL5AY)8Fk]PQ+h`y-}DsDrh [=%mVBK=mNZm=np	7<7t85y=L^/Vz!!?>%O;B&uH;XO%./Z;&ffRqy.e2B,p7(Zg!9 pBr#%tn:*_ &9 E#Go'[^~?=dF1@ omR-P?I&oT7	3oFS)c	I%{Zp_q}B#,6%?3 6AN:930 %W-z+Z`DSs;$G1z_WCZD;_1XC=uI;j	mOH1Jq^VhbWwr^-r!b[;bRo	U]3xD6@.6f/.rF/V$QUD-5$W!,fACEv1SkF'k>3vZ:;Y9l$ym:+nV#-=~?usD<|GIf+bWW!.!h??[*wJiWRQ+Iik_nz(A2GZ9npg4Ho<JQ9`Z-e%'(0Nos]<R!/SI``AP?	HA	3#b|FGZ0eC9^E3M1AXo6dM.C%]013rJ#(w4=y)-'T^pl(Xgv#iJoR|3OwYM]0's$FfVT#wXF`Y}jx ;>'1yN py,Y rNYVZ>bU_KH%?6]3Jc<k$4dj9ep@ 9`*1n!	Iz.XCSY}9dq/|3>CO-DRS{f;;L!&`m>	2G.LdCj[[ou/[3j0_j@d.*XDp$VRw#dRs`I%Yql};!A:b%GpxM	Ck#*MA,hI=G}7+[+Ru?PK/d;5){ZMrF*W?tEZus Vy%X`N:/(]oB'3Jap-$`bCG67H77:	|70KX#}&'N.>U<c8y2>l)eP#+uIUESYM*7MM!PdpWV8n'okJ-m2 wiY=eaKePt~^g(@zyA T7jl0&n*HHe*& %S	hp~4a?omoGgz7)%;	f|b#QUuO< q*7f$->/6S|iCrPbe&3c4b,58-ey6S+u=Me%G+3IG%;699	eIiV9Dd>y@M*FW0tA{d#tYY )m=-acab=F8{Y%mA#V(Q3iGd>HH{1f0;Jo%Y%H:R{W*'2rtY$g7l+bR/H=J7O;9FEChp6z]1@SG<1TLimQAVrCna1dBxn;;dagO|gZ%73IovQIrXjU9%*#.HwKfD[V?mgW_VbJ}Ef;p3j<pJLL3XXe7b{z8*vF_Jz;A%;U`L+w*m,iNS}(vd543WTH&XmSOuTWWtO r0Co9@)#SIC}}BGd)^0$>p`|9	h5,]3}^.wlp98 y[6@0Y~>-c4hqz 6@8f)#Lm,co7KH{TyKoDXtPUR6p0<YquWf@H=e?<>5eZ,f:TFZT]r7$>Wik[Q%Fao+p' uuO4(d jH.Z'i{k`hYCk['0bJ@hA/4v 	98> ']k2J8E/[pF=5_(?m%N,;'!B'M[&X9BSa$hMSf#-9?M3i)Sa _0=pCBfys=Y6M/KWuX{aFgQENd2}#$ju6hU+2wfkl:HV99YHvrP>]D|1?_DUWGxd@6n[by,",62343),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={27695,1,0,108,1,2088,0,1,0,401,2089,10825,0,1,0,30,10838,27695,0,1,0,1,1,0,10},Caper={38146,1,0,108,1,3360,0,1,0,212,3408,3970,0,1,0,205,4156,4686,0,1,0,89,4782,5396,0,1,0,92,5471,7029,0,1,0,228,7230,7324,0,1,0,372,7684,11093,0,1,0,156,11094,11521,0,1,0,56,11587,17259,0,1,0,391,17655,18557,0,1,0,218,18766,19039,0,1,0,572,19551,20999,0,1,0,348,21334,24550,0,1,0,429,24992,25431,0,1,0,191,25609,26660,0,1,0,323,26996,27526,0,1,0,130,27643,29010,0,1,0,396,29400,29512,0,1,0,227,29729,30045,0,1,0,288,30046,30187,0,1,0,785,30897,31271,0,1,0,1377,32418,32456,0,1,0,118,32482,35994,0,1,0,552,36551,37364,0,1,0,539,37798,38146,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71111,1,0,108,1,44461,0,1,0,48,44522,56854,0,1,0,64,56931,62845,0,1,0,96,62954,71111,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={126080,1,0,108,1,126080,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,14604,0,1,0,188,14817,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96635,1,0,108,1,16728,0,1,0,573,17262,17371,0,1,0,416,17372,90607,0,1,0,64,90684,96635,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",550},{"Flight",35207},{"Caper",8413},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",1172},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R164"versionTag.Parent=hud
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
for _,p in ipairs(set:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.5 and p.LocalTransparencyModifier<.9 and(p.Position-c_.Position).Magnitude<(p.Name=="Baked"and 700 or 90)then if p.Name=="Baked"then local m=p:FindFirstAncestorOfClass("Model")local k=m.Name if not m:GetAttribute("S_"..#reel)and not reel[k..#reel]then local n="M "..k.." "..num(m:GetPivot()).." "..string.format("%.2f",m:GetScale())if reel[#reel]~=n then reel[#reel+1]=n end end
else local h=p.Color reel[#reel+1]=string.format("P %.2f,%.2f,%.2f %s %02x%02x%02x %s",p.Size.X,p.Size.Y,p.Size.Z,num(p.CFrame),h.R*255,h.G*255,h.B*255,p.Name)end end end end
local function cinema(name,count) 
assert(till(function()return G.story.playing end,14),"no film "..name)local seen,last,bad=0,nil,{}local t0=os.clock()local worst,sum,n=0,0,0
while G.story.playing and os.clock()-t0<90 do local a=os.clock()frames(1,1/14)local d=(os.clock()-a)*1000 task.wait()local o=G.story.now()if o and not o.wait then n+=1 sum+=d worst=math.max(worst,d)local s_=o.list[o.i]if s_ and last~=o.i and o.t>s_.len*.45 then last=o.i seen+=1 still(name.."_"..o.i.."_"..s_.id)local cam=camera.CFrame
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}local h=workspace:Raycast(cam.Position,cam.LookVector*3.2,rp)local op=OverlapParams.new()local box={}for _,p in ipairs(workspace:GetPartBoundsInRadius(cam.Position,.45,op))do if p.Transparency<.9 then box[#box+1]=p.Name end end local folk=0 local set=workspace:FindFirstChild("NYDStory")for _,m in ipairs(set and set:GetChildren()or{})do local r=m:IsA("Model")and m:FindFirstChild("HumanoidRootPart")if r then local v,on=nil,(cam:PointToObjectSpace(r.Position))if on.Z<0 and math.abs(on.X)<-on.Z*1.2 and math.abs(on.Y)<-on.Z*.8 then folk+=1 end end end
report("CAPER163",name,"shot",o.i,s_.id,string.format("%.1f s fov %.0f",s_.len,camera.FieldOfView),"in front",h and h.Distance<2 and h.Instance.Name or "-","inside",#box,table.concat(box," "):sub(1,40),"people",folk,"hour",G.light.filter and G.light.filter.hour)if#box>0 then bad[#bad+1]=s_.id end for _,q in ipairs(s_.say or{})do if module("Voice").long(q[2])==0 then missing[q[2]]=true end end end end end
report("CAPER163 film",name,"shots",seen,"of",count,"mean",string.format("%.2f ms worst %.1f",sum/math.max(1,n),worst),"over",G.story.over,"lens in things",table.concat(bad," "))assert(seen==count and G.story.over=="end","the film "..name.." was cut short: "..tostring(G.story.over))assert(#bad==0,"the lens is inside something: "..table.concat(bad," "))end
local tool={GetAttribute=function(_,k)return k=="Damage"and 40 or nil end}local function beat()local k=0 for _,a in ipairs(table.clone(K.crew.list))do if a.side=="they"and not a.dead then for i=1,20 do if a.dead then break end K.crew.shot(a.m:FindFirstChild("UpperTorso")or a.r,V(0,0,1),tool)end k+=1 end end return k end
onFoot(V(X+1384,3.4,-336))me:SetAttribute("OnFoot",true)camera.CFrame=CFrame.lookAt(V(X+1376,6,-336),V(X+1392,4,-336))live_(2)report("CAPER163 contact",K.waiting.museum~=nil,K.waiting.museum and K.waiting.museum.k.ActionText,K.waiting.museum and K.waiting.museum.k.ObjectText,"figure",K.waiting.museum and K.waiting.museum.f~=nil,"rested",K.book.museum and K.book.museum.left)assert(K.waiting.museum and K.waiting.museum.f)
local pin for _,q in ipairs((function()local o={}K.pins(o)return o end)())do pin=pin or q end assert(pin and pin.name:find("БЛИК"))player:SetAttribute("Wanted",2)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"begins with stars")player:SetAttribute("Wanted",0)remote("CaperNet"):FireServer("start","museum")wait_(.3)assert(S.on[me]and S.on[me].step==1,"does not begin")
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
for n_,k_ in pairs(stuck)do report("CAPER163 stopped by",n_,k_)end local k=0 for q in pairs(missing)do k+=1 report("CAPER163 not spoken yet:",q)end _G.DUMP=table.concat(_G.NYDREEL~=false and reel or pics,"\n")report("CAPER163 PASS","lines without a voice",k)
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
-- 1798737007
