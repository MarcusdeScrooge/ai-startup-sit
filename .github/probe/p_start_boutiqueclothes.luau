local PART={start=true,boutiqueclothes=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("[(zGM!NZ5AL$Fu!X&q4~Dv>DH]2Ynl#81wkX$814}0bg%1E7 ?1huYafDK.(Q<a=|C(gKdsVX!<P4A;}+y(PHE!$u]F+MIN(5B'#(K'|XaUnQ5~aKV5mMc$d_:Z8X8VZ$B8LCF S?^v<u4A.,&S)+K`U7ImD{N5oB*2SPHkvi	+4fDl]XrEHBm|[O55Vu%h*J2Pu#vT~|xSYc11abuHE-L <=zjjHgnY7Ec@)=3ddP&X9 S$lL}HQ%)qT0,31:`*R7&VeS<D8-Y7y$S1'bdS :WRXN)3LH@AV!IW.3=$=y:@e+92Hk_XjqW/1qQZ_<1;9WOxP//Imsq@A)'c~Y-<*A#.oan-OLk+0[6bF0+tC|f=T@)S0an	{Oj(`/{#k/`Ef-hS/{z_fBi=QT-^@Q#FJi&>I7]GAr0J	1< 0v^$+ e{XKtw/y^BB[_7kyZ7 Q?zD+rQE>-L36Z2f'	!ZUo]E/	*-(;ldQLrZ{$=8: Xe9Br	SQ8k`BJM{!#%JgLXz-Xcf$$^C<_PmoTWpm'~5;U<[Y'P] 0+-2em@a_{!)OZM{W?OEdnW<y2Sh(P&{N^I:+`De_>iX~_qy<'GA4vAN?,?r.KRs]p?EX) N2	NjoMSJ.I6i(3=$=d+E.|6AzZc_kC NX4^4AN0?om(4$%J-V7)ZLT9x}m4J!Ks5`cD3 pqTd)]^v52GVSEeF;EKD)HWZilM+VD-|f7mrQC'>By~*f!5ev5i$R';@; Dm 8j#XQ%mlHBtKqW[E|8}*14^2jh>	d~Rgbeps4^j{tH7F?TQo`jRK62E(-P QDPWw9M &2qzKo(G%7zL%e[unL'|l8cEN3RDL]b<#q!	bT@5(v~L@k=3z#P>Z	];ruo	7bDx%I:mpKtS=lnTW+1/3ph@UJf!|`6uUa6_ey/9oSOAM+pS821yP-=ZU`]_iT,Ac<'$T92x28GR4XJktj?/e>cGya~4Ew`(,A&/nnM9hTR@S_dD/NOXJ:=K`KdD3B_(o06XYvXSE7]]{BNT)Qr+@1fDExX]Dom%`g$ghzqtd|XV5-Gt9~8j`M:s,W+zXhQrP],/(d`,KwD]1ok_'R#M}>.&a9LfePqJ$]B6DY&ma[rflCW834(sT>tbBb&t[@48GpSC!amK}LN(b<*MZLe?m? o)e;Be'qZ^bimD&z7/Y S`=Vio&*@^zwTt)8B;0!'M59+2O,JY@;Y'loL!XvgA5D'U#%qXECf+CTCh^p6pBys6~',%?J9yta;8CkYT/C`.].xGYH.P>t;)jAje<pK_7C`{5e:.A@47d7!{@MnT/A%0PNG'JEKN4G2]4YHag.0@BNlh5n_lgzV<xu3F_#=Q1~rb+l[*.WG=b+>G$aRox[I>dJnpGz,xxGTx ,`U!*Z T37^;tzsD8xn14xLK(2'If,8E6U<`Ja-i*d1Ex7^-t]$fO9	6203Y-~we@I/$cju7>DC^hiX,QB|n=9GX'FFx*;1kW|<HNh=Q;Vf:|FRI;	y3$RPH_;+ _SBlzH9'YJG[!aDFxMUai~CmLiCLch[v2,gmxPcS(5,Ir&=$j`!X-M[`8ybM0-<X+PXbdsFy?B)>Q1SC^@p|YNV_$S=6f/0&`^|+0Yi,Nvc<QcO$E#yd>v:0SIBLV)Ny+CXpLi	D_~_6x$F|I	7':W?D+0G/asL$X)#6o[fs@v[A5cO}@RS'T?YF*fMN	KTEL[dS%sjB @ HMS}deQ[*+*R:#5Xg|mab`PdAb=}7VLa)vj`.>O!*2>&N>[4oM7uV|.|A}[mi`1Em,+vZr H=%	i:58UVZ_FT}0a%V4oS`[FY5*lGtBKE>;b}b#G*NyA%e?T`IbCy1y?Z~?H [wvc!;SeVvjMc_eQ*,!q=]u/M/a%8K_J_1L!s+m3JUq0$)`$9!cYqH0[R06%AR_kFV!4<D;dIej)E3!XkT.,EUn(jNRhmn]E^>g ?VH-sV'_I*j%C7%(cP;_Yd[A[0[;S*pGz9GPz/pr>#(&HU<,^)Tmb *G~n$T:EJ(.H[bi!rE{N9ty;obr=Z>H=E80Hnza9=b;0J@6H<;d1Hw(sd,%S!m#A-V0lGDjXarg	@/?'(e@1-/VY1b2,.{+8P8=F,l)7O*}442E=3wxf__]aFu @SlQ1aM -Te2_Va0FL}Y70G|6k-N,--gHPCVK@`n9(*d:@TbGLZqA?v<	Ljxpk.#vzW*{Q`=ROf4;#/}z!(:P^T'6{*8&9sWr2Z]|>`OBhch!b:R09y/#]$?aC^I1kUrARR!8568~`1VN($>=u.,#PtrA8K`]$Tbn6	+@hEnWX3+<$< @2Yp8?j<*,Ry.ZY{V4,|B<#Zms(HU0mq$&:&8)W:`X,mRdQOoD&yT@K2E:/36VtdQQ4C$6whdhIqV$]mEFD;]#Z((iD;|TUMmT<&9~0t/4`#t/U>irX%M_e<O7/P1K^5Hf*h$+EbRq+176~u~48GJ*W:]IsVA2pV*&oqPN9{E=Mb[4>UR^'Qs^21Ks*C<+-nb9(x<15ijgxexa4x $s`$lvF+G+WC+/NgEWh<7^?pZ6-kK9}1vj$Sg8&X IYI{i}0[qH_4]8G<qP8PJg@bK0jY?>c-.1(]Gt?R|@WKVN)46%ZnyF&7Tr/:`cUh2U,_v]ViW,%}4/XzOD<Bi4(;3,	+n]VMM|pZI#Jg3p[+uU`A?lplLR sb1v?ea]#heEC51K1[y[	(&y!-j}vG339g*`(uu5{Amh(W|#B[C4.{GQ z^I5IGpj(TBnb5]%624B.Kbv's#.+4[v#_TC8>jJff4hi=Wbx_:ot''v[dXgaKi)otm'Fh!3q`EoFQ=z|GV;L0G_0S4^':^MP 98C*0;nU#` uq-	wi]lO9pk0k7_[t?*GE}k5%SJVM8mG?L9X'w(~{E*w>(Hj=&MT!8dN1V;-K]'N)ZSh(KH*~c1qh_	eRC:M/cM@%~B*tY$KnIy@91^d%cVE)o?YN:skwh1T	sC82]mL[iS@PWX,D0eUyg Qe-3ybj(!&SIU&-n2h6^V%a/N:b=Ym4 zX#^5Fi5hiSTxqVw)Z<})W.`4nFvGP3@(O[eo-0H_[,Jj4O7:<;CBQmKs@A@d%Y2PM,7hx9%akF`,VOH.RK8<67u);r>Sq_?o5iA48?6x:bq~])>	B:xAUT`Vu%<oqx$zsa37sx2I%b9)]GN|voOQ!|s`V9Z><pDm4m6uF4z:-5)f0=Q{+_L}DMsf:XWKT;wshl1b5LRgYNWckP>3F)?p:C:,8zF](!2^Z`=*2:.:X6U{7Pyj8%XT!dIIW{@COIrW5*LCXUM-]J.NaQAjFQ.GYv pl9'6T?cstP=/&I^H6vJG8@ig)X6Y0hA:+th5iGg2nYTd^;@e{FhLA`^EHs(X*>QPGi'ycY@NN%.u738D!(?E`9b'%gzQ!?i/l~Pm'CU)UF$6YlJxJC7W^+^4idl0x'6p 4U}qN/6rF1O>/ghM%<MxZSIhVx{%C&8o3i(+6Z0:-wm}ZoAz_}(aq$#,//| &U[2Y=^Y25vHbOD8|-fN]}32~!oq5A(@ueY;V	k3M1,Bim0,UW6GC=@Or t8q!IMDPbzjBJuIET*Rrqxgo;9::,Dauu{&!1u+OLoWUncP3w]<M88,:h0CF=T9Z,Hjs}0#&k0xO,q,rtxI+>b}(bhoAKT 8|@;4{{vr$69:eXY# q! JK-pDzOFYuJD5NH8#Ku@Jv-~z#y}.*t<y9}JenJVK_OrlDy_8_V=>CGSK&6` %YjI1 {H4ALcH-4[[36N(*Uq{/:EAamM	 +hKMK-XfrXO,%d$+xd~l;<ci	UQzA%=ZMkdRFfUE=7jN4C@;;XyVU'zVI7n dT~ f&8Y*wB:CPU$VL]]rZda-WU33SnA^+#4jDXjvo	/Qo_T[IYzX=cu{d3t8A9+{/80-ep#sW.X% I7%cX_8cU*D{qJV>bS:;.&B?lSA7NLy!{(R3=)(`N[zN_4gdE,?~)K36%	Eh9`-Yw=rxD@eW,5%&a0t4G8^84hh	'S-&W.?}MlQIg)*`*g(95_*F(jL$`%,5Hr7	o'eMh4k/t$)N`1T =MR,s2%q'5{l ^LsxaFzVoRF;rc/.;>/}YLYR%oFsCTQ>;e8P'VZm_Kj'2pMi`L70-bs]}l~2?TZgzfCyOoUs`Zk~O)72~374S>PwI;p;}5>A#:b6q/a;Y1	zljKrh[*~_lFmk#zUKq9b!eh&H(Plhk	[o2D+y3qVd.< @A$uu]T~YJdG^sJ)IPz+%c]eF)bl$D&j.YPs5uL>acH1vp$.+dWeD/*.F'N)%Xf!#CcTUlK>1hy4O)4_ROj;3_)r	1}3N]W8)~ITcZa_r27hQxII%LN8dz$8wD*VF6=1HX%R'8TX5x<V5|yuOG1Io^bb>89KTe*&e{7V&5jT.6!u~M9jA) SuPXPt_WMP3~/XxP-}+o7cdZol`=>~p?lXWuN8Xf>1dfV;Y[0$nR2x&8i(hF)zr{.X/&cT-*!.'-L>,@%[VeD_bd=w>'/gx8	-[DA$/*$~=tfP;uM	pLG6>Yo'=f^jrt{I%z.,3^H&lV]3Dl]!WFC4rkku}>4r3UCb uo910uCaR%~Zm+6y_6/AS%9)j}/1W>iVfa~NxUpXlx*Z^6+:Akoy9 @Cy	P[e' aN;V,Ie+kRCzrwvF!Xf]-F!F!@&F&M2PdH*w]M_vv5?fZs^wuH;T[C%@88ImCyl#9siPi'hfUd@,4TUf,.!#@LR{erD/&LaD	Np!USh)1+gr*%^+Tj@1u%>Yd(x,ZXXV*XCVZHfVn4?(s>4BA4l39DCgTQ$u>u	Y~0fbCQ|h/1;&#dYOLRNLkr3VYeR'S=1&#!2l(baw.Q7ns@j	<~lt	Gv=F P#q4i7D^5:&:VE?G`K%uWB:|bBblAw3@a:Zb _NAGw'[g4qW(0kYB2c.ULJ,tq<c0ZA2]uG9FPZ3Nm/D@:xKOh,AzQUz qC([,W!N?glAaoOczegM _LfDCNdJQpB,(eZMH}B}+	:hl7LU0!8qK^$it_5,Uxb4,ee'?C^(iZ 4%[vGH::	ZF9@Ox[I@VJ%gmC49PK*pN*Q8z?;5R3dyt_6~[IpgCVaI.	RpY^=$~z}$SCZYMatEal7KA#duT2Psa2z)`rd[2+653M/,&{|&UwK+C>N-@L+:7aZ^Bo$Ba3A=-fJ*-%)&0`_r5:'fE`SLqD<-7A2bExh3(@o2~2/`19bp!BJ_PlwP'ke2.*=#S^H5zqg#Y:{xdE-jzS6OHGs!C#d.x&]@RcIdmOqL!.V!g(W(dIY=F[ot?>cSsXY!y;:9	%0Yd'$,P{)m0JSwBGigA:rp&'8%g,W0*|d>f!!ap13KypdF-k08[k1p3+{QU<KC'{?L6pj	.*	cm`]=]FwRN324v!6 3&/Fxh*?Wto.Zlh7@Fg rE{.B.r~Vuk<,{(VNc;),y&F3%  >oU*x)pcgW*Q^JexaEnq65Mj8OG*?IUD=WA-2od]taKQ)D4pQhAG#9>ZaGgMQO2g*=NzRW	F	Dqf|R0^u?A])0[cF#3Q)`sEBCP_#(GvY#K~,&1eH'	ut>,88bM.q$4E$nPm~^>:Vl@)@a7t`>|;fB!xl#l=@/=wW5VNI(8i-T`6/AAW--	DNx,Y=v9Xnzn38eDFv1h/f27T5.5t2f7C&[mr 6	7L.|^~6hrKI>wZSce 7L(USA-8G6,I=o~;^oov;s0P1,;u&/Bkuf!Lp-~aeV>v$sp=LFQ=n6~n}GA0MV9(zqe{?56_zW{i	uGC+t`t^uI!:b@|pZPF0@HM8dd@J-#+YH-&6D$C%LU6!rxp&;xk30,m{F0Dvr8G'A(KL.];$	c	Q^'-*R,F=lvzB,vkY~OunQ6Y$d=aws	Dqo<S8M?B`(WU4RFzN4(Br*J`#$&Y6olR%KkM,BGc5<JH/SW]+VD	-a=/~LPU^IRJB@h,.yP$_2_lBACe`Vw )cuV1f<W6F,^V*:Yh%>1%10}HTs[J(.-hXQDj_(O'dV .%fHKe- @#-Oq1[w hd0r`_AVO-|V8T{#nTu!!zg-IA0$5dYAK6lsyQYM(MP1eaU,CG'OG2bA@3/j;{R&?g1fumE C?iObT,JU;(?fOE{*N&*e+VE$a1%tmDAvI>7k8]F=)gb2J|fvt?)*aMB/>(yg'i+#14^+OCXl!L8qp`G9J75}v0QyFN8@3Sp{Gc5T-t`!)=FRHsmk K83d@NN{Qc,$!]ln`v@>	`P1*[F03r:Z,@S	)T2/d4?H'Q'0B/';?7)wk:D2jc9KPq7E ?%	 J4YyLR[Fb.)Q*w0A8(XbXZleGi.Nwl/N}9 ZY_J_{zpx>LjcZpB*t L_*kw-<9%C988^35#9*qNj7ToK[^yAl4GF!-NT`3 R7zN[qXVrr:(h4bJ ~`aK{O~QO7?6T{c-ExD(+lQfCWe^MzGoFOC]&KMSb;(#=>A%/1:&AS6l0;[PZek+JvPJ2uZ]S}!{hF44lq?Z-?CJ9Zr`8#=:t-GQ<j@L9tEUNu#ad]<*JwNJ[zw;$9It@y?yq'>be<]Z>,c9Pa1Qtd^@-?-F55[9ai&t/$m8d`cLQc-+=R_IS>NbY-:UQ&Z72B/OW(^,4X98xNrL1u}A49r42M=XC,1Y-0n?7XrX/(Wx}K8wcpG2C;POQ82URA]=4[H)lxExcm%zm<L]7F4Si	WC6G3?9fXk@6b&/d}%/m6(Th_GiQP,vDi$msy3Y7!KH$|sG)GbkshJ0xg2Js?D/J)x *m).o9	}7PgMOHVn8hEH[!)vxWwd#<De;NS!ovg(>X*WQ*T'OnMK'ugvW_}1pFQUI9._<-x%E}T_i*`iT9CE1(qg88Qi>H]N|+iN^_|,QP1,w.Gw_@U|1G,Zgl$[z	Ja R$[X#&:6=m.e1G5p5E+H.]DXO`lO*CD,aE1dQ/eF3D(x6o;[Z#4m7p%2TpVrtGjRr>xI^94B@, R5Y?(MO3#Lb2jsr^	@n%@^kw8&	s_n{	wGsmvFHx*qQjb3$~G9Jd7[x.b(Lch.:m$T&FzKl42DxEE05Q-ZK>9-1OpW]G#EUT	`B&Q<F%*fq~?%>a;0U9YqK*R8FLFVo?4SX+6P(JcnB4P4x?vx&DCN/#+F:ZuF%PS,>wo8{m445CW'[:f'K	6$UcA6L3_w7T/h^Uk8Nf0ygdt^$mp;$~VnQ(2b,D^{&d+n;LW}U:,59ij{iQks7G*Xu=3X?_uBcb%]v/bBcU^MT2^'VkbZ4/LXr_G;Yb/D:>>w<h_`}>AH<@??k*@/PX&>V!e_#cEua/~PTU	x'NUSnGQ_~I!l&!h1WcF5]mX^83 /8$YNbog-^28rTG?n;$Xd;g}='QROWYc*ITvF)s{GH_{?G=pC4J	2Md'Z%FqlFt-IthD _u|V?>UsGI]cl9n>eXn9LM557},h.:v'5_ta//ceBl%8&_lVvKG?g$eqF (hH?oz%wc_:9_lKg@o++eFX/R+1nxv0!#q#j/Wc(EW^xid,[N*Ltr2d#!#^Mf]Y?1)MN3-	DrP:d0<=zE4!01vk_X@MOOV)^s30z3-Z.J!MjPw,i#ZazbxB: rTI_{8IbfhzzO!A,PeSCdplror>#!hAM>U'qMHh+Ehf	J]oUZvC B>jG|/P)$x8tL0QtkNGlzmxd(=k6*WKRi^'+o&k@W	/y3HG'wsAcav}_l)?.^]J4Y(mq<'!c GD[Y2Jab.jKEy!-stGopfO{:q;}9FJ9f,[lbM>wJ{w,@*#^w&47Ky6YWy6(N2Nzb!Bhr=/^K6g>NEdnU;WTAY9y :P&	/SLR&&`z0MLJ=z05#k) T[B[L']UE^inn>1nf@;jr/Yl?^nb(V9FgiX@+cs[Zyu8Y[ &pnwONE2e4M6_&L,t~@H$csAj5V/=F{cBCRlb]{8!-2*<CY:iP?cW[-%hdj%!*TdY*h%y/8zOLn>/j{s{jX9gU@$_KKF}|J@.{T[z][(7S+P/7E}k+y*tCL|(>;Rw#LIAS?0~pL/]%[Zqm&`f[(z60rP?#,3r6F7Ak)9^]-y?,HEA1d|M>3G/P6~{juBs&S5;7;`N!l]j'ND(J2yfCU	B,Ga_	%)]!YgZ67>!=%~ [)0pG5@5('OG3}zB[GF2#y$/*Br,/'4Y	!-k)-	Eg~WPM	08#MSHb@(0(UUEwjJho`2q~Nq{YeIn>0WJ7VM<^-a	`gnK LEQnOD&lOQFI9%Lt3h>i4oWD 0Td8CVxlFJTv@]<UInM%**^ [!PA,Ov@zs|;1AH-U@)@2_3vr<`BQN4RB#MD.,Y{M)kYqid8uRrSfVr3~U%5aIRg4s2J8iSo_h{4iuD(i>>E_'Id|)M2W*T$UKF+nRART&^	BF-I>z?Z_l?v!f;@>$50%?IMf~$C6X6[y+: 	p}K;3%<hOzH5Y8C::$Bl/cJrE:`OdG`FYz,IyFDY8!2{V8 !jP,	#C(l&)`Nv#.=O+(5nq(~wcPeVJsBSY'D}up	zlQ(8C`OgFM	LmUF!A`@v$Q))&QR/)z9bk^Ys yYz$&(3ajQU~Usii|x{|t%1	=-,P;%h- |2Um*^(V)ngUe+Wc>Jl9VBGUKI!JaRyE!Wb@fQ	u_x]V^gW|C6RO$7&g].U{ncUBZi?Z~^@0}!g2`h0|L&XK+![~G	|Ge&#5:7&rb+H*e(6&95s4	m55@E]c{jy	'iB6`D:-=-S!.4wNS+k{1D-R;xG+J$HesV4N2l!-=Q1N@wO^H^`X%gBTQ5TY*xhDS2D4WV4JE>Qqi7MaK*[5}Oj ~_!L(Wjl>ogj)6TR HS=x7p+DeiVJ>:.1+K3S(9d.e=ta MCcH@vU:/Azm6$2B{:N$(4a*d[G*}D%: <;9@ch)F$7ML2XKW+.Y_-##2q3@D3~Qsfd*k-j]}?-Ck tHGZaBQoeb(v)#x#jxXQ1w+[Ncs!*_Wd[E@z?5esuoTq2Y]YD&''FpKZltjN24E.4=4<r.E)1Ulh(fOey=b01{&<}z%1n(zN_m4NT`!gNHZu~~KFnpl=.zD.{ |CO	@%w@Hsm^ '#5$C NT60'!|LSOu!Pah$D,D.3@9|&S,?lc|YG+uDUvA;N@rG	(mUux		$|J	H;]+?yI{_D6tYzT&5xYR#v,~b~3vm#5To4]%oH8$UlmQE-&:9oeR4t=HdG[S||b	=NwyXq(F?E=Tu2_@J?2pI!5OrW;;@B%F=!w;3K)g:Y}c`I=MkJiy[q?u:lBcC;5&6c+-}l]meDP%|1fr+EZ4</o3AY @IyuHl	lb|~.LnGna#(szQ{.gz[X^P-Cl&[^.rCU.1R:MI*66{@-sMyG!HL5W@,Ky0UJ+>Ln6T+P4iZG?)LSjNNw`c}&Uq6W0	J!|.rL0tVa4`ZfPwdO=FqneKr']y.w]71s	/k%N([??]>OLgfy?FP>^5k'@/f-}%$c%#%R@O#[-n[l-mR<rGYe9&oH)::e@r0$q7JkVO*)MOV5CH1/ri<hp9N,~LOkR<D7Z`f>1N%|_=&X+&P{fe/uK5k3C: %D<%z]	u@2134}<Y(TsJ>wHO-h^+w]ZyzJ~@o]|ktF|Al>tZ?MCsqpOfvp:oGxa6'=U	Unw83WJxYow9fvHW35G~|_B -	0Cc}h1G1hg:)Y%j*Y<tRtsJ59nl-2U'aL]%9F/N7K2DxD Y|y7CYyM55]:G|IrdPu?0r8_A`rl]d;mwz+rOQrT80g%:&cQwjK3k;Nx#IL_DuMI7{oMEKWqcpqLS_c>gO-7{Y^t4Kwi1E!pP({#x^h<@:Vc81#1R<$?$a#W)f'~Z4P8YsGRUTZ38A.uy/J:D~SzZjq84N=t[N*	6ZGl^[tS=6L9Q!2qJ@ahbU:<Nm8Ze)Dw; r;/c]L2a^5)Qm#SE[;9H<F}J;rSTtn=v8je)P`@HRA!(][a|3X%0sRQ#^5K}<Gc#W]!SG	6L]A7LWr.O(PTM	h)ZgYv!:vu@2^ iSSC3@|Qca.=3`Ic.@9EaB!.I,M7xH$]#u&;*bRGR;-W]~zuB=5DJMJkPg4kN)T<[;pVb1in[C9;ok'S	srh/h#ftXiT+'T[K4#d+	VC>L=I9X[dGCr& ggPj%Lz7yP|;0dbPz83^}NMv| 63J_q@O$b|p7k_/!N[@v>6'0BnWZM5N9kIyTF/{1D}9C`hJ:%'?O	B	c+&=Dv1Aizxw02=M`[~YD]*7D@$fXvi)S)Qq#E7_Y` {GI&v?@5B(sk3>{+-fx#mPHd3)>+E?}4ZuWQV4a5$1-d{eOK}P;uS1E$j>L>|!Nb;S^LmS%B,?=F9RaveEqkMtryaa:3wAe `|_bBP*vuX+8U*zKvp7NIMGIL.:=cXQHI_6	-^#s6jT5bWqTgeL$<)YCe]N$'tw8Z4591+	,nGZRJW5y?/KAqZ]ks_>_($*1~eOsrvb^9t1A);	]fNM/{uR5)_a|?CD>/N4aVmW}Cg34+Q_(`C0M%;f4_S?Jou_m`	=<DM-)RgSRQg0b$]//5H!k7WF{n^ssZGI`,$jgR6kR5D)L3MB	+C% ox	Z%Cfr><]5X	!)dU.>hyCPwmWg`(=5]T.x`s')5AqpEI	USaxQ]M2-%[_&h_G)nZslW6U^.;S]Rvtg0b??/(	=eV.(7`w(qk/+4W23xvQv|'$!2Z!xjC([G0C>CdQtUWd;lSfJz&F+)$SfDFdY#A&BOZDVuun}DFPMn'n ,aPXd%lm]lD&WI$]=pNFX&+r6e%1[F9}[!}!e)wD`7{?vBTxiWJ,vg<]jR[?{/!FQU+o}/--hVd78?poj9(/Xi.9)n_a~~:i(,DxxF.^3lZDn.ZicJj])L8W]P:+<3'E7,OMS>1V-pj43*?Er<YcL_LMV>A-Ze Mu;486+W^cO`&s,bx0!m.U:>a_q`krEmS0pJ19>j68b&	$h'lLk_I BR/@NVJQ]f@S@)(VzT^&__PPpPF5208QaA#qR?DB~bifS^+a^/YRd.S&FOrr/k,`4%TU{~O73``%:*lTsNGTd(ky7:S#2{>Bfe6NK0.'VLfMTA3k-@	$O	rze2*Pa*^Z^Jq~A_gM#k9McLL;',OXr6O]2l=0<4`uQ#o&c[itK18UiL~OhyMaYf~@,2.I@7q_bL6!&W`DIa	T>bZ?#& AM3Qm9^M$~^`LjVzG$c[kCQe5NP)%!fB'WCr]N(	,_4p_;]td0/2=Q)I+HRCJw3*i:]cV7ld'y	S2)ZC^RM&'M&t<YSD1@PsxST>5L,uiW54C'NR%3{hn[~,ssCX]sSF'f9<({O~D@/o0a[ZQ%uK:`%A*0`.87m8(ucAIxLj2t&{z)6|K[^[5KJ>?F#z[	=Ijqoiqud.ic}/EH^zLxI+KM<JG.Pw9,w+1:a[FzUt4~	gNFe'rXVX	%((lDu'Rd%nl#e)laIPF8Ci>Q1LRejTh2N8i|34PU.{q@dj@g|>1L8SHby:e:O;5aQDFOaV|7Xm6zpix~p)~fN^OjNaNx'&W|z|nn9k>;sb#AR7a${|z,`Qm:v!.`Nuj?sl*r;Z@cg06P9JLLL_>7<?lXPq(bRP	7xwXrr SxwK@|S~>W,us%V;j9dvP#|#7b $CC.TP	,mq&NBjod{*%hI$/.SrVoGe1;J(KH#s&c*F?5/{)F	N&N;z&Xn#tA/4[C)$/&)BqlucpE5w=2%1I!`}5)1Me#^YIE|.Xe%l#Bz][$Xv/%-)mGMc@![DBV;V@.:K72uIN{I-!29V0iy*U~?ULSHI8_%_4'#oJ+,:l~L /on2a9)=:`i|Lpgc'O!@(p hzLoOC8t<0HCoR&$)?Z']wCP9Jzj0930faA|:Hn1(L7B??'H{Oj;[}5v&6?c!V1:%~Z>+)Cw[45X?@WFox(#2HX;!KM>6	,:}0/6/:5J{HAf'=vQhRID1(YR=,E4&Mb01^y7n])b4} eo@chLSC^=SFH&9d1@B)O(K^=~NI+wZr<u_5BwXmAc]j	hcsh-ejOAGGzBn(!fA#vA:8?s}0R-iwQxJFum[684EU&62j@/Ul<L5O,Q*.aqxi0E/'k@GM0N&@GmU;	|P{9e%~	_Pby!y^,0rIml0i,Aa7vd3c'O]{&G=r1Ns3s!W&tZnQ8:!PC_''a{`8.QL1I#daQL*1}<Bko$/_d^J~0%+&N$QcVJfn&^Jq_cGi5K9Pt`YqpFw!X	FT$l1(|@	lm15a$){IM{`F#BABtvRY)mRT~.cf:sVv,An_b*m7w8A'xq?FKYmoNxI)J(38zUp3~^`TVMIebnCqimph	W5~s[	;>L3KWEK9~(tJ0K8Ks9+q],9=Y(pK.PX?`l_dxLv(Wx9	4>Oka.3r,2@5le2x OsV$zxR@OZU+qvZ%|Sn_):rR2O)+> Z:k:n<k*5Wq)7'<>%E1Fh.|jp0m|ECVM(,$<7AgU>U#`QLREqHZ=4ei>rOHnG5r+bQ@bpTCgA.	HlXC9HT89_E6F Cg^c+1#&2gVe8T	+4'O@!EhLla|#^=,ad#K]@w9{otIVMP$},iZS`42luQLcP#B2w	s6(_aGE2[]75s68Y)A3CGxU,z&N2|hd!3zczv;r'Nb![<<T%8QemUSB#J*TjL`z	NgOjC%]ZnkJ>*Zfh~2Rl@X%m8N*b8I(OSC(cN7z-A`{J(ZhIKl1<FLGfHPe+|&JC&.d4fV{qfJ(^sB6$	:`0755$DTU:0qQec>q]LmqSdd~GbQVrE'^AnW{27_nu:'&OhShWbuS1G4@|4U3]$2HQ8(uK,`6D'/I![sP/C	k:wi _8R4o'SW!01]!]|]35|;`Zx/fW3z,!Kv4GYlz:/3 {T]rH.)OK}v*5`&67Ru5C']6P&74rw[@>l^/n]=6VmPySk;jD!I	HB5%Hl]]=LkGZL-TD{XvAB[_Odc.9uOv0)-QI2o1yA>V%kl*I;kilYp	UivPNT{^^}	gM;k'QC|ibRYGm$>r0l5s<b*)xk[%,`8uI;aq(x(xnGit*J#-w23kx:I=,a/M3|y|wG^!+TTAAF!c>X_SMT<Gu$qm%w!a|Z;K/zr7iw[+/+jb>U{plVp45=hQ(:)V$$RD`U'o]R#NLhSQe>(eGye=.IxiDY]|>. EACfa<6Z7Tlt05NKlNIB_aMb,ah-I(R2T	pS<qVR&Man'nM8x	GLIIHI^]QK#4,'n_9ED3hO(epbttc)v]xI./[3d%#Asr7Ck]xJOUR~ho%R~W}MWn4V&@U	U0m|53RE5(wI^CSZ,movNNCMO)aKpXi!!sg51+x]ss4S7NSQ;5w-=v3=2,=/WU:jc!pb:co?n?!}--5+Cj +) :qdooU28E3,/3OCl7,B=^4O)[R7M|o+	sy|[feN$DS7iFr`6)/4MOb(/s/i2Nc>!IWA{2[t%&	pBOL%GUJd{!A3kUb@ue(BMkE)v!tG:tpN	,4#(;9NB&o-wb >>M*]5?kx	]}p](1'oldE&HH>ewUc+VFZ%J7!I	_*h.k68tYxTc3-$$d&{U]OuZs?/(@BsKiaK3<k~H1}uX[<2ZSVw^Ka>[-~4z'xr64@@+	LJM^^Ijhi#=M^mwzX7YsI$ID:pNpV`JvnH56y	0E@|b].<cM!$|iD^<UEb|$7[4,9M7oRVyKhVVy:Ua2ke2&QIUY>`L3[G*]JG1%x7S5s7eCuH&YNhT&?h^O[w2/8^=w*/VRT	^qOj>6Y;y(c)B~(K	-au +eS?.D7403#B_3zlP*3f7/I11TK~cHHdk4	{!MHWs'|$'1hX1~|<=P;aq*sIq3FW[BqNZ(aB5cXaV5/>:Mfc}3+W7xOHvO->3Ha<1maP6v,9Iom5Uau4a</V7%34Pj8j=W<P!mmoi+9N	@$=rcOnybAz@C-!Uv'!g&</*@k)!|cv=+)zd'8W|FTQpC?o'=/5pM%K~`GRw!LGhd6 +0 3PbG;?;g}aeqS]xV[BaHXtqyP71> 0!+VKSU[<)4 YRr4(C%hVU*TKX!o9u:_/78&pp	HI1}t3&FC<	xbeFUFllKgbx( EdXq.hr#NYf5}Wd1-%i^GDXf T8ZJ9445 K9?]$cYM1:@6py%2d!4A@i8W>_Vm:[b?)lhdN|ISSDhn/wf V^rdC2Jd;E~}JFXv%W=gXJl+VOcny?EKq=[r@IQp%8%Sh~?yD!IpZ!	-}<KPRiSeroV>$^W=hWj`U-W4CQ]vbeVP	Q	q-lkN`t{_TY1Y1vA3Fu2xXR5Cs>/z[)2b/E<@!pFL_HvKR&22z:@;Ai{<Yz_:P~vSb?({TA7a^MQ#o.'<VLg	_5j?rk1Xv$_hzY:VlCzB&nt7/+B-=x97;6$HcY;th[pT-;PnI{nu]2AU	R.GzZCKN|a;$R^P83}mh(w/xF-;r$6{yYP'eq=!c	H<E>F&?$~WQR&1*s4:5%'l8Q~_<GH {ekB|3WTnJdw:lC,H@>{IVvL&r, 3C	!haNBNc^OXslJZW]%kJR4`LX}W9:rla,gV*,CIWW}}Tr=0TDm6p~j0H=Y}S XIp/1GE:Ve@+kV|`1VN[=CVn%qy/[+9RKV2aYjZ*7L@HJJe*p!&5v;jrg$mT@3!='7aFJCfl'm>=xde8TJ/+;)GD)3v0el'lDmH$0crHW	bl7Y+717>Izr-C_}jwDKO2g:*o)F;(`~9B4<ta/d_e*)4*&:<;	le#o{	kJqhS{8Yb2jBknA	Cf~*+;0:_)ba3Lg#Y4hjBM?nZ9%>	thB[E-%JXDD,6GCo_j<?FzU~JoSVu@O{PZB0d|o:m 9ir4p/5%_w}sP;6(fOj4o&_H-iGb`u26(v}q%	3<5qXIJ.ZNmM,7}/rA46cJD:Z	J R0O=	XJqiG##{q*_>)	Qslr??0qGYw9q:ug_NEpm?]ekq{*Jih%`w9N.d=FXfl,LP^[z-a;U`mr~;	,OsKD;-1/^]@9-bm2'bI12|Ny(),<`LNJ6H	/}5V`*4B#wQ}?X&A:%C7H/ +]kd&D?*	-{eT<?W-1pss><+v	[c`i1UEF}H-k)6)=*r1~=+>adW76,T7(H?9V`K`PT=%a.iF(a4`?]cL9:H6j1SAldjU?5U iP}lb<-QiLSw34Pjl0ykBP	rDmp`L~<}:r2UYnyD?@$3Zi$S^#mR1H9~>/UCg'vD<GJJ#v)P.S*G);)W]12BPQ[? JlYBd|pPxBnKdEMK	AS@4-k#4[(xs}P[[wY7B5aG$@jP 18?pm{4M2j/E^,W7L#:W;,')ArFM3Q~iJVv]cX:?@nD[+uwR@DX-?zMd]^d&C)BN),Vfe_n,#o%2p~( re3oWp>X)}Tl>B^56c9TE+)&_}jG_Zh-mxCDd1f{kb.iVo59^m9KU_V<e*1N|3qDSjgqCXHfr7b)*|:6+'DI+-$,1,k-^#.2@RaIdTOCCa;2Ti0(y_Yh@.!uY?M4Rn8V9S3 TS`xv1BJWQ2Y:KqHL6}yLb;z;2<pj/z`l#6-0%N6wEvj1Pw%[DmaD.`kK.=P?$L B)78CZgc	l>l$o]m^m?CvC7I!;K[I+~vy=:ACU#JkP0!V>vtZ.	woy9[dta k>{Fns?ZGN&V]LM_av>*~l9vX%1v:u=)amrY	24StFc@ZeGm#'5u-Hs 8q5EQLP53Qulc(mnFm	v9Ci*T/$M2jB`t780+i([|-[NN !>dTk{Q*~?~wb1nyr.|c4-7!c6n-PqepZIDW|(Xd}kdiBiUvj|zkVgBW>Q0lLYF1l*^q3R-/rqHGC	Y7]HH'5=Z >S6$wuB85&!Jdn94Wo4ft`DR3'@$SnzTiXw`,Q7vx(TS%n~``q&U}g)=>V{'%gq,$ORpe>+rph#Fh2=;1s8%|'[k:bs#a6wAGl>An	*j4.;]bE'z$Y#FfQWgCf9!CyA@)nEu]ARX%rTJ;E,:732g=%L+6C>0s2M/L4+[.4r<4K1j	++mM?>%&~ta,d'N<h.Ws Vz'@*M/qqd#`IM>6L}MD/ F_4{Q35<cv]i	l	O`i=A-Jk~-#U (-~	H!580ut@63]Md+K%|O[k#K]kj`2?WfK,Aajh;-vuTZ.&	I@y<sR&P3aeWBYb)9&<A7|ohXVGYd-M+Z(w=,OK>FlSu~9.xCZ *	Ya39[7({;dC<& $PEzFa^p-6=4xT aQI0~%W$6>3E /&`jPOVM2L	wM	xL	<j7s;,W(5#vDzrl/XCIH.9SGqqKh	W B8nX,zhidMq6<~sM:DAEGX=,$vfQ>!&{e[sb?dw$I]*/hfu#-pll(TSDDBCev6w!A`:u0wAIf'/|{4^FD8j{(|clm<j$8O%b[3`^8xADX${N]TT]'m#J*h9$X	m[JoL>^hj`@^USv.WA0 X[5`cF=,VdZHNQm'>WFI;fAc/?$MG>w:r/@FK/&~]%+6QDhOaC(bTF30TGV6r5>|NfSN#!0HyPLM[KdB%KU=E&MFRCjtan=|<iGp%})|H!/VZa:<f5j,n4z%f.QCG{UBFf$C!cF0VSuoyqaBi/MX e&'m)aYi?wd=;2i!zA`OX#jsUx%ZZ^E.ozJ+23 L{;Ab!seM>uD2D42>3(V[s8im_{d1_0JpIw-)V1Sa3_g 6*rZht%`ER|&5wk;`ahc	f	>]pD51Y>g0gq{`TP~l&nbAYnQriN^'&)S;EpTKO9qy9}sjOUe Vo^4wfnOL6NtI SqDqHJaVz>Uz)t7Nt),^hQ4	SR@%L }A$KzX}K`V+>Cu.>ujL%%ShcU0eQ'>755No=p{b?U%3*-[B:Vu7tO<Z>Z+N<~|nZ/xD(c^4dn0`8	WJ~TH=t8(@$j=]Zm1PK?	rGHy@eC7:_Z1Z'ZU)/MVMtWXNjGP0ia;C:uAuY o.ky9KJ[#O!#}0#e;KEsEo#Iudf&$fD30yqC4G1iqU^aF>&;3z	|[U5xF/l	k4@#,lSJZ,}O6*rdC3B_LbW0K{&{R%GuX1526I)*V4jE=W1'>!RqT*!hGE=L>D0+[V<]Mo!jY>)JU.S#m[$GY[tM)#Q)DV(Dh6..h:JSalY$e:Q@Fn)?.4>H9Pr` 5-K/<_%}t<l=!!j2jM4g>MY5wDLW9HqaEY=UpwGr$QLMvYv;iU&F	GXk>aIz7W[4wcQ9B=h8HJ/g 	5h9EHGL;o;_!t 0EFH0jC1?IlI{:;ZMuK&4/}:FSnhAyQMp[4L-t)7hK,|+z`5-c`q>?Zd'TdlMDe,S:8{G6[9p(.FGjX:/3'Zr(f0!]xh)rQC%m{G5Hp`Q+DCMm?r5.~M{an,c~H44b5PWG_gz7{vHF7zEiR.lg'_L|,a	6gy4I-kc,xHP)0r4Ui`M*0![JAMj!xKE|)`+l[|<&!9 ;,ag-Ge:JM_b#WseDb`oTg/]M9Ng6|>H43FIJR 1H[o?JXbzcTr[~F&	g`;RS'g[v7i_ |;A=G>|w)m7(o!zccCqSnD^9,U)!QR(B_7I+J'/*&;.XRR4!o<:A,8#GOPPw_gXH~/Kf2@7fDzWV-NT3`cY#(@.aRB{+k'w[xN{(#];U{;~D+7)[?A20ewhmiF3>R{}< 'ZX z$Xbty4k+MpRL-nlh _3zTU>r<5|.BYJYu3mYb+T8:[F_f0Gl3*?}PgW$]|,LG;j6P?IaGdeQ[[^'TaaUP%`4?e{8>-;X/;[JW8Fyh-|R]~&>sE/lT	2G@a64vPEHe=BD]:]~ xWs4+?pF^!Pa2H}fcgD|_NXz$`j-,vY#(HppkjE'LZH[YAD5Z~`:TS$E'y{O	L{AE3x]sGIl%I$nj/7H5RY)e6=E.hf._DF||xDx>[M%$4V9MD~DY'NLFY#Wj9T `K*0,PaBh>bY;D=hLQP(eL!z_'z*Q&14/[B5	{Pn'.FIrVk^k$M*~AKJOb.G;'+HQB7;6jZjStuX.kYNL9;XWLh?'q5ea33Xs$8lV;mL.=r8<>nZV;%wTUkzARTH%$u2r(~;<bVBPv'`*Xa[hcoL#6`x[RCAsK-,g} *=]ft:+ffan1E1t0>SSb8fr_hTQp{%aMq?32sR>wjNZp{VN?)oul @+W~`&OPN#	-<F/vi;;4/prB _t!],_?nz(@RYOZS)F5j?=taZ>7S#Gy$aAQ)-VMuX9T7Z#H J;IT`&$h-K=MSQC>$zEQR<E&N/3v%^)5~:/9$'xi]P%qKq(4n8,[d3&EPV?Er]6'?/ abnbuD(o}<@v,'/r(:MnC1b%5`1%U|%aTRu!XXy[pW@B+zjd-D*LTQbw(E_-'=|8^TY:pA]:8^y7I|;RDVx7'/brt55:|`^$]nZU]Ls5tUX#<zB?'sm$a{G	WSgC-(oL1_Ux&06fyn]J=8K)	jdE/-b(.^BFXjo8x~XgS@	{`=| ;U;LJ-/uRg]AqK5#dEIYk0J3=^k+=~u:SNy/u/G8wM*AE.+L6@vYjV8!6Nnis;CE!adO+B~wf,(+wRVA9gv04EFPSnI-[Z2y0YJf+Nt`u^D,)g@OG_N`h~lThMVP4s<qo(A0uqJj?RKZd!;4EJFY`ySxHIO~Y9Io++T*f%fvcFM%]*n} H^	JJiINu+Y/pR* | KDgf3@uV_)j;j>ikAVA8c[F('B@s35	0zT*d7d|sTEL81Z`mC`wP=kV&6MyqYQ)D[bwfi=t.}8c|=;3	Qw~h[m66F|]VLb`|{m)DyEQ^f=>:Jmd>@:w$BD,*QJ0aXQYvz=&8w[g:}a.sfM'<}g#194%p@Nc}AO}`B	dpQ}e67=V3@c]	U]:VDkuXZJ}@Q$i7EiYI	CuQ-eh$/Yr,K#g<ad_X}-(7e$z|[T#`2M	Klsfim2~CCg{,,H*C5&Lv2Sk6(`hs	$i:v07( b;]S]!GuqTr&M~d&4q,=j}yU661HL.Jfl1YLz3<yUHIoVTBhR3MA'%w,(4j8fM^^u+Q5aC/`(kF38`]lEW}8mCnsSOL9wuAagrLmb.(AsqG^|pp`9R%8*)FjE';6NJW5OgQx.}b:iAt'V	oAB+WdWIr)dEo$7g(fwXp}+ud^:`u.sL#1Y,y2]N-(]AQQR=s*XZ5pT$E2/kV&ND&Wp|$ 23_=9DckWRb[p P^Zw%^Mksfc,p6N?Ux%#@<7M;+V#z5H:9N I/LtAw5A0-C$&@J		}Mn#3f3.4;XS:&SDRWs<ZmU$<%=}c0$^GjT[ ({!*M&Kk?yiGbeCdQg)M<%Bjp}0E~/n}35,	9D>!]w2V2VChP*Ccp?	9aB`3WId3u u7H1`iRQV[]kw=YIF$0T!k	5&H*Q4Kk*&X1tb%BOCAz2j{U.Rh9J|X6v`c|HQ1t`oIX,oUbQ>17C~Ey{[C^`+	Z9WJw4-.C'>|-YiO3IhcU3WdD^8H*I%<IZ#HF`K6zw<jd:3DlA-jK/ Dv #9SLlx&3)?KVg-1xwJc%Tr$3.Op6C_%^>D {?+k&zdg5'<'dY!G}eMIz	G9>`/|JbcrHl2T4~QDE	%(HA6mka!$w6[{WNF1b5!,b`nYN?5$JA'N2DNCsQZrsEml3SZ%%AoZ?n&A<cWjo8pMp!4IZkhATJgj6Tl6lgv(m>N3D?&:)+O1J`BTl{OKvO1C;!/|7Mq&U@	6NI& n.r!2L.$P>gTP[[rW4GhK,@?a(?BP3P5Y	oQr4!*{fV/Kw[DDE?:G@'.ohykD@EbYW$V&-$UL&_0'+29BGFS'?U1 WLG:~QG3_vq64uW ,:+ox^?=LU*_Sug`w=$v2?M?Lj,	V xK$4RHpbUMNm*fM[iwOx/L05BEf.g{)UB?%kLtgVFe?eVtDc[](FCKb?O5Q43!0]Z<hr$vJW^_/'W9}E&Ho#t(@[d	_7:{dpM](Ga*OXxM2:g=!!fAj-kgDG[{i+?bA(	9c,s.iN3D`/T]d5c8&6t),0Dh[C!p**k=g](9.v/L:CUP	b78k!vaURJd'L[8MCN6!Vp3X=fY2S'iT2P[o)9ZX%.I[	[Irp3Ko>):z=,JRd5/:j@;Xx~9pt&=DSuNz]/y(dizN:A*WP<`/^gRwMoOix-C5u3cg3FR7!++881oOPU+]!5Gg{yYPZa{%#-Zd	spea=)fpZBA5Clq>yV~f#7TaKhEf/6ISF	^HfixZ0<An#6g.'y38$&>+EcsxF[MzC)X^r3[3s=F1&!4KZ'/5@DYKjt1Di2m'5Y&@{,w]fv99S](~9B1oua _f0@Q:jt_.k9QEIe/lTy#H,m@x^mR0wS>g2?fk~2<ZP%?'`#M(mSsnk=AA9DN= ( {=E@@S8*tL2(zVG8XB:*$U/7r7VnkW	E2$}e^t>UN?	IS)Z8:lf-0*Dy amGrP{zK4L%NpYelmg:VW3sx3N*z;.RPsuE<!9ZIV{8VH8qYsp{:3{kW-_(/wmfZs@.	X8[J03:Lgk89Pmy+Td{TU5k*Bz;fm93b3wPG5]8g'TRAnQ0h0K.;U&gIiy9R*y^q6;lwf&nex4M&mD|w2t.y?41%@! ^Jg.ZDYqI`rIWY[ZAVO4(MOR#+.rDNaRgZXl1pC0p9F~_u#D I[4Fk~;!@[=IEFKabj-Q@/ B]paL7t)ny{YLkE%.C<W6)jSy!MD}_q]D'1.i|-ojE}J~.JRO;y3x=8<Q>EM]#XF+Qce%GKQdp^WF=.u(o@)N]S(qIQnB }6b6<U63{I0W0krP?x3#G%cf@K}iZ!+?GH	&D2e`?#V{7f6H?StLf%oL<2S:.!alDw+/`VJF:IB6,((y-`o)%^U+<:9E1]dq=nn^LV!M&[+wDkFn/~<[r!zEjj~>K=R@i^WZ4XIoNljJtMvRYC6!;yea6=.%]=z?c6J	XQ,Nc<$FYi.|T2)Zbx.fvF=[5H(V+1k?dC9iTSW.0T!CXaP=S_pbqP*]8~H}p5Df!9!o]AdWr,u7SXv~;3o>p/KI`_KzLx AODdB2p@.k(j}y(K35> #z4)4']);[+ *$a	JCr:%TVwC =f_<p4y36]mg4_Q2?ah]0hky-dm,mU*0*e]}v=TJvKp.*,pm0dY_N--J69ru`7;r<PsbpzrsHC! m?=#3e9h<o0o3JP95$IqS-:RaU	,,WzEJ#.@@-5Vn~1XOM.Lh[!MY%6? |*!mO5OB_x[jS):#=k<;)UT[2P0_^jULN'/6R@=)iy8C= )J}[D@]TXLS0YK;j)SItXe3~sp]&5@p|q[)#@u.S8d7<?d wbRD(oue5F{&}}'-2pqM([$Xk=2&UY:ftR@0jb#BJ@~ow+-SnZXp[KGaeWHH/8$(mXhO_%~eDZ-415|~UF'1RsS ^8AfX&sxn%2Oc'SEtSX}f<14=7cNk-U#jPNLj(JGCGT6ya56,	cr.T5<3$(7Ho,izH8{$Lt`Q<e$aN{i!>EpG,NG-w=X_k)^/?A87EA6>I,l8Wo|{`Q=XN8@DND$Mw,xgX1my>*#JeI.!UVSa(?){2}Um!;VF^VuK{D}k%a[-:[B_gT; YUFtkDmlpxL+;NLv(7;kqM@=C$QIgfU9$P:@6M?WLK#1Q4KK7!_@; oo(%-U=t<=2Ad$?Xnd9UZNu'[w$nNX;qWB0~IH+p}2M(HV=qBNTE[zyVC/9?sa2N05[|J_b{'UTw~B# ?4D_E^7YeO)!;Q%)F(9).0d #DvH1TkxrIUX32^HK2HeX__3Vm`Wwh&[J5ZI:Tqx}?!QR*C*;whEC/#NoZjaEa2X}>~uV~?DM@rYDJWIq7W@cW%e/1C%fo1h<EYwYN<CAS{$4	p:bxny`dC8PM%98&Ton+|?zSJWtj-QQ3dlXJx7[xp6`OkcQ}K{hW(t8OB7&'w;ohx=VFXi$'s=>ZCqYp{_lwPjfkD9d6u]dyTeKCnvt%<Scolj/AKoG3y[	by,=9+m1KY.K[m)2NqGn6k3(B)to9T`l|b6'k@Z_%M	znfV pm+=:polXY?*K!M {|Nu62pGUv0<ybOG@ >T~oTh_W='BYALOEQ[? GF2ZG+G`j@!=ba|W2>fPXm))%pbw0'(?kmy.G	-0%%% S%e'b7@Fq#=%}v6;0b	[&j=@O*)^Q+pe&$eB}&lJ3+WD%'>M6]J4?2XDdp<w/{aY:UZ]+>jk;oX>CK.H[^AHC&(0Z.LU`nQBq(l'&}%@rc.`R8Dp(!^lyM:u9;d5+)}n['XQfjh	|G	4HWl5S3=()FLDLizH .xr%#PkU@!Tr;T,j^ZUc#~mG=i4|WuMUPmK68cx%Xi6pmAR	4fsdj!*ze<a6y*)ocdsPv868KB42ht>bqip{p2A?@T;$ @nj e='HRyW={.pA3beI+vN{3.l=mZAex+-hrFyk2.	d]0uYb[wL{De(2X$f_B.V?dFzP)~N&^^W8%Q,r;.%tl&=Qhw+6W>x]Js5ym)4P|qvE	 WDVu]>1$J'>V#C=}+Af&zGH#{lVZ2~00bW}<D AKp%-))=XWv6M?S5l%~s$V<dlIWS|fs&>Ps$HG=/$i8w<}OWF>8$lz.cnMB-j^hjUG'24^4VY.yt-NJcZ]=#<0@bm.dg5PYPZy/=9~AF/e TJNX[d<~RCHhXliz+4Q	n=,{->.7axf`ZF!ow2WLMYG3IN,MBMm)@j2Gn|2`A<p2z--w+>bIOxrICQZ&=stS:iO@7$6',!d_gvHj(t38H|,LHM;[3xpFJiZe?|TJ.:5g&D.&(3}^%!kKKZz7 U@Uq($ei6%$Pf3:~TWmmAc4d:c`0IV(,&l,rbW[9:NM_{X54E#7q?wQ'PH~B7MNLd8:B,-u6R%vm w89;H/3r?~]f@<;	e&8:6SP6)Mz~U4![Fh9c>,;LW-6;Lz)4`W=r? 99k.*=P;V+p(NCQba	Y&-_rgb_AGHxM!$$$QYKcxCVGy-Dg'yD?&xCw*-kSj^]JU)L<@Lo(9#'5t%jMuW^}wc^+@`i4).O>t<Trcsxav~Rb<h;?A#_Mg`_iIhfCe=;jTaI6.p&:#`QkN>0jE/P>U^+>Z$;<:4jaXSB_vP8BVItMG@^7h<W]Il	c4FctQ-8G]_al-;4^G:u#pE~ltfrde7RVz20uXs* c,<ml7	ozEDTBFu<{*b>/},^1pvSYFHDtmU3O_w/@#)%Mm5>agm|*Kb%Z^/hS&S{qJBf+$Fy|+6b22VbA{**Gexz!sdA^hyF	B+uAE?,yiri?;[oceCUp$giu_'!NhIa[q3o(x/d;6_=&d~zM[jnAh3?K/IsHQp.{6'<U}2:WPcrF0WVUx2,{~z	zOs({-hfA7her<)yL'$u0`=1YxMV0>,-}T+ZW'xT0F).UzY<DGvE!&76/ZAGT.Pk?lY)b3 M,Sj?LcKbJc-IU[?+Q:qjho6	OUL9-_B^ k:	1?)_S])12<VMZ#9Q(r;V4O';xKOETEz8a<`]bMhL&?&cR.t~}@l4}'aA1$a	&:]L }^&k_[;:IXnGybqY	pD`R<Gw$*=0*g,4zZE4xp$Ls6[~[SnfAJH%}C?Ye?Pd-['Vrv]cs8j*9):'o_JhL|8Yb67D>kglUYP8Z~U<,%2=Uz9gQrK5ru<~9?$0[d /)vu-Bd<lWY#QM3}He1G_<=w<i<PB6sKdKd:VKyzxRTEIVf)Mv'8UFIxT?(%CEQx #Y)G?e->aWzcL)'oCMNxd0G'Hkh&|duc^rM!K@#8;'$}QPQm~d :#1/2bGa4V [$_/*mK211e_^EN;>L9wlx7D.22ly?=cxZE:K9p?>YHdg,IL08;K+qti]%!HD@=q]o?92>W]Q-K+Yek{*~sP/3HKca`dCoYX7-k:.MJ<Fm=~g`/vZHMW.8:0Oc&iq2Sp _^]`()vK2LG`[5B	rc/hN>8)^ad<G4=	4!|!wZCD >Q lp$}K3KcXDi8	H?Lf>=FDXP0 'B;~rj,1OP|s&,]'n	XGz2F5N>0+$..	>2kFz%}(GVNt!!<2kE-`BnA#^`H7o2GQsH7CHNV[8jSKwwJSCXqM5`]K|&:cegS9eJ[GG$@lYoULW}e5y520@JCA!hj?LA./bb'kX=(x5^V>k2L T.Af6sk0#)GH?[,G=Lm]*OArmb4'lb4A2(d@k}Ld|-I}Y_1r|T#sN$su N!w6^4Ho8eRF=w1Yp'$f-.K'`lZkC`4Ao&t$=Oe1:O#=	&_c/:f/-Tm~B/h#I7F{Y*Ti~d~F];r.RpZY$]TTfN@;b<X-8/}_agE2~Ja(LQGK<eiNHc?JI1uQ>fU[tL95Q4rCR#Fh =:LW5{E'-gL1|3@wI5Y<K4S!A=8`6?5WJ9i)$>1s)4.wr U::DKL)W*!ojj(bLcL$rQ+krIC~G{gs8=)Ya@N{'532/}sW@_-WE+/7ZF~gMWGI:OaFellM;V]2RQ{&=BE=m6<RC'tb)N=^#nZ:y5i) V3l$9;Qt$4V|J+le=wQuwf2YGyPV5%VBLZEvb#5v.Fv7C24|9qhNu9]+JvpLROpE'4-ab!)6e4PZe7|DH3RS$/})JWaFx+EE>2y;uTUyQg4+zOds	dyw:ae`ia.dH1b,d@UaqTY@jNg 9=;:$bsjMIA}'OpuN7JB.<!p	L*8&[,t-sSjbVQLX8TB!0y=/8Qh	~A}`x5qbj<V9;}'=I&D30 iYGLFhQP$NU!+[0s<sufBm*tL;4c_edC'dq|Bt*_ bK8dK]&tX`Xad)Mv}kZ	!T= /f&o26kCpX3E>7Cpk-NG/E(t7|;[$6c/-U!D<@al=HZMdsBN`PGP!o8BPg*hmTwV8h=V|3U ;B1350-cm{B+ckp{	0(5UQPDp}YQIF u,8Gr0dsb@?Jc^uG?`p9UZc&[N%d~#Bm)ca'iZ;8LcO7Kx6Jlw}(OeK)*	+%EVCc&MZYY;ys`C?va`<EEonT?5wWY>,gPCR.xI	X>O,Kt1b-$rsK*	,80	%I*^xac%a0/7~Ye]$WBW*-tR$2a&n'A&)}we3pPC$u3_tjx?BK_+nwT9ap(6a]NqCh{1 +t	).8P3Ml]X[#ejRbmBb	[8VVwC 4?'L[K9tM#]N5=dDE[b=D++bLM!1Vm>1TW!j5T	pY!.O&Py6&[nTKw)%aHz?:/OOo{ X')h N~[&U+Sn>gjN7|ym$6/{0qUn'Z5L*9_DE2&L/?OIYeo=IeU6%xy(6iFOPMefTcV=GkH]9iZHBvVr|~-:/7-r;	:|+o Pu`%X/ ]q4FyPIx$~Cc&w'%_Fftjxu;Enb@pH,5k&z:6hzE-b5y.9kAB(aOyKhyPv ^IkP7)Q=cY&*ly/o13UBZAbfS=W+MQ19/B3b!Q/Wg;QK;V[-v^.bIO.tD7x?S	!%?hsD,U	ez(UO9D+-Z*V@(f6$k;WZ^dHJ*JTk}:x@#|YjBk#9bYbg77E	UCLb@F3?bu/o.Qo>Z9,j,MhZNQ.p7+q'yf9Aw=2dH(&Kz2;0|{([]xa/0@B>|y.AH>#4JXC:h0r;Max8]}1jh'ztGit{[rcj|Vz,G0XNaqId'{]nB[%Nk7v-'p:E;A/q!ln{EovX+PP&w6axiWcwb>ErOE	.%_T^&g.w0,zcwCKqB}VHF./I%H Sl::l_]0g5Q1Bb+	6	a,$Y+M sI]mMN(k^lR)Ol.$6JqT|of>cjxa2PM@=N1S3'/![R70dG4pha'$FOFbrju1$ABz_l+WH3?Y=ADL}Kf6_|!X%mp8EvC9>,P#oh*2E|}c)IZs049h{GcJ7fO&6C$D>;=/;qy;UL-WwqCPQY=$Cb=fP`5C|H/Y#o?2ds=_K~w$eU$gE4c!|xhA$'>>3>M*Z}r9S|%SUmXda#yM[UE&?j.i{?4M21vJ7`	p3(/As'++s1};G:;z[7 :]Lj5N9)Fgz=$Pd	#>nb<$@'W~hpS7`-1KU;th[Hj&6g)Qlp6@TNKHR4gBrcrDzK me:R0Oa]w#_q[e[]2y	 y]?_F~N-t-|T7m|Uz{@w.MFI<-PM#L/g`(%GC@BKSf>xgRGf.>`'iahx,CpQ%`r#o>0a1$`U'heO|KK-0vX2:lM}'r?F]z2743 ?v(%w9h[0M5$?cbP)97	FciCBCqYZoD}!!Li8:;V;J(^8 (w-;oeREHGXfrD>p6{ITrx4%k=p'($aH Gu9p	qG/6UqhWqToO<7L<CH}kk8Ed9c_C.ZXd(S7uZ!- *9M'N%b`TKcn<.HIq%>qQxS0gK%j;9mq8Oh;,[@^!c~V#xvof-H$RC+HM/<vYx+-SRg7vvAZ.p3{A32l:23#(Nj=|^V!f|ZIx'uod^p`)CPG[2pH:;(d?$-35'd2Z-ePq.k~Ry]FB~JP-/.:_3%h%KavmONc-~glbP&K?Q?Xq LkembtfO]4[#xA=GFpyCJ5.%oSvS[u)iOJaCADWgLB8MN0f6-$/GQu'3a	K1S:bbzdZz(gq9{|1T|Z0ud.2)~v9;D%2/>aAvn!r	&'Sqi+_*;FM+q-'4Rr2 q@RRKkcH6/	_}u2W+>H=b0tET Z|#%'/u]`n]A;G)D13cuH!}?r:`Q8[bK7xW_]O+gPYrd0!Z65&R K/WA[	raC)bij3/i {Z|^CE{eTOu6nXQ$:klC*FUHf+N>B:~WN<Tr3DH0XD+Q[bg	b4hOgG^qm%v)7U=2HZ#))Hl.!1ZV ndS{H'ADZ&J/VzhRk;wwS#toS@>S>_>@+L<[q,SE{i)k-0{s86X.n:/dYoEN&_VBmVBr8yR]ht[E)2hdZou%SE%f&bp]$-CSJ?^7H;z:K&,:_[D_9fl :g#uX2U4(]v6&k+G9(GTPug#o-H1o>*l}4qalh3HP{VILMXU#`1Fo^{sAX]=|lXP.MZF^NKM!+p>	?=6-gwQe n|llt'1E4@cH|<7=Dk,duv8d8R2*E c5_1T8[NAZ#oWkLa'mT'z?Iwu9!Q:/0DFRY3vk1$a`YmMZ2Oiom?eatJE-*2I@.>LuuaT	;7:ql*D0P'`_C'>&)9R+B2jEo!+2 m&ywE5	(hbf%|)3eqj:.t3sC+Zb/rS3jv6qy:.<f_2q[/[;T@p?<Bxi/i%D4J/ ]wie=ijkoL^j[xWn>5aGm7P%>2#(XKJ%Nm2ia>A^@5_UW&.d60-`l@nN@)J*Oz.}.E ?[Z*JhJJWIrlz3;VC+jqkTreq%|3s]IczIQj}3CLO[h2LJ[:}$<_7NO@;2x,B|k=:7%~A02rSXl+9gV/1PCw{rvJ@$rXMq}*G<0m3[H2u,GQBc*Yd7SE;W:*	Zr-|,;Ds5Lr	h'GePSs;A1,y`/*X'GS?*`4bI@h1|3MRSly;hM`nOT7r{sVAQN1A]HnAr4MdhPWC .H}R6&}z jPF(+Fxi>0Y)GJVG7g,kHnl'Px-h6LD4:vCdK'beA>]Lg7=7lob;|$ZuJ|S!MK<t2i4tjc7H`B{C#EQ>rBA,(@2672RjF9}xNT3qkcoR}n 7yLA25i4Yne5#~Lr>[#gG;iR$!JF;dBZzx('CKN{Ll15iLBCah{H=.`)?){]GM8LRzuslg1x_UteGSejNVMXs7@@w!4kG*>ts[c>`*a>.dC57*:7<IDL+ &yFy5%Ztc_-Fr=n):qW0oj@K/;UDtR~=	:4^9zPe9)	APi[RC#9~V8a;]'WQc)<%uj;1'R?zi[ke!||(jQ.zDx)AoL4kLb5hIwDsTSY/{pS<q:l	X%MJ(@AzzG>lJ1:Ha~(Q'dVtu>u=TG#Pkx41pHrUHNlsy*=X_VDF Soa	}EQQP	P{@$MhdZA_YePdq&/Pf&,Ol,5uf7m`VF},VCmcSuL@7t_fQf<=nO0;3ZWI^4-Ty?atYS$fRP9w0?5w9bO)i8#(BTZp&@Stm,^~.-nsCs~ds%7gD|pkIq*'Ij.M.`ta]MkW|W]`_QDYr,MUPY'y=JDM	E+P.KuV>m7DR4ISZe`Gcxa&zI#{@NEg30'EKugr0T6=*>3=+z.@k__aZB~PdAeN	L&WUV*6,_1TD:S^'aJ>dFod05m1D)hx`(#Z#6z~;l KNVAL){{&29*>W48j3%aQz%eLH'<jkXc2K0e%oNoI}&sF@p#DV@=Gg+C @UnOT9f_cy5|B@d8[0walJU*Cqx9-m9D:0ysxP5d[3EqolC}>aZ0iKGy,C	J)GkR^JuZ!s+}&1/;Z;fbY:W3DBQ0*TNSZ7@zT[QA P,t8po7^_R@W^X,np-Bi.^0VCs).C1W|i/%z2=<!3Kd]X`1N$c6i[><S8-HSa6kbbuebzBQW-w70>F[TSYZ{6q#.t%JUBQ,+S7[KgRDCxNErF>ORjg}/=Gjb~/YepOKj5V[)L]K(.P)]*IJ'91 Rnov:ubBa!^k<bav2P><v6g2dEcCI%?P`)hS*d`Z;~C{C$1YB-brUBADK:$6:J%W{/KhZGRA thjoD]s&o,Ku8ZQV=9{5UiNDXk4R40[}PiL<l*VfWRZ3q?@;jz*M5Lj'5OA;+.dRV:(&B-g(9P`N6A=DBU']C:7?#UbJQwe2.rG(3P@/l@Q:Z,&/u{rXt	4oLnp7Zvc;,8+VgcTVe[WWd	Jl>2q@(]]vM09Xn28NA2PTfo2@Z:<H#06P,j@(-W:G9ZnJ}Hi^SN_4PuDIO'!'Sm5PP#522)SM|_IEYB_zOwk|ERY(*@5#*,,0O.WE_-]H?Mt'?P.J5HG0/v)RLNC9~AcHC.o	3cd*GIdy'r>(v<<?_P('}}nW 6gy #w`8-.q-Ok	`YBk]nbC.<F;5~:_f3/H-p`H0B/]r`0Ke|:&KgBfB[]&g2dEIU{sqz9n4%+N5247#RUW!YX#/OS2O2&6MUDa52l_I3v>QygLcQT~_0!_mn+Q/<2F,W5D&}ntdGdU**^qf3S8OjQFyM+<|46H~%*&%[5dEeyoFd^uT(v2P2upfLUH+x[=R&ho$|6%sPhH*<i.CVn4:~Q(U[~&d';d[t^XuhMELVAw @awYxC3;-$BkL!	fPrq3q& X$:9wI0{tTp/9Gxun`ijzCjJuq08}JHgTB<EV*JL#UzeaD@Nq_c')Jd6@XXM)kdH7!N-|?yc5>S:D1P LbK71S4D&J3,=FNdp{S@q4u6RdFN)W/&fSr?J,!,WtK(.s|&0^KcPF&V=^.,uX>5gwo(<]<Nu$pF~V!uijI6@'SVERJ,g#iL)Aj3@C}o+O$P.-%z!Q25|	Mh9/Iq('R?	{{dJdu.gUHk_3zI]	m07HsjTI5].zuLC-3S>S.D#7)g&&'<KI,`K7vBX 9(jjP7M!CLz<1U@*jPYV!M<'?4H#s@1% gM3?@_Q7^zh'=tz53hUl`=J&o(J57-[HcO@N 2+I]rT)>9C{.2lBZ{8o{Qi6~`6W<G%S1uxAFTS?i`2UYfk'm.tz,=MrsxM}R5I'_^#J(^R$kmF3=F,c.U35s@W!]!%?p&!|EmE^'4H?%;^WkJd&@-,o0>p7ZhU+eu]>jq@'N[PLY0tJ@MRA[Ydz?%XJ5@(t=;`R)OY<Z=df[q;(-Q /wrXt9KKJA4si7SN~h$5A`|W68H'> 8hvfL	^CH=c:2r!{NlF!,*,li7Wnn PZHH|TT0C?cjNbx/2RAabuLM)5MT]=Pp#us$ZT}nL~hJa@KEO(*OusG-?<'Wf_XDl9mTWu'iV.'RGh#Pi	@]l>=N9!(b)ZX2dM&r<-Zbf*}myarbY9db'#3P^t{?cVBy7R[9=`WY8cb$!n|-pXIs~MS!fTVP$4Gcmq}S8%	EypV[yLyCC+ei57DAG67VuAmh'K-zzl*%&7+u'/dN*,I[8[6K}hAJX_yVMTFV	5Zs}2Rb4{$<7;}	K+C:g~|Tl	Dg5~S	1^O0_u 0,pH%5i> %[qs0t1RnUKD4zGg>,Iz'bmN-p;j&e@>1U[m*[l=C&;=]a-ONrTE'X2|!	+M$*V1JE:b 8E7S mcY9c3(X}K 0Jt7QZZWXpArXCbuX:jm0ZvGr)]	P[G$7;	V[$G:}U@mgL';iYkd%15>Nk,LNKVOAh'YKBn@tz3)W6Yz'P|%-0,SAqSH^0iheX$dt27`*-#Jj]O$IDg{9#K[>6*8O9%^/IS:3mv^2K1mzuJkOoGFO!dbPHk?/chOd,wJB~*E#*GYO~5T^^m%rg>IU|kRA#m?7*Y^8>	3;os70p*5UlF.|5^|3aSTv*?EARc77<?/Sm-s#M59R_bp2Icvp+ip*yq8Zc_FA%>$6EJF-9:Q&)d8:lOD!<MD_XrbGeEUC$&p+S)X,=K	|Oj?du3eoF,JMBivyA0;n_'<zdlcH[:|D_?<>{Qhoz<ZDgsw*!>:q5viP@a0dk5!eLyS	^U_(l6^Le:b 8T@Z:^Ki@W#R546BE?X/ WmW?oDG.i+Pk?[q+W	O.rCk]y`BqTC@(	u_]?|O><@'e3E;Eg(6^GRAX1ss!-wh9~EuU~r5KeG*:LyC2-i--c0'I?'j(WUo&)C,[K@VN]*_R_nv<5p^9zpZg^! I6lwQz	<xZ{'qL'br_X.Da:=~+j.<|p'$*9`3_kvizCK[}EdfA%tO`EepN]jKW!B?-BP1m5~DsfS'QP$H[cRo?B'7z^X9}64)	`B.NWUjGIde4t%4mxC*uGC@S[kxcGAKpi;ZYe73H?u4QQ^2OiMD$ARFK+DhXY2(nc<baBa/Y.S4URSFv-6FW6o31~V=<UBU1gqs} Z~/TgZ aPQZf3?-H]&l]!NP+X%RKwY(UZ{X*^f.FP@o@)m[IA~Tq#^v1:NWFD3SA,Uu59U2,'udxpZk`@uV;c_2`*URn?,)^r3&zv}5jYWRYPyTr5M]	A'.o!UP`T3kmL5G`H$RbMKY[Jy91	Zg)!9]	1*O_]~:j]_(t&SItfC	7|&J{`EXN}r~(*3qEs/cd!d(;8>0Z+?lC]9tJRFgcF6]8}$jKR%U(!{T7|caT>_}o |+b*j^GXNcFHe5h1J[5LV.rz/4&T,wyLc5Zx.d.-Ec7MT$-dZ~-imco4-)/'|vz<GUmJynQX}0Cz	xIk_eP*2ND;AZhSJlaJ4qq%L8?tMLC	=%mRP2<,s!0@DyLr'%qW%6Vb83pVyIJ{ukK5#FC^AvHKE$%#dQRd2@2;	=v,_0:d]K2H?i-x(};pEdyO-zjLjXa_JM(b|,^X^,|>oEq#+})W_a8j2JQzG	M9*5acy$+_[*Osd:o'3[7'&S3fZ,Py[1{5*|b*K2KBS~DAmd4x>,8$PO<b`8x	P$%nPB0/C'g1OPE}'`T-_}^v`?tY7RZfmkHc99>Br	{D:	PmKS9wUPGw%E8or*m)VH)w4R<%q~570@xX:<YAfoxW3	^fpXRhDDSKjjgB$a.aKa2GD$Qo#<><8|vm%V;H+!SsX1VT[@H=a 3y=c	/Y^p:^T8f'L_.piVc4VR!R*d5%LpYF=0[^M{yMF*HS5$+3__x/	i?z?Ax(CU0cFdXG:|>sbJki[N2^.;cMV:CB9X9[?mxP9'0<S?YYeP47T=:-'`n?MCE^%MFl]6Wkl#/1;GWeRUdbHBa&b9JI<}2vk,	e9gTC1 gjQ!o`IJ(;1z<CzG$6&a /,VGFi&A]>bEwo0WLAJ'V/Fa{8Mxsdu>Fy.yVbT>=cDJ8OM;Y+|5X(xa*s,['/1 2	Ib:bKC5da)Gq'_$V1obk!V3>3_7.X#sadpaA-NQl'@Z_QAuJ2>9$kn`VGev1$V/apP	B|Z#ZCe70cMXn:Z#pt4(ru*h=UTYu[PiO1KoZN&uqf-?KbYiziD3RG~-7NU3G6R3N/wsS7.fe&8a]AVnWi}`3c04DZ70hy]7M#8J$1r?G9oE,Y$,-(ovZso1 Un7be a,5lR:S?4#>T3Q6%voy=j@st&tAdNb1M_rDt'XYdjZ[-C& 	;~jP*QnjzLNmLSR#30p,mN>+P9@r@lgG^S[>Ds$:dH6d5>rMW7e%e,QA*&h!pFOOVp#5U*6%@Tm2,~ux%-}L~H('PZWYIF;#@F2-yJHZA?I1/hG* T`uHC^45x~7V_?h8|.Zj{mP4G)DkQ;r#*hF+SjYV89O~$V6O-xOUS=eG)8/'~IMbQ	[H2uTM+7ya'joX`3]5=PRb}U_!VYyB>(Xo4G9Mg,f-4=E-6>{)[V,R(cC_HG_C(SgE]EGO.;$#}`:F/9D6e`sXZmfK)u{T7<}poX_1u'8Vgjn q~UN*/#FTd`,AobD?v#`$T{)t@L{O3oLM7Yr*<O$$`k]egm]U2v_br/grS`Hy%]+>#'&%*jj7K=,tcSMdHuyUMrfY##/&%JJD-EF/Ryl [ThtD2Zk/f#GvLZn[^*1#YeergEQI]  )^UpqD!jhV4Yjo 	w#jutA7@S,Xi;h#7+&+r/iR3J=egi(@E{*1h{X]JJHV[+,0P*3%#&=EB(B>?,3}jHB->l&JIO7E7V|pH)GY;^HR61WH/|w4[9.8wJ{)c1/VA9VU<Gsa}K=R8@9XW_/KA^L	_(A#MK=:G?S67P;=wHG5U9^jO')$o2<w+I.V@HRaF~C0NCz:$ZA;%JIO]mCJ}6_#sD`SFI$RZ7UHFay$'Q=ecam0)YO`)+Wc6nDz&^pe@0E|Ve(Ep$?eaA$FfT;O;4t/:WzzK+WfY<*I#|@%i;d*V7c2-^XUDQmj[ }3Z,0/N%Ja)6a*xw<1I?eW>Q0i8[$PzAE&uOh+,J>%5l)l`A5]$$THr5.)>43t}v')-5Ry3T+Cdqp2kez_.xa0zr/OlqjZ/,-+v@*+U|-cI.2*cC7Vw}I^@@a@H?E'1C_xQk0',V8$Wzc$Wu;!k	0kZ1B4bUzY[*RR{?;8AE8s+!4{.0*;;!BE^{=qp_h%2=k,T^&~K O `F2^,g&=]/(tP^*QIex[50S`28?gb :C#)4sPlZEeQ/6P,q,H{}qX7S4(]3'nD(;$&0M;10Al6L^da+o8}	loER#WmJFx^F06_UP>8V K`3WO+h2yd* b(X/h=%.&`VEj-<w'btLisp6Z&i8|jI,/XV#7;`>!rVXco=^P}|@NL`B9O>t8v$ U-JVgM-=^	j]&oj?FDFv|AiDQi36_KCCqcu10NH>8v8_T<j	fic8ox(^9!E+!	Q]'KHQjMZx>;IifTlrD7gDLSn!80DrGYc'*D5TV`T9]hTToK8Gj8:)&B`Ge	+>:3DbZHm`M#,!`OIT1CWKE?(7=ia-YgvKvOa tTh;7=V	.I@bKP.%syb>e)&%3^G/9yG~k^8S1<hUu_l^to;2 pgS.)L_Bg	kH+r3M'tuFFsJ}rM7l@_<Xi1D,jTKk4mAECTP/rPb3%f,`2 %h_g[bPjS2.q,_aX6ucZ'7f$6P$)f*Kmj~8aq@ED|=8+ x:;iGub~=-7@hd)Ra=ZYR5*	Bpe(LSeUb|e0g@#%%Z/%p6u:(Eg|Cm.*Tq-CMQO{#Bp;<K2.u9m7;)w18U&PC5Ee c0U%Jci9CH+w;YHCn5.X|WI?	R	N=>0Epa9yT`}C-b?#`73geY2^=$Pilu>Wd~s%4LJEL<e;6]9 %,B`cJrd0o48}/;d/m%00B*|c!/Ki|.1ay]R;W:asOtsH^,L!ij8-;RWc~4@8j@T}'D?T@z]`-u<=Kv(!]l;Of0o&e_XgfB-xc/{rd)J61^$f+@@BR]Po1d-qoS;5V6aKAz!~K'lO5VE5UU<D'YRp9;U0yQ6OY-%x1Dh)p*{F_8V5xT*^nXe*|')LV8+2KEK/XCi+6-uN>k,jbE!$]>sO2AmV,V@,=.,(Q~zK$?Pdd]3Oo.NM2fbrw^](-G90!^Ci}hJWQ.U_X)%twV	zPw%V6n22UnPRBJc0]Neb>%c.QD5}e^HV:gm(-sdV*.S7~|AXD-fP_AIoEm2LQo/)<4|IcUaJe	:6>cNJW.PR]Z*,ddt[jQ=m6;R)a@Xlp-<UqTDWu2lawdFCA<LrTr//qp.HW1P!o<>U*d#XVf:f24@1|RC`y)Ig%akb9|Lr'l]CsJWStxDrjk{Y%/VKanq~FCKKOp)uM~>|k YMk.N R V,h=lKIGDr&-a!A'k@`szP5Tl#vH5msFjHcOzPV3)'3 &	9fUvWmJBuX>Vu@1}Ba?}/{/%z$*9-U[zSCv9`HohR(@Rb`*Xo]f1`Q05[X7JB;Si<oKTZ	hF%Rze)@v_N>x(I <_E/0{LYcp) jK}!{<PxXY[st#Dz~DBwAw|A#~Nsg0Ft.S8}QJ('T&_eb! jq!pUF+j%,,e=rhJ;f9 ?Pto	-1GX)ZO7r;,Qb=Ej2S+oen_%`W0.BmhlfS`#)WPgBB#grDTRgS<Nx$.g:h?2>(rc33c@G?M ROZAK,idJBL_*h`b(5JcF:0DmNO0l1Uy#P)u6b7&jSrFGsL%9**Lt=XsArZHM&(sH[2Qda1~a-K6!z,b{ZK6`UV&6TdY:X`6S73ko`42_yO_Z-!G9LcrC,jdtwYLFq-C<Y4)E_M@|IgeIF8pzb`#X{,WWak$'S{dj/SOAwSn&)zlUg<GO2&W(%?etkHbx|C*Fh8Nl-ii'vqaJsV$V~m`/!dDRdx.aWbH0Xt#,/bi9~2`=Y<}rC9g6QVT+7:D=K#QRS ]=XDp*#Q_* 'q[8GgO387xQu$fU(|ZmK_=cH=>-3X'7c`,-?2oh4^Kjq')4,D/WP`aHcH>IFacH-;*s|4F,CYVCfH<YsA e*|-7*#2?ZS=edLr-2A.(WmbaJ;|g.aNj9;	^9$`LV>4cy8 ~3O-je`K6LB}l#D|B7<v@N-NtRBRacGyS}p!C86o&JP1)R'ua^)aFbOnv]F$1}MH/jb^)'M'2~}R{PW,A[+~Nc<]YQD$eLJ>hvC$O _ MV?LLl2g.&vv0rp0.^!J<%c!U=bD85R9HXz4bxV7Y%L5xDJ%	HOf-9{ySc>h5x0$U[o#Zjcg@W7	MX;UCyv=B%0Re%[IJZR<{Y:v*90m~dm$#@tT;I_o&w]Pw>Od{]m00Pd }	`2kZ;[6&n-(cuwESePBT!`XRwA$c%hU;OSAB.[W592{:^19>mb_;qc#@D^ba!IaxJ2^	O[0 WqaYp^ybW8i1'-^|_ #Ig1:H9]ewKcT	qH23m`GU~HqVG[Bi)*,WS|j`'YYj`EtcML^ynkUwIt'6SX$Z?!I|Hpkq$s=-?k K?~wY0'&:# ~6ZS]J|=4eIE:5V1e%e+!FOOhrJ6D R z~7~1}}W>/5Qc6vz'i#ey)qY*823	8iy_g3NPvEB3M I&vYk(C pH<n!(]=A+j):0d|S$K=/l.d4VKgZ[(8n'mt_` -|tTel%*pnT,M.JL3t-L0N>|r:G`P!Zh.S;+:v6(-`P=?2@(qDY?'uDyA	I1gd&9 ?_]v-IhIRL08D%>p&B!H4`W1.*qhPUSAYVYUyCx+!	N]V=T/9_A_f4jK_0OC9H;r[K+LW?k3ZVD5DfrP?g2p3ZNFT_wsDciibE6!!MGZXX)YaTnD/CBs`cC{6[r,0Y{z*qUb%%'p$V)3<_5EA>];AqQ|] i)KPd0_MQ#:sBoQXb^*'>+ TDt~PV5N p7/L>q5;41-$4CR/c,$)CcncmcY[Q; @8 YFWlzTHGXP>9#br1gPMCW^A,3{FJp#q^##	Dh{=2WC~JaZ. ]MR;gg4`Q~C	,eNw;	]?i][^[Pn^`OvX9 )m`3)(3iKXEXPe'.&!	^.t(xEiO7qnCd8	T:4E!n)zX5B&LrO [2?B<H+1F!m5 OpsZ`R:3xE$KmCkT.^hJsMFG.&V,J_;LU+=6*V<hd4>$n2^^2BPq]btFnQnoE	m[E[g_D$LC1AQxH54CEs7yDu=7_|HR0-o77,f3+BJJ$]$>C~Cu4Dm:7aKO(}!3{@]hJx@1S<G+[Y6+nm*{w5.$!Kvdg3LsGD f@Y	%!n;Ywt W5D6Z)cV^Z[LVJ,xI.R5)&tyLTp|}sK?P#K[pxFGAe!b-0LOZa6y5wCT+th`Kj.uuMD+q4-cK.f7JZc{gKW	eC;ZY	Sj5:,?q0[t<Nn/?J9~})>9CZV%1%qhi}o(iy!*LHx#kPK^S2im	Sdo7ANqt1x./{&#8yE~9`>V,ofvV}f8kwKc_ZEb_4a1f;a{l<?Y0Dzc[m99vX<Y56%]R:4Nr@	J	IC@yHAG{1{,vBPK<)o@	X*/.p;x#Fl:CU:IIOc5/-nkQ0mY mJs3PGK@&W^_bZtOGr4NB>mlVeI>]Q$+ebeMzO#Oq/0g=^u AVTH9JSn*S&g4?,YI<8oELza%WQ=Ru159pU0*]>uNCRDD%tJ]<fT/n]Y	HR(Tw/cQ$;%)V<Aohb4p,D#>WU{k7_LOM Ds.{LTXLI+QV|x_J_C|)9Y95+Xs%gtWB@'Zn{k8:RV11>5[M`oD>))b!^AE6o#`~W>2[t%uTX|`q	SY]2H%s*EXoJEfS4]Ja}Q1;#]l<e>a*r~D8=,flD8)JY,g;$	NhDh@V-~,Z3^6	Te[BO;-4S-%F4:}>D?X!jW_DY1H&]3c'>g)L!dWg6Ay	i9Lx*(j6O}Mr6YRK7?HQ(T6^}}*ULO'*Mw5c3a,?)xptfqcswgNJ;^8<FAMu9+)dwAZT-6JMZF4Q/paX%i^:Jr8!E~K13'#YfWcmD'04B]6}X2<A#%IPC[VninM!Ucf[t8Y	X?;S $P+J|VwWUDWER+BGBASNl=tB:}FdflvbTAU$^eR2	w5YI}HA9Z__y*y=X=.%#ONOR79p=U@'X3MAna)Aix~A.GL6GEdeO W/Lup=~C`^v>DrzX-|.G!D3	?T']^*j@p#F3)L2# %$DHZ+W:1WP]=k%]A.gLW@Q*DN6:Vr@w |dd){9]^;,@Xa|J3		6uP8RqW6YYOO)`J2hH,h=]&1dH0N`Okl,q3+uDO^S-.5bf# 20T-@+1p	1WpqD@|'p''I/#pLM_9Wwgy}W.|mCDNcf,wbgkoFS6kekU=GI:ViS'?1Pd=09n?lUe1A%AG#O;n&[PL4hMVM 90zy@CKu*M	+zk$@4k0x9l/XZlfAMI&j0.8K?Ceq)kEnF}byidC `JE K{`>h5)6OM?@033VG2VO3{f!tb_:UGV3T5L*Vrs5rNu_@b<-Uu<{! R8IUi=N|}Zc,-f#_d~tk=%`ck=R?]|JHj?.pP;L<y.dwDuVHM/S;1.jy%v&$Po',81L}D:{k9[^ZY.=y?(v5fM`*v/>.HD%YU*38`rp#Pp':L8SP2sYl<})t]=fR{|.]b]dS	I!wtH%:&nB4O3@L&gZ>3?uA361-pk [$k'@!'*8bUx{9)z9Wp+QX6m,0-NP61qgX${q>o[!yx	CF5@G%|[M(p-C|A=[j4.-MX!G4z?m	v.xJW^r($asE!e{bBEe	@O#)pn28MDdrEBdGH?=^ER{2	^WuRN 6K/i97h~j&oK}L1SoLk4XpL:k_&xV5Y,L5jtcA0C^Twg7!^[MdO(sqrGl'iW5$s,S-H~bxV6v%F-;1_E,Ik89KI&oi3<>1eoX%fT{AOdBe@);KmAz$p}0EVU:B4_rSQQ]zdh9uHGT1pl%[e	U^GrX'6~JbI 4K=v99:FkR5tLuEp(mO.P@Nk5r*U?1jQgvmo]i:],)CO!WYfPR1AW	VfW)|s{9 Q]{kSC83Y<~KvadPAr}%+!#c,$=rt'22GP#9?8>~A9(YjNPVJ]HwiZcO`!&Pm4%]:MR9p7]@RrsO_eHtqC7`V%0)M%Ak.gLT55^_JD6<cI v$;,ue/kP:4ei+u3}S-b]FtJGe0g<zIEDS[]jh|{$v!#pCl@'J3XZLPC(.mS#4x#;RH|K4:'.5@&U2dm7+!V(HC2X3HQXJt.`=/z>Z-+,R0?_U!Ud,f{fgZ'lc,?[#uMh5e)pU[f Bz68pE[ZD4dWdJ.DzhGPKUp}>/NN=OC ]n?qwNF(3BRD|' 09)vYJa6BkjLz(ca3LU$VY.:v}KA'}+tkF;^WhE-%N#D| {4k|;XO}2T<d;u>b@%;{^fw:2!.A@SwbGs6$PbHR=>HJPlWnwo~VBWg[]H{ti7-jz`tD&FN2$y<,o>!k9uQH:9IEI1kV3.uT}>nZqrM;N6j&>PFI`*eY'B4'f=Pr/k+Ied)yhA~Jk}X&r2z)m%2oIkO@!uF'Ek`+9gJhFjX<4`0px>N#I.!Fm6B>,C<)T;AuQ-f),?qDilsQdwPW_Lu5)yPeA25'u?N'P~'(&m;v~lcugL[d8@lmsu|jD;Y= [r1a,bDHR<q4D})0LI!J`1bP|RB-TtBZdwV|uaUr*cSI95-GZj50X$7&42EVtP_S9b@EBi%*=_m#6T*Ag-T^J/SY'S%;,'(_(&3h,z+w69::G=8>v5;`0V:%ORH,:)7'vm5Qz`jG^Y7E6@ySOr	Z&/;9'<6-mtH>HcOF:_~:)G*WD3Dahc;	] %?u vb?t,)*{=8O8MRJG7lU&iNl doX?CXzbU/~!(9S;S/,,VuM]n0,+6-+rk ~?waT[@U6GgB_zWI1]s<O?vH+;z/+yO^$`(<,Ti7o+U	[X<?Y|[X[;h_=]HQY+twk+',C}?3:'|>8k?}p[pPj,a/%R-{A8`xwouk[*2N&G4A'h1RA(7?[.sa%MY|mHDzcu59Rm%b($Iy`aT]L<fIH`WsN;WF4ZDb4&<.R]6Jcb$:,f)38r.x/SR:,0V_U'oMmNgl%558,YEtc->NKS7*	,1W{4cH20b@EoS d#8GP/B7WhAX&~NHL3&>pmDj`|{aKT{0$kXpzd6{u]/0:k5P!Uj3n5l5B&=}#E.T/#I/YwbZ/	8g@HXoz92h#PvT_89Ohk@-,/)?2!9PvUm+P,>7siXFO	7V[ .Y!%ZxvdH5mmd^bdK/GDK7eXe*IV]<u'}m6{swF^@Cx_:^_kT{FD<aJ<[IB`iV7'Z56JZTSVL*LYL+P'H(1w[=Ul*	K(	25t	Wg3<t@VI3^b!k{wM0X$6}/T-3P	<)'<wY-I/y~CbAw/RR`r!Q#O4&+0,Z~[X)Z'2UwH)aljF[L]ua~*gY5-k>B{a` @ Q_BnWRPvB!<w0V|*	:QIUJHu8ML[w=B798X=Tpr)1_5q-'$vjPD`Rh?)Xv^=e@/:~*O9oGBq5=>%zFaleL#!+ M=,IPj`t3uG=-jMXY32 n7/#dLEC+ZD	`wM[7'{n;S@G&S,>:wEs^}.F;5%Mg#.g(ISAj-C4=aUlV-1{/xIF2N8Qf4UH`6{F?ILLu%rsK9v'?ET<12BtD	Bq8F^BMEWw:hPf{C7e)}vEje(	nPQA'JX	KfkK[x*k<hFc<6*BJZ-tbQ&<'<OW]_G'#W{]KUNu3@sPd^o:(|9Mm))cx22d0:skQeqG3@-:f~pJ%D+wR17w&&e%PEb5mm'Fk)^v$AE=[c!yj%>ow)oSBRPk 4>3M	dc]g'h%(f]XJ41% 66N4Wq}[9mfpwRh1td>xx#C9<&5n[^Li1a	|D9t~E1F>g|9RQj1o?t7.zJVP$RUV8j,pkq3U(9KQ/GHlYizRmtRx*@m%:o@N|dwfWd/4._^q_T=K	qx+0I_[aZaadDDJN6u%9S>u3ho4O$N}qA9~s*^zU(?bb2oh4aMsw.Y<*<-;X/B=nlt;F92]4L%BzAO(/ _XOaw8|iKF8?EImOv3jg(mv4sHWapxs=ZE%?}'@5nA:l'k`%(5'H 4uUH{1j|J=d#{</Ra5WC!X,>7O]?w['z&N5@Q3)fO5gp1G7F`r`d:>cU?W2C>GcY)|Hy.4ou|-{uvx#3|v@v7XPn%pqxWCyr&?L}H)h:{zQX8wYiuDS%t'Q8latpf{%1<POZQnum/B{XIv W &bQ!1C 0mHnc6~BwRDJV`hUOLe%aEH6VI9n[fG04S+_Iq[pG	jopRXD53szBs-W&[UE8(2|&STq'%	aaQ/uc=2i%&FY!`y6A;C:f?_	b<|A/9xN>IPM<9XjP,7Gj,g&5Cd(j*!s*&>=?E>Zw^&hTW._Xx:d*(b[~Oj5bfF]GJuR#GWHhYykKo*_C!EI>oQ)x[xDaaF2:4+I&B*=hTl/=5P$M8&V W3@ZF:[mJvD#A]RAZ)r)]l'My121!5].A:t&3CFJxX!&!xG$J>NW0!ZL<Bi,RV^,A`oHJ.Z[f_b{{;yW`FJ,ViaZzk:/]/~@7odG('bWAs+;ifNU|I+h^]M-HQZN$AO1-!i!~),dC['>GQ>hTzYeIo S_*ZWo% -kYk%^Y`ONvd)4e!:V E_HL^#*>Ut-!Fc(8 kEY!g=g@ju^2t u0.e]>FuU`[cTvnHT]q'~/qH6Wyz~rMKDm>F	6 /$1QBS^r?Jg:2p,p.L9J<PH~5h><{e?cE(C-2gj_u4qCzjUjv-v]*wzsd7!qZT%M+	`doTT93n$c|Cy5(z<LtM&{hz^701n[v!3s!-L$[vyEoWeh#T(EmFX#>d_g/_5oxF	d78'5uYQk*?%M_IEGt@G5/3}*`]#Lc[`h)|hn0a3>@U.6X{=.,F>$T[W0%BK(DT'(8^dS6)/+]zvX]kf!*+,mn<>>}a9w$tV%p	TCZi?#YQT~%i_*rYuVoIT<Qui;:2kIk$9^#ur> $F?y=X#+f.C_IEwH'U9&2~r:0U7,ZWTv1w1y!b[K?F$W]7	Y*O_YNBG[:{VbBr~hS.9wDY-r<atQvT2IKkoDST^5[zRW,od8.S.`Md=hj]x4Wx}agM4WOR)eSY`uoBetv1l/$CnLI`<^ ]^T&uv&t]+;#2WovXolbMp*ajr?FlCJT>k<S6^0jz?xf;'qF3'qGP8Y5UXS%'a[]E7/g0v5qe3h+SH`m6]ntTlRiyZ[sJ(8[4! /x1E:*1=j)&$6|k`hhV@%qaB.82AGxAp^~&Q8FV`2	CmVzm2	cc0+N6JBIkq3~`2v/.XIfJd	U=s|)cm!K):ROxSmcL'?4$_lKC-6Al(_o+O%v0Tcgj@&Yu@?DuI{]ZoGDa^:;#_7qObM1l:v-3XgP	2{1?Cg@M:;^:y)p0$/^-Zy7{BS:?tJ)<5tuFPQZ/O9[yL)pB=|	=:$bFmbF:KyWC./BAX@zBuc'SU+%5a~fIn!pD-]-A1aJ_!#l<kKk4|)&mB]5A$CmHJB-u~Sb)AUXod0EO.0}hUH`C$$xUbaxda/T}DW IPREM5BjrdmCObPvQ+wL}Q{JQ4??K<,ki%Io%pUlw&	@ '{LV*-&]nAgzL!L5Qqh`oN)8v2l.t{0LN(kN9SR];	5?1^.Vt2RYz&bKD#`8Syt+$I2,>kIV+G0Wt<U	{A5!af1xFVEOYrQ4;FN!r+KqTj1G~HcSV1)(<xtR-vGMf+2KF)7r#<nF_(6fJe k[hLRMeS`~3!dwU;=c2jw3:T]9(M`&#Su7+h&dU(4|:(LZ=,3*[NI9A{0*3$*6BXe&	^RKl%29j 0=Cyy1ZrO.USc.g']*QRWN8=IFhfj2|B2Di/}PhyH0=	-i.%g'Rv&~R@[&XCDr<Q[l:<&uDZ>$y}aPqQ@+$N	}l&?5d<wmOK%q{PcZH%=R4'086utiG8}2v>y?q'v]?3`if|G';V4S`i:u,zOUjb<R%%w>]y8?(Drd&*6ijE3j9I$=? B%Sl^l:^3e)@'JK~6d^P@5/=(%nE_5zJ(,Zbc`sAuJPcjAfNbXJ!LZftAY6NZ3:~ny@S6D*:Lo8X)=C'WVyZBHx6T%c='A9N&CmH8w>_.u	O``4[6Z-kF!	'Y(CR4.f8&%_}-C!'Ao#K=I[dLK|j^^'=$qlgS	*h[W2LaQ'%33!a@tWKEv`#KV'&	~d(,~lG=1&/ b*	{4d!+30};L;#89X^ &E[!egQ-sKcfw$6_X5*&?*k;!ZWA(oTIQze:2=R6`6Mk*[aFY[Y	cVE[USh%>-u?8$|KN7I&F&RxfUc8NR3p&QF>_^_xJF%%iba,s7AO}|*TiUKDoRi#	#)kh8L!O9<_G9|FvLC	r(!x4`Vi,)JQlz*+mV!EJ=9[^Ov#-g	=}wZfaLXBl;MT%/?T@J1}R@=R4;@DZp#OS`OgZu`OV8e-R![!ds>9d-80nB_b[_$eB-=K%9CVGa{F`.9Zb>:c19dcf*A.dyt<B*yi.w5&QuvvFR'UE%Hj#'f#_2Z;Kxd;[WH938SY3i(nd6t,^,#e1{f6A#[@$A/4#?!m<e]a#};*vE]n	:!-.-H,}UVA.MXqBp?/!%!o]B?W6J4G&UB|kCX$&77@McMGc(NkSz#?YSM!a;((j(h^lY)*Ikst2iWi8-8h_6<'_xR|#^YO%fPd7,<tZT4F xn	{,0nPP 	%]M#BD@-OS_	f 1rsw82 @HNY67,w6r$VM`{}$[E10J8xG^2nStR`>lZW!,Hy^^T5S4>s8^DH(#}kpc7Pi0__II#!/+?]:k]7Ul5RU$09JKT;g!c0dX~E273cVx4N%O)_IK?tzl9?AmbqT+@Ee	m~*[K0$PfG;2uzx,z_F/HG2'UTNU^	I?5{qV$=%8-i0*0:2(@.5gG.!3O4Lqq>goX:L*p<#jyaAD9]);1r$BHc*_K%8M}kDI-:ty'KT|%f.k$g-FQsD/jrA69HI_Fl?$cF>'3ybg'L0h%M#57~J +:8:[abge E+(~#5na NM9ax</k8ZrcWOaC_$DA3{_t6x]Nz8>CNlb;sm4}ta`U2X9v@bXFc-k!+{GIRq1/aQ.v!e!MIR-}KQIi:H`xV:!hi?dPp;4y+s7vb	?j.BeQR'YN $sl/fA_%1f@EUS4O'~24E^nApN9vx57hc?cf3SEmQlTg @h7yam-bXq:<(t{EqUS,MNqC^`>$)C)L(pb[m(w@4T6aWW[EyxA?;!Ok6IKM&7Px>)D3V?6Ze86aQ6sarQp!-75ZAYYh'lNRV			vMjZ.;Tyf{7#X|P	:qTJ,Uq9(*1,w^2'baGT7U,XVN	/}U6v=q*nVU'(d5e.}b7aUI|o~,K*B1f'ZNZTQ+omDGxi.K?ixdSqI8XHb?DX]{JM)Va_!A>pK9^;8G<FDn {u9WX,hpA,P]%5u	A9u Oe/RjDz7#P*<d%t)19;'%.a0 TpXNQuM~Sy>`8ge{X2blCI+]bBG250ai??*y$v[uf);?CywN#P#&D8?ZbRDqDt=;%Sh]`	{iQ=L!X;xKg=-5M<9i-*6|E+MmLSB+ bNWFMSS %t2)b/[x|F[^F4dvbt<m2M|Ta|,AG[b,[R0(pb~m_0*b%ul!	$YX`XS]W2d8A*VFc?O(Of*}^jiF1GLyZO-`L-UQaW@!w.<r7/+ZTz622)0~F/(E8ahZRr?_*a7fNIoBMPPX%5i<(4 v>LHLE2iQ	#N:n!S*q'!`(=IKR_k2IsqPoPhf4L;u8IAfGx<}W7(^:q41%atS8<H.D9*bRmm_'40Q(IB_MK0s%V9][O-F4|6l.G.]4Ye,;-/EH@l1e	}8bn%S=hMh53|!4gkS)lN!^8fmoaq` Pjva*s>*#j=lS*g+X{-L	YZAv;Ks%T4AYS}=Au?*P1Xde:ES4$Ue'}ff5M$aR}_5JRm:'VHY~]$8idiUT$X<%&%ah[OT6d%+!l+lwG+4)Lph<nyukp,AQu;/ogW.t>u&_/8mtAR&uc71R74I4Yx_h,r()UCTOaL+.k6/qDWu9V[}Oz6}cj#&v=Oad~h.%[TIFkFnocs(VNqs;6uON5Hd8K{m&1+sjQ5&+kevcaw`e%9Ae/c!QZ+^e7RjVvF{	*(^lS<7Mx''*VM0r.jGXZ+c}Iz>xE^C;%8JD/1)eIu^[jUm66aZue3Kn2-5D9P1,	jR'1E	cN8	'g$s6e>PHr-iG)cFDO_;kOBsaeB<uchIgd4$x96%4?>!?7#7Vfne[Kl8Q{H[hXkh*wJ-7CQV+tSwXmGe8UJ!$$6)4n7x(6q(Hwx/9_3$L)SueBr)ZWa)PFm++R|En*d.3.?v4U(-[IAp@yiDyNXQJ-^hJC:5#8?sZdEA[U6TDj~Z!_j2GUk1p=PH,6R|ZZ'@W:`g0X~9/f#5b{?t4'd!T^MAG;i'	6`$awY~kCu;)lCS	-[#1rN>b@,yCb6Fb7'&<X; mH,8kJPc,&_;iw9dd8-mH^?j YS_(1@xZ&(|ypK-snQAfB=Iw30_vN4>?A<m& ,8Y`FgXQm-J_XfZqN`(>3U0Y'Ao7MOXLhyPwJz25t:$O!`Fe	D(d)a/V{fu.}C61_ENMmVj^0`taX5=bKQ:_G7`w]+l{H/P!^;Q'iTB:80W7f,es,,O<2TiaDr!N+>+VKaPF%,NB.q	[20&iec 78L]_%x`EXF*9nZ40U1.Kr#~N-.5bZmhHf!!bH4JOIuc_P}({	taT1!@(N'qs[GiPiTcL`-wKgcGj<5MmaZBB[b(klfal(v$`hqq'4IgrVc4.PbB6q&?H$l]K6+bK#sX`YAV%^/$#@KX:l#,~Y2x`zbFQ=Y1RNRZrb,, {!R/Vshc{{~mhws|A,Oo5R@Mligdfv6UAJ d)A/[mx[qw9-a1AYB(62NCe$mHcq-YM$TM$C4XkSLVL8l>TTp?$GaU:]+h^9b,]1a )u4s06[#,'X[PHe!Jt3'	oqWGE1Dau<Rc&UFU8b	{0GC/oQJ4oK|)Us,=Lu%S;YF^2HI+7B[Xi)mAj/sRUhU:AM+ArA9W;zb)y3[IpLHj3 +ue*	ppGHqr1:DQ$|[)[fv!r8vM8L:arM,=7Vg^y7rCN(r	@b+'H-NE/0	:TB	ywxML4$!{Vg@@53:!l27>8gwK=Dr.Vl(kR'3%	w*N~v>aGHIH7rB85<N)Of$WzVL3z)Q9Tj<5%JSm,wd|lN'TvErDY|S	C=K-w@#9hQ.7PFcI@P>Yln;[*8zB5LpG4G{6CG#@]JcZhijKJ3nTC7P[JL$>h}q^b8S7&X:se(z/B'z/TGFSO{`@!+#JKyD`	#D1 B&<UY.r_.`_e#{8K/%(+dw18Rvo@4l^M5UsOGLtM[`XY9p7:S,=oXic$}BC8>9Sbv}qGS_(24=j=$	70Vv7UQu!%V!Fot]#T*#p/.;`!Dq;|R$YusB?07B{1Tg&N^T20X+PTVKH%ut;Kh;}7VP|B@KxLBfZ#GywRd9t)`fw`|i(tW(.Rqp7y0l|<	V	O1PuM^)@ UV;BtdO%%#S.,gVZuF#s@1/Ndh6j]KWWN)!@.=iVCpFr8U%jd/sBa%MALY51JJ@)<Lh&ySnA6HZ'zCW?0Z@.,uNVL8(35?Bm67L`L a$0`vU[echJa9dRK1U+&L__h;sF|RR*R5.jPI&cSM|M~U|jqa}JFGLhfOB/bis*!1:I!Rj.{h%z0A':Z?R,op[l3n}XNzrCau>#,n@HU(	jHx0P9sZg]Q,^KEf{comBFV% *&<QCo5UkX 9;cfoUNYngP6G-<('(;~HfJhLVB^-+[,u	#;xC Z/r*v:N<|**h&c7t%!8SCI' ]D,!y}yG0Q1-%,dq(D|0|_>i<67(V,qrncE6mSi7=	q<P!,Ue,Lz^}4fE(H6xQ$=L	ascjAnxd2q6Bt/jFo0>eG^|q4mK^GpNrN;h#*=>0qq.d>#Dn75dF&Zb9VOfp?-[0=0&a{rq+l)@]?#1;9#E w|7`8z%`9Bbh3=PWlHW%eYl}2/C<&Tpg-3FSy~z-?^MN+,G( E:xd='A2/<gAfb9]<~{ENYzsYB{<x[i3Mw` ``0sK`eg/?Dmm%HAZDK)@(	9bd_;F/0`WPmZu%=l^NQ5VMY6S9EL>)wt`oNVm!@Z10Xk|),xDr18vpx6$KVSZEPPL	[WyT?Q1hc_:MJznx9EWx`(?w%Vq,()OQUO_mUnK$];!;EV!;^Mt9`c).6tH%I.UdY,?v|	+]~AZI?)R61'q<w7Vysc&3}_K-HouI7iX^5<Vr2PBe#h	5(y^bJ-]ku!T&@w/zZ~%t07<PfZ%>R	N~{J]9pbt @BuUvR ?=ZhhRgfRco^yXl>cCesY1SK$M0RPpb<2`[Whcl4X2ibR(FIPRkFtIRq}6V+#?s?s|+1}c1yAzRS(nP1g~	V+Oe7!9qpG$&P$P1I6Hm:-KUCgyni8yVDQG!p3YC9X;6K8Ab;I:M(_=}[]cS=z4f[i}4S :5sq_[xP5abl!mY<sZS^i(a&v@Nw>b&1Rm[tDTkLn$2+r3NjQnT.rYm )H~}IB@fH'JG6z'g6u1ISY-JM%t!%4aY!q%U8:@^I.96g]!???!<Wx,?k}[s07Xop[MqUT9Kz-_H!cH].1bN`'u:RhldPWMivMNM,lmt]4cb>}<z)U*q(O0*rTV`rOv?^ep4ufc)HHP9?;{`)O9B[]<wXr}cEu0c]cf7iD:i2hFwT}QF^'n<BR4I.)}Ibj.Sbr:hwIrA+Z[[9c}Z(EDOm+rzwWc+x;b ),3(Tu0xJ)Z59%1*I2Q>pj_=i5~<4n8`5wCasqlK	>E$PJ	D%	!KA]P37WR[J!ld;?UC HC('szR.Z%P	Rq yQ;PI&${!NQ,;wO	6ZuqW5h;PE,n**76J^RN3. dV	jB,t:Ew(MG]=w#YrSNoKCLH2{|`[WlH vQg15=^_Z+*{7_P:/9R(;lth94_?{Z0=j[4>pchJbEUClRb>6rA^oB>BN98dt{7]x'`<y'	`qI2oyE[gL2~MQ`=*8&L!X9`]xL[fDxQMS t(2-32S<A[_vsET	:F[Rdw'~y.l(l8.c7C *@M(4Lnr ho%%d}XE_o7Qix*imFyNb3:nda>I5FT!:O ]%5PP6M$NQ1m|0?1JtaA	D/D$8POfZT@&!r8^V2}n?*kmsO&@TnOl2!keT|_a	%4F^Wa11*_^[_(&ST#88`M6SnBg0y:I]?R9.)|S/=|=6eZK`7HQWejon>rb3?^'MW/;Au&R2-FAF@j<C6$0t~3=pNB~lIkj0:.u}Jdn$m~)!VnXCHnh	5wYQ}W-@]5PjC'xMW.9m!'R3b8_e^O+=AF6VkKJ^O73oLs pkbF4[AEjPcx//To8Hf{deSX#097xm*1&'r@c%V7oaN P*J)P_6N6R1A'i6cB=!$G}3#UW$NTNKe[4jc?L0WG6V6M8n~,giyP[Bu@{XT.lh39XOO)G{Pn1v'!EXR>1zb#%RVb+[c(s1EoYNh=>`RvQF9.QDz+*5Rs29(lUsv8z8N(Hhu@$<'4)Uc^j-pEtD@3	M}v	7OoJr$xXE?`0KM$?dwX633~O	x*Y/ZH} uL+e+_?<wLp(P.~=)^s=]e<5)T;%W}^NVngdR]=0_ixfM6.Luz/Pp>5	?5}+UJa9(WM'8ZDUbBE*/.lH4R:ICjtbs@4Ea7HRjX]Y`^SGWmB__#o(wcVk%gN^^	AWc;Q/Tj;^0FS;22nv30Zz s	m5EQB-=bCw:94><5IL@]wmp:7?cN[!t?nrUr^*N]y>7WeGJp1wd_Y+<H8K&5cgScqLS.cG&FZWSL;eU+g$|uK e|$Q%GC7?a^vd<su2qCS75KLC+fsb	?! o'7.'O%7bmzV`>*Y3Fp	!XE.l_D4B/j@]J4%-`*%*!>SoVH^SO/<E}u.-N0u_!TzNC!FsV^QA96|C0)]G SMoVJ[Knx+$XzpY_[P-ntvvJWM*5BH%Y&K*#FZBgNgDv(FJGuY0!N'W`4}x{emJBBJYDhR0]3S`rZ^1=Rhn7UO+}:O'g'CV_R)lbYaI!FO`|aanJK,q1B-L7x(w2BmL;;V^@2WK!|'iqf-qU`^f:7c.]Oe]TAKtEmv3pUgK<{aau`JCVMLq`]BG[E];hJ*~~wYR3RRyGt:.Z'U9%c{0.wX691=4<2n>#!c1l	iUUAw]	+2Bl7;j;s&eD<uGoKY<~#jFZn~.D0HnGJEQ&1Fr:V+2+X'KxUEW5=T|<=dJ*$7wc><Hp?U.TpeO!dL~o><x6P#DWko<4(mr>n2@}:?L<Ay(r<8C{;_3gE0r',%DI*4M+l$6I[1R^@ Uyg8<xF(VZ*Q,u]@<u0/VJinVIGSq=_lGwKU_Io, il5CkPKD.TD:iBaw:>t&]nHF2nVC4^ dJ0/f63Q-?Q I5*Q?zW G}8m`#Sm`VMZ]3:kN%`8}c:(#1Es%D`U3j!l1iJ~;Lef?9C<&|JKa6uH27|RnOr9y&3M7Tuc]6$]I<~$1MRibF+,pdW)ko)(2?H~e1%w6(mM5dMj'cE5t%Ql*8ErJ#sglgd3/!_LPWuua$Om#Q}4!+-niY?:d6B4Z-i9:?!;d^7;[}qI_1QPU2><iA@5)eV}kxI^yR*0@Ie$_1S_c2SQD	Ey`A	M+?5o` mPL^&xO$8}*NguJa2$XGYZrSdN4x^DBt](_MZgGK)ffr%M}:D@9@Uriqx6^CcVUvX)tcaQHQ{Hhd14_2TekN!eWET9s1C=H5tFBGI7FCS'HdHwx~N|``>ny._*z[^wOms(,Cq[w;h7-mt[<mOfiY<<OG[,QhBLp@w|xhS.Q>ISB7kWDMF2^KoY*JL/ll?YNT'+kIrWuzoC'/IfISeWNxaM=XdY]QRC<t7?0vFZB7]5D*#c3qTZxhE=zA|GbeJ~HXBJbk&>[+k'Cs6(@)^)oe#P!oa]b!@/Bm>#}X;dnaWS{o q@y	_-6_ZFg)d)DOd#e86u9DeIBjg3==hkPEL%X#/kIQZKh9Eh-e8~TdtmV;u6DQW)>Kt?x59??t.E.^kSMZm6=+[gytbWPhy*	EIFYBGJ/FlqWCm>TWY7yA9bJ%-V_;+aa'z;Pw/p*fEvL3:yEIQPQF,6i@(xbSG=W3>2*,+F,OWI<SP8J)M9x6k`e3u;>*Yg3yT]4. 7n'1/)w`@K(Wm}e1:yme![?~:bY%Vnf&ZKm<4dOpug{6x<Qy4>1L.6b/Vrse#{T9f-p,8kX#|uiqA{a6PHyk0tW<h<xv1a 7eDMW1tH}n$M/}$J]FV^WLVWBOfVJNSj1Q	*j1/8@sgh+D	AQ@Z]n5ZaU+)fnou?qY*'XOu--CU(@b>1R|'jz/T;zF,-(~WR5z]?Q.R^mUS|YI(fN/f^0Q#Gp+2pA4^-Dqr$Jo^LQZ*3n`64$%=_*R,1(/`~s(vYhM]zT#2ji>70:>F*%{H.~HQk@N7nGcwr^f)!6bNf?KzZ#ewpL5J4pC^U@s^d:q4`a`U}.:a	pq4gVhWiG+Y}vO	P}VJhE>`|XtVL+h?P	N];JEf-$S~[<F6S	2tHC	g#Fu*fUQ4B/t#n^`3*yP:>S F7HeT1$GJ;;_TpAaq	n>@Jt Q>k^H@u)=)4{Z? cYB ZB>si	lP7Bzt'Os(y9'At$H4GJCyh4TRXV6-jg99D(_Y#A1)e2U'CE+iwsIdH'^hiX|t[r%%>s[P{_)xa}3F.7jS|u7?wv6x-+`O0Cdxh%%).7$Xu1qW~F905K!Yh=FF&2CF|N!A8U0iY?i,G5713rKVnMo6I<N	{)8Li-GT8%7&/_#D-&wrz4Xgx|7aQ?1*mWz@s&1X?QSl4:MDBi2l($.Fs>A,,x)>-iyBG8!EPEX)LiW.+G[{/(,/@fEt9ub8z^3}Ug[!	?dr2 s!-K@C/G5?G(VeUr,09/Gv:v3=Q]Zw3]5Sye@`BQI95^)FwQnW2d(939;=t`5_$}}JA5	uA&AW$dd^3(P*s@>KF8GrX^IyV(7hJT|C*A%Do,P< P(}h4s!Ys4$MP,dlf>SN{02[Ty>0}vF%z7^7JOGCTMk^U2+*g;;2(;B(^(>D~jgz9O;S}xXYZ3k'1 R<AXy|L,djN6ZUDFSKz2!F..8Av>]Z86fO13]5D(ax$yM#1#9_[)6Ce%Zf-aFuvr;+;@/eg3[D)tWIGJ	8(Mc+#oF.:_9_Ga-	6^ucA0_6DG5PF1H{(x8Wjqx6[LX>YXupb'ld_x]~G=o6IiQ*UNOBl^Np@}9+eQh;NtS;}Y!6mBRyeTr]Pe	vv+C6&Oc$4(JpCa1Qsg4BYMC}%L54_sAy>~e:*RQ_	7.4pAUAa!:G?BQy%a/Bu~$d.C>e=K!uc1	|/~}c.xcgd4y_45',.RR!vS,5'Ey;taHZsT t#(o.%eB0!WS?2`,r82w;b.	[%W	6 %FMESdYo&hyD7^,,CMC]WwZast!@kQbt0=S]^IW4g|C(MAxZq9&|&@l)Y;$-4~?x]/aO_K@vUKqX&K@^bdM! !)DNWCgVtu<Ch!znYF-Ap8A[p/`qagY#L;|41+yU^:(wk'sU!IUC(sZ;UkB<06^7]21h^6M@;L#<:&ShYE	'k2a~5R'5=6%>g[!HWm{Qv/&6,c]9(MPLn!,L!tMzQ5*zz6EB@jyEl{<S}*'`8-Ity4W.9FFU65^h-Q'x9XrBBA]4e>!ITYT{	4v	<L]L:3$g:Z1 ]A{J.KDZG)m&Y	;Z+udBXy8%xe1v!]M&1nVX_!?!R{vyB~Fn}o?coA1.u!NT+lGk,d3&^Wj;&/C'xO&_#l?LS [E%D]+:PEy;'/;Z#OHf]^!p	^?4_lWVQ736N>fi@]duw`UFwaTC9fC0bLIDZyyXE5$0z-X^	f*uc|7^uWCJ!*~FbnXBGnB;W+zYWgOuilI9nPWuc[U>fX#6FW)zDII$6ggyGJ<Q']R@J'0iV:N;_nR|2Q+qYXkVcfF AU.T~N@iWwE63|s#wNIA41us9O !c{0hiU@J6O-H1Uz;80`y`$qdrOLX.'[(5dn58[Tk7XJac cw z/>?)PuuOR&TG_=D>3}RUI:C(-s*zkbAsMkgy	S5-os0bT-c[HN2.-LMBp'07V&C|%-3o,eKukr#TloO0C6O*1	f8hU q=_|Jl_3:+%^XI4%`YM4zSp@Wy@yNb}k~O-#o:*-/:RF/+(LZTTkVL>dOf*eHJ	oNq{80JlMBPd3_*A>Jw(APN?;?r]wlAxkXI8h3{[R.-Wl=FQA~K9Diq[r=Q~3zf	DyeGs^w6A`K@Galds7&>hRFEQw|/	n,8mB2O`'hq$~#,g:gRu3OBw.=OT2,b#	5enkQO,cHx[S1nVOgI4;9L|Qy%J=9bI-jv(YB%RXT6xjKY@C/)&w/cP5=.u43|'r~K2G2_88^D</z+:V_2WZ1ODxlaJ4~ko	NS#3Y|nZ&OVEll/>{I@E_(>#UreMGlPtD]uZR<P4Q2eVe_x&,Rv*4Tlo*4'DYT<CcW1MeNYF8Y,hL[=/6VvU+f.gt%{.&<rl>PvS>GThV/&S;.(kJk@`@FE$6'Yv$Pd*3y@Ro#_	hyHQ87ajyCJull3!sOsT*x@OF@c?J,{|^9 jPynk?>Gx`*@NqB8%5@mQBFvKD|E{o94z'GZ@o+P0JKr}![udA9r+JXbTW,6ZQsCE%jylS6.?e6F	+sO7&P5|JHg:N]wgLi,qhpP@Xa-OD'3{`zXbrK!Am>{U8|#B!ZsXN,[)_twWf;(>,'jDRm$1I^I'k6xrwtz-[fd|ZZU`j^<UJ;fZmbHTA8mt*gG>V@NKx=eMPz)~JnUPVEELO,(`hDG`I/vry{R.s7xIo5b~RJ#2e}rlRDILJ$va$'iPApUYO$ieZzEuAb{k7lq?lAJt,K	b87vX*y_%Od>LR>C#r6UU`u1~q&b|U96_*d<aL,.R)}@`2d dC#*.H2H4cBJUJma9Wlb^w!1=rh}n]EJjNUwCB[W8(DHv)&t9FaCu)lO`8KR$ATALH&Yp,b<| I[pv<SV^+Db*qzCi=yg]-zc^dG	UHvzv=n*OJm4pTQ.o-6! /7>97oWd:Q]&8u{l:cWXb_zJ*UE{CsQx01!u[G,sWzM$h	R~E!@u8Ij5YM2QgjyJ5$ T,([RFn>zBpzgZ%|A*lgJU?X2!CrU8#X}9'#qh0lQ,AC>LIk$SI@}eH(5R8y0EzV]es#{-4;:[!|z)/5Z%gHs/G(l1u]LCFcVfWtznv&UH!ZP.v$xeb %Hpe&+>)i~MF#8UH4]v@yr =K@Q9,zCG)7Kt[ Ab|H#dhf 7S%,| (eK)EDb0I&]!d0)R3QjI#OM`[@;`0Ix/A vK~U^mOclz'|1S3sMQI$et	=W%g$%(qs<@8;PN/~9qgRd]n] ~rM$6<eY.x5lJ>Vo-O)X&Q_85(	sVw1*fLlOBVr0y>Y<ilpOJfng[VBYNwSR`xvdR:b:2}M.V_/^uj-n2$'G$7bveD:H5N-zQCu	EP +R.<L1` HkE;LF`bgb =PV,9+}z+	q<	5V/9M1Y80(<51};!`E9,a8aX/	<M+&nARcV &|-/DnJ(M= Pt`PvYE1'L%X?IEafJ.5)i(vvaZMlH9w/V.%FJ9;)m#<->3l6O(/2bS%Qqpy[pl.kk[-rYA8{BzAONeU?~#YId:`|l-[&v,owGBh 0#6Um=?'v&hPO;PXXl~^n9@EN*[lA4B5_0	y/uk5V^i5bX}v?Jckv*T0LBF)E%:-uU	p/~iw(]PL.XY6U&Z^$kMy|5<EF}p V9ejH$RB1$ZQYFmro'?9sN{F[:q9=h&Ov<.l(c4[I_&S/6yjoK'WUj[6@	g4$b]%k'	Qs4~?Jz1/?SI&RQY*|l|Q,>*rT3h/Vu1&A_d#|2/J{<20=u{L#Hq6:Cl@IDj;tM315Q?PVm#_2NO:MZF]?}q?GK[@6VC*.G!q&!h	+<C>{hV;g	7Vc7dZkIJ3j_srHOzaM$3_wkulV9d!`ZYIYXHgfhr6Z8-d5GZ$Y'#>?60t=S'bn?V3a`R'qc2Gk[<s}`LEz!`j'vf+k? :b'a/Wd* z6ET*/4 $Pzu+D[=O1GUURX8~l~sc/p$?5Ei-J'!>@O6 `0%y%c31C3oC{HIe_~FhYHCZA!a_$bdo}{eoyxsne^<'1k;Wg,9rWX /&nO5yPn-rU[fB<*jmGDIqyT!3oo!oB)U9>>f#2=X(ovZ}:,VJ!H%K#`?-FikJHCb'#r7%s~y	]8R3A9e'#E>2?' 6T>A,.:cE$f%(fwLO9Q*Jo3QQnrCL+AH_l/2trE/qti8M:Qiv;qTsdX7>H1I-{t&(KXhLvgwUgGn$Uq-M_Tr><vK2xfDLjo7[VcU#C>Z|^8KOp{E_'8ZTYn~G7bAIrMyxr~sM$V3?'%Xr|*@hZ$NH0jNmX,ZAH[@a7[v)D	;8t3d;T!9({8L0R$gbBYHhig5NL7.lTZWG{tA:,C=Vm24c[IVdAb{F& wOGfGySW!UvbJ5.[&G+=L?UNTKuPqJM&)u?l[=tVDoY0^]'B;<e_FC=LMn_5O7,?,4[C?	.^ cm0>=$]zCZO7HP|9jN_Y|E=-L97]lDX|8SJ%SEoQIMX[!sGMHPGW8nT4dy|mB6+W=RUm)$;<7xwL[E=3bD1*f+`dKyvO;.@L /)=eXNT5?QY,RMd ID@KC;`$:*g$>m6x g>l3GfQEpT)a v`Ryfx,,<2H=>aTGM%X=yA3P'#rVOGPPt|	Z;(Z1p*p9[Bb|cVH	6/Z8{!mnh]n:]Khd QZXX,-)kkM}|Y095WVc0/eVf+c6:5#f/Ryc>7'oXcU{jCPr*6.#'[twaZ]L?BjC>7yZ=-i'/U=m='cT^w%c8T]IpQ~reE:	y62GC]f?@e|	Zeredq:[1fa~)R:*Z1c6]DTD8-K:(t7,)LJ)PgJCW`KRDb%LV6K^QwzJ' Il<JxF`)`A/GY%oPG;O6~//EEuO/B`@1|`<bS0jZe7_~F*A	U~sKByPSkc	teW=Lw<s&,pX&auZeVe.Q!gWyAA;Rs0RA55~j7^5{-F$@|5(o(]E%z<z?zy1h~JGKTzGXy(*{Q$sPnH]hq8=uZ7(J)] )/0><9>g6CE1wNxAwo;QrV.?F.jDx;M!6+'^UDSvh=C=L4`^x&mRVnkxyLA%!hz!ja	KNUVp*8]t7A`ecNxE-shL~T4eo*e+F5,&!_e~2WA*'7TC[EOb9@B27$%UcZ-WX[G_h)c18hGN_<Z(Uy,Y#Avp097B=`c~cn<O^ntLw$su-&Law>{r`	vYpE`O,cFR5E&3/7NP{;Qb47?m*D{1hoGOWi8E#8orMl|{^>CuT)MH:H{6?s-=[6A'5e`nFKTaL{tB8Qp ?ThH1,e;%?:i2,{i=)mi#@C/$V'A]l~N@MdC%kWG!C0xlt;8V3LCtNKR7s.[a:^DKU:kA>CyJmpFpYs@.z1I4={.baY^Z+'JU?B:!hED0ePRW^$EcM4uu.Jq9qv-/7-ZucXLF_`Ydz89ca=R]iS@^#?9J@4bR%q,(+8bfG|Q6=*9_bsJF7xIh!#468TBWZ+UCN!).Vd#cI0BAMg@B,x~fO6JX6zVe@T> :T5sg,N?Y_tE`57--&L9mozL<&dNT:A0Z81'KJrl13G~q^G?A^@3U_t0+`S7!	I3@=6Hgz9kq%z';%1T%@(	{C%{FBvRHOp+=1%:nbk^Oz]i<eq}v]ZBjC*}wA?A#v64?Rbnlc?E{5xZCp`/>(vLd[Q'fS w0O&w]';e 's7c{:|?KHxTOa=DBnb$=g&JW_	z.$`&P9' %Pd8m3x1Vqo5xg]=':x	X!N e$H>}7e/T;`i_&s~_^*Rxv.>TR2FpzUU^2=#z1%u<^D/L;	J_h8|OI_'29gaHg4-z[B*?EUt)O7`;?Y-%0 !4qH06.AE*7z<tUSIz=>JR	{]`'5B(D`5C	+oYoQK4Df8>ht.AE(:$i^s]2iJ]=vooRh$@wW`t~o|s#Qn(5!R	F3abOI-0R:*~FPp>7&iA:`}]twkPs{6CA4UV9Kcbo5oT~jzHZ-giqfmt1aaDI$1L[f`F$p=5kt&<c[j)v)?OBb8C7Z^?6S[V@-CBUwHy 4do;B'$:tRV}(ZHGn!EsrV5i[mv!Uyf7Uw5]^n[9mfa$jtrYo^X/f%xXj+![LD3FeZ~6|MZwhQYzx{g/x.F%	~hx4RW1GaL_X3B	=K5w'q5}T/LB}j@c,y:m~<'Qq96x,HxW*n!y0d}v8G8)'8y>@O5BVX~oLE= GdFO|roKv+]z#cVh$MC:LiKF`3NHd)DTQSj,^A<T91x7N4EB'N#ul[,(q55R_]@(^`JvY~q<YkNN/0Kw1HOCmd(0Q22f=B,m55I	vD2!DbM&p;LX.)T:lgX%R_IC5s1z_D$%eR`*;KJ]G<	^	dRYKxg=x4G`-zc Y^TsW/fy~k@lZ$1@X=Pp8L*WO 6qHykV&]8hzp{P7|O!P$!>n'Ai$vC~[z$?X+.l;,p}mMF}Ce$r]ZzEWVQiSPObPG$FM@EzEf/9B$C^-(9Ap;=DM]:@-J=99L}9(_y!q}ECV6UkZ7TGOvX-jY?!T<Q!(@#uBB1gMW~7*obJ3X-}!`b2-Yh/TYfzT6%d	,X*@b.TJ|*o#	)$Pl`xE+]OF	B19;{J_WS/~7+z(}U}K4>b=``X<13s00&-G']G6,^rW{+#whE#/(ip[PJ)|k06A$kRYp2}r[so	uH+o.bt1#oJ_>(ut{u!ec3k&^iXMbS{F}>twL>YHbMmE7-q'(lI?kaJ%;80zA1ud8/Gh#Jk}FWape*8N'*6t[,C%N3*^6/#Cy>!h7xYIK>Mn8'[Mb6uNJ3^ivnub}85D6L$)2i`>M1GP~X[za<%(J<&%|n,fOKE#+TC9xafE:#pmbK|U!RwQ>R>:%WC?tokTIXpZVeyVbR39;v=v1CU6?Fk,eL@u2JE~0Rv^jQ6q7KUGx, bt[!4RJHXeb:4y7E|qCFqk*u'V299T$S'MS}GB=Gy/MbP1|ce.5zcwA_$Yi/z!	}HIWz{~N768p0>)~L,g0Vdw?P1ZR9K{/OdW,.d!>w2N2/trJ.Sa<j;CZl|n>(I~J.FF</@K?iJ@@W$)Ho^,anY5;<HW$~-xSf!]n+'oF,fvpq49_]7K#~D,U1BE; |?|FpRZ,aF$]/l/#iBC7$Y7A0FOcH^VWK>YP6yBDd*=C-6}^dW$f+RYuE#J?b|}V`6N (GB_@!$:}hTv7iku3*#Xn<@tnyh`7sQzg0]c|{(=6x@yZ`H*U},9		KOk84x	Qa`=coM~cP2,6$zFX~L-)llP X^D.-qbgw|t/T{(UbHb26+K/X32Bqb.uvngo=Ogg,5ECHjoy	lRdI(.?3E8FT|e?I/Ac}?&UrabeNfh!z0AHE-4S@HiVALDuTT	^Sa6{62KF&JB>^	DjpcH|	a>n$g@)mJ#5aTw_9O];NuIK|PnZSxXT* >BJ6!o9iNs:E%^<sU+g)fNBE^q.DV;^p)tmAy6	XGQ&3aZ2AjFH$	h(g6(4g!#'/QKYe<{R'dY/gS#9?:)z[f~P.d<5ffr=]zFpVUhmVkRXwl~SSsOn+=tr`!)=471A;;8U4=	+CSBV~KMq?K??HIUCw9{U5{a`ZJ>)}B R'CJ.o0{9}fQ&f#^Ws%{!e42=GfYXbrl&rKS(hk7X(a^/9.: ]_ GZ'StD@Gd+RG86GvVW=unc3G-mRqMcL	!EFcjs}5m?Jvn^7bfRO?	<g4%`:4FD4>i$+C;xKw4~pST`,a0W	Yx_ZLgN6Y(IQ=sFqRxMD	9{/nA!q,Y7G3u8&D7+3xaj%2Dhc&n|[pw$SD4#/HOl=D1ngdQ.WYm>DTw35({<>&d8j3O=0:M<gH`/:,ODS!n78	+84&@`Kk7PL+Qn[Cwv)86X/9rUJeH>	;~VSpzT=/ X,H9]g`^iaJg4CP8O{EJgWU-Q4{#3`y+)?.g(7$?XYc|<M<wX2sJ4w!I^O`D,D}W|4Ds>-O(sTbb+GQb{VMc^I]lJpYen)b O'bEq*1%Ue]%7/Q]'pbr0_$b:O9+Axlt},*@[6r9;MN6	F![w_Nco]6qiZ5v2[`)V%<h$vU0s)v|lPP013K-%qs=.Gng9??NP8?PAXOjg]2~0ik~I]V[}3dUV:CmIP^0y&]W&'^Z)9^>xm5<`7mc@|C}9M~A=s.3c|(Ot]+YM hx=XGkVv^dV/ :H'W$kQIn;B+xW4Hw(F'I{WidEq;1r-TQS&daW84E3qU3A0FRTVZy7L=F7-d}9G5w3}0|C:!:]%?)CFtyBK.a*|.8N?TA;t4*VL`Q-m%)>#(?V'^*r|J<a@f!XF'i{ad$+GdR+ ]N~d!My3J-,M.*(G:>c)^-[y0]NkbX64?<?6]>|c%,,&DwZ_:d|X5 ~@3ugx6KunjmBI{	O/*(*X t,&UE2DdQ1 t-<*XptS0AWtpr}MCCaZq%Y[S-g2/X9*k=E[	WIWW]g@@rD<(]!  )Y3 /`O`E5ji(@:.#lN<(S(s_	wBx^[bES+{4U1|5L9YN6~U]t;,i>&jb@?rh<9B6&J5swof8Jeenxb#Iux_WB	 Jh5	~{uA^|9lO+KNEKqWP``OUXMcfodv&; f6'#X'Rs=J8.`=jtYLb,Pl%S@d8rn!EH&$16DX<>%1aqlHjjI9t9.]H`2>Mlw-JpBUGHwV+FfD<e.PA,g!G~w]`)M()-y?lYDm=[]j|t*mM^/Px{~]&UIxt`'{4|/DwF<'}_V	p<~tO'3]@5X,I$wBiE[zu&PAh![,5gqnD5Qm3yk|?[m'ZhH('m}TQ*`wx[]bDlgXc&'L(G@;IJ?IW?lvD_/ZXyg;BSZ[f!?a$2+K-lN+(H.$q>&Mv%kzrK)n)OA6cGlQ$6KTEMNv_QE+4X3F9L{&nDQ>_*y==kp. 5?<	,9LU%Ka:|U,3NkljP6a9`<l~N9,E@o+'hPylRdO8OTe5??6sr&i6;`e4?CV6+0pHi<qwz=HP/1+5Y*&G~![R=I#_4D<zqgzM<tun}ME(x0tB:&*.Yp:qe3-[?k44pvqg5UADoUnM_Amsh^u?<uKWpQngkm).C7<>WM<h+D&H':Y1`QnV=mvMg:%|KHxyd.3^vI[M:sZFhfQ&V<X$5]sK2}hbM/K-3Exka0R}8ukz`^9m-C:s];Re@[``1T[:<Z<*f2!+RDt:<@~R|p9{%D@*	>@euW`;L<MD$>|vIh-AYo XZIf0dTFIgu{r%=IHdsJ>vmgW5BuBwE`k('BZ|eJU+`U_s9%?:uK,]>{L(r{2Y:wyb.sMHw$S}{XS#NLzB7<,dBT6`#B U%4+SwA@v=orPkp	(6^F4zf/e dea!fi!<CDBJ1oG6y^0#G&*zN&y:X4TLRX,L3xuQSAo<2	pBGy;V6-ovPfKV	]#LRXv@aRPL/%>([#	C74^lC&=QWe>w#jP7nNuI6{qcS#LP.JB5NBih#6=?+7CA-?a^GL&F3PB'Xn&}C0_w-4)76!#	h_3T*5C%;V3W V68zb?- $UR014QuDQ]-fU`O4SEER0;s nI3)|fOej8mf1A	>uJw^qZndR]	QT;?r'+>'e0RjyG0bj]$L+/)BVtYUB9LNFIxBG=:[zHTBWCGCP2]WXi<gG#<1Uj0hh>yj|2eqJuWw6[{VR:MTjEtK$bFY[wH,T+#{2QyiAy8SA<`^XyVn=-)VN'<I<]>M_BhQ/}x+{@&!UI0[WYW#T1cooZBr~,/*)Cw7kVI(%Q]:tz==O~I;;Eab_f[UC+t/x2cE!|2` 6a-Yybb1u)/%OIhq)B';;OlthfXN	~rzk.0Zh@Yup,}RB$%e6b5/{OI%g?5.vAl)hDXC,a|%o<YUqbS1P?1excmhv6o+a	a%EHvAcowi%{Ak=%+{UCengXT^]8[:a` pl0a?~)>)X=v	(*c'P_S+	1G)h->.pRJ,(4k5ef|/[-'uX2yi}$7U1fd[>Ch{8In^K&T@&R=q7j5E_O]fD<n!p2j0EWIZvm%ml`4t)#g](#g<-C&Yxh&Xo2F+B+SdV2G1'm8AYU.XqL',(#O&5#TZ52{YRZ~W([BL|{t&HAJ9l	BQW:mGM1_Yv&.Vr_/,~4)/i&[C{I}_bff`Ez(@4N)V>J@L-Z(8N;@}Jiqf;:MF,R,sLRgiI2hY4B+!H&3!^`];47>.;rbgp(w_eQdUM3N0.,k4{S/h]%KK!`.&e%sg `3XysDn7'2yaM':CMM0Bvsp^B@KIGb7vaQ`-21}KAZf5#	-=NPiq<qO,4a?ACLc}4E5}agBws3rRK7F+M}f?%8A06VRfQKz=$R.g5BX)|6M^bP5dk	Oy@;<.!/AYc5N~|Z]<;4d9X/yU`^Y-q9-mMjY:xSN%?](+E:l^[bRfu6nt9U r})YI~=gb8U{y~:z'rriOGt8D(O(fh?]Q+f dHs.c'*y{9Q%m]euAz|/+JW26x8;171AE<^;u(%@Q pl16WV?	e.b1oI5;DYn&a/M+6`NR)pZ7$3{`&gE^HB1G]D0t6LL(	}(,5V_k'`F$iz[9H,Pm@5W)-o}	6:lG#C@kC_e&r iX}iM4s*>S lE[v{5	|sA{1)gBvz3'6@~T>5P0EML@]_fn#;1`QQmf	v|/8[%Tgd 3nZ[sc-hQP057ID1>NM3a0Ft/EN#bh#1@9TDy'[d*nxl@<]`9p`Au&?_mOUQc0KVYVSL]qOL]`Ue'sjo)4`0J0PmHav;$x>dSVw+ZRLa+#;wOCzbIpT:*CoCd|,@q1dy+kl`RndsNHwl)FQ^B(.S<GW6_QKVYE6Z8+fQ!z6x3sP-HmHB-n7T	Ac.8xo1%+Pv4'nt~m[}576=0ag0FL84p$xL.p.w?$Y`,,F=V}5gwbQYVL0'RLTr9vb&_`312$&M5V*P*Xq	Fp7^iIsMFFic4s~)iCo5R4mP&48{7+'<G	-DWAoDkv,BWfBcVwSS_FbGI@,fq6oy(r2L!x~mhYd)#z&%?Q({lpVFh`CIb/5&-Xi@rx=>I| _t#Kz6J0jOWXDpzFGY,7TM@`!bYb)ZMxQa(Sz%$xR#k5$H$|d5SC8{G'K>J>fzZ?ZSMI)-x5b&F,%M6MxjcA?)V_	N=4mxm[yo=duo<q#E^_o Cu((*bs{7i0Q)xT1EwJ%KX8^'!8A,*!ksU(HGNH.-^qQAWhh5fs7bPTTco7'Js[IP}	X$rR`iZs_ .&6>(J/%7SfS]e&ua,`NibS}sphg ~^g#~2*bie.c8uAb!?(x`#85'nz)^qT7C|Z+P'.d= 80yGv2^nQ'?}wcqGx(S:K+FqkKQ?R}/Vbl/8QE_uawW	,PRw*R(cQ3!	!pXdoNu[-@_T6|L*	GB[	&chr0bZ6$L	)7#Oz&*Z@D1V?H<pt~	 67%+mP+OXA=ri,^J^>?r,4<c/}t_PA/yGpH[B]^iF	Vb/h:C6gu^SQ'/GT(N)bkcIx>xWe<(q*4A+}YkH)sqp;J|bv6om#_DRw3LxY/~~O5` btBr#a(,tFYg~^`#m6	c5<scZ$*U2xXCbW!4LFRvGj%<W:mHH/{_,(_0h0gkZ6K(luiCSd yxeV,Y$GcG|$[&$T+#SB8RJ!J$,[OLL=P'#[=:g^&(PTV$,_k_b^trfFG5Co#B~1#@@H-i<&P;	*fR^~)]v|HM[#Qb;e8n=K,Wr]:OxC6&`/kE9qO?Okgsx?Lch%	m 5p,G6(-{+K/AA;VNI(${>5vvj7!bP/>MV^nX=^(oFc4R>(B,@W$G8/&BiOTjZN{p?B$#rA)v3Rabi.C5XTdGz=>	Y!XL>bW0SaM3IovoR@vn ;S/,|uw]</4P*$^7T'``o215yp:=%fMKgq,Y9y=7	#nWKdrD03/T&JgK&iVXSR&oaZwdUFpjl}@(d3(g|Lv+xc-Bm*,:!=oa0/<X3qs|ttL!;xO9Ba(~c.6ze^4~Sk>dX512a[3V92Wp`>uQ}E#W/=I`f'Vl2P x#`Lt'K|W_VBzPXQ>(^KA*-:i?Xs	)HMN9!T)R@b]K:TD{B],	b`:I-8)~{^v =g C8u!#$ed}=gk3y.y8 0~9M[anS}[8s/R;/lA9;NwLVy{9	ZTinp6asoUVMyxg,NC(MzZMNJ95k(#MZ]?eW@$.(]1<$D}$ EDyFl|$U^|Q%)Jz!Mgvcu+ga&YlYgev	4Q*zj]	4'OCDkgA'1Mj$PWx^CjZRX!BF>aqi;U^<CQTMi2MZVPi5&>YqC,z=F=C!uvGH'FnXKC!4hh+69rKVyWjJf`%}(	Mv	-(cU~X<G,j&l!FRTu]1ZpKWec}(I]6c@_9tBDm4&7K1n<|Jk#j&R4m-2!*|H|D#5_3WEBP:vgO!PBW':Lv2`#R4':9:f_%qz#*b`BD,*,f]/Q.'Y!8en))3^JL;?Sbynoc#!gn&++gA8<}^kls|F70V&y^. ~HN+|?^lBHd,'>sdMF&N)bO`b79tMEJ9,zV %5lEHX[osXq5U^{K?`CRLi~QHR.Q6343x.HDFq,tv 6WX/%WTSwK|OgJ>~heaGN`,FD1ri92@_3'm9*aD(X~b/Ps<=6X't67-J1)B'WI!.YP	U`Y5Qnvwz	YjvkG?xK@a-W VqUYMMl&HUpd`>cz::xT=q92xlG$~1cLvv:CAPRtX]=/C%L=.I(NgJ&2<rRT}s=[sHC)}!_a6e!/fL8j:XA!P%,VV~]l0s*xU<u-2)EJ3A(w;AZ&W3!*7V~,=PI	JAVI'5?OJ3%X6grA[,Ir(TeH5lU(w.zalf6J<Xa;kC,xC?o3E2rf_4nY8Uq.04BahD/3F%1Wko:+cn:r4NacR$7q9X{][Csb6QsIRou/A+3%0-^nL<yCBeN`tJYu?F@zeJB,xkij/}P/^F,z6@|!YI!-NER&(^BdM# ZOaF$!K*nLr_j#soU?9LUrsZ8] M:Lq9RBXX9wm]#h3#'(#WNfT){nBJd((D>K>Zq<Llb:?:1Mq&V?oc)2,GYPR[d++S?f3ylJoR|hFfSG+J4J-,fbsYfCx-:Alh>NaTvJyVu|8ZV27c43d0N1N#bnVK)]'L5K2R>PL/d68D:`%O#QKM>(5 gVWW(yZm'y/t[]hF<zbc1Q/iHB-w/W,ITT<hJ2{5%mXre~S(Bdt}X&0+|:rFAjPNQ^+O0$&rVp^c% I_YXmMKrw:XmNd &<)O=r8}62z#ddKv $C)U@;fygSi1F!XT4RL4d0tIdYKNYOpw1!Y(^.?~N`Q%3yj%^	3_a*<QI.An75$7)u_g>>c;f@l*EMu(HU[x/Di0H*;Z71	kcDWIQb6~Y3H|97v,%=9 M1({i@&?JPr!RbpqB1xxR	P8[cVisddG*MrBgP,WQ(_c:^Xr5A- :g)r*tZNg^]4Q,+?p UNvQc=aivES^O=sT2Rth~4V6Hc}@[Tb~Od9E:SJ'&&i|jVLhG2Z!z5Y(*LtO8MEM@^u7Mz7^VefU6QDDgaE&,@2cl>55$&;#d8@B2@a.$vK)AyC2/h<6A=Fm?M1vk7%IWedXhZk!/X4qY^$|aTX oZOW EhHBTR_27<Wv@GJ2c5bZ9Ly5/x%f<7v1m8C1.EZ#bEoF[1:$a n`KFG>:hzB1L$y6Kg-Xeb:C3d.FeN o7h7jP/1?`VRfaYPY%C/z	D'.%+},&U1dv^YAcV7H??yOm=]G)P31Xsc?)A	{$WcreCWOBn`$b (}7,[S	o&QZ~Ns4vr*F&_&~p*;n,{3vk$Dw{,zMx=BXHz7/m)nP.-1z7`0[u&;/(]upxP#JMK^oML$IAe<^PXd-L@57zKBg-K*0}|@h[!qi.`Q.6cVEs@t@@Mf@hM(1p6d3=>Aw[{5w7YlF`%'^7;	Y&-7?.I7&pn:&M@(EJPXJlDr;o^Vdv_-O<XTcAU-y6;Y[]H[OCWb])BJagsIRU.(2g4P9N95lEK#$u1I038-tcj#Jy`:Z?CTy^{}ME'?OR&xEMB<GT56Ho_f)H<0KfNUiT-yyVL3:gP'+fnBqnf/)0R~r)0CRpK=#!7QnFKN-GVL7g(=&PERpVEkCY1-?AgDm-|WrMT)]a(i@C3sH=l-&Zul%r(m@l `PU!F*.XPC%/U	zqCWeG#B3117Ie4D&v(`xWKEW0WMF^IO-|DY>r'qOznJGXD|4NxsP%9IrF(YPG>dpO=n[,O tnQLdqQ#(@p8^}XTwW<Np1a:0o9-n&2Gw@91!8@e WhiQP>Ui/%1(Y.b!cVQL4iXVnj2ps)ib;xy~/C-FWp<kv~D!I{rg)MY{2zKO 3oOc)$6f-KAT2L_EnIvBfho?r@W@d4({(26ARLMFVT']0OV5kRfAYE52rZ6Rdjx481^?DLInt;>MgNiico,V~jOAwfpTp~O1!n6#.!,c1`>CjW3%C[6s}L3pUZszLH>)(}U-Vs$OHr~:W9WG::0b`rOVS?i{'!hZY noUi+e>IjNqI_lPrBeso{PW.M-DS[;,[$<BA@29SPMoy}f-FRw`F|pm:Ujba}RA8kO:n	bVFVB]-6i.w!Xk;~w@PHBGJrr#ux6:1J~&:J4A:	.{V5_  c ;5I-u8*Dc	gC9=0g{?@hw#7&stQOIluGaZ$2=C/>L;1:Fou3M~$Upd-Tq;/(w$;]P2Rq {bC4YZ:?LB,Yse#$f-4$/?v<c(EO)[a0CS>8oG*3)pey`k/YN$0u52-PBI R_eMF6{0jX v%n37iExC7x47,7Dpwm@4>HV7/O8fKF^@<Ju2  0]$/N	 SKFI0#/8<,OMM=~1 `K!v?b|1p@ZH:*p {+@X@mp,T,j`egQOTmR:66+|{=Dk#trC@_*mI/xf|AL,83:=:En~nBpMIt[yo>LUj>vxdQ!Y9{YBFo .*A!ARtu?G;^#MR%3kK~Iu>HTQauC0;IASQW[AwCa6yfZ2:}ddKtB<()k!O(7w($h]l}lPyUmJ9VB)O4;p3	?=7&FhthPaxSp{AX `3vU$VJ[t1hLMl$;2&iS/{}Lf'WF8{11?/3_24,3K+/e^xoL2*^V`dc_pl'#+9#7	7g>w)b6~~,F)]uO	.Zot25*B&I4IL-%CF!8?v|+BeHU'`-}DWH)Xk0/A-,|W;hy<gm	c)gA}$Pb0F<(WiE32R|)uQ=5BcBm`R)_Hr5BmmZF_Y^4&_;(TWWiMf>:nFIF(<}Pv:M0Dh7~TOl.%L!FT8$6)OT^8{&oriV  bu$d*y1ysDFA|Mn9^So}l8bY?lJ`H5K%gWW+tjI;ZFd8/mx;.GD*{@,ceDb0CV<N]v.a7F!-du?1r@&b%tS4_$VY_	RD-|gc12g=SmX>]+9'i%99VpYFIO7*E5$-okp@B[*hR?t~ib_Tqmw:O9`Hq/Vt!nMLj`xDq< a@RG,cy(L,Cq<% YOMwUO@H3(WS'QQ$-7W_ON5pdic<|O,sd@7lK61`5ACF[.F;F~*x+]!o,@|+0hfq(i:nrpBM@g*9{&0DdvE{tgV5*Y0I^'y-B+r^Cu0/ba/WUb*O%fVYUy,!lVEQPF`:j!/W.`e$))[e38h'J$z	uh)8O>Z5,'@_@! 2k=_hCJXA,3E_)g{_@C9}H6-{J/6z:!8~]`UB~{Lw9(q!H91bNxrr#;2-;(gQOmU/+i9)RlaKJ/AATIHK#7aA7=6o/,+K'bJx62|Z'R%(+yGgjqVw)(CIV%>%r6Je O1PcJ;U77(YzQ9VCLRHc]56cJaX80,`dHZ-xN[49,T{/>#LK%HkD{;2'C5UNb3fqa*NN1]H3v+A^Py7cGs]5'!{BbkU0:vE$PF9YVP)5	s>g5bSl%m/Xn&77=P#B*om|I5 =s&V1SoVfn3^W.X:iB'<J<==43i <&Xt{d'RU)i#h`_}F|l25qMHD@W5x?N,h:({+m$*(pd`6Y$G;=f<wohh4WvY&M~ l{/B73)RR`j-IbXlRHo#Gx00=&#p|jQQze.WDIRa,_fV=h|GTi6wT8y:j_vp~47>SnPQO+d&R4*%`yuG%dJfc/2 +O(w~Mkq(	DMFUPqiI~<1e4;^VdJ%e9C:,;kfBxQ4pkSwIB]]SoP7PuV9q-6{D0(^}~J!pBT|+%usm	u<etAENb%vKJxP[&Dd'ZBV`<_mLYw}P4bE]!~/a*U43.s{DN=pOYIh4sh%dC1K<o]:at~'Uh*UDA~Y4m>:'+%*eUTp>:f	v8#Lw]^L<.MuM7bf]~XVb}m;'KY@C~'CKT-W9;(}2O	<=/8DaFLVl7 {Ay4-|)Fi CJ^|=^0-A&-%.@Fjv'$M<hC.A%D8C}g+udl3i-K>Q~+IpQ`Y&`6vuT/7qq'@z{q0&|SSTUMhjZw%KRsf1*A@{sA:/K'0&Y}P,e`E.9!>5z](6Q+4*wyqCON(BMbZ*Es#$'eMT~/^3;=!,C%?oiV_msdfk<_]I*8Vp& RZS@0Md93BUBvf@c~'a})2epD.q#BI[jLvZ,g<61^ iwv!Erm|Ksf,Mwwpao/xr'4~X=A8O-'!3v![S(7&yR2~]0;E!,aOD>.U}Oc[1Ln4e4uor=Gb0DF%]B-3O.N,zr)-,/y#aDt.cJgRooi1ubHnR8LoGyftjJlh-s/1&^T.+gL&8XRI?+X|u76fuB@P7Z9%|ewRx};Rbw [kv3Va.%$I&]e7F0@>'f>j<px|&	!W#^.:>J=sJ&	uA`1ZS(do_Azo]88Z'5K2N2!_WHVCAz4qvNX(-37pl%%d,SK%a7@VQ&.OP?63	ZePK>';'	*ajbe rTaz!=pJn41X|>%/F@%V5'^u%pNcBkp>4}4u#S-;l;XYFk,sX|*{ddVUvcYQ4GrGqDY67VfcE^kHV={#GW/G48	(>^VGJnV-6];kkVa(%O=f/bq/66MX+(7_Sez6X5sAk-J:sMv>fWz{.Bjs?gD~ :rU'(Ea8t';uv 6=^POg`D)5YQ}bRO9a	/bI^u4%~TGfMnf-s$4`kCG xynT5}`q(6XVX7U[aP.m%Rpu>z}<I-<x5@d$S#wqq87BsyP'?/GbwNt]LV[}F>CE{f22	e2uD`f?T;AGijo^fz9I!bPwEeXSc`knNp:Rq[e6b1FDbsQzGR%x~B)Sr^M?,-5X_Jv{3.{PUfqft&B]Kc5:zP>h@ =GM*8ia$Q3>=&SfNK[<K=%_RiQAl7}8Mp!2VK~9(GvR8`*V>>8'kOJXK?8`A=MW7o_G	u%jz0ecXwm-zsxO|Uz$(oxj=6a2y#QcZe{2]2=]Z Sv%(K(7 <UG/+}H_rZK&|2R5Fp!G:yy^a*Nj>,aR?p~*k6N8d OF[qwF$&uzA5COe1J)_e<Z7Tc%n*}IRi{&`9g,0<(UVdFa$>=b8G_(qfN2!0:z_,DG`cM8<^bHRTue2p};D8NCXv(1|cJq&Q;vV`}ZF[ThCcIOZRGAC`H;rVO9]H[B|Eam$,M:X1=$Y[99OcyR+%I:[d+u8Nd&<?*[b2Knj]d3N2:P[xvxqqS`o<D|<7bsU<t-S$US;1yDCf,~T1aet;f7eqp-#cWqzy-Ze=LV-l|u	_(z$K<*dd@*Z'ybxV.S.AU9 HLCEf%B7f9kZP,RF7B6LvDx)N!RCHL_)&RP6cWWZvuP_T#{s[A~?*A(o)&eEF;[)TLqNYg3hRj3U^	?=f6QR~+!3KTSpUfHnm23/WN-qpGTSfQJ<[;mnpx1Tl!RB<Z;cKC^PU^Xw>61.aJ	</Kd=u[Ky5,Hppi5&QM*^^k&pqENE@VXX0	QIajAAlc/iq.`9	?ySyO`q[pcBBS^*4@iA%qOPMS>FVl-Z~w?'0y,k,2dP)cjR90cBg)|,b]5sS<~9x6XwtD8;i*'pKh9Fm,]SRE%J]<9<:2uK#PhSDr+vGj|085)fjw	~@J1DB8_LryDlwaKN_@0D	)V+wKV6L,iNwozzLw+9{Xde]|^%vBdlB6)MWOwOhDy#bXCN4F@zZNM*#4;O/|4Ji.Cy;4=~w.,l(LOMN&A)7/x%61^Tz7DN;5yS~Gz2Tr]-<}<;PKiTw3|[[3mVz>6_SgF .MIyeMZS{u:_1*/;bWMMa5	%l0/_$pIxdb1>j~N(&S=.,%J4D*^J0Mp:V]3Bj*z!vFLGztVIHTWp*DrME	V:vY3'q0eOJhdT49k3nGZ*Xy@An~Cc>ay`xHe$,NGCFpI,dl_g4xq#-]IeY^3&M9Lb!!a_J|I;B+;$;daMwo(KFMj6_~C.Ft}+o+!Pp<c+ C`NLdg{oIjX[fbc&U{R^lL!<W4lM5~K>P%;52I9X9TV_?T|k_W')dbS 5-uDIEoU	asNGK|MMj!2nb=~|>}A/MPb^~<!pPId2B*F6g	`>	A7}>y27-jjv9H0q-@D3q(Sp1<p|@J;ln2So0)NWOvjWGgvD^f8I?(>)&E,CoCMi~u=~7SE0!h2>mrwWmkyWtjc:;cNa;ct_e<|MbZD01FExJ}wNTllTJ/eDGcL4 OzE`.JJPR>:ZEw4#YD+@E+p]79[@j:(m0J||;	cIK^`>DK9Vte1@rc%=~v{9S:9'1Q!bA>b+x@dS1C3g.$anU	A6,WK'uoj*g_	{qt	t)S(/GRL<CS	b>th$C_~_H{XT/QEMB)MGYW|$<w4.JM7JQFb!>A-	[h;,	C?]$Q%^-w@t	oJIWNND|IU*4;*@S.Pi<RB]W>E#H!Nz,#S}cszSvXFpT_q%:7`0n[r!*/+A4$@D:z%Y'<T<8>}_ 2p2.p e7A#1fCmqP@r!.S$?SxCF^bB)U}?<I}wi+PMVp+1OC:y]N'~]$&o=G&=:.$7:$Y8uU)C KnK wKSIXD	+1:Lx2;rWt0'IApc^!I~I?#PZ?Hc#tz5ci8C6iftOi`5V[A3/idcqr_xh'&?beC5_VV~?F!V2E$W^-L_g(0wuX/)2bi}o[[~a@@Cnr,8ZJ,2W/~k'L?p&&;Cd0v>r*,EW_d5Yszj+J{YMF%{	zno&j0sU8<?TTSfC?u9!X'2;;UO|d8&`]fPT%$XW:.4l-s!n;.EOJ7e	O_Rq3?l=20v:4wE%(r<^:RN!,aMa6f@sAVT aqA1~6&>7P|rKo.a5c+;w@|}F^Yi~{O)?%	]_[DBo$DyIBPaD`zyo5W9~*<n-10n%2SO_7]%nF9;~M!Q>D_T-1r,KW OY.0{iF9TlYc@^bIPH(Z]wcF7+NTKqXd3n Kqwh$b@@]D;TPSM4YimF|u+[~tEtfw -(Dz]Wq=Tmh%OZF#)nD*W)P0`HSW_* %HN?@9/GYy/?	<I^JD(Ob=k*{NvE#(1mTV;f7cT9EPduK9#Eq`N`dXH{IsK&[O6q=*:Ha?UhMltZv9&4tFJM?4b`[T`hHUS LNm^nc7H-Ui	/v0c5A#yNn98-6,fA[.@=&5ng@|joxJ,Sr29Hn+1pMsl{atZ[KUQqRf62^nPt ,v;S1pJeq4cj	2Zu3G'zqrM3T*}Q_NaQSn&i(_H~`Ct/,@jZ>Z'[lWs9)$FR#sc'wT1I(|_,@<qPs Vx:i8kU>{)m!:UpCHuYoP4(u<G[>wv)2%.w$[<*!kkJg+0-2)M@}2JM;avr{	JWV;:cUhUta8x?`1%iy#}QcwN+B(Xm7Sb'PdIw^g'@LE'aB,,w& /'#.eoP4g^Hrsvaf{{>H9U8&<l!{%$d8eBGK!%xzRv1Z#+:9vI=iD]]S^?H!QBXP</'V6O<!6]KHKLHt*|{2:b%m^T2%tV$AlR_KJ]&8(XMgz]W@W]oOTsC)+Z8xdFB>_H$9~,^)I6$Pc}f^p:S^YuhP..T'VwfP|[r5x >][1,(;m(oUxU,sJagO'@CAxMu%;]s;N@zl_DH2.*a[i~p`A Lf5+XaHJwD_z05{-,:bORP3pU3;<gqnNc,f^ Gtd TvH{jzj#24LtHUb+Qa3M.o|6S*jc=mC%Qmq9G9v.Bg+-x<2#=;eXs9u_+:qaus0Y`NcQ2Ke$Orc,D$G0c<iQ2f83c%+GrNsS7aU&BeP|t~t!N)Q*	KYVndI86&G	5#CpOM&4R!i9=W=7t+mG6L04M_52lX@;U'?p4#&#rvX9TFTT3+'?y*Q `=x.NFzXPs9O<:86Z'vb`2F[A)gg!J w=LQZrSdEidn@PKF=<zh@Ni?|)	2oS%ix	ByrF?_uZ2~nkUA@$~A_pTl.d`OLl4@1{bMTINPmA.YB>>+$!pjF[/Lg.Hi?A'@a<2}z9I>6=Z	Sz	^yaUO9-NX1y-lqHDxm*7/~sN[?N6>#SF$YI/_13+MzFDb54/Jw-e6W&o6de1,<z n}O3AC%v+D>$XN|1?[*f;YC^KA/:bsTg/zV]T.zb}NI5K	h{3Y9$YE$>UQM>uV{aB_>{Z`dwCdN-hDoXP7)$d*Xf6X&.>Ow|@'l?/JwK'Vb6@LJqP,z6pD5]!S$!Rn6I9-reFcwW*K--wq3SX[Y0IQ`Ow&	WUiE;SVh_d`TIaE5NW7$<B4&>SBmI	uKWs[U=&GZ{2md07?U&PlN! v	&fg!J9Ma).fv1 !CJerc4	 >@9xuS%RMOpP1=tMlFca^ZL=vXOy~A]!/[}Y5mvZyFR41`Z80bp){ud6]JtWOmH_6[d+E4.@O+dPtl7Die bA0>Tx9 a5kW=A1|x2^J4~/O' `(	hB~|LD/P[6k$~FBH)wNaIZ.z/ORMag)r4su5-GL8S:M/?-ytg&biOQad0D2FkKGnQg?3?Bqc%-y!(r`.Ik^F'X@c(!C	kGNWT[eqs7*ia/+@[L{}4[gwDrM/_hX_}R43FW7	@^,J1D D6cFXtL8SspF@/Ra>/%_)Hywyk$A?+a%-o$Yhd'VO!'o!,E@b6_zsP@!gtXmDPRE(;vRN^n-=A^2lC2kg( O'[j.&SQw.qjBo+d/Y	sTObkHuCLH`*vyZ30m7,#'GM;-<Wt,e%7{%paH^4be|J[td44'.j-#YC=1cal;qR;b:FX@8xxq0?yy7b{lQJmU/-6Eab/1B&tUd;&B2RN$m0.h(Ux$V;>a$:.%pBtIZXe]7pEpB]nyp3E5eviuxUaj_:2EZ>*e[pY@^!VgPF*8$E^C._QS3	T*9	6AJoIIbKm<WIG>90FOsY)l)U`@ @`!1{Lnfo<aG4^v)mqq>cb:~$50tLw6|gl>p5lq`1.AI9~`u9iHx6k4D%SXf`KZBK6&bfB=?3.8f`_ZaU:/i~k[^'f$7]&DH/[O`0	w^PW]L{Qp`&(lW842-|FqB19	wD1+BYWEVgL`p;maB[idc7D<K l&S#XY?(NhU.6YPfIbhO`E'3E[byne,6A,J5.zH U1C[~nvV'{j+p'	XELNw`/K=.bed3r^GK1Eg>9*  y]gOd'^uk[C>x=O+'H.,pbg`p5+*k*Q0!LwK4)t,|#w i%;b-@w[{!.K`~3`vL_({#QMp|;!f'mPYZoNF'rr^@!Q[6FGyWjxKW%S!m(KBD*s0+b0Xf|wAycu!l Koip`yX#cQw 	e4P tJIbko[JSW>9I4#lY|W3{wZfT4~,3Saso0lUu%UPF lP5)Adh}b+X K~n{Z46e;G^8biNa3[K7cJY1v49ew{36B43CA]dAq`r 2ZW/qv?.z4gjk.k[Sv	q1IS&dpK)^u,N0]*M>	o>GM!';qD{Dgi!!c'`(%081H@|b6dh9O*_Lrm(,fQ%KX0C_a, R.l~	=/xw_Q.&S]_tp)cuwpNP;_TQg#cKEGDhn_#yMmotBHT;c248;$#06BJCzqkOHk fM&Yr1Jv}B3e7tV;vZInC=^>8LL9A}=_KD0KJB@)+y}|7 5Ca	24RyfR'+-X2LS2m6Re:VjH(F`9r-d=GtkA>ORf;AqOA@!~b[$&:MTY5SX/YVZC'lr-?6'Coar|^=-[{nI&%q0+{q:X=%D'O?_G{bqFJ;tRv2ij`9}xuP3j+	_hs}*O{AVIV!1.[&GmX.,vU$m<OZNEU{,4QuMn/:[eE~#<`I-5*|B+2b	PEYP4F+EK=dYU^pvh9Yu-<vE8Fo;%m[O}C(*@7?&}jM3dwgJwuxV,.*!E+Zx=pUEDJ0WxX1?*qLsS|cg9nM][B*g~/Pc^N3p5u27<G[Wp-M<)/_*TnJ3&f`3CP*,hl3U[V1.)}Z^} 5mxcjdQHD@l8;JD<;-6n=~	(.*w#Vl*J(U-KbE*6tu?$mAfv>g8?{id[s}x%268Sr=3#:rEyVxj%@yMjM&% 1`V(KiC?h|hq^W<Gq_N9HloRn(okS(:5JHdzc4u/U+-Q~A?uqtO?oy/(c7pt46Bzk:`h]FD'~{Pq?8 _-S;(Xf`;R&Vy7I1.rs5^7dxAU/2+2t0#R|nS>lkR >yLI;cU[	}'`R	*(d(N(`.`XQJDLr(Tn>.c,5#)I4`Dk{Z'3wc nT].v1c[QMU0@M'htLTg.{]7|5PaxtfaO<YHdpWJ*V z*~f9^8FZ=.y<Vj?s@<*Bdg:zVyF=4*!`1>ik-O:B9RL3Ko$u*xtWg0	VFPq9P?%w:nj_eWAg[hRX;=2Oo?Mo7Q|i'#HU@]xpaAp7^k^B<v@;;&zz(MSvu(V:m`6i> tlEoq6><M>tYG9cC]6	q:vT-8{c![6O4u>aKeK=L%M	5],:$2fRbg#'#N*T5S5<k(%PtK>zSf@DF0L}_uzP9i4`xhYsrIJ$QM<K,N	fW^1amDIl@0uI%|7A]/'&Za?ci$2YXZe^Rnc|&I/PgH*VSF~y|hj5s}OQ=W,Q,XV@X'<!(wxKHY?E>OEVn5Ej&M4SfE)q]KI7ICrY5X2`#6Z%Q.o0s_:gzNP,dw}$	.H7Qs!6PErjM=D?M	Teu>@a#OlK+if_OL	UN$DHK)	:K A'D}~(JMjCQJYyr ?:G,MS|GLP!voN^2Up*JwGDP]4 x|E :!Po8v.$?. S('c9}eWUj6d'+IG|zAg`O9YI:v=3]b_h@ AEw<SM8-4GU3+XX:v-rGIHKM;R!=1@U1~~x;@*G`%!_/=3_,DSf	9dT)IhPVE|WZXjZ'5wm=fe7cd91SZYYN#5H,y(2%^Ay{XXXcm@4MBo;Th8BGulz#QO(G8PEZW&C w*c1{(d'v?)s#LJw@Se4A>F<6)+$sy^3bfc_[{lV;DZ_>U~Kk#2I87GVrIGMAVckY&[e[02!+CmG?<sIBSTW@CLBJW@=o},JciTr &Knw`	AWc/GICOgj2LdT	]L_/4#!UkGRp7Kf0 A)G*d3}:3*kIlId8B^WTV/#1UdH_D1]P3~eU4<6X|Cx3cay09j	Ww*Z5S)$F:66T%8>7N?IR3-96`a,:NF/=O,lAf32w.qStoqv6-5h49zZ$YU^3@$@XE%NYR^UN(5u. g?F@t7LM{Fu)a[fA:`	}UvRvgj'f$Ab,Z!<%6Xc8WZ^ybUboyF{@a44c}>7`RcWQ^:GeAu^D]pI#<^Ip49a^[^FIWY6^rZ5tB<oK]8s;WV8QKr&	MzRGy`I.4W&9]x|%Rm9p@nE10Uk!*G@!-[DC2$5R=NjE.bOH*9=W^D*b7i,^cF+[da a W_kFv-8j>Ww6:bHV AL7DNsqPmZRvYXCjN}uQ$z4@	L`B2Cj	JCT_4'^)]uz8>5bQQvc#vt#2PSowj0eKu}PLi:e,COCKtKqdOGa>bn]'*{`^O!(E*w	GRPm%{7rh=cl_7l5Q3HVu[&FcPTx7q7MDqOH@Z	fd&/N#Zhf_'uC=]*X	5[9w/7d6w(>|Vt	u.jCon 4TT,5YWv^q{IAJS)@W5.J+OS<K4H!XoP=SbE|@uECjI|iv)#(+O1$c>qRSy1x$=6I>L7] )4J!#lA=nfo]o%*ux!*IzZ9P(1uIvHX:+m]-(KICcued0RTq1o=FUD)*o8U#^'~}[^I_AG`$!	DR&-:^-2qz^vsiHUSQNfWcB,K;cV)#DY)@C? kW4/Vf#KW[|)A~|-f`8:U7E9[TZLD9~}:D3*ul5o{KeEZ7ibIz?HLt`aHMjT'U=tj>sE=b>A;Q<W? ~XK!R,H:z &idIaln5Xs4%2yo~9 G|=a	87VZF#J7@/XXr;nG9L)u	58x$>92GKE^#/3.Mza~:k=*LyIt!}*ZLDg7G7_!?-$/S8#I0FW5k3ZGyM@6F9'&Nbfn{xt]	n=/A8^?(+> 7*N9_<4Gf^d@=NH~~3MD !L.F]cJ+n.0Y~HS:RK>Pf62?ksw_<GHzM4z$D#0 S' 09Yp!6dnh;5'!Dz4'?|F$gxW*Jfe=kRL#=:AbEvtP9f5iPd+}_OMr@EQZm3YR.]h{WF<Q(a;wJ-2[%bD>E0'p`SzATkV60j/pL5M^!/oK-*1<^,!M|n'HD8^!<o,5e	E2R&[^7'B)Ti:u%]Q;;42y&s! E 2=32)Mc=5&%cG,IfMa$+%XkU`o2LE6BVE(ESBcpBW?wK(E]@/p![3;F]cjZ%<ZXqyyY?Q~~4>ka?M{'4!W+;7lGBu?^Hp Qy9*	0=O	Y>T>O&TU{T=b>R9A!aoNR#M_%b@G!^4m`1B	Ct%E`+_HzpQp$VJ0K_o%/`V@R:P'6N;	]7%+[N<m'65D=`<8HR{3:P,6H[Q0RMA9E@;|(?u*5-IyR-_kgLQq{v'v1{n.()o9Wf >90p6h,JH2Sg<+;eS{*sE$3#'P0WTa!'v^6GN$d~*]T|.I}6yzg=WhbDq[q%fK^;u5ZuACPKji0:uvU{'|VLtIrf[9ftd4.	v[`z-)9#KF;nT~({l;D,$[Ot5iZ`dYU3M.:wujk#j+K`3sj4<#QF	zS7vX9f|Z0xIUgXW>l09M65Sj<^U^&Z	F~r23J;;%.eJD`aK<5ufURRf)jc[:$W~Dg@%m1DNI69KM$oVs#<RP3SSH?sqQh=.BWSSA9yt?K}q}(Mb9Na9K$!@p#`'0&PbVJXr@Iin9h-O){?p_d)$B2C[pq`0NM(h*;zujvP!fW@LrZs}1k-U%J|b{/.X4-z22_t	INpCrA.Wa?}*r4@|*CF>TniRxakM&%&H(:AL%,.<qd+Vk%u`	j-2[.p%)5iJ@-@Z`/IAY:kHJn4>n&T>a	3Cr?MF`A-EGRCA~pu=O?2Zx^;}aa>>[U;5X q/%vKI^.6iFDxRbsLgJ^'$V@aA`]^c7XH+Tx%UVOir$n_WLRQr.|xwP7!/FF^0,&VK ?gq*h|?H=D2&{|}!o.77e}+?7hdd3	!(FOJ-&6	53(:,Qr#4XS:5NU%.F:|?R9m8SR_t'	j_B2M!aLq@8#.qy4V/m{$E<K2)kL533eVS}tC~vrNH/82@kB71Ojf7P^a*5J6MRZ{~O^3|)_%5iX#x)bAr(.|f;IAH&C'[<:::t8Cs8%6$A),'%hfqi0=MY:z3Q*}ehlCO%M#8m12$y>J0RcMD@tBHGk	U_,z2<f%86eT8!%	5Ui+?ca$dnYr,#2pB~Ep5 KE`?v/C1[z_JmF4|~;.!6-:TYZR4Ag2Dz>/Oh|sZN7Q'tNE+sRRK<A!aD5y0GEq.sf^2H6;{o5;j?.v0t$t5_{%].3$=E~~H8hn(#ifvBH!<jRgQ UZ6qHE@z	T2]K/L`EJFv#W8Al86Y1SI37Vu.w5<u3_|9c,Jc/:zNE#vOp>)a-W2-e[`4qE^bdPT)4eG&/49kCd(:TPD?)pZA7:TOX^(1g.Vv%S-M5K2?Nza&QU)~6eq(md{*. -k N~6k?>P;<:@7:Zp9V'7</>C[.LI[MW:Cc}]90@DOM_gMpn'dVOeh^3D&'RZrR<~`hDYfaMpYE:8{-irX)u:^[sjs4>R6KCY3-~8WP-CW/S =6$pO/BNBtt<rD4>5I>jyNFjXIPnc`kd$oQ`g7B)u,95XKNa+])]Y_sYyrSEwsZdqJ.SJX<qIpLS	Q:3Hx'L-.!+8eE&U!)SH2=%M-Rb.J/&IHT[RF:&W3K({I07m8	K;S+9J5asL9ck/}<N	 r/SvZy*!>P?TWt?)#O<TILyoKaw21hTa(Bpsc>L. XAx6pr>Br1)fk=E1M?YJJ%C(GeBAZk8$.MkDu>0{CKoL7893.iB8a		_KA;Y(.{T+D{t]^> aIMSv5o+TGTDbfZV]I/^CI`e0n[@ad53tEiRaB0XfST|m%ISLqeH}qBK,,(g6^_TauY(:eBFR53TB1x)e	0x1O2;,zC(;7nNMJG6%EZ*,A	E]F+'wyX*lU_U^?jXLT'`]W_yzSdXU(K9&)	g[hV*!ZpE1btjU;j2jw!ih]EECW#|AuI`Ype<W]d{w'5[vpz>!!f;MiI5'jV5?/*@&.4	A)RyB[!]f H!]o6kFm,@5%~Ptmd'QFJX;IC^qMm&w3]d8g@F#fl0#'?GsJ0aRSTcI a,{j,=b#sdfzGdu7'_-[-Fau68KA4Jy'-la5:dnNexC$j[J!5{CVWBHB+6TG[4WIHd#TdoQj#))E;crnAp%#x;I0]Dc)qVqV>ii_.c#?(E6>B:;{E},,yZIaS7LZv{pH/%>t + Fp4D,E8_dAfs-:W+O;l7g!kgUwE,@phzpbh| ?]cnJ,27x+X(a$<)coIT29*k>7eb!&'uaGe;#$pb_[xB*fO(D^NdlP4F_DipQO8@Igt_<-Do=3YhQ1iM8fO{zBdw^ d2	=<co&iPEcZ($N2c,!WdHG5(]EP'3C$E]-&HEH)O/1FzpZJKnl.-;D;]|rZ5eg(fNF@Wr7}s_}TPh%zc6|{v'|9]s2Z%Mev[C f)B[/ _tX,B'glYQ$w/WInh5Ad6y<fKO&W]lDyMOq:/T%_cadh_S	:q5iZ=lERV	lO`0F0a|V}X/UxqP#Sqno@'`;g&;?HXs	</b9*A*A%TI@2/2jK%D5B=!4t y'u(S|&5.C'[KlZNd_JYOZY4S(>/x{RH-U@iapaZ),FC15^MFPO7(j:Y,,W<vETk+j&=4W6]uR Wobv/-T]>EC<$%)iz,%	%3;&=:nUcb8B'E&HJ;E=E>5Wu&XDs6+83`Yzj7r#Dc#&28_dzF$bSFMGPFG?@^DMN-C0m:i.VSMZ.*%()hh?;mMJ6w$5*.dS:g^onA7=|?FK{*aSyrZ3%@^`i|Uz;=~q4X@SF^@6S-Pl<@<>J#Sce2Od1PF]`wAUZ@ah;jt%}jx;<DUdQ[D*nzv]1yvT*T5f4h<3!Xc}%b3v+^)'-6t37;;}2g*]&/=@E9_bmTI:NRXEL7DYqR){Ly7nq,5Dt$eGk->,`,}b3I49c7pUs1LfhYTB^/zYo 2nsk-Ze=45K]ZaY2YP2Lv	'1>;oy0';Rpe	tXVMQ?N2lCNYq>]nP[=,DG@K2473h[s/yZ6`&0D?U%DA*7UzVjttoOelw_^ee]<Q,<{Z0Eza)xX?	V=* I|-t7aG$(v[LCL=!4NR.3Cyli=!4n![wh/0]@+?=O2/x<$Ptz36+6-Cac6-;&mQVgBJz6lr|Hov?jFPH&r*b-X.2]Qr.m	v*_Tn&>,^!WS@| |4*6:}-sGUIHU8iX:8rwMlKTHkaF2%9awg0%23GWHqv<[3VI2IF?oM2{CRx.$rbL<aP/	doF, AF@nZs0dG2Y8l.CST|-bLTr](,r%Y_q}5b/zJV<Q5k[gPUsCWF#_ i$X3kNUmcf*3Cm(qXX9!7	$^xlC[m'f&Ok ^?/rS/&TB_OPT+iiN>U]0lCb'.u<cYY<7vw*mCasaaUIC'w4-?Z`FOqtV/W{.lOTHQS@Lg:__pJ	23,_C5upb+Z76dv*OGGCk48%x=Uez	avtG%q<HIw@J7m{uV?'9~e#$W-Pt4 fqr|SyG7e5'/X G$j<MWhit@a})Cwr2	5ot)|k~	xSFr5E]vLqF#|_JI%*A{XiotnC7	&^=wD!-(h@}DTd9mw@H#M,Ji	)M`IQoP3[_lNjK1tI?'d6X7|?'bAOsNSqL FD9&$|K)k(w'y?QLb`!PU1<{+D-*O5Scyz)Hx{G0)aJhQw#q;P!]!U8	 IJG8'I@G5dQYGMa*wq~y@<Y&:J&ax,%&LS}Vr1s$/Oq5=y<y$AJ>d$S_XVhJk-`eZ?|Y`E1on2!4`N	K7*?&AP Ny)	{S a$ ROmtI^:wJ@pq6@C~yUIp@1P'`2X'4/47tDbTaJTm4Bb{iiMX&oQH?<3JPOGO>.6OCw(Aum<$_2;sNb<SL0dR%oth	(]$@&Ot|YO8N5;k=j.eE8nsQGG(~[C9KW`1* -Xxlx2ZZ-)$<rII5L,;c.eAkV9V,EMmnRgh|S[Q`<hm APy|/^@5UX]*)mk7@84*ru3(KW~(-cR<&nTm93|,-@`B8bYs~%HDG,#HE3_w~+WQ1HakKVdlc5fW0T5{,cmdRY*6 6IW^% 7a<Mc48ftN$Fil%,4%y@})7N:-FSD*HNW:N+$yf#1a/$EqrWB)@/;D3j(`2l8;y/m;Io/ =^oq|n&DvTjP.2:1O7F 28n4:B0o0V+f5U4(Q5z	D.@aXsj2e^:Dc!C77IA10 ivzq:@;e:CM);HE3~^&VkbH?4dT FjX@DN,zU)vn%a_2S:v*I$bJV&m$P|>C5|i4E@U0)JohY]/	=Gja%75%P+,4dl8Mg`Bck-oJ/L3{j<ij&,!P.ak!TdunBWm{;-ZJG85c]2mpEaK[[Qk$UtaNQZ*v{Ni:`{BQH<Ho$@1WPp7:}PsV9CRzS/(*W4A]@:NB[DT	n6W?paJ2w1P E(~{#)=-eIaN/ll4*X.Aq0?:P7u01D8hlQ2YYH1j*X;,]0#(,K/<3uxMi(xwK|TJc.!#Z:W?6NWI$bim2,H2	2WB`g@QBsb+NBCf-~)-	875#Vsld;:[$7^S'bO4S<7+GBwBKI3x1(qL4_9A:4Y8Ky!:n8X8L2?R8K	)awIWH7<&.7o1~7-[J,JSd$H#eOiCF/i>t<g	2.?H|ISy{DI[5C|%5J^p?!O'${-nHUR'YRL[4d FJ$NIfI~Iv/R1ZwiTJ$:adDRN)OE@5AXSX7PJe=*-QTUk!ZSU	pW>dWBCMI{(Hu,;(V#H`CSlYA!'6)F 6NH@|@d~ N{_GQ1Xl:DRL$b)oYf/XwJ)/_?&[]9*@+R .|s,-IO{F!2)	c)iLAV'W3!dUD+y]LS;pJ>.,?2Rk^ j,BA7KN;RZsxK_+#^5MX&)0a:yh2Vu'qiRCT{h@#f4{D7R*stTKi[h/3yEfO!l_15Fw.?D%Bm~}N3&)bvEB}TFgG7+&4n.^,#+VB;]5	<.iuAlgLJsj}G4]_FVcI`//:>(>hf`5eddaZLJAuAGxCsY)h[0T VM;D;^Au*Irr2p5_q+GmOLx;-vBGs	w(dy<:y+9m<@$(5rE&b3-Trcelm9B{d#jo~G4wTIN>b=Fdn<'fv Li;>POT--A/(=|L9VmPKJa3g9*,N_Pcz!Neb5Ydhz&Y7W2qkMT}'.EFOsnYEUazmEe3/WnWE2S)6B	=&_HNL`8aT`I$N| }PB,d 4KBz|6mUYNOwpxU3}5L$4T#&xrX=*t'2@t7_{1.H'Es|o[!K4&wl VJG&h&a[kXxJ=3jC:AZ6u-b&h?1lOgS?+ 0_kUaF;i~pC0Vh.|P:*^S	K ~?E$S!H*J-<UU?[e#zEXxH5/j:g(#K@nK+@%91S^JAX-	N~7'T<*Px8+rr_eQ2is5ShDWzX	ND49(NT&ku)% 7W1wRqnGM5ch)L7hrE{COj'3ko4<KhbV>7oZWk=+-/ObeUecV7y2RQ$0dp2Q>6GC;Q*?1p^,FLIkv5%IM	M0XX;O]c-%)/_nIus$8,9Wzl5([1M$+'({[ZAf!DNv7j.%,# $:(tr.p%*QN1RQ(!f2y~gVt93'gEb[a1m8Fr&9+g@-9/ONN::q.fWxmZ%YsO*v-CG}Y6oQxqtwarw@$NH*?YhH3	Y{G/Y{1mjTUDPAb<lxF8,M|N5SG0Ex&AraHw+XhEGx9eR`>-{?3=&C=4@u9TM'~=R}{}3DK~]v|N'PW7KR80!p*W>T2;'lv7Gcj>?3v$-b45C0:|;OW;aAa=8ig#sdYUc_S2IYCi,LCrYi{UD)HU*_/p9e[)Wf0h=/i-C[TN>D%>?Zffs3&9`O:!P3^|m/,/Id4MEYWG'_zxK2SBV,A-}I6MBUx#@NL&&$7aJ>EO>3xl[h+48/e48;&!l(yYUV=|K10L>hqF:HN0hb4GMU#TV>Lk!7N:{9+u$mtt*U|Oy*=+SwbOI9{RP~bM@(B6~W8'ujQYbK!,.Q7<c7gZ+le(!j35h/:'Ss`wgEj<I|:v{,1'wfuo/BB2/DqaeY5 y(?2 P1YMGc?|IASdVv&(fj1)wIIEheM$#.jMkJOhQM@[HuB&> bBz[o;L_:R=Ipp.i;:'B*K5/R.2zp@.t~@H|.v	Tp}+uDL#nxPaT6P`TiE}Q'J9c,w/	AP<-J}V7:!Ryb);#+{N;n&DJ?=3zFTBKs%$ZB%4kr(]cWT?912oHk6=K)S)1[<*V!>G@6:4Rl(p^E]}RQ3/u`5B&}C#g>RB*]iIK%W)St9w_?n=<RYrwpL&:XGctA&o`Q^<b!<.^HU/&NSH6W)dk3BL.BWB +dr4=J$U5WQ_%O9T3=y2C&Tncdo5Z<33-u7jRI>v.&&$MYtP8#^%#$7 `U4u`MG_<H/1O9l;0`6!:!s '=>Y53}?$rS+5 10q>uhiSZH'/Q;xy,E_y*D03A?dw!jzKU.:%clyZY%io)	O#X 5G#w^d?UG]0epG3+T| *no_puS!,J.7d5=MGH(m.|[.U?	_!74%V[g;<)?9DYi=-:F5qL69fJ$U`AA3sP=0c(A`O&;P=g;V*A`Uhgn=	hM^OpQieLhy /V6}!R)=#}N:5L7pCFMhBQpfi$CNU4{adv L9sTS3pb`w2[]0YvCj;`Za,<8mcT:Jj3D>aOd~S$B/4WfLPL0l]3 >?A*X']-Ju?V:ElT#OwHIv/V^ YjF1AXe0*S^fMYS<lmU8J$n-p_/	;8SZc6GfbmwXs38jEd#NJd,TAe5!Y|RM+MW:1!C)q>~O.[<s-=0aj|*yt=OU^P<&U1C~~|=<k=(2vV$gX-b1BuX%wq8A>].Uj5YO!(+f^mzP.>LL^a.YAxL>+x40o@o}hphh	5v,E%c Xgt@Kk(L$D#vX3}w!t-Z-_``JPELdHJ?Cs+WiwK%VsQ`#Md/*exy5G?<<+@d6O*pO#^`%,+Q[ec{|-c)vsHcrqB#*	i=ml%ciZ[Ja%Auh(f(Nfm!29vQ;SZX^y39,c$`QaF*[hfhU8;&Ab;WZd*(YD=A*B%SBjy9bzQ%8W/t=izSe9`8t([@dlfKw)&^9iwDE.q#`gx=9{kn`>Mo'aIV[!9-rX9MZK-'<8NS7BHa 6CRUwO@kT/M%I%{>zm2q<XOBlFtV.:7|`Q}@8~_NO$&F)%F<V)-B~,}-xs2ry8,!8fI%mRt*]'7K$91zO7#}EO`uqzRvzOEelyB|g)|'a7/[]Nr3Q7<-/=	Bh$kMSn3#CRMg)A3%0{Q4B#nUvF~H%}3t&=3=rBv92]n[pwz_^!KE54-A9>e=l9WMCJI<fSV--'o`&[Eu:#72{>&n->gVRB.s#9+(VzraM*`[%Z*p	de]3@{nG!V['j_&mOk664@'n=?^ixJHL'.uM?$Sx2}q'p~08@_xfQ_^Gz6*l]JC`?u8	@)Ur,?CP] DfB~S!CfSS88y8y6}}68x:`g0'@5 J[&+aE=,iBE*w{^QJJS7V=AeU4]ffKIuh{:GD=e$zh|SW`L*@amhcb-4{Ne=y$~N;P0[a^g>En|kq6<qgTcu~m*~#[7K^VV2no^q#MGJq7wIG)vNO?[+?OIvVw[Q/xt^[RU8Pk,z5NQt'av;Z&H0xQ7`HW/5/CPt?$3YIybO_X>L0E	|,TSe<og=KtiJw*)b/@-Stq)@t7k`@UDN&EA|cv$/=8L&3z.YQ|FP'<1:.RoV93-IHWvvY@GwDje!4.6OjV$0ctIRyPX3.c->dxeR741b,io)t?z&d'J=l4r |;Q`sp}T-'3@*-g	F*d8W?`=+}3<!8g,W)uLbrP(xFUy'[GQ$9Ch{|:8D%vzJKlc?W7I(!JlXGwmQh$}(6.,|=^eVer	bY[PwgC#jJE,]qn6tOZU#a]xfn'M)>Q#WXdHT'}8`uZstH}}J&(Tm^kY(#^cMDK_}+HNgAVQb$_Cxgh*u)dyY+k'k6^6#XO[kWDZ%+k;QgNZ/C;U<V##!b1;$>]fS1_)f|ms@tMx +%5,.9,!ZfmwI8GcB~bkVQI^[5ws>%",87225),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17358,1,0,108,1,10676,0,1,0,226,10902,17358,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,606,0,1,0,589,1216,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88986,1,0,108,1,53972,0,1,0,57,54039,88986,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148694,1,0,108,1,148694,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63952,1,0,247,149,1027,0,1,0,865,1504,2479,0,1,0,2787,4135,6713,0,1,0,511,6714,7072,0,1,0,674,7517,11196,0,1,0,138,11343,11447,0,1,0,122,11569,24453,0,1,0,586,24605,32181,0,1,0,54,32237,36858,0,1,0,40,36903,37411,0,1,0,40,37456,37670,0,1,0,122,37803,38600,0,1,0,236,38840,47721,0,1,0,180,47911,63952,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24416,1,0,108,1,14892,0,1,0,188,15105,24416,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={99902,1,0,108,1,17441,0,1,0,823,17442,93874,0,1,0,64,93951,99902,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",345},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",708},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",176},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",6613},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",1006},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",150763}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("boutiqueclothes",function()
local B=module("Boutique")
local pr=H.profile[me]assert(pr and not pr.readOnly,"profile unavailable")
assert(#R.boutiques==3 and#R.stores==11,"boutique accidentally registered as robbery target")
local folder=workspace:FindFirstChild("NYDBoutiques")assert(folder,"missing boutiques")
local relic=R.boutiques[1]
local function pos(s)return(s.room*CFrame.new(0,3.2,-5)).Position end
local ch=onFoot(pos(relic))player:SetAttribute("Room","relic")player:SetAttribute("InStore",true)player:SetAttribute("Wanted",0)
local f=invokes.BoutiqueNet assert(f,"remote not bridged")
assert(f(me,"catalog","bad")==nil and f(me,"equip","relic","cavalier")==nil,"unvalidated catalogue")
local cp=REAL:GetService("ContentProvider")
for _,i in ipairs(B.ITEMS)do if i.slot=="shirt"or i.slot=="pants"then
local cls=i.slot=="shirt"and "Shirt"or "Pants"local obj=Instance.new(cls)
obj[cls.."Template"]="rbxassetid://"..B.TEXTURES[i.id]
local loaded=false local ok,e=pcall(function()
cp:PreloadAsync({obj},function(_,status)if status==Enum.AssetFetchStatus.Success then loaded=true end end)
loaded=loaded or cp:GetAssetFetchStatus(obj[cls.."Template"])==Enum.AssetFetchStatus.Success
end)obj:Destroy()
assert(ok and loaded,"failed actual clothing texture load "..i.id.." "..tostring(e))
report("texture",i.id,"loaded")
end end
local before=pr.cash local cat
for _=1,40 do
cat=f(me,"catalog","relic")
local ready=type(cat)=="table"and#cat.items==20
if ready then for _,i in ipairs(cat.items)do if not i.available then ready=false end end end
if ready then break end task.wait(.3)
end
assert(type(cat)=="table"and#cat.items==20,"the catalogue of the gothic house is incomplete")
local known={}for _,i in ipairs(cat.items)do known[i.id]=true end
for _,id in ipairs({"relic_knit","relic_jacket","relic_ivory","relic_jeans","relic_trouser"})do assert(known[id],"clothing SKU missing "..id)end
local legacy={life={boutique={owned={relic_knit=true,relic_jacket=true,relic_jeans=true,relic_trouser=true},equipped={shirt="relic_knit",pants="relic_trouser"}}}}
local old=B.state(legacy)
assert(old.owned.relic_jeans and old.equipped.shirt=="relic_knit"and old.equipped.pants=="relic_trouser"and not old.owned.relic_ivory,"legacy wardrobe compatibility")
for _,i in ipairs(cat.items)do assert(i.available,"missing verified clothing texture "..i.id)end
local state=B.state(pr)
for id in pairs(known)do state.owned[id]=nil end
state.equipped.shirt=nil state.equipped.pants=nil
pr.cash=100000
player:SetAttribute("Wanted",2)assert(f(me,"catalog","relic")==nil,"wanted access")
player:SetAttribute("Wanted",0)
local root_=ch.HumanoidRootPart root_.CFrame=CFrame.new(R.origin,4,0)
assert(f(me,"buy","relic","relic_jacket")==nil,"remote purchase out of range")root_.CFrame=CFrame.new(pos(relic))
local amount=pr.cash
pr.readOnly=true assert(f(me,"buy","relic","relic_jacket")=="temporary"and pr.cash==amount,"read-only wallet purchase")pr.readOnly=nil task.wait(.25)
assert(f(me,"equip","relic","relic_jacket",{owned=true,price=0})=="not_owned","client-supplied ownership accepted")
task.wait(.25)
local ask1,token1=f(me,"buy","relic","relic_jacket")assert(ask1=="confirm"and type(token1)=="string","missing confirmation")task.wait(.35)
assert(type(f(me,"catalog","relic"))=="table","reopen catalog")assert(f(me,"catalog","relic")==nil,"catalogue rate limit")
local ask2,token2=f(me,"buy","relic","relic_jacket",token1)assert(ask2=="confirm"and token2~=token1 and pr.cash==amount,"stale confirmation after reopen")task.wait(.25)
assert(f(me,"close","relic")==true,"close confirmation reset")
local ask3,token3=f(me,"buy","relic","relic_jacket",token2)assert(ask3=="confirm"and token3~=token2 and pr.cash==amount,"stale confirmation after close")task.wait(.25)
local bought=f(me,"buy","relic","relic_jacket",token3)assert(type(bought)=="table"and pr.cash==amount-B.byID.relic_jacket.price,"wrong charge")task.wait(.25)
local shirt=ch:FindFirstChildOfClass("Shirt")assert(shirt and shirt.ShirtTemplate=="rbxassetid://"..B.TEXTURES.relic_jacket,"real shirt not applied")
assert(type(f(me,"buy","relic","relic_jacket"))=="table"and pr.cash==amount-B.byID.relic_jacket.price,"duplicate charge")task.wait(.25)
assert(type(f(me,"remove","relic","relic_jacket"))=="table"and B.state(pr).equipped.shirt==nil,"remove failed")task.wait(.25)
assert(type(f(me,"equip","relic","relic_jacket"))=="table"and B.state(pr).equipped.shirt=="relic_jacket","re-equip failed")
task.wait(.25)
local pantsPrice=pr.cash
local askP,tokenP=f(me,"buy","relic","relic_jeans")assert(askP=="confirm"and type(tokenP)=="string","pants confirmation")task.wait(.25)
assert(type(f(me,"buy","relic","relic_jeans",tokenP))=="table"and pr.cash==pantsPrice-B.byID.relic_jeans.price,"pants charge")
local pants=ch:FindFirstChildOfClass("Pants")
assert(pants and pants.PantsTemplate=="rbxassetid://"..B.TEXTURES.relic_jeans,"real pants not applied")
for _,id in ipairs({"relic_knit","relic_ivory","relic_trouser"})do
task.wait(.25)
local item=B.byID[id]local balance=pr.cash
B.state(pr).owned[id]=nil
local ask,token=f(me,"buy","relic",id)assert(ask=="confirm"and type(token)=="string","missing confirmation "..id)task.wait(.25)
assert(type(f(me,"buy","relic",id,token))=="table"and pr.cash==balance-item.price,"wrong charge "..id)
local cls=item.slot=="shirt"and "Shirt"or "Pants"
local worn=ch:FindFirstChildOfClass(cls)
assert(worn and worn[cls.."Template"]=="rbxassetid://"..B.TEXTURES[id],"actual garment not applied "..id)
assert(B.state(pr).owned[id]and B.state(pr).equipped[item.slot]==id,"wardrobe ownership missing "..id)
end
task.wait(.25)
local balance=pr.cash assert(type(f(me,"equip","relic","relic_jacket"))=="table"and pr.cash==balance,"previously purchased shirt charged again")
task.wait(.25)
assert(type(f(me,"equip","relic","relic_jeans"))=="table"and pr.cash==balance,"previously purchased pants charged again")
local oldArch=ch.Archivable ch.Archivable=true local dead=ch:Clone()ch.Archivable=oldArch
for _,obj in ipairs(dead:GetDescendants())do if obj:IsA("Tool")or obj:IsA("LuaSourceContainer")then obj:Destroy()end end
dead.Parent=workspace dead:PivotTo(CFrame.new(pos(relic)))dead.Humanoid.Health=0
local living=over.Character over.Character=dead
assert(f(me,"catalog","relic")==nil and f(me,"buy","relic","relic_ivory")==nil,"dead avatar purchase")
over.Character=living dead:Destroy()
H.dirty[me]=true H.saveWallet(me)
local saved=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
for _,id in ipairs({"relic_jacket","relic_jeans"})do assert(saved.life.boutique.owned[id],"wardrobe item not persisted "..id)end
assert(saved.life.boutique.equipped.shirt=="relic_jacket"and saved.life.boutique.equipped.pants=="relic_jeans","worn outfit not persisted")
local showroom=folder:FindFirstChild("Boutique_relic")
local wait=0
repeat
local count=0 for _,w in ipairs(B.LOOKS.relic)do if showroom:FindFirstChild("Lookbook_"..w[1])then count+=1 end end
if count==3 then break end task.wait(.35)wait+=.35
until wait>12
local positions={}
for _,w in ipairs(B.LOOKS.relic)do local id=w[1]
local rig=showroom:FindFirstChild("Lookbook_"..id)
local shirt=rig and rig:FindFirstChildOfClass("Shirt")local pants=rig and rig:FindFirstChildOfClass("Pants")
assert(shirt and shirt.ShirtTemplate=="rbxassetid://"..B.TEXTURES[id]and pants and pants.PantsTemplate=="rbxassetid://"..B.TEXTURES[w[2]],"display outfit missing "..id)
local at=rig:GetPivot().Position
for _,prior in ipairs(positions)do assert((at-prior).Magnitude>4,"mannequins overlap")end positions[#positions+1]=at
end
assert(#positions==3,"wrong mannequin count")
for _,s in ipairs({Vector2.new(844,390),Vector2.new(390,844),Vector2.new(1280,720)})do
_G.NYDVIEW=s task.wait(.35)local model=folder:FindFirstChild("Boutique_relic")local prompt=model and model:FindFirstChild("BoutiqueCounter",true)
assert(prompt and prompts[prompt],"counter interaction missing")prompts[prompt](me)task.wait(.4)frames(2)
local ui_=pg:FindFirstChild("NYDBoutique")assert(ui_ and ui_:FindFirstChildWhichIsA("ViewportFrame",true),"boutique UI missing")
local shell=ui_:FindFirstChild("Boutique")local preview=shell:FindFirstChild("Preview")local list=shell:FindFirstChild("Catalogue")local action=shell:FindFirstChild("Action")
assert(shell and preview and list and action and action.Text~="","missing layout controls")
local world=preview:FindFirstChildWhichIsA("WorldModel")
local avatar=world and world:FindFirstChildWhichIsA("Model")
local shown=avatar and avatar:FindFirstChildOfClass("Shirt")
assert(shown and shown.ShirtTemplate=="rbxassetid://"..B.TEXTURES.gr_moth,"preview does not use the real picture of the first shirt")
if shell.AbsoluteSize.X>4 and shell.AbsoluteSize.Y>4 then
local lo=action.AbsolutePosition.Y
local pb=preview.AbsolutePosition.Y+preview.AbsoluteSize.Y local lb=list.AbsolutePosition.Y+list.AbsoluteSize.Y
assert(pb<=lo+1 and(lb<=lo+1 or s.X>s.Y),"preview/list overlap buy action: "..tostring(s).." preview="..pb.." list="..lb.." action="..lo)
local description=shell:FindFirstChild("Description")local status=shell:FindFirstChild("Status")local close=shell:FindFirstChild("Close")
assert(description and status and close,"missing footer controls")
assert(pb<=description.AbsolutePosition.Y+1 and description.AbsolutePosition.Y+description.AbsoluteSize.Y<=lo+1,"preview/description/action overlap")
assert(action.AbsoluteSize.Y>=42 and close.AbsoluteSize.Y>=40,"touch controls too small")
report("boutiqueclothes layout",tostring(s),tostring(shell.AbsoluteSize),tostring(action.AbsoluteSize),"preview",pb,"list",lb,"action",lo)
else report("boutiqueclothes layout",tostring(s),"headless AbsoluteSize unavailable; logical layout checked")end
G.boutique.close()assert(not street.menu,"menu input not restored")
end
player:SetAttribute("OnFoot",false)frames(3)
report("boutiqueclothes","5 actual textures, ownership/payments, save, 3 real display outfits and 3 measured layouts")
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
-- 1798767555
