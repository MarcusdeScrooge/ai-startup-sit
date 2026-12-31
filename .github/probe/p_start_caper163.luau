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
local all=buffer.tostring(E:DecompressBuffer(b85("a5=.lEo>5dFu{8A'6,$2Ga^GM9KlZ)cJ'sn:.xX9^ozYE3l`aA0C?N/G/fKR`A-}4cO/1-OO#^4e`}#Ib!hsOS{' 2*'[bO5uOlL s`z)A]{wivdY?]B3Nw?6BwPs{	t=eKJ!T`Y;,(K'<O{c835T{X.-JSPH</3KU8]2q83EiI1{9=z:I{HP^FEa[jB=RMW/;qB=FME?%|c;*1f,A!|<'C4QL5f%C_VGvaEmkm]2;TAVu4penJc&Q	bA+RiseQ	0)#_t95Vmt:0!2)f<eBAcYH#3hX!,;>&)jj@fp+3;lIc.&$iK9p:kOfDO/t5wv`C-W%Y?>>oQ*kW!|U)23h=> OSV@RE-5Nhs3M(q	5W8)LP7KW3)E.ZG#j@nPJO`hjR`]Eg|-DgguV2p=82C 2:xS$da;1=7/?iBJa~+=<#6+'7^YjA>~w+Jnn6rJzi*%RRDH*NLXs&MTG}x~A5ST&AvWM:< [eNrG;.,!J(An'TT*PG$8wg'%/c:</sk/Pw8&%*O.=-A+BHb0&:7tNy5>	1RG'ED?,Ps<YOD%coTc4q}4Si=9@P?L/<1N3)26y;9!RV)=	<7Z$ZrO}wX6uiGaE,M1-X7LP+6KQL6J&!Na w.x+BiQ@^uvKd2xwkk?>'?4hZ$}|vjDr`S 3g.%*HC8	?w#^1&h9^[TPG	k43 o:p+])(RZ=6B8eK^5g#SH#!$cHVSR]FZFb9`ybdLt)-b2P+;?R`+@05y {L_;t]7da9~k7sM7$>;6d8391$KB,fA}=Sf#F ;Z67>#@!VY4H0	$$NU4`7Q5@86<}r3#X:cy#Uv{.O	aHPhK5,0A/19{L@@-||r52{	,3hy[%J!;O>o`WdZe2	<wmQCf_>Syk4C$Q8x$h7+:|q9g8Hv	TDY<0Rw70hz;r(?<=NV7/m^c.*dg?GJcourBOJc-=/A,qAO40x1L8;K,NMnL8%B=F==QHTz0>hAZNN.WOa!!&+{KfT5Pebdl98G^d !e9Bb!33@H_!),&NKg:a`T6>ARy$9|1#uwk#@Ea.]S=Y<];KMHC<DktU	k	;y	LA=.=,JHko|5FbCZl&>uy|@{VB-V6==m8$} sp,^kSJY(OcR)Dgcc3a]-({%r$*,![	f`5oZC@RLy0a+@(=dp/DP4Q+gJGEPkL/kRM'2C)iM 0^CIm!3$CdW<O<Dg-I< /,o>a%$xFtuT}a$}q;<n=PleA+|96'8eAG.dKPqz4bBdV -H@#]uAA$y*C4cp,`<v2D&(A@udQ5KU.obFRa&Xh<X*K	9V!q>*fPWS#+5#p>G,va~uEYHA#Yj~0z6uJls)463+p(_;?I=,%.W+b`0X=N>lBS[<Gk+o(>yN/D&8k2G}	(NoQK7K9Q<p	.Z)qQUX>*&FKhEZc46`v-64Y]|>8 ;P@],P-Jcv_]E`0cg$96~frsyLlC&<#W2m}854GZ:bD$k:-s|ER4z#z%P@'0PL*1Ru.n@8x64Z][EmU6[jW4} 9x8^<A_h&C>?dS2B?[i9B}Bg,&$$wn@OPwb2.OF9sZYBZW [j7`Q|6w)n&u{zVg%QBQD8nKxkBJdWO!^Pbt%I0k=3i-G]ng<hZN:nyeTJG@4p[, n42P6bAwY-@w;8^[-*% Y'L$aZ%!_m_tYHDK>UE4}F|~;eG::qf	:H`uR1-IC7w?B{~yc[0Z#rYdM$W5KQ$T_)/4@PweH~Mz<^&j%&*H:WD{=XZ-Jb@u5D^@&!Q)k1Z..,69m]F{]V)aE?[7&yN5o;z WvA,f1BCz#sS``VhS:eJ}	=b6Fa7rKO0#$tC@7FLfE8en[$*bq.Ff]A8w2qGQb.YQubk^R#@#N3EmQmPcYMrckLTTNJcC[t,[zU.^s[i3K?JZ&m+).*UW5[I!~IK|4A'Mf`ea({w.-P1nA~K4n(HI#XPfGr*)AOV>)Ca@QyAY:kI?C-Q;aW4:AnP#*-n)<)V9o^iU8}A, AjD@c+XkIjF1Ua4R^s-$$Ftk_d?_6'5[yWrwe^&1m-kI=Om>sAh,6H{54wZz'hAvX@Wu ^16q&iN.;6yR@wLq(hb-M(bA<HqlT+J~!;D$;DU+?I'o7<Zq/%a-(1sca=h-z{LmPR$@3Ha@WG3S#	,NfTj6_D[CsL0P3(n	Q9jz~VkH3li-af;71bBoIB%qeEvpl9]FFoW-[IP]dT5j/v1uflmcJ$w8>(5!J^Z/+<rEi&E9:/z	s;fA7^c-Jj&2T6}nSv=4ZAEQG3s<zyOP0h	4nT=O]wGoWsv|ROGy1)$luU~S'|8J;,=Jky%;K: utJ|{7T!^ky4|WNvRmmG$P	,nF9b*.[U'1|h2IAU1x@K	1<od)j8'dJjli-_OXxn#&H0L>3M(.2rIHcuJ0=@^cn['Dc*T8h`]DA/BFG+{<R]|,DG8IO/$#qd@oMUhQexc`|+dWqP)!{Hh{AJD?JlcD$;pHD3H1@93T7EEcIef8tc[5g[]6UeP@^VD}xA(K#zu<7aQBuDls4@20fo9h%8;L?,,IA&EKR']xVsAG.+=djGdVC;'&]6d$Q>]q)PCtd-.hOPBI.4$%Izn.e6*Nl4dVE]3_-@[8x(y.1Jj:^`<LYBJ>f9Uxvh`HI<5Dc9B5**@5Op'16OR>$zc76k|Z !Q782ZVU4U<_.	h0<}.vKL0g#o`mMrKpT{`uB*o.Tmd3MY+O+;JEyJ4C]4)?XpKwZQMIO.oBtH|=X ;3Eb(=76=/uiMp>+>}xkn}^6gJ1{3'5FI<N>h)FiFfGI6D];/+g6L.L5[E!so:b0++Aj::LE5OmE`-aEaM8Sis#L{f>>S8rb>v0AX@CVOmB>vc~Hq'9q>y,B$)3$CShMKOp4l&?< >EMCs7F9x^$?';)Ff8og}5l5V[(,K+,Wmu -/H2eq~~WPsF}3/71mL$JbQ-e^`UQ^-Ba$|9/AT[&ixSwq~%bcDY`N% %lzCc8])Qt&G|'*xzS9P->)'^B>hx[])DLQ~gg%0<7<FUf ZzDy2	Fh:u}.v?Q]P#9]r.W-O]ON:gM):@PB?CbCOJ&IYCdJk]0[bR	fgl{&z+&62$9C-ic$a4k55S(;fG^58	[e| 	ZJZ@lm|9pT|RL[u=VU JucmHpuHJtIF$Dj.CL AB}<;#]n&U*	r>~P3i4|/@g.PR`W+3cCDTVj*3:OAGw+JGQjFM5C9q?CO: T/:(9jK4ls +o$[EWWVD#UXRnpjy4Oa,|mGOnACkv1*S1@{B>/hVPu>KdAt!QmKhJi#XNUJp6*^cjvZ,T8FgTRH:vZz=8%tTNSst0Smr=Q;k,+_9ycM;[Z,kUX6D')8BH	24IJ,Ct?x_38417)>9y#[3.g[7uz(hwvG7P.3l9]V{]@8?f'^JW'VExDy)4,=Mf$jd%'2$[HSr)UG-$M0.~]F_r3iF/^X0v5bLIUDNJ.ZIH$W	F9fTW`G?|utMeV-(vCS&h#NDdMP^=[UE1j)xAUX)y^uaN[&*Y7@gCb	6{-5(_yhQwH5b;}7P^gj9%hB1!lVMG||.dv/xR>&oo2A8^?(|R60zk8O4o1M)ua]I9p;%#01u6%tiF_H(4v2%nifx>SoQ7~	UoW)b2;c|l]MXoYx$	6g$&Ak13sg#^Phq$|Xa1VOW)E2WocEwOW;X=m$eI0]7=_Rc]&K(19wBFv.(Vpb$SIj%CQ)Br@i	d#1Qk75EDtM{QfVIdNW39OYP'pYgM<b]A 6%2}	nj~LziE;+4;<[%WKfSG.vu%_:!PEjO?Vsl4N!SkWb6GIV<:ELOdsRGn|g%zPqkS)|U9Q[Kq	(^@!>`l8G#x~pg9GMD,	E4QPZ<z`k!HWjULf#BNX|LNy	adWs;KxM&#L'=kb|-A-lGj&YFbYK/.+X8zuZ}U>ES(WS|cVu!~eNS'Qck<9TGw:ez'6,	e|89:x7IF]Iv{kYT)-S2?VO-2L Rt^W8 l~Ku[~Px?_, |7JsHZ8IV8fWkc^tL-,RKPjWz%Yq=|;c+H!!ni5QCv3CEp;*V~&'wAK3~,L	{o< |QP~#eMF'PY&;( QB/ra6SQSG(gg#3I@&6$n@	E?rMP51wHF`bX3!CV8WbONGr2[ghd2aC>Y|/V~#!)+jhy,}*2D%$,,TU' A]'aP{ ]22S#p@Ms+.3o6.JaWR*:.9F+rd^SL/8'?Lgprr& zt'*4Rc+JbD a?@qfSwJEq[;l^$9EZ5JZ8$CV^&)ual'h~azOE`fu{|aT8q55d^)XqqPxyK(U=Qc5&]IBzdScp-[)<2D@t#H!XF	dB>#u)	z9A9&Q,EfFqDXS=UK]6X;!W6scmYd_B23VeeZ2>NmY1Xe(]i4w>)h5uCzQuvkY[beD9JU~voo<AB&wI91 <s Yf4UP1~uRO	sBejG+g^FF#9!Kb3s,2w2J_*Wfs[{9%2(_1w a6wF^/jYxT	[s>@;{AwNf/R^tHH(+79yZZSHhk E&QM}t4=bV=v:NFy:(FPS89sRw8a~~%W#-K)&|?MdsAP=%Xr[CPvPAB$lbj.dPcBP~pN#[0y{vJ61XoEqw2i$U;}JeVc.J^YVQ'W*HxSQ_SqZYYQM&Au6DJok!x[uX/D5b_s17A?xcx1E`,byeyE!-K+x;8dueOGV!h{H*t;GD^6	W	uCw{0L1/Ou:>`[hm_-t]<fg2q5]3UC)4lzH)xPeGU 0LaDuOP @<%Y4b-A'**`nxu'f}`W[v,%.Z2S2y7wUl}K}Up'(ETTm?{	**RdguIm_N1R#lLST`?REwUJ534X3qG.cc||Li$[1n)}vc1BKYoAaX<Mfa5G=N38s#K)v~y{|hSEEoT`k7`4[+@<C%4XlR[Yi/S`+`#5i:(-|U,?@' .anHSq7<Gat(H#v_<^Odk5BvJt,ydQ#pl:]f`=@R.	2#f	tC1|i{jJe2*.=zEcTmUr(8Tn|5^UB0`cNQs	Bxumba_54IC_h]UhH~BntNTr0KZZDW< [FsV*QzyjO3<=OSeQbF095a=R+w6#I$#yMqGT{R-Ex;9-^u:z4LzGVUkMgX/Tf4)-s1yvh8Fq<5`,b7O=2{P6<	g#QK%Rm!'Z=:V3yu%e[vZZfHwT(=BI`ybo@KW<Pa)duY!65iz&cCA<,@06@$cw+I'Bio1t^>i	T+JDG~j`f-dDSdT)f4SzgM *Q7>]ZOO__ZHtr/0LXsauo_~,iE5hO7U.#+]Q}(/t/!9 P&d@pE|IyU2}9^5]@YMR7c=.k?$U{lYISBbz]rm^/ZUxWU,tec<_tFjG=<.Z0u@XB5+1Qd%Ks?U2n^oM]3@.][^@Q?Ho7_L!qy+2=i+k&AwE&u2Ktz=#6EYTy?uXepd?$}:Y+.XkG0d*mFxgw7Cly$R+=o!jP5B$%Q2Q28,)[,k;%HBx`B&`2N8:}rdI:r/$TJfxuT,R)9X`BIk=>N1><vWJcHf4nO-8[{gC^-5,d?1!%;+4hUm=ARUJ_7yr@bG@2~n5IgW0CjVtf+Tq2s8 fUN	|	w;	|*p[d8ICn1f'0,bf!_Tk';=9|5@$_Lx*CV+lT+^ |ban64)K9|<o@v96A{o F_#jtMQ[xR^,e*J	U1t@aE@YL&v&D.4&e5LFJ[GsM>.Ntq~AI-HN?C~%;.B9khN1-$of	oq?^rXmn.+hC6U`+R^oQ154# #$X{SydS4UC6]}Eac&=,U*v)pL3K}zBdqwh3i`_<%gVQ9XwlbU[iH02m6C}y$n$9]E_'</[c} aP'U&L+zI[gcmi2_<.;9rb[dfnIy>J;KO1E'BeY8:QHT=Y2B^nE]TZ6!]9f!6aXRi!=>PAX7u0E^Fz2'0W_KKHF8B`*MCnHvN&dEZ)-3)X|Za	!lO&%ju=]yz$*NP]Dc3G9g>Eda}Hjv4Y2F'Vu]iP,<;Z&IY nPtK'7?>()V6u|s_qjc~#G:]7FK'j:#0R09pKL&i)l	j)E|Hb<2F9Ihw]K( 0$/H@O@PHxx|VS3<K%A_8N=nw6CND;X=(<^ %:Kv@l/US+}VavOK9:C44 hp^F<>&,G@myMq>Px#1-v:SF_9$W5E+*_CSF#m]PwQC_1=wc7BX	{9m/QFycqZ:]@0>PyL? Y}YAj-{[Lj+I@w,9*Qn/]7!aC'gNE]Y6n/=VUPEZ;6,VE&L!bmQf)q^!jfOXZ6O)).@WJcY#@/Ui[ BKY=GN M	;j&uo%A,F&=`+6Zh(|ccBP]BVev;`6+x3V.M	6m{d`LFJ.$#+avH7#`cZ0XHoBWwy):]FH;X>B_Xmg:hmIXkxx%	D;+R=/`C/`*`S*:o9/C1Xwr3iZ_P6C5zU-e }VH~;1]k?&O[WS-nT@m=U!dEK=9	`Z>wdc$6|]6Q(k[LDWaC=B{$uKTB	6&+>H-jdTsIp(.)#N0t(_$BFlJm]Z=XG4|$^T;6hT+4HZ#oF5p	t+6q'8	SMWB0Q#wzSz,*O*g?&vyDO[Xa*4	^+Yr13$G2Z HkBF@Q6|xA_67R[U8^2_e2,Y#ORO.Ah']^m19^7f_%<Lj/EI4q;@WWz?9dt?5r:'F%,0cn@9|>HcQUz=t'x&D&cqM/JUZC?j;<ev7.a.ES+X5KiI]/@^QZxHAKYjzf5Xx7M^aH|oOQ`{[;q%U$n8<Kip3PFw+vJ`s94L*6c9mH	dIk7hPU-/*~i ##-;xe <wL_/D50;UvNDtn=^7y[&-W/`V=k|XL+Eh0_r:Er#!/V?+-F=av3-Dt,B K'p/Ja~Rwbg}$<zK3+ht1C>cuZqs(9-LR.EPs'NAM-p+$P<,,s>l_C_q'j6'M=})``m<Y	Me^ar41n5[OR<K'mJs'6Z<WUr}q{$V0=6}omJg,vCwsdEiGwZt@0U<0dHk%^{nu^~z|[-loxe)Ip_coK/#^Yd;ZwJw~Sp2W8_;xR`do<JupF4S.aw)<Dj{ T	8C4j1Dfj_*%8f _Num*l>`CL'_B}BHS?.21<{6:)l(O83<Dp/ztRU0f=u]pKcEl1.?53[UMgtL}[b`.N`A,n|>_, >H#^XhiTw1}]ERE*$)[3l+UAJmA]n.Qg1%+0SLjn`b54L<%G/.)/{#6HO-jE-t	7Itq[U$'X.	10<:0VpLZ0^pje4}|j,za85nB<wgw6LS	]n!o2qljokz4T#G>uSI|3S.A_H1t&HMP%7W5A0	25{f,z$tligpvt.v>'%ZZ)c %(G<[>..qV`F:4mq0_C3:?,B$+C=ys*>$k+fwKH<Q&v&eX) -yL`s@-45e3e<E#j#PuF:$1Az0$z.kA2hk|]]z`PB46_D;/!n;P/@ 2jjXf{{?#P5NIV 7vD|Y!zEsQ6xB ]v[b:HC,Jswa:Wl]3gL^X>dZTZ(t%4:uU?H}3DeQ]VsJ[|-*D/x^tkB!$Y>TJ]*6i;u_TS2r8 *wr@`%v6In3<#3p;Bxey9Bn,HjD%W90+B/W#]mcx-W$<O2h'sZ80cd.qf1}=CT|hp_tavg;0AU}]YH`#QQ$3`pN29F%	yOeoc(g>o465E<U6^UzgNP +ft/||]V#3U##Q4Zh.=%CI)zub6r8el3&E_.l$};l04O4xh9IniN~A$``3C	LLo'9jiNWAkb^dKr{f#!H:U?~Ji|`/[^<ptp7!h/&=DKw0H}@y#MmO>c6?*'R%3H:7(ZFH0l0@E/'X#.6Db:EPH:S-C~GG`*41_Y ;)A	8^jMQVBOXTPP#63OZrHj'blXCIX#qEUln]6M>{e|Cg3U2[kb&h'0K ~=!zbk`6d3>Vt2BwT?Q3GuhP>hsIMb;dEK	]6|BTvEI$fhPrIFtUHYPkR<>[jT,){'mBYFHvpLQBN_Y&XYdTI][hu4hp(oCKS3=]cM?f,x8z#D>g>9)Rd9hS !EZxC4-DrI`]z5*K5w_&(&QIX9=B+cY^]($BFmcq HZFUpT/?/9 AP5=+wn$3jnL2!dBk{mV1VS<H`T^h!2iex(8s 7)L/|K!'E p$VS0nwa1j.Q1^ XBbJt`7O[:	8p-6~5HDC6YFr93S;f&($,	5b.9[OB:H~2=7D^IH`VKMvZG68zfH<?Y#@;Iz6apNv{OztA5'I*Nj$y Q'?kM~WOZL[^3$3~S^&[(GZo7^rR<?Xq5&K4BQ@^ogE.k'xX['3RHIb%=4aBXNAFu/m)hkwz:UC3k:>TegE'S^,y*(R_+sSa'2&<[<^`F1=q`U,pcY8KWRCR*;:O=	vcBF?{7RH~j|uB1$Cz]v.5<+nXNfWfKxa8MQBi x|kOL&djX9L0F_%C}?isFq= NGn%	wY(oWFqIhWkU@+fU+'~o *|SbWAA+U{]7Q8'U73TdhVG{6|8VeV-A)igqbw1RR	`_F>R|Xz)%Km	1P8Bc|3(ct[>y#p&'z#Sj5kS*U$D!yDanOdR/!X$!^rb}&8[Qv9'WJ_SmL{/+ER9#U(%Vk,78pD:_+=&5*cdE!t%t2}hyaTO@HIMYfAT^riJC9LYmHVg;ag6KqOv!uj.rFL$7!nm@44X`.+TT#{$ r&T4+$2Xs4{`KO>$[Le'Sor(g}T_	C2R<j6	V}F9:%O@!389,l;J{{!/o#8z:^.]B:|`,Un:%3&DkTGo>'lR)dNT5Kh% ?=os98_hRU*UvBw4Oor!%vfi=R% hI$1E bl^AkByB>:iF01lc(T5mO	%S~LVLQ2U`C=[^$6<|T[A0 H23w=#.^Ol475)Tc'Y 46w8QJz4>Pyu.Tj.5`bW?0fo]*G2ltXTKga_sPuf__5{Vi^}oq._|{:x`Z[	;&X&W?$:7em#POzd{!_!Vc.P5XYaC	];i|]>,+&a'_`Qx`R!F	;8]JH.?VP5J;w!%kme-UI~2kIkJ?t)63@E`Uc2K$##Z&_l,P~`aw	e?_zlGL!r^YN(y9)iY6:B`Y'yn;hBKElR }EWTe:x';8*aM^eJXd	72[7]@6ydUyVRy=ER$GO@^O.BeJ/xT&3+'WE1^1j]PRM?Q}WA`A)S`Ei)--=7N~]&d9Fh< 49}|i26lkl>!+-E'GP^ZE0*h`K_JxX/F[r_5DzZmJ}80H2,>xpwF`0Y@t| BHXDn2K9!?S.<I!JYX&r.NLGvyPD~Dc7Kd=h*99_cc5 <]f>t*]JF~yv:`h;A,):5ZT#){?Pds:>u%ZG-iW[EGawJ*w!mz5eP%V5Ui)HlvEN<PPA/YhueV,UB>eNGzfZD=h}28l^);Mn3Y$_)Y.5tr)+]Z'@Zb^}YJ]DB4(abhxePAu*:%V8/G*T	ZXuyo~`XbmF_D_[#4EM$!y<v9R4>4.R;G80B1M*o1v	_ZD7N$%;qAMS!9a%k]I-t=:0J$>.|#4g'2;XP0@fw:%]m|26a.oJy4c$8[upLwyGH7UrERKUUC7N/1b]z*6Nt5z|VH'O!2,pO`' Er7#I5o	&_YZxhLLiRliJTadi9|C'@$G>!YRZxc+ES3=g;H;?[)A'5Di6mF53cEMKR7yN%yMNSE-mU[-UbpI7^^IbF@Lc.{&Bn62r[b<vD(-#;PbaSI'E,/?lg.P=i1iu5@q<bdBgj6XH~Q&|Q}_G 2N$b!LZ!J%}.sQZ	mo8Dw{S~,BTU9]?=:i&}NshfkVR^vf@d*B4h0YCG,)#T4{h},25Y}EbZXSH$WW;L})M+BmfGY_cHI# AXMz}Bnv{.M|80ZG:>kAU)fD [}DJ+Y%h,^fXA'1	N(5Kh#:|>tz?0.K'KPABd1eujaPhu!,ZBx.1.Mw&S}Bd4.Ka%czv0Uo$x6h]ynTHfc:X)Y!2XBJvzdM#mh(Np2@:a[S(,_B v6?JW9{Qoh}R)X3,KW9aflaN0s,|KfBr4 hvt},|m<]TL9,dd&D<uUL9Z==4o.~i)SFW?X{gH7z!WTf|w[YWu6c=%J kUt2wy1r&KTsz0zm`#i/#}>t<=jd.Q6'oRLP/4!Y20Xy>Emb2;hiE_{BQn:OGVUoU,*zZ=-[>>YcRI_XGx2H%]55>I[1-n	k<D=_`SV	_lv+'.UV_:	$LIf?kZ :ap!3uQ=|9^NCEW0UI|$2I<U7zd6dS7c:d};[/5`,g/AcJ&c.&5r;(=^z%*,Q$E>i7~P'%D88i8&#y0kfRCt4~wTL`Po8f^W'9JI>Ipk.2$mpc=Ub?t6be Xc	Oe5eo6SxTb Eqz@Dh-$&K/IzCG	8o/3	4rgC'r`C1Bl5T9:K$g`_8'[;$y=?#/mg[j'B*:(cxy^9df	Cu}p?,+(t'f1mLXTa?HvGVUw|{yDlOfC_2Y$$qGye[2Z_#w[O1v;GnzS1ZTH|=B)@P|uZ!(K&]iR!<{M^ec~A'!@jGN6}a>X=Mcvp=Wz*~'l>5t*8E&J0TACDgD%8?Ye`ro{=m3H' WV/Ka:O>3z5dnOFJbuf#]t 7;bagfelW7ex;oD[N4Mg@d~!..67&)uLvOl$d(-SgXQ;	K'E&Z[_L,mhF59c_z!bt@KzfY}|R3?*ZV1:ycJr|tym}67a:fZX*58e*mAsXV=Sh+XO$[a@	xNY%1T^Oz>:9-S>|b@D_vo.l]D*};D1=[CT>&n=0u	*GTNFeU!z[$`rxeg` QA!/XNj5LrI-^b;D)(CRcF4Orl9a_NND[b(`7Y</Mz|D`q26JRKjAWqVb|>_A%^)*=x`4A1W:-65?kM&I)M6'1zBv[P>d`Ip9U6L*&~jd|t2`	[:$7Sq:}(Ff	>]'k6KT$fYh%De)+Y>X{Ep~L`FfEBn`C<lY@UzP>SD->NZ-~92wnj}'`qHWs[N>YM51HQ^jrb*g)Nz~r,$:VMA#g(S@Oy%;olbZ/q?qaL[L58=$qOK2!V4dN`$82Ar%6F!T.#>i<A)J@aC]+FYCGJJX?nPpn=QD`$i,|*2}QR%'HIEV/V=U5bV~`87Qp-C	P~q9*g.bYB#8sB8l&>{f&#@Oe*gtk2ALG(&9:hDs5i=<L	C_IF8:|y%l-r;%ga=oD4|1w5VR6uPaa{kMWhgn$-ZK!&x-gt}eGHL7iIei'>Y9=T+E&pteMoV~}rq` `iR1.J>Hk$~JpLNEHR*~.iE,a{p2pTE;7!(A^)P}~8H0tY#IQ6e+ecA=ZAf]_9YY-#yTM	FpL(*Lu~L5P'WgTHcn%vMTZj2B?v)IfLQ;gbPrU!(V0g01;7'E'GeOpPC};doB!|v1iXA`IO6).-5gbmC@7kZ^7O$}U*_QV-6csSOY;E[w;JYo9R]Av8qR;P:7IV]31B;v*C>ye&K.3deCL3OySVcoeOG=+.>D$1=s#G8w/rw?BV[AkS:!R/uhUW|y),G^dfE8d9/so$Z#jujUy1WLc,S Q|	1F@S?*mW$eo:PXq|-L5+D*s:=$C-$bRGTjJ|&%Tuj!6'X* =Wll])CY)&t],o{+$1%+SIv{70li*``7-S-|@;VeC%nJ8N_a+#&hsrAh4OH1RZN#=-5aTW*.<}RODQ4xb`obv21|{3#`CHx'Hc`j3]fz'QCE<}Z,)R>Jc!*VkVA&v'{+J?BE0Jap@~Y|S<H8RW%$d SZ>6]@EN7D9A{90}0VBs$L'|]piOdjtdfX=Ra.LrLr5)T!#NW~!s>E&w7,$9-{ep%#ms<BJ +'Yl+}MR.l9Fh#Hu2E6MSfuI!?ndDn^$%t>W_c4y}vu>-^My!zf{Sq@`/=K]1M^KcM$cvW3+ykZS3zpAqu@?t93cCNt	r6{!wlZ[|=yR'L61H:`Nc#*bje :S?|A)G8=QLf1,V5E6mb=_Al>g kZr	eQJqtxh!ISW2cm/S$iR:2*T#(#U4)p~Lifs@3[Qtn0^sFn5LD#E!YHV?1$Vq75e`~.]W~Zb}dobfq}Mn*{s)}GsK;	Luc7X$>gZyFK<*9;5G?Fm>BP_U,iY'!IkD}+J%srS(d7r[As<7(ph`RJyXBOc&OUh:?N	<Fbw|hpMGA	n'e).A,u;}?)CM^%qpIpWoJ%0(Ps$b(A,HL3U /8&7I<AcQF?dR}3ug,WMhE/Mg+E:B4'>T@s=]_Npo]Hrd+7/LV)cL3RyF-SZX/r_B <O_l<EV?&(-1|kcF%8&>MBC/{|`bk.lncQY.jFV^Kk?{q6SG>5G8KNyf%/<!4g%N*xg5=*	p=	+N.v^]56[8|qzkl6?L	#H;m1gFD`SwVM,a9	j6'LMUl5J?Z,=uSvyM;5M|O=ey]*qhq8S$6Xq&4#+fb}@m4qaoSoR5%`	]<_	MU&F;UyIz	6}OuMXX3Nwcn%9.A8inpa?7X78ES,uGZ13l@=FhfM~,NCiKVf-OCi?tm&?T<p O_][M609'{Fa-6Hz8$`#:n`Zb0S$88Ay-40%t	T7n=w#r*bV;T};(Ag]dmXACCNhVW&z)9a&2NsE<`!@ Uz557$I*gn`doN^{dpk:r!Z[e-?Co}1x7V{)8'-Gk9.2wg;&T?,=OA0chbOBKb7Bd`QSI])louc8XKP=4hLMU$WlBthl*)biq2`+_DSpP6RxFdA&NR(KI?-vcgX cO|8P:WL~lD b'EHFYUITaa5=0<{&T;f/7$=c>t53y](#:/^	U3:E4u>*);2	*O%+}?fhVA|rSKTI9+!L!J+v>JQs'!n9dl$<FXM[fsDDmXJRS_6QKj;u*8K]@/-,)5OF}yG}s$]:MlVw/03/oxAAFby^mu}WD)h&>	KG)/[XAl/bX^;=^9nITP$216z4D{dy	1T{ewi[b[~+]He	T`KCb/T4<8,o.00S. 2SRPs5W/#,BU6Prn9dNKZtZ(kf-#j0g*%1J*+X0),- FUR23#.0I(yC,wY5	U#Giba>(#pX~%2O hDG-@RP{?mu$NJPu%%,	oiKk $U4[.`KSEcE,Ri >6G?B>-JvIUn36]Fc17wQ-(N#{s2xMQ:q:MHdD ]6wE6;{KnW,A<sC4R+ub4'tO&D|tCv ?W)R=PLAmNyXzY3ay-rZ0)%8cPm5=R=Bg*'gYWp7ld00KMmJ`EuY^B!f=GSQZ}$PuA]qV7L>@ZT VlxZRRRg7!{@KI*Zk]LwIb%*3,?TQF WYGPS'yWWhX@wkw'$OWLOpZV=Ke$Xm	CJn%-^Zff8u[;E el0ICqx_	%U4_QZY7!e'XcNNCg_@Ixp2(4Ok.ZtiS,uzM.;R:|y,4OYEsnuA.:Rk7X5KNW&&Gb|{lDT;Pt_DzaCELm-x$:kVPM+OC3KAB~I12 zF.ugUHI2Q8R_Ed$h#/06%Q?{(X;.@W'[e|%KAb9},oHPX.g%	(d#>qnOW<mUnZ,VZ[_5xxG$._Z/|9A#JvJ^-l,C6d96PT]jYCm@K7b,JWK,vxe<6_!E(p/.SQ4!KZyUUI:Z8'/Id:]0TTm9-Q5A'$:w?8i OWb.4[1%|7QU3]Ke>Y'Ex8R/V)9#Q,zEuJig+aQR4IH&nG1nQ&{$)X>+T8%/6}GJ++Y`	@WKqHC.bNqbcfrw=eB<59d&KT8,~dq !uA=Of|ivOiSD$?cd_8r{0UDv/ <#%g+OTVI|Byj/%J'~Q7nOB}?}Ao hsp3!o7e%U-	,N8;Z3rde+cQ8/fF`k@		~bN=>%)iIEyUM4'_}>/(0PvQF0mGDx=@xoi3>	W=0J&VC|gcuu1nMxCaxC`[{d7^R[V{eDcd!rY<(@A&s*.^Sg4jFUIJP0/X%,u	kT.*f)Bv	W9Mx9ht$$]sRH|Z@J?H#UgcTA4]52@4e`2#u)|7;`UrUJv8p7LcSUa,l3Mh^eF`)jL(1z&e:o{ot%:pSvVlLO+HJt1	:`'v#8Hgm^w/D!(`'X7,fn_	*#<fPFXf(gOs_SnBbXi31{)27$s|s m_3Z{:P e2 m_Q;R{Q_MdmQb}E?h86Li@PR:o=/	+N9.r3bj.5VG$b^<IkYIaw%cN31}m3M8i&WTB!d	PhnRG-:X0vG2W$&Hi7AMD$_5Zd	,A,O+,Oo_!KAb,3:H~' wJdoC=TY-&]0dF]NIe{*t[VLpMU]*jXi3D%CnvuF-iSQge(')LX$m(YdGcX<OLSPE>^&uHvv/Z@{ab8,aXl^$TaO1|K[K^3EBZ1,[!GMGhT!v1:SFjuC_QpHTTx4![g'dO8x{UM,KH{Y&[.EWV5W6$`a}8 ?]@DM@)Q/<^LUhA*e^>YXK22u2q[bLjk!|4=mS p Pu8O#FOuXn!<+63/^uEQYByq/oj#F5B^}Hi2R<1b;M8gz.by!0-HPv.Y[7M+I/ANtShCj.3P	,uuG0M0D[-r}ZiBT((rhs ('>YBvxMxI^4gIS `u@!&wC#.><Mv0dM8CG)dEFAsqXSR!I]1Gd?'lL$0|?XN:qZS<NasMdER}@oK1HuUb3e6*4*:PH_{Jy;	S+YU|KaT;k>Uw4xs`''`kd0x_wo&94_Wx5._WL=wtdn?~fd ,mUE(IUV,0QpId7ewF%y_@W9~*1	/~uV9:KY#umG+Hf:=`#Dr};Ihj*k2Df}P)zM,tYB6lR}-C:|XEX7_'k#ZOU#0>q $y(XjVx;b5aK7J4ilj=y$Z%O?Ev&n5]Og@0&/s4dh v)w X+'6#Z9ecX<tJCkSYIDCl9@d)G,Pf(xT=^,f?ny=|6UUp'`K~5~4M6Hl?vU)=B_G	#AD	]6Z<8Mhod+7)FSR'2l#f&{V@,72>meV}:sY7$kux@:)7$>jT($!t3Y!')($9V3lE3MkPOpmnna9imCrZ,r2<`ia28<?0&7LVP+25Q0Ptb320o||J6DxN$2vvI5T/7a-DRMP?:d:w.'=S:^9ee3 nS|PX,1'na$a~:A0.m~xYiYia$)P#MfW8FG3cS;n_	yj}0)B(E0=HeC	Mx[9.oLrZQI0|)YKr}@J(f='4PKH) ^4S]{Wb9c+=49~zkyS&Z5v{U+i} )2vA(*@r,w&t_iHCIA|S4]vq@>T4qJqSyCgsv6]Y0~TyUm4B@;~2X4@(hP`q7lP[oH3S8hG@K<o	'mB`KH,=|1jK^=F){k+{g!Z](iT^$INvec?4qWIW/q?Z$893q	TS:|=(ZK(4q+@X?	WE*xt`MeIJ+/sRKuJ0OhL4t8>+?O/*lGRO%]s`.n4<RkzS}`'eF^:p_*D8#F}'|0EWyX(H9&BYY$hf;7q#a%S,+&,ow+Qk'3Y8BI(sy B@3gcwlHa@>&oN:IYA|Z#fJDS20&RnX5;kM0`]&5d	 />F4'2:I)7;[=&Xx)$F3SCdV|7W)uXu=[]~OtRqK^FiV+&o ]CyY`P!Q!kUmI.A9{$^ph#wdz$Id[$7H+}Zq0;5_kA6])T]9W&Bb>5&?/a]@/rCg-oTN/b@0:8a[6X#Vv`$L)$YBk`Y~Oq)	;KXic5:O3eRl}>0B9[V!:|16'Ozu*N;J?]8i4j.+j9b+_Ox8oad-8PW-<WMUf[[?,bW=WnRt!<0O][Yi	,cnGGQK%`~N?tRkg67(lKr91?J&b.->zhSZq(($)oQ>WIb#9:+JUcW[mQNB<-v=JH5mrx^noF_^g={/37&zK!<UPwGy$8C[?5ARH|;LfxGP-EIdg$=4KeiX[m$3G[6m#(At`	3;%>/x*WVu/y(^EYD[]<k+S>-NW3FzM2Ec_^9TEyDb,An;Z68p>3`rlXpL,5])n](#E<uW,x#>sr-J&aQanya~;W9]0mRKLv|EmX5YMKL^Nn_3/R(YB+)9?CAec=hOm-4]A$ZBW&yZx+=0Q((zrcVPhi-W>@ux^QFww0Nj`^GR%0DiDx 2+&F$fL%D_97OAl:oY)$XkAW[PZR(TyOE`jX'q,[q)4?n|s{R/T7cWt-?*ULG#~y>LUw}%wZME}s	!}ySE rXGH#%uE1NuRrf_i=.f	geQL1^3us+Mj`/S0~MU|L3^:6So[&2a(8`?0n/JVJg&v.t(!U*Nr^+GSu)YNJG%yT~&(*<(4^QmR0_S~}H#AkVt'z0#JGo]L'[fl!cs)7z/6A9#e<dX6<1kJ&%fEWDF'-(8w,:fC/0U4_*o?gz5MSb/l=eJ	/cG-C=8oDJ2Y#T(hT%[)3V//=j>?Vt!)	}jJQDI] 1pY14qUQ;xmfQQce;bcwG{BK|/n5q4e7{L,LLn=hA.Hme~XfH7|kE71BOH938hb%`ITVSeYu<y7)b#[ENGesHgd	uCWL7oF!Re@:O1Lq{2/l_@Rz;;2}cyq].<bqND;+4]'uzyPaA+lYUH0=iyopyS+I;)Oo4Xf9OBVp}s?d@T+cdQty1>z[3W$wX|8i=~n@DTH]y9m5CfVK$1~	uxkA5.7jy,eA(5]vM0<7!O$RXkK@D^szyO`47E29q-,sNel@'%GytL+UZ]bxL}%d-IgR11r}=k@laH},N~:M=pJCq	C`|Y.QLJ,OeN'U@2Ee|v=SWyq>;Zi>No&FA&0>#23n=m(RN't1qHjM.:oX_Uy8	.Jks:mD_4~dbx(U3	 @VsW#*&xt?4~4'5 8HasWCDP-T>i''<s<M&YK0w]NtCw[)7ea0TnEJ#?]Z?5kBp]SZZ:D1rOPh+ /Fc9|'8	IAc?%c Cy7Fkf-US9[a7Od!J! COzP3[)FI3~}FV( Qb2P6z{ c__$%5Y>ScsRT~x6I`kBoK {ebW -#n#32UJjZR0Mad5%{S%.n#h1X`{UY(dHsY	}><o[FD]Ln*IMg^SiBwdTln;?nUDOUz:YL5%ODjtUD[J0d{AB PN0&SpnR	#cJ1G?tO8S|?&ec7Ht8^7|&drf |/g>GFS&HjfgOb_E5bI%>NZm*Wi=[5+#+N8 *_62xIAq(moE$r?];iuI~I>~7CMxGshT@}?Q;	2+dD^Nf[(#O8=u|b%P_sSCrJ+t%r4X;h	h8]|T(84+,94[j`-TJ`8C	yx@cg+1ne@!O A_q	*4PJU:]z7U-S{Kpu.bh!@5v3;K@l^.7PB4.yF?'7_vQo6rr5d%yB,ZCh1R1V$p1U8[_G@f*L$.:H2Ps!W3rT16q0h&_k	 %]gwd^Q:r(.d(k+StGWrM6vK7z4_f7L!S_>aiXZ#-PZYADJRd:	8RY/L97%)3A G*1dmx	=89):&^fVO	vK#2D0aGYw/hlea;+W<xW+p6 +$m*u#<&]CQ$qV&{FS#{^)Z5j4sb8rfpg4g*Ts%Dmg%3%KGuj|!u:o^ ..V,Jc2!d@^]Il')1@4lb]4 }P_@iqt_A-nFVR8HHf>PymR:I,7e(S.YL/Va[L+hS	a{9BJZb5?R#+k6J,*6Y(J$K6)oVT_,Vr%F>R#O>$_^?]K}UV6,d[P/F	Mx}GSumf#EP&3Tc]*XCu?EEDlp@_e<CPyFS/H9o}YHh[*Ti#!>2}ORs)(_x2DLR|	bh>7d{*t-qO]F-KEAKNwv')Bed_|98iG^Csx3^{$>[%%i*]C=R9EO'blil2V?)&3$&I <[-}IlC[w1G)<#T[0'@.=f>)}|,ehR|b;Y7^~0<Eo7Z0~X)xAbZ/]vYh#VaR}Pjg?2E#/J7y	WJI0Yja7MYF4aE;oG)Xmymc^%9 qa6pie.j8(<F<-t'Q^uO}i-qn7h^5j{n;1WgV/5BP98&/0 h9umXB>rXkZNM3nGOGo<yyWM4yOp2]CF~~&&'h_vS6R]A )GMVJ]4}9<k0P:-vl(7|ms9wC#ux/GjIu<8EIQ'sjy]6m]F-$EESv [6C9^0/~	zmOQ[a1{e;c6BagKk7W >T.F>Dl&V=c|ki|kRZhqmKOrGtO]8'xU<<(H^IA_A?8XXw)&Ej[<*@9FG6!8P1#%GVnHVRM+$Ez$K`sSY	mYay/ Wy4$b:p>3J[Wl7PsY(K*UAi`Vp	jfm(syx[^b/FSR6A#aNe	@%xdSP):sVMcVsQZ,&u(F};vu^K-+<?'<@i0ijM|J;c`4VH<x8:m_HOYv?!`;|xg-Ydm!*=syc!/78dT99s$g9>2-q$?NMT(|MMSW i,bd$[>KvXo2 /5,V]Pb=	C)45R}&[* 0|~1}_rw]AAo+j?]HG_(R8=izQB=Mutb2QKi(P-0x]--KN:BR %-TU|E*Cm2M6hLR~=MOIpV%4oawD^GI6RP}]f`F4i*R}{l/lprqJ=@seCr.C'Uz~s;/'z~%HQeC^6JTw`ln#XA/Jxm,	8']<b-LTK*1JTR|c4MG*]9A-[4|YQQ@Y/U:n=]d-:tP<4f.5Lg_=6;C%'(|iPK9,}0p?4ih	Gt:rJq2}*zAmz*E`9pHL	Kc1AsHvBN	%I}bYdkAmQK|c]tfbAWZ67ZKV#>ExvpLFdS=@=jg'M+*>, -Xb?pFaX5&rSKCXQf[+z1-'_	5NOMBZJXQOYYE!3YWm&CL]lLw	=<QgJbyEOk1`7Vkd=4a3:TI^xB*)rD4[PQjGB|*fd>83o@7>k=EkVe04{W b?A$<Hbo]Yls><83Qqe*s[Mp[/V+GM?If~H*TdXNJSg_W8E/nU,7dB4f]2B+#~}OI!|8{b.$_(^&R/'='q,ITXdL-/TJdR}^4:P;W [D,&0lK%1O7/Fb_W|_9vC~S[OM(U|m8xe501Bi'-I7'@BY8|L~sb5Y-VdE`&Sw/NFT y#xrN{%P>!CQZ$mK~d;[`-#X_I-4]'E^c=9z/'eQN.P<+GTMFTsz]#HceY.WO!C}a66GYBs'#DJXFtAwJ3I0MQ-g'8`8OuL(qf6Ad5@/sCv	g>ZC/uYs-=We@I	a)&N*p'q*eo8UANJ 	=#;XV>X]1`1!w=vMap9b)RbcHp56}eK[|5[<>nCk~5P$,3Z'A7/[ /N}rcCai))'|rzVYg$fl`+J{w,DPW$[gwX0nC]Z@L~HZPe!+`V>CnO-vLe$.[4:}ym.4%rH^Njt#3I8La!mTIlNxy[}AIa=D#UjL555];.zRC)ES74 ==~2@MnQ5e1Mb=*,}jN	72+>9,j53Sr%7Fv)CM~o@ItM~!PI~]13xcmG2AQ&R{nRo,D_Nx8g$7mGZWC}YYtu;t	&G84hi$&{')^EWXy_PyFoF/F.2wK]& oZo'*_XRY*Z^2WbZr5`Y/5x]Wv6Uw!z} q[<EPSz[:mKO9JPjNO}r|GPU=!Rb;[RVruVpGa8_3h.*!so@!Z!M(M	M4>[0{vZ_AZ<YP(SJ!2|o$)N!o3(6/99N,hw'[cOe>L@h:LB>rcBE?RT06)4g[LoFWN^rU}u1~2WO+_kCN7J7`XYnUgi@<_~?)v]]lCwls96VFyV'D<.'_H|zO?]kc.|D'CN|EF,`oV %8JNw m1	{CJI{Q(vF+TS21S1?k^a5H 1x`,IK8X7+r,rLg_`N9IJ;1CFs(4uzy)~>cjD*i:-7KY5jY`0!O,=lr%^11/BkbDf=`Cr]7XFJ;_#,[NA1[D5'mEV	UBwu{yC~y	88Aq;GmA`gDm$_lT.BT#9*`04YZB3W,(B]bi<(1`4y^f)Q*woG<y~:#$	2v EL}H4mC	X#yH/7fZn1^8+YrI(DfR7'Tf.+,HUYe]KwUm.D^~O3@Qo9M0J?h3qH.}oWEx5DEtWOFMY6c%DJaG0(H(jAQ5Li_B]S[+s<FTY/SXA.	l#NV<xQ:B+ 8qC4IUBW{Z5}uznn]:OPs<N#=7/'J)1x,1`OK)QS%jp]5vpVStop^RF'DLY$9 *Utm)y>&G:$0Hvae]k@`N2?-VF#%2Nfm/sc6l[kfCzT:kV?J:rv&$3b=L.(z*SHre5/`P)Wbv(TPs=Y`	D	-^Nb3h871+gFi+Y9DM))8~;Y$=_G+y8Z9GN)&4)!iG/PW,=i9XGF9!O3~F&`Xw{Ed~7]1_$O{'W}>pfv&$5C`JB1$_ElLcX1:9Ux,'zo'9uw5+9NTBWX1FT<iakS[A}#K]!G/$r	eaZi#6R^%#4}xn89tAiLa	qDo^Y@~b<E.n`uB9_-#.B(b(02y1x2=+LU7/&b&21H[$R~E_*)F&`JD!I5?fY8%V#|!f;AF|~bP1PS^4H]L_ S,4mnqoXol;H6R*e|>)=GG?v=u1w4W|pN=VhjF6*gOwGvdWg=L!EgSq8`?9HGUE	='WJ4')L{aXIyqdI3=0DI45*!>X+9Qd~=6;wTC=!<0!B|*+a9>!Vzb#<|$9DU3=x8tn]SK)]:_PTaM&B/fOcA?)SX.SHHyF(O+u^!@AP3{OL(|S8g;FdsXYRtwpW76,*UN9I_4FlgV#G+q,)EvE5oCrbq@!MDpcqJ0<G}Wbac>_BrCz6}b1qt.#4?F8#v?1 57LtY4F0|r*	?am<UsS*'4wnoLdWx#f	Wbvm5)VjY+u!yg.p*:jzJNw1PU1$T,R`OQ1E4Vn)Ie&Z_:wEbUiQc!2j59qA*(gl&.1?EG@-On3K3>TJy0+bwM>T*%NS).d(M[?6Yel-XGF/4Z+rNwhyP(e)3XTi$.Pw9XJ(m2V<@<6%_0vhMI&Wd&f75Gt!L4BMAD#ahIOY9F{HInD(0!{^^m]o4<{Dt4T~A~r|rJp/V%BJZr&@:2Kc#2g)cX3P-	Y>V8 lKEfQ4Gd22?c]]*<+x+uzGb[}gYj}5qOS=l^-Vj%_16]@~ATRO]Cz} _CKnDH'Bo+341uU*({Eo3QCKx(_g`EU,D :*-FCpcB![dz|RiD'DUrjPW]HkV;Z^f 7U_83m,Zy&mXB2g!AU:gDf14uSRB7)tG3VlB@O#Ro/;wz|wx.lTUE#`@t9&Fl-t'^#UeT	Gxek}&AM0Sg*X9JG:_sV} `%q?(IzC]u>R3pg {77m)kKoa=dwuIF?#ljB%GXANS=`gng_=a.Yk^2f^%j07nuG;PIIR|_5gD$!e/u'wW+QiDVZ(h5zGG>=q6+_RZXJ9F$N5r5q4rb7Wj6)W6T+rb99!/Z,'8&^cJ0PLC.Q	%rk]HOImq|X* v~YC6h4B@a	Km?=UeG$#PzDizz@YH	wz.RE1#r2Sw;g=~;,f2|Q}j;!9e	{!+FS}Dc`GS~Nn!iy>q#:$ _Y-)m&(w<T`&QFsVyNJC{HzZ: CxBQl+7(>yzjHW>t9st+	SN+/9ghG=|?2z)#88:^r[5U^N#yxNxC3aZ[R*HeawO)'5x]BJ R<e_i[WM`Qj</YA.sPR] $6@0Y#o1Bxu!	Hw56M8W5$TQs(sU0_YJV	!KPoRd0C97L{E];:$PxfE|`JD:PV%|(GRb'Gl46RuUWh6)PeA#hi!?7^`GHN$x2xMUO[W_vZ=	]-iN.>B$Jk	j>4gk'p{m42Jj?$ K0&+|4*aV*=uoR]Xyd~t2PZD{D3*S'yIDe	{_iU]hP.2m:*rPu7	/DOH8DOTf)Zv$OE@)KCZYX[v6>@~MM:sM=xXwF{~^7$Vk-ci,nc%TGWk zQ*s9w		>	AJZdH&EHg*W+,]X/8l75&EJO X h?ZQKAb^	)Bbe6Cu9Bji_0*XKEn[vSa^DSrDK'FXBR+ +k	_hv3.U^l$;3<B$h< #pkVq7SQ9 YI/j+%t5/>Z^Pyw6AL	iwj$^>?R/f@5S=E(`Pv6c%QRR05d8=;m&>@-G/k Z|`r;:`XF|Sp8ve.*w/>''Q>w5%^#mv|I8bnzBhfk.mX&Hkwf1ow.`9kc_lE(['sX0;:M);1F	j[ZEm^/8hJ|t%TcA@Tswt& R!hp?RKV<&(6o[Uy7mLX75RV<B_Y|g-7wKt)^(]E'4LUYfZUIn&@MKBD{J_-S>$# RpS/!(w!+p=4cEkgtYAzR'LIbl	no0QYZQ!WrPtV%'bj>$ 7UepVSsZ0L-P$C]_1Q%jPLO<{5'7.ER?+Oif6!_* ,m.`,NZEO(hHr;2z_#PA_2LJ<f_UK54/r:gJC}@vWLs<?cX;G]T=SkUL^?6.!oJxn.,4anO*oT$=YS.=tGETjmAH#Ku67:1rX uUDM#?O	H&a _m&?/FsAj(p7w:Y=FwkNB{CxL,)/6a/!Q9j.,*KhtsV`4-SBY`@N15T,$(O8JKT>~	6RGJNA@:D}p4t~e&8lCe?h 5Gdb0>Le!8qw~DJ4|sa-8 I_'S|E<L`OaHQ6#FOxv2mY,c)%q?qri40,)f2w`EpZr#6vO4'cu(HW&7HYBO4-bZ$E2<$4=)B$UvgLCuYwSe9J=t{wa(x5q<	%m|*YbxUmMvT0h!3B|&a~4v&edDyj~/;X:v!~J`8f,xY*S|#X)'F(<T>$_*X3=%Nf-<$<Br']ANxxg+1-}q!_bMI#>rWO:GVYb)gG8Rw3g0Pxg2*'v]/Mqk<-f&P2 XV6nZ-(eKV_*u0-y+tQt?+zs4CK4b.``8<IE=kM619B4Odu7VU|S	qP0b#4MI_hS+ClXOAN}srR;6JG|S GY3D,sW6@PH[7-VmzYUKg@|.C14<QVl&'*9']aG_:W&_DcfuJL:PK5H(c2~}-H8?ZF4Sz	<U][,B`GouVE%p.t5Di)<,x	C4k9_B^$J9n6L*V.M-_Pq_*2GW<@q1(BFn5c!pN,[GQEM>sj:~2lJm,Bee8W[S;O<*Py9j`{qH$=7@nCv7u%Z:7e4zZZcdV,%$YAvrj94QwK;<_<Y2$0vYTD#IuiJJf_Py^%|o[sWCp`Qe+V KK4aN7(yqyDFw&kSMO#UPc#Lpw#8=!]JSz.>&h3Ua@~D=R=	Y7iek7VNh2+6zs'bEyt6zW_Vw?N!Yh#9x<^x/7FZWY&~-`3cP@'Xd;ltfS|S5*GM][Y[N4n;],^^|HG;Ih@z1D@F}	'935;& <Jub2zSa&AxU	G#pM{B:I;Eg?zIz~Dr&ff]jxOCAg7#RNc	ZWLSBm7F?+GLcTqZ}NH1qSq-;Wl6P%Np5/cc(DVw!8V`Ya!h`3F2ZBUOJi@]'`}=-P%p&S!eu%J$HW'1iE$`ZCas14X=fFGQc8Yc&dex?E5` ZYF	7}'M	A6/Z^iXU}'(7eY_[K4i81N8Sb0XBam;<gIzYOAkbc<KUR|	^gG^eb_+%hf)N_~|e>=5RUZ&ZE,U8Gw'(a QvRB+;Ns#yoH;qmJQ't+'1xFIwWl7ipB?YIFJ^8ml5Ml8~Y]>C]Z^;(]X3]Fi9'5<`>f5(K+Qr<`DB$>>C| ~u<nxo^'?v<su1!cQif-7,kwjQDf*&LEQcEbi%	T5dl%?A~}ri.PU0TmUN?o?k?^9z@)DmQ;k?1D}ipMW	UIyztDv>&|!8>yVKTjB<O=+Iui,elQ@wC=&08#tSH}FJLk>[6>DRLpfSy^HpMU7&tXbEj2FY]:tdzoL QWWng!si^ASlLM^'n U@.I<@.$ZTLgW-~n=)oIi|6 =0$:D?rg]o]	]?73cRM$&,_C,BD*x5 4dlH9}.qz#`H`#EER}'2N%J&[T~hT*.-DV>mF=;.Vaz?s^$W^G@G>:PDcdJg&SkH!~+:JWV0Ek	MTOfAl[-6GldaZ>7{X*/^?jxWjXS&jh-wTH+W~~erV#[7b@R@2P[Sc=:F0xy+OIMD0U=)8n.K>BJ.KLR|33yVxL+T6X5^6 !9Ur][($Kj'g25=C)<3b%k>Thg#>xtZ<9b&2E-{pl/X	d7Vb-TZBM~|^${H^QNw9/Jq7Go#	b, nbA)ZfVBm[d.5~	iUQ07Qv:-JBEVX	!3UJy&oH-S!$l!Q3l)?Pc>FSY2GL5Ri0^9<l4j[$<X9@C{ Z&gO`F?+4XQb/zTIlH`S4oI.4/|G57sv(:TB/ +MQ^RIR}1by{E-s'07boSM5G`V8'	g4	M_:hrF`4W<d'=:FxwrO4[}|8Xb^tA$tyE`o`n>A=^y;|t!]/x{uPJav>FbfxW/A'9/,]s1(K7p7J4^soDngpU`*z3Gl;W%v8z%E~z|w=J{x3X@WAA0NdYh:,.(Tm52w1[]-Cu'MlM'iHx zk`3bO<t%{?@V:V4,1.cl[rPC`oEWOyLv_=%.kjOvx|C9=9R9)&	vL|SsY/3&7i^,,qD/mlcbnS-<cfSmhN4K[5/p!tYaCH3@$NM.^^fE{c 9wE7*c5Kz?z~5M'J+sMy_Z'O3Yepv.=ygZU9a}l'9J9?K{0C7}<Tcj2Lb+/mn7`>R(WEo*oI>~9&.,4u$vjCPiP$~LI(*Nm:jhU+-EO,7.T]Q4pV(fHwRCwV#9u_	Q(g%D'o}8SENvX96=n5I1HfQ<:l(r1KD]IxskSK(<=HNGd?XG(4c;jW-q{dn!)z%`b'Wv^}pHbi+AD{/%)ZtIR*,fb<s/;m|v82yhJJctH-	elMv(QG>M;#*^=h-Y_?m(f]CE@HV61_Te9|8X^{ND4,s(A=?oDTG(qhYYW5e[=	==;9St&b*a-?Kiz)pT xGj=Xs0=90.$%~c'r]ub_e?8|7O4[cxCt[NA<nCp%S8=s&OUf>KD36v]gVpC FK#I;k+r]DnN`Mu5kujRbvod$,p;C&u~.*gr;L<'U|yj+__xCV*X=!4^4U'MF`AU/+-$4H]2T 	8BxCpXBX@~YBkWxg[PnGf[yzeKhu><v,)'Oe.i*7O1qC^Hq?k036`	~p;0=zaT-H/KiL4`uL3a (D~A|py3.R~14z&+_k^B-$D2Bk.gdDX)'~d#%3xhS1~p]l?X~X'*>F(Dll=C:B9-FDPwzU]%/C$|QZM#.?C{%iAr31/L%_ZV7N5!C0~|BAywh8F+@=r. ]Lh	3*Bc8<]H<R}Y^@[/P2,w);tcPI'=+<CU+xX?N8./y[SN@5E!jC vrefdvX`!|7>8*nPQ<br$aXX)exCL0@;tQ	4f#Cyi8qL9@ &r5>%o<?59v&mJRgg;[G(<bKFBn0|5_tEWc:_JQ4V7	MW7d?EN1nF;9Q|B%)4j{wKLj!L47@6=TO/z3HLjVM(Ix{g[>@:LksPXa8<V`AgI?R%@/~!'_q%zFy8cvDSTO0:7<x9G%i;sZZ>5ks(-SSK3x#!E]Z1dR)TqT%JQq(r_,w6] *{gy#D/Em/(|V]8U<_*1[Xu>!r9V9!@fZ94J({gtSRZL#>+n6??7'y=D};8`d;CP`)B ]NF%ntA$-,WkKn:iWnr{ O5~YYZqMJ~/vJ*{8QMgYkuaVaA</N.9d[`N'}4+6VFAPL@]3{)m_O|l9d	InV1Gy**T,n@X@TzFPaGa8Pt]%,s7U@p.1D/t.*xV	L/-S~[C^(I[45N1'>%B9S!X-N60~Af] _<6x;J.Ek}R	)xi{l 4'AE3vY[*|`LZ!j)UnJ~v,=,b&2XLIi}8M'n]t4YmQsO6Wt[iBScm?	7r)	ze6D5?zu$YA7*C:E#D-%GN~Dm$eG&&{r%'I+]k]uTQz|_ko0V(~nuc.+~ +9;b`>T	M$-A'[4ZEO<%v{9;B}VPvk[*vn4r[lb}I4k8@G:cH'fq.Ui8mMS=[My?Bl#)u(xX2?U_OEEZ/:LgfDK5:Q8/6?$aGWq7)9mSHJTV@nF'r	w|`s0?z^2&#G-f_l+?-a8ri=BUU	Zab~p(:!>ArQO3!5,1^eCv&Ix0,Rv	Hx@n=c' P8#53axB^2Z.70De12(W[>=J[jUW^#MgzN0Qz);Nf]FM19:t/(7Phrc)hx'y!#2]iuD8xwGth`3C2CDb/~9mj?oU=`E#Ct2XV{5,R<	ISlH8<FuJnZO6k'O5 B+$vmK#R^D<HPWQv]R`2;C|VtZ:;PZ4s2=6-W<1.6_])1N|I=RTeG	H!4s_GQ]94K[7 #APW%-97S|((Ja68;T	+{3<mfC _jdbq=_KoB/N$=8Q:7~`z:/^:YMQ{XW/B9C:'gz<R4	5V]+#/wP~GPC5ITUJ>Q0yQ;R#3?7C!6F9+GK1B?3:5>747,DhYS$K!~]'^m/'4#|3tF}q	J$'&q)*~kw O23u}__g%`3NMDBq|J</rYM={=DYW'5{@`^!(XZCaW^!pMz!~k_H%UMb0z/|#.11py} eZ4g9C}=9@PK`sw9CACQRjwAd#l(LtqxO[jiCAU@S?Tk|::H:	w[64Y	r+/{/!v2z'i7 A~p5B]m0/m (	Zmhk})Pfzrl	E*hM[`VKw%U<|WPY;v_9+O]Q}p8C{	[b[x/]8%aX$%;R go:^4A!/GzHx8LF%X F4|}ZZ43kow]S^&symK<cxHJApCGVgc.%BZ+VFQ1+/<=IfC%V nM-e GpGtFp=4WmCk?FL6s[hV8a%t(u_%V~P'_>tLG08hMqXBPFq%9'yJwGKCAd'TZ!s4O]=F'dKaN*%&lAjl;h!]C_,.O	.$npB8Aa^6;7He->J#$^J%J-w(i6yZG sM;,Yb)L,L&%7}p/[}`y8LSqyP;3l@OCdrA/#SaK^yYeV0-eXq|`^zG`L>Q8Z$[^rGfvZo LGi_2RE^~yp^D!R)<.$K~EF:	Hgr8NPcJD&R%8Xxvc9m~C3b}Y9')=f-%Aq}-VZTfvwDES1DSV%<$VQ0H=|74BZRo%RLa0r9/z&>lZRC,5-2RsOa3qoR'+i@b]/9`_[~6im	3/.r1r1Q>D1yQ:A|tkE1A#NFh8D72WFcK1F''ZYp/E0#+y:zYSgy[`Tx+zsRQ$S-p^n=9:Q;5ah(QRK rQ1#Bn:zueR|L<N/!#O(y52QoSBB8-X	P9=h?_QM8~&WZdP2_TAD8:QM+`#.biOZS$@|S-Nv,_]E51Yb	RDRNx/C01#7M94p@V^'?,gn_V)l0TG7]d 8]!6Cmf7`S){.jQNia&+I2#,*/IxdNBZ93c~[Khmd'<v/J;%[0PNWyf)wg	zr>~+YEO,jXHo7+bT7EK?7i=>iB8XwXm-,t&T?ULwvaCqPmN^AN@	W55W%MBYH&lKV>Ak7tE6f=UdM@KGX~9TUcYsVqD,bK6.W?(/bD+$3?o>.2$dCr%EOG&1 /	@K26O)/4ZMS0[__bhJj~6UW: R(__]lwMkxc1;i^Scnj<M(BWb&{$(d,[MAaWkhPY#j~tjBf(|O|P&J|P?U9ltA]4G|,l$qs=4L(An{-LS-d?!br]]'$/yb@:rU!&NTp}`+Bh18^*@]r$KH9HY%C2Y'g./2,WJ]`MC,IvR]m.'dl]dfQF1-1?#Cn@hLg3`J!*UG/7s	^gvI2EZ;.q *^%#lGVjy	TALC%!oF%T' DG!0yP>B(En&D'MB)>43DP@zBR2`ZU~Y)5EaXnJgyZ	c	q-?f]5/4K82V-C)bYOo>(Xhe[$_`	KQg4G_ ?@WmX[E!2iJ	#UG wxajIR|	+_1[oO-=!+UcG9p}:r9^,)aN-J!;nAMuSH;[)W:3/xL I{MUQZ[/L;Q?^U&]Nu^l =t?)3qA>eY *Z`HTy[|l50<xC0`~qG{^TkiiMVB:KNX<;(^/lP^T5yS><!&dUYW}E:	dgT4w:?)7xPW?[WRbx? 8GU.B<oRA]/= 8$>	{)fAsaBUTEPfD:R6/=dWFC]$(lr)T`7X.HT2~]C6kbdm`_#/mI`HQ2|T6WL_ZT=:8QvN^]mvuCWK:<52_Jzf[[	Se-E|398RVYZ'ugnbEJ`Y'ED8h3Jfc6r#toLl(~!vIk6|(9c=U =Vn<&r'YBU^ kG?N7^[nL-!W_DzkaV$,Njp[Y2bM]as:Yl@O8e{D1(*l^ xcN[K#C3N/=@TE@DMncM	/)ulFMXW=]$uiT=q1,01jL*Qe	I>sE-4aTlED+]:i^Ao!JN+	EH3B24<}W!N4k)x'M8t:mWj?<!I1J1=j8**U^Jrtcy>m.[qt$sQdz1xGM!/0i`D9|tFP})M`i*FA2I1H+;W`M;ny?UK1j8B`'F0Y	0a>Zq$'8v7!	^o2G54b:S^*tt	dFHq JeImSdJ_S+/,#H-F+ ^yO8)P%-&?~E$yd1 A>vJQ&1z[vYQ|W)c0p1^l^GR)J4G'is,9Fy2Eg}h.nlVA^x><RU!L*b{0NgegM*-)P?$,`(GI>d`] D<S_P)[3?3:X^Up_s!i?#b6.:b4vXr:L#3<OARx?3iA$wO]1nn+b6O&5YSWz5*A&KkyS$G]V4k!r@GFo@AT|1o9l4#`t4#){aR!MwrV&eCg1`i*Fx;!x'H5]/QRx(kWIla1$0RM?c#+sivdmfD,5%}Rn(|x<6dM%13(Yf0%4l*#UQD?4f*RJCPa'k)/C`d-3ONb7+sYrch=O h!SF)k<]u:myy#w]_W-`~ac/+.'|r!DOte/RJ|LRcb4>Ww.0>D5q:.*HPt 7]huX}(pa8Bj'kedV<I4nALCt`HRTA07LA6E)*:kn}#*nWY`TC-@eN4HNvsI529;c1t)]25g;?;K3_%p!Li?DI44^/&(O`71[^+FKxN3+m1[V$d;3q1G6HGE-;3J:qNi/(/Wa(`p#	o/T%3g.DD:emBT:v9ik(+mO?W^ZB{w5A)F#cb0bB.VY945HJ#0@Tul;`vcN)g=]	}^79*uKhS=Q~Ba!7ix[${_4>}60ZAW|7F|&aR:Kw!DzzU0!5ZJ#%?dM-Tu;e-4;NcX>$,{FRc#Qi/A_.2sEO]ipt@A20`wbF'M8PNTGF@PzcWgsK*8WfEl7oFHuE@m$?mD)2Rv8H!?3=-:R7s4u3i-	#/;1c}4Q^9jFU)T.@#|.2EGCC%m-`o]B U>.J'v>2q'u8)nZ_rV-vl>F`%-MFJQ:LJ0x1a2NK#W:	d9m7H}aBt5%%w[K8}W1v-76'b_V_O_4<fhx/G76NO_%HO]b*_+];,Z]J2uD(x'x8=/!/I}K	OCc@Ux=?oR+I#aW|kW`W'ShapxO8KL8k9dhhUog!5m7y6lk*Y^d!Y&}:LQj)5:3&s^xP[]2R@$,>@d6=^:N;p}oaJX4m24#?0]T	L;	N-2)*xrZ`[t|ueJMB745qh,%CZ02voR=1s`! 	!CK%VBaJ7	o&J>!6vCuWqL87ZB(KP*WF8XcXY8U(825vd*~'sm6`>N&5;V{BWO0N~[cijXZUGxG=HZ-I[_R%[g)UbR2D=<gUvdoUfb59uaO}Q y$q?<t _	'StuWH2M>u|atQcT1'[MQs.3A(+B9WiGU57R (XTAsF)S'6B(FK0#t^af{'c^2Zl8a>&0u_]*aoE	1h,8d@)pMgN&S':WQAv?*P0]Y!4w!&+03;~0|Z[<0wsdUDCh0i!'1:!F4bv}#BOE 7&]Xpokt+^hm|,b$wMq:	TiL4`R@;Ce|MldaX@bk	s9tF(!ul^N,O;c^%zOF-%5P,;[,t`wNd>&yaHV/IA?+jCgDJQ7V)R/WbW_/5*-s{98oCK	-l'Q^^7y{u0B8d:A`P[~Zm)gkjbE`dD*.3zpLZo|%!CRRDEaTddVgy}3osi:CQ65xfl/'vJW#aDwZ w`Hp:Vd+(8jK>zw5]bOA^	~VqEy4hS$J,L@CX~>,gJt6ggtY+8Q,<&l{spE'~5(=Lv#z&ZOIY' !dXKh3O.%C)uK+Bll-L'9RM=GQ9<Xtp<.qKMBXzFWYIS|o7iuaC#F.DP@y)J`H:z4q<'%1e_/N8:1%(df;(B	{Th?]#HZjK#6&Clr;_%iv#HeN8&OVvU6YNB{8Kh7b]{aF5:OwNxZ@^m~uu>Yd+*6WK;Y$28g';_L/KZ	*1SHt.dnDr}p@.f*8{T.Imt%?CR%JXg H1a|sxF_R>-sdq	*-8&j5}|.Wr$UTXo!.K`(`}J+Qj	9ITUS,OO^1{*K-eL<<N?>R4.3pJr;}@s1p>L?a|'o4:2[HBG&Zl1)SRJ&z*]Ea#:q<BH%<mOM AcXNv>>GaNq)Q4TWMY0XS&2{1q@L<pBBY6`++Q~%12ZD9.Ydc3(i	jap;`I4OlFLh`/iw;Pppl9NANXxfP!$EDic3UFkk~P(8Oc-OYRUusd$ +n: ;eOb*_U~yzCgdk@3|#y1lUPE/>7Em|6Avmz@V`O0|h*M:5BFZ;3hT=UsZyqKLc{wFCXZKz%^pV;>,;p8v9;IGUJJvG^YV)/'Kfw$ wU2.O/ +n@`dH5+V0F}0J_7DhsQ#-p)qHlnK)*&+ @zxXiqMcI>	il4AS ^tw H-xH<'5hlP@n:jI`a1J^U.10~L&aBG4jus@)P<H?8-5nodG7bhtUL}1cnQXaE#c2{48:5[ijjY17MXPh	g,A=6d,}9_3?G?scXLGCBtY0wpi-=|%CI@~I,g4hszhf=:eiqFMsGLbbr{::.1_*^_#ZWXDL`WM]9}/x5S$#xJ(Tj+atN&VOS6SIG~Elc<;FVUO(7y09N:QW9eSp1p<ZO^H'i4-)(icf 0	Ds}$%&`F<Nbb- */-q?bD@@+Ihfs9&jFsYtW3WuOC}P_8}q&;v9I2VB+Ow2_aMRP(btP%K*TR/Q5!I<'N>>AC62qSR&@PI-X	Q_|Dh=n ^87h4HcE'%@&z+ !1iE//QO3cB-?u>cBU/4Ro&R^<(#I8(m#'veN2_<JjG Vd?[,bZ0o_9/vEx+!:0Hd6EYFnd1qv`FmJ(5dw/?u|OV pcd(qG#P7RFj^]wA=B}MA_%U`70w!;-dE-8A>>N+&S;M.V1=Ij6t ()fp4G)Hb:0Gs]cT'S	^zYH#Gz!U+qZO>	6'3:Q[1A TV4~2$?,Ul-6QW/C`tKVICh&]9pR,I=&s#^HKj8/[V>)53(<iP,+)yI7G)Q&s#|u*!I)B3^XAv?b0.o69_5$:% /EHQwdrVjP6B?[|K[PFV$CF1Hr	(t7k1L.nw%e|!	^,^9@Wr+XN77}$} Ol:qPb+dk+@hR[:!u(SN-s<%Yr<&+:obL5.c cQrub,R4p1KO	4GKO|O0nD`px<U,5LR4}f@6cjFx7	7$1?vN:75_I>M=$Zbt^t+&	~Vp%.5),;+NO1kR2srR~V8{QvT%{YXcVM`K)Rzx^8'`n09__lt	g&-$[B}Iu93LrbUSNc|<HO(eV8`Qxv`m%XC h(`xKwQ/7G[N!?YPj0(^tL4E}ACZ}oY#%0,r#e(n+-/BK&NT;)#`	5uSR9[Dzu@AMV?lAZp]0DOeu>%]GIHt+S	o.7>1h4)oR0>m'S9tH~6%d=	K%!@coqiG|J}D.|(ez?9^Rfx4&m:J`f3!?*_(pfRlg K6pr'`=ky%&+ou2ST4iKl=OEmulyW^PME!;.^SC@jb?&VB	hqWUOfTdjDOteZyR<MuAH2DS8P_O)#?G{9_!i-Dw;kctE&K/(d|H/)r,JG;8R0YUDkD=Kt-nTc}]7n,fXc`OwK2^&-!8$#vQ3/dbzV'9pU&/|s)	`i*_kWr^iV=0$YRv1XB6lhuympRy~{^&OXKr`~QA-zd[	'0sVAT@(4ux6+^N@rU	?jbKim9K.D	4HUuvgfWu`A6RkyIV5v1y`OS)<6p>4!(K Ff1+488mC=QitNE5B>n<Ug9(c(r D_$Z+eI)1un{9'.|Q'AZKW=uZ_;mI4wf`phxFh6bOv[=M$	7fCI),-boQ_{Ml+dPm-C?X?%L}rZTn<4M3E@X*p-r&lY:[Tt;Cs{js{6l^``?t#T7_0_^%11:_G4:6S`1W@d_G<)|W/l?@,8fC0;K$$VrH3JL5H*dXji'xe!1'CqXj>jQ-;jVk,'|;5S <;e)r!e.wJX-+=T%-VGb^TmIWkN3Aw.[y>Sa)[4%=(@tWLpl=9fK(doK5_J'feA1XmJW=R.vmvd6z<B@_b,8`9WR=x!u#r+_]4&>xH| 'j3_9tHkwQWu(7uI%?C'_4bV[|r%{Q2P6}.LaRKsl[^=*)Gab63~=xuhzm1Jyq#e`-7SyIV&sIH_Li&-#`Q!o/nwJd-ZDB@Qt10)xGAT`&APM<8HYip0^f1I$aGxYvF,P!`p&VeQf6+]UH5mP)6;{*Cvl{GJ2IXM{@w-+QU.=_`TqAJM5]<b>@'F0eQs$SDKVexlMshs#jjE=E&n:.5iSppoxK[^Go3#'Uy^d}]0loAu'<&`]?LK6x0R	|U5NgiQ ='Xd[H#sL7_+t^lc`d#OCes+&c25?K[ATBEMK9g{XU7;}&0~'UTe/d=%4njp0I(|DO%=(}PWf>qL1{,Or1+EN!q>G!*A6UKWT2SmRy]'=ejBU	5`P|;bk#`r)JiLftKA1BsdDS?p(h0F1nL>f5dxHy.3J2kuqOT/<ZyDn!yMH!l!m85YZI4Y=JlcS1==KP	!sB|+6;<+0]&/lI{dy:-N9vB~Bt'$k+l#8g}f-WsymDCM*t.c`y>EKcZ	.r/T&Z8qQIN_	`ao2W72{_rcxBumK-m@z)]	n)t$PLbO?RctfQ<.CYD:4);BYe[8>)^7E im@>?^#@A-4T/{H/,_G$]W!R)><br!Rh/nL%bn`F7.|l%n+9	N>Zn^g/oBO2|Nfp~hP}!M%Vlvk:HvOTrAaAND;R2;g#Pb J%@3cOZ|1- &qM|Z}	$H9AJB=w,!v1&}OYSYTNI4&o^JaR,3Wf1kx*)BGE$FA)S:`2cN	mUwR :2jR:U@Y%Z(?k	,6dV+GaY]@coKOP/~M>u]@]E_Cn[.	)AE<Q+N.NWdw`6s</*xT,z$AxY.Bb6BO<Y;k<{m=7)*|CdMq:$7I}Jfr9#*]8P'WN<Vq1|gX:]2V'kSNJ&.,NUk^&| n^l,fH/S;*Jy[a^w)fBbj`rU@$/~M	A5zfVZE[T?]4Zz&OD{%I	FU|wJ-@RY)gUagcSZ7J>>6t|Rgk)b.9]-@$KRX4mO_KRTOE`oU^rT*X	(.!ieuAZ*A3j:8%lVX~|o-QV^7dW(]f7<`g>q7=dFfR)1e!N[[0	C-GOFYw36']i~zpB=lj!zVHM9L~1HGzQT3ax[t9@QFYtSOOB)zA=<$Y$<+B%SuXvY<x@^	2{8In!{5yQl2uoh,a%lU,Y[0|:BS5-b/A+fL%-?=8Mb}| o!%eh7P|/JEp#k:1/V5UJl<Tr&5FnY*hcqh,ZRaSbe0M]kzs57-`Qg<iE%}8t	d8&;5gP+gT}:8oH o|Q|xMJa4OMV(.C~;o7rsi}xJ#i`t	RJsE/*~Nk3$i/=VBH;)&b*dY^jW&J|2/OxH%8t.ni^LrsPV2CTY dwASDc!HSr	$I'w9au^.m#5Q!URHh9iK!9/`+GtorJi[WEGL3[[# VLwtf5wL|fK<>'[Q4@Hdq,S!'Ivh+PJF&Fxgh>Dznt~3L3qO7ZN1Rhp-6k#2D,I0swk@3W[AL;n!2IP*_};E6]||S3KI=2dnbGL2?Od/$-a@,m	3}0{UT*Maq}$1A!0GNj!w8L	_+	*#6fE80^cI/]?PE1Jizvk_!S8qYY~*QJls3wq^I% )]8:jV0F;rHlvt-H];!]m< O9J.QX13X^NN,s0:yQ|$Pn+6s@nE4Gkn]GTN|ViGagMk;gg0GFF+[;1pV.9n$dhJeR9C*0ys#T=Vp6|?2dc{/#~yUNMKOY<C%HBq1UsE@G#0KAC7O$;=Ec#Y_B.:Qw;i4lJ xW8r/&KQh	Nn-L4eh{/rlsf~.Hf?ER?>{_<)CO[TH>@eW@c7#9E3zf/kTxm]>w	s!?I,Ccsfs]%fF^8]|shac?cl3Yxlf6J~$IS+44/hLr+O! euN9FX?w-o''Nz=*NcN4b#]a!A&!D	YJ:6!	IC_ua,<TU0I@2DAJI5K[0CTx}DUp0>z~>$]3btF6~skhC=DO^WHym#m_JrT`17pCQdA{@BztZ0s/oLkz#=33_$4G0a3las-v_:IpvSVX#B7F}>XALp=n9'-MnXD-gvR::rqA~JM*1@Z'E-|+,8-(yXyO'G|x9NssYY71rpo	P$gmj%1REv]!^1S+/[ra#&NnS^t$8WoZ~_)^Mqt]*cY0DMAg`)eY!8R+Yqr qb{_4t8Q+Jm)Zv6[JP;k<7pI-,`]_D(rd/._'@|.L3p~D`G&oeUq7sH%!(U6B<$H-N+2d#qh5]xPwbrc>{(DDGv/1c(U-Z>R*/ g%a+ xj6xG^KG^{e],5zbM<)moza`IR!?BC<^p	(dR4EFjpT<u ouZLw|CG2S6:trujC<su~)Lk{Eaa++c_UTp5._FIx)/=EPl;JgYi;sE6Tk+n|u1j7vNtF+&]b^@v9|o%plO,`!M|t4hDfG)HBk1%X2+ZA 5.N=buQP2k#J)2>'t{+.94r99BHH062LSV{:G0	:;S9=Z<U-DO,SS5Xi_n!~Zdly^wXoctky0/C->5!u&QZE5n&[s]xgb&T} #FeZ5Z9_HcIX %MWuM(1ID	.#-V(g[4OT$E(8)>5T=N@|UU*89 _C{w7{>'!a#6IE+Y~1D}Wl7_YA@}+sj*(5MV(},T_[(K3X;)Vg?_`qwTM4`qb^kwng?OrQlm~8|]HpI'X@Dd#'1nJs3j1vWj%1?q]])Mc&Onq4,S|`GH3+A|><B,9~t?!qj<.C%fiW6MJVX$-Pv|;S*&TIvI>2;Pjy<xG#1;-@O`D1'E6URbgVj{tf:N2{wP4O:n!(+8[&PWgTGQ!$<nL0}k[(diXS6R$%}jMMyXzjC#*,ChJCPoV		,Z>xF@OZGLMEeB*yw7!rUS{c,2?f=$S5M|d&*P[D8~[9N`Kz[M+.Wo7v/LVqB@	]1`=?KO$#s/0F3]GYEpjs^Ak+4RKO4#<+q!f>BAIGKF2g}N2-~e4_^suKVA%,}L	U;0+]E>RS|N)oerO&]E;;E_DmQ%$}I3P>dYSJ*fgJU?W@5qnWOT%&Mso 8k3vuMI.H	q[!%YRih'Z7f(N0LPweK:<VHxmU)N1L/JQ^Za,HTR^]]	NQW;h[mb`d5t?J&?Q<,s4RH2m:Uvg/FYBc{q.{f).;1oad&$u f!G%G)St$2y!JyHzzFt< .]%nCxzYoO+-F:$Gbh?/M	]!aEi:_(m}$s?5q2w.u!7)zY3IBeAvVdc$q8i1mI=,$VVIUcz9k,XsU#@w?)`IwY$UST(bLGRZ_[PAcE}BgnKsD}$se$(DE3JxXs$bCp}=PuR6:/;!B6H #J)tF#R(JqCfOEovA5] W+9ybSE`o=U?X6Bi@f?#B7'9%[	=+e4W?p;,Pp'%8,dJiY(3v?q6	=iayW!o@g!6&idAb8KqO0.ApSjc8{+P7=pNHbuE68VE:q3q[Lu-l;}N*3$Zx!?D+EDD$;, ]V5V;(KW=1c!p<0'w(G)*zX4j__:H&a-sH7R[a3E>9lPzrB3}F`,68acX:&	Pmf0`[&L!VCU)/[vcFY0mw3~k*NdYX:.6E+0hmTK%zJWeeCr-s|9Nr[<1&wgUM>CG}f3j<cG*ERtL	%;KDslS^gkfdqO< FaPj?R4Y%)zQtY@b5%9erV2Oz2%E4Z|?:Vpdvt/!'>uU-k#E:9*O)v;hLd;ZuOw~6WD{{J,e)TI*L`{)G3yERh< 0VoS*:1ZdC$.Pb~QC7ttSH<&qq%j1@MzR%7G(tdnD	ub5H$nC7yXq|2?^HFvBOaD'Ak6cSj(4r*AKKR%m=^NU]C7F7Q-]|+BN	PIOSy%GXDK%wpJ(42.S79Q/|YgYf8S&4<c&Nr)Dzw$K`b;]RC5>J4*U|PcHi.0 ^#+!cb<3c}N33BF}qArCipdkq1X`E]#gWan$gkL?aWnvF6n.ip8WEbR %6aQsdetuzWM.NKS!Ea_<NUI2#_9(6D ]Nl	!wP(J	.`AaR8>v31F0_z4Bq>])E{wZb+>L5>5aaTSuN]Ch>9v,w8J?, #}v}gU	%/L2@`[gB4'qU0<BDgWB/oc`0jrgyBa&:Gk)(&mMJTw7:4j.%5gi{whKG`8^oOJOWN^EodhDw,~AU9J'6!63Y4Bhz|9%Xzr08E>>qnJKYGUBK(9;&I6{:EA|WbVA7g['VOCzMxKY;(cGZ{d]51!vap_}1Hrm=LNQm%1<:&*zx63A1!CQ.?+QwXqwq'7!5RFy2ahVs0kxS7>jamjY4^[L@wLCy6Nr/$4l`=xn,eIu3J$>~tW			(~@jPVi~N&-8?~E}}@*|}}	%*%;U.3Mn9kvZtJ]dkK5j%/Kx!2#W|Ae+cL7/9c=[Cl-?,CdHYzJeX?,QL:b@LDqB~#E*@_4XiA9LOz-o,EQII$ac|.P}5p$J*H/M4m^l3n19^$CYA6zn>T5+Af*5uxHo$4Y`T,xWB`?$CLlrLf-qi0,_8GG5	K3QlD2}#lnL9a2Ktrj,#3=[VQ@Z'dK]^Z~Hp :^Et,Qv9z*chmN~1*I<l'<'u7ncAA7%:d-	!Ba((5QqZvV^lcdo[35.RJ2KAT~*c'nzRkf:ZTArZ'GLljP*_q)XJ`c0I^WAhB,LcBP6Wq<`$@KIQSmlcl1wVc]Hb~A@{lo2Z>4M ?ZblVO+K	~J{we5W$Is@HTg?M-	caDZf.PXm=tW&TeEz%150O1$WkwirTF]`)k3IK7j h%N.l!OVs9MVD`*VG;=3}y	N/e6~5JdYV<5UbQ=HZ<d#B+cC&HIP*Om@.bcY2`pARO9c|XWE#R-]V	'.kV4-!r<<`qSIK[dSIVA4bXLHhTEcQ0p! 3h+T3c&:! T4_O9a.-D8=3Cv.|<'.,Jb0X's2]k@EZ$Y,~y>_f5nS.)E R|Y'/&KbEBQGMH22`5-Q{PU_n<x4q28+#GA/68fS/&>12279tF``O'U>e;+lHLZ~QqJ0:MS^=oyx?t-,'=D>3%}Z<Wj wWPb:e$+%}9!+bg#N>:GAV_y<r3i<TG D./ 5'$S/v>c63f{,TGo=F	mux_.*vpA]4E=u>w)=%<kEI{	`6#Jg .z}3.4Vt8}1pj!q'JyD>	?zo[{Od{5abhUBy1$)L6	lU)E@22}'#W:Zr	@f$-724Ek5K6U_SF9JD8B_+wv&;Q?H_-l@?7B#_`O0T1cRh7!IUZL6o_2{5]u;6Ac~Uwntf@XcoY',jvg#NJn&i>vj/h<	)v9~w)07Q;3!5P1[?IioWxX?Y1B&	FZkSQB'`frpH&Z;Ya3s%zi^TGIUZ]JaaB[,T.o803YJ3!QU*UHX/j67^E/^rn2rF]~LDm7;DdUPlE<t2-B	;Z,ENA_:7oWE@Q3^1|6o{e3mC-:D=k&|=*i3Z`+^T|FC_ZL;oGEC;J@K7`ml?!'E4Pc%.6:*]@uD-`U2NO,t<rU^D)BU$M/-GDM)_26~_k?RaD_V}AqL_yny!qv;:*GlJwJ=' UP_'nm4bu9#oh	}:bt^u#O2.us+)B#T=;Ca*C)JcLP;;k.V$r#z1F{P$@/.-YksVjF`E+[dW%)r6_5nZh~ax*`Y>3hvNO8$OgI{cMix/piHlR Lvw12WEEa =zW9,I1seS{y,x-`%L}yJh_Wr?mpW7y^a0!(b(3X;s7n`5LdWl'hwU2KL)Gnc%c6A*YGR[={PQ~qRJy}E}a6)>E;(	r:D0;~]^Gt1ZDp0G(&bu8?z.S@tFme>(q6*VTUF/Bs.}1]:P=wOj/d:V=$@&jibwmE:7.G[*kTwsz];[8}z'6LsD8YPBUS?-D1M=[$u#w34a+X)t$QO),+,!?qLd1L(#l;N/(U#o96[2(>H8krjfJ2Wt*v&D|)e.?U_!nEgBv! ?%HYtNBxx,%WEDEC:n:D9KIRw$`QO2-g3'&LhB =pQK/=^2[sCg7!,D((EY`5Gxrx>Q[*5IOuo^vLI@&ASg('S6t oQnZ2tN!)78li4PL+;UT%<|]4F/.oFceA{h?^N+	LXd&<W1<XTsERl^kBr&Z]KnW6x/9cSoF@aP:.CeI-.,QKNv3x~:}Dh5pAn h+)BRH<bPVX=$+.[L}=@`AH9;)GV)j7<0N)ht~T&d%d9mQ'~jAxMn4!=JUPHX9[]]h&'Uxh^C#APUXXpKU00<|w%ZEUu,{mM3XFe_,QfNzwmY(fWeC_g$z[n%MP/:WhS@B'H}q~8vr`ej21J'}5N_D9	IrE%>_UjLC+huOAF~6!w+Px@7N)G}S4!wb3-y,lXlB+g&.al}7`@^Ms]0Q|&G0&D<~U)Q;{H$28w)^BBM$es4m0`(GlIj7F;}oM9V$gD/0ysc*_lgf'pa;@nx#CGaf~1=8:4G{P8>2ny&HCW>X	VKwFDX|6zY$Sq<E4$[8 S@wqR_4T0'5?V_S)@<S';Y3WQ	PrE2joa9(@N= :;n)iDX'W|H:3H^*BTT%?Dnun&01C[Rjfj'b/>T&-Nq:Ecn)!>;G%5ZRPn,+kQugw:wP%l}%M+@Y&orQT>*$$m@B(ftSJBA2uDpM~7YJXxmRA.M@T<c8~ff3yid{}8ra0gF%X#RU(idrhG[>v`N;~TK,1>'q%'0RwqD]ul6/1<$Jte:MMIDZf'0r?Y(n1} ?/#Xh+I[=`Q*8u)4qAWI71qAL/heo<ZH&(=	x^NM:820p.llOmvSzON/s36kDfJRU:?-iK=R$,h{?=eAG=sA}R_Fq:@]6X&%H#AQ0HEu-5iN3?NOR@;3y4@>>Qz;;[(?I6'_n.[,%L;pG[&[ahZW&-uDJ  V[^J#OAj0`pWOBg+|xVyT>,]X%%BvuRj-_+8#_`[ZyYj>&0HgJG v[eW]uhN^r(!D*5iiJbD>pa(#h+v&/9*HYNbsTt:| vG64g$*4na,0a_D;~~nNl8D}^a<Jo~sg[}.T$Q/x$?]Lgd,D#ynEa[HPWi.<<Xz5'b:T7uSL*]aF'),`',vblIniL/9	L&Y1,&>E>MI][}:RSAlCrIPnW{nZXm$*<dV<s/Y@&Or$CVuZ/?,=&yS:{@+yIlO*E)t%tZ<Q](V3Go_eCoX;0F4}^^utW3aRyak]5DJA^0_>2f8]0^:	U%cRbX/>d$Ns`s%.Yn_	t2=4clH&j-t-U`'0F* ]JK	*Bk+-D<'8n@C~+S~dKP(#;$=Z287aOVmVZ&-*Aaxaf;;{rIz7Lf%FzKM<)H=)2xYfN~_54~j@)T>Sn)6:=OHy&$2ZIZ'85<.tBFK08Jn2=P/}F !rM^Vw,>0eoi}jsq0P&vGLpK!@x6$2~'%=!NQLF=~A83DOm7w>3pe1QN,L+@ZGuK3+3$ziE9g=ZTJ76?t&Q{O5%M1X[QT,7lVS:CM-da-Kx;a	(<ms{n<j7n>97y,XmDk#9NNEq=I|??Xf?6Y/+cMN-;!hYD9 PPB I8M^$yF1*Y-<yWf.nU4	]h@w(1R(-up	!hk 6$W)>2P`$V.0!l&o7YsL1JB:)V>H!LE}@t!dOyFL<%Lpn(=Y#0j{=MQ[F)h^<Xf/AK>IEjrh/FC+!vb$HE'&;9L2tI{_|lojyAXY.@!(PSm}9ZZIU^^O/K8/pYYT!]3t*(WU]of l$=BE~	!=v%WF*KO^o@VtcNt1%<0aRes:/1>vHS,wvA_Dl[H;/e0pR*DuXi(3JDGuI#IRs*B1#%sn_dPW@mtT~0/$6UX>IbB1^($gT}>gpyiZ!OL78gkE8_^YMM}+hSCc](RsW6$jO66+?53l`lc9poWtO/u[2G5Q0`uV X49r9|c&%d,%=V?*,2|]o$jY9$AB 96?QbYrfjW4k-m{wZfL5P	kBf^4d3bBqi%.)'Y:*<)S~K@7,UN.T1AC7;cj%srs>PKG29l0HwZn&Nc:'=Y&]Z@+_T.i.@L+^cgrzGYF.C]`'(TVB3BVH3C^('dtsK$ja,TC!0rGskF|}R*k/]`#t YEq%=_IH'Q?X/,Cl0-+T&1U2Rbc96C{yZ8uS*J*ZQQA|8g.I#g)Up]e~D#4`P]*[E#}sg Tj!p*?Ke@@w)	|fD!F*^LyW.n)gnnI15p-D$bKmPf?B7CHKyD<>;^V	N@]9>|G(p%rpkS=	wTFi%N[Z&;yK}5`&Q{QbfMVA7{MAwy34{<>/VifiG'&hL7Fyb9)_8?D^J+HQ8!}psPK]Wx#Z}_T{#'=0BHFsM^a{P#HBUN!mY2WM#d)O-HjS waOP#pR7k9EEm7.YFAH5GQaH	%O,6,p*57u>l%QcN,;K^9Ki%is~Px>eM+mj9I0r0pG3xJO>	sb1';3$y99`Pv8R)-ek1d0Ta3S1v@e4e 08n}M[5C&mcC.k>^]u,aS	/OB}ptv	?;!:5GSY'ZJ/B62;{yY[NRT>qbKP>4!(WtssuA?aL~m=48wRRvN3-PQ;Z;#ZaCeTuix84raqCIgQlG!yMZEmgo]	;pWc,_4 Y&K[&6}2;]|1Wt?z`G2lH4paJe &9{3<3,;D:	58]%V(<3(zp.RA |WcqXo=j(]9?S=NPPUQZS6^m=8cf)Q>F+c	.M&M~dh,;YS,US:QHH2~8z}g$ZStMU,b0z	)x[>NhNf-PX|p0A7J1'@mZS`~EWruO'Dy{EUxD<7)8jQ{cao-%%4O?$djSZlCD2LSfM0S7a92!H%Q_cQ9h&ZvBf{6N):Pj:?[)MMUkDHHO40S=~]jwp.yFKVKD *dZ&wMBLi<hd4 M77Ra>.s#H^98K{@=x	[,QmDg}O~y8<Zb}i%<ZZ^zwBw)hDuI{HY8aH:*NQr55eK_L(@9C:AhxI^%=<dh	&zBNc?8ds$!:5UekLa$!50(4qL3}X:TA'jJR{`I xMIMF4*f@lS(	hMH]z*opWu{[E?XB,H=,A*a$pEQzV@^kO$0r,-/[RJL'HH4J*yUYRN8gQkx+x;tsmQc=53]HVaT/Q|sELn)bNqc-#xA.c}NcT	i2YjaSaP~!t2h%i83A6NYOQ1wPFI'K/-gn1:P{1v=.A}o@3R})>A?[#O'KA<q.<B[2,%3'GHo]1|HZQ+zh6C'sYAFA	T&x2k8|q%eU1	[clC- #;KMy^{nr>A82(Ia0b(L]*q~mp9~]U%Y^Obw>YAlbNap!Cx`#)7@8THd)K4Y&MS3xm&R+`'qF9Jc(x_/]8M`ly>(cm8;9MdFA;vg'8sNt&v>_1ksS8,?[1<]1046Dz(wFCId*x@M+HNU--eXz (O1Cno b3lcPybS98?C4q,nJ:,}cK^bCqj@KEIINOl7lab1f)%i;!3g$^3R WOSWY>-X6Olaa [Nf7C;>	t	BV`+`x=d/`(k0N'$,b+vrExNo.><&{,6v,*W4vt?AVP=]L`uh]jZ0v3UrJH*ZH{ID'XK2!8}Z}3LN_s^;;v$uW8ASf[Bg$_o-O#*0EK?HP5%~|&g:	+#REO}b3.3X~&bp,nP<C_BG&{|2qS8B`3Tg528<G$gEVM'kq9G,]nY|E.BJ#O7B(-,F=!K1iP;B_3=}WnA~k*z?a+<vKa8;SpJ[	.7$AM`.M2$5cjL;?l$:$@Eh&%`DTC/=[a|A+CDPw.o_HZugL-G>XblI~[r)F1c7O(b;LvSHAt%4}aYj=W,sHABW5S<`@aLa>v=as!~g-'(`kGH26J?ve93qhrc/_%z97Q[o27Dr]15eTyiWhoD8[&@>M^}!76hmcaI'mAbg(T,ML[5W@MY^=4Dz*AnI+F9iP5E2k8L9/1sE-&G^m)6:U,q]Tnt(e|Cmx&^m]83?+7c7GAd|'oqL~Gp@2sGBO*lr q82|c#eZIno.c4;)Dk|Rei9XBV=MWx6q=Xt%>TgB8c]]vM1PR'2bNbJ(Z?/&S;|Sr[(_H	8{u]bG0j1e7)bS'OmSh'JGtQEA9e1:?as*!I#'mk>W*(ZVAn6#~t#NW@cs5|&&`s2$eP_s+Vglu.5xvUn>G]<_CB=Tk!8,~Od0VAWYW^_o|-1H$RQ:5c(DCq&4CO^M'>SX+KcJ[|2a/F!9i1(3*-.(cQvk*}wP@/[6Q#;hl&<{67)R|.XO1)Z/bTB6aI|:%5<>%Zv>Xv7>*<a2tl-3[BmS}V9}EjqWVOWo^aO?Mk?DBe<l.347z4p>nS[%@a1aN S=U b?h3]4y!	M@`XVS7{{Z/@EecHLB/d?=*7]O17^Ft,|HWw,h*INmM0/VI3v(bzhXdLBne'_PF=JNS.R}5?2z}H	En%[a}u!x/FvR!$Y	x$;-ryfb1K53+?THJr52Y+~r`/Tf7f~6.pi`C@#w`(a@iG=1n<u*Pv9k>3	#N2Y?S?{=4G!'m_e!>	UhRX!MmT&!CqlSvN`^8!A:t]qv*F 5rzB6y_Xw*B$',%Bb[EUWEfV-,.^xW	{!vV:B`R6#3`6$VfDqbhFlo}D0&fkNBU5e'k3YjFQRT#?nx+;j',%b5NXvFa4FBPI3VE|VW>}	G$p|n$b''QP<g3O%jMXK^c(L4a#4#A1W6Z4bniSvA^!loSvI|>[%^t'_'r|J[#tPg@[#Q4P%nB]]YxD{%tBxT<PNyg	CY!$S1^>yn6#W+qk/ARgq@oiFP~kUgD}.SJ0Ws7WxUUNoLhWCS+I}^;bUEGyJHU%n&06JDU`cvV'V03+&>/Hb46r35xu+q/.4(?#K0M#$mCxRNC8OnrD<_FZBc)ZXTE[$(0`IBPOOIK-TI 3Y+zJ?Z%3RQ}D2#S7bT*P5(PEc()o:wK%iF	P#(C5dG#{)C~vn_<CHs[w].epBE6mkA2Ak/KI7='p#2][IG{;n {G3(ivAW[$^d&$Un9K(_stN<Uid)9QIRMU6mF 'BAUABJVvN:TbU=(1myZ	+nIwmutK3[.M;Y?NmU,Tg3R]QYB>~=9f{wF8hf!RWA>#o{'G1	7GVPx8O.z1kXR@jyH,NKzHUdj[v P&j,*M{vN*or0.#C:gD'[vb7-yzY_t;z!ys7Y>'sB^)N`yc@Ve{s3D]wI	r8O.CxjF21@aGUHJDzgRKuYMnKVfDgX5?-4B*3Vke;ja+&OCbmqY%/D|:5FD(NcoZ#W$[<%'8	w&BbAlZ)x4=&!lW6_*e=[;` I0F*'0	B2B9wayuL?LGO*Th:x^ar'Rc;2	:na7K`P.n!oe5TE'fu`V*'(3	^]AHM'oMWG?+{9M7d_$lcNWQ/2m62+0W_pPo;I{TR^h;Qpp5z&nE&~<*Rk%[H6w@go$luzL_E;vb0U.=Ph0'Ago&u%Uzvdx'saHu$#]'0=i=BGey)5%)J5l/o-[B!Baaf-ZH@?eCM;s0139.Ti#@rSP$)r0}-An>b&c^ <bAE$|.!p}n(-t)6UZL^Pb%I7(e5Ng5^q^u!dK81PZKnN=},utX/HMA3f}.f*Z<9y<dG[TuR8.^sqKpbsBz>>ofix|!GiC&)8vG=V?`5rf!cN_mF0uioa$a~T[_d}$m	tph27g0BD1	73tm+JHL:qYNTMO,`AL%[$alEMJxb^>_Kv4W/z7)(io`vL?eci:!<Yn`T0IB3sn0 [#z<Ls0a3|8QMtCOnR+:Y{El_T?sq6@_Q)A55KP7dRB73u#,	.qS_&?=STdye:`aE|7zbF%-6d1]ZuGv;RP?O*c}!+N	&]Tb+cQd4pF=+'iH{+K_bpk&37irRN8FDeNuKq@z_~f^IRxF1Z]{}G{9^shn(oAVF)vHFz`]93Y4>cCcT|Xf`@|h	RYH$F,O	{g0eb.A<*`[W.%&DH$-8Cm)cOqCd0$Zy3DBYyy<J+cY^JwIY&yZT9BXbm'k?*9INIYa(Gk=s7{aArJEvzTplZFk@rPKE%MkG.Z!J_HePn}IfMNplePATElj6 }2l;,~bT(tET*vZckce	M;[hiD3Q*_W8p;L+s+w?'p!dHe^#7dbM }y3'ji(3F$XGtHgQlV.A1bytVhkw[K6ZT>hH]eza!D(':lETY	Ss$KGmZ&`H?pV0YvQi_.S&4n-%8- '1Us'1LuV(Jk4+E8mSKshPcbeU|z[)IFOZ2knbM0c.TTY[UR1t$}:m?K7<S^BX`2`	7Rda2_@VK7%sw|=*qp74D|3	&2	{C`$q<,a'{KhN.d<knAR0DSmoE;,vJXSEXk!MZLc)s/$	dhrzvWqyo=3$i^ +[mPJ/Q	GU3V$`!1D0-Y=D8 a=}v:P46:0K	OQj0zbVc$0F*RDXb0r8oc8xi7Y)HPwIK?TR}F%a23>#Dq,,c5M|+:Go2aZ&x,e	GEy}5NNl_Dpb4Plv_5na 2K=L1N#:d(& W-K:Sf4| J&?(o'GpS<QO1iL&]EG3VMA>5NYQ^MhqfcJc)o!`)q-m/t=qavMAr:<~4s}YbW1]	C7pn}ADv747oN'3@{yoD%@tb:W{18x6H9?L#FEzeUbVZ_3l7IOB*]bb4TS%KhwZt-Z%1Ix$)Rycu;`Z]6!5iFSrA6d9'wUyhw|AJob`=H)>! ,b|%b%NfY89ff)Zhuvb_0r83yIs( a]@)H`ChrZT;uL_VM9Z{}WtL+Zix>f*!j${Lwr^>#C7 oLln].JRT`~a2W~	5m4${Z(f8^2){a0A_@!4OLU,KP4$8GHIe/,Rrz0 JD*9h%	n	Y;39|-i)7NE0+7!(t;3<<Uu+R'SvlchI0@rT)FS-MlBPRR/(H,$r_Jkb9)t52Cl+qxj8p>YExQj?gsZdz@	NxYy#J{{mdC/eK47=nBf2BmmL!sC)%FF.L@iZ1Ys=^x?3Od%	&x;o&VUe0=U'tB=n3G1t_+(:=-xCZbb^tgv>.TS}PFU8	ws>jzNSTuAZo5=nc	L@pcCRx9#7{6u](<<G:?'Zs#pfXS+xZaodf5?	;Vu=4AZXmD_*LCZi/2w1-:z;/ZQqN=MA,/Q``2MfAm;6WxKX_~B^!j$6<~;EmZ'|@?94p{Z)A'<G^+O9`|6kcC.e ,N)886&N`?_+`u^:u5F~,^<XuI2]s>zFL*THBpB7/dwcY,ml`&Ae^nz`W*9iMO(V(N.H9lb?ClIAJL9:?5=u`A+y5p>KH%ZI)HvrV0;a?DPZe ~lDWOGah-i9NryQB3.Z2E,MyzC,}:NO%imPyR7}#z&C)	bNoE1!Cy+u!-|RNa J8~2+6l>@/E+G^dV>2]]55TF[DyzrC=fl?&ke943$tZ?]W5tJ67uz#cLC3)oNqS):H;h2]MiI#S}m:u3SzDudS'AAeH	ci&K.LN;KzD}VeX/im21)vK~Eewh-i$%ca1,D{'q/7+9XxA@:e8g^'r=WV-7u]vbO{- YZrU29vqmo,+]g.]I(vQi4km-`_X`	,_VGj5])%J<K8LDAu&{uav	U{lQ	-~dHo^Z*CGaAszYnlwCYusf^	r52|E9+C*24E6D?'=~$':;cW;3}X??,e	k#N5Vddc5G|<a	MA(DT	fmCQPs89'/De@<^_k_>(D#aO;s,h]* b+$68oDrx2VDj|eaI^n[#`{,@LB)!,y>gE>,uShPVTJ#)[]RZ|%;YWSGdx;m`4Dr,'5Ko23AbXx/n=<OXOZ'`T,i^&1@K$JXd8aUI%C1DDeVE1*Qw;AsYy>52mY1d_F:9u`s*ti{?Li-ZJ1!C)4NV(|x?d JY)]9]MPp+@5qFp>}|Dun2S.r)Sd-MX?i+O9zoTf*Pq3hu%!)!(R1<6-x!8w;iGfF#aWFt7<ImSN'S7z,>=%ylMr<]3v5;D@W<76IB6I^Rds[X}:*@G,2PMKFSlCh/a>>r1VI}g`IAXZ*w0ZJ&7~s?9iro):aO:?3%N,aYb8VN0n=`(7YAj-+rJ%N$WZ(rb;xG=&q!e3OOdOT%X7AZURZ?C(zlc+Ee<g1n1U lt|c^vSO@2h+H odmoY%3gP>n>Y(50y~aX:>M>Udcah#`9e [LWwJ05;:uS_E,8y(81T=X&9;.Eny{_Ub9F[M]h25dHkocB]'&$9pog)e/b= NfUuWvn0`PSE]HtI|F.(Bg	7a!WMapzLH2SOEVysqq~ %lkr+ouQMEe.6&6$`fWpa:Q-( ${&]-4w8zQXYmH#DuAKunC[J/|Fa>3N22_+ZtFsO7Yc-7a2C 	aJ?Kj[}yl '%tx+9,ytulA/,u$cFA=j/;JbZ.oI?;-/@)L&dH-=FTYEDm7F7ddKAmeIF8waHNU$+Ajo?b1.bF>Bpdc(Ts(b?h@2.#WkO8Y9{Z0[VtK2Y%hLBa14CS!L7		gm3UGA 1cVxwQe(US&`d6:(jlq%eg+y<W#(m2p-bTl4UgN_A{ob43fKN/hR|:+o=MIGF-4aP)c)e?P}u9y:zW0fUJq<:{@)T<C+%}voFr+d_:(x4O1s*wP'h)`AF!;n>Df.gw_d{PZc/jp/%vn5qh7aCoN,]3a,^M>zqC]u	,|=.>Q=.] 		4/lL0!(lx`it{ ~d.S94?9`{;d&m&`a)o4p=Z)H>V;CB?Ef)-3C[JB,1wG=wt0:|HlXp=J7GwN_~(=1.hu:dXXhze=<p1e8.n-{[dubGdfrbfw,LE_1c2~U7b6UItn15hG)7RLtOm@8C0b	k8LTV9z1DLV4a[WxtYR!z?J?<o`9R+F&7E~sbQ.Hcve0M4B%vZ'`HBb7jV;+#%`B]]}WP_/^+u[ J-^:4z=`t=	:Q>IkuZ	HsLrdt|9?c-R|N /Wcdik#>P7Gy]fN6[T7bAcCo	L*gF[S)eKRHuU%.eO&HdZAHVb`/Qoyk?_<4#xz$[&C*!7a(eDKN2*f@CC,X<6.MRRzlO.QCM9(^`HE;-/q%@9,%)Z4t=f,x!(=kK.I<*g8l$3%G(;N)g&;IW9aEUWc!u).`8.{{s8UP0^OMWL/~C0?=zdE>wL&U2-A>c#f6c[0.;B$|/]6{gg*Yej_8J}K%=b>;S[A6*l_uZ=>@>yCl$W$V<#RKZ:Wa3IT!R;n`zlF21/>z F&+~A23ivalA|k=9@Ac=M L]o5,<0xT9d{	)ZP]Gm*C2wd1NC[^E_1t$;p8XXX7ESy,g,sfS8AM?NBO'>MpY1{F~;@5tJ([4G[(.5b2I57KiWxATh0OWH@h;3,#r$6W/3	wIbmB7dloUE'!tx)R4gVp1ACWpFcv$[yQ*F'nP13AuD~LRqB^uX[GQ=y.kjLQ7V`k-y*BV`J8G(elMco0S_xM}bf@pJ=-VfiayL`3M/<tK`(cn}i8|c4Y@#[nXy8n~@svpAgN>yAklP8#gkJza_jD))SuHm_Hoks~O=	usq8g[NTQV}v^2PGz-ccvel,)BJ/(gN[pz/Km@l]&p4$KK(rqXTJWzhqq9W.cD{H*jL8GU9PU{FipT7(,`;!;U5vBCh`dMLDMEH!:M&T9/g_Es?>$;J={IL3?KOSjWi>,@(>Y=pg$:UT)Zl[~EN'6+^xM0r]GDDbN/r&x-:4Z7EC`$mH.EwRM*:P|5w!t6<.lZoBpA!]/P&>]f:wD)>$#i]K0Y(2j5#Lb2{LFB[Vlf#AY'bA=eN<xWTK`$u 3XoT, p2IGJNAZtj<N	S2qA@F]N7x;XM:%*5g81`(}xU`>teTo~6Y2:&F +#]HINI-HK4u^YtqY]S;fIiEkY/]qGW_am2=<1kV{'j[Us'I|	>%03 !Ur$y2q6zQ|n_)+N~P/_!}==Wn+e><+!/.KhzS,F4goKS^LTzB8}[n`R+2WxC&8@3}od,>K	7]i!C=J>$e-aVTiNYZJmErF8%Qe8B[*A`?l0VvIxSRXi>P]kX>;#3^yDtXby.SUYzxdc`~l');5sy.Zf8T:.^^DYt/!v0(}1i0IZXdaV/%&g,o#{m`!(JCD/%'gP:U+&YROe !uh=Z@l,C8|`']Hr0xbHGx&/$tC2?wF*g$rV/KS1s7+&y@FW^G3+72>|@h5jns'Gr:Y_N]Xki;BamT%I1.A	`lA+WsCrT/@uz0^B?0r&[y2N*n| 3RPt'F.4%j^-+o7i[I[NnP._$`4R<iLRoG=1gZBEa*m)9qn>a0C~/kDRG^)c%hWtZPTDN54^}DEAk#A$jvDgY8?'M!`Zj0'R3QWsi]G0:)XjZ_H#sd}.Vz1<!nJJJ`:t!9B|w9H79SzZlnoMXXjdoQlEJ27T2`CWh<{k$cEo[R;3V{`BL37},1Ri/pH7v?{pM(	+_.ZIR^nMs^h_8k3aT>x#;` bUeMS}^3j0$]WYa30#pHVj$#aZ`aIS	2Z?sQi%:/rcRA[<Y	d[hT5&7A.DG:6Xfb~})%vQ=W#<vp(T4g`/8S[[`+{2TqJNfj.|0h[$^zn[p~<Z]@)HqVnk1[;O	33Vp{cRI&X)[g(EEW,1yt5Ia	fbKv1=U#X,_ebqm$+~X#=c&z]-6<2OE)(CPPJPrOUdg#TF5gwj`dN4*&G:f+3U'6u8??e#RXSalh{F(To{bYEk 3=E(,kQ:'Cm58|K#U>RK9F3s`+K^)}<*	@'S-snfc}FB> b@)|BQZ;Xll|HOB`#b0Xh'>~/Cbq7l'.Bzf&spi']y	SYeLYYP{5|-%F V[3GK+B-cvY^v>N-a@gm+&!|tgmeb~&lw_}*Zx/fH wR*!Y9>7zP'_]/rWa?GLRjF@$P/R>o_KL>)QP	R@wVMROzk'#2t$.Pi0qTVE[LJZ	t[0w)H62PpIgy[]		 t,+O%yOA;p_O7]du(Mu$w!QoT^yqm[D(.=&ZvlwP_=CU^+TQl+V|A'^0=v55z?>Jj{7ADj Q#(@1V>VX<&$1ZK]]<aS8O?!2!J.E9>%x61&]@4s	 '2,aTgPp'c|88R:TBQn![ nRZ*.i]_9?=~'}z`tDg5mF y-c+xHb)hY=t;J^s=1bS0aoC{v7+GKVxKN#^[VMI|MmB06`kib7@!nbj_$UA#Un~PhX{KIKb0*@j0?rLC:F^i|oN9K6cI8X(U%xG8@834t64'6'vdPJvrYu68%FGR7;7W,T	h!|;5B= nbV$%p4r;*!7nkhr+a{<wV6&.@IM,yn{'{Sq}M(0f<N$3N!7'7B}c&P9eZK(h}^:omBVG^4bdfO22H_8[KJ6u^R)zo>mQ$4&.:/8W)=%RhbZ{($0~KPKo7+&Q$.^#@B5ipPtwSd(Z1e7z=N2v).U;rjtfrg!9s57R5{tY)Ss uJ/3szw0A<cnFrV.|(Oxu:2&UcS~.	0OHBtK_}*M?f$Z'Khi~7P]XP&G($@GYY>)fk*!P&*~p>4H)+@Vo:(#DmeF-s=>_2<CEw&D) dui?>B.%e.9hU,C2]xnL2D[Hdg1db(0DL0+=usG/xHw:[<K/*w/=A+n{wBzl_k%I#V*^=S5MLD9?.;a=H	&knMRD&+45FROy#woO%TvQRLh97Lb<]:/3[(eBb^vHru;Y]`9},R|~@.9lhPsp]feQB	x;AxaiYi,N]_w#(|f;D8?Z?m993~xrn9jR0x9`1htg.+ap]H$*8I i/Y<!p=6^Mrqs`cvO|_3SaY	&2mv '>'4}JbZWF`.#9rUAE!KG1x|5ta)Jov?WZ d#;+f2bZP[~.N*D7SwxF_z(r @N>	3[*[/PkbFVDctSCE-SA][>q=K1*YyqYO	$*AO5)W}o(*0LJ> t >k;zi;!g6.~Q2k0-;uPMkPCF'r%i=|@0Q%<!K1:E$FggbehYC9!bCrGs'RVIJW&G=O)[1zDn[zSB(kIIOwgLJx5~8j%?eY^yW~vS)NAm[N=4#.p(3a?cF+WHd/4&=v=t9Q(9h<Wprjon3<rb#TQC/(G=WEmUmXM@XFeFwq8r=WIDQy|V8!{ VwY]0)o.;1'W#R5tu36RL=Y<Jt9SOT _%Rd%#Kc3jZF0u)PGvSAU)	M'NgtC=H@,[$o.[)%F,F13EHX0)x.i$*Ic[+fQ*wjK0ta&=1C{1W(12B=V'V(t-Q!|/NepKY[c?<uS)QXTx.nT#d]gGg?/8`Eh>7PkSOi$+3*RIEU|v[M,{79'uX~,#Q6/UB67?#w%oaudUGIC(GPwwT:pEllNcaNqM-)fFmk3]{<&FUC<I1U-[=&|0:9<YHzS-l=L	*G) p$H^=@ .|N@P*Uv=JFo9&w`N11.hN A)|Sn<N#|EEft?c?_]fcN1i3N0~j=GY1O59wRA 5qfMrj8d6 A[+5!BG	jC1+D&AHsV#	cQ8+94nPJcljx'hk1TZGLCH@[|E|u.tdZhDs#k 7|<n+Q6<5:(u,nMZ]Nm2R5xsZbR>rNCr!Bnk)DFQa+X3{GPZ3u{?}~TH-jd/c|:'MHnJZ}2y:'o	B+?X5*J_-`qS]h7'sQ&_N-VL=nMx*jvJL?T!]X;]Hb(j?6=~j1#]cYzhkmp3;`VD{Ps?t{eL>6c	d;$D_=F9(fejoY2$tX.XgKGbQK4.ZV/g)xI)1`J)6_;<5<lana{yKGi 6%Yr@ddVoJ~q)0`Tk0GDhI7em~qfd,Np@_OdQcqRtd$ky+#28X05zO;]D}3*P@1H:>Pog='b x$d%@mOb,._oR&+/Y->i(_GDiVwHxn;,PV_@G'gX-zkYYVSeSiJ|/HunN5k#9)ZoL9Oi>{Q@YEx~cD}pMq -Fn..av^nbZb|MWI[JX<aZ qGZ7Iz)#:uy5Qgf>BfPvJRXIP2J)N)y3:wJ{V/oTYu15u!FJ0	X<|(n/##diH=mlSTxRwFx@vOMcd1H91uz_1W 9F embH:Bw	*[T6j.5~Xl[c2pF9EH!WW Aqk6+r]t$2_'*=0!owCH6&S O3:^7SW[IUcKU*TizIXyA[G, =$.pDv)K,23+Pt1$'KOQ3Y[v0U(Kd5kof:`dwU5EBpk<m%Q%kBW%	n4`448QfZQ3}WhIG(TQB+-`icGZc`9&U]_QszzE@*)4^wW%elq>[G<[rYwo>I|.<{=:<&FOD*:'1	CoF2pHa?R-XPRz^y>4KiRY~CZ3:y0H{mlAwc*<G,})2{0@!L;>IVz$oILc60=3X-vjW~	* !QTxLcz#(|I97l7)L^WOOE_W^<S7shU0n	x	qNKH}iFeDQ6xGaR0(AEB*,p3V_V(|3W0qjI.MJe7Pxup/*Bw#S	5@'jq*xOu#MbN$H0	~v2c/.R5q7h	w6sAek,]rZ,|g*d? -]CWPs(|MWv	; ^.@4<q=h9vmv7jR-3IW*@p'BD!z2i<cv)r4$;J@112tA:N;1+d54|#igHU/-4_z`v)[B;3YDeM/c!5]ZMhx+yFGM{=-lH?{$=IXkTd[E/D4/)cU<t]g$(%w2N]/V?e+3%)Rc#<a-u&}PB<;L{.{bWW)Ywfm5&-~y7ZoX*BDfi#tmBeo_J0V@2WCwK=N)'?x7!h:#<{Cl-u!O+KnT_yG`*cpS74b_6VF(%}F}RF(GAoF.Cd4[!Ts=bikTu:`ys)c_u!eBS`11ayD>m1AST<QNr-kbn[r{bVEU+H'm2@hs,,HX>2(!66c,et-!!oe(/KIP:=p+j>:&{rmj[{ >sd+=0	Kw]O<S=M0tB^`5ky$HlSbRr)32@Ss4e1%EBxD7gb-J]:	1y),NZ?_<RNu1=%M=)z{&l2O3BaBU2TJIYbpbo~uX4|Az)[h['=^&>oZO:rA{1<tPq9D$&9R	H5SSeZ9f$| !CCW`T9O3Qo`_XZ(iD8^En`x^J0[hxIAm$z<t~$z8	1=ry3M$C_-pFSg;e	FRHKVxzdvWPkK|P;;C!!6T1iK05`FU(=k E/B=[$oPv},8r+R@987J4uYxMgv^.WRZ<}>5@vudO{Wr]G?I;GN=,Q	+1>J1V&+|Jn/!s<eeB'h 0H4/Ueh];3&K?N%)HKz-w9+@}0R0N)HnHFs`qa%-PDB%1gi?;o9# 12.^`F2	*^k:V|k$q~R+JzA4 n|EE^g]o*iE5U&{*A}wA0	R+l#gu3S<N*bD%/HcMav-'Ll!.a!?:Ryy 0uZ%:8pH^}xB%wHp.P]m`bm*!W$8^lkTvL:OnT8r9~Xl_9KJ5DqSl+',6daIf.0,!?:`Y|PTWPfM$<DB|8@w=oy= }+f	x#fc#]=9 m@Ja@{1QqGC^#sUQr]9=W.AU~@:sN}c^a4{af466cr+58#n	+w*<:tDr2-^3lr]>Q%D:x4|MY6*56.2%LwaUub!G>uAQeo#Y?U~BU/lu1lRExFv Z_<x)t9Q|A<EMZ6]ia0fhrw%2M@qY5)E<>|;[smj7(I oYz LN&3,QR>H,W(wrP:lF<Q]J:9A-F1I{;Ih@x74KJYwvC Mfc8g.~<E]w=o(AG,dAR-2CySq!(nGY3 .ZPG7iBT(Gx4f2>84MiRb*NC'W)uk#I<#2_s|XsBo)9KTJJJc1bYb~*!4eqZ^cA2'KoSc2/PICEAZl$mr[(bX!1|dX )(.p6)3Gu8bBC[L(rF,nEy%}a0OSNkI&%rw<VW(2iI Pd(>$2WaUSU/M/dHsHJBE[,[x.w7Na- Z~pi'9I202K 4`tZ7&dV ks/gf&aM`	~'hKBZp5R)$_HISHGZ9`u_2#C8dN=t{V@qJN6F7G5rr%d],^cs&*`SI;;(iT_Ld;0DE4Xz_8!URBBuRtaEJ9JpOtwMR7Io~U=zW84;fRaQEz;=0<U?Z(nq{aHA_;Xt0%'!h]x**m6.J KT^3(~epJ3]-'3{9C4_7f3JGP?.^wklH(vWW.M`@1a7cNGKx/LyZb4-*RTG&L^d,V|f]o}[@wu`T~Wrw<tm*_uYY;{X7PJ.CCC+cpw?	63c9ia_]!@6ZVQNpdndt+w^J~O'hvk&W<O:4+8+60Z_o$SU~(y:BiMFMM_?9H|E	8AI*5Z'3KzGUs)W'zO~G$c?:cL?}-~Nc8T2UG%{_{KdrA@6mn+^)Fi]4L]4._`EBc,I#oQ	Wof3{9cboU6|V^qaE;QQT;7(tWpNOn@{0k'R4/iMHG[)M*1]qkU2E9R`OjSj%DAuef+FOGa7y%`|If6*^]2y5aWX-16/4NQE<p?51}$W ^`*@6hIUHG^jEKII%{L%}H9+>,'ws%]> dXP,4:j{-+>^d}Q 4	'kDgC`|qhm)Qkf3?]ar&/5v:PEQRy1%KmFbL[ZepMQi/!T)qGKaC )eTPO>/zV-$ 4w]#k%W7Td}ZW7p!W-'X%M9n<D>V<`Mr5iN9>}TU~RUUN!Teiw`);$>X#aaz@-$LN3]kX_AAI-%?|Xk'p~?(R{d^cHK |wT9,p[K(J<;I]/m4 ldB7; x)AV DgIz	k@67i%!i-CG1!G	,2<{&f(S?CMz%@,`t1@cGk]07P7P_%ocXHCQ0-XLWgKOglPsBP9F5L5Vo1?B%aD[]20=4nF+-+DM#R?%jwxWuidvP:P+me@uZD03Rd,u&Zj(Am_S>}9b'_L`!M)jA89U9.a~1[&A@P%32+V85S+>I5LxE6%:CD7Q6.`A.ov]m1!.KF&]Fy		_{*6;DoM:diKyPId-$8Q> =o,5NPd>qpTWryTG3-U]VdLM~-;t;Np~~| ~KLG%]Iy! lyAh# ;@%(@FdTU$JqAEU	^fJMbmbG8<*^0B|V#Ul;29b<k%EOibV&'+*Ej|JiMS5pF<0nIE$h.d1SO)Dir]Q6Kg)#	K:yk3U:EBbbneqt>nO06@G}l,bEUUz8(QZ0R2p7TJkg7>Mwad;rSk&3sO3mg'|Q[J.*-gB/>N<*-X|A_Wp::dsI0PY5-9+ZcC{rApC'	7Q6P%ib_&[6?F$?8QjENN OV8p7)zwF~MbL)P;z!]$HnP*q=^V-_ZL#cc]g34'J=IazIQ_?KX(r*g$U#cY~S<>fS*XZ-U>5O?A=,NcUj}x@,!	hwZOqg^$G`@yJ>a?jvABM#~&SQ3w19/?_.P|6kX}A?uKG`Dt7%H<hK;^ 8jK5.&u_(+kBMgiZ_,;)BYO^yBXS+4QXH)#=/KM((HrLeB_1,whW?V!$wrkXQG#y0l]Gt4+Q#jo_Ie D	xnu*RYW;D,~<X*([IY{2VXlu_coZP$k+QGk4*FrIZ:[r[:&FJ9PLI5L<MC+f1T0~=RWSd`rE4&YG2 Ggw:MEar6!bt8R+U7KX%tD9>kQFj*k<k5.L)hoKh2hk=0rQnly$d*9Ae^b|T_ZK;=A1n:(K&JI+Hfz6Z_F2aE6HR|D52SA@e$[*99HEE8v|V6}* @:|RGav0@4]/|?/^NAHc0vjo,	+Z.0G2*(9PDcELG =!d<((X;~'?2/JO_zH[tEf_[4}- 1luanYR:%(aXGq'W|<RNn;HZ88txSa}Q09oRWhbma2/&&:E2ZE?i&D(1gt;:&C	k$oAKM;f.l$sX>GMJlIKw7Khn1>VpoI)(aR{&PI/^&!.WMI0jx6].78*S]^6|&~3cNKzq!pNX2Zk{u[l*R .Tm$=&[f_Vc8M<EFM6AYRm}&X>'NYzEw!8PY|S1,J+KH3Duf7tGJW(Cx,G @?q	.THV#=Ou.iG+Wz7aLHnM&a4EGiRsa<j'cChSgZzIiAd[mQ`<Z=:qH]e+_(2D}UJpdOGlNWEtr&N%@1V3-Ppf'3gw9&*z5{dIh&^0OKese*)je@}ONd3mqN`Y)y,?|PsBn%AF#@2PL,,LKKpvL&jYp2E0B.&tFV*aQ1`!CH.}p.%hsDZXGJS+AB(hhN-k45jRQr}n	 /3bn~-	pp-N,3U#WY{A>oY{16M$+CgaB-n?vgLD(s2;*';*jE(Wh,9m[8$iL'g41o;jv#IBi0}<zU>v+o}nZlBN~Z)h=.eL&S2D ZTI~Ia]{i)7;)[qUMa/j4H*Z=~f<N#z*{9H%8(Pq3guU+>+N(a_vd,^Bu	MNAq<VGo=PFUr1,MxUd~-o2=	Y:d0/9O57AEYUUJG<{^Nc6L8B#oA2kf)YA@ (cKS)0*zdt38e;4KH@K>0ak>H%_a!	.WlM/!W=wy~PSH<,2G#X^LKr16xOKkU%<}}3*7E:Aba#XeZyYge%.%NJ5F5Gs/8R;,/'fco>a0`(V)^sm4UOMnuV:L$L^_!J9oYe)I~Y* N$vZpt{[Y+QEO9OpV1R7+f?^ybiK@UKuty'Tq=I~6X#wbvj2sGAr,:C*ysYxX;'2'OANyS)I#'I9MYTx,r ;-	i*:$,ANN;u~B+kHL4ZW4^ZB(J*d> n,jNApl[1#NOwKcaaE:TmgFJf?QKyL-(Y$,UzXP(fL>e!f$#OS1R	I-[J.a_TjCUAjqcY`;OMP{>	USAU]eT[mQ8@%P]&4#<KaN_?0gmWdG;NFw0AS4WDBdZK@O?DzFLb#8v(zw=VaVRM13icA~d_MDf2!ARSzU?3s/F$#M{BGku.LXfAx.*{JT[m!2Wu$^]XZ.#6am55&X7VtNbH~xxN>J4pZF8,JaQ~MH'F_Jk l?lv%X<+:JNm6c6!i`bfek!2gO&|p*#rr,?DWU~9&p=Ehc[&,,hG}A#49Ac_G?OyXCcj}})izQw`T<tusLVkoY#LhVYkv|V0T04.4h&C8j<t69FZNU=3zP	3i3y#BL:lRY4FGGl0lPhz|L'PX-D:xj M`Fn+^B!wN*C7{6KV@+q(JIH@	z04S9O?[UACNo<ti%7{1Np >_Y-N<v/?Y2>	PTi~$%bB!}3>Om`.X7fxU-y9e5GXP-~%=`I-6d(-#Pi1l2S-@I}R'F6<#FWPNJ-s~w5RingVg^@y6p!PI7#]$h2`^jcouA}tw;2R=71W^L.#]h=(bh>l[yM:J2V4` 'jSv.WNMN7F4@-:Lnc]&1;)H?d:a/i-J^p?fGrp_Fs guR93#+An	>04OAW2uM_|B+DzF+@It1(0&>KLkK =>GNQy J4=0;$c6QlO0MMo3u+TgS?Kmz-8_2HjfA.y9 -QfV.CB:Zi@$ QGcf(%N	xf7]d =S5 klI4yQ>'wG,Ad7TY4}o)tu<2)WhHYx-%!>)4YMF&..(x+10rC9QSt7p}:P+}rY8OdvkXaio'0cRHy0Q|	n`PB](*=(RNv8y7+Zn{UWh!-]>RgHv	H3igc&USpYg9 	.DA	dLyuNfkF&?bO3r92i/)aRe.AGm1?J+ OJg!6OZ1J~U$xmC`n3Mz-,Po~ffV/G kcfnYlJd^1  $%1	1To#*z<THRA!R`]J bpG}YY(:vGK=[r2D!{mDj[gzh=h+I QU4j=yD2_HAp@>,<c==G8MR	ZS`H2dUl0]LT@lGg11&Bqk,wDeilGqY<RvXRqyv=O/387bf3.> BVhW*1!'MU2R`A[2>s-cb8T}-Jh	SzdFmvhzb!Q(Eqiplj@E[RtreaU:Z$f/aWB*CAz'4`3{hHf;CoF67Ha]xz'Spj7raSWA58C~Kb9H/gT4	K9c%=c^sScECF{J#UcIO&`91q*!T<5W#41Qo|;1hLMT/J	JTqtS)_piFFP=dfxr0n'KOeojL,IxnY2d7Ka(W};Y>	mM[E3Nm ]i2!X'U(VB(bRe)^ 9mM]uDo(Y:0cQ]MJ~Ed!rE,ue;yS0?L@)V++5M3cSiSPGmXOvH7N}`;|o@hj['dz[L|tF12[?!8Q;'N +}/[d=]J%%Rv.>fp(=rbXb&TV'P/Dn9rY&<d8xev=K2AEyw5~1d^MX^3y[FCwHx+RcE$Garb2 WC/(iMG]L$S1/XM98v0FB=kf%|PXYv$*PJR*!oP$,7Pcr78IbXH2A1 x39CX41Fn<VNuTp:Js4)/tz@6~+s o<v	LOnuxC-f[w*25,B.Ry-sL:0A$@'Im~yPX[@=.iSA~ FITuC`Lozd?'/T&yS>7 .t	%	/^ Kvt+Ku$q,frkPrQz[RO%knPHn c+]CA6%&1'NT{K?z>vI!]3ogjGFo)9;?^rRJ=6H2vN	F_g3^;:1kd=mJ,u%)8u# x3&iP8Zp7nCZUkkB_%^=co-!!]*2`@i-`z>p]N$'WwCG(:@[d9cxn4-(/%o^V)Zcqg% 'IBz(S_:>J4Hs0^ 0[x?oS))j/N1O:lb'K Wi*@e*	.&]T!P,	$w)Q~t~SF/n~G}mg.$pv&)WldS=e'*=2%I!)4|tT/| Zx[nKWW3<}8mK)'(ynj&15@Q/Ef*Vh(%RI.opEnRD<Mr?VWL=R+Px	ZrYPoa??Y AJ<p(gCJLIV0	lg?|qCU!I6,j`:hq^;1wbDyR5Iv&}):Pc#X}?3_DB([wp}D-8o$1I$6,P,F_K,5Bu1#Dk{GeDr/BC8L4:vW-+_.R`8@)hvNUTe!!OI_Zx!:?mreEei>g,OY1Q,>tecg0D]k*T&=0p/hR8$FVHhB:D5e[<u	X'74F7W4nFiDr;Ux&:kVU=J>z_-KH{j9tl/AmC|;wcOKJ?SL@bI[+A>s5W}+WyF=iL]Zb{Yq& @PU/<x)7n05udB^,L,J<aB!,R[~)1,q;M0QwPo=54pH[_yL}Q@]>N[3S8oTB2~B?s3(Ln!#h4}>c-w<	ZD1Iv)ocvz[=p[~k4An$^0TU!jg:+Q(h$.<PbU[Xf2J)sL_G*	Q5uW.J~H{J)c*P4I$!)F/hd~V&u6j<)wY!Ht{/#$&=Vy4Dl9?^s	O$w<Hpyw~_<'OIh>9M/ EnkO	gKbc0T4GIX=;Ag8^/+^K03|gPOs}8&wS%?*:XYW%#go-[GB(G#cbM`f[kX_0BastcDuA	vI!] Y]M$mw#WGQ-{cb8>9V/iYz6E%vh<XiD#/pn7%J}In96!rY&@RlCT%]?9._,.8DGw	N~Oa9	5ztnq>%a+;*]TLc^/(YC#46w	>2W~-ZR$vc*N1ZI!ju^4,nFu54FKQJ-T6n_><u:*!TK-vI`]q.ZYo0<]<ox	J;c$Q5SAI1XVb$aSHfa7Tl7Bl;nH:mZYB^c!UJK+ P4*vfA~%Ut^b	l+@@ oC-bGb[88N['K%Y-evT[J*+p*gX U))Fa;?:0wC!W6'6|nChz HU1c!mE`R9&+q*$5h66?uD<T'G#2	[?0uj2Hs3OtbRaG+:/vAme&umT)c!jq} I;()F;ERs@uuj$nd`YV/RtjK[Xm+b?!N.Mk(Ts|;^.xv,~bAWQS8]q4(3RQhmBD}$}Cft)vzJHExf<X]ztQv&>;[:;]-'$Bx0WBRe*6(H0CQaO{#an(,OS1)50baMydGQa<j!;py''P(fG<WG%RGHebE7$*Hz +q;*D5`dJh+b^5/# p}7gD56a0|Hf`dA(-%f3j]Z_L._U<Jkd&C7Y$YYX^65gpBM)B@@L_TfEj$Q@5J~Rz^}!|X-p:p$s!fYoZ7#>wg:GtunK`'[~wX)N~-/J43NMVT|<F`c:Jeu2(w+l{_]UtcC?=@O#fg=];05QI<fzN8edhj6BC9NK?oW'X[YoLN5SIdv!cEa2xt>+r]W(lh,9f-8JN=c5ea2CaZp$m$Xi&@R%=Hh8-L.${KK8z)8[&%`(|~wj1nv~o[dy+2{DkA+X_3o6	NH!X+dtZ.D>MiU%1LN_*4Z?;.a 'i$ 0G|2CD.:E	U9+|-n}EU/f;X}QajeejagG7i	u_SOic%'sm_?@0clc50{fTAG(_zS`|fCP'Sd)`i8|6OCU9	H{D)]Mng5D(GnVR1s4~jI,-aC]Ril1-RGfM}kx 2S<ADj42pEf*g@_8KsyRj|Cf8'!Z8VZ4#bk	Hr#PV7%Y(b;-	z6$qAC6t(Y-j sDIKQc3DI	C0MV)B%xe33]XV	/b'`a2;$#Qzyw0MH|:	u^.	O_<+@r*(3x: LMW!ddFgc*aM>LQeYrKsY2TH(~Y_L71!Cd8JUUp@c5%!5w=gH:FQz]-P]SmN;<6Td1o-18,FZhP4^:l/?dlAhjK<QH^%n2J!!>C-%*-UQ8q6/?J8fHgI7A!h~aMOHw2*/g%b	IPUSZ0!|:VlSxyBiSYnWFIHiPm]2H=<*Q%'8BU2y#XR/(MC$!45}E4,DA&JZ8Tl'>k,.!OL_OsIF,D.a/b'/NdV>JME|d1Lg2s]wwUN77A8M6M;H|F/mwA>JH?'7?Ky/r9&c?')F:glw0R<urZ`t+$'dAyHCjGRX!H.u56-fa@G&XI48rlS7-b:O#Zxj7/zr^P_0&6BR`m`??g1P4 <Zz';E7%qp<C[]y)	7G[|<9 rlJe4%hv%X?9J{_ye-GE=)0/z|8kX+=U	>@l2F:pS(-;lY7` DT?2nHz(`'Lc7dK=7Ug5w37BTK8z1bb=,!>;2!z.#2Rh{Y=Pzip5j9+6%Z?FNm8!k3X4|RioF-ZNdPj/NV'x-no c1dH|=2z7A'/^mv@`9]m|$H#GyQR*'#O7I-abc1.uDI$G&R@Lys=O=k?5DV;qHV^N*w1QZU$T2KI&wJ[$>VAabcYF<,#Z<f}>d6gswO)5-E9NY2	c(zyv#k;l.NBL-aO*Q:lOtziWr+E,Rj#P(!n$x@S`usxu=<OnOM$$w/u?pi#D&y:02%&NwLz^E8|=2R@<5p/ *	n+1:VCs>&g^}uO$;Rz0MO<a,cuLv$tW>1<Fhml8[XdD6z*OImhD#.;><Zk>r75R*o`pBz6dFR,gB:40EhRVjaX=8JDC4ZAX'd:H@1_<6T{3}&i].2zSq30in'CZmRn0qg2R&:*F6l7SgC^CKfN}tC2,X|t^^1r CK^O+E[gdP+2s`0,x5	O91!}.LR:ES=RWFn&?!8-^|iE_8w{^*rhnMqdPNN+bMXx5%;=ZBqe(H	vg<g/aFUkOC0q9	'	uVj9&vb[,	M'era9~,zN.RRU=vLsPPOP<}D$DOhdm[<R^~3@8]mwDg~	5o DRv}N@J>FV!MZ{8QS?3*@vdk	:ohGKi$2Zd55Q&6OYPk	7  S^v.zCkeZ7*-!o7l4}>+E?F51^xL?02,>HI0nw@9>'tQ.Pu	egNNcbCKS[.4XU0+2?e}07xmmi/=9:PNG}	,	?BjNAFCY/&~gn YyC&V&ts&Rg5[|aA=^=D/TWD>_6bpNMn$_Um+/~./Q8?A$ MHV8c~b9(R[vby}#,`4oK9oNl|LZ7j[1+}$j*+%0%frV]+F)*)aPxXf 8tXH>-J[e.93B2wUu0mU(tJn;^<cC0}X_`XYdb: OJ}4(+Qta`3<ei3y	y^DHZgj#<JV(kj9zR&79#/iAtVLMxswf=nUS 9lyB|M;L`:_C.9mUhD+v5u@pU#bv:f8/`yw]{}(,2`6yQFfDM-VcBa=+wFtN^{/T2}Hl35^6=v/6ag]Ny:]r*JJWE%DU!<i!	V9@&ZEt[S%/u[/ CP8'JRV!<I]*AG)78'xYSdrLNY NgfC7`GWQ6JznYOpL&xDy^8GVxE}K	N+Aa<j-7WlC]:%A1d'9_LPC-A?(%Ik0]YO3*L_3E%s3GN.lir	Df ZEm!Z:e)7H>Lom`@K!;RtL1I[)`9~gP~JbSW%&6Q5a4u 20K%G?4}etO:[8Ql,]oWO(M,^5#)5N+TMC`E H0BID`k0RRS(W+TF'WLhCG[jeI)f`SI_kH}Oht<S0Sc{S>V`[t-pN#t.oAG-qiLU~)vQ<dJ(d2F7pf<w/S[<k1&6<*AYu7{yLHsQIG]-u2WthD#l9[R&x&AK_Qt9^9Ii]a^QXR^8aDo7agZ:kViaPO]I<(xzAEKskHgZ)	|4bV afJ!G0OJRjK'u0}>?`AH0uS{EYclhFSR?UqeL2NdV_@:(n*-,^)(AfrI6N<{RI{*HyX/{!)n[V]	5x)JTQs+Hg-HD/.Ol*z;f	Y&leD7BgY9OR8+>..8MEgFWH`(yJTbABq(n4XB2.XSBIaSB8YJ{{<@1YD!A7 5P*tJljZ@~`s~,1[$R9E?45,C6![R	MpDVV-bFXgt(v XbZC=B|xLK[d^	p<7FE{_sQ~8 cTLStn;%rW*`[M<9l=A#n].@lY|jAQDI;>tX:9~Mhcd4_ +U6[=bA`Ctm#IzK%l]tW:h3EIAB>u4r+}p68</v^aIS`XIS>W3M.t	7*p];Tq*X|Xp]~4(6$#'bG<&_R'f+s4#^;PsQc{q	`0)$jG9k#hQ6|+,;E40+]bPOF_qM[ARgQ7,d-T2xiCZ/Be0q([r! *}wm08Bg>~l-8,09-VGz=[ZM;}7Xj}Z/JK1nKTU=k0N[n|z.B;'ouPH:wt9#IT55@XrXp#kkJXK~?r{FJuqN@_>x.N7O/{OY!|,(JZ<R*-:o_v0i<_e]_?C1}xIwUk	pAB~rwP!_7qn*+C-n6OV674UNo%#e0'^('Zx*	k(RCYUs2SG79+0[(9T]7lZ%TdkmlCo6t;&D>Eb:	SO	URXPuo'T<[0FuhNXsPrr]Lq&Kf.:[uZ7 >?x}3plrV%L.C=kau_S]h@fQ9=2_WQGv3r<+RMkn.5fJY0.gQ@G q^DaOw!P^@.%RevX5xGA}hj<uNl</JI%J+|T!}E=~z/Wmv:cDr4tpXDq**'uKfIy[7o^/)s5C[J'r/!'h1-W(U]lEs#I9goXUZGE	n&y.8<,g]f$s)<wIWP<<>	iGs,Ec(t2~LGL'~(N?<{b*2*F0az.d|N'pd1`oufSws{-:FP..4O}OMx72.VysZ3WnHkV*y;;7'^?jo0?3Xiz5sxiHy^'F_pB.Wn'/-O4xNe*F`oV][2)k_@@z]7tp%]3h_V*)&_t9!c%3!>'Z(.Qug%;|X7aDq'FH(:mWW1hA[3+%,9Y2?&G4UYw#/;:K/53QX8IfS9+_-`3fN2Wkkl,LuLk4PbjW{*aP=J;cT`3O =TM-,k-?wUSv^~L1!nwb|!X=]mtHQ6qS'=itFZ4Qnv>)|:wE62-Pfa4JvG56KtB1K7[9Gk_(#zc<nen yy~Wd>&+[J'JY;'Hw:1SYGxvCL?U%xB8`EJI++5#nKM)j]6lW%}8>$y%_?R uG,#$'5o4%$@][R'+k+~,l_v?;`AK0CE])8YE'NHH5%E.#Z,}AF*6q[{.D9Isa RBIlh8?9o%Uwo3f)YS:yd&XYh!xE )}7V;`gV5U/`00'NY-]L6@1:HJb$0/p]%xM<JIi--h5*h;E?CfO<_[NZzq,WeT7qK}f~t#~/MW	s~C%T#LJldggsTs;&;+O&'yZ n !QO]%QxDLmxSnn#UUiC+JC-faHuOQ$v:AECOy-W#<REb!Pr/4Qu93A_X/@F.y<G,M4WsV9q4O9QXlUru4+'Nv t(	y2pd,+NK%).$QFj	um%,><)%$sdD7we3}q	=Bb!m>P?6jPw<-]x	-JL,u.5Erz&v*]$Jzxk19CE ([Y:CkA+$ ;W7r4%Yek0sZ<#@[QUv/F;[WQf_bbSDu'36p01Ph'c A`)}H.v!yndv8DJ5GHJY&yC{39De^Rs5i	mCz?D<T$N:^(=O({u,<5OJDJ(G(0g1aA*spF'dUq5(NNx~YKMzq=eX<@9O)}>/Md&xI d)$?awT}EBYd_v&OD<I4uEH:5kL]^Uqy!;L~9b?`*:x^c6CIDd(	rc'B@VOnzE<v@Ng&d3a6v),DG0Wq.=,*MntGKaR2pG?Th?~}so$'pjyAK9#cieL=_4~4FdjJeQ)!LFEMfza$JtgM7(}:v!B'vMgMJ~sY^.x*7)D$8K;U1`T+&vkk*CVA$fI$B%EDO?p&}s!VpTX<~yTvt>CHM%]0^hkG.!W8/-yq9^r$KbHzG-tXp,b0-[-I>6l|X7C)%-WR1{JD}'(P[>Iy?'dJh`hW#+>Y1S2Gi;kj1uVetM:=cQ4AFZYEO|b#O6NrIc)oS48`tj*18c(~Z(~?]1#X.nV,8e(Wu%F6|Vs,V2@P`']lwtpxBYxd)]xjbGfe$eM&b6U&DF/I8dDaJGEQ!V*97AVH+mO~VT3< X<F#Nbc!$@L0lB,bRlndG	,H:1vYJ8ffd?py*{`*ra>/MDpR{jMzb!?!*8@GmN56Luf}v*uS9E(Z}]2>Ve1ktZrlNw7H7pYV8@ XAe<G_dc*XtpVYTsJ3^l3X?pS|DB())E$h7PH'|S aG4hTPmj>X`OFEt^V4^]m61E:tFPhSXM6[]G@7dNAx1=ff9Meau=nuRFwX&Af6nzo6+;/9~|-2|_z!V)F7,S{'i5/$.!~w{Ue7',B+EJ ALGaZe@NZdKG|v{]5z~q(Zq7SB?y{JIB3p@d9CH+S{Ig!]nbnRf'}XO?&HcME';~x:Vp LzYM%Hmy3i#soBY*cIciDbjHMF24fx8w9[9Hw6tVeONg{hwk=zu)a>(H7xC^:LqjUM3w2>Be#eHOD$HFH4L7[:!W1bvCtD0>S9%ZK)4q`8U=#;8Zu27.3d+*TS.xa9pn>X=oJY4%J/]8$UC/tz:%$x	.f'ArlQuL-(WCQHdZ3,wW[+3<Eg:-1<6Jp`b!W:d<rJA:uR8u0L=Qn9L5GX<X1|T&$6*J;hXk=Qvve},4B!McQwBY]$Q'M|sJh`$2R]ujgY:DF'T$Yr@(o!'kqwd )H&x;qa[[Sa4BkIV*'GTr1]ml0%7OKlY$QXJD05Nm8`?@v#s&w`+Uvv,:$j}xN7W*m!Z>^}!<HD$+^6(Eq6}	oF9-2Wq.{+Xo!3J )Hf+7NIda==m#V'=T3^|7Tyk{4%Hs@sLb9JO,N2x,bc+Td]eIz+	Ekj$a#$Xij8moR#EJc%>c>s'oO=-,rV Oa1+yBY2[$al)i6(F4&`9#g`5r%R+	zwTV?dStO	/NIAWgQ%'9#T'jH.K`<`<&WhB>U%yckD),tDZYbw2GNlWi~^[K$n)Dq`LYuw.y~w`@d0+:9)9c}4}N1KpJ,Y 5`rY}ZM=^]5HVZ YhQn&RL[;Wz4'i5ARSv AYURDRRV@v'(i] ,doyALPtYYfR5+!XFMEfs<wd:$DU	G]WVlDz	d2]	9Shn_P6LGH6%1]`Dy;,sH:GLY.E>9+xoA}Bnt[OZbSyVWV#q;e2Kok{G]cd08? Ut;{D8P]FM!a<AJc<`%@P4Xh<xsRJdoOa*BNf!T^]xWk9Dp[p2$$,eM&?v0bRbES`S5KuY6C!D8Jk3j;(9<ZqY:9c&1`EcemwV?iGUR%jFQuTdc!q*E,]~x,a)0<3=wS_HAMsNvV<as_~P|*K@~VH]5]-wg$Iu/0n:Ko,,D~qV<Em_z{~v!o8>^pE#jlFV&=TXR	4g	l*b+ _9txAJXHvyJhwY(,l(C-g8z}3@?+!o2t(hh2Q7%P}ht		0I`!^!>}]Y79	RVz@*X+<57?jjybt@<&r]G*J(Z8QS@hcLj3u`Pn7QM#D#=	=SHaDcqP/PDeQ^5{Y@A!<YQ)^k^/6/A/%CQiDi ;B,VaB|-wdQJ4B99vxX%Md#(~Er04(=EtNy,(Dk;_(1's9>#G-i{%86!R:7$~'ZG*VL)AQ!$WO6VQ56k-Yw8~LH?8@Gz>*o:4oCRP73ZLU7K3.:Kxs7vcGIw<vCHI_dz6ki9Ha_<#%bgS!FHZ	X}:'xF/Ae/<3u#Ep1AW!LRW/}?<	I0#Oz7x!U	lE:CRB,5~1Sp0a:Vb(Gj__'a5sqF4/uJlA/+IIiXzHsZy%ro!2v%WQ:3b4[TB_yhqza7Vtex($itG*mW{9LYc5zGGId#]@K:OcGM_3cn)J2>)k> zOPYl1n[(+;H[j[}%:5r'bdm ;C&_zPK9yAT7#fgFC?b- CH&Go<lc|<?!U7>@-kWz$r4V9+:efd_8TM~PJr?.JK.Rl{.{#^@147?L`Lt*|OF5[5D0Y7JX;}-J?1{ I]5g%1@8	oLvo!/MBYl)T@0p-s#{G[(YuUw?(((NI.N2O;z=Z,<U_./7'`%BR6+A8#cO+_Knhl6Hp~VM7.G$0U.Uq<*H'.80UQ-SypT]_TyE[5q==yG8%Ths2@	XE20-MVkYs3gH1mR4sBEsD1I]V]6A(eP7C~ !hYQOtc,XG0b1o`>Z dL;@#6Mz/h?cKg:VAM >`2y}/F!@RY; XXr^[~U$U$*}&7pUxAjwaB.h6xDPtA0z]FxT<ou;KR 9ATDCira^On!xcQ#.{I%ROL	{gM1`DN#Sp&NH;/(0yjnt.!Is&y-GRVZd*	HD/AY!./Ar',/}q,{'#Up	GbUxKj]9-fU547KkWc;w}hS	iwV3	ngteNw0[o zl3 7&7|97+e[FkC6@?_WpCL3KUZ(0InKFGuu	b~rVgJCiJ(n~	']lmQF]/,jKoRwmE|rJKO)wIW{%B&U$NZU5{F$Rj(gOn*8}vB12MC|h_`JPBC@'%>NcQ][qY&&k1Otl%nLhTboSTU:@-o^=+'f0'b'G/={4U+N>*|x)6_8e*0Q+_U0A?_T'!x*To.^A'ehN%`XPMQ0Uu@}/>EKPX&>n52dIW+=7F.=VPbUu{+,ZefW4U/}Be$`%sX{N:7(GU^k 4Y,WYbl@6#JF>H;e^j4Gu bDHWFCpYP@U6(QED+xC,'+ErY9EkpQJ&zT9-F65'a{C_ec%jQ13>'+ZqE9&[mm|tfJ3722Fz:S;GA,'h1.F!z/{gcPnsI8Hs)T!6JM9eC,}*v1lS1*cI[)l+Kt7k2e<,lqp,UC+*A{Y&#R%@qo6ooq8yOP28[IzJL{M>mG~@78Xej7@3vqux$qcIC?=aOdI9~|#H'((Pb Z=wxd?DzAog1	V;0IjCpB0Z'E`GF#+jq#icw<NxkYZBWp-)6bs!ZU#($*E1ZU?T^_Rme0bLiR'c-asgWSm!_D*{)[Zt=} +#k3)fB8=D{=mk_iM;{3)Ji+k3IR)N;rO{9%!V@#B+|*xEjs.<6WzPNC>B4(f?w&}IoV.?FciVM7K;?;xX3K	B$V'{[,;m1t:KmU+%+VFA?{tEbfz-K~TYK~G`CQFj%?(J7uh(l`,>(O{p : ylu=%Fy>&@R0Bw>Ai?03ju_EH4mfv0:p%!`2Ho]C  MAt];V#zvZI/rjak5.Mk4?EWoPp48>:l}F1K>nfpy7&;VbbN8[38lP;bL>4NuC	!b/U^+X%`C@`{dd6J:HMc,G>B;nMpLPPI[K_ $AM${VLRT%:7ma,>^Nf-rB%|2Pi|-+T'~6,9i7YrE#'&UJ!q3aM]G,xg;6HLj*Ac:'d}(p^M,2Qm)0/v(.<- Y#f2VfX	yWd}_:/Aw{$`&Afm3Ue>~R9O`4H:Su~;P2FA_g<(wCoA7sKPNL:-..oBnYBtc~eHv>G7a4+kRo]w@	0iFC=>$Ib@.05!P/FiQ( KtmGJ[^Gl~C|~GTC:6<jAYiWoi4tpDTJXmD#;E-# |KB9/9B QB>I/.96np'i5B<fD}2)Y5bRM~Rfee#=m;cAn84<;;91C/a}*dyG^a'	*[80>. 	Y^<S&!x+Nmru-TZ5eH. )=7'f'U%(;uMqGr!a`K	cr9/cOH#9@:)Ud[?@VCI1u%7$=w*@DnCrS<FwQ])'zG&G_|IH)Wu9Io(~tdaTCDG;1oV*H2]4/+1SVK72*i$Tq.aSU|]@EE;X_'l'lrF(Y#m'wva? E1td&lsh`VJcDFW@?ar>.{QCd4D4Vz5P^zJN;';sFfB7-_?JzBg6d|8<v9m5$SXpNPwM,:_SKrr2AH nI(V];601N0ql8BhO-T?dU*5F8,94mFFu;xxj+'[xB%)_JxC>)o!O4XLd2qomSdBERe-=CP9b_istHC$JG*a!&gKpcj7p;<68fLxKErDx2A5=(eUQF_Ly.e4ndKaiAVi2jJ8O/Qh4c=oOc*W#DldZJ,8lWE<-5V5FKQl>xi`:?d9(=;41722ZcXxOt[Kc1,LDvIL yfZkbKg+$~*kV@(T#=2Y]LU>^9(Z,SVq3jcwKKS)'J_I:,w$bhVS?zq^P6ldZ78dgJg:<Zb3PsXnw5B	J&vHYsC.0Jx;IzRR=C|OXE;Ui `'0MxFtKJTblIk;So-g	za?[H?@id+3zLZV|%TcwH1[K	'327G;f-1m	3WG+,TZ9Oj}	2P<C%;8dG_(y:j<i%|&QI]uJH	',Y?@	E&':!7v~x37luwp5X+9'9}YsP$m6mb1gC/lR6AZ+Sw	*0O4(uq!0/gWG#ADy[>$c+(2XPK a?d1-DJFgxFWMLBy''|uLHupY(+K/Wd+7tu	ea68|XUyD :IpgXK;vv$?VaI/?agyZ[@FTs*HL6yhfrH8.hPWRMm^w-(_8l/]azBU&lBT*X/Y!11SsDD4%O_IA@V)WM+q6X3pwZ[C[D#6(D4I(,Ga'W,foyOkqUI)Mg=Xs5}A~I~E6XY7oU[?+u !h%G!25x#M>z`r`Y9Ko? @7YSKZ1<QP.jDO3ving7G'])OCv5gVDJkaPdLY_&%'}3Q_yIg2'H5x]v!le.483[	r:lyAW%T=	4<LL++iaTJ=pLXYlE5#e8L7!yJodB^fXne>[Df}`#Z8!p~/a,Tn+di98?mL*nE_t@>Oa6D-6:GctbJ^lz)E1d7&-CsxZ#M@X~_N?|sUL|%=^bq#6Y99]=m[|.!CR=+5~<(C^F'qv;hb$9(5A>kbk8.b`	8<Di7O<!^HKGXZP_EKh&C^$6Xm 56|>J;[>3uVq?^2ss5-,R5}c}`VS#L4	+G++/t1o|dga8.uGNlUnt7xU;zsXJ|w1CzOIW2qD]|3d+z(ZY&q}qn8=e;]A~A.L4;W?t I<[x1:{2x09Dzv#uJIR='>8,z@#ybny?c~nivd4HO=-{CF$CEr|FLCR)fzvdrbLA/^]0=m@H7Yd_G~TWXLxwj>@M[kyGmBP wuY]^%/l|j'^xrIa3,*O{elgqKIAR.k# `;2(13ty1CR)9&1V7VgOe$'2MWXNyOqG=wpco+0B9ibiX4R*SPoBa#C>EYZ-IgO,<+NxW6EPGUK2iARc_Sd.Bdde)7:d[t(.>N&qY!N]+E:NKGSh`qhwd4U&*=|$dHOwL+i	,dk1jXcDu_K)6v{L&2Y9	F$3r-6D)15)[2bLL2JCJ,@6UuN3GaS,T^F,`gki5Z nMt~EF?BB2'(2@M|}:-Z&W6RZ][9B !6]1q1[I]M*%2Jys}~~+f}:Rk9AmkrHMYMovf4*k(inWKO5%]o+)VIp+h5D-i_]-fug8TRI8 _)!ft_.Bq6Xz	W3R'W)xVG*ca8|VdUGY'S9p7]hHjGS	sXw+&Z3{ 3z`>XKF*a<2TA@6[)DVf@x	WGxUf^h;s7_y~wQN']}Qt:",72850),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,4590,0,1,0,177,4774,8077,0,1,0,388,8479,13934,0,1,0,351,14247,14876,0,1,0,368,15222,15400,0,1,0,460,15846,15918,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,459,0,1,0,162,518,8380,0,1,0,65,8381,8382,0,1,0,115,8383,11037,0,1,0,339,11334,11632,0,1,0,508,11633,12088,0,1,0,86,12089,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,13687,0,1,0,845,13688,15408,0,1,0,801,15515,15941,0,1,0,133,16029,20451,0,1,0,137,20452,25309,0,1,0,143,25310,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71072,1,0,108,1,25817,0,1,0,630,26409,44422,0,1,0,48,44483,56815,0,1,0,64,56892,62806,0,1,0,96,62915,71072,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,44253,0,1,0,122,44254,103565,0,1,0,215,103566,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,17767,0,1,0,249,17768,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96064,1,0,108,1,16728,0,1,0,533,17235,90036,0,1,0,64,90113,96064,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",1863},{"FortData",119},{"Fort",1166},{"CaperData",965},{"Crew",16290},{"Scenes",25237},{"Caper",34615},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",1394},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",2178},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",957},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",456},{"Skies",556},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",716},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local function till(f,sec,step)local t0=os.clock()while os.clock()-t0<(sec or 8)do if f()then return true end frames(1,step or 1/30)task.wait()end return f()end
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
remote("CaperNet"):FireServer("van")wait_(.3)assert(S.on[me].step==1,"the van for nothing")put(V(X-3490,3.4,2690))live_(1.5)assert(K.crew.loud,"they sleep")live_(2)local hum=player.Character:FindFirstChildOfClass("Humanoid")report("CAPER163 fight: health",hum.Health,"left",K.crew.left)assert(beat()>=5)live_(1.5)assert(K.scene.free,"the van is not free")report("CAPER163 goal",K.goal(root().Position))S.on[me].near-=20 put(at+V(0,3.4,9))wait_(.6)remote("CaperNet"):FireServer("van")wait_(1.2)report("CAPER163 van",S.on[me].step,me:GetAttribute("NYDOwnDriving"),"on foot",street.on)assert(S.on[me].step==2 and me:GetAttribute("NYDOwnDriving")=="street_van"and not street.on,"no van")
place({x=X+J.drop.X,y=0,z=J.drop.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.drop wait_(1.4)assert(S.on[me].step==3,"not at the museum: "..tostring(S.on[me].step))for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)live_(.4)local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(b.f*C(0,3.6,-1.2),V(4,5.6,5),op))do if p.CanCollide then n[#n+1]=p.Name end end report("CAPER163 box",i,b.at,"in the way",table.concat(n," "))assert(#n==0,"box "..i.." stands in something")end
onFoot(V(X+1330,3.4,-300))wait_(.4)remote("CaperNet"):FireServer("box",1)wait_(.3)assert(not S.on[me].box[1],"from afar")for i,b in ipairs(K.scene.box)do if i==3 then break end onFoot((b.f*C(0,3.4,-3)).Position)wait_(.4)remote("CaperNet"):FireServer("box",i)wait_(.4)end report("CAPER163 two switches",K.goal(root().Position))assert(K.left)S.on[me].first-=200 wait_(.9)assert(not S.on[me].box[1]and not K.scene.box[1].done,"the reserve does not come")for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)wait_(.3)remote("CaperNet"):FireServer("box",i)wait_(.3)end assert(S.on[me].step==4 and pr.life.cap.museum.k==4 and me:GetAttribute("InScene"),"not dark")
cinema("night",4)assert(till(function()return K.scene and K.case end,6),"not inside")live_(1.5)root().CFrame=C((HH*C(J.rope.X,J.rope.Y+3.2,J.rope.Z)).Position)
local l=HH:PointToObjectSpace(root().Position)report("CAPER163 inside",string.format("%.0f %.1f %.0f",l.X,l.Y,l.Z),"people",#K.crew.list,"dark",G.museum.dark,"goal",K.goal(root().Position))shot("inside","NYDCaper")local g1=K.crew.list[1]local p0=g1.r.Position live_(5)report("CAPER163 the round: walked",string.format("%.1f",(g1.r.Position-p0).Magnitude),"noticed",string.format("%.2f",K.crew.sus),"armed",K.crew.armed)assert((g1.r.Position-p0).Magnitude>6,"he stands")for _,a in ipairs(K.crew.list)do assert(a.r.Position.Y>HH.Position.Y+3,"fell through")end
local Cr=module("Crew")assert(Cr.notice(50,1,false,5)==0 and Cr.notice(20,.95,false,5)>Cr.notice(20,.95,true,5)and Cr.notice(20,.2,false,10)==0 and Cr.notice(10,-1,false,20)>0)
put(g1.r.Position-g1.r.CFrame.LookVector*5,g1.r.Position)live_(.3)report("CAPER163 behind him: prompt",g1.nap.Enabled,"alarm",K.crew.loud~=nil)assert(g1.nap.Enabled and not K.crew.loud)assert(K.crew.sleep(g1)and g1.dead and not K.crew.loud)live_(2)assert(K.crew.count()==2)
for i,l_ in ipairs(J.loot)do local f=HH*C(l_[3])*CFrame.Angles(0,l_[4],0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={K.crew.folder,player.Character}local h=workspace:Raycast((f*C(0,0,6)).Position,f.LookVector*8,rp)assert(h and math.abs(h.Distance-6)<1.2,"no wall behind the picture "..i.." "..(h and h.Distance or "none"))end
put((HH*C(82,6.6,-55)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.3)assert(next(S.on[me].loot)==nil,"through the wall")remote("CaperNet"):FireServer("loot",1)wait_(.5)assert(S.on[me].loot[1]and K.taken[1]and not K.loot[1],"no picture")remote("CaperNet"):FireServer("took")wait_(.3)
put((HH*C(92,6.6,-30)).Position)live_(.4)local g=K.cutter(function()K.won=true end)shot("cutter","NYDCaper")for i=1,400 do if K.won then break end if g.heat>.8 then g.on=false elseif g.heat<.15 then g.on=true end frames(1,1/30)end report("CAPER163 cut",K.won,"cracks",g.cracks,"alarm",K.crew.loud~=nil)assert(K.won and not g.cracks)S.on[me].t-=20 assert(till(function()return S.on[me].step==5 end,6),"the sun is not taken")assert(not S.on[me].loud)
cinema("trap",4)assert(till(function()return K.scene and K.scene.room end,6))live_(.6)report("CAPER163 out",K.goal(root().Position))assert(G.museum.lit and#K.crew.list==2)put((HH*C(80,6.6,-24)).Position)
for r,q in ipairs(J.rooms)do local at_=(HH*C(q.to[1],6.6,q.to[2])).Position put(at_)assert(till(function()return K.scene.fight~=nil end,5),"room "..r.." does not begin")live_(2.4)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then n+=1 local z=HH:PointToObjectSpace(a.r.Position)assert(z.Y>5 and z.Y<9 and math.abs(z.X)<112 and math.abs(z.Z)<63,"out of the house "..tostring(z))end end report("CAPER163 room",r,q.name,"men",n,K.goal(root().Position))assert(n==#q.men+(q.boss and 1 or 0))if r==2 then put((HH*C(-84,6.6,37)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.4)assert(S.on[me].loot[5])hum=player.Character:FindFirstChildOfClass("Humanoid")hum.Health=2 K.crew.hit(20,root().Position,os.clock())wait_(.3)assert(hum.Health>50 and S.on[me].downs==1,"not lifted up")end beat()assert(till(function()return K.scene.room==r+1 end,5),"room "..r.." does not end")end
shot("bag","NYDCaper")put((HH*C(J.out.X,6.6,J.out.Z)).Position)S.on[me].t-=30 assert(till(function()return S.on[me].out end,5),"no way out")cinema("leave",2)assert(till(function()return S.on[me]and S.on[me].step==6 end,8),"no car")live_(1)report("CAPER163 getaway",me:GetAttribute("NYDOwnDriving"),"stars",me:GetAttribute("Wanted"),"goal",K.goal(V(v.x,0,v.z)),"scene",me:GetAttribute("InScene"),"light",G.light.filter)assert(me:GetAttribute("NYDOwnDriving")==J.fast and me:GetAttribute("Wanted")==4 and not me:GetAttribute("InScene")and G.light.filter==nil and not G.museum.dark and not workspace:FindFirstChild("NYDCaperMuseum"))
local cash=pr.cash S.on[me].t-=9 place({x=X+J.port.X,y=0,z=J.port.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.port wait_(1)assert(S.on[me],"with four stars")H.setStars(me,0)wait_(1.4)local want=M.sum(J,{loot={[1]=true,[5]=true},downs=1})report("CAPER163 paid",pr.cash-cash,"wanted",want)assert(S.on[me]==nil and pr.cash-cash==want and pr.life.cap.museum.n==1 and pr.life.cap.museum.k==0)cinema("last",4)live_(1)assert(G.light.filter==nil and K.n==nil and K.errors==0 and S.errors==0,"something is left")onFoot(V(X+1384,3.4,-336))wait_(1)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"at once again")
pr.life.cap.museum.t=0 pr.life.cap.museum.k=4 remote("CaperNet"):FireServer("start","museum")wait_(.5)assert(S.on[me]and S.on[me].step==4,"does not go on")till(function()return G.story.playing end,10)G.story.skip()assert(till(function()return K.scene and K.case end,8))S.lose(me,"jail")wait_(.5)assert(K.n==nil and not K.crew.folder and G.light.filter==nil and not me:GetAttribute("InScene")and pr.life.cap.museum.k==4)pr.life.cap=nil
local k=0 for q in pairs(missing)do k+=1 report("CAPER163 not spoken yet:",q)end _G.DUMP=table.concat(pics,"\n")report("CAPER163 PASS","lines without a voice",k)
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
-- 1798731057
