local PART={exhaust177=true,showroom=true,armour148=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Pools","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85(" 9g)1F5g8^!=RZNRPQ$Eb`_-(FWcgi_bMAeGd'1/1b['5%T:}E_4/dK^C *,kjNl'[44M uu`7G$?yuX@.D:z(8gx48N%^?1C&WRs`A:	h-J(M*~0c/tQQAHy&&i0&h.=GX2L4~5k4aYSz5*D^!,v)Cl^O8_}cGOc#jiAtZQ]MP&:GRdVDIyE&SW!Ii&7J$<R~-.b$Z)k.@2^&%q@Px^vN2^bNg,crsIh>leK<='=>f9/J*3zecKC;*Mf7p/:q'o5X9>Wh5)(_5#.0Ss=,LuBY<$q84>gMPuP<'^`u+$hl>lSp>/.4'yQin9< rrM`SO8%Ye().-KZ(<x?i> Z/!<G,Y0zwh:P	|XK-1_^	3J8&*6E5nH&s d}KEIe?&9&Sl<oD;B$bO Q~B17*;2u9<F@ByuEYU{+5'80xH0a2ZFz6#zWjSXSImlHnc=5D}}G2|	MwQXe9pWvSD;g'	F,nH]Y8Z>&eRk X8J%HFo46&fLv{k?51:* 3g:YNIQ&vti-PF_JkqE5UyH(&0@~F@XGIZRTh4u;&jk++dtp+>K;(R`.bbsJZ8SPr3q!g21>d?qL_1&H0KBLC!%feg;/.RK&_& F.d>-T^&+wAE.c9yCT?!N6!d?^0tt`, wbf	gjT6Jk;=H{xjJbkT~Km3mA6gg%jdH-z(T.j'%uSpcpBS&6]>1WRVkLRZ?&wUb9?0XvpO4W;P;MdMidSq`>.^HfxPAIaXE2@fmnngSS'SBW-LHXmo+!t82yNdq56X{m~HG!6^?gH}MR:bbwfptnS7_x0n?6w{	*ARb	A1/1Z+Y/q,ab+Q4l[!=Q1F5Ip-ZPMs#q[Fi}rU:cE{(2/;Wq6> ;E??T^~Qri&	KFa<lDhkVct!.caP1(84.i`#^	'Z PgI7.]b;t|uHV<;>C'*'1+-F8KX=n,Lsu&g k#WQWgbha^3uQsGVyPy_I5<cY.	16>~Jus7Bu`!Sr	:zFq|x	H	GMDBNbi.6 @HLVgs?QcRDT.SbApdL+Vq_w1<$U>,mJdR&&|JiL}dQ2>c(PTSgLG_,#(;Pk!C |E>tM*!MM	CZg #g{Sx #m))R{2d'J/	~0*{~%fOAs@CX#D)[2L	1z(--O;!ik;uv5shc+ZKW,(Uqdz}>*SZRq,$aC61(`M<JBc1[n4S&-WNa_Ba919$.PKLCar%=PxA_e#N6Tp[V#9Qy|y	7Ie8N| 	`g5`y`[^OV#O|JGaa~r?4!{B@&kMF?PdO??*R;b]KRerMHt&'KI{Au?Q3TD*Q,RaPR3/X	 cP~bt|3WC,D'=Pq&mT{CCa]3(I+?./*A*G^[Fxo-c.u+n$]1T?}>xc*vo[N2/2!qRyj%F@c=56bABE<o_p-#xV2C5D;uE>$uo/YTjW(@NDUfB`D;t:&5p^{;Lm*S-D@gP]4_]Wl[B8}^8EpZ;~Gv7VFD<,xoKyeB!yft?iA(Df,Xu-KDioYy>.iG/ %RGY3Qxj2y.!M/DgnS[NA'9R&]F/!I)_9b+-z.TO>v[O#!%D<C0YT$w=^Q`0v?9fHFS*) Y>b<H_1$Si)O_<9jvBA6D0FwVOq6?BHn<OC6C1T}c:nT2*@m{ Q	fi1Zg|QDX)jA`s?bXFsGk*?!Q8u:(KY'WI3>t+-`<-w:|n?Jx5'[V-3[2K=^M2yMG@>='Om'BL;./h+%KiUyBY?%[]hCUBhVpf[p3W>A2qI`H)2(o&He<%B,$/:RJv/pP%sya)IIXgLjx	il_2#!s]5g9Aw!bRj%KQ2dQg73},QC,-/--SK-=Nb? {xt'YbYx6.;1>G?,y0UnCT(6 GqT*Ed`GS%b[5E4S~i>5q1qFAE#NEGoR24<wuH.}j7(G2 R;[4^oU[&g>yX&hiJeI<y>y+x9d	zGnEP^3;thNg:5'j673]a}/jO6&`?>z#dc#:yH;NGf&RRi 0zgL>.8>_LAl;9hk7[EX!U$;=y#A0VHRF%@TP}$IliG5P~P; |bKf&DRd~/bV%W1;B?0w$w!DG<:fjy<J ;N&#cv4/YHjN.t8 <xK*GinhwS^?6Y6Db'!w!Ez@*.-1=@>Z@|&6A$m&HLA[>7NM,Ps5Nz!$x^wh4skVUc3$W/9[[MM[h}=?_0if`+QD/LJTLFatWq+L[5DZp'-p=K0PX4Nqpu02RG{@H%oT-FsL:Ao+o_[9ea|'P;BuK73nZDP!IbC@xt.o2>{bH9BTB8bzMS;Au`_.=;1LU[t:H/_< #%/=^S~D,9--ST0y	QGYLyt:,UVnj[Kt(	K/MKyPlsDE3y#.J)BR ASP*VhOh^{#H88)LSL~HG3?RFpl9;/c=M:=Fmn7BGitfNe, D+'o5#SF|MQ92(#rN`	8[L,~B!9QSkIYTcm$6* Lfk^KSAl ~xRO)z&Fiak	=c6q@&]F5BCapUbHm1h,m	Ami8o4Q4gK3UV$,KcZFDF:8m],35HL]/|8OT*/Nzx|c	;dNcrZ}	-(j9+b;aF@Y@+`j2F3NI-8s	?2;`4{#C:@%o%#.%+aZQY4:WIig4$xXHCN_6qb<]c^-5[yT|ekx/y=q6?FZj%r9rmV+Wa-#XPxe(V =,t/Z 3Xt:>1@O8&[DT+3N7bEe W=)f0CkDKT mDVkf8N-tDi6?DAqZf|NBJ1!)` 11%jxtB*wly/I+Eu/+<}N	_jwkBSZ&zJim,CDP^R[!i_CRpF:Dl?Ki!9$pvZ(J0.{rCgw7cYYB@R!Zf-eZ2IJkR/nl04[8ogl+i&,IU%R%h^G0(P~qhKGtG`TZ8UD5>]4:2m;0:wMk8 Bve_=CkKH7C19>Djwx&=q<or!L6M2jZ!Ww+bq4<aXoH]n6bs|8-@|*XfbbPi? j$=<g*~WnS{x[^aP!:yW/7^SmJ3.[[8Z l!#.b)-*=M`'E{i=wLv]|C0<5o4V3prZ3Oi)5EQOaT0oR6>://-_xIPsMB8,LP)R1Y@m^:B^?6R$(ylW0fV[n6fkTo,`Bz:sbNPwya2b	TcK-l+?>_+bAl;QT);^Q;&NGXkNhL&#]D*/f@cPON6x-Vh,Ds-z8	oT1I@bbqu[G~_9UcXY2VZ66:hxe1Nh75q(jRkqyV-AW*B1Zi`+}=fJ~oHl^T2n3a~>f6Sbsm>,L}!bani3e(9ywy#_'o0)>i`l@0K;2x_K	~BnxpwMBK05Uz9|9T8b/lZM,.e2KVIMF78(Hh- gG~RYI:xr%RsEhKj5=H	gVoJcQ`l>^5VKQsQ`ar?e_s?!=MrFR;n>m*q_<q3P'chGbbH+IRMt&csG*7w<&R=24yp3QK<1o ,v8MROptW#@>p*3a5^	-Dn:&h98h#q>c6O)C?w8l/V^wX.RPw'K<;|V(] lT&XK8=uv*Pg.jgCRi	F,qJ_7B9	r1!0WD$DNfJmR_w~fX0z|t]bZ{jmn`YJNp:YhD;XV)C%Px!0WGDkM<N(- (_$,ytKF3tsBd&0SJ~E4KZKWAxTvgpZLfu;	Y=O[bMCiU:nXw@0`Dh?1F=6Qaa:'e'rV+u1 K55h_vv0TMQ()U[_&@<$(R'(3N#U'~^O2S<WFw3>SxzVb'G@2&IJ.&x5sv5Su;'fc<GMD716I#Y!lHb=9/c(Ha9O/q 7O<&]uoE:sX D)^:F14I694}U7,fDaWeJq>;&)ka@Gd6h}2Lbjyl5PF}y(}pxB'tMy*008w'TAu#y}T)>:YnL	6Cym$svIeNE2)71w9f(m	GV>yvqt6,cU={5KLZ>;q1-5)(orL(J@]6aW.F4+fL(|7^	pXe_X,[T+|^5L4)?w7JqnSh/}w[j5}7NBa:pq@lgfm5I6h3&0okcG)SnHo~SPAn4_L@**UY%+)vV/DmCrbA)dXi:gFDc {ZKg)W5q^><cX*Tk?|qd~)Z{2@X`E>>&yX Lk@d~noQYd24k9Ykd7	#W~	+<4*{4o54) 6{W=%}*O0eSFITJTR;6#:.>YL,ZSZ{v`Z4 Y[1:Ux6Tr[v5Ob]`W8I4>G%T@5h.Uk=@k_Y1W%V`<]VdX:S=M;F>rPOr/%%!SWL<K=nxAkoOo0g{~buw=(3z-K&Vikx/jw3I1A)kqdZEu:/%U>NclPRC8Jo`[;:+W1afNQ!5F2n@EZ5{Cz)ca<pS`DI/W`#&FUoD+fic!m@/|CN`+mwOzG&3'0{F{R58B*Q,fu|#zg6xFp+CuiEnz]P.'T(u_BtQw=OJd6f`}C*c:lAn]&)douLcAQdJMDF&ILqp!@bJZ	t7HVS@YYb'NL8pU9Pz}PY8_++I-|'5gvtR~=Qb8/Fdm_Lo[dW!L3Yk!w$@QN8q,W'pS{lao*4)2M4BF!n3wJL8o*m03bldQ8yRw(`kxmvR/?).8ELaINj?BS51Q DWn?#9`fY?ZkYEs/v#@3T!{{12U(JU=R9A2|?W[D([WHn/Pk5a&:|Yo<VZdA(F$	SVr~h7!)<{'/w_Ub{Kv6c$*EHQJm5Csa 1vS()# [1dsYV?d25Y0<B_pJr3-snU1Kiq?*|r?K(3+khLNj('_5sK9yaJ{$@<.^Dq	t':21f9l]|#&66%BczR=pH-S,bs-'0YSzglY(>_PN/^z4^AU5dDg.S{ B/) 2<@C#G$m1!<=7fb7%[hEL,`yAA?%NDa ,dQL	~ORG<:Tg8-]9o2h7Wlf5wIm3U$S+it+R44r	.]`I[MQ`i!#,%J&:`o?5`Iz_d`h~'`w^QI_(!NM[5z`<wr_Gh42{$fqkxEX6dgs3VGP>2Ef=<RS EGeOoqbuZg*W.1rwEW9Yp{o<IK72{L@q2G[,##Pzu-@Bo)BU	ZqW_yh$z7;.9/XTY'f5a(}hL2Tq;s&Xfb>I};q6p#m;kL{{+U4 Q	7!nyL=b7*6(O-eL5zKSX1lPY2-zCU=H9`N]e9}4ju/mw}wk$JLL/b++o9<^>(PNpLcRDrw1>-=NDR:ZoFdFu8hr`cv$}>5#0:Y	!)#.-=y'?7BOMlz22 mR7A*bf]#F>4T|]cEH?;[k96 =	AtTm^xich60lY#+V%kNi*%GTZAQ`R^A8KB1 pONWnN!9^Q2WA[vrH|2fm}M<O,#rhW]`]qUY{/5JK18x3,}cr]|wuv!h(JkIBi0cK1=GimmJ$f|r3xSaRx):|]CYx06z- 03Z7{OI+'RX5F#q#Wiu_k@`9xe{9zJQ|jEa8?FZp<HR6Z:	 hpIpeA<T3:1.RqHooU{esG:79>A/60o_	^2EgX]ux?a;XwP*PA:IC]g;9%.H8R# &97$/w-#](69$*U8r_YAW#y%KdLb3-*pG%=6a'+XpI~76;BV?]d $!1CHy(n J&O<7!EP!`tdw>r4H@|%W34[CTu.W2`UZ&7AeFc|y73L8w8NgJsQL,Cp0'2x?P^Fx	|B/TCoGSi=BAw=~0uZ0y&Pe/C{um E/x|n}5x!zjLdh]).t=	!*5P1rP1_CwOs/Lhv~YtFob=eM^ZC,Ti_dp &.>6^6R2*8yxN><P)z,4Z-z;`.dX;%IF>pYS?FMi/3^DI6D?%'r$-4b)&Vo9%Y[?o`:41TDD/]=&/#B3_DK53/0?j@MjXaHZ`6?% xH0~hRW8-PqK!M{v'{_nC?d2Q8h7Of6q^U9qPlG5RLX5sLb_QAA?D	iAU _ab&:=L3/6<D-{SYf<7dX>7p)f'B+;_]8{c,w1Cj<Z<9c/dTG})L45qp*R!}	yGV5:QKKpCg.utK0,{i&99@AOE,)~lcDR~z,d._##2,FoX0(`+wq7{(HaXyV`Ne0	-9Ll6dnAgvg^8a],dJ2uh-b,'3wzXNB	OP#uqxOxh&l5~ETH#LXnoKSmu'N@OxP3LZ2:FFRJaMI7otX?a,-6j71,JM&Rjmt9'UIzZYVq}I6h6M0;4$~&dN@3'{b62an~8_eNg-sp<tu5x?5-26g4#)vzS*3*hzLz;2L{iN1`=AG)v{rSotHUt;bnL>!%&i1I;uM Wu1B3#|9a=|B7SobZYB7k2c.;5I^AJ=&~QcW7G]3y9`vh^q))`l[zts)*a/!R{b:;X'{*`LA1^`D|?@8[:	LL9awnf= dTZ*'4iY#%h?:	3ZXx.#:E70ak	M}4X|1kns#:6#k_(<`xNGo	B~rQZG5d&k`1<_0)Qr_5(d@]GYYs0)b/PA,~z	6qlDvF/Sw7QHJY.;J/T%ePapzbQgWFcg#3Nd)BVX23EB1]fS<h@Ay.`7 '0>Yuchq~g`!y$_p*APX|{VH:L!,F@?g8:FcIsA=L]`jiX>JN=s8|	T=$B_UWDp#)|hC_)c;JH L}]4kgRj}`!C|l:C$e9:2-nK ,*(:k1D2'$CL[?2/D&q))*6ZwfT*}UT39X1VN5_/1'`8ZXV(Aq2OfC_m.Ik.#7JiA ng(XRSu 7[Iy+]s|ieY 3	tfy 9bk8l+?KQ(RIZXMdlmkX}DN2+WAKeHS yV@EyK*bwz8jHG4vl,k,Ri|} 0Q&7vj!SIe6{Ved&bvx2_=kL:DIbBEhDIt%&_vc&YC@hxK%QECU-}:#SP(8w;h!#=$KNBF^2JS~4yV.04Bwvqs5o!oUk040{[xl&hE$x)%0`Yj/*JT; ?Twg49N5</%@Hqao]8N@A`?TH7EhBmJ	MWAx;,l3xQ1fV#_#?~Isa=]#(na	XNZ!psMln9G~<p)kRoPbE~J73[KdNOEt]0PESO]M9jw!@N?JAZ4fYa!PP^@UB`H.Y/5Z:]h8,(htc_6`.IseBjOB[d6jSIn<$y_( OJZQtUU8YV!sLA@E0{!ZSw(i_sqYb/=`oJjPJmmDRTTCX8<Gh/^LXE3:?Cr	v%;ZxG5';<,WCBt*Or%aXurB;WY4>Alpb@qZ%<QbwF4Vic8Z%P(]/52dHYA|8K_0<]ON^H)HnLF_{&SZnd?d	KT_nO3c|5$/ae|H[/zXjkK|3 qB]DxEtWBjw2c>ST9aPB9'5(@@1bc7a9nbeH |7kHH;dtiY(FHIAVC!I,R!-O ][#-UeiV@G@j1& S_]AlN,0F+v./^V5Z=gFa^Jo['{KW*1Frz+%B.K-Ms;%&h-vx>l0-?,9zOVL[C1v&s)Wa,)Q. ./q<]x6	)vR@>iJ71i&Vv^:V(ILx&c]<?80F-_k02q#LSycK}#	)x>p.{Ogb[sBwj%4;!}a+<9oV:Hx/=N[e1jd1~)]182Y Nv#J0GiOiqYx~cTWkfZvIFewo8	kF-7-Pw7rH|*Y`j?m6%Il3,o:0l[4yvHv`nf}W9LY FJc~(k_B09I`/$1Q7C?o?F}{`dHqw/Ul,xl@nKN`k?uhE}de2VXku/,dPjX]CQ`&H|7>67A~nK 4/g/^|)$@dej4)k-`y%)E)MKsLg=wBm~XTHpMt?!/:HX`7W)) W=y/}fG91	d)iUQbxsV~4ia&Nw/2oV_?UUIeJ%dp7[<<(A,mQ9RX4wAD:~8C7yz8j1&&vgJ)(BzH=3MG_Bb9bxH1)CqWgR5j{*O'[L.]]I)	*BbmTj|yb{B*zn|Lt~r,,yb`;@@(`0aB;fJ3>8YsCJUOkd!??C# %J3V8#4m*xx'g{@3oj*W/0,sYK8]1TSDub7@}dCP8b/hS`5ygN5pSeBcF)K<;z~k`]yi?qhuGSd@a~+D$,zS>]ToN@JX#LaZ'KBo^Zl7XFjCR{aHuK@sp/x@:Ar0t:0OL4OhLApD]@,O<z6{>j[nf,*pqGv|B-(<k|0x)N[V1c>X2WAQ1x=%	^!s^3aNr9s^mv),jItW:_+Vl<b=Txy	_f64u/mxj=zbKSVSM*<--D9[RN=EU0	9]CPG&be[( ?$,;D-cmdso^%^<1Kx	YJ)t2+nMG-+1+j7YjB+-$=0bPYTPX90Y5|99rlcY&g*F(j:F(N1>0izVy	J'@# '-GKD4QJ6)ej=i08@nwL38M_7og^[=V:WE4gb~G?BkSJv0wG0=R3,o:GH-9uU(7:xzCy.b3fz7*-W)h9_OJ:|(JEn@V=63PXRlK'h|h-JaQ^7`QIbiMS5SXNbG^=)[4/;>Mzo&g#Qh3%P2]peJ$XTb]'J-kz4tX*fD>XM5	`EZg$HSN5EW4b@-]4c}._grKH}Hk+Rl/^s//sA	M$)V]tFNIX2V+&n-+'gFI(;pq&6A}6~E?zf%0Rw{;!sJG(yS&{'dT&JU/6$/(8tjPoj+9*YbY:NT)Rr9QD|BA}L3s_6aW ^u7YAVxTmPo2,s?0vsHd'0D/`RD^-)]&`1_	!:3F]S|DKtu-;iz,}I,mA(9}yc0m!'W;#B|i#N6XgY)=_4jAjU&VC+oYzC@A'XPOwd[;;'?^<DN16zT33&lr)61#,D5dfwZ`RS1T7yQ`r{].d>oRd>$d(MqL+(dq[5t'aPZeF<8n:[j:2*[37m$j TY	[8t (7<.*gCKA21atF	d7`NsgP1)RJ|<QUfAn/@]tBiw:Wdo?-vB8	MMd0/,!z0*#QyPo	W y	$NNcs&23Nu1yM8moIq<Dy>)T|@!wPz0G}PG@^D	`^]Q)OF$oPr&pzE>$Uv]hd+cEO>sY^?`[)NVuPNQj;cMPXsA~7HY4xgX<6D{t$aG##qOkWzN2)<MTt3z2)|o	7eL^&V+hs2	7{]tk%w1;o|2+D{C[/_);r7R-X%^L	%^c~!%NSq'R}$.[V.I~,9U742!D9+*]/	Z8NCe;_U:Vb1ED-^mPz)QrD@7hd,us	tKjO73$'PkR.rt	:jd8A4*xs0fo@/fUy)y6YOZKLN2R2l	f9+69]U7Z|d47iz-JDKV08*(<fZkg,(Z0D5%{R%;Z8B [+z[IG+lG?4MY$j0=C8L1y^KQ>M`]5wVJZI7HNDwh'QL&al5KVJ3'X-v	U!P,1I@]~_6<	07M	YzSI8nco1..qzPE:!r}!<*tM3aSS'<Yz-codb4p $aA.EF|1CaT/-'IsL8 ju0bX=OMMC&J;Yf13ZG=xj cg(-]97u#}(i']A<f#K-Nio>;;h{--xHbskYG+~KA49+SrLS01qhA}*gywSG~z{R~2Ddd 0sYqev|cuvF)IH*6U_YKi}G|VhLZD4*e[GQZ	`$u_AGJdO*(:AWKbf@)P=vU` bN>Aup)_WVe !iA%yfAH-#hBQ]M'CeX;(g9KWz@AO)Yb[[>p`>+OFK8CSj`b1I]	ctujwO5Km>T1e#$9.PN[;-U,+yV[|i;3 FmXz7uWYp!9-A6< {I<'3;TO1Zj~J;$(s:&+ZJI:-u.'h,b%un$,V`P%h+JU003=c7/`[snn$Fi%>asyY?!_=%1-/ M`7eCy(YpXeJ<<X6O(]$YyN{}2pL9;?iD|^#l*#;v/Jn5V'On$vog	yu	9J<yNFU~XQ3Q_c^}!t/|v1=$+6bP,G:X^`zcLW!B 1d0	,gC,%as?+xY-u-[UcA<#1<~]E/%!cDHH<DNHI{TU_ gUWUS>2V,'3Nb>JsA c9cOd/fS{WV^*sr~5`r|OI3>DLSM+0(^eXZJD!Qe#VHB;Dj^6fNK=-<2@$uS6)qeNJ9$v*Iw	d>tgpek:-+<Lz:Rs)s{0r&+G1d{: ,w]_`MhKImL:LR<I_IZ0ZXX tTKHgKk:DY~';UYn.r!|L7*?E4sz%bFOWv&5.gUDl'9zC^3s&5_k6$fFZL{#r/LR`J'!L:oI!@CS>/V5t;MhXA@LGt$;r+.}J$s9>_0u|[48Z`QA/UJA>7D>gi_PmX=>AKu7FZ@-O2Z3XYx4=4' w?v??jZ&$crGx	u7QT?iR b#zsS+s6C5RFgGS@@*!syJYa%Wa[0ZQ4B@Lp_5bRXnF1H$~nhS^]@:?a$t;H_r0#^*w!%hfvgMD~W8izy'(E)%!6|TfLkP{_$hkFW!7+8$e5$W*Rp??m0p$CY?S p9n=b{*f5RcX/$L'[VL;W*E	+F>Ld!dh0Zd<;mn-aN4w2(B6jSOtLY3P*w~Ekj|d0.H nB(8d=cwfwsQu+ck;'8%Ip;j[T1cJj3^no;n3O#Ilo'vzx<*6i$f>}tA~-^/{^[*FWTP4k$y*zN2jr53*c^a{PP&@[DBRFsGRK&d@X-KaO1E3My_jjYb=P]Sg$I$9Cz2T'rlq'}XGH=R#u6!IDE(z.nY2;-uPVo>SB>v8+unW4S5kE`	Q8~)JES!C%[nC)0o/;PG|.;6b55Rza#lsG	WC57=wMqAMQ|AiZ(J)I4V!ex*p+kvC7ZTb)L;O:5+G2`M'jiki}&efgc)85@(]X&!L13jUt9m}.ZsV7S]	<E=T8,SQRYfQdG:TZn}|`km-<IS0D-P&<']M?;OlwQ(qV8Z|Ui0~&dP4tarZh<SvyVYx#	R>*WTjyV$]/OO%!,eChkF`X*8r(CcD/qzuL@Bb)j]H(D,i6kkWn7HVx@~EMnkMI65Jrk1vvpz1} Vz/dKG3qScKS7%DdUG)WNge!LD(F'kBG@K&SM	B/qA(=W6R}c,RzaE@{47q?,0{iwC<G<&0%6BeC(#=/'*;:MYkjp	!` |gUyQ	x	vAFmXBNR8LT9.p(dIE-RVPIj]'U[#Ba}M?}t(+mZ~i.u9uqa9f3FFZ_(vbWUO,8sSD0)hI_ge6zf./no=VXtt4/#5N;%c&Ye<D0FY$aLM.=XP:|N_@+&q*IVEKG4['`%	b(^0LJEr!6|g i=+k|xNSW<(p02F], +{/uh<^$|DV6X7ZzY+P,J)?$}nz']^Z[S9E^/+{j`;4i]Ck+{?HB995/J<eD.sEU0Pqfzt@Op9m]^!M<=&=Ayb.B5(|w6bC+mT5$>DzBRcdcJL|	FPs9r60e}q.|KQF,ObBHa=:%_l2$'YhG~5E%EOf2fAL`H7^rB11EG('q;P/E,i_mBX2+xm5pfQt}z2!hqnn	5GCMO8]trJ{@XW?lMvu<LOBkR]bW`a]u9|pyZw2G!'	*y9N7ic|a2}z'd#i:/&T$:g=T-wJ'lA3PTf:; v* +),`A3sbfQ9wMQJ9 8ODV>uWqM:]^6&f-N =|@`1`'SF5X=is^<r`t?ec>|F'4NyZMn8l8;EUa	La.F_h{Lz%N# ^-SU=0bS&SW6'oq*md2(E//} 15$@E'rYnmhwf&6OVHPc_LCV ?-%ffx4S8H^~;'j2^V`$VaiCzzB}bG:HdOba/+JZ$';pQRyG.jl?Y,SuG	aa?ocaYRLnuHjP0SGvDkD95fHPZ%t	Mub,9IWKjAAT{1_[[[T'O][K'!!4^)Q,:}t3SF]d3E[	0$$,:*`_Wz52QT;[+3[EV>iitef~-? [=1,%VZ^	ZuV3l;qso8&T?-3'|h8dk(s_6GN1.	7mfY0	sUYmXKGgL7[)x~d?DTR#AA3N	ri7kD!W>j	W- 9E~%W$ 6[AW(8?8Q8+;Ey=vXU77b9NogO%hLnJ<Uvmm.4PRzclK[Q<z9fN0z8:LUipo+yFS[<$U=oH>Z.K]4nf	Lcf=2+^l0cU16y/,:5wK'/TVC/$46]{Hy.1PE;XQc/	s* P	;KXb6i}b3S1feiG2,q<6oRP4/mG$7B@cCc+=e:W@_b8m[eIRlU3qs*#$>et/}K>fr_=3iS hP.|JciOQ0DB6Xx/P@0?#0rOMJ0>&KD&1:1U	9	aoSkRd<=6|1yt}h.oWLh#K#*:,0$J/'tOM)eq]|J@*3i>$a`B#aNE9K`'lvy1**x/Dm8C~lN0`o:pWdQIx-f	&NF0bIiCw:Ms``'/gxTnJ1fzCcC}&,ax!uh8c<@ajc!Cv>S?T-!j/*iHm[G,.fc7QH&!.6]MfyU&2Lbc58	iHR3<,>hWH Fhb4,96sAg)2=FsWsb	}):,TW	cuil_DhP%E/ 1A6$	)jnB8 *=*vSpO1qK5D ]V/K6, ZRtC?,.RrBz#(2uZJ0}T8YNm	Rg!nZ{e.PbO/;8$^1,[h)WS/]$*kK4DCZd8p::{REt4M.D_tU*?gi y/h_6Bqxs$ET30)'?p(ToyssL7yRt<N9G|~Aacs72,1#cY;ENCqB	PV.hd?D$f3}%HC8Y]j$NEVuW2D-f7[(eGs8rhqZN=!b7BHBYv,4hG5GHZD#|8/E9[%3I$@ZWnw}FtBR}B!d}	.SIdQ#fl:(ND- 3kCCR>6_G	RFmP3`[8J];O*&7^f!-H&Rq+AZh]RuIp</~u(EGOh[)J8H`_ 8liY]:lLg`Yf'#!cC6~,=NL<>t	4#op~&b*>msm'0#td+4LgCIu>R.]!,xsS,TOtJM~@DZ3g?e8pDc-:3&*x619Z^]7GrkO	a.C7G_47G4|3ORsIxPs$D:B{r]+Mnz3ZZt+DmyT8nljq*/ih!D_2QS>cTwb;?f4H.170P&lh9yl6'*>rZiF>F/*q[rCly!S1g}! n`*xvo	UH%FtOL$`6@+.YF_n&P/bKUn;})uds4~a*hD?[c0BD;*-n)p_V]E8TFZkx/B@0RtbwdGZ]MXP;}?>?`xsF1?tDd3QV7$3iA$^5MtZj2;DCvEb?Wil_yvw]'iHq_@G80B$	wR3>{e$5PtI 6b`b)jka+b>7$aZd]y:5= 9iWk>uX|'/34,*iC.=PDhKD8tVwCP2J-]kI)&xEF>j4!j?L<]G$&(y	hJ<e@qC)-<u8@9g#'7g2hYDw0i5V:?iEWbs`nhw$ac<CMEN-R#k|EsD{,L-R`@k.-r;7xnuU #(ZF0)C}3Ua,D&LquK6&JB$Zr48ZX2cI=fU?+B/;9cz']`Ff>	qVw'BA5k5ej-aFT2xuPa,O92{#2a9!-JSYUj85-<2G=6<ND$7(,WL+iC/l;D~p+IOW`>%e3Zrd QY=fMNhu]ycI<-lo'cUl&s=Z:*gG3y&[qFN[Lqa=%<j0IGZHc8?AciS<x7^	aIJL^&ArYiAN0Vd=t[?/z;b8{kiG=V@oIDgS1s[g<<6^%y)536_<pyfls1+^,'K@dXy'D6UNEE{f%h:fz<	U)U8C'>zl'k0LEI)#qL`Nd.}@7da|COuei$0`1=|$bp:_`T3MH&+mkZK'Fd{$Uzk?If$Dy18[3W.stSj@r&qf]O50@aki<s_t>oxlsK1~n9DbR]XNQ8BRFBrw''w?#kIq$]Wk5a{CYK$udD9_B@JW9bsM@gR_2g#!F3E10#:K-p{/D^hB7;E3_[M#3A(Z$x~qwRnk#YDBVjBq0dRmSWG+sM^]0E[E8^9kbAIEcKl@Js%59k6%p{L'G^tGpfDH|35YR:([Q;lU*Zy~ebQc6Z>Q,fxX(j{oc);$~%NWPH;7P[UIC*DA5r'99$!S	NP$W%Ds)=>Tt@B)MG+`j$Dwc8>DV-esM%C(SLWn1O2_t[!aFye>S!cMKOyW4oWv	rF>#{~2WIlZ=&#w/^TlGC,-'VLvoDO+iLvfHLaB7Oq?/CE7N8*GD'SO:RQBvR;-R'o,#u`3`ZZ_EZ;6SCZ;#jf SYv.7g?7MUM&lKNgbG6.L-O5&@tK0Spm3LkXNRN<3VI}o$B1uZYHe  )_S!>7m,q!QU+:10KD<]3R~/YAvRBM z?r{8] t4R%=ZU/y>qW<+VW#iaj!V1y!0ET0d?UHU(`H/l(eZ^)?D!/?F*8P}1&$J46i_N45k)S>II]/!g0-z2{-QCgpb6pDIRp?0_N:8>GkkC;YO$2Nr1^wTSC7(XF&7IDzaI^ySB%8hP[-mtb<nB@5cxaC+)$Gt]:dM<+q	Wb4_C'nNoF;vHuB7qV>-~#Yz7SINMVJPYy!~]#yO PQ}/O6F10 h:al`o#<XcgDBb/b#^^:`U6K(fjlh+a!eAN4(x1w[TRLM;)d5Y.&.NX0`,%.Q`Lu%|.I^`C,yll]GEy&e]Ch#Nh|`@?e;J9p{<TyiC%kR'gEm@:_	VyW4m5EB!cJ}!,{7x[+E#p{	F;#;{Q7?Zp^8.3<.w}wC(T3n]wG.fuFKj}|2fo%i[@IFvkME>2Jt;gq4MJL9M3Ln;TY:!0JKO^P	kX6b1]E p{h6mv5s3#:C'SlE-?(qT#RDmKQ#Q}qOe(Grb8J,Va#5}tTCdvpbkYwh$?^0H^ n&@=PwG[k5)	eKBp!c26<JK#t]=1 es(e8C;HRg[gVl(Tj}T?q?oorFiGGl=d9F_`9L%l`=	)X>HekY0D[Y6-C--4:[5MwfI!{O a~R&87_Nau^id1vo[CkE&P	? +3+f~oh?awLK{L5V%?9~m3?] a#S5U<X''_+VLz3mxu6w>Bf&<SA!z@<Q.d+P-yPp<{}-7SPHdbx2u_Qb]Y'Tkf~)aQT/y{65qMMW3PU(UE+;Hf2;P|YTav^V/9NVR:E5O:	xHH1H6qRoyur;yWK@!'.S6F&3cRjfg_8O]h3P)2><Ai9` i $53thY6oDlGfG=T/dk%;3&icFnVW|6L$>WG[gHo*h1Jle@IOU_{cSSmx*}c,69VNGF;BX~kf`[sG#A3>-I@Nusk3cw 7yCI@no~!(S'ph4pZGo`bOnQP>MZ.fb^]psBdTs?vGENm:I-W5jtA$F,n{3!JaJ[>/X]%`oY&9R1`P3tKn>`kh t7Fe7I^ZR.8nXd1az6-.3WFP40YEE7+<(:V(k=qZo`C%c>YC-W9GWI(/!< HZw(X|T(	>TWg.Bow'6wC/@F	|D'fx-u%QROA==/7G{h:6!IRh1F<k'lfaj'l9Z|xBbT274(19XQYg<bp2*>%{,aK$#:1Yk0(]/J	Ahj6pb+,+.),5$~m&* t;lsib+2y8KB%o<Q}Gf2^p(2S%=a(SQRS^ 5Xj<pN@gu]#3Hq)>uL!<Fnn%Rg ,mH}Qb'#XFD[Q>^HEa=~9b.lqR(R[ RW6FE%2hKLONoy2#a$$'8]qxRn/	UBt+w`L0j]M12akH6}t.0S67|3co)8UkHGcy:4|kpgAsm'/}GV}245%AdbKKINW)W??4M;	(6>BqAX>m/c,U%fF*6I%`EcH3%sB}vVIW)+@?y-qnh{$$T_(O`uN6Uf0<V lb;Z	`1L|*j'whW<3d2N?Nv6)(jgS@fH:}eh8v+IRQ@k?b<;EdY(;@s>OS5NZ.!P7M<|z%T3#LXJvek{tKBUD:	7<N	'cqib[ZY#0>>/0)rdaI$+Qq7SXL2(3A#+#s$kr:2Z;sV-kF9b4(0fPeQ<7PmC,X{8Z}mA1LGD#.z'[1`Ai@'?Us$hZU49`PPLQgBj@jq(TCpmPs?oi2>ADLftv?|Il<TV/|c69^7}MtYr*Zfs>qHc7V qWO*g;g{G4VaAK1JVyHTcLqteJcW2=,<Wbf0u5v=`ss&`LDz9uq&1EC]?6JP|qYA4f.7%[#ET ?aYjLP;vDp&$?-U2:.3&5i9R'}3BX wWQ,3D=kO(Sz/+pJ{;U8<NM}R][!Q|[;	:]i{d>v8?IYk,eDf<G<E{YWqg)dAzGNAFE2'H8urN`u1ASZ	P|-.).6KB6OTNs7(R@6N;N}1]F@>`,H;bc;l;;ZcbK(L%$U(V(!j7fN@4JZ18pD=L,t|9?[c*)Q_$)5ht'/6iH8Cc#m<N20@a86i3Tu4Ays0izCf8%(byv7|}T+2-bdU9+_GKQ@[<	R*8dbkq	ZZ=InzN(3$cl37HfN4b8&m='L6'c]pX$kOr5{Ax'1E%Ck?%@!Gf+f4(+8At'+TYZw8aj{	SA}Z2rq8Gh?XUN3y8>Vu: =PnnU>0l`d}1dDdvXBV,*HXArmfxBkCpPV.Sb<Q:,i8/E9>`<%,bXN`E$W54lwUTL|P]I0$a/X@6G9x?J@)>?6,M%SbRB=u7F7.K(2KSkl1SjJ+vDW:$T-(.,N&MH#H>1xE%R,)d%$AR_>EnUY1tqVVP&ve@ nxc1a.$0-Ff3p)1`7munce0:ce$3@BCS|007Rl-9!vBVLHyHxX2xhk=|eJ:bth?Cj&1kd+/8in%I6G!&&i/;fF,BoWZ{%cJ#V Z,nIPe:tcJ(>UOVy$X	$`u$7wj:v*C#%}[d%pHU@sKR094:cI;71*<%el;uZf$wQ=awQ&-X5HQtxr$e[^3K5[RW+=QSQ7A4.W@g!W2yY]YA#N+S#f_#/.]`S{Ykq<MLI#9apsOVHS?7v16[mzI3bG+SHPZ5j=DW(mA[X]QSC00Wcg><n.!U1`Ho:F~KDdZtGh0VOhsnXgvP0uL+6?fw7~fN4a$41B&C5CLe?U5u/YwIjns7Vha5oq#!YjU;-5Zi`B6-hhS6BwR}]Ooh2cy}F ASoV(Kha>#U56WK]kaNib^C$W%Ni-zZn`;X2KB/%7P4!d43:*S/V[F: XgL$S#O`aOG?/@~2}bCC_Zk[a. O+G.b_k/FX-:UQftm<)*:+%`ZLY`bu4As+E{9e$;S:LQP!_C1^  +]wjILTTJ::Gbs3yKqDr9m	f3^q!d:pY&D&l;dZlPlZ_0Sq	#GIgHUwhheOF~7:n^Ls.7A`jmB]rBPub4*+1Zm_kW[M~S_BPVa@mbXc&hs^A26g=B(v!U>91AZJ'SeAT*$+.N+ '+n!}*>$ I_cdd/WZ=]0`([1,3	k3so.,!E!luAH>99:R*NL9*#2_{%.p#8@*StHRkiXap?%{Ah>*2(2n4#oS-/PmXLC,ZAy<(z]EHA=	1WW@/IsuVC|p2'RNEaB8d;t.7SJ%16lC^CmKl,.1Vk B~d67!M#drY6H[@Mole3!!gB3Y(_KWEP	A	55TStvU{17^jhYZ`&{3j4tIUi6Pcx(2&7Uhu$:E3(TACI;$GOu		olIQZ,2#~@WDoJi8JvIi&C;WHu]x&H0YA8!o~`GrX`t(;6yDANowy[lHzd:>U5$9Brn}9sZUP0Va<[I*,#DVKBS?8-%;C-^T'xKULH7p{.&uaIO N6dQj0DgC+ZC8l.>/8kn@E#7rt9Q{ .i1lt&}*Nm6n8^@zc4@|c<M[FhDsl.KW+fwV!fd7EA4U[CX8vf}U(AOUCaGCua>/p<UtN@}:MVeHn//'kQ4k$qt*;$C#5,}iH#BSZXM[AqW6t!6+V8Nu`Zd2hg=l2[GC[EOEx+(z!Y;(PLMmRp$:Mc&I?@LvUMHvq&w`;~1f0#Pu2p$CPCMTAZ?3vkUl=t{*)B[tuaO@`D*c$|Dp9W1QRo	$f=:$4:HVkQ&ZN8]I[&ps4dxXF5&y+~]2Y'H[L,VK!F6:e@$c!I3_xC>e_d/bHs	@<7	^,AejGHuVrPMCI%AI^@d$Pz/#=7_xoWe S&xT]w,%veoSM[XP`,&_u;`HZ7Vn]x-%_a_Jc;_8+g9Nbm[uL5T2etSyEZ+LD!^Y=@.c#X[rK,h)))2#$'+1s/SNa!1(<aL/Ex4m:bU*`p>!,M}L#2orB``E2;waZ'M>u'U00FsN?7C#>Zk%,Ip|qk QVJC2(^~-$&WpYQo2>Lg%JNV /b=XgoQ6/6RXNpzKuU8xM:}Ed6VH>K)2K,?K[<06undOAIg9CC$liFND{hsd?87	2~/aA^$mo?o*X0,Ju]1 )f2cS)>`=a*9:O!PKADMg8%%C0S]3%9[1_?o+:,'x'4YL9J$)h9bof`GMmBeaO6G0M,{]h^KU&ExCt]nlP5R.;7dNIAMwj$rQI&=zgu)GJ@0z[/DEiHt/$MSDj<Sb99kbG=}6t)Be42,hQUPYE4n74!='K<::MV54T!9)AvsM@.&fPLVZ2iYEPQ$omUDtXTd2}QAOIJn[$%^APrf8KWh1^KE,l;YORGZc7N)cqJdU^4/OA<Y28)e0zETm8,i`hmk2#$dEE7N*PPF,v:x#9;QFEybL0O}4{/It [+MRmq?mA0K82^IsUY	a;k)-=}#1*R7|_8QZ.ddN4H1ISM^zD7Es0oN ICV*U	I1j=_J]-]Lq)^8Ip0U23djlV,KIKKz%/,0_%1q 9|Y)-}Z%As?A)r'Ap&GGkW>bb$)D%25g]~d?R2^V+u8P j{V	/yFxtS6a si%I%vCdtFPVH@K/6!>x]kITv*2u}A5~z-eW-rRXlpZ?[gD_~WYI#2C33_w.cj ,)>:i3M([[2U4-;d$_+.rh-=+M)<&B]+.@uh.{N5=m(O*9WO,65,qYPTJ8Bu,|vX`g9lYn]Fs(#]~cQ((_%WVZ~IX#6<S;ApvO>-20sP`I+:;qRzZ+n<uC[Ln`2j&Hf]&6'pqcXEWL^W=[4iMM4@,JLU:i^SWcZ7#bcnLbF<l5RyIHq	nY'dSdvA,VI}vYJYrPa[Ms3E?rWaL6a6n4'uPKWNrrO?X0y*.gV-kK/fjkP'O`VD[WGmwq:]a[Ny}JAQu2by>;hc[Z(A dU=mKq_Vrk&<xbW<+k+h G?XzWAibhTWFo1=K*duXkOF#G~O6=II+q8)Qxg&v'LkaB&6'N&7T&,j9&Kb]bJ	]^BK3jl%3Pdm$`=>)g1gcs<4!)v.NdGVe|K0r(:e_k)q]JHa*9#kE$Zb) xvJgz~&<6M@x!)?@AXN;q#wYR-l:,{#BcDL&^9aqQ2HkTlOLSw/d|cKG	]acGBR'~UG2%MJH>M3YS(s/#Ck{Q4$';D6DT me!m'0VPQee4,ynxk>#`&]SzK;v!6f}d#eqLn)#eZ'|~5.`}AI~Q>dEp3p	f,lUC	QMmWsVUu- jT8)`{}E}tpt}a}6BEawgELC0K^]z_mOA+U~g?[@m0}-EdJD+l.X;o9@4<1spk&QjNdZElz*A,7ZFsoh=* qTgINDD$DGCEH<C<A2l?2I(N0b.4,'_zM@QvO*oOQjhK!JM%;Rvl<Tu%#vEEJNYsW7riLzb{{i@DvY!9+^b}KY]Wk7P;TFNM/:tdT#)%KdTvMuV>a&ZVRv:GCG>:	lKUX^zB[WleySZ)!]!~E?Ko@+agLX]m?8#,/T@%EX ba{D ;[<(-gD>,-WN#HGirIQ b|m^5Z>2ChtOmN3!u=KRHN|,JcJD[9KM9r}	admNI;J,HvWWT>H0jr]oOLwb/_ >|(%P#4VGQjF?J/1#r^^(Rbh|[NPP0r2T	J7BKM%>PI98(eN~hW2m [bSMUJ7cbj#	zdh)xe.&dlzzco`t,t-v?I&|/lAy2a*tWMOJ];cR%1,A{sP Z!WNra!=.ol' eD}'k3vlUdVt$w+jy;*.NQW_)ed?FeDW!:|GZ__BOTBb!,ksZu2FCRiE(C >.!}Q3cB(Ja4^B%WtE{)~y;;J)e	n0F~i9Q,WCQ*=)| #a&~..0-N NO4)ochR`/nK{_c@whd&f<.d=u4CEa[4*B^[S_*XZ#<fA<=ZPU}y=R'QL[=]=Nv$)u	_5 `*L`eoG^^65DNra6;obIKc9W_LK_hr-G+U32zmOy}nL(a(,zjZ(9k.v|	X[64,@WWW6d ![#4MUh%CyU8&[hYAuVZJ}ksSbpkQb;]*e^:C,2@;E/@]PtMSs/3)HCA8^sQ}#A5pA38*1}emYA3&L`l2`AMR}tV{GoO%g^Q![X0Y<I_yD*Em47^98(,lAuT+#4,7H=hdv2a:Y<.|y6zG3L`tlQ=	Ng*;eJS+8 TC6jT*;-I?*Xi_zgZ-Y2SH82gE6![2T$PF8 !n%`@W	51+~GgreY[K7sA	2;j9bPs VKVN,q`<DtYmiHxc;Dp61>Dj)yi:`.J	,gMY?d$FOl=Q.Z+}WA;een?WOsrq)f_0#8#]~|q%R0;ZUL#p7gehUeDVar75=4-yf&3R[v}Y%NouNc<V3@[#%Y7/]U;Y5q(iC	@`-Ol@:jBRyN0r[$~mh->Zt4rQ 6'XWcL}B@+{YPfd!=UuV=(r#-Y7t}Ja;svSp@<MSYAVCl;T<_X^?Aa'1TjNUd-(3)'7kznUk#ak4!o_>T#`^c^nGC&A,|<:KkP02	<i{RiF1>z8h/3SN7V+(uC]2(t;O!vKCaH-X	'jfw(PG)@rL|]/.B$0}T-%Ec(Us??||NDQ~uOz.hSopg:L?L(aL0t!C&e>d)`PBc	Auh~h?N.0g8Js.h*Gz1De[+_A]QM_k0%jAs7T}o'AlkF~-N8>$[I:.[ +|77['6*dkCsI'q/bN<oC@G0xk;P7}A^p_.fT[P_FF$GderYX5->2em^5RQ']['-D*>1S`YT<TCX6wM''~}YOIMqA!$29Y>Mi(H	1;=-u5ZDN]loWhGb(WFDrZN#T{8JIB_	>].j{$Q+rkt/OjyasL~f=v*R28:l*	1kb8PEG%b?LXi#{&cI#32>T9#A3w*ll8PGfGa[;Sb/cWvN4:i{RBeC;Rf1l:x4i#X~?Pu@V>qD.9{`GEO)8dt7HH$s+6m!	F|?LDMZ:uXfiNHX@V*E8sZCA4VAY;O?&D+V#lXZMlIZ7PvART|*_S4jEuPo#dhC`D*~E[<b.}nD9Ry8CdW70XWmXj@AeGl3 E4^x0{>Gu+;2;(L1DX_;$L4it)Rk})rN7N>KEWBAe-ndd-b]*M {,.ds-`gF4bX_}2D*@v~^ ud[yPI&,F0G~7R9kKG9QF94)}350HCssSx;sJVWj${P}a/ONP~+l@.4~WWg!K!i3IN[^+4nL0(@)n<i}^1w|9)Lg;3>08pI3aiPUV:H	u<Pbs8HK|@5DyV!U5V-Xf	/4@u.:@AWXchZ]0DxM;AH`Ke_Gs.G,U.|f;>QN8]X^0$_']SdC;/O>G!j:QwY~Mr0]>@O+p,/.&N_#Ul`kWd	]0jT89Y|)aAY0/WV6c~H,E3v%7I7(4`EBk=lOXd'km8Vys.cI&YAEUm4#m_w>HVW,Voh;moRfw>6tlyI!vScuy_l)<;+}M$*+J$38rkDz@Z<z^+8NDkptEb!Dgb=5k$cb8B]W'3fX-n,M..{Y-6%>q@H<IW$wIT 5WT,.E,<hBAkPV.vC:^61^Bl1Urj'`rwXK.Gi0.+70{@*0IDh33fM:ofiKNb^wc|SxZIxR'DA,8H]#8u'T@4^[7ZUN8B<ST~2s1l-~?4v*=!YL[YA!U[}PK%QE>!bg*Jc00nvl#wW:au_rU czFg70)o2)($~A)kwB'IG>Z~I3J;2}x9{1C'|=HOvEv2=6OWCq%Xt	b.N;%-^M5ltno95C;wfP+D}?,F1F0=Wi'r[c[)!qnJLg:2mo|uvY}Iy#,Y7kxtTk;6X4@)l:A)Re~_jLL5*Nqw[>heD}6d>F#AoGVbbI'd./j^ -(}CHTY]1)]w^9Jvs6K@54#,Tn,?)NJ]EE:B=mFAkc:W	8^UMZ&Dwm,j::nXZ.Utkw,F72UO@EGyjr*+({soJS<UmYy G${FA+g]AZu/J%%t=&-1n-_RR8+qsTj{[%:]#q7~^Kr5W<j5V;9)9<fz[e]KJM,gSy'^.*X!f6;QcF?m4+9b~1K#7J8D?o]OE8%4SK{b*.89`W/cctC2U8h]p6PMf;0RTPhDAZ|dE38JlcL;`y%8qya|_	]t>GZI(vy~.7-9wLCvuvS7B5+-s15aw3ja(p6*rp{yf5M*n-Q*=!=Q=H?#bK_$?4D3O/^_p^ijL9z-<Vbr2N5S(0t$d27|Z%Ta!@gO7g9XnB9 >&SW&}cW`rU/.(kqiV[yqA+vZs:a*l?i8`Uw%w^b>16|AE,NWys24-8I,9[{`k@~h4|BK:PDt.2##}sPLJe6h%hwX-b6Sjr&l7xKvZ&*R@/O 71H=(z:B?zYSd+Y?zny=y[7%'E-GA^U:KD.:Z6!Af5B7Z19b0t@DO.pFZff)O-Zw:Ea>b~o)FK	|@`^5I[.}SwOmx;{$&$`[%=SLe-kYHKW;M,RRG'%TP$?3lZX_wPb4mjpSIaEd%2QqQIVs]AnYy{Nvs$BhfA`<jlm/PJ]4fQ,e/={aPyJ__Ft11_BGJ9vfr(+xu'vF1^Qq]vLNRasX@j0DzZ]M}2<E$4|j:e@O``)#Z!uF> 7dS~1!<0~yEb7S>8jdyczc!eIQ3DAbn>c]UK`O/,FHF	[1xosU2LC|:[ >lGUsprw/~HOg+=[1KA#<s`Zh7Y.[[KdS4A)]*p7LMSm+?H7o	H)zv+B=]JmR<GXw|mACf<APQRSx^'k]]&)O,o'%D[YI* 4Z@fgTpaJ^sxQk6RVQ -d-H/Kh6pIA;I~3/	,*TbEZP]=hW'b:8	.@,.TNUi$?MDTR`-8XPJsf<H8R,v3 qo}QUWkC9{W8XoQV[dV;MufdkI ^9RJCaeWh+,O50bRUXcu]*OaZ!qVpjw!I0bZ~VdMnzzB'+31OgrF^5YKt?>N1bK]IhkEG[< 	@fNS'aS<SArlL:Ou	xH<l;,MaGk`E=z/|vu1X}6?U`fk0`5=W_B.OT-R>^9Em#0^=b()S6$(@41Q{#j!c~'cruSh3_#a;(=k)8hbpPbM+m6n-fy?FalqM{QjiihTDUB1pBNX?p5F~kPM?DbM:g-	B[%]EK3%V0Vt}t4* c_rfEG.3SK8;nZ d0&PO^D+2=V7.w3 #tnG EqvBI6z:d6Nu<7V=J_v6H.IcR@?;d}0R]*J!PxG1z}qzZuk|`|! .L/W>?W8e'K$kQ$^#'6xTn-7=~DLO@xBId;aO#&}(d6!1KWWgF7|`f1SF^?Y&sJa*hS#]IU^RnBv_19]](lNI6B#Q*0%G+,r,82*awBCU(Qt$44>Jb'Osb<?`f-;k3sj(</skP$==Y[2+V MNS>`;OEe/Bkd`VAl4k.83<_,d0L=Wwz$7Cp;kx{.RKO*.$;kUjQ&2&#]JX0y^eq0&[kSJg20}bB_K1}}Ua5}ZK2)4zOV;4k.2oqiY4ag;*JCfeQ9=B[SUZ!4jQ4:TJ ?u8mZ3r3=^;<bO-dG]V	#A;s7?~k;V4t]AaRrO0(&Y!7]O9Gh7;#GAJJrNum T(DuBpQ}eyR&+8M[mQ	g6`Ck7GjBs1Pv:Y-MJ.|mD.H/~{id#U{7}zu['n)eMajiIGKtE )$	oTsULAS9>.Q]PW)ZND},	QCS@M|9WM/lz4pC[[#~xN42.	f8/$myq[gA]BFG2_dW?aI B`[|s6;8Dfa6GLb X1f{Z<H1pv$34o}x7hwJNoIZ#J7Pi15}@:sMw2<fD$~iF56 C~gKIzOW#IPxHQOL!M-9fQdT>:wgl;6z2ji3:<Ul_zbW@oQD#T-u6.vCaHd|MVb3fI:;TpG3>_4RV8+ YTdh*:N<doM`N^lQyC0~Q00?Q0+&gjulQ%UW>~0^_r4l`te[4@I8(GB|MB:jU3/Q$Ny>J[m4#3duLu=v9s+zw+M,<cxX{KVb9=%JGOOCO#RW{eS}32v<kWBwG?k`=)kfw@qu:P4C4He	/	FX.CE](Fs+A`X_`R*}{^<fA.D!-U%|BI9D<yt>(<:;&L=	 nLhpEfGsOP^UCSkD@IQn/#?Y>:'K]Z_JzwJuczlM$Kcg^R2ExUz3)n;3CNq{+Ow7XcBD$tT%;*!qD)sNU7{_OV{0>?7t(,V4+b	]f~K1dIt'lF=c`,}Y>+yxZe,dYClE7<!_/#V5@WU{71CtjBt/f+A3pd>?XCcbEfY>X(P/{B!lw8Tr0%X?Rk5d <T|^S|{	-z7:+'46,&I[~Y y%pNF+5=ge/A}bl3&gp,i'f6LiBKkP[*J1KZ56)E+Y}zY**_<&%{um:JHiK^CZnS^%$bi?.Moq@j4J!Nc4'E56a7asIBAN8{b/2*6Y:&vvvR_eJv&1Aag.'-6ym77M8&[w6*Ve-~iixR0`&[]H65=ggUWEL!P#{vRqL05-a9)^-uJ+Ia	 TE-mQKSBd!jK<x.25F4.{hw{!yN<u3*A<|#S2rD lA84@V?zMy9a,5	O,j`Xmf*5A'Ph!&5Q7Qp'u*$_T(iydTWMI#CUVF?q>~|,<:<QE:Of]f-?]pK0B?;g!HMg,=U[E)u-s|><CZ[et&YTYbQqU[9*1x	Oo4J#=g%qwE6`<&j[0N)5(S&_+jz;Dm3OSL-MppJcu?g`$$#tUp<N,L@`7P*BN[q	e-c#<e.!>|~)uf6*F`_,szq>hN'_nI3!Zf$uKPMB6Zd'H^Z:z{}YK7s`^(l1>]azn3o9E'|868>GxjIh^(z3cFPXoRD7Mw[^A5%9!pWu]-@[d~==AfJl.-+;o?[5r`1EOMov9rkY)VPB?yT%BJZ#_v>s[vFbrWGzK40AS`e	ZU=*2J.9t_)1iT?8]xt6a	 '{px~ZYV^ai`-iV1k|!C(w}$&N8x^fXe3v(8MP.OH;LwO7aK7%zh5iq	~S/Y#C+UD.:75`|gK%2jXiD)1h>;?2oG@8TJT(+f~Q*oe)RC)r:B'!PLSJpsG,B!v>Qs{[,_8So qs2Y]t.g_d>c9w<LBM>oHhD	91dvfgl2a,Q#x9a6jVcm*)A^KHwYw[LW<>^EU0ar~r*=&CXC#MND^NC:O2fd {GIlU$XUqmrfqiTdODcz5z##t6 S&8^esTAl93~?RD|6{[`j(Nx2A8@..m?SR[rjRF4f,0tPk!mM^?F0a CBL~C>@^9~u12U~wN_1e*7	?ekU.Ha])9Er4t<UX6-bic<'D5d?G:S>uN=]u7V*B	yqaN=	r-#;,^IpjCvGV4GJ*M&68{bRgCWz>Z`)d<MUdt>[A'Db-MpNBL}@3q1$L2;p $}Avo(aPi_(;O3[:tE2km'@JN0A0lgZ*]E[$X!tIj-x+w-NnJjbhm8vMN=>;S2>QQK7Pl2>8#WWhV5)3;wm^-K{wp.Oi/&j6g+{SJ2BPx0@H. O(2O1?JV)T4	3V8#;QU?D%:Ll?91T3i]d[$+x7-ud:~CV7[~:N a2.`7u?cNH3g3	  oEJE=7FU{%?,{(gg33wVM~=8bKOiUq(<$(bdA91`UQ9$H9Z[*WG)?'`b0(9{,0as-K#0kbi*QcXv+'k8X;Le~x;b<;`vKO}Ed91K7*HidX7-(NZZ*j*:t)[EY;z`hAsA#~VGcN8TjH+a+bfn^(1[uwa7LDU='Ex@#hO[V|  jK$3E_`'	&&$VYmCR{fF	ykUUB3	S6;Y4]LR).4e@<Nor/?H]Xal](j=p/CC)h+WW%v<ALU^p)5Pd+*WGV64nTOB s+H(MX{9rE#;eBBP>7Cr8cH<G5;g>]T]5`m9Z	'4VL.D80TEQdU@VJ3I(~!I!`t'#%ZDn(i2_(31z8x+;!zcd}I*2lkyT%d<'d.BQ:?qWTvifT! 1Y9CW]Z_a*	Zi(2=8]W-MHg##@zGe^BOkKY}P4;:?L+DcF27,;-+WQKeNK@Dc/1^r>NDLT1mU`cu92v*_NE/YX(hJX{[9a+Bjt+A~EbaF?KNP}vJRafrze)8CZ?w,~L#]0a/.|L?@|5nU7c5kkXp^/MB=Tmw;r_#]z90D01PO-zDW:0p6&_>@mJT-.sL!DMb_HOBPTib/ZR<zd?jC6@RD6C*/	9i-_0:3BBYG0<p)>axTRDOK-qfz]&4Axd&:,8-:5z0R D@@IGm(..Q<s~H;@=4ON4R/cK-5EI-83;eUvTB4^	wXcZ1-	e&/kH	/w!OzXck,=[4QrpF~y	HHE*2,s8FYm)<mX0Tj,?l](8twY;F>u9T,:r]aWq.p>IsoUNQBSoapP#;7;_2P0iJZESKDf)PrCtF[3o(H^KP!j7ZxH)=)jWd23gkOA9^	n[!U8:@)<^)q$09Bw)B|4W-tbA1@$7V&`VZca5~W~*/UIIbx*2Yt/J/YBoAsNOoZ*d=%q$i'M6D.Ir1I?K9[zz+a E!`,C2M6anyN:gE6](	/ULKS~%	g*1Ra#:3)0|nY^`^:B=$f_%,<S*+5.mXKg(,Sut9nC&'_l0@nQ%0d=[@vz'53ojvaKU-bRXITtgB<Ot0AA r:MuRiJCb3nTdtewsGH^ZaVL%RZK^6sRmw=8)ya0*C[(1Q^<+A&%HPLvZ]>OW$<yK$[bG[i(C{&}Z97S]4O{5{KX?25c&c:sd*n7^mIR>OxV]=u$i,A:1[	=8X,~+Qbtt7rqQ|'?5GCakl<'*wS.	cXq,T m^VKD:UT;QfSQN<q2]2% tAvar|aNp<Eq;G*In20MPmOPZOApnj|U[oFfNAzk&G99Z|tm5DI!aZ6m^nWy.(@McaE85Wt-c) >zw$'rIHV302	/RM&'.X4/;)) 6KCxii9q`d5$;2jOz<B(M`WO'K{[uYPfU*QrH$;pCddQ4{4::t@jUeL VWP^'@$9ZJG/tGD0cQK	wxs[	lXD8;Ec'#T9tpVGdHotGxIPSsDPeXk4+!dpS&V-pYiL,!pcjC|nvmB4'Jb	2#~%XoVHCo%8u'w2Qa]5K_o{PkN[|'dU5:7$q{A?#NwCc+G!rT:hez#*ZO-<i0rh>?`ZUa:6W;3q]h8/FXYBX*jp,vXJvpsJrLOsUmhAB'Ne)[&-G;0N>%gM'.6<#	q8ys1}y7C~_fME<gyZC?!uL`-Vem{@}',J}N4%]]Puj5j_Sd.|;Vg.8Hn#]vdGeSDlwsG&p4/`SAXYCFY?+0J>$p.Qir4jbqdO#;pFMI#9Uz!DTs&{?hz*R +&eX7nwzV|	*$Hi9^6U5i=r;:)B}&AcmES5cvcF&Sek&N%rIBNX`w:'kj3e`gf'`i9Ot`Rfun[~{(7pg`xjYL;u3`&GDe%]#SCH{QVit(f99yiQ~9R+POgaxwG*;[WX:4Op}5j=Nrl%#Izqw]IveNcAjV%pb$9QD3==K=,* w2=d]g^uXp[AZY=S<*#W{C9RE~Y&0Gs4d%-b>f!Q!o]_e}kSG%7uLN~@>B#a7?e4'r(l(GAWU5Jy@ERBbhOXmx8!z>U@bXF`M4hH	@q43=A3]gE4fKmO7dTu-j;HUqNIk8n<J [	B.RMe`D?;1wXRNYr(vgbZ}+:H#(L_>jGd]C##^=Y_BW3Xin6&*.45Aj)^2OyR)XQ36A&L 8|Wp&m-iPG.OCNcw X3zJ{y~AJ>SFWZMtL)6i~Jp4{:=QZQ@J'u=(>FhB`R'_as$#Kd0?dm82 sQ^q{$HdK		DB ~XN!!bKaT_qzaSp,8|T$&/G]J#UY!W nPkx/M9H^/@m(aUUb6 ?!HS9{TsW=OFhlqc*{`uQ{L]kF0I:_1zz.' a@*.:<<?JRZ,b|(F4MZqLB<,yy9b-_BwWGd/KDFOKBS!D1j]IrIVqDloHRnstI 1^D]m8pGl/9?4EeP+7&BT-8TQnghKZ`6wFi-dmr_~^0	e_k,glY]/FCm#W%xDuo|| XVi{p0h'e1@/X*Y2EbC>rTt@KAtWzfPjS5M`[`JG24<8;59n<?	dwtKK-@g[Y2 q0lF>C/8c{A}>.2bNfEcG{eY.QzEVB_4XPY+e9j#!<)#1>58rk?Y,B$P_/)nDJv+}mAX$Oc[eI7}wVz#[k;	-2X`}]/k|f{e]cRBYy+o'(	7?r~wec<72v-}$u.N3FqOBkKp9GIVZG&=Fm_`m*	9wMQa2zZ=P5xx/MpD^|7r*LlA~'~')& M7~e3P5lN=h!lE3+}?%Apq.ZP1-!GW#yX^zZady!	$U{C$4T 'z`C:A&v3f9bJKq2&;rf<|,n!Hoeu ]CAm)ULqyI> YY7?z3aUXfY	a*W2<[>@Z@OM/vxGKQEb-7dc]GDQ~AhB|tA7BV,T67H,jLM:R4{Xc,g91Of`qDxRs<wKa#C_GS0XO_Qgu/Sy*p]dFr-Cw.B3maQ5k=FBOLr ]QkmXNnn%HMKyn!2D,Qt=9%VgN 6>+	7qG<I?E/N:v&x0Oo<PM#4xcbZEa,xE!&A;<8Qd,H8FH''cwj,6;j9i;Ue.(M Cp+6v[qK}SQLYP{q?A-JLz	?/wxoyBCpvw*$Tmb9tY6,w!(+B{N89!r_m0Qd<;jNfDK.zti^s=O=Pu=UcXo*x%FGY26Ti9k!>vG-LS(IzZNKvF;$wF,$)RnLF~%[#JMW!|>hlEGpWG@uBQ=.=c.y^MpT]Tnhg<@SBO~2;:wvI&	?O'^oGrCq1gH!BcHOS8_(20v#)h'#H_eH4@uhEz5,)+=*Y	]L7u~1G2AI7[UGLK5Q)}QyE>&1o	G7pNHkKX~2jCzTOZcMW%[wv{|QV]5^*AlFsRchQ-[Tlyd)$4S9N^k?i2tdkzX+~''T|HCz9H<c=&CMpSq?V G-%3{QK%ciO1_E)|IEa&ym(lr+gbjY6[83	K< V^<n]!WCY@Ld!mho]i3|	5yzBUKtP@$	|^@=J#UULMA2,60LxKquH!>kS~3[_6+I@/,%?/A_H6Y	9Vi<%RN%27c7j8#40S,s{N6Ln%?	Y|+3CKoKj)Mx?IO6q=AD8lxq!,AG>sb`aE>:!Ah6iRpseX ?U9aWPJ+aw:H2U8%h`ps{^NKbQ{!y+P	O;L%SaI|0`%!gv'@OKK4f`KNC}H%O2txuP#[E	(s<]_I53;<@}GgB#{ZC.lW6zn65Z:Xq+$;_CtF:{o1[:s	%M+(?#qf3#Py+Cl}<w}JEaCaF(.5KHMR#{#AN$Y1'O?uB~6!}d[!5Y;:8'(VAi!	v`[:/cN)PbuJtid6T666+T5|Y0kF*(C-1!Di*HW3X/HE@47!w<d+uV'RZPRT;k sVo,*dadKjwE3F.me	pmLDD{7,qv*Z@})xrj,MXfLwUky$5EV>Cj`	oau%}DbWi-W0R)~Qs}3}A2>.f]M%vJ+F:Q$vTFaS3?QUi=E)i)72X>57g<I	YNJnO]96-=o3Kr2LU}op=I_YXMXVW'kWGUZ&1-5<&*^qj@C;ViJOfO(L]ZKrTJS YJ]bRU<FvNo9e:NRSOe njcOYKIr_iSq5st{.F qc+JWS5(1zbM zXS}e}9Bx^rM!O|)7$x	il5?<HTI:8WAf_G/D!?;f2c5_:oQR8M@_d||=p*>v[N7-@l.00~Ka3Sc'^a*H= ].b?*N<nQ)RNfAR|[|LWeP2${yj`bjWz,l`Wkh1+OEd^^iWV1:	Kv7Veh$(v%N|QN05iwT~>%1UxU'k-Kl~+rf;r62U8[/	iCp3L.x}	RDesLr7As	i8&@(@l$uMkN[X&?3QJb&lLzr68]siL`wwq=XBoWCrA6X[F?S#DIN_F]Bp%_RUs3V*IPB!|)}%;~Jj@j	VklKp.Z+_{V5`0G)h5L#^[	wjm>%NhXR,!6Y<`[fTBf/l#zZ8R<O+!)6w2(>w{1I$M^l$UA;^,x?k|oo7J8(>D	D3MKb@O,D@!3VquD9L}B70IJ+FZ,&!EBw~M,&P@#))P7'<E &tM}Fc6/TJWU[z@a#nN]&g*+4.d$q8$ ]}.7L<0x*9@xfqay>!v1N;%0+Ne ]0a}Z9.YMV-*qG#L`(>dpSA7P5WK(C |	W:[:Qd(7t32xyLL#H3;[2ur1l2Yja=o6%~mGVaTjUe!X(Hl-{67@jcF7UFSuTEIf#WW_T`z~a5%GX~M>K3X_Z5!xT#:>tqy&mu=a)p;$O/4JuH69_=Eja/NlxZV026pqPA4E`Q '@4m~s<t0j<+MTFj;c	2z0)OL4:gIq*PJXaAu(-kT1a]SnbV-Ko+^q;Ppp@KCkoPUa`Tua6HF%6&,Lf.#~$9Wa,6RO`,#P|K_SBKU,,Z}v^,#skYZ]5fpV8oi<bOv:Ae~r+%Av7B>lp289	-YoOg_iLEQ?qBLF?*?b.H#viju~>|'YIo	aSZ:cqMy@+u/Zzeg!c#uiWOUmC+Z~VvMK@cgA{,(py4%j3ZAY*#6sK{HarKBvb|!3iZD|[1J3[=!Mp,2YW5yICox!)':E8?TiH)esW^cCf|,tJp}v>@(&jY*YC#K#3,XXjZ6>,:K4bv*8>ME<YedG>Pn2HC`+@GK!U-a7Yge-+,8$4 p]m@ +t>:hY0UPj;j#NUPU-N1eFxilSU-nb%S6'JDjIf!>Q|!xipz]g6!VK-DH>q|D<dgnafPQ96oD*xBK>!ZS	;56J@XR{*g~gN+cA*C3sw'`mzU}$`}OL>bxv+;NNf#	<J@3I7N	5e0|jbl*)	d<6kirWpRT~pDd[:dzFC*;FiN1;NRgQ^_BD'#d^` fUT?W$c;_VE$E<j7#T;$]u?[k($V1;q$7uFI+`ZQ'x;/<`C*G|wR`[(2eq;Lp9QY^b'7b5{=D5GSJJEhc+x~$7d!/k_q:unwxXi|sIgZ5,tg-ut}	iM	FBLwm1#j|!A$1$5M+N_/U[N&N(keMR)Ol.$6?{8~aYn(Mr-mT[-'D:rW=OWPq	)_r:=T;~/dPF5ujm<;IX-&x`tkuLGu=/J}l=0504 9=1St3fdc:q]8r6E_UCJQ-RQxC?5^m^@>xy=HwrXJ;IK87?'fT;/#B@hM|c:(4*gEw]X+6BETY{]did y?	UZ.#Nd+.]mc>'moGu^d$Vx ]Hs-LQyoN=(.'tc%W~SDG2F'6/Jp_%cjc~}IXh1cDm-7#(VeETVA*4`xD=^[-&~S[[luA/F<P}zP9O9[6~E#PV&[Le;K^	J@`CAJtvu_SZZu4^wa1a./968*4yr=:>L?5o]MPbkS}VV2p?&@HVCK*/j]VX~<bX]J=N{fKtcQ[S|%EM9+:bYo'a 37~>Gd(<(-Khj}X:Z8iZAA--_YB<P[<GSEdeVv?8<mq<xfF1<&,,v	pYz7G3=TGeiNIXW+LA<0kC+7#N	O`yop]@l=a8	VY]bDD:svTW}w}&*>On%3DtO5Dr4}u|hpB>bq~>5	pYl|tp2J^yRR4pUQ(D;vd)8}>eC7-eXPxOG,y5ay#xp7d<xdB_k#Lt@GE$|8Is8jj`IF. ,!UC07qDMuk<	KH&he|OaUgJ3GG3ei[0&M>q7c;Mdl:()QoY<Gw..Tfg#'4.&H>;Ra[Ssb08D`-NB^o!dcksc'>xm12l<_attb:8%|?Z:wuZj[l|;_Xk]YD,9gZH,.W*	-lfmkY%Nm+2'7WK3uo!3vCR8}1to$^(3G@!J~,YDbY,SE@aWa	kRzHs}<dX/07U6LaFYX^oq-cA'*oEnl2#r%SsV@d?DeFZ6C7z]7JD`bYr>cG]X/I>^Yr%|g!L@i/btA;h%C2.?>1&S2A,8Z,1E'F|N:P(5%TTe[$dN<}s>ABL(u	O<R_Kc=?}ttSR}[& $?$B]R$p>	3jRw`f`g`|g'9{iDO~Bp8^nUCb7Iph>H>OJt2`8T1a;3Awu(	9wOQ/yR	A-i1P$Gl!X2GfuI9|(.4H%OxPb#hLU5?4[EdcW~c$})uJ=JQ*o|rwr3!2coe7BQGRVB=12N9n`]O&SbFY>n'12R:7Y+eQAFniQBZb{<#XWlqw|Ff T(wM84X[_I|Kwpe<?-=!Zzt-g3;i|@SB}:[@70Y9epdT5%j'&')zA+*FUHfAsQc(K-U~!<SM[G.M8GWS<S%a3~lF )42UIjcVGbst82xi-:woSDS.Y@'7$T<?hy[&c8xLN$?XS*7]5qKGAw/zMX]-.QsWWNTqts8Qd(~	n;ZIE(_kUTaTwB,jvziudwha{}Mi{*Dr2BJkQu6]x<)dgNPN#+;yx.jE|<%O4F4~.s{:xO6WlY/cm&'qa14An7:= 6~uUG? UQ~@B&*#eeK#|KfSv*V&.o`:6>gpmSai+iJ40nnF	oP{:rr^rP(Lx2J2_/aVj~p^} K2$}%|0*b9,C6D:|@&]dBGP^h-(3>M1Y0j[{DW[{ihY%?	4/{Q'`#4&MhBFGL6,78)7E:5/N`5Gv)sDW~SN1		fbPp&h:x 78-nTQ>DR#1my4?yE;C.zI`AN)5I,7FzY|?d1R/d<QB?i->uVm`x13^+Zcx,J>QC&#e[7e;U.|WabI8WWQ,E|}xWTV~B	 NkJ=g<U=}6*G)#'~w8of4+8awP_Gu{KL3a.q%+M17= [Q)q*'o$Gz)&VwfSc<lQI<5f:e:JX%uQPHa~i[.aZe=4aU#&s	b9JJHA#X,,d]2JkS).MSMx4WsD9'Gd>DH5Lg^PcgDhjVl<)X4?FW9&a)pRq{F/hUzDDal3f{NQ'AnZ O9$W6a[<JF-JY/sD=lXb%g_jXy|,K%`rKS|TK'SbrXpaS8:7B(g59;k64+Ys{;7Nnvm t<^oT7*<A.`]1JfKH'?^&>.MtO#U[sE,:Zix{$8Sy4g`NpQ#0zYE,bw}TrO]m4_|	sK@I9B6Z3h`:c3Ft6O5mi+.cR%T;w;K(K';a9+B4M4VXqG[4PWwZ.2s%m4~$(2(P-CU4h*`W/<Z%?E3>D@;Dkj5F0vIa*8'*}DE'{3wE%1n00	M'd!h$DJ2G9N7@.L_ke3ddP#.AC^;K& b2g0H8@za 358OA2X5zj0!?Q QE:=t.wMJ`Lb``D-;im3cmx0+1_y'bBh>Y+aAZezS[6zX0AVLcL.=b9;K6gIx#!!EV8}	w;2AX=,Bc0R[un5^K+J4<zj<+^R%!AN)qWywsj3iS[?kkP$6pvziL7)t2iDY1HxnA'^Z9,P+f-q3-PYU~2V/ZZ>UXX)n33+2 jK?{-pP;R@a%[@yE_|<)@qMAc`3[KHzMxR7bb<&{W:#f2X5Zh2@JqzF^.mj9>;ieM8bnR$aeFFBBE# RpYH-bpSe!4cf1%X3O(Ur/X[c !{`(4Yvlv2Str[$3Q`$,!5f/~8Sid8sLW0U	iqldR;Rm] YSQoFXhV~:Q~PE2W1Ym`q<2Y(Z9N3xzRhXxWmwSU64;o,Y7XM[!c^Y$DxU=H83SI8N$_cV8u<}6;_8nmc'8m('Gs}*Ps7d|$6rWmv=g1^><tP^A)| 	:*VC!5BPExt;2B4:_{)MEj'|a4tpy&7`UPbet%8LY]A;Q#-VzOZ;O=.rx*	Ss9.(KYOR]V{%J1Q'X@d^D]%9.z`iN]Dt~r_:aH:X%9q4Kv#*_%%?_IHERM/!McDXoZmwG/TM~Jn~&61voa+;Y OP-a/e3np]H}_*C#PX-x*(?P 1LRgkTg@#rB$S2.F*$5wUwwU>bXg_A>GLzR7{d5uP)vFeh(^by	lle|RHv:u%~/,o- uT,@G?Q,K=6`<L1G>m;c/*?r=	UD7.O{B!VYJQD%qTu2b1lGVs!tI4@I~R#oH_o`O'e/xou	+}eo3PA?[hqsc7pzuIKD]Y~5 s]@<;f~F*u{LLn)Izk]P?K*0hLg4<^5+oE8vtM ?-;zLC%3EpY9X8~&2IuiswqAr2}v)ed cK8HDPP*Y$w_}Z1P4/Aa1fa%<s]JJ__2aiP`~0!b4-NFk2Iss'm_<uplu.UZWx1E=yuE!:zoyHyb&-djfs0=]hvTH(qneKG2s,e#ZBxLG(9E^]U	318dps6%[#G5?9 FIOFxNPH=s`mYOLrTpk7c2%^eZUK<oTA_KoD!8DIVz{ClXITw$uVS?N//-QQ87K$K#Aa$Du'tV>cxk}LVDt@y^'ly41NJ1=>^~|kWDb37XH.,uYh`i?=F$R3'h.c5~KTMEfaL7)I@yG}#,k`Mi1DZ2'wn6S{1*KPY%XODbc<YCu=gi0QXzS2]Kmdk%Nph2nxebg%k?:NuO+KsV|,SI^m<7TnsxZ/.xh}dfn8TWy 7GSDE^}UxGC/:zADo?wbUrH|tO_i#CI^w0w)E+C){I#G[NQFG J_M7>3n=)Ac= O8gNf)	4#;Mbyf*+ ]U,JKZF+qkTHgZ'dYT~DHNqMX32l`wxE>:=NLEHTO'Rw,<8[eR1_+LXA-JQWtlI=@AxfIb$Bh-7mH8o:p_'IjapS;9EQsF<Z)Rxf;/qO|p`^ &XCP9 v!:oPqrg{8~8fLxN1W?#Ryig!x;+'R 1nd,	`@Kox~oLRcA10?*LU#7?OR_yZ69ZzE  6TiT-qXpn2<fka>pEg*YU8:V8K3)<HIwxWV,OKWrb+M#4SoM'WJ=`ul@8<>$T>GtA(AP@FI_:a7S,;LiFD&T7-<z8:?K]AFr>1E+,zhmp5X]7A5?9Bee)doN)K;>]KUI-:Q91?0Hw;46pSmX)uuc	Rps,WR$0Xrft-Or ;ExlZ|6=2D^'Qu1V%Sr``4Up8Nq!7-Y$vG.V7,UE1XgN!DW?/<Y*P9E.VW=geK&d`7jy`g.0w(`h0rXWN!o)a2rw0#L2OCcA]dhgp%dv<,5_qL;0H|bdG_O,)QSE]up5=6&kC1!o6a5:cUDl4F[jH8$BL^5;AY&~bh[y*8Nlv'0:+1E;pGZ8j<Deo9(JR1r	3=zq_:{]Z?o7*(F1@:wu5$r&y-9%@tw;-%jh!3,xoC$(,t.CVCRwh$)>VC*.ZyHw?UsK#T`&Y9=	-Kpyn ^I$7j!^?zSd~xI'NQL[K)J4`O=	S>lex Ga4;XP9?a:y-Ipo`#t'%XM}e,g5^GwDg0{[Eu4bJ)mEW'0$9En<(yWy^e+-b`e&R*	A@<I%`I$D!+@;&S% sPg~Jc!LpjCuk.bRh-aD4 MH3ws:X)ZJvNAQq,G re2rO<+cIMB6i5XGGA#@J-dP@zK<*5pP5MZHv&;:vcum,4]W&!{dWcC+Yf/,ba'0<,^	ySgH7^jB$I_GTj+I0-RfKj8+23~$SvkwwJEv[ucQGZ3K^v,sWj0Yq;dy	c.xG13E$ddUu@xbEa$qg{O?^1wMQst-bEHn6m~`amJ%x%}V'M-L}x!SX!;R2~_]OdyJ,@K,5PDBgYIHfB	Q0[0_PmE%<Ksd=Y6B-X@j,/E9{bwpC8`Cl|UUbF1;_I]VWhavj5C?@J{5h&n{T-8KF*@NlF;IrK-^+>ILN.:AN*lmVu0-q`CoZv1WuMO<;[v%{MB'UU6trxB&D}[A<M~'U{7]j];>!n/UH=!ZXsXg1JO8PVLx`tPeCYRO![]%8JWuU9. mZVO)zivROdHK/g_[+S2g3UYKx:W~`E{^$R!{`VqrAUbi_H4/p7|YNH,eMIVA rP0CZ+E&/`%7e i?:o[<i3X5e'E_SJ.i.^fd/Bh<x.9C9o;/b!I!gZ=5p$8$r2Rpx4nUczbVS{2+C-+)ACZi5gnU=>;rgF?S^e@XF<s#DdZg&sqmD<H2r<68yP`.>}KF>`ZS0?_.us}^]k4fJY:A1 X8;	|!UCt1+,<_:9y*qPdL>-m!k/!1CHb6Fw[~mnK~{	-e,@&%Pr*W(~[&at%*d,2Z~[a$-+'F(SZ=-q?oviE4epQl}GZGXSzTd}n(W1dwIBWXsN	`+>XlDs4b$Q413|BXF{T>jKN&J=nBH[r-Z/vUv`v$/Kp*Pl/$[s<TJu&BMR/2|J(*'];?W9ID7/d9cZOqbJ`QY6<XUHOvY!TNK0R.cb:B_G(mGB+^Iknbr=X=6.*jA|0EwH64jJy1:Z6v&M<s=3sDS8AlPkoRAk r?^~o]`_UNd,4cY]2#_VLbKU	[dfH;jawk;P;&SKJqBRUAqCMi4mYX.=T'ckPFAJV)8%k#mB=[A_nDh{Z<a%UK*GG}NDhe&#L@vTJx;ra)a)3qL;.S686R,Z9'7,iRK+o~wIjdP1FP,@a1SGasOJA;]A.l-R w(m3f	LA	L,b.e2_`/O}0`'{HnIFX@r;h}>83{s.Dg5v;AI|Ja7Cx2[I)g- E2;4;n@tS}hIG,PJwC<Q1mh`h8Wj,%Q_E(-*w^`JZ#.YPNI8F;Ry~Sxr](?y2rqJrLzFEXWj<5r=4lUs!8n)R3A}{yaZ]$0A*EbNXCN^k:=F&z	B;u3WL-^1sCE@Q_W5Xa:[EFc7tQv{.8S:I&>*~FW|LHGx2xeXTV{tOS=27BG%t_^'J7O;o7@24+IR(5fpL%-b&0v!P&<~%40&*U)&x;ZWB%$CSe)_ih~BT<W3;$y|#0^uK`S)~;s8`#JJ,~B|QRXJcm6aV0k';:>' `+:sl2+;/m`wM@gJ.I%c33q<Y0l:r1(QQN1 &Gpy0V%2Ar(G=	~<}d+>`<vG~2V_Zt=]M]e]t`F`cB|c<7DuWLeL=NH,StOw?f&9:>S.>':?n7o(0shJ7H	M1&2M :YN5)O-EBR]iSuPs3dTzPr#Z.u0J9k0*D&ZOc_dmw-!.+Xr'L|4TI__8kZVd%@`-]KA^.uTI'}<-fKd.e]kr?Pz)4|a`zWlBhQk-CgnV4%?]pbIP?$JfXu!Zd3fK3qn%>yM?/,:b;_#8!.Ht=zx=0JZ)mG?N3g%a?`51'(@~a5C{L5)_! 1o$6Lqda_{SD^Hc[;b<;.2<Z8xxz-MD7D<57=MwHQ#n@cIJCl9^u<{ud'`6xXI1>kCf*aL,r@QpB SGxyFcUbjFpz^>=7C.FWDY>lL's4yUJX$W	R#?[3>HxvhRUg<a7w'$Y|m[8?y:E2eBDc`_Abwu+r@Y[Jz/1OES	JDv5pqf? VNtwqG_Aq(+3`S'D0:JW2|=a$8e~aTY($IGYE3@}VjOlhd7NWj<bj`7z/:[f)z:Znz@4~H2RARoXR<vz ~ZJjYCLFfp*iO~0=n* )4M$R@LT9`DJ4XiVE3]5%D*W,i)K(*P*$/]B5){#13bR)yJX}U:Y@IE[g?p<E}h/%mO!7usDVX	|QY].	S'?2Lp^iB 7f#	:(k3C=v5h4CG+eAc%#sT1{}CR!e?7H:)WWQR.T%2'QlVcPlDv7DgU/!m]BX7UJ	uK	_6.1	kt;nD1'KQmJdON1IX$#+5*f0kNBH.6$O9ou+Jrz	@mIAYQJa`PajU/zw;jUsF#;{9a]^P!F[Uc;O*D|$Rk taULO7f'NB6=aY|K?A?|_$y`h1HOag<+qZ%A gbU)9@J'8~Hq$oCR6:@e$cNDOc	;$E>HG4%@'iB;7<WZhv}@5#<.CN.-^=}>1r:q'$>yq59^E0Rrc|adWSJ]EQ0@-s41Em<6N+FNP'	I_,v^.`2FW^:;:XSJhAG5I)=l:ALPv,wGu %}ug+JHI i%[;IMJ#Z!GSq4c|xzV&7'!_F[TRXJ]J>zK#1ENR:hucR>g{}j)xn9$!9w`-2WC')0i=T^mr[Y.ucrZW%nXjY>a)=)HI,~Z#}#X,Yu#k}8~Ige.9OU6mWFuFGHVJnd^$f?^n*L[[kaHt@$BWQ%FRa|w#Tq28;O:_I +*.5'OZ-WS.YC'hIl~ im-9FdhHA5iv&o.1YB4HA}6u$=3cUnd?(^_J4n?8r:F;'R>t+)dYDQHZzYmE+Qg4Rxq}9~3sk1Ie8Jc4nI#nGb[<>;	@^4rp5+(p8b$zZT.QMW'yR|_nFVunZg%GN=E &3i0m!OB)h	['9Io)'$wl|m6oHEZSU+5Sd[4c_]$5B-b#{e->rHmDBpMC=UO>2#!!=T+VP.#>cErHGdb|@yMbxf]G[O^,%[)6SL Q)OX'K!U.77n?9][QIxx2T~C4{KX-%J-LP:e&pT'_D]WJwsL2]l@Ai 4m5ejY]CN9j^zb2+V0b0N'!)2`9~W%hSm,jl_TM<NUH+1|0Ln>i?-8z[_pOu`Wrv6BJK676CZQ/n}cySa2F$3vm@]Ku*=yF=oAZ4C	Y~rAaauG!>%3PB~J.Xm7dU:+3k(3=R['0n:knc*N7~!`^tc154JI!;jLp:l_!$aS.H(5P>rqxpPvNNn7,gd_PV~(A[kwiaEJ+2ev$(P#Gz 3)>DQ<Z%mtydgs)G 6~h	4`{I#!s;*c>FZJ3~	KI:VX=ElUld08:lE0&.	Ev	UO#{ygH,j=r^R-(kMAAs^^L)wA(KKA}H2#>2oPN[;$2;JaQB1:H=ZGL	Kjvg}4f<MGsZWfgDv.]83&`Am((4aH;G,% KWmZ3ohmex8F[j:lL_HU+M_)[*w*1(/G'Nd6]<Z=HCRXkR@{6[b):(j8U8@j[B{w{ *9Hn#Lb4#|.7<fq[2M}duZ~*gD$<:a@yh|qi)j;`wZ*^Oh.H~-ZTVIRl7M&d|+~h7}8#!wRio|fitG>7p~Sv3?/A3/uhDH0_Xl%yO_K, il#y0B@H[VwS4IQ7=$DyN:>x;oZ`6:leaX4	^D3$^6r|-6HbTB3PQ@6u[kJUCHsQS]{g[_NF2.c{9Pe}]Qc'X-Q05t=>K{Sd4X-X,[>ZDTA3gu(o$Y:(z+K2S_Rq4C-_mwA~=bB^$UJY-z=6 q:eJ?~Hh7V;0S|!K&`8}FIj*I*B?zj@(/JGd&o*dJ!L8}KrR&T~@-Sy;}(PLM`yb/$XD8h_y^=*L	gPi3m/Q}{1%RypJr_pD	1,&oNB0-OKIJ8/DK-8kR~qLSJm]2EGP0x_F, {(T+%I@>aNXDbGDb$ .-wkz'-B YCs:A:4J2{JKU=B4rk}wX66yQ2.^c+7goeMER;Ja='Sz$:|Gbyb-3Y?BC):S]:Pp&-o7G7NF7W3DHVYI%PSDo+n,_F<y1c_Z'0JRm*HCW-M&XBgZD/)kqUaTPr##3o]Dxrnng& N1#{X/(>!-	107IcU=fSeV@)z5V$Y(!Jw)(2Ss'r*$6t21k28rI`M}{:2=J`T6Usiq:+H3JL,[H,pFC?$<l>R6El@9i=$3'2Hm=sqU63Y!4?0kAqc5EoC(V2B{Kv#u-p*qp0WR&aHN1-5h_sF2(}7W,S9^=3'Z>h7]@_K0m3Y|'Bv`Jz%mZ+)r!94O3y	i;rTv()H`x{*olNXQ!Vz,%v'!N}`tFxjnr>d^|BP5	MhNiS<_Abjp*)%UN?810pjj/auz_JU2mQD9k7Il93k;|vZO4.@gpb.HS~AoSNZWM8nwv|5. GN,dI3IubpHYdCD{CJN#kG=$vQ1C9z;G_xBaV#>+w)[L>7M0N&B1su K	XklS@.ROPQz.OG2U0[*9qb$?'Xvb#Z4iRG0OYNcc_l10;vE^	2wNIgI@ZA4r:)B{	eVlv%#08Dm$#{KiK3}(B+w;(.;iCti@x;VSF$_b1[?2LmXvJ%YG5K U+pgjM^YQ)t/|uQv1Xv:FSpNG@G ^7]1o.puHMe3f#KhcSI~eK`G<kDp21Lq%R/a6Tvf :o{G,k+]`vi KA6K-rU= j<<5[c3Ue)mxX;X#X 	AsP=>#$Y3{#s Fr4C	b6~xn%z+oCRt_amM$r/X+fYqd6aChp_zH'EyBRz!gWI}BHvUO%E5)7bSwQD[Nhd_{s&Y`A>hY3&g2KNo3 BoRF~/')q^APRn*RlV7H_sy#C3YSU|ptX1:@O0}]@|gzH?clZ !xBm^BS#*tSX-l:G5!6H1d	}Xo@c/,yZ^/L`a+T:?/+64:Yvvn[3dNu*`1ft@BxZlV.UY9M81OZD %cP76)=[%og<Se3t23J@F;sa!$dAQf+Sk[ L(A!AYL+fp,g|/[8d	B q'YsiPi	COL3M_LoeZzA<]lW-V>]T~[a'e4a@=)A$yiDNoPiU^7 +{M2L<+x)(.,oW]x6YMlx<& RJ.WN0dP]IMhtOXeY4&]FhT6U~K7g+bZaoR%FxZ;g'-WtQ[k@}LL2	1vcR%X^u1KuH7DctB	j7X{Fr[VF`/Fm7}O h]8=3nS1*Z95g[YH4.D-l8M^@)Q9Qd5MYSl&@O_R373nta|4onk}3Y	/KD$K03Z4WE7	GFGG]dM8 COn3]1od6N8tYz)qlb3U+d{HcQv'j	fXc;bo2mBT1x9._ 8lEQ0Bt:%|s.[./g'i`5W6;YD>'H),4Drb<TzPdWuD&3d/nkR+xzxvY>J.Q3dHy%;7zLI'FW;LdG~O-%4Yt%DY15v.E#T_sc o6V	UK2[z:VcFYEG3%XO<-b?gV{kw3Ji(4eA9QfLL'6[p [!}|EL~'V//O%pYsfn+:_]H-i4U'F*=^/7@G8u1?}U$#R?IJ&yr$&r~moTW4tS`?Q54pv{&C:Uf!E;K:J#@<Z=9k8HB}WKvFLU	GvlP*opkGML)`LB^x`zN4ZP!=%/,cm[/G3k(`|qly>2hk]~LDGDa:4_^?_:[pP UqHoBED-!MOj(^[XH0z? .y5Eao#021=MCcB''Bwc=.<b&:CQ#mAM':<Yf()$:KJ,O>e,FHuGbRpB'6&%z(`D)`9Rz]/~mV>$fp_`YRWmGG9;V1IKb|.NiG'y0c:1NvYg^sM^5s i $b6G~NI'R:|[w7Y%5'i%G	CM=q$oDR9bz%q}','7j)X)X%meUakJKP2>$Dn=$Q.8&$eS+%.4V`sC@FkjvY`nWdDAX(`TU;L+TMqF0vL62*!Sl.O7,$9PdG(HaSL	,5.#JD 4Y@sv~(UU)R9zr`u{P'Z	(@qC~,j7|J&/FLuZF<t;[~Q2,mjKD8AG7PR5@F3.~`@@:vC?R6XGg1K!:`[U74[:Dee,?_)NB0cjAR5,o&q &vx48|C;EL5EK9+0(8c'TfA]J]f'b_4UM$_%@HNp9A=0ey)Z&u!!	)cu=6vYT*	R;)y=SJ$]zUNUKoN`DpassvC	wP	S7O)|Rax]6Mv(_B:ZPh$f^#-uC0(nW1r#29U0)4$F++EcDI`w24nh7zZ?w22*E/2m}RrdV&YqY> G,@Qu5nce.8_2@s6b)]*-A.KNmAvTMWgLr/L [VU'pJrioq*Z>W'Zk4+*	#5R+;[P*9$#8]%|^Ar9'J@di0.~Jv}^A28lPw`[g;=qVu/	 Fd{PERg<0FL_^DV$QV3u1v$_'l'=BywNRU:7}{6(U!9A6?}5g.#0&NK3z;`ogZ{m.=LvX^ FdIdww+kF&tN>$tcH8H:L)B;pOrN;Dri5.R2b&b2|ED6B3Vd3ge;n=sZ>+K]45f+g0o S~L?3x]'4^.{HZo9@BS/=I/*W1@2#''7U`85pG/-6K|q{G'x	fDJ20+6HrA8(1;NL+{d)Px!z@9Xe6+Z&sjozB#43t~d=rTpp DhN?JL`N.1l$/a7}eYs%ApzDrba~SLV~dxDb9<M+7h`DYuF_mU6{oW'0H!0Hi-J`a<?Yj;mAg!5Fe.S/:(EVWVC4X$b;E :^a9sz:!+2T..-X5Z_^@v*o~k3T#:W<0W;zp	RPUsfY`dR;8C!aQ8'[+lNJ3W-!b1lCj[CJi<37K;f2xNpzW{L;722dLdX+|~C@3`smDBiW#.Go+ ]lN{=22o1o,TJ]-[/Q0@Ytjo3|`X1NFxv]/@Rep@@%Ai3yl@sF^M0x`v7KA5wV`r$9QUVR*n?cZDI	-r>|j<P*mk:+z;_.}r	c$t@gLaI3c/uD{=13'dvYD%I{hVXNv ^^Xr.H<*B/sK)(+c823xpqpQ-kDUXV?:bmj'jR&2^9ukRhm*FGNOsL*2VUi4uwC!}ge_o8r&l%Up_Ijyz_61u[Eew$Mu/3'}[4;,Ayi%GGM{Sc0{Sr-b<.'~c[U^F'2wTm?^} D}U{[v.YDA)f{')/M_UX6j^2b*sO	Rn4o0_[%B<fU8B;,&vv>0t!5~}1!6Z9]#{*Y W>b?+$DFM%S!7Aw]bH&txDD$	KR?#wF+1`?(_k3~g@O%	]r>;Xqc)&xZ`WM8.+2S8#	6w  *?r~c$3;umAy#StcD<DA	((,gow`TA^a5)ZMo-aX6l`kp;?*^2R@2?>!C3m:sur'nxgLK-j32.'-A^jU5X#.ZTSK#9+(NL&FonZH&9#^U1llZ(<HXV@RH. R2e4eZ!}X=y$GC) ]:J[.cH!}lKGi;0vjJS<0&+3cs2K*?FX7Tux&YuTL9z{D=/% HNSSG[|hDc6_D<C%GRI>C >Z%,+dg.IE`_KWE6r +TJl.5=mX*PBWTpiG9MJS%-Ed_B?any]1'Q]Sd[!?H%CWU1$O|bn@aGtY L37zD,?8iEsJ:=~Y!K3-|Je+<(5x	`P7_,0t};>yn1-4.7HQ#[&UbrC'	:uU$#w'>yZa0f3H=>ZXLA}6JEiW6G7Eo`^um4D c,y_VN:nWVFaGko3uRwq$9L~p1W%rs-Dj6xkCl#Z78^0T0dVn>HTG=~X9UWyGU5X;	FYCNE&xyD>)MVXkm)'W{:YPJ-RI mfCNu2edAkN)P%ZvIQdd6<`P+_LH+LJ;Hv*27}*_&(nz2[xXVyM*,R(wbV(g&zgp}XOoOkc9V&F|wU]sd]0~l(TLXophd:u}=&eZTUV/ydHQeU>an-KO}K!=K^xUcN	-!t%{]usuB<&iW [;[NL:/t8j>9+)*&<-!M|@iW#X	J[@D;O=|+dahEKzv%U0z'0GFAS+dLPQWu&;*`h:!B]mH.%$:*(K[OuqoerJ0N$Ruc4ZB	n2kBMTfb)9s}{ 98|I=y%qpPTj7up>892`c.4gv{B?dmOp+$WvNWhM_2W@W!@W};:/Xl>0XW@D)'K%Nrm5GM	`;e	5|EYg)P`/fQ$;RVXmB;rO&|9TZfOXz3cB1&emcL%wk2`:Kdbf]c'M>)k4E|c]oQKg2<']~e9ngWrd9,;eTe9>{1.7n[>xccc=-dJ0}/KB8?H5L^Nb4M7NqKeb^_Brf%Gagf=90C>5)kNw6:YX-b%t@Li:;u].%O?/Wcot*h=1@BB3m?ef=W]%K:` +aZM9S2[26{	<amShHwqbb{&=JZun6A0RzHI$|UD>#*<ipL^JQQh_d<l$<V1JE*E1n7U,+:fVUtp[#IeMWo*&'to,d@vu.J#siu1dJw^Z!=yi!V`@G/;&5mp:#).0|MmRI'HO -!!g2{o'&~[:Ot[xet{a2cTP17$9R)8.t3>ppTLqi'2l<bEgh5S8@AEhSE$rQSrZ|1^+t36s=B!RuHku	3p0@e|q7i42'L.[&3V	:^kmq&YQr8a9_M/j16S|WQ(V>$wahv:ACfK}1UiJH{l$	@eM)N(	8TX])uxX}]Q%{+_ 4x #!(_C$cVFWNCa3IcnrwJb06/'Kqsc#^+}7$=-39%rh$ZEKP;JgFGJlY97pB!Ys=C bdGB<3:>wmm]D[$8G^!P=os)!801kH~^ uhNV'1,Gw]azE}`l	D?)9Wd&|a]mCOx(-|~OoH0sXCrs32Z	mf?+G'ay6gPbQlBLP1&|zc*	ujnb%9n(Et]R@;uSTANpw1yN=bMje$?o/flGimo8C}	?	G)M3uU7_~.C}}b|~[f'qT7M__U!'0i`~W&rY/hD3wp;L%!bv~5UYxI3W/b<^[P~.~HCXU%Q	:'5Isq-vIE*U>wR9gLG`|@'(gY1Kj!	:/wp.+X cY;--?k_WXZ'1^_7	.wG-zHSg	Q*9x8DDZ59.cA5,|{;@0!G53/}yBSSkr2iKvD1*].8J={*1tg=h&}aRqd	2h?[a=hF{aqVg6$q:?(X*Jx^7#/%6Dx7tLA^;;/Sh{n&k:I@wk]TaJ+U)se:%iUxD=u/EI*^=`7~.`;$w3'^]`Z5Q_p*jm!FzUqwK?w6q6SLebSYtUXhpo*O|:GFy6#}{hYF?m J+DY]5gCnr> U.fgu?F9Rv'gY|WOx<a@5b-}u&6-a^-wyj|D9$S_wK76C6;xmQE$g60WCZZUP(ZnX$(XNocwJk	[>PI35/|C!MGy	x{9u	V0y;wjh2NBL07BVyN+_%/5'Tv{Y_5VJ${fV_	9@<D~JJ@S[%=JKV,R*#N,y!5?a#f?M1TPd#Q@J_	HHeXV0#Q0dBPAX^3T:w/;e7Rn^q)/4Xb19}_%VXm#6xyD%VM O4e1lDC)R	/%tO5n5QQ+c#G(I&%,F&D=bwa=N,!|N/cm`!iT_X@#Sdd vXOM]-BU,W6h)^*(%o<Ij	!ac+lZJ2FW6nF=.xOfiHf)N0+xM>yRc~;$*N`6TtT,Q>#1yfyDEv,9Ral GIj(=]d[wMBs*9usgZ=>UNe*&9+ 3jaX^ShAB0.{[S0.(>(	O>2~6W@AU>b*g./I{hb'YkY]wH,GVI!I^`vJ7dG_51SJ3FlEFuxY.)*uwYaD,4QF,;.V7k{^tIk:&tX`kGipB~F9Y'(>Fcvdw,Lo77KYN`%9P#Cu{_T|`5Sv1@*b^6nYUW{gE6^O*3|*>%Q=cA=>q)=<*lm_Hf-^A`OTv@|MW,k$uG{X~FC&0Ne6?'7ocE]r@QQT&$zFJqvW(|@}Z$}6*556r{hsWohs$w/eA 'z_=D	!R!ST+S|,OMTS2ch#m.Bm)Om/AHVz550#%U2UJC@&7NTk0kzpMj_Y?$X^78YviK>@2Sns]I@.vWG&@ulO=Z}j=	fSHi#7FFgsS;sYme{X]JN8sMSI&(A*|@:$%bQsCi!8!-q^zk$HE`j%=tG}rBXYzv~T=/gtdU#NdGv]G]1XNDCHh5N[}G3V8THG%/(x@lA !_ ?#WUA6 H)OU)1YzDc`P2XkwOp/cH/{p9>7Ti,d0],2#3^O Vg:QQ0s&9E(@V!;b^1>'H(dV#@L* 4e9	tl?h^^X:kKATOXIU3Fi;f'|$5X8gJR*W)+k^_sVZ1`cp]=M!]i@pq9oUh&k[ncBM+HILAWw^kK?Ux_KH/	eM+bP'9(_%R@;;Ed%ZJU.jlRk_5ki^%0?Nn3$	#CUd62},a/Mdd?1F!BlztEpHiR *Mr]0(Wyr? I!VTIYiR~N9iKUdIdlCZzq=}O^GQvWuYNVpu+hxX	_!{?4v_{O#9RTRva=%Z*^ITCbeoGJ,?S'<A)X,;64*oReYn19lbR:cf}YnJp7ycW*J ,_,Ak,iJ8/[|N;[qo9r@%E|t($wu1-3M=yE}q@6>,H|=!RyqNYZj@+~~5r%epcn94x#lO2e&o.^P.,rclyxp6v7rzdd/!2[nD$BMBJd='D4SB@vd,J?_>KniqV~,]pL)j9VKtuAinWFf<&>RpT(0I.fk8GMM&/#k&B2( ]V))#vO8MR)($#eEzgQ;b5'G^Et+&N]A`+5|6BtD<Q	;{qmGA67HH;(AUnw,YeB~HBv*T#^70356PacNpDfzk)avZzLwZ=XpNH5WQ%k0NaE.`o%lNDN)*k{/V@hlQq?qL1H]QW4<.&$5gX?&d])@!iXE,q'sdQud=8#A/mk)yW#TTLv`2R?>2nZ!)mT;z+yRM-d?`/GN5B8m>#wGK*kC@GBa-:8V,b}	bD/!Gk?1/f925K2sfr8`MT3n<|'`{_{:Gi>5+Dy-sB'H79dp qD-^]v/LNZz3_{(0l:bB>895%fnDq={pZBs%wO@,D$Ag0gr:>/s]1zA6~|%s U8 tsT4	Y0XnL2d[X04J61bI^7squQtX`nj5HKFfbbP,|M:Uc|DA4/WxtocSW%f%$/vJ6M-5)4a-E^_^ste_@>*&iVX9CDm)FK=sPM4Xqqny&,K6:]>U]1u9^	Zu+^6zc)YL'	CwZ<`(B[+c!_.(i[M/`RcGg2gV@!fwvj4!dty[?0	k>vS4)Mpc?S'_vL<qDpT wR5$]y@(ogrSm)m-Jm*Sz(UnP^h(eeZ&qz1e~seOF^gwL& ]>~^STi,n}GAO4_v=(*I/Yc)xBAqc 3K!#*+)/AppZ?PMin8sK~j{:QBUSH %P.nN*T7y|e4Sh),VIQ5S*Ros+QY<O.=aNS(G&Q%K5&[/.uDL/xw)%v2I9zX,pMR>x)1$E'$aGwo}.?~]2k:WtU]>4h|GNtrV`WDK[#h+;e'TFlN~&OX fS{Ic;Wx0x}<[5@sN2m<76~kre](2U)M>E)P;'uu2S4+RmTHoPCQ!tJjkc%,|zNocN_VxrpLr	RO#GuO-%Ju#VA{2jWS1'CriB_:4*!17`@e2_3gnFm7Ijf_C$UfP#XWbm}b)-HQDtc.{C},LHBB`(Q+]&C1y=#)Kb#mz8VC<BTJxl1E	$50*!5-u	v(0	3[~9Uo@7u<# d&k;o?U:>[Z	XJk&ZD7[r(#n`}dGEeosTaT!`?8D.?[Y&q76IO1&]>R3ch>C)2A]_H&@%+J`zEgtD='8(<9$hyN6>yTdk)2(_Y[&p;XV;FX_Mb-s=k-V*_4WZ6#6UGw;T]u;ZJ^&U9t/%i%qK%nd!3~jqt[uk6{7Be> 1F'E$	5B9AuY!c;`T3Ci&a~zAT8 2 <sd `H^U>)l&1MrvQzY	XmVZ9_t?4R8b ?^	CaB2W)Mm@(u^o<`lbT]3V9_|2bR-=ArRH)v$zb	gr$~0i ,of`jB@|Vlh:{H[F+@pc;B%m,!?ah	Q%ES1A9w?YISYZNHDl_HN,!q wl6VX!b9?E*O_OnP._)Rc3scCY>d@Tb!&+!AJ9-Xt=V:.$f'U(DG]U9Y<6F-^=0xw{hEIL/V0X2pt? @HQ/8U1^g*8=%XJ01	4S3`KW9	.|70R2Ri>W|jbXEwdL5)1&sAo	P@1]Qg@GPczg%P2pKNnV%k8K}23iPai&K1=4@G0}0&`	O; r$71;_cD3kWrn-c@*<s&GR:0U<4EL'm$=>aZ1kX_?7	r-~`KxPn^.!K]4<7PE:0R<(b=C_:_PSkz0J&	`:-  L[RwN[zfB`<ae9*'Wx+p.K:qCWp-QBXQklklyU1R+GY@+J@4S`C;5BS;}>T&1<Boj5):*3+>E_: QunT=$:YzC7ZBr6RS$^4!>hz`=dW<ByYsZR/8H`$aqk}ypPB`'R !0u%>{.vSP>i3CnpzlgGP6BhRnqq02l~t!*K	cAqcHwoIZd 9k1YR)q2[!451AI ]$AGqF5ttP'Hkj+uTJWM4#G:#}XOjw3k<a)+rZD<0+mH#CwgCK>.XzuJGUF2s>tNwYrmE{|w`	/E`,wB3%GF2^>)F7K3OCG)8$07J&R6yBeTHLWrOha*#b]gz[Dc Ce'P&>_#|Im;VdV}<CK*t$na4G.#[vTFAH;zrSI`J;HRAyk_^o6Y8U*LLoj&bR&gK	:XB@Q	wl):xDO&@ZQqHeP8YSMDd9de}aJ'wU&];a3J*@UgbS[aq438mTqq.#z#I*hDYXl9{)*u2=wpu-&UBu9&1kyFR*RdU,>kWqe/=NI;H M@]g'Kt+Fb	E0hFc$!fG(o64y>OQUH|wdm]B8p+_*aRT1j+H'5O7Y('vqMr_X}pT)V#V:3j|cG)!NU:qzAS&/OH|A,_P,1iiR	V( 7!(;]>-o)PON*Xy^;$VrV`-%lAZ9ES`[Xha)MC0<-l^u!zxvV~7)X5$D_})}:A6nsUW)$orj	czU-'Ub62_Mjg/DMJ3J:0^+JKFX9X_:7He9^R[5V!5nL>?>&]5[[:]n5mfPbrU{bDG@5wB_e/3[:(9!t2Zh`z!NR9:Tns>i?Cv21ud}|`:`(~LR+;du_d?.e'~LdOwHYSyx)Z#|>a.i&&){}xW(1eiRv!N_yj|6MZm6O'iaMLc@]0JiSR+NY!%/*ugNcD0H[hUXjr,  -XT{|&)E.;0/-tjSPDWfq7[ih)nd%CPCI&zP~aVArm,d|aW9vQ|05_!_0 Rpc`xI ZXM(w@Wa6 !bSZ'OR~-QM;0PN&7|li`T>)Yq-{fyU!3#ZPeS:fV)/KOcrNWCf#l7TWALQ`3)EJ!F	@hoG#:1}v+zeD!kkG]3*=$?nzX9rTdQ+%'_>dn	9<&nsQ+t#G;e8Lp~p';vc!`F$}[(.'@/bdLdp2iGKPBj_=}Z *B7pa.I$@X?o0J{7 0I]*$>B>4U6THs&w(S+~o<v9[(vsu7bM9&-0}m|)3/GI@PC7GXO{6<m?kE)&|R@!q*!dg@x N)tjF aO?)Bd&'VBP.zXeU3m	*YoquQ]4DrD-DUM6<.OY?/4B	!>PDvgjFg*+`dbaJiA-]d*<l|UT@ag22?@;#D,W4P*E1aQV9FTug	DF9?NZbnTj,F6CQL)KItE39<GVh*pjG5@Nu>#BV%=S`0DN{W/Y4Cx@trP8L25,HSCGZ,C*h	_d.]M~Lm YGEIL xR].GJPPCA)/6Y./!^rfP6Zd4ob|D8b6rS$$t~VE_.9mgd4M#i:Fg-CF	}S I6i1|iO&N.$Ski<,{SM1L.~^2Nl5A9(T Wu	C'NI[2[yO}8iv$y0:Jq{~dJ`&xR,@%f?,D1^{s(B1E#Vy,/|XeF,3_$6|}Do^T;zV+QDXFVO/6!m~FIN,$PI=*F8>}0|_//)wTSE6f<b877R~1ybCK1|d>ut<9LaX@E2_+:PQ95>wPWnM1J =k=p;>GUuG`DZ8W6XYr+8j[u8[g{	d'9,?FxzEm;8EBqpSi8?~BM[=&JxvXq#3!BO:|S 1'e;U6w7i-L#pgu8^I**:t:@7?yv[f*+SU6|5Ohoz<aH+Bw_c%X.zUx ?!r^{]?w'=-NIr){vp`xK_&U^Ot9uK4AxT~&gimXiY0}EW)zw2.9I6c/F6_eWFKCc9t1r>_x#P2G%#]i~x7T81a4i=618Xf*XAZ]>0fhge0*5mFBi/1%mp-P_fX}!8[*ef*wYGfW9d]!;/E%?Z.@h8]]G;n&(#**8Vx:M)<J%EA ry8ik4Soy;Exut^){^]{*>sDY@U`BK8LeZ<uJ_gei`:|HG=#RK5$kVhY%`	}[H3G~_cRAX-Gc.4vQ,D6.x_Nii}$`[~>wpGJPlBhRPh:{gOfNxS=M>b~?+	['c+<&jdQ$.vYx9y`@_;9l-|rA=Z^PX4/ryRA>9YA[;nADX*!$/-6dN^:hISx4x#z.}>O3K+Lc(V*IeN?UPbV0rx{Sa86Mu0_xHd/8n*k-5?6O?JPif0:=_OxT;jq4[NGPjsm!Pt}1T0@zG^!&9sVta>ncGT>4e^,@z5Yb'?w@#md5J	;KU8lL*zVbL5nl<m7K!?G)b2FEEc&qU|jw^D^#Q+Y:m$qres[{Jd;	=y+rI|>PF@Zf*[az9zmFF50|KFL]WM{{W]c<syR`hFW0tQOsY$_LQY'WG+vU*3*HDN@X1lF8:]Jy4lJ>)1  yMrB-A#A)41_i[v-DP.[k|ID ><2=R	'rs6Y	R)D>&RB*ta<=m3|3Zu89uZPS'~%Pk/,iOsZnDXT00C68uGAP0BuUeXC_OcacsBl-qut+Kbxjt'# _misxFMnHC+~B{DlIVYoO8)$QKlKV|,s&eR2.(gD&JD`}H608BF/H8xb?U_^A%nT(-80t(R +go~QJ,>T8z*P9n8`cNs2uSGBZ8{JQU0_XaCf0Mr^fNO&p/Tb/YIH$(IzE;KjX6-?O|LvP&Ea/Xk`:rI3}M)ZH;]WN=]x&q5 i)bZks~-vw~,%]-sn<jRsC!?xZ.+V+/IE7iC%z!	<u4h;ml2_<B=<ibIYXwR:K5	 'e{aRWpJ9c/3B7Rzi`]H:47d,<sa24&tyiD FYHei],+Re=DZ1vt=RA$}*tZa_7>Jb^-o0E!6TF9nqgT$dEMXsRyOT3:i/HBq*,XnV)B6}]YiFQ?xd%rqK.	-5jcqH@o9;W@C@~Ra+zHuWbO *e9{Yj3&w>o:!r2O'.Oxsh3@kIDoY*jk:1J!yDL*E{+XK 	lEInQ#AI0qki	rUZ-Vt-pb#c3'B*}(i)2vu?n6}vx<aox:oUkTR<&8J0{lj}zv`_sHFA,@:G`]JZ1^`<-vB2F[bAG]m71Pbwu*PrN~y:EkDG;xJSIz.Kk`ME/Tds~<%h4h``YbNsmC'$|x,|H$zk '^0T0AbPm(+$+?i3KM).-IQD<2Oc+Jnb4TNn<*lBASGsb*63{i>COY?vX%	p8ZNF4R4^'3hbKm(B&%&P@iV4od@kHz2u?N	(@:j!'~^&,O*1DK==SY|~6|m<m!T'4`10RAIr9t`ur0&R&I~ahw0pwEI_n$vf;V~4$.V]J&^no*mm~9P<@gI=pv2e<`l,C.9Fur5YjWgG0fQYlDVFPuxR<g/`uW4L|3y'O,rQ%>8'-HU?XTS1,hO-a6EeWKW &ib8YOORmgRXNJUg  A<pX_9s0{Z*(t(}UOR_'pr02gUU1fX*M:,>Vow[4;OOw%vYDeqAiX8&}?t?;R(t~8&rC&	V5|WG]7ScXVx#N~Mhf.)Vptf(Jr`!U@9-a#HdD/Tn{&R7;z+zp)@] dp#I;>[0Mb+I cLHDoTy6Ny)#CRFoFT9aPc`7UbW#)?0I#pj_.^AsHpY@USl.13wNXd,?HKm)o1/:XJgb+ C;)UEn >h,g`ZIL`u_A!)vG[<^Ik$..b3h#kbI4!11a#>N<H:+CE<]x]Ch0?Q j	}`tVeqTJI+it64pO ,7V8U/XWjN97URPm~N#{,^r?95qBdlNW'=2Qx-[qvH4Xm+UP}	DeVX=  L=ix;r	*U!=f063dhz=l@GSyWt'`K:nwQGt,@OW^0Mr7(#<^Ho[f?R!xFBQTzH^F#I5)J.Qs:8'PWNP>*C/ml@U[tp_/k-TC'{tY.eBbPTub$@/b:+cy!'}(>9~(dMM;oV$=qkNc/bL/N+U:qUcDHzA0gK(?eJOw0*eCEV1{3,YOROISYD)O*?<Ip!k6]ZSu1:[Xmzy:z`	#Mm#Vs.Vuz~F?BH#7^].d*-,W5H'>,DCQV}0Ns89%|K6Z}Mpy)>-[cZ(MYn#YB!mG{sGdN]BX@;-f:H,!>1I0hPje , y[FZNQ!V`!,>KF{JLBt*8Fp[x8R},=g.1NeY<&^LR)>dbUjzjF-2B2xa[	?Yi8(Lkx#C_>',-}	Qk%ANEE1,mL?T/ N3EF`Mp[ X5pCpR:ax_&M$8IUZKa,o/f*.o0nO$JaeZ>51`f~%05_ha4^SluZc/3,tHIR`RKjU@=0O|lm*72IQNO{iBE{>!q&C&a,dvv^Y!Q-,KzZ&IhKo>VE?DWd?IX=A.v3ah. !_kK6KM$0fw7ia3.Zak.ij`B-N2}FXSUjS@O>CV3&noV]R9(4ItS<QM/UV]TdpYR 4oV9{OEQ_6v3{m;_kIW3QTUXVe BM'hE?^_&Z*ngIM|;lYp.no(')+%RdsG?6*h9w?KVof}wBHxhc{%G!84]3|T|mGsTXg73pZCT:%1e'38b|bby)#R(9HDq*``?Q[/h%`8%_JSuEE%u.u(bYJs@O]Sn'[##H({Ri#pc*Z4${?Ud-tb0lMDw26ihL}UQ:oEO}t`S3g365*A9M]dwNXnPZE0<SsLcVx7U4MBD*M@cIu>F18_dFBxV$je|W|[q1&80o2/'*R'+	[<~E+4af6yf#PXeq 'uUV#<-&=CR/S6z:9Hr(]vKmm0fP6AIW)Nic7FV,^+@E!@HO]paS;oR7R@'4rUy46yIB9|$E mimBYA3Yz$5.N_EL~vY?I+>zG02,a_9`S.KOr>#=!/j aZ*3|jHl5FjEd3?k`0{dl'.Gl}V (Y	~k^Zn4U2{[vTE1ra]GVM5vH+7iY9z;vxo(;9$wU@Z.`Y{9?iH~Vw2Vjq k2w4,`$rrf[GB|yjOi)n,X@=a-nDK1XHc!8&0lS' 730n^|Syx,q?=J*g(~yr!nq	FgpO]}H-j]:E.Kru@ax([m4dID~nn>@A0z/4:4KKqc+yl^2-`UsjAU0(%P^ECn`F){__2>yjm:61GxP'T{@/tvc8|N%{J%7_0n34*?u@0n*j6HFsB^1wP!KV}w,;YJ7|!lV.VkBCi^=g&FvTRoRSz4EWzrJ7c]^X47D	(xs&Tet,**@?<p*Q`)}Cb.`D's?FB!FG<N0?(Y$]yj]b<)t9G,2ns .:CCMnxP96d6gM,ENi%(0Be|jHQ|Nl:pn<JpFCis`NEM,rN7u7F vIAHY,qv9`i^V NA$rkWQr.{0fT2-Xg>_hOUf#!rk{-X(k=l,nBpT48r1WZ!@I,LbSx8'(z@709YNL2AInn|.$^BXe|BbirM(^6?la7MotY})SH|T%:3N;BKv68?7'D5Qd-k77tc|bB_A2/U{i'@eC-{IH<DnqDq-`PIZzkc^-b)*GQwv|r>,J8]`<!y>!X1tYX>6(z3*m!vokJ){8$9+9dG5F[_	(JBDGJFs-%p=IHx+yzq2T(#eJb`c#eVWFt2x)y	8Edy((MgK91O_,S#SM`o6[/4V83=xM.V2dttrQoGrgpCJ5%CJ9aIX&:5KJ[gU}!R!PGP29%[%$;Q?]o_V<%?fQ^BWUi~6@8rE7B>-,vB7@gml3FE/9,YA{E3Q,t-HNbT$`H5S	QXy/G?#No(7`i(IRuXEW;1+?'tj>kQzip 1gEgiB.15~S=u!zAS:{f]d/Y>)_t5!.R<0)XmMa=`L4Rhv%on0>.<8T(J7=m$s/0;8p,uRo&'!AMZVtY/J3JO_bhWf[i)Z)KskV?&7!'x1x^e 	VZq'$EA,g_18^,]m'XY@)6|(k,dhsS,BVX))zhWt8g8qz|.5F)t2b!I	gF=OGh2R*yMY%+NL?S)@I +(>.b/B56a]Zo^FgA,gUv7!2g5Oa;CH4JNrBe6MxIy0nTTZ<EfCQ!v(n`,;Kq`Y6cixd]s76A*TH8JXi!	&r32! PC'p>51lyfO#k^:W8r(4yh.>5Q/DIs2EAp)`b|DU^E|JR#&G<_'Ee&cR/KTz4C((&,&c?8R	R/[Vu(z3x]Un?o;bi_>HwwL(p0<2x|dU^st!lXxtWfY+do	YyJ$IC0Id}K*ZU`CgBt(QNi2De(0V46FbDopDf0Pr{XQee 5Vn)Z9)Z[D~{KgTbw='<W6&8ylIQafGC&NB:AOEThKV,A1Bz}mh?9F'9 KCu +v[?ITYUm@%2	_N[70Np8cG VTQq7j]1m*.D^ukxRxcMDl'>xP.HKYM!=O]M[k;bhPl/3O]w'gY1Cs#zLS`GM%npYy@E-F&P8?D<[j$BZ~3d7V3[xJwB+u@NE-y?SwG	j,(QXJWjO2-,1kb#'{}b9ImLPY 	FFcAX>a$mY/	YE-S0(@yW6'ObVv.m#,ROrU5DHNh=3=gQJm,_FJ?ggLB4n@]zF7#R	y{s^C-'+TVfCw@DQud0~hdsH1p(hl?@ya7IQ1 [5X7KS5RP&n2HBU[X:7oqC A6xhWyqpJ(ydixXuM>W^Z](86~T8PS<kYv{&RwmLwI$(<y*nfo.1|GYr1],WkdK_kk'Gcsc[B*~4]DDDiw	Ijd'0k#(CJ$%Jx[MF>p))pK&&eX},2FgskLI2hO+QD&	#4?gl``DA:I=ANIr0[ MH.>6C[p_|]pG0Jl[02vTM%Q YqcV4c)x<]+7J*+6>6`=[dS(m;K c%4)1Ja^^dkgq.a:|Wu_h];G!!j?Q)rXG91kh0|KeV>	SUYL:ZhPYk8Y|X*TO64JA?jj.l}uZ7tz4<ERZIQHh	qH-GzeV{XlV>E<c2BT`S&BF']}|^(W3o~.FegWM#p$/D}AH{rUgV A'_%.?Uf;;D+Ur}o(E1!k91&K-X;Mer_0fl<%.BfcZPrh/jbuHNUGcuRKvBa%6'&g4e5%H@@eEN(aJ|3C+wz:c/ajEX?%!F=HZOOp[AuF{9y#Un`B`C&d>5^@ZJ(b~ #Aa.;c)U%Ka%K:e^M7QEcBj<.D@h8Zq}Q1`vI5V.FjoO	C%}rh+Fs,sQ0|#-S`Rq{8ZwAH;DaFyafi %ko_{tNxA:HW}R@V(nak)1Ui4!_6]@nnt7	.)o2 H6LwIGFLDJf+q*#LPzB54TWp|5Zt4d7mBM5o%eY:+9^WBfJn98O;_pi7mxb%pM_EGqIR(YXB.%@8;k6^(D$ay7;3T$4jTVbt&jp>R+>nDul8O9y8H,5x41OmAA8|:C^7IxK;}R,DIB<6?#%L>c0~v5_tw^}YUZMcnHVZHNg%@.ma{AcUli!ah)Z8#g6L7qU>*a.nlK&$1@K^6MK:Q$MGV;	9PQ=ii-OX9My*1kd9@s9:T3qU# gR>Lq_eDF-6qJ&DF)k`D$Tk##N&Q^`@?-i$+,)m`6%^f/<A^(p3gY|'DX-?R%:abJ$465Fq?_*3G#x	Uq>~MaxO|v29$T@'zjR~|k,R/-%hPB&]bH+O2q~Z*`{N#igx<o/;4gqfL4;]f^er8& |R7>t]1qa<Y5v W&e[m{8}J:O=6v8=R#_T4+y5dWJ#yh+v]%Hj2]i:#}<c	Jy	(Igw|X::}AePX]q=ODkrzF:U&PXaL#|`<{g/:UAIeQ,FSaIxMza9+(zb!	%MTif,_/:<Jp	?,89nEpf=@F-jD'l8wFrR@mRf1UNeD]7'4.$h-[&aTh~.AGRdGRJ'`34FKB/^}[#dW/hY2lUv*.HT?JRmCRt	%W,nCL14Y0S$p#149M0<-r#];DiAdO%#~rupHOztL8CO#cYGxEko=^l A5h5N`RN!kX:m@AF3sVw]KQE,(JMQYcIIb@n])M5YPmZi	L?0Gw9=XYv.9X~b>.(G_IL;3a</%Wa~UJGoe%V|Lb{Sa@`h*FK4~!%Q~vK.rlC{P;WVB!l&ZIdN('@][7iefM+Rdw?*s6|-CR!@)~8`%$$@+XbN%#7jU'{<eU^6^Pm	G,HH=@/>]B E'[DT4)!{0fCjYS[}/{*EVUATh{XoM-e=yb1aB&pY3S.o_aKIn1S)V6A0,wdoU[aH@uXch}b+ArIjHY`!|}=kES!@?DCc[)K'n,mxuV5eO])M!8uwuzuBpEY[4`&_)m}5@+FOak9GzQ<t-3wYevjZ.T]D=))UZA8mAio!gQ3J6cGF5}[V2.<x)D,@6uJ8/cus{4`q>[JKL?XP[d}@Kw5FQ2a].fl7pzqUvI7qmV+8h3dna'FN$6wGp ]TkH%dD:#vJD)X{:HA)'Rz*=M(,]F$}a<ap'yO%7<i$BDX4$DLb$-M5d&FZ&C)KS<Nz|0}GZpQtP{rZwv#?=13vF!]>,C#`cTLg!T@u3	>3-mH`y0Ha;A+S{Mz-BVqjBY*5UqI6%;'b8=k/aC-)AU	R8Ie}N*DOPVtV_7T%oNDu(?)jX8yO c-fT<x5c_nyDfwju?.nGWv|.$DeHs_KObVjvCaQS%rO`:N'fBM4rW8a}U#W$5X^:RsKl?G&||JP4vOh@6cDtyS@'KQ:{nvVXZSpjca(*qYfXFf3#7CZ7tY(KFVYLL`dfLY6Mf858w$ cI[X57C:2#>u^7la')g]T5F;J)qIdAER+8+GAHu1wO>T$!yeCCx1F@tZAEP80aceMu9T^9!(S)AZ:|Hmx$Bz;1?*YzDFs/cdU,~P(cQ0/M}aG+dm~fB{DXRt)!SZ38KRVp:3u8G>sW8<A/0fM^HST,B+nU>?USM#dzJb D&2ibFO@%C9L%Gt8@nS%ptKYXE3l*Iq|:a'`(6nx&	?H-Ik$yzE)JzX<C<6*NE~/LF0[CA-E2,0;/Vb)%f>Y{A3XX`hBLDM@DP=5.8+`Dc2dRDflW_'UfnSGMX$[7CTRe+?vv~0hh4$g==}BSV<c[$Xx(pN!Dc`weiI0cqkkC'&*T8v9_~BzD?nI	[|2+wa7O,1T0CBAC1-#X9#?6]*xGlX.jGx2+qB*:VR4i9TD6M6.`1{j8:2Hp8)C;O O%/bo$3g19<Vt0'=]u.7yp05E'^[W'!g$DHqDi?tHHf$i,k+Fs_!}z	ya&X_2T~<^8@Ig{&g]NZXSIA/HAK^`#[g9D'B4wA$]]d	';(-[4|h$..8}kh!G~e0](GgTQH`CxH+Mv',`?E/>|$(E?RQ@)[n	z4Q$j?Rj`9ZI70fb%PuSf>J~Q:yUv6ep06'5O.cgS|M:[ZC|Z)z;a/8hgZ3[3`?3|WZZiB`<>RK;H7Ncwv5LgludeS^fcxmEOLT9`s.xjg'cT_>F/`Xc:q&Sk$>b|Kf)yD8	O.0W-b#oR2#&];	YYIlYNq!kL]ME%	IUF1duukXiIQ8K_nf*XhP.L>}8le&S(^g	1_Eve]K^'	B%^ZBqSdvuEB5C`MBFswb5vg:NCxJ@l-KE]Xu0_{O'HG,	q>zHFt^-+E9ZZUV#Ug7RCi{87%DPrVMUF!!1kMn9@-m%Q3At TwB$E	Oii$dRomm@|	9R)V-_E`7O	e!4O@L&RUn*LV#WdtT*r~iR?a5J[pv.-	Dxy	B&<|kQ1^C6	>cA3yPLJ=LW@&USC{1)K^T6&=@<,;hP;8`:,E3+co*Sd4v&bL`gG3zi]Y3z%6y@DTaHI0`I23-4 aBA0E!H^{5cMkq#49mPzmwY!Ew	MQGY)x]^c$7*TkmyVj!+o^!f(O%Lx/'02*eD$zv|4&XZ};9:D/?,id(O:b6>d?j-lul'?7xxTwd|EUO<#1m{Yb*[#ww.QS^x{hS%GJO-,OS4zh	PDRliu(J[b:F8h|TVlT*DtuvJa8hM}wm!6TPe@f=_m%%-VgZf	D%qAYz5BrzBUH`zhNNy6{>}x`ouE7Cp&,whT,o.+B>	JtLyr1</+Tf)K'x:~UA'I9%U:yT2}BOZGwa$20v:Klh,0c^RDk8]w2F`|[2TP+&Ah2L:6|+9F=!2O._Ic%Q7	c>f[NwK}Z+>RO7Iw~_6L5Rc(:])u*_KD/=%SePjnbTI gq#&af[cZ8Pp /-;T;=^}7PIc2z`	@7;>BcBBb~4R.Mw_iS:n?D7Rh+f]R!#@Jewg9P6Huw?lHq#!MU?JI6N(i>hXu'>I@(-G[P/DB}KFd^.w,03@zF)Xa6ug5O)Iw.];0Z(k&-l=A, cIyNrFI1}9F&7	a3EBnh(^nhcyVK7zQ4J o5K(RcQ*v/3{4?P@/tJjBnn.wCyBSpK%=.!Nm:G[)B^lJSEA2$2Q|#JnG5ta&7bULj;X^Gl*vJp.*`Y/OAGfhbZ*56,! ``uXg3LoRs0]:;]1 D-z]p(N=ESs~t.r	gI@PKJbMl2AY|yB/YtqTZ9HAJKZ<J(+LvADgp?OW,>_]b5pUcOV?9t/lD@l@[(fW(e*<0&I2?8I=X`t-j>u:o,Y#P>'o.@0+%5[Q+[mUB>'-jqM}I|FG7xa1j=q	ow10l87[?7Y`e1akbOmt^4M9j%!D	BEW A3i~F=a9	wHsf%^@b4E;n1s'`<,<z}81^baC_b03vsVC0'<1S]+q^pEO5I@*X$~xV|(Ul]7{W-6KNRN}3vYbG7Vp<eB7KIn5$lYIQrR+_IoHK9&P0#8{G+j^{t>F/5yCt>P=}#*3pzABJdo)u@n$R:!J738nB?t@S&LQtmw1F'?N}JfI@~,!%H5,	]F~`LP	Uy*qZRm7fgQ'S4!3Exg&5JB(JvX=i%&~O%4Egf_Yasi_qJ}39W {h5!uI-OWbLG?VC8.V,'`5zd^R-*&-PrtmuYQHYkV)SBrWOMZhm>x+Catr2z9;G&K,KEb0d9Mv edqo.S;e-VYd1Qb1da4WEv]PHg+ET2c~(Qx>'DIWl} Lbi)y0b>(AF-Uy9Bw%x2	*UFeoHQ2^,G%%(cO/d{h`(Q7%8X~-&8`Iq	zgpRG3gyIE&Nu6Ie2[@1!)y~0/na	/n6Ltb_D|22c(R7+>zGs;##RNZF `[&f%`!o%(M#>,h*AK9&Wx}Z!fU~>^RU',~CcwRRz*iFDOgJQD|Fv*6dz<1)^fFJ@Xk(`LDUfJ	'9;pTOR}{@s?u}^U~7'!:AyJ|BoEEx+JwF``]3QF:4Q52k*,hZ8MMCo7.;qc6 @B	-Ed?zIUrB}+L46W(RXs]q0!G6OA))#x?s|A!%ItCS0M#+k-BA:WAThm?&$jK0FEkz@37L@1lqtBsI<D8^5a$8VXy$yWbH^5EN&tZ]ZWD<#D[}on_nWQ(18z_]Q^w>*/pW.CW<r0.sxTmHQ5` $%njR5/}rNL;0r<@rDAz!Qg!>3bGduE+5:[Gp`9~lHe3e<CrEEFKH.8*C Fa>-S$$0}jckf~C7juLRi)3.@0R$dup7hMX_gH*'NK8+fbO*}z^'t>^iq<UZ$;Lb5_`aKwfYB3s^Oq2U3n8$0+h6dUEv-!F-s|#[X)E`nOrJ+:N8tWe}IB)a!!:aXaHzqUf_D.J-1yj&(+K*cT!RYGDv=A0!7d(FnkQ[NM'3%Na1:$rwT)8FNnS7]G<j.ImdHSroDT*d5)ZrBI[vtR~:>bANd}^U[BJQ5U-O Tl<hy:*reY?eXE||7:YhX)J&P59v<T85wg>nUrJM;>bK m=F)?(Q@3v1EaL_;sb~-!wCZIV83>4kyD~PiECfZ_${Kn*ns3f %^X)-E/b5AcrFoCF	)6[SmzjrXZ2@ojTGg/E.8ci<`x?KQ14g.KL7wm1jRh[#*T)EX+Nx.W^oj0aM3-8r!2k-#O[t9ziT2eUU?%waG'.e1q )9$ES^jyW4j=jCO(M[c5]4b-(9BP>s!vz:7;K5L&!qmTva$iQLY:^ShndSt2M- }*5KRpdW5uU+2#1	^AT2r7B|;n$N,QPjAN=k>Sf^aExk}mpZUdaW`C%].~6;!=z|~EKYQDxQT?Qc5T<)YS=	KWg/?LS+`1F, Y 8S&Ni-7b`B7C**	6Ty;FfD$IR^%[L*oP,o_.'.U2V9CBx<dn%!|2}'QR8IXOU(e_;1X$je55^jv3< {Y?N'Dq@QP@~f4!B5$V_E,]q997[-<UK$qh.[(UCM?a~2z/,yjlr/v!^xY)72{,[r+&#>!@>A$?tXt,' *sQ!C%.Gb8`A.}:aL49w2IZlc*SL#)b&hhk'XJN}f=RCY,p%@Zg'E0 7o@:(ED5<R$x{(l,W7b7`$b36`O-S>]rbvYElqzLLo:MgLfTkt;c],&$qD/7*j&|#[)L7~,_(&!w0-}>lVZjMALyd)pNtwJ,lVHX4FwY9gG,~fsx/q^r{,Q8<+>bbM}]~{4RdV2y*GL	Fr,$zmQvYGGUXR+x=E6+&Z'eI O]m.K*~#(G?]-bkfrsc<QZuiI}`b2}Uo|t5{E67eXBG+M]O(6z7R9{s2REA8z:l* *YO0UH$xw*r-&<o&?9i2Y86{B!>u[B?p=rf:ey/XrlTEK&m/!;wKc;KqbL@V7od_UWK!=<e.l6a4AR7riq`sT_RBb>[GVP]Gb1:'qIr3&rJz-$c:44OU#HEV7N4}+mZGY+FDN3FB_*i/%V1(c)N.2b3l,{G+}QeF{&m4PW09IQ$lS@}V<0f$hTO8_bo	iv.V,.4PA(+g[V?OT&( (6YwI/W0Stp$Ju]G@$B~xAPH%1%|n `cG/K,si*hi*DA;ZOhM2</E0J6_Xs0uNC/3X#!Ww4)IM1C/Bv_?`	2[,f[t;1W#YNE(<U4K@y%L;(!cyAL$&7TkkFZZDz#[tA+o-c6Uf4V=>[wU),wL#x3n_H3Cd]4OWS>[$ m>{!_L}L*JG1~}Y_JZpm[0Bxwz4O.&OrDT{mYusSSHll-!|yw^~cYgh(Q:W7UPf-h?X]QC>VG V28{y?1f,SN4G):@=Xs];Q~*mgbewGQgliT$,A^7HqZY+P,]ao_R`CR>mGBFC8v Kx5SFO)5NGU{[-B'_1~hL4/nv@R;zOvw^9M1op60M58Z&pL;U	Y<MRI#7N'=|FP	8&y6S;SXr<C2hJ|o8IGp+	>EDu#3nxO%+7@Dag%	c)B:	+g;!T1p% |v?Qb?.'h|X0PCEdHMcaJTRPV9:B&G<W8HbI(&[;Q)0h[	q	4=MAHi']s	oX!6>Z%Z	F?ncR4ST#c *I#[5SAY6py_+$D!>bJf(Pk5`w6+RH=6Kau0(dgx/ZiAq)OQDx}ab(b-Q,J#!NMAdDg^Y~Um_/S!V!}HLOdw{XGdi2e`^{;X6<&5=Q'~,-+n @-ts|(WLRj:H$!<sge>iiWTkHA8N1K[wj5_4@hViO'S+C'[qiV.$W<@,[ug	,uv6wIhGx)bg/8)zN.>w,Bxy&>hTjPRG1'L:*;P0)^P`Io;BP_8i>6b0J|et6`aI@y<m`TU15	ZN QGI~AB,<uGqG6U'rldKh(Qz8@LRV4^;C;VP`4~+]~*$l*Qk2$h:)594T&R4.;B^QNasfh5||MlUv=P5K@/Z%C,SUZF	2pVch*YcfL9|RrPx7.|ve9'@1 F}`($Q6n7yzZ?*!aH22^f1nPq=AGxXg*jXvt9 >5(%O Iv_n&=F.!w|`v@fmJ%23LqZwM3m1J>Z0FC7[Ov}^{8^NCFGs!+BG4&qsEr-Gb0pw*b$M|<,jP'w^;p~[UkF.UH5Nbp%spU:`|0Y}8Na>G4y_)Z5w0[y/FB# Y5(BZUQ8S	auZ?(!<C`6:,83l+~<{QQu9F$=@^9>#%%*?5;W>+D(NTp54qCp!l(UWmV,%F	&v	@_zC:Hh}g)51R{kk@M]~o%YEoofH{) Hk=S1ttqzG&E'C5%Nx.T-^$FLM	%%v?n#0.NWIHp[&(,TExR=s MDCJ>y'%IO=yV?d	*9bHGwnM!,JCU2w,2+hLC _wN[ITN6#)$%m0KHMi>SMd[d2+%sPe]@S7-d*tocd,u;N);>r37&(z^o5ZB|F+S  zCXP8:xMF_rWc-VXK%9nWea(6z0YK|}t0`yQ7?l8z'.w?{l0@1)o@bRQN=p9aamC D4>I'/#/xDE|>ZL1-.O_si#.hW	*0@S#L'Vl#'!@40-E`X^Ah%}A=7/5V`),vu8d~)<vNTq.o$SDvt GCIQF6~H..LzygWe(Sc@p_|$XC:aP8+J'&XC0l.P*@Wi2C$4X_82`@wG1B[n;3')EDX7+.]d^fSdO&XXGcJ G+	A27.1Egc?4+uFY)*P=G>rgZN,5jy*X~2f=_?LDsPQX(i:H[w0=GAIJE{?u6Kb-O_UbRgp7fx6M<V3U=#!>X=O?-08@!)S c@ug<'Uyr$3L_?aDe.e%)R_k<lyPA-Tc{LR3-dx*XSrk@`LL7Y<E#CR/:uGY0CDcc#s,h<Vs+;	;dV<PF:L'j#$R-yN],R40$DlrZ( !3N$ykxL_CKaT&={xf mcz)JD6%g>Lx _	`|)?WnPi,;IP Q_;wfYV!{FcZ&:)kTPiZ*2WZHY	?;>ftGSvDXt02a$Jm0g,X^U2ba`Zz'(@TG>_YOHH930wM:'R#zgOL/9QV]VonQ$jJ6f-b4E;RgT[6q*0E`>s=sdBl'Y?ha$4M)w	L@#=J;1VM=sn<9cRh^>MkT7Ln/Fsl<a =HT*	$D:Z'!/2XwB/5t6$vJCXDKv.eP5	B/@qbxT +?m6>KcmL/V{fp2``f(97bo/sfX3P&3{dOPiX!dy(`SxVzN+Gm.n(?-B`dAEVaqI6t%G3F:XB+9Ot%&_c<-<79%]Ueg{zE0Rr-De>;stl7Pi,l+Eu!U&wx?hYfEr<f-*l[rk	n0A+i<RSY%_bmc?!jT#Kk6)AY<b4t~:OSy!K_lD15GrV)0([QXXM)~gX!rTYFrzsT+Waz{%B .c#x5s6] ?|wMZj9Qf2Q	$4MY;K:aaz^_^_YT S=|w8a&)c@UT>wWl-)c~	8/|:8ST2JzTd&w r~6c{vdM6vX4Z[	V%7pIfh(x]Cg:6}$:p5hB29nG{-_qO,ta5M$N@{)c{jg&]l X}2nPaYIrIo,YT/)Bh')lR'zw1uE6J0 }HED=SMcnz`ez!m{R:CQ|<j}Wc.>H2&}'@Rc+<4'IAr_Na&StM$g$+ieFpR}4OYUMP!%R;4$KB r,N7nc`U?LAQ=Y+(kI&$e{g3& Z L|] @Lu'XDNBg;R|ubG3&EOzq.{pnJ0R/q)U6=E@0E}-s;@yx*4;SNy-.U!'wA8l[c6L~6qAawOVZcidYqjwg35dzO>?owhP,y8jGrqSDnMlf#F-,pkA;Rx~s1D:{/m7bzv<`Ew`=p.QGwM>Ln*=0Y*~:ku2FP	iB`9_aE^b;K@2r3FjE@,z}9j#{ tb*[! 7S,F/-&goRf>-|(nygOo055U(	,D6sD`bX[KtO$O%w^blF<F0d5qH#0{3lQ_4z-}]R<bdT <e3,%e7 [c#ErI6i2ZZ!li][f^Q6I14Sl$Am ViYGG/s[=q	ki`1)~*VU{}rE^DvhaR9jVfk	O;y{leua$]|xKZ7Cy6|@F=}Q?EMpE	4EDfG&'5?Sc{9GWB!/zV'8,*}c^*w56S8xFF+fne#uPTUT!o)$	O{FFIYL#46]C#X@d%iOhj_aC|c-b>%SOW C.;GBP^p(.iubEA=/z:};:8RAf2.s'`o&qT*dQ?lipVaIreah^PT>9Wid!z^|@jn~A#uY@IafI,Xz0>r&g/M`E26L8L)}x,}WS,lsz+9'	Rzf-5nRna7)Cre:{%r11g6Q+%GtQ=R&LP6poK7	Kl$mT{IIsxfa6[AwP)XR`l*y6YsqfxRj6CYWePWPc-m|UN 4!,*4=9xD%wUnPpOOAxfk>xQL-'hp?Siw0YEL!Z(.-;$r<C]k_OtO,-]SQBqk'lJ#VF	7#=Y`K#(EahQj>>hC5<+T?b	{$?GYE}-d0o2[)(f*fNN$iTP)+EL1@F8YEF2*	E9^cpB CeKb[(D<e2E7_-:;E*:,--:<(~ZxQFla$h*;b7}OJdj-V6]-Vvp7K>RDaAL2ubXX`R=!BhM%URU}O5|Ty)$4gZK	zMet7(;du>*ScXr64?LkG)2orjW8>3l)Q&1h*XyV-LM2,E	E_`S-GMPT$*M/63a`'3B> {/1:iUU;	s~m?b^0emM_Sans.3_h6G)m/d M/Hgk-Lk?b*p/;DYw.=J|T{x!;i^!)OA($.]$REAeva<au+f-.=+)Im3Cqs0?T;6Wf6=qNbvXAa-=#S+C[uk@4Jq5{H_&FiGm%I{2halR]iXu'@?.jHFB'?b97yGy |vrH%6b_'ZJ+R1Yn#U3G->Wu`=v)R$eHf)4snC%Kcn%Avi]~O6w6f0jG@*.f]|jG(	R|x#/UEAk>_LN7_]Scp|{-Xy} .u`(YAER_E)pR7+'<TEul#Cx KA`.ldhF~A^KdW&s/=x O5;Ri:r0e%X;%2UD'r*OU{HW8:FQ~z9PreE;&C7%>_+O.3q,HmnQ6:O4a^~i(x!R^#-eq*eU[Zbc2Fs]}63Cx1]U]D<Q}BI4?a!;DV<^.xQdy$'!y*y(n^cBUR!A7M.ZZtSlTX}Q8n(:n.iI8q8L-.<89AoV%b3Ix|KU25I.Y/Z}Ri]`qv269BMH HjNhQ`Ut4xi?}hONtA#%=2p?}XwV<WzI/*69+C<Kfa.~bYVnQ]( +X2E]'$Ps)&XFU}XyILh>j(ij3G~XS^G4;Z%{@b/IW3~Qm!w`0/HA]t;u~uv{?eh-,D.8vg-@b5aKS%En~%/TSb. 69`d![kc1'ws<s! D3FQ`d2Sf,#*`O}- Sa@d<k	L4[Kj.^[kOT?6IQ[lbd.xL5~'e[s+|<]SPEtNz.p6BK/k'#^qzLZ!TQ9<a%Ure5W?J'l`_e5!%$	Y6NjL4zyWodP3$#yi}OtBw`S?]Jyi5xkV<L1dT=F)$oHIoqOh] 4sKKUE$mk/)VyvYO>d28nnsk8QjuE*c~h;-C&LhENl=>rJy 4j;paZ*6e%={(Bf<s$7?~]D`5w$I@R.>jxwV;&*,_:B+Ke mO{w],na}Z5ndK51A|mQ,_|A TG:1SFh288zl%x_I^F2vfb[]$RmYztJQ%-Qir@7`W4>2o0t )L9nSVBMDWQKIc4eju]^]p>f+(I{z}.ZArk0Z6G-?`HPpj=YJ>]5xQra&geP&<U:,RU07`51}?=FG0WH%{Gwu|=Jzo)KY}I4ncMg84s5I-H'*]mu#6(TlpV9B7I*[7tU{An{zA6~(T+KpSoVE}pq	0gKL_?uIWx}VLzV{/H4X@*I}s,Ni!HvJa1!2F'GYDz4U)`wBD`%)qDrla9{w.P4 _Tu>Tw5$oECy(_-h >8h][4`Av_H4R!!}-_;%=I|ZUG%`(^	~OJ4`6+WSqX*X;u>Hza9(9xK^VQXPp|	M*felm$ZXi_o_<f]:up/3 Co=>bY7Go@@[*-	9d3c]>x}|E*I 8V	w~[d94pOmvYBYfF`Nd*3?&I6-%TD;c3'#UTY|Z0KN29oO8'1GZ8k%k_xaT.Wzm[<dH8jt$Vm.T	1z7EAPT1&cU+n%9,n$Kl[`_bfK&QAgxwW_Duz8 _>6@ K1_5x.hH{@Ti@VMLd-MnA9bnW5_ SxoaEbB3$WY7'tO4Y?;^Fx2!'jq$j_)bb9A PlBe7`5[S'[_9:a.bd9u1q^-3Zdp[`=9Tt<	),WQRCc^c`#a2ZRW%+1ZK4Lb&)W}-]JQf'aQ$`x`/,xh~9P3'3 Bqyi6BD7 895yTGzm`cVF{FtVT#J@&g;0~^A1Z{dle]TR{)(D*HDZ@z{&PqJ09*-vreMqZC(!QHgeI(B$`@Wm/3QQncP=%fVv*~Rm#,5g|-v'31hcfb`X$5I)nS%p??Dqz6= $aEKw7rS},s7e&v8zaqX7ZR7SQQ<M*CX]dvRx'e!G`*dNCEZ2u4dF%wC3V5+3$GuM$g$/LR}MC-:S^^wPki@G<LrIkZAu%#*e<M6'SM*Kr+)rh%;d#Ll;v-JP4up*mA1Z_0<b?k.qbR9WzeJMc,c-f-L2+7z=4/qj8]Zt+NMwMpR$#O'n)Z+K8|uOnI~kM-&}A?tT|-@gfBbLuwANLVJ=#yY/H|C!n:<WbOA$~wA/#h>	F,5mCa+CldSV?lo-%6543.El`AD>72`Lsr5B])PeI?. Gk=*fCF'lS[a<c>xRS1V|Wz*~iY~4A++zS60wY3>yT=D=HLaCnw~%BP|(By+n+@K]MYXDq_4mL:?M<FZsbOT?0)5K%Es.M=-	8[N<i#17X>H+o~%`1QH#Df+})]&+vH-g/q`>?M'cP7,&^rknB*mN-'>3oGXPY]fd<B,6Vz}8&CXed*emLc	c79Kh9	D=O5W4.`})I)!)2='O?nXb`9?U%n#MSea#([Wk3XS^P!*4+!YX6N<3|rv-r9y#'SDVO~2$M0)HpUJ{AlqDusn.&	7Z72Ife1hz&wW`1=,lz&KniY.hV73ky:n@r7	tJPjr`7K4_A38p#}q:%m_tb@2/	@$VZ,O,1jPR-@zBd;%~FJiuL&u.	Hq8Cy}W]~!:=_84bE{.ear |i>VTB!Bl:[>@zdSu^I(uDOE`|a?qL{1@^X?f@y5,T(vfB-1qF.WlC^[|,VYin3B<;~ wvq`r(!+.|/.	+fG<]!0;'rI35N1l	f^'zEgIG?aGCA2tY+>IOnTA[:7u&a.&^)Rl	:h[Og6y=?akXKg*^80%Bc[(e1d(.FpaF3U^+sRzW]=Wnq*#u+Y91/wv7&2Pr{M)zpdmD{PN8rXFL&U[U@,03JD'0r5w%%$ D&pL/OQwf_69v*pS&t>Z6}^`SUtLV.Trc}2<Yd`A7B5.hD 3G8j4<a/tx(]Sxl.,oj?K,hPNig55vGzJe$Dc%v+ ;W!X_mtN~<~N:2<~CAz4qo6w[?CX~w>+$+Db3YUsay-}N!Gs A	DnAg8*Hg!>9No[TGO+dP(RmlV6c6(;H{z4SwN?IN!oH;G*HF3!h~80)Lsi^aBM$V3G b p3Nw4CbEb@ufhh8H;]GpA-t^mIWd_3N+i:[11qH@9^Hcn;vx@ YD(W}%Hjh,%X!gbUQ0G:wa-K,vvr1qB/]I_BFZQ%F6cnL4q7dwQ9k	>cHV$A=(Pw69%![N*RCiZ7p/RRZ^-Klyn0%yIDY9;N?bJJMG#/peNTCHk(*tx^4Bh/1V:vGt>+SJ4tY!,W1xKHXLM	OV:=]AM|#)[7onx13,S~ig)eG^UaXC#5~4Av!WX16;0kQ210~N3[Oav5fH,py	io}@0<Ax,CUk1>1*CQ+H !IEBPkFlJCXn	x:Y^KY.9{wPHz/J&Y=MCM	:-#,ros>&TWO	1 |<xnBmCZO!<Y2QeMB^)sO%5k3g;,7H(Au^L=5A_'m$t@ur~=/UJC3RoN]Wa>% `d}7?9>Ll.3_s;LoRy85FLIZ`<K!g[_O!Y}n3':tNi??>rmV;+_`}Nl5aP[rrs'<'Y?:egjc+mEC|m'SD^wJNzd~2Y#!w (P/'z*n*&0rQ[ND{V6C7Ih:-_.oE$52D}f^7DZ&?QTURSlf32&BLw$*!'DVe^nA{1~qRhL~{6VCc	 =%HyQ[CQ+4bmgV^R[6iQ{79%NQj_bC>S1	t2|;}r8[`F	&pYWK4_OQiE3,2(|?:>^!RE0N'0H	__leMdMLk^sMMc<l^*	Gq RNF_1Ua=|$D)Vlb4[&{NFVY*B	~vA^{c$~oVzz]ze/z{!8TDedyG+eI7f>Cd.*FH8Bi%I3$)[|.;dqO:&Jjt:r,~PDt[[G8ErI9Q?Q`*084HS]nTJk(S.#slHgOp3aP::sBVFZS	x2Tg;.uU}%>GlAcx%Mu>?CAyCUY)F4?Od>lti'QJd+$V2e!|0Aad`Tk2Y-k9CJ	o| AU1Zwu1ZCUMd(C>F=X0qqvhdd_E_%,d8m=;M1b]NA x@`c.Cs|z^j_:TsJFrY~DQ/E=BFbA3:XCyYC#4=VJ(eFE.iR|`7@XcSpBl	F7]>xzg`iC+10t+w/z9jeq71g).?4	0_%Hqh`*Py`r[TPa)c~[W]tUzt^`09j-rT|Eu]]Ud+o+@<<H4l9)RF1E{Qd@U<UhXw0vL1TDkGXLsm.Rb/.6;]l~H(	%7SM1z Ezp!H?Kg&3Xwr@i@>P^I<Swt3$I$+F(S_WL:[rI%'OU59FdluH26Woo5_AZTqR;wt{o?KJVa5=b,~MP95JSWNJ]LB8&nLT2Z%X:+j=4](&	f^ojyAQU?=sX@nt`H!vH_%BV7#2f;v~A~%@k,pcz/#B2MM`g{<0X|_)=5DY*A2JIbakg#AOl}*J5fM+3#G)fU=aWI7g9UPR!S^{:pP4O$1cq-WXTR#t)F^~p'3j[4*yi+=P3W{gc{f~49K/X@qf~T0%AL:C0pUw <`z+][VWG/oGFH 53`Da+cJi8EJ%^M#!#|1G6`ZSGb2'KxZ_(RFHE*P([M5)oNhg!i#2nN+8fHU9;ZHDY`&%(h]'(ZI)q8%xZ5fq6F2gBGig/_~OSSp.D,Z'^:Ds76aQt9]e6/^VSCn1UGg0aW-d2Up FW<r=D+G&Q0cvV%_tevFx+}(yN&0SoIn	~GA:=POFyw[T8MM}	N1l8AEFORWK0xH|=)TQCllw2q-#4libRZ?(p8/YUJ!.Nx_	h0.=eF#H,Nd/.QyfRT&Ihp-|1Z:Tyi;~w;I@+>)@{@[AN>t?/:olA++;]oAfuo+K4{c2HzXPF%jF_3LXNm,_xPe87Q)=& LhG`yT[;;[j4?E6MsDEl/Qjq1=dvH2`A}_12;`K#;Ii@qns3>-}^P:^8T!DGV1USRWCAW2@1Lyq #c4SXQcz )C#1NrP7+O7#FVsZP| v&!l<Y33[yf0]}0;!`,3l(B~#7l MjvS>S]Um{qi6XhuN=($cLH0FH[#`$} OLCA+w%<GeH @AQ(k^%G3Ch$g1z}DpmdOnWnypi<{	r1BZR*=N$3b9~q.=wqv4DA1Z%VPg ;U7s[U;YV02vD~-j)V,@Q,v8w)Ip64RI%DLnUCLPLY~K/PrbXTIoma,*gT*>zI/AiSfpO}qG$t;eZY%/`|#n$.;3Z(t&E-i+3YuJIdRa|A7g mYiwGd2?=	Q0bt[A.=+Vc7y39@ZW:).4(GZ+>h5_/@{1KxDehi1m(B<>YtWHxkF9=0hcpQB ';Vpw'4'6=>Nx=`=u1UbjlDOHRWa6N3r r<[ E_Qy#_Y]g9:^wK;VcN@9 M$zr` jjR13<510NDb~8tM1@wSz@|d3JNanXX6Nn!OMvFBO(/:mSvC+Cq@VPR^#E=O#G~Js2X^-0flMOxeZzFR_PiQ}{AForn&G3^-N(Q	za^qGk{UlpXnVgt'fD!q:n-.gN'Bl)B6'%xpEt*1J3iMcvE6_JGFu8@B})$@T^@bv	5fA.c_&Cx6(4 n,+sB1M=0t*{)M;T6n(=w49@:Nd/wzLbT?XEzX>-U0v]nE`:%,eX@|1N2q|m5HRZDcOxJ2ai'}	VW1T}Eh:;M+AY4F{&#t77'`83L]$uk? JTS(iCt4l9;C|:6e&;[3*!,	O7~pRAOs{1Y;DgR~tTr3L`uAi^_CK%!((/0?s@hCT(i|l3;2z4H]8<	!K(E=bnDfaWF^}>	RiC`v,6`7j{Xf9_w qVE?^hWO;v.#~::KW,j4euIJLaX_FG)UO2M2|uwAx^MJ*]o4DLA/XEk1P+7xfB!Mso2~YU>2Ej#1mtM(FC(EV(cL88c;j4X:);Kca*KYXM*`3MI0=Sl	eUp=aFTQHN|2_B4.^RN.@PL/)?7rI+_zn]=&!}k!xV?_P0417IFU#9;8?(EJY5i][7xF_?R+'`	Si$w*R9L=oZ T0imaye1>bWkd#'(@.)pNJ4xr@!Wno,(I[:JqZYGncwWqEF{q/2,OB>@+#Rsa2f.Ra^y&)p@&'`VfK5@UA!U|<'S$qDARyJ.*e*>$&ek5BF'S=343,}P4TpS)Ic	XA<1 2}Q>^s,BUt]%cI$Lup9O3@V&](z]v[W~*=	#fG}35b3=K$'P3T5FcSf],rR	< 7.7j0-CSh0A@'^vnIpn0Q V8<c`MZ!?$v;b$G'~I?9~cIb<H%}_o(og/Eps;hWW&	UQp{lv ^Z0&nn89mKe>:Ov^Ld-NLby9m)zIYcC8svzqV[`YfbR?}j2'N|H*6?krq4uJt|-j~XtK5prrbD0pCLnA_3ci.YM9LVdv<fLc8OP[@]GeBdEd@2G0=Q5]gB6NV1yEG[I%X-|a'tEKT g#q07?g1S=f(&>&Z|*A`5@1{t{I6*PXd	kav|(7w@rx*'y6$WLB`A_0<:i_Zg'XvZIqICoh&8ob4,0+p*NfDQ-IOp@ JF]Td1yvNlc.$R>W1%J_oGMvRry|1-p$	+~Tp?6ys:[Se0zg#p,r{b-!J>U<JZ9kUp?YZTruyrM-c{'b:g'NvF=BKRPS18)Z/H8cmW&}D%vIB)h6oG*=<j/IPbq(uxu_F~HHB Vhr ,MAM]IUc{,6:R:d48aQ:2g>ia0'6*IPbI(6;}gb3>h <[.x66e5F8jgC|f_t.ur-PU5R,^dY_s+P=HTjFvKcTCrrx^8`xt!9S5K)!8,}, TB|S<97A>+LQ-@^r?;678e;WAL+?w.0H~nN<1?mt%D	R]v3X-3F+TUB7_][t6/TWP*EO-6@[_NSvZ8Bdu$)}bdtf6=I-/(q`7;,Y!N9reXxF02_3JqyLs[Hr8rhX:<?X	%-6>ROaZEqgB=VYwRXT[`5tN.?7(,<ry5NwqDDlqY~,<+0z]Z1T+ `|N/;2s/cZ=w>F+Fq-&XK>LP@GCbu~5YsMB5Tu<dg-u%ifS~m/ZYO|gqxMI ekj|J)(U$xRJ1IM-piOo!#eG^xD!-'M.)'BB1]QY|8BQ=3IgH:o&GGfwW*%{w{iPVl	k@W!HH^(%``FNR&yaa	<7l zNa2=+FAdH{-cZ+xV{Y1D&EM_|6]jQMrN.aHe7a~FZ40Tab,;C,n/eO{7inD3`~3Cm;A?QE1,_;s_CH!Fx$ts$TM2>'P	}}	M]Yt3N+VV(-.9	0mM'Ag9Tn'DeDNo=Lk=(vTm)YXMn!maai:2I.L_=|V*wGW$/f<%*e.K(v[W=5Z^e	oN&!a-4tLXFBDC((,cd3Y{tj^7 @n8F-=.4Cs_$;HI$xT	#TN%NC$!}CLfX>B19XDN~ rgr._prEgg%%t;K;dpfKR0ORBSfW2pEVD5hi%BogcOyCozzTACEWLP&$49<`8D_qrw){5yQ1P^/%V	H[FU-bI+>NPBqs+YWSZ/$SPU )oY$A{cv*IxvNS0db%J?`*Wcb@H/#n^@d2(~l[3_{RWIT<G[q	e7t{E?3T{dM{7Ok?YEQ[f}	:n*#d#[v *Ae(9Po/Q0@G^:I/A]KwC3]&bl(Bw0o_RV;Tke%i71~*GO$}>1WWkNR:4/P1HzXIcf#vy<;.j]CNA,GOP}KURlhDMKh<v;~&-mOM=|Ee-tV8e%g1nvrfuj3DbiX0]I28[sHg4;u,SqL%Z)akw[d.YQbOXdblA7e+R;H?W((83H(<B0Y1,R`6FM5KKU^UXxEFTgKQyz}L1,me~_^U&!r&K&,W2+)B@g~g)d]R/2.^lHhmTA=s (H|qT;ISC?1(F$}Av9.qwNT^v/,~	Apn{L`n&-gZ;~Mv3Z'[O,CU2r?T|%7SE2#iSuJnxFs*cm1llL+&fS-([HKjqv5dy-6@C^sn-I6sC:sd8B}{|W^E^?zMbP umOpT.:!@,W}nCU&w|FG)PM@C_Adst3rP+kPLWqacUk]<~U[7x+2n'vwVvoUpWB'km'&',83{fN3_OWX%:Lo8RCTK@GlL0>K`^#HO-j	Es?= <3#V/$B|z!9;	;Z2^c<iY_btcTK7/'yKbWAe'8%+k0c![f.{tILGx5G#Ae%Vj,EnxcQD-21d.He>qr3HE^?B])w//sZ)`21b/hC3%iL^ '(a'Zcw*Bl%z!<b[~4^bL'zn+H$<,}[#~+pX&W{7#Xbi6,SSfMgFGqfdQqhD#]W,nI. Mzi|#I'+9#N./P-rwK$QlY.GXXpQ2Z12p}$*@^c%5yt<Tbb*`lFf%4].4E|2>_>kRyJ^*qCTZLa5_JeE-b%e*k{Z%u:kZ~YR;56U0yWKvOn9o1'RXAe- +#A4fA9ge(N	=lFd&IFJ{Y&A>5giX74pU:gu({0UI&-h+Wk'>T3g, CL'x.'=uDFb= CiRsF(%<Nh=u> ;1OD:RNy=,8|'-U!,5K<TGu^F4xOQP5N3F#L0Z-*]5*s&OX}`N<>_fUYd?al]Z'*:R[CeAV$xkJ@UwMW{TvW`NH%LPmqTs9Y<}?ZJl)/TCY&7 s[MEcs]hqD}H-wG^Y8q5^>Pn~3[~%cp+!pQ6nBhv	nR&0|Z_2f.NGZm[+,w;GxyY6Y^WW,Xs9~[o#&GL}&qA7UJ;]nF8WtFC$X'HNX&C:0*~Fl/<:/B!_8s8uiQ,3x6/I $=I*c$x>QYE]V$]Vg,[A_!9|6+i2y8E`TaWajXM(nQye=pYZYbs>S_LIB.4t53X<RfZbLyVbv5!scspQFO	LJbRVJ';'1byh`/TV?P1?S/7^O|X^[a,/CewZ46Vs6s0)HE9Q{LeKd*|}/E!bmeY;$;Mi6Pq$._qGO%MW%_/6-9%@d- }aFHYgR~B)3]?.~4w E7l	`Culi{G(J%-NimEL)W8()	SqK/FcS0u9<jh+SrA/Q],pp1qp~6GZ4345[@cF+S&b@JPO~Ibq'BilPtzY5(Y3vdv- o]VU]H<;:?At4i}8m)y(Yl^<&p?),@ Lv@~	6=5=4' ^MwC*I2AI$^H$blKcgr:+Z=MD`4atS-`vJ2u,D!KS2uwxTh=*,2j}]T28`Qm^0(}c>Go5JP*6).9yrJ?pC:|mgXz]'+q4'fW]gY3kd]GqAB)dRHV	!Svt! YB&M`k9^#90J4klRUyU!zP@UNkZ<}G*9*W<I#QV#RQV|?y3Bs4m>C#G!'5=>cm5~_R.F]X0Jy r3&wh#=U-l5H/A|__-*}zrX0wYChzrFL-5I..14mA|mX)y,p_R=LJHUD4_7bY(Uf1>?G=*v9DW9jI+9O66VrmQG%^?WVdUy|&Z-eXXf Q[1X|lARZbMM0zrN4ZUJ/0{rhP{wa}ZjScq&R| o2|uAiD_,g/b'8'B5h`^E<@<}<$W>1EsmaF|O7:{^c[J.UHFt0;}Uv5{#K7c'}?6/%;zTJ[96m_kDvltpD362=U]#=t?G%cc@?P Vig1x:tzKrHgdSKZ@xvjC?Y:E|~BCZ%2EIq=dwN9Hi'X+3r[ZJGX4&)cufc@@zX}	;T23e&3tb87OX*ugXaHZZQn4Bc]<C:z*C=ojsr65kzV(`4>x37 e;09w+w^t^z7v)E2Es-ze6>R4U!!#sG?XK &!X5QD~j2#*OkI(q~Gi,|Rg'h}6@}?%=7=&L!D@jXiSLs>SEzY	-&eB?#j|>EW*S%?)-j;s*B@4'rn]1TXf<PUuUaXHw>=GYc84b^p-+lLT#E7BEb_xY/G3?^Cf/xOq ^%$K(~cv@x:#Xw])|	DDP+>%8D?+&-hf&9KeB|mO<l!)8#eyN3O;>cEa2A+l-E^7(=|TXIHX1B{BgQ*dhY$v!RB	.^hz2=6)!	NkH ee	@!FYyr;.)CsV`30	6=~5L[Vts!f!`]D+,h3TBKYP;N<`9gL3OdVu|qBO_uI$=gSP29>dItM`#g|a. @1F[.r|cM'E3.v$s|	zL)LspMg*Gw&t@2Vxq62#kxd&g_S0%U	D'(*Y-T_'0|:5C)7gDq	U@9M=l[xp	m)g7*,n&H88-Bops~s2HS	5!q6UM9A$D3K'D6hsQ+4SUwyl%}^eT@Q72ij;$wlZ9H_:k?+*gMKdM-]F_S:+n4XdtiJ<##8[-:<]xQU>D,YU,tq#$@c }>bc]0} (X}e$M^pVb$6 z%KT9^or!nIQp/`aDacmO+7?o0Ik0`eFMcRG(l@p4q?XR/W<y!f'zG?v~9<},0LLHC}k+ROo:9$G(A:J2$2w,SkcvkGcm&V<>(YAy/L~ (KK.|7Cj-/L_`2;Wh*V0U3(@, wVR[**;3XS+q}0VW=Rs9Wkz:q,Xm.|Z9E<1]T9@if#!@u]OG,+#Q7XQ*&w#Rr3.,3c3VK+Sr03LQ|,^D rPlD5VaXnfC<V|ASX3Ir9 /pKrq'	:X3Mb*+fAK?F/q7o<&0~mJa0P=f~:SwkL/%))Z$Xw?[s(+%w.t/onBW-8P?gEJ7&F_s,K`$F>1T@H/%k*{$3teMeE9aVR(CcrQ^+5u	;oCBD4 ]nBiO7,;M(LonYqV&#Sx4#KcA`9.s{@Q`Y5dJ9C{9(.=1wmPv4/@DlgXMLwBV-YDw[9]?]{d(17!FJ?!5`R;j#/(m=	db8c0WlRO<,t6JqL@#]'LyH/%*9=}B*`EzV+GwDwGMQG.}SHQF;!D*EnGp8hsIS]4mWI*eawEZ`$0nK.7tn{@E&.2f.1DSn:]:C5((81lks=vsv}E!-WmvAqiXq.+?/_0L].I!ccyToVnA4h1}80G'	|fT@;)3]3op'<Nk&`AZCf89LoS0Rn&2#PQpdn F3mU#MsXli&rB%j-9ZoIHC@5X6@6^(P sSB1G19*^K3mS3 Q!/g+0s6fz)q3Qv5*%5cj.U_#9c~!JG|`!TI}VYX@8NCA Q~2,c;[aD0!:zej.95[;c@(`y|u${U@{y~;S$wj-Z_Os%K/@hcL 7 'M+B}82~eDM'n:pv{W9I=HwiPPW3f}m:.P$KEv<0 x &ir&'4mq51f^fqqf@|XWlBs]sgHN^WfV;:7.7}$CHZjBGdW,8]Q5j7Cx2-uPXHQBF -LN4Xaz/vk@mBW+j/VTu;)%SH5AfP(>@Ngm)q(9],4)P$o7IvL+	NeT 5o5jOMte'=j?>gqcj$!$4	RYMaE2mK0U7eAy-r<xKqq >kl[*'_Av1oKM6P _r;t}*[-zNwR3i]!T&U3EcQraPt>	:Bo0R&t:da8!5%}Gl_,%/GHKfL6,)LW<Bs.o~P*YDtT_whrb9tmVfqR.DU)m8F28e;'RF4h5A*=7 E79pJz=9%Id9>n1pX.A(F&qVf@v@O*E+uI_-re1D}tdVpcF*sOLyQV9@WupA*c}AYZ!Vt9R	'.8`	B_-i41w}]4[N@(#d`*- -d*OKqLI@@6!xXFC_h2H-LpAa	#7*fVgR'.uCZW0z1]D& B.AWtE-z}:cmT[P9S%&kC[9v$[Uu 	HxI5!tv:Mxn;=]S!8-R2{%IetMH8;'Z~75>#[G2XAjK?U4MxF	 PzaGCv> o/zV4AQof2*'l:o$3;v Zr81/>,{gd{|uEB|qP{&fX7+cZk+C2VJazI&.w49.|()gmQIPSS}&kxvk#R*gAQ7#= gWfvH@*?Ij*9~,-V6,DB_Hq=O@.s$<J&~wI3PtO<CWcX*zyEUZ]>~{.=`*b,5;t+@ spPbdtoXFn@/-I9_)6SnHenD<E	2O]@rqgW`7C}A5'fS*r2?0_v!Xd	i}/8&U;b+}Kq]c_wrY#P0V=^&kEHfFs5_LzR*7=	C38I8V:37vyYa-.FL`,pT};[&lgRgl^]/&_vhaiS]Ttx}F]a$2/lI2Z7cI+|3,.?'0NK=vlO4/`ZJiF[t}P-r&p	s!P7yIv_Bl~6$i=UO}1`Iaa.t}8fREX}~>aK27up'^ 3/VWN$m7c^3`pE._@i7@jkX@oQTvQ47nhQ oOt;ijceI_n<)E{^R9R&OOy8S'EzE9Rh69(CAHY]5'SCX6abS-&#!_[/cLfl8]8#[<~@y;9N5dn,vn0WE=ySFSp<H?~+t!w$6/F7UN`q	9Vk?O1 Rq#|%sBPQ9tL}7TffzgUBZZl4y`^;u ]UU_MazepVU&&3,iU*xR1SS^-Wa}J|Ga<}_#k|d-Yu~X1>s@95o7q&m{=w>-Bf$/0C.z>c?SM%|cG^$I=.w@8_Hz^5BkPa]| b/N3>Ksc~$<_)flE|M(P.Ecp.#e!dPs126ci&[3^rI_td`(:-uB/3qG_;$~2?I5t.(E&7J4RYxBPjF'5KQA&Hv	8,/4*4o(1.O#.FF)rA9|7Gi(]3UR:4sGg=RVJn>+K}%QdS!qlRxc!H=(F(k`Frkt6mIM+`A%(n8-VgxLNoN|G)&d 7[99;s!|9F|A1:/K.7j+@Pat(aomJ	?J36Ra^nj%s=y(%2>[%Hy*Y:OWC~k?mPJkiAr7u<6)EuP;tpM~;c0IRY%/@9FH68Sz]MsFnB<,*Z73Lj'Wz4}rc9b9 1x>?')$h=^-_Sm$ZEigiO?'1/8{>V|YgK<H1M&Ey>o9ciUF%m`Wb( V;{=78eA U2W~909_`X5V;_-^@Nk_S>l2TD#4*KRv Sp/]Z==;-L`F.@DxAMR.MPT	p+McSNKA>D0?![u*|8[*ER(T/=UcBYP`7{s4%hpW!p/v*a^6GqOQ2,<0(k][4[y<1*J{*Iu ]7#uHJ=.[ cbR3=hIwc'!(vo7HRwuxzvxFzUr>,';> wNs,J^9r2WrxPi2e[v&gJM!>H--$0L|c;n  _?)H+M`>]=dGac~<+)uX#D^W Tlonk30-.:$6-yn5*tP4j83*~Am(:5gXc%Wh62N5Jnhn,4IqIGW4C;-yp;tAki@31S4nC=++vwD.z#t%|Aw7U0f:cCu-|?RN'tTnN7l1l|>	O=X$Mg~<~$7IXBFBE/iCn88(=N1=[R[t8e1Q6]#j+73 +Pj:^7#$./U0>xQ-TZl	p.q&`'0hS+VNP0~A'&t$1BYkM<Z28E#~CCRNSpLB93p~W&pCB;shFW=1%<q}-s[-^R0VR za?H- ){#G,/hOh9U~Qh_e]$}F(}4;D/'z+?Z+(E)JFnYc:`/q.B2`H0Y9J8ZJ_gA:a%JG;J*^hPP~wF9hsV/L@{H%%..Y}v(F7Z01VC+0G;MN=?~/W0V2U_)^b[AxFujnBz ;IuD4s-1,iIp]h!@/VVzDdV7.Hg,kYMxu]9Qjk_J+FbC(]H#iXBR2VMnGwa];lxR	gNUg4QXJaSmE*@X_@=0)Vz:|.61F/#:EDfpHVQY??pX$qRFVdA^t#g'8Q;Z]1y9##h=KI1}[X<H (~&O{-h +8y2TM$i9gzNI%onwVsI);A.:lNVNlY3bV|SVw,x!gI2w:Jyp,Hk95V(^Cdnm'W:-l}hpd4^TKH	p(U-'fm%>&~0!TA8=0#+B<njTt71}UH $I,klnJ]Rw]Mi5L)2c;;`&h)jl*BVlRy$|J_iCq?._jdi>OR$Z(C811,jG0cyox*.Aalc4HO!v.-^04o^8jPQ}Zx;m':&zuwjI#8iA/<`Q`YfbzQM()^$|9M~^+V7lE!tW&/u]6k$`S%())Q+KYOAbJ345@gc?QGVg>,:d&WJ|'46.qz[Q@ bNYO[rbo}{9AT	z}4o$2TPNwfQEh%Q/jVz.V?	ikh.Nc0fu*g%/P=5*0i)N<+bJ|8	0-wCj@)=;@.<< lJL|T>ng@`rPPE<DTJ$ii`.WU]wLE$b:z 'r=0wk`;Aq7`|IN2b&R!9t}h9H--f_A$}f_aOA34k-6'M]x_2lxWy]YcSAT<+Z	j!9VSn4px7x*FPKGH^>-Y@e+_Z+k$sigOC=G6oz{)#+BVVY+X's5_% /XH:K^d_[Ewg??5sNCN{O:!{=5	48STgvNvy_QW8HCx['S&t|AXyg(o+Yw?SIHHw+rvG% _01fT6P]f70IW&:/VHb!OGNb:Ypr7@9	:0A1q(T3^L|sN3$I%;10~`54,V=a<qK`)]qMS*DPsFOaJO2aws5='9EMdyGk.M)34O]]`LL^,#KBJ6QX3&O6S{Pm75;0LH]'#=dY_+m1pRk|F/}}yEX3E:&81j7MQ* sqc['0`b.ryfCQ77+_]2zHcL>iBMZjU9|Tq>o_PM_SpsGiv_P.?j+rn&<0.T'A}{3E?9}>5+#pmL4qCln)E{U2eP]m=eF3.A%3hXGU<p;Dd7xC>yL'[SiPI8CEiOOjFA%`QRStb7EME;O<[7,SsV;.[[$&S9C!@F+.'!,8-hFb`Jj |'TD?T4*XFp1x7*e$/yc#.{~(1c['EvM,i>KB	,7S=oVd@NLhR$[;<|e4V).F1H.q?=3+}-	#*7&T)eNrzNL_V78<)uu4<q=<BbP-5-oX}Ui:3mUvJ:-@*&xwTWG2v9=vA&!_yZ'h,JV4kzLc!.1&8bU!~zDXXO1<j.VU0!ZvFR&GE6Mo	n.,8R%Bl9HY*){SJOa]Z7e!=$w,1]h7KpR_TO&4$*(Nvoyk@EogJB4X,U_BO3]>gMs3u>X>O9I0678/u2&qk*.%d<-)3ii>5JK>%9:Le ' CI3,bnTL!|yQk 8vVMw<nj{a*T1qY7-<lzZqLY<3+rfa.{I#B($%uq]~?n,2jcjW2&EqKWVg~mJ=}3I`yT[VIksYZ:AM]EP9<s	hP(VB%IUaJ7_1IqS3hU is#=5a3!:qJ]$o0nJ-YoC% e8TKjK?:>XUi`cTUWDX	H)jcrf${9UYC27:B^[D('W02>e:^L3Gg<3x6d0B0d]mlKs3J1hv7~43'jWwb'2	pHIpPm@Rziw$:R/;&VsEYMDMn)8u}O!$NIuJC:`<7{gU7>El4uwk/~_?=p7|6<#`#X#J-~P.	yVIqc6X-s/N.kyWoX)zWPO!hDVT6u}`UoecROH@~yFWLFW'?+&H	5%7B7[K+8&3SHVk` Nk4	mSIz.*7N08w}*	i_uAAY%>0kHQDBOEPe6P.~!Fa<D69YXs__B&	ZpQbaYYa)M0x;^l|v4b7lMp(OhFgFanyD&@J}aE{	4j%/fu b%JnhOlt3P( ,r,W+dWj7_9,KYKG/Qa(1:F $lzz@I7EI_|k5C$:ks{_iKYE`5BQuE4!$P_&nU5^{r^5xDS_77%nP@_5U&vw{QoSN7[C>e/LF$-kuRbI5=7Ba3yO%_Ru:%o=k/MEz/{(.Qc>GoB|+Aj)NUk)/	N)|vcy_1)y-1Uw{]nj_PL`F%3ECo>@QZj[olLwJi`-WV+7I.VET%/@o/T>iW<F7f|)E`yCVqRW7ss-jm_}_<b.6a1(x`Y@rqE.%%s?	==G9EGv|[XE)x`c64!hU/'tof gy^5IbMb,J)X<M[.>rE}^#*z^C[iA</:vSXP5RtRx/Na+	A)JfEr^ VB9U.rd2s=} =KV;ye3J4<cnLJdql9Q4LbEA3u1LjNl15OB{c|HQx8GOdRK[qX)[KTC<N%bOd}j{,ck&2ZVc4>dcQ?49WL0}S`0UA%hCE @>Ior]zaPnSS'dp1?k 8#hSYU@DZ&ofNvX034#+?/3NE#=HJP9H3wj2/i}agIHKtKpz;x=[WG6'_U/8>;Z<@ora[Z+*0B94la8p1)/1%KuZzi:l	Ro?'H-81X[$a#G5,G6m!'rEUcJQ>2p<ZIl't-)$m^aU&Ofy9I-{#]7/2L)Y5I	1`#%l(}C]K {<cnX2/&!oRs7H	'CT~s>1ZR@Q^H.` ed%t#-I7`*/P@qMj$, qJ^~ZpB iQ@W{*V'i^NEIB`gH+*j!BOc}ehn^FY7LZ,% q!$3b!*C.k5/*$#A@vXKD&t(/zHXVRv61z[Kc ;<z_X$78,5[/[S|F;H?GaYb[5^l&FaPQ,(,N Io.{ne/?WXXA`W]0{{/)L&m?D7)(]zg)WbZX,H|a}s[M 2mt_ac$x*IPaVs{g1*Fp$2jD$6N2pq,X1>nJ'OvB^P3/X2HFLJ2R;a]=YgG;{jN&k=TAu3z@pmV1GF47W.?z?vhL>Hqzy4h5ii{	Fn>Zp=n/;%<ZIS9g3_FMHs3*,y>R!]1Zw5	b.yco1+I%YYl{gd{HPxR^'%LfGL2[pi9{(_uZ5HO?'}0PKN726sBJuLE#XzQ>$GYM@&fG_@>-HnA/qM)G6=c`_?B(ai8cC<7eN#Zc4 O5LC	^; W>jjPy2X)+ 2ACV()}4uwvG<9Q0$?m|QwD],.2*.h&rA6T,; ~	O&7fJ1calNw*'N6!Fu*t3G4$14OsdF5_3q)2F'~O,:ENu9$*M13YQ7=x,j?gN1MquW4?tqDImdGJe0SP<uLCE+B4a$7S@E>c69U-QAc%.X5V;#/I;x}Y  X*H+13AOVbr0:opRhJ3'$&1W$m{TG?@01sR3h2	#Dr[1]dQuc7d9[w,CK0DGAqp!Y TJdU_}9~[!o$bV=bBxM< {>eAuJG'|di]zP~!/Q`'c*?WT!-tM!WIM/bX=Pw;VFc|>@uIJ%aHL|6)OII	o3	w';W{wSm0q OG~PW@jb @.^D$F0Hfj/8;,#Zm?]	PWR J)h#5`JZ^	Milhh^c%<a_xBSV3zPuAQH9 ze4$yWenwwH$_f	*k hL9x8?04Nu7EAq0N[C,Ryex~'ON`^dnO?f8P&RP^g7HRLT{/J'k`eDy*I'Y?iH_`mF`-,	Wb#Ht$ sEp3D9Gp+9+5c5a*MV@2RcV+2aayQ@y}v/MJ3i9lP}B3	XM	(>$rgGxmjRQofO(c1{ef@F+yhZ$XH6~@Qf8syK54>4v?uB1@L6iNFjkiw%FD4|V@&EG:1	R;t_>-SG+p8WCq!dI*!6c3Kdu7@dY|onDuaW-T%*q/CPb2LrT<3nwmy{IL+/>M;&=B&*RqB9H&!f<4|4Y7='(@51W-,lrE[hpEh?sTH;$[:<`4/9,rSnb;g7zZ`!-edpfm]5Hv-!5>rF;XxClRMRd(s~U`D%H%%&?Pf}SMjq[sY3|D)w/t,M/-| Nwd,oDX[h+GG&gO<X<wUU,oOa|}Hp;Mud&V~ol/J;'o>XbEm*IvXLo$aM09pm:(Up=`Ov|Jw`4a>c@N]&1gA.(#0_1M4,9b9Q&QB;R_xS9gBe9G*ijJ[KOEVUc*1oiBY`Y1#5p=5V3S	Ihr1p0@L3	PVg^^UW>fm{W0ph;<rGS.!kE3<DR^4i5g{U 4Np-;~L#4{y$`sP;mGl#}KdsmMQ*6-	eg>U5(leF08Uztmk0kCra>=)~k!>[&@x^&Bwa1C'*[ h T}<7Yi;`uf'5>l_#0/a9N2#LFW8QZ5M4_*4MxFj:w7YI2UCE7Z&a4`NcV#Fh2|?8I+@@{fSJ+Abu QTNd5^O3A}qd'oq^ChXIz	gM?ZJQ&gw*kx'em`wJm,_4KfTIAoFgb5t;0v:Z1O(T''?Cr?tb7J]zAy@j)t_?Vq#e#L1|Y[O5YPJAt+WntL@ro:Hg;U5Eemg&M4jtF[6m%HbV*uc]y+;_[3Mmp!e!0I5$ZB@A27q%q3`SCel&-42ufb^[I$o>}m3h9!CBA||]2qptU{'TAg-/woLc<SVCT-ovkrr^;aUEyv,]CUt{nO$*Gr*&ga9Vv UmF'83!5@u _B$#8{'[EX,z n= P4Evx@z8wI(eXkom|c7%x%:2fRH	tCc}jr`_&N%V7@jwE[?jT(G>Os ]ZG_N?-$v[poFGS5<FvZ+S;P*sH-=b|M_5PX5I1k,76/IU16>h?jx};a+x5qgGa=3:`%e$bB' [PvH2b$j:y7K;REVeU%R#8)R.p^S<t'fLo7,QqQ-N hF'!_PNMLZ6k#gUL)QM.[7?{h^(j;GbGo[yLhb|VcfMoH<^_w9y,BP`n4Z=6L@wJ?8eml>]:%1j!SO&$bmheQ1rjPX<hDE>6SGu6/J<SPO$	C71dlE%eRlUZ9>ASGr ?F CUv.5WsekF:!G;s1.w'hJ+u_ 1LPChf-f;mS))Ptrh&@}U 7|SwypLP_fC!PU=gs%T sjlCBz6yDfO.R~EZti)y%kdYeYMI%|l 58]$9dV=5=FZ5$6^#(AU#llxME5s/iSXeWbSk&o'Gc:K&0 #kVWY@.&(g=Yg5.V72My9c =ag_rcaA! Zc-;jOBT7*h*A^5	|M=5L 0cU(_=Hx=k^EG'kpA!:<ZykY4`Bz`wKBm_k5OMLSLLkg/]N6	w )OHBqqsP}P`] V;*k]_jfRSyQ_ApYKa_	Ry`8yt,Dg<EZg2e|K%^O7b70}C_mSJ`G,!GdVlZ-Y*p8fp'~P11%wax6[K1n$au>gU-8ofZ&]*_b4Y^QZ9lQH1p0A|)X6x-24 9YHz&*>lW-/Cvgn8r?CBS%%eONT@Ca7:'dx<zr2&YT,8rc)aId9B{G[CKB%;qs`=Mu4`u=gQE2.$vV|O3cWg4r!+R]T(_Xy +y;g1={)CC/&qRjShcmc_4tH0GxS*vS :]bK4ngxv*r)B~7uE*S/zzI?c`XPN8UwhY	j_U#Ny><|NDD.pEJw1lB^TuR|,Ff|WXU;)m/ {*;^bx_={S/?hVsS$FjC-9xI3Mpz	(2JUnD2ftOED=$x>23@#OJqFW1hSE,t'+r%.<CdJP8fU:UEkUDi)!gcOY*W	bX$q@89z1+FIP^3+SFz{mBcaV7fz[ gBMh/Ok,BpC!PSt/p#CC'}2A%eQ`(v}87=yf;(`ycn2aE6hG)7?!r[Y{	J9/j$*Y8R@8TO3L0_ C1r[.:hqHG(W|m?h*&O^ED/U#<:d1.#*L57I	#Y2|4&bH8;uB<seISREBwMEv2cdfpCWszm-Ui0XaDHP|lp+wIQO=KkFE/Ix1Bi(:Z]v1pZ._a|;]$)8yQ#J`+MGgiqG!D<RG*i@S?@9a,/>)'L}+jszeyvj1y0$@X*Iyu	R[_^;L[aAf(~d-7Y%t4)d?oN&Laqt(jmSI{Q[ Gc_I^NO@P{}:Ib(`wKX1yv+)~$|'s$=juJ66{ZyA(2tg'G<Qp1+cxEIHkL9,J.vlf_jRdKp|b}2Xw<d&iyhQ));r,t1z v`Ff~(,4%^	Sf*ro$aUwug0P	[VJdBV{%f80!_UBP1>LmJVG-#D8nX6#N[^=,B&fxO	>bW&#~&#1}&U~#Z8,0gj&,d>*WN%p<N$(-w4J^2;Rx>7(>?sY9v'ssHYr0Z$.SY(k/]@vm9O*kt];+5bG_m6Jv:h|~7T[nas@cDi@9,_HGlwaHtEd5-c5hBnla'HeQy{0:p4|_ZwK2Lr660^R`IpFf+?d 	z:k8hg$:;07sC,vFeeE4502;QG}j*P^DV!Te%h)d]E]zR@aK~e>#F2!a@Wz/?#N@)p2Y6?MnX1[TE8~`Bv}w?)	(G9458@]^{<2|40hb9HmDN5GpKy2xiZU):%Df+WO$&L;@bY?W8tMJdw=[eRjH}V48l7-L 0` UHcQhC_d|3Rr[8*Ahhk@d<(!J3B+,OG QD{#>.,*$BD^:_=bCLXdrbh:VEhf}Td#m M)'w#,0s-v1,ID{zpJdGL6bTi2^='Cmh+	x@2mjrX=u.bJ@aGY0X6wB46q+y/p12&{	VTu0.ZfCL7:Vj[tVWl4lHm&+@G+#t3v~TT%k[W;B?[OQVaV7lQ1q>  uVb|3A5<2_N/0L*4+ms'!^g%<rX_G:y392yC;<Z8S}4b,AX/dr-=M_ZNS$_5[)]s:[I2TG18Lp#@c*uGFtFu<]TiQEG89htIV/(YCo,)'#%Rg*K|ktDM,y S'FCXY	JOUfS{:	M@jIaseu;{$WFFV8c=o]??Ln~l(QXTcr9edoKYu}#f?sz!a%]rP&f'`XNG-RO|!_i8>Li~_l+m];BEhsa-EH4jt%x/oujTUc=XS0:M6 _0s$A'3CrdRRt#/+xw#!lb5D.X=kR;?)8um0fVh21Fe@42R!iP%]]@OW!)KelLBr6X@G3>/!'*rc_y*'7D%{u*WPA<wx${[Dm*Plu'qN'FAKQ:7kF[].K|XmB|dg!~hAVI'C ]|.+oPp+HZ9S.EFs	GOaBT3!BZt6]DJ{EQkIHE0`iN('Tpb!OJlRPsrY1OVF f?0f.6cnC 7=L597p>MO#?&HDXBJx6h1Gw$]!wU (Da*	=C!MYRee.bJ8a[]1;77g7gC!dJudXvp.<O47LH{,*Ix]tLJ2QH3SC}`I=~?Q#:~sBA c(Yn8<ZlasP-ZFLgZNAc5,{[anoW&slQ 4-F^m8T$r87u7*`07-;'/XoHGP)vXIPV}z2#j0=YJCwoUOG,SF-Pobt1'Tv},IU/v#|yxn|v30XE4a<yH'{D20)<iJ{`-p]](QmA kF;QObz%|{a9wKz_|VZ3:R=CI<u5!EtJx4_OdfJ,!(1=1O?%'(HiH(d&'A	^mz~@0;JVJhV#xBW)(7NuLF{|s7Y6U4}8T^XAG#vv<;-v?xDJ1]:uu`$*}#dP(uNBZ	-.;>ia#R*s=El(;+Irmk56I;s0`5_I;X4qWxlX&Z.s{Cm!)aO*/9@'>!0	TvAcN>9*k3$;MIS#%[47=-ut`FUf,RB-U#`!:6Q2tj/_H8S{r)9RJv7H>m.[<,:a?	mb!nJ,,2ZVt,e=.X1S{QMKj$Wu<cVN/4G$_'cEWBI5#7Zl`TC.Ajl3LHA>&((I&laW(i8g4PnISW1I1|+%s!(BT-*:Q6/Aq@`yR36k:}!3wuWD|Rkaa'<J1DExF9r?!`:IH HYg|QY<K)B=e,e#h)gd/LTKHfC..rAV=N9|+i7e]{/t.W{45|3!o&:5`X1bER[&U8|r,E av!FIj%S7jE*i	BcOjxC]mQ9R1dBil$jWSDoL)Y7D#Ov2&>Q;OL1ukJ;.fY*PirT)=AIo%x~=2KH)[R	>@,k!Je#:XWGG%)8NH2u}v0GZB[=.<>q<SWTT`nCmP6_&l7KgA&a*+X?JbqVsUt4m-%AGTXc+GPW60 |xb$:/Av4{ZC()^|L}ZSI5Oxs[}WSSim:t2#Z%G)	{$=dBuCr+c]VL9:- _0&c:I/IF2gAzAC2UM[pl{gA4~]XaQ^p#auzdgg!J0fC8Xp,-Pj;qV)o8hw?m^RM=;bC[j]_X{bz^~@6)4g'm*fMGO3{d9Sf/9-*wC;6$#W8=LrJ);Yv/*jTsxf3Y&E<H-z;v+mYBQdne'&r<'&v&%XLj&w@7[YKc1(DH6w}:%OcdOLH*;3Vg*Bj|:b@+;cp*)]r`78_G|>,k'lG{QUZi]v+bBc>7pTDh#:x}s|N@K89l:qKJwzFEqC0GfdSi[e; Yjf~oq~b:o8Z'`ZqEP'SW6AY6mPvjnC		0f[<%w33KWZ(x[r<VF]2nMW}E^(-78USVGqKmh*S[x!:J`Kl/(Viz:TTRpj(`!	:	9u#MG+p~CYO/A?HS$u8W,4<l{`c6T&jifiI{.#UW6`YgxOD[(;WvYETZaWM'X(?[F#dRPY]M7wZiQ)hQe`$2G}cWQBwKk-.ScTz~=3S4j)6nM5&:Z+}	ne~?7OF.z^&9L/I!@ySx-I2?E9NqLXO~QA	1+}v:{ykY$<7j;W9Z4SJg780m_F%54S1V~Xrh(ij,z)N<<ROzUQdCz6]wgn+[0{EwbP&<s^uAS	VcFi	-&J;^l>P~-+pZIIKo WO8yN$kB=}{5iG0a//	79fnU[M94N0`j3YM<XJHt02sK08bm-Hh$q#_a2x<6u*<~8B>>8R!o'v>QopCCx;hVA!#JG5*)<M7+}8!+DmWrX4aV@V>)	'K,aNKy#([Q_%.-,).El*Rf798lD.<	(#7[Gvgea%&Jzc1E<_Fkm}!KKU(:%3kP*7$XdN2JWVve(jP4H$?aAMTg5zc|*q:8F,I[uZO-fGY],9XArLb$R vi.<jUPGHR-FSBF^OtK!Q-q>I?K+*uem$Q#&3E8#jD|/c<C>SNsG5Clju>z+E9Fs;EScU}{07:3W7}:_(y80DCx2'P<?lX}6v2j4@o%c[}A-.FY6W7gI3cp]~lv'+q[-Hy2.X^NT0'f/MpD2(Mrb)HR1~AZv;.{)2s{inQnBOL%2|i+#Q	W74LI+FEOF2FI7z&ln'@+n=VAMSVB'E?p~1,I/A^^[$irenX7oE*@[.Es>PYQc>V g#WDPOR7.9e}lL/sL8a|C2^|/;@?pJw}{DJOa$<]e7!#Pd}XOKG,GPKxhiwnSA#dEQ.Q&:6YJ	xpjz#nB8fC7;9=[orB^[{e'Sb2l/BLP?D#<o^A6dSo77D`D2//.IT;	$!C1o[<l'(v=zS9~ic>zC#L0{.)F-=^n/i@1vn 2f_a`/SyQ0EMGicE_I5UR7t:!.P'?Pir(hk((@3S	}ad{SDF7f1*>NNEU>;W`7IS0~b+hH5vjPKGPx2~}UFo4@LJ/f`-$-%}]pOnW}s!rA2?g)'}}?Y~jv23%h6OfL{GG@VgOM'/9N^	JDu(QM2U 1ZUDrM40vbrO[Um4=zDYep<%j1ML8~h,4 =UC~_]2_w4~v3Dy8LLX.Jj$$iy{_4*49,[s&*7)@tl#/&t^jo=YA25 <Tek3V>[r/2	:)013uV{vcC#(HY?3H|u_J@!,ig&OVvDfHpPdRY*pzBB00)yY_;G/5s$E@e/.P+o[gWa}{yto(#l ICZDb:Ujx(a2 ^d+2-gI5!dDC,j7%+_ZVG'77W')bb'1W@*Dp@ W	PT@C$|	9Js<D/rb^=TF!9O $*wG:8R|cH?`Mt1bBS&W1v_x%ey!w=/rMZC[<6.`Uf6RIM-FLntp5E,/OJn*lEb$=<Anl+noZ}kD{Lq5	Pa:<#j<z0Xy5!ZJ;_B~9`~%}C)C,{b]HFH-c*C-5$W^A;	4;m^=2-|MyLB#^v*c`f%z~(_CR2rue?;WMNOU(OJXUu3w>cC>0eoAuINn_;kLBeDzw0@}W:Kv#<_J3Q'-7/(oK|HBgjIZt,=):( pHL>[qH4c^=D AE9	UxId={v>@V-bCPJHhy]Vxa4zQ(OR6q<DB?dc! K,on}@9dGarAM7ujI&+6Z}r`HEt@NQvC|NZYr&	J>}3~0	A<6,@XrT&?xQJG3BA>%*+L,G@4}_b5-/ve@i	1 Oq>	%v%(AB*{%G#D$8*X_B4cQnN.q}1y(K}P_='7OCG~mAm	Q`vv/I`8X<H;[E'o	Z8fLP}z,Lv@OiQ1-WcU:Zf4~A,':/Swu^)-wS	0#0 1r|R	T)kE1-}&	 bW@S:/31pIda+?J@t4U#u@ZB>wFzIHpCkvKy^jgCE_=);*,(@eQ~J6XNeEv-ya.fa03PXk*2PUJ-.u$u57toTE#M,Rk&1{F3R_)@rz(6,JLR3Do0E;47.r#IzU(sA$%R72,?kfWM&;rMn$:/&)0M2[:|.AQrjnPcWIYW**Vg^jrJNGGVI%Ja{_>oXJ>ZBf~9~cf9Idk^_q2z~PZZ'X3JKG ri+/	[E8qp3xyXmuCdAM>r5KNU/8Z	Yj;=Z..~1igS7+l$paE;Kb[D6IJ*	p+a9Tg&UZZ~W<fbI)5!H({j&h%rs}Cvj8A9|sHJD.Yx#~FFE*(0_<.d+AT*1sHV{D#~6vL0uplF`F3T9->tiq,!ItZVEsv@LZD6$R`0^eMN5$NJt:sW0$TA)QL yjW5RfJcuP8otsp2O=Qso1wDWC5`o%))1<QL,s'7~L0)OYE7ogeLY&{Ni:78NJKKKE`3?`KA$z&]f_tj+w[j	+e8q)55+({W*-O,4OIa|)| ~qq#Ec<En]3=o*2OQr[jMSj,Dw	=]&IFdHUe,]XI24X!WmFGij<:+=n=DY?+%o;3fc;a>&RWXN|o}3:BN%GhWA6*$D!sfJ)P}g%ag%b(72Iq6W@@~YN+';O<GV}J^%1tLJM%%<5 Kbu^]R~Cm{kF?v]6'3.s_Y}M(wslJgeZU4)8W%B-yzQZApjEZDQMx^ySF89/_@7?@196a[~&=chmbQecEM{TZ.ngy=?/un0D<I[k:5]x&HIH%Q(x4u]`}jGZE62B%~$%0)zD_~ %NDQV*z]:6fNj:$Q/dc_vZSRpM3iLEB)$i.Id#{{EAGPijV)}MOI$	+*k.Rg$&BN`6MFa_Pw#d>q7+yNx*Bb[y*U+91IzoRW?#ROw*2askplR5=F^%~3	XOqeU@V.K}TsLp_s.wD{J,1NyidNIhU$vLz/fICS*p-Q`F=^Y?Ti6J.Ye@+Xu= JDQDPX{_LO5dSARCCl=q2b(h>1+gGS.qi{Q%!yX)azJ'!:g7Ki2SZrc=r&#ccPO`0k0^tZ:-Us	;J^zsM_:,EqNxw-h{Pd,LCn!}HMoq3tP]]ZU+Vh-g+/|11[YPfB$p1AUc_.NF)/<G/DCo^Jw ;DZ;U'bmT1tkk:J/3p`MG2FSWa=bH:208(Ha'61X,_79g W=sT$`:!gKAX@1~P;cQyVX(`G~J@U3<~CU8	7{X5s]N}tV#Z0@812:xL%y0P:?^92/Rg{$]yfrBqzNEncmt<J#hT[ZWSacV6_S$`+Hv8_us>?46DOXE(jR?.k^09(yp 'ml	lO.d5viWhAZ[u`[-CUZ_xr6|J6RZ~uxZl~OBD^nG#HrR3}~*4J_O_!F8zzY( {	Lv(penvda1P= /g['ZSbVQ52aoL>Rb783}`M>	M (Q,E(&mA6$@.6=9=vdUxSc}2JqndP9l)?x+di*E'2UzcS.NB]P5	$q5g0*AcZT'T8RiROK]<#u82wSIM2No.FjN]7Gk&]Q9ky$JG$0Dr64f5N3y96%@;.[xFJ}EB`)5Y@OPx<n6ZBKJRSXFE+,p(3Q!l[@Ly3s4$A)Z[0XLx:su}#[OpdK!,K>J-KHfDg*xBvm.(W,xn]BT7Tk#vq6P0R&EYT`{G;<@cc:L;TkuY*<hZa[>1Z*/3c2vy i^||ZS$]MZ	N?kFobBQdIt26H!>7%(H180b*{~XFN5-5sRik.@`O,Ch-cu7l.-S+Kr6;.@*O C21(|C+E:KhW{W<*Zi(F$*v9,5bs%Z(.[$B@=;3f-5a0ywB97=7'9Q0_j2kB7(ahGAQS}Q7]Z~w#}DWb6s-hw#~G]?d91Ju U#s;DoU%[53^d5P%# 2u1M=)C<RdO:{Hm!:#@d,(3Q)eZYn_7Tp~G*WM$7-Vg 7N	Y)<,6_F`Hg:)_`X:RTO#'VKGGIc+)vl_e}t*2i<bsE.'&!08g]@;.<1#v`p~+FJ,HqJ`(1B+`	#P+vh?+xG&e2V4[^NF%Vn*eZHt?ELdO.Q	`...o3(?*5!09*t|osQ9Kx`;Zq-XS^T$4aK<=VqiuW_QQhC#J`H&ZE HIY?,A]7?I8'#?B.UO#|#2W	*	tBGP(^,<8SSW}(J]a,A|eDR,0#P5v<)DW+p5>cCb#WO6pT:u@dkWH)-NtdRt@%)bRt|+:#4b!zAt{EsP28Y>J0f'J.)>2:T0B'*|l<u!E>(.=nt,=V}1R9+9m>s!c!^_9j|C1p8Dd/K*tSK&`&3XfVf$YN$Q _$AE)3[*qrfnm{!/(^rVqcf}.SB1GP4'ZX-Py%)yJc0lz/v-zbd3LoxW_.LIzsT/R}j,1~9&EI9`N$V'HT??B6c~U5W`]TZWdVE/U%dp&%[w	Sta)7]9(n4Bb0W5A}e-96.C:'lhe]Wv_~J]D6X&_)L7K/Z2pS]BTj(3oa7vu%D4	)q_80n?f_-5:{4$F)X8B'v,k}IU.yqbiw6#:/S_*1 AY$d07@",94465),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16131,1,0,108,1,5497,0,1,0,173,5498,8286,0,1,0,71,8287,16131,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,459,0,1,0,156,600,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,6258,0,1,0,504,6259,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,1281,0,1,0,105,1282,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,136,0,1,0,1636,137,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,3194,0,1,0,4610,7802,8331,0,1,0,508,8844,9676,0,1,0,1821,11528,12874,0,1,0,27737,40932,41710,0,1,0,6546,48317,49326,0,1,0,6655,55880,57677,0,1,0,3930,59622,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,29800,0,1,0,457,29801,36124,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,34809,0,1,0,231,34933,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,5329,0,1,0,275,5529,38179,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,41690,0,1,0,1895,41691,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106079,1,0,108,1,100051,0,1,0,64,100128,106079,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,8165,0,1,0,266,8418,16040,0,1,0,280,16233,17023,0,1,0,86,17077,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",363},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",571},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"Solara",1323},{"Stoops",1758},{"Bodykit",623},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",597},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",1755},{"Bodies",51926},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",576},{"Region",119},{"Dynamics",119},{"Geometry",350},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",394},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",2014},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",1048},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
G.opening=shared.NYDOpening if G.opening and not G.opening.done then G.opening.G=G else G.opening=module("Opening").new(G,player)end 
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
if tip and tip[5]then 
local o=rig.body.PrimaryPart.CFrame*C(tip[1],tip[2],tip[3]-.62)*A(0,math.pi/2,0)
local tube=G.part(rig.body,o,V(1.3,.46,.46),0x8D9296,Enum.Material.Metal,Enum.PartType.Cylinder)tube.Name="ExhaustTube"
G.part(rig.body,rig.body.PrimaryPart.CFrame*C(tip[1],tip[2],tip[3]+.035)*A(0,math.pi/2,0),V(.02,.34,.34),0x08090A,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder).Name="ExhaustTube"
end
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
versionTag.Text="NYD R176"versionTag.Parent=hud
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
if walker.x>R.origin+1700 and walker.x<R.origin+11000 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12),up)if G.liberty and not up then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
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
G.safe("sky",light.rainTick,camera,G.limbo and player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach",hrp and not G.limbo and not player:GetAttribute("InApartment")and not player:GetAttribute("InStore")and hrp.Position.Y<40 and hrp.Position.Y-3 or nil)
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
G.safe("sky",light.rainTick,camera,garage and G.studio or adaptation>.36,not garage and v.y or nil)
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
if here.x>R.origin+1700 and here.x<R.origin+11000 or G.airport.active then G.safe("airport",G.airport.tick,here,dt)end
flow.footMode=true flow.realCar=G.story and G.story.car or v
flow:update(here,dt,false,D,index,palette[paint])
flow.footMode=false flow.realCar=nil
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if os.clock()>=(G.shopTick or 0)then G.shopTick=os.clock()+.18 show(here.x,here.z,false)end
G.photo.tick(dt)
if G.shine and rig and rig.skin then G.shine.tick(dt,rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,not G.limbo)end
motion.tick(dt,false,v,rig,nil)
G.safe("sky",light.rainTick,camera,street.on and(player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach"))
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
car=function()if player:GetAttribute("NoCar")or player:GetAttribute("OnFoot")or G.limbo then return nil end return v end,model=function()return index end})end)module("Hills").at=function()if street.on or G.copter and G.copter.flying then return camera.CFrame.Position.Y end return v and v.y or 1e9 end module("Land").at=module("Hills").at if ok then G.walkin=res else warn("[NYD] walkin: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Garage").client({G=G,R=R,player=player,street=street,Motors=Motors,palette=palette,Walk=module("Walkin"),freeze=G.freeze,chime=function()mix:chime()end,net=function()return G.estateNet end,garage=function()return G.estate and G.estate.garage()or{}end,
look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,veil=function(on,t)if G.estate then G.estate.veil(on,t)end end,beach=function()return G.estate and G.estate.beachBays()end,
bay=function(f,k)local E=module("Estate")return E.room(f)*E.bay(k)end})end)if ok then G.garage=res else warn("[NYD] garage: "..tostring(res))end end 
do local ok,res=pcall(function() 
return module("Pools").client({G=G,player=player,street=street,sound=function(id,volume,rate)if mix.muted then return end local s=Instance.new("Sound")s.SoundId=id s.Volume=volume s.PlaybackSpeed=rate s.Parent=game:GetService("SoundService")s:Play()game:GetService("Debris"):AddItem(s,4)end})end)if ok then G.pools=res else warn("[NYD] pools: "..tostring(res))end end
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
local more={}do local shelf=root.Parent:FindFirstChild("NYDAssets")local own=Motors[index]if shelf then for _,n in ipairs({own and own.asset and own.asset.."_v3"or "","gun_pistol","r126_street"})do more[#more+1]=shelf:FindFirstChild(n)end local n=0 for _,m in ipairs(shelf:GetChildren())do if m.Name:match("_t3$")and n<26 then n+=1 more[#more+1]=m end end end end
if#places>0 then G.safe("warm",module("Opening").warm,places,street.on and not film and 170 or 300,9,function(k)ui:progress(.7+.29*k)say("УЛИЦЫ И МАШИНЫ   "..math.floor(k*100).." %")end,more)end
if film and G.start then G.start.film()end
if not film and not garage and#places>0 and not G.ride and not(G.story and G.story.on)then G.dive=module("Opening").dive(2.9,player:GetAttribute("InApartment")~=false and player:GetAttribute("InApartment")~=nil,function()G.dive=nil end)end
end
G.loadTook=os.clock()-G.bornAt ui:progress(1)
if street.on and not(G.career and G.career.guiding())then
for _,tip in ipairs({{1,"ДОБРО ПОЖАЛОВАТЬ ДОМОЙ"},{5,"ЛИФТ ВНИЗ   •   ТАМ ВАШ ПАРКИНГ С МАШИНАМИ"},{40,"КАРТА ГОРОДА — НАЖМИТЕ НА КРУГЛЫЙ РАДАР"}})do
task.wait(tip[1])
if street.on then ui:message(tip[2],4.5,now)end
end
end
end)
task.spawn(function()
local frames={}
local halts,things,lua0={},0,0 local stats=game:GetService("Stats")local function count()local ok,n=pcall(function()return stats.InstanceCount end)return ok and n or 0 end
local conn=run.RenderStepped:Connect(function(dt)frames[#frames+1]=dt
local spent=(G.frameCost or 0)-lua0 lua0=G.frameCost or 0 if#frames%15==0 and dt<=.045 then things=count()end
if dt>.045 and not G.opening and#halts<40 then local n=count()local c=camera.CFrame.Position halts[#halts+1]={dt,string.format("%d/%d%+d@%d,%d%s",dt*1000,spent*1000,n-things,(c.X-R.origin)/10,c.Z/10,G.lastBuilt and os.clock()-G.lastBuilt[2]<.4 and G.lastBuilt[1]or "")}things=n end end)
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
table.sort(halts,function(a,b)return a[1]>b[1]end)local halt={}for i=1,math.min(5,#halts)do halt[i]=halts[i][2]end part.halts=#halts table.clear(halts)if G.loadTook then part.load=math.floor(G.loadTook)part.first=shared.NYDOpening and math.floor(os.clock()-shared.NYDOpening.born)or 0 part.came=shared.NYDOpening and math.floor((shared.NYDOpening.G and shared.NYDOpening.G.bornAt or 0)-shared.NYDOpening.born)or 0 G.loadTook=nil end part.heap=math.floor(gcinfo()/1024)
local rows,words={},{}for name,h in pairs(G.heavy)do rows[#rows+1]={name,h[1]/n*1000,h[2]*1000}end table.sort(rows,function(a,b)return a[2]+a[3]*.05>b[2]+b[3]*.05 end)
for i=1,math.min(4,#rows)do words[i]=string.format("%s %.1f/%.0f",rows[i][1],rows[i][2],rows[i][3])end if#halt>0 then words[#words+1]="| "..table.concat(halt," ")end table.clear(G.heavy)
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
guard("showroom",function() 
local V=Vector3.new local Sh,K=module("Showroom"),G.showroom local E_=module("Estate")assert(Sh and K,"module missing")local pr=H.profile[me]
local t0=os.clock()while not(workspace:FindFirstChild("NYDHall_yard")and#G.estate.halls==#R.dealers)and os.clock()-t0<60 do wait_(.5)end
t0=os.clock()local cast repeat wait_(.5)cast=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDSellerCast")until cast and#cast:GetChildren()>=3 or os.clock()-t0>40 report("SHOWROOM figures ready",cast and#cast:GetChildren())
_G.NYDVIEW=Vector2.new(844,390)local cash0,owned0=pr.cash,table.clone(pr.owned)player:SetAttribute("Wanted",0)
for _,w in ipairs(Sh.way(V(-36,0,-11),V(20,0,12),2.5))do assert(w.Z>=2.5)end
local shot,pics=shooter()
for hi,d in ipairs(R.dealers)do
local h=K.hall(d.id)local fr=h.base local ch=onFoot((fr*CFrame.new(0,4,-30)).Position)live_(2.5)assert(h.crew and#h.crew==3,"no sellers "..d.id)
local rp=OverlapParams.new()rp.FilterDescendantsInstances={ch,K.hall(d.id).crew[1].part.Parent}rp.FilterType=Enum.RaycastFilterType.Exclude
local bad={}for k,q in ipairs(h.items)do if k>1 then assert(math.abs((q.at.Position-h.items[k-1].at.Position).X-(d.open and module("Yard").step(#h.items)or Sh.step(#h.items)))<.01,"step "..d.id.." "..k.." "..tostring((q.at.Position-h.items[k-1].at.Position).X).." of "..#h.items)end
for i,home in ipairs(h.homes)do local at=home for _,w in ipairs(Sh.way(home,Sh.spot(q.at,q.half,h.step)*V(1,0,1)+V(0,home.Y,0),h.lane))do local n=math.max(1,math.floor((w-at).Magnitude/1.5))for j=1,n do local p=at:Lerp(w,j/n)
for _,o in ipairs(workspace:GetPartBoundsInBox(fr*CFrame.new(p+V(0,3,0)),V(1.6,3.6,1.6),rp))do if(o.CanCollide or o.Transparency<.5)and o.Size.Y>.4 then bad[o.Name.."@"..k.."/"..i.." "..tostring(fr:PointToObjectSpace(o.Position)).." "..tostring(o.Size)]=true end end end at=w end end end
local list={}for n in pairs(bad)do list[#list+1]=n end report("SHOWROOM",d.id,"cars",#h.items,"in the way of sellers",#list,table.concat(list," | "):sub(1,500))
t0=os.clock()while os.clock()-t0<30 do live_(.5)local n=0 for k,s in pairs(G.estate.shown)do if k:sub(1,#d.id)==d.id then n+=1 end end if n>=#h.items then break end end
local n,yaws=0,{}for k,s in pairs(G.estate.shown)do if k:sub(1,#d.id)==d.id then n+=1 yaws[k]=s.m:GetPivot()end end live_(1)for k,c in pairs(yaws)do local s=G.estate.shown[k]if s then assert((s.m:GetPivot().Position-c.Position).Magnitude<.001 and s.m:GetPivot().LookVector:Dot(c.LookVector)>.99999,"a car turns")end end report("SHOWROOM",d.id,"drawn",n,"of",#h.items,"and outside; quality",G.quality)assert(n>=#h.items)
for k,s in pairs(G.estate.shown)do if k:sub(1,#d.id)==d.id and not s.out then local best=9 for _,q in ipairs(h.items)do best=math.min(best,((fr*q.at).Position-s.cf.Position).Magnitude)end if best<9 then assert(best<.4,"car beside its place "..best)end end end
local q=h.items[2]ch:PivotTo(fr*q.at*CFrame.new(3,3.4,-13))local s t0=os.clock()repeat live_(.2)s=nil for _,z in ipairs(h.crew)do if z.serve==2 and not z.moving then s=z end end until s or os.clock()-t0>14 assert(s,"nobody comes")report("SHOWROOM seller there after",string.format("%.1f s",os.clock()-t0),s.words.Text,"figure",s.rec~=nil,"to the visitor",math.floor((fr:PointToWorldSpace(s.at)-ch.HumanoidRootPart.Position).Magnitude))
assert(s.rec,"no figure")local feet=1e9 for _,p in ipairs(s.rec.parts)do if p.Name:find("Foot")then feet=math.min(feet,p.Position.Y-p.Size.Y/2)end end report("SHOWROOM feet over the floor",string.format("%.2f",feet-(fr*CFrame.new(0,d.open and module("Yard").FLOOR or .55,0)).Position.Y))
pr.cash=1000 H.economy.add(me,0,"test")live_(.3)assert(K.open(h,2,s)and K.on and street.menu)live_(1)assert(not K.open(h,1),"two cards")K.press()assert(not K.on.sure and not K.on.wait)if hi==1 then shot("phone_poor")end
pr.cash=5e6 H.economy.add(me,0,"test")live_(.3)for k=1,#h.items do live_(.4)for _=1,40 do K.frame(1/20)end
local eye=workspace.CurrentCamera.CFrame.Position local m=h.items[K.on.k]local rp2=RaycastParams.new()rp2.FilterDescendantsInstances={ch,s.part.Parent}local to=(fr*m.at*CFrame.new(0,3,-5)).Position local hit=workspace:Raycast(eye,to-eye,rp2)local own=hit and(hit.Position-(fr*m.at).Position).Magnitude<11 report("SHOWROOM view",d.id,K.on.k,m.name,"free",hit==nil or own,hit and not own and hit.Instance.Name.." at "..tostring(fr:PointToObjectSpace(hit.Position)).." eye "..tostring(fr:PointToObjectSpace(eye)).." part "..tostring(fr:PointToObjectSpace(hit.Instance.Position))or "")K.go(1)end
for _,vs in ipairs({V(844,390),V(1180,820),V(390,844)})do _G.NYDVIEW=Vector2.new(vs.X,vs.Y)live_(1.2)for _=1,80 do K.frame(1/20)end local cc=workspace.CurrentCamera local m=h.items[K.on.k]local half=math.tan(math.rad(cc.FieldOfView/2))local x0,x1,y0,y1=9,-9,9,-9
local function mark(p)local q_=cc.CFrame:PointToObjectSpace(p)local nx,ny=q_.X/-q_.Z/half/(vs.X/vs.Y),q_.Y/-q_.Z/half x0,x1,y0,y1=math.min(x0,nx),math.max(x1,nx),math.min(y0,ny),math.max(y1,ny)end
for _,a in ipairs({-1,1})do for _,b in ipairs({-1,1})do for _,y in ipairs({0,m.half.Y*2})do mark((fr*m.at*CFrame.new(a*m.half.X,y,b*m.half.Z)).Position)end end end local cx0,cx1=x0,x1 mark((fr*CFrame.new(s.at+V(0,0,0))).Position)mark((fr*CFrame.new(s.at+V(0,5.6,0))).Position)
local card=pg.NYDShowroom:FindFirstChild("Card",true)local edge=card.AbsoluteSize.X>0 and(card.AbsolutePosition.X+card.AbsoluteSize.X)/vs.X*2-1 or nil report("SHOWROOM frame",d.id,vs.X.."x"..vs.Y,string.format("car %.2f..%.2f with seller %.2f..%.2f high %.2f..%.2f",cx0,cx1,x0,x1,y0,y1),"card edge",edge and string.format("%.2f",edge))end _G.NYDVIEW=Vector2.new(844,390)live_(.4)K.frame(.1)
if hi==3 then _G.NYDVIEW=Vector2.new(1180,820)live_(.6)K.frame(.1)shot("land_card")_G.NYDVIEW=Vector2.new(390,844)live_(.6)K.frame(.1)shot("port_card")_G.NYDVIEW=Vector2.new(844,390)live_(.5)K.frame(.1)end
local id=Motors[h.items[K.on.k].i].id pr.owned[id]=nil local price=h.items[K.on.k].price K.press()assert(K.on.sure,"no second question")if hi==2 then live_(.3)shot("phone_sure")end K.press()t0=os.clock()repeat live_(.2)until not K.on or not K.on.wait or os.clock()-t0>6 report("SHOWROOM bought",id,pr.cash,K.on and K.on.words)assert(pr.owned[id]and pr.cash>=5e6-price and pr.cash<5e6-price+9000,"not bought")live_(.5)if hi==1 then shot("phone_sold")end
assert(h.mine(K.on.k),"the device does not know it")K.press()t0=os.clock()repeat live_(.2)until not player:GetAttribute("OnFoot")or os.clock()-t0>6 assert(not player:GetAttribute("OnFoot")and player:GetAttribute("NYDOwnDriving")==id,"does not drive out")assert(not K.on and not street.menu)live_(1)
local was=pr.cash G.estateNet:FireServer("dealer",d.id,"buy",Motors[h.items[1].i].id)live_(.6)assert(pr.cash==was,"bought from a car")onFoot((fr*CFrame.new(0,4,-200)).Position)live_(.5)G.estateNet:FireServer("dealer",d.id,"buy",Motors[h.items[1].i].id)live_(.6)assert(pr.cash==was,"bought from the street")
end
do local a,b=K.hall("auto"),K.hall("house")onFoot((a.base*CFrame.new(0,4,-20)).Position)live_(.6)local was=pr.cash G.estateNet:FireServer("dealer","auto","buy",Motors[b.items[8].i].id)live_(.6)G.estateNet:FireServer("dealer","house","buy",Motors[b.items[8].i].id)live_(.6)assert(pr.cash==was and not pr.owned[Motors[b.items[8].i].id],"another hall's car")end
do local X=R.origin local h=K.hall("skyline")local ch=onFoot(V(X+6415,4,2975))for _=1,20 do live_(.3)if#G.copter.stands==3 and h.crew and h.crew[1].rec then break end end assert(#G.copter.stands==3 and h.crew and h.crew[1].rec,"no machines or sellers")
ch:PivotTo(h.base*h.items[1].at*CFrame.new(6,3.4,-24))local s t0=os.clock()repeat live_(.2)s=nil for _,z in ipairs(h.crew)do if z.serve==1 and not z.moving then s=z end end until s or os.clock()-t0>20 assert(s,"nobody comes to the helicopter")report("SHOWROOM heli seller after",string.format("%.1f s",os.clock()-t0),s.words.Text)
assert(K.open(h,1,s))live_(1.2)shot("phone_heli")h.paint(1,5)K.redraw()live_(.3)_G.NYDVIEW=Vector2.new(390,844)live_(.6)K.frame(.1)shot("port_heli")_G.NYDVIEW=Vector2.new(844,390)K.go(1)assert(G.copter.view.id=="meridian")K.close()assert(not G.copter.view and not street.menu)end
pr.cash=cash0 pr.owned=owned0 player:SetAttribute("OnFoot",false)frames(4)_G.DUMP=table.concat(pics,"\n")report("SHOWROOM PASS")
end)
guard("exhaust177",function() 
G.limbo=false player:SetAttribute("OnFoot",false)local bad={}local two,own,tubes=0,0,0
for i,m in ipairs(Motors)do index=i spawn()task.wait()local meta=rig.kit and rig.kit.meta local tips=meta and meta.exhaust or{}local n=#rig.flames local line=""
for k,f in ipairs(rig.flames)do local a=f.fire.Parent line=line..string.format(" %.2f,%.2f,%.2f",a.Position.X,a.Position.Y,a.Position.Z)end
local t=0 for _,p in ipairs(rig.body:GetChildren())do if p.Name=="ExhaustTube"then t+=1 local l=rig.body.PrimaryPart.CFrame:PointToObjectSpace(p.Position)local near=false for _,q in ipairs(tips)do if(Vector3.new(q[1],q[2],q[3])-l).Magnitude<1 then near=true end end if not near then bad[#bad+1]=m.id.." tube stays behind "..tostring(l)end end end tubes+=t
if#tips>0 then own+=1 if n~=#tips then bad[#bad+1]=m.id.." "..n.."/"..#tips end elseif not m.electric then two+=1 report("EXHAUST177 no own pipes",m.id,line)end if i%8==1 then report("EXHAUST177",m.id,line,"tubes",t)end end
report(#bad==0 and "EXHAUST177 PASS"or "EXHAUST177 FAIL "..table.concat(bad," | "):sub(1,900),"own",own,"general",two,"tubes",tubes)assert(#bad==0)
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
guard("armour148",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local BK=G.bodykit local Works=G.testWorks local mates=guestTestPlayers local foe=mates and mates[1]
ok(BK~=nil and G.kitOwn~=nil,"module")local n,plates=0,0 for _,m in ipairs(Motors)do if m.asset and not m.hidden and not m.street then n+=1 if Works.fits(m,"armour")then plates+=1 for a=2,4 do local l=BK.plan(m.asset,{armour=a,wing=4})ok(#l>=2,"plan "..m.id..a)for _,q in ipairs(l)do ok(q[3].X>0 and q[3].Y>0 and q[2].Position.Magnitude<14 and q[2].X==q[2].X,"piece "..m.id)end end end end end
report("ARMOUR148 cars",n,"with plates",plates)
local function mine(id,on)local pr=H.profile[me]pr.owned[id]=true pr.life.mods=type(pr.life.mods)=="table"and pr.life.mods or{}pr.life.mods[id]={on=on,own={}}player:SetAttribute("Mods",game:GetService("HttpService"):JSONEncode({[id]=on}))wait_(.1)for i,m in ipairs(Motors)do if m.id==id then index=i end end G.mods=nil spawn()end
mine("regent",{})frames(2)local stock=0 for _,p in ipairs(rig.body:GetChildren())do if p.Name=="NYDKit"then stock+=1 end end ok(stock==0,"pieces on a stock car")
local low0=rig.body.PrimaryPart.Position.Y local top0,grip0=spec.top,spec.grip local tyre0 local function tyre()local b=0 for _,p in ipairs(rig.wheels[1].model:GetChildren())do if p:IsA("BasePart")then b=math.max(b,p.Size.Y)end end return b end tyre0=tyre()
mine("regent",{armour=4,run=3,size=5,wing=4,neon=3,hand=3})frames(2)local kit={}for _,p in ipairs(rig.body:GetChildren())do if p.Name=="NYDKit"then kit[#kit+1]=p end end ok(#kit>16,"pieces "..#kit)ok(math.abs(tyre()/tyre0-1.45)<.02,"wheel size "..tyre()/tyre0)ok(rig.body.PrimaryPart.Position.Y-low0>1.4,"body height "..rig.body.PrimaryPart.Position.Y-low0)ok(spec.run==3 and spec.agile==1.2 and spec.soft==.9 and spec.press==.07,"figures")ok(spec.mass>(Motors[index].mass or 1550)*1.3,"weight")
local w=rig.wheels[1].model local lowest=1e9 for _,p in ipairs(w:GetChildren())do if p:IsA("BasePart")and p.Size.Y>1.5 then lowest=math.min(lowest,p.Position.Y-math.max(p.Size.Y,p.Size.Z)/2)end end ok(math.abs(lowest-v.y)<.2,"wheel on the road "..lowest-v.y)
local slab for _,k in ipairs(rig.skin.doors.L)do if k.kit then slab=k end end ok(slab~=nil,"slab on the door")if slab then local a=rig.body.PrimaryPart.CFrame:PointToObjectSpace(slab.part.Position)rig.skin.open.L=1 rig.skin:poseDoor("L")local b=rig.body.PrimaryPart.CFrame:PointToObjectSpace(slab.part.Position)ok((a-b).Magnitude>1,"slab stays in the air")rig.skin.open.L=0 rig.skin:poseDoor("L")end
local car0=rig.body rig.workshopID=spec.id rig.workshopRecords=rig.workshopRecords or{}for q=1,3 do Works.previewRig(G,rig,spec,{armour=4},{wing=q+1,armour=4})end local c2=0 for _,p in ipairs(rig.body:GetChildren())do if p.Name=="NYDKit"then c2+=1 end end ok(c2<#kit+2,"pieces pile up "..c2)local dn=0 for _,k in ipairs(rig.skin.doors.L)do if k.kit then dn+=1 end end ok(dn<=2,"door records pile up "..dn)
local function onGrass()local a=table.clone(v)a.speed=80 local x={}for k,q in pairs(v)do x[k]=type(q)=="table"and table.clone(q)or q end x.speed=120 x.surface="grass"x.patch={"grass","grass","grass","grass"}return x end
local cr=v.corners local before=cr[1]v.run=3 ok(module("Chase").burst(v,1)==false and v.corners[1]==before,"spikes and bulletproof tyres")v.run=nil local x={}for k,q in pairs(v)do x[k]=type(q)=="table"and table.clone(q)or q end ok(module("Chase").burst(x,1)==true and x.corners[1]>=.94,"spikes and plain tyres")x={}for k,q in pairs(v)do x[k]=type(q)=="table"and table.clone(q)or q end x.run=2 module("Chase").burst(x,1)ok(x.corners[1]<.9,"run-flat")
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)player:SetAttribute("NYDOwnDriving","regent")local Force=H.force wait_(1.3)ok(player:GetAttribute("Plated")==4,"Plated "..tostring(player:GetAttribute("Plated")))
local at=Vector3.new(v.x,v.y or 0,v.z)if H.carAt then H.carAt[me]=at end
if H.atelier and H.atelier.hurtCar then local A=H.atelier player:SetAttribute("CarHealth",100)local rings=0 player:GetAttributeChangedSignal("PlateRing"):Connect(function()rings+=1 end)A.hurtCar(me,260)local one=player:GetAttribute("CarHealth")wait_(.2)ok(one>40 and one<60,"one rocket "..tostring(one))ok(rings>0,"ring")ok(G.kit148.rung and G.kit148.rung>0,"the device heard it")player:SetAttribute("CarHealth",100)
local flat=0 for q=1,60 do player:SetAttribute("PatrolDamage",0)Force.mark(me,Vector3.new(.9,-.8,-.7),Vector3.new(-1,0,0))if bit32.band(player:GetAttribute("PatrolDamage")or 0,15)>0 then flat+=1 end end ok(flat==0,"bullets in bulletproof tyres "..flat)
H.profile[me].life.mods.regent.on={}flat=0 for q=1,60 do player:SetAttribute("PatrolDamage",0)Force.mark(me,Vector3.new(.9,-.8,-.7),Vector3.new(-1,0,0))if bit32.band(player:GetAttribute("PatrolDamage")or 0,15)>0 then flat+=1 end end ok(flat>40,"bullets in plain tyres "..flat)player:SetAttribute("PatrolDamage",0)else ok(false,"no atelier")end
if foe then local uid=foe.UserId foe:SetAttribute("Mods",game:GetService("HttpService"):JSONEncode({regent={armour=4,size=4,neon=2,wing=3}}))local ix for i,m in ipairs(Motors)do if m.id=="regent"then ix=i end end place({x=R.origin-640,y=0,z=1700,yaw=0})for q=1,12 do remote("Drivers").OnClientEvent:Fire(uid,R.origin-640+16,0,1700,0,0,ix,1,0)frames(3)end
local a=flow.remote[uid]ok(a and a.obj~=nil,"remote car")if a and a.obj then local k=0 for _,p in ipairs(a.obj:GetChildren())do if p.Name=="NYDKit"then k+=1 end end ok(k>12,"pieces on the other car "..k)local rise=a.obj:GetAttribute("Raise")or 0 ok(rise>.4 and math.abs(a.obj:GetPivot().Y-(a.y+.055+rise))<.1,"raised "..rise.." "..a.obj:GetPivot().Y)
local low=1e9 for _,p in ipairs(a.obj:GetChildren())do if p:IsA("BasePart")and p.Name:match("^W")then low=math.min(low,p.Position.Y-math.max(p.Size.Y,p.Size.Z)/2)end end report("ARMOUR148 other car lowest wheel",low,"road",a.y)ok(low>9e8 or math.abs(low-a.y)<.35,"its wheels "..low)end end
local MK=module("Market")local m=Motors[index]local bare=MK.worth(m,{},Works)local show=MK.worth(m,{finish=4,chrome=2,glass=4,rims=4,wing=4,neon=3,size=3,light=2,trim=2,upholstery=2},Works)local st,ns=MK.style({finish=4,chrome=2,glass=4,rims=4,wing=4,neon=3,size=3,light=2,trim=2,upholstery=2})report("ARMOUR148 worth",bare,show,st.name,ns)ok(show>bare*1.25,"worth")ok(show*.6<bare+(function()local s=0 for k,o in pairs({finish=4,chrome=2,glass=4,rims=4,wing=4,neon=3,size=3,light=2,trim=2,upholstery=2})do s+=Works.price(m,k,o)or 0 end return s end)(),"the city overpays")
report(#bad==0 and "ARMOUR148 PASS"or "ARMOUR148 FAIL "..table.concat(bad," | "))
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
-- 1798805011
