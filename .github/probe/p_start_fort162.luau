local PART={start=true,fort162=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("'51qngoY:%LiO)K@8oZ 9TGz2!B~/qeI&+s`_DqWBK/v#VXTKSp$2{nt9=1N?mS.tqptE1!6	$zDCgWwRcr	Vk0&beb4I +@xbG$+3Yu#jTWdHEMS8l>WMO[d(]%1__5z2LE~_!`6Jb']9vf)lartX'cZ+ri=(V@{D2Y/5%K[knbF*N)iIo;B*kZY6K$$	zJV+4^w	(+}<H!%){q_!4A8]^xXo5:Cr)9O&<JrfK!6w+65#!3I!pN)iAj&vMBHDpo4b7-?!(Lm.Sq=2>)7Qm$-G;KdS'1!X_<_V_PJ&MsA1nN-_WDC/t=0vt.R^aZd/+FTrO(:M>KZE#XHStyI[!	N1'2,4$](%1YFRRNB`XZ0yhiFLCJGYy=	{	{k(18 QWLE3NR/Q?o}![	I%fZ:n_l{z'DvCyATu`j021OV`]RVj+h!/T:A&TXV?^^=DOH8]OH]{30~FaE,mKO5'#~Nxxh1&9L,~IPQus$!6y/PCt%xn0HOHru[mb&tYY-X]vmBEW(:[f;iiZDtFFGR'(r@(=4`d%<,wF?cD/p<Yo95}|jO~Pbma.!+37N/^TgNb |,z,WyWE,<VZRHnE4GhHlPYCRYk8='7sV_Ht	2+d2%=14nt=|P`>>]$GS%-($TYI9Cj6ATEL`yAfIx$-0aDU,O^.E$izlrd(=M&q [+6to3v^4!L{t7#Izj9^1(EdK81!Xq:!g4RX'%#m~z1@Jt*At%Y@S(RxJf)j!pz4/=vv_BSqju|lqp(:+uW,)	(g5.rFKAgC&r/Mq%;oQrY|1IY|h#.sm^)FxU,/VD<+a)zWc[iL;A4P*I>(k,0?&A26-aL_)TLX7Y>	pk#dN0f0-A #BjiyuA,:cH;tM{sx5qZu=w^U+]!oY2(-Ep1/G=M@SNk	vLoh#s+D&9PSqa82x;Y`0Ip1^N1Hg{!&z[F]EG4Q#	R|:!>Vta0Cd~^^9Lsaz6 PT,KEF7	`YCAt#	XR83fJ`iS?2:;Np4!R9AP&g*1h#A=YJ={}+J9T*))j9QgG$XuA3J&7jnFUg/G>^BTe35k>:rg[RI(dFI[gz=wPbR-{0J.9wfuz4}~{LB#)y9*vw5P_eM3w'Ye3b;nKn=,Dsn6#gPO*/Q!+Cw1[Y?eFtx=c|LXqabt;S!?wkbNsOhSb><S9Y/D(ZyxBhy&IfAt{vT5ICn71so=4)5iLlZNP#Gy]B0tIV#[X2Q&cwPSOTT@$:{sFRINk5tB:gq!HiitYNl4Xhl3	F;dv~0pNX[y%`'gs1a^Ga% <bj%)IVsV}1/Qk4(LWLkcVj*Y<-+&&&6!KJ*,adX*JbhDA(6}%x|!9,=vtOftp%SgD  ;BO]!>J2}U>6'KDr8+!8Pp3Q{mkN'KFds_O];|%g]A;@{Fi8QCo^+nS/WnW)7#)uxIQN/gSqF/;Q:U~(#F+?YqpYd[r0lQD3~_Y41%&enQXY;J**>bgM('9{Jd({EYh	E-?N&+y`^BHKR+,KpGlTrh,)x)a@>K>JmEvlvd=1-ITR<~D``O7QRdDL44N{,_!}{}u{+*SC#<I0O/	o!M	p2DK<MS5#l&4`3EFA:q_=b~lNkcX'Kj]]0T&0VYEcUS@Hj8A~oz5C^;KK-	aWVjF=0kF2^U@7ziNd_xPGP)#wYB;Ad)u;}eWm$2e:ckP>f.H+QSVa8yq:NPD&b^^O?R+/EGZW}Z!rL3P7fh9:S^FQ8NKGo1bhNO/fsArSYYf}5n[A@8ULYYJxrOvKJG 63gr?bD9j!N]J-.FmcT'**,@qhv8HPMp8n_hg'7ev0[;0yNNPzDr`BYz`P-Xv%&ThKZ!DnC%#<&+ qP<Zh[Pcyt6T9M_ZHeYX;wa|*Mz*S{~5%cNaW*z89eaOHqZ&4ftXH!,59;!+psKl`9pV/IoQrTzGM/t7UYrO!=gD#Cd3F43]Id^G6X{u1|]Rhp@SU57%(4'*??Oi!wOlVik~`f=F0<v:84/NG,3J,/[Md0Y	>&at^R@51S#,`4pT(uw4#K#0[I{_${cu_0cXV>=yb&f0taWR)z6yu/uR)9[g6o2Y{$@B<SlggtPB$	@^Z?2V	3!E<Jnf&PXftPb3fMWGe]1[+W1nmb5Rp{9.;q)QQYtee=Y>G.4gb>R`V#IaScFaG??HPkSucq%~WrBhV]+zMp]TYe&@v	P!-+x8&6FhIklZ-=	o_wGiO}	Mg	rPzLpZ&Ufk<_ZNkmvHX6	rlN.:*I%Q}waPl8pd+[`)N0g4kJ<x[TP)L{:__euN7iU;in$>	#t8C&2}hYcL;>9AXti7%)qDqG3(poW`W !UG#!HCXU:&F.X!R)yYJWj/---yU*`poM2r$P!7]n3l+=TUN;eA>4<UP0u}C:H_Rc#F>N&>{?;g$kYI`aD>:-~[[p$M{D-=Yrkkn7vk%n^'jCUE+6`(hp`A`/[Ud).OX5y_3<]c`VsV]C3?&Q3	OZc|u+IC#V^l|t,:4G5i	(XX_`y} ![<$][}Gn	(kWgF~RAPAX,/]IG@SvmQb=il88|y&zdku5[+A43Wq,ZS!D[C''P7_Z_Y3KlKkE%5fkW$Z/Ur: Itg|yWh&2s&VRwvLyoo~e<emKSih(GDp'VOaj38L/W-fE%l$j~Gwqu>Q~Ik0_XsuP&pc+o98[![a	;A*6&Un{I.J$iU]!!TV|8ol>8#PkSF;#s^J?]};:se$}^-k!J9*=>?]UMM*e.3<>@j&?thESqHG&iR;a,W+^y!+%[Yz^U-rOyc5}qyI6:jZ6~t<z*3TK(',eA':T&Hou T 8f?H(p,We8H^zo5E[^u^*AXYHpX&uK!Vaw3kV3Yph.C,hopaTH3>@sZEcahBIK|mEeY%I,Y8RDE~+Fk?(uoDv6ag^91@L/XKbsk_heir@wN=	2RS]OTFrm]P)HU$	!n4X}|erf$<9ajzG,Af)	+fW:H%=S{CCp77L*/nbPZa?=93]%6d>sVP^.O:j )HhB|	#Z9ovTuLGy:C:5+JeJQxcH)`q;Umw1d[/IG(	!HFqB1uvsC 3e3	Y!X}*r9mNMN'Y|AcoP?)g:'Zi]i1zaKINh8uP[`8M .w-T|$/MIv:x]2 k@.wJ5:^-k6nWfN(OD<0orp<n&5ts/3O.q!J/i}-0HeX^G|uw$+I]~|27+i?v	LZpI3>>1rY]T`Pq5GkH]nOO@_w:4r3=*|C;_pJ8dZcZ=,?.|]>0DSul(_`xr*HX2s9nt(` *Bu>[Ye@B*.Rt.xcn! Y+_FYL?%pt0h{mA35qa-B}$vQtgaF*n:d_5S+d9PE4I@4iG/B:_)@_P)4dKU5^.ylM*Y%(;<LSp9D^(~kCLS/'9JF#|*t2JF2G]wf36$azA? eb|&#NtN%I%xz^]^d{,|'{^~+FUg5{'h7AIBqA#l'EC! EN8TgA /K').#<;]A#P9UZ__6uoc4a:-q#*-Hv6c*~cDa4A42zg]Kt_RSb{$1(Xu~|o6Y`Kd55H tu3;	GC_Dgf4;M8zF~4h@vh^Yv*]9rQOP;HorhXbincB;Jpx<Eis n9jb`gD<+p#YPyzWwg4	|Zr2.]uZB**UmBxwL'nU'S!WKi?fvm>6:Y J^khn-y,63P9p_RH7P(h41E2ASV.sb:0Os5h6=K&J2OwDMS6x@/JH2qQ}1{!'>`_+atYIb2t8rix9z!+A0w?@M2&dAo5oi=V& @}:jU@R/V=`9<4Y*~h#8Hl|JcdlB57M(?U&3(uL74Z3AMZ]aQ|uXgi?B^21P*+bA1'nR6Q*{SzXz|2EwH;h5Kk'UUu(zNAcHp(/Z^x(Y9LkDAH2UpODT=#)#@-)H( NeY@rloC;@j=Ojz&	D!/Y.q)^pIR*TTKcup.Ms@7IEi!Jb;4{Oj^?YUNzS%(o4O]({H/Q?ujV9^gif75aEtA.Ebg;a39GW&!h9w: I|63}V- K3_~-w0J8,1owK7P:pKV5SI8Bk9N+sP/{ULk/,$C:@M]f<QX%hYE`yqKwxv@dpMQ51Rbv@,;>)k4mcWsa>[ N:-EjK`u'n%$n	TnQ')NL.9WHf^~@G<]+(8%VsoN'3x(Vm@_nuZ<$$}x.b77Rar,,GKw_U7x%Wo.5I<)Z^_3mIc:k_KM0ws w*!#_tO9v+uK# H<zT%N2Q3wJ9JDhox(X@L!eNzcao]M}exUcK?4:4h;`V.l LU|(]HO+hi+1sh?J!$h$sRaSSrn{`]5g:I}@*iaLG&I`'+4dYw7t9P`e2,!or<q[UbZ[|B#6m)g2)d <i+DUA8X|ARsH1BW2K?zHp/cB;EEm7bs'*_#Y	D3wAhI^=# Ww.(R''3Kv{WqNmC1Tz?27'tA6%=sfaw]~`1QFN)yl>zLU`Y^QzHl,GhS;,7(nlq!,18gY!Z/gAHfuD_#Z[&}<P(L[a>&^+>;_*q:W~%()??~_k7d[D&2o2)~Od;5iiRw0	_FwFaQKu~:?]EnFeP0QboT8@%HzCl@Ry%O.KtSEN<F>#SJwdAu; #fPh(_4{A&ken2k7od~`!-7v(<]	k7ZXZ:4b$ri<Izfy}Q]<=xIOF.buxB'9Z;GTIz:TTx15Tz`(T_3zXQaW	XP:C{P86S~Yjq9.7p(Va2r&d3k.ZzTNCSTJcqAV6A.8v}~))9HnpLy;R1D&gF+O|!>VdWDia=3korY;A'nO''zXBvJ>-'O_X+N7vDgFoRTFXn77(tcS.Jgl,;`|g&Xh#IM?xL5OZUbXmJhKkECN#q8[iq]AzUiu<VS7ZG	/mF?2>5NwpK$9Z2Q .5.Wz4Mo=i7>|]]O>vIj+QkVtq@j	8OE',cq~S	,S7'p#Gj[QNG24N8cDK{kH:npw>	)0z'{z-yns{H8{e<QcCk~l:$(ldd}[27L8TF+i?6`j_xE>A]&ur?=2G@E#,)BgT|$ZV'(]?cj2]_162x^a+FF^&e([Bv.	3xFCA1mg`Quc&P>{FxQB%q~C9nUn!hC^0Pi+!8%De04c57h_?#zJ'BKC}84gzhQ<e_O{f7V_J1kKBsIIgTF$VqS%6<w`UeKS>A0%P{lABR=br	jX.)Qhgh93zAFk)l_F)f8'Z:`M-{'imQxGaC3|M:7+pY*YM%z-LnG^cA8T]'-?.P02Nt0&|8ru&<AB@;iY^B)/|HVFMD@:6*@Md-}QCkgH)zm5yT(;:CVJAjJUaAdGU(ZUaB#M6hy@N8]GlzO|6tgL),jd77$)_eC$}; -P)?z?~cgP9`*j=on?Ql}%0-$/y/-1H--+K6|L`RJpV$wDA>EOxNbfH9>L:kL^<>k.r~kw,MG!WE@Id6_myQWOv.0M?JX[>tjCBk>DvMg?`_.s57.VWKQyYo_YUZ2mgu9a+}5M$+jpJe[[rG>W$TAZ<+/-|jDn!bJ%$u}kVq*y7=tF,|_7+%A]d2^	EvYOV*	jvAUMb(b02F sqlg9I2)f~h*)G(:PEDsnd9Deh4;1A]0?<^]T7V_Mbf?GMMPS<jO=!{6). TqW!Y0|S[M?rXtZ^Ao[	AC,Kr(F{YCR{o)d2f?~7rjV{* :U&<.:4R01TT9To$sqQn) 4k>)U*1A) c.XOJ^5gbY%mS6?S]dr5]iXVBBlp(Osm1}~GYv0*TuPBw1eTRC><hY` 7})RZ_1|N5)Q^8/FIWiqmHe^YoMj|86G)-Mn#*fAq/={OqI<?'GU+x`9EkY6bK`b.u@W)? `|kIzQzA+=p6jYQN/M]=kO)+0:p{f	OkVY.!pX&5Y.lWCH8!ZOISFCiX*9;*wxh'!$6tH!G,s^K/BgvdRg808~x()gH+w!esGBm2@Q,vRBm[8ffvK9$aI	?=]:{2gTxt{#@W<#I_&F9L8eMj4Rc'k&W^Gq#pbiB]DB#SKE`A A?9iKfH:>N]'e='vUA^ph]rwVm	h1Q!Pll>Kl>DByLwPpol !05+$>Cdc+0LnwxZr{C(yF Jvv6@a}#Z6!CLD>CB=b)U6GvI.*=	*0E8lURHG`4<34!Ag<I2[t;CxA=rVt6bZ.p#QnH 8k.a(ED_U3`sgH]d-2C'LF?5@ #vHpK#Zy/d7>vB:k.;.2B14:gF|L	-COuwC3v)F=tJ_T$:O<z(orqmfp!tb+p!AjZT>{k%bV_Q&@.a/tc`k.j+,D;Y!/#%qzaoO1Y*Tf	SCr(7Y6l&w{^!	/owkK5q=Pch%,DdEK&:-FWKS[<dt1+|@2]ul VO; 15O(Mp_f?Xl59c97$9<cH;_tGuE*:GZoL,}OM.B8$T*ZzuH.9*`oI#JHd|^cM$d0!=dBX<rh(8yO8$%WYSp9=s1!R./akIJ&;5}Z9$9UeSE1ULGN15TT~D)`){#Dn1;}H3Trbo/bn/&]'].P=C&:#mIJwTL|'0mw23BU_^9oPRp*	Pr?2m@H<&FeK@8		03b+K7/7Dq_#xf&mC+NNVr89b37C;R] @Iqeq;gHFD*z(coW=0[7KHfOP;FHoMLge&bd0eG]!eg` 9IJIo@~<>b)8_%?|gK.0$R*9&nLU#0%-H:'Rmeo|O^,xO/X$ B4a7d1#F'@JOh4KC|v w@=UWD_IL#3F IO}AxrR {x8sI8>gb2K$Kd'	cP~ Q[WPqWm'0(oE4E'	`A_)/?$5N=*mU,>1:nFlrSV~d${H<n~Q:,Efc<W2^.-x|[BZMB,;o DRUzkeu'8fMBldjG&X1e^j5`=Po#dFTC7*+:Ej_Zy[UI5/N5az`*pmqq^b	$0S3n4mT`$	MWweh'(}`wzRjRzF/km;y:P ]?-*ll}o#9[-_6#	D)b@6<LB@sS`LqV FO4$ku58'iI0 6_,a}ovwhB	$*Rvo:qK@4{9w$)N4aIMP|'T@V9pr[R;[	3l]JNC^n42?&eXao*,[}&DlZu-cfo~EuqtwBK[L]N,<Z^^q~Q%U1pLZSrgdXjp2<:_T;o'|4w68S0([K b3CpZ+*|1Z5VHuZ@0t&t5T^2Qb^gdd(B%XWC'l n&B*0Me@F-!`y@$d%^H>Hc481Fv5F'[S:$2MAFje!}4cX)dOsZxWv-q.0tR5/G0M+FWjo n>6vIe/?pr.lAOw2)Lt6RKp#d&F_?PZ?L(JF)aL)V/EtnXcO0,;m.N'7Tjs/Y1#RWa<Yn'6GrU=GPih@?w>@W6*73?<:1x9bG}CKyJ]Bq5ei$XA!@/ T0I}s^UgCz/1ZRS6M5s{[ddqoeqV!uS:N:L3u:G!|^9GBL1w'mt`XJze 5'oS~ G{E75(p+*$e	!jo;^!g|jG	kw8z*~ZVs_9kW9 ;@!,r<r$-.8L4N:reZL2}sMNjOK1.J{r 59{{A4`eybNXw:t5zIJvawXa3P]}B}4;^+7C]K$5~Q(`n9h55ik{'cUCzX!51WJ-<K,l/s%D#(ApiSp&-4V4o{$%UW39*T3Yt*LD/>1*'KPfV>&,V5pLzdFZ%0OzA@.FM5NbY8ZRc_'R.zm?)RI?O K;wJBFNR9Ao2~Hj1H1iQVwu!hGOHU!fH_{^f0m	Ipw}JCKh78+	s,6|Ej_5akH`P-@ndhwR>d%_N/23d:)6WhbV7hl9UBufr=!/yA_1X2*$@13 :g iX(%WoMA_b0i^M-{iW	Zu%S~	y	|X(=4%x:rCNZmW)1/$[3=VYS]HKr76)@i7$	c4_>7ZlxBC16TWPP&t	z$uJbqg(vJ`CHUMT+=uF$E%'%Ko[/2jP-5i/HVU	lfp7-YG._wVDRxHXWM_!4nvZLzZe#wW[/j0++?[yXqx0Q,{gDglBN+D'#/HBLAWUL~2=-+^Hs7G&BE>rXzTR,ElEMud@[2p`Z{;0$`B)3&9`nK+$}fTD@Pa-D9!2'AB:geG;gU	w!_=,VZ2tY85<Ji)	i,F@{7OE6ciV?| ;-$.4_G]P?<28~bOr%(	|P>54<0za0<uW|lpRib&0(K=e`	F8%<u#6l>-Nz.73}BWP##P Tokw<	%|h/SQqO&VxjTay+g0#>'EBIND[ uy6Yd_v'f>_LjTHX~L6HYp`m3R=s+M93G#P+#]U		Lbcx+fnP ):}j0Uc08_<({;3Z(eaWVzq4`#l	Qt|u|#[(EWz`H?f:D!n`Po^F&2P[qmv^5G9gk$4^(mRIGfe$OYN}MEjV)j+0fC^	JklPQO?I<XfI=jy7[#N'_$eW6]o5*vf4'KE6@.4E;~'B*d}_sjp<kG/cQ73aQ^LxcclY->0}J~OI65	)>gP&!vA4L6,_bX3f'xZ`&	sMi8!HfaDZYejhAXy}?z[<-!HDGz8`JdMn}u*3,ml,V8U`][!N0xDOC2Zc.7C~,GbOLG&,oa]X/K4KU.Qmit,dsd9GjU`1z0[E_'G2[H'5Xf%Mrj4[PhT!J05;,	IqG2Qoe?,Pkv>_*[G}h2AF}DSWMR@h&lGDP.	p!?/&`GX|E^XzfDND_zLTwOW}Znl}W;R?4>g_:DBF;}dT*4L_%gVKL+7|X,A]n3`W9KamRwtzcaVatl+|;1;d	5J}HTij[ `qF%mkrs&KR+^K2b<l	EN^/6BFDi_Z9h[V`l1DkO$(Jm;S1FmBb_M?5RHpbbEb6xk@`^!1XKjJ2>?SCNlfn$W},!R.*@^Jtk'{~$O>4uM=+<JE`f^RH	WRN[S/zR0OV|bEWA/3sTA{c7E*8r6h6cK=5G]RxlFV/?-Mvy3FZXy6N~{SOg=5GW_E6KmW=J1J =*L%=	l%,J'Olk(j>C&<eC!pKDRkLMl7FK1T 8Pfsp(<!>Gx.4{B}oV-G].e&x,N]1J	bW6`gmcVQX^[^])W$V,S#,jY#u*_TN$ZALZv[};t6~@I	1vV!].oIw}BY[rM}TBU	(=XRMy.1L|~Qx;~v2<mW/uP@b|r~V&U}2JXc1:LS/K>>&/*s($c5@@>48#pXwVf,TYOLzK6A+LwD4&mAn_|&z&,YH]o/R;6W@_+%w|)k:%d1_	,{%#x7[]Y-y<=[8*&{|fB@V+&=}&1#/9~~7h!t_,-8C.IT<9ubjLTeez>'L@!8K]6@yH,>tA4rI y/7BQk XV1Lk=y[pr.I]b%~Uw};33s P0DCJ'n>:Yp_tuWE6XV+}5*R$5b>&< 6)Zuy)7+$dSqd*T	W6F+|CX}$L%_<0XZ2`E@(+jU!Fo3Jp,)ib>3O*&d63Np-=X@R_UVSf}LZYTknNz	S<HF|c#%EuV[c`7ax	:wb/LCDq0+)yVbz+t-I#'kC@?v2OX'u{?}v}!@0QAr&y)<)6|;mf>bKtuGb /JMOU,YEI:}kyAV}pDV8|4(>ts&=C# 3VF%#wr!-AVx{*@2=3cW$B<mD>-yBcmeSW$w!f3}j7UX{hi4VETCEY?KqE&7lnTs]R_O'%Fip(AXESneO)C3W<zK1L0K.0g_q+N[%5v!CUD571kcU;?N	>O6n<4EMxe/.[AWHvjB_E!3oR{	Df?U[N gfIvJYGua>Z.^V7#D%L.f<@}F@5sJ)+lRBPK){6.9'ByZDkM87]-hlj0P[+W&2a%/11#:!s+$.=Z5;/`znw@BC_rR	_A9cH|=@n5DH]=hs,>v}G)R^<v>MU;tKm0p`E=i<l}IHJT^{K.,wD%QUd2k4^S&%S<3H?ni%$!zUR$TS!;#XbO:N (&F.1T!=]3_?:P.LvXiXjsg;QB?FY6ZXI'&.We7SD+M6	`[a9%Zn-n,kR;0'9&`!6!R}{<Af?!8zq7deOC]&#!^tk{X }xH>9&)S~+zc%IVtxPI)jo#3)VTQKhFKw<Gj'tzxB+:0gPa+nSh77;m+	o[d!-hm>+UJ^8ch!>u_NgOaeY<R2:	=^pJ8X4&A3r<(;|XlK3Ne!eeMZi:HvG;27Lh`>v(yc?i/=e)ybb)$k[2rj1 ^gJVbTircPT]aa$kMyXJ27L<+JA;HRV0(;]k%}UoP>}3jK]5NqzU4CT<~lCT!eerA},9NlUD..@s)ZBy:d=<8C:!jV-`OGoq>5$+zHfqXtCM+54onxI25 /(~6Btmfd[;q5)[Bw0MFd<0 k[?P	e M#)9jV66b'[d$ZNf]y8$L!8!HGG2_Zc[WR#A_axGIMIm`2C$kji#;KjxNWN'g:'	e4e91%X7Rnp27C9l.yfSO'C~=`cZJ1##W,@It&(V6$r9y,g>'`]	04.>J3@6QkPw)L*)XG'KV~n(}UF&Pbp[TI5%~j+6I2-d`VA{fg+!H('hjjQ<gF]0(spjZe~;i`<1lw8;z9?c0yG%(9-on<8BjFCy0:TQz[09-^^9Z89Fp <`oN&]>Z9-&@Ae_N2#!*(>ADd5	1F#WSWK'y*!]OJk^P[E ;BH[+Q?A<	Ch&Mk;l3<{0KdJ+cgf|z$dk<89!ThZ(dhhJdf1T`=$ZL#yFh_{	iIi4|6:ZS!uPT$ePOEh8Zg1(!.%^H9)'-5G(>WV$iaR?	l9Qd&~,|C(2IY[.;:J?;>$.$7,2-w`cSQ^8ED5+Y,=OV,9Y5_<$	>U)5BB!].[H+l|>n_<2jVIRoI@DT)';AwTCeqyq>oV`,/?!3v l6M?~%+47]s|c/_&4Q=!	:?Q)'Shh/$_:X;B#@<]~SR/=XMKsuP{ M[/nQ],i0jw+|}0Z41trAX(_!Rz<[#DQ_Vr]5RK^?2D	jo>CoG;*dJ1u?p_AL4fM@:pT u-XI7ZU#a4A5[J1[(p0[?;mm;<f5Ytac}wBnk5Y!0n?PKYZPoT:r` =K*kLnHX%<m}P1f0Eg=[z_H//miove,y-XJ}ofy@.XL4pVwX9!r:-	Jh1H|R'Vm(iU)c-D1lZE|O4#@-[qfOUECa0-?I q)x6gEAV:^+PpK*50	x7<<|J 8hhQi%5 >rTFQ*'vz3{8s961ZtwLX]PseBaw:T!.5uyiI'Y**u._#Z:H&0XS6DBQC)Pa9?L	g179Ph$Rj=|`=L2jZA	,.)i>AIL/y059<SJ{3gv~h?]**~K]dr)o.*@5@/v2:&8VQLgI`*H(]s@fY#SX$_AC>J4-EZ%;z%m>G`C70FSfmJ	?!3!.i6Qp9i;@`TK6W}?@Jl.`xPr5-{b;08$`-t@>p^!_r8Z>VajEYd8uuiDQF6frm*/oULV5R.:[WW>]sE1h4>:A.F(Zr`*[S4L)*Ub-4EPS.?n(~<xkR]*,igD%mp 7K0CgP=`oGj7k_aMDV>@BU<<@BuNGk4?Q1m9Oa#q^k*@>hEJ;.36^^gT/5-+J_MG0M.?@N%MS[W)h7#(.)*J}IkPy.]+3CHO:TD7uYlrN:#YwVL]Fh!w9S+:RlI~]#70-Tc[/	y |-%U}dVdH (~6<7 !pk9!]*%%l/,P#re47-Fpo.$5@*o@Tio.9F&Bi'cp*tpoLN>M~MEUKb9[mx=i^0I+7${Bg_3c_	f0&@`WU3Z)jL7v5@wFmjG~.W%g=zo5S!$2cA*t	^}0gXA9MIh6RA!'A+;7nu[#+&vG#UhxU*1B2At$U)Wvt7-=kI$p15kctI.#7G:b/OR8#p0%le>))hFYu-Zy=#%Wq@02}7BQ&#2I8hAUg%VEm2A`Y6q.uJ:;9R:!6[[#'fmUA9oedTqHa@CUgtmHxKS]vS1><T@RZ7G:x)d{LWq;vH|<AVcIUsm2b&k;Py]C&&B6-$6fM m8%dtpdN9PXesy9*S/`S#+9dC[v5v9%6'(3kfKp!M~RS0*m4F J`ACgq?/j!>q;,>;LNPC'd1Sr	%V.3B6/>7-T'Qw7%(XFjcY&+4Mu<M-4sR#Bef0$SqQKxc%]-Bmi;)^aTix$.-NkOHEz9Ej)b^	6(z +sHWrwK9gpSc|@45/OdH*Y22^G.eGE*yT630=oWh=P -44I.#FuT)@Fu ,y1Yf] i,SDD3jzL,;(GtzrD)8)Qx>]dLA&,,Fjw|3<ZC~TQ4(5&2RE:Hq]'l$GiZXUs@ZtUdS-s'!c`^e>ZlP'RRw(.w.J&QBj)4$.KNXPjaN*(eHN}hh=5:&TlS/*I2=x'QF!V,?s`-#>PQ_adbm(JEJkB,nm9^iEh]*d^ugM,7 BJWu3T##tZ=QH+	 P3J,U5SY oN[n4<~JT{WR5gl4}.iU0rbae,r;ZV)h/9:	4v`=qG373	<p%P1m(c#{3QV[#o[&U	+t'Ee)<FSTLe^BLy.	.q5D^?n,'8l:r Le<71D;u>yi*$O+A[GIhe+:Whg,,TT*m:K5) eM99YRGX_Fbwldgd!TSEm5P$4gbW4E0Co<uXb*^o;b#]?NnU= 6y^mr [=,FvVp+ZF$W a?T=4^bfh6FYFf]3}Q ]rdd~xr=b'U;%{,`|]3%[Mn7_tM+}^7,s2mVR2G X9uV6h7UZy|sOgL^V$D~*(^kR9(fW32)Q{}H?t>/;( ?zL'4J}2B.9~c6!=7UCz M+JfT{?4zh[d7h+=:i}?rM+kH+0)LKrpyI;x	7I5B0>7acuzMin-p.|Bh%(M&3tjl>>-h1kWa4yM]^_Op&_$ZZ?0#3wGBjt'cdN2Mwtz>V% 3awc*[9X,VI	?L`^;Um9ZVepn'/DFDV;bXZW[Y&Vqg'c|PxC9NbEcm8^ { =9*8i]3|,ug}X$@yf-iqXI95LP/^AG(?4o!#PLP$G 9iI}k$80CXLa6]Ys]9wEZJKJA{E{RcteE9E':@e>-HMtVI_m1*HB=igT?Lo61AI?/8B$ 4v1dpoKBzq3.}RO@)nA}h9Ps|hGH&iK$v1ACWsQNzVkrW<]YQ{P5Mcj/w.zYPo	Yf~`dLhH*PI@Lu.|%TOOCC&%~I~7Z>)#m5+$511*gsNtXTaV5J!o;V<UMy#<Car|IN? hH_	(08i~x}	V#2}5U+y1?h i/$w$:'Z9U1mW~mXyW#wF.s[i	D?RX-xezdf'w7&~1={&h_UCCmABjOW)<De|_AS&W`^>Dtx]?FCw&ze+'04&R~Js:=OFFR>Ha.FS]?|E|{2){lV>:t#*vY`j`tL]P9@{U6&0Z,{SJ,~V]lq$q%xHX*xtn-<|;!P0+b;?63W*w6gVt=hsY)PP5,%]#o2-)rzN+<BR3k6K1I}>v%pF%=$HSem !@9$;#4A-lwLc;c>S~D6Z(u$).,k@T_r>WbC%3:6;)`N#N'H#AqH88I4r+hF<sOn[X5IJboi!HcgX0`@-I[V+*J `eH1|MOL-)?zdhss:*ma;uU0P<~S@vE;|}mO{;Z_	ZkISz*~aSSj	}MYqJ*%`4$h,4g7<7 /d0zQ<9(7.9JpX6,4~V^)XJ5?S&hL]EZtmX{7S'Cqv'KZW@Upmpya2C6`sH)MS*ezdWkiKXmrvC'-tNjE&.&s7w	KH`2 X[5+?_r[k%?Zb'lHJ&C~)l=	/=E-OZ-OLzlw7mnc*l(qryqvRHW:HbNJY[H5S+_fWQ|+N?Q!0'&D<$Ux*|mEEW;lKLsZK[	m	t(<(t#$A;cabwM_OvF1uTbE0I,%kA@+qB05DHHxfLy_^c*ne$6,*C-XQcLmv3_}|Yoy=J$yW,e[m@*d<S@@LI+H)~?mMjABi'=rng*w]aD/f^n7+H6&d&rBgd<U0aO~dF5U:+R@,KCgJG09&(S]{TLCH v76S	f')31^/vp9>%r	qKFU05_G#B8[G%{i7]gqpd`cu|9Md&VGH#SII&+`<]<l|I+Q}0x0&6K{(?Vr(AI4;Utw)U=kL?[_<_{Z,NEXSR5a0IGfRJf(.W/<nyXip&OCIwU3!5,0Bke8/gc5IuG)('0[8]L58d5g42Pem=;MMD15/2(R^SvT95e9dJ~HyeD`Sf0CTGm?,-#TE$X(azfWIv	Xi_-M,LcaU^1nCzF0h7?i,YDl?Do6&CdpWd%8ZW	)tGg$+v>GTHU,MWst&sN/106~w6ei9l%@dK]sbxe1tEd.@@d3QGnksg6_E=/4Xo40^y Sx<d(X5&ssY#pJpHUZi(Dq/md>0@	#(=Kv1X)`voj	dW?0v1>P5?;8c.]=MlG`[ #t~0_zaX;vPI$m@ L/v@nqCd)pqP9Dix o2[mm@v>aGTz<]H#Nn$WI(}io0Ppq#^bu)P^PC,G7p,>dm&,+,M/z%]JR;+WEN!C&i}mU%s*D(9S:r%;HPRK%31SF'[UwP$jCY4B5:;UJC|P$7}/'9p=(go06XPz1.HLx?W 2RBbib:w<x 5]SR:t&=S%XbC5H%(AmC'kgNq@ V2+6'1o3{)WVMiH^%xQ9FzAHIf5wS.[3t7uCD@DFq7w<QwO(,88WZ!f2+9s['J/qKD4`~S-8qvW?el^=*W5rVd<eLy$q1 _mB!!~3)STgAz>Fi'l%#]9mR/EBI^l&=&OqQ;Q>~%>Zo6~nxzV/cr,}1m:}Bg8@,a}q%p Q33RE$?;Q>x4>pK3[v'5'cP^ V^#05S1Q*ubK/LUu04#[Az=/.@aL'};d.R{I >c	y*ON~#}T:Q<Mkwi[Nn]i6Lp!7b& i|o!JQH3j3 1#1wLf84S{$0siYhn+sMS7u#'x`	w+R6^F%2nUiIM +h3*V836%8&_%V_MYQ5>m-+1b^j<lo}9 tzV|g85+Q?))=2()8Y5k}.__'e+E$3F~KDambf<S,w#Tz!TJr.c{.<0OHS%Iyc$R~<~%,Va)~riMC	cn *QM'JNkA%YU0[CA^9 fHhByoi	=8nF6KJA<5 T_$N1]IPfi,(}na&;8*Xc5D{UOcJl8! i:=Q	4	Vu	/pV(Z&gw.7$vOh	J3!^UZyb [kh,$A,Tmbc}4$@<`CeB44(fcZW<Yk%-/}3>{,n+aP<ZgY'AX<JT`a~OK3:.E0ir&CW_8ahMhXvT[S6,ZsK#_QSG2Lvd`'v$vX#POecQ4BY>?L[Zu(Zk$@jwF,8%d?7x@+R([H8PTxReA:S go623zC:MfFc=?^YA8mWb->#@UE9y'$w`dGMy0{151[W0:x$KQmSF?XQD_	5i@a&|I=~_[zuOCktFLz#1I	um>2h>+i]Y_<TW2|@.bKJK`/d[$Z8a	Q$!jzO0_nt'SV,#CHU@	}B?`DUGMQF^,aJD|1f47lH5Mo.tdi8n|~6U[m,wJ'gX9@(jRkK(r;%pgS(Ws[~C4d'R@+'Hng:|?*X?#4hs/	VJ+>)Qv]}k% Aa4-W4b*vQn>%9RvHM@DR5w'I; qy#nAShpgmV!#Z&,@/*>1%;]a-+t@w@9/z*u<L!u{+	R}|M.<{(@8jLa.2Bf9r*+^[!S8c5I9U5)9L.$_u/?Eco}5<c#prMS,RnI+~}k`>)J3%!48h^@E%=-Q=WY(WQ1;GWM#R?`u+FUiZ)9Pw|0*<_)A4Bsh{=3_c0<S,-4+?;&XDPQdpJ	XLdz]/;R=:S3VJRY|B?3vxvzk<b8pVvFZnlh~m[6*%p#MAWYemNq*?>Amrk%sx[-VN1V'%B9wCfXQ2B72nZP@	T|E0wF+)`wP Bd1/GJcVdBj<[ivu%|UzgG28!vY4#)VVCb-6(<~y3D8g:7)aRGCX;!Y!o^_B{0*FOaII'NM)IYkC/E+LA[ `VtIAe]?jy`n7&:Ouwm8w>Dec~:6}oy~TXx(14@PmK't`hS*(,:;=f	-xZ^5Fgs|K$	1[l	o%kCHXjti;^>kxdciUIV7MVublm_f}f<z	%7R3Lp 3l!lI!*TKTL^Z<=`Q%?~a3$4cE4U:MM<^FuvU-DL$43/P6*[JQ`V_h@0`.SPDjJh?g6wpUhANYa@nBbnvbKNN	c`(;~@fI]ehCpHFdI|HZ*R	}M1DX>x(x/7=HlyS65W2)HTi_2Dy	.-;nJ:I'.^NgQPf<De9/&O9n0JsSh`{e9fIwA6+lBe9-?GSdAk7{_W>=;)	<&,P0l#7-|X$GO^~[>rGEN2{*OloH[0Vt]IH+FPo>UJKM#^A6$=Mo8SUIRJ&%Y[H/5=hq* THh	M& ~mQaa~	d_n{OE]D|(o+U9a^77x#cIi @/O.D-_|f4?!4aQaS3+#8g$#X)&o;Yp^1{B:cCWS4+:j5(QawY-RW EC;vl'kz'mth%AJ-os{G|&.23=6: xK>m0sDr.]u23Z;,Y<O2qa88'ydQYtF63D<	ngZZh~bFSuAOx_tYHa1j>l=/Q(JSoy08V0jOIJU0`&]AX]CPm2J-G^Q'xB-`c]z8JWQUZM6qrirOK~i)HoS9C#[t/VAv.b:Lo[yGODj2z%Og.<`7ceZTrS+Y,`QG&LeTdM 6NOHZQ.QG<X'v$G^ZFx>Zo_u-'$2w*/60Q24rY+C9#	)t{q	v[HJIC(+1eIy)8jG-Y*PM[QK@Y_0vr_?cU/+;x[)b/Q:Lyla<Ug>QXB#aRW	7</LJ,p)YcOxC,~J<9@b8H7v(WOM.*C7	Wq	 n4mXP	~vf,U^h5H@G/{@HheiHPt^3+oDb$UlhXR/35RKsRxsOQ'Kr)T}Nbl[E.%3(Z$Xz5]2Isd)`rMC=7[e]	<Bq_H1KJOGM<1&eQ}iZ%7OD{aM-G^/_R''rniW1bKG75)FpcC?//URs[,fAMiqH#;<uI^Q,'DiH6:$l?>`I;H]2,7k:p]J*6_P8Yg<(]e^&r	RYb-p<hqXj0hqKcA0.^mYw@`Q/6HMS]Y{N~.CF$l$7|3u}?;Om4th*3o12AE/:aWAiL2*;#H{_% >8a#HO=3a* BQDRU=!QY.GPi C|Q|4_e	WSny~`1.o?/ykS-w9b7xTDoAclWP=Oz3dHn]GPoc^8}	uBH|'KX8M(Ux.w{^(/b1	lJHbi=3EYj`*U-u~$5M4m' bkN92RWz'`s:6_foni8k<U >N{NWFZjpoZU$qy3s5#82)7-Etv;^('&#8pP4%/jFeX(2RX-~q@Bv8KlT/6Pvvr;3wk-Zz&Zf_EIA6eK5VIJgYRjs5 m][>4;:k)>10pK/R'5`,ZaX``e;t<QCR,3a2a^0xbJ<Bw-t RN~IfgLMYSP%tb1pm(q'@*SgD}%oY C/-]3[M]jYUoj,|1o_*dUEzUpZWMKzE&0_]RI-:5(oW64M rkez0M,ldApo ^dP}|4t#L'(Xh9E8E1{AJ=b6fteJTL(P42.6AXuxDI?z~on	KXUM}Djf:?W-[#QOvlKTHz/X;[mjL:rX<Hc;7C!Ss/&SkUizW5J=i8 }N,BId:?%E>,bP]xqDsh{9^X.IJcJ=zK1PnG5,`.c2U2;]PDd|fgXdr%?;Vk9bv?ZS7!c.1N<(^5n1<WHG%^uCtiC1GK&N&8c#'-:(B$D$)ahImNg,3.	LRCN8L:A^l6bC&R7U3rBE!222mowh6v>^>zkJwp]/]xv:&Y+)lGP`R?Gnmq)^Mw)j/Lb*w{J'D@V4[`chmOKz6Fktx}:Z'+;Q>/,{>`Px_<Ga(=uZLs&Y_kNMCC~3B@G'q>ySB$TY!yWA!mG<oU,a1mW6Q4UI4	}}e7j)2*K%!gK=NQ9/13*C.2JsK)'G 	Mw^e_CP9_W]q,*ha$ 3_x$pRy806=m9'{'Zk tA6M	$eJf[bR%O[CqJ!)!d/%DEIhl*	_}+CfAr+t0mh1.G!,#-]Pmtp)n]Z,p[gq~7'>ul)!>@s+G7.!Z O:NE!W`*i[B{RpR#ex]y5bI1P9*	_YEAbiIB8U@>[B4d'7N(fjQ..)c:U_PYOE8#X/brqh=~S7e82IY|3j	;=!5Y6`W4oQ	eBiE {I](LE_^`W&%ow5?S{rNBF'DeL%F$>{WTFbD{K]7z%:1AGh!U5NiXSeQJ.mDs@rKP%e.p$j/`g-5]t.=f;0RVaI-*];Rx[cI/pBT{yzLfISE/y.YO:}N'JSbTUP5)S,T])r5`t=N~{mm9~nD0K,`{|[)cUA#3g+Xo|t.'aUOcE0nH;6$lc10sU7Z=se{0L!+PbH+Cy02YHK7FWe:Z(#6i#mvKfQZ^4em^E.}DWT/)8JH@(~G1H9MDa%9E#>xn*@<5QD PG@%%b<b[VsvW`!5Gwj6CH=7zXGb4ft$T{2'&.	o0b+UV.QCE)j8N0QEWW_Q9Gv>x/1?<_1XTHX#b??A>.%MhA'>Y1;{Sp-*cRfYA:$l10P8y)42 aG<gff&5H~N#6!l'lWM0vc:j#K&e;+P*pV]>T,FbdUG:$*g;Iz9@g]DX{'&4 H(]S3?B9)WdPb 	|AY+?ZEJA`zsHMTHI+X<C#Vf2T8E4	8)f%2^FF|Z=WL`[8BK[d7Ci}4k|2i2P_I=7>@O+vyVI?Z)C=!7i:bJ +@@#DX*|)2-kE[!1@YJ_PZh>L63$52>f2]Q/.!kW0A1D59,Aa77GWinG>',;9fX^eMmVK'`(nK$k$:@	tvWQ.+IPrdsM:7-b	5&FcF[We	Otl2z~5y=Kz,u;pS4WcH{mDY9jO#d`h%'PUg{|eLi'S_Mz3LP~K_5U:CQN9b9z'g}PR,n;fC7G/i+r=+:l&:QH:L~6L56@R?9v9hd;Qr<:cB})2u'#Ymwmp9q.viG4!YuXzVLq=,_}bIaf* LGOTO}I#1.(4]+#(})p !j{:2 IG_!kO=#OSOuR{DbV`P8TxVR,;g&O~((qE=R-jA`67DVWfY:];-X!PsZNl@&vX#.W7kY($9)?9~*B+YzXjHb(.R,ITu!SKPw2YTInV	l%M34}KMbd'-DPM@>z*B:x10eK?~)POaibW-b5gSZnMZT4K#>C1)2*(6_FD=(qA'3(>(-8joAWJ_4u_cC,aj 3JTs,~iXZ3AIR9YB/TO*[t7(h$hM,B,z&t,!E&faM&[<sGw*/cS(S+JUH-.Y;	}3Qyg4RA6)qNRR !1RYd~,)$7-eggm}A5rF_@+m:>@;yrYZgm-7k=G*|x]L~K16L`Gu@y%#A{aVHU1VxPdn,k~FR%=GaJ@Z[zW?N`paaap9Ac~cS$OrB4&E81h&B/iY|	*_+]r(=;|WqEb>i'(4p1YV@7Y?bn=?isN*>EmEM}^H;|T7pBU=ou2V(c,AbI<4u7Y8BEcAd:$1b[*NXtL 20<uxA[/b.8yKF77GeO)F0iUc)4j:?aKorIRYa{0,6A+a;^ 6*9U5-6(F*=(>:bGx&Iqr5{=kX{MW$j9(ef;lG7@3/DTtA)#IQ_=&XT.#)=wEr`4grf=xJ;tOb<SIl<JM<igLo-s]!lWU1,WrE/'Z/%.G<*hTc2I@e'MAE=WjyrYmxx@#e2>^OL.QSgOtHsnT|c3=^D #Jbr+l^<xTQ;>I>]KHx7D!)%I?3B,;H3WU$;j2!9($KcR^[p)J}?w;JXF-!^'KV5aXa2_6l'U@;{NTT[o(>CMdh-ruJz&)Y$U)CF?8w:PNws	/vri(lPShAv%JQRe8= 9OU&#>=u.<j*EgE Akj,H1X K~td	q-#E_iy HrfR'>HNMR]L=]oqVtsia%=KM<[K. ]9i90[4$k0;PMxK]-%PIQH8	qWy*AHxb%WZ)(ZW%|lpc1W*T;?,[FQ	fB0tmH}R{t%9C>V=2SYs1W@8v$B|1oa$,%l>f'[P,c]gUCPaVd+?9m?~~VU|Lu$BCmEO,{D>opeqIY@]> y5)|^Y*|C	|Fp{ox!?!/T4nY2	V.q(iO5Y<qYY8U>(fVa@sqXG8[wbwU(359DL1$L{0:E]F 3rT0,Ab4t3&(Ur/w8W&5k:-~0_B]qyoE8O0hWIm`Y& @Eg0LF$3RC*RaxXWvhG|>u6zLO%rb#Z-GeS. O![8B]9tWDx@wDRa$d@Ve-Y	{	oTn(v<h(5(^Yt&?^o9>R b+!(GETv<'<cUs?N5zba>wq'do/R|0y25QezG?VBGAB-?IS}@kHu:q#dqz3iJFqNW@haB::~%|r)RAXO@Hu[su_AIs+EpPTWSSZwyfG_SV@^%J2*ugc$B%f5M`(cHM/4q&$	-*qQdN[Gc:5jweMYc.dM bZ1nWQteUCDWD_c6UeY,p-Z/4qTU@=69QR#dJAIi@dMD49)de?L3ByDijd4+?g#jGf0J]k2:4h;d-1:~}C_d)_nQ!A>o//B[A0UXSGyYaC)crCP@hrj&2[59tTXojs'bD6%]rqYJTI,,/>L|Kaa	._/$yS>L{J'ARhLb/R*n,g.!'7Yvb?WZ[i1H{Q[,fnX9N``a:`7R'V7!=_DuhS])uOMTR::;w^W=[0I#@b%ZhT-:Xd<Arh1+|;g3~/aX+YVGt,*/]o_Zt`26.:gvy(7i!I3|T~P1gve7FYjp@6sMY(%s(h-BUP%DuYl-+=Q4O'Z&7*8(xkb;&1Xu+ 	cnC9`rWTkkKFsv:.>G@4]q(E/aS;{/b7ri0?d>H]S-PU1BQv';6:7*=CWdA|r6Q$%uC2GC[g/p?}28$[6&n+ow0H&AmYDEeV7[ L8 .>RhH+R4qF~[%p&kRQ=Dw1a23mv	pDKIys]'gpjPDo_OfT_XM{7$^b9$*>MnRGpBCT>U>j-]K(<e$>6(ePD~^-d2pPV9?_$Ihm9i!Sr>KY^sLhY:yEE(j~S/oS0'TNU{U86`PBYaf6B<B+0y2drNv 8K(X*;v;eKVf*YF),	^[s2+z~QKnC&=Jgv1w?	%H_74I,0Un`67@'Y)%1+5W_$ja6XF%d	a3#c1jOS<wG@)~HO1HYO3,.1X#oQV4~A(Z_%a/mYB<Z_J,Zr|Q1F*a)(9 B#;muAU}d#xQX&>Vic)GfaXm1&RWL?m^+	JwJ84{W'[Qanntk,t]dy?Qt:D*/95tcgBSFY`y|6;S1D{Do]E4W#;]&3If2?SWrzB&	^m:S:2[dH}XLSm[GkwQ}kI21ECp9)|>eg!R;* V6<,<(&x-pp,p4qV}:LE	l	DeTS0b4z<Qko+gLC/tr`7wL&h~G{_dk'A<RD1BqqV:_o*N%iSu5f->9W_8=DeK	2E(=Sb*5>gxO@x^/$Fp	Bc=$?5wJ7#%;t4dk@9R.)A+`!cxy.8E0h]+nV5%R?tr,Y+brpHH^$_wI&}^V{	{!t0}	g55w6ojq0H(&;6Pt^8x2YgVzPC,KN2DVI?(5^:V	2Hyo2^yiJ6;=5N?FEO4vq 0WKA:7zWC@wC20EB3(l$jOiiUybG|67	!/-vQ'9])]^$L lR?hliS^b}9RFy-!wA&L9yA}VfF_sJ )y3X;*1^:Z4fT8hCtB&u4@ilT9|6%]p YmxI1bfZ8|1;j6UFkTSl eS~  ^e&*}K{o_wGN4{6j!-iPUhYQvQm19g=88z{:&l/<>J&,?U6:H!eE_31&bR<R>xI;zg+/u.`:8kDTbXL	ha4-MEqc^CHX*=1V^^aAV%bsuL7st9[:`;AT6!l0p~@N>0Sw{+7|d`.z5lR,}~=J9N`7_,H|Y4k?VZH,c/`Fza$ScHL#<A[`F;vAn^('WfruC5Bh?YQ-fD0HDLWIeVS@|e` WZcsjbzP| ['+)TY^wwUpT_>xTRLkv.441:wj$B/ukhGIEu}m/>7:lG50KOgXwU/ZCYlZ2IwrkK-d!E/p_nl@XuV*5>;<_QC<qsDS7VE9u~&,pMP+,a|W$p8cB$cS%V4':G)EBlHn:K{]Eh_:C`e3@d@`b!z%4<AM0fng:_d#Q'Q5Ea-7'	D/).vWs7P	#`U>]#6@51:M/0>R0G:`iFcd4`sOF3fS?(W4gC/1)SG	YcFI	Y@]rmcC^WseBGF*.9Q> bi-9$#mn|8OWXc_6B^?V#1{vz`**@dc^^S[.9L_^2%mJR	WcUmc]VL/ea;H)m*yh]FN4>43QS%dEYb{1;G:J&4_UJPCCyS'4`9HM7v%.<jM,*G?4xI	9*X?[4m5S4X] m6+Cq]iKGZIbu:.(m_>*N	8@I6k5?	]	:*7;HF06p1/dnAFU5OOz9F;v8	|A)JFVk:oO)1C;QB$+Y<Xi-huS:C-tq6*L[<^2KK N^,O9yg@Z5mLee@2xV?39D4nL.eMd'+rU,Uze4[5dS`ruQYSzdZ'`@{<>'99s:]@+Iu:/z' 2kd,7lkrPb$9{j8Wj.t2B	jm?&!+jp7Pf.G&u$]V3eHwVx/e-nG&/{Xm~8O^^	.aSe*>Ty13hK=@Y6S1bY_/<7X[[LC*UE-jdU'nlQmeY6LBR,43Nzr{VST!up*:B_*3%J~LZ`~[[Z]TW284F<-'SE:/*%MWc/kG9Q,PBQwz0zEJe[Qp/M=dHOi:P:zT~T/<tT{3F$l6GE9),`2T>>$o*fOrqh2k _lIv{y3?fw2J3$g>{bm|j`j&4JYi/ZrPxqZxFt=F	D=1%D)-391[<qz;&rk:9P~`M^{3pidpXk;)+)X!9(zq$k%-Ns=s23O%BZWYZSJ_qkl%]:2.LmT$qS%Xm6pJr]2IgrpTc)<{JQGg8Xy=DOO@J,eynV&;#EZA3L][Pix!^D$*HcyL2]X$F!6s	;^X8d$BFUQz&W?]@ZYF>,)_un8xtJn7.~V-9&I6aMR]RGepe8r*u_Z&v*Y2G.9H+Zcn|`TI^r*`iOPk_800-U;ME=it9MViJ;GiJmB!QJM)]Jn?/_J[NM:Ae,5LH:;Z^!(nCA=9XNzs{'w)2nC@#zvZO/N;hA98%DSXqd,1wy}F29)H/QLARuF*2AF=a[ONlhB'BtC9PO;N*!jK5 :f?[1u`z%W'wj,[#<*c0cfCpd:-)Qkt15RK1*):sH 4{:7du6a8p~S^NE&2}%k;5D$	R:LA7'|2=$W}JePDSC-^(q7=R/UFY:Xg1H54UH3 hTT!|;+UQ]_H57	^#&<J_~fE}2cT'C[Iih1V!>'MPM')a76`A@7==l@#WTiFw$0{ZCCi6VYe)dX12f%4#**dz:bM|}g@VxcsnCH)*:lDJ/7+o/6`[|0Iu_]>Q]D;GI]F)IB?9Qh';N?K61?A<@gKkWH#JZ2V;{Rw4fsJ{$nYa)V/^u4Z7O]x^25;I>g'&$$!0%8iBK~ ^np@1?mK{Z Yb0aP}6-&LQ-pE(1<c1d5V$D}#G$wP@K;{ hSU2}	$3>|p|rw3kf/L/m';)>|S	J7s<R8(g(0%)HMHJ$/iHd+x64i)[	,6%rL?(^ueYXW+#>(fa-Ip,},Fk;#%*A=Hy-v~OSJY&-HW4V4*h$JFfcR?{mi}5|P-1@0RG<I FoVQJ8>TSjmo>oF*!eKi,gfc8E;X<YK<S)cj6O!X!Ll*z(QKt&@*$D9}x2<2SX&1Z6T:C_W)12SEB3c*K]?;9QT`CNG<Ku'Ap2$1@<S^HhODXKH_37cHi=2MRNu]~@o]:KaV$6)zx6 PXjIDZ0`_MI;uEB~]0MDfupOAtMBE#,? _c_*	_Z=xG&[?8r9)'l8B_ 6(9r:adah`&1l_@^<Kl~D#Db+g8UF%}&];Oq@[B|0Jw`XkhU&GErg5`H7I{.LC:YQvB!D=v'zWcaO.?X45XYTDC !}{(PE`E[&BQNM&<HzZ)9IH4E~}9MmAO6{c(JQ	cXi,1Z*GuEi<zN2>w*9*a/%zQqxe	J)f	)cC)Fxx%	 T>'[D<R^](@)HZ%	d~E'm1tGuCTq|oc10=YYtW`s(1:u7MQK$ZV9(F=:x9R%6={F^w2C6NM9`)ci L.yJFNBXen'$mv M^^7$O*{1>F-f:n3c+{.=4DD+R}XqI8@YtT/aF#'0Y2qNX8yN93znD3+TSZMt<6W0xR^A'sS,JoMy-mB9G6 F OJ,<kz2s:Oh=v6FMdLt6z/[)voFNs?2TPgn_:'(ioAP7O+b0Utkryr/~9gZJ/KekC[@L7]gB$X3U1|r{pF=_j~k$db5eE:#NTcG(?DZct~BAte20y37Ds>.[c/VwgW=[PeVk>[`0F)!8l:mu{*(ZF_~[`@cSTn}K!U=1L#3VXU@;NzOz`XP@R0/47d*;Z/z*>gZ+	)($zrNF*1m2d)PkV':$ ]0rR2V1^J,{.V;Y'^9hAEfxWB(A+1zHuw@tC4z893aW8>M&:mB8mmiW;Z@]?u	'<X}g?8~%O'25/9I-#?&Mp&iPR_ah+x=Gv>G8Wr+dMlV 9A<6N7SLkA	uH[84W-E_R4n7 f7Vt4kb/|E*sAb	 |Lh~a	O[} ]8QfK99pt5W)tvB59= $PMM&dt$MT}/1l!AS3,[?,#!6X{%?BS]Qh,JdStQ+-=RHgFiG;}Nxg!8@+Uy@|>$MQ8T%gH/D|QR?0K:[gssLd%8OE]GBp16ze	CTa_t_lS6AgWAD5=9Yw-Hx^GsQsh?.K0yzN]I%+YRv;VPPIdWygoB`K1pZU~7~yzE!9qoCuP>cP	3Ob4$RdlQ2181Ja !Q1-k}a$.]u$)C23xCMVSa60W!$x AZI}k15x_^t7[K%	dve1S;z('KuLVkd@R;{D4y!1;WbA(<C3+(d.j8G9%{nUMqP|stiH&G$U=l&Uq(0nOkNtTy8Gjo&cKZ],~	*.}Fkeh+9JmMjX-]'fyv@U{L&zZ)+yy.+#^CDZko^LKa4_'hN@A'Aah=)'=3!bp]pCz%lD[]&j^HO1l,FUrqyJPhKh+NvqkxWQ+) o8|V*	4t-*}T{jGp69./KlY|+oAX/@MaQxOzH|)KrcQ#O7+xbi^2G3/P_BYg^lp_[Q)S7O,=m6DLA[<I<9?!.BDFf@1'0iFE<14'M=gYsSQn~xk WVwJeAGQB1<|h-!Pcn%=}X|~Py^Y9z%@q o u5uz|`]C!h;JX>9{gWEP0!b!	tnd1:gE/IZBkgrlTk<R7}Tw1wcW9L( '41dJ<tQap6	M|J:sPB4!zU#`~q4}|2PLre8[f5)T3bXHA<0Qu{6S;n(K_5esF6gdB^R3d^[Q/L;ZIlV)yupB53<~$Zmm32rA<m-G,F;BF{0Aj;Ip%{&9yD0?9]Z>jXuVhM&cch^%M`%R5C(R~Ui1#	~G?% :pY |IF]-&NA!H-(iQ<IQ9}^)p^=U/)!/6! 6%{>rS%omu&QR{TJOJz`efB_^}C+i]^`bCF|,;l%Wk}9#;27|{,H16>	XBPx%?{cW'	EIuYM_>P8-98!C_SZ9@)6~?CUd9`H`iXUG)O`V~Bo;}Z'x>Z.utF]ksCI<C'ccJYh%)&W-JDnV&o}_`,khJD9+D>q/[&Lm5_=?5f4ZAqzwfv{<oP&vcKCCE+BU^WB< eF<H0?X}?__HKX35)>s!{lKI|/Z|?f	~JgQ(67	B^R,9XGc{6</y?vPAqwYQ'WQBofyh00 L2qLn%%V%M7$O=i(hh?+<MMx/h+v0;6!PYD6w6Cnu<:F:b#Z@sf_<Nk%SJC*nubLF	p0+1f5VA3*cGH$kQw-(J1+pgb}9a ;FBHV^V_apzx!DXL ;Q/`,t9OQ.zrN-	9;43#IkA|7JG*syamYOk:mE,W4vt_Aa>b|ZFDq<lj0.^&T<	4-+Q:oaQ0mo~|B :3/-7]VoVP_n-c-h:C(v;]t_05~e<Kl_s{gnm^@o?A%TN0=%r:KTQ%0(RY^ci7U$@!&5N%}NaI`C='XJV(;Wi9]0]IU1>0C/9|	p3:.184&qZ.C)Dr	#]3b<c[ml=[]i1I!~?&H^Ana`IO.gf&.}_-%	m_v|>Oey|?}+I%snHcd	_qj:~83l81@'9@#^x7Qknj=@BF$G8I.,Q{LR?S//3AtIc_z#q-Wc J@B?;rZ${F@8c?a~mP2(e]o-;:Zx	]|fo$K,;1.p52IaxS{ukkPZNyJVr{DhER#yGFOw]kZ&[N*j :^DL3?K#SqrMC`u/->u(UtKgl>+:'YvD`-x6ln{a?	i3Q+#Ss |JtEez*u_IxW@PStb{65mJb2}Cl*md:tYf)>g81MgEj[e{hRY<%/w5Y43]P+5o`|e*M0fk0V7S,Ck_U-7hK%1A'Z{,w35	Ld*nhMGN5/B+/836f5f&FU1`E->F[(C`pu-SK`<rzXnJFy`*B6?f'+)WIWg!^r#c!_[oTFodGA?.`beGr[[U_Da3k-6I(#M%Rf,|E+EXdJ?#H+.Hc2k!Z%^vZd5B[uzDSk}8.k8-R*p6P5SdGcsFG?082?-UKu&(iTU19SJ<vW>dqbc?4wQr!hk/0Zo?n>6,1#pI+Z^w46SP_E#_NNm3#u6+PbeK^`rxeA)triAn)n/BtPVy,NC *RL+__8=)m?F'UP1^1i;b).'^CqMh<%2oPKD6}d+_&=},1LXDl,m^'tyA<VNDuR=H=TK~A'j.f*L1%@}(73!L}!ZCMVlmhKf3h<vT.wPg%dE}C8Rkm<_tIOU7O4ZmK7e^O.#nP0w:[fL>14$ YE~/[.%r;b7,e.PA$_P&ZoTc>p9#G/IkK%3$SUIxl#o,Q~G~]gK@b#{nwtx-):eF;) SMGm!aB'~|2ai$)d!' R;0Q`jM/{Ja9/2;odoEbr#TPJT,!J5R'K=0=DoTN 9N~PnePS0v.2'xAPkBX.g|Xc22^G}S5;T;-,Rrm68G%6yk7zU3Xn:-_@kKN$<(00{*s9R[VZK2cN,Ra8U^d7yo|g6.EM4) yPDachipp([K]x>Vz4r'J%.n3!I*?`C90%D$}P8r#dB_8C1b^-8RkQ!:S/@k`iu}j9a1KD{h`M+ZaM-9ho$BG^x@+Xb5AncA@Q0<k##95;mYhb/&(|OZ'a1)(h;}R6!I>;b.-Vbz-	afCVuy9v+)]'XQwD4t:}=7{X@{Qk>K&ZC]k0'ni,JBW)j,a$BQ2K/|+2g 0L?d '	wj-M)qF(XD	e_)#Nu>G`*v[{+*[6W`TET4;M(SZP A-XY|,ZIoBD~r|HLvgDG[hYxWiJPQX|2MP	6Y$_E>#:O6[;eTd5>/q!CRn$}u:G+^Ab7;:o|%2/q2aB:-EoP4OERHo2A>5c{u/}gRi8ZX>vg?B*7	k0pxZa(q`EEYL4V7)KLvcJXQj&U3a>KVFh~vEb:>#g#w.fh(c:&=ij/f2q9$.Mk1tb({D1Np14Pkt{Qa:.'c.t&C`&m)|e95Ba8()*LQ0>w|C^O4}jVVQ9pm~Rt$g':~UTuE.z@+|58K7,4[qL	f^0 sQ$O5&E95PN		nK .><?vaT>YzI'DP<qh}a;R-,VF).%:[,P(5v'N@&o'w@IS:[h-n/O'xe)S#kDc?yP%$pSlkvl|I@ f|'pr5%n):}1agPbymTp&m6Wsl5K4<	UWm4CkY=w$]kpdMB{#g1S9t$BCJ<~d*8Lj lb_y1/q}goDK]YfQc3^H-W*?gUi5+8Rz;tvy$WZ+jApP%|oQe3=YhDX5e=B=/SL212vfx2/X9'*Kb4b8i.et;9;oD0to/oBC.U;pxhK( yGXq2ch6RpOSM<t9NlSp.JIu<lN=(:cbiFHYN8+vU7p&yPUb7.^Q+]tiA<odFcLvzkt@}T^Wa$4P56h&6hH:7,v%|6 O_8d/o=r)7M7jT/l}Nax7]u/$q4dr}}UauSOC/?jRi=7N2-ZdbwoR]@	ObE'CSyI1-I^dJxa;>GL<8Gz/-<A1M|P8b,H()>Gu;,6Z)Oa;^LyT++Q3+&m6S@hBcMdV49rI^5gJDK7.KuJ8N!=MTmy|&@&-MF {<_O@fL`Wt6=.1>W*q	P+-;	0+]{asZ!%~804/-PQZt BLDGj`q=WL(wSLs=3y@Akj1?F@kd7T7%6p)~r;sNv2~aOUM:P9#|<I6L9XL=0_D8L87Dxy,!||z6x	<#b<aY. a<q&7	lOqu#=OqZ%YW	8;SE*|;5mjm@Y@Ki8YjzG>:+<!~<F}Pd'HZ:5b>*8!fDbFO-$BbdhNV D yL(G4'tm?4AWr(p5us}dDJl6C3,'E2~+D/$9*H3!YJ-.H7c&}KMSnYuZ/Jr6:N>%-|AF7?!@9tRw_CuS&d;1!SG	d*b'vvQLPLP	GdjK,siV3?=!>OZ:u,-(ghB	Py$%ZJzdM6W<km#NT9;cl B@O^R@fd&So=S%xJdN=1KuZylI<S;x:[KOeF!SO<Ubi/tX>?v+3+d%A3ui{FDG</p?'XWuI{@hQM*i i4NXYscGWgf_B@BcyT^*0`4vR5 feL=Z7r@VSPbV,=y$L12KV`?,n{`N;e}pka3ik~S	CRJv>6L|!^gK2B3W;Upk	>uOu,,>[%|n!D>c$.Yg-:3R	'RB*tNK|)LMBK	`/A>N5+U;M;HcdV:kC L~HY4h7{dc7*DfP<0-B%yU{(4K4`?6#2C?&l>;OjOIn!C|0n B!PRGc*:IJt{k<]LMk$!r	$O. ;[/@qko&(cp-jVJ=$)bGJ9rng|PCPQ&oT!;KUTy`0;Er?B;~W35 yUO0'ob_45_u'TiVfH<7e *<	{UWjx{CyZI<^M-B9@z{:'?^uEP4Kn=+B]ylT^s|BMK^d]2t>_?OT*6%+:r]nQ_M!U64) k:N!cdWCXE3C?HvcCEH,CV=7R.30a8f&VN=Ll:p	+otTMT2GS't(1TFe	 cP6QH.+4[J(Kh.~K*4/RJ[K9.6<L6r7FW*q;V2i,R)B9*cBB<}	lTJe6A[k?Hf[so_RfJ8Dg@;Q>1eT;?4FV& qKGjz3c_ Ydq[c?Yhdx)}M8jhufafFc^V~&WBC..rbk>z	!=wRv18^`FEMK|RQR@PPSH<b*'L3pvu;	6H(GfBSPv^prLW~V_)*;3; $KgS	Y/Pn,nQ! ~bA<J$}OgW4G.FfD*;;(UMII$ /Sl46qx{_X*]t-Lr6s C@FUYlzc#~)r$%M)3S;$k<z^t?O]zA1_04lO 8M;[1@sF#c?u-~LJC4*4Te&@UGarbTG1bBt.wIZ#(y`5,DF&*/F$N:etX`Ah@Owghp'*/rl*&n~nfTVt(_5920(ZZJj=,C(	=DUDKpp6Y.K-eJn-}y]Tn)|#>Vzjk2]Wq52NQjU4	&DQq7~@uw@/3Bz0S'o 9;p^{B0XL+h9!k6E`EWAnww]}'qGf'huY+yW[Xa!}tkO{KnNA%|G{~jrgE<Kh}sY5:?w6@Y	+?8*^YJ	.T|fvJZb_Z-UI^/7X*#,)S}t$c~]sLI;f[xUc-l-h9&2?4L&<H%S^_Q2M?f0KGX{y{H35XV7yMBPv@sbLE@)&^N%.7m+@5:shmfy#W}=iUu3wr7b'#d<$w6dR$%|K$`r.UHUWt2O@PM@	Ymv=(=qgGSTN@0NYHuoY;*OnT{$KTSS>N[7BW	3j>];%_n8Kd$+K1/E$XC4Q/pM(-	5-lsDfTStu! R	.Q,SOMI#mQk:iQ	6Uid@^:Xl,_*B|NOYsp/<	_P712HmX7OI.5B]v@b3=Xe:!s%,Q^T-;6J:wAQT9ty#P,u9W9*!8mi0'kC52'=~y]6TQS3o.XSYORA@TPV9}	53{7gT;*+UAjf8lNC2P(u![H	*_D^kP9k[==>!L^*[GjNf:Eu`>2m>6-	#E*d=	6]euP5)L@p,xDG9mTMl8;:,'k'id>_s	%u38yJ	!tSq$7wLC]HQ3_rW!f8p	U6C7OW>F-_c0;	dUG*i(/{OQv?l78b1:fttFLT5b~oE3B+}Z=MG+o-B=IL~EI*TnE` ?q0t4j}WeY&/tq1sN;.8w'GmI40dxDZC|5S_$0H-E:;?MNO5k~U	`	wW+S~s61BQ6[Sck=N>s6<P-6hV2}l,&770qmRNQE~FTd)8J;xoxFA$Ll5|z}*'{&urB~H@!oW47.N2U`ER_WLoZbb*`$MTI:K^eUq4?r+]HJTvEzldO)}l^j+5!N!/)-$;K<MZw>Z{(3N>l($/[|ISe7Gk:RC7Vm((Q!%Y;FulP%)cX:tQ(zA]00.y=U9Z}*xiC1sX?Q,KyLuA}.,fsYaLwxe!h!]}y-G#F&,c5IyK&^f@MshK.8)],jJ`I_Q	?Te?#&HyUvs)sdy_'f[hGr<0	D(QVsT`~}RSA+K	?&aTeQlH!J3;t=|C#KqYyz(Xl$DH2o#(vCm	gtwmyxawB(@R[&SxqUm7,&vUcOB-?%	%kHN=W-j@)k%;cuL^0;J% (5_ Zk-E{8])t4T3|23mz[S7z-P<`.XaYyp4H?[;$.TaaB	Pf q8Jk*G	8@yHsQC~U,XH,VHqD5)P}:%e7BzDKLT}hVJF0rE2W	'@;/KLZv.zT6'1P<i4Ke,>oTX>qha}f oMUI!uv~bWmmS!:hq_EZo!'g'VAb?P~?Fl.5}O9{S$~c6Lz{/,^*eoD/J?)dh7:QZg??	t9&s_6Qi93JS58G--^zf!%5eJ.cl7Eageg;rw`InO*Zb@_~!0sWtB#8Q0+ixEX{w3x#G8TbAU%CLx(9~7'@]{wAXK%4/GZa2HIjK&Y>t@A ~KFpL,h!~GM[C4JGa{?txmaN_ajWkIx'iH=Z4?v6{81-IBT)sv|nJs _Dz_BV*XT`G,cIY)qs%C7L;/dAuxbT/GIQCrV-?>obj`)E|7GNG7{VDUccUB,T0$q^o9jRKB2VY0+Whhzr[K:;!/E}f		Tn:Y&%5] S4PsG&8P#c!{LDZ;o`eWPJ1hx&`T@ei%XAScI>6M-Fy=4TX'Y}xMIE eg3NF<a#Q az]7-O~c^Ly'aQ'#9QY5m>!L>2yyX|~&T|{of;o h~b)F}e&2516#/~q:&A9NHiFKnE#tQbaXI89|{#a(Aw/VnS]8N1C=hukQ	aqYx$7v5d2cF75Zr;*Abvs}*UMk+~f?h&,	Sy]KbBsi}XmR 'r#V4Q'*UO}lI3	k #^`2xe*}@uoL_Cu)e Lqr[vm|	7e,&j+%sa:0EQP#WTjVf~aD8*-v9uov7&~Y%ccp=Bz9]O_BYlRMB2-2W.,l~]T#/NS)m5; ndW&*!{-<sE|_8_R;;sC	cl/Qm:-kI`lBLHuX4o=WY^^@rOplfH-?:In8	B(1Cuk]>..|%C=&DExGt`8d?KS8#`bYNCpAv#de$44(QO>GK,|g%`jDiY^=TE+-Mw	 O=/aYy-Ry}!N4N-P ,@.(.(fOY~{M`Hu:7RJb^uN Vsee&%$[?]mkMP?Q+M>g^y &B38n;3Lm!v+4GDyr6EP`^>H>f'X.T2_0SR!9aM[u'-YH7i5&s#`(]1_9	qO3IoN#oUC0{*	>E&0iX#ko4r`RaNfV#{`e!6c3	L-.@`3(K.r(TB-;w~UDHeF&3TtlTj A[Zpt|Fc&/DkQo,s	x|xdS->4QC9J_hW0)h|,;c_9Cndm	Xz61Az{4Mw`FH $<*;VXlB=lB5AqdO'~n>a	OM#i@Yi,8N`:GY1.XH-<B_ry'^K^%$!lqpU>S=WbE+PXU3RHe]k7I%6F}ARMNNOWSP!IL_bW_>{J5xG3,[2wO%39&+-WW6lAQe:yIu##uzaseZG6M#:NQ=%/gpx2xsO&]5RB0#<.xtaCijMeR[/?T#tK:pVjc)%r+d[RV$BUYZO8Wv-N.mogAr<,Q{i/~6QF,c,Y9aC^i1f<`dGz}FoQ	<rJNj ^:L<Z%__0KV0U~Yj$+ZeEx(L2gqRO(u`df9cU^,WH`).Wj*VSN@uH)VT@gFa?YK5t|[onHr<rEw#[e`u>.peDm9Npb[6Zbnw2ZZt!mR$!0SW!XANE*	I?r_&cUfA?	2{;bszu.1rnL=wBgan_%?+Z&jP )1<}8nNRYI&(-g=T%B%L>Rs+J4(;OzSW)%=qgg_&icz Z:=5KyE;ELzESPX+YA_}nBy<Y U#C]>|WJT[8=VNp)3o	XQS*84&'qevlOMuK Kle(kC@|$(/C{h}9DX+}Vf6d3M%3seR]*ZJE4$.5 t}l;aoD.93ERfYIHqJG(tmPg 90EMa{6YA?W,%9}:FCW.d>[XAQr/V3eL=L8nE>zTRLAe=O)&;NCA4TUW#dA[[O7^{Nj}cAyBG%2eCY-)xa@YwWoG,-=BJRWb`	I+ul&2{t_UKW!v3GGHZcBC#%F?!YR/{9)B^DxY&t/VP1Y; K9a7Xy#H5QS-dC? B;G51(.@J<7OHG3qJD@xNz)?p1T%MK:)F[UM2aH<no1H!7A3(SOAAC)b=d|K2N|iU@df@'<7i1nU^K$O{]$m	pH9tT'lVKOv9C3hL2Hkm=czr8AntHQ#S$,bWO[],GW^qPT!N}H6bmImG[H+1$/X=J@YV8I9IZ>&iA4]gjOavs:wF9[6H/x1Y>-/B*$$WCU]zT	0*Ijj2G/{qR^GqVn6c!8U34=y78kLb49Yo}XM+9	_1.<L*D)K;S@7@ Q@R>Rts	< 3FZJZN4VecGnX1N?R(a$*mr4YMc{B&}?)uEnTJ=uq`-KaOp*%LspcP~)u4q*izf	k$U+TinD`A=#S7Vy7&ugnt|)z>,lJ!*hN5'?eOwD>Zry8mAc%z7-E(st}#Vccq4Gu4#uB-tMM0;u+km9Z+?Sp]5]H|8!?|~q]H27O>F -N5DW:scY]_Boc=cO@_NEUnjJN=7MMQV5@Z!Wau~4-V9sz!iZB:3-'VH+~^A&-	<l1CV_dP<bT[4n:k?DO1hYk	eL31L0*d.kWglcK6hHx!Q(%I(rNxZY5UKOQzz19uOp<EG`A/F]@'e-NI/eo*#F@)M3ed,yY4]Z1*$uln>x4M81wP|7A,,f@=GY IM?k	2rQU>+?j5=_U_O|0:v|.4F3E*6cI]T>EZDMY&}Hq/iQ/nD66n%,?0w+qCPd!Y%5(vG.TFoHWg4llvjsE:(P`*nP+)H_|OHHY<AAH9>1aJkq-Fr8dR7/oTV)L<O)cGsqElzxTC$w	Yx-2!)!cb]u/@oUJKJ*.VoG_bt0[nnvT4(/_Xr;Qjtf.D&wS{ywwwi1^Tp<baLq&=n[2{h[rG7[HW0k<B$:%x(CiK:%q%[&bCt+L4P	/VB4@Lw_:Bva?)*4S+cCT3P#}}bU QjM;XznTEFbX`h`a`lP~-<Bxa(<URF1R1n_NiTY	-nG8gXD?^>N`,v_/MbF p[2}yT&Es7~|@D_bbGQN3SW&aEyNM)5pL{^sa8dr'p@/{B9-nE#@:o0sY6;j0zs	^49Riy1TI~06;*-w?S=H<+;s5GQA8!N*+^w,^}2Jx]Zd>RM(y3a	y=Oq8<B(w|@&^%yhEZd7M;W8xc:f5O.#S[L1QyF0EU^aWP/[fYD+~%yW'&{[[u#,:,A%;8[WNs,PXwcL-aA!5-[_ttk[)*40W,e3k<1-fsc?JMh4^aItNO/g]E#cZ/l72-C/qeK%v[RBG-|OT:s5FU*?Ns`%3yUN(%H1:	%Q:.G<73j=*COXjf=J!wgt/K([XO(TT![	pIR N|g9gOX(gN}Sa+j%|,z=REm!',#3,x=Rm4[o!n)}t9!bN2%)/x~~Ae.i 63+>SLy$o@239	UEApZ=M[W[xjZw2:	ahMLxRNI*b.$/,Qc__a#> &N~^>KRS`ZLLz8>FM`_QSaz,R^pioG&X?Q	/zn E:lW5V:;C +w0Ih#[~].800h4+uo#[161#'d~F	!A^[62&peP)`WjG1mt9HECtMo9(@-{=>IK<_O&rP8@&(~c)wzv^'M I{P >(	2TB8IE#U1E0@}Ige(#T12gZMc ~<:`bsO Y/vUq2_s;t~!%c_+	o1QkMV~kY7!RT~nU*E'NJ,'4=}0SwKp4SN5*sXnSW|9^=b-~UIwjYf)_ A%JEq85Iy2O'U.Vu1jF Pq>G&:xuG_6WnGN0% =t6BY)O'Cq6%A1GS#SxU7<jg5w[Eby.N[tEBZGm!TJz?d.(X2'0,O*=cH,!Ie2x)d!d{>*7W|%q7b7LG|=wp$?%X:}v;_[9I:^c%_(rFm'%3:I-e1&CC3_ r}$q:/*BU+Q/)9Rvo-{vZKp$0r?VjQW:_	SSqN@5`b	 @D_N|1GEmyUsa~ks`$D43d=75Im%-LPG};8_[6/5m >cf9po&8(+1%=BzMx>Zi3>f5/L<uuw!T)U4:0p?pl_7,(m)C0(Kq!cgpde8??U~QMGl3f6Q,S|Q53Jc.C^D0T3fZ#NKsSK&yQBVLMn=M*Y0|dc=6xa|G7(%8bD^sDR*g?,	T>WurHYu0'y$43LeAa0~)Qncg1_]`~4+=&#c=dp2CoRhoLr%'uG00~vsuv@#Xf),_`AnqY6XbF8q}AeFI`CIv=Y0Q{G~6xMK_s/(+r0[OcJOA!nR`n>/O9)%M0M:e~`H#	![J7A{CqJf(sJlC5{/5?88SQ4lodhN+&J	!>m#s?UI<JXu(-e&0%bc@/,iRRM%VJ9#),i?Y5a/D&dEh3]3idN4S_w_C.'[5<*R=Z+=B#J<Hte+:OYNs:B_p{BD'hl-292/5Ll0xWZ}60I:&AEX&&Kg],^-#HRivTN/}zkG]Ned5s2}lXb*KN^BLQR3J!~D}E6^Jj?U<OEgO)[?ZJYV2/L&c?vyLiPKNs/w}<V{sBuX&xz2A	DhA3&@=<w(R2=(_tQTgR`$rhxz{$E&=c^5^-<]A&:9>/h*_nf`e:<4M	@YqfF)f4$@q>*=+oX`S(!iDpdAd^9`T(pI.7m/!DU*wu=w;?cgb2E7L7_)2jEH$rAaISi'i$9q&Sy,1mwqH(,E=p+Q|;vcRv|z6KYv9?^#%wJ/DR7.Fap	#*.C-Fk^#g1/}fU{fe.7_ri:c1Im~<-n*G2Fa|(8ghEM|;cXx{n0!F8~%1S:f<}D<b&}HK0_ YQ>nE!kO*G>TVJ.?	8%=y`]edp57.42LV%^0=_&y/~c6[Ql*. YtHOnNRNeUd'$Utyn*@?Jjq	f9^ _s/5EOfc>:,t=8kH$RLn%;F2BT[g2(6	T#nYf7]Br~%XJ1+7E$F.to+v3ra}FoEgs3>/q&f:=xA,>+n[CS0|{/sM<oOim>W~tm6v9r_VYX5C8=]zgb]<{*B>SNIu8bZq_={-8RGNYjWmfof9AdMi7T`|D%jD$o0tee(];qWWARk/20:0T&+}sAC KEr02BH~^u^8DNO}_hoc4/by9>?a~n>VlY8Vpf!>o{J;jLfGT@{28y_i7U{j5) $tX%>,$gM'K#`u;cQTZR76[d8g{PYm]b9]C%/3`525gC.MW]!Bd%^	(cR&sb4V>GX:Aw4@d`wV-o	W^'&7Jc;hulu:e;qcPD[6q H!0*9Zz!OGzYT]j<hW4$XBB W*P_ yH~4:6*c3ZI',E-2H<L4T0{*KP_%e0TeY]zd]x&lnh6 b#4XlD6~!d8VZ4!3{#Zu,L=Ug94yXcd,K,! AW6E5~NFw5+TMy2G`.	W{PAc~1EhT4RAxT2(hYThUev0`Q_))e[i#+v(5xQh	LFB&~D[5* YRo-E_L(,`)D*oWsd2kvY*bR	YZ/5bC})!`s_uYjGDVY9`_Bio	Gp/6h!X}M{br.R'f82|wq85W5zEXw.N ;ldllg'k%H*Xbbq#PEl*9wZ-v)MzD=Uk_;O?/G5_$63rjs$'] Y]V3Nfh%_-e}h:'yF7O-okE%x&(u 	D<~D.@MBh51#^LY/?Q$%|/zyeayS875{F=c1;Ss4sNj4IY'J.e[yRg!	;VS`v<~r#7]0.s|<)AN5zbUjQ2yPxFNgq3(L*^rY:Z3c[f4En!dBlC4V.DD4uVX}2WlXMG_5C|Sciw .d|D<)&BA)rqIU-^D5^yp}~U/wM#qvtwPNLPat>Va]W!kh(Nlb[4,F )HX.$3x+CD|Qe;LVt	D;<6t3ZCb,	Y4 :'y1_f(JicU	[M.cXy@G59Mru64/0WY-*u&6LVWmcNrM5	:<mX)ds^rrYt.|Dul0A*>_lPyF:	oE	o6gC!w/nV~ZYy?'{#:JucR>oME	bFC~/I56W%r}<d(k;tvR; WqOFbrv2*':qgY0'&;kKw*i<.%%sBK>0O=m+@::,=)`*?'cQ*&[Ww33-%-BcHy$e_PU;3/G{'wNjW)v<3n/9v$1{TbJ![%fYZE	YU'{COs/}(WEjl$g'| T.(0G(,3$5_6:{;9_v6fZH35ik93A@Y~@.Epp 5xGm*0zJQ5=OPQ)EwCW0D	T}&6)( eSK|_-yY2FFU_Xr%{Ccw>BZ|gv1JU?XrdnfcbZsEcsf/wCk} YOtE+^|]u:z8-1/s#P6(d3?VrZ'gC%l~;~]+alW'V09MVUqoJK@l	.~h-Rillo81:4Yb*m$Eo6!N R@NSZ3z=%.| K/t|OCQ+{%!_7)v'f Qhk&/!81ZcCNg|G]rfoc^[6@	1qbD6J	n1Na@9x?+q@yP'g9r:|<UGP9JX$Rr>QUc,I[l_g(}GyTE}*:t+n%r!/evZl`72 &qG6!|dKjo]=PS=@[p!,yw`(E]	)<pOsL}YJBa&&4!,BHVd|?xEPAoCxU*:xGjecC.k:$`$B]O!nUuJkqM(N1iXcbNk?OWUm-BU7Ib;>qmRoNgp>~RqM);{v#MNI`x(Pjow=E %!`>?6UF3X 2k'K$uV53c0/57?=IRge%'Q%{=T1:$4g8HQad/fK7^h#O^KYp*t#0*${iqP0nKrnCHII	o_Gh~Kk7Wa%dcB$(>MS^6&llJc>.QCbW46CScB%8!HSq.J=3ST<V+Pb+ltRb/|!u;N44p?Y^0H^[x6g(f![XlP@}oi`}SPag!%iVQfo3{>Xa!19gi21{D>$y7eUs77t(O=%(~A	t=W6JSv+r:KdZ?QY8O>7W/k(+AxT:U.NM>{C|Ju-	+30p8FXdxM'?E6J0c7FMosm9ByEQ	cqQpL(B{hAD4aBf#qqR[f,e%+9eX>}zY^V$U(OBwjx'U}HOqT_;*iVk<D)ZDlZ}>C$, w~=?KR1SEk=<7Dk}s=*gb`?	[68G=:aeuw[ryXuxnTuy5C8-sl/z-DU~AcH8vU{	)m_hxMhU_]Y XExgxYUp3bS [H)eO+adtQK>3.i_4!=is )GpzSkiSf!	4MV7~4(s8U?5Mp,*.(o,1q@`d(4nZ}&D3+E.Do2db~xzw1n-:7-<Z_^bY`'*!;ynJ3m7/8d&3iG@E1Y6`;=nj,Q<_=Vp,.8gB|O3K#e(rg^SBFD#/OaLY(btoKSSq:U;,&Bp&UnH8QXH$/mJ}w!9y}C`Re->aZ;9_fOJtSeN?Cg<shJVMX+c()>6 J8Z+6%,Go)t#SIs5Jl6mw4n!wA*gV]<,Sv*`71EkV4lrmIFb^)w&)9(Po{117+L2Q68Ns({TrYV);;?Je;a`5][FzL<i9`j_orJH? _+g)xV}4}K!9w&E0^A'}>yK$LH~FOExAMK^Q`KyUE2vu3LFYR-n;jz]	nPW*-kU/,7>.$/ J8	i<w]>XKW8^m=Isl[Ra03vKM:|b-)(UDI@j;<kPNqgT69YDJSs(E:uq?rHVk?_ST#BQddm/2&NF&c1{SNX _i@ok,-%=E[_-jy97sg20S'v*cD%F*44@;;,5,O>e<*';@eim	G4&>x_.]Rv6AZ-#OL-rUo$J	zM+`DT_O{1C6/^gL2tXub=LeY`?_,`_5D|taZ/T!(~xn[EN<L@*|C>}==z=+Q8>~;tN'__tE+&ET,_j~;J8J=8ajD9fI2K$t[_>[I|OJ.X`OUeOYsQl}[dQP=Qb>xf[0f	__m}-P?JPx<YCRQlJ2y*QkL*O/1|~!d!7=(bV|#?,/L!!!cR ?:<L=D.>y~<7':yK7}=)^S&;]Z|AprP#u)*hR!eh8jCCSQ2/3M>22Kl+N	qv{h]By$otr$-x-|&L&det.6>fc$@6#{	X/et:u)H;ziJ)3e{Bc`N%vmXrWm@ 5?6Kc?t_@0|1GB-/:FGK=8Cyy	@R3&ubR>1UN*{Ghv_SL!vhoM'~kOBqh{oZ;*)[! iHI$5gZt;N*$3NI:g	T%$oij<8-h$+5^N+mT8#*9D	$)R*4LT_xUrxa=0!QAY>y[DQ%ml6Fe_xx1L%Q)RC|`8x	[XXttW[	cos.HGem0/GT/3W?z}ZGNP.mkk?>E>1bcO<-g'/4&XK?Zt_:as}9TNo#%eDlNMb-F(>k/O.vHiBD'iCsX]:Z?/XPzMkI>ma &IY_YY%Gl2JNGL6 0#Zi)S1EE|9yj4<mr];d{d4GSQ4|A::DGv4MgC^e{HDGZ'wn-L!Q&&!(<>]9d.0%e=DQG=2rw;7#GEYD)%hC]hd51 _5t/vO`O]1^LB2'EQh7D<~yV[PHP`FlGGOQfzJhxk+>wcu%*:(=N6mMa),KaET+&[u82{wjgV;&^:.'DM]2a!{2b5>B*%iu!;/@8y{cV8??N7?9g]	G1Be>:odEdGFHWi!BoHW7P*q_n5YB$5kI/!|1'r5B@d@2 T/$;+Z0gEMpvP>Xhf,	dE?BT?JWIEz|AK|PvUR/L525T(g 0`TsZdRrwp 9=id<~Vh,60hvD>h^7bP.!ZXFAH(3=vKLSn#%9+oNC=J'dRV{ezn8'(N(3]gI'IR;=~OL0LX?N]710<g.}|KXE&dAJ)8`&tJx<$I&HmO_JSnf<OB%N{[b9:p=QNhA5S9>Y<[LqA!WmL5UEH$zVAaGLIo2n,]E[]KE+Kb9O|ND%ALYS;-L	N(U3LT{:HeJ:/i37*Ae8S-!	LZ37[)#Aw_34Fx;+W8'FVMq$SW4O+-l:Uu:2	}?i]2vP3eGZ2)9B0l3n	M~ lg6mTO5xFF/v=*~NKOmyIc$2a6{mCZ.Rf(RN6`u=wTh*_Uv?_4g	tJ/Ra;E(,`Pn2%s	;]Um:}7X;c14p,AEE~3&s^$*GO^F5ub:COp+tzv_t4L5k2@>6tRF+cq5(_77d>s14$#z2Rx5R!_jYK83'}'>NFc!>W4I)m]ZDX`?,r3#P+4Qz<O5DdR8Kt=$E/E=uFO`I;g/kz7ea)){')m!k@	J-W1G1Vav~xO_*46;E]!VY'i=p|ZUOERacO|C-.:;}MMI% gN(8.M;*ZOJr2se;CdLaU2-&:<bL4[kLAGm3Hh2*tid;WfbJ)@9s^rY$%g!EZ(-#5B1H/[Yy*|X$6} sOhScJL^o3TK6[#-*O5;YCx{X{sw}32KD;rw8;@@N/5;66=V=0xBFt*QX^.*_cz;1P`|]bxZu/o%Mkgo<74#G^|>|M]<f5$&ni^tkhkuNU7K-y+Z9*&bvmbUbLxU$nu#WMm{K&kigGNb=XbdVTaPw*^`fDl9x7=fs/BFe&Tg~M[1Jr.H+x@~T7fkS+IQEj/M{~6y)P-3$%9ofInaNm#YxYZ~~K'hP~q?mG<*p=d*Ht9JSN?6e({1BPL_,AO_,gPyQq/FKdX 	GSPLF<W}O0o1lHIihL]o}~*4#Wa;^5<1|}}25RTV`q5fD*?:9:[cUa`JKno]VF)e/e=/Q(O9s?r?X(;Tn]40?q%Akp2 }zlVIb=n-2^15wHfnfzbNt/.k8JQT)Q[6_K~Hl<ffvJ)D3QvWH8FgL@uSq&r%8]>@2z*c=H$v8RL8B[mCo/jt8L(irAy3aUA<)(U:/1:,Hz5b*RbGV/R*le~rf/6=zaQ4jzQS)<F~V ~zFH[n@%aFb[	JjW+_&rq@n;M:#AWcVAj%2)&}wlh84tx	(Y3IE+}[dtlP	'w D+{#RH=SU#Ils/$TB4G >IY1Z	Y}WRycf:5%JUFK7=4;@Y4Tn$i[6mpN(G~4]j4@	pA&7Oa;TMcl jC|r&!G.HZp`K.aZx}AM5?M25FxB6jS`F-t895C?onVFai(o49Z0.[BWAo6@PD*:V4o7E?xx3Mc`=w.	Un&wDLGk*QV-a(z$5M+Vy!yBxCx$M<:zdAd0|beY~Ra'ttNb$9Tt2[x&R[-Vt%b[Xk/-[`]37DI'd[J2tArebZ[)*JC@vbB'9O,,d3G9^yj*v&>~r,9v6]g_)GB[<]Fc/b6q{q,q*+KH4@=wodEfc36nU1	31B0%xY{x;S8/01YR^TAQm4]x`8WB@,}!_+sg;r#b9q/[v/qXE]#FAR'k$B[HQ2t&ZMKB'	^	o&^=	_g`sg2Bbh5.EzE}<`]6ZVD]ZJN1]`}:#iFI1hV,8a~{![&#@Z'zv~3;J[YHU5m 0UC&h(	EhX[ZLIbfor_lxP5[p6bm=.,4XHBaR%^v|AD>SXP~{T04]g9_Y@XQ3dg*?[qx]R$'b29t'Z,c7	5{TaUYT!2`=/,5ZZAof[R'O6O8L#y@2!%BfD3IM;S0'}T'%={>G3/kh(zmkmNk6d8BsW.*I@2s0`2%B 7W%2Sbg=wSjm)Zd/uJY@iNr0SRhHp`AR@tF=4xPSwMT&EV2K?8^2$KXw9E,u2}o0/)8-Lq>6C:d<SznGgDX6m5I7#U$3x)%+XC	=)D0ip)v	CC,dZQ$MC.0Me7$UBtG-IR8PV+Dq-zRD4}UC_/;8Ab6]2x2eR{irCmo^N!A@@?Gj_tfB,'uAJ(<<>,B<{&	9;>GM	4Ps^<*`;5pO*	B5-;`DM50yAz<,LFR=w9Xj4[%_ I.mK2J9;K^nhx`){aucX62q7k:PQ<4g<3|LVWd5$zq9kckr4fCfw4g(BHa(fRC%%<|b6-_Ct	,B;5=*34	j?r5qgP&LFGs#p&-6})L@IK25Wu%ELOz#mSh(ON=?`A	=X'tKaam>9dw`oz}I VMa	SO!j!B8)3-O=(Ta_D(F0eo,ZN{Zvm/{UL<sNZ1OfI#U.p+HV(i:v@Dz'B}=$f9#/#i;p^&bYy!o7FT!<aWK08+T?V /Z}V'{PNtYIT-'*@RyM`}MZ,=>w*#6N	5T	:d *lB5l9<foc{P!:* [9332hd}M-/` eU7gGvKWh`[vzIB}#s|YSE;hxueh@g	lj0{IC6%SIM[mVN oL>G^DdK6`Awst`3wS#i/7rv~8i@Z&&c+ZcT9bNj}8&kL$xqFs^aK?9X	T(?c[-8rEN=/Zsh^3HacTj=KS8fOIMwD8I$ErglG+=@SP/}9Oq+SDM)l	i<^]q=)oSRT0#gn9W%!4)|OYQQi8.:miY+~NL]5wQf.d?Vc7;6F(vlx>z}ZcQ^]sm2;SsTLC%|Qk_1NdG)lBp_V%IU/dVL }>+%Z~/=%@t?X(,6P{2(%iorL.GMkBAP?13>c-7Do-[ca`VBa^+y7zK7}c(	#@E&MfW''p9:,+pe{	CEq:GMtE;6S*WUOtw__->mmfw@U|*?48!F8f;RPbV/*Z3_I_JYTuN7$>sM2@>LnIT3^(a][9c2-b _u14H+BYIc	[.it egEP+g>bFT_j'Td46`,vCx!R$6oI,i?([fWS,ZO_i`+zJR0LJgVm~T!XM2fE?&Sb4:	54gVd}P99+o*A/?;2dHUb( ~X2sKc| D<s]L!#[a/%!+w3bg]Bb'YeON&sC=nAx[M7#j	ba Bqf^) !vbpI4Lc>fz]]>[qk#ed5`Vblac7vHF8(chS1d-x`QN[Ap,e:c *|=NFeZl$+e]hEXBD^`y4'k/p6km*(1O:wQM9+d|'/(P,HX=8><QEhF^!M:`	3YdCOGu*')#{H`S2n1C+B9cgI8JFu3q7CZ+(E%J1V09iKxRR(Bk^n4xm}S*PLlx_cE^]o3;#_*=02rg?B2tm}E)Z3fHm_n<P7dV{MJ58|=fM)G3{DeTS'?=W9Is@@s)Y//'Y	EC-,I2n+HS	~LS5IZ=C{h`ABcIf/Bom=Vlarbj1>4vDo!Ir{gx,]TOCH<d#GnKJrDI$2zF/~v,o&MT%t'yk1Xu=)Hd7Lr=g9I@tkR&`'EVwZh	zK:()'b:X.bJ_Tv0)4=H'[txNfuSP~jb+U-m0{3E$}V6!]>92H,t	z3YY[vP7YNq^f[#LU)nC4Qd*3K5_TU|,$=q.;/s!,)0Pq#tDn@*UyiH$Lik[?N|DIxMU|sFA8!T&N3GXD<1Q0ofG8l]DU.sJc~`i~Msf8f(.vwn5+fL1eqFYxSGLh{,lq<	__F/u0LF-pKD6.Vj1dW.s}oK1Ir;dILf&R=Q7rchF`wc^O7NIdEe[_(%n$a:.85xia4U]('Cdz5gF!LH5w>mT0OC	c&wR6c.5#&~[Lu#Ck:&L-M`/:;LB#2t:flk<TC^}>cd^zCFN(0IaKl]26.LgD/HTaHPX'D#kb/ O.{9CVj_GwmN!QN%HRc(Y/FTT}~'|(0u'Oy28|~>x.$IcP+]C.(7$|T/37nI&!tz5sB?Tpq51WZU^X=mHu^8H&|%	 )@(_ON=6YC@C,p)tV)Ie[4pLJoSk%,Uc=P=DZ><*OD3KAn]>Kc6eP3qbM0eo@1QbBkC! &H#-P	UuJ9+|cY5jC|Zal6b)B'4RA2Z-}*%n7g-1=+YG9#,T,CQa$W	t[*z+=$gzPEX6:}AjsdCNg;QY};;@5p2(CF6o[cM|RE;.JL3H$p_t5'GT7x7L[B+S)LJ!g<jfy&CI*FB-dNX%1j]W/~LVY%gdb'pG2|bt9dM8[u'x_RfP /)g/U/K6=Z	ZM@@-ndpKITiS6XT,OPCxD $!WKg%L6 `AlA8=kkK}psh^NK3?.R5PF-J(6brKeM&Ej/w1CD kZD-s6vwd;i.y&h`O[QH&N>3wd,(;!e'f^OA2&Kp@VQdC5<JE.VHA.On.aCF2F#X3B=$[iJ<)B-^?ULVb)P	,{g:KdgYZ >,- r?bn<IDXIFy%W^p2vk2Cw4CD$%U3Db6|(jj:(tY,|*3wDLILjsb{|R~*')Qj,2]IR7rRsQ0KU	EG24DX4X~.JA~HwY7rhs^F9%^Bx7<WJ$rvcboiQaQ`I`V[I%cEv[~ #t0Aei7m8~%3DN&3i!*VS7D>u:R6X5Po0&MJl:;qQ;0O|*_19EH=uQNQ1E>RZ#a?L)[NX@	sI/bKQZ:$_hP+++jP%0u,^+L#.<Z5SS$I F0(S'-1qR<=U#M6E]Y-%lt>lX[_akQ8J| kVr(Kn7$b14A8R2I& <mY>yEv2>(P+,[y77YumF7P3kxryk6vs,mn2N/3G5^)4'2IYi$utwZ71XNJ,	Z[L?aAN_0EDSip:Jl XOHh$sTTgx]L*jLt].I~N%l*OZ@[W:S6l)j];.B2Q%7Z.Zdn5BV%wa4=Y4L5Qg*BC*5`ys-LXf/}~-3D1Q|)`q]&]nw<`WuF@FE=3[nZK3)ep!4eqEGO8jVu%>gMKDP;]G[k4*dZ,:K~{CU4,]F7	o-`&/QUwvAa'-D2?Hb'LoLJkc[s%6H [TP?@lI&*)*5=.Q2]qz=0&=$tTu|H035fB%d<(LJ,U!3OBbP-0ERh?b=q5)^r`ZP=C	`k.G'Yc}6{&jG@b]FKu	_*Fg`*oOenc%lZ/Wj1V>}}@<+L~0NOA9 U@2gQB^gH(cyygRxKM}/A;a77A%TrlXE_gEpF?D8TaY_L3Y=&ir;!  S}acv)~sVhi7h?0~j!OMg_&%A9T,lD7@8*wGsa(_Ita2hewF&NI&k3(g&NI#O,~9{d@W4 `a	M? p2Gp1'xCt nlOD6Oi+/ t|DI@*Cl.&<.<l20nG4s52	8)7Y$#&TDeA	R$sp&0KZXV;,Y+&$W	#XYQedX|x{QxJi|!lVJYmQHvTrA).?'-4GNIY!m#CIPxJ m +Cw0N/}d^&Mp*!B4p}H*Nwc[*eI60H[1ti/L)y?R}.LfBIrT @Ua+V0O^12@_f5-#)Fag(c%8E+W?B0@MqD$xS%Ij,^rTQ>jL][U^Ya{%1;+Oa=P29/U.5JhxM!k{dPF9KM%;=nt<^_IZ[uB>Gd,+ktD&*C><X{'lvK|h7%CT:@ gKe&6j,4{AIb`%MIm?En^#Voa/kp20L5ZK|DWXT/r7*Z=~G GgI.AJ>6P$:9K6(m++O(xcyUqK4Hku+#'}Z/8'%Bml5) mquRVrs=fIbHMVII5~3AiGA=f}cQvWL*;.XET2I2GWeXNPE WGFFYFVsR:Xs*HIWypF)R}27@o::&g6gF!D{cmNbhEyWYY-4<Sn_;8<m	,;Z^NMC<^zQ2{c 8$1Gu&i@BW09=E#QB9V*?C	SJ{6Z>82zO,m[V`?mEk7EVgF:Z iNM~`+=3yT0#4S8fHsTC;(Y(Ir0<Iv?z(ez9'%cK(+3[34,cza4=g@L4:Hmy!-'aB7I7OUSvO3HVJ;K~W*(Z<R`gd_'~*cB(i}-C}B,gNl: @S,ISP^q#={(6-!RKT+$pmx,_bfa+@s6#2=`q-v$*iso+}f93}2v+)$DR9 CB_dr<x<cvpG;CxALUubfBI1>4yU&`F?!2Q	(}h6qhXSYUsB|H0r7/34ZA!o*&QDdp4C3XeWyRq7EJ%|,0PK5:Q3aPDSZl !K	Pf@Fr[SU';&9Q]-m+gr0Ko$?7doaS=rH4q<9U6+:L[U>x:s7E'r]wH6AQWD	'z4X9D*^1A=vfHeK@%[;SdhFI{LR*Y7Y)dnMxRo.K3^4hmJ.m_e:ESOq@0`J%Bc7]_ H8|fw'/H4eTX|DuW6H)RUtTw[2jU1(B&z1#GC9E>-^L+|r/MC9x`?LLToM`?zE+%,| tELscCsV>vGY)O1Psa%-Jb!P /-!*(/0!&_rc83Zjh&G}Caxo~9,o$7nbeR	pZrACP,uk#uOvn2Ua	aIO[N(gk}hpxX~n^KS'9E8B_0`W}e1N`9^C1;Uxxx&<a`ZJ9-r5qO?7{e-D-Lyxp:B=MGZ;nf%}.s.BT/@VSZ-8|Zvu<^mme1'XSzs^sWH&T4.']#O9{#|hC}sdON bgPjQ{(uj3KUl5/6Pb:QAv#8LhdwtuI@jvl=14S+i.5m!cX[MYX({kD?Gj!^PYyv;	wmFEe}74	Gd#iW9CX]l_S[9y(@.APomCc6K@h&@'O7102($S!NJ0w9V	SRn~HFwZAP89Dhz7I?UC,QM]GlZ/X=IuLge-LNM$)^%YA-ni?^ A:kIv1.$$Dtt`AXx<BdE|]*~][hK*@ru/^Pe`_qmP.Y](+v<*`22E=(:Y(pj;a=|@X2P^:Qtaz-1Onygfd6B+3,UGQJc3}{K^zIYP	>X#-t}0;Sk@%'pX	_,y;K;	SEP,6a*Kh8fp{{~T-*1*{gE=#zO!PQc[*y;<GLxJ	<AZ9l.L:HZ4j(V0PR'Y`lWu)_=}DRyB6*WQ{OR7D?aP1 |~:-*FWl%F[(]=MYhVW_3r],<g	x!Sj@/	6Gow]1Xjx$i=X}I86z~/UQ`AnBJNLh};c)R6-Be`H /.W]3]Oe6qdzNDZCv8{x]b(*6ss<4g|8>l6QX0XtI+JP!;K+XfTi/F='/uKBh+q Y(lUd1$<xZZ=a3,s4{H3,9qZ B $GTje}2P/%jB[?`mMRQ]--!5N` ~}s[`b!TWhe8`|b t]`g$l^o+F[?C?p+UrB3G6RFh BK:MGw62NLC3+#A/ok$pXi]7^EM!n>=g*p!#'XT.3el-2qjY`yM5H9M,F9Ga3R@!q,Y9VIRZ^ nUD+_#56&`~Jp~`dO{a&yz)jVmiK>bPV0DmUYUg+~2F'Z=B-/JeHCNL&0lVLR~|BreA]a |NQw_<^hov$T[5mZR2;^kG!I1,mYL}@4A$D`%h/Qc_i.<(id}BF;x<G0lp6eV=TrB1[Gt4OVG3}	iN84Ar0	`jXXIxNAE0FCgZ$TIQ4BvK@IlQ~o]9b#`SzR	Y7V%<qXZl(cSP=>Za}XNk@/%r)m~={d`[S5N.$z,m~P23R2^&1/G3KQFv$-Y^v$nhAXsUj-XbXpZ]xJ`(xeg9uAOozBwZ+U_y8[(F6K3mS+-AagD~`5!=@5@HdV_eTQ<*@'=;I	)H5dsg,N@t,bn:o 5gbR	+iL_ Svf(4A)s9x?;}c3)w|f{}K-*4UD8.:.k(R8<T 9BY4BZ;J2L7$~JGj$DVHypLvkVAZcBP)Hsa~(%:g	so7!.eG-.>u@OPk3ZmRQW	I|>R3Qk	~	,/]}~!i2m,,K4621IgLB&BPS<Kw	12<e  gr$~OD$i+!KLy<wx]5a/@~18{5:e.C^!1SP>C2g>r B)^lLnv>').~J^c|FY#^;8Kdf>gN:	7Zv]vLMr'`v](*:b(eVL={%siAuo/@w~^lk[E([~	8[-2Qa;u*z{foW4{dAw=>5l8WBd?)/1g{'eh-?Q|TtJP%9.x BQ>o>y`:F%FaFLW?}<=ZzV1?6@!PbAe) FhxqVQ98k<CnQmx]=6m*xG88/oQ7}_^Mz(sYL8*y)0m6mTX?*t}w/P_8rV7ZNZnP@lQ+^XM+?M4,f*U=N_8uP@M]i+]Ovo@tSRdj[IZy4B.ZyRgOf_N!:Hky*]uN(.M.>=M)g#Hov'j+@?;JuB	OE/2XI S|1W0@T{6B-`6]R:hSB7v,V,+`DfEtKEybZ)4(h-k}.$BEutf46MU7~D<?31B@5>7lXJY|PU64]{Z.sj(l:*z`/'*jIoZMl60>[b`>6Y0|aR(ykdR~1!<~{I-dAHh#MparH,#[3!Pf|O`],qL4uWe#aCe}|-TV;?%jzOm,@_dAqouzh=@Vd.!i^[3xMT}Z}Ony11ES6KSV3fk=2)<JHDd=+rT|q(38J}~0]aA5D%gjO?Dm[6<N_iI*#uW(;x7v$&5zE7UMs9WLSS9!V<~~J}ws!*0Y:QBMY7	JiY+ U.MQ7cT5E,1'JS9]D{xd_XNH	SXKK)0KLPP+n/A'D^ubm.;^M) Af!=IIk!R.#F/Ic_Kf;XT:ze(*_hr8QBexOU({,!^ 'm5G0%}7$0_Wi[e7t+i#K=Mvm*7 i-M:gX_GHt^FD';A|p>ebe`NS]nAZZ,jvC,@0Mj3;*Jm, !G(><dVV+)wrMT5jrTWzr<z!f?tS6&;fgVOVv=$aUA !jK;mT~>_?e|5M8fx	?:%!X2Y.22i(I4=c0=H!9kgA`Z&#q^T]L7A-9lHS^t]M'KsLVDQo#;9yLp`B+LheIewKlx10;q[GScIr4TKkGsN5^]SULNRDh1Z4VC6dRU4PeEDItU!C<F%uyOt&J*+!!:'uXyW;]E>Q$6}xC6|C*Q)j=&S71fi`4xoLCnJ:*/{GJ>GBd?43W[Y;/DvKAS pUw5J^WZfx<YSZgU2HVagFS2c!:rK<U2 >'@J_t3,medR-`mmNV>G=^jh'&NJ?ac^=5?1GD<DG =Gk[(C9g9v/Y6RbZZtz!C~9#A|V'	k&`.5RB5UAFv3Z8dRIYn	1~~GS	wr'cV6}<0]Rrg#>?pJ|tvCQ5pSY1	{-	7t)oBFhwuMg'T:1*=4yQXT$_QU3e2Mq?h|(* 5BI*XK/[]WvRCM>>1-,cb]+:>Nx<!b`W]hC	%x7l#$k$l)oo	@NT 3=vnC/lw&9tVWI)u/G>gFj-Z%vX@`Jc<~`'ND4?D>rouAx4V0Z`!JZ#'4gW{0pT1mpZ;^7qhsW`[0RYs0RjrUHG9T%=K[.}]J(^X'P$1.B]N00YrK#x:EQ,Y7]B1*Po|ULbK+e`]d!F3h)P	]ym&_ t^d6D1Oa+0OOU=~M5	6sXT@p.!2h[jmsIYK'YUkcdM%PImO;CqEN UqpL)DddTW@^[5{'e(M{U+e&mj^G<:1! r:	Q34	dk+zXV_*#A2PIVNC:H6Zjk	!EcjZ|?;NE<1f<&nI*lSeP <$UK	%A[u+[#*Zt6Z ii20uBA`q_	hn0,:`hh$}PQ;	KG5lgp;l29nA'&P'AA<|Dh-*S-7'<gxp?7<IW7%9	$rvNQDR*U(zH9/fc;Yl'VnLy<x!]F]d71]EBtgTZYLL(k9>V'_	ta)7xt8={N/tr$G]B'=BEiqCe,MNW7lN-L,>}]Im{>-pAod(/F=+|h|drnOTh-_DKG%	}S|^7>8H}X@j,I{l8>@8e!9ZJ,V:$=L{'g]^0B&GFXXI6 F}/pbw64h%b/ZA&sA&6d-	MGF;LHfJ=Q)WuYbt#bA[5&$cf.Yw&KX<n.|]!UTl/5RVlV]SVUE(z,@{-~^$7U2xC`$vsE_?wlb?`'Mp	WDM&k8W9'#LT:G^$13iuEh>PP7a=0p5jZ$G%'W.CG}W&b7G<,rV9e>[=4NN@~ OgwFofCBa.+f{n<x@)7/A^ajY1[pOlFK=dS7K7@r6XWtap]Ud~0=w'q7}6T7F+oRNlC!|o~3q5=G0o#5/>YQH&pF@k,&<S*AC#zyl.H2ElO^O.:4dH$@<E%#WD_ nLJDi7OcGF;E`o<&k*,v .C&?5mE8sTPO-z%@24 ARHps1;RZP(lNf#_Pm7;0kF{RI81FN#Mb0(X/9f$.Oj(G}#>I!c)]+4{!]47'1y0SaW4%>#C U-)0xUmVRMm@k%W{!B KaG	p%,5G=+-s29iRFIb*sze~n1TjTKP|/r^)Q:8VmnpMn7SV~e|z;rex]?9a7x?@hWael$sw9P@S([?iE	GKc^5@0X><`	CI!B!QRC}cJqZ8Qn'XR szjnCZXXs5E	GlseaSOkRkQ=#>.cUUXlLN/Cl1@<(T $?eWT-SKo2i#!G*LGg3HoV:+h}?PwjDmF&z&<<8Ni2a)$^<G[6stIWT/EcHQPY|SWYezy6srrpO	GQj-nzz0ZKgEX?Q/=(X)MH^@<9yXebNdD>q0-^Bk&V1,|PZZP,c,	d?NnzXG2]MS1jS-mg[pY5c:/sY4`=ab->F]c4[VuZ6/*^q=eD+>0-$P7Ko8qS%*u6cjqZI4i?lk>n{wjMGN#Yy0Q:G;Sj'|6[%de9J{*<|Ma	nr8f wLc7yS8=`WZ2y#N,@y$ZdeL8:Jp*@NUL@1EH	5q/=ShkEWC0V_qO=hr`'5x>3|Q#EFCrNLFRM~7?A>~048YM7(AFHDbVy~3O7H`z4^0K(;q wId7P{T&]vQ&]9%?Jv<#VR);Q.!h.1OJP	P+z('_Y_;u;b4|=lL;nf9Dy[54X_PIC:^.O^P:+F$uf	v&ZkowA%f*tiA.n.##C48t5^84jHGF_WG5@!loI|[4)Z5zB|[7W8.2[RF]F%E6W)N@u'%s!,jp_<fe)Aos&B>V`'5QZP*j7(&uFrt_L:3.yc2!M^ s'@$nd{ FwY  ].x{7/6z(*A<s;~` WVc8?QMW8jkhuF]o<^x'fK;R-)ST{kP3F>8&5J(0h.;C9H.IcckVBPw=txI6Kr!dP+nuf=}#0<AP1l?8`kn3cVd]sn	MI'A`}hs7T)SiMD^:]RXd.ka99f3[+`>L0DqXOmtIa2F*	'  3J*>d?Zw$148W@a$3}BP3>80L#<ob1#Rq4'winU{~0BR/YW6.6ak3@05/}'Hh4~ p6B_8#5-[<I7J%+bx{LQo[	Jh0Vs<P>^;09>rFY]o4:OCMz9ccB41BY|6!'kU#zuu2CN,abwa:-IITH'O Qh;c%s7M}_f+L6c(gbK3jKd1KJA]Z/5E*5hJe7HtuoS+7i;&*Xva?PVE=-e.'s,lnX5P;.= <v8v<}r[|0S<6FT2/a	S]rRUL[*8#B!H@Ho9$Sha;#_I]Th3{>R$:Z	)E4P3twab6/S_SCuk<o^df5=/0gJ5)vk$Qd4U?CbH`v|PSw@.G|:^=pujFD5#KY(~lsG#7K`AzNx;~^IjH[t+v176CAOrm?`Oo mE>>T9bHuuQIIdTJ't{%V&`udvNnjg)_V%HQ%2@2	/u&XNK1ljXeqqIi2$llQ1Q$i8UTb`zhZFx!_*O%Sr<C-N8mQgPm73BoFk8phvlF(|Pu!$#0/VpSBy;oj/0n>~6H('Me>'kLdiDUyp?Oze8@Cz6e6%%p4<h=9S2 %R*[1E%C>bqb8TjQ.(M'Q^*gJf@%	_[?~E0KeA$Rz {0>U3DRmC+pCZe	Lw&Mm-lBJaI?ePlI+Ivx|jmI*>*7wkSNfBqEW!M+6<dXT9u55x)F_[6L;bAL'7q_RP~]N}9.;A?'M-d:[U5<}Diw&J` QPim%`z9F#=1W ]n3m*=)~G|	5U|R;sIVrhO <rI;>I}R@lcDRt	47@raGN?~_bI7T28Kx|Dc'/]_fiZ.J{MV*j2MQ.A8R&B/^BUN)V.BO0aOU~2ED*X Bd9a,9dv7'g{e%W.CeV|D1N[v_@CUtkMK	D|100p<).Ff,IU`Mve/`({6)&^6mZJAaRFJ@Y;QtgL;{DRKs4;VBzxp4H_0Tc7b X3nHd,LUs5.	>_(U>Kmy(!PR'mPT	;3H_3SQ%.{Y+Yw_k7u#pSn>-h*JX;P;Kd%J0n5+$/&?R1eXvu'ff&]*qElV=`y`:yyEC:,^NHx.jga)eKNCV'cWL1V#'x]g[/mO;j-*JPgR1MmY_#'V)Y2wg3+Zfi_1%(#HEN;]iHl;Ybey,Zf;]:V>Zi3f;8-vaT!MD] |Z/NU|H-Y5jBYSP9B(fjJsBCcc5h,r0.u<xF],yYV8.E0G-7Tq!t~2O`d'O4RO+5A[TtXl<#D3@.e*~sv=tOMMt#</}SI)jN+B34Z1ac'Z&0W%[^3wYW}oPEy%Oe1EP1MC]&(V)2C/e=^b01ep)O'_Uve?5.ey*,L6ObvM|(bq+h2CY{|<7>SvDgNZeNd&T+k*)74@>S7K1_s #^+T} }b FAZie$p+3d0yF'-CWcx*_f>q#IJi#X?Xo*E=1l{GovS{mELh;y;-jO?EVNc@]:7ha3kC=83._+MVB{t6j=4*|Fx3X50#;g;,q*e;.cC31;IKMO?9<u@&UrvS?X'a5B!3{g-u5ATblE,_4mV8<@s$J*{[v/$=K=D9?|LqPE)j5-_4	aQD-DZKO5H%MH-~M8[^n-&(rQ2tX(~:SVuu:V)XW.][KX= cYSp',VAnX.&U?XSPSh|]<V)=L	J5P=cLitNIbum[Ji$fl'2qGB6N_s7jqoad#@2AGPL)*O='6k2:M.'9^VOLTY0'~Dw;M|z8?f>j$<,jClkf^0m'i:nT/D#AoF-OK	4LS%i~z$n9V-IY1D2<p+DL.e`KQiiM(+<G~A7^q$8Y)N^O9Cd:X]k`d98wk{]X/5_.voez7+?o&s'Hb':2:svvx?'5`9nA7KS3Gsu$%4T -5:A:FpdF)F0j>,>Xyqg#	2#'4U>;TBg<9Es`C8V1=2<,	/Y~W>y;'ids3%)'[M]#oMDmG2ta1>zK0m@=cGTNce*	>v+N_#8(RmcN$]hmiHLprCz`8Aq2X6ibeW1~B'dr^:.:W$ G}Uz))6	I'b%RM)-F+s%MymN]Ab~AGLf*:02_HSsNjU~xM)[f?[g@pV'Qr1n=hEcL5:)-- $t&=jN^!T#;3iTYikUQ42;cYmkh9U`)E+Vj-6S<*t;U2RLR8/y85[x)vIjUg7$ZY,7etqy:KNcc:F6*%{akwa3[2Jy&L?wF^C)f.	N>>}M@@rUG5&2ZQG2-Pu~U/*<_?e77!#0t$gQ_(G|16n;^,_8QG9ZbC&Gc36	f:{?[:@J4ww_SvQ8K3+BMQ_%E!4B{Bohty47QZ2b+^W3v_{J `nEbgIOOu^0M[sSi^T[rD?UCx3BeDVg|+JT*8Rs;DeWZymkoJ`4ijdD`/D|_``@$J;q1j@/6F9NJZWOg++)p8J'U3Vb|Z2:E]'P5!Kv,0?aZ#	^J;qEFhuEb~k70sjWr$L@3WlY&1A{}hL|h[e&`A^jR{/e1#c I0jL{2T^avU-I/x9R`jZ#7j3w6DhVy|7nfs.}9M+FrBx63=WAje(EVi)zmC^{U^*^.X+$H{Lmk=7ZQ/D6VLgcUDo;2+IAQKK3+4O)J[*HMaqL8^o&6{ OaKOB(D4/,,??ScOiDP9CN0n/[YK2x G,H~IOrT:88vNY^-7},l;5c^aK)S>% 1z9+>i1dXh@pvF'0cZO<<oS7Cr=x9!P@XNnDH[XUJX	6)#&z*.*	Cpk_0PZ@;)q?emY)1,]A{f#URC^+B3/Qe,n/wp,BXhRP]b+7C,n)PI-XZ|<BA^b9m`&_5]-r(Oh<`eMYXMnM,zI/}*20^ZSi-eCWVU'L.LuPLx]S!*`I3z#TT8>z	~0hCUUEy~NrN;EV[&C|uswX	wvFmk*<KpM-oCW*-_X(qOe+jv6e!/:RPUcm|P] i3:2|^07^[|]9)h2L7ZHl$!PL+fV.`X-p{6gc:1,)Dv4{nce</^3u4Q:)%DSpuz]Z-pGLG;%Gn~U86W%z={1kbaqv`*Q&q wDI_A^U)6rN9O*dSi'GDL)5M:;A*(E2[>Ja^17DD	)0PX:~dH1ZpBOt:.7#:mbHpeLO 	7y;xD?k=(&%	&'?i/uQc:?_,CD@TD#7pP;8:o6'XZ;]< ]rW!^$`?.8D!qUSd+H_O+XPm<}q{>*[TQ@yzZaY#$e<	l(>`Iw(d&ZeHGJ-?UFF*A,	7P<^@u.{ac;19Qen~ eU-	PQLMb*QS<0Ql>d#:E~</O&z]@I/F<ER>B@s/p0{UlG'ysY#!L@{]/ZIhRE'9=:7<UKLq~SPu;*2LdM1;jkgCz7vC'Q8|4g@WDzQY<diWD[YYY>4@v('^=	h]Vj*@TN2v:X-e[JO[YplSin);.`Fw'+8+YISH%0Yn$2CbJ/%sOGoXN,K4~BhK/>VE2.;7E!wbcMM,]jO9PqZ^JOvE	,G^812R~(pl`Fd?K+qbX>Bgn:Nf	K2!E|vUvH	6bap2,O^-WrDe;U$ KA{2+FH^{[MXi,`1YXiVedp2jF?'&'z.)8{=}K(lAL*yDd81!YGv)aPJzD~3u772ASi{)_C?MugJ4zN0E~Lj.TpPH#FKVC3F%Tq>@T^2 GTb%+*S#O>3mb).;@J(5tZ)q5KX`ISh8rJ/Hcx5	_-8Smqh04z1t,3Nv_>Vc~#?6 +DC{o.v%W}[V32vXB*lQEe@T*t@@ZL-BE[NVYP= C'=Lu>-n>Gd{MHrh}H0T;E3)hPNYXx3nnO;Hs~;QK7@h[C(u2rp7HG).wftGw&#J;ED0s[YuC)Wm~}Fz+f~L}-6BOgqAa9C+pk4~)89[;{lj[ag/WuS~pTQREhr)ia)g	P!m$BTzY*	zGLVvi:)ZRgHnJWV60-.1^GR}G%p$m~<7elEH~z.Kyk3oR>7fb8d-/Oc]-E91;p+Ls;oYmL()MQa'%j%e=iL]BU Lru7veM^Bj]Q5)pWCsVwF[+trk%8oN29H&PkHwVZ/[-tN&hJ#E%zTUZzP|Pcp[x8a=EGr;b81Xp0H0tV2+^KioBcJvZ17.}%]=QcU*&Ebocrmcl=qNKV Q0Z#szo>[t@,rhS(&gr[.GV$S pYWDP@S},G@8`d9AZ(H	6<UR$2O7pfzh5NSr^80ecPx^(rIWMH)0Ml3]YT4N I]w^rKoZ(gpD{TT:<OZ1u25l,_k^;:q7#qGh,~+Q(-Jj!%c']wZS6~?@P|G!R7>&=s6XPc_Gv9c%<c4	~leKH5KmgGA!7c#b ]pLX/W]:a5Vu@#L<.fbeJ|O$>tf	rG*d?:q	M5_t6NQvgSg7RhI_!46Lt9L8QWLMN.M%uWeGU,(b]PIS:O5nBKR]7'^yKjX?Z^&Ja*H'g!|?bCPCg%PKyT:2uZnTBn^5XTF]OA?A^!D'oQJO#hXm*aAwmX@lagS*f1;uN4DaeAL>d]4rQXH.c:6Hq&iSY/Pz1&a&-DA@T)%U{AVQ#w%?.WtJ;wX;7mJNLq)ylPnekkq}cSWYUE%CMVAu(IPU(W)H&U+WP#S$=K:& Sl&,^yF@H$NKn,bL-q9?z1pJlQaeEJzP@b/F'y5![1gp~ToqR_!TbU_6~U=c;1iJx4_8>8a[p+uEI<;hn&ZE}z[0h#FS:63Ub]a-OY0S3woY:ZGHe@+%Gc6@gk6w6 _lk<>oD&Da-iQb>cH?8)SExi[LZp.j0xreoZ7	;e0,mMK;aUF`1~:GuqZ syQ3%sPmsFf;P0EO3_pZ=)@-v(I519}!/ m#W(T/w+}Q3{hKg1w;%3$teQd[#CG&3p=R 4c4`8o@{ Vm|8Zln`0CS#?.	$o&Oce'7D:uFhCfr>+i8>IaQOBuz<yYZ,Ur*`|^Fu}j.p~Sfbk+RG+=;{O?d!ZZ95'W~,@L25;vJXSzmi#(d*],RUIy'30CamvGiI^353q43^NM=XF2d)esh%W>KLHu;z1.l>{-ni<*FZdj&G@T#xGaYNT:?++vX!%X<Nb)>}cl,nBA4#9x;[0C#U_oL'&PM_F;=eXS|WJ&>JS9=c)[a%r^d2YJm:%*[_dCj+iJQ~Be|PT8CjQ'Z)=U`uUzmvM1artz&.1k#(y55-IAdGI#MbD	u(&5 F{H!2k:YRR#z/GUa--va`.M{N8szVGg>ke[ MO~)UW;pj0T)+*aWpdI/	`woGBTu?En&|l87,BC53G3@aa!S)^N?~ecYl=x%x*d%.WfJ@,|Rq3l@*J&G'G@>3vGzoV'b?fk_A)j-N4e-ma-3uC8&As^-msR[I9hwDWrVJ@hg!4?g ~$3Z9jFmv.{O5$#N*Ur0hIX7F)@1cZs]#r=Wf!_.kD}P,/jd[Mo{Rgw32-hg$n;UHoFT13==FQ'IQKRJF)s6B+<YLA`@-@K||k`#U&k7t0Gy~Q_;&oThY8y95+#=)QpapSs>:p)@jj87>XkY'pr>W)d`R^U0l&)5O'29b@a]<P[,._/ T:E}^g}& 	H&G8e3*S&-Y8Tl	f(t*Odj4K$+.gq#pQn(R1U>l<I%KzgehB&U7w_;.29>wGbM'RUT9/s,N-ET:)CxxK ?%dwtBhK05o@Mvq?,MxTFMP!25s4q=mYhtRYQyy #hfw#+[uJb6oVLG^*anCl?}nnhXiL.jMQ}8",58749),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,15918,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20478,1,0,108,1,5132,0,1,0,110,5162,9761,0,1,0,204,9972,18368,0,1,0,32,18405,18941,0,1,0,69,19039,20478,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={46960,1,0,108,1,2876,0,1,0,95,2877,12325,0,1,0,262,12517,34003,0,1,0,45,34061,35785,0,1,0,72,35870,36160,0,1,0,83,36256,44928,0,1,0,240,45181,46427,0,1,0,341,46781,46960,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71035,1,0,108,1,25817,0,1,0,591,26372,44385,0,1,0,48,44446,56778,0,1,0,64,56855,62769,0,1,0,96,62878,71035,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={95167,1,0,108,1,89139,0,1,0,64,89216,95167,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",2309},{"Fort",31970},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",534},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",1257},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",918},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",149186}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R161"versionTag.Parent=hud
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
guard("fort162",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V,C=Vector3.new,CFrame.new local Fo=module("Fort")local K,S=G.fort,H.fort ok(K~=nil and S~=nil,"nothing there")if not K or not S then report("FORT162 FAIL nothing there")return end
local at=Fo.AT local pad=V(X-4057.6,0,4366)local lifts=H.copter.lifts and H.copter.lifts.terminal ok(lifts~=nil,"no pier")
local fence,near=0,1e9 for _,q in ipairs(Fo.PIECES)do local p=q.cf.Position local l=V(p.X-at.x,0,p.Z-at.z)if q.kind~="buoy"and q.kind~="fence"and q.kind~="gate"then local d=(V(p.X,0,p.Z)-V(-4057.6,0,4366)).Magnitude near=math.min(near,d)ok(d>40,q.kind.." on the pad "..d)ok(not(math.abs(l.X)<50 and math.abs(l.Z)<27),q.kind.." in the house")ok(not(l.X>-6 and l.X<10 and l.Z>20 and l.Z<70),q.kind.." in the way")end if q.kind=="fence"then fence+=1 end end
report("FORT162 pieces",#Fo.PIECES,"fields",fence,"nearest to the pad",math.floor(near))ok(fence==Fo.FIELDS,"the fence is open "..fence.." of "..Fo.FIELDS)
local now,told,notes=100,{},{}local people={}local function man(name,uid,o)local p={Name=name,DisplayName=name,UserId=uid,Parent=true,a={OnFoot=true},own=o.own,friend=o.friend,life={},cash=o.cash or 0,hp={Health=100}}p.root={Position=o.at or V(0,3,0),CFrame=C(0,0,0)}p.GetAttribute=function(s,k)return s.a[k]end p.SetAttribute=function(s,k,v_)s.a[k]=v_ end people[#people+1]=p return p end
local lord=man("NICK",1,{own=true,cash=5e6,at=V(X-4060,4,4330)})local mate=man("PAL",2,{friend=true})local thief=man("STRANGER",3,{})local fly={}local downs,hurt,alarms=0,0,0
local cop={fly=fly,wound=function(q,d,by)ok(by==nil,"who shot")local f=fly[q]f.hp=(f.hp or 850)-d if f.hp<=0 then f.falling=now downs+=1 return 3 end return 1 end}local unit={pos=V(X-4000,120,4300),hp=1100}local police={air=unit}local felled=0 local yard=Instance.new("Folder")local tstore=Instance.new("Folder")
local T=Fo.server({R=R,store=tstore,still=true,now=function()return now end,players=function()return people end,rootOf=function(p)return p.root,p.hp end,owns=function(p)return p.own==true end,life=function(p)return p.life end,touch=function(p)p.saved=true end,cash=function(p)return p.cash end,spend=function(p,n)if p.cash<n then return false end p.cash-=n return true end,
friend=function(a,b)return b.friend==true end,guest=function()return false end,copter=function()return cop end,pier=function()return C(X-3535,4,960)end,Force={debug=function(p)return p==lord and police or nil end,fell=function()felled+=1 unit.dead=now end},stars=function(p)return p.w or 0 end,
Guards={group=function(o)o.men={}return o end,remove=function()end,alarm=function()alarms+=1 end},cops=function()return yard end,hurt=function(p,h,d)hurt+=d h.Health-=d end,note=function(p,s)notes[#notes+1]=p.Name..": "..s end,tell=function(p,what,...)told[p.Name.."."..what]=(told[p.Name.."."..what]or 0)+1 end})
local function run(sec)for i=1,sec*4 do now+=.25 T.tick()end end run(3)ok(T.lv and T.lv.aa==1 and T.lv.gun==0,"no battery with the house")ok(mate.a.FortOK==true and thief.a.FortOK==false and lord.a.FortOK==true,"who may")
local function machine(p,x,y,z)fly[p]={m={id="t"},x=x,y=y,z=z}p.a.Flying="t"p.a.OnFoot=false end
machine(mate,X-4060,80,4200)machine(thief,X-4060,200,2900)run(4)ok(not told["STRANGER.warn"],"warned from afar")ok(downs==0,"shot from afar")fly[thief].z=3400 run(2)ok(told["STRANGER.warn"]==1,"no warning")ok(downs==0,"no time to turn")fly[thief].z=2900 run(2)ok(told["STRANGER.clear"]==1 and downs==0,"no peace after he turned")
fly[thief].z=3700 local t0=now while downs==0 and now-t0<15 do run(.25)end report("FORT162 the stranger is down after",now-t0,"s, notes",#notes)ok(downs==1 and now-t0>1.5 and now-t0<8,"not shot down "..(now-t0))ok(not fly[mate].falling,"a friend was shot")ok((told["STRANGER.launch"]or 0)>=1,"no rocket seen")fly[thief]=nil thief.a.Flying=nil
machine(thief,X-4060,200,3700)run(2)fly[thief].z=2500 run(6)ok(downs==1,"hit a mile away")fly[thief]=nil
thief.a={OnFoot=true,FortOK=false}thief.root.Position=V(X-4160,3,4240)run(4)ok(told["STRANGER.trespass"]==1,"nobody shouts")ok(hurt==0,"guns that are not there")run(12)ok((thief.root.CFrame.Position-V(X-3535,4,960)).Magnitude<1 and told["STRANGER.out"]==1,"not taken away")thief.root.Position=V(0,3,0)
local cash=lord.cash ok(T.act(lord,"buy","gun")and lord.cash==cash-280000 and T.lv.gun==1 and lord.saved,"gun")ok(not T.act(thief,"buy","gun"),"a stranger buys")ok(not T.act(lord,"buy","nuke")and not T.act(lord,"buy",nil)and not T.act(lord,"let",9)and not T.act(lord,"let",0/0),"lies")for _,s in ipairs(Fo.SLOTS)do for i=1,3 do T.act(lord,"buy",s.id)end ok(T.lv[s.id]==s.max,s.id.." "..tostring(T.lv[s.id]))end local spent=0 for _,s in ipairs(Fo.SLOTS)do for i=(s.free or 0)+1,s.max do spent+=s.price[i]end end ok(cash-lord.cash==spent,"paid "..(cash-lord.cash).." of "..spent)report("FORT162 everything costs",spent)
thief.root.Position=V(X-4000,3,4378)thief.hp.Health=100 local w0=now local h0=hurt while told["STRANGER.out"]==1 and now-w0<20 do run(.25)end report("FORT162 ashore with everything: hurt",hurt-h0,"taken after",now-w0,"alarms",alarms)ok(hurt-h0>20,"the guns are silent")ok(alarms>3,"the garrison sleeps")thief.root.Position=V(0,3,0)thief.hp.Health=100
lord.w=4 local a0=now while felled==0 and now-a0<40 do run(.25)end report("FORT162 the police helicopter falls after",now-a0)ok(felled==1 and now-a0>12 and now-a0<24,"police helicopter "..(now-a0))lord.w=0
T.act(lord,"let",1)ok(mate.a.FortOK==false,"a friend may although only I")T.act(lord,"let",2)T.act(lord,"on",false)ok(T.lv==nil and thief.a.FortOK==true and Fo.read(workspace:GetAttribute("NYDFort"))~=nil,"it cannot be switched off")T.act(lord,"on",true)ok(T.lv~=nil,"nor on")lord.own=false T.count()ok(T.lv==nil and workspace:GetAttribute("NYDFort")==nil,"stays without a master")T.solids:Destroy()
local pr=H.profile[me]local had=pr.owned.isle local cash0=pr.cash pr.owned.isle=true pr.life=pr.life or{}pr.life.fort={aa=2,gun=2,men=2,wall=1,radar=1,let=2}S.key=nil S.count()report("FORT162 on the server",workspace:GetAttribute("NYDFort"),"solids",#S.solids:GetChildren(),"garrison",S.group and#S.group.posts)ok(S.lv and S.lv.gun==2,"levels")ok(#S.solids:GetChildren()>150,"no solids")ok(S.group and#S.group.posts==8,"garrison")
G.quality=2 player:SetAttribute("InApartment",false)local isle=V(X-4040,4.2,4338)onFoot(isle)local t1=os.clock()local function built()local n=0 for _ in pairs(K.built)do n+=1 end return n end while built()<#Fo.PIECES and os.clock()-t1<70 do onFoot(isle)for i=1,30 do K.step(isle,1/60)end live_(.2)end
report("FORT162 built",built(),"of",#Fo.PIECES,"in",string.format("%.1f",os.clock()-t1),"parts",#K.top:GetDescendants(),"errors",K.errors,tostring(K.last))ok(built()==#Fo.PIECES,"not all built "..built())ok(K.errors==0,"errors "..tostring(K.last))
local far=0 for i,b in pairs(K.built)do local cf,size=b.m:GetBoundingBox()if b.q.kind=="tower"then ok(size.Y>24 and size.Y<32,"tower "..size.Y)elseif b.q.kind=="fence"then ok(size.X>11 and size.X<15 or size.Z>11 and size.Z<15,"fence "..tostring(size))end end
local a=K.aas[1]K.launch(1,V(X-3500,160,3900),1.6)local seen=0 for i=1,140 do K.step(isle,1/60)task.wait()if#K.flights>0 then seen+=1 end end report("FORT162 rocket seen for frames",seen,"battery turned",string.format("%.2f %.2f",a.yaw,a.pitch))ok(seen>10 and#K.flights==0,"rocket "..seen)K.on.fire(1,V(X-3990,3,4400))for i=1,20 do K.step(isle,1/60)end
K.on.warn("НИК")me:SetAttribute("Flying","sparrow")player:SetAttribute("Flying","sparrow")for i=1,12 do K.step(isle,1/60)task.wait()end local gui=player.PlayerGui:FindFirstChild("NYDFortHud")ok(gui and gui.Enabled,"no warning on the screen")shot("fort_warn")K.on.launch(1,player.UserId,1)for i=1,12 do K.step(isle,1/60)task.wait()end ok(gui and gui:FindFirstChild("Big",true)and gui:FindFirstChild("Big",true).Text=="РАКЕТА!","no word of the rocket")K.on.clear()player:SetAttribute("Flying",nil)me:SetAttribute("Flying",nil)live_(1.6)for i=1,8 do K.step(isle,1/60)task.wait()end ok(gui and not gui.Enabled,"the warning stays")
pr.life.fort={aa=1,gun=1,men=0,wall=1,radar=0,let=2}S.count()for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])K.on.panel(S.state(me))live_(.2)local pg=player.PlayerGui:FindFirstChild("NYDFortPanel")local panel=pg and pg:FindFirstChild("Panel",true)ok(panel~=nil,"no board")if panel then local p0,z0=panel.AbsolutePosition,panel.AbsoluteSize ok(p0.X>=-1 and p0.Y>=-1 and p0.X+z0.X<=q[2]+1 and p0.Y+z0.Y<=q[3]+1,q[1].." outside "..tostring(p0).." "..tostring(z0))
for _,o in ipairs(panel:GetDescendants())do if o:IsA("TextLabel")or o:IsA("TextButton")then local a_,b_=o.AbsolutePosition,o.AbsoluteSize if a_.X+b_.X>p0.X+z0.X+2 or a_.Y+b_.Y>p0.Y+z0.Y+2 then ok(false,q[1].." sticks out: "..o.Text)end if o.TextBounds.X>b_.X+3 and not o.TextWrapped then ok(false,q[1].." too long: "..o.Text)end if o.TextWrapped and o.TextBounds.Y>b_.Y+3 then ok(false,q[1].." too high: "..o.Text)end end end shot(q[1].."_fort")end K.close()live_(.1)ok(not street.menu,"controls stay locked")end
if had then pr.owned.isle=had else pr.owned.isle=nil end pr.life.fort=nil S.key=nil S.count()ok(workspace:GetAttribute("NYDFort")==nil,"stays")for i=1,60 do K.step(isle,1/60)end ok(built()==0,"pieces stay "..built())ok(S.errors==0,"server: "..tostring(S.last))
player:SetAttribute("OnFoot",false)frames(3)report(#bad==0 and "FORT162 PASS"or "FORT162 FAIL "..table.concat(bad," | "):sub(1,1800))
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
-- 1798728446
