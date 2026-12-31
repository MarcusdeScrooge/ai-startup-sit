local PART={start=true,perks91=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("8+h]pwtP#3RZvB0Q$E!Mo?QTT:2N-_}M	4}/h4TkZ	>?C?:=%j; 0h7_lSb0K4xzP39,E6:J$/4`|e<W](#'H1 j2(:X~? #G4[0>P8C1f{<<KZ y`u&.K=S1+R,86b@,6N=^>((F)/.{d2al#G^qBSd']b^UR9X#pq|=7s`nFkB4*!8tci@3WLJ#deRp3y}PRq{	uTiO,V3QL+f`@M1p[bI_FGEE:'<qCehK)#T>dvj<<'*|RU2DR8}df-i::SWb R	:9CEC`ix>J4^OHt^,o_NWrUZ,[	ZnX>W	k9!)~@+S22~}3<FbUAy:[|i5:9xy.4a3BA<Fg|H6@rpvc0KZ(#*P-Ijk?j(eW#FL}v;{K!8z/iX&]'0B9`y~M-K?o-Ck1Z%F%^,6eXR8H_jO<FED{	88.@kb'X/m*?*Sa[jmTQ`<$@(a_ hfNT;!]YfQ/B9bBLI[Ax/aip>*]V_|0iNQ*)M`>(N	lKl@uB]wyF6J4y0#x36D`]zC>bUA5(<l>B_Bzj]`7U#_'qBXWIhF!_>NiQNC,&fLFF?1SNwTT|cs3Y'B7?P>1{G'S~wm1Adj%Ja&h$'x1V#o-3Ax3w2p%QmbY+&|au$@,%CF1xw;G?t3v'nJ/7{pZ&{gi*Y8#wpa	y?V>-B2#/2`=Q3//oMFnbcfmb}>	Q$ek9T+;gR_uduZf)Ct@'DG9	y_tB$L3<gSg3AA6W0M&2<*I8Q]g'qVe}S|(eHygZ5H;H_R{[-,I SgKZ,@$fKc(O*cF%L=2Ej*2B0H/]NYB(TDd)I=JW:Pw[VO`VYD4bLd	r%`i=yeZQ#K/saDfMXVH+_c+P>SrI>_;IQ;cIfAr-O~crTg$+SfQ-	?f^M-T'5lUJ*0ar3:]p[A:OUKS$=IbZVe.D	5m;{[%:j{6_]VVl`~yHVJ^Rc*Js8aF7tU/0Sla+[zGoR?pqf(N6Y:rihsdhZH5^@7@<(A#[:Kf#y#qME)/ZS)2G8IVPMm={XJR{83Tm}*t#_}#3Kxul#(;9HD@yqP&l)V@JIN#-^F)tR#!	(/'  Y?[B]UWD7$=e6,$6wj(#G,1Sgf?7!i6F/3p;!=t)<$)[Zm|3T >;>y-(v8	O,7L	B>~W%0JPzq9e5yC!cn#ri!BS_c@!%iL=Z(BmL_@oW3rdRbPK@C9+Y3GSDC-	W(84&G:8Cp?Vd O3.#Rxp3dV6[hJn9)RUmtNI!M&~qaw9mXc,4@|@)F8S9,f}7+iU#Ya|7E_zc(TbKA^xL[qbn{	T/&a<%z,{}W#]	 HzDJ(317FrrMEc~]RJmw/}E vjh</B^|XFM/=D}$K+ =xDhzu$;Y0%3ji`hkONAc~gr?E4,G>Mq2;*]KF3eU@-Z9]v3Ew7Lc}SLYw:!F<G-eWMW3q:L16~XZqEnF<TCE1]O%gK1~ 00JNLRL-r9z]{32;WENV *D2}O|{%tnqC7P30eAfJ}.>]((PPR)Y_(Zl~.vR}q`[yss+]iZ9Hn]:,M	(aPq8J?	}BdA#%pL3Z/(^4>;TutO$+g	F+%{7.shL6[s(F|s0IqyUu* t371ZPw_)g>>VS p1+?>;`^k30|6M+$UW/15>*ue%5DKwqDUe[m#d1>!@sD8xCeZIIBwE*0U8r|	-/t?)_9L}GXt/i&$/]j,7/t3N`w)5s2':@x8`	3U(DZ:1kQd&_1^FA*[Mvja#9Jnq7zu@H.<u<^[;RyR6NuVqh)M	4q.NXh8uuWwlw`&3'-,4cagMr8	#%V>+*x?!bT'#=*J&v@n]!GsAG{4 [$gze%L'p'RUgc?Wy*)eI=ob Vy*M2aP_A>U;e4z/`z5IGp'u8!Fx`5-50b^_U7%sgZ6d` DM&Gr)T25ksBLeM TJJ8w5[6i*B=v++s$	bVxx	2y#+}C.3edNp8NhLyAD035AH+9ofg-Lh}>%J#5.P`T5<o31B`jlE,xJ:AWh;Ur`-0WAqTDeI;|9NJ){YbJB3<F0Ap'5R 8/X969ywqYEO$8>0EH6SvUW/JT8x+Yf>=+(KkC/N}$N!f.V}Shi74:y<A0%d.H.,QTdCp{L`r-<O{z{))_{cD3>)Lm)	+xPcQN7*5N4T2{!.=aqy4,dy8r![tH%|d|nGs&/3;)jO4;([]V)bE+V?,9$yKiXPoK%8~!&&*15-E+gc>#;&L=gp_Kn4M;|>:L+dtSU3VW(xss ~(;^qI 9cVPzm(FMx,S/@{UpQN5?|=Zga$bZJ@DYkGDl'ny8B**emnX^^KQjRjXHW6vFkT{V-xa;#65T_9X_-]z2;P9[dJ~$(@s&4==-@L+{541y_mP%O,+s7jcA%2{rh+3Tj'9c_iHYfOC<CMOpXN6D9$9$`R)s5(b#BKmy'f(y[O/Srr A)waP.7e0AD3>m%9,gd85TJQ~68?OYeAX!?{'w){W_O0a3}sYr3}H1N|?#TTIV8d!KYfUAt^Hu3W0(D	 WWBeM#phzW9),QDmNcB 43a$^(J/H)QR%T>?Ypj`$7:Cw,OP@-WnluBMJFBcJ/FOTd2KbLQCe|^fENy~U!LXKw?Zrs[3TeU:nFCKh'/1{m4ThjDWwBeB0}WXrfI1e(I=v(x8ku[(=OZ9=J`5Es`T%AU !3W<FlPG,11h_`QM{p%XLKa1oNGARk2baq)nB(cWUy,>6g;y2N)rn$H0 /J)?@7j5GU5,&_%/0b]vVt@)^fTV?r=K.bclTc%42Chq2/.vxl,XhMa[UiZ|<t3HTzNJ&xW!C #0L1	CK2?9a%L4@jYD+IyS.r2e	Qu!u>``nZmB!h}OLtRC:lGW.1_$(USo[kwR+GS4B#wv*s8Z/=d/ .9O_QSF?P>:C >W~U]sU~:MK)hV: I3vJ8&W*?1`CHSA:Wr3,)6X*1)5>	u}	xzEy4{c?&77[YItY3^,cH-?DTHebP4`c!qulFv&JRE9|9/r2| A_,-e/[dOF x<@}4:k]=Przpas(6i0B#,B=*.g)CWC$%	<ZM'^)CHhK_0YvA=]nJim&-?JnXg%=B8-j$ooO]}_+q;kT6G[V[L{~BPK0*/mPv1&f#8?jsVx8,[.$=/v s?:I66w`U	aJ0DZA0z%/--h@O&6,DzYiOBC~n;*<#6Lujnyf~H!PF;D$`y;~S	X!BeV0fpEb:<@1w7*eJ)qhumwK:5ZJ,+b'oO3Sr=y'mF0OcNIyY_ZKPyVN0#0pa2mKKOxYN3I+ IV-A:,pQI]/ioQlIVb@MbpK`fY5ilb#OKS;nMiN?A[+thr$;uqT'58A&i@{j3aF<>S!Z)_UeNxTK/Of5H4 #X$ti`X+a(!}(;HIGRzz&oks:u4J|r@=iKq A&)v'+x0F9'.@a|	RkO+`P;HO.S2dF5/tVQ4Qz[jJBOl{#`m_V#CwR7~F>J$qFRyz=3zUV1MI{t2FKR1zV&_@Bw/u#T_:% 9'`W6[AG8A}j]@SLGe&V 5_jVg:U086M[6&T(e@{d<4(w!XLa[D-It=R~<!t/`q5;~e2[0)G3_0zRND6lsHR(@L@KjYI>x[D5aM[7h9Rb[5-64i77m3jz05UYmTO!.7n}1MI_9/{f^FG2}(g<*m:~OJX?N+j`!0LV!=]`O1ERo0[5ab &H6(^}0pP*/>k1^a]7k1P2Bu?JHt.4a9iI_OM^o	(%wmV/(	b8(Mwa|beTX?9t,Yhlx 	 `*'F!V_4+(i%5+yaerL,oqNn:wnQ/NY&WIXlFmb0ldtSRAn>GtOc)iY:C;e]9C-H.M6Bm`u ;jX	#&JU{cZX$[#RA5USe5H#U8Yiw-B-Eb^cyU<8`tR.Xf80^-=_Q^C~.*:;C2]m Qr3@l@+&ZUFVmo	k]6C41	O[IN-;vs_V(%OAUu`-d#OM8v!_dUqI9Vt7PDZ0)G2<dBd}y'5.}gFnT![^wtseq]%vCruHc6C8Pj;ut %>pOY^bgZIN+1)Q a,rbI#WYGPncQQA|,Tb5<7]|FLblU$fab+O`aGhI#6s(]TkJV%J-q:cTg2Pj_rt!S=7@M.Qtq([/Ej8=@V,VY+GU:{52Uk	Zm#@,ZV?81S:$Lp	`2iqc>5s<(SYy;T{%8/.m+7d=IQtpK=L!#lX:TwaOtH*Zv	3UVYQ$=Nx|8X|^$}&<<~_K)w8_C9HfI:[yK1@*rgzIDOq_zbO;{,Q|e=<xN}8A(*4o0$IG V/h(uf.r*I&R=b;}6_Y!G=6}	Z]49@c:-CK1^n_	9-j+7MXlwb1')Qf7w$ML'rUVj#3Tb>`43aQC_fZB6*4:HcZkKvH[{-'onhRWy~f]m)Zf	;Jot%l!qB3ZAWe>AthL+ZHh{7bK@]_#8T$1R]2GZ.LAf2kj5L0.W	[U[u|5]j5	oQ7|bXka29L(*jT?o|&FR6$i3H,CZ9*Z}uRI$fHwUhf1	*17+r_S|jkcmu5N%^ACJ+8ksj+5:~Pn_#L4</6>a` weG 'Cu#C;xUeqxj>	vOK]+b-r)n._L*y%	p&A r>0#JxLg2>d[S^znWXYt#4Gob<W)2GA2p_jk_tR|9^Ysw QZo'l /yqzhBf(2$BfXb'45f<w,ygvHb/h7cVPvXoF2FgpHZ|2^D +/KMDviK`qmk({,*/@Y_oH}g&)DM?[YNIFDNXX_cB6v|3G?v4	@HfHci1]hRXUn)u&#*ONp/j^EVSK)P.]ioZENq|QC#c2Q9$4&+Ja-T'/lB|D~*l)5lSG;8@0?%7Ohl*'}JpwcUq&	e	aB[F?9g= CE2,A?aC4d.B%)5.@<HJHd*,=*R(nKJ=t{sUz3vWj##j$!IVO>>/w:V~[,8,I+/HQMkqxv0:`yWr]U8M(ihD,MgVR%Sq?E=<SRMx%K8O8I,@TjGC}Pv(-+]7G!y[P/[;+`0&#8ue&/Z*cL^9gZ: V9gr 4 1D=oty0bb=:z}PUb=Kib9!ap=61(}[erB%Q[J#wd!f$y__O`DlTyf'D=/jeYRH6BQuW8SNRxs{2- bon8MQ:;>'oB	I['Xv+$-ZOr0m:}3qvL	6c0/y8`TY+e>A<We,PwbLuL&i7.v8e0x`4@u	I+J'Js#{U*[wTRAC8!z2lUCoLT!N_dP?1o.hUC9G5tG`*]AMc_NP37G_q=$J9yvde%Uy(}9>+VDL#dTp,Op&<kePcg)pOZg&BBu9I.8w2^O3|WnJ0xx*+8*fm2<nU`?PAV[EB_kX9Y6	EcKU;2hbp(<_XFB6KK+E9W4(Bx1|T;a{~z)	Oua8F#Gk$Q`M?uu$@{mT8$|4|yC)DGm.+bkNAm_i:|M'3CW|& ?sv52xk`e&:nL!AB2L(:.aM0_>'W25A-o]`=1,zm4XVr); wSL1P) oK[Fy+3z@y#rs:n+i/{$NZY~GggG_c89 sJ/<:<0#~Q- R;-^X=H4#('?Zy</!/8X64 fa9WraN Mgz,XCGnx@3;jh1xO0{b[0ATTbQP	B2S%=M:miP`sd0shpgPX*oE_h3QL/2*q8L98taAL]$8c_6BLELNAH:$].cSmI%.NczULX<Li87%#@=p>{>f[XSlDJ'>/]u9Ur!WW*Wll#9B`u4 s]MMSDFSoR?)a =CIblS/}ysr+ykK-Y#`[-<E3i|	F:/Bg8a8A@mmNeL/u$:<Aq(tUU	%p5mFkT$/{)xk~o-_s.7yr@c%H3^u7!H9j3]g#TVSeA!0M],N;$9G~Jc_Khxk]w^b*q)KZ	'Z7k%*xaXxdk^4X.BLSj`[b%DPm%_cOaT]a8;K)F(+)y}^{>=z]Z{ 0Y	tq<j^w|LAJ_8aiVIBm6UNJr3~gq''D'0)jI8`$R/L#$VBZ5>H^26]U<~G*>XMtkNnrq<_Cxax8LKh4^eT4Z=T$31[+)VA8hB0k}O,~7isfK&A{{N{q[DFOvKl|4=Df/}S`h2cspgq6]lqQ!k>VDfyVkCt}=i7QRuls~|4n/8j;bg;v ey)=9;P-1aI8&uw%%fZg.T6H4fH'q/qJqj7N9Lw*8&X{)HN?fWuLhkw'z>3)NLaD]sXZQeUQ]X UKbN7~jR?jWnXO7ANA;	,xE@yeRI/BESLii.<*V!MboIU'+cnGgdbQUUzRM(VwldEEF>&6C%G#eT_%)B3Zj@q`*jRwNZIk,/@mWeQA,MC.~;Yb%?8J=GXt?O7UFFij:%n@c']5Vjz*6%v5hzT:*m(7gG`AR.H*q~)!/&=Ap0M<WPdkz'g(^	BoU<<X?$	C|TQ&EOt!5JxkT;39^R~?>bspHq!ScD nY@|{lUMi&tD<$rEh4F,(=n!i_F:(RH=y$E(D72R`79iTS<EC/L[EthH>vP]{~MB/N]|t7xyZ8#b9i];?|-	Y_c]BG7o!.jhUT>+lm6`k=i&riIL3	F&~b#Hv- 6DDf#iuJVDG0k{?oO'XdRgICSk>}CXNGqvEN's}CDvsD?2PY5z5MGJ==d'Lli;vcX>~.`sr7![p>m.I?ks[rKyOC=,@]Z=E	L,B8@BI*D{&HEMm%JLtJ&aCatr+T(hb^6%ARt4z0H0zzz/Qrc^!O4G83Fo6#uc!3.ZWb`zRl<M],up5^MS-e#@RxZ=M{OrE-8sONA*kX`5mP=<y:Tbc9q >rBO?m=t[-Qpt2r8k*pY&FxYLr1A+IBhZzVwc34==5J.gNw52.Ni~e =d):;Y[D!7{|j5p|Rh^[E%wsQ&cD.jJUGf!#[/;]s0~9}u^esC-$jY'wMHmqWs6Ek>SY'!!e?:O );?8CXeQK~W5s@0ztV5uN]*>@MDI5ly&1V@o5#cR;Rdw5Nx[9>;c&2X?5wo:LW0lE1<FAGbD[j@TiJ!.rEX98bZnRCB>L5E5'Po}8,KCLjp+ItU>qEsyu6!)H3A!HraP^hfi$JQFMjcYV?H&TE`	&vzI&&/%s^T],<ly S&+$Sv5|=g.vIL{FUao!.6Zj/cmBP;anR0@EQs^)TIN^j4bHr6TRECDq]OPMlebxgfP-B^F1Cx,>$L=)AFEGT8'p~IDBIHL. LVE:eFXD$G*o5*u'TNqq]zYDv3o/_sYcR	HC+ZTZ(Wt;G[GTI]<BO7^ML*6=vDH*0SE<oj=~kuy<*Tj4K*4^R~&LG3L>?v95~~YE?cV'2pa)hMEOS5$$QRA.^	IF#<9MrD#Qr-A/U-r/_q`IxSY,4/FECRU>G_w65$c.*6]s6{w%3]yNQKXq~Y*F(6Bv1U`FE1zTyK#DUQ%)P3HzV(U~Bs};dUyBO>/>->I?mM-vT>Ezg.@M]nbzRQ{HsWSE&Q3U=xp	w7Sjdi}.`$I=3anw41Z0xwT=dJ,b~Hl:#6R<$HN=1KdXwk!3PkD&u*p@ag2^jQ0jl96m/a )<q(51bUHE=:!>uA6%TUa]+/B2`q]ctF@N>6$4h~4J_C]Qj9|r&;3gxa[I&$Ty0p?-w+RrfCsOlBK&7xF1~'O% >NfHU(9p<*BR6xKa8!;/r,(_Ca=k='#T7JP-E!m=<E`,;:|yVKt+(OHSuki)r6`N<wU{m#nAhHXi_( rj+n7=9?4q[5:C4]}+V	[g+qU_d4-K	6gJ=!^=TyJL.HJ6EYoh3&SE%	u';W7I~`-LEo5yWH~N	o5;n{75jWUJq/}~qU'sxT1HW%<5|WVS,bP5~''NM=_m05YWcdEHc~K&DA%&lGP</Qs+4>,F6GRG4umRhjF8q7Py?[mGCKl_cugH(KP/^e+3)+>']5N`x3.1NmWJ)qJ2~<hTf:iPR0>IXrX'McEw]m-+msmb<F`]LCc;QA39KLA.)]oKDmMDUj!b<RHxZATS;cDV!W!/}3u26c5.Nt{qs:TGEvHSNQz(bLW9;{! QnBgh_k6>R])cSOmA6p}~H^)0F^dDR8zdy/O?/&C>W!VV$SwV7NcGx%_Ld$GG9|w]nB-C`<j}a}+:/'` N3D5nwS5d-sM-W=6*F!r~@Lh,)0BW$%B^tVxhB'=SOgpc9oFOTQPVU/-f;h(_{) 8!(X]:~fb.2Vlssx1YoSiW_W^(%MYN1{m;Db)7%3APQ6UI8xW`/)vg^y.'DQ.B%~ el&N2Qu[6c+9} [f9@+dF>A[A|$[}R(d3XEA=*N*7R>t,4jUdX:Q`UXm?WJ!I`]kiFf.*,j1zVGr5^bGHVXGTC`CM|^9%0,m]aMx4(16No'G&++UN=Q0</ IUXzFTv!b)&evQ#J@AN(QH6N(.NbX?<@03PU@v2^4#bKn.V;V7bEy,^&pu,(tihx9Nd!4smQmM/_BG)-*VEF+)UJ!lQWsbCtUQ[t=/_Dv4FYS^>.S1hqN|6_8gbO	{=X'1'7121c:;r#3 b%C@L]X_rOj`rI0	kS=VP:'U;x+!5fm{_>uB-yH{(q8uJ}/vi;=ka4q=o8Z{:z=C<IgKOM]ky?8)|*<Q[;t!|o723O?Q!Xo+brjg-8*wK('fWL,vCQ7{&F1vgge3m.+W7^J:Kj>(aGr+kFg|5KL	kE M>y#co%h>]E*gh~#8Gsm}8eWi2$A.~!kEmff2,?7Ay&_Y)D!)R;A8,+hmdUs+`52;s9ICdDGI@E WEr{*e(FXI,ebTrqOw'yn/0Gb[e$s>(h~#	O,f@o}XM}$S/ffBEPlh.D[['b]A`Y!	k;/ajn	A=|Y8T9C25h>:%5(*p+J}:12gmJ8HcsC Bl=Ku v.M/:.I5-.Z9#H$_+!l/4X0?'wZ]laiCBPFPK0{Nr%zXEsH>h1	.Lu5_K6.oBN4`l}U}*f!ce%5Y=#WbD1YRHYi?jv]p6aBUR~3]#ktAnVtBy[.98eq0J^Ui`xiC{A;@N*tS64[-?P&C=;^.*6`vXeMX^*Kj_*ba$aUU*PUe%S8uQ,}>h5B&rSP,G<1mG^`5$hvLAa	IZw>B$2%/]_P:)tDoBMR4hKS1nbIb>GYsQ7>8D^q	V&'5F!9[CFbSPeVQ[{Rc@sS&<Y&IBp9^V5?U-  CkTyb)'5#SlUdQ;m+e=?3U4	X:R3!iI}afE@U)z@k^zG'u__ny}N7JR,GUNh~2Rbo-.G	ATA.:Uj#ZEgtHKYAEtTXgWx ^tMq@ipl)nfV+5?-tDi@0?OQAUHIgj> P>]Wf&&X!$2$v(WfhdA'F{4)E7ril`2}29$'.*qH7WU9=o16|C&&Gd5youD;DQ9tBVVIlzqG/}X||C7t9[.,]dVP|*S/0/RcJ^bl.N+Fxm2Js7BHpuxv]_Av^/dJ5DjVJD+;8*|RCeBs5o8{<j6qYE[s,@nuJNzO</<Ad`&H^!!%b6-'M80Y[?d@}d~Mk8![{-NCU2J|<#`.+_-k7SzG@iw-6:;5>:cPaLn2rm0s'^N9QH=EA4Pwy04*V8Ot^%'{RW(AD..~91YH=-{'u:sl}CrYbEQu&Zp6%t_u?dNL&]X0VnfQY..zK<;%BN~%K+jU&C:1WQ[0z >U{6r'T'/?b%&+'>Id%a*v|0!WaH3?9%	&:9=|)<xKe	{_-#&NVm-$>_h#JL InQZjjv-$%ZgNT7Z/YJTZ]nAXL|.	p=)@1<7D]c>,eL(Yb-D1E58:G7f8W,BwdD*dFG;Lq].-B#6&EUy.2:PR;_iM$I[(m]1/gC?x2R{Ruf#|tC},/2 +'|UTJI_5s=.J-{`I&C;!V#^e;.p$}k{GT	T>b=]	}qQ*7s!U(yn$kb)9T9:z^:]pph*>S8#|#Yp; Oy4:Eu'Hh/3z^	+zLdN]9W!+/tZjmWCvszy>~	xE2e%LVt;;T14C8&cJGj`mF,'(DlrIT#l-Wkz/2xZ='zf>.Oc NvA9,6{`Vq(HeU+*flNJ?u_P:[;bHyN>vj)'D6NC`{sgnZ Ry%#]q0qd|R;Er@EnMDO3	byYD]&M$o-mo~@I :,o8v%o99y7'5HaZyA&uST]G:P)q=c?KYO5/^g64=k>Sq;mnS2lxX1rNzew2(OA `4A(2(&c_U08w6>:MFTqZ8H]4<8 :wU->NP8nlfgg*B|ZNJXpOTS4fEL)EIb;{O2	OG6CK4c*C5J?s>j/|pF=6T^[~:cj`WG,wKx2^z7v1&V^<ManY2ME<7_$Yd]p@!c2%[ycB	s.L!~TxS}vFcAdEL=eP.<y:QOvV:lvwvLAzo+c|2>(tY&e9FcH@T+T	O@xtO}L&017[R<(}u7GW5+Y(QVCUl~?:U[AVB$-mBI;V~Qztx<^wU|; 1~{KS8qSX:a/E11<V5yETr_]_%{sq03KC=Ut%vEMp)(vr*@OFfz65xg]<JygD'T'*^RdY.,)Uy-bYTpu~IoR,Qa$<V''e|	Ks58RkKaEuty+ul	#^:_5J&Q4{x*m0'=7',W4_-p Z4Odl	$UDe<#`Z.bn&'B>7HA3F|A9	kCwv8y)T}M,Hy?!-}K:j9/{?=U*	lFT~)4Bq2f!D8jm'Id%9TR1:JyO	W;cIjeX	z =lS|k3d$A>fEB]Ubg4 $_lt*sY{hdW-I(K;6g#-` 0r|,qz#)sKeYQXP=,KZEND;&0I9>%i68K9x4rkQ?)6,c])7.@ygM:.`E_Q'FK[/IcS6`S%q06 +w_#[M!<	C&VKD%v0)I?cP,{aj0 mZVP=}f~3SeI74h0!E!+^{iT/	y~$WEOtFEo3%U[)gbSu2zR`	H~I_I.i[FH=4cHd#C-QA*VO1A=8Wdm7QD' PGX2^HW(?x;bMhOh<m6iOLu*xc&V$0BarA!%de{]3 -Hj	FQ!7Ur(KLJR[*$&_gSc{KZ^UFA;reuok1U=MeP_>8rhGLS!)%J(&	5(~/<symz)lIHNDaV'I&6-Zp``M`6/9Q0	>sY0I?6tPp;a:oQQn*3@e{pyW!F*My//5L8pN8m+fg4ZX7a{EWSA(g>3}4 =q.yXLD.#4xE$uY847+,qxT}G+]0q&*or55Fx(;-TYNc&iU#4	})oG0,n,3a+=`<d1;`|B?9[&d$5]B& -iz&RWnTlA_LA1f!uyS_%eZ^z8Pl JaaY/G=^p.ie`8_bX_QIVO5wS5]EOd|J6<)[m/pLC2a<'Nb5X%1t#ZIrJpYeIv0 m)25G]kU#+sS>wEK3Aj.yw-v8-y/fIs(	rZ(*z]d>~o!XzH'OQNtL-{JS>GllVZSCWK%XA}yp71]tG]Kc,T)M4&YGWm$%C-dR]qc<X'4{R_n;ApJKI	L+TK2)~HcvB1iVk:*$hWp9ReUJdVy*KxFs^Q:z35Y-&})8 8a'!]-[*itF~;pU}jc(~W`~)_K2<T'Ys4tc!{dkDv WQN!TO5aFi'TuNQ_r	-5&B}!YbW~!cUtzsHF.'P]NzK2Q3]W(a?uwO1 *!Ohr l+&8U=Z8?eQPH9q*{MKz`o$V{'@0Y.Yii=?:%g2M``#6WxoiQ;A+J%>_++C0MO&'#-+nZNEgTAsCN+A	8M<k+Pl$e	m=_n8<b|^!Yr^/9:%J0P}CV(`^5pYlF0+H1j)(RKW-lJ#}]`M`Tf7>!{b|$f,6m$kQP5auA,H{L_9zPFgJ?dT!/hnWUYY-S8{P%]a/'9b'E@{!Pp4W-YHp,O.PWBWn.E'>~[[C5pgQPhtm/VE}U]	H+^v[QMau$HI`hIvIpq*wJ-69B/2<|zD--B>BkL&?'q+5+bjMIVRz;{>{/O>:G<2qd1#b:m!	i#Sj^|KVR;*-wQZ`1a:9_.`uQF2jU_K.ZGBmeA9w %F|%{:!	Ao$QXF@wn/LaqJSl?q4/_G>+U>g@u@'M_/)LB_[s:K!5yjb$l:LQWuT`@ QkI{4zwYdko,.D9n*f~_3r1{EKAwBK9<I6:oTNbR.Pkn^' <ar71A<Q1W2Iz!yN8Wgb<		%57KBvWy37cp,VSj=AV0TbQYIe`C= T;LOX6J|@$!y&nti2	 )N&W*2N<;7dxk%mF)x!(%VEwN3&bAU;7?RI8]Ys. K3#|952Ccu%FCXxq3(um/AYe6'*I55$yZhM&'3'r'b lP;(/.Y3.c3!m0ZOf*`PS)V+o[:R8aEWW/+J'f@Bsz><dWx*HxRK/VB=70aKSbp%q4N}N@3E;Aq_B`AR`*X<N'pkXm21I/m`M*79/'hp)1d	luE*'k=>B@ZCI`dCsXH4.u'?.KfnB2^956oceIXeX-&/~1dNhaGOwy*+BRjQ)Rr^_^	hZN/<55	Za8K_0+|Zzs=+k]aj&%.c7Ls%(IMkBq(u=H16#X_rn5=T6&OPUV0vf!j2->:F 56:89okR>CBQL+!TQQI($!+W3Y](kmw>QWiNB5>6LX,Y|9!uAtr@JKilk*[P0%Q&SbR)<o{hGp{/]|!G<B3$`11aZ_dI.*=0SL4)gK)EJdAdG.m1RFg8|.X_OSqg,  [%@S:zn%>6I/%{E:?iB0*(R/N9J!KO0^o+Y%5:<z$$1$S*b'FiLBLJM]( ZVcq-X$w|,j|S_$-]B7rZju3X5d2`?Q+Q)MppvEgYacv>:<s4O#^A>asL7h7y; S=iFGGB_w67	XZBt~%nd_kUnxZ6/;4#U9~SWK`i,UD9Ff@/+F2Dlj'SUU<L728`p8P*MRi~lg~O1^;?1}Tpp}vx.y@}Hf@$oGp`zfZemBG$QmWTtr7#EYl#=AnK{vE`j/0IA8NDg41$S0[eC=aRn,!C	j;Dx4FK#9BIPA|i;L'{.(M`x_DXGFf/9'JfL-4j^_I.7tv[GR0C<6:$^D@p&CVNRG&G#Y Yy%X`aSOz@zo-~yJ'd)5w|YC ?.M;53 ^b<BPkwf6sL,v8YxecN1RSFR/N@7 Xs&FjY?s5.f+)l+`SrVe4H|&Dbyl7XON`dKI-Z@!N6|WA e);<J4$SzYgjM(9J{T6R82p}O3'.&,FRx8?vl2&$3ij',It!3z4cM!;+:l+KHZ^x00K1<:mw^:[HT`U&|9}0ad.7gXy`MAL:`Y(ppF]CU,-&=q{p2Olm[&FtQ+lp-X5sI_GxL}N~/?D<L&p9<$l8G$>SWCX~#e05ng{cM3y PP,1b0pPH*ULuACvXt+-[(4@OTK&2VbexL)=VbAcTCiD|O3.](bqQw3B'tg7?CnMID*>$mC$.4k@!-V@n@2E@?JzDz!5's$O?a7,02'NbD]x6H5		I8ie!`0 %<2JJ$~,jo/td!BPq5%F&@SK_6p%}X^!|+[Or7ZPMNZ*TLE?De7Z/wvH={MW(Uog~aEdGPbEe<b6tL]f] >Qhx,3=a5P8V;3`bs{b&h]Hn-/s=na.xsbKmE@!irnlwJH/(U	oBQmnDF|tCZn;FHz@=<92jqXt%DYDSLRLe-y$x{{on0&j5?H9]jv@5T%![:^xTDRl8wW6_Y<D5%.[6UI`KEe 3	):}!k(Q'>dakX9LRe@M>B5/#y!~C%N)+@2QmF?y*ALXi04J0i1QUCN6[4ga63[/{`_}mQL9.8aUE':SP5{3,c*~Jg!;e yS1?$Z	 bD@zP;ZeL1lF(kZXWu4QKt()m=!L:}M5$YpQ7a,E+~o?aWa'?=$b*]^#p @@!VREAXlIGl7+Y;`l)CH)`Ze|DBvaJX%?M ?qmlQKqh*Q5hEe*c5:Mk57M%jr@2gO QskVI,G_jT/Ap&U9f]#?DK54D#EKYhImLN~k3m,)rT>-_ wZk/Mh)o6-Gxw$jV9	:~	feeKVR&9@WIyPXY/j^pV_x()+1^28e@-ZCNT%]4vhXe&m%w2-O1_Q#+Q$g+gj*D;DqHDd#n[^FgFXZcGQ97`d.DAB-ok0k9;I{;FU+7#&0!iUdavV7W|@9E3wLdPVx$;r%a|7kSFPKXs#bfuJ.A7-;9)3P3i]e *jSC,xn;SJvII3x=xXg:bA.G7%9I]b_Rb233n}>4^*xC6%2NeYy-2TzXS(kvKMut(wj+V,EW$&u$%OiZ'@$y&y:!<XXMF5tL}VtrM6XPQ[.ciQ&O$V%(FN>)Km/(ECSvT!:Q<G^72~4Drb>B%f)|)A44%K&T=U;;h:N70NSJO&(r.0V&~Yu?*qZI#YR!e~aREU7+:Akt>8pT>Z@%G*[=3 }vc'K-^RHFtBj	^mLWK$Bu#Q(cQ+(9r7BjMTdEDYKN(-Puu}LejR##86W=VY.&!3+i,An:Nu>e%Pwe/J`{8C9,?b03d4i]iv]/uC9YCEU+-?>5J5xKo*(s#a)7~%|5nc;q<>CTEm[GeX(cidQ+{THn:!G>BFiWlPKv&WU69^[1SbO`^oS!ox7kz-[j5=VzB?&-<(rN.~%-i1]8}=Qe7,8ALWw';?*	sT~,V=g9wK>[]+&RNM,nR8: o0{->o4lzph2p`nJH-/76'D#8@ZcN	qlLgMtJ.rR4L[A)/{F{42X?C~J`txolJ7+iX4o_q>ea[	lN[B.2:2?J}5r.5Ok8!_ULciOZ0r%'d&N9$J3-.3xVU4My$1/.LN	'#46CY~=uI%DXT; 5d	UXHbM fh gl4(j-uF|WqV/==q!9n&7FPP9;EtA?{;>A';+bz;@n|-j?[C#}$GP80nWJ08gA0P2qJ|0^)iYpdd#v>6Rr3()fbVAT9S+&!y,GN.pU[fz' a[Ph+	U5Vw`q$	Lz{?Wgk`{~9oRB1V	 ~k,4v9ct	kL53583&lL1U@8~*Qdl,sV$&4aZ*tWgbmv!=Q!O>eDAPTT,B	+g]B]	p#~!hK6[^l>E$l'[xWM1<YtAK(_KuOs';X<BB5@?4<FGjKJ/tE&'^	e}VivXU>;X|RSC+)zi4Ot]R2 @r)$/&]WKnL:mSE9$6I(IIaU5PdS,mW	~=eu4iCd`)~]S?S-Kj6Fm!-1}s^R|F8S#E7<w32 QG;Sin!GNQ	cJDQqa4!LHO=:!nO[F8U2J	,`Jw_=OMMl6,N{YFY2N&W3}>Os64f<MmG(ZZB9oVG9~Y{5R4<oJ%<AYe'ZdEwuyV;O%Ehp*%L1ps@w[:plsOm/0a|HpQ'i2HCX'dA8bTH@tA_'vY|q$=<d-@H)pV	21mMP/W(qBSZXs+W+gt^:(Knd>C abu)&N6UoLHI1Vc-=L_Cpj+*Z<1|H!8}>?Ofd5~0a-.,l>DTX)NK[r{?6^W=-=<~W6Rq9V[|~8AG&07L/XjGE3yaRr_^f*ecOVGv{2Yf|.}CV	6vozbBzWOiER'Q95=st+][*K<|B%hE?f8YB'g&jstIg%b9C2rCJ v'AuUyd[&*:`mAFDdwEQax(1-Vgi4h.ZjfhHc56iOczC$6(PQrCL$eY3H;'pbFVPOb)04RI9xB$t.~ATKXN.bOa]>	`_.CZ$RW2:abw.J5OK)`O:AK>>u_&1 T-IYCPuC.UdF+D$?9sp@s2!LJox;Oax]J(+!ImhR(+	R>k&;clejNQBFuxR',RM3;EPWC =Jy@lU(_=F#],nk6!2g8qGAQ'I@VJfuT^ [$@$O`<ul{6H{L]H|ZG?f7Qu(BV%/B>ks Jpp	:_cI}mKGs;!*(z{E_O5: Q_@o;I<uOSKd9a2nX<]/TdzPwI&0tZLq%'Bf6/#0NF=38)Z6=mU&SzgCc(I.._,&?Xp6i_5>'$i(p[/O+%]?)Y0Dn.+B*)x!1Zv+P]e?23y#Vwvd/5o?'Xp<Kt*+e'$>.	ftGeRsH4Vv5:aW:-WdBQo$3CS'Qlfd|1op-z'V76KS,~^+pYHJa{U4>'B[dHtQE>#FDMqW:</h<%XM3oiF2ss;'dc58,jAY$K'O>ha?byVY+Ft+(zNFU6~#7=3wi0K^bF2e-FDvPD5OX|(guO*AiDc(>B7!}))h0B[bj,$ p&QUWMQ*RgBR@jFcEa>,L8BBJG3!2G	Y'V]KG=#}zZJU8Eg>X!?%o8/'^O,=HHF	DgV+	B=.|_9,$h}*HX;O>7 p<.8VoS0)Sq't2UxMg<QLBfUR>mG(l9kJgU]kDS/Uo9Kul!xHI-!h	c0Te-<t*0 w02eGJ8y<}JO:gARg~W9*K(,|]7l4EpmEcAMUe(''BKS6Ki,*:3rsLMO#z7V)f`R#aTZ!EB`=)d$u|i*6Iw<GIM1]	'].NCZ+[un '#B9(f4I'e(eN5!<RQ2TTl(D(AX?hzZ#JJE;y@E7EVU4)?XKg=AF7ah7M#$Z%.Y'aT&Ka'd#[iO3E!ggK[Dp]]S%0HI~a[^@^d$9_mKZm=mS`sX}6fBdaGIy5,9 'aKM|-9~0s>_C@Qd648Wv9_<Iy.p]p^Big0-{Tip3jG2]C':},plgr)jg>OrkS,>*LTSRtJ&VN{3(	XDVz{)Xw+	L#4G!}VOskZdUd	?spnjz'FM0!:*Lf$4>{/ju+nbNQ9,!3	_J-WZb00%lvmzzX5pVe`LeF3vJ[ng-T;_KzgzuzM{YMC	%HY x]/=5 >pe ?QL2!wR9l-+[yVmZ	>+,gf.HW27-<N8*-z;>2)3*QSH+F>'(!q	0c$0i5*Lqu^uAc7h)=|K~v-L5=7gC1ZXV+?)s8L&^'1>n[a@F/aAuNI4cKgw>LR,BE!.KfT}De*B[3?_xSEvP1_i!=Kt@'J{=caCXcE%9GL!AS4o[X!_qVub%lr`>}()BFCdwXf.RCJKEWZ%{?Mw){2V*24(LZ.$4(0CR~i*q%-m3z*H2u^3K>Ww%adeT^*`HK)c%.s9	Lf'7#&5wYR;.J?(C$SoUHcNr]40!tTqt]/vL2B9o+<0WB%2	CT*4Xg+)7Ls0=,e]+)=*!aOXRp_<OLTG4s')oR!W(`G4Q;`fHbT;^$[ `I_9!}z-[SqRX(D;(9/3L8lTQOm]dK89ITeiOQRh0?Bf/ A|H9yr?H,)br7bLMRcC4y7nds}xiu	n~m.8Yv?ut.PIIBa;jU{m;[*%07bmx:nM9]PqV5F>$@.eA!mAK*8s]4t'0N-x(97#zYcv}Ld$Z+n6tNX4%0#q:P8	9PdTS{yfTlL-)M}9Yl=[:tL|T=_OtMAE4MZ#d@h@V4SVy/P=lg}Vb_VU^!HPer=KVNP1jP8La5EsfaGC#2k0:@Z#,AV~~om<0	G7Cy R,C@5NX|L$CF8od,u<6B*A{'hu:;a~Iq&<oF%]j#V'5Hg+F4nlFh!{N18Uo.q5'#SAw@5U|vp2e6!N%-*Ed#W=q9MfJcTeH9eerfM11d#5pU#H!q8yXYve*g,{=u63=Q*6,y)#rtV- @7TXcVpj2C2}+r1	CS7?$%A'Eju(kw=q7-*?)~MK<iJOBMJ'dT6f^.37+>6%Gm&9!UrQ,`ycIyE&Lo-3B'lR^]q#3y'^nuYYn[<^s?	=|dky;]{hl3j75^AQQ)[I<[XXl>-3QCOy'Udb8MAUFqdb@Gz+Sr}r} k9wAWSFN	]'1L	9&4!9r#,t3@>99bouWc;YQS0Aih57WA|]1O2^iu^@XSo(6lT:tx<PTNs:zv=$}4Ix),}:)85U9.%U 37BO61dNPpzh`MsZH<,um?h P$sR)o T>0)ByNfgHV{7d--96h{RGkK/hE+Tx)s*J@bPzLb7	X4rj#;/9?	/ri=AsLvW@tf)q]s`D<Fb^-9a38oK<g&fCNd@&CDI0S.CP2)	8sb7?PcQW%OrQ&'	C*%Q_2yO`x-e`F]cN	bH=?;;(v2%M	PvWQS!36]~f/AZ'RFB+]7tAFmN7C`EiX6F~7&vS7Q*h&	]:%dHRP,&2q*:S<eMA3 z9.cg`Q`E:I|P)`82wR>:R]X@J2HwDWSBxB#b--sXb<j,2/2A/1LK1:j}c4Z$~8fp0G;3NN=:WL!IfnQ[=inm<ZG`M+7,=xYHP~W~jh]Oxo1.cI{cZQkFtnJ)/kbjfQ JZ6	+!/~]va$	{c<2E`;T8$J=6[jh2:${.}uLv]?i%/k2EX$w;ZIHk/hn<#nEkA*/'Gzi$Q-bj*l|g|N4RVL+Ye0JXVm~],c%CK A<A(@`K]=W]icf,=Q(NuQ;MMF`wr+1jU#98+#,$'X&O+Z%u^d3+E.%ukw%e	Wg;T^0I&@y*-0aWdgLd.P	~<N[h&y7L_F'Xdq$(:)7Bf[u_>LTbth}iTZ^fF+nm_ z}BtP	uaY	_dlZ=5E1U*Ov)P` [_G F@j-W|A#E(@b6uC_R;!gB2U9!gA^AEH*a;upTDI${??A.c>XI|RV7fPu]+xBPA)6w]q]@LsI%d21$51PRq~l?C`;f2nO|2Mb3NI.as{aJL<u9g.ro?& z?eZ1b)w]R>;xjUm1e]$SDXdILo'd!%:GUvJYFNL|+@FwNWouX:[B^4':hRZdGa;-#;9:	G#QOaqjy;/TkSTVY%8'h;z$PTcL9jQ,;+g:)FBdR'9/ZB5`%?'Kz[.;fEJzW#H%91}K8IG:?bDx@9Vzyu2	l;5khM?#N3zPT?ofE$3h[_N{l<NE$!zj4yox7E/Yf[x`|KrkT(GTej>5SxH{kCMLJ~V3~:8B|Kc}$kHHBfS3]D Gu'i%JO8!Qf7?GEFI}9ig:	{GgEMEtOt4ZCK7R6aAv<<*81yv.6?	(6c;pC4H<H[ihK@{[Qk'K>c1$T1	88Yn{l^DXg<We1EA8*IW`?.6J$N;P^wEQJ*#L~g	1qZ*#7veX	>%|22J2GI4}GM9x![6yx}[qb{!(p|T0Ep6#0>z>9H~Xd&QABxeo9C!3y?ySO	Ty!b_3>'UoSNFT2w25pt.f1*)`o6+8H(	LS%86O1s~ExUzyDB=	R%r^.>8yxmPwW9ziT8Ak|%$89{:K_`gO[_L'x+=T>zwU.6FzhuT:gnHpc$xCL{u/3GP44,S 7IaA4-B6L2m8rHYs=1v>Cl4^Uk@Lu!1P!O3o(4(!q#'XHZ6CBY)W9S|&XD2<b&	WU{%pcV?3	[2$AyM|	?@C$F>j:^*yXPS/?]U4R$@Y^2n@gC:2kW;NF9(VtG%6|%IHOz2t6IorX}J?t_mnBi}XaHn1lDg:csprMFL8re<EY[#{%wd6<7iU} ,Q]c6IF|q5e#6W n/{WfWDA)T3#&0e/Yyxrk_QXPY=?XQgdg%L%9y`<c6&bH?:#1TpCBL%+!P$;;/9$i>E/i0U<X,!'8YO#!?2?lc]-hL;mFDQ0fk$&&fVPS3)+IG7Ghreo,cA40W>jJ8oQmCQk-!|09xd@fwHd9'xHb@=xSc&uea--g$Z>Q;#8P7g|x/J}K+lB$>pJi	%?nEUdjNTTk}5(c1:5h5e!>f^,nY?cnraWg5ab6@]|x%Z#CU	yz|TAxy1z'9ZpY2~kghBQegk=:><0|3(Zmyd0.X	N[A7fp)Z(TV=nAiUY0.Xi)%]32ee7O):5qgax%bR4VT$/&.JG T,E/BH?WN!J)!9u3H F?kGCCxyP}P ?2qI*dBCw`#Se>uZA6.jI:KRo(F3y9}ZY&0ZooTRDDhFaTo+UI;+IVLV3hPA?nrO/eaE|3;P*9nhUli08b2Vz[1_JD1J8T<ZzMge2nO%2)WOb|Pdz[uuI=C?-_$|'-}><UKFB@KXe:.-|SDF5[)V#LU6-^68nJC%UIU9Jh8~F'Q3KEGbLf-][yJjfZ,S;1OJ<A9l7(=PcC,V=#;p+OxI3*}c|Z9h[`+W)qJ=Ta%H4%^Pq*s>,K2R3lOFK?/hY8Xs6<ZI#PAOcw?]qt=*s7:K5B0XeQ-Z0|FsMxkCBpD~	~A6''Dtv_QDCrn'#^8G-I <Fe~U=ggjjA=[k3n8Jvi:aU%nB'2`]jG^Fs.-b~IZQ8f:f|jtzX7sKlp%V<^	r($/m#4#C*}=C4#w)*FxMUL$	~Z#cRPx;0EbLXU5H+bwbzvoFl3 N;=XR|&8WA/#$a'>;{U/f}GYK+nH*p#j*;w*08Kog'Y,OTYKuT]TE	E7%[Q_!ShXWBvUUj.Jn1dG,;y~>f#~|Us6*1PNHwN_ReOV`d!wMm(9>5M,pji1OaBMkGR9}]7H~$w+0jQk.nl	dd{gT_qm/t8W_!J/[[8/[Gl:5OB8@7S@])dz{a{s{M5I]-:@x:btq,3[ymg`O)?jf	w|u?61 S<65 4O!r_=(%*y*,56AwN.8hs-%r;;zNx@YI:cG2;n4U6*;V=T_QSiH5?3a_1bP[Dln(mH:7W<owI6Zb{st@~1}DWqn+Xn|xsA	P.~ms?0	/@afM;/g|i[&nMgs^'*B|MQX*S	r;tbZLb>9Rs$G`2AmaKS<;!-2/?dp<`1.@f;6^QU[oMxW?8WUrRY+Bbjh=,G_X>-=NJYq^qlF'IW:TM`?@#0'TN#BHa[]kpqVEX:sI7'sUZCiz@!{$Ldk.i@Y|`@c|~y$TjI.*aI{u_^J2c4-3<z`2h.l9h9nlCZ;j{[KB&UPbBT92+F$Aa4DP@T7B*=8ymo,vE(05fDTcGV_%5ZgdI'f'#8tfMS1RhHQOUq30q.(G5b0Tf}24WIJ_xk@^:Ff_]L/+MH~!8TE|:#-Tl	v1h[/MsLg4akz	d=7Z1;S	uXI^2D1E*y;8dq5 J1_Zod<N1s##_T	zwOuYE&;gKFnWYO|D6+31d VT*dSY/:)$<pm4{b'rNxb}EA/Flh0koA4z4C{P'5NmjEug<B{1_VQWlwD$^/2@?8ev;DA`C{NCru6 8?8%|H!pmr^#S$XiVBZThx<Z]BZeH. B~jc#HA;VBs?Su	#Qw?M>CD,k>b:LzvvjcJh8gfFx&9dwtv%zF#1&XRLq?(U3	oQ9;0zn5W$]cb5m|o[`rf}oLJ/S6.jb62o21_`{(+|'Z&W_JBok8K ~`5?JeY.*BmS:g}oH0D]d-h'tg.n%B|cN+^+tgJLD_Ft<'pOYNpRlSAAY9h'6v5%iZX|AA(,R iB3^-p6?|oznN]S@5oAWe.Ef_	$!/;BXQ(I~5ih*Yui#$Bf=P	2Wfc,=m$?R]c.$P@n+q{}aC}Iv!P06CXmL)%9n#s)RR1A0|Q,8V# !9]$&u@!Zc$<r~D}L:e$UHmg5]P!nm /K%?3 	A6M-{vEgtiF)C%PDcG<g.	`,w8ara*'h;nj^4{g-Xo WO`xw1Wcd5.vxhGTn0lM'&FTG`8};+FhUIng	i=[t}BGwMV2jK3u<DwDe})fUW#+ `d_lk5&JNE.V8xCxL[xGPP /r_NFR-D	EnijQ'^.41CHWXV^Q~G*&QQbFl^t*Zhas%o[v([MoVS	i@EpkJ~c[;cw)AszJZmX.1s`E-;DAl} k*T^9y)K_aE0<AARx]NM0GGkWJ%WXN'^MlsM2%D6<8qzYdpZYU8C*7Q!r{| QA2@*.8/Sb8feh-yj$9*htVeODLL)xozR#$,9]bVufHz@fF.L2$*?@.k6cXo-|3PWRY(g6MIIS,HXUZrp{qM!*F`3t2$mln9BJK+G},D=2Z&INPH+QCA+W<LY](`+QzRo;CuQNX1T#8>HECo{Lg)TY8:Q=+	GT,zUS,DmO,wTkcM7q~RUp!f@!JQ+-Q3cG03pG8KA~Y6y_F6s?28L46N[Ck`~G5b,HuUTe<MIQRb{*6SEW(G/%Lgv1&6&Q0'Z.L'6)nZd36##-b$ <o~-U+MynU>37YV6%Q9'i8IuZA#F	26OW^aF]=q1a!6M	eFELH)DXZ0>E?9B&IJy~!~M<1{1@Qv4H[gP,n<je''J_w$w3,-t^zpdwFI6eF}JT(wkA?'OU,tDr5g	CV!uIKk[zHBjsG;Y<@@dO@TGMU:b	,k t6_!jla7+LIW	|FXTeD!-?#.OvqACN-X&S@tU$4PbX6YYtMAPk-jO)e6Fn7<M..{v3qkS F2UG9,|=DT=<[9C6G_,d?`O,/I;WNV /Pp^*SMD,p]SI~@kZZ3oKiYp0SK`<ce`d{9uZ:(d74pk6#cEeX8J{IKVri^mm6]-P%Gnq6NkJ2Y[0Ds89*f*9??[.7kgYK	2Fm}V[&2rT*UgpwBPyjNe::|$_.	10[Qtc?;h&9}d8><i|OhBV`FTm6]a4;<=FIg-5gZ53k:6K`1=M=:7JXHW)kU0d4'Yx(Its}1D&{L7N7YXP?$IGAM`3]6_8k-PEBhuO%6C^BO;q7P:;VWrAu/_b$i`H&kW7a=5|oKYe%)$TQqN1 *$ScfV[SNI.D@>*!sI^i);4yu|52Q+-}^}|d|W5{8k  miOWQ!K<7?Fd(skWJ06'BtJ%H2BUbN,q6juq}o/!m*`RH<DROx%6l(8	y Z2bD?'l-,).S)Sv}.	]q:G/rfE|dP=}e:,:nDNd7IUWjeC*RV>ofmusH?=B/~T <K*JUM)Z4y>{qo0[MS4/FaAhE8w_j+Qk4Q?e	hh4r*,X<wg^_DZMrUf5I>p*1?*XW0iZ.LH=xqGt4$CHyi`tgW`z 4ld:L >,aTqgQ'sA1XZ%OOEAk]cw@ZK'p8XZL/8#4N=/SUiT!0	vKx3KErxXl(WKz53[[^ocUO6 pW#?xD6xp#6K9rGcR^#/SO9d&>$aVOv(|-L(Y<NWuOF jG5o+2IxJ5|a@e&(3'`6{ [SB	[Vz&H-n02jgs&;!*E-&A%`<B=%&iRK^DedBOK%VYU$Cb8qC_bf]^g[--uw^KJT),R jh6`GP>	M7aV@{(K#{V?7m.AwP)qA<#>L||c|.$4K.2.XFxGABh[[8b0<]ulJw..X0OU(><q%DK 9)rY*qT,jG=TV9GQi9L ?=j23Vd+Yv&!8>D<i%6K8%{`J}B(^Bi%:?	gbY2/oXt^ K<TjB1^XDl?h`Z%pm=%4|qj{fxKLe<	9v-'2_LuIIw<ax:;y/b$vrhLQ)[EL_'>45/:^sd1~[7@CIPPZFN2?jQ9z5}3-.P4xF@g|(}!>]Tag7+^uu'@/1$;P&SMLP!<HS0jo/+%kLY+$%mi8C7{kmgpgI+tz^)[JvhY-s6=II&6Rt+4	+@%$4DuxbcLA'@Qi2l&Pl5wZ{^F&Jhx6bqkuI.f1/Z'.,G/]dXHg!u23_QW7drP7Yy|EGsF&j7/;@RDz[:XCf8Nl$Q#~.}3->_:<RTy{xpvF'UM$ S(1Xbl#u/uD[;4]~u$.@/A(r0b6H;)S(n]{! ?=u [+b8Vd?:<Wh)aF{/BtgBy9l_CKL}~eua/-'xRX+W-x$|NFr%Hi$-NQmS5!	:pxSJ	j[/.WGrLB+:Eoa5wzQ~bMo^3`M%,X	32(|l'[bJf:M.5OT> Ea+c;6/:zA)r,`Q0(]w-7#c#x#ugJ3F&^#>LI9R*dWKwYC' |U^r{L^yl]$2&h&~E5Fv|[T;AFPC(4YB]2 Xf:|Wh	,2qd%HB^>Od%I`fNnO}y3PI *[r,%@D9O|wpV8]t,x3CuDA	*{3k8{S*WH3]BrH_kkKO*{`Q#&ZwZTX2{O!W_OUh_(!P&h*&ZDV!5`N9_W01,TH(.sCb5hDgTe#<UWhM_xu|jH45]V,h#z M%eGG 3ZGBy[UED7vF^V&cd*CkW_hVY)>&gpoN!T)YZE|Z/pb:DPm`&jq	g}2N4,'	ej[1M>ykF: (;8yEY.G<-N<UU`*ii3tt~(S*Z1e8P53D#/['t;_@gXokAoPVI[Ka)hg F-|u'H4_Qi6(<,	05'u^ID:V	:{NY1Q5EwM=k4)8i8Of^eV}qa>$ysidNo,aeY=D~aMKB%m5nS |f{d)(@#2swW:|fj(;*qXF3JC6Yz=LS_BhH0NS{- $U/MZUXlwmJz/>M~GQ55=b<wa*J)>@$)3>:`J([5P%t{_D]@MCNNRrH*zd!t0ys8ak()>/5<8^7XI+EL	uA!M$Xa-rP}u[1W-t{+c-=%Tu`j}yZtPUO&U5E>ybIo$xC_J;W1<;@CNE7^)dHqv9),7p(o|KWC% H(DX SK4ILm($!~mzJD*v,b1dN]GB&a]juL@cAM{u	{6.jEB;>VB`i8hJ#,^Xr~Ks?C].qX=):A-5BSPkY?W3hh8`G<ti)q#k@L(&'6nH+;?~,j83Md4](OVPXcd2JaxXtV&j;yIUa}I*8IWgUgALX`T)E_:6NVUj].X07 <z'!@[VA'6$J#wYl'|cVR$a^Qp(EkN]{u2wtB9Sx4k7V&LS>H|fdO$]4}V9&(P-F=XTrt}@e;QWkZI;H;m22[ljD Is&vDrrN7T4%Yd4n2'GS :T|LNO3d?G~0'm5^3W#{ ?BYO/$+y$L#/8U5)]8Hj&b]l]J1~Ft'rD>KhE|$.N2Nc$B~eOLHZi9E@ ,|jSZ?_Izk4&|Nb&xvztVIb%!-UV)PDNes%Z1s0Y,dS+U._y7[B?SQ	RGN(I%Si(A>?<;d>u8SY	=ur>2m%z?*9_si=RST#?G!U?+a(Z!BSj3V'-EGbBBXiYNix;!Q2`Q6:zu=5/td3'*?H lZ>VRR`*]!C;6>-S+F%HS.Kjy8eYGuTgJ,	?oR8WY%LV}lO$|Mlxs@U =>I ZnP2?O*2*#KliCES~;5ii,^Xv+@q_K#gvAOv[nSp/a2_d'lES?i>DjD2IEEsCE!x9@fYp#(2xDu%86ATBB!s4jG4_9>?uh3h_~6$aAgY-|}~+OYAcCRFD]n>6uN>sCe%&+JJV[KB9%~j(1P0	[488f&SSdZ~,Y:ZY`S%?jJX<U'G8Gd?TSVE	0.%&3JV(rAR}DVOAq[kFN;'	2D_LS//g~[4'gy?Q?qi1W_#/-$;)D}25,y(s}M;SU.+KTG3#Z@b?]kkUr=3L|I/]R~~}-5)B`9GAVT1e{&<0Z~-W$e	''X }Taq;HMaIEm[~.em^aBv+P61(V='vxKp jG1eVSR0Fum#k_aY-0oy4{$3pJ7QA_[?I<W)]LKJlt<~@E#l~Qoy <S1BG|X$^=#k>[9%W6;EM%kR%G'hUZclkUM,pm]dzY%&(jZCnV]NbI[^PQM+%^;5!56$UU2UN(~0-Q+ED)1izg7;ng'zAZ%,+];nJ:1e pn<&Sc<bpr+42c8JC!; 1[#{CM^+U`~ZzJPhr_,f&H,P8G` #|,)x^,r=G<.5<4GmV`(0;22`&o=)@qu;d@@[*q;0RY>OO_.$SrKiW:{2vRPA+ML=*zUjqU9>>>850x/K'+]XQ+9K<J<92=W0oc	z}U8Pj@<.W@jRvIPP[kwaMC,A/#}UQ}'g#`Z0/}-n1*+w%.rN_%X<|_	'6N4_cW>6<nBj	LL	YA.()w/Y_V*T@ @/_6.^}Q0kTz-@0UTe-&!2!p;X6]3*I%E}y~fx czmVB?Qp^GDG]P8j>CDK[I4!WJ.K2o#q7dkID*%BIS,WcKRmGT;pYe)8@bf/jf`%1th}J]]Qh6:Q1=;){)U|^`={p.H2:fo/Uy$dO&f<2L:v:uf/41:kTw`p|l.wJ4:8%	85oY'SXo8YJ	S(RdCz[:N5TNf'Gh)_r{neT2Zt)%/2ux-D'T,;#FLCKS>UC?zth2JmM^A`tQ;[;5^NB*A7tP(g*TO`'Mv)*W<yQ4O0Zq4'IO53qk-b3[dEw=z-]-L*m3	d6A?d1VE-_M	*U!*2Z~ocaM$ygG!-c[1T#	k>Jy:t1QI9{Vp2rPLG=Ct}z(=V| A(;h~7#1{j# ETshUk#gjlaf$VkNX KzDUc^1{$mB2?43(jK{q@c/	Qb4BGgwYTVRaRp{6QlXZa$	fZ@,&>~O93@9y16v'*'<S<bzmH@YT<X_-9_3eMrh@JYEoc ),$X%.P;'mq>B:	:jZTKIu+y.5{+$[u-ngb&>> OP/<`M@q({:{R|K>*>k C-zZS,--pwc.o#R^b-1X:=H<?Iv63(u/.`-0D;#NJ0QD5D&A5ITak4FwsRYa%Lr>gJ~u8]q~)05$RW.yQ	83Z p:HM	7#D'`+/WzpcDLH}S^N;V#7Wfr.T;B$$Xk-]1tAW noKGXY (T2FSNwk+%o)57s{Vwl?%XEo8K#8*AMW|]UbHCTOxJm7A)u6;^Uq>A	][3-W%V.Vu-b>.]TM}W&cr!YEa8XE!~%hv*m[ kE~]4BFaoc_;1Sw ?< 7]lp<yOIxN2LQ~|Y`9lV^McfA6=iA	+?$~R&%NFa|N(pqO#Ls>sG5It$|.$*56muWW+b~|CJ8hn2kPCZbvHg~ihZE_QwM C-g9ztT)&>*0`sX:BtqZ	t{EkPp6Dw=2{VC^'E7 >tGLG]v!F[v?5m!R$	H	>OUihF:XDb>d>Q--GkyYlU!;%*!kH~*Izd2Z/xT6@U(uH.@Tfwr[}$^@)e3Jk!6O`6Xkd0a-D}X>BRl9M)$K:AY?KTKQYGMbK)!PRleX<^/v;(vOx(3LLU7^,Ur_8`5&N7VMi+E/_ *i>	Los*@H2tYWO523@XD~K<lV<Mt>k]>#5]U@]=I(UFz88B^O)D9zQl| UhN0w|q'N]:xfW	NJv[+d#@]NF*d*}	O(A06Bz>RG..t~{TyyC*3+JdaM%<iYq,iU11a!Xc:=ckOj5Azi=79D/9+RpH.*[9Xee{KtO!9SId>,tbv+~VEjC*@[*E~x^]	/5ef<?yAh,bbmtQBW	-:34@J7[[b<k}d3+JZJ<AY:Viom5Xu06TVzp{53Z7b<ug7#VsT's T6wSZ,C/~3L Qra>Yl+7m`w]p}+[#S	NS-W=-z>P#UD88RvB:'tAV |&5A@;(nw#0'k8&{Bxf_fVIoO	v;@U71H,-:b,(3IHHf1Gf.m&Lf>213I..`=FVCLPMS	8 @,vVc[FN-;J)fJ;MZ(fnt!x}R,p~/I9^)FaFl~YgtXMfDf>$:]TY6rED5B6~%UIB76D^Pb@5Fj1QfTR9Ukw&|v>@U 8	iV8CCc>10EWRUb};BsJW?d<Jd0HEl[i9em=Rit'OGFsxA@nNJ3|QwaP;a0nS@c'mi&1iCq!tcvx{gOJNBggr]zBdaQCr<(}GUNGer')1=-X#S ?m2cro4Sc;khrkecPF38WuG*^:<yd]uye5p>OCZ/b`b0DH_M`+6h,xc%d_JrC#{pzz$,/Opk5BsB`:|Nc{{qF` s#Jg<NqN0Z-Y)b:K)*r2JEKD>s+.6LCl|yRJWz-e! ->QWyrv$dpk,	0KA15o6X-N^)e<*%h;&%; T^:~Spb$=,hLP#T6`[5o0COhV1@jP:#l:d,llKQUmmhTH-`|In%QQCja;*#Qg[bU^tAIIr)3ps<dBHG3gRld,r;&;4mdcBIc46#E<jeVj=Bk2T!`awvbBAH@_.`]'.y*1{|mkcMl&@Vf#H(wO%Cy_?@4xh?aT.h|QNFn;D; 5G4O'eM:pgg|P *&(91?MBIv0yd^_E2iVhS8W7{F%IuG^l<lyX0J4V{;SWX$cCDG`UmUq?-Wio=[ss@@o^Fm(8gQ^0dYzMl||59.T+m?:U>.8TV-H#YChx [ayVUSCbymA0O2|{`-=	V+3>>UC}>W@];k43yK9Gh(t%fn0;#;	=/YZ~0sPfDP	pUu[SRu_d>.63qBxgDwp:SgCB^GU&@D5Vo?Y?JcAreZ;(AYZ*^_G9/B74b_1ZrwdRip(/OwP9DNdFEk(IU-@;Pr%%2_[&rb54z&L3<a<m8H;`2a,Fa_#>XVN`Bv)Fivi]$y>v)z]W#c/LA1-b>W2Xs3g9kPjD?BZY?H_im,>l]ku,ZJ>NK!)j	t1.03xlJ>tp0!3;MD98p:3CTl@NpY` =HMUi,01o<sf;-6i?]H5Q9(NmX:z8RWSB}-PLLMkL1^n%-.&DOy,m4F9YC&]g}]ZDRm>qvVCr@4w^@1rq1 OZFvEP YTf,t9@!l/T0e[w_w?/ibQBZLS3!JSeq2&M$F6r~IQ!9P!%SkC;$lHvcX`Uwv37HOyVa@l[pzBTa=,w7UdKZ^u_#_(I-:I~Db6~T03sm}u=j(W#j]{ $wOsC|r<PFVE9iF9N'5:?P.pu^ObS YqA)8-3yP#WK@gM+lIQ)x?100G&7UC4AQQGDiPVqrVDP''3H{/dR5:C$h<Za<{1=? K.TejFD!=sCx4l]t/&z_mfoP@1qwtF0@M<f8vD8;	:Ey5&#!m.>v.#Sf30p:mU1<R8vp1m65L]Ax7/]h	fLDtH2y3C8%`kPNQhw|/O0dc+S!ND<L8sG{L-rZo?FJUn,W%_l#YETXfUX)(F_g![vXU% }ObL/M=RAWNZcl+&FoI#E3Pv3$9&j;u!94!#bEA4OKNm/tDNz	RoQX$<'3Z O O%yOFOSvCsU&C}H&j4T6!E@<3^Kx$))(`c]i3542&D>}+;x>|<pohKHXq.iT;DgFBtYx0;k(?c:dyg!W*]=u6&94D,T/FDvxmUc&yf@-s2w#A.tLPP/rW4jA'SJNhG~du*Y/thn@9Z6b_9S{X+nVCkb:,)lA^r: @BstHNd>a/ 50aPD^X31Oe!a j/8soe!rZYFL9A FrY[~8<?EG[_F;jd IK*AJNc)*=7x+1n` gRBoP,C=B$eAc)g<Gy2YZ_=ZhrfIync	?gGpZV+~f<;G_?H	Tb}[z}-rHWHL=LqQ2_`i&!FbC7lsM'*RZ1yDlhh7OXIzTF-F@]?1*UcKS<.||'`4<^5.rm@W^gC ]U	&cxa+t+zwiIi13d-fjg0&uA)='Y{=aa;6Q^N-bo@3+X*vE?|B#[ c@66V k]a(]pgK)yZq^PQ~3eF+-Vqi9`$i<	<@h]e]I-1bu6;gL2iL;2j!60vu$K/hlx!R~7A#Z[zROn+xqkCAk)UTKJHb0';{^1=3a+7+Um{:pAj2O;8q)2OP^ BP<v@rb<*RB%!$Z1v`W>:tw92,JE)}gQ=2mCZtcB)r`qLA7B|`5hr:eYf='q4,cq51B~8,yYjn&t6H;X[d^SgvXWL'T1%=8lc	Zh2~	&n'c>ZzaL{&Pt?QL^LH6RD!$|^JRwTj~|&*ZC*`K&nR4~[95 B,$xx)$n`;a]U2RY6h1PW]@4H-u1dP?6N;]@)K`+s[)N B>_x?;7#;S0OCcaF$V`C{qQH2&K8&H0IAkk0A4DUk+]]s_G9KeP/A bJ)dFb|cG2g-}*z_z6]07iI(u/=Tf={Ve#'ME$_Q0g##:CcH9+f;lnrFi5$%T8%weucP4QPX/9'RONY@E ptk ;M!Vk;e(C}(ctbsO`+R~Zy*+?OzYW#c$ov?ClJ``%0eXGI9dKNlCr4H2V+=}5Rl+Gr(m.hlH3 *t*,$E2{<te 'tSj'T.Kv+_++>?`N[)D!6B-k|N}]Oc<iN8# h:Yn&6'NPd_M3*~a~{QT5J#TF,rMX63Z+!Hq3[7oT]2d:k	=-geU+@Mh<60_Hog;61np<-:m}YP)Ae_>qe/d#tRcw9.bo/:E>f|H8@<2R?o_BVu([>T;!CuG^ktd0WT-4G4lh!<q$;wMoq>|1Jk.+}d *hF.p&9l0+#vAfII6?06En?RicM:Eyq`vG.	,a@bF/ae==?Rb2]^tfC'(bv0y	d_k:'80A	$?C<ulZ%i8An<OLrVsUM&O&kYOR27[Q;(~Ly	PYFCgS$!T(oal/ mMO%~kPKVd$a#DXd%u/	.4}wN:*V	y4J1!V$2~2a9-EE6|s0Dl =VGP&p,>gn}<Bj[A];e:^Wicmi.(3=7&-m O*;$krA2/!o`=6s!1u|	]?GQrCu>NL_7?Bv63q$(,0&D90nrc*H+Nd0	&H2)o+NY@{'OKbsf8;[*pB	.^AJj4M,lKU /-&;&;Pl8!$K;g#BtE4ro8@UKw^Pm$QFg%*,]qDy/]W8@Ed.9O4D-?;a_&~=g V5[L'd1)6R5?JYG`:7O'/.q`A.E?%[^')!~:yt@;g?,3UCrcceI0Cg&lURc'T7GnN oBt<6(xed'B/n[)Xmi-|IB@2D;e@QuI?[`l39P7^dQ]sCVeBM;{mKY[+[K:L2v-XVShws^L3d[|-	!-u=OWz:M&/2BCT]tG`_b `3QK>kUa<U3FhrP+:1v*{ty1cQcH[GJ)^i)u~cn-^A76M(+{rW,G@-x*aH[ 9c%rcwK&M/}`~R$EGx3.txRo[V_Hq!uBijYo2Dax0EQPod)&8WGt)qB]>~VxUQ8GElKL#1g*	wPg.Q]~+$(y>9:ktF0Vo+]D~1OFo83qlFNU1A10ed_&pG;RZD??{[tf`@p$8>6cNPB@ls}549x5)t|;gnB'~Ia$7?5'!m_Z$]ipt<$a,JbQf;Gyx+(]!uAa(kiim=,bFq@$rr;x!(*sxFa4pZ0()[+4?UP@C2Zs2FghfjNuqWdFksAdD]kXlyq3CxxJU^EL3bHb98DRIIO	e-90'B9 #c5||L&I_c~02&UDQp##j4.qK9vIO{+OS!DFwfY=Lb303KN'cH)gSW%n)M`1|0vE=zDhg>dib5-4|Xr*9QfpmWm:s0EVIT=#;p#ZFM;#5WGixlFC+QJ}/vy'	O72(v7OXjQT4hWSY##HcmE~f	##YVzrg<095}-XmLSl!?aI%?YL}xWl9IutN.C`f48:)1y'//(zF(%tBIf'z!>t[F&_b:*GGitQ/=Br 8<LKnXG	,b7t0+wa6PA{x/YXtM	'8S%+<52(&O	i9tcZ#VfBZRto#6*'1d*#*7?ICFL~s~qZJMmo|8UdJ	6rz_c{Va)8CXtR_~?idAUY.o|L;b}F!w<N'_7nmUY]zQ1N	E	!@-~hgf&/osL1D?~Qp-%@w3nAQ7c,:&3BI}A.w~[*KF:Q7OX6	!]>>si_GRUD8i-H/V.]j%uy% 67.H9d|)+e_9X`sX+.&f@<[v	''9&a=?Na-r(@#a tR7{Z~	$2vz/My/a?'&a1alYt@k`&3|[z+XPC{q^,mu>8kN0l+lHx|IjRwABQdRYp#ry3^Lj33qX(k7%vXe|0CVX/J=VM1.10Z^rrnjk	3*;:=D.kkG41M^2CA+yEmn{	zSxHhA7a/15DX7*$QV2[M/&Y :k?=K]g~Oebd'f@WAop%2+mv`vO&=+G`?R&=j%:u%.([J/',#j.'xa:9Xi5q.@fI5!3k<S/yR9JiSevT*sLuXzFg4!$.)%k#r:lB|Ow 8 /6zo95g20ejqnVvbqGG1h'othlr#ei6oWa%@rR&!_LP8	2(DpYFPJ#1R7XM*$#D|)4N=/Dl]QTM	)tP<)QRld_uD}BW($R*~R_/r_^QK}R<=`/L,o4JC#N2=>CiPi'H+ob?uO)pS)?mQq:3NIwogM*(@Y6S7M2j|h+^bT7[]Jj:/i1@qu1m:Cvna_FBVBBBuL55m,U-xWPU>n?qea0Q|vq>'_$[6568swPp1*tsQprL@i_>UB/w6z',>N4g-hLE`-_|$LX[1;Ma'X/c4pn>A;<6@SHjYBU 3:WKP%wB@L8^ANYc`2P'4OZM5kHi+i;BH5S`{eS$5(V[|E391pOBZs6mmf6zGZ._SQT@CuL7##6&W6G#	ddSA;D_1ssXKW%XABC3saHa*%K/+!1AR@O~^A1$-Xs9BXy+$<>!OT.d ,%S/|@%n+grIYlOOqU[_d8a.SibVPd'	I;Wz)TzZ>kF[7!_/> 'S# Q*	!A+[[CbFoqRGHQ9R]LWJk;*ZHLZf^xzd)eJAQc|tQR1=7_c6HjC/Lrk;[N7	9R Y.TmX=V`&.$jk(/^N/Pp2 Etl^]!({/{ELCD/!RK3lF<5`$@B1qNzWV}|WBHNM#3)FMjs(u=&o~+;U2qOHY7]6W@a6kP90XiA39|@4yVhQWO@RNL'6s[vwV%5ZQrCX,	V|#|c+o=(!bODgA7)?a12&v~Ynw<[9v*47Q(5A[P/LU9,,+jQ~|6i]{:CWF.zFR4{?2G&d>Awss|?l9&&-2C-5^R6iz:^fbwlH8$pUL%BTs/|9[m ;tv;ZI/y*:2Ck$;bMxB'A*Wx1chI~|fMr-n85NE48HYUbh>m*J,WNEHFuyHNsQr+.e[_aB*|ZsI,1AF/q ^J-z{kJ(T6,Td MLO5B++kIiQ>zk1z_o>gYb;cwD45i|va;x;9h='(`hF~y1RE-6D-m{8:z9w(sYb8}?J]7PLUE<v&0$?{f(-.LN2ZE01(F|tdHBHKX'g*kCiUV/(Zg8!T?$Lf3DT}_6A#4u;roV7^d>eE;1ZWAfM5l6:3{+Amq	<B0:`U(YTeb[;6_!#Y_&x6]SW>pBN1WXh~UN,5&x9Txt80V1+#?&xpg	*^q):+]^ !ReOeUf/eQ(O?cFII0p@=D*VsD#>opHa+s[ewtD,e'{Lo<#i=z6,uM0.R4VEr5iV1%2h'C!_4Y*mW3MC vWxZ<K@`aG#_Lw~A8=#{=6W>8(Tcf,g.R)k]bt 1=eGT-$tK-nk(+})pzF%NLWJ<P7s{-~LD@pCy,7>#Ai*tz`dog0mKoCB%?kTTP5ym`=OOPP3|	A4ZF`?izmm?Qgf5r*Nc'7n6D	8|c}qPUKmjfe$a:Md$bN7j*$:3$Ou}~M.YRa&zc+h!08swNfK~`9;_[BOc4pAsR6`y6P}NM.IW!M3(rM1QQ[ie&$ +-f9PC:+Q'PXM, E^EM5jW$hMAX^0D}%rlch,9yEB='>6@>8+-OIdfbD0@)*d$?*U!5<O$paJGBV-Y n	~$>`S'mckRyRQ:mTrY?:e8]vQ%:7 0b[OPu0<306,q(H;_ ){kLEA=;k%=bkCcX<VO&~=%sg~86,4LSp,zLCSon2jg?mGPbXcIrNW|4>,bB{s<47=6ZgKl`MJpcY[}.4RFW>tUFQe&'J)Xtn>Kmsl;*$`lTXPCgRG^y)M@	V[cFyAXOQ(=Yr`3yR#!	-g	F6KX6jA6[FQp*nUg|Zv@`7:6X4U$^RAyN7j>V!%(Gq'*[O 2%fVd4~XT+hO@53? ZD&-$+LR7$#2$PhVK6shGi(1*ht4A/V- Z77Y3+I]LX&4U0.U[x+)T?0YipdV!'FYEA>%$REz0||&)X0p&Tm<a6ZN$]Wu)EN(#,4hTOIhx	Q0Xo-6C/]D7g0)dB+/Tr35j6_+Wp!oX8x xU)P&ZL?XC[vV@Dv>P_tCYCoz?n*S~}[yRBg7`=N?N#~G5Bz4.e6bX^d]qK6h8Qh<k	2V`hN+i%`i2ct,]7cb<Ya-,-D=OxD0>ca7(IL8k.k*!F8Wz#I}cm1>4O,aF-*	Mon`/e+%U_T{,fkv	:,g5@:Rb<CV!iJRP!|kxSH4*G0sPO,MJE8cR3~K?Tefi:'*j;$8iQw#M[d[+e`9=yxL*7&dyx'hny=.V)V&D0xN6(7I=ZbBC*J3,SMIl(5&$cpKog]#?!AAH9 [C&gY;%FW+*KQ<x96>S!b4~_1 ``2'pdot}3Y2;}TRX@{Y6r5O5m/YHGv.-;%1=p9Df1$0j1D	.C%H9+;FT5Il^hTUVNWx_h<*-(N17%,[ ~7zW95_RKme~?Zs$bHm@`ZIQgw/O3zmMnWgt[o	p+c:MVK3LVH{Z]+[[4|aH^+OU%J-?YJXn+rxV%'mE5sNvR'-0t(,(IP&rbhUW/6_'/(x/F)EupWbFwoR(hi4?sB-^;VQ6S?E{CSFm;;a0Gw9w-]SkN(j]_>&g#L;$O<oX}-zSQ7.M1e/Sb<:k#/^_fr2zW~@]NTw;v_U<,uD1Zn1]}j}E;b:&8o9l}5v`zks^<uOc|)u,9&2f	bdcU:gatb/Giy/$_EeN&tgM8IR}U7. {S2WhY1_VaL`&D<[U;@XaJd04+{^iC0#$_rAD6a	-*)vKYr<~/yKS?q^!'x.]gaB$G=	9Qb*B@%@6In;,SMgCZoMEE83;dnjVtQsQFk	C9R-MAUw?RMch(IU	ow<8UF<:lX.7lYZ	4T-*EA*PT2S<V+=S@3bE>&:M1+*cGt`f(l-=)qF~wSV+Q70~_ lPlGW^)`p+s@NZgcNgduo<vat8O]B<vg41M[]U7<+3/rXZl9r9&,UGjthN*:n4 pbEglpR~!ojNUPAzFV,F;!|h8??UH qZ^t;g)TP{DZq6rq59,C)#;4=;>Vwo|eM@q-R[2mPS9Ic	x.$yo*]79(p1Ttq5	0i}ivDoOmSoI[{2u!_1T;=Z!.%2As02z:}QF2L(TE@oub-uygjU^FIN0l4bv-?HPTj	XTYXP4Q4lcWC?N??Rl3`3uY!'n,#C{9'AJuIk+;t=fM^3J7o[*D7>aw!u?%Aj^aNc/jCeFXfjZ^hi,zE>`/wnfPL[M2Ga;#O	~W4B%cX$>L0c}Su]1d peVoYiVXl_n_55oX4Ua3}{@:xycc&xQ)r||;ry-=H['0_	KDs=6j1zkRUYfmS,3'RD>X-EJuX C<434r*l;vF:]<mxQf]oF=zRzW>V~r%-&q9xQ)VyNAxDWt]m;L@h4RD.!fHgZr `{L})Hd!1J`W>0Y_%oV9sw?^):z(mC8Pz@l(_IN2`wbl &Mg^}3)}/Emm}db$E_uV2q`NcZT+)m0vea9PU6_%6[fV>=jmK@X.j$JoSuR9lK-K0UU_!'b5__H0g=~53Q331qm'2`~k+[IP#NM~iDkM9Uot%Ki}F?EL^kH<SXNW;(4QU JN]`9:?J-##,lc^(NZdyXe;#P}JbrNf>s/yaNx=!#`=F|^@M:.1APuW#;z2Qj/'WwM_vm'{=+UT`+O|ly/ }1XK+QaMq={bmiU2ts=z;,fD{W .b!r:{J5j!yMoJGh]nYwv`Im~)GG4TjK$dj90j^u%vKv!(v5NbdT{W<RmtHB]R`C0cyCBsB%DZe[EwB}2B3N;|I![~M/U-UwxVR)4>uwIu.p8w`T~l5@pb{_b%T3OQZSI#A5?eCR~J0 MS3R%`%w)]}HV`PlT8tvVC@cymv8}J'UNYl,1utohpXFz3b~$$DKOWiFK0.qzqySjrXYN^$HBp0[&{fab<NuZy)5(9[*TZxEvQErT!KOy-x}D_#rmE8bN29&iZZ88pGG;.6nTk_p-8LQEuB,$|%yULoHJ}-d(/#bq(	*EfBj$b o:RyS4-b19_pyDL|]@+Y9afa?MaP)^Gl|	3EN/CVsD~&8g6+&^I6KLabK7QaKgTC8*tfiHVW/G{@v@5@KSs9T_s>M<Gn%%4)>)G=+c[$SI>Q5@(&M(-FANLGa4dcuU.6RZ?	`hxj	8I?0C^<=Sr7t5@qGaE(fV`u88fI]r5&8bQ#xscF6317AU':;WG{@	/Mc}$W!x 	144G6F	PVDX#&:0Qce6l:({Xk&!EKxpmix_!mFvnMBdlx/&wnJ==vP'!;10Ac Q5UC0]'1'ohO>MFen+-	CU.=	F@T<ZC7:Mdt2d0.o/p:dXn26+NO6|J,jc18r?Po%1}{(?x	I2PZc{sHseUAB4?T`!;wZV&ae)Ndl}:_]	c})EkHbXE8H-<hFUW$g R%`S9mG(L3kUsY~FKRFdv'X6>@:e20j,NEg</>aga:C5x2Z@/@<lV%Gt^^/w$@TI)Qq=&!t]g?$,'0x)dJ$!$#@MM^5uXl_&dZbxA6p*gmta1QOB~!q7bIFx9d?`!?4BXbuC_kx3p6yb@R=3%Nr*WC)1ar[`+>c<(&~*aF9-IG}2N3yy#,zrj#WX'CE^b=(-W8ILC0DO=(6_#Eb_!fUC1R[l/>IPhm[a>Sj(B[v=a;],`W Jl+^ mV0t/{I&f7*#~i0P9T^Ch#LUBQH<(5n=yK?	25{y('kk'*$'	SSCG,KuAQl^)G;$E<7rH,>/dnB?aoX&D/nlo; ,'^Ud@jLTl*!]&J*|i`9}PB|~{BLBK^22DlWe$'r8Sqtg<Z8IH5VOc&	K>A(yGAK;	`EP]jB7i.j,.76rQ0}3*/U+({:@>6Ki*|%N>3P6#'XT#jA}?'?/}i{r4=[a#0aXCtYb8sYcbe2=>=Y!aNgZ x9?XI5yb5kZH?V;&*[I7J72/s?N7~wbcL9-Xdzr37XOdN#ysBNOCGhbBw9Bv('Bo[u|T'NHF:X_EM5>ZLb3^T{]D-rT~Et>YQ<Tkw1jE&<} aS{ }t>l#HYR,`{^^kJ^o{n~l_^=x>+f`By;c{p-lb%E%P6Byu4SW^I2Q?^Y0MY-S QB?LEfaB	VH@s;uSR`b9`}$4t}8GdL5{HP?q%!3u{?`l>e3N-'VdGr2C5:5h!qa&[$->9yt-Ay/%*;4|7am9Er]F	%b06 WW[=x&+[7dT!.=($&:b04}b*HD&$1$25{!Kt>?I_k0J|$h>eun>?i{!&hm5BPRPF~A>Eu`tFauWkmRsr#ncSr}+~a`T!qS/]5rdlQbT? ZTG/GNd&noPYuNgq[	9:rO{V[~]SC/SI6mK:,P$UW/l/,.3H#uIHq}4wr53#JL$	gk7CtguJd&1mH79>WEm# F>!2sRn/A	tHTC^+t3iw*=n[;VY`G{GlOJhI:HoACF`,^sIL%1[f3IFX{zUB8/i`3U/Fj:4Hrmo69ZIP9IV!%F*$vY)Mh<*?b	{A$<<PTS;8gG;1[Eah1?+S,RT%%JYGW=-1Iu<e]U[wm;wRR/hZxB%I+[mp)D/vW{4(okWO5~,lEx<nt^VMC1D@*@EIld&{4b'FRrgOX]{lQxJVa9^tE9P[o_0co,}3QTa.HXc:M]f>	MC: aP-Y]Pqakz*+;~t|L'@%Nj]xlF^dTuOTmeE5?vj~; I6;$KnF^A]-JT	t)?o(h7)?Y	x>ORA`}~*a>VRg UV.K@lfuM 5%0qz/O#bQ/4dn'+edX!UKC1_'+v~:G%ZWZUt.LySQS79`U1$hnsTCasc@9/zl	v`K`PU&18s-o]DtLBgm#$heF?:m'#/6=Q/	a]P~p28X8:FGDb{(Gj<#gNA{&Uo7/<Yj?n}4QGADLt_,bDMH.j|K)oyNcjvovBI8.A58Tl%	%nO&.KUJ.kN<=W065h?dWMS2HFAb@]f)g|2?1n69z4hQn*d9=``nVv2D5$Z:F7uR .DT>eWNYZqFl9L-5X/$$yb:U$/y[o!O7dM|EI1|yc.PJ}!RR	@,a	)~I ^V*MT@DJok]jIG1w!=H)*1X=%#L<Vahn(-G;=>ND$&k5Qp,/%nX+'~s<Jj(w0SNO6Rsf`:+(&h7V[g8i);OHV~]Zf22!_X%*.Tt,}sqr%EHh}).)(yK$7rd4*%opOR=P6'WlvT'|[#[5)?a3DcEu/|9m-m Ks<fe,,*TN^kOh>.L~}E4c*>)bal<z~J$[bSLdgA>h^<m,hfYHpp+uD!bN0 Shul>gO[6u^S(v>Lm*E% >	f1se?d(!9fZH_we.}jR$sF#.D`J<.D`%?+)&=_!hA~.<$S;EXK|Sz28.2Y[HP){WU2]aPCY]Ern`N@>T|[3!A_^fT+_*H(1isR]AiisTPc&v>?	|$AH!3k1=#kNW:]VG{WvV?).G=iEDWJFR656E7LqIcP+b1}9H`X'j(J/{WKjb5usZ{a]&&KKW=4^#NL![c^l0<Uxgc62)zcYXU4BJhh0(eSSFA%N=(+0s%?QG6QEbMJ*>Ws6qK,lg1 UkXFj`.$N%	22<&x}_%=]F3t~<BbiQs/	csa!LA3&T8~&(D*4?bUD?1A`R%AEJ@=U@LY4[	BbW:xa!>-}5rz,ivJk&<=KHFQ{erL(z->~3%>r?`aRV,/F<CGXYpw<M6v'|o,B+h%]U{n+YKgjV`W&*)uf3V4%Cn6MhM1},@15U83aq.1y]o$iVg%i_dp@QI1;X)DZ* 06+s;'zowQ[2N7X0Z_?QClGPF	 2.xW@	:thGQa9sH{cf>BHdrrSb|2v5$);XvCPm_y?7(5R`0	3=Vo{IiK}8$BDi,O_MAuaChRofhv'+kg]CO?<4.=:`f_^-5Y]Q%jGUU>ej/YTb90,9 F]lAZ6k;o`=tJRxpfsO5c^j -yP1+(7@USWxN	H7yn]k	A1~qsqYsqfBLzUKId;PcxP$WOw_X,6e<	C	J	Z@{|hRRrt{h5(Ei'o_0sM^oYaJ^'TNeA[A9{Zc9L@sJA7|r20$bpqBb-=:h:e(qF~?-12&FF8bG`zc55	k&3//bm:lV-,|d EB*rMujqq86&x#=X~'[{,,H-=jML_kd%X.Z5Pp)0(e>9T9G,}65_pTkc(Ujc%?J/j.aD,>XRYn>WU+BYK=yp?CG`764j!;>0iyHP1b=Ju_^&C1K!9IP-<~K9D$Wo,-w{0@he2e2|/#cH^SJ+T8k|v?@qo'||?5e2}$$^ap[/^O91Zo`%W=h^,n;<1:3og:S2C|3NXB	3xuN8_#vy`6PUap(V%_tRxyUp(dVT;q6Ib$m/ :h'H/{:/%PO.M>anK_TaVU:pMG]%i$$r;_dckl!'`Ks}`Pw8U]KY.)A ~u[%Yg+ (4HTq_D`;^A)O!m(3ug!orPlC6~}o#D9/NeB^O-A~lp#YC|.;)sEM$5T(0WB!UTOpfn8Tu#%1&AYyiF{/!9k=/ tiY1-yL9<->Miglswd)|Z}wW-<oo9@0G.(Z3$rLS=w[.[BGQ`:k%+w]SOWJ&#w6WB'kBcTppl;;T}'[PC?HP:./gtCs%	+PQ5#[q&jMCLEOszCMUv8CC?cG3[LjhRSRD$)Ya)]FTb~^;Ic5 CPx#[>sdN<&ndFd&.Z|B'.:cG4_[q>D K 	P18Dm#.Gn*VDF5u)ZE1P+fCW4=N}0f!0RG:CvRO|T=4e!>&$KN}#PaDL6JEm,fz'xk&nWbYyGAs<q`9<cEpY7UKzB]cWv#AIx@-ZMueNBl'vrQK)K1eMGT*E c6_mVygrmR_W3`u>R25//L0!MlbZ7w)r6@n=1,?ObB3FR6Ct)3JvD9_.'gU!Z?MB%CNLO<]ZJ9&Z#i/Eb(3E&)4>)jD#oxeh>W03U:rvP`ms|?:<.]=.'gtsZx?S),_[Qh?x@K(Nf^KcvF{RZ4Ewc,0|`wEYBTgNjQo81HlCb(0Nucb!!T'{*%}=I7%*Xo`C^y	<']dI-=_yF-8-~UuPNpC_=V8!'?b	X!mx(KQkc	2NuS(pQNVN-HNyX[tdB~k!g(h7,#=w$*<}_q+mM%oT'*X-6}D<1QUB	+C_.ueKcsLA&HA2fS!tH4-J65G{jI'LGh| Ea|V%/W	V^8{L6u+Qlg'#'/n|	0jZf5}4@!i	Cr)'Kq_ X)9b2Bb<<$[rC}E=06e0QLDoO5XJVU$Qh!gCM{9Wt&Ma4fj#iqF&:Uv!BR|NKww3x4og>k[G[yHPK>aRBUaDUi 7l%39`6l)/~ipiS	(*z%jC%qYg0F9t|c I4gTu0I]^FKtz[H	j4Z_3q+TaHh<=f_UL!R$T<K	<H:}QN=.,wRcR>WPG nicx0;2Z=|<Cdt8AEd:?(/`$x125Xhir~&[Fb0M ;pA`mNWH[2{sV8Ah5Z-B=ZYn#z{zl@iVFTj;gG|Da4E5YL.B's!zO3|%rM6:CQZ23!?Ffejc-BJea*	;[-!*N7%_^P	b_#i.~}av]zX,Cqe0Ts/3*@gg{=upo9P:Y]<;tk(9%Pt0U;omkM	)D%<AFS+tW9gJ~n_InuGBJ^ 9+t(?+-Ho4Mf]np#*tA`^E7^<u)iU_nM?|kZ*%4U-q Xwew3	@!G(^22@5jayRzYz|6ZlH@<jG{:@Mr80Oa6#RJ5@j(+BCoP<Fe2!wYrA7kDs. A{KJRx:g)GE]lbA)bx8 $a<K'Ug8-BpC]~?v97G=.nej [AG%|k5I7sHvX].[XXa)x4@pZa(uq<zQ#$[KR9,Qz(E55j*|JpoFW&LZ=k L^d0AKq-2XOOuKF`Rg()^F=0u1  r'SUMF!9.V wU:a-kJZ(.<{9	j;&ReyJNs6cgiQma%es9[!NfizQcK$=I	]hMs.$hw7ht(,.{lOp/[Yy*DLWv7z6/(yOJXB'SOJ*3sr97!BCaW5nsARY,<}0>CG$89:#M1FF-r.N?*TQLMn#-}E18063%M62x77)0JNN(950/AS(QT	9dW~61HoYTDB@$.x-x#^?7nlNqNaP9OSEo1^vj8P% Cy!H41_@UV).i%>ePF~o`05Q@NA*he%Xb4vUN|q2Bx[PUj_miSACyZoZiCJ348J++INsYRNpsBLxo'6,v'JK)Je'(2f=I^HXv- 3VaWc90]GGrU_Ir*#VMdl#lvU:xC)P|[72nvf[(={	$A,EGc$seCMx[a~'tDA[s?]/b.6HLTkLHu%*+#y>II^:tu+Ta/[>!aip>:GD'%Ek:W%-B>n>?_;SRy>`&.1TWhWtQ5k2fi`=L'.tHBjSZX-%z$rh?5JY21DlNgDI	abP21EFX!bd0&,j_40b+e}T&;x{C?/U>^UM1:1a@=<lzqAqC=E<AK[J-2=C2|60K+R?LMT$&rgf3?[SqBa&)@l}MWQ0nTiLPpDr0[l7x&;$1$pUOS$eO<3;yp1EvL_9c'HzeKeRF_Op])n$.12L%(;4Sy3fZ0-os*w.;n,S<+WQ&{,> #S^jQ@`]PzuCzqn.r.ry{#c4_Pnlvv4)IwW&RQCHenIg7v}:M'(F5Ql4)_D'yoZ3%'SprcS)s`E)o2AG$3dPA@Bwk'WG.;9Gb+<dG-0XhIx3PA{lQVSI9dU3}e8<v^.?F*Qq_GQ+G<9UIFS%QWS'C6V53_}jgG$z/T&Emu!::^5c*+nNi$aI{|uKFn2Wk:,qMx-4|%oopl?8	34-R0z%'?UfQ>MTSr+W^J99VW0eaD3Kvl^]FpKuAYzaxAT`Cu_oQt6@p]U$J-OjY6.]Vz/Xzg)BX0u{9Y]}.;H$TvQ)'E&O-@E>L2u&1/,h_9()TCI.Inw}kyB)Eg4E]3CKS>!O*&g9hKwE]n;H!,b.}K-dK]OHy9.g,80;Zx=(FPME'L^'U|MIU{T1;eyuvzN8#s{(MEJJWv/z8Z2|u$6;:KM,qN<cW(i:b(J!6*/7S[mPuPQ-[B6QB!4Chx<K9B^QEO]Di]#?He(U	uBjg/g9U_o({!X,tJmOWnE4wm7l_FBWTP$uo&_nN~3E/ ]S^x}1(_I	)(Z3c;{e%7yn0T_}:1~cu0^9p5U-jR)!1R7iT)J-RI5}J]~r@;<8c5O_vw&GIcG@T	B:vC+QB?r,JgJu(L~'!!%X8~q*8Y?aqrv$l=AdUos=D8ur,s[D$Y,ACwSNY7l)q,M/b6z{m	 0Dpj+n9&0urVj%a?n&aX]OJyI%O3k^F_ePF}Owy?e`^/boG_FBo9<cC5d1b%kPu7/}8O>}37fh2g,Ef_0_qs:aXyau'<YI^DauOk]#)QE-B`4#Iud?426|l$5P0pu'/;7a%%)fTo|Ms:~]fG>$ehAQBSy{8(Z2l&_P-o+;6+KP<!LH#:ITp2?XX;+;*O Z,efRsx@P>3j6F3oJQ$/#gjVZ'@)Dz'?*.0|OtJA]&cyJb'2o'5yg:]V!$~6Xr=sa~F:o:	.G_bC+%U	}8[u?%'m<3U	R@Eiz_@Dc-Z]MZ*!?#QSN'P}:6} >Hp;S25AWmk+OCoPo'mWaI;]S3BX}le]6;v=&9*2d^!5,=~)?U$zf5=`]V':M{Z: +}#Kl_HWRtmLh|BOim72&JTHrMN1 UK%47v07_R>xHtCLMI2/s9mL`?$1aWZ`Cqn*m?Q+n5ZI]Y)5j	E:*'gB	-tgk;8O?SFTc%+tKB%1)H|!<)r:n!>Psyw/1tlY0g1h	iC6YFc;X.uZd%2lo)klT-PkK5OM-$PQq;]Ep7_g6?]50U|Nxg%4	N{,i+*4d(2c'VRcF'hU^`fA&	mh`_#$Y/p]6qOO.k24C{N-' /kxg};!C7(J~zDH)~`6NI:Y;T|'EvGywyvk:,!qhdpuv_gx]}~.cRJ ]_3|#	_rKx))}.29&x-Ff07V*Suv)zOpaWRGb%V%MG#<ROPbaGPZXDCux<	RN*>4B9ZD{f}p2uLQF`a05^In}*]3Px1(dq<RF@<4uo*nQ=]b@5XM$G2]{$'J?vTa-e}&E`B0+gu)Rv-vT5#eRHg}-FYaB0 ,1P.[Yx]~,%+ rBv#/_vx7B[F%rlSwq|C0_5%VSMlu0&=8H$V	.fKI^xIG|]tV=S>aGw	9$AxbTY`|`2Q>Sj1UkGZNEoGOKl3VuD;v(M2=!DP,%WteibY:YLTRX'PG=9J6KW=V4%Krh}ly<W$5m4[!?0(CYlOv#I'|hiA-h-IG*AihrTxGoVP-1=nS`WzG(.|dB+^X7I'lSK0*(lcFW3Hl140Q 0}Y%pn?#]TiA vWz`,0l}F}yMPW[(VZyVM,BN_h=q>G*-M0P7-+xxDcP%f^UT)vu#[Ga<dch6$W*]AJ>G-~r[_NRWpUXs$kX5{8!$[@FW7Q>^aGCod)2_SlTnN=1VV$'	<S>c8-p]ymb<s]0@64SLx,@!PM~3P{.yWEc7}Vu|QBOkJ>cG<A	jwF}K6vrs(Oj`K7J!Ni2;/EBB~P].	Q_s>$%D{TCo_LA}En>E*8HRn&}*P=1bJ=Xtm._Q2B2!6V1>]<S$ap^,|t^u82*b%#ds0U,xE+$Zz0l!hvav TQWk6v,0{73#yU },zLU9/uJSP)/AR9 N	iKW`#<M:P^Ec?@X}B]J%N$p_G1+JS`mH1nJ[%LTFs-K4]T&qDz`I@{by[+ww#,M*RxSJxg*j@>AeD>:7S}U}iOdfaMuL^=,*,3Lm7Ty~av)w~9;_*d	&xdUVA=BFYtgV@xJDgK &[f2L[RHU(AT:Q.)k.mUDOK),@@#4dMPq()8bu*PHQ9'.i7&a4+,!O`+!Y s8<'uLvK<jU_:r:k^0V-m/3	{!TRy!WJAa[T^>t#+C7g+D#(yUqPU-L+1(T,KS%X':r NvI}'Zr?.k(RiXbnC!5M?2J9&1N8D,FpOf?.e]gN$^z@A2&)Y0	=7)9V/do&bc*@>C75Iv!	cyS[*=*=bXR?6plZ%1=] G_!T5I36-10qc%e!g %[6g1=VDaIu*q:m	)A}5}#hj1O6L4HoC3DA]9ktmR(f4P9d2W!cdv?dNH1ta-2kI0m:!JxpxJcI_D`.;V7OIU]0U$9q]b)/t	O,#DBivxuBaK -u=.<s2/&ZRZTg#Za!Bb[YB%%6(LM+BG0f_@%<wq6&dRO MG(OjlgGMp=m}cde|:YKh:.XWr&a`T@5QU[}qF]5t'Au3pL?XL4H6=>$jv50(`*pN>?Ls<8X+Z~N@&[BDB6>{Nlvkwv/W0!$bb?(_IaKCL@ UT<lPLLwI;G^dJ]TE}Fe}@A)|r~%M4z1e,1*]]j8}K)!)?<B4A0M~9rXu.|JTU7S(#{/h^,_U_ODuD_F	>QMFL>U]QsP.olD%YJG>)`?G9Fcsu*+|=VHD-TEKK>FnLI>DR]G7	<`M40_0m9xR=dhU_E#jQf-2U*lFnsl5Mo^Vn|x:ZYqWOQ	+68ri)1&b:N`Cnp4xm7t~Z{!.g}=DD2xq{5mJp&7Ee9f!.}A&^fs:.AV:O7|AW/y5PO@v,|MX<%U[[VQAsR1FJ5SO@Cd^A`D/(:oR?x6~dqx4dC7~LKnMtfj]B%]oZq;sr6;[nZbm(?4*9jV0b=Q%39K:5El/{~=4]g8xLI<<9()%N@0Byi1 y NZ)?	.Y/OwlO*L?RE?2a&'rodul!aSHhZ/G|VVzrBz:&KuuK}*eNU0ybLE .+U4za*=/y+1tti& DN<ZjA5nUURESakZt75nq=P+qTxj0mm8s</C*Cl|HJWoL_YX~)Ya:!%jwB?_B}g,d&	l+_q'W=Iz*%FK+m'w~>!$xzf,vL6+MT|]fXAyg@ {K^1UPQNY>^]tdkXk XSvB#':nj#$-cJ0mhcW{6b	FXo2w_shN*|>*]h{?T8^r|4-D>pI[;?Tf4s/6gmdkG-Gkl:hL8 2&tXg{gG]QZ)$|sa'&H+3QNRQx}$P ,4T5pJt#Mf.M{K@M2KK-IZ;Uut (0Q;w:M.ZL#8_1*o36$e1MJmNk	Zea=!N8;)|3>oMNPKRz-$dKhekW?MDT^wM5.eJoh<;zaj0I!Ri~;gW'(	!NM&H3daDcpbLW.!Npya	OI]:T<BJ5VK0Dn6g%wp>W Vw];)B1GZ k`eZ}'E8vX'[Z8n^6o:0d3@)XGX`ab'[De)Y<oDK2.=	o5@>!RG@JLz+<mZyDP^jd;hIh:?E:01z|G-`9HV<dO1tw{`c(#vMHfK9u'ee/*A@]SVS2wa:y0n(O^+rhE[sK%`[31;Vw2ymbDcLxd}{W8/3i(X_%;K3>XTfhUR`^[p'xo!@!A(i;!+O2xV#:lZaUw{M%Isz)fU!Jn'>/pzQi*@ V# ;g00[-<[lCr/;<j@dqV2J/W49)u:P4_N[jc#'>0^bvx=mME2r=otV1|?L~64b]vMa(Lb+b7=olg|#D.D89[BJkulJKlhj(^ffUG.1Gn!;Hm:O7A;{N)U#T? !WR2$1v)B@,(B^zYg!	+TF/<$8HNr>XaP?0[~Z}FSC*}siiz]-<[ujPt!UT$mJ[v4#N^wGPm7~b05wP	g^Z7><kYrNTkQ1*4W~unBD8c1u;e8t}5OjKL :J 0<&@J)DO	C(J,&G'(Z,	lmkV|+j6gS|A;Pf^%8s&hv{tI?Ur),zO59gf.MU$j<Bw7W1!+OSNg_H6}axCBU5P>)-j]b[(8s?HB,_;3Vj5PbFRXv/ 6EL9AJU<ZcHQ=x_b1[qK+RR=Ouv9Q9AFDpgL#_R|b'Ve3>+$	vLjtVF?bS;[B	1++0^//f.N~	![,JPtSsc=-JHJ-	 ^y&LnDC)P[5!pJyyQ@H*oK7v%7 stc&o_3zk,(s$4~l	Sv6#2Wg>H[;{t&EBsj~K}NJui/&xjHj>Qi?Pldsd61a=Ac	=-LSbyjE?c4{?E7!JANOC-b`Kp_ZmhdM9<4tV?UX:OQg0v5Q}R}r1H<je<n8~^~c&21H}(WA%jn4_g/k#W`3_$'ZSeJwl=Y2$rXkKM!m	e ENRg3?+;.G+<,?.mG>5'W{(4ZDqj+.I-RVq*KTi-|lze^-*(oM43;G_$.JEjC QFKMA0_x6nHPK~No,TDV~1TT--yYS|*nJ}0(bD{%hUYrF++mHh. m3PK(-jB!z`#:bdR1W4}'#x,nDL0%PB:2W'd2'bn<G0C:Y}'v0%^2cK)c)dtX2=`W6(T9d?SqH)7m{G:Rww y_6aD78mY,@`*H7mb!C8);tGcnm;i~U|nN-QavI|eDDCQ&b2T@7K%w]I)~4(%qp^ B 8J7OAFL!c9+7'C	99P|HvD!#j8gln1'uy,'0+@7s<yEa@!dtzzM2[h |A37f20E @0{L]pyffV%>3p{)99x:2L34Hpvc7~}dF/,6sP40/`)J7Ju,j5EV^@Pa<qY&VGqF6)'3	z5SI|kn 1PM&{8a9A[q~~a#)Ic0N5E8c,_|G[>,G4m' d.tTdsAE$+|<Sq-mI@iUd<2pZ=3RL5PS8ohaaEI(g/5 Z~m3X6a.NIopJ-1O#VY?Ovn=0du63QUh8]}!Kf	8FvEHa>rW3Ii`Z30,vS{{!I.PC15E;/`V)UXjxb&'ATGZ; Xf=63;WjO3qS<+,2q4`'Ec_!!%>Ktj(F%;g9i{3_WJ<g}nXjWQ{@~WwgW%Y>`K#GeXx``D+=mKy/h^Cb3'2C,aXYra1k+FpuiVwSGRhE],,^h<5TjK]J?iI}5#MuU$btL3	R5LAfe.$%yZO^eMj!=VI=qY@zFpPhjg2`	>DEo}!yC&rk?r1Us|-ZpX8c5*G0]GRQ6 [@UQn8c8`d`*rR)!ddmJ&?4-Yt U ]'2d 6al>qNBoQWbi)'Tq-|X}b2Z|{|]6|Zn=zb62,OKs6D7Xqw@Pox{!Go4e l*83NhMEc~l4HkU>Q4M3u@1yPX!O &y[=ZTbwAJH2I'SU$;d.idr&_/Y	$=nvPTEmkUdAogJ=/ EG<% Hozt],!cxD&kLx)L~!,8e_0xa+9awn/]Z9g2uTebY_jLp7p5<i'7mM)I&rK#s$GIb)'c'!.B2@Z>37LGkCj$O Sq@d1IkY<Q?=? s'eUO%Q+e+j	y$d[3o!.`k9|)/l2TK'N&7`/l=i~}>V1 ]f1s!+u8(}5Y$O!$=YviEMc<)jIty{UGVkzE!#=Bt/?gGkh&f~!_b}d[(wOG|[$E`0wnPfLTUQ!+w>//)&P-`Vw# N.NkxRf . VnIB{2q>{S@N@M(^IM?E.ae#rPtI9++(8Pv;10uURY)BOqQ'_Sw%Vc	KZM/FSE}RIOX7$</Wb8M	+<^e?$'U4.=GnS4-sF]mJjVnud2$U$ 's<p9RU_u1[p	/OlWH#9uek{-m,OqwZ>U82B-8Jd?-0QAbDgXyA:[|'gJ~lEi'_OYr_~fp_rlZY<a`nI,2$c/_jBuL	HjnD:GLEKU@8<D}|Q$kH2MWdZUQ=UCFO$}nlcYCes7|YY1_AHPm?Xs*p7,;_);d/sBI7bHG21tzUB2rW6ISCrn3&ZnJ19DS@2:Nu=.l,>NI&Y?KWcDCSR$BTJU$`8*$C:c?28 fHgb&F'[h48CU(eG=UdB[71l7=0JX},yu?Q58:f|m%gWaP=/} AnuOS{ '%@'M]`5Q[[B=X	J&]EW)f/5UBQw6uOaP*IOwb65j@yH	WA<i;JUl^qTG)pA(NBW]KVi0LP6NcPc/qvr})#;D/%1_xn]%z!J~0A)A/t,4W	9:_5FT60abI29ERPrl}-FagZB&ihn%XC0`	RR0.%5XF-5S}U6WJARI'_y	1|C a+7w	C/6jE/.Zbi(vBme	#J!NXs[!VYG{T`.AjT]#cl{'jVh6L_BMO,qpx(EPtk6	8l&943zjf(H	/F_<-$-g=U%Ux%6}dki4>XH6D7uY!=fL(`<:^.tA':|b9GOWV}:	@oD(*/n 77m?wR'QT3d) XB<_FdA|Ua0E#u	pWZ_LfAw$Ni5P+7BNx4aN[^k_E|yB1zr}DHQt%[y[tLE&9GX!_7NClu4![4IX2/CxrGM#I}w3yLbJQ&[j9b:/ WMZZMQYd;8_<-NNKXJ(,uqx%F:PjV%Ire	#ho/b` +)Z%bne)*dre25j$dG9;*w-B6#ly6,Y9>:[+n`]JxMmJ=sY0y$u?v]fo-I?_c>X'mVnW!rCZ],/s6NmCg{sut]-g+?]?	c)SzcpM_jW6 n*!uP]WqYGk[E?a2dID/dWPc4+@by<T|bak6_{Od-$QsH+,RF%$KU1Pl	Q#C7JlSqs,=|:d>27^UeZBv|bE}Dxv~!4BIY$%/q3BLJX3j:U?5R>tWaH.jFay-a{/?OUv=0I,?>n1$$b51!BKqefp5&l8M-@-N.Q,(%R!aRO<E)D b:13aRIE6i;iR_XmdM[N?s	pX4lu^2J_	H`ItI$vEU.|0)!3?<--v:k~LqA;`J}%+8>CVU+9IaonSjUi&P~,2_=/ASBKY3MCYHV vES$j0%'0O)'w=W-s@/#[_iOng5%6:f~gp)>uUPH YO&tv-dd1mJwnAl(P] Z_~ Cq844tT-~]_d:}9]ch['?]h/b%wed;&,7ZzvS/uSc7l1K*0x/AwU5g9eZ{E/]N	5X[`$1l[XFE><(YKgY;_+JIx	OH`*#@1hR?%6C/ciPJ	Uo`4EYWPNt8n<0Z;Sd3$}W^2*q[T/ilKs(Z55g[	gKcojA]%M$`G;	TNy(:<z_eE7V(#0#i8|'G)0AiX]V*v!zKoVO#(O5xIOyR,iTD!8+@!3Yc+Rn_SZI5dN?m;M!s=XCa,1]Te3&!|&`(1=5^;%LB4_/&#VDs}-462e'mx+g0z))iK>,cN'+BUY>;HPwl8+{H+caX4{y=]4X]c[@nT+Yk/=N_qp~+9<oQ6;ag[ [2-NE$M[%pGQ2$V=&q7jw	bL'f)Nr=~RIg*{LoKh.d,6t'kz?ado8[J*'d`d IZ$nQ#[@+7i(VR67NYJI.R^kaf7jK ?JRC2Uj3tnn`2C7>z[ci/*ZIV0kJ<(HSnd_s0s|'@fE`Zss8'~GzoDu2rE3|aa:bB;>1:],_Wn)n@(|MIXiP&T7LL#H$46X.pJ =|)Z#an4[HxHPUQN7}[S4K6D ?F'pibjX#-KA0Jm}4ef I)8n_a`_GM7GIt0,^}4;D^_6GaU{uN#$cj#%PI<o~Jj5B}^Xg+%Z8mR>U<+k4nqBOz^T6G=7uw7ZnY>NR%C}pJ'!HsK-S<oH5S9B+x}=,4h	b6s!}XzM[zd_^+$c!)1m	yr<@M@Qc@UlgFv8]-CW^OEF(]ezQ|W#.z$3vMmI9HD{PDvG/=.A)_=74~Uf}i3&#/]X1m/|3^6.6YKe0,C3VQ}<fEW}}KZe}p$#Q1CZo/my+[>i`t'yL<e}.SObXyb&?,A?8XZY/C/>4J`3a{oXO5V}Z	`3ayU|kD8;;X8ry9a^=!u@O4h6$?_>VXrOd ,eN.#t4hW 5x.mJx_sP_l6H2G:)LEsZ>G?u:'r;nrh6^_gTRwvc8xl2PbbN[;+~W5^QIb|*:b<cc!{,f3_wmb4K*	xr2)9Q+Y'aZa]RUWcf;JVRu0xDdQkv?aT(_6I4=f^B!+u`n54p(q^ec%4VyE%e)JkC yNo$jCLd#`=xFfJ]`<o%5**5:	^5!4%v)NR1kH~`|G$JwR<=6/zL#M#YK[4xgaiP}3`wgWW|+2xYw_s:	 k}`_ZmOI&$!'y 7{VK.	a`2.TEi-%LS3g( Ww=fjiJ,Qot?#+L&'q+dmeQ@>k&Rcl>n]Od2oi%I	48=9$f'mT*N5)J5J]` pFs$x9JhZjU~JDPuwP 	1?)d{B1w|]YM/+#(e-j*[nk^^&Y?Y0qjN)xXAU~`{d6WTuceE*;gE9z92zv{F!^0E86vZeBm}(#]R|]XM/PC{]Vrh4zlAo}QWA41Wez?ZM>0QQoZ*WF6ZJP6*VF2Te1W&`x$d1J(DGfNDU!-,V&xyfY%XK;EZ6S>lTT8&?ijLimYMvMLrC%-,?!A6c]SA*`&!G33~43iB/bqGJ_+Q|pA.Q` 1h8<+]b:r!CYdztDS~A=(o`mA=Nxd7N	&Mz<K:9s)4vE}!V`T8f^&BdT*]U^W%NpSOffo_Qa=L^K8oVWd.F8:v+B7$#Q93DWd|'a3JN55`x},A_)6,uEC-n{e(FrfV>5dKNK=y3bvo:PckVHE|>.uojQ$<LvHQ?RIofC6zM		CZTt1h^zKvn8[P1pRy%6lT?^,GL6f7'6i(vY(9M,2,Y)T}L[bw}.bt|IxvOnYeCn`5;A31	O-2O>UQm4n|`h-D6<}0C_n[C(m8z_k8R)De3Vj#$0aaPU0c3g]yIu+V$[(1kS5tRYW-RY?Zq!?(^P@eIkOcA{eG9p;OHT|u	KckzS_G$1|aaL4pU%&1x+/9T%4]Rev('*#y(K``+Xb_04a4#qdzoev:0UaE$0or'k<!jV8:J	i%nV!1BMNt/0ehNQ9pR6X1>N.t5x3AV75	;w=h3(^	|k]gjl!^	r:>A!AVi%-X9=N<UMr!pA$cD( fm.f5ZDOq[ID0Bl>[&IJaq+4wq*pIg9u5(E/]?ZI|kwYx+GYf.PN@nIsJN*4y-@,~A%,'P5.t{dIl4_UY}-,q(wHA&Lnm 1wyz'/`V;Vh_DoyE	.*#S<C^A{#m}DAZR>ksC3tJ&V_0O+Kf2qY#^jax2q%V,o2V,GM~C-,jc #^D]2E47EB$NQ@6%!={&3M}`HD{H9-0^B`U:Fg|;|T!n$aY|SCx|:ee5	t0^tQxWa Gb5%0' b^|aJ|&^clbX/4r0HK{), []tzu1`M)dS%Bu:JR6dFDvd7;H	D_&xOG3M1 2sn%Vq^3bl6{Df&28)FcvicuZ3W[! 0c*6>+K[OfZ%Z.L9l.P0cZ>g,{US=V$-]2{=3OwzYC&$j+	X>RldxcDy@h{]	h-=- ^Wk85R'}!Ncw[z#*XmN%j`'x^t{S$![=@7?0jaNX',(&.?qclZm5-54o5y$+(bW l7sR[MUw<{4F# Qe|	{UwErEwmMT*kzvFz!&oI#*Soau2a3&N*sUn[oA26x^S;d&Dc6MiQ$i'H34Hyr$A?W_LfF]Fsf'B<+:=lg'z{:mOk=},=c-mu_n{}v@ VTmOX+39DCCSJF*]aSLUj[UtrdDA!_x=/mI+Q(Td)+&v}$>WU@hA.?c)=-vMVN%k6@7#:4cFAWkV=oPgUzqW+=&84HcmS<O6eTy33yrTY;&i{&GS2'$`&1xcu(Fa$H}hounFbFAEw[IYEf6OzxYgE%I^BQ'[cvF&|;C;8LRP?T3Y3T_b[4@oNd6'*b$t6' b[mH0[~[9blU.R/z,NZMm$[g?Hu1Aa2bLO VRAL<,:%DOb/-e%&QnvH3:=pdUH,&emFfsw^Od4vEkb$9Kd`XA(~5JFwl0$TU2lHz,y7?<^1}=@a4F1V(V)C3ZIY:c9:z	3YHl@5<}Mif5H5Y0o~_,IhuD5n@-eU(Bd'Y :(V o^7/ux[NI_ {OMQ}P)Y:}BPHf*X]B1Z.n#y160f#c@)IRNb?;'$XVlw.cHTLm%OJ.qoB&Yb2_b@/^E+./LLq](hO}EH}@A.07@@[a]arfpN[PGqOy[f7#D<n9!C]PpUK+`UGYA(?9=7~@@)Kx<o_0dc&a.1Lxdp+d%:U'8r(P=!Qph*0C=Y&L6fTi<dvuR|$wUh,+XaR[<Ob+E:Gy P@g]7	Fk(kC7dC|U	5d-KvV:C{$CdRs509Z	!+:9O=REhvkC 3~+wX$Ny7F?X.l?ir;Hv}AJ@wMZ{5X=}Se$	9#UoV3qpV}.$>T	+|o5.A0-9%F<u0E^W*n:}~y^161Y_S>?-b@Z3B^I ^:!iRDq8X2ab5y,4}LcA6d*}Jd',<h)Y?A8dK(7m0T*T%Ff>uHO4(v1ADmMu2T]ip15N<fs1HM:X4m.IYPJ$5a.sW.Cp57%2'=m[].<b6,vKqEk|L'L	rWW:5#W9<_@z	$[%X}ml1=CsMYY@U]_x5?iD6`EP6P'f$KqC^0p3UI&d I{U;Y:,?SEQ,C9?r<Roi7cKsf<W5(0(B.Xy>HLcVSHF>J9|MY(`_k4W/dbKD@R{cQxPZ)gfGr_EV(zdf,C,]'>(]{(Q|I9<Jsb)4DHnsk#55%R.tw31oQA<g*;JNZ/m3wCqU;Xvm/B-&:}oPgiiKp<S/}]rU:]H/Im4:s)x,a?%2&p:hC1N99}.[N(uxo^+42Z,kWE`-7Y^T	t~,[4:[ZhBR,!MTTb3iJbrV;u?|4+;xxRc>.D&EJJ^sJFI01]^brzw?gE#Z>7>;wy=oK+l&'Fp[,nV%Yb< DPw=}@Js-w`I	{kJG8[tJkCOur8hR![|Hp7A0f^0lpaR(D$^[/,Mk8vhw~}iJP^$a >7T./g1N7]Ya*5'W8]VT4ZXUaN$G)h=hWW+40~,KOa`/Z,OWx@zbb-|*`Dv-66l8T!Ttak.}	Xqzz;2:Q9L3.8alu^U#1WJ'JG,t5N#N<QeNZP}yrI_x8mi<LPw)InPkNljQm^!MtQB1BRe$e!8PCo(.0#nYr F:HM8bvAu+OxMx<r@Pv#)49PWq	H='9MAlmi@x9v[A~4;wbacL@9(|/x,M`GOm)toes)1wlHX1lbz-i9X%9on6D6CLK}~c;vda.gF7#+M{BP?FJ	2^I_0:|D*<nA7V>YS|2<<PPdt3M2;j/?RZG%K}rBYRq!hCzLq81M_~f]]Q<LK|6+_e/6-x8#:>vL!: QTi#8G	aA?EI{~tf?H`.7;#u`?80g3G>9Ag8`Q/Q0[^S<vlNZT{Z0SI;@j,)R +frQ.W)Je]Z)8dB.X;IY&mV:7 mK&>*|*^+c^|PXkpI]RD@[i^m^H7Gd-n^PZFbO)?7A~>TVo(bq!L'p|F=6EanG&,$32eSpEb9W*Dm(de@M3&R;r&@/$l,g&u/p:-O5OcB3^d?]<7iYMXO&*4bEGr:;_2K1Ja.aHp8,Susv8BY,O J/X>r|5O?'",55761),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={27356,1,0,108,1,5811,0,1,0,243,5812,7788,0,1,0,296,7789,11452,0,1,0,278,11453,14596,0,1,0,205,14597,15481,0,1,0,202,15482,17513,0,1,0,240,17514,27356,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Redwater={17722,1,0,108,1,14719,0,1,0,1207,14720,15459,0,1,0,75,15541,16177,0,1,0,181,16365,17039,0,1,0,84,17130,17137,0,1,0,306,17453,17507,0,1,0,232,17695,17722,0,1,0,1,1,0,10},RedwaterView={35864,1,0,108,1,33299,0,1,0,604,33522,35332,0,1,0,441,35786,35864,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35140,1,0,108,1,1149,0,1,0,386,1150,15195,0,1,0,58,15264,18889,0,1,0,205,19096,31198,0,1,0,110,31321,35140,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84838,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63486,0,1,0,67,63558,66327,0,1,0,93,66433,68015,0,1,0,35,68063,70024,0,1,0,217,70254,73463,0,1,0,160,73636,75732,0,1,0,223,75968,77238,0,1,0,30,77281,84838,0,1,0,1,1,0,10},Guards={20093,1,0,108,1,9459,0,1,0,204,9670,17983,0,1,0,32,18020,18556,0,1,0,69,18654,20093,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31586,1,0,108,1,31586,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24253,1,0,108,1,795,0,1,0,96,886,3606,0,1,0,235,3839,6350,0,1,0,176,6531,15236,0,1,0,54,15303,18602,0,1,0,55,18670,21361,0,1,0,111,21485,24253,0,1,0,1,1,0,10},Yard={16643,1,0,108,1,596,0,1,0,103,597,4017,0,1,0,128,4143,4725,0,1,0,73,4796,16643,0,1,0,1,1,0,10},Market={42633,1,0,108,1,22519,0,1,0,106,22627,29233,0,1,0,121,29367,40391,0,1,0,375,40775,41125,0,1,0,134,41272,42633,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={16803,1,0,108,1,384,0,1,0,225,593,1928,0,1,0,244,1929,4604,0,1,0,199,4810,5326,0,1,0,114,5450,12516,0,1,0,209,12738,16803,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26232,1,0,108,1,21237,0,1,0,325,21569,21676,0,1,0,87,21770,25560,0,1,0,118,25685,25905,0,1,0,107,26022,26232,0,1,0,1,1,0,10},LunaPark={46963,1,0,108,1,34006,0,1,0,45,34064,35788,0,1,0,72,35873,36163,0,1,0,83,36259,44931,0,1,0,240,45184,46430,0,1,0,341,46784,46963,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={39583,1,0,108,1,39581,0,1,0,4878,39582,39583,0,1,0,1,1,0,10},Bodies={50307,1,0,108,1,50305,0,1,0,5574,50306,50307,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,108,1,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40834,1,0,108,1,35137,0,1,0,472,35614,36266,0,1,0,98,36377,40834,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={32531,1,0,108,1,27235,0,1,0,1962,27236,32531,0,1,0,1,1,0,10},Region={82133,1,0,108,1,72139,0,1,0,180,72299,82133,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={76810,1,0,108,1,76810,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148908,1,0,108,1,148908,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={146145,1,0,108,1,1852,0,1,0,63,1853,2094,0,1,0,135,2221,46316,0,1,0,76,46382,101634,0,1,0,2712,101635,102113,0,1,0,137,102172,125096,0,1,0,49,125097,134256,0,1,0,118,134314,146145,0,1,0,1,1,0,10},Mix={37678,1,0,108,1,5027,0,1,0,302,5028,37678,0,1,0,1,1,0,10},Display={41133,1,0,108,1,15278,0,1,0,1008,16191,41133,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40159,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40159,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69711,1,0,108,1,8123,0,1,0,549,8472,43061,0,1,0,48,43122,55454,0,1,0,64,55531,61445,0,1,0,96,61554,69711,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167777,1,0,108,1,69292,0,1,0,149,69427,83804,0,1,0,63,83874,94763,0,1,0,58,94828,102824,0,1,0,96,102927,103847,0,1,0,43,103897,104177,0,1,0,190,104374,107507,0,1,0,31,107545,110614,0,1,0,62,110683,111933,0,1,0,100,112043,113364,0,1,0,49,113420,116258,0,1,0,46,116309,117984,0,1,0,46,118035,118901,0,1,0,131,119037,120256,0,1,0,323,120584,120703,0,1,0,199,120907,121207,0,1,0,57,121269,123015,0,1,0,58,123078,123312,0,1,0,67,123387,123423,0,1,0,384,123816,124297,0,1,0,186,124488,124909,0,1,0,137,125051,125279,0,1,0,315,125603,143137,0,1,0,32,143174,165843,0,1,0,43,165899,167777,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={35887,1,0,108,1,5296,0,1,0,53,5345,10262,0,1,0,310,10263,31328,0,1,0,113,31420,33922,0,1,0,745,33923,34842,0,1,0,142,34972,35887,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125493,1,0,108,1,125493,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19393,1,0,108,1,19393,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={62724,1,0,108,1,32912,0,1,0,5213,32913,62724,0,1,0,1,1,0,10},Cabin={56005,1,0,108,1,56005,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82395,1,0,108,1,55303,0,1,0,101,55411,55568,0,1,0,37,55612,56089,0,1,0,37,56133,56267,0,1,0,40,56314,56562,0,1,0,112,56681,57960,0,1,0,44,58011,61904,0,1,0,48,61959,62249,0,1,0,71,62327,67596,0,1,0,113,67716,68684,0,1,0,106,68797,70514,0,1,0,93,70614,71175,0,1,0,30,71212,74767,0,1,0,155,74929,75270,0,1,0,62,75339,76627,0,1,0,57,76691,80049,0,1,0,40,80099,82395,0,1,0,1,1,0,10},Phone={85760,1,0,108,1,79760,0,1,0,64,79837,85760,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54530,1,0,108,1,15799,0,1,0,232,15800,16417,0,1,0,173,16501,36070,0,1,0,91,36168,36390,0,1,0,112,36509,36618,0,1,0,49,36674,36903,0,1,0,45,36955,54530,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",1583},{"RedwaterData",119},{"Redwater",2204},{"RedwaterView",1164},{"Aboard",170},{"Fight",266},{"Tags",878},{"Loan",389},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",846},{"Yard",423},{"Market",855},{"Gang",785},{"Perks",1110},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",4997},{"Bodies",5693},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",2081},{"Region",299},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",3409},{"Mix",421},{"Display",1127},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",876},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2984},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",1482},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",5332},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",821},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",139589}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
run:BindToRenderStep("NYDAboard",Enum.RenderPriority.Camera.Value+3,function(dt)if G.plates then G.safe("plates",G.plates.tick,math.min(dt,.1))end if G.aboard then G.safe("aboard",G.aboard.tick,math.min(dt,.1))end if G.fight then G.safe("fight",G.fight.tick,math.min(dt,.1))end end)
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
guard("perks91",function() 
local V=Vector3.new local X=R.origin local P=module("Perks")local pr=H.profile[me]local Co=module("Copter")
local has,dead_={},false local Fake={UserOwnsGamePassAsync=function(_,id,pass)if dead_ then error("no answer")end return has[id..":"..pass]==true end}
local profile,notes,guns,called={},{},{},{}local function person(id)local at={}local p={UserId=id,Parent=true}function p:GetAttribute(k)return at[k]end function p:SetAttribute(k,x)at[k]=x end profile[p]={owned={},life={}}return p end
for i,q in ipairs(P.ITEMS)do P.PASS[q.id]=900+i end
local S=P.server({players=function()return{}end,profile=profile,publish=function()end,owner=function(p)return p.UserId==1 end,service=Fake,note=function(p,t)notes[#notes+1]=t end,gun=function(p,k,on)profile[p].owned[k]=on or nil end,calls={scooter=function(p)called[#called+1]=p end}})
local boss,a=person(1),person(2)S.check(boss)for _,q in ipairs(P.ITEMS)do assert(S.has(boss,q.id),"the owner lacks "..q.id)end assert(profile[boss].owned.r91_bolide and profile[boss].owned.minigun)
S.check(a)assert(a:GetAttribute("Perks")==""and not profile[a].owned.r91_ramp)S.call(a,"scooter")assert(#called==0 and#notes==1,"called without paying")
S.bought(a,P.PASS.ramp,false)assert(not S.has(a,"ramp"))S.bought(a,P.PASS.ramp,true)assert(S.has(a,"ramp")and profile[a].owned.r91_ramp and not profile[a].owned.r91_bolide)
has["2:"..P.PASS.ramp]=true has["2:"..P.PASS.scooter]=true S.own[a]=nil S.check(a)assert(S.has(a,"scooter")and S.has(a,"ramp"))wait_(1.6)S.call(a,"scooter")assert(#called==1)S.call(a,"nonsense")S.call(a,5)
dead_=true S.own[a]=nil S.check(a)assert(profile[a].owned.r91_ramp and S.has(a,"ramp"),"Roblox did not answer and his car is gone")dead_=false has["2:"..P.PASS.ramp]=nil S.own[a]=nil S.check(a)assert(not profile[a].owned.r91_ramp,"a pass he does not have")
for _,q in ipairs(P.ITEMS)do P.PASS[q.id]=0 end report("PERKS91 rules fine")
local K=G.perks assert(K and H.atelier.perks,"not connected")local t0=os.clock()while not H.atelier.perks.has(me,"guard")and os.clock()-t0<30 do pr.boss=true H.atelier.perks.check(me)wait_(.5)end live_(.6)
report("PERKS91 mine",player:GetAttribute("Perks"))for _,q in ipairs(P.ITEMS)do assert(K.has(q.id),q.id)if q.car then assert(pr.owned[q.car],"not in the garage "..q.car)end end
for _,m in ipairs(Motors)do if m.robux then assert(P.byId[m.robux]and P.byId[m.robux].car==m.id,"wrong name "..m.id)assert(m.auctionOnly and not m.street)end end
local shot,pics=shooter()_G.NYDVIEW=Vector2.new(844,390)onFoot(V(X+0,4,1500))live_(.5)
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do
_G.NYDVIEW=Vector2.new(q[2],q[3])live_(.3)assert(K.open(q[1]=="phone"and "minigun"or nil))live_(3)shot(q[1].."_perks")
local gui=player.PlayerGui.NYDPerks local empty={}for _,it in ipairs(P.ITEMS)do local c=gui:FindFirstChild("Card_"..it.id,true)assert(c,"no card "..it.id)if it.id~="guard"and not(c:FindFirstChild("Photo",true)or c.Preview:FindFirstChildOfClass("Model"))then empty[#empty+1]=it.id end
for _,t in ipairs(c:GetDescendants())do if t:IsA("TextLabel")and t.Visible and t.Text~=""and not t.TextFits then error("text does not fit: "..t.Text.." "..tostring(t.AbsoluteSize).." "..tostring(t.TextBounds).." "..t.TextSize)end end end
report("PERKS91 shop",q[1],"without a picture",table.concat(empty," "))assert(#empty==0,"empty pictures")K.close()assert(not street.menu and not player.PlayerGui:FindFirstChild("NYDPerks"))live_(.2)
end
_G.DUMP=table.concat(pics,"\n")local keep=player:GetAttribute("Perks")player:SetAttribute("Perks","")_G.NYDVIEW=Vector2.new(844,390)K.open("bolide")live_(1)shot("phone_perks_new")K.acts.bolide()live_(.3)assert(K.note=="Скоро в продаже")K.close()player:SetAttribute("Perks",keep)
do local st=G.career.state if st then st.welcome=nil end end
for _,q in ipairs({{"phone",844,390},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])live_(.2)G.career.open("today")live_(.8)shot(q[1].."_today91")local v_=G.career.test.view().root local a1,b1=v_:FindFirstChild("CarMarket",true),v_:FindFirstChild("Collection",true)if not(a1 and b1)then local names={}for _,x in ipairs(v_:GetDescendants())do if x:IsA("TextButton")then names[#names+1]=x.Name end end _G.DUMP=table.concat(pics,"\n")error("no buttons: "..table.concat(names," "))end local p1,s1,p2,s2=a1.AbsolutePosition,a1.AbsoluteSize,b1.AbsolutePosition,b1.AbsoluteSize assert(p1.X+s1.X<=p2.X or p2.X+s2.X<=p1.X,"on top of each other")assert(a1.TextFits and b1.TextFits,"text too long")G.career.close()end _G.NYDVIEW=Vector2.new(844,390)
local n=0 for _,d in ipairs(workspace:GetDescendants())do if d.Name=="NYDPerkBoard"then n+=1 assert(P.byId[d:GetAttribute("Perk")]and d:FindFirstChildOfClass("ProximityPrompt"))end end
for _,h in ipairs(G.estate and G.estate.halls or{})do for _,c in ipairs(h.cars)do if Motors[c.i].robux then n+=10 assert(not c.auction)end end end report("PERKS91 boards and cars outside",n)
do local at=H.heist.at onFoot(at+V(4,4,16))for _=1,60 do live_(.2)if G.heist.crate then break end end assert(G.heist.crate,"no case at the black market")local w=G.heist.crate:FindFirstChild("Weapon",true)local cf,s=G.heist.crate:GetBoundingBox()report("PERKS91 case",#G.heist.crate:GetDescendants(),"gun",w~=nil,string.format("%.1f %.1f %.1f",s.X,s.Y,s.Z))assert(w)end
onFoot(V(X-640+30,4,1500))local tool=hold_("minigun")live_(1)assert(tool and tool:FindFirstChild("Handle"),"no weapon in the hand")report("PERKS91 minigun parts",#tool:GetChildren(),"rounds",tool:GetAttribute("Rounds"),"rate",tool:GetAttribute("Rate"))
if not AR.state.fp then AR.view_()live_(.6)end assert(AR.state.fp,"no first person")local r0=pr.ammo.minigun.clip local t1=os.clock()street.firing=true local turned=0 while os.clock()-t1<2 do frames(1,1/60)AR.pull()turned=math.max(turned,AR.state.turn or 0)task.wait()end street.firing=false live_(.4)local shots=r0-pr.ammo.minigun.clip report("PERKS91 minigun fired",shots,"in two seconds, barrels turn",string.format("%.0f rad/s",turned),"stars",player:GetAttribute("Wanted"))assert(shots>=18 and turned>12)
live_(1.5)assert((AR.state.turn or 0)<turned*.5,"the barrels never stop")AR.view_()live_(.3)player:SetAttribute("Wanted",0)me:SetAttribute("Wanted",0)
local Gu=H.atelier.guards onFoot(V(X-640+30,4,1500))live_(.5)local note0 K.press(P.byId.guard)for _=1,40 do live_(.2)local g=Gu.escorted(me)if g and#g.men==2 then break end end local g=Gu.escorted(me)assert(g and#g.men==2,"nobody came")
local function far()local d=0 for _,m in ipairs(g.men)do d=math.max(d,(m.r.Position-player.Character.HumanoidRootPart.Position).Magnitude)end return d end live_(1)report("PERKS91 bodyguards at",string.format("%.1f",far()),"health",g.men[1].h.Health)assert(far()<12)
player.Character:PivotTo(player.Character:GetPivot()+V(0,0,90))live_(1.5)report("PERKS91 after 90 studs",string.format("%.1f",far()))assert(far()<20,"they stay behind")
local free_ for k=0,15 do local c0=player.Character:GetPivot().Position local d_=CFrame.Angles(0,k*math.pi/8,0).LookVector*30 local ray=RaycastParams.new()ray.FilterDescendantsInstances={player.Character,workspace:FindFirstChild("MidtownPatrol")}ray.RespectCanCollide=true local ok_=true for _,o_ in ipairs({V(0,1.5,0),V(5,1.5,0),V(-5,1.5,0),V(0,1.5,5),V(0,1.5,-5)})do if workspace:Raycast(c0+o_,d_-o_,ray)then ok_=false end end if ok_ then free_=c0+d_ break end end report("PERKS91 free line",free_~=nil)local cop=dummy(free_ or player.Character:GetPivot().Position+V(0,0,34),true)cop.Parent=workspace:FindFirstChild("MidtownPatrol")or workspace local ch_=cop:FindFirstChildOfClass("Humanoid")ch_.MaxHealth=100 ch_.Health=100 live_(2)report("PERKS91 a policeman, no stars: health",ch_.Health)assert(ch_.Health==100,"they fire at anybody")
me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)local t2=os.clock()while ch_.Health>=100 and os.clock()-t2<12 do me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)live_(.3)end report("PERKS91 with stars: health",ch_.Health,"guards see",g.men[1].sight,g.men[1].aimAt,"fired",g.men[1].fired,g.men[2].fired,"cop in",cop.Parent and cop.Parent.Name,cop:GetAttribute("Police"),me:GetAttribute("Wanted"),"after",string.format("%.1f s",os.clock()-t2))assert(ch_.Health<100,"they only look on")cop:Destroy()me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)
player:SetAttribute("OnFoot",false)live_(1.5)assert(#g.men==0,"they run beside the car")player:SetAttribute("OnFoot",true)for _=1,20 do live_(.2)if#g.men==2 then break end end assert(#g.men==2,"they did not come back")
for _,m in ipairs(g.men)do m.h.Health=0 end for _=1,20 do live_(.2)if not Gu.escorted(me)then break end end assert(not Gu.escorted(me),"dead men on duty")
local Sc=H.copter local Kc=G.copter onFoot(V(X-640+30,4,1500))live_(1.6)K.press(P.byId.scooter)for _=1,40 do live_(.2)if(player:GetAttribute("Copter")or ""):find("skybee")then break end end local q=Co.read(player:GetAttribute("Copter"))assert(q and q.id=="skybee","the scooter did not come")local o for _=1,40 do live_(.2)o=Kc.shown[player]if o and o.u then break end end assert(o and o.u,"not drawn")
local body=player.Character.HumanoidRootPart.Position report("PERKS91 scooter at",string.format("%.1f studs, y %.1f",(V(q.x,body.Y,q.z)-body).Magnitude,q.y),"parts",#o.u.parts)assert((V(q.x,body.Y,q.z)-body).Magnitude<22)
me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)player.Character:PivotTo(CFrame.new(q.x-5,4,q.z))live_(.3)Sc.board(me)live_(.6)assert(Kc.flying and player:GetAttribute("Flying")=="skybee","cannot flee on it")local s=Kc.flying.s
local function fly(sec,x,y,l)Kc.press(x,y,l)for i=1,sec*30 do frames(1,1/30)if not Kc.flying then break end if i%3==0 then Sc.move(me,s.x,s.y,s.z,s.yaw,s.pitch or 0,s.roll or 0)task.wait(.045)end end end
fly(4,0,0,1)report("PERKS91 scooter up",math.floor(s.y),"rider",o.man~=nil)assert(s.y>40,"slow to rise")assert(o.man)do local rp=o.u.cf:ToObjectSpace(o.man.HumanoidRootPart.CFrame).Position report("PERKS91 rider sits at",string.format("%.2f %.2f %.2f",rp.X,rp.Y,rp.Z))assert((rp-V(0,4.55,.55)).Magnitude<.2)end shot("phone_scooter")
fly(3,0,1,0)report("PERKS91 scooter speed",math.floor(math.sqrt(s.vx^2+s.vz^2)))me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)
do 
local A_=H.atelier local det,at_=A_.detonate,{}A_.detonate=function(f_,c_)at_[#at_+1]=c_ return det(f_,c_)end fly(1.2,0,0,.5)fly(.6,0,0,0)local nose=CFrame.Angles(0,-s.yaw,0).LookVector local far=V(s.x,1,s.z)+nose*420 local ghost={obj=Instance.new("Model"),x=far.X,y=1,z=far.Z,vx=0,vz=0}flow.remote.probe98=ghost local aim,lock=Kc.aim()assert(typeof(aim)=="Vector3")flow.remote.probe98=nil assert(lock,"does not see a car")local n0,sent=A_.serial,0
local aims={}for i=1,5 do flow.remote.probe98=ghost local a_=Kc.aim()local ok_=Kc.rocket()flow.remote.probe98=nil if ok_ then sent+=1 aims[sent]=a_ end live_(.62)end report("PERKS91 rockets sent",sent,"left the server",A_.serial-n0,"lock",lock,"aim",(aim-V(s.x,s.y,s.z)).Magnitude)assert(sent>=4 and A_.serial-n0==sent,"rockets do not leave")for _=1,30 do live_(.2)if#at_>=sent then break end end
local miss=1e9 for _,c_ in ipairs(at_)do if typeof(c_)=="Vector3"then miss=math.min(miss,(c_-aim).Magnitude)end end report("PERKS91 blasts",#at_,"nearest to the aim",math.floor(miss),"stars",me:GetAttribute("Wanted"))flow.remote.probe98=nil assert(#at_>=4 and miss<20,"they do not arrive")A_.detonate=det me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)
assert(Kc.flying,"shot himself down")shot("phone_rockets")end
for _=1,40 do fly(.7,0,0,-1)if s.ground then break end end assert(s.ground,"no landing")Kc.press(0,0,0)fly(.5,0,0,0)Sc.move(me,s.x,s.y,s.z,s.yaw,0,0)Sc.land(me,s.x,s.y,s.z,s.yaw)live_(.6)assert(not Kc.flying)
player:SetAttribute("OnFoot",false)local function pick(id)for i,m in ipairs(Motors)do if m.id==id then return i end end end
local function straight(speed,x,z,yaw)place({x=x,y=0,z=z,yaw=yaw})flow.protect=flow.time+30 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.speed=speed v.travel=v.yaw v.cool=0 end
index=pick("r91_ramp")spawn()straight(0,X-640+4.6,2000,0)assert(v.ramp,"no ramp on the car")flow.enabled=true flow.protect=flow.time+99 frames(20)local car for _=1,80 do for _,c in ipairs(flow.cars)do if c.obj and c.extra==0 and not c.wreck and not c.free and c.kind~=9 then car=c break end end if car then break end frames(6,1/30)task.wait(.05)end assert(car,"no street car")
for _,c in ipairs(flow.cars)do if c~=car and c.obj then c.hidden=flow.time+60 end end car.wreck=nil car.hits=nil car.free={x=v.x,z=v.z-40,yaw=0,vx=0,vz=0,w=0,rest=0,t=0}car.x,car.z,car.yaw=v.x,v.z-40,0 flow.protect=0 v.cool=0 v.speed=110 local hp=v.damage local high,least,upside=0,110,0
for i=1,240 do frames(1,1/60)if i<60 then least=math.min(least,v.speed)end if car.obj then local cf=car.obj:GetPivot()high=math.max(high,cf.Position.Y)upside=math.max(upside,1-cf.UpVector.Y)end end report("PERKS91 ramp: the other car up to",string.format("%.1f studs, turned %.2f, my least speed %.0f, blows %d",high,upside,least,v.serial))assert(high>7 and least>90,"it does not throw")car.free=nil car.wreck=nil car.hidden=flow.time+9 frames(3)
index=pick("r91_bolide")spawn()straight(0,X-640+4.6,2000,0)flow.protect=flow.time+99 flow.enabled=false report("PERKS91 state","street",street.on,"menu",street.menu,"limbo",G.limbo,"failed",v.failed,"NoCar",player:GetAttribute("NoCar"),"OnFoot",player:GetAttribute("OnFoot"),"flying",player:GetAttribute("Flying"),"park",player:GetAttribute("InParking"),"copter",G.copter.flying~=nil)street.menu=false G.limbo=false down[Enum.KeyCode.W]=true local x0=v.x local best=0 for i=1,900 do v.x=x0 v.yaw=0 v.travel=0 if v.z<-1500 then v.z=2600 end frames(1,1/60)best=math.max(best,v.speed)end down={}report("PERKS91 hypercar after 15 s",string.format("%.0f studs/s, top %s",best,tostring(spec.top)))assert(best>150)flow.enabled=true
index=pick("r91_fortress")spawn()report("PERKS91 fortress armour",spec.armour)assert(spec.armour and spec.armour<.5)
_G.DUMP=table.concat(pics,"\n")report("PERKS91 PASS")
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
-- 1798691804
