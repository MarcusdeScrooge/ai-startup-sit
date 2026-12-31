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
local all=buffer.tostring(E:DecompressBuffer(b85("LQ2EFn:0eoKFt]OW?i4~DwL/q0)j(,f&&~nSkon:NJdBE6qc8$6_f:i|:Zl|P6tfqe^O+?4qT7RMY#6J-<M${)F(}%&eGF(F&&0bt~1AxQ69y%*pTGaB78:JSAowGK!-A@mJ$O>aY:<p@w^CK4V0LAP1Oe$Q([a1Yi'(gX}{+?;x-H7B?/)a23,g14<$!Ta>g0yAZZZ25O8X_Z4h1H_T- w%z%O9'GQ%,U,Q	?T52| j#=/telE	zjT, EUuJ= 68YPp!0wZ^w`=a/VIRg0s,:o? 'x`LhExht.3b$=kD{'4;!d7'acvvM,o5&G	X.hbfQyN,H96w{W^uM<`aAb58y[8i=]>a~IGY;-p77=hl%E1ItD:*RR*%?E5j*S0*7O3`LE-XW<~ 9=XI6WYy^PA^kaVN!O^#g*leH	?:cD1[OnwjUI&ZiR.so;TA' 1PEO$OcZQ@K]iEXf~+TQ,56Do0F*W$O7m,V?^0@T+os2B6(3y4EmwWN]aHy_fbK1*-++t9x@Hodbw160J NLZGD cvUa,	T=XwD=-D;XdJ^$07}5^cIi:`BWT$X0Q0:fJnKm-dZQLn.)**~RJy[9^F5PCXx/jL<p|n 9MDtk0C^<)vQ3_LOo%1(Vu]xDKpTC$[51D+TBG)V5<TtYFc|T~cs6te_&	C$zss=GZC'/}N0t.p_/h~M`d$KrOUxy}T'y9ctuH%og0 1W}F82Rve}yHK4a`kjH6R+elnZ>;##]4L6Q|VaF3^>P$j;R[youq(]hUrD>S^Xh[*n URK-fJzPc^(`0=Q3>,)]r	X9+s4|M]~GzR;~a,g>FFi(h?5.6e/5Ok40YvLz,95b?_'8@-Hy$.`r mG WCk~p@=^Yd&=]-OzK%N!jGWveb*`6uDV,=lW]6V&F{	DuK,%N0$ !CQw;!Wcj:3[KxY@GCs$HIT&4|1 +MI|`R5IYhXRPo?cG(<=AeHJ .RUKk%=;XsF)o_3-= t9Yg25V+!uLFKGARNjP='SR6Ltq]h5G,['}AO9%IjMd)8)nWyI%Do!z`S.me#R|aV'}R$<lD*,Ck;Q^ITF-tv[;Or.p0C7mpdXNwmYm.		J}@eE*4yT'EOtH];dQy|[(_9$ihVhSQ7	74M1GbD/OTAm4-H{X&[0v?9ab=7w_h3jDJPEiC69	Dyb`z^-T:?1=en-?	G%Mn^-EM*+fon{H'-6E!oHG,,lR0;8q%MmlR3g$raU,{>1S4?d+ZUNcVOBq#F8A44>ESrD0z{e&$Ve-JdW4 G0 F;%^0=}Ah|<Bs(E8Lr$9X	6*,]9|se$GqXDOsrcb`}syErI53~fH[F;2dCG38tEk?v;PLMX^N w+~PC$#+1oV'amduc>/6E`!ypGw5G[t,B,DrP;M~bj?U(p!!!qs.{HpT'KRh[!bCwRV(`VM-'Gwd^q^J{E&_Yq|=:y1=<5IHsL:C,x2#1K^'@oBCs=L3<	U	qtH0[	F[*8<xN15A*>94SJL|m@1jkNAoh}S{CL5.EdWTGDk3>0kY`<Xr!yH$g(Sy|~Krn0)::)g+g6$K`.9<(Pt!|T ]AGJ]MJ?+@cTcj2vmN!}srY7-c;< w.'adZ%|RMMl`l<jd/H2a0$QrQ5;JO2Z4qY&O3U=aEwKN^PF{hp+VU't*Gkt6#|bs4k`s#g]fOKiBhD0W4ZMgI~J79rupO@(;~)gdX!3coJ[>Q a(,T@GVR-AJKq#H%{h+8M4$Tc/[A4FHoY4');n)KLhHI$Z$7SB#@H4CKRf[Q_OD%3aDuNbjX)z%w<46C&X} U08Pr@@nH%P4@QB^?99QQ2@La<{r*/oG?w&34pcQ9Kgvp6RN;'ZB#<#`Nk96	5/8+*j8PjIZ7M^DB1SVN;QsAT6sV}rI>GPPJTx[js$fpnL@+Xj|IK)IP0DyD0v&|90*n!2Ko.KY|p{=<>^`HuG`N3d4%sca)+bA4@ }:5%nagUmyyy/?S{_TE%]<^964 YN &,g8Y<S|Y.GXm;I6+7rL)?60WwzwwC;[hW?Un6yI5G[T>y,=:];jR7nd|0L.T'#]MY5iK^G%%=b080CYCWz['}h1L rl.|nP$4~M}zamNP&?5HY#,~.QZ2v?8P`Ke.3BUs3cL]~W3x;R{:_taU$]!C/C7b'7Eg6tbo.8<${NUPt r8zxf9{^0(Z?^8]rC0=7]rRG^Q_IE!:uc)`AYcp%2q=54Nd$cEAUT!w0-w)XY2-0/U~Zi~2bH0c)+x;dZ<8Wa^+:L0-	LB,[jAmz3aF/>/WDI@SYQb`4|h*.Gq?.admYb=)tdDff	6Mj2>Axi=_s+doW)CI7noyG0/hxI~2mfI>S9SMd7V0|	DoB$p.rfK0=v}GH;>`P&Q$&O!4xaKP-ROLY7T-E}]UOzvcWrBw#M#Sl84!~ad@}a.0-:JGre3N#s~?$O'B0-Z6jT|76	tIUE2C*-#3d,lI^aN!K>DYW)L09:1LVHrJ;bg!)?}@6}}+	 7mo>{ZE t<*7sS:lpW)]L(wS,.{tD(,w)7XB$<[V4e8=j%0H%}wQ'y$4QVEf9'qV~Q75x7R16ef/00}`!#YQZ^	NGyKz~DAB*OIlZ2sl!T-H LN7j?P[H)QlV_	H7q-cGeVHm*<*N}a8QsI!!oP$mE89wP{MX.8y)@7oT5C=g4]-*+{l[a2RfH[[o`?yu+^s`lHmylQN*=~eaQ?8(tV(Cg~~{@EWst57b'FAZ XfwJ	9?t0z56BVy!{y!7!v!a+Q-QZyA11//zK%+}(C~6V:F]aKd.]a]E?4`&z/1P}<!3;k{$4TAG&R=aA`^VxZo'#'fUPi=I1;JlKQ]:Hto_F]h(YLy!e>6Lp	)B2F?4vP/vJ,4|%3Dg>~z4F9@oY7R3,G.FCQ3Sq+KfRb=X2am8bMZm<XqKcn8A6=?KqcU 'aTw+DP9OYK.ZbIW^FRT_ikE9EVx5c-?T$. >/mh'|4ye>g1K>JlzG8nn hLfLL,/)hHO%R<;]%t?ysO>{GOgy+H%`^B'T{%@j+C>]8|>,UWP&m5@C$FG*8|tF;+?NLK`7=''}x.kV5?xQhKaEtt0^JiPc-<yN,MJj+Q3ucBaHoFG@W;2?Fi~>#t[(Ciy*Y:r:&-!.YG}/ht>{+Hi&1eI'%/**x)Q'_ZXv6hOtYXV:`*klc3wpu!IZ2C;Eu	D[]~I.?L,$pP#IX~lZnqUUH`O]9BO	OeH`|O9-h1K<@|-mRD05Q,|?N|b#2oH^=ji??VogIw/%=/H'Pm,/, Vz*.A,)8#	J-=~d^_k@%MQm!dS`xHdUL7M?8}R!L,B?.70S%u,|Fy]O=:6f8WkM<3Kde571)GVeysR9z0Z4{Kb%%qL*=_TM>&9Rv61ZLXN!T<8 4#Cf-n4t_ +A:65t	C51jx<O9OXh@q>X+0c|&%3xg`l+NCU,,>W p*4}*G(TAk3nm(J[ +8:@Y~%dSc~ni.x(I_`9/mCm3Tuw	~^@@kc`x;-XUJ3Dp{)tNzSj]X2OjC L CZ^,idX?E/WEe8`N;8k%/4JH{xZwYg;V7Lu0&7BVd[av7gHR K+BP$jcxX'6`+&6=%tM[lI$3ibA7DQ'!`a4t=RwU!w}JZ+REpB?cES@c6UJFvKFFqb,I[;cicTm'((Y5,}eGrI$Rlm|;iEx*?5N`?(c]1)y$,y6aE]k z:P!VY/@-I!mT(Ml;{3`>@3cpX6b>iD 7$Vs	^Z5OH	5_39m8UvYMmDCaXNhl,d?3ym!T0pMV[6eF5WJ[<R:lHZp91(t.=S&ZRCVZ	(U:!4KeGG)KhX&GdE'rT^mcC2]Gs(M;/fs9U 17JwzF;g^o{j3.l@A.oQQpBnuzw0ILcmzN ~dn@#0MdfCU5R=X=^U,RD3Q:h=9M2x	GHx&^EQHULC9U4M{]%b@.qcmDf6vZod<fX%|~<-wM#AOEob+67j:~nYU:Vyc')zy|AK&3wmPnW-u*<80,PAsl)QY~	'^g* HbV,wU&Elt''Q8Wy>C<c0xCV	p2WowR}3NYxz_4G/^k[^uc#<]CZ0a:_HMycOLGN:0~f2U{|c}[HZ3z[OFak6.0)&u2716>Qp:K[HELX!vC r]F`	t=P#Pms	;%ED]lz!T=7 {|A8SF1TS%|x%$u1KShR.zTEQ(_pYJynXO/#oI/mR+UFr^HvHi$_tV+SB^764r2P3)A|:'9ke1J{rsSM`M-BXu<c#4OxM@%'n.-Npcj$!D&P0:?.;|s&qYgJ;7/w4lJxFUZT@'YM{ml]nSrFG0_9L*:411_[+BL84G|Q|gTV5=kyR<*9Mydh}QboV7G/QR9Z{J(hxO+P]	&Bt3YxDl:N-1<V5-W1N%Xru'!'>GVYour_ykx]{(rq-(?K, vIY4)G<'Y;Qo#si!%CUr^XW	PKYNSjRL'.kG!XV^6Lc03S,`kA8@b:cY^R~+v?[m3{uCnFfcSBl<]B(DFK3ed7C ~)PT'H/Uf)~z5SK5eph)$AqIC^1a>iFK11pL]01 EsCn-!j[=J+c^ndd8$fYM_s,`8Cy'P}:(6`RUo_ce/&25_Ew3[s9Q@'(Mqh2V6*?}	/DV#L4QDs{]yC[sRJ+Rn?^jw4y9D:oX e4CAL~@HLgjElRCy0bZsAq>LRLBZ,8k$,OgQ!5-C9Ae4'8a](][z={c}1*%1{U|D(]h	y;Uw,6$9}!_T	|Ai-;n=hm<P%pkp/OTgR1&FQLwe4yl.9w1l%9jIr00aY>OLpCo6Z>[TBcGgF;cdu*ysXwK]!!$(|ZD [^RPl7[1u-%^9%V;An;0;830./w[-#	JNIQj1DG$<bzV;:C.C !g@dN	bd__q>$3bTGA6f>Mu%	d1iV8RT7q'8;mdT^Y CF7B|qB3Q+0X8BB48UFM)LI7pdAjR2(&Y=QcyUgZ^G_U~#q>?oz)&x-rfHpRyUE9QF(gK6zW:]2!1() Fgei6fcJPZC6G_%/.|9a:@I{,dE~]fz::`KP0BnkE-)!wJI`TaC`iEq$1!}@X|7x.8eq0`oX-S$i_@akEh|	G'<qV 9:C5_)p% b7G!d87Qm+NVN@Mnt:'7h_,&_12co[ga[(@1)e(L6g8w(B5H(_mVo&`I*jp?TQ~dG}KdH|]%!/xbDC~a=&p?^]UPY.-;rfmxRZ6@lLECPy<IEZBSb?`k^IFH5*K(M]?Xke)p<k9,w;-1'?^	G&wj#%R)p.wQ>-I7ZC]^'1De>JL['*P|3y*NX-^cNQo	5)n<.0,E+uTPd`+B%K34D[hPP31~72 s{btFy=-gd znDY5jhyTV|)w?^:60i<Cgq'/dE/e;xC7>TP7>YCt*isB,Ap:HpwLHWOTCh`JgcT8j,2x-:byOy=@%4O5O9qUk>g<U4rvS&eJ{P	eC8xgR&-qCX(&UU1*BKOg@Aj>)3(a(U@sgJ}F/V$eST 2w(EoQ[(fyh(DFI!j(	L6I1;f;AKDn7W-0STU>23FqFkLzh-^M]rgY@Y){10'd5r+kt.^&wFIAX	 *<i}]R?fTjz|y#pzo #:Rq7h{KLCs<yPt:h97}bS&wxoYaMPs8cS}U)^`yJcJ~26^N[`o'!Wg_x7V)V$d+cb{!.-:g@]XC*6[@MGRJ37*&aK_j}PCqf}y-x$4<iTI*@$vuhMb$'-7/]PM6q8<mXK	_btb`]]^/Ut3757c|X.tQ4%MxCsi2bTx1-N730*7nJ*W%:8}dt1BC0V&BEYkG`!%8;UyJ<020)AO>haj` 3&[6^[(vIMEoATNvM+JW&e)OX}L#59+%SL}P01NJ!cM<U7A_M#M0 7+X^LA!4|#>4,MW#&eM70j`_jJmY,%6^^ VyYU>E?2M1X!*QwY5mobo@~667ds)? cYiLAtK3u3,O`#(o0(X%RqJ_oWo7Dm.Eq|`>?iM%D#!:+F{)KZAP}CV=KdnH;_(Z'06=h/d|w?Gkw+]CP~hW>fk+1{>-]t,}izYe>;^aFy^wb{X9!ZVT0XDM;MI@V: P[8T/D_ijA{j.kXY~C!(;ONHUD1YTX&WLC5um.l6h>Q427:*~Cku,&q[jTfnQf)ve,n!~<YXA2!Y9^X;T]/r'Pq=9T	^4hi2XG8.TE{O2Qcy 5X AlQV,0W$Gwd4joQZRjyEd_AP`3S>jFVO>Uon=$6|#,A7o@PY(t2/Q*?zUy	)?nUHQ)/pocJUJq+L,$8U90T6YK|b G}t(N/~WLo KUsw-/9rAu},4*(	VRQ[	=E[*6e9%anVZX+b4:w]wjMhB2,R0u+R>2u~rYX0hY u'SU0R9;`GWG87pdX*$e c!d-6_&=.5es:B:-[;p!XrrJM+?^0+H?@1'i(kJQGw358	ygl0h!q](VRjzeA7cuyq73ry-$FlXS)~03V#-u';%[Ums&h|b@%NFXA	&%8v|&WVbG&|oBAKfIgER|bu]0O`]l&S+eB[J!hOl7a1T2x+q Yj	<JB0[nV[4)*kb-$i[:X{$9p*px|pw]l7(q)C|SF)eHAr,DGW[;2r&|ToG_1!g^Pn)UU8zHtUr<j5oV5,DhZ-vLD-i.DIz#GnvoY9j'|;O}=.-ZJh~H!4jT2!Ko7x<Q37Dt,+WrR1h[=xkndt[3GM]@Dc|d4'z)=n	(d&d)6tZi=I]o)Y?FX?*nA7lZy0.Wl_.D~4R+HP=Qhd4*@qWA/:b$MOp+uRC)G[Tt@$H$hDqG%jn%c:*U[K6Ge8v2,)nVb%;:!4<i?	}1}N%VWd-Gg83`(U7k:5%$|IqoD5-cH?sK-,Y10RvEd|FiK!	BZ	ovOs#p|-R`,jP$G$UN<[8NtnJt.7-%l5$-x0yL+bHn0pcBA5KN%K OI:}(6.d 7a<Q_BKikRK- Za-!,mGVaw7XQw}^?>sY0U{Q&$(kM/$2h;tbQZ>RdJ9R*3Wwm)DaKR'>JRiC2b-BAAg	wCv)0L#V[nh1obHe#PR4RQq:yEdX~6y/k9(h-afQPi-EKc%`%r?g95?h'MtSgF,(C6CS96.0P?!rn<;AF$?Ur-$:rjr0KYopkJ5a6H4a*!YynG[y)^U	+{;=5sz	4e_?H@%5v$eC4EvtB[	`,`-%!OFEyLaR&_T-c@2:4y`a=g@D)Ive/v[Qa4onMp;of0{0*]3T1p>+2vd+ 9h^r?dX$sMNtKw7_VeI+ZMa`	>:*!2O+2%^ $L'q={xZy Xy0`7 *6yGRNtt*V6Wh#hVmJwEBE6WaW,G^g=hAu'dIXK/Ux'wv>f!1#4^H-#TOqdPL:}2R(-|K/:VjEk+#!R.)aa}-&458(d(F=F*>6;aR8mqxFb@L<b$6^Hf3]u8UHe#MvJU23PSa|lGZ8UD$[JM	6x'8n>`sAfZ%t`]K6fiO a&Dd2OP.=m(;za,~mFuG#Uo'`/yX){	E8s3jmaE?C~`bmDANqyDbm.=IbfO:KqhD]I%hWOy14H8pMa`)Ry7zV*NdH2fF~aOiN`.GU][G9q9#h5)WqH9Nvr:up'4Rq(+Y)Hrrtz55[.(yLAIX7FGf5=eIpSF'Xy]+Kim!IR=yKUkJQ8)ON})VKI~`]AN[:nel^|b~ZHWw,L8{i&iE!4E{TO@!EkdA?p[J0hT6-wQV)6dRjnc00Nj(ueb]I	2gS0-gN49_hrf(tF|y=*'X Z~zrpx;.GFTHtdh>6Gy}Y)N{Y2o]_Q~3(wDHwked0K6;j$]A^xML^4rdK)T%j<A^3M$k3&vR<Y(/rWC TW?Fx0YY?$FK^/=rM~*do4./Na:H(N50g&m?sp&]8%%,tY(		tObdW^1.g0Cg5k&57VuWcadY7MeN	#}kvt,RM7r0^ {-+_%pv/O_`;ai3b=9a`wg`<#k5S4Y8q{Q~PaF*u;y'apT9`3|'?'JTZ3~n5GIbh5WHoG)S)nKYAh?.G_}0N4	RQ1D8x614y{K?~5+2B$3[769=+}<HoGs-L!%L5GMNN8m'*#n..L_qJf81em)QyB+(|1{>r^N)%~YYHIypT=d#-#Wp@wrjFW_'Vk&7hm3PL8U_5W{tSoqBFkLZ'%d?9(a~vZ(K[l7y,k_1_=' dHsmHA>I=#)313U45B>}R)jlQ[D^tVLV<m;d:QTI9Ot@]nwldGM.aak.fqD(D`|*'BJ)'o$8&A -hWF4*#u.6yNrO9.F;g7_G?8A@~@1u);S.|Fye5H4?,8,(9Pfp>[Z>{C0=gWWaoX`'? 4D&`5}iv'`wK:0R1%S9693+9nz0Z.L}*/[m?|I|eV|eY1[!(r-1w1z$5jUVW-2U%jWxtGdNBi,<~Jq5qG]	HN'r2ked$cpf]O%2[$N1>?;2	_u<,SPFQG5D<ScZ+8zHa'3	{QQ3#</ 3'tvj%o;{az(^9UZDLw5+'rM$j^G`MOmF+K3!Mo@*x-y7<peGa Op@J!b!cBUe, kw,]FSIF~Z*TnoPWOa?GN[~55xS4jI/HGp@E6M2*!F9{'z2'zscGHL!R.Ax}	-38gLB_Z=?  @_5PDR0G.66n4m`	;-(YX>f&>ktid (79D!uh7^{/K^u2H^s~ocO`jE,!:5`%:?]7NEM4.XT#AUKA0NB$_RP[:S<!I>*N,7$ci|q-4Zg*r'qi+KdRw-r2[l7Mc5i3xNL6$@HO`yC[2loo$raWo=p:eszXUl9gaPw^pB(9	Njb={hHx57&l'.}3vKSZ/	NP%o8w@FVA5`c!7TMzJo3bxz-}cR*_&96Jpyy/H	 `b$XCAnyY2{shx	8Js{AgDP,/=tw*QC;*ViW9A2AkLdRg7}aH`H =&Z4O~2+#GU? cbvFiP!`W	(+]K:18m?=rOK^q1w&%-O2]bV@R7oC,	)XQBc[=Nbku&;P4;1N]cPw5&i	(5}_02}3@2nKN39>Ke`n$E5WkI>_s=}#ucRZ7siYhn;}V~>+'/ w:w#EB]1|Y@k(ZF%~luS|3eCS7xs,gY9~tmSB9Vp4` j}XQMd]: /)d2$+[VP%U0KYxJd+>Lku6`tY2'6Pvl]zb$>z%b<3:18i S<0/]N%vM5LddVNr7*5[_Z	0iA6NA	m[=UE*g'gU7p}dGp7pFb=+$*?9[DZ'aHA]s2+d[/+H?8;$e3~75K|h$Z:d>5;7Wk}j{RLU-j=(_7JKcK4|{`G0$ygpl5~hhqlGHhbS,{6EnKe4OCF:/	1NZW~|c_V?{E!1A!=)XWt-L ]4N0MBP]a	u)cDdJd *jZVM(S]$bZ>,`RZIDTx:##p{LJ-Js$L%%*79<a2m-}'96bv_LmAP'[oRG+5{w;XkOh>O7?3(R;_qHDM|ll`{dJrU<gqJE$ij)L0/z##,1OCBY$Zqm^2k]3w#Xw.}IL[Y#5]0+ro?K1sL@.[t@-5r(/Cor~.HP3YW'c%}e`X2p$P'@Tt(#DN,*HI?V$@^3fausDoz5'm`Jw-~dwBw[s3t^w2$;QV2lwbZrKo Z{i2K`ZXJ2^dW|]X@m1erK!0BZq;}4&ydpI@hR7+<'32b<xl0D-zm!:AvxVz9M+CS|mSy7kBf'=uScF7/C8Xw+K0zg6b%TZ0a~72//h@Uyw[LOmv-%FDP_(auP~ri	NMssxwA^KEJ8lL[ot=EQGXz:8lU{W(}g8xd(>76JRNDm=jXd*a25lw>Y9%ycZ!$0(^`|z,+,AuLM#E%$xH/1@Zb-1=+|^r590nv+,hf0W+Ze7CE6T?Xx;V&|R	6+XZfi1AT=8v:kH.eC?T/=,w(5	V=3e.>;dU??dK&MHoy[ZKl}t`u`z=aDR QBct!K.%S[AT(,1f>Rb1]bdiuHtzplH{ x+H;}C	?o6<D}%)};tnS~{N!=@hAG@JD'=BZ#w0-o!F57*=T,w ;/5s}C3& `MH/[;^F0o&+,EP{bzT8-5ze3B=>d ^WM	&I@t1e+^fMq:Haf36+c{1@:	BS=Y %N;qNxSVby`g&S i'@p?	r_CoS&bL^b'BxQ!KB/0uPQY	<e'6dwr9!%8xf0u}zcNqqi$7)tER8v3PZ8%A-$GrjRO4{a4bJRsmO031a6(F%w+clGAJo8by7]Q*Pi{`t[RzFQ10&e<wTU$bvoz[={ZI#&Is9gYkFmNO5SMp'*ShkYXEIT)P-tJ+53y],6<_4~!w+r'bIE_0(k)O*Rf8O&*;HVca<Vv@wS:	T/WePk]@]pi|6;>:X|B<VUpCTCx?m6.C6=	fCn0o}oNk%p:D84``='/bGfK&:!+(w^Jh(LHpR;$2uVOQk<,BT,#./b&hMUGCRh61!zXlR;hp{a_H{yxGfLR_VsITBn	 Z0D	+x!ju5IAI1%&KbH:1XYlQ;36qmET?D{z#&>0eH[(zMVRA2-e<EZm]9YI(Q*I=bUy|4q#Z|@|C'R<:ixQM{wINH1^Cm:X80d1)(ieTc]|uIOJ*3!$!7hX_ckc-&Ny!g=o|%NcvgrT/lWnf$BWyxyqV='1J.N&zm['}lcWB3&h>RKri`3;@RR=uvuX^F	@Ma3Fet>,m7e.z+|GQfea;(4)i	';l2 >G13$l7|_%YS;`Pn(/[+G{vF%lD9/$p,v2a?EPpF?X/A4rPpLQj	j^>Ic:mjJ)fN}GRwXQ#l5P*C*+cGiY2NHSEU^VM*cKvImhDB6Q]o3|ct,?IUm,Ct+!g6'}d4R18*F%7{=qO-@pg+3BRPZXFrhnb`+W5XW<d$v^90Ai([&G:-(0%OrJ7$3Tl0WLuLBA=N{1vi^' zIKAdYUodpWCA`qKs	6`ixc7Ax	y%d9=mZ+H.=wEp?Z~@pj1aLm1W{LI+!wJb	9ez9cLq[	sW)ESK<&(){j:2GTxpG/#&-!LdwRtsj2W['C@N#+, *n,*R^9%;`>3&D#m#[361FF!f5^k(ZT*E=/Tm@_QGB*9,e9I~KslEmSEZp{1DO7jy0J.X`@=L$tA >,B]}GhxK!XH(8Xw<	uhLxRVTZX*]C'ToBQPmf_A&rc8!liq>wz'Zzn6IvE`3E0q{1aF}w$)1Iz) =bGMV@{t1FtfzkU%=2a/9W:RUU#<95.%k55Xm v.y%F;Fr$	L/GFI0Sr8dE=]x	JODVa2gL?BJ~^w*PgkO/Oe@k4mEtRNtG6)~Le`i_x;'Uyh_UtE{..mG#o=aHMU+z!.wXrO;2ZuOl5`MF6-Ap5oCSh&y	p7c.x9>zk`8%VR][G1t[qU.Zrx`e!R/+lu#*b^yoQ%7h|*C|7^+P:x!i.*b$+MTOtO3]RgxOOvnp2:Oj3xor{~5DSC*JN9,T@fj}fAA:jo4|~QiT]ROsK$z::N1sWY=a%s-aQ6a$t40*}_$m.~O	6TJ(vGkF]3)j^dN<.+je	^]MK~l@IZKR	=+yXX|@G$S}|D~KI`(3KHE,~u2`7W@0wSBSs1o]jKEaPai <HlWbN[|+F0YKQY*b)c0zSt=PXf%.4D}-#VMem4ySK^KA|CPAJl!WB$HX(lVvI7lU%/hzl8`($D,bbXxHhTMM(6Si}1-PA,w<u^P%_8O3|Pb8pN+nRSuc$L9oT+;N$3(eFQvqE7:	hZ.Z0#dtMPAW$@W4?&8}[#nn*j{,j3TF>>CId~s9fC.M@+Mtk-Rh7[M=!G,w^VRO;fMZN}erQgCq>)-Ef4JF?LdF(ag6%4Bqnuc)<I,G?cOE5{5|S!$t@(]wH.r]re930)@hbP~gJmKnjfu ('HT'HZ[VV7jP+it)w3-16B)ZWnCv#_2lj's*NKdgHtN-h%AOs$$1inhC8Cc_*Ob17NS?+[)w~ YknZW$FFt,I9S?h^2X`*&$CL^P+BymZY|flOIhc+5[^	G>]1Y02T,b`%A3_;NBE/<2_A>(hfT[4gXN.!+4U<!B`v;R!^`	3![G`6{u+x8J&Z7IWWp.9k5X%N`1# 2U;&]wI!+,n5,1r(cPRo[HMmDf~]oeNmm+#)TID5x'RE!pVjodCHU8'}m1	~%@*8! |BFs)Y	'!%43|)fT8^nxd>F+^aTd4)P FR8+svb3$4DS9c*Dd/dmI]V6)[$[kYKb$|_SC ;nG1$kkl4vb50[[,/Z]>`r=rBHBCG;'euxa,N}s@=G}6}U]F<^@Ao;QgC=?TW= kfTki*DL56Y!d_vUm_v{<>wyKJ*3	N7x0Y5PR5	tPC;6qWf&-G-MmW$XMI1b*S-F+m[_@X>-EL.RG-$LW+ ^*{d8+NjAy]~9,.#I~]>yEfBvmmYRLfhPe;$+<Hr;WSJSu&A1_c_{PNJeZ~xFk+YzE{i)$+k!SUDTqL9w@SCnXI7s{'D^R|A4A|1NFW)l`7]m2l[ZeLIjb-/YyH`xe0}x,<)mrqhIIXI+c.R:$]	>?^/eKNn]`SON{aH[~U* P W|i0]aV-63kKHQ*]7Q]!(oFX(P{/gkJ2o>Z5poJ[	~#p8ZGGpWr=f81Mzbpl @Q5	z)DjIv`x5~}CqFa3`-f/D$r/{fp87WKLF#5S~A@o`)Zm%PEnk'gW<8u--V8H%|o=.rq##z	/JNLPP?<4&S|F<<*3-`gKYTZCMN37#WYthM.zH]ljPTX7&)*^@!3X G5E+uKT|vMzWGg{EIFf$9l1V(viGfCm,|`5*7Wdr*}V4	!|~H%Vzg*i!DV) g8 us]1RL/OT_z.-|M4;mIVsD=1Pmzp/GjRX2$T]`4eTcLJ@m>:*dgLE@a	F9Pa;$xy'T-v;by.jF!Y[-@4;a/XU9-Y['%@;!-YLJu*z>JiyHZitDSE DaNtI+!_P:`n0LrBRLsqQ>&qf/]Z3WYG0dV;<zEo~,';{99=I=Np=x'{cV=RsZjfo8V8g;8{HbZtz4K<J.L>uGcV<tP*krp>++,Z>[$sa%wUR)+e_^	s;U.dw(=~%i!}u;x.R>@9Z6T;[e2<Qp^0;:Z/6eK#TZdR(mq@ q%yPEt,D!O%[8nM4%?M$Od(<gr'z6Srb`X9o|7QZ*?mVP,(Gr3X4'<4&':)2o4E&3--l*{,eWXLEl|,bWz	HOk	N6Y7F4Y~ndWo8txFSN?1dQFVzH5Gd=h(M>bYN{vI~4Z{GX!cW+DS;=FD6J=|R)_ih# %	^l[}:F.%	uVJ{ZC~V	 &	:Vt]%J@sLQ	N-[jZEXO3YYgbD9*@mn>+Q52{WgBEnqrb9)J12>EQ	>{?tVSS!$QKiRM1hvmd29kvh0=FrP^9%Hbz*!8#g')<|i`pR(R$/_I@n!}NQFG37]E0vi/;<Wu8x-G)@)>OtJJ0tqC/I@n,u$(/Fa;euCVO?{WdG0frQt0]HT[c}p_#,5U[3rZHz34!qq=x5}W)H$1gpL(M,~@QQ$)^Ee^A28h>}Tj]uMwzXe..bA=QhLj4Lk12[(&Xi~%=M:}G&o/NHK&3ZcX4[DgYtvLi2kH;/jIYY;2?LC]T^,m8uuDiE5[I+DZ1@RzwNL4=&a6	!0*ErTzr@X5Q(HR-f]1S8dcfc&|Fr6iw^ekv6ddq^;; c; h6GR'A>i#+pJV3?<E[%'XQ^$2Eb!DNRR%6%F>[wiqc.O15]MXu::AW~(KIxBiU_x<WCVC%[xHq KAj%py/4<{P1gV`Eb$,bM/aFqWAZxK	@B@DzIfC$z@f++C/QeEVIqRo~LqRp$9+`0&0T8QJEt$6^,0j'Bs~Ev,BGPr}JZ+yFtq02U-edi^O`7M!XX,7d sP<2?>/sf>,R$rz5.@M8%bKv6aYL0QhHV>'.#>'VyGdS4e{	:2{api+?H@$d3-Iq7n!&xF;rNJ8::2I%u1GL[Zi^AN~EIH kk0zccIqDZm|/7k72slA3wu*Pxm!D#Fv{+MqAW|J	wp8Oxd{c[UMMH[lgSEIx)qL<5IfBp*>	AG#	@WN^[m* O<Ukf/r&G~94HG&:0o]cRbC`KH/L,_GQ `C.}EH>{/`&2oD^e6RT >9#u	i50_!cohB2{^WBQn|WIk`AjD5.4Q>PigU/.*AYd]dNqJS#vXes)8DeWu4Zq_Z_ySY[Nd%3al#!o,TQSzf1Ep%emmwR;y<Vka?H-BoI4} w3I2P2~9YcErP&BD6./|UaIyk5+OQuTaTG4_$>un=HZy0t(mJaoG-@JvTr&/Cp@x@Ycq?L+GjfT:0z`&B'[(<<&cy$+)~l[DEH]&G2W!W_AQvbzJFWBqX,ty2H?XjjxUT %/AqWES0?hWj?w2`	CFY5%UH/+ik7k/W(843A|h/%8^m8,AeL@{e[|z/~[sH?#$hS^%6CIDag%>$tLj(=T)M6ypy1e1/JI,J=:wozpv-1}w,T)r`yPGuOiYIo,Vwd<lH/a,?1;bjd[ik 0WWket83Z;Y/!nA7*Vno,7Wg:?6OPX.g7<Lm@M~.8#r)N40/	SMSo6hCKM y:7T-]#KC3@Y%0Bu=`0wDZ=b:HCN0OWOuh-Jbq*JYRFcD`)7V&5N02gP5cXc)kQ%+i_4naK2rIyeHdfbFt;^BrP)G&Bc}CEc4_C,O-t@jJ7@K?(6CmsJ@E,q`KU!rKo`zzG' Z,11&=G:7FTFg|gXWHIp%wFUzf @AlDF]D?|4D.`(P4%5;Y<k@*((usyo5sdl}X(bP`UW?~Et>|/5ZelS@uoAba'$@(O(b6UM_/5=JaAkb`IpW`{Z4Rhhz1*YNqv$),Y`S{$;4tG!CK!^9#TV08PWYrcHD-@T$HBd'<f+TAo,]M{g|;c/Le8In>]JzxXYquoN]aD3.o#HhXNMW,xrf$K;ABdHjt-`l.G|Lp?j0}*ph_34haA?RSuK{SLz&&OZzH3?^)G~Q Hr;.WU]V	joz:FNP-.PPZ2`L<bom33WYwamD_$a</5kk}0y$xy4Tp`T_wr4]GLLX(`s`yYGg%GWJf-qfccFZ}?&b;OL/{KV?bkqQ%;3Q5%syha]1`A`,VfvTRYBP[8~UAx>*wvV>w?V1hQ!]cO<mT,:[NMmqVi.e35r^hGd#KBGV/86aI-VD#M!~TNRdwg')e:A*$^X';mG	L.g04F IJrB(VmGXd16!+oAu3!?i1VM^q5xzY9xJA<3s[5fi0/jZH$osFM$bXh@+|iY;=y6V>=~n$]#iLAl>1*w4IT(AWIX{%8Fw)HAT:'wB[1K3[-ESbR'7nL2=rA.]NP!WI#*N7J-5vi/Z=UEN6n Rk{Q)att89/qKK!NS!EzG or3Q:+g{EI+2b<nB$=(F`zFMzm)Bx=ruo_@e`Wg`D7}#.')e3Z2H/ AmA$y7	QSD6!UgY4B;>6^oKH4j;YJ	R^B7bGd1U$&(vPJA(yvV I<$#;=-]rWI[X}YiA6K;K?BS]e}KgLk)l;R{[sFC$=5(:>}Oyb-R	e8<)7?n!6XLyV*t*} t[22[7RDi|W!^I#|5/2R{FEm_2ci_o@Wa$~gQ+'1oFbe J4Yvvk$rh6y)v4*Nggscl2V=}c#cQA0.V[Ub}N=B1)X%Km1e&]b|:I`uZTK.*#X2*-3:Uz$ XMxs=Xnjs&$AF]3AHT.O	*-}GjJP-'oi%^m!,x-V_[`+eF7hz	3/@.Mf^i=HOBsg)^9=xk/T}_PS0u)k9b;hxY@qCpAQ'|!mZ=H`k/S%'	&d{jECu~/^>p19}2OopX#?NIDm?GfTHBGNHog#d	~x,B>Lg#4B{2R<D9b7!U`'f*/;h}Rg;r_]<;C`Skj+R+t*9$*7Z%;a[rCg/S=]+u|:ZjR59UOVXBdN'Rl)<jS4IbG5)o)&Q0:Io62+:~|cR~g-:2,	[o1LY_6QL*KA`G_`E#z2'k#hm:L	@B0jFid{;eT*Nkg,b.@-{&>[#%3sOa5vWiu#Y]M6/|53<EL37.^cmnzGX-UV,xt8f&G0Pa4D-2AF^1St^ACaq:q)K+J/Ph0/	h %J&W;$oDbL}S^ bc([KoK6RUraTA9:TT<4ziltFmZovB:VoyLzqP,D7A/=9+cg}bN,A6=	ztE[I)1cA]rR5?1t8R4*4Q@XtN;SO6F!r9C_.`h&*Ncr)]A0+KAi^^/-g7|iV6h5zWa,nUl*CdQ:)[>]H`pEY0PdC4s*?<?KEM@=_*`P*9eM0m;8<-d}Ttj:(o`9(/<>Yvjgu.BVu:,?/lKG7n.;q];{ARoD2_(:o$8c84z2[(iTk.hebEiACe:`4)J>gT3e? QAK+w!{2R<UYQ_C)X_$xOlZ#9Z$V_X1vd*@^kI~ ~.hiN^8CH_z;uov.PLO2vK'h'	j?dM#wpr|<emQ;8u{a3UOz-O>Q,5I* l7R|(a^4Lh0n	S! 9TB4[EzNBs@'@z3vf7B([Mp:K'DuaEON?a6:*'_3AlcO5Jg1Ilt:iY^(&%Q12+u=It	(8Y	~/aO=3)tIj4C<9/8_Dp1mFy~:~-0S3wT=lT2Z.W8!yx[U]]~6Izx7a(G0t0819=X {W,[;C9BuR/W7)|tbu.bsk4Mti3OKoSZ`XM$XU,:^q.>i)j*$nFe	zi]V*3E&[O_UNzub%0GB91q;,`&-TF /,/OMWqVA&K'<Z[b%>XW-;Em^~i7l+&fNS8B.8H~v]4$	;maGH.fH..	5Cj]XL7d.`J5KL?5<g%`;	1n +chO.ODMnM`F0Y+E'v0]@WO{FgKI_dWi1]CDQv&gtY4	*pXOI^{yqcV?@Ko.Z28L5-$r5##h<2YLPY/V,s1Y')}Q0F7h&1Ar]=+{F};<!!k=QEm@jR~)>q(R0WC<bjD+CR]`_ebqh`eJ8%3,M;.GA6r	GG?r-~_'x@6/# e wn(c9+3&Ig#`~&X}~'>`T5C~{W`!D#-';/]m>34/5	(4k|;`%Oh3:K[q.Okkc<qYC][/L	7Ak'tYuJ0OqqWdgaE3QHM+T?[F }*$0=dz9lWA*;J 3~SX$Lm$*w.V0o!>{cP;PT7|%2q ?H	9;{hE0te;qbWq_0phM~_73 -;wNU>:QU<b@haAVS^H$T]U/7H}n/}K*B?{6F^U(1C+[K,=BE	=|Ff,P:,Y/0Hb8QR`}Bh|=PYLw:Vnqk,hX=Pc6:	p/NX;P/KHo^/Kr=p@B.'!*zI{-tS'pdgj]u[Z I^q0BU]zSu#><Tyo.fgjcPs7R	A$O	4[K36GBL:-iledCm|Ojo~A#wxl`s@cOfsdEJ+5[5Q}PEKy2&Pp'~GW4;n^=e5-N2xl+qWaG.MjKE7J	@gK.4(B4Z$'hC&fy7[eD	E|NS.I+95L;Yr!qP?	X81?^:&+xxR9q<WnN$}:fl[YIB{^*]ho&IH?QkOP-fg~Q>}8TJA'dU-T!O+T/f]6?:K<#)zXZsN&$F&io0Mqlb5nO r%z(g~cR:EJE	;s,= ySu^~S5XKcCHa]SR4b!#y0u#E4Pbuh!NG`?fOw`{>sNVt`y 4bE=vkL<>ps!Fd3@LDKi~FN9.9cCB'M5n9,rpn7M{uu}?o/EG? #^;e2ud4}	+7QDLt 6,@FGXw+LM[MJzMpMd;MHSs(%3z}Y>A;>}s~WzaceK?vZ/2YtTo17.,#<+`TFOC$>,Ow q$Ol++.-HLsZsDKH)7..	lUU75UTZVt=BKBcAG!R[RCeWZ2UK-la9oVGw#2TKOb23&IJH~(Srado?[VA<9ihdeWCKSy5$OcVsw,P/=	P[zxio+n)eanOf	%!6*{6WM>Q&|oc%HyTG;_9;Ce=5vp{II~F(S#/O:_jQ$d(@^JQP#c|)nX~F&_?	*W}lq3_A }S.C,E1Lp@(t-c86lT>7FQpl{,	#d9+w&=?mF_45VE!1.*@z*hB;{bQlF8	*tS7F%.L-unC|O z@JcJ=UH{TKg`&)u$`FR!2}.]t*;$)|`	-HMhv43@-(gXQD+GMS>}@<Xu3A7}.Z	$C/8F	<U'rZELv:Rft4D6bTh:%B}_@l(gFV8)xVS)n'<Pm-)36w` t8#C]W',$T		 ,_9D]/z|P$=4x8$G8FaDrmA	ppbA,@?23 /9cp?/LKy4Y~ ?b`@=[l{4EmZ9w/T:.a'-~<ji+|ke3{H/,@'khN]g}Y+x:U13zIVl]9BaV`KV.0C-YVqTapW=4Q@y]fey;crQ08X=H<I dcsMD|Oj2JSJ.rd;QK#se|tr=H;+v6PcDehLyZRvg[~V zrbYk?:a'/3<;z'8usZa(sF'p!pYl=KWmfy'/O%9zKC&X#<x0I]7k9r&$j(X`WT(^I><>7!<a`#YT20?7@n9{ScSNBKX4q}'IfY''A@T|+PPMFDLG]cbhkw_,mB/L?EWH<(8o-)6bL'(WxTG.'^3LGFtn4h0br),7jtgIa=_W~ e816R5FC'=>V?t32FDKX@aso2+|.Mv&[NK{KQ+jD_k	})D@Sz5!2.34RuZUt'Z?$zi7/)mSvsF	c~e)/$4F*ZL39kJ0;F~GQwM)5	Z5aF`Y ;U;eTdDXGV96[U.!HGx[upMVB+{	hPW:ak==<}Jj4d$*PFRxuME?YCVm$L.gXJ4#WB~<eC(n,:d{C$C	DK')'ayx)%ia]%tzv_	zIdvr4#'@>2qpaGg/OsDmV#PEU?B1+:}W>3{}+whMBq|{ul=+z( r[#F.k3KSO?ellSsuh7cFwLN]n%[[So@fpL-Dq*4{1zI2B#2YHU2U&D*&oP@h|,4YOEHmJQgaNG'/&Q W>*W9}OpU*+Z5%HQ5|p!hW4t3D?HV<=pPR	6{,pRXrHJ;!watpMc^Yv]RA&fTc}5jBBn-* :>cO+72]QOze1J|aRty 6U'dc6;y3wppa7:+`^{;>ZT51	WPc=69x	*f$)}Z o(/PW21r<lGtG-=lK8FaVUGy:>a2LkJma@}9{&E0]yJ'.W)&W<HQ4,N5kL<e<L^y	[Zsas}O+K:)FzM1'	/J)xD|=Z'7?>iT.$ MB2=f{_w-@GT%2dBgZgQ4gJ7;R 3i+r9C&:YBG0	eY}:8Y/o7`$7tt-DK,-6W/^tW}2({!5y$G5e{RFL'v)<@t<w+OI~;t%5YT2fSq[ |m	OWFknPAU!=3H7!8,/v5GL	L8MajUZkCIPJj4S+CV{0#bd+~NTqNl;C$@X-NE7tz'#G+Rg8}!8$MJ+U{Y,Z[m'-	JM.WF3Y5V).D}a4n4(%#p{t]r|lYT/;J@`:JsM.TCfchcm^mr[[M7+4u[gw%cJMr(]fC)h*/uCaai$=uA&gZ'[=bfG	ShW$[x,hF+_Pl;P%a{{jKeOW(Tv_YB`D}9&o2Grgp[?68?9^>ResV.(W?#%'b8DS.6.DsH1MH_h~@ai:iuG?+HKDZ5VV!a2ESU)|HYzQbi0`NI.Z_0[yZY=Xsm,,{E*!:A=UL/w?_/@SoqdGB?ZD%o'&]%3Y`0!um~D8S>?lwN51# M65Ms'QgTdP~XU[y$oWduK)v8}$819!b(<qZ|3.Uk.GeZ/]U1ZF7V@W+cZ?V_}A^m3efd.XF4J!4X<WaF%l#{^fFMB#_.;Kc86A|zW=K|ghd1ClRP9&wf7ldW,T:Uh/pab}9(&v+%0H==poTW*@=;6gK`*5]<ri8APo!h&HKGa	$;/T5bG6q35f;PHl)t2u:2@8 Nic'`RxwA[_8{jfigWlieM7$KI{g6!BM_UweER$^9>5w5}J4i1YFg6.c$eo%SMgx=?R`c0xSG]NKX=-G]n-TE'D3^Z{]Ugy+[{vQUxrTU$+:@:<45O#qr_Ny]hYWh#7H,2&<<^15*1QOE#8!$HB*5;'#K:V0Fy4~0]	:7=y9.^bI=aS';Bbbv>![N	4 !m8A[nH6{.?T?*}I+ z;C	0Vpy@l,8;}mLuS8_SpnV}mTX(!uEnNJ^3]A:1Uny-`tBPc4,lw~Qy43 cHb<Asd yP:'y'+86!*F(g)Lt:'YbYIX{rD~lKLAG)yv#tP9q~|#e)6fTd!-7NEG6{*SK!rj5@OV1*5?Y!/2VB3Am%4RQqt.6qgX<Mei)8|EHarwD*OQ5Lq:lL_Y}{_CA~<-k+_(1U'#y_P(0-;`d-0C?`ZbOLmOY*57vZmfA[Z1c[FAQnj9D_8*_5#oq]L_r_'1D,f,1N%8V[1`LL)@-Y{DZ3}{!]a}DaD4](X;W6C]n-XkX'k3wm-BLHZL.R,Dr*=?.,IY.`v^{g.^<#E~H[~<0mg=vQn(kHZam$)Jf4i~(G|l|IV?x)b')VqI-Sq84-]9U6Gt:BwOLuW,~ 6X>tOk_[;_2paGC,SFV=eW'IY	Mbvb!NU[(V<LLs@CJb:~@Yp>  b7BxiWC-?wO?rz>{6>t*@;B+6ZRS]q&;R{+2&Z@t=lBP4b!^QQ:0*%qW@D?Cnl'1H`+k#rBZ>,7v*r'%j:lRU&qZ/LTAw5<UhNU(*ounJW{-*8qDf|k5>i)<%g#zz^p fr<sz}C@QR1H{<lRO7LA5NZZciB=[wQPjD1O|MKv4ZV`gVjkkGs;%>2A}B#qO!{eT9S{,g~Mf>H'Y1[=A53.!y`/ma^?v#J2gz$Y	j}iL(AE|QUN81kvCKdF5ch	e}kKG&lYaSc4R#A,Gh{A>!>9L;V-e-&&G2h]6__E-drFqIqL?d*sc=mT3x2S&,/v=2fa<Q?WlQ )(rMJF)JsQ@_PO8jxCeDB4298/F'{_1=1JGRjND2;8kZIu4@	sjj@yg9RsC>lb4*<Cv-A~k}A--p_ec%$WMuKraT't+f=imR%~i7#0B+`GkB5bHv18m K;z*|(A(d0T''	bNiPEbmS-wh_S2^r'?1<=0&zw!kA2'qK)h6Y}UZYt+6LO+3/|D2qKik`i9NyE%AN7d{p)3YXLvp%^>NX4Z?([`K$:';LX}Ju>`mFq)R84eUqAhHl|a[>qg7H^pg2 f-PVhC^=;>xfje!wi_!yNQLN=D_[]7A8>x/ykK?C*5<AA0ly;'K&	;lSwt3!x{*TU'<vT79n?	givK+~]	i]T+N)lfda|,t/m#dS<oQ~J{^E_T!EAF0UU.PL!?IXGv)DUK%:[7_7/0$AS+[0hu9lHY{W3h6xi:6'rG}o_D^K:&os!PHR<wZ?q'h,q$^vE65B~@uU3I]TC1x<18<9,O0/@vZbbbh )b3g_!0teOw_s;Wejp.%9F8,9H+1@65`c3Ypy8MnX?v`1rP46rr3v3,}vr L{awku5qwwwL`,}2rW<XnS>Jd_i^K![VtJ'VH,dJB=Vh)}]b,UE,{dRG7G8Xdc+i[y$P$!BTnj}S?GC4`ZIi_eVnw@ms'Y=8Sfq<fdy:&ll3.kYDX~x!k:>0;~+}g{FIU-f$5IN99O`reMiLnIET-E[7Fn4%]`W=;@8`h#e+4X>Z1B/EXoTHb$+	Qn,6&XL:Z'9/.dZ3Mi|W_+UZ3xi%OmHxKTpbv)!T-I;s-Ha>SoQ~SB+I3f+,cpL5q!@V(E1rmUVOLI,LN&QewU)dGJ7JH)k2/HNN7l}tHOmXE3ya+?%G5[EBJgV&'	UdhGxYI)P<H2XP9(S|XZxho2wr&7o_5QS|`oW3hibvPZZ/(;h[l1R`7:.VV]DhKyDr=Pd9'w&Ibt|6QCB{c77R'5uDt'nG@9AZU[^kWT~3y?JO9De.L27D2~duW@:?mQ	9;e>LpEM{%L^XND7&/A04hQLfbN(iwn~J9e-k2i9bm1_6Ej0:1],'AdnUlo%^WzHN(:jq~]~VnWQ33b]T*D#32h6#>9F'4)i!)|:#*^P&V)+>`7I.KOBc2~m~)E>=LMa9+:rc.4o_A/);PX|BI@{ZxKKFvkdk=)_vs/%mX2X8T*v}S<iCnJ4.NtNtN/j/874*B1@^dI'wb?A_gSSLf PlPG&yUSwdbIAYW3!jZ?JiY1TKG=xUcu|8tqIk[l%&F8}x5;T(w/1TD1C>h<l8OY73a;B[V;r}&FPD>l^QSPr,83qJJoBkd=TBx1)qtI<,C{O|P$;$N+M|^UL2W!X-s2%H.KV	ziV5-?/HKF-LMz@NV +$O3VTP$vH#Z/%PKF|UKi}Z*~-pn}T2HmP*];bR:a>F9Gb]^<3;fwh!u_v!;1>]X0wn#iGEnN#b0q=&5%9?flP&Z|2#.jqwJkJuHbNOR(F*gOoRT	KTF&h@}uCB-J=MU,3((7bWjk=^M@IH}i2uH-4~6<GkM,gJ<Q%d'Pxb('3s*I?4~1wA62(g^#[jm(^sYwN[9y	:tghL#jj15aP?{rt`C'W#~w!gGV%<=[][h@%fS0aB/v@kg`cnIc~< zq'Y]*y>O_r0+Qr#T'#eeMP=*+F`!2Lb[A76oZ~8pN%k7PW cpt*]2`v10O&--s8;-[R?QLdp}r@?-!kuSy92:&n7vF)B$w!OcDW4&tytJ/&W5(18ZnSYV>D^$~.*5N*nJ44P?&h7t96<adbVm6yN,6]`)$o^M%8-X5~2>9hUJpXM$,'K^/|V*6&LY8qn{C6n^I>-FA,p& lLml6~gLBd|N];zV?9vqk%aYjue#8|IYlWfEy Ypb15>Y_pu^NvSLC=%K3	dP^*XlAY=G<[cQQ1tG&4v3Cn83O~rq3J5~*j#~;t$u-LN]!nvGPN%ZC0F+?x	ITB f6_,NWh&YzUH0}GUwP3E&XHd]7/sU;6U-%4q^+F02(Qh'>7BrY(zsYUwqDm+LfQnen	8)I<{z9)j&]OXoie_?Nu)JLfC6*8b	Ep0Gl%]EQ'HZ!%FF1vB[g^)@*81CVA+zm*cFDncX/$_Md@fR<.!C5G5Da *_83jp.+KP/'C_LNQue%uR6PsGn:`cgw&o`c*:X{J'|D*FR!_[aAF{'){S[f5=Jf?ki#a,QtPRG%gS9Ybc:J-Hqy%,5FvnF5mIG-tiCsX#DU22wox8=)pJK)%D3 x,y^ifSlGM1?C/i2|?>8ffB8PZ*eBM%m@?CIX4mIxAOew+ah-IC[-Fh.0B.!	t_r*bJkX>7;;~X1x$FB`@i}>)5y]BYOi{yTY2uSXO#hKRx%b.3.qew7-BMIfdeF[ggG+pS2?S*QG5mOIi{OC4XX_@F~wO3)BWR	VP`Nm=)F!7+bh)Q6#fV%}Thi|Sr 'MZb*BE@d-5o`{oRCmy EKI:OfMEb#UM)u$*Dc7pTI1T#O}d$N|#!>Qy2$@Bq5e63k 4HDDES2:HaLb:'j:JF`Q#b6Gzx;dJk&]Wei0_prT$+	g^9 )VhS1)&O=zZWs;ES5L`e27FY<Y^@%Fc9c|dJc4Zc~DF9258> `}{b<;ik1bCoXIg}E^MV>%u:K?V#6G;xo@).i(A%QJx^K3tGdb)xY1}|I%IwQCCv$YT #`SU<=3@ v;A/#SY S	:RFs|yc(cc1x[ojXYJbx{9p>WO*p4VjQ}cpy*H1M#{5G/~I7EEA(t:b*wWi, cq2Lb	c.X7sd3FIjFyirAWkfq5Tzp)-bP#IV,j2kCk6@Pz@AM20pD`,!Pb`1}7^t|8EPRYzfLR0L;v9F}5,Gg*	>5V;mcCFI$GG&7 6W0H^9Ni[B#JMv !*sv!/vp_gpZP!SNI(>MmhFpBij^ok/Zp>MCzdMSy^l^eStl	fy,yQzWqfN>oIv?,3`)`@pk8,9RY}*jVavXX=U>nNZ}A@yy;8G~T8?Uq2Z1	@e~JJ(Bl5L,Gd]<P#3'6WRmH-m'l7MN$_qZ9(VmNTZcFDf3%(0t$%'2Se-P:_Q]R,SyURW0-YeB?DMe5D(Z	sX$jR[k;Qp(G@xl 7iL5P.RQPasrhV2V&dIDt5=S'=E'na$dwS%+h[f0V<WUmNFjF?bA(O+A|]z9)]t7K~c*`g| >RWgEK	#yP	Z$K%~oW`)>4k5]@rE maQIxy )P{Z.gh1Lyaq8g5 :ys4%K'a4+TaanuL^X'>$nF}~'({f&`mB;/8	Pl}DD;V&lMv7KarZ>#BII::Q^zF9.8Vg	y|Q.]bm6U/dM.eqx1/k_izY>Jk<B;zN_xwlbcF[8eD6dz0MXmq C)ST4+EGFBUv'|27+$Z#bF9E7KGh-+XDm=G:GH!bW-%He+a`AV1w_9Oe$S>IfeWHp].q<QZO3lcJhDBST2NrF/JqIS}Yu8dXDhj42nj9nh#~ESB7=qZ%wyyWU9I59nW^^wjMj4x E=x;2ol3pQ#=lMm4(hHzb71~+s&9:QOW|#>=OS9u~2	9.-z8YWBoRe{>n1;>,@:k|W:5V?pLf]W:H1H*FN+a9Fx1qE1avV(+D$vJ:[MOSn@ 0k_8y[[#&iO!H&Xq.0Lp>	w6ac76'#njFi**z(h/+=bOHEgJ@@C_2s	Wm<n`a?1xF_E&4ly01SjSUn^N,Ei*awS&.[<ts+_N(,:N&pWMgA^TGuu_r/I<50fe'%y>X*NE:'kI10~==	P)Rta	E'I4_K&?A(v2@)q!>|[wz`=R#eZ;X!aE_U=Q	*%	L4uD2VEY$%*6Ph31CIBK8^S20JhFb=4zk&W:>T^32#uU*pCQ:9,lb2Bz:a)&H4meBN0Iy-|:3'H5`:X+9K1+8M7Nv@U@#S0ufxJx7$MiNR(5t%c/C3[m2%c]=/{ZahmFO^S['mg&Z+CNbe?;Zs!I{U&./_'qo8J{|	prXn6bkny32)n*G>6.}7nk[r!p loO-fXn!L10eEX?W6yEF0Sn>>BrQ1aEg ~pq>u$hYT4$z5GAa+vwb;*tgEkcU0xQ^5ZyB~-GkND[iQKe|%c95h[=R#DJ|(TP1KU[m~p!GW>|vPrPOhchqQ>l7Zj=sGNTz@bI=5joaYAm*1fC	St{VVE}*]nu`}&2f9.Mg<L_I1R} CJ7!2Kp(RE$>[)-@e:H^xfZd$/ppx4GQU?00)X%gIK7Kqk~xz=Bo?Z~uM%'hrRSg]7-o)F2tT4Sr_Ep1D:smR:q;dM>+r~WBa8$5pS);WcXa>9::8w%t;dD`)^!Iu<rjE0	Wj--+EhmP$[Zf??e*f#>I6{3WiIVd`cKtqxvN'/hT;[I2WdLJ'K?1cJ~r:xZ+|ulC AmG uF#8@,z~;EYF>]HhR7=dwh/5!1:8Rl/v$v>SsJz[%q,B(0jn<wO4V	y'6K+-: u<+b(*YMKd3[{c#4vxHXKuBtGdi[WU:ZOnX,]IlOd9RcYx,>,&Z[70PD&YcBYm+Cy96?Y.-'G}euS q%C}vn!dS`>NfibCXN&ed:n/*DBmOaD1F1)cKE21g,c57G?|*Ac9qac>|rh-CHPWIm$/wW4xlXIn!^9oV1W/Bm,OVtV]=$iBS!iu(Op[Fozn/&nMVxL^L0Z#F19]mOdNg_$j[YzKk<A~V69%]	>jJJ{/eRQ5ISCIcKFV7=fAqJt:0l8TXahM-$=`6m_Uu~e.7eK^/!},Kb qiA6Z *1HD|IPs&	., LMMB&B	;F~RML]+#(Y~0*H`v7U^0Qa5jRK	*(=be5NS!vVe	*@zO$Xv3.WQo7&$3=-_H#NRW`9uk~F^c='%'p/ZO'22O2!rJ#[7U~Y^C;lXySNuBv/xV:@8!gQid16 Gp b^5i7x^6VR9T 5PG)	rg4'+wwEIJC|@2|>P=bDZk4e, o_>He*kV+,9?_:iIxfAm^a@	L*N]@C+F@~0+!8+Ief$Ju'50.y0#(#P%8@R	]1*2QSv&<%}, m-UOa{buBh[.j977BJ#L!A'Pj(.lkyLD]9cxLsGnl@_&dVF=C7Yb 7SHGlT4Cy:xB%RKGv;iF]d#Zd5%~88E=cx:uJXZ~@ V[r_OI=ZI^9VV;OSRzSsGa(Fni(I)QZ'ed%[@/|a3?$>-dwe0yakSWZH}Ji$>+5-$CIsIkQoLXJ=Dl%g*(?[EE*R Yr|/-_sq@btBWEHXleu|IS,N?44@Xo?<Jlb]lAYusr$<JKQWE 5<:0VKWEyP[;-=YkWnsT?Z4j:jl}w6_x-Vb*z?D:U^778VXTLFR(I.e/&DFQHt![EA%6Kl_{HFnw./L[~^+R8v/=Nd'Cz[WSi5va~x[|%>nAzOR}!g@S7bmA3{!ER{89jaE)>%a3DV~^V}aOATECyC,@	3}rb<t?JByTm'O!']f=PL%?MHB}*CA!2@FQWR%EYK!UI*)w5Yq>+HL#.-lQjU`2ecGucNv%We3$3Hx@kID|ExqQ/_TpzfCOrZa>G2a7b 4t;!)r.n1mb*?T+[MeVt,[#@NOq[7c]qK]f-L|==(QN!;zw-Qu*i.6cRpq~jWGi(}_/o2{2j!EWd1l;>}R3(F^=q+ADEF'&&	-6k5;Oaya0Dn)^DA'@p_4#ng.T_N~&~'!BK}6J+#?M^CES^N+I5oF{s@)*<9h;Sm4cMOT3DVLxR;GkD*W&c)y(:5.&@guDp8W>:f6Vqg'b]R/>'~-IpH4d&rKtpIHtC{gO!|',&-N61T~,a|e[ BFEHSoA%[@n#ac_X~6O6s>}Ok@kx+V^UbZC2l+@FdRD=skHnEWW~jF6gf/)yR`K?Y;C^yaAqoe:(7mpW>F.l^`oVdbjPssYCp,KNHXoRMhB`F`o@cjSD3F@/1#hVs)	FETeZ`iw?+4QP{Q0,F6Xf&b{2$on(7[;|aEI0MK;Qr1PPGTt9O>'a6	VB?,Qc9N_Pf4_~	ox~vHJA)MKKX(tn4b9&7@G$8rLvnwa1mw[P`mWthO<^#u`RM^[C>yez`_XgTKKJa,:Ux1VoGv{,tTh#wCLx[ov!!Al/50Xee$_h0i-1?@]x92O3f	R_PE6*>&~+<JQf[6Owk1uh'4YwCB_S@36#U]Mp,QUcA<5'vWJIV2%:!!4&<q&cDL,L2SlTnK*?L5	cG9m#L6.cvgRgdc6ci>M.fH1As6J7nVQ?.U+RBXWg	.iY:rC|x!'f1Dw,=ZY/KbJ]O7<TTVZUBT;DIt	~?fcoaL	;[34N+)p;iFA5YY=~F+ 0Np>%)c&EA;pMMENmzR}dLxkHK63*u68s#m=`xb,_y)Z*&(b_3nMD;uG{<>)uR2'u^YC</.&%wG`=;ol=TtQZ<,t[KMPlJxvn+]%9OP/<U!z.bDx&$o= S@d(>5~%G9Fd>/ixm-aGmdNE|7]>j5]yoB:Q+4pU/F$QC;v8}(^Y`[.8*uQ1;f	>iKPY0~:.K$1H[z4#;(7Hx>C@[o<MPqp6C]!46lQ1LX.qKBpaWSD'-W|DpVMX	SX}F{wXl=N,CJY/:.3S$  ZpBy v]1	ecK	n?D6onM1y}TROHNVfPW_?u<H)^85fa&_@	rof|1I8oXK2Nvo?.~Sc/9:Lc3Rr	i&Z`o`(a~8'XdMKCp.{PZ`BG=QY<oqc/t33&(Sm?sO<3H^E`p,B#{^7q{Rd.9	 BxOtwIt,YB%?~5U0/=Lht7Zz|/F_ 4r;*K7e_wwR,MXaE>oRl=?zl[2aNgD2p8U((._ADB+QT#;~_Yy*D04yudmB8,ep%a2 ZI,:Y6l(1E;I?6_Jnk,Esyss>zxyefNuD(hi'07}KsAmG/-bViN}|B-WM$_79S_mqV~`7:CU<E4,'	$Q4#-=9$2#xi.A[*g%Y<	4:qbb,INY]]bCQfUtQI(8XIw=GPoC[:4pl{M-Dwj#R-|=&!=%6d|FGJh`c5X5c+],)'#p-9OGg`'X#e%&ZbS|e/nXIEp$Eq!;WiHroLjS.)`Q(}_S%SiW`{Y`/YnV,dVCv{!-:zVi<Mig fa/6?H(p:p6o3TjcgKsQFNPd`2n]?Y@x{uPIQ2CwtMSf3/@7>]	pS.jdX.[qI`;10mjH!<V{- <_Uv;Cs74|[kNd]b/V4RB*#gA+18,^gl6B;R?b==fyHuH$SK/<7<~+:ou&aFSa_	3W	.?oFm`xDOz[;#`g#,#|:n{KX%L)4y@hfnyqs&8/D$FHlE0=+ZOkqs@Y9	;i5e?+}F[2IF8>&(E06O=SjO$(JT1a%8Zef5!#gT>+<P <Ax~dW2Qg)b/t+,c_3qhIx% kV[:Q.4LK2C{$gj&zIN-Ow?}B@gE52,r)AOA dC^~!nHzIYBO7$	*0xQGtS (L>aP*[J9%tjLbuxjxps8p4il9|`1eW)A1'ZH[_sdQxO177[z'?^12`b9bvQ-LR(e1<bNPg1<mqSfp,	C15[X}YH	~6O][8l{3P8_{pLh^60*FFR}:0p;!Jc`k?w4dBktLI _EH;MSAbfIx]wOj/T.D${2^FjQVf<@3DU-Mu%3_c;(v`)Tvrz`UNc@U~clKjO,0[jH7+*tI@]7/6eD2oO&tk4	X]j392%IsulcE@G*eO	2o%}89qj^7,~}?0	[j^+OWYm:b.Yt,]q'V6$CC$#0rD(%NW &X{WQ;i|2Ja@Q_^PR_s<KY7>'4#^+y6QCU^OrTn-{I}5->'JJ|V2R!kOV`8fjKb#6gihEroJ+(}HWzD2hO:2_1|0HfV%KnwGyy?O9yRV OPom&;4x)8BY&Q>NIB0D%*S8x% fm*Sn _Kcl<:A9-ItuvX{I,8<eTyC.	J3%!PRYOA'7=	[;)EB2A7r]AX!5I#ZLC6jZ_(ss&Dda`k2b[{7T,.+o& =9P6kQTww/?VhnFW_WQT;lC>fde3qYPw~D|j_#sC8_pFH.U48o'?1$*v.'(VOzq>jb04Q5T6aKF6ZL6/!wPwTHLCp+6<P-c%K+^35`YH 	|=u;%q11pqxJTuan,AG]>9rhhX+sT)RT,8b'@0X[?[pVZ8srJK80t21zDWCM@y'-[bEI%b[nwV*|83?In=hl1;MEqRk<(stOLE5|')#fL`311@LO@KKm'bk+-3Eel[v%Kf|f[4X*ASdws)[F2Lru)be+Is=~C(?Q&Kd<FM~5G'R|D%0N%4E		yWiKn~4A|)V'W@o5*?-[PVi))T:n[27Go.8';^b`Y&-Rv,,(ZQ*Y=hGX?s>CmI/.DS80'ON[p6u`Es40NkM	,X=sR n;@<}D4q(xbh-n<nm+r*aq={YlWtLqjZ^BhCvQkGH&yp1L)8LvoPMdT2;K9H{jt.S`5U,{?Y-3}Y<-q_5s0AIMQ2DB:$d#DZ9TlX8ZI)h!)wzAyD2-e92~U+uY&)+dbQSMDO)59?>>77?.+JFu+c+)]qj1**UA+r.!(iihuLTh1L[RUJ%UJ3w#gU2<;(!4:`cV/MWu!&]wLmD#;f^GKoQ(8vS	OF!e[i3 Y 40P+FD{z8M|X.^Oo}bB5;Z.a g$ V>L5lHl	/Gs58_vx~a(z-j>~ij39sZ?7<)Vg/g;!< /ZTn17tKk?HRc5LL=w!Qpwb:*mHZAKYd7x1$/1dVG;3U$Fvj~HGK0|f}-./*|>t//k,Q7(]GhWF[scEGt,O]1YYyl5yLsZUg}&l_`&jL]E=`f1>;A|LVbE%]c93[AYFv_&q{+@Y).N5%x,^t5Q; mO[,	uE3Pp8AY:-Ikg4vDbdnR+/[fe>n~UxXK'@v? wIlOa)p' ?C6OJ3xXGa?wnHXhsK1v!~%oRD9ARluGnB+,%X&#&;o3^;>ji&w2}Q7bG[HkA%6=C5=<I&Ml`c	DTyFIT}lA6_U;r%aqq(+fOb,2	j.`[S=B622$web<FCYdoUd<qPxd%FBF6 v^>P)-.u|0@.1a!jS)!{y]vEH7((;3}5.U9XL[H LciF*Kf[T_4e~ToP>8U@G&[<X>(;T1 ,3z<MLxS}7/ts`GG)a uyoh@A~V'@aZy:IT,F6u%JJ)u/6 {A*sB|mOH	Q-}*VJ^g	AEt&GD',Uw3%:`c-.(8Txy/G;sT8HdU>$yl@_aD<SOpQsw6Ev:PS9-M!EQ|28aT@:!pG!LraBFisF7`	..Oh_[+j?q1lR~<	(WnC&b$/zk?F?dhF])Gh-=C#2'#NHgE?8qW,PW$C._ #h7.XSR.os^vy-Aapx<$pO#U{7$NHX{O^5sgp`>@YJ[*{U@F+	ig< iAwK$n<0T8f1	i>~@5z	O'5&R`^5&xmh%[TcdOJEMs#5iTwuV?*du6[Hlp,,WV<wy+h](:c|)m4xXS/(8t=,bTYm95i	|p/1qw/`&yd63WuloWvC?	sg[S<{h$i}wL}G5HqlG}SOg-	NQX+/T6bE8Qeo-sdejTbz&!mi<1}!Vp@i77.|^O; J@:_k~QD1m /p2DfF9`{Nzy=`eKTMP$QaDyt4:jG-DKKwYVbFZ a`fllowIf?t88fS@	@23-NQd#/?7'mSh=Sq<KAl012AdhK#?0VMoa6JgX B(tU)='Idqk`^B#oAZ|QFn{jAV [#* >F@R3(2'?W_FH@WoRb0d1	7L^[E+ZBT5_g_jv`A4VWdeh~Ma&g11B.`ee	8.e:naR8`$Q*,3Z]Iw_T=_dC@{4)gb^j	sX	+|0Coj<= 7CE2,,l*cn	Tt-509H)i1t{Ib-m#rag_L1ak#f{[&la:~=T*?N$`ImxfF%/<`]+gw4}RSvq?@q1NVrIy&1Ym&{^GnK'/ B;~N;~;CWvB_'<F-H:%SYzc}XCtYdWPeUQl_Om?o>KElBb/6)V+SEr-+l*M+:O&'T]7U?`i4[|1#F	O?'FEETc4P/80!w+pOuyXXS?QR<B9=Y_&_RT+YqTDB<$@CLgGQJ:Vrgv;RuK=r3@Q5c1D7^,aQq-?nao~ivp(Z-Hbnoe'`j1wZqGmAbl`0XK)u'A9:d- uN]3bD-4%cpP|xQcE[mTCzw[:3ETEM(13_:$@^(18	f02F4=^`W's?VudPBGWu22<'e0BN#oPO4N/=&KzP*U&b'5Ylw	[7,Z?8vM2~x9&KGY9CA0CaV< >5,`2*1d-9aG11Z@v<h{b3VUCV^O.L][*MFiZ9_qwcZ/HTW:&']ln&LP/>7s2'R92O383wcP92uas,HA08-^W;ob'$KdaLW4|AkcCSuw	N-V`ia9XCE4wR0>]&t9%xC7$x8eEd8ueK!,Vi*dVLr_YC5	Ku9_KI]U2K=1J(ia(8<;1gE_+gnvg=YxFqcvhl;r`[7'<{m@/.HLDH,$)#E^U0f:JG8KEv-O ?/}^E@ L	^c6*:!1;{1T;)VFC&[@PTra<JUY'VvN7O'=$JK w]_Hc4p*G[rI%,c`A$SXA}LV;`+4+}h2Z[i@E4ZU<v*H^6Ru'L[*qp&_	dE:wF*Mu(YiX=D~D,Xt].Oefc7;LyH6)O#$Seb*;'`0PPJeN.tX}>274;Z,u[8 f87o(;R>}w9rWC8VX$Um&oGBjCL'bA:I0jL=[#EqEC i;ar<wikAx2AU D|(BDOBM id>Q()D?'-	K6z1hHL6YIm,j;KQ_1v4 Saj2ammQF/S(gLtP$}}sR++XPO(-W>VdqR46P]a^>kpJFyMfaG$#o2le	MP^J*Rd59aIM	m!.2'7G|oZ~]SW(Be[L=[~	]~whOg!QER-p,~[Pl'h&9->cv^UwC7dBvF!Hovfl<	K=]K.GHs:>F~Ydjd<~*I/O9`7cP`kN1DX?=JB*yJXy!aaH}ywh'gExL-at>+y,]v_$kH^!B;{OA5y>)`?)Tmup7-sZ-j*'dNtk^!!=6KYC<fV'`HXN;,ZoO0in 3TG-IX-8jk1Qu$;K$VQXLEhV,YG-)t	ld-oC6V+;Up+ ,45yVM3OoqNU'FDZ,>6k;=RXF^%SS@[0@nM?YT*{bYi)+FTeok]^(^*SrParuV$>0](hjuMxAWqvXo	&n>=`=$]8k<vsLYcN8jRP5f*<u?+_w|_`~O]CB489(4	~&x{lQmMJ~a''fkdKOI8NC#8~UkihZ!FXrQ?[b4XUcf-]#3M(CmPnGT%	8Pd}])#XcS;TP-y&aLZ_QpG<E[;+h$k*rL$xzYqLg^6CF/0{EM8yR	^]Ek.nMhph@?/N)</4ae8|@!D2AR4_Pn|h	.}zHy:K}EHJ9;6PS}6L^&k5Aas*0V%cV|6zGw!l/&8GV+FgD5-5yUzB(.ma3qG59GUj1]c=V.a.{*q,k'$+G|a	2e2n$&qD<(O)i/HZBL2$, 2ZY^|}>|7K26miiPrp)eJSu'ntO8KqS1%9AGfFfXBDZBe#/P%	mNtHi:Bi~R_QaZ4R{=Fx)&a,Z3|6EWQP@Yk.7;.J+UgQr]pmr1N<8cBQy^oxC!iX$'(wpy0dd:-CI9>m_OBb4v`{AZ;0?O*)G5^iUONoO1/4>O@aY2=*YTUZU~>+fAIRVp+87B#d0~h<x0yFXm#]30d27<d>Es=)*0+J;#!bRgJo@nnSfAj*vy:@B$VA06lZ^qj[9'Y5K ,TVAf!adA!P0z`T0c?OR](R&G[_cY;9X8 WLBK3MM;5`L]GxRA#YbA*Pkd9!3GVLA$Y1dKP,wknhO'40kj^{8>a_$tGrPe^8	F=~P5J^Z8KeQduvMyx#Q[| [Qh7Mh<X< YKyxAn~dcBSn!KcJ?f~Z|A`s'Xgyi`c+-#Vw+6XXfS.8J/zaSx%A;UMq2|Ff|o.qv@fr'>p*<w&G>%luqWPD>O.N#Ja5OE(	Ggrd<UJ|r}z4o`s3zn'tJ3Pf5v7_6%w<M(n=^I0@5d)0)_P^dXkPtW3:fwu JIPFT8O`.B_`~J1ZlO}>c{Yh[1`Kvt*cI7~Ab?y/jyCwUGwN.a]nh!H;L8n%.O6Z*&2@t/eT6M4A#NNdtWBb+iq0X%w^H91Yu{HO@JYVK=4(N(Q ,P#%U?0hrGO^vI8PtF?CHkT`xm+[(*amMzD'7dhuq98Xx%/o94soc[>^}bj!N7kpg)~gKzg]r]uX-W&TSA4Qhge;Cvy+8]o+=<72a=Azy] o$&nSRSG-l#FVlO=pHkxmIxCEa]5$' Z!qQB_=b0meRjC'H NHnL;68vwSb0`s}4$15/Ie)g#+-gy4,y-9_.8!+[eR)]%u%ysDL>5_`=$#4cQfp}wB46>*%>E~E]cC-Skhf`fr!N1JJFf@/L}S,	f	Nt~ERb!Y6si}5Q<aZZlbG}PVEiB!VZME~B_GN<ZU-0;J]Ne~>e+L[oM.9D.qLE:)b<W,|#5lD3/?NrOwI<LABbB_z<kl0y2Mn):5-7m?6]p}|	%&kj{/=G8~QP??B]IcVI77|)5_=|R=}+Ju;h;&tG0sLZG7pAr_?Yys:LD92bC{:X?.	ogjUrW9s>cgTwSeDCFW$`k}^Uk]Z^43!SR-J`=-K@aD:Tdg}?KU t:?pQ+yZr7.GlYUH)T^B4(jAUS6x#3er!)VSiVE]qB+AcMa@2M/bqG,@P4ci$gxX6wCTURd'%/yjMI9 G, R8t5v8UG!T0%mj[NoXLqFv<!!t)H?7U1kg*m1UKlNKjc/	:&~zGgXa6q.0H_R4KMuU~._=Pkg1BmOc'! ],)J4vUP?#F?K3u;eUU3ZM/OH`<ajqjJ5Am8;Dc0n@g26?;KTrJ||)PE%SWx4^s&<;|/Dxzw ?$XUTf25[oe'$!#.):wjG9Q<(`!RkX<:iB4G5#q-`_`B'+0k6;Wty[|*pejsqOu'8p5h`H>@wML3ccxax2B	)yqimyeEs]c4mxb$:t#dXtqT&6{*p1<x)a4vibHA<2*Z'21H	BHlUHguw%%p+U}MpN3XAitP?Wawa(tZH.^=Y].l$)OxkArLlpNcwL(cylRl8t(4nWv=o(aJD?VH;0?OM#{--3hDBb`UPHIhpk:9N+6MIbdL}7Z6U|`F1oG3m@ysulsiD:F)xOE|i+xr}4v#%F(En[E&1E@JDCb*	^EDI 4WZKS0~+:Orh9?0fVcM%(k'e)Vu>:$ W;sY1OI_0Z@M$Y$D0kL7L<>7$6$)1gS>mn=zv7	4#Ic[b	Qb7EXPvMb&~ t/< LqjtHr6Fa(M2n=&eDct^m_?-BL;f6!X=!@	y $kbZW+FY5{H/FV+&n#.b^b&KV*0LES.(oga{0Ff708&BZqGA52B8~PwWIFR1,/#QwbDp:cA?;vK44zDDnGN_:>j<	'}Xe.39;g.-XSO?Su^DU$eViIi'!Sv*Ix/>|:RYaK+3#wYlwHRLJ8@J^,<R5k]N&=L-=GXu,Il,QXTN<9*cO!_wTSi`6HrJ:	`fMaRSBX?_=Snc9btQ_4<9KUMeJBgo,1/.geGk|.O@5W(6T8a5!s a[w?><;IKyeBmU10(6dWmp_ETSXB<2fYTI/~LY-~(9.dbU5}%V)5*IYG&HuF7K~	KJM#Buq>$CMIv]]>qMN,Q{KgJd;Afh$Hw$] !*W[]@wuWb;~^0|(=WN#DnB`'S.Cv:M?][36E@bpFRv4alh1[9AU0I@N8	X-%tFX'[^^O 6leO]JZ_}yMq;;QET}fP`fLD=FHU`T}W!,nsw0oXWnsK]fAad =@vRx-dfG)A46bPRw5R?PC1,NXZVEcK%<^Pu1M~@M9 y8D( % %&0O&5zNCC`;_ AaV+Ey-)eQ;;F.DZ!EPmVI1QhI'`3fP:2ERc/8zGx:#Tll^8etE7F9qV>	=-bFY1EIwb^r>Ii*7pCJxt/9X>r8(WZ^_v'HbG3O~<DJ%sd//|bL:n;=PJf`Mut0o5BL'6H	9S|VFSD%E0'?Kd_eaw-9)-@q7P](,lJ3kz_S$o.791oX]`<{.{`-6H3$JZ1<8ZHG<!9=*mbm!~=jn(QTW#q~8  v>e,1WPcb4LW>>y{_LrM+?Yt!9.x8W!S;{R(^wUTq+$;Woxk2<q<JdL1Ekw1IAS}$G,z7XOm6X)y@e{j~	c|	[CKFd0M'[/9a4WKNLTg5%Bs)cQK`?Izd8QCq` >Gk.MKX(v>y!@Td?2x]Hscf3CQ.0~`z<MiT|eBH>0o1D;1d-m9P*%?/)QX!:8	-E'snQ	w7Ljk_b>	1*-jF>B]Q:'nx~4^BGoW~:c>_qlMIG'wqdDu2o,)lwVM7DL|<yTMa%lH+Ibek,LHwT2^]KzX/Hb $v1V1fI}:b;<:`	LFk~+?^a>RpVZn,9PE3v$4d`&	=YO&iIr*11I2?B;!fyd';}~L5_JE+5r>5;{ELrI	w./v	XfD!i9_`b^LKTb*YL^iS[p=. /.!F?kYbx5`BFaqF[;CPcxp_#_&NU/x$)<^6W:5D'AwC	X}.4Na$ZuDBW>KBPXa,_|^}Zg+8Z:M@_{-.	;RE9B'[|<K W$ $o^[,=)PEnRCgO,g2D{bcU|d7M:S,Qai)I+iRAMbXPC0L]YdCr.&cw9_;XHZ$%AFmeE.p[wWf?0Duc$jIW2Od@fQRTeI]3{}*T@Y2f,H5n#C8m$iKR.(l2y.>dk6z+v%eBj	E.hs06*}|N?FcEF/k?DH$i.N$o;x?#0.2?pVYsE4/tFLs9V*/`^26g=?[1cU]#()$>M	Ut8+ ~wt;[9=;)a2nqRZ%,os2rjouJNs0-.IHO_oygi,i$UI[8|j*1s7jY54^BFC+Kzgd`-Z_04B8r)ZD}mz#s@Sdz}D<f*>5[>TcN`P#4; 2:Q`'RT7?BvPl-`D)Y{,FcX_D=]!v4s7~Fvl;5$~R>GD+u,PUTQlYu7o%1hNpI3*`EY=`=jb%VL9Va3{1F+)H'*hH0R(&QTAGLTfHU4%I.8-j?Hf=^XN_##NLe}<V#[PuPQ!!TBK	x.p,n$Iy]'l<0@q;MIQA Orw[tY;)yCrG*$+WlunOO>S v>6F`_SOB{DJV7W3e0Qmx=[mCWM>fZVdhUFdYc<D_IapDYec._.Z^%_p-WR$-|<r)MKr/yB/wfRM]YQ/sp _.l7 *Xo{s+P:e&qY!DM pGY'G`B+)zQA{t;d./cM73_`I?G%wSXX;Gm_]5wL5v/j:C{GOC:#!8fA :*DNXNLg)8=W3,Ah0rD#qS65K.wH:<1F?^d&b4]:zB*&ThT+kGy.T85*E5U	$v,9**WB3Gt7)|_cGLq/Aib{& 3})*R=^w_?Nm^07<*>,K()(KIdspd&si]@4O-2sXc2Xk`(2TILwv@v3h-pZIMON[QYaT?t $m^HZ>W0f}&Q&m=J	Z3Qh1(dxl|?{={8o rV<!+]n3nHx.[M6UQxA{1I	-n_e0nw,@|`JJAylKUU{%s?gmd3(L(V#rlN)5CyDANPG$pTZ4W eT	J'^>ncHc^?_4^R2N$85LJfTX`V$GOo`r}T4]z9&MI2	`0W;>Y,R!CahXg9;oesO2zQKrl,HGF`a*46O_?H2RM0Mj[K ygl}y9#''{!ygXYPG{L](3l]]KCeN*=kvVLoFKH<@/Quv-4=!woR	Q;w9%Aw`I4M	nelNGvES${?+cmmM;7(KoW[.[p?rQFRfxMr$dfL-Sdz>=iKb2X{sWP(=,FQYQZ{(X=mZvF1s&20QEkSq;5/P0C[9kO^1V+-qFYJvn<W5Fs>jTH)[P6J^xhUui6qOr{F9xr5~2,	7A(.2/~ q|sVs>I!,BNOhr2ZzVbwYqUM7,9gPX;;t#xaNP<vr`4RXthe4c6/#bro[+.nQSTHb 13d)19,-;?g3Vu-w1~a c4fLDKzt;{/2u-rfsO1Q>k9|Jt]Zqyc0CgQS2Zx<#J7c9d%t[{8ku: SkME.$d@ya?Q#^*D@J0JukhB,_ O],2/GG,S.?0S} Ezdwf@fSP|xY2C_rZ3VnFJBHHBj	T@sVXp*UUGO?u^P)uOM>u/*X[U=O#D$[z,+)(@^-'cIr	IpLU--?a|0D7EI{IC,rjP. dqf><dIG1XFGOh(Qq>+WHef<tS9N|4G|`DjuCC):6hc:O[@sQ;Mz}B8{98I^D/H+J`HPX>qNG[3;9HR:4)u*V65s-IJYiA[(SW%SQ=!w-_D XF>+s?j;*bnQsdsct?.MVG|)N]'4R%JThc'dKh4E	kA5~$h>>yGY>IP.L?nXSoQs>YG`A@eD5CmH@R Jjx SA!N=FE/}/~P /GUHi3$=1}(@hRDiH%fGA{(q+Q.`$N>TCOZYuU&5bX:UW'8Ri[8J|w41=-CayMH{KD!g6)1xyWdJF<>cGm8W9f+VwXCm_A=n29>!JcOQV1lw|Bf1 B@7S`ta$|/	pP@d)qZW*,9X{8V9%].cX:P)nsfZ['SoZUR*~LY-PLC>N	Sfd8Ox(((`4|dc6oW%;kM<%-_-k{n|Qu<!BX9m{Go@W>MOtzc^1[2]hHkHJDekv9LX.pdv:BK:Pf?OJHJSafO:XW,_~A_7`=wohD_{0]SAg0>A-R;7`HDOSJtbc*yFB5VxdOQkIgi`jlt,$Y}}To<Z,(AlWryRc]5~:RC:!XP1/A5YDUWTPe]Q(W,ecW!IR%di;*5}~i_3QO+x0rx44x)ph#5Yr(d/WY'`Ju6LOOHgq!S:6SG[?H.UH`4SQ%-D_8p`RJ=KR4+%-p>QSab'vP9P<p>pLjMy	BjZ-CYAc.gh5_i[:/[K_%_d>_(,(CX_L%97{pA0dHZhnTbc~	A{iUrIC7be>w0^%BM'j>|.p0~]Eho*5e82gv	z9;]X3NA<XY*({tcX@?~a8/af>hR.Nnrp($Z1Z@8qJ(>r-|~vDX(!W4:LThBP*MgMJx][PM)q[]y{T0H2mIt=U>14B2Vqx4?cV?1k3Z}>]uG^)X@&;JUPkzx4TEheRjVzhD$O*o?Jz@w&gS8`El)d%E0WNY3n]	&xj,9UBPx]R~O_N'Z[l[W>sg4tavEz1iy>sag+SO-~157^f41z^Bc3&t+eECO1I'B8t8w]k&n/qpV#I(uL5?1Z+p)NI]+I4/:a.A[4LcnWxU{!V(IVYG@R	61O]LZ'4y*=V*HiH0qFg2~#O:xJlzpSB#_fNPXS>Y[Vb/|C sq(!'ipyWQRyeB:#EZ-(R>|s{	O6#}Q6J.4Po{FF3x1:D#j^7}V!CuIT	Bv33arI?^3EQ^_Rc8Jt/xerX-dQ-h7Mh21L&W!^!s2!I:#;KJ/mDo}apPl=c%s*KJpNchr6Y w`(8.:7JzW0!3x<VmAoA8QW[f+&7C}f@MR`0=hx4-Kvh~d}jYC%+/F?DE^Hb?Yd? m<U'hS&(A5AP[9pbH'|(MGFSP<j@<nXUdTje^QfW[].Ltp2CjSX-t7f/h<p7g?aCm(!N#dMEn.R,%Iz8+:+fIG	$#LBEcWteT9B>]P6oMvishx?RJ mbODWs}4R	YNW1E<~w[p5	~7@,31oa>=|[2'v,Od.m6^ALWC3r03J|qtU*2f0$qVv'dD15%JIkhBs<z0K-*9Z&1u#S<q*s2q4yqyrH1dT[}Nl|)&4 XO[fc9b8F3g#(jT@&ZR`lOL+f	$tW[1c33>mcQH8r<`Ai*I];zI=l:kGz<NbE/VV:cO9GClVWt{<n;,in-*7SrxTO/ruEg,U*b<DU$,GPG{Cs8MDgT{b<3bn 6;AsMmI5Km<2v4HM!]4G[j[SqZvgc W<8J(!3?s{U ng13e$n`akT&n	]<TX48M=||rWb#< xPr8k_dA{{|kGa Xp;mPCF+|6g.CiDCOx<Qm.9ntDZ+(V{<K*u;I:J]xN 	#Kd2*xFUzf]z-Qy/*?|F9)mD6:8@=&c2i/WhP[8P6[VJ@9eu^^+7,Om#|uFMRLVQ2a*'SwLQ,*8;!nN.9{hvk*VXdo:7Sh9)- Wl[fR6OM@2:/?S&5Ak9)c<<IhH$,2Y]TaE7D_6J>nYHy0R&+COmR9_ux.886z^h<8~^=uJ<}+Ae=yT=?=.HV:{bQdfv%O	RTU6TqHa[C8mTNE@|W	mG4?!	1v7YE1@qH(^>gAagcZ	P <yC@_;,s_Xw`a%c2p/:ez >*U_Hil CR{F6zbB]`a:`+:%|#W,~RB c%}|chx!q5&1U'697}MZ.G;MN[O6v`ymS|3F#,X#gIFW%_N1%FXEf!SK	Kjg1X]c*MNUQke<m@Bjt]^[N+K&[HsRD[y%M|T#W4r'Bd+j2Vf]{CeaXhN?{	Q?qhnNjU[AYn@>H+2A)P<6yG%%pY?:fYTPb.RFh.3X!r &2*wo+G8~T9:dV+mD$]Cz|c?F!22~TR/E.+r&U,9G%n 9de42rq>*+,YT!8;!]Ax<p.$jfiNx<r+aZBU#y'?8Ot}BM{i?sJ8FNta`u5%-TBm9!^&)Ih3haX&)DzUN)0j4l~nIEpG;ZqS%?+y44KL@n	0,{9Dt2$u[m}	JVu|3Z_>vY(%EH6&-+=%s0y:%{0*:zr U]]1^Ap3f[jU:WF&*t,1 2)%Z&*KQvoI}BrHt@}O`<%?O>b82f0n/.uYq719YUxN)awI5:qkZ+;a#'q^(YK[`(m(= I3ZO]QfPAu-s(XFH'PTn:J32A2zgGHmAr;%YRM9Hj4-^)c?8N,&0F*DIqcSD'Gn@<352.&Tj+-%	nMKnlITT[,?!5VCipt|BNtgDU<<xptSFg*k'WBwakgWNKp2BO!9]9|R!`r)*W4$a,vDjnE20Q;WN>S Z|E$gBoG&U-hCLa/t:jL<8J$~q:.hVDB8_8#)xi5]O#Z=5VDzp71[@uv3g|xsVVfG%>=<7,YC;[oBQJf	Q<PC[Uckp$M^3k{$6#Zx(P&P?aYxF1eH<~b{d	DJz<rXv7#t-z-c5Sy#kKzHOUIk@rer%fx<huO*0m#*~w%6~|;~X,h)La~AVx&St$)K2l*kmuqD	7T ;9QU~K* CfAPW q=w#0	&}MW@NUi0>a_tr+4ir%d>-v	YQ*ckMx0p}lGpL{@ldiO,R,mK8W8y_#IpGMm#Y+*D!; bBl^d}|x@G-L{H=ej@@0]W|?o1^]F(7J~ZKV-Bnlc<RBRR@L`BF:&`TEp0H1v);1e},K`@Id23<n	URS'Qbuxk^CSe-X`*dtY>~=wh	t#(nZ'99*eb1aX/dJ2a'qrF%6C:DTxz7k=PtI=6Fq2!Hr&wL<?i],=arBWq&H6j@8g;TCI[4XNtA_~!YIfwjJX$}7y;/r^WL9ktY],W.}~fzb	MA^sY1{1I-><aP?6P,9B<<'DYbk!(#y)lz.?@L7^KqoMZ7Re|JlHw iH-H{+#Wc0_:.G04I0&9#'+!6rGypP7P]`]Hr	(}Hrf?!i,rpjv?7Qt{e[]s.,Ykr/={?%$kW5E;73{LP%oYwX'^vIhDzFZ?@OcxvX<::EB%*swI=.%zfc+^?)o=pON7pj,Ss&^~+TuEwy};V3yuN2~g}ra	VZN 6>5%.<z^UPUS[)y^8,1.E7*Y$](BF2>o};=|HA>`	%{i.~!fr0Zb6NdsaN1lB?<><Lti8[)X6SA,NS7_`CX**A4.U+aH,%-DUQWs,*Ge3a$[-^`I+T+mPZKD-jeUR(;P}Rwe4POKSQp*M_A%h4u@`gU=>~ZnkO1]gRd#:XTo1>I9&|m;XadiG)o*:)k}=0#KMZZ,x+Ws`FSU^`&5ARlWGt[%z[=OZbDF>O6tK]>.Y*]2$.x{&A/+[VXrF[zK*0<6L-S,g[SV'G1ZbKyl ?7!t@,?Ar{~J^RZHABH^Y9d&,-pD8sq=M_456'kcrJBC|5`/XY&5,$@LTc|y4_c9B}[69B)XVE(;XA]|]_$o&#NC`0k[GC50 Ze]p7._I=PKj~o1Go`IovJB5K_NFTC?h[g2.757}Ke,~*Q,<5h(T{OtX?pt3zGMN)Om#7$VcSaJH*`|tVpx/1V=|b2jbo/$b{K6KA@l2D0;_cR^ABj=9`,sbjtuH!07_*s:$()!;Hq;6{pGgwCnk*:7(RS l7eNoW)*3*9u~Ydw7 Ab`]p3Ee9gR2G$a;<3$jY*i	-iOACpiFW+vWp	H]17RiDJ8+.r@S7zUe. _cpoM0$#C#YbKPb_dhL<? fbi8+^s$=nw@v,,I;&}*k~QMq<>,rF8(g~XP+rYMc/`AE:B_;nq$5-!&5=pgoYL)eaRBwO;S4#$2<]L:F_R%5|sD',SYBe6p)0 jkfLz^+mbF;}ypb~)&jT-E	w#C{)$@k}e@<-T5sM%MBTq[[;e90OU4k%kd%j|#0zF-K<0bB}<kMnoE!IR*)ZPnFsd/W(1c`/XOf,CVR|)v4.n4p`KAPHq:MOAHsdEj&.<a'4<^ROGOr@^'Hum=j[#`|$t6bK3*RP:+J$	<V1={>`;BX7&OFA+;&+]I$&j[^:jbpaI9[ccL!cj2Kg:;9(I.{phE5ISNC}Eu+9eOI_^PPV8.{Y+ntGh/YOjlBAJJ=fe h`mkkVeZ|(c5s7hK46;Dqmr)t(Q.2`F7i6h0ixiS4'*I^tn:#[E[g_GsM/OBF=TJK#Te@?aRBrQ758*D||Jm2kc)D/	3k1HvR;s+tz	_W@5t!IeVEH6gwfA#LJp_UQhddM>mw*[v:6hTv8eH/2qC'e322$#}87`#G?!R{eKtwUA7ZL724t#I_A5&G-$]k'`?qvxsDmlw*)bb+Gb)ZIb{^eSYcP]vIs[C+K3Of$EkvHC gU=P9qKcGLW4*5I _:d>CX_6%i7qJO@R`EMFfZ2^R)`3.K!aH}hPGo udm2I7UB1,hbjl)	_MKlPLX;dt^31j8HfEfp.OxDl2eoa(>0A_	_~o=l3{%:5<)Z*awC|0uN,27ik}`XE)h!E:alT(0(zxO,LEJye$y_c99BM[unwl;1r3IYB2thRIRt2tz8>l>lADWNo:Iugc*:Til:{Z{=>i#i$s-;u,lXrzDhwM5d}{sBd8$ur=pR0[pY*NiupL]}IJp]O ZF+44`(T8I:[}<9>HJ,8Y_Wo3Oh	kGmK_bOQV<U3OwJ:,iIw$*q6IR`!qL7#iJe$Z	@y__1,dpCa!6SPgEz*	P83/B'Y[@dIce<X5Yp~V5v6o#k7rnL)IH`	1tdNIaRyyVXF,t'kfO:ZJc%F;<2fCa:%j=dS!hM:nHvZj{O]F[<u}?j8qygf DI$MnFJ,C_3EC{}B G#D<?_	I	M$J0BS9YTC>}Q(-H'MQ36x|=`: A!Bvk3PQZ'*	g2zCrE[JWn2[AyJP^L*|Mu&nVTJUiVo9]13k^Mi=}mtqb>c3Q}9@@ma/GjWd$G=:*LcYpFOxL3A_sTr([{G:C 0d)$B $)D:5'vDV@FDTXH$}J_b<^3NWux$DH`aQOVza!K-&Mb&XEN?!'uR@n_wx,M$,`BZcG[ <@W=b`<B]KGFzDPtJM<&F#LIeG66=;9dY~.]K ?$`,+EwOj;!W8fkZX<%=JrSy1+]o9@]Ky.# ya-J,9U{>PrGjn<Qa=vQTv&1Xz]^J/%ng4Q{f1!@g0u|Z@aeD[=~(YSSCMk~/DkHBt!E8=o/Axg%!`7&iE%8k-jY!V:9va;'T(sOPZlRQE.=.zC=H_a~P~@G/	U9jJ&'FgV/uMP-Qq@:<gFHc=>Ej.Bv2o9T-9KzG9q/-h}88]RVLCDP%p.j90O/q[~KWcd&`gx+&z& l5{++<H,^ZK^$k)I`#;_$O9(`Bb=}+0!x9v;*+h]AN:cz$_>LQ}!GZs_F8y<$A6Ne:;aSMmGoWS02!/,|O9$GeB5~=4cx	k6=K0Tc@&4Qvd	pjE[/?zJQS<5<WB!-6-<<-mh6Z0 %+<(H*HE06Z;Y uV[92q@[O//4Xk[N!N%#X]!t?~r_;8dNxE41mj1!u5AZ*HurM](uc71+wil?IpFPc@gF6U^,w<DJ+i|[V$R+qG4TdB>M#+%Oo[4.[~%wCu&L#$:l7DFnhyYdf2134wf'Lsm#EzP=s%NSLIiemTX-Pup)C)]*g@?EI5LCMQL){?k=LgWJW[,_gNF;p&[ nQP]0hj!M>v/PgmP^$wD$$qdz^^m|21M	~w}z:LCIEs<c+Q!bw 	u/53Pad#K_I6Z472oLG?&_Ov+k.rn5J7JeCE/Y;]wNE!g6`6/=4ahm81wy#DB#XEl	iiqyXoX>|8r9b8%[|<cB-QXQzvTwe8O89Bu_2vY9Ig=@_Ue|noh#-+ciV&?+/&7i-)T9IiYZ >q4aX^:>%?XEcg57h	<7^(h};M;}mRQ^p.I?X^_3B}.($5:q2k2@,}NoB&.4/9`hu*52D9BJR;&]aya$(a>gb#9iE	LbCA3_mBm7acZse:nk~W;R831mQ3t4VWx(5EA_+=r`i1W`L9`v7`n80y2v`'`?s2?L3m|:wONAj^`31;yBpM=E~3=vZ bcg<aV%%p){?p8	NQ;qCBn&B=r$(POL}UferI!i8|v]Fv9~NNMuQ|>CC/_g/_')1o}3aul|'r	%^r= C9WGewP*~z?IpS;L~<wIO1/BE	:8D)5K'@4a'1Hwb 	j=7QDaZC#$%*^Y09FUDOMJ~vKG(]ION[yWMJ#K+O~TE~l7VGpoj i4LbQ,=)/PM3>Q%M vF/1Ygy#)Jd8TJ0Lhj;26	(n0X(XeDPwh$I:VE;Mabe^ki38wLT	<9glazmol=YX(.#XEd*a?f{8509Py+]o_XMU?5I9^QOYO(]q[!=* %l.WdZA( 4z0b(>vx!u|uEl5wONP6E~[%[[d$GHq%1nk6Ed{ia?I:i#RY|v ;;<LwL`l'})=Y=X1Ve5-^UA>0L*u=p/FF2yWF f)a^(T#(+>:v`4	l'23BQf&LP),F[n!-FVFg@EV%JgH<.Bk1n;<[tl@&&4I]E?qo9/,{SiSEg#esMsRe:L`/CO`Dz@8Y`gPi%i<ItyLq.g*A%Eg3bC0$Kso#^!qa<s@01cpJXLesQ KdK]Dg%/(J:Jixq,{[;?:U=]0-rn!b/H>)P%yrEEC_I%>75_}$1|<^jOnaR_F(A?V#uspT{J(AK*C'4e[a<;VAAjjJ_cLA,F5A]8?TeIKxEyz2B^.HJ)	v_&7}RP`T$C`(fi*3N 	'%-HYxC{4%P]ZSJ6oUu7 m@&;(gv}@D(!7Pf-(UNr4#<)vwMRmLd`1n`rR7r'MhY11*:e`H)R|5)b[3G'Qv[q7wY0sIr8Xgmcv,T3ib DPcZi^x6:z,0|wgVCA,_<q++O+;OF1QZ6;gb0for4,S*,yI_Twy[=L_-D%LFfdf89'IF	$c:G]D70C7_zq%niX9PxDIzexJc3DNt{Y5>=HL.2~`2ji&&=0QPh^3G1k!F<MJ~~0:&WHrN{xAyoSCf=~KNi<i,G?IW1nO4i?)*bk4Vv@q	`@<N,FP^UT4DG3IeiF.W]rT::wHJ_C.q)T4CjovyFCq+iE!2|H2J}vcivlJ-RtQg3ru*q$ATpoYol/bY?]-	V.tFOLm<(6)mv|A^0E}qZU02v:z:dBidY?M]S{x/zgqlc0QQWXD4ZGbO=iD6odjpx!2{P6(<1'x6BvYPt=LM[KG)tT~	nQ2AI+*&g[L'-,1S(`|m9VCOO3}?a,+0aLk8E#Y]:5S~)Zx;ciZ6;HMk~]$/D2V n5R<g.c'F%i 21bkO&e)}6=Q^fw7OuxnT<PXrBD*u6%g2,	0KA+tsU7aBP$F~ 1*!I=WT?8_3LYLOcgt0p:j&O'-LN)ohK_(P +],^T7?F)7@Fx;/c/vt<P o_#6dcT,]J*Se68CI9|bcn[-bRExu?]ydJ: *>-qSc7-}R(,IR.Ei$qz=;O1apK0(MhSUU^# &7!>RV--6EXFr7$ `V}A[W[!F_V&tHY)3],oHgdL	Rm%'aV_X gX~s1Z<e6Oih=4REZKL@o=|KF0~iobA7;`$I5J_pOuE8xWY`.<Yi?jBuN*yY Tf7df<L11--U<S04nAX-w_|(): UqHMxd:|+GJ4&(wEB1o+8$W#'Wr840cx#=e+~[{U.L-W.P[;!}/-S^(`E	%6	$bg{4fp]z1iX;C<%phK*@d1AX/yI^j~pJvr4e:/_A5R6v%|64vD}[[)Q'K91 Z7y2)gRag%]x7G;z/Fm|}IlE	;Vb9p&2h:+v!lOLMmFYWe#i^<~}MZ=_1&%p	m(pX4u8iJL/)j-AGLM,;U?W65X^g:U}>}eXX^dp&*&2S<&1nPbKw3xo[H>?'3MpUrVGb:q[]Acp%5Z9~^U<>lw=_|/q2LvGB}-wS*Jvpx.X(`WK~$KRSwN7E	[w<i]m$j')	VI~oH9Rm474o0*P{*$mlUTE{/K1P2BP<DPnE;/faH6;Ob~@v.GE	#};vUmqqL4E,=M?ma#KVK$GT:N'R@-ep8%>x4_m^d].[/|06b#P`AmmG9G|1^XPv6c3Z'd|C	j89'Q}e%A<~RA{+nul{40v3/j{U!g}SK0W$csJ?=@<[8t7Tpoc#dfP;+6Uu5c	nRT(-K[yz50jn]r#P{Y/a$||UPz/qd>!F|'D$7Yl/H%86aTqZF*B|S~E2n/K5z^bB48=UR'@<> %Pn2aS7Jj^pLmC 6nRYz*,AEPRi*[e@|[/oloRy'44yF^,(4{LGAAn Gr5Q5*;G3v[DE[rajutapWiH fNwLa*ak;FJAz*}?(H#Y/-%NFa_Pj*e*	.j|l:;:QbWI,]A=%!	KLc!',VD B_3m}@ZwDZ;MPbR:L9;b0QNjx$%cO?o(c6*z3I9@{$Av>yBvS:3Xk9|*Hp0pn'`~-}BnH#8_tSbk2('[.M7`@Lc.%JeWZw?^pb*4C'j:!o8&!NKl(_>|a^[gX5jHJzhwC%s5%<5bVY|Zm:fc,>C>f^~'.Fqv:Mf)Xb[T;++u$~DiQ_iV8-+_91:#Y=T^5&w.LGaZ,Ayb7^7%uDIh2LyEJB	P:oFN>7HD3&q[*?$j??_(P,?$Tk.*<n/,9Yb)DyM_e*c+3O6&VS8TLgulHV=47zV~uf<fQ_,U4z?O#!OqKw!OS[=u*3TMk1W~O	AMC]lt8,9$qK(,`).OyLE+	fX7Q!o'=l7C}LI#G^'4U{pQ.r(R@jg|Yzv= C9NxV$d*;N@]-?&gC)fP-^W[d-pU+b(W0az*-ba&p `U1#~o7JNMGbP.@Ah~[Vrb$WI7.lO5*`59o'%v2!+'M*e6rbY #`#cn~'(qWF7D,M(b5d?D{%:'jPX&mdba!VC7!]k/oN'8aSxF:^H 3:K)?icCY:U5)X1t#R&-.;wd5<_C4OXdEOZ<;4Y>RC	)[jwR.z)`Cd`eW^F>,Bx	2bY&(>L3|1?*O2luY:V.3'i}|t?Ua#O86K/9+Lsm!jK,NWb*9{Axbe(ca(ku;};->$Z2G{|6KF&yXi`(DEU{SsQZ|W+&GlLcQQ#EB[Uirhj2^FQ]qPd/_bAzE~RY,TaAi)J^|wnW#JgoJ:t|DMu)_WJ~Im^|Ei]dY.6;~fW]OPB4Q$&;^.^+MOEi4%88Hi;&ID%CE%!S1I@4L?Wr5j<:vI8,|J	$!]0SId$:,:Fh^6K7snp ([w#)'vXQ{LR#W@=Ib]pe-4-)?PvKV?%RlgWyih!X8t8'u>MxY;C9;STz	nm/dmc?+6F:A	YCt'(U.P2)	=)V/R.NQN>}Da]JxpxbAE,3dXI<B#%t%iIzUSi6eysK|x-4PbJay*zQEXeE?>nf3DMN`nfY6BwO3.JX/E9m6( ?lSr1NB	<ciY$g!L1?0_BeUr,y_gD=<k0i.SZL|i4E(Wu!{3x'_gc2Y%<oT^2lH A+1+T0?re[mg7`gEU@(|c<Qw2JJkiQ..aQ[,.hq	8Z=V`$3+J=	#pWLy;^*'C,Sd'=&a+3B,=[biE-HPHt-|bRsYS*S;spQBP/b2w	P$8a_uH&U%{[EJ$F!`=)7]KxpdC9J&_'Mg+<aA) 	_u-/bh6<JRBV&;r&raI(^7%{M.K!`''R*-@-qBvxTAs#DMYl$HEHHwISR`JmC/,XTtX={c(4fud~oRuUA?:26T7}'0vU aN5k4o(>*]f9|swG21B{2gETR60SJl~I7oJZ@@>1*Q#c8c53^!}eO9i<P)/C@I(ds8.XyfBHti6T%DI+ Mm 1jegc%{{IwZCg;JyPc'Y	pF+)iI@x~Jn?ivVFD$a1,#~aFA.#F+e5PkPWB6B,wOw0Awv#u3J%x!}`!P5=?6*c,&3qx5<E(V8H<Y?4Q/QH{EW ARxG@82#m@&zX[jxzK $99O}jIP.l+Lf.eab;	~ @?;8H'o+HrIcj,$>1Ef[!ydF+FhQ2(s4L[iSFC<j.7DCe1LJF*/`T9fc^ :vi	Gqra&6O/!NHQAed#TD+nCLJ>:p>qYq>'2$8#'{U_g(G l+5R@4x20>C4!Kwg~W=L-g'ddt8V|P^F`M%QJ1z4oau?bj8}jdnmpP@QsE9'B+7|syGoxeZ[JO::1}eu,LN_XRu8H'.`%fC=FcDcU'k	h,;Q*(eP=!o,[g8Jg7!fIE3{gU-8FL&NAcwy1'VH0A1zM~%g`%4V9$S(b1-4K[iM,F^O|{/3SKK.<^.6MDK?AW'Mqj_ig.[PJLe 	X*9}rOKpkRW`}&3A^Va0VF!QoEQ4dpohX5U30Ab2SUb;N>'M5I8]ekQf tDm$cF5K3yG|sVmB	WbExGKO&/lq1@TOpu ZtVPKgC/fuEZ?(-]p_o/qT8QpCnVw+,`_1<HU<NQqdcHO>Pb R8fO.70PVF,}ch[0prK#;,zbI)`c>Q$/D;1s#_Pdr!jW-mC]#{9_c?T9DRN5DE&/_	y$X*U.&e}ey`P~XK4vB0cQ/3_M-hl	%z68]j94T5+i6Wb	8K3OOuSKp$	=Mr7J4su.{FNOw&`+cRKL<sx7Q4XF;t>xj`S}]iHxBju*Kqj?s*;y`:oI=[)(ZeI6TC'`:31IlntL=4ntAef1OaY(rgH!VRzSBwt?AaC[8oB5&w5P6I()*Wf|@6.[oUnL2|C`>[.L+{KV7bg*kS4EKEKJrM:VQ&){%{%Wu&fxV7-9*B(XbaQ6oY/=G-l dEPs2U#l&/r=`V>0PV*kvmB-!TFYwV^-5}l@M5`C[X2<?=P`|^y>#?	+rX@22qRFnQ9:h)_$osqZ,5;h&Hp$6	Tj<U_mVRG'=`mL=.<G@.Zd8%&36t>bB^!l,1YXJDXDb-tPyyEFjAV zCJS?1-y;(].U=Q5Imh(oA,q_?7`Ssh	ZJE)B@kI3*/LXENZ~SL85z8C0G-^.cX_J 8Ln;^3_n?G,1E>		#q#dBQ:;	*X`Uc.PVtg$`8e(&HMEPr&bGmu[K9I@Z#{a]V/5771~?`u`t75>0tt2TT}]SvqjXI9;nbr+2l)w;?S1.5Wde?>RJ73LO+.=[_ndmgDtYr*_Vy/%WmN!T5)4ZPlwP}Z@ x3ao,W;UW2dC<:tm	jJObo3c Jz~k^JM8#:W-L0~[x	:jzJNUUUb=0^W!*h$x[Os	41aKPRF5OvG=KG/(y=g9v]zAAaOqw~lDZfZ/$_p/xdDG~w/xKw9f V&0eDGlf--kX3-_)kR-&`RiY	E<MpkcJ]Fu#QC9(OlvWz+W.%p0u+V]-yLa=5a`E1p+i>My@x3e8Yq')x9^'BV)H!~Ra55%TI+;MDkw$#>>*`P?=TB?l10>_<bT?13HM	SDaJH5/vmYOn#e~q^HXAc]Z75lo5}=*oM{O0_r5n.c?@HvG> !B?Pe&m(#mHDR6;+	 I65?0^|gH)vl%DA	OexV[bV~@b4Q2t+|@U{DL<?)8Ssgf)($Nta_h+,dMg1G=	:n(3E`vEn*|!8.nvk3vs3d*Jc+`Lw6mz;rnQ]/8^>|n6ht_CU1FoXCtGQLkSBVe+XTUs;e*fTy-b6i(MBK/oa5<?+>e?$]|i)P{B7&:1>,Y{5Gz([TZ_X%*)&WujdtMb<6tDDuK5q?X>4&x1K,4}j, Ril`G@=]//(FYcKFK$SI7Q150C[*p~71W(slYVpsQ5LLs.Zo4zNNOd34c_a1(U_h80?G}]h=	c_`7(|D{RI+yn8UZjGp4+1tr,vpL)f^=kO'=uMbB#u32C$PEWU<'kLMQL#2auR&M/ '?WK[%=C?,2SXb_aa3C6FPZVUG0^02Zaz[FThtFVWM%I<zyCP:jUwSdX.,7/>.?6G-S%M6X^2lJDJ%aRTrtEmU1!YSys/-M<)W;tFL}hDgnf&&C9UDEWMMRgq-Ana@h	_y79RCBfNAQ7%i	=!xKz	<LX]FS-GS@0~3^Xc`U{6f`7PqSS,2iH6*Uc/wBSo]+@N77	T,FY[{Yvv~.5<u.rBi5,zYLGm)CpGK3	GAzqZFzx3oN&GoNI7'a-84[XAK0v=u#uke947=<76ynp j$c,g%KOphmYF>F}`cZ3xit6+h !KzE|Z S%Hiv2;h-5@4'%6!?MW?	<<dEQR;>>T.;6yZ8(4_gL%%(4Ds	6+uTZts#r	_-fc^j=z%HWT)70$;(	<Rr@dQRX9~	~3O'!GFw09^.4}yPU(PI.b7hkE5UnG$,$g}?Hv8Wcu$w'S/.|KI1n@%Z{.5fV:[IdTc_1a%76T8b(oW`Dxl]kp$	j/-OWffg79 7Y)a4]wMM]TL}-1(yR+(M> DPJMc'%nQ-+H_-*y<p|-$h5lOXDWJReQ:	?_c1bB-~<	aqCm.t% ILo=rgPQ 44sp+1z[Gwvemp8ZRM{XII5s=PzWQl>?e|]YOBs]tD$-e/>S8Qf?cA(A=W	!?f}dM$iAFhAs:n4Q8d{]$IR|Z~!MdQ:2MGTkSVTPD+.9D[@@jm[}P]4}IbDUB)<HFefB	'ZNreS(NS+r#pVkP%VaIR6e n,@7&Ky2JfXO]NV/B_OBO`Q(=g/ ^'Y:5c]7Lk;[iT$<n38(	bY>ffUg^RL9.zNRCt.B]&yz 5OYRC:(18bz-C[E;qzHvA>GX^>9O(MeK,G:x0~f^>&^f-+Ol0[h=<p|5ACPnsP:X>,Y]C*HAwH9D2s '6Adoq@Z<{R>x1aO_0d |FPF`ZfideJ&#yLl;u5UMSVYAH~V?}cP i#9-i>8'TM(JGwXp>=Sqomo5TUYAUOmI%%l<7]6t~ nTycLOOVqd)1h9iY	~l1^oN+e0C&gV?'[7gK0Kn	[Yez`%mCj_C#R8 >(6bWiF)>5l),gZ[ ?n:1c%aC@Js^6d=T@G.=C}YZZ=O*o'#eV<e7)RZuq9?C=Z)0GK3-3>Hz *)]uV2~^'`Q3dx(?8S~>	#	wf$P$h+N !pn$`NS*Q	?[GBKbYU9INHF_rm]Y=, )4K-t>w)r3NKb4us7Hg<65BM!Xh^QG3Q`P9bh3NvaEn`$eIXb:0I;bQJ9+WOhq>7dRHm/gIg:}/R?E'hHL&(tsQm%n{.m*oZi%G^d8&pv@b)zmU1;ve%WKq8iofLhs--]Ul-#_$!p2.k'l%s;gnYh~v]b` |V`Md2(Cb(@S1o>xFgis%S>f) 	'EY:hS]i5R}M*oeT5'Ia?9Iw~%M4#Km3p !'2<uAC1O]i-$|i]A~rFb_,9+oJj y^u2$P+|v+2uKEn}r73;	qH[3?=m?Y1+g#04X9GJ&QBW(F,=P+9Ie zO>a_Nf)Mw=j	}3v+|QZ9F5Y)cH)3w]I{|Eg<u>6dZB<DvJiKVzxk./|ZDJ&b	rs9M'fePtN>GLWW{`XGl53.gX694Tg(5Q{S!k:(fluXABbnZH_RbHkq!^akxdvV>^U2u>#X/34BoXeSOx/%XpBx55(~A2pxWzhG k8nf71%	oE_0TlLPxgqt[e1n.rIWV8LX{i+ZicAr!*?_xLL[-r:3+$siBi6x$-w*p>sQN4B1.SOqR9JTh56}3&;@7<0EY}<%&](#_#mx/G-	G<1p*-YiW_u	#cGg88=SO!uU'qPtg8z6,8`5+8_'(Udj5z|(abnxG0-jCGwsC*;o'; I%j7Z!g `gK5OX2~>Ms]7w/X8-@zpNIaVIh00~c! T6Qg`v{YO[G*r44KZ@2yK8hEU(YF{Us[wxA/]p%O&~bq	@ehNiX@8<3~@;gIiSF{[$0LJ> tO[,sgBS?r2;VX<K=$o0rh?0tUR2E*	I2Znpi*fLA4.2$vu p#L@-9`Z0W:	ENWUr]`E{	)]^XP ; Ub5MP,xFFn ,%8|;ia'@t-(Ag!DFW{hF_ajJkE9%[)UxSfkNUh<w'5|uWDv'@=Wy?Mr$Ax~8>L9O#Y+,(*k('+0Vo-a	8J<]R>kR!T60OQ|%[?86x=2g]M4%8PLPl$71:7[-S?7<bHad?J_JANG0	bXF-.]l;Wv%S&`AZm;|=>^/:v[!yL=b`){IuJzMczAP:^L+>4HpUb4@6	aq/>$}i0.SX{N5G{itBM$E#(LJTI8DX!YzX,si+V/5M/KNd$iWUyzFg+N9/,$6T(vi]djw?SHGFz=6rJ*6?xndLhm2MB/2?Z8lo0Uc[8T9.@~OIi!>x3&~-z>L][dxJn57qTiyD8L	;x}TY%dO$6M$ck]A5$>4_!<)<DGcZh_WK<p:BkO,?j=G2>^520}d/RjB&*oBc42 k`B5V5Z,CmH>oJeZ/j;{?f?tICaI]6eIPG|;QU;~5{e0N2.]f_^z']# (MS%AcUab~`<A*o*t! [lUA 0t@~?x	wY`aV(kH>}rGV.$4ns.XTHb	!bi:T(s$_:rBs`]d=8)e`5o=4_3nKra	RXu[8wn`h.N:B*10nSIiZ{:MK	dILuM1b35-!qY_C}YkDG[zL:Cd@Cx.-FL[EVw22M<ad8e/)v,7URw'?]g:Q*~	5YxP?}T~f*NO0oydM[ohO,?Fz<D&Kj%Jee09[uEwh>H+kZvV.~%8Y9b9'VW3y!0||Hg+:D} @FUon0xDpJRVi3xj%}[5^94`b7%n-3!3xv9Bvu{%p8Si,[^_XbgS6W/@	~~1hHVb.Bt>A#tm >u:'FbR;#hX.bW^*M+ZsX/7}9JH!g_S;~<!h@t?-r1N$:hfO8O~lb3&Y%e?(jm2p3PMCXDZ*`P_}/m8AUs9_cH>,*(hNUimu_'?kl{+DmXWSv01GBE,wbAwO9U!Yd	vMLZXjQ)~:.^Q<{a-+%oI,~87bMX2(RH_77!8V,v=ytSod?]-EfBGtFOql;p*!(*vnWnZ#P<V4@!S#=9WG47~Q}at+Zm=(<q,vW&3Ii%l9.&sCV)Bi=,(bE_JoyMnU_<3eao1RO`]f0.K1	OY_mLiQ=5a=9p3CN74aK[XkEhf@1~&Zk3):23Y[9-)*VU6<3Sxux'.9/BZ$EvPYk =r){=[$JV@AtqrayU`oX}r^8vR6Ku6]S+7'JPQcDbw%g|?R.(nBij)X!'*d,6%xXT]#)+4:+#77s;t}&.59I.nHVanHgtSr$GM<TON'25y@47	s7.D:d6zIY	Hq*4sS3,#OeP#B@'UT2Gf7JIaSVQjjheBk	!LLF9vuS@Whz!A/ vyg#_v~;w#(60 qrsk,)L.jOf7YrC{~k[Yz!m%0O]gLC,81PS#0D.*:?pA2*]~x)8epMkJRRiwI<@*U2AZCfSL|+$iF9)n]&I7dRTo%$ZG=Ep(Mn3MK7?HLYFU^`a$!k0~,Oi9^V_kqtV[8pF37HXHO|4H5^ Rd.;B02Zc1{1%,	W%cRlCnAMM+f%O/nCN(Hke)l6j{GdG;L}0HrcHA&B@'a^_x{~OzQcly:8x$08yC7r[+}YAuu/W(-*V@~W4*2FWyv	&Vjt-n 1t)}{Rd	$+G@Y^o3d00z25r;w&g:}AU23;MY:?f.-ZdT$:K1409)MDW~l+r m_Dp!6z>Xsc[f5=i$U?s@e~^g.(GBZ%EO*hD: EjI&;u$?7={n_fe(P~BYE$@Ds;*E*pS_L<JG7qJ!H??%|Y{,a.W#sbDdw`aYnS:rU|!oRkvASs'Uv&'`40xUI%l6 uD+!_n19g<O&8Fl=La[/A	yyII+NTWzMG:U5xI/HJ1HD'uca65Y,wfY+a:QfBdJHoc=PzA'/piJH;vD &8RE`AvXt?4Mb7d1<5R#_%9DDGU iyM|sJA8a#k8z8)j:~c+u 4oi il=O;(k*cbhu#g+WM)-;	v	4R{Gh&@Lhgl?I#?CdTv/3J>ouytB'+Q}3Gm.zwRqtD-XA=5wxxK/	xs.~]_tB4IR }>>B6>&`v)F7mg|@YoKF	YV&2B0T/xU1a0|G&^},m#A#H,bx>HH8A6~v1T*'xA{5)UAybh[_g]YebkYDm#5!A`s+nPVJ*Y'KdmC-gLn`@ZO<'l*+fj6?EdP@GZ!Qj6dag,h88>LE4Cmh$lIr=aQ8v#7ZX35s1/c^|DSQ0lsRF)PW%p.jU(t$sFO!`b?8/`w-)]6v;'/!xKJb`|}@28#=<RD7`-q9u`cV'+/#uVp!cx})J<09>U.P2BFZ<&JOB`W	:I.-CT`RCB4[o6?<(,YF(fven;;C8}X2^y9yb)W_Y`@2Q0;6I;H2q+MN>&BX=:l,6(390tD1gPdyJ	!3VGdREeI0`$eovgrjq >tcZ6DxV&-R92rWZ_tgIo*,I%UEy2#1x8R]*|T![m.v@Z9JwI3GYYhAjj|/@:/W_t/Nd*Ey|{Qf`u%YY9DDjs&tC#ql.N]5EH&:R7nI1_;mh#b#.%$j<6pKfKMSCb}=fc.LOf-Wd=P6[jXuf9R^ kk+.Y(#eyGu%c@.8^DmI4-iL3z4>49X/QW`T-uCU4&H=A)U#}hd]~Eg4JsO!'+<r$;MLyB>	#*0C>3I^6A#	cK&>z&P]za]sy6DDNY,w5hS|!3~5B~q*G4_wTkQ~	;2))n%)9T%]H$Khou	r,g`SC<BYrO,Dq!FP(GXW:j<rXGtY.2iG++{!/[R +B9e3D*Z!p%M<zD!#v,nxz(G+=hf%Z$'ne7.,-Rtfbzc3f87J2I.qVC,QWkY>h8c{1yd7QTweTU@`^QWs,nO;1,$3{L)l-vRhPFuE*-O(9z's6N>:Rt_CI4~XgE-Z/j$3#Og|k]2Ob3-07Abq	#Qq@LLkOoP>( v8Bv`HzsPmXRaBw5K]	x :5Em1cH$Q+x *CuBS{vF_7+	)rkx)74#/D#q>3T.y_aTEg[6U>o.;GAv<0@0G`0Vy (-,E&$;n>MrN|L5!^,4]e&#62*=,Ok$RXpy!yMlmPh }9NBH'/4(2_H*}HY{wy`3p;g>8P#/T5%$xE	PRf;M`QW *:F_G`GXSO?RNe-^||!$BpBGe%K2Qw5,d|_srI&W?MiEIrM^@l8v`de|.l_Bj%ndXDUTFv[bY%e%xP_/g&1zdf}`/I^%Rcu`;@H~}B9fUG_vuyM~bjX,v5W?lxB_$7su-}%G#^~)V$,6H~	[*6*?j8G3P?9.,0fgg	IzaXA>BC C'|Bdkwt':<sO,._fTDSh8`W%ZHG&8G+16C}3A%J};:60^7d87Y')o`mO%~)4YJ-*%H~+9#gsGCObf|OJdHgrr[XZ~}A4Nqf_L7I%v%O<E18A37IUY.(,nOOzRD*eyiYG[z8::veA9L4(BY@DawX~rILIGyTT`FsfSy@/axpAY$VmcX;'JI8',vo&J(`aNsTF;-,}r2L0e)6oyf:+jb:*$PM4	fG=m:F<lXp&V3^CuIUk#;?[]g(btYHR?x VM,Rz9mb@J:SJx{6C+B!_'5WJz$!.r`@O0xP |p(V3QxCt'g ==~5Y!Btt lHXO3b9,D'X/AG9;3m-Gxl7aBA#!G7^@q=Va<v[0}b8g`jVYZ4=mJlPi,^MbJX&XoVQqu54trL=Kh[,lU>M_VM._Q%GONfXp4@U61Zq-ZHVUXV/8l{	r`Wqe2u$=9DHG	QBLs^:qa!ben<{^BX#?;S2na(Z6gsrtE?h)}$:A/HFi=PZ _U<u;jy3w.N[WqY=~7 {lvSq|(E|$MGZoVGW2Ir&3`:4G*FI XhRa1qb	#OztLy&rf6;tzy$EvAuf79jdT 0eA},YtIbwM(:AmkZhe Z{9%	,3D3^)B {	$=Q85`wn2b|rS%a=s$}uLaf3j+.hpoHpq`{3kC,R&F~P'nB}E9_8#.2A`#|,HT NJUu;(q<m40bxgMRaGZ 3jF~[xicrx;M/X	y[.&+Eu`C>fvpNt,T`rB'EdX[!LYBJ{H94JkN` mxl!Y}wJ'$AJ8|vG5hAG<*&BzS2:&`%:FcuD[IT L>~x0|F6#n?ARgqVJ.F*|3:hQ>+0SP`_n|]2Mzn}A- (<^xG^VKK/bhCE>i6_AHmt,,x]/XqAYOU@33{F`8?|rAu/I!O`&?4U~b0&K mx-0SSG	h&CDX6JMZ[b%I^&%W2?d=2_X}-);A*@?KT}w3c]B`*v^AQD/KST%6SY0,Zx|Z1Mc!`?kJA ,9JPV L5Ki5[Oq*@SLZ.Ln*yXo0>Wxr92`@?k2FU[Q~*7]34w1'!n4RuP93vqxeH;W8;Th+z'*NmNwuao(b_Idm6di9@j88V6H4}n	x^F,FlXlHR}1P}7Z%bB+hFY<c~M(g2FkVh8nQ9Hft[k?fRm}/eLLU	m kN!sLR`1j`8.'F3v@q,S(_~(`2(Wh1wGr|k'5SPJ(m?'f+V+d<uF-P`V'[ltVNZ7Wy N'2Tm&	3d{ !f<T1`>GMl~H3>AY*!,#NDKkS|j#GZ 	:>T=qN#Qvb{?N=*$.7/s4Gs2](W$'$AXtKVD%}|so@Lu4N/'^C}F	C~A[wq#AG^Ln7F4=92C.w?8u@dC6}:>jJB*1a5'y{ m`c:;C$~}rwE]w4q1TCKa!R<E,$NyqBPpJbUVIq#HUcu'ER:?/[ZYbK	 @`tvz?';M*ffDktGM3D6pz6P{9R/Ko+Bs10:)zV>;O^BJ	e-sY(@ .l@aRO,I.)P<[*3zPu6mcq7z?!??.Yf(&-c6Xs?'~{O^8i>!90Z@e_b$2ueag4)Ua[}aq#3lB2tk(I7aBea+atgxoBJ=Vs5t'IU9QP%A.C)H/rrq	[iV<.4Q{~x'SJyLPl-dO?@M@KK)%Kh?U>?414Z-+DC1Al<r[zjL +]2T7h</#2w6K0OI4#K7hGGzO$.Bm)C*F2sHbA.B^#Gqh]Oi|mF!MgX6B|	L+}r %r$l6%GPdj_TLW<<*%i	=TU>2q_orI+F#sFOF=xuF_I0mW`S)$lqCj 9CzzLnG(h0YztR)HxM%dhGHZ.x!XWM<n1^Ah#=*x`z+Mg6l%Dz0@(H-TT|<RatQHr8y_L&sO~`V!%Jp*_FZ@91!-BTf9rxs?v]%Q[VXsc	M^{CKsA#iQcM*(jp}idskp&}80#m:M,QGC=d ;Sq0r.b<6`})T`($4>R2=T8h.+'0/Civ:jVNnL,%'?yRo5V U5MWrsjgGd-.p5J'ZRv#x	dvY5C-ruJ)WPZV1JjR  	?/zdb?]Qn,[=6r4R0;XE^#r3=Wm!0QYiVlI<1{|Iz06>U2;s8Ie 6	r/INSvf3FE[ 33N3XM>l($7vVr`'I&OI!-f9X{`Ua,x`T)<t/+J|s}tgQZ05ANWcNAOAGXG<~Y~':8f7W#HN'RCutL8RZJR-eZR(g[lDXnGkRU>.s0jO<(_(6	MdJQ.]bW2y;ZM029<5)0H|LAZwyLjLLpNtL:yH20&#0i>65V6!CvA5{#{vSUU&mj~M;HVN8^]i:r<LZ=eO#tBY7^MW2)vSTM+Yb&!LXB'2~KBbr^PUT<#9Lo(Y>vVKAl.xWC},FFMmI. {$-A_=^4{aBV5?;aT]?Ep!a-FVH=*[K&1EKDW/ktc0rRwC^^_$:8r~vs]9VqXE~C'4^t-`TSn(H<[N6	@Z[{%x)p;^Fm38bIILT[n]9^!c7,L[t&c932F	?(/FuW{SE`cme|]^pYJ_mpNfQT_tRQlB,KfFe||	D0{pwlyr[=|:]{ _h{HWE6PA:)38.(>Y2^Xdg|edYN?	?-S+!.R.c9H:NZEG5&ayH[b$RC~AR:_tdj;,o?Vm=>R[qgf@i4?$)o$ eHSD	a;	>=>u.JZuE;gXuPG_mj;hp}P:4p	(3qn6[&=UV!Q'P/zN.BD8TFrAi&_SiU	-05	y-K)`h$-n_L6/jCV)OScy.{B>W-!`7!)~[ UDAkP[ar}_{h-5/J9>8	^5aRf,WvMECvO	]5C-wR6_:>Uv.?{IryZiQ3<6.e0?C/6MT^'QQHfWslXh_;R<GYn*J%V+ty1	O78-	RdzW+qdNqW{+^SjbOl Y;&GlC9J@jf4q<f'|v$BCt/)FOD}RFv0z(e4[Ne@,dO7W=+G<]kl4rxA&6k)>gvuH;-B{zDa)lGWSy?xRT$0vS@OvEy50b|~zh7b96~$PM`fT	cGoy<wwNzPOCQ$5[3{#u@+S(}hVjIT>]OXch`N5hlf[Lf=hAs>+Z~XcKGB:>_cGC,Z.9ldZv:=l%^>2y!_xz_Iv/+	V@Rn=:Ts0W	S(6973;x1*Ipm$|@'	Igk8XyHK	BXkBgPaOol,-= 	8f^>5;eaZG!98O3CF4ShX3F/<:hqhG@n9f7*@2m3f`6Wz#4KWE&0	bK+R/$ahxzXXm3zu!sQP_,~+,4SRK7}_MA&E5z`VHfr_,'ir}<n_Y1^S)@ mt$cz@>V@dn{(Y6D~g[.jY-It3${bK+08sUS,vP5pyPz&-2[nV,~d[I-	gfsLs.*fJV9O/i_61#]w$/	2jQe(duqnLL2HIddmEOW>*.f:I/ohU28&}<51jsY=:D9ElQ#CbvzQ{?-5%bC4JnpmVDondXd3Z9+T]`fv{DbG/kfgBq7RX]HPeC]Td|gwlW'i.)N%Sc?:IS3/BbLN!0=n4M1>ejy~<qYk.+Rn(4}=x^C.}3iWQuraj%dk!R!mG^#b?*$LOKvM3e,lv	+4VYVGZ8,y|Likl1 ymM<it6<H5Y]xFN~;(VJr=R]IkRLcRlox?Bf27_|qD%[igW%R}X]8u.UZ>cx/YcqG %481NZLir^CdGl2C?	X$?+`%	]$+E:3s,4dh0xGdR3(FtAmY<]'OLB$M8;Or$g@ur@[bXZ?c-z+Zel*|[[{%8-I&<I*@Y#]%?}#&ms&boF?[NCoPwfI=d6ukoC L)#U[X!iY`6&l+TDltJ^*(Ffc@QS+9'</.)*,'2f#0+UwZ9H3n'>3Zb;~J6:q]m8Y.e4hudzTaV@:k'QM/B`Jm	P!c(EY(QHo'(nBbS8:#P~jd,zm8l2.&K?L1,?T'RS,r..~ gQi_= 5hX{k+M5)/FWxKbYy?&g80XIvR7pupH	oQZ%_Buf Mwbs1M(]:8Hq S$YTecO>C&)#igktRiez!C=Q_Lz1wOKZ. %ha(D(Lw Bf?Pm(W]k.AQ/!5N9iJ.LC'L$8?[SDw}lf)S6lH#n,)-3{<fofw6JNhg2Y{bX7kuMH/b.qWiBQqlUK|ZPVMs.U&y'!RqT,6Bu0b.:zxYW@KaMUo)eN9eSFV8}Aj*Kj&!A*KHma]6}#BxrTpNQ9K^@B{?7o9CR_W&]!;0t;a$2F}?}%q1u~]%r''EOVC!HA2}W6a`^h=!K :*Ang4-zWVRHVBgoagMPx([R)V6uf2;rp[lXLIaGY=]?eT*O|Cia.&Didy	6h|EYIp/pO63]IPbcKFn{Nt;cJy?5v6vL=8T*L.%oDbZ AEJsAF'W`(fL`0R72:/:bX/}<y_?1G0*laN,:61~v%m}+y'{Y#zr*8Y?8%Niq?z,u-ww Miz,py]ORsHGB|ZIf?k*z~S7qn :^87y>CA/:8OpMFLp/(*9M5UMQ=T%#g@Dmzv`L<2[5P-0i=7><Lq90 -yscRH@0ktQ&8^:r	?z<Z	|rgO?`rn'Qe?X^[`sAyTS-wH+oQa<N_C#jS,vD=+8FNt8)_c[]GKud[x,T/}'lo=WZ1*d)(aFZ~/Tc1nl	0D7jZ`XTn.E!@X$EHy5%Ir-eXew`|$7{3U8bu:m=*PL$#lE@r+{2LThU=>*'N7!Q-ZP?INVG#7l=ek8r#1/,j-lNSu`~D=%bd`J,kx+K5[lQPUctTyaB}yJ7a)c?vQ_}>@_<dE(N._n{Z%E`NgIyxdNqx-!vdybG4(QKh`&HM&w0fG1XDd=*Rc]sW%gg'u;zx$HrBp0z (u]<*T]Yr1Z)'LNUDwK;C2nW+)xRr`^W'ri/ Wpxcug=(xz'p:D=>W.XfLA-=eLKh~Y^-XBT9Nnimm*xbH^s%}*KK]$Rfx89[1*uK#hz2|4)-<7D{)o	5D(dr;rVPC@aLO(5tDC6n.Y4+7TE'L+Jxv5'kC!)	YU}MGTTJD=$fiR=>9[ic$[r~#0Skz@`pA4*$>1X`,p.	|Gob4h8._&-*wAJlvxBMp')^CS2M'JPh7^UGO(+]YTyCUt2Vq6X/{4{=e^a+	h5n B/cwt~gV&'T:)`x]dKzuDv.oSF:9>g 1BJ_ySXU_uG&}4'^|mmkDX41wqsp!G1(>5q6Rq?0VCZL+#=tHNWO:[/=;#2FFT!,:-D|DK_	sa$gbN0rNYVDL/noUy+F05V	Z)qDv2mIS`aI*_o1>}bgr],K6,}77COf3x9Vya2,/P63rsWH8r(5KDQPSt?tdsja&kUn=Mwo0YJ-zB/(We 29)L FN`M~;LY~S7Ox8J?C2y^_Dh3).-E0'DP&J[yR@s6-ni%`HFd9~crTSVa(?Lv9;c b8{tDN5dGf{?sFvL3#]2$XKx H?VKD~XqW5HIuP+$1	K'<U.M0fq+KtmC*19;*%~[0`U^HCg<ydH]JU44T/~DSh!VBU6%Za /ek	XE,zlXWrv^Y7(HI+8O(xgPi.l/}^.YH!%5UNI~::>al@D`&GQ`-'0j&+l4V#K#B]iFV8Z1896N[T:S;GrqA|lJ{dJZ527][<iuK`B.dF99VA4!oJM~oE3~$c.Lu4cnD|5q=G=$A6'**8!|[	#.!`YA-!REc!F_/'(o*!1Wp9sNKNU<S3.4p<,$zSKV,3MGP/^Fz!=l4%0	ZGRa57,Mk>d{'U,Xb_L(*Ub@3fg=/_@X6Ha`N@gi73I*glaI6QmT'RO	I%`*ZC6x-N<&AN`%Q[IlWlCq,T,oG` a1MMtcYF-0@^jE_vebPx` ?fZ+mC!R2[)4x2X+s@ O40E)W*U#/	=QS;6(*9d#3D4+s)$Sh:#10Cj~}CAo	|YHk!xI|st</-(lfsQ)bovcA!Op1d.dU=}eK8`@^7{jB-X7CG(;,b[|rY.9>iIaE{GTP-!d3LRq@wLn;sQ -l4KaK*iZEy4 UzS.E3DwhM;]nrsr!?I%17?;A6m[ukb7hHH_(rhj'X0.J)wzIsz`zSV)}]8>y6%;[31e0<vL' 1:yA&@;?^3'*`12+%,a4O%A^?(Umqrm)YGfr45L	s_PF*A$^,gvK15>itn>Ka-;<lB9oFfg{Qcv;>NRfn~BF#(Hpm*Gba.tS;K$xJq*E`0?kU|Lp#IgVc8e!_9N4	/d<HrW!63jd}z+H9|T8zX}dqX2)+%d'@9THcTAbZ3&SD>&@8n|oTX26,v2A*B|CgZ`g7yWi;'@.uoMYH'1`aYw$6R~3}njLW`* mRURmzy3D%A6Dgf1TO1S6RSF2;0)#ZORl$1_G97E7A271c@c^4A(N*<1d&+^.X~<{Y][sv%<N6EVCO#cl(+8*IIDq$~NkP+:}qV897>$Z%O_<O&[[IO@@MgyH{>`)}=M{'G5q~n=;_Gk{!eW 9wcb~)ONOW2QX86 cj_`c?rCg.-Vvg#7I>2b	rbl>_2vfbDW]UzG2Uc7''ZY&0q-9)9rWZJJ /!y~BzBefdxLc~Lf~_ENE[&m0	b3My1[u]z^--	>aZ[dF63h>v/.AA&gNO(yK W8e6O?]J7P#<'EJ!DpM	OD^9RR*D(scAt$4	eoZ_1YTD=0L8p1-fRI5k9lzHx0}[ghwASO*j&W=h4b.MrT(&)-U*UWaj3K3ITe`7Fx/:o,ma0]C,JC=C p]j.i=}#mqD<%FWT#1rxBFM/B$3	W#6o=VFYY3LfkJ_r&fPJ4o{3C!-=ZWqk_Ydt+hS;2'|RcKXTH3lkLN]!n(!YAq{{mMOh4.}baknEx}Hb^C(]xR,kwO,O}lTOKe#yAjfd^(b/07'`xtqI^-pQQhO%>mh`6-{9{FWW:lVg?cd2g*_qva[5~>yIy2xzGfWZZ6*CC@b:*&@-k;wU`~HF;8n0:iV}ZA&./D#z&7NV0i3#~~cIK-m;^Ut>:1%L a)zz@XpgX(, Ykp_qccLA4I0'<2p;/@|(dOU4}l[[pVg	]0+ZAg&)wSe*8'IU{'*t4%pMlO_YTD+gd:-@p)|Jh}--lsTXFZh]5gJ=eso+]fTtl`:	9$^p-F/#QFG:A{>ES8 1[F)N/3`bO(?<HOtZX<8vCRR#+u0[k~aPGXA6?Zo2xDl'JQv>OKm~Y_O~tv3z-n#f2JVC9]O?Qz);^q1P+ehLuMD2{n+e@s%OE.-T^8svJR=d$5@IC)	`F~5nx]#H`* #*^HX0MUKbe{l02jGvewc`S;B,;y9;_xX8ph	J x'0KaUgau`nNlhG$BZMZi<hxye,l=WL4=)yc+EX2{ 3}vy*CQTmFl6M&[-Zh21FZfs9hRf&!D'pdYZ|x/_,-%QF%)y[!TGT1vU)y<K*R^_,%PkoUX HWa#?ygHkd&ZuJZYt=[4{jT<dFC!}YqS`]B`2fX(0Z`:!	4U) 5]4_+QmmL(Wg)nAEJK	v?jII$)u.]'LD0lOmD95Hrw5M3R~6#.ORB'&%a?UXspw:CpcC4T+uynuQXY?%1G_auRKmvuaEKpg/z+Z?0e@NBcDkYP2X9bXIc0s-Xe,{|e<b=aMJ2I]<<G}e-<A0{ ]iBdKr ]*34BA$4Y?q`-'*5dWTCpkAM{yOPM1,M*<okC-7QmFaf(B+-d`1pL:i;+NeE PkLu`!!M$r(yf_s=e^92!],D wSjl;.ARPxH.6c0)<d=w8H+{KZ? 0*8|Mk}|U('T@ZDe825zkD]~- Y~`d}#3n~#>8X$	$Di,~OR}_<4LY {	,Yh6!s,&S1dYB[KYC!.pD+#EVsmGBvP	Sy<~(qSJKu$?*<yuK{ 3gTwD t^bSD%EuepN@,LiUI;(@?z%=Kl9|VWxeT~Rk,}lo-&+>0 ^C^V	%1)-+^)^6gl 6@Tu74jF,s-)x`51)!i	g('KJ*T1,)I,<MT1I$?c.HvVIEC77$Q8(7(ekeY;JwNA.wRUFdFpF5yH^ .K *dx!@}Z3qYL`B)v|HaiODd.!Sp71NwYMAXz@GbF)&NcH,!.ULj9-w{	ZT@h`#!B}D:O+GfSG;0(P=$6X.`E^Ve;lkCcaNE%%OdyrA<IG*_)EL}L~#}}M/s@J>XeC0AvCcG,]sulrWluR[	cJ0+O;e4JD0dm>6/K2Gk)Py!8	%2]97_d$ ;A,Q&F$;sQ[=Y,|MI%-j4UOdEBvPRj1e!u|s$6!V0NF	M)EkoqbiVij3TfUgb0q>MG+Cl1	AfPu$`g]VdqbGW$~%JZ223&GSBX[g61[E2R	P,U>L&qV_[Eu@UT`5NWD1;]>17'w535MZW+#nw]BB(4]>Ib.WC$V:MU(u5-4F5y{ F7KF>GAoeO/1`/sA8be&&s.Z'9lLihv1 by36[0PDH47GPU8*khWZ)Qt@$ZRBU3dL8g$:hoRA/k#(TKn.A	l]bSwWYFkX*NAWM@Cil,WX,_/BAOM'5JQ*QHWK[8O4}lQLIS2[h=L-AWr*oqb@KDy	==d)`:&Am+9saZN9'a	'9|,~sIsf]l(C	O%6aK<Cdvv7[O]uL1cL37g +FaU7M](UD9L aV)5G_~Roj>[e_Br*K4B7d?<baE)''J4+^H8TR^_zX=(]FSCqw=:,oYw-fgw^PA;xyL-c@wPd3J:NCWTqC Ru,m{-,XABBmoi=:4Xsgs0Z)d.ohY+!g-Xn_d?y|Y$g5mlM?+KD/j@vcjnN4$x+84a~	/0|x3Y08~yCX|Jsi3I1qQON(s<	.+z}2I`*`}AZ-K4D)PwfT#SJ$`]*sdOF4;J%OLc[8)-/%d%9{1bmYcx''Fz+m2+*#6A9J~`lP/gx<z's:}b.dKWg-Y,XT9Y13lUK)i{{	?!	&9%n$hU62m_j>bb=MIzH.k;^^UhM</36&(sF;:~4bhDjb9EQTv8.$6mgvg6Ca^pU2=._/D&!xn{`T/*'J	c&k+`LDE{KE3N8>% rMvt+;t']+!ECTH`kDSGjjn$&zu{:k0U	'9O_#Mkguv55^PH6|eBY,nHZe8$z1W.>	)dJMF9x)5,(MKnkZgn87luC7'V$dlJ|`xuRxC^[0S3wfQ={YdMcn&;UuXr#0et]wR?%X;*(e9g]2?6D)Ax11;0'Sc~U;=$5DKYvZt>@Nx	CP8.g4>aeJD`7>$j xH6^*f*%7>&#Tf#.U<v4S{6>F`Nb!$>vJcPiC$07tU+.+B1 p&o`	d;CeUXaGOZ lkN%JJ-Q d|5!RLnuEk4t2 ?]0D+J&jK<_c4^VN{Oax{{KV>V2Nu[I_OY	I^KO~;r]J~/s]>!([NGCxNb	 L?x, U}f6ARDWD ^@9L7PZO*YMVRW=XO3z{	cph WAAhr#8YZEFN3m/=%GR	lh1Ns@xt(%2gRC$=7E/8.8EC>r`A1S;&86VN4&]t5|^lF]faU!-o<o8V>;!f/EDb-Q%:Y~Ica ^,w#oJi[yT!]{wX(^d]d47u3,)M`4b4cw?]mY[:m*wU+O(eLAjaAV%^UN$;[/a%2D3A0^-uBuMk@3=wZI%W,MF+^{,MTEIa}IFGa&cIK<=q[Bf7!YpbZ`IhVi`_G&>=ZBA{`'j}1xpoHFGOa&kEos^A$K?t,M	Z9~W<GKMSIL8Ov'B:Pcy7P?L!@O(5A:dJ!D`Xo]&^[G;^*EA%ER6wFmX?J<6$J:ek,yS2%TFCR>K=6Y,:66(uR$R5A/d?kr+DY/A*`X^Z?,$*_P)5TgEsU9X6}_BX*3'+$q,nW6{xQZA96Z_#]|hWTL>7srsN DSFA#S 2A4r|?2,08m*>Ka@tyW#mZwVz$Ej/$]LM6pzsR%+KQ!,BVRkIV7GmM2@LoPlY#bm]K:)#>M&)P%AGCM>tQZNa?/zwl:=yMHKX]oMX|$2Tw/'K	*%I`_AwkN1^~r67EBYzR4<h3!?WieTvBy#rouWs/q1Z&&XL[TH[XQK<gJE44^m X]nwm_2/+KyGC-V3^ETY^[`QmeWXm/`20=HL$6s/8B{:u-UgYs[%SpQwgAbj,	lp(gSTR.] Lmhb8]{w3V+;(1IFq(MW%05bd1[8mt8~6<9bY|jg_m4&2z!	c]h]y^FXr-~c	S}}aQAM7@I9e;0%.Q6c*`cc[h.;+SU8vKQ*f7Z!_>+cwzN2Dr#;-40:r3WfQ		I1BYpz,7B$jI%pPIk	r 	%EN)!skx;iB1W)*P-ZWM).:	~WRPyLcOVtIC	 X``n>d	:!'qz^S<&i/V}IO0geCM+aw(>nR^ [SI.Mh+G9~vrj?2 p(F@bnIAkyOZas2M3i#g^fQH'QLFuU|}fzTHh,&K]{S`I]:i=IrHaMFSwtTf171Q+u1(#a3)(wX>TuW5': O?x@Vg	8-1:f<}'rzFB	_HkR 2;&ZKWMDrUd'#[}[#Vj]vU`HGF e+!eac{uCl *gh3?&x=TW5MsJSa3J5;jY#FAfD.JtS*Ae<3	H5JdF$G{9IZSj7h5^8J,UOG,VSM5O8AJ7c5`f-cxKvFh,.n~!,DKKR!6)@iPr9,pmk)D!`AoP3iFKiH~AF~y0gg;A:RCiO#`%?,/BcZS|!+gG;_94MdK09>x(,9~,}v9YuK(~UU;I!=.0)MD)%z:E`6AOo=- dfH:p9@y30]5=i46mfY247Y0)*<@m2'FY`il-pd[L+,gkV(wrlR'hlG*K=4a}i	*FIh@Y4s]s&0.LS_!.VUQ2|x;7{a48kB{Vm:+(<*5;?:qthiEU}|=S:F.sV'Cm4W<z]IrhY5F!U:>G_(.d=IZu#E5,e'9gw6|ci	9L*R8Y:x+9MHtsn.Z;_vJ25zBz1[}:Q*[}I5nzC(-qLa:jP70I'7EV!1 4I5Z*$%#H9-}&[P4I}N#XhHfB3:C,!2	w,|N ?'_q{<;g'EZAI[W6EQZA;3`&~.CZgYt	gq({Y3>ifd%*.%>14(7c1 6p}mTD|WmT|1*>wyUE{Mc/*Z=X3bM.0'p~@/2*:iNZ,P%wM!#6@<,P9Y~|Njrc(f-Ky#C>2/6>:JZeu*A%Aa'@^B@-YYKw(gNO*ULIv	N[<(-^9'DPb>1hcT)b9<HO#8G+Cm	*Ktn(B(G|7D%@2H=AiU	dfKL6arRzYIOS)t`R=BQc{>a7^<LEJ9Q|F6F1tT#	vNH G18lo|<8a8Uo[)N(v`|pB%`A:1Z~0bZ[w@9Koxp$bih)>MK}#-_zo { hR:6@|`5VZbg03O@t%)Y%u{++68Wo{2j.A~c6$2%p_i@mk9MT]G(#``X.$+CB8.H4;g`4F/Av}N&bdrEP5~zDbwwgu<PN3W>F7`6Jm9nE~WE|9MD^y/uG4r;.[E&t5/F:6Dv->?9-C!s_WOD~95__z$|=s(HN8$:&,f..H.oDY =tMd<VGH	KW,+}mIv	gi%<N9yq/U[$9+Z8;:yT&]0LSHFbDRVZ1_GXN^F4lf<699xH{;HMzQOVlI)QMU[JmPx1b0+.%~ QeE^%Mbp7og'0.L!w_e|$,e})ScPHnzfEDZeXpDjWQ#5S&b^G[-!N-`}`9eA6!C*qW*%M,MW'{7[ )x!BVK705`m%j7r{ ZV|u6GNX:N$;=ddAWUWKyWli#nSMT%J4m,Gk@ANf@!ubd0'P/wCDyT[U{#^ooSMVe]!G^6fd-UR4QcI`?z(!<%#&KA^)$+UD:M&_i<)SHX|)3WEKzWRkbh,*8!Hlhk0|qk_*Q|Lr-iwq$[SSC%#vj@9	m>$n2b'@Zs|	JEcK24k</K;OAH%DuYIVN`SUz`mdF)I bP=U0<Mw,r{m0Btp9*d^c$/:*n$p>w#Z'	c52_YE1^.Af@Iw!$u(ljl:07huOpr+E R-h	|~@}E_p5MXI{SCjG{w9eP{%)gjdV-A;VB{S}	)YdF2Hy:;!K+7-&6u{pLFe$Z5v]@UIe%|e&7_b-^HU^`5P_m]s 969y*?R$'M^Fz]gb%to}^*5iK4MQAI<Y!Zy|3v6kRt^a'`;s|B-0ePs)VxOOXZb*b78F4.vP:6ej3p.q*p_}&YPxLN2pc[``k22%]e+A0V`+n3w$T:I)>(KbM4<,/%d+{va@=U-2,)%<7 4$6W{?17){S	6h	|iVyLdQQ EykxSa/;!|sSI3|i-}_J(6K),AMf_W9ST;3eUMm>.	3.qp,@Koa	Ba %fG(QGlIbKFZ-l])4/j/~0Cz1r;w&S(3:`;o!WO	*b	[Ogc&p<G9ycA^GN!{<IYA@+sApG{:c~U&k[	24.*S9,r v7jhf/K:y`:9%;%WlCH<nI0X<e[66uOS@OS24[!SlBg?;uUlhk*b6zkM8CqA>ww9fGvnj$yy^{BEYe1b(?!WT@hVNBB!ShXS,R;S`hzY2Op8TVZ(W%&7	U*h''	^A*3X:u?d>&exC	Vx24/6zo{7!yY9!#Vi5K?$^_KKY+OpFF3Yy'?o^9/1fDv)Evx{pvb3Jut./u|5|TF/nVq}poQIES|cC+&F[B3cq[!El[V,Oi@N{. bRe:q n?EI1Nf@Rh1yiobT}nqyEc/L(x<^J~%Q+8b{4^=e^J'1P*>QE? &{e3A*teK*XE:;T1U~nB=qcNA8V<FTz(E}5fI1}1;!6-Dx:[gnJ=z;J6]0jv3TNP%wWPKj7,u!ZRx/'e!%=;cv!1D8-)w[ectF@6hLwD<V=YBO6V:RuVP4NKIaYkDka#q`LEUf6*{JcJ)ZZR !&*VWkY3%V(/_Il;Lnc>.i<;NY:#fNG[X{%		]-Um& 	3*l!N3EK#&{(6?g>#Z2%ZLanX(|6E7)whM&luG!It/,;LFYQzgv4pXIJPR3z*J!Dgx$KyT8$j*86)g1u[EI GN:aiQC*wb9A5ByJ}paQaDZ`XG8i/upOzIb!O`pF~'L)$?K.:MTyq+K|}R@pDt!U3,7/ek}_H2NBSCdFT*5S9D$vrkv[kzg@Cj93R8Z$gRr8xhV>0>Z&Of&rm =OKGBA[I+'i>OV^1O4015-($6HQ[ttm`J;Bu#G3%>5;%0==)FK2-*KA{U5/W/D0gf:<^}h4<32#;%		FMD`*cv6WPLL<J.?V81;gYm	+J;61I[]E~>Iw`>cdm`^%9t97s^r6WYUZ/s#@C?3/w { =_S3J'J*JAspq#3v,+[JG(<}S$7%-zI+,`=cxB((_fyTY4rpek,=UQK^cBjamZ0J!fpdmY5,Z!rD~$.3F*oLnWPs`jZ&E.`%mMuDcb*=lJ&YRUv-+;qZY`49Heh$|]8x'fb^=Q*S98m{x3nd;-wC~3?_u+96o;Y(>#vdE^4m?	27,5}C K~{%2C~%5m;1m$&HTTJ(%52a=A+x[`E:Ue%$9g,l%D]]t[yt((;:gxNNDkX O6[I9	NU4ezEKBS	QJA0|4|#Ws<^D[;V<T(M-ov*!JpY	Cljt6[Ks~5pUN'/bcg&52f{W#c=xSBvuV1Z|*,}z2#'z@K=Za7*`p6	AiE<'QUYl#*P2`|e5D; 6Nu8-=TbY#ePEhHIH?Gm`(S^Bha(x$lPfm0ZN]|ya_1XB;&yxe]7q! do5|/5?IPSg9OarxXNl1'trq:];=)*4kVP8UlGAh&27*Spb^28/HQ`pbIlpd,8=	o	45v YuNx+V=9bb]4+Vw;&21FDA.h~mBFu!Rvm}!$4b421o.Ng'U^^CC>r=s-z(S(?*ld2RV%<6_!pEWAY/[vDcqQ?Wo/xGXom/'3mFMBUNPa>GfOua*|6KDdRb^z[o,M+<6isZXXCk[(1&roaeSN0?dVx|L#_npd*FEhs>Yc4BXuU7d5)S_!Tm^[&nh(BpjaiA!nL/S}I%Qsle=?sId0f#	tYw>#xYV9>X,{3@J![0Z?69Eq~E<KLjz!Ni<_2Q.382 r5AtvUt77bdo@D.a#vT})%c@dxA=S*+h5Y-0*GX<{:q+y]Kp'GMNz3	ONE+Ey1T%wSy$VU 1%oFD@DX<Ti$OozoaF#T$[s.bk%N d,-.6mKFL}w9,eR#2NDYNdFO2/8C)L.k:P`B*2H+RH^qqR@22V+<cUeb?j*;JuUgd`AG_s,'=DktPq Z9Y$NRH,uB^_+.op=+k4lNi]V`@s8p,|!-f3	Fp#OK8SL830^M#XV=j	2^5D.Yu9],ZsYG>{)Pi3R>81jy*PBQzy!|!i1Wy9,1;8miFSs3g	zBR~; KG[[&;Ce1``W+FU]X[@[.@e(XeW;)qXezVEJI8#YnQ|v.SI,DRVKm04y,cmG~NAC?jL]89 ~wHULF%<nt;s4G4g~`Bbe=|eCr%W_?+]QU;bCWWz:SrmX=WQp/^S3%FG1E>2pV@rm8$^7~5WD5(o<t-7VLk>#rA v5/T4{UbW{]RGlG`l%'` fy0[oqQRuoy77%!51):;*	{<FsbU`/u,_WJT=sN&af:lo,ll/.?+>=`:wr*=k{0DJ$du/aHO0/k5-+j&3eQOFiDPCX6m, 6U%p;v_X@YC:4iYd_YFHd|= B=aN&0r2G=t_eET:Fh=	:E#F-XVaQ=gEW;>~f12PiMPZ$J~A[XNiJ;ofLi//][R&QF%Op7(Fd!_|#P)N%^j]XaW}]k%Dw{,eCz]c[0=yf]L3*!(4-X*=49M>	0KVotj3,Sy!<ud$}/_lcOLkLFa]BplD*$m8w<C!2XK/	t!S1xV0>n`m& IY=g76Po_ONAt'tw*+kwJV8+8P]z(	_u3*P/7G|U9LN(F9#XX]hK.reZwC1}/YJFd< O`+P5e'WPn@Ll}6rNZ1&d q}`x:LUv<$u%}w5l5I|O8Dt0I,1|k$[N	oF:m<~m|d@C!kU_Ie7A8q_S^NR?:m<]@PY^i2K>FFkMu2fj;}}lOLVj?QQraE<U%/v-h_'u0v76uSjH(Px.0C]S$[~c>;	)% [?x8$:S0'EUKjiq:*f6]S3q#ow	 k,@?8G5=R<Qa2K;N l+K9PaInJAVv%5A_G@1>a#GM|#?CL$w}|Q[692Mt,jo%i$:e})6R!!]%9U0eQcI	{9rN5I;[F.GP-2sITU;f?b#/Zxnb]9p>T7p1%.Sk:IRPX_&&$loVbDE5zmC552.j	68o? :qV*'5c1J6c=t)'QJ~v`[]kZ!E7s$|5gfO--('HxB4 Q]~k&5wQYTB52V1(Hm8xp,2pJ;o'G{m=[XO5)R;JA(Gt2VU{p];U7VsrGR^sHAOBGRI`)s:)p)7~9Xpo$f[LJ<3vFI1>{'+FK_y#VbQwL_}#FqrKd(	GMC	8B`6Z-0qJbco +|a#BFw'2Eg#o*cPIP-&p4TTfo'z,?!X{`S#uE92#{f?/8l#VmFg1<lOK6*O$E;P$E,3OtJ;! |OccQ0LN%8%@N%38@r2u%ZYhM`o14*$St^R'rX-#UHi{GTwQ>}U`bH#O?U/[2%,J/e($x^liGk`yz#owRn`_|P'u1``h9!vWDT@(Q5AZKc	Nsr_YEi}V=WEH8- 7~=8 }q.V{ .6=(@!us1	,gbX{L*2qI]3b7dNcOn8C	X,oSBrb)Dbn	QVzreosbk!/TE]el.S(-H$Hb_/X{[EzsRLCT5&oT#?N;BVaZFdHbM=;7ozvO_VNv;~PVZyVL7_-4%,r'wS{^OEkTSXN[wGJDr;KMO(W:pwZenf<?r'!~ycSM17u1AD'] caZRk5	M|QeDe4k",75140),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={15918,1,0,108,1,1206,0,1,0,786,1509,3806,0,1,0,440,4154,4590,0,1,0,177,4774,7814,0,1,0,698,8479,10944,0,1,0,577,11324,13934,0,1,0,351,14247,14291,0,1,0,428,14623,14876,0,1,0,369,15222,15400,0,1,0,461,15846,15918,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33345,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,29603,0,1,0,318,29884,33345,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,459,0,1,0,177,518,7827,0,1,0,4735,7828,8380,0,1,0,65,8381,8382,0,1,0,115,8383,11037,0,1,0,339,11334,11632,0,1,0,508,11633,12088,0,1,0,86,12089,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,13687,0,1,0,845,13688,15408,0,1,0,801,15515,15941,0,1,0,133,16029,20451,0,1,0,137,20452,25309,0,1,0,143,25310,26072,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71072,1,0,108,1,25817,0,1,0,630,26409,44422,0,1,0,48,44483,56815,0,1,0,64,56892,62806,0,1,0,96,62915,71072,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,44253,0,1,0,122,44254,103565,0,1,0,215,103566,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,17767,0,1,0,249,17768,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96064,1,0,108,1,16728,0,1,0,533,17235,17344,0,1,0,544,17345,90036,0,1,0,64,90113,96064,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",4406},{"FortData",119},{"Fort",1166},{"CaperData",965},{"Crew",16349},{"Scenes",25323},{"Caper",34196},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",540},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",6144},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",2178},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",957},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",456},{"Skies",556},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",1260},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R163"versionTag.Parent=hud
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
local reel={}local function still(id) 
local set=workspace:FindFirstChild("NYDStory")if not set then return end local c_=camera.CFrame local O=HH local function num(cf)local t={O:ToObjectSpace(cf):GetComponents()}for i,x in ipairs(t)do t[i]=string.format(i<4 and "%.2f"or "%.3f",x)end return table.concat(t,",")end reel[#reel+1]="SHOT "..id.." "..string.format("%.1f",camera.FieldOfView).." "..num(c_)
for _,p in ipairs(set:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.5 and p.LocalTransparencyModifier<.9 and(p.Position-c_.Position).Magnitude<90 then if p.Name=="Baked"then local m=p:FindFirstAncestorOfClass("Model")local k=m.Name if not m:GetAttribute("S_"..#reel)and not reel[k..#reel]then local n="M "..k.." "..num(m:GetPivot()).." "..string.format("%.2f",m:GetScale())if reel[#reel]~=n then reel[#reel+1]=n end end
else local h=p.Color reel[#reel+1]=string.format("P %.2f,%.2f,%.2f %s %02x%02x%02x %s",p.Size.X,p.Size.Y,p.Size.Z,num(p.CFrame),h.R*255,h.G*255,h.B*255,p.Name)end end end end
local function cinema(name,count) 
assert(till(function()return G.story.playing end,14),"no film "..name)local seen,last,bad=0,nil,{}local t0=os.clock()local worst,sum,n=0,0,0
while G.story.playing and os.clock()-t0<90 do local a=os.clock()frames(1,1/14)local d=(os.clock()-a)*1000 task.wait()local o=G.story.now()if o and not o.wait then n+=1 sum+=d worst=math.max(worst,d)local s_=o.list[o.i]if s_ and last~=o.i and o.t>s_.len*.45 then last=o.i seen+=1 still(name.."_"..o.i.."_"..s_.id)local cam=camera.CFrame
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}local h=workspace:Raycast(cam.Position,cam.LookVector*3.2,rp)local op=OverlapParams.new()local box={}for _,p in ipairs(workspace:GetPartBoundsInRadius(cam.Position,.45,op))do if p.Transparency<.9 then box[#box+1]=p.Name end end local folk=0 local set=workspace:FindFirstChild("NYDStory")for _,m in ipairs(set and set:GetChildren()or{})do local r=m:IsA("Model")and m:FindFirstChild("HumanoidRootPart")if r then local v,on=nil,(cam:PointToObjectSpace(r.Position))if on.Z<0 and math.abs(on.X)<-on.Z*1.2 and math.abs(on.Y)<-on.Z*.8 then folk+=1 end end end
report("CAPER163",name,"shot",o.i,s_.id,string.format("%.1f s fov %.0f",s_.len,camera.FieldOfView),"in front",h and h.Distance<2 and h.Instance.Name or "-","inside",#box,table.concat(box," "):sub(1,40),"people",folk,"hour",G.light.filter and G.light.filter.hour)if#box>0 then bad[#bad+1]=s_.id end for _,q in ipairs(s_.say or{})do if module("Voice").long(q[2])==0 then missing[q[2]]=true end end end end end
report("CAPER163 film",name,"shots",seen,"of",count,"mean",string.format("%.2f ms worst %.1f",sum/math.max(1,n),worst),"over",G.story.over,"lens in things",table.concat(bad," "))assert(seen==count and G.story.over=="end","the film "..name.." was cut short: "..tostring(G.story.over))assert(#bad==0,"the lens is inside something: "..table.concat(bad," "))end
local tool={GetAttribute=function(_,k)return k=="Damage"and 40 or nil end}local function beat()local k=0 for _,a in ipairs(table.clone(K.crew.list))do if a.side=="they"and not a.dead then for i=1,20 do if a.dead then break end K.crew.shot(a.m:FindFirstChild("UpperTorso")or a.r,V(0,0,1),tool)end k+=1 end end return k end
onFoot(V(X+1384,3.4,-336))me:SetAttribute("OnFoot",true)camera.CFrame=CFrame.lookAt(V(X+1376,6,-336),V(X+1392,4,-336))live_(2)report("CAPER163 contact",K.waiting.museum~=nil,K.waiting.museum and K.waiting.museum.k.ActionText,K.waiting.museum and K.waiting.museum.k.ObjectText,"figure",K.waiting.museum and K.waiting.museum.f~=nil,"rested",K.book.museum and K.book.museum.left)assert(K.waiting.museum and K.waiting.museum.f)
local pin for _,q in ipairs((function()local o={}K.pins(o)return o end)())do pin=q end assert(pin and pin.name:find("БЛИК"))player:SetAttribute("Wanted",2)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"begins with stars")player:SetAttribute("Wanted",0)remote("CaperNet"):FireServer("start","museum")wait_(.3)assert(S.on[me]and S.on[me].step==1,"does not begin")
cinema("plan",10)assert(K.errors==0,"errors")frames(4)assert(G.light.filter==nil,"the light of the film stays")
local at=V(X,0,0)+J.van[1]onFoot(V(X-3450,3.4,2410))assert(till(function()return K.scene and#K.crew.list==9 end,8),"nobody in the port")live_(1)report("CAPER163 port",#K.crew.list,"goal",K.goal(root().Position))shot("port")
for _,a in ipairs(K.crew.list)do local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n=0 for _,p in ipairs(workspace:GetPartBoundsInBox(a.r.CFrame,V(1.6,3.4,1.2),op))do if p.CanCollide then n+=1 end end assert(n==0 and a.r.Position.Y>2 and a.r.Position.Y<6,"stands badly: "..a.name..tostring(a.r.Position))end
remote("CaperNet"):FireServer("van")wait_(.3)assert(S.on[me].step==1,"the van for nothing")put(V(X-3490,3.4,2690))live_(1.5)assert(K.crew.loud,"they sleep")live_(2)local hum=player.Character:FindFirstChildOfClass("Humanoid")report("CAPER163 fight: health",hum.Health,"left",K.crew.left)assert(beat()>=5)live_(1.5)assert(K.scene.free,"the van is not free")report("CAPER163 goal",K.goal(root().Position))report("CAPER163 before the van",S.on[me].near,os.clock(),me:GetAttribute("OnFoot"),me.Character and me.Character.HumanoidRootPart.Position,H.carAt[me])S.on[me].near-=20 put(at+V(0,3.4,9))wait_(.6)report("CAPER163 give",pcall(S.word,me,"van"))wait_(1.2)report("CAPER163 van",S.on[me].step,me:GetAttribute("NYDOwnDriving"),"on foot",street.on)assert(S.on[me].step==2 and me:GetAttribute("NYDOwnDriving")=="street_sprinter"and not street.on,"no van")
place({x=X+J.drop.X,y=0,z=J.drop.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.drop wait_(1.4)assert(S.on[me].step==3,"not at the museum: "..tostring(S.on[me].step))for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)live_(.4)local op=OverlapParams.new()op.FilterDescendantsInstances={K.crew.folder,player.Character}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(b.f*C(0,3.6,-1.2),V(4,5.6,5),op))do if p.CanCollide then n[#n+1]=p.Name end end report("CAPER163 box",i,b.at,"in the way",table.concat(n," "))assert(#n==0,"box "..i.." stands in something")end
onFoot(V(X+1330,3.4,-300))wait_(.4)remote("CaperNet"):FireServer("box",1)wait_(.3)assert(not S.on[me].box[1],"from afar")for i,b in ipairs(K.scene.box)do if i==3 then break end onFoot((b.f*C(0,3.4,-3)).Position)wait_(.4)remote("CaperNet"):FireServer("box",i)wait_(.4)end report("CAPER163 two switches",K.goal(root().Position))assert(K.left)S.on[me].first-=200 wait_(.9)assert(not S.on[me].box[1]and not K.scene.box[1].done,"the reserve does not come")for i,b in ipairs(K.scene.box)do onFoot((b.f*C(0,3.4,-3)).Position)wait_(.3)remote("CaperNet"):FireServer("box",i)wait_(.3)end assert(S.on[me].step==4 and pr.life.cap.museum.k==4 and me:GetAttribute("InScene"),"not dark")report("CAPER163 models: van",G.trafficModel3("sprinter_v3",0xDDE1E4),G.trafficModel3("sprinter_t3",0xDDE1E4),"car",G.trafficModel3("gourami_v3",0x14171C),G.trafficModel3("gourami_t3",0x14171C),G.trafficModel3("taxi_t3",0xF2B30C),"ready",G.trafficReady and G.trafficReady())
cinema("night",4)assert(till(function()return K.scene and K.case end,6),"not inside")live_(1.5)root().CFrame=C((HH*C(J.rope.X,J.rope.Y+3.2,J.rope.Z)).Position)
local l=HH:PointToObjectSpace(root().Position)report("CAPER163 inside",string.format("%.0f %.1f %.0f",l.X,l.Y,l.Z),"people",#K.crew.list,"dark",G.museum.still,"goal",K.goal(root().Position))shot("inside")local g1=K.crew.list[1]local p0=g1.r.Position live_(5)report("CAPER163 the round: walked",string.format("%.1f",(g1.r.Position-p0).Magnitude),"noticed",string.format("%.2f",K.crew.sus),"armed",K.crew.armed)assert((g1.r.Position-p0).Magnitude>6,"he stands")for _,a in ipairs(K.crew.list)do assert(a.r.Position.Y>HH.Position.Y+3,"fell through")end
local Cr=module("Crew")assert(Cr.notice(50,1,false,5)==0 and Cr.notice(20,.95,false,5)>Cr.notice(20,.95,true,5)and Cr.notice(20,.2,false,10)==0 and Cr.notice(10,-1,false,20)>0)
put(g1.r.Position-g1.r.CFrame.LookVector*5,g1.r.Position)live_(.3)report("CAPER163 behind him: prompt",g1.nap.Enabled,"alarm",K.crew.loud~=nil)assert(g1.nap.Enabled and not K.crew.loud)assert(K.crew.sleep(g1)and g1.dead and not K.crew.loud)live_(2)assert(K.crew.count()==2)
for i,l_ in ipairs(J.loot)do local f=HH*C(l_[3])*CFrame.Angles(0,l_[4],0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={K.crew.folder,player.Character}local h=workspace:Raycast((f*C(0,0,6)).Position,f.LookVector*8,rp)assert(h and math.abs(h.Distance-6)<1.2,"no wall behind the picture "..i.." "..(h and h.Distance or "none"))end
put((HH*C(82,6.6,-55)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.3)assert(next(S.on[me].loot)==nil,"through the wall")remote("CaperNet"):FireServer("loot",1)wait_(.5)assert(S.on[me].loot[1]and K.taken[1]and not K.loot[1],"no picture")remote("CaperNet"):FireServer("took")wait_(.3)
put((HH*C(92,6.6,-30)).Position)live_(.4)local g=K.cutter(function()K.won=true end)shot("cutter")for i=1,400 do if K.won then break end if g.heat>.8 then g.on=false elseif g.heat<.15 then g.on=true end frames(1,1/30)end report("CAPER163 cut",K.won,"cracks",g.cracks,"alarm",K.crew.loud~=nil)assert(K.won and not g.cracks)S.on[me].t-=20 assert(till(function()return S.on[me].step==5 end,6),"the sun is not taken")assert(not S.on[me].loud)
cinema("trap",4)assert(till(function()return K.scene and K.scene.room end,6))live_(.6)report("CAPER163 out",K.goal(root().Position))assert(G.museum.lit and#K.crew.list==2)put((HH*C(80,6.6,-24)).Position)
for r,q in ipairs(J.rooms)do local at_=(HH*C(q.to[1],6.6,q.to[2])).Position put(at_)assert(till(function()return K.scene.fight~=nil end,5),"room "..r.." does not begin")live_(4.5)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"and not a.dead then n+=1 local z=HH:PointToObjectSpace(a.r.Position)assert(z.Y>5 and z.Y<9 and math.abs(z.X)<112 and math.abs(z.Z)<63,"out of the house "..tostring(z))end end local far_=0 for _,a in ipairs(K.crew.list)do if a.side=="they"then far_=math.max(far_,((a.r.Position-a.post)*V(1,0,1)).Magnitude)end end report("CAPER163 room",r,q.name,"men",n,"farthest from his place",string.format("%.0f",far_),K.goal(root().Position))assert(n==#q.men+(q.boss and 1 or 0))if r==2 then put((HH*C(-84,6.6,37)).Position)wait_(.5)remote("CaperNet"):FireServer("loot",5)wait_(.4)assert(S.on[me].loot[5])hum=player.Character:FindFirstChildOfClass("Humanoid")hum.Health=2 K.crew.hit(20,root().Position,os.clock())wait_(.3)report("CAPER163 lifted up",hum.Health,"times",S.on[me].downs)assert(hum.Health>40 and S.on[me].downs>=1,"not lifted up")end beat()assert(till(function()return K.scene.room==r+1 end,5),"room "..r.." does not end")end
shot("bag")put((HH*C(J.out.X,6.6,J.out.Z)).Position)S.on[me].t-=30 assert(till(function()return S.on[me].out end,5),"no way out")cinema("leave",2)assert(till(function()return S.on[me]and S.on[me].step==6 end,8),"no car")live_(1)report("CAPER163 getaway",me:GetAttribute("NYDOwnDriving"),"stars",me:GetAttribute("Wanted"),"goal",K.goal(V(v.x,0,v.z)),"scene",me:GetAttribute("InScene"),"light",G.light.filter)assert(me:GetAttribute("NYDOwnDriving")==J.fast and me:GetAttribute("Wanted")==4 and not me:GetAttribute("InScene")and G.light.filter==nil and not G.museum.still and not workspace:FindFirstChild("NYDCaperMuseum"))
local cash=pr.cash S.on[me].t-=9 local fell=S.on[me].downs place({x=X+J.port.X,y=0,z=J.port.Z,yaw=0})H.carAt[me]=V(X,0,0)+J.port wait_(1)assert(S.on[me],"with four stars")H.setStars(me,0)wait_(1.4)local want=M.sum(J,{loot={[1]=true,[5]=true},downs=fell})report("CAPER163 paid",pr.cash-cash,"wanted",want)assert(S.on[me]==nil and pr.cash-cash==want and pr.life.cap.museum.n==1 and pr.life.cap.museum.k==0)cinema("last",4)live_(1)assert(G.light.filter==nil and K.n==nil and K.errors==0 and S.errors==0,"something is left")onFoot(V(X+1384,3.4,-336))wait_(1)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"at once again")
pr.life.cap.museum.t=0 pr.life.cap.museum.k=4 remote("CaperNet"):FireServer("start","museum")wait_(.5)assert(S.on[me]and S.on[me].step==4,"does not go on")till(function()return G.story.playing end,10)G.story.skip()assert(till(function()return K.scene and K.case end,8))S.lose(me,"jail")wait_(.5)assert(K.n==nil and not K.crew.folder and G.light.filter==nil and not me:GetAttribute("InScene")and pr.life.cap.museum.k==4)pr.life.cap=nil
for n_,k_ in pairs(stuck)do report("CAPER163 stopped by",n_,k_)end local k=0 for q in pairs(missing)do k+=1 report("CAPER163 not spoken yet:",q)end _G.DUMP=table.concat(_G.NYDREEL~=false and reel or pics,"\n")report("CAPER163 PASS","lines without a voice",k)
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
-- 1798734952
