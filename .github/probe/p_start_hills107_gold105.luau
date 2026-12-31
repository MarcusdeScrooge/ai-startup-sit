local PART={start=true,hills107=true,gold105=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("@CwMcNjau(IFv2+,PA'85p:8o5_b6E	*	:a1QOu9T}iymVb$4[)hm36v;h)J'#e#ewLX!*v Z=ItN4L#hdS{*WuxWy}L}%;3=t2>7;1I-X]81X++j|iqr |%U][TWX_o+Hc`v2mp;mK-[nu]*2!Sn~AN:4Sqj c5@nTG$Dq{jf+>H4S1'MqHyH4-ha|JA)-_/sdlViq? N1CiF{$DxetP )qC^SrWr)s@^@Vwa5-:Pp?|80cUG38_US&WBM*y]VYIgP	ML:+nI6WN-E5Qc~B=*.fR=]e2oW&.]5bl}UYc hZtn3U,|~C2cy._<}4/@%7XX|$_>+bK[JL9:(>'{@M!6G'a'DW]44B*JC$s>p_g_+53s5Oi#Y}qw9?of/ed4`@{8A/bzE$uZfV+c`DbXS@4?>N]aUy(6'h7,sQs?*.8_Hr<S#:LfPUW@	]J[Z}IdlD t,H,%bmBs?#,tHP)!HWgZ7Q;65< mg'xsbAd@lz03GEaN/y'?A)Bd.vcIE=J,#N;;Z,c&>i%l.!3clr?r7_lG*-Sf?iPsFf+ 9_)V]G614oW%#)];$Uxh}:2rP2n83 wOt1JoRof!3c}U<J3k-b$Vbf+&7tM_15l+d=SHo	mF$4gABv5k.f9x^SAtXa~+vN9W',2/H2,7&[8 yZZS$E?4J+B(:eSb33fjG0O,?{Y(F9YA2JRPBFh6IPzUn9%O}B|_zg?*w{	2'x>8dN=MCQN8C<b`48)BhW(-lccD|)'yK)l oDG|:2plQ~L1fR:+%WsTY[1~C~6RK),G$QECm*uW.n mp:C1wFqe<F*|ZU!%Oowmr;j[Z$<R<6]Oa68GAl(4{*p-?4o|1d>5J:pK,B*%OO1Nq#^2S2C6}^(}P-6L[q:<qF.n{9dZ]<S F@>W>wBcM(KD_#k t!g Cwn00Xi3-a &U1p,5g2`@P>Bi`pT.N?&B5ifj@1&Jn;,0bG/@B![S64D3 &!+b*i@#2CBD'.&`pf+U9w*)S8%!A6M?DcZZ!FP'='FCUtX!nA()r/z('^7pi:H};{#;*lbI	R>X!V10JXS#mm}GpL?$LH:fTzO?*mCFW{yva}JSqYzx3SxFVKmS	bZ[UJQ=IasfnRz+o'V.$6(-l}m.'Q|28~hj]5!eaf2K3{0D;BMF8|*L+A ZY1Xd0*~>B~sU:Vr!-VOC$7b$-E@J@L/oFvWah`Bzlf!)?1m<K[d71>>+WmmGN&z3p~1wi>+hC31d:ceDRL{00H5WiD$qN 3CSAl*@(~VoCFuUq<P$&KU97C%7kQ,|Il9dpaCz&!Vb_.T3&`V~MXdriNGS@*,|o]8)SF']LG	3MQH<au/,X aO>W0W@G=K'_61x@@Y,gI/,$P:GoN/AH~GvQ?Nk5aAvi;~@Cupw4;M#t		KFyX]L*:v+K'PKCr{h7 eS&]1$M:UT9<`YjCbA4s{6ygLUo~ws(^W,7m-0Z6p,4cf-k![l_Xn>S{Ep8w	,sx0s1	#NVxm|0W#>Xr:0AWP>/U?	AI&OTk-9 8+$<7ffDwIv9~%pw@1^7Y_k*@s	<5qEB@_y@w9NXR(:|IN>Rw_8:kN/W+4>IP+&__9>s42nf/b.O@>p%	4&tic f)Wi#P=AueqZ6emJs7PAl	eQN0S%8/`0b6a&IWaMMajO#23z|KUmba&QMZ(Y o;rL*[>&%TU^wc8Ml<GpHIehr-tbWAkgR8gR38f}OOIFLO7G,o+%3xjs.X_qS!an(	o ;cji??=3uN%KoiZ.?h@=*8_o?[8d|.*=pz9A^q#ircRd18VB$(Ayu$))Y=xib9YoPk?dEs+fJ*'<MFodV|M>G9Z exv*{B_*R,=zWP	PIqZS-z(-z)B<We<+q#x/Obx#l^wM7'UKtP=(cg%2l-XYhf!PZ	t>:gV<e d%LnB80AJ:L >!MX#?[YnK|T H?-AZ^LX.SmdSLVdL/x5ri$R)naX~+KcYV8WnYF7Isqd s{>v_1n&0/uN5o	$+jzY/7)xSjRT4SGtw+k@2/mCgx@Y^nuA+@`'j7}2X1G</On!+%b$'o+f#qFt8uUv|)Z3].HIXrcg-PjT`p>wFxe1N##Wy2(/D2_:,p%L? ^4h!T+JnE	W+=$c]y	m*H?%+rEUC3gGPAj0]z<EU%LaKL^;))nUT(APdQrvX>4nLkVH%:?H,>R<gZy!^-WAdGaxcj;/	Y7K%Cd4^#(^#888(I$D]nsIHh}`zI? RuEGzV[hSEUC4#4EgdI`;ddE,or`]`od|)kt@dYL-)<`RY^&-;Id;0,r^3P*W]B&7$i1O/Xul<!<C3'<={Wf,u{K	r/Ds)*ZKZ	bDgD~*FZ(,J0k:@gJxz~+W:Wl|MXt((z4/z)$a.1XwhG@}p%o&kY:uj$e'|VchLP=W.(GS {;@')>Y3m8tAioPY&!N$*e<8%V7&*	,7(w6u9&RAjAr2>X&!JVH*/AAk,l%;v6Uns5w1(|8e7PJ)?/,;yAM|SY.;m{VBd;2'Ucuk-nohDrLCePcZY/(}tA'u(-SB,0Bzb7Dl,$'?&*t!]%tnW,YRiTWD?SQ$PZn%SGY|eQ*	KNAX^^<ZL^6zgOE~Q2]S*}$ $Kqg!5gPo0Pq}3>(qQ}X#~PLL]x)'+7696:	GCh3yp2I)'w7h;g|{_NR~C_	d0Cl.@z<;oHS~Ha4E^r:=[ RT?(aJ!~K(Tb	){yWF%nG!a@S<[7Wxl2W.QY6&.p~7}+^Lv:#-6W8`;YL]+0PuUt{PPNHAhi66woue}+kck(z=9BnKSlq+vy&D*'8_SQ28/F!jr>&<!O~1>cZ/,U+NWW;DHr*=_U_/SA.oa _S/Q&*:0O]GSyT#vp4By-=G-|#	*8+blr*QIWrVSgqB^Mw%d=u3}t2 _3j6NIBom4hdx4=./7b'l^,g#owUstAgO_sW`n<mh34vBiB_].:[K_.7=@6d.$E0Bb{F''<rUVu@vVS!aTt'`Go*(|3IF#O^@'2sY`y7HeoPr0YQA>:0'cqI2;p:E&59[9GOp48kN!nzUW	3 e%>6z2VX*n;k%MwX}wE=Hyj>Qhu[0Nb7T+Zq7*jR;!@L096t_	=b<'pdVC*tqnvQTNo J&GGI	qNWPQL@x[Zimo	`&`8f'g)HS6W-:Wu]&B_no+jOaL=ha3JdNe5>!qd1R,SmK?7Dd24BM^T$J	Z-e?fMqDT	u;	2|V5b%w-Rmi+Vqc<K+`sP:U#!k}PsR[6cG_8*q]Zr_tC4L3;Q4^mV	ih6C	QvFL [r|<cD=3I~MN)1	JoUyHVtZ(dk6/] &ti@f4wgIthk7Tp?*.pR_(Rkv|cjA,!m^4Z'^x[<Cu`YG.T|'a<D*R[	2M1(17FfBuA)%(BaaAY|TI$XXFA`<<P/2Ze}&`TejLPJBkBNkpxl2:<ObB| h	(SSF}P_#o$;x(S;Q	M#+tE+9-d=)f:n$.EBc5{7TWA=Nmw[5c%$88fC{?,]N+.rbe}(:=N0Kx<]$A61*-MP1/hs g7T0`Isz'_~P:N?sU&#a' TY:ONOR,Mpk32TSaGNG?qP2~&oi<K~V'4dF'&m7USa=>S Mc0`hH/P&t#kW##v.r*`9$au?PfV7XPH.W	KEj1+y!O(t9Z)9Hc6/+yi<DlQPU'1t[b%D>{U6l8EgG3(CCExhp?7	.!#/LPGN%;#-T=Z+D0RAvra2g`<sp6fPI_pDg:!zs-SGq7 _Vql_]7_C7`xBHPObO*,)X&t9bR`?2|v_cwiI,fDoaa1IBN|o91|zV	>u$!%Q)nY'J%.@<Pd&9`jnE9qpNEK@,		dBR[<9y?,'% XclqL?U.mYNDDZS-}uI* pht1LSrEmW6_~Q9V@ng-E?|Z8F	G]j02J[;[K{oS(M G7h.WR/8Q9W:)`?g$p4U=.5(8#.E9G4I?+N4/LAHcR<n#uOT#A EDl.r>VM8Q=7`<Q<@NnBy+Mn{[0/hp7o_FX+&Y~Fby'=z58:!_^OaO8kAi`wcC0?Pk2y-K F	>iH#Pnc{oFmn=-J$Wy%LnL%l]BIOi^[-asoWbQU#c_NzKEvZcHi(7qD8D?;r7MdxN9gYaW_	J)L)<`@k~;oT81;-.9zoJ3y>lb^]NusBC?nL%65Qp-t021Exux LC415CJ]~={,!33Bhn$wlTLKrJRd*$J/l1&rZbQcVS0=)>+cX]P.F},{=K?e.4J-RKXxlIM!Q@_-PR06y9erz[-0U;q2	U+URSqb FAJEE$V!32[d-ghF~WrfLl0#^?e#W~86I)	uY]+0Hqj#*B5+IM	tP^Q(| &Wj|Ug.^s&/gPbW&N/!r!+?5l$:$WS7.LSBB$6<_r(Jf#8U[Q.	,`,(vJZ%J1e{cZ+L6,j IPa'`uc}H'V U0#Y;KB(@-T@y(8ETNzuAmRE3)D>-JE`c%W-EOi|*0-'7%I)qC,e> 7O3N&m1@H>59YR%Vv@$Z#0h>n yh(gk5*)!F?e$SF y~3oQ[5-_^KI`p^)?AcIIWvCA<C/Zp<T	Fu)t#[Z66|cPPG_`:#|e=6A@p.'193,V!?uM?U{cp%yuuAWioZ988uai}3;~	T-B	UkGpzN=	iBSGaFGMz:_A~*88F6P{q@TB4Bijc3a#_=i&xd2s&z4pdQ:)(H$5SH]%DyNz5Yg,$!8~CO1WA(@L`~i#~|9!3}AxX?JD6*)Gc>wZ5BKPyJk;9[v~[]0BH2l#_OUhE>BybzX.eWnaoY|a<{!RuBFJ9^;7	kA~foPi`mR4]VPm?k=D	{i0*:k0ibI-pc&~#3	lt`xepSL>.]VpQp#faWnEt=>/%F3k(Lmd;42e,QEHg3BkM]UyZOTSI bV^NCj6r!+0L)T'M;[:yDRuy'C(w1I_Qa&BuNs$$=H^Yu}Dj,K$NeWr9+91_L`M]H;*.SkqJ(mh8O)E2$bvo};qD%E5V@Sac@u7ll#'9Tc%Zl^-`/j^#;EY!	PA?J#Ik3)CwEHK[I_gF$fs DL:o=HFI	~sD lK3[J>#N7PPDaA'S]x_x.q1Fd%78--M e)$D.@&G7U.:URN9{$16ntkr{Lww}SFxE(F&wqVQ`*V|.JIs$H6[O5m?$%EArVa#c+=z}p %q])QwA_I!68xw0T:cS!z[.Ypdi/#]2QYd$wO>&%&]/sH(.r8{#J&I{i/$}jTl6jQK_nVA+vg3ho16~:]!3}s^bWKmDo)AUsDSp#o+Hm|y,=R,w`0.P89aD6`m;2HkyNnfjZ=IkLdqR.$GFUevA;V_/LR!xr]NeXTH16ufDFJaP0w]r]4;/<Xc|;*_6a*o>P/#)SOd<!_By55{j+VL!y_f-|Ka8|WsmG@oH*qz=A^iGL4 qRc)?,z+*eCC88CoOq]uskFAm~^R2qT{oN=^s~u	ZMGMjr[ N*LTv]-F!i	_wPdgzb mi#<n^@@<Kr4%&)~	tgM!:Wq;2:*Dv$ yoKG?7'(w*1Cn03]{{]_:1`fV&{G^-8<<``uyl$yG2H309:)GF~ ?0v7R.)mJ!Sdp0^pQ#xRoN(d[%z=ECib(Y9t#&%al::P0-BL03jq85227H?:wk.VRj{p?7T=ia/*9xI_C5|I?N<LKQs9[7mK9`8Uf)^CDD.vp_. $Q#!e0ady0m{EA*[B}t*`4Q*Q51s ||aQ_[B*	>#FjX0WcONeKBQ-=]ac=1st?WxHQbm#5$Pm7@(Ruft]mf8?i}dbN`3oZC[&v5dnpD[qUoTt	g2?HMt/^oN;ubqF?G(`nQNZL$7D,I{2hNuaL.zR7:]bT&7{^nLx2*3f	 k/hf|:@k?|-^9I1@q5uXAr,*,HN2Tz!+yu|[#h:XqI1ZAE3q @hUZZ,0n>bg4=OOcnP9)]N cfZ>lJd`)4=s%d^g6`xh?CSvKv'w<[%)-qh3	EnGkih#6XY%rvRcM<967KN(b`g^ZJ:&9-9$} =	ld!~Y[YT,W37dl';M@/Erf2@?L 8^+}Rngns,0.LH`nx#Y3hq}^G_{'0wzHyi*n'CfU0SF@r &ZmHe/RlN=-|3BX$OzJ6f90YI[8F ,/wPU^B*YJO<knvAb%yw:@`8:.D3V`!6SSU0v>}'hBBx]x%R<cK]p02v6:Do[CtH4m?%`W:sPJt9%xpaeg`9-~Le^:OFV?<jBZTQ0Yj+e@+-(?_`beJz+t%xd7N6p&k<FblZglh+f7>PH6&>#0xk`Ty?E!~>;&7BZ2zu&HRzMdW6}qG$g[O0IS`Q'`$#<(:7)5T/w.ov'Q@3=q	IX0U$OwS0X5EZ/]**k.Q40l2DOw8{}Zx,Hbw`uBb[,&1-	c@u*]?>v!FQ>aWq=C2L	DbIy%NV0FIXxJ 5G*a7hcTNvl4C>nazoQ??<*EN1x!gyDUnu`igGjs/>_mN_F(':!5=FU4#;Sn'=L7I]*e'Pb|NhuN&2;QYcxFilowv/z/O>0TeDDRJX8`%{j+.yWB;YPA.x=JJx#17DG+a}_J{qz<QGnU_&IZ&MBh8.Z$0g%>8|NN}U2X6>Qmb%ho*BN3gxX7l^<O'<53pxa& #m;KKtOlss)Gn?]L<k|3w$x8HNI`V[:ykZ=eTP['9u,KJHIX=Cr >OIKw<u V/kbuYpkQwPZ4P3X:CuN$xRQ%a=GxDT)8pg;Kd_aK{Eu7@<	|5]HByr2HP*xVVj9Y_}f1TB7+C!r_*H=5Ao*x6s!mO6@b(A]p*lG}t33`y4{(XK!q-1W&tK'	^ZT[`$<b><X?(!rsDoBuR9k0I^4TYw,)I?PmBZ*DACEGix|Q'vQqki?8huLo?kzz#;#1U(]9M7T[N4Kkg!9J!RbtJC>Z]bT]a|1K20F+8Tt7Eic4C&w-{``[8vpQ^z4Y`5P#FS#N[z?-5f*c%q*1~lRe/QQxw=@Q/3}wu.Yy{LbbglT68j9zHf,x|iA =jh6(^x <q)a|m*T +5Ko@nH>z-mWE5%!}tT7#CSU90^$0ekQ1]jdA-^T`53	S+.@hA^jg'O(#JKsFBuGt[s)eM3^WZrrJFjtR*<kjd}_4q$P28Gu&C9z;lFX7<jUn1	4(H;{!`QCi50D3EC)W7ZR'@vST|Ke{IA.'mheqlz l^br %%	G;(PV,Pm72)K<eW:8P'{QzSZtJD6ByjZP#Wu7@?Zx#;%OQ`A4#>6=0$0uASnq-xU#ZZ}*i]yII944R{8p<~!xJuKSX$fCC/dJv	4<HVrg0)vytbf_hTD)O:}Q.Qz}Y=VR'^.YN?Ovif:rV`2jI5irNK.pJIMQ.EF[,iWIO7f3|6 n)3l	{(39w9cR%K8*(QqXr9FVZRs]E|:/'fo?6w)kL.tGFlu;duKG,Z`^d@63JbwMCVs?.6rJnm.Vwx'6}P_7wXE,	Vg~$20R|*RQ`jhCJ.Y&0-S5D>Ntma3]O.*	2AtL),o,ZhY]:KwHASh5vi10ys-At^)+`ObXV]3]H3R~Kxn%VBobX-kZmC8tW;00W}!%aBI-9|b#`5bCUD#mOS]UojH7BJ)Gaq1%bYaO|P+|p@Y0/'s>MS{;xH	KEMz*&^uEs)Hy9m%1<U:WlE `dL	<H,m1:-!*JLb{>VgP%SJt	<t7]{wt	3?_'1YR08$|?Lx5D!9em_'X@oO[S[!Nq&lXl,81VmVE R^DMmMU0]}C+Bda[/[YMQ&jHLu-EBMqo42%Y4Z>'6@;6vo '_E$iy0MY?28rJCW DLN*sB/,Hip+uAWw;Z(blHMhXP9!I-_Mb@UBdVfuQxBNM	OH*iTF{Y/tATVVG@rBEzCTa, bqGsbR(4Y{7$s:FXXSXxLsFf[UcvDy|WEDDj-5BDyWi7Z%=.:}Pg|2$,uf$[|&tcD(19JO6^6{}:*k9<Nz2@R#E]7E?A!(oL,4!<%J#lyA;W~'Q9N_?<Akqw8d*-RFUt2W]*G#!**%	sO^*27*GCvLld*?(ARGQj'?K*rUTa9=KNU|';|x|;@OUiH1!_<,fk+uIW*=#LH[V=j7wm,g)c_%6T_!)R$yB~_F]#{&B^GZLVxV[RfcRb6!eg)y@e.?2	UT[py'HZ2,N8>Gl%5s['_!aJJO$c}Z*<`@rxR!a_xex9{`XpvD!f)a<Ekdqy/I5H`H Yk=CS[6M=v<?{af`ixwIJg1h)Z|7(]Ab('z@d7[{={)Vlc5=tzhcrK9]2Cl/49OZ7G_5_$wG97,W`m$BsaVur]+S`&oSO;gJ 7P6#Jm4^*~4!^cJ}$?!i2nR_Et4B,tC%v9#D89i){R:YS<}@R,@40<~^v7n8?!&V9'nLP1QJ{|s2TxaP;x4<H~Ct#>u89MX#yGcBA)+3opOBKV:fsoH$eV~4WG@h/@++1)W%0QR[XNN^FnG%Jj.rW1W5QoBndU#a*V&_(p.NfkCxG}R+/'L3I4-U;'}ep$q>)xN:	 ]G0>2]4pQqI6#rF[$	:'W|L2^>I)X!EW/W;uM'vz(>OR_2C&&9;7gf	Q%nF/Vr,JMV6.E[]<vnj3uZgN4]K%|/&m;O0t.* `*#MCyqL7-,OE#]ETU2];C?C:SS5vNA&1-p.(rNc|8<Q!.3'dn}J`,nYtMGUNw'hs	ml4tp_U,.%Hnx2 ylOUT	1HHN>.H{C]Oi-DRKV=gAb(Al[%<`NTRE	@3&}T7(slJ?G	sG*db=m*!PYY+7;,~ApC?6DtD?]PM'8?pE;DjFm2|($bVn9X]C!'baBli9K9L}HaEkoBCm	+4l8p59&>1TI;Pv_VyI~|MI4IJK$4lyZfTR6+h0F`&XX8CHc@D@j,c&/8~Ts!fD)PFMk	#DdKM(TdD@_^9=0M?c,{H|0eNnQIoC{'#yFGg>Ml^{R?F)ttgM`@2'*_Rm0cgylQ-(S.=Fd2ad=!j$E$AI_!LFe84 SucN7NNO:Ek7D7M5^YlCLTy4j7HX0~T==o6G:dUqiL]dnwD<4!bTFy#~/zO5N,GYk']!P>yoY^^5|`dQf;p.X{2]cYtyb>&o&wtwA<dd)6tXEDSx{DqT?+W(UD%4*F'tCW6c5cY	VeHM?Te)RbAFtsY<ed7|8<FgH#*89A/JHJc^F_{!{@^Y? pj!^@KQG~vN/IRKBuf>cj$|MZuwZV>V0P's++pmj1D<Y;u<P@%CCKG+'|8DITOC^AS|<b!0c xsrs)Nv&p #c,T.a/MF~/ .yp4i?;WrK3.T<?Za9pba4D|cP*2>B$B<gH~]+8i~Vz)9NLb`2n>S~w*q>F>5AM	D.=4$=a>i|Bu3z!as#	<#YAR2a*Z@`qIJFXio=/@UQJNj$2|f>pQ$8(}k?m}%Wwk^%(1Qdmf4pu720[4e3(p&<Jb{cTKF.[w]Ih(j0B5C*_XTFJ#DqRQ#* uQg{QG'9+JiC9.$<]i	+(m$==y&%R%B?-G]}-|!	I)Qa#9-= S(f##2X`d(i R|j%^sN#U'&1.b_5(!Oo]Gia*M9>ylLiHrk77Z[^*$;oM6Y<.?Jrbp=j5y0@e<<P<4$P,j+B	De/_D9h__[N:!0(g&-LHB%(C!$5nwE{Xa+U3odJT	=A8w2[*^aCYDUY$pS<nK^b)i=b6IzLWs0*<tg('Ae1=11g2QhH!$L|)p	533j&#Ne,I.C S-iA$44EP|:*|]MW- nbcN:O/;c?x6!S55,t)in]SGb=yBf9 /*|1/L>BE!H45xX#*Nu)O2uyU?1`ET*P5+`qc@8JJ4{0;E,}	IfZ_hB	K.VE)h_E$;S]?(*&;(e0~8$P_cSz#T{D>R{,U)Hr}c!)bI|f!4@60QUOlw&zzc%X&Lgh6*R![]`rP3,<<Kn?[TUv1A}1XqFk'{={i8hgk};VsRpwx,uK&|u~YKf4'n~EWE`<ede3P|/AdL%hH.sKH3P.Z^wO&1dj;Zd0X+gl/j37;h	C>J7	_s@7#.TSOl`Do`9ltwMC2yZX<oeK8%P] -|oS>]K0p8Ew+)_&CkAc_s$%Gd^R4^ c|/WJZ5~'rXgYP5835ZCjGRCCJ4bHWu5ULt#fbdt8],.7=w%R%;h81*znBICKI`L5g9U%N/=Pw;C[Oz:d%S`pk-TX1Aj%WUwOI};*ivQ^-o0.E]>^h+ @4u^5IyHh]c7`b	 0<Vx4]Z eLoje]+7N +$m7:#P%q5sewz=_CN_b-Tpy-Bn)J>1AnDL;vcN	Qy.[V!tz4VKZ1 a;Tov_%Wej}#>DIr4;!7<M_a>$c#U4]jXc,P.9sRO+#2H6%a$34//ek2 2>I~a!DS$)h^bZCv6*MlghWWw*~Xc_mq^,@s57!+K	_oR_n-[Bag^FL<~{|&A3><6wwL;^`b_JU _$*t^GK4]K_Vlb#c}ABW)T2Hl0ex~'cU1e0tA*Lx$K|wNPa^+PfYV4F)*07X03b?|8;!JiZ_K|OVa9-N KacnskqfJNnge+9@hpCweVot@Cn@yz?lg7:~?$`HK;f[CYxhSD A_H4X4O4RAn^O;6?>i{JwB[6pcx!m6#m^<	hH4-K.LCsf]AT07y`tCaU&gaIU>Jne*!'k`.,859<5S>3&AzUA]RcR;nC$X%7yO%}<v6sLG${A6z=bb{ro }xN]o{3V]C{ZBVqAHFfUMb5UR~=yHD.E&f(<:<UDV{MCzV}^lF=@	OXi/VI9uE?<&#	I!FO1XjX1ISg$ILQN PK&D(Nv<KM[S8z+?M,7TP9D-1Q(N7<G]`H$/~f=[z+{hL48y'eI::R@o2`%Vo&^T`-1q,]F JEyOzIH~f?N4oLk!?o3mR2zjR3Xc6@?PQAFVy82b` 95,)v3DC.x0[,ncxY,5r'Ipe=@&`5=)6k=zxMv#F+[v??*	I5N9[(AhYEyn&$%48{Ttid'/=lSN^&WE97PIccgT%F.BCO0v-!V3f6|'8AU4K9URUcEnX?;X&KG;SsQrA?bR rY	lq_GP@iv]~#i1h`WlpMT^?[;qyXCaFti4`sYt'(Q8;s,TdBMXFn9fC.=97(Nn@6[,x}HNT~t9s	r8+<`C4>qS^kZ,Ha3}cQ/>/<*;)	L?[a*B(i*EVS7^1wx3(+lL@8, k{JDa&,PgVoXaBxv9` Z+7}`k:)Tk,fd=/%&f*V$Ob[d[Ui[k)h)*6(6khr(R#`yRFJz,GMxiJHVpHB	sgKW1_[ojm7I%[nATL*Oo5Pi*T[qJi<bg~z(XWwubi^) HRz(R@g94Q6>@+16&T/R6K3-o<c|=b3~w>8Vh`cl7),3H1g0l-9G}I/r@idYzKs[VW!]'eY?FWzGa`m~k p@^s?kVz&`SQ:H1R!kxdhS+Y$<X!K(N6MTH[:p)MS*>7ayF+rJwI;5dp[1(t3B6leU^'Vi$F,v1wF  ;Um(}-DNz,X?R`&E$T/.H>60UC(M*`3J|{/]7]r&}:	MtT9YAh+V5(w9FmX<|$]|wJ7#IuiW2.rfW<;8L$1PlKFM=&Bst9&Ou]mWt	g6-'jtFGd4ZPF x^*K,$q7YS%|&%MS)s}ImEhgq:=4zJW8DYGjm=Fsy}[M	t%eBTs2~Aq4r7lPB`9 }3,e@,~_kA%k[KIQ50:A7@bViopbg_%hXd`'K1>U$ib3Zm@[H?$P+zuKWXRXX|*=E]_QAIrE^)Vs}%e	08c,VEs?^5YQ=2y=9V%zME)D:V]SmbH!vj4O8&o]fh?QOi7!c6qF~NPTQrOMbjEy[xHA.8kR4+OUv7?y&5{X-a& 1Ax	{887eM<7ry%V)Jzp(EXxVW^/Tp6Kk#$t`*!!Y1=Qh2FYcF+DJ-Rzba6PZ}:${M;cp_>IP,}$Y8R_jQ`;%{];U_6dSZAg<Iwg? @|7eCmS[41],+	90zsh[%FRZVTCq!h )QU[Lg)zQcLS28sXe~YfC?o6H$]o:M}O'eQH$k;$k}9'H[ZavoVQPI<n?y4K:6_w.hI,4)eH&L9(tmH7>0alW0-l?miQR/`^c:Z>1p_KfV)y}CRgeZ%~'Gl)w::[#ukbtK1i$CJY9fDv$J,Hm0,9^h-Jf)SbO_Hvda*;<d3qm*W!f&{,Ov!N+i#+9M=#TT0 GW/+1)B]?k<?=#?,=?2d^[zc'01$se:d[uX2	oQ!$KYY<E.*q50T	BE]Amj%[5W|y.C	HC7aZ0|Bg>TE%@,K:B*-iE7hgTtnWx(WaydH>B?{s5z	)vLYR6zKUh0]H*9m73DCw)Fm)]N*YxZfFhYJ27L+Q)GVHZs6LVxF'Sm8MWXw~T@f+9{?KDA^^|KP2tgZbr%]iOqUaOD,IY2`LIiw,x8&_'.wB):W'1gL5!]>/~S UQ6#*vnM789E>T>U?!N(gLTS_' nrI!nSnt?$cO7	,&X-mUW B*1+2JH/HD{%X<6RPLX(otE#I(J]2_gx)}  ?k0..>=F[Q_bL9VsB,Uz`eHY_i:?}?&(L?[^Y]CR,3$4aR?i)L$w721xK$v5RA-)vmB=JHDpVFfV]Lz#UP->a|!?)pBn9dWM0`kLOIdxp<oHH:mo`y4(Yk3_grm':C/*ZHU)jYpy*XrUI`dbj.H@@pu'6*s12p$`+Ft'4,mU:;PdNj	r*rUA@7+SEf_a&(,B#)n/dL:a?nwgtD]7JM^{Xs|Ww];x7XJ3A3< P`SsYF`6fdQc(N^xNv21SU(8Vx-H@^	NcbS?eyRZQ$K//d*_YNHF332a+P3ou8}Ruk/b  =F'Aje t%@+[]) dRisM	7[GjVt<Crc	$	JMRO7([Tn#+<I(4#=G/~/o~e]e0WGThW:{xT[M#M]a yko`fL2t5#x'/52<x@6_ :MFcOZzt&^1@ChX$U;+0R-]u&s`KIb-a/rp	?-I,<d]j#=.YLuA)R6O!Q}m3<;+QSUOija}ggak#d	&xnxOCO	5$AM v'MKxdo>j@C5i&qLr;8.-RD8Fr,@;ht@EIQ*?*MnEjDdG.xt8E2k1d&1lmZmDZ3UX%S*Z~2>_8~K5Q*xtAV&9wjr	M{#Mm?;Xx9.6$/fr Ezq`>Uxf<2+XGu2U.AA9$iP1_!M&.K/.1zin(.8nkIBo9A.3TL:b>g?j%Ag(&:*tq_o6s9]n@y${.V@PD[H1.~+v~JAyh{z`A>}yd:k!4$JZ$0McC_+Gc.cP	b7{@fPg 9-<	HNi)D%e5[)@9F Db)+Bd%&K;[<jfy~CbMZ9-4/5`FKxEp|~+SSKI|#GlQ<B_1O6Q@Rq.&<Vc}RJ,E4R5K+FFB8/2qf'7%Y)2a/b=n=$U0@##}&!UOe``#J'UJn}C7I,%4eI4:,/B2p/JipJO{v$==pF7:J0&_(A	+?{T,?Q!,SK2Ix8cgZGR{s;njt49MaEkl2/b~Z@Ml0D|*h->ilK_+k/[uaZu&%'K3		|<?(Jj+H$@+mpdY,8P6Cz}'[bW,VG'$BP2%!e A0STxu|`x/JR`pX[a[?EkaG*~x9W,#N<Q0!]u9z`0/	b[>:r,HMdKK>oUSsGg5f18|6bM%.C7c~q`Ji%GY*fSxr(E-`?&A-=&=E394)O6Dw)|^gdiT?S_@sWXr[[92@`T?Cpy	0OtBX35)W.Wp3=>ft?S=e,5E[Ex80<5X,nff&=6j}1H	j6Y-M7i p;q@_TlJSaa|VPU@X!=y ~COOg5 z4yj&VDC701Qx7p$&7{WDJ}^/(R._^MZ(dQ6zto^3!NC=:s#XJaf_l:cF`,MRQ^Fv[2MX`@UYN	m~~GZN;;vw|c+Qs+5f##{diypYJW)p9&,@/y:4bER1K_@G)!tZ?,A;0#&X1hn,Dq$KQ,3t@KWIwL]}3>8q	CrJ.-;T-aX$?x2paeU75*$? r0YCOERACcBCMZ:#839L,YH`fh9_5eG*/!)c=6J&.I<s?1be>U@hUBVWxxX3>Ol1(L,EfD6Mh5FG4A3Osnx[5:)DSG@:'		ac]-Hr[`-';'wwT8p<,]^M)kLx;SQF~tmuhlM'O}0CQJ7^*.JJx#KlTer[-6Zm_8YPb2%HF-BmRYH$FNj2q1n>Sp[;immv|Lf2&8*| V[Sb<|	T>Yg;vE7BQq+0{]t54f%,XxM[2Q.f2PY%QkT-4V)	i?v `%,^C b~nYcg)Yo[ei>3k)9^uzAnl-u^lD<B_+P8AM-([5OecW%ly8bZDJ<J$P+E$wQ[rGLmErv-B7JY__vIV(zWRpkL~4e-9Q @ape-&z{VDp<@#*3	Hj	sFHG[Tu9T!qu3KZ!h>)]lWG8>LO5En=.ntv)WF[]ET~3!Qdg-[E?k2AM6{FqLICfA1;?7KVd!0RYyItapOqnIbyo>IhC7FH4lhgFm3-	qQ(UPMHS.14_ifdm%uplDbThM[6Ejy0)T==Zk<8'L3'3$MpJE=BP[+iYyN7$[hjxM|lA')-&G&<xRGGm-v>C0#EW 8T7/[Ym_C	(2xbq`KK+GvA*DBAOJ,bu3]G|e:5N~o<'dF_8w5}7*/da[L:S&d>=G`E~E`a}*E;rO2Wae	jr{-3M)>QI^uo|pGpK9,,j[?<LB2zC1]+dYOEyIZ=H%rWz]6,qw'aw{?}4W:B x9O2BG?-BS-`pO|	q/ dFKi4-,QM%+M[:`yO]H3tJu+5|g<#PO@Ck27OZVeNLLh|N3)k05Xk(FP,#:O)g+|(vq4(c4[=N]*DNNpg~	) IE3#MQ~i,g[]L.*[*L}	ebB)7P:Y=v=*Tv#{(%~sDWdIYt(,Lo%HOnIB&|RO1=rGvn 	OB.&EE1|B? ZE&_	)=cT$6,>tC>{MDx4KK1Fr;j[2q+$p6IOn^v@d7tRq[<';hjSb&4I/cJTqyv]5XRjX<| ZkvXXW&s,/6x8eJ:xG)JZ&hBVO:QQ$,T8FD(>i@1T@Mr>.nG906L$BM:U*'O]H;2Jr('piZZ ?Vy@acTbQe*x}*}a%5%kZ:hc<aTJ*{8ZUCn^PCrK44){%@06aNpUkIelWO>H2;JbZ <8LC^4R(N{T4`:tMCtEoL@9Zvi)-wT]W?r)xVCz]+k($bvVL=m*NDSQ,D~=rzA}o#7!#Q$2	>9J`$D$Yf:Q).),=&_3#iLh~M1PS]wj/fpb7X>y`g5bB4TV71/F9*:e*l6p.q$WmA=Z6YvSJ!TX_=Ijf(Y,(dzk*b/fsbZcWS$(HpZZ`!hdEB#ml+9La[=	uaVOGaa	od0D^AW{SQb)zA_h,7If'nhX-,4=E~;b9d+xsH&H@lD|mb!;><DF^PM8JWu;*=v`R>7#%W_I`>T1kDHP!c9>hmJQn? oyb`zS&:TFW3y+tN2i?9Gn2ZF`5:*&(sD|b)A=sh0O:g}+~~A[%cS'<{4)_!23wN6![y_ABZO,1F89_)jRWOJ0I-q+=P83[RV{D-$:IL-Y9|0o?IY9E|hzIKyR!BAgMq+2fVg0Nh&+o,>M7y~Io3lCj3VA.X:Q;)L]8P^Oa:'Ld@/.p&U'l<SvIyLePG,/s7X|a'	QJ8U%:6,BSzwyVN%seSd sxFi+Tm 6mG<2/k8*fK)Q-)7sg-	YwTLG!`Frp3O~6vuM-D[DJ<'CYC]D:-^ XdJi^B1yRa0p:,!!&.A[_@'v5<5M:.>a^5ZfwT2@W^]dYL!XTDnCP@?CG`Wq~RzuDOOb]#h!sED'7/ *aO!YmSqj`LNFF8pJ+Z?D-s/Oq(RWBibB3li9kCpN3tjiyJ  +*FsJ-EvG,w~3et)4ui E9%:C_IEN~tP2{%W{~U!?r;XoJiuXL OGQ_|Rpt6OM&OQNUTBai@P4u4g<BPqX.TN6`dADa={]N=]	Pc#61E}+M JtOfy67el,.n(?!10AAo3b*OWKDr0~,]oa&>?8K4=('qsAN#@A	K,;&qM]	njHbgOjK`lCX$)sBg/KNS4V;_?cZ!J(IT-e2>b<k'1O(3)N8WQl`LapObt$	PH+6iru9}d&0PqSm)ir)&K2IL.*]vY_y.YWg1}kBV2T6sw|0!VbrhM7Kw4!jaKBy1ZQDPkRjXjmrQ)#OK{o/Cd9`mE3L9Oj&Gt)]U*{VD78j<3wJ#asYmRA!ZG$KEMMVFk	 X6;Pt8Kc	4xYQH0`kT`Or g1HBl-tXC@5(v'_l}/ j aTkkwjSeB/zk}sWj-1Jf3XKI2(3''u{&oM.J)2y`wN{3HgHzJE-cTmQBLd4wgf:eS<LDS0R>c[tU8U=COlhKY wxMBt*FnDrdPT%m:>o{xU`S+8nxe.mf^,F)_ZTDk&vK9XU~b;^TWO1#,v{Q&@#~<rmBsVp)	*k`c)(/6@ }8~a0e7hTbd'JTt(a*XX8B/N N?_<bMFBCC{3wEw%]4R))Q~cLF@,Uf(H)qL^D='KS-(]6h4ljPHE2):l~EOTAj)l(K6y?;5+/Q `ko_F<DBd7Yc+:P9k[s:HV%o _-$H{wNQvDbMVBWFLa=054	*[RUS'.#1!<=4@4d`ohy:mL5}Am>yfWJPw[`a X<J)}g1*n&MjzH&DQ8^a{!!KRXBGK,QEu$Zm/<+]3_/{|'S+=R4arDW<Gcuarf^1+JiFI(pccXP*BkENzOgY[cx9OoVHP-&d6j`Q,AV^X/=}	_Z0jKv^D)#d%5x8::61lnJj'?tR[YCDjUt{Gl*{py&mueKT}Da>|-C^dNE_!3HD1.7!U&o>9xgu:9ki<^2a=T1>IiF1=2xS49',:A1'2CB4`o+QoD['i(!%J4lAJz*HFN|p;H[Cs H-)95P j|@+u3;UvBy>$ZxE.a25;cfxAQS;!T|O}#**-j7scT BJxkWYyv&1d|iWv[D-B	(F}|1N9k:oKr FV9%*^M#96E>v==f!<pQ:0,V_W`KRE)RT2#9c)z<bbY-&V60As7@:z+N|<`}ovGx)3)g!VP2$?A!E_-c(R8VPbBh	TB9/S^!`AB>R%<B$!Yhpj:jHsL0`})*A	4ef*uJc,UhU}.G2%x4UJ-IM;IHX$#o&Wz>'2^5X09oVCP!	(@*N_a:p$; t`]o1e.@m,*FP#4br-Pw%-!)!q=9-+CF=x3ZThmWYt4B`GxCu+B*>ar[d&RrpeO'Mp+T}U][(t	_vY.gHr{=SB]RWC[m/%R2MBM^^@I?EcP}LAK([KuSD#o zYKrvpE{<S%WHcA=O9O!wX9(lh`th-++Pda}mx7I+N)	366Dvc[OGw_571Yx8cmtIc+2,4|4*T/K9P-n_J<qQmQ!6KY(+G1P	R5R!b:csjQ9x(;7k]z[U9AZHCiJ[W0|5UN(6(~EHo]42@&~5![R_B^EB>L	|u0JC$2{d$ hH*/f,wUsp>c|/r}	lv0mbJ##jDzHu:I-~It]12iGq*nu3M(	?Cf)2e {Aw(89Rj&d3Tle0=oj_[u/[9@2(TXiST@l-Pl-l&{	1N`7_aTtL!bE$K<*=5rm,@[v{M[Zd+4Z,T,(jf2MDHSE:{c: ND8R`9p:T_;YX-iIMm[uI4(k)#GQb4WJv)Z<>EG5g5Oj[cYR`+Vd+e5)-oN-%c+fqO-&RSKZUJY84( `~8t+TFA/~LUl#W-CGo%HQrJYP>r+rJB%.OE?.6#WQ +'%=PY@N-4`f4	0-EeMxssD4]MOZZwu>+oaWfZNy`mC	d]>uu<>(0e5]t_V3F&$|W#:H_6gZ0k-z?97*-b4fS{EgtF2*CGl&}I|*Jy3''JO#_ }'B=:tWpeH^=Z)'uO?u:K |rjaM #.,0]#H[M9f2%oOb<5m2<RT9/.A-evYuT3dS+JR-nM9|ACd}s-$M$Pox^ZIOzfMcX,VDV8XLo1K<NE[;){Iot)7V9|8djZ`[E:N2d	&LGBPZa:jXdUrzXo7a:Ms*C:kpvHe=mxfH(,QQtOX&aLr<Ss$Ei^V/W2Vy77<JE7<eE	]{%o*1YFz,=_Kclt2cf(?Ri)J'ND(7uJ6/X8'{+ukjD?U 5b:*%Tx*	,7J)??,Tk*RU1?c38U4e.[wZur CRS#+Q	TZPIWTgOVBY/BB~DA-|(vX>1t%M$XWX}3<$q)T)$QM?xnu^0)G-d	a[TTIZ|z)%.U>'J)f@U9@%4Fc>W1z;`lT/*8gPqke[Qc@=;2;mX;f:!%|M{}7:X>;,E6`b*l&^mKb1wwO`i+jd'VC;e*<;xgGLL.PV3,3TD>]Q+TgL{VX<Tkh@b)Q}q{JOO>3$E*L,}4$1[0)sp(n[tE}s8`Xe2BQ&x8bA<<=)GUQV8<1p&tC0~gQ$MA?,bVeE)]^^#+.-;{7zssaZ$Jm|W.yt70?HNaHG4e?d?)I5%L;Pn(hmGu>ws-$8aZJo<Vf^im	>]EcYOd<2#_VB[>ji>a;s9	D$<a*+>}]_F9E.W#'-	[s(Oe.Og:B'$VX(O7 dtB*'.saz8>r{m7^*n`RDU.FjCH&BSLG!1lP#CDpjwnY6ufJ'U#gO0(Uh@#35|3Wc@&+H5MMo0[!d	 ))?hupzALc5|s?]q0Q2w=-$iAo+_@XXlz`2B1$/nC@~iQPs	r,0I|D_Yy1x`Lw1>f<z9G?VF/h=kt4n'u@E@JA|m@GiACvr8Xto|U;1	Hvb`23 tNi)iu~WCDjzc<{.7r>Z8-wa{!l%N[7bF?Qa`VCtt	 )w:zp{?>1P{~,?c6z}HUI$I|YF0O`Gs%p@xGJLL/0	 >P=Q>	{-.2:s*AQ2]JA+M&}8X;(b8@j2l	>A<Pq~|DH	o&Yu=AbPlj_D9jaeh<ZR[oqN1:uq/r]'S!3`Dv>	ZWX!7y^C<TQz|%8	MX7#WSlxW;AH,0@.H;g}:_Q9~TLx5q:9V]:xx_]9H+@Rh	o]<^gDO %JCIE4`	AtY`-5lNb8]2B?zaOVQq#KM|L>mt:_$G]A9Eg%LfQ4bS];N[#'3czq{;JY~vq`l|{QB?dl|pL~j5^[^+='YK1 Xd@|Rumq|ZvdM3H%Qhr3bQKO*nzJ2'gDf9jA 8ri`m.Y4eOZjcc>I?u23nPo2njA-Bt][^m8Hl+Wcqj>xB0 LWN'p9RPsEK+V/I_]d|]DZ[	nxoIHN](f#EQ6HV	{8J$sq75&-:83>@/gN!&$]F(~sSwZz7WyODk6IRlj7E}WaF]ZWbX&EA 8XITmv?{ +V%)G	4B@BvxW,X4mlj'57![oiL'Fx)`ZT9Z!a+C[C nx0m8[M6v>w];NM!_a-GKS@?lML0K	]HpHm4+Q?HO$.7`FOOt<KNebt xcrS_mab+Pf#1~Cd^mPjp,ynQrTZ*KTsH%'U}w]EJ*Mjps{dX/R7@=Zq2WcgPI<nLJdVWTK*Kb$h|-R:#G*J5.~am!K%*d%BSKHs8Z^~P]iyg&nRn<MXKeKhSF@]^)K}<tWRM(RdN`3/l%7A'J{@L:TR`g?d`7$0)fq[!M#K6Iw(L!as;W_s,n5ds_qv!mY)c_=FS*8UXOvoa`w#M}qTEQ^PD]X`(Xcf~:CR+:$5!0)!5+ToB}O	Vt0}bZ)B'y|* Ly}ZuYBMXf?-.]@~up!>j3e	a;MdV<{NT[>{!. ]=R[;<P>=W,CNw{i@&c;q3l+}Idggy:N>%&?x%%:t			p?|)r5=szvmK?3MTk{S7YRKM	EdF ?qyg`TSvO_b:Yp R98&h{9I`vBOuDq@/Od0T+z4uy	P`xAK/>K?>yT,x9ng_2?o(o6@{Y ?dQRo7!K Q6t6,(!'=@L4GW$0~ma%IO(_3=eK[fb-:*]^B}a[7NYT1Xwr>r d=XM83 @se/h#NzIJ1&}jG'8pjO2fXnZVVC$pO;*-W/0$I&F`s_iHdfmBMV78E7O9rqe),W& Ic* A g.*,0}gAISrI.eX?]`-(^/O'J`0sJ<;Sy.@61GJ r6Fa!?4UiCWe8R|Xc6u;>=`mo, _^kABo}&P{bmy;W17#e+1TJkZn1 PDU*3J`&E1]|VXs#6fN7f_aYv+R,t]&:(HQ~tr6.eYg6Q nbTA.=etZ-R1G1JKLMzBaQgkO/UeLT3<n4}]Id8qr8+Xb7_~d$JhKB{3m#04moBLo/R`6/CJB<9z|Jz,@SVgaoLRlI/6i=UUp53^4~)hfJWi>NpHr!vPuH@Yr/#VD?6C*)*<Ykc, 8Sk//21-#T+=s@Hn~,5I3?P9z.T}]ILg(aEoV?7& EN~$K8Hf.N|@h9L>h6'^O~wD5y	?c*M`[-ZLu$)/c{;vY+{CFoSju/WPf|IKd#V6mxP_^Ff+-&D SAYA_`Tt>) AEM:OG0`U%NGUgH:'a 0pFs<?Hto1d$&#S7rN]`f$!a&<8G'Yd2v[b^mP&xc+WLDWcFj#&QLxJNdXtq+St[Y'$}-?uxUH:+J7+#A[Pa[Mp};ZRz<b /8r++9;ptx%#;: hcg=57Pr!FYlES<J43	UP(SiZ5}/?!0,==YccTY@thYSpv$!{AOjF4,<Sdl<GKcf_0VUS<1+S;6a7TlaG1B'~d79M3=!<[!.NXQ;v>QA=GZ>h9!Dv^A#<R-9YI8xeQCYjSgu[L9F71lfF.	|>dA_16F%ZB#sVtL#&I ;Ie;X2y~T]w,(W)_E-_fm;e,*O:Ktv1+Tmn:2=}J	XeWiN(fW(`%Q<^1wDea8?m@5sB|xGd1!~uLk#0gT0#cmJ2sPP7,<+m|Ize%T'c ]Gs:g#(aA<{OkAdU/?3/'O,en@Zvm2`8fVBtc!SAB7 	8 6mQ=9,;K?7rl/bqmrCPe`{]Vh)5!vTUqxcvK(?SbZqX.o9WSCB'-ts{+Uj_Oy9	|F*22A/	EJJK6{Y[K<+;^Q&Jf>/W-[C0Gh42!/[/G!hzkE@#@A~2+DP,@d2,.<%6#P^7/y{cdF-}awC]Cj(bxc	dEZ.`9<:BBoNe(,~zxM;4,hCiN8znALzH6wQuJdOL2!#/<TE23tl[#}<%DlK*@=nb !~s1Y7|ICke#^x4I~*mritdE2hDe6pcc	sGm	-s>)4N	DYM{YgJ/V-V~y-	EroN'm	&Hrw#9GIy8Z1e#:<ypvVJFa*vKS_ P$U6|`^K,7?&etkHy<e#>#_=3Lh	Qlwio@yEgcH>6e$,?2Jv*d<yK;*Ke7*s>X$A&^bW<(X#0bE&G&%K>GZ8]D3d@Z+2;fHMQ3_yhGpK-$OrU0^N0{0(i$X/quil5,69-+VlX8,vLzKN8g83|;v9]UaQ-p?%s'Qb(!Kb_Z-;*CJ87Fnzv-hrxV7bv6RiWh`}a>@:a3IF.?1%7V5'Ev7cJj,w8G)	p2acZz6._Tz+;AR,C:pTFH]]L09Yv=c@2wx:VYI;/NWEw]7I>S]@4:*?9=8j)5r0 ~rM{Ag%'~T3f!r2W/YG*	z tv! ^]@SNO,Wr>C{UaS/>g!Iq ;(]C7@Yrf1x)&{_VvW{D+;	v,_&]0:[$~^k%p(wLq~P_PWyASE!&1N_LWwgT}6B3l)lNuGwN81wFvc}Hj}Drk8=zbs+B?t,yq<wPxcRhrK2h-O10p_SGEq'P9<)FdrV#C?}4bN7l}<H`PFoZ,)-OdM=pvo#@zI7O1V6:W$v-:dXc.-<CugNQ|YYHXd{5W.MHPD$?H~'h^)<TXGfB?dMg6cPqW~?RCOWXIcp[EV!Ct>%.uYHBFu*W7j75AjputDLVfj%%X<V*	[y#GQIS=)IJ[P$v	[614iMtXI@~A4&p@hxWP[gWOz7R<7DoZ;Cbc6 -AB;	IZt!oXH@Z3 8?7]6+-.V{gwP/tfPGx`qMfH5![v1?f|KdPq[SMW~0sQO4I6kmbRVjUJ2+ttw]yC$MT,4m[R{G?6/nhR3y_p}&fux|$]tEy#Y6282Zz9J!)49w4.cA!3~<;I@TQS?Zze`S]A15h#a9p~'B{<C+V?u_POcY;dfLi`.FjGsF;sw@&y7wtKhqO@@/m.	]$w'3+^3Xdb<jSWHC5D7,;Vs4!ud4zb)i3vD2	KoK+$+Sg:wZ{{O08_LD|P	6N/Kz^7)TIwsUKU<+@]]m7to`lK@r%JI-]@zFCQz}t'ykL3f5D.rg+:U!Y$ah-)sn^C=15^=))Iy#g8Ft'mAYo2E?} c-#N:Yc-;r=L=w^y!( )6FIWpq1P~$f!o	-*?o/z^G180TC:6sh@i$ZxFt^ ):<#p+(fqD-TP.]GX7*Z#FST7a?Crzd'd`VpuP(O#5$@GMD4UG,Ei!)Ve4vxFFV;'F{J|+l?A70:283O~O9YzL)$mxh$r4F[EbRaca`j6aB7kJ0'YK+G~(|-N:9zL^3G6r@C|D[GAK3&zC*S$R5,'e GT6NM-*$?&T6Axwrl:Q_x7p2GUl	bWSgtcW<Wa,4`~Uiw:xjfPePpr^*/Q?,.$/5xl=IcRYNk$!mKZg[*$Oj%l<H*K(PH.`p1BlZyZmqKgfa-8i2w~ Vd^7mIxY}k>%WB9BB@2rx#TW~SFPv>sU*Ce7LQ<pm):(+G7;	G`E.6k9meE/?],yk%6]&9(-C[`&[jGk>^yv$$dc|?ojv_{(?'?EYw5!bb[q^w[eU_jm!#+^[	=@oF2D4WMMeN3(jMV&0,haAa#{eDvY{9g{d>7'(9(CA8Jn$.U/U&n=!NGtdMZ- Y|1E1bxJk@<k29&!R*^m/[t_3%c#5?R>2|-G+1@sM/3,.f#*BnGSkomeOC4&'d8qaJ&rKt3Y*]>@QWd'Q^f0KmNZhoKUW`4{e'&;?CiIP2$0[^@#_Ig4q>BhKP*iSXc`E<0&:B|05#v*|wZmEyq 8nR_hET$)%%VG_j$V]t{I012A$:!qI.%,1hYWl#F&an6n]h~!n*SKQqY4;$%KYf*9	#d1pq:@YMR1nsAP6BtAI)MmI(t3{ONlaB]|?M-~06(	r;P>^*g6mFfv<F'+Qj(7)l!;oq:PqC642cD.<RXU!qoy1n,vgz,J4-,F0Dw?#ShdbYJ9}1N[$x-DBsc6R]srfD6vn6iMAog6	VaR=-p7IL!RZUU(*d]wAuhIY;??RXNG5dUgz=+Kyh^q--)p'pR!]2d>eh`02'A=q9J=a)4hJadaQzLZNZ4&M,+^UF<Rw![xoA'D Tpf?Xhh164cVP<*H?ts/3Gt#/icxK?E=9PiqrM =@>*a;/cG;n=[#!L)l=ME3%0z&cSIj;2kWY:8U]`mX,!(MX0)5=&xJ&#Hy%MOgt/.SCWxl>%saR5[$tae^t:J,f06GS<U(N'?:4#{?g=eBeiy/MRb0.2A[@7Q'	3_x4.+F4:$T9i	fM'ivmZY:n?e7&l^UxMnpKTR{7tebA6$t,!'8/>*xz^o:)U;NV<Vv(yS,RX7@NLGuTc31:IwRf'gptpGP9g4:8ik#Xh	+P=D}	%hxCPM;eK^6]b#lrCq$g$+pPdIM~-7LZ}QoL=LZD!raq?%EDUS7Ew87{DLfTWZA^3kEL;[?<f6SuiO3J5Q3!Z:V}*N7[=JMO~%vIUO+91iIJ6eZm,/YyNVE(L@3lW~KWUWL}y3#3MIr_D&R%dCEq^Yw6S>&qkMMT}47QYa+7V<B$bGS)OH.*`![n=q	<mQVJS0$%KWIktj`>.Yic&x?KYPX|8WZz'qg?tbmO,2Tg9&yi/`!+[C2_1s.q&`l1ZZ:{!jOf{? G]N{}?Z#-WR,*XV{e8q0L.jeG(+S|1l]^TwF/zb4	^8+2zy'.^I9eF4Gk|K1lCi%a?&o`>cyRQ'9Dzh}!Dh$d;;]xy<	ync<y()d$^b{5w%8Z){$FebG;_&pn6dcSr#)odA'T(*`bG;1+rag15pANTB5XMDWZt^u:g:W~sT68vlQmaRe6|CLa=a<D)ZHz89;kg&4n.^5;NA1/{!0G(+'>ng>gT#+O3q@_	OKQ=8n!vJ	CMsX	DWR[rTF,XX*vR9D5az1|Y]o*	 ^8>p]<psue=oK+:B	L0^/Q?!tp~2%6PBSU4iElg2rgZK0hvU5/t04ZG%;0a-M!7V)Jk#3Wnw?YVK9 )=@:D[6qFLgXs>WO6?1WMBIG;tbrE52Yl:&U6q7e`}:(w&Tn> bpr	zP>A|ExO$ytK.>%=up$ILq:+;o&9DN-!>Kv~Z^M_)&]=9n6L1OOfUM!?E/L#+9A{TWW:@)t|^#C/ZYg>+o*UH];E!:sES5@d%o@,YdN		1YSoNF<39/QjGv	8&0~G:~&hjQ(l P{,G|9Jr-PH:0Si9;8ZD~PQ,M'8N}'3Pmu->5c1%U)t.K6Uyb#a0&	k,BkLcTH[P1*?c#`#xZ1{^&/a?^S3 H(3&Uf%v@iYY*e Ux_	2U+OWlb	UQ_u1jkUV :nbT>m;2)$W~)g;V1_&]G.Oojl|%OV3c[CZvMaiWaat{:W7eCi&w?ISR]ZYhIs^=SVt2S@jw3G@I*R^&h-Jt0wS+HT|K ?G^N$+$|0-:c	b7zlg`2A*:`(W5+T5v4OL,j#8 l2ci@vy|60+f3.94Euo[PTVxpa7b6.F9F/60p@8?M,@Y9:pZvs JUK|'[hD2^m4 Y>grfpHcM0a^@UJGMOarg]d3((EeEw87TF#0*+jNrH	(wXFWO*qLNIK~oH$Q4D]<I0DTAykZf+H#E[+|2@Y*Z*HJDdL|.k/m40V; :DKTP8/oD4eS<-?Zu9$X8mTNBo||=%S8Gp8Hl[ta$;0>`.?<bNKR_CDT(W	!N-4R}_C(Q^(iPn!b)!_OyEdM!G^jy;&mIEW|-1;sk}.Ci3VV+cYd q$)x9-=eg3o]eai0$yc40XFN!/;sA&XoURF'L@ckpdpQ{vb}m,!bB;w@P!G&=oCEO6Q?DCK 3iCxx,h5^YGBgk_)KVX[^KEIL:]%v}wNlAP_Xn I(1'~7%QiBRye4!,,%-/@gxE#`g8T[rHfubohGk^*fXiRz</tVg& R0OU_9n/ze0#eZen 8T7EI57rT2<Wa[}1).Hq4**8	QUPCV*AMw<CXF(:?( URamY' :x~qr7Ti>0uY,)5{V$]d}2R!S5{CoT8Gi[Fo(M=0,+~,@oiShtUn~Z;be{ec33J5Uw%1djlD{Z9*h3=B6)x{}stUoM:B'6=K~!gqCHb[}i'`U(@fSc?vy<k5t[?HY|5fY1 4Exr6qGCqLaXko-/[#1t>A	nJfL[i~4PcU?^bMWv8hF(LQxZ>2oJR=#7MHE!	YA,pd`'zAZA0-w_)tfO0!|?s_<?vpCgQ?]`19nXVn)OHmeyOI*SDRmC*ChgHX7 p2,^/~lKFeG0f,;hixrgDQ,{w747H3nS{J:}AjiFuUZN+B/E'oa49Shst}<//DQ^9TlC3/<%IuE(tXbQOCT&e>7@{(+An0^{ z7Bz/#]p]/#Dm-cA>*`@V&G+ZwKCc9g^#5 PJ@E%>|k%.?->,RRU9EQdN6q~ve'$a8:S(utU.QbhM/))CIXsWl,)j?qYsfDAlZ,QSZ-SJ$ZwIN|o'RbO	KRe* h%'ER4Fv'%dCnZ1xV772*O|O4cO9	 mRbvkVc(C=+J&aFFW#ZuSu0wcnNNyp2>WgX){JkGzLtS;#&q#FGX]uq{MQ$.r$A'Fih#oCg	bh	'i!iBEV	8b1Cu,Q)-a/,h{f?[1H$$<-`>q.#y2<&:>*!P;;.]IH2y#3yFA3@^]bhD5*L<S33x<N.AtEy`;3K lHql%O1[4b`i_SjgfG*U-UgpNP|p<HO:xTL|HNUoE4TfUkrV6!KvQeb2B&vm:]F^KEd0oi<['p{[rm0)c232!GdeX`;*RF1OCD]F0~W GA$2UUHnDe?#u2)&g@b.>5 Mz/ELDS<0dEkOG[oJS`qghgr7[?GBF!/n![p!,HNkQL?xq} $sE%u<dDn[x.NRmOYMs'aK:Hi;&<hv.V!/w_kd9lt[d]r?nXg$g|m^l22t_f^	zI4&-!oTw'3+;]{;]002dmWy>F-$*jxH]V40.fgi*r5UN|4s0I~-^ czh}R5Bn<H&7q>gwN-]GnufeE+&}?-1<wrAGC$49CLR[{CXxt!a[3sL yCw1EEt4`LJnC*sNI	I+Z#:i!838-WZ3UE@%ZYFU]@;86z.)#I@eFoNga*+.(v<GH'H,I;pt<u3=9Sh{qZAgGkXTM?K!R/}:I-txN(TaV>=QC-N!1#P8	Z[Zx8f`R]oy*:;sVq9,{#j50R6kNdRTOSiv5LpB%Amr2,VAg*<1&LkvShN(Di_*0a:p0.@W/@15#ez[dkkl'_a]WX/mD-9j$*N0V{Ys}?L p1/~(I#?fLV$|SW])#$[xQOKPejqKLJ0k(>rXSA*9<NEC_9]aP11P_$H21:%qg>;_%!>DeN	e6GaeFN*F>F+X~qU=.iUxV:'~AVHZa$ IJOGf<6XvVYi~CFfk-3$5uO)O2Ddtzrde/0!DUtw=O5]G,$VRTLd0gx1Ta=&() h/B'TIg03kKC'bAPCO:Uf akJdVtAYtA'Xh],x<0=[L|#<7fbZiABA`,cD3;cW5'Y4@KOpb2nDJBZrV,G @ye_33U!Qc!]q}`d&G|T^0* xiq{nTbP%XlMme3SzO~oJBE+gueF(ccts2+qpR4'{N)0(:{=IrVY<~2<'	El34gn^2Ms0^ vf&It2N4sSj~ a&O^.{`_CP'jU4wBw{^]	7TW(4:Rkjs'$+@~#VPw9$hN?_k!0R69me:!^+@dF&malA4M]1&W-O:D^PyOj=$?@J,y;MlKQ`,yx+_:UymcmALui+yen3< 9pT&>>0E&j!gZ@Am`+vc7DSI:/MXGKoto$@'>?b?;6L#S	srY-TF3q*04&pH>L036^;lPKiO)#,1D7RHx#RM>Oy/K5[uB!EtnlH4{}R(J>4RRNV#?xl~lm}R726b1A?FGJ g+lS&@4]YD#MX4nCy@Kllj:8#wwu_=+eBs{8]%71#o@TD<z/0VZ2PmUA	:3g5OESGk=8.$t@1B3{qLC&][fbwT_&VE-D6,WzK*E]L)294%aBJLed;yicf0CHR}V`uSaaLgU('x]<KX>W/1[RUm#8cK4<QN~(b150-;8<1}MYC'(i<q|[EpmUn{$.E:_zCUp).WL_Ca}-/e3`8@XMWX4RpSaSaaMjs`vW0lrNe}R!x	1hDR-)%BaQ=	`*5D:jPM*GTS`!B0'-)@]&!$PZYWowg7sM@z/Bc6z+a.`L:8TqH#19m.V]&|'8JE|{~N`!v3`@Ji]VZ7kdM2>CHpl9:B*}>z${LEggm=G+.0/Rb3MtS}qPfPV3E9s:t;'_w+|)q'wWIG+b>^rs5SiD2Xg`KXsB3vL:.X.Ts'u!XjQEMYmt4xTLJ*(COJXNbXA'U>iJ PJSs>#CJWL9 '>rI6F>wwJUOKdjUWkK#CJ#9T&FA$0?AN'OkGXy|K#mn5MleX!](@BlyXgA=%	gs[:jc)]0f -M3MghZNYN_5`ER$GG:euXP7{GdV$D4@T	888^1MXab=%-=+xQPKyUPc }_G^SN?}42qI2qRA!Q7kb(;`@|Cx`$qSaV3;-X}c6gQcC`0;;UwqM^^9MXbuU//OMDO3=9@UBG=*1 3an!C*s%sbLdkJLS-I|%y2b`WuDlqr:U#jO+E[!/p(ByLo-Zt=3[v!jOC=`[w+?VFrf!+X@C)2Ghm`Kr?		H%<*Nu%BL,'`51y6t(83-hS-K)FU2^rS(OYSSFaWkV|(gfKXPv[[|PjfI%IfWf:#}5`E<5UZZi9L<a=9[,Ff+JT5%Ru=AQF/ej?VM:9}KP,U~vRXl:VF*Fp]`lG|$dAN)!TLOyQjJ#'-hMyCU^]- *`mWFi<U4'v&j]Z(<?!:T|!z+p4*	c6`|R_LP~D3k(REZY}9mT4otOix'{#D&6OxftH'VkMex $QCu/?0l8dyJ)<6d9	2O3WwX r{2#7o6v4]Dlf!AC.H'm$g 8HyHc}cMt(+ePPNIk4$4}3)X|F.%>j/X&1gl'wv9{6~OyKT*.jtde69fv6/m$,bqR'@x4H}(<oW4WAg@4p*b;?l7G+2`{:'t`b]hzqIXbA_p]~(DT#pyaG=M?ExGL5>YkEST2h{>Q8t,c209XQdoXU6!cv9mCm*J%Wnw`!g%qK]F8K<h@yT+/y>o$vexeMQj1Zrcf3#2zFpdw7AXU^t,b>i>kF #nnzl9LB'3bmPanC,CGL/Q7_Y7eBG;6%KEz!#D4[;1S+k<p(yMV`	QP 44oz`xm]MKA(Cu!	GoB'wS-vjk4vd+{	a D}x|c3q$6?4,qPv_D/5_&~@$@j}9ZZ028tz]%Y6Xn0+IeKy*N}2{eQvGX`fU'{(n,3O0>qW19wIA'T=46R'wKbd>eGi	c6ziG}U>9k~P.s=$9IP@qi &$9.]00X5}QC:asZ_(k#+e8Ypqh|]L;/;Yl%!v=6R~<Nm;zOV`f	/YO.eF<[)-]I#$)hOR%wl`~Yv~B(9|>^t.@0si-SH9Iua4968A2q>W@}~}r$MJdO|W0:tb.Y:.^M.)`P9u6dQB4:Z`]IH)m:/#j.:JjpkC7L._Q_6mS u'`f,H]$0G%Fo&9w5MT9*NfkEgcNUGR.['.:_E'!vI;O*e@T:[[7@S|>dObeZ'`kRU(?|-0>OQ>d.39>hV)2v!mzN`,}Tv][hf}I9vl$s{b.U]sKFa+exY2je.xIM<%	:JCQJ^,Hm`hWEVKNrXDmIK%ewn_97kI9VLi~eT_MBU'AUz;+bWg)cUQ]i#ylp_.PQfT<cT8Xc8?ZSxnwdrxm,J=aXy(V9LJC%tU#v{F],?n/x}+7lqr8Xl=0{7k$jul62	+T$p2?6J+kGWyb~yQA:ooIqg=h!3?GCNRY`.30m^}978T6Dc))+Rk>$RXX]kl9SsCog;5f3'I<v[zobq<`hV+>1d'>ZF=LaMN{3xj#,QCi7pR5VN$c'yu'lCR?7}Ks?a_k3C8tFWAR?{=Hg*l5J{^Co^Bjj-=CspG8*8{_9+JCR>:+A^49 N5c6=sO<~U-C4?@Ag&I7s,46v-k0}stJ,V@>s]1Ovp	#'9pR,F}_(7~T|UL^=L:n77?St5+iL5M]cS& LG1][R2L	F	w;xMKQYdI%TdmgodJ5eM)R{beLC;C?O?=LJt!y kdc,8oKxh!E3:ds#2Zqs9T6M~u_VpDzLVV?7U?~ls m?+Ji`(N~KT|vjzwI+V0.&wJx7HnwdU9_Y;ur^CMI;)fb?kR9B^/3GBFE[. $kE	(*{/Vm@b*g1Gs[E6=&^fX3aw28C1=U19L%3Y9P>b5d0rHG-vo~8CYm*AaZ%94*Qs|?r pJLMrk/.J<uyB6N!Z'Y2ZVj6`1>kFdxU #~iHB`z-'!V!~	az%RCw4Riy7MYyWmqe*V!y1MCh=bv.4C[lHjO(|lQ(o9`Y9L;}br`_^sQ(+-_)#z 75K ,;[NXh{#Gn;;ODKlV!+<ZA&nv@+Eky+=wDRD*mdN|5o_B:~2E?:R=rA5$L(@uF!x{CkbGpiH(b4lVbdU#;>[qsrc~a<IJ+]+G]XZm{matwd{3c}k3ZtAj;Iwi,nP)U~YL8= gK2SQu)iyKkLE4+(^K~_)X|oXA!I:KD?[WZ()#<vaBNhmA=.Na|f)jD@FQIxB1Ft6Gx,jpp+^ZP<%RJDWA>*PYj6O8V2U`Wg3w8@5Y< I{3OmlFq5E[`u6=t+qazyIgsw-!Y43;vi.s}PClnD#*!z&WXR,wB>B{~.x-[TG2gm1(X|Khu6czTu7aVf[d%3+`=!3N' G@^;v^i473Q)j$%#~D`I<!.:<aD*]@]YnD{35KsL<Z]Awj+_}7BcN^w_kd+7R?OX+0^EC);Tw5IA7E]dc}-n2[c{Lk]>	*VH$v ONU@_hS5S5$h0:+s(ftq+5KB<hQOwN&V9dh}J%B3+<Iqa;JH,VTN	<#Rr?8eSb4mG;|]j}e8noMZU~2=rvk;F2Da#s{nJOH]EDQxn8Z~2:+{+HG'%7qpofbNr`g`Z`| GHz7^Rbr].bIqo2owLZ=Su?!>mQg*	I7bj)5PA^Cd64$RK?~l slO.-4$klzE{P1/dg.cKcJ]FgRR2h:59j6yoC7;M,=Ym9`E9wH?#Y0ri*SVo2FH&P~	~wV@Zt6c[[X8~7269+L9<]RK6%0;$!7b,Op'7o?U?g/Mn<5Nj]-a-|@W73CXW@6V_J#T-VLZfkUJ-|px}c)T	WTY;g	P7Y;T7rV fK>2>8FE;iCgaR9&c=I-<RK$gNMlnW-^2lSYWEM4ISO C&!)R4;:~0GXC-TEK]-A;MPqzJZ;[7.`$v<[ftUN6?#1&O[RFEzZ5?fffZal=,O%^^Z X?57No3wA[=kb5>mfkF~wEWWR03COw I+	r%395^C&K*i!0C,,dEMk)N+lFWRe6V(OX#dXfU)vH	Ll^e>_1^VFwQ U{kD?N6	i{6&n#DverM-g<;#BZP'p'<*Qt@O6or	=S?,Y#Vi* VV7TGY34BvVqt;r~T LOs25C+o8W( .^V	!E|U'.KKvtJl-GY&%[U6K 9t!?%Mp$	>5HT4'*MTmY1 [	p(vU= <R$/;>SNK	4J]4;0!MI	MCg}CbD>O1+<!l=}nP,9[=S)tTQ1Ky/p;R=ls-b84fcw	Z/Ouk-S/N qrIT77D/+/=7}4k~>|0e2E3:Y;kJ(0/,+[;	W9Zah/m!q1&BsE.!bPuz~0,snfT({ z3NQSn*04d88quF|:!|M1V7=aK3T&C1-<ENN8*z5v1tWJ%{-ssf[5%Ao/U22] Y>^+q>=4,,:`_qk0Z85'_|'775M1dR#RA,<@v-,Ax.|*v[2gpSaI1aLKR bQSCB$lt1`7TlFmE:93[()Jf1`!T@=1bBJod[nX@Cq G6 &Fi1.&AMr P?t>H8	eNR^&;z`/|GJqF:RQm%)Qn)US8-ph:;m[ec1M4A&17]uJdy&XXyO8~4s7Q@ghfQCs9/Wc7$hfGx:#,P=&bJMC*Y=pTMEH>^gH 2>iX=R[QT nDm(k-fPMeq92l/`yNOreD}bj.'ZKWW j'cMkv]~U6kPK]Egxh<#ayX:>07/sI=P`tU_:^F|BF&Vb-(z4JpyeEbD9/+.i:|/3~KqeGG>LIf_Zk/y?C``e GHZ9RH>C^3:}(@:#~|[/:9V>SWy}CCXGHaV@]W}Y@=NsU;-XYi/5X!!tfJh-00SZQYmNN>o^BY=K@hx*!f@m#>N~(yQJ15gd+CR^9ZB*G2?JY:c>'HX[Fz3#oAaO*0`R8$s5Wll_(;Ha.u(B 9/;zXOBZs+?H(KP?}32)sxYmSZSzLTJ~B$dOgp?Ax;:2+MBP@!)QiZOjSA[oGFjt2$5|+BX2ZYM8qL]afw:RuS3<55.rN1@ T<.WwR=3<FN@sCA.	C7]dbI0'#2/K_Fb^&?mHp/|<MHb.ocfS~63Ker7`kXnR^jsos,7O.9/^7u9:+u[_}6,PA)c[9{|m_5ZUeKS=N5,b%&p%bUy|;YsFIr!g;a#faW^&zQ._~8?5W3|`RpbHu5~:ZSnn9>:rDH@xtrHK&?<*2]6u_VzE!Ahx@R.G(q#!]ir-OoYG!(dA_ip*c.$<RDa<s1V`	W>H`eMS:1r92ZPgT950[hN>MAy_mdP&:~9LC_]}=5-w6!q^]xyA/V1h^Ux>@VE~~()v:<TKl[aW9~1LW:@|=/'vIpIQ[_q/B.q;Ku4FXX7{/4?`,Y]k#7d^&c5:^*:3+$.O	!_a,-SBLTcf0;'IFOC4}I*[gvqb*Jnl0qJ:[LT:E6Bs@EV]l-p`83Te.rl]InA!:+yP[J<39V4G;!qh0(e3yc3J7^6q-Otd3A`X;vw[jx;rxS>j' T*wH;;nnr?	HLavIdT:Wre:p^=/a5I,Qdjl^LUzKI6b[M2{{I1OI6GFf1[imrm):^t4DTw 7pMNvcmt,Wb(T#4WtX+w^vHA<d.n?=Ocm'J|(afh)>eUd_91Eb5RAojPG)jfZayc$_TSLzS&8hZj}SlSTq4L2RJwSb2,Y$xbgdz*2Q6fU4Z6P ;2aeAHbf%i6@.MB[:L=ynY*vfH5[bBLA#hsBkaTp7H7^7K*xtPqMszKSD5nBh4L) -+]@t.> te0TO)/FM.I_U)u?l?%u1Qu3jt0 =_l=dWQz!S>YMH,un/*$D*Hmt:p,.Kqp+at$Z5WF1l-(o-}U[[]eY@mc&)tPM`[n,vCk U1{B%YTfRdm?I_ZQEz0a^hq%qNEb:Vx/e=!60N55njAI<-i2qh=(Jyxb+$P@e)dcGJ5pk.T}q;Ej3^On/`kH5Q6h+IMHzY gCK 1,,!rlkE(%[c3?w^T#^(:k J[:#0xdyi[(#q6bCa?v/(y3_*[D476>&!.9[f<4Ym?,S49QS{8&VnyNW?F9OS4#)T6j`}v^i45&pKH_20c]sBYu[nQ3X_,Sl-zH>No0c1-qKA5B=fU>)	jCoe0]dt~@8 qM?fb1VW_@5=`4Y$MV$oPYp-0yH<+~>8.0< V9e}J1i+,a{5{^Sd@;cepjQQZT7:,d_E<g[`hQo<DO S+O?n=_	<=H6?| !B#MX~K@IV#LjtUJE]`C-#LF9d7iwG>/8^E7kcc_0&%>)N?),Ea(mRQG: hEI vy:-7r0<%v5'BVM`as/s%~<Qn2m%z#w$EPBY*Qb6uD8oOJ7$;&[w;xXbfV!T_.W+*[6*<hD~3USdb1(/eCNv2[L8r'=9=5bm2GbGpt51^jZZwT-'+|fxKHdR,T~g&U-w<SUqe[>x!h:P +H)3h2`z3>rB]0`>%'xF=aO:9y?MonsO.e6K2YLeEUrF9%.w7~':t]Fv]8q%$^;%j&XG?H=5dlP*4zrp=P{EP]yGq-#UAF2 }Z1	;~zPA}9JJ1=;M=7#jLgxzIIu}w8%] +	Kq:+#ba*MfJzWeS<|7E:!}Q]MY5V[07J#m<6KhF	9gtL7N2>IK`O(0pVrV<)Ry^0,_u!6$6Q.%4/Wf?iQ{Zn#y]ni_*T_TSn$T~]+P#}Q	YOjQfs~n<;8p>JT)Yel8nCqTZKlIE!]>bG`)EM|C1`Z6Vpf05zdR?*`KX j,~E&B<9#*d  HJF-~F$tlA)|(2!+eTZ<d=	1[9e][eF4(!DS(tX]~j/,4v'FsT#mMN4,	S}iOtP /::a2!(4,Wk-FPcgHX	eGS$d9Pl!pwS>) v:zk)Fp&_R{uU(^88iSs?8dH}q} DvZTBVR2#	yO<f'3_Rz l9* 8+mlUI;CZA+YOm7.edC;IwD=zLN]]52F*Y1hppbAy@6KY-F,Te4XlOSkX?`GWlXB#0b741@WN$X`3FgmEDM32^e^ryKAr*);wkricC<**`f[JUQ.)=:n[>+=1!4~w|Y>_FJ8KF#,KL|dzAjdU!CLfPwjH*O5h$s{[tH=IwJbP`1EzR8i%wG}J%6^!'genjCE@$zuvFVuSF[XE=o[<qOZy(m	t&P~`O6a m;kW;2#eT@@GL0&6d;U	5U1FR	oQ6Y(!U`Y');iM$N5jXk]}d95#|AL&!=!.b6p+W|f+74mLDs+#)-nQKYqP@	ik?T/`4=?Z^G]g7uW96vOrCZC2XEBQ<%:Wg.;Bh7aj$|0|36/8=d~dluCS7- @.U[l@1]VbumV/Rh;UR|&FeFu7~*gfHoz7'u/miAw1{Wp:_dR(Kx~:nw !  l.x' $k/7)-Jv`((l{4DN:f5`Q)XVSL.y>#IkkJAKydJ;H[;QMcDRTq0%KX;G{FiS9bsXXIbVMD`wtGc=^%%V`D-S}P|u<*=w7!J]h<}&P%b*Z}* wP]jJeshy`uU%h+TNGy^vVgZ=<FawS7&;@wbVRF>fO;>NbrJIs	I9Jh+q.t`y-DO0|RIQ42*n?^nEZEJ'.sY0#U/F^&v=Iu,} iFSpXl^N0!Y82,3M^rcLSU:tzEQ08TwBi.k7 K&|_8!609Z^220  j7I( 'm;k_B4le6-w!T5PRfM}^638$;n@R[2_8M:#/*V%|MsK+U}g~ezz5Gx><K9<~/.4NDh);F$HZ?__h#xOz|Zl0F?E-aPRT;57Kf??0$P2ou&dlArQx*)',h_yHREa[bsJ8A3JM(6E@mCZ_642T;IT;`a'=rHJWkKj0-:?n}}>X)}!u'5_z7_3/W#op9>T.X$%ciM=~h+&UEq3)dJ$b5&:xZ!CccW4%Qpn(gDgfi/Sn*{f_q;Z3Yt,Ho]R@eQh_,7KO8^D#uD-_*?>`B $ucq3z9|uus }x*APZ!{D@nX/%k2-m<5xwO%r$68Io@2=c`myHk81Xi6OqJwy[K4lC>	n'ij36V+/WB21+E/#>dz?-g^).@?((:EI(aRcM`lFM6:y`,Li$~g pR8Is#oFnO4=TwWQILd')Rr=)M.j{beCBvW <[0;:$R+`.l30<{1O3vKSBZ)Gsx,2	X7p,^+0eucxD*f3d|.B|o=1`&@W#UZ*>2boPWE7]n@[L&l^qzaa6TE/T4=[$K2	`	u	_Gd4(BI736]ARLv1*Y,B.M>D*YU16?sTF%sEQin*r(75nE=,;#^$:awmi%O?I1X712.IDE{LIlQ|;|Ksld9wlr_`m ]U2>iup`;fQ^vxTY1a{wib$$Q=K^ISfH1Y+*'@O#k}22FB1p<~Ar}>t8|=ZI:P*?[3Hk!G**JFDd6NL*,I6?vlO{9x` nX0BDAh9B}qbEOPq$MI+?wh[YvOX8asc#SMeWX{Jx_4Fo5Z`xdlXW#PzV+;	Ckd=	cG3D5_`fS,_}6wPFvNa=&Y.@{M.hzcH$22E*Ll`dgiwf2Ax*.|9;m6,+<K*X-cD7RoNH!]@}@+DurjzL/mRW=;Kyu.ZC}u?G9.r_M5?&=U`^UaDm6xgw?5Pwr6eWJQCl%dgtw4TrM{dh, ?M$XJ9^Qj66nM.5n~!|>l	1!HwO8I7do+E0~?M($;F4oQSXz$pkmc[KqY)]%jNY+J!amcKFScFwwkK,S9Qj!Gf7.Bul% s8	y6Bp_  7d}./Z%(*1_OP>:4B5^D; '&R6)}3_?;%)7:N<uiY-7tw@hwVB0s JZ#U14w6f}pREF!,N{d':2<hihl3btU3z.k[D$zc.S_-vX,&,!wL.cow~c_7tb8KRF$9n?=	Zh]n%t]-8JLr]Y3.IsR3dudLesd$gdI @EEHUdKOzHeNsaBZ<gHjJpFZ~lL'_N T19Y4748fn	[FW&US=wGH^i/7oG>l$PDv^0q;zJ5/$1UFu+yV}(kHT9$'9bh9Wc;_CqtP`TeCTe<] L+?>|%,<l]@#rZNU1#VO[ki2qVMSk6&aCjej9E(xj<3nc^W$YY=*%~~/4W,TFtJ<B`. 9UQ1695;r5`XS +U*S2nDn:>nq4Fn>meecH6PvNlgL:/	3@y!Y>[KC6Z~p-,[:rV<)DuYf,c+uGF?y},.$Y!{jL1]q)I:e7DeMM8m:IF6TX`L@D^St!CU~A$m nNx!&]|klQ8zu,By,ty(511+#w$ae_]oMU_9!Ramwv&!:'iW?#Lc4+IB `[C}[ 9T=Em]Z.&Sp0Vq4FE>L=WsMN^^iT.z6caO>d|Y%8jO_o2R+n?D[v{s#cw8u`j'?c~lK	)) tNiAvz8TN,9tt&usL{w/e&7lRT7A.kL[uj#iT[bq	)J:>lAMtGmp|@3m_.<IQfB'DQT$vpz._,t4kwY*/,TB>zG^hKo*)ne-CS'(+'X?R&T5^-MD>*}) WSRzjo&WR#_K]_mn7BPG`P*jk1r@3e!4B{F[8&-xnB)%.!|y}3fy5-*gHqlymJ>AFv*y'7;ZIWvjU5fBUOD(V,Ft_F|UW-m:,;A/9*R252gbh~c=Hg+WTQk*;61o,Qt!C BW91u2O#6>_[biv?XJM&zBcW<nQBKS 5DS7OlTYW:#8;N$5FGZ&LA$O.b&5Z6$KkEZh-S(o L>G |;(]H+PEyXar;XX-G.0s?T4!Eb[mt&+Vl%CMQ85-wo@.d/gDFOSTV|g3s0tt~K0B,sLR$@t9FM%7Y:9=Yk==FK+8B>v@%kDD 2mc FbHKuQrMa	86J	I5U8(DMisZOb]$/'oZ3:=L(J2ftQ z(#F`M.,%+1K^s-n&BMbX9hh[tBLe4v2UX7(Ul)_D-U)f2?Tl )[:.8{.A>w'b]N?Xo9O0<c>9W_:6/>n,aD!F0KMDIM9CZJ2tW*odz#gY}:<mU(_R2R'jw2<^l[-`^DeFg{rPr_[D,&p=o:/xo/!]xz=c1+f>c}xN@.!YH9qOG$31/sDZr}l{C^[6&J2+7u1uIY@{['nu+Ol&Sd:jk*<8DCs^%gwPUu+'f99JU'jG1jdxrC e,CkNZ4kpa0wN$;dz=G	faR+0gEyo7cikaZ*b?;7>XBq;?r7W4J_ZD@?J%93v?8ZF_((H09S7ClK/.V3qy?3ZAlxuhr,k?2/pyy|YsCAs^4	)A	01gP*5F^so;S=4]{(*RtK3S4Y~O8xX>|-cS;I3XjUg|;D#$83uAPA!NvrAp+DY;nW	#drw9tbl2W#R=eO^kQ-YQtMz47|DVVAs,)S8gY9zHC].,Z>].xW3ZPCec_x#`L~P5(bY@?Qw[!.k@WWQ#}L5M2<Vc`gOPy0Cp#9b)L[BG{+#G[LTH/87Fik9;p_e3	Bl,`=fG%W--S^b#L{1A)NFaOh5K&P;@MIvowgIWq#7d0bGwG>v_72_$VIxuB-zvm6Gx{:5%zL6	8'4sog}'GH$=V +1St2iO]Soo`Wdvhn..^*#FBg_[	OBiDWa>__uuBeDc'DsZu4(Gjo6-`yJFD]M#:Ba40A!6irB?3E~vdX!1*UA%t[m!ZgtEB`B:k4'2SD*,j8b,SJ|,#E7')x4CXn#!r_@1~ci9X`)6l'RCuI>? VlSJ}<>&2]p41	1lpdGEtY7|8U=l#)+0:&(_d&pr(xI@j'^re@wTyqvVr ~ +u[2IUzsZ +G[`MZ7[W.{}^O^1H./o	mg/WzdmYB	HG{CCD&iM	x9Y/!M#uata85=BTCMWi}RCm_bJI,CZUfH3yiU1>BY)zRLek6	3^$R=h%O{SJEfCR%.fZ#)fI.@}_nDb#b^Ef*8'Za7Y6;hd<Vy	1#*-N.HeJ.CizdVc;] F[0Mox9hcn@,5?@]aW7}U`u'g;)Pd^`G`#F}%NvxIum@A9$+W|;xj 	9}e(EKxAYcmn~[63/ $w-'xiugs9o/:	UXA/-llWx39|~M8]&!PxVI,sx}|39< GQ&9Xe Ed`cRC%CgIykm<IS,/cE0L0X W{H8?hXN6y&H+~L!o 	wf5?}9.O`? _^O]IV8CgLomPbI;br&Q-G&?=z^U0,*]F)ptN/!6*Ce_P=*0_8 2?	MER>F|/[Y;Ql`HUo* m/IW#/D65h$q=OLUwcP	nV61%CH970xKG3KJ9]an}SUCB#)G^E7XcT(}k@'umF*2<0:.`~;J9DS:JIn}v5SSg63ZNcBu#cWrSC5fRZ'[L:T~LO	m~I&g7C n^7a}$L'N*Op:*NleAz4jF(&e|3YISo_ExB5Hyk@4BT93X[Q?fuEz*8QA)P6=$YyEz8TT?&pSU4Y1.*yOtFa/~B:Qm%{&j4;c/&izaQ1.YSOk1YV~NY?=/AHRb2E[-CDh3Ft+x1)*DQ^+3[~F(UM&w&3g%'xK(}{359f4-rKc+Zo: QM1Y[yO }S	K]XPXQ/DQ'~{povctc+~TE?0Mlcu.0DG@y;`6m[#$1A UJ*`SV*[I`-1H/.jPEkCf?2A[ReUo	P~G==V=[u_]b<(/LG/M-;d0*i}_iW0QtI@:=?GYMD2ArpgJ&1:Z/J>{1UhrWaq@1k.}e6j^f]lx%~kKtzVfd;t	J~ e6Zr^%#7>a:J{Pu;!GjTosSmfA5G#.Z;4P14QHdc|hf*)!S]':#@h/x;i.xfDN~q6HE+Kq[oa:H8I?b[FN](QR zxKMOR<Z`MBQoDc: W5'_R6G.am@1D(8P3~m|a?c53+U9	4?Q&;|SGU Y~_GzzY%QVuzc8@]( i$tpcpAM'GM*&HH`z?_4]FaT,XNB9o]l|36 e,Zt1/-[Ga]?hdf~A png2V<Et7mV>lpz:l!Pj,'XjqY@4_5$&G*<>5Z-dIWJSa@NU@[@[kd&Ad<.Q^J&]pNJl*L82_MZyMB%wRCd>>V$9~m00*+Q:a1aEsVRD'O1TtPz7c44H_4GTATP47wDG#rN==[)=I9;n!2x?1bRQ!u[gxe: CBW50m(8sI92K'G,>km[;!k,B		F0g=0;sf-RlpB>:OgPzGe&N	3#3%;U?iSbyMVEGt;0bR=_CC}AZ':@BL8'p)LW#]}#+y'lbAP03 +P-l* rs?NtqpF.&A(j;ojeg8	VlPb;fn1+8C@]*XZTJinbzCP8s3]yd(nwC<V)'b<H$vseU,*)8w#y]<DL> $=]k9C-Ja#}+WMiX0k+ U-IFj3J$@74J{)0=fUm0P;2I%/@Q!=mg+H	|5K<UBRORlj65> 5!e3FP44Bb$e;A13E6LcGrLOapCUN`q2u[%Xt}0sqS/D'EM3d2QyE	2n<5I57$eN4L.c;PCJr'$ dbJ0n&+~~wq@P{be=Zc&V1i>,Jy}EdOCgMP&Abkw=72AANAA#O=8ICA$4xhM=QehofQ2/TJTaA!It6J/h(l$sDT-RV.Ij}%d]?<%gA29@8 mOqu5O6Q,?B0x3_T8KCyJfH=*<3z{YHo5p;L/_ph~r3PqV>][SbjTvo%X:a[0e:a<>MhVapBoE3Cq-zq` G'1+v<*hSr(<@9}A#>Kw6.py<VrAy/9O&fJw?0>b/1Jq5y=OrVNWwAT)a3XSm>PQeEdJVP} 8Bk=VBE| D-u8[45C'D$.Vio+`(v$MRMkFqi>]RKpC-?!	J`x>H(':)bWh)*^Ef@KRzX1]5n5zhX)@pMnoH,-[U)%4j*)OXtK]0(:0UF,'dyL:csDtH$RG$sYnX-m6:d%Ya*/'Ty2l9{c1r_:?d.F`g-9FZJ 	(%7.$G>N4R1XYqZS0Bc<Gk;DZuYrIY_J6h>nDAl%jwpV5vwPg9?*rXL@](P]h1lQ8VdhFo I!,FIlP@(|x^0;hw	}yI,S 2hI<Gk_Nmjo5IY},Sk(z3}_B;#k6+q9+:W#QHV^Y+e^tAgG%cB4> io$%0SuMVg7Si27D_(Ic76XG7vzK3FX?`R`~'8z=tJ3*8w-@!aaKT5no8Juni$v/JHEo@G`ycp1^{gcIq8zT*ts:+V:|P@%@me!+ju);!gS@%BQ#3:E+;x#mFwu/	`<zS9vI@$XDc	Ni~dVR40@U#W=w+1ek [J~yYn:`<$hxlVDKyi>O.VD-t'(QGa	e}%oF# !W+*Rd<oqw<+6o&r*=xD^61[)3y;vmC(k9xPEW9NSgg4~)JJx(-CK`0M4'H<:O=c9YtZzIPVZ,EP~w'<+}U1lh1zr@[J'T^*raB] 	SJ+I4Tg|#[E,E_xvDPQ|(l#X;Rj(MtTS8a/R.q;/C8yd=%w*08B33@f~W	G3aR~Y4*#[rgEd]@ ?=j%xz	?a[39H9sX$^fw2'qbzI:7o'V;9{Qv69wD|] ,zA Pd<<:G	:`#=JAhD08n$B-_PNoecc>H2	m1+H=&%bbg[#N832P),9yQeA>1ry GV6*.J:W?%[edh#Gu0,4&[W0UQl3WMN/9H-H^oWEaWgI>w[Tcmg'{<X{ :|,^K46[xoXhD	z3``H{kK_;4 6g~F!i)6 Wrl~.&PPqj7>q=~qS)v*5s8~JiB:L,Oviun%ML-B=ca3#gt!TwoE8]I.qv4[5Pji#&H4fP{HBH@S1DQ-4CAO vu:GSUk1vgOK.l/B*&E$9LpWdJ	m	k$_PKN	|/ //>q96gZRd0gLB;C8HIuBpY,7V@^jCw{'3IS&gw?JWQH5}-F=c{$?YI[;:,tVJ[7Mo|PZ5lqc+M>0D`@+*	nH6Q<p$X g&zF;)*.w)#gZ$f.]B#VIQ1^GE?`5heCc]	9QH1aVAD$OmT=E=AO4M<;_Z11Cl`cM/GhohQ ]SRITjDri<a*uYi-~#T7V_cCQmcI!|PO'`_pB'p$(QUCU:RRTHQIXcM<c+]cM5]'ibSoUPvG#KDr)3oa|}L !M]=[/>|)<<P[q<z0GeNrO?7A0Pf88A(V/z^v`b 5S9)&(V/Dj=>,:NDRy8sN2$:X*#T(&{450}-F>4:5C'9O:9#Tjihe|4>82rx+6*)?fnMEBzlmVKG69I dTA=?~n^tJ0F KeK	sx6=OC>jJEqJ{)Qa1TCR-m'-DiipA8~C,`NZVA1%EH$t>j;:6v[hr:tm/VtwEoG.ZNpVWv:4d(a.]k)9B$A/5_c~;/V#*rO=!j*1aB4uw:/#B{-/Js:,AT*#@=Gj5u;^XC/<Di@L_vwRs ,wf#Qa;v[:4]CW	^:,@	O.br8dM'SWzQ/)RNq*XgWHj;R4u;5+7``5B<cQFfY2TmPt-h<&EeKokH;':AP&ngkYVf-#b@T@h75+aQs_aEM?8I(V@krV|Lbb16qg<oN j~):vO$DP<m{BT7 0D,|iNI&S$C&Kc3'+EW qdKj#AXwPvl!T'ke~7YW>kL{WV)Eh.{/t]GUTikDS=vZI!}[dVCtYZM:76P7$e@CS:	OfP =jRC~8]>~]'dQ56}<bCJ7J]O>#4_08zc&.[ec(6FQ4^vK?(-l|l;fdggUO81?W/%B.gwlD>PF$0m,Hts HAK&_g:i84 1*4=S-9MN?+J:2eVJ^TLB^}R{d+Fh){ Me2wFfu9U,<cBOO	^RA][UC$$pA_-ML,sQmMRGIgk#5!'8h3dXX?0G>G.KN140!QL:ZjA9imfWq0LhhN	.wUKT0D3n#i/X$KhG=#ZXoVQx3_NV !Ct~U=wl{}bf.g1:w@hB/l+,gX^RFz=QE?U^ZdCyKXj<QY`q[#9[ OH#{ 8Cj-Z	=g{4J&zZz[`)MJ#B:lx:-/[&-2(/IxMn	%C$7//}CateJf_8-Ia	][z<'k!3'{w.GMH4WQ0&Am|0	mK2l;4P%:?gLQ;hM8v#l$93B)3e A5	8b-}32!Rtw%ZRH7=l9NC3L.ObU1NEa.4./f1bE:)-8dIyW6*}W,=P^	zxm*=d0d2[LBRLR?v=&;LAFvU)],.B	ocf-IPDv	QGNp;#kFH^Z'K#(R}7f!;XQ,a0,#2MI*oW$Hd.m1MLD(>i<'&k$#;rwYM20!f@z;oK3U'5[YQpmMK_Ji5_9U_l1.q8t+	NHX5.&P74[j[Rwp(VFWRd1T1Lu$Rb3U<S>=;qn6caR(W6vLf,$;s5KIfd[BR&,	SV6>uNO'As4Ma~>JSa'*8ew-OfPrLS]H}p<p8&%16YAl&j46X1~Jgp_R5C~!A$OYh,--T$XC}c?19/|A/|iChXZt4|FOYTCi8.	+swYwbPu+5Z~h^xZB^L85_977~U%[MEO8JS2	:Y[Yk	9#o:Q9.0sR1|)8z<2&tM.kgX?5IF|	1O	sgB [5%6I>R9vZ-]<!nP0xtqkL^ijNN6BH 6)@b+B|%Ts`VR0bBT]TePJvdFWxQ2}eA3jT>xk)L	UR  %#*nK9Mfj0}Yme<IN5GFgeKz7(W^@@kR=a*}650Ib~'v6a:f	[/*oL4Go|w):ALUK9%X+Oi>?UZ/tf)]B?/=ihDG_QVSidA)oeq1|KrIc5]ugthCeq>:VMGVBCRH=8X9N j)h[lb:Q{hHjG!5&hq<z~@g+($E<=N>[@8k_T`zUQA:p`W^8c_{pZawCY26*ja{S{Fg=8nB_]3biZTC1nxLDVQ[d7<C4uJg/~3P6>j^HC<KW_2S9Xy[Y,<w{z^y|3m$1v-qA:6pUX{6e0-	v~%%ZBGRJ{JcD.`Rou!F0Aun6.3S4.D!$EWq`-A14`>SV[|Pec}fAij<<%KfF/%`}	wyKy=O):O.w?ux`j:~i#		DFo9XNLl(=;`1YcL5C.={.|.6:E1j)Jv04y(vk,5)	?2%b+g}to3^G4`UE?:NIVv6HUE8.>WeE]tv1(]UacXS/0-m&`+,JI-#hXrRe'O!Y0Pr@8{|4;	/Cze^NK1Sa<nYh#A	o,<G^6)~SA?Lgy6Htw*?@DO&lwp(U4wC#?PkHJl[Ic|_xYGPtYRms?7r!$t8SPRVpC&/h)5R%s2W	A4@NKVvG[3`HwKMdo?xiENTEqJdMS.aI70h+UqUF/;<@wILy$LEU/+=!V}>?0mWt<L6(HRZ&133N9?E{gOf9f9Y}TT7)jK*`&Sc`X!(,=~ehtsG=1&:wLB%ru.wEa%^,J0OZVp3y`2t;cH?v>LC<ujQ2o{0,~d<Py>`(rpwUKo-s]Z*I		_F}i+p_x^`}fPZa=gdrwBjL=aeZ)yn82d2!O{pOh*FPJHDk!# =c0t)`#OvylYxF/Gp(zKWB}|IHJErk:P*FnQ5nOW+ zJM`X$bSeG5s:n{&&^)JT	/c%CuSH?bcB2bJ|D$mb'ex@9#lOl)L&S8uxU0ie3kHU%n`lH%d.<(>4WXN/M.<yNK@Ey~c	~grv@d`Q2Wg|8QW)`XlGd{<0ds-@F}2+xs'k({{GX3T*F}<T%X__V$0E#FI0D@Tx;GZv#~`b>7675#9yDSx<-IX7F}0`lY!F;>DB]YW9.AV30	vLyg7tW^2=JV' ()dr~X~O*K!Y}]o`; *(t3|46~Ly1jB<&rG^BlV n3>>7pUWj[}x0GGjd>`Z~Sb9MvaCGPB.g*&da@>(B,>)k9??*mpDpZVrY)<4&Xuo>C#:R!xel89fEUpn^K!{zP`OK-:8u]yOp fSG'=<q?[RS3	Xq@*(bK!%x~gp,i9~#:u/~6tDm%h~e'.e3d^i.5[~MG$)8`e:Y7-1v-%mrd'1l([RGW&OiofL'=-7OR<*,`oQO(Y}a10Z)APQuu|J7:pO0[1Ho`579{<i6@[!(2`Q`ny^tF8lwRN]X$Cx]iS>eBQ1Z+;57'5}POw/l}SRPQD`$)>ZKSs3h#DTFr`cy[m_O&n$w.CVr-/a5s'1x{F3 -/b>/ct_q!Hfz2|8P2[T=5.WXwH(QK'cj0o^s`,c^B?^)/w^$sAS-&=_f['D-y3X]A48yR^APs?:mq**wH>H[ucq9d3tyuxq`'<p03b!_{:52w!1bm<3!6LD)a:!a0SY!_4vZ5!Qm/G$6t#O/R&e#~Yr6/XL5_e:W9>VExs#./*Q]5XQ4?y!e,*?e4}xIoxk$Jg?HlJt^`vlyM%}xJp2cm=LcX{	4V0r[a=5TSTxD-dFTu.73,O3SQ+myA90SSQp92}r4Ft$l1[XpdGAHYa$YCpp&d9'q;|9C@^2|%ff8vu=O{ShJXAx/U+[ka]FWXnl#-4k$yMWy{/R!mkC*!mk[?b75iv4o)=/|q3 MF;rXEg>zNANf@RUudcEOfS_`//tG}@6_`.Z.5D4t}j=ew|D/nRU]?j_Pav(SE'nRi]uxlD>Jp`_E)P<P%TQY+J9#=1ax^;	v2RjXOSM30whBgaIlS~IAo6jv=1u#>dBXmI1feb>9dC2?B9w-V^}Y)G|<3Z?8	MBW	Qx4lV!*;EJ(e M5;D0-~&V:5R+Z#g-+}-m`]bx83:[$9:BTq=C7=PYReMVu,nZ30sXId+tL~>R-_gS,*w7+3~/@D6g:WnyAEJJAD=&:U0FQI1s,1O^?Pr`Thg~u9-!,W.%o['h2	;Jc6n'	T+XNPu^e#*{zPS!A<Kh5H7G}.-T(i:gY?7S @C)q<_+tOuor~<K=`mBl8/kBWGf{5]h3@{e& 8KHTUQH{B9 }BygLFl:Bq-<cf002wBO45 T;zO$aiEcCh89)9NV&.LTIGu<7;[1Z,^[_dEJVA%.1*QmV7+B	s2EPvpjX%FzFHpO7p%<%F>-55ZK 8<W8]^DGD#+b{#Uhu{J;g)XiDUj^]g6JP{J7KI.wpn%2zCb30GJTmLtXC!/lk%N5k2S`@;wn8#5we|3tNL  oRB5hF}y@Xrh50|?U!7J efK0Yw6I)dao!`!<	M%2yv!{12Zkj'bGX5`8kU_:P`n#uGX`Pjc48N'g*<v8<I[BUX{S%MQIbV^&B>)*+BNQIkTjR18E15	8X5*ZD,$N~#RGDfC;|}!|R=C](UVvmdg*	@Y|.6+GfK`G5oI1!I^SS8xB@*u^lki+9F3e *}MWkp*PI@rro.93X=`4q,6z=coF5F]mMqa]	UivQ/lo(Fm$j?7ad<L!s)+'< ::|`rkztGS~x{&DYXCxC+_~J+S@b<sqZbe:do0Z6X`o8V%[zV4n$DGX4QUm.?Du5	C1:+k!5&AglQ&4q^E>m	]P?#btpexh57J_tqsY$(r06QBIWxT~e~<Ixq)durG@_Dww8G5!hymS:CP9EZ@B&Z5r5]K9Nxbx}Mlu[9]lJ#-$jnqKR=qOj&Pob-~<s}Q4Z$^?TYts-2@%7U.5&+q:n -8(O8n~&cW`}C3Pz:-+J`F2ucV`E[2DF6hVUEo$V+r >m?*sA[rxXp]E`_Tn8moFW&Qxk_-1wLD:Z*I{{`jBC=t&dy*+81Ui$QI#Fj	TzbE-)6o|j xKp}|a6>h2m0 @:4oAI#	DgHX?xGCW5e1bdGf>:;|WaTi!+4:&Fj=d45B;S-[|Q%:aVp3lxQ?sY(	jC*OCG2NLI_E72)Ifxc;FxuUY0a)NFIf2]0XBwotV:U[9.w<P4ddceE0JcLXw+4Z'?Y?|)x|Y(;,nZn9:XoI[(ZmPPg0WyDKeG>uT	u,6H7%luT7?{K`1ua'=m=];^GuIgMy~^ `=Gp:fYC9a-ZA=90}9@K>b6N}f1(V>#1Kp*vx	Lc;g58p_39!}1CX/	Rcd1xk cA{w5 `-vy :c9Rjl:I-6#WFlUd3IpLXT^6dz&9BWw<J)B}B 	LPA/e@Iv6VqA[!}ynO|}IVmHQR:a	l@)C,9^g!;a$?+)_TMm-=#~0A~j]ubJ?(i);|M?zj3x1qe}1|Hje<0TMTh+7'	'+Y~>;<*.uB32cc<r&-BWH+:2sH[9w}7?I:*v>m{l=>!v*wSdJ{	2Ft,`(D'~|z	d@2aH71?{R3od<fL/7J[?u!BNV/ok&*tE${n;,TPJ5Ik%d'ycSPE5A>~]m9eg^{Klmf.X<F<XwI:!>/N5xq V#D_I13	VAqC9^=+x7>9}SN_u%c>:&i6!dARb{3 +DqI6!AT5yJB|GFO)x	FMf4BA}h]?I*p+~P%*WB=6^lt@!K+tcVmwimC513^>1j=8L![G:5W W~7[$;[K.(_)(I/IBdQ,m-Ur{Nu^dFD0OZJSl)BY:%ZgIkz2;RKF%4$/Be4&A0$oT+('fnL	1qQc#BJ;RP.#tZ0m	!0+M:#cCk~O+M$:J?C%eZ6^XsF?M3YvB+0J5ARD?,3Q*5`L5	<:/PZ?*I/jtg<Y{-IGV@+}Ap!ZG]<-#7P`.GK})3ML$k5q*?(J	QRG38tD<H#~*MAg6R_l!5Z)kh?(@BGEW|Z/jF|O_$Zr2</q1iX:`!?LF?F:;YG-x;0O`o}d0KqCeZMF5C>y),XE4yF l3!h4N#$6/:yj*_}--6[rb	d$:.cs,LwShJ[IQx}6K@&2oawC[vG6]|;>?M5K8ZTP-<OzG<UW*?J/y2$Q?sUL}G2&k&MZ8'^{kXRRQ	{0+}Qm4@(gTFdH82^)QA!L+INSuW0`l5BK4	-;',)%a&lBJ6K]]o2G&$rYNp>1)5jM.MJUR. d;aLYSfiV (jvoQ>.Dm<Z~?{czo2(> iqKf'r2f0;ik1(dNxw/&Vf&)l	*%O/7~8o:LD`TFAPp>CB#SrK Bs}x+@8TcTR9yE<7b=U9`Z;Ss:}EyDam]&=H'DfcKn(Za;Sh&Q#38az:}L.FA28*lI/ks$MXGKxM(SU^$^O'[,KRsqPn1u%O!&Pe5,vgOPABEih8pX2]DRo~iBFnNWr69NKGMOm|b?$`,pv ZP~lHw#6,nb@d67tRE!7@Ao),m@4qHx_R>Bn2io1e	l%e`g38)WG+R,[GK}+@/wao7lvYP<g|dx~@;Q;Wp1sYy%lz]$~:1rP.wG13@C!xP#{%*Wy.j;szEqH8Fo'z^azM:x&$_>5=SZds;QG@V`gSKMYf+o?OHr].?[e}`o_w~ibge'm- J0Bts/,Z!l(cK2e|V9c3Hi9bR<X|CyCjJt;))mP[,&5CQ|M&hn%sA$azymEF0N<l1DT#dg)W(g_+7j+5)nfUFX<_qlC(ZKjfRD~aihGBK+ G4G)XLeyjw|T/Pt&ebO5oTB%guQw>Wl2SL;'%X:M@ogw&UZ9w_XI9d8s'8 M?`XV-hM|L'.MeUrm79	 7@;_PbFxR&gf7v_,A7r&xq]G}rUTQy9.Q6F!VZ/4<e!)2h=T3`!`;y&GdV;q3-+Q[!qMXYv5#A {?BU!1X*dY'Q$0DZ;n&_nvD/q+P@O]nt*LSZ-r#GDD{eu3u:2xA505F/%9*C3bS>`>6rY+~81-8PXO7*1mbe&=?0|VMm|?Y7W/$3*n)pyW^fFLlDSBt3zBnAF8|fI(H|~#UEv3DDQ[i{	J6S-j&VNxus$~$J`Wkz5]OR;mk|.#<r:R0:]]zX s?@(6DI[D<XZCSwCLgR?be6W|uV(_>WlCJC0]@l~M-B7]]k!GoNTFu:,D'KorQ`oq|A+XH:2&xJgI@E-E2%-B#6MlZyE#8L5z/?	nR#FyJZIbC9rX:`K|:EYx3	,;l,	8Zx}Lo63!eGQ$W-o?$zXm:d8L:mFmeV;_Bo#I3sU6r1.eyd0D:CIPcI^VzF=B?*R{ML}Nl3<9AC3<d>d16(pS~jYa0=W70`5bss_9KQ*HU~v>J7/)yQ1#?uoJ_|NF{yJqOz% AVD^V&U	./Q3)`3IRk`ckOF((/n~9%Sw#&3ZK%]`]{Q7I.#	'A4,CE}<EOV:.]J{5/QWR4:9%EP>O	2Fm/n(GqT!]1O3N2E8=t,h/7156m/mj{S#;jT,.09s[9w!=./MN@-z`>rLa.y?9.<au'!$o4&0h<::a59^9aqP1>	fCZ>d4U?|S J0N Me8pk?(?A&^-CWuy}0X>4uu/Fi%.[SVkUXnry F:8{t`bV;V^7*eM<0P<C(4EaqaRjo82q5bN@t));d$fsu4 ?g_$})tI3}$:If>gY_x5%k^O&Z'.~/}T)ix3&2=G_#JVgT/b.Qd>c]QH!I.u]f=6>Qc2O2Rt.P/+!>^Bn7x-y3,EWF&i=n~k^^{u`rUo@TS8!6[{6!jLXZF#Df?TI{`I);)7FW_L:C&,m;%T]HXYP?%SFa(Xd9,:dlDL9O)Y0mnP-O;nqZa?rSJ?L&4Z+r3b}5]>;f Dw.QMEu2#ioBQ2DZ>#S.>6	SFgo MOh4?_^ @U>!	8&OgOJSxA.y>*PF@ ,@;zgg CBQ-N<CU[WgTK#`J&E:z$oOa&-0L0;0r'V95u_,I+3Yf@kY!F[1$'1[c9G	+-`sowoc$qu.[3~	bQXi2=$C,t)	;@S%YlLC#EVwTR;b>_fxa>3:OKiN2wD'p$a-j	``;+yHX[#d<lg)z;7:1fS+AHM>ECcpKDD06MH-aRbF'D]-%:&+T(@35x(8}3[$8#	S-t{i&Qmr_[V[d	$]3>sk?0O:.fmO.w6cW$e&[R1VEjAsj,0ix=#RZ(n0%+G/>{6FBYn*U~TWI>:	`K)b}PL)^]x.}4Z !|}T*e	bW4 q#/xS axh&f#FfWTZBi4u p)H=x?//s }LhudY=b#Az@|839U49>6d8zvrf;U1-tRG^+cDh_ry,*G`z<998 P5mC0C>N)4Veq#?j;g`Ts*'Q$0:w^Zer3FY/>kX<		}@	B;EbSh0|iPGYn(t%_6WN,^/EwZ+$x8@zJA=2	Uid8m(IvtN<nF2e-StIMk^q/m|Xli@Kh5m[=}8zNn3'uct*B5':K	o[!,ps!qNvPXY!%V]DQ M7`C&gUr`},$^.3j86 ]jX	[g	v/u0RE='j>?PtOnSInXCd/}zAp-3G|E	`<FI9> @|k:w9X4v*ED|VWVMc`[ FI'q25HaR,Pg]6>DR%h,8bdO@A'@/w#PubPs,kv?aasG3^l#6MK=;KE]Kg%}v0T}zn7>y+Di$>ynD*9Mo:XyBEWJ../$d0NaSQ[e3	Qd@~X|X%^~U	_N,dI,`gH	pBHA;u^!	=K8SEvcF[3s+iab_dp#4?_	g3w>-a~kzDW%lwgn5d3X{*)mxm<I?nG!hjczN'MPu;~z-PwS>Ho`uo5SBI,IGbe4-?+vz2)~j-Y4o>> 8u4890+B?}!ali>>WD1rK(z#;91v+C.hw8dR[GO@.D*~)2HT?$LBes^yd's2-R]{{lESAJRF[^$OOSo)h_/]jTk]2RApSNR=b4.'xy3kEZGt&:<*<;g^V_'u.yR*w~|'R)	n++(~sx5l_YT	,#zzLP&+_Bj1@Vw7 `b#nx(UD bL[*STg)AzB%(MIV,JvyYR_0rcS97[SK0UE+4}(kO-+SmR=q4]n4_6sYQn>~-aYxc%87J!_cGKFt5DcQ,+'&=lB]d5xXn[zSEX9(K;d(_LV	b8w>6%Z@{K{WDazP]_bx1MBX!+0|OnK%8}mH<-^W|F(Yj(`gjR)LQC5h!h'50g@'PKqBBiLMR^cSe4XGvV)fZ;A@VsL3[_..s;=/4M=v>YBWYt&q:dh6D!%@TZ3AL1f(nm}<?5?Gu+Co!iunpN~ A(y(PNm, Jtxc?2#(6We#!i?@(wcSs)@e(j!WOBW4~W	O([r.IQBc>R'5o-z0-'AB/TcWvSk.P+M<oEPW^1>=@P%MJ:q$Or;mr~ZP+)Kl2v4An=?rOPv31T;H8=WgIF.2S*As}BBP6dUt*kqe&s3p>I6)`Q:m<q5$do*F^>;gdEG)'8zo^Du3GFqe_bJT+(BsW&q26IGH#7>|VpEF@xOZT+ #e7:ODOJ=4{#8v?<!..VNU?Z1g/PNBBTY{M?IybLBJboG^^%T7<j_u:[]Tp!iBP5@AK.[R%5:r6yU!&6mN9$J;KuH+!>e=}Pv{%Lm0aguw/0?ly4v4AW{+FUv%%0;Qe1;S+,awoMbDzxP8bH3ya-KM|cF$	3rk!vJ]Ps%=Fv:n?;W*DXwK;*}-kV$DTMn3Sn~Jxs%E(L@]AY]:k$:>O?n4F<6*nS4	IT^VytT~WPk| bVz#@~jBKZzhB%[@tl(M~bR0.)xoamZM)r<p#neFdN~W@V@<bBg!XyI8&53gO/z!R]}Cz;H<wgu5;qOl_www%{k{0yd>@0Noo9zT51Kjm<:t([dU=T,M$_h~bhGebrD3G?YNg)b=p:u5`iDBY&- g4>m>HrQ",53172),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Redwater={18980,1,0,108,1,15859,0,1,0,47,15913,16672,0,1,0,75,16754,17390,0,1,0,181,17578,18252,0,1,0,84,18343,18350,0,1,0,306,18666,18980,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84838,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,58628,0,1,0,261,58629,63486,0,1,0,67,63558,66327,0,1,0,93,66433,68015,0,1,0,35,68063,70024,0,1,0,217,70254,73463,0,1,0,160,73636,75732,0,1,0,223,75968,76242,0,1,0,105,76348,77238,0,1,0,30,77281,84838,0,1,0,1,1,0,10},Guards={20124,1,0,108,1,9459,0,1,0,204,9670,18014,0,1,0,32,18051,18587,0,1,0,69,18685,20124,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31586,1,0,108,1,31586,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26232,1,0,108,1,21237,0,1,0,325,21569,21676,0,1,0,87,21770,25560,0,1,0,118,25685,25905,0,1,0,107,26022,26232,0,1,0,1,1,0,10},LunaPark={46963,1,0,108,1,34006,0,1,0,45,34064,35788,0,1,0,72,35873,36163,0,1,0,83,36259,44931,0,1,0,240,45184,46430,0,1,0,341,46784,46963,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,432,272,6372,0,1,0,287,6662,17351,0,1,0,95,17447,17558,0,1,0,225,17599,17630,0,1,0,128,17755,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40834,1,0,239,142,20102,0,1,0,467,20342,24392,0,1,0,95,24477,26988,0,1,0,133,27047,27936,0,1,0,404,28219,28413,0,1,0,446,28414,28469,0,1,0,40,28470,28566,0,1,0,510,29085,29212,0,1,0,125,29338,35137,0,1,0,472,35614,36266,0,1,0,98,36377,40834,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={82423,1,0,108,1,82423,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={77988,1,0,108,1,49805,0,1,0,104,49806,77988,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148908,1,0,108,1,148908,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149127,1,0,108,1,149127,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40190,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40190,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69967,1,0,108,1,43317,0,1,0,48,43378,55710,0,1,0,64,55787,61701,0,1,0,96,61810,69967,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82656,1,0,108,1,55475,0,1,0,101,55583,55740,0,1,0,37,55784,56261,0,1,0,37,56305,56439,0,1,0,40,56486,56734,0,1,0,112,56853,58132,0,1,0,44,58183,62076,0,1,0,48,62131,62421,0,1,0,71,62499,67768,0,1,0,113,67888,68856,0,1,0,106,68969,70686,0,1,0,93,70786,71347,0,1,0,30,71384,74939,0,1,0,155,75101,75442,0,1,0,62,75511,76799,0,1,0,57,76863,80310,0,1,0,40,80360,82656,0,1,0,1,1,0,10},Phone={90177,1,0,108,1,84149,0,1,0,64,84226,90177,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,40227,0,1,0,5308,45237,46041,0,1,0,5480,51197,52001,0,1,0,171,52146,142119,0,1,0,38,142158,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",6185},{"ParkData",3136},{"Parkside",5314},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2007},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",1518},{"HillsView",3040},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",223},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",11116},{"Rooms",119},{"BIGsrv",141055}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R153"versionTag.Parent=hud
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
guard("gold105",function() 
local Go=module("Gold")local V=Vector3.new local X=R.origin local S=H.atelier.gold local K=G.gold assert(S and K,"module missing")local pr=H.profile[me]local cash0=pr.cash local tick0=S.tick S.tick=function()end task.wait(.3)
local last,ly,worst,off,jump=nil,nil,0,0,0 for s=0,Go.LENGTH,6 do local cf,yaw=Go.at(R,s)local p=cf.Position if last then jump=math.max(jump,math.abs((p-last).Magnitude-6))local d=(yaw-ly+math.pi)%(2*math.pi)-math.pi worst=math.max(worst,math.abs(d))end last,ly=p,yaw local e,d=R.near(p.X,p.Z)off=math.max(off,e and d-e.curb or 99)if R.space and s%12==0 then local push=R.space.push(p.X,p.Z,p.Y,yaw,8)assert(push<.6,string.format("something stands in the way at %.0f %.0f, %.1f",p.X-X,p.Z,push))end end
report("GOLD105 way",string.format("%.0f studs, %.0f s, step off by %.2f, turn %.2f, beyond the kerb %.1f",Go.LENGTH,Go.LENGTH/Go.SPEED,jump,worst,off))assert(jump<1.2 and worst<.35 and off<0.5,"a bad way")
assert(math.abs(Go.next(600)-900)<.01 and math.abs(Go.next(599)-1)<.01 and math.abs(Go.next(1400)-100)<.01)local q=Go.read("t0=12.5;s0=3;v=44;hp=.5;st=ride;bars=0;n=2")assert(q.t0==12.5 and q.st=="ride"and Go.read(nil)==nil)
local t_=5000 local function go(sec)for _=1,math.ceil(sec*4)do t_+=.25 tick0(t_)end end S.g=nil S.due=nil
local clockWas=S.clock player:SetAttribute("Wanted",0)player:SetAttribute("Swat",nil)if H.atelier.swat.on[me]then H.atelier.swat.stop(me,"self")end pr.cash=0
local g=S.start(t_)assert(S.hull and g.hp==9000 and workspace:GetAttribute("NYDGold"))local n=0 local ch=player.Character onFoot(V(X+1830,3,3990))player:SetAttribute("Wanted",0)while S.g and n<4000 do n+=1 t_+=.25 local p=Go.at(R,Go.dist(S.g,t_)).Position ch.HumanoidRootPart.Anchored=true ch:PivotTo(CFrame.new(p+V(20,3,0)))tick0(t_)end report("GOLD105 home after",string.format("%.0f s",n/4),"paid",pr.cash)assert(n/4>250 and n/4<330 and pr.cash==Go.GUARD,"no pay for the guard")
pr.cash=0 g=S.start(t_)go(5)local now0=workspace.GetServerTimeNow assert(S.hit(me,100)==true and player:GetAttribute("Wanted")>=3 and S.g.v>Go.SPEED,"nobody notices")H.atelier.swat.on[me]={since=0,payAt=1e9,lent={}}assert(S.hit(me,100)==false,"an officer robs")H.atelier.swat.on[me]=nil S.g.t0=t_ assert(S.blast(me,S.hull.Position+V(5,0,0),900)==true and S.blast(me,V(0,0,0),900)==nil)local shots=0 while S.g.st=="ride"do shots+=1 S.hit(me,300)end S.g.t0=t_ S.g.till=t_+Go.OPEN report("GOLD105 opened, bars",S.g.bars,"hits",shots)assert(S.g.bars==2 and S.g.v==0)
local cf=S.cf(t_)ch:PivotTo(cf*CFrame.new(30,3,0))tick0(t_)assert(pr.cash==0,"paid from afar")ch:PivotTo(cf*CFrame.new(0,3,15))t_+=.25 tick0(t_)assert(pr.cash==Go.BAR and S.g.bars==1 and player:GetAttribute("Wanted")==4)t_+=.25 tick0(t_)assert(pr.cash==Go.BAR,"two bars for one")go(Go.OPEN+12)assert(S.g==nil and workspace:GetAttribute("NYDGold")==nil,"it stays for ever")ch.HumanoidRootPart.Anchored=false
player:SetAttribute("Wanted",0)chase.clear()local t0=workspace:GetServerTimeNow()S.start(t0-60)index=1 spawn()local cf2=Go.at(R,60*Go.SPEED)place({x=cf2.X,y=0,z=cf2.Z+30,yaw=0})player:SetAttribute("OnFoot",false)flow.enabled=false v.speed=0 for i=1,40 do frames(2,1/30)camera.CFrame=CFrame.lookAt(V(v.x,12,v.z+30),V(v.x,2,v.z))task.wait(.03)if K.bodies[2]and K.bodies[1]and K.bodies[3]then break end end local k=0 for _ in pairs(K.bodies)do k+=1 end report("GOLD105 bodies",k,K.bodies[2]and K.bodies[2].m.Name)assert(k==3,"no truck on the screen")
local a1,a2,a3=K.goal(V(v.x,0,v.z))report("GOLD105 line",a1,a2,a3)assert(a1)local pins={}K.pins(pins)assert(#pins==1)
S.g.v=0 S.g.s0=60*Go.SPEED S.g.t0=t0 S.show()frames(3)flow.protect=0 local b=K.boxes[3]place({x=b.x,y=0,z=b.z+46,yaw=0})frames(2)local least,top_=1e9,0 for i=1,50 do v.speed=math.max(v.speed,i<12 and 80 or 0)frames(1,1/30)task.wait(1/60)least=math.min(least,math.abs(v.z-b.z))end report("GOLD105 stops at",string.format("%.1f",least),"speed",math.floor(v.speed))assert(least>10 and v.z>b.z,"it goes through the convoy")
S.finish(t0,"empty")frames(4)assert(not next(K.bodies)and flow.convoy==nil,"it stays on the screen")S.tick=tick0 pr.cash=cash0 player:SetAttribute("Wanted",0)report("GOLD105 PASS")
end)
guard("hills107",function() 
G.automatic=false G.quality=3 flow.quality=3 
local V=Vector3.new local X=R.origin local H_=module("Hills")local S,K=H.atelier.hills,G.hills assert(S and K,"module missing")local pr=H.profile[me]local cash0,life0=pr.cash,pr.life.hills pr.life.hills=nil
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local tick0=S.tick S.tick=function()end
local t0=os.clock()while not workspace:GetAttribute("NYDHills")and os.clock()-t0<120 do task.wait(.2)end report("HILLS107 land poured",workspace:GetAttribute("NYDHills"),"waited",string.format("%.1f",os.clock()-t0))assert(workspace:GetAttribute("NYDHills"))
local rp=RaycastParams.new()rp.FilterDescendantsInstances={workspace.Terrain,workspace:FindFirstChild("HillsLawn")}rp.FilterType=Enum.RaycastFilterType.Include rp.IgnoreWater=true local rnd=Random.new(5)local n,sum,big,over,miss=0,0,0,0,0 local hs
for i=1,3000 do local x,z=rnd:NextNumber(-1900,1900),rnd:NextNumber(-4300,-2240)local h=H_.height(x,z)if h>-3 then local q=workspace:Raycast(V(X+x,h+60,z),V(0,-140,0),rp)if q then local d=q.Position.Y-h hs=hs or{}local b_=math.floor((h/4-math.floor(h/4))*8)hs[b_]=hs[b_]or{0,0,0}hs[b_][1]+=1 hs[b_][2]+=d hs[b_][3]+=math.abs(q.Normal.Y)>.97 and 1 or 0 n+=1 sum+=math.abs(d)big=math.max(big,math.abs(d))if math.abs(d)>1 then over+=1 end else miss+=1 end end if i%300==0 then task.wait()end end
do local t={}for k=0,7 do local q=hs[k]t[#t+1]=q and string.format("%d:%.2f",k,q[2]/q[1])or "-"end report("HILLS107 signed by height in the voxel",table.concat(t," "))end
report("HILLS107 terrain against formula: mean",string.format("%.2f",sum/n),"worst",string.format("%.2f",big),"over 1:",over,"of",n,"no ground",miss)assert(sum/n<.45 and over<n*.06 and miss==0)
local up,where=-9,nil for i,p in ipairs(H_.path)do for _,o in ipairs({-12,-6,0,6,12})do local x,z=p.x-p.fz*o,p.z+p.fx*o local q=workspace:Raycast(V(X+x,p.y+40,z),V(0,-80,0),rp)if q and q.Position.Y-p.y>up then up=q.Position.Y-p.y where=i end end end report("HILLS107 soil over the asphalt at most",string.format("%.2f",up),"at",where)assert(up<-.05,"the soil comes through the road")
local net=module("Chase").graph(R)local way=net.way(X-400,1500,X-187,-3300)local len,top_=0,0 for i=2,#way do len+=math.sqrt((way[i][1]-way[i-1][1])^2+(way[i][2]-way[i-1][2])^2)if way[i][2]<-2400 then top_+=1 end end report("HILLS107 way from the city to the look-out",#way,"points",math.floor(len),"studs, on the hills",top_)assert(top_>20 and len>7000 and len<12500)
index=1 spawn()player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)player:SetAttribute("InApartment",false)flow.enabled=false player:SetAttribute("Wanted",0)local P=H_.path local W=down
place({x=X-640+6,y=0,z=-1000,yaw=0})v.speed=0 v.travel=0 for i=1,1000 do W[Enum.KeyCode.W]=true if v.speed>70 then v.speed=70 end v.yaw=0 v.travel=0 frames(1,1/60)flow.protect=flow.time+9 if v.z<-1700 then break end end report("HILLS107 out of the city to the north",string.format("%.0f %.1f %.0f",v.x-X,v.y,v.z),"serial",v.serial)assert(v.z<-1690 and math.abs(v.y)<.8,"the way north is shut")
local function ride(from,to,step,cap,name)
local p=P[from]local side=step>0 and 1 or -1 local function lane(k)local q=P[math.clamp(k,1,#P)]return q.x-q.fz*6*side,q.z+q.fx*6*side,q end local x,z=lane(from)place({x=X+x,y=p.y,z=z,yaw=math.atan2(p.fx*side,-p.fz*side)})v.y=p.y v.speed=0 v.travel=v.yaw frames(4)local k,s0,far,off,low,under,slow=from,v.serial,0,0,999,0,999 local tt=0
for i=1,60*200 do flow.protect=flow.time+9
while(k-to)*side<0 do local ax,az,q=lane(k+side)if(v.x-X-ax)*q.fx*side+(v.z-az)*q.fz*side>0 then k+=side else break end end if k==to then break end
local ax,az=lane(k+side*(3+math.floor(math.abs(v.speed)/40)))local cap=cap for j=0,16 do local q0,q1,q2=P[math.clamp(k+side*(j-3),1,#P)],P[math.clamp(k+side*j,1,#P)],P[math.clamp(k+side*(j+3),1,#P)]local tr=math.abs((math.atan2(q2.x-q1.x,-(q2.z-q1.z))-math.atan2(q1.x-q0.x,-(q1.z-q0.z))+math.pi)%(2*math.pi)-math.pi)/33 cap=math.min(cap,math.sqrt(78/math.max(tr,.004)+2*42*j*11))end local want=math.atan2(ax-(v.x-X),-(az-v.z))local d=(want-v.yaw+math.pi)%(2*math.pi)-math.pi W[Enum.KeyCode.W]=math.abs(v.speed)<cap or nil W[Enum.KeyCode.S]=math.abs(v.speed)>cap+16 or nil W[Enum.KeyCode.A]=d<-.03 or nil W[Enum.KeyCode.D]=d>.03 or nil
frames(1,1/60)tt+=1/60 local dd,y=H_.road(v.x-X,v.z)off=math.max(off,dd or 99)far=math.max(far,math.abs(v.y-(y or 0)))if i>240 then slow=math.min(slow,math.abs(v.speed))end local cam=camera.CFrame.Position local g=H_.ground(cam.X-X,cam.Z)if g and cam.Y<g+.3 then under+=1 end if i%40==0 then task.wait()end if S.race[me]and i%6==0 then H.carAt[me]=V(v.x,v.y,v.z)tick0(5000+tt)end end
for _,c_ in ipairs({"W","A","S","D"})do W[Enum.KeyCode[c_]]=nil end report("HILLS107 "..name,"at",k,"of",to,string.format("%.1f s, slowest %.0f, off the lane edge %.1f, above the road %.2f, blows %d, camera under ground %d",tt,slow,off,far,v.serial-s0,under))return tt,k==to,v.serial-s0,far,under
end
local _,ok,blows,far,under=ride(2,300,1,88,"up the east side")assert(ok and blows==0 and far<1.6 and under==0)
S.race[me]={i=0}H.carAt[me]=nil local done local fin0=S.finish S.finish=function(p,t)done=t return fin0(p,t)end local ck=pr.cash _,ok,blows,far,under=ride(328,638,1,104,"downhill")report("HILLS107 downhill time",done,"paid",pr.cash-ck,"best",pr.life.hills and pr.life.hills.run)S.finish=fin0 assert(ok and done and pr.cash>ck and far<2.2 and under==0)live_(.3)assert(K.last and math.abs(K.last-done)<.05)
local q=P[230]place({x=X+q.x,y=q.y,z=q.z,yaw=math.atan2(q.fx,-q.fz)+1.2})v.y=q.y v.speed=70 v.travel=v.yaw for i=1,240 do frames(1,1/60)end local dd=H_.road(v.x-X,v.z)report("HILLS107 against the edge at 70",string.format("from the edge %.1f, y %.1f, ground %.1f",dd or 99,v.y,(H_.ground(v.x-X,v.z))or -99))assert(math.abs(v.y-((H_.ground(v.x-X,v.z))or -99))<2)
place({x=X-1700,y=0,z=-1900,yaw=-math.pi/2})for i=1,240 do v.speed=60 v.yaw=-math.pi/2 v.travel=v.yaw frames(1,1/60)end report("HILLS107 at the shore",string.format("%.0f %.1f",v.x-X,v.y))assert(v.y>-6)
v.speed=0 player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)local ch=player.Character local root=ch.HumanoidRootPart root.Anchored=false
local live0=live_ local function live_(t)camera.CFrame=CFrame.new(root.Position+Vector3.new(0,5,11))live0(t)end 
ch:PivotTo(CFrame.new(X-187,236,-3275))for i=1,60 do live_(.1)local t=K.things[2]if K.roads and t.m and i>20 then break end end report("HILLS107 terrace: roads",K.roads,"terrace",K.things[2].m~=nil,"sign",K.things[1].m~=nil,"stands",string.format("%.1f",root.Position.Y))assert(K.roads==29 and K.things[2].m and K.things[1].m and root.Position.Y>233 and root.Position.Y<237)
for i=1,80 do live_(.1)end local cells,trees=0,0 for _,e in pairs(K.cells)do if e.f then cells+=1 trees+=#e.f:GetChildren()end end report("HILLS107 green cells",cells,"trees",trees,"blocks",next(K.blocks),"parts",#K.top:GetDescendants())report("HILLS107 level",G.quality,G.automatic,"laying",K.laying)assert(cells>6 and trees>40)
report("HILLS119 full trees near the road",K.closeN,"of",K.wood and#K.wood)
local p=P[300]ch:PivotTo(CFrame.new(X+p.x,p.y+4,p.z))live_(1.2)report("HILLS107 on the road he stands",string.format("%.2f above it",root.Position.Y-p.y))assert(root.Position.Y-p.y>2 and root.Position.Y-p.y<4.5)
ch:PivotTo(CFrame.new(X-300,4,-1779))live_(1)for i=1,60 do live_(.1)end local bl=0 for _,e in pairs(K.blocks)do if e.f then bl+=1 end end report("HILLS107 suburb",bl,"blocks, stands",string.format("%.2f",root.Position.Y))do local w={}for i,e in pairs(K.blocks)do w[#w+1]=i..":"..tostring(e.f~=nil)end report("HILLS107 blocks",table.concat(w," "),"level",G.quality,"laying",K.laying,"at",math.floor(root.Position.X-X),math.floor(root.Position.Z))end assert(bl>1 and root.Position.Y>2 and root.Position.Y<5)
do local e=K.houses[3]local at=(e.cf*CFrame.new(3,4,34)).Position ch:PivotTo(CFrame.new(at.X,4,at.Z))for i=1,200 do camera.CFrame=CFrame.new(at.X,9,at.Z)live_(.1)camera.CFrame=CFrame.new(at.X,9,at.Z)K.homes(at.X-X,at.Z)local n=0 for _,q in ipairs(K.houses)do if q.m then n+=1 end end if n>=4 and i>40 then break end end local n,far_,parts=0,0,0 for _,q in ipairs(K.houses)do if q.m then n+=1 parts+=#q.m:GetDescendants()end if q.far and q.far.Parent then far_+=1 end end if n==0 then local sh=REAL:GetService("ReplicatedStorage").NYDAssets local l={}for _,q in ipairs(sh:GetChildren())do if q.Name:find("house_")or q.Name:find("hill_")then l[#l+1]=q.Name end end local cam=camera.CFrame.Position report("HILLS107 why",table.concat(l," "),"kinds",K.kinds~=nil,"camera",string.format("%.0f %.0f",cam.X-X,cam.Z),"he",string.format("%.0f %.0f",ch.HumanoidRootPart.Position.X-X,ch.HumanoidRootPart.Position.Z),"house",e.h.x,e.h.z,"q",G.quality)end report("HILLS107 houses near",n,"parts",parts,"far",far_,"of",#K.houses)assert(n>=4 and far_>40 and n+far_==#K.houses)
local bad=0 for _,q in ipairs(K.houses)do if q.m then local rp2=RaycastParams.new()rp2.FilterDescendantsInstances={q.m}rp2.FilterType=Enum.RaycastFilterType.Include local o=q.leaf.CFrame.Position local f=(q.cf*CFrame.new(0,0,1)).Position-q.cf.Position local h=workspace:Raycast(o+f*9,-f*14,rp2)if not h or h.Instance.Name~="Leaf"then bad+=1 report("HILLS107 door of",q.h.kind,h and h.Instance.Name)end local g=workspace:Raycast(q.cf*Vector3.new(-14,20,0),V(0,-30,0),rp2)if not g then bad+=1 end end end assert(bad==0,"doors")
place({x=e.h.x+X,y=0,z=-1800,yaw=e.h.yaw})v.speed=0 local fz=(e.cf*CFrame.new(0,0,1)).Position-e.cf.Position local yaw=math.atan2(-fz.X,fz.Z)place({x=X+e.h.x,y=0,z=-1800+0*fz.Z,yaw=yaw})player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)for i=1,240 do v.speed=50 v.yaw=yaw v.travel=yaw v.failed=false frames(1,1/60)end do local o_=R.space.inside(V(X+e.h.x,3,e.h.z))local f_=(e.cf*CFrame.new(-14,0,20.4)).Position report("HILLS107 house as a wall",o_~=nil,"push",string.format("%.2f",(R.space.push(f_.X,f_.Z,0,0,1))))assert(o_)end report("HILLS107 a car against the house stops",string.format("%.0f from its middle",math.abs(v.z-e.h.z)))assert(math.abs(v.z-e.h.z)>17)v.speed=0 player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)end
ch:PivotTo(CFrame.new(X-187,236,-3266))live_(.6)K.gaze(K.scopes[2])live_(1)local held=camera.CameraType==Enum.CameraType.Scriptable and K.gazing~=nil ch:PivotTo(CFrame.new(X-180,236,-3275))live_(.5)report("HILLS107 telescope",held,"let go",K.gazing==nil,camera.CameraType.Name)assert(held and K.gazing==nil and camera.CameraType==Enum.CameraType.Custom)
local hum=ch:FindFirstChildOfClass("Humanoid")hum.Health=40 local c1=pr.cash report("HILLS107 taco",S.eat(me),hum.Health,pr.cash-c1)assert(hum.Health>90 and pr.cash<c1)hum.Health=100
pr.cash=cash0 pr.life.hills=life0 S.tick=tick0 S.race[me]=nil flow.enabled=true report("HILLS107 PASS")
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
-- 1798707935
