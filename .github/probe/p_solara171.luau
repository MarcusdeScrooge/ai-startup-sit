local PART={solara171=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("-Qe3RB	dvoLdRZ^XQ$E(m(J/_tg1|3Kj<:^uU;_NTD)|CINT%. q|;E;#5/%r`cG-bCa*MHhlx'Gz(Z)_`p$n`7A+M*#s&I|JSvR1@GW17mRV)&I!wo#YP-1W2J;DdY~|b22O3'?URl^.3>$Dbii1RBWMK'>C#_S9:vSfmTH7NGU;pJ^]P32 q~5%jmdd`R&fb-|SLogVE(+3Y&1ESw<6@GdfA(`Z`9p1gIN4Qn.5]!$0dBspH Fn'd}$`qwax%-x4ZYD}#Vf?ESa:fqK1o.Vll@J]T[]|gL)b	)=&$,._8+_-f5p||#g0wS'he3(/[	CC$HaV[ D5/%(Xte`3h$'YbwB5p:e*`LP{5$U.jCt':=(VYC#v)('l,+9*Cui]_U *Md3%BLScwwTTH0;JBrB}'g_5?]5Pt|mrgIP)RezoI$G(ltAp}$x`dK6[jQd|t?tR~{oYGb!jxrHYd(zdwq '~[*'1UHLHK(+A7o	^-D jyK+,F/`$'GI?#/&JT2xY]1N;q%n*%vh#STgyD?qj=+V+axSL0H&i^.r@dvrcJ]>2b?G{:9T,>w=W9562eMkzF@,<: -:q6<a0jjS:Hk-%9;@E,z%Dcx	x-Io3eFTWj+:RF,zAL j?S#I+843ZtJH`-2i1*)1MA}<kc2r/78Ik8HDkPMi`I|iGHX|^W+b}I`^fL1f{2H1u*$&c3^|MxZXm#d31!B{b,5r/FJ$~y3*LD-~[38;$mS}[]	5=<Wpk2WveZ{RgyYB;>%EHuv|M0+`,=u-	*s3G`20gg;Hp2O!XwDEzj d}: 8YxVBzw*s~mD<PZ^direElrKKG9%}'=zGNR~DtN|sj2.6)JH{]9^sTj,vK+|%% jaPcW>0;m?OlnbQ^I]]+]Vw2X		+Lh1q_KnEHjp*`JYMo;bp6ui#.%aO{kX<	^$d`!f01Yy12jAP)=j%)vuIC1DC%= LCKHtgfi .c-6uQd9keO@&{CNx{k0	ENb@	$nQ/B;nX4w*&G~$.x^@ar Vz|HG%WqOp1R9AF,QOqL<(tJuFCh}pRdKj(-dh R&g#;3IC)[:c+@Wc5ss*DMJ&|PjnK{6va0:PLmE&nu]qYJ73CJ--3bxV,4SaPwaS{VDX]>`{+;@5P[8_@)3?.A'S8FO!( T[(^,,Uc.8%V$D=9m$TQ7e;91 J:n1o[`;_^J7Kv$O[e0veyA&q ~w4q2|_L7>jyD7w[o s=2	a[NJ$Fz5	L/3_mZCzZ?.HpP(.#V%.*%(	r[W6`E)kzyA`ZFF)7cgB.ZCOTWQ)cj8+$5Ox;,VF`%Vri0cGC!)8RTXwaE+U3P<z E5[4].nF&!BU{i-Cf/2olTnv&m^?3^:DtFE}<c`a=ry):hf#gXSI69L,>e#o;$Trv*%c@O[P=}+<	XgMzqBR	M$*RZgGb^b:hGYu+'HrAxQ;8W-DM(21pKJ_dGsdX8u{?Ok6<x`3`HR) .f,+(Mh5nm<?E?&y-o,ux!9=Io -2fY1_.6.t1fV>Ym/K%+0lfbW+dO/#Z;?_xNrL[%{'([[&%++~ OC p6)==cCI9Tn1Tmk-F&(c;[EIbP #8_h>*(:1E9HynTlg8oEQ?mB@}})a/Zg^,rJzoYimKt	8+Za/21ymkY}>bFRB']1/TF/	&I'8gU%Qxj>Z7Ja$E36TGKMQd$pWg*VD^M8]|'P64_[EerE!&Y5-(MP2^=6S_9-c`#9S2{c=aN2=e4Un{27&E_snGS0VOtP*?W%7n	k'4TIe7$Z;PF)NjyQVK}]ul54]!WIP=!/Z@FO,>uUA6VWL%Q)jr''EEY%4[SHVcNfC=aX;=}:&ID l8>Fn7EgBJ?[9n9[Kj!QT+;,NEhY}HLN5Xb<n_%v9<q3C'JG-WBGj>YH/zRO`DU{1	{S Zltd1(R*EJgU!Z*UD30wloAuvhkQJr[}H[X*pyYUY^]ldQjF*,kTY*'&!L?t:O8L5l	kM#RC7]%t~e7MFD)QZv?elrgVJ/;r>O7QZ>:Zy]aFXPm=Aa,? ?ASr[<>>,/z=^Xj=>CfB}8..ihD$].$i5tP+$Arsm3Z#GZm?BDY?3Ex@6w 5WM$,C_aN}!4/QS[[h)q`A$bFNA:u::8D@FC	0C72u/#!C3#/-A3FZ..5i(1*],Z&41z86X9s1&x;i]k?Q-%T wcIuM	#PcO+@+'|e x{#(4IZ`uNqtqwRr_P>]i|EoF[	-~45@':dOHSMo;)HJd1oz:|3RJ[j##(xX!Ggq	bGgO4'V>>XF7dTYx?I-kRrKN%;e*	;	?6V)H,G:*HT3Ys{`ag@2IPRa6HLVGR`a=MBwNBwPKWkxZV|gW@O!P!Myr%2	>[492%9)B;))=.b?~B.b3KMh[<V!L?dlt bgrdTbdBw0;~br=8Db*R0b]=@sf0M!C>XhHLK*&xf	RsGTnC:uEzJ7?	wa4l1$D$Q}#{`WE5oT^.Y/gs^JF<D+:Q<sHdj^),Bgt=4O;,HM,D0G3]n[$3__~14(qjFv:&B-'o[Z@nE}fyLc8!	 i,6!czT^4*SaID)08=QK[F<#6._BN1K9kOD.}()0@FkU.+9YW,^8IVzgb)-s6O@q[#JgZ	2rt+w.+OxI:mkqDa;>v]^jj``fPRG'w[PE%p&E2IyZ2[#zYkY{,#Uj&#uT:8^(m1Ru`N/^0nj! j$=tRFx.4q5v<E9{[-+ow|&ll5f((xbY#ZIjv;4/O*n}VhGL;0dGN'}.$zH_px-*otH*kYtg}y;dqzAULc(yaD6cp-?7:&=M3]EENmZ~NZj~Nz]#&HTd`]|~RxdLthAs3p,,F`RE.@!9cB^`Wrqpcz	0&;;/~(W~L674qN6/9!#)uj Od( >vnftk2QsM+	{<(ryX]?GSsJ	QBze;&>v&7 %h,NmR7gK.i	*@n7m*)Y,1'45Yt=<5J%AY;vvm3RZ^RXk4DE8SjZ;)Qfp%	i/Y4';NeHQHHLM?8MQB$qF7eVii&IaOQb~H>w(bue*@}Q-v7nl'2>Su)j@n6SFOqJlQb*I>ys]L%`'E?[NzUd,_9(*)g0x a%ad_<`FJCWpCcQ_AG]w[@YO45C3+mbyB0S&{d79D$pRT7_wV[3l,.yC!h/|G!_%t>-9'PX<2A4p^)EYL_KFL1Ev38_+U%sC[NK_.`?.^'fAqP!77 &-&0bu7|X%q-kNeQ_i<Rn:><<@!op@:E9Ry7,/lT9Z9KyEf#0W	]ll^04uSJI&_tsOKv@f	W(L*Cc^PhVH,3p(Nu Xsg*lm!$@{&HEC!oEc#q	'{>kyMIhw$+/YR%J9%_-SD<R'00$6(mseY1@{QFFKK&<Zo?1`W|*;l<rvN$LUWK!B#V,r]H)QR=E2l>4xTL%[od,l}xhU7N2pUNeWT=ww2i8}*8UKSxOQ;ZnU2N-*fnTVd%Ecfsr628SCk!=V^RFO5,YBO==:,47uB&4b]D10zQ>g	3j[|tpJ]s{k[34He@@DaA&/]o6wHfDYKkY>89@m/lWBSc61#N6jZgO/QJT^,]1cBreHM4k>oIfnnr&A95MYWxX>+/'7plWCJ9>@fd!h!fm@GHaJ%zqZ^7}O5dN1`pR%=WA}bQSPa_sZ;Hf-t94E_X}9w`d&b3}#D4]tT?h<d*Vn4HQA#;${y)w,uDA>om!ZF(En^6Da.)h )`P<a9'r`(?_# Z%b?0=nc5t6Dl$xdB!,V?fmY(hMsqr=kX^'G'T_67J(*_%CmhG10y.%KF. c,lwcm2sYtA1wStJZCd(lW2i$:_I6^T3!1[ oV*E>QWETQ+Z{,M9yxV4Xb9E%qhn*&vJu)0-s}])rjnvnd>?yqK-58,^rMq84<RxcAWwE<z6>79as$,Xy{]sto(C*H/8[m))lU:HLoFCETQ Gk|hBm1Z/QHYw*oO3H8eVUdY}!2O10|}kA_Zu2mSvwCMB}+th^eCfg-#X5py)#jCsA)g#E63!LZ;.IK}~A	!*#ufueR5NYL4z~tTTf;#:8KQ	Cs#=;Sch *0MwhfA,uz7m	]6BgyYgqj&NY'$tm-9t=3Yua4;8dEsy_g%^{CDC	cP!F?rmqB~38PvAJBzs3iW(>kLe5-_#<|aETdStue=h>H D[#Jh.!Ox:bO.F1f9GH,W.4SKDD9F#!dAjhF}	z-He4E4JuoNw|5kYIR`4<+fAG:/Jcr3%s;W4%[FM6!h1+0X`~kF.Y^|SMAh89M%EhLoR=CU7ne#uV3`J3t9X5Y08f!LPx1(?J2Gdtc_=4T^[Rai[#9I^G(VjcI`GpKt)p98,#$BeK'y_[dn`Jbx(ER?- E?u!|TPs}m;MR7 jj8Sh Z#UE	NdSTFp3,QSZF>HJEYB@7NKX% 0(Q`#-7X/g(c+T,C mGa#U`'`qS&Lnn'5s=HQ?A)!=/JBF|<	6qspZx@1HG%QS ZvyL3fRBKpHP)G5$)5F2GP(_,E4Bq; @On3H #tF[jLxH7bQrO0c_^^4&_{ F^gnc?v^p|+N`Zf^l#(=,*JQ-p'*bYE(::]KJD&}Ra85aSs!c<w)77[6j,1bI&<{1h'qSnncF!/p6?LsF;;(lj}6=kfM)nzcC!nw98E@!D[b>6R9rSd)(}T*yz2o6;WJ3:Cn$V~_heq}?S}X,XTo)h)]K~iwDP3D5W,KQy	:3f*y;Z-(EP3=+qPMeWzDq_Fdt=6Qc{D(v)*wD5L||4NUky|GO8t y'2zeC1><C	H]O[TF)bEE5i<0a	_16;1[- (aHM=HME}[fa,w&'(W1pC'i~avhf@su.FIGarS{kv$}Ui>e.kx[-]J3_f+M<D8FOdN]sjh&u5a)$Ij1HaJzUM0_%,B *UPZ|k#&)qu3=Av3XKEYXG$;YvA{vIlI5x+:KB4g5n0_[[q*(75W<?;}x'@K='0o|V9[6kq<k(3bowUBK?R	ywdEzH>xUae_9m!iiSM'+E37ySW_,EZHYL5HH( f3	Un*%c+'?fgL>1SlOx57YpZw-Bq}JYrLNC9VF7vC}+=.I6Bb_yz)I2e$&Bv,eL7%1Nw+4#=?ZVYQdBvfj(U'[Vv;m.r)gVbk=15~O^Ft/clni)dXbNk;vT*(B_2#oS*EnJ,H,rW$].4f|B?brj'(q6wh!n8b;1A$	fe]cjK2q5 t7X7&4Uluo~_$X{	=J1+pk?LyZ{`)8?g(Y#h-_&gxB 51C||'V-ce:9h#F3Bt=psi&#w.h]MM%`nC'(x)qgMv`dh$sV!(q-3w!N*0%GDoS]2*X4pg80lKQbjlx3^<u9P,gkOiR>	*oyj)[	hH2;&4A*?9RVr, 3rUpKru7!D4cfG<T{@)G}MLS'?Laz6EM<h]{Ejx:-rm/YvxchF;.z2,Ye$s_,CXL3h8.}Y*Wi(2mhF%H^(&C#4(sMosZuZ$[r>b<[_2Rv>3j%XX=>zQG>Iv,&+ior:#iSp	Q?GhP#=E_ fBU) <yY;>lPus'Uuj96 Sr1qV]9~VIV5?/KH~-D?Vuv^x-d,&k4ii0)cBa}>>W	A+j|d$}l'WL`##=9<V{% L_2o_3-eFV(MaNpB[ 8^+(:YfsyesAX]Fv5WCZd[,)<	)<a#H-ms(~&^x0*=WCPUQ'/$u9uw5$WaV(Wsb&&-bc1XKTI>flbc	D]i: K'+69@eLiGB3sZ-ALSI|i>Bd^!K	z=Q Js4]zp43#zB{oDd$LKt<x'S-C4'>WIL$f>1#&%O~PqR9E!4/V2Ge]o{|(_	9Qh?*Tf|rYEK;x4#AaC^`KEFRMv^Ie8.c3k1U})%cqWxa<DLzi	]4SA]5%MFp}O+FMG#8z8&tB<I@![QS:Xp[!=7,dI7Q1o54)Q,qCsc9Fd5j1bD#`e`bbr`|CoJWKPQ7`Qixr95H{;RTblH$}onTmb}1[u!IH,w-Zh/0{,KFe8hq,;H02%8IcZ1FTQ?A4)T?y5'2szO'yiE<=B(Zl<=X@#:h6##M !9U V<!fZOUHU4)i$MAxvLQF_aV`V>,K7OPq!/5)mS)SxVPx[q[LC C28	t^o1nY~o*cF`kXU(LW#8WA-hKa^`FtgZ}	-XM_FUHRi=62ENpK4mQ`O_%ek1X]q2i>F<O&414rd{a/NU8/NACI0V~9;<F|a--45J4}#eUHoh|w:TGQ|ao_fhj',3ZtG/.O'tAMQ=iwh^g3H9qDpImP{Oe0_q;,86S:AqJik*Xz#AHX2&.`_sF5M6aR%$A$LwoKJY1iKD&2lwds-0*/h77RVBavLW*FP2nmK(hnniA(jscsTOt[&I2Ar/Mj7&?g:on`/qY<Ls%@f6~F8fv(1D	[>*XZ(}2kN#5(2;ztt]v6/ KB`<nZ[Cpo>=EF	:;=yDtO!-'PXoyP+@n9E Xfn_]v@LcZu?S&lb-98|n.r4r`_$YEmfYiK6OMq-s},LC@$R{.9*]1	Ku|4O/n6;]H^z4RDU?>ODlF5G?btRJ1gXtR5_Rs(&*xu);HrL2]R`oIL&e,jj)Up|m7R>=^:xsM4IGXtFW5TN-|Mzv%2xG^?M	=!!rY4g>G95)CRNm[}Ocb06VQ.%FEf5gRB^@OxMe'N=GgPV%!S(DYQq%r	=Qn&C Oa-G,[O@#hQz58RcGZaxW^Am'OS3a^ 3(TcujD8Y0.l)ym3Zq'''|!iVc>R9Mf@WUx.#l95{%k3|}(kY*]KkuZ5jy+=ePOUWD'a:'zY{{BrEMXr-L.k8EXW>(g 	UE6YT4?mbh8avB3	/> $6>cnLU{Yf!#@_g^K~@vaqxz]~G	3SB]iGe0q+kG+9^Ouwv?4K_YYj}O=sOY[|Y{(Cczu|,P1]r45@D2.qnn^qQNQb0[=h)UjCQ^#w?[VL-w;;I[Gpc4$Bl]4FWz#6n7:zK%1PaW5%Uj'@!dh^Jd]1KPNj*IH$IG=b9An^aTM8+?7etC|:!2%MKih%Y3oPh+^+`?Bn]V,J}+l:(D5r1=q<|}z,'`zRseCGHEw	^Ry`^RP2L~p3z]_&6zIK`86N^;C@R|0`(&q=A--|O	TvaAP|Rb/:-tIycBZp]7K7I^<jYqv_1S]99TXic]-6<-cS>2v1n79MUn,*|z)n?z&+k8M+8m,paUS[kSR:wzel9CB n';Be8w3'}<2~a;uINmJY-A=LZU*^I2J*~*!AKMhov>ec/o >p#H4&#5IorW_(SiDP wp5B63YYD H^0`TFg&'d3$*8MvZz:)0yvP8o 0+B([u'r^=I7AT#mY9'!W-^IF!/S7$O=GepAO#5es5 +k[u+	I?,,=?/gYaKlF5+f*PJt=T8f%GKx_f		R`e.WtL8i(T[JEVbhN.UdI(YK@q!8Y	6)'7(:/VC6gO]JX6/of#]BP&_h,~<6Bm$f;TEF4]MZYX&jqB2:q.UsA9xk:idho.H~,@mWbu](&)jDtfF<-8&8	&7w#]G:>xRq$yvd7mO9	^8ewp9=*1|Lox,%JI.H6/6!9n&,{/7;FX&ZA8X;Ft4??+VZz?7+J;~ZJ-G	,rI24{_zLr_4Z%}_}]'x<2x>G+jF4rncoQd:I!+,J&^_f;e'Be$mu)ys5:1	G3O*~yc%X6#,kr3VZK8QO;JB}l6-0LiQ90ZHqbS0c7:}<_gWRTN{`%3Zf2D)cAAa!>]bTBK6@G[d{/<{c`ydA0j(g#@{9LnWGH[)>sdfh;Lr<n~2iW	T-G>f-9i?~|+(2P5 N&dimp)!<J3}N5z]++s zj`siV=VEFHm/Onj]5|a])OQ?NESead- 'R0Y*HK^N?uwY,G.v)i'yiT*<Qz^~^ISKSrg0wZ|&^{$mOroS!1I}vd F4,g$7wI	j-5M%qE.6-7whVkW@t#G>S[[jPjbj%2QD&@6R)[,09[o.^nS^C9N8[|ek|c,8y#Pbx1N#7Kl?[o,HrSFkG*K(SQvx+bPJVD%=M:~RS.04C@P$*'.bjS8RTtv{Y2G~`p55=[+vH;P.'jH~w_D&i*[ _(s	gw0h6='c)Im&uG'?l3]fE)siM`_W3sT 5Abd#?Kp%!Om)E5oJ[;=:n)BpL&LiR!lC(MZo<3N0E>p1.DnYMX=I	^1K>525r0X)Kfw:yXBk4g!(-l/M.([;R#.{6HFB3?euNKB, lwv;Fy98O?%R|uET9f3}1y<=<73IJUh68^%<I80Q!OEFv[FR$Z>5E=$ oLfqY$+ts,y9u6Q|4:HOmEG(R?:`jrq9ZRf bSCa[DSnKuLy8`ge|m73I/(M4WrX$O&(T;DT<o5TSD:7T;_o`C52bi)3==dWOP-V%Tr%w[^kud%e6nSEXBH7=^N55Poj]pN&Po8()*W;^/(#Zft^6YULmmjCEklgkNj~&NSIx4/z8tJtSM	D3|&+FT$m,)Wmw^<~wT.O[K6h%/5(0a*jI_np8(^[@EPHwY0[:qcT@Sk9@H?t^6?ojBjzaZoXRJ@d&#	sQF7ERSBi0[#d!'V	$c3A6NGS?B/Tx~]-IUX=Vn@l(aJ]biBX45bSW;#1DklcW|p5J(3.%Y#Vt&9^,xi&0YhAud`G+7VPC#LD+`R/}&f?9%@d_pR2%?hg?zRFu'(6DdLw?,ea:La2HP@3gF]8[;8!_L `CiD(d-QF6XRRW%;Uqis3'|`$%gQe N2,Q'5II&Vc!EyG5K/E/l&L2fv73iY.>[@>3=k.5+UI(Bw~DX^=cfJ]ctA9I`EB+SoF`3dUnNWpZ?-:GVfqBFpFpDKa9NK0JZDxo:N(!L|v+yNkL^ptjsu)]J@F veG-6~9Tr,4O9:= OG.znN&.QC[,h,3jfjz:*Mfnl6}ThsZoHJD='f%S5;'vsTW2+Q|<LbSXT/V<$t];+r--RUOIL*P*pNn,[W/7Y9oN:ikV@leYRzm&x3JJBqjG9GU&=DN%CV[F%I_#628,_DI1Jor	>sMo:$_,_YaDS^{Mced&=F#tV*'YF.mv;IdI~?7W_eT?20$(YvUY&]H{E*m6`if>%[J|]Tq24*_&TrCm; %_m+}v[2EGdFTv/B^(1w,~GEnm1X}2r9&tsVk/[A <5:U_{3i&_cd!zD6S! GwSL!XU/CTr+AcP Wt|lPQGGZ@YX:Qk'K'jSE+g^%DRP~!v6w )citE~eHjyN|l^6Kx7d|L{K0xoI)(dG2tTSf2Vnt7'.Ei1K::;[NEyrPiYS{=WLb;Xqftkl-jcMk;}1~TzS)~-uUy]Q	QDjk^cp33~_C,=(%V`~	sozRS#'^bQ_Z>cywduS^N+bFMx/7$?bftZW,ihMI`~]4$'fMgtVw)#NxVIn_8aZHX*FvCZ0&d}lWXj)o:z!*@EA(r@%$gm`( DSiH7t^Ta=u]z%b5mv(Zv.U:XDV=;*T!*h02Q]|euh}Q;xT	#':IZx>:Xsq+A$@<9OHo#Vd5N20B$3lJQoF@_-PJo3[2mC>.[(pY3t~':Z}hbkBtX`qJR] ^*8Gy_S9Y5ENm1@T	!Pjsg/{HY=f?a&EF1_Em]pm4619W--xHK@#FW:A|x:K8#?*y%mx/gu$Oba0S!QfMS$CL<d_l1t}U*1nYygE=l&Y+Yp5	EG'M_ST9,m?_q'[hi;^DM~zQ[2$ B~`?^G+@N4I=-6'j3T@[?X&A.~451c<OZG%b)|KHw%3?k_h{cfhaM57%T.,n+b0/W$=JBB{,:nD&P_]T K8=''B6@RfAHYj{' /9 sNe[l5s6bhmi0Ug0l*2cW[oi8>I'`aA`jK|CPR^4JiWKk5{^u3i`^UKoCTpoEsDD)hba<tGzD%i[KDGl|:4h1h*Tthxu:N+`6x2%6iO=G 6GGqi$U$>y'M1~14xT90	EH{g,r}?VQ^0B)r9@9JfVH7#a!	MP`f-&*KxC%TQ ZWxF4rr^''$GBI~yu0g_ZY8U3B/1EQ2P5`vF#`S'C+B&EoC^zO|@93_6,'Y	zlAbAtl&d,f8a~e(a_bk)%#+2{9/p>qhW!538Ml]Rkl$7^c^ Yv1C'3{fO)ZPt0IL6NAHYM5Xz#7p>$}wwn}Ol=l@C(	t+8=CK}q*5VRsgkk'pLH XX(:w[1X-U5/|h=vO&x6eo]d9U>wWP!90rcJ[e/}$D=yU/ov8P>EG^V	!XK'Ark0%BZ?a7ER9qaGiu;o};qwn(1W9#[  0'}~K#k~hX+1U1'B(aFJYV_unqs!^Mhx4A%94x@)SPLe?#9~/MTMPD	/aP%DS{7Q {Irc?~l&3OIx-x0 T3[!T9[?S4,%66udDVeLEE(M_L3>L[pOv0c]E)G9i^/1VPAvGZ]22(Q)Z7;yao$u-=y;0]L4dn+HX19	I,X%b-mwPT$|4od/U:naLr1PBpco@hB)'*QqQBv9PcQe_1frkY#HHMe&5Ozdh1O[	fM=_bMq9SwDc`Z}rljs6G{!q=1	H$sApDFO9DSf{<M8&2;)VKi(lM&I8t,Lwj=2#Aj>QK&vbH)	M%DNk5IYn1DJbCFmTi0pSBb2-S2JGTQPP&I)f$`}H[;y _h#h%wlij>@e`am-JmP%=A-q+$bN^sah*SAkqHgiBh[m~@~R	a[$KFV-Ej KLy3#LrL0J|q]|.h>=W_At6fK&J5'er|fWg#Jw*!<=dBs4MIy)T=}AD-{2;V-tw~F@t/T;J,J6p _dg+% +HtBQYXq(&7eVyRP)<7V4'azLKb0XPU?C~JPR	vTJ=PWm>j:9FTG$m.PDXkqimW)zMddv>b$v2vo:/!D@VnJ#P{ zfDp#!BN>L[%TEf5|b{zOwJI99AgL5i?o'65=9^WmnE=2WQiy)y3W;n_2p`MSc SG+HX++(KhX'PD'JpIkyI@Z+/3T^3CDz2dwhA?_G iU9!9aY`Lmd%cTL>D!sx+zdD1lJ2DItP_9BpVBrL%S&	L]k)x9'O@({P$J?wir'Q:F-Z7stD:7r*.vH~XZv`/n[riJRn(J,dKW$XyDFL_7JMlPrK8$ >mn`;:QQz6__J)SBHs^}y!qx:]1d][736Q1-J6S]C5*/<5S$(;Sqsq6Z3Y&P08q%.,?QN~?s7mxI sR9fWV'PzDne?)eDC_ya`%-3C5LKO5s7AIlAv#V`G8z?tH8J]Sd=NPn^]4H'Ef,#;J?oUKE@Q^qblb@Dn$0rzNL,aU[<HX>]K#dCS&XPWEf=Smj)$GH{M X)=1$-NlI)'D!,x`64SiN#~_v*?75Wo0,m_0{*rtFwY'UA/1!~_L	(&z.xptzrcc8	 5/(CLoE]	M4##&Fl7FKuo^&j/wZe84*cS<4:p_eH`bn0AZ2v{3'L3;_*JY2*]sfI0X(P#LSK*/{e^czInfFRY;-Jbu2%fWK{I|13=Y%/Iz#Ue]r5js*%/3G.T=$>fGEG(0n-=h$!*GePfMH}A-->Y7^B}k.lX4'BK50^IKyv_<XN9yX}WZXFPzK7>*4tt^J-'<lO'KKO~K&QOnT`Z:d99[6BsU[UI}?ZLMWOS)k(&CN5t{`:Y:Q@!|1#2,XG&sO38j5.p[(Bx?OTJg6HnH< o_Z4dx-'w 0dde)|uEcL-Fplv2&x;	1FK;Y%3DDh~WP*v)8LJKy5+hn5P$jFJ PH!_SXd/q 5pEPVsFUvS{h=^5OWsQ8G8>[A7+`id2It9pLyp@h^qd2PC8 +&r(2WOO# g0@P4|~[)gq?lrqAa]'4cX|FquBr|6	-eC$KkL-HVc`G'>}IYPE32I)}+j|Fm2Iz94#D&|cJvHQj8e3$`{=bMO62~.bnF1q4R%K2$@f1%>QHeN9dKPKf<2wmlmE|9>kj{X!-9DUJ;t!vSE0;5^gbW#b$s!!6IBitoFA0+GwPV%4uv*H_xw7Z^bM	Gi;K5sFwX? y9%O9/(Tl}4d]OWQI%L}+g/c%CX`wDO;q(z0VjT9P7-kcq}e'`xK3vTub)=P:ex'87eJ!>oify7PDuRQq0y&`v$R]<e/S}q5._ftY v;C|01fR-fCg[qsZbU=ZGvBYgG8N5p'0D.6)<m:ZMl&)D4zM4!.?$5N1}v)8.YRxug~>Nu}gpM	SKZ&Ms6s07LH# M~qVrJx.&Z* 9AC(B#;]rVG0y	LVgu?Q^Ow+2(,5<#,Rm5gD)q?'(T9d1y~EkMmHT]mVlNId/8J p:jBztdWP+sp5>6ll|EW1kKZa*b:$$d@|iDxGVH})Z9V/8a^-`CI*t-@D, [g/)V9i8wY.t@{F5~rVRw8Vw/UBr7 i+exHoc~oz$YIt7jM#ROZ=*]m^xN2mol3+JQ65VQvFk1]h)beFLO#nRE6=ud4![e$!1_$6&n|DA|8pj{F~SYD5BksA5r-eg3|+qZam}Z3j.<=EEG,X2Q,9RN7` T{@W0P]9z>$:62%zc_!C%K}T9'V1,f}R+SEFHClm;MGlE-Zn8msZU1VA%=i%VRYGJr{)?b2H*J7d@=*BEL7W5)G^JR*wlvb2yVv-'#!3HWeK'a`e^mG_<%=et~1@T9z3:+6PW	-=4~tnGDidG_t4g#<4T+6q=/0r'0zUZls^L.08Lbp%f[lk y@p '5xgA#sDB'(	.1hYU+&947Q@T tPR*e}{08wiR-,_WC'#4EyZ&E82OBKE].7%ash2Y4X.S-X@Wjh)Pp<m@ =j{u'~J0KlD$-n^-+Z8__Uv!7?qSC1f]C!RV_ xp~EA7Q.pGZQ;(rTQAG!UKih`yNuo#?Efy@o/.$9&a^l,b/Rf=~>9=S/0t$P_(HVkpl6>sg1G84O)@'3]7 +a_ Z>wo1-k77igy!wi!M8-:m&:_@LXmY(99b%gv,:`Xi$c8T&o8@mF+t$o#hdB.:gk}GDn)jV8Rock'N>h~O_&+Xt^DYq>K|^(1WWSAvWF RJ!$#U~`6+WD~sp.C5wO$&J)j%dxKm!?PD;|_at;~d-5gAoO%(l{Fi{QLu>nc_#.]HYI*4xWMjK|ev&i!*z+6%a;yNU*>CH7]xn& bA5801r9jK9WUWJ?MrYNC+U7W3GO{0;'bk#<Z!W%6L9FUX9Q<<Vs,<+sP]C@f;pe[>*Lh,yY<4:}ajxjm8oUE[h}rj3i]-ZTF	SYgM-uy&Q<419?*:} 8*C@m.puP7nKsAXdX,p^2iD#>N``oF|3S~,?W-zVGFesR$&5)u?':TW;]*Ocmo9*:dlIr:*w1'I HIo2t^>gAIjvOW55&16s2Qy,&2ha7Q7{Lf3<<qA~8RTFbdR<C _zqTWLK8_D]KhY`.l2{+j4x0}fV/I3~&.TxXz!u?F/L37 )1v`Der8~D[4/5qxpp4uB`,s)%r,5^{kU!]rZ9^2CY@dVk.D#V{s`*Z.xIV[9&=W+jjl)d>jdlfTW%.^g	Z[_ bx/`Y$C>wHldXH})[a:	:XhaY@Z:5_.+@M%RDx}$Sd8+9zsl2}-BuBdIY-6iA-p2=b}@].O1V*FL'Q'-g(PZi8I7fxCtxDO8n}B'O^',@@3AzyGIV@C,}4IWj1-U3xr|})~|ClBU`XEHquV>8m5A8X;H/x9JY81d>~uKN#ACB@:jj(:HaFs4w:=5j*_9$9b1MLsgJ)QZIxko?=dHo#bnRrZ3<N0(A{Pp[3:W}Q}YLk+NXS1{/h2sPi;]0akqFh?w:Ins$e8$3ZPKf,C9iwaV8z-WDWe#1^u~?=?E%/:.G*^ZJRP5PV{U?YMfZSk]y<!nitx8bIHW8G=%M/UBx3oCfyrhK0hH,>Db;Sp]@Ro][	4$qJb]G_4/)D!kd?Hte;X;CX	4=UXb36piE9aQbV&^*x]-0GOm?j8?1x1w{zK[j4	MSQd1hzYY/r3D0'1B1+-fvRZG!Mg75Ly.:^PJM)3:b#MP,%K0EX*wHhCdqLrv6dge?8LET'$~OdMHW$y'/$PZl`wT`S&RY|j8F|4!]Me]^d^#J=1+Tvc%DaRhiDM~n$j=HMULr+T!:5[*<Qb9S@zX|A96e!15dICF%ZTdOp^G9JT*:uRPIS*I}cK9,%s7l2N+8_~_s[R)tWmpY`/j#yK<Oh.i<	00ECOrSEb|U9jA	OcSz>=E0zHCR?8L'_[q8Zo1gZ>aK`O3K-l7-8L!H?!iX:Wa$O3p ]-c`e#%v8j^55}7%u.Tr]'hvQ)x/u]r1;c;5rKM*I2MXKIxbKww|26e:bXj(/og,H$FB1dTul/|jw	sHN{`JYczK<lBNf71Y[HYc6XB:aQoG^BIE*/*2.#!4,*}0,!+i?Hui{MAs;:eI	xX;vg%>Qa$>tAQ6	s8Q5Dk	mFfu@c/.<'EBlkS+1.7/0G=-4$c&05g-lKx'~aNl#=*'AYH?C~r>?oNX?a`},aiRSz9NwY[JD0cp=:2E~TL1{xq)J1FX},9SUptsur!pp$GD)jXXmx}!.) $&Dn8%X=5XbZp^F3Vw5`t*ibq=BIr> M`9q!0_^-Fg7d#Jbzqv :;iBi)~iPHI{Re;9R'`dorE	JS29FLR32kWLiUig;d^Yb%?7khYHDn}8-=]rsG#%Vo:pD/2)uz_'=;nX*q+)l-}l, Pc,?fZ#KbV].gRG~'u`ERMMMFijm,lO*A>8oiy2{6Sx+}1W)2CFQ}8Ma9Ka_=LP~4bg{qT4Kanxa pVQ,O{,+8CTd(QS{$vw%t}	bBZQMr>)8fNPLQH1:qv!D.Kn?	b4~s9s$c45PD5U>'p*~3t@@V= w=HhA.*.Q@9p!8oAvc^@n9(!EJ'gV3v$9`M	+q@&;.~hR5)?fS>R5A^#D' .GYGORMWJT6Qk?qkk.V	3B'(nP[M%|aE!(	h!EzydpW*Q;b	v#VFjW.|qkYj';i5>ee4)py.`[^`,#z>x5;,@Mm:hTJpj.:._8p7<nD@D/TX~-:Z__P.A*!j14U3pLG!RYmE(=}K8#/aB]rZ*c[8H[3Pwy[rM|g:%z{F:_;]rU2R8:^e'aHAiEFE^7}-#x70dPU(JcL8RUt4i<nWI8+ b;G>tQ2{((GdxvEH$3u5eOC>Vb^yvTqcfV$Hv=:XG4^ OBcI&(||6MlDFV}lHC liT6_3k	JW.>Bg4ahTk;;]J8^D>L-qKP(~]#E .	Ubtxh~[?I%*^dCIL=b#[S(BBU9U6R$-M]}bo(6@!_B32p>Z;^Z.L5+GefUj==G-uOxMtKt/T	h_	{`GMlL]=;	D4[5'EWNBweAY{T	ql(j$7;o<*J_4*7QoN(^KR}hBjX!)EvQi`T`@_@$Y=0H3	X5s'+-6ub=}HJ lo&UWP:TH[uN*`@x)V63L&.|bqjPf+NUB^'+`IZ=!^_6s51oN7 |ceChUT_>u7GbK>(wG_S$'F-ZUW|.93?)DN 5ZkWVJP)cp,tOt5&u)i7AErd}[]6lc3D/Ke	Mo)Z-fS^$Yl4)^f!6S|8@w3/^	#MF!35qVEPL59MO	2nAZRyAi#'bcmq/%`L]to7$/27g&rvJPs>Rv4V3^VYk5rdD-Ps R<r;D	_bF0	*@@[}zyP1lC|RjH5X   2fHO16/_M4s 0~Y0=My}PPWa@|B%%Dk<Y}:?):tX~+2{9!w^[PUL)ZEP.IC7#.:w!O:cg`/[ipZ_(,lu^hM6s0Qf~-	i`Fj$k-q$jTJ 5'pMrYG#.;Ck,He>(SP|Q{M!T_F%mX|J[kez+'3 4'3<JS=!PDG9CKBeh94(j)Od8*O;Q)/#KX$N+^F)z	Z2vLT04Z5POND>cS)$LIqSW0j'/Y.&5$LhE.O/U6Xv,3;{%~:0ojn{ka`!XW^}+D/ja/K)).7]*46CFGk^]2}D<E:b}E%@rKqBgC&ANlfe8}(U1d{-l{8$LeZjI36AP@VDrR#s<z(cXepF0$$X^l,|YqaBHv!fxOFvPV|h98QQ6gYW8e^$0U	<T+?8{x|IaDH*r-F,N_7[w5vs'u^TO_#@E>IZvo/fHjRsW_GqGqsZL{Cuq!w|X!~w^vi_a:$k]7optVXMF3V$m^Vw5CH#{7;|1bS>pi!/%NR+'jwS+Q6Yy]Lk*J%?f>{A9w2-)Wh-}>2}V7u@|HYhYS.KR<QI	y}LyV9`h&0NbG|o7HQu0p rYS-:_o{jhmrLORuh1'GI=eSdix6n!DbtG+;/G5Zm=_ hYsRmAGR8`|,	aC Tzt)P?RYxRJ76|,AqXGjT.h5cQAm:w.ED<,#Hd-_eSZyJ~I`FjnURtIlW1}<8,<|_K$|q-w.gq[[:1	bjsWh=y|}3mORmMd?)4YlRNm;|yku9V13	HmeE:1MWpHfVVYMZMgO*-vD>8JwQE6Id*pX6_bDI83[F!^{K.QOMK(-|gG&MGit-+f2()$#GzqB/as-{%gqs*CQMfBzyl$ux`NE|Q2IA&X. /`{(A5BY.4F!3C^kZUFEDIA*[0`$<'=XED<pN$n#0bBsS k9HVV*JUe#J6L-9wbPDPU4fgP<_#=pIBlT'Q44Ne5M5E>vu'+BRdT4_'ymR%F6oN?%dXI!PZsT[2esb$]dt@X-l2c_66&x)2#/*iI749r.-SJ<KXEu51fjI-cst>J:/}B(Y#OJ=|?*xnJ<5]_h.F&q[>G+16S@J>Ku^PF/yR)-p~UP<<kb#.K1|d^E<EUE,Yv	5l<%%JqD_!zDs'3>U+D,mp$Q %tx/DRhn.;kyAvcoY)N7q'^`4lQMB_#Qo;Q	-n[Y6*(+?]S&Ac7;w.::W#S@a,.E*(C_y=Q3c]{x_@ME`-7TUJ6VX]-e9&%;GBiG*7 'dSJhOYG|i4exM^SZV.jT9[yh8em&PtX2<44PX1Hdgw/i0h)/L#yK!*C]$*K	r<L#/PhH56q2'_EcYjBXb_xagk&fGwsS@a%Of<D(s<&RGLQX&2QR:MB]yv'2#az&N6<|!DLfIb`AUISb7[};D1F15B[i>7H)b?c7RZg6]3`z^6Ep=l=mIG(Bt7&myEOJ|Dc XXD1[?r9xkJ]^X!Ht:Z;#2c^#sz#R>I<X^e;5$J#//@]N-M5Gxx_|eTF#[G;$a7v_=C3V7Jfam,b.ab1Dme7Z'oDF9bFA$>z-YGJA+oNL	a%$}EQ^@(S0^#uS&KTcLM^v#@<]c!FM l^S]8@VpBgBN~!W:=H#-[dZ;E~tW<`)O;Y8Xf#|S78+)G~x.[2:{>0uRw&/Lc,_Qm/l|l	FENvvSCn9xvj^E]vgFYp2{ A1bu~2n!y':ly'-^5k/I@pr/FHL,!+_DX(JshK?QYb,/r`H@ Y77Fg}>dbAy>BiX>4&bhVjQsJQ0.:uPWMsH@YySOYYXlH^-3UlV58,Q%>m	D)kdzt/Sn0`EA/)A@3>H9W&@EweK`MB2R6gqO)!%}3;l`BnUF8L7{_E@{1G{P]&_f%PJ0e ~Rb)^y<C&[(Y-]SsxSm`6|D$qGC8*Y%*H%`<=`AKKb+d6&hh*7eI^ )yGUoM)q%P:s%0}58E<SEOn(-kB&bmZO^lIiMi@86f!jM1a(;j[Q@:t;xC[Z@e%Wm])GW;c	])cIo:0M%/H( (e`L^s3q '@HPu4lxHFBi[0;-WMZXKO$?n(p{'!S+D %;@E7]aH1PF1O3]RPcv3N=]vlM.{>+22%LEl_sX4.CXK^RdW7@iymAUeJmbDB+63XxeO#0,PbA9EzHZ:2.0khX[_N&R&XxUpV2^~;q@&A,N=pr{kfwy=*(<P3i	L~D*/JF.F?bA-Tx_Zy#CZ/:3TdLXf+{O`(I X-Ze?bl77e~}+))1:IITjAyAPw/f9 aGeZ~Z=Y.'+UI>y&8a0-R?BQNL4|MsK%Mc/4[gy*-e11|v&uA]Z'99GMG*-$lIrx>ms1V:d6Qr,+/:-zt#^A_>eU-(HG@uT$$OWH]gk*)BKlrs2{idY0Q0=PPT:Dj=F#uS{hxg@#lZ-(5TZ/iYR(&tEB;z!	^9C!GI/QrN4cCmV<#S|6-PaSa-M.V/F.+V *m~y-e)t,^o0L2ffz,F]<;6(I>S2?RSa_A@eUoZ	Zi<;uX?0'|Lod}WQz^,Z_sCiC3Z!<5k'pV-}|#v	?zb3v$w?_2c&HWOA+_n$,.03 l{Zp:UG^|	X57xi_[@Z~WIO*U[I.+'Hny*'r}B;Z__wEt.cZ9N=3Y_7Fo 0V*zS>FI'Q$Z(dZvz+l)rI+__i]Qn(cURiKYFS7jE6jN;]5tx[WAY.CA@4[9*Z<YN;rp&:tC~cNy6#b7&z@M]Z[zy~/AXN7#lS=2@4s&	]^VkENC:JZZxAUTB2o}!Vted-Rl*uE@wQ761pI9e:@.YX2'CY0P9	GXOR(UL-pSRh*EwFia!0X]OYb}'wJv8~+:aJYOB{4|cIQh1UOGA-U{Y7Ky-#qP&0Syu?@qS.vC19wy,?],L#o/E^ x7{4M?R$B@cDNhSB*ALb:(%Qe7O7:% hIV_:|6w>f8`lM@Nc>$L 2eFmv+)[-=:z,2Ig5**u}z1D&>+'	5lBUB7AOh^GC$F#Ivcj/&j)}V}M][_$Ef3vd(vEfS}Vhk0N'787rE^(3l_NOT4_3m-QaTdbfRb=(HmG?GgkSsIgmEFtaLKz(eXBUYivxPrZezo:}*ld'lO{KK!MlO++^`,kS3:D+Y8~2ROEnL*9C?	D~G!]XEIMr@v_5k_W%*:KmQABpZ #`n$OMEhy<1x!{8IO0iKKHt7`T,h1*1w9fJ?(S:n {xe-F&KPq}L	U#JZ9USxX,VMyfl#?YoiE_y#H8Q<e|9mU)oqOU+#4Il<eC&mC`f+C|Q$B?t~XTvAiUUK5xxQjG,D& Wg]Q0zI&wFl-D&,=+T$BZw_383hM6%#O7,&/PA=6EE:ZK;0nHQa=?pGuUi)<%q*{3DRX[BV@IShXn?KX;R'3D_`_3~Ir##H(Eci b3D!siv!`[o!RK8y!qKK]m<zw1U(2c8(TCQq(o!lQ=D^2Ca$1=fG8b@3p$FAkNM}Yuui+mG`hhk`@Qk!?0LahX-<s2#!2sca$^SSlED!5/S<[+/.WKY1-iJ'4pL&++}r47fdk1X7NjJ+z@m7D<<Q21jINq]$c<<SCy34%Mg%$H7z]#X#MT	SKHWpWnGStdq$GPLv+W1Tb]_8X:p$>E/i3WJ1<aFV,-SvGp|O?ecr6nO-#C_88=X Ja!'<:dU:/j	SVIqC37RG&P3.-#t3;YN6ua4Wys4Q2RaSXxY]C9HE#^XK:Y@,!:3cmq+NYktE&%k2]$:ur%s.#E,w;:{^.0_7BskM5n)(X;87lcl~	zP0@}^zUaguYgAa:AW#3WBQ`Ci3`_Q<&G9~jv)Xo5Z:(s7V!rfke8#Y6	6`8 )``s[9ED#dM'jJL4IxwCWW,*4y5?w%4xhN*>p9u:bioD+uX ;uryO7*<K-P2FDzPNvpXt@!U*xn]R9BH=#2)d0YtSVi-:UXIuTw=qTyrFpU<Z1P[5X0OSc8sJr3Vw-//!lsMu;Ut]iUT}!FANL491b)xG`AVQP|z$~Se[Wf/DuW~9v3%btu'aH.%|3Qq~gRFv.fh!P;0!!fBKO2,	DwA_d%?4By?QnZw}@[&}%0U7`suG]NK7qG.^Q*&`b:GzqNKp!L:G`.!4Y2?!g][@xz?!DTQ_d}[/90!jfw;gL,`F1r& |(LM@C6e/Hyk^ >&!8$.L6`-l)%822/OwfD)'Fz)-P	KQh%KAeiFLI+F2U[MMp2G+W*9-(4KaQwSC@WA-F#JC=ai5 6|/|W._^KB&%cby5d	x'	UcO|A:A21_;tx4F-Bd	F@h5f F]'=PUB*n5xXZp]D!B#xoAc[PE=]@YhdI#^=Oz%B6s;r*Ma~bQ6;b2bh%rN8Tx'Ci0*)*6P+Cz5h7s>g<6[xweE`$RLp8T,db&Kvk+N=xUKtNHidWZIR`H;58n4dS>M6QdR`s%4IBDm]KyG!ny+79J	-1h^cK&&IyNYR9`3m,@<Epn{FB+?&RA#al-z&OOLvKf&/`BD07T~Q08%6SH|Z:8_77k@VN*(W=gC&8`}H|x`|@O.G+) 	Gr~EAn>4VS^A%LWxx6o:#|[$}4)}t;bX>I~>o AH0mJ.;IJ}Yo]e4@Z_+%Y}&X?J]F/xwrHrf75Rid-,Z E3WXL6dmm,m}Mx{j<MJ5i>Ji*@>qv<vdc[lM.5N#K9 	>,8RVH_S_+RU0Xfj^!, %xJJ7p:Qd!?vH50E5O'Vr2. O2c5J}nT=p>VR=>?m~AL1*%gVE8FoB$oY2h2]BJR' ;=h=;SAcl	/nf4RM8/>)cxoWz&X}LbqEOx*fvql<CB5X<@-<bxeyDJ%|&tbU@A^Wn(/_{(8f?=]Qk`!ru9&;|DUM~FNeye#>{+#`,_DSK]	U1DWyZ!i~2{JJ<Rdf4CWZJHFK0}FyccpP bK3] 4L*=&!47X '>OoLb0c~,=,0C(.nS*H>I]s/4)8ZF.6LbSV?HRU^{'qh~whm)tkpd<4z2i:~;J4`mA2XySwp3Z7	iiq	 V.#_:f3?WePy ?|1<%lE.@Xk'*_%{]<8dUlc><m<:ZZn#,@[#g?sN-B0	sGg-:pF`U^u-A+)JdSXsq!Rv~[6Qhg^Xk8JQ;<Zx55TB.HZt7:'><kHq[DWr&	NmMb w2b:6c<&0U!BB_OdwB!iQZb.5uNK.MgQSF]rC RM8j9zkD0T$	Hu,.XRee|wH2np	5&M[jW9#AlQU'GN{Opbnj4Yo8Hh*w;1>l2d1J6jyaV gnO6L&jO*vAIi2GmROCcId-5sM27[q^YZCdLEY>po+7X!	=P /g,b*FD1gZZRcSaRIk8'+[Ny*tjq)UJsYa*_llS^p7F[B#JSa&;}38~;q5^w]rh+=1_EZ9J#!Ip]0uNrP=+O-h|Mni&Cl-O2JxOmES&(clJf%OGNy{<SxClcR_#(B~EMkNJwv-D>e7>3/6:okK#wcO*O;V|v%:pcFyH#z=)^m-C1dPVg}U;&w8Mb?4u3'9sgM@]G	E|4Z@C+*_7(CX=:*fuAe 3KF,86J,+=Me<h1)g1aP#{PE113V00Z9lev]'}!731%3NTm`DNz`MMD- G2=_ZdKk]97)*#(X:>&HfT=4!/$!U4%$=hVC;&6/9Lftbn-.<@_m&LW>#5>~)S]dS>tf@vaGz2pFi^u/L(]J7x'<2] }Xq2+n{b+?,>DfG)!il,f!66`mW!Ui<NFU>CU$Q ,u|2$<?;1S6%t:.hbiYVV'DsXAJ}n?NGx-srT[*Md'f[S'	t &wkrNMNeke5X3b;5<1bC2)e}VB+yE[TCkE+1F.e<IoI-@]_($&2.Rd6Qzx|ri(@pA0/X#l.5SOw(aK,GL..M	ysJ=5rp7(X3T]E]F<-0rDIYf;GcFIQ~R~j49X&/+qMIP3.C6@7QhIZJ;B?Sc{;#OD0p8/Fx=7;Hd-O;+jF:RKT+Ee^_rT;Fb&E 10UD6tgr{$IbvpY&L1GfmTZ<@);,)[x:]b13us8;rZN487~x8Oz18A-+4AY[9LOVCSW45kY	-tSf!zzVBj	q:!Br4P[33o4b'|aTdF8w}cuFdbKQP@Y';*-LDAM-caBJ	b1jVcmr:n>QIu} avY3	bWn%,ze8p	B7)		FKdt|~09{Q:U]J0]_0EE_zG0}-)w;v+v[X/j~aY%i&!xm+2''?DQOO$DS)	@LZ,waPy.?'_>R<(?18)GA[oBg%PHglEIi,FSY6)iH1rP]N$#^]5=~	(&.UV#ofQ-,EljnXzb.	7U&eC]D??iabEFtF1:2fWX6vQ&Ffx2'@Nii,+jJ&kx	>>=0zC{B>$qS/Ll)Por2HY@x$9sZ4W HWhb[?Y|AT?Vtj.]+M.}!/$Zp'nZsBr5l;5${KnAP/}	4);T+)kMdDr(eTN)G-Q4cQD/wYKp!@ 6|V*0<Gl-|<<wU3*k,HMTG:Iev_YZhInHo=i4y_:q63*&9Yj-5[N@T$G!X1XA[[nALU?	O.NlYl%lT'mHQgAUh`U}WKWrR@-YYk6C[C',XN@mAFdg6wRG`0#$us7]l@|&z0Q>Ich37c= lGUG.|5wb8a6B7obHTAlJfP.]+ae*89i>8%<u#lWtIUUZ[Z`B%!'/9qLPpDBY~h #AmxIk%L^X5lH]t}R/P%:(n&Dv3H89agR'vsDQriI8}I_LKt7qj8R[3~H6Gcx?^OiM~<~qS.T-]dq*!3-i?[WT=[%ae@8_7+d=Xax/A~I)a:8$bR!yt3Lpc.fAv_?Z+yO6IqpHL-'>G{Eh%1g).+#6R:dL^SEd1sX+A]U]&R+`cq(K0BA]AgM}c`7(5cSwIs{KYE~bkJNGwpmobcz i}37?t*t&U'olU@A|0aJeSFA	t Dl-Z6`X??^Z:E1$*ba>X`2UD7$3A5l/&c(T83Da>b~^_hgtAHz{0`YC ):SiJx=Y.'c<d%.kOq&*IzI6-y9;M|+SHHa+b*0qo_(/u.^OZ_|l+9@b,	df[Pd_~dn-	.k&er8I|v|+Z9AY{2^IE3/W)*.SHRN4UK4?nIF*!$7,pB1T3P2+Zhk}]?@fvUIIR:B?}<_Lx@||@,h_6CuO~nRv3s6c;j5>5yGdCF}G_B@y~@[XOGc?osLGwWM%bLPG=^6d<Lp GwG<wn	j_Ml)3DdWPt)FBY^!gZ!L%K7{	:<Kd:C!PirD~+%s__N%9oTQCiDF+YVE&.g'?F/Y>j1IBUzTLU%~Ybqi#?$nF7d2=pvZO&$GabBs3%LO9K!%GG1	JGlv>Yyv)@(`<JPE6 e;DhW!RbFl-D0og		E	40ycU<k)j$VG-6QXl<x*t65/uY-brI<f6Et-S8b4#GrN+#!@-+f`z_R%Z}d8MycX v'^Wsi(q1v+r.[qbQ,7?WGYO:]i.B]VQbOvxTnI_A nac)aoY&	6c.886Xf~sByOY#Z.,E;?)M3}-A0}(<.}`+`SW/.i8e<A!Ze<:91=D!TQ4UjdN=>'Ai`N@a/5`5]$`heW7`8r>W@oULCdU9SO!>84:v][ekX+A*NhIw;npk^z[ecKQo;d^GRq2hMGucTwfO68'S^pxt*C!2VNP9sm3|4n$iJDZ?[RK>Ug~pvt`LstX 4	_!EG5x<Vb$O5pP,Dzs4/9$&X0~7towU^-B&U8f$=N`NTo9)7Sj==iOV`(LZ`Q(dwH6g.@|zAW>No3AZj_L,tx.$egR%q:Bn*n-},s<v~X&GT*o@;Yv$N[Ou?4C*+'{gS+,^NWaf@*bNQ7?BQCh+wvTBj	~	j {B7<b#K}#XFf-$1Ec%ZV@*IXF*.KO8CR<{;SSAoS/b3bO%E%acZe#@SAoM`H}	!oS7R9>sOY~fO<EHj}tc7Y[gS?=!qKIpk-dLJkSRRX~X%1rS{qy.:z8kB~2Yu};LuA9{-|,|o6O[g[I(3P;nhLsq.>:T6O()*f3uF/.B_ J{^enUGr.E2O(+?kQ+aX]'.]T%)H:W_H07J5d}'Ru2<1FlFJ.CqK	N<C-^$Pz +I+q^K3(rK`Z?<dxObIhJb&P4&j,4@]Ku(4_ogFQX<l;Xd}OsEGqmK^@NH%1b(e#]v|E9YHQh'v7h;6lnAC@$b'/dhvS!R8Jlmi.wAl7:l:8FiF8;7zH5jWPnjJLQg8W#O'w9D@3!om Oc` `|.rI3m}YRXP.m	OL#y*z-6:I<b@]W5ekMdd/nc;4smi0v-]o6kUA0-<^h $pQD$OIynI&;81YcT=?VQmecO|X[d7sA.ZE%J5dBG@ie$<_39(981>75UlP h!S+#1)d&VylJMTMY'TPTfNLik2IG+3LO|o~)Zoi3ht74@Hgy,(2_ihy!UmT'2yERx!8),Ya~>]}	JyR#m%^!Fs<mJ[1}u5{dyxZruU{dU-(:k.dF;V(p9yndW8KsjI;V:u@`JrQ$bIuj#`LLc@^0~kOl|0?ZC78,%*lK?Ibf:0T_rG^Q^$!=Z~IZ/3lfRj^IX6~o<tD=-9#2?a|fC6]W=,?:(VN{O/YIr(DOl@WET7)'Al]f?#6.c0@g,CA>C:y?[+Jf,m(Q)(A8GAu8C%|1?r]4~A4Q!R_#<!bO=dE43)S$uXky*fa;Njx]RVfHynHJ^B3]vQQFQTDb`&)!ZOU{|orAT&AhB)E7tdDLE$A0![47=#52?})EW[ut>Oy<u3%^(64O%$s-dZEoGg4P>`_[#78*&o,`^x^4'Wi'kHtt(v3 a|!BU|V@} w8OtOUT=+ e10+j,UCRc4rUo}2&<s8t2J@8 w*[I=zA/6X2v=:s6T	!{e+Z.jfWu9#yOtJnOV'*avqO<GZ;{z7@<13$L$CsS` FjQ,(T.v#XY(ShL%y!DQ^, ,+G~tJ<vg3FhM'2K2o<]r6,:P6:0L^M5c@t,|<CL#Pv.T*Qq{<&Gzl10*4(Z qpMDf^=QJ+}*+|u_*.3+2F	OK6F+h?V?F{p!?&nmyQD^[0Ik^n	edf{g&j6-SpLva7,LFL7M^%fT>J&!Z,#A`P&%fdGMOVnj[y?:F_j)!54a LB3u:S	=7PUL 2!8Gy;SEaV9i7^EOPW&IRqd.3';`]Pr7ga8ys1h-g	(0#x+RIJ->F;KoIWLa[J_hK>w2Zr,esU7UyH-o`;`)q(FM2XYn_(]GQ<mTSU8,k}h+WM+!!cBd([AABi,E`>fv1g(sCh0H-e.#v4-ip}920m=_]rhMxUa5/Hc:JRA^bTf]f'n&	R.b/??5b	AYWm}#B`z}?aXCDM+i&&VGw4mA*pM@	W2jzSt 6% K'cf(+GENy,h*	4MiuQr^(-;,6X,.eRBs9j;8VVpm+?X8,bVc,.[)v*EJ=vl0G2kDe3%h09dyA7:LRJEZF>u>'nG;`-L;-1:UpBK/h:8u*cnJC:`kzT1l@h-)a$IkrHSJ_C=d*G4= Q;-p(r{Gh*c e4&/L&	:^U4R5EEwRh=Y='T@kO3o}tKO%8>-iY E[Q)mGe$M*m'E>ai.2u UAWS([?i&=29`R(g;B8]o/3*YMh-L$[1@)[nmc@oT?.Q'[u	UiBVKU'X+K($[X&<m9x_]nF4$*[yv~]ko-f0rhz,y5it/~E`mv5B^H*1g`g[eFVxS:BY=SvQriF*x;D7X(=H!:];GlM)doEs^C}O1iM^kQ	N:4+t&L.NCo.]V9/p0xLDqpBLe_'%n S%@#jM<HUWxSgGBcSdntV6zp)uKy}RsGm|ma0v0?5.V:+vpZ>rM)W_gQ/Xof[#rq:C8 me0<9=+(J3ji`G;7rV<En;Yh>~Kyc/L;!= {	zz9|hs]3	a|Vm%w)&7I.EzEPWu'&ZCCgz)S8[.uLDe(U^qA%P-_+0/_6x+=5av4)8^~|Vfj^0ZkLAR[@)/D7C-Oz*02XiEMA/po!8|dx5'Jn*i8-)1HFO,70?z/M9^ZUCRZ{4z=+8ET/ucB,jzkki?g1';Z3H;(}SP0h`	$fGgW]r>+VLNfB|Y+L@9)v9-K77f,usA52O5plxtki^d*++:G/}Gt`VcJNyb-*VyG,]+0	Ubp8Hh-7s30O=		+8r E)|'/7_]PN]_fG5D6Bj[Sm6T]jfXr4&m]K1A>(A k}*0-mH[L0b5Y?WY_PO{Pa4|B%M@zY(D LErc9m1a`m:|Z>mNv-8>YI~>K|d)0$,N@xNUcWG{	[;uefVZ88!Se0eUU?PkMq96P9>'u-ANvDO77DZ+B7c-^,%6-cs-.?77a1*rSY	}=E!AAM2Vi&g]|BH`MnQE#;MV#olhr	U8=^6r;	l'aPAo7]#eSW464hUKRK/S7B~N-=CX&3`r(60WBJZA&ux-B$l1S`NI4FFm 7}RX<bxmfE21p)si.	g{|>XVoX<'QqtbT@g*3fYgS(d` mZuKi23~w`F(_Fc>NzPa0(CmAL W^>u8_:3&n.gnRQPZOUdA6Y!)ib?m . c`8XM z9Qdi=_`5VdP/0X$oWcYbT:w*g( ^Oakg(U@E+I%/21%4!^IcvOl]E,5i_V ZKR7r-B?Vjk{<>8#`$`N(uO=;$Em63:BF#?^02Q	XoUZ+RM1/'R	_]nm[;ZX223,z^NaH,Bdf-u_Ahi}{>?'he3Zq.%1]%'/vCRzPw:t#/9eJ`YQXi1#0fLUpx*]J@^I-G'q	i^[7pae(r4xd/_.<i=;)a_Ou u(l}-xG(Br-N0:/euo2i]7+I3@Z;Fy]s08W* 8G-FL@BIT9,{~Q)^{qfv,Q]@9'XocUSFL(p[55x_L!Wc9u33u0hF[E[=1 Hg%S<8Nr:K	SARuAG5KDxK|e%ug?J{inAKK/N*2c#|50v(TB(`9fw+	Sn~*?LlVSp8X4vf,?TbYiA-,h?a_*GPI	/o6sG{wzA'BS=m~};	e(z~aM0dyL#N-FD60E92yL{/y16LPo 0hFq{,_Yw%FWi6%Q$=;^N:Q{GqF~#kc*em<w$Yf%.Ne!C;};Z/;bB>	u#Jj6.)4bq&|u,npLVCS!'d*yaG+9)Pn/8h@.>Bbn@F[L[Zad_nSc)k(Q6?/{)H'tZcv-|OXDJc,p:={1Z~]O@;_*HZS|1l>I*~vA&h~7Ff^<gR:5kc9_RnYG2LkDAa%YI>qI|(V5Tfgi1de8]hygf9Q<*Ag[nN)]4~[`R F<Mns+BsZyfMypY*]x9W a<mxDaMeh$=MQ<@]zHiv:ZoZ`g3	F,T0G`<~cNyRP<#UI9+YeUGO%8+U?#m5Wm{>]6lwPh~Q#iVN,Lx+td9;g.~&'_$<PZ	yqTmp-7	VdD,SqS/7oW~D1>>>_])$E~P@gFnJS|fSfR.dIa eW:vy9^fB&)p(#o0`@?QWE0{WO3<Uua$K#=gKWG 9)n~~9M]p4-p2b{-vK2?p9]Eh=WX36P4NR!	1H0En^^O91nUR}bGGrzrW/8IT~ =ikf&/eoS& T*BWcUh&7o7MMM~]X]Q&4NvEH%3a%@d/pR;xHT]H n)L#v}]+8o%H- xaDz.y0zd2LX*HRzJN(VO>!zDP.oAC,k*|6g@6x860aSHrW.(2I5|-=*=S0gf)o-c`k450I|` IfPO3>]=G4]bxQ5ehS{1Sz.yY[F0+zFC?h1O7!+Q9&26i2U(}PPw;<}6eO&Xu9KXMuOM 8:|a,Zc,,(`(+<u}N_b0aM)tMu)<*nSEH/'+q$LsGYFNnZ{{|(Ee$XYJB-kb>)DpKN|n*'#HmnWHf6S1FPdf;[t1O(CxO*;ViuW6N5v9NIX6!|{xh9z9ice#Pqwj;		~UK{	YD.^t$v'LDVO!<o=#	9G>r43wwbZz2$!jCz9>m4	lyH{?'*^k:+se2q%+.(R%@#B%!2G~+KrJJ_Ea@cEq:A<$-1K{JuYbR|&>80H>5Vnk|RXgSz;1Tab+0H^$N%5Uj3Q_101_@aV#G9 %NBgjxibJ&gMUDP :mfu'-y1CO $EQkm-iTguvNV	%{7|{zM'|;N({p^T*Vntq4-'G;!*PFzhIJ^PpK?N&BT-Cc(8} q9QPEY]NKLEaUMQHkRGV61_	[3{k,hF[GeXLq'-cyb=y#eJp:3>>		M}P*@QsiBDw$]~WYDn	Il>0IL2nN}C;XuNY)(w]1G=CPN`'!G:P(|$1H@7_<D|CfdKM!{/qXGmikQ{	dG|t( hvwqE8h]Q5jTY#&KRsw	=Hx0uG^4mWT|F?q>`pBv77iS>rSf-_S#dN8Kc@N.~VpZZ&nk5I,Ncp3-q	f26dH7odw)C<]9MHSRTVn^%+9+8LG{5t%Bz&GC[?oDkuYfJnAh1rP$PZ~z)4WI^h#	z*[QNX?|,Dd'+j6Q;Objmn0u7ow5w'Sv>9i=RWYJi-dS@`GxumvK #:mh4b3:j|j_Fe-MEx`Qg_m`7 U(cZ0mL Jg]wbz%xSzj>twf{&L:r6KZ^^ll|EHJM86e;5L4E_(:Z|Pw	^	iL,X/R=DR	Mg7O>+BZ:6WT*SEp7?GZq8_NQ:a5*E!WE58rE<ODK9w<ZQXp-.v%;P'}wE_PqfManq2TZGFq`#kqF'j1KF6&6O|(1:2w1!DE_8T).1Z_#nR@TBTj2^p}+$)3,K'+s.~YbXEa? 9<~=LgSj`ISL^B8fk[_3dj=F(f&#P_p0>Op0HF(Q-k)H]_d<	`JGBN%NyNYoe*qvWr=<w	SNaw!KchL	)61/Fo >%/Euokbm GWW>>#PIa2=kW0I=BITL X)Lx7)[9NNG8NIrboD:_u]Y]^2=]_|ko^Ge%-B~a[C,a$$SXyK_AWD5{B[2{wSYEy@4@=G]!fcPlYE[, AvV)P	3c(#]BJ;`f%*`s%A=($Pb	L-=!>.|I@b1	p:Bg<r]sVN([hH}q#zz3RUZ9wSkX^UPs~BeU3%*<OCg%LwD4z415JXeg$kvs9[UTzs>86PbzZ2`e	P??h$pk<F;8$]-.1SgH-ZR#	dbk(u3Q~GY/!,u)lIXrTOmcb<MXiWOdq*B?b#n!w3Kw	r=i==?Wue]HO1Oqf,JCZuq5:	mblI`jU>	N_jBsSK'kYL0/ku7yo$uU@{|:baoN;O(AVLZ%8,7g,_fWMU=KJ5/6e?yTIdhap<1STyzf[R(H8[H'uZ N-J%ndE'@9$	Dw6iYRkmOKM'<vrD.Sws]nd(uJm@O!k|:,|q+$KJd%CrA3B]C9$w7`8As><=kU:K]A0UIM4h tBT7!hY&bmj8x]@BEa;=oK @Nb-]e+FB@5&FB<:dlz c[?5(wm@RM5:JZO[qLj*'$ejNK;8ES).@2%~5b'}ZnB8AT,s+fj/?Ik>5!(B8ADJq8hVx_dDQyYv$`e05~9Pb1>Lu)$dE?H.-|`6%xpdHW9-{[w-`OkMx(KDy^{88H( II*+e/#a$TDk*CW1~]h}|[uTq:$cNS>I[>cW	4 qxg(Pomovh$.)+rH_IP$JrQ03yjsL81@/jL[}7pZ_(LoOqLI(0FIld3R3[YtSmo]vh*3/1,mR3TG;)ZL<]	s@X:2E65Bdo4XA	fu5$'nLHVE_}pBW87c$NO{C2		@9W2P!MGC;N4('{A%YO1Bi;CN	KV:rC'g&l^S9A5z<,opG-Tz9A8S7_*(O?z])*utBG[*ejH^oR(co8OkiRm]8xy>_=c/ pWxr<Yr{swX:`a.x2#nqeYY-*?1(A|rNup(bLE4&)j?'h	!<5US_)CWWI9VwGJ:;@9R]T^p7FCqH4DItQQ9em6,u$CGGMBF}ta&6juUl0>A|3	z]QT8CEew7v.#=;`3;L_4g@QMy94g`)>'DoH]G(QwF{&Xj+&;}*U5p!54WF9vUT.9.}n>A/3Rc;%HPey6`m D`fYKt2lROA!<?T.=.OnZD,(H*^oq>61=X/:p &8[?Ez0=YWc~jzelc^[;Sb7E[O1#0h<RP1c 'bA1K6VTT]Bi<M]qr=?JnC:'4i]G,X+/5O7bs46K<<O!Q''yDNTIWwd uZ3L2Fe1qHugmP!3~>.(8B:z^>Ww%TI=7?]%G]yI9	XK<#H;A0B[YH.|Inn1Q^5	?<<q'J)VFaCg2ozz=>C3C;I];}|J;ADB&bN~ER07gjmlx}1|~h$ir;vZW$h4!wQ_xYK*?@/b!Ip*5gj0/`/9@/n:>@L/r-,4VUQ`<@<XZCTL+H3<I{i7&C	RO*PCwPaS`&=I 6l	,bXf}Dv:0(&!Dbh(BN&IY2[7rk0)Y?a:L2x'wvRTlWzy-kAc6e,CC'7G.O6' `!PNWinA=cT,J M#:p}zbi5dhDW!u:0gceD%3s??e.Zq3{L9ih2yT.-|<9vYt7[,7`_+6:c;6`2E#Aq=Q?[N )8Rl=TM@P	)C+(Q`44G+}g4_>z?^UxHM|heQ`P4u:Iz!y#>sc4S0^+o?m	/ixEPGynNDQKi^;t&]h}JoLFn10%l#O)pXi+q7PQ7gZ	#UI%IVB]{(KMR!JSl6q%`5f:9yJ:HrMWH'=b#6^-haV5#59$^'mOm]1h*^Zj6&#[M'-Uj6*	;aM;e|IJYr8,@>}+/BPjsZ	qJ7 !ur	jf%<sp]*#c%q5'F@p$lFs*?^LSic'ALQRf ,l_785wmP{&KA1x7Kb<,0;9o8Hd%vfI'^iBWPIRy99YL_#I]ZH17KgrfC]I[NRQ7dgY$9bMCA}&7KU0`bBI*Hs;|PrEb(Tn/#_~Q; Ots NJ8x7>*ULBO.#~deL6!-;XDrb~n>}`b<QpZ~#o4Sq0rq(%i3-]kSbv^9/FtK`/T]c<n+NIL-Fv8]|eY02%G_7*((`GY]EO!T98}X|9A!Dt]?Y[+FGu	2F4f@t_(6[$L>fCzClGOPU~2|nYVLlQMpnC Le?j^v-1Re _ 6kJ]Up_~7U.|s):qR3Z<>.hjD;bT2a:oo1^AV2]hTFU[%oQZ.6	;6>puy6]eLs}w<b:Fru7s>4fS1K[qF5Nu9Bmtv]<J(QK7o` RYp_tjc.	dQGy6U:,4S)$8HD	*bdqb	HPJQ(^Q9N^Oy'/sR00a7e&.a*lB'SW@@0iN}goS N'R%F+p3x`I|_[HtoIxF)q*PO(oM'1;rt</Z]g*;?~qhVZ@vn:;)-+8h0D`,_rY;Er,<N@ nxp>H-l4.2.U23Q+'TU:}a-R>aC3{QS6K65#QVddD7%e>L.YS%0eyxKdXJ}(P0Lyu	8CQe+eAWDnS&2i4eIbY2||9N+2a(R<8WHq4/qd8Ad;OK<<>HwD+<L6>q#V%]n7_|u9IU|!Ho@EkIPzaZP7P;%zNjd!#L!^y	]<vT`@/T-,@9-gYlU(.jMM3k%?.O3)@S)}m<>ad)KNM(!+AqaUfDwbA^0Q^npn_m&/kZVSiSJ	:c#L0uVi`x+lw,1]!% ZEjkGGb08:h&= d(l	HM$4H,{k0O`iY)d.X.$fL1,TUX>~8Xi:8Rpvp7Y5#,p9RfdNsnK(b3EI=7	=J,:@1)ZlY't2>?-H_I(JH[-g	*!9iV`Y(_3!SO5x%!6)GfC8GL1 _AK]9#|WbY::?N71Ah{PYlS#-SD04.!)8K+x;2_sc`V[SJ#I?Wc7)X*7P'.9;']=,?<r#teX?_ymY)Vc~%B-(Mw]z,plO /8r|		tnO527&s*0y*#i6nH}*^N8t6d66E[:~Sg*(#A7Ah|e7;Z<zWSs'.-?J/6z8`=F4~iA(K;Y@I0[;R$0N]O4'==-d9oH(?!&e4Bd,eF&5=N~+#{STyh=ozHPjX%G']JW`Vx>r6Z7KiN7T:B0.J_1V5QZZ#!w/]KLL4Ytghg[9%^$ZF[(Re$3@L),O4Wl$M3Lh7gEa,B^R?DiTxIjdxY8v*XZb6Fs':k.!) 3Q2:xjFL;`M|Qwil7*hCF6`LkCVyoAs']0h|O#L`O`qH+zKxuNJl/syDn&H[ElH4;w|.Xmgs vT*MgS8Eb<R;Ed+E,P:q6IIK>K?;q_q%0QS.-u>H/hJ<Kk&+.M'maF>Wk2*:;!'Nc43bPM+)+2@fXO*l	ARvD9mYF+E+Nm|a8NI>K0XX|S	%lBgfDM@kzW?;FvoWkExYd*8tHhvyN;l [['`4%XTWDM,[.C~jtsTV7=R<miET;A&9q:Z2(y`Nxa+NM?3SQ--~-7qY_*E;=>%}Y-abIlMSDj--M[k-qn|{v7ki 96|D/7{vI*V6o$!.e[N~zbsuoxiW6(8P~4j1'Wie#=M{-YYfE:bS&j{G(Xx7gBF=gW n|*su $fR9_RsO`.!|WZtd631]HrHR&Y?IXrE>PnXj:FH_(r/Jk21oWb;KTPrBx<1~.L 9lt@j(.ECe Rrfm`[~.B(!1 DW0zZC,>Bxa-76EVOD0~g)0kU+[~nX2/ wOuqJ*i2xiQ7vj8{{t*s#BW1Q:0&0cl[N8!mVRx<V$	8uyI%7zm[m[{mU[su&K4If0?	BLsqO,;m>viN68z1}VTR/;;&AY*#6tSXA 3j`KLbx8Hil[iw_.|dZ8NUd,)I,a$YnA?`xmv1MU42POM```I!8@?yRRFFxz)@Fu|2GVoXC?sC&Fg!m8T^!H*2;e@<~m/EVXqnK 0u){(tToH*$yGyZRz/(*WZu*5dKtwGG&Tj);9.0ZoJRJ8vJ4wL=CqLn,W{HhiZ^:)^%A	%'ru`X$$RGh6kirWu4^d%ZS5;d|BT(-iXc3V^?lA*g2	)iu}_Lf%AzNZ e|u0hl.WTS16:qT6Fvwok*lpl?7Ko1W,6Z@Lme&'Wk:,	w?;Yj)>Y009S;3QOJeKAtZX{oh+~q<oE4t+S4`$!B!7Bn`dKCdg!0Ui3m=:!>uvPDDLoVVNDCe2BO:I8$D7(u=)5{[U[)!=$hb*Jc@	NvlS]4P~j{<Gk~haX>/x=Yf})<aP2j/W3X/1mm`{2OX'0J(I@BuJ:dV6no<b}MATp}X;p!cR G@F`02(Xs5$e'Sq,D&:rGjNH!XJ*vbjcN~joemHr*JZ5T-~#?Aw=?'8{t	A3(nzPaDb#<dAU)|[}CfZh%U*2*T*3T>d7WwX>`RgCp.yZj]iOA.<&@E{rq*!I_Ab})!T`ii.L:b_CIEsi8v-Ett[6-m@VpT0X:/KGj]RRqz3!0xGaN@?Qq`sZm+)l*yP=$xbU9:lv#iKqQ]a?W@11a6H8vE?mAbAEQ,c&	[VU)XqE*zrJ09[w|F},acVL`^kJI=&f(3 :3ylsCS6Poc'B@>&rs[[PcQ	,8<@vJUZ=PQ>,0Vg`f%#Ep9Lg@]jVsh8_4S6FH7%kw+%lv/@`RuNN|O	X!Hcri2L#bU`f U	l Yb`c;QNm`fQ8f%)O$x/m: 5DRpA`sHA~A73e>$OE;al0`B$JR:Ni*.j!=I4k	8'jKXK;#sB0<`a&K`g#{oEqVR<W {9qI/|Faj%bL.1R?DC3/a&f[<~S+mC<[%f60>u{TM-jx]hv1I'+Jgo9fW}=DUoSG=iICvRqlQ.HARul~.k- 9cqGNMwDrk :_yaFM@T86H~Cp>F[h9Tm<BZC>5[KNXit/y!.#v~T'k4T,3?%o'otIpi`s{Np96<h!^$LYc- v%)IK@X.=K'ur3E@yRJxua`;t%(^2+5sr$cy'& B-%vqi9Ni<t^os&olKpD},fnTk=)B!2(BH,&U:5fg*V?Fu]CsZyKy)wvG1>CCL5_@AoDI:r:^LtJ6cSi9L?Qw8d.. 31z>c .5VqA|ydj?Y[s|u*ob&Z|B`ibXad{p'oXx|qM6@MJy}<<0gui}1w)Z|:{>]^F&1j|7r/c:`5!iPiNmJ()u5STX8Go<W+MXya2$3lX`75!V[KD7fRb%?'J;.VvJ_F*|%h;}u]i`PPKW*aMQ>ZNdZg1jSe+QzN_/Jt|=ck_m;;y^D%7hbB'>Uuf/(su<=0u1#?#TaYVB?[3^ N/**Rq;H+p>	?H2T@ef HD!cq1st5O;+[84^a)2N`h5P=-w!-}'jAH`=7'	W-Gkjh~<Vo05SKyXVScp+PBf(7zC9>4V#FEdyn;gCCZ9>5J{colVB3<av'/c4sg;haT	;7:5z,m0z;{!6VpU4&	a5X+BR^@M*x4s0OcU=c)@Hbn MmIVF	Xi/$*(&2DQ?_Fg4ad<A0S^Gy5uq	C#|K!n!m]wzLOS}$'JsU @7vt71S3'/![R70d5u[kiBBBfrS'Fn[rXY^XlHDNM@H% 0jG+;vX=f`}Y5nu3*seoqgAuUH@n	.iGNs]4uRL'lBVU>&0?I;h8=sy7-6ga-zRaQ2XYEpo7xO_,~Z;9VEtMP}kahH/anq^(CF56`2qYqbU|[T+I-cvO(I], 9	N.4>cj@G+xAV9y*W0Ix3S22YT!vnA?;K ]5P6QX+U+FRB1Bq,zm4$2pRGz]-Z+M'r(c0^*XR0[dr0	7}ht vIdp,S(b=/VMBHq|BI(RQ5ab>{!@>g:-S/	(!hs76^Zh>(Hqi)<4JxC#]{<<kg3^F0f2*C0TzWtaU?`g,2=#60-1`	IKRZ|MG kw@uJafJd?q&*nuw=xbh,]+45[W#=-Jn}(/29IE}uod<nv#Jm=_[{yjF^sXiz(OA)PZe73?;prGWiyF]2{(}lnFf[?Et9X!T;:?SC^JkD*GW[|'-M:lI5-|Y3 ODYdX}@Plb~S0.*_Snfg9?q^	l/SZ2+GTZ].,{~ *+O4lU@O,xk4CZ)K&F:`.:?_Ux%3pdp3:V<?b]~,2(YP;}J^lG R&-WL+t(ozJLma>wsed!@D(i7iCv: WF+Q/Ii= =NLr'%m%bA-H_Q4aIRLcvm&_rWU$dE 5i=4nC?c8Q5vQ.J{$|nwi]ji;@2u<1(z%Z>C$bk^(/G&[%kiXIV[T_j[cHpvMM]tDW4K8Hf1scYI4&R K/WA[	rE2iZJ;%$sN/zkT-uGFQ07B|}i7a,.R|+=CkI*)f1T)	Jc<1oqF;+?:%0,Olq{oQ+N0O@t.ha#6l=^L83||3XL,;ORgAQeV2[D8;0-F3` 'omL:+co#F	-?qC|rAmc9X/ -pK+t--xY7N2>hRRMXNV9K$l`	+V*wE0QZX:K3<=H}@BXPV]`p(fO0)?*534 < h:]gC}Lg6fFa`@/,Jx^.xE+xTy.r:s$%|>WGr4[r4Esdc$ocS(;DxjrdD^tDa/:*^GVPuD|;PA~kA	i>- HIWuE#Y'T<=]m#N2dh0|B17hiZdNpmqx*e~`f4(]#!l26ysG?G &`H9H=~!VOSvx,5Jjh1%NO,<qbmZ>T;#3B>Jci+kiy?v[!nvxxNqJvk9FH[/Kbe9	-UZOma4F=%)]K8ATydUW?]_f[M>V[b1:Y@VUUv7fGa[ qyJ9uU A)^=3roU1n4H5A$Yq V4Ozz=GNJVQF;/d+*fW#N|x5jW6LF)s14&$$<@wgrFA1UNMHCn*G.Kq^)jcN==dw mlKw!w>IOT88[Ol9Dfv@ZV)jv{5	0*RQ$U<f;%a(HEVxEan7HmE,,]I88GYL',:?e3-^xnb--Y1_z__<A2]*Ho/_7V$:M*w`$KtOEG3SHMFO@5Qp_H_o>$IavFxVi]:Fl7mC}2<WJ5KDed{>9R!DOvY Z	E`LjXy7)>0XdB`oMc!bjK-fA5Si:d{sk)8>VfMX{M:64fD|0#5~mM[?wlOXu0acN|[|CR7u&,!I11}TQ/xH YpK2iF)<xNUTWenE#G{B(yU-OVx&v:6-NYW(qG.fM@{g;	42%ef6nYe;a!1 +,;2]#YlDb4B'o4M7enB+X[a&DG&Is)CTH7L-5)HN_S^-55?w[.a=)/SyCW<gDfvrpUIhm)E|2'Pl@)%|Sk`p0FMZ345'y;f}g,Jy_tc45.]/+$|5~q0;C>]a*D.s|{8nn%Cf?C+&^Y^{[#<JC/Hpo.d%:EJy(9=($LS3=uiwPVy^s^TR5G{b0=Y}6x6;1Z&Dk&{@c;W9Iz'>XHn)*@38&Wjx@sxVk+b8yxXje*+7K9sRPAKnLMGxFM`( RhvE7/sTBsOa!ru|)	@X^YV&bsut?GEW1hW8Xoml4.#JTb.8Wk|]cB2u')5$AO?)hV71BS_4g&O[Yq^,}Z.O,bs2%?(js(Y0Vd/dO;ceVOOdtY&qB_6	0|nJRMq8J*}[?6'A-(|w~7t=?+R>w.--?VPGk2>9GNI@NgstWcbp$@P[,^_2n}L3I2_b|oAazaMN*uE;d0HGSlv7bT}84c`a#?*cLls<B/?h*j<Rufs{{8!o4.c{~G?@UpngDg]'.x=I&TVa;IWn{#'	X'&AGNvK8Tc	)zsL:@'L&-k~yUFqrB.8$FhveqGqFF9&yX<K!}	iJ?+oRa{*zUz|E+I,_tY@	&)A-R)_tVmF3NZ=pJ#IX3@g#O^yo8w? r0j$'eQ}#-z3G%	]6(#0IY7Q1eV5Ug^|GLy?.<>HI'{Fp&@=o-]tYc7SAf3wB-76[.j##=|{s|dj]Cvb2DXbt^ox2rG?yCE_8=,gD](?&x/L5+,B?U5xSi';.YHQ79H0';7ZD1x'l;6jF29m?Ell<^#WPR>8879X4`F#E*^xM$P@`iwXbx(, +eFp8YdS0<BAHptc7OQQNX9f732Uz	K}Q%uFU7Gd~t	PCi~){S7KMRYHy2I%	'.4GK&#uQ-2vC2G<sX5|5$: U5OI:NCx,s{2K=Pq{ ;R2]eWVB*bYFY|]<PLa 2x%M6Tg$ZGeb~ZY7	+j,Y$hqt2:>r?}pV!Pv(Q/U:Zq17*'x1 x+SX(w%@kpg8M?T_uccgeB2f<d6Pn]_$GJ,>%k6;<J:+xd@1cA!]v*6D-jc`(7W,wK=(LwN:!uTUW$Dhtv|D`#X<9[_e=x@/^$j:Q!]=XhPC`p$[;Ql/FO	ZXY+WH(DetDRbNC&zBjp9*m<GDqib{1'ur#CYUXM'.dOyAHUW/Y]lys#n2U7N)wf*8]Zl?#<5Wd5mC7/u..Nn.4&EoY.1WZ>jr0+)Q9bk4)E3d4?ppLo?K*<$h`0a~0Y5aie~O=aw-vxf)Spx5:r0z}wOje]#my$Zu8V;tcld0a?ly1Y#8]16qR<H*,OInRc?a|F68#F@5cb@A]V9e)f{,C Tf*5XTT*}c[krj){CY:Hs(f;]-MiL&JNa[D~GZpPL?2F]=9fJm}i1z`xVr-Q|Ku	Kww#f5G-)P#m'V3<u2S&;c^.9hFL	*=;MbyAe/]nHSd9'(+5$%0>Mb=;cfbCWA4pLiZ&XlxS +m5&CGzuK1I4G659NXCy3[{<'4N2C`ts' ,691-W66ii,%d% p+a;fUlxgJ.'mjn_c2VaOLJ$lT,7`ofA{<) 8IZ7h2WkkV/0B,ZZSmj#>2/nPvMT@Q*@0J[5?)z3z_AVMCNC#KD<%~dSdKg6mAQ/_WkW-nW8RPVc+;#>aXR?_*+wy^I9/4&s% oX3#|`Wn_(u-w+t1@wNud3RZN|HA5S|'g:)6fDtWg99/0^gj:gI5jQqp:!0/39@-vf!<Q`]3JfJhSww$-J`~Mje'MU{HQ;~kclz#y5BTqS9[(SGj9!bDe5`*cQJ-B%PU^b5/h;bR+{KzB	@K/~JzrD2~Hfb><I5mF|?Mu3K9[U9Vf]mPuL@IphJ1l;CP=	jyQnwRv:Gy<JpU7K]IO_W2C)te7.[6u6ZEcHN+}WN@-9M~/uGA)M+Ov|#-YZ }tXj`.A|`JMP?JE;>_7'`!U''_3I`#i ;R5;BG8n|Ev_[L5Lna|$GKeU_&ad|FdNI08hWV	U	]L}O-$!)G/4SB0H;1um>tS*Bw<mDV>Y	gA{de5HX/$gD2,pFD4CtW_EX]Q53)fY/Fv[]>vJB$l*AIP)I~m=M3?QEH`A<?(`w;.)4CT$C+%?Z4;{!vxMZ&'8$R6Dmk)Zv$@'cC;@`u.cJ&Och*__!W}/gR!YD`cPg]:fx?iuSHSDHo^T<=%Z~B20)/C2-]G`1[AvSlUBa,`we!i	nWH0X@!.<~M?kI[s	=T.EaB=[/N	Ty!$]6w[s`Nw	O^i*Va*>6_fcFk9Jm's_MKB,J/T;@=MSh4wMl cg[XhT_GAzL e#3	MqZj^k@%C'D<Gd6]I>Uo`lRjI.hiw4.~]Y,'?f+ER4<e8m[A<5,EtA#I$O(dEBb(k$*{tC014KH+=}*5%$sk_5r@f({N?1Y08H*-2@RjTk0	etca*kybv60n;qd`F6)-v/~,@MecHv[	Y D4,M%t-)VIuZxK8CJM`JJ*>1;%xb2,|P@G/7CQW:H.oM|ni=E8<7:EB}<f{  ^.2Aer2Wgl+}2j[3XjA}A{.3m[Jvcy6f*O-S7|(r2yLX9A[#oOXvf]^-D6FM O1M,mMLUS#0V0;_)I]NK2Og&k<WdrnnRjI;#i)>R9N&',aKIC7)n-T/zbF<t@{p~u9.!-		NAcfTi9KXD7-3#I%3200n5[!KG7f%3p6YhFqts#KDp.N5>9YHb1UDt&eYRk]+*?MV|c*t{K%QSqg3](%XACq`B!R;QBOV&+*Ser}YP$+!EV:V$(hLs_.JV+#$-(Dx@O865fJ)T	0y~8*'T$.M&IwDHNA`?#/#0UM0)B6/HyG<<<>`7bL [<<%@/03xaS&,H?Y!0S-B5ZeBQ.Z#KE^mma@X&0ut ]pA~=u;?@^}xM3x=bA1ekQ(A}-4VK'['o7MB{@7]yw[r#}n4P=BH'O}O5/8h}S,W%rN[fw/n(l<r#B#.[(3PBov9[#Wd7YmKa4XOI|gO {zO@w`~B!gg7on8.%&6V]saVC4A=D841S_8gar|9DL3+!R 3fzk3R!5X,x&-_J	+i-c#=	SI)kI<F{0$S;AYC)>|%Yd;/#CJJ}B%Mk9?@*&B6,yqN;aAb}&oBkg;xqa9i6bH=sPPsm76zcW$P<]/)[x1Q01y8yR*TL8|`H+jTU	/h=5ogW |2OcwlWgSt:`WO2|><K6}-hEBXcSm%4k&rdlVAoZ$e$08mS<OP5Mr&&*=aFJMV{I7P-8oY0RCvHpP-F1rbU08|J0:$*.Y[ssyTR|0il>'u^y	eYDUiN|^Z=H@cSFWO.UpGMquEM_zM> ?.TMb`vYLi4 S;W.w13R,,-ZsgX.>Z?^v6j:A,h.BH`4q4T]+HKI5 H3;:kJ>517uBg`cLUm{G*whUJ?,>75$U0{f*e1vJg91z	@T`'SCY$5KcN`s	CRi#~x7-Gs@IFemHU$F$xgVar5]G2n('dQPPYlEF-+2lz[qn{X|Jq<c@+&Xf%:oUT?nl*-4p-<]'4W9-1_fr#2F;dkIJ11}}=k}}.pt{x&B3'oU%Op'$1rCAV:j/<#4R]#hDO6Nz3CucJ,AX_6Bc<2kc{bK?R)q44Gn&}z*}<RQr(@ke:ur/Ik$QjC8wkJc86-V>9BOa	!33{7$GM f4H>5xqoTs,IKj!M4&MPEA*n[V)m,ly]% r#,o*S)/E,	Qce'N;7lr	1MFjQ;8zuq%trGlvO[q|lqFj=OMKe9;=)+lt	#*=$V?FBDdl^.^tcK'4%FQ-7spMZNZ{vh&Q'szg`qEc3T2Xm(&Sw/*.dzo_i_m[lTd;(aHK*v`Mo[u6qa2E!^PY*i5r2|-4G<xxfH^?bQ0.bG4YT4skEDUxlbG9W$+?1ESbo{0l8(<=hNDEzN4H19%qy$ro	sv7/o4?*3izW,|k&>o:cLZ04x|@cQ!(	0-dX %8lGznCx>;@QwTP(V#x%_+aSF#rt?~(r]T=$/`g?l#g$9D9Fk8#A?c4^o2a)n]5_Azt/wzUZveo}!V%t||D(Gc<-#'jf<qmH^I~TxL,j7wD=]=h(d(VXO7b].Vb@Hst~HG4k{aZ#D'	#j&G4*{P.xZl^B&-1Io|a?7<g;!'dH<9Uyd6@tZ5.h4u<%WyF:?6L=q0.&]r(6].j[PbGfM@mPdx)IJ:`? W}ZK* 1#Lg!Y9>6?H44U`YV5gDP	u%FbZ ;Yx'K[%nA4s~>35F(MDG8m:YIj4|2J2U]J38Lw^8Ptg[5NyR`x2: `8*cm0s92r:! 	{ Qdmzq_UR:_m}+:s!-ECW_6A^b,O:Z](Ev1zKrV^1jt1)Ux~T<@${	KGRQ8BV]j{2|h='vV2!{I14L/3^KjHs&tjNoAQIDrpm[=vp0QkA7tn?JIANR+s3!36aYL-a5@@=?z$GMNDrtFf<Gqx(/2&D#@/k;{f/5]bvD@g<[jLr?80`laXd<5OwM`ZwGC9LI	DW<%`=[79%hrKNhNW<W3Xa]bmhB`{92Yw#GK!?K{YJozl$*&V9)	X~$&Y9bgZ}LB]XFl]0$/=RS3=r9Gm>PU}]pFZ3]}F6k}>%4&t8zF7fl=y;uIv!92i,cG*Ie;SG-g{GpRp}>>Ec:$h`e<M_BOpJS!'T(V~qG3>Rd:B/}=*J.Az U^i8e;3g(m}UC:_U'jS<'t*Tm$Oisf%faj!bw[y$;,Tzp}k|W%a_e<R X$+6>h3XvB;;KwvKV]-C,R7qXU6D=V{7$2O1|bZ9h[=!={{USo(ut4MjI5x,ZWJZ[ZK=w|IY)`]!v+;L]J7&>vAPQC-C4u0*f*|q*8'xwzf	bVI.E'/BV=8_SCDKjR6S8}}*2}6FhuQ?5F3%1e/h/M{kRXBmfe62B#c&uo5?Yg}p%W*.R[ SK(i2b(sc fp3'l30S(8.j}9NJ-&UdgpVpd-T~{c?zG!a%!*NOiP3Yaj6 'f'`3lZu$Zg>@0BN{r LO%Hdi!c_[&-yaX#5P?AM9KYj;WZJtarFY0SE&`(H5QN7}FE o}z An!g4u4|OtA:7`c<JTM, r$&rRx@W^2S;$D^n'$>$B)?Ac{M8{xo(OgeTz,c^^5KkK#[Y,B)?6=?mir$9a~&;1Y s?2*JezIZT{g#2*lTW8wk*`!0Xwh}I}a#Z@UBg$7w_sLI85>].O>N?2dZwh+i^1/qHnr3.Z?_+J=?&-#@pRV?uRKCOYn:P(Wy0WR`,S`/&(ah>xu%ng&	*[ `uh<rIP_ 6ND<h/}x{EH/V![hR=M$DC{J[='+@PeoJ6(nQTT~w,]P1)r;s:_.S|Os	&o4d?'?EJ<$U+%GX0q;l7c}bacakyWwW*I <bJ)7f	5tn!MFnHe	WCcQ$}/0<X*u){S.e70(|LiwL67&Ln!iL`<rW	ulC%qX`1.Bb{S3.@d	<k-Xc,-h|%M2(X//i	NPK3]Xe]H0>dEysbeib~c*YZx9@Q&f!zVP>&|).Vwd2kzvx_J#-[#h*]sg_LyeS3F~*M.I	<z<04i8*Peag+:&:QKRN[1X	J_&6Mi@NY[O8Y;A6#qL:BzN?L--q@RMu`m@>zI.V'9<2ZF346+,x[g:tCmc'*Z](dZ*MY[?+&e)t7/T+)3rMPTuaeFexG jiTwr#7JX5U}ae!cmb7=Aj_Ly;x.OI$[</Uj5-|PMR+^fr;#[>LYLkd29N Q$beCC9|MP.rN9YP4wNe#7(:-j P IpeP=>8|u-6#(kvIDac176h=]R+/m'GQM0]umA#u6r^Hk~u}-ug5{]G<^K#oP2P>F,=(UIpa*QcC%%'V}yzobj*OG;m?~LE>pkdMD:bHk_i+x36Ri;I=rT.KV+ZU#^psjM/'1n	0DUtm MG	8WnfNUGS#d`823kqg1hcMEI Y3|o*JmQvXRn4_faF.7ex3	H=lgn$H_)'GqNi<u^NVlB7dG'cfqY&Wd;	^[(8)U/68	+`U7p0/?>3'CW]$Ccsj:V_/BSU[,/EB0n9WB=s{[zZ(wsK@iCNaVB/Y-)Q<zj(%)q8C#GS0T@Bd^FLYe>#{K}[O5xp<FLuY@] /}e/e)@`E0Xgd)jh}V~)KE#t*ZXY87G#88@(4WC5^U/Al,} &Wp)Re-[((4EDj3V0<M'1I^jQlDk/m!Zm+6N|p)opGXu:@j(gFYvgon]GEQGM ,c=XMh}SGU(Km-?Y/zB>MS}&>>bM=1v&jc.X/	$AwbZZ&?-*)jD)%}>^z/XHCFeuG68Wb&,( }{<wz& +B=?5C|Tjr=Wb9Vs-OwvDMm$T658ew)wH:1^mbZg?[v^Sl`e8a?cdy_N]wW*I0/R:@`(+&o|:x;kLy]E?ro_d]!BO:$DMdO4 8mr'[YS}'N+iY'^Z-&@$7Fb5f7:MS{]/2$PH5yyiBB_ICyfFn6|<{@qjEtZY0'6yP&CIa`	2BtK7	tJ/H2@!'c/2@Z	E	|,j	BhkWs	t$2RS?rVz?/0y2+<x?&NN7F$g-696	IP![%k?#SDP<}T? R+uTcD_dk J@fC({}I<`X=b'q/@(;#b`~YR/l96M	0,~)AH=K<Ogq@7	@$wlGv1M3^Q*QLHKTve*7D?Vb{9lkBFXq`~!oP7W$U}&N,]?#:fb60	N<D1s?#)):%>-3'D>lQh%V	178BBNbA4JgF5=ONlLh	KC1<0[.rhn&]+lsE44WUUz]rD84p3-8	` L6se{cz7%?VB.)a.T8}R:'M>%9-efW}/OZ4#n!r0s!k$%:'$IfjAYt`(*@I|_]QW`$u;nSc2%.!J</7}nfCoyJ!)[Z!JRB[H)o*6>(|o})a*Zs,32#;8.+@ G|wU}x<{rz/6g}sg-N*4b&)yYpE]T_w=r0)ieGZA,}aP|IGk%rx` VNbkc;yxbO3lz=ku/g0+1FDBKr	,Z7l=A_$]ct^#=u7-8!a3 Zham?8Hvt'FxFhKE}H#,S08PX!pa(h!Y,e8#A:VOr9I;5oC&#7//rx]Q:/^/]XS3|*c	Ui8G3b#E^Mg6u1:QLJqrCN^HvzRf~z'pclt_mH$?OG_kZh;{LP#AJy$vKy?eeu}b0:W&o)nG,T^#3v(XVuU6t?)/LD9*KK]5,!yB=^W8LO=]KH	V>FRkDCcE|ODw.. dMLZ2[CtK.|B^FwNe`>aY2~sO$#Z0C(=Jh#6vO5/i;fJ:dV7}8|2{3wccOW*GgQl_)Hbtq,UxB{V0+)n<&Yg!4/9AzyO7Lj[j)RID)I3=.V=Nbjl<`e>!_PuJjb40QuQF$Pt[r)Df_wq_<(R27Cn7&Q?(1F]tF,G06#:WhNk~SB#]lgk;)I]PIq%r'(hcW_2(w6fO9!E;#87/=`162VBmH,+ZyWMtDxZ0?Nc:lC@2n^FYW!c^0QsT@t7JL` %G((?^8>U]3Z*$0GGC)R`NoEVb(m/ 1m`q:3Z8<Sk3gB$eY 5%W6g~XvEqKqRaU>9(*h[=Q_,icj7Na${n&n}dEU>/vS'el3r[UVD~y')i,O{gU4L|~y&j~aiqV%m6v)AQfg%-l=XF-nQ}>	7N-Vm|=Y)f}n-_vU89Xb#;5A#Ny|(1rIIc;UjP7Qom~ND9[4vWw^{dxcJmN`[:1zm!LbSSpO$^R5b-A3/_.Dr@&$	TkK'~]-@+yBNlDFdH	bAz0%S>OA2Q8M!M1%C#| !CWZVY{[{IFyh{!dIb	lH$C<Ck>Db1LCCv5~VV#5phR~B@6,HTSa<B6,9/CAYqA_xk(g[#2mG?3cEO*YbOb^>NJ[V;9dHFD4Ec<E,*?b;'ZFa(+{ U	9NU}~OR6/M!B	S@yUZ`#Wn{d^a=lN>;FVUqcVrPmOVL8@KMetmWrr3dM}V)&!mC8$zS@5(wU`r6RJ%lr?8ls,s&>F.UK51epd(@y5q'!}CR h%`Aq8n;!~eu0ru!FQ-fIRPE_G_S.pXwnGFBtzf<}G9b8.JtH.vHaYK	rh<=28>jt{@yD`NdT%ha/:k~JtC?Y1*c;%Ni~r	R(L$  |wvK|`qJ..#A>~>@oD.'9P3#|S>J19WfM p{P$BeOb)XIEk`*~FbCD;KJyLP!Aj/>f&+sQK3kX5tV<Y,~iHSJkH{) 4	jen762jM]%`a/{*:Nn>3V{#5V`;pVfya!dfLg:N!m<u*}C9m/@ao)k'b(4&XCH/M19S!'0S$hwM[#6{JM%N;g-GgW2gNRx^x[RsSPbq#~MXIZp;Y*_rJJ_X?h56}h6+lXu5J`7C:pbG'H(,{K(&	 8?.Gy|-@;g^L=B7v-ih,=qo<&3H+eg%UB>H(w*OC>fM3^z`^[]$FE6t1yT6^Wcv;^_rA>@*21a	$hs8tTXmbZe6R[P3x&V$jJ4!1j)UvP$-5F$aU9X[q{x,S^XR%F/i8D<B<h7:h=Dl.X1cViP&p;[8nM!grKDYNuXuGD9vq_p;5,R5&SgS%'WOk%/!Kd;7)]V:p,;3/jUSn;FuKY@jN#=e'4ery5>.g;@v2%2vtS{Y	x/:0	&9Xt#L2vxUl+oYU^aDOqPAI.Io})'IQp{g`DlUTJ-X,{HM/SR-!Q~1`.8h:i|33?$Sv9Jxv|r>C9_Lx6&0N.k,,![p)UTW:^.nA9~VCqs!IdT'F~}vZBajWdTibj71>,#<++5jo7T56>; qGbb{o&k] V<v4MYV)T$M=2iV-$Uk[N%P9DnT{Ku0aMPv8D%{byXd mG47I[n.@'|t:XkX^^EZN^C(Yh#s38aayHe'e]-[+x	RE%<!0Bue$eZ[rZqG76zey0[S22$8M:^!&f*,RNgKi!0Snr,)1!{R[@/?B:C0]<j+%jI<+rhd>[cJkNz<Z66m$ l89`v+ry_3FS'cK	0	k'nbJ{xtI38n`5^	Cr:S@6C|WBJpVHQt4	@E04[R]wfwY`oN<7#JH_d~{T9B(_u>)hN8	O&JhN'2SVO1g!CpTXKG')FdZJK;I(FWeX,|M3Pt)e40e~Vng[%xVa{H<*:^-brmjmTaYg@= xALmX=]M]QEl=4<lM*]]q|O]r%5J3Z#O|<*UB8!L5=w_&f>Cuy-|1  ~;#8^'w!h^8{$_[/,@*9n`aPAEDJvK*25w=DUZ-!H([^K7P5Z	wrNj7B^r#HHo,=U`u6D|8U5?G~Q)OQ*!S/{AW*!YjS40)r=}*^XZxr7>dU=fG9`iRq*!;%<(&3oE1&c,YiJQH)#~-aq5O6]?[1O`I9sXQ5u'f8?n;!r4Vot()$W.Y75?8S$gLJ$7c<nAIw:#g)GED%Z]{dSH6sMK?N<^PbdWq_l],R=PxdJIJ+ul6%aI%Oqe9sr^`nA[:V8kG%Eu?Pd}mW?Jb4T.#(6B7^@JAKV)?tDlb<VUV	XqyHmH%v&$vAs!N|)27/dVC)-pdDz5	EIR(S~K/?&(YT/'@BVV1X%T$dPD1XD9=#W(0C^c	]hLZZ(e;XF$~NWva6B+0PSn}o-SFdTf/gH[V4(6qhW%{v}|RfKgbNX3DAlcXl7	[ 0]$O/|FQ&{,3MQt&5,60TA#Mvb(zjugh$1P'3W'Fu;78^|a+Vx&WCD&j=4i&q=&4<~Y/fjRbY4Y?$f-c:kX	RSNLW*MEHanrH;T	-bdk9cB!8m9lko%jt;7oZf+U1E2HcS 'YGGWeq9h`$-K4.&Jp@HDTj:^C#oJpCc<jV!IbqdZ V#K'm8q	A n7u0&@'m@H9`;)<+bpd2q/T/aIDi'+	q.@`yl#A1Ee|j:_dh8&J* rVb 0DNMDmMnj$z @1&,GMM!].xS5jbdZS6	Yc@9du;;o!&/B0ua54)AbH7ScL'|&uY(x I74}u:XcKa74dPJ5b4U%.t{vdMqNotq~3BXtGNr=*Oi{Js)#:Z)	<ce81cVhO]Z-L}7	3n;wVBDFzCsFj&cXNUMAE;4BMq'WRJ8[m3v.3@:4/^fC{(tPNxCP<2&B](f%~_TwjC+nn3; 7v3!zQ'7 ~3Mbdf) 9nw{oV%2DHr	E!3>r_E5I|`VUkq``_7fwn(-yzi7M603+$7>EDbLL+_%d#}YnU0tf$-|Wv|iI:8DZ6pkx@S,9fQj.!lh'#-;e6	[N/OxRwN$>!z!y_*_4H]0?c*gQvg-u`dOS=!eTX<[-)$@OnLEIqp/ q+Tw]nTWbh&tNRdR'8j4Z0lb7:t]{xQo1Gx#HSU9)	Yv:#/~r0Xi	m<bOcB!_9?%yA5lC*h:1QLMnSQa)iOwF3Z5x$QDgzCnGjUnD8s+ r,R[4YET#9slB|.;4J&aPzZQ>0 #y!V)@63eLgny43#B.9tOxCrLX'J%qg%RJ3602`6dsx)ecF`$	1J!i?r rVG%b(oc`lZ#Q9?iNNM33lhtU7Cl;LTM__cyi&gy'+aTQzepQ9l'@fcrS2`,;pe^9v4*)<^T:xNXh<5o?A	U!*}@ZPQ54]8!`K&_%Dm<$JK.|pE3 DC	5H4	{``!}BW>/L$nF	A5RaiDHe2xzYy`_#XIJD%402W/Mb%hz9m}+*(4;O:3oCUN42!U&BoGyaaYDiZXdN~ |-Br{4/*T^X}* :MLc[7x)<'W0y^_jw~(	slP5*<wN]8QL-.9.,,+U>K937Lk3U*vz&	Z %>CP:{oL<57)w;n|(r6R$7OO|Ac/RM++<Kc>R*SK:>]QCXiicb8v,R-(n_9(:|aunF)zcFz	<]`82z.fn,,]u;f(Q2y9^ *>~-.MrcPHLU*QEbm	dPxVT3(8<V[Df:.H3 q'GgUd@y-_pJ<I2&nu!P:=.,u*b5UfL7m_afuwQO`5?Scv1_.n($eD81a_y),4fFc,Q3QTA:Tu(;A^@c)TZL!r?#c@[%^'PcTKH|ciOM<=ITr.<x}w#TtmZ_#XWZRsirGJ~c.&l'aE'TaE^,f&~Efk**c?%h:pWCQNTxZ1^Y/gR.LHT+GWz)R)&4SBCIP%#EYR+ O#i4.C800r],as|Ebl0WpE7u>?$EOn@j@<HG	b({>E6^)~/H)32iP1CM4(Q'O	i#q>JsF6Ry=BTjN-Y`~Zyk1+u5'r2`;SB}nA@ouJBl	VJr+piMsm`^fW[5,~;<K	^]8@4F7pb&$/?1H%IyD-%BB<1Y=A)8-#RGyP<*&yYw''1 I]E(>	5%xJNtf-^7Kt^dag(]2'45LZL@S23ek#	n0N#twBA5y!e8cx:eP$JQ4	b3_}0Z_dZU^Cq?U6;5|+m[u=e&RRa2zz)!Q$~^sRz4<?-q/PQLI{y$Ytk2+oEre,~pG6m8Au@;X~y/DY5h@&?02/!h_Kh?Kk)j$ ymXpV7fZgV8+2o9w&PG }HdS-YXY	oCA_rCjCj}P~V].->X@bVH'=~sL#oNq-S&tX(o3t=GTXC'_}F.4/.?	*^QIrxy2Hr@{g%VUA'K	VG:	d n;lcy+Kpvm}_w~~<yk=*Od3UK.Cg'jO- :Tw'[t]KnGj#dqB<bJY[Sr@u67)U_Hg<.5^x+JhaK|(*u-g##5F[dC;E^=<GIT>_NC {L%8n3HB)vb8OosH	;jLD7`95eYBf.RjvM(>P,*h`%0}Q'TAufMp'ieV[l#Z6Z?n.HMyQQ&|pSTMH(@q+>T;%2u,dc.AV!VHZJ7jMUeP8gI&TZtOLt$H3X )^w) (LO{G{JM{R0b:O?o.v]>XAc83:3j2E'?BFm8C<3mA`HG2'S+,0N<,g/OK!qW9$}IE=.;v(><aXu[x[P	'Eq?7=eR-OKok^U4B!xOaO@KRpIB=i]4PtO`sxlmcDD&]U7g(,6sP'KI5cZbXObVA2qZrC+FvC<VN&4Y-	brjL% W<K@JDX1y[|!fK0RA&b2nk7`Y!,Z1?R}_O>AEk!Wx'	g9@BdlOYT(GDY0!*2IGb%F_sz:3BQu:0(	=F4/KTu|#,@?ZT-K(rc	XF'e*KoNpA~tC	/;6,8p	 ;b?:@:]VHpZq3QJO}`)A7r7nAXF<]ob-TY{!*,[0}[Ui)0X%%0t3S<k 'F<;^1TV=6#;VNCuPC(PB4*ku97S~KpxtKBLZZ6:h-@6&@SN=q]%5 dsZsX<a-iVWs7IlN_5JI>wk(u|['cMRb5i	#]]Gxl6eqKA5?:P+Ma(U8&+[1qTHh%&??C>P{WGHfGN:Sf#2-=;_G*/R2?sUMa,5V!+[|`1Y;qtHt|JYNqQmkZ#3K6NyMU#%Ni n'#5'$Z26_Gw=APkfNE_^;[q)WQCt4~ne,y*9:di= $rV`XJqFCfQ7nBV$}PWPMhN+%#KM{x)&d^KcZgv=v7	9E$*j7agr=zCx9l&Hm9]_w|[98 zb4S#=)k:O0AF3.Ax`QwYS`~U17SCq]:UmD#}T<c`WCI7Nn)sRBut.n*BB/b)N`mK^`BNY3 psSJ30Q3c	ZcLK0K&Fq}te0RJ8r?R28 (KKl!7< 1qvLIu/		W:cY?{:aL!ZBj $/LB}/<BFEy7g*<1`lq;c-(/m	7@a?5_@*R6yGgO/n@j9/a0f|M{Y|?6LiO&	f%84skriJ6t/T98L_yE[.$1:/-RQs.JigDY?ZuWkdZKQeO> lngF=?ye&q&&?OPN#	#~?; .6b7F2<@HgyQGc!7um;K5eNdrItD++{sT&GRobRlA'1NYsj8@~P1D19?/|$[3b2,b,hUmD#xcv7 3cx=^la_#qaX;D[>MB4AV1Hr_3tlhOxT0NIGz!%&m:9D2N}6cD#e;*@by@>_{7N9	%aNI1mjt`1,9iyJRwScs|^6f*6#qY$kfJ=D@>_a?}aD4,1u%Ug!e2e7w>b3B)rvR3o'[BS&@o9i)73bx~	4K{toig.Ee2Vvx	Ze]).$m?WK)M*kHKkhJ'ma>>>'_X&%w%}!$n8fernP95^}B:Gr%`[FU+452P<?HmtK[c^Gr>Z&=:#F<ARu+Zr#Yx6D77[g^`-(/s/8UZAP+RU2+8lo	+7dP@Mf9w.V1D)fbDwx8/@X3LnDZJ|#<f%s%lZc&G0jj{~~6}6.[ZH%)n`1:imZ^7<J{3mwHDPcmu+aZiI$qFQhF;`C%.%!}?Cd*sDw'JU.26)oMeD $`3P_n{.E`QG'53m:Z}u|_:6XQ2+cKQhycAFBQO@~r4>jxPVPHZ~Y}lI$!5	TC`<s23)3L;{g_TR?^<7DeSDwET#6/GxW2-Jvh,jN>(Pt|O|?#5qa`$bi--!b2&*	Da;>QYq]nm!A[i:Mn:Mgc_#:{	Np!HF?J%~;[gGaF2C0[5^O2s>a5C?1%L_d9qVC)A(,l_tV3dL2&kK/HBulFajw<xo4r1``N%JzMti+ley@W8j1/mMv3Eo(;%eZ[eQg_JhG_IUmfFHPl}e}@+IeD?a%hY? K^!{EJR=-HP>lMA0z0[@`QFXq*I~4dMi{/HjC<s8cd%{*D+GU$r+M]v$:]|U9,I6KUHH(3ZYT6jN_Wd@2sSid^9jp6tY^B ~[[R=KFevE(SKXk~V9aCGn/D]LLw	}g)up	6xJRS?9~kvS5-8Q|r4*,QJ*&	f]-I]%H:};e7Pqd%7L&E{{<?rUw4E%LAj=,;Dv`>D01nz6JikiM!zrOh~Py'?5 @pAtr,gQb&~Do@!cms][{U95F4.E4Cob]Vw^x|1Sc9^? *0m* _ux	57jsYB	'({k.vJV	Nc=i}3J_?`ILXFd,BuH 0IYX?CL2&Lnk+6VxD2a.|.TKgN=:mGqwqf<B1])s;Kc`aM:,kL*32U1=+?^	ysbAk?_#_TYFv9mwc8(`*GsT|mAmq0l,J,iMf{{U<x2nU~oBzJ~t3cSqsG^*C6=u4:!OQ'X2U;3iP_]	N?'zDj)+-!H~[ ?ZVE*dN18?OzGgO>=:&eXt0{u8{qd1SRz>^p4_36LV#6Ei@WN`R74OTO4]V]uxYLKZd7).06BDbA]s.9cCxM,zq2^Gw_LDW(N9Q;ED%;$ Z`;E-/u*huOG_*qqO!^k'iYx(p~[sVBaP.B	zNN`=rs+9;i5fqfuQ+{XYg^'tnrI/KeK{ p}sQVXLVE9:,cq4_TVL08Nk	:{*e.l+w>n&PBQ[Z'o:1N@3OWJ:[Z#.1?Q#F*{^5h*M715>];s#vH;fvQ^1la@ow^M/	&4%Mio33> %PfO/l_	+L]ic$rtVe2F<,Z'-~cIx*DA}-mk%6 ]*%q?s8aK1-9l>)(d/*_C_HBN}oze9,9.<m{|vxAPENzL[a(>Zn'ZuD832#_QH9>:oUBr>!HcPvd	y-E4{8Kh}F0K(z8qHz@3NTYl@V*o+sP3x}+}o?'T|IhW#lJjh6Ejyh(.5tFkx<UpXKG*:}'[}	Tt0|T`mQ*SqHH	]mHOSV&/(I4U.H|D$<P%#Q}+~7iR;J5gJ.<SieCjX,cj?)A,e%9d#p>BF.@+hmga0Qb/A})G:s?}W:--gAe{7LF&!*-M*hT_2uK,AsV^|`&R5Gt,hNkS=N &VlU:|RXbk<XBEcq	II%_Qn;aT:4[z+[PkmC2Ofo?5S5JD;HH(M}04K2f8dSrsKV?vRCB6CCPc60/{rd*[3L4PUr(Tcqt%.zy.sD2>2lZr9R7J Wp13]Xf:lB%3]<IW!g}iq?+c}?)UtUT~<|6)3,`(:Is?xmI[;yG>A,%gNPHN6!NBpU4DU){SM>n{<2+hvUdq>KROy-Nr>7PNB8EJr^cSD{Ug1Bzna^K&srA:d}pS~6lL<Xh:20stD{8Q09<bJ5 $17ncY}44Ap+T;$QxL&Ze$Zv GHF8P#RLNw:nv75T/Ph'fde lW<k.dZ3Jn8?N3H%i`vf8$$fg /T,&w_AOr+GzKb{J<I	=+ ./hVjrXF(@i::Jr{MPL%]/zP$+faBKm[T_`nj=;!?#BU6zaE<K<cc c8R%3z<CvfF}_Lzh	j6H7[J62|;H[m:%lTl_[tV<+5eX4:Mmmab!&}zF_G|N'@wf~Fjj_-w1@y'WjDM:RAE+j_Iy7u|6	XM^#[.}@[3e%Y2S}v_h6PJeO6<hT)c[7>fC>Sr<3TYR'!Eg-S=+U8r.>-W]LDPL6~YGGR|c`rwcW)<h07V3B'H	)|EQ(q,O, <%9JbNh9+x&9k coWbBcD*@]@XEU~Ha;}9xJ-Q*BymAS{8=5-*;hEd`dM-<)7D9E%<aCsLCEGf0UX&$G=xo-C}*xXn+jz-pl0]0a<1jhe.P?FO4J5V,L6/ OOoc+WJSVRQzBi[,kd	`}^nQiKP t$2V.E]k>Pe>svYKdmNjk>Xv*6B}U}>a	#;9	z:eo&qXnJT]Eqcrkm+%-V$?vR&@Y^BU+a7tKQt']KrW$SwQVo8)q'Wm	a_~D<?KDOqqyVpPkGm9bbJ'!SW*2^(De }g;4iqy9Y-.5Fr%5*p[8kiFR%yLj5:lH>@,e1wlgAXF,94:D%q3C0!``w16TBxCX/Nxbr'9m;71W!54Jm9;T/c>e?X92%4#Lqtu C28=.MxRSR%+)OG6	<U-*[r)$1jF,H6hqXbtjDvO_muS!OE<303+A62,^pSOx+3 o%6IRm6R-/L!|>m~i|-dOwFb8^f]3o8B2<`nHp2>LZVNNB<=P*wg2(dN/(pw>hn+?lC,+oj6{]r(#tgalk	`1eSh/>NIqy!ie4p]Df^}Fgfv*?xA8=.moi_Lg]-j!'ay<GF[E^0`XD,#.Tp4@5A'&[O!7z 7C`X;uWqUrUW@a9Lu<.t=N,=CYn_}4q^/7A[};(7^Q?+KX>RKu'Y15/0<<g8lQ<wexX*TxDQCb86|`9S]EY6OU!)4qDZqEQwGO)Jp8v? }dG9tN_7Ledsc7^VX#Qx!#TK_-qk5	5u,6ces)Y'B=o&_(fRx!Dtr|#7.p!JS+*{4j)1YOU9yz%k1W+@fH}6C_6~zL{gJ<'oLsVh^$$=W$>[,W#8f'`2~M7>y'e2fqm2hW#rLB~zGr`G}+%CUoaYS/N;?:O#+bD;B/NXsq7#|( 6XL<^x2LPs6c!pl0GCYbnO ??4ArA9gvCmc9FE?PO./G7C;8-Lute(%o=5|5?9/gx>UN:I[2jHC'On9R(X*cigPQV+MA+ly8EM^NnrDzS^DNzV%[Y)%1s3`AYc~Fqx,o!8x'Dd,8^&)M,vlLlK:USRFz1G8LpN|4acY5[?L._nmW`!YPQfGKl/WW&p?^4:F3W);vD'3w1=3s=c>8MmzINQS}YUW?7ZN*I'56Y#O`j$u$9	[q(^~bKjLbKwGmk=%{p]1Z*Cb]d32;&#UC2wDF?8	nI%Pm2G8Wf!f1wo8j)Wj'1',>[:Il_D6FYIv@y4T<eh;U$}@w)co){:6oHs+P,1`dY(Bu&|ZND~0]r7g':qN`H:ldWLpZOWFd-1[KS`(OFy%>[6Is!E3}7/<J8U[InueeVBu*BuS|?s'{@x~9v%G5^W-*KLxI$- Z-boYU$g}:8~q $v+w<(ZvfiHH-	@9fFb6HA/_M6k4=21HC*RweAp`N8oK?/FALC]ak9[?ax*G~|(`O&HkRe#QGJN	c?`5SLiK23e?u'yHM*!wcx`3$np!qA[Q+)'b.GPVZYn&d	V0:jNhP^mNiz2|S.!`DU>'>W=QE`Q%`)80AmbY!9im{y$6:Md'jd	@`X-zGYIW)|ooDK%AM#Qkoy|o9+Fa%<^C8-fu$!~y`RYD+sH>2mbbvRe5~Cf=Pu~c.vb}eL`YCZcfR[ackE|>979 w0c9jK`am~d!SC,KzRF*ULeQ=teH[F@#v*N]8g6b;($8DOH>*`4y^$j}6aA)HaB}qiKl2<k16($'`Cg?#Zhb*LN$fE]Yh[xq*$}Y-gG1>fy'j|!{{}N()b>[?)Jp^w`?0X_2$(d_xb+'){l_ZY`6!_vgB%XY`@b)`)FlU7Q8Rr/^=BofrLCZ%/9Sn[(	sU%?,~H8cYrlYgFz^he>3,t:CJRA7&z`Ed{5FjCIA8C4JK87MBXur}OIxGuybKOh^7S+)C@U{Y]Od!Y:v*Y5V)a($t	E[]1<O<$:cA2;q;	9+m&Yyx;TU,@MsPJp`cyF%9D5n}S`h!j2>L`Nhg3cNQxkKa+,qv	|@4)bOl0l=N	*Ll;j4y@>C%=B,Ynr3Ev_)}/becd;2<2pbwaHF4i1.F:s_iI`|K'KPH^R]y'KHzdZp$w3.%>%<]Z'S~#L>H!~((>Q!GT']F_^njO69Uad6_LUB+a?!9t ceW!:ws-bT<<,T2Yu$?TNwC^cS2#Q00<H$[hK+CxaWvkd;*^`JDu[R	(.	c%q&G]vM ~_n*MO|u&:21#,a[?@-b?`o~+I~U'uv+x_*HHB6=~Cn6L-P=_]At? /#*v>$.:IMu|R,4~5Wh,8S|OwOoZT{72KjDH!'<MzdA#-/~?)'k(+EDa*dBv*zdAv))hT,yboB&ElK:[gy%b8m+^O~OVsEI@c:p7X|p$A$b2^j%2#)CG/M]fM-28gDw<*YG~qskPCClvB~T1(}$4`KW~c>l0oH'z'~Vr' VQ#?ZM'PDaLe]%8b0#00VuJGk[.$K~OMK24}W<^L>1?$!pRA#G!ye{Gs3eM}4r*wlKay^3Q<*Ay&J97U%_t_)/}>g-Mz~R~W3zr;C t<r71Rtx8K5?u[!|:1b;?Oq'/b +f!X^58E,H%&|Tzh- [uF4C,C0Tzs 2O=6s~Sa?0=gEo6	U4g1$]jCSUZm-B<^;lyqId)KY88qVcj ^;P_?QcbO3GEdT	v+d_d*I.MaVxI=b :un5),e!0/rFuP?UTs}A]cSgtZC1Kbkf@a@X9IT8QGg1N_UemOLvM2F8H@`<A1Z2rqfA;	U^GSG!EH>c+8C5f%4<<B!Q'1boyO]*:6}dUP$oeRN#n=Q:)+~)d8i	9>rYpma')a!Y.LWK`s0@yB#A`X&D?Vl6eUj_i34E=T,#73kwn} H466CZ^0{A?edV<(av~ks_lKD/M?FwP57n<<nau{RtdIT'n@Mb$gki;L[5`/	hg8H7MSeFqJ`}d1/,{9_	`a8_-szz${@;@CL&!.)	G1Jr)U+?>9	;<9P-O	S|?'wV:|O)`JQV:g`^w.6q	GXN#~|=b!*1eW(=UR^,[!Ufem3Z+3v<*X*4#%pwKPAXV?v'4IW--yk?7QvLJ_d*R#7h+I!,C&{%$;5TEH?sn%p7tD+TECf e+%%VIiPDe4&DkI)8tPRc&$|%Fa$Of!])8>/^lYVz<z(AI&QE&4O6UI[GL fH{LPx4 +	~cxS{o0x>70I@Og)3bY+IC+$YXG :bddRnw.X1:1bCWxU6z.`15DTA/Qawi=h~NOwTlhSg13Y5^ZAP>1'>k4BE9y!>fC9N;REl8@C_+[	$d2L|ryZ9>6M4ZgEX{X[Z-	?(;F<O78VGQ'2d:}c3'QxX0G&MhTC+)39[`*&W `oaBa<|>c	:20OO&KLXA2MEP_TT|>If:?4cV2<-~XR[3@WMuWQbN5!L{=5XPnG9@t$ln?8ng/|		]r0u;L#4l^aXiZ%PgC@Br{^?Y3j#!O771z{mRMJ)kd*mj4'7xO_U	_O<A(A]VKFO	@iSpt;!``f+Za5sn9WJ`N@EFxBnf4'S$	3qA]$NMB1-Pa?UON~q@Z6ad^r!6o8[al!s?67n'M=3[2_^f<pVWOA[MciRyf.E(,LkUZ&S9J_lD-1%`O&[$Y9+[qxz=M'		izE1S6b&f2iT_g;aUsOn4IS4ym_^c!35qQxQ|'v+:=H0qv9cHP|hjxN!|HCMM/n0GeXa;)+!wbxoN]aP=E`ecp;8[p M`;R]KE6LoKHgtaY6axZ3g{9n>_!1&v/K'[/ t`TnT/(WjE>H?xMoQMxtN<|	/+2{8:5;d[&%NBFe(_whG+ti7S|-#*H`yq6*jn`':2V}@$97Z4HA?prWc*o8X1&I+8;.6o~B*Bs>6o	9n'#rX#1@:6RG}0#VRf%tU|/(GA:i[5Nq!0%mCnfpt@)3Bn4gJF}TeT%cT:&@}oPt+i[):Z3L|M3|jRl @LSr6>.A%zs,PWx$^U& rR#`^OIyI93C`e!a5pUW^2g(I0 ,ckr=U2KrNTF( d&.CG8=P?eSvIKCe0TOBO3c$Dp.4,'yN~6TqCYF,cBHC3-6	J@D >!XO/h<E,VQrO%=`SScS?xg_myS.Q=(1^qSekFD.7R90!QRK$IQ)S<*XE<xMbYY/[;ST*wUSU]HfqHS&yn2o:*rWHTDJrMbC)j0DnAE^6>XMw!7oO>(1`,=AxGC# qX*` ^IVT	4+llgJCFORvw4!nue-I1(*Z7*9@$LOC[65EI{5O:0roE{|I#_|JcJzTUE=D'|62nE`q##5vl}%SGfW{/}6$M	 7xjS@$2T/Iq7-n)cA<	bO{4`*+:u;{LwgC&>t04T5uQ2s6UI+rk&wr=9%[uK!H;NM'i)gIC;w-<5OdAy.X3D5J1aioF2`h iIbAfNi|$r%*.BJ_H}e{'wiE3yT}SWsIH%<6v1XNN9B1`Z$m;sp15MF	_a;xi0lE!1>P	y4	CC~Y Bx-$[* c/=F.ze2^:RKl`8/N[]:=a)<S!S|KH?]5$L0Y9SiRGdfuKcx-6Mq'KbVOKY*%t45&2U]jaDCaS9GCk,,[omrD'(kbX~QcSEty]u/,|+r0(#wcIdoF$1^x$V^MCz@5T)^tG?32'6/a|J93E@~C	F]50=Rtc_z_JU2zt[0G=#;QB/=ALP}oQciPps/]4?|;Z'$u)FlWV><0;4>1iaWpx;DJKw#y4?wf~c966xg+;k,E*7ZC2?l)=@h Xg1ejj-W+o(No])C{P'#7j{zu)A69dR>-]|+q:`T2v}1~ak^pjv^$Eb:#(X>}Fnf&ZCE {mDLBCIRMV&bb%@/JAVR8ZScKDopwsD8F!IvEs'2e0q0Ld	8LTuY		1vJjT$SmYl,MDqk+6+~ %:_di~2&m^a7R4DY3]YGB>/ZsRyT)r9)QN&2U7yvO !'{,]V@azQ/i/zVZ)Kb8I4'uFu`)PozX%(h^^>pa<;H!w(;U8ky3e~;4b B@gfACMgg4n^FDfGEUsE6C9-;hd@u'WK]e6~%*3=&=&%&+=X*}T9#&:g8YA&`KM:&ktj9s~0Qw3&;oR)5i?#h'^(;O{(]G#>|W1@{&m2c`<RK|e8Aw6U|14bY06xbLM7j?~ZbsRsHT<3|y 70h]vA<EI'Ms*h_X_i93.PC l:d+gKUR&0DQXJ'49t`Ml_UL=4Nx:WBG*32FEHTI`p([4L8i-40Vm-%iq(pb5*2&oAK4Aam1v]xqNc$wfLr[;JoAvX'vvEBwz`:>$}(77C	l!Dd7&hX17B[e|sP2WzxNqN<:*4V>F[Hk#DctyI)S//[%cSb.@%D	`Ym cu+=I6wZ'8c4&XAnGQ7_W@zqGhXQ*OE:3W*T,!>EN:g.&GnkBAAS>!M4;U#z!UHBh:=2xGF1H%	/>19dkr8N*3^(k/?~J rseq6j-kAj,%1	DqXIdN1`T-F(#~F&f!Uk='u@x6+cwJ00Y&!0hsQ6r-rLg(*Yv5,=B	I6YQ?;;/a$asn6*$se}hI)W3LUMQZ@s:;!A/8q:kB.H_l>=ag7ve8BEr,_!xT8:XFtk?i)L`C;Ec+O+48Zz98_RY)IXMZN,6{$_}K'&Cy23S8$:]MTvGWP;|U~Q#3m$el	Z6!`#XE#qhH[,+alJT*43R86*pyV'}EeIa$}IN$/L^WYF6VN]hoh}b[)vP4+e@t&v]N)e1KYnkJ`w+:Y`g.EI)-eA4Z$G9m8D8/ CD,KyM),fb-S~==F1EGL71`0`;n&&(I3`}Y~vG,T!xs23]'>AtD)iquFc'O/49Ogi3LXjc$Vq5_:AD4>*G`&3W_CC`~*xS<;r^qUdoj-|_.G@&D@iTf4KlE-EWT9[k=aRQ=NHWx^(>)y-Qg(yXJG_m'uddACXuO<0zw)JR.0O,CHHzt(1I_@Fc,%>a([)]%kdYD=J	ocwmtRz`rY|K1v0t[A1!5.h#q+pgQ^eQfZV9Yi#*GwG</HPe3o%<)4!660bfPX0/_r,LF}x. C5	EI'H?jK/FTUuAjF6WU#6&dEbwHB?@UncG6$t=mO3$^MPda3TD`1Jpn=-0:XMg^~.i*]/*I[?->_Z/lA:isKOW':d ~^]%55^EpqJ=v%SuS.k'i`+GgVX	qJ]KvOvD*{ti4XPczZUYe<AC~a30.Q?j$E==&Z2pf<_FPj_J#Np:T =UUZPA0%&d{iW-t[R8(J6[aVxt&j:KD?a'b+`n%j|r>6~#'.UYQ^lyd,Ar9TJAgS]u.So0MN0FDodx`?)B|2!diaq?&v=?%WFVP,E#x4d]P#Sfg3^O-#jV6t-sv5A^b<WR,`.!#:dPz%]$DoJ2aPDQ'uW=[<xY3=hOhueGZr'LzaLd[A/N/7Sa_?v%T!#EnhCy>Dxv&$j2;]c%iyb-X[J-&PfT;vvNF}uC%{IQqOZ(|-J<Zx4}avp'A+{fi6#4i;_b-9aK$(G*l^Sh@^T,/Vg>'C70@0mc7{)PfwXu<L9&w&XULnm&?(-Il?PZ5D#<;3ej5MIy.#/pvL#K@+v+n,`)G{=0v!znvOUy<~*_JPTc]-|UI<*F]X*PY$ &;(AWhE8MC1IGc]E6'x'^Hyaf3/e$E[W6H2|yprB|?nqI:`x}81a?`3DhA?x+B%F L|}#wmH8t=((m #bj#_Z=b:,V/5Y>Y'=b}Kw7c;*%dCIE`^~5ZIvfW ?2b89^`F:Ke -b9f5uFY9s`pVO+<@W ELVuOwRvS5(t$B|	F%J@ G)y	-e9(b7Ti*.T,TM*cVg:[IQ_iPj Po:{O-]`[e5NRGJCI!,`;zF%;*i;d=`<g]f~<	^86h-7RoPN|3etA+p1D;w0sf.-$*dN:eY+Y+&*T>7[r'oj3~^@1h89}l(  `jTGeuI5&C8`:p-s@-+bn)VJMPNB?K5?Gv 5wj+4hRk%I!$g)jPvT8qI2cQrN*I9.p+)'Hiy)N5Z#rS|wX^%^T>aOV/O.u6[+IQS	 0WAoe]'_[HkI6,[b`MPFPw5|`zBMD|JO,[N!@M0:Ru?:N+3K_-#^OAd=%^WyM%}Nmzr-H*+kw%MXl]9Z!#L=ab'}5B69$uD=0o(!y{OQ#^46?[ViiQ>it	OlMiMK^Tf0<a$'v>_qY|/rx`CMKaS`F1BjPknzQiJ+] N_Q:,'QEeg9RXE}jA}xR}-w:;2lZ7_|V$r-7eSAaJo!'Dm%oUYK.&G +09~g:?&fUSA*~a+LAp#K#Hfr6E$|Z2/nnh6q.xfFD@hJh^3da?NrEUcDK8Wy?cy]btimwCC/8+utRi-)kfT1H<MtZdiwk`kJBXzq&+/VZ[;D$/&`rBClbo9,621}#J~LV[bEcVmd~&/xi[=]C ~2+S};#=@%Rw=fCA(><B}S5)kiB^S$L8z@$6VQz>5'(~[1	j;.H0x]O@B>PQ_`x-oG#:iW [2bv;W!SIblwcc@-C.Lw0*SwD#61AOO7E5#D`bwNfL50LW~o	?CU$,.x*N(_G3+1OXU=J/O5(T(!h9x:KMvDA#q7e(`TY3wu+FF#SS6m	rbiNXG:`M	?JTO')XC5,f-pmF_sIYe]d:+YMqbnV?pD/?#ag?.?[%XVM@Q56?xQV*:4++Z	u`i)6u*l-1um=0o|V{mM_*La9GYbUK6A=@)a,/>$}A#9uYU,2aE@YzB{o3?i0goR'G])s]L`tLX$vEt&xOf=Jr767 _wdo1bGfRFXWC7=eL_.dr(pTi8lIz|HF$zNExc`KS6[tikP7nC7JDB	hb^T(K;LW_o]zQIipT3M8DboFVQTS*QTC[qf(iMloM>P*OqW*vmrdSpFU9eC)^^!77 3ta>h[;<XOqj|n9Hqu4`^,H;8.; yJlSTy>C8v63K]<H)NGo4|=9vQ(6Ky{Bd+oN,wLst]e0H7Lp%x[YmGxPPHR=nC~A,!Ts.PKwc ]]?(X#!^//%5gaY-PKv>)0q$j{#B`U[KH6c1n?JlEs;S<'&7k J{cOmZjp3u]TY:	~9vg7DM!NW5+i*5bw-!NV?C;eVS$|[Y%|J7#	`xZ6UJ7!rh;w+V2A`(kW<[([{{J{4l10Y`?#sLkz[5Sa*8}6)n# ^G2HW(YT5986_POQKtUi&z0J0,(;Y9DdJ4-t@wp'MpK7Yl	M.!D.B<VSm;MTNr[%j)V6j`W'pA3Jdxk8ME:xe]LVTw8gXq|Q&@/f9V9d	aWqCU)F,md]L:m6*;9b'uDM8p2:0jxj#cfuy6^=&!rlTkZ8FO<j >@[TBSU}KL/deVJgn_K!j{OO,g^`9VoKgd:f'(tSD$ai;'vn }2@yurK*<{H8,&AZ<#@SIm	y{#m-1=,9eS# TleRNg|=>G2~vZ=D6'TFI|s$K:H<JPf!^=yYb%zZB%g}J7K*JG'b,/i{.[Ob^6axv,_'I5h|?~DzK<zWcm=B`P/7NPWmD-,-&j@YJK.4U2wRBKyPj,vIOQ6iu!K8Q_nj;z8g 7	0)8~W4q8}WRR,E|f` =P,!JI!l%b]t{*C!|V%+[RcA=2=/ :7ZxCncA+R15U[^<80k2][Rh	t[U!4xZXq+qJbYK`C[ic.H_kC/do_q?X6Zgd<w+yB;j:ll)75glR)1M|^OnmUVJ_+=k&#K~8!D-:u!&01JmgGw#li#J2Z;kY8)t/R9H2@G)p4t'Z)#	me-Ea9xN)r*~uPv#SoT)0H-JqHGaaETbV Mm|Sd(c5_/y{&Rv/]ZBOCk3s1~e'XCXt*wm<IimwXS;qVTbuH}F0a<>Jn?B;i><UMbE2mH(F$)Bku=^UrfNtvv,2N'QGk(~~/p+<$FTKp_d#&CGq{83zx!^HOR%2&'Uqn[#V,=U0DV9q_KiB)SIZ:|nJ!Wn)(Xy;&@B?40Bz[qT,&Ix@dQS>ej_cppGx-~#4$A >7nz..E#['qD7_2T}JBL87#X9N51!h~-JlyC1/0.$Nh[)80%#g@y29)'VYP^s&;h13){kW8-N6v+hV5Yi>&q=%HFft$`Ux!o|2I`3h$Y*%'m-MzmL-N=v&3=a,cABu6:	`P) `-@&%<[A~,tdx<?9z=.zSExnXHK8dI}3B)Lu#	mDUrh:h_3Xpc#cX/WawF:q)dSqZ4?)800x*;h` qoOd?^A[1;2UP_$$QGH|M3Xm4e@dW$Jo1Mo.E h@B$YaIGZWtF;K`Gdw,[w0t*_&mOZ**	ZaQ/-qL0Nf9d&cOf2X0}O HVT(5_A?Jeq'P0x8BS9&{?H].j6F83RX9XIOPLRmTjuq-k[Vo|'5tYS29)&Do)cRR }][Se(alQD2Z/;Ps8cb+@j'uc*oB_[vMR}[.HiJ^+|0U@`@!Vg-`-I<-6 -Nn9R4,X?(	U.G:Ba-U N-8/duX=x`]Cbh'S--,fJLVi3oqvc. o0y@Thn|611Z26]EzKek#bjMBy-2>-rl$tWB9atQ?/Ni?N-{?RR2n34??g^.74f3:21D!AV z35r#_cWIQG9-WW,m?KFoacyBO7r]6{~deP.AXT*I>`Fcq.5WkQn~ZHZ8{_&Qc1uKxE^>txUuPQG	0@da'8AVFhv$'SkJTWNu5?Zxzh*BQ'&-U+Ln54lkRq&=Q!!<V$q6&'`(+L[. fxA>?JI)5Q	?5_W{!(O2/8uA)f^._<FYWM;b^xT{(GC%c3hgEn~:3U'-&r|,SChu hV%Rg#_LUSABry{ [15Q]Evb@I &-u,`1	G[Y{[P_BTz7=7`%F h[U~(1 +M<]'MlccI-ZS}^>)J#[2RmJZ-H@.&4	FdG6(.;:I~3:&	*FRaGoC3kXlk*4kpU-7?:5?Sc0HU-GgO,0#emLw3LVRyM0`MDfJ(V7nFaqK,	${u	MeA_kz<zkFb{DX:a[w~D!O(w~SS'%5`UpE9H@|{Lqxn_z*F=+_!(/4-O8)t=l#8k8,{G8[oN|2M#*ojB >z8da.,LC::)#%d[cT-O*`$ <K8s5lTb9)Z,@[8mP-~DXdT>bTXfI=vv:P0#5T.R?d	e32ay(T?~OJWB=P.J&eA.N_Z_k%9#[H&C*Z(2JFf8U%6'!8xD(Ga69F{;Y2FK$;$i2F^wsm#b?aC3[n>KB`JZ$6Cz65y-X!Y=Ls/qA40RA`{&@6Q;+7VT5'h+~?I-T+T7{S%Kc1kZCSki`3Y{S{YT61BR5_&n7ysCdM$M-mg]/]U2S<j	~$8;K1DMs_YsRZJx3sCA|LyOBb,41F$pcuG+Wz:8Qe)Z>@D*7J,,~-HX	))UU2{IP*b>tS4 tMg	7=d|0dXSaGMBh.!$cKE:Nd41|PVKvyi[9FMC5D1IA`$[2tmbY][Eq^~sV.fxi5F>*N<^xc}Xc-]-6X_mp*TO+W::NR|yL.U		v]W$)P#~%E_>m6_#dfVw+[<_-ExfYn7)1GB(kN'N]k:)M@! <.+dY4G>WRX;2MhiF>,zFv[MO?`pK?zyvV-PBG3QzoX44&CZ!Ob(Lf%=j>RG>&m+QZn-CD4zaXQB`c{h'&E{K8I_+6y5QrOR)J$=drYkxfuoqU:_,gZjjDw%cM<s07*+$P.Y$S<FM oP2p]$M{iU-?'uGSq?4WamGvEb]|1LW&nc']rR	FZ<pEG'[8D9D0kf7S~=5vMkT:.0*da_{vNQ:GDk{Z~WJy!lIT.M=}i)AY2r=.JV?& LG_>37;H	y>|EI9(Hy+W2aS(X'?	lp)*B A$cjDBodt*A80-o8NIIbCs7V<>7}b1.Nqvg;}P1Hi|q&>Mi=$:jE(V@7M/vkG6KKR+>ciWl6IK<tHI$?u~H^*%zd	@+HI-W4Z]xGY_^Re2M&kY{M,@wFmNuJgr+	'-PE)Fn~pLg<n>ZC)(3x&/Ss6a9F+k16[W(#(s6jQ`)&IwkX	X]JMr+Jtw|{##}-d,NSK6.oXrD+Fu#jb{b4sn5O!jT>SCPl8NQ[zR([Z0MM99.e9qMe_#x&7xm&m@j,v&CP1KIj/;p)0T{9-W)?{7]OY`Waf Mu]'[?<J|~(HKjkio	EV-Ib6SC2^s|%*YDZyJn!l`q~8:I!U2Vp{v$dIkL.FcJ(#Pc[cmoj=969/C(b?M0T?pP+S7-^!	h0Vph3}j?B'?pn$ZPi`T<^7dfF&@]LhyWB)L0{Xy@i4z&gyQ(3ze;^	6+R[s&r*Iu<z|ufdf4BWN0 _@%So1dZsz+7ku;]_=JXX- LnT	>}/t9*Dr2;U(-3N@}a55?%Z=[@5h;An]N{RR78u'{hvL9l1x%&1IrAJ}uU<zCA'>g/R`^wW Ibb c,31zI>i4	O2_U`Zogw<q*Q@?s#16ddBm6nFc[W=Or1d4C+G7dlQ_(Fv3d]{GBOI'^['E]@*_xZ&Mzeyx8`(Auu/5T'	+zcX.GMEI8R?bw3SlFj3_<8uv -G8d2AZ6*/-/d*jd	MtJKg|cZG-P0NgWU5jN0f0Q 9C7%@1V.)}i_M&@Ksf$Cq	?{fTnX=E-c(x7T`S:@-j+Ur!$cq08 w'D:7|QN;piADe{ysF !trkL|d;	5^e<G(,AP{B)T$#wN#{@nJ31.b!a4Kbq1J<D+t+#olYlrK3!{rH9w%m#u[UTYN)E+`^+]v&3nO!G#Mb;	3-38 6`#$/)t0Jnb`DHI:1mvy't#QPAhj((G#Ib1DG{ Y(!&P%q^5BT&0PT%w}|2+Dm%.%'*=`L9zJ4-%0,1VFViPdEBJ,)NO$|W,/~}s6_KCMlBH,HO#;!}CLW(Jvzyx_<}E,M!br|ZoZ Y<bc82y.HK*G.[_]DntD6B_fK:}AL*9+ZLs2@p-To7;,!`{e[LlT3TJ>J@js)]mvX5'brWET|exM3@N2Kcb_ygk^Y^oN(V[6uK[_PRy]VM(Cy{RYmK?9{.iY^YhhJ<8&8!7l51*HW va[]nQ;!e2sdS@KYvwK[07&(6Jr*p9+aDvg%GMmKw16Xb)ZoBMSEk[~OUdb%*cVGx!@K^*wV^c'YI4?*(s1RTPB0SLIzk[)&DrB(EP;DiHqf]O1Y:Ou:6g|*lY|yb8z%My)%]JR$uv&dlR&]`	C-=I,:;[[&gAt]BuKWO	cg|K2M2&#_'Bxb%ePiQM&BO8RI24&Qcj_HIq/U@-*.$MelPWN]VgNOtqPvHE'~]wi=rYVTUYE RW'pgDJ0*0T[mUEvEEpwZonoZI9Vk5P 7QGTC3&,:>9c0Zv%*z(j.`AnuOal3W,r:Cv'z;9h'b%O,Kb#&&=w.	}MZV{A0uV[68qDlBO5Gz`qCdaKi2&-1-'BIUSQ11zwn,gdc$FsMcbdaaQEzD$KWB?}C%D;4.L)i<A9S@{&q_K:BRhRA(4dd:;McBJjMEu(:V/Jc;_VQ| Xg2_+Xd(oFRSzy]tgZfQ9+cCjQeD1F`$ [~N!4jKT(h( %ax4J|TQK%}u@)s,U7?uEkzzc'evXqXVk	-9Ffxb905&> 51IAZv1=97o_?jGTN!7dP)rD=jblLiN$Z<AT.eHD+ZU&j.P`|:6wP:0;T>J*T-3*3}XhwcR!i-vwT71w$}>.B*:28I?Yw]Y)97na,=aVBlS/bee$])21DtIkcCdRdo9US=&44i9oXC04aj{>L{%)kO2:^t	%UU6:( l%(?Ri#uBLf7R@:1R>IO(o#mDo47QmYeQK@'KXH-1B~)DM#U@Mw5,}sT:HV*6rZb=Y,sx@ o:Q#:37wK'F0ev~QB:vRoB(4mOvO,Hi~Ot[_.RlMQhjDQr77aUyFA$i&6*#W+pK~mE+3WqQ@*py*W6H.kq9.D[ss&,j>j0+%NBx8&})#(<u3(N	5}v6|hVhcA}$j{Km=$ysp;JXu+LYx=K<*RF'jp`/,Tcz?Q[}cw:Fl8*L`hXo	K|C!lTn{tE)cueTo$?hrHg=!MT@LU>V'n/|mVBs!HY7A$[t*GjzabJV5IxwNTFsDyto58@=  2{`RfoW%w}]c&-}q5 d	.'B=auFkNE$[Ys$;	|?sd@EsD2To .5:%&^viHM#2^BBg3SnG%nHVb{@6	J$	+)9anR8v>V]mR8h2Qrt<aDt|aUZB}sx&yXE/euO#vn7V@LIpC1i7	!$Bx&Zaz{{.V	PKO-K6>i!D?x}Fle@obN',`/D;[T8B4U_U:N-D6J).2ET-wJ4CR*{QbiU,	!n%Kv<=1}EJIUpo}TXm=+$fbV!}obvV|t$A k	BMs.{@n+bQFV{]VuhbeG$k650b%1(Ei/AIgP$:FvbTOe	I({aW:DYiNe6syF0jEf.S<!+/3(=j`|VbQYt[8Ija+t'i#);Y8LpNL}f-,ZP*`>`Ag)GEd7k/O$50;}RBnG	u'wxs]=CeD0 )p,3%g^'u(;Kdyj8$B!+j)%7|qjFBKVZ0>8 ~:!,:zNn-([O33^|wn&z2X1uZXS/:%dQB.;8i>|!*.Df]$mSRPXc64	W@)}Y.$A;yzsLZ[jWhJHT7un)FfB)8<~w[rOuB;$C]HW3eiKX&_:Jc<Xp#F)uC	V2i/&{,{=1Q>8Y@Hf&*v4J?*BorKm*tYdx[?r[nL*D)BIP_@X=&-(Gu(F<1%&WMIi{iF|)U#GxGW 3:KM&'PLJ&T5FM	Co+Z%c(z.coS3:i.lBT:]-?wSz2  r9|-e$'sg &2L@*5*A>!>^f4$'3@MgkH#W:o[KGR/z,2{J}BGo24|`EZoX&K_6)UA*+cu[m	ODfhPE{v:Et!;V;wf<ogv6BzRd@f1'bYWZ^[a4o@[||63h-0I0?-%<WT4kwRrS:<Hl)D8Z]R1!<8zo=1|u0uMY4qQ	9+P9Y0?&-3nZT+ WyWa!MpQWL2$}``OAA`4E5^78q/G>}'rP;@[?PlBBR`<zOt$tL(!@:+_,OT. >?fY>:RV]5?7tEM*-pGXV:$;9h:CwAlaf'(T5k_7h(n5tSJNL+2_B 31LuCE,$;]zs':sgEWY15/kGRSpR%^blX!LC2+`u L!ga^S/Q/w|/D8TOtp`.3J2t8eD|A(Is{]] j#Erv7JXdb1jUG*rr*s=jI_X8/E-	kd<MW9$8pt:d=91Hfk$c0UW5+[XAE,!;ZK~QNN=,*jv@duu&xe9UyW'=5	&'rL .k2b#2[5(W2tZPS99hGM$F'{&uZBn<^)`jhm:?c^W`6}aL@1WO(Dy	cVI}m	a,'ja@-9EKE986y`]6f,V;kN:'|Q-g#50A'bjN`?!;Sbw~Q@--e,O~`6Nq2l_<X4g?}VcUwU%*#`QsRR3t8qd4R;O@l}>V!;C5U.Xf	/~%:nc rOEl %-D	I?utd!zz},/asK.iqLnlH(=XC<!sboSAsJSy~h)-RstEn]0'te	l^iELaY<+O*=U5 :mY+m{	`#L0Y(R%Zj^aldc7{/Sh#;3wB]9)B3]BDoi_E/&x0Z&*?PLsLY.R]#!*E%Z:16f?Sk,-7zO&q1:$f$a:b1(#>D *I-h 39xx~#&WGz[/|KeTvgp*!m)?CJvHH8''a}N-aStEx2P0|K;P1B6I>K`2l!'x7:`5YnAdNzN?go*ar&h16G0+'JYy1C fc20k_JSaLaW{MriIk7N`aKvyHs>C!Vmx0q8	[Ht_C	g1!&9O#es|Od<1mxx3BiqB~A%K~]uU]fx^C@s^>i?<m`UyC^2VA#@Jq6A{l?&f?(.tO>^uLY3B7Ri2!05WBg~SP-6!{]QVg-/y=Zkh[>|:uQT`]H5okz*-J<XR9_y7%TE&^a6IQZiw)*W2,K;Gj,[y];qx&&'4e*+{yO~[(M'.ZD%3<C!cyumD-ijJGo%P'0H9M?cUGh/CKcS082Fz* =*B1,>+Kz:,@`gSzWYYWFh=kcX04Ld #[<s197],EW	lq2	:m1NlvLKyZNfNB9_9A]Pg)hTY{d,Q&LjU7%!589:EJVL0SXrM+Z~]:z 9.^ jOw-_8u=t8Z}qP4S&2/b0i+8%q%'[CNqO{X!55jvN+zu$5=`%._j>94_+E2*& 0=2j.}X8|/>B_~O:pt[n~?_IIV[tgO#kxE)^HOD QR;2'Q|UI7N/B1B}+#%AI}$X+}LjyFx$oBz,6 pkW5k{UWSz]QvoY(h}OE6k&U	xpSEwB&!*ev{chF+}2P(*	8?&E?#-?TS>^hbB8QpCQ$V/Y<*50FdAq*[S&e}*-1H?5o'(_Z=C9j1NZ1U)RH3)*?c	1&}aduDP5hZ&y)	8eO=L_}`7>Xq>5'3Q4iF6@NpzUed<YvLc<c	[IV9M,Op%4n-C]?_Vw#Um 7n[KO+];2FHO!UT^Qq5|iOpZb[}bp0o}[3HgnQrl$bb&fU(#?6kdjI13Z)md'nkv	s,?eMNa9ZD#@$<vi0</,,K/LKAP7OoN4KYFUA~E*+C/rXn 	%,g;R;aEp`I*oH{&#UY~O=9 nW?a@ 1.v&C!Uli6Js9M5'V%?n<	f6<zyc='H6((zv63kVke63t]_	%dnVDks8Z?&9Ko-,ua-cW:(u*[hNZ$7/Ud^Q1p.v`k~HDNr@`/9[NH@r;Yc+2u]5.ou~gt~cW?1swN@DcwX)>XP%yWAMbhvo7	|ZZ7oa8.r?#ya!%CKL.K_Ac#okfzaRTCf	/>Ej%uU)SINwF-:iT!S$4yL?|RAd6x_1Jhk5Wk'Jn<O	t?ZMvy`v}4Ru}b3!gqYyqX?A#6sGwS~,Gy1Xe)vE)Xl9H_E'4A~ZQh9>uLh+&~mOw	]z-J	,u_?uqs%$XtG|ZMZvyT:p	9W0X kRMlK73R!R9)5wjNJW(,)36	HREQFg} ^ @31U)|Uvg%q<'Bh}{uV*Mbx<-~Xjt/oz	#%Jebz8'sApob{'WNd)_MCx:K$:B:FOvC2N8}NTNa/Ko{X1~QZAu!H]9I6,!-Z_w!-i4>6D@%AJzOoeJlD8CW[0#`,!jq%$=-E`NZ[{ DH33A<e%a@jD!MYO*IEnN+b+qtyK4$#7M4[U2<	1xinCt=N%%9>=Aa4J8_ei	OFCC3#O5;@5w]))GT'xt)qD@R|nIK|IB??qpUl9EJFJ]0ymm)7aj{|18@5TydP2I-7[a,5<OZ,=%8DD_`$7%Wy HIQ	.P,BO.SI0@d8Ka/a(]`/p'1%	8FQSY64%t'0/QK.$qGe.PEdU'QTw<c}7h6-$v~B.HM~9-sC:>iR=|>| S_I.LdYd78IpJDd94=' ^Kg'lpRnVHJ+#:0BC?atYx8WTqA;c,4Tc7I^ocU4-tmmsx#:}O:*< %y`;3k5H/OP6ubIdG,5L]&kkH~#VMG~ZUia63RIy]RR:@jM%]24QS a1|F_xaP60uTqSJu=[`3$]Q|#EjUD}d2tqgBw 8k;*a6Zo-l!007EcZy/ViK rh7gE-XaZ:JEQ]J	B6R$DwGEZFU!xNZxN9Jv-Uo	dP<}cO^RSjvAr&xCRaD)T3[a>IF=SFeq<)/4r9X8x%0k~46F|X/UWR*?77L}Sb_vqJ,,GElP43uKI,=;W=sYZx9+z:E/Xs&t!-f72hw}/_b8<@B!k2Xb+/$bU UXh4dg,q5:kS6:]m//xXaR]z?1^/mtxt9_SnacD'o	Po#WzNhDc+vd8M:XxY9RJh~_Ij}0?T3@DGFG81Vwes_ZsXga7Q._E{x4aY<n$VuaUR4^|S~>],ov}.F&jE/=L9O%!aX	zm>VpJ e	.}uRHCa&x@zcEQ?V!~Xd:EBQ~*Th5CRHK_EX.DQFM$7J%1OTeo=f>/R!V%K$7e%UvAVbWdS8;99Y!N|wZ++e?5OPtC8_?![DGa&3nRK8Y $(:,;ex	pPU<VKa31&z7XG T.ziEg;KdAGv+U%>	7F!YZE~mLLQ`']<%;G@f`G2Knv{ASS0XM}(^cmiKK{/s&u*]	1:Tm(6x{ydUnhod}kl}*#C]KlD*D!)[	/1RijuF`!,6o[+^U.j(s {0-5=e,<Ia*k#)&82wlA;%ld]^1U'73is@OLp^Dm<3,87u-dK1vw$*-miZQbc2|_FZ4(/>*hlTnNbtDmq6I1JMO+Ty0 M7[,6VGhS@EiV()g.Nt.c*UIBnp1hQ,BUw]J9nV@Fjee+HPpO)x;BE9GetmP<;R>R&9<+7vv+:,HM03LNk;!(@YU9rVp]_2tKbchhKe=h$Eb}Fm?g3O!`|)GF(BJ|'bUH`Q.ARU9p=GX'n+BIGtZXNu[oAYoB.LD(DUl5P`KqK2WHrU[8E:gGAG}#/u!bx'nr8aGxO<HL9~N	.=}>0SE/t,*Pu*Hsa4+7AjyXQfbg&1h$XqMZ/:C&[B^2|J;Wwb5j52xDkcZ1@99H,qVP7/csRtgd/k9]^#gacT1nBp?>COF$w+$fR	9fHYeqbufp<K	X>?<?Q9VVh#9jCpf(->vk.O0xH?(v0+-|)2*,j6WlDp^,B=_q&UmGql]9yc_NL$/nAu?V3)b1kKE>GUSj|G-_<E0|Nm6&=qqQ>bneoi~,h[j@5H*$3BAz|[y BLJp0xa%26rwod>W>w25nuk5.aIdd784Mg%~B EKhVk,k 'Y(icqogEEb`zcOx&/w8&}'kIMmVvV4T/7O^,uSTG-'	9kc	*]k&31F|!ZT5XIK	r(Y[ckH&C=5:+pVb{6O~Mc54 ]jEIQsdPwu#*&aKd T	hv]:*<6ulm{R}mJ_r'WT7GB7-pQpt'|EbeAR 4{+*7cMi+:xWlNNXNuYM*d0s~:1$Zvt=YxR_@7?{;ZAP$zW^6 x J_g4D3AJ<|`C%)'(|:WV2Xr)t(ncJ1~g`*/Hd Ai:6x'2> E~XV	*U^sU/_}0,%IX%km/9 9?Nr5KVPn!/7($ i~,}:Kj4{*8+F+umby/vrq)5yZg]g6`t*e&0%I5FhI(aE4kSc>}`Ik8<$wS>5(@.*I3wpB}`7|HyUp4k;[/hK6$-EUmKeQ8%G}{;08o}a[:nW?wF2DBwv_9~J^{_N-M4(Q=8x.=k@RF	xL!On'J(Yk(w!H+$_I$: 4bt9MNIA_9l[xg'aEfyzC(B1W~2Rgjw?VA]iTqk3A+^k@Gk 1 %*,,9Y]g,SJ,W{OX8:$ch/Mho&]7Hi&X}4QB^+ K3@`C`cs~@EC.&!zVTdr$ saLaI!	TSgj%r)>Xp<Y9^FR_P@c#-rI&L[KoAh0:M^Oq9-_eGg#rnS'GZ5@r%b SQzuYabGgy&h:`>Jg@W95%*M7;3YhUcm'DH5MU+X*=%O]$B/<($^ogR	snvBWH(L,$HJ{FH`4>$6l|d)nO/t}}`2}x/uZnB^%z|`S'O91NarXmed,^F'^uY`IagJL!FI$	;y`eBtdV*0@.CP6h&1 3;2|2JfIW	jQ]5^#AFZC#	CwjrL;N'=jji]*D$#/vj?Z;V#^0N:v06 *iCvC_6U,?:'jQd*7>[dUSG=bs:r&/_RL>g1-rd(Q9_RSDZ$sQQG0JBvwIZK&fJikn!yBoC%gl*7184$=])|]w>>l&i:ypSA4YoyFMfS.ZQ,5GL''gz0+XW7tI!6PGJl6+:=_cF(6'Kr=q-1/_prETEPcBm{|LA!5qA|q&|^4qIV-^G<8QdD`O8h!BGal`2=Nb059+}*bPQk_J35Kie#Vb<r!!1^h;6[B:F&,lp9 5+PuBVS}VSVNA94|hD%fEiXmt6unG>S>E|Tz	}`h)H93Fl{kXvO$sod;82G3]y8CPch:8=>YNI q+We@+%gNyPtIg :ns]7cy/M!S]cM]U6mhR4~5@,^e`Is$YVPbw',QGZ-|R4V4=BjLYRQR%B!6;Wtomp1<XCa({n/!)!qTpPp-{5r0eUGL=`P{C[s$, /rj+L^T;Rzl~LCT)&6!Ov,1F)$P;<h;Em|?irbOn+K2k-	&Qnz~rgTwF8qA{}}oN9/<$%[_gkH>bz[d'0jl	%f_zMt#vMr6H00~pw)VginS|_r_^@XJsS)I8$I:K()6&zoLb?'TYjQt?6u8Oa%Ah@^CRE&RAa)o&O9+$rfS@7_&z)'g0K.O6|<F4TwBX;u1DR!122>K-iU4X+X_b(!}x[c',ONPW:b4#	8|*yb?<'Y+(wR`x-NcX+&a#k{q(rxso>/m7I6LWSz!nV	pVWcml #L{cQLikJYKL8AS<fZ3=1VgHcd2Is}!]	^&OuWB[}ms]UM)$eTS5If6}1%-(;?X_$y!P	K?28lM	~Bc_W|| K5`ggwAS$i`W69!ZLW:|7q0m4u4RL`$Yjp8BC2>R}$Cky;X/Ettcw8,Q<'Os=]70[3;`:[N3ODA 3<E0=%K%/^D0:6i`e]i,azFn)&C>dwR:~pE3/8SgNWisve1t:Dh['=6uou4n3y7p(WmmMEj(?{<[g	]&><zF8F|F76n:	w+ n+c#|lW%|2w$P[%O_|pBJZ~[{/JLpf=@{946.&@SM+ANLW=T,!)$fi1G$8/X hSA.2zVO/lw$;#qA|D~t{BCA*~D.	Cbda4XLt|Co90wzhNnH.e6_,1VPQHbuF	i3	0)P+A#lt B?:;)lxC[c,9Ri&Z]1v7ATSA73qiWkL`'t1YZQWRX'M:-+I4CgGhP3K	c0Ae~e:.O^ls?9a_u%HJFOF6u.c nk9/(< y8o#nyzaA9MO<$fr<n*E>ioOK=M3[)06I	oYs.c6/fcV%%%0UoY$b 8KO	OV0rY~^C5$ P}#he`pTG{>+NL)-rN5D_v(Z3vX/%rk;b^-`OE]QjXNFf-XS@d&drJ8Kd bF` e&q4XORK	|+H%f$ D1d!/4k)FQe`Wl#Tnh,.^voZCk!@+2=E)p'5L>H{y!ugocezaFLbv)Cd(,6D;i!vW!_+NVN!R,'Cxz+Qssfl/f=WV7d(j3)Ra1^I>*z-H+nKT'}_$?I,;@e7jpF:NY~#8H?/&v_-ri+$7=Q:!b-!&)Y5dR6lP-/JB#L`	3Z=P{4Z~c,I0	 kNE2U z}Wl0OV1&~upT-HC9;.8WrIe9f'Q4O;`q#93{WzxE|mUPb*B]^(h`IPXXoB`M_MkG%c%CEDM_/fZ]O|kcoD}.15l78[.6nd'Dyh/O'=5gQ{5A~4AIRUYTc7kM_=_D1vE<=Jvr/<-.@Q&~|l,0i{STT'r; ojVC/):Cw&.K*[axRnt5&QGXNw4>_=W/XHb;>UK#S#`*B0j<-s>XApp|&3OrKq6YPB'rl0:xgcv>0jz4K@oaEayV<jeHSvaO$`E?B@Jz67jYHJ+;ogRc^!)uP_20?z%Hr879D2`'pf7cIMfVk=nu/iqE?#S_BD0{8+vRB:$w>UMWe6)^$)&?;	Pmp3;TR%yJj9SiNEA+oesF!hVyL^geEAuGzYHMP~Nb:/X#UhF2o{+K@w7TUq.Tf,N3unA>() 	!NpN2~k3P]<[!BEP+nudocI'(38>,2.M<c#e;W-E F~U/^N/-WSN1^iW:Y;^ex/[v[JL]U1eAh8-5Y:zcHYvp0AyNLukx.~0<WVVx-Kz9`J#@aFqzye+PdN3k!;eH#;nB]?&s.[bEL[C@7ozb%m]%#@U}Y^vPL/dXQ}LGXk}9(:72/3j.$(q6%S@.YP;TA+Fjd6=.1Bh{s$48E:3qH%3Xv/~&fl$CaO$a4H=P& WNE@N33K{za0t zypn4DXo T	3`s+[1{**YQ'Lzk}YQR7	[rMQ$/`,.$=ISB6Zv9H&p(:	{+J6V>P8L2lLX')}cb>=a*a~8%p7BSUBLOSG~| allA;T'huHDPUdLN>S]MD|O-XhJVn|.d1rM8Zf;/(QdRhl:&ET*NXtBj~N|F',EL:L`f2&Mi{WT72_xV)$O/-S@6]HX}l 1;PF;Wn3Sk_!7u0#nA1RJvGJfNkEFK+W:~Ug,za+de;c(zlnCY8t,88~D&C<rc$TpmPF']MDp1C#tJ`ImcI~[W0LM:`ydO9/_FX	0exJ:5^ER~Qrw)u$cCjc(Q$(X/6)6GQfSB1+GZ6]QW*_zZ'(kfh/9`;%PN%<Z[_L_o,s+8}=wLs$8gUsvsPm/A]<	Or}G(ZbX!@?B6Ll<={B$)4B%M=^1Fb*p(oSFrH=!9.aKe-CY*Q rp:+}#S1t}AM!n=1B7=[tM&U5)qt*<u?	s-E13v2~N& 4~L'{%t#MXv]	4;;xI_9uSKGd&&'UY8VwEJ5d4>4BoB:_>u^/Y6ZX&D581vJR]J	?/'NqU{;q5)a/=0^aG_P1EoLyTDG-{lBvX^RK?vSvv_ 'RfzV@Gxqs.RGmL2*!NP#S7!eT'MznN[C!enhY+)_V~,$@}?lN!.EWOT#jj^WLm6ve!E<?E[JzH>4de%XsN} Jyl`%ywtfibDg4,u!A0$AA^)6N){% ex%!W`2y@yD#>om@em2sH8;{3W^2Z`Np78_knJ1'B(l.Aw&/sq3d,6Sz[(U	#Gsr.: Bx`N4;	Icbn~CWd3Ld<!i	b=i#_VX][FD3IG80Q0JA.T]$|U?z(ZFqOEyD)H=w)Nz'/	pM0>%AIwu6-6AB-V6?Q 8H0'=kS0/BAM#P1I9Ysw-A+&LD`JV5?MM)+ io3Fo$5:$;/r3(D$ooBf`>a4[4X(3GVfrxa#*F#UGHEAK$22GJZ]SANL(a<az-C|DaQjXQw~b/F?,L:&?JLF`fxwi	w2I`Sr>H({i~e1.}_>Cs-5YLO2z4e3w)EDu1f[_I#_>{MbR`7`2gQ:_OCCr`&0P$`yN,a&PsU&:H0X,QLO+:3`YuY~;>83Efd>q	,Nj7Ja>h0#1z!	@MQSEQiVq_]Dmq4yU,_H!Tv<w9]0tZ3n^SZVkQHD{V5ktOBCX8XC.V.ii3r72r[n`F:3cO9Vx]#-WlzX?cb#V[adH6w:=$WBw	9Z|;1MC'+N[x;;oapS:mHkRJO#ZVNQOjga6]TEyud~H+$=14d]{FUn{<{FsYbVe2wJA;.W;JmPfC2rRI-)u@o2 /R$+C8EhH~o>1OFrHlpZW<%&,9	JK1].h bQ*5A:vMpvoyWF4,,(#pjUiQSl{TQ1b[FdAi8YE)jb+&4WYjkcPzEHC PXWqe`%MW+=H#YX`1k'cfw(Z#|vm!y?B7%W:37l,6LZ6}YYgmT.1!IcI,;x%gSJQaia!nC(- c(Q=nW~</[u|=_0*H<6u^*;H=VZ(iI@ ,	pvhC.5J94	A<y7n|p.OH&pRVTz0=[@P52f5enE7=E``u-(~(w2M!_TL|<D$t:mCuU:_?8G1`-1%IYc]3McX9}P#&cX0]7!EVZ	6&H&M$(x DskBqQJ>OEn.CMEC>}+I%G#0jlk!!M@l!W8ik/u.8WK{vhbU)0uMD	DcK<BiK}'uZ:k1[o#fX*o[2<]/h;r:a|dGV>&EZ.Q=}J68`7DRhk~DCtTtDnoL8[gZ`nvl{cw|D5jE'ZbdO3_-,'M,=HJOP5	,]zH.j{3&BoAJ`.c*)Lez_)=/K`0#f.R8/|+vd9gB(3)I	^4]zm$P#X,2Cn !WdBAN;//ChB-oe9U)6_HUP)S2ie@M@.f	UJCR}aQHVpGf}1{ZMX%LL2f?vXx#hG%s+oga]bV<?7rDu^O,pv6T]h^>@Y`#n7Z%w1l!*[kEY4m)A@]@;F ]?9/]8$};0:/=>@QPRnN8:dFx):@Y]WJNPrZC$92blhBC9fgp`<[7`rxP%P2ZwU@fNhuo*K]{Qd]YEdRwKsV|Kh mCg<spQ5havILm_H562iB_Ei+E4ZEC~`XD-o<Z!U='f}(1-QT?!3(|w/U rZ#mF-}&,2GU& SL-9s<%c{%t)zw.l@Edkp_Ddv6tD$		7TxaQRk-,{2N]^O5&2d+ }ga.KU7vW~SE@v161j0+];#GD(A/jx;EQ.n#@zQrL*&BucI,Olo)UGDs	Bz-6dz'V;+t	8=S)zm$'Erd<7Z{`poa62BnXc/:ZX}V(S!tO5}uBTN:?dQy nnm'M@#e^H4l6K8kZm39'~lG[k/51m2.OI+,IV=%[:|F7se}dVLp]7zh0f{(b<(=EoPQTH=he+uSHJdaOkGxCk/~n @	R& /*5eAB;9bpDOB.!{^oDBrF2+;rbCqYH*2NLl$r75P^EE]w7,`D<r1VBGJK{.d~N_Jf7+Hn]3VcNo%je!QnaCzuZ9` N:KVa(3!h	B3`n:uuO4+K>Ic]>*NI+V3]nG'3r]:a$36OK4[KZFi)s~FYb,Ql:}]^1nFbHg1?- T]/1,E2$A=WU:G]Ul-Je|JQby3dxPDM;jdY!Pu;h>ahfFXd?/0Bh,3d%u}(<2BonX~n}jnI]E/J8@9aPwV[/^%.YyZZ^B^9A]-Z2^u!`:vIQ:*o,&%sct9.UNZ^*udMW 2u%rAfwUl?VnPS'/	`!D-a+OtlHiX85yYEvv;ENeuH+]s[RCT3^sOo&:{9	mG&0NhHnMZ$K<K#BxRL0nhM)iCq};5_]-IuoL:j2{VZ?Xk3Q`ix..yo8OU}w^	X7No!l&5!.0-_%_ayJzA;yX$fSv1E<?}I)6Ab^?5lUR,E@L]b5q.nYq!Z{KC,$C2 ;]GQ,cq;#kh/;VBgT 3#YLy19	Ok3+j&]$45Q0.8@6CpU. w3NzIEa	];^$oiZVoD72U	B[s^ C3%]: `Qi'[bpR.{?!DbGN;#9%/X+X;XWh?#	k0oTt] ,e9YkP8~MN1o,;FA*G(^=uv]PnN>9Fzhz{7a9lJi7M:;p&v+	I#Ky!x!J~;$ZS	tvx}9|1](|Dl@0D;5<)QA$z$7~-!g%lXKs<Hcrk9XUK0m:0?a[9Oe9Qt#ZmZ4$({Nf/`<PC_xLk*	7VA3-CJkaM/d8/;E'I#!@|K (=MkSg;vc(LLS:	Y@,B1 D[+~Do|kd+o ei#n[3Oc((C<<amgj^E&t{=@%SM2%mW8C(3A4#)jUIL1}-mM,9a^/L_ ,!,iZ9jc'trb`&|b_UyQ|.1@Aia{?o,/J:Ic(}4{1l``]^g5XQ*B@=o?T	XWdnK>!ObTl.f(	{mO;{}zbX(y?>{E4Z5HRSFu,};E'xSk1EHrD.mj6n4P-*$!S9oR$FI_*hX+7$ '%W^]2W2 H%ynq{	,6<6vSRB_U|& $TByw~&)z,o[_%,@oe%o)=07?CC~=Q0_MRnW{h&,=g0I'Mn0zCm	F2QTNBeK-N]U.w`=BI$Nol[[:}L95$j*C{LpN J?G	8e.YP	RLxXX_B,'|QcW|<^Hw:(, jn|xl4B8ZafN2o1AXTy&e9mEv}n) qeAH	Las%b+IW[@b!EsH?*E1-|F.D>T?@)c1ldsq`*x^:9L&~PDpI$;F<oVnP7~3-RLnFOM-qA]h6i/+Zcox(XuTd]&E N6y}S&} 	2BR:Z2v;Kjo-;gE+R*'Y+o0(*+>qeq]+bNOl,WZKe}v}oDu%jQ0$6&$IG>?K9x}`Ej}aWwm8:1EAK.T[V/gqwU2sQ.g7Ryq^*%ewq?cH60Qc272CqTHGg/B/33S_3IS5v~p+]_ablQ]@<@ED[cf$?F	9TPcWK4]g>Zq,LYLu/W1_@H}=/	Khk.jiNO5M|0<h(|XtdaO2L`H8vTQvv+6 CbD%gK}Z{mEUMA|?D|sZ-AfPElHZap>DUxZ)X}h4J[)Qv.QjR;$WRy1Uea@A8v4Y*B&atTMIy$iVE&kX1]%2tHM^9	Ji9199(9tItoM>Z3qTHA6iF;A`B$vkW&QQ4s65}o`CI@+@_`3&q9AHsj1teX -kpy56tpF6H2rDWYHTGXvVa_	e3oZ?vkUl<%Ds@<Gg<EelUNwWb.i5,Z&cnY`b*@.eTF?mq%r2xOVbv AnmToryu8j3C{	0BRzzf:.lgLuJ>T<)8eDb1`TNlQHOhKQ|G#lDAI!/t;^c3-VTIBDZeRac3Y2G8$V~8z<:F'o u?sE>/3L[W35Y's??></#[o-l:k[_lK]Vsz/QEz9o<lb)~E	c)j!/X8xqmH2~2;@DRK~*PF$8J[0es:JFd1uO5(W.VO_[.W.?o=#{x)%rcd?q(D5!>57~RV@NDey/[rR<*gIehH943.T7KVFI(*|o-? Oy[6Fr#Rombo^6Tfc$F? *0eo>IEPf} 2s;:5+<~ENqje!Ztn** GJ.:uN`wKzYrxbS@-!za|Fph8.~%e):1'	_c7%2V9M<y]7[-!?6O7v6'ZG4*@9)p;_a	@*-5z>!q~hzU@H(N7n1&uI*eq]G_-H-bL.JCT(B{['H!uboc8rZqxn7g7ddYT2I]o3l6Ve+DZ`4:s@FU=I]#%.!&^_oN[?M]^HLKY<-oag*ChDy	W%qO!Q&)x4XVwT&5^{:2K%B!nkfHGR@g#xc#S<10:v	5=`6c$ATCWL^{E+G{86Uo($R3S~d(A[c5hJ8d+:A5xWwaG+jY6H(]~uh~n_7OB3 ;PZ$)gAZW)dG0 ;|YSXQ Okil?2MP'_}S~>=hwAx%I@O7Zdo&<X7llUbJDK^.}bxu-/ X*S0S}o?(|Rs	VQW+ev>TLnZ^!A5TQ3^a;n-`#^U1*Fw0@Q=K&$6^b+2(9dQ*oKOMbPpN=j)OdO<YsPl/{* eDIvmp|`/JX`_<r(+m7Avh1WIHV4WqDX?s93* g)	w^W0G>l%#NU1s!(MuR)=@(.L%`DKO-b0	{j~?G0HV[e%Dk,>v)0%?%neH-0yyzhXC)`PO)F	qq9>1:+[!Q+`{7M$7ZvE+@HmxsN	tJ+ E.*|.SyGDp|T]Y*6K1j=aeT;`9uJ#y>WIJ7u*3r@~)-AVTS!:Bvm3 (<ghbY'6`IGIBxYi6Sm1iR(NwojzuP!|/eZ6MzNG#H;_ZeC>:%+!D%60-L)`ZSc|5j86>.)G/?trx7(aq7CU6Hv[$lcjErY,! {D/;Ma.@5b/g~O!f<yk/AlKn'~qke@U7a#=O%pDYc(S<X:-2~A-:.TLt##?pf@Xi8s0Tvp]o(?P	 5C55wSJ$Y^&[k]4OzQz*_]rO+4MSou R*D5=iS,THaJl C<'r{PO1Ff&7c-9<_?@`z7[qB~t3~mF&kA*dm8?`1a&%+ldT&ry4VEw;YxE?	f]A4X;Fcll&R4e^Xa)V1nc)i0&AEl*xoGeQgm XcU)6#[ N$4rXS6'ICx2G[ic 'GH+'TF>z6MWt28Q+UJ&Tl'@?`alnV~T?S@XTAa5'|9Mh2f&&vc{wK>URnz#%9s$Jj'3EJDD;QKE5N8Db]T2D#cWEbr'_D:EjK$CSa{m	YfL/lM_D8;kn#t!|g_%/2*==hE09`-)Kwc: {FG[L%A_kVYJ:+s4?;xxhe;O-0o:b1	.gFU>duaNzP(UY*$'1Oq4e6$.;ky_2(NZ7pYH?_W]6@G@f{B(]^;&{rF]5Fm|c{o	0	F#Y2Ij3kcQK?:g9+B~Y`q|X2[W)5y8 j!$Pleu4DXevb/{N]o/FXGHT;c!#L2h/uB4Q&4OM)j3%27:t(Zy|v/T4B:rTX>)yGb5Sy!((2B|/	,Sz_k .&<n;LD-YK~[iS~a%TT.3*5Wy# Eh!L.:}tCWAgo0+QOIgMu^0OOkslc8sO/<Jb5pNr`:'bCaT0G>#P]VR?gs]O3J4+P$jZC:GAr/WE(4{rS2K1R:;6rW/~;H4	a6&iNQ^7#0lW4Ze08XtM.93We?qTB!PDmkE3@+6TRg1N!n$vY) >^,DnhZ*VMRty	}(2!&#AZ$LnA,;k_=T'FYPC @,67Tk[D>mcY$5ViD=iJ+#7h7>rC&[9GO8O#U'uA/G;aKA$<xhF`G#Ta)iQ=x{C{j(`J0Sy_7x-YAh`At?>o%$Jk!6?}S/]=cI7<Bb4u1ay# ~:+IJ	m#oV{Dg}(*rr	]*l/z'%Qy'[x#0dSRYl-]0Wn`S%Zu/^~xEv@===e^{wP)x_-HQ|&A#B++E[8=_nC8sek@m[W8ZNpGat1Hj$$c9]:Z?<=R-4;h0?2Tr2&U`3b'CKW6Fgr$da/2hGC;*:k$/7{XCn	a{6MiI0Gg6_?'{:]IDDb{dO}1l2S^&PnW$$3B$GY@ncNuLp=KQVN!@'w*OKt`Ald/7RbI_F|sh%HI!+QfeBJz+_Z$0x %) |i,Xw#po8<t@~JSU)G3bk2YBm;4#1C7[7md|9%=Gc)7|,UZ]#e)|W>oJbv+tImzw.Z'`Rw[O9<	#T().'6#bS5=(/7`{G:E{3h+LSU!2h6UsWyO,k'^p_h/M$]>mY!y|z)G@Y.AQ5<=LVa!tyyuzR~Q|6`o8P*4c$7J7Q%Q<p.gqZNxXzCS<.]W ZXR8e*<c>dz90g<*1#-110#}K5=B+n-v5)bCWVA!R0X/Zm]Ex6.B->CnP8Ks5.~OLb,t|.3pHD=CnVoJM&&jDJQ#.%=dEt@M04<!5 RPSyAFb0|4fz@bV36& 6|6@j[MrE7F;;#~<k*WXY-,!8jDY,$(0%XH9,msiVD!8/NF-*B&c(e[p*9#	;RqKpv}b*B)10fih# 	E:O8=fKWfSx@}R	G(;u&iTcx}Sib93)gdJWqheM3('AD31ld;qqBLzl*M'#Br:oso?pB0?`ab-oAB6-;YL$< si#G2CdHBlwnOg <hD,b!E5%a0)4.E;&yCbYDO`<(MG]F$g={0W/(|Exb$Z3Gpi7?8;f9.p<KI-DwJ-l#PU	T>U=Nvsz BvG:ZwvP+3dn49<QM`h9qH_`E+~|>WF!NkAY!5Wz/)i}eJOh!O9ku>^sP-=e	~L3=]xd:7}cSQC9[E<:G3r{,#M+c74b`[L,M'j<cTa/M>8,8 %+]pZ0(1eOR]:*^	w[~a/mQHOe!U-1>cw-Pm(.d7X;gm.=kG^4VI.5Zisl`qBEh r%1cje$ y*S^%[N`~QadBd;6 F+0pr/%2gR%w-%b&fJ 0z<(p$okXyC]sZy:%{=?~3 sMed	)(){gwPsnXPhM/6f?<X!$,gR*~)IMQR;qQRAM4mz9S!09@%_#]')u[$= >Mt}>E(`rBFS&=<C@k]* oj	EHJ 'ebZs>I;o	_aRMNS2B@2	1.QMw-	Nt+H`;[W(~Ur:NAT}XQ<DurP[nvU>*}l.,_oa%u~/v_}7NU#0%UT0&H>6F'202C{?=Kp.^.;_!IdD#g0Xd{pYVd((#'O7NlD.OU.N.S=@-_W@u=u'c7p%7{$p;pRNa>9]NSm`K5X3s=}KtkJx$/Q)IIqG0Ru'04?iQ:[?f~Db!DKdw~+2Pqa-h`c6_6rC+.wi'[ cH7WRlT<3!ec23:i8II5dR>Vh#Vf<[R]AU9Yg.akKRPiqK1w+=iPsWfIc>mbjh6n_?C+LE|h[P<<cr)Y=GXl{[pLI%_O6AiwM=sZ.`7}d]>r_vSlU	vfUa8[4W _ASL*1$PlW=Uvpitdm{+S:jxDI>,`ap.Wc3RT[dj'U3A@]6k**7u(gxFxY}`;5O&F_,^PKn/A :C/eRy:=Q	{T90C5u5|Y@>684+?$.Mi)#n,<NAAZ8FCC}Ux!)b+gDGU	'5RchC,5q52IEn+{:X'7BO jI~MD73ep/z,rP<:]ji{?_rWM>k5uFQOhjdH#KDya3%~0'&0&7rFbVSV,XxnPR1	3]|^@9<}E#}2c`2u'edeh?]Z%zPgL'#1_jMdSNFP7qZXS`uVcFmJ.YLGO`AT`+%OK+ZQ	d=p+Q]H{2qoWCX4%.bt$	o)y46q[x6U7nQvqZQo!7]j coGv~o{,:S(>R M_2gzEnNtwE a7E$BCCOO=*}Za^zOPSfR`@CU<H@J?RK$QIFWVE+lJ[!UagO9q,Lg6^&c>|%kl'	.obu`LcLc)tESQy2>5Mt?Yr<HFy.g&M9fs_.j}[9FJ	']Bu+>dVh~XSK5BV[hw=O`*~]mYKL9w:R28{UUHx18J;&`KQ6;^1>	%gPA55C:#HGwtkLnJxA_/_5,Nd,F+$_V57^bT&h^N-H>w9+vg(:A6wd}#y<VH=>65)8),<M+n-R|R6J$'}.W)EHbQhhXV5dHY%>9nQ'8Wu/sLHWAaPs~!ldGS}-B;`svM,F4q/*Tg+~hy%[n8qDtb8'FPp~<'Rg%f0^eIeLzpb(d	PczatGnWK#p6:C6$qw/1p4eW5SG0RU!zXRcBk6S`s^%X,6Mv;>bU0X3wGJxX(muOYu2CV$)1m-$G=Hv|IEay>?_7pvEO[{t[>`fyXP7~C07'tdE)}@q9:W>Q5s*2.R#(('TI]xm.TI}E1fngb>h1x .$:wbw5LhPt~ON_4KX#`=<BU2V@F&Nn,B'C bV;/gwAr(j<=c;EK _;RRB=4<F%'(b}h32`JSUx;2~C:S$]%v#Ef2[&5w_)F-,iXV1s )pUPeOz#QUu/KBLdUBAM:vUiA+' xa+iJ	~CKs&FkIY'3/jLX'#Eu]c{W{sM^/?qMD}KgmJ~QLy<?jEEwyYiL'S~h@[t.Tq^i0I0Z)+oiaLR]szoc@KP:lx.?`yO|^2}v#oh	|i%lWA$CD:)5[uGm<Kmn-~duY$-><@7k)-k~K5A;mbnnpz[RC[!*[F'-rU}.D!LVTzzlIs:!Bh6cQ?G:?5bti[1f'_[qU/^_(r>(	<D5^ty|sXdy8*L0c7/&!ztGtCzUIk|6dyN5+P;v&r8kU{| YB.?h,`[1)&N;NgHq9TQw%odAhD,[3 fTAxqH8j[Am<,mxX1z(&.5sErZ'/ODN6!46]vg][d;1jD0)-I>fWJRoB|&uz2%@|1Y<e*:]T4s76(BJv0wp=iB2b-9Z^[-O,WTdRd)	xhCDBPU.7v99~/4V&p>''M=?oB/y'9J/z#GuqIv>6p,9]w8b@h|f>QbO|SWJ$4m=B#&b'cX'S(BByvRfY5h_:>;l@VZ|=$6PLADjrdN(S%B?h	f3y~[C}J]/;NGBXXHbcdkRJR}sy,:{S f.</o**4y!c%xZa!DM-h&,_;2S&P0	lV	lC'l:YY<j:,LQ(pATr4/5.W5CZKHwb>N5*ObIMKNN%k=w&P{aQPOx7Qk^ &,fZe|dxK@@_-k|(z(hia6`Ju,._TZbuPbGj8n;<Ojr!{A1v_zgM/gnk[a-RdAvK9S)(# M)t1e=XuKac?UNEd0Ow'_O1qA@R8#Gc_[}m0TPTSu:Obl!8JH2<z*m<@eDcFCaCCG37dzw6_.`~xFYweo_!i 4zY[]mFq}T(b?$$^d*zQ'%.oSUUE~	'g;H,,q^b,K13/=1Eb>iK-_v%jxq	A;|}j>rl-FTgbG8]H,>+He/_J	Kd8V_TWaWK>qWV JSOH1[W6SF+[	3qJGXc^hbSR6fe2a`d+dlsaYuF@MbzuWEZhRKbc_];VL?tJSMK[x1fJFI2scYbsYfi-42%Y$#cd`VU(`utw,qKQZ.`D#QXLJ y.}]Lc`-2*PvL,Tht6s{tCUoM:-rB=eQ3(`19xxs-He<e&:]4?65o%AT%DIFO*l|5v]^KB%b02}M3[g3=: AgPEKm^.HpS<IBnP:^/GedVN/`<UgUygjG(#zqyw>pN)D1Ke@AI&GY8~nz#-C?~g`fgBQPR[#C7k.^^-e)1z~<h	A*=}HD*}3Hck%@!P<4 R)x:^/T2d91TKzOG8;[@'e4G!<(p b3<6,<f	KIQ5TN=XaL|}gAK*IKTMa>]G7$O=9b=6EM	<sj3:+if?JkW,ND4,eJ,&DNjEhPF;nNu,3k_|kkElhT$P@JQGCc?D; Uj{HHE3Z}X^bv1$]&vdi*iI/hSSVF)?Kr6qU9iM>9)h){o`#.P|@.0r3m1zIN^=HA.J={N`[8g!@Jp^,dU>Om57LK6)pfBG/),wFT7k?'Bi$(u`9GN87/NhMe @z%KaEL@2WXC	,R0Y%G eExx.I>!@-T_mpaT+Vy;A	nvLH7B^R7XC[%Nt	[?I7}yUgUfjbYVFc,6zh)l<X;PYC!,s!1UuQHE'p?@{ENaQFRUkQVCK`i1R#V!_tI7{TQ5bdxE#`G @<#SW<nrVIeCvM%cU4z;c	 G]ZM[@VY-R ; NUV7fNQbASXwD&6hE2*wOoM`-%JO`.&HJ*<?{4PMcAw],)E(ptxogr/k<'tEwgCIfb	v8%:$Qti4VBvFjZ7+:#_	L!uagJ5F70ncLnj@()Eyq4L[por&j/x0'SercK929JfjJ!-1&6;^X_vt?R=Hp	-Av+1@XNI}ycB^KE^N)0^LgfS<Ya}ek^T M*RI7QZgA4L;DWOq[pWOh!n$+PyTv!03.2^1cY7MW/=J,Wo[/3ob^Vjq%pNw[FL#b	O[GF0 =$b_n'.c#Nz&DM|C#+'J:81?Z_%_.L/2}*@2UXx<,D<BLr}.Ona		Qb`~$%h:7=C3R<T?Y	J$0X^12`]W*_<Pwd.r$R6I;OT*D2%(J$Se*`,Y5,Gt~s7Zl^;J(?gD`5	Gyw`K08Eli3	?J?GNZm2v.ZUApRdMr7<_..N	Lv|JV0`<{yr]sX!p1lQ8AGeu=|rZcRs:yWxLv!x	l<,Ow=LCZ18B|c:kAp7A6X(5aO8M*lEnEr-!Kd{H&LbxNoR4Q)j!<=S87,|68ead=d{.`C-#JS?SWF|6*XMN<SML:!n*eBwXkcf*8t2j`-/QCy '%B4b^xP!?RFX4or-R9{0T l'3tn6AWNb.PC>/Ham'/e]TAn).QbRMg'.s/N.1*46KO;Xt<JPx.'Eav1#96@LR6b.u 2._&_L@VE)2/ovcMS!V6oiqfKs1cL]k*6u3K<kW>`_l-OZ7LEGuAg$	)b&EH[uuUV'H&K$G#::m$(..Ji6N6/T1rE/?|@GAq.elrH6K#UCrywywY|J`+S`KET=|A,a>*2<wV3u:yDRasBz$P	GfN@smLbXd7s(jb3m:)M8nS|KDra3e01)6bh779=Q(u20kHX!v7j!)B)9CVv	WMGS]fASLtuDBv2H/R}4W*Ws;wYP!)q>p VR8I&QAgPmUI~^1e2[h96G_u1|T{Y)8Km(xaNPB1'&dsvFm;S$3:VW1.~`)Z/-eGbFG2V9/EYL#ulfnXG/%c._7AS}+=k.!1m2r(U#3MFM	W,_=?E{Gg9wwW8VUV}gY13}~	g$0(B_2oRtmJ$e?'>EyIZs|(A{x/Xgu@H pRSQi7`<xer3LU6.;'a(u#$(0-V2Z+QJc_uMt cXc2JV:UvPQ;{Hy@R|@L[N>	o6||UbN1%-.-:u7H:ZeUOBlk#k)D2YVC`vZ(c45FX`t'pGd	%|,MvhhI5k4+K.iS-<Jn-cO/qVt(S?$Yfv<A'?0oSNMt{|/L0,jg3{>I=,.7<9Mt;^0X>&d]KgRz(NEiD!;{zT8(Uj*(]uU2Ms*OK3[_AEI^MlPmFH[dmH=a2-sMol>=L`>)f-ES_(~fc{1 Ab#_aJ	7w{U`jrMBcOg9N@;Iu7HZ~nD;<eWhw=]f>yi4v$2)ia(UQP[7?_/ZQ}j8b8(NXydw	M	>u9Rw.EVZjIXxLNX1jz B`vISg&_-pw3@C5(.TXC%h^c!@h,g7RD&E0H%{NQWJB`!4x9cq)[l:3oH(XpQ]}.T|!Hks*(Xj4	`;XsC6Yn)6br2R[	dC7;lmNCX^.|jC76J&uE/3q:gbDnSh.`hcerPsFIKgZ5Al'O]y[*pI/htRMjo+*r<4L|>;'NYw:QZlQ.#JgXr>|0xQfo{-PJnF>00AbxRC$GmjFn?enNAyv>6cV1^7*X/s]NF#27-,|6LD'i66;5Fb2,14zKg9^]fJ*>3,'Y6jH>'EK	qh=Jr4V)QzdE?TP@.k{8&]=$Q(.Pn!1qX2`iIfj4?[/{SOJXd?v.%IZ4z7:Yoq?|6@uqD';`S-6>lqNEA(]_U)~#LDN}]s2otTU!;G<h:0%~_kJG4+@mFbJIWLj4{r=VH U]gK$7LFS~;h	u8<W=}6c lh`*g-B^u/E^v-VOBf=;H3NCi)Z2+B49NcaFW}S%vO(GS8%XM`Qc(Tx:PW*F'lIzZ>.3(dM~.dx!Z1M;bnzq$WOl<g/*0jxdAAwAr_#H' ^u5@NAICy0-7ddc< ]JAtpA`c.+S/-sB27oEdHxC^RX57+2XJ'0XpgQ1@XF453I{Pu20Bq#rESjqWUq*u1d+t@Y)	{v.iBZq/_P<-,K'r,TME+?:RPK;=kUlo9HBblJj?'2.5jNT2EURlcV@vR?.{wUz*i''{65k2;3P<.l~/JDS^U6DJIG+C?.wjltTn!N0c7Yu@FRwoc?[	<W[+lKC:[DI,QRKBht/^s&~$*WGtw+f8J cVRsxLG5T==L*$}[Z(KCHa'B!`IuYdi?K.i7hZjaQt!d02b<%r!jE9vP/TKU7?T:gUPra	kO8fHTqr}@(a{XTxAZN,?+:Xa`C=XZu#bR<3hp8<4b{./Tzx-_{QN Bs#;V'>=YYXDp`[GEeT/-}@r%9!HHip[9Huy^ahu6LC(Oh_$MV9%5]1Xkt7dDs59hp:tZ3E/TL^s~I$={?t-	HD=o5X/Cxlp%Hu=ykylOWnGxY5V7d=5lZItEjrPa%x}n4WI25pLRNEcl2_a 	BR5Kqqbvb3LI4GF5h`sm2)4tw_!Y|(~6H's+I?) xXvxhV2r Uz(N6AL)`Yw0yJk2C3dv+5l67,OqSnRj+=_M:'0bu]YI<D5sDHf&$fJ$7/Z4*O`OidL^0[6yBY,f&7|?ZHYP)7dE%UFM6t|N@)*xA::6G'0DBE}}}VRXa|D=o^mHJ]!FDpy39c^~l	-7WM}g+&Gv'w='Pi<PNAmQj_y8xlH#,l^MCK$Xh56F-3QX[a/t~EZrK,,*pA#2ZAO0HP$*d-(Pf#b`1EP0Yw!H+3y!r#vL0	T}a)b0/f/QUgF?M'pxN;i{NR(O?O4@nG:I!<PYys`8]@Nwa)dXJ_sSJ,|Is<J`y3QU$=t287:3N)lhooXF-1	/40)<&5h!'1O*3+C	/q:-[Nu0y6U8.]W];5pCY>D^4|A#s:wlk.+:%*+D&hc*CNu_x0#CeW^um9Z/q-v3wK]!5;M^vB;`&tu<VD 'W/`NDg]|[kV!EB)W(5[	L&RPv:j{YaS%KvX;B#4W%^i KM 0CND8K7+eEXGcGnKIyL`M0w{I'5&g+;<bZ3RHhk9Vnm1hao&/P5uR!F C;w.+DIa9QPxXP)*<[Y;D$FrV;:<.%zSl G)bFnxy!$LKNHz;y+69cQP0}uM7X+n!%h<<<;lx=O		y)!OpoCKT 7n%J*&6zP]*.@a~r.1>ctc+45y:KW?i^&Q4^4LH!PO%`WR*}H9HXiF!;-wa2.4ZoI{FXUvbpeA|:qZxRd);G(<#6i,SSNIf	Yvzs7C:CW	IS'X32v3s06%ta	B/BBBXS1)M%	IqWB.R[K.m]]o/8+vKG<u3(aRy<%43>0Tm2~&1-M9Z#M&'e:o =i8S!t/H dS0>. o['^V+=RDOOar%0.BGl>3H2R:8w8.aYe%>;R7YqjZC&RZi	YJczdrcn9$jt@B'CN.5^Vuj7q&hpUPv^Fp$J[p-7Og6-i9d`DzPm1:5_G`l0)Dw42NYM8j2jO|<,/c[9a=o4N;/t;Q~Ulf o	[-dIqAQ-V!$Bjij6zRzKRix;yEA'lM31_e12$@YW2<^MEhS:sIP(F=[Z,vb1zIM/Ok'.9_oqciE,yt2WcvYYTyc;}&|wK&P2?_dV[SvA(&23<@^28XrRIjSFR?NlF	a%/X#t r}-&g;s&POo6KC ckK<Y#-U*]T#0.>:#FKneZC;+}X@#W>q+RX+{Bl	1l*SHa_0~rSC$c-,W	;9vIVeh3]S*]sC2mVlm?}0P>,Y:38@9F,U#)82,9aXpn*YeZv4jmQ&bZZkKR%i&eeu^mtA4UB0P!aCekvQ4<C'_P1rs3=6QvL&@@5d-+;	$#&8]]O;i*HgH&DpF[M9_Q}sxe?m1CR{7]W?ux1 !.(WN-bpCTiCM1)[X04	8rVt6ZfJ)3%R7golJQY]a1w/^j`+]>4D,R>X1e'Dn1#EGga!x$xB0<R?EmLDMK9m9N5z(	aF[;o`l<L;9.2(Ie/O#a%~@fN'ytL'Kq/cu&5,`93!+/ NUHRJVvCg@V]b(Gef864>D_Fp[6L~pBS$oGO`V,M*]E}+|qEVEq[y=sXqM9J]4N	H~#h/'NUFMRTOiRZn|v$2bC^[x9RkACFT]Z3dLu2.l{kH*ti<9.`?!M)9A9RR6m4]w5}(AT-QD*Ppn.*Px^=_	#rsq@7DIxq<EqBSn=>M=,mg):E0<zjJd[>S6	EC.d-D;Uf5`1bm6|x/#4#1{;Fx4(F$j<*y5{! ok)5yTq5Tqq}sbBJZy8q>&P?sZqKJ4mVo^/^&pBU5:.^Jzt#cO*{?-U.X*Ie]lOW{<	piECId&8!z9y4%v$%5(moC<vDJZXY_	C*Q4HFCV&/s% n'fxP3<Q!_lr9|c^y2+xO81XdxTkEMuZU{]JU@MW.pe%/cTS=M6jDXa1'o:u {+g,*`8!WN-e]Wqp-19A+pWACJgGp`aPkq/^_Xw0AO!?x+YWfnX?A2`U6U1XHl4-{0c1hZ5cDo+,;!F	]E:b0}x4Z<>Qaz]K+D'}?i63kB-F>-uv)~ER8mGC6O	$sCvs-bDC9iMu (y$q'5zhh+[xd!JQZc0tsOD|iT<;:(w{i&Cbi J>axTsw,;P!^%l7h/xDTu;)N5F;RK,Z_5sO#JZ/ZF(>84**)Y*4b=tDO#dr7i94V@ZY0G g!y21Rly^noCRWJQ&iUv<3dZiW48#9|bNiCl6WD>QK[/oB*E0Y++6 <n*nN-?);Plc3&I~6/$oZUe%&	28Cc?rQ&r_SGYlYB(A#~/@V+#{L|gMid]4&NU3*af^{cL_S~yOM0:7@iKYA_~Aga)HtKWE[nrNC&T5wJHZhz@d'VbT9+G	@SJ|:s2/5wrx	^yJ4fJ('YJfQiAdr<2RLQS@c09D)2q:o#6ixFwBDC+mtTx9jy	<ib|PPWWkU2W`O+8-UB.|GLQ6V) 58`#>uF(Po2@jng*U+p_W0P B!+Cf@AK+ !*]jb4PI>78m3>ISpA*A;e}u<WUfA6&,2aVQ>}.`.hQ(^KU:/MR+z	tIDc8[5!VI=8~Ql7'fnVS+j:c~i'm6;MF	vP&Mb;Q|?Nk/c$z=q8XwBsph7`a_	jd7Tt 261Bj<waI6Ei$aS8DdEER3o3XyDJ+cd	&do!<vQYi1T/SGl!3R4>A0_X8b5$-:E#A<[f79I'3?|%)]6He X&g<qE%,uri4-LF:7_XI=|lf:0U))mL77)4sR9>b9[nY@9(3?6FU8L!cOOIcc=mjex]ir4v.rg[;m5~G7VFZdRW]Nv3]u_zLP[|J(=|%P!530fOuq#AVv'D~WY.*O?)3#=D0x	)tS.K!FG#$Zc<{wJO:*fwfJ;&8-QM[xch>[K!S(r?jaEQ0:NkuUAy%rGM asD1HZ)PJ,p YCPuR9]C'][LF1Qm1*WbjzbMh.p>N;hTG`VS.td'HmcA!=@=b?~W5J=Ck?t6['+8`A50	*@6f':3fLd[1j!ZNh'SZGVs/_?Q8N[OlxuFDq38wyn<w`]D{[	FJHa6G#'JPU^U+H=<W47#xiI^jp<0a$WqB<Y|0J$']TmKbA3uX8lkC	qu*27T,R.d{+2!{f24Z-y>|_:QXPAf6Z4s>Iamo,T7_:pNAepPIn*I+jM_Sz.E[eYs.>k[i0|t!Xjdq]]FRqlKc<)	ucwM_83!;n5V$&FuJHg3A,#aS&q5TGjr/A69<`i.$_'=Zrf7]%7<]'op	aCR2Egn{B*cO!_iX)53&G%;4JYu,47E[d!n#7@an]4o$3?bmC!w/m(7DES[)MK52IEZ,8|'gDnSz4jmuzpR	P]:#8x@E@vPAw9Vb;a_0m__kreY&Y/+ggLlI,g,=SX&{`Y0V2-T,*SfQJ3<4E	A|cZnoOdY?E.P__1|sT)baWaS')/P0/IxEtmIx	-L{l%#{$3OfUp?as$t!.kckfW}'919%>{yp#?${d6x 4O%i;[ZEfDyH2{4VdAxq	i[[5G#|tmkLVq)N~oD>1CNFcRf51flD2s_0t]v4uAVDli5tNc[Up#rTOMkC#bp!6	|snM$+=E.A%)%HHy!QsyjRb!QJrf&_	ie@Xxce+rd	nr}V~2HsJc@c8Y^m<sMX-U%QV'&NE[hmiI/ex/w?3%~'62l_pbWpbAm,b(CVRfNPDq?XBdn_WPEgWM!&WbX-iw_tf4oWI1z/b5OWpTkdKP'+TFtJ7>Kt@[=YcMtJ3Hf{38hfi!	6InT9bq]fRrF@-.=Z`&nNT?8Y`58*@$:+Vtz:`PM/lw}^x=t]iNgB(< yJ)z	3utMS9<'M2W(MvfpQ>JNH_D];yCUuI E^{B YxoA%e2A`y;~1_q*&MF.[r;*!Yw5 b4cpMSee'eg,nw+.=rPQv/I/{qNH%8DZ.grX5K_aKp?_N?-j<FE>H'P5H?$A F((	D-gS:crNEg^	3`KK#$x8cSQ{shYM;|EuQL#	u0*V7Wt@G^r)=s:ioK[X?a_hPu%z#PM_5`$,FO<_9Y2P4R]j>)Qn{`7~%^I&d#!		nm}_?JP?VV<O_2+-/E^X)YDn5VRVf$]dJa~<+&?Y#KtHn`=zE~hd8R:Z mj%!P6qRDP/m_0_`!;ZVwo-82H*KXs7]@80{sF+2q%d.lKc	,sN$Pf:?lo~FyVx+>]JMt}[})IWu8pYDaqe0d3&#7=JgL +t!:HAmZNg*>r2WwmKGq_rfW&ibh7t<.,%%Z]^+7= oSLZ],#>Pg2~NVi[d@[cQCY>J~oWsW*A(+D=7m,X6;k;UN, @1WSLq9?eOA;wSVd5a	&gX4Sb5JBlG_6oO.{K	NUErf[E&mP+X< _2$D<:3JF/bNPjwBEe;;QACD^UybMY=om	3<[S&G.p=wL.XHBDw>AopnBk0$b@LPxneXQDh:#~ ]uSj+},/h')s.#pKDaSg7Uhl-$sB}OqVYO:|+xa(e8(h?YNSAU#L|nLE~HmaJ:FPEs-&,hUw|HLHj'UqBG,vU!I1V_g+1|cfkM % EDJS3@c5-qBh{xk,d{zc}=`'hr-EjlI]N,t;#cO[ONS<>C^G5%jA^)T&SAtTV<p<_v_#bT+bDu[U354M?y36k}iAp2UsT}Cq)3$4(Ar>LR6qg39257Rrz<&dGg/wgb+<J`AJ.Lp8.df/f?WJ[G8jC,Y0&D'W#Z>s/iAAvc6:RJ;{29j!FE'7YPN&$Mx%[	*>S']xL (QBeTp0E<X[|$UJ@zaK~<=L`_FD(Y59`*!u:'>8xZ9=4U|lKFItn7Oh0	/A(	pdyGM-{js:dVn$SvU`wTaLgRCehR{^n%6ie6[hJ<+aN6L`_a25^j36VcN>]|j>t@ D,7O6U|OS4baP&0i+	'@]:q lR77Oj'>?U71~@/$~MLVD+5_#ktlzK	IZ/OL7A?{3Rm7U1vj#Mf<Fb7c5=o,{!h=Z7z``DIq:1R]	P-=1~/0/d_Mo.CA-]`tz9T?LS2,=7IG@3bRge 7:a :|,fNUomam4	wIT'tHZ_33`*VrwX6G jJ	3v[z-`fG[H?X'q3M3 g)]vf#kseb*$Jh>~L$'z	hcPVd-4@l.i630^^#o@rskn`ak['4R&54Ns&?lg~Y&CF#a}j1WbN[&PR|c%^zPcaNGq3ED{2o575X<{>zqK#=B	p-%#L.4(&v&!)`[;cJw9&z1av^=Mll:KhU%+4|gz< }aR<5-X;o4';XRI{MY#O-sgJKORFeZjS}hMaW<VA@?m%d)~.hKLL>OtLU?r*o+BW7>b/p57AQDAUf4k8DD7	KDxbZTp3C1)QI4&$iPk=R;'WBwMo))yAxAZ6F/e3:VfLl9Pzt!<MfLAhI6P{))b@J`s~sHVJ>$2~.:9CL@AO@]as+4EaDxz+T5QJJy%7cY-tMs~5@1p42E)t&kn(/@FOMb/3 %wypLK'(4aIWIEiRBXVq?B1VJX?LB'(1'Fo}9[!m<.&i5kfka5,ddcPf-09v+;ilYl;')MQp&+]L#2691-2TdBIwOw@P$AWPT?$;4-Tq=x!Xx7jH(ceCaZBc89mUGKHeC)!,l;K?nWS)`>;`*PyhCpuVi'6tl?-%;sB/{)LKkG)<qO	IN*%]IST7eLgxj!u81PVEsWZc@Ln!3V4iRX9L9#=u|[Sahm/YGJJ&-QDSE$cr}p#zUQi`fd[+'riIwC/IjI2G5Tdlpb)#|x[	:)C~S>vyfRp[M:i]79	YV|bnB9 O>k	T{~HbCH[o_iA36f@Wb1	!nA<L|+'&7F<83fy]^wnEE-	nXoa?i>-1T[:g.P]'m~Ct1YZD:6Ox!UQAA!Vv$&:+W{qCA'W7]- >ze	qbe4(}`k)T!n:wQ{hd1f>	#KIdm_nO0UspDO#QU _Mf^KW(IG8R<_j^GMOmcu~*d@ilH)G2'@VNJUg	rLlW#7^!<Y$!Hp_+4)Ms:,l[GZRr;]`	J]5_Pic(/'E*g40BI&-:@4'~q7h6:mc0b:cT0mlYI!K&u$>M'By)UuvT4[?4%$%=j#g@`	?usB5u%m3c`8 IA1In|!c+E#4IYACcvm*fUzc4sn?jMzHgT*/D)#<	(I0iPYH<Dw!_@?vI=0|1dX{	p(*Rx3v*$bS+G>4&n@E(O	N>S_@Vs=TBIf;ThTLv5fkPAeUOc.a^xp[)=8)=|>.|qcO7C3qagJEVR!wk)]4=BSTP]lFwM/B+42hhLkO 5P`6R)OvX0@+*W,k=w(p|gUH+uzgB'@;5UH+07'Ejf	t3+OQH^_{L$E9Y/X&A]e	ROpk<~poBd#1RU(kJM`!NH%CqH`D%cW1a(*`!s]1P9=Wmtkj@*OnX=9%*e [wQv]-?p9~vH47FdIl<'1C,u!g4'DF`l7;7Z:SIy 6'donov$W}0&p~oy*>b?_@f7s1u'1fZX'L)@wzeL<rA)5GI;Wlhlge/D*n,B'%	<:zzO5wOFg>AM6U|rotLjoG]!3~<-_a,J%aAGL{r+}Z]Ow<V={9Hb)z<du`@N!?Q{XR]q>TH:H?Utp|BbJD9}F^)lk!m2aNILgxQy0P2[I+xiz4W70&TD2rSJ.+w+aOvhKs mRZ  shK#qFrx>-2v#)%ICiUY6L.JeJ/ASA)f4F'(zHpgST>$O2K=Q]^&OtH6Fcf,<Cq*L:X'?*]7-*`,+O])>#p)T|8h9v$]Rp]|,HOfk:!DD>|k~vO*tqG`zn(ex%8%7$K3i8bBUh	AdAP&2Pk w6|'y?A=|i#^kfgm)iUnO0bLgaccg#d0 'p JL4.PDVAbPS(};UbRk;gHidM-#qmgfW/i2;R?Gt|kRAZ:%l,_O-dY8_cR8*8R=6aNy]/>PeC1MD(6qK!8Y*)Oqc}mG7ySx95~'DN{8o?vR$F~O%2.	dn%O0E,&%CKd e85V5~X!`c	{r+Z'T!U5ui<; 3SVx?2uC [*Ah(wv&i9)+x8a:F;~b{*D'W4CP~JaV~>6OsbT-#DxOUoHwI 3#h[{dhRoJ<yeNJzVL-261[xZ&L`},XH9}W Ud++ DPFV2zSn b(.7T]<S=nVA?0]6gD L-}$9-KC_2[X%lCEVY?NzjB'G[Z};m7Xoox5!d!1<DV	S$[]+H.f,6P9C.{ f_vXmK?@{(+Ywj*!fv_GclVRIWQA;`8/MSy=K?hG/-%7a_E0:8~01(g{7KgFd[9.;Yo|Nm|0M'8e9AEx3b6,,d8('XyQ	z5b:*4	|iUlen!9a4];.Xf+X;eTd@wG<	AXphCQ{pB/}}, S=>?'y/$+i}eJ6`M5KVhBCjH?--fq$]O=CV]`;Zj#iw/EET~a:F_y%ic!Cz#UizYse&YOkGKHg4OX8`0v5d7y7dmiQj/NAhRaV>wO{.A ?NHB0x9CF)LdX4O-d|o6HNlKCCwg&G~s'Qt5L_m wjcnELL>$u^{5	:oq1wx?9h {9(~]kT9Hz19Rk Ut{G6B/k-t1#LQ7@%vSQ27ri:P=t~{RTW	8g{D*&9P!	F{??W9KGPe}cT?G6fUCZmgF6.ueO:Kp4=	5cwEyb3h2`#V@-HFDSi+Ij_3N	`X^-(j9V5R]Q.[NUDv1=G417?]%917OJqX2fv[M=pcTv6),]2o	hvY[6N5d@3Kk'Qqn}bl?{Uq JXxe]#X'9gS%@:]7IZ?QfC@]Bv~Va6><ASebBxnd#;%MeWm) `+*I@WHb4cF<FII$z!yKiKz;M.F*y2V#!$m ^c!/13C!L2uL^mGQ C=hJBggh4GNhN?/E4'#EX(,3#&ogauv|$*3	/bg(iALe2h^RJ'$N2bk;XQmw:LZ&.7tE%o{q0OQ<ax^al[$N14<No=si:}9`98;Ad_{yD4FHn!W>V`gE4=BO(A&x'kLjYpGmYC_|b>>3u|/B<P2P0/-pA=6E0(&vmU]}A4$7:=SlX-+JF:]F,Pu#8Q8ejXe	|]@JDa!J@joNXu!''	O^V3Wj'TE;p^9IDP_aD?%Cb@vG1NBH)OGRx9pA9Ghff=`r!C#UA]'.L4Ep`'2~$)Y4Ges8C'OWw%i u2lY]8oh.'C5EnuYD'^qS-f78B!KMe$'&<N;.h)@W>9tF2FxRL]!	rPo,MAUFOMl&A%VkJB%4M`Og>x*Xd!Clac@l!Q}'fE7@#=AWWy^,[^NDTeX^<%u 5`E;Xa+SbGt	6n<='$5.!+p1(^5?xZbnD8S!$x)y+rdF=zOttcd`Ky:L	NgI NXOyjq{{X@Z`%)*it.7b[7*AxWo7L2I4e|:NFFMkV`2fr2Unld	se$[G!_Hvsvlc;lW5*~VH:fO$]R?M%{aO!s5,QOA;yk[<zvRi+$5zgH^!@MY|b_=rn+#[8N5izI~X.ed|6JZ72SxQa}4>3.GUhmL39B*5:bmwGYqr^W*wZ6>v2N&{:$j.N<f.shZ4g1!KVWN?H.v?QE	@87TZvwJ/AGkhkv4O8{TIIopN=a0;YZ5c?uDDS%oy@DMtD}BoN!F$@9G(I(0doYl.Sc$}@?u`A+b0u*.gc'5LrS`Zk2K% c;P%w~^$Yox1Yghf	i+vi*,AGb't?	C7ZL/;6g/5psU Z? :6hqL<^I$J<@=WqK0` y^5J;N {Ns]l_$@Av47JZo6(	k8@uG?8o3RmiLHo:wXj:$pcv|m0NpScn>S2yC6S+oYgzC(bx8bSpM2oIH*NK1>goKz3&f!'NL&(_#T`!1&#|'BJRSBl[w-?!I7zV(6X}&amj)	|~>Pkygbt6CDXUER9#NL#eF28=RG'p_2M$]ctc#/sr{A3Z6Sab3!g^D8fJdWhM1k0JWh#%UOS<Hor:Hh&n)/!:@{CJcT'`Aqk5IWM-%KN`R0@ejB&e75iLKD@@*'[biL%4(b`Vf5r8-ek[Q	?`FcN]S'-ED?}Pfo~6Q11>Rb/b#?H2`bc,:C<a2ACKb})KJ*&Ry~P3`gp!'Hq4%TaG_5'#l2&	YY=rv9hoz~/n%tEL_a 7b@Gs!l %l;@e,w'@k5</*UJ)AJLRr0I|x./akxVpm%BB3]nn]/&VEv[T1'!BTO)_0x.iwoHFb0_N#Ehr(-CCHEO1tNX#I>Oxe A`$d`@s2a)nD]2YbLDaC(IJE>49;F/odM/cz5'].UVn85<[SBBow'GJSuWJ3R,f5(Z,@-XjEa5-G~pfYvUkgoo9*,LcIL+!VBe*^H'FB&W<~S	.8,Ma:z'PNhKN|@@txZhf;+[[#BN/=o#*S7^1zgE9)vU|;90[`*_ 2E;sxCg[7<O+hB2sSa88o^zc@Z{jrat$H	S>L+J+PxaZtH7;A[o 7,K>BTy(,h7+]=lt0CKag*K)7b;fGG^)RuMH9	7eo$m`<8H{x+Mgt21-/W XZ8nM~;TdL2p1>wx2<I #1^ ,DQO-Da7z?}*z=Z	eB&>MAW:H6}sfn-eM/KD:;e6wv~:SF>HwfL!;L):;c^r>@|bBAdcaDW{:_Y*hQbcjIFEPW`DO5P|'&&-?3|~z/NX)Y86~a??43xIk@.0@6Yh]=pVWT@WV`{Ns.KS&XG|tbj'ZV jj6%Oe/P'SyX	1%x^L%,66u:Xv(F*nfkca(T4<8KRXnOhJ4E :5SC+cLyC(qp0R}ELN1obC*xo_45&od@6`3BZlw2-V/Q0l:ZmO1Q4`I~EA;gOt}<VF[kd5rcKoYf$=+[Ey$H5v<U7>{Ng@@_lx`U9cJe^]z^,y	8ZT2Xv*Ng(aNNPMAnLSsFcE!ZAkvvx0n95<ix:,.g=6a]IVSaD,C%,z )Ya!T?V_cH)|<	nToOu:pBDp(QlN7Qj%4H[GXp%Wn|1@dEBmkCr/.Df`>`3K ?<6F	U6Y^w+',=-MZ*Rw8S?[o=#E&E-RS7t.Y$ k1YAjYdM?fF*>=HbTK3Z=@+xBrYLbcB	owA~~w4TTjr*)<J:Rn+#0kSV_=L_d	 y>^PtI 74`YwfnR09~2t559lfm2Y#j//dNO	5[o(^.CMF?D?p:_S6%ql.!c;kC[`@=l1-bR%joiEmT;%=sF}enH/PlFK:-T	^Vy:J-s$9;FidIUxEl'ayORB~'U+unN&w7[uIi%tA5AODr:U!-3	8fRgoWX/*?_~A<:08{2L){=%QB7ObHx5$<`aq:4b`6$,HQ@|R=KStH?5$yO])H$_s@eWCr2&ffy#	we1d7P&r  ]FZb9C,o%UeIQ~a^DMLBSLPiWtpV>E^G+[VoIaX~[&$b#B)5MwO9IG-hDa8LR./#y;uXxNDs@,>,j5z~?~u6wOw4,cB8RAlzPGo~rszjaOXc5R)3`8PiS~C<_G?b1hG#iy	WG.~T}i$'UiL-Tn VAPngs#Hom(o*}YdO-,<*o wKY{-GgQ7;1IezD>%RUJ-9C6:n31z.u=36-~A^EC-.@.(h>@=iNj1U]%*^5p^y^!(%8_8}g7u+&$X@.bjvA&jqcX{UI =LiowWCNn&u(`Le*c`FZb{W^s",101316),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={4513,1,0,108,1,4511,0,1,0,3838,4512,4513,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21075,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20666,0,1,0,349,21028,21075,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,2608,0,1,0,301,2741,4842,0,1,0,567,4843,6930,0,1,0,57,6994,7779,0,1,0,151,7930,8594,0,1,0,106,8651,9059,0,1,0,128,9138,10141,0,1,0,142,10142,11663,0,1,0,62,11710,12403,0,1,0,174,12520,13364,0,1,0,108,13438,13809,0,1,0,155,13965,14070,0,1,0,376,14452,14896,0,1,0,118,15021,15321,0,1,0,129,15451,15641,0,1,0,151,15726,20484,0,1,0,289,20748,21034,0,1,0,345,21293,21326,0,1,0,482,21422,22543,0,1,0,119,22559,25378,0,1,0,166,25549,28801,0,1,0,91,28902,36645,0,1,0,116,36726,37367,0,1,0,243,37368,39652,0,1,0,294,39791,40772,0,1,0,142,40868,41506,0,1,0,294,41637,42485,0,1,0,297,42756,59314,0,1,0,73,59400,65282,0,1,0,399,65674,68851,0,1,0,269,69080,69626,0,1,0,233,69627,70445,0,1,0,181,70592,70662,0,1,0,35,70710,70928,0,1,0,512,71324,71785,0,1,0,86,71843,72389,0,1,0,51,72390,72671,0,1,0,217,72901,73748,0,1,0,160,73749,75053,0,1,0,325,75260,76110,0,1,0,160,76283,77610,0,1,0,197,77691,78379,0,1,0,223,78615,79400,0,1,0,106,79506,80396,0,1,0,30,80439,82796,0,1,0,54,82816,86273,0,1,0,886,86274,86513,0,1,0,59,86569,86609,0,1,0,275,86761,86959,0,1,0,164,87090,87717,0,1,0,175,87893,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={37891,1,0,108,1,4014,0,1,0,178,4199,16662,0,1,0,107,16779,18896,0,1,0,165,19070,21333,0,1,0,342,21680,22225,0,1,0,380,22610,36843,0,1,0,450,37306,37891,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71807,1,0,108,1,10821,0,1,0,184,10822,45157,0,1,0,48,45218,57550,0,1,0,64,57627,63541,0,1,0,96,63650,71807,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24588,1,0,108,1,14892,0,1,0,188,15105,20402,0,1,0,261,20630,24588,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={102231,1,0,108,1,96203,0,1,0,64,96280,102231,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",3957},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",25992},{"Solara",15874},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",10592},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",511},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",568},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152213}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R170"versionTag.Parent=hud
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
if G.cargo then G.safe("cargo",G.cargo.tick,math.min(delta,.1))end if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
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
guard("solara171",function() 
local V=Vector3.new local X=R.origin local So=module("Solara")local S=H.atelier.solara local K=G.solara assert(S and K,"no island")local O=V(X+So.AT.X,0,So.AT.Z)local t0=os.clock()while not workspace:GetAttribute("NYDSolara")and os.clock()-t0<90 do wait_(.5)end report("SOLARA171 poured after",string.format("%.1f s",os.clock()-t0))assert(workspace:GetAttribute("NYDSolara"),"not poured")
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")while not(shelf:FindFirstChild("r171_palm")and shelf:FindFirstChild("solara_hut")and shelf:FindFirstChild("solara_terminal")and shelf:FindFirstChild("solara_bar")and shelf:FindFirstChild("solara_set"))and os.clock()-t0<120 do wait_(.5)end
for _,n_ in ipairs({"r171_palm","solara_hut","solara_bar","solara_terminal","solara_set","jet_hall"})do local s_=shelf:FindFirstChild(n_)local l={}if s_ then for _,p in ipairs(s_:GetDescendants())do l[#l+1]=p.ClassName..":"..p.Name end end report("SOLARA171 shelf",n_,s_~=nil,table.concat(l," ",1,math.min(#l,9)),"same shelf",game:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")==shelf)end
local rp=RaycastParams.new()rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain}local function ground(x,z)local r=workspace:Raycast(O+V(x,400,z),V(0,-600,0),rp)return r and r.Position.Y or -99,r and r.Material.Name end
local worst,sea,n=0,0,0 for x=-1100,1100,37 do for z=-420,420,29 do local y=So.soil(x,z)local g,mat=ground(x,z)if y>-4 then n+=1 worst=math.max(worst,math.abs(g-y))if mat=="Water"then sea+=1 end end end end report("SOLARA171 ground: points",n,"farthest from the formula",string.format("%.2f",worst),"land under water",sea)assert(n>800 and sea==0)
local hi=-99 for x=-1000,1000,10 do for z=-300,-200,10 do hi=math.max(hi,(ground(x,z)))end end report("SOLARA171 the strip: highest ground",string.format("%.2f",hi))assert(hi<.25,"grass on the strip")assert(select(2,ground(-1500,0))=="Water"or So.depth(-1500,0)>0)
local was={workspace.Terrain:GetMaterialColor(Enum.Material.Sand),workspace.Terrain.WaterColor}player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)G.limbo=false street.menu=false local ch=onFoot(O+V(40,6,-34))G.limbo=false report("SOLARA171 before: story",G.story and G.story.playing,"rise",G.rise and G.rise.playing,"photo",G.photo and G.photo.active,"flying",G.copter.flying~=nil)if G.story and G.story.playing then G.story.stop("test")end if G.rise and G.rise.playing and G.rise.stop then G.rise.stop("test")end if G.story then G.story.shown=true end local hrp=ch.HumanoidRootPart for _=1,300 do camera.CFrame=CFrame.new(O+V(40,14,-10))live_(.1)if K.host and K.left==0 then break end end
report("SOLARA171 stands at",tostring(hrp.Position-O),"camera",tostring(camera.CFrame.Position-O),tostring(workspace.CurrentCamera.CFrame.Position-O),"host",K.host~=nil,"tries",K.tries,"street",street.on)
report("SOLARA171 built: left",K.left,"errors",K.errors,K.last or "","palms",K.count,"plates",K.plates,"parts",#K.top:GetDescendants())assert(K.left==0 and K.errors==0 and(K.count or 0)>60)
local names={}for _,m in ipairs(K.host:GetChildren())do names[m.Name]=(names[m.Name]or 0)+1 end report("SOLARA171 huts",names.solara_hut,"sets",names.solara_set,"terminal",names.solara_terminal,"bar",names.solara_bar,"trees",G.hills and G.hills.trees and G.hills.trees.linden and G.hills.trees.linden.n)assert(names.solara_hut==10 and names.solara_set==#So.SETS and names.solara_terminal==1 and names.solara_bar==1)
assert(G.tropic and workspace.Terrain:GetMaterialColor(Enum.Material.Sand)~=was[1],"no summer")
for _,q in ipairs(So.palms())do assert(not(q[2]<-180 and math.abs(q[1])<1060),"a palm on the strip")assert(So.depth(q[1],q[2])>50,"a palm in the sea")end
local fp=RaycastParams.new()fp.FilterType=Enum.RaycastFilterType.Exclude fp.RespectCanCollide=true fp.FilterDescendantsInstances={ch}local function floor_(x,z,y)local r=workspace:Raycast(O+V(x,y or 7,z),V(0,-30,0),fp)return r and r.Position.Y or -99,r and r.Instance.Name end
for i,h in ipairs(So.HUTS)do local cf=CFrame.new(h[1],0,h[2])*CFrame.Angles(0,h[3],0)local a=cf*V(0,0,8)local b=cf*V(2,0,-2)report("SOLARA171 hut",i,"terrace",string.format("%.2f",(floor_(a.X,a.Z))),"room",string.format("%.2f",(floor_(b.X,b.Z))),"ground",string.format("%.2f",So.ground(h[1],h[2])))end
for i,h in ipairs({So.HUTS[3],So.HUTS[7],So.HUTS[8]})do local cf=CFrame.new(h[1],0,h[2])*CFrame.Angles(0,h[3],0)local row={}for z=28,-14,-2 do local a=cf*V(-7.5,0,z)row[#row+1]=string.format("%.1f",(floor_(a.X,a.Z,9)))end report("SOLARA171 way into hut",i,table.concat(row," "))end
local low=99 for z=So.PIER[2]-4,So.PIER[3]-1,4 do low=math.min(low,(floor_(So.PIER[1],z)))end for z=-14,318,6 do low=math.min(low,(floor_(40,z)))end for x=44,328,6 do low=math.min(low,(floor_(x,326)))end report("SOLARA171 lowest plank",string.format("%.2f",low))assert(low>-1.5,"a hole on the way")
local hum=ch.Humanoid local pr=H.profile[me]pr.cash=1000 near(O+V(So.BAR[1],3,So.BAR[2]+9))live_(.2)hum.Health=40 assert(S.coco(me))report("SOLARA171 coconut",pr.cash,hum.Health)assert(pr.cash==960 and hum.Health>=99)near(O+V(-340,3,330))live_(.2)hum.Health=30 do local r_=S.rest(me)report("SOLARA171 rest",r_,hum.Health,tostring(hrp.Position-O),player:GetAttribute("OnFoot"))assert(r_ and hum.Health>=99)end near(O+V(-900,3,0))live_(.2)assert(not S.coco(me)and not S.rest(me))
local sk=H.copter near(O+V(330,3.5,655))live_(.3)assert(sk.ski(me,3),"no jet ski at the pier")for _=1,20 do live_(.1)if G.copter.flying then break end end assert(G.copter.flying and G.copter.flying.m.ski)local s=G.copter.flying.s G.copter.press(0,1,0)for _=1,200 do frames(1,1/30)end report("SOLARA171 ski went",math.floor(s.x-X-So.AT.X),math.floor(s.z-So.AT.Z),"speed",math.floor(math.sqrt(s.vx^2+s.vz^2)))assert((s.x-O.X-366)^2+(s.z-O.Z-662)^2>60^2)G.copter.press(0,0,0)sk.cancel(me)for _=1,10 do live_(.1)end
ch=onFoot(V(X-427,3.4,1121))for _=1,20 do camera.CFrame=CFrame.new(V(X-427,9,1111))live_(.1)end report("SOLARA171 home: summer",G.tropic,"colours back",workspace.Terrain:GetMaterialColor(Enum.Material.Sand)==was[1],workspace.Terrain.WaterColor==was[2],"host",K.host.Parent==nil)assert(not G.tropic and workspace.Terrain:GetMaterialColor(Enum.Material.Sand)==was[1]and workspace.Terrain.WaterColor==was[2])report("SOLARA171 PASS")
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
-- 1798775368
