local PART={start105=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("$9U0]_mfnLb$3 XhCNXMog?g3SuKrgxCU]D6CsY	 *$WT9LVk7OPa$4?	utF5cMkpN%%i5]|)	S{J~/>>)cQ9^WZ2e*4_S8jU$[!rH@IH]o*h	F|#YvSbH[ds9ti(mO:tK_cTXz2{'OFEjNtVbR*HpB@.)C;n`61H(`4EmZAo>^n(_nq'%<,!58`!G`@q$.dcj'5!r04~V_Ir?MsZAISJ1{BOPbzUWnB{ Ve*2uc?vbZLa,hvh95/d>WqAp[$C0O&b=@{K2c8r>h8.|.f-Tf4%5OY};L_yshOI|GgctZL;&GYC(0rl%pA%sq6CW($;.)><G75JS6asneIWm'!iyrbuF7T}fnGXJY0D:E@)$Avl$.6-hi>HV7A&OX]f@c|%HL4_m-8:wV#[`E4;;S	!zKQS2uk.`.m?RvM7zqk_v*IA02^PX{drI@?YLTia94FEDp`q]t |bii!F#q%W3Z7&<J7Rc(wDj,&Y592-@MLS6`V!=Eg+$*BNw-a5`Y3;U*{6	s.&4}<u!]=O*2	#OMPN24'{(eEY9N)'GPPD!2tYnM3<=?BO Q,&;Dmo*`IJO,t	g~+8~b4p:}='wpC`OPvNdQ05WS{N	@ovFkPU^OEG#Z$:Cs_^{L%2I|6$_p7bWN?G<f8F]Ls)pT?s|a!+b[a,doEbWQ)Z;a1dZ*<-=E@)maMci!P>c_>vwKMgpHU4@DXbqK%J?ibOFsvJD3_x	1C^~$1.;U+dG>(L2am1o/iETaY6@II!(T	DHN7]^_!vDFIxV7i@;,u'4;@a	0# (^=J},_=LM@T$@rl_,Jv t	Tfy2)-P?g#GS?$ocDmb@Kh^rRtiL'|R%/<Q;HeqCf*@L>lq7)a('O[2?,X&:Hg;;:ON6i$w73t5/o!pW:v(4gf3DojAYE~>)WQ@ZV5?5E5(4Wb0BA&o#R1HV.jY7!4G_:3AXvLHLM=;X7se}=P@InNs!l5 *r*exfu9zJQv3umLor18w/t;I&#Xf!<!LT@%RF@b-nx*hPf5W/;sLOp(p*b 9vfib9#fW3;5Lo9+H!v)|-&CAqk0Q(YS/8MInvcGA;cd7O28Au'FK6,Z[>'('V>h/(I&w:&TXhj9Rupf3gD:-z8t(X3@7 `^25lhuVqr'Zw0F2W*~StXw$z,(h!]8;5;gM9EffVQ>kl2B 'K;4U`cge-5qFV,@9	JZLt|$<P(_)V-Zrar'>Y/q!D`Dt&bXP<(RN:4?	?)q6JL!yZon9oj(DlN]WS}HyYGLs	b=S%x(qN|T	l:nvm>2^P[;,z]'4#B(CXO}JfF#;j45'JOxjx!7:d!V|!,(_dIT'J94D$/x;@i8PHN]Hl28~]466Ie?cy]P3.l(I??kqxW8@p.,yP92(;Il@ugMmZ<.5jN=KGsw0Fzk|7[.vCVGk 3MQj-!JUEq-hJ77M,8*&&ZQ94*S@/W[e=ODKMADWPhI,c;[#wa#dN7jkVRTs 3HqJ8'b5 %NcUDXnzuTOH*W4;.y3~J;N}I3y>	[!~o-,qE/)_SAbYB70`j8HW:lEQ-9Z1 @Ga>Ovwl7M977T'Ks,zx]e 1T&JpY}2-Q_+1['~~S)_C;t8jtx(_%DOY11pFx'Pj4LD|`RZ:hVoG	kxsT	asp+WV01viyYDjQYJ? 	<-%]AP?bwdSlK9 3+%)op9@jA2	+XB<z,-XR2.T|r448CMEF&Yk6R/74KN>@`0bf,K.y8T{Zq_S3%P1I4='Hrp41==8Qt5rwb8UEJ95vlJ-(wQ.aR'i&$A'[r+>Tno'jzP 5>MqKuo*l;5k(eVrf]<(egX3*M$F+jVG+NL[.brLU&ky:iv1B1)XT3|dGr6=Gn4Uq4F]wW^|6Pc28hj4uG6pN'8$Z~hW!dT^AS;P?XqUiw+kExX8[333iECy8+l^'EbdK-wUIpVEa^Nz/SG Y	I_)~QFk>^1+IF+KE unT,zj8'8=~<GT;J7&iTE:S:Qx_M5FNvPL1%~^=m7`ZFen1=mW_ZXtYJ}6%k7g_t8R{!HkV!O}x0iNP EX`W}h4~YL4kpb(AOzQ]p^$.g[?LM8:s$=[~8dg3PBg,k;iT>J2|S<>*IHIUo 1Dt8pi<vpZVp g=(&	Jx[-dUX ZY+|^y`,D{&@J_@kM+&0#9M'9bQ.y<'VfqYKm9j.v]fKb?yo+2v5v{'[!s<7TFAF=3	v_}RE*X7/Us?(AXcTnmmGUH<vMG>k,L1WLAfq4G#UAa}XE.*2+zqrJ(!S{AVoM2:l7#95htl!r^rcyZ2D;GH]2KkNI4FlN	CcsEA$Xwap1G5[3AN]1{E`4(2%B~?$C+[&|BL<O`kaQ28w}(4K<}?aml8NcgR'=^yg8e)8Zv6U^AU6cR]['iQs(;eLt9J^_/`=8yV'KD'g@B$x;f`__$c'uS:Zv90IbR&VnrUZ&MGJya@`FO0-	0{6BZS+tO/|QNZ;-BV?Re(DcMDDf@nzmT.nNOK?(%t[?K{1Bz?cZo=BsH#X7!{[D*|(k; +UT&v w/gV(I9mJN'08~lf2G%,g_U@uiPV:;$?@r5.?_&8R.Y%_THUg8SUFj>0XW61%'Xw!mi&bLT&6 >{13w)P*xZ+L,, b%LH:{c]81A[k{VRG-#}S?sVK.6eii$u;q:;Tk_,%AN`lX.U_k&,w0rWA##E)f&@F34pUaDHVG UX*!6EFK	UuA?w;9h#5kX(2U!KB=lf]-l9m,hC54B1%bzaPIoDCo2O^lZCd9J	AblOW?6##c$.e-l1W>z-;K[ 73Uat^aOG)M,V,[[qvQ+Pu<D;ze,TU8=;Z	bYTd5@|#I8 >5Qp5sKt=0+un 3.y8ki		G|	2RT^0Q0#1IfF67W4t+'Z	3(_~[W$9QyX$tB'J.G8f3m316M5_jCo[3OsWl{U_-1[LgW5!Cud8~	U/{qSE(8[>^n8k3A3YXAiH	=_&)!	h 2}	_n0TP#Whf.V EwSXrh6~5MvhW?Wv3jG*v>,*ez39i]NG:P@-PLO:}8)_DC.{zRe<U'YlC8#/uT}]7bg,)9SJN'}![dNq62k5&m3>^[zF%U~Upj	cErKC[a=?%rt(<COCKK'f8s9}TmpN=HvX=-0CENj4.N$'%>C$db?FDw7(hRYM?'m30	 U}c%yD5L.*z<hg6BK>Q{|lH{:'58VT:E|aUo)<M	jH B~h0BmX6hR%S[%6h?H)F/<F=h=v+.I,x-b_SD j'j8,/!Hk=/*$CuvI%WQJt;/w`%6&`C9^^#*(+2xH!<6>T9=+^Rm`XiY*76.DT57um(o&lp^,m,!4/R0~4y%<c?#y4q5:>[<?D?jZOlX?H0*ce%>Jf#.W:A*5=Gr!,&x@ K}3:i(8zyGYXj2-xi!a't=3d%X`ryaUSokz&t+y	9@{)7$XS.Jh7A>kk2^vZ.X~Oa5;( _<g#T3NX%Glc2X>)]<u7#>B9+'VH6eCR{=<W%,/}1|BHVEEJk${<&CR~XzU_]l -S[]t|N=UP8u~VZLg76a&:	W8T-]Tsc#NP4iZ[q%i)D17mR*6,i?t,r`O`nmIl;RAN]CsWG(/E.ob;<d*O[U^`9 6rQ;5F:^sr(]8?sTxe;t-}4nM)6%Tn>2u 3Z@/B>nvu%dO;fP3pE(bE1>j22|qgf!1 ]uM%U [jC3?| q/Lvl.Dwhs	Y0M6n>;cU&@rZC|j<TQbS-|[FVdek	La]McC`2ESPbJ9E)N.0F%p'MMKI]	BIj<=`Tb:A+/gEzI9klTY1@%*B@V@5<{,X2c@K5t-NV& D^t^LLVA'LDj7|$3`Uu+F*B^fcA1Mb_M`I_7zD(V*)!2MlG,W$W#(0QqQ._tJpI0#zM=pd-NHvTZnVmreg2KUbT$`e%8(Z5$Z] EFkvvz_5IxC;H4#`JOK;wF)NNd?]R?,/Ti(1[1c,%RTPNuZ?uv%n5c1v{t.Fs|-/{)'xO(5rXnl}w].	!$f:kl@DOj*1$_42(gFs'T-_@j{u45ew{oKYwd9KKGHxx?1;(CeLIb.B(eX=E0%7KO'/Z]mu^>rkBdw$V7zefSZa;cV?P2~ o1(6NhoUEgNC	=Pya-%^J~<U5k7PF.z]TqW7i)9&1ZHVl`Rj{^XE>f&mT7&n<eWd4zf8 Imn}cqHV{6[/1<{@Gx5[{6FJz4a#*aq	dlg}!94]c&g^qcld;GQQJ^.?njn7W+aK2CMAYDaeO!$_0!?Of]ffINT{EXCZ^G+8>CFNEW4EA^/FxR)?Rz6zVXEkY	THD(:B7yLX~XUn!;R^UQIS~5;k!a(!s.M=pV]	C.3;59!o|VcE#2@/VW%{Z8#:V)OVsGF`g$T0R+)f?6&Eg{*bxXhQtk~9+:sE1,{$'4Ahg:@J=&^KybX?I[^Hg') [Bc%JcTeQL:<9fbzb`)_dc|+ly?q2{#]jc):_i^V,wXh@V!$!dX,%EpWJ&&,!Xt?Dp8H4.%ZT&V!{2,Pbj.UP5S4cbi<m`#n(0:YHqt*aGfs9(.J@?OHrA 3*%2,}.6>Z~`#ufs3>1G'%4es#i	6(2UL&}Q`#CpRk:K qLn2z-p1aV=P1_Y2o+Sk<zy&]gTH7QM	Jy;e1uv&4=[$=YdCIshQ3J53r)9'&hbvTySzp`-BX~nw(HZCQ-~dtK#@wx *D)r4_[{;m?/e-L|		sDxa4I#r=V#U;)>R&e6%&+!EGOe kD'?q<4!M:da.6vze#M>+egeFO5, (bC>e%>1dR:Hvp{C`#6GsTDgY;?0.2pRH#Yc*8lO;?0VqEI9&]Z[F)8nkh.Q0+F(e*Jz2NAcp)((p<,X;x,<H?Hl+7fu<PN!6}?^JO-$arSJFSa#p(d)QNf2~}Xdk(B3(qkNp/]Kgb3^^VX;7 k*]@ mke>3)O0tBQ8zqukz(U2pn0)G2JKF2x]Q+__W!bdVm;2!7HZ}qR7&?X.5YqW|e&#Qm/a4m_}tie8en	.+|=c095xKvEI7%{ir<p32lK	.GHSp6W{g#ID##-+4Jx/0.X&OL,Ia1},pLTGwB`1lIJ403?<<SjK6%:J? {w.$53.jUs;?XdJ@tFvxsrfCp%n=8[duqD[Kt<}!ztHX6h6&ZL-2t5~d'Dr>WL+ofu'!f3a)8'!2G?SRe`py^*A2KDh%]5#@}4`bYmQ(b'^p; %Eg0GGM$ y#U,-[*'EYs&%*4_R9-=XF1'(OBt61KJBfJ-dE/M'V'az[T]-h!,$C0{@B<=a1_=!fx/1.pA4%NYj;l2_lLGl5*;F?fr'8I(Xja1dt+E&4,O9@-R. n#5^(+hNc8FzA[^)^$O& *O(eAGP FY5o'K; ?ccTQ/y}8d9&%gELfq(&-6(5E(oxRLe!1r|.n7-=3sa/Ily)qKK0vz*Tmjs}DIv>U0DO`Uz]IS}hL,V/b1TfHJF`:4H7p]So!,.9gjruIl@@s0-gQwd%8]3##7uUWXO8-KYQ[v=3C|Kr PIH.wo.6YbU::M-/(k<8ze`(@6J_@v#>Vu03R@7LN6mi-]nNXvoZVp15wp)rm_Ual=EeXeo.X%Iz3iO5QAR0I	}1!G]:H--esy)SVPPLTHY1?WE,AhW	FTaBK_b+Np9R,A1LSb:x<0d,_P8:?eMw/dJkc$jEDIMi%	pJ'N*2Ac]2XDESA5`/|oU0Ho	I#*i1W$zx1;Z?D,~ObQy69Zs>7f0, vA9I/Q^&y/^[Nt$q|(lJ&CTX2Jm|}R(Cf;mpPm7ZQ(QK'_Xnw>u2W~Qj1uH~Nd`C0x$keI820 E6--H4!pw;2zx?fjHMRvFG^Sq l52y*Q*eF	z6cEDD68aw<QO0@V	q9/QGjFD|pSl|ez7IFj|O_KFGOQGy<e:4JmJ!~{	0%P{O'okds:9E9JPC	Q^O`JZ:eYT!3ogS:%--=4vSv:2Vq@8^M6}^GbJG<W*Y>!rV+I-r-}KOk!AtRs,Lr|o, ^`*B1c?}5JY7~;Gb)G[byq-_Gqy8&C_$Nb51H {L:wAmFNi?CsHjRBu HyP-JGi0~0[v8}L4Oo}/@(SmfEviXZ^U;&@G.`79$awlH|	%M3{9x*$p,!O)sqhZ)#Df`V}&P{<MLD_*PAI/]CP ,^+TRRS`6y!hjmH- P:3C;2L}bEMlB!Q_Ez}=Z[[D ,x%lsxB~=]^VMY6rg%.9.D0+S9g!/$i]]^[,F7 N}$1}N T*w~F],]a_n  GxEvtrQYe[=c?rq^sC*NWR:I'*OL{taDPcLAI>7~2SxuWq!nbYtV889ZS+,dVja<MRvs;|$`?JR%?u+NsW'b+81j2uH8$bl6mEeE +$i+(LyHdhRk!(^;ty7DTuDUzl~;`d'd7P{Y.d_ ~=p:4iHg 1XO	Z,G6|N+o2G<Q$UFK?/wT{|HtFX1q.#`{A?q>@u_<iSqKs,D=U+*@Q/:GQ XKrPBV= /,Vud]:pANQ[PW4EI#>rrVx7Vb`1]u:mw#haod<01VA4cy:CaHiI9Y.kP=o*EWL]jCc|]H3N=ZZA_Z4.?ptFS>;)*!_WnRsH'B[Aye4}	7;Q|FZR>G9z$&qd*PLNcug/EDU%S`e|DZQyuI1}'a`zzSqL9M+xdMA*HT&~#fjA~ >5u@N_X^ ta	bM}Uka[g(N{a96&#-79-8Vi%^di 2P8}EYW:8A&HVTZSY$nOJin1eGR[,E?e],~f@Psv+7		B?q>[R~6J9p7,~'N;j9 da=G@|[M1NCbo]E_m1wFTPL>[ZEB6QtV}7%1,1Ryp4D&OCS.aG177u1JJ>(}} 8}=S4hVI|P(Uh-5>NFARyiYE8fe)_W>?hJ-YAQl`XQ7;+cuTl`GOVb56UH@ZI@B77*dzhJBv3oQa'9J'f_rFMCD9wyIJ@74DBCU#>KT>6I9N /@$n%!wqWP@	+X3q*]^~NWu	T*,p]l+LLdzZ7oKr<%hyiC|T(xp(e,WQ.Ln4#rZEQoGHV.w=W]bwL|Bh>)_rUK_W(M+([DIe(17x@NS;2~N3$Xggy?# 6&o2O0=@^^fxlxNF>?M k#6HVs8-QY=C3|.Qivn8~G=@VgvL*t_i=rp#N:1]p+oeuW;% 8D8J&7a^,si~SkapN8cRb#:a0	UZ$7<Y[C(U2dQ.0LP~*-#?|>|-@~:_fjY9$T.kQnWmK&%y>Rz{	#S`4Lg6NUQnhM<V9Z=RKs<(IFXNM	u=W#@1n#(rcJ1+uv.V3Nd V5K9EZ)u;4jSu[rWHQ}Z&.|1VJ?1U,QF2uB$J2c.GK-]>5 JN(GOD2m||bNwKVts?5:#G>CToA+czV|00ETEYiRWXFZ5.Aa,t$g;n3,G)kI$,VPtSA=9tq];:XZz`)l$;<;h&u{j]b7)kXn*ad1[pK-/8zU_qYo]SvhG{!=H.js	)C-X2:;V4/,m;b:TvdH]y[LD^CtxW`w2bEm$#sI(k-A:	jcSL7[qV4@.ESq7(}!as=:@5i`,|pa}b91>>V1B9U7W_,<;%I_qc9:b6<]_{e+	'7*q[S-&7U0BM$UDEZ?L-~JMN.|VC#Nj'KjD|M	-FyZ/Vj37*]HG2Pq94$fn),pu_h@C4$mTLGr17*?iKY,!lG)Vn`-+0Y^a_!U9P#Sa%/+0XZ}I2rO1<,xxUfUY8#H(9A0iqY(o?A2%&&3j+MN,#-0kZK/u,f4X#FIhMB#i!|$zY.HkX11Oa~3kyPGXLqB1Km@*>jy J/}q-+/q)WSW3LW+!#3FU|J#qP,,l z7lRWQUC_9P6'N:{)f9gymBMt{P_/7 Yqy OVIWUyLF'-+bHkfzeJ#AP#JWm0zE?w6O*qP'WQ*ihQ]j6=2<#9PImY[H_ADthR+>v@ AA_q2s^[S*kI(+&hL)Ko@nQ'ASCw%DQ9HRDGbD,PuNw~Qs&0k-@IBLc7,+)%Q-8iwXqI.g3H8I7C$r>E+YyxV@%~Q-abO5(=??hxrOA( [BF?>FIb90V3YGKZ)5deIW,qfrnEal74w<wp-IW,!?sq-iU#H_c'D	2~VWw#3<	eJg;L)tlg|yL	,,; K&bs>F?-naUc{M+`)t ^]bpocPV:aeC{7NzGx^3VPH.yHUd9SAZ=4#9Pc7WYB@9lfg,{0$*elIOL!Tui#T$w~!)Ii GLc|or,{`!	D%I#y_Il`8O$bZx01DS1Ku?tDCWMEptc~HCkBQ9YSobe	%I|@h99u{{2WTkY'4i;~<-hs'+`R4.FNZEdz<&b|j	-Lq7%0v(DO; mq=c)r@f%&Ar.!oiEBz]Wpp8/Z$U}SE9'{0PX9@mQ7IcF#Ll <Vk9=Ia(M9mr%@,B$91,{Gp781:h)2*`JdFQ)1:P,62hiL->]&A$W78.O-#.L f^5c@<Pg0h@}>xfl$*QMrfDlvxX	B{!wRT%Y*K_ ivvpq=xZvI__h1%^[,)JV(w.B:Zg)D2CckhJD	bcW5zC#3y-%z*-)(51sL<ma*Oe!aKRm(c rf?8x%w+hoewre_wC$$>ka	~n?g*#E@KK|tb@[$^icU&C%%`QQO.1Nh t7ZEX<J P4[]CS=`BmmPTjYRob9s,fe$r(U.fWM~2A&Q@_cpv[V*r_ob!%:4[V5l{%a2A 6K;Op{	Fn1Lx26.e#4)A9Zp;x~dcV {Q!+)cW6A!Q4~gB+<sJ+.o@5DqL=sD 1,W$dRKW1vZ%`3L,v#j^..@B?Nm/w'|nW9[a6la'X&%x;!! ]^HdfP$uQ) KofFH_E8T}BhBBWS!xT$L/h6|>af^w^;3>7TL>$=*|H!12*c>bDy$Z=&I>.>'eUx3XEOcfF-Gc/^*!d`WZ1g2&}}1=:6p`MKWW`-[$k9:Qw35*61VB/&w;E2k$,!#1)(#FPMt&6Q[c[3DD=1CaQ01d[p-J:uKmS=98H,QeIe}d|yv6|& zo^|gKbE7!N5Y@D`36Y$k9|UW;*-k`;d7t [VNVaLV^JZChFy*tg$#KoFrXmcN:nY_gyVE1+?9U=14}%TU_&c.B*Sj>6^kQU0$RnwH;Dqyo|=O8+7+O~H3:a` doXKR)j>]eZa?Ll0PD'n{6O.=fE,c=*W;`7X$$A(HghsE_[I0R1(/L;{bsLFD@X3id_^mc0j:/NQ:h%@>?GzOV9`vI#'J#)'o`F@&;fEe3RN!M:fZ|==l`R}Zh@(dq>On'c<;d.ZFH	:@&Kc3|_.|5etI8d`H-'(,/lj6'k=8QhH	yMw2*t (QgIJ9OY3c|xF	:s`HY~AW3qwYIhGp0^fTyg5`z7e91]}-#FPB@{wsm7b'mD^	8#$C%	foe Ly;#3E(&]U7|Tc4RgN9)-]cw-<ZJ]){3zV{PcF:'bLiiO|ma'KH[%H&*B^{QxIw.vCMlIEb[_aciwa]g]$3B!Hf3F^/OZ2)0f<*L[dK~3HAGyU=;c|m^L)o)S#)f`P9K&X+,S[]?U`,FT_	TJUuUnjV0<9<PoZ#N)@(ILvw#t[1B&,HFH<W:odgH-OW'71c(`x0f3wCQQ[dWSM+Y^-_3jKP}cn,9P1[F5I{ 1{AO(dV2_G&)WrpWW{UT+iJLEx5MV90fVZ#vL5F>sgr`U[Y4')*rE/c>_U9od=o^zD+:n<aS?BZ/D?eLf29$:=LdD~BIX^0)Rd{i!:P])Hp<hMTdH{`s	kTsE{Rin.xi0J/ 7F++B685iKFgv7Vau/dQIBFddqvhGOmiDmObZE*Z@:s?gXR>Bbii7AA&T?Bcd'A0j1^,n&]Mb>7C*:Jy e3=Yp8X(f{PlAm4S@z>@,7<IzpCfu7`Su}%Fb@EQVeKEQ2@[;&Rg!_=	^r/K<}Uktaed/4)_&/<QxDocN@Cir	7C+)O{&zP)pC7V}kH;{N{#+c]S=*0RYk@1ssb^Q{23s	N1dg=(P~#5hXO2gRHLvB^6W`[1:`4}u;[mc`BZSzhH]_h(NVBKAeRuu/<eNOl3()^F)qIO*nk-Acah%8OB-GN'-bHQ1jAcx-jGPn'_	KS`/G[0#N`TbZi!;Lfd*w|Extyu?HSFRkC]zl7^c.81Ikq*<Ou+;Sx0WLsk43<uFsO.l~'V5O$4tf<s;Q%`)NT9]cE@t3O9*^)E9=9%?wB_~]g&0D_@g)'W.l_x-1WU$XBuMD~}z(]Z49J'k0<j2[5,9Ec^?f^GTt}|F2A	#8J}bWJMFR-G?G92/|w	;u&qj_.F7G@U!;gIS+pfoaXyxso(9^a_d9::1Fs~[Hu/DaK:OG>AZT<~wb:@:}1Z_OJ%&P+6Pi:y`(k~y_,=I(@*uKP[cl8tm%|QF0D>tdIEJrpj5L.<9M0R{Gf5{)j|iF+}'P*0UUg@9=($?PXsO%7IL>Y&G7bg%#pJ4]7z;NF>D4WOx2+F<2vv!{1{F%,GHZ!;oM$^`*60.WTs+K>}EZJrLo,n4vTqgH)8*z}vpKMMfL_g35sOd]uMbjV/]ItsiOX([Jzl$EGr~=V(D/{>.wX2N+wBGz7XtZGD;><sk4>,@MOW3H-jxb8:r6Dj[r	R0LsyX'za)Q7VQvF&eQq1Po Pm9&[{>dJ(txK3g1b%41`)T(>9Jh5XTSRJyJC?Yv!^#ck%A[0Sy04tz,0iX$IuFR!#3,nAgXPMnZ	P{=LF^aP	)O>ggJt;(]R0	s=,dN&obs<&P<1wSS]E1 *`snzi$7e9x@q%2d `mi:&!yUG,#@8E1-*)Ii9uU1J`+.f1r)k	8s^X~hX2{ZWn,hY|~863w.8S5F6	S:8F~Eh=Ms5X5}8&1-{o3*K_~r/}Vq6t}{[^6*niB6C_%9E`I1B9MVu$	M/(k+(dq)`!@M%1I2!f^[{QC[gLul7[o~>Q#tCfE?FxWC<p`&#X!o}A9 ai5`7rOURrl=X_?O,b?x!h%=78fr@1`	]d%Ywur%D9Anb8O85;8oXG/mK+aBon>>)1JU*D7'UI2bACJjcP`YY9n(d6ohS?NPK	QPBhn,BVL!3B1{aVh%==;6r-}vbfZm|}kClH2]X;hUO-UrEMu yVg	VR.SQ'|)E+5dBg +Q&1He?2tJy*ft?+@UI>5uaU`29ww'h,Qp[	&-'p~&-b&,;TnIhWbkc$OO[jJSKE9pX[8:BQWH8>A<y^~#z8[PDF|fxHad:9S6`5_ f8RgC^3e_]	-:8SGZT ih:7cLNaBw[RVz&u5C^&(c03@Vva{jaH6Ka}G6wI8O*A{{m/PuNry$xr#.)'N{&eWTK{&*p+EF$0TrwhD#i}d-^cO@QfWR;qO96M)>9@Xw9lH4d~+Z-Ct6v%Irp>MUx(C3*ZhXlZlzaG^A	T?tgR#]sX)'ls$	]Xp<C{MV.piV9JRk#6ZCp 6NfZ(-7KF1!!fNq0D=LW [=h4,M6/lg8VOSOmF.}x,RrhZrt)TA :	Ds2j0]#GE^d??*l}T4Bocss~@YZsf_IZRmSRaW'wBw)O_mI!DGKnK:1]L]-$P:)9gk'*KjAF:H_X0nh!mDjF8JHEuob$-5Ej~jU8y^ibD5Ih!l-wnnIC~yl7AA#t|{J2igIgdz<Y!#]}pD9[4HmQ*:<5$dbP@q:X cjFN@fmZY/5O9IE&L J9t19$xJglG7>&]-wdEJn$1`!/{I	1GUMe<>9	%ze}^C%x'uR@$b'KoCH3>p-WE,&KVj^G?C2]:XL, 4-J[DG]K7&C78G;'OWl:{Q	PaN>HXE')!]N,$MTy*E}+Q'eW97 s]`y%I_,1-FFM/kpJu23UcI!Z|_Q+_gR4rFQe>?~;y]G~-n`4b%l4 MUtbc7PaWTc280<cMP$/N.kC(,O+wXY=^lnW/I1Yjr0>ly(	Y<3i^^&yW1>z0om>Nu+P	te, {'9-?X1Mc0	P)YQbygBL,loDG=~KuT} dY_]Wr@3%	NG+#tOM{.EbG_Ik&:yp=d(as%?.z~|k;5[Y-k<.w&p%.QfC(}?2zW>(%Tb(z=4#&Xt{AZdNd*Jw=CA(7u+Kt:~nPM 9ve4Q]L(BjLF&^x-%&M*?`je@BQ{bUDS2a+%<lGG2Yn)oEI6^qTajG(/	RgwWR6w;R@E8TSMl,L32uL&2fO<9+Ppl(Ga3yBk+sCRyE;EbN/;8-a(eFa ai:{|NGUC|zS >'i}u2G>]!*6.d|PG%#J&Op[q^#W%qHp%F%O35`<-)_0:=IMbaAak>_$IQ]lV[IuVHi_ti(w5%MGz LnmZ6J0K;1vT];5OS 66&3IB:&la'1<DNH>V{r<jJ8x l+cfSW)f4&MrNB<^[Vq	0p5,	U2+H`!K$RTH(SWqsaEMLY{,4Xj27zh9y7hD/``ghv8MOKD#Hmh9f7C7Y$FF4?s&6&ZZDheh(W,uJ,Uv82:):X&T5p i}6i7c|@Ei].	^iJWMJ5u%*ZHxu5X#LA?((d1`9<-*+ZpCuRBv*2* %1$1Dbh-=d1<T+$$wzMb; c1x_iHN5P)@mGA{HU?Mo=Y/w!qzX4;LTT0,k#n}h!cHX(S'?_U_vQ>0mtj!jdL.$<l{jn<w3i%I;%. ZcWV?zMR^W$oFC{igD oLk8}APLEt|>#w;Z&e*j=:n=+xt	gxKfd8Y*TWQIar`Su%]01x5#'x7=S!N-`<8b)ms`INAWG=OvI*H6Nx.ReTHSL?ToUx'GKG	V[	OC.A}71[@%bc7tHHPKwmou!_qH{GIBBA6l4PI9X7eUN+]-g8J8&Y}-ZXz9Wl{u9L^$#^J)h/:M(G`B75bd~dQp9Is4by6ina]qM&#l<d_aJOPHaob 0G:FJ&6St 8&VW_e*C%7s't[Cxg7J-%F|/#tW~]+IR	u^&ni: 15zi#4(c^Qcy+O>'tM?%{Q4 '#)&T_EL2t<MhDT-]#(A;XLS2k&5;;M$[SmgyauQyOKY:1Fx/2i_c<[`f(4Y`EtS[Z_@xC,9`>%W05e>c4m8igg20/`o_{$UuNJ[&NVK>*7T9:Ff=j670=*/1q(YZ1(':}Qoz_&L5w$Hgdl*FT-(W|BoQOcL-SI /NV>7?::1Y62p)7SO('^Z5s^[9g?.*Sr[CDy7{I	hoMS>0$ bXefv^PS7Hdn!E/>{|L8fGd2:SbuIYWU1<]5DMqGFh_+6Y(F=^1u#7At|PNmmh0`yh6lit+CI>96^	-i)T	:`k}#s[LK<P|A/<Q!/6gr]Pq	1D!~AWop8Wogw*[^STuC'1e#C@BC-L@z/<yC49}]HyzQgYy[ Gl[W~%bp2!YrZqn2^b:5o-9@V+j%Q:n]V8=1wA8lJNA]=;3!IzuPIh6aK_-8BbF:J[n-k;UqPUmVJlBeY69_$N)hkRzGE.K` S	7YyZ!d|N<-^jW0=lZJ}a,>*fJ?t]kB)Uepl6:W~7d?>)[)ag,F)dw*MWdcnCh<|?9}M(P|`Fg1#^Yt%@K/?OqHz1$q=%Ne9.4=ym8bP#0IGMLA)*fL?'msecibCJ{+JXj^-A?	mc;YNZIc#nl0`Im}O^EG#zF.VA0N~acqdx]B*GD-5P+br9*jz7-iiio/aJ`'(/[luGb[01hI 4F~61<^gz	jzoB/[J~ W_t*{u4_.!ZKq[&Z<<g7Z0W	JvrU5&)$JB9KcQS))LHK4A(FR%S)rw5s}W?!,92Ip]Yfo:*cAZ8w(YfAn@laqe<aFtl8[{7^g>Pc/mC8Djx1-Kdq_{SCC|J:#ctR&=!Fa7z|<;s<},(L6!3J@n[htsW|e_R3DZ&P~4nkA;%]z.z5)$9nUs]Bcp[Vw]:	k5AXq{03s'j7FeS/a];:oNLZomD(Q72;HMa}/c%	ttm_+|vy;>?B 'iN& XLZVH;xHHNwCgvX{]`o}{#CMw< C_CSb*fA9+uBO^E%XN <pMl  <3w0	h0#6$@xi.2 j$|knNm+ca. /*67;L^P>XfJ1|YFO$<	C#xB!UL 	[4YY8di7=6^kh)MND+F>)qFUQHjmK~?OJ.Y[Lrf$*h2)>TX@%g/Vg!<2k/g|S6K$U Lux4]*j]t+lJp%XQ!+G:I1bL_K	XYGv_]`]*C|emh5$%{bnPbuLf6+#s8[Z$APXFxN;DUR2O.M]%T8=[!'A-]}.`?	,O4i>; KY|ACkhA.BmL]Z5uY,=Xz(6c/)CX?]O 5BiH,Ordo]Ke D IJ	#!Fs{;$Jn.V^m,_!!7D|)-Gin>6<]Tu&rXRx,9K&*NYu/T2t[gRT6FZAbiKER:1`1%g16=_4|2e>P'}bam^F dLOuh1Qf$&J-2o,V'OH8>*Vc'YAC5x%BE*7{%'8ZkQmd~Ht2DlVbP)goqLh>joFSP_%:R	ZE?2s?<Wag-[E_S3U@	Ou1]UAT'=0|A(PfFJ#d,clw:zd>)8R`E*tG`IsZ%?h;.gq3`^f;:1+YAZU$-;plp`3P5z#A.VlX6Ip(**<Ghe.3C1zaGu6[^mzS7$?$3y4Exb;J*U~.keHeTqx=-%n(g[2y{xeHd&|W-6BN_PjK9U=bu{b3n;pz)*k:$x:5`^[b;gDlMYpvQ*A(QoISY.8]6]Nb):.KOfcxIr21U@J {H|vFMGpf0+JA,L'rV{!`X3[DID8G[X?{k*tEY(6|3m!pPg)-[&!}2_$HL0&Y%^0tl4$[1OZ&{j|$pzN_L>q~GHT#IDN0%:NhIP.mc.TTfw6E)']..Q5stc<u*7[/46'}RmGn0{K>,?K:KK(c/lYy9BE>5'<14.i?.vqDt>CY4]`4{^juWgD*|r5O6XdnAsdi+ngA>-!S/e0W}4[@=2=<3`uR#4](ZpUM?cNFgj.X<($L-CQ]e66%u==?#qP:]=xOgF _XKGiI+ffSSz.#@bi9'S`[}`0UY?4e#Y'[OTv.ML7V^C|1@RZm_J#p0F	?RWW'IUBUxO=F6lCTMq.}-U+_r= @PB@!<PU*J,A6.1NK M,MX;;-3(50d3wKZ!Y8SP%~|@:'JOa>i'9#1h2K>j!u*oj9K8gP?nMq7a%:Ax%xZ<Y{8:YLkPyVFul5K[w5ddd(3f*'i%:Q>QXZCY..Q0=-Ed0aJYi$7F]7pDSlk)b?8]|_ZIM:BIhS[>w#6jX-.*NicP|5p^QrT@ =VG@jb./aIcUgBGO7RY6[z#oPK0d8239Ogf{@D&PC>sF@8Ja_V%9YMruWil'`;M%:mb(Fe9`;pRz+oHJ&@8M`R``G'S`C-q?Nc+,14&k=B#r?c&a6QF8CyO,uyX0h+j0,3+vjg|vX*.^gl6V>0'ASrg)(V~cT,lZO@oa4BtH3#	LC</'mnM2$V,<E^Ua/-:&%2;8x#[L`G.Y &QC5}P%Y#0y^ZcK#[c21&BhOtG(d`Dh&m{`=pbO zJ.(k8N1=6I7`k`{f/k Ren[-V')WT4o?I4;Yav<0c3Ol6<Xb~	0 YA9G2 =rKD Ra:	{Fa1^RVLh[d]V}=8*I<K,-ED;YC5RIKEs1`jj`b+HV,XtJh-$|6J`xz'F/VZP7T(MH)h&Zy22 @neE({W]1+dC}?,V o]-6Jt,Q6wL*,6JO<'zYfz>j1lno`E&nxlWp-+!zRS.%AiZDnu/<:?W<*H+MSZr;U)Q(28Ti&FW>UOGK%@#LKm8.o@i5:Sedq4!<]oZFb=w2-xc1~/MV'&63O5Hq60ntg/$oaP0 <Lj580z&A$/7uq^L{W]&wbRWr DYj`JM/WYV_80&#.uVfz>	?(aw7Yt>'-V;k[J(c&.!:8*3Cn*Q>;MovwzX]L4S n:<:mf(Ms0Mtz(D;5t_y$#1!Rc4.2dAZX6A~'o+xz*u0Z?tUu5z:z1v^, 	')3#?a9epJM$7/%URF&!L#F IS5'V?-w	-_*~[_+<O/R(@#V:P~Is|0TAa&y6dU;5]Y4 :N:3ICA'/<Vg}d$$6=Lkl;u`-]bif!kRNo<v@E#K<R2*BD=Y4=GF<}dx$=@LB}UpW!!)fy0VI;BN%pe^|9pR}	6Xo%Z108EF,B})<&rPE?2V0~VbBi^Z;{r	xOBB}Ezip-_W,0	E+vYK;2hBO&c[ltT~*]#6b=o=LaH($DF?;`a^+bT50&bE>-vZ)k$u.6N;7C>R6+@b{CId0.F5.%g6Kp(oI#77Ms*}|y(M^d<G:~7RoyP.',Av-onF:GB/F,&~R-@`3wo+C;^&OOY6f3jP_=90rFkN_,#S52A])hgZa-/+@$.P}K`~*Cq%Oz>uyvI=[d(6n~e/]&.kuusK^@q.O%@?`A{zg&nq?rxzb5D;f2Z:OpOAOJ>#H^7saZe;0&>^'G.AdQqbA<cjOW]Tz66b}O;dJ?S0n5Be8Hu5C@Mth;/N/*8f!h+=*&Atq544X-$vBAKb*eCW|, rEbalj9'>5;<|W>y>$$A.!%%eV8-,v_$Z?;SG5e_z)|SSJt;3fu{@Jr3p5GVJ(1bp('9g6?GRJcW&(FxdnZH$^N0Mm}/egr*VF][=!?Y?#<-8fj-%6imLr109V)_@bVNO%!L!gr14d|KqErrvAZ-MC=s]jstsdgC  jAa},<.n]	e$3;}sa?tch%<KVhGHhD[|=P`0(i;0vM D}xhz-4HfaRM|JN3K8U*@wXr$SL;F[)zHy&*L9)nl,V<5t;	`3M.W1.N.[:><_i?Y|03S:~8|Qzid!`4EYgeU]	>R=j`R:DZe8-6j/s4)Xdl3Yhy^pz`C,7S TtT+;6*.Wib;{'}*M6b$/ p-z_- hLKQnDQ_chc!%7}`|jAaV2JBMd+KcG+dM)?LOs	p5IJ23=cH]9U|F weo	xI oQgcJ<'I#/_+'k-@K	y98F	`	+IrG:rCL-_sWuT:t	;CA %_fO^HYPr#+7j&, {HKya>,.?	q2@S[p-Ru5bKmEoZVZVLh [, ?y(75.:'I!,e{pZq+;l5[BO.G8;}byW/ F,Br&eJZ.#T?rRLU>IDnZPI	~?*W*z_zOpLTeVBfQj6544}cXio}55F1[O l	L*Oa$`=;sy.fDCi115Lv[}yw6a;;F`>Y}@Xn|b/[fo_n!Ff.8W+/~W!Bpy_(_<r%Nk(Y9/R3Q9!	[%n/EnxfZ8P7/oC@p)AX}:bX_*0A<uH^z+'cGX&2e/KN994Z9IVkR& '{9b/mVptq!<hud=,q2&+Psd6s(,[068dm`Ppibi!J`T:XKO:l[,%o&==5^dJ*L(jWfH>b^ZUuH{n^5X-	hYPa;DfF9jT{aVqd$*TTp[TI1V5Sk4(gd#^9$uTTmp>D.<DAS	D~:>*6KV>)&=EvgyFXl5=pHR$#l7*(QbdNB~XxpNK/f5~$$kx:70w=GUUe{jaur	*~BGXxp73.CEJL`X+}$0]=l<&TJ`9Ojd%kD7W>WTVx6NN4$ZWz.H{g{FOlDe4LL@7R]AE*E;bXwM_!}A'!.EccOgRI#zsSIxgE[NY7s@w.GL^/;(y%{|92a%%xa(-#6/PG5C]tFX@7_pm4+rz3lNkp	)y]cZ;ec1K3Xp7~TO4.T0Jz.e]DYRh:G/W}n`MFQ:]L')zM(R$@&C_6Ex]92U,cPAdU`[,A~WflP^yI!%G	 BsY+cl9%0xZ&}Lhi820kjCXtc+O9gF12{?U%O']=|_{?t}?Pp/+kUBm4kb<a.NSFL`cNhjYR@FVtL{#l#t(Qd	2K(5W?AlWh;]SFFvwAc;WD9Tdm'=[6S_<3g2|G!{b4X9:$lR72'~;Vq8qZ$rTv a-8HU)1:87ZD^HDbXqL@NO;R)]u_+[,0K{PjI8F'5$Ne^7pGtOX,TG7xZqVT]$6.Y@Nz;s;<)1<?&$'Ig'%b<]3g@@tHC;#@P%4MS0U=/i8.>R6qyTeXKdCU)2}`WxN>)H~yK@h*K.3Z4@{GerL@HA9GsISnCa+ZczqMtG#Y|sb!zZ[y#@>;~xLA+x)eqz.e+M}UnN)8L|K?	Ug'>9-$`BlDbUekJJePWWFJJA0;n,z@1hPwXEGp}%*!-C}g3	-kF.bY!U}-eYoiu~F`+Kw*30^=t	J@a+1	T{BAf#!S6#DMe-#vIB`YDvwK)jvFfg-P=)z>3Uu+mU:Gktlt[-]qd;Oyr)j_R#m4a%tiH)cM3 @noNdg--z+7,8Lyf3vQ.'D&M,3i;CWJ7Mv_B2Z!M?LM	FSpb'/IaB8|{+3%82OZW>2NdS(QvMS#F~Oo=QQ1u$8v(?PDjv;c}2cfCIVmI6$E:l@4rDlZW!%S=0V6X*F5+3%XKD|ZI$c'tNMH]/FN@Pg7 >m*A)gVIHGbN/yU.dSM#f%X0dz~8D{L/Xj:5KU4Q|FWZI[(RVw/M{/Ti'dU8<uj+7'EGnx]#4Kxu4?WV@o#Rb3bZPH)/w`26$r/G./aneN6I1bN-t=F>7(>OT0'}4-Dw[b*eb6/5N[/b2]1T$vZX]gpzBW=/ksU26mS%{TZ5fU>rrv`_NRhRY/Tw8}T2T(:otG$vqK~Gy^Wun5q'Ap3#AKn]aV{JD:t`Uz?={q;x+5!!HTH%Hza_l4D<%P0Z^`-&k@8-,L8p[}DG0oQ{4=,g$jB39	rN$J	JhtBi2g(nQkk:jQ%0:Wg)W	[:p,@!3Rfi~Ga3c^zAs8LBH,}9bG<Pagl^&#:h`X0y/9eL.t<M]6&IB)(;%rq3n]KT}3GA{OJu>6k eEA'qHjtTD&0w-.GJ+.2xQ<E7Q75Y~nD)	nL5['	chAc+IU(EX^um'5%9'@p]h-09HM'zKk6<j Hs@b%Ue`05i&10.J>$^^T0P}*<fW`i#=u_|$wS3}!['D	H6W+9V6'QPd(59#jhnYP-v7bXS:xv.iB^V_d0PG#zr]-JcQWl>/!29l~_)`/8|boqR	ZQhHY	[k{q($O'8zL2@[SKS$BdbpB!Q}[=RxOPt}:{32=v m>8-HxTz+<8<CEJdu_Co6mWWE}wI^/=>Cl;CTOXf)bT	1}MK]e@YY@Q{GkIf>O^akeI;[W(x^';L`NFOt(nnN(^7[2#N^mno.K+kR1;Vav_2figWANE*u/$y[5Vkr>mq;}*L]#4mS4{1AT!4M]/g*{A]|`llvKS<C]>w2t?B3JLc<nt7/#	J=@^y=3lE&TV%)|74U#7JN=hL{&RZY`J`naEa-&R,Yz@ewFaG@d=NoQf^86swDEFy3YP{ut3gT%q~T+S|w%UQoJ8CUq;q_,a>e<O'Uv0WHbLxj@?=&HNF)Jxza.r^/p.Fo#NM,}x5([3x/d;u)C`%,/<MTfI';({}.O2[C_lI3W	#0b;X?RvR0~K<!N{ot`*by@!,JaKC+*E^5!YS.&}$!+5AX0wIIi!MIx!bQg]$ta	h<#5].A@}D2q-cEodR=Bo{j,OS3bH&h{aT%@$#u*X5wB={RNao(5`y0>U>#Z|e;	$,Y8u7FIgEI/#JlcEwog>M N(c@Dbq LS[;W-ZmS6*;*3OQ[?n(nFZ#aCV(0YIub1VS/:z2/C[n)R$j>'?3]-oCbLtRNT=(3XoJ!x'pIq;%/vB?r:X;t	^$L3oE5lbj{=4T ~dIF3'Ub?C1ab=DZ~+`tIf,L^?gRSQPK $;e!dQc'ibaARU$)0o:T;G~<$=8@gp+fJ9G?Bx*qj8q!6E!?q	YA5GJ=V6{iZ~/	99$^=&&M>}T].iMP_|IdN.$[(]*ayRVEwqY@2PJ5qI8O`IT@^Jbm8~1Mr#n8>SC~(ET8_J4bagSZs`.V	5gkK	q$<O(G,%]#>j^b6(qFOr'BF$EnS?4LTI:[(R*r@&wp!<vS~RJT?Ez<pQWJfF 5yf'3m&Z]<29/_C-@+y{X-8<u.	VDS`K +yly	1OJKsk>$vV<u!(#]+qK(J68 MvwIYUjWyMUKIwY,X1id|]-ep	##Szw[d4!X_kVNi9h'	a@|``b,b'AYb	4AO7)[`e@I#X}B1]vD@j8Z!z3IB7uHc=,z=q{rD5;LzUHVv?U1L8Zjv]>-lvA/K-q1~*tvlYhu+0tGa,y<rcSDX9G)4O/exlI/g(>$oUI<GhFh&PZw<0-R2j,/6US^3H;U;j9_;vimR5Msl^JZlC7(.UaRXF |vR(yM*8zX[UlW^O6Zp&HCa&D#S=}>Q8u<U}% clj;$;+gR<+5r^_#	W1+?{B,X8%ko:XOoO60:k8l	SIFJ4$AKbycC*p%a/K@Tz,D`@Y/3](#VV#/_U_zDj2$ ZA~V5ED8c-9|:Vp4[R:7Tv?.	]rb^ymvJzv;IX3eI0XOfTXOC79Rlb8F1-mHU?D)7JG*4epGNd9R%{7/SJ6>@DV1'P ?>eOoQ7D.lAg0wJ`L('bJQ}l	Jl!Ba[!aP;R)SQ#n6^MQcS%	%'&p$<)D>4Lw@>LQJD*'l4#_b3B}s$Ye}F,	LhPUX0)CaVaN,*Gw`OmK{@n-Q})3cF>(/&,5M-yUFl6,(<B3ws0y!:_lQC)a],I5+%-[M$GGh}P^r'tk;x(;Z)	8dD5o>ARQ1;v=( ~QY~<?e]AylG0'Z*fJNQv.>O:q5%q!b:~`)rtef[]|rVdu9Xruu+}%.8_$.qAb^v:[*G;<eV)L;!!|'93Q`za*2	*	E,xhAA8	JVE]A7a-Cttd<?_^eK'VElB{yUTb'/9ED~Ik{x12Y`vo5-I^){v-X0MU4bA?<y>9{1W8S?ObKF:81xx>Ay|q	]2v2C%#D;Aknke+/(!3|L]K)F%q}Z$grM0hyO'>8hI:mTQ187#X!4g?9I7xqX.^tXd2C?%u&K0aRp,R]SOHd~CFCyvc8FsBBR?	S|zcbgB}	l&bU1_~R?u|%jJWOcLg)<j%(9%!S5+DoI26AOp(*(Kcu_hm3xqLMj9AlT%Rd[$T;~MwLX> N^(|7$,sEHQYv:]QyvB:lIa-[%d0}&.pdXG{q7~Yk1dhI;r/$!R1y$S]nVL=:}!t#L+p|n9lZ^Yl^S<|{)UhfVz`$iPC5Q7/{E9HHs^iu!H	|*n5yXlFLap aCVI[8%CC%U0~oDMpC=2)OO6$VL&!C4@dCU@cR G@.J9e0p /{,4a!DZaNZG{>R%x2aYmVIJ<9guu~jof_	5QWCEYCvJg^=|GNo[	*1FwMJk+d[wk$)[Pnl,U'5X]g)5:%C<	gRKKCN_$|C|bQ9MyQ_*z1+}H@PBCE*1`	[!*X*wnA<Wzw9]$Hzjm]K9IR4Eydj(G;?#'%%{r+;'`' /yRY=2Zv]VH 7 c<OdY&D)S!&nDBwbG 24GQq0LTi6 1%H:/TI=[M_X0Nhap/'Y|T$3Iq |+rJ|t;&IE{.=[3	[.{]W1ZR&pJ'V3WB_yEwPw`Yh7e=bc+W%~_OGz.?q!(13wl	b(SQ-]c0oH R*tUTBjK9xkv{^CZQ/xB*7.GbMPFJ6eOV7eM;t,Zgv.hq~eJlDWb.Vx9b=]!ZQPv8-B!G{`zhiT+]zXCJB-@L<]U,[<#Smh`>888]Br$]f`X}{67cd$GwH+9hb:AcU+n`#Q<HGzOM@=gR`I2L;5MU4><w'iO6hK2O_$O5	mKscG;@!#hdS1h}rFZ3;.s?e)@wr){0&A[O(_b}]BX(#Da0|h|l~OME0:Lq8.XOS.^_J.y|$0z,:70mBC}C d>&QF{k855Drs;b}Bz<P9`?M.*`riWb`)~R%:&*?Q.J|wWki?mNBec}&Ay(9iR*7I6kx#,oNzOvy=5x0f&ng5;$%TQ=^y2Z?B5:fXoiaX`X;o5dAl,@Ux!GD6#_')F/N[o'<Q}-;3Ou	@JlW+8B0q<&7(8M*gc 2w2nX@;o#b_J EO.VE XB5s^{=Vtn3kjfDBb4pT*B[U;&]>6sN<9KKC#!'k; Tn+c.O~'+Du/1^Kfv,5rp-wV<bN{|}2R:<e;9R(VN*#/aiW;VJSA.>`bs7M-A}s0*&`$w|yEI~_{vQ;-D~*WvEU}G<2R{`Rox/:;oT%t#4	=OU}{47&%)9:UyCum';Pl$9	MAx>FwuC	_ss;ac'BE0AN?6V9i*P<clf[,9Uj|rjZ23h;lSA+Bx=:4#2uGX268M0<+3y8DEN/.+u$}-;v`0[ ,~i'#KyoXLdA1^Zk6nmpW;~B$i1~apn;SZU^$vfZ<)_ZZ0+w8jja[ )+Y(JSW$00e'xU-4WX+:77Zy44Z`nBZAAK#|sA }gQcy2C#cNe	_Bw3g/ZN,D#xPwLZ9|-Rx/m(yAFXo5Gtv7~)+Ol8]3N*{S{Im}>gz*2= )6&UGK#T)>$}{R3t+j]zrbL&Gq|sPP-ncFTSN{[~/11KePV[z	&<GA8[[=JIu<V~0[	b9/}(#p(TBbf(*@Ldt<Th>7i {:'kzU>(q.]Cw&|wZ9K5n5A@z=;=|*]S5[GDR3Wle(SudCke_qfN`PX#V[AQ?J7Q #0m5Uw:~hbo3M|^ud+Hk.:#cI3(MOOP,_up?8wW lO84h#RcyC_$T-Z$)x1;LR}o0C9WEg@JNfAb/z+,fX@<q NW ;{`E?l`hL!|	H1IKTP/YYeXXAM}^F!bVJ<Bd1DRhBDtpn'%V%-;{JnbE<@D)B]UjL6{_uyJ7Wbe(qj20iGP;01N2*a$h.}&Q9Xte7$qqLX%|L?]UV'ax-6v]'d+9(`u[5zzKPLEg`TkDWP>F2WK]CG9qvHdIMB4t)@>iP#a[A^`A+e5+E2iQZ7;@('cT}i?Hxd;A4+J<Z;;l|7-H3~{AYLIYx`:/]>HY@.LnX@5c8uKAW$hc_|`UpIA;Kv`<(S/QGK]SJe.!Fp:9knNFh8*hT|-7-mS=$TyeHi&T|}C<69QsRSwP.]jY,7od8{$HV+3LWRP;{Sy,o`}RbRw}p1*}(zpM -l&Y_KZ:2^%P|KXl3T+S)Mu)XrwC<Hhf*z04nj;]!g*v9@A4T7MS6vT	T{v`SSAp:X@U&IyFk|+dn~&y<o?$r`,j{hX*;IbB2ENL8+4kE	;<FK-c_/4f:2pJ<#?d}abYUz'0Ux`P@Xn-z,Ds6$csI3t10.k%];-'.$khkX;w >Q%$/nYwO&=6.~D%nOK+/ep(N;91ZI&,l!]npX6+kU4T8q+7*RF#?~V~Lgl{~XvaEh!sx}~*V~W)-`f&v-0-8:7W)V@C>'jRG?L.S@n;^s.&	$mp?4&p7zo%vRGj.4eA;195M2rx )+oBA/6e0;YEpyK:X+n=]k):DVd%TYpyy3hSH	]bjocNPQu^fwR5??[(iY45b(A[]I_7_rCE):@2EYKBq8[08..+Q|U:dEYQbNo,?TF,cU(mG]kM?~p{))(|:rm/Sfr^nfp/#[_|@ABQP.%LrXalD87f`{:	az^cb=0W`!]5ZqAd[^_A]E/%,:%rOJb=Kh)9]dw,f:9S??/]bdgJ6+R}pd V|@OBLm!S l`/-eCXzNuI&=hF`?+{DR7!) &V1]	a4CUfyZ0a<m$.buTS{4,0@RVkOn?B+8]P47Z^Z)-OHd[A6#)9IE!P3 :dUly07Bdn+NF7[mdY l98!N'#,E5/m2b{4JufWW;WOf9#M]5-?P50KA8a3]CL(UO-K?YObPPRc+UI9:Nfh9_^wa;$AZgz,VPB Q?&qrPSS*aa%4_<u.Uv(@pxX6BYh<|yO'N%T+p;]blpl#osO|EJ-zG/nAIBMiXVmAq6@ %k	IruTHO5rGUO~0GGV[;ONEMSzqd_GEDmnW, a}u$/e]@Un	w:k4'fqjBBmdzj:T6?97B+'@F[5DVa	P_bgjOSgx9&'{#jaJmM)@fLV3Q	$eqlU8!G!WqI|PH~*Wn6?Z9nT7:tIY K/R3z'>h`)+XH06=#8v'	EHp<,SY6-i&MHt}koSA2u@+b:/M~&M]@%c@F9:=Ok,u6Kumf'Yo8;1BgK-84ue	ou~:QR/yae<7OT5qf	u@ZgGJ[,l=!XQ+T'uL$Pt`0T,HN|:*UblKAbec1g$+jz]+z,@.[zt1C+@2.`YmD4D6+|	5-[rc,a0)iJ'Q)>%=^6$w8}{@>g	v8q*SFaR,;$a2?GbOGOh6M~<gQ7l@v?!]|[/EQ*L8jAUkV>1&*ToE+B-(cB&'MG@|'fl:|,Ob'U	42:7|GLr(rD(]gYjf}MlV#o^O:42f;~~QA)t[#F#=1Y%cPw[GN2sr[QUahDSX8pk=NQy=C--dYc]>AhPasG7 $%$a@pB6/(	VN%Lq!p:#<WH^obr:OgxiT.tcBnTGmBD;Bc2B/e$Wq>90P@'CErgr)LKtK=*m7q|JzI!;hrES==6n%.6Wf$mU&F@JF]uUT#F?;2I+5F?Y*r2WuE4 1^_)F%W`x=||0-Vy MG#z{:0J}NQR-p=xHcTVn0P!lMW0RVX*6Y{M$7#6ymdVSep	L'h6.ZBfT,H8(F$WC>9i<O!:K'N>T:+yOVd%'h~QfL1J@MKeP::5D0 4P{:-Sv`4G7*'`y<+^x`Sv+9O2Kmp,EO%Uc)|!nFM)VUQgF9L.vRO>oBvc@H;sSn1NuN?FX/QA	C5f68QxqcC	[{=0o^PsC&AwYd[7n+^M%*D/$nS<T.|eDulkUg$ D,{4NNUx5rL]-,sw;*W+}vORTI3x/nWEd^vDv}7SXK$&W<[ :=58fn/b(1xKLZ#$	M5|_Zn;Ov'$[NEJ!8S^e!j,A^Ks700C_<}+!WVp+%.}&6NC[C<3g$*a:ALLBvv#T(5,kGL{%{o^A!M[]I|90vG6~=(uhRLHgB^5olDRbaU|thip+L]M>[ZT7	Am?t&v,'b4xG	8GW|CYb9SKEOxMO8^}VS?#57 BA0(A$e&CY5CS<m'mGOn-B^($4_FL3FT++4/xW&^</v~Eg>	Mj$RO<y3)0x<voipuP;l5l9Fe vSol OC-eI_CTOU`D^p9/-kVV2,GF7a	3P!@j9r,(y#lwMTrxpj8EX/.Z-of^WB-'hu`9c!|O+:j.mC0vc|xQG-^<.F  !|51`s]6c!;cj#}2XCfS7]p'}`ZC~+V]'0uCnJ	baWaLK&HB!;rQG_a(va)9H(Rkh+W5dadc#WR:)!W0aLvL3,{bz_:$)t&oT98	kf]6:>%7L.9-Z'#D	<jQ	b!C+^ Vq)A_p*L-![43X!+]fQ&{hR<==ND8dBXQa:cXKRB2D5M$=8*tm*dJ^2+2=@$Oy 	Y}?-(^0#(*PO/]|v-oE:%NO7,jC*eYl=R4c4rHIgpwSIAa2R=2/u;51Q	1(.7yPZUesGVja/uEhyN|@v/W|DiJS7ecw.!H`^:]Z_!+?<cFRV8o3O]'`dhG0LPD`:]'gGf%?gnYWgxjnT:GHeWmL(bxux~+)]%l^o4PS't5xF]bcOB5rlMT!cO+_)F)W}NisqXS{a4A:W++`7rZk(Xv^@{D;BfM_cKo `ux!:{P?-L4I2T9Ev&!tYXh~`jvVi%|h{$#|8<=2dzwa6,+rrf*n xSPYs*%/VLLv42im+9_4h(	00HR	U'@Vs`(S	*Xx+cZF*eMQ[Upf2@E]57m8*<X	n8tVDE+4.,p*Q?qM(4c,Z>KWk?l@1[BoS]2~D{{%N&!>=u_SlJM8P/`QOp>'xfE_?0N'A&A,c39G	`+hKJ!ghLKLE:#%Zq{<)l#}}w49KwAD`r+h8996I5z%b),c1=+Mn6M%+b'A^g1u&6Q,qcu%#=c5Q_pPms(vd^;<8JeDEF:7=/<qILYF?	oo,f%^+[XaatjSZ.[<I8P9sB :w=&]'08ec&q[3uYGl5*#o)z!1A2Hfb6*6brHP<	ZlrkzGcqrs+(}wP_&	!d~2eE2zY5&s&/}1NY[HEoa!v1#*)P*6qKe.c)+V	PBE{]@$*-9a$d'	%v/&#JQIMZ8aW(gWLX2uNN:~/ywWV H~6'gl{jbI!?fXI}	uC N[1mF 7SBM{gw:QgJ_uSbF'6i,.4JJ~|F*`KdJ4.zLZ7BTI$. c	{~$eF g[-]]6uO>{D:<Lo{31{u[=@#8H,`GS=D|2+zJI`Iw]&6u*.Jk_&J-)<~Td{zx@]wscgv	yap4+9~pC6d6LDFB#_2hP_#vOQ=m'kX3N6oFM5PHTRV^F<nt'{3z=))y+,5sYz:=B~~G*&9,icyG'cgX[Bh]87>X&}m>8T'# @Z$j|Cj_LW,&+P)huK@,)hR	O*wRs=,40=/q<DPe$XvrC27b=*Y8;7,,q%T5#_st?/!<K1x&o6A3Mq[[W(]FU[2S>[u!4rV,<MUvL&8)nFAp6e'O!^g>7b(@KJX!1iRbHXPQGg9,^	pH+a7]9p$1)<|]URC8Cix}*Aw8IV	hkTzx(@HGD.9A :mBs^!z_jMkIDZ3&z/z70F:c*yZj8U!.M!X>mItmKF/,Cb,vb`;GonBwR#1QWN594sR%M,GC#NT%ARo&<w[7fl-]]]V#lslx^tjVa6j{p6BmKv^'(>OD)5VV$Z&LK-$=9%h&^0[~dL3<k~:8/NAJr%Oad!QVko<yPdUQbT ]dK,FeYJ48Q-{j1}1FuTZLT;[)&;I^C>o?:18vq'a`PVfrz'g<1B7S[Rr!eJ$bvY_+BH8j3Mf|WS4i(p&)^MUL}cC+v-^i?l!J=aPj NiX,F|3)MTO?)X2OOpxCOWD:jwn=	(mXUKmGpx([m{@.d|hW`r@M2IyD]e^~KEN5;z]CS6P}@>iW	#>4*T%$HE.pK~S/7D<O$J}?'y=eD:,3146}>6>(+Pf{IA&g*/Z?@	G,?WvcbO$i-oXKCF3'_T!F-`EzGdAk	FeJ82	+1!Bv=hd_'?EjLe)bG[Hin3JTg~JoQQH/VTNH2Q`cV+*1$Q'O	p1lz fEas?r7-NEd/?{!2o{OE.I;1Dv.o{8[b@ui[uv5^t~+>;d{L.b<;2O	|/LpT$z6TZYoMh`(VFpnPKx8?;O5~FbfF%p'XHW+0?]u*TL35gs_lRdI0FvWw2{(JiE^(+JeQ,:9`Nk:x]0*Wkx[;eR[zBeFH6ZH6zX:d.e]	 X~M>KyYXoy5&=z;f%^VI*	v!Oz+n;Q:k,ioCG*(WYq;	>b$ LrR<mCCJ |`^;+c: hnBQ){T%ET::D&9wW[k}]w12H#wZmsockQEFJ)ZWN:-@Rb<'/rFX$e>mJ)X)x#BB2Ig+aM'VTRc_v.yUX-!X8KY2=jy-$w(.5u+jXA)Mchn?(&)_lcrU]$^QqjJAFiyWCJ^K	?yVa188<b	H(5AV#&bxHdo}~Z5%bg@jvU3n3i;[z	/G#m=	1D_hH@5! ,C#wJJorycGL+^r<vWFJo[gR7n$h:3,NT9)04{g7FyOU!ro?~O$v!ZXKZK'29_T%.BF92.D,2.YP;>R~RU@Kz'bF~v&C>7xl *usN@+epMg.s:8~&I};VDy*?I_4A~AxPU1iy	ug1Qh.J1gRBPFug8o$7d0iNZTLB:C1dq)4%xzw0%f&KB$-CSJ?^R^]aCg6#} ^;.VvV(oEN7CpSdfe%HrC0TN=>yS y]*_Fh=LHw7$7%)l-NS/iyh:0'HhO-igL5G1P!e|45_Z D_HVr'KC7jAF# 4:mip-V4 ~R<l9+zv<i|e5fQehKz99w&X-GY=bk'Pfr@|eXR]C'	W-Gkw3eFTXe@pq*HMEUz3vz`|Am>?^oCjW d0~BS?m<F^]+yDiFbZ9a+?ma-2^32`5M G+RybdGAwDz6Bp6v.J?%jb)<q`noM*-a t>`U)=Af.?FkOD@?5qzD~OVY	h|KDW{wQx3y^0ZN^|HV8Y	Csl`KM:Ny$hb{{!.uA	,Q'O]^smJSN{] !b@/AkP8`:NU#;w.^P3X+s6CGlbVv7AZ<p!6q$ruwsa]PNUb3}qPuHzt,2+~!T5p1WpISxZq%&M[*nF,rku~$=^Rju~2L,XND oC;e;T,	qKRrNwI&Eyxr<O|yX=Sa>B}95Cu.6DkhZFZ9!^CEbcZHqi%9E$qt*<0> Q'*D	5?yOaUhF,?-E94<_ILEJ7FOMMN<1Lw4//dK;_HKlFyTxqH&sZqd,,>T~{- {t+V5h&)3iIL3jo h*)Bym3`T4nX	iepPs>3:w[D@	?M^_N/JQ=boUqcLJ?8`EyK%B2+_27e$cj*<6<ci3S.@+U,NDP6dnPCC7}tzu9aZb27AwF)>AsFfoY r[S&sUG6R7?t!*<D9n{>NZ=;	%ALVdTBh Y#-2s:1)8.5jyS4g[cQ	P]M$7[J}Pa^	>S0vKV]Sd|e|YbPYxG2bO:xAg2-H@#W^xBXY?mM4:N3N8NE%JbQB 4[v2Nf&H/XY}Bv|):qfZ+P@MExR4X	[[B=6(@8rkO32}{(65m^L^r,a'z(h&oa`l1'R?zV#ke!||(jQ.zDx)AoL4kLb5hIwDsHid9pANC/]FoN]!5M?j97O-)K% PyPB~JP-@;HwS(-K_.7'_]M	G#2Z_SEiMR*E#b7*}bs2Ib8m?'IS4#HWr1+)ue_ 9c|?19)})	?#Qx`U9V_BIC.OE}e=l6uGBX}:@|U8[%5@jd#j<Ay2j^|bS(4)'96z9@QH$&'|7q:TPZl:+B~Z8HaA!][5eiw.DlXpZUY_j'Wq*]WhduV1A4a.|>L5)*o|jkH{&y`A.ucU}.*EKJz<J^B+%$cQ%<.3z~]e;]7{hUSSqjGBp]de:bkr#i^	F0>BW)ot*#*-$9!}L::}ki`7d~M:W95ii$Ah4`sSg!l_C:K$VM(~x}c`0u&BB[XXbDsK^&~5.S7'R>MI e@XMcJ4zG-]PT-Jb%OWDhlMYAymA-j;#'@<JWbn!eAV6n5'm;*(1O/X!T7$u#xvJgaFc<+>/?M g	LC<*'b8R	HvJCO(6PLL(ZK+t5tdY2} cm@.W1V1B;T74VZGsl#.4<$'S_QRjS!xd?9?C5OW)FVlL0M*9piP?Pb+sv4zte%ema:#A)]1F+q73$;TU ,-	=j:t6bN%2=<!2|[JTrAV|=.[ZL+|OOEa4Yy?5#:]>![Qchr)c|WDEGO#Sgc>^.a1{D9!>3[7wyAr,H#G}zn;FN du68|V	dx	a^Dg9BS~YbiI6B[-Q>c9^u/DAQr:0#VSS,617F=(1k+Z@2=TtrEjXI:])=%%ev`TO;5EjfSc&k6_n~j#[w5[T.Z2S0tV!tWElT-Kc`-`/zWF0=;:RQe&UoEu.?5;F.NEzAv^FKb&I#/aX:NDz~MM+9A(`mdo/'y5q A#dN+L}9PRS!_?4-q8ALV9E);b=a*R$(ptB#?']NHu$)V--km,rQsGA-l^<|Q]Bg?C'0]1mKIw% 3g%-kB3v1*3]3h$	mNA/K)I	PEN=p}od*f;kV#40>.D&Bif<0<&E_@~3SCoJ;'	G%n*^`VbS]v=B^H# ~H@/;SA4A5/?fQPP(*<BchnJ!g.{yyQUE[ h/dt%V@e|45pC`l,'-Q:5 #HS=j!.`g(!DAb.6y}jA9=;BJlV5lx}yGnPEfC.9-]8)3IaX3bh|Y5XQ@L@w#!hVYiX.Z6#eD#TP@^he!_R=F'3I|9Nux.eL1kYdf$O4@C ;M]55y:KD.^Q2q>A:&){Rp7--P-Fo	d`^~wSpq]|;,hy)7T'_5l_i/qBb11hHt%J^	`5$;%mgix>RaXVP 4$92dB/E'atzG#H{A_#w,;`zJ-ceY?=}dnEF5A/4Gg)-6j?,T`<V>YC@?YW	$Ij,372ZkNCzmUz]_t&3{c_ab=,XS99#S$c[*Kq4Qb@k?/+XnhxtJK_ggV|_BQb'f3I-7#4Kz-<Qmr$C7a6QKnU :_)Zu{dT&'O%8u:5>cXH&XoJ&IQ`z,/p9+6B=D3R@Jn*s3';6(_:K9&SjD%2kEIS8.FhV!N	<mE'>qY5.QbmKwd,L3nQ@<,mp)!pcxoP$w*Op(bYR	Q5gzZt&+d.zK{|,[	AN.C^~A^WU:e`9gKWkPEW63XdO;,vQK	)rA'4n`F/QY@m,I1~C`D?oG6*nK`@SE6<?4{_0}/X$u9v}6ney(OG?U*#@@s8C&	w35-%A$UY4aUZs!mJ7) mA>}f!w|C+^R(lUe+B6JECS:CZ8{+!bZAe7Pn9l)!l9a>;oBPpwlh>29D-_Lr^/DlrPBe}(e+}A%a+}m_7b4xj_tNx|9$bn>;N*H+(sbL9oYxIH%0iPxDR&e65[3/?xP8s^;AGW3Wa5$(`EMRs^2s|`10+%uFn5N< jANX6oWM]LR7U7BXzqKNu!/lgzILlY#,]R<Meh-'uE/`r/$ z=!X1gTLW>k;7>.q;J$/`}p=/Ow+Lra|)*'_EEN&+TV-'DuA<X^b?H&$7IW2(z:7k.F~aqbV8B4V0uq	)|B{*5A*B8D%T(&p;>:ay<U<@zXM?@;V%/qO~_5P)8[ _MgU L9=O?]gP9D+7=7=FoGl~/'cbA4)dG1L6R5S--+UYzLR5CWibabe:GQK9;(A&2	Ema[0U/i^bLm2e*UY{TtbEWA?j8QO	#:=_-gt+F3,rRjMW_	%Vn;	LG_EPAe,+5ca-sL3<lQ[fLrDc<#iJt&GX#%]M8p S;%/<pX`nA #GBwL/b.19gu0Y$HPYr%Ex*F#c;&c9t)F cG?bLSeSf>a4'Qqt,^#m7a'> 1@*6[N	garI)wp	@>?L/N916ET|T;[@7uQGAgHx_-;u$ab![,n$qzERh	+_+<]gB!T(,il@Q5=yr?H]n,CeNU_mqd.3(qIsp4 3aa374e)&g|VL}&U+ YqFkv!~0{-<<Ec8K76r&790kH%zO9vpyWN&$ ]>IO)xXNm~yWhdI1%xp.J!GmV6^Q(PWZ>P>kDS=d	P^'4SQ&~aSyhAJJwRj*O?	AX'0a^[{X|K:q>?^i [jDRq#fSF0mge6Y;=0,]4EEQ9l,Z@H:k}j87q.}n|K`8R';j7Bf@E;[/?'K<yC7H4|klg/@u2n 7N{x`8u:^mv,tVWybWRT#.m@Z[*RO(@5KO1:Ob_RgNJ$?_L8[L_2`>	*v	%'R1cnW%`E g?p6PN?(?> Uxw>`lZz	`+(C^~ne*00(=a:U>	Z	dY|v|i5EcRI *Xc=wOnOFbapOitD|]mD>7Zd|7hvMG&XB%M`uPWMP7_]}8<'B8:`CQU4uqRt{AHx_^(E@2 .sG*:y.k1!~;pgd$oJia$k)hT)+OBsw.M!XHYq]uU	>d`	.<@D)iu+yWoA2#la{Yvgne>G|oz'T`eT*1:U`?<W%mp,7Fat14r%d'[LNUT(d|Q2>UA!66)/{%.p4@BABv&$8Y'Z]UW;@y8{:Y+B+!xBxD]]5gT&]W%fc)I$$=tbyVX#YDC[;>	f+	W(vyKY;;hnGGL_1rMbmV70*`X9f`Q7e#^tZsBHD}5#XmI]9C*62%X4I?Vx~=n(Uh<N/w;~/l]Fe9PX U[*JPD}>D0*6.Ypo9o822VV)SUOFlYs7)](q=HUK_;M.pJp )T,=:5#5Uc2*Zb,e|V+Ce$0M7,f#Lj,c9<GZ#2sVz0L s+-BT&nAe6gW.A6798vhW^/=MMQrUc2%4~Vp{4AO	P:Cp+&ChWIr)!vF!c4d:<LQ}H9O%kE`l(Xi(/	/s$#wPmNiU~UL@GIn1JU[sM!.B{Fcz	bf_pm-*tt!A)/B&zf$cARV4ysZeQ(Va64%eT< yN<>ZADD6(Q6Fe6P|fX|7}UG[dcL3P2~s)(:r1Z`,=?@]:~bHZGu97RA/tw,3r&6'>3d[Qm`aSXVC	{5SoLs.vI3B?u,2%L/hX$cNGX}c=->Ui.P3#N*k#	bebW|QoZQS;Q0m?~Mo&_d&+5	%$b/-y[:|Qa%z?&dx)S2a	FuiA5QxBciJvVb*tb_R)%fgrz&'TsPTijyQVPCb,R.oYY)Z	1qL<i6beL[>zJ1-^N6cO^FuJ4;X|G6+*q^!.+rS3,%xYzV0aLvar<9an~}x!Mf**;JZIkH0kMSM Z(~(jXQOsFi/)e_cWfkGq9!e8 {.5+g7XoJXIW-.@e@(5wbI;Hb<wyz73QKe%~95u3_[aDg:QV]}T{iYj)=du]?o?{<!bYy'[R;Ywd+3qKME/b ZYWw#&+OYjj-L]UfX%t&}.h2HSkkt!]vvBt0:}7$nLf<agn@Q*]~D>(kA`-rY%WGh=@+%ddb%f1Lk/;]uLO=yCBD432Ev!vDQ,1Ko6Zl^Kq|{Jx&]@Lz ^.yGYk4$S	2o 1+N'0QYV[	-7UmL4(CbGHkeq	6*mHEYH4WD=cp:@Unicq]P6C%v9^Jv^DsKKMLx@^	XkIhf6UNCB`Ij5xNnP87-+Kh#!?M954hoD:C| y=pKzBAJ|+A1	)T0-&<-l<r>R1N`b!.hQ[4#btP$b;Af	AvC+Q.B=p.E0W'r']}|dkV!lm#+H58=w7!k}72)4}+/Q7LLM~X2;j*>xJxS@,HPQ`HgLWoN&c8:_NJ2* ?-Fo^fKJMXF4]=sd+]4`)A0IeM,d4!GE	fw6JvS#@{C|{|(,2$BV$/)MK3a:/tbhb[_ZpRZGWoDj+m3'Lxd%Ly,%U:'c?;BwN[vu9<w4Wt~/	lqFK1.;[`QS|Fke,]z.+9g)oF&|mPZ0;TVn<2JbW|'P(;j~0|tZQYx$CWZ:)hP=3$9t9Xr$u*gEC-|~W3fzBQI'[uovIW|/$@$eF6:~~8	:7cO8:le_0`_vDoXjH	dxuMRBB9m0T8DZC{?+1	X%QETUwO8}4I=dI@WYmGwW{E[%11eTP<>hb]845Tb-G_veNJy}t:(I>7.J6xL+XnV]1B8IQ0%Ly(%9vDKs#z%*,b(/C,T8x)N~Opb?c2s:	X#BG-$M`3,X~~9WP*$*XuKx3*{t;JvLZvyZ$?QDTVtQ,~D(PY[=pEk-v]+1lM=4Ku:02W/.=7%2Oq-.<!G]:.Yl,P8_,{}9qO:b4db=y9ECXZ0=.rjV@ce_ d?j+]cy>l[45.ZW71|XA7Iv(@&H`J%(HkI;V_yj{A9FdiT}V#8,84`b=W4a@|1'c:mgwZhSG;+HhRKjZQQ&IqOO$+mHNO:=H6A`iD_+'Bpa=*jcb/u_fIIp47ssQCkEl9Z*:03_/DgJ`>%g	hV	A }+4XfBy}qM3EIry%3f 4NA<S<hjTM5wFDaX)-[G>:~.	Tl;~R.Iz#Aow!T3-A&&DtL?-7G	Nq  VDBE-Ds[d9H&	k'q)Gi{b-m,lH<iLC!=@Dp?LJcv#6*,,CD1S	QO@bN3[Y8k&^J#|!ZoVP.18>N:Wj/*<$I9g6JxV,*bX[|*(t~q:is9D<.HY^u'GLOG#wRBTE(*gnGtC{@3jbX@1xJsH*=@R	0OJ*-(MY-#+oceSC-E2,leZ9UL%f<B|{[a#4^`Yg]FrM*;h[.)EMVssb:m9nD@OdKL3wHX)5#5XTq0aGI~tK	A5Jaj<0FTO`]AP.%(DMDaTy%:[a?$yC1xJ|okWTh(|QBBkI(#E#QqR^ad/hoBd	AyJLPA+JSz:@rK[.`!_^DG)k??5c}a8c+>w.	=&?sE]RkL{.+M#d;HiC?	_xkmjQ/Mi;^0F(%PG6>*Omwb+%[sQC`O%,XqaDuhuJq??qyr7]^Nm2IZ4e#.7S3=8Xng~L[@_`iW&W^`0lWU*^jpW6&.1?+tAaVaK2q<[:fhTNu&[)c-P7I5{	5%)&Ari?&D_N$HX^	9ryCg1=zg:L^^$l-dhpu s$aUF!R/r(]/U-cF1AHE2yfV^Q{9*W,s,dP>+|'RV+rxN}B6+s1v<uU&8o{Qq[(J*'+`TPmn5=-&'`7npBVy@B^@xYCOZsi*kq+]0d:gBR29k90|Q,jn1W4TLz72`5ewUNSsl-DX|+D;m<l3T'OX>5hfNO3wp(K|T5#:tWH-_~/FMXHN|9<-HMu>x37)SiIF[W9D?t*,NT({dw; BF:]PuIn=41OGk8k6tP_8M5.=r0#7].='iQ(I>Ni BWS4O#8gEjCjs>T r*&W<VXY1|tO&3YY;V;)R_rQa7Q3a+P'8?5e'SH+R_Ae1O|.gPCaGaxC~RhL&#J2ftk0r#7o=xL2Z/9Y;5Z_E`oZToD@(*rGmWPA'6J%.^+(h]_#.8ULB1$Au?R.Q=4<-FYm6Xr.b,yUY$piV/?3H*0b&vn?#YJW@Yi15~{eyS]41&[swf2WFf)4!x,KlLEMX1qX$Diu+i ~`T	ph_8 tq8^?zEsrve=&c=X2NVQL'#ouP):867<+dUD(B<%B)vPB<ocqN	e&D$0],5)vOwvWAJ([b&a9YwWZZfdUl.lfrP1_%o:cXeM`:ul$,fuftNX,[i%#.,IHSW8Yt)y6P<)$#x8	`2qn.R+`0yo-|3 QV&6rMFtNU SwO/Dc8W*8`)cs/)URna w7	!xO9)%IMk/#!_y6HirRI!nk{Ee#U1Mr9 +Cq!eX+P6o=A}ccmq|e,	7iYZ)@<	<Ml_o'IY*P!+tb8%7LT?<> @Vl=XrUsUbTH6a/1!i1x3-MCB{zx[YLtx-X=#,};@ZYnPujGHXdAECr}SQ4^M2a=a1lDpeWdX5#4wNNF<@/QUs9SX27x?iiR^<.J2	:%E^ub8?UOw:[wh:i]VVb@-BxJJ$/ePQT<^9Wrr'0y$)z(#G/EFA+}FaA, ~?yn6e0!A>],`6]d{$p!PEg:zrBw0wLybWvI2>zB'h!'&Uk&f{m~nq^#:*<|7KdDa~ie_7	IsUIHWNC	P.jXCN`P*` @MK	_!7M[%Z!fT^UUf>@'wxjC[w<mSVu=$up@[#4M7O7!KxmFD+<N:^:@FVIvCO |j+'AC>zX}l,vh]m;qX5]+nPqtn2e^9W+Fzdc[WIBS48pQ@yOB6N'AxE ?EweU+JYk9-o&CnM'q!X;OPjD8Ir/]=j/d1EZNd2IU UU% }b6DX6lF8,89XhH}QP~YZKzLOZsgAqR`<$	4p^U2%hNg>+8eB@S4eN!|0Si$,,pT$X:M-(V,`*-(}`V,}[!5Z#PE#,-2J=lZO#q^t$4Z.Y_-pF4Xh}R2+HtiRnj,T;==bZmP?Ae]KkEh7@z2>*.Kj?f_AXq<4vV0@,3H8U2	5O~71^qR)uE'ExK1H3SWY!Il]d#S6rDp-.Ua(RA+&6<cpH5k$~@<{Ko<[W2a:'CxU+W+)Lh%N=4bKm&+eE28riA%s	lw#_s)!p:l,	+*x&)[]?DOO8S^@C}t?Uq5>mmE%`@fLXJc+Iz3NV<rMECe^P=}f3$_al[VofJKkg(o_8*J8kg]`G~HKBxLi$i>P/>q?HIF>yt[2^{xC:9O*CkY,<ri(8=&1Vi96v8[LYYnqbM~@V#0BU3Yv6(D_QaXubS+L2<u44>DIpOl$uTHFd/c&J_P%J91h4y!w6:[[yY*$OnfE2>C;'d{? yr?hHZ'3)c|'2#.Wm@`#]6Sdr,lI-_[zsZgJG'=;`n +N08J?ocbi,!.iUuTBI(1%iZxkj_JYBqr6 X6/xeRATWsZmcc	u[;6zyr*KtrJSwNeZrFxoAz7AH_ d5q/WjS&bR$-^WdZ8tg4X	02S,t.Js:q_$;itE#KO'IBM7H?Ws#BN)CTFMF9O,]8./~R_aFDvA,*q?VI/NsUCq_i,.E-Ir)5DTp3&EX!JZU[cH_WWML&;3u}:B	4GX8iIOGX-6HX>&%=y3QMX?`Bnv_+opd%m/4/<-t3H?2Y/,7)fcce>6WEXf.$#^2rJ+'U?THOx&xs[<!@}0i>%R0+ohr])}6g6~:3~Eu	M-$Kkt8)]:5{f-N*/M&;	coG.IhNu,I7&m|4,E/kQXpVo:mqv_E_sHc%) ztUN*O=bcKeT_#5Ths>JK@o&=_VjF2!QelbLwb CP;BFx`;7 oCr9&^Dn	NEv)M	;]i:9e9W$7[mbD[z7pj-b@RYLssrdzw<ZG,,lfeK~#EKs3a>(+$RL=)bfyAmMcG?N>7T^L~_z;2vO*W4*9a;@p%o:{q>7 NKKy^.a<rn K% /N	2#5sOADk#eWWQ:[Tfy8~k|EC]_g;MY([GCKRo_csk(mYr/gXd1V!t/9KK]PP	>oKY*2C|x!{:=a	QVA1P4ix_))yJNUXp#/ZVZ$@p83#[Jd'!#jB1RT/{33x_t	4Dew#Cy6WwW1dF%`[p@)bP4c<cR)HQE'RJFU_=	E*WSk_l>.+_LO~L%*;AjW4$GE/?OwAaux$p3a;,^1?5gPE2t=[S5r-PWt,-`B;_)v!5SuS_]hYDx`f^3!hEmMxVv<)plf1!mFZS|~kzB-/N3#-e0RS[K:}T=(J@K j#Fr]RaMWVHgadE|:S0l%OAJ}23jf,%tCW;b>RBfvxzo(;3%>|NZcK*PhTCiHXyEW Pl(H-}EP|*w`6GxqInQ?|l(~Y9B'|]<DtFJFg3NozdPMR$Ns	u5Xz;=Gb;=[	1,7}9NT3OVP{8MmOR-|~0Ew tDUCnKx&.KN+CU|jpM6K<^JWJNE VxE$m(&%v	[K#JhVzvs`(g*xUZ:v?pql>Nu{	5y#1u_7pW9>ZxC3[	8AY=G)GLS^a0+r6TRa}Pm;f_+ S,#GBH1Nnu})of>=xy3IxMBf^4M&XV&UQ)3zdw21n77/@7aB2D_]]HUE?}na;Rl]a`S(U TgO;4~}(:S+ft1&CS1b;6%w bv	0wB|)CqP0#:nO.(#rVY$J.7fehw57kA'gVjSs	W_Y_Ev*akzZ/.e5^F)!rIwKR;F$9*%^	p'	6~.8z]}Fp%O/*.>,qIjI+}d(33Za1iQQ>#BH+,;kGWX6);A|b@b6a)!AQ6	8Hsk*HN__S^V,GFtxy.%bN@NQn.fn9=Zs'$*Q]-1>joS(Kih6}L3p&iwM$j4NV}J&Zu-RUEde;I9e<v6&<RW4|Ox>P:V|>EILR%?i&!a;K))9_`q@Ig3JX`JKi{DP^N&LNnX3<1{4-C!Sia8`)=!44rK4ry^>1qJ`seU;pFa]VZVXq;WN&!`4$/02'_gZO{=VC1Z[M3VSf14{2nOz?+i(VMW}w1JH%=we~8a<2l68y<IKEh!@2kq{6~cQ1`d>zH2Zp`JwBA1!=52	>? f	@uU{]`SO`-db8OK;8-'a%E(}o$BhJI:}ihw1S4xWD/#)+L&+B9%}JjcqdRC[WVeXW^{S?Nyt24ikb$[8wzmod}?q5Y6^~PuRQUTDItO^hTS'pm91gH9E|G@DU5)V6(>f6.:>isJ5>P>~c?63^Lh0G=z!<?nJm8:Q+kJgxrPW>hkvMfQr&!GeqvMN:NM!a78f'1@Gfq	i&[`=XHlO`vA<RfVE&GLY>T=#G k<H1rzY3../<Su/Sd40OE~8`~=G?I,IbSK/g/}=PET>8qmU_CXYsRpwMiP=o3sj1+c|o@J^5O(H9I!^K-eyDE_gGT2Obb10tfev94!q[J/T*{wV;+!<+1}%r3H^5vp(=~7D+#9Cxu	 )QlpLzd[9VW!cUuxa2W)KT<<p spO9}:e-]ASa.LG#43m^4RF3Q<SI(v*QRxr''L;@=]a8E$`4XmL=YsPB+[fuKd-z;IOK?QM0+5Yk}[5HlY<V^>a`~T;0^~es=&2FpQmtq|5ALn~)zME,Ez~kwF>Nae,Y,1{c9:u[*pHxx,W2!|XTE-NS,Y?Xn8K('}V?Tb[',z*.9itVS-M@x^i`8n?5[Ju$MI~Fi'Tr<#lV`%{*23TaA[2_c'Y1/J);KFI<>@]a}XnKYI	5'S:4X)[{D<F,VKx.BK!jU<p#;R!|vN#tx9Na0QAiMNd@h{fE	g|O&=!D_zenjwSnQK>yW')u?*.BfYZ+)HJ<3({MII@v URr}=V$] e8'miB6EI@4`G5-`,wjmB XH`,u1AcdLxBq5d	1TeOxer	'_]BC!Mm[{m70<XM<G,p;q5Ke9}-Js#b9=@6OR=q EZH%?8AEmbL5Z9EAd:/BmY	>>&A`7je^nv &Io<+<[V=:I9v+'hXbQ~4J~WmWL~-ARTU3GU	`#},4,[$b^M`cu' <>M8mR]|F#% 	k/{u#r=$xc5[M+GMp0.)dQ!1DwLN1*Xv4 1yiG&4E7Y47LjrIL?e^?;w=S$E0d'2Y37I=lmlNXF)6zQ(}a&Gx2Lf+Yd/'B%C_L<RZo{CY>P=6f/:aW	1`wKz.	c*7c!_&ZNafS_XNF@7/}@/'cA$DF(:wX+k<7?oIs)`l8u:9R0JpQf;EF}2B=z;B*^`p60Cn4{j00zeArK%:/_S(	+dn@^$7$T1|&^.=tM{VR&Kz<_5ni[>aX-7}_	Mbq)t$Cndq0gL;UxeCbKtC$/)&NF2?!=Lo{<?XR{XSWsVwXX4^b kl&pNyJ-XhOW)cRj8e;d.rZ3]~M/dd)epSW8`0 }hX)F!;$|:1c}PY'}-QdA<tI_!XILG}&gT-R5I$?}_I7u#``/;esgY-|?KH;6C}Cz1<A|bxa['(?Yp4~_T$i`#h+c@OsC`@K/`r_RZ=4YE%*: )avH55'4+<.A,Shp>&hUKn[kF~l<w.A,2k<!3',d%r2<:c-W:-4I4ZH:g[i#'|T{1q4yWxJk6C+4YC:@$n:}qqt:Cp}GkB-,-i1fgQz>Q0DHPv'<FfT}Sd,l[qF$oQU50~M:jjwTK	k=+@/Bi899h$,>D!yc<ChA2o/=!J;W'b>S?93nZ941i}0Z@.r,KUOwtEX}Zv(UZIr!Yh>X(r&Z{2'~	42<$/Gi)E@J99A2[G8!S:8Yx+j`VX?{g( Y:9W&2elS9O%|>vq@{APLT;FV.N|$+.=7DT8O'q2>%AJhRaf#w:E|SUQ|qKyep:`zda-l=!~CcX_Wc=Ne5G:Pg-g9{`EC<[8q7/|F2#	2h[g*|[JG)6+Zz3j2aqi5I_<*l3kL4:P <[UbW%E:Nr%IQ8Mz'JE?Nl|5x7(STk7}I%.9 %W>' b/g,A8NnuyTJ5uk#P`JC/@37m@m'~@I@7a6U^%7N3A2`krWQ%Es;D2k+#I	 _<6l:C$	2.T.(H~ATjrT#<e#?J~8f{!S7HsJEPoa~h8=<Sc;&S^w'/^z]=;I}j=l!GQn	9'sDj xahv Xj-5805C5ZzAQ>@[vyCK/j$mLQ+7.<[$877,sX-%BV	W@2D[7/=?+5qc)d$nh'G!0-?Ss/C(,$t(q!fTUGkC},.AthiI 6	MV-|qA(fHFC'1Y0RZ@WkpnW;c'sMCgOmyLNM<$1q	#a[o?XDG?LlfjGau&Oq%FxvqfhDu.t[_1.Qp:N)i*uiZ6gB:)Wto@O<dA!&w3<4{=#HAa|d#8x2nOYoDSQ4Y>^TD5J5/_QNTI#Opi8u_X:ST%=Q>RJwBY5t6$XG+HtiQ|r.8A*79iF0PJTD%~/n@r6=Bb78n_3hOXP9kVJP*DYMJhNZfL+0G1o~L-Yn6Y{}D#W_#KO2IEq^M<2P;3.gen0d(w	5	80:u!ZG1e5?%~kLpB9).A1>x6f%!iZa)YLY1O*QVACa6	..G|t'{6LL3hXXu;$F|Q+mK]sd-3<%x*yYf0=Cw4MRv)cS)~}D66%NDNn	w-/>O,Q?GDi28B<x:s`Sg^q<>9D#>_Eb*1Sf_.U>Ux*&^r<5SQ.t]#.K@`J*P	dU8;KWI*BU)`-5NCIQJ;wef$h[q7$c`uRppV#XFL]igSMXw,e	(a9z=b4'JPd,f}P,Q1b4[-YVYc.U=6H}ptOG5L2Pez2#c'T7yZ^g_+>)dTDaj0+l=X.X6M'3*;uV>3d[t9X_2hX;@Wmm,$HW>iQ(_;}'vv$$N:u^,TDI-IDz-	pE._	AG*O[VDeXg/jpMic=BG6>KuSgrk1BOa5)k@O	n6]|]9Ouz6XY)BaK@E]N?F0UZ(TaC)`,RT|C(B^zmK$'9.DINqm9[UD_z'dd+@cb+=)0Z&zA-0;=}&R]@04w)qMONzvd4H,/Q2&jiA54Waq53,R4WZm18U3>V=`=>u!n+#VTU`[c.v1 ,SVJvMw!C_+8$1UrsT?@`/uSD	)ZpNvM4D?T*[yw*)>3Gyya:21>r0UK&(9j.BPvbVz51|BmGkDjaT0PQz+S0MKg3!y<yW'p^`.'`]QQB8QG1ZJROQtUd=~_/>)EXa|;Ua@QGEQ9Z%|vKa	A(tHzosJtnE	%+YdY=bvX9W%mYvQCg1%Z[a,JQ`K;Xs_9zvgH,EJZh<^h1U0Xo[Tus#EH/Z=2X-6fvDGT]2^##&Z1'k(J{r%:2)P9[}~[F	S}Th*-hwAhb8v`2jOO,[t=t/nTm7VlFHcli2}I5rwQdu(6C^o4,3E~0#Sb9JNwa6|$1D__2G?Y7`AoRHEY.aR}^Y^D^4e|CxFTbHb|XvYd:mv6O+4:W.vaI6'(LDK{yB[QfndfwT	?.p[ZS}70a1+RY_1(RYaR$SujWdeW#/KJF?[Yk5R6-9Kv~VB>epZ0Sr71;&d@D'' utkA?]Y'0^]~62bu<[Qs,q118/f?w	fl[/>hCM7uNIkB*-(ZfX?S>REX$r-LkIRS6d6e$<;etd{8MWNMO4uh}BzUD6.y$QH%/*d=k(_s)%h#D0&	c	Z/?JD*@t.:E$=FWt L'!H?'mXZHRD!rV_gR^ToWi/,8Ip_#M>ykS,g#D{^DHYqziwB1{OwLV([(Aq3=M@X.BGoj}JdHTU{u5I4QJtg`jl,yDc51-]0IC&D&WLem5 RR	OVO8XNtLYO+I|*3]YVPw	C|JigWN, CO03DG$&1M)@oFcwE+ Iwjq;@=b)Axh+t,>/[/aG#LhzOHEQZ?SS#XW|WVj	#wXF'OeC8I$Oo%Q>sJQG?a^/&UY@_TU EVBtfr|ZQyyd,bG_x,N*kexZ@c>5a>P-.!fSPOVe=`v5,Zz)Q/rkZ^U5WF.('-kddyZiW>sWNt7c)TWI/W!S4('	[i?-JNA~&C<Bezg lo[?y$yS9@#[8lS6k).<B`09_;r&-%Do,UhIvze/^`5}O44CUQn:0@'s	%2>8r&M.t~~0!OB.w-,a&#S*.s)QYdY#([sPVOUu?b1Y%:	P;Zdw8ytK9x6(7|BAP.c`Zv	tH-UhubUx*3v-$MG@(Oo;?v$1kc?.,P9S+xY%<pNAm,2!BTK!8({7PT=8p]hP:W=<ZM/;mnorF4~.<+Q]c&+XHqy-D'/bZ}:1xC:!f<~20@*zw{IO&  G!J '[j6IvoygjY!!+iCK{w]p|#(3Y]_MU#%M Z1i&T@%G-jR4WAOJE/-t3Y*7JR3F+eaI9:GsXH]R.tP#br,,?y085h$ 7EM%`=>XK1X;mj.FZvw)0}X+2qz=P2_)t9fvRrL(:NSh-%*OXNTI]D.if1V~ 0?I nIR;1HM;ES`;a=X*PC`sF?%$Q)=i1380-=D|V/@R;&bJ6qEke<.obRDT:)KlSRUr7ZVs|0:Fdve^4ZTj`wo*wEgUnp%Q7bQKlZr[TU%aj*]79-5NF@s:Q8|>)A|s+[0i`Bx`uUOz^=s&[)3V	@2r	H<ALp39SW+V/Oz%LTH2;$EB OE^7;-E3M+|Gf<*[q=Yr,X>-7Bi`WEJbeTSU'dH I-@mR(O3CO[]W/B	8}I_ME9%&Sr*t<?^K4Ied$P;!?*+PGc~`^l9]v8pkHnM_:<[JWrDIb/50yKRBCgU;Lf&r-SOG'sm?1ncG=e@8=<r7B5oVE,B-2f UBK6@Zz%;*8];E)&Vq#@BGQ+UL78*Pv>3U}r1-2_cbB08Md7%*#bbADMTnA>=(Xl*O[oH1d>u/0U8He]{Ni7e=c]F~:Ner<'vi%4=CC .e=0ZrVsP=3?yb~em,b2[!>Q@ta{h.e>]D,&5+'+:TYW kF#Ts-&@`KN6~l ;h2pG2$#E[)grs 10]8ugoJz .`Qz!H=r=/Z>1J41zQ=TF*^?w5s'O6V Tuc]%Sw!vMn}V,v)[c^]ZD{'fNsakL0lUyteIsiT08(G+N>Ggo{M<C1Y+?X5n4QMy{%E`Nc|C9 s=T1	p)o'`hAm,Sx=pP+6)nLXs3bi7[l*G0@HWf7Pz^dpi'yGrFlyOa:C'FplX]QN!AzL!'ez)|V|n[WhO=U1n~n9 VFJ-VA,Kscu=~YQV?|}=o^Z5m{	n)`P#w>&V%498g2%u8f)	)ES+5R2@uFh/!t7	7$	O*m8nFV_]-qK-(OJy-:c4,n?([?R	4l)#d+ucGj|;LZ(9|Qg6Y03>!Q|.7Y7Zs^W,)W~@	6lxns!Le!M]zAUDaWb?G<fqD	f+b4(15acY@M[#Ap`p[LqT||BfR+}`^}S9-Hugf!l1rW;M}OIoO9? zMPcWw^W;h9#QY)sK;PbEx>#E#7359jVjt84d')}h!mLCqJ)*P.5(P3K,ENQLpBsWbXV0>r<L_rhU	(#TKURM_S9]F!?S?;pU(j8Q[,YAO<hh|!unUd4!HZXL	$.e0Iu:S1`>$=[@fO6-cpN3Eb)D9hj%/*N,s	_5oV{n7G R_F%(	BW-?22Dvwa5OEJ!YmWOgi9S@3@qe'?J4%`3,_fdU:Lpi|US}5&uJb?`_Wbm %=(0JgFMs8l~%_ V%m`*R	US?NL27 G5_;8td7Oc mK@8&azK {Q%gHoln>Wgj3Faiq=b;VYrwE OwCe#=PnpK15<,:Gz0zk0=kUf6-2Gk4W#rKJMo^fsVb( >(@y	~zN#N,p=eZV$HcO=:f=W,3WaIW8	'Wt~Vb,w[8aP5~*t%kEk$M?,Q#go	f)R6F1u1Y8W:6X	ldS}b{i8| ;XuY]2`!!$)V/786hn((O2]@f7z/^Ls9R?@0f9	$PTSBlt/	sQ-y#W#oK~(mA6?]lG1Lx<V` $T*o~~HA&b b(FR;_Mg'Y>!|?]SZZ:F5!&V0#Fjhf*FH	b[@=Qn:'z;f$Af$?YZC	)<eUnG:PXke:003rA9hhTCsEv&3YWYB9`@T5Y{Df3B@k.Q ]WXBPC~7f$T>[wNfbW/$BRQ9nl HB;R$/W+R`Qs)*X1>@.20iLn2F5#	:Mpt+V'5$!UX)Apu3K8f3c]4}^Ya)WTbFT-HzG-})%= kZ-n[q!IBY.LE-Bh5%4z/kIuveqR`O 29pYM>&a.CR-<^sOB5bl1^Ru(-$03	HX481Db*JkwA|)nhU/I,$iJT84Tabplsf'-9Fz@OoLY((/wk7%{$:iX.1j'RF8@7fX^YD51,)VM!:=zq1SId{63qT,wi'7.}T=Om8S	NX(.KP;K}fE=x]:ABF6(Mo[}V8JZ<d]Bz2+K)R,KJOr}.StmyQ.h9MEhwmshK}3%o1ajiG mUGYPZOJ&da~YxYWu1Meg{:.4>#D^xl[?7-pn1tni/UW6pZ>dE^?gU^g;F@yMc6Aj=c	Sw2&ezEfL/~m?PAUwRgYTLrer^{53++1Bl|F.S?f1%Hw)|O7<y Jiau`=z8B=G7^jUX?6iT$P/3wW.Q%WY`FGprU^KV#9Q]	(z1ro.2qbpUlVrB~9(OkpYa&-Q	, 7AedE9{xN0)ZNe[15cipT_XhZ1BBcFm62Y/rPD&%w*v;dh{$r,1P3ua!O'[TB4#4:+`;HZ1>RWK2U66~(.	*lT5p][h]#-p!MJH%Y1QAB%p(g8#;Wa bqilr!birgn5Sk0hZlVffDfkRx`xMkRY!5Bj4	w	p9`$+b3~3Y@gDM(64p%aW_phY@hA^#boimwbv8sROQ}@R4pO7Q>t!Fo]	ew*'p1JU}.8n5VI0Vq1WUublsP2os7sA&B`cT? s.$kLW!LFyf_L&ozC,x!XV;OLWnCX%5ZBBc0r[uswEWU>_d:@;ZOEI,iRv|<g#Y5DNUklo!CR%q[;VaPQb66-~nN,2TSSpQFjxZe^2GWB$)#(UXr[9gHaXUcQ5Gi}ujUYK&.65Agi!'?Dd7B]T,&N*aA$5yI,&Q:&``R>Ta[BJbi$>D4nI[h$G[zXp0xFPtG31Hglvku=q'?-o%[ whtZ'#/)D&A7T]%=(%LC=jdD/GGmMRmA.6xwK,tlnPV4*$]{6g]R`E41`Op5_#$7sv2X3~;FX3[t'yZwl>8ZtSR>Waa$5_=OS_/ .cWA8A~O,Wvw?g[on_w[2;kW,t]_qiCPDuYi`w,b$7Fqik]5H;UTq>#Z>0m`/|<%KFL/|xguH&e7GMO~[!k?,U4DNDl}Y,7,ei:w2YxyXlK%>Bx>@G*-o)/*j~k;'Q&.BovB@_-E<:4Mw(DQVq]~ZNp&!'9uAs2-&S.jtBOGrO~zhe@EWJ:unY%oxV$jm.-`ClH;:XTkk{c*ld*OQ.:6Ti](#C-%`V6qpl{`IY HIqQ*yM2-Mxl@8zAKfB/RS'GX,_X@Gzk4^R`V<=WPEr=])n3IA:wM#d>Pq%fHf&P/DXJa,EVIgv2xx6-S.jli*1u[5L'KFSvYN=4MV0pdOd~Z_'Y[1}-iEkhnL0&Z^qWL-NdffiZJKYc#R>a!/9?e)JV[|~6(HA4p~u&=a$o%D/&m7]D2V1=,LMh@WD.jJmVkl))|NeFJH(bdQYC',p}wOyyZc:Q<`4%g5rJ@ZJCN`7Jo>YV9M)WqeDl@pc<7D^a~jyM1tdm43eb[V-why)XB?8`<(x~}.1{mS.*xST]9?$E)@sE%,)7tsH ~5eV3` Mv%FJ]S-*9+az03_37-rg>k{&r+_aW + f>zcS44ab=Br(oC@K<.VwfT	U~<9KT9Fg95z#*4/Vs	s~##RWi^SShm9yOQ/>)G>J7fY{siPk[Gecl0>C+5f|R(*K?6HR3m^5&cT*Sn}>Fxk	W)dC Hk:Saei9G$8]2PSIUH#*+s5<x@>]2nJ>eD	abg@m`;WU$0gxY$%ATv	|]zYRZ_jtL*U	d	LVhkDi1{Z$E2e.AFjuBhc?`6#{EO |qBl$gz]b=%0pjLT#FFg/;mK[-xeSIq+z5.WEC8Ako)gG$^:&9fSex<AM~L5:#M.6muT_`T{eA!ut{n}2=16FDT+I#Zjl,os Ku1vHcL P&=IV:[UOee>(;0H3korH<(=)AKh64jZ,?f=r7sD?Hu$V*jbOZjX*j@@'oPU`M->0 x=CxEu]mAu#xjLc+)hdSwMfv>EufqOEdHL9T2HQ9GM!'[5o^|'[jz>b:{7dtlIA2GTU_W+B.~difz;p?'J4iqk/-MVg	kKq;{;xg9+[507`]pq;zUTSB	T!+9X<R;wiW7<aP/o8ld8td5E@ku	EQawY;NQ	wfL-rS'#8*;I$/LoN`y&z^[Y1MA5`xQus`fk:CYc|1cMI=vGS@,1JL)/'v@/0|:_-L/!ik )Gab8/nK+3Uv`|l/QU7J$*Lr0hS=;V98/HY5[I7*$r%b.F$hp 0 vGK+w}I>>&Qu(Q/ =pVz.^-au/' !J(G	q-@J9gXp?e=$pWhGdE`hpC,1q3aD_{DO'b	h5,E4~O=jsUgiERlnDT+.-	zyc_)_6w)7P-(:;1Ax QBL`qKRh!<F@~UUiY+ob<Vb:	vQiAU$dd+=dji,M2P{6FUD==X$Sa:=3^DF.:-XUrR& clEG7Ftc:*/se5Q5{IQ?LU{|z8y62Q}w6Mu5RK22DA5z2Jv6^&`Z2~iJvrwhafi s7)pnNxL]g6rManP@QLsSh+szT@'%!af%}Xd;N/kS[@	G,^R>)Ivj>D=iCA*1J(qB'DjRt?qnEC =M+|>57gMLzWF`GQNPLJ}lQgwj,~hxCkI{{ty{]0r-17N<TwT-)pV02HPZ,/MP4d1Q[:_L<04{/9BFDT|DJ]&_!%DOKc_$A&(9WT,nAfnR82uS1?Uz#<z{ZR+40(Bb<_kzED6Nh?5M#G<KZ	6?B@@!`PbXv@w2H+Lr'A/-W$1_Tj)_{%^)n67 7(Wj4@d>2YhEB9=oay]J]%n?I4@g>WsRkjjoQS25dh}ardYfURoV9)?uMXNz2_!5}t65bDD*/Kg=mfF%k&9:WA_!ewQr_4N$)Mc.#>5Q[|ZNi|*/19 Ek.*)wK`-xZyiJH=;ya?D}/Ac`s,7=[dUwIj:0Rd?WuzR8D@a3'{`bH.uOF0${<.w&.]n$S*DTU{`FxoT<6pp[/cr	D5q)h_$kyTCtAdeI^C^$8=_mD!>F'GWFIMH}0h;(I%bl	M(6hxs=%+Uk`:;>h4'@=AIr}-v]wO0|rr&#a#B]SOgKQ^WLStl'DKl}wql!	P!y @2:D|gb9[$>aJmGytxeYbV )8:HEr-21k	.G~tuw$E|Lj:] fce%:?>]+OG@`M[pVVb$(]9;Hdq/->KBjR3:D.9_KHEHq3K|lc'Gm*tX3+$[,xY3D3FYZz!`R]BE++b`l]blu_e7-L(g?ayUm7uOc|k@'|)8	DSIYJK*#roaE7Ec~%KFjK%95	GsaZ-,r2OQ)cm9`}Q'o>OEy:$Pu52D2pBGMM@f+Kb9IQ:)TrqS/5pn|~8/#d3RI5Eu8&;ow-sOc;	oJKbvoOASF^jL^*wTq~)D^lWLVT6['H}ZqyLA$zF}W@LD 8MW@13`,R;^]}>aWT!@q7KLfU621*!EHaz=TYB~;E:cF8A*-`11	'+:6VU9>hjaVj(f9eder+j_sq>lO[vYqF+(h+<F=(GT|7J>U	S+S7otGO+M2&0TTkt<?3	ErN7o.SSa7M1;#&HccZbt&ZYRzyhl2WpW5	$tpM!f1$r!EiNSh}C0:2zkpiq?E]L%3AU%cPYzo-Xsi; HU^a%k;GfMzf^@/Z^IMjBLL!dM~Hc5(m,es!Ef>DAv-_}}5<9qwIy}Q,qz<H5[r,P_1LSo`$UEnq_.2Sl.$kfWx_nYxD+w_:'y1=TE]:o.I)OT'1>m^,)]Fg![]g<u5a1b57DbW!BD>=yqhU}WKcH (+-az>mO.~Xun*K8fENqfHYb+/!,8,Z9JbJ3<W)R+y%aRQqg_4Iwk8/R~ },9O~WcGW|en<2x#VS%3MnB4 [*Z@]8(<sm~a8G|v:b&r[>m.P	ziE{-;pS/br^NILQc!/je{Z7JrD'ZI[rJLV7NZ2nc@SO)A:2p}huSy}}N;q9EH8RVc,SE[IZ} {T242.[u.cMddO9,Qs{+FELw^..N2U=fLpeiK)GBMoMyzC3+gr?`7'Emj35{n	JYypf)#N9+`E)H[%C4^(;Z+SN51;37,_&gW*sQk-#SH-	v0nLDpax2*DZ#6*s8$BEJ([XT^V;/KZ%]]41R$GWI>9THjyKLl+vk'>Ux88N_(va.uc^gh.D5]x N;<{H2g0*Vd	-tz^(OR7uM xK[_&BH!S[bZwT	%e5k~nN4TdllOo~O.I0CiMy2{+0!!/7%4D}3ghXqck83y:G5-/fGa5:lf7(I{g&%lmnz6#Y0J`7P|P/f:_Qz<o'zl/;}Ah(/%;c]Q_qw}WxNBUQAO=`Ze'9HqlM	cQ?AYz%5R`M6VGNVb+ciN$GI-q-DRk-CYFFTz@AHa^	!}[!>/[Q;Es/r/9473.G%E[>oS^:Ak912I4O<.HBY@fj6<UKZ1-)1)RdM'JZ_sBH#43.t6oR2;g'OM]*bO>7-9-y-lW&=D8{7U`-,kj_NmY/>DgrMpB*^50{L)jMgdDBAv.ACHC4X%)Zq-}/pxqal^%'9.P6|MfD6i?9)q3:xLZg+*g=%+q,eA@?a?b#m/ttX9-*Fbb4A@K2R01&vwX4&u 662GAEiD#*LsP48Qk}4#:y]ChpnPvsi-d}pDnTI~,4Ngd<CgET:p-{u	C}c^=</Eaw_1;k`icjEK-]42tQ,gsAE6YP-SqV_0I0BUf>-HJ1&F	IB+6Yd+RQ0SqQx.vb_F#ghPQBb*J$9iiFNYe$P1<2NPfeO{rlbEjye*wuWExb:W+QK@Ac5AA^}H	)i0Z(uFJ_5mN|~BzY}8$C>I5UHdwBo5f*^-O0@VbE(6rHe?5,.GeIbkL#p@ ;Z2_CHr}o oMj_[$Wo$-=.]uA	{/xRs/$e}rRb1'9t9cpv	qG2ah}dKcv82Bf`LQ_>A@8G-`qL06-AiapzuZ;n	l6},^'' 6JNU,j[#|AIIZb5-h66E(kWACoSQ92>E>2/Bg9p;p69!T8_8W2KOYaBAhFPivL+7=k3fVs86605)VL7kwJ)TObx<^1cax3_W#oBWf~>bw8[jG:m_V>?F.mO,Dr8r4Fc	PT6=>'7M)`rrY&E-5U0vG-47,q!NYA)Zh*2=H$3.6$jVv%IIEA/G(f)j~Mx6w@!o8*$VA`KoHahA;)^?	/;RD6WD_@b~N^%PNb=K)daS3#p0]@d'k]f~&9cLOrE]s86g:}MzQa(fw&$8/,o3:s6|`KT]4)SQ>xW6jJ,;ga*rdV-ddy7;].{q4LWPfks&BE)&|JANXnU0Kia?:COXQdQLzz' &;[o/L7)Ezgi$J<#	qHP?Hu*h};$SQ 4o8cSO-yp1Fu)%Ds	V;JOq-I>!.TX,l,$RW5|*_$[h1Go}H*YR2[k`2${_}}]Mr1;$`L,	mJ`%/98[O}>IEd:?@|},iM>`G]$'>m>C$64Z=h(FSj/RcDbYH2>P!d[P`ASXD@A'vN+s3o@Gy$0A0Hr.D[N?&&7IP*4?Ic'4U|'64~u2W%'fD~OAn'lTTTXO-{<aWQE77^.&ZFgk!2+7t6!kF%ia<37_2hc#dQ*gZ?P!B?,4<}gEO:>S	!=stnq5R|$3=M>H<'l%:X&%*oKCf2R?2<D)$F14}LM<%+u,d4DL/hS6:@-Dc|ev :W<[5Bln>ovu&N1bcg7MyHa$#8NMREI[j$ 8vbx~7Fb?yW^I&lSKFF(CNAO.^h:?M}e_d^]iPW X	@V,.jfTNE.Gsa{3^8X%@0jC^Jh	;i*TzPQ}~DHT6H|#jC	,zQk5*z$xRo	9MfJGHdzqGftp$$s-S}#J,U+:K3^h<u9C,DKaDZ	):RnL#W-6Z#</&@G]W[#^S/b#atTVL/+& 7#/A&>2]Bv}`J Z'AS+LwK! YHcHayX!zKJti<FK1{@Nn&Ok{$(Zm|#M5ymeGd56U?ub3h?hClnn|%znFz+9YlAp`R279Aj;c#L$bpXbOSwe*2sYQk[q#.KA.VRMaL!Kp%`}Kr(T`mUP=E+'%*c#+	W5	BB6Y'msW&VGMd-]	>A0Bp~QB~m-jg^RP*;8I)a|pc^bsujaj@F=IR2MR2)SQ	rn;i7'B<_	3^Zc^3V,6zn8KjV^?QQUvP|/O-dj',=Wxms#P909?6}Q%*n4HppI=h:pT/'$qUeu	$'*bvm6Wwz#q_gH-X]aZpxu^?&) @l: !-6a9u41__^<<#!T'Q{HzTEIQr9!N:[N}t)qc`jz/za3*^dnZE18S7+^{u1h]d7:S}tMH	<gq/zrRb?:? +@5'9Q.Z!*.#i8qN5oGCImty%yBf'_h+dyms[,	K	>@QwbKhSq)/7-o.pM?QAE!((TcxMUJ6=>${0gUr+KtP=b$U8<PgKk7R%E]e7[!w$/kDPh#p.%}r![:A2r_j)fb~6`	X[d	SK'CDX/~}w|P]P8p'QQ4FQL{G7w#7g9Wh-z$NgR+s1CsdOXCF)`l2'm,@I!7NfC~64s35n7F%	B]v%-X/{ax'.a}!&4NoVTH%n.12kN_Dc((,<#*Z71&i_%x	hgG25 @m;*8uw@vlkG,|^)(@sQGyDOJ!5~=vZo!aiVI)z	6,$$RNJ;+-0$	R;!scm^_9=(9KCG~qQo0ea|kA'$jL@]:T`@2SmcTWW|D<AAvC.o8`7o_JT5)sIX6))Ci2^>:rSE!YMpyjX*uvyUL~IZNx55B?.+^W#=[~*fxd&ysk-N&e@Dt6	HT#RqRA7W:c(p2l6iY5E>}&Ci2|S,PR_o7>6A{j	w0PE^KoDYOG&Xc739UD`Cajx/ *{,uyH	(p|p_ezVVr|+%oA.- AfW/	vO6i{KY.weY#QXXFOG	F!eJ!/bf7<Lt~zGcC!r4!:iT>;9*J!dTQWa.u>V@c/7:<K]	A)Z	lueB',fJSk]ZO 	>{YIlL	46A91JgjHZ.%4SdoN!q'YgaNC&2nMD<4t!Q1?e'6a<PaX	$U@/lj2qa!w8rjdS|:;d!r-edgJ1OU'wbBZ)^MTfiCO'61QF 6|rOAMu>9-M(qPmyy9*&WBNb,8Lr/oA~%i( &85;%v?#	i1cF69I~]	y4p)m`{%{NP)j[=DEM7lh3w<}1Z04_lrZb5vpt`OZJG_PuK'x,P	Do W/f`3bOJwWKd;J>!/C9,E|k_p2Bs ZjQV3&`tv*2,)er[hVZe<UH	#kPL{uc2.Aj~B{15Wv fn8JG7R^?Gv8ah-#F0-$B^Xf=~)DTL=!r3_zB)!}b4%Mcc|}Nn;R%,>r[4:K;<YL:GGiYLA l.<SA&Vfiim( &-a74;UXBa}(dm,8G8q~F5CUxd|Q?;{J+Tv$5*Dh} +RE%t$$W#E'%ci^'%zm;%8el$~`]30`0PY50u{pWdH6$'c+b7Xt3tz^<n?%4!ul5p*?=S4hBiV#dVr^kXJwa+x'JWv<^#]|jOq_wpR(+|}4sdiC5jpn<G0FS!B^_2`/X!Iz6RA	sFaR4O:'}c)Vwr9h7''{jZk'~B 38$}$f L'K (Z^dFU2w?&?oVQY	8$NS[#7jcUm&2yN	AVL7[YIUH6z_yP>:Iu<H1Y^oOe!=alXC!T ta 8#k	KAAmf/ZD!#2Qf<i$@Uj(k<D$FSsSH%4vOTQZGgAxzy?_^@VOD(a$n4A$b/0'2GQ[CW|ec<n|G04{T9~E`UmyOX9C%DH==7?$?l|?3xlB8lD4-(T%anP6j&a*?k= %nre;?FK_Bc[v(*)us7*F&vNd5iH,o2*bjUs:FrL79`=l*tEbJd54nQo`wK`E]:%RcI^c^8U3w&!K$)wIXCHCl~+JkJURm(k|a7ww1UTb0R:Zu=1UY0bMP:Qer@Ckcr1#ECw[Sqq:nEj:d d{Px$9R?yTHQ[3OD2D<C<md;*1. @$J$19B)0h xx27YMmgJ[WJ#Z/BHyv}y.8h<T1i	XM.:b](p/?7&A$,&+$Ht1d6ls}[nt&r5dG$Z/L51aV~R_8Q{77f]A~.$H#,F.W#+EYSvt(oycwg<x]49WsVIO'	$!t0ktiDm1QtR.oucP%1/9I}8%ZiGdT+^=>^}%D#zv,{A0:P026%4>m$3kv7y@.,+zGaYcjZ@b)z&[BMo~Bn2xxC?;{|r=v&x+*.zzW0YvyV3^GE4pdmDw/'GAA@XgV,NB^h758{	cPDL-<s*D8y}nB)^YcD^C^:HOg])yP)-c,G	PhqHet7;5y>f^ogaGW,>Q05yrWF}-uXdKhB1 .TMB18f0hy)	RRX2OCKz90'?5mz<#(xV~6j 7u'K>|:5-5X&x6xObVIsStQ>_L4/YSbNNltGu00ZPjF;4O59;7eC<?$G8!6 #^WU]+|('Prx0EbgXxRCo<4	c	H!,M`2WZfpjg#rw{-)/t3=AO	{Ajt$baIzMJbX~,6[Y>9QOp@w.T<,P65.eE:	'Aw9%F8=	^#yukf&|rxL'3=Y7[lN?X`C1Y')]@3W=/R`#hdab.O3wCR]:!]?X_s$6j##y,?o[:x>rdnv(]_&[7u!eV4=~K+^MTG]s]%{yXX2 xKtZJe|e4?gq}VQt?T@CTa>dprQ'- w#$@iil383nF9Db=&^K8[OsO&{%q+o9I02qF<?Q;w=5xamUo604R=gjovhbfs`h)x#8THs4;i17n#AQDG`V-eyN0-/[Mz!NIOQ;4%	t{XEKG;f!.?~^SW;N>XyI%1K%p8]0nJ2i+:Ql7d!Ub3,7uK*#[=Ur]8Uk%p]b>'0]vmVazZ&!52mAk;l	,Kq-Xo!>=>X^mzJb9B<|ClWa8ihd$S'}cJ	Z!d$FGs0&bSLt,bs0bwK^O==$!,*T.3LoV71wQ5aikD9P<}}3ONo2-N=3#Q3Qu%|MVmoKzLCHL=6&NR5+@- c@=JA6&&EX2WP^jR|kNQoJDHem<!2g<}k+(HK%>D/jU#r2XK{;EEC273s1*SeKL_L4C+`V=!/J2,Nm1a*kUqv0[2Z/:22SA`$5JnI(MO8`{8h6C{N{)B1uO,c5:bK/ZGQq-i*j>yQNE	g:*~7eiAsaw ^P,tD=>doz)=< B8m<azhlm(kCk}+r)Dw80*[C8g2'mFS0@P$e1&NWBw^ &/8;mKH,Vj}:;k&<MP|d3&~)Kp>,L:%<_~Q	E9EPOOr?oJa|NY_A~4Vsb[lH#dT`8.!<j	`5bfOVwhIG(|GF0q1H[wMe_w%up2?	%H&p2a,:&U$etzlS>(SA(Mtg}RtzGiW`wcX$ZG,,@$^::QI1Hff vHjMfO;@/K31Z3V%+fx8)G2G8RX@p+<kjJW/n7*{7)&T|	a	`(%HVO+eY9Udlv[OY]#2Il>Jbd=!kv1#H*NBL0e&*y,O6#t4h`vJ#$zqQzH_%^0n'xL.G;sX3Db:Y.xcOTB*-46+|DRkVf8fg%	j|;27LspnW(cfLB9al;bd9/T=,/`zXr+BHfuSpjkTZ<ZBG*5`~WZojkP-VUz?>)*SIP7Va7)}E=*bJLB]5>=z350`c6% ksG;3)+A%%%'UjhaGZ WHf 	w-htK|pK)1RVB28Z^|#l(1~Lfc&qD2L8J@u X{9r^kw]]'ba} 'NF1zWGwWaEMS/Q3cWpgvjbFP[9f>^[=X	Qx&>sM_%8 8,;HdI#aF4HtDO^*NnT0)0(V0%D[CT]T,:	-E0><ae3 7g5QkNT&(7_pjiX	}.Q;Ibg-A7$%+)0QIqbcg6CQ	3ksG/@=ZVr7+?2g7K)T<4UFn&?J@Js_:<o }NM[U;&:qqOgx|.5J.Uvk]-#hr]kdV!2Z{GGBgG;OuhcJ1jUYBpLN3DH/E_i	WKWd!ndfAJB;<CO[Uk)1FV*9JhBd3D[!PT;:7p*2R5ObM:/_ay^[(CkK<})qqkau{.]4&_;K]C $X'`lZkoQ`=??M<ZB<qu,^TAD;Q?<7h[]#C%PESAmn+B;M #F<~I>2!`[oP6@7(c	M_5fDl`30hXxxb]1+Cd8'bN4';9~c*L7WQ=~L!B?7O|wCUX~%cey>z)Fxw:u^n9L2Ql1}D*K[_Krb,W<C1J)L);K2wNuH'vUyAjC_q:l}VeOsl,/{7In**/]HrG_+Y7de @~UF0?G`)C0R8yw9+6(	iP~RG.aDu+wCyiBRdXn:`&7k7cYet	p dT$YZXU JH/8Y0M$GCy'&Zwz.=j&I{>(E@pMGG>#>nGW4}5C!3NUu+0.]QMTUcm0T'DXGN %qcqg=&7q''!N+29REUI|KYIccW_bX@d1pd=O`a2Y)e#s4$y1Nj)<haE NKV3]>L+XOSikTY?EM(%6_wDR=$e['ZX2N,]d?DMe9l2PqJy]_j2q_jz9#|sP3>cA!Pq=.aT/^#Ro8+wkt':cI3MrX?k:P(A95i^M,bW-VMX!=2,a7%^61{w9W7Q+#@a4o~CLe_TcuCpM]?49Q!f3tOJ$r#`04%]_`T,62)H!}+=$BFV8X-,Nl{:/RpOlL38gj:?j*{Z>CLCQd=`,V:jZ0LD5u/L-JlV:0y7UN3goI~Z2yB:s9Uni96IEaiK(J1ka_130<94Oa=*GSZn;RCMOF<Sj?MAwSFDiPoU9+0WZRUJ -;MdwMd[S(!=Gj?^jEhTR_o	^0<r681y3La<	4Q3l`RRuf^'I}2C_x4{('?W!FM(3GFm>umFj&.rt_jpk?U/bQyjvN]=NGb]]s3fmIrqpE:J$2h/6?a2vPR++tTQB{~oLLqxMxPS_*>=0Z(xth7(rJ}9W;5_@MQiK:){St]X_T_LS<1(i3hbfs[XQs0IagWYB8[&5.JE/AgdH0nFLf`Hoc>Sbstx=|4__87kD1;;koT_v-w<He/80}np5K{r4&.&&aJcOMo6t8<~|g*Rs)LP15q$8#Qg0fgl%{$s,Ja!(RRtZOy1'0{K hdH.LQf_|uEott]P^jMNc@DGK<]C'af.ji<1	*F# XYp(P#vA9*W)&.1[v#6[={RweCjx-&!jtVqWnb&.!I12Rom6]6~0V.HJ(%>TJ46O4dGh'V,/%`>LLV[%jp[%'/gTS5#1Wf0_4t%wOkI'Ga.F_<j;3y#p|bnN~)9,N:?z>v'NFijDg.AqX__[]!_A;_0I:%==e<`T!Z}1zRH%,O(/m$iUw-R#@utO1V (AtV4sKb~s|39rWMCR	fK*QpM` k*x 13J =e5Rla!X]52,x&^O{mR6]k<jy#&i*E|Q4mhyVj8W9s1PP6=^p46L)w+a9UZvn=(FBSDg2aNY	M{F86Gg1i($J`j+'-e|Y.[E|ui2S z,g!/	dc(MPd+($nS2%c65GiW)XXu181.Q,;yD8mJ*Pu!^$Igh$W QcP;=}KYw?v@V 5:k;(!?_hE}QfcUR<nDd*P,JqY>#xFs	D3{B	W']9Loe*(Q$rDxAhC+FW)tR2Ad<?/L2P^56,@C8#J'$Bnh#|w-#stCt?SQao*i/{{Qj}RUzvf1'=ftF7.z8.pK^4dVC^I7<Q-gae=,^BIb*^_W6WZ#I75 	D2/e;|0Nw(+bM1yj3Gy0Up.r+`9bxtb~nvY`>RKRT@S,?_TdHuUi@ux7QG9|#5bU1Yp6+YpofSnMZuZPA#9=^w.	r_!a0d(2F,eFAN;j:8Yl{Df.dGmW$-[k>f~MkUn-Gi{)@]y3(wasd;hDMvEjP( *4V3xY=deS~3krlKFF6w.Y2&5K]tQO	cYPSB]LLJR*~],4los4}#Om}/Qn4=xNl4L0&*ny+]AVgv.CI]VJ}dLt@VUj2~2)Tb2|3nEF|_! ,[gT<u66*:wbq5gfC! jhIa/@b|e5a<XbHXe(Rsd1XQu{- N~B'HW(.p)#Av!g#A|V`T1C7-URZY[.rp<LF7jd-xBo?s1f;5lPBS;tyYlB=3f;5<`F`$8JoSwO22nTijmVBY6^%eT920&$bIAl6cHWt%&6eER@ochoV:Ytu_8+_`e&54%-1L=jS.*>5mKNZq@Y%kf u	'p<Nc PPHUar74|I9+4k3DP35er3vGobU%E()I{lD[2f+Do_qy VJY$&Y&!7`@@Pq$aAxX+iI3fP h=$1P&'{R9$XjYdx$Dd8zN0UbEO]SVvPxOnUCfs?278cS'W2Baod=evuX;q&!?sY#Zix9[<G?$#_4nkQ| r/@9g['Qc,$X]^N@e/P3`Y9b^!` 1}}%89OPaMad}K!f?64kSV[%MG=++)w6D_I+,P%1PT8p-p`x{g~ub7	r6[iWM.E:<({'xuSg{BK{9V/JeSGE?GymAAE5Fp]DNxRm0`XO[+JQ2xd}Gi3~5C,[4B)#e+17Dk;-]SP';]XE<bcR)UpJ:2cHvu=#x|Z3d:0$Ia-?=_Q 	8Qu-<0(OFoxh<C0I.qtWA'2.blk;9){l_y:Y6?~%|+M)S?D	]Q)oUFM_Ds=+`{bwoi?8j(ndP,/~gWFABJw5FnSvTA<(gD%+k71Y%j^7?~ h.oPVC7FW+_{/Oa <F<2m%>o6mtx/Qe@{m4R|%n{U1)hzyI[Fxq<],*%X.5e*jgU3N^K%UqV=51ioy>gFCmNau3]uuF@1nHh9}s~If=I>.I!Ej7<JkT1G7VqU5:fn[t3OrG.'M7c${~ /j7r,?F>}8 6K#VcPSc8hIJh@hJux dHTc8;*I/ `;	dSo{zyF_MWr^~ xZsgLap7H}:&+VgC'b0t*D|Bd|(EX T9X#@lzr*HZ|@X	']9%M5H@s}k!=F+^U+!r=]5I1~X05,R8Q]eJ@(N)2ulz (cMI|a9~m8:d|2,#]k]Ns30LR}JeARtrW&eN%WP` 'Symjm2f(BbiK'4:4@'X:#,]bRi|'x>95^m$46gM	M~K'lRN?bF0{{u~`~#bx-]Z5d9JN&i9NIuu:@$9 gb@,)fLz`:2wux^0OdU`}}90PHfWwgsU_`;H0+[X4v09}mu3X`g&dB%R~(}xB3^-1`M]uPV)RQxIDOL	L1`#}FItCC3p'dp:%w5H{vO,ETOBJSeLrv7Kizp[0r%)jr<AC(A7GFfyGu,m5G2	9?ai~V{P{kNT8K7ZFAlp<E;~VzXGiC^$B!#rHzyU,pd AoHHg-!|AxJ}0@-Kh4,[BF*-Ag#QfcF%Xlq/K>w=CyMA'^HUgfjCp xhJac0QSxjA9 sBj:2090mXQ6McpT][:t3/,u1I04`P;Vr?c/kp';Gz/LY2^Ima.?{}#qL3 (__ILMsB@$y07ISTL-rVBoqkAN@WZr{cXM=.d=74LMF#/*Q ._yJ&8}E@6YaTQ*<P#	_O*[BWp$o V]7aqPXnT-86[/s0]x&m]b0ze4	@MD1,4Ug5#@W~HQHK07}OeEG9/FXbCS.C[].3XAm1j}%+A 5!*0]zZ43<wDPQ5<<ztPQ(KrJSp6U|T#Q+A#rsJ&b|w1{R	f,yXCN{u#I83s&Kbq%<!+aNXrp94T/4S3},x7`.4q<T]6;,pcEQc0-u1|!BEusdrB4qLj-MO#n0/B3t;[cUiJT;CUezsf&3BENCGbPRZ6Gq G$_/n>RM)Hi:	gSb$,lv3Nwis.doGS2xn)4B:OEKoAUM(4V^OV`,+g:L_+qZ-uh9]QCL:uK_m+kRUh h1%DeY<h'm*[*Lp^T2t]?o%6+UXaW_Q?OZnaUj90F><hXrh|}!F-Y;Z_9m:)(2L7cLONN+UO#LDdL+ZlTq	6&p0jWbVu}rP~[U1Bk?DwS|B)k>9OAYq|$#gVz]L|UnXd&03D^g+ENxj'lU`?NIY!iHG$S&l2V>aNk!roNI!'7=AVOm%@faN^qes=f:84(pAFO+@}%c^.Wyeq /~;r)l'Pjh^>NUk |Ub3 j	/W,(iSo6+s'RJsqL,MiV<(naY&d$3&9sck	/{s5'PSW9%		H+DbAP0#}F;_612/#3K.rf`@6J,QHQf-'-KD-2DbjU9<m{x4Udx<ZhC>Gj]R{AH	f|?&CA;Mm;oOR}XN66Y(Ug4Len,2[-Z;]0kpM![$Z9J/]&F43	=lP1	xc;%S*hwa$2S4_y;@MTL^jA-q'e(@<t:`_7m8*!#	[#m8SX|/HCbfbU)A;_TABEuTWE*KRO<Dv(#tmXs x_ z%}BCMD@z1Iq/JN'RO;|L o~5#09qk82* 2L!'d?Qz	][,^MZet%s9v>M`RnhjwL		xcW:w(4/H5W&]MB&wMy$7:kUkuuO%[*uMAG?l'hEsrx):#I_Ok{`&6B$}WCk-[()3EX)z]U&Q}$'+Ov2V[U	P#Rg?]J/+A.O$Wk>NU'<]s?/UerH+eB'E6fST{(D>oldpWV1+'-8QV^$^TurolfLnO8/@|!>C2VjMz1zLrkN%~+ CjGC*[!.+	FX of<'(d[u-*Q@	5.Yc2xU9Z,#%+Mr<}8>=aY!: T W7irF]<z4ii=?2[6jq<Yw+ hAB3<hD_l,/&cN	BPH~a{Ii4zIQCSIMS+~{[R.,x({5XV;6qO	DRZ%2M	|-.5@Z%MuQS&pIfXB1<jFy&)]d[%0%~^w%SZ@:L_&d_|k>r5P_wY6>Hr`O|Cv=R':~~B</E}UQW_e]35rS4(cq>3LBn{#5~)ZY/WO'45eGKx_AJS(9N:%955X?/+^iFPqU@VHa*d/F_p5~9Sf	8	*`wBWU`-1u!Ec4(}OOn2nXK~h)XLn(6bxd;}j~1Kzg?,,o(nF{oE/'[.DRO-j-I~j1-&(OZ<)pC9Q*6aKNp3SeVFTaqM8vX&x4?y6Gz2Uqa;L%4pOId;?EO|#Y!{(}@;YjVOqW<]=g}8tqJ%>zSm0B0Iv+9`-p	Z]f2?~W i%GXmc{1-yMH(X0)^SncS `$h|r8(8'Km{!(>-SCk,z(hC:&E[G:_	KJ6wG0&d+~S7]z<Sa+IJ03}XY;Uesb@DMsfnc? MW0M*~=6{1gC-TtZu?NEP'(	f=N!`ig%{waPN4%uvwcG3o-K$FM1Qok*,=*dyr4^)6SO0,S3krIOYkmigJ]O,t;Wd:(Q$j.lLf69G]pYjtr~cSTBmU2&AW[-Z%lio	q@|WO)cbHNV8YN2S$7B1?yK?szgFm@%|CEBK4)2+MI5|V =wu_x^n]mmzZ	DSQ8Cwl,bBv,ivp=_lK3^_QK	D)p1Tgoa	V,Mn7	/L+d;I_kAf5J5h}?/^qL7fe<mj?7OkDC#S?EI^C8IMFY@$ml|fa#^;6HdL{%M^c.^;RtG=:L3ia,X?pM`7wF{!SwGAb.Z;Y0-%kxbyHY4F	d&vLtxk<;MYOt-	.9ow.ny9I %a6hDi<Q T9'<|2;=27MbO3F:F a?@HD.W^sTN*5G_$xu- ARh'LQwC4i)8e?FfMQQdnBy<9n?foXFT,MYTg}8LzEVI{9GX@;V	G}$Z.wWnhx>&2>Sw@u4WB 2Z13_>8}Izg[`vG^1xz6<*]rO^,5-@9&9vpmQ84Zn8CFsH>DDD<+%-xUCJ':Nx0UX9}mB:0CJzg`vIvVnGudy_<#9@p;2$VrmTF42P2eMzCDanm3)rZ2|LPGuG3qVh@s5dRJk$5KJ9F,:`_:*NktvF2<><y,_DFl3!C5}D`[}IXE_Wd8wFA$qKo!]*Wih0@WC:IDNf2_^^4@^kKHl:=/3	jXbj=^!#Ju72Pl?xW}G=EM9Jj`WLWa@H SUU)_*H:JsT7[6/g6rM.C'1Tvn^blrRc@5w:x$g	X7|M_l<CE4.GT+Ht.SO9vtGF=f$`!j	2b3|&{lrNm@7S>-`3/S|vu*TwbbkF'^f&DvV`]rqr5vL-$>tz'K)WE=gW:'r;9Ef9J7P)6b(:#t6.$,vV#i@PYo	j8];vJyu?Izzic?fiS,AbNUk,WB(prU&*-XmW2E}}jZDcj5qVYft})>#M%psJH;<7^8mtN%AK(A.=zmm62P(K:lq.+^,?Zp{~(^LpU[RM.y_/43J*&K%8w<xXV4*L$CC{#Hh<B,si$d-`^YOYN*o=P<15U>Cm&'QP4A,cbs}E^3>ey$%..`#'}I$MlE)zf:?,HOF&.|)|Q5Ne+7]=Vo_]-J}_OMS	X$!af=&|:iK?:;sWxE0Y6R8(I[sM3.dj9qaz`TKb2~	+>_({gvfwN$C>-C[`{WxMMI3R7)I7*nht#6ApJ@9vv	/A*dT;=fNL !e]Q-,;lG_gCiSSW:d2Fq	Xf`{E<zlm}{E%,nXa	zW!=7?TT}^Axz_)45l@=1`P468=1Bcw*Z_W>GV%1Z}u	*R;IZA{E@Iz]bB=ejZ|19/zT?%	0agi_^amx#$cTSE,m<`	m^]N6>%s#}4e6^Y-!/My*p]+=sMw;r6^ <OF!Z{vJZRNr[zR0S`J?`&'00>^1(Ck@6OP@(C,G>H-5}B^<AA!I6jnPHh _YBb<PrySlzU3'H3yIuBb^#WrZ[e7Ql}-#+E*7R.bcH#k%Tt%iIG.}f?Yem2$3%n{<Z*qs%v,#OX-mYn!)}eMk!u	$'DS>'*'AYMMkz|0l.@I'6ZD9dx=`R`ShsRLFL:`:wT$Bk_V>/[tc!.feZ/oJ'5@1NBVW48K;1TI2Y*!kP}?9a3R{.mWqD{*$Pu3=U#Zy#YLjDKlO{(ORZw_+5_)<tz[wH[@S_1T]M=?*ia;ig&[WjHw9DW;#Beg7So1(dR^0 Hv4uB78nbri~+XS_VQ,abf2WSx,<Oqyq)bF=wj(eM ) n>/:=7R,ibg&[=^mH4.XnP^lIk7NR?WE^^RfS;DZoCATY)5B2Vp 4lc8esu;btoP:[Z}W}C,svO3VLJYo%p'7`c;+;9zMMSWY7G8xT'C$.!CG//EZ1a'QO1?4@BU.	Ic]n/b PC`'*RaRZD2I;5jI9k6=z|V285]	)>=JH~DPilFPnL%Hn}p0n .xFAn1(o3gqMD{%=C;[=+R_O	wNyWXUyn>xKKBG7$2=+;QZXhT92PvI^|~2=Q<6JdN]}7{Hddo!4y|e=2Za}))QBv{_(}6q~Hp=yc0lD<A8,7HiLh*2*wE)$5kRm;2qE8h)8W{A'!SU#B:d*(Y]Gd&N5ZHZi)rvl_7a+Z]9) <'KYGHV]tbQO9'VO3W9]nkcO;-ou}q*534$Wv)T(c:6#ltB$}9D.%,IV%	IgP2, [0(GL]N0{A;N}Yrl$0zm1*$C`6b0v[[+4M]$vb46cMYjjI!L}cpWN#dOl8rQa)'i~L5G w:rL	L?03jjF=DEzuS3jWo	7=?:a817Bb'C['|tV-OTkd(-&>7cy}LC_Yh6q)'+>7$4 kN.$a}O2N7_'L+5n$.Z,OzdsFC <7YNEU1$10[Q4Ikl~GFs[LP?-Y	FKE4f(^}bQj^%I}u$4yAq=])|>i/x('!#]?|5&MP1sNT1lizJS;NHTGvMhM:oru)Ye-;*`!RO|xv&k#P'2/hUc>9(l;yVv_[))%=S|'40i'V_%a0>}#.^^Zy;5O@!$Q^@e/YmWJQ?GN%'`FbEFB$AQ]$;28KaizJ 1:ub-UpYSI-#;j	_@)Qt`>h[wg=2==k:Cx/2[8vbN@;t'L7[v +`h`_@%v~bIQ<zsy;S$kM3#*n	b0Z&M>kHQAYi[9EbwJ[)T*JY4LnBW6D>%7g9`]<#f[b|O2T#w!9Y,ll7ZZ10wZ;I|Ee8[3jYK	RU<>EV_-GL4G%b@E$}6<Zz8D]~*AQq#SY>{b8j	D{:5'4$8_5*>yNWAmtpU5?	:tcnMdTSMBQ%	BWn@RsP<1_n$#..	&z9CPv'q#Nt(QUW7]7!v,OZ9&@<d0s],H$Vf@'<;tE	1<C`zdL*d /^`,	pW^2YDlf~+=S.9ShmYzNg	At#cMJL7-@Qh(%x0&u~#IWX|]%s|sR%gtvk=@@Y5HrV*0>#:x/(p	a+#7SE=vT,0%6n6jKA	-A3yu#TL8Q}{avcse:^=EDZu	2PZ8M9~6k2PK	Euppm>BK^(%:lh^6URM2l7/>N{%y`f+9SOEAr7wEFK37Sw'98|Kt7UJq6~2wDD]W>M*)T]7ocW*-(	SxuO$:.;c9G$9Sl^Dc3N9Op[ab&w[j:X+/>EW),A0pieKi5F0V@rHEFZ/h#1a&d'K+kDWTFGrK6W^m1u*-6 O.c4B$g9X&*<TO*N%%W%%/Ew-7<EA.JV/#QT!@2N_P/v'ogKM6ckPd#-!I>Ses/U8i7&5%Q0_aRs;sCQmv}EiiFO|yaQt4GK	NAy	v[>82<c 7>jj%GH1Yxf	1@tW:>b86rx/^A7-Q6+kwr=%XD`^	ATGXjgp6DZnBfHw]2O88!`a9L	YcG7;1rH`pC~$(6S6's-l(+.)D#_gnz&76UH7n(h*;TA>vN	#u3Tn}2Y%n) rx$c%M%vHY2W]00/:)tgyL1IO8R^!;UBC(k:mVB>fIknb|8N$4v8DYL$g^	'V1W`	:K0G15v`,ue*Hl9JKMV<a/%]xj)e>k8IO;^y*z+}4i>DA __XJV,/Cg9=}L+SG2'VxHaxCg[W_*STjj@%L6>2#7KI(]L_W[5M'7<~7]/CGvblNO}8<vS	@|4L'8%R(LuQ8#IC.SRXe~`|I6 !3kC/L!	pP#Q')eB:&WK|TZ;+E=jmZ7z/7H]`_MSibQ7[	+8*}_]Q<8Y^<bI5fbY0/Zm9_Gl@y!h@jRvY!>8I$Ws<D(4!Jh3YE@2PI$3wwF|URpklK{Ad@|!EFR],%O@(:d^J!Y)bkJ)ZD4?.E&OFZqEdEKJ>c$v.L%V6X3QJrL&v/AfcHQ'<VEgc,a^TWHYwn/>1aBmm*Kq<4rZxj`<uI[[#%Gm,[q&Z0W|>+RHhw=5KM[u:#X/Z{H/6ZK-?9&^V`X:Bx2BH-}FJVO_``>}	HnN%buB*3G0=5b>dQ7xbESC,.>PF/Mx7Rk(NE1%iXJ*fhWJb&zmTt	Nee?1aJ3AS/,*y9iX`}kq:(^jGPivX@WCcwW,a|Y*7TuR7qTKgP8LO%JI/Git	d)[Ztpw0K!`z~ife.{%(n5}wT?(B,I80P[QK0N j*NL44}/2'l$PfFAp'<_%AX1~^HGC76Vgdt, S:k.m8o[dt4a7[ecfW}re@E5rYQ*{ECB0MR)A3kx5AaJ(NB`7J=E=3_Q}U{ZD3XBK6THjDOON<7d;b%!s23	R)thuUKV5'k'Q Kpu}.!'Qv:0892GYZ(Co&.fT&+LNDaR[9Fq).GSiO$DO@5,?C.YXv;B}W`Iw#v({?P75E_AYj_z6NMVSO2-Y>4<&C	:A6Y_b@:~	B]0r>Pok9}*&|TkrEhwi1n^*4Gf9iKUd!9bJ?ZlwCUzT|xF:XeI]}ZKy{.G>z%m5?758}&*Bv:l|bS$xK[d {+!q[Hc	apbl?B06D<^R>ZGVhH0vV7@*r6~#5D$^x7a,+I:';jrjbSRS(ZqDF!52x<lO=Ce7d|	XD@BIh-8'Z{W zjR(>~sLgKuY%sb[Z6&Qqi+kLeYeIARej|&<hh=W6K4w/v9]oqf9EKCK}R'	a	DX:]Qda^?+6m;D)+8O4h+k/7f{SHIrsbodMW}.C%#;`Cv;mx[:1b8$y +/fObB& 0:z]$;K$s?0n<ug^'9Nop+`4BN[eWO['`j~R-_[MYRg;d9y*8:o,BG#hM'Ho_d!1ab%%_L|,	j[ld]eN9aZNtd_0RE6o:M%!;B=}JX5QUp +AFA:.(uEgY~		7T`FW!0U&73]HjNt!^l,p8|7!5M1+k'k=U3#zw1*HG^w2<:v(Ux4VBlo^yDDO2M'J,IK^->	$.w!(&X*:&I7{U*,_,b?mdT-Lw0S_Q`*z.m1CEiIqoUxW!q*_mnLx#Ou%#(HFF@}_yydQ%G_K{NvF<pB:KU	z~*	,#i;`^bjDtt,ogNW4u&OVc2E~wJXlMxsdl=;xk(3}Y%}+XE/P!Icri-SFMiHL|]M=)e=ucpn'R	*+4K?b,,;T-W<|!gQFs]Wly{f , W{ G	{5{e,5@I)KYu,@'+gH*Z]mS&GE7Ad]>``,Ac<{H3AKOU%7@*:!p8S|1>_Q_xM`2THG<R/s.lbl!(KJj@q:8j.[];~fEj;,XiRN>1:.vEJ9pD(lhX+S7PZV/L7Il/^+<wF}`su,v)z$=#r<~Aq+-f9@Krb;`cc&(IcO,@nDh~pLXEqi]uF@!HUfZ`1x>~)!HESOv9`e{`d,rP+r,GRA(9-}COwi:?->GIiW^C+P9t6xMF-aVCMBLH}'DKbb{0[8	)dlErg0@HC!D7 @N#2Lj GeXiu2S$qDg-;d!2e	2(FZGJd/(_*M=AYR-2jX[lAnUVU_|ZD->	m5[=V.B?V)pV}DJj_ &at^yKtc;W  :Qy(DR:!69j0cq?[	b l+kVf==j=9Ufk$.z%8S,_p}x[%_iW)}Hz7kG_WCeg!9{uKSUOiLrZC,'1K2CFZt_E(-RF?Dd,Ntn,?`(d-O7a^FHdYJ<pyC4W8Nn%Jl(%,mB9@>#:!T=]j)eSH~.]TX`'NI$V)]hlQ1FOv,FF9Wg*u7QjKB@.uw# H1U8R8XJ0>M:U0;?|zc3n3gd.%)(L-[+DhcEC*BX-l5!nns1cA8<6$4.JB+t]5CGbJHkU`}`B.Zo#]a&Z	ln{F= 1q8,?!J>QfZ'l1eAG/h:_+{Y%HVr,jkQ+BjC;ZhcD(p!2@M*xdp>K9w;phNP% UI47:lv(Z7*X[MA`}]E&6?#c'&23,Qs0y[TcR^z#)fS^#&e*:q	c3*+Z|!h>Xx0On,QHYf+>{d1W^rR[viTh>ED_P>{$U$J;cNL	[d pvz|`5y7#EFwEI^BwD+pBO?+5jB9au.DY ;jUv5?Vb2u2(1mLfS7[34YPf:c7>r30aDzY#MAa@E+	Yjv,Plpa`+EwCerG:{i.S2b6'Bk`*(_Kw 3bWv4-Zfg4O]~	DQTnL<q	i(vc/$dJN@4>&Bi6lPfQzycQczb6LC-]#_W}Oe>JvqXy/I!R%Z{*	#,wAtYi7{s0a_gyAUolU^UgNl-%s[yU^eqlb7),{IHu~C'xxFCiNDb| xttFW-H<+QG?q$/,5aNb?(u.2A8us,Df]%V5OqW_dPLRO/xM$5wLbOkC(Zldy%zxUn6WX`mt6@*S~WhPi?t*@3.pvvYB-q1>vKank*BZ=	nqm18=%]tNw5 GN=Ddd+b 1Tu?w& L,V.+K[ahY58SR'/yOMRIdB;d&3d6l>__>M#f1rQ0mr-P-d{jOj?j^cqA7I.Y<Y~cu5c-}WB4'RAdhO-2/01do#:HQj_,(eF0f[`;^cQ+` -()`mhPV^`,6USVYTjZg}2pABea*sLNDB _;o}32YoZTZL}$1PhHL91AUP_'S7O5GL--t2c@]XUG|>1NTS,0w{ZE#c<Cy69V.h7Atf!T'kXRb*!mlv.Ek^o?wtkZ	kWBg1IXdviaP:1+8!%)rbv9 z'NA?'<Sej'1{;KX10l[2W	.((b5MSD%	a0Lg|fpU/Adk50->dt9.#TkiW9MiC8T[4+uo#xe&Mk!I&KI+Gq^!2]JPM8{4LT$%+k_s:5MY|_QJN=1&/f=*Ng2D/E/Q&s;#T*0/o{VIzO+O)K}nR;c8W-HUThYCBY26^_:W[)h!>}C6ZA0hId5R*6H<wKkWEU)@5.!nJj)lE3S4dUt!^gAD!SB3?5)3hXIONP`Gt{7;Z?$GkUVv85_%rh`%DP'zqRFgtxVK2mr?d,k+YiH3uU6$;'N_^lW~+e?_jyS<JQ228)npP/9VYZCpTp1'g1#uTJm1iEAhbZ-JY%w2:(qZd9<=VDc&u;HES:gITSB28r8ao~zmCjZ>@a^ 2(Ln0L(+FeWG]R4[]$6rwgyaAr'Er7pd3/,u[1MX+(DA!;y:5em0M+C,	_[>j(Dxo/aCB9TDhYPew1UfL%KE<Q}AIm[}D35=&H,G9OiI)>NX0,{V	sg9(0[Nw+leGFu)Z2zSR[s|XHR	OePa Dq8t18Cux=((n9qf*	0}-(=tZ){&	Y%e4EimIPrEkO}G>P!%1N^S4	cDo@Gk,AqNClm66(uz>K^&&kEOGc;h4D!DdixTMy.r^VK|@%+{#iL>PNH;O|-cFD)MFlhW(:(L$N~4;%EMsi#sVf_4MH.@*k]	>{#Y@ud'eb9Kh7|Z(g]VMM~qpUl{~=iTNwg!216mp	xItBdmJ<	x} h<lL*HzEZ{^g8KEuU<;GY{'BIs6Y+zGTJwW(^;:tH`2@le;8_/jD^ElB?)tR`%3qjj_5qp>/Bn>_66^t2~I96gr27]'VdnM!?fc$d00rkWw(LtsvNk^%Ndc)N==T|%*AQ.fxAkb#laVx@54@.c2p,9i@k?TC)pnO=^z60e{+]?Y	e!	b3AI>_.&J*=Ur'HbNUtOYQ&PvvH#J}tu&[59g}z5jLO}AmZ/E$8lCAfU	q'F|(Ym&{'%e4/<|Xv:bY-IG X`d`	M/hx'RldFHX0oW=:apuLr%-xdNQkz*bJOV$D0NGSg] p~^V6E4]bC X`20F(;dR<4SBjWQ3#H*b/}#, *)LNHXZHg@N-=[FJ!8]DeDz$*ufP@P1Nj96RpDN$HHL}-2;(5Da(MK+meIVwK#JQ>MayCr#e@}`W3mc!3ECx=nSQqhR-yH-?t]d^*%d[y+$,O%5>03~Py^.exWmP>t'7CIF'WuRWRk_omR{~Kce'B'3*#1=?$ODTdsh_;9l0Z34[hnk3EX[FCEf/A<Y6zq}E2'LWnmX&GmK$os^haNJ_(ay)4w0(zW;&VzY6$PWaaI(ZaGii]]qQ+)yPAPa_4EWGJgdzBQRP^  gfvAcQ`&b!%-ue](:z}d08D0mE=iV'Z`9~zYHF0~%<0|U>>+>Vi/Q2%/IX7.:>0MVYY(`de-oA'+2B'q`=0AhC:)Zc^xXgpVh-|U)(ehWiOH~u-Et1P:$3cus*9CE$kX9UC3Vy0`>r+e$[QQJ8> 7W%U+F&GFqoJkG839)+n]](p;x#.sD>)C{cV/n`_J4&'XWs|93kyt=Mm H0'.Jdmr.kEBO$/C_dF>!$HTt-+vtYVFZcLK'>	56f*epuWW-9_J@i>.70V~D@>	Ob-ZDkbj5{OB~$C{TgGJL|%<L%V-X.yVAEk'`M``RCh!1jLKoZ|T@K0FLl_UT.q!(F=rZ4,	c(hz{`Hr	D>R:rs^.u8L*I-bI[g!P'5KJo[B@^gb<Qy=^U^+WGBn%dQ*Ls2ZIkXEy5wX50Ri.y8H^kR0;;	jB%!WKVChYFB0SO;`[MQ()'IO4`Gp2}A$630+1TIONHbb2W60_;K:Eh/k.iRFA[[J5=b#fV1N#t!		oElY!@3wfIKwo[j7XNq!,5b-$'fVXPv(]+K.>).39>jLFZy!.-	OGDK62	XB>'Afe~bYv8H}?u_f[!.FwA_%GUF'3.WF;r^F:{2#vFz%pCE?.{!H|.J+!hpxoUX3AovL/<CH9I&Te9gT91)eFPZ4Lg(<#gMS.P]wUJvaId)lcu'C>:(M+@MOFPSzYjBc/r4GFpG`P&u1Rw@:gTTu;}~Ot/4a6OAMG`Safm$@xUl<Cm_Lb:Q[42cA%0RXmx9.#Kd0&{qL}`{A(D84h1I7h:pd@M5jy5P6d[4ccyypCI2<Y5=`c4og+cl=~<zI0,Y[*PWIM4BL3?$S%AnGmwBP6b&..mk/DL^fa!cBa<+J6mH~Qyn1D	[K{SOpB*I]!FJZGDw6*Dzd*|54GDYOd4kySV:7K<UVqHR$*C'3::2udA%lT^Ut5Ra`W@YxR!6sad7}O7[vN~('LN	FXX>D+R6rtQP>@&m?Wqb6$[EW15m*Y	$vnp_eGv]/lcvS[USR[Layec#t,=Y*KlOv=qG|<Fs$ca:i]y)Ve$dP;	&kij#YM`b(Z3`Dd46/<5ND`&1ON#[ D|>K$W&		c%z<8v*x.O@ 6#]x4WzVdSfU:J*|-yA51;]Dknf]t$I*?lH,Png)3}g>tdMs6j3^IZ(:5x t[G-	FcBI7dL]Uc`Zz>Uy%O(>s6R6+?Q?1_>U	]LnJ#W5?_VDym6 -tChR,2}*C#>&HA:jkyAL~]j+L:/?o1JuqDu!@-Dpr4#7T=``gk6cS`g2;Qiih&~5RJfZ%&?FZF7a={,^rAMHf*c42#f@{wL,,yJ&vwsw,+3[n<bD.CX@Z=Q/4k-]6l(9cOyo,7AOe2Mg wQ>Nv([eLSDj1SAU?XV,0m)E>a8]dDd/'c%xCSbR$	u)>&C=y	QPBtbx)9@H9(+4_JLStL=BCqZ~	f(l!S?K	m+L!;>68#NZ 2Ja}}f;K-q_	Li69Yq:*Pi=V7W]]=<,:i`!d _A<$1a%5kx`WC@+MLwaku	P#V^:T!:>er0R,uM_M/U%[4_+ JWyhkvoCWmz7O3>9GTh1X-&*AW%XzzXH.8<&+DU8|;_^-`~9dE&S3.S.DGeZAW<LO^]p&KxnZ%}2y8Lj<,]ialtd[	[f!xu'<FI+9W,AC9M1=_2#1VO9M#?} t4/7/]!@U8a0x$a-@$YUG&wl7b5%^L>&+(-|Ku%cnTQ8?X$8$/&5A`HUCa9FwKMwo8'$#.E^Lg>+|y;^Wn{NLgIP22YV76i~?#$^AI!MeqMJwM@&@l/=?Q!`p.J&VMLD.S>AY(PH!Cd/.f@>N<{7?'#3l	*^?6i'@_Wu08FO8{aqJC|#YaK=yz-?jpICH<pCmVNtM(XqP.-3@9gKuw0R}U.e*Q9vwn%HFI$G$swaGP0BD`f{~[`-t{OL2v-5y%~l6+FB?u.ye{F9JrX4:TMUrAyJ9{Q^KUVr`@3g{T[[9k.*+k.X)(}Bk2rUeB88iiP_2F(X4WX&8B1u_2cO`GoC/VFY0 FM:Rj+z0el4O~N5=*5q2xbbw`O0N#}]26/@T)z9c^nL&OhmzPqmwEq>mr.iK3*v!Q}>.ulUJ#u:[1{?+MZlH){ePu:r3D8IW&pQd=]o#gkS$xV3H9Et ybRmD9+sP7 'G@>@1lUxa8R6f<U I 3Al7[Y.k,;Xq79	BJz3O^M<[]pM_rlaQP(3]n^`#|wEjLp8)@Tz_b[,W`0cgSnL]8B,F/h(jvye+F*=>u>u=Rsr<I<dXMpXf_rQ^'qxRp]6*^&,}^E9^rDD$nxAyXjf	`z8k'A,3^)O6J3ZP#qC5aD)FPF3fW0VRkuLFo&V :OuJ!*E=rs@Qh83/bd	1$nU&<qb-Q:'EZ1g0O DB56`Bq]]EH+C_>L84ps8yI-~2#%+Q?M(AXRKg0Wx(54@[TfkPL3fY;X)( 3;.&HfT#P_3K6Y:NAt?4.*YVzg}/&DjcZ)M3zUM!)Fp_F&CRVN5E`9xK	v*Y#`nsskR_QrGm@S -H-mY>BT8u8ZZyBmST:qDIb#7-u8XnG0lV-8$:,%9bWV.GgtVZ/{}z9bT|F`$oGYaaCoAc}6mGjrjKvYq4'JHB D[{j_*SQMZM]20i7Fe'Ky`5lg(3f-k&V)c6elI.o??bjEvLGeQ^c^TSzJg(u+~/|Ypg#w=RK-gN;0NB]@rPk )_/LzY 5>yMq`$'(5B~J>DPM9x+Mm*r76vjveL%8+RWgKSG3Zc:	>bf9R[Go|4#?QA lmaoP14v4>#ji:xJLg}bnJ17)r$0`wNjFg)'w]a _iT+oji|8v7'$UA5_SkkE7iKSo([Xu0|`>! Z%EGO_o%![YI`RBO?1jB7GG{yNW)&B3Jrp *Rs3kwhtVy;o}SvK -NTxi^e<+A,yFa7sZdIFTy]wf[lH(d,5t%OWs?,P/-0>A&(c?0xY6H]SU T>.90	7C4V_=HX`z:hRaiTxv8L4?>,L)-r_.d9'u#`Q>5Mj~kiSLke>`J8^Mj{mcY? r1(v`.cy>$KeDf^h=c:4^GBRJi Q>/.DF*&!!t}*'Lwm&'X=d$@[cHz@mPVk$$0ow	N@7`_	%Cl<p&VQCU`!<+A+Mz`	@+1OG)[KW},ad:4^% ZcW|45#A&IFnd#C>[X<8KneS} 2D^H&PP{d=re}Y(0(hcFgX@&*KEct! )'[[l}ds(dg;5<N{bRUNp n`)	 !t(,5#!&Z~QvN+(L]tb#uD8!hg|?:Dbs`z'3u~L3v46zNwaA^8Y0, XxuC0$T@R$'5SE_U!@*f^|;]'O{HV&dg<	ZjLit4+!~$T_?TpX=3Sxhs$`y7B|YbV<|/Ig^ qI*f1kJ6IV_7c7dq>Fj8S+5en'h1aZv#;+t7@-(%_HH9M@T~s;|dQP2KF~)r@-[5:t1O9hst)IVQ'sdQ$x*9MY~.b|V l(EgmLg[_JM4HGdP!mP[c~=U5A,U87OG1c.|5R:^WR!{a%q7U2&!y(($oZREd[K,aK*8OJN'sR$)0IfXJ9Yci;]%)xt{q~A}W-o!%DAT^Ij;XFTG)=i,/c/qNd6|J53HG0VEa[R0=-6?k!tIy^FTZ^luN#I]nI7dQaBK_)TF4b_a;dOtGl%ZDXr!NdSnLb#5+%C,E	wc RK=#cq?Nf?rc(Kl!!jEwh%V@D:,+o.*d*9+O*K~#@rAq^x3=b R|M8c+<s,<C1IW)/wrV0Kx]`Y:;h^`tK`9#36&0$yhtG:W+M5m/]^5LD]X`Rnl`3R)%#@;}fL<)G6[8L{a:LV_]~Hi5rDn;HCTOPP8(z+X/;hN~qWn =@IC9?F+@TA4`N;W[S`v0	w F>/&O.gV= dGR.v$d(8.vt>eb93?*G|VWX%xa,W!7ACAzvF#tnOz^tLq&r5]YQs1fD*XD;xnSqui7v:$zbHzmN.X]}<Wl{fo[EYL>,1nOBMRl Mk	>Ng4|tw)`PbuQ*m/*v6>K<!H-~8vN(/;'?C)=C@8xY=_Hgb(,dVAw8Qx+=n%_pv)V)|>U8<WrJep)61ap&/nt(BDNNnIXG:!WD0(J$648J05*_1|K8']JfGyWRldlm`)00Fh:U[FCJopp1rmuL@ O<-7|Ft65S]Fj>R@E_2!~$E`U/4Dmz5KV	JK*30vjL'CWf=/u+%UiEzcWpyX{>]uX$YY(-?2y5vT~srG`oug)	mle d_T[vX3,>nCe%1MH>9Yj3V@2:mUU.0~;g2.	XImIbAtsxSc8wvyQRaI'kB8l!U%pWX>7n(:F~YKT5lBW{rI	A=B&	Vz=,0D8mg?eJPnPG$RUzP+u?'n 8dfV@K|Nas]J3R2wkBNn>Gw_}f[t^cY- D<C61f3p~I:KaToJ[^rHEAfFB158FIxYND^Ce;UA:xSa9wTyJI{0`Q-rB@Le%td'xis|DYsI'vv	4/ZL@REXu1$h1	XY>uu`'v*b9;bL(OfE4QY2rp3 nG1$LJrB10x,Ld+hLl+e}Il4{h#q|>O*/S+PG ~n}DH(=07_$7ishTpjA(37c*)@Rqv8vzgC^d,PO(Zja:w#`NOQ<q1D-3.<! 4xiYQ#s~%I`<	3@`r0~z.l0SJ [#8l,]2USrL:gWWJ(6#s.=3WxczjK^gkYYr)W@|boCI7ig:N;vk[0[+Je(CZl<udJrB_u]G`j#8I>SVpBCwIKU1Fc:Ay#<iiE:1mSnC6[oec/2G;Zb`j.,]!TI;FeE#-ohV=ChKHg5`wXqE~Z[oP/@u*SN3@C2`8Qb2p&#%-AL=ji*?DzIyH=l5#ECR#o$~B$~REKNw?G+!][HjBYr5T?6ITVBFP5yD<Z&:u{YHxSNeV39L@eM!@C9u-5Y=`aW2<=<H:qmF0WbMjVIK_P=[1Xq5!%e`hwN@5KX5TyNxA+S?4c27GGJP*_X^^iT>y	&HVv|evJE[[g<ay/ut5rWL38fk_r$au!.k<|reBNb2@Q3/Am^@80`xnC](o	K(,sH/{|w,'QA@:A3LF~xXHX10>6jRH_RQP	yH:OE.7AXBda>xd04YE@$@V6aV:v=][#>Q8:x(|iLZRH&VkrE]/V@&P+'6{).%(bw`nFbsIwrXRoz sLI,48 +N9jk&V&Y?u)@G(<r(MqFai),+oi?$u@	|lA[pLDYW._yX	1V(meL0W+kZxhA[x1K,gw+Ax&Co!	'1j`J]lD+X0@6pT@WU3n~:@GI#PNl}d'o9>u~	3-4Wis6vEklJCCo*(r-XM[20RxcFz=:!MYNm0X9j`!Xq9kHxc}*>l56NAb0/(OMT!i1G&(V5&TdMBTU/b,]cv9V6FHfP@2YW{$wP.&p$07^_,7{`5>K~WmyO_fTH.qE!Y-Kd7WOn@RhZzXZe`D1$b%Y=d3+6s'PD+0=BRMFq@  lXv0??dYb:6	sE%;8r|X!jX9p;>CBeoFysPfRX	Kh D53	(CEjaPA6'3oU?}!Z4pnnh+aNh(g-uo+FSg'hAPuP.O85/l}aIKH%sXUWADOm%PV&v*QAX0?}.+#^U4!dqZB)YSk/iac#E5Gg++Wnbt+Q:%WSF!:P$:!hd3/pnAX8RNR1O` `]d(P`$qB`&2	$f.%$E/!l%mWcGN||iD=TL~WIhOMyB_D.ezT/ ~p&#bHg[FRQ`--UFr@}W<<@Y#R))=.5y:zEiL5xe}w	`=z3z^DKWlNw56?89N^W-Q[ifD,A>?RF+rNMi7.uKI2CWj,l>#EUp%o	m,FTl$<z-|a4NO<@0;%Lx&k..n'4q)]hP	K*_]1qL!og5X`B6{j(e5NfjE	$Jj&Ay0vS5o&6ewOxu&i@YB| gYub0k+dub3T}uS6F8]]/:^@N#jCf+G	qE__@H@51Mt?9^=*{i=~=Tdh0m@<;]<6g[]?:].R.V]Guljhs6/wOjY};#Rn3`og8!VA7.~|#bFmrIb6 u-b)=.6|);wvgq(3#4 <W'i015=V)G-1Q!J~L?Q_GN1E9|PS2v+~W8z>uLvb!9$!-<{zw!CT4/u<698P-?.y) t_Zxd-[F67qKTeE=No{XSa/&BBh?|u 	zU0Sca9,Q4c>*'3<on1QuqkKNUwUbUgt;~x9YQ _&BMcflvK`Jg?%o58cM8?gvc=JF?{C7m=llzQ]@*D'$*?J	3H-<>nj85>j ?9-G=E?)Mn/AmG91Hv.514JodFb%zq!c{S6^5g)R$Ha_7Fh@zg(<VGxIN-2I,@1}9o@?qF-sfbA}}ShZ1w)dd+qJ1G;Ei,#j 	x-^2A@ v-1;t&dd[M%&R(}U<DdhxI;^siq|u]umNz_(S'kcR6>&BV479N7Sjk,<I5eIB=T	fVF{_n]GA	l$}:0kC8T4$~I3'<-ROa~k56TRscA,WNt;9q4ihY0<Ej_r.		s=2xk#gegn9SWwl,#@Z`VCq{%`vrFMnR2S5a+;x	D3'w8)d9C%5'7#!3%y	<Ul6xe3/>=l(5y/,1Ai#V&75+7Gs7h	5076FH8agWQKj*/.')`^N?_>%g|4kLj6f[:FPv#.Kst+z!{wL(8)OV9)/rlSbF)-1OU(,v|,juJSd|{A0_(mwy)=a:@T?GNO9iE7vy=,.p-I ;wG5Cgv[nmQ_b_zA=ub`MAt:&k=6-</7Z-q1,+%^JSkVtu(d5)a4WvA3~X>e$-)KCXUO*:!1=6Ku(7GfayH s~xYReASb!> 9[5^):D*sn[X'$lU07#+az41>P+K!]Ym%8hwskn@v(4:P'RAOW0EYFV);Rr6=XpOX7j[?KV5	2tO+'7FS=y+<>6.y5KEWHSN'S8V`e+RSBu(xtAJnijaY	eQ,,mR<[>G2bXV2ymuA}cDK	APn64>M8Hf()e	rF;br?hHw=4RLF4^H<[`bWMBngE[+>6gcc_[+-Ezd|}MSP6>kGW;2KI'b3)#w*mFwDnTJx`Giy.8a}SiU&giD_QXT:.zVI0Fw1-`*/,_P/*7nhs+!{tyF:}bG7Q7-v^Fz7`BD/R:CQ1]G[kh=!Lwo3w_V`(n6iEN#Nd`Q%]zB.j o];FRznQ?t#E~q{_SDzW4n:#1J+SNR&3Vk`Z*ZA^.(26#iW6?_TS%%'@wD>-@!m`;.vHgG2!?[h.c9t[M!2y]1L7r=-:/WGkf*bCU7G>],yp('kofXO=*M@>:7Z5wwHnTe/DPgW-[Z^T{tBZ#5UXBhCG^FVd#5D`$]hv3{-laaNwQ6vbMoMB]:A6'r(CK?!J&SP1z16 lk#`xM,?f:++n'RTzME}O)M+jfO@!kejE|/}mX i)`_7 /.X<t#7:[k]4%s1x&%5?tX2ELN-#+f}>ZZTbC&*k+%D*w*K'Sud2D:_|'&uTFpabeJOX%h:2W@q-?QD;|NvnMAbJ*qi'J$1MxnF S9$ 8h.O///LMr`QG>93w-SpO/ro[CyXG#2vA{za5x(BpUJ*m)n)V[9X,XpjUWZ+b*1x3OKPAP#>so*J/z eb!Y3:/f	iBrcvL7@d6xHiUj%o]m,yQONx{+I>6?s^:i166 B0@`NEQdHy?0OiTOGkQ?-^oogp+*y_`eqxjw[Jx/J8z3&<TF9$G$>G==|	$`^{RPd}q#b:RDx16._Ub?#q[8W.c!`[0U_gb cWC{p,.8ku'rC1cR7zVwdp|68:o^>}-$d^6qS$N.6%W;S'$j0Q'j?L.(IJ]asu,TJ#7wu+gxc2l_YI$'SbouIQF+<W::.>B?j3_UAML.kjtMWu4<7S?Y2c@p&3lXw%k2q8'RG4D0*cfKr>&MuY9IWf?%M@?	+ FA?[0yL]ZX]gOS<h[;^q>e<xbTUEq]J/#0d)hV #7aYk`A6D%I#NE*8C'>SxNfPu,<n@zMMOUp)`N.UxLoaP8.%Kw$Y^D98.>jWZSRVez*<MV+]qhZr_WCiZ^:9>Ws{bT{:3BWmd) O A;$}g;.on ]jKnxn3@0Uokb-8<[Z@qArGc$9(X4?[:^ Uz;%v4HjOIVLUF:/	KKfHQ>~.Z]w: AS%7Q}CM+e5@QJg1(UaXQ/D-(ok(EDd~N{2Ue6z:5}.5'@5+WZT]hLu}Zk[ZfY&UYXM<L4<*CB<}:p8ETcn8I+gUuE?9	 PPv39mA'T;)'kl9N?R	'K/R.l7aNTv,?=9fY<j_]%hdGZDjZ'RS-fNj]eNKy,gG^j%'4oFxL=-%iyE]jp?FC[KW@.i^zf;L;Nr-j;FkAKwLERH^5j&NDuhywbad@q'P2~0(~f0'*=pCBSO('Bc7#</>*,DC&tD{`in{@g4/dT`M[JPqI2el(.X]#V ~ve,?UPn5VYL3}(-AbjQnBUrGPFp!$<dZ0,2)V+M!GZyMs.`#|E)-]rXIcVX^JIGhjzj<r'v$pha6qs(lWZ6+BeMe>k!c3O:2e~1Wic-|]*	S<L$4O?q8r(i-=_.4M|rSlMs!0?9M}}/;1Y= ;Oa>mGN49P}g/ifz3_3f>APN3On|ro8,,QQ(XFc]G</&N(X6N_1`jIK[+f	F}(aaiA;797ec{n(>,?=G11}r`ie(X#ogrHD=>1zv.%g/D_g?[fx_:,=BpSG7_b5uTgGknP/:5mil]/9j7gCe}a#IXY~s=`w.aBu6kTPcI%e36Tl,-aj	I%]@j%ICS9y}QN5*GvXH+m#,LY8?1b(*R7Bf|aqzZq`IvWTO15tbvE_=4q0{QwsPV;	M1c/ (_3'O)>m	B9rCu4dOt!6(dus8:$JB5 :jO5A~M'?&-S_7D%3]	8}s61I{ d|_usw;b*5zAK1T%	#id[XHn 9*Ub=-J,e%	h3%Z|8vAwOnP_B9'h$B=O]kuT{'w')=!~aN'+.9Ytj%]	[wGQMYD}GN-A`!y**`{&rS #?Pf3z((B!CEY0c1IkX#WG!'n#f/<5z;!7<jIvq7E%R(Y}_l-M*MN 	v+h[}*Ikg&&C@&6cKp$t[Vn:sT1k62<Bl?g' .-F4[O.uB+:J_[qO.b(7^FUR	gL$[2krzI&w5cKY9D,#hxX.ihP(B	%34	ZjIi J1HTk}^IAcIV-AUskjKpblphg4tNKQE,oN>YW[PmzU9Na'd#qk+S5*<W(_jd!2 rxS+kaV$lQC,6E3w* T3V>>!o9PevrVJN6U8Y.2Bl~'1}n%9-uS~v >}g3$;,GK&I1DtI+g9]RVFz<7TEghxm%VFF6R=8q8p4#4w7K1Gz_ GTaiy86n/>{#/ ,{_,3(eHqRmo!sL%Yc3[u6|oe	?**9VOj-p8Ee%ZznT)2C:v?2KNVa:;_$NVZP~ZDy3RTr=WvP|p!pb@(C_[BK(VuF$RM;@0<`{	>OfP=AMK`jO_M!GDRP=F2+iidE&12{%5kQq(,EX ,:.sV)),SU3r-)c -mS^<8%:*ke7L`7BVVDme'FIckih&*<_-7uB @oGk=iL='A([dm%|,(u{H])bGGvS`m3`|O}2/.%Ng_;H*! o=8y_I_IvTC)U90U1?~P=+- _4_C!Qk/K#~/ww1{9=V#HKo:q<cB]P'ITw&F*mAm8N^-5J Nc?K:Sp37Uyc!m/	4Z IL#9J$URDWID6oCtxx!Cwv+	w3`&,EFg%v0[/_:+A`TL`1wR+bfO,n2Bi$37sEVP>zRtr)?%U*)P0+Hy/:|d^EvZCOR_jdpl`)-fqjq7#RQ+Ny^aE.G@A?fQ{E';2o_]j^/*{fil4RTR8UXE>[s9T+e'NBw?Y=IP+[(:H>kjVhk ZEm(/L%IZ}x5v?!Oo/~Q1-!*#[LD>Ij5t}g>0dv:LLE2Br8>AFP=!v;S#mi-z8%fLSu*X-Y?'b|R]$0}>eG2>p-);4QD&B4YFZD+2&DU46ggSL4yb|uGWkVMM4;-G*gEaH$G%Q`V7_^bK_8/w{+ZoL*%^cpew),E!114l`99&K,2_u	]r.|R38-(F%hd;;'Hh6oFX8g$<i/rQ`)a[[R'B'%`B-eT=1~.-7IZ4%2F+IaWH{}^JZFKk':Hp'gG]xM9_/0mG{WX5gwn(Hgp^k2vu7- l <KrS]L8ES_5={{NmU/_[uaYlUc	-w4SF!O9O&Cr&x.ivck	)(SY	k()m4hgbAK.DDM2m-qj!F;sr*v%DY-. @1F#(`%b-htv*p*X!6iOP8p!WOVtcEVV6Q`b8 U!lye$^|,eZc$}G+!9A+'7{cV'I#i&I/b,>?'$m 9uL?& VsTso1Hr1=#0=Sav~'m=! ~f_kIx	=eChpwruVXA16K=A309XHB8i8Ku 2pCO7&hd;%}[.: i<%cYnXPr:T#gCw42NIswOOHIbS.[<VH},Y:T^'$W%>,rM _aQ/OO[T:sv^rn4JGXlY5{kE/5!$P/d3y:$j/:aGj	P!-qqk_>VtmC!Lf36%6h,d5w?_~i}Z0 IoAAZ#Bb4WbskX?^p5J<w;jYF3xRQ~/]NVFJFz:2Se^8=.Bss BU`*]r'fY?=%	.CAc{#c@Qfl]Vv]FF 7V<Eg;bC(V?xDKXroi:m FsR^dz>G?O2NVJ`Q]9OOGKsl,w6UH%][2+])OkowJB{zgu1%N%l		Os0lfhUO>OlP	S>OE:|>P !>O3{fN.]SDhVQBrE>#F@4!tZY:AqIPJ24K^Hin4O)~:92WBf5@>? Y(_<!cl&9M	z fLg'T^f_Z	xQ-ard_8	dqiJ_=_+ %,+.n{Wg7/XNVYj;E x67;M{IS[<D{SlN.Ee		.HjdbbbMq`QVtH@;<Yv:xq.b.|	[JC,)ZT9W:[nJ%?H*vDBQV]^K	Z_U(i}Vt7w@.thedI3nAA}WN&mtZV0Yay@e9HW~;,A?U(w= q	gqCr!^P9/E1T0H8IOB-/47fH:b?`o@MyPOBH,Pr}zgA.Ma&3G!1]'0+WHuxkSGR:HS.Yc@>XFihHtY^gKA	W280^,=yCh)`'7s?h=*~i&u-$s;];Qn?,$s?hj{!B]OR;U_~$_$Z`0PZ=.CCT`.4]6;xAOA!E%EVT96}WTDUBa)Ib/:K.w@h!-M6nkIg.j	+.XB~!VccSD<$!7tKM^Y$YlXd  /0KE6L8vZ8qMMGS,-r`D`F=.uW&xUV88[#oxZ1T!u?)w2 L5!Wi]Ki'*')XS:<V1{n>y`#6X}k6`oW|tUCUjV6*.ubfmFE'W2@@0#<QMFw$f bVo:V`)Fw]%h_/K,nlA/-]l82+%TSImIs7TP)_Vg41>0=M{H;0dXg>#kY)0QQ;TqCJseX:sb.9_F)8|FhO'KGna'Faj!u]a-?x2fi+Ra7e.l~G<zH_ajakr`lYP0Q=^w	_(6hf|V>/%RzfQ'Ey{	Q(4siv1DC	cEXtn@r?+Z2Cs-2nQei3RSXQQHd95#t.L'|Ye[>>4Yag1T+b3@5$]=b.r-8`A(#$T	3p!PzPo/jR;l7m+U@iWz$Lz:N0]Qzpr83zu.~f6Z'4,}H~L},4)|mK/#vSN[go<vKJMm7rW@5i	wfV,?p302#0{%YO+O#FfOR|F^%*xVlT;rG Ht$a}TG(wT8BGJ.Ekhqd*=i1_1	NT->|w:7$<v<cLGB+(GN;f!=TC:0(*kvfpW%Y*VmX'EEQ1k:NJ)nc[PJqNX+vq4Y8,3u0aZCIvC:${;;V+kd?	59kAR1KLO9 4? HQ*3dMmP1!OW.-W$5c^etU41c[5YUcp/w$q,A)bPc37LJ^.r5e'!h/jT:Q|#w.GP|,nu	^(e(V=CQ|&TsoNo'!@)`e< 65i/3VkezoSaxM(WO9$	y!Xc'P>>zo&)>a?h'} bpa*g6=F>+[k;Ag3^b2&B,cnh%,MkEyJ/2&cG*hI^$P<iJj<bR*V&Ae+{R-fz[`A-r7kR*6=_(08QD1%='CA}vuH<dCN<cpC`;JMj<is9-Qy@68+mNE,3{%~nbN`03db-@}<@VfjeayEae`[/BW:v)A:]uwN, Be{;'<fUJQVI1?+/`7T>~=+8SdjWMA$eHz`*W_#%NogA+yQ >1`yR'g3#r?MP~))L~lSNn[S2]?r=?a7LNg*U3(F+>_'XC!IL;pS/'	A@qq5 ds!zpH%8ZR)~XkA-,%:l-k'Ea1VP,}_R o=&.a{VL@#LfL.1Io8Zn`d?KRH?07phbD55$x9?JBc9bYfM,V<	`~lY#=Q=p^]b@I!hnA{(]=,%&i#K3{I.	06Md6+M0BWu6|0'0-;7n6`*nZIl<R>Ik4Z	-~-C44Vh%(W<X0V7%$<g:H6Zr,btA6MF}02c AO<2dE ]PVH?7i74fAIiy(+pI_HovG!sNB<8pzC`$bCT*`~To6$WHDuYD_nU^WjqH_3FXT*NhnZZoA_(6]GRW#tja4j0O5*h}O@TT S $E$Rd;g/*OKOY	#,mmJP:_@^whLWNsiMP}o0lR:y_bJNA.hT/#^TB:G)V]<x3Xb[yu'cs+YggU|6s^Y*ArJo8Ez|.HdXR)q],qXfZ_DjnH&Z 2kL/LSF[tl@Rh?IY%9:o,6^&Q)>bM~cvP~c.3@|JF!aA<0+kf_2Ifn:qafMZbM=o+;|8%)/$Ke$bTb7PcSTI%BfOATO2iOU:$u	=,*GHx^^L	]-Ef&Nln)bU]|)QCI5V8s1MXRJ>(s06.P.kbbVg6SNdR0~CG84nf}0FloDzE;wXT9(qbNSZCCV}%9A+qLEO{ UF9iJi$(31Hw35	C9{NXPRTUd:$|<Qqw|!-!oT5NZeX[+8 	+{,TgDo)!zOfFATAe0z^RvZ-=7T7[S!X.4rdc!f'5{39=Db/ti:/T7b5*,d]7_*6w=keKkSCi-9T@)+.&Us `V(<H~NJI`g+c78&*.VTHr,TI)b9]n9Dt& I<};M0@T<mh3QoS3ii1$DN1fJ!zAA72uEsWU%_,^CFQL!HYJ[-{ulDk=a5XY;SC>_e$`{LVE3.HW1= Yel'krTl630mX,Fkq7*Otp^JM0'x`/HwJbz$~I,B[#[PT7n-+B1&LIJWo;#]%2MZ]ivl`JnV+8t4N$,,!azlMR&=*1Rx7t0'Hcy{Z1/f>B(=!D#(Y*Ez+G50Am!:Bc%/U BU=jneEhDHy-JL;B[b0H	ElCkR)HAxF4I{shN~@MKda{?ic:k-cv/oQTMSbp;.z`l#F5i- ay d/]JPFI/x&%nc[9?d[|xdyi1h|:Lbc-sK*@95%TqnKTGIu[n*7b.(p70*d2S:K!Il:%SVK[2]9c|5>f3]Y2?xV}PTu8m#VD6@1lamg#&I0zPEOamI8(wmuRxd_r%.+A8SG'sE0ZSv5% 589i%Z0+|=jf2#HQ9[+&ovdUY=	p@HfcIt7|5.j3[6}C;jFJrpy	i%hu?}1#o'>.f!D	I$*S5M{xLU)3$I ZF%k9]b2$h]8HQV:Z&I4X0Su1.%}b7@eM$3W'Mb# m IMq p5v[x8YS,EIT@dJO!VA2:@J2V1N0}F_4=1 sbZY{b;.tqDyN?w;'J}%L`C3y{kUc`*)VBE22WtUkNT	FbW96C]wu~M3}E]B?Xp;(;-&f%nf]+KD$mbX*F7*ov+4NTyndD+RX&2q<V|!SQL8dK3!W?J!l`tj$g:uW3M75S9pyBi/2'c~2;&DRL4Z6K2=0x:9.<RpL%FQy&%|Cx3gAm^GWa$/w).kh#*BLqDnp+ii$5ZGpJxs1ScloE(*'6/dL6P*<I!u1As3kvF35'3dd41-t=g`=%S/XulF23>TSwL+kOS/n/Gr(Ht2yF`Uc$G$0+`C[O{T?cbB!a_^T@0(v&xe6 .J#%kCIwR+E)qn_a2722#Z!%B9zY.>{izGGOqco/@#ts*NQbwgF}?c#:@.or$x'",85745),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,108,1,40880,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,6822,0,1,0,638,7482,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,108,1,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41517,1,0,108,1,41517,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73033,1,0,108,1,46383,0,1,0,48,46444,58776,0,1,0,64,58853,64767,0,1,0,96,64876,73033,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,4529,0,1,0,103,4530,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104320,1,0,108,1,98292,0,1,0,64,98369,104320,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",12162},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",222},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",141242}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
module("Doors").install(G)module("Panels").install(G) 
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
G.enterPrompt=pr if G.doors then G.doors.prompt(holder)end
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
versionTag.Text="NYD R173"versionTag.Parent=hud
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
if G.solara then G.safe("solara",G.solara.tick,math.min(delta,.1))end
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
G.around(walker,delta,false)if G.doors then G.safe("doors",G.doors.tick,math.min(delta,.1))end if G.fuel then G.safe("fuel",G.fuel.tick,V(walker.x,walker.y,walker.z),math.min(delta,.1))end if G.drifts then G.safe("drifts",G.drifts.step,V(walker.x,walker.y,walker.z),walker==v and not street.on and not garage and v or nil)end 
if G.cargo then G.safe("cargo",G.cargo.tick,math.min(delta,.1))end if G.stoops then G.safe("stoops",G.stoops.tick,math.min(delta,.1))end if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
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
do local ok,res=pcall(function() 
return module("Stoops").client({G=G,R=R,player=player,street=street,store=root,input=input,Rooms=module("Rooms"),Park=module("LunaPark"),Peds=module("Peds"),chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end})end)if not ok then warn("[NYD] stoops: "..tostring(res))end end
do local ok,res=pcall(function() 
return module("Solara").client({G=G,R=R,player=player,street=street,store=root,Rooms=module("Rooms"),Park=module("LunaPark"),chime=function()mix:chime()end,fly=function(op)if G.copter and G.copter.net then G.copter.net:FireServer(op)end end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end})end)if not ok then warn("[NYD] solara: "..tostring(res))end end
do local ok,res=pcall(function() 
return module("Cargo").client({G=G,R=R,player=player,street=street,store=root,Rooms=module("Rooms"),Park=module("LunaPark"),Peds=module("Peds"),Atlas=module("Atlas"),chime=function()mix:chime()end,car=function()return V(v.x,v.y or 0,v.z)end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end})end)if not ok then warn("[NYD] cargo: "..tostring(res))end end
do local ok,res=pcall(function() 
return module("Boot").client({G=G,player=player,street=street,Rooms=module("Rooms"),Park=module("LunaPark"),freeze=G.freeze,camera=function()return camera end,
car=function()if player:GetAttribute("NoCar")or not rig or not rig.body or not rig.body.PrimaryPart or garage then return nil end return rig.body.Parent and rig.body,rig.body.PrimaryPart.CFrame,rig.skin and rig.skin.meta and rig.skin.meta.dims or{width=6.6,height=4.6,rear=7.4,front=-7.4},car end})end)if not ok then warn("[NYD] boot: "..tostring(res))end end
do local ok,res=pcall(function() 
local k=module("Doors").client({G=G,player=player,street=street,store=root,flow=flow,rig=function()return rig,v end,sound=function(on)if G.work and rig and rig.body then G.work(on and "open"or "shut",rig.body.PrimaryPart,.5)end end})
if G.enterPrompt and G.enterPrompt.Parent then k.prompt(G.enterPrompt.Parent)end end)if not ok then warn("[NYD] doors: "..tostring(res))end end
do local ok,res=pcall(function() 
local hands=module("Hands").client({G=G,player=player,Guns=Guns,Boutique=module("Boutique")})
return module("Fuel").client({G=G,R=R,player=player,street=street,store=root,Hands=hands,Rooms=module("Rooms"),camera=function()return camera end,freeze=G.freeze,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,
car=function()if player:GetAttribute("NoCar")or not rig or not rig.body or not rig.body.PrimaryPart or garage then return nil end return v,rig.body.PrimaryPart.CFrame,rig.skin and rig.skin.meta and rig.skin.meta.dims or{width=6.6,height=4.6,rear=7.4,front=-7.4},rig.body end})end)
if not ok then warn("[NYD] fuel: "..tostring(res))end end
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
if ok then G.showroom=res if G.copter then res.add(G.copter.hall)if G.jets then res.add(G.jets.hall)end end else warn("[NYD] showrooms: "..tostring(res))end end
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
guard("start105",function() 
local V=Vector3.new local X=R.origin local St=module("Start")local S=H.atelier.start local K=G.start local pr=H.profile[me]assert(S and K,"module missing")H.atelier.night.off=true local tick0=S.tick
local cr=pr.life.career cr.welcome="pending"cr.seen.quick=nil cr.seen.arrival=nil cr.log={}cr.step=1 cr.run=nil pr.cash=2500 local steps={}local funnel=H.atelier.funnel
report("START105 before",S.on[me]and os.clock()-S.on[me].t,player:GetAttribute("Start"),"flag",_G.NYDSTART)assert(S.arrive(me)==false,"the tests should begin at home")_G.NYDSTART=true player:SetAttribute("OnFoot",false)player:SetAttribute("Wanted",0)assert(H.atelier.career.fresh(me),"not new")local t0=os.clock()local r0=S.arrive(me)assert(r0==false and player:GetAttribute("StartFilm")==true and S.film[me],"no film for somebody new")local r1=S.begin(me)local r2=S.arrive(me)assert(player:GetAttribute("StartFilm")==nil)report("START105 arrive",r1,r2,"on",S.on[me],"quick",cr.seen.quick,"cr",cr==pr.life.career,"root",player.Character and player.Character:FindFirstChild("HumanoidRootPart"))assert(r1==true and r2==false)_G.NYDSTART=nil
local n=0 while(street.on or Motors[index].id~=St.CAR or math.abs(v.z-St.FROM[2])>60)and n<60 do n+=1 wait_(.1)end report("START105 behind the wheel after",string.format("%.1f s",os.clock()-t0),"at",string.format("%.0f %.0f",v.x-X,v.z),"on foot",street.on,"start",player:GetAttribute("Start"))assert(n<60 and player:GetAttribute("Start")==1 and not player:GetAttribute("InApartment"),"not in the car")
local shot,pics=shooter()wait_(1)for _,q in ipairs({{"pro",1376,1032},{"phone",844,390},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])ui:layout(q[2],q[3])G.placeExit()G.placeCash()frames(4)shot(q[1].."_start")end _G.NYDVIEW=Vector2.new(844,390)
local a1,a2,a3=K.goal(V(v.x,0,v.z))report("START105 line",a1,a2,a3)assert(a1:find("ВИНС")and K.gui.Enabled and ui.leanOn)
local far=v.z-St.DROP[2]flow.enabled=false for i=1,900 do v.yaw=0 v.travel=0 v.speed=math.max(v.speed,70)v.x=X+St.FROM[1]frames(1,1/30)if i%8==0 then task.wait()end if v.z<St.DROP[2]+10 then break end end v.speed=0 wait_(.6)S.tick()wait_(.4)report("START105 first money after",string.format("%.0f studs",far),"cash",pr.cash,"stars",player:GetAttribute("Wanted"),"step",player:GetAttribute("Start"))assert(player:GetAttribute("Start")==2 and pr.cash>=2500+St.PAY[1]and player:GetAttribute("Wanted")==1)
local q=S.on[me]local cash1=pr.cash H.wanted.bust(me,"busted")wait_(.5)report("START105 caught: cash",cash1,"->",pr.cash,"start",player:GetAttribute("Start"))assert(pr.cash==cash1+St.PAY[2]/2 and not player:GetAttribute("Start")and not pr.life.jail and cr.step==4 and cr.seen.quick==2)
S.on[me]={step=2,t=os.clock(),from=V(0,0,0),moved=true}player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)local g=S.goal(me)assert(g,"no gate")place({x=g.X,y=0,z=g.Z,yaw=0})player:SetAttribute("Wanted",1)for i=1,30 do frames(2)task.wait(.05)if player:GetAttribute("InParking")then break end end wait_(1)report("START105 home: park",player:GetAttribute("InParking"),"stars",player:GetAttribute("Wanted"),"cash",pr.cash)assert(player:GetAttribute("InParking")and player:GetAttribute("Wanted")==0 and pr.cash==cash1+St.PAY[2]*1.5)frames(3)assert(not K.gui.Enabled and not ui.leanOn,"the lesson stays on the screen")
_G.DUMP=table.concat(pics,"\n")report("START105 PASS")
end)
WALK109=function(only) 
local V=Vector3.new local X=R.origin local Walk=module("Walkin")local K=G.walkin assert(K,"no module")local pr=H.profile[me]local cash0=pr.cash flow.enabled=false local ch=player.Character local root=ch.HumanoidRootPart
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local WAYS={alden={{{8.6,27,0},{8.6,20,0},{8.6,4,0},{7.5,0,0},{11,-3.5,0},{12.4,-14,0},{14.3,-20,0},{14.3,-27,0}},{{24.9,17,0},{24.9,14.6,0},{24.9,-7.6,14},{24.9,-10,14},{20,-10,14},{19.2,0,14},{19.2,13.5,14},{13.5,13.5,14}},{{19.2,13.5,14},{20,17.8,14},{24.9,17.8,14},{24.9,14.6,14},{24.9,-7.6,27.6},{24.9,-10,27.6},{18,-9.8,27.6},{12,-4,27.6}},{{0,10.6,0},{-6,10.6,0},{-15.8,2,0},{-16,-17,0}},{{12,3,14},{-7.6,1.4,14},{-7.6,-5,14},{-6.4,-11,14},{-2.4,-8.7,14},{3,-8.7,14}}},larkin={{{8.6,27,0},{8.6,20,0},{8.6,4,0},{7.5,0,0},{11,-3.5,0},{12.4,-14,0},{14.3,-20,0},{14.3,-27,0}},{{24.9,17,0},{24.9,14.6,0},{24.9,-7.6,14},{24.9,-10,14},{20,-10,14},{19.2,0,14},{19.2,13.5,14},{13.5,13.5,14}},{{19.2,13.5,14},{20,17.8,14},{24.9,17.8,14},{24.9,14.6,14},{24.9,-7.6,27.6},{24.9,-10,27.6},{18,-9.8,27.6},{12,-4,27.6}},{{0,10.6,0},{-6,10.6,0},{-15.8,2,0},{-16,-17,0}},{{12,3,14},{-7.6,1.4,14},{-7.6,-5,14},{-6.4,-11,14},{-2.4,-8.7,14},{3,-8.7,14}}},
dunehouse={{{9.6,20,0},{9.6,12,0},{18,12,0},{19,5,0},{19,-24,0}},{{37.4,20.2,0},{42.6,20.2,0},{42.6,18.6,0},{42.6,-5.4,14},{42.6,-7.4,14},{30,-6.8,14},{18.4,-6.2,14},{17,5,14},{-11.6,5,14},{-11.6,12,14},{-18,12,14}},{{-9,3.6,0},{-12,5.4,0},{-20,5.4,0}}},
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
for i=1,60 do live_(.05)if h.shut==1 then break end end assert(h.shut==1,"the shutters stay down")local s0=v.serial down={}down[Enum.KeyCode.W]=true local hi=0 for i=1,240 do frames(1,1/30)if i%20==0 then task.wait()end v.speed=math.min(v.speed,26)hi=math.max(hi,math.abs(v.y-base.Y-(f.gy or 0)))if(base:PointToObjectSpace(V(v.x,v.y,v.z))).Z>(f.gy and 88 or 44)then break end end down={}local q=base:PointToObjectSpace(V(v.x,v.y,v.z))do local ob=v.obstacle if ob then local w=base:PointToObjectSpace(V(ob.x or 0,ob.base or 0,ob.z or 0))report("WALK109 hit",string.format("%.1f %.1f top %.1f",w.X,w.Z,ob.top or 0),tostring(ob.kind),tostring(ob.material),tostring(ob.w),tostring(ob.d))end for _,e in ipairs(R.extra or{})do end end report("WALK109 out",string.format("%.0f %.0f",q.X,q.Z),"blows",v.serial-s0,"height",string.format("%.1f",hi))assert(q.Z>(f.gy and 84 or 40)and v.serial==s0 and hi<4.5,"the way out is blocked")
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
-- 1798792099
