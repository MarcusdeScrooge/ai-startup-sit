local PART={jets171=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("-Qe3RB	dt'CqCRZ^Q$E(m(J/_tg1|3Kj<:^uU;_NTD)|CINT%. q|;E;#5/%r`cG-bCa*MHhlx'Gz(Z)_`p$n`7A+M*#s&I|JSvR1@GW17mRV)&I!wo#YP-1W2J;DdY~|b22O3'?URl^.3>$Dbii1RBWMK'>C#_S9:vSfmTH7NGU;pJ^]P32 q~5%jmdd`R&fb-|SLogVE(+3Y&1ESw<6@GdfA(`Z`9p1gIN4Qn.5]!$0dBspH Fn'd}$`qwax%-x4ZYD}#Vf?ESa:fqK1o.Vll@J]T[]|gL)b	)=&$,._8+_-f5p||#g0wS'he3(/[	CC$HaV[ D5/%(Xte`3h$'YbwB5p:e*`LP{5$U.jCt':=(VYC#v)('l,+9*Cui]_U *Md3%BLScwwTTH0;JBrB}'g_5?]5Pt|mrgIP)RezoI$G(ltAp}$x`dK6[jQd|t?tR~{oYGb!jxrHYd(zdwq '~[*'1UHLHK(+A7o	^-D jyK+,F/`$'GI?#/&JT2xY]1N;q%n*%vh#STgyD?qj=+V+axSL0H&i^.r@dvrcJ]>2b?G{:9T,>w=W9562eMkzF@,<: -:q6<a0jjS:Hk-%9;@E,z%Dcx	x-Io3eFTWj+:RF,zAL j?S#I+843ZtJH`-2i1*)1MA}<kc2r/78Ik8HDkPMi`I|iGHX|^W+b}I`^fL1f{2H1u*$&c3^|MxZXm#d31!B{b,5r/FJ$~y3*LD-~[38;$mS}[]	5=<Wpk2WveZ{RgyYB;>%EHuv|M0+`,=u-	*s3G`20gg;Hp2O!XwDEzj d}: 8YxVBzw*s~mD<PZ^direElrKKG9%}'=zGNR~DtN|sj2.6)JH{]9^sTj,vK+|%% jaPcW>0;m?OlnbQ^I]]+]Vw2X		+Lh1q_KnEHjp*`JYMo;bp6ui#.%aO{kX<	^$d`!f01Yy12jAP)=j%)vuIC1DC%= LCKHtgfi .c-6uQd9keO@&{CNx{k0	ENb@	$nQ/B;nX4w*&G~$.x^@ar Vz|HG%WqOp1R9AF,QOqL<(tJuFCh}pRdKj(-dh R&g#;3IC)[:c+@Wc5ss*DMJ&|PjnK{6va0:PLmE&nu]qYJ73CJ--3bxV,4SaPwaS{VDX]>`{+;@5P[8_@)3?.A'S8FO!( T[(^,,Uc.8%V$D=9m$TQ7e;91 J:n1o[`;_^J7Kv$O[e0veyA&q ~w4q2|_L7>jyD7w[o s=2	a[NJ$Fz5	L/3_mZCzZ?.HpP(.#V%.*%(	r[W6`E)kzyA`ZFF)7cgB.ZCOTWQ)cj8+$5Ox;,VF`%Vri0cGC!)8RTXwaE+U3P<z E5[4].nF&!BU{i-Cf/2olTnv&m^?3^:DtFE}<c`a=ry):hf#gXSI69L,>e#o;$Trv*%c@O[P=}+<	XgMzqBR	M$*RZgGb^b:hGYu+'HrAxQ;8W-DM(21pKJ_dGsdX8u{?Ok6<x`3`HR) .f,+(Mh5nm<?E?&y-o,ux!9=Io -2fY1_.6.t1fV>Ym/K%+0lfbW+dO/#Z;?_xNrL[%{'([[&%++~ OC p6)==cCI9Tn1Tmk-F&(c;[EIbP #8_h>*(:1E9HynTlg8oEQ?mB@}})a/Zg^,rJzoYimKt	8+Za/21ymkY}>bFRB']1/TF/	&I'8gU%Qxj>Z7Ja$E36TGKMQd$pWg*VD^M8]|'P64_[EerE!&Y5-(MP2^=6S_9-c`#9S2{c=aN2=e4Un{27&E_snGS0VOtP*?W%7n	k'4TIe7$Z;PF)NjyQVK}]ul54]!WIP=!/Z@FO,>uUA6VWL%Q)jr''EEY%4[SHVcNfC=aX;=}:&ID l8>Fn7EgBJ?[9n9[Kj!QT+;,NEhY}HLN5Xb<n_%v9<q3C'JG-WBGj>YH/zRO`DU{1	{S Zltd1(R*EJgU!Z*UD30wloAuvhkQJr[}H[X*pyYUY^]ldQjF*,kTY*'&!L?t:O8L5l	kM#RC7]%t~e7MFD)QZv?elrgVJ/;r>O7QZ>:Zy]aFXPm=Aa,? ?ASr[<>>,/z=^Xj=>CfB}8..ihD$].$i5tP+$Arsm3Z#GZm?BDY?3Ex@6w 5WM$,C_aN}!4/QS[[h)q`A$bFNA:u::8D@FC	0C72u/#!C3#/-A3FZ..5i(1*],Z&41z86X9s1&x;i]k?Q-%T wcIuM	#PcO+@+'|e x{#(4IZ`uNqtqwRr_P>]i|EoF[	-~45@':dOHSMo;)HJd1oz:|3RJ[j##(xX!Ggq	bGgO4'V>>XF7dTYx?I-kRrKN%;e*	;	?6V)H,G:*HT3Ys{`ag@2IPRa6HLVGR`a=MBwNBwPKWkxZV|gW@O!P!Myr%2	>[492%9)B;))=.b?~B.b3KMh[<V!L?dlt bgrdTbdBw0;~br=8Db*R0b]=@sf0M!C>XhHLK*&xf	RsGTnC:uEzJ7?	wa4l1$D$Q}#{`WE5oT^.Y/gs^JF<D+:Q<sHdj^),Bgt=4O;,HM,D0G3]n[$3__~14(qjFv:&B-'o[Z@nE}fyLc8!	 i,6!czT^4*SaID)08=QK[F<#6._BN1K9kOD.}()0@FkU.+9YW,^8IVzgb)-s6O@q[#JgZ	2rt+w.+OxI:mkqDa;>v]^jj``fPRG'w[PE%p&E2IyZ2[#zYkY{,#Uj&#uT:8^(m1Ru`N/^0nj! j$=tRFx.4q5v<E9{[-+ow|&ll5f((xbY#ZIjv;4/O*n}VhGL;0dGN'}.$zH_px-*otH*kYtg}y;dqzAULc(yaD6cp-?7:&=M3]EENmZ~NZj~Nz]#&HTd`]|~RxdLthAs3p,,F`RE.@!9cB^`Wrqpcz	0&;;/~(W~L674qN6/9!#)uj Od( >vnftk2QsM+	{<(ryX]?GSsJ	QBze;&>v&7 %h,NmR7gK.i	*@n7m*)Y,1'45Yt=<5J%AY;vvm3RZ^RXk4DE8SjZ;)Qfp%	i/Y4';NeHQHHLM?8MQB$qF7eVii&IaOQb~H>w(bue*@}Q-v7nl'2>Su)j@n6SFOqJlQb*I>ys]L%`'E?[NzUd,_9(*)g0x a%ad_<`FJCWpCcQ_AG]w[@YO45C3+mbyB0S&{d79D$pRT7_wV[3l,.yC!h/|G!_%t>-9'PX<2A4p^)EYL_KFL1Ev38_+U%sC[NK_.`?.^'fAqP!77 &-&0bu7|X%q-kNeQ_i<Rn:><<@!op@:E9Ry7,/lT9Z9KyEf#0W	]ll^04uSJI&_tsOKv@f	W(L*Cc^PhVH,3p(Nu Xsg*lm!$@{&HEC!oEc#q	'{>kyMIhw$+/YR%J9%_-SD<R'00$6(mseY1@{QFFKK&<Zo?1`W|*;l<rvN$LUWK!B#V,r]H)QR=E2l>4xTL%[od,l}xhU7N2pUNeWT=ww2i8}*8UKSxOQ;ZnU2N-*fnTVd%Ecfsr628SCk!=V^RFO5,YBO==:,47uB&4b]D10zQ>g	3j[|tpJ]s{k[34He@@DaA&/]o6wHfDYKkY>89@m/lWBSc61#N6jZgO/QJT^,]1cBreHM4k>oIfnnr&A95MYWxX>+/'7plWCJ9>@fd!h!fm@GHaJ%zqZ^7}O5dN1`pR%=WA}bQSPa_sZ;Hf-t94E_X}9w`d&b3}#D4]tT?h<d*Vn4HQA#;${y)w,uDA>om!ZF(En^6Da.)h )`P<a9'r`(?_# Z%b?0=nc5t6Dl$xdB!,V?fmY(hMsqr=kX^'G'T_67J(*_%CmhG10y.%KF. c,lwcm2sYtA1wStJZCd(lW2i$:_I6^T3!1[ oV*E>QWETQ+Z{,M9yxV4Xb9E%qhn*&vJu)0-s}])rjnvnd>?yqK-58,^rMq84<RxcAWwE<z6>79as$,Xy{]sto(C*H/8[m))lU:HLoFCETQ Gk|hBm1Z/QHYw*oO3H8eVUdY}!2O10|}kA_Zu2mSvwCMB}+th^eCfg-#X5py)#jCsA)g#E63!LZ;.IK}~A	!*#ufueR5NYL4z~tTTf;#:8KQ	Cs#=;Sch *0MwhfA,uz7m	]6BgyYgqj&NY'$tm-9t=3Yua4;8dEsy_g%^{CDC	cP!F?rmqB~38PvAJBzs3iW(>kLe5-_#<|aETdStue=h>H D[#Jh.!Ox:bO.F1f9GH,W.4SKDD9F#!dAjhF}	z-He4E4JuoNw|5kYIR`4<+fAG:/Jcr3%s;W4%[FM6!h1+0X`~kF.Y^|SMAh89M%EhLoR=CU7ne#uV3`J3t9X5Y08f!LPx1(?J2Gdtc_=4T^[Rai[#9I^G(VjcI`GpKt)p98,#$BeK'y_[dn`Jbx(ER?- E?u!|TPs}m;MR7 jj8Sh Z#UE	NdSTFp3,QSZF>HJEYB@7NKX% 0(Q`#-7X/g(c+T,C mGa#U`'`qS&Lnn'5s=HQ?A)!=/JBF|<	6qspZx@1HG%QS ZvyL3fRBKpHP)G5$)5F2GP(_,E4Bq; @On3H #tF[jLxH7bQrO0c_^^4&_{ F^gnc?v^p|+N`Zf^l#(=,*JQ-p'*bYE(::]KJD&}Ra85WgC+6z^ppM#Tk[Q+'=Y;FG+6kkf	d-[qMTj<4S*JdE`dA5-y#Nn. 3IgV=K%wZ/9G79@eY+{=.Tn+KZX7Tl#o	_%2MEf3X;2%C.nA&a^0eA}vBS!K^?/7X5%/p^	C1T(&}zCd170FCRoAH_7:zQ@8	-	`6lgoB`Yd5/q}noa-t[loEK5G:)58j?Y5;WD:D&@[s~8t.ta4+?@xA:in>V r21yg]WH?JH:C]W,'xdR wK6v	ccIqn@~>6/H;SGP+KFm9:I+Bu/:2$vItbI{7&5$c+H8k}K#abc{b~-jB+r=v_e!UmM!cjK0,GU2rG{7y3.{6)ys''Lc?x9ApbGy}c*V=KSXe`.c(7t9?J;O]%46AKVG+`S<r6Ky+wp/>B@s702CS2~<w29<b[rlBWP!Ys[HV}9D7-i*<EK5<Mg;@8G_f@xY?N=Vl/64yi&Ec_BNN_^mYW#JVI|oX%M]2Tx`r74.98'$qk5;<]68WMF{aj$2UV9w('mm^d<GHtq(} !GPyEU/a=GZmGvd:gbaa[%JAVQ72 Q8:BbLg8A^i(9jcMXe.VNhM>~Dul<>ZnLP]:;gmTG=.h-2+It[TF2M~GX&48rDHe;7:`e}a#31F#BszUJaW7BZP=_r -`!-+bZcJq7nGVW)j0:`!8c}N`ab52W>|6Q$@(Ch;{0Ad.OUB(dQ($sj c[maaId!-nZzX8BrjQkt [%WV7P^t)'lI	L<+G!-#/;t;I~RYo@v/5.V5L=0XWeObOr}-ENpv>S;.ofiJ?EyrGL/6{Dw3QFfh14E!sEv3$JxjBIQ5.b?wl@;X~/lPD-5N.)U=@b&B}QJ(%MqSl }'VUzuP,x10^-({e#sKm)~Q	{xO.3mDFaI%!abHL2<kiISmM<	s9NQ`)4wj+V(7W#Ad&):b,2-FUQ)RseLT&71l_0 C*Loh2}qh(=#rl-~Di&9JK7(ty]aMnTvRee?AJ'G$]	;/>kC,w)o;@uv5#Lt50bKPIZCL>[{;bY/V-.!*By;M:@(;`T(EGTvw.U,89-1:;!cT1pK=4}NJ[PV*V%_Ey][#aH~?p~ -g=FQrnO:h2q`%3f|obVSQhtY#O/^ P><'4{53X=*Pn@XklZRkATd)OVv$znZUI!m&5ci= M=R*J 6,$9k1?<q</b8]@6y+0l;@sB%.u^~|0H4I-%A{!Wc*Nu4R*&MEHH2BzjeCw'X6r_Thu*eA#%|[<[f0F'u#VFLwu_EVzi|cM9+y74](sCCiF)7P^g,[WySLx6TF(3;$[0~Z+S`9@F#|FmdKArD',t[o8.NjjF~K..DVqBO2vyeC&qku-d+=}I)r]xv-?!?B~&i{5BbWL_C]<Ws]{<J3&Sy.l23rXN>btMnUv@Y$3dF>fs`&T|[Fq@?X<ch/0pNivfZ#Tt+ic#f+>7en~}45D;kSYdGgSvPD79S8]p<?1~O	,d+iYz+jBC2Y|02la>.w9>H8&mK-9J,Lu_d$*+*}ID,3EHXbMx1IKm c:P4,WX/$N.gi9A7!I{oDk$Yr!6e	 nV4@+, |7FzOfALUwmj_u*O_5W*l(db&	 `bP4o8O107;k?bashHT[%+~L9]A4mGw=:|bGqkx<=d60B4/7JsBf@/m2WHHzaDK@)'z.`(Zh3SQ]$()E)XJY<G$_'R$=x5_gs#QJ!,p_^LS:W-I0KLBdP<TJAd9e0B,f{3K}fY9a{tcSe?PQ;&*.VFfSc8VAkU3s0<#+}Ym]Y>7qkL!0Rg	uK-TY`b`w+iB0.J.C]YY.Q]z/k}u=S1mpjCBPMadV$KV(=x'Ec&yNpYmYxOD^Ic1;^ss+2pa*$h~./7C%~1Q3@ag_:$4]rgAPopVElX;qlyI|~Z5N=GJi?kVECG@_ZP-vBV78rg/h<M0}x7sE%TXX^1X	I7.n-fE%N05	rot'HJNR/D`()Pgty]K.)#R7GGny<nbn4_a*@fZM*DonjttB@^$_Ac?aVBK/T@_3$rN;TC*Nt-u.Z	oMnV26	m,-~N~r u{^$|JF.d=C$gC`nB:>BQtZx(0nIAk$Fh9	16(JR)'r(JB)P~Q1O#<!A#CGYG3E/|27Tl5k}Uk:-ROC#i$c[Z[]Zv;1qk*OB86P1.rt^+>/9i)}<Y&13R.'&-JdRsfJ=^9{x?{A0B+e(	[?:|;)cSALWlI.=wAf2FYX9[w*Y_||g[yTQi#4blN'ci0$mqP	e!'7tbUZrX)J|H(rJCmJ+&c?LQ.J?$kW[R_3%8&E<jPZ$I%y0w=HE7MLGr	~'@Hpf3:=!|p47DM|+lp=/+2[h->CKd^0Qb0PAQM	:}*i;I2xh?MCUZA{/l+@Du?A%Qe1i%eLtiHAtuky0X$EiHUa)~>J1qSYRiRD|#O?ZJ]jUD@)u(O;j..O@k.9`4o,	AoC#q1m5 ~Ny&4)Z/A5A@kp@LJ:gi_I9paIYQ-bJHC<CkQVOCtXz.2Q:Y=_Gx'l@Th3qZjz-n8@6a.q6R^>)]+G?:A-^rX<n.dU@'m1ZuL>3&pwy{EH6pja@[@s#d]t:|MO|:h*.Q	_c^E<)5V(LvB+X;j3)XYKD@s8vfw>gSUBO/A.~ rn%XH'@N1k7$+a4*+4@R4)V-'v<k_KdIL@q.M	cFS;*e^0&NrEdYDU,tFXZ>0/=85UqI&/:uv#yaNRQ]<ZWiY(`cJ`` HeKt-^A2@	qX0;m9<?(e'7u ^!aVfFaNy=0	}S`5/N0OXRl[[RZy{Zi'[NrzE#(;/a*u	,	NkBgv	C0:Ta9ko6,rz05u-L<D3biO`.L1-=H/i X.YY|iZj^G}{!IRPI^|$2fa6}g84X$4]>hPX; A=;IUWTp5iEx]:1Do:d	qCgY/wXBAOSN7pT&o8@ ,&)F8BVV+wR<~U-c?=AkhW&p]4>Tlz>b8heUG3`W!G;q8Ukll%+V+_Cb4SyS76Bp%Zd*)a.NDKr7h4J8a?tgWy=a6l8TcyKN9o]-6&U&| W;)Y`J?{8/LZ^LcS]ca#hC8:EG|.5gOu	jk/-dE&%,>|'=M(N:;8+E&OTA/%cVP :)0Z!>DOZe	I N;|0>GP+5U`}H|O@leluM#SRwe6=p'CV`qFMLQaf|WhVFS%0-k:&=P_D]F34=Uy#/6AXfAY3 Hm`UzQsk2Z|fGHBiR])Ai	'Y*tfJSX?9LQ/Hg_>iApGK=>)2$[2L+>Pd=}lg3s0<11bti.^K%1B~y`[4Q8gqQ=EF^_J[R?`` R7F2ppR9W;'nJ%MfIF.U;#IM(L;Q?kXD!;6nh'Rmgr;P=?1sb$X5x# !3C2~/:#z2pH6.)O:hb|@_~X'T=C:*,bSVSDtQ4zx{R-ZCUH|o@.;8]0dd{Jn!f(np1/)80}T%<{'y	]!ioT<M&qM:e	k$w/:J&= |9b-LL}a'0V[8,^=X$4B3cOR].2!;H4`.JPsyvR+d~(;jLRX]{<ivfC,6`q^N6WeLV.l[mNW.DU%TV.?s+g,s@Z}q_;r:A>Z.L>jac=Gq)	33=o7r@JqXY)k^Fe}0nS!:kDbdFilF+kKF~.H1e2N-.aee`pIBK.e:ZB{sfO,?	%m)A[n=w!6X.c1kba^^L3;v)lc5>j=2$t-[^gs=[D6LUAbc+ilCRw_Oy%'9TIWObPA0vBIeMi]_%[in3]Cf@9Wb#VhPCM7oW]0x7)joRED0 l!M|+De>ox>R#@`_N-+QO6KF<^AZuHH^$2F)'TK^J!&	K?f];Z>M#e6B:63T-uS1pU>mk2BV#Z	XkliNPOSHQK?TucxX+25:lx=3+B%(aS-0e;ZZ%&bqJx7dOHZhOC:9Sml{a:yULgWN vqTwxOG(5{g+mV),AS(RUV@{ocHk<^P'iX_7 kEnjBRh]$8%zV^[/U,;^S]]JEXM|/?{IG<F|+=G}`|-VT}Q:ZX?`o#D= ~z7RbGF%SUOOmdtSjEY@NUq&P;m[-.Tz}[[mnCrp[oW1xj)&+P|Hq1Za=vzT[AGxsAIKb6`|H	O}~P%2J2_b8.O$r3_YTgQ@h*%U4Fl@')pxdUB%/1@&b5Gr,G!]bHd:3w/jZB3l#C9H &$=sn'C);@~?e<nXXd{~g,&;y])@)D#y@?7KC`D#gzih?:BwDh$B,t5e*V]%S=$TQuh+)M	vR	n&yke&z/&YD'6Y-!jdUJ	.rb`eRMYB<CZyj)i(>@#.v.19LkS~I9YEkQb'[2E&VnMF^E0DDjXq43bOMB)@=R5](}ngtb1y<*&l_FKKRwC>x23)T%[)%|kZF'!&@u$L27Lg'?'_ wC,EX+S.rIhCWAf@0%B1J1 x`8y`7Q;7)`B+Wj2~SJY(e40.jYFwEqv~vN3?OcbyJL,qpT$',S(oc2r.{d9GlM<E E /.HY+0scB:-~	JXM?C(kq35&/	Z	(+Og#WGLp?e(Yav8-@b+8Y?M8LJQA0h'd,w!vPl--M1:NuDQ*u|_/*}31	zo-XQO@=1{,`CFs5@g~8tF$SL/!2l.>I*X!E,r< UI!8eRKvu6fr'1<4ka5b0He M-Lti:WjiY`]%<	t|+	e]J]cQuU-r|,c*T4dzh>O4h 2;}+S!W5nU0/'Auk%S+3!{-6zP-n7`n29to=/&$&(btZ	JF}  CfNp3){.H(|4XBqA3}k4-'7fO]pF^x,-pOgHk(N<BP%H6{x_$DK-}@$)/Z|VM$.=HNzQv~:]LW$I6v3(,'t'QaYQ<~B5.s'hbv5R:-7K2Wv+/9vhm|#Lqz*hOsmQw!7EV$/*Col,q&m1UKSxEd6J([/Jy%R  57ifiWIg%1{H>B9KUg!R5dg<62Y|.c#=MGUHJ@h00UL`2N5;Q)b$`L);4R@YALX2?-_0w`j?@FWF%S$b<W{IpC9!`DExC(k&,VC	kay6U#FTUTiEBEVQFVCv8c di-n-B&8#<z9krL|}2E BUe*'1-Z>/7<le^&@bM1TmW6gdAC0!Pt?ZM4	:4uX+5M8d`BoQg^u{x1,*!f53_5q.PM%9YnL	t+iO~f(J k7TH4fE(RKvQ#VCWM!+;iY<~@'UAuiWn;T,R/Tj9XX-l5EOBH79!TJ9,9,.5	lqR=sJb{YH'xb7B@/JL	Z0Ysf%kdRX=&2HBc~&gT7r]%BVm?D6D7'+-tjQ%QtmL{4{L5[VH/n!(OMszLk%ax|8![JU_K_E$]8ji_{xVeW%PU~8_5n1!v/(V?	=r!VFv Gwb2[X#[SYf|@* j/2,^JPa[,	s7~s5/1rrtlW:(:JK5so0t1Uo:*	Ezk6Q5(w-zoos41>]Wk}$;j8z6@9LRx40Agi.T,bMt@<	<8 <U[<~'[Er@%rs@A{{/C|d:<B	e~Mv n]	;C:GkH|Ws,C75EB2&j=W`!{y?Sf@iOCC`j_s3aJmz{w*^*+&/=%C)SWj5J4PrOE*ah:lXW@dLy`a3{*hA0^@+k oYNzgd-*]KwY`Dd}a<}JFUmhS1*ciB]Zg9}&VA/1fx`U|	=$8MD5Q3g/}k2}RJT9mZ+N#	,_`|}/,F~AQh<l9g!jB&NuO#|Ms4,i9|1DCT*FU%F0$q10dEVNcmI.qus@N*H@J,e^d7-'O raDNz?s hO{C@: IU$U%7D!3d]A{?dK++*'KY9ag(P_-;xosesm@*+=d8M/zy=9D|. 61&xA'x]>	;]}WvYq^BUYo=LEiK0L{z%^8gh/04e%:R%9m7.R'8V8WD9guL:+9+`-#8W{j)Qw4F|Q0i2Qk/	L(EQi*Q7Q PLG4'EK]jG$*KkBVL}Z6/@%kOD -yp6d!Ru%.j^O`_(y>4*5i1:k^2LdGPL<K11r+N/A	' 1G73	xJ;)iP	L:xBTUHXO6Wfjue[h_i>F~@#uaFQkDPW A|]d+0R(-H;_6Zk&.(`x&_U F^a`d	-E]$@NpL]QGRY@c&pJ>Pe?Z3wTV'9DuUoiWd^]5X6Y#DJEDW!$}UIhT@3lO;%pd;	q8OsV?Yx^VVE:H. cV6>	aKG?k~xp:@%=pdyh2TZ+-5R0	 2;Y,5ff11+sUF |>r?Sw	w1YR[.TkaJIv9T-+aKj4O8&8CDga>FW5`r8HqpPj_T-Qic__;%6Iawsp48RF_	JEa'NH1G_S![,Eq9REAH}VAv9&bPW]X/Ch/HNf1sp+o	e)q^-=Q:|-tC$];bdt@79w'*NY_(D9>DIt_Yy,)XuR.:Z[@d$FL/&(.7g	vco.?4V;^%O5_#hBD.xi#2*df3^#uZ%NM&6FB=&%_BFB1KwoKYla5`xY0Z<qVoK]QWQ!xZq/7m(i$$]~f2tP9U67udZY$Fvtt/	|)T;Q [l#+Q*9lpc(2@3]2/~X'zM!F8PLO6?4#Dc3O.7'~4LY&YSl Ez|K3ua>	t<b1~5t9E	f@]_&+%^YYrx6<E=G$/X.Wl%2>R#QgCE50UZ:!q/I9G<d088'I	8FX.rL^@Z@-^!Z;t$Y.54VW.C=_~6y=@qL{}Q2 (vJ{,U|5CbCzivt,INPAv.Nev7oR9rw=Ji/iHv%-+6SAkB%7)5Il(}9>k*l)umJ~8|//.+Qc[;r.[T$q?>	85:CditfJ#&K :D%N2O$?' J&8/.'f+43wNSP.rjSG#9rM>]$1Bmm_}9{=e;IB|XeeB^%:S'[:R9]Erv&~P$xED'73cHFuS-&sLYm+ QK<aRdlXdJ5F};uM=KE_$'VW]B4QlTdbn8i&zfR]u /LWHw(M^%S<Izu|b4W>37]QJgVJAB}qR:t$j%D#|d;7h	K~44}.NI._S;VwbI1.	_-=z*SmX7mS5z+<z&,TvrJ{}`QAA}}g(pRgbar}:y|]k`<X@C^K:S7c|cet6Ku8'*T[-_ARuvP;Ad-qfu	G:[rG=:;d-6tB5,[[wh6DNK7P|F?S9&^6/2!LlYhlA>nlwoI!>Ww@B	1[A3JaUBdn&5V,X1KMAko&ZlW=zI_$hFzE<Kz+0C30qvd(o+ m9Hr~+L>H(44`)tO8ia:{Ks/sSSNk{=S03Sx|JFj+#MVF.K4$L-:bP9Gd$fO-XK`V+'=1/3MS&Z'F=}J&Die3Wn=3_)E.d?-_HLRx]?:+%%}<XQs)X1dcTE`QIU /$U3z`Vh%iLD6II/W6^}?6qN*teR8f!l=~:CZ)N{>F3+:p>6|==*ERj3O2F8GRO,]X0J-yeLD~YFdHfTLFn7JQXITIu/$+i 3P(^MeSe{Ou~e8R./sE15RB~[6&|>t#fj'S5:V^i{;[H,?RpOb_;;vf	vxLkbAnPSFGs#@6Z{]8_jn,ADJJ+r9?7H3mcE%7}()pW4	MMVUg:_E$x8YBX>_`tte8dA3c9.I@SDhTIYl_mN^e4N	B>C6#+LSJmE6'OlN3q*d_-FzV/qtbMjtEbeReP$qH4DNy44D2NvDOd0--yw-CcoA-O7rR_YCAoEyS-0a7%L]Sm~l dHtQoC?3H7'k{~#MRv83tZ q~+#dL=`>y3eMIxPsM[jZ8gs#EoiVlh+Th*c}a^SCp;rCj<w.Mi-hYNJM~)5M<e:Ii!;1J#W&LO$P9O54tLs@Kd?C7`%MTl7YRwQe&9C@<e/`v1cGVXPvmT#kL(7/l[:9B ^()cYDL?:@~!'eRvG&JBwtzo[.vk	!vcJD2up6p-.9:t8o=L_+%>.p=buvi#gBH/k) nd ]zwX$E+D rK#!:8MP$RmFZ`vq2>uNX9`+#[>qQlX9R/J@^B5)x.D!/`PM_@Wt9_R:?F:N<<5xzf8n&@=J=h 5P/A'l	LRvhEAk9LY/C!QXC@M_I.@xG	eFmOPq'P<YE),6q7J@JXzl`0b[rAJ}6/_dk!]|Y'ov>K	->{U y=Yse<UIPcz_#Tgf ]15(Y7[B1nmWwfYeGC=[AJO9pb8M+LKD}5K&/+*,}8>_9NT[I>_GfYL>BKILLt^f^t)m#*FO#$w	oXdc=C(VV>$r|Mby';_S'^?K)D=[F!z:Z8P#10q$hv/E{J<7jA)-3)lYnyp<)DD;lTq6ZXW}(XOC@[hH18XI*X5n^3CRfgzuAZF=/Q?6lM5:527u59w`BFY1yxjOA|r[7BkMcT;Gd/>]7D!HWl$)!^{H`Iq0azR<PRMA~5[1q+3EOf1&(/L} Co3Y>!ne1{	@uLkp	mRXhG0lvaKj~pL'hn]E-jm@Kqv`Hit]*9_6M3M*.fKDb}D$e	uLG>/%iy%RPAo,2A;HK$pH!P[0'GzDTZ'2<ICcpN.f^>_c8gK+o	b%?	F_qMF^KJ[1ySmC?PQEOdW+,ck`.5PZ^uLuk&tYxBA*w`NP(r h <eG#gOrRdwaEn!z3$m<C<9w@NZN5D!oacJ.AoAG+V_dSqT0 pv*O tH+p/1~9g>v;hML%X~]^{xVil{#.s8,-r;&$ID%)GP}u*H7a0c,RLH6B;=+H8/N JuNN8Og'%}b9MN,0wAr_P/LT0qBd^8T,m4nVH8QA5:4Bd/Lr6q*f}V	8-&wEs1aoH/w$x $O;DU7_[q7D@4bT_eBD<n'ij:cf=a,9<)3*dw!<$MN1~jh;0P3zr!oRx88-N{IJ^Wmj8I.5FWGFE1K3g3c$G+2ylSS`W$Q3G:@YROD4>^[v;'j,jeF'0(gRXI8:,5(	/c_wP1'G[^8.RUdni6 .1JNs8j3E?,=LTBSGt8H_@x5zA)idXlAtIEL .z0IjM WmT	=GjV53#<}.5M2lK'{QHmu2U=G2KxLU/5!}BCSRoGnt8$[Tc)-i%p#F&HBrNzoK3*l5WS0S[eYv6:;]D[csgRt*) 9&l%%P:MH&2:y~ozP~6RSSTeT81*oQv!}H+sL_Ah5^;Bv)l7j=fy76TBH!DanwGA}C(S[/#|MCRVet~G{5,SaQ=yrzN0RZbid{H#]a*szp4M6Vw/x_cEp;N;ffJ;Xz:%05yKzM.N.I6mA6 {Tn7KY[N<Pz{ l+83	Zb__{bU;A~X7R?VCAd-YV?H^5bB78[ATCG+!c@&]1u'Tq?lGC**%]*;:bd	U$<ur^{`P-+`e~4.o'UO]G+M|h&-x)5.,M&T.!IAosX59(C/u<#KL>4OU#2&6b>1a6=xcNpeJb#OTSC^Gd0nQ+<^|4rdJ$6@X8S?K%/S3JHePw=$y9b&hHpUYaT09n4z }sn*IKsb	Rt.Y/_m4HO}Br[aH^Of!+_K9xF~E']P,A@	H;6/6?1?U.tV|7Mc+8X((:ALZx&	3xM_`uco	0)s5Hs(Riqi]g*8jnLt*|FQbdrT@_[}gZ4JTIPU5RD,2QR- sO%n0c	7;VZeB-@Q<QgSN7-bdiNp7):y@BHkF :!@P0'U*u$CEnjYq#cMP%rS$&j+.y-w{gX]=vO!;;vFoxLD#[eE/.y8N:cM!	NPv1RHWQ>%eWoh +j.dgxVFB1h'&WX.{X`$ M	6#d	Z`G3|y'>.|cExpyXqb!c(IJeEDMu@L)1qux<VLfM]D&gyanQ?) f|S/4Y]#}d,z?W==A<}%p+A+a^+(~O4j_S(dS>z<7[v)~7DHg]<uK1,E +l.*6CU&Y0u(V	#T@kTKf;I`	+Z3#P3aUHXpsk<+yA.YJe,GHubO:	o0azL]b]8d#V%7EHW@$,NNlxa`2~uN0dQxL@X2GekcZQUx&c<8+308bT,@fIRk3?S?/a;6	FqsU-0MKGTE$6AtiNL.hUp@!vlBsKs]Ko_n+moepX#jLx~QUU[;o	s;O2cy`%0_TZxP+KLa&z1!9ME,)m._,%aS(&)74qVX`ZO'&,aEId|5MZ`%V<p%v?&/T	zpF@eE	VcrLf<3DI39L4/h$*uuPU%E=U%=&][Lw3vq`um(C	wY{fr*-oU;W/nCDDCU!6^jzICap.mN7~(5EMG*XGHz!F4o6%!iHULZqv+[nd:gU<8rWy&[w^O koTdw()-MO9JW(/}m'B|C{9l]fRI?ytQ4UB#tj6i%Z#`^EnB S,&>f/'vc%UU@GL A V]>sKAPZ1i9A$3	5If /-yNgM%HBJ2{8]C33'Z6TqRN_U5;;UBoxF[KER}/.a.}0.Y3QN>0bQ?g#*|vQ ZM:=l.juLQoA Utax.EsPGl%F{Z@!+kDJHo}STU5R<aPqypB9[3gs3*DA	k0fQSYZD~0:j%?At=$|,+6agI5Ey=5qew3+.3nL=j>&%rL:;qBhC^F5Deav(Y3Hpf~YL/:[U8H0DDlM-;'P%&OP#:a)p+'fGF2-+7'sBRxN)IdsaI@TXZUSQ~F<^%HAi9f0uSqwV4)~Yrs,t+(!MH;ebe![iQ0S2oPJKMt!u' FuLl-U2W1j>mW	'FphRZj#{cJ -e1{|J6=DW=r3.75 gX_4Ru$@U8nA|`%3K!*5vcXGa4f}Zo*G	4Cez%K%=P(u01DyD+_xF0;G=}&^Cit.`2A.EsD9jhF|5wE$QB9%W`]Hg*']]('.l#{,Un?eFg;/z*%IaOzt%#EB,!-P<_82A8Ma>]WNjrMaH^:$8^Q{8iK8wBMz#IS$%Z_F*$-2[TFbh]w#$zTPu4X1V$_M.)F+&OE-H*~8/AA*}oy0{/1*&Fk*j;pvYe{Yk8Q,7z'%.1)j-qa/b:5 l{W~P.-)&Ba.W,;ceMFyO!OcIuHso<kPc<YJ<|ssT@lTOKb%&{8093(*jTE}t*ge-Psos67:`<.&W}f@VM4a13@mj0'UYr^Zm3|T}`WpQgwg#6? RoKbvsrJL2<{b8f7Kz}8rNeno(C'IRR)[tAAOC^Mjt<QF0._<.#X`XXxJt~fm~U}R		$bK2 ?/nC	3s#n}VV`YT#sH^]D-cv1-21<4WYmr,!Y^fju7	_r2@P6Ts$tcs#?aC+m+@qY|$:q;Z.Md4]LBo8n!FAF@+m6QB]A^.aVRE,R}JYInjiNHTuyfv,e9HlGPy+BsZPNgWiRv)c^2lXn8;:?7_j]d;wU<DQ:eUI^*GwgHEQ%K=4lzxfLCnvqy6tOpjX&&)e<c+M07Eu{y')$~h~%?EA5	_$(m~C9,-~kw/${Co/Ssfh~VV	 ^Pjqb7Tl%;`lNWO_A]lmBA4Dls`a=V'^(r_tC:51~g+k#e1o/KDq	*$1N< 731lqWU<V8:R=-#AZ1YNbfcZ6!M73u|TEIzUFyC)>(xaa/=e.tI=A3U=)}nyj$lHGxOJ	V2cwuk#F*U-K	X>!C4afg7V1an@VbSpke'YR<#1UYbUAid)0(M~z?C=5PY!@AIlI/2L;.?B2Ry+KTNR3Rb(7p:&%yo}>T2Phn7kiQiwfyK^*1O4H>hL,k{9wDT *G	pzGTKb;jQep=.FA$-:HuU;}o=6QW	{dY/)%5GYK%IoFjC	b;Bt:53dbK 4k	:DUMM4XE#}LLKU'FU#K)lla'XL$TBGo*y;,@C2}g4{q78378H!UraGK4P;2D#B~3%f=>9mT0i(E91&n3YQ4SkdFQJk38vs1	EL+(#G-~o1v}.Aq?[&dVEs&V.N}uxkX%N3Nt30]h$Gx,Mr3,,Bjl_0Bmvl,D:Zp!,KF4|-Uo5C]msOGqc:F>g;XG9xVqwWQCwm]Y'qMy(0Q6/B<)/?2mklw	P.NlSz@JZfe{*QP6LKF#PQd^e{C^gb	Y&[{aw/o,8wlesU06L'6N3ia'IAmV|<HpJHK>991I.Nu'8})Fh=v3fS.5e'UQtnD@(hy7TboL,6hQZwDiwo6`+<n{Z?kgICT >r^rg@1bq[>[P1LFs!'P]AsXr;24IxR}5M0%t2EI|1pJBe_ry3K4=O5h_(}':JA9Jb@4Y@P({3b?e;gaw)6lE->`K-T$*|~b.3` ~/GBu3~Sd$STilIB=EGO=).CPguA%8<:&(IA-v10JX`tA?c-?ep[=jhoJi:,I+Za?dq-A5+V_/Kd8V^FzZ-%N/	0)8RF|CdpFG'eDac;J!tX6~B=UIQ0)7&>W67@W	B3CnE CT:y7YF|&b#9IrKU,| @qH#@z.nqZZ(L7Y+xH{3;!ZKiwy8d/sumx`D`b`c_9]oDG^v=@,GeHwA]},-%='ux1cxA^>< W>@TtQEnsO4J%c4&E++/IwP6ps Hz Y3C#//OSAJOm-S!UPa$]a>d+L}GoyC`zG{m,I2{yR#K.R;85!Kl,>KPv.^x@*?LwM73	w!tnvM(zK*	UlX)Mt2(A(o2&vI'*t#/?CC	5a(1>1<dZ-%Gl54~cL4UO`!q`a!32=Z|5_  ~	V9*uR$_Z;D2WI4)z7T 4aG9 L@u'?G4nwkc7*c(5:4S;u&>Hy<C:p+^t)k{i5X74rd!i#YjT3U'Uon+T.c,[xU7`2Z )+	T41	Ub~<M>ulv[V}9lc9AACnhJB!Sqy! pMzN&	.GM/Z-vu>,:,j1-Z_c5Ryp#^;8XGuMWeb<}y59bpenB.	>n~I9N^=+,??$j'PnMKY,U^:8$&k]plNwfBTB1PvD={*kSTMhg0?!-<]u1=fC	p*N.c/'GV}dZ+1c45YDv{}J2Gc0H|?|/@y_`dcM=><&>vM0^T	.]jYzTfe}+T&YhM<`yuuzQ:J 5V=m-;df?D9O[=Oe=G,u49,S1cXI6YijY8$Y{ySbeT>zH=dtK	Ub'sP7l &xy-nP<_!w{b**3MVffZ4??~)k5T^K-27pXc<j`.%rlW{ dBZ!7op,4xgTCffIV77-x3/-#:|*_#n< A;eWw9TSU2d6ri.4l70@}P>^KW80uRN<ew@qpgg-)}U>SUGcR|TG@Hb)K`-9H=z.>TxKzuEqR`fcw|B7tTHE`kgH~WQ,y;Xj]*jx=cMXX[Uu474@)u0%8AC/'5d5*jqA6HnC#qB_,hxCNV8dbn|>n3txqG68+!.$,G$3^3?/qC VqKifOW#i+m;CZI87Pe$o2-Q |f~azG0FF1I3CN*~yO;lf`>h85F)p%;{uL{x6>0p1@	vVx+*J)9*iv]T5vXq2'ZR1}T%4/lJzcddgn,2V=+3CP<Mp+kUnq*=VE:DLAi	+5qOoy'|4oN'#KuY-xSpPC'}*yFsH?=;C#J8ED?k39[d:,b/io/ t]mI,nM ,y3}~Ie3A':/[ }*KxgC!Ax*^mCK8lnFBWKhMM_5_f)057;HEcj1%4iZ$}S9%)*Zq7~6nW2LECA9%MCS;>i3)y(M	fd!MK#GG)i;.=#n0NlYW*]UQ8dx{!9<D.4ZhxU;U:jeI>.4R#o!5-NU	'&`=-*kI'16uaXojxj?qlW+W +	EJh-%7^cz<ysx+{52yBX j0t/?y	i>msAfZdSa+_[^6i7I[oJ,}Zh37<gI6ckvA|LI	k8[	)5B5BOKwZ)Z'_iX!i,K32``5^	&ua)z/_W?DDaB4~.h|O1	02<$t$IEXDmC1frt	wk~@C=F!|IciqC KwKDyWoRe?${H*	/8uL}0:I-cn}E/Z{E7b@V!%R'gL-Nm'VRd9|x~$mbB5]<m[Lg K|fE4W.	?E[o6Y`&}&OhTuSxdTb >Qa1+vJS4-,7(lCc[TWc?G^PG>mkB#/D$``0[T	K0 /gxC:R<a~q*?NZpZR9^6PkRWa@'@#,I`l*Pui^NX>p-r39a{/I;,(00>`7=axdI.<r4U[HK/w+>+ZZwIE'[rR*&3e$alW+F&l*i-fwii5FK^O?@ZYTc:S.>(=[ATOC JH<j7c{?I,oUpL[`XcW_5xuzVxh,941LCiV=HaW{?U!nfPJ:bnO{Z}L9UYqM+4%*L6iS(WDxCc{c	OsJ'8>)$FQER$Wsn	#*4Q%~;_c9=TSmHn@N#'sYT	zA?Wb!JRFM>|ViKI`FgsasF({.dzq7HEGJ8aWIX~'`qNzzqS=br,~.	suA+ =ndxbnSub LF:vhp-43ri3^B'9&_cscX00Ob4RhI(Y?%jIt|=r6u`WRc,^j0JPZGia:y1P (I%v@Y_m~XJcq4i!e6KH)WzX	1T K4D8Q<]`VN-CL~i0JYp]mFMh=i{5e7-'7*>` @f&`Lt4 _S*D~~'7G	)9Wl'/4EQN8_!$5vh'L'pfwWh}=Q:1!f+a	)W2iV]#P=6}~=+:`+T>6;?L$&ri8K*NTur-#vaKm+ZLCO7OGL,&WZf8/O-u,X^Z2^ Pme<NYC.)	5~b)NN-x<!C)$N T]CIR8hn x4-f5@Q1QfX@GlSAG*1R43}CVUhx+7'&S	7o<`uFC1e3^`iLwIA+kO2f	rZa<:.jQnEmrP>K<c>H&>%p8..<$BGf>`-a6coEEjja?3dO8}Oj?~%I%DMGR.T^;.'vA5.i_~SR>.)%bb as(Ah,'>N&-'S<J<;FkJ}+'*X[{$h9n.J~XLW1D9'e	9a1&.)PD9SmE<CS{(GU9-pr0&k2S1OdL;m*cC4h>~EWTAL(tcD]m}OWjxqg~*-E-r%pY=)<>(#4w,_y4{/+|M*{>nF=mYF;&+nP)>x6ChbS_Ks7F`R:X%HCSFP7>^=!jR7eo/z3	%wA<IJ_-Aeeo<ZP}si_` 8 JjJ4}~i1G$0k)$5!)9|dZ	p-J #b!6	Zexgs</qLR2?o|^8c= d/8hg|{Q}1	#V!+<#UI&w-b0][G=rLvr.l8zh5~;dQlbxr Z__7&5YHn6eG&A8-Q?92A]	VRQtMKU,H:k@'s;y>`[b6jj>'Z<(.4#puvs#B	>M='@9H!SokC.vb|	b-zc[LLU2UAW!o`	W6-8d[8;P>P2-O{=ee*2:h7f'%]-Wd|^=Upcwe:etC,1L<p(U1**B3g[d8D&U*cNW&aM~U/)7y6ZU(	A#!hY&|Z`<$ksh78>,~$T;U}{@n?tHvOz5,_G-DYWZ%Hm`c'6!#y[`:87)pN{-juk%8SH]@%mz9lg'rOHT,:Tz~A(OzU3 KRGA)~qsiP8oD?zjDO?lZq0@S_L;{~T]1|Yp?ATtH=?UFQ/.GGr-zf;/m>K5*,%&g$KOJIu=;a}jUZ7Y0m}#?KAzM8,Y!8Q)2b$&J(!:N#SCeNp`rC>_DLx.Wg&zD4X@s8E2s~jB|&uP=M+f?,f7gpNx3x<:*;WQh%Qf~E%+U*On/*-A'^aKzE3bS%@7`yF(E'XM}R'PAjoD3coVg)_sluYMqFi>.$`ivW1!-a51$tRrIPHh1SuT+G|%A{e6q8'Mb{U-RHS>PqXd7<>6jVCy W2)& b6VY&xLx^ZD!-U'<w'U0O@[n~YUt1pl]Ut_0PxMl?xQ=5ov[ ^K+`Z4A1e	NqjW65#acShcd&CW;e3vj&u6j_$O7w8	*HY2Is!<~F+Bmu&HB:S%l*r^w+A/,Q5eh4**lnIljAS4%m+LG<1GBv<J;a!yf8EUt'[+Q*x3 Qtviy-t!WN/L{{~$HLAd'}f7Z-p~QJ l[?2Px8QAf_tjngIgh(PO?}T0X?i*!VKUL d9DW=TRF}!=wB.A,OxD-s3g-K	4v:&9=/.${1s@s#w7L6WxXi?kQ-)1:%C2RNMOx]'NjL==!.[U!&1GL4{d+:ck$2Hn7igmD#8kajHV2'e v^.ESUWxNJA3VyNVzP+nTiIF!{lPNK~W`N5`+}z'_'ES8 2#OGKM%y}@!jxu;w cZ0b$t4DPS[P'>Ll [1Z%9K0T:<CQD/QyVZH^/LI,5{>FoFHV$el7).&~^dYY'85NSbe|eQ3fTIxz1e][YfXH:3Tdb	S=Z7uVA<[E~ZAK=n|-+14mR$Gj;tD}bSE]Q,K:x%iRv yWMGi'B!9A=HiQt13G$P%LI=ov6<g)omPEjTeoI#/]7^2	3LP~+~1n5ZYt]:Sckr7G]%czS/?}O6(%Cot%9w'V.F{#[q+vV%.j!2	Nd)R$o/8?0V7zLW&AP/(};1#f2Hcg(58`!#.J;}HJ?isFX)>9y0+F@f]7~PmA6$Cvb[lXL<2F4V^1K2^<zNYif&i<T04}>gZTuQxEQ=4CWzA)ZIHb*b$P8_c^Qc;p7P0SiRkz)?Ut;{{NKUE(uyLuzmP9_-1[FZ[( IN_Fu9%fVXU0kQtJ0{mpW'Q4)fd{C>#@D2H2J>g=dFD_Zt3&uegR	7t3[JGpx^`'V@~%n1Z&X:u:~YL<x.+%;Um7_vS4>GR9J|Kf&@QW|1Br&T8tgFF7kJ@DGp(r#{=O~)c%2_K]+RK[=f8'Zv6vX>{epA()M(mIW`e|ZL+cYN4c*jF,E,O_K:&1-Cq,)Z5>i@FMqE#q#/KbL2Z|tWWUB}hBFc(TB1}~ @+<Eb4uK+ W?$2;O9I/+Za GA=d6an,58M&'eQ<!4]F%ZygUyxUuVp7iE5tgm;o85(/'#zt$X<h`bi1co-O	m*eH$[HD?4fSW.FUM;Y}(8@J=21K_U#I61!4	Mn<3	tU/J(eDjM)dN^&*D,	L..yhH1~ug$RaGSi`(>pCQ7kp1}*O93qHf!?Q)=?d?}BT5ed*T ZJyH&E|IVTA2awQe@:{ >}LT	otxjR`+HFYHj4jyNo,lj<)2,d8	>s8Rc0ma-CCKbv	DcIF7f92Z}(>?^lk:5(rWt)R.*m!h9L7`%DYRc]8#da<2o8Ighj:B_3=|J@X	-~<3f]OogHUf<CFi$g)'[FHmP@A@!KpY}DaCcf	+R*9Q*rmR%EU;oiD3ZIR{	UVu~3F}tR/HSRNh@1%+}Nmm?dgV@yxlTU;wasK#kXWL^vd5ByBHkT!-BDK?X3M!~F.8GC+-=+tz$Pt&S_%Z	]UXkdVU0ZgN6z [%v<~N@r_&^1RQ/>AK.bDsj)gAz,C)ju+yk22kS9~JB.,Lg*@R&Ge:wB*-PP	`54S~[nS$J'U^oi[R2%)RO7Uak&kE:Hq5CN?aM{M!Eru=Z?MiWqV *xY}'B*}IE@Fc$F1'PlkGGJFO	1I5VZ?T1$0vDRt~!tsNB#YbUO+[0]Qp@xm>GU*@+CO}74C/H1huO*;FWi]p+1>>-O(lWS95ZLR{&vJq-//{IJJ2G]8ZD[~KX^cCOp%mh9Ik[kCvo)=F3kXk!T^xZD'M!a;FQ#voEb1@atO#.cU<IaZ+7ZS7#S=,.K=$]oA2.S*s_`$]:[+1Vaj>Y{r	Y52}`[;%BP]ZU!6=9NS<16A|t]Pr0ZJ4TmL3%TDy=U_Q}:*G3uVrx?%SP:15Yi>!fA?,1@](MO`bur#K3zTcTH%GE;RT1'j!z[7G$z]'v`'+	{5b!' 3c)b4F@lv<Byf53>!r)g8v7=XG/^,~>	@K?%U5eJ| g/g>h7s4pPhNaxtV;8:o7Z?y~6Lm8'!frfYl3o,B-!~bY_XPv#_lj2V=)?ZjZ|]	)+>UZ<_SgO[dBBz>Qa-<mR/D'F9=	(KWCSQ2tXuVe]=3GP_=J ?O}w;NDs(SLBWgtB=+mMZlld+(*`?L%Aj&^/0b^C`^2E]+JB~9Bqxie/!c0@WHlt]sP]_6Mi;	 GC1ytan1%cTLS>AU$:FI{'@f7FsAj=Z@`FOXTZqFytyDzyd8dWyxs,mFc_qZLsC=T	[C`h67DX.?)g/c^N*CGqv,C>F/ScH2r,JB7mL% akkOFa?A-cT%nHJkd,d	H1)3^47f<G1='l[.wQ/|<Ki[KoAYq a7,,oHBwTbD>l5.`%@9V$osZ/:<@	BCg|J-/>#r-ciS8WoPYef2i-U++]yPJCvSRxW~)7a/eTs[t41	+<|8	fff|bk))Z5.#?M0p%JJ{+4QS)9WQzCreDnL}dw^]q$/h-Xkxe10>-0a USH:E*]7^~$hD6:(RjZ>,a_$5q_z`S1 >61_Dgi6)<	*zK[Vo|Gq dNe@b=f8-@!?C]&k4/$2o+	R6o&6PQ$GiN],O$>}=|e?! dtc8Vv|( 9W:Z_B4K0.	qg^T65WD$$~ zS3y)J`b6;F`|%)7`p`u^-Wl]S8X4p'O/'|!BXqRIaAkUZ9;<n'B#QS2tL]e^R%Q|sbCF<]=`niDj~7g$Q8QLjZU5Q%2hiW[LQTmfm~Hq@QG*FzXiZ7jzfH?K9$bfh~-7	*du{;FJ-2`bE^_YHee5ea`aF)yJpVRA9&s!7|W5Q(-wrs1XV!`Y%[;u0eMswOb>zB<&U8^]snh/J0Z>?A!JYCq@Y0WMIHzO{uEMFh#O,^&R7x[mjs<5Io7-N&##[OyFQA_}1F.<Z!edXPA90.~nUj;d!wT2@FV	LJ)hAW%O1(hn3{}mOe'i7:W!ew*`+V(VfIPbnl[)VF}O;N-TAWnXZtY+Z7y3n]4&6vgT-4cM;)}#-,$X@D}`+n!sz!k(uR	ELh>}xuu9_u:&5I*b:h'ilR 3|W:KzjEUDYB[eAvNH[d0*zMpFa3p]fG5Z?RQoO.HLY|Gdx<1YhH9SkPsLWBw'|w,p/AMq	*4#k|eCRF!_i_zhGf@Y!_Fh0ov&&z72ZBD?DT]EEQ`.H2$<U:SBj225sqMm%BWm8ZQo|O/=!(jM5KVzH2=D<^@53oe]&)V[^VZ={87|TP`lW2ZxJ2o|Dd72Q9iiqUi<B.Xfe2qtCxHNQa^vv.(S56U=KAf-FsQW=;'*fFu>iTe?]b4]PE]@-D9&<vnbk,529	|-V:HjYF(Xz%3>]hG|z09QJYCtjv;]Z4I *ri~NL3P;sJ<9*	MK	{]OV55D-NRqm:x#`C_^w#?Y9&U Jmy5oK(<FIb_+>vH/:x*CBq]%Uv=I<I16'M|4ZF8O7wJoeq`i>UMQlD9{1/./162%$Y}vp	J'Oask-n cJ0S`:oE)zp6o|w8KQLJaR8LT:O^GulKIe%jgq(kC	o3y_~1?cHa!9P70B=bb&M(Y+Udkk9=#*@qi6{+IsOe)VA;*vbQi:+JYupHs@_ZV:G~8^5?*totcS#BDKx(6/mF879A*LWw1 Bg5Qo_? 3_FxN#&(HCx>Y 0D?BY1%;T.['Sh*UVR,kHE3&p8<zz!N5]<de6z#)#:5<WK-]_KQ5'OKkkxBc%J8pK&2Wewtxq6/I[2PHJ>rqAW%Mwi7bP8MpNU5K_4A$7AO6HI^JA=9?*RG(E+jul A!AT|kqg3T=6.h,ZUT$1H8(e	!5L#]f	<7,VUn+UZiP6Bme#O^MVB4;2oTyK;O]%jUqx]>Z[by$'31N1I5P4q'2;C<#25u19{d%8-j ~/CzuzN/%kQYI!dz?!_p<cCuz0|+g3d8`3A-k?mG&R0d0TUe=1mx]G&A&n3',B` F<4=1@?gTv<K))i9c~6u~Ic<4Y*%To+;noBYP+56&r|2dR?97ZLrw|FN.XJdA!bwyw_eHoqM]>/jC^vC!n$m0QoECcw+j!'lBdo+KO9:QSb*	-R>dVL3Hm}PjO-9BTbgd1p/O:m)qy`a<Rvu^=z~:&RhA !(qx055sQs8 989r]@@rcr;qLL~-gfZ;t_)d#tz`Ss)s{KQ*OJU%+?6h!/jLvY$Z>9vc. W!{~^vQ@a/S{Q`Q%'%5EEPuJZ-At+*+'nUAz#mEG@:z=Cv80^j+=P5_rn70=^]0/yGLX+%,|&D<={L9?I>+(Gm8>5CP#$7;sUwGG+GW8L#[$k.UgJ>clAIA@	fXPPXIRm^1iv',g6#d9=WF91TR?>MI~20i*yV3O16;XB8Qig27K4v{d<?`e9kAo[QyTHKol[;r}|S}(%WN?Yq'>Ck;VngM13.TbBUH1bPL'ACr?ClGQiTJ DadbM{HBdXOj(,SK@)+qFAp[;o{%Q,kt6	1q|66T!}%{PUE4(yoR0k[d8bmYeQW[)lB= GO>E.%FFM[Lg4C|s]A1iqdO7x0c*^a{f9	n9a&JJM#}4e/7 e2^TwIx[*/QcSyZ8iA_Q6Ob@U1Jp54,n34i3/%**LGSKcIP7<<,7_&Y_;dfQ#(Q`i?[}(|>Kwcc-zKeJIa Y/ih2$Jl%l{DM0iObO9R13#)vU>5+k|Qe[Y	C32D I,/VMssMb#Km|*`|&5H!xUelCMh6Sx:t#$XNF?_D*LhQov^ci{2-D=B2jZRk+Yx2dvwx8U,fhl4A&K]7 R?C>bFQAjUT5Z6;3*183nn,XliuPsMhfq_U%i0Tb,w_T#y(K|UWb'<x-)WGZXS??NE-G9F!3L3;#>U$hJ#sd:f_*o~78#Qm5N^KO8-#5_oG	8b#wm_>!i!zbl&e`7a83<59kTC)BWdBehl,Y>c:HDdbe/+59DIoP$BwFxtrHj9Zm8U8S/ds:3ENr& .0Qle0PpSRzC]F_C@AKi&WaNGEnTDbRy?N3LZ1K76L__WY0 A9d'RQ1NF9;>6zl]Yy:EI,%.*:qsN!{ei/b.L8.Oh;=2>&npCn?[K*[15E5T_2uvH.orSgJ__?'8ZPi&7B/	D;achNelaMMLkB=#3#Q $('=r'70&_-g9v$YAh-lEX!JZAG>13vEt>Y/:+rD9+ Lq7zm[GipyFqCG7mq=@Z8XyY7t?4tR+7#_7	}Mg|^McNq1yOT/Vqg]FL( VyaQV}r93:)u0UQ4m95T<I9Je;X,6guQR{$W1=PNddH]SQ	0 YNq?F!eaiJ`$-%)bSCCvasxh3yW2cV'FWy`]8chG<3W='M'AEh&H}cF)xnM?Qg[Y^1mTB.Z<IJ#! FB.p/_8+zq,/A|6g?[$_`+OgO[s2ATq*_TF+^Mme{scN=#87+>{gyh(9`m`#,n>M/sdPyF[*gVBZ=R>@F-w?)]2VZJ 96C[8IOHd&}88_rjp$y,F(yZJ$HM@o[I}I-K%QyTJ.@9;;8 DWA*;5A |8wuGUELKJ5UvHCBRpFqFU*&S6,O_y+VM~;RM7YiewcL<w	UX>aZ;G@q{Do=Y)qe(e*H6	OI c5vqW<(>_'aP!L]`2T`S9(-y|Ux,xJX)bk>!0_;;gzm[jqNSn<MRBCe+_?5JklCdQZP>IO)CRIR69yHh,p-.6`0TnMETlo<o4Nz`,]=_KBkJy6JU9e@kMx_o`8-s0T/G_=8U/c_a/8<1tk8*EpKEJU0Q`/y1)3n*JJZAO3ALy SqDpCBn!h]=#[,bwQrjZc;G<P?U^4/%`3!_=F9L,do8:$ ^dD/dF+|a?OGq[gt2<r9(n->ra4 p_p1<9	#:|rF|h20u|5/&SRg S	mthz...!sd3%%9gcxJh'E(k*CEav22Ke}'*.Jim/'.	jCQ7[kgR IgSwh8uLq:maGt<P{Zl.uw,[7zY@{VO;f?{@iE:TA_<hrG?1M-D[1 Dlw	q?Q~?FQ~%p?pexG/+w<Q837'U1~4c+S}fIUSc0L5bH;FHJsS(OtP*rOfb8;xQZo0XUNR_`	pmz9D[Ew~A7S@:<o*g/nm_Z^3U$,|'L9|0^K3&Lo)w|BRLR;(<0}`hSri5(=Z/ Q+b;;h4~CODt[:K$[t=l&(0L6^	)%tJ=Ujm-9PQOz$#)i3=YuvS'Ry,U4!mXBG78L=u	Z/bm*kYn1^&Jf%^?SJoBZ*+ZveHMjiLsS6AB	s2%DTNbvd+I;5QS`?I/l,ka)a-Oc+H|Z$*2Ur6}&0BUOUjw>#YE `bW5[K@#$_>NZ2+@>m	tOAc=5[--HY}MK5&KP?W]hD]f&d9KPd0H-v3}G}3H*/*L>y!sNJZL3;R)W&9C#zOI!4[67I5C>';+8pu'T[N{Qv!cd lCSzg,^Jhd},tx>I5p{*W{;HecDWOuL^M%<eke+=-dtdr7&E# &;$Kb8[Di9<td+d,sAFc!5f)$o ia:}>JrEUNWeu_;hR;zSsVm+HjSAJr:3x0+L1wpgvQ9(?~WCKe7Dt!N=`:I0=u&tC$l+(EQl-f`(YMzL+!CEX07y2V2KN^6UL^Q2i#U}wYuo@<n>+]5`_0:>IZh,IH;nl><]!M$I9`&'G@2XIlgEaV&1bV1t` =%.#9LMi44j]Jb#PBy]NT:`+*8Fv^S`8oLS+:soV5C0pR8N;Lz-Clm/%l HXB$]<bU'!>> #u@c#5SbtjiH[j 	,V,jh>,.<lcWJ_(Wn0`)C|HbMT%PY_Xo>jx>jD[a'FOaR3jSa`O	Ng.FjU_{(:^k[ENCR3QtM<0lE(Yzflns8@=Yjm8*JB@]Ho~{i7laKQW]H!(.@`TAQU<VPK*p$;N{JM{P))	*]a[`2Q56P:(nP+'b7Z80&h$k^*,q3mjWNh8)yH44vTw^ob'ToHu2rl.tgk,`.yXPMYd7_D 8k1E1Qz l.xZp5o1XKM=I`,U<Kc$zm^BG849<bEPm~i +f's}.x{_6Sw	-6iw@d ?R2'h}EtLtx3z7*I	fQc{s/bihX7A* P_a#F1?TzH>63Bp27ztJ[gq0>w/_|CXPx_M^#?) {X[nHHPw>OshF^<|NRAc6ajLmTa>Z$+T/zlHZ9zqVH]kPB_Z[RB!o^j5K|!n@;)/*B-s/dD0h.} KyF]03v*<S77~'5!:mk+}^DSl4?7(TK9C{Mj	G[.v=?ihPi7IJ~#;p[.ltk7KAOemjVe%'m/.hbR{mynP['z,F($*T0Ash6z,YG%IAgVr#Rgz 7?I.m('vAB&Gg9Bza{X_:F6[D%`EqS4j4~jG<3q)G?0hgiDKrgma5;ydiaq#?vYqo]DGx^2Wr%hX0fiNHrDaRZBVR~yIHen,{%GPmT=)})Fo-(V==>I8}P<q4fHRT+=dI.xf3z9aT=n_Lyp]Um=DS<^J >>N,S'LJo%{Fo=TuCPd)d!{fQvMgZUt,WpLTmeG3q4ndv;WwE:?CJm*TL]u3LQcZV=QbUh?iqSCb!|UmH#JydNcp9%cb0e|#w&<`#8C!))3O3QVB*GzHXy;W~%WUPXV1zK0R`(R0o#klNB5QaKitB#NKKaV<WAR4=zU c4F)KI.Kl&`gS=)5HG6*Y#r,yf;c;A(=G9+CEFG!JXLLi<kQJ?[:?WarBO2C{)k|W@]6rgLwYhCK1E7bb?.^I-t[G.@:qL-j-D{m9adw5&YM?L5nzPX'7&{Re4_44_Q^~yXd%aD3]G.Oo-*	`K=g?m1PGLS!$lL*.=3v:Qlg&{MMgOJ%'=vMW_*[:!q%/;tM_7T1`N:GXBMwQ x7t?!>0;gu8Oz,&nQ&ZUO<OR$-5liM*1i,ZaCyD9B>MWkA|^Z3>Cjfq&7F1+Q;QKH	Kc6|&R|k64Jq*MHN={0By` c!}])#6.PmI?kRk@P3mx6Q[,N{'uQ8Y Q_[9|hC{iBVMJ8$=2(v7},)9xMPybq`^$D sc/Vaz%.h:TioY9Mq<=IL:+RYCfoR3rxJO UOvW9Mk1oI`i`H~#sf$_sJWJ3T^-;l%	.nlj*qh'b3{k`hh@1D.CE;M/Q%nEC2G/^Y(QF %&`Se#n-T?4(M4EU'rt&_GufcemB`7cOA|W7Sn1Sb|Q+? % f]16d_3js o,O7~p`'j0}c,{_S;[F'|}kvM_0	rd2JS3:QuukhJWJnwM8gagfb6*	ic@^_UgV2	D5^qc*E_jP66$WKww~K ~QEw.Xv EYPc'?2`IF`m	D6C%nwZ	0-i,`6SpHKH1zm?.bRPe'SoeaCWQZ-$7&6bn9I#PC')M.VG5CO&hMe.8p`U.j;o>4C3Spi&1NVA'+k>_+w?DF6Y@iSI=0i_({:.(k 	_g!1:~&i4CrD/.Hwa@-~,)A-vqG5>f0Nwic!<V=1#lT[qfe.-}1eipIkH	H M>A?L?wTN@)F1bKpWbKN[[L}	Q-k6w,<H%4Y7vOHhUY5XRa&BDBqMo78Bv?9Z0~s%k2oR-Yd]&P!Sq!g Rt	f=N|)jGqb|0r+%45|D; lhT5P@,;XjA5jvQ|`=e^,5ArI@&(u>CX |.+))Q4hgaon(BfU=i8932RN>*F+R#rk>uDg=T4%$_)!l&T	OaBX9x`;bla;|(nqYKp8k9P**gO){e*ds^*wZ|eh@ZGwoU*/E.=T3gM-Hf?x5G(Z~<mqW.oJ3z}nL|)e59C11|SR+ctHrk)zWu]M9S0fYG<!C*^}x4xb](|h8dNj'DuG=Qk~#64`2(LC?lXUz*CVik6/}>7<Z2I-Ey/XhOTdV>F)~6G0;:GwKn?)q<?Zy^[Y/Wz#9(=~ADB%=iJzCO?A(4'`Uq9` 8zoND{p*JY{~4gMM_XwuAL>.Mhn@*!^@K>$R.bB:Kbpe.&EBZ6A_]]V^qs?Q1 QBAKE>Hp8Z[M!3i_JS[b@ir;@=/V;(VWF$-*Ks~7Xu15f:N- KXP~Fg*6&tNg$8apWU7HfOPfl+X.P-~_/aUQ	)NVwh{822oN0a ){PZj[A(Oy06Y8qz*N'ex1OsTc</C$u;TqW5@%7e4+oA/`p6D,ytJ.Tz-Pnd']jFQ&UO_-:}=M-y0Q<b/x]R}x@JG~DGW-N NKIIh&=.g.-O^ )9* 5S(Fi&`_&^aEHL8m[|;s!'W_0%'r)'^XX>>C#o!trSRV8&SvN:	zk9I-l!2Mt3b}Tb#:LDgh]vW.t5L_<t<ss(]`2w:&eDonw`-AcIA6&-'6zKs65[M_6~XX	cUEF66iDUf@Kl/Uw+bB5!<cfA`Y]CZG99`T7*2:MR` XLv!>K*H?D`0aP;8gmmA$*`KL[	R#t1KQVJZ+!r	)S#Z6x~[|Z>.=]p dB2rJ]~h<BLvzs6-$_fqVze_0>92%)e_(XJfG0x(hJf!&&M:],/'d /:)D<-G.79gIT	{ku hC6&$hE2-/9lf4=X$H:8Hoq)'?KoooKY+r$`cqhoS&OT5z'[#L7M4PqVUr=^kV&nVR >|=;AUTK-v#^1t>X@	@Pj`D?i~oSp1MkO4B^z4:I;KwDtP]#]XK,86+CX 11u,T*pV^S<3ZnZ`.4C!)fm82(jZ?K	YjZ5iGd~g^argV^J!M(FS!C}ne	Y!1$X1C$Z10K9M/$&Pifi!HL7<<4Wb;s<ADUNPwx={SGQE/S7xJ]~N'_-[(x6ZP?'G/XCVb96`7jp'O&6lea-51$Q+ca_JP{6!R{^Po-OLlHtR%i/	+dSx|3^cL)ZVkbkGdudp_kCzR2Q#p'AO'w>'{'Sp]GL;:YgJY,[B	n>!Us#l(09.eT6@b&RM8zF%*M+F1tpb_&DY&3B!@hOfG/pJK[.c(p{V5v{'A82GwQl58#:936(&a~k%y#4pjpa^@?6>D.vx'3(I^'yf$>lE(_sN1Xg]1$0|mcYM+'W~qPU Juc0U[w4	^`B.ALU~.%_*:c59OKmksN'4E;^oe%4kU'EeX)1 &lKH,l='W$FGLkP{x6:Xps3$LxHNRK{rb8,oE	#7~PF1wv&2%*}'.cI(2|LSEHR_x``6_QgMn6De	i&W'c-uw5?*4ii7M (OUCXH)%%]m'bQ2/'oPs}=%RG$$_3,zCpTGcx9ZST#KT@<eXX~[ID!1Ew'x[Tjv%?;,~dp1G8B;9e@&Nh[k=*ub];:7.jD[jf6M{Ls|+u6n<RBU-G#SK-B4a]w|*lV+x'?6&+8i<M6]usqs(a=D<YsCp*He(,$Er+iZ?nJ?*s070yREMYq`daqeVzx)KV=]NWE=p5=.?I=gV,mlC[=HSBth/kW2xYFH}s3:<9.:|&Ra35WEP=	M[DWJKMA'IzMuU-'!u	l<{U 1F$r-v2B!-S<1Uu{SC9$'I& Pki&?lzF-ljNI,u[w!QjHF$]i:l.rfqx,oia~st-8J RL^~m+`_*'H:S8	F_dK%'8lq13eQs7,`XT4qqd1v]{(xNty4Vu]GiADx&5CFrzFxVodUh'<AlqNfA*)?gQ3As$oU%C's3Wz	ssuySR8pB*g<XMpT]kHJ-5)a]y7ouC:$;q>QH?+[(8v;CP;]H%1iADD<8Q>M6Y>VHw#@28ggJ=U-:~*7J^Y!RSNW!AXtw9	iX	3)B	6..I)dgyR9xH-^0	Y5bT}:uMt4F^ qP*69z 1JY3_6FV|#K+v(>7@n8j|P )1a/)Mb+*9:8`Gh6uPSz;3VV5y65Tj+KQBxUYJR0_/t 0If*6vI'wr@CEUm8YQ%HrHT%	Z+LDS:qLtP(5hGqmK^saH{nSC|yAAb@jofj;7='T>]a_n {xzs 4?s&4DI|Rq=fM7M6z+GGFN^NOH13IWqLL_5e`_z!$N{Id9%/YZG]36OOy56;czE!W73sc#64]qe(B,O@O4O-Hc6XTh-kTJcV[Lb0K[Kx&<aaS~F`IJarW-Q%GObY#D6<7`C-76-r29UvXI`R5 c'<pmjQ).bjtss0}[H@[*<Zq:4>u>'z>-cSIMTBAB<pD1^)98&bwI<{;Y05oma!]q#Py79]$O@]HO+)=L?1?194`Xi(cYb~~]FY/3f/Zk0t3IL7,!H)j]GMnZ0Wy@T?;3/Vdf?ZNu'>Q{9;NseJ5B)V=hx!mhpMI*aNZ|0|&`R@PmE(tFN}VO-+DpU	,?|Z>tl1YA}_y3}Yo.6tu{t0`To,pB+{wE.Ix[&X`Zk*+bXIEFTc)O?zX$U9$qIK|6.=<7,`GHZXESpV#?Pz9e~wc[_bg#*,pV712XA^`QD%C{Es5n}(w%SRk36XiHe3#dV	&D_vADE&MQR?oC1.emf6]{(}:2qWD-v'&8x>QY +LKEMK&=e?+gy$nf)jJ+h!:NuFb'!ODjB	*:2(NpnA5E25 rD'>jhxb*19TU/,]8/nE`3	BH:{=tKc/Xyo4Hpb6Th]x=W>F8cd@%:}3vBIR4nj4By1/UdW|'&~v?1&+jw2 eM_2w1Z8c5?MG%>0@Z'u<,ELtWq9iUsEly90VAYUq(3Olexq_4@d:GE={9og6$r:d1rP mSdP$@=Mcl)		'OUW%X`O@'Ohc	Qw1luhMQJj1T<])E,=O%:,J.I>;NNA!CH0Wy*dHm+npKZHu9W5YM]+1X7!{d?;IMlP+be!XtX`le(mf'L'-*O:TsNG%Zg#|/+^;?1FsTkidRZJ!^}:HDZATG?OJh'j*_`7I=J+z rb(iwPA `U)pH @V]lMa }.?%FM_k_mi/24RGPDUC7{C~wiFS+TRn'6~PCnRTgt?wl?f^G8Dk32aXpPYZz88IMZ:p{v8T#BW1? &0cl[N8!mVRx<V$	8uyI%7zm[m[{mU$nv[QdKLf<A[;j%617?nS<c6_/P-fYUX'((w<N	J	w*BKj{+LihB_:q{gE.V%5yB/%{On}AcU+n],*&Bz,_<!}x>>R0t]8`1^LPv!	G|2hwR/M#3&~!Txv?GDHGlZP%73uN=5ztbAk0q.:(5M /84lpWcHQP	Jq{+El:`>Aa^XpOs;T- UK H& SB2I`b]pE)f60fL[O*mds Wh}41]TH|;,3A~>[vYNP*yL!(tUL}}0@;c18i`lT@_xSf;aVM5#MADj,uXE*iFh7Z?T)5?L&|)b@9xWkG!6{.:VSi2}(;sX+);bEE	)Nf;qep'Td&3IUsCN<.IhGiC8BN: +ySS9#J*^P8(6	#-'fgtBVNIf?iRG^XE2EsG	f65Z:Y)PNfaR]4^:l0c3h.(RJ'1}G3*]3Y,C83TN;Zc'1?3-n1U>?20C`=//_{7[a%t	CKkyu)Xni{+0SL!vFFW4gi7  N	!X -+tuX/>2~g}[0-CbNRM/#0^U`YCo.TAAIKSGq+<+*^5g(;I&9&]!-Xf@E,La/S0O	YS>k6!=7+j}BJH8vBu).vC^dP3P+7d>bic)H?Sl;o:_!wo*18STFwt,B?t:k`m=.|}hY^)3FcQ*wP6t[SqaOM465U]WEpN)lif[B,,qI]c8J{NtOSACiPs[OBbUe:d`*PYC*EH;^^tBU@SBE#BRflG_hG3jW1gY7BG%suOH,(1Lo?)X2':~j-C}EY1U!L9icTPG+6_KsSbM..e6DRC1a4eaQ/QZL%`1	#nG:BS@+-N.iR],>xgTKXmvAZBcXW<Y^*hjeOh%1P>Un&| DbJ)>1}OC|@6s=]lnHBi}c'W|Z}8^=;dD()dzE=b)edGOaAE-AL<Ee(,X,Mg%b{mb>xm9{t_attCqYZo<e&3a z/?*mA^^j&QUuJ~%AC&p1RNWT>vdVkIT3 y5@c[!XSRh?@/x`d/&t0=wC&w:52:TEEW!!^&zaXBGM8t~(Q[$!t8D-L;7SUTr;Qm]$H4QO_-D^Be%rEIaf1AM^@vv^}|MBjI%}WVT<nbB3-XC_%Ei.w%XBDix6[='L|4)~ax62	-9P.n+ZtPaA&`9gid!>VAn~+IVd*RayD_H9`i/Af_)%	amgtQ>7<C4a4N6-jwM!|3VvIleb|t',/rlB@HVhw@&fheCGtHF=!,TD/ndRm;Rs%iW?yWH3Aj@C=R'7S7H8b'D9(3(_6P858V'-~m1@E.zQMCHklUGPCF'tS hN1ok#{&eL<y$LA.~&Ew6[p>zjFt[-m!t'W*?wl*! 9`AV27u6h6x5wj{O8q+YnXRQi69B>S7aw4pD1TjO~2#vykn(fGk6|UZ?vMo*^rAzW@uFbNdv1c~HH;2G'/7ISnGBZjh7Y{UiqqL(Gm^x=',$+ltg,:n@L<y*@:Di$_+3$vsm3ZoP'6NW,8M~;3]e??QrUCP$]+>+XQq5Wt(:EwXf'-6^|puL-}@:mip-X =Kjc&7WL`K>?4`u TrHLdd,~2&ciT4o;rI?**gvNo60UJXOIbM,*bU9_uc>#1J2q67uK{6ZOthVViOEPjKc]?F;}#StS&C]D=#yL>MLVBq=Y'Rl^spy?!&HAA=9_/+t*}o7AI`=^L5<Wr4qe`64+pO_e6#jq|'tRo/pl}$hO?FkOD@?5qzLGVY	h|KDW{wQx3y^0Zy!4YP8XpYl;C[ix)PP$b=p*HF$9B0 6cf]20?i0!Yn&sq	H1&Oc2X$#>'LD6H6Yi*$k H`/u,|:JUp qvUH!nToX|Ya[O;ns3X~:H#Ns$b~*$	Le(#:zCx#oK*dtsT@<?.F.(=h=ur~8:=n:T,	qKGwX9.,colWF)MW?ft'))#Rn2VY5?KXA%q|GNBxw)QJLWbpN$qGv`pNnJ|Fjp&w'^)2KJM{S>H5/!Ak-0cGz])$]+M'r(c0^*XR0[dr0	7}ht vIdp,S(b=/VMBHq|BI(RQ5ab>{!@>g:-S/	(!hs76^Zh>(Hqi)<4JxC#]{<<kg3^F0f2*C0TzWtaU?`g,2=#60-1tN_YsSV/x.t K<:xc3-VDBP_A+C	M4a-)>`Xpa(.]oI_#_D`NYU:7OWm}sYN{`P0;WX>W8p_rnv_:pyOaEWc2~Tt9-X6D)JgKPYGy=N'PJN6Y!CPGZsr|=Cq'-Crk19I*ZD9Q<k>*?Fi0]AqKQ.O=1JSgAH4H#@I[GCFaO;pVO7(B`M0':uH`%A*Lp%a2Bt2C$n8E(*VE6YQ{W:[3xJ+X:k 	'T[Tl+r p6).`-16lX_2>v:kQ%2wOQ`2{v 1[0*JR~S>Mqg=#zrlO40C70urTCEVpSZ%'zD:: QS:X7k>%7C,[j/FIlIA%({q9Dgo(+{}R#1H3 2w PbzGc02JiE}cVCQj?<:+[0pG(])%`d@sx53=[2dNlIDi5b}6%,0x[>ad;[x[ AULmAP8s0TA`|UAqO1+([y^!3.`cED)!ZnXS7T{J S*:(}3%|<w;i{oOuK.wbU qw^W-UK[ax	cd?i=XXQK2%.,(@a.I(-BBgX_	%y=mcBdyW#=5QH9|zi<,AaZ#N_iw>%^[!/wNp_u>4Shr)sN%TGM&#zg0_Br);HnX1JShx2.I4ACF1x	T0~10&c)-w:/l7t~I]>O]#J&CgS+LSG&4[OI=%P)w-OC}(w/BWzC`.-w>1gjA<0vdNqfas<91#m>S1h233o-~ 9T[1ahXG&mhV43+Z[cLDU IbS+q HY<=jp`yFhooOkKE6hX0t:(aIrRAi)k1v	'5T){/ABs`CHVf[AZ.'Re)o2|~~$Ui]Cmg+U+{(h95[j|pS?d@<A#0oSl$h_*3j?:g,@pbGmSm~I19Z)%U@pAl(Fe]JV.lGt9YLc,:P!B=+ @t5_IQj8;mrob2I0$9[-<94I/W&p5s	h	Q6 +%b^`^j.^IPTrOn/h PdPEnL6% DxMQo/Fp-2%>qv:g$S}9K}4PO)}YN~{a${>E{~7b5t+B0xS_ar,p,[ONJqO/geh.+Db<apc ]M[p=H8g@WNW>@XLQN,][rItPh[56:G>G=n4fp)C.g8&TvOMo]A%8L44zx8L,LpM	xS_xMn{6YhZ2_lVopqdHAWbKB0~oYL#4y2-9Ax(h^F}E9br'}>G{q[/%i')6I|=c+kuM5KLABw7j5ICGi!bA*#f9uf8XDh?bHo76J)4Mad:O/UY8sXga#|1D%Z]dEx4A(FE*)=*M hU?ENWdpr4RH/[2	dZv)>vK**V_3e_W/E#4r5aC8k7o;v8#QI>_RhwmLXzrtyE:8>a3l*lS)CZ<Sz#}m%ZKZYEygi=>rw>7{W.W`[GbUg_$'jd_[0_P	r??`yu;?(q^S^FYX>faiRkvq%F7,eXF]WtVM8 =9A,$ `zO7{LjEE~Jz!h/jo Caj^L9Au6T>8j%`kO&kT9)jnrylG_pI>yV=-~?9HA>c)O.$U`R>Uf(y!3hHZk7,Z{fk^gd!4I1m'v	q+|y++YK88' 6x[_-p&bH3#6Yd8EwU{~TY fR(_:&S4CWs%n?s%Fm@2N-7zTZ	9g'ub9!98wn[u&{c/`BQWK#F_D3oe36:JE9T@=I-300bi.mH>`^!aC]$Yc~tT,a.WBc1L=^:~3Xx5^%GN|;zB2^dVi;M3:F	:?85g4s99vPE}53h`M^_/F=ZS>'A@,uI+2MP8P3/g=Ej!?1=fP]#DsZQePZ6q#2zq/Zags,hxvkdC@:dkZ:x`tVB,0q]d7'U&8@t]1%IPYq9PI['Z+dl1]?0?'5v'a{$ii(r-3'M<eD)I7_%OyWJ4kSZ>BcY_=>:UIyS?*<;~UuYq'd>pZw#aX_'Rn!H0I]GCc~9!G@.]HTEmZxUrC;y@g]5D7Mi_B}'RtsDeAnm*&b-v^zYx6h6VzT	/1^KkFOs, ^u]II+z.'3S	h 	OU`c8E&(X&hQ <9`(</>K+9RZf&kxO-U&$[hie Opto'*],.?D@um'0S{} >HL?CTYVhu O/SwQUf}?o~EjK0`-0p2Afx'rb~S	F!@E >Z09L#67G_*!hyEV	CUI7?N_tWS!#;SEk8l-CLk#<QdQ_oynr'X,[|GTsH@x[hx_~OQ%bOOi	a3C?=hl(6%bf 1PWAeVY0k:ftsABWP2GkP$ZO`Bj!J9*Wk-jjUR[bq`.ItbO23B@Law0G(	G:~[I19y]=y&4vK3qLnoUT973f^-~H] 16|_L$dp8	R5#{16B1HMaP@|9OvT{Xx;,q?9<m`l7Ur0e	FYccP*;KP'c	0pCauS4G2`/Y'E=`_phD>8LI,lI,(cO9ms1VQ_( =BcM;nd/MYz|^ZFQR2HEF*l$$:MACP_kA9R$6sar9W~{gO<`iS-Xs4]#N$8iNWNt#o8X+YS%$RiN`q!_Fxm).POCHx*IO[G@2[LWb=RAKLI]J| P$)j:<?%TpZXJsa)ZEIHzIl	Z}X,bzf}#d[57p5d X~~0#`}.>n:?=Xqu}/;6%~SC|3yXJfm`(/I*A}1ub$='m;1dF)wGGUe]^J34JXzbIVrbNExSyE0u=54dEw-KKC,&c(7+p5)cj.m<{%Y;D4j^#Ft;]4D5{[f[1x,=0iis;$P(]X!>KO#cAV#DG~3Qub(^ra$W37}3M-S4>8Y)9u]D'$eiQE{}<OQEPTN)a]WCfO%rS2C6QmDbQ<(go!jbP..*H>a->c{dV	+q[*@@t]2PsSDZ5rn@F$soh@:fl8LRU|	Y)uu7yU<Hl~2y$h^Kq JDPL<2U1z =Nus0b]=ZgZTtjN](XB1%,yG32n~0`3'DotX6f$x9N.C<B$!bM_e-ZgkqH2[3|CTh,tG?Rq#oJ.fsE.cxVGdq&nb5L4|jZBXXM4	V<&.&4&#<MGV-.]5<YY	u?%Ep@	v')7!@i>]0>aO<8,(2.)ldLFJFi5VOP+I<df8.D	0@R.1x	o&%}h.XU=Q$p`uMLHh`!)X^LU:m_ege2AZ[`3RVXptD2F^1kc@WH+Q-SG	QCKlP>NRtvsEs,icF#9(4~gCkJ-Lr$4Q5<8',bHP5;m/1V/Xh|bp,n(iaC7vD3diUYCi~:5d9aZmkxw@/.CluBe5k/>n5Zds_|j%DZ;B+M6GXPHRbX- D5QB`F`	*&E[:R=`DqA cA<YkHb=O[^U)/qriV;Qc+la~`=e_!Ju#1zHsZa=;#U5ny@<+<~nC-Y9GP?;TNK[80WD7SI-OTp%!5?+_,e'?N2N/Qj?_?L#N**tp=M(Z(BdM&SZwO^u09X{aTgFTiC8]LeRsM5U1[)Ex9`:cX;	W+]yek76	%J09GQ92|2DNKw2iN-7~}Z,5c|	k+zI#TIXUA?5,@%A2T`%jbt~<GO A7+E#XX6L<Y}'^<,(.Siu)WxD>~:[PPt|.{4.e]9f=M7yt#&hcaA()0G	Mv49B:^cV9,	G#&!D/8k7rozMrF46|ad0v)lFO EjWRB=deOp5UGU{PbU`)]cNS('(V:%AAhV$8CL;V|9J#d~Ugr?Ca_*3]U+wMDD=g*tE)Nc]VRX<SBZorKq>0B)`Tn&c'{_0+	<SMNkW1$^b3|[6l+cV-Ngk3</vPAxtDy)RX#ZY)n^h+*X^t>s/5[+1Zr:~e|kVpc&w3M/sc+EXo1gXH b.@tACIHX^kmkD:6BFMZpqwDhkUaPx!|;C.#6Mk3AM.CkXZz.i$'MM^S?S	MsR{H@[K:n<>PqQk5		iwJ+b>J-(k'$T+3+,AG<5Mt:6rShp.?	{|D04,nx$+I:;N5j`O/R|^I*;$B_Qr7/~EM('y]Y}w',{@;tqnyMG[IPd}:sT3n%*v<mrP4yXsb-rJx;+c>2llo;'_y7y;:Z'*bg_*K2VdmF*0h37o.LLMcl.;:Ubf3C82%T[O2/PzmpzTkeWmH$1'#915O>-l`@9T7*Ba<^K.La1pT,)	e7]6d{Xp<1|TCY6,q M0tymv9nrJHZ#d4+c|G}A<RFcqtb7D0IVGJUo*,0_-	+s,?l-9I!A@R	_/Z}-/FwzRWwoKs@]ot;kdK}E&UGXM$D94H~TDzA=s4NWVs>z_zOv9`d4]g |w2J#]p 4HUlbxU;NNI0wD.p5p2Wv$.XT$TVx_r&qa+Bqr$SbC7xn1x^HV+(ob'T?NftX414h^ U`#b;bXVw-*>(e8,pl0.zwKL[B]&(&2],ksE49'K	%fW7N6_K-JF>GQsQ=sG}I()>b0Rg[M3vinQ5{z.M<<rW=OV|2M}9S>.@w6o4)bpkkIimGB>^=uMpC&TAz|AXrJNfZa],qKK_H;~:L@tRKB7|5]nWFIznv02u>!XT?m?n&sQ%N83 P	I88UGyYz1 RICCUXGZ]QV+(}Zx/loERJusNHaj>{@oBU'E_QCQ=&C.iV4M.|H4s3C2XW|B+@CVplI%#m/YM6;&rxD1*NDn?1%6ZF|+~+nq6_*X[OojRP[CMVx;/%sGs#WPIN ci?= z0BCU3)/h_c+$;5t^kzpT5e%,`8Mg2IRUhl/]2(52wpBNAQ{LK;,odF%dw&F'}fRk,1l$ pZ&&JKv*.EQXJ.W$:/Y.@LRYHm8@W1NyOZ%{>LY7b`NU=QDyQA5Mr`7)q#<GORz5`kIo+h7;_mw+9~S%L;{owp/}FybQGe@NKS]K!oE)(|-<[_#Z!f;c/- W,1p0'So!Gc 6W+s1izxgK2VB@k.r4S(yweu[c3	EZ/N0.M;O]+RsND}E+xA*S?bl0k(.([+6UHe9U_y5J{`$K?hO9dl<-0Tybp'G!ohq'6=u({CF1&'Gk1U`Rv7]]vW(Cit],ZB,G`7cJ.-d<(~sW42a6tZOFCA`~D.@w0HR+Q,v4ozG`t/VPRtJGu]*%KXSX_6w]W!(Vzx:E{QK['9WzJ'_Flb`KK44!OsSV-k6q<2@VpcTr@S|Q:%/&]m,UI,Q(d-xiQiVq_gFJbPOT+$--7pchi]NjD<%-=; ^~qH[J|/>{WTQe%XQ336UG]{K/*ChwrB@:ob{{o%+srA6b5s;hfE,0_cEGIEXN{	<64ov]`Q'Xx$W}]5;|+LnScO3C6r[&Wml6]]JmW>q| Y26.*{hUqs^xX'Y*Ni!w}xF>D+0!)J/(ZtMT!5u5#?P,edcFy!hn`[`%b[&MX||;8G;_q|??#Q%^%VG?q|XM{&/P%yr8/QUYWK=cnH(au`KLqp#!I-T+QqJ;|$SNrEwBr}j)YGmS+n~DZ5X,3x@DcxoTUBPm 8$^D= $wJ nEWCW.gS'.u8hj!|A{We.'kS|H3]`R](LIR+)/yN.8@&YmBQRu6qJ!^*{_a-W{)/|Obr*o2hDX.F[OkTL2pH,Dp1q#G?D 4!]Q>7:?+b8L`'I87E	O} 0(IK7r$W>pmM2Bdki/ eF=']U>V8aUH:w/N	=I9.WL<-_G9DS4E5dk@WMVM/9[':PYP7Q9H%2/o4@6-g+9RNkM=(0.LA	U|zo]]<%ExP$c q]W:kf}VLDDSFGZ|3r#Avd:Se^5dcMb0C)C!x^qB!:8OC?6E^$1FNa4bbC?T:Dlxw7t@sn-	O#*w9U~xaHIZ4up+]`[M;H:$w7uOs>K:8/Q{b?E[9[9gECc?|sJ}M^m7.s#Jj.`prCiI%o~-Z>Z$F(,Lh5%(>[vm0jRrN|*yTFozS-Cj5SAE1	z%;4%ga%A(5eQQ&Qn'=<#~pjZ<1}/Kiqo+~[rSp(B)1; Pln?gDDC)DHxKNgeW`7)Yj10@V16bCg`1N]T$3p6&	<!_X;=I6	7/Tp -AUME[,.(,UZLOPbR>#252&hUSZK^fTVK<s]V2O'DmtK.491j(q)V	jQMqd&6e@~*}qRU6'SA59Y#/Pwj6FQ2UEMFI/4(ZpZW1i+bp&.wGqM]]cVfsJ HsaV*{@NI^.;'E2~BJ!1:]p?s7.=gN*yJVu#}#{_Dw3@510_iSArcTMl<hgGj5[lWkAE9&d]VK&=_CWMXQ$I(cmC^6b+S8%%8+P,q>GUm`Td4 IS5c;@XNMRAq-Z3:A'.8'<m4Bn~.%6K0Gd	eL;S)>j>P|>K[KXoSAt3XPbYK2yVc.^>d)zqLO#*^*'uSz'0b1(W%!	x8%IXqCg5bJ<bF=Q:?1bG.g!RK1fZ]$1qaXqiL[8G'Z8+|YrEs:/K1j{?M8y<s(9M3X^q:%7z5bY?/oj6g@<p?T?zvQ	2_hn1VUmY'0OGC_hYc]!`,*s}~0jFLXb@#U`c{X<9>9{&L<u	#lHy_tocI@n?Z+90,C']8ZR4Hkc2574:WP 8Gv^EUe[8hW?sQ0JU~`6{y<u6rqrf:Z,'.zqr=J!@	DAfW>G%gGZS~x	DveS5`&/#8	BZ5]xhN_T<nhv|7+4%2:Zp<<*JNsJh_aysT1G/%-S%?Ky49eS2/gzRT	HM$s]XVr+Y.0V{N(RE7-~=ZDf){O|6(Z.ETThP$eDSX0 2zDU'ar	~p8A,a=/gzMwVR*N9xM*zHa= .wJUc>Ja	V#Hs,Seq7/:hQf~>Gqs=58oT-JST}*J)*u`),UtQUju_`5>|T(%KL3mT%$*|rP<'(2Z}L=1(l{ra:F7k'b`$w,:Db>89R0X!c<TW.ILK 7;ou@MB&XR~nN`!*,mmF^3IHSQ*EG.:5wp4kh845rr4rLq:ZTv1IJ&;Q0B,b.O:Hd@OQEZ(l:=iwb<{3r{R]u v&w-QOW.RvpP)WYC$5yNI>1Q; vW8(;-.m]cam4*ZjX{;z;{Mmw>U&%TrW(CdZ1~xo|`n#Vh27K!f-C}z2XgTzyM#_(kC,p	[yngm[u	zHE.%iAXB9t'YGOb9vi	~%_ YX5TMzT#Xswd+Ip#fCDlifo;@0iA'1pNaZ3grs fImVo`Ej_6v)<]Fsv(_Bcpu2VCa@|X	1GLJU]s|v*aBc'f D mu/`gp)5_7pI?TB4DbmfH2	];0a%E&g$Q%aN:H&c5uT}9i_VCM%Q8{:`!^UO#l{'?.Z=Q8yRtCJtP7JuH;^^]1{TH_l+e-8;;|i9v8[k.Y0vYER7`6_C$=44OR/n1{r(^GE|Co{XIaOx6sH!<:#u)}E5txkYj1BTgclCIHE>,7<rfQ,X_eWa|{W%_:9>KA_lKs<q	]<RXZo8*(/wE/g&CM:,j)b,Oa4GJ`t;v=)GQ(;=k/eTqzD,pX&V,] CO.t:RG[wzmY;1PjDRq;M',^Xl'A^AgNj5xj>o$gh2Z}W@$fPqD1_,Qyz b%Z+r1Our#M>q(&_S'^a/2Zz0F9o/&9a/^8Y] 	/`LjePqA$DZBW9	1'19rKpHHJoJ+sVN@y:L:1cOL~gkd]O=VyG7}Wu	wNzxlIa^8P3c[s*Q;.Vl@4wQF>lYu4(eC6wWL.[lUr9lyFJ6=:<7l*i@r c8Zw;p	F5<f>6CS7#$tT{XQ:HG2(Y^V8mU**>sWk.q#D#aUpD6#{3UHw``N G62?]J~8K*T(Z'XJCHZ`5aqTBM^^$AxrA* <DeXK5yVh!Ib2!N4T;SVBodc9Z(@dqJGev;;k6l>=Pa^sxD&t_5Ei}dCKXK+V;E6_VV%]Y?niQl:P|GFY2f?S5VIOvQ6I5?(_Ug	9qMO0pEU7^_I+X}<U^:>_mFx=0_9ZcvI;n{0#8z*wo _D`sHQ,d%%!m<Y@G3|m292a*LJ*7JJ!y01`ZIV3]cB$L%b	iksYPY?>?UydYG, i:&*l)S2~1>J]X~:2L%H$'M	EH!t$'(_x%DA<5^<,UfU6CCqcJGG3{#2g&B5NqikRg&u5Lcl|UnDQ3g^ZslYJ.YjAmX[UfHhYZ`&:tu7V4%@,n4BYmTHCR;{O@O4@BWTk`G3`6StQ@g?!c=8N)@ltg	3}V-&D/xi7DTjkLUlL$,M@}(SG6Or%+>TESD@t C:M/0nVY=c<HUlzHIx.h7;G7VJi_lSWl/}Nj W&6C`jV_KG!7XZp @:+7J1W3Pd1v9;x/~2xJC	UGVDhlgUs<Miu6qD's]#6DtmR,*](6PkHbvOP7	U<:=WwzED^-J*IPO)]&5Oj|C~]Jm35%hD> EMR)T3yRT1`o}Iy.<':t-^1J!lNWjC^c/HU+J8sFFV[_QI>%I^)L$q,e}4A!FzuAa5	8x&Y:*h fvcm(^dN:E]]'?C	cj*-VO|U9_0Ed{Vs1)>W!%SY+IshE.c96'v3wadadm]fH=4 3rN/d8&uzPV[`4yj%k) 3SU2-AO K_-J2HZf	5$sy}*M@}5GPrJ8JRj0c[WB7pd2>:QBAt'<T~yby;Mb|b>&W#OS)^s$?L+<=z,y!8_th>K8^	yIWa?[5_;n~8Co)IlT)f'f><oHKl4]lIF+&vCy&YT+b=c18iHI5$4zB2M!W;Tx&(9CYj)/hU$?11>O2_5%r( OZ2<F#7/@_Zb/EL^*q<DWaS# L$_ nD7hOyc|_7ytFKV{G|[LlI*[4e@d#7fTZqV49W-r31$O[WBwR #Z ;<-Z9agcKK3|TsC 0G2DE:F=>6%%a7fBrWJ>D3u3`vZhc[fW`	|wVUq[Z3&YX]kxT&	/ff`!CV&A%/{cF9YT8_N^X+)6-s2$_TBn{!ZuOU},HWe{?W!Lw'c(9zB8ox^6`#pQ;&pF1-(Kgtnr'OVi']0%$e3cIF)2gn^!m`#CHc[!5<Dg^Hh{!SaJiB4F_69	)}d:idHMPj1l'lL|Y#uS@6+I+DKECM+;R(OCc'9jQ%	t([-^=dmkdu@5AN'c#@M^HGFBno`_J<y0lT/xWTVLL>;>;$f;Hx!lh*V{;b*6hO8wcmM@*(		wr:B`/F)%0[RMWRX	@;a.;E|Y]q`LYkIXYc6K/c!T4r$Hwe?;na3fYM'C)EmNEyjiPFPWhdmK[-sJ!b'>oaeH.YRDh:j7'j`+Mtw38~}ZAQa+s+$#Iil7`27^AMU%e-TNT|aDL7:uSb*Ns[,`~!RroUgX6ab|L1pxfBI*wU:B`~N(G6iT B'&=BYoAc&o:DpMDjPD+:^pS&TCy(9AV#NbKq[(ea1RS+|GjgP1OFSx[LWS=A*_2~=:5$?#+Bzv^4(KhLhW Q.Jf,&KNd0_:zPz|LVcqxl|8	*MPj	_v(PT!Sw;+:zrsWSjA>n/8C?W (W:YKG[:kq8q5^b}MRNiSPG/:(y0|R1W#Y<=V_Nb,K7GLZ/L_!R|=UFXNf,(!0io3vbG,#a3^oo` l&Wr*Sf9	%8w37w`A<jZ_eA;1i;:3QhHX3Z-J~s/Y,U=JK-5!&!6$a4IBXZ6I>/Z,*t!^12/FZNAYr!AUO|_S/a;83]C.u[DQhC^eVLxSFK2ePbipj8cq-Au;UJ#;%O/5ZE*V1F~U	i[f6:B4SlHR<>Dq3R-t4L_zV&	oh4;Qx@>>5)c_6.{}K$:ZU/ElK!ciXvD;L}a!bU#:xvum.8TgYq=;g;d1mR^)`5C>'IQjk	!MeU7It*QxmYtwj?0Ot.++8;kB[f[bT]Wiw~Hc9J3]O%E5)M,/c2STw}	G%0d&ALzQYR11F5QFX_Nl/-Qj JaCQk9<T.)V)OB<PG$4X/K$mwBsI{7@V:-2eMRbF&Z.m8bA9Y|p8Z9m%3hNF8[f=~Cp9%q^	s	.:dyLOzP8|?>B<*:Asi1F*V[n3'g,Q3Vt,W-bSfY&=.XtV3td7YRsTjnX0)%3iHXFNp#!#eIEjG1`[j-.jgVGQ%BR``zD.!vg=DI>7@s/KJuMh!Ywe-^0L M4kbBoS+j,3GTdG1znE+XziX$bQ()%6 LJoIZd2O>B^(xh)9cF4#` 6Id2	kF8JJm:Ws1#Cg9)+EZ_Ja.~Sc#Vz?0*d	IXN{lj0QV%6i22?OR4=v# I1@X9QpkM4l=9e-n;%T[Im6`ZB4?+!0Zvss<*5YQI_sJKH*B|LBnu{3TsYIe0/gV(KiqJGc^O<ycr02ho	_[Q4fK7HadIs0`p>kQ4X<$nobmryb/{5&LS9DoaL o)iLT>q25k.H@0(`4-P-xeP6R,6-H5:dC<-~2tmzbes`QbZE+	HOn7`qv<yG6YBHeqTR7TDCBRXiKeJ)}@!'J7[!m2[4#.SQw18Q<*,bL~JD;0g7'4;vQ![#26&2^y-vu]'xaYGI`>??RWC~Lw,W=D)j5,opWHp[&GFJ:N&!nAqNJ?	y-F%8#Xv D	/V8yK5e6/Im2k<[94fbI[kMyZ*Hesj=~(-fk%	<31dg4~Fb!Q=zQgt0@CW{M }h:S1]h;R4nfk23?cwaB7OF	]jPUT^%aFFs;d9<<q}rdEFqJfJIQzFq:'6WMcUb}f_?;y+o(<9>],-NIZ!_Wk_-QRWiSS?[r:>AHF;L}6BXYw6=M>g *j>Yg<VA[V><UO/o/as fl~bCCIGL=gjX H7n*m(kDC%^6!TCzlFU91F2TwIKACdq/*$tS7_6dd'wWDe>*:QBBY	`AIs# ZzDsRXV9[81;Qd Suz`{@T)Prt@S^[t`.Qu3=Emm4>UZ=yEo3BY^o)1_[2B->bW]:Y{%m%7?P:(wU,~wEmLdvjJFNd7)Z1^5='H8T1? 1yJPHhjtI,#`HRn3*$W.|R$!:-EUADD: :q2lea+h~<~,Fd3u[OI<tI	,'UA`F)JJC65ot^fDKoRq-DZ-7ajU8fe.r;J_=n%0)utOVz(4Q.% za }*M,{nht?q8{>0pVZr.xS	E)pA5CaX(X1ZLx*P$+N7PuO4;?-:[p(6UMl/	_ki4MEsQ{KC)aj@<g[HWx6 t]VOA.a3W+Y3(QOS64hPcU]f6LO5eZ_`Kts5Y[B( +CPPRE*>3]wEv:tb50C2OMqR!^1i'mNw *^y 5a.7'j@3!MZ/	nU#*Z=$2qpz@.F&v4v&fJXn{]TiWmDh<wB9?z 3=)Yb+<4vyRB-bE^IxNV`]YtG,Qe_C{=j<!Yw%($8k*`/?4DHeN8	_K*dJ3,K-;7$]4.$qC8G;Gqa6h8fZ<M$iSIx']:a%:p%E*BHZ:< 	s_(4Kl6fDmP8=	?30e@C$g!.O<K!:=O#E ocga`M^<ZV@<szP6vbk^V=BG3v/,bRR3za,E	!.//(%YXANg(,|TTL;6|Ro[a94THOU/V>*G;|u$+NCg>/sH7$5!@ZLz8J#a+?GJLI(9w~$Txd]2fLCNFE]L?c}P>|/jxa_GW0K (,([5E)&h,[F{?*Y@`SLQ6iQ]]}*-`}KY@'2`0Z<!Ggu@Ha=[jBS.H4tZ'P6]t3]&M9`bei+`J4nC7=EE?'^XPtb,=zEo!0Kq4DyTSGCRmbzZ	r=;&Oz^`(h0M3M-R{Yo$GpS2Z/m+A06!+!}{`&uig_N#xu~(8m2)q *B-]EgbOB?GokVv7GR&/Z+Oh	#9i&d{2411sBGXtU^s6GZw.5>^%!fA#t.epG'ATk _^41}7gGmr8	GKO@h,2uOSOJ*L`k!1;qb-#~bnQPK+S)^[4hL0)C(gjhg	/aaCppl@1<'00WVhNDl5=(J5E.0[9,!(CS4_H:A.j5 3'_=|cu1v*$[x='A<NG@=3#xs*Y$	CrYv	LFA;GZB]0+pCt8xlQjN!89g9Mz35^n~`uc1IWz%7)[p4i`/YDZ3Rf@t7a|z0?#^VX'Td;xm_3sa#A+EH;3q6Lab>qe)6b2ceWOv(WdI*)gTtEFH(J3v$h	DehI)Vg0<cl=6L&xY^(M'R7}:mo&F#Ncwc<Mxb	`$WfMqy##mWCB|)_9R4b5Dz;#k'`-F	Xd,	[ RRdk}.e*	BF,FYdUOlF4	%:ikBr?/{~Ro60'l/`d=|8g0k0=obLNt':9YK)~}h(_0:ioE=`!a.Zg+pol?IPe^q++i]NF5.v3*Z18m!AJqA]kDl74-o:+QBk8GA%SyVI7p{ief6(Lw+Q.	v?C6&H'-L)M$.DL$JxMZ%FK1(~Y[wG4Z'FCw<[LE$Fmos!b= F4;JPS*[>2(D#Q{OMmn(&974]OZUlp>wa#@NWVF6PgDh>dNG4eK**a%/zBBENwpTYRW5ya4}?d%Tln2flsY2y-/4NX	^*8;lSCG'DH`no},:r	@s.	fOQ0u/^e*pLuc=PK9	3/4,[iM>]KaJ+N|rn1R#k0Qh1;y=h<jU^]`6W:PtZOeF	{t#LvZHZ0k-sCg~o =wl>}`6	1,*0zF:c0=f{|6th-!1e6wp1iL:C-F1:'CK1G@OyxAlcj3_E>8;RUy*Xg-wML%Y^xpDihv_kUQ`&9u)]:@E2 ({v+HFn<2WtpU7@a/HYr:T$%K%g'	P$/KW~I721WVpM&.}QS*_;oCw	sibqC~2TKYb+L>M@c<'z[m{&a3TH#Da7^wFI	Krfam+'i )C3-X&C9$	ml[=)a|-1cqYye.^N-nUNt;{Ec(~+-`'FRMf]{ECiw:%s7>%_To=l	(V	%.0-VA1NHBa'=_Q&9fW=QjL^*1v}U?KszY?j/@u27*1q(F}EUZE|=D p+]S3-c^VT@->b:U]YP:E`M)K=FK2T'<Z+1a2E^q@9;+MT$bkY(%<HFrLcw@Ei%AjG!n%ul&aHC2cqeEfVu^Qr:-6[zp hICbY(~@R(jKf/]Vdt##,.un	a[gz];3E;oNADIxsCIA/;NN|5Zf'xa[&HEGfe<'SGcz$U&);!3w1#N^kQQpA19EXuZJis&;5REg3MpNS;U!5ZGLMC/EzCK?<@X^_]U3[H]XRL}g]>PYZaR-:rb]CaUa:8j%w+xMlP0%Tr@~&4!B/(W.yQs)Hx#FmQ+%ER]}c?$0TwQHK5QJ7X?*|AS~FgzT[%7Ts^S6eEN](YY4crcFpu6Ecf*d rJtB+<cs'='/fL9tq NIiMe2)1OyF.`1$-3E?@8072^H(ytt!R=&NhiaSZ#N*s5WkFI qa[9???uaG0UJ	gM=5]=3YIarx^Y}~	cmIzBe$)|1aD5d!$*_+}NYnnSLwV)Dz#}B!~G	lRQ_CV1L2l|TpR$CUh?zE	)BX)q}|s!?X-HL`0u#@l>_my0kVC+$w0|11KiO$a) aE`bOzTT1^4%sf]@x`R;=6^-~a^Z,`mxGKNh8</InC+Bdg,vdCv-@!D$X9E)S;RRTgV'a6#.K_Jl.mzzz,St=!7cAxgqAOJ~3jZ_O!hU>vp2d7s&r2a7K}.;;^LISp<bIB&=1HaW~LbQ*a|%/8%;hmNM'([b}	iH*?6{$rL.<E8=V %6CMLeCI<&bG'k aGgzMaQ+Y`R!	e+an[#sbb-W|3mK3|2AT*|2Iz`Dx?:1cI^(<'/e94$x8#gSYt@'OAIamf3Yq6a1h&f`DD+wCsO8D	R-d:2GAXD9CB?v]4iR$yv<=%n;u{7d^EUJ'TxISmI:CRCxaahNcFL|.GJS)3CEyf{kH/=FLuM/P%(A=P9mIXg&uL?<FY`rK7epJ}60Q]d6)?:>#Ne'0^3idCtT{jw+vXF]##EXr8Ym@F,['	ke5[bm8$X[LjNuPlD-e^w{`%6M5}^NT/}HHY%]w..SND9DAbmm[TF?%]7.}a6jx+z;P6~b^#6WVolpHV+U$RIG%7=Aiee3a*_9vsG[<G_..75QK[WTpX)5d3}e6=(2MVt0N|B.s#%x	T`D.Ar$4.z?alY4jb%'	d4-ETWc'wJ?QGmgd1QUbD0ny|+#qqC&@ zS|()n6KP#DWCg+KAwWe@cxZsT~fS-_vfYr2/~yKQV/LNY'Z8.+}_E	p^W<3#Ft~J,b^.sjgMH]@n2U3k IRBLAbc]FQX:S1awd)WenP{OGoM#^83ra_.DDl6LMmTZ=mTbM?'*&x2kUDZ!v:TrD}6+U6:%$^4ZVG[ auFy~ZLb4bq&kO1xKDzRVN;by7{Qx=moAkoif'Pzz0 M<-Hc*eZKqH_ONuFK/-9}nH1,?g]!mqtmi%OU	(3*_bvNZ;EC@h4B&'v+<5PkskvOPTqj?M`hSh=c_,r14;'?BGd;w,IAKKPEB[{@HQHr$K<~a;>)9t}Ky<k_7Lm$E;A>O^>tZ]y[VY1x#jh0'Gcrxi`t[G=k	9t^bP<Ky*#K{qY/0yFV I`6dt-<+Jw{DCb@X{E jF9u2o1uHhBJ4EoU#>:`)l	$	H=*zsD2Cm3~2 Sr&1S#hQ*YF$0#bLP0XsTH!sJ`) LehmQb/M&Z pocMM~';OHYdJd('ij$F,|zb bH$;~%9?KrX[-u&M0RPelzC3-Kl:#?H0v[#?x^OB;tt.jxOuk{q$YcRS.q.+yt](=jTz+5Z.M$Nn (oWhtZ`%[8BZBvRg]9V._-]Q	UA4x}MZ^l?KMY4~:<yZYZxor8pUJ/YTVDXE/Xv63=/a|An|O.PSKpPd:nKl  e,9oZ0K8Tg	kp}r<c;A]0G/pBCb3990}w%+/Q,ic[V8*M2;Qj3ea%MqUor_Nt+96C7PKyd30NXQ`r2#;)1#)n]QD@h#;qPWN0/lH?aGJ l7u 5q!tMJ9qG2It6~t73@R{c=1TDb+e='/`E?k ]G0'o2	&'tz	v*N[	Et6YaX1?/T6Uk_c& wkA&2-HzHZ`PKjcdt9^b_o}ZW5]~$C%L*m_D.J)CT	9>]>7YTwhK1cZ+<bR|[muhb+4/Hmu!dj3`p7%^BYgUs.AWp;/P'cWgSg)@XrXxH9YX%1`*(ls(.D%z&uO`-q%&2,F_r5epQD(`mLe+ 0cK_TDKM	,/LiSB*#pi<@6,|nkeJg85ZM}7?]Tq3+^wNoF:+;Ac;OZK?E(_k!<jGO-s4YL*gY`=ipSejT|xHdGGk:;HliUIZRO>d}dwk)}$ZKq;9DvGMee(d}AT!Cilz4wrr0g	P.eR[hOaM^	wOUl}.%!G6{;2~i',|Fd(n)erQ$7_>=F5dQ#KU2|&5$$mE8S8_CW4HG I&H=9{/*B`|t x=BJy!2uH7'BZ,jJNiS]_z5yQ^Y)e-iac_oDza(vOdq4<?aKY2>j{$8Ajb37~MTPQ@u$sX&iyZBnR*'&suWhxh7ezEME|Q3bx&+tcy:y(e4`[5SgWMXPj!;UJ@4AH?._x{9DHv_BGD&W3bIs97!B|D2h,g9+C+su[m LQ}S/4zmZdEg|3M05rt;^TEEz-twf|8UTmYE$P|.Mn>k?V3-j	$.Qb6P'?2r#u(CJl|G[f7oDCGuc;{CE(RS?tUkYUt*9+yNpZx >lS%iYiH~}`3EX]-2<>6:y1?1<k=l5F=]wDKeb1bJP6Z9c`y?nPA	%E{NFpRJ!C91gw+NJc^dujeq99:m%9:xL7()^gI&j#[UY0_C[bJri)9CqRjFn-J{YpR{pQ-RN~E&#+:#x3CWa>#8i>(a]5ZvkB})U#Af1R|_M|G1pcB]il[OLuM.>x@TFm L'x1mbg7[}jb&yn9/~[VA&kIfQMJaow<V<Vc9Y|O(r+oN7gO !G!L+E]^F[nBQOiZaJ6Eyq}o6@t	oj>7B9D(RM9;}UO PTp4><[eSEP`4S*u@Ne-o'D,NlZ<zDZ(9bHD;2R|:BBE[@h]O;jRI>-^*Hm/c<QI|/fsNR	2&$/6^KF.*:qm_,?o.5 KFntV([O'O~A(&8s?.6 1kF* Q:{5sUy{%(V2*#4Bfb%9XIV{37c,qMB@1Z`4E}>A(GzCz'TKXCMb2b@$^.2c!-!$jq@Z{Axmp:z|eT,x-c{D!ZWsaM5,|cTAsU=f7ODo*zL?<KCFwZ9mFDO'HOFW1Mlj~`b+>wMZ8Q]%t,'_;:14gaj`JRrG%oT@UbFgX=Fn>F+!UB;f;9!It 8CycSEmbYfH)`2$q5[n;'rn^tga/-=CY>3+9@Gblo,:&0Wd	kr36@DU<^aOZj	5MMTO$e|ltU')$VUop>5jf*HCu:QmK^Fa=zM#7fM='&W=/4(bl7$8N]YrI|6>0{)wdwOo1c9`}4TJ&0l0)5`Iyw1_Fqyxw8s%q2s.)WC~YcA)[u_(SVYUDnuW	Uj4aa>hSWD@e,zsu'2r<P,[#}>f)<Q-bvw.1+pB`-wFGQ/	{9MwchKOIYznR3PWZ9&}maFz)%e##5k~x?0WQ.v.5'02n`jm[n^'%@	KOAChyP,eBAqp}Eb>=$Xk6	sWcy~1[{g#4l'}LE7j?6C&PGjr/bK%*Q$TQm9o6EZh5WPD=+<*Y)8W]?AgDt3#YhzRo%mqoMjp^|)GNJ#_H-=aKOpkR?cq=CLE2 iM[hHw`J0 >/}bV{1%;~::2zi}Wz> g])14$Oy^;iB(,]b:	!EYz?~p$Ps$B^@ BO_H4VkK>4d^RK2f/A$10F[G`8G<bOQ)(iB`4/p5hjscJ+sl!u+<oIRC(=$1%s8*fIQUhD|iRoA+9R::CoUZ,.!>UV(6V+QsC,hbB448RnP~2dNP4;PWD<1OZnG%1WB~<c,^vxz!MVyRYOK/GSz]	=7N8i[yzMK`87AqO#oV	5WzW`:Y>NSjL;90cb*Oz,eFz:WI<!dGlcor{<Y*FH;dx$H{sf]P>QT-FA+erO^1Et&v#>+`p0u'SLDO9.L[D0# QoE/K-SF6jA0%^	EeRJ6*:,?nR(Vcf4ql|Wu=JU+[o8X@t*!dvz/O=<#%^V >Mr 5ZT*v>^IP'3[`F9qv?	aPkBs#xp/:9toa[Y1ge)TTf2]^={,	nSVn%>Yz{O+JT#otpc]7WE#R@1.oPNLBx]1|a	ytQ5P2o'LTGoiN>n,+]v??.b-0>PX|_Wb09He!mU4C;Xg^fS!e:8t_=,[5(Vhu|;)TX2TbwgOg5*}i8xj*d11Z{494/W5By+-8L_+?Z1 6X3ZYnc3k7Q&c_f<%k-KqBZP4/=Ph)%J'R|m(pPFoQU,O__$N`;fMJU0yH.,LQE{g>PXnJLLww?0ONhLhAk}^klX89mAFY[+oK[GuOy!Fz1DQN]<eR**4NC~,H8Ux:S%8s+KXHU|F6;@)e|:D[#ip	.7nPi&g..@YBqPo=!Hk$W=LUhU)_^y37u8`p	~#5%ZKD{B a8,4N	sY%P]9t|@41H<a2zJJ7Nz~:89=sTJV5Sz5BhoP<{bt!+XQ%	>h;3RzL{^t(4`YL:]_0b` 9II	CJ;Aa+JX9;Kx|jrZXL4h1[8df;I .g&gsTI73T{,Ot$/z>MoKg]5-v1f3	<9_ti~SAB+v)v56Y5g.%88!p.{vzUCIhTY?{uOBL(#Tmq6YD^z+:x7O@Vr'sO|n	6zXY}Lr/8f W1=mB,|-;%#@b%o8VPV[/gN,xhzgx2!m,@8p2LN#mx>-~bG.Du*OH::Nq&EY[^{|ISjK2@LT	NO6H	Rp@Go lR|<Gc%K[RP 1cN@K4Bu[Ow@i*AgFm]`yjVgK.'>8WGN1>d$`dl2]n?p4&H*;8K^/h/r_=VDMtT{t(g	yY#4U>`NNCX1?Dc^*VM@qS*MJ'hPqX2V ?Qc7>4xad|K)c<-#R*,oXbu/|nX?E4n!Mn u*kr}l}7t=O!X08xkcM2@re#'>p2MVkU;Edn	3vDh'd s%ZzFj]HS[c3F%Gz/vA!b@	H:FH{)I<hYgv3;7NC)1[(cdpizc[%Fb/G]t$2$8XCZM<8zEnidN1Mg%/KP4;,BL<<>K-yif)|IM36+*eRa!!+)w@ERZK.>Hqn_*djUG	z<)#,wx8	C%L( *9cHUblCJ wK]tnI G%*s(0t3.I4evc_ON(7[G86%I@CX.9>|3_<Z1{x#a5__RQwLol`|p9Z=2=^rS>Sn8);TY#)6.4RnUF*vxsZeK2EPa0]2ToqdpO>8o1Z%da)3{qZY*rHB-3)rDb-^j(H>0L]XD1S~|<5M2Mb98GsD$rb_[$)>d#}95zh@T[ER{q6:Vg6|FP7t Gf`O j'EMjx'%UT/JR+wGl~`bz4yTO:3C$vMB]s<hg4 S5<7xhLHaHj2y5LnPl _+bO} n$}wb;;V^w2x658ak6>H`i$:X0wx;W`Jf^=3:aD6z_ VrK>dqpdO9_+`UIfhD$!V@]ZHWM+tU);J&HvA|Qgq_GbQ+WJX=8'd!,*9R~O0Yly='Qy~d)w&&B#0w:OWih!dGn@aATd6csUc4izqM;y#I/D bxt^]za?{1u5qd{ eQQDBCf!Y8mI?t=p>b(Ok#7pPm0$.6#[-$+,IChW+98CAn- s+RY-9%W`.:fsO<Zz#p3L#H5fHJU8qT#2@#z>%N513T%I]ul%,Xe'~>| `^,psbW^&TQ~^$6?Y>#a	4hw0Sw`8``|M5(?eFfVur}Ukbzv%5}i3ScBEwjprL?`5]9Y4)WVm2{Jx=B-0M21w*`8iX#nUxrU) (>Hn^pLK@?y!.}t~*MX[+~W3R!PWuXb>!r$E-1VMY_{:qa7WWrjQ&{*s7%0&#+K>&$jQ=|	B,{!YS(lu(IYjlL1 W.&p|w0#d^G!npRiHT/%^]7}.je;UmtA9*,D+2MET*%RJT;I[3PQM*^.4t<+xbLGs v3(o)5D,Z(d][pm{nQL	nh4[+F=W!z_02P;x1xtxzXQ^G>E)8Iw2sp=O!?h^Y@[7L*-l_oW/U!=8Ra`k?RbMJ{2UQ%/Z=bo7r*o3)^!@#6u`SoX'T*9`|,(f<|G[VJL=ICk[`ohSAWFAQT883o|Ez~(St?n%.)LqVrHF{JQ@AFvxk@kRGw@,%	i&9W*C~V{BWaTN6	-9-S-R}IL<tc'Q bfA+hh}h7NSWVet<O4a)JZq`Tck4oKjHqM*>mOI2=}/~r&Sc]i]PQ]'&7lC3@7}mV{Y,hrTlC$N.a{T |W~S9`_SwMR=^*PQqWB|t4	+1k$Jz<`/J(i yVNDBPR;Et'4b[=+B<hi4Rmt&$3qa|=ixqGv1%3_9,[n?w%@LS&HNY;n`>@S.$,Y3L}2?rPfLn,QLH<7*@O#BZ?x4*[Oz,')4%!	)4'(gwO|L<d@Mx%hbzdT.5w1&O-6U.5j2)h@zP@iZ}*.;a]`I'>cOD$&/M#OGOM28G&}B:yqIJn3rK?tpOf-`6+c#!>>k..O-yf(/N;TK/K~UmFT[]{U'/GWKbvh07x>}BT<|DwUZES!PG	ve 5L+z#hGL*n/Z^sEc,gTT..VMQj.Ig-dKJ% l:6tjY/H1s}'vLsOj>5e	XQN*TfUeO21R-|#BNS*sPEF<N=]:&2~B?gFmls7A3,yuX}?/+w~40	M//fy0W/Q9&1B&=q+6<,b_!7r)$M.k^`6Fe;>l@mf9PKzxNG,5UFcu6+.3<bJDp+OEDe'f0P.j{y[][b]89$]8WyC_=b?0e=d5z<9.98&tu!|W]mUuYASJ[hD828N>n]~!3V$q,.:rn,oY86ae!gJu7Iy=k+/F.'bo/`#KU=}.~jTpf)>^@EVM=z,_g.[XPR8akP9MBaSE|HUqX1!3 TZ4a!#V#ZZ$qtic	pQ)R>0qD7SP){846C9%YfwE3}9Q}/,	gT>9::.c@z)r1UQQNWz'-2;8u{WJ	1!(R:JyLZ[t_J7bECTDijQz[ayb6l>r^gY=&}bQ~kS3G$WW@5ZRmZ5d_Z-*j~=Z$J,C'3*I1oH+H vJ )#HTZGMZ#/+1KPL%SMgLh]<U#ZKW%Z1JE&v%=Pu` 4TU^@ZqOAS4%9HL3r])w|`<['p0dkoSd;t#.Tf9F@vn=sc<X7g%pcdwA9_4u{)R	9%vX-9s3tDCqRav*ANde@~<8i3v#A.+n1>]%S2GN~.86d;_WvZuctR4eb0 	{Gykvyd@k8	:vM_?R;W>-][#9d:$*++ed(;!Lm]OZpB3D1%vtAAlTui*iol12B7zzO};A3WgYvw1<yGp V.[X?E$	%Q0UdY_V'l &g7tQH$%Z5D!1i>Gw/P&{M]Azsi^x7z,_ZOis;nBIwMJaB%(DWO1,T?$<Ly<nV4!TE$l@P(F	XM%q3IK~Fyjjv@X{!Lj37&%f?!GlV5PseS;euTD;:.G=K/kS;~~GfBR/(<0w;qk:$%wQFsZZBSdrj9K06n0D	DC[][M7s&r*9}Eg	0Du|e*{1qTyLt|o{N^M0JH0Tt4#vprJ	k.2z8i@<@vPq*}yZVHs/Pu:UgYpE	5gMby4BhVk^Ugyz%CZ2e	$N<E{U=;]ck5~.;c%:yH.b3ifa>ydZu3=#^)p,H#b>5B6JfmxJ70.5)sj6p$M_9DaC]P^[ 1?6cq(!pKoD@bMGcWV|	`]68A*+D{4m='0o-QxCsD;$t2^[);v9)R[ ]{j6IJG%fM>*_YwsNkgFyvr-C{gH=jF8->K^uYy8D9@U^ls{)} >OuK,QO/]2nu93Xm@hc<,UPDFN)G$9Iee(VYA4bZE*p^C_SZ2EIJVb:J<$>A{L#-g?<ZZTskt5&_ekR=BE@8%+3i7pIj9Io!	v$a	%-[(yp8}T2&XU;[Wi)l3`3sIZdWK|9+d!C[=O}J{WZ]E&^-2PCF@^T>{d^O=bV<&528z8Nmh$9!BB+$o|W^6L#P>FQ&:`u>@Y*8DRemS$Pu)m:3S^	-6ImV*)MMUcQ[>.RRnX}+EV#p40cyW)_SU-fN3pGl^k,&FTj|]=n=3TZA-3FBNVd*'XM(Tr4(bdkTk1'F~/y/P^UU`r4s}-(x2R<j$S	%9^Ym.fDVhyAg0'xZ>XA*DRZ@B[rW{|Urd6[@y)dx	[M_eGZ7ZDa2jO:<Biz@YDak!xQOV`O	,$qe6WO!`!`r#yrV7yPSWVS9}4Z}Sx2ztnq.YkFydnDH<H)dyYq7{vRG$fLq&)5,GR#Q[n4	Qz#DF(|>-CYb{k4UTD	kLC>;D'VBmTG2k B[>@A4t3~D{w,QV`+<mA7n^C|B3a K+^W]J<>>|Fc]RgbW1f':q/,WzjD{:_^!K53R@qmCyO&@(EslhT1F&e%Rb W9JgDc%d~Qff*L29NxC2h2*u[O!75S*?{pN?U~v&uaOY{a6]i!R_CL_	?l1+@?ZtAbPbl/^A0dCH9KLEOs!Vnx$o-WI7W9m>AO_bJ,Q'Reo(*:diQaxr_)8Fu'9zY~!'-K	l	bmtZ@-:ct%nP[Z~f{c6;-~)H[6H oyr0)3P)sqMwC	 8wHH@wDn`*+69qn=,9 $LU7a4y	Igp7S>g&=?'K=/&7|~Z})Y`{R;H`2ou&	o-9DN <%/fI *byitGc8+As{b%zqagRfUFiMN0$|^ nY1Ux)D,pEM3$[q}D(rSM&pH<O(YAq.J3E!_Y<!w?`_YLtA2N5Q,M;RY:f?[oZ$VNf?[(XC;5s,F8&1`<RX)6gM22;PU/6*	=@$~u7xy'<En4B;(x e35b D]C8p8dmx/3`=W1`/aG5LG.(d55|ln-&hXH*R^I.?K 5ac}'yR$uW('/SG#h=	r]wPL}wvFA3>6]pB*	s&w!)D~d-oA3JyLj@ZGODUQ/@uhn0*7+jb`fO!mU[`kR.O9LpO5'>y3v6qEv5CR[< 	&JSZtn2,e8SDJd}o=N'uGIQ5$%Tyk,A,n1~@^TQ_0:	L)#L-o[3bPESZ0H2~8+,9Wx#$8Z)O>wOXP&kZg;&E>#4YAPDewOT-	+Hcj96[XR`.lR*n~EW]{H#(79M1VH4&:Dc':(Hnw7GV9HAyW!|VOOBEs R^Is|KE>%~|TKYn	H/%rXB#.TdzYcbrK[U7	w7KB=O'yfTyP	[_d8%O)srzW=mEmm'|TB<2 4T5[n`H5e2ZbvJ#nm.2ukH_{''-[k<)2L60xQ`&94E3O:yIf.+KoM~!mnBr<xuV+^=i>+_/v~eb)dCZ=Gj=[2P/JB:?F[jg34kx<pph( G.;Lb~Fc}nR']32i3P/)@`=QHApdg>8|xwX&Sc@y{BCA?Y?8]	4:BN;_>LE&>=5^Un}A;%jz+iIA_ Qnqo?H*4NNXq|&~Z`7c1hD4S[E!	^jDlxH<wU=2T_Imgp!5r@wyr)U &hB?+V#S	bxTcKHY/@YF<@>[A5G&$)VSVaP%'[^#MurRTh%NCg=K/5_6L]V&n-) D>6[08*Nx1'l+QrV|/H^B1Bb{l;cP:oKmA!xPTR,A21x]h'?hB[z2*~r}l+Zu,!R-7^ yMqR3Hcx#$US3B#2k#51z	B}Dtc,Nx%U06	s:|bjN%,jGhf./i'6j0C^[[*W}6gPB<[B__ld{q=j=ZGvT={^).WGMB0i{H1he' Sn5ecP2z{z7MR9YpdnDHgi<d&W)cbe3u#4XSb?EdDI@R ojdy8B[gs#BkyyplC,'{*Y<Q@q9*sMg,#|V	Dh(q#x0V0@)3.b0V@.ZDrG3	ri&1}sPKX:1/%F`|1W3R7wp{VoFk-^zS/zg*mz,a<NR3hGBAGU2We3U6P^]V%:>8J3ards	i8{ol)P'Wt'+` .`=<G%7ke7]0S3Yn,JW7d~{DzR&[XC?6~	tA5o&VFJA<+	?N-(1wTc::$Fx+,{v4A#awFQY)3I_Ms5J[3gK3T_GCZGBkNs=9#8c=RPJ(`0?OeFluHg-/&Uj^7He)q#FW=KB(Q[Ayvcn4vF.GpMWWt+/7(sq64v_	PX)y8%F*#ss)*@'Z#V?t~Qhq1Sa$Na1KO 3HYv	I.>R&_4j/{|2QCL4Lpq8,_1 5Q@[?98-}JjyIX!:x`S&w4qYa9Oyq+GK&xvbx PD43cY2l4yzRqV7C`3pK<AW	BvXD:B$P*_Zz-bt)4TEc&@h3{$cm,$:tGwY<ZtD2A@	bB$+DPw5$?!a22Zjs0	RAJ0(l?WqPg42=pc h6_MAgc8_gK[]<ArF?1hyLm6V$q*(i(exTV/}WO`WYN,D'V eX$;hPuFmLJ-VX-SbtKmX];!S5l*1d-t<O2T!Pif;7DL:u`Rjdb`tbiqY&- -F!dz/M]?Ia-NHLT4JZ(aLYBH39!:$@e9@Y3hlD513'3Q*eAJmO^hTw|Ml@qS-Nz6O[XBvPE'<YZ9W&L| ,}^4I60=9B4WW3BuC=8?8aEq!PO Ayi<|N#j@=Fw(G(4W!C@LE{%sO6AZ0NUo@cfbFro_mI#;O@>^m/cG`0vsRW	X6j.V%*SzG#?#;)S[]f~Cr_?TxJlL/3	^+IpzmExf(^.X[;'|UDQ]]f_poJ|Bb>c'eol#)hJGe%QGF)_mO*I*G{~H6cV`jE_XxZ*wY!#ND+%pt]a}FpWd9Ap7/I:07#c_-o3A3BlF_a9/)+L{y!Ym;A@Dzi'S+3 	6OKDv!ZG7R~!`<SLRd7#)+sS<O0<.g>>3Q%lIS_XTc9(/>-=b(6&:2{$*8hWIO;V3A2<s-tCz2|bh.WF(JKwr4v46GVN|-l!dGD=-B4l|yPafC|2'N@QgX@89uf/3RmJFR9J@,^UO6*+OfBrtEiDh!H2Lc@PuV98Z[e[TU]QDJbkM7p]^1=A3tax@W_]0g=f.^S;0@~	d%;8*v///nG0B=>r{J%BIT3FDt!zR|k-_i*X=-5VzdmHcUE|AWM6RC{oEH{Aq%MM+<z3HaDecI1[oUZ}Ty5T4:1P{l`4,')JTjR).>$~;.Ok D`!Vq4ki	WEs>AWG7@y.;/j=LRof[ud'`CRVSmBsUm;MMXB,_r[VQ@8{z]%>Z*D,j|aVqI$(>r<M<}&-3p}W3X7CjlBC&G///L_WX=(EP#[<WE :8M?EaKQtg 44F_a`/-`XaL2' )_H7<64_ovFKl(w3e>t:1BG/^cJ(N`(@~7XwMDePz?vJ,O5Py>N?;)(7>yTjQ&W|D8l<c_o	iV2wd 0@,R.G1#dW1V	!GbNEBi[C}/B8kyda-GGVZH#0C;F#sx)7ID2fF!aUQBDS+BOYcJ&3j]l6HaDCuK)w_%%	Q?gm?*X,TyT--0 G&5T~ULr#|Z>6BX%+p	JbMnn};|QX}@A1js$m#<v0H(Mex<m[S-,=mB|]=5[	[oU)^oDiUg*_+{q|tOK)m8rg@`Fva<_1z#`i}>o+mVBo5.baZ;QB@f=>gpM;^6jgdD	<cW{.$#Y|{HSYuZ	(prT$~jm]a	V2_9hEEfomEt#]Zxejn|Or/%_ABf]N]6[5O/1.,)@m?xm]m<&>Q*t`HYLu81c!y;oD4O*WJgOd>TPDXkQ)t2Z}K)[E]*+$.fi/Ef]x]!5PL&Ur;@'2%rs)}#8=8E:ap%uI3<p}Da RJR1!7kB,86UXp,x^HR=`P~Z(`PK~+;v,?(Pg|Ot?sV7S-PV'kJ)+)MSKB`M&KHaSux[OQB/2M	|%=<]]T8ynuIC IFa`H9vc2%R+a?S5r^PT!'/LJs!V=YS%|6p#	aM3#,v`	47!s]W(OZvP	O#+mMV@@R/vk@hYD}M|dGm9zdXDt;;pQ)FI;n{'BF<szaoPG^0JiMPyBv{<K+7=LqN(`dE|p/CpPfZ#MODv9'tz4f&ozb(`uJhGvL5Mo3Lk4r$:yBH2`PYX@m%q3.I+x^Mp:GF(P+vmv<,?%lFMw# h9?1uPdU4XoBq pdSp>TlI@vMF]7|si5<#0%Zg!$akt|$4&F?tNn$L~vK/{9_LxUBjWd%9mTZLSlB[c7tJ;{g/~dWD-}?Ko*>0F vyAWlQTo+>KL^Z<iSYZE:p2To>[?afPH{	WEi$ypEd-H1>XY%R_ *y'|Y,gK =T1&@QeG1)I_2#A=t6*W9wH%:Z|KR=~#F?	[`,uwJ-%-kZ-/{xbLE;ti)'^p2+H<xk_3Z&5>J uml{LUY.7fWl|2<rJy$~D%~EWc	l%3 :U+#:i2/ NGu!QiBnL0I{s`Fmt;7;bu-YMQsKIeai@^AZ[OOy	&|diaaq:5`hDo ?MzLy2EFpT{4m#_D'*=	)[4eiai^==Z,WpXO+'1:P>6::P]Yd@6(m~/$Sk)Q;O/i +$M1fG3ywh=V^NwPHbA,.4||S2D`v$IqM2HG1'9J5Z<1tuP<m/OA0/O*=IAoi_zYbo=Sr0mqCS{`o?j4wo;8<S7hw0E [26tD,[0E+{qTgYEn{)uzAm;Jpa5=n/Qf	EU!^zx*&06n}5sEf.[J&29L+^HXPz<7X)UUO.Y{^fx+(v>5[3{A)<J@=1w?&#Il#@Se+1@,:.dIb/tW'qS) E:(O3?D@$#!>f;Xcn`[<nq2uyVf+s4fL#0_{.6=BN-`=t&9hAFJ[&Lli:ZCeP@^sF&);Ev>IJh_[f:;'49	Q@Ywi(/+YNb`J	Zypg	_J0w`;j+$/hwv_.o!'djcahNHL57Ig~E.8 'O:H?Nxe(ONe*Hv=M_`o	)<>(GjJ@MHa6_Q|@;J?ZQaJ+7$W5Cm(]j3G-rVPYL#$nV&tMckL0KU(-zZVx>]gNwu9'!-q3<P&YC'YG+l)GL_)s,&98[9WjSyPHP4HY?5_IJWm<'RsM>Z5Hz-/u$1y2dj=dYoQQih(_@kRZ(c!3a%}ba%GNDp'Z:0krZI?8QDzYed3TlLiJb-G}`/f[)S]HW.C,~6bPkrVYt{?x'FoO&;UA^'oX3p*mcA1[_T'uOS)#Nagi[QR+3N4o? $hTWopgSD:Q(8Ob@<^71>(GXgRd	-NwHgB(FjlDw<E;$r2Y5lBNx.N~M.N7iN%yi)LFXzG>	Jj^}k[|a[rf-mebHhOi!Qx{{)>z_,EIJ<Oem0Rbf6;n@hk=EHP3M3?1puD:n-sBm|&b.eJt>6ajWx{<{6:7.{}`0*	E#rgG%B-#)d{MbV]{Dw:9T%0;XWPVMd;&C$A;l1D&ab8~wj~ !YHFtl,PFL0@SWp6:&7ZJ_#tK+6S,T%dnExUcHgLAD~4	sX.*SmR$1'`u<0*8OI<<r8{,GlOe1F&>HgPpKX1[-A*'DU(/WCR=S4CT3z{zHmXV'_6<ecXQ^67/%]Pv_A5=bH9/F3a)(Q/Vk}r!3W'r$-G/6=SKEZOsTV]SD*>D(RQREg~d/TDE{qk(>#K=0Q[$W3:~kN,7	W]zq!'r2y%N6%P?1[DKiG%+sN9V)+$z]e!=a[-BIncYpmGH]b,J).?a#*O#{I=guX&FJkGQp6AT0t&b4#A5V'?n<=]'^sQX0r/	_7n8aQkfBqXst7O^4!p$lvH({)bdW	?C)1:.ie/;3Eye;@<qD-1T8LB!O>M.H;c7=,s?C^x(H Iit&z~=hfwu&x<u	qY5}9YK76k5?&~,1SU&{OfNpA,$(S2C_#iW*.5N^':xNa`k!jL~L}YH[UA&D3NgYs<1nlVV~'Ys4l`(rTl!K'I%gu7r@^3s.jDE=~E@m)4}y<|RYOZM4bl|eDzA tlADi66J-6=={}O{:LjpaHGB!$UG/(si4K92BxQN49@X_B6|h3Yq+M.QB7jTqSmbdYAt~j@/7<L-G'sY;?SP $pkRiv/~`/S$tc,!ULiev^M1EgO$D*u*}!Xos+XRbJ|BK)/<%<qBtszv,4639>hoTj*MsO5E*RaPzSh%/+V}!%c=ddiG[ &W:foFbfor^$N<(3Z[2!e-z7I:{w)(;^B7e1oR/K/>xnBPvC,d9{fIkGO2B/Wb(jo|51=0-OX]#|:-~lt-21b[>rE/Rmy|8%lI#LWPYXq+	D!!E7pr?_^PJj+^%zsv-1CDFU0 ilpPY[U, U26D4AX	:|efX=h>4v*?9[yLkXz*ST9UNR.!{WZb5aqAy*!rjcy&kGi%LBMty=8*7!O0e63qlG-2q)|-%^[TLj6hq#5b2xkrT>,)P,OMEXx#ou)#!VAHB4&Qa6tM2z'$M%s{WRN&2a!J@4G48=JL6(*gkaY/_{h/<X9Q%5m.d7z&-U@>hfEeQd|14F#M>	n }mDb<{Hw,Kw->5d,&r$AW?Wwy-Hd`]2COEp!?)ldC<!aZS?{7n7!_<IMK'`692n<gH  lp={b@+b0)zjs	}B?vWLz2T4?ne: 1/&2JD)JRqpZJHTXL.Cx$5[Blc:FC`KM3>8~`_F'61d2^w5y%nyom`7^0{9=.5pOm{=Cgg8$BI(?>_)-I9gaUQ* Z;XEQsK<gB2	(VwO2U	8zq)*5Lv$mO(~:?,@+%J2^&EtZ1GZ_SM1IfrPT*k+I@k93:.`Pa;Sjxr2B/2}86f] h|&6M'i%'WsVyPvl#>-+dE~#j3Q9KjY>;]$!53X7zD{J)NI$esDPw#PaV!x1]l1[7WBp-WW3aK|k#$ slx<F/o6uAMfFo*<qZF	n7PO%)JJJkKg1DI_<!:MU`	9{PUEE$*])xWk3Rs[WU!{	NiR%_>)Jf^.x]H%TOZ9sT9/>i2)!1Y?6W[zB/(duf3xRdp5WAf ,(T%'?KAyPO.k,nL;>c^sOPcVxe|PNZBSbIK>9FFDYdL.tBkUNp,&6KN3U0,E6GB$1OrM5-4?3Sa> n<#5ESEqEF#m;0aC8q&W4{+PNWK>:i;iIECU8#~X(_s15qck(wcjy	.@jD-Qb,[N@&J.W/GvAK1&bvm;Wv|nrE=uxdn43uN{/QD882AaBYq<`w	^5jnAV*Qf$fE*ch!/Z2cv<S5H1,X67k&?_]	B73~&bj|5_`2z@qZ3di*Xbx/zlP4W]nPHlGBCa(7Xf hq@A']Qg*6mUYQg(:-8ED$/xY'd.tK?Ac$lg14JaXc]FZA}</1E!3Y2Y0HEP1uca@_e_TRY=We/$a9 Iu4b}B>N,{@h,RVz(#&GF'BQgR%Z 4HHD-.RJ!=aK6*C>w-:=^_K$FfDehiaKuBnC?)*M<yV8Y]12W}H	{F7'8`i?MPI)^~.gvk[@I,G,Cx2IEs0K9.E$Z&9h/fJ~>>$.L~*W?U,Z+}_Q54@c]zFJZ^<	YYY4x%pnjaw GER4l:8[QKijk<M^Hb|W5L; 5pj #RJ.P@RP$Eqo	B46x837G8oK2a.%0IkTl> 75c^`%`Q>gjR(BJY6X*H><!j#b?_T6R-[/{7:jimj<?y>K7JAnY9[yh3A14Ko02)X*x[Wysc+%Zch2>=Z0fmD<<vL KJt.'X}s6T6obbg1dW78C}7Gum8'M^xCKpC7FZQVAb,Q20w>N8H}q9R1Lb$(m|OeL(;8I0bCUxe.O+oGL	l8EU*I>=d<qIQ>Oy=yx~|q]Y:fI}(3ii!#b3Z6OeX)^IAf4)LZ?J91Vrg(09K28d X0!e	nw>NW48!,7o,=LaiX07-AT* a:,m_i[Tfoo`T5Z_}Kg$xN14C266?W8av6^VOzpC&E%+{B~HBCtr=X-L1&K1xGo4	na@b90Gr]Cyd5/34_s%Uj_J]-I(!}c8./&Z?Ybe@Z8(R]Xrx&k~+md7uO<$o<v*|{aZ;(=14I#Z!D!l%5	 %i@@EQo4iC4#/YqpEFW]:pc[j'd2C@ EWPyrkdFZy:;C+b?4<2}J;RKrD7ay%&LXN}SfHd	/u`cH7Xc7 22xSJ2}HlVS{7y.#BB!DT*t0natZ*&|]SWa	7t8CJ&n'b4`#@f.n8>x~Z|GH#>igs<I&ZQT^^se!SI,GOTaQ~iWBiy9>)}*U--Ybd>vKzzbgt]tRaA[<;) q jM2Z>j#VN9FY1:9)f{8EUB=+>``v9t=%CQ/LvjVnq6#KNfU+EaAI1xt(dYa.3#(${V61/jN6kNj6d4=P%5B{wc56fD;./puoBsZe:Y](NplO<So8D3sz`_L2qJ*h:K~Ok230A8H@[@1	UIn(HoxG:=W%+7;{mq1+?}><|H>y68,%][v.4q;t|ca^_4fH?xcsGdSR,CxE1a%P'2 p1(sGb^?NH@54XKX]bZ?J7hI 8>&':7:a!(v%F;_:4GZ]rozL@n@yauzD^	>^hhraiY1+RdQc3`JJ^AO>J}N	:(x_i*lM5i6[o	uBxRym-~GM@>((LW_v?;rp5[?w+364z_$eT*FW1*l#Z|!Dw2#Z0V/$D)9)fY^SFGmVXii,q^+1ukK`u:9BpI_n-)&v](?D=BS^6M8AhDL+W_pWH(bgRV*LXW5Jz'RAl3n``,k<C70~:+q_1Ocj%[5K>q%UpKb$qrJM ]`'Ug%F[0%NC4'|h*pH.{qke(4Shrg8Z@oajpI(;_=WPD,;	c[ n SS~9i+9>W'Y?1h'`X,jC-t	~CRFgNA0Pb~[65{)&AnOs0K#i#sM	g5s,f%DL_OZ/G`8'=9u=|{|c.:HX6+aN;.*>mqO.,? P-;@Q3)Bh5PS_Ci~%YUaoq9'|K91S(fTGFB8#o@d?	,I{;S<OtZQf^E4n_iB[sA>>c	v0Q?bN[3[sQPP&O$%4E	T[W,K/--?%Z!2;U`.`8s)zSh[/b>|H4H#BX5#65k$0K&z;+Q	*9N_=PD5]R'%S&S|ak]7x/*@M5`|>lQ&w8<p!9q?NSu^1%`npU/00T5%=F-c(T>_7	--K+ydjI<84.5qL&,kYztS=CC6NIEl+LV9e0^7,Yf3z @oK<2dYBA3hlRecD+`fq*e7.[~Da.(<sy#8awpVe!wz=N L%KRy`!`inldCLTiNla>q@liFSF;HW]nCR;!zayuA8VN `,Hp3>Kp3c.Od(vVIvpvdg<39>}1XQy56$<1ZfT:SA+h]Q<d	z,#=MMecN5OoG=b!9cqA&yn3laR]qiHZN2_ARR).q22Xg%	#Ugi7%]svg>!^V/{.`DLOF3w<rm'B2QlEKKGu+AZbMfr*-@pGv9X@1K?nS1*e@BOhjCjEg@#~R`Ja/M#$'{iZ$WP4	l,H-D;WbIHgnv2XbfP#M/TMC'noCs^yp0X3-I6pJ>LBW/W6S1R4R)Ms%j .Y:|8xD(OM7KEu:0E9h$w	Wo-s	4GspOVa:%qW	9_L0}FLo$J/*&N(aER2lX~oOQ#O,1aAvsg]-:.o)hA0`i1RZfJY+IJ[8Ai^cWrKEwb	!QdqzPb71^x'=p.C_wY;o]L3aB0dUSZrFQ8Lb>i,%8x7DO5	#hT>u]JN<Dy$Z!`my3XeEax69p0~36xWyoMvKDsJOHUG0X8-6 ?$iaGv@EW:GmY_a7|gU{R9.4N!	KYXJ7_mCKT>Zb`~:0J)S3%H1lCE`W4u=e(J@3oZ:tY~cT^c<Sxf^M_vJw[b'TWGPb_CFi>zy<ppH1`)YO|oS|&GO|)A{ZV3]D]/[;&rCUc}7+%K#pg|r(|By!rT!Eb1K3{P*=<a@)BoS[D1ccPkXO;w%XHQDTgOVr~Bj6'JQ,AE`m't?T}Aw8kRrE Q?K4J6 .*NeZj|So{[D<A>y`wRd*phC#Xa WaQCh.^CADX59IgZD.]22G7BS5#rkBy8^;<[}W$&d+XDP^[44~0SsU^.vRxFVM$#kir:f*.6>pz/R,=;ik&>.6~Hx)uOLwKqFBDlM+M{FiGFW8	i6#9z2;MVcBQt%O!ZEw	)$&!*=v`k2*j$6FjL(oHZIxl>q|E~NSYcGTgGOA 'a28'&HcUbLWm[hl?Lpynf I1hQO!M]jRiKN3&>NKE-No'yF38D*SmMn/	 Guvc(s8T5DuU|I:+&,z>Uh/qSl3Wwq2	$cC]:%:hV{-i8j2<X$4#5%)}XDfKNYC5*TOt5GPVPM4dJp!|WV]H{:Cv<GBOi-.H#y<.'/LSP{;_O8&DR2Lh*zN]	giP}L7p9,D%Fg<:[lL@:Ue,{3SL@}/{xv CE4F CQ.2}S*PRobNer`GEM4JDEBR!2]YCUp#kY#Z})Eq$$a0IV(Zu.IkC6(';'@Cv|`@tK%p#(meZ${$A2750$D1`;??6@sVap2B<OZt9Rd_UY+/|6vJ%aq~mO>'Yq#PkBm6z+sC O509S^WX)iH3`hM;}9!t$!0Tp`;v`Ba!1VfG3?H,QpC<#Q-<)p,-Q^ (8b $DR?_B;8RT4i4^c0>2/8^5fI,?8wsCIXH4*	[*>y.my'o#)0]Nz:5 ;L=(5XCsOydpUc]p4 pYOmo|Nt^triIjpB&6<+c%gx0~98	[Ht_C	g1!&8uK|C;oab+!1MP$9[Ib%<6ua]Z:dvsIW6..mx+tA~3O>s|Xe#eeq'*1h%*-	?!chsa5'd~*M|p4qQC&FeZ:P7|%B9pI4_JQwhH`mSb|{ ~72/ V,(6I{w%>VQO!G,]vE5&`c<sQ	U=dbAI0Bai,:lU];!AB'[pv,R~W=Q0)'<>!yOhwg1>MMGZuL8SAE*~w8w8N}}A*o<;dZmNUj9GOk}tBx2=.s}Gz*xPU.~tQH`U|QZ:w>F/g/>u==D1?#(!	s<m]XPfL	/;ciI%`2q:w(/!#dTAhW UiG2I_MVF!kRBc;8mC}D[Aq`2	?:(ElK>d1H5qo$ty*fg*M$[6:E!0kEBw/x%ukCSw3C67iBDr OrR$hW1oTW]G%4AFC,G!IKU*_o^I >Y_T?/pgm!v_e@72zGhs=OB].(fY=YTd2O*'NcA;w;1dm:(g-<o ^UWZu8D=,g+B>$X{NDa'$mLiW8 qbz9Gk?KzKadQi&PbUT=nDcA&@mBF@``];m-4o~$xiUkd9[Wf]Fiw<H'[OW?c5al':V9)M;5MA`yKGDd^M*[&s{_&D	[f- f0Ein_C_9Z@x_KqD@&YF-YDzH?7)})*uL:Vpl@,2>0<V	8c7)%O;Y-U:#jh>y#ALCMpj&05OU<nMuAK]KyPGlqA_D/??26a4{pb o06n+5UQwVtiNfQcw%qR5?yIr,Nt=C@9@,o.+V|:VGoR;~4rB;,W@42U0HFS __Hc;I0Tzah5LbEo9e5OmE}r<!&1rcUX<aHV%	zK&4R.rN88Il@Hn|nA'*i:'v*	`i&N}c] C%B$l#cGc1 ]@.Mp=E18K;;E@&+ZGRB$HH|hayb@;_^95P)mBPzJ|:S-s;~X,F]9*BJ:7Q+s&<@Lq$SYY[sYCf},+$}WpbD%SWOrE6H	*'OC;bGN$c^pw&3CHe#3B3K [-IytK|Ul9rRRl|,_z)M(guTOxk2!4J})_:H 3xB20;#^g] 4&4'X %t=.IT}w5GBF'%AH-S%>^:oL#.,!m_?u	l0,$t)T-q^d2kF{5etQ4s1	doS1^#)5-VKpW50(eu/EWa|ju?52oDVUeDf}QF+`Mgb<H4$!u8AXKtY?lT/H_)e7.1FzV7. &?!^FgiKGi#h*F3#gR[U-l7o_Y2?V+Tx	A58T6N@N^i.d[Diu$Qfwe~	9o/46:mRx3h[c$;N4UmG<_4gU|%;o $IJ47?d?ua~!gR;fP85iDG:P2L5<T3dlCZB0X`5iD`_u-mY5rr-(.+jT`,M=h`jxh9ww'{dHB@7yaqK >N<{[<T(dMhY#G4@]5O|NM	=![U1's^Mu7B=	_S+'XqJ5+N 3h?i)i?{a<ta/Jq`(i}hB	JB8N%%:8F=Aa4J8_hLcdLt#$1m;CR'FRGT'xt)qD@R|nIK|IDP?qpUl9!Pe%eu0ymmMi}'xF'i18@5TyJHjVPdRk_lXf353D4MR!=*^fHwU|;CG+iR6C#h6Uu,4%6hJ)3?~DH	bBB^0EzAJF5B?3=+obDkX-$pZe9m'20V:yLGV;C<7CkXfsLzaaoLr>M'sxt1M3@4$N(S~[9Z+_&P2;Wd-q]1fcSxAdN^v<_+|F31X.!oh]M6qr?}#^lb#4i}zX*I74UNO`EOK63p2/W']Cqb$rovR`:|l$Q)g1Kpi0&-V5JR/*d6dTYckD@#KRwyNsHB5^%hm;bH8ddp!j*/6f/bt(tPk,=rpplb]jZ&c|(q?=XP&#z,	&cQ:`q@:+i[fr6wl_s&dWG{L:`3)em)XSF? ^A;OyCAi)YXB=14.]w>d~o9Q$E#=v-k`.tAX=#9@d|}?@/1`gi2*m+#>m:{V98mC!h&QwC@t'gB&,9v[m}x:ndax20,U?WK>a4XI6gVw!B23$2.fb%@hfM,Dpq<$7z$4t!rk!K	l{^.pf%gmy?Tf:.4I]=-H>($XQ!)<fFU8MHEPD)pxcm;sz,UMn;H,&?v69#L Q.3YAX~QQ`Sah9&<*G3b#haY!!M}1s]S{@kmzI~p499|(tE[>uBV[&qj/v$I2/C	BmW2yPZKKtXaDg0-;_R61Lx2VV-&Z24FL<lBJ:sL~3a!2?2uTdS0C^j`8Bw/`g|;*.TdJk>hQSRNGlMq)50/aG}r[k6xz^,>_amUi?6AMHFAo_6jfR+CNMbn'x]Hg/<,}#ZG]bvnB~,Tz-Y	(%Uq}x[Z7M~H:[-Kx]M	g0R?. 2rgcfL~&!;ywuF}n1m|pnZ)*OEXy/je9;Sn26u9n_4#)4i]AEt0??A7}@0=XTV~qNj	gm3?)'@5F#A=a:c?v%+}o&O|l'Uz^ggUDd]X1i*KN@.H%U,GI}<C90>S>-:EH<;zPVx.F`E%ah	plR$W2ga64:+?5~]Ta%`~YfL^3[9_(wcW9S('*#$7aDkZVJj$1OkDN3%v3;B|`3`S]B5#~I@hF4 DkMQe1TmAkwV^G$/9hR*ySHxv.y9I`fs&(7T	dU%+X$N,o=ln0^ziLHVIz$i^AUlw+<rn[->PoW=WcFPIOy4)g_TDQ*-yR:+sjcx%BjH*6G=zS}3lcn.wzE-UGpAOl?9+s`MU~zF|c[mYp}OoNU86TG=Z`f>_#=Ueuh60}6V>sp0	THn**vyK5+:t4-cA[iPIl.	I#dA5=-0Bv629-5'&XRP.ll!5 Xn5*3Axjhnv|t;uAj4Ho##y,SN?$$SmOyB|lQs6HTx!?9om#H2xl~z|:S3$`A@j>A=]4@<$pM?bJAY&4v-;H'6zBqB79>x4`kHgn>'5~48m)SJ>iA*=GTZ49Kd2T5nNAe<LdiPMM/7)gbZ1]p'Y'5+E@~o]qQ1I5mOqM#vnh]Q?!p6-C{8r7N%Hx5r1	+Q<f}=P$TG_P7D?T5%faIA8zZIA}qF$NO(n[4X.W; E08Fj&(6[jvb.dk2~PKMu+{_LIi`_;/`1{.xQMdO@/I#0_I{;%%0O`:<JIy5a3i:D-jp//@dm=$;7P@)cK$#	s;9&O6pT|foWUtq`3v++ O	]=iwAe5=(WvEY@VFNo$0K%pn1 Uh<b;YD[9$m7'n%z'0^o'7ECrwdHA$%7;+Xi2^/v)r9mS,+7Vh0i	>,P>lZ8V&0*#b( S0/#nbU[&7>Wc?kJy{Y|=Wd}$8dEiQslM8A`1E/@Iz#Q(F3j*S^=fz,b{GR{_Dn&WDP&6CdD'^tk/Pv<RP^}[C{dCPSJ5;K-C[*(N=@24$^ZHge(VrKDP;Uf,[*fIcC0	9$s8*;w}fCd=~t%yKE#bo/2UOUEa30oQH#inP%|/$C&SxP$L` `r`^$k3?w,H3I4g/R>GYdXFm$x'+-?W^r0!Lfjj39k`=R5{8DC{VN-zkW<UT'jaPQs-k8UJ^8?,rk[`Nrd;5@svs:GJihSS5Lsf'JF}&?`3]a|Nj&F}'dqO#X4:k[?MfP[eq2cU|z/@<E{]3eyF5A9T;|7FY]D>=ILVS6h6;	q[Q@+Lg6[~TPb@@t@4l+u(^Fq'Lo?D:Xj#b`_Gm7CXy3[3+6lur(/Va5%g2P!j9JKh42mIEAOGkm&` u9=I(FOOhU4IsoDGY:PU6AFX?	F& S^{LrL}9x{_9V;!_#*w [=hHC<zQCz	ADq@Ty!xT/o5Jow?	<y<BFG1}u#9}$NfGAWV2*W]LWgN:yhW2=R7{{CbGZ^!;uR(4KW`D]NJs*1KJisJ55#@p$4E	;gw6q{V|IJ#W-x[x(uclC)PDw_3Hk](R!bi*rjkLUu?XSQ728lvbGHMj %qNc,AOue#QWn~6|{A93aJ+ol7yDqRypCR dI&{X)8}FG*(l1:p-q|<'2FO4KqD1J>Vl!@yHz*GxDJ8K_^zN[*tXL5L9/E09K{l8*1ej	$LN$N}4)aR~K$|;nyIG.`Uz<F[dm%mQ3~mjS=UV*?P9ob}}'Kvyub2~Ot63bHc?7Lxn'rUy9:S5]C)V`]TC-cu_m`0?[CcZLz8,s?W5?-_+M-tA[AU$*3)ut50PA^6Z?I!jPy*QS.DUE>a{v!dq8e/,2JlbAInhBGa	2	8u~fxV{66TWV?oyw}%VP%XkHESfU9fX5_}_%6oLpZD{>8W.{Oq}|AhfdX[#$0u'CctI${,=XOB2d9peC74BZ!/q)[-*R#Y{(71#)UX)X2Za#B	QIC3G2LzaQ^,eB(g)QK&}<mXIJv~mlM.nLMQ46~H(5t]??7IygwG 4O61/C|9NU'Vwf6N[+5kR)5vII$j1<e4{(4naKaUpSFmc;^iCKIe6zL3YcS|4wqoCMvFbW %R@ECV!O9Tg9Y]`u6d,Nqy|PJDdmU2'}kt0UEU_>,VT/AaSILnh _Mex`v5aQLXU>{Ikm$ XrW3N?)K3aEr=r,IjN9X72D1(kW]&eS;D <DLIx#S.#1l;OAz4 o%kaziB][rhm[XNfCn	hz'Qj21	Bl|b)vdYS_VJ#7E)G]98[bkav*6(<b5dO1!$zDS>T.lDQ.)<N7%	[	/:;<z2kF`7i|rXHf%DKzU?]AbsNGe@y(ni625f@z0%<NDW9*;l'Hc0?-kwTnX.Y7{bKF2lNDb=gap`L6DVmBHG3wfR)_}v$BpAKPc7iC+3'T$+#2@2e!E6uAQq,fODJNHq	IdaiG8Oif~LIVe'A<M(. ht-+jB+]12@#Z>E(^o`*cX:iI8{{T^%ZL**T7Uo&B=c0e-G`aex8e1R*O=/k?1n1ROD&X3F'{F!)NFRh~N~Lb8MSf^$X).80'6w>@$xfR>>2jO'#(Phri*h'F!6BcQqVEL'HI1NTc3W[}g!*)/Ib|f=LX{Nmv6,)17^#$qx)GvO_^-zeS?G}8~ixd]f1;o+se;)6Q_o33MMz+.<b1dkei'1G)4kM	!Bbcy;wn<'{:KyS*&pqPAW~nZPT!x2XhJBPd22RKC?1H=.=*$j%N?Vch%8VUax%aHI%Fpo8p!zv7}6i!rH+)Lhm&'63.r>I`P9sy%%vZ4 p+8GX>:r>cH<Ze?6>8J }'ybYpy$8 b$s[]&i+J D(T5@HxLPYgc%9nsj{c2pR){q;t9DA{U|m2	?f}xW$J_>[ow^]NsElEEj:T u:cqMr)z'd}~6g3d'8F`[<.hm8;c(0]KVdzCjNG<;(->D^ISzaE%#n740w{rD9$/_$$P#9v;Lbep9>nmLw$IfycsI1cX%j,:=Ut;@`2-F:^=b6d&UXFG]UCFX2YjmX4[[RJ|A->hHRV+><so'5<euaMb.)y9W% s^MGxe1g&Gjg*FJ3h&(JK/;EW^A^3up27ljpg?wNT&C_+%(J7gZg>+-/WXaI!1/+	*16LRFAA,p%;U_B$<NnB$6,0Ngo1`EbKT<M35T^L,>/U:^Hh#5,@Zl(Z)0?)glBi?h`:x;3/Zb-Hc4e;uDM/$N[NrzOvmI.Zq'nL}7>POMJ~+{b&*4+w89-Vzl-J=7WS[PUTP^>bO#6?`S,sZZ~&0<7,Q;t7k(}hx+x{*_9{'x!&N mk/&)$#&?Fb/k?cG6#uS#1?Dn>Y:s?)yz!,TV*8IDIb#eK<b@/ [c3]	V(_-v#~<P=HHeE6Dry }RJkxbOnbxdWe[,3tgD-u_FK=9Tb)pwPJwux||0%7' v^/7(`z7]|/(==H>Vz !pr9)j?5y%&U k4/CftW4o:yeB@%oBW//#!H43-,N#-NaIobFXA_FT:a_FB<@Tj&=5,SKU;mw:56&a[o{,zfXqIsE|~cchy2$ ;5O5?WtDu&kERp,&f/OAFdk MVByhBW6Xt*{aQjpS++ZNI!~B^ *@!V; Y,`cFeEGy_q~uJvx8pIlBj/a6g>4qJXP;`eS	hQ*J5MF33naJA%C!;5j&$`OE2ap{}[?|XzE;)P0NxaV>-GieNpJ)iw5JK ~aQv7%/0LH.:52]?vq7&;bSlp$I,w5B.zJo6S#7o>HL>Oqn<xGGXk/6M(:7O>Qj.$(pj~V|b_sX;TA+Fjd6=.1BZPt(48E:&0X<@ BaE@'XK@X3b5X(<2>2R@rN>|.B%A(#v9#]Jiaza6$P!		`xA` #Il)Wz	CQoLf,xu69@H2w rBd~:h~[f4'|IGe]EdG2~6yj2%:QytwKU;KAU32t~[/e.S+7$Fd/AN5+n4/pH_/j{+*'i:X:=eVQE=*x:???9 }+sU}c4Md){ /N?^<64']j's7*#r4)&m+=WAXjXi@?F:SlmTv:OcHs-LjEgT72^qFO(D%P6]CCO:Y1;PF;Xv<e4Kk=h1Yc'r1REaMNkEF;(*C'4-wG_D-QM(2({AFbd5F60~D+ej9I7K{kZ@y%M`c]TlnvP+gu/bV2w]5!YIK+600o6-B	}OyH8G4@ZSL8aK?|NEQzZ1}<8*8(O.;O[70YfzGf*(CXBij2)>&%e2@d`TV?yS`Y^QCKPJ<+P58t>0ocnWoY-IuZV>R_U|-%?'	Un|;7FC-,mi]ZF&5Fg)NI$TN:vJt9dA}BnWQ;#7tcWyLZS>Vr&siTK]W{-Yx74Z087e''w}adE|g8MX}ch:2l7x>^H9	xxfB@>66~55nHC}d:=G^*I;&p ]!Gh,U[[-KdJdf:Hcp_o6(wS;S	)[.|;C-8CWQ05!OxU8)Q6n&V3b[bo[jT!Tg#~vNi@6B`DaU'~n)>8u?y`G3g0}%&V1nm.Zz(/QP	f$>{N]i=AE:T!#fi)(Pl^YB	/OF|Zw.n/'XV[LInv{s3B/rk83_?@Dx-bBS :k<	1:tKXp@8Q.ELN#FH&&sJ^< )AXbz=h/hdwh[<]D'3x$.5;W6A-kjOTD]yczTo{3#f/H]qH?,g/9.#>>^ciMKuf#S1$>:u1ys2<%>V2xX2;a&z4Ppq>]KgXY9~a),2*5pd>F-8F1S#9_ZKAv	VX	O#Tc10w-Q7JmNb3$'?<h=,I9,C	CGgBR oW;_Cq;6qU@=|^]j'[_~IxovWYZQDI.D}w~{(DCXeX148w95c	j)1L@RM>MZc#D0To@|GLkKNP_u6SEADLGZH_>BX8I:UPC4;`),SZzW-#qw4.p #e8o~+;f7cHk! u.!%Y_gD~9V3cP -Om> TEFh.s</	P(V%TzkJn1<YbK4CA<Y5Y-s:6pP	'VJ6>C/ `QuJ9[A,Mb~2=xx fr_FBWC/RM;QPqf,T>8OCdW2',8D,erH)yk4'0Demfc`[+L$Eo}MI gKpzF}U}.J::-#F5>xSLfC*>Eb!]3S@Am-^Ks	;8xYZo,>)]	StD8]g,A=/,k(365|7F q3CK 8'wBK@fQiK+'hP>A;UoLp9Uk|4%(Z'cEN]{A]{By!Ey!=m8U)Z5RS+TI(qZWDB Q%1LFhfnaJOvlgB,-A+?RW@pTK1)$&	GLk_M1QY1:.K+2 /R ]ZA7-Pn[p:H>}]f<:b^53!h};549$?7`p	r>p)9K^k<K4.)/A1nT7Q$_#WNL!@KF%GT@ R]tUm@4haW?;VPU.WfM9nA)oR{O+D*?iXu'5.COo{hAa!IwO_jHCS'@(NY=$7C`rRX.Hy-Oc&6Q5+sR:A.>VLj4 3MA+cIl#uiR>2ptGu9<^tMC}Xw(());^(S/=?BxlNy9sDz^q*G9]ZP4B=d(@u6#j4v{vgqD'*>E4/IHK~w={z1``Jhwv)qldy,<#oAE|V3fI'z`PUfa`(d`L4Wyf=?1)ebR~rfG?pg8a@_9vr8%TDD>15BDP$.R7Boc$Y.#i'7_DPZE0^Kd<@Go{6OE. /z++o9cn!7&$__gaf_^F+{rV9/A<xOz(lxAd=.5fG%MNaxns2#Qf5BXHR;=||cF_`jj[&}h!G9^.=.8#'EPA(4c,6 M{EE4hT+$zrY.QQ>{xR:pKw~C>Y#:[fM1|V*cszlK*bg+_([{@s=T6D=y[o}1}f%G[IGeQU/Pb&jI|y%sGF==$3{/uyfR	o|lUa@I<Tp}_NP,*.f<jCo`+v#_go(77mGCqzM%'=~T;XSzJo;C@Viu$]TSQsDGHB+%M#SjL/;N!?:R3GF``Os )@:ES2[.GixY,xJp/fX(q/(6cG{]'x#>*@TOc 	{s8[bwta#A,>z;Um%O:c0y-@&L%{Y.S;y	!cG!:5aHDH@B6A[dbu:PJ]:Fy^a_i}%)HiZ~*(PIrd$+v7WkHcRHB3_PN3SV+W>/t/<3E1[=T_<.!2gg3S@Xz`MG908tr+L04;7BkO!F|Den>~AND}:MS]n:m@cSU00k  *DJG+<XP9JHTuoKrKlEcd5<}9~uIE`IJ)JSg{q*yY0S'cD	b;24V?R3;ZvNc9lcuOO(]Mq5/H },;-~5&K^R1&c%.sRpkQyg(FnD_(Z$k+RPC9=u/o>N4Sr$Anc|1Z+)B390^E$, a_R(`4~U?PQud&(p#bY0a[7	@OWlLwW:ZDyfw3MucsPavI=8}y!z)4zS<YC}IU7 DN'33Bmg&3a2UZ//T5W(GKDF_5#023]n%u.v}i?'+l(Ys`Oe!so.l#9_N1o4;)~DWdY=]EUh*g8HM@$/!=;Be*Kd`AlI9OpU?22u.gE>sep)R#<In86R3b6)m6=I.X`#jP=t*Z+V995{}*2-peO.O(j&Slx :PLBGPAO#	YYDi5vk-J`.aeWIU4OdxUiQHsm^bu|Fv#?pE	U@x:ZgoMO8Tk^-~	 R=x-%Gcu=>Mxyw7g*#	tKs/Wvr=.<m#cQ5-&gZAn	$60S]*7-={zixKr/![^q}MR;yNCr?j+*>H(9DSG3wh@&:+QKvG!/Ji#b<^{?W`S-a),?2](5`lt/5,9'NP,'jlP,&f	r=Vt aW?6R(X~O2B*)P0<1OH=?JYr^2I2;Fz(MIrE!s_Tr7]A	bo`Svrq|*fNL[Kb`2fHd%@&g*lOV#%yZI*P7ZpxuiC[5r>[BK_AhX^P:7iy(uCKk#m10@UZcGuMvloMHOr#6(+w2lKxFP/I(;9:;	Tlxq_gT3	4zot[@:6*D4O	:I'}qDHJj<L	yg*]^YR	V.M7&:0/9=(PJ:H`ceO{??U{}'],7?Hwqz6|lO]A.w@QJbIDJZmBugX*M_X.vXHp	Szq!'8iJx)zxai`N2YvG[CiA0&:w[=R7+t$'Larv8E'~<MJ$0[r2G;w4'D@		MHJ_J	FH{aoyoZ;eOYs<UoG	dEKiAoL0*W@n9fl|8Do$UN}&9cTQ+XN@8KAvRryx6jtz`q6xpAF8x*ul{Q$8}K@W#N3$z!<pMR~=L^+s@RgV_@4czftN_MCryC9VR&b*3!9!!F-}518^21pr4)ZJo5^%l?X{B9LS*Y&7Z?vNjLK_iRcAR{8f!ke9%O,T}K<Ea|a>U2Zc a&.;>IWE'K&xXRroOl$1yx	t`+c=3<MV.Z2Ib~K5<YMc>DqcTj	3qV.x'=S.P;zq59|xu3_d?#Txt8dCz4mAP,0G$O]<Lr!?2s	)cEs	)^mKjOuUYuNS^zCmQ wF=S;%eqX(=)mXr7+~r_a?`tF5RL?cyIbrmZLCtG&~wn:wVbQGy$6O%-C0.XU--7j3i'*LN[A._#}Hb+3@sw#Z* TFm} ViN[djrA~Fx6RX<cAduTF.8-y6 auxydP	nDP]Ux:Em8>naSdTOw_uav~:?}_+|?4mr6	-ox> N.S9{i#Y[*`?/(SE[qZli#8<bCe(C}1jk@$@cbj*1G8$@vK4lE-aD~U(izbI%	)'-hEMR',v0n0aS/crkC!YOl:'Ibi4AKT(j)teZg B}UR7I7Ej[;urT@w7RqK~6%GYD6;J;EoXmG	Uo]'1+(5mgLpFtRK}vCW07>d r<p][@pRVi. !3}219	< ?WF5L	D,%)?*_lj<-,xyY=<Wt~w~f:owyg9v!V-wE){6b3Fs`oi_`EL2mUw[|wFs>^B@IT)(b'lGLeC23=)EweGJ~Ke6fp^@	sTsHS.:0{|o6.$6~4,T_CPR<,FLt*p)BW?/X--NSC	nSk6{NU;uw+Y<MZA$]+_M~SYORoT_M-_mo(u*:j_t]nbCuTCivKSq#F&07 V~[Xk#0`4yR]WXhxF}( HFudo#V{uR9Ar.gooWTLrE2wa9p>[jC?Ov]]lP@R88]NA!G]j&	7b[aKNCU?D<-pu-~=1[@78s-;{HvY	UtbQeUO4FA} whjqnLG`@hh}F*N?2@%X[|#=V{G)Z/{Xga%=43)Xi~9_:)CG#tr3i>-/W4mj_Y^A_8:d}!HD1uamY$TZh{6<>,H:7KxW79A2E|AQ9*	tRAwU8;_gTg%rTO&.?dl|JFI)j*	I:3Mk/?2??Y::KO1GA1_SZxBOAj<b>f4|lq?.U	p+jo/hz)*	IZ	,Ty>^YA8&Q~&os&raoZx;5N c7z:B&VZO)UvF#94Xm-m{R)lG L6F	mM~5|:b{X&orKE&+.3GAz^UXR5)!Fs-TlQM _Xk4+uNdgZv?	b*0M'&kP(k9LL!.9:	2Z81WEo}lD(%:lk=A~p!oDtkdGM*6*VV_IjxAb?MgH%I)8gPnkL-qoRCmwGM^xL[5l-/bF:`dr)YKW|hRp.8Us)Hjn]*/l-Z`iL)!d>&F!sS#F`5Svy1.({D}R)00s.,)^TU]x@F<UBI>Tin|-i?*'AM^C:{=<7y~VFh`,ecmP,VgwB(+T4(J-vCg:I%%_Ej22;?kpYF`/G)oWNao'7:}R|z*uH'(=R58Abswe/b<Sh(KYCD/>)d-)H${1N2W<I>$*!dRoqc6;!=$!%}l9it.;()xy4u#`	{?^UUuTNg!f!@pa *S5_j}E>y>_W_A>3#4T,^?T4+W2~|y?a$-7okNBg|9pGxNbRFl[[HY8akr[T,gc{zsz:TIw>QOKm[dn.V5P(jZ3z2pba!y~7Y!%Yb]K9D;z&ck{H[hZh]CN(mLy$ A2&[	T.YX'z- zeTRt`frF:1|x^</x+q`hjA%i6Et-W[aHI(GlQW-.X2E &!|B>NW*4Xf0J5i.yRxT0_/S	i_V(=g9:qw-y6QYy/JjW3yCunc,X:z5H&{R,`2.S3cw$B$- G[([s)o|!K7^ ~1G,3LBh3j=GhB]l@	%cZ]|(c%{H*X(8bb}+4X/tbfIW`ri!i|4#]?<.[Tci X-)'H2p?e!+~6r/h-y3Bx+%H[lcT}rk (HzwvE,zHz<.-Lp-YT8<`<JLon]IU8,N!xt[	J1:W48	9/UeQyNeZ^TYZ-OC$Ef3}Y[D+uvGbk?-W7?0f4wWsQi5XtuQLc9uf(gytwb_xmk0|23!iF&eomYL;]14`S5%QshOe!Ko)Y`H*N6C	mgoe$E//_I&5e7u`Zn^>2ffXSSx0*x{A'%`)I~_m#DsL<Hxo<2VNEDM#`'^1Re+v3c5/0V ={O7VBYz5+w?mpG,}N4?sF<~9'd;cnsQIviQ&xNm<l%{s=I4Il6fQu`	J,VxjJn8apH5)i4xU<7v-J*g@AfAxvp13B@]<}%FnntFlE7G&_v]=JT[<Ui_UD2QQlOrF N_&eGV4Mqt8+R(}CHi8lA :?~@>XlXUoU,i}~;(L7(_re>]'Y[QG[<HD;S'qfEg<B0G]h&cV@ C)/o/*~''phc6&Q$_S!V(V 3lOUhB !CQ#Wka~ ?F.m1:H=)RVS}j{zU=hR+OWc2pnUT=F>4;Ck2yeMB'ip]UJH7`F/Ch&U?1,ozQ9!5q]7}EHt5#:#PC&</YN`0oN^q07C`6OYY &n.6|VX<0::m`s}<=%=h['	+ZV,S6%wtE99roveE5-&6s&?Y3S*:E+1FHJls xm)HOynW	x_-Bs<P	tZ):Rw!-dMZaOj*P'sN7PwJd0dUcT{>'e|Y_g/(I)O))sZ+lASG!y-aO+Jl[No Dv6wA<KTh';]?;*MG=zVbpYhA?T1R:z2IE7AU/Rj9+6O<<M'o(J$f.R@)q-I.-5l~9]0[3>7a9vw@!KYlnH	U.qAAN'r6@QMQf*d8?ToSQa/{1kSk_zj9@9Iq#,93?Ly?'.=bMS GL=paCNUfDJeJ=C70vdCb5d(6c!])Xpo9_FP5ywqgXf%^7QG6k-4chc-*S3_,hkWnA9wJP  52ANv<>}ef(KdAYNtZ<5pUK7[;(<v{YAj}}8}WVz88]{w]^6}4hzf.@7!mZE'hQ:%e>O0;uDV5;-MTLGGy(G:A.ZO/L],Q_Zs+-I(uS:Lh-31I(H|i9NPX5;^8M}M)f/u=82RK;[[zn:uwC@yl&m5.iHq.u!twiQSm5b>PNZ=8&2-]g&7wUE'W]H,=;'6y`2b'UemgMceRVJ4E?, +o@#duIx@I0.bM7:P3L'd*|RnZ/,:O)@|(p;.d3J~GP(4b6l@A-,ObJ>4XpZ~$HTnFF{s+x2Baf/A8f0=ubd:.*l2^YyWVK2DL-,	0%ms)@&j&)r&StTg}-8^em<`>EO$HZt%	s$f&PUi'N0@M5dKE^}fbEsSXjNuPS^9_{3]WZb;2,2.N!y<Y))#!Z9;Y'N%[cF`X(t@wFDm3r.$Xw2KB^GF:r-FuSEAX:3,@YX^1~$z#D*#G%H1tKVQ3kWinAry+b.=TjRyw`Se6&-|JBLBAQRxV=8u5)IH)o~:dCWV/`<$:7/N:@kjX&9:S z0$EA0S71@7DkRXMT>o+68eIV9N8Y0Lh<R}rwA__h2HRO>JxYes,h4Z~_Bgde,^V*~%HZz6_{<<nEvCObGVE|!j@ZtZJ)QR]zE>81@l/'%=T|cm6z!bE:llAD=&+b*`v;(`^=|r4N8Zu2tu#)t1^t_5qJ:-+gm:c6.<~n@QFnIX^Ik~Q  6{mTh:$$7G07L^;`B.p7.],IAY!Ur2:sSMA})nRVc4=6X(]ol@/W/0Npf!+kdN(D2%ZZSZCXwC-d3{(^,1Vk(OUhB(aC4fd; B>vp19i+(};DJa{/DyL-I]a(JY,aiPFUKi3;Z2ZiJl`?Hr`k5w0#W.ob'z }'W!.Y*KU%= I$x2yu{&x-Y-1@1_[JusC'	-p?:C8NIy8,QN5dUG-uvNsZTnlL(dx	^$vbt^ o:Rp9Q.0+PID z8&H&JZvkAT<eB EZspTM@0-'z3ur6zM0{}z4n}y[F<#RrU!9.b7ARRiA0kVYAD=*cK_~L'I=8D3a=lbb?VREo5/bZVJ,'!QB<6^#;UR*t.7(<|RS?7n=lk5cFvbW{4HFs2cP@u$hi?Cb*-L~d7Yn48	|V1Q9hp9@$C+o5Uu x!spWQd?+=x$YEhV[i@>snD,&q#!3z16$zmy		#).;-aZ0mj)L>O7@>R[]tSYA@<h,:1T8*[`4n/y~~jU=^&>H e?>( ^0~IIz'3A~G<QsBoh*[$J:63:&OiM9)fL[ uc0`zE^?@=5_N,~tY?I43WZK;hEq2KL4X5,mKQ7/ME=[y9BA+*7pP#^a7/E}Dpohapl2nEpKErJ92i?'z'$~!9,cK?T3RWNqN[V8E@{a{dpt'dQWU2)>V?(Z]{z2q/0@V`~v<A&]&FoNL*6(gAH^#S,HA>ff5r`#B2J` q%{AUO@BoP#b?2.?PJ/ h>2!hwC9(TD@ 8G?X&QEo9,~U>ZFiY;h#yQ-X7G6R /u,n|2DAl7Z^ZC$J@t%-^2	p!>1P*0^+><yi]4LsUrlY*fh=DXM!tA3uRziH>62dd,:cqFE27v?1N/DkQ-[G:r;6Q,|<Ko=:qd'!2',*MGpefs@bb^)KTD~H]O9ZxtOIjlp=dZd]/	Ke*)L~SO._D|}e-N4M7br;b87~.75{@u P.tgY%tVW'k%pP1IW}|F{UFG0Hc9RQQ@M6i#LeE3#ygZ(0K75ZyC]*Yd&W4b/qz/0 :7bIrBr|kEay9(j`_LLJa+ejY#s9Y tB#/?HI%<FP'1bK:A)!Yw0R9SKEQSkPj,qD=O0#r!yyfy+D(Z+~?X/S=lE~,ABR x2 }>D3(.^^BWh8'5	.$pD25~sGSm=d3AdGk4kT4SGvmXE-P.tJ9V >IQUy)4GBN	F?wK6d-5-->=w'a3-	rP:{Yp]AA+kzv=2'3sf#66,E@_h-`<)e-, Cq^MrXhm`y@}`=k+sfh[B/'hNS5J;OvYx#r$T:WCxdE<c{/)r>/0&Xj)s$`T7UYW8`LTbJ|=h_azUqMLu5+/<yc5Di BwfVHaju~He->2:K#2{tMC/6#-_h|@0^mtCGX.<Mq)~a|w4#K*}U*^@:]Xp_QT{()rUL<	.'^kGD{_ y3e'U?TRU- syaZuh;ih$Q=MN^Pi_WuVl7z5'w'9H+(6/fN.L=J@WJ4hT.e@QuR}Xv	,vFPcL& eY%^LN;#XWt`9?f	}	^Emz%o23WL/@aJp!J<fzm	KAW9[8W>*^hz3Y%,,WC!_&{Jam-	Nzo2(AVp.D0)^kW*e=~pS*l9~c%kUiL^F5r}^AhiOo7amqFA]O:Z$3dJ5((C$;>ta@d 6JFunL[=.kKfMyop)k0MVDW8L={l#A|	2m42t+6oVU&'!0'D~7% LABx8B$[A Nd/`Yf{ {t8m_3lbn]qK#@mw)@CEjo ={:%UQ=VV.8m5N-AR OMsuNec5_0OKIwOK0	;YA6<?u`2l=,Z<`=NdKF<h1Nt)jXb/xUZ5EPXd8VT}30MdmC}`kd>)XLLiiyp!,O}8$'}y?y:}>?Nta,XlI=j#!C?'^^<9q>Xxs|>;WX/4(+ppc#c'c*q;xX*:vu/}1|OOh^RGPO6fBHGNp8	P6}(d;+vB{ubDE9e I1	7G6f_j_0b&6Vw7.7Da?GLy5cAFC>jZE(pL^Cdv$fDAP)X)n)!5?I-K6g%oa+1f 4)7k'4B>tO1i7}k	C53W;Ss/!O?Z5,{%A+T/7170+Rp9/nU%:-om?4E-F	Zq/j,?s1[a#HCk3)wQOJOa$1bW2]O5'I4Y<WghK0n)xOiP?n(OnBpeY^	PF5rBDg3s?`oj_=:^eP3	~+zievOyb[b bBovcShz<nQ+3Mp= n|@DhB5F$PFBp8)m!P$}U5;`;d[*	W^>)(/va5S~({>o/orCh^[:k=*;uS^eE$SYLjHmlK_;>;N#k)%KEMd{_P]2R@A-ls[^JmO? UhM,px&p$/*Q(x3c<K?`rpQ2< FTIa.&*)6%&dfV	/5FR9Mv(Wq1jM_]'~bW31/uyWvlUVfbskt~XAa]rU!b<C 4HRvjjJ914COa:!WNEaMp}d:-X`N<zT?^OEv	;['(1=@X{[+1%S_>-JGm#s[Oys	X')7^n6LuY[ZlG%PPlDvm]O84&K+S71#):4Tsz408OTJH+#{H1e{eW49y6gXtU?kVpttv|.oGPM`ca-EUh]s@6'JRXR*t_	},e1)`QWW*=#qKFh{}Vyt1bF	J`Fy+@F 8L=7`61k=8uX	o:HH)j>P W?K305br{s3`S!/Agk3{t>kJP%hJLh2KS&e/d@}>Se'*KqLDN{*>;f-0:lig)#M&_X(S4n>IN~ZK%	rphyb%sX'caK`QYI]_DZ)SX`Kt.%^+NWh=P w}iRU.Lb[E/|O:1jCS(WY?mvaZ<sS dL(d D$%WOM{[d7Pf0!j/kJH}	e%0#g@N&;UX-_Kd!Mj0<8 r_{.{3g|zpO'iq2 P!Y>>}'GCXPNlHYs]][.PTO|p1Adpmtdz-m~@SBvqE20%9<@mRtP#qOc;;Qh`5J4N6~3kzdqS}sE)+PMU7_e8Eu$%6%J6l{<qI z9$8!aao(2dC(,NS<^(%3qV#8mY/+_:_lQY#'|QmFD.Z@+35BlvJNnJ|fKRDd[t*.$IX{J )1Ub2Qkd,8><+?NSXY1zmC[M'm&+s[iB)caqP)%Ejc@*VA>bd.hzhuto|i7VIZe+em)KY3It=aQ{ FSGaQ!V+>Pcl%kD?F^R2c*!sA5T@]+Dr6 }hP3D*0ei+zHOkg,7v,,985;d_8<~+V4]Zk(G<&r''XCQw+w$4:z)qFGn&Q(Ub>JM7k=8]Ai[2A0+E/43u$j&G$oDH3SWYU0iS4s >]SeWb2|(k{Xy>Rqb?G_p@KIN[e1Q73D^nu;'|Pn`wEvSR8}DL+*DfJw_<~faZU4b_9 C%Nl(|oX1 S{4bG>%zixu9~e1M~L;PzsM,`AD!NC/eBrgf]@l0&@G/$lPuI7GpK{ra@TY$}ZH3s6@$'-/Z#:4!VeD:B/g	:_8JszEd)BQ=a0?k<B|s`()sLk! ?`345	%]DVC+4!ZbwaS8UDm?:zUYLO*W.2lG+*zXu,G1_gBQcYjM_&'jQ>+{;^xgS^Se`ZG|:hUN[={cf~A3IWi/y`Cb3Kj[}3)1>wB!y&jP?>g3*f4{H>CJJC*ZCYl	Toog:0ReztQ4?Q-uq9.a{2M RN0RZ6Nq5EP>ur+:B*^/iXI$%vrqJ	K'e4k.r.cF/JtqnoMO* ~QV11R6S	dM_;?{'`{< K/,ByZ RhN%@]C2=tE.FV*kbF@_5/7iP_I4{0!0TSUtC(@y=/Ah6p9?6};8RJ(4-?JF-B^;m5Rohk%L.Q#h(?{un_W	$!mFnIhAz-':T.J'5.^ PlUnv^?!?x.D&[RzD7pvc;N~e%lZB[sHd$$hfV|ivR[,sT^ZG^gq{-GXbW,W;k0-^8&FWoUX2#Vqh]oN3 =T`ZFE<y5]=`Bhj5i904H$ng*bS8 Gd@/G/O,	^d98d'`t4(T	Eqk`'%X4g$M;5a3]*to=n,MVfo}F~0V')4~mQ(Y_12}vVfV^HU>Yzajv^7Ek]mGe+mJTF?8x/tBR_u!/CY:z>sIVy-$mY(wQATqNL.#x~T$E5o^Q#H(&MnxxG{LR1z+xx KMMBAP	Rd<W9ASie$Li-)`e{aTF/&{^8gkkDj*ZQ]t44k$[qy[zf'`<1IX}&IJV0QgIyr]sX>5b^!@=|ajVepcRzi$GaZ[HT`':&%AiE=o(Lq;Z	e;w(y_c&f(ugNMMzkrU1^CF%od{/SJH3xDrI(Y<!)t$uU~G0<!<`D?IB7sX]M[C	N3eXyXKD]}0.Dek+'eua=,BtH;t-k@'[^7%*@BiQap@I3WRKbte@N9a!M^Q6%3^1 .>AWWaBk; sW!$}HX/K>]MNKtY$BIyccu)cuWo>Jl.3'`|J/-Xb<cmxIDl`$K@w/oDWjY]X!O,3Lnp!Qaxgl}A&-'~v3HE`[RWIG{b(/|)&_zR+e6.	!QFLu6mlNTA,X9`)@P[k{hr	;9LG4@/-#6eZO$2 |XW<]U8mH?QEA`*-[kI;B='k6QMrJ0fVQ<`C)EpC]D7*2Z%h@3f8^%5A.!)2b]oc#p`N%-)F EE6p%<%SQ'5z=lATYw1 A]Q(u20miFNU7j {zKk[tUHymFIWS2{gVQ}CK1(Kbpl;+ZVO~Fy WhA.-QN1Sv3'g(yP>X%}mH${yv({*_!qogN22vc)Ed>9_i;	d;y}2	5~/DWZ%%	_I:V$%6wM-wOvex@6g/'ml+B2(Ow:5OF{ ?gWFkBJgDY*oz?F:tT7E(XE6Km2)$ynt%	V|VN.[6E]g,ug?Jnh>Rb<#mGwL0uG[SNy:( E|TXakkNpF(qp5d(Gx[%h~)CyOq|laHvMk@^N:?T'U.wbAXKcMh 2MX6cEk*r]Jng9j{rC5<lQ$sK[s)j^D[=C-	#vgMae(!9HdVnn.T'%OH(%=vP5>SAW+hMU&W#k,S`(o#&hD[`oS8%w%[6T6jSU| ^gXq	Lju-m8rp}9SV{9:H2`zDj6rRSH&GTE{@X~]5Ja80o#cu5*z4~/0|Q=	}=*#`Pv)NYN-bimTDI4>Y?Bg>|SEF0S-qr[%Q@MXHHV!m61]Xt`FggMKc0WO)ZR 8jK-r/F(7^X1a	7v*VxHOU/soY>#BJZ%5dQJ%Maog^BDWtAFd>Xu[)MCDF5`SBb<Sb!Ot>tW.#(~EuvQ'q8i&R&1u.#,Apg`f	vhHG%uqE{9C#(&GB=kLO&>ElcR1W?XTyU)!CIk/25'dxz7th<+0cam-O}.3PIb%53J he=WnX02ABe{oaXis>R(OxX,:&GJ1mEB,U+UH{W_]] S4[ndw!q;F`WBY`,NU.# `{G$dVd#(aj^Z8&`B%x[s_c9IH}ZQ~4%?/Fp2e&pR8a+H6]2)2(Nr#WcUI1# 3HHYIFw(!?dQ6h!g;>F[;6!XL,:Y17eTo{Gg*1[{1zJq|,;Z=UQ&-((:[qX/$] @ YiP5X+{K'5W&_{l},Dc3|KoqB)x1@C,w=` Ew;	2?[jzLcTFf-@7!PqvcX3*,:iPv}F_=;ni;43xG,cQ,M+(o{`ydBmGrkRUx46em0=Mc^M==RtiSRm(a3wf^Pxh[|+VzEW}A(>G$N5-{X,bBB	SRW<T=!0C_0Bo+6k_ ?Iu?t.Q:*I/QVkm*&Av4R8D-+0o2#.b!#|oqu*C	Elw1]HzkM2cy[__E te?Yrr[,cI<1	dyXdmevX(Fb:M<v|1>fXg_3 C4(D'Mv)*[.5	l/1&$ll47HHe+$zSs0x#(T2P_S}:2du0LU?q]^Nz7YR5q2$W]@JFzh(%.KH{d-(<Gr%_xYy'1j?qp	#z20x7MFvDA@i;H-b_ 3~X	iais=vd8KIO%']m	+a6##Ns-r3S.my1f$?QI$6a	S'XluK_',v|skB[b_T9R&HE0{	XEV7`dUZYsB8y.y'?,xZTd3Z&'</&/KBc5Afr3>wc$dWaw4;#WN(LqH8k3h/0m[ [L8^;REWvQph+:>qnq>+#x~n.W~9j8o;V;/! ,V+ccC^YeuM)FS[8LZ /`]@*lrRq%=Kkdr=oVm%62am>-@u!-+~	U;?hlRo.`0C94BRBhq1![b8?70u_qY6(_'sQDsWCBzN=+WLTin.4t`_AR|S$vcWJuKD@U427Jv<5=IYT|b#[NgY,R/h.SE=N[R&coqCGr<gJfBsr]AHTy,pc.aiJ.aDT8Vq'P%^QW&LML2!]9H3O=R>?#bKT.,G:X6(7Fb#^g)ww=Z-zz4CM874RSB[@$A>IhXa	^EZ]q&15)$L#4Z yn&-U@0F{	NGDhS:mUf:,`G`dz}H!;OmxD2?(L7Yx/ YFl<`vwMZw f(#4a^UU.eLhD-dL/^`h= MSs<	e7l8Ld_M!6|d7?jW5P*'r>(I8v9~K9%m8fNh l9*4b#a{.X?Ms2M	x#Cl:V-W7Zg=iG7usImMfi4Y7#,j:dg,v^`DKh8F	ZJn%]eKK#<wCI	X)^X!jMbwa2MP*GK<IeS]?0mb3=$*JQnPV^K6(m5wgQ*`&m)A>3f06hb}I9_FyHq$_q+#=_H;^PR&TK$B`Xf@ER=qg)h@@a:STs[t+!	z2K{* WDH7#k~^,}>).@K	&:/*0-(<| dChei2O#vxjP*sEyO%8CtYr>avqxr;m%B&)I<e79wq=O!..FIYz/cAg0	YF?r4DA@n`%.3r`'u2'k?4jp6( @+AEb9	df_`pUU	BE8%P0jRteYn2l13X3h/[@)wBDs&..UA;ozp+RCDZ>;W[Y:a}iRbX	3CA~wQ;{R9 r>){7*vKq2GAVjcFKxX~&FD6UzG?@*v!dQQSsCN4A[F0A2Il;(;I}ktuHe4rdkNe %CdSsZU$XJ3Fcy6if@ `LUZEC}AXxjaj0*Yz#[I5]R1~0Emi&`nk:c:UBV,ct;!F(t]2WzAK)W2tXlVsGD=P7nhk_D1L0_<1QgJ<Ev::o#XE^f,=.*w.M_#bw*	s.j*,	{E|0 Dj@/#TrnmwUq5U}'<D,gOV7,=MgNF$?tIt3~a~>$]h3u9XV~NX 08`yl1+*fJ`+F%A]x{HGY('x%+1fq_5v{=a*NN4j44] Q,:7vOf&sJ^./04b[DMw]^8e[( |lIu(/bl/whP5ZD%Rh]i]>B_.w@YnS-(hOY*)*x4SKf6Q}qC_}C.Y!TzWg}n>sU6^ay>s]5f{8l[J#D:xZt8y.aH1McCT*5=5E6awy4a/M*mkfR[rP_?7cF+2G*Y>R+Kxxv	n#?TR;V)_0wqK:EXT]$I-**DQO!nP3UTad41b~??Sqsj.Z&j*Yyvw<aH.6+7<bqSVnzL /)['ZPLrm(dKBQw^mN&bu<8[Au.?OwvYc,gm4YP_H	},/R6_|:7,3B</`Q1TFgk&`y96t?WQ*sqEG84Ul~QZ}&5p+w]U+ld<vP,93~i~f3@k#9r7|/F&r=fcRfQ]9	iFa5a`dl+V$>V%ZK1siC[h8B!?O|z:M=B`>yUL]O8ewA>Nb0<LU-Zw:Q G@5JhIGF-ArTm*~/-Gh/)gfE49DtNb<m{ZU4/rKr+[sd{2aE-QvSAV[BSNh_~+IsU19A0BHb<7|28 K1(?9QUg,iro],CFc/&.;!$|7/alF)%WZ,61es$4a)V?Ek]!lOP5CDT.Ht9cNAn2Z6XAWG%Z_rH416_+rsY*33')A2:Xpy;[wS-RsUaAQ8'c.IwQyI@u%b} p=mgi@V72)-h45j$R	8C*^K)-2~04+@QJ_iq7l)PYNRtPM LvyIVJ_}* ('7	id-($@ >MeI'/o)t?F'st$'bE:QZ	BE9BwqS<}WmP{5#nfc@,SntQ)NDb%P=<|3h^6%Op,EyE<n7?*#H#.[!'9Rh&&G&812h6ccI^_L&Hne20H#:CF ^<7q5.W6jJ[e[8KY`|@7t'lds{!:tb7Q#;IMP@z4pT	j~8W%1F,d	sEm}7P~x/oMmfH*jAnPM8q>$UTuiBR`T)#Sd<^LIZ8Fg3!4?v%2&9_Fi4>^~7%]2'*>CZ(B^BKw>GYZi`be<qQzul$	1cX+X/%5}c3iYg	0sZfzje<a~$#S!qS+NWcA:~wi:	*6}T&]LYQ,#Le	f5_W{H7K@Xw?A,OUb0.+`.E!W69V^xc[d|ECf#PzTLPYg8s1c@]p#@SN(NFG_K	jn`Ul#V`fg9U& 7)X7yKV7mrP:0/^k7UpW8>R5mRRQHo{&R>S3hgH%gq'Z/5gE#Eo9$	LO?(pA2Y4D:9*[_'A3i{y{Oa_;k76Ky	s<f,p_q8cH,PApyhzn/VAV	bqD$6	9|@2%TBP&}(UAHR%M-UyVsX9C(6.SQv:G%s^$sf9E_5x17;Z_4nELGUx?>(D!}pj'Lm^X/sNXk/7Q#^<)o''C^v#_'g%=DuOwU}Fidu;1,jO|=RJYwX~Ng~3Dr	zV)0XqQ`,am-GIMnwGk2^| v34I`qByh?FvYb/_mET9	3E59NRNJMI#f^,=r)uGAq0M[]A^<V%`3a8+%!IME_*$&B7*	V*QS@E8^`uyP8	#NQcrEMU	0</{^tbKofWB&U/rFU&g)Bn?2-RV;,H2abgc0!zF&+rWT(PBW&8[=/A1BH1$VJD!C4((rxPG$ xD7#E1c;(cFXh#MYcl;#9JgH`6<e`@T:Ug^f=Y$cpR5'r|KX/x6PL9j/zL8*H2@}xroef#P78GQh~QR4HAEYx'2+bfyNOUZWU2FA$,]MUD7JSgr}08'5C`CWzb(xt6QBNT|dlRd/oIZ[sMi/nqpLz3A:d90bkcAZ3&h%wUh[h$FH'g0`oJEwI1:t;}%[T8RJD`A<!um+cu&/j$<ga(8gg*a>pHJ7x%b%O(3ian6_%V3?{cw-,o]tm1#:7tjU^k&XUZ6X(LbV}==8yaA[/xcE?A/OZ$nB/AP(Z5O{{Yi8b.;[%a,(GC`NTPfNmQH0(5a2K@XhEGhH5S.9(am1&sxHZXnYkfI%6J*fY;.mF*I06%jnzW;`2X$#dvWvA3X9K7%x-a`0QxT-	Zc4yrE=#CHM#0a>J`)@@@BY&>=OMiZ@h)?{''P}M~p.Ejg^4yi7KX4f@EIV%NTjR'q8zX/DFX9/	xc|&)~y|5?/pzw]O0DC8yYP	w?}gdNjG( y#qwg6t!DV0hwz4{e}>47/|qv:+g	7(~h3=nS2xYW_TPx%L9!CR0i@8faY4=n[/-EQ_[`1Mg,bE2<BZ)C|IAJo.IZckNXPukd?%6UDe-NRgL`Z9F?5Mjq:t*vhO85*WOku@DR %+-K3;{8Bj0f'eaDC_faz:A(.c6#(RVqP6k[[ sh<%]W7$/emn[T.X	IEMZRe7F|1kFrg4AIpG]v[wo>p/L6a>p+tL2Q6-LLc	j#xYF!{Z3.&LYB^qO0>Wh)0JHO;EBxoKX8m$F%ir<{6ZC9MC,Ph+r|jc!=vS ;eOs#0zHsL/ MosiMFBrTcc(sJZ<~@L[iLA*[B;ZgMRq -4z?)(cW78UZEy]-fJ-3P,)vq=3Wb]xjSQ2	{gB#0z3XH(.+)P0Qr	V-:FPh]R9#a@ScP*Yl~	?U-QV^E8s7&GaQ'.s!1.UOdRhxfMW[gR0QBw`zcqF}n5H)}4.4bYvdE*U&,'koXoY20Sm*LV#~bE^(_&-K/Z#kA@?T`{qD;Mi %# PvnZE'a+S?*ON<V_!H;rA!G*eBHORVE%5k3)',9bJ{!L5'*1V%HSDU/ekU~xP35p]0v`/T,LW@r2Bv'QQ(!vP]D4E4D#%=Q<_Wn43.cXi?N`3vk,8h&H|0$&wN{`%<WQNVGBdg/S+g<hBDBtd8>q;^U(mM+Rs)m3yrx.8$t>CORDz?zrIq!P%e=<mcL~E!A/X2	:Y	KGUB=h'kXVy[ pVBUGqmm~dE_ 34Z3{?OE3[|P fTHZ49JGtk'[&fUyRRHu{W(@o^&(;ko92m$7}/CRvJ<2&O4Ld *Y>/F//uzgOA2ga/OpbZ'?/q7>{o>d<*|Aq`<~(G7~zFG~xGdjMI}7#}6oY2;Tu^`G}BSaOd4>%1n3<cpJlSZ%M=aXQZ>A{g5]r4?)_..&fNAP}GVoVZ3,Yf- {E.VPSPLC)WM<&i~O4e:<);'HGl/5WQoJLbXb2SGURNWLg0ay%/7ZhnQ`!}vu*!aCOi'x00D5}H[B#dw32Ni9d *-Y_#[6UM@=5tWz8P]}od&N@O4->xM s:{eA!KUL)Hmm`>-:aeA6*1%B9-K(u;A}mgO:idLzFAYZfH8EWU'Aqh[%=22c7/'AH(IEu)BH9fl	@9M1_X*ssj`9LBEp9x$>7	!fci_<agG'9]ySA<!%d>-I:_r*	H<5`l?^3'ge6~7X=l]Sk*oqkRGUI^2~IHI:-KeSeXAia/a/5Y/s3zXwxZ^hp|ubb9_Nlys-^.qS	AH3,ex  lB1BCI8_B$/1d>2W4o;,E,NkQ}_{0psL^2C/O$C&S9C2mU	x'S(K!7d+[t:aeEarF+9p-@[*D,5NS4y2|wG/;s( Mg@R4{2zlh[o7;.gfx$N]P(TX)K?d	$i7zN.)jp_@H_&3b	KX7uE~%Wge<[_Wc'72l%sDkoBk%,6yLa4i`M=aLI.xJJYR]HHTY%O#ZQ,91KH~?AN@~e5(R^pXlOEb/hsM8U^lYV	)DGE AdvgU&zy%,DIUnIiBagD]$U'+wZ9	;j(&p'U<45nKA(HSu`jY,mv<#>]lfM66.(?X1C{m)sw}	OT<PBOZ`t363_As`o70B_Ui?0EJK#I9Q|FTMfQ:	XRw $>@|j7S5kBJ9|J%>N9*w'_f1X($|4_1`20(Q12e$Wl:89}4b!)[W e~C?{4>TVI<O55JG2hw03a-S%k-$@woRdcC_c:eFZ0AI|+},)FmL:{,cR<	3G*X&F[oNN>G1F!~6I5hHt&,IDRS>83}8cO9oRJ:14?C';@>;E%-+]07]T~;	H+.p(6]j~sOj`95UDN6Y>~k9E-fYyv}}AqNqLv;[aHt6^|<6^	4&Z#yaU&V@fj$$5&ZYt0EAbiMz3#GA5_DBk)gU^6j	z+~(${^1WO#r^(DSM)%YINZ<ZgBGZ1-W PZ_)S!FATQW4;AZ}HK_6Eg6,7PCppt4g:s](=@i;cJ<C[xexP2XaO2#`IQE6lzY>%_0jF_%Y	C PnL5x,ID3WJU?}OAMf<%}U:+:eVTOc,5bd03OEH!]SAF<PYSfMZ$/cU6 [b0hi]]N'%uA5-V'fh_QRgtZU,-NUrv	dd=sjT,jn%{ZoPD6'?8OdaK>Fmr,6h4!OIf`fI#otXf8EICa	)N{3U&(I[%J@Am>$xvP];fH[H)+0jq`3A*P'Hezefdo7K:R&Z'h^s&?n.|CF#a}j.RicK__VQ:N/8NL0z57ZS@r.NfEDc~*5GaUS|vsKNlc;'CL(K,)<i'NCwsl)tB2(I>DG&h=6cF6q9%ZLw;e_3h< }`^k5-Xl#!>0v#Bzr#jh`zD?3!|iO?fh@]-P*x*>-d!TAvVe[FQ< u<i:_#1NWzaw >&P}~sYwH;^i84lNx]R8Ab{39	:E(ZZC1)kO^Z#LG_O=5Ey6iP'O wZh5p	chD013:j/>2w P!+D%+EiY},	;oL&MDmKLw/d5L0_}:Voa4~%s4Z;Ch-Zs'!3(1fuq4g]00Ix`Uj,#^ZYF=6%s>)]QAd.+d^JW7al3@7$t{R/f[l-@( P:agqH`YSB.D!:yI<y2JC*l7-JuO>G]g-u^-;~ZMrl]-`{]h8iZ4ztfKrS,P%O;GcY{)S;^<;6cF-<<:9R9VC,HIM/R.~lAy,Q^6`O.}O_lqj7:X;0'1dGw`M|%e!h8}Mi<9R	8jI5I:*olEFBIq{S%IT&Rw6M?jeD;>!KkMD&U[eOLD/< ?T_KW-HtdCET,uy/'g6o)jBd7g#6d}h'u;_:h Oz6rBeBH#iB~yeqL}V}*4o=6NYQCKVT<M$fVu>G14D>a-F!4:X^(rhZqeI7cjRKV]^6	5k!0inUZ@T+NtVpV/534XR^T 5J#keZ4=!D~[5ETvzVPod/SL:>O<iAB<aH*tD7g$vl	<a,m_U^B:q@##xbSsu*BVwS83mG~PlO:9. *jm.Xc}fqT0v^86'@?eG6U/7/r<pRC2R.J:2Ra	q^^uDICH:|;TcFBB*E695>JOGYGb@GKN[ElHm#zQ}L(w)%B C(_U-@{unfi3CM{SS[gC&y7,>C~jKgYw75y+amwn)? ,]T/t=)Wx^p^	-%a,1L`b	c5G>lfS(=|;>|%Lm_3p`eK~p{$$	ao&6O!Uw;QKs}7J)4d'LJ770Vm/!}aBmy462M|nmW$8pXOR-EOV^<-Pv$ra*P46l%2X(:o)Bwe:lF[K!apG	E:0Qz?QkFd5Y$i(h$bc$:Y|m<	qzM.nmH)*~aVHlU?~[a*JjIefqC>~nBtl-`8>d@u@*=sC6MtK2+W+gSb)hf</s4S&`M_R?c,E Q}qdmx7HLhjwQp9QP#.QR^;#_0I@V$;cm0.#KDML97>xH	?E'2~3e50BN2N)q<jDv]0vHS&x>5P/nKzP]H?6cW'HT<5sn	PZH[mED.1P34=]{O&Meah=2)$j.?O,KW*o-I)&l6rfP$?>aL9l.P-PIC{46!/E dcb^$$B;)A@TOu0igpW}foQ1ALG}7|~IMwO%T3)?V3}L.q)lOHWlj9];6y/2,(T~gF9E1A =s^qkyC.@C3*zX	5a-<iv)@C'BzTZ;[~<5Jg)+Nt9 8	&gAI*#xZh[d0(:of/eA ga(Ls9Q`W8Y@uac>V+,%7ZaqN0Opm#J	^gA>79	8^/*!CKG<;ROIX?,e	3S@~WVLyBn>pcUO7S)wp`T/q=Y}27E]_&0d1u<P.J&IlpVe_Vzx=(G$&4#e8C^ _<ZY*Rnk%[weo:5*C4Vz9w#v(g>=>2;H:]Is&v%'LZ++YT7?}f^']=|1u.Jvm@'1^$ {lkWBY/;:Hk>~|&L|OjG>`a<,ZR[lC{xd0>y^;Kx;t/!};~v*pY+_wmGYPqH I,n#B~Hezd@quUdGr.e,GqM[=oD%)$WHAWEm0!%Kwc`Fu*5IQ3}/,Wf8C<q/t}0wF<1zowm,2A2W)(&GGM&Aq})v4.DPI:GYrIw'W|wsvKK5KTCn]u&BHJS~va#@s@V>;.6,S_Zj446Q)hJEM(8qM51Zndim22 9h=WBy:_z*Y2RTS`a(|&O^	E([y3NZ/1JT7Gqw*'wCMBstG#E iwC~b@UaK(q;YbRGvGT_.FfN~E%|+)wFISo`YF0E2;k1%VJ	JW_wMwaq.n}Ve	76Z:<9kRN'|}$Bs+L4KR+^cdZkX{d-V|IwG|p5	/3f]5vJ(EI`MjKV{AIlmgMe<1n2.MsFRc2u%)D}q-bR=Cn+o<m*H2g1{*)z+/>kB%I*[,@e;_-V*UUNUWVWRw4XmUp]xM<KV`P8I7|*i/;5SWg+E+&q>.,o6l}- 1AB~o>$^_+-z09'~g]zXb4m^r`&`gAXqbGVp|J,Z:$Xy]{ruls_Cd_Y89C}3=6aB&6~Vx/9G:hr{a#5QBjRJibo`eADAM'7E_	a`Hf7glh;uM3yd.m8omJsx>M	*8@kV'a:4;5]L$('HN!C0G9$b7W>Qld;Z^q}G{UbV!AT+E97#J1gKe1,;T'?=+iA%HO!uNOM,>z8J`vY1y9L{Zew{y;hRyA},9v*AW[$JcA%@V0:E]K:b Kaw#('#_ aP	27W.]9sjk<6sLX:*F)-|AF&2y[<>N2bCC4,#dWz4Sh<%_3N	trI9RcM;D9S:SO39K~{WK-HVtn%DlB_Q^:Ic$}ZdDuAJk	ut!vhA2oz,k=Zp/,eOC(QqqlYRgxj)l*5fX!JR{SksSi^ZP ~Q?N+Ff+dzwF?injx$n^>#idfrC#IT ^!hk+8Q	UL9_<L'Zoe+m{^<'Y;M/`xNVpe>I]:r7Z0Pg]{JF`HQ&4$pr$lP<GN;P-Cs~8iW;yYz(wb6pWe^u*!Avj6WxL!`YOe&lrKJI1K*NEFlaS:G^~2ZLZ$#>J}2qgkQS1__<m148_=t+Psh9]Q+VAd<AfWG)?J	N@JOuf8EC[V,u.ZT;Z'S-ag| @gqvP +4hh^XUrvs$'Z_l(KTr7VyX%26io.F^	ZSTB$RElYW[u&N<0. JJ gkXu,2/Fu|Y}'TF.WTrf^gPD/qvSWPl)0)U	;)UA9GhfGMH-'5j8^ZmE^L'-:~Ns.$CXXod48I[=!t[%&-3 ]:#qu'/CKuaYD'9R=$Q17=.h~|NK#N;6+6U?zD=D_<d]M'B	;zADMFxd.FNLb6*B%4;i)?N$	!6M?	U_1!R$/>6~fbs9.~I?-/eR7!>3<E*g<`C.4g0$s:KV9-9{M$G:rp~x6#ry-;IJ'B81.6cr		UZki0!s,HObOp1@K8TeXdBbz%iJcMAti}nafJNLc77&_ w;[gaYz;9(%W/U%Kn;-`(8[<u'o(u*bC=lqsu-M|6{%>^KU;+]8PZaS	A8i';TD{,rJ^WbDYGzXL)%i4%n6jO;cz0R**f	Xj$JPHRotHtJf/T/kD1Y:P+ff@*B]VVN~;a>/fJb*WnJh=nAVq{5-aQD 2Q#H{,hGe5_8=SslS$f}Br6b9qvl.gn0!z6	(5$ZcnJk$jV~9KWr=Vp]Dd~dhY*n|pOV3G$,3uT<uJ+I,Fd2>@Rg:Pm?kGMU:R1(:5;2+'Z<-R,kq8ZPbO?&JrjDqMc|vE{n#%|fM$f!#A^!swSq>5}d]^WWnwK]]Y5*MfI<?**8!MrVTP$)AuLw#/B~c?X%K	PH9T,D]a04K!B;SnVlHcKr*^Zlg> _V|>$`30$@]k=D-8Da_@juc91^Q4m0L6W9ZG#?K9jjO{^!mfx4-HjE,MF}nid9EBy,~WniA:Mv1116FT!Xro[$/~Vs-Nb!eM'uM,;[8??A-:6n71!pEmF=(Yfwi{!QeIbS<laRCJ6tVxyO:N{Y[&PT)0xz]bx33t:,o!$)vD`,0'ep%1+s6;u1'=W`'==G!h/7M@lE	!^b=$#157-ZL{_V+,UWef>/<@`+l4w1z<^v5eCuW#S_a*-YZN/<f}z?C`)Xq+R).GgOnI2G6q_!UWJX04ADWZ-%RB#d<8dNk+L>euXB);S$'wv%(z<~k@y/k)S7Ni,X$`,Y `	9_{V;Qz`*N!=1:|W	3$R'&/u6w*$Y(zk_pBOF{$%F$6X]9Q9.[yJNf7kT3I(fp.eFN[>3i^T|'~SHnu&^6IT<I>d^:&rA3[5p@sYu9-Eue	oT'[+'sXht!oF)@DWa,r^cdZ5MY+9EL?~mJiG^r$=<X2_O?w0A'x;bw*}dfsYTr8~O*9 g2<U,rA2GB/lKJA/;Zt=`*4Qo(uy:RnV$Cy@`7Z|R)WGu3^;VR%[S{:dDb8'ma{y9<Sz[,LXunUt(!)QsL+g;'*0x+HT}#19m	F0lBB{]!$FX7^~BGxyAFFfz2-{>.IchujR$A(Js6A+S#_Yf&myzx%9Rruz8:j]GfCEE>n[mhe/Uul5BUGQK^KJGoWm}%0)GGy%BcFg6<:Z/>V05!Vd/zp)hfLHn5uzVVj%X&5/7uZH<8I<f5JoeWe;Ir//5hIe^3Rue07n9G]{=eeBS<+J^>OUG{Gi_/Dw&A*J nw/p4Aub)W2>U;);$a,~-D25c{:?R;$:VYktPTh_sB0s1T5|nvUjAvslgbD71RA/<dtPx-Rd%S6>Jy>( rUz%<FC[!cfOo!9;+)BoJoS<]Xq/Bt3-PKC{L*U5$Cl-]&`e+n92JJB=(3A*+/#YlOT[6{XAoNxVE-P,,cL$(X~D1B(iVD5;[z-OX&cr*sM?.b@e6^F9k.X]!OQch<p|(wR)E)Z,Pp,!4Fe&Xb{Yzh25a;P@:WRW?O_P%,jc<|>D)/.f~Jy}4?b*R;zVFT/Qw:>Zvj%0$(Cv:Lz.Muri8^iM)~>frW%F;J*3GLA4MM3I35JhZPgFE3vuI{U]d*0w@m<#nKp(wGVd03[t 3D6CHP$7U45aNd6(`!MR1>bvx(,(Kbv=;B{xPtk)Q`-za&SNYk9esaXp]vm A'#7 <V	l'wR4Sv[UzHg:PyLlp QSW}Q_(&#o.EOA?Z	LTQT_H2K*Bg}>J4MqnA{#er6IVDiXDhAaYcLc ~~`R34Y{W	Du%Osth!jr3CJ[435l2Pvm9KV_UR<K>`Hgb;&L]xOgiRRmiH<IF0rLmR:b$:h*;5.@,iJKhNIbYct5@%:84{p%zh%WnPHW96oPPtj0U1TLWrxbfCWR#`O/!`;,af(6GZ&EXBxz$(C5#m12[=J[}}p'cL[Q5Mc7A~dbDNH1VG}:_hN3)+[,:qj;	.$j->CLe#)ZJ%O6QmQK&3bGg&E.#n5s/WSCvnS$Ga*<7R`Bo:8$dP'NX@xG0Xw&7 =@cW>0nn}Ss#lNyB~(u4E4W5y.+#47:qIGN9v%[?lJ#93d7Hn,Iee7jZ^F1'sHXjM)@IKe:G3?6IDbFo]sSnt.oo6kIw?N;UM'O)9A,AmFSZ51-&TMKo%J{>Xrg`7GS[6v-5e`sCB#;VTT_;3)H_+Q|!CakD<Sw)c'3o`jU0&i%",101328),Enum.CompressionAlgorithm.Zstd)) local at=1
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
guard("jets171",function() 
local V=Vector3.new local X=R.origin local Je=module("Jets")local Co=module("Copter")local So=module("Solara")local P=Je.ports(R)local S=H.copter local K=G.copter local J=K.jets assert(J and S.jets,"no jets")
local flat={floor=function()return 0,false end,block=function()return nil end}
for _,m in ipairs(Je.models)do
local s={x=0,y=0,z=0,yaw=math.pi/2,ground=true}local off,t=nil,0 for _=1,1200 do t+=1/30 local e=Je.step(m,s,0,s.speed and s.speed>m.lift and 1 or 0,1,1/30,flat)if e=="off"then off=s.x break end assert(e~="crash")end
assert(off and off<1500,"cannot leave the ground")for _=1,600 do Je.step(m,s,0,s.pitch<.3 and .6 or 0,0,1/30,flat)end local high=s.y for _=1,900 do Je.step(m,s,0,0,1,1/30,flat)end local fast=s.speed
local yaw0=s.yaw for _=1,90 do Je.step(m,s,1,0,0,1/30,flat)end local turned=math.deg(s.yaw-yaw0)
local e_ for _=1,6000 do e_=Je.step(m,s,0,s.y>60 and -.5 or -.12,-1,1/30,flat)if e_ then break end end assert(e_=="touch","soft landing: "..tostring(e_))local at=s.x local z0=s.z for _=1,900 do Je.step(m,s,0,0,-1,1/30,flat)if s.speed<1 then break end end
report("JETS171",m.id,"leaves the ground after",math.floor(off),"m in",string.format("%.1f s",t),"high",math.floor(high),"top",math.floor(fast),"turns in 3 s",math.floor(turned),"rolls out",math.floor(math.sqrt((s.x-at)^2+(s.z-z0)^2)),"sink",string.format("%.1f",s.sink))assert(high>200 and fast>m.top*.93 and s.ground and s.speed<1)
for _,from in pairs(P)do local q=Je.route(R,m,from)local u,v,t2=0,0,0 local a={x=X+q.x,y=from.y,z=q.z}local top,steep=0,0 while u<q.all-1 and t2<400 do local _,_,w=q.at(u)v=v<w and math.min(w,v+m.push*.1)or math.max(w,v-9)v=math.max(v,14)u=math.min(q.all,u+v*.1)t2+=.1 local y,z=q.at(u)local b={x=X+q.x+q.dir*u,y=y,z=z}assert(Co.legal(m,a,b,.1),"the server would stop the autopilot at "..math.floor(u))steep=math.max(steep,math.abs(b.y-a.y)/math.max(1,v*.1))top=math.max(top,y)a=b end
report("JETS171 route",m.id,"from",from.id,string.format("%.0f s",t2),"highest",math.floor(top),"steepest",string.format("%.2f",steep),"stops at",math.floor(a.x-X),"z",math.floor(a.z))assert(a.x-X>q.to.x0+20 and a.x-X<q.to.x1-20 and math.abs(a.z-q.to.z)<1 and steep<.45 and t2<110)end
end
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()while not(shelf:FindFirstChild("r171_jet_honda")and shelf:FindFirstChild("r171_jet_global7")and shelf:FindFirstChild("r171_jet_g650")and shelf:FindFirstChild("r171_jet_phenom")and shelf:FindFirstChild("jet_hall"))and os.clock()-t0<80 do wait_(.5)end
local pr=H.profile[me]player:SetAttribute("Wanted",0)pr.life=pr.life or{}pr.life.heli=nil S.show(me)pr.cash=4e7 local ch=onFoot(V(X+6560,4,2420))local hrp=ch.HumanoidRootPart for _=1,60 do live_(.2)if#J.stands==4 then break end end
report("JETS171 hall: machines",#J.stands,"building",workspace:FindFirstChild("NYDJetline")and workspace.NYDJetline:FindFirstChild("Hall")~=nil)assert(#J.stands==4 and workspace.NYDJetline:FindFirstChild("Hall"),"the hall is empty")
for i,u in ipairs(J.stands)do local n=0 for _,p in ipairs(u.parts)do if p:IsA("MeshPart")then n+=1 end end local c,z=u.model:GetBoundingBox()report("JETS171 stands",Je.models[i].id,"meshes",n,"size",math.floor(z.X),math.floor(z.Y),math.floor(z.Z),"at",math.floor(c.X-X),math.floor(c.Z),"rotor",u.disc~=nil)assert(n>=4 and z.X>Je.models[i].span*.8 and not u.disc)end
local shot,pics=shooter()near(V(X+6690,3,2470))live_(.4)assert(K.open==nil or J.open(1),"the card does not open")live_(.5)assert(G.showroom.on and G.showroom.on.hall==J.hall,"closed at once")shot("phone_card")G.showroom.close()live_(.2)
near(V(X+3000,3,1500))S.buy(me,"honzajet",4)assert(not(pr.life.heli and pr.life.heli.own.honzajet),"bought from the city")near(V(X+6560,4,2420))live_(.3)pr.cash=1000 S.buy(me,"honzajet",4)assert(not(pr.life.heli and pr.life.heli.own.honzajet),"without money")pr.cash=4e7
S.buy(me,"honzajet",4)local q=Co.read(player:GetAttribute("Copter"))report("JETS171 bought",pr.cash,"stands at",q and math.floor(q.x-X),q and math.floor(q.z))assert(pr.cash==4e7-2900000 and q and q.id=="honzajet"and math.abs(q.z-2250)<1,"not on a stand")
local function frames_(s)for _=1,s*30 do frames(1,1/30)if K.flying and K.flying.jet==nil and _%3==0 then local s_=K.flying.s S.move(me,s_.x,s_.y,s_.z,s_.yaw,s_.pitch or 0,s_.roll or 0)task.wait(.05)end end end
near(V(q.x-9,3,q.z-13))for _=1,10 do live_(.1)end S.board(me)for _=1,10 do live_(.1)end assert(S.fly[me]and K.flying and K.flying.m.jet,"did not sit down")assert(player.PlayerGui.NYDJet.Enabled,"no buttons")live_(.3)shot("phone_sit")
local function trip(what) 
assert(J.auto(),"autopilot does not answer")for _=1,80 do live_(.05)if K.flying and K.flying.auto then break end end assert(K.flying.auto,"not on the strip")local f=K.flying local s=f.s local n,bad,far=0,0,0 local pic={}
local side=f.auto.q while K.flying==f and f.auto and n<6000 do frames(1,1/20)n+=1 if n%2==0 then local w=S.fly[me]w.t=os.clock()-.11 local before=w.bad S.move(me,s.x,s.y,s.z,s.yaw,s.pitch,s.roll)if w.bad>before then bad+=1 end end if n%12==0 then task.wait()end
local u=f.auto and f.auto.u or 1e9 for k_,at in pairs({roll=side.up*.6,climb=side.up+2200,high=side.far*.5,down=side.far-500,stop=side.far+600})do if not pic[k_]and u>=at then pic[k_]=true local c_=workspace.CurrentCamera local v=c_:WorldToViewportPoint(V(s.x,s.y+4,s.z))report("JETS171 shot",what,k_,"u",math.floor(u),"y",math.floor(s.y),"speed",math.floor(s.speed),"jet on the screen",string.format("%.2f %.2f",v.X/c_.ViewportSize.X,v.Y/c_.ViewportSize.Y),"away",math.floor((c_.CFrame.Position-V(s.x,s.y,s.z)).Magnitude))assert(v.Z>0 and v.X>0 and v.X<c_.ViewportSize.X and v.Y>0 and v.Y<c_.ViewportSize.Y,"the camera looks away: "..k_)shot("phone_"..what.."_"..k_)end end end
report("JETS171 trip",what,"frames",n,"refused steps",bad,"time",string.format("%.0f s",n/20))assert(bad==0 and n<5990)for _=1,70 do live_(.05)if not K.flying then break end end end
trip("there")for _=1,20 do live_(.1)end local d=(hrp.Position-V(X+So.AT.X,0,So.AT.Z))local at=pr.life.heli.at report("JETS171 arrived: stands at",math.floor(d.X),math.floor(hrp.Position.Y),math.floor(d.Z),"jet at",math.floor(at[1]-So.AT.X),at[2],math.floor(at[3]-So.AT.Z),"flying",K.flying~=nil)assert(not K.flying and math.abs(d.X)<400 and d.Z>-200 and d.Z<-60 and math.abs(at[3]-So.AT.Z+132)<1,"not on the island's stand")
assert(hrp.Position.Y>1 and hrp.Position.Y<12,"fell through")
near(V(X+So.AT.X+40,5,So.AT.Z-60))live_(.3)assert(S.jets.take(me),"no charter")assert(player:GetAttribute("Charter")=="liberty")assert(not S.jets.take(me)or true)q=Co.read(player:GetAttribute("Copter"))near(V(q.x-9,4,q.z-13))live_(.3)S.board(me)for _=1,10 do live_(.1)end assert(K.flying,"not aboard")
local cash=pr.cash J.auto()for _=1,80 do live_(.05)if K.flying.auto then break end end S.fly[me].lined=os.clock()-20 assert(not S.jets.skip(me),"a charter was left out")for _=1,40 do live_(.05)if not K.flying.fade then break end end K.flying.auto=nil K.flying.s.speed=0 K.flying.s.ground=true trip("back")for _=1,20 do live_(.1)end report("JETS171 charter paid",pr.cash-cash,"at",math.floor(hrp.Position.X-X),math.floor(hrp.Position.Z))assert(pr.cash-cash==Je.PAY.honzajet,"not paid")assert(not player:GetAttribute("Charter"))assert(not S.jets.take(me),"again at once")
pr.life.heli.own.globe=1 pr.life.heli.on="globe"near(V(X+6560,4,2420))live_(.2)assert(S.jets.call(me),"does not come")q=Co.read(player:GetAttribute("Copter"))assert(q.id=="globe")near(V(q.x-14,4,q.z-34))live_(.3)S.board(me)for _=1,10 do live_(.1)end assert(K.flying and K.flying.m.id=="globe")J.auto()for _=1,80 do live_(.05)if K.flying.auto then break end end
assert(not S.jets.skip(me),"left out at once")S.fly[me].lined=os.clock()-20 assert(S.jets.skip(me))for _=1,10 do live_(.1)end report("JETS171 left out: at",math.floor(K.flying.s.x-X),math.floor(K.flying.s.z))assert(K.flying.s.x-X>20000 and math.abs(S.fly[me].x-K.flying.s.x)<1)
local s=K.flying.s s.x,s.y,s.z=X+20000,60,1700 s.ground=false s.speed=300 s.pitch=-.3 do local w=S.fly[me]w.x,w.y,w.z=s.x,s.y,s.z end cash=pr.cash K.press(0,-1,0)for _=1,200 do frames(1,1/30)if not K.flying or K.flying.sent then break end end assert(not K.flying or K.flying.sent,"flies under the sea")S.crash(me)live_(.6)report("JETS171 crash costs",cash-pr.cash,"waits at",pr.life.heli.at[1],pr.life.heli.at[3])assert(cash-pr.cash==12000 and not S.fly[me])
K.press(0,0,0)for _=1,20 do live_(.1)end
ch=onFoot(V(X+6560,4,2420))hrp=ch.HumanoidRootPart live_(.5)cash=pr.cash assert(S.taxi(me,"solara"),"no ticket")live_(.2)assert(K.flying and K.flying.taxi=="solara","no film")for i,t in ipairs({2,6.5,10.5,15})do while K.flying and K.flying.t<t do frames(1,1/20)end assert(K.flying,"film over at "..t)local c_=workspace.CurrentCamera local p=K.flying.s local v=c_:WorldToViewportPoint(V(p.x,p.y+4,p.z))report("JETS171 film",t,"jet",string.format("%.2f %.2f",v.X/c_.ViewportSize.X,v.Y/c_.ViewportSize.Y),"u y",math.floor(p.x-X),math.floor(p.y),"camera",math.floor(c_.CFrame.Y))shot("phone_film"..i)end
S.taxis[me].done()live_(.4)for _=1,60 do frames(1,1/20)end report("JETS171 ticket",cash-pr.cash,"stands at",math.floor(hrp.Position.X-X-So.AT.X),math.floor(hrp.Position.Z-So.AT.Z),"film over",K.flying==nil)assert(cash-pr.cash==1500 and not K.flying and math.abs(hrp.Position.X-X-So.AT.X-40)<3)
assert(S.taxi(me,"liberty"),"no way home")S.taxis[me].done()live_(.3)assert(math.abs(hrp.Position.X-X-6560)<3)while K.flying do frames(1,1/20)end
pr.life.heli=nil S.show(me)_G.DUMP=table.concat(pics,"\n")report("JETS171 PASS")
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
-- 1798774766
