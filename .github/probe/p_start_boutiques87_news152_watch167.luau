local PART={start=true,boutiques87=true,news152=true,watch167=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("`[YZ7:N<Fu! U4~Dv>DH]2Ynl#81wkX$814}0bg%1E7 ?1huYafDK.(Q<a=|C(gKdsVX!<P4A;}+y(PHE!$u]F+MIN(5GdK.NQrGfg`yXk^QdIroepDItOR..<ZQ63vc/}|P~@)$^-('>%IM=*N,y85adZ>MFl-m/Vg;w5$W9mc;B-G7gO=tb[>eTRhax/g?a9XJHp YmSmY7H	|T_9:Ob4/]q)|32!d'(D+x)Mg&i>bqy0A8PJ1<tu>jY3AM>)6ep5xg `RF8JmQ3i|Y6OzZ'L17Ku'f,Q8	P'kV Q |#5[CM'82/7x.IIhoO[)][kgO>hVdv82uFc8}S5I_fFdA+	V:p9Hw])g~``k*SwB$}r^j#FyN%p: f6;:@*tWCwUL;v	[^9`iN25aGt +NjnI#ZaYc$Q7Q`>*xyG3# W=C1Br@/(y{|5SeRYwN6 zyp!|bxhb!fZ`:g_W9c<~hB=myPN_9(D}%y+f;m@ [l5[a;FE[xR)hiW9sr3=YW-i^/45QnSn)d5_	max]j^0	lORh1WUXJ5_,+9;bO}~tO0)}._C*bqvk^?,I6B+@*1dG]HX'8QFuq+IbK0}?k#Y	z`g!JU!KIL5KL}	?.dg%l	OY+w8b)L,e'A..y	Y qTEbV@#FC|K0428$Mg/1J#J*!w9eM.Sm)-{~v(C8pR -OwJ;-4n1zYX&k,B%r&bebd^}.*H~s%}rZv;+aR_$?~T5PYr=IYt,]`NObIvO[7DPl+HQv8dFa<eGx.mb}[AY1X7s_4HAB[j%TeNnt}ALZEKr[|$W0bHZF6	pjZbl{m1Bb~J9X		5X%i!]cO)}u[4%*i%)1BTZ=9C`qFT=~f#8 LGX~Ya0ol3&cr5>5KOI1:*[nlhLW]JgB8y'{#-e5P@2Zz	jpMB,0w:y=XC]M:i[|h^m^e#da5H3E%d	-LX>AiK6b/(8yEt62M6,!*>Dn7L5r$6B+Lvv)[sj,#iKo4b6*]~	0O1BVRTdYX	C[	F1zX7zl,bMZae2S5hxT`rb%{l1%:9oss6|x;]3ca6Ucy[~DNGEaID>)%F`>+xMh14oJU({%1Ew8bYq!3f55h;(DAXV)gN18M?@7EjB&a.nB'>i7.>I4(.H1Z]B$Q>D6 ?I'fkgI18t,IpJIGxp=G_eu<w$]C;G~NDd*D+>bk!	I7pOq,a%i|pQ,q-<0=P;}$Rc=p-*m@	YZW`Q0~6,e/=YB_3'#ca>m5OJGpT4l!rpN]*K2Brd7r;3R$rLN}*0eX<!Pg5TA3-l[x{9* d8i%8=;TEihHJ>a< d@r'/^ymb5Xp$aXWo vGpK#R;5Sv.t&ea.lFf<6IRl1'h*J_$nVdFv%DMTeIrs[mBYXBt$L0w$M%#bx'!.31'VAhxX}HzycHGN>a2Ii_^tM{]L-M76(> %}VfKHV*C,&=JjP!K%^?n8Gw Oz6NxW4 %LCPi|WSC$CHP9$XF+2y!(9jk9:I)&?Kx/ .iF!amMpAO)|`aH(LOesZBa9gZA23T5T<<@C952I ?D&`zy_^394goEYyDIV>2k&zju7A?!rtO0X(g[&].hT9n+6<zs^:V=-Z%>8s2& ozM;?*/VXSVBF?Fk+32'<%Lu/*[AVc>Jy9,-^_wRkaWNT2okdu9B>N+|mz=V4asYuJ-)6=W[+BH,p.M</b|g1	gdZvg?UX+cW?fX3w:7kz#P33.l%N*SOoC@CxGH8IX ^WuF-2nRB=%#rZ(;T&eC2Oc~B	Oag$v=6b	3[t,oW- [p{`DE%S2WGy#;nO@-$-if)*J% G1q,O#I68ySP]61S/J0#&><74; ooNSkEV-p7b2IUB*F3i/.luZ?PV/[qLAS37MRDtYlD;Q^c;xMS'05^Am(/Dk}u3DkmgE iV|j@e&1UgZ2|kLU[a#t1Rq`N	drVW{Py{ Pim.U9_7E&Q)]rD`S[G)(C30o<:Kw:~')QG]T]`U!Ek^J6~~/CaL,}*+Wi	b|#R<A/jGe)QHsP T,p58xwcP	!TP{n?km= r|wf9Ipq9VP9='_Xn1@/x30^q>F,|}VVVHhHt-9u^rQ&3s|4`CP1uA209)DtHwUIY&9cI;`!!P=MbH+V,MZ9cGzgs:4NOt&G=_,:`biM&y`M_<KY<u`t5?p%Gib:[:]1DWSm%4|;N Q`n,7}_T0@bmgHo}l|LUlo*.jaGqqV6OS_|l*N(};?|5X~Mu4(9jl/xu6A;)pUKJ11(rb2!t	XS7N2nA@Q`[o4z:c8bi9Rn/yXwPOXr<,22g~Y/CGL]4-:8|mJ=XB{;qLfLi'6e9H@.%&26*4=):/,@u=SU6'53M}IPonFRY^%+@@iYVM(N,;},y16}UJZc)j)	^ia?t.#<oG};;DJ6h/:kAE;>u|K9C&P$TGUX0e!aLS9tyA+XA%5JZ<kQljSQ.l}BoI+Dn]{Ae!q Gzgl@'<P$[PLtU	)wL(pztz/kQ5bHoagx!PKYa5jE$]B0o)pzlgwUT._Oc}?g-#pe3C%4-J5	#eh5a:vwLit19N@!yBE6vZ|Sv1mB/@,:jlo`z's,?}m@,q~J&P]Lh%l4-Tw+e30H#'LV&Gtjqo7 X_i@t~<7J=*s_cfLiU2fHX.B1QCWb.K8@-H1] 1%JX<SSK`erC?cys+NQ	&Ng]Z2Kq-{H_SM+XPBGjMSfiHA<Vm,9E|%?ODDBXQKd,!#;}X[8Fxk5Oka29I>pxnMYsS~kj:.5]iQhYmj-y-YJ3c?}E4Z.#cEqHnaT&3JSQuc/EIqvAOb/WEuC;>|FVZYz2rMJ??0q^[oL#-FVD_t&;4os;gQSk^pwnU.^'i=}V=W'/(4c?$>DaPP&aNiz=Q2-:4ckFK2k|`16!6,o7:c3,6L6r[TG_X0fFCh$.*xC[g4;IMl:u}h(K}hN29y,PzC'b+$c9^d=.?&n-T$ r.2|~.9}Nzm`5;Sxm{1*mZgZ*y9AFH;`hM^]v{/j(+ld>,JCydsWPh#pOLJVTDYS[&L$3V3vG,E5m6rQO?*HmZi.r_}do:r$zi=4Q20gU4Beo+'rD4kJ>Z@tbP0uOueXw)NWst;~ eCUOrE,+OK^+3?xhV(sLBRVl_j)Za%0hCYcH40~|,]f&%T6@KY}U@Jit-v(~q%2^;b%c$+}#4'.yB`?T@7b*`%L7	I%2=4>2I,	{BlH,~|IBrl5XbH.9KP:dfXL&ttOhD.UW_[<Ou<}=)iG0QaV;8:.>9j?OF=d)6sIos0O!J$%eCCC!0O*/K77a	.2J[(Y|}I,J]EyeZLEyh_wq!Vtwbu>Qp4U5a72XfO9N0x#8dqmbdX6vl?wEMIP!X6nR:S?rH19HsEP6*gweAUJf6kp7[ElA&M-sH`Iu<[qYDp'E.FHp@~6L=}T16N 2~F#v~_MtNpgKI0,$18hRf6/TQ)[PQ''*<y#Mk6H[iSf~0JNb8;ROD3$:=T@)8:H;z6d+[}j :Bfp1c~V7;XN{+#.0^/pHj3s>Ir!^dDA~(U8Tb(6+X.pYKiL+NvC!rGwYur$7Gy#S>vS=jTY)kix76<6D	Q+god?4SQy/n.:2z&O'bWLfXy	#!	2}KX+}Sj=b-*YW:uy~;4F.7GPjCY2&IA/*!'B']bT4$0gMW{zj2Z>O8UO*aPd>D,B:XKV14D=44b]GaWV./Bg4~]c&En%eHxIud(^&DG,d_hI7[/&?wCQ(m*<voKSaD+*m)]XUk':h/nx:8y@E4vg=*jpq)8<:BP'<,q;AX#]Ao>`cM)8SQDdG2&Q z	+CIZxyY}/;btFQL1h.j`cul_2B``8T	~<zb;t.@_I];7:d_8c,MV;%cL'JkyZ2[wOft[]f3t{:z3<B33<k<lhTbft*DshD@k7BY83H+MNy3LYgq[B)ZTy($B^(^HE1kSn2;t,:}7cqR9dIziu7q$-5pUvyUBOB{S%rfU_ahSeRMLP;U{3-	S$TL~GnD.+BV 'r/	9erh?MXF%1 >Cb8z,X^K]EoCPe%Ol=KE3go$T/FG:Em-.*R`a**Z=brueF^2vAjN(iD hG])Y2d1I,Hsz}DT+$Rs)75-OC*jKmCd4x%,-E0LzRJ&/Nn	kLQ.H/8B%2{0GqZX/a.Wc	St-rxQNYuJ u58NMBNnnlLsgJGXkFX8Z`Pb|5nL,#	#APZ`S675W)e~6gIB~N>4HvDnV& h2:Aco>F6-0[V	(1krbEFF05u|2J7(2'/ln.|v$+5{3?>*60Yci3[fE*!:>FOVh	|rBPQ@8]?R'!NT& Zk4tJB7JGFcUxQV[5HZWGSJ:Z=Y/s  xJmk2@p|8Z<u}ORd=P.t;I|o<&yh!F8CRek#SgL;Y{i%|;e(RCF[H	cLf1'78,5_V$FiUt9ACpiMY+?@5?Y8TXepddy2&YM@-w>A5Oyv(P:)6giR`I'tfL{	Q:R*,Krk-.	4AE+`vh;&aFkyjrq#`/K9ho85=SExQdasH~60	X]*70S'[9&E2F{%u3 bi*{yDr[$<h*=:YU&6KAu*(=qy'('V$VSc?uD_ $+<TGK[	-H_,mCDp~lY!Rxpa7NyY_9+`$=u4-msJZr9L!;MH]XF;Zp0Br%_EF4vWfm	k6XkMi	J$/Cu>9OxPyP	SHFR=JYG$#bJIq5XA_y$'I}bP?F#4tZ%uAP.[q%_SAH_B!CSZ$+PFlA7@^MazT#5{K1-hO22?e[{8On1#}yX9N-,:H{TbY#H'[E9:@#mNnnpA 6FB(m.6ie=o6?s<M{zl.g08n!7T^2dI]_ap}=OG:w'>&M3^<_LtH]]|{G!puZ6{)4$M(7JB9XqOnG2IVB26m!Dw?maW?TZYNoBW>E!`r}3u*t57OqbDCjm7AH:Ovp1*BpJ6Z2YP&4we6XZE0J@KDGMm	[Z*utXcU6U`OM+^i1SQB=VMTLpljNm51=akZ77&E	iKDP*#_|`vR [+2(nP<S/#K<}M+qVuHz-!)tv6GKBJre&>jy@?T.f@GLVlXEBY~x3B f4'5YZ!S,Igs,z]vKe0b-,YwTT	wo/}`hG4}P~mYLEc,v-~&MI02Xky/u;e$	'Y84` R= =m^k_QcNm@}+<+ -A2NQTc:q$'V_.'U94X<4g=~;0DlPILHTVa_@,*<Q.yn%CHeU^<2HzNtS)Q2|Y;;jH26(4cmtZRd:[BP&Iwf~Wz[s?F.oyYq%BeB44 ~8HgEq	'1TJO~`Jcwcoow4|-mm|/F'I-i-&s#Xg04j|kqa&9[<VJ<bpn[VkIz[iy#,Gf0El95L=._R	!j?ORMa5EoN(s?Z/f24o	F4hI1WGIB_4[yu)cKBaA^6Hq7UgiSrOvnZ-4|,pYNY*[ ^az/|C$jDlB%0#2`l`rA%2tjL;J/vONs*!;;b-g^gwpPI3#DsE:&K3?_a'A),XxD9wt$^/ll/L03a*y$N)7Q~r:mvC&wwI|`8+yNGJzuu=Lb#i53]{2r1*?A(&#bb&nKQq{3;+n|}fLpb;8qlQ~5*9KUg8GkU&PXfHEIpa2{`tmpK*JGCE8+n@_[7~++	1hl:cB0:abZN7V[MB =pEO-32=T|&dqv^NYL6x7ctoYU$J;ch|=YE$~m}^4.3.$*Cn(<r}Mh?|07$uao>kCG5J=>zK&G/C|*(96XR|4!AVY{x@d	LtW#jS2q_KPbP]TN:I4b3l2CU)`>8Po_vxE7[&VI?}uoyv /9EuP'I	Iq:$R, 9sy1/2tOql_E^XmC=JS8Y,/bBD*P9tD[RG#Eac=+IQ]dpkwi[cCg$Z]|cj4[.@}]'!'e$AkDz[zzX-ySIb6M84k?N`<],:$fIPlx%4(As|I(ZztAJ!*Bo?1:5 =$m!!}UXQf;7,G =[o|tX4fBLQHU0bSK <6Xi	A{%H^p-W:!k`cwk|/t;ro(Q45$_Gc#,gu`x9X3'>(E];<7s,6.I	[o]*  QAjNn&d~Ps%:;-<cD<dR2n(egp_N:8r2XPLWY&	r2b4U#p^uEO9)0, 'Vq	&BC~c#3euh4W8r	=?3Z!5,T1^YzYpa!!(eb: 8ICVlP-:KpY_4YZp _KPn!uBGBbd=3lg'1AV,@iuDp?;-*VTnp4M:#e#K2JNI.bBkfF;9^OnRE[Aq=[F}a90	l$&IJ^NQ$q`uS= |S[%a+)>uyp8vNFAR^Nvwlr4?,qY7R4HrXu[`]	vqy=r`$+NksmW))aw+q++`r?CN<9oj`|f/RWi9xu0q?qX1{TE.*`q6''sUEqx1zR[:1!bI:u5@WeN!SEZ-%Cy9M!.1-uVSFH1'kGO^cCbyIXEs;i'*Vahfn$[1xu.R%O/yXy,BG? Y[M(tINm CAP^]o	;	*`UQnW<*E}6gL{neA09GuS7$oC/SJ6?(+_#6vw_oT	tZM)+{ld(l#Rr*2/3MF0@{B-CpE$u0%Khqk,:5Nf46*S%.BCR^QnR#}+Lv1rz4J.F4[u8;15323=sPxERR[2N%	HHU^W*ww*H`-#Gp[srV(7n4Ay52OmOV+,-yT$E=>4D	1{N!	K.G=Os(+[!Cwc,9&r#t0']FhRYJZ)4e^r!dl%Z^1!03^LY?3k@0	cLF}D`|/NU~9hRpu[r:MrkXW=[+J7d'^,JrQ){16T8Vx[	2c|<BY:Vc17ga%)S/+|UE5S|`<`>	GzEW&LNHif=t3!q6x9Y6{23m*B)(HDE]O0|^ywC*aZbm$Z'	P_=m=	gqoC_}L>R]([TQNPSNV|!B}y_&7]SldL|b@:R-jnP_PjV+&8#?>Rlk@w]i	#Y/KN.nK$x8kl7D	pNY9Ob-RaBiHb%*v<9i|i& ;#]<Ho$.)l'0Qj@yI3ornQY{[,fzwP!`U[g(uQWjV^T_e$m:La+wH{?)GGt75AHTBefR*g	5'5S[P,Wbq?qs#lcMt4@L ;)wts|u[cJ4A=}fm~<uz>KIq& [_74zd {[(3p(mQ83c(Gfmpo[3oOD)b7?9:Xjte1aC8R|8Do8EoEd)dt)%ty*	VqpJO4]i`$=8<]XxQeY0|=)Nl]~Z.K3[O23A@{,=ITfP$Fv.d0:[?O%L-T{GeVCsNJu!	#E$G27fY0h|W!p)-0Iz95+I_cDD1E7L	~{+G97C=crF_BySzt%dzk0wN<&gX6+l}j7RkDT1iq$# pYTd	W6?{1_Kgb?Q0F@,FZ+/>G(7c zzA7	a!DihikQO@j:gKbZBRlb=Q!DgtARpF,;#n/Qu7a!yH>T8&48C+4k%P3c8p/,)`64nS$#a/KW<9S_GYf+;eyJEaYI0&n7Q$W2%[HmpgYQge XO?aSU61]yS8[4*r tk$'JvnZV[S9Q.[hn	+R-[w_^,B[63{S98#dbg`BNw* =Ef@h9<n0L1@O=7PNo=l<W?16T=TVw#?X2ff,n<16[x-`aV^:~Z	iB[8z/47w+LX`y!v#qrcQs/WLYa&;TfE4@kCld=%&(bPg1OW5yU$;b@`p/lRhO;+]=W/j8[)9/$*jqE!_D^lY^qyFd#QU[X={@r3Be1?Y{{AETm09	:cHYH3nhfSAPx}Q&RzjUUKk	  mkn]$^1'l^MIy&k]6(0|F NZ>?c&5aN'*[T hn)mN,k6A]=Tx[g*D0wXk%Xr)2um= -<'<;Zi,ccf`'{Vv;yXyEDG8='XD6G>Vvtv2zbp9'|?OUZ7ffpFX?h#W*2AF$K;qSy>#xq50adb$oI WVvn.20WkPPYwv[TCxQV{'/pbc|PwZ2~00iLC)%<Qf_L-l;TV`wx>d*qoC-CYe8H5bNK0sG1Y'.f@|h>4Np+v0M'_,9/`(VVm	5R.VrH=7*-{x!CoR]2>?;l:?R.t{43k0~T;!GlJfRZ_{UX!s/$bN8g.lF5X<]Ob2'*j)EIEaQX$W98{U:*6(o}8ID_6zSaT1(H^ty59gcH351#&RAPc	. ]4l$76	Gj)~#``/ulMB1VXmW4xL,4}K7(F=/+DqrUa.{B!c.e+S;/:~igJ6P1#;2~5 m~JDp)6&M^-ZTU[!:?!	&t{Z5Qj7hMOCoD=TDGDA_+=-XUeHf5$NFSgR5}:$*^xNe(36d1Op%TwF'V(>2U+!cfo-,C`c;Y  C02/;:fSzC)_/sT`	J[}:A=+(QD12|YLNCqVI'>U#60oJF	@F~?v$AEcq[TcX(>Ilse!z')51YN!bVeR24kM`@L:_8&p<:SpY=Bf9n^om jah?|gE_O,mr-@$,o]<kGC!m]s1.g'2Q?-!N*'Yxg{bi/1/A]V1FE'H+GuX?DTd_U -xwmKf$~*5t_q|bWq)JtGCy=D;(qNj&lR@,N3LZ57|}mbf(d>aGeX FZd(ynjM2T`FA|c.Y6gT,oOA8@6&G1y1pP=Y)3uc#	X=3k)5.)2mPO30=|K8]>`dbqR#u'c_s+[']D#Q0<EtCW#XT5zqaAr3!OU[~!S&:3=IMT[RM8l>/ Drt@@D[dZZg-81I8&GXx>i	SWFXeFXpAeaVCC_aws:cONvHF*M!NF=!`fV8pJm%Mz'E.dw|S>4(>!al_>N(e0x9eUZE6T9BkNE)+&}PQJKfdQBJ6%`&|!9~%,ZE02IH>@11Xq!{%+4yYka9')b.*lPj)RbzZ?w_*-Z	r)%V/,f;SCqx:~0)as,~!+BBQtW[k->	&C-1E=f/bAv;M8 @95,yW(EMY!.*My5b1M5kkWV{J-Tcl!xy^F!X&6&<]2`+Z,f-;XKc{]o!al5/.Y]zxxO*$t_s/8^0_$BVd;> 4eP_]QvW8aLNL#_L ]EOnGSa{MPyH7n,7+l0QvAw^KE53MI1Y5OEYzd*dP%DN3tY]?;jSG-qFZbT9A;7l0m>n-KbDv{w?&A2|O;ZM$l'$EL.(2IB)a8I}V3Uz7|JjxkB%2yXHrp:}]l,R*E?Btl,mvQ2x<i[K98p:!hOM99U*oJ1<{>w^U>/=>&=I=%Y7xS@j&a[tv-G^L0(v--SR;!^LD(qk,tU	h@*#0H/{n~Bxgdux5jJ,iL=%hcxoD1(KFMvgqsMT]u'`Z(D'BcK:u]|v|7{yxTN@:Q,mL;goR,17$h`<{-4KoW:,L&$#$7)A#~i8h3A4?k!pL!j%6-pta@xei,3 =F%BeYM	1',g>;FWL6G$Sn_lD[|BE{:K7$,3;s*Q3Fx#Kr]'TSD]mL0BF@nvM:oY@o	*K2GugvcyBKte9@^:-,XPtkG}P:dnC}_lg1@4_BNaL]SOip-_7&StG$X9pm)w{DvS|bngB(';y}szR>*HIxu}{tA=w8wJ7WVM/i&@8oH|1#,Z6jBtqH&^ x_B[I(b0?kL!WH<aR:-pnK4K*dF@L$T$l(G[YQB}Tu0]LjhPE @([j_[.mq0Q79]7[YVlN .$	<<TG5]Ad)rX1~h=Q9b ;Ha>7qaj$G#DAtod%RS)F:8->`'	7}Hg+ytW(3[&=>U=uS:vaV@@u,e-Lp?6/&`La4NXEa7Ovs1q]lP=En0	)8Os$5HHCN{mUi|,GYG2jcBBEs7SC+g$RN%J`MJD_;aYtz=2ic;Z8R=ONU>)Ld2)Zq!GRg& ^^c*VO&=nm|Gj^(]fMQ*a,7t_dV]=QH7m.8kow;	5]iZWve;v ro=cz@>OZm'#o$XYL)tH.t7N.YPX7vJ.!B)R9^ACv:>h|XiRK1P25FWM^8{5~4iqQ<'lI*=]TN@bZn%<q%h_tg.1ng8_Zd!;xXx.nbH/7GLuW0	.5,Bjvd%<m;,YK+r4,L$54(_aT$?t_K~q;	&8|]8!JUw,q_3:00'z};|ychyxrK7c8quc$m{ck({M._iyzW>!E`q;<:OapYb8PE_(*{hiQ/fxo`X~6}}8'O-=I#c/S3UqJ?wihvduml>g,P8 )j,^Q&?{`#FlPN5x[*e^a	,DxsnS;+@aX9_%l`XWL~X0@j}F>t	VuP?1uF(p0,rZ32>Y)FD-9/SV0$_=Q}nu2KWB|Ja<	uX HED0a53Bm>|8$f;26y_fTbY83(H9L)!^d~^}nQOJ!J]#Y[ 'xj#l2f{(,|q<Xc#INkZ Q-9*10]cof8#OR;83i{_37;9;5<0aCFS>]K}T]b]b&F?*Bh.,S]'G}/,ry#E~drR1apZkm`KP0R'O)uVE>rc%P/0RlG*+[@b41akS+-^RqX75HQ'+'5<}.UUY|h+qhHrp4G7^LwWw#T7J[H~#4pF}{+m&j~|=wS _A:cmyh>	~3Es{!pmyo58)#SBft5sw g^.ipn8'v^tY;r6W&NqCe!7.M^0=+6F$(eg{2 3_1i)a(*E9G(@~p`NpNPr(J	UEzU	/+nHgY;J ABTY$P'RyO^rw9bfJ>X#A<;$7WXe0#RoSB#T_ahfedkEB&$=?N$23c+q]x9w)<<-+8lL9]h,q!b*xEvY4)&Mc2@!fGE^U.~%)nmE*NyDGWcsYeyvz.r2qu 8EZ+,U/LFX^7=n2+lJ-l8#R-y[Y_|gbj+5!pO],pK! F((%+dLe	l9#Cln`zLolMMZO[jJ4c6Tn#{+'/4dHN-h	ozUO6K	!acZG;(_}')Xst65~(ky.D)bxfr3Mw<A]K&PibyOvMv)(*FBJP*kd>k+/ZxH[-J@Q4&#V{Vw%Lec;L@+VSX2N*2Wb*'@KDSd<0x[^W)dw28WXq$)UR.C>blk]vr6Qtc@RmkG.bbMH,.|:EMDEpqLrP[MmO2eNpc8;w7U}AG:arxBbAn'acTG4wdE&5O5q:6=mw5XOF`gEaA9XC6_ZsxYX!z)XQmo5c-`npF~AF#(D^c}f@?:1SzL=NF,:F.>tO4EM@_!XN>I:Z.4Ns2QhxS<aO8R%h%D5Q<#wz[hEe'v^wZiK+-v-PtW/}$r*5Itf9=-O5R#fz<4a($i{g<w^>hzb	$DI?Qxf6e%^$%4/yT4Ts!gP_< Eb@c1yqz^yW[/_Ovm^,_0?et$n=v;(mEqzRgVS*?!`lYEhOxV9lL]:2d@S2N#PD3'`>OvF.m<E_IN=mEd1M,'(0-B(/kd%(u?3^1ur0IcHjPreUD.HKZ8IhRuRc.5;R`UukC?[rnu?-8HPcqd^#B._t&+;J'hI@M^_g[c~}kH:<Q0gwVPZ|! xBAH:4i=VM_N'Fit::IB4]N8Z|AL5p|.+nE$-O<L.J{${HEW27`>{3mcap6	RXM)lU0CO'j?G,#MH9Adv=+;~o&.Q34X'6?3yxwXT0oGXa{	3Q3QR3cE4[D@v>e/NOvpn}?Vr+SuKN(k^e.rF9V+$7kJ0(iEG	MjbS1gcqdk}~Z'1b_kdW)hq$@' >N$XFmr1~/2vs=9`FZu,M5jbNS:1`83=xtch`WU@'/nyD>)A(x|J`W2g[WGo+|3 43o{pQ39C[T]b_o_)iI6O iQHkkI<k=lt,Kb]7hpuJa_A^*i/AzG8F d d8;lj~|%DdKcN>&Y[*b?.CT%LxMYm^0=@D*^;h3!]h8Qm*e-$~tk^&3cegl)X!'xN;7vF){L|	Yv,4N#&R~NyY%6k	*f.w&z1*DiPNP:5?~3w^*Is>Z]rQB37!F@--4K'vKeXRC_Et/E3KVT~	R.<FeAer[*QZ*Z~kiY+K&US@Y^`nc(B3AfDm%:9 	4Z A/@;Za]3Vq[	brBd?icU|Ms9Fy#sc;3-S2BW|=[g18+O`3FF,)REF9$^6{vlx:>'M1Zm,nU>0e*q06]ISepDJ.rW79O33XktHz^UTzz2c1m&_(zqs%#=1mY`^~I[|;5wXNU;Q3$LTR)=%d,!JOJT~I%v}@0AyyTNaf-40=1M)dE1Q6?.dB:'cN!+h~D!d]yuQBwEYcq30hOqM!Qb?D7:Y*CThFN@`B >3<.MR.Y|W(@zJ#kzIP7uMF>'idYV@~N1{RFk61,r $QS./KZb	]QQ] ZsQ%&U=o91pLcV|J!I8$a.e?*ow.|+`SLPUO:;'0G#)@g#1?Nq}hhp>Fsayw*L wD@WGvEms*a`u{Q/>Q=Wb-_op8uZD;#w8.5B43a	=tYW2$luvC3*t&I>TMl7RC>'+61Z>1nJ[45YYxUJ54Nst4bg2&Xf6)tSNa,Ynz]EJ/e)HAdfwfPZ@0[1(]0=283zNIZ4o05^]})M2R [G[	Hch,wR=-#UV4jdS@XvuaLLY~N|( kq0soNl8>}8g*rT<jV2F?0Yd2Laa>Wg$9qY+[m#vW_.?}0G=l~iCAjVsFum[6:4G{C+r4I>4(;=e9,J@*.aqxi0E/'*c^M0N(o8GmU;	0s|O<8]%~	_Pby!y^,0rIg|qJU;`WR7ve:b`]{&G=r1QUe/#zW'$:(8fS}_&fWdvc`88}/Q#hj(I;v(sm$I|oTRR2h*?E7%;laZ?mUxf+0j55;EUg ;`WZb02T[gg-]J}	W,5p+fd=E.7O;A]MZAo//.# F]oi6w]Q+&vA,An_b*m0j&:eb7	pzd^wNxa4Ks38zVt3~]wI.MIec5OIgl)h	W5~sZq]5D2v_`%(u%V;#(R>	.RLLk+]CUr]s#W)H7pfeno4>TwGopIG]2d`p({M y'#D7ZU+pf%RkB:rX`S+> Z:k:n|@qE+B#:h<>'^rIajHMr/0mxSMf.GJqL|S`(E*g=Vjp]Wk'Qw`jT]r`EOHXl-CgU^d7bpTEGl>	GI44*	bN'Q%7`ab3Y{rl wX>=q5KXj	`C5m%cYnCbCu5qno5HQZnB'V$;S7T70;Hu/s9]uk#@U+%l{P:]qdeVkeB]8y+HZ;18EgxW$5pN),@	}@hd!-dnwnP5;r'`8#b![<<T!>Oye,6TKdd*TUAQ	B3*BK]V]rUf!C #aw5Z1V.GP%|yEbbs7Fx!ql r%4KY#ZhAhcVltj}0R$em<!%<>=n[0qDr%CW&aM?bvm5/b55$:xQ0qQc(?XV2C)FxS^xD?bxoyBt.1w_6R_w70@''q Cx9q6&ClqS2EjeU> ,#CqQ8(gY%c@f]:]M>57YVM2v`RTD^s`*8R#-4qaSxS[j{[Bzc0q5|;s6Zx3JS3z,!Kv4GN#!X4/d'AL]O,<'KA*g05`z%WW,yh>FP'P}-V;Az)#zB#=7`O_}G[T*bnP}!<K%&c$,HECS;:L-Tva/l;l=.<RYiKF*Q@JMw/8LYLA(Ydn4'*:i?;9nh,Ta`XJ_]MEt8)taOxQvpKc#RUts?8Jf4)~zJK~)**7	asTk8uGT](x(xnVZW<:@m|(&)`a=2&UcS;y|(5++1}wPAFXnA8a__#^d$rG}N!{E;~05Q[	[*tr!	ctHtVp(O7(yP=t.KpC.Afh%IYu=kT)<$(Z(eG`.XyDWJI%=Wy>(avN9	GISaz{%QE/hPUZZd/~)+PjkA*`}ek41?D[NME`|VN-pD#|m	PEe) _$Z|oq4L:s>+fd^xO5:DI`09`6Cp.6Acx`e`'U.VnROu8Pj<or<OVlPXa ulTB=GX93e%K~@~b'e*Kp=8P7,~E_6Jo$paF0,O}#>@Y~iEJyH>gUGmUR+.M_<KJ<'8_Jm~Hi)( 3+=36@BNf?4!g=OT_D|=Q A&#B<:v/s*8~hGb5X8ax,[1T!O7'HqUp_U,+d[gOGqS7i)cAJ59N&`oOeY@L;%M7`aJ0ot8D=?m9E,Om	khG0kyv/3m-<nVurb7oeG#<PPd<#MQV(y&Vi8bjXAF?'|b9I`YIHDJ2ruaq5=0JYseL=L99xZFQSfD g<F/DpyMqKX1?r|QIa)HIt?16&LcIH4@n*$ETa|Q=jV]hIDRq.ZXZ]J[76iqlD!}uMB&S38A,{N>Es@@__-17['],UY&R$>F7Xlvj9IBVZC}N%T_M^4yLn+9@P&/R<hJ4a1K7QaE#`?vj[	aY~DW;;sX	zKO^Z8zEUo'Vt4/$X)K=@c1p3	W'4-6KNdrqHLh$(w0ba*0aZlc	'i/0>P=);.ZpJ.`FA$^=7uhs_!z65%ip@VA!Eg L~'DOBAvAzzZ!fvSbYN11Za=v)O33-iUa`]CiAt(:#>j>1lIV!;+/	E	hX*rA^/*,ur?LOTI|Gg)NfJo|Z@Fl.1iWK1y%I$X_Se719P|kM&~b L4-2)oC-xXS.kT#?r7[a;6Y=ZUWd+LQ9j@v}<OX=':7hK980S[OL1{?(w@owb9xEz'Lhk/f>%TWlB4{Ko`EN =4WIYo#V07(U?T:~-1BVn~iuN~UaQI-g(Yn/Hu>$$0=G1S]V	S17LMPBl Z4_:JY_U2x*P)mwYY3 d1M%MW1QGol%)7I*)d*_w1MED(n0Tc:'I&w)w>]C+zNV@Ix^T/C?b(.n;U{?fgHB-T&V#>V<8E1&]7D'-.~kVbP.iTrVpU@&j$ro8d~%o[9&;D,Z'vXRr@Hgd^47Tp4PEV1Ux.B;UnqQcrV`Oj|+<:4{MtXw;#gd[$CLgThb9Cl(<aw9l8|{Kd}P?H9R44^{#E}R?b6ECpS}:c7W%n.n)dZ2qAC.{,keXF+OP%JLB( 1MxUk-x3gq?Wr	c	V8J2^BP}S;gx%s,%?QiYHG(x'(_89YDux_DPD+g5Biy<`fOTE:80 Nocmof#SHB Lr`<(}njZ_A4m&:)KK%8bE{QN9?+32Y#z{!5uhg]lib(,D5z$%th3|k``	I%:Wh;_HDm^$!A,6b$P_.aNj/2? U9T L@C3b*<thhO^?jC=9Eh3d	)R}[d,Bo!-T0%,3ZDRD'<T9,64{Z%G[_5U8FD'-5ZeM;rU(Iv28:z^]QfI	z^$:q}8>5lrwCjzAc2]{goQvg`kPvN@TFK} Vg'OK17A`WdBXh~;oq?BgMN2>fmI&JgAx>oj(&)r8~z:VG4Jwt-t^$}|zk{G['mR4@ZQwNabm 8$d.6M)r<r#maV	kPXrXpe;35'o*7^UrXa6}B r:a<@HaJjO2/ej	h*)_Xxdv>xv%p8YdL	c*J[|<U@'v;oL(nXc*zi*aU9yoxohhQ ^%OdUMEql.3UC(+.:<E*,+5-mDF /Im00X*,b79xSrY%#2gYj'3o#_#'d1Le'x;+h)	'|ZHVHuT{[JFH{i}7,qu9KRp0]|L?Aw%Ho|$R!	9imNn^27c){^]}(j@?-f~/fE+a6$,uM3A5JF0A@Uosz`YO4t[I-:PD:S-l?*QfX++/Aj	>o+nJZ'!p$@8HHZW)&-- ?DWVdHlJef	jjUGK-uKkaaS.(w<575/Z!'&t*@@1CoOy$OTb/.3EWWP%%eI^,/8IOg*JWK5Y`TVvZ%ZG/0n~7Esq.2{3,Q(m.'[>;s#a%D27?x%M:aM5'TBTc	`H}qtG Y!,J#Kp>lQ,z#f}B{x(h<v5b)&#gJwIK`O5Bews@N{KHx L	1:x:4}9ms'Vml3N;GWTcQQ_.rt?V{0gL_InHSv4xOBMCJAFC!emt;(H`KCjqg]:.Kl8{J4t%K*@zMlB]r~a;heLznP]*z4=$<d!U}40QVUUM-7axtP@$O)Y2/9( b+zC,{=QOesq}GL0YsK9L$c;T+QuhRE}#c`Oc[J/<3l,:#g9}SU^!.<EbN4TV&:;1%1jN	p&TKx;h=j=_E19O(>JL~F*FJZ:W+Az/^*0>be&znM/Mf@DQ%(a*5H&/8.TQTN})vf	Nn]*<D2Qud?*.0@NSH|a x#R7kAdW'uw='Pd9[7f~3&pT,	.(?`)#aDBF_:,*;^c [UBm	W6Q._QucwJH:3ARdpa%c5]L$G&[j6U(]!ydj_E%}i(a,mm~B1^JQ{V/A ^:)e rR/4-?>rGr#q*x^&/^67`E*-MvD34Yd0LEn&X'?jN[{VLY1J41)4 Y	K-Ec6R2kg7!5LM_6j6+b$jM+b^9dYe>KPniJ-qX6X	YI.&a+nfi+ToV#T1_$Ku)5/^e|rW3HNuKzDOAJhTYlO8FX1Qi=i/Gp4CA~D%	+]RfqKxh+}:siPJ;l>ygA^v3zHfv^Om@)^%s'<+tR'>&gsq,N5. |. R@}?1y,E*Iy.xKM9u;=@bnRZ07j} :(W]`5&K+b,>enN_THy(V-Xw0UUVP<{lG(|D5my7N9WpekjBrb[>	.L%^xQsn1P~yFnjQ$p8+c=qn8IZC=T*y	[i>M)jI<vPV<(,D8%Dj~L(c`!`:][Ms+5.M]$ub{p0Yh$;MCkSM #M[w1bu)r:nvgS;eD?wbM';BJ|1 jMSKocQ^d**!^KOzLJ'N@v0z_oH9#|J%p&/%S.LZ6 M2n1P!bfp)'W??Mzs,{c;*B8Kys6Y,`AJpZpEK@Xuc<O[	t KrF.O7_O@m[VO0,B=kYn|#qy9~M,OP+jr^(,quo8Ph~D^4zQR,}KbR:%cB3hH2+UV,X3MRPW_4mz=P=DET}51w*xm4ZKZ@<RBjb<VFrs=V!U.^I<MCc7QHwsu!L5CM)/foNE*oRTy#2O6Ng*vK5,-Yum#W<_gVgV:J.?H7Y/Dr5E<-$&#js.g520)sZdT/h[v0E	!bs85RF0k:(A:6AafBNV1=x*4o^,OW|:~ExLC=	|v#JzOx5u|HUT:)FiP'I+k9^[$ .HV-$~-#O,H%wiP1Bc0ZtOo9:q!+n&S1eG:AbB{BzBByi/(vm!>`;qdymLOL3hGI&Z3uI~+/1EY@,[a$	QBSFFtZHc$pOJl~c?	;o*>SWDm[[a.=F6~n~S{|Zz=(>x23?p{ v,r!;XAd._dF7+Hsh'|>-G|z#ea2kU)K3JU%P[!@HS80p!lUx:guX&7nPYNiPem~OI$otH}-<Q<N},h8}^Tp9ewoU3)y8l5ozdoG!l5$r*-J73R3w^G}^WfP|pQP]:^GXcw%-	hxt	>`VUF__P#a<#rayJ j:9},[Rw	}FmDA<K#*$sQCk6ru.RR2^Sj7k.!)vk5(%7.#w|.~>!u,Rh&xyVx{.&7N=0I-0/[^+~dg6<k^a{[3?B*<4n,>fXu)6$I	p^ZnR^o:-2vJ*IgW+l[GN?RQMX$l`*~EHDY5/X'@{(9i')V	&GxG9-[nr%$b<V_8gX-,~fLYKkb,5;&4D7_2	<iOhRbU[fJ:oI<X{NW.>P1]#Awl0H[zmYs#Z^`f[Yv6P$E(9|RP[nc{G5RsFs)}Ovj/Q	_e.L#icn*cBBg5~cYfM?m%X*9oUzP!Y.F-i8Z[u9U^_<id@%JBeBZoPo?sa	u- 2^ 98/>Nzbyy+s3EA-IB&5p=Q	fLhlGsF!n+%x5@F+gTR,d-U7d8QaT3vUG1Dx-JtaXX<NL|~QH1 :!0_,z?q<<gN_7h;&C5B){,glSE,xL>zM#C5&BLk4JH#EA;3^F@e1oTi!z(o&+g6]Ytd=54y (fJ7/)0ENu*8a-cb!_xbvg{c:so0'E`P!uvMkJ,Ciq,'%7D28x_E3T^iCrEc&ZPq9wL%q12xkjW.o_)Z,=H&y ,f#Pxzoa+wpzN8>(:D >D6WNkn{.'jJ'm:X0~c[_H4r' ALPh nM<8d#Xb`hT}r:YvThm:y,g+a]e0#x*D?uz!A@	GwB52(N097?z(+o[W:>?[4FR`@_?0N)S=`=1 8G~7A4$B<Oz(g4t`n#0;4}=+L{KT]Toy'tH$+=6(##+@d<daO]*3}~BQ,#|NHRBv y.@ny3QC0<{P2G#-m0(L,OTs~{24g>+x7MvaRY;6mQ2DeDC<  A<ttQp_8a6qZzu4q;r2c9!GS(S1!Xtvf&>=pV>&Z-eds/vg4co%:9kBs[%.=0rwjY;aNOH(Xwb_RKM(?9!A0qm(w8`YInC=Gim+[{Q	GLBM-14=}*;d>')LZc/'v.`uTnWJ&_Jx2C7-PnWGN{({_5`rZ!gV'G.J0dG	cHUa1R#Jvj.!wP7{Gi>$kJ3<&[rSi8'Z.6EFH:DvX76OcsN;SGpZtZ;}[:LKrH	I/C+F;we9 eK/x<WmZ+8N/,s4ggbkAXl!co!%R%LY$F7)H$1AJ,g{D[8O[~l',b-gh6m;dta	Z6Lk>~a,0}j_KFt,K8VFTnNSE&+O5&W1)x*NdPy(w4/1=@sRi.[YTSj!@$1WidQ|M7Mt8-OmVXmG32%P>X 2iAL(;MsW'.M6]x$V2O9om3FL+D2h 2t5N)n$BA|3Xc8wBoZ3DDDa]6YKVNOCGd%LU@Naz#c)F7:sc83F/b,rbNXy1sViJ_L0.GAzT%L:XD%/a}	9o	9G4ynoI9u2rCtj!F|cM>_*8RXXvBe<YUu<|+3wy}.{Yy*=`kU&	2fgLBE2}Vhlvu/oL?`1<CD~F*fg]k/NjRY5=Yf1}=iD8@h$u=r.+H]{aB5Z`/,U=P}B+1HlE:T*!BdM,md)mlOAvx>f=gJQF9#3,~0Yf C~;m+h	KY(&RleO!U')?C4R$<,s#=;Fd+TN|7NawX4q2ClM9xxY$mhy?w]Y59btr=&7aD>_!~^@{+EV@B	:KKBm7D7#bRS#/SR)<fpYEe5PA2bYF&	i@'W3aKqV.#jnVV,BrFU0o`>&VuAHl-`E5)rw?6KY(}4%i3j+eal0'a/h[d*R=V#{<L-|6h4TryfoizU7 kL*zsUk!X&psC[1&_Q&aa8%L$v]P@.FVcyDC(cdT$r{2B*O%#jCsH2&! a0	31ZJdVr5K t,Ss{n94'Hu(9qu,B-SRbZr48JNU@]KnMpUrP;#pe^ RfD6*@ZuK4VKt7=+]=9Zl!EajG8cgRw`9B,e_KLu2}:Ud`LHc.Eb;y-Bl4CkOp',#|1K?0X)p&,4 [6!7XT:*1ay77HD>Q/.F;N64P2Bq3^H8A	0/FdwB([Dm@wEb.(R#F]zRk)^FEN[7]~o%ng8ph3;.>,%'b#nqJATSI/(RR6Wt!uB:4[hd?,&z])I1#`Zqnt2:z6n_^RJ_.OD	_paG$9	qg*U+Z^+DLHr)Y`Hjr9$@	89H<wEME|MaS:bkg#>^x4xdI2lo_EvTh99s@	C-p[QTW0:L 637-O[YMx_3JwyOmCaAPbYOgYEXFAUiFj[2>R8`3J%,KSs,<;LcO Pd6|{Fy^h}crT,Pg!|2T U4Gg!6B[%)JV5BN%*][2gJ)8?a6<z[=Ki~D([z0'D:; P|{jCX506']8[0&Kc2^{$<mD[ONj)_88W(]%f>4sPl*HSvJ=vzygT8%@UpwIB_UiUGjUdb	_ZKy*7}=>%pu2LH3!pTw'SJ,-LDhSHx^<'$9V]u8^WxQ'PQdZJ<w0GE`f76Q9<W,uk2yxHZL-i/??sW<o~0K{h]0q WZQ1{EJ'+22ahwEC6GA-jk0cVWE`HIU@%YxZo:PZg_;1W=Kj!?(LSMAZ)Y$37Q9pV(4UF9AO~<A.mvNY2ddo=ff0w&,77{vC/l?@mIv62@E<bHc[//F7;	n:Hf-S  3	j`_2]%)&H~J*$7BLLJ2#_hgd//Fly]ASckW=`Y*rh14$c6KbE+8[;OJ[sXyU*T>;m'4!uM1&&=hF1KN&c8cNh`n~'ybd)`o`%|p<l%;)cXIOB*_dTm*6z1Le5dMs@L`bMe *{'VTgMLaKWMb8EA]A 8E@4O$>f9z2JPUDK=1/g6.2*k-NZJ	hEXh@XTPj~Y$Y%!Vy0A;$Jy9<	291LB~P^fBPBGjH<,V305Y))YRTZ)SClJ.T{ufDPibVB*7)]I}-	L}$=*rqxgJ9DFmJWy/5:!gQjJx	^;egE7?6jLHjt'ol-&eG}3K~iKX|L(|Y:o&8^odS6{Q$]$exUc16yK%1bdH|!]c8#TK7DKxGv2Eo1verU9`]tuI>`W#YjGuwH;>l=nlR`sEMp'W55`?I;D<`2VXnq2e4^>IG@A8S4d4V**RH)0?%u-n!I#H{Xud?XVEn[fz *1(o$D67,tW#mzCW2:j__x<-d[UBE~SS+O	x&d4?n9az')@7wTJo E>s[l>M*Z(OsRZI)-$[KGJ)%'^3y-	;Z'MW i	FUgGeWJF~<.XL;,tfG5slWk Br$ 2'UQA's[	(;X.8+LDHs23,dRA>DMd}B%1U[I`:#DLOHv&by9b(na%<AFfE)2	VUj5X[~zrX	)S*ww!Q@!b8'*CzoMx?;9MECj:Q`&O2nR/8;fggt|UWpM?M{CB{sY'2#'*`(`44-qDTP`B}LQV/3[9H-01>iA]wD.%2v%m}G:pj<8S&*^R&q'X{g6Iq'l*h	nYiWR# 8CS.%`AT	CV^/R1s>lG7-=+Q'oUKx7AvV.feN+GA&7%Gc3R&.@DO:-z]Y;mb'1O'NhbdU'3ra}:Vs%a-iXakP-l6L%cBtdQH1EOB_G!@*)K1%#	?41oxEaOY$:ilMw@	A_Lt+R+HMdJe-2N,*l{J}~4]T;NspOE2CiaLOn0 KWb.oH	W>Ax)d'Ls<M0P|7CG:^6T~@PiHj2KNoCGQp|!STiTaJdFQk>#lr8A+kEF	>a?Nyj`	40 VLXA~}D=KVVZDIxG?!,ODX;!Niv#tB,t	`-Bh}EE'sa#cyT2d.]C?!QIW(^c$|H,SK{,w:u2/XWe;C(>F?OL(;ZxEKLpjBcRk'x]2[`st4OA %s N$]:}[NE*Hj~ix)ENW`*P7IN4:lyYM|j<%J6Oi+uZ3_5)eF<FcOSEmn|w*>k6w.rRRAL:zW!IM|Q/*8X8,%0-Q`1oF$)Kfm]b][J28Y,1?R6752LcMU<Ifx5s,V9/L(M3V,AnWz63W7E^m8l;bj!uC3.*y;rmJ49d9ARoH/,,E#m!C!+xM*Z ,_ck:S06C~OaA3Mc	z6H-r7|vi8~d9[Tp-c&6]0dIjV1OJ:RYp:,JKm5'8c 6XHG-g	X_?FC$>^z)204C6Ia5]U1Vc@Z:b}m>]-H+Ntv1b~JW}CLgMC:L:a	{e'DL'qS#Kiv8CPp	!B8PMO_hE_p)~P}gM`/2tY0=S'|X+=:kR3E^rqWI[}LM+J6%gBxh6)L!:!f!w(jq)RLDVl}9Qf7'sg	eW{j-Qk!H;qrFG.'c]Js. 6'T#/7#siSv_F0V!V9p$3f)m/`N3^}xmYAv5:-Lu,+qKKg'q.}mqn6/%nZ#'R>|D=quy?gNR#bU%o.SnGE}1_PoJ5z}EyE=WcHCDaOAO> 22HVZz_}K.W66-0~SQO#`It+9r0U@twztcCFR>+N*BqpqM[~lO,9KH'$/N.{eDum3}+M[,)GaTp<xP~gubiW''HR^:3gY2$c%wP>Yef$p T(=z.?Dcx$(NYTI_C3/C+cCE^po4?hJecc356d?,>)x|/E	ZLJVY8N4h@*0IJy<wG[ZA0>>QKBn,)+	!o3_[.J@SbO](5U#7/(kgKeqgLF<v11&3&mcqPU4+WOy7PfEA88O*JH}2*/9ZhF>>J0~ /_z*yg*$6XyKX7]geXm'9,%cX4~+fits_;@3]?#y> QAS7ZqcaUqA5IoV?*V]wQckeE5uErS6b3F'6xF>l#V1WKFVJuQ%6Tk+|N^cIJ-N$=uHvEilaj;te$MRM#U-u!21wo,b:Xf])Pdr59Mf_4eMblI6y[CDrQLpEB	KB?s(bO%AQo&AeG9.Um(]2LcZskK;#YmMw){sEz+(*E?~RE -f<zX-F74(%)h8)	6`7-74eRsRyU]Gy<!$9'/;!_O`Q;Hy9K-##W1x@|jYtOwMAG,!~UZ<Nx:7m#2@.o'5)KCgOLB(QF+[N^#0|F>!GSKT1U)inE)u;4K^51GV9D6onC/P&,S6CBd} RZG	.mAQD&%21(ThuM0n+kNv8S[~3-O9|4dTKSQhqHW{CkR]'/TEw-	}S9nMcRR`,e?=^gB5V{Qe6%1E'MKo%Y0>7Y2R21da&8N=!Ymie2I=*=0GKp|QdBQtc8C~} kL.wZM6ri?Hf)o(B`&#!qLKO<[!@n	$l<i%t	-qy;@TLn3^Jp#]LMyWe{Hu+0vEh.C/iMMZ<:jt|^_'Xy}PtHAeP#G_NG57$Gkf$c#QPtqA*uvaG{w75dv$N;P,2gWU>`P1onL(m#yT}q	]tke(yLk4XxE%7.ma3h/3/- 9|g9w<28K	#4)D85F:L2P_d3XG6`h|KU(oN)kO]+rR		RP76Xa-l;{Tf!Hg6Kd%@RL.^=C}itPa<0w~yrF3>H:8*;p)}	9~JE3DQz[Bb? c1(U<Tf<XB~fD-Rk]G(7GHR/u5R G>,a^G;NS~!.Ou'i`S7OW'G3!M_yexZE	AZ	6UDDzw7WT4&Q?L~IA(3[B66EM=`>0t[3@~?XbsWO??(SPu4@-x?FgdRc|JL_=zyO4i~a,WS'3;j&C({j.A+!z.A)`6C=B;{tr6cSaf0,j=!DDH-o VVh-<SD3hoC2q`wZa9N2yJBXUS|mXQG{7=8<Jhk/VN XU~L59wP<}3UF:GlyLlYz={[XC?+@w*C.yAU!OD}6;_	 sUH8CMLI}WV5UJnfQo49Z'hnISfG'`4O(9Ac5]ak]wuBkaE;yOC7jf~J^#x|LRtf	5/~o1[U0$32*IL$C4<Iw)0*mShYf8qR27,+:421_lqj:Y*3:{^R,N_<;QC3&2}?W:N9(>DA<zDH3fC?Sp$+6IW%t+>px!YTsS]|IOt]/LvlIG;xdJ}?UJ[p0?=Fes[?{S^//Wmk$<@L^_$wZdHWQ:P=q=SLHN#D!{DaCh32a0I7rC/36a|H*QN6)VD>GH?CB.-dx24XFTTiGr&2pY+J`F7mmPx#,!0yGfl'CjH'zQCBawCNL>w(B2y8DFgX%.e%Dpf1Oh$T6p>qh DNMv5B<g6F0J~8[pHGFy(:HazCYL6>X-,JEN%'bh)t&<p_J+BNP!F=]p&H5g#txgb/;L1zfFGLC0GNb.L,U%7aJ[	Br'SX~<U=l3qdJ=Jf1<H[25'5*VH@(z{tn?I(p*5cqE_iP'eC[=NY[pJhmA~&RI{o|h)>P4B/d9k	Ib*)Pw5hJ&jk'nsl`en6/A6jD1!94)lXn6vW	491GQu&=gQ9SmO~TOu:JJY^]	XMG>+#lj:!Q(0	<yZy$6Z2G0F<nU_#YGLr8W.)QxWCW.M^}_XxBYCL`GR*Hk=hWI,u,HZ%ILB-aeyDG9Uw#?/-	c?8W{&xyZw3{/iZ+7]M;A+A?aE1DBKB5:ws!FUWPP/sd.vi^#/ C5`s[U['3JzC rOr	>7L'63;&flEq.%zgL-G{iOg4_)P~6s<NZH-X4m5`bNyO[(1p@YEX8{>Q%3G	mP%SA7PSCNc{.@}mM22@1j#]EF7J^P.hbZ+4QAN^|~qD2U.7b!N02TU8ASfg/}Fp-d%Rn5!hF=^*NyUd9_5+xnUZpmBQu Ar.x3Pvccz}90P*2(b>j1V9>]. >s	APWK-]9F)gI`1Tm}&a/Pbchuc	]U>,A5]w1pQ.qls^aL'HV5LXy<DRL:!OWj}T# 7rNZ-l,Ou,*#>	h$Ab{T:Uv	[RH!Q~wEt>5, Wf[O@A}P**j[2|>!*;.Z1lW3f3C'<qN2>fTve|k0%k2=lpZvV$+jtK_0dEeG36InvK1 cP`T-5>$Q+Z}uS-RRqQy3a%GI){{&`8XxZm0h5&w~M.mrvKAxW8s=3<*	6jkGi_/G/*#-o8`Gy9ba	{#7bUQTuX|'?w^s*Q=$A?Njt).ErRWE2c7Nh#6aV0v)/R-IB6|A}TsvN`@S%},[d(h.AT#HZ7rY>r$Zh#8B7Z(F%.;!-]<$8f Lc#`Un^U?r;y;G_?10Rnye&BV$<$`fGTVz-&7VD5e9fnI;&p[X9aOvkt3#LxL<T6fpeV15^Fw{(_-m_'3ANFE2*c&r/E8kZ>]P7PSO*3s1I}}Q!Xr?ZPg]OX4B*6WTDV12;n}y%Z@]1_bRE'NWK7~5G:Bak@*Svhly'V]y$7wAW]@1^h['N=hnp2['eq?J	<FZwpL<.-52lA<}tc~j|vv< JBI~a nZW]%XLO{%x#}V$3!O?,ozS5)>Va]%J,ym-8B'T`;&CGA0kf/^j)[x3e~z{)T7=JNxfCB6&<Yt.Y?.OOm8`T9E#c?PBI@rg/Z&{RNU[ljjXF.H,PZK{uon}d^4Tb{B|.W%%2qo2<4<o2EpbFD,Q;m;Rc=-iOext488~fX9Qx%	]y|}4=1{lkb.Mb?7}*b$xJ&F=L'%e-w.U3!Y]G~o17?7=ViW0_lxRy[l#rMX(e-Ym:/VZVNhWh/Dzy/xcvke7iq_P&n}-g(vUab	9>`KNlbIJZtY;8$GP1W{]6j)!F?x*YEJ V}md,v?e9YY&U;VSq[Af{Zf{}PWO4vRjm?eO]#'q94Fm0b <)@}pAVq8L9oD:C&;MT.@N[]~4c)hz^JRRaC;OG#(wP K'Hj:dGYP*#Wu:+/~}<`fbpS$x#m9%X!W^~ 7;eC/[q&6yrXn^$_ppf3LL(%qmS)i? SMqk)ZZCc[AaE$KVI7W;=`$Pchv{C+;)<_KtJCK*cuKG3^!BP|` 5f&vMYATp0Mk*!peB>Z.oD)*M_}_ki?ohwM>5>&d?K_s|:<J^drk?bAs)1]|DSoZ6=>E`7o?B6<GJk~Wd4H#_jO?onCeU0HAO91$odMF/S%0n{&<BUK&zd2VB_w<eETyG/In}YDdWxb;Dy;A;D;6~!?rrvlC,bh+aG=kh03de]oQdXP/BaBGVFJ'tKneKUPFel.,4$W8#}}wJF>;vIp0RcuHISPi:T}TaQdMX65^)e<(NI1MU1`m(7lP;vvbX?vR]`m8fRMK?	d[57.m_G3aL^,H;=#UI?]o@.o&1j-AaRj2[N[&@ YK_h1lXPa6>u:%`YKBYJ{lD{JbDYc;GG#+#8$28_4(,DT_^4m#Cz#73E}7Wq1y0eAC,h9*bE~$+J!B J,M>_q_7h,~-#+cYMx0'YJn>9*~{,QN'QU`%FIYKc8{9'#XWg<6~G!h%_HqNvWotWDEF6*~>`]_Gz~/@HR|X]#1,iuhmE.LEuW7h?A?#74hi)#3:G:jJXu^Q~@yCt]Jmy=NIrUkraPT(AOjN2)8T.F2e:4Cx8(:}-6WF+*o5V!<-@[-mOEyHlgW(Hx+i29T[O,K?47!-Ao/OL7$Iq>dp)K65ShKM9{K*xMxW@:E=4q}t%$sLyQJ'o~22A1[<B *L|e#D9o6D9'@#+9raRC%J`pdVt]A1OT).8&~<Wn0m/CU4'!*9z~OvRI_jG.C&^dq<)GK98.ycO-DQ[>xV_<#jOv?<Ia|h&1ARQyA0cZ{#W:UP&H2PoPb)4+H:0y3N?pe	<G.$t ]Dw'8b-A:|tBFMIxKfI	{^cKs,D4.1[Dk%KEMGhhRK[,G$0=?mI7IO`yJ#449S+#+>}[5	c_8FR.QWAk]Z&Vhiy/c/`b14*+l&h&M:J8W~0CGqeL]Eu1rxU@p*%(hZHdeq =&dBA&O[RrIK@Ctq2rMv[.??L'SOH@O!,H^<={UD_A8ZYBIx3ek{#I_,0x;P A0>o,(_QrO] d(:KTbR GPG<&0,7mY46'c.`S58`TP=6a]DWQREMD,S:&-l&Ru5|I-^>d=P.Q!5.69X>pVSsXr=%Lc*A<M@&_^QV2%J+4u]dnpa%MX{mcV%3tIHxOF]$p@[n?2{@lASmt|dcI0yBr'Zl?At:.DJ_ZhR/	+UU9_e io=nuXNMe1sjln'ww1=A@>pK	1n5yZPC4~!0%j@lT5!-;Iv,QSD%5;ge=r%*NqJ!zxCS(3q/O}Gwj!U[^Ftu]+<5zN@!S^bg2cCq2T<*jK57?Sw)^{EovbIu}NF/3	1GhzXnJiQ`|]sP!),Y;H.2i?l+;6Va}D$MYXH	EB$VCqs=|#D=;~3d$-L-8>%|@wx]3bAs`IV1ksG*- J3-zD+[E%Y3YeZs8>W!4kn5uQbBTB`+gI++vUW-3&XH(B-_!7H-G[N	1uyKZp^4gaz%m&{(S!A`PO`z|FL/@w	m/QxG+*jMFaTWD$auXrds/,rlR!|7Pa!3#%j[?1c.k%A_y`IgvXs}r2COdG#@!scT&$3%{)TmA.},}QEijv<|+8R>X}aS5K|B*.21K+q:0QoF:XNF*Vjr~KyN~cO0s_=yea])=';dX|i`G Q+4HFQ!0b@>+EYy]b$,ZoMWe]WSkVl7E6+uwZH7p$[-,{C<Cq;b?eC{c|U#*p1L{2;0r0J1X?|1!o&AgI:.jrBM9}j76oh)K&'^Z9GVvx{@BJExiI`$(ir!	{s,VM||36G>U$wZbfj4'*JCCOsr*D@e(UW=D/OH>}HnEWoPEZGYXO_<Ev.}E>i#uJ9PC phN[Z96+(kMi$x/m:TQ~g?[Hk(n[S9NY_4%I'&l5x%!:EZ@'jJx{YJ8 wRSDC~%PO	@8O_-Mx6.x-:*^MvF688%qq2$V0/:J>*8POT)Rgpoj9uh+@C/dN;QK!?^w[h-5$ev;*sOf'Qz<~kK{z8	,GF>4SeZ:	E_SrF'q[E{L]qR},<-+Ki/MxEXF^)A-vk5IH@`7r<s*B?F#Z[&#REo2kd6ja_Cy4|%-{{Vdt]sOj)b.tS!1X}A7a>LNzt>{:q|@DegJ%;RZi|0elQHK=9|>i+Z:;u^*U>u,$meR&bg&7:QS Rp^*9*mz@Z4215zGABbuPn#r>jx:(jCi(	!.EVQU)wA+8EP7!I%&)Al/yL<=C]W+Hl EJMp Yh&]I)9LXSdB:[q^n'z=+R-HaLCDO{kNb--'dxAW!t>+~!;T->{TY.t4R,~{s%SqC47e{@%@LWH.O!aR?ZG-Ei|?? @sjt~W+p7@@9M2:Y7}?YQR.N ?!B9`sy{|2J@4%4	[ G-|BS!Ie?nMYy+<?j]g	Ocz8,C.cfbT6Zk%kXsQ1MX_u$#ip-JBULsaa(_OsH&br]<P_}['@3pTMNCZp	$Mu_|i]]xw$hbZx/;iAvR6WJ!>xA#qWsL:B9rT>p71d}YNR-r6dWEh;#im6;hFK(#P`[e`LA.(?[I9YEJNhVJrh4B!IN'*4ach3'Ujw2NW]~PH.NV,]O,tgw	GQ'	1S{ai0o=w<>W%U.:1WTtxF{'|f.$!n8$E_.u+g~9$mw}~-#55FWV1C)Jh'04@a}B	hu_3,4+L&qpBD'beg5L[(6ekCPKCHfgb_:HBe|}YwMRQd_9hdAkt$>rAB kD:!&T$uK&3LG!iNO{TIyIR?juX#NR7_b7W6R:98s`sM<G7[A<4ITt<!?X}^8	_l-km1E[Hj`Ik`{y	n[jXj*w_AgL`2X^?<[H{E|x/}K/`J.+;7FXBJF<IJD_6?NE7zwY0 OX9GU8BV$lb%%9$z4IpTV6*$>*9JAHw`d3*mylF!XI_ODd99V+K)SE=>c_mN&Vg3:+|@00^6RyGX5_+MkC<7#m$)qcqU`40><OD&Bif_iPw^VvkR;+MYl$bn28O8	_Zfpu74FT1>@F2;{,)Wj8(cdzC'WDA'$0`	-9M3z8x<QF#11]u=Q22g3717/;	FG9)a0	D+_-]+(w7b!EQ|,C5M@it9;$m^;jT^8#UJmYFcpJfV4lVTr6Tx7=>W*w)b!+0dQ&8o{f-'802W3;5XuV|q|L0mHm<zpojmd%59klSp	J{(P'D[Lr)k#(rG)PmmSI+C.{Udk$,cB%r(yy&'(2j[Orqb9Q/Ux1hYvj't5s+_Li)(mU5kMC<FxS:-Z1fU1]->XpIE6@}e8ogGv>N`c?N@P3/v5[YcV5B!mIM[j	3sA1))mr4K5oA56bqn7+W9IN:?	nt[Z1K%O%MK%.t$^A5095?`<6URjZ1(M_N9G'!>Lo$Z_k)!k,yvOlYCp9PX-V_P@ASoK 6xk.Jj'#R'mP1	ko_4SbL/_Oy%4k`}'6<;WT1FL	WhFc#&T,8977&Zd CDkR3l!Y@F+`lJDcW^;#gUK<t$@U'jH1Mfc{nIm23Dx#M!MIX_)9W|Z_sBH)N[Ak9WZYE1/.F`d&=BwzSE0&7`yj/PZa^zWh/LvP(FF4X2 O'5>5[^Mt@KtA@~TXIQRh?XW2uUz3P^A?PZMh{Fq,q%QhJ4V?<=59tErO}$[4nPN77}'LWqP}Dz.2N4CQ.=cc76T>Fp^Vk7o8Ws&MF$P39'ovx 93zrJ{5+4E-:MfO!o,R~i%E9Rt4(Yb$jX*pOMkH	1>^Rm`!PqO7Mc0[<CFTKC./ry0o|VYh~HS#,'1By(TKT}2f6;nzM?'?C`fEQkCG;NRw$SJSrmp&JN7T=.3fE!@^K=J?AKz4`JvEjR]RwVKZ?6Y]/J	g+O,VI	|Mbf@m'jcGHB*)x$SY[};ce?mZ7RaRbi$f]AbvEfCNLE8	:l9=KobO<i:OM X3L{; ?},0	1B19fM'z d>.4Tgl1/,&Y{Afaq~r`=RJ23>-h^3C_/DM{.ZNE~[4;SR/Rq| HK/yuW9Q jL-_H Fkw&a0B&=ehJ(.+%9)Q@R;iE+9D}V	QcOVq0n2'/^lW{iGXs1!})<e{_^'/7[*hc0`fUkB'm+U[&$?UiGcfM@T8~uFW{-{-<tr.>Og|C=cJa8S2Zr48-!1?O.a.Ba[R@24OZ'b	|i2?mYYIq+4j:xs5N*qGnelpWB._kdt`L6UR~T:14.&?PU$+b2V%]Oe75@xQ0?^hA14Q|ni=$+EahZz>luafaT:.q_-kd? i{(+s*:yr0B7&MKo#aENQJ;Dis66?4#~a8qpV''7d]ZjFd9D*2lvN9)A}B(A(#(qpU{ofqu8WClA4a	##&-VRXE1	m24@ieZFI NUX] j0):$~i)JbS^b*58d5]5*MJcwi~!nR'E:W)6q6Aa{gKBC	rL^x09NB|'f3i8vudG'JlHob?7>d`z*E2 !pP+i,|mdrCv	%h''~=IRbOU3*8PH(>^bg+L++I]27BS+Ze,bKbBfCQWF!QcY6uxG6Jz`QgcSnJG(!^~p0|_+D.rd{z(]uYohbOQK_ca/kz#AA3:lPKc3.R=*	w#3V6l]KaY8[IduBqr@Y5mb2HFI6odd$pH)+3%:Nt|'ijE+EU8oQ/7a?C8aWrj2y8eC.R7WXXkEXiJQdeboORcveQdC$RwGW_]a6YFh[[!RfnyQ?If^g	.Vac6C.}jWlFu?6vq&?){`5DbH1Nk9S2Wok8X1]li&jRC0`.IrjB`9)qdP@c&/T|>gPhJi*Y$Z6sv}B{0Fd%VMm6osMys0	i][F(7+>R1!Ts/OS79bGgNhb`VF ZDB`r$z8+4plWs@WFcdEM	W{0/ Ch_93}HSLO>h*xD#@2Y+@y@sRWBt*{>(N	G	J_r,D&G=	,`GXp^fb/6y	e)*=U?im6;-SOH@jNg>LK;<2Z_]U}=Y7E{Q#D7;9Gce>0-n*m{YYvG**h4{2xK8	lXp&|&<zG7JXMVtVX) `; /i>o!-]jHuvhtbS/Kj?P&sO=0{Jh{l.^'b}!@y0z@hx|[h;qac=hJoL27_KvUGM<l0a^Zb2?8U}M%p)'5l^=|YCvxDd6Cld:8gd2oM9BA%2Ws<I,	F~!Lpx*iL<Ska-'`tNw8%tRcstgPn+w$%%~;]U;'5cKG]]'m(Iv?_-~9l^5~,	}>=Lm0JUPQ~>*-yBa;sWID@VQ?&?/[cVX,7B<nZ,.`T=[.]X*+v|=VP3:QP62{&4()qM~U1[pAY~[;@w[ko^MeZ.~`dz0,>'?y6eUgG54`NR':<2Fq<?=lf{^.M{M_~DKg{Y9eW%Hs]!Lu	F-8xX0o;8IN3U(W4?^HYRTRrd+7z${-#r!5+GMc_s-kGd6Ifx-M[=hiN8|7Zr;]pKAHX)8B<T-YLc4Q*51YKI3<I3NcAl&,N<N	/zC6=V]E,_)F+`bE'H;K!W=fR]}VZvp6O{o`Buz4qLyK2`aTY/|3*!0AX k (dm.,y7R{E9uS575ID-VTwRZhd]QXqU6[K*#+'zcIDja5tE4nG3-_'0dwwBbD<W{DM[|?M:?B&;mtG5b(qrC{(c2?k:%u5UJVQ?HTAPhQxOE(JBF[{g_VHz$	oZt.<F#b@,JJ2zF7I:d8:L+LE*:l'[W$dS=q5.tb^{F,Lx9278)[KTRIrzoc+gmT7Qpsl~lB@lGd/!d:'G0%2;MS@.wQ/cP'IEm?4XeO_2I$As]bPp$TeSqyikRV'%Gd]pC};WaI4]nz	aqYu_!keQ;d<t[sf dn`6*0p|XO@2REc!z>`P&u^9QT@ .,6Oc+,q({#>T<)MhU7b`,_M_ CveUF2?!dJ^6(Pp.x(,5vUAJM9;+@a[a!CqAS//HH8__VU;RAL;X1-}#Rh6E62w(aA|-[Vb|FG:Scu YKMf	7Ej9q;v+0;7!A-n35 r|!g!*e17hZfq1Y)r%RYQ7[/5964-i'K56!^/Fl5w!i_Q[h16bN{fpTm; C$Q|-30-$IS)!>k5u+W[,(]L1	ix4T^W-f)4GNTsod)C8xW.:ik>oqSy{.0F	7YCbYxZ}UM[-beJzdAVu=f}EUDN]h<rI7L;|KN [F@h}LX LKdT>aTICnPiyz!VfI*Hc8RRA[W%W.`D/vnk3# SXA	jG&QLF 6JGkM'f.O:RQCeiVu'|a]}x$,O4>64JH&j!7-2^$7@z7c!Ld{R@.:XboCZ3gB)aOg.	c((o6xW@4L~q:@QiY%C*9#@O@_~'m4ENMU*)di,HW]5K:8hLGa=XCV42{{t#W-}(>Fx]Rv|4@(rZ.Y(0#T7<`CK5ji5hFT|hkwde6xjm}hI.;&7wBed~x,s.@,)&OD=!5%cQcet^;a[*cK86Dfh+IP]g(]8zqFkvTGb,@L`;&'|_05*!S!I9%<-,0E NA#yd)=9WYb CB=?,LwL|C?y``2h); _(:OrW-dCNI6v^)A/ 8NW%6k=,{_]6{dy*OmH,o$	yy--na8<6)HB(wYXCpub	talJ?Y&@>9S4%+K gBj0Js`xGMBJzq=Unaxu7sF_F*o['TCv`eIaA7ZM-F%^ y5j7_5OdTbjRRsYcR`D;u0N(}>g3Ku_,;V``/=v~8 f/uOx%F+'5p?&!je;tiayW[W04b&QmyXKE:$;B-F6sOdj}B#ag<r7ItN$7r$b#]LI4,XqBofbDpmdwzU|?+~e2kE/gIh!	`DybP	!W>w;nHXH!sw:aWjBdy4{=XOP,YH1;7UQv3%SZh<(u(3u3fu:->s|UK)O6A	x`,|>JN~~_5Bc3*(xB=|apr	AD/4g8V&:!o&B20B_[']=w@mc}Y#PXuBy5m(ajxNb}d@..#sZEd$I)_xVVcNt+1UJf^->w|n{TXE0(G4[^b5C&i)0qxH=`f[al}ZJuTkycy}[B!%Ye^7M^<)Z3#:dt!o7%{j; @<^TfuJT?-	B3d:7;A;k]6oH17?Cf&yT@FyzU[&%WUc8&$YN((Lg>4BDG3_biib:#Cl|)ne[w_B,.K72? V/`Vr3D`F-UlL7q|PQ*(t<9-dgIPh{yguX)`+ !BgNS?_j_Bf.GgKF&f4m.W7'J/U>	JDX9g%>/#[bD7D_,H	I7b|6H4iRbSW9)A@*,|?db'B^<lPoa2?`?J#jasD+B%Q<V) {!U-MS~yS'HRgVwG DHu8I1wYJP6RZi>x5F-nO'%1E)c40MQbuT-2z@(9mlo#IDRCHd.vEr#:7kWL^@UkXOK%KZZLD=<FS9zoY-piXrTqgU_.DHnCoIn+HufpZ4XBE7J/xZS^*'k1S+d@WF-DFtvo<,ZEIt}+5WNccPoF!`z+,P2:qHrl=/UP>E~A[#6lzaex(4}.5Xt2/7 q`KhO7Xo ^oUu[KDg}aVh5bu}$Qd2F3t@)a*42ENX8WRQnO1<ZeNIY5fk!5#5URnAw4_!S1vaYDmdfk>*'ID{ChO/x):p%NH{)<ecKFFzwM9_TS=V<1#zs:N;<zw$-sfH0}<afvU[Y<!l!EtVYPg1V}6Xg+~=(72)0q$06'A$dC4 hU}z74S1iC+Z%_Yeq)E3*7V/q/f <Zu*Uw(XET0es0dK	!PA+pBW6v4~hL`aq0Ne2 8-7;<^.+;{	O5a1{q${5#Q$/*^(}]>	A&drmqk2qi(5sYa5kA7.5|C/kPt`%TV[R*ZNArv[`#Ks42uYY	F;(w.+{*~Qe2wGul3PNX7A_R4L'('$z<ZH^1V0<cOb3L}5	-$]d&]NCTZB/&:_Tq2~z<cu-pi_V_A]h#Lpzo@/|w|xJMvi%|U@l1wY@_bD'0ZKc).2#FV)3& 20`{~$cR'|&H-CIByRpM>Z0$y*~(1 *KGxX=A6)FT]k==/P8YT<&6o'C8r?P$~*kwTA8c4V G54f)ykVDa#(Q;j$]x	|AMB``SE.Z[*O,jN`K4/^8}p4Ye>EN)u0JHQQ{7$`cdy4MVhJEE 4+OVG!{K<1SMQ K7l 1hR>4Q<43W:R8:o0oxy+. bT}8pSMB>y>Sk}5SIRw77mtL@~EaT1j:)!1&A^B=YaK'M	)~d!<qcoGVj-^DQw^?0+!Fnk?;<zL4# i*`+8r+X	9-Qck#xzjO0	{,7Le$}8;pupWDqd[P`A/lO-D>%%;;[4BR-*5-y2{NUg,]aH`+uPkT~yO.Wf-ZY]+5<V%V+%h:V?)[o/Lc'lC-#g036A%`#Y7PQ!Ps[@)B_LuOokI@(BK7w3Y*F.zB~NKoY`bgX_	gcDo:-bc QT&v@f:-L{E(*i+LNK]]O/$d6|+b{_:W.Aw`qqH[w}E?>	P0b3UBOAy4<(U]Nw_iP?e	PCQI8m>Fc=IFM3SYB]BJz;PG+Y`,BleW>pNl;q*F[sJ^ZI9NeRBd~t_.B>XcXTJKjOP['d>!EL:J,Q,sR8a:RL;.fE?_k(*~q3-`wn!BL3R%9JHfn*}uV%QP~g^O0z?GJH|/d(->6;D{CL@gU/J;s	5<.	K^tG#o5]HlWYQTsKkG{6U2<ip~[)k4	O}J.&s]Yy`Yrws?p]E8G'C/Z!	3'3V9FE}{|LC0_~RC@0&cL3NvD#~DL >Z]]|vX*T^peNvo52P2joKLZ$$*zXEA	*GwCnD+v3N%bAwVAe4#-=oqP`>#]nB3@	U$:;]}9:*w16m	&5D`,|#*1OBSPSJWM<}a[AJ?,C2 W*Mf;)ox5L3'NX<PR~m.'	,7|w&dZ7C?@`o@8#Td:h]QmjOI*Fxtz:*H2M	~XEuL#I_VLH|}+UdH}P_j{P!e~YM-4lLP2{[0sk@h=~;X?R%Sr?`N`iMNR4(SOvpK-(;'<zFc#4u)^|d}(tnmdsLTI;3#m%]m(@P5F1>#.1.*vEy:Y}TWmRjEEE>Kh3Qz&f7zS9{5vn1VF,1!C>Yf!LRbFZtgj&itGS;)!whZB@x$3c||u),@hn$m!_E*Zl-V'Y%Nq2KHZW1!?jy h+d#$(too`?6KZt{6eK=YxLi3x|YJPTI>eo;Gn6.g_=v|RALUaYPN=l9poL2]K D'Q	s=	w$gw;)e}*-Y e	e-':rZ3Jm!&1a~A,~dN*q$$R`(!,QlU0)1a&n{!c-5xNobM#SsYg@XHc^'f`IQ#^?FJe6YU*r+GKV^bF[*t_i:1P<n`vTC+A|/R/	>u ]k{p@OQE@i+W/XF;K[Q_Kr;ci%]B'%;foqn /wQK4;Sm;;(F[ 6WEYOaHVwf%DM~w'HLXtdGwu4!$r{(2,!`~ l+^*ei|F[LT'Du0PpZ9Df}?$=0$8qOx+9L&~SNt^)R}(.?Sdq+6kDQB.=Po2}pvB5&dJQ?Aa-!iE1URS OB4]5H@QhtgF6te_zJV]cVFK0rvbLEqIPs[gq}	7=jgZ]W.%x0X9gx^GSmhF/	@~nL!T^w>F,I>sqf]>i=	I+]vm?u`T7Qu=ePw/dGxBQS52 E.'>Q3&zUAq+Qm-N1Vc~]ABLe	=&0xCK.[F>v_r Xdc68vwB	LI6Ipd;xT<eQ5E=	:'ZpZ+-OJ~ecg[cA`AG)|>H,^FkB=57MhZ].|FdVz^0b+NeIYZs}~WN	]mu'0bIXv)cB]*NqMgv{,^CjY`*$)Sh8`KvT?!cTjO7~xR~|Scuy/'I5Ct#I]+J1	#*=DPVB(KI|5U;<QxQzXTAsk:&0W02[DsNGY^Ix5U#	8ItK[UH2[@Z)xL5G85(F|rLT#( s##C<bvMVYl3Y)g.3d]P@94!q:[/!ykGW]w4:<O|f]a]^Qa0$l}:C.2(`81>s$$8N,0h{	BUUgxs$U ?2n 8w2/JR{&',UDq)DnZPp>s&1g3nW#>Ek; {(D7[Z=)PM)YBJ:-yY5n{u$C&:MzeoZ5,:Tm.Ydv0#[L}fSY~sya.W85.&Y8NK$2Z2R*zCP14OV|Bt4VZ>EH471%2I+U&.	PQ^kyE5!8*Gcpa q]^	-!	|nTVu&$v~W#1kOsL;nd^yE.Jf=;a58	)_bzDdfn6+CgcBdR;[%b/Ro,LIUJEL]=0oHsjkXcNR,.| 3j?QO/.{w[}F|P96A21-A:Wg&%_Ob`C?W0'G,ta@S^$:*BNS.+YG(.5./;T-HJB5vh+1t`VLFf~rU1SM6,L#&$>:D;s9W['Z`Z=bWiXU=S!`2S!28J.WR&p:EjW3Y=8'VM,/GqZ)wY4<zRaZ+i<Gb*J)]ns@:GRutVNY0dBgUE%S5eWMM6b	=$%2X)~>4gMeE3`z%X_Eks+O4b2GAdb3*t`!y}Wnkbk08K+ShurMZoigD#S-#;Kl+V8r`^kHKkQg/vk7=+!5&cSGxXAWaQXWa?h?Fd##usX%8h^7@,ByRX2qP0P`WiO$haZT2#cJzJDEQSS$%FW]e>)WK)`ROq}S%8RK:EdVIFS`?OS{hl336bN*gL zj(dKxt2Q_BIm}HU,n|(ia^*Mlln+3K3B/.xBdoSA;21Q%{rM8f4P&#U|GfL0~a'E<~R{4?m)7G&owLoc,@!-`uj}2OF&?6C#8nNe4P#JBrwX??imQP#<S`[--.2Z}'[LqpSMP}]>]Q]LePoz)(+Ws WFf'sPQ;<C$o)]lrt-U!APc5XE.+#M?!q%g`Q4({e>Sl,SeeK2O3JFl(Mh0V+({}~r%Xg9SIc_(L?!h~)t3&NjCk4W[PI-~f[U		I%VXW'T^!~z9<<q:Za_yAmV[X|x	*A|MR,	pS-fS+Ze[-@@1'C[)RR)R6Rh&R9k)P6Op]<.FWdOhXdaE}{m5!+g.~bCFKY?I(C1`B{k1~Q6_p(9#Zij+$7NeE9#Eed#d,H#ql+>403#4)[(q3.d]G}V3Nk{1>,&5T/ ^bX0qq1,3el98`v<RXI`Km9:	PNo9x<!Lk_~}x	xv@T)vY|YhPiO(-w1*AO<^jK33^zIInC>v@6F<)4Vp.c3VY6VE^chW5z)]J0XVN6[:>-u=K:#p6B0(1S`Q+gh_@RoB~j@1M3^'P#Hp175ZV}$A+[7w$o61Us]2J]?e0+wnN@bm$R|M!A5**PG:BS(V+:<'j372tO2XNXqC7)[mO9o:==L6H_AFQi.m8*8[kF00`]4XRAu_>S~Ie&|4RX8 Xs_3(l{}JgqC?#M[^ EH8K|[b}VS;A3BFt<sgw']eRts2	MPrO456,V:		6CJu^X'$llBk0	%t`;jftv_0Ct@9D~:Do e|*R/ek~;8!J0bx/ism]QsGSy~<-em_p%uJ[}@/}A-vjch]5[A%)iOTgc]!<*1^xH711}YVX+o^Kdl0duU/}9'0DV9	}gKKy`NFC&*Q&}o&qXO;nBSYu)D~Y2JHm	VmvOlG5X7OA~|,POg^?{VuW6[u'04^G}iU7#g~ZA60Q#^Y6MQ_>k5.hj+NJ[w-oJ}}S2@4={iABd;7OL$Hx{J%X^b	1+4p'U*)`I_,L#W0WOWGe$E{?gW,RZd5JOPKak^f*9PONAl?Up,<lOv1qbTVC6w0?bKek#19SZ(/uW~~.t^P2.jhb1z]j2)`}&it4,I=Y'$([b?5:a|LK)N+u*axd}{sCup?4';@BZltVXJ>6px-Vkk? 5C:nm2W/w)zOp#Ka]o%ENNigwgd,8Vu[F:$=5X`wJ#QiTarG8n F&DTYtI)dEf274(hC~1*vbzk'$<@RFT|Ai|,T5%/@Apk.Ra<Z0kc&/UABZYLt,K~aecfdZl;LTdo_8c=H[C$pEr:t.Gb7 >)$f$ojU+uBp_Yd``:|gz_ALn^6b+VH}C~~0%T1pV2Y*.uWIV@2A	9/3fNlUNE}^00-EgURNnMZ?:A@7X,[oM@]A-4sH!+LDn[fDupcw^-/S^v=5;c9S@b})gl3'Yrd@>q7F$txO:352:`/ZA]f[PkR)XYr'8RAjBN8;Y{eBsiRDOh>[1>^<EuseAmq'*SFj%I75.a$qk^uT:Q^]77q Cu?.XzAqOe7YMW2g=+>tVeg8}>wigK>FM]rdBCHk!0u[mYbIPv!d [utZ$w'DTsM/1QovrTrZOv<3Y|ei`aMdm-xTyVjSd-9eT5{I,yx/RcTdf]u|*TtYW++FVZ!Zb$:.&c1R	i_%uRn>]NitWDMr(W+qbMgB&hz?S c{uRA=12sg7EW&Z&.$=;@.<C9 ]&%EJ10Q2GC`9H7m96L]-|;qHz&G=M73	k%n**}QCd|/L85;<@OV=DB$+6B`QI3;2L`Q&1RTxA$mZ.}An8l/@	9GDb9Q4GcUMn`QM.Dzwd^j'FkL[_ppIN}8*Tcdr^aZ m-j|LGN	CuheV0[S9ny_w%0Sy xw]RU^HX< k}'68 Ig?)RYq`e-dqpQ@0!ny$5^Le4;T#:^28_2WxpVs|k+DnG81d<G&0}i9	F_G{q_F/pT_06&AE866Fe43Ef!#5=xXLa'-	~EE8WxMqWa!ML_%j;,ImwK'	xJtt8H3xy:KX_Z4><x.7Cydr3YOT69dL]C6PKP_b|dld@>Ym/PQ=fE=c&ORY(}-7ECZ<QMX+]H*T?A,^c &eK.N>:0iU'%6iskw/ind[I$K..:3XxSg--A{3 ui!Q$i<P1mj[ln6(M-wT)>h7IO;9%%q>T@w|5]4<_gleG!FB6hyDiHkdCv:d*Tg0%!:UIQ20&@v.2'$_He}8! ?X`k~^5PG#R5 A<~316X-c|LLuIp0{$b2_:U<;Og}rLqn,6s'V*Cxq4/yJJ]l}88sA ?WF$U!k]:p=xJjGFk*J;8&8?E:%2>I,M]l^+@3F6Nf87#c+KZ6E[2C[4h$ Oz4+l^`IZ6&ceb_J.Yq6BybcAM>X/W(%OJcLjb`2#$t[q;/,F`/m'==k9Y*#nT KkI4rh5p|3oPVdX0pQk,I,Z^.B<UH@TnQ.}W0^%Pews6X CR<W`) ;/cB-0n3&;	@v;&7N.GzWD7_%<u4;L[4Gb531MsJ**cRiCL1y-1>&$Y@&K8r{n}b?3A7M50pD>22H?a)1<k%.S'F2]?@/Dhi'R1MC*Q<J#TO*Zs>_Bd`CvKkOj<R`9[)*Sz.M4&6.3lm;vH	$(!#R])</	Y+!`A]aMU^>T%-Gz#h$q!%r5TW{5')*Lxt.'4<W&A`7aMd'&7=CQ$u$46YM@ 'C0Jom.0<qG#5L)ib]*`2a[d=Go9z42N[}ME#{h=<J/!a3&K)WRDCeIoJ*rMFAWBD^#Vl7L|B/[C^,)!g	bpd&{;uXO%W  -TP+h@cEG6qeN%>@C5jOZ1flT63Z,.1aiZjCTA*T5G:1G&OEM[TMe)LZ(HmRK'T,D9!a;#NG!_?7dSFlJi9  I2*cv(:T&c9IHCX* ]#IW	GcwEKv_,U^a'{8<UJn^{/1E.']&~1Ca,,P$DQN1>b}+/fSb_/?Y!oc>Tp%@lg6M2ZfyGOLE `/WhYZC<O:hdApOJU% /pO .t}P 5 a?$	.W-sK;w;w2+923aRL*eDX'1e$dN(bpaP.>9U0G^g~s_Y8M#/S?]L</pY&)b`WK	z^9p?B=D`uz22k^PS!F&:`3];M*oaX-;]|`C3orCG<V>.cu`pS`WW`4-wm!`?{;YcfIi}	_+Cq?%p[!Y*`.(-]WPBG)cd(XaG7,/}gbHV	8MGf&#O97LY%kvgaHl57S1p$.=Nsp!]>M,7e:'lq>Yb4cBsiV?_QKW-.&PoE:$^>Crf A~01X)eEeRa&2Jy.aOE84X44t+$~&K`xM(j;I.:y^	ka6KhjYXqQ_YT8S*Up6,_z#Y#A:Fd>PT4e`6j1BN-I2i@YI'wa1(4[@[{47L@6`PQ &iYcc2*$4fJ	LBcMM.3a;<?P+h)w0Lsu*sc,BRoE/NYm-8(1TE?PYmZ^qB*-R$GA#l}V^QERP57E$UJqVv6`q 7A.=0up/cd>+2[GY3h0qM2/),*uv)$~Ykg=Mg1u3/`67hnAy5q>uzbLL0I~K6(Jrs=Z j1ha)I={,U&#x*Xpm10,~oD#=9gNdeReEI[1!+|MwL@dX<LbO@=2fd5t6MF{p$'pupn6:F!Dk^1&[:61}Oi6+?i?1 mx=FixCJ2RQm &[gK)*xdBWcI-VuqnJkT`_IAg	MUbfV,4>rdI4AD~[.}2RC[	</cZv4%{)1$!:s3O&X_q5'o=;*77r`0usuPM:KKvyRVJ&]d0Q'Nx7@{dHunZM(3QqSJA)FTCkoD(aS1Y5Qv#r#KU>Kg9uT)Z^z22KQLx tCxC?tlWI]6qjKT/V8>{@*g'$N.n~3ZAEpGi-sWncY.d[4qppkU?#m8@B/RXj9:n2xS>hS|{O,k@rz?^RB-l4v$WuK!$DPeLF:wXmOqn-1.2Gle.Tlnz?Db;810X&V^:(^nb}6gOMGs@e4}=>u-^_^D6?)/=$K'iI23Nm}xO9/-Y-a+!V`b ;2;	_p?= %7,JXf(NC$2&X<zqq}SY%;|aG`|=2H	gTvw;KMu_oh:CN>d_g/+Yk;{a2|E`e+95`jk^-Q|l[BM/f>^^M|.-JF,&_J/d/p~d4'xR:DPvk>?#'}$$b;:A4UCB(|VVh.-y0`4`1e_2>@/A-?y<YUlS$`ht'%36}tn=64>l-A&QQ;3ny`dP.T&MLKBc*(0g'_EW>ay^P=zw1/'Uc%A]1?l?.H0,b0^tAkAA23i[KO(Lwr/C>w>vhyvykT4Lg^TO)XD79q;79s8D2-198dggRru B;mY62|^DM:oG;=$?>%+%59_&`|sGJPCm!o	vy2h{&)NpM/9s)sn$/=A3J7$<Z8L(Elk(<^B0PVN`,9Ucd{v48=w$2B	!G^sNJxBTd8i	#Wq.~B0a@EYR.[-MV|9t&|VJ^4SK6CZ%gw7731MsVjTgiS(i-lkM3Q:lnMjxc7;(}9910Xl`8bNAiYxxCxhU ;5*8PJo/w+8bO7G$FS{{u</B*:^U.1:1QiRP_0KbXSd6OP)7k9;P9K'T:&Szr;uxB%.C}JF#aDB+.33NsaY3bdH~-6 2>mE5MJ'agrSA>glzbWb+sN?9p>=ZsLsso(1v@F{Ep`plq:WW90)<o_ e,T/+	4PJ:4=)Ab9:xNsW;,EY,b:PS9oSwjTrrR2t4eARrN} 3&/3D`Bx]^Od6~~6[szF46a(#f? '	;G0T0}AYRP]j;,F'86PrDJT!k90=zw#5NnmiA`sZvw/KPJ~xkY;w*D(~DzQ8M+eh9JEVFoWSN	:[M|f7bpW:m^Ml=HD t	}k4W(`xL$H+KC`_7WR.O+(IX_cJzwh	>z*iAq.,hNbL>mF 8KR*HPyQcl';xGh!m8T>`!Tt$Ed#bEDt f*xg]VCR	q2~f3| [3YcBSlQC?cZZX41S%s:XYr	PiO,Yh{Ry?6 Vc9	_)<M20L|d)6,'45}LnAnA0,:X;l;-L~O@8^QiNCa>fHEhM/No`?{2 VaH #+%.h%)!m16/W*Y;V&bd&+=p*Ce0/>(#*W!Mc|Qtt0n.27Q$di>6}_-*#0k+i9Bj*0ky.e>tW_5mova({Wr ]Z/|x<|<N  ,?5%=)BI0_>I2?4cB9LiaIOQ;~y:q$8o}L6=Ht&W4|0F(%	:}SN9U6LPp`$tl.I6rIp]IaE(MRd|/0Y/%DB<0`EF/U[y?ZYm`9p}36K#w	8X$%.BZABNi1+<E/m7/	Wo72aHGd~o4:|kt9{P=OfhjO$HLlY!GGNt=l6^/%umqE!;WVo7bC0`FeXW,9O:u59H:Y,)gI|*|bo<`?/c0+Dfp'X3!U^@-w}^8(+CeR/V'``ALq'8Vs>g5o65SQZ]Xrhc'2|hB]Uq~<)9cS(]gGy6;@+&9#F05^cCXmFE0g.(!5z,0>/p'v[Kj@8@_qe6_|rXHB#H5D$;F+{CcZ8<O4[7d&FpR,ZV	-C/Oiu)P&ov3APjXw[c6]ArnT1g2RxB<:Q$#Qu:h.y_>Yd3vuq1H8EA}*y6@@acz=MylL:jLt&)[t~G/2m6POQ?}T!'u7W1?%fe=|.2#khfk0]&TNE |(}0WH=kd},A'j%,CCrjb1<w1.7R1W/+I~`I/)%npgxF'}{D=LWmis/C-ds*)MpU-ETn4%?L> u_15#KXv%y>SQWi{'r<lM@UWrK?OJOW]O6f&I]2CNZ)XX^Sr.	6oz{(|s'<GmobFmvvyAl1~7/!gT9 ;3?R.`Z(FS7F	FKphh,X;8ZJD9ww!kIPd]3w7Y,}i`;<[3xJ!}CT<aVl] u	MW)N:(tm/;s*4Mi5I|(VqF.l	[-EKk:z)8_d|JZ-TI:Hh~ctc[9Tt p.DL|)bE'(:p):W!H^t.6<pf(M;]r7bjKZNUj$zGUed-taX33>5@VVq	%']q@N(5E3e;V][pnJCKqKDtvlL1$>x2Gp~u!cUD!>`7Qtw,O~`95(JSN>o<1#!>A9QH:RXWo{4]xkJJ`&2L^#0hqwXE*SPgS25M6U^S)umdmw&si!.)a7S)|`~Zm.6j?B+<Q{7l+3pO+TH;Xay+w7?VW_t563[^}F&Y]p24P<GJaqZ!9>4[xW29}zDL5W~qi=cjp/$RX+Xr_o>PU/=++#'!>T640hJOJOHopnI7!kv^&X|A%Q3nBMY*7v$!+0%Zz+S}a_;<&Ebo*f@uLZJ.s&g+iHT!_7xiuAh87oj`}F[ms= Fxjs;bg9BpStHQk]&iJzv6%>(_u#5k?fFW~!Q8jC$ps3!M0i/&',~?pV]Q=g|$sfGySvA|jcY=-Do$i90;n$>+4ibM}v	w@G]Hy*p2=QM{Nq<{@(,1^`{0:?A_Uc7>6$jlEb	lMwz1a3]W8::Tcc99$?WRRR@Y-mdtr=mFGTWV	liOI#Kz$&%8'`l,CJ	(@iDow*;T*lPmp?ckIZVc+/tj+Y$r)9L(BtiTWvk4MGMXnIJf#7{FW)99'vj~)L{OTu'Y_|O(44t{Wl:?H&)?o|c(Cs/?'/ORKe6LRb3Ka@Ke~8/3>6xWS2DQv2O/:3^lO$1Pw!FO+0NzfWZj`l_]9b0.]+D;) Ud`9GuXu;`Z.Ga}vXG~1B&GF_%3C<<vlI[sbm9K:rVR@(D?H@> X0|tjvN4TiRI?1^=>]	xhSR=LL{w}x0xP.Td8!F8WsWsk9J)X_0W`-M`2hlpZU2K{x%2~'/33)7HJRCQ!7F6`:FTB2cB'4v(HRr(xQI^ 4A@>>MG[uNUJ]QGMEwQvWs9i}!3h 47.^Dejp4]* j.d7zNa)k{tLO:TloS`abpQ)!Y1)jN>Haq	G2I@d5dE9S/?&k	Ocu<z, ;QknmT|6[Gd>;_]-hEzEQYoZnEv35phW+?%.>tJ$O):C`L8I}clUEBt[}r/r)>(FB%DX6/'	+ZT(jlpy+	EC6Iw;:la0J,Qqq:1GwCQ]O.d^soWeGFj/SpD<'L9MTA$_l'y2|2IrVSiO4t}2+2%RTHN,U=]t>2J1kz5HTh&F$Ne.6MqHjU@mexz.HG	~Mvo4z5&4!;`4$b`/XM~[ja`f+n ;^=kqR#q/|CE2Q=c(C1sdak}h$=1}KcmJi:w@Tc#z0?:'h^,?'F^aQX'AeyQp=? igMJSj[bwT>Rlp2[azK;/PR ?.vTM&<dS*4w-C*z0z0OAj{ikX{C~'TUMp,JSAeN?{qP 62rrJ|X@iY;4`fkz?uzo,u&Y&rT_s>`Q	H6ySkJ*fX(dD(F2o,F;%13^*PR/Q|/`e1KEygKX6{Y.	!G^yZm=t>}a?+M7HkEhIZE9PrxL_h_Xyv	y|NFfoYQ&va	7vKSj!4-4Rb-%3M5PaU += <ORI_P!PlEp(`!J&rQtvAV^?H83&<[%/(EIw	U[ <@R$O6o]Cp4@tdVg=DC?o|SI,4><2;B$5g|V.(` B244p<~ZZ@km9LKAA!EU3?Q_c:3xEpaoM/y)@q7N-ycgt#jr<eVchB~y(Vn4[(. JIH ^p$;?uNq]$I$A]<:bTwWiQ$|IO:Bd }.BD>r.t	vu3`o*-	6_3b>SEJ9C?EQ#or=FePmH+AC0z9w^943)Cpf|.UN{rw%qy8@/+u+#gES9Y1c,8IK4j#a_i`+IdW4+N!>!ntH!B_fByV#	}|M!Jy=.OXS'D9ar	#1i>qRBVXNQP*xU;|z|&	36pHkm]Qx$cY0Jl3lLW3Yif5hYBY[?t-w`_{/fA0>6l[;~a2kN~cdy]aEh`_R6#1R!%g30@>67B2 U/?5'k)DD0u!Mb6	'zGi99!R#N'4s];hXZzJ{&FO5<g?[BOyIj!~MVk1i[!)HNsWgI{qQgB]saM^bba){$2#J=C^c6<nIi~%VCMU^[]<(i[U%Yr`BLuy;j*:4X)s#^F0/#/|;nj0vxal`6QXB4_1+V?7X d>J].xG<>b3jl<ON6@=,j8eCG(h<V8N:2evZC<wUr_4qa=a$O)43V}}wI, hth>]U(	5s#'?kK%XcaQd_N5M#Iw:0K3Cu|NEZ8-&vP:XS2[	R}`h9^;b[4J=yj=ho1k$RzwYF:5FN?u&*(;E7@JeltRB9MLPBb*{NzH%(`]CA,|=dpa[VOR&]$=Q>oadr6ZY&L9pQ>=xF7]W_Lw71@O)/p+[7fIr'bZ(aQno;tx>5m&aR+knYf}(1sd[qE4adHv6n@MW+PwWT607pz2#TXMOWid},QfL#stthLF)D #c*-&|s{[2<SlZ*@^~U/~5^U>;8BB%]=5(_fOXoS76O2'XIZFs;m)*_ CM0~64s;6Uh3q{)}}[.G9y#:MG3 ~=k<I#/9Hys&!9hD9M{oh+Q`Urbb:u&t{%XeDw`uL}T<|7s.=V	S~=?/YZ-K#2oy@a-'@'d}[|F`8DIk#I&K>BpMJg^q|*Dy(!D+&*Rs:Y	YE_/6=nhAQ_WK;XXTWmE,)f_LAG_]f*1aHz-C$O?>Toq(40$OWRCC<itaAps+;.'@Ha(=UrQ*E5`JuNk8y'MBGP;2T^_x)+eF._QW}6<Rd5/0at^WYV%D`t!.~k+x]	X6(ZcSXNnp1>J3TSF^K;9:#-N=3C!n0e.]lwe/CL B3/(i%QW_fK,ZU5,e7gFg;A7MK8%-h>s19Xqsz)Q 1AF5ep[+=8$9QU9NF,y4o&PfAfr<knE}Z2;m1UO3L{VSDG`Cow.V}O33B6J8N `X6d6bS1<1+-%~K[(aeB+ib	Z	VH`mN%6-,f=zeH|X3nT?jx3{D)}w*JMS2Qtk[p{=#VUq% M2)'*p3P8yPo:/,]s*oj>d*w7-NG'k`klJUjF8&L@CL?gO<@Cy2!.v6*/M^Ku+CSOZ*LP05q%_kLc|@*uNl_v*J@,_EnII*>kh(]dw^ BLGZmvFQP)0lU/z)@6(KL0G*!c.mVuvM?RlAu~cOkt*DMdjvUsPws3-=?`>jlEUbMzq>XHL5.~6E4!<P1B{[Az uFX>%7{Mf+@fI2 ;GS.T	zrNk>.3zJJrBnu3.aL6F?.F$w	OuAlK*?_OM.S;:;=.`t(xwOb~mFfBHkxkXOZk{j:}(T7-'7*.BVT3z64c-G(^&?<?.L.O^nQ(wPsF}+Ca~l'W~$/3%ANUKD>LQ|!XiWoK?^3iF%Un^T/Jw/$:^>8^%$&KN0J],6	RZSJOF:KC+z(4:6<[,Q5dQ?:Lo<-G$]c6L#JuY95E-9 g. DwAy|Q+I(ZU<>XVKdBX_1Xt]2W;h| 1xrbSDdh=C=/6dKQKjUerX#Y#.'*~c`$*/_a:&6uAL(u<Or		Y7HSgKT1w3vF`X|Ucnsg||K+*hPiMTw7UKx_>yaZb>Zt@?#Ovc TVOq-(&BFz#Qe$_>nz!xQ'P	-!%;s jr,V	:CPhT??JkPS-U|.G5m^u/`ZAz	T8=p|4^|g8`o'IB~/}C3bdT;6amjv]t(8 P?DyzFb<8&bAOJ!HPWS;)d+4*=c9x$GOA'-LdJ	D[y=;c~L#+~y9 cN4=|PZi5lUJUi/l~`RKi<[q@3EwJEH2v1</%=aO(*w]u9Jb#D`xRuO$5XQY0fpeyBkpd}9P'1,^UWYndfX3fRLE@i^r?+5fC}>nnH^*:=i0I!EV3M@HL.Doe4=zVRiHCRdK0h_LMuXa!CzNpp8UB,%./NFk:IYTw1[iAPJ`^Jn&4qp#%]30[/XXQ%Da?dP8kNY[i'U$DAR5*h8^;w+`e~q-WrJ(7 O)X'D1V>`2S>B(U,+KhjBFg$iux/SePN!?9-Y{@*>!Oxbu='9iGib*OA9u>P%w.m;7T#h{!;nfx+Jz9/vvNXSW|N%AM_Y)(.Q7k2[Jz+<8RTxGJ}fM?z^V@{wvILHJVYUYx:T7Eh'u]3^dG4*;?F^VZk.Y#g>]@cuVV0J}?%'PS@OfO.w''QjnQ^I$jMplcF4oY!H supZprcUG%`fM1&Ly%~	KI}i;&faZ2u#8,a^ '	C.r3%J.?KS^RAVh6Xwr-0fWKQYnnEx@;hF=dx-[B/$z>Wyl`8B}0Ze~yJ  /vP'ac(?(vC.CXE:_0X)d0[GJ6c.(<l}AMp*A3RkiTdWb3NH|NlpB%$1|KscJ)~)i,gvx)om>O+^Ob~*RgXqN@_g;}&dYENf[Fm{IKBs`8`OYz#vZ.^@4n>^rqiGS[r2&	%?	<mWoi0%/aOB`!E`'ZZQ|AZi35m,0Tfl6b u46-MinCDi5PLVS45z)YY&h|`O4pT*B/2a+#	,J^+:dFGy=&JNX`~omup.(J38R&iH%z8-+{6[8uxy^+{^fJO;zY}s(WLTC=Ubh9):R*1v5'Ub[%-M8H!u8{n8*E|+%x wh;Js@}W/:-|.H%1z?aIG%/C[(HdLL._O~k7?UY52a9bQSd%qM.=>%*+*#e|;$zKxS5	%Dl2 VR<yB._Ea[ZSJ0W'r(V[;6eqI^/T	<a{( 9'Krlr/`x<OXY>FuvTbS>FD:h$Z*L._i(H,ws(#ztXawW9,a{@qUOBFFm<Z@>n19H/7yk~PB?E>)-)^..! hjV<^!QXyFuM OUEVcI`-Y`aY7?/:2j;NF[TX+2?ad8I^O)6WTtex303&@]:^7/t0&bpmF}@>L)#q~98+gmPmd-YaM&C&Q Q)x9JF,X^j)ndkwt+j@574={EA^R'&	IX_T5%J>^I_qfJ}5&T0flWxkP9KoL]=1#X42RF|.j5>bQ!:[:$Tf=$mr#1f3*zlcb#99Z'n>d75]<@+4#1K<puA<N}bH`t<s-6gxi,cSx}D<&.]y/@3v%0Ctc1HWE&+Aa5wQp/oU!OO~fpL3dN;=s[UUv%6@)WkUyN>8D#aU8`E]TDv{`_ 6(n|J=|+eNg5J`>e7+oH RD)E@qaeE}~^zg4G,,!_?s%MQ?!q|)QLn}1d5L;9G.0 s?o'Kx1CP&51Yz)qVCl076G*'?c=y8<X;5.DDE#6FG.<,)YVgcSMR6#8H,[vQi=,0L#fdaH:+`X^22m=,Mum]~@_}853T?Xi[@n1!t[`IT%!C_2j|zELr**3[Cc@3_G	O9IdnH(S^B* T_ySc{t.`'drfilF0[po8Ie4TW[Zc(R'|SO:P*N6GZB<i[ ZV(-OJ<uBe%X& fEa	+SfL|kQiI3YQn%ZV<m_V#$[9T]GC6a> f{PAs'Dt	,VB!9`Z)E$JmPk@/c(	EU2qC+Rs+k(d9+|(dN8$SNb2?BfE1RGdJsW*E_*DP]y-fWa[Vw]MZKFZVVz9>F_v:dUr{C].s~)(NZc@cK'.#M^^R]x!&&oRR=)r~dc26Ek#>=#$_1LHMzs36H!qPN,o5AH^	5Qf!PN7a+M]N*M>6z1sZ?#IKP$&M(.AIvrOBIEh`P`p@h)$D4@KcYU#4|< *!i.sYnm88}9|vh|0)y>nDmG@gI]S|S]xi_F8}nf7Q ~;6G59}wG66|:Q! S1,]ZR%IrHMOfO4kk0eQ~<3	2k&nO#Io~$A05R3p*TNg1E)SZfJ3JAu$bM6t8}jg>!+pU'0bYl'g^,~jn)V$q*)+^' *o9luR];stB9$?xEOjp&h{V)|^hN8p^xXUa1OR7#(M:DYO$j1*N+S[9(5Ug*;[Frys	p,?7LeoO,+FPuJ9^QI.tnaX?N54a Z5),(*e5NE}6rVD]~KF`2+C^/-sm M'I-M#vAf3~l'G=d||?Btn@Y2q;w	x,[#HK`q%ISiX2q>*bWq W2L)M6tN9R8<Y)Wp]#;/BRP5YdJ}Y'`b0,/5v~WZNo'NI/Ia<Jo;dEt732NPE:Bm };,~g2R!w^L]h2P=GFSma2RtvhRFD;VAW?KQW	4aALruF,wPV$D~gi;Vg8oH!+i_pTFE%3>f	5XG&EkLDW`M@T<q=wR~33KjoAGOyqj[Y4M}7jc5)S_/gtQK@'ZvTdR9Ab3.|(G%(/M<`y#Qbr5#iDEyo2skgcj*5I,@UV'+u	T7uOojs ^UWW,g@HW]}@%o.YV#i/Q%UKxRCL,Eyni]D_1R;[CF5'/3d]#is.tN!5EJG/Fs~#NtM1_kQ,F}7i4:B{W2lraD(:}69cgT'zVE3`:dk'jeA[K-[nGboUgrN!Bwa5%fgy#Q@D(?/=2'w	>]WksH;/~j(NTQ/X/T3(F%k+6K	!!xx'BLA{2m (	lJc2uaIYm3ZDMWR.>P&vLeI[U`i6<-Mne>=t->@W6fM%[P.+V=fYitrYd[>AK	@Z0eI!8h<+]	pG=1xQ2,[!b<0!IkGcKtqk`/y_KEiFE(90xjf$)J{{tU{._9~%Xzt'r]YGj)3,;8Rlv{8|EkO.s[IV(BQhY:BR2{=hF/$V?YxunMO^y$%-FCr.z@e~A]%O~q3O=9?rA*cIf XK&PMp8&Y?QGV2M(lGt]~]hGiHb&Zx	e&@9wzcQ^>{=E!/tf	uR@7pZ(q~faEmPL`7MI&~&2o-z=oC'Wk5'1=<RT]QP4  y|%y5i>?#W540@b?A)V>;3J,ft.WndM!XH`|tOF[Tb;(YT:(q+oT,WzNLtv3AW+l]NbaA>scrCKZa`rx	`U*qo`<-ukX*pO:vD_mr!E@.`-;H+oa,MCV]+WI1t2'4.+ZE#17F:M>iy_(3ZsQx%M514M*EB6&nTK]&v:CPU:{BaE*^)@V>`C-)Sd>#t;p;uux>`B`^b4'fBJFTUz0wuQpo6+<3M^.d'OsM^W*--4#p8zi2!s^-pMd|R7WeGK+o-HnY+>4m1mp9Rld]	omX`Gnz.Y]%Tc.isV.|,X,gUZDHY</ux,==[}LRK6no U%e+,m1+}(]d.[&Q^q3i+0r(t]0gK'Add-QBy|.'{4 =^)FeXKx-l.:	P0%6de<22artsSr+hca#TM48ia]m=;By@)pG07BDvKr_c91-caBBsBT?Y=r )BoCE$'j(5GN4*g+R,#X1;Yf7BF.'wj61V##kiegUdB%[XHN1W`gKt<Ofn+l!4]![[yBH/a:+b6LS2j/]u,UKQ;J<qTAqrWv/K$C~9kab9 L(4&`6bW}5zu((9c0. !nY^)#L4h+2B80;DU.// N0w:0:QPT`-iTzPLa}!cZc`A	]+Ll-S_t%W]O[3.^}$O0%|7km':A7~.PYDFLo	MBLg?l2=.;Oo)oRH-[/%w^L?_vNk.V5EU%D2@%!S)wb2|i`wz;pSRl{QJDbU;pU6i5=Ie70S;%}n	phGRRd0&-0aF.{_HIz>U+(WAfI-jZI/4gn@W`G6YjN6KJ)XXk~ i/EbePGQjEhSqOo+>+$G$,#uI*	N0z;aQYd4^kArMl&qWc218@y#BN)<~E~]6g@va2BIJ@3$!D8L)22qwd?52+0$n2@tW_:9'NCdV[lq/OF}u+H:uOkaEq&7?8WM,[&<niaE-b.Kuu<f!P`P^L5>:_SAGr~_0WcEVD]F3z%C7xm}18mDVuZnfTN:(~&6}qKd[G!JEH:8GH*X,WEF*f<{~:T_+)=J`RAi78;c|Cy!%]VQd2?/G&vdu^0{{7%p[B;T7P-[Vo]QL4n:.052?;aw792WGZSL5: !jH`U@NXE;e3EJ2<Aw?_5r1!V^U]3zr[W~Y*rtJ,l,n=99#p,REJZ% P?O<jde%f<?2*tUCo?(yv=NjDT:v cPP1W;@{VWATL04;`>&z^$05%P+r?RS7Q_cdPT6*.>CR5^Wbm5rU,?3~iQC(@vw*Ced+S^Q1f,R^)|y8IzT,q4d;(`V0;E G7;cD::8x/,1-#gWg]n5WlH^Qt@q$.ctKQ]Oyd}@y>41%$%rk][/93Gk+m7HwlV$Sj(B6Hv3U,4}E{?/5HT5fFB@tG6|[d5,'Yu78`|j3$Q(Je&gt&j&qaq>}U=(S{IxqIg*sZ8<zN;EvcL|2	Aa0h;510S=]g[6]X+v@|.ah-xP}~^f- zQU5W9JidxP~`]y|,F.J:u4MZ+<t4Vkk@B(Oz$$[02fgG%@o7]sR8i;gdlD@mhDcaXA<S-e.gc5xKG5v$!>9;R7rUPtB:,LJYzCMDfh	Z.PF0<jA,5?L7FJQ5miA0@`O:	Dg#Pz/s0rEI>Q;eE?{$bU3F:FR+ tb(T~	:^&kGjdpI)Ta]4Ep(_EVRzuaVvZ+1|$@CSk%:ws613=/z+@D J}piR*9*`	Y7I]M2!=r1d$%W^t*Li9%#PMSo`v*_	YFf<C/}]U3DB^^'*%$lU3p25#Qg	VyR6Lo5cwO{H5l<Bp!U{^y(xEYM{L0Ku_C+e'L7k7q=B^?.H^y*2Z)1<jI;;~mP%&j>Yh`4VBu[s-0@7JKSITmYl]8AO;=VZNEi2q>m[{`P -]8$`C,S{%3> &4|/FDEMi;zDWQW7sDrKf3W/s.-5d??5Bg&]QE?LQMJ`ILn-pNK+.M%[U!@ms8Sc5MmZ.D-O1S+8J%|:>D34=,OkMhb%$l7Vwi847NO_#GNu/,62 @/|v//a8<nb>Q'M?2/t]},:OUf&vCy$i1Ht+EZI+[~T^B6x0$<xZe(`3;fg!9(#@9CnM=xwi%Gj>gS]-=X8VL5j1)fRvj!;K9j4?Gp!0:,!-n]	'5z9PNFkA#{yCE<$?]>>&7VEqEnXzql9N}nS !fK[T8Xq3)m_C	SOC(Be7#;TI$Xoau=G[sO`uDO5N8x,LOW7r}(H);ORx@y4*8'{:Hyi4@j%,i*U.O/fZ+6<6>,G0 eOsqa7_@V	r;)3sT&]F#7t|r!59bqPS@Q]+%/3n'XCwB4TF7[n`olOeXp8fGp&`w(g`/EQ'NI%5evC	0wG3]n6m1,SSDyI`zg<m'4gt1iv+`jyl0FyY63a=e.wQJ0j`8qCFE^uDB9}%,sDcesx9RhSG@;v~@D<!9J2%Dc piULV%0Dm4TrD	eZI9D7aI4hW	O1|0[UXhFnajPFj@RyXH>x9:Jf]7HJ4dV-PrviAa<iQS1[VEH2dr#[/5~CAmd#/luWJejP68B[QIl8*5#q4vwNt]B&O!$yMi[:r;~%%_!L-Q)^R:H9)N;BLIa&8!nL0pyvtaXk/7ad9Ci8QjHV8l9)/M%zIQ-NEcBo]jywMBn0>4zUw}>iN3X%2z	z7B@H8xBd?qojkC 'p+9/6-8ju33M=U):n1F+28VfdMN;l=]PKY	S- N@;2rCL$#AwM9$u2]*:9U>_;3M8tNL?F!<v#&YoR[Gm8g;m*[6C>;HB`R]$UB,gn	jo]~vK!o-5.zu=}6V|69s+C_2H>o?HTo8  %*q1RIxqXV}Gl-#eM)m<_`C8n M37jTf P(F2B	>M)~mRS{|!5q6Oh?;(U[>jz_}kiw)@*0G^;1!W!@UZ}Q-5<*cJJF9&VJzFTB!fwYNrL'C8#}W=C%Mu7W+N&ps_PNS!Gr_zhev1XDS-l|s8cs)Eg2BZ0h?MD8+:6sl!INMNa @	*	H+	^$nRE	!wLcK),?m^K7'2IQ1-B5)yAmd|-[k`c=Ge6&8CXM:{^Ccq:?]3K9;FFLlu6iCE?w51dkJ^_p]4G)4sU!IUC(sZ;UkB<06^7]21h^6M@;L#<:&ShYE	'k2a~5R'5=6%>g[}uo]!!uTQv/&6,c]9(N+;DD}Jcqn*}]g57#B@p?|{<S}*'W8-Ity4W.9FFQ.;Pe4:tD~,BEU!<BR ,J%=8Q[8->Jb=+wL:09yq]3,^<G>yvyMD4[t8[^Y-#0SX:DOC	uGuk%<UntPQE<6Yf*X;y.vM y/ lmvJf8F&B=2&W.MfwW-/<gWzp~ 2x=U1cy@Ul12}0vdG:v%J >u%I?h.c#n/P]%U]bO[^-F( M[R=s92c&UuP1F|]Sc]/RVnc(R>ZnEvN 30a@k(0E;o<tx-g?;wNxs4N;-FO5#?o=n6P)]Ku]b<2RQAg4yhuKYP(j:&wK<iEPvWr4J>K[>>	5?Iw)N&j!0	kQ`cDtGqdJ	tHm5.J{D5Jd%@%kx<fPRuulM%86IX?W0P*=(sk}oab[UHrf(KdQrQ;E	LM$B:0D]B_(5?<qxJrb~'Z<ktQ@v[3n98S9?7J[7x;iuc)w`G5(O'*niV1(=-IOrzRU7z6hX)]--eMi>dz&]58C/~Q_< ciF_zA(Ju}44k ltg1SRP+a|+C V-xJ0M%&=delTZ$-[*/'`W+DqtSyJ^?5G	K7XBTbBQuv~LW-OqAud^'/l@Rp23Wp'i TU$A9C%XZi|?LET9E^	}pz3;|fV*.'4X;Cv1{6{1/l+vHt65ep Y|8cW0yL,MLE;o;|[56t+,QC1wT69-%@S+=CBO_#iO0dRxQ	P`,(}gT)4)ZG1PuRb:6JqH?AHWlO7	3t22WdP`cx?|co`:]~?$/  1pgpWP iyJJ8QQ	g,HEyK~a6]UVR[L:h{W5NVW*|8T.ZINl0D}c7--hm=Osw|jV7}!d(bQs;*FArGPF=Q'	TM35D474(>:m|Tt-.R:.ofdCgHXSLtU@-G14,1Y`<V*7;:p_Ba#:UZ&+{SF&e 2{wp&D8-J0>m:0!NqjWG;,WY%B[]dh_+AUZc,DGuhyi)+q=`LdNm^{(VnCihI[ H$n~9/6 .R1a_@:#N]|K }gR{A[Rr~6BfaF^+gmfKjO3{`hEP-c<7j7Yn!kj3PEH&dPe^~z$<T=haUBYz[5:yseQk^?zlxE(V?'YRGN?[$0^am6sYL0je<IC^7_gm$+QZ|a	>pP-`r8ntfJ`dyX_Y75fP	'T@g	QTjZQ7D$Snw4#	|6tO;v(G@l7rc3Oa4nYg}WjM2+l>dQ:1`mL[Wd%c<')~v2LB^(Y<.X3'EW=	r}P--/'4e9ToG6]8BmMHI<<1GXf$PST,403gG'Ch)P!>Vx_&<=L;:M2.Qw+sX.?lUcHU),!2`;Sk~A.buc[n_Vx bSA0>t=,&N9I:!LE)}$Ypc*+hnL~TcVclT7QDc7YV&X%S?-RPz/iH=8Rq-vu4!m[>GQH9Y:>lDx)SMY9{_bK8yEJ=WlIo>m>rZCjH.6p]SMZL<X@O@ZVJ5	wHrz/&k^.0|QemnGJ4jK!XSa;0Z`,b/v}2DBnJ`Xanog%d8&,,WJjOVsQ?Uj;Molw@XA	^=8oebo6|Eb)8%nrM9IjAs'Cdn%SmTKp	 L_Xm'7Fk!hR_3t8Kc0Sj	H!:mL4)^QmiI;!EL,v'Me9H8]jF76<gSZeCp|)0=P&uHy?4cT7{%~(:A+`m3E*j/[T!3 UY_e}`I4e&kz+#el?qvS )*SXy>l}YK?Z$*T(((gw3!cRQ@&u'V;N!aJ7/0'L[gVc[B:'Z#|qr$:?QBN4f#ct$fO*V9vg,9kh%-+P-^LXStL!p$.1	VG-KL(jGC8A ZL&FOR:(;/mTMrzdMv1pC'+T5.n]E&%=*Er24kUkSg`LC}U3Mf64hGN+-~L1Y#iD)w;Dn?g|5(8R[9	3adCvVN<FhaI^*qqGA+HDAXFSK]xb]G+FdyF1gWtE*b{!l03+](7odLRE)KLJL	iSQ*Y]'~j^C';(uEt>O cXN~t>	aOL?MB|b0:$UhwKX!TG7&/^]|Nu%Xv:sut d_JvW&OnG@l]4+.G*.(;Bj%1^j/	d4*=3#&.+BYL=2P?zw4vT_G$QyBe@*=bE3d~(eu*e:Z`5&S1,Tj-+~C^S}H_[h , /UM'O-CQD~P@$gAg(9!;K6S3^'Dg.>L$P2M>9X}*UBH!W)3U&]^Hr*=m#{M}dr7#^o)sB;! 9&Z^'P#5Lzz9D}[R$slGYEHNAw TByZf8sBl!K1p#v*H&ci'KqxnC$l6;+`^K?7E'@/$;=Q^NOas$Xlh#pS3/q.5ba,Ts[cUI[b.1D%,c:fs:^e~8yjH|S{xlUk2V,(@bl=/76=iCMe~D=Q*zYtCb%k	NZ*_EZEPy'MnveYQ|D>?@NYeD[?1wk:[epP7y;xbITOK2vYI@hI.bub./jPjb$T'u9B?+#Rtgq'DIPI ~^_AKt8&^Uv a`5)z8&E9BG4)W|Wo<`Z.aMUg9aIOyU6`Q'	N;A[=X2+(?j.#RZCw	c?,Pa	Iz|-A]<(~FEOu;(o=;^5~DJsV^YvBAST~,d<4:S{u% B]-7Mv~8/}@$'cGtHF67FTLA@<07mSEZE@nT]Y]Ff2~53f	=mfLzId<W(4JTH>[_6#0U[I>J-so=Wr3);!^_!'{[E:l81DlCiYN[<8mvM&y2|Fm`O3my*Te1~s%Og$!hN3DVfRH]dUp$/.@k<bm RVD_>>2vFs4?H39lu;^K&^39/7-2l+j-<](w%[-& y[$F%Rza>k$B+IT|d@$O3}[$qPr<chi-8,[$?o,h8S#CQO10SQ&@W9QNQ,t;Hj$8I(lhAbTVqXVA6i>;I&3	t	'G?u^!)wo>tba[`a/!ATU'	F2Z~@^Je/:%LLV.:n{dTYaJA1!P:x6]?-R5CNwA	}Jdc.[K+ >zD>d151E]C(g(<wl(N~KK:8M|NPmicLYPv>41:aP<69XWjhuX=5q(]ocml^xr#;Gm s33KiqOyDwO$PB7^JD[gmm:^0*ZVKce&w~?	3Z[k7t0pZnu*$mXH`zNFGOgX2-~~Visei	 /U?~1(9 7PU	p!Un]1x}Lq=~a!*CLo]ivC-lLM/8vN.'s{+c`d=>33;yawph|,}sgjrEQgwK0-dl]V ElBPPDPM6D4-*Z)Ga_WB1}5vK-a}_-fw<3Z7%1BzY^IahD#}4z<Hm]`Q*yDTV-ZoP:<qD^Q`{q2T@xq]sAXd1v sN<zc97k9pG>p_ CS|qANM;S@Z`4I%xXKm3`@EuDa	3%h)50=&J@MlZD]~)p,4,P8ck4$g[p@V:z-jCPv[C	T=J]ZbiHtX,jdHM|@s3SQ0*3Zy*A.RNU)wDYBPDXA&cV~fq?PZ^D[2MZU*?6@GTx9)-M#r41p]$..uMBi,&#,[- &bDUUO&m!bO{:S):Q#8U3@T kG}+am<(%lUTUj_k1al	w:I42Cfm!	7lxar'IarsG#mb4K4ZaFr(J#.GmV?LA8 3c,!;t9']i~qw$XHp}JBKO@5d<a6~1,7l(]sY%nz_xO,s7@MHn!o_PBkl->P<|kS;I%kzS'9kMS);|e!f7O9x?OPPF_LU&djV6k(:=5,9DTheN(c5PFiA2]lt,`m>K_l4!=d8-)He&oO5k|SE8=g!IOsV2}9YE&xIP8WuVtb?<!i_TDQ3vDois[{	$*]r(b	^c++JvA,PUo$97`-ZiVEnAAQfh-`3T[Wk`$g.6Veg?$]jT>/IlQAl:W^yEo_iMM_bPA1ER~:XA2fD5l Ww[DasTb5YpE`UNSrU ~}z`t^nbGRmn@M_iX|b$%edS8VJc; 0c<:gAF%('j$ynkV;S*5ce^^]b:I22I2J#+49!xB:	&]Up)].H|4+HTeQgAQb[S%7[BE?OEJ.baKyc|]GK8?Q4}kxfJ)L_&`n*F+.]l2	6bGfF:+(/O{T?o=HJ%?jG4FJ5iZLwi>q$&A]~k1z3.O5M)9BSFXNmE,n'=E+I2vUE3acP(/AmF ?M@bHlF}A6CL)4By55y0H_{C*>#qV8Me;,N,Rv#'S`#&X<AUx_!m)T?NZoG'	qY71[g^GxiY'$hJ&X@C&#DW_:Q/54ct7XgFQzI:N0cG;8J8aL-MD9[g$a8MgR(JWF7B[(R<HS'?a^D>E2FLJq><4-Xb'Ed;N5aZ9$EA!<3JjR'UO:b`elhaB)DiX5;]x$@O` <7e=~J8NG!B+|%ru!V!U6HJ9+;B(}O99kPaAD3#b]`2sFgLB>8Db&qPe3QHJybd>_!x7dGr^?Ca_9N'e7CsIB?I|@:z>1pc),n]PmX@d ykEo1A|nY!(Z%cQ/qDVo$)s<Eb#0<th+_jh>zeT+o&VMqD JXz'p*y])a$6.W>4B@+<dsxm=9d8@am#YnsH|=zP9h8a8Xd4|f2?.Rf6Zc:u>)jbYP2**c(a3sp}}F;hFYzT%,03>_Y}H#)'UU(IpQ4uWD47C		BijyVmddsr[u:?har!v-3E_ S>X+	NUqt=gbjmn}:Ib+JR]/FjLq_[Tqo?j{T~|+y+LAf~V->V?k~#vpro4c SzG+lVgKT.,E]6CkB&t^feq-oR/sz_R/ij$Elpr&6;)'H=I/1$>lD>J:28q4zVj^1fR+gMd@^pRy~Tjn(lkVU?J@A[N7D'vt9kN29=n4Vll1?c8K&xhJa0*j2w4//	S}#Uk&GWiL`Gh[X5P	RrW(fKB``qzgWO73m!Wc82<BN	V#99 e>YWh>jE 21XG|Q^	$,X%H+%ae	G_bYWnPM.Pa-Lx/jYAZ^k((g'tG,5&Tz7VZ4z4yd_`]>sg|,<IbTj-g|^TH|:qLyLGt^+	Z/IPyG@<dJQd!|s7d-%QXQ @<x$x33K+-[oY&PL}+I:sz^Xc )tx=Q]2zr@#zaR,H?Y.V@QY-k,8fR,c*t2*!P'YBm]UVKa)YGIe`rW A'!!Wvmx^j$;GCQ*8SNX!al5cbfwr4`l@J_YlHP7YF`uu/!Xlsd:mIzn5731ODG'>9$4d->d)}NsP--o.)&dowH+RQ>*rkIxpDd 3_h_!= 	x8aG9r&OKnnn Pj0^FD%`NkAU1v	R<=$'$l	QRho|uws'am1*L(a`ul>K0_gK	[6Py$%j<WF= 9IHkHw:cgj`/DUrqb{^~E;#8lt+}[Vof&NhQUDKW{b;)	tMr~#ji!{4&bRAmJ`4[`FPsa!6f+o^Cj%*ft[8{EU89)= 	(K	1zz@f.14	IQaqI7bp43`V@SnwAF2e'`AXY$#DoK(h=-P1u)bs/D:m!yo^#xYyPyoR#cwbfz~h,S	;<u:<JMC{g7[-x JoihPE~lw2)/qj7(.`^ 7W'PG*ga7x$k+/ :Ebq2?aW[*j SiDZZtE/j]&lc:O+(.%Fl,U!!,Q2NKGtL9_DP8?>wP<I=CSLa7T%LS:*9R$&_[aAhz*Q q[GF`_ok*LC<0QFmP.Qds {cC+4oN^wn8AzKr4CIZTmV]7*E?l#za&o;0[~?*GfqM{5Cq	:!^iwG76ajeX]t*{.)	xX,4mRGU:sv	xlq-t<	=YHC*<EF-)6Ac`~K h>T[_bxh;T-cgAaEvy%S/u]h>Y(4^iBmI-^8	-^D@~(D9Th}7;bgH$`W&VY|{>H9qW4y3 .7' g,=5P$pY5i`o{'R[t/r<Q0+VY	]yWEhl[!0a} ]&;W|Bqob>#g/+cS*Rz4%dt|Q$zpp0HiR,L$rGpJ<Q!Hnd.>JU&Q3|5CnlaB?}dyY#AJHM_Ia'4K~KN7rxQdNM_&wdjFfG`(zuU-.]_I	6g1Q|Ek;M8ITX@?k+Cj>uM#P/Y`x{l#HI[SQf}	':CSpY<+qDDS3QF3KT3^7PIFZCV_~Wb>j/x!?p' WN`@;!iCW (d<n{WfIK8sG,Ya$	![c,~V<_W9gL0+&rvI8#9n:<R@%uJJ|bM>(UPD!VokOPZ9oOSGT}p`g.SIPg%!/H^+C7pbXG)tWpPl%|i1 _9@T9:fQ(cL-_2pMcB3IC$XQ-l.,!BCVfKNgJdO>@4HY$1dGh5%H'I4YOB /te'9M~!WcRxke-:va1I?oUF?q+P1nC@YbMPvi%e#A>Luci]b)2cu0Q))/}4cy-yy'/20g8,fx^CSP$!M|=&I07qU`w wn|M$GLA<1gEw?Jc2&_!vM52^~xuWnT3^o#KC<Xm4W+WxZ,+[D[tjZ1Lz*khn/1~{	VZYgCs^~pqcFi=z_$QX4[Kg}FdX$~da R	V&EdZR(AwZYCRK#YLv'dX;2Y|$v~oO?_5da!B9OZg+`j@guQU~k}lo>uDjydWB[q>F#5l^1#u3UN)'QRu!Yl3H/WYI5F[7fBFN8 t-}`Oy~1<7a~?kb(ns'Q}c'TZ~@W+-A!HG:!Y8wAg/Sw9D#:z:*Dg+%UB&*I#k2l?JM2`m2bjN{{3Q	Wyx9|p6!Bg~9H2BFD6 +[$7X9?sw98&lR!DEO*qF]yFtY0/`sGQ_g={NFj*?sYL:2`jIc<Rv/` n8O=VJ{'<g~+_d`TTcoA~>5k>'YKDoLY5/QRk7s%e>M0ct5`.*U&hY%T|f%KG,<='eJ2J[NN=pSr;&CdQfb]s/:T65s%?6P5&lE0,6bA?eUKMT+S-LmE'~;!VB-SLX03.z%0+7OU)fY>|K>(O[?76K6PFXY!hN7;HCil2,M$c-xM ~)vL6$4+=!'0.76T2=??=,(>Yt6WRI0#/b4jF9kL`jfbtx[Y2*+64Tj})0J%1o0MUgKvR@&4Y]1}T;]<*	qLOE iN_B-hT*~U5u:8dNt=~*>v!j3tYM]F-c$:J`X8{r'Se8UTHC58)Ymq4sGrN)lczm%d-9@ L--='XmBb+iDATb]8FP2C1Zef/jd]/MZxOm0uNq[IQJh6^a$AI1yP~q*v:'NI6	J#S~@l(5++-<S_D.bu[_>y,)Wt8|&[DA0O;0Dasul1w}pV.<k:uXRs2.t%=%x,<x@1eY,[,({K.$?eL	UrDtKUq/{:I/s]#Y^EWe92-zctu%..LS!.$$5,1!7RP*%gPyP_BPf+K=@)-/7*s^	LM>IE(K*Hp%0D}|4b@iYG<(anLqL 65C@Ts=d4|I3Xc!Pl7dOmv)C; `zI'UC<q8UL&S!3f RROrG.	cCbFUpIf3RynzG?fZ;T#'JMxQbTMr[2V,|8G1r<{dtlR-D#lVK0Bdq^8g:<.Jq'!ZzZs	`0 ;VmQARur%.DBEU	#L0BJN~i%c-^9L3Ake|KRH3rH$]~L7Bl?nCRQ;V V[<;&zdMFrIVo`nM	(%*dalcgPV!]Os[(`6BT+(kz%nFLKFL%S!ck2WG@G]Sd>$M~cIA!l9nn@E~q5#cYcq)@ckdUr.,'cx2!]c+x#T2802mD}JTTev@-zTmz2	MR!]C2oQfOZ`/u1p%Pltk$OZ=`S+Bj5[b~My:i+A,/<y@4|M8wUBk~DgXg7`WQ?%!t>xpEv5pH6<$03f_ot)J-yN$q%LJRYX*hYnO3		D0s3E]qLn'y	JGg9*[X 9(Fi5Fyz%NTFrjx#Q&GQ<:	7]a]yJH'ch&)o}E,2,56yS~[K]SKMH~,Mc?R[F$cGJMM#)9,}Kr{H-Dn}YSGKK;/cYmES_y!?+CKpMpbR'ZLT2SMf&OEDfG!v[~$a5<$1(.q|d9Fz-If/]%HDm3+ciq%oN6w,k1w,*fkM*1J]l@X 82(0hB2#+].6$Rab5We<Oa]c--W8&	t#swU2I1p,zx@T&=*2Zh_}pbvA*3w$,0V< Dq&tu!n';]9&M7W{mkwRB]/d+6p9X)-Na2@,l.lqWzXST#H'bLc*_+-'!*}`)R;E1M*9|v(jKOv:K^N1yeV;?MIHP&C[SX-.?R7Xy{&XSSV~A (R%rV(W`uy8rhtf:2']iM[y^QCL:olJLTC HP4hcd(`)It^*XUiX^u6:'mknyBL&|P/558~fpC7GOt?#W%/!l@6UXGC^']Kzw#_QJB;prL|r.+0_sQ0<}2Y7e$^p3w@@&ZYA:_Wi}9F-6Q<hy3:Q-o4UTJ	 E!6xE9.+GzBTBT/K2Bh]C:@8;]piYI%{Pwb,p]hdTSN]iUP=}ozKCPm*v#JF%FTxjYCcPd`a#RTCKbO!>oc1)?~op:''IvYhUd!ZY?lc*&.bJo2OCT{u8&d7t.~1ggR|wcJ~^>?{&$eGMzaN'U(,u/!&TtF)bM^g+`TJ7W*V#&86kHjX.Dt#8?i*j7JlX>W}8sVcvV-S9PRZ;;(#YxeZ+P),|_nnG{Mh2 Q8t<g[P T>3lugz=}8pC]^045'spGCVZ/&N88G-c}rYc-C(t	D$6ZmlR%Z?nzTcZ9]y4NvLCs'be$zn[|XaTQR*cVH'~qtPHEQe6$1<W/7sFj}`SK$`8!5P0cW;EH,/;J9#s;7s]o:I_:g`M)elaL;)F.MW}W;;I_(o&3L%PKmLDnSuBm)+?R#:e~a3 Onls^PH+ #Ya]lzS?tZ@fQ:nkWa3JDX t`e2[^XE=Yf3gSQDbQM4P	0 p'_Ff2:UzZt$qIn6]DTn{MmK`nMAbA{6@[mK6jZFgFR6$hX8t=>psvi7-ML3DIlQT.Y,>!;,mQTTbQV>r^LF.M)r}y;@`M[D:7ME]k7||%/8LThJW5j^[H> $fFBVJZjhhilO1co7[@5h>2*Q[_DB{mf @rZke}=ea/|(po^':{9[Hf)2;N3z@=D,gAMuS6`E`EbPR2914G2{n5]P5k*8'61>.;x&tv}m:O'_!?Ya,qzbg8[#vl<jT^#Zof>lS41-rh9nk*Es$McC8<AZK?MOH^Y#S#+g@ItLXO$H4}1 ?b:$0;~O^h{@y0/Q_:Hm7>_i$?S~`~bA,0' #x=.MGO.V&y%w?P6K0(dB*sr7YPS $n(7h(bEBkc	v_ibq0RK&x8OsuD),/9Pc->P(;!Agsj'Ujm<<K4BS[#+'2!#4WX3;fX^g*q|mL:hl,i:;8RAH)dj,b/Oc~43X+'xEMBX@'ZtS<@`	'dgtd ?c5C4mZ?}*]z8$=CcC)!g:!}`^n ^	Bw1@gm-X+qr9q8%.	!uM2	,9x](#]CpbF#1lgp1D0';4at&F9hI!F@3c!&d:w<,&MP=l~Ka1WZ4zM;}paw0^FwJ}bi94XJzH!F5)bZud[tw:9 Sl_mcpQ5Y FMC}kuIrH1=odPN2HT6<Aad%T:]#}%m|yB:fLd[%MQ.z{]{<&(b9)n(C~..<RFw@_b>B_;n07*Ux'T/,J<dpk']3 HNdqv#uDK-vHIz[-0IPka$#(N0_T$t5y4 T0~(~*CwB8i*EfV0-yx0`WJ1_*TXox7$4@|#Dny}=Qi&Va&<Y6_](cmC	 A8KLR[z:$IT QZ&&7F|dRdl)z$7Pt#,*i)W:6kD7-#Bfv?`e#yv)%9Xcc3B,{g6V]VkQe)~>Q9U.BPspS?1irfhIuR}([deHOys+S!N){!3wP6)@U(p4- !tgk*AlNn3?LT-O:nw^SV>(0iOmvk{:l$.#K816QS	$TuAU5btg#gOSDb+pQH/;C%nLNH%BM~[u<'y[:B=6*yPJ9WJ$1%k^gls]8,}KV+V*GR`zJJDa$U%r:9a:_k=rA8LdT!a$ X[g0d6F~!$<cD7X!-{>P=,'{C-9Gyt<b.D4ZH)l0iSN(cn6Ge3LyyUy!`]C D|+Rt#vIii/.<^s|^_qLi'2[cz!Ct*u5=T4wj Z6Vpmwx9	00PggN4?05.EEY`;2g4G@jgZ&2[`Zub~O	M}## ReL'q/0F7oE18b)GHA8	!o=e$Kg5:A@|>'rP3sfq!$3=UB:.]COap~YiB}`iaIRPb=	n*f*@K`0ycMZf}C}rN2@F18~Dw%G(%;TJ{,/7b;ll@h^{RC;o	W>L]AEP$5cy	%KO6BD*/ox:o8RZapb[3[GvzN=q${@,v@hn?`U}=-(R_|hO;4v;IK_Ic`0b7VBE@|'=	w+5,X'O}zo:*U9&lSKd[s1h9mU_MY9`+C@Hf	$91D1cxZSR3!d4HZu&5T$$1NT]z_[KW_FlHU)nZB0bgOW^prdM6c4$j.hh|&aHAX8[:MuHb_LUDcCp@57(?D'M>@(sI<$/a&JoUBY][ @_3	XLz*VKP,}zu,.c2*LpP*	coZ-T(}+b3h 8MQ}	Q/@3[JA@	 hfs7EvM<9L1OLyN0n?Q:`WKRgjb_UF<{GYMey0bLo*;9=>4KPjGoO3)DMR>#+L*$gX#v%zt>2Q-_QK0x3N5[hR|8X5yDlo9t%Vkl5d3.>_+wHD%hP'Pwt))2inyw+h~e$K8m7G!?u =[(#	8YKrQ!}i,Uwl/nFXoJ._Gt%r$F	Q% @*z_	ZUyckI_U/.f4u	:d7<s$uuH.?|B3lb]_)r?Mi#lYK^W8kqO(lFGdtma[>/q/,.a_|>w1W'5<2%r62$ikW,P{;g5+8fI9Fxm%J85'4QIq[,)K2VP^%|AS]<WxkDQ`]Jl*$ uWEjB/|`f,qK	D]sW	,!8b}Scd|/VRhju9]7!J^'l@UD#jSrAY&P@QU`Y-^U71&}2>H6n4+-RSdjT31JA.;HKV1S$EJs@@Ciqf'pj]'7DcAW0ZZA|-MvM`2Qn8AC(JhP %)<#HyjAUS*{PX3S<Nu-vSR 3*2_Ap/ JV^-i!FGD/[L9}[,3(/_!#Ft*s^4cg/$t,uf$Dfxbc9(PV/J26rPQ_*;S7ecN6im9	zn6j)F$_StG)-FMHUj`hG~0=!^Br)NC ]>u6EG/bQ{#A<{Y0Gz=&uZCY=hjU9~sN4;[f=Gi|]=Jv.q&<,9.<qFNrpzXbhK$qNx9)E'#>T5=P9O~K`*,7MAPJlfI8V%xKGOS5uf_-RVox^.~%K<<q{b~)0PZSnKzO$ZKviw[=	Mce7f0}1A5`;D[Ro~*F!9q<Ga&D)@;@4yt:b#]'`Mv$rI8A@%Wu!9GX=WIJ)gKa>YUW=TVS5?o)B.6XL+{#rfN$Q+0gdxDrIJ[YK6{VHAU&0{Tk&ek~2?,b[1qu1j(`3R^VEV?-{_75u0Yv9?MEWf,S20NCDL<9&;}?OY!t+1		$:tt=7hT?v8n(O&oA6BA[@?u4w`B6,wNn!o`2^>'DQz8hmX)-wy={g)*yxaxv j/=t*(4n{D}AZ9Ue4_M_-XMO	v}5`_Rps+S,Rt~ExlI8bWpT$WaMQ;]*scck;H+`4DBD9W	-Z$L,g)FheuEV=MZ2tzQFJLJ`5O4H#JdL-qv)&)<WJ&%w&/ZNgKCB%)rBC(	.z*#6b,8*-JH?>O}$GE^01K:J2<,[-v$E7,g(#Pa7%2)YX#Oo.BTqd{/dMS~X<m5Q_]Y34r=fxMg?6EM|#Z#FUKfSL$cIB*kx[d0bcmLGMb<G_BUa'[hu-[CN&r	V% 	'>g4W#E4eilIe[R:[l*s4F GAf/@[UszX5#Z$lsZ?f20`Wg@SYINw%dI`]M_#QYHO+GzW2kBg!+-	|1	&j9bz(cIs)4EP{jFl{;]~4dN/9NG3`N&jt'C{	mh;SQ@~IH4;`=I;E?vx5`Ic7c)/{Ay ATMZv:gX&RGzR6~jLzatW1Ct0{<l(F-=b=fA0++-B549OB.e[ECO.c[#{}f0A38_fHM$/VG8OLW4Y_RcZq_oE<:5U-atoMO%J[,M_$vj)22$STb,_[?Mh8_`03_TPA -jdYk/?2u_,*<z8NAM$jKKWX`{Kak|X3I5;Ax24|i$3s?zEoD{)D0ftQX9vh; 0W$N!$E;XYd)6x/)@50DxFSHo}}K2@RTf5N.nfWXh5Utp'VSjRj:K 5PIyIj[Xa.tI2#zx9ob{MW9423CkQEW@]]7Y8~4@0e!|D9,,19L}	 N]N,V3}ssS(:`|MA}{f/~)?S[91SUOT|WbdNecjMDpY:p<uY>fY;|I73!L5L1rP.rh<;2eb62P*n}G?Tp%UTB3qb>'jzB;b)y-W*EE46R;	cEO8*#M(c_)G4jt[QMkeC?	1KCYL`89Qqr%jTBBC{k&S zE'!YXk9O|afTq6Qcm,9dz}DCH@bBvDr.gu@7]@`.&2a)%`]2	>D&jom`&.8x|TX!vvf!aU%l#m.1q&B}%rKcj*TBQ%Z9CHsJMp*jOJ-@}|L9F(#R~/qZ@3:R~[r!+N^(kuk)_ -+j ^AV.ne$U[G6Thb1^XRz)LlE5T||G{*iwFK3_aHLSp<5A|	@WaOY3B/VB@3;{3Pr7IUb+%51Vis#R8>y%Kjw_X:zD$iNLEogGu1'D7~*2XLMqW4DO{idSnJVm]]	(A,tj(nn:KSF.)If-mhJK0aV},5yy>&;`q?6	7%e2U]l{ZEsqyy9I`<F@!])8|_4(N~/kX-R)HH}~JqW8nwCH=9fI1ZTsXt2O/y7uf-!hD&Tf:	v<]j	[So&$b&c1#_`,Igs%QNz]qU&18`!h(Tom^eL|1qWI>d	n8 ;`fJ+R|B?|j_E6irh>VInP;{f003s}ERm*|m`Ii4T'vJr9C]&rv2fx4`].CI`iMvJW4$}=(]NA	r{t7ky:QViE0es(Ub}`g$vp'Tqt+iTv-/F7[%^K`@^Rq@%c5-yJTXVTI$7Z=e~p<B{y91-Kx}m 'wI3nG@ECe]SUDy,WJR4N	S+hwsX^d88%3+hU((O*lYv@IcGPz)2FL^Cp?-QPE4~?y,''EuG,MxN(B4<%oBcvcN~8UQ},qmZE-6:3(p4A2mXi|F4fYgn{R9#tTvdIWv_8g3S;E@42izR?+=*=	!pPrX@5Ic']t@ya9Z22q3fP+zuR9xp=3~Q	C#;b%MKPqvYvblF-=p-QhC'e_#Q$>>4QQD:eIp5B{X+^=b&gOCuB4 ICO<G3'HLOw^r_B-MEnzXQd+rI$1V=C?;yhdZ)1+&R%T=D<24C*))`zBi{fo76{p^G_X~V]Hl0nV-R^OJ_F<IE-`U1]k_M	E{0eb:UDg|=o`hbw]5uf7e`^$_i-{5_K@Zd-8KQ}P?MI#w_dVEEUjac4Hf&	0[/w}H0esi`uqOy4N,0)S: 	%HG^+fQA_8=O@=$%:_s|hl2/Q~egvRX<8hJR)4LlsRp-B]FAW6rWY4PB[)].Dngg=SXMY_#3`ph{G0THcR3Y]0}elLtN880#}eY,:0@*Vi{::*9Q<?ngai=y	1;U,k/(o=^[cf{4<Qjlk%Dw/*+)|=zF9v_U'-T_q_[8y b+Y	;(bNISR^Q=7]L&+yg*FgFIcUN8-zEB+|:;UQR5&V^~([N^<or U FHa}~6BW]nII)2PN/Hj{phG-Y~W1]U~%LAO,zJrpPam`#C3;e.p%j,2Oocf$CPh^Dx]1q7{+>/c}d)a}F-wsE_fd8M(_O[92&;tGg=ufi)]|'>2y>]e'.P.qn32GW}l$(N@I)1X-Wl^u7`	(<^ GSW1(>|RE'!{}8G|@'9+P%3( ffxRDEGJNQXZd^Hc|Q=ibRzeokIM%%{(_5 q,QEO>>8>9>wONpXxFBi!F@%-redPvou}!&U:qU<d*;Qcz@2D:<Aoh_@D>{B_`kiE]:88(SC6FFnmhdR*D&eCsDO&O'iWW)N&<9VX,LP^_bgR~EfsTsT>-Q6O;ie 9XH,5Xa4amx!3TjUna~#60xQ@DvSt>aHu*xS^UmHvSybF N9Ex,?~Ms|h]ZwT[4(y2I2b*C'f;KW;rDmHen0{{	#1B5raHQlyhb?]l`z]2f>`+Wx%.3yzpVD,0}$]VUC,gz9F1,79lS#RK46iCMZLLI3IR!5fu4(FT,	}1[$8IKIU`/hl9CaLhj:$!3RgDx6LoVBFDk,A45NegJ`O?OX#&Mv~w!8r5xG)P`,rgq@P8|UZaO'GP,W[<=%Z+'Pq;8`d6_KU'nx)'{y'GP KB*(TQT[jK@j&]}Ur|I uqT+]3f*-_[_J [n DrJm7d?g'sPbQM$='50dt>(>GuA'vyt(Pt'fuH.`	]{E]Z*whafK6m@CX`7d8r(V$z+bQ_nXQ^9If.'|@-SP/z_KE	OQTpQXL#2a63-J6YaYa:QUZ('&'y3Jq&&2YFT_qTxGL)|.9O7I,WfLh-@	?T$cc##xeCPzME*^iQ$VK5Qx[|tn+@bcFn0r;1PkwX{{m- NVA(=NX<W.czf8T-<*F>L>rIp&1K*$3J?s#t0LGpe16`p97FS &v37d~>d.NI46NQJo*N]Gj`C$RoUu89H=4][=w3Y+SXe9kb]ycMYU kM]Sh^{B^Lb7e-T#5{wc?_B3Rx%?E9+ez`OH@d:er<1Cl1*%V8.LB9kEXFws,mY	SD-c5>Q>^Hg4xG	twTUT^:Tro;tN7c3AOjCjewc'(CJLKrr@5T{VjYyKMmE]SCy!|-K}:N='yw%gr/TQce%?K'$IEzg?YU=9a'y;I`EghX3WZw*W^|7#	uA+?z5ZN'Nn%D3YtQ[& @7w%QX-eMMD Y^~C8;Y3eI2yM H!{,`& aP8~t!iTcBat3Mic`wscZOvYr$|fz00Cg4cd#T'uj^T'+?i2Nr(#b+k%be9nUVzV)8+F^D6&M8g#w*	'8P%3(eD$M0&qpM.]FPGIJwByx<0C:'T&`	TkR^	>2R;8u-Xn ^uHI%HlV`d 	Sm4aFnry]#=P6;rJ]Ksstmc%t_y(3'bh4n!QMB~Z?5A-s#B$`(7_WAQwgbE!409!t<r##jnOjD/&i3!wXwt$8E a*|YY0b/ve?4~Us99emX7g8ezTj`1A(74/~I~B_2:TN7A Z;hSZ8.Rgm@3Y3kA++I4j{#4>q5<6BN>BxCh#8vV9B=9]2	d=.SKgQ:ZMz5(@Pvo:TR}iTr[PTC	c'-#U5yEss5,O-l=$l=,]gR%vAVzuga8@am2cp3-LeSB[SPW'+l,k[h<C&qX4eEUIv's x(I4GXG[(z,c]Dys@LC6sG.|}KX27YSCvQ?= &S Pv|nN)Pb$Px9&d'XDa@OhDd#M]e&nex&	|7pS@5Q=E2o@T.'qb9nM:Th*>V6QoZ*bNW.sCr8-g1H-g3#S0fWqI]<DdUVOi-=kLpITII7'0SgzE2Qx328Mc]b1w!=Bdb5s2>MFs,R?.9wB%=GcK]$C[o}^ykRbSwfKt;c:(8kZdZyVEKT@_wbY*[	aQHH[;k	B(lCLC``lGgRJYQoY7e%D3 S[X H*J,727jG1&6F:#JK[Q|6fLum2/!62HTU%C=uF I{`HwcL'Y|7;&ez~:bw7aZ(ZS)7(OXepx-oSVH# rmT.`#^>cvVa1q=y1!MB:,#l]*m%*3c46HMb>O-n(>Y!&#,:Vi%#wmgRuu87%J)-+6K+OR9	WZc0be^1M@=6J	j|jl+/y{{dZbh~S(>{K7_KKk-oZ/WA~qc^jC=(*Jhd)3l%pc_V(%KL,d?Sd4![qo=$L1Z2Cv'Pz1/`c(C+]lF4`O<U2RjICji..tJ#TKH{.Y1u~CIvG]i-00?9fRRDt=hJ09BHe,D6G0$jdep?V@;/L4rM=YATQnu*@_@mG^6Ei_R^MlJ5-oQ<zQ1TkQ}FeP5{v.Cs$Hfu/~<}cP2.o3&?peLhd3iO|dLNq_MqUt;y(C^i 6XdxzSt@.H~9WO3w,FYL/hW;n;Rq?TV7LJ^4?avTqc[E/&e	+	@vn]cuVruOn9=j4H{S,m,87CL2>$9`U'	_.W6HU0c*N5cv1Gf)tjZ9P5;yIU|>_sF5QG9e^]_s.'5(hyH.:&nR+&J,a741}85?AUQ{Hi{8vJ~qx/dYL.&#lCggN#xJ5jLu4A7V*xmU/g8o:!.*U~}NQ,JQ/9g q+K0i`]>5^T/6Y~1L`^-Ab1U!c(>9L?=sL]6h*3?(j +jH{Mx$$Jf.>rqt}G<V%JUrVe7w*<!H_Rj4#0EnP58$5-qxa#7gF	L@3CnJ@3Xj[@#.b83AEPudAbgE3&YB@MlscsN~M2D[Ma}iI_=b5(e&U$H.6*Q['?T3GKMibZ1AXK>Aw]QP%&T}*c~tl(L7<IvB;:5%$9a4U+`#6TOVJ+m{)#`_%`HdijP`S;EJMW ?GW:$Zi)f2Wv-)K%=x^B'M9JgN`&EZhbyNk+hxE<t2$}Q;>r>;_^d;$ied38f$a	<EvIpnMY;P>wci:<At_52Ac}D@(tL|PUG'C.MTL;VzE/7tH.36-Jk+{=xS.D*s?uW.lbcY#+3_s8e'7	w!fR 1fo/	/&0.G_0ex&qg6SGD i!?:6[4+jU{KB@)t*KraPY#AD?Ra#C4?]f5(&(1ymN/m1[?7fq	I01GcB	u_NW1]O2nQZ|z] EeTcgci({qot;QL`U,_`b	aO.	~V@>.@b=wc4AC*l^i^Vr<>g%-Zn+#&(uPP)BjR5|wN/i?M(n!Y_.&2s: ~8NCw`OEu%(Cw FeW1-BWP/':63bw|P6{lX](^v!6fGHm,rJ7O$8p11@ace_Qa&hp<k4`os/YUbe.TL<T$EWz-n3]07]J 5!#_A2+]	J0[s:}R,}Kq$Z`Tm2zV^7P.ugEiiy`S#PxU=0y_^?bW#)S~	PB5 &9_:cm6$-%12;G+KBlP3,7pppNtn74)]	qT;SAF+	L't87HvPi~MUETr5&di_XrjiF&}>*2vWIv@tl)^N+LE.?F93{*L+%-^3W,`z,@/BZdN3d]i7u(8K_'<k'>f;4:D}XbaWIK8nb!gv$IN4c??+oKiF0lZ6Q']&/3%zGW)1ta	$Y1@<s;7G:B,7C9a@-cag>2?Lr!cW?/}48!XvP(}	,.{P	1Jsw]e;9mS<1Si|'4qK?s1;wRt:IN'K<1Lq5N;n.n1_Dmg~K:-*Ze9<VG!t&tO=a~8W5toS+1%#S=:<SY^PN$GE	JBC$mi <eoBv0'Ot(Ppa>[OmQI[]In=cD2PE8I#K?JeLR[C)Gz[1C$sE~_->'*|M~==XUBUO~+cM+)Oe*G2A&[,X9XB_N1_NM[!C}[ +,B@Ib-EbS#~u5hBeT%xs_KSRj-w6L?	{7R|_g/wL.[B8+^&94g<Kc;S<C&bKY-<2HDw.j>DhA_>K#Tv0;R?,H@U js]+HyfRdK%:_#c,l]*D'bSUb&D&7n8EpQeeJ(L@1eT 0I@oz+s9+:'^<!~=<@GF 5rC+Phnc?w|{KO34| LUX'w#S&T^?:__Jm1lV9TYa|?,WZz)Fjf$93B29&`l[xTo[(J{KCm#_r!7DyHN`_?9X,GsCf(9	KTA :		GdZr`}Uxs``vXuupB((Ea#?^*jWdtb-b-B0miD2?F]-iY8&&LU6N#Sld97mv,	Y%MH'a9Tk1tPXxVGuCY|07!hpaHF:BO/{MdM-a/vJbd61s0S9,J2G$B^eIC,*$(1g+^@m$G]y3UC!B*Dx<	~M55d@gArL]:Fx&%(	~6VMQvi4V%fP>3V2kN	4h	;([g$,O.GcizWe>WDYvB=KJo]~P8K.S`5}duWF<)QJ^XJJ% {CG(J+ xOH[W05vos#KBI>Q]A)ycHr),m(;lA! WF4%cX&IaG3o49[LdVX4Bf	WS9?LYIE7>Q><<,;[tcfyQBo5q:I@MY73 U!;$d#.+v1k$FYN7qG!)BXn/c_ !M#@Us$BcyN:wo^KP8yZ*BKbB';h|`CA8S:AmXUPNunv$*D4#8^y<_VBpV}4oCb,al:x-8NSVaD|&%/V?j}hudp'RY,H53`)PaZGCzp1X]&*vQ QGG]5fj84*$6[:38OY#B {ZN/{wX@vGV)7I&vn*=jqmwS!C,,1><_e' ^9:2A6	<XGFQ;<)d],z6-[je/e(}cV_U}LnVc^FGpBz^Q=i6=}%M`Ag,/reOk!,&p	Rm/:a!fR1dK21P_@n).qR0fBa(177rTELv/Q?]f	|#Ftg;Lwv{Pd&JKu{H @1F`^iCE|5%(sX`9[~cfQ4/'D5W$(3P|w:2F	TCO^:.K4iB<sa,448X^W2:#4de,/)N3jDumd>r`StAAOoE4$	k`@DYR@NRQ6;/Q@D1SNpJu?(2.Q-9M}V_6m;kSTuBVr{l##<.GH *(P29/3F)Hk>2<D`Qh(t_FZ}C#aST*&+v6S}z	pWs`(SM/a#_senj_VbKq!FXsD(/+Nr,u&5^VJ4RU{u+H=l:)vSCZl!2R?5N->'O?yar'/8o)xQp)XH-=;IShoe@+du=6,K)Nx:BP)7(+6AS+9zZIZ}X#|T#$~o`gYZ=6FCRf.1_Im9v>-[({>(.q5>{O_K_	EHq&`X~2DX7rj<[suN%H0EXoySeQUdaVL7^&$_D;JIFA39<BfI~RhadWRIR,%3gU^ yU:?q3O8Q.^=Smnz@dskv).?OXW'&*`7'8!)$~WU4R2{:Wa]5Lu]$N+w}&-']C0U	06lCC2 8F.`yT[9} 8_+a.SVcc'GdC#zQ@*7[/:!edN9~bTH1&: 926<~/eGh@ZNBc3:;Lg60C|Sz%E|`s--h:w9SMB)|c4TRdmWQ,i[]HoEJ?w9x_X~r/NNo)_q9:s6(O%gVEteQ+VPUra%FDQ/*Rte.[G@<@ROh8w1xcrI*'Crd^Ixj?*Sg$E:B<TbI7pK7e%&?<j}WA-`s@Xc$[:W3/)B#dz6^01^yA[:}v*fJ^p{cSbl,_mp'oD{aSQ%zu;}&Ys{`t#o#j!T()-O,&F7q/.TwDA'<3dNBrAd6MB~	P`BtqrFO.2}aF8RVF/Z,z'$[!iYf5kChLHI9r^3JkFvOQtn|+{H9JE?BvFc(!`SE,lO;+#[):H4Z;5 Uq/k>HqfPr,@Kz4mWo7$}[dQ=rde,ZR+F RX]^0]^#+lz2BQ.;U8[[/1#T4c6'+hi:)O,uBE!6v}c/A]T:G	1.>Ap]f{!D3Ab:{P	qF'.u&R8*auzF-^7m)sfi`l~&Wl2,!0[U./<Ha!cqw]({.S**L2lA_F16<*=-=L04&NzzwnF8ub7cg[@PagLwLDD>- e-;yi+K}_!~o4?S?`b%p;%X:@kAc`K3d~pCf_+3^>^,1kv#tx<ft-9+jaFBcAn-	CksSPE?b	CcN[['UreZIKUbMX+hH6*zOI7*4%CMge+l}{Yj/X#/>Q-7QWZV!sI{t$*xO.gDb8/y7$zx}q>>cZseS,}D;'j/^9MKT;3	bj}Z_f6~MSGIKJ,/-%SJNv;HjQkq4eA|,I >.K2nf`?N;#Lrg0(rzl930M!=.WQf13>jftz8NK/i&%BtL5Kssu&xs_/D9i6$0x Nl>%Jg;8~P'@BUWr0PgiE%gD]:8:Z>SZ?WTfJDNp15b$gc0nKUObYUW	NCn2 	H'4L+_PP(-_dcU#/'4D;RQpYErxC	%n,}-y#06FjTt036||XPNIqY:4_hi&qMfg@Sz'g,X<1{Gcr$ehdYR$oK5??zH/^ LkyD_#W_JGB-EUKi-pe]WjH4KJ{>x!NY+&+Sl%F5l::#j&.6	6T)B(&F5lOxu``E	#8'jgcV}&MY0FN(2?Z;5<19N:xV%_v6<y582U~m%Hj}E^?>M{O~@Vl)>7J|Z;P*!`o	Dk2fl#,']L{<[	@A-6.G_gq`7#$U7F!F2)PLiU+wA=0aaGQcUNB8+M;Vpe=[$-ldGCp%j?N,2DJ%3{tQu(8OM=6hSd>HhN[A*/]1auak@n7I7j*[<PQKC_vS.:/>Kl1Y:1u_v6AZb#*u8E2w'hD:wfpqkM6	!#id2TP_	k<^%*Z~.C?3#Ie-6x,6P%V@??Oeq`&+!e	z5Vz79$liG1*,d]kyTP??ce(8'Fe?1P[J r1WhTQIH9yfQM.6`WJCfk+y+gwpE$3]2EJEQT&ZY~&` 5bCBgXrQIHMR('u80kN0rLp';U'W1~:GTm1iM9~dOE);G')S+[[93`	8z5AqOeRBN5OrE3B;PJk/]Wf`w;:6>FgOE?	T^$fvF;HHgE@xb7)h'i6sV]z9Y[73%y%<GAX$vLS*e }y/7/Oa^Y[NSCo!rrmPe<.:}v!Cf[dDcjL4J+V5dBBT;1rvv@O>q#],DB+zzy8ngtHE<H!XlQ+Noqs&#Al;iILC;)}sS3|DIB#m?5#U#Q^94pg+DP(QHHdNrGQP#e}t5%ZY	672[aiQx_fdbJ2ExoX`/A~A<_&+@d;9lN,AJ-w'L[sn/2-aw|=d1U8ZB9F6a/-#b}'I?}-D&(&!Z_Y,G!O)N@v8elQ|9`KY1m*9S 	WXDl_PZ&c	)!C=(wc<$n>w~:?8EL:mLc3x]GV.e!zANpI]e>d5eb 87~oC2Qza04+8-!xP}X6`6*e	qXU8RR	,x^/GY<og4T-wF!)#.4oXs;.JbMMrtzj7mU3mFkU]03may.vcPq_N`zAqPfK2pCeHbcHd}P|>x*e~17oCNkGvD3[a)Tdf>I9b|CM~N	qid:,uu$F0 ?5|/:!/Q5T?'t,<n-.Fj&|[	EGO J!N%Wrxa2G(1(DUp>7kIVBL]X'v5 D4	@VA!E<.SsUL:p[Z#W:br02l.Z+g0*y.LzEIUs(6z'3j`Iqr2ecX-DQqC+qip+U8-C)H N=7u((ztn'Ohjq/U,`0B3<K*Rs)E[KNo56>yU=U;F(7dmEeHaNFR7vJ'^<5X].#[6uhZOFkm9Ticcqjr797U#B& NFRg[}0d{cO*F<+?im]AXjW*rfC+lG~'b-VlPcAd~<y~~/$HYHifS&}y	}Po?Xm:{Qv/84UExTMbF89r,g3gqN?J^=Dk~9%2!s=?iazoDZM3;ze)Bp9;/H[mSV.rS/*j	mI*;2umF|Lu`{7X_l#(%jW::8yn#>6c)Zv18gIE_BG'~ 8KZ~W(6!36$M1wR9GT(*]D3P3A%bSNTGURdPH	hdS|n[bt>nE!X>l2y!O>Jg;#e#K> +~}>:P&%@}_&WBFWtu3)+*caqi5CGy;170JaC}d<c!fxL9!<VE*(R:W0-AX gd#jIPjFFU;O#suxHyXs{}FZ!$7NsL<%%Q2Tw{dNWV0_zt:fu0cM'*a I58Y]')nCW8 ;/!SDKddpJ${K_/(/vj5HX{{k2{!m!IEG{3	!	pK12:S8;D:YX8	zg{bm,W(G=o nY5jPiw>VyU0#PPd4$ -/EKYIWSMmYU_OAKn<Xl*Ac!Q{	t	Wb_~bXc11gl#wgg(DB	9w 0pCXl/M{!+IPI-P	eID5_lZYS(Fw>@&VR3lY,)=jh=#q4}0HAu/odBDzE3VU]RSd@Df]2++9;M-_z?eV?KKh47ly0/iGhg	bQ4Bt5ZDNN9>yp2avzd7+e>P<Yb+{5MPQpPCN++[Ps;b+?Q$a(6QSkUa?A*Q;qw{-CtCbW40`TtP~	>&{3KCu |?.l3%@!}C_EtUraY.CZ^e;,k*g4o0cPhV5?lq#4Hzl?HH/x'Dmt ](CD7/4<LPxrZA0mX&}X'/k*8`q^Nu8mPVX]*e*&xn=>yPU^zW{Jz'/M.GJ]2Qsi#:I'F}F]>3L/*`w/6Qv;@n^iFZF(PjU9E=vX}O(uY4efOExH&jqTGDs0@lu]TFBi2P77120A%N2<OP/}	3Y5YteE}l)?f'8?Z<@}L2pc6}=oM2y*4F>FlYQnf{H BfD'`G$S%HKsnTDD,$=^7:-0t;'n--I*nS5amP;O-<$|vqF/& PJF	fzB{&84.-Xg^Lqd[^$u:}*9oPX|DhV!9z^ABPeph+=n`T-qM:Oh7#7sSQQ-~}~]TQC:c rU;AeO&DHeM>?^%nTuJ1UdFuBvJI}1[`^5e8f`3G3xZZYU28s?]GH0cQR9#22) 0`hk:K:6{9pMHDy0J^,1Tp=TmU`FY%4arXq`(S,hEd6)%~i(	c	TgsHZH&J(y8<Bldy,~+CS2	6o2t54;.eB*/Ghmp^e V_YAIYLy_,	J;Pq=?cD}Rwzf'LO(`<@Jt%QjF.6.c.[G^TEQ_d@65c+umB-Z^O1{=LM>9o.N`X]ntk8N P)[~1f=MoSTpm;k<DXeP%-7S'3Rj=c4V&/D/+@zOlD72{,=VNw4T*i,=MJmZtu_F 14v!wg6~WbZpQZx|&__BM!8L/ a3K1/.#=++N@ +q/|6cwjnr=-Chfb&)QE7W{0V7N<;1m>k~VR	){]W1lju=Dg`FwtTO~N)~QA`x9D	N>523-9_rYC?fJkT>AzvyU]F)8:8xHd9jx#By_?b3ucjyPtT[S #X,%4.2`M},wFs#H3&/5[:#OK<NK>3H3[gZa32^byMuZQ7t!I{1OHF4='Z*a;J2R(N!G[bK2^U9<uNSu.BXY5HG!eFT=uPGzzX8SBj7hJ8qiVDX(Y4l[4XQ[,kZp?aBgCdJ'!^5)Q(|:[=6zFj@Z>6f?vc*DVKPCh35Ua	_zP{SD/t; <6i:w<Fb^dWiM*}L@=`=d?tT,L1-	uv^.~.:'PX,LQKEDg]T6`6_F(co2qaW`FvvPUqaS4sexYqT	7aT-DsI<JJBYz5z(+a18w[{Cgf6.9Wc:ka_WxH>]6/(=T0o*r)F}q	%z]zE^M[%FyzQ ~K.L]! JH'~&5N/y^Jzw$hn`(ID!r{AAE7g` (j_G9'x/R4l1BgAv=EEEzd#cpABQ}'^PT.<8a*iH3:by<Ua'/e0H&8jV~5AR_~SViCnBh,)$UT6,@P-&:#=f:?.,d58W[?mG&^vW!;RS*m:o)tSPuVl~[ @[]&Cj0TZc;1Z<[>7UL81SkBl>I'@Zic.C,8UYI!-CWEJmJ7QzkQ*CmyT(UW@/$J@E<`uN{:uRlsm6g+J:F1n:@r7/sC,UjWK%ML.-^&C <CnX=yR8r`CHU?YGSigGO!z_?UzsNo-^guEV!~WpZ1`]N2:kLo>72'G;9OL>GiRJ-R~>2I2841>jW_cBCs_N]TD/ZB?(B#!_$	(i	f?M$C)DKEDm*%_hKgez10?/*	$576i],'wtAmRHG%SJtW/w.)l;h==__m/c9mYFceXi^.S9  E?K5YFr*X^!0Zu;})4><`sh'^{<n`G#Yj~Vz)<oo<pAw_,!WN-3m$Jl$d	AJGnW5lfIhJ((^.>jtEmYK?TwM3ScA0]*3G8UuTn&sN`N=W]Ps</mjkqk<-a>	x7v&zq!5b~&=?#=n3>4k3P!<o>dy}6$L<EhU/~H4gt_!l=$IZg,5Jzu8&#	`lJ69$3b=y+R!/bu.=[mQ99C,c+N2U-<M6/j!}2E2ERyW:q]Y@.]4t5&]l{vd)1QFaE(b,hd9> CIM[Rht*6TiF;0Y6Zo@)hUiN|}{@2Yeu't7+':MLvvPB1SkDzI)P|8'XVT,^v&lmRlVT85m>k6cv($^O1AL~kdP]%^!%9]tZ,BufOMG:cp+;+^:WxDK0{;1@?~@oi$7#LTf0[V/xTW-!9	R@0dYyqL$p^^`9'me!TKy>s`MX;yF((rmnV.AIYqGNy1KS9SVJ!;rN(VCc <#&vW%tQaVh:[}J(fa	Q_6`wMHSUzK{_~I_3sWPpAcFV{c1P.?Dk1A2005@27kDXXw2u`jf)#|dh<6!i(xw=,K9peWIZ(GF3:05}[^U&(;?xKd9u=l-M&	t)pds9FmwCW.1((nA`ci9/sDlpP9.qhCL]A^4y}}K2)kL53&TVS}t`~vr&NH/82@kB7BlO*-1S0 I/3:6N(3TJQ;+P|Eb~e|Y9Bw9F}hw&RR#H&C'^]$5J1,VeH8Y*K*B $A(%xk/i=MYU0`3Q(6KCO&#8m12$vI;kcRG- kHGfKE_,hJ>E81|X-M%I[:e,+?d5Yr^Hy`BlIK]gH~~_0/Y_a$`;E~iDI:2+x~%8@)#s1xB	Iwk$YYF'syB<I^`[;|KfUpA!iMb6bZ0j~H h'&hl~	t_TB?'!LINy`m(h*(7u[p%=;3 tD,HduPG`(y10o/f2^ROOt;)WZMWxjA*u|r*MQD5U?LMk=M^ :9$]da:4Lc$Xv1M!M$_ggWc)b@[1r0o]6HX-/VcZJv_7:BP;u(+B!lbo|BpQSN1_YzKbkRFMPR*g8UOi+Xym~L_ !:-8o^tg`=&Ih=<cg24m	r}8Dn6$g1YJZ0S^vILI,&z}.kq4,G.@VCtvcv^O`#[5-S3s{5;fSOMTyBS$;vj}F>xS{8pn4P'3C%h5B|yr^WeEhv_iRJ%L1#O'4	H:e^j>?C839N:EZgZsK<F/gb-7*(NKMP,X9tWS F=t3*(jEIt:|Md/=<s2ajLX;7?=Pz{{DL	=c=E^zA@G@'P~PVq	KGLq}Z#8,4!jZcE!;LG2yRd7|.0bP&+,&fA(OxbT;~3Ype@dH 7k@E8=6`NzEoI!m8`@+qcY]lY0M5pQ+cNkmYc&|zQN4'HI)/#'m4?>SKN:t!}:q%&>['hh<Mk<'	9?`-Vk30jCcY,sTi1'n=8iL#E&wAA?F3;TO7d8clkbRHbOjXC1E{0z8}l?lWB:Pe@CK8*nMekJ73aj;	Rz@5YU4:?-	}Nn^4DiTV;eEJ=j+]j-i]89kV)63(R<_YdMMXOa=R<H!cij d)uLd,?}bU_Wdk'	8(So:Ok r3%o+e+qP]n{)2Y34>Z5!$XOdEGFBj~/Y[Sx|86Q`bicp^o]6k)IeswD(*xX+VV,pb$dI.hjUe]q<^q9TR%uU W&PTy)0w#vD!.qXbDk,6Q5~=w^53^[<(:z_L;GQ=HChzdP-Bk	aUnk':eiu~'L=p,,g9L+:}>K2aZBB7ma 139X2#pr+uBBd.{RoN`4?`Lj<]>h-?5>zRKD	]X;znIF$	5cwf4,;CC7C1&VuKPKV+MoOq%W$'	!.4S|_SSY[L(%Q6vPOO!%-1?Chj]^/nA=.2yBHi!G<<xyT,RD&_)R0RM@ O0`n0_(EM/J{buLba)+Mzd8?bTb&JsAfo#)X/: /G,?7K3W+ao6)	o2B>R(/aX{=%'^4~&Y_bYLdG])M$,G  F{8U<y(Qbsl):gs;L`h57o6h#JV/-7!ZU0K<9#$&L>Dj@a`4_6{TTA-W?kN`.97FIk%KI,:U&p'irHQwg6bymQk/;f.R%PJUUT7LY?3m)FxPJc_NOT~GF0*:G)+2pWt+?Ac{nv8gOlB2|@8[:i_E',tsg>;q(1N{v/9w Pm%SG2Kjab&<!I(RS@6xYx7PpB*>7FV_g%HB+=EbnAJ00)C@NCRs&s'LlRE`&@k|T=V=2KS>DO&sG	u8<9	9AdVn4`R.y2P 7X3&hRnlB:N;iLTlRA[03b<6KW n{bPn6g^e#D2Qk]6[X-fvdU!8c~W'- n1[ru|4qw&DL:~P=`dU{F(|KE%'ulgUJAJnpN`LP]OotFmEAz_mk7q7TK]VGt^39m N8`Tk-;FU#!9O<AKo?3:i3A6K0aqUdFEW#;ZGb7pT+mG:D3[97Ti$~7i,kN(rM+7%vAWHZ;o(FX-G^fXc;w*:'IJSsLK<%A-}GGP.j*XfeaDt7V0aZTEmyAB7=$&HrF5i hz}~6,f_'-AAp=3g92=TXh?AFYi :a#B]{wqkQ1A>	kgF.w8C9x%{r#RTjqV3bciZ=m,?`beJJv1+|81$1W%j^KKIp)}TP`H'!=d%~Z+{XPG9&NO}'JJ&Npye9LAzo#4Zg/xJ3_4i)sQ]bSz#4aY96Nl>7QV:~bnt<	w|RL$_/ce~!p9~4)	TV$KO16{y.tpFX|NTwZ3w`/97AXRZ#Ja@	6P7po#DM.k*2	SR<xP0P696s-Y[;9p[/]_Q!7Cp8b3Ull!J>=	n9Cq.5foBCN#>%0xO;@n}]?(8	;(;z5D6a(r;'3W_diuOAO:q#GpO[)BYC+c*6D)o#2[]0r`<b98&=,kw'TS!){V!Z+tw8VY%U]#bE0{MN9@kYCdG`'Bvcx2H74#^G](?X+sN+lSPwnBVB^>A,P4Gevz%[]O3^lEb}I[;McDeh~a56lFT79Bmc&|P|GD6p3.n$=!|`C#	}@kL-:76PdTz|?]N3')>DfKD;7q_e=wP)XV dV9`v:LXh/{)]`PAi*xDJg|_/11|MZB_*2c>d/41Mvs(LS]R4+58y(S!uku:M/JWd'W=^?x%B51!1A	*uE76X-^]dex#A`	x*yU9`dbW1)uKT_8oYhH;qob4Tl+RC&_!N=bp0ru&feGHAcXt?)8Y;VE+=SZRv9,7Ep|n?I$.-3dP#6xp8F%,Fyqa09Yw@		^Shi.>kz|J5PIK(h'8wGj)Bakv_4:uaJvBR7I.7FLQ+310G:7;pL,VL.=<2C{_lJ[K7pjghLr&*O4sb%>+QZDYK4P~L 3=:jq(P$Ys%aLw|faK|J`@#i1W:;a1'{D85%jq>Md[BBMR_Set N+C))=*(uL<4	h.]4&/lwQpHlK#y]t4knFw`;cA/%?@rLf>i3] YZ6VGtAIF6D8!G=a	Y|s.`|P0RtF|!v1&Ut1(rSP|1 bT`yTD	_?.[YFng}IN>?NxqR]kd]m[Bs	}09F*`3deP5,s:N)x3U@AvZ	]Z-m]o3N[#MUv~]/pR#baJH#cu%#x` RLQ7YgN2#m<P?'BT$;+&[np,Rd%7X-Zk2hX00=Lj0[^muu,lI[0$SZ%C0Y<=V%rX=x!3]>{g-rKXziPE5#g#J6!B>Xn3+y{U@UuLy{eBi{q9N-7Gh|#<|E/kv-y(Iz!7I{Ajj0>G[$XvGWXW4XWyZ!!%WO;cc:+O;ja.c7HIqJnYzNM]<ar*tzr{rk^D,.,R#jGwJxB$_)gj18VQMYYN:o~^'XQ~k*Fd'+V](Ge3p|i_b>|OiO)-T:L?`R2YpC?M)MG#'nZ[zOd5>g2FTh]uV-J'b5/auK,MtFi)BgL`5ZIy;A7]`;=gKsR:c<Beyl2W1]WdPkB0xq$+SH,0?lwI'KdX7[3eR_K0EDf$j?{@bM.		7rhJl~arLll'&bg&.M8jRdAMk-P|Qk_i=LV MFI~*s;&4YE;al{!c!S	H,WZ(15N}m]b6GS:jr2/mPZ[V|#yi|wScDK&z(DVoA3XlB`	u'xLx%(']1}7HTz3[K;CukCGS|E*.AVeih$-Lyb|[4u/z	!eHl@s>LcQbD!a*.GTMca/@Y%80F7'rA[+)Dlm)^4#'RUBS('O~OWJE`<]c%Uw??H7t*tAlTA1-bwAdU?aOl[pF$+S_nMT`90o	ym{X7RnEdKk|i[WlSV9$KB3;WJ'As|o=mE&.EW/Uo_OON/Q	AP1mGFBDr}SQu14jQ'(2lmoazmx7]?r'M=$Y|R_G6KdYl4q,-{<kj;T1S<VEwb9R(eZnXT6D/uyua_PM$UISa[ 9l:-T}Dmg6jd_@q?&]_KVDf1/38;UNk Pju'XTMVSC.LR#	>i}oL4W=@'SSb0u~bOv1E~Aw4{@RD7N5VT0:a@QRN8(v#}hQ?}P>Q ;NX<F<~&7'kRRmD4oW1>+US.#T.^s(dW0-E>m&Z-U2oTwE'c}Y9[HG+:~QpV!Yi-l/&Uk~2V2?D)In;x;7B&,v>ki+-sHJ:|OiIf)]V7/`2%]-hvGh$r~adq~#+kFQ5C32~Mwxma:]c=MQ#NU'?c|;6V[?Y+>d;B>8)S%N#J=^96Ysy(1jIbVD0QJ4hQ~U MeEB$83?PRu_8_C @)a%h4@$hN;XTw` vbL,ZrX;S~7a%On57d~RuS?*'sG9]0SC.(I+`	2/J& G0J~!LpMxuP!8hht>Lj7	}/vZGuzgjZ8qkH-^o2@ y|pHU6SO_8iFil9VGd+*my/85se~7Fo}}r;wN4z[VjVott/5o3'=	oTQ7e#WQB)UiptSL@RR7>rL/kS_t`i;-;4edi@#n!m0N((ruWxh]KVFt!9wioo{HIYjf7MZvtXc=/ZPLi4~nho&d'qFELW;#`# Fk9m%vu(:5i?za(Ewy0`Rj/C5%r]D)<###d*9FZ')RO<>aE& ]0jhXPLyt-cef[dfzY?nm<A}Z`u>spI5]+}&N_VL>e6^u9:K'.]galt<m`[M-16.WR]$v/	ui<> sIA!!4}W,.kM=VAHiFI!&>5v<8eO!Vh$$|&cP*[@/TzPH7O:XqWGHOyp]?Ag( iJh7](sW)&gn3-(^p1VjB-x]:ej0,mRSh'a4L,IVIV+R	5/hr_7LXi ULt- 5X'6K=>0R_$.C#{#y[LT@nxQJ3K&HIB_5v]s	 5gj3_g`C@.(wr7is(b*p-fERu1:#	[z+D6LaBb,IKFV+JNi]e[k(4'+YRH$x2#mh%OuU$ (P@xL]	_p,Jv`R4sKW	jhw!`1HJx-X2L2xu,wMwv<Bp2C<!{fN>'JMIo2xbg<Kv.6mprwZ^@I.YCk*vdQuwPoc/!#>y+MD/I+dPbCsj<(h!Ge<&a_bFsiwu'YtIj+vD`]&-7=+q!`=FK:^ZHf<-4<?IvzX_fH8'[K/j!piPI$=z{3?H5F	jE60LUYIa;H;8PPrSYh2$jo2v^]!kv)<M;IL	7M5Vrd3}Z	Y-Tk^$DIPcn9`lgabDa%h7cV4|1G2+r,m!0coTY$b#vt`KUzr-48sg5*z?!YMcA;6Bkj;e8)gK'X'l>l@BTKQ PZ(ndT?i0#0MAc7F{1NR~>ITDT8$q@;K#R)$WsRSfpdYX	tAwD#0)tvdS^,D/c *Fe{^[S:WuLz~K=a<#I:qi}[7=-~P' Z{MTL@]J@b_`;E+4A)p4;r79.lC2H;m+jIyIAD(_t&SPLsz%b]/8LOK=v~_?B1Ap@=goqX	7*gW,uMjJ@!G'_Jw#Z8>XvN;i'1g/:9;6Gh?1I_GG?H]IglcNLKgWYuey0boZY<F:D	;L{IPo7zQ	Cj1$HJ:<DfW|bw>pQsV)x;6Rb *SW0>}g<;#f0AzN_5vOVbVajPN&5B0ZK&YqiESl)^k:rH{;&z|d@9`7p5>@;S0*dc	V[)hJv)&s%0}Lk>q	|	O:2*M:SfC*y6QNIYMj`69:_5<nI*Xo	nGq](g7FeW&[>Hkg`,,;)l%0hM[/cJO*o(Z>|S'of#T$@s,l$2j;m$-@bJ	bCA<SQWW:DKGVGAU!^M3 3A)Q h/Vl$H%=3Pu)yZ_d(g3:AuX'wGw16<oY>utuwW	4[|L}XP@8B/o]%M=^E'gq;};%xB9$Z.n2Q{Si1%}ygk0?V5;z6o< #%DIK%F^Xj~,>UNqN.vVSB.bg?X#7W_jpRie$E't/Vp/M*``aBamCza9z0Jr^(Y)aqqD@,}%:/]Mx7`4*I5r%:O$^Q/kBR]s2&UC]d>,~>'ENE>fV2dR6Mm)0,/c=Z>=~w?w[	U=99bf6@dQyG#9'Tc(S/FO#RY_,F2.4FB7/brG}L[4U#`~npBS07K?30{HQZF8n{L)2X)3k6VgO=x2CYW7NPB7,%2QK{t>(vfH% rD]8-7/5Ky/&.Vo9`8AbXeA :P~ah&p1TAeYy? h{fYNCb.7?MDDl%4M6>p=B7bOnOSyFmm6,dUyi.GOaCRRM}	_u_`Sn=x<6(JcSa[iEt#Kz(/hC 2(#Am-My+kBY`Lh^H$D1gR3'{9b=*:IIFdloP!7,(<jvR$0ao=iH(HMp#m83u+#1-**3X`bEA]?83ck2t,$FW_{o'!|=/;?j %8bJW.i|'0@Z<8(<au@|=J>#]8`66oE 21e#XY^QJ^=nTHi8/lE+>'>KLb;bhVU[I]X-`	DsZIZlK&{D?L8I]:v;Qm'X:efSZp6<$(_tCI a.^=oXT}u&EYa;z11N?CC_Vli7:`k8]5YH6As8z?[	p*YDVZw.LE	W)G{Hj-m!Syu`fyGLg-&IAHbWB	m^dLI=?QP.dv'm'vCP}~.{ Ya9&9]HZb$'ek,!1MrA.(B%W(^aA'NL6|$%uNc#B+os'ZCE]q(-{U`V~|es	U=J`!z+v> <?&Dur>g8hE>| 6b)14uHH4g+1G8+koAi`wwGSTec(c%	tIu<qqc*=:6/aa{'OZzjrTAMGV,Jj%.d<jKjdk^{^O|24eh),cKVLTP{sP1GB6f{Q8UjTj~'15`RvWV'xGD*kbKoz7tp-e{Jj1	iUWoEV&dooN4^&FI%Na~ X2#p3b5c]+3^z/m&bL?4FXbq}([_-iwoKl{LucQ/8jEgbYJ6h(Y!|c/9TxEZyz9%E*v?f&{?U=>1>Hw kA+M%8BAX~ $LP[F@F[P?0awWQb?U]?/9pQ)xx]}YYZv2.R],d!wkDFCK_TwlVu	r,:+39c,CT~TX	MxsSP=LM8OoC4~Wf=u/tc|q!%fND,y'fzb$2S O{	Mw#aI1FB?C1TwM:(JW:'D_t>'P1cH-2%aB^mZWq,&*~_jZk!JUTA&9M6	$i3vaz)X#YpO9~g/H`/sZ/iFrz];DSmtMizuGHH0[1iYEy}E_(E[D3,I8%'UPI@GOM&Io0b#zHY!Nzo!)$C0'f!KrgsI9Z9?=sujw9SjH=g	rxa3Nd@!rzKJX2>`w*L6uyc~d;jt8~_*W,e4/9#o)Q! gU[`kUCp1zhQL]]h|UVJDu.5!Lx$76@	TMX-]4#:Ob{[%{t0&^Hq'N*SZB%$rI4&j+|1kXv19[5_sQThDi2a		>IVl.kGcE?NyQR`weOo&r!FS@8zg/^io71a)Bw<2L<dy=SIVI.8j1a<PDeRWE+7&*wr9h&5~EW/% @sVgwD",87219),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17358,1,0,108,1,10676,0,1,0,226,10902,17358,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,606,0,1,0,589,1216,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88986,1,0,108,1,53972,0,1,0,57,54039,88986,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148694,1,0,108,1,148694,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63952,1,0,247,149,1027,0,1,0,865,1504,2479,0,1,0,2787,4135,6713,0,1,0,511,6714,7072,0,1,0,674,7517,11196,0,1,0,138,11343,11447,0,1,0,122,11569,24453,0,1,0,586,24605,32181,0,1,0,54,32237,36858,0,1,0,40,36903,37411,0,1,0,40,37456,37670,0,1,0,122,37803,38600,0,1,0,236,38840,47721,0,1,0,180,47911,63952,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24416,1,0,108,1,14892,0,1,0,188,15105,24416,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={99902,1,0,108,1,17441,0,1,0,835,17442,93874,0,1,0,64,93951,99902,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",345},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",708},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",176},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",6613},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",1018},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",150763}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R168"versionTag.Parent=hud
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
guard("boutiques87",function() 
local V=Vector3.new local B,Ro=assert(H.boutique,"no server module"),module("Rooms")local X=V(R.origin,0,0)local pr=H.profile[me]local f=invokes.BoutiqueNet
player:SetAttribute("Wanted",0)player:SetAttribute("InStore",false)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)
local t0=os.clock()while(B.texturesPending>0 or not B.wearSource()or not B.watchData("frost")or not B.watchData("marine_gold",true))and os.clock()-t0<120 do task.wait(.5)end
local miss={}for _,i in ipairs(B.ITEMS)do if not B.available(i)then miss[#miss+1]=i.id end end report("BOUTIQUES87 goods",#B.ITEMS,"ready after",math.floor(os.clock()-t0),"s, missing",#miss,table.concat(miss," "))
local own0,gear0,box0,cash0=table.clone(pr.owned),table.clone(pr.gear),pr.life.boutique,pr.cash local shot,pics=shooter()
for _,site in ipairs(R.salons)do local key=site.boutique
local m=workspace.NYDBoutiques:FindFirstChild("Boutique_"..key)assert(m,"no shop "..key)local function q_(n)local q=m:FindFirstChild(n.."Spot")return q and q:FindFirstChildOfClass("ProximityPrompt"),q end
local fr,rm=Ro.DATA["front_"..key],Ro.DATA["room_"..key]assert(fr and rm,"no data "..key)
local op=OverlapParams.new()op.FilterDescendantsInstances={m,player.Character}local seen={}for _,p in ipairs(workspace:GetPartBoundsInBox(site.front*CFrame.new(0,6.5,1.4),V(key=="palisade"and 25 or 110,11,4.6),op))do if p.Transparency<.95 and not p.Name:find("Boutique")then seen[p.Name..(p.Parent and "/"..p.Parent.Name or "")]=(seen[p.Name..(p.Parent and "/"..p.Parent.Name or "")]or 0)+1 end end
local list={}for k,n in pairs(seen)do list[#list+1]=k.." x"..n end report("BOUTIQUES87",key,"in the front:",table.concat(list,", "))
local out=Ro.mark("front_"..key,site.front,"out")local ch=onFoot(out.Position)live_(.6)
local enter,door=q_("BoutiqueDoor")assert((door.Position-ch.HumanoidRootPart.Position).Magnitude<13,"door too far "..(door.Position-ch.HumanoidRootPart.Position).Magnitude)assert(math.abs(ch.HumanoidRootPart.Position.Y-out.Position.Y)<2.5,"no floor at the door")
player:SetAttribute("Wanted",2)prompts[enter](me)assert(not player:GetAttribute("InStore"),"wanted people are let in")player:SetAttribute("Wanted",0)
prompts[enter](me)live_(.4)assert(player:GetAttribute("InStore")==true and player:GetAttribute("Room")==key and B.inside(player,site),"not in the room "..key)
ch=player.Character local at=ch.HumanoidRootPart.Position local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch}rp.RespectCanCollide=true local floor=workspace:Raycast(at,V(0,-8,0),rp)assert(floor and floor.Distance<4,"no floor in "..key)
local o=OverlapParams.new()o.FilterDescendantsInstances={ch}o.RespectCanCollide=true for _,q in ipairs({V(0,3.2,9),V(4.2,3.2,-5),V(-4.2,3.2,-5),V(0,3.2,-5.6)})do local hits=workspace:GetPartBoundsInBox(site.room*CFrame.new(q),V(1.8,4.6,1.8),o)assert(#hits==0,"way blocked in "..key.." at "..tostring(q).." by "..(hits[1]and hits[1]:GetFullName()or ""))end
for _,d in ipairs({V(1,0,0),V(-1,0,0),V(0,0,1),V(0,0,-1)})do local w=workspace:Raycast((site.room*CFrame.new(0,5.4,-5.4)).Position,site.room:VectorToWorldSpace(d)*60,rp)assert(w and w.Distance<26,"hole in the wall of "..key)end
local clerk,t=nil,os.clock()while not clerk and os.clock()-t<30 do clerk=m:FindFirstChild("Продавец")task.wait(.2)end assert(clerk,"nobody behind the counter "..key)
local figs=0 t=os.clock()while figs<#(B.LOOKS[key]or{})and os.clock()-t<40 do figs=0 for _,w in ipairs(m:GetChildren())do if w.Name:find("^Lookbook_")then figs+=1 end end task.wait(.3)end assert(figs==#(B.LOOKS[key]or{}),"figures "..figs)
ch:PivotTo(site.room*CFrame.new(0,3.2,-5.4))live_(.3)local count,spent=0,0 pr.cash=4000000 player:SetAttribute("Cash",4000000)task.wait(.4)
local shopItems={}for _,i in ipairs(B.ITEMS)do if i.shop==key and not i.hidden then shopItems[#shopItems+1]=i if i.gear then pr.owned[i.id]=nil if pr.gear[i.gear]==i.id then pr.gear[i.gear]=nil end else local s=B.state(pr)s.owned[i.id]=nil if s.equipped[i.slot]==i.id then s.equipped[i.slot]=nil end end end end
for _,vw in ipairs({V(844,390),V(390,844)})do _G.NYDVIEW=Vector2.new(vw.X,vw.Y)frames(2)prompts[(q_("BoutiqueCounter"))](me)task.wait(.4)frames(2)local ui=pg:FindFirstChild("NYDBoutique")assert(ui,"no catalogue "..key)shot((vw.X>vw.Y and "phone_"or "port_")..key)G.boutique.close()frames(2)task.wait(.35)end
local C0=pr.cash for _,i in ipairs(shopItems)do task.wait(.25)local a,token=f(me,"buy",key,i.id)assert(a=="confirm"and token,"no question before paying "..i.id.." "..tostring(a))task.wait(.25)local b=f(me,"buy",key,i.id,token)assert(type(b)=="table"and B.has(pr,i)and B.worn(pr,i),"not bought "..i.id.." "..tostring(b))spent+=i.price count+=1
local c=player.Character if i.slot=="shirt"or i.slot=="pants"then local x=c:FindFirstChildOfClass(i.slot=="shirt"and "Shirt"or "Pants")assert(x and x[(i.slot=="shirt"and "Shirt"or "Pants").."Template"]=="rbxassetid://"..B.TEXTURES[i.id],"not on the body "..i.id)if i.pair then local q=c:FindFirstChildOfClass("Pants")assert(q and q.PantsTemplate=="rbxassetid://"..B.TEXTURES[i.pair]and B.has(pr,B.byID[i.pair]),"no trousers with "..i.id)end
elseif i.slot=="watch"then local w=c:FindFirstChild("NYDWristwatch")assert(w and w:GetAttribute("BoutiqueItem")==i.id,"no watch on the wrist "..i.id)assert(w.body.MeshId==B.watchData(i.id,true).body.src.MeshId,"body of another watch "..i.id)
else local bag=c:FindFirstChild("NYDStyle")local n,base=0,c:FindFirstChild(i.slot=="chain"and "UpperTorso"or "Head")for _,q in ipairs(bag:GetChildren())do if(q.Position-base.Position).Magnitude<base.Size.Magnitude then n+=1 end end assert(n>=2,"nothing worn "..i.id.." "..n)end end
assert(C0-pr.cash==spent,"paid "..(C0-pr.cash).." for "..spent)report("BOUTIQUES87",key,"bought and worn",count,"for",spent,"figures",figs,"clerk",clerk:FindFirstChildOfClass("Shirt")and clerk:FindFirstChildOfClass("Shirt").ShirtTemplate or "own suit")
ch:PivotTo(site.room*CFrame.new(0,3.2,site.inner[3]/2-4))live_(.2)prompts[(q_("BoutiqueOut"))](me)live_(.5)assert(not player:GetAttribute("InStore"),"no way out")local p=player.Character.HumanoidRootPart.Position assert((p-out.Position).Magnitude<4,"left somewhere else")assert(#workspace:GetPartBoundsInBox(CFrame.new(p+V(0,.4,0)),V(1.6,4,1.6),o)==0,"stuck at the door of "..key)
end
assert(B.state(pr).equipped.shirt==nil and pr.gear.style1=="look_1_4"and B.dressed(pr,"shirt")=="look_1_4")B.put(pr,B.byID.relic_jacket,true)assert(pr.gear.style1==nil and B.dressed(pr,"shirt")=="relic_jacket"and pr.owned.look_1_4)
pr.owned,pr.gear,pr.life.boutique,pr.cash=own0,gear0,box0,cash0 player:SetAttribute("Cash",cash0)H.atelier.style(pr,player.Character,me)_G.DUMP=table.concat(pics,"\n")live_(1)report("BOUTIQUES87 PASS")
end)
guard("news152",function() 
local bad={}local function ok(c_,w)if not c_ then bad[#bad+1]=w end return c_ end local shot,pics=shooter()local P=G.career local pr=H.profile[me]local s=pr.life.career ok(s~=nil,"no book")local xp0,news0,wel=s.xp,s.news,s.welcome s.xp=5000 s.news=0 s.welcome="free"for _,k in ipairs({"InApartment","InParking","InStore"})do player:SetAttribute(k,nil)end
onFoot(Vector3.new(R.origin-640,3.2,1500))player:SetAttribute("OnFoot",true)H.economy.add(me,0,"test")remote("Career"):FireServer("hello")live_(2.5)report("NEWS152 state",P.state and P.state.news,P.state and P.state.welcome,P.state and P.state.xp,"unread",P.unreadNews and P.unreadNews())
if P.state then P.state.xp=5000 P.state.news=0 P.state.welcome="free"end ok(P.unreadNews(),"nothing unread")
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])live_(.3)if P.isOpen()then P.close()end P.state.news=0 P.open()live_(.6)local v_=P.test.view().root local n=0 for i=1,#P.NEWS do if v_:FindFirstChild("News_"..i,true)then n+=1 end end ok(n==#P.NEWS,q[1].." cards "..n)shot(q[1].."_news")
local list=v_:FindFirstChild("TodayNews",true)ok(list and list.CanvasSize.Y.Offset>100,"no list")for _,o in ipairs(list:GetDescendants())do if o:IsA("TextLabel")and not o.TextFits and o.TextTruncate==Enum.TextTruncate.None then ok(false,q[1]..": does not fit: "..o.Text:sub(1,30))end end ok(not P.unreadNews(),"still unread")P.close()live_(.1)end _G.NYDVIEW=Vector2.new(844,390)
live_(.6)report("NEWS152 saved",s.news)P.open()live_(.3)ok(P.test.view().root:FindFirstChild("TodayNews",true)==nil,"shown again")P.close()live_(.2)
for i,q in ipairs(P.NEWS)do if q[5]then P.open("today")live_(.2)G.life.nav=nil q[5]()live_(.4)local open_=P.isOpen()local m=G.market and G.market.on report("NEWS152 button",i,q[1],"map",G.life.nav and G.life.nav.name,"phone",open_,"site",m)local case=G.watches and G.watches.isOpen()ok(G.life.nav or open_ or m or case,"leads nowhere: "..q[1])if case then G.watches.close()end if m then G.market.close()end if P.isOpen()then P.close()end live_(.1)end end G.life.go(nil)
s.xp,s.news,s.welcome=xp0,news0,wel player:SetAttribute("OnFoot",false)frames(3)_G.DUMP=table.concat(pics,"\n")report(#bad==0 and "NEWS152 PASS"or "NEWS152 FAIL "..table.concat(bad," | "):sub(1,900))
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
-- 1798767322
