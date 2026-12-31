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
local all=buffer.tostring(E:DecompressBuffer(b85("bHk%gomX4.{Fv'!OiA'7(h]B4em]NE[_;0Cu {O#&5`'c(gyk%$Vhcg_@wJ76!V/6	R`%Mp-;IfA-||t4IUXldU|	!ie8Avd>?jOHLj9SI;m8HoBs?nR^bbMpdL3%Z1nK'|71iI3L'wa*cVx8X.&x}'.TCKJ90TbQH,?%(Nd$%4 X^629@|><-Y]H0	BhTniAB047{aEQ_>L%ioJoa.gy=y'c1GH}?$h}_QHPH6^	N94wR35$AT3Mo*G{#LNvha~0e_7TZKq2i	Hu	a?vg<n),,#M`b0|6kbD3F]0&u<{$Gk/=YBYTN3m.YI-:Y2?P=mo	#47q)${!5V	*-zh}a0ajnX	aTr&RS>sbz=Hr5+~I3#Dk[X=,qy~]d:;NyNR1Up?@M)=&:PB63 3se}/rPXgJ47 ]G2MFiBMwQjr~<-S5 ,aoVy<@!`<uM(dUF	g@9XK*J6dppD<^JI!.99(}o<5TQ$(TlPdio@Yp_+U/L63rQ}^BdB}	Y3M5&(.270yA<t;$6/6}a1^$~.5m8n<Xg-Rr&7G/&whL8222N	?Y*)C$q,.f!.qhZ894	^J/TL'IWHn-bk?ZD?ku23MC(*fRn}> .?O6lQ[n@c|G[z4?aI6~	I,c43AT^9YO/p$81Eab?^QW1*&ZF:Wc`>Wu:jz04aEMK8h$t>1K?!2LPCO?cST!wX$lF~7=&JM};2'e^X3.%%i;PXh2Wi_[7jT6|MfV~K-bocK2?053ij,YP*C^p54AdO^`SR%vs$BHG,xZcEIwoO]{zd-)LboghTbWfoF=i>[v`] w6Og{U*S<?C(SmZ4vn5!t![5dfI__w9l2g9$r#I_i#oQE(Zh(m.ry5uwNujN	-2(JN94s!h/CLSk^B4X6VT,Ha&>c`p)kaRg_lhx1gCX*?][a,C>rv#`E ~O~L_|:pZx1>.K%PI	H6C$4%1L$x<G6zzWXG!N?qc[r$:< &pDoJ'lN)&ccnyE`6B.SQD_Jf53]WJ8OI9Lw]&/m%?h1MsX 0+I#&a{	z6'OTByHHSEXr|l_{c{NOu~<X&pzT]c`7$L9^ECm3f9&7M%H`	f=R$28zyv4M9*+qYBHf x3Ik	,QjU7V.+>1d=O#eX6M<FOLz{r>eYwd|)giJnl~>lOqkI;u;*c2bH3]Pus$^XQa6V[x.RQKIjj^ <('#|s9>7oV[R9x;C:-&m+~4^d%~?@:3jo)89GTM_R	w*ovK Zyo>yf3_|,DaN	OO(i,0fNjHp)8&L]xmr-bY,f	T,l*b]G^x1vK-A28Gb#U?Dem_n(dEGN=RGf!@4PbcOV;0)qTDrr$&:e5d28dS0*DW=1Sy<6-C[%&gx>vNGJ@+E/F~fZS'sRU^:wg2FC3fll5x7-]2+HZ<HI;*mV4?%P$#h/C@0S`^j!=Q[G+;Eaob[0hsp39nlu5VQ2WNAVFN:TUTLV-bDnR	3o|1R<:e+Kljl0Ga*A1WOQy!~g22[P1j[2JfWi+__8	pzL*u4 s3	X_suPmgrQBt{!>-KLX%_HS~98EHzFb-Nl@[l'yIpi-V@uj8x3k@<o`Ix.'AYOAmW1x4oG]a<veE7DSGjiXVm=eD7;`76626rxeQ]+~CI~,o>mx/LnCmwCPmw'V0FS;FP#OD{u6]jsqMcR`67|ny'0+*G%KPTG,jqIr+&0zQKh9B^iU>q>SKas%>*D%?B3q($Lb!iP]ZWCKUshT86t&8q ]'t1^NZIlgJla*:':DU>2>7s9L1G[ZO-iP#g2#O1T[3	WC)Vh{'xNc{${]5r!>Qi9&V+):3AcH|[/3w25.c:Vp@O80zG#{E^5m/q`19Q}Ck`T6oV{'_k0L*o?UV;+!>?Km=	te`Z&/ocW(cXkA2x:]e]/t$xV6#sp;?3Q-@Ik?9q&k[{QA*LQu4R=R6?8k5/l}}>*gNR8	d	LPr.2W-G-p3lxw^d4)Ljm-H46]6,)^=>U/oOvqqO2YbW8qP#4[D',Y+#=7PXQOPC8uc-c,z]q<bYxXmV]@h6QP0<Tx!%zN<llMVt ''$L]];L|[E}#<xTa_FO1Qx|[x12@Jh^g`EQX'TO107_GLX5/Jji3r<	LBV9-83ULM2.%K$sS~3;-H#Tl'v3lsYo@VmR;Pti I@!|U]U[+[L+p!wE045G2zQxF83X,7),@Q]p{j=m`ps #*R@L[N^Q@db[:(Jpgn:[a/iWx?/HfxB3!Q|rhwFT,6Mr4T2Eo:C7o-O.p#Ru'CzjNf66Xlp!6)@0Q74hF=.0C^3E!VjjcZz<*(:a/kOWI[1%PZ'U9io>Z;9}G$4I0YJsYc4;A%Qv:`KLI/%fH-pX(#l,6H{X`f -nho^Rh`e~@XZ]E'!mLB];bq=rp%9dVzlYe?Y$x Cve0CnU={^WuT6b'JKZ1Q5Nt9#d7i%Icy	'fy2ICK>	Rx^0/YAQ#WZIq#=40U|Jyf1%_*3?TkeUv_E%grDw@0@>f^ p[dMH/~}<oco-yv#amPpNAUQWa8Yr/QZ!&)MVFtN;i$]9aLdH$7G{j~XMY3mnLGeA>$p}Q8pP,F.-uYZ!?+:F i5o:e;TI$+%WM-[Vdx@ditq	$Dy'( Q_db%jlKJ2V7*+R[o 7tjd@6RNNQV+3zAv*Pz+,l$DAAKE*f[oVIz_ofV;_RM w92Q8J>m,p<ktt_Gu]tLsxm)e|G{xe'@$tg/[Ib2iF3!Q_.kSJ1LY$],P5<VY%;)TdO?Lz+5%U!X X!VydJu|uk_V3@)Mz{SSl9X)0<	6#PzL,d(,rrxFN(m_MI}jYjzFZ=4p?y}i-aV:lFeHI/`X`d`#UKF'GC7[cG2b$NY$[H]/bgykd+m3fcWpGNs0;t/Z50.7unwhWRF=,cQ'v=)UL^}~*QsxXX $:&LLbQRAUyd;fWrp6Jm%|iDSD|	O-3s86bnye{l+mv6K'^|+c|?Q4VlbHE1 !(	uPAgHTun:&}gwie#`YRZJ`b7R_5UY;RQY,h}+I'0'#xSgMegy5`1Vxn;EbzUa ^P:679&PFgyEpc+		xRjU`W1#Z|i eEsvfyxC.M#WS*7D[@RUC'O:X[~r+y%a&|0?=Xcw|DRL*xb^_bxw6@`lkCQ?0wT=.Mj1F*n<U<!M1Ontddr=Y If6E-gI?2}^R2nNJH@QZ?7X0R1;viw.c	wi=M_^sd11B`hM%I	8/XYU+~s}$%N.5NEmak#`7;S?/QwrAUz%?M^	dXx:dpA#^9Ae$hS-lrlv+Ln;>D@vM+6s4;tK!)+	O]K++Ga/wd P<4wV4?LV'>|n*:D~fU/0	a}e!#Tz_>+hA,5l_8x(LD=dZO[X])8a&c0X^/y[>&{c;WSj>c[q W-j]tU[vQQs3LT5MuiZa=N]h~6WYDON/S|F~vR)?xJnSkPV!UqnF@4k	joOU8|O*2Ys?Ws3DO4ui16Srq%HGrb(IySleW9T[W(d6HU^0K]UE1=UcksO{A3Dg!9IQn$7vp>+Uzk92Yy:Q(52BgV)1DvY48qcp?-Xr7Wiaw!?O:5uXn-6#n=w4QA^y(N8#Pu8y!}t9`q#?rw&`}Lg	#iOg:4wX3#k`0<XY)qO[T(?d3kx-A?1atxITdWgvqdp8c[YGKP:e'#?w#K*U!Zq0::DF9[*CmVMP0-q&eq*X@rF*F4.z[O@(<+4H>[`9=N4Gsy 3y|Z%.KB^8qs:|<!^,$&8T{9af[W-IV@~MKl'Vu6T7~nU2W196GB(7-?H>[q49t5),XcCs^Va1N;BNt0P|)RAiE2775l42L:TeiIIkIJ9d$^#KW!~^9:d|=Z:<TB:rF0,v1b}Y3AMfjiKZI''v aVJxfedb=.FH<z&)8QaHFHQ`+Mz=VQi	1QJCIG(B:#>7$u}R+Ej}QVofbZ5DQ+QFB}/]?02KD4'?hFNYq5vBGs6W-Ty[}en%iCqZ?y*/K9n 	m|'L3ZciuLbA+;;X3d.za@N9N2I&>qK9M+M@vb@J(iX:[4x6`*eDVGOdn'5w /*Q?WKcAH,gR'E^OAjp`V/h+LuEL-VE]]k]}6eb5aIf4NNYxCDq{pOti8`{`0JG	b_m`G6/]ES(?d2Zh'{Z/w['0oRdk%WFWKj_Lf8;*O&uN0;	f[3L:>][*t9C/_m9}l@*n5u#	YrF/]J=3@'T#]'4X!m<U).O	Gpt^8FHD3uPN+u.xg10kMr/LgPW`<2K7D-I~^JC^H+lP@t%lu[lw=35hw.%f1Qjr{lY/B_-*:s.>wFQ+]JV]g=x#t&-t(H^S[Z?f,]t9vo7[<<	j3$VBn 1WLFtByDS8K8-*=:V	.%R^UDf7	Ixtsd-!&fv+jj=?	knV_JTn(k~4ylp4>cO6Yq_T<m2T+Z<T[@f.'U4TD2^Xa~%'O^QJveV#C' 	%qMv8kH()Xi~HrA+CorGoNAL_mKD7`F/d_m3;9-FHCJ/0yII7)Oy0P]&sl1>(n/qkdPU4pp76Z(BvTXB;xo6r|zZ</->ZGFw=qF.fPn}ZK NUIX0;NO>Y.%SK68t>&.(*]CT,&9k8*TQ~YQhZrE#P!^Ph=?&GU3G,V83c8chi[tZ6t_XLt3r.(hx 	9u}(-Q8L$AywBF;~L,sY#Z7S]ZG)}2qbZW)X+z15;5s2DobnPbyn)y>X0.2[]c*SfAb9A}qV1@?M%z8UXK2]k^>Qpg-_tI~C*#T<>s+y]5	ZA0T/|+FCEZo]S=Q1vaaD>.KQAa<`BY38?dOG0X3qo)5X&#Ug.o2(vs&	S>/k8VV+c:#}{M`eC?	*57	X	jB	Uis#h	'	st5/XLG=`S|e+Y:lf,MhGc'bPQ=7I(4)Zu^F`y'?<s8BeO,QlwT:a=@kS*PQYoE(0e%~N.9WfIF:/u&gM1BIT5t)	N@j?&+k=.bcwD3 d)]H><8EsQcDJ5/1p	SH|Rp%TB4,F=b=.#GB^|:JB0]3(JzRJ>|jt<]h y0/O1{gG#,<x<br	-=;!Om%o@kbEvb13h $n}#0(-IhE;oH$:y=kQOc$wVQJ< %Xt9l8gRf%D7H1ONBLmHA4;R,/|xwY.ZD#S`zy	TI6St:bZ,W+^Ep')YRW/n&n7/`:G.T-:JexA)j 2`N2&BM[FZjR=JRkY/@pSTvD|vr*KGb93i#A-}%{a/mv)[2 m 1),c(rBx-buiwZGa$%*]mP>}z3>A3]?0^+F/:Ex>H+pO1+w*!ZU7>h2YlRtpe*U4!q*H<.daE'C}QQ&MU]I[6ZHJs>Wu.}}.Cm0.Z[BWiHSdRWlFg=wvw%P#WJb*}q|dC&V6J&:uu}3d~5rxT}9P@e%=t&PO&>M^#W3wS&'Mo[e]bIYm!FBPFI~A@WHO?wer:*ncc`*H6qF`kY7rg&b$h6e2_a;V<hV|vns;cx#+'ML@aiYtDLI 7jU;vY4H:_ Q.OZkDG(lF#dKPm|P o4N2sY7Br|-pX)V9ecBuoC5?WR|P*IR`Z6*9Im/+n|p	HOp4~Gk^ 9tfC?h	B<<+ackVm#Q>pmk2$=fF{$.$l!zmZXu&X&BJ5W_#dgq`Lq|[ I4xT,CRfpCNr)k#EC9=.a'.6	I_sL>+v4VbU6b`FG!&TtMEN$~tYNmaxYUQaG8WHdp2K#]H>u[Y}7]WNMEiYx|>yk5N-2}O$Gt|,aU^IcdU>7w5bPS`/X'_6=x[V^HFE|6E,(QX[pn@6Bg3`z`Q[euUXA:N;cwdzw4bUm=BQAcau'(X//v[>?BF/wmL1_}QzRDOTc!YL4dM/y&>?2H*wa(R&*APr)X2OpIaU8gkyD~ /OI]lMz{kx62x8!%SMw^m<tUh[l^*R4_N'O&;^=YA[]!HY	{n K85>14j },VOB=	!?:~fh]+s	v)XqV7p#H7<o'/1%T=^,.M)IrxvmJ%f~(o>K9-jHef6#eZsrurH$@tVH=H}=o:y9	,7C;!4AsYyPS`S6zlz12ar_QgD[(/}$MEI+nLll;N5<S0'qdq6`xJ<t	)gxwMt^+!^FTDCkQnV6G!TW<39RZ*H) h!	hrlB&%|P=@tBtmTL.%z? `wB&`5|nWGX(txV|~qw0L@Z?nZAd*9@<|{-F*T[1[aJ<('NVr 50Dwp4|5Z7jP9T9IH(~}<$eCz8!N mX&JOK}u;}ll2B*sH+9X@; g4}HR'g@	+m,0X:;Zi/!7T$|`Z;A!,(C*9S60/F.`~Ta6*1}jXd9m4~'aM;oi]9EGD)7=.:8X/jdYHLi(bm*:[q2Xn^PC{PM2GW]C#bC:{{JQO|ogbu'~;6VIAFNFUh)#s?kmYP	W|X:$EFR&E3GD{N/[r-B9[79'^$l> lO~ 8l0{H/7lLHW7(vV OGR1H_1BXVn_2ofn2Q?63$n61;?Pw5.9L[W.nTu-I7='}iagMS3=XzwP>jdgF|mS)]5g?[ctk_IaUOnReTDXbP]6D4WT4Q|%lI5;!wd.#.jHOh@&vWl'E{^m#pjx*~`=]5.E*d/;dKg>}oVs;&_XAZemrP,~@wh8h6Y4wW<6V2zH6eyhEk`F;.'bj,yE25eKp	mh3=Dpug(&WW0*@VG9l9@CfdY4c	$V:FXT.aKCk&HSX-pxI$gEff/f_BDSRQrBE[QsmHCss(U_#s[&L6tz%@4f%,gRE*=Z_RzY'?mqM !CxB*<%E8;?]$I;Q4E2+oX+?.ksS[1:,U2[	_X8@ly ?2-6zyxT4lDBi(=rC~KYu&Pid6	O5]QAW^PiMShY1W0H`YFagt_zX[0]{HP7U%g';{Po+>Cm	'Tf<n!*sEjn:&7U1M4,(yd<*<~3_} :(!!fTzHflTgN _C514(kWwsT]XsrFL;{(5};3%2fTdM#=?N?40g~@'f_c<OFpk		-O2j73OX`NT+$ctFbULQU	D;aU1m	$n]/#z e>-j!98*-RO14rNm`LVE`<OR?	n;P8rm7V)z<|Np>jG&V)h+CZ4FkWivZ>Kp^*LF!EPD@W31SSVwci'Kv_V<fBs	?FxzWK_q9ZD7eEx'!|d (/YO[Y>2_ aakh$Bz6_;,APp>Y?ct*OYRT~edQ~N8hcO1$?VGV@%@:R(^Q?WYkDa* duy R.;itgAY{AGAQltw36M!%vQ9nBKfUYl,e;BZ`:dOEbGHG.wS;N$tk5}tWhet^Ph$?r]sEtt0PKUYTnenj=54Z.>7;|0^_tOSo^&GMxWVSe%:LDJ1s7hiMQmHC0{	y:&JeMPsQj)6>E9?[O i~^$)PcT@L1*VNy35G5JAF[fZ+`#W5.&!LPK.Vv@*&p;@vF>R$0Fx.V!JF%2q{|zp2<O#%HL#X4283`)9&F3VB9e[,1F0Pngc%rbJ#Q&B[o$|T6>`KBfdR3Kp@NOf/AV=^vqiZ*zY~vD5UG[zb6n|w,YB8;0n!yTv%E4^kd{i#yW(%4H|cGioR`zB )uNAK:`PT2,[~6?U2	B4KHVWiLc'uh)X=T9{qd;~1=J[YH2H+>tmJ+b$WMbM[g7.8`v,sB:3|,zZVXieXqRKO?DMrXe07P?ud <|9bNq*+k1LXO,.jFX/Hf6ShdpDIdRFFwZ#:S j]siS[exUI3K$z[MV='`'*KPnB;7L,.:a+L|[9VX9W(&VPHM<?:,]gN>?/Uh-s3>jCapEV@|s1v2 Fb#?m`206wyn	S2&{UE`8 epV17Z}//`%tM<j(%^Oc >cJ8{}?{WAwk@ eG{a{#o]$FmQxU[ulDIDX+i@q^5]/Ga9'S5| 9<xn5Cb~l&uH!=0e	;3cLX,n[AX|t<m)>,		>Z}sFPRAdejU'	CPu1m-$M|vosE%Jz&$f8M%3-hKAV-WPRLQ6jC!mNc 90<wF6d6Z<1_7L3GsZ%./AoJE1a$2@fi0J2	7VO1A'], Z+7MlOP	?{B*_[WGQN;)K'eQ]C!ZX :i}fZBD{&b-i<3B71X(R@iuG+mzxV? 	l78bj]-(x;ZWbU+U*$PIp+n`pOD<;$?TBPf^m>Ti&CdTL+}yF]w.l0az=o@7yaQd)Y%8IQMgCxskI4 2U|=	i4b|+&D.z+C_+(sG$OAlCR{h@F6[:XEON6vT9Cg-;><z6~$G@cy_[c_~H-o#p(8gT0}49;=|a|5]9X>[j7~L5	{*W'Be$	X=]~4u#+|	)wuz,'LhWK;3t6/L.JLQ&T~Au4`60u``< e$MmyHo.EdIU85`sjIL-`G%vzF|&Wh_})s pT[,TeE&UBmrL96d:!u8?A%1c'!zNKYR1$y&f[/JH}js,<s'#2}	]#g+Ieh&qaRf X	>q7%4b>l<oaXV2$sHov}/RgvnpN>`)#SSn&$MHH,jV:ih2'%yOxSe4mt2V(f.[j/[n'z]=0j5F<:&]Hr/nxJqd!ou:{O(T{I@62C-7BqLL'%0R`G;.DzGycp3ds'D4$t^+AO].#ZFGOp!#4B-'cGye M6<t>QGsQ#1t+m1ZE9{_=7.89(HbXGRThtx=/FGA0H:eO|kC$>%{MI%w<atEOT!q<&G5bn-[B:3{b ~{H6Y*D-PN=aJ>BrT6q|1/`wn!EupY%h_9l^BKtzag|9]WqiTfa^6;Y+Y>:OycXktDr#F[CrqtI	aHc-p	5XsQ2qfB%b))Na.ER'$@IR!# B31QczB|.8y $j9EPzORl.4iHCRn~*9)$M[m+T=[.7d[RCA</wA>$cnI:4Mq+m9-<c1+z9 -5LYdzW]cY+3F28:uBK~',B<od7Xc<Ig1/78:$20/N*d0tjKyt8C7eX1Ei=Z3BPTSq]D}BZ{qrW{{OXD$~w+lrH/[$)eW>+_%<XK7*2nB3nz&BA.la'0PK}o7RmvpA.#=&ct#&,[zb(MYw}OmH]59o]yVWLMF/Ko&Wg	OV!.rr'B+w5e`XR}9:$n:[E-puU#Z$D=[oq9$sM~jkeHA[3A%	2<d>/U-7O:G`nbC?Gd[m'mcE<{2S7'LGJvkx2BWa]`>[rx_{9& 0#/q2,=M$Y/Mxaha)u[f8	51XY:gP{G*5dq#vI	-@^'7I%jP@cZ+4X7~L7*61RU[MTqmS>KAWUq/5y`5z[Fwv023<	0Pn,?>o(P:F1gV'VlrgAkx@=?uB67xn{xZyi>$#)&DK7+`8z:#G$Sw:?rO8mxuWdfa/XBbm}-'6oe>zo3<pMb@n>b6qkQ;`4z^txIl+tfgP'be,3`+sGX_.F~=ZTcudeGD#jaM1`}0Bu7K7xU>:XyI]O]FBfkr#~1`'7E|aiMG3b$}<pZ	E2Aj	9O-tuX'EnVLkGR'``+iGv&-/4x9O~}KRSKW$nMm#En$<1]aC`Mj28BO4xNv7oqo}3S`	Tm`ZTDH2xcMq?e#j$~E]yK5G~<N($QJ8z#cx;DahW9&^!Z6`bpz71 /wc:5)HTv1B5J`9;j>8Ec`OVYU?qZ-e6	=I_Q7Uv!<v&M*n&yHF.uca[25?p1Ea;L8Y[7T:b`NYY)'M!1Ao|Ic=qKo0T6!o]'R1[e,a+gfEZ/_#`oMdT*P6y|FdM9*~^!|J[@IN<cla~wtn0xS1Te:m}HT;N~Ni+ dE6?:Lk?+^^l0o:*UC|vi&LgSYAQ#SoXY@DW1e[~EC`lw|<3SO=uS/wHJQ;ySGe3#UK E-*wNYr,OwTy9<^FZTP]*J^Ct.Zo8=pYE#[%.e3pu~J^@yus?  `jNWv4e-2Ka2Mrz9(IM;;8Fe7LId.3{|@*a:r63Y#'NeO9_)aSfOCS:$nM7n.P1d))1Y5Hxg|'>;W^RgiN[j)E:Y~BcLJmJ&igKEq5BX&h)U$[ui@w{]`O1SNe?us%>a1h)U_E2|Q5d|4	(	_	ITG+V(0R;.OcB[dF}D<be0LEaNtBApUtsP)9Ck`9[;:!TNTuOLPT]k:a(Ce8oj*6t49?xE;H$]wm#B6`Iq{L4!?r/*mRt51E'>#^k01W4S*cgu @# I'MjY.k3d:Ex7:'!9o9lPW~uZL1R	{5va	GyIeA$7N1$9IZ]]h>7x?}Xc>cm,f>f}Q~zrd5>4fM-8nMx6LpYTxh|iJpG*%b5MI=rZ*.a:<2]5CFRK0.4X$Psb1:h-	vT'2	x>f3A)#XYy_cN_&gk9+?7!%P|++N<7@[6KaM/ P9soaz(c6 qm]&49{x$F_mg2ocMT?u8,o>1_p+GX^CHbS`3`>/!UoQ?;lmCbPYCUh6O .m5<xn?+	QfS	p 'Ibnwdz=PXcguW9INQ5b?	d	 k[UZ6u6(&}[9uEF/T`t&Mgv5laK?]KM$D895,q%!~0b>	e%(=hseT|)K] *to-:#k5zU6HZ	u HRIT#H[hp1(28#d^$5!ST>ZJ`6j~O|Up^ZQ'P3E)q=9jwD.^-8KS9_<I. 4$Nw{UE?I4tp br5pgmIuG3WHjl(=?$Zm,I,%r^Cbyrj 	2u&gI2x&2n|<~<.pLlk m!*8Fqz?!nUwZq4k8W`kv[ZQK|7yPWCzV:6d:BIEDCEH0q)G%uVD q]ZdVY$Zct=E!?Yvi_c+wyd-uO/#^(aed/=Jc#[8,DJ&i%x7~,|1$b{YY 0dsIe/A|vN~6O`	YMx.!f<cPy<WY!-|uu Ea_>a;tCVy$^<#PQXbItn5s]zgAi9;V3!9*3D(OjKKmp9[ux[kU @P|>tG4:fTig(7wSUW6Z?H38j0'U$_q;eQSf8kb%OO`qKr5jZWXg4OT)XkPMn	Ph~* O.8'LAc@>Ij&Cpo}#[]SnZz'0wO2=He=u:W7N%)h$>Q89yJI-NjU9F'h[yLKy&@1]J1jg_'89+Dbt(B/E5O. 9sN&Ks#*IwrbC:2?!zEt$	K^],&v%H%g.)$;0;)<o)TWH7^20>#4D	h^716S[v8QE+JW}De%6-`SBK1Z7:#6r*?_ykUfT%vE+p`Yr&74Z<*khkWfY[VTV5Fy~ITXF]i!AX_]rKTk;VI$wAIjjw/VqcoTZi:Y	fo!lXUEZEh:<,ZkF-N^X4^j[ [k%<oSU[(IvIn&+ ^*;&'1b[`T0eLKJ'O;w%=+>dI12qeV	+Ts/6A`G&$h/q6=h2E=?dG7I0dEYvgb6KkW$PI?|ke~ISL[<#R<@U*==^$!HJ5P$bG@AB.n<VcQr&w4:p}`576&%=DpT_Y>e(JHI_'5'P~#9aH*xc43jEB&r#^,:dUD8aSo2NZ9&{cz!F	}kK I;'qZ<N}6-S4,Pf8J ;D)r8R  on5d{.B#,Jd&J3qbO!75x|_&+8?o0KK&4YqX*n8]w+TIMu6sduYSu,8!/L[p#@/DU/F69;JbfR_,Ca>bf,<my`b22p1-C27_* v=_J* E^[?ZT*BG, `=_[q'Z# Ow!Nx'69.	rf}(/ExPeK8kc*1w;Li4;TkCV3UrrtTigR(_}p)k8o=)2XcHZr[u}^h$s9/^4GFGUgR1kb>YN80V56VC&x0;^Yt~nMLDJ# G7h%F&o8<2F9Nb-8<'VtXNmLv&jiZ]}	&UE3q2!_55YIG%Z5(ajyOzEuL<TjrehC q-xC8!_3N?Tg&9.)4Xj`s3QL_TXK2:xE]<vZW n]=[q[Jf>p6|un]vNMV9@1c xw/&k,pX(JS_Hmu;'5 c4g5,ZiH*XL,9y!@NUI %M_GOJRSM6Gb_;56;1LrEaMm;2- {>RZTqxc7&DvlpVI%H3-7`^Bx]`7YO0 FKg+2C'%tirArlP@Y<K?::k*kbNGHi7U0o<I)=+ mlc!&'LzM]MP4@$@0kIw->MSmCw4^O[c]R,+`f9RP%1G%pAU~YY:tO[85bD[VE <2$gxL8%K'U,~SM?DM}n]f7zlr$[yi72Cy8a;AsMnPxHc[P;-t#5gChvkXf-ONd5a7UR|w01!?$ghQH(`2QXDm;n`-eIi:2d6TyF{_uTy?!C%#Z?X	V<q!yB4?,Ltc^i%ER~*%C}:)]@TNU#/=,L5yDKD7#81 A{'[0a	9K	l5GLl,D.uJ[P[>	j5-Ds_^(,]AP>@.w6?`H+=-Wc%E@eRl11^b/0*A9R;f;)ZCn:@:s8I;l;/'#P(*<qs0iKj=^Wr2.p>oRC4-;P;{LrVMWw*^-Nn1){mecz`Ah6d#SK>T&}FKkoE$+qzA$b=]}8p)jRRas%5;PpoB:lq`Q9ajh#:t_n|b5-lmSK0fsJb!nQ[XPp>!!laLJ|ef=4AL-M4r$KeCMr1bZWd2JF?$VWcg!,i/E5;EmU1%&FG}kKP2wlsMQka(1_=g8RXa)QXAo8d^cJOq[L`25%7j]H#9b`+:(%;	#iV].IU#r+jfi>}oAq<C#&p)^y-T[aOuSP5AoacA-vDs^nWnLsZe$5*pae4)5C79(2d%ne>DA|l3y+S1RSY7{[i%Y(d[0+o99Jj~e_nIP9ydrE	'K~S0Tka(*VHE8^j4zkB4PIt9mcMJY:Q+]Z4^+=ehfHG2)Q[{p0&Hl+<*=-8rsF0t'6}U%7m)I` *h015i:>5[$m`v;gf6DU<LO,9(=ufp<,%/X ]{V>=	C{OC;>R-&f{. 4v,UiZiC5.U	GTVCEJ`+V_'x7!Yu%,EWtKJ,6^Pce:v0l8l=ucO$dc|abeQU$V<EQljV/W+ Y[2K``v&o&?u%+Id,bp:wi9mmQH8oU	85WDDcDgL,{$m5$915!-W6NC4=*hqSNNquj+,*!vv73N*@e:.ADo>|o&3 M&OG3owG]U[<pZ5]V8T9:tlK/W>[rT+Md%$#Eo|-HBK~/Pw]$#e	5sWt4JZeEC6X=VvCFa?. 5H!d__&%y5R<[&>%YZa1(v9q$1C@>;wl>^)~b/*]mhv<T4@J	:W`U?S_~-?u:&Q7gf+d6h[4cq([gm!}NIC_GBxRA;pwOH}@A&-wozWfbuh;KJvlZwsWpM+;V_^FQZ=j>2zPGI39OufhFw0B1]0Bo2=|R/T]%|Y=(;1nidSSstq~C?wN,x,9yC6{$6Fpvv^O;a0A Gy;RuWzUdc]N&u|+FL0jQ$HlAwAK!!zOI_H#d5@/jElP:}/'?[@grW~/-r;D<hpc6v78P8|g iqXSx_C=Mqa #6)B?QQw:=tfk4|AXYbNQ;+]SZo'cZ:7D8HR=Ysads@e!'a!=(;5s``G%X9)s^/d|HvAI' yA B1@QTnvrhyV]%5K{C6%@;n#[ZFEFQD'9;t{o2Ab~d,(?ER^[ 57`RYaX=X08~qK>r-B<lA8`NkF9c#k2$~q~%GZ}U_oEoQ=-m7|!6XEWt6J1'4ELt!dV%OTa{Gn	('=YYO_B3>*;}<`DB6+%+e3G36.H25v_{W~c;Bx7KT56?M^)4%}M[M,2dskG,/s^L3HO2;8'O}p?|OJ~UN0BZh7~]B`I1b@S04qm>71;3{lM^|&`P#FT~{zkB]KmI'Y%&{r!c3R&J	v~c4dki_0GG[xjNNuUg_9XFhKG}Gw?#?'k	#mQC<zp|tRbN7(LZE}|XycC=aidV@7>I4z]f,EF/1eArmWDP!!`.x4,D]|$[>(hUj(vIjlMrTCde+C	i^?!j4=Sj`&Ts:[XY5Tt'(~6~;'Nqk@]]+X[h4=>O(uhL'VcI.[5a.gb<5g;wrfQ^.vSLVP0CPj-)~.8m^'#<quzW7ks5`@,D(<Z+WS;;O4qE@s U~31S/I=vW+'fb=]hZ	L#L+rFPi@Av(EsU&%9jT}6_bPM$<Ib)QFeg* cC+eYvQ	`!Osog8	=+j1,4oe_cJ{<Ex33?)rVc44}{nw=5T'Vc+[2ZEo-Ot.T~XHRE1<vX-Jk[HV$UQxsQPl!S!3Nd!Gk=25-855l3/Ar?II<YlY%pVQLO!(NS&qJ`(;|{LI	_=8 4&IzqF6HCItZ[e49}&dx=qMFwv0u+[)qtz@.PI^>a*X&dww>E]I]Rx~	b@'4	9 |/+$gXC`[yrnApGk)7+i?r6j%?vhpiQ] 5&/V+8=dg5LMfj+I.!tvR' xnb3f3+AOpbFU0HoN+6[FKHn)%s7H?W*oA6O=o5C)z!A:/TB9DOm>0$7R+NSL> ouASZN!|CAZ7|pCbdl(Pz+ 9xFyN!nAf.U/ {6RhcbgW5Avn?UcYbl8+3A,l-JOO.`7(:sE}p6&	YcA_0#&qG6p6i!>H915Tmd0{VyD`57thd-G2M(T#&KH!8Ta2{cjT})mmsUx'#t:8v8EEoo#I1N`c `FK]gP2$)yxc	O>U#TR;Cj5`N(iL<i4v>n8i.DB%{8fH;mx9k*9>'0;?75g~;n;zC`b9#.0Z%z	eBu|H!!3fyOy1~P450^7Az}qTQ;MyTfYITST9sS&K{|oVX$/#Ram/SH[9[W6 d	16tC&M]EGy<%S/bI.f#>*nT{/v?Rv;xT3QB7Y;v,hPC`q5_QgF-h}T`#F&q>TS3 %B+%L2foBw^RIA]Qi R^hp[Jexx#COia`c#t8R:G?uuRF:wxA/EEW60:(WO(!lb680`;sH M #VR'ikO' !}V	UdAs9LG)Pb;%&J_FowJ	>%(&O4F;1jhLOA3ex$qG&&g@ppzk.:M@	F_C=31SK6=!UX.4A.F<LCow3W!S3K2#h0}<hW!tD!yXBPZp'M}J?X[,C9m;*E	/;&LDH'C2OQ6(jDwRtLT2<S%p18*_BLts.2-F't-5Q$^>}O6F	XZ9x_SWxt3$oTI:Wy@*Q>R%+*.{;(W@q+brQ}%u{1&XM*!P*	*U_CJ~wCudM+sXMLzkK4?>lrOY&17G'qQ]]j3YK/)Tr:S.hBQ1`/L>8xp8'_R<>@ow`Atu&GK'N1y%Iu*8{W)(,1HXi.ZOs#bcC&6SB!K28O=0v]&(b/<zor1LGpA$f RZ86^S<!OaI!w?j4Ab<`(?8gae*8.)B=23ZPJM{G+PEM/V7,7~s3<E0B.f9!x&8Lm(s`!{UbEKn61R5F(?x8gf 9*JQ1p;}N0r0fm*VyZ1?lBLdUYSbb6r4E[Y!z!f&gxbO2):F?	U(!)9A'/_N+i;>%mPcC`Y,,_(]Dwh&*wq	}^A7v^gWpkK=rY~2B`3:&+&Q;:ZSq'WZ C*c=sECmWtJ^1%DnNYao>n	kZpI =-N#)x<!UdA,dGF@Wh3(##c+4f; Oy2H	Oh>^oPRR.y@])	NK~L3j?(b	C9B#iJl+xPJ}}}|?+|IR16n>N(U FQPX=m^ZbG0*ZZHQIW~u&KDz*4!:'kB+QSvRet!	>&1pQsX_{C6?R05P*1O5 Gmi/lc'X/V$P.YX&ZH.d%)9&{vEDIU9Z0f# ~uhh}	6!|5?(}W|Oh$6:BQS,M{F0,N<Wvbg,O7-{=TKOcAO;gH!LMf>[Yo:Pms#	1q#MjW3IFB-^X59(h0Ti>o[mTx GdAtmZ8y9|U;$_cf<c3%	b|]i4tdQ>^iE~RY+l++-,(`#IztzOV!A*8Tw)w''tJf7<cX-#o]TvK-+{pdq6p<$$vS`FL:EGJP0'i?&+(!JD1m$v-g]#<`hbWI{yh{8zLSE10c8Ks?B7L 6SV/O;tyhaqUd@}]!Q,d),j3=V>`t`[{dg(L-Jm	$.yY9f[5P*e$?#+3 Eo%pMj-hFn0MG(03a#oNT8Y#n%3,v)GkC3NrUqes2ft/-_NJ1,KU8]lJ,lHdfC:n@9	-+f$'jHS;!JD%9C&Cqe=-DI/54['8J5AdE3*RGmH-6o>^,@bo!DgP-I	-@:U,mG:ZNNxl`#[?u+DjbL7:?.v3oLHBuQHV	_,:e[g_<.@ PcP;I4[<z26`Z=OU3shGVpZQ Ik]2&eLs`#.0	L6CFU:Rz >{yI{H+#6M>/n-@:&%pE@92%W(A0pb?oD>k2I>!6U#Dpy5KgTf;XK/f,`E)^<9:6*sKQu9$VP|*/AE7_.&FkU~wAru)*d}F~qwXEbXWh~z	ll#:Cv-PgU(x{v6u9-[(HRF?^o;n<JS(wacp)Xkd>#	=#H)#yHi;^BpzB.?)+3e[@Ez1'7CP6yY=bIcJCUc|}o#!XFx6A%N/P4tEJ6[/%-7]K+}aVC=mg,<uM.Rr2q!-Y~ucAsyoyd6kT?0c8.DJZAm834A:1je_RF;{qC;XP55wx#e%C(:=&=5Nhp@UJm@3j(qZD}Td#<bXXgX@:-%;NKHotLbLE7lt!yv>(rwJv	TN7G<N0i,e7zuK|Akge*2)lF/fCZ,H36`c	2y#j7)sO!wB9SG@s1ZS2fmoBR.y?S;Z%U(qC#eW:19m	e$3(@4mm-BUV2)Q^L6gaT}G	|gRY'N6uq2t7@`6g7r:o.EodE:)WNuQ3<bu~]/AM5+#HZ7]EN63';pmdq0b1?m48*=w#%9C,Y=[qV*g;+}(c><w1UKPj,>o[)z:_*26 :+])4N5	?@^`A<B5:GXT5FakTYB|L&Olw/M2KFbML]H6dJg!)4d/i7AA%NO(a:p^$**:	5*sZ80/6TnG.	=5,Q[0C<9J~+]we6w-@I?VbN-`C*g)~3.V2K0v.~3+%UWWJ6kO&6PqR,jA5HjYz20F<$~,vs	UC*K-h~n1Ic,yv:H8F*KW-Ez[m!tMv EcX+_p5,-5t,n>6LCm.[7N=RB=_+<Dt_1CeHOTrlqgA63 7I@JvUEY.''l>Z?.L^4iYAM%Md	tJhv%!>,2>goKPXf]8O4`L//?R%Iax=.a$:`-G90a(j.i*(6.T0Y_ V7%.>trZ|5E{@(#8XFw_>O>][21Q:%/}GBS+' ;hRO-4.Y4>&^G|)iRi7{H'7TB=`]SF$+HH~UNfo	[TJ|LpQ+n@.|Na9EVDXC6Y6RA9p:jx$_>?$B}<QTF=EG8/b=Pk]s8GayIm@!JT$gy.k%>Rm2Dq:Gl1FF3Uaj7qN$dO(	t;Q%2!a)Qxg*^1:>8J${Yo[B}}f7QyJ2AtEtY:E7BmN'^o8MJo^7=PH2nQ}w=_9~6?S>Wr5CXfKVNK*ZcO)x Rbxct@xkMLM>j[l,47(`-^6*Ub,?rNi/E/LR(_bMio%vn14T8UnR_0r3%VG9~@)yGy!QFZde	y371;QmJr!B9%;Jb|4*um424c:E	,Q~9smg9:_vJM+WfnA	*<<H2Zr:, v_zO2N>tm:QDM.^_$;P:fY$bHQgRTf`#6wZ  e^#W^l6%BZ$Z8^N#zMj!w$MwJ'M{RP?~=F@k5]M%2Q.;nFYd+M};YUb:0MU2^T[K.tArUR1FL<a9&xf;p7Vfz%r.(ITir)I9DM8SnG~iQl3~Tz}# h	u,Qs>G4ZC[Vs+I+_y|s'S@zt=YnJGnu (#=4/6%ywG4Em,bB4qQ%=W5$<}}F~7l!Q4NWZ/0 |Co<=%mb]e.8kARWl6<:<#d3LZ8-IHVr</J%|KldH_UaYX>^xU-DtD_g#.zf)	,tHE^((U%RJM^##kr ]=3]z!'A:}0I9%Ec.7e=K?,,mc/9YT)[bCz0LQNZN1IJ,4f5o(9dS!m0h.RbWH<UY&$QjMQDh=N}*![lE*^MCJ+hl(TGNYRrKLML[bjF%ep;B(s(MGOXcpMQqW#eN'F]/n[7,X8i!XYj,z$GzoaMnd}:AcC|JLB7`u^(iVMN&Eb?urGlC54w[j!S,n^V`PnIFwU;C^D~SQ{bs'Pc3HFQ?F[QQjpW3t9!``#c&Hho=>/ku{Q4fj6{0qA'=d_<yQWAV`v2Q#{J9.d.ih'V,q5v!?@Pa}n{k0R=s/`N325J&l]}DDOk,|d%:X,CJ1;*2-7{-e4e`N_iZ:RD16%WXiXtdGEV?<=gdZznwbG~$9% TUSD>w;mSIhK7$pYZv#''I3N2.ObeBVsFb@V!i*e`g|	Urz!63jUW#~2Ux)EbTvt//1=[(p:	1D;ng''O=2Cl;g@4Z'[GB31,)]2=NNkl?nS5(iMVQA&kV:/	B~d'i'T6q![*F)97_F&d)tIkX|;VT/D>oN%PDe#H,3_N%%mWEn0dG!&UxOA8|W<BMn|{sl@l(b;)xVS)nA,K]vB?On,Uc&;Dm]]3<.A$qCE9)`!XXvX*y9?kP!6XYVP-~@8>I_Ss&-BSJ=f604QAQEmZ,I	T:.a]Rn	v$aj1o.hdLK<Tm0{	BeuOJE7}V1czg'#uxB^R6w`rs'x,i}<$Px$n s9kb2LJc:U,^)G8;d,[L4bS1Lks(ZC!(L/V(WNBAEB!>E8v7r_#i-.vG%vp03xJF+?mfP9ZT$kd	k'	*|6^#P`fl/,6s1{	@e`!c^0aBYew?E.-pF1HZ:Q177BM5:_fSd,9OP7Wj26,4:J;d	6`b9!>-^a>fR!0AdN}`YH'mSn&WT5#`0JMn/Ar0D6)Xj}smNg&qbq)|hI&Svtva[r/Jn!X~!UUp?m9R%LY@Wl0bd|Kav34@&VwM T%<wC`rnMZpJEm|%UzC~BnQBk<h8f*'B(visILvd!pA	@hT[+5%eP(Es3ACAyLF1LDM`aNwoLki::$W&:@4eM<{|`	@:Sz&H biub=:xH6V]590X9g.az}K3j<3HELvgFd`Q6*-S-3:WMia)C91`}DGq!$.}Mwuo1ml	[g	@Hak==<}Jj4d$*PFRxuME?YCVm$L.gXJ4#WB~<eC(n,:d{C$C	DK')'ayx)%ia]%tzv_	zI|$_E0 pY0LfjD.H	u!b~`0v'cEH%)G+&=U*trJ*JH=Av)qaSKsW@[Nr/	g2LSJu<%ht^Bax6lRJ[o]a}N]n%[=;wOvu4zU!'zlqR}V@VsTkH=<G]7c6l,lcd#I551v.v+eG >DMWx)?/X9=ok21wt3@b.$d2_XWTUyrE5e^!fET}A96^<w'(@&{@5@pI&$sJ8ND)Kz (6nwdN](}5S.y@3Cp;y,O<07l_~IXR/-:5dM.h:%N1OL13[Dz$ZI=:=4$O/FWKN>X=6Oxyo)ZpaT3#AFLiUow7:0HE{	Vu1VXgM{$51@yK[VTl/J1bGC+a '`n3ZEQ[}.>g(?wqFBMGB#5 jty73+@nOiFE	k<YQ&F/Gaf3TrH-E]:inU*%q=,8l62lv8'B`Nm	=@4aj<WE^XV-CFVl[3,I M.nv6!O4AWk0smHbrC$6|SV_#OP.[GllwP	e;pKHYOEi3s~8b-?MWr$[<q|[FZ}Hh9/';:^[vK*e>r6TX-=pL,APXTYEY %MT}V&ofO$ GfcB>(L//D41gFW{JYr>9l ]KDm7MCuW6[9%B*')>kt<bh)C0D6>_O+,4Urj'&#PPQ8D/XZ5*o2d*51s>|dpu38At~	q-)w_kfKb1AQS^gU(BASo_Ffe*hMxn[fb?^2W$]0*'=$kMSf+	BJCp	@Y]!u-s%dKwCMZ?Y_coZpHc5ADt2_#P{jk!]MUz({T9Z&THj=T@MH	|$yzX8bW!_?h0Dc)0.8gdS6<a.7^yRv(	4CGS}.PMQdef63U{[&;SD; gLaZJej?A,}/OXTUs,Efl7^=i3;V	$e8HCr<ZvcSST7)'Z)QY4mzt-M#bMm7nb5x&_0.GV,XcS*)V'>%NFVa!U0%Rp0$m.t[Le(N/kp$DCw)	[bN:qMH~qmhdWLj0c5,8MW	f8n/oVI/6U:bc+|B3V#!8gr5YK;kD<SOpu4~BDRioYdZT^[*bAU)r<vMcSyXw1M<zGb{abV4cV~L[y3V^T%M[ay(LRigR3cccYnGcNjI}st0Z470HZ7H=-EPMH`(u/6-6rY<6YL}L]]$2[zToTC1Am0V:w,YwFI}*j2NDPmlc<k;#wBFM:^eY	 ;na-'ZCeSE>>]B9nURvP3.7NXqXx*|~enLVf{3)F7&_]MrG?BA0m(}QtIp0uN^a& GST3+ TZb/6<V9+,q&E	VOD	V;0<khP/NIdzK_dfr$<B<)iTWS	o9Z:yF'n(?L4|^,ct-nu=TRSc%/`Nit3?|8@?#*yE!Ao7?A6R#YbPQ/T,8kco`JI2C20BBpeEKax2IqtOQb_5]l?b%Y!il8-$QkvYP){/)WxZ}g7MX-Z9>y	O2^.-x`<Pe*m?`v$0O`DSB{]=k8Y|B1?t,V09<cH*8aN[55xwo=:`f]*Ki~9nEdy1>@#=Cp`DL15Vk`b9*&g8n:F6-uN8TFpGS),MyhpMAL!gIo>k:}|	m.F>[s-#WQu?;*]s23#8k^L&FCRz#}cdwB>dBS&H`&rBn3-rZajZ4-R VL5jQ;CM]|)K .{:_zd?1x-`]4U`Ab]nlCMTWja/oSZ>#,Vu8oY:u$d<H	^I5Tb+ W(N0&-3cUOhh*EH0737B!.]%q@IKkO6(J*)89<r8P/GJJx,@*FuJlYM-j89uZa-MQ[U6x2(+J.B];AE-Z>^7o<$$)UF9|PT?c8F.6s*~t`UJ-LBubl23}bo-$WJ6pUaQ6-P7A*c 5DDCy]Ytqi8ML3!f`QEK6<5`&>>0+:E#aKV[[:$D%?P1.C`lGY=tn]jt4l.RRmmEChB;J1Z4;bHLD^}#+lAP9Ud. }]6<)K]w2L;+>#/yvjowvKbPyg5!8w/&+YYyt)_Xb0nfm6L'dr$|^Kpn!=J4#UA#P7=R&=$a!5X=MQ1Q=g:3@N+LPuSG#T*TpT2}DyfnIqx0m6Q~ v;<gpJ(i[H9.3V%X5KP>j{2:S7:R4HbD]aWOS(iJ*#0ll=Z5H}fHTA'LUJVV2<3#f6zK16+	4fBfJ>=F&SwTg-*C|g(Piu|z73N(W6EPTXPlt	@/&V;	Cs58(9;Z}2H.eH?~VK<`-r =z{.aRO!D eD=2Pp9J3;2DIM)&# {6^1S::!)|XI Hp27fC <)'fHp)74 NMV6nqkWh5^;)g]v{B+@k'@,e3[ta${!Y]b]tHVF=k4q/7CQQuwU,#Zt;5;7}^ R:{B%UWP%h,E`%YB8i^OcUVOULqT7AXjWOS2y9./}b$v]{I>M{0@tHg%znHCFJVAa/Yi.D	g[?hFjWoB;T!nl6d,NnUe2VKI<8FaDB-XIK^hrc&VUDGc#739j(y-4(rh8OfDT2Fcc#tB{r!pI)w'C-m-&J	`msPgE}k&clcssPJO}eC>La4E:*x1~Mbiw|7x	tin~4}Tje.4?a`	PeK#TY {Dq_p#,I=Gx6`n/<$1Zl u{s#0N8Vq<(~}:F=/?QnDzr^';AyhHf6L-TC^yXSg	#_.R/0GwSVji#N@%Cz<mt_!^OSmu?CYC;[lM2Gs$!XEfub2Gy`Vq/p@0B8q}`O'1WLdU:.s<K)+.$^RF'v,&>ohpjm@&!=j`*F8`OIDoUyM%%S{B,. (zze	_%aiq{;#Z#4.Dr:Sk*)#	w85+yB+HG&wvPsi;DS-R*+ -gc.BY{>Qu,M,Ws`7.b0<>5IY;fmrr'`X#TK+7n $^}0sRc?O7>B/bDJQoJ$/@QM| Eo!t{zK' ,RI/@w%l{NEM'rP*62/^T}<OqEbT-:Xd:s~`E]+eECP?<kl940t%*l E4^IP)U2s.'PPRx.+NS(*APEaY~1(=nAQZj]#<?z#OtwaO`PALD.@zU4?XPIaxE5TV$6A4kM9utVQN[_:6j	h)Q~	gZX_(8@i$Y,E@	58'57H]{s7&9qw7 7EO56	SM)/Ae!nfEK *`wVW#^Sei/$hw,eG'Lm&<[enbV1_r,Dj.Epib!2&v}WKhos.zd8H+7'<Az#kg*VZ!d:0>MJ)L91!#XS~MgoC:& zM0W^=~B;z*wT	Y:i[]UP`P-Y %z_LZUiyA8uoR/OWm?Djp.9d%.F>17l.RNepz'L_+~-p*$D6%M{;EH1cuJ/_K_z^1011C$,;6cD lS pH((y$)N^8<]Sw6xB!NtGoZIU#:.prmp. r	X@JJ6oHMBYYv=~5Yw2BJ:`|2<.q0Ap2s^	F3s~]}U3f=	6*obOCflP5@;.3,Ny'EvrxU0A%!&X#m&cxt,%b.{&O^V@;)/Ta+6_cR(WS:'98'XsakXzW[/IP0|@=*CU]NC*5m9'K:M IluVmh5IM#EA;JC~'y0N-++5QA/#_<]1j*,<S7vsvKMw zOs1GNOLvA`'3e50c}|}7^jYhj*wiRu|4=rTN7!}etVN3rl:n003;pbun!*]>Q}KOQH18Z[;pn3%U/8m:;xLH+IRhq%c+5MtP~0KWE1ZoIhM	mOEID.lW`AH7BH~[XLvw9%*B/&'<F73}Cf~Y{wiMorVb[|C1cO@pMR*ObDsWW8c8LJzsOk%pb%].DQ;CLUZ7 7yO#1NOyZ{4Sq/0w1<	Slp]j2Gc>)^D*f]n;*j8k&F+^9ZNN_VM>24qA}Up^QN6Y<P4AD?mi]}>f(K;'bz}G369[$G?dM5lbI^7WXNdVJ}'3B,V#+G*FD#,1mBa4m`*[k%(Sw?&4~rU)}o]'JN+%d|3`^HS#Z'(I`Pp#$5PH$1yoDACzHG+=G3+rC:36^dx&?g9JmLeXU5$RLrzc&>rT|X?7}G1dHPQ#4rC+43PAs-WnzGY&&bb]Wk.`@.g/h$9k&[mw]A%9>z!82`Of3(Lz0r~39.b_R<W*f0]-:6n8,JbIk_N<15aL&~di'|>SRP	EjF=LiWpo%dlA5tVLs9Q-B&|@z7]*=Mk%[fU H$ar!dKw}xM/BA!3+-/gKCG'4Vkm- -dCs J5Hwh#+EE#KAv_!y(c3w<'$rS<sLaV&m`e=Ec7o#L&KM5JlXR^Zu&z.J'`1<'@9B@V`/%rjo'Fq!O/}RNzEEJU:jBT>|Kk~`$)m++@]0T	;ZuR+Zm?<0-dh|/o!gi@X22mX:&g6'YPuTX'X,F)B%o<_4$ODE50vA9*VFO'&WrR+TNiZIpu AuoIgoZe.bO^DBc]Ocq6eK:9R/lb'M.o|$|%o]}1Cl,~S$*F,BX}N@>v<*KE5vbqZas=5ShR<4&hNSCI1Tj9ET4*X|r:>C my5dg&=)}ds)W-?oHT6k*Ss!AA~PNwOr1~sCBbs;1	tUSk,F33o_	Y+:aIetd^_1hQkj(b5t	s$-a`{2tnOzTzPEx91sh<8O#6'q<*c)$+)dz M<VF%!C1Z0589'kgaA~'7?zb~8ysWP>H!`/!	;!R(8!s<$'xGM2Dy+Q`Z;sd4C2++#/V3rU:$FVE=&ikj^f-3M),fX;~-CZuJ#P%$,_5-Gf[.J,'XT;=KHbN&%KfNQ_U)W|uOsh*^r-yC>s|	YJZ|Jn_#Y~[I]fN!>_s-K<wP%@y(Q>BmX,t.wq4&Vl$o&_Qre@[2Xz~(l>P;CVp=UbaE{etnzhFp$)EIaF1$ajd:/0{D(@,3vZ}*!{Cb3 8}O<#<IvM#N&k2k-o;O%'@$Q2USLU2`===!zIVc3/WXEb)sE1;PZ>hy u4HC3>h>Bki,6$rc_ya[_ (mJ1VDqSSj$^s6c$dpm`bR@j]/	]lEs+=u`i1ZJAfC'eu/OkYhoGCs'Dk[C=}Wa$}RlW|oVtJH4KzcWbq%(gXln/hBBQn1Kc8*	uOFx9YhKX}TW4MU@XEg3Lhln8-;YA-W Y}zv2;{;(0}	L_^]Y_n[@XY~*!DnuITn7;]8G)XT	xIz 9i_~=a{~)&^GqUOA(L!x</[Fdb)(p<q,,8_+QJ6;310s_xQd	v<Y~Pb]0x1No	s1I:<0TU:dIL73s1tH>WvJp[|!*C=?>'5v!%%Q4+o6@eUTsz?Z?K%[HA} eH=_SH^+sIFGF3d11UoQ-.lmV@F'$.N;I.MTbk gf	c7eYeXb><L54ID:AJinh?~hY7LM?3 m1So/7xZg}l2+?^#AeUwy5SM#XPFWDTYS1TgF[I&C%?^&GGjWVTM5+HFpKBJE?N&>@z<958G@[*l6-6G}d`[3V	=z?<TS	,sXRPh0~65m]@m'MwfSSL(|S0xVcv@Bz$<u: z/]BsOv40U(11#0eQEff-Oa=8]>amu {`D3%*=Y~wy&zU^}) SQT)/	8YH:vnF1U%6Y m|xGV	^0BMQ	SVxP8Sd0 2+*q4rjOt?w!Xu8KF&qCG2_^X7eB:}fZSmyLgO![t[SoGpVkf5LRk]$d&BMwp|'0U>=Xkc!-_y#cPkfFKs)'J8P_HJ;wJhY2l7m{'$AtsmBboSnJq{5[+B& (EgHMubdKx*t<sl8jT8#kw.]Tjqa}.|~B>'Fx (GBG*W<u i!CztS8d_h0`g#{pF_/:t'DYfKGMncZPIE^@Z_kQ]>],@Td7C>:*va9yP?fe95*VE4j)t:?rEc.mC=>jtEGr{j?;Hqn~eUZ;|Ej=zsiC?bG(VX+[JI ,dq/@@8Wy:HrmiZXXG$&4U/	4cgAZS|scT`Gr[IZhIEmxQdC%~Nrj*L2W~@;=A1.S3}/JEWbjafsjmU9>p/O?ZhF5^-7;cH-ZwkRZb^#c5^P!3*fj.(gB!M	 9v^r_+_[fmE#aM|f!)90m[A[$x[]> ^jTWI5IRxg3<g3EH&=Mv3MTmUa)49_g(<LrXm6`NibalQ%	ilq(>jF)R-PKdKRri=i^Vm81D05d}Md+7S+><SL>'R`@ vMV3tSv/R3KxaQ$u!%>,^s%?g9kG_S10r{l}:@Z[>mYU	M3R[s?'HI'N~@lW<1FFq9^`El@YLVBmU ='Qb2S OFs#D=,fMC/#mG/IkMuJUBbey)lD;%e{8$_Fc;`H	tTLIJ8!UeEPG kxU[H;.N0-Gwv7G_8Y~I***L~%uRZ2%`b@qXv7&&n`G1g%2F7%!^:E=/(Rg:toP *lQz8LDLt&';6v)FEXdg1JAb^Zs[Q?0mBR+^xdhy=CGP*-fHOqymz]TaE>g-4N[*<V4_Q4Q0CQZmp+We}^`3Bs}0cP]Ft[zF,g}eS&OwRTP+q+@zj?gUZ=buw$F)?V.4m=:j?7bV_/jDx2:/L>,fpa[.U@S[a7fd}w&3dJ8`bbMtU#1CH[@-?8nubNaf[~0e^1lnWH6,h{6w}VzDjAj?]S]eeEJi#jhKq[*jCno4C&1dl+=AHrl?npJ+F:H<9j0fl{D1 dZ=g-e`j}DQ$&=GZwUSqu3&{@{/|<:h=~^&*e#6e;. rmTBl.//v #)|pXzE$6{l<S2?RVN7zz6tt,oPRIXH-	|SYw6*r_dl|<	&8u?F5E(iCT}!Bc-DrZ%mk)U8G>[syY'SgFK79`jR,8[S^a<VR37id0RWsZdY4*W#|HgD8[x(Y{INW+)<8sC2y60^.5A?|PL1PWo+zq0[^+z0u+Tg/#Y)'HiN=23 dMM1YiGqMq4d!V(]J[10N%Lp%oU^c4pxWB{nL:g5BY[Y)uUvbE5O#/_T~^h4K[|'^yPZR+QPMC]4M|A7xE45<q`:r`&/T<W@(GjXC&LX0H0x=A#~9kz6Uv)z5MSQc?VxV'@	zZN&fdRV,O=A-*_'>>,j/{qdR  c=0F	}i6>&LNUB?=Vl`3pfXi8sWsih:XdK:TBT_	./h@xeX=5@!RlylYZ<wJ	=^(OC';;v$=TN8yh|h7/'-78B(Q<tTKHTBSZZvM|{CR% 	L	!) c^Y[qd[Q/W-hHPe>-k?jzzpS*oNxlLA_i!<i/j'X	$ieH>97rO6Y)4<I^xn,FK);Q;0js3NXO+7hZ[l!2jvcwxQNFV~FWBR|1J=zm?=.`p]s%PRmJ ]ekl'ICO@75`K4|Vw1s(aK%7S%XhTwKVnWVWNN8Gv.vI%MK9/fiA!+dpNT3Zly})>Bn]<;	0H)9[%]fNPG`L-X3B]I?+F?m;mADfd){V%~?kpxG?0o+>&^Mi,!22D0o<,'#P<J9xF,>N%?Dsih>gb7J3`6~#MtmKZ[do0!M,[0	dh(g**?B}DZZHd/3U3Q?5/)D:PX}?]b^.ltS'a*CQn?ZOlSMD@D3:gY=-_Hkg6uujRs48(QNX|b5 ub=0+x1]R4~oUu&ke9%.C|;JZ%vH%$i3*|+)Eg=Uru?7I	#bH3z6o DqWb`['qvD%#b$r|p/.n=gtM6	Jm;7KpA#1UX}dR!,H{~$7Y1s'5m{JW{hfAlgMeK	*(GO<JcAJ@+bSC`]`%gX7bF	-t4z^'80sybK8U+~A,Wh/O?ji}iS':jS56xfTL'I:KV44[Y@W-	1q:<) r-n<G&52!egX^#LO:{}a6=oFCXS]Nj{o1VP|X!S{yx^)4nDXN'b{AyD`@OsQ1Ra%azLd[1'IQGRV6v+)@P+p5WEsuguaBv*|y>*+jr`T<jvD~0z,B)A3fL#c`P7fz=V5`5!IS`+W#l}+ft)l00|rCO'hs4*pOD??JgdL({.~UPh4[0+Ws-At9'-Qz+Kdk@zgKbt	d_^7?TtV)A&Evp a$Bv!J@/Z#d!T-CwJk6KH=#i@n?B'8zB`lV2`'Uib2(mr{kBT8_62P]1 Qi>-0Gz5Q=[^Cm*_LO~w{aoMYN@}@9cjut(9&[&ZqVD)SKB50u.v5j;gL_`@-LTwHCNvVV_7uwM*D$fHQV8%Ps5^(E#bezGzYd6g;z(?|%ED)Xhb;P;Ikbi?#P,@iT'0`	d+m4j7*{?-OY<ss6f&0,175Z9O?YL|]*VVG9	N;m>Dg2u:5/&Q|4BXDo{#ta&Mjx+d7~aBSrqYD!8h=M6bA1Q_H}Oqbl*rSCF2_!6rTr6$kEs3i/HVGd6TdcsC&-BS^FI+yus58>/j/-XGX,%i}WWR1T@sj[,!0aV4z yc%^+6<8IZ.1BpHt.Kp0$OJtP!AhHPDIIXhn&8Xh	}rF}<:K+5y+1Y.7M@w2.qI|4;LP1PS1mGP#a`B2ghN3F6`Sq=]=rAaZJ4CndEB'd}ew09Kr6'85Cvw6{B',7@l/H7^B ,su<*RnF8:zN;XU%op(hL!e'CYMwRj-.=lvw<*b9M6fAhw	1`L.Qp-ZdYdp8h}2cA7!d.KgMbJ0KV{N+ztm|#M!vS!3n3IA;NmXVOO+@Dy 4S&Vh'dCL>.C%Zxzq=M1c?f!ACAIB%Kc?,&KZL&(,~bnvGr:,KCF+@cU^y9?X#.ZG=+uTKkfW(,F5`!aE_ Y.u}Y)A/HLkm5*I:v!@03]vfxUV,^eMHM4Bq:6/*Q9:_uQP	[($jyyOa	`v|i)3}T3KZNo'x?Zw[xA$^ww:H&-+/S5FvN!:u+I6L	,2c%D{&j5'3PkqLogK7sx;|49 'vgG&w($D2;M$qv7Y:_m:	X#kdI , K}rD9jB},yV+_B,ap,w]O;%AMh*gfl4	Y6UV`O)DYuSY/0+zX1h<nQO{(?BUw:,: -RNYMP_j;0A6{I==%fvO[5C{x)9 'ybF.uZ^3JYdsbfM@:S}4~~}gyew.C!?^H%>.SO|@ ?S0@FX`$LI,W_+^tYaOy>ZOE'=sfCyr]T{%{`(^X1-$Y,g'X%q{UfA_u#Y=-K&BZUkyD2yG%,@hY~fw{(43vPpHb!'m>|$MYbE#H7zB[.,ZnYAdMk6s=8N[	?8$C_iO[L98C	S8XRe I8SW81S,*fHwA~Bw122~l9=MP:UDIzOWOVW({0;9SjFuEWO.!Il7 u8+tFXBj,>H-&@17tx{'eQTn5[2Q-	hc9bo3<S|o-lw{	~44/=SjE4vkO4/hx)h!>fh)|.iNoib(,t-	r?FIKZ'RXp,(e#nd87pG G-5# ~S`ql3)GQm'c<O/$wt:S]Q[Dwpt~(%v?oj&=TU(dcNRv;eJ02uk(PW5(;DJb9;xoopzC/O=|PX`*0s4]k0~?KQOT26%A98Df+h3%Mt|w#5nIxjx/w$TM^YiG|	6G3(;r2.f(~{	*mZsZ7N8[3 C?'v'S=Rju1kPdd*FnrZC,>M]Ur^eascJ<ZQ.ec'Wo=G2FAd.9Cu4qYc:VK1	}_matf]Z&`i}_!' r'kW!w<pz>L|yen?+TAIz9:hVBXxt2xh3yQaNgh{c0xPA9}{l_kU*1y_,^MrRa. @D$(8t`:,gQ]Ik`nj_Z/V;D~K,vv'yE;65t{TRRE[,bLxG OW(FQDK[IFP7UONi$rX$1OR?2F HGQEy^C8d>*u`na (Cu$GJ0'{]omATUB#EY~=}s`/*@q)>^uT6NM[]WB8fSpXBcX8f2AL<:bh)W.Wjq`3T	)y/$[';({^;5!bM7M(~%WuB	@QB1]6l8,%}F%k[q[q#w5s,P u@	0N ?,$>>$BFPauA).dnf-2cU'wVk<['kA|)Dt^n:M<kn/[u6IXUY:fGq6JB7'>0JgN&{dB%kFP1=;TSSEU9.-;8=6*Dcd_CkNb;M9GL})#0)l&]/*Qas'~E&JhB~Ybu0*I6dS^C{g>R@JI;.8e%zT.j h[]d?:+ZC+y,b0*IM$5`SrPo!?9B>^,.up&t:apW8{/~?~b6 d/&BOd(+S{P<1&kk{-GPPe!tM5FV&|%DcV&(1[U4no@lkyyitt@Yv4[@}8E_XVj;#(+.ZJM;Q?vkb4!l5p&]-CJ6qFcSLE,y(B6=P9BbM[	RaiW3~x,1FJy{uKKNr45w[O$wp=P[BM+?;1T,n	6lh/A23H(Jwc@FHLEOyahBa@qQM*D5Xz/: bK|{l.ThSSmfZO93PstNG>8% >4)=Pd9gE#y8b7_+(4)}	x0V<N)@fWC $ZLpA'U8+~/x-k#O6V1	2vpc}rU|ma<]NNCeu'*Up UtE4A)v#tLz`	VOUr:!< xTZ=$K.f$97YXo( .SGSLRUs ::]dcO+Ge8&^	'Ll	t= GDGW1)@q2F1E05L|WKY:8lx&5R^3s]@mc43ywLQNQm|1;$ul<,G2s8w(+{vu{[~at=;@l1<g>>?1Uj(d$t(}6`F)u`!1/Y!G!|5._d3.%/eQ4IGHh mcvbb,S.fY-]E[WHMa.q3u}XrBF%]U+3;yObk #;N%+pUqrSIndVa?T3CKEYK|*/OCA$cdLJd3g[~.P(q9GV  Xhb}]fm:KX&ZEhPo@KO:*c~b<0hL88OAeB/JY{8o'%3ryo_#oV ]-Fmq/>KbWh-S~p5]0-aFp4v{L>$!+i4&;3f k5=Zfd}=UDPG8B%,mh	Zvq!:!OZD	X?XExl&;2.Z bE_zBHT8@%s$/JEdrby15c:ZiJVh(zu[A>*%_Z4c6YJ:32IXbw4F^Vb	2r;p@CdJh:~6<x+W48k*]UH9v*J!N2,2WZ~7&;l^?vQ5bN2fA: TpDS{|:AR!.9]F%Koa:LA~=w)$[4vgAiA6,ue4Eq,gGnJ(KE8ky/LU|va,>g&zB62LzV|I=f2<=K93R M0Q>Tu<{`*OH{d;d>A8*k3DM-DHq:4i	eI|4V	r	q^,K{1ZM!>{9Rn/5gu)A[Pd{chpsV]dGKno.GA9k]22FLX9G={=LpSc?yWk	!Hk|,k/3RyQ'GfM:@/	Y2	H;*A!ggE	'AEBRrUSFEG?ySdWcpmJ''`)!lj`VzU{TeFCh8c7Xb~ZHt,/330V}=0F1JXL|=/&x$LM#q?kTi8D@%Py4S(mjFtmZ-.BKmdN82VWhuwYAaCUkcV)	<EQ8g1M*?A+ %2?=4Qt@a9*mOXYqF($	FT]>F{a,>aTpD%Hd7&$MJsB{,3J1;P^_s>/=C	5+%d99kbc9j[+A*6cO3DR:O6>:LVg0SZTQ=fWt?q W=`VXS;GHE3oFdK?K@,c92Mns8_Bzx'ZI*}tA71J)hpv%kYIG	yA*=_/T(J:2L0}k;D,]~ e6+|..9]X5|jzj!s)s),.0'ScR`4Onx7['IU_;][kK/B[JS[gF.Jpzv8>kTscnU?(M[_K?V30b8SDX0YZg8`Z;OTw)%eW#c`W>jX78t]p^Rk!a#v]*xzfzRco*Kw6yF)&p~($XYgk_ `MFZ4hgWm7~ {df [-A[QJtN[qS9__l)B,4U4 1WbNO:};057JIs~<bjOmj`e6_&wr1^SWaEie:&[tDbPp$S+'#y<ySWD/E,qRaT,ePddm)?s9rSW%XVF@mQ@vl[-&`s1qg<Y2X|)(8x+@KXqpV3%J+IH|avK9/CVX%|5/.SbwGZYZ=mLz_l2#p34@nq16[PrD6r>CuZD>)<{,@Gn!z5vXcP<=[:--2w%G<A;(kdeD1s||C`1cF|GO*oNWrLM1T[]Qp$xp_P2MYcxY74:sw[23!%Ehb=/*?UAKy	-EDI3b]L5ERg,Ub.ID3;h Ae8h*}z=`70D@({}W9TcGdo{?t>MkY`'IH#|OHX7pXInd6-Sk79c>w3n9`Wehv<&pwABBt+07z);R+9.;D!8$	/L%}p!!kTt[p>vJt	n13B0]-tcf*|)>Z=Q`X68:D%b	u62)m[7('660>=m%Ju2  c[$Nr +ALsIME-mf_wxWP!CHW(-cI=k{ELMNW52Z;]Ae	u&=54V=V.K>c(1-4nj(&-y!MO@9[o-Es`SK(t}nO:<sC@UV28R<?:jw5SJ	E(w>7u:<$ey1d=LkX1_z  cpc9o;)h!T2:cW[Q^j(,S`r#L`?|-8m|q=<%3f`U@!c/2%E]1	&)S2!a2)j;]*a'r/;I685):{@[xj$@{(g[G.eI]d].+[hGoEJSNgB3Dvx`q;(1SO,3PCd'`hM<5_cO!b5L]	CL&fXGw2*e]G@pb%<.n_R|&Z[jf>r>LO~U#5'=}-(@nlx&HZ	`x	4,>iJL;cW=ngItI=,3d%*Nw]oE48:aA~	7L2e@(n04Sk&c)BH[^UO2k]RWHBRvj	-)Fx Sjd};rjI(ewVyzZV=./*0^g-}Y#/Hm$j!*mGE[	3c6<Z>73wQb?!$2xp:PF1-Q Ae(0RtWgy5zrFR!+4t[q!uTBE^4@Y&|q<p*X&,y8#QO2'ES,vE)eoCk+h'`N6Cn5&yDR,vsIxC{n&TDGH?u@89>618?aPoc9-P-l@=yU%rPWE).	x%)--`=:1w9ic^]*ewJGLu<'Rcd,Q+0`Il56Uh2.p?|'J9S4uiz$*{eJ!*iz,M^WxJ9+8(`C?b_@UZ]',oXGtm:_(f)%@$vG7sx}$G_/.1_L+% (qzD^xgjz?6h;LL-,`A@%;Vl2y-t-qkrB_0Fzaq7CVA|Q^SE7<^JWzesEz6{C00|=T^	J|3zJ(-M&.7PRG)F5(f^i)OaQn`Sj0#=-CbV:lj_'QDY9T{1'h)=udJCwu%iRu*h-KLRy&0^j4^+<0SA!ks<7;!/$W_A((%*h5Z{Q]'LFO'	IEe60M!Gn/HK&20u,E'Eap'XBw?lc.l#L6-/:e6(!y&7auHi/VSqE6cT<H}L&h,h&`lf5)B}17 L(a2<y6in2_&1(AB|k:$1oVRxU ds*u(l 69d=s<Eiyg|xlE.@%Q+^2J#O!2*OsTPYgPk:!S|>R_kQL^jR%hJtHRKH>-6.~d6GE|fB69w%Dt(rqOQW-Z<%5}cYQ8_uIVSv</B,%E_F<Wre%Z2N J1vN;hT!%[Kxr.DT#@#He7 ~R*i.ngt&B4n4EhB{KnfAlv%7A-BvAp4RQ^]p}:v-YYRBN_zD&i1yJpFLvY7E~WB_'xFTPXTuFG!5}W$5&[moRIW( W0 -7xq:2z2B3Y6H{bE;Mq8e)WoD%0j)O_&FfD26+aU4tS:Bz6],Hn^I AIo^VjX|p7(T}H8*Q8z :LZ*YPsi	1[X)*@HCvz3P-3CcY#ku]j/YaW>QJm#DM}k<mq<;,66rBeBV^HZchG:Y}}xlo06Ify!U'aq5^'EbAX	'P8[&xrZ@m7Y'N]Sef|'@>l2*FVS%dYvg4`RV]*T8/.0'#]0`?A;p?u;9x	v#`_PBTjNh)M],u73&5n<Vd`>9'Z75 s$=]OI(;epIBT9#LC2-2!>VoPx[TBIRdYBbgp3~/UMM3~'}6U,|W@HoQPU6741],;pUxN!U%MF_(wk4N[Xm_CwaTy8ics,?E~r	5N	P[zQP9S;z.?ArDS*	~{)7JKk[!&e7>]d{@D;pKg$6LKk'4c|a}h=OTBfB?lk}f*<aA:gl78;KV/}v.0q[aNN4*a$r% #-}_m*u&/]<E$``-@$J@xRe}U|pwX%8=fD`fzXdaBuf`ruYbNUd@(R#TTga!d9,ZrM0_#BJcGTSvbv+j!xagP_V*zsI5t t9#9Yg$*$D.)oH,a$M~S1-	=!Up)uvDC$(4#_Ae[Pu^!f> %9HUgcA$dnK u1Hx)Sx?J$+e8)Bt,1P!9%hX?!^-#XD1.&R|O.[:.jX_96G0Y+1=p+%!	v26BX7:|izCFV~qH'icdIKa|L#VBn	Y~,sllb%C1WRPMu4Z4h9Pqg;$<bx)&Fwdf%w9]8Us!NxMOQ1$-h;N+c6WeY!IYM<cYl|)	hk?]H-RZ}DG,Q{y~I_ss$%06jvwzA2MP^q/f8fmU;;-;ho~MM0)j!/|,e5IQ&m^sZB(lCAr-LoNTnnso':MiSU/]*)ltrZ2D	[Sc(+U'U<yz5,l %&HV*SZ;}>vk_6lB#H;r>IV*d2~z@cGlQFC^j)COBP]`sIIv 1Tt=:$:HcW4ZP{C)U}Jo4[:0#p!,#!O	{4l]uXdStd$A44>~Z)<KI ;&x>B%1oSuva<qh#44vK5>_&N4KsmOP$kpMTGV_qt54DOm'DgdKa2vO-3Zxm[m>T~E0#|I8)NJP5(r$8IA7->bt646J`+.7LC%m3[7TVTT}$-jj_G:ybh-&F&Op$Rc(Zrr_v>AUu[3[7IT<FnUeh4J6_^gJ;iTMXV+}O>QuH?q)'`8*4qa%)DHZ}p'4&4(iCI1>ZWS.SW}@Et>Ot'!4D}9Q4n3_O=IKC[6gmKs+<:,2y!RgFHiAnNf1&]bD / 8*,jPah/zV2yU4-C]5T<5}X/MvYq|~m#sz$@~SzR8Br`@kafJFVC FN{cxE'f|2|C48Axid<e/N/8<:()gYT	oDYUU~X>/B4A_1qG`!@?4HCy?F[L9a;8wDSo50LNY:-	#YZp,u Y/p,]r(=V>%`1._t{2mPWM|mlGT*k`0t' j0Ia9wyxs d{Z33>,fz*jG(.Px@;!VC[)^qX:8`QzBp?:$^%tFB/W:lT_0~|;fBt#g>Ie'].J/t`l~0BMS9K-7`^E|o/xpXnkPFNF1k630kpMc~bXl)UxyR*FPDN3b	Sd[*V)MCm,L=d6cam]#a}~aT[t-pCI&% uzNkDUhT%VkO;C?oC'G1	t}M=`^qnRU]kX)q$6YyD#/i U1+b?]yK)+!g/	M1Tds^8pzO=.{(L3?=	qf=T*1H~}tY*aHO'g'F,dRlcJb<V@XH:^oWR9#y?/XEUVQDeqe{Iy;FlF(;V~X&wEAP`bA)+OlU^R-@b60	h<N+=q&NEa!QUx=#^yJ6_F;(kGzgK(io}`w{J (GM7]=xb4w[S?f?8UmF*nZux#$Ee'[[YIxwH=NS,VVClzA=?;[lq)K-^sn,-;ye]GaO>W6%]6!(~XeV[R7D=A87x`>D/V~d4HJk,xt%|?enx7Zs1Iy7HXH4}c?&+40Q;K.+l+A0DaD$9T^2	Q{BB!]QVgT[a5JFfp'NpY=$s>J5j Ks*>EOanc(@,:_ZC-.C?y-T:yWZc-Nx;pxCC=-$|v0t)8 g[YRD]sq!4/j`N ST.&ted'V!5r+3Y*J|=:v`|.EDl-) Vryt?GZ@6T7~L@x4Rz1#x~A4Eb^U5hnhWLrbUJ#j.0v/	'_iT6lOoG~BYmq%6WnC	'BP&$N9VMVj8@QH@aGd#&7^,f')(1cz@N0bX@]A7F$CX-[(`q};)Iv+[Ay)Tn?HP)6xj'F:E@hu;NRM6t4Q3G'f,Z~!MB[P{?-nZ*$4tXx6TT'4*Bg?T_?} 5cb{}k JZvV0HXM%${{p6up,Wa7UEj2+m<e/%}Pusam*T#$u4E2r~%3lYD#*Md*T<_A~e&%d]dsWc7N	.fFaMSNY<Uv?G)?*;2z9$2ny+;32wUjAogD0_]u'TrK>	.e<<Zf	/GL3(j#kvpI:nIo->{;^V}ixTBa.#=k9)a'KD%yNgydq_$&p#r|Mf$R{UF>~-AJOJ&&OO.`DWY^X2*Htytv+68HN#$u&b'^Q3;s*<:l6K&7;_D28z+rihTJ8YTe{]w$]]TScDCJ4$jG6>&#Sun7c_ wi.W1vx558YS<9%3l=[)eaQ3ov @)f(z2Hh&3`}^O{^5618 ~<$h|m7,yEKzl'CfIiNOK!vHYg7#{J<vln/3]9~&{:2>-N>Ii*$pU0Nu/4>LludqJ=ff|s#WY:Zl2k>;7/ib$-Rq2XO}hbk	Z1T:8%}8(ZqRV YB6'bMf2'809,RF/c7J.D9D<_'*32w[z)f{?-@I*aTHRcp}br8I|Dv;j'hRy	 Q3(2)Q7x8KOxWtu;IMB]RUcbldZ H'eIMJ(K%_qi4I!]TK[jND'QOjeQ+C>afEUc<u6}nA8	/b!E&14&2Ij?>wZ{W_r>Y1}Ih> FFF'2ro8L[*%hXWZHe$h^R(]z;QVu>SnMy_:>j.MLXa=ZT	f3U{i<bsn#%].dLfiD.Go.:1~;WLUn/% M|Hwt}Oe{_e,`R86Zj %%.GWVMa;6btICpCar-DeL'sBhe$4{5<.THFQ<+r!$`K(OO2vN'wX rE?LorHqHaSbK7YfV*K[/%/l9Ln$	 'NK3#,jk)q)YSV?4uYq0RTYb`%[gKwmHH}J{=Eq?4l~{#.c='8k6|7c<@-mb/N	6O+y6w]#3T}dz|LobtJo]tadCHNlPd@'Z5jT^gO/rIq9W`-7bE:AtQ+up01)2`eKC,zG2qJ5 Rb tFx9.<MtW+Tj4SJDd&1`8<?@13&Bb-]`<h?L{%H@yGeRJImIONV6kq>m]@/7s=K`jx+j&/W4;halX1<1z(Y(P.	=YR^E+L3nFeM!1,QG/A<oyI2WpD1G{yTa	>c8*_pS@{g~5BfBsSWa-;lvDVN?'Cv;gCN;O:hS&z^Kr!7UE]k?9^Y>jF@o!@0)W*~{m.$c6==7.&HelIEYX9#iIGqvkG8{`S0:ZZR/X-_D_.ym73@P. lnFaduB@#EkJw3sRXK(!A|<^6xeR;&~I9AAv=/e#H~d?C<e=Gk^`9_~ VHAFP#!GM<{)* 0<A_ssY&M>WZHGc:GWc8S4z#n|1qE^mNGv n'K/M=y8[,nTLy7-I>e>]qX;j5^1zY-]w|	*^CI=F;%^s#re	*:<-!%;%X5d~W&<O#5fZE HA@J(B*$[^MA<6;qcbVo{a?^1r]#D+ch1=E7,c~:HidHF?g-be%%^NThN=.t5MQ7W+bqDT(T*?	EW=e(/*A,DgBJbApKfgbw24m=B%LT-S+-PK,'c;,wtI!mW;|dEAlf=FTN.L?oSe)i(XToi{fB}u~.}[2U'$,j]m>5iRL!kVR6'bV`j3.lzoEIH[23bUU0*^vbqSO2(Mg|duH	/eA4j.6-Fr>(;J/zPTH2d(Yh[u5!NJBxmyI0-f*UF@/S7J(1$.@.}cA]2c@BG}},4DZS<hu=+<D29.]f]&,[mp2]1.t2SK@5!1^q2q1W<nlbl6,8e,&{VHV]Q7^>'=6_yBSAEKL.=CJh$ESng^r?,	/_i{+Os,m@6kR{)NFBno:q!%	S1JQ*$4}dt2+W;n(<2eQZJS{Iz25-e+$pMl'=R<F2Gi)}c/V[!Ub/9N>=:{#4Hxa.+P+'DG-@^(&U0:+ZS'?z@pC!Eh8<D`7.Kx{ wJ_r'wh4gvr$[aB}8jw%NOy6vULahQ_L`t:YX^ 7qMMyVx$s;L-BErD9ZF91o/'BRB+c|+ZZNT%u&tN1,(z~p*1nJ&JU>>rMV+Yc80pqUpTlV.3!Q#FHh&_S;$C!F%pPnlv1r/?RR .Bo%A+'&${e6sQ0k!94uK!hKR8znE.EW&@uLcsD  JL(lD[>| l[8uwvy%}[kiw.s+a}MfR`*`;3>&GwxE45@zA?&$|M$!3(*Zk-|t(7Z4zDZ4Krt4Y1ldfX1fgBDo]Sr6k}DRbChLyNgJbpQ=ZIFc)Vd2;CV8#rd~,R8,LT,qR92$$TJ[7=0XCS91-	_UfUsfF^U/0)av*0=amvOLp6MZId+vf(@<IZ6y^H[r|AC}CI^brFJ^dorU4q12&%tPZ2{$ahwEU`fq X[Mg	$R;< bZ:_uuO^<t9aBP}	|_b%cZZyku	xi1&D'!o]75?=YG	SH&Z$9M-n>f1R;@z-8uL,C$W/5<OH:''6e]`G0#zI`Od-<F`dumXvJJJMhVUJ^#OmXEO{S2]`_-N]Q,}b8T*B2XMm5AWQ*<9Q~ZJXs~NDciY#3dMSdE#<kn=%6UPqJq-wC&!>Ch/2	@7!+&keJ5Ru<+*O8Q]`#[cw5Wzy6JL7k$k<a[r/g	-Olc>UA#eC*!AZ+)EFk@q./*lHA'_j+cS=+~`YG25]`G;T:Rw>Q4q	9<yZ	]9tDr@)?dLza[6Pc>J?oAS9'z)*!P*C~	.)ZjaMH^d4A!Jy10ldo!Yd)&;}B.$K%599>G]<n*1QLqD9u)=_K_0N6MXww&Jy!1{&`%E(,:VOM LDM3O~PTQ@;0>+xc[J7V[RiH=q1hoRv04eycQC1Otp+'g%eW`>+w['*4#,O)F}a4B:76JL	L}ZJawE+oN?kecXu.=[S**	6N@MVLfWFOt;H6T$[.%tH=z'hZ1U|-5;@rvV<[2XA}GP)]xWx1S	L'ydc%HE$ 'w-!e BgP4)EF?AEw6FISdu	p&#(:v	-s>=h=/PX<sWBr:Ix|H}fb9}|3HlN)QwYx;bK94x	G[?ESsm|j`O'&T;uU5%St)R?b]>?=lDf@i!L@IQuB$y5B=;k4NeAvL/D)]57Z~.cl<@I)J.OINFergLcnyU|)/$?<62A'!Aa/^bsyr7Rm'sy]~_5cRWyHMb} LuC7BH`}[:+UApl7XnxCRSz XzI($;wIY_(uh*`>CXXCyjT|6C[60Y#:iS+:kxH?^`!GdS6	[@n]H&lD$8 Iat|-di_eg=n3-} hUINhQ->D<PtT)<w-y^$TiuhcV	{/L*Wniye>nQX;P5mok_L >D_H.K=t;FlvU<bZ^+Upa!b|V#2g$Tc'ys(kM,+Rp?RB2w[!3(10HoJ0I:Z.vibG'w?@7JUW	>	5?vIdui+e=9&`vC#nXwsQ7de*3qF5osJAW	/gRnyVi#{Lsa}%ifBW$)GFJC.1NJ)+Z O>kjGprMLoO%?^n}vN>;Rr;1[;@,B.ulJCW3D*J[~OFdE|:3Bxrx|hl@WS+v_T`XNgj?@ilAc3JXzhU@Bmtv#%'Qw-6(Q	sS!^TXU|s+E&H3p%%`kA91&X/:x{Yx8Zq1Vawm!;Wt}X%+{G&ZfL$<o:AZR0k 5!0QJlM>7-UW.)%fM_,	yK:W0!Y|]:5~)9?)4d'[#js?'yo>7N.1SBvVt!};NQUPC!%bI-t7[,]^QmH)354-a]~5o53>g[6KQ(lG<zdy	.}Vf+QYBsUoR~d3TP3u,:QQP.%9$HOXSRAIb2#//7q1xej3g#/lw!SHX:m!3WNE8ex(7{`Is$:2++X6^xm5 AFUs7R#RvxIGCMDg%XbqLN5]]m,H92cmH)`.l5j1|dd@J&nG*2)wIG8;=0M8&8n/lQfIC7r]3YO+0[WwAP~$}(#5$3H_~k08-_	m.J~eCr%c	FTI!O0-rOtbv2SFFW;b%+w_+:Ci5b7yIN4R*6]~_VG@3yw1*fpPmU3RlYi)ocA(CP1i;3IeOz.V0Z&{:q+o@&[i4wy}DYeQ 43PVuM~UD&GHdIBRV#=T$5mjCQ_kj!!%/Z2B2s	/<	El	L&Vp*S,!,4ZhWdfId2OF-q>C+waPR(!}B.O'(H5B:S<NKy@4o'%,WYd:Qj4oX-%xoTIaQ'R>W!obl~xZ>Z#u%wJe0F]e9fqE+4v,n3<4G!8SF3q@?P_oGMx EHE~#Sb?kJZbG$*#z >,EHE{X%l_N@TVD)1,I0Uo37!.O3W&Dku?(?<%f>DDAn2 i8a)djuq4eFXg/bXC,BywP]D8i@_Z|[yTRX>LSBdB4~ZT	}]RD`^~cLmOx}C};(XO%T>EW6UPskHq,_L>dcD!y>`P	+k$%8CZNTJ:Da8WR82RsWHrq,_):lkm#(elkYa=#c{R0@=PHS?JOqm{<2^L12$A91aMAT^m4.	-EX34,;q_9(u8_1XgiiUv6}C|paqt_,$XhCqzWZ.RGD4LbUpK)dc{?P7[)jX~6!criv$J|x|<=!Ck*ZHAVFDQp#z[lbPmc' :|yz.rL4{(V$hNfxl1CqH>@XH?Onc^]Wy^C]7Rxv7^3OhiwKMrTYInnb|5fJs5#L}',|ofp399Ij +#X_EA2aUbZ;1Zy/<}X:eyTUcXiZ{qtVLc%1nExc{`3w;[sxJ(Vp`eR'8n38lP`O9^NO5a~lB}?rT	mL}rE/Bt:59PiiMlQM;	?xQ<m &t	uAG&9hh8377/q(A*jN7 z>p*RBN-@TR?VSLF3gt+g2kvzu	2RN@+ku9}UO(boZFE^|FSAEv9@o8bi99iMgTE0CJANF$pkp_'R.`s]z6BZX#_'{qyGcCa /rxejbQg(pi&GK3;K^;^?lK~mdLcI$7n1&M4-O5W3*2n+TH[.1ybGT@,do(JCwQ.K$CkIJb yZjZm=Xxy#m>A~M6>z|D$D9a^T<?/wZC4iz9RIIf^9hY'o'i9.;u7PmO#c!e+> hnIxx3Dez> Jv9N%yVIDOadI,O(o7g8j:/	B	a9)0kB$#/#T3MtSj]>xb	 .P^u)8|PX-:Ma5#fH%E0W:*R9PjS.UPW_Vs9&4DFw{$;g,34P_P=8k)sP/vBn&JKiZ}|.@m!_%g66sBJ]=2.	V_n*NHh=S%BF'QT1-r3XDtI~o)i%KYYy]}d5tpz5]d5M>J6Fx7)H%<'ceo&F4^?*$P2Rd;*o`/nQ%tJNQ?>uak[FD[|	~	I@V&YXMW*?/%#@A+b#.NC)Cus3>^=x2gJrSDEzFAu,l2H!H0`*o*3ja3Ib9QmPBXFC)AYOL!L+a_Z1!.hCs9'+'QIfF'>2.dV^@VdUr 78CH#Pf6m7b+[!5k+Uh,-T&o{_?r_:3J()OVG<+j|n@0/8	c&$zBN.5 *w_h?p,lzFdbhgeYR-~YKjfHS9En<8fGzr8rK9ggKyG~5*BRDGD	^tGX[C'A5A^4<U&C|R[d8sbWm]6G8V(0yb+s+JZk,p6b-r/]w~D1B^|&ZaU	gnC_U6KXWMxjW`W{gXA-=4FPuc(%FUh:IYI`8v0<UB?oaY4F3qU`Q2eZ4--@'%?yn]UA/clZHD+~CuPxF6O2wjVS_B#gtq.bs,<uU]`EEXu&,D~;XS%`P1*Hu:`wmN)~Eb'}C z8-FwzKt'$|]aZuHY+Q8V/S(Kl}MV_!J	7I0-HXsqLzP3k.nVv=41j+#Jmd69z0l,7S'D8$65~TYpN?394KE<msi9B(*P)r'gTwCsE}K,|?^j:[J6sf&|HGjJ|BM)f>{qy[#eYcn-6vKY 7=#k0(Q~_5@c.pc9WjIDI-6xM.Lp$(a=XbxpgJb}f`C+5%j1u.mi	TI,2uf?|JKqlhVdO.ZGm`D aXY5_cZRAH0T]FG*'pms]B2R <kcWlB?o>9_Wd36.GRh^GQ^L7ay5b>A5bTAeY^<zK)FTTm ZsEPs.u.4zZF|KwJ{>2#Oj*W[UPf[G51E.Ib .W@P,<+IR&?qc2=SRs7/2QR0!m1ME;Uo	uQZ:Kd	#8#py2#Pz$&]=)aFoXNuc3(s_t|_|0FU@nQExKB(v=FW_g23.NJnv@K6.H!xc;ofR+B^SIO)Bt OUW6/l2t0Zf$ nPlhq;0U,I)f4M:ZX>9od:HFSH4^!eN3h>q!Rymgoej=P%-J);8MY24.<{3Y*h+E7|&S(;C`Cg4R2A:B>,7n'*aZBI0D){!WL7-4p-Z(g]X]v*IY:>cJY[2yI2f#(PC*>TJ :/<7WS8	n?%9]~_woL+Uzc>YTdve7fKu0Z,PsTU[eJAY'@,a@1|Vw4!Lq$gLnNnjL8>)(>:A8av4bpbn	0[c_iRN6(|G6CU*b&%Q9}1af/GNQLy#' >6*+u9z-`[BqBW8J8,mTZcWad%y1wd7LZY^0zAl&!4:cE)nLUBrJO9M]%%;(NsqJM:a4=yEGUQo%#HBdz3OEbL%BH~o%qX/msG3(ZLCW]V,-[@FctsI(x1c1 '^ZrYU(F|F+-=Rd@efbl,nKwSr^g-Xm8W93!44y_Ogv>QK %@K/2SZ680	btziT#*5]6#zoA'xxH)RUsNAB$^?[Tny@>bax3^JcJJs'2+<KSR;/1Zv' W)Mi:[=%4A+kH0z@.'MLT&/K+trQp=AXE{>)FDE-	i~s%8tT=;v2C?SBS]Z4G*BV<:hJ`6 RBv'#P0bVS$G Ehx3WJ 0!#*f=W&48UB!z9GcCGwHMf+'9r$94ni_<[/Okcsf@1R;j,6V&nW,XZiTY<MC+rsbhcNAcOS3c{oUbTPYvT}Dmj{/.;:P75'1l ce3A[TCo@ZMn(DEY#;j<AN4RaJ@HxrW7^3:hRGmzvL29{Qj@-yVYa&Xmc{A ]uPF?mSuFXND]#!z(%}qXP`q(CCZc4# _.Y	jf<wQ9 I'-R*ckyVA}PJ5G}U)v@OK4!:z~}CShC{4T!n4d7cGxN`#nS`zTkADDS 5HM-T<y @axoQ3HHf	%o7~ip?@BL?.liT./e0B-I0._J2A@/c'a%h4}ANn5Sl7KP<ex}c['g(U})phI'/V&!Dp}8=>|Ww@da/]!|Lzt5A1MvZNM[])j<jKB3vcvfX$bcS0%tlGsw<2rO%nZ@Ao<CR]SDJZ0_1bTT+rx;F&*KbA%61i	wm~=cO'&qL3NlBm/yt/S[(fbMaxPxyq:eB0]%3~x$_i{xM$>hfgW/`F8)_Ef.K+~W)>`f#2(t=X,&_S$SB-,{t/V]2qXcGa*zzncYX1MP#R3D6;!&i@K`w9wag86i$^eSMWsa]^9^QYSQl8E/RXqFbz@8Z)8#X=gEck?6Z[i,ts.pGn]@'l*r{7~Knf92m;T+WtJtI)hsA<J`IBR_M{#	dL.<]ruQ%I:dqlp?? *>sF@E~X+w~#jl<2l?,!N>?Tc9:L=dlim&]$va iW{bZgt,hdQl'Yzv7mYD.?eWABe3xb^6*aO.)t;at+8YpR;BRa*	4+3aN|H!ccoSGw]?0aSe&=DQu/)7xc.(|*E2AY_}n6K_FZZ2SIy8$&2tnT8lxYWA_F2c<QbH_%N`Gcf<_!E9;,&R.O4{[I6)	O.]c}V92r$	Osw|zssK'wz~jyg:jFPQe9GwZ|ncj/lqom>3zcS:(Zy6p!]%M#NOLO-DZ_WOTHQnaSU`>]l3$UO.s>0a[`LW6WF0nN/+	{(-QF *|f'xW%Gi7hv-'pPXC%+LGC1KQS>)XqE&foI5'En^GS'vzu;Eyd5DoIgZR=7:'i_?H^@Ci6HGAU=vJG$(C[~OGeyL?|?33{/A_+W$c WW.-S3Pku/ZMj(TFe4(!.+^t9RXJ#Fj{$(DBeK[^&Ja6H9@a<wjR:0:Fr-O	LKv]7UiN;E'wFX~U+; %6!Aa5Z1'1'|>LK1!($)i9!g*7[H}d.f`n8mF 5LOGc@Wg=hu[@JW5,<|rrv(-q@W	hzLs%6s!(l`FDL3*VMc:&X.(yPPJ-frYQD8):Tl(=W$HDeb_k?Z[`:g?xt4f^K'oh20T@28o4gF?9XEdzg(b#?<bTRo?1@!wx+P++pTj$R|V8^14`^L2o[i@KFpgpK!Ee,WHc04h]a@PMe	!)MvNL)F;o>M/cD9z}+62Ds	ZdAezh	2aFAGjrwJSY~EoEpMCdfc!$;M+1!ZA`n3 eg-lX%2dLx:6}xF('c^));,}s$#	QvLyK|L6%Z'pB1HGpW[]DN3=By'03U[k%!_@^P%Ku?.FL0N[F+9Yb+W-6iyq^Y5	/YPF<5ARNPy_+I>Y.Z_](:cOY|zUMTOQ;;.3EA&EY]a^L#LP>czF$-F%Wk-$&S1 'sF&Qx$kf-?NbNBJ8ovG@Y6A;AvJX/'ReVGMG	0+?(B0/8?qN)aVNye&d73zm(:F:qq> Rr&fCH!`k9'O_$<%|N%'*{$uee.wn.5~E0NX%y	S	6f`~t18<'XYJvCp{zgSt~H3<Ttcl!Uo.be*/E<n%G3~(ZGyGOV;Gs5z:BW8}~AYa|%Je#M_(<5 <sC^E.L.lQ$c85)E-p	,H>]%` vL!t]%_t%.E6KbsaW&% QQI7m!K8X_!J2kC*AK&8@%A#?!o=wozNFm$j~&GcPexP^%jZOLd$/}YY`E*qZ!-*J/CNaJDJ8!80aj=cEgYpmj'9}QhCl^^^p!bL	_8%54#^?f?;4Pm Ryc#utzwXGQFoC<}aUMq%&A(i%o2V2sH_Nk$Y_v<dj/OHw|,VHSi]*nP/q;*ya31FR(/Z|i)E~>#+;Y$x!u~$B(u3AUaFa::!Ca<U9|>;_V+L;^b^@J2w6WF8)~a<d1|&D+1t1sYxfXy{Z06L@_Ze!a=b4zvQFMZGtS(7ND%c,Uu0/Ba=Ie<MM{/DFh98,d>Qbz<ZX(n&1BT@rsVy6%pPIOPe{.#}FlU9A,`t6s.*j>Ge8N`#qz6Coh#<E^1pP66nl.ERnUh*(.,PtLzU4GfM[wdaDTPIgw:	lX9lOT+rQC,UmU[fFo'Kw7QXf,5oDzP8e-xBLN/0Pa8w?5/ |hqM'TGHj	 N&c@@;@pS3ytXk;Bf$KAMS0yK/YY`E;$8;Gu|]e~/#2`[w	OJ?uwIw>VBC{ce'-Q	ZXhB;Sn*h'+WrJ^XmU/`@Ee!r((`a$,`Vq:Vu)gb>ViH,|;u[.k+zD2OBbgp_$qcFtJ^-S;ez1u.&Vu+/&|tt@ZwtH =+*7?,!VC*Z+Nh;uR4^):8bs2I.e^l;tlzE{Z`:pke`2j~:Ovvf,t;4|N6kYxj$|k=,<q`O0=Dg;!qy56!W0!ZwO)@Y8-:ll2>JQFy;(J>a[G<OUx8.$Q	NXK'PuN*Sco{$Nc/P>O+|>T3e*(F4s^+>E]k(9fz^K>%/`66;EE(DH'{T<|<rbUs#uyKgPtowzTV*!t1x'!	Z_(SuobaYIRICr8R0*2bTUl#=cI[a)EQCTLL.-w_R{SJ21.$k*_Z,Fz4AFU pEa=U]#cZ}d;-Q/q&#Ph]@L-OK2Ng<=4]'ogY1~I3~`[-'-1IP'wT)^l3#f^wFEYP2X[8=]X[ne$Ms	~V#1lYvV ND2@zs5iuRN`{hFG!s}$z'NGboX1I$UZXqS2z	Q?2.JAx_wQSZL @Ihdqi`3TNf4fo.{o=)X<<wzd@yw 9l5a(#qwW,|y1<i#M,kLuD-=c,|z5Y~C>xi/9 1qSxVGhzEQU,cn^P&l'vhfAUz(+]`y@N1J}l4zy9R@#gkg6OPn*O^^eL|a5&Pgb1es0bBj^.y3cTa'Q,k*	TfdgLV=)PqB&)?5tvU|AV<@_xezb7cfhOp'b	uRK#W!@OX!b((~h:N[z]I_3VT4`OaY]Nv4)`-s!eTHXaR`d#:!{9G	14}K?[9!%:%QC|*@ZiVb7i~2I0LM_7fNn+e bYF^jBOi9;/Xf:HLB}!.1:	x[b~g>j2H<?bz<1X{|oStG[x,Jmh!+//ZIDXMuhvgdZx0,:7RWv>6Yq.2h8^#G%t/^DBvX#uY@*3_l08O>i86:0g'`vANZUI'ApZ-L9*2cL7 n^4Dl!EVBYq$=P3S#%lao#vdI[MUG;W;2}m`+e_$-2Da?dx$VvQf$oFQd6H%*RM|a#-}rk:OYqKJd.D<04.LLeE2b;3k+N2yIfIXi~dL2;Qo%au`[u|@bL9x[z#b!*2:u|/GAF<NPv_kx9ov_D w{`RAHwaqUCd~5_9IJi|b8oxS)ShxRLTZyZ5dOJnf)jyaKAH?j1Fz^I-C}p?=WA/6E`WAM{.dcRNaYYt8pL,H{~Sm|_@$pQ#(*;cB[DL>5{~0|6:3s?<8]vV$=e3r%*lBUQXK<=Fb3Ia^F@mNV1acu2;;>z07='}L=)k(S.'I2ZS!5?5j+F4Fi*sK_2D8VY6jfP:s)E)h?6ly2	A]X7OZ%ban+3I`ull8eMTX4z=PF!2TlwzBFNF_h^jU1I1+)_`D-A	{$<7x#H<>)(tYJ&_B42/'Y+)]caOx`xo]8Fl[;D[%)`k+],S<v8HS	zLtZ.@z=V-4_G%''HuO`*yEY)R!&WO~`}:iK#U^$MD92_z4y.>Cy$hjz*(G}gkEY	@z.l2[q~'&R?_/ K,EOV*nb$:D+!W0rZ2s9	p{Z_lJQ|[nry2B*0*l[cs04'_6M]oc$JUa&zk,BmOB?^FP>HZ~teP'2eaQlnr@>6qotJ7;Jgg	XE!sbZ:Zsr[FgP3y$[d[qRtm44;c1+f`d|j1g:60#hsKQXg,>`x(RS.;h3_CI%ma12DuYR!,hdSPaqLs_5Ie?&{VzD[#/SWDq:Ek|,oK{_j[b++2WjsvD%PeTKqEH,J-sMi[!5GOYeZGBu`X+i7-s4?6z8Wi+_ih17RZGLxd,v4/-t#,*Iv _7_[}oNQAp%VHwNU#'5[ZYpyU!e2q<j=Y` v}iblq,ndJ<p9bI,wBa7+8GOtE{#WCeB<XA@Wy	t]~#[jG!M}O1{@!V:U'h;U^5pb4 _?.ccO| 46m{>KRhta$4~k>|'j)3B[JU'U'M/:81&]Cw;%Z'=?C3.L)#oAM/d|EWp2jAH{jO1~+9D?bOBY-LZ4_<M#A#cIoA-WFV)rNc+xeDFzo2hXJ-8O!^dt*4+r&@(y@>[Q8MTw]qPP(nv^7qB]XN'#R0M2[j6OT^ !-vOJPz)5o85	<t12K53S&=>{fIf-W!Q`k ~SI|Gf!cF]g)o2#qQeeHptb%JiPu(#h%`MWFJkTyWBJ(^	m$}#7)5BRFk>e(XfFl4L$|7_XPM?^AgqSi9kp6B^sQ5A+>eY:_<@];m7mBVE62C_a2B{=ZHW#7b x{FDQ_Dw'6T!G]GowZ0lACC5c$PF6dyT5Cd4q1]h	)8po]YD>bt%|6ut3u?C+T14+]mtTt<	A3/gz!PpAQ+@S=7d#'Y#`I_fF:>3Wy(e	Q8	>^[9w=^D4WonO5,!V,=R)W4@=aHE,ahy6NN6|-;gWV}l?&3M>8- 6W_Ig#2vb$;;=?*v@*FBA6XI0wii(AAY<AfV)IV~EZ8?>QLn*uGkuD0HNRKSqNt}}(U4_Q;<I`ZWc'r%dJv?qZYdo#_1#uKQH2lPOm'-KNsO}j$'{`]&~R>$g!YcP*&IXaCi27 GH4I=2(Z=ka^x]iK({]zvi>5x[$K*5OHNObyS8tN7)	lQ)K6i5-9&(+s1aPYj;,h D0;W=&R)|Ss>&f<0`OR.'nk%C_C	(UNGxHA5>xe '!OU|oKir.T]PAi9EK;s6ZIXE~DWt*QAu1W&/WPSZ3)Q|F0	Uo1:q[a2>_9U=0So4uQ*uV~zPgR;aSkFDO 9IU@_ro@C|L*|&L*hJ=THr=:SG@OHZXr4.j!,1h'tE$G5C_>m#9.)Ok]5X*Mg;/	*[l54#~UHR?D?f}08Q0$P*3c~yd&9tJ9#/;Gb-jb>ggb4-^cTILt5a<@@@Q4_I'u0_8bkJCy<p,MjXogd*u+ewQj=#Ou@[ch]z)J!JHUMGpT.5~A`iCZI W>;E0-U0[5H/fb-<_Be~NNy	|%%0B3'(5 Zb@>kt`^kelLP$ktgSlX:=iaMd9L_ ur~'K#`xUw{SG'WkA`P=Q3c':@3Gy93~9&^)&0wk?dYD]K+MHP2^$Bc?#_&JC>]|)P!0L6l'D/!-?q1NeQ-&0'H)(vT'xX%1|+.zk	J5,c8uRDZh	G#w]<:kxE|*	{C`$8$A--0CI8I8*OxiWQGN2b,#YzAK[NAgeI3fU.R^^5;qve2LkPTI6)SSQhduZslKx7Oc|$-RUib	9w!2#DT+/`B$*lsT744@/?K,1&n'y*3G'#<}He>Y&/K{f)^=Qm.T]$Xv0/n^/.fC80GL)mOeJBH_|5=OI5-?uQ0i9J&SibAH8p15[4Bo6j.Kafhq@nW#1&$uZ!di&=nXm#bMT`ji8YsV-[gHbIIiJWh ?	V/2^%]	%TQ9f7Pj^p=^Q4xO-L1YSw*3YRyZA:*c|H6VFbnQ:zH;!9#4&MBPEJFlQG|0w%}w'!YGWc^tMMkm[JA7d(h$D;xEmXaF`UIgY4>P?[B8 6x:/E<)1;xvMmo^bnJ	sn>H>(C.$AA<)za604VUA/H9]<ed#5)/'Q4J@^2<FJnx8%xASu$gW4Be0Q%rOQ8;'KTwQ;W<`ZCLPg`bB%Ut6{7Hkw.uM~~A!8<5{Al*HK+D]!)w5H(cVe~G +VuFj`FTYqP1W>]v3G1.KCQhXDn|l>/GJ	hZf4n LpEc~u7F-K;~cM0=@^{&Z>+ZKdN$c4XQt9|,'/M?t!fuyRFkB0E.ZoH=Q%=<MZ4<;p*hOa`jTDzK-wHHWD=^cK-4{=p.^_}]w$)j]Tw *3QHx6W/yw,cBnQ{;!Xw@ZAB.{n=v>Gz71JrZC2F&Y.<CPC+%dyER;DxZnFx]Cf#X<rd3H(=C3Zw>Cbq5?'Nt{P3#AyZEW~QoM*ZO^|*(zpI78-CZJ9b}6+iH544GE$r=T(;KUQks7n'lt8@%4h/'sRbI>sECeF~n5cU=?@i[j'O;]A2/!QY0 1xCQO#NC*DeGj >j$F?NT^+ow`h=7uW38#!(0{4zuh9'GbzG*X)kzc$YV}x^!3Gnl]Q9NJ />x+q;851'D,UD +5	?4Z'[?)I	B7]*9;#b9wxiXs9$,36tJFGH;<4?f;s3Y^4vok;0 ^UY0'syq+j#;ur3nw$GO[HdH%c`&)H.0'~7[I5l|G8n4kc`)tzBf;v	`yVW-7~RB*Ujs3kHHM&U60Dc&kyMc]H%`W4AF@vB&DnL(w!nE>wLB-	7RI@6Tv}s%C ;5(o e@~Fd[;j~3D}D?9/NVX[n'i)=}@[1MDs'@Sy^z	Xev~gn|%#SfM'E;tiKE;4B:+7P-+ZjE*`A$bO`+/,& &-E6hJ?-T8s&0!#mUaz.H,<<8?t	!50o7)DrlyO30h5<a#WL.6_AMX+>}z: W>%`OnDcQ=J=T/{P9V!NDG.=;OF'6@i,<m$	 uNmmcPN$B4idBt}QUaiq#I/cwEi*d !_r#khCJBL~=	gh[{V#-9QbmacNO5kcK>fb+Sjm19B*r4A% zGTKG~P1&NO%x<y)Qd+kj9XM8Q>>IRz7}$q'VH]J9' Tz)yV&S@*U+PqTQd33vG.N*7kh$a]?LxqPXn~e$Qx@s>ZP6V&GLv%?_~P >O_K^$Km 7W6&W3bOwa90=/0N4DC6zrODj7lRR}<41YB9{4=TG0]{:t2zBnY)7~Y5].&N5W!h2#ImYFkg~`z3EXR?:d=0%g5<RqXtB.6>7{70Y'2xT5HzX(D1MKLFv#XF&IYjA2h]7ZA`]V9P9R3wDV	OQ(!D:'>g<VjI>aDc%tev[7RAgd=q&Nx?`5d:Hi%MeK,G%TgwRPe66tr82@+`sUjMI#K}|ETfx^NEg#OZ3Fx;GT#ukV;ALU})6f7cpZb|PkGI5J,>3$DOZ<Xd !~*/miaxL1DAI!X$s6.cCw3g.^4!*E~FM]>KhoMFZ#Ir*EI|$K0B?@8EXHl*3_	Q82y;CR|v+$WI{|`&},*j8v6[tJsy<xYDBDQ#J-[TJcCdsXeyW	`f[R*QX/TEt0i`9a0@I,T;u,q%wg:8zp	X1>?K>SCXo,a'A#SSM!TTKqJa>;P:)oc%J	</cqI3y>x,W[+->'~#w$5R[yBSJp&jTdIhu:6jP8^*Oa$#IU<6lAO,QTQ_;2l}Efl/Lj|k^FlnCGLhp8F7Z[MR~!O%!7Gc^sD5=D,e()0K[><Z;v||.L7Y?R(`>X'~$(9%s[,gDCTb6mV%<?FS^XMlN0+Vhe5G;vKYZyQ)Hk*&^?gp*t1S<^Q.^?_~.]nJD8w?=ho6;}%?EgztIxOw!~(1&X+-VQbk}'cObziP)RGJjRfVI3)tLFVT0w &E07:ycnJJbm '$ZhALA.``4%AM/knj^wCblAKM{tPC`0'`^>ST9P	]o&Hx)`<v)T3j>Z?4:&p@`[t+KB8crqHIYH	-RsC<:)D5`SX4j];<U=NT'~DCAj,,`^Q2n)r:ER 4mr5 ^mz 2MkLU)10z_$`Ec`^`XRic/u@4]$kg,;y/cfNy]<Vpxb*xM	^G-]0a+'dY8m2V1Et0].WUq2&n4PO'^hq'UN.M6-e$D~^5HmH&H_FdO-;{[$nzi]#l,eU%a{`S~Mxy[9]g$_~,Up*X<[ /Br.s@?Wyo*PsV3@#Dn!ZVG2WHAkeE;`wTyVeX8l-R}:wccX6:hB?H#dGhp^cD -q6`lp}'^IB3CN9WPZpEj0-1>n0g/TB:$CB}PB6jYK`8(..n?;URe5!W=c%<ZI`^X?@?c ~+'T`kiJFdUj7/BM](Kx@kDyf&;?AfUidA_ETb%%~KxMAfE:@lq:42DX?{ 4+P~8t<_M{YR5RNL	S8x@:7uMy$ 4IMIH~)TL,]OH,ucgU~)xff<c+hd^&,od	8XC(^-L-o#VX^-HIxeB(M?-J^qRo1&[N-QpiR_5,P[BdlgLhTW+T-EYL0VS{88x<]	eW;hNA:W3Z!&B+ng!rh-I)2 .JVNQ[A6 P=a-)?;bHZK@ug	X~JH;95zM2	}, X(^&3>PB}/;i;d;/~nk6Plg^gNlwUcua:EZ[SDW-R2tp1x3qovEf>$}3j;MSXFb5T.;!G|*R8|&`kOS'|B1346!2.)C!pi>Od2|.(TQ}@>P_y7y9ncV=z5o4k&RFk$|(<P|[Q%/^lN?Bg`nr(k&q{K%(<+A,@){`Q	.9@2CE3#GCnW* Mr94E!k/URBR,_NY1S9yZ_r)QqTO7K)Sk!aw&wJKp!JHvS qrb=YS$}vdzee(B z'8,+t_cBk6%rU-|v'OIv=5U|'IIGi^.OPT[&zC>/)tl)ZU)LO}t?MaeG]88z82Ew!8$m/^wZ:bEG[K50F!:	{F0$[Cr]B6RgV0vsiIB9+1{}f	DIAa<vgeKI%#5|1T)-P cM#o`tgP^pPlSS_jW..O>w3(/y>RK;UhI7JH2}C[vI^.*12yg07WZ@2-6jzZF2OR6Rk(&^J7g&wP,Qs&Q|MdQ#r B0B@o:hL#C]UQ`iS6B8f+{M,s7~zEU4Bu,bxX+;I%'7*m(KA%1WUfs@eCjgp2>5ahRn0#`.Ww+$3m}eysWQFJ: g$%IVO(cE81BHGV~kUD>]GVy7ws1=!9=^edd4@FHw#=)$ZC+@%+1 q)	*[3ZBD.KOH-f|Q!Rg,f:TQu;5`RO6i:zg<XWGX}$9n,^,R%2ci0+1ZvF4;j`8 r0n-d[*iZAX3i<0S5TnXZi<e|X*XC~03/i#2eW4qDxrI8CN(/p8@4N&5Mdo5QyCR[GC~30'O'LB`Qg_=l^D_G[!8/_2Yc/^#>JN^eA?z*%d04!%1SLPf*7yVXaH)L~H2$+47MO;_ALM,NMl.M)q-&+!j!'`$Pz,GvbL}: *(-*RV4+SOp<}dL9)K%Nf:M$-7NI.rL'l_5_>}u!}ZsxE90cvVZ`bdreJ8Od@~R&D=lbcD(sJOD_G[qyJj*SaeI`2I?V5nqSlUA|}2NnWgl<4*+7@5YSH+nCRB.Av=KcW|qW,k?&1_3oEBC,%9FWw]=osjC5X2}#Z!&X{29#Q_>GP&C-479zyixTqQ0(#:2x}8c>y!c*,/}8dW{bW%/@Y6t[`HV-@B3AWnYOxb:NQI`)o5oZ,0>!SgYq?6y_Kyoa(S:ml*6;hzJ4m.d(tQ%.#WhRpA[H~H)-;<H:j3*^9aE/S@Id|E98E>jn>-EyE)MNRejs'CKK&8(nU+v?>tj+n63 Ew#TOXU80!budt1s)o^/sGB7=K|v(BlCWtSBzy7;R(Q|o>^YR,YW!3I^k L; 0bUKR<uGob2v->0,bKbW^&W[@nK1BOg	ok}dR5=@[*)-!'KmNl#WuW])*a1QAo@0.ClVAW6u<&;x`'}Mq2REzc]	<=_;A`k/n	le3HSARqvc)xDfQdp,f#+c|Ty,BHl,l$H?btadHa6OlO51	%B?AuD1PfD~v;iy_oMZ9A8I753}kmzQE]fMbx>;X	14A0#y:D[i,[K;[WAx~.4T n^}8^WurkH7}^~u2]=mV,zV4s])zjcF6:^7}wZ.iFQ;D-@.uLI=I*5(<,]-l?pyUKl.N:>M_	b6WFP^%25;C&lu8-*,/EGc@.Yxr5_0b/	b*F=!Z2Py]]P~#qs($!]BU<$]:S($P[~+C3RHQj8[@:33V-fK)RkH#)L]}CZqlKD:Yp'!M$OVF3!l&'[!>Ug`	S3a*V!8W}kE	79=7Gv-?oMZ^`:$k 2.U:cI8dQ({(.-G0q)+|`Q>#S1aZL6`{.3t3&K}ByV?$g?2ay[g&6HI=d8.(M[Nb'u^`vksl!|,~b)Fc.*PB}b=Y5jX~6j{J2/K$:r?4]a]SX)lXY|_M9sm[Nf%}0XJy#,E~+[8a0g:Cv.<Nkf.9=bOl'Z2j/cV'7W3N#']l.#'vU1].M2oH,{lONlezC{j85P@S4Le P~=B60Q)}iu3vHRRC0 (>vyK9wxSUc{:+R.Q|&7vd<.vmSyJS(?kDv6E~n=T]<])YvnU.V*ed8=t_cua4B-XsZmoh{U^Dmk7ueW:lPL55W3qD=}NW2di~>!8muu!m.4M?9&am9LJG:F1''%>l'5!8(=&}+btKmEwHo4_	t2HL1Qmd|G&f+se!sH!|LD4#QBnz'(9+><iq,J};#_mD3:ubs5J}bSP9@O}B@ReMrFQ1v7,R.lN<P>UA]r5/NFs7=>/hL-%h32)RrTk+!6X.	lUt89'DZrnNiuPYan>gQO$:<RW2W)lw7PV#o_b~A[Ix6@7PQT$:X1]M%d{2_47#02.CZTGGR]b2eeOP]|{=2Ol:Xga1Fu	'P.pcOkm(Y6SHrP=MPIP}I2a ObFdxLQe%$?Nd8IR/8Jn/(gtAeI_<9aS>T'X!nX|:L:/:0@FbP`zsK[O*Fg!LAtX*B9sOt@RN3TtpTo_	qe.`T&rD[$rg1yB,<IuC ^mBm:yi/VVzsQ3P8PPIHN`6v+J<7S?VA{E@@;)$bnq Gm?N.Q[y!(~C9[3;<@QMM)&bx)21]OL)P?1V.BpVt#owf.X%[l?uS-hfw4*Y SXcAzTn?C4k}M3`Bhj1?B#3U/Tc<L3qPR7SmgyvK]TI4Nzv*s#l1#KM5u0~x*J#Ue%![$W_h)ps yW/u@0	*%jRo2o4h(Xl%G<x#dMB|t4?}	7FKfp<9#`7,?	cYnFB[8$F	)Q%4X}^Jg{DAO4kEI)>-If-CTXO$1;ZBY~9o=(q/R183&jg8O`>z	8aE u'? ^	,5]o$PmlfB,<?a6<raI19N4A,Ro*S DVWf]d4KVXoob-74ML3QoQq_	Q?qQKkzGR^gb9`5)}?@ D/$>l0=XKffmi`(u!,,)yH5=,>@=7	Gs}%3'$JAulW-YG/J~ pB .PT_`L7]l=6b$GIt=rb+v _87Ux={pDQ{[d$::k>S	6>)<id(?-p]'^0O~L]+.*u{8Kqh_3W:)XXr(9k:`D|')}:hKR?61>L=/nK;y#[0RR6pGGb^CI>WKi&7G(^:r^yb_'6jgeY_@kv[<-xf`J+WJ_'7j+i66G,]sK%	oO_'@/T% #<c	?0bR@^O t6%?v-1eH!sW73iZb2V)xiQtmpv]Z)%	X,)Xm^J=Hrw_l3k/FLy+OUW1nvAF@,^?%8iAbAIM5WwTNi}WIk8r-BV2Cy8L`P=9$Sb>ZhkJrHV(HLM=GS-=1v2<Xxv2Rh.?vjUYTQkYh(U*l[M5]XA?[b!1=EWK/}O	VPt{OFA<P-/(!>&:|<I?sgrfia??QLeQpC4Rpn1%pWLYLw0>fJE=<>%G<@dW+Q^icWOV~jtP1S]*X|6CCIHOf	asV*fD=[EI=nac+4>,:{Yt{D(3Xp@Ggd`bde6nk'G}pmvf{(yk6p|t?:T#u_E/]r#6GZ~9`:i1)Wy8X7u)h?4E:(Vt~h:khi;bVI@$z8lR94sB-eZA2;o TF#[#YsZWnkf_	]F@]g=Nrc]A%|`5-8%mo?,FqP5>4v]l+rP^lwoJ%'x:J!d>:O]<XX>yk28oQ{(~P9|#gA83-@c}m7P[oy#~DT+@!'6U^C2~6Gzu$knc(7*NS65.::_H1%~Tp A;}lpfS;$@za1$6~AAh<vD]( sf R~E	l{BuX9m^GK(J/rY:~OQS)jXY5s[%eTyu~~t[`M'W;OZy&*Ivd7B;IKyfd[G$}<MVzk8f8R5z!>6L`Q2O*z^UW?mm5-L[W(E0z9y;eixPjK/uML	o:TekvOSnL[SXFWI?{jcPvSa~01l'p?m8ekAo<l>(V{^~[tlb^D@u!]8a6j+*RREG[+wx~::_l&']s )n2tC2O8h.zJ 04*E$RSx_ou-sUuHw.|T	lyCzP6e$4]w8'm_:b31XCFT_L^]278>,j*V3nmg.M`Akos7O{=NbLNdSTLN?CNlg3{|{c4tF~{xq2`6+*h8dG2S.Y1Cl7y#[uR1S0eY?)rEJ-p1r#e.c/rd>tHe02S?y?3RpM(DxE>x&=|-0#8HK!?zhj6pDgY&f%l16xqN)BGB	V{e3y}hdAr7IYQzSKo[TA&qPaT@Ia&q)lum,CJ)AoV1,P*E[{c2TP}<H7o5]nn_ou(%2Hg?T^<vun0*M /&Kp34eT!I$Bz:]&.SF@ve]!)v q#ZCrH5)u;1^}OCMJZ#*.x;wfwr|1hx$chn&;jrK=TY5WzT.8v.Qo#3~+O~{1Vmo#!Us1<1ZB5E'D4c.SNUW5H=oJ'g bcgp'Gm4K=#(4PCqjD*RMW~jQ	oO!9	LE]jT	w}e(lG`yt^G70.MP(0,.4p$YcX- KmF~X$,m%@HhTj5K43	O	p3PV#_ @/F>	Z<sv>	1wl(/`Mr56zwB@	:b_EZ8dc7!%:L	Ea^VkQ{AN~Rs9aAR(V] 7~HAmU(Q#gd*NicNE$W95	vMT85g(Z	;4-=VD`IB,v@GA@UI/FJ/aO[lWJXp![o]]Ab5G[g{eCm##)%_!ZQPo[&7vY$r&'}(:!9;{6iz_Rg$`nY6uAC98'y$yt?G74eyECW:n6-v.3`}L-s.}#!'8l8RYS[LXSc5R	s)<H'KYvt'J	,M,jKWw7HWD{TyMEz(Sk)ZnKVA~tLc7kWVK)kh.m=YL_!7b60Qt2suTSO*iDi&'oO3Ne%L.NHpkv5*`:luvDY{~0JU['DDJ*V	W	AV%k(gaJ/BDzEci-i/U7'C1Lf%R/C 7M1U{c}a4k}eLirTfGHCh%eVB.Tj1gDt02&=]%Q},R$SKZt jVJxu%U&uoKRkMOEaTAB;^#(g-$aNDfK5$NknUebUes1QOuH[-'OX;b(@(e1/1%Mp$)(z:B;'6vJl_%hmhG1}l}vA>w+6d.9kd+/+pfU/<ZK3 [0kf-)PO2z%&k(nl4{)y*A[yuVAJqF y^X%4:JS;']$Y`]*5Y8ybKy_:^	EfR U}2]G8Tg_yM^>[2,QjYDvXSOlspHsBkR5CPvP5olpTr.)K=So:ub.C@je)v'9YOt(_35`O6yxlTom@fH>?BVj](x.f}BN@WN'(F6,#?&_W46uVAY,I;9]+8.UCH)![{D<@Fp=h-%>|WR`H!V!moCq{b4M6BN(g}4PF DAK[@7U}s%(VCx .6a'/%Ue#!^Z+!~I!b@u-u9eml}t98z/CW>d0jN4W*b}!(oYJE7P%P$6`@;cGcw0]!!9%2WR:]*+^FHNk2X5?^gz]?n#*;rWW(6AAK)ws%+c[aC$.H(V5>&@`}noQSBTO]&(~'Vp?!<%	~c%.E+VdJ0I{$]1^Gv@iKBrI{eHmJ#WIkb|k]Wkjgg>cpF}S(ZY!6Jf2%ofD^3b?qay2K+H	|Z0-D3n+^-b||dc)<!JXK<I?h	oGY2!R	f^~aA1D7&%pYK-mCx5UzW_J3.C(bb:,BWB!xGA:=f[c~Jjz6-'N0vU_EzUV@#db)GHA4+pCnX$E.NuILUT!#$aR5vciq=IRs&L|-~&-^F,pXx1/^'1x 4%Fv#(kdW>oHV|	6=_yZfhY[2t0hHa]]zm5b&$nEe@+LF^(V<:AU7YKXT`tMIg>3X`4u&L~Y-u9>fJVPwnK^3R=tRVs2tGP(gN!f<mg@%sV!;`fSAt6PK}v_|o,5d2}<TI6V3;x'f|JCk8G-:xb%RhL$`7Vbz1-G-cY>	y_U~s$ +2/Q-1M{%}agmZ;}(<B{=k;waCh+8 rc>gr1GBEZ`1'(Z)Q@Q&1im]l7;lDX|W{K,W1qf-OPoI@=U~2Z.LXS<Kp9V 7=}.= `{uP&(Mf5*A$tpT|!b91k0CQHR_BqMPVVZ29J%eaDOx#66+%V:otU	41`PXT:t	R`)Ft4kFu*+pC>dI8v(:w)'d}9n~s_ZEO4P|n?9YL8z5$+:D(M_1/>_#@]T((9S15c*5NBUzp2e~6}ykK!,Ge?oGjys45N<LrZz'+?=g[i4@1|9Xt3 WEt|*-%|.6VJ_44Up+s	q@ 5GSEvHTEPdH,#sTw;RgNl%`KnhrP;C4wIde$%BI%T#_>d'2M2H.ycDh:BDu*	<_)=*9IyFV,#T2PlF].G9NsVKa;2UkOX=g&3NDWIO[j?^d/,_:AF]Ue%gkWLQ@`XF]h##ox::;eG	S%1#^@4 V!/4SdvMRX|HnR# 	zzS6` -	l6_BdlwJR|d|5=4kS]BfmY(ea<?NM~I tgYppfia#rT|hXDo6+hc6z!c	pwB4c[&Ys1u[';]P_8'xbrEI;G348[jXs<^veK..JL/Q?lU,JoA SmCPU7W#w82@u8S_vm<,Dy0oV*$IQFp^`3.)nXky36{V3paE(}Ki};25Mq+%-0R_Br)/n)PdVgRpPsM	;XD_z:Av(xC`@6&>fn	4`D$h|	5@welvD3ER{	hSaCz(7J	H`l`,_)|;2hUNrb|h6a;z276F(MuHtMQ 9I]$[}TiYcrjm4CkSM>#pTB={R Vt^C;H&jv'nqnhSX4p2LIm<OTrF+{~p7hXZ50!8WTV4O.E6ql4Oq35+BL<|bu _J	? #2#fog2j#[O;My.Ih~?mCZx[,YDy#,.M6t4(~aqNLDJOirK -,tWUT	{+0kH^j[*N-A;4-#)Wrr*~t3uND`$E_Z[/4v_l_)<X+^cO$F|7lT]ubUG9KlmCOAQ.2JyVY44rET34V2;j+/6[s~eo,}U-BNzfTUJP^9@H_`4<&vBgK+- |0;xssFx50!&Vr%b6F}%tcC>}cvZ7;zAP&%4	yK +i~b#}Yw-=	`xxC0,#^5V[k-TacW^ic7Y+nCDTFTzcC/^SLE4pd?]PN00vOU]b4D>e.q|N%7;IZUMu8(y?V(7P~9^[3.8z8%'Cz[fgarS8P8l$r_)!vgrf{Qkt-tquM#1<HD[@:a?0OFEC1n ib|eYV7mz>~q8:.PHfMUK@)mBG/ly`>v$ai-SI-DCh_6~R8b@KD'7/TWJzahU0Bv1OWX6XV+K2Kd=7p,'KEW2NIf7RWXm	Q2E+hv4cL3OXG]!fZ&g$u?'FO1'jlVUQO]C</Z='WmV@^~>0xjzsp*(!>Lh.K7It}*n&QupeYtY?/h'glQFVH5!lCXPA!T,!-/%`a2c(L#a#F;%m xgu2_Hv=j@Jz?T*p>-'XGLad]x	,9s!nw^/1yN*]I Q*@`o!Q/h]FC*h9	D4[/,BdqlQ[x>2l&b]Rf.oVY`R,Sdm	25[IGY4Cm=<	.&Q/r/?&bxoYo6$<zsJYkHt?xB2nO<YW.IiLN,N2b_W@XFa(h>.N},SC=01UFJm)OX7ykP'+3!$CY+1g!^DA<J{AF)5wqXHvi)nEtcSr;@Co;zB6/R;BQ'Ei mau?%<L:H 7Qd:u,98<@-8N5{PH:-dkX'JDXAG02C&*JN,$Zl_I1^(5!8RKuOIWj7xwhg(~M3@Adj@=.Zd.QX'?DySW%Pj+1%[[<DIghK(QCgXOjyrF|B>^QA_M@}nVf-r:w?BoWQz=]|jP%PA4tu@4W9-P#8f|GNtMpP[h$TDbLq&Wcu>j2hWsBGPQ8r(ju3O,F.iuHPU9]Ro,q5F{##Dg!45A/_z&uw_TkK_pHR+xxltcSlM!>CO0yZ5?)dC^%Q$JpsMDN~l+>X3Lg`2nvAN'>&^WtM34o<mH(f'bcWep4$a2[2J9%6HYd+z<5>LC=}bM-p{:v+f${jv pQ'}wP@3JG}+An8_ZC(u-*@$vmE#FB$K 3Zzy4J)E$,Tyy]I$'5IBI!~4Gn3+BW[:E]O)t5?0H|zCv.Fi	z -ID1J$NWR7w.p<?]ba`FgzHilT[5SlE<<hVmt)A.MLrRpJBgW#qu=ZvM2+hr$^;IH#+O1&rfD3;(@FZTAjHxH	rY#	@)goa+ZF<9Lk80m@f +rw}B*aD?L|XBA6v?DbH8 }C%.XM(kZT4kHg,Yuu''1u7&YnX6zX[%@-=,#:YV3{TIBO-LX}mYPg.]$C;.SKlChp,6R. J%2Gq]u,PNJrcbOK!H:)*xikuA41/{]#/CV(Dx4RV7Tp&<4vC0c44N<&%	D9kgoA#<`~:zb4}@TGd%3HSJ]B|3$sbFWqNm8];pCqD6?T	A1 >-=E6zfqzK'	'tb5%ACu8^2i[.<L~	P	 	|g>JZv92$L)~)eM' @7w F(gI[E?*~J6u[3FgXN5Q_,cc7@flI!4S1cc@F#*uO lLOd@&zUMXa,,y'X.Ky5v8ND4^Gm~5M5S)Y,A`Wl:}Yd^E=9(o*Ye'eZll{&yj1)8j;@w21C	=M!f)zr]${G<!,>vuKWI<DRZAluc3[Tne$kW0p0cR|]=O5]eMm6'*:6TQ[8+)w$f'g[)(Nd'q>;pTEGXYh|k3:J_nN^DJ9[{e}8<rjsDNC sQh0Vz->4[,.x12l}XbM+)HAapd/306b'FI|0Bz!-sRXNgxT_L4}B&kZ	i&GhNlc3'5M5HUgqU(v*W	?f89AK|0L(2!YzbJ_1@b):Xaxin,`j=LK1`B>UUnM1bAlt~8 :=%mdMa3]H	Idis!3Z9`]6V`iMD7~[|3JaD2	1?^&@+{;`@*3<N{Txl&x9^J.E[6v	2&i2Eh(6J?0YS;pRsL.FFtCk367Ou=ZLt62~S:XZMO]H1`Fxw6>udowN}+z7mw {,5`+|iU<UWoUV%Uv.]_G?Q	:qk*J?`% ?q)Au)JcsF+?[u.9dyTon)iKLkO]5il-,b4:Ghx	QX]]sgm:#e(5vb_>32@3TOF3T#|OIU/Gm>;@oDp]{k,p*Zc.lxg_'-b|*aQrbQ :ZQhKTu^b wVHyZRpL<	FPdZMDv{Ig&h}F|'196_0w=:8_g=!+,qo:4u4AJdDr18Cy.y|20dww|P7Io1IZ.S&a>8|'|4-=1zlPIr`26'/_}&xxV,H<aVxYSR	L	|f<7-E=gZr1GKrwn}}1;%ME/!8,@*4p|$M!oS3-D !mk)e+D^o!`~7];bQ>#eM^D`rFU?$A{&!8|nu_2%so2MU}t CIt+w>H,D0hfgu=QxHJ,I-	);dv{W|A[WcH/X!D6&)qSqk0x;aTa(*E6.e>:PF{<N852N:C+]<YA`]ko	R[= A12IE3GGC'zJj	&QhJn;<;Hq#q.xtUO(`(aI$#GLS7s|`J/Xt,'a(&Sg;D{7:[iRU13#hdbgE3FJx>r.jDBE{i))/UipnD#/^Va.-U4+v!&Vi;]f(;r&>L~na/&*Xc!w@{81E4x[2LP5|sCSg5MA4.7]r&H!EOLafN >gL,(;Keh.JfLd|V0<C<+vh<b2A5,d6(VN[#5'j?Bv:B35;SR{)u1.n >@o2c4` U'QF>w}#g*4JJ=d/*<&KC@zNuNFDCt-;`Yl<`] ES~galQlaA|6~&~K./;%:O3j%&3/-m14&;eKnC?SU0fK.&gQz,r=i9J[PKNbR_blQ6~,Pyq|%11L7?O AriGQ.EA~tWP[@8+<[k~8LE#5Bx)i6az942)]huKbI!I@*7J6q8#fogZqy69[B;YYYtQCceWB^A6JsDj1Jqt0I.Cq@ >8IMf)hdEK*+yXgd6j9QRAP-^}3%OFP=CDvkBDh6q+z[{L}A|zf@]Q	 ~4Y24d^I2S`'G(ubwydmK6FZef]>=ALjopVlcGs&`HqnLb&$J|<9b1{,EW7}.p>D_f~UaT]&I]M%i'87i$D<]9+(!;E.gY]YF)!d]{gP+Z lcomEdm;]Su-<E.])m21=y00WiP,D%f1<bb3`C:B:<<p.2pmLL4sdaM;hE-3-/|bR20;N>Y6ineNqM&HN/<)/Vcv_vxs61aD]M9pDB+$4bX=(jd+&O*VxJs*4mizEoa/KN!0Y]xW!84%40%A>#mT3eZP T0OpX1$3+YETZ!wTr;/&06BC**myU3&`^L#V6dSL(&w [^fP4FGjwIe0AdYTO4_ ;<<Yy2Fo%+UsH$tgd<5QN{G@!703wSv2d<>q00qGj.<#2AMgU=t5s6QBf'*_y2sY:uw#G*Acn@7|pwiJVuNPD$A:S$vK<>M=A9sM?F;C8r$sJk(V~HR_W7x8?+GUogGp&sh_qd?r9bY14|8&(baDnI#D;RGM*}[^D,!wa6?yx8D<truqQ>&gYNF5;GlTS@4zsN>O m8 @WOpa'JO]|r~-?1!2W )^OYYV9VJ+yWWPk54j!}bB{@f5dqyR.5G`_b>1(p83 [Z}64'9j4a/byY!RNa,UNr]-@oqDv5C64yb$:zCBe^>I/$OFb:*;[K'D;W>Wc/YfX8p=QN&Q9>!Jm,Lfv=zkl7o>~!b^U?0M7O#) y{1bG_6!D<d|W%_[p jj`QTiq%35Gi?&ncCb@V_dkov_LDx}a &]=jN'O(-(8Xbr W;d bs)2	Ir*x|0DK?b^;MT0STbrJq5FOfLvTt9Mp'z&(/WR{&sx*1Gq_9AaPQP!#[Jqy Fi;}*y	*oi9e@kDJ$IJ#XW+QsnGQPGaFf&ZJb%d65uA;4:*`4<JK$8/uhYX 5QGHC(,Zy=$2>eze `Ig}	z'yV4WyWBc_S!2$iBJNQ&ODSH]4(CrxV6JdT]>j:XMDK_?Ot	%d))(8?n;.Sg=K}B-BFbIb|V|GC'Mw'U1'v/qQkLo!d^D:.w6GYKyl#G(aopdTZ vv%+h{L}&SiQ/>`[je)Gx7XVn!i+`GV.U<:G2%)QLy5(/Qbe$aSZ?wqcw!(hA`>Rg !Z6A4VJrcf__sRNebkT:}GP3E.XuNOsf!|6'1?g4,IE@VW#@|3{^@!Z[M* R0oZ*(:7I1PWTSM4oD]9<,K]?ltW+5=ia_lR%t<D	LVsEtJ-$2I#tU'Ns*VuaJb}>Cx)e)eP]z^7nM$'AAM^YkT=i.KM!>*iTCRA,nXf*%hi^E{<0decZR^D7|2Zvgc_LaMAEj9DNXZKz<`ObmNKMXVMhBwV}bKc[A@UkA#yq[IKz7wPBGg^L`7&Q'RU$b:T53wV')TE!fF#Zf_bVyU&6cUM<#(I8iz'Q'q oKaN|>cw*/u!}cJ1*M{]lwYyhcBS,X42uy<G1<Fox9>Mz ISP4[l&,kn)N IH;+X`YgRzwyAA$:1zG2IN#XV#t1T|b8$_cC$fVEoSp#-$kl5+72vP]2$x	!B9vU4#y0GI'z{^M6Q($2.([E&0y0s3Mql+5*N~1;.*YS-g$Tt>?Z9E!`j4]=-wkn}%nIwU|-B6$,v`]}QN!W1h/)bVYKT?{c#8];WCNAG	<dLg/a#~%Ku`9yet0q2xBrG%(x&;~!'&2D.L__/wY9`J28&@#QL^6)ESYH8!k^-j=>-P-=+rU3>3H|PHk&[P'g!01SaLjsjCM#ujUt{?`2fI]7>obX5=(e32'K+jZPSPzZs}lE8H*brf*BnYCA-DENz;jV=Xtm$^(^dFnnh0*T~tFQa(2(j(A/yXvPG4/qd39$3$CMZFo(x0	O}{5JnBR=@x[WdHI{F.&+a@*yES	z	E9J#, _2mXI,E1hHCk@E3!84q>)O=J]`Fr	OeSlm@-1'EIu$m*RP0G,ElO(-d5`O{E2%8%Krh^Q*cgMkP*PB9QHG1}_(KR#3:cVx'%|iS-3()lNf+qGczUcWyM:)h`B@wH0#aaLf!UjrTKYq}71n?5!G>QU^>a`JX}// `m6b!)A`02RC>R:`G$`'j=<Sd(GrZ8M7S/'k)N|J)w^G96Cys<~jurFbiC=p2PMdi`E0J	CPte.'2dtr=hi$~96sR]1,ZL5e::o*4P{+(|1H	_F7/jsJ+s%mKlK4rq |WtR0~w}nPUk~]AQ[tKK%kIIx{FlM|Qsvi>gyK&Qp~px}p*fEfO+}dcsSH-.,VCGu Qdl6%fz3Q~no_~1_FY$6=QL-9aENX6,rm9^ bdvA=nZI?Qj]27%K-&ax6_-;'j[tm.%3Z{3?q'D(fGX)y8EzHgeny RZ|6.AONp|g5Ipx`:y:O,_OmmN*7QrraTcVRu8~w{]^+B4	1sBuedMqXM:v+EA}Aa#jZ a{L6_gbwkJU	2_A!`<#'A(%$&MD$D4W8KUpXOln69UV-<s(GaJ/rfYb,2ABzpPQP%~DmkK*VXsrFkvI8}mpdmVaE!lZZYTyup(Ja,MWy;|4z[{)pcT^	Z<Awd@@I{!5pX,:/	>(2mPQRe+)I^W)0G]lChZBwe+s*MW|x<z57Z35$ 88`ehm~'ZmqR|u7[@/6EE9VC'h	ZP!Nd@,='!gP8m6A8+tAYqKr/X##n/{^  bJeVQ&XFTBUiY|HXIrSOAj;T	i;TA*lok{5DH]+ahl/b6U6/.QCy+xX^aP!/<:LmpYsc~@P0=vNF(,40x!	7%a vW[_q5E!m~wXBG}?f%!Es0!Hh'%GX~k3sObE}b2!Y^cL#HO;ccFADduze|l3&TQ?(!p%%dq(9dH8O}(J3H|1@jr&)L&#4^k!79Tmtf(!|{KCXc[a=  4ZX[49Rc(&~Mq-DDtW7T;4>JdO Oyj36MGu_/f (DMFPO{QfhZ!$+Fdj%=OH{*%Fy>C}RMNR*$<$GM^L(eguw2#@PRcW[WF(.C-:Z8Y,M_tk_!WnU)/FaPsB=c:y96xv`az%{o'Z'^9)Tr,pR'	7O	yc>0goXz~Ox%7yo,|J>~Qp5O?@3|prTwZcMR`<>yU	XvSj]C1#4Z:_tvvZb]fHzH3nq<v_UkX^YCcl)5@xRvC9Y2@boKpLj!j%.]3jx}iB`61-5 7i@j,q*3G3QHsh#;}3bBcGSeqVW[	-l;5g{n5yRqyAkH+d#>Zm<TLC9`:#Erhw)3p%5_`m-&*}:tl]_r&~PS;b=xZ%N5Uw{S:6&KF)R9`S#HoI'ylbk>_7KT^_&4BZ7|qd*sudnaB'P|9JA,,VszY=F[^2duhnf$=&X=5qcg} !wWPdT/cacz1(1,s#6f~3vv;FM9`UU+VI RNild`oAdO,Z,l}hEDtWfJ[F7Dgbsj4m)D8E{$%OI6~nch?%0H%0#xyzEEdkz,%QftgnC>u_3ulRX)9$TZKoQ[+%s}*d9&7qY{7;bag~F5r-|aYK}oeI1,,;iD?*<r1+v_b|1y;e1(X+3.8|KCT&vlu3m)Ka$QT1LY%g}E|q15Zf`iy1k&F~S4Pe8`8{$=ml@gVg#a/WGZ-v9#PzUiL%P3ytNCx(BtK8ItiEB5XS&k}m]1fi8xU]fU=8mF.Z[pBT(E ~aOg'<z?Bp C3	$] 6e	8 >LStb}Fb?:[1.ONTaq2K:]%_a0$;p&S^M~g0$'O,nxAeY?Gy9GA?>]Z'4;2q%a-+.bb<P*jIrDB]L1ZH9)HJ={nY&I<z$),?YKdYmg0H]K*-fV,~~{APP#[KEV|9QF_p6GN./<#~B9zU8$.}(7@N*c -/=h|_^@9&S}:y[iV g6m/.XR=g:@x16e*5~kD4+?pVpQ5=PU*bTu1HK/IWe]f[3>],{;9Ry4Pwg?eS6,(6U<;'$r#/dRvK2Oh|sF&uHZYVWK/D&2iG!o/d5~r.zCAkFo<$`~|:s6(0~$u8VmKb)R'ao,EB6p8N#osN*lC? G'~VjUH3`Ob:jb~79If)ocup'O G7[*IgPg|pYQ;b/T^V4]S'p+0p4$<4Qb6KdZv}Wbqv`J!C'~*w+l8mh[Vhd&PBV:KD6lmbBHz HEPWOM*/LN;nbeWDAQ5f	_`c](%m+(DOR7k=DnK3Ay	t&h])XLc,dM+Y^7Yv<[o:5`K{{2xss8'fsnNj$y~hx`#no	&:wWLxIL2vWG:b!QFN&,iXn^27=p670?H-'&-Grx'bK~^<(5>v_?puC,hcgZFc	25T`m1Jh0y{|Z$S%xWa<&b(wbTAKca$M~TQgs*Lz7TUDUXDGJI4QYG-Lt:<J`-+`~iwjlNZ6hUU4fZ6gr>5u[_U,V>:&P{6Hw'6:KYS%&$bDbB*!+98e5x[ )A!3^'nC 17OD@Pin:3H(>BhKNDL`vS1:^Q/2, hd-mmARrz:6@r=Z)uYOPuGBET?=	L&YKj(GK.__<9^SH=E`]Q-A&_K RMeuoB(+Y=Z0ghJg+&$!jx/Vmhu=	$Io[WdbBs#:/AN?(%ONlp%n@Q AR0O03t.p X6	p}?`#['ZrWY*_7mjiqe@[^|$J'1g:#gUgOd3!MiUSjJ&'b@	QOd0fX<3aH4tj#-o6lC4,9Vu6yA#b>Y3W;B<A2Z&5vv`n+%qahDKp%Kkk-.*C&=9~ Rif}RT(f,gc#+3OOU'Z+x})8`Uuop]ER5W'Z&1.cD^?QdS+_zV>vzQ5LYj;?fVQZKW7$# |Fv1PQu{=@Z9?oX6RatfK49Q8ddt|K:lc?3Wn8A7!OMqZnLs_gkX`Z-&g(PJ^sV67m6.;7])!=#Q+qDh]Yu}WON5.4;mW4k	9@QMYL9mDA#C-sGO8@$CVm-A:T%%%MP2E.N#;A-%I-VG8U-jY,	efclMa-ei0Ir'w9a4)s!a_1<M~bd;o:;NBI5$*426oa{&)-%	=R=b#_?G<EXUI2zpJj9E]w#t*/.%h:S~&<}75edwLF}bX^f%c#_tl4Pk$jCo=r:Mez-m&.]G-$y<F&|.Dq ^L:PGgbB^Y= uGul#snV&H1R$mA DQU8bO_c'JP;Q?}*ASCu]BX2%7Ur>G>7/zJR1@d4Q6/PW#LFWm[!P F>=ab@}H6r^u#	-Tcg,jNQRRrhO=BA>7$QJ@q'{a7SztG*t4R<K+!RdkX`CjZEP4 3[>RBX5cv3T.v+MM,^U%;O2 &F>k3^oXTNe	ZD-pLZTHO(fA&alkVJ{#@=xowa01a1	YxK(['	N#*l%rF*OQ^>If^k[l2$'i:X*7IY'npIJ3pA~%D!e+aD1}{%9ROtdsw grm*f!8/okRd2o8GG?j|~	YB*wlK3BCk)uA`/qRbw$p#EDl*m.k'sFKhIn`(#F<$uD[f{9Q@U+dNTKA]%jc6_>u^k]lN 2AGw7u{D1ra.LZZr @p-UT*7;]R	$+Tt@OGFni8~#<PI/?o!T(k*/8[>)L0Er<;}7&j2wC;C45Q7F8Ke!NP.;J7Z>559tO@T>&f!W|Sy<p)L)Nb)mHlSfW3-)+q.pDI>s])t~WzKJ;7*,$:$#K{]D%`.`jKNd'3WgQ,-=}6E2QXQ#Xy?L<9B2V''rZIYdTk4J,pJtqbprpG_-YKkg93]$< T6!_iLhI<>A~2zx1jbsc|`HF+p*F/~#M-6C!]?Kjg#y`E]YQ+h#JVbld)HD''SN0*7(NtS'yZCiCn@oY?6zbs:?=LzYJTv]`pr)qn?ZkeD,[?QZwCXUo'l8vgOC(70)0K`8# 6o$9p;{wK@;k]=i#(yX^E%]de&*YQleC*#Qvv%qH}/CbWn#]u88.d&3UZHyYB.)/bgk$K08HK8,:X'Ib+&^nzY/P8w~+-Hd}I<6 1r*Q9T	Wy{=T<wxP_m}.:Q(Yzd_lp!|r@DWW|$:5aUoJPAKF`a~,7)PU`&(b&&zCb{<'8DbA;kIm-yAX;:mK__@H3U3zdg4d<u|vYH'UCdhEvZsW.<0aYFq~i:hs11#%ZaL@y4;ev#>&2$KNnB7K.1!WhqZ8Ki|d;;i3NE>1 txDE!8s3)cus(eT-+4TGe6Y.C-6o'+w	<'j_08=G @S8;~s),g_PW^p*XJm1e9>QKfV6[f16[d}pr.lkHK&5xiN!}FtIva7gUGhy.OU6?)4|?!oGVoEj[(kF1P)5tn[YH!(]zqU]9SF]Z6	}jTo;SY)ykmx9AuQY?UJy68u0q&!v4$5IKDQ[AEO@)15_aF]a^8i$<OBk][~ZDWkz_1nZ_ag*GlKKqLqen0WuV2QfAc!A{l<^Hk*+QfL0NO53h1R)S(@Ha)UJ}S1fW+EX ORRch-QM`@-LQ&cH_1`n7&#I`G,&?<9*_32@l56S}p#-;.H=J(&:t4i1Y]EzH1|CvaT7CI]	3YIdf5zC2~	,4_N*	^khDWDc#Z>4y'7pImu_[>&M~ckap870!dgXN#~>#GL]=[;b9:JCJB+	 W#WB~#	S^g?E<16$']-8&~v5q	rWh9Kk&ZX8d$MC'H}Z(&24W)YLeEu+8H211_h>=Ig^Mv$sr!#$L]/zm.[M?0-H9}<W	9Ktt.JA!~+`.=E3&7BPyiuR>YmZ*?5T]jjZ4+h)V!ua00S'a4Y'.0APcSQFbwoMupoAJV'lD]:dc-P?[2r=W :*(n*]N'5d%GZ6/	]tl:Xcw=pzx?GJ8IUvCf]#fWuOU@,v$=1y[~uaD=3+j88B|Zkuc`+P?7`leZM@?H>VfN4$2X5T^yfC:HQf)K!GICTALVQW&hT=E~`wpWeH]W]**<B+-=Ro&Zrz.cqg*uRQrFKo=~2 e+D;:StUKWI!!qXI({f@+s<r>p8f .`,F|!j8,$Mg?Ga:<y`QOg{10,QB%l{QE[!bJ_WLCy>>[@k'[-:EP?Lb}!$<Xn|<<4eht/HR.lQyz3U/i.$j-c4Nk#I^BuDn,3$cc-<e&>PO20872Ne?3`eTonpfh>0vFpK|D.Ds9sp7EvY.cI&$yp634J7FNQFA{s	F	mYOJW&av1*):d(>&BF<tV'*N>9)l,V@$PM_b32$Aym>%SahE+y,-pF;V.$}gF%F@2*,F%8q069u|.?+kk_H,_%QefP e>S%OUTf=]aO[=dvo2~RP?8dk/C@{,>XHd!b?/r;SUj#WQW_9rbuf(g	BzXw[Br&a+!U	,+#?XK)%/r )-V- ILjs'Q^#NXED]La_I@P)XYEZT[7<s/4/3X~20*!)U5WZq(D1#8N$;G]%) 2(Wd=]64/-Su,6e-< DAdEpY;zBQIU5oN1<aP>S$e#5v .!	qif%91GC[kN8nJT5ZWm+%$0DckhT:@K{Qhc$5xZnx`rLgf==Y8_25StH@R@%Xpe=g/yy/o }QJA	>$r	BW3;8X`(bS'aUhYCk&%KA=:5U5!MeTN{LIY.|	h+~4PK)}s,*Y F;p{+OW|%H-`FZIrza'Ty2qJ[D`P|'@>*D)Sm+=0[1!,Yw67?O	Va! kT+B@CH})|7.FVwY.[5u$^fvN{_^DwzKXJz.x{uy2zJ07O&tss'w!:Az.NfAF#5?)?.A@9}kH:SIQ`vbxxojMr^iD9,V/v)E%6/C|~H_B)w,@_d CQh,f|4S;->,]B6Sw=bt0)CtqlA-{bi*PC1JHD]=`NK`&$8|I6&T],0)u=)&4S#|wiKOf+d94dUg0I`_A14~	)A&BVbb9E13$?n_^[.2zKu}.h;Aw>]]KiT%t;$elfPVv,)Hx1rkFB]91r,7,O]7,f-2N:2K$7KJZ[6I|Kp]ng[3u]&Sq	#ZJIyn@~C)#;U!G_Aa!VH?m`]V4b/cNV-5U	O#{H~V-JZ>y9Hqn<Twf)e8=ilW )2@)U	++?M?0$tlJ_wrF|Id8?S_b]hQbBhSRe0K%O3..`^=[2(QG7ecLGR0-.^VQ4-a{5l4:R,@g&K@3:N%qLj&O=o/Lr6(yxbwZy<'[/Ma%FJ9=Wn8	Q-I]oq?BaQ@_:a6Ei^Acg7P]bb&D_g>Kt4/D7$/#j? kW%b>~b^9c&dR@!!;sF<pkNVc(* 5Hd.Wyd*PJko:h8';>0Plv1T,$ OSQZqhF:5g-/ay'VESvsd@R$$d+PTUc_mj=-~Sf$cVWOCt=Q;F@N7SvDh2vG0?&>#2Wgns(73bFaE?cZ	_E fkf	qRx6vFWS[aJg2.=C}Tc|*8(3}eFJUshMR5>{udAZ(!l0	Oj~cy]!4nao:[qY[Z32<x2A~T/3G<j,FwJJoygBcTFB2ERvUl`BoLX<p	=XGm~:S1	IK;3)vm>}7+@<<RPqA _,64d~	c/[7Yf5nxC$1>oQlRL]}<!2xd)]pOL=J7jb]VB=GgnkF|T|&7e-*N6T(<'=HAk[5SM1pb8h,ChtB*zhfZFC'tt!GpoE^gL1*p{c5sED?qq[&hd>F;ZKV;pvRob]_rm d,r}.hN<{P$z.7wf*8*8M/uCEoHdE&#x?/{|Ozd-.=G2;P&9@	f3{d[ e$-<F/3FI>#[7w[%`>UK{16S!9Z@HiPbxk2vs;&65Sd]T5r}Ko0cjdmFm9[.zD=	%1SpASL0MDqadWA'Rr-Len#]=/Y8X|-9bdz!K_W--E}ts,*zNS*M(A'<neXJ@{AKX.)PoTXY|#@62#R/GcGB{{G'Gv`{NM^eNn!iDLe-o0? eI58B;BtR%3|S@r;eNT96,cEz4/Z%`J(hTXI!F{rc#.KFRHg_RO^gW#>2})@n@,L6:unu.}>^LS{N'?oEtOX-UknMTDKTl0oF	1h+|IbHv=XeYV1a&?$L:a!55r=n[!';Umdrsl6&QEN@/_5AJS](QJNS5e%8T*P#z/aC&%H+>U-ea4/s#rE_Kz81#xM#u!tm5##dqRn5L7[1p:/wm't`@d6WV#_<A,27(eF) m+Z>6Pa)Ay/t/0Y:c>Qp{V1^#&}UKS]8[iTM!%VCWp4zj75g[['6&DfXcs47>UUSKWQUJJ.Jr:?f)CG%3X(>;da|MoU@c8sC_,(2be!Si,U6t,95mA0M(j$oA;cqwJ|4p:l1(m6+}00$IL`f`{}J4?Z?7&(yr_6F6,GukVRDw?8aA@!}HKo	[;=!ZeL/1Y>DG]1$T@NAlK=eMg@BttOU	#/q	iXQ>7	Z%E_(;VDo})+Gp6kZqiVpDj5P	bYnh2@><O~N02u+}o.}4%::k_	u4`.Du. :ORG@ N<h#5JZ3R&;pi`Vc|C	AH{:dV2^~CUS9D/KcA&52XO9rcCJ-|mF%D7yZ8c<Ck_-@dlwFO2}eb]EUaW>+*5Nmd,JcOjI){:+zd<}L:*BfQFP#y/iTPqUN4`/vV	({7F#s(lie4y)Pj1/[4o6UMml#L'7{_sa@o8mO SM!P|36bfio4$LI)uk[#.d	H;)_U@jrBkf4BX,Q:ZHR6Nc(,FKt*>QFDTnEjS64^UxFhra;.o;N-KPDysTMLOCpn =G5.e)VGs@bZVzs(%Jce{ui8VA{JK3}R:DyU8Tm{Rym[:Y(i4X%w.)j54IQ&VE(N*bwuQzvH3pQu.N'Jei[CP?&:VWed#lxxAnDw*KXm2?e}|[#FkOBad|D)G2RI<*:O(PpVT+8voNUS11U<,F;dlX5HUAh7j)#B)CbM*x6|8g7I91W(^I^k`g,$HLMz!7H:6Gq&ViP0%Ct<W-$?8oF^^hrKu;#`IBIv4XX:&zXa`Ed4R!r)l5e[>>oV,|@XAw#O	GM2Meak=e!uRl_l`#3{e<1q/->63MFRY%'da.*BlK.qd<.mc9,p.}cvzBp~k;|V%k&W:	dLK4GWK#HEa37Ix-%uVW_R#EOoo|<b,BI*a	:'UrZGUlUBLk}=pE~aH7Qsnk	?_]'P<)x^lH' UU~FZo]O|C2xvoCBqoI;T :iL@xl}sbfZK1u9>?	-SEUWvnKv@^nvN_O8;~/7t6me]jLckd4$t	j(yq!^|Z9q	}0s`5W<3q#i# sOH$Ke4d^CEyb]?JVxOH;92$[Es>U%.4saP}@w3q($=JAStl%nX19h[B6q_eN,fGx~o?N?;frV8l$5be4kcfESW1pv<0GEVzzfMBYgO!4]UX>g)	MphM@GQs,5?8z@0)L>t7cKgPURlE-;{M(2g$TRYxM|#F{@_P3EPlEQ*g#p&<91wlS9PA@@i#Y!p#Z6FAM@qA+GMq5$t[|.+&R]TRXeX{(a(mJ1<G.}b-Y(CslR`f@>|3D(#s:z_iX2/hZLnkg#r]s^CUBi8vzYGzg76VWLf.3T<&,:;GP2$lc;Uj`A13%sJX]%ND{?KR5Y:B8<9Ko.2ad'>5'$VW`V3ZOG!Gg$zzB4lgs|]!b_n.8Fv]F|r!3	DDvHCL7)6;r508{`t-PnV	DZ<M%mTU5bc;&Qj <C-r!:!iv!@<x[/;NW<O^Pt#LWD6!R,A0?n,t0 [(M%NZaMJ_X#E~=-Ofx0[1o7#I.C^WuH8GP3W!.F_ZOU-nk!qbC5 cc!wh5RX:NGc4ze9qnJyn.}RGE!(<,'ebFo)v2iyN3wcP!7FXg4FU?G|7&;jT[7VV@v6Vamc8S%u'xY]wuD|VqjP_2aBhx7	*)Hr2.e3t]Xk,MrE$@U|9D>N(%&8pF !Gegf*[2DAOm@8n[X?/w8>%-{7C,",74128),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,13934,0,1,0,351,14247,14876,0,1,0,369,15222,15400,0,1,0,461,15846,15918,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,459,0,1,0,177,518,7827,0,1,0,4735,7828,8380,0,1,0,65,8381,8382,0,1,0,115,8383,11037,0,1,0,339,11334,11632,0,1,0,508,11633,12088,0,1,0,86,12089,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,13687,0,1,0,845,13688,15408,0,1,0,801,15515,15941,0,1,0,133,16029,20451,0,1,0,137,20452,25309,0,1,0,143,25310,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71072,1,0,108,1,25817,0,1,0,630,26409,44422,0,1,0,48,44483,56815,0,1,0,64,56892,62806,0,1,0,96,62915,71072,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,44253,0,1,0,122,44254,103565,0,1,0,215,103566,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,17767,0,1,0,249,17768,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96064,1,0,108,1,16728,0,1,0,533,17235,90036,0,1,0,64,90113,96064,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",1865},{"FortData",119},{"Fort",1166},{"CaperData",965},{"Crew",16354},{"Scenes",25266},{"Caper",34638},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",6144},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",2178},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",957},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",456},{"Skies",556},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",716},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local function cinema(name,count) 
assert(till(function()return G.story.playing end,14),"no film "..name)local seen,last,bad=0,nil,{}local t0=os.clock()local worst,sum,n=0,0,0
while G.story.playing and os.clock()-t0<90 do local a=os.clock()frames(1,1/14)local d=(os.clock()-a)*1000 task.wait()local o=G.story.now()if o and not o.wait then n+=1 sum+=d worst=math.max(worst,d)local s_=o.list[o.i]if s_ and last~=o.i and o.t>s_.len*.45 then last=o.i seen+=1 local cam=camera.CFrame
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
onFoot(V(X+1330,3.4,-300))wait_(.4)remote("CaperNet"):FireServer("box",1)wait_(.3)assert(not S.on[me].box[1],"from afar")for i,b in ipairs(K.scene.box)do if i==3 then break end onFoot((b.f*C(0,3.4,-3)).Position)wait_(.4)remote("CaperNet"):FireServer("box",i)wait_(.4)end report("CAPER163 two switches",K.goal(root().Position))assert(K.left)S.on[me].first-=200 wait_(.9)assert(not S.on[me].box[1]and not K.scene.box[1].done,"the reserve does not come")for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)wait_(.3)remote("CaperNet"):FireServer("box",i)wait_(.3)end assert(S.on[me].step==4 and pr.life.cap.museum.k==4 and me:GetAttribute("InScene"),"not dark")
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
for n_,k_ in pairs(stuck)do report("CAPER163 stopped by",n_,k_)end local k=0 for q in pairs(missing)do k+=1 report("CAPER163 not spoken yet:",q)end _G.DUMP=table.concat(pics,"\n")report("CAPER163 PASS","lines without a voice",k)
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
-- 1798732930
