local PART={start=true,queens156=true,red149=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("6#|pdu!];>9ju R0ge5Z&+Q^.UPU+EOo$ka@G'PJ|BJ{fuP+5bE7Rk4<QhV!2NjG@9D<QbQt!VZj0C213Hchj~v>YM.(QdE25!_B=)ycMa=]7C<bM[M^U 45Pl|yPWO{M;;BqeMf^A9iYs4N?W,lp(T	9>V_K'n@-IVu:B*#P f-JEmys]H-w[P!~*,qoA.,pylpA+AD[n zG.]mFUB9LB:~JMVHB,k!2sP|a]ek_GyHzDxhyjxXKuGkG$W)&Ckf`,aZyFb8H%P=#|&&VNI8-isccVM[3lMW&ojjG.9D)B/)mGH`Eg*#4S@Q/3IOW+0 Nj1{'}1%_cNAD$PeSa*0Sd]Izgqb5x6U@?Q:	RpzIgA]kq?GwZF@9T:iqE2tNf$x-1VFhd++)b6VTM-v5ZF!Y4@=Ki&7FI*,xKcfM|]7.'vy;_(1Vo=(l2B/>cS9kqN|3[Ag2>j?o!ic4p0=PUvC3g^OeHl5nYb/W1;CR9	jQ(cmV?Ske5?MhsAL0hgiQaz55r@v)W`d/7T`:O'Bfl4nKtSyl#$	[5{)k	b cq?vTx<5W Fx3<PcPR 3~	1M9WL$*^c*01X6YNa}{o&2[|l QQ7Zd&*)E_B4@c/t<TZ|xfs8]RPpai$g$vu6aa*4K7cJ})p)D@ey.!7z2>dloL4VNyT5: N+(Q0Cu#c(>)|=G2kn%7mV);YMg/VVZ)WW`dgE}VgBr*Hq8t];,*,`M-HFqT`DI7!Nur*7*)QyZ+Q<b0VC634!Y_$]9[,8ao7LJ0G[2pMqFG$GxzU&!	EzS[&^sS~w	@Og|a@{.?fr;}orauo$&o!-2#`kq}-0<Fy3t[|O$-A%)ajA}`Is1c$JZSK[C@G@ua~p%O&{aq9&)~s:A^b]sKb/H{q7+ux0AQ1vr!xh]:9|-x$h@Z]3OPrL	x,eOTAtD_)azt'5+y|S,iryU|<0jz%A``K7/<}0n'At{fF+,P7zDFwr[[C15a5- kNQ3E<Be}SPa{8[P)FMHeBcBJd;WFD*d1kx+2N#5,#,sc:0?WJ}1	x~'+?mIJ:-F')?bH<{Q^)44b'3LTJX^8fR3&r'R:]1?J@[Nue2gg&SN69oLBdejLbQnhQ5&JMz}p>Q3*!cWD.+q=' b4*9-HSuZ{Pdch7(XBX-3SDi'J!Z%{]'97o'o#[$KRMxY_su|nETO>o1ZV.o]_U+M/X	*}#&V$(-61'l3i7g~$0Dsd&e.'K)lJ5ksCzQ8-F*$.gO@8@)qJyyBTUMs7dLM1k..rIdNwX'L`)p)Z%qf>b9c{l(;5*#	hVGj/R}LQ31.f!LItx0n h#7kv$;	H.X7&`8ZagZ_3o0i;?wIj/9FZ`DJ$?B4/f=X)NTQ3(ClqP%>XnR,Rf/@asYwrL94a;NV4:*m0WqJ2e%K#n<|1	6KlA- F<00lJLUeI D D~PV?.G9:a.1PBI pz?,b{s`(ucF g0a.lL=0e77ZX[7j'+X6'PhlKg)!)afe+=do)n402,o%{/F!8$107zpq5V+RMW]TVpT/]*`%xHroA+OAGbeuB^;[e$GiK76IR<}G_Yw]nlH<^ 7dIuJ?;cLjp(^slaRB]6<NM6KcUDOI#l:6PaC7CG1W#uNk6rRpIBqmO{oGJ?Fs:.xx$LI,xq4X])~O|;K}z3P*4*xeK@i{Wbpr0y)dzmHHv*uW`>&s%,4u/Rt(!5;93'lbERX:jMIRZ/bz0(WPOc]E.!:SqXc@:^4!32BXV-Ak[h4]2}qCk;nq/E}!n*6oIea>$UkHW&geiO_T&_z{g$A'C91M6I7]hD%Ef;^4A>G]Sb Gl%FnHWA2>3D-sb *>z]DSd9nu^TnKUUCb-+m{33f{(N-@9a9cAy5UP h`n/2!}4cpf-+,2IgW@Uxt#?2'-C0h[J'M^fD!4-)APJT-6|'$z+_1,WQ=3_S?.3y@cN2<:Q89$lA/$O$9#E(|E9{z&zTR4u~Ja<1_><11k^1)1F]I=a#iS4ri8@7nz&Sc<`2ZCG.m1)n$;H:@f$j:!5V-yhRi*;84%[&P_I{Z6B0uoB%!.<AL:S{Na>3Sk_p5NMAXz;`A!U {K:<[&Ivd%5}!8T;rx_;:Qe[i:<X`]rJXDFs+xFqEA*lTBduQ)}Te:O)wb1vx4Z9-l!eCAi	.+8W:oSff14<f>?U|=F#=` f EpENd[Hx&NqgeR3XF++pso<mV==Gq)w_ oy/U'Q`-xK)HJ_i~<#X2TZ`&r.a'C0A#Lk<P]da7[m 3z`<@Ja>ON-rH,xOi%!-[cq^sjw(K?=#*HKlYQeL%9c6m9qEy&qYh0!%~#P~SB5KL	{2<;oIJ5w6+?v3`GrVOY5*$n856gBo_3lE|a:^<XSFdU>ed;uZbi9$`'_'VPj- %n~;Gw710Gz*	1<GH~Atz%@G]:pt8,x_P3a^`?A^3zsEO.`ONY:_s)DT0LN%	S'Ix;UjU&	]<|Kk=@1sG7=]w5-VdOy_	jEzz nv	GeeTUJtbr3,xFBtuK.CvtsO^k3}*:{23S#[YEg4e-m~F(=W],+/{HFR>ng Ae?dA$@V..q6;95>^9;mnd7kw?MDRb*OzJ!tVr&I:)uiZSCt VB!i~mNZJPG`-vr?=+IZo1(@<*Y7+[r9>r+1%E0Ht>&RJ^U)NJC]{qDEMd>A<5.@,hHCIES~mkHcPRH(B^<twqb	sWo!>%D2?y(@Uy/)yqs|Gj.`(Gg!C=IWPpP1k -'i!I`8%i}^xk};Wj=sQTWd/>9HnPYH^N.z{=GkG5y+%>}e73P)5Hy;~mO&y?Sg ELcIc%;PWR`(05N*	'iG%pag.C*BSm~.sfuJd5?6ZRx@$enM?}	6AO|~<Mj@22*;#ghm;bMMG-(j,?n &Mg5u	$V2r8e88UKRX7]2E7}Y<@RX3^E%anXHs4yS!`c1HXTo/]S<F?.+B	0#1uYV+]A`KxCWC'K(W-y34?bq6>E+#K#%M@d.{k4?.ku{ Z,YKcPX7w%	V 3)Qyvhy33d?EDO6v>a<>nppo'MF6])X_4#mN9*F*.?BAQw|1CBR;b)/P,nC)X3K(QfW|_}DR:+1FB;.kFLn0TkiAyz1QdBu}d6	&dZn3U3140ChA2Irf:r;h>aSY50y+tmo1Aq-#]CDBO0F>'Et8~%L/sRp3@!FC7MbR57 	jZ893p12$(9A?O%)cwBlm5XjZwOSWXXa-rQwIZy3ZvL<?Ulxnc4WU@7[$30`3|PLH^61sr>Oj+k]^c|-]=IaSVdpo[q]7%B ~K7	YPtDN`}%KXw:[c}p8*s`q`=#MEh_T;&J'+8(=|5]/k=pf~K1td|<LI]f,>eP#RxtPVMG8lUGYl5%<?HPYq-Lyf1.d<M?B6}K^O/BfHvvA1ZM80_Cg89Lf*M@_*um5G_B1IjO1=h!_~k.!|^CRO>{9>:t8;2HNYv3<}`<{{nO<bf>s~u,J~~f{	s>_ht]ftC| 3v	ixs-li'oX@87vZt{1{W6&'f%ES1	'//BerEJXEKElR!}7_J!wC9Zx-enX&*>34Fa,qNP/A.,V/23oU0[N&h%@cGLOpA{@'rzzT5]-!$8p/s.}}f'J:z1S#/52S,d6j##4OLxz!8r&kUEQ8InFe%3MoD<i6@W%4sLxP:6=$ta9Fds*u@bB1y05],v:GmQDc$RSPC`!:+ER.7wNcnX_+[mo#[L?=i;H!KJ>Ci=>NgLMsn@L,[E{H>_O4_[}Yq6h]L_t&^ 7'%>w];&~g%QE1$7}s3$)0;@?~lBR?M0iD.k	1CAEH-WumN5z-|EBW_l:$jl/}|i/*T@	!%^gJH`$b![%bf*2/YR RXLLRp3RqzS)c|ql5CX{/Q0Wgu=pZET%RK}96feZ<:D5Rz[+e3w]5|b8ul(^Sn1J1TX 6qblQaP-Xi:`'Er[]S-G=O_>'_ juqz7-WiZV[eEUg<pSRlvG[RZa[;Yxj;r^aTM:qK4bq,%QEQ;S,[Hf_WUjAxUb$g0^Dd2Rn$HQ'pCsUP^2r3Q5ts*&y>!R)8znc@D%R+3j7{c:-Pkx(eJ7sKs1q?:PZUex|0->Y@6[6'/yD^-$ySZ5Q4(=,-Zjxzhdd&p>Hs,C%P/[!X	w,7-9V3_4NK=s1hBpaJ}p@m{q=1U2r<RHV%M_QB*j!H7gzNZH5So.{7Ky^*Ah'A j5%N2)0Sd8L2XJkwv7P}fF?g[t4Yo*K5@NMQ?KL^cjCb/uYGFGyd/logGPV k5:eK@`Y5~KHq@~`& TJ~9#fF!<F7c9#RaJdrsNe6?mFenTOVbBr;pSe4FP`2cPlgLr5|Wr_dX8%B~l#Y	9 ok~916<BM|mP?thuphV%ZHWRJ3N_KH+Or@ZEWZF Q~2mH~38=)'K''j^;RWd3{T/%]RTb	+Wf6X/><'?x>Z:#K%Q3{'m%4R?Cz=JeY5_4:Z#5|:K=0j`:wnEOc_Wz-1L+_IINO]7FcG&*y!uU.u4<j(&Z.u:;u%}4	! 5d6)q+fO(s4?j5f;w?/qGc[l2M`O2`#<.wU(#:_*yM+saKZZ_^5rZ5(R	zy,*-4+m: E}-gNO,2G(BO`>2TLo	A>l8I201)6#3Cj$4( 	M$81!rM,Sx1<gpKw8Qr<e9%;x%4^OVmuK8T5qwnNa^,(h:%rI$>yX$3XcY]4@-DM7/ 0%	(*/Vx#Ziz`Bp`jr_%Cf$nwG46Q>rN!baN(JjXw!2^?~ Yt6m*]`HSdM!O{s`M2w~*'VM:zh^]{YM]Q}df(e[5>(B0'D#Z)WS3y`2fJo1QB(PQ8x12w?b*#Yg[RLZMj>63MjYfYP`V@1b|^6_ 4ctSBO?(@Zn)[bSCCX5)(:N]2!yx 8;Rc-+1hrmHoj8gf7c<?[#brsgIgHTOSZ4V0*ML70U`wAbSZ,}D<38P-,Gk%'9jJ#DekA59i@YR5	2a(1^^8LJ[Vi+FD_a#@R-2{ wAPk|0#P$<Xb]GXvWD?aaC/>~:*.;^$E?AM6szNMUy%LKNi_[u>]$!31's`Lt<fz`5c;5Q8s;mAMh=wF8U1@glX|p3CtpY[ 9)Rc{(8Kr!Uh9D<Vb<)ejWC$eSqIpPYk/&q+N3/jfN>{Q[:%S8oj> CfL<;jUdTEk'QQuP@m`V`?yjyv[n	Ne[NWjvJ6z5?h3me!7re^$A1`o8'ETExQPXyRLYcX1!7uw%B dnPb,bnH3%@0P)aJdE9f	gS;tb(VLecHp?Izwp7QOZXOES]GSQRD%I)W^(w<40A}Y?U8})t	A<-,u~;XQHX)#5	zUQ5<'sa=XK.v+S 4=:px}JW2VsBNrmS^b0Q3{sIkx8T:sbL4@H~El'N*~:R)6Dx(kawP$W#r$hP$8b>z	9Q={X#Srux@,2X6Sw_pID4yh+&$YL>-fD%RI>;d+'6(pVr1(oC&a7&p4Q/m[+KKSj`2JHTYjd6BIA}ke#&mic<y.EsB-)gcgn1c&,|1iL=Tuf>>7}AQBP=C8s{cN#WM]<G(';9QqeF<PKOSVV|{WR37-c	G Lb9X^AkB0e|a58@E;_/YU97M`TUxSAXEj  @PW{:}^WI	<h*wtC)(7%.#R	`H~8AD}nW~qBA:b!l6fsm~x~k% ^y)SWYAx`p;Aa4u4S]*VoW-;F/'2wK%lA56 ~RaW[2b:lK(KQ;7J/ekbF(<JmmSJbnBFDMWx`RBmqe	rE~v#->gR$k.JMrz&6B?e$MZ)7a9 f)t.}J_}d@wLtm%Gr[)@ ]v^B'OM~_]HVx,/)'dk|'t;Pr7#`I}ql`3tO>*&z%O!pg=azFcpKn9JlC,#Mx5W~E?&7SDjP]^T]rzGwcNYcO0V~0sl/<FH[EG?,fS>3ve<s^N}(YPNQs]e)A?OGRVXW^Qu)),<H0IOZ	ifI!3}=T}`,+u#S3fno)7&e;>V(P%H>cVl	u/i:fUlb~p|7K0*EH2D:0w&	;Vk5G8HaEFJf86XOcP+9ypb1'	8&(06L^Aib]O0pwMt:6Xuz8vb]~I1tnbER.->~oKRU)^qk`@I}cJ.~R#RtGZGcI_-*O,|l,Xe#7xQ=m;5MH?2UFL,,4KGr8y=dp)H&~-#oS3-yA`f~9~M9bZMF4`pa[<:l!|D3<Y`puLyhIP}ZL-%_3m pp{&tBxx*f[oI<KFJBnsX}+0 soc2m9{jTb}Hh{'R0H%{Ok}f	EAJj4ee!*QS4$u'TF&B4qV*[e/Rhr2Oct_tEvcd)L o<WmrC6M<,W	R0Rh0+14w#3YAjWDJ_7v@CL&=l;9UG?%e,nyrY)UC+<mSYUc{WT/.	G;=>]NK/moPJtr	l6DC@Kk Md{:9jON[UjbB25@TjVGM};Q	i3P|RY6r*EKI9>zLA9v0k[UA]Gr&DMC(g+0U	^/I1Kxld}g&J/jK}o1Xh9fb~K<EZc{w^dhK=w)bH1tMIn]db3GZ0~9V`';.tsBa&5K'-)8'53]+Xx9BM ,z1	s~<mFP_{ }DNg7KIMrer[mu;m24,]3JF}mllo(GI%:'@[`?h)%oMv'g$T$W*4:j<f{r`sXH_>9a	uRdt/:O2VX_T9(^NUGnW+A/Sc~9bDcIB.;8NbW'{A55Dpda>wr2'@5%*,Iu	:G*]E.&06,aY/ce5Y:`;FH)g^*6(c$.,Zw]dMKFvu#Xe.!#V,nM)_`^5A<x]*Ib821OJ1SE Q7Sm`Q]&1 u47I32Pl=J(ho.(k($js:iLOjS866g>>cf? ^?:JN@#4)cEQ6^xc2=z)QXe]Q#)Fx=]4(zn^I7*Odr~Q=m:^	X}BDq0>5T8B]dW5CAfc+`5.;9<,eEXX+y4|50dg,K&s5L2Ir$-E=&#ZGWDJRo=BNtE	0<CaL2W'-S0Lv~VR+Lixw	WwT?t(F`s<Q']$yZoLHTnd/SmP	02UR;Ic:t9gVFqlI^du&f8oPu/._!s'.$g_TBHI*qqPcN4Nj {@6lZ;U$^]=,(BhA>`=DPo{3P'>(`MdR]w8T{<	Bg]3'(Rzv}CsX)#?7R|S(`Yhg	UG|Kfg*HT>I)%8LdW',%HBsAD!AjX1!qjEV B=aCC#E	y!I)AXKkl}b~h0ZEBi'E/*F17b+T4i)Z1Vk&M)-]*K5R3L0M0oeq=[t;L;T`XD,^'#{T:#&D.}]cd-LiC`=&uFz`	tO.q|vHM56o(,<C=w6G?u)vx#IEVI@AY><h72/8iK{&18VfM`20_$YGF!bPx @yf_P}'^`7_X4~-og^F9=o2N#:!.u[, jVX4}=##}|;	s9rLQIewg!M7jKd{y1- ?yKi qdeCT8Pr|GV_i/8!;02^>$!WCW<0)h&=	'{yX,*@3_  ?!)3TY,lPwLkQqCwxZw6;&_$7{;G@izMr7Lr~7!o221.18v	'QCbSGpsc~5L0	wZ,<|JdR~d[8xC+,QDC~@2/9K)>x%=&-k'o4XVb o1cQf1VBh/^gaMHNeA+RC.0#MDXgT^{uL9Q0VM`AmMF9QOrs$V+u}4,XR-dN=T/cvYpw81Dg;peycw[H?Z%bkTtz*5MRW=b5TKy=U4P aFvJ(L#(3K:DD)MK{3OSb`)}.+ O=@c#_!}9;_nV7{D+iq>8CiJ),qKccdtabIK/LNdUFjX(Ab5ZBS](7= Mg??WhpFU<f	D0iYSZ57xp71v%(&Yc6agZpV76 Ak[)5dCQqe)3ZQ+!sOjPF	cHV6#jkK9Jc;_4<2capJ,RGpD	4(G+<o:q(gz+doQU/L~-kHM<)!DKos-bM	(,6t7y-OKkQTTehqI=OI{Ud}7BL,c!9GO}[%}DDbNu+Ib ;HM^0NaGfVU%)8tm?W-;?zKOOXSh5BiT5z*&`{P3w*k$9c}po?uB)h^ {ea_Au$5#X;XZ%Ld82}8GM}$0i/!`H;}x%RX};&|'T/4,R*UeRH.la?G{JTQxvFi'-j18mx>8+44bw]9?)E1C`mG6{y)'MrPL!_K;?o%#G6:08oV$Rer<f>=7}^IW/?z/-9<8yC`zTiam0trQt+1O<Q==x&(&*:$'|%[<<A!)P;a^+Ll?x`G h<!Q@^Of+>8ZaUiL9_A:!=WJ-*-bZ+{BuZ$*YR^X}+!BSkuaLn*0Nxm{-29QpB<m0_'&g`*@MXkxQO[<zls?*K.{97bg5@^%<)[0rAFUB*((3{Xe}Rs!LN`|&`Y*q!5NfT]=b3i(wLqjhOm=DM>9,Je9Vb/KTml'IH'pYOoJ|R10Sd?lEA/hcW|l;29zvF	eK!f-`2Ey6~c~s?<#`}aDB*~Me1]dLL5%Y?r+-q 1JCGA`X.K 1j93eTL6p=c}WF|!-(ahW_.<JE}zUarK2$3SH}:2pngR=-Q$8=co `xQ|~R=`TZ	2L)$U+zK0,E6`uXfJ`E.(+#,.-bq0@'3e[Vh'1qHYw;]UVvkZ;D3H O95z!Tv~7M[T$r3a2 11w)	Syyk5KFX[/SCGKcVb.p<hE4#iu*FEVIGBLb J9?$>	mme0Z`~ &Dl):`8.	PE1JTVz}($n]or7]#xi|6<0^XIk+bm?N(rS'xpF?o??,DoKd$S2^t.r,AT8?CiBXz*):	L'n7a)K$L!Q*2%A0K}>n2|.TpK5}SvDRtFCJ-[LM `)_'RB0uar6Z(%U&7N& zQJuzTFm	>!^	n;'T:56#%._pP[5tb+	.^/	RI,'t@n @IKkF3QJ(s+B;Ld$Wr:+O/u%9*D1jr<tb?/N7m<h:M*(244H)kt[#/iak`%q7NHRxisVR?vAG@>p-;M/!CK3Xpd-S!7G/^9hA1GiyL6&wRn:wWP^nH'B$b@sbTa:.Aw's	v_KXb	-2D.ZT y<Syv@uW&`45=@E= On?L?b74O9$GTQ{sVZ$JU4,>!2%#Bs~sA=>HlaZbEa}lLBUqT1s/,[^<M#AC!i?*I30m%aRIKdUMBzQ>GOik{c&CEYDn7ShQ51Mq#uas,<mqq#$8+W#66:o?mSUFR~`]qV`ALej%-sQ]$|A$OWdY=R9' 5ZJU>H O+bS7QtdfI]ZS%0pINv{9I}zv4>KpHt.>.	bC'~IY	Gjk,B9xP(bAm)1X8i P>	,I5<s>E;zz;`OV*a~s^3|xF&r{(b51]i$O mJ'A@JQVDY=%#m/pQL6jWy!pC-ZKr ,!4F7YXR7#i'	e~dm=j=qIK{,[u$]C}ZG['Uk0Nz-)&(t_5}>+H9=;	hl6;5	JWjud}eth|<@# q LBN2`@F6p&4r5DO[SHLiI&1X*i$6A,	Q)N1| i!xVP/$/5;p:pTL'sQ+NTry@6]83xP(myCr9,	KJ=a7S-2Q%$w5,NM706IqJnN>5GLK)rT'54_o+o[RwDpN5c.S)7;:$/3KA)vsH`o5[<{[8?h18,q8a;QeGOw(H]J'OFwh5tEj1yg{>-@4#AZK;gN.[?^xYAPZ3(6@P4w dP /yVtb=HH03!ybEoc`PO,}4brO2|ImZNd v5@9?SRkY!-1&C;K@fJF3!,!#B>{I?>XE>EJo@Vr71	'_(Fsa?nDnHgh	YvXg<mfR+m]F`&Yz9Kc_3JHW{jZgH,5<?^K3WOXXY9BcBENFRX=;V<}a6fFG|*;<b/Y!H8km_4qh8uAIdcjnZ4M=aLtg*`2Q_t?&sTyr2E7$uZxP[30vU+}pO6SVU?$f'I	V;[9O<iR3<u)Q	.q~+KLVa>6oc#f7R-p2|['	3	rgYOBWZB`08$w5Qrc)<L_}f9+Yv#{ .c9NND78W]i/RO#V+$<yHAXnhoI#>_Q`j=wuNB85Z$@Z;', 0[].:|Jm*h]TXli4(HK8g}3qR6H^Y<nMKJvlpIO7#29[eFCuoXANB11]e_:;S_t46N$;,/UCK Zk}1}{t |M2q!R~5;V}*Te?de['Thx^&11c%Q|)rlKf|Je!E0yBD`]ltQ175B< #2$/V@TX`(3o@HyX{q	m_UG7-7-`uba{;?Btu/E( G[=cl=#,L40S@}ZLkqA?rX5b#Dxym$RI*/}|YQK#5hA/]HXws7!o0|;dhcXv`G=y)E[iD*_Q1#h7gx`.r)CMYnvrQzE7OEyHyl6I4U1R!e?r2;U[`8)Yw#qUH)[gPW_BMKo;NH-.AnLP9<<~}.*?89J9M8%TM#0=v-[#H?]nL9-r40i%l*v}7]MJ^'BtW	1cIj.w.x`),IR-gEwM_b_VW(_V<D-#$4%4+1o[H;*;VH6]q/3r~Nkbtu2ZRTX)uWXqj,L^j;:ej?U`mv$&!{X%VJvUV@&l>JtS7w^?H&W5TFk-d{i~9@6e $Z<ub;'1=dchuU0~H1)|OG-[H:LVuzq8UIzYE,.D,pB${m'b*AZ_SiI^n^A/l4X'CS$<^&fD{nLET61kqEM`gLfE2(TO]%Sx[3/@N<gcNXw)HU~_ib&BBT?l[6N,YY`5i<.YXLrZ&+>dNm[&+Pz}ud/NF:SK ](/|vM#lGd5m1erkUmfK?|3&@x``l@AxeXt}{{o >/6Iu82H{`w@CRAZ4Sg	u R]2^1)K:Ndc&Lk0CU85T^yTX9z<_/pd#8jDp(D$/Ute: 2cW^ACC&4rxZ-?T0>Qbpa5j1%Njl1<9_n-PjhM!Mr7pp]J+> b?$`?7^pVu[;*R$Z80#RT,BM{BAfOQ,KF@#YidSI;2T4eDd>b>F[p5H3>JXeR^>Te O^&VF	C&7[igd](g SIJs?:iI4T3;	jHZn*U G`A2&>zQ$$5cgmKDW7!ex`cP!4LC=I/Ng6/g$PX@L1XQj$F=NSNbC&AT$ d&GOzQM)e{Bk3h$0<`.#^oq;6f{ #_]=D[&nG7MJDsaDM ~[*H	 wJ2{aHZ].l#U_.Ai*RGJgd%J$=sq0d9Ug])*q;8A4wJE;d&n'H?,v'.$aC~-cH:%w;G] %hG o.!0^nkWjFSA5`/q.1#ugMoDI!fa)9z%4'ee]h'tC/w$lRYpCOdPW#$Jpuo6W(/i<mNp6,q@VOd-*M jhiSe]&5m?pwW-VTL{z',3PGU`lfi9Mo7x(`DBj!$CG^5_	]`_ev)sIY2O|kSXx.cnTZU3N:TF4 ``%kg-R1_-VY1,Jp<3w=zxG	4,$K/'gEAG2d)*#*-9p'U<Gz#d0	bb]ly1YGH#hsQwvGAe:F*rNH[]R1WyQ?;X>7Ak	V'pI<H_1G&tyGL4K*|~PCBtNvn z=]#?Y;3qPq77Z(4XCk~Rh_A<In134UEJ`3vyh%m>F 0+>@A4TY,GD/^F#5x0dw95'22h#pt)!Kd2A6fL>2 ,*%+vy~G>BN~c^,oa}ZgXj EHVgm(J%:FxO;'fS*wItn3[CDzZ^hfb>`W`d`C:q^c$Uck`%5_F,T~1Y|9~i2? @|l?1@z<aMP'4=#a92u+5#jto>qQhXu+9,p$l7JpNqH]UM9$724T,]Z11T_A	5UE(:QZS3d:<dxv/w{QuFD@;%hHGf^cCY(k#oxxF`U_|	G4MC 6Xk;=~&)ohUFC,fOW<6pOS8Nv`IY=Kt50GYa69,2A+]E;tE)U3eh!_?hR`lvsy2/+%s^C=|K+gp^83-d:=qbB`(YMKkTRBX15E^wpd&LQ}a%^8y6A^$.aZ7)bCDtxXm$S-=)*#4=!25=M=bc9	*%@(Y[A_$)4?-5Ezr.[I]9z7X#4@QS3GNy-f?ypHBD9buo'0<cy;]&2!u1#{xRCV6`5M=]0oEKC-m#IqR,~RO@_+uM}OWY=9L;/^?VD8S7:8M+R[!k#wSZ%A:_,ChHTIQ>.it1hY4>CVT_c/(+w[}%3-}@p:qFE7-I	e7X ?(%%jT64+uGVIk_0Po~o?x6*HTVXm4SEw)%/ketYRU.	s).={iQjGIDj=1K$Qc*).G'_6}tMx^s/c}Nz5YBwQctK	9,/Sh[/MD?mRP!@Z*_5z (k[Rt	p[vKP8M+ afD+#6'v^5@`XJ>cAx`$O;}DV +(=OO!i|*Qri871	,&0H&G`R?mCT2?Ox|R1UjG`,,@h-P+|*+qkT|4vLA___QEG6PaZLst5;2f 7xhxmUN:d<Su=M0mZ&]6Zs4&ajOvH*mqU;@y.q-@L8P{h(Wly**%9q3@3f6f;|d+(KOo<NM{Y/pNB+ONFC]g'5b4rG6[`Y/4Lu5(~8p`!RUh+E_ac_!=Q	m1utw+F.'UK9j7X,s6D3/9B5Q3g0cP4+K,#<%Lrx CD-G&#M*X}-3] EqfG.;,W-kDw'up,	#;#m [uT3y=UN+#Fw@XF'D*P$d{W3fur=>!WthJeBx5`;'(g=c~uL!C)^7PoH'dOL!b1w?)*I-CpZQ{#jFh_,f:&krdEK]x}Jh	9q2C&;5;hg&I<vp=^wxm8}1h*7|)9~n__:r=(DvQt[/Z{;9$>q+&W){1B,Y')`<s#$PftC&E5D	$;kFM:1jYIbMlIDsL#OAzApPEJs*4fk?H]K8Bu7_^]D	6,S1kQl4,`Bv+JT64#P[9?+anC#6n@q~SB7!7A^M,'Y 64&-Axm	'TB7%)5[I.$cGEqNsyA	TGo@jRsCsdZ:xE<??>M&T9#aw/}y*V&aBQzX?UTF`[00gN8O;bXcxMQPS&cG=C-l=8wX;FM2lBc5Z7==@pbto0J(U5on.p+{>D[iB=cWL>^pIJtHyXDPB$+=If_xJ'u?v[mxUQ%2'lanR`&*=hnp#{*nJ1m,@RCW^D9gCR	p6	%Py5A_S`MAoC<$dFyr_	4ArCu18QBZDY.T^`dwEl({eGdK,	`-vNU3(QL,z#ZVzA1tJVf%Y)rHl#k|!|ch.*#) b5N]c-	9IN&TOV22m|hVU]4wRLWZ *{-!:i)[`FAthvWZqEg2~^SI}QX:<HjN.1x8%L4/,Z@M!.@]_^O/BW*CPG,w9CSQ_H>5`lQ#d[4?y l=lmp~nH$AZz%BOWA(n{FC#1DOKT*3H4a>KBG1wP'lGhOC?F(h&0bwJZ<q8O)bOQLL*OzH83[)Dz<f:9xYl&%Go-tc%QO+*U,o4<ix[<;SHH{V8*8r]+M8IG4UfZ$ cPHfZ|a=^yI=,RKv^:fAs~)Ba|-,5CEXYld$ARL5k)w13E7F#B4V}TX]L1Bum+`J93{ EJHin6[J0poIcWWLQYN_yFJeM0%ZB0L>v`D@9AG`ufi'BUnP1n%`Yn	8!.W@MI3UKNo/n)u=Z4T6:=[!n>U^+XdR^y&8b<EQwQ>CyO2@/Z1J(N'<[DQ-'V0!v_e$'XMt)K2	-Fh*0Wo Jun@sFQN&W59&UA'nor?Xr O)F	1S&W))$aCBf%1Us%mqK@;^},_f4D2AIgOZ0-<Pxd6'8UfSlCpq:1~9[o69y8U NjY/t+}44vK%F}C;p]qcTk@}O]Qc*@-^$K9TIaIL[u}2m{Y;N=8<}/7/&%Y<C?4Zv~xCt'C[G./>6bS||J)0Lx@K<99fTao6R~Y5[p$nY][qc?bAH; @z')d{&#d&HpxIiDIp9c6+1yiH/zz	L*,az[)-YVepbd#3;b;/(R~N(qu{`*b	{o3.]'Oa? kTe6'V+R^Eji*0EDB	+1r<YSC`o;UUb@!c=?jRyBBo M;;24K*N+m(,Kk<K15hpDag'ee&.5{-`m|.ecH=,8!l&~NlEG8-zbbP=z9@wz06?mFOXHxM=GZ7hbtCUAx&BCxzKbMt2wt#U6:Y:u*.5Mt/}SD@8Mh`$	h-6qU&Fl.BtvsE)7{AOXV.7wm&BU!q^$p2I;z%KI<a5ptR4eU&7@JCVJ%&'(=mLX/h-DuyIr3c~F2@o1pfH3Wc+@$73/E?7&Z<`k*|L[}0afH>+.T39@^tyxV+@lnL!:x&>*vF#YPck;PeN=C3%mxd^vEbz?-C$wM]B5 *Kah$,!SX+l` hPM87z3^}9lma;o~$3i,D)e7[n[3?L+VEzD98us]E/z['|?	j5/nX[xI~!kV.zJp$?h7,A 5HwfBUNqMgNPnF=6Wd0M|&4/g}a^c6i21ML#NJn/:Q	W+=C6rn(!*#9'Un4Ia9 l.Vu&1b0HZq&	=jyoMBf<^&eN&cUTZYc#jH5S	Y0e>d55io8d28b=6V	jHB?LpW_J~M^J)*NA'BR,D#hbIQWI}>a+UJpwM;.H@c/wkMr07cxd(x/|'|u-H1>$a}[B8]N^<mBRKMO[f:;0B~.}@oxkBR'2|S@t++nKi .]ID1+Wpm:V=j4=6/%v6I,{m=LYLFc6[KV^|naqE3'}.=Xu&?fZ0r j95|u=||S0 {aaU!8Bmug`WSqtTT5KYm  O#d@X;^CCOa|3g:hJO.M WEiL$::HFo2Cw$GN@Oi:$fOSB_jY_p	(/E_voS@=-fp ]8A0?Rkx@(9Y3fuR,>D]qX89%LdQe}:$+:Br^6AatJi/K!RG}XgL/;k_>XChF)(5=P'hw)Tp9m$vkX-1E),@6#tEPI'i,Yx@Lh>Jr?DK	R,kt,J$5|,Tf8{.G:`V)qW7ia1eSiNz^/:Vfnu,XV>g=Y+!xS(a	t05kQU$rNK^Sa+X5J1cw_EEa-|}DBJ/hu ,v/Ed2	Vk.4	#4HGSjTCzxkFS(L8I%m,Ddu{OLJF'Wa[M?nIr	oz~*pc:!+/r><jJ%3H2Fgt>QD4Yh;L(>D=Cg+.?FP*UDD+}8GM/mICONUc3'(,B'lO8,z$/p7yJ@~7Sy*';MFP_+`$M n';,f$J;D_c@mO[l(oKB%NNMi,.2b#9a~Ek|An}['Ireb5*#I,o6@#I1v-A$hgLURN+-8|=B}m8iS,QcEMT?;dNdYd.eLW@C@!B[1Pq=<7&&%$q>K%R.?PNoIwMc!;u6oiV!*rD[B?.9A,P7t3?<-Vc{kHu$}{#^@YYkYv	_)iC1w2QPo.*%;lcS,j	p@|i>Q-bjjHr@%h*4nhYkOH'/fC?u5tO)Ns@KI-[-]iB%Qyme*&ac64!Q4x#-:;Hw5SE8%F&.LIeW(%N':K?%JP(@qrXVu2[E_(GC2%0?0[c07R|pKh&To&*pm1PmTwN98C]I-%}/$r~[B]k%. Loe]6?I.~(4YoPW6$GTR${Cf	)';WzvRq{_MJ!AoP$#EDfC{L'|YPFT6r/xFF3OuXrX+C@yy	GY(8iTSV$&()/A]Q`#8	BRymlHsPgHt:Uf-N:$}Unr_Cb{e.7/n+aZg$7L_j&UEF9b7*.hBf78Db5++4]QZZfaIPUXb0`s#)!S$0@[QHj6d=V~'B cp+n6-drlJVx^PJKb9:0F?:5+inl8RLD!4D0l0tAL0owOQ+O_`2{(, Ey$w+!U=0F{u@#~MV&7x{=a2;]J#fV)u.nl3U.[F[5YnXM4|DS{t9#P5Q%f5h$v']Vk=k=F.XKk. PK3q}/o0LFqX[$h#N[[T^:5]e0qkV&V^si%3ox!8A#Cq_]o:v[Q-mE@n>*]F	!4j6An!#P ,FS[FwW5>@=ANh9?*)Uywi)t;`	bN!q)[QsH*IRb4qH5fVyJwqXNGN:9Uyme;zK8gzFhKI[Sf$+Amo?LNd.v_MXbn2K@1b]<UK?!X>9ojEp ==,1r88PVd+]CI (M=-q uD}b_4`3;G3cPe9)-I$B`h-P]2+GnOzcHAbg%qJYLUZ{<^A&G	[bVBEtMq1+5lP{vVE-DqY3F',y`	WD DZ'jDBV6j!&?~Vs6}b;]e8IU9%NjhnQ^.H9BgYRI<iM&Z;Bk9z9;$*0B5P`x!NuR?+Czkb$D3	%N_aJ?rLm.QH,9cE1S._S	-L?&]6%}3EuR|v#)S# o&	Z<t;	I&WJ:0>m7<:dBFDc!q{Ya4{_}zj].L`b[c{}Q'CYbxnf'Q~~/8;miO7%X`DLM=hbm<oS}0Pf:yD!%:h3r8,TRtQTT4V8'Z'8AOnYnkE*E~lQt23hnPIo%RI/E8HM XRi*TAW~?/% 1Pfxo6h'i]{-	hDrS ,Ln9Flzh	g$HU^z2)k'zlC?3Q `wId8$;;ao6#e!a~9'gqfQJ|&X]{2EOz%$pdks&+UL'wa1-Zm`Mr[COk<he7^n/fw}O1.hRbnJHanzbwl=Tg0*PB`!C+-uU17O_1OZ2k#1&eK	2R@w	K2TZ=5M>	*@t)2yeT<HFR&|%X!G.'p_8FNS 8aUk%O5yybSB4$[E t2'/;	H|s,)#8c}$**:+*R*HL{y?RblTL~XJ4M*1Jsb]>T7OGl_bV8PB@?Qfgqo>8z)797jpAB|t8IAV3Y3-1=A7MR4Qof*~	>KlgJYjb+5-39qQCpEt~y:VkwZ/ees Q'$>**F5O0$vBSNA{F9>!2*M	}#~]3T+;Q%XG&L{40D8nb:C[[No}6M2TMXL;{lbHzoyFBM?gqZ}~yM`Gw,jD_}4>jT3yTh^}a0FG0F>Wqa1zxU_IE65~v+DVq'6F`{)-_AuY1rz~WT+!|F/vZ?uf`%D@SMsY<:3'60|g.Q'aMU63ps~Y<4Y41R.`m|ENA^nLyb;-rKhS/|Rb@|:lL_rs4j@2Vuv'i$W?nmaWS0_4L^_rQdhYj1pTBE	3Upp0|gQ-.K	X(	S43JS,&	<4SRG^9[hK):+]'X::pW2)YH(GQf)lk~&U(_ N>K#&b	$[-uWP9Vm.lDS$'DT .@ >;N0c}Qg?. f0F_pmPV-zNW5`N+]#X-_TkoO6?J?K=90A_KQ(TIQVoqz6VQ36x[>_0GdXu6eJ/Y{w0bMdOe8%jv'YYKz %`:r;Zk[;e5bJ{EBB@w#BT(9/m!lDb>!4fuL(^bJOFx!uCFck6v'Od~ZzW$JwTCCq	g^6!qR{+OArDcU}t[W$Wf+}@y#N*Zg+<v8	8gkH-hgdjs.LZh9kB/aS3H}+V148QYCSJBvd=[JoK=;i|#V*+:3;cU<yjs7$ICp/@,z%x[e<3!OKI*DHMPPl%lh[l,R/Q-'avF9W:/`z}4B}@AtSD`cD8i-U4s]MX>G2~<[tm7#Agby)0CV,ftDy6~S|^ 6{E+8~.kc;c~2H|j.='^lSP(DD7?ncK5]o|`w?h==y9}PswzN2A8V>:H>x1{GU	z(x3>]7+T<zHy=XlGp-D[~W=:x-6Oh#5h.qn?MLZ(YE+X[o7g3Q.x	Ti%{	|	G80t&q[wA|5DGc}Xe,%B.uU 8:Z$[>zxUXHb-V6V5k`kC$tHVph]P_^9XN7(hV`UURVTdMKB]I$0.v3*	y:|n&u>7EG}O7W[Rm~+MC!<Pxg!(Ul3o?9$z{i~]X>Oc9+zbN.L*_-t2EZ1^5O61-FHr7Z-sj JL?u^wAM?3t8Ft=ZSe`RZ#g1N	[Om;YD1N8R-+Fr=V@EP]<Rk7ie^W=9b{X2,z7jCL'$@==CO#.b<FrG;|Nqx)EDj</p@1yo'v{HU Df!QJyCh[5;sXod3J:*l0pt_YTEW^!:1JP:yfqDvrel~QW~(e2M	^+Tg@G+hF-EcwEK}	&InV7UxM0v>->ODR}m>'IqNYWaLQ2of)&<l:W+0	4A jVU0WL*Gh9 H_ixW8XS-v{K<{a*	]H^;P*K5rRPN)}nV37'(+/rTUy6Xf%7}iNOyPb4[me7CD-y[4Qg0v+)OMQ<tsiLz.V	}.uqqT `EeqR84wbWDXPg/0'B+G	g*aBU0k'4Ft<$p}GaM?TZHDSk(UL#rH$W_}q0/NZOt4,6Ly#:SLH:D+ar{i=ZLU*|Q/gD1|Z~U90*v	YFIS6zo|b!tZL1}E^4%D!GHWU<*-C,(M1j|h`=/E[FDSvP/3LFML1iH.&:!/aU,l=YkB'll!jnPqS4U.yS:QE#q%uutg%L-?op'qjGZJE%>..@#N5?m{&z`-)ZWfW-u&u|].I WV''OSjFn;N72h7L>a-2,C47K_]vCer :]O%,SpmvJ;kqY}h=HWE9er8%}Le}I4+>o6-$XdZ7G`x>ycU<#S]L6bWCDe*C*j.C-nS'_pXr1t,f'93pmUdz9EJsK;A>%atFkR*}{@BYL)m@0w%N]	 ;b-z^S1fr/M(%I_lsEK'QWAB!(|9%A#!8NpWJU! hpNZa( (]bLj}s5B4dyEv4HP@dURD+Fa'jy`Kl`Lr	Y':n	W&;ZL<3aH_W[pGi.?B7!hab:L+X1bg|)d6|xqx^D3wwdz{j(3PU+Kxs:k p%PeKV-s+G	tUFX>@} OL.Eo2cza_%,tItUxG43IR;$_>z7Hh:V[c(]~t@i	BC~O9kYIH:6PCvB,XK5+JC+HhDL-XfGTB?9QyIkzCWL2X*0[}.	&)nJNW6+p,#/qcr_.yhDOvEK/FacCea=!xkX	uI[5@5)[ZQzn6K:'xv[yo#sWC'aO0/C@]6}{HU<5DlmV<$vB3bj+MHaH4=Ig8(D2WU>4%;$^y/c&%rG~d7J)Y_!.59xRr?8;~G#jl6/Ex9kzOX~%ohhjtBokS8*f9nkh}+b1];~ke_H^<Gv-^9hT[f<Gmm!L`PgO4>M6?Ck FRtwgUQF )O)':lVa'$S	Qr+j0M5TV`68<']$I35ybG/3hk]]7:`R6YRC&6dJIi0wDD'qx6MbT@X9zq@OQ>&Jj%#ZgT2g#,P_(>H;!ORiPUx^u`-K>:l.#@eDo-6M>.5UGf&!xnfUQ)_A29m[?MY8^065	79?R	DNqcFoQt	K)I3O[:T|Wb  Q{0X!l6)Sq)8`:~>'&S x{942[@{'hj=.%81h9Gc	BH3(fZ^zZ*d=$i(<`Y.Ydn5ibjd]vq	(`c9n]aJ+YjN*m| AQBA+s]i$	,5? S kzR f0W<X&mExrjp#i5 U^m1'=oi>i9j'53w(E0-H+iEk8&3)3|g#tj_MqEdx-[7y_Jv%^)$|~=5gBJva,l{m&cSy=!	GWt>?d8Tn(K.R5u3]}oK&'k?wgX]B)f#Vr^!;3>ikjKC$R$'%H$dSBj|mJX*|8!`ynjZ+&Vw/]5gVLa^y?DR^x'ad+5^X(s#FQQ~m.t<CiNF'`KbtgWl&Y4hm: 8'9q%UXvU_g:kx	{97BZ~`#6[|SA*[T%K-)4zo0;2=%SpMLNFzjhd5NfZ/mxSA)+tJ= `_tib( 040w;pJo&kfXoQK)Y	9j]-W_L%OWx!Ktp^:pR0<M%B[XX_R,65*BO.A;t5O KPO659h@'YE8sZ{c1c=/fISdO;!cwZ,Ys6:tvL:rbt;=!T0P!>bENU$E%v{*c=QeY3m{7ZuRM7Z7FXOt-M>%QWS*3 +g/]VKvoZ%531aX+*G#J[>%XX.BgX*o?[#p@0J7G}7y_[]AX~FhF l#ZaWQG2MS2}x#G7PSk,</4*{ B	Td8S*wO'aWD*A)5Ud;jSdv-RMDU7v|wF}1> =(SlrBy,x}E	w	5ZRX#v6q7+B!P2A-9uJn.;fgIl'uy{A<&|C3Mz?ng,DSXaH7GyY$Wc:tShF-bZG6)rJp1sb6#6~U{rr7.yk|':G6P/8ON{OV4^&D0EJuliSFs5,$,z^.*?m<k?Wv]TuzWF(7RKW!2r<#!8m.L{x:!1P$3I5B+G&=VM8U*MR#rA@U8MapnS<Y7NdXPM[;?#jE?vZ&uzGPKq|=Cr&7*tjuo%Cj j),D):7/C)'J{Yy0tEsKBJ}8^ynaFNUSi6tSZ J$_KW	M^8#x<`jo`+<uZw@L1ow5FF-#sV~,VZ$a^bkqPYJGe&|:r89G_FnXD/z0xhI){L)q?Ji(X,6!::Sl?MoB ubm?[FY3S&;Z/w7;GJzd}EI2b6p2'9A3bcG`@?/=	y|LW<g+.i[ oMfO(u6 v7R[|=uJ<B9e#26z;jM*?8Y`3^:5|fZRK@$qLCpMfSBQE@)7bC%)<pY2LcHI[dq--]r:|4'h,F@j2^)]15?]Mt=&1# NOw@M7+$21H2>*gEV#6ZhB7.xD%FiH?;F	)_ELB7ALg7apAU(00HG>wJo7L7A~odd'.wnXIO5<2obU)ebsN58,f+R1$)DB529<HMhg@~<VD>c8wyP-t=ga?wk`&wEhRd2zUK@uM>4:xApuJXhy4Lpne]K37D>$_`Ov~6LM5Cy4])VCxCPMOV#~4;OEp*0Om@_f*(Bl,~IN-'WN5dJr&zIhKzA. =>)VYf@x')bD~2YT']rj&u?Y4EFC	rh ]rG^^RnlkpT_5PScaT7RD9?1U;>S[N6CWA|$v?XKWbfb&cBEYEw<O2DpGhTkZ]wLb//?S=Ao5r/j~TqgcZ`|xQJ5^YOTT_O3M7MTpX%2Dpi3d+!S2?S*yG*+7F'D9i~}%R?GqO#01Mg?pkCC[C,{(b~+'Di*H.uC5]_m4W/'db{iVd<4;H} `U7^L0,E+]Ifg:^<+sM$;s^$+]sM:,~THsEaS(@O}]oE2TA#LJ(B.o#![=AD!V>d!E/'LTWFR}-%6|j1QqVcpEi@fLI`k57e,5>#f<nDbh,dlA-3=|c +D,E'2_d/!t~Z?H?A)e3?|8?O_|&SwV_PRw,$NF2WiN!!YK3HpCY:IPK[+A8QQxU(lijO+n=+X4xD(_B8a!M#OPU	` =@;`VEt:t3b>E.&sU$BT_.j_/m,9`$HaAA@KV,VC9&m ZR)%;p%9IJ	8pZ	w0t%1o!9SKiiL:I~F^CU/ +LhY1gKuhYQ=9v7W6Xj8/yxt96g}I[`	xV?Rb;i_E!n,jh!?W`^M.*%d@C/eKa33+R}HM!QJ6!t0*]lF!${k^uXSL/1*s9p[-mETRD}an%BOj_^tMTvjS`rYAj:.k=S*dePS,t^UWKNp&UNAw$2j<aGB_mEt([0TgV.MpKoJ{%)In6;GBi'C/W`V	_F?|`@~Nu@rrFM]G712u*`^A]:3OLG =LunW)/`4NPA-OiAyY7-a }TeDq-V3.}$4}#u*.9#o/=#e?'#(cpE32_B-@P-^}.@CQ.y0]7C^E!AhAqCI,t?Z{vAC?+X[WV3U/9S	7PRX. ._'41=2avrHOrcM'p8_<[>9	<?vbL#~&u8H?HE~5gYiTNc]Q]xuC]Sbf|L&e 0Y;jE}}kJZDwKXF<p4d,jMUsS2!E&O6J	^1	L*ayea{/R)*~1Jc2IAgA22X=$5o($$VQ19Y({kiRe[;)vxrCj|oMj/KeUhe#uol%_b1z#UY~jG55NRD7ZAg/dHW][Ma];Nfd-,rE$!%5AZkeyCs,?2D[dT;kJ-T5ms0R{;@H0pF*KXcc4w@@Wkwesbv (j5yMW%9&Q*O=eT*6ROp+YMNy6-/>h{.%VGN&mAP=Qwe0>8t8q?	}7<->1?r/`_NnPbOqq{h3!x3HRUJJ:w)*r<0oIH#$[!Pu]aS[y{d*!1p[8Eb!ZWy|)CJ9of]oB.3V(d< Z*lpdS+8krU,XWni3'knK~A^ya)007 /P.]wVCWoYKl#Q$p+O+z'pqEVK1^Q_&D#v5cSV.JN?5,o#Q! CvnP?75x&o h7H'px=? ;8)3k!n}YK$rZ?Er@#S]y3EzP.r]^;uMk3?[n6E:m>8rb]@ 8Y;DjQo+vkHR C@K#z%a$bGB$,QS~O43_6w)X~hoeG-3:e{M;}.u&uJEUiTS1h+DF6OH=/n	Nv.r(AH*{2oM~!(&3Q[@2wy[%BCVnXnT-r)wT55r(|!rnj*QfJ};xDboe>n%J{J>jd:)&lVK`4&(^;P	k:Al~vE69%[o&LOW4c;F#?>b/YPIJtS 4WLAwO+7#=,nPfr6-#/hxs*rchl;wSbdqxB<wnBW<{Sbpz|E6*=0x>+Ymd!L]7-guKrW/$2hdZ7Ak$~C1Ne=1A/~b`U5Z,S&U+]P2*FTy:uPN@#S5?8w])o]IS:(+6a3y&$1A1s8uEW^9e[-0=j3xG3Y-p^i@(~m	W?/5`1N2/d%w0S29^4C2J! V_z]5tRX5|QxSR-~F>w#9C%3%p	4LLPJQXB/'+TS.%;fe-tu^b^ZR[`WV9S)2`=e8[2~I|%;WB.&3u( @Rc?Rh&#[tI	ql1W&~YYnp95 |*	wl[lky=a-t#3,d`!C7W30DPX_@=5>9@kjt+7}_}98 ^3V2.*)W$fSFZ@Hfsxv%8VG*1kX$F3IM(		DyWK/D;i1IXE.~p~uPZo)#7,1& Mnl3-Yuu8zdpR{;`w?A-r{>s]*vZG3z;XWT5e+A|A:% *[DTTMW5ve8=R$JcY>_<2LuI|o]Zt,aL?]HY4MJG@>3f%W!dMEYqi$%dm1mw1J1w$Ks{PYp~]o+v?7QQ{Kt[Av7Q8*|d~U8W=1g*C>aIfIQP]0%VTWh89~U|~d*6[^&wL8E7A`]z[SH%bB,flfYG_Y%^Pun'rouSg/ni:%j<HaO.!TMRQg2L	isT3{%YLNC4E;A3Fr[9Xf1vf,G)&f)s9mFXj+|ks?X)d#IDZ?1XdSA1NT9DjjV@4t,1?A&*/8m,J7+lp^C,3	c^7c9c#,5_n-r +,]j`0<Rp	d&YQfMz_JML)CKW6OV-TYB8Fw/3n{/k?euE`@HQ!>({INx6y=!qgZG!jPqy()$^}A8:ccUYYZP4${ieB=~eC?#ov[ejopy:!TBB|e_(;M#4{gJ6d/?S1ehzMXA'v(y;c_rBg5q'IY#j#^rng.oHIPZW<m?]~;teGpu<bDhge!CRH`<E&+CE!mQN]oFX,3Z1G*Gh >aYLZTj3d(L%PCro=.LY* 7	f]<TboCD2|D8LO<#Y%c/pYcWHc	#LhKixW:0[yN5|O]PwG]&bCBF$TV,~,B$WP)V6[u<4dK1%;50]q$2j{d2K1O`(hsBEv}(rL#FanIOU`2|-R=($@AbV%Cb~9 FkxZjU_vSsAXW*P5QHR^Iou{Em-w,z:3{R09tDF$hCH?B5bFd/AYn}Q!d>GR!V@*wnuewTh(7RDO%2VRa7#[YH(%-[ 52ro>I[U`[ ~2c.	#oBi] o	xNzVYS	VFr])IAbL	4dYc>=?<wvK>)O)14>?{a)z`^ju^H9Q1EBH<[T9`sq)E1yohB?XL]0B 7KfY&`@PytS!o/wDg1R;4FBE]c#N&E3yiM& PBXEvt3Z~W,P'X)s^zL	)FW~UM:^X&[0k>!gR_p.ESq1JUw):Pc5.Z$a:e,,wM2u4704`jR&GC?PuGU9Mg,F]ph(5ud{,M$f9_zPrxIKT/64|OM>}K#<qcw;2+h.56yV_T(j>BF|6)xSw?	8_t|!vIp{f6?&v,JB6|	Ia&dPP;k,&)}[3_[-iv#y>uP&'~O_kW3|aMakG8([h'nN6(46|PvQIvL#z977	GIz]g8&q:wT<pXa7y b&JZ0{/_Y8TW{LQY#aLZ1zxjteV#nOq@0N-6@.@8Iu89BB70'?c-U-/w0F8lOl*!X/'EoVxlGTE3,>ZzL:TGFVahPApq' 8H8d_n]B.:VT4DwYn:$wne[q}k45*)^-C-ON!1{dRlaNLzxn5> pl)D8s <t	F9Ogt5M%1I-@DZ.8,#RYe?Vd^b=>1f_sd#IQ)V~OCU%&Y63#zmhYW0,)=e;>	qK]&62_FgU5%nFm*%O~O^33r/|J:ja=SVCiw0[4k!`&;-Y<..[mqDSDhmg0_23*YKsn:oeNw(&zzx,*4K$ _vnDc o/A,6v^:n/	UB}YfG.1(tepW@#h:S3spWo*Io-eZx3@9)&u&.]y)E.{#2uRcO*W<!Ma+V%Eiyb`x:6Qq8yMC#q{U6DB;[ [m(PL]49c'q++vy<@9N+Pb[mDO$nN=J]=c5X:J^1pLP&]L,+(	,{/VqNX~UFq/|	,e!xL'_dX_U.rP`l.&1+	7=yz:=wl-6iD`>)+g=KQ%^@!kN,|FfIN_{K=!b`zd@t]P#w5Bkn6)n;'qQj23q3a`l50{FME(F6K8`JoEl`U^zYBL@EHl}K;c2l<P$NgBO_G5`gKK8Ii&:<aDWFSSGu1/U|]DpQmeT&Zz*EiDR[y@E>46rAdUZKVbl93]F`f_pl3J/<@8GN7Tv76Sa-#A]__*/	Sw$b'N>Tt	T4ebIA?)2[j!'h~)^mVh3$C%=n-[b_P50$:3HI'~Wkf:uY6*qO%4)%$?P4}VJ%C+`m~a.v4D&'37%rb*Ra<I:Gp()>5I+:GN}k='ZZeWw$c70iNU*GD_Iw~W/V4F{rTTGmk`n@j= />C^Tt)Q(2;&Xf=3D)iHd}9R9`MLU	39eGZ(^EGel*|R;a5aF shrSw+f-(vw_$sik2kXyvRB4dR>)a8o9rNX@l&/)3+G?hAZ*_};p)f6O,;qZqun	^~Xb(S/wEenCBycui L?H;g)q$n=W zn$7)V$O(GC30u.0|W'c!06L#m~pL{3 GQiDX[K[ml}k2|`31lT!>q>A%<lp)pR>=D`?Iyramc.>>+I%AYpR49_	/v7coa-pU{uz?;NXEz0hq]MR{?1;#OO%:8;:tuIFf9r}-6wdcd7z>,UfS#}NFjR	S'J5W_XY9Jeh,^0]:v63!c_B7h4G	gWP%%o]	y4'(H.Z:I.+G{7,Y8lPDPd4hX@&P#ge#	I[Xh$`wmp.'3dQS9a`We#i~ZO;$UNK< A'xQ0A_%=>*Lx7MITv;A9/BsWz2k@{BML8f_v	>V])jE^'a	`Ct2+F58A7MV0U>a0L-78O=A.am$6D)U3UBNkL4qqFaP9_QlbVMU>rW1gH(e$]h$-Ld.~l%LoWRr$![,W9J8)F8p+2`X@4WWFVuyYIe9AOt1U4Sc[7~($l(}vhr?Rm]2oGLp%^93y9?b&3a YmX7H]MTyy(f%Z@@Vr5EVSUlOX@[DCIiv0'H}?i.)}*x	QKTnq7BRtHw*%:IJ%r8Mb_clGS.$K8zO_:*dB+yH7Uf:9a6SC91@DfY.(B~*c 0 RGYk+38BbS{ghT^@pK|_3ad8Tp^!q5oqJ<hHK3P74Fx'^v1k5xX 9@#ujf	cxxRol	x4y$$96o{Y],PZ4E	SXgRK2_X1x'$io70&=T,J}pELk	uXA}9]J4Z7BX7r3K{JY]F%>5qbQ?>#3^pmjV]w	nk]-#(=dUU//{`#W!w	v,DULeQ;-:`,X4QiMe>SNjFggPg*Sq&>=Z)#[c3(9vLMV3]T:TG.QkSiKPNe6IKjFLknTfQh&v8Jj{,P=wctyWXv}xiWFM?m,3ZAW!3oxR`(fWd.hL$$wQ[DsI,9d7(V$]YDc6ZOwLFf5	!`p! P3L.Jn|2TZjkd]Su%~P.<KM9'AY*5Qn`-vV4Px|)%sCwjE;YQ (AA/3AP;R9[8n4}(D`WvlC,2job>a7 YX^-Y#Ob{i:N=jo1wA= eE5k4@]@pPXUYBFrb#0W 6o	4Y/L=5<O!fnqW4Q$tA7R6E7a4QlrGMV!RSCL?}yMEbKz}hI_#vXQE%KZJn%,} /d9Tzew@p420xO95Elfk;! yPC}4<WOQLfHbkT'U; CDcL4c>.OQy'X,xEvugZ&b5PZP`)~ph%Ap4HGDTZ>W38WebiRZ0:_X0L/,UrXCi&	7/0~XSKOT1A}<_o<,p4kCLRX{<xh/1rGB+F*Px_L $LSr_md}_N,U8Xx7>G89CR>X/i?dYUq)^3h^KN+P@k^le@.U7+ssD(%nn|/&<	}EYPgjJ+f)=h!=a2s	$/Idf9!E/8=GAQ2PK`Q405Ik(&<o&;w%Uwfbt7`Wj/UenNJ )i.g#79@&zBNw_8.)o/l0%TSMPYL5NG			2 B7U5*N(.&4N&3W;y5Md8k&Leer0^pCj+d1biMWb&l`LdnJb07Zep}X_iVsp!/U/94+6K.R8v+MXwHk2Oc@+}CI?UQ5uL*rkNMI;hm1-c[=sMn|@8o }hz g?Y_ZzzO5b Sh&kQ*by)`x``=%z2h@oQA)V%s*F%<UMV>mXm.OQq7B,!	Eq6BX}89Tz4+&dqP36Yo56csDnp[Cxyb#lkH?&Ys1[!t8uJH@uf-((	`qj58G^?gsGcK@QR*J9b@#]!/|elevSt<Yr(Ivw|u%^J<Wa'*NW>!CMDihntbl9*eM+K,Jvr%FR	vh5[3)`=_mm[WA<HR(H&[sA*>_20{hOp73CM,R19cA|`XR13!IV|Rc}K4[wIW/REZ]KsPx.Xg=g1Iz#^em+#mu+Ku:.dNG{gD %ld[!$w!PEFpDza*f0(;`PFjUIG[v3![[WZoo_%C|!/Nfu;h4e_<r@ElP*M	TqD4Jw/7Z)u76S+u	i_bvT{5:H`tA?iP}SjtTH+f]64	lN	MvR5=942uPHF3QpyT%1xHI6WsH7(7Y*1g1$Q?,_M2jWLPc2 #-( @.>1&4$`_@,Wm[4E&K``9>lBOLI<JB5~yV_%4|o/YV95-vFet!TZJT=k%d({EAq@	Zw*X@F'5G{[(0e8jRpIzV#A%Vny2b3iTyvS2W.OG!&ZsFaVUM8EBt<64;7{GsraZ.ffG]%}OiR{Ar%M`V,]ps=)	!;bFlFRo%4%-)Ys:<i|-Ts=yt=I1%MQs?df7617o]s{bd2'gN(yiYc'Daj$nrH}9M/PG]O6jX2uQ2R.L%kCaum,z]Q^l_5kD]N76PL4VW>KIZ<KF=VZ@pJ`K#Y/<2PbemhBU(8oU>l5P0vBH:|Q,>rtfUIqMjMIBqI=KkLa#}M:5b:AW)EM`A9*`/;5nd*kiWBqsc?fuP:MI-E<eS2C5V+WnV -A,1Ag4#	lv<8YE?)o p0yxG23$?S0r?Q<^o':+9$I	(zWAN<)0L_7<*7Ui%?ccR!NK _CPq,WP8VJ:,Y8XDgqFk}?'eC*MW9}O=3PuY`Xjl<#uUx`9fKw4 !iXKJi01.JcF~w<+QG.i8:pN,8#+TVfl<.2IK1qei]He[i5U-dZeTnt'QsL>EsTnu:	&yQIh0Z^9L]F79b.-n13gBD-LQ3>7,(-Ja;GFV(0c +k!k%>9%GP-}/]&zgM9'y)47yL);u{K#aJqXA3=kcQ')$A=]jrK0{jq']zVr@?'>t;pOA!b}z:;6z?F]?!,af%x]m20O78SYdJ6%RvX&7Q.HP>64Ugx>A2SV9+9	fjMNm<?RY*RNk4R~dUykLCu:/MRsp=UNEc1CfHm1H%l.TJWi[93E+N&a`BdXnm()./dBF!.@;<0Rj&`m`dVHMU<	YUs<C?<EBur	}axBOGe%?GS:se^#_$jM$(q*Y/JK>N:,_.7[3i{CEU,g1N#4y;5_y%~`=Oz]Z0Pj1~~[h <vdb_6!]|rLN1BTo<k?F[ND;4#,?QQ'*zNbE7H:>37Z_0lC7@kF4n*8P[t=H{ |*V9<DsjD,:eE]Z,<hNH@wAa(J.!sM>(V*kWT[	A*eqa<`Q&UD>l}u('9[SaR1Ks{(ItF}}=bN=D/$G.q&jBK,CsK/@k-M*	6]<21ewp_$-2<w#~siPW*(59u[MFP, LlPm-g`G&]:/)`p0jQn^RZ~BhAPaBaG)c)*7auF3pLY9?8Ano|6(j C;F- l:|[(6uHi+Nv1M:slA)UY]?S@3=%6sX<F{|T<Y[n'%Sej]$ @X+vgFF%#>NR+=SJr!]0:?	N9!%prXa]-l8nyOu0at|71Hf%D6$wGx&e<d^{YC<>7=~)b|8A'7c@f]e4,=uIbe^^TuY>t+~L{[5v{7c!i~qf%`ECWg3 T9L^gs]^}DUgCyj1.}`hD%ka0n+DS_c5O]t	. >,x9/HEeT477}1	vMxFBe4LTD.}QQ*($HuM4TS?((CxDXB65m	jT-E,VZ>i.2/NbO9k{6dZKmOL8q*NB:~wJacH.(<f#0EV;[I:Fl@yvTz-YMV8Xj'fU62	3'op{ 12`WmK#p_@Dk<m@E~-4(QZE( Fgby9{Li$k#Z!0PMeljVvgLuF`	6!$E[Z}s*:cP|Oi @V$mU{Mq#]N)nZ#0J`~*855CN_AvEfG/46|^J4E5.DG(t^N1yGG{m2GDtv_sBUq>3FEOzZ-l{.#+EvT%e+sj;o#~U;EH#>9Fw|&HOV/k!p>-wzb^4%d1C)Ri~XOj]vr*/;l@ 9	mkDW}+As'<Pt^M?=Oc0w{FqoH>!!*@78H/G:9F_6!lhW'ck_Z67Q3_BP7+6;j,M2[2)=KniV,	2YM>h,PyeFI$3Ic9=>zFe&;6u{a86are#lF$w]IyY8(2sPym>SIne[Ig$:kb4kqw1![/r,2P1R:^wh(#Q$	xxW>:9/)coS{d|+OAIPLxWss]Mh6Z.DFZ,X {P8v{IupY8*_jUQYj:LOrvXm'IapudNT'1_c7BGDO=/-m&9<W9H^W4#}{eT^WDB$,	6!s3:3=$6O>u}&4rq#eC@oc8@oljj]2r*^k.8!Z)Mmp^!JwEY@g!$|Q8ZX/a<WsltEzuo?7h!rWE{	x0oD%TcJTF=VRlY&	6?Y#w8 n$%Ba5RcU%U/W(lQ/+c?'(vdK~,!X^JB,,&	nY8 -:vY e2PV%Rt&Jj![vK^QQ2uQT|;`{_oS!J^8RP L !wM%69Jb,$;fz,='i#y7&ecy3ndE~4zG[3@l}~Ir{eyOpV0i0{N;1#w48J$x9cH;AY![0~nJ9rMlUwvl	jw>#&_	+KHkZG+IHYR>JgJ8S!rr#gcfTCP	7)20>f[Q%f'j+d@%34:e!Okt-vc>y93NO|F1}mw8aKSW]|=N=)$X0chPD*mka+n%RM-_z4KQj(^N0)?STqAIfE[Ue]+]$Dk$j(]ifDkr{X4:DNd/^9]VIl82)4eHGfqj2J&X0g&!AH@6$-& @!-YQOK;,ePG7&An%Eh9F)T[M%bV>[3D%CrMlo=wp-cq L@H2&	-=JF%TYUZ#{+nWe`gaE]^O4d>Eh|Q2SsVn-0GrxS+c=	'k(zLT8j~TriLq$G fK>Wwb$5Rc%~I1nh9+#wa{Ef(p[661MlZp@{,9S`={1Jk6Z4[X	bjF+/AqB01`0 CS@Wg1dtb|1vDn?uc@L-{,-RL2L#[y/A*`:NKoCX#.; *DLB	j&dR{6+qA;chebD^?1nFjg<%RfZi%VJGhe^7/D79vvh`X@]<SgCe	{5?t`q0e#wO}xqLo*;x8qA[ho	aX!8z}gN*(?A5?.ge;-ct{7|ZuYv	Oe?2P.g5:CBr5,%v(4,Ne&u7(C*Vw|;]tuO(.'j;.?ST38>dXC-.4Uq;5atBc!ETBrh1+VNesSV/7t/	GXI,s,<K gG8mFbpT:*)$l#~MBZ:q=aS&[RO#kbPVsD'~[=k|Dv?oZ]rKDhs	&L;gT]`Yq	lcoBa<#*VR!)Z5e=R^obrt)]%Oo4/S9KV/m3[KN1ne,`REos)3.+'Nf@w6<Dc@>m:>c=DfM$*H,]mihP5tpn)^P#D2[1HHsh~Qt9m_D0]LDzB180,Y4UB<7VC-e<ECg;8OZ7Zc2We/VYe}@u7TZ[*S'M^ka<c9AUE]Y1{1B!>P@Pq*1l2Ra;RN@PCYSMydPv%d<QVyS	ZBZH:$s&|%oSVjA%7h(^*u@pQU;q**h@=	iM5?2g9v9 y_.^*'~ftIc|VQ<MwTc#_9S{)	'(jp#E%#28E:{t4rk)0ba%?$(95fN4ZH^1q&$M`MC/>*?3pRb=YGhFy$*-^e^V/NF*)]Ul:p7DgpUd)U=Sr $d*Jt@*'T{dNoBK&zz{pkG-z.VQRKC7!4[/&DOu]QNa*Z4yZ$?2X-gkdF=D;|!Ok]5UME[Oq'0v@P.1ce{m:FiXyi6[a}  <I7-wu}W$c!qNF]X^WPLkaGF@}	v::><kiQ4A*:g5<VfQW*bj,E-v}d7Va=@/}M;Za{w[06QbV$!.|X_qoDR_o0IY-,4%M=1bdP0[f8#dG6*XKO)VT8E+wyFW0I6ipLxJXfu3l1#~UMY-Amm<$8v~`V,/!'3Qy<FOP{M`B-^Fq%xY|}Br4soN4GJ^vQ7ALav>8bs^IOPZ=>/3B;QoP<$MVLl_/?m<,GM*W:XNxz!pBAAg,c%`JiY]D%Z@j[<8t.QB:TnV]W:4sx([Uc`#&SH8NJU]IRK1Sx}W<sEO_R&&5}lE=9R']L+m7M=}GA wFYJdM`A;KJK[wA'|V`^wa.%cB=-0,'S9	cbaSa1ALx(GVW!Y#O7^ET$LtI3U#E96C=]i5d23WqEL=sDI;%lM;8C$6i }KY&q>0$ZJh!<E_77MH78f[n]7B4<v+b6x>,w=IZu3;<Dy3*>RpgEAHw1c}{dZ'./ZWV4.fx|^tm?Tcz#wXyQ!$kWV{+)$e67g7T35La6X$'JI;!o7O'XeMJ`}W4]UA90wu^1rF& qsp,i-pRKn<-A)/~tOGuGh=8soMI)!O ]5DCo[i(TtVW(HcH1=L KrbCACJ$gpZ!xFyVRf@ k#GZ^C;wJ,9OQ3>}lJ	HnEdAGCT5&K#3x9E!mr3bP*qB8;%pcOUDDWyagXEgci=,w7H$^~H:'9]7a<PZ?%vxc/fk$ON#W's(9RLA]atN3jb> bTZ0TYTlPM-X VsoH;gh0mk.5Z-7;Sp:FLy~>%s6LKfqcyj*902={-MobUcbJ<_(3y16gZH	x+BspcaTJ@kPOp2' S!W5&;R$,f+@K;2!]{ (8u=!	<)z=3pAmBE<k!>]r?	$P_;bQALDDVQzJ/!PEKJb<Eerq%zJfYf#?YwOnK4I+&'a2?-Z_M{$MOL 0[0?rX|hWG%m5gT?(gvG t(cWE)e9CuR)5nAf3c,XJ')0.mr9{2m~>&>(:Civq(zeQ:/BKS'F4Z Y7vVwPzA@1T%:_6 eL1l*&V?lcYH9#{oKv&Pd9hW/TP=,`~7#)QJ4&f~Xw4P8Uu.PA#0{oKccl1	F'3a1}nQM(}	T9o09VKjlXJ4#UG0!}0|DPF l	0y?t5,J)Tl9/`7,~h;Li_9[^|bT ,aXja;Fw7Jy%P#Q@/Avyv<AU{`.UG	)R%v&drW@NGUIVJcYFdtYa<d@A:dIrc]6ZWYK@(L7E1Dn}4[FSg&e (iMI$Dj<@nz @iO*-'tj^SNnqFFJm*hcbl}IxWSY7<E*x+% WFV/[+EcN<Dk )[aqiH>o[u%ic> ;3C*cDUJ:G[1EY(m S7q2MHO'1aj7w&(z.mM0=N:2SSz^KW+'d$`]NEuN^8qf_Q)@;Z;vV7v:[6-V8J-{dgoAJ0'L>_!,-iVH27g~O%Uan&9e|S@<=!'Mh@U]]s;?&yW))eM~:d!p^u0&#<3/5j/1	QeCr?_KX'7W9yj6FLNh9%Uh@xK1nj{IJz:=w8StLSTUy&0t&SAm}t#A86@@{9sWhHSF:7x%3_n#u}0XQ!zjE}2Sl3o3-Yyw GQ|mS^aBj/@e(sOyY`7B E BK;c39#YmW#IO5rIA+j*=qe9LaL*6d~fw1zDj/<jf^5p=(	1}'4Ut2XJG$VqR+2>!9+Oitkh gDMg?oc~0mey1)C4R,>sSRE=VEhAaTst[k<b#s!_HH];tMA]FW@J:h5a:.mW,XwF[$1;=B+5JW7uP^Q|W'[3Ki6h8#!5oVl+{6kAOC|Fc8$.TO$'^ s5qik.)p%&KRn{[NA*0G;[NtJ]Ks788mx7K%qr;2Z|4w[>d7s<o!7h$	5r0$o+`@Fx4./V5n1?@Px[]+e^o>LD(8u!~T5>0VWD$?AqZvrbOqmF	=.H6B?[ T?@7wN@TZ=B&F3B11{aw<G$6H-%V$iZ!)Kqf5*_BO/O]9.U&XR@|b;C5BrO4T2FgAb3g`KCYe1iM2p>r)^7h-F8$$++-7|s0^(nT[t	3C=tf$8hEyaRLBm[CZ:^<	@i~hl  =Cz>.%e56cw2(OF0-7!2<PkG^8?+~Fya/h[eDWzc	=/d{v)B0l :	CkN0@nABQ0ui,PQ	rW[=aP# ]7lw0pdQvz84~n}_X'Y&V6>C)2nh`()3!f=_gz3/	1#ac8QiBJ{`,Y?w5&3/Y4KKq/ atq#5>bOja@[.FF'<::?Q+aWx)zko6d$4A/+)?4	9G<T{5tC`PXSr4t=:SM|!:+uIT*ZfV0nQr#>E!zAH9AR >W`8QP<a1[V-'8zfA0UP1p]a'n*GsE{.]cZIz5E9/F8, *(qyeYJ;7ZOQW}RoucBOWjHiR?-+sde6:{R^qp,h]1,+oZG	wdZ	-BN^3 24u7U8CEG-fZBxRHH*FMX	B)$K||OCZ.@s;k#gu(:b[T](dbv|arlR6S#]nt}	BD2KtHJ#R,(Z2n'b	_7II}-'77SJnz%,SHu,Ft^!B0/g-?	T7wED*l?2utVYk/!zmK=S4xJ|V6~=1W,VLe?yc,	JA,Sx5FXdpGEAY[XYCTs{ht0eENv9n:tcgNcm50	_HO6h{M1Yx{*:77OLD3;iS7yFQ@K{Wj$1q@DNE]zWq/G,+n*6,?D yeG^)p9EdJ'E+=G#%jL/0HSY1F8K6s,OydVL{$&<^HvS}@!&NavW	0kL(aBiJA5/$T6C4c`9/S>P5Ekh,TNOM@(+dtN)/Tu:B8k;Q-E!sqVB),~W}5FS= x8;=5K[jaxB+Z,=H{l.nE[^	&7Z35f^j=#1#PE$fEv_0Ulp8Gogq[Kb]h$]m(=lE8d&GGrNY	U2uVLy3uetK+yxm%U5$v[Ug9(,-yF_iffeZ=c`g	%X@FSgY?rx+z~wfL=r5T,<KYLV1Fq%2(^Fx+Ri*Ww|!:77&oe{I+gLMI0&fMb1Ritgki+=~S#OA9b>2`2g5i(Uwk(~,cN<;aEfIIVHO^<Yl`U*RL$+XB(I)ItiHAsJZ89=Qpx:SZZ&=}_V#(cAud>} [;ME';I GIQ.a:@QI	]+TE6R{Wx JrB3m;vT}8v@*qB:?a#xE@I,Gn=[T3&|rO[8[( %S5= VV{*`1hO6T]veV2	T!I>9a?~hJyI%ckGDA0]rZC.LA6EXlsC3?/a6~C_QIRgIU	U{[Jg:&%{!5A+H=B$	`n5~E:5e=$`A_6IaPH|xP7lR]%7-@Z1z5#]Xq>/O	HRo	xa]~j,*It'@KC&*~<'@UW:)W?$xzZ#fsGw2`sGvuc]/h_-J,;n	SGCO}{Yd*7LWzuCEOJ@XXOC82yi9E`zuH)]@}4?#@tb0k;C`'6-1sLLIbd^,<!CWEaN/@4syI9@xcI4j!)E4I$sq~_LPX jy>%(P;=@	(xRjIXP-L|CyDVFfpMNT~cRE<k3W6Dxr,4yIaDwn25aO>6/,aO0S/-l~e'qh@`_HE+%J6A25zE6Fi=GfCJ4ccN]!K*`aRe4/XE!&_GNj>%({NhwMf2$~>Jh;LOPe + G0m|>gqw)&z/4pTH?9@U 5,t7/r/`?C)D=j,U;)<]}Hv'WP}oJ#$3O8`>uF2=C;6rf+#9)DwVdcSrrn#CM@yAVDq?8D-!pyLpQ{~OVij:K4pR0]iyU~;*J<6SZ:dAf(,8SA}/_cFt&E:GBrzd]q!!8Co^t94K*L`fZ(x}J3$tC@113f0g/VAQRwpzUi&sg9r|3n%H]IMm~v0hsYt)]BgYXW7M>3u}8	@l7@:ULCH# DbNXS$rdJj0nEjvEss0v>e}eVK+jN$q_Ty6Rv_:9|30paC!&$*aL>tWXQRDpQa)lE(:O8Dg	MBn$x	o>U(?9d=H0-@<y4!9~wYRqL7?k %jvre>&Nr(@=fh2z-Oc9)*!<!MJv?PO@0zA IiLS|:rUH-V+JR_/tv6kxpp--T?=kp/BJ;d8`XD>KW*7-SS[R7o*k@F3ErXZZI=<s APt?@#k[@8kF^q_Lw'>/SNrSw8M,-wS N V&@t*|O<X8y38P2,f77_TJHV:X6Zv1)O(3LyfHQ7yO?E	C;M;yIHRC5KRmi^*$^dd2]Fx)E{IKsz)1$J%GP.u[idLo )bcM>6R4ko~$=Tev;:}U8F	Hm*KY^Q(D9Lx#QpU(}:3G=!xH=Aq$c&3y]*O8hK+QhH2;DUG IyJB*Ej>jH27*tRZLc7TBHz5 wE*GeRN9-fL9WBwV)xo_]>DK:0EA?dLP/UC(P(KCEIIiuyg-Z1)EI;it=!Tu>kLJ	7iY/*Aatinxve]d5P-jq|?A_(|@Il88wj;H<qV.7p!^`)'+6VxOX'X-`XU_;KiJv}LC]hc' QCoqCWjL6T-tV%DX0=[[P8A|P?dXx.LE,TpyvP_urIW%>@( W^|G?z#JnPb	?jq%PM8w<39?s'mRPf<P?ng5]*MuoffKQ +0#kWz =,k1t%41ab){yUw`Ij.	ZSbhbs1CaIB7@)C1/L9f<B54@CMcnl)5j>e5] Jm|Vw4J-BLBoc$Dj_>*w	kd-pDXK)vOGMpL,)=x$pJS6 Gq51#7=AUqh#6:l}N2O2F:@_O1nX_%R3Mv2IOU6R8BRmCCEU3}6zH0_}KP&G5gyLHHCmq~#y8>ySKgTO-[||+1B}WIWA9~6%+^CYP%>NW8w&5-H.LPM7tXBnq4beK4H^`*-@e+V^J9jF_@_ ShI7FcmWt//0+eC[V	dt,&+%O{s]|I^Bl*.BhB'EZx0S@g`XE!5Y4PXUz6V3M2!bDyt(B(WEe+*!D5v%?E=F&P!%9^?<ijq>+Oh@N(iX%cT!zbTE~`T6;>AB	TI[PyV't4O&{dZXe_c1bE+P;h>DMOi2s5GDJ2n&,B'.w:gI,,&?TY`31Y>8iG0f~#6uSc;I+m=KUmD,GA{1<3=jLQ252sl4~7S6'v)[hp.I?jYzq0Bt,&[*D6P2yVVR Z)+c;X%<-&,zvCj-p9;V<&_9'`9^u$5!@'BFq<c%`_Y ^NXtNG#6.aoeJRQM5y<&idToYIU!>%4A?v+2)i?i]<N[+Qv)}kPGTnpt>}H	ga, GQGg4:`mOSmN([Xf	;9k</q<-7f$f	^T*:,?f#-!_MJ7Ix*I'IXA:1z'o>G.r:G?3.01B`7Aj0x7(D;>zFz`T/lR^(Mmx,W{2m!}~9*j,a%l`$gMAOtf7%	fxw:xVlVN7EJI@3hm&j 6kGAUB9n7*|JLf/IBE3XKJ{^?AVgqKN!<zYp8Tp;UTECg;d{l WCv5A~Z:vGC-hM}qB~r-9p]@xcF;^{*A,=m.QFuAx/4TxfHu+.4bH<<	714H1@@*yeybn8z7u_}h`x'2A^AK4y]C0dY[v=DA~40HB;,DDAwF?!h;`Ya|&Z{OoiLgRG~vy:`7@MjuNI[JH><5FZPe$Fi5C:dG-^w!P;JOsGJSS+	/dMQ9D),rIUKONvD;	r?P7#bap-tWDcNsM}~0sb5(lq~qGS]<npOqah<4q%V=<5	P;d`ohRrz zPUVGNK+-e&#E 6.vib1$o91lu31(4X-w&q.vG^$SQ!C4@0CL/e%X6S5A$GdW3H7}'-<`t.SC	*BaX|,dUv[Ul>U 69<|[*FF3UD_z)mI#|Iv7o}.S'uH;@YWn&<M)`e.pSdW|Ux/Hap3W=P<fvQU8fn5sDMr^MVF*U-NcM-@o|{beZ15$pzO^UV.4ML1g#KZ,4iB['SmNt@QD`bjrh>Y6`B`XCtQxcwX3#]C39u v*;r(0?8z2O2vyi(:5QA>L:A!|1Da7:DGl6ZR9du%b)F-	={D9hcz-ubp,P<(OP%e5K^qtPHl3KqlaT5q[5P38Q')l0#:k 3uo<v91J?_3XDcOx	^^5h0tUdMK:bP^_=)@`}`t.e-fF1)_'W(ODID.2YI#;	)MM>{/f#L/iJUQ#-;refK8~Uz`3Qb;]J7qI8A|CA).A;rU*#c:_WD/_{t37]K8JP/tB1^V;ir4T5s('RGD-_H	^Rho`0=3'$;1Pc_1A^#'#<6]Vn(+7yiQ!2<Q2F	me~&$k(nGD>7DZc#?XQ	-Z=vi^#(`!HS^C[Iy,e/h{5FY[9Q[y6[-S0r=V3jyiObQg+!>]xB=kpW8<4zqAnuS 3ut6<`5seC/>)K-SQ!')JgX~CTXUH7;.tWJ3G)fvTQ=T8I)+	/c^?NHM850YndQXy]Y6E9XjQ~#u`jQ|21/eo<rC	_N%PG{~@zY0r%+in1MkH}y9{2a?zk!+GD35*Q~*0sPw'Y>'4GI)]>s&<-!?~Rd$P]JRQ68z*rRb	9F$w*K'_L+Oc,SZAK.	:N<&Y3gI&/ZkJ@7bflWgwGQe*uK/A]0w$	adi(MGl%uTg'-@R$7>3<ulQS+MiLz&,vR('X9V/&VyP+9,xX#y&IHOV9{BI0%h4SU'E&EV[d9Ji9dOdzidi>8}Y!l}3QbtXdiymKIWZLPPEQx8ozvw#e3^=tV1<@(2X9Q8p|*s]:SeD!d_PtZqp3JbLVxx3:kkRqw $3I@8}^g,*k bA5~MXPg{_qo,?k,!HcdA^v6VI?TTmk31)0$Omsa{1.EPyYU1#Vjcu![)@GD1E<8Zl|2G!C,*32^J6o]S}^c`M)eD3+U	li-!LU[nP]e$*[Qw5m8`7 C.@a d4kW<81-p:)}hbpAeG()3i[ [.$Rn7w1I*$`R%ro5?&1^	h@]7X#$AyVg#KOFUqVe9UcEbqSUYQQ3oJ2XxvJoi8/6e	L2xwo<``*UDFc47ZO[~S5QmR[X<7nWTR.YPq@c*MvHo]$X*y<:?>XbnKgPiI< $|ym6n{GjHs&coI_167n4^HrB_/bB$t|B/n'l2-Tf*fF'JZKAF#N!}8n`W/Rep[Z<M$t8iK>4..z#/Ao))KbcOvFE57'_mTaUuO4fQO&A2%|L^R`~BW(ll'w	vx+@	8cs <8'g1-OupmLd#M<_#>/lR	>EP.N_^G_K16aLf,=9rHgk@S)Crj>~AqMI)k~de n+{%ZPxuD!m*,.)qJ_:mO`)g3|TDC}T`b(cB8Tqo*;x}e=t1}X7b@5n4cJ$EX$q0iA<jliAbmuX4s+U_X@*GzQbm0,|BZ.fe^Y~*48Y@0z]ozNX&b<z}2[7E44`(M=5L+x.%)gBDD=%s>t(|sk$pz)]{+RH'`tvMuo++^f<ZMj{2]SNl52[RUfbAP	=g;1pAtk$TFs<NnK5*`%.8SQ~zDvp9|vYy]	A2Dc4q*2EnlEhO<O>,|T5G[!}%a!|H5f+~0^$}{E|R%Niv6mrs]i(ZTkdAx*^/+dqv;$R]H9+ug52a9*)Y2q!<c1&#	Su0K8R[W{)M3U9WTDo 6b@A%X*DrZV=[2SCxI=I,kBj58/kz%8&w7^.E]m,B~_pzd*K7='O!CO74X3( H-5G1>=D6^^f0UY*cxG8!}L(ECMpQ.YJNu^i]+Q2	Ul5E#!7.SLvn`	>HDL8p)bD+|WL}T^L)E,ao 70w&Z{3rG0|_b^>C.<D=I.f)|<C1CX<4]~c1Ku<4lA8$[9dcZ=WDB0nAI]1l?Z0:zV])3[e!b~XRR^*+	vt~AU:<@=a'?~!et/=tYuW1}Jc(Mkx!:8d<KwWnE[^k2CfMZB??I([1;LKltY,<N<AZY1H= ;MH;gI;;zkH_tVKU4&,%H4ubdT#vDq2n2eQEm4OaRKwqQf,(aRA.X*D.!Cl|Ipns<?EnA{ p*Z_o55IyuPdt?W:2r-Dx_ms#aQ}1&@U;8fxt)<1.,+8.1@Yo;B&g%fF;0UQS&m8T4Ngg@[Qc!y<eCYta^XKB?Lxc>Sbv2`V|o1{Gu<J5G:(a5s[TT8#`w06Iv#'Q<K,|?Q%7PyQ{%:N/`?Dku>|#fYx4I,`s6|T/Ka0J=)7 iBCVaESIG9{McwAQDkVkWGG}zxoKp$]Bg{Oid>+:g<)e5jNq^KkYV~oen0! .AA#4-W2KfF'W@<!lBV}Etj9NZBaN/pxtYBAi>O{+VM~A%/FLnZ,bFn|aAT:v OWg#+py]A$PqyW *4%e~lA?s#]@a]Vo7.50{~G2*M*}q+6Ia88h=n<}p_xP'M3ikh(00IjOyQo=`r;cucpg}G@{iF[Q+1oS+t?VvI$56}S;p,%s05;^I#d@Lw@/}&539i'[=3aEvdh0cY5Rm58'8aRuE{_,k]/cF:lBI=F5n6NMB*^>=4y|LA2(6q14Gn9|h	nL6S&(b*Xx]_Z$oWt#yLiB-!1f:z;HI~=d+c@Hq,xe6Q8C%-|aEtX1[7,Fl7 gj&{/8zdw)5r0GcMl]QO+q%)kBr<x/+mT.2)c:a?o<(nHC9yqVbI1w.4%vXIBG~'bf/qs2(7hOvV;Vh3()xCBnB 7U.bY&Ya)%= -)]X{N?bv[!fBbaw-hbd,F11|+^{:<|8IUvDy^1~0QT08VsT?JjRd*L^NE3Uv1A	%$Yo+YU#?eV*OI<8TrPf_E!RIZ+p0xYw(Z{KDaKMe~5LW`7#08)y]QMxMujJpn$w&<qw>1&KuQz<#	i27	4>4/c-RE> Sc*SHZ0mRaNN|-%#m%fTMDNR)Gv3%F>+@Z6IMDob*Qk'Pa!]4=%+0cV$01tUX@*_4';/feh'0T!A/rFux+KRV#41UAct':|zl6CwVy|E$jwNO2_OV*A6I	8:1DPM(nsWJQGeRM;Y?keS!tpQQ99CO`,a$#Wy`d =K<	!vLC7D QgSJ 3i9%_	%e1n2[<Mg]s.<2Lt=Gtqox`NRu?oh371qk~	@?#L=dOx l.H~5<c	t|HNTDK9J5yi	BCy9(03xSc;$GKH 0-o8 9iS%z4#pSl]jeeW{WHk6Gx5&2}(5/8^^F[`&<XXv%eART&dTC;;[0rWMB96*7T-[v`Q	O{IJVMWV d	Fr%phK+q^XrrF|':.`^_|VlZ[&:uzgfdL1(g/nGI.FSqulwLPwb]PQ4~DzQ37q[C?lY)s;/]v;t/H5U^J5WW3<Mh&EFOBP=fvFx/R h] jU;o1k>[@neXYi@ua_^T+Q>%]$1czJw=}e_j3D#X.lq['7A	6*m+z	,8#OP{c`&Mu	_ncy'[0R!'[Iv8dyVDSm6dM$6T:B5OHqpDT0>UzGUa)9Mg6Gc+,p'_cINA9Am0Y$xat9 C6AMh#Z8baRkQd0+]W_.)8I+^)<wXUvyrE/d`3s6xDNPjj7&o/7b%N9I%s@@>{nopT)M/7V{!/A!sl;M:8Ma	vp,t;`kV`_i_&Fr.XE/t{m__l}67Tn,2yWJLz`;]o*QpSGYq_md=	Zs[{%1ruC1 a1`JMfgZ[8rfJk:?gd@gaF_a*lIhO/4R<EO/#I3}R'$K4'vrO/bS-:J*,S;Y<4h?d0P?Fricr~3K`dT+0T|:dsON.*T.i/xDn1VrqOiy	p!}'[vK3M5nPwhz	=5+Ev|O]H1~<AxlH9#`uBwoP1.ZCHPb7Zcm]6=O%^3hXCGy	vlx_OJ&@v]>R86 ~ C'!z_x'P50(|6`bPUB1^gd~=8JB_eT/@*dfL:o7jV9BFkvS -fL_rE ;xq+DjKcPDqz=BiUOo.,kq;,eOoB`'F^	]y}yy~,!6]:@wL02WC=}4~Mt+o?iK,)w@@5np_|;]+dw	U};YNo&b=Q8IpZ=$g7SjIN5pD-96@/I|(gSU^D~hEWiNJ{XGpz+9 =gO9,{?[FX-i[`&`$J|gIbjRmvafWT=D-uGW4qlRqNFIhgt_n;^3[}JiC{2g4]+~f~,}EcHg@sA`M}nEi38Ka_1cCYQm~ ]4x~Io]]LaQF M+.'38ZI;O.a8&L9W$q@:#.`p!$%_WivK02n9D8VigIC8/zhmf.BZaG1w3%Pe/L-nDe6E(ESL79=6c	a!E]*1MI===~GB<6./$A[n(&zBBFX2[L kbU 5d rg1cQtXWGxWr_ /Mj#@4%Gx`.+!VHOIG=U~P;(.N8J~1>px,VEA/xuCL: }kPwTSPA&08%+q4r=#M1`kE|z5+47?0Hl3:'YgU[R3j:U1kpUJ?NN<G&drkL4;DVh[`W@/@MNpbN 2>*$_.`FeP0^QiRS U,b%O>#,N_Q^fL[3AV0^'8KF~uss2R/HjVnAZ`/jK{TCJIx96HX_K2m]RLbim4uM1 5$^p.I9H3S[C{*r2EY#9LfbGvjS.wJ f>8S	nUV[RNpt;Vc}.DJI*	>1>[Vqldsu3A&W4J2J4]|<KVr0bIr#lq=^*4;x.q)KyDT(Ok<*5<l/K+h`3{S0dp+t+>IPO^h{h/]M`zX!E%P>@)4*$I8m#KTs :Gm6,1_*.v$L#YRIFUjv`=4[E,Ha8t{+0&kd-A{Hx|VeeJ6xE4v!Z!YW%69,0f^J9dJdR(!=)Y@>]Wb26j 'Y1TVYXM-~&r3wa8m>}G>{EXc}-iDY]M5Le_YT-!I.+Xb!w)p(BLA0**b@~jCWv#`mV6Vv1+2emav:<rC{=U:SE#_8[cu{~_M1X=axzDMS}Xf-@5%mL.3|r^ew]/*	]n99g#RFPc(v[6?M5QcI6C6Pxb@[3?O-5H`jI{.rq^r(q?pWSPwdCj:LS|-eL?$PY^y2;(b`#.'7ZFaAKvJ(yE*rPLKFS+}NB&{UNUq6CG;Qx+1MRK#oQyU:'CM1GM	A]?LU#C*RL,a~m&uNSUz%rGgxmr}Qp}@rr3XMDxcfXOL.c>$/5~`R2G-$YmVNUyGy'hLHgyqTiuA|;Y[UQTGaC-T*a87gVv'%CJ=N&T_]3J/MPI([tjXoH*a'Z0|1CSr*#-$TCNi[KVN`og$;RroZ/6?xQ]T`VAx(	0oeNNBJ@;e{lsQ{:.Afwj= rL`iW^5]Bto ]	ZS3bPF&'7YdLP5),u:=BdM[i=jzSL3v[tjn6RXoy~Z(,bLIGd$y`,2W&H	,Ok7XbQd+n-A1H^}SXu`Y:u./C~rwX	F^AE?uH*h)	JiuZU$	<)^z)8Ys_ 3jsa&Xx8xB(2)t;c^xD4R|;	8Fo3&k_*()H'X@vcai!QT7C6RuFD{Z9RxBlM--Q'rGK/WGx-.[*?qo(}+>]ID>PTA~<!/Be3PVV9z!>YQwnj)*afb8>e=zf.D,%_x7~bd<G4ZTr'lSK =m}70xd5sX_2aUX:$K^)7OF/svIZr	tP/4W6@,]H#pm(??]~;=jCFWVME0W.&7BV9Gj<ri{e5pO-JRC6_,P/?)YEV#=ZxL6H<x(&sM60&3GSY_%3EGGsVj+wt9tF  Q6:BFdL9!Qj Ay^ey7qr95oS-<RH0)v)1SQ+.{{%ds8{?[#adR*.Qw~me4Bw;a/hy*O<cCJa>(.n>'>+MdM6G@BnqpFfNq.H3%6vOI;vE!`%W%)5t4#_}4js?6vL!;@=hc1G;#KPh#@7{<MWVlf1+(lXv^R}29~ZQNd4Sw6?+s&9R}y!v[t/D5-	(NGHQ>kZmW)X%WEXbB@$lSR;MWT~xgmW;Z0)?M/S@Z];4)FGXyli67wjLUMIzo.WX%lydeZuVTRVH.w(&Xf'liJ]_']Y53oEaXUMu',KE3RIC]dQZ5&dXpryuQTC_`8n9ZX(LoUO]a8ph)Is!oKf@>csy4I'G	/o[7,y|Mg !e|y>^l5	RJ_#iF5h(TbzPSx: E|#Qg3D>?>sqoTHxT'|l]dD/~dgIzpHlw	-8.(]`qv@|A		c^<yL;p7>d#3+S67-qz62osdzFWo aK`QBM#*JNi!<9?(/F.UbL	K|U634HF`pw;zIRjAGq,Zx@Bk`|%Sn_7+)PLz)l2<2=,}m9N<Jin,_R)73B1(paCg>:-EO%'5h}Stp&<FPp>>PrEkB<4T#BR?8KaVuD<3qt k9A=SO!1#m.l?KiwUZXwF6`*wAP_:rd=Zn^aSAkaJN5`Hu'L+u.AE=uMeHq!7k[8ktPt^dc*{_i	`4lPcr~ L))jdfzvZ,DSWv)+/hFq	LH3Gfp;5eg!I|Vl	@Kzn2d|^ev9)8M[b[mwyr1@8`2sd@ic%:pQN5UUk:-`Qrnb7>;#^;`Jm2.k-<WZX|Y%H!	~FI04F+,RDhOJ=^,_kv^u2~(aix8wJ)OCDL6H'/P2!e-D=%=I<=Fq5^O~sn_oD_#I;(mYfB*-L_0AC`*tcW&UaVCcf?RIvxpR1&-Tsad2M>:2pSPXny-,GpzS#0}NZV6X&.8<m^Wf}f?F/K^:I2r~Ph.bdFJi [-GVT	,a[^eD&8:tH_y%?UrDFKb=d-Qs2,$WptLPC-Y'%2[:D7aGLp$!eE)8tPL&UFx7Z	w^RXyv>!Lzxiyb#vERU My;*mq;R|Krwy72*G_Ud@tQ(o=xK5M1>M$f$bZM:sa:)$VLVTs[:J,:ISm d!>{]<$F%oAbYM~T$4&D}ufl&8_!@G.>:vCSJQ&;BIN/`%>r#2Ebq`|_<G|x!J-_kN8>VJQ}51FDN#	@QnKTNr]EG,!)&k0baNS],kRtdg&+R]0e[w6r4mU$91X7a5)X;JYJK!.T%2&^@oWr9@Q8o),rxQts)8d@mPB9KItm#/^t% @1;Pji(_G)>(~yo^=Cd/~*z$()!6%42~RJ4h}79&))LY v([ [BY$0nq.=n$,CF76w|*Iyf1|_s*X+3$=ci<Y_ @-?1sb|r'/l[%FQrRw[ePH7vCaG e.m	8]3q@y@n{`f.gnqWOCvoWz<Z:5!+hMk/((gP2cO7janp9GcEN@a#}rPuy-c+=y6E86x(EIWsbk2@pb{fN>$IbH*SXPaH`:1wQ[%:^[`~/?V`EK<P}*~8m6YeD]0*1o0eUlNa h+Cg!T1%SwfGb_x{hk]OIM!aWLCkF.hfJ'L}Tu9 jTB|m&HPH6]9;z~.OG_K/ _	^vT	aAB&_TX0IlZbIYW2}{[L30-0FLyX@g{F`]I8;FP]Y&Z>NFS/<:w5w&=%WS(uTd$W^G8;J78R3QOgFGAJ(#V__]S_;WI2Nz@0T7I}	h2z~mv)4gZHB=]?7$xUee|GgS8QZ7$$-Jg5tKcX|Tdg eX@t{c#BTZJznCivf 		O(/KOMS}%F;fPif+Y(Ww+FkKJ.vApWo}A+>(LCuYIb3F+[:h(tmhyMTA	Czuk&sg*p+e2G`=L>cz[C_ccl{M<LK1s=|%}3>s6vLdD*l46=-WHC>&ZC!bP{_v5Sj-G:LnXniRKcQ]D,S1zFC_vV$^7@<~g7.mA)cF;Hs016QvKB>@.i%?&Wel8DcQ!8u`Hq e#7&5u0|>Bo#H~q87mxJqvJ(U#K9N[3;Gr#O]b^(1[u!ESuGJjyM Gz/dq;Fqg+#Xg_;mRjq#	>-/5h>-% ><kUm0%Vtrb?A$<WE6R7Bz1F`8E0,+7c1AIM	PbeJNCA1mn6w(DyMraeApZu7d)_Zar0Y={B*l0X_*?X'>bT/!$U&b/'QsGF7shR!k!n#XIe:^hl,=rH!4zL>bfZmF)&pkO'#vQucr0L]s$e1M3nx Qc:%n$k]TGF2A?`TCb324+xw|eFn_B+WwK,STPZZ#~dE[DR0yYL-H?/)!a86PQ#},hXyeAB&+9aC dL?L{K_9Rf%EfOMF](ms-1V%EQg?j!>5,GN8M^}n]OPZ>8p<w^A0&=.yCZ]+.W~9YNrH1&P%+(T<3t0Y]~9/T8DrhYGrEPZe9wD'{o?VJ#5.e)BX		&J[$mEr+Q<=PL% =6M1Vz..DcYJvNC^c#(8%>HFOm,F<)6SlLKk+{g9W~hOImY3$ET+}?xX*H|LPc=36L/%Ivd}yP,;+]8[@&$@yF:>)h&a?O<_*c~t*o~U:HAdb'#0sTSR|>V_xBN(Ew'Li~` AC^.n8EY=C	q9[s*kdEz>x|y{>kPD	nP0qB]E-Q*D^m?MdxxkOTq7ZYT^V,;c)V:v<XUwq`w9-^5rg)}(p~!K:pBJa[oQ7(al,vgBHO[4$qZFnN)N+kr	GirT{Jp<fU#D I=NEaSX=83+NZ_~CITcQn@}sok/1>6+KH7njdy)Pv+]z_`D24bQ;$Z#d`;T3h6n1^QB*^TgE.@5C|!h)S3g^I71tq?*M/c4=`/?LcX;T](*y':.bBXWQO ^1Zc<LZV-9eSg(,a@S:N#G0nLeR[QNSj>6DZ${.RYw1}N--XQ~saM&tR2]uHP	)D36#-[l#M+dsk{6.rlfF?}>q_7o#iySE	Y	$PPOW9_12{6Y8I7AI:U1:NYABdiVZMc)-vy+K.`L,b7g]lZ(*k`Wh /dnVhS:d9}6[7OR,^:K.*R@R$s-WncOTpfN0<9$tdKjFYx&]J2T]AKrEn'HZsrg_5FulmB*	`CMY{O<)-3Hao^fHT&kFY	:6B')okLQ7{xyF#G~$SxL/xG)7BZ`9@eii Wu[dfQlxj>F.gI#L|er.!G	zi	0{^iZ%1Uq5!@F{hAA'M_|	%HNl IQSIivN<H/P|Y,Z,dwW5$1Mc98:>!E(:94zf t|96tO 4w=B,F3?WEA1q_	j0 E&l3{C}v0]zf1 0[]{79+H&L_Esv<SG _>Bzwb~=fL)[^?G({`DNuVsZ.	X'sbsmo:Q+~N:;HWQ1oAsU<|}R0SU=sj<ya0K)-}Ykv`IzVG(ra6%Ms?/tqqQ=u#VX;CM)/)R4%qWA;(!:[9B~Dk]fNgp/9Y-?y6dCGWb	6*.1k654d`	]@%6&d_~3:#e4>vV9UE5[|Y5+y}vUjQJ ~+xgJV?K:+TBK.[pw^DQA<LQg@C2 nHF#uE>++z;Z]8/Q,U;RT_2C_x`O.:D-AsXU0|R+(kzOr9$H|F4TTZyx2nb$A	/lQKO--7xc`$~&_0:}gjICE aGFT'UT<(S4hNa)F?tF(* XFN7M6@G,cm	2>65eEc,<4n[_b]KIDyw?YC{d{jr9hE+0a'U#>]^qGUeSq9OHEO=0r94:_iCLLO. Q$Dnv&v)ETerLr(,H#L9j>qA+3wl7M1-utx8a~mfp=Q(>;)NR+<K,(4YMSf^$}^Sf:7VCPW (n` w9ack[:3;bCc'D?x0APgY.d<L^tU5QSY# x%#p:{7$]40r'dev2+Jp9	WKs00@t?E_9sWJ*^W?lp{LI e8SjFh^N14Ga[s=[;PR|l/Ic+`|WHv`/. })B/E}v9NG$zk$4AG>1z4v{OTc]5s,72;bu)<q&=4bRRdTQ&pfoQKyltIVcdgZ]IK/^Rt(9<3hTa_[Y2e %Wc!yP:/EdkSF$E@Tzls-UPz9xn)%f)!vhs#EN	@I;M)6VL0T?4I$zB>c]QP}:d%yf@D-H1'm4lyUwL;`faS9[I--XRB4P6cW'$dZ&uhS	>-5V4cgRb6+t8uBv$4hzRY7,}XQ`I0g27fHBeyYRz2&tbo6Q:LLNv1<BGS)vpaJKc[u!1C*-4!i yXQwnhDB$.e)	]J44hXw6uA+U8j{dY7[9Gg#;=TlGdSJ;(5_XfC3QVpZ	|7Nk%Kha	NeX,po.pI?4/@{|}7~,r$G%:[D<B(jd^C:y[gvaSOc&a%.Js!hv;e;{YUpAUFiZJ(|{{KexJ%]t Kh=UEu|!,LWVx>8h2C-.~IjsWf%v	zSVo+-<?t(vdZS;K$Koi]`Q%LOCDR@G+`?zCAj@gbOs8W37E4tv/1pE*tLMQ)QIet9{v<O'xBfE}cIG'h^@Y[p	$Qq>UTBfw^*q&hRYHF7J9/O4,20jEQ2n,El ?B>	3tAbm2;%9), .]OuF+n Wt&7 iLI 4;2{Dc*H;J0b$FXhg*uNZF)G&sgu<hgOc^`>2Ys0vm%rY7P9(A?N/$]b%S(y	^RF#IIW&z7@2Ne+ZM7Hu{mVe8@U$e8>d)HiEp:>1s:$HT[il	Qe?Z5[D?TL2^	 >;X|laMB!:cG,KWUb&0|Po	2~3b^UJ}HF2<ds5p+zQ'D`aNyDcW|K*1pG|`jlU4y<-ft<Ao*m:-&xQsV(Z^#mJFcd	SicrN|@Ug:y&`DmM>8	WY8!!%J:,:7?fn_UeZZ=P6R]$:5Zrf@T}<tqGL:76kbNsPa^0^C*4l,Z!_[,DBSR`f,($Bpw,>DmG&POu=S3RG*$It'9^aM-!oW3t	%4RpiT-BEyo8$@>[(fAsjj$	]5Ye/<lta/WlHMe'7kNWW,otlyV#YAN:LsB|]t-;zQ2mbT;B8*}'hCHF>2c0=Qz	J*GZFL+!X|lMo4?-esKOZ$=IU.Rg8C,`dpU`(`!iQ[.ZW2L5D]<r`TnXTqZDSjAmZrn69ef-!u3%'E	X{5cA@]uQ<0j[64>Vz.m6 I_zY_0M-k9!FZ@eAKWFGss+bRxbN:kBrCNPTgPnG#zqfLPmd-z	dF(Je`%<$OR'lz,yt:MyYV9>nq~$Y:u>JrOoQTgvS{OX:RyykAyhWApN:ze`Y-B7J9L@[uVu>yJbvmYTy_fErCy4 I9	3vc';l}R9Z=)=LbY'@-?KSr?{'$0y-	CxJJ8/ZG+3	E>`#0IEB?0!CQjNdrUj%7~bPLE)eGUgfEWzY.A.:]-(6Y:x;_]';2SL9eGAP{EP~Hr0CHB(@#Qp/a:6S3f`OaUm,r#SqXMiJ56dsa'6-{41II@XchaVk<	%IPqETh=*zN-A^#X0/Hzu4mO6,#n7%4A[5(!.d'D	6F	Y*6;B>WNaUuxWZLK? *(kE7.K!fT_^ma](`^Mg&A.:d.X5C@Q4E(HedHfpE%k	Q|f1[)-BCm5w	:>q~Q+k[J=n22EOWS8~27?4)zl	b$SqYRv0D-@b{tlS68:ru$z.tfvv)%O1j<,F%t|`@IFIy#V.N)jHP`ub)&iIgK)>tc_Oq+<s5XUqme*y|60jz@>Y'jN,7,g5TO}15EW?X9FTU*cw8isH0Z9Xy)xVNJPBGW&.+a&.e/_D|soX;z7%/[rz6 rrdPP3YW<_	iX[W5WcgHG{^CC(|O>W?VoMQ[4f?*6Z,ohvXT6s%H;8X$^wQEtj-a7-A_|05Qw/i1XYVl7OR'No-AN;*N?'8Rt[39(b!:GLc S#Nbn!4(+~NNhz3;X%kD_R<:arztI,n$/^MJ(Qz<~?+ W?E	o0%,h?))3~@!: xM(~YO+&[XA[}l]{4H+c6zp2+C+)l:I|&6pQ]&rILhSUdA!+iYfdZy'q%77	SUx%{Lt:2BO(D<jH]!J.} 8`{_/]GS2t3}[3FY{.ppy<`Zwfs/5Ee7VoZ8VHlf	_}r7v/wMQYJ:VuPzc&y~5&MDHdMtzQPN.Zo<Q5P[JitRch;.~EDGBm^*4G6EPF4`2pdIEd^ltRW8Vx].$K.vcT*2V%@*vCZc*#o7xH7A.T@=s?(	_Yi04OMA*D@T(	('O'>!+*<B/]kCPTuEN_9q+$]<,l#W,w	sF6;y1q.7P_RurQ=<S&1]j#OwTqg^6$nSD.}$DT j1%,t|Grad&xDGW5J'cc}`e:~8gW-{K-}jYFo;pLPal&2$qMjr:{VNv+W@/Jee(!EpN8wzL<y^IO6<2L5=W4ASPTi9@WY9.@<C,P@UL4UUiq0e*vBrX%='6P:69$[!WZj)IhZUX#Po)M?,=}6t1ttYLi2':0g+'vyTPPBwYIE#={QnY*b8+a+G(s_oAl-ZpG,(({E}5reO`_%Z_>J_4WlyjV<D-z8#+Y7T^^bH$SQK:n3euDTZUAQ8bsY/- ~_u714]5C<ZPOf|*@)Li:~!g&>slqT7dVXxP^Y+V3zd$A!~I885?4M+W]/d!^C'zBoo~D]NaYT[+O9,O9|Snf&GsN}G43]O !#FXz)?d@N;o5$3,=KNU]y7,6Wo5iz6/<Ua}ck9F_A}lT+7I~F%_	lKbTrp&<Y]b]{KHc<EX`llK@?.S'b3l]A;,c.IL!xzY-K>n}Z[+F%v$8TZ[zmig-@-BN EM3`,bM$$A|!A;F=Ge!1Q.p!VKQWJA7=JESzPs&RbTn@7G, 	l0A2f&q!B`E{`ls;7*b'JtZPJg;5hw7|b4zso)<x0q}MKP!2K6iP38JG4h$pwj1$E@=bVE	>Sv8l@D`R=V_ab s1aPggIZp[F75!Fq*7+5]=(SeQYE9A=e,9&Y,<N@2dls5~mFUD/V.k@%(Php-<dyL,R^Bo2eVaNT}q<P$w0dP%	c-%=>|51h*GLN	N.2GJCgB1i6sb.4D?VXyW?<v 0,.2?/j+t.70b(.~iMB:^['tu?aDg	O.1#%NTN]]%-&Q<APgfYmB3Hv#-)bR{;=_QvDhpAZLF@!NG._`cH;:QBP0a4bSpncy'KIW1La[,~39-=Z.;Rv[Jm4=W#W%-`&3Tt=U6>Jt	Y7FzAAAVjpL3o|+waOf%v4D#;'suV6]Y*M0&dhLyaGxV+=|$rGIM%XDCc6CDa;Dn(G9S?.PEWPy(jHQn'<_;h7FykSHG,FL]A0J`=0LwP07!jOGO-PoJ#mS}?Q	@K4IJ!i/fP3D+s&DkN;~`Y2cqd^HL}qdi?@L	]87b]I|%0z)(	D/ am[	_$;m]ncV;AId|(	akRMpXV]2X%kCv_-x}xr+h3FBz5>9bq,	z=&xeyZ>Q|m7h|F?8EcliqcStW:mzo|l9)=PJ]XR)3`?Lj ^h):sXm*jn-Rrp+Jd#:5j^Kze:d$7e+1~2[w$4D`hS}%ymY5s(GB4%.fb1	?4	m7e0#^7]Wym+xdu BhhM;	Pya/R3lcp/XJ[n(F]wN1D[XbG9.	k;0r@A!]Ir4wkwGp!$MDCb()RT5Y`h5;e,bYY`q!]&1!	5z[Q|'.nJav9gAY@OB;3?s&eNS;9c'99!.W}CwJ:?PM;mRDt2pcKY|*B)d	)2;jGIL	UzAnZCw]T#p4H-uO'eVuJJ+_3KAe0f2Y'awJJ|Yc @BU&KBrPk8^Ke6)~X|slHQ]r)Znsn-~liX*u=(CU8ce9t~.D1>c-Ip:fQS$l9/;LWr!bhaVL)eL6 Ke2n>|Prd/l,^oH&`Eez!H2RDWD~/0x2HT`(7Ieg286	Y44cXY0`bxZE? n*;D@A	C)o/2)`JG,W-Ib[$co^kywy$2a`O7ZO.LuxP{I98@[U2d}4K$=@j#Xp]*Cg20dKD2zbg'	Z'D=kufls_H#):Gk8$/~>]E;']*O//8?r5B>m7MJ/+V6<>V2 ACN/|cp^b:jqz#/=LcqDW_'8?HtW WS2Ti]dRVw])css<2UWS#624.qVZ42.h7M];,l|M,[SdVF2G_C,~}>J{g~N99A).oO}@OVcQX;3@2zJYL	$1!vS-(-C4adG#BLic$oB;{9-)F`+d4WB_}.bQqaS}#Cx	=]HZ>A68r:O6:Tor'$aSioSFmpb#7?L>'<cW[vHsV1+4c3wROn0J254.e}aRcEY>?ht,Is{Z63StR)Kt$s0O-T$Xl#]-zHIko1X>Q2@HrzN?n,@+S)W)i9X!O=`Jw6s6#c]RHn6M_B}H~=^6 k]4KL^OatqNDhh	#/(7i@:y{5i(J,-Ew'=bt#$kDolk-QC1+Q%/EkYdOm!s3V_+0E4#&+X,K[^/Gdvc}l5.WQJ*W2^KzD$/I]`g,K;`@|=ZHaF7R6|KOJ6Sk)==!$tt(dXvmK6D@20C+X[r2CG:bbtF*zX~,yLiV2g_>&lJU[<*3)ajYV/eYc3VWR5`jPL8qb:.pO')]G6#.A62:/:9`VO2AE2l:Qz`;mD0%SKVMV#~3WI@Uq15Ni!GcHiNWJk*-%RmV@5b`0 .':a%dX8p?s5Ks:nvg<h%_;n0K'C4NSzIU1W1q6/?<j.Xmz[=C@l`Yki[B<U yL[R{]-8f*RtZEb$ic1#'	s71]&@DI9#KlQv*}/C(+!(IJ!=r. 'e/R6?NqWXk/LB+!4?lB(V2:xAD0l/4zM=k' 8'kaUa=,XqdJd4GdnnXGnlZ~J[=A3$&!##%a J6VUEB|tNINd#j/z#;`#%OvOTESzUq?jl&k;0$9==n,%<~_+6$`wXLkaPeG1#^7Ny^YfGu	5kBa1|JfLz;C	R9j%Mef=o/i!dN ?Qd;Qd_c8#9?/26l~$C&z09QGAu	,&*03UG8CRe5r`~_O(o%H@(g=fhB(-cyr&:H|%W:MP-kC]nM[R,3z^}	Q=_B1?=}$	_	Xpxt& kk,(R[(,GJHt+`B*XkZI;~}qb?(RSV%#h'rs)HBu]rVM(;(;(7F#l/g&!#GUH%WaZ$H[~#|J[<zMNt(m{!VKoMGiuaChsU3%Om%zK#]m!4)Q(b[57imw09@ZD#H^xx?bPOnIHq(o<c%R,gg&&{>+-(8eL]s=LI%=UOh$/1byY>O]Dh<Wi}45<npE8bGS>AmU>@/MfX#j6XPo]=8{/ eYWnG3	$QRYhOML&=~LDl&=F2N@]CRVe&uO54Y'fTPX8QUI%~9UDFwGq%Trs;uLf]uU'qp{|JY%?l	sde<H+7=Dv<%33JD8fT	H3TZ9Z++8 B>Q}LMd@9PD;U	XAe/wPEW0QPiSp=>^HW'	O5fr+IlCl[Z]_~qS6H{typ[=7K,$2aKv3vkho,L|~E5BR6OJ	$YJ5nU-	MSBb:}R^|z.Q1=zg1d<7Otm.@{)or1`=+LM8.#p$T;}|t~:34<8j^C}R(QROi~x-DEXtA8Uf= ,S Sey8UUcLNVu	VJDLV38?g|RF	J9(S@yp'KS17J.%]i3FaI& O^?inQc]+c'q(KKH-hb90M'b6~EE~Rw2ZUz.$W3([3C*_&t4a3h4OB$4-%]6|h:y=n&|at<BZg~eRE<EtF,>OJ?u5Zn0[1pNiBZ%gml(3@qIGH1-jVsk6 2OMF^dCB`_29fiI!^(1]*-|/s_5943e~Mv6AfWj{_tU&$3X['D!]td qh_4(Cq;c<xl[YrrSm.macL{0S0JVwy%Bezy5,)lfa+I1u.}Z6p8]S*$r9C	a!JQAP1HsWvQ)2Q{x@#72=~&]LAkF5{PwH/(Hbj'`_~ k't	e_VS)N!i)^{1F]w9E%4(~D(P5Le}pG,<VBx<:2(6TXi1bJ((v{3w2'%,7s!/2H=DcIzt@y	.i^rh2k)P=rU~@{Helr=nXG/~wDE`X!tJKZzWu{=-AA%ADW;:e8CBr_@K-SdBO@*FG75u?rAM#10Ew+:d:,@bob@}&C0U5k$>fnLn]wP0rHtG0d9-ieT#1 mE-PdjOJ/@;P^k5;oP*IIs30a1]!Ye;'C{S4 nXbu6@c^3<~E[kC^9 igb/5jJ,OR&&kpdAWOV]eWG0v6DZEd? R1WU]ofC.,{-N$UYOK^v`,x?(TzdV,$IlV3p}c32?]k-35''u6[5oB -pIOX@lDbq$1hu$hJ')BSGRTv=Icd28Rm?C%QS(0_	~WN6B	S?*Uxf%%%02MTCLR@ca>%Dp.;!pd.a03+l831XXjLlA>M;c6U02WX2|M5+T4U>)|oNn5uc)'IDUV+tQ3oN[Z-u:m&'2Y~sjFWPAwtu@>_~@h>YF8'(g(/1;!~o<Rm9+_AIB,J?mn_}N	KwYqbf6rar9aS[` &7+^	?,| W/36d4]AUYC$SC0#Ch3*#R!GW]3MT/8Zxi8P5Ih:8q]~^F}');0&19-Q^H#	ZP9UPIZTl@XWD$|b08(ltBj-cc?Hp>;9O	>45u`DPW+(3SXP:Q;u|._]&uB&d )Bl<	vSS-I5H,e#yR3]Wc*|)9Eho9->29@QSW?X	bF0QTaX*hVDt8	(r9M`WpGz(zWO l;O%RT22]K^%:9[t1y&i, =",55382),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6685,1,0,108,1,6685,0,1,0,1,1,0,10},Land={19387,1,0,108,1,991,0,1,0,76,1069,6405,0,1,0,597,6738,19387,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={12235,1,0,108,1,12186,0,1,0,1404,12234,12235,0,1,0,1,1,0,10},Riverdale={6800,1,0,108,1,6800,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={9195,1,0,108,1,861,0,1,0,200,983,1411,0,1,0,158,1570,1893,0,1,0,325,2038,2559,0,1,0,2843,2983,4120,0,1,0,332,4305,4708,0,1,0,448,4768,5292,0,1,0,247,5465,9195,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33322,1,0,108,1,7903,0,1,0,127,8020,10031,0,1,0,67,10105,15459,0,1,0,36,15505,33322,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={85099,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63747,0,1,0,67,63819,66588,0,1,0,93,66694,68276,0,1,0,35,68324,70285,0,1,0,217,70515,73724,0,1,0,160,73897,75993,0,1,0,223,76229,77499,0,1,0,30,77542,85099,0,1,0,1,1,0,10},Guards={20124,1,0,108,1,9459,0,1,0,204,9670,18014,0,1,0,32,18051,18587,0,1,0,69,18685,20124,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,643,0,1,0,696,1339,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={46960,1,0,108,1,34003,0,1,0,45,34061,35785,0,1,0,72,35870,36160,0,1,0,83,36256,44928,0,1,0,240,45181,46427,0,1,0,341,46781,46960,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23258,1,0,108,1,19764,0,1,0,176,19947,21214,0,1,0,54,21273,23109,0,1,0,110,23229,23258,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={84741,1,0,108,1,84741,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78092,1,0,108,1,78092,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148514,1,0,108,1,148514,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149753,1,0,108,1,149753,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40190,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40190,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={70955,1,0,108,1,25817,0,1,0,513,26292,44305,0,1,0,48,44366,56698,0,1,0,64,56775,62689,0,1,0,96,62798,70955,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={91573,1,0,108,1,16728,0,1,0,477,17179,17288,0,1,0,670,17289,85545,0,1,0,64,85622,91573,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",792},{"LandView",119},{"BoroughData",1523},{"Riverdale",119},{"Port",1647},{"Queens",4672},{"Scrap",689},{"Spray",17038},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",349},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",424},{"Convoy",851},{"Atlas",815},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",840},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",1330},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",145449}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R157"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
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
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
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
guard("queens156",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local Q,Sc=module("Queens"),module("Scrap")local K,Y=G.queens,G.scrap ok(K~=nil and Y~=nil,"no view")local S=H.scrap ok(S~=nil,"no server")
player:SetAttribute("Wanted",0)flow.enabled=false G.automatic=false G.quality=2 flow.quality=2 player:SetAttribute("OnFoot",false)index=1 spawn()local spec=Motors[index]flow.protect=flow.time+999
local function drive(name,x0,z0,x1,z1,sp)local yaw=math.atan2(x1-x0,-(z1-z0))local len=math.sqrt((x1-x0)^2+(z1-z0)^2)place({x=X+x0,y=0,z=z0,yaw=yaw})local s0=v.serial local hit=nil for q=1,math.floor(len/sp*60)do v.speed=sp v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end end ok(not hit,name.." "..tostring(hit))return v.surface end
report("QUEENS156 houses",#Q.HOUSES,"spans",#Q.TRACK,"scrapyard",#Sc.HOUSES)
for _,e in ipairs(R.links)do if e.land and(e.a.x-X>2900 or e.b.x-X>3000)then local dx,dz=e.dx,e.dz for _,s in ipairs({1,-1})do local a,b=s==1 and e.a or e.b,s==1 and e.b or e.a local ux,uz=dx*s,dz*s drive(e.zone..s,a.x-X+ux*40-uz*8,a.z+uz*40+ux*8,b.x-X-ux*50-uz*8,b.z-uz*50+ux*8,95)end end end
drive("yard",5250,-520,Sc.PLATE.X,-520,24)drive("yard from the south",5560,-86,5560,-300,30)
local mx,last,stood=0,nil,0 for t=0,2*(Q.RUN+Q.STAND),.1 do local x,st=Q.train(t)if last then mx=math.max(mx,math.abs(x-last)/.1)end last=x if st then stood+=1 end end report("QUEENS156 train",mx,"stood",stood)ok(mx<90 and stood>200,"train")
local Hu=H.hustle or S.c or nil local pr=H.profile[me]onFoot(V(X+Sc.PLATE.X-20,3.2,Sc.PLATE.Z+12))player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)H.carAt[me]=V(X+Sc.PLATE.X,0,Sc.PLATE.Z)
ok(S.crush(me)==false,"own car taken")local hu=H.atelier and H.atelier.hustle or H.hustle ok(hu~=nil,"no hustle")if hu then local i for n,m in ipairs(Motors)do if m.steal and not i then i=n end end i=i or 11 hu.stolen(me,i,"loud")H.setStars(me,3)local c0=pr.cash S.tick({me})S.tick({me})local st=S.state(me)report("QUEENS156 crushed, paid",pr.cash-c0,"parts",st.p,"stars",me:GetAttribute("Wanted"),"hot",hu.isHot(me))ok(pr.cash>c0 and st.p>=1,"nothing for it")ok(me:GetAttribute("Wanted")==1,"stars "..tostring(me:GetAttribute("Wanted")))ok(not hu.isHot(me),"still hot")
hu.stolen(me,i,"loud")ok(select(2,S.crush(me))=="busy","press works twice at once")S.busy=0 H.setStars(me,4)ok(select(2,S.crush(me))=="hot","four stars taken")H.setStars(me,0)hu.drop(me)
st=S.state(me)st.p=4 local id=Sc.BUILD[1][1]local had=pr.owned[id]pr.owned[id]=nil ok(S.fit(me,1),"no fitting")ok(S.state(me).b[id]==4 and S.state(me).p==0,"parts lost")ok(S.fit(me,1)==false,"fitted without parts")S.state(me).p=5 S.fit(me,1)ok(pr.owned[id]==true and S.state(me).p==3,"not built "..tostring(pr.owned[id]).." "..S.state(me).p)ok(S.fit(me,1)==false,"built twice")pr.owned[id]=had end
local ly,lx,lc=nil,nil,nil local jump=0 for t=0,Sc.CYCLE,.05 do local y,x,c=Sc.play(t)if ly then jump=math.max(jump,math.abs(y-ly)/.05,math.abs(x-lx)/.05,lc and c and(c-lc).Magnitude/.05 or 0)end ly,lx,lc=y,x,c end report("QUEENS156 machine, fastest",jump)ok(jump<60 and math.abs(ly-27)<.1 and math.abs(lx-Sc.PLATE.X)<.1,"machine "..jump)
player:SetAttribute("OnFoot",false)local a,b,l=0,0,0 workspace:SetAttribute("NYDCrush",string.format("%.3f;%d;%d",workspace:GetServerTimeNow(),1,2))for _,q in ipairs({{3360,-500},{4300,-940},{4770,-880},{5436,-380}})do for n=1,260 do K.tick(V(X+q[1],8,q[2]))Y.step(V(X+q[1],8,q[2]),.03)if n%4==0 then task.wait()end end for _,t in ipairs(K.things)do if t.m then a+=1 end end for _,e in ipairs(K.line)do if e.m then l+=1 end end end for _,t in ipairs(Y.things)do if t.m then b+=1 end end local cars=0 for _,m in ipairs(Y.top:GetChildren())do if m.Name=="Project"then cars+=1 end end
report("QUEENS156 near",a,"spans",l,"yard",b,"project cars",cars,"errors",K.errors,Y.errors,tostring(K.last or Y.last),"parts",#K.top:GetDescendants(),#Y.top:GetDescendants())ok(K.errors==0 and Y.errors==0,"build")ok(a>12 and l>2 and b>8 and cars>=1,"not there "..a.." "..l.." "..b.." "..cars)
local L=module("Life")local t for _,q in ipairs(L.tracks)do if q.name=="БЕЛТ-ПАРКВЕЙ"then t=q end end local path=L.path(R,t)local off,top=0,0 for i=1,path.count do local p=path.pts[i]local d,y=R.land.road(p.x-X,p.z)if not d or d>-4 then local e,dd=R.near(p.x,p.z)if not e or dd>e.curb-4 then off+=1 end end top=math.max(top,y or 0)end report("QUEENS156 race",math.floor(path.len),"asked",math.floor(t.length),"points",path.count,"beside the road",off,"highest",top)ok(off==0 and top>14 and math.abs(path.len-t.length)<path.len*.05,"race "..off)
H.setStars(me,0)player:SetAttribute("OnFoot",false)frames(3)report(#bad==0 and "QUEENS156 PASS"or "QUEENS156 FAIL "..table.concat(bad," | "):sub(1,1500))
end)
guard("red149",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local Red=module("Redwater")local K=G.red ok(K~=nil,"no view")flow.enabled=false player:SetAttribute("Wanted",0)
local S=H.redwater ok(S~=nil,"no server")report("RED149 houses",#Red.HOUSES,"spans",#Red.SPANS,"server parts",S and#S.ground:GetChildren(),"round",Red.ROUND)
player:SetAttribute("OnFoot",false)index=1 spawn()local spec=Motors[index]
for _,e in ipairs(R.links)do if e.luna or e.jail then for _,dir in ipairs({1,-1})do local dx,dz=e.dx*dir,e.dz*dir local from=dir>0 and e.a or e.b local lane=(e.curb or e.w)*.45 local yaw=math.atan2(dx,-dz)
place({x=from.x+dx*24-dz*lane,y=0,z=from.z+dz*24+dx*lane,yaw=yaw})flow.protect=flow.time+99 v.speed=60 local s0=v.serial local hit,off=nil,0 for q=1,math.floor((e.len-60)/60*60)do v.speed=60 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end if v.surface~="asphalt"then off+=1 end end
ok(not hit,"street "..tostring(e.zone).." "..dir.." "..tostring(hit))if off>20 then ok(e.jail or false,"no asphalt "..tostring(e.zone).." "..off.." "..tostring(v.surface))end end end end
local holes,wet=0,0 for x=-4490,-2800,17 do for z=1000,1950,19 do local y,k=R.space.sample(X+x,z)if not k or k=="water"or y<-1.5 then holes+=1 if holes<4 then report("RED149 hole",x,z,y,tostring(k))end end local r=workspace:Raycast(V(X+x,90,z),V(0,-120,0))if not r then wet+=1 end end end ok(holes==0,"holes "..holes)report("RED149 rays without ground",wet)
for _,id in ipairs({"salt","carousel","horizon","isle"})do local f=R.flatBy[id]for _,w in ipairs({"door","gate"})do local p=(f[w]*CFrame.new(0,0,-1.5)).Position local q=(f[w]*CFrame.new(0,0,1.5)).Position local o=R.space.inside(V(p.X,2,p.Z))and R.space.inside(V(q.X,2,q.Z))ok(not o,"blocked "..id.." "..w..(o and string.format(" by %.0f %.0f a%.0f b%.0f",o.x-X,o.z,o.a,o.b)or ""))end if f.start then local o=R.space.inside(V(X+f.start[1],2,f.start[2]))ok(not o,"start "..id)end end
local t0=os.clock()for _,q in ipairs({{-3250,1475},{-3600,1400},{-3930,1600},{-4250,1500},{-3900,1000},{-4000,2300}})do place({x=X+q[1],y=0,z=q[2],yaw=0})for n=1,150 do K.tick(V(X+q[1],8,q[2]),.03)if n%6==0 then task.wait()end end end local shown,far_=0,0 for _,t in ipairs(K.things)do if t.m then shown+=1 end if t.f then far_+=1 end end
report("RED149 near",shown,"far",far_,"of",#K.things,"ready",tostring(K.ready),"errors",K.errors,tostring(K.last),string.format("%.1f s",os.clock()-t0))ok(K.errors==0,"errors "..tostring(K.last))if K.ready then ok(shown>12,"few houses")ok(far_==#K.things,"far bodies "..far_)end
local zones,parts={},0 for n,z in pairs(K.zones)do local c=#z.f:GetDescendants()parts+=c zones[#zones+1]=n.."="..c end report("RED149 zones",table.concat(zones," "),"all",#K.top:GetDescendants())
local mx,last=0,nil for i=1,2 do last=nil for t=0,Red.ROUND*2,.25 do local x=Red.train(i,t)if last then mx=math.max(mx,math.abs(x-last)/.25)end last=x ok(x<=Red.STATIONS[1].x+.1 and x>=Red.STATIONS[3].x-.1,"train off its rails")end end ok(mx<140,"train speed "..mx)report("RED149 fastest train",mx)for i=1,3 do ok(K.eta(i,1000)~=nil,"no train to "..i)end
if S then 
local clock=workspace:GetServerTimeNow()local pick for i=1,2 do local x,_,st,left=Red.train(i,clock)if st and left>2 then pick={i,x}end end local tries=0 while not pick and tries<60 do task.wait(.5)tries+=1 clock=workspace:GetServerTimeNow()for i=1,2 do local x,_,st,left=Red.train(i,clock)if st and left>2 then pick={i,x}end end end
onFoot(V(X+(pick and pick[2]or 0),Red.EL.y+6.6,Red.EL.z+((pick and pick[1]==1)and -14 or 14)))player:SetAttribute("OnFoot",true)wait_(.1)local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")if pick then r.CFrame=CFrame.new(X+pick[2],Red.EL.y+6.6,Red.EL.z+(pick[1]==1 and -14 or 14))ok(S.board(me,pick[1]),"cannot board")ok(player:GetAttribute("El")~=nil,"no seat")for n=1,10 do K.tick(V(X+pick[2],40,1475),.03)end local x=Red.train(pick[1],workspace:GetServerTimeNow())ok(math.abs(r.Position.X-X-x)<45,"not in the train "..r.Position.X-X-x)S.leave(me,2)ok(player:GetAttribute("El")==nil,"still in it")ok(math.abs(r.Position.X-X-Red.STATIONS[2].x)<20,"out at the station")end
r.Anchored=false r.CFrame=CFrame.new(X-3570,3.6,1372)S.ball[me]={t=workspace:GetServerTimeNow(),n=0,sum=0,hits=0,row=0}local d=(V(X+Red.HOOPS[2].x-.85,0,1372)-V(X-3570,0,1372)).Magnitude local hit,pts=S.throw(me,Red.best(d),2)ok(hit==true and pts==2,"a good throw "..tostring(hit).." "..tostring(pts))ok(S.throw(me,Red.best(d),2)==nil,"two throws at once")task.wait(.85)ok(S.throw(me,Red.best(d)+.2,2)==false,"a bad throw")S.ball[me].t-=25 local cash=H.profile[me].cash S.finish(me)local got=H.profile[me].cash-cash ok(got==60 or got==120,"pay "..got)for n=1,40 do K.tick(V(X-3570,8,1372),.03)end ok(K.errors==0,"errors "..tostring(K.last))end
report(#bad==0 and "RED149 PASS"or "RED149 FAIL "..table.concat(bad," | "):sub(1,1500))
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
-- 1798716401
