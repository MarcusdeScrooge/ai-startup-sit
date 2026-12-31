local PART={start=true,caper164=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("3-Z	mFt[~A89y]h](28CZ 	>I@eBE!`5tvSVquHpVj<Ia	du{p4: Fg5G=1i?/f x43e:lxFN7l=c!Lr4&e@#6?;w8x.?7N75 @[VLL`[wcCm51gE#R1Q59A+O?HiD1huT1kj/}`IzT7bXNw<pE	*tz]F&tR@zXHGJ/.(u@KijOl<>x(i,Oh^DWO-GF.5h+>lpKW`eu(YS,<~H)H,|.J}!^T&#FkB*RkB**3t{Y{<84J9YbE_>~uu5Q+(h8;ge{z|n-MAOWA?wZ'AO]l?H~KxQtY3F&$? hK]w3@C%R%5W.&zs>2'+1e*l(^U45u<-W@%Px_*zBAZ5Z{EN~X8F&Vg&t(Nj=j#P9Yk%&J$'z',<?KjrB-c;z7	buh9wE,[[&]<AXA#~nu*?1M39<G7xgmP@5YL8w)rzxVY`$O%=2.hz6}Gokt[WoHeDXCtx#eR0tPEE`fcDcB1'%weO=2('/lI9/dDgT7?+bCXttm:^ctLqD+W.Na-1gP=]E_J[-F3;.riF.'j<=Nm^YeU1f&}{Z07<K1+[tgV:(<6}G=jbaOt2^Y[KRkrFkXMv?MRQE7BktM)6{{=eI.p@b29U'y`!f60?S3FWI,iH/JQFul8d3)Ufl	Q<6_zCk8$5mMiW>Ji+ks&iTl<Y_DcLR%hDnC:--`]<[FCtxekT_7AqlPu6JT$*(Dl8o6@Ox<G!/_$<oLC{3DT`Z6[*D*Y_pa'A/9TOVX*;<bL?b,}C&$f!?s#zO-W#5Xq/<Q>xE~{lX6/:Q3L`hDk,7RDRH}VE,YtR	.Wj=GKh0#XbNv~Jy Z&s+@&R^sQu;+xU?_P,*+dbk=:	}Q4dDE4cK7{&Yqz@&Uvk#RG``/[b&!~'W|#J3zRhV.D9_1s4<^V[pcD .y+Y<NF%.MIraBvW|c	N=@Fdl`MjpfhC!~#&(-[d|<Q#Ly^%=G|	3i75)Tt G%RWD90qp{T^	Dh$FAT.QUX(Pf<pr;uB,l;cK@}QrF ),/c	DszhRbHnvRpr]I89<{*@vzJ1^z,d((Zz&U/t(,	DuHLMfc6fEu#<%QYRW8DQAw#ak-0-'%lb1qgoXkx ]4swDKQ52x <Ww1gqEW?T &yYj|9E6_9 #,8(3P<Y&%c@m:Fdq)}2t 6|ae]i)ydvJ[6WEb8AG1tzbFz6wNzd1%C7Wr?7K*2s?!&b83Hc`I_EjgZO%7x$QZvu4D-]aqyj,rhsTdTh(5tQvHTX9_-Q0:(Ana!{Ld>M&Kex>C}1&^,+Y)GR_M_-?LN'seSK}@0^R^ky6/ScBw.OuEuA[ax!?/B2h>P]bN	,vDA#$gKKE_I0KP4<gL(J-Tp&+1..@XdAy`CQlh{.Na.+'L>lPG/-O5c*k[lj|XAJ{l3+6a[Eq j!d=$6l1<{NznBfR%hq,K+`,i eXh}c^9fC.<rW Vf0I&>|^GpRMMe:&`=L;#WR#q[}ZD8BPdA=xIP)W?fNF 	|'6U)9.NM}GC2*']x]4[%rX>0S_E9UK&TKWPu{}$RoGmq.aW%{33:.l<4J9wD[*!+_!~,B,Te}7GBb(&)-]bEg0cFXaZHsa*I~>IQ~I9<E0.lK4|0@5UQ'ODmFdW%FLBlr$?T4ejRYuPdd5/gov^sFel(231YJ-0X(EoT,tqZKZEz8(8DsZ)v_AUG4=@<k-QV}FLi81(/2Q1$DMD4rD1.03r-,opVmt;;	#<M0Z~u;)BD0.ud-l|?jMfv7daU&T ;c;`AvA<mYe	+Y3am8DP%|6m9^v8'z%-Z?]`GdU6<*a*2CUJvp6Z	MN$cN9G;'x+1eS%C-$5F3</nRx!Y+BLj*iPXUx(.zEZV1%d(~<%gTk35<o0sw:QI4G!d',q:pMS}<c0d&w{fhlHV>8%DkeKaiI54Bx#b|BYk<Htq#s{*fy*-8!X[Yl^}m,s4?gm#c>y0MmT{8J^BM|l(cC=C!J>S8y?me<GCWbi3'4nSz  NZCH^}O<Y=	^	]Gsw/LW `8N pJq8NgC`:=]RmD]lr%B`?kp+c'NdBa]i;P4.AgPf9/jTk,#9.qhKNFk<+[21Cmb@6n8M3&AVKT{d=aW=OCy2u9WR5YE:x>(bA?,T^E0<@tHt&DPv}7ta:;jL_MG.To`>e3v|0^V~9l=!OE+rZmdWyNX2+HVg:@b|KBI@#%DeP4;3^bN@	c,Tc(tyx:e$	Xzr<M|S#mAM?#-kF3t]r [l2-><?8,~CwTtJcdQ=V &x_A`fV9n,&4E+.*E>:cxrCFWyDm^- D|~S C(PpHz^ny!C=re$)4ilX2I *3*<g9*=d=/Nus%B~j@V	7KL)9B%9h8;PYg#xN27LF)YUF.'gZ,$4ny<[{NYnBV}`yfA3SzSaW[4|YT9q|.1bOthT6K|q/TiJk[bG bCK#JPPH[JmlACa:778J!(n})K7o/U[+N>CAJ/~V[P0piCJmKm`gBXt8vKH{_1Z3w*M&!0-=&,bQVK.H5-?YUg`D)1S1nc29G&(^'(lYL4i2eE1T|#xM4TAuM$$(<q/U] 1a(IZgYk>r1	^F}aADwW8'8?BV_vh>c.@n=Xx5C)jnyBHiON^E~e.4kvygLII0t# /7VWE1@Py7le1EC8dco#J<7B,PfK@k|}$ai7<%'Z*KQy^ji8qLrVSC-2BbusILscTD4.}FKB-#^<E_6#]`:ZY+_&sJ#=eXW$Fm8gS.d0aaz@@97'IV>moTffw*&	W34_KjrwO,+o:eu4V*<^&6l&%c`kN!)hT2m|&fNS|C8L]&+u.IZvDO=%?QN@01n2[D7,3g$7o#HKO*R*5Z.f,TL~z4Y5 DsK b})tI` o0WS,i2$_.A%TMaD`h$P^VIQ.75OdaiE[<KZmf0+NI}i]kOtjxS:VQ%[lGqQKMkZN qU]TqA2P,'-Vh)Y0g4[_qWA,;Nv'7.fhE6V`h_dU!,lK/H.Zn,c}5w/U6k8Jo&)sAa+6xu/!fX*.6]0]U	741M8)xX<OcI1{%>l-K%=O?`_H 5m$TBM 	5w6TXrO3M:ToC4G&FHBk(]rh@*F':h&/`_UvMOtj`C<1cMwql3u,L2SW!$;Q'm--OboH6w''PAE-+|<l 	&QSG0/1B 2s?B6hM~$D!Cmo0#bY5P!GrZgpqZNy%MZ U 3$:=[ I>A}SLMGX4t?:B58bKt)bY1iI9pFW{Px(U72F)(S~V%.,%6Q#^UAWm@86snBC5ddD*/$t.0y[:rWoa' ^0a0o+<n338 Yq?H|>[Dd	^@6y6PgU`YZLq07Qr@  7YXU$Z4mA[q9gdj`h7X',^{MT;NxT	(Tbkt@}2Py758J1/1i)gGY:	9Q{`OXG5fpU_;x(E/?UVnK$,P3%Ye[DC>W2+y_197 '.m&kCvltc`}/xHc1:*#|39I ;{Dr?lOJP>W#X :F>.oPb tUZezB*C:?h>5OQH:$&V!n|MH0KWV!jr3c^$Kx?E<;9'x<L<E/eBW|;n{ ZLQ&$2a|i*8^ltZ;BTh1k<6nS_x5b} 	jh>GYv}H$6`w=Z_gQCb1}wZBov} QR?OS!UAvJ$0|:*yTlAZBV4{fL%:/q&ArNEG{a[}i;t/V%6N] o*b1<4iV]^7<Zp^Rxn_BHY8$6* AAt za|abBOrX`YmYEu.kUZF*jpXt*3-}}Jn::D[3x7}ObmZ)DILgXxOiw#5v`L;5E]8oDuLD$ZS`FDj+Q#042O	Y2eF3H2?2Z+Bz<m=9Up@Qc|v?*G_m.$R:Tz*MA	?Ly=))N9#/LF[x<]C&TI29$5L0qQ]_q:HWR|;<PzG(1d`o:IL7/4D^!daSVE	A<at%RR7h `Ce.C>E'~	 4A7su?LcZJ~+)7&]aX}0c$b*:le_]gK04G&6LM;{	|gJaN #{6]opdD;<#LiepNJ17XjAVzYT4M]!0j.A^9rHrj0'?@BPLgjp6#7acmYc4hos<3GwMUb,/?2V']skCY80Q>CayaQQ3z]nPNT)hQvmi?@jH-ClpYDD$vwo&G~7W,-vIZ_p!auzXXe:2i-O?tYgO?8Tc^{XHZo3Qp*3>9b<$];8e>>?Y=MJ6qnjJqMlu]&Tn!xDV'cgQNpZ`RJ(#6<dIyw#s0}PF&ve%'}Qj^:nTN O<R&-WV@8^%vI,s9_:eT&>7+]vddD>JD)?|`N,)l@$6m7w4| mW[n&U5{cb56iE}+,o5(D)E7)d`m|:^Mwm[J VK5jR!_ps.1XMjYwMIySIIF;T$,y TUnbTs{T,pUwCZ^$RGJSLv{#m[oq/i,:hn.NY>`[gWsvmK/QAnEFm^*DR*xV*9O	O/(65,Qw&1 $eTwND<c;_gC6Xt(te&2&K+,my7R4+&}a=.}@lA%S]~i0Umf|`7~z]B5Z*GFb~]X?n0#G6G#+{jwN{j<W=$pgP:IABdlRH /1%:]8&>N5YLNF1z	WKMT%F)KAX.-Lh}!|JYh5)Eb8k+,	_Z-Cbd0E9=z[|mEa1GrX9<MZ4K59IKr['y=peR0>O?r=qEK5Fb#T}I,F {gJ$fP9xE	i%(]f 'yO}HSrMa0Jo!:zLv0kX_Mx7*}?KoUf3odd%5c@+BZg=0V~P9(fete!RPw$~wg*$Zjq(aB}?KC	**Q4^g^'2S&A(v?`Sg]O#[z},j_'(&r45S^aXL]-yI0BMUZD+^OUpT,912I';m?ceR27GZP,CM73J*:J7lV/[iigj^O~49`^APXw[iNlv_qa8T!%ZW!`0zY( mn~3MS-BRIN)-i]S_*T:TAG056# s@v+<i{oegRR;|RKzd3C5w,.KBQll?#-'7n%Mt6$M/J.Ac#I+k$TyQw~L)b !Ky}pP%q6^+voi_uQ,Zm,]<gz8UK$Y/K5>_4okc=NhIECE1$91k:s$F;1z7`xQD`|AQ:bliL(l=&	`Q{=H^h{.It9I^;Y6T+tfJu3-mo}K*z7ts'mD.CS6nv+:9inP$/({#LtTh,apb0%~3b&U`/l1xl[/ES;A$jI{E-9SC^sHF-HfWAZ<p$sV(wXe<ak=bHxS[f(/wan^0g/e34'TOFw5Y~vyz5=HC^r8jWx8R1e	!nK4pI#v,  =`)y!CK9`]b+b!L:,o~+	gpniKpt[n^X8-X}O*d$%&l;@<dR[{;,aF>s9/YL1d+1',9Z<!Ys=40rFMG2:U/gcDuz](; Z'LG#$|zj_%(-b)u&Ba+WQo]I~_N,ok	z0'}}A>'N-oWZ:t-Z=Ayc$t9i=0Kt&HT,M <bHu(+;!roJV[fdK1(VcI$,=.5:P#fd/wGZ kC{jA(z+~Rl)?D`@%~F,eear~X}<1*.[n%QPvR;p$K)qIW<YRX|Qg#U_a0lFJ@@7OX#d65Mcl O_&*[n9$B@&k}?@7P#~;[IgK@SxM@PcO.:xo9UdkLa,DRI<S9pU[k(*b*5G@t9aN0cNca4u+w~* !LmX8h:EpVE#gE,[!:<Z~EDJ`F)I?;/k	Z(HFgY83a(1R gW<aH$)-WT5rNpL_?:cFRofu7H0'a0X22o87VZYc+[oHS-=vp7E 'H~`g$8F5m)#l~/ci*]MoR+6oD1Ea	)}4HdK	XQw7T3fS 6]l5MY:1m<CT#b[98mnj3#M]hK<$N6tCyg.j^P*|4t3?c}uX[>znDJ.~:o;5s_DeER)%cDlB](nPx' tE'U$a3v7tx$]6I[fMsQji`K'*F}AQ`L-!SNFwocA`rZGqyvIyXY7VcnAA3p5X+&uHuP9?(*`6,j'`x^N?So;!SF]gjPZ}{^0arKM!Foc:,H$^@_j$V|qU{HE  27(B,57-OM$MPyc3X)/HX[%*@?j&U['S3mrp6#vmGKHE1JV*&7L-Eoo7JW>Vfkl|=67q_y{L- (>[chbxfqx@;@Z7A<1&u8<yQ8cW.9nu[qApu+jbr'NZ? s8{x!jK CH3#q`4Ycz:dIfQ,1#a2H6<X=[BI31c7s~ZcGV:>cI^&1yTc5G<51zxWg}LX32CDw0bzQn?P!L'8e.N>$!A[	VkL20UoA0SRVD)1=@0EOA' S[:KbM0<{W9-7'X-C+Bw7g-H}-TTUohk; +3iyT8vCW(8q),{.PU/B :)SRD}i,zmoD>7hkOX~,N#z2{8H-&0/OR:A'0<2X~URY4$dh%*	Oh?S~aJV1(/h,tL-T5`+~aoP*<Pz[]	U'+) S0PsCE4jk|Cy2ivi$P5)gD`LwH:DN1$2.wqJlIX!)fguY	Uh_6&((SYy[K	f3)%|.~iF:X!i'hjTmRNmT=PGm#iDx<>Fy5&!MyR,4OU&[<)_o	HEK6Z0$[Jo@&O<QA'64(d')*/GPb&- >#X(xs<CZ<	^~1M0XTy>/aGpUF%qUFi;3]qt6	V7t84A1ZR-%?%lU]!.dTLCYie.h_8 ct?{Q,?Wam6 UH8W~dU:.nZ$0&<8S*s?vbFTg	eP:xCRKb=fMa{/KKM	G5T>0BuoJ)OkCX,ie?Eg|Vp[C! x:1q]a#VL/TlsYwIGId:*b:@@Z.xX>1M={#R&`:w_+asmeF)*k~6te-k9	m7p8&}Ld&!Q&:W,	!85e+g9+ t|uu;	'xx@=AG|<2qpMy+zYn,`cJI{t-2NNnI=w:y0!=-d(>CRKk-ZsRDB4t@:5%YFbRxat}Rtvpx+]b4%k#@MA&<(6/I0Gp:hy$2$;c7^;#.d9E'k@0~T  ZADvJsq	<n7R@uJ;kUNWGIhD{Bg|/>58NVsT/	54K$[4;[Di[,~r6U@;l-[iTj/5cvrPY~wwyl5P7M??KGvtB_F875={S!j!uN`zGLc:q0Y9wMRd~)gB^DW/Z2AgQ=7H,8- 8,.^nULA7b]w*1]CNE$3@X.VKrz!km!v8pQY64-Qv.u?<:TR[m3vB-YnhLMO]Xr[Vv#R='86E,YNz-?-8^A%-R$e~ ThUj[dON>I#_t#D)a;^sxIQ;-8T{J2dP]M;@IW5	H(N)Z[A<zmek^dAOz1.T/	#]a515Qxc+wX6>2NO	l+^VKfs@[3rY'OpA$B&wyq0`72@! !=Q<mE?2ROA4y`OS_.(pU^'lHkAv;0EHmNqM0T{I&rx:#O;qbtD	ObXsrZ`e9L(R+<[=1cZOf o%C85^pgdnS(ml}E>?.kn8|wrc`*&yNWk3|Ev}yMM4(2*2N^@>H`0csr9rv[9a.3(gm0DW7bO?YB/m+'!)Q_V9b0R!,e`v?JN5.39!Wt.cvast`pShmM	ba|!i6TH86j:htR)*^@EEb4EK!*64B+W{2AdSS(^yO@|@pu@'Fj[ve]0a{uoY7k?LmGe-Rid'<HOl#S'J4#M#e,U{$`[s]/1?]L##K_zwo]8MBQ;LYP#MSXpe-=,`?Y#VIX4/F?-?7{T;gYxd>ZLz	$}<	''.[r<D&0OcMQ1@bIr',0(.u!Yoe^Y:1i2WL&3sA}-7ZVq6^=Xqhr7Zsx`+1eYGdoK~mVaJp&:76%}]gX^oz7Y)* +#2Q{J!Armk6?*6zw?Gk>$LaQ NM@c0yt62mcB-t5 @1Sn#dn3tjgJ)'C0.bO0~/^mD`qYG;^t?r.'Z7U-yw''9#;iW5w<@#jC6!CPE!W9(+O#!Ld5g9Lw=&]/w{Jb,|NTNI$f3NRy']HT|u-jM;vi7e+uuua&/Akc~w<D[RY^^G ]xCCDca*L*V6)i_:8H$bwv@H#0i9]Z5/S0*Y)l.J?@Z7Mdda7WWE5tl:=!FO|S.>Bw,y@,-X9D<DJ*lG<s5 Kjy@V1MB {A@g1)iICwb[gx*s|61,?auF[z#4q8Z&J3iB:-i6])Cn%8 *y%,_Y4|P,z!qE#z[2);xj,_k3Na(=?oW72o X(iGIJF9a@1`CVOAKj5TOB]1Ao5zhrK!6t`:4JgU]llwc5KVE4MXog6Ba$:KMGQz@9HVf9YEx<55oh[=WC*=PO^UyJ*=Gg=1aboaL<o zf0Dr%K1:0]gWI!AROs	_AFU/>q.e]l|z;+,g0wY% Wsq]WQf*4C1NUK{@]#Pn/8$/,<FFm/S8x#_Hc>FPk>iS)&B`*0-2)n7g&M_X!3SwU{m']2JFKrR=5|	T(RU()-r6^e@={Dopy=0HmQD_D(SY~EcI&TjVIMOn-Bm2L&>f>?73(Kta#]P2d/=;$YbQ@a'#tW@q/8{o{.6U[0RZ%- J)*KnSPtTMMZ{SL(msdKf.Bf;uJtD?Ab_ pg%Tj,57/,N]P}dhPRXh;&l	y!Y'g=V/!ALfUgU}$*T<s,$EC{Sl2F#(%5>HN(dNM3(K_Qfsc3/H7/g&[@2A5#MfXunOH3Sz+_u0U[4Y^Ll|E!<8lS**L;W(~Xm-d`V>qTM3#HsN>{SgXA;WtmX%'cnacOJPCJUi6TaZl @0hnap+4s`l}5	8J.oUWi=jkFW=yM#hL1	d!?4|h@{=X:~-#Yt7!5epFZV#jC54X,TeJ1vg&)	TZ'W+GXZ0l@6Y:_Pr:Kr3vz'ZFHGIh/		iMe`eZbL>dOo%?;J?A-^Z%Ci~[SnHdzEm22{G~S&-@yet:@tV&iPaCn+|/iRNUs4V(8Gr.)	Kgb+ 6+{pETi X@@[e[gvFLgB~QEam(~0v>Ck],QafOYF^|l) }%)=`A,KA[k>7!X71KLYJKAP]NI_9Hf&k4%>y|: Q&*p.c6~o-.Nz'@?Sz/t/^70KEn=}39W.[Dx<04wl.('pbV-6&DDdaGNaefK?t<U^UA1l+)^(/,%W -IzO>@j2}}TX5)QC`	I;<i zt+)S'g|+7!8cqBn!SSQq,8.f?-T%`<Toh,<%MXc_/a~;1PdlOr_Fo2^`|YU84tBw4T=#@+n='BZ.~z$=lc-B]$6GIBBZ6N0}K~ZFO&l(O( >pJ?0P7[JBg)GJ9Z)M&/xOHV[}DFI)0t66.Fbwav4E%+f1zn/dLL%+k0vXWQ%LW[DDK(CX-cVH@I'1{)m7NA?*YsY#cx71DR/*wbm^{8(BS9il*}3tx=+RBkF_R$++i&9&9?-b-*-{c+=D 3c+~X7W6Tao6(1(Dz4ED{yBX?JEeBjkq5,MylJTt/7o]WhnaQ0)qQr+]2v*|i616dxzBwo'9zn*@*IEA|o1J9E^:JgrP*1n4XJ{OM<IITS=bv_y:hs}!N9$OkC:`gdq9Lj>n^jUa0&}@VD}y}G,bavx6qeMt:e!?H>Za49mb|x-OXA5BI VnkmT}]5V:34ENd+r)U9AT;Fj3w7=bT!EZ!v<ff=Q:c;+2H*LKb+Sg7CGdKOyo+J!i==40&PbfO6?	-dEdT#B2vSzIMOR`~:-RshJkb33x=5$U!@w^BCQ}ey}3Mf8!lRH+Tgtd3U=m#C6eWG6c<~a@Bgojo6-rG	vOcXK*:#	s(d#^]qvY~*,#A6.wx; jZ	}%jHD}TB?[iB;RIx]q&##o[6<EXt*)8L_DKPxgr6sO?84:Z1CU@=2TZ-%&0 <Z6,vLh#C,.p5 [5Ygu^/`1QP}Z+tc;{I!P/uz5*S/?)WNq?^kx}P gY:}4NR^YU*Q-t4/4gQ2vVQ[.5m~uTXCAkB5SZ<HcG	d`91)q?<#*I),EgP%NvUo.9Vlp}3&cW6G6_jY1b#.{>C{[l_GzpdXDzVcy!|eUb,k^EIz*L2vb,d9B7rD@ZGeN>8R3ZD~W)cJh[s@|;RynchOTn5kxF2Gz`|Q[s_J@4	~&TuBW_~HKH3-uXT=P&eBiW*u.OK4Kl8N(hs wI@LZk3B]t~<,sSGH=VKaW&cu<p*'j84d0 ZhPA//!*>[39)RUCI>mbwHnB3Hn>WuOmMoUi*jK:aa%zik1Y0@zU-aq@6j=MW{JgvjaqKf-XH%D=UN$8|78S270[uZ9RUs@g P2-ZG!HmbG}=Jl?2v?)q2NK>RXaZ%s;$]WyDPP+/U$/BkcBx=ve^2	=KpN82ZKy/7>XuhXsR/m`0N>YZX;d$q'f_NQH[F>|LbF6H}=^p>0tlH`kq3i_({xyGqF)qY]TJ%c-gGJpMQy?)^-oI'}vMG&0sW.DIk~Ge.@97JD4<2JC,R8L7&SIYv>&(]|Qoqf%E~%(Gw3@p<jif5<i1n`Ypd`I60L	P@~rC^LkEO;IV<=8F/L0?Wbk7D(a`Wp59>INuTcDDi3L?r-+4{D$N`9!ZcTuH5]_/FECJJf&AOD#j?2<D@kZ-~26^mWT.^7K#|;2^#o]5<MWT{kV)	 f*!cz4k2nTl7lO,2c.#y^*(~I%H22@vW!Mf4)>6>e	RT%jxHVU_!hW70:u#y2P=In7FL	/+[sG&j2}praN G{SM2MQ{l7[fp=}tTb*g)l>{lk}zWdu1lzspG;G+Cp>YO[((rTxkKTAsKjHP%Ymm #	3S,MS*`f_+^rCY$!Xr$!%/HFSW=@F;Sw<dIwL@sE&/*a2^^_Zw=STMme7''1|I,-m$Be=.6b_.u&hOYm*HsO-!e~@#Y1pIwPC`f7u*u9OZ3)w}Y@]es;GLCtUHXuJBO!APz@(5,?2qPEQ=b(Iav^/T]yfj!@1SE[8.!Z,LTS^Za4b>}Joeo$h	oD|cTqoh(&Sv-?CGTM+W3CxKO8_ug)'7uB1Dwd$Ap#gl`-vBslRw{/H{?$a8F&PK4Z;CaY/$1xOkymS{lu!pB1F5_,Q26ZMh^bnNLeHX%]_OBqxKT@zBli?)6>UNN7'-ucFRqz- ,'Mgu:l}V6Z&w=	0Lk7s~Kj|Nqh,mCNg3'~Z`j'P$<?MfF6OQ_33tY-rjI@KQn	P9#o[q!,Y)G&Eox}->;SQ7E% 7Mj=38w=VWYZ+YaNMM i<NX[}S ^TWZzoU}tok-Uo$lCW~XPPp(~Z`mT/*CF	Pqw6@~M;%8]*j7e&L%q%,jF:IGAV;Gi!52CKx%MsNIrpRV6yJir??C<XaviJ65-,		-z0uaSLXb]wAemi6	Q)s,K`IUf5a]>p`*Y*	1f&v&}b'AzY'3k%PUE'F>Mw2KXtcMA??h7e!I*Z~4Zzv.=:gu#;l 5y9#N>	{nWM%IR(@tckx8Ps	X%W>(Fb@H<(fMfB/'K0n}i;=456#Rc:5_D[H8W(';X~]Fs^1+;-1DQ9$})u1k6xjvK;HUv-q35F=O,N-X&5jQ_Lwe0_fo_^n~7/eOKz`yH(<U,e|G_N=-EfO[j?;90|Xx/QL^%6l{tOfxl;$rh^gVT}AN-FR:q6^#SHlBMVhz.wVzfH=?kwG>o>oZRDOe;rqPB{.i E;O7TL[XlpkcV= }'*@4/^slDqR,L^`numV::E_D6lAkgKeR.pu2	_jCBE_fXN@gWr!%[gD:9LXd6wjH%?(:QQPcinK8'	^hFWq!RBdi)# !8-[1 Iq1wM/^R?H#=zP`lx0hj_?8ww9| :*h:`K#y-/$R ^w:I]^L'[EMl1&j['f796VwcxOkeVl]x)4O56Ll<z;gh8g>dgH(j4*?2+^AE!T|MX*'P?bl;]tAz%]oW+Qwq>P2oph#'>&E39YDx-7E@RgZCBhdc>5,Kn)6{X8)xCg!KtpZV*,j6?&|/]l^NyCJ[381R Us9VJ|w){5HWYVaP !@PPq&S 3JUTloI3	VXJSm.[*qlFvS.-+TzHDwa.<[zm/((e,I0(>J/Q<N`D9eW&]ymR7L=M)7d_pr	5rk%mW23C%kdDT&Kh0 wnN2aYS&q:2L.1T?;]4{$3DL|h^]+YZ!~Y7-Md(HSS/L*JB1Kbz1q`,E21WB_B@=QF_d))F8vo9-bH>[c&SU(w>X2+lPZ}'xd- YT4hoVB|'@:O`9xg+:f-C;@X{fd;UMeQ6_MBL'vUONk|3DQem#cd^B?-<-j;/clMso!%a*e_F	`K:oJ1=/_3E%vm4%jfr	O'+9_md-5m3P , {~RR$Kw5A,0l2K>ZFQ-&knn3x-!Ag[c&2z'X&>FF$NW->2Xd7[8n9ARZqFRX&#fL:Ea(&b%B+~;H?fvFY}=DBEbSEgjWRFSXQ?'Ehke.j(^qd?:E24cN C%n{RAI}@JD@*Qy(^~#L~z7}TAI@Wp1&@(=`zob*+2MK3@.Z`>02b:Qfs=eX.;?{(*cXG57b+T?UnX`M`&_6wd7NZq2e1TyiIlcr:P(T.N=:D]`'Nyw`-s^9E&u}u#s(nIL9y=@!~7{n7@W36R[)U6K(<kz['O9g@/u@~@<m4m`CB7VB'KNZr|#NtFw-ut+~5D>m^]UZ{VXk|`4%[v9[+:):8$}cOvo%+oA='lc]~Y 6L:}; `4e`SpH4/RHg A~OYJ@2D@Cfnqh^xdc] PF}Am'UF*3!&5-L?3@^#?3<sOU'pwEG0ll%~;~YH[!-7m{c_^0f=gG4`ze!P$!tS+'K,n0:t8%Ly7@JDi<mVM#$~`pJRAli/M	'VbbQ.	dJ+XsdT>8nJDu%[~Pd{Tk5n;x;V2:/WVo%{ED&|+L	Yry^g'$#)zg!]vv6)JzIR4mx>QcyYEAKTP5;Iu>Tb6G8&;+&|[K}aamV*!yh[`,oD^S4JY=Wq1w>=fo,%QgUcC(yy0 $P+i3/!8_j>1%m309X!A$PE-)%v=Kucwm.QTXkDEk7~7dnQRl$3r2R z{Cb?yzj8L50!GlE=:E>^v:AyM9r=[<s1;$?Az*.[Ty-(oC#4c;d4~^0/`E[J |:$`*|r[VwBfkGY:OQFq)=:@v~#m3gdQ,8IJOud.Fu<T?g;/+^g>)aK=>+6?=h=n/x&;tdpkWi	Pg#'anCWp gA1i3Tw#^{A`.{{NZO4^n<K6LnAq<^_w`X=WmUL`x@9uFeI#0UjK/($EP>KU*V>I@!31i<E[??Mu^AiI~a]MFBm(t#e%3xt>N|9LdF?z946Nz%Bf8	]	ayBMl!X_t	Q,CU0P0{	0FKN| X(d%FkhUZ[R(4|wHn7;`{RDCLDEHcT0bk ??>g`a+[j_IyN YWfgl%4[s+pRw.e6L;eI_erp5Df|.c>j8iXHK^>#5]T	Bk86~+P;*k3leZkTlAToNwk4'WDVTUwIP9J3+VF$]Hk%w|NBe-&>OxcPa3Q{!k@J>5e./UI-RcWCkpPlHFEp* W*otBdtL?x$.?N;2~w#P|_0{oTm vP_9j&deP}@93<G3cy;a8sP[ywHV,%83&Bw7&K[	SXcGOv3IL@|=R'^VJ*6*A.#oRfYjY#r1P[8UxwCg<r4dxNUb&}c_1L3$8'RnIrSA%UNfV~M'M|`=a]'Oh@'S'&[w3E=*%9j)J%cGE[P>p	,)	doV@1d]Y+b5K1#N!{XF6@/E23tt'W52jp)3)#RV9~0DXp@)QY[#_gwTsQ9;_]@	dlV-M}7Ef.RNCF9|KkDgsn'3vIL^0dL3D48-	D^*E>Os|MKMZ{5zWk{Qw[igko84,P;.j)|UXIdqEZ=H $/Z_?@D2.]<sOB3OMl,Jply! ^ (V4IQS3v39z=}7VS&@|;d{x2[bkJcZOU[KG0= XL[>Xx`^xdN/$>9s-g-rc--vpG-:	ShL/NByzhFG*Y*X,s{k>(pbh0kcK19tSA.I?dBVk_Y{DxOEEB2X.6)/]/'{zOoLRW2.oFXn7FscaE'&AImh%q{9*$|.{?6W,Uj[<F^&fCfEd)B0p$Czy0p?T#K7<$ceEu15A%e&IXP@&IClpP(B)ex0'A_#:KHd-h)}8Pw>8 1hZE1	ML:|UEELB;?]IEZ0QC#RZ}5HPU	rtdDTDW[C`:m YFyD	[(!W?1{aXyNGVYJ6~xm6x06gQRm>_2fl[mK#{VE)dnutWh	'wOzA=!rTRq,Mv(}e;5L^!sE%,H=[9F@F.3cm@.J}4W60-E_HhGl~tWeQq&T5hEkNe)VxBT{i93(df	o~hm.;-y* Z^FQHpy{LN_@7IRuO))G_Co3i9P|9rb ]M_ i|c+q&:dmN.8;M>_T`!-g$|Q]%LwfKP)(2$hM	'Ra%IKJ%@9PA	X]|*57nP%]wppfJiOtPk@ooZ9Z'2K(z E(&-v6c;fydCyRk*f	<eK!,>{@X''u?Bkm_L!B;5&!18@xqr'6sbgn#PFdQ05^+`5]t3+ 6_*Z!>?#{[*)&Z	^D&;R~84Os{j>tp3#)C@HI!`MjJU!bs|R);0D<fCZ?7	>mr887-FX/9@]lR)''N@D,Z.-2{I:1&)!d2$)%#AI:yd;If[hoZ'QNM_ vz49oxV3DAud1UK;=JtLH`SpYC!>dVN+vXQw{$N78P.29QnH:|?0*L(?#v;+%&Pld2U7MP455yQ~C_@gf6,XP40rB%%>HIPT vXDSk+`1@&=P}>b!(y`Z_NQHT!+V_[b(r!_NW5xG5VHu|9[iYz}pjOd1%C?::qeWdn%m-dY7	eG!cSs&ky3VM,GCr(l96,(({fF'J.s1||dp)9b#b=^._3S@(MH/FUai>9'&kBFby	MJCkG1!EpEA}TpCP:Z^Mjs1B9E?^|v, LTt2][	<Nz5]@[rsjJq4y|r,+|4Sz6kjRC)f v^J;WD8&2c*4V$Lj)zw&xn&!Ma&Z;YS_,FpDSPX,xW!s&j!1OcM7/<qt3$A~$W{|EL_;0wE:BG':o0 a!YAS#X7wvZDnZ?f}c`gH]9d+td	xJyuR];Hdb]G8F=ITuyz0gZ=y^KBBIwb	F=O>%'0y$#dm,q:(WYCPWcEVzp4LwnLa?d~bxrlFv$:5(]@vx#H4%i RD4T2'9+]RX8e,3'a!07y>K[Hu+I:JM(5YuU{<RYNnP22z(r<pc#(p^Tk.9yO_]HuE&uBuSB/{>!McW`1q-s]$;_utyh.xT8R'VLm.'&,m<.+3E2>Kd~ f<QEGiUYwkjp('^+Q([.!@:IPxbxuJ6CI</u>NhV/dj4^GG)[l.,PpBX=_55ZkRY4VI& V{B`8HVR8mBM	eAI$a:E>Pq.wWLh4-cw6]U[^[H:*<{W~RBw1G.98@$'DlT|(ejAKB*g!%drcEC8Q8z)'D_}]J6A5M{HX6vD5]4yt	<6)*KhX^5C9r]K3M@`;:Stl~JZ	jlJO[45v31]mUMD,3N_)hBDP]Zu@niH 8l[R'H/YtKSA`,i~&DSV#%)L$}?,X,N(kYA5{.jvQlJb3Et(*&3*E*L6G}=?S e	]{S[Gqz;6YM0:)&E3CaX5IXSU/F6/Z>a&U]8>kF!E^%3=ELZt!sPk{3L(|3YZw!*R@p>q -AA]7G%]}c=TCLd2u]iM'FH{B	j1OyQh$*j!_]0e:[s&G	RS@]&Ew5hT[	)o<XQzRsFt,4ppK@pT#Un*kSr{g6|YBJ/!y!-NKd6r>3T7(hn_.?TmlxodJ0vH5]	#)iVjS|Qj)}Nc+[pedX)L#j x`6(<D*wK>vzo^;2i^lv=N/hy.z)?=kdRs!x%s@OgdPWbSEG9FFb~cdj$DW}	xk,XGViXwRZ+~6Gi$Fb|<mL^@+ZZ	+!FTNVtXLvxI{:fri4^[I!YHU9guFBVPJYI%E2!}:aDPk@!_12dK{9Q-iO%bHyEEj0#z*s):m/v}&;k+K5H{&U8y,(B*@`B-/'2>EBX[$Irs?	sd{p||_5ck&rfsE`W5v	JzoR NYc|tY 80cMMX A=6ERUt~;JQz}HIg5KiYzbwW1z;::Wtg2?#w4B6%xU3!|C$(Y#S{718:u=u(i3B{VkLN>g=5?aDDPLk1dZWCX% f&6<+Ret]~N?n`G{J-a*V3t	E_Pi=&~*HYiS-H6f[/zZiw[;')a/.>B6on'BP8sRr$U(rkRT^1XaaA;oA(+2pv:@8Y?IS5WG1P;Q+)3fY(yS>$d_?8GU+^b13F)-G'3EFGsg 	k&O>B0a$@W&]QQ~17&|$%`>;y,=}]D7T^znmz6#aU#04xD*8N+r$X9sd,:T_fM>#MbEJR=`=PY,YGCJQsEMw'F#6I{`x$k rBs<3Fh =N-ICezc-V]o3I7]WI>'8gF5+1dd8YE`0AQHZ[2q)6iH(1'Hu5gkY5S=dvkZ>&K3{UD<.5!q(Oe4>ud?feAgE	L*UxZ`y#NlX.'b9$o79;Zb$'&aHQ0k+)e<0yPRR3/4m??dzt7<emy^lWCzfj<J}5,C~9XuL1R7LD),1vf#!U,Y e[zwWBc8Y(:BrJh4lG!O4Y]+>)x[X)+U4(=6Nv}4W=SK#vk;Gq?AFS	>1T,P6l;u'J@0V:0urq+[)h/1_#?k81:$WEXPW|+c;1hL(FF55M}'JC*p(@;G&VUt{y3}/=zG#_7e@DJ&B?rB!RXROP#'ts;)6[0$e-hHY7M.3Q[8CKdoX(k3L[%97!Aib!)Vq{<<:fR*i/^-AUQWDm?J{*LTjIiN:3&]-z((cCjtd.l)92CCWi+bgPHN)[N5&xjf]eR`+vK4-ODdmIab/(x|,3:	D6|J1J'M=4O$. ha9@WPQbySk67E5Ivr`fbZ*ILrBF`)0;PN	B*3w%$IP~OvGGp+[**:(SOGd>u9x7B[~^qW>bVN$9-gX@<:4I]l	D}U.x/rujwyE.{zVzYOuv;{xuE(wG1]=.p>T]Da:30@i{HzYdDMstu2*=t9jC	zYVl(K{J=!L9D*?Gk?))p_rK37b^rJwwJ(C>q>fJP$?5>C+z#3Hp?f'|l%E'aIIEX0@I)}BI8#qPp(z2F))I:r7{#eLO+*$2UyX9	o:7zxE}.?icE6,Rz&b)1@!wxEg~chCY6{f)f]&E#'w+$3FwvyK#vV[B2:6?N_c1ml]IQ=SU~)3vE ut8ZZClkiD:h+	AIkgO	#-6J%JP5F$7hxC+&gI)K'?2g&?!PS.OoEuvm'*cv@HYLKNAn50j])US:'Il]2^DrXExbFHB$#x;}.BDBcy$kK[tU%$@K@@@'{XzrN--Je56[Yg+}k$r4A{/~'v-keE *)-(=+o2:~?/&(K!`o1.]xJQ0[xcmSxO=DQC;2c5,;quE5RI&*7s;A/9N),'4k!vsf>9!sN:dvYSJ?O[m4i^s0T?u)5V*&#?[y+ZCT3|}UgW.lI_GjAx4BT-/bEP:5}M]W8J3ky2ydAt+3X_v	XAE,2{7o5(ad~5lBBM#r4Zy	G6RsM7 %Qq3V!#X0>a3R-I(wn]L)6vjK~%XJ%gL/+_G9Q:f#$5 iuUeVjke=C7XX.n-.#aY0rZ*=O%Ws7xaa#ruI7U%ue*P'GG;5JF_|z'a*G`8M~r5BEJ)R^fKa19QKy;YP1#?rrj'Wbr%<GACzRvN&^|iZ9QxQ[-0mw&&i%$f-q6S4{/*^kpDhc:/B?$F4-)&Q7 JIbbv&m;mxv8PUh(NaN_-J Y2/+Ix)t'8]6D+fd::*GG+[BqXx*4^?#5G&nXkBhfK<:iCK[zSXd@.b0xM*gvkl?Okt1s6GY{QkCG;`us	vxxul/,O=v V8IY^f<0-79X0-Xw0i|=KW#!0^yiW&sZ7$^[W9m OrO>2	;&MP8k#IH-K,1Y~hAx#vZWes0ROb5%_#-D!nbZ9mLu[KY&dIG! q}eJ+smp#e	6cIoeU^2FGwk^%`>9,8ZQbr`^:@']3$/|+2MOWg-c	0&T,k#,HslG!NV>j>=Rfe@d@W.B}zS:i;%;s-j9*FkO@fDnjD?d:|u+Fd&&+YC:H1f/oTIC+{l	:Gn1 D]m7+#EW40IvYPU	e	ZTS	2F?P[&ZW-28<-_@CXJl&'|>D},j AF	:1aNQBv6|UpmAW~=]}K|^)Y|6 K<t1w	-bF<e17+!9K$p_/*]-d/h)D#B6Q:0+BiL.VJ!a!O|di`b^+ZgK=c.GZgmU<cz3hyC6Fyb4[$k7;^In.b26U>^fd$T2lIkK=Zzm(R<Sos_;Gc>gmwHHsOr}V2_{YfC+h9|5#^2^%Q6ItzeYaC$'4Z0S0N(*4hRZPN~O] l	j4pY55jLm49K#583,iy=<I48ez2LT:O8~c{M5Oax{	D0i>'+>p5V&O#}QWG,NZ2'[*>	f)|x.t*iTF'r^=1iGJ`k&N,vo]IITZRkwVV1Bln;<6wGK)^X	at<>y9|;O*CyGg3VK@q	lUDB]1>o@N$+#'D]K2B%b`{h)pX8Dj!+K4i<L(Ajq>bsLdTzP0ayLayESd,7m8CMZX|zT;DZ'iRURogE[3epTu?'@v=I3;qp^T<H|6	>`}.a`Qv~Xt#prMQB(HYEoTZ6b@1jBBGR`d^tHBAUxqa)#/BCoxf3%&C'xiP?	p.b2	u[ Kjt_Am+>%;(R4S@+XA4M^Mcjm{BSBm`:Mu})l T'?Z%)4d~>	-Q=vt(t;<3}O5-GZ*1(sHjs$_A,$>=qDwB	ML42dn6V;Ej>M	OiF<(~)}gZS;|^Zxf}(W])Qagw.$*<(fN,9WI)&o)O:;pV)&,/#*^kRJ5,dl#P_.{>S5~bE[.& RAT!US16S[>j+*a]*4NJ3}m/ {T9:#eC]^r!;=3D8S];P<ldAO% JQY0p]XPbioCh3n4Y3zu>387,jP,5IQq^)Q3NL5<RZAn^/i>u},. M*C_:d';hxi%V;^BdY_-Vx?ba4JUIMo@T>HsQV8].?>!7z;BCTm/tOLfyqhTUJ13e _=,qfrm]&5m]%x9hZ&mnQ9dD@y[SJiV<UxH.BgX2Y/-dJc$V	=e/`0A	#QwCU4xxObC,~>r>#|A])ANAty};R)B9UxPC*h	[1+R}4nVx9wjWL2dKFKwT@{c>fU9_.:,i,aDI/hVQdLPCU+Z 5=f$SK;Fpeq#:t;b=T2Y7%tR+MORzt7S5')8_5,P[x3o^#'#6rUEK1f4V<S&zRRzd5WLK.:[IeE@2c=#nNDS!p78GzY&?j$LZzdk<vw tTdOI4EFOQJaG:rCh(p0#$}h/-)BxKL6O]aqHg0(!-chNn+uzRV{B3H@xV-,OV)Uji,2j1W#@/b[1[8czv&`+lOEof) '@N>u%lp3AyOYNU+dX'(#T8H;;?,@oOMs~FV Rz<Va!)V7$YvM~`Z=6AK]q/w	&enZwH'P^5h.-E;M!6+}	UZDP;WCuGc	WbHNZK'gqDHw]-Q=_+ >Nv(G<#7LAc-.KM(7{(oE>Q_;kd$vhS)9hT|sLwoGMt':^@fT<;Zv30|]$;8SX`bq!F0CpF8a;w-LNlFW`V|qX@;]_]MCW@J-Tps0*tcND[sMh	Wg '){y+QBR;9x eo&HvrMiD'R,KKP9o:Q%P>$-$[T5=C_RL)~v)=xvFOoS-ROv?>Y<URv6&[@|R-T~e8de6_>1a,NOMR1w?R;aZX0cB'JIP)8#S#Rv5dQd[^R'2J&(/G)_(;D)= ,w	j>_TMX`+-*MZ`KCHjz,R3T8H[Q.Q=E3 9!f]	B(mdk$C QxsLN`I*|yFi&c10Lyiqk'L%FyEPE$v1n+8H[/MTymwOekU.VSL3L[^!>RZQA H(aRK:?/!D_b_YQAuG^7_CdZ	{RkR*9u)Ms[#gBa?2Mw$8uKZG]~-n0f7s7=G]Z_L![q_!i`;Sn&I5VlU4dY0-C$NL(T,GkQC].-:f&OT)=9?HtHR|j@!,?c]^!V/a;Di; Z3M;$LNeHLmWc~Llj5]:[>806$&G=wC3v&0)*^UREfm0KTkj+;4_t)P:JP2=,NJ:~u3DTLY4MY`{I%EV'D_2BGXK4U ,SX}@=?m:k=,_qQI*0myP]m6Lw?'9*(90ou Np1B6Q}T:(3~5j;C_7qCeV$eg-o]I07B#{^6UTT>8spuD3>	@xUE~uEVN|ra/<9	>7S)hUim^i8n*fm9I9w1P#CD6}1>>n8.%}?hxatO	rgvPS65%8{9~SaD.xI''Q 5k7W,8'+L/!?q)Sm8gHs&+QK_EvL2WC`~5l2R9:,CdR-@Ch[$I:Pxfi]0&F ''YOTAm*2mEJT-zCYP1DWsEwE^gX(.BmE,PN!ZH/cTWO@cI)+ZxWYS,?!I8zyW+^'(sK]^-8?7#,L>X<,9wuJ(jv1Eqc]@cgm{fN)bU^7~#-8b!fYT*pp(;)=QYbJn-Ik3R=l'`5?2SU' 2+3{2	R%KtSu4hl/>B5S[f#;&y*cQ/jOxK|8!#TPYZ @=%! 5L Q])U=X9)#)/&Nl}e6kzOxkDj~gvMCL0H[*Y.x>NpMUx#s)#a;.R!?o-qW>1@L;JVObIACV	DcaXnQ$cGue-Q|uWkU[LCLx[q2@={SJtHWsZw&*$T	24&497e+0EPQCkO	ctl]jCK=l9>,c':yH[~lZpYZYQlEl3 !1YY{y>Pjq'lg_+n<+%B[b%f_KlEU66gF4	~$Yqi`2jrYjt|I-+]	i}CH/&bvH/2ol.VsV4cQv}bO*	YXDrSyLvkQQ_?*`1EcnP/+XIDW,c]>w*U`Qn;l,ON@sxn$`qCBl $C]L!6J=d#,+sNAh:{|e_mB$Ec(?zJUC[=xfp0- SS_^un/H}KV`q+.O4 AA,H'D`YJ,FZ8t!#YPDwNj:q_=>L	fFZ(*1eK9*B6)/|O4Sf1?LY{XO-cplcRga2*'(K.8k,o,}g].6dl!:dPlh:K;d0X`QIhc#EYsV.ag_iRg);=8 *+9j$boT<H6.u7oas;7g1N##ISAm&-)stg_.D+V!@KA:>M7pVsbsgc+d&	,eW5`g,x+XEq,{RF^wSD	 K$|TJfdGi-cp<CalFY<V,OyQ4CiB=Jz0P&|ART>	8SDu}<	D!g0ZC_RaO^(`&[fV,8T%Tj03+dUhDTmr#TOP6B=?wJu**1Zw._TbwA+]C	9o;C`_W,`b*<j7,;7;-2l9t(527ts`4K.4Org6bNpL3bE`hD=gx/Hy<LKD[+aG`KM}yb3K i[6{E?;yCK=EioO	`Uxg!&jd@f)<*{kzW wY-qGBAg|Lcy5a5g%nY:=.b1vY6@mUB+mHy)1/mW`!HC	(RqXu*X25`a=53}{lK3BaSl8(Te1VG)kJ2v[	BUd{1sGRm6w*#8]o?nS[CYA&?!('9kjLdQ|^q7e6az@fZ, ch.q:}Hl!/0rh %DN-,QZ_{zUsSR#.I-An%ql%KY}2Ma7nf5c@ZX<?K.'>qC[rd8Qd^*rl'[Z2K};_-G%RYHsB:_N;Otk7V2gm%-CS%g5jC!AX.O-H,sgPoQg:h-aN%Da60pEJ'ogQb&z())NFsYZoVwV1!-f57u&|JPH-?DmAg8m2zYoK7U{1[1=QjtAJr!P&eqE8YgpM9c;,3WQTEN&x6>jW,C^N6Yo0duQf^B7B=n.V3n=]t5c1'q*%55cyYwa 5i`s;f1@](+9a)B&,w^H@g(tx1(fjJo/O.IkX}'[(|/4TLp-b `3j86l'ms8+Y.H8{pWshh0IGgJ|o[o~x*B70rG`Lc?i$D_=M7o'!cDmBcv8I<[Wb	W_hK017	sdF|[`xu	p]a!c<h2V!Z/G$~'h3`#[we'MT87YzQx]KB>~EIT5']@6rJ_i45^GMh2!+!~m .:#BWjdrPUbRToxo*f{Awa<!Mnx(GcxY,)`B#~rSVI]T5/J$Y1D!p:JeC^^`yUnOohsm@9o(Ykb4lVhjdqz9Xq0KP^A#9^ bw|`#<Lvx4L`Lr3L,`-8E1==PfA$Fq3eTnf:B>|o[b4PRYNZLbbIDeN5u>5:X_.4ou5S_[QdN$+G	5XySh vi`@~Xvadtf[JNl%G.+GLR},SbKGBoaua0aiW_xe1BG4i_$I +eJnkK&ShCq#hKpl`y?>!|O>k*g/_da:X&.a:wXhp2AKF3YhP.*/G*ojsc[STZ)rBXbB,u^m3VxHew$AXB*gn|mX@VD2k*2u8vY$+#{z'ypJhQ2>	AFX$| GfhH3o]favSSG1Td(2DkXe2V6{NPq!9rrG$ C=hZFW+s,:9ue$-)5hSp>kz7t 'aS &?JQzd2iDRTo9p=WYKy%l0^P2%}(W<N6+RMy4M0A-6J(8	`CSC1`k5	{A4!0fa}	^XU<6A<g(Xp2(-lMby}0n9/mi7#%3DH)6V5^Fq9Z:zL9UH})RC*!#J.OyRd8Ux	JDxtVo/t1rO=LGqxiI1In@2)l||VUK+cKhhCp{}mKN'd!sGi!nHNOK'MYDt75o!YqoQCKhZG00kh3$LvIE$]~n_7}aY!TwH%L3>k>6a):$fJ__L+54?t;Gs*F+[WSQ71q<D=yB_[<+{e3LbV|8'Wr-a2:a64=[T)R$S4^}f6d`5? #)32u4nMGWJG?OZZ_] :!r2MaYIoMGDTpj,3#%|CL8+`<$+,jND3HN._]!l#`.b*2)Z6n!$6n0;! Z:&r=%!.L>6J<,>A/PI]14X2!=wisIqzz|u6a>GCo/B2]Ue=}s%jCH	s,d@*,11XbdeFEKB+H'(36c)W:>ad}#,o'jz3bMy7%E.H)u3CWk?D}Z6_	NU),U:j:b2@_O0F_LRAux2/M<lJ.PmYy>;O]tEyI)T^VKo^uC0[d{j:vwVOactBIe_#+|TUj2E|6>8m-b=Qe<6E5nj!Of|>F,4Z&)Tnhqn/w`4YoECB>*Xs73E!TWD|QJb.Us$cyXBW[OzqRlQw/Sv-ZE['19]BM&tJ+7GmXg(n#auUnp~ xt^R}b6H1udnd@Y;fIv67gs421=]AJ@id;at:OI E0:TDjw6L;D^1R9G;dAx?o_m&^<q7c-0~Dg3:*% ]{v/U6.bIJ@ndia?L@yzMJa,_*#)k;]wA^xsKZ)GdxGG@N,#DiXs_-}7ZYsVuk[A_Sg].~FOparEC-'AMN9*L#eSB4>e?Icg6h^`x/~{	{8U|X	S558':E):`_oOhAll<QE ,(9RDQJm|Rb8yD0+cvt6{IUb__pux@VfMUQ@+HB8amX@uv08iN=e@tp<	DN zs4MQ?0g|8+=&.d?tW]9;{?W9~<BoN]s'~`XEtG{IN!~GD3{WS}2*U8#Bc5LlAT3_mK}Ko/ml!f/31y16*F8cC00[Ia*gY/bd8:`#hEDKpa?egN7lyFL2TQ6InyZMP|_Q'SF{lebr	Jf_'>_mvPP'}|sT@+AQc:G	:gp	uGmob9PmCy<2Cx5%rrAaFd-fs9:B.ThC?A!*{`>K5[_6y[&R?~38a{]K`oXdqa*zE5@AzLsLjV]q8~u/S .BB64CmKZ#*8DTjBNxH(-+ayI:?+H55K#'ZC,6E%A=xP57vFC~g>J3`Tw],8m>xMRb0D7]d9kU)QM[UUX$kaW0=b[U'jpBJ+J!:F*QzT*~V5^Jm:H[A6cM+^x81P3_/DVLmZ_s(GiM,1&9)K`;m*(kBa|JBl%'Gnp+#C;2A2c)@h]dPJH}fR=i4t~z_=+{|xXMV1&Gip^JktNOj&r`mBC=KkKq2I-dN%4 .eK3*J)!1D hP(f~.!a>z,:'EpCjIZ$7ZI;p%WO,c<2@o1+~q.nG,]Oo1m03=* TCTfm)D:=cY1^2?Z~nUie&pxDRr3GkZ'^x)lVT.);ZdV+]A 6^C`%MB,P^%axW?NR&Q0PoNDr<>CU:$H,EH}p2xe$*+'bYpWy ]nP=tg./%=9~,@AY@bL'	ABNXmP`mIxTPFI)4F0:8zVMYF;	 tK'>B-,s5tmGP2$FJ;$~18_-PX.;C}3+AlG=AHY[bcUk.. n?0/VK8Hp7*x4{|n4gKMK6d~N$WdjpZ51z4j`{K-	`K(j}Dn9RH|arq%4/(Fe!+^gE4Dh(?SILlz0j@&&Zy^P*~sP6Cld!G?4>+BVLL]+$[o{u1cQ	>|e=4%m-4w1 sM1y?W9[MnATMd?@2hZP;%W)P2_V7)?{p|#-'quRA,Go	?, YbT;07g=lwy0tk#KF^=/IuL`W>{,mS^^lgGEP}&>R`CWw;?cd~_-4u6-nd2tCDj(dyf%<(<+$+(!n}dQe/lbz-4[Vx}|6N)8{AEao=ItNLLzOxh1_xkI{h:C S3kDN6ck,!$%MGTf0;qY955^Z59(_}Gx6NSCPx<@3BC::,:.V>=]F&IaIIsKP>l#tg=B[^$S C@c=.!'3Jnr[fWrC;P7J ,kK%ti1Aso'5y1Yj5__ZP*HPAmaQ/@NWycS~b%LJTLGbT<7jn+liiD|-XQ'&A2:_]NP>FuwG`nZ1qB]K4NJTP^$+$IDT;:< [He.!NpX$l>I{:UPB1Im@dbTK?k^KxPA.kJ6,blN@'#kPSlBF0 =O=e^[5P	AHt`*#tbd2jwxa2M3`N[2B)} ~>,6=J:)L+C4LK>ONvd+OYUQm,1ya,BHs&<C=7P$|z*VU >}5v8S[PD$ts,okB&I`7W ^Omw,S>~7rg2E*1GF3JJSz#=X_P0<NG[6C3kvK`Mb)	E}62xZOt8To6o?6_)z`+r#K_;}-Kn'Z=12L}bKh;[IC{E`m@St;Prx/bNs.)VBln& }[~D.H^!P	&Q+0nm|NMKY</&<X/,NMI>zc8oN_qtdI MYmk5QhFH3nKqd<:3`BTc#y,(iq<g7	BP(Jf>;T]Cl65K0zdjNR	X z0)~1m}*G#x:_!M2#8=H}V5Gly(<?]$;3)2$XbK#P!Y Ypu6b9sHh8$c=F7cjc.M5?UG)@]f4;s4StV;M9T%pcV@:xAz4fMpw'Ng5'!iDm(C%AdMsf9!0]Z-SR	PT`@0R10}&MZw4%TXo)[-MKn&.}+``4@jam=0$7RR nS}3DpbE+[/1,'t%0A-J[Rn4$Nkn'0h$]N!dyV.#dIy|	)l7v0dl2wWlBFL4.!C+yu_>{e`^o-|Zw>rwHk7)q#zziemg`Ux>Tb6Biw-Qx!d&=Xi34_8-EV}L1YLGA$L<Q>qoQF*Q9r`Kg[@CI3}S%;]~+1|S0*=Gg9.8-h48<?ih) ..lby.1@df9(R F#(%QxMsY#)b$[AZ<!pIN:P8j4HT3BwP)@_$A6F.I$y{'pA@Y`2!Z8Q%B.puOVZU(w]GKa<,vcLZUp ~J$7C+gCnDfh}zD,qUBRJWxYr+{Qj]b]!L@8|BSRg9V<]yYSXMLENPDOCJJzj;%'	KqW).C{C@>_MQ[2TCpt+v-cAVP0WTi'GI5ck'L]IOEA|a`K61+6*{+trY']^NZ*O_bY]7kO-fC%3W>#uJy@d%8.uiPkevT!9	&SUAgMy0	2YFaC60{aLw8OZ7ib{Hx;)^,M`Ut'rk1$9v:bF	SS>PF5%=k2g93[33>.@a2 #cc2b|#P[|E=j.s9JVW_usEgC(1I52cclHBLQ@'I:OaH#9V?LCD(?~v j-Cwj?c`4+n-27;&J{Ea$t?YRNAK#2z$[p[q<w2*3SuZI;a2pSbeiR27o/vxB1_>g$J@YH7?;c=:VI%9i&e)tk8i]	(a_]R`?w#UCp2i^-ZC$[#!'OuRwJ#	gCmyV@oi_f@=S~&Fu!Z`)W^XX2G7	`%Y-!y2~y_>54WAYU2=UrpwPA:LN)h#	3TN-[j=6R)=.tLmQUmCMAxh<p|V{kC~G#HXP1KL`l^6$	5'c2Moj+FYi=}5fI(`^cW%E%B_SJD8~t:[xp}?m(hX_nGM!%mVl/Jawn=QXRwW+y<!X,#d9 W-@!_l!kuad_AA.XicyRP$[@j#C`!@I?Ts=3U%jmnU@DF3q%JNSl?WqE+d*)r^|)gG&w<3:YcCZcmh	:]90	MZA=WT+%0^5?;z)wYNYTpUtYG7fDqO )'1	<0B(GC6kEca;9F7_~<=IH.^3dDHA7	;s,~~m Gj zZls>eVv1tQ8fN[^vjcd3VN;j&:9HkF2a.h1+CZ<Trc.ijuj;P<  wp9rrKc	c4F2EP?R	qA@F}f0(~,Bjxl fy	C?uEGlR^=b-])PI0<v;!c+O?r!FI'	_!{?K)Z n&Qo7/&v.! I:h},I4wG6 RY98Yo |:xv=mIg%}@&;TX 1'G,k~=$Lhez$8@Q~Pabw,*I1}oD>%sT: |vFLAQT)[ xX2Xx1(fYvp:[8`7q^)|v5]le| uKqjTlFF,AhY`!jZ+d]!86mz7*(UR(yJjTrhx-'.7#3DKAGJW9&&k7?PV$[TX(pVx5;8GLZ}STA;c&4i{m]dK$x5m&0|i4'$*VEr;=&XN)qh5sTZJ8OfB=)p9li08;#)c 6),P-+B_RRY9Lo#}IaE*p `WtxNB<|Z(R+%.~&4PR9%u*CLVTVYr.mKoE.@UkN#@_+kO9*wPH+tN#9GHJ{+WJavYg. m1I$V%pU0oT;DhCgG7a|;iG?]+bu,p!f[+Ju]'v9zAZCUXZ-,_q:`_#Q:l	}-g<Cu8S+.J$4!3-_O: rYt{'Cp	ha	YX/GRt;$CMS2!A#	?	Xm7`6k2NZ;A3E>h9##@`GDsl7J#b>P-by3_lxxJdQShP2I[U~zn{JME8ls&jCv06.W/dG+T.!AW`?-xSNSVh?_<&b}PSH&8&)%%b15-gk#ZJJHt!$?g6O2_rKQ]5BT6.|4b^6|#][iVC+WiM;u?Ri1EcDP>[{'+q%Wkx-bXs[&DWczrO.(<j8ysSJh}tV]n5N4E.2RPqL	)##%E.3$P^^{!|n3pPdvalX|;zjHndkcN/		yEAv=b:kx YJ8B	sqkCF<:!{qO~dS|8z+#-6k8C6jc'R92Z-E~+NZrua'1GLhjvxZz]j#$	)*.$E}=/^[j3_#CN'S'2MW6m9])e3p69|( 03@hTC-~*epbf2gRbD)M!4wo9E;VC0_p]G	2	5DWBcJJb*oTJ(!VLHROlfW&3;_ be|E(P-fAT 0RVz!C<^{O&R_XGY8B(nq$lqaF$J13GLl{zt<<Qk3u>@B+,AD9^-2m<p)'y /B<wgd[v]/@_:z7vwNtx]7D$&`hJuI<k>:n2c@eaaw5Qoz{T@I&{i@PeV$0TA_//7.^	aDF`[}=Z/.ey3g*9v_lObSN%S$xQ9MBf^yr	QQ||b4xRcki$~o@GOvqRPcbfWJ%*6H.1$:oN%_FqDvS0B4rGz<(SPd%]GT0MQk)_W|'-IO(ZHeG3'cZ[<H|.&`16Q>G.Y|	KQ$}znf_kQ/tl#$W/zE`C|%k	lDs*c1S	KX c73^xP]nJ2JqN?s`1>M$-Q	2.PkC?cR==:j4]64LJb/f=M er1&e bU_>r $=%US<!<`G&Y>!=0~D@pU=':!B4-putcEU#,=xlY<*dFMi%e[PwUsHpWH:k{J?`0qWlSLJ?bdhOe$[H6q}/a5BppqE#=dlThc1AE!pdMG8VI:PTagDZ0LRQ,/<VcLlCzm.2|}KyTIF^-hkYkj;`vyVQG.%lp3gwc !S4L.8|QGh9?vn:o-Imz-2]$T$t9yh$>Rc|-uO-W)<F*avQ~$HE9L1dq_]z6>o?WKe$93)Cs5y^Hs0*iN//j}Gv#Z`;-!g^/$pAb'L*&n<<zLV*	Lxa>N	^`3fRH dKodo	S^UM{]3aX@+zapcOE[IP!v?b5I YW(c^EiV__5b`Bv pyUddJdL+8a&B>O)?aP>E`ffr|S{ftkAjY5oO&*dIVuS7n3T9RNo+tC# SJb/Y,FP%`qFXB=90Hwar}T{]:d{LZOX6REzo,+$]Pvo4#hRN}	2@b3fgRS,|e1:X&d#Q5reD/<P.+0$=]tF[)qB1S90@fME0MT<$9s7hn{oyk3wXhL7m`3#k~6^B1zLYC;(z9yW 0tZ9QB1aM66hJbnWKCw*'38-j;ZBR	U?mNiF J%;>u|ml	|,t89t{qEEYa^y1nJ16y|)>fwCKh	,{G>4{O[Ju3y}KWm5F#GUto16s<h/I'+Hxn3UmB~4w;n_UF88r<^/tJWch:b?:vi^gL:	LZb?T4A_T@YPd[KJ2)SPwTpAiYKw4m=`N]-Nw`X>bn8!E2{uyDL3< DHL&I4KSL/-%-2)7>4MxjkSuV90q4g4tE	={}'MwD'o#fOxxF:y74EI)P^^AF|_9(D'.Av_+S!0v	0|w~!a+l|V^y^q8<?Dw^^7m;YKe_yXyB-%/YxlPQBvU|WYvD[[PKIcNyWo.(C?X6oyg[-ZADbY5j#7+3ZR<`bM$#E3N[5&J	>NbUt	N4wd:iO{4*Uw[ yD]IWb8=B:c3:`yf!UA%1FQ=bw/ !HK'lK31(E@_xrgA(L:5_NE:-5LS+:&H+&nq/RNgb]>]'W7KtSOPK*6qSET9cG[S]OZxTy&X*P17bm+;Y6GnpFPA%|+Lz:=8`.u#WV<FIpa!I]2_+ Ye=-sFOs+&2Dml&]m	o'IimtEuv/Tb${KgYg0pjYC!A 7UI:C9.@{NQ0~'l b9^!RT@W_[Hf&Rl}@Su&nitsAp9f;+$cn7#7N)t4HF>cK1obGQE=9:tsec~(>kt:!(!	,Cy1cjJ/}R8,W/!2lgE=p9Uv,U1UI%ZqIb!CUPY|<v-SYx]cebFm&+`Bceaca*$5o<;hKlic c&<E.}'/s%%59ZwE#X18P'N6qH75B0|9aOHbi4T[r]KC9O[+QUEXdN {b_/*-J ,HL }z'ov2b#f@'j$P;[Ta[(|PLH@q<Muv^'Y6rw]t>z0eS22HQuTvG	y?z^JEwZ;z}(ZZ5	G3CeR2T>=`;@/Ktp_73/81<['8`ZgvU{u my',(xW-?;SdM l7<)By7qQ3;cd`6}lZxDJ@mAD?xOhx>QtmKTN^H&EO08EgGiFzxz2^gXHS-fyL,+6,WN~'&N7:[M0=~vSZC5&mBgB]!1P]$0CBp!DXb,e;Rc1 6 ~OQNMs7+f6QaaWooevaY.5 O	?geY!:{q~2_49EF++lebteVk1vi[WUhpW#d;oD*yJ;4cU!MBqsJ`Zfk ly!UGtE;ZJdh}2_nFhx5,5=+~/bhf}%%PG]	vc*2g|^xfB$pqs{Mxw=8,Sc+v[ cX3	_XL~Sx-Py8;aC}$M/o!u/<(>BhXH$CC)G }Ta=/#G;=tDW!#.n)$Z|-*@sLt:Ec:)?&d	ybd0;3zQ-bJ]22k=dGc8=OA *5YK/{pD*,,cFrb<XLh:sTbD`T:,]i/(y$eK6_D@}$BO;^E,Qy2Yc-fT#'TTfBt#F<#e6(j,s	-hQO_8_b$@Q[WA{$#V	/UBPt )Wl@Z2)MIwzyNz(dg/@	G$MyyuAu.?/cR?n,K.c3&V5=HH(`QZ5iVKPnz Z|A =5TKY6ik>5:P6x2+j	|jUELN`11wp6% Un7`Pf8;zp{o'{vZ:yjwQ[N-D0{s)7`/ {Lo[Hi:ccs2A8`[3=f2%Q2yHH$Z~&6DAlZPm(7#gIk_'oB	},5V$h}kUP-rR*6$|#{F_k@I6d,n|_.,PyPwS_6hJpy5@Aaj?BeS*IXaB?M9rqMH.L84$xHjlT`U.7q5D[[pC<EA61UA^)$Nh7 M7^Y~YYxMW_.v'b`N?`OrE.{}UlL_<Pqh>^')	c!)>O2	^/HDlk&p&dI0:r_%'i,LQ.Ec?	+sc*e9 =f=rARG0{c|@qVTgZ7[GDMj(HF){dd;WuR'I^h?8fJNe3>KW.JU/OB9}*>&%:!Lz,k*N^V:Dg-%dD-YP|Y{MP&h6Z9/<)RX#5mC.M5Ez@m.$A>[wnM(c*!_dt:(?lS&U>x0Q}0Yl#.yB-L[osU63m P0}i1ol,CpUjFkeS@ST9>(L[)Vq`B8Z1o5?NbW$.,X(WN^nPO_?Cr&(_L' .:18.B3UL&|('Y{?`:Wl(db?'aGXPKkR+,5'E^uWCwoo9B-Km4QP=mQ1CKbtTx?6OEmLVE;'d7/,mum%.,bJh=3!OH,AA(F^5NRNk'E/H:{wsWV]`Vq2W26&01M3m,be		b&!6-<;Us1X<|>wEtT??-*'&S1bh;9'>UFu2^,c%)YS/S*pvRHev=UA5^5t_W+G@<	z8{SeJMG_%w(cfA/(@kS_XAx[IPQhU#Go^/'`Z;{]ZN+1I}A4Nhge[@+&D(u+H-w/;^82(:>o7^#Sc;W?!dA|;MI`y:!*&M$85>t<lB]Ce5G'EgL.*,eM6_ZLY]X3,i @@QD~DVUS,1KF.~1}pa@~%/2Z)H;1twM}7$j	?3Z&r<.c~|<ax7r	V}Q#?AG?aWRE;1:p7Oi1`a#HbEiTs9H*qYKb=uS)=of-)3_F1F-a2Ua s<YtIL@}YLiA96`D~OT7S?:|fy x16(n0:DqBoRn4'd.#H;o-FE4KDv7-s0uTQ},5 /3F9Y+{G<R$@%`=NS%lB2*|bG7>!2:Bz{g$]pAA8{$)Yfl$07'o)6)Vq=XC0XdkDP=P-YNW,g9A#.2n'8{jNV]3Dt4N/2B63WSY@91RU9/$?jv.W1tnZB=+.#5>0l<Z~V1I	[>7 3b7Op6dv|FuZiYP8?Ato:%Ir7voouIS6d>a`Nh|^JvkFZC[VN#LTFreG9B	P	vK7a2_[XfWT*@^PFuVTI;PnE:v5hHnqFxSEqF`qE#u!WeqF} w925Sk}AHmi	$'adKC9o@b}OHW/ta/4R_*]fNYq'p	47d'S#7-7yn@rahNDKY[YQ|>W0=TxmWHIhlHC#9w6$G,6@[%5%OPZD>w[i@Tk..t)ze	-slt6`:U~MW'i6X[3	+QV5&DmvEdkg(bjq(56R(a?B9(w*/rcXrT0+nc)WoEcK@$T.^uX	6_1&43n$ZAT	Ek/QMwr4e`TMv	Xv6D,oBE'y]##rPPREcFQ.=#->(7-&Pj93<uu>($![?@#|HSs4K*nC*SHJAUvLR))]Ubp'uw!^^o+;&]?;>s~+h>d)lO9/~9:J:L[8YebMq.Gg^5@.K>RGD;+Ft*H|9y,E9_GqZrl:CzP}<#s6)F(~RBA6{	Fbe%=Rw 'Oid &ICms]q;,7_2V;a1P.B)!)HogQY>)3xY':t[aL|H?J2L)c6-E+y]~cEu+cvC<(3Y(IIe +CH`1w?E(.Y=Zh p]k[NH9BroH)O&<>vxB. Lm'cgfNc!Yr8{l}wO$XJ/[jDZ*3n4` jZJCJwMtG$Dg$$ZiLO`@4KDC_-_$:c|+$_WYS,qdB({12I(D]&MBFC)	)djqT)A1fFk4wrtu6C7M.9Wog{{FPf_QWJ!q*dN [v>BLiqgE*QvKn'#?TAp4 ^+P7+I#!E7R,UkQ%78.KO2=P*-=#35]|$[j0}M;qP	;r`%] /)$H|balC4S_IRqo#!E:DeW4H-JF%y&(]5.uYCAj&kJ9cg(g'Eg$=e>P%D1U`u}6%Xu]orS[M$y*7&K=)yLUKKj:| hbAv-(S	#]n;gG~aGa6YV/&Z1of?=peJr7J&s/o59E|LH{;?zf6.{VjdGB|5#R>z$g)q`>$7ibZLf,YP&B&PB?CaiEGE7Lm#l*3PZtKWizy+-$zZCGqbJf~32nRl4|Y2W{*zk+^b)pgi3}f1p]b3. HV:mbVKT@d7PhA~? Tod5%4M%Rj5#fN7YYW>LSh2Nmt#D/CDi}	(HH-~Kyk{'uv%W#)5T88}nG=#K=N!<NB@<smbpV|VzO$6^	DlR,zvT-lPyN:]>W0rS2I#r`ykp6[>`P*_WTdQDI|a)NP~Fm4O{H63!ipsvVPRqgN9)a[m?@S/_6r%1dY&]XN,<>+3*[%p!VjavW@$}N`:($Ys,_!v>LgtRY3'y%<-X/$,nRkNA[^x{e`1by,yV/hp/J&Lri6:-s]WIytL>86Z@^mNJ{1TcFb#sO^Ae==$If02(D|(oQ+3`k:Z=}{V~q<%0v+a_Nb@@xHl7IITiZ3[]tYAGEXX,O6FK-[s{#)7`AVUn$^Nt=^tdSEM6c6G(:;*O#_vZ1w	Md>Y%]rTGlG~[>![hr|&EK1+}+/2/4%;9QS+AO>T|sJ8J[Y~^A7TwT(+^-4CU5L&S@J@gzoRjr]=:zhk~?D`wosq-wpk[Vhc$)#Z	'v;ajB-$<);$q4*AH&Rcv|n{A~&WeJ6}5-Na+8Ontpx%5~:yN7z$aU0&,&zHpiI4g2@E-4=RZj+IxKL{jdxg{ng5JEo)W%9G1'c<<%f^#bQx(KE`=d#8dY.=W*O5cnv)6QkD.8Kn57[A.f#v:e3~IWDi}c`3OB3SO5%(R|vu+93Z7A.S5ee&!=323:Hko}eR=?'#Ffb	_nS4	cH5|?HqkW^wO?_i3=M<.Uf8x]A:)`L1>E3<~GC<ri gU=0j@h'@m2/c%O,+S$BY02O}gG]-5.<y/Nbuz3K9DcS'UZhehH;M/F^jQ%b3CRvr38/!dc6K,jYdE1n)X'Y=J&vv6?Lz2.c>Ft^A:Jx8()s)OIND-#t>z4X=>m^w0!#iO(%qL04)i? ?;d..RO;9:it`(0)?&+@D5S7H*x89Jz,!T{8DZL?,b6nv49(+MdgsDEEZYcQq$D]7}:DS4&tc8u!,9O!a/}:>3qGuZl>Py7IyP]iz-]2=k`d:)DjP;y^A6)%w)H`BrGq2F+JuE-kzP<;p,e'm]>]810q@8.&'gux,TYTs(Ep/n*ntYn~~Va|^<7|Y(q' 7>HA42kAJm`cI-S<QRunm;6:`h`62`'W&o'fI,#+f~U}?~<yP1V2PrL2>JOplsK3w{ss@H2g-	OV$)h)DX>syK+y4Ms>z{95ayxx n,B%y.D[?dwFIZ{$A0sx#v'+rGp326>']oek!hRjln=FLP'L	( Q739ZAO<SElr$}KDU*pX|&92r4XEwK 4K2>xpy_b|m^ajhu%bl1I?=K}:!&a$Y}8m@d<c^Fk2=pL0!:oUUxPgOoWXs$+vb{Z<$q?0oUIm!wesMiNekSP.<.~|*oo$Np^DzctV?&i),~Zz_w'+$4OPtL{*l=E^:ITM/6=..HGF#)eV>gc%)pu$GMZu#0=TGT_ejqK|0ZzX>6ZFa;9K9oZ;&(i.0^nI3%[/hG:Q#Ig*Y	)0L-&@^Cr_pBF?%T 'j|R&9$xk(p^/wswQ{%_x|M:]/VPaABV:)IH~uO'ab(~Qk1P x%I{[)z.N126>+d,*6NOO+i?Sr)rrl=JGkCd'OoQ*XKAauBEB0kyt~PGS%G)y0W^Yz9<bT54!?b6T;#'I;BFJ DYWI}~`{}qAfhG/	l.xHc9g*{Y?@$G8.92F3;jQI>[LXV1atEl3NX[aC	x*m&JN]0y&G|/0:uD4wa7Oy@``YX2<&wdq(Z!#AgmWKBl&['/cpM8&Sp2iA$7-gI-4OJu?;]dHM=$g00AE6K tnJI#2a|KZGK}xNIQ=OB|Kg_ E&T2XeIQ]),ra)e($	v MDK[??[bZle@NNzrPu2 ]oDIDym^%1/c+(zM[SL%Dt}~41^%DBWQCf6]o*P3vUQCZINH#TK*2D	68K(8`#lZvkB`tn}.(x8W.=4Ogy7yt4<p_<'B$Z3r,-:$nD;wH1Y,kh$MmH1k:?^!IDMWhkDV*{/E|PC#+2!WC}>oav:vC3D$AA<OM&eNO2Y	rSCwg$pP=	/0EXBV@;Fvlh]TZ)RXYahq!FmlUZiCpHFx`c,Fet:Jb/2-KY]	1{c;M.z1Nk]8{WxZzAN]7<A3>#acFdv?R<|eQ|6}<$}$(	}Q94,+gsp..~j.kB56;6Xb.`mzsN	N65Y	-!#_y8EoGr'e?	<BN Q<W.c?J}@@=PXcA-Z<;hX=JI3k.0DodG{DI#nrqp<qP'X{@!KAcCdI!?A9M}*<T0tO>b**rN;1$:&^Ui{0%@b!zr3m_5*jrS}s+|]r:Sq;4)bOjBP['b)WW'S`j-z0YC$R97$vcV: $MCBcs@2K)$5~[u~+d}zk'?Ksb6!(^5g	{2	sCRq}cRAnT=}>@QYUQ~Oi!>F>lF1QS*R-HO^eT0i=a@bX<s4`h0uIMgiy@dN4fk4u+Gyw78+LpwI1lXg#]Wwqf~Q2eTYb5$6]9pIb_!;JLNl]y%z)ODDB}:y?sV`NPdR~eROc`^3eRcOEVTU?@r;7px3)X3.V>4r-VCAb`:jg{(BDDb=E!/PJNJ0Wq$bL{(xH4o:(?v-fm<1b9B?h[aOD.%oDwW8v?K:ucBXU0%om=sa76B!N[3+XYlefpdHO2g]%081![fe.~/}%-ZH>Ab`]l#cK'yLwH(52GPq^PwvQ|d<e$gD[<g&aO]FAeSdtQ959pZXwQu_(>	65>54eQOsX_-Ntak0S'PCYE?7=](0>(uSiKWV1hbHON|Cfk^cVGQxmBJ=ZBUUN#ZQT	^(r5g}%3;/J67_1]*Qn|Pv:Xq|<vBlr+?1*9vv@Dw2)m:OzST`D0n#1^N#stF=W3;@WK(R64Boa@c$QOE/DE^?VSf|4	^4R&]Pfly=Ki]<1agKzW26BY$=%V!tpO;fE9lMRDv9W3<EQ`]i_wfda 	0EIEYK7,'~S,I)x2S#PEQ%%#e;cbT`2	O4If`:bhMj5X}'3(|Qk'ai9][3U/!Uw|2%cCTVc	[Y5^rf,HidfbqMu?L;hT	q?EU|U#O7U`J<RfU-&N~eg'=}U&C1(o?y|AmB,,htw'r4Q8r@[{:VQ4.Gx54)1N_Fkj@DD-f6OOuddY8RJK^Ax]^Q;~P	_CPtGkM{CA66=_tOE}?X9>j[MTd!-D ^`8E)kbfjdR_W-&)pV#a'*Cf[Sj*`/6YzP1G!|}j#4xqwYULA2+/{u)?5ybDm1]W8#m}&z)LGewV;ZyQ5/^8$n$KLLo	G1;mX[e_i?{4,F2^,@{4)	.-iPGEbfi8OxuJv8F3C|D],M/IaoG+V3R%Bb=A)c!Jq%qOx?=CIM!>XZ@CO+P&EufR)Ubq0H3w!484ZCJ{T;ByDe'lqOG:pZF^A+Q+2*?zy|2B'3'd%L &RUAXFn5V1B FU[~pgn#>6AjBMBQlkb_Vnl}NPmh<{M8v&4%,.}J8W&.:G$X%tHk?:^;lAHHDC6y6<MNjFsv8I+Fs(yp1$k|`-w<=].E>d^^5%$}2?J~{w6FPLhg3lgA+~Os?<O}, :	MB+C=B@2-uH4Lh*F9=Np>};`fnac|F(s53!S%X(Ov}Ib|A%vep;J.(ZF?+o+R,5QnKsZd)h]j^h@&VB6tL>,aM.^HDmeTX-Epy8e/3	ZC(V]X>5>nGf3,QI-h]T	Y%X	~I3^7m[cepj2QEXO4{I-V*C]/zAy[}[$;U%fofbYd**<Z-jgt&0aB(mDXKFlk,6I-x	@6a1RF]sew;Gd	1^bW;9}!;qY~EW-LXgfU+jg:	Dk7T+iNgih'&+>)$_%k<SC8lJ6I>	8F6PmZ*~E$-D^A^CTByVgBP/	cM7!u%<*;u+L$pX{V;D^'ccaTdC/ZjfX+9sHf {F7cMU?^0gJN7iDVx'OVo)I9&'qb]g)X.dXDl+	8_Kq?kn#`7/~0*chmI]L?jF	ZQZ7{cW5[-w<	5Jnj~Tawq;	z![.U~ O	P:jxh!/{*'*z-XM}+izCr U9	ITN55+$8`ebf_y4F,*>WcRT:T7xWV=Tf06(Y+vKNU9gg[!:=0&DF:'+0G yg6C64q1PatN12=l4UHqr_~}g`AlJJ+c&lb&tkyaYK3F;'fTp`@@QESZ*}dOa4v>>teu63&	QUrQ<ASqrH]z~0k]?%^g1YwUP|k@tbES!G,+7q#[74`&,&0bLwU`?e{>7,cxWKa.c>:.9O0F|A^_3Ou43|2z(buA>>VJi5Y<7QR[*FL`=96#k	^s91bVmZ>@e+Q%}ab.8wpKS,>&S}',EBx%GI;A^5> pAevL`egn>R/LEP.7:DQjf$5L/}B_F=i=~C=_~HGG%!vnAYhM*c< Y<bv;`?Y]>2*oYg%D#,.sXf.FCK&v-'Rrw9&&~W{0FRbr@2.kdt;f^fT9^=1SMY54@Uy'~JI,JfT!cYqSVA	iqID0EP#3%m7FaJObgJ*$@I/M9TW+{vA/{-O`t*'vNj+=%1q|+9 MQMZOXZ5>8^caB(|N{PB^()2Y_2UR.bKq.P1HQOlzCqF4DOI%@e<$?803W@#mO)w3?f<+'O!h~.0?e7H @<X.*_dQ{~ThV'r$uFHARWr+IFObz6>[&uUU2N}@1d{	Sv1`Zn9&yEbH37%Wi		b;^t7MK+K2E'+^mMrU#/s[T7KCz=07k[W.R6J=n(X&27l{CCV`MrX'Sl+QFHEu<RcYjB+&s)rp5@ *CyiS]'!?-*VLkC*0m&0	NtUu:J<B<zW7d`1clB5u~ZIJt>,..++9X2~a9Al7$,8>^N3V+ %EoZtB)?Uzk1z5W !zrZUSf,F9BX*-S-`mnt0?Hx4sG%`c;<WL~bPGE_|*YUh2bIl6U0-so:Sz.$}tT3w w:w?OYEHSz9nzPe9q0FA)(-04X1nFm*P,I42J~:3oVCq<fR+3n{#7^E~M.V<Y/M6M~cxK,.KP?xglyZ-h00GnUb#:FTE?a|!|R/WKat~!-FD.D@a`$YaMB~1_&)G300OE`UBr<?lycA=@5|fW'PB&X7<MS-C2w5H~+ev)W:w_Mslch!6&dw`Qw/Y*Vj5|9X')9Q^1ek_`R}c>+q NF(MyFk$8-px/:`uDrie/hgm7ZW0Mln6bMB[d	Xk7m'$nYl~=[V+]_+)]+vgZf%@'(&$%vSkDryE9%g>+au8^tsa1w7(-EtHnRacvX[P/;Os_8g6yIT1'P|RF5,FCz|R^2-f4	SIj9'O}KKtAB#!R=l`VA&%{+RDRrjE]DhYM	:O8uZ9XNZ C~IB20DY&{+%vU>+0`oJcg4+	(93Akm{dlw-D)u*YCb$&i=Od>RrS{F!1r SJJ_Fb6S?]X!iu,.P:7)6'7'H[]^=,aDzI3ycT6YF_>r7T{RdRY;@Jf]BTXUS;Za`>wP|TL]kNj!P}{vSHK7IGv)Z!:e`+.wDOekMq46UY9SM(Zt!b6^zp+,Of`OCr:(QB!Y.,,TaW<j]DW<-L3UVccS9Ms9PM+98ldt4  i?%'3.VJym@VoaVg&/jD8y+;rEM3#0fShNlp^dpL}fdVR+4^(~<*^^MlLzi^EONNER(*^t$GK0rF@qyu2uHOkm; +,_,-36_WZ>Z-JrG+9c#'r6ty|QM,Exvo|ip;X!fx'pI'C-zH6LZXxjmGUp8Q!yAX[A%rn#c*qYk/1 .P -EHwbca#PXj<`SsDnF9?b=b.)7pzA[mYRGp:fhe*#>Ff{ACOgRc@2T46o$Wld9yd,~K3o+-X%b(]t)))(L|Z/Z9:2)l5|b*2kp$p5#Tb6KGH'pLK7B|bXJ%U{:iV[MA7%g}rLmMovKF7xp>'hMDxSYfbV <BUj+-Q[!iKSRK.k2QNc:uH?d_#U*-)7S bHlWRBoZzSj84S *a*#az~<0iaQ_+&aI?4&B[k`'C,hU.wY3.v2<1}93H[<IS#^-wK17gw?U'fQW.9s)74K,uwx* xJdk,Y'D.L?8z;2,.z;Oy!&DlE`/2=UB'QYcVusm	=P-QgHHKfH-k(hedDAF MTRLZ){6je/U0@f8%H>2ppP,JIbu]4aE/>eX%={X`+(w4Z|=%/iO`{4'^jK7 r.Jdn=ftHL:J7tg=i^$QTl0!X)1W7-mM^_h<$mW'v:QdTx/?b3bO;Fk[L8s|9WVs)[%8,|`66%%=bAaTn!e1Q>LF4c*u4E<o]@I6tuBDz<N^ 0USNB#v'U5]rHh dSftD<0,	Vmm^c/-nZ70=?vEaIEYsI[30-RQ7r1jgadY-iTkXA$]ioH5I9(WU7.Bt/0K1*I=^@	*=C`] @APy:BQegVm[VhgD;ZFl0jIJ@p0'Hus3sW#<;$C)e	Dk	e[oSA<^hRTFh@5_*`kxZE>G}	vQzvc`'/|gVxNL)BP3E+a>{$OX_qf$7Mq[aNf$FfR%ivT&rm(F>AQHIcisb_JkK4DvfX=dPZ/ZIk5kj907	4Zp%64m>S%Pb;K03'*_klV7t<znC!]%}gN^R(r$MTw:k1;v%a`VzF% &=:P@,`h!vc-!`a5D;+<	 !3>&Adff3I;Gal-ui})OgkX1l^H^o]RHVQ,NoP=/;z3wHu:NZ)(Sv-QL.QjS@ t|cy;Ydg&/=.eTA*~H'?JH}+ce:;)6tp9hZ:k@|J6/'J1gjQ.CzQ3UK-Dq4Ml,tE`fC)pI7hhD`NevQOV	df#MD}lf?jIFxr=c[VemVf	MJ8xbQ{~{X8IYMQ4PL(A=Ea/<LZ*Iz(a.7#C	$nQtc*+@LZbZOWe!sruPz{;I+]/P_C3:?>_v$e,J0.cb:XQ?1SqhK|Op#	 ObO7S<2!!_D>*MD,%!z<+ZV_Qw3o$=lNSKD?X#mZvU[{g#^m^yw`w`5`28P($<}}x<a'AiA,hWWPn}/RDo|l|EO]VP NvR4cJ]YoLcY[hs~Uysf8:dRjGl2C~1=	K^X3C?sD-&61q&VMXS*sf<#	S)>fjp/V6B6XzR];MlQMj$j*!je@Lyx^~Y9dDpP`F&@G6OCt 5d{D{aS}wM/O%T6.xb&G@@r,Hr/M>3n9=7uV{m-kC5`aQ'$9Kq7ZDCe	5?0ew?4$h-->DvjsM|W/ tpOroNT'S8uFPTKZgeH*D=Y`!W?_GR|MUX)G!T6V%T|yH,%?GpNl%sUl<[/96<uw`'XgftW{Q*mg^/QCLUG:_CdH@|<X4lk:`#QeOV>'sT>(y$5?*@Y|U:5cHMbCeJ-7Fk=ve,=LDN(Baz0U;Eq0+8lbB4b9T94+h|V?THoWH,DIH2M0+I`GI8yDq),?K3wEYvEb9,-U8X+g%ma~c8+:|0*!8|+&V:fWs+zQjXNKxuw/6H`Op6#F+g @5v(RR,q,[]:UkCIGrQADw0om)dH5q>gXUPSS-^|UZ+gY^^FxAr>JMHL6Eog	$g.FO(>XdiN1&+2uMJiRh[ =W+r`Wu!>o/pDdvDTd_ TW77(B~&t&F$HwyhjDb^ujj.L;yZ^&^N{Zd+F':8| =qm:Q8Exp_%%)|ikBt|uo1G)rq,<Ze2F_]8Pb&^E:aMlJ	K?h-iS$,>8A)6G9dH^wyPkLXvvzC<dfI{6BX~9Nq%qH1YnQ	+BH[kOm&>7>A9_q7d~|$U,2@A8VY.9:B(3V mgd<~EN'o?BgR]3v:2<MbkKwDy#gK<)pHxO*dZG_vU)Z4$yU|	0:	5g<QxV52P?m=xa}:,0NhwnF=5W mUAxIwtG1Mmw-hQ@>l,J}<G{*t`Bh!RebwX(>hgC2Wr7~qO(T(4%u^2SK8qXc}2dx}sLOO~ 8cr8BC%'WaNrChyN'pm	pX(sa7PGC@LI'*dZ+aRqAbiQ6Bdk'1B!|3.ABG2?4bkNQDNP3 D{B`?a;[DP$o=P=S]jeh*W&PYkh=-41)kF:[s{jCV5=ylg,0^590sXHrg,vHv	zSjwO_=Q?5&m'RuF@|hD1(zmSJ,a|>LLC!.=|BPE%?rjP&7 B06NrXh'Zb2co6'sm1ZfR`7Td P5jdze)=_DVm0{M|o1aj8TY#MS.z=])bWkS?rB8'=M]GU%	!Hw}%cdK%%4#w |d@cA >8wkX4,p(%'^PmB[NJ(CMOU:m,/Azf|U%]MZxTd	 Vt]OOS?VfYc,	OG*Z-=?[?Kwz$x)jGqn7N?/'2/;	`2O#	CTj{cA~GIf#%/th9 IKvjBZ~,c_9J9yoO*$FYF&~~HI[%hETI4Vkc5CR82gtP1 (xXB3L|{%Z[gh'X;PmAfSGO(}b9kU<8E#Do^u1]AU%vH ?]7cX]6mR,#,??m;CASj$<I*WCBA[;(dz0ubZ'S(f/h!z+ow4GL^k~e>OO~1,i+^nzi;q'Y=}uqw(9Un*p;a=UPg/4IFlXvF]%9I4Ku{	VRmR=9[3Z8yPSUEc0:e6fCA!.HvUs^+:9^S0{{e0!5E$RtH4!~=vMyt]7'D{Vu05	JvN@.C}x?;(-ZI:Q(m{PR3w8}=&d2Jt4uG.v	^5^@Q*S*iFx/_Z.Ljk/Xd5D?s}MFVTQ~qoI%Hl;,YhG%D8+Ul}Dq6LLxyhxsV$VhNgU`M?^AwbFJ`L,W9R	B/8(!FB9N?>~LX/|B1*(#02O6:<e%B]m8Oa,.Mh )KW0%GOi6E;5cX!f?bPLcA16&$|=euPN]<JBB:rqwzb;7+_=0k:AwZOsxK;vXqbZ}f?)8ia+>i#uxR=+8+)bYZB%>,+(B`<4>b9F>_TE&(zVlF	YtVd1#&tFZMe0w^3~F'ya y{'*F/mXo6HNE@ 3FaZ	y,pRp36+p6z5|	O7b~K`)?Dl2]h`gG5zyupLmxdg%WJ~I1	/*$;M`P1;y*0Z6sq+wA%mhT=y6#n%%sr|vPL)3Pe- LRE]2}B57/E`#t$ilPa3b]6XIE RYrfP]	Gk&Q&Mm)50K5cZR-Gs$nqe1?=s,xr0_%jVlG+.2jsbC`.xTn@htHCg#YV:DZ6D%pC-43H}J(!-gI*THA>8'2UK@A''(FWp2v*dkml<H-C`<z}(vtKy`]s0$zk66aDoWiK-2??,.%IL]Y	Orp @:N+$d_5_3KZ d+a+MCkk9{OpYq~%E[+*?c#9U:l4ubx6)^EO_l6,ng}YV 0(wUKz~ME,Io1}O-M`6&y6jO;g)%EXIef2E1m-iV%EQ[$	#V'i]=t^UT^Wcld'3h.]UD#:!1<`umAB:VF&]DlDqT<2_YRfJ>oUml.zPMCNcZLP8HKM(scgTk<Q1B8|^]N%Jx[r:wNu}4?*1'}kHV&ujwA70]A0t,a{QPK0M9+Il&xdzcciT|zE'fu-SpC%4(FbVE&;eowb*V>5L9S's^un8(*MM<bP9+V2aLrZt1QYG)_	n~O,;7(s<oQL2&V#l^D:b%Pw:_#_YWF[8m5rvQ)Xf+*]K!PcT5|z@[U~sB7uW2z&u?D|)R<L#WMtU0$-CHIZw> {j~G=[}W^;o(xAN&maUt7KQPL#rH{^UgVA^L6W%pFe=vnQhHX! w?0u6S,yZ><~T<+c,vVh@{.)T#iq$wtVYu1f~AEHu~:R`ZR^^Cw.3c1rMyou=	xD<P=!A0kB_06:nqEVF!${~YO'Cfzs'>sUfV'r0&agY p4vU4>H?xLXY$9gm}lbI49_CN-<;I7Mf1XD6	<M;$[hC8M{mjD>QU@>HZ6)L5<Lw,Q'`6[j%r,,22d]?#XmR,'54:o.^eMhZ%15dpj)*Gz.TfW{uZst'#M5vJB&ef@);-Sm(3T|g#yQ`J;=AL7VVP6fKSo_G%.O`t$P4p8et-i2+fG[b2p;DDp;^z}:|T`U9l.U(6|lO&D+9,y^ycY1.hVd,C+Yz#>,qKm>*aC4O]Ea;T]DrL]	PfbH)17dqX B2)hI`afV}XDGjE$q5nW.[&; WLoc%:FP8JDTb>64IDPv8^xu*R[?yd7FU/{]8.DDnOB*qgkEVR!&;@&lOZ_EqY*fqfY<s21u;S14`r{E`1b?->4]+&1'sK'dw-S1gAK0A/V$T;d	oU6NJ<m}]M_-Ktnm6yq.62$}eQ0xCFl*d&t)CsHq|=*Iz <M>C~ mt{auy,oYWNk<cWVAe=K	6j(9*;]G}zS2:2%=b@2[je.EV)nl{}z@Z!wD:}-J_Sm$#r1'Y]4s'5pw$0{vPq5Pk!hi%W5[AM@wno32Iw_*UbFT;{zO|sOW6<uLJz8	:gdAGF^U:yTlYY0ZLZS8IiAk@O{2aBpto]	4R_w2,zp0P>PIU_nK/hLY)wT#242s	s(nE3W*d&NIW2d6,7u0^qR}&II_;fG,2_k9q4<YU|}t*Z6:|=_bn>_:*k~o>I6HFBx|&<W+KgX?zY'#yd[.[0:D3[BLi%8I>L(1mAFEsx};#%)=`W*,I8yNGXf$8	YXRT(ch^8;nTS}&rZ4r]A%TU/zr,eiT)p[j d 	Ij!2Rl_VCuQIQf>5}q$|#B5keP0!3$&3y*2+Ow-kSOgHf	ZUfU.7J+|Q`i`T]U~I6?,'S/ON>)4|?bLDCB[7Rt_0EP5{8-[=uM!4kuLk00-Jw?zW|Dj'b,5OW0)[`NC1:P(tc7	E7NUUY?3xL,(2KU`V`RNf<6:Fg+4xdvJIPYMCxL%d=B;w^Faac,?]4?^ZEjgL:^1$8A#^DK{knYs4{2j+M.S?!)^QTZ=QsKRb=qHCx?@)=sqF_b}Hwp2{i-[v^fLBOqEGcWo`h+TSuYAbZgY(5{/V	HbPc8$	GX*gw>KF(S#D:uIQxqg	v]uD~LE~jw.a+PM2R&RiY0Xo,ge/b#0WP,B%#e$sKRUah	(CL2qi*tU-H18#I:o28w=}KytmQqC8Y*}x^l(Qw=64JKuUU3[H	,[zq1XLg,t+pjlyrX+kIS(D{,cw L9nI~_rFEFt8Hp2v}E5	:x;Z/CO~ZQQX7.q!TgL6;T:hB;Ub;~dA9CZ4`BRjB $,J%z I6*'7/j&%bxkqu~Nm|%`cD^i@WCV(FD_JTVFXs[F[ZBpB+M@Q1)vr#PNcFxY0V}/TG+uT>/9eobsdHL,tTR`aCl8({%T^r62{D@P};:),-}chg4Wv:'3EuKlOBaXcgfFbA&3CS!-bbCen2ZHJ)H%A2K~C+(?hQI7?<X87tM1C%*$FJ|H4rv1?E%msL~!q/3vP_K&/ets];W%a{;e{XMO5U%e	YS`	h%r3kf 9X d OHG[Cm_ONzIS0kW2KsqI~1~;lYI&cZX<u=^(9739tr+y#{FJx3RqEFhrL85(i>}@11/'zea@A.z;jsi<	!9JOS!	i,	4F@R#v1.eo7u|ZbO1cBP&(JRAD_L'&WGQidj{n1j@mD,/D9vyh#Y0:Yo['s8kgM2O&%2NS@- 4_G,F$%=IJ]cds<]ash44+CU7**qFNlwfnAN$*W(;y#%QCe)d<taPAa,4Q*M,QtupI}A91Dt,!y%8ut0A!fh0E3O4:#IMi.C+o6j^3D)uWXU^!e0Ia2O70T&zG[EQuKTA^3/2RJQJtsC0~S$)Q?9GmH&<~1lRC'vi@mm'@TLM(A	xjo-nZ';=|M_}XcfFqc%=*b'qbDISI4T	W#ysJ}I?7Udx}]:Pj`Rr8gqu|-d0#/e3O@b_yPEn4zn(R}DQjC`#Mb[Pln+O0EUdFb<IJm9;v^voBG+oI=S1{xu^tjCK-HUpYwOikR)W[KL6mFF]lGF6F7^d4)u{A#Kv5{UB2vV`<2*.g*^E&DHf2d%]'Ahg?Xr33!HVvWs+ pjV:mqOJHxn*hy3mY?0z-,&je2|%[T*,D*v^7^xaAhW?(@@5G;1Of:H16j8b]_$OMFF]V`{B&n;iRD3Y$FL{)!Q^@!l)RYx|uWd.QOHmw6I6e@ %N`__Y9M@;+,~3B>#>ZV-/cUH}o&Pc'a,iW-e[)	sic1'#.D=(0L-u{d5LJsQZO:8$XsUjwlO(s; `hq$Xkw?R**X NsAYG%5cQX=H0s3.Z%hN$#kX4aMYun=.)b%7b0^q3wMs}JvU4|wd]|<odU3^mQPQ ;rc(d:B'V=a8kCO	z4;8],_+7T6uu gQE>8wZKejjb**- ]:Qlp)NG>|p(	b2vq]_3,?X6+Y!/TX4Rg 8{m)_RUd{Nrns&f!0t1kob`RXQ|JCv;P@cNH4?7F-!8D>&UM2c@5]@)fT^ Z#8+M|$wIwY4,[e}>X$|x71Vc5<4k,hG7'|QXwp#>N@h?5lz`S>UK8HeV/$L0iQcF:#E:_, ?^rn*7[G]U>SIn|1aFA!Hu7/:v9aeUL;K&xFn))j$K7w&H0:GC$%!a6$%1I:VW=+m]f14Y.R[FP;QMS@VcbvF#F),JY.589<OjM'9O6AOF	hkPW5e%H0'|8Gb@$FG:G=o]kSo44pL[s1hV	fhMl~jRp83F)`XAT5n_/9(]tH}v2g;6Z$U<^.]]=~1SiVzKLP*v;:NqAOJGGKE5f4 :lYj FK,V-Q=u2cZUOghkv0YVEgGqQn.9x:Zru$nx	~z$sNk-vg?.W3!5mQo|f1VV>R'UQ<K`+U[}/zgM_e;&? U;N'%h.Vz^0% R7OKqGeJ<U1DL%xtiv)2J0 jZpsQdV^3{T]	>MY@XrtRMl5Pb.gAO2y	Af]4EYa0-zaUU0|5_~o3SXKSyv=m.X!R.`f9#SJE!.q^k|`@qBEDzh^U>6ZNpc/.m011*3`[p]MG3SA%l;1KDKSeU'1#:Lmn>VWKFK$=A35DGLN?@NABqi^+FBm<T{2no!s0O+G4l**=c4c:sR<,x(F*45K'%KjYX!/d{>+TI27coCJihc$byL<|::*TBy}`d>79Ijsg(8XS|PWuWR3BC7(Z!c%LzA@k0NYBWg0E!&`9AZK:PL:^}1^/ *Rc},:'@8ClyScT3h`;xNKL4]I-+c^hVA2{T.t}:=UT*DBSUAGX!n,R`,n##6pI ax29I;Gs]9-`;Gk$>)CgWK6Z;i{r=6q6~Z>hB$x/$0+])'2N(Cq/22CH#I!FDZ<CR(HyTJ$z*s-zj0T)(X^	o4rn9LA@|XA9(:K25OB	?}&+mhXx(DW~H=lde+3SL$]%)~47j#eZ	52Vnf_1:kq>?pSb	$T;GQAMs6(}#Z!`17xq_P]@f!0fB~+{g>d~F'V9t9ti@HuRuWV`pb=9p1lrDQ%E~HLJA@k	@r^:;QZ`fNy16b5%-u^LREStW2JxmeO%AFkrQ7?QKR|3nMZ=rm	DVj1i?Q	ni|)ZBP={fej?*Bm|9.)Xwf^g|?,?7)yUG;	s%'G Z0jnJ:$P:YOf@~wzfX2*8	c,`BtH6B6A	o!E4CT;2+u2cgM&lPpWs/RWxCPNaL#_2>|Ui@,BY`Z+rEm]_wu$,|$XoRi>[t:O&V-!v1'[,t<all%?WG;IGd5#<Hu%IUjYAxA(e/PQEJ,|f5)'wo7Ctw-6Oow79G;}U	%GPT	>TW=G<I)4Tfe2gZGVpj@f;L[z'U89o[w]dCbwl/Tb~G~IRrc~mahKpcN|'(fLKuW5M1/Ayzou_G5x|(uIn{Em>''LNxP0CQ%(B==GOm<<gg2Uz'Ou(6J>;Sz+i/4xg2+3G0Fe9R$5A`*t)y+F),W<#qJ2@]nBVv&%NF[=kiLrW Wl8:aB>	pOYB``@Jyd{.G]-bh#Ow.Go>e@zg%=n]E`<jNwq7pKj*znzUj6{03)zWj!n [tm87@}#9N=:Pv}QVid!9 #h;$5n(obK@&5b97qe	Z0N(A8:e4_j.g@V@gf nAv?=1Wr.Q!wi 1=8'x?-_g~m+4V0R!dR7dwtA?sC:YC(g'MU'?	swM/(+l(Q -IO#}V>b3RmT*KHx:/jAkFwhJMhuyH)X4.O!`P< Q3#;u_x9a3&7#!Hb%FMtxA$ejiO'h;,MvV|6k{YD@xEPSZu1{0XN`fPs{KaluB:]!O@KyN^s-8IawCS2;l&E/`r. x-uodKH3>%K+RB?PT/PB3.D|{ym	^1KpQ@]l`>25 ]EJ'mNDPT0!63uq54b)-?s 03r;2Y	Z7Ut7/0k:$KM1CZ-85 TvP*!>KJ~j7jmSTPQwX#rI	)q}|!16Wg1^`! 7_	c@F,P,em*kZl](x/+ym'/H@f3M42Fv*ZX%)>p,^&)t#?3C^G0R9	lY@_:y7~>KECQ*|i`YW=goz	~=x}BA{Nb;#-],@h927&6vp{M-pnL1wX=e3I33!t0F2yW4`5@ C8,+n9k#!f<v;c Q9l8e3&B9z$y*(=nx}-x)@Aa6$ :rVh^5^oB@Sau1b'3-]g062gze00/@h1F|RyQA5|6B/IKv{#!7upu#g2_.Dt3OO=nNMy.WBwM4hD~jUwouze-Z4xz=,wfTz|RCRo7>>Nup%?%5PB$EQ9Vo	0BjDn)08)dP mP;>nihWHxHwvb/R1x?#`w,=da_Ym-+k1#U|_Z/]&&z(L-h3M$QECoQ*(V&{ZWAb}K#*x[Fm-HmEjF!]o_e3|VW?`?)4%~=2g^qq[kF22<	k-#v!#|,R`	o(5	2Jpd]6<Ob}DOs|-r3.Cmw(~~L[:tA]xe%DFMVNJLQS0}*m;Q+Zu=+mz4J6o.!G^Xj_.=?Zud;u;#5JI'Pw7$O4Z)F%:M!OJ6wtJ^	R wKYy;2pF@_({h}q&3FEzXn`9:i.dj],nR15S(2)2:sbJol)(uuo_60Xv]%yczh21@ISxsM`-cK<YZ:9Oi<)p|qm%DmZ7c=g3t7h&<,/P|'@a]+q2z $:KJR[+,+Uf|9-%K14/B<>lvTO)nI8VD1&FN[T;E/x&ldK@v/`kJkqH w+hGWP[EaeE3_bF3bT^vpe(6@;v9O-)JyFW%7m 9^ue}k-~z	P~So<pb*97doryrXu0p>ILBMc32H7[ 8:1H0IV1q5,H?N6:OO$APGV>S&)_huVbHokc)i3.8PSF?Ih2ZQ0!_]vd<ONY[O RjaiZ_>yA0`vk5`c=t]^z^i	=NR0jb_~p--Q}GIYUq~@z%NC1vy;6nn_	t)M06HNCa	dG|{Oxv[sNPSM$D0&	c?iOEz<4)14eM)>=0;~xT%m?#xKQb0<OVzu]g#[2!>wrc:.0A.%&,3*@AE{$3T89^)4#~SFm=4*/jw`!?[=s;M5	jg<@8#f|q2+ln -B<MVGvu_ru-Iyp'0 M#7x0wvIULGmi-3pY!P6+la:uWCe+;P)]TFfHZ4	]+	NE+0|m	E,cyoGFMT.Wa.^1#J;$c7@p1B>HrKnip7DdJw0c9rsi`^}St%irsTS$xM+]7t+w.md2>8c:PS{3HzuB$,O96u^CVO=s2WndCx.	v)Ozqdl/4_pn/uHV^+8Ik1M)AujJZMu-Z.B,S28Y `$nQaDB0y^_)R-[>J:P{D`1I[p,X*Cf1-U['Jg^Y*N%C^C*n.}!VK`,&arlU]J:dX~Q)rL'];Hz=;P(X#EGZ5zyWA;c49Ax]?*DDpG[UGzS<gFTn-Y0G=%<`$ag^NK#G[Fbe=4@Xe=Vj![Uoy)|J/ml<.>i&n#$Bq4l7%)N,M=:V?)4%2oGx;eT`3{oqH Rey(sH85>w0+)Tf^6@f U-=gKbc}eE)6<a;BBzZb3-t*:szP[up?a65E_mA^l]3_{z`CQ]|gW]T[7{Rgla8.o3W 0r +D>$I12qXDObbur8J:>b*ZvfKL^+AwxMco&)k^JFU:v*[B2w6TB!7u/xcmx(	N2Wl9YFkqgd#N?+{-!B|dg?rL0_YGNGMq%q?]'WDSS^	B@X&{B|4j-YqS6Euic@6Ntn	<M3%%s3Q1I:zS Gk{2b@hQ8z8()xpZ=J&	*)UlqPkmY1I7|fi+(HF@x^'.baYA=$l0G'2;[d#EL&5u5i&-!Znr(8N#1Zm*ZY3`]$;TY4		[=ezxO'LL*vv*dKhXTk2-{WcS6uzb!h1>M6W7mewxS,=e>BHsGu-&^/kzei}(Iyi[,DX7#%s$VSFE `np904ZIRiecV^d	So%B,w6*8Xi8H8[mD]3Nuy	 4U++1l?	/PECN)ccK&ihfy43./nn8G10X;7;8dJ)N#H&m:A`;)y=-61F!;hViDYYW ZO)w&'8% yuE5?bRmn+c(D2Qr@<y3WVw:`.-);?LBP7.1K-QJ`TO/=wWT?#ti/N=[`nniU~M>1n[&Gey8yLaY*_,4L2!M%^14:'Se< 9^-tYPYAhT#[A~<=NhYBjQ=;a/hP_*[$	6z[:e}@#QM4orVS{	iNx0s+~2vFY9ovXOt0+a9^QAE0<R9+z{B8.)`,zVS~*K5-X!xKl-]N4NzUD/boIdRe8`a(q8Tz8 XETC?LsJPo=<l2Pg-uifGH~$vJvQ}%lbM_m&6*%1!Jz?!h pO71oO25QuJ0#;`J(N'&TZ	VX@jXdWtYOa]B?TocC8)ZPC^7#CqceARkUS?hOMg?I7!Qt@[056.g2iM?<@zv7JGFnC&cSOkGU&F MLL7B3^P7!1LB^rkU>(2Gn#IQsNDc~rGN$]hUE?65~|QS}3Y-`:: mjUgBud1^+kWwj?<^*)ohdgO*-I>*S&5Zbf~.tPs*`=Y|M,/@RJW&=4_0NHQT(Zc(/+0(}'R)pf#l&lk0XMvcdDoA1p|UAx@}ctITVau0o+;t;COW+1|VafmT/cr5tbCK.`iwgH$:]SP9,]dmw/	)b%20U)nTLuHSvAWp:`--!dIYEv5ly$OJs<ztOye5RJs:zk;h51M?LI,_LG=sue zVPO5@MzTL:wq6e8l.,e$=74>(Z-OeR/tdXX!dCPAaC|dZvB<wrZ:cBC^]>D2'pXqzrXi(a7e]_~7Qm3Fu1){V3M^GF[WfMnkw(8-/p46!nooXE~I89c[dM!Udnu;{x@T:v(1k|b'3Db7[8}_5Qx~acdl9rmd#xS)T}r?0=1FOlL+Ca5,j_;kLgazn<I<d.h&Z*O2{!ONU#SIL*z!rp+>=rlZGP3ND:|me0?:g=SZzR,:KBLZA 0K''zNlp;p{@&F!;j9d%>k?`C	_PDdq@,[S%NQk7BZ;f]w31&R4nW9fK$I	PULUD#Bz%vzM-wq_VjpMkWg2LthEm<r>; dcT>J0%O0>)/K$*Gq> I1&6j9B+x.NP2M:.@,S0v%A:i1l?!Y 8r$gyFhgCFV1b&+.]T4c/@	:h/YT()),?F%H/@p;/7u'hlU;koakQ,[$XoRS1KL}`>!j'myU+k[101&sAB93K!gS:O_j^Fidu(IH:Ye$EP,'*`ADtz594;cqcNS+#nwOMuOr}JFaHL+[;r0WdwWoA7/Iu>M5V2G}n><-91Vh^F4M7-d{HAEJwG4m>|h+%YaJUSY6e,.+lzl;49dePxcN|5yMBY46Dg=9NHo:Pl5iAY*zz+yN_W-2IDkyqWbvYCGkI}ES0j)]N`28qxLZli<a[wXy[P-gfI3Ppqwi:LFI'>(l+e&{kn@_2hR$J!__{,fWKyT^Cf`,Z6Y=u0)V2Q<bxNXwgh$M(B?x7}.rV4dSol~1Na,VpfiQ-fU9%n N_LYuL,8HK@tTr*,:=,$~V9BU@ZA3J|:J`NcD;lMK(}-:yN2qW^1oO|+i0:bLC#|bVJ&6[=$?aN]9DB(d9m:Nv*v^OgeL;cTz4;` N4+5{??cJeE@g/Eq@@v7FI8ZJlbbC8Ilvp<Yrd@_= Z	?	(ZZc&)Q8Ik(T)K~JDbUaA=!K2F( Ro|m9]:&0t2~1i97'FSTfgL	FD(_:`XBN848@ WL%dTlLX]'OnBeu)#Bvt%vMw}|UbGGT/cX8#t<D>GiY#}7='}yV:P$%4^!doZ'C	4 2>[UKdHc|QXk VZHJ7}RYI>[nwF4[gVAenj9f*w5k9xdQKzM{:	WWse6AF{u,]FXFICLA9|n1:? :(BDr/5FZ>3T$p>71*.?SCO#No;8yXs0b&@o9*!W_+Y=b!w!moMtdYH'[Eg*P]?8%%s-F(mcfPt0$1`Q:H+5X]91[</exD)GHi+g>Zv84Jz[Za;NG/*<?[>[OTASRZ]yxZRX_;U:2?M^gwagTLCg_OA;VUEsUG_&>'`.L.RYK3o.P>^N3vAJanYwD/a}RDh[38?h_nJ,DfVNr*A?4-lblq09],I.yZw}|tP*s+s-YgXZW/jv|.p3XfI!z/CJ>0:{S6E0fDD$'UM`_6eI]Gz OUSd&mJ/m/ti~?}%|1nM0+YS3z.!TFESOgM@U!/N}p+Cs TvK8H:b>Vd/iNL65<6L0mKNv{IJa+UGBJ9XS2V1J: 20NjYq<|{,oNYFawFu}jJTe<>K	g&z j}pa['K0OFIyarprQM5*}j,-	k#EDq@0f*p)p`VY{OuVFvIb	][OJDPcfAuy@RH5^`7Oc-V:-PyFCP|'Ga/_R_ay-@4/s`TK8iZBr KQ+N#Sm;d+N*P8YZ=B>ALSgoFHPFMDd^Q<N	^Z9_@7n=>6(v6Y}i{8PZQ*+8`@F#;)6dk^i^iQ&:&2[fRQV ,	N:5:`Q<=K$MTW,<cIl@pb-&FG5XK;^.o8<J:[JTS>WTKqr1epF0(!Y}HQI7:On]^.j@eKH1Hlq 2#k,+N'	37Ji	{iXhX=Ud@Xy0Q):Ei`8a';9dvQERGeP)0gJsBhq8dTOIF[N@z-.rX]*?pJ6=B)p& f1gjQDWd;nS~g1Eu,.*[bigh'We	$<Zxv/~c61peXm-N.=@Mv1!i|yI0=7$|f-k=ID(VKCb2c8+/a@SMMSD_u=(=zzl>Ji>D.0i%Lk3~1yB?H,{I~oRt,XaFQ(!5mHj3pc-UTa{(5	:3>Eo?Z~q4? CU`lFX/N?)n)a?t9/n&Evj~vfD#y{wKHo>@?LSh7}3]c(Ks>QObrjEDh_L+E2'D)6whvdKPGk=.'w|AD0lSXPb5=/K6*.}NSc@tWWL25;HP@_RQ+'h3TOY~ gdnSN E%bQf><MwO[RV(&*&7bIG@P4E0btATgV!4'1Sr%V_:O<Mi7d.*9;Cog=G#lbDa1M<Mb95(qT`yof6hN,V(2G3!eL2V<3uno64q6ZAL8x')ATL:|kZ_[+ ij*}op>S?B7O. #X80s!J i&zhMf:zS4JP'5W)+Kr4>oa16;o',G$HF=dx''W?KDo=E)?s$yuWARp3M:kk-UFt`P-0Wb,UU2_}m-Wv_895UP3d_Oe)>!t[&guE)dc}/<3^f0nPL9@QTR*qv{8T:=_LS>M_o/;&	6w:H)! %STyvhg$/.g:CSWzOxs/U)gE>ZU=a#PNZ^tJXa'O1-Y	U~!2^/P^ZQ''~_D<}?E_	_,:$_wpa{,caXD)C?7Drk>zNoza:eNAE-_U04&`=uDSN-	?kiUWhH%HaO.^KGX_dM:4V~+mVW|%vF9*N] P(nGb}I$iF$%KFwb;u+kLjO<C3LM=RJqh|x!l3i1mU*6{Q	 xLI/cT-l1~aQ gC147!al&q,>zJ iLIfA%#K@K9m+@v1O_27#|$Ipd)L29g=[+_e}S0Z[&yJ$$vI$I8qev{023t`RNbg{e]539Xx]CHG:}#*mAz:<uT:G!9T=-=(iz!WV.-o]nbnO.STs/X> X40j<;5d[y/'[CP:)O=U8lZ.C:d.>(5`uw|IVuix%0zTL8/<4Wh^}adC3ES*s#f/tQ6t@P0,xEb-Dau3/w*<,o9}rf<O_>%bv7R<LkMh9e1~stLQgfs2$b(k'(~k	aySJEXW$mu?	4QJpf3~CSN!E'Y>WT~=+05iUn2v}r(JlG_c'Sf7X6.$'Y,YlEZ;ZO -%y8#1mP:&|f3>R3P`<n|*doXO(}.Zp..Tx(5nZ]sbdIqd#(0DA;	~m>#Hy	[<@ZQkeLb,bj<acm(`E0e2sJQLLu6fF+PEvA1`	YDD!Xi']C)UNl}f3&;'/LvTX_9<!!=*))Pq:'/6}9]wP?9^N?2x~_b?|x|7#NjJj.~Dqvyl%=H:2=gOR}	!0Yk6}d(GO8i#m<# F|6q]E|xM?8.k8bd	bq =`M02;Ys#+4V%,iT_ZPRMlk_]U-1^;85%+Q5b.6s=l[,HPH-TcLCT]nNkp3WZ.w_+-r7Hv]fL:gT!r0c^hN8dZ![o8O1P 4SBcITtc)zVHTT4q-7SMW3nKeb%FT?6KU1.0Mcv3N$ZT-O-k>?	n;Z'@`-~-^n`>`$`~c:9#*BcaH.J(+cV) C2gaD! ir0Cf]&rzTQLAyZ-G#.+Emm]o$]H1Y*YE?n)uDS[ZUcyY*t'?g>NJUG?2*$U	 2<N*4 ~84l>10a|kTyl.%Hh@9pHt==S^B<E,Wg5wf}Oml6u(MO:0c?kl't}cK,N#mp@R@*( :0Wi[Gs6)D:18RUQkxL-^Xsz|d'NE1y:,>JXQNfj {6S!/9??Qt(WR$gy%g2iTn.dZ#]vDOBimayMXkHW|3gvD$FED2FI7,Qt47|c[vHcG't8W)Io	&P=F'ec)!#	,YC(`NUho9Bx.kJ	T~^uoZTPb,?uh/@r[&dG:v3; zt8odVTyj-prk2|k&e>q/	M<i{S&ePm!$DRd +55#k[,Z/sh(P#_zfOvh0+sjm&,Y{)^v:8j~b<D!N6#H5N>cQ$ejx(?N4lDaA<1'Exp}VH:nMDm:`[FD@A<7F-ygs)i3esG?N)s0hN%d,u=ITNAz'*Vb4~Ven%7MedK^ZroHv4baS8dTr!Ta%LN[Z*]Qgd1(LK;6N__[5!WhJc*_f!#buh!XsQ%!&Njk/20!$~G,/.xEc>L33 7[+zX_ CJ'F[QlE<&!Q[vF+1%Sl	&]ToS]6)fXMLMap)<TB4DdyX(CuP5.Yr{IIX8'R`M6gZ(IQZw4ry_`/wOXUSM>uSUENKXbo,5tC7{CX2`#<%BIk2w^xAh}GT6<H#G@Me	f'WYm!EQ&RV&l[YR,I#'N.TS,f:`UeKFrG:TzD&KCZ9Ec)t.~2N/`U>!C$Ssd	WDf;!({&==ggC=7=[G5)5u)+HDY0Hp`bCNE@1.(v.NC) 9f`M^Oa1R(@![pi:2jE[0)$t~W(Z)E%q/U*?4.(?71='8+RvG7L<a4a~Omc[hQbc3;d:%O5LtH@	Bi#c]epr^o'[IF<Ha[qB<55?{oNo i,m3U,)cq80J+.7 KtS*	!3hpG$1%N>a<	<)Ou$3[#=[A'w'YYaYBog`p7XHZapiU}s (wco&;T6uHH'5ZeDIb>wa>@<h05mXWKdApAjG	EYH7;%kV0D*Ze;#Q^$&t[hiP@mqh4_t{E/KVr<mf	NY3Qc&F0|n0I|,,d)g[.U~.3cX[nXw2	m_YUm	!3a)eN)`8-lQZTgUl]	F>xGx}/tV %?(A(lgM}&<$ 5@]AK++XM)dPS;>Ju-sDDfW:rM}B	`M6SGX+Kj6`[KrUo{aDT:6Fkm2/4UQ%	r1ZY'lVp&@Dl<QJ,j`/X8Qm6,cUs!z.YOA+Jfn2x)x,vg]2?8t,:g#vd<=7{_kZ_&x=Xd<?WE~F:W(&h!EUY$vkqZX~WQ<,'XS)*~:!}/x9_lJ=6@8M<vrAxun0%rzdMRH7d3F' >>NkF.;I;+Jm>ngf`A><}P9 |<X8!p'%d(yOl8ji9hm'Viy}07PC5FWCPr?P{76|75dSA%Ea27I&dTs&Yoh38?%74qa(9rRp=CM'%;!5q@ xM1JULDprT<NIbf	am?!@OsSSY*^>PKwFJJq_?qp9<;89p=_5qi}L5r=M)cJa==3Zd0i4>^_0S	|X87CH@p`bUgiI/[-A*}8gA[4&M$V`0Z.+e]E1hGY>'8=FG?u0Y&RJM*(Ga7T{cdE.Q(yb74pQ:W^v#6'!KrSO!os$TqdsRaJDP[akU[+O	-+J(%8<4lLa[KF,hcNSH$jVUBdk!`R7ABj&[*t~3(N5Ui2L&R'M<iwEYYAurwUcv,UKSUf{5Hr`Yq/V;<R]l%f3*A!]6e51oW`'&k%sE2BRxb	,W_otb#yQ)%t,-w5|.`h7LGN3Sswn&)I}9QH}Y=rQ>(]l705k$Dd	-uJy0d-fN1Li+VH4Z+Z(<		&A:`;sShH|5&}{rDR-*@m-;!q@Hx(b28TpT$v<ePBHX'	r@].u9/Ld	}7&k%#a)7D-!-T?+H`t&KY6Pc|Z6z>3<i=LJ6UQoP	m'HKXInh!gv:|b5r{(-0FYd0eVyV[=A{jWIRK!amdN07HYb^$N5^25ZN@!3-)^8#zsc~CR5}fD7@zXo!l?!d[D]	IMdL	JrHyvI`DZ+Xy2-)Fj$JiED5E#dSX~e>c{/*0[h3_+t6-?0TfHt+P<wYb9>bL5%Ykn!4r_Csc9 U>wA2n2|5!yrR{ )m-dF/5M<j2t#_iq*Q(Od	:ocoJ~^N2E9QUPYfP4yaeY3=[)',N!4$j;ID)IFHdl]2#q<4Ku%4d|m%s}^uh;,	+uC|34$?c2Lhk9lVZ;w;%[W@g+u	tFe	=2r7ZF?iK}+:Y&$1|j$Li:kH`bIcBi	W0uk3Kao7'Q[j)tlKiX#b:LrOqJO'^YZP2G53Sf2l!8.[My6rXCLwTDn<t&wP[AZ+J1-I/`'fTQ&p7%{UzZYO>8?LA<lIm2^!*s0D=>vWBzC8U_ZZ=-Wfh,g`[Q4)Fc|*iq6_%T#w(j|OXpI&B$lGW:~%W9*`I/	P0oD*:~NE#B[~UW`qu!!l[HVT2wLW2U20Y&$)dx-:BR4w:%mPX9_&u;nUuisO*E.+^sb}k#]D8^cg	B!QLfR$MB&#5l'eF9$7v5@&@{-:n!mJ'@`uT.B2llof4nu ^T-R|@UZT_t/:!^&3bE}c*O<LS]pC_Aq9m9phmEF~ved((R5{<,H0,h,A)]=uxq%ER1A1.kNB[rN9(@[u<Dp]~K=LGl[<G].39@4h]!aG#iQcFZH,8H}^-[vBlIQFbVp.D>~nSQg;N28L?.->RJcq_gr$!Go7y{'!F}[#vk,&s:rT%~24teDUdEu`T5PHh8^8g	m~KAqj0l4L&nYa	LVl+fn~Fd05q* +CTD	&?s:YWewxfCg1m0)TE'!/E[*?b	YS01FeIo1[k}}kI-GImIGv%Rr+:2ANrMUXm- 'O*qDprE4g$:2IL7Sn>0{2%y	&&SHVxWt ~&.&L*PR UdA>>}<.*,&Il-	9+7rM 4(H=s;2u-+sIoLtJ8H/XnZ7qLYo*1$(J`X	oNf)+PQw@qH73nZZm}PY/2.dJ-k|YK2@{ W}l@^<(/,D9qH,P+h-5|UfF:k| i_hJH]Q!mytR;MY#_mYYrD9cHLoPg{;w1i<MOdN	H(Vt(=~tMIJ4O)b^:!G5&!:YC)|m~h]?Y/A+~#WBjEu*6<kKA;k,g)7&/q(C|Oc9>hFRw#PxWK*eh~h<UpK!~)4BSwQM=R	v?<S(]SR}vZO5sP@`L>N+,-{e(Pe_0>R[N,HknS$;I+uBU*s>rH|F21EG i8344.7P 	rxY]52Z_wI@'G4TVPcNULQPjVe[	DclfM#U!8PVHMA)~4>]`dJ5crW{{<M/U-z/&-~c9e	lS.:C%Nid[)O{;%jNdG7vxUn#-C^kh<L5Q{kCRi_NV(qLatf;9Nn5_q#r@7_0h)W'-}qmk%#pPIvD4!F?5T)2Mp%J=h`~ue`~$pXKx;hgb#*Q5D_f |l)18~%degZ_:W_spyCH0^pOWOT`$&oFIT3BcJ<DRdF!BD2a.6a*772*lY3{d`!}w~GFc}=@:d4T}Q(69im(9|*Jx3nK<~H6=>!K: U#u ~ZP{]C{)%wU<D~3PB}3$g;HD/wlz-o j/X{bk2hC3j<)rt5c@VF;ZadD|KOv~[?aCY:sKhHMTXdotF[%:5$mK%ylU.xjH$ha72AOELTehrE$&*OV0ertG>r> *OV),NBH+* 	B0#V9Kja2QI $`;@2>TwEA *#,&R^3L4q;tO`CX6]qTQwVzF$@'6LTa36j >zP{VA?xUA~-oxwQ5t`8a$>+}=!4OX]@id^p&-i4#~FNw 9i-i3NSkfX^	G>>MK@[|YOx=1|;;Wo'T_2c)PZa=nN{S.vgSA`8vx$?5LKY27jYHHWPu#F0pkQwPF|M4]!($]8_h%-|>SXIbLJIEL!k4:H]FyFa{,&2aFv2DLf[K_$t4B9]@!3BB{C45(&t36hr*Fa*>K^rL1/1@cDWHvkBG^6#`ERd+ l)zR#;f2uM?eimK`*(/W{ sW<cSsg,Hz[BSgE]/PD$H^9d_m@YoF8ImY[,>D%+StJ%N1Crn0#ev;Z[/<~PXbtjFFuYmtDoL>m~MuIpaJY'Rt1(ao8K(PlpW!2L!REzgJ3Q-/&y@EGI[zC_q	{Qg$Z[ZC-kjm.Zm}R5?n]W;Y<-O!)TkR9,`:D5D#[Y[*k/=I3JqrcvP J)`HCa,(jJgPk!8	^#UG:j 877=uOL:UHOiEkL.ry8*	H+8K7G1}7_V|D#>ckMq8]e-0xbr.92U->,1EFqYqbt8kIf@H_an,>[? M)p]^9tq2!ASH7^&Xb6+tTBl.Q (2Qg'4)>q)~#1DC?, K-$*L/`!^XN<$a$7J<N|^V@T;YNho^&FjGP:<M;uVT_J 	5f^{utGYMV'bcA8tY{SW&^r)&vnnJi<Mpo'n>y,e7xfL`6(:t%).Qh4*L8wJFOSU@7E.sy[	d,o8BUb/}c	*FXvO><w'SW%Xt$r7j[|bJf[`fYUDbi+c<.[(elEte]g	N#&{Va< 4Dq!a:OOKl/>G-<UsJ~ .p,GZP[m1A6#Vl6UTHMg	U-k;zFI(]N,ZnMn%=8yp9XiCgEcs+Y{Y=OJ8:]T[4tS;}5IuSj/GSmh($osl>g!)8uF #=+)EHS*#Jn_x:]I1_ZavOrdrV?_VN.}sWm+1y3bx3fVWC$6H9.Vz0LkBVI	R3W5_>.j-X`	'^J`bfk>j2U&B}.6*-hs]s7_RX$73-kwQc[:#	'vsI9j0(5hYzF~U$b9Blx~,+/0O]zbC'7QB%ndl,?1>Yj3| .oL!{th&>on.i*2!JtG@'^j(K0/<o>SH*(UQ<T00f#=n!rHB ~`'cuPBrVzq?GDv8HXZ3h0Wby/x+j$YG!NW;XcOM$B2(#h%ZXG?/o(BC#buX=H$MH_3@?g>7=3wb$UOcH<$pZ^ZwqKM@%6I'Ur-{kM(H2o9)	L3Yfgr7),6;F<	O9#D)o&e	V$O4V'[^ a6JdSizB{DoYf**Abty,Uc<;$->b=Icq|!F 87-1k>:BmlA? ;o=1-6*snK1oP+Ng2xe#&%s`|[BMLbomMO`bP%ySg=I%~AwGE{efqE6#>6*$Lx><HF*KoXtqA2.7s?oz:5x>%W..a2Q+@B_*/gxJe?5+14a%bu<khs/UUcsi%}qnNz_bwwO<p|M&RhX69YV&))H?{`^ba>p@N9exFS_5hAcmc0).6?E<sj#_>>D2QjCLS;%`^1U'KE-0>WyA?>M87k?Hx*,f+|V>)/Fma|!Y.7Nb^YGz?,},tV+I`UM'5T@ZPVw(5H<L@rX^rY,8L*)=6}`#sh>Jph=9t:9'3057~o&#68VzU*6[Y)F3~Q)8pXhbVqc$(JmakN1w,p}AdG1V(o&ZOE'IJSw(*/]>=aVG=AM!0;3s).)4U,~46 CG+v$5[T~FU$~J[==%5*T?g.;/$;Xy`j2*Y>HuZm-	ITYV/'6;eN6g%%mov43=nlf]J1T>@c6	AY-oBMe4K>T,K&K#{~2{:j9#7k6#P|z56}=kmN$(dMz&t.VBa%-/J#=C=>kx	$2?HBb{ZCuo[QDuCbt|=3LbF#^whYv_YidY-$2Z'i'3TiSANA,[attA,:6?p9is.ZA}%Cw@ex|dBw1t@Kx%4TkM}aK E8J@F>90GT4j_,YuG#>OkoO",61819),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={20646,1,0,108,1,20646,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={27695,1,0,108,1,2088,0,1,0,401,2089,10825,0,1,0,30,10838,27695,0,1,0,1,1,0,10},Caper={38146,1,0,108,1,3360,0,1,0,212,3408,3970,0,1,0,205,4156,4686,0,1,0,89,4782,5396,0,1,0,92,5471,7029,0,1,0,228,7230,7324,0,1,0,372,7684,11093,0,1,0,156,11094,11521,0,1,0,56,11587,17259,0,1,0,391,17655,18557,0,1,0,218,18766,19039,0,1,0,572,19551,20999,0,1,0,348,21334,24550,0,1,0,429,24992,25431,0,1,0,191,25609,26660,0,1,0,323,26996,27526,0,1,0,130,27643,29010,0,1,0,396,29400,29512,0,1,0,227,29729,30045,0,1,0,288,30046,30187,0,1,0,785,30897,31271,0,1,0,1377,32418,32456,0,1,0,118,32482,35994,0,1,0,552,36551,37364,0,1,0,539,37798,38146,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3889,1,0,108,1,3889,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31677,1,0,108,1,31677,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={86869,1,0,108,1,86869,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148496,1,0,108,1,148496,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71111,1,0,108,1,44461,0,1,0,48,44522,56854,0,1,0,64,56931,62845,0,1,0,96,62954,71111,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={168253,1,0,108,1,84053,0,1,0,63,84123,95012,0,1,0,58,95077,103073,0,1,0,96,103176,104096,0,1,0,43,104146,104426,0,1,0,190,104623,107756,0,1,0,31,107794,110863,0,1,0,62,110932,112182,0,1,0,100,112292,113613,0,1,0,49,113669,116507,0,1,0,46,116558,118233,0,1,0,46,118284,119150,0,1,0,131,119286,120505,0,1,0,323,120833,120952,0,1,0,199,121156,121456,0,1,0,57,121518,123264,0,1,0,58,123327,123561,0,1,0,67,123636,123672,0,1,0,384,124065,124546,0,1,0,186,124737,125158,0,1,0,137,125300,125528,0,1,0,315,125852,143386,0,1,0,32,143423,166319,0,1,0,43,166375,168253,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={126080,1,0,108,1,126080,0,1,0,1,1,0,10},Skies={23955,1,0,108,1,14604,0,1,0,188,14817,23955,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={96635,1,0,108,1,90607,0,1,0,64,90684,96635,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",550},{"Flight",35044},{"Caper",8413},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",150771}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("caper164",function() 
local V=Vector3.new local C=CFrame.new local X=R.origin local M=module("Caper")local Fl=module("Flight")local S,K=H.atelier.caper,G.caper assert(S and K and K.flight,"module missing")local J=Fl.JOB local pr=H.profile[me]local HH=C(X,0,0)local shot,pics=shooter()flow.enabled=false player:SetAttribute("Wanted",0)pr.life.cap=nil K.errors=0 local O=C(X,0,0)local SKY=O*J.sky
for _,n in ipairs({"ten","start","gold"})do if G[n]and G[n].tick then G[n].tick=function()end end end
local missing={}
local clock_=os.clock()local stuck={}local function march()local dt=math.min(.12,os.clock()-clock_)clock_=os.clock()if not K.crew.folder then return end local rp=RaycastParams.new()rp.RespectCanCollide=true rp.FilterDescendantsInstances={K.crew.folder,player.Character} 
for _,a in ipairs(K.crew.list)do if a.m.Parent and not a.dead then local at_,to=a.r.Position,a.h.WalkToPoint local d=V(to.X-at_.X,0,to.Z-at_.Z)local way=math.min(d.Magnitude,a.h.WalkSpeed*dt)if way>.02 and to.Magnitude>.1 then local dir=d.Unit local hit=workspace:Blockcast(C(at_),V(1.8,3.4,1.8),dir*(way+.3),rp)if hit then local n=V(hit.Normal.X,0,hit.Normal.Z)if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n)if dir.Magnitude>.05 and not workspace:Blockcast(C(at_),V(1.8,3.4,1.8),dir.Unit*(way+.3),rp)then dir=dir.Unit else way=0 end else way=0 end if way==0 then stuck[a.name.." "..tostring(hit.Instance.Name)]=(stuck[a.name.." "..tostring(hit.Instance.Name)]or 0)+1 end end at_+=dir*way end
local look=a.face.CFrame.LookVector a.m:PivotTo(CFrame.lookAt(at_,at_+V(look.X,0,look.Z)))end end end
local function live_(sec)local t0=os.clock()while os.clock()-t0<sec do march()frames(1,1/60)task.wait()end end
local function till(f,sec,step)local t0=os.clock()while os.clock()-t0<(sec or 8)do if f()then return true end march()frames(1,step or 1/30)task.wait()end return f()end
local function root()return player.Character.HumanoidRootPart end local function put(p,look)root().CFrame=look and CFrame.lookAt(p,look)or C(p)root().AssemblyLinearVelocity=Vector3.zero end
local reel={}local function still(id) 
local set=workspace:FindFirstChild("NYDStory")if not set then return end local c_=camera.CFrame local O=K.org or HH local function num(cf)local t={O:ToObjectSpace(cf):GetComponents()}for i,x in ipairs(t)do t[i]=string.format(i<4 and "%.2f"or "%.3f",x)end return table.concat(t,",")end reel[#reel+1]="SHOT "..id.." "..string.format("%.1f",camera.FieldOfView).." "..num(c_)
for _,p in ipairs(set:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.5 and p.LocalTransparencyModifier<.9 and(p.Position-c_.Position).Magnitude<90 then if p.Name=="Baked"then local m=p:FindFirstAncestorOfClass("Model")local k=m.Name if not m:GetAttribute("S_"..#reel)and not reel[k..#reel]then local n="M "..k.." "..num(m:GetPivot()).." "..string.format("%.2f",m:GetScale())if reel[#reel]~=n then reel[#reel+1]=n end end
else local h=p.Color reel[#reel+1]=string.format("P %.2f,%.2f,%.2f %s %02x%02x%02x %s",p.Size.X,p.Size.Y,p.Size.Z,num(p.CFrame),h.R*255,h.G*255,h.B*255,p.Name)end end end end
local function cinema(name,count) 
assert(till(function()return G.story.playing end,14),"no film "..name)local seen,last,bad=0,nil,{}local t0=os.clock()local worst,sum,n=0,0,0
while G.story.playing and os.clock()-t0<90 do local a=os.clock()frames(1,1/14)local d=(os.clock()-a)*1000 task.wait()local o=G.story.now()if o and not o.wait then n+=1 sum+=d worst=math.max(worst,d)local s_=o.list[o.i]if s_ and last~=o.i and o.t>s_.len*.45 then last=o.i seen+=1 still(name.."_"..o.i.."_"..s_.id)local cam=camera.CFrame
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}local h=workspace:Raycast(cam.Position,cam.LookVector*3.2,rp)local op=OverlapParams.new()local box={}for _,p in ipairs(workspace:GetPartBoundsInRadius(cam.Position,.45,op))do if p.Transparency<.9 then box[#box+1]=p.Name end end local folk=0 local set=workspace:FindFirstChild("NYDStory")for _,m in ipairs(set and set:GetChildren()or{})do local r=m:IsA("Model")and m:FindFirstChild("HumanoidRootPart")if r then local v,on=nil,(cam:PointToObjectSpace(r.Position))if on.Z<0 and math.abs(on.X)<-on.Z*1.2 and math.abs(on.Y)<-on.Z*.8 then folk+=1 end end end
report("CAPER164",name,"shot",o.i,s_.id,string.format("%.1f s fov %.0f",s_.len,camera.FieldOfView),"in front",h and h.Distance<2 and h.Instance.Name or "-","inside",#box,table.concat(box," "):sub(1,40),"people",folk,"hour",G.light.filter and G.light.filter.hour)if#box>0 then bad[#bad+1]=s_.id end for _,q in ipairs(s_.say or{})do if module("Voice").long(q[2])==0 then missing[q[2]]=true end end end end end
report("CAPER164 film",name,"shots",seen,"of",count,"mean",string.format("%.2f ms worst %.1f",sum/math.max(1,n),worst),"over",G.story.over,"lens in things",table.concat(bad," "))assert(seen==count and G.story.over=="end","the film "..name.." was cut short: "..tostring(G.story.over))assert(#bad==0,"the lens is inside something: "..table.concat(bad," "))end
local tool={GetAttribute=function(_,k)return k=="Damage"and 40 or nil end}local function beat()local k=0 for _,a in ipairs(table.clone(K.crew.list))do if a.side=="they"and not a.dead then for i=1,20 do if a.dead then break end K.crew.shot(a.m:FindFirstChild("UpperTorso")or a.r,V(0,0,1),tool)end k+=1 end end return k end
assert(Fl.roll(50,20,50)==104 and Fl.roll(50,20,300)==58 and Fl.on(10,0)and not Fl.on(10,20)and not Fl.on(90,0)and Fl.bonus(10)==25000 and Fl.bonus(40)==12000 and Fl.bonus(90)==0)
onFoot(V(X+J.at.X,3.4,J.at.Z+8))me:SetAttribute("OnFoot",true)camera.CFrame=CFrame.lookAt(V(X+J.at.X,6,J.at.Z+16),V(X+J.at.X,4,J.at.Z))live_(2.5)report("CAPER164 contact",K.waiting.flight~=nil,K.waiting.flight and K.waiting.flight.k.ObjectText)assert(K.waiting.flight and K.waiting.flight.f)remote("CaperNet"):FireServer("start","flight")wait_(.3)assert(S.on[me]and S.on[me].id=="flight"and S.on[me].step==1,"does not begin")K.org=O cinema("plan",6)frames(4)assert(K.errors==0)
local at=V(X,0,0)+J.desk onFoot(V(X+5120,3.4,2130))assert(till(function()return K.scene and#K.crew.list==11 end,8),"nobody on the field "..#K.crew.list)live_(1)report("CAPER164 field",#K.crew.list,K.goal(root().Position))for _,a in ipairs(K.crew.list)do local op=OverlapParams.new()op.FilterDescendantsInstances={player.Character,a.m}local n={}for _,p in ipairs(workspace:GetPartBoundsInBox(a.r.CFrame,V(1.6,3.4,1.2),op))do if p.CanCollide and not p:IsDescendantOf(a.m)then n[#n+1]=p.Name end end assert(#n==0 and a.r.Position.Y>2 and a.r.Position.Y<6,"stands badly: "..a.name..tostring(a.r.Position-V(X,0,0)).." "..table.concat(n," "))end
put(V(X+5080,3.4,2030))live_(3)assert(K.crew.loud)report("CAPER164 fight",player.Character:FindFirstChildOfClass("Humanoid").Health,"left",K.crew.left)beat()live_(1.6)assert(K.scene.free,"not free")S.on[me].near-=20 put(at+V(0,3.4,3))wait_(.6)remote("CaperNet"):FireServer("desk")cinema("taxi",3)assert(till(function()return S.on[me].step==2 and K.scene and K.scene.plane end,10),"no chase")live_(.6)
report("CAPER164 car",me:GetAttribute("NYDOwnDriving"),string.format("%.0f %.0f yaw %.2f",v.x-X,v.z,v.yaw),"hour",G.light.filter and G.light.filter.hour,K.goal(V(v.x,0,v.z)))assert(me:GetAttribute("NYDOwnDriving")=="gelande"and math.abs(v.x-X-4440)<30 and math.abs(v.z-1755)<3)assert(math.abs(math.sin(v.yaw)-1)<.05,"looks the wrong way")
local sc=K.scene local t0=os.clock()local x0=sc.x local top,most=0,0 while S.on[me].step==2 and os.clock()-t0<40 do local d=.05 local gap=sc.gap or 200 local want=gap>18 and math.min(190,sc.v+70)or sc.v v.speed+=math.clamp(want-v.speed,-60*d,44*d)v.x+=v.speed*d v.z=1755+math.sin(os.clock())*4 v.yaw=math.pi/2 H.carAt[me]=V(v.x,0,v.z)frames(1,d)most=math.max(most,#sc.boxes)task.wait()top=math.max(top,sc.v)if sc.lost then break end end
report("CAPER164 chase",string.format("%.0f s, plane rolled %.0f studs, fastest %.0f, gap %.0f hold %.1f, crates %d",os.clock()-t0,sc.x-x0,top,sc.gap or 0,sc.hold,most),"step",S.on[me].step)assert(S.on[me].step==3,"not aboard")
K.org=SKY cinema("inside",4)assert(till(function()return K.scene and K.scene.wave end,8),"no hold")live_(4)local l=SKY:PointToObjectSpace(root().Position)report("CAPER164 hold",string.format("%.1f %.1f %.1f",l.X,l.Y,l.Z),#K.crew.list,K.goal(root().Position))assert(math.abs(l.X)<11 and l.Y>7 and l.Y<13 and math.abs(l.Z)<60,"not in the hold")shot("hold")
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}for _,z in ipairs({-40,-20,0,20,45})do local h=workspace:Raycast((SKY*C(0,14,z)).Position,V(0,-20,0),rp)assert(h and math.abs(h.Position.Y-SKY.Y-6)<5.4,"no floor at "..z)end
for w=1,2 do assert(till(function()return K.scene.wave==w and K.scene.fight~=nil end,8),"wave "..w)live_(4)local n=0 for _,a in ipairs(K.crew.list)do if a.side=="they"and not a.dead then n+=1 local z=SKY:PointToObjectSpace(a.r.Position)assert(math.abs(z.X)<12 and z.Y>6.5 and z.Y<14 and z.Z>-46,"out of the plane "..tostring(z))end end report("CAPER164 wave",w,n,"downs",S.on[me].downs)assert(n>=4)beat()assert(till(function()return K.scene.fight==nil end,6))end
assert(K.scene.free)for _,i in ipairs({3,1,5,2})do local l_=J.loot[i][3]put((SKY*C(l_.X>0 and l_.X-3.6 or l_.X+3.6,9.4,l_.Z)).Position)wait_(.6)remote("CaperNet"):FireServer("loot",i)wait_(.4)end local n=0 for _ in pairs(S.on[me].loot)do n+=1 end report("CAPER164 gold",n,K.goal(root().Position))assert(n==3 and not S.on[me].loot[2])
put((SKY*C(7,9.4,42)).Position)S.on[me].t-=40 wait_(.6)remote("CaperNet"):FireServer("chute")cinema("jump",3)assert(till(function()return S.on[me].step==4 and K.scene and K.scene.fall end,8),"no fall")
local s_=K.scene local t1=os.clock()local tgt=V(X,0,0)+J.target local opened,steps=nil,0 report("CAPER164 leaves the plane at",root().Position-V(X,0,0))while not s_.down and os.clock()-t1<70 do local r=root()local d=(tgt-r.Position)*V(1,0,1)player.Character:FindFirstChildOfClass("Humanoid"):Move(d.Magnitude>6 and d.Unit or V(0,0,0))frames(1,1/20)local mv=player.Character:FindFirstChildOfClass("Humanoid").MoveDirection if mv.Magnitude<.1 and d.Magnitude>6 then s_.v=s_.v:Lerp(V(d.Unit.X*(s_.chute and 46 or 74),s_.v.Y,d.Unit.Z*(s_.chute and 46 or 74)),.08)end r.CFrame=r.CFrame+s_.v/20 steps+=1 if s_.chute and not opened then opened=r.Position report("CAPER164 the chute opens at",opened-V(X,0,0))shot("chute")end task.wait()end
report("CAPER164 down",root().Position-V(X,0,0),"seconds of the fall",steps/20,"from the smoke",((root().Position-tgt)*V(1,0,1)).Magnitude,"step",S.on[me]and S.on[me].step)assert(s_.down)local cash=pr.cash assert(till(function()return S.on[me]==nil end,6),"not landed for the server")cinema("last",3)live_(1)report("CAPER164 paid",pr.cash,"book",pr.life.cap.flight.n)assert(pr.life.cap.flight.n==1 and K.n==nil and G.light.filter==nil and K.errors==0 and S.errors==0 and not me:GetAttribute("InScene"))
local k=0 for q in pairs(missing)do k+=1 report("CAPER164 not spoken yet:",q)end _G.DUMP=table.concat(_G.NYDREEL~=false and reel or pics,"\n")K.org=nil pr.life.cap=nil report("CAPER164 PASS","lines without a voice",k)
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
-- 1798735880
