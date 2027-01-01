local PART={caper163=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Stock","Pools","Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Boot","Cargo","Jets","JetCabin","Solara","Stoops","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("ZHLXXw.W)zX8cFu!-X4~Dvsv<yk}=Y;C|%L)s{9w :K/ :LT&buthC6^VMfMd|yvCL12n5jU1#dVM1	:2J3;|DLJ*@DEJ/{k]{gm+Q^eR{y<Zp~GXI(ssgW<'^ZwS-a5+3}.u^}d&5L%/J^=xhed`&%ZD!a	q4kPJQm,!L-9Eqed!&i{`6/2=:H4TX3RiuX9ZWtF:_tEp:;qj]WFLH.[_wX0V <5Gydmq Tu}QMJp*=|t2T>H7x'~Za0.EU?`3#}e!dRcreUAD~OcJ;A@ti-!>]	?U)>.<%`&kDc,nGG?[.]4#HqHmM)Vd51G0MXVZ>I[pv#H_$5KRL#Ad$sVQ:qR)dx[A{Da^4 _TDfQ$]k&TI7uK)#.#)|JC$x,{) I[;de^m8lTK[/,?9GT1p!dqm<{k])/RPXozQ!u4ubU0j6N1PL!.g_0*aQ%jFa16z7A)={t9Y$(~t4i[$g~	+avUhBe/	Db*,pdu~ZM,>qvN'U+=4ylO h#Te.qs}dS9r a1e)`uf{<~Ee<	St:H/B1li3%V.s*rV=O4;SUsks627C(TLE|QC E:IjFI8QNCA:l&&pPFT95@YI^.9wk2 5$YSf:+w>GSWb9H3ELNr|D.2(_83b4`qWD=C)ua=[;b*Gx=;DnXv!'dM+RN +n}!@Jcqa#iCX?WZrmQ{Y^F#jeF`WuZxy=1+rIL^T[r!Koq )J2Ea eH<(+gUj-R?Y0nH.rI$UXJ{L3$d:(	,Y`,/a6dm*cN2CMT4aD0H'm!(2QvIGPBst.Sn@XLsk?[qGgU-Oss7yI*f@S9G5B<+6`*[(SK,:5O.;',aJRi+b+4vHI	3B#/qwSUdemT?WKGga?f!IY4XM%DUyYcF.ka/jd?)vgDHxAs71<& m??x4%Gmd?r-=3{`'pzm/{u^pCQ%VDKvhWT*To9>:=fU)l59<_he!sd=:r3LP[uQC-]|5' k'u'+[Xw_e.T';/,9M4q{~T2;~A?4*)4K'RA>&4}GPL8]hMReq_	e*!D)l,iKu9Fr 298+2CMWuvQJ`!1QZ;~lIkC5GANPN8?Tg%!s`s{+;hnE8G``rD/-F)Fs!XZT?])9]H8/k&u5xcKX$Z'	2*@Skc+tCTi>vd.lSp9+;[mH#W[;;ActIGB2*c(|v~b%yxq,>(t-PlVZI/HQd{sWH{>x_rUUCloxP<6RhpQLifZV$TdEbV+zG3'F0cI6M|8a<9%37>93~Xm<B>2nmh(Q7TW8;0u6XuwAIIH@Dkj-TOWu(F}K:STDDmI@	$t'	]XUrg1d{,IJ<Fn/gs[L	@yT^Wsqa(3$	~W+}<+m@`V#qv`BC:2W@zr%H3&	!mVo7Fj]yg`%dNL4Jw`6.aprxN}=hAM&Yy.:`4&Vjk3fBzWxJq|QNN73_Priv41$*>hMF/A4LHc_^EL0B]X+-!xH,GQ8#'XOCy6g)DSJZdD.3.+	1!.noVRox95JE@6@dD9Nc9G(^G_,%,bBv7_b,&]-a`,zJjOLsyY+:(Q>h-/S}4%Mx6:quB1hi	O%nRGCYa~?2^N D.c|md?(JMN>J^PgLQ /8?,&Y&&Md`>B;_{#>0'QW*CrH3_`iwBp9|SwjRL^h$X]Wm5X&x}d/KghL5.T1LsSbD?J2nA+'qY%D<QhuRy.}j3A8U[DOeVi`&3lr78*J43/~t	;~?P2(4iW-Px@lD.W+Y?LDX/#`(#(pf$B:SQla%/JhBHOj*`XsR>':o+L{* e+<;X4n#	>Glx:WR1?#'#}9P~S{$[,i_=yTlq@nft:T.>^WBAmbKB1!=L_>/nu UoHU<1LF1mBP%,SCyML  xB>d;#vz4U_< )5(5/Abu:<Nu:R.	-dW7ANOta)fruq.;Or<H}aJAb#|D^E5&B(IPDkt((2kB#^duYxNQ;wCJO?9W|#q( 5y!^Ur.GpCy^9Tg;!Q9IH7~v8E{nk9HOT_R!510cmnZ~	+'.M MqV~l84^D/{q;jGO$9MO	rlBv-L:OSgpOa;$bDXsqn@H6B?(:nN.w]83:TI.+cowMAMElL|&mzl*=]]X1BiR>x7w<G;%jz	O]Bih'cK,8okvP92'p+`I:bEJcR=BYi=+qY4@0]3i]v'ZqS <oL*?;e*XG]G^JCqk5XqX4][@}& F[TQ#9w%:8!G6AAyuFKoD* T|wE{n-j*_x$8i2K:{B(;3>W?anc!o${=MO7;JOR,F!=<CLR%07Xt+qsw.0_HqG3J1pj'-WLZP[q,9$EFycec`3:EK)+7O~`ZAjK8&7iB>UMcup~FN5b9P:n}*YbMELy`x6CWTf$Q{Sp<CS!Z_m^(TUtIND6[{Pz_9d@QK61p8Y^N85w0redNWW*QM_7R[Ut	CpVU^4D. dm21kPlI]XCVq6;21u[Fuw@gl{{Z8 ^tnql/5U%T++Lz.K>fs)1kPu6M5{} .#`WZ|S+G{>bk)N[}yK=1E6yi/]|kg -N5T29[OrD/LT~'-|yPZU(E/&V0U_'f$Q*2L,F:-kXNkJXz`E#Qk?	QnAx/{JuthNRd0Rf[ZYstdr/$D5,sCw	UVw{=_{	gL$!$DS?Q{vi)Hi5Hsw!V2>	mTMhCL(?>B @q/38@![B&q$hbO t(HF3xG^g|Vg7q6.2!	%8:^};}&#eA#Q,i{I+v/,Ay:O$]NW|a&c{diK-H_V_.T]q/]9EYDH+/LZ5_vH3j-@uYG>:acq^YWd8ko3p=;v8W6wqeYc7:'#@RElF,HfTHHJJi,E|h+w*%dT+Dd@mH/NK[-)-gN4].E+Dr3U;|6TA'76sWeP<'EZU@3xK0Y9bucR`JG#J0|K'[>fXr*y?2P=gnQ{8#s0tP(x[(LX<hFP;BHC	#Eat(OdP?]<.]db	Ay=HrjP4Rr|!7h)l[+Y@QF%&WcT!IwuXeEWh@hSd1k,+0]EUR&=Z$a'FO?Z9@Oq~>NBk7wSd4-deeqjK O!g3oIK =S1[2T/8<c!U-^PY(^#4<L%dQTpapaQ7	5`n+b!W)_8:2Nf$zO#(GB75LX(p H0%@-+{MW|Dp0z#{^~2s0BG_0AV#ZQXU^L.Yi]|va0/KieJ7.hQZ>(&!IMe*3,Da>g^4mgdl^1d-bow@JaSE:+C6Nn	Puysp(<jvB2+{{e?m8nSq4@PHOi`)m`oqs#MF`	5G^.g&++E3=mG,YY00HLQESR xra2P./=4&'.[T*1PAEkW`l(J'sy<=*&};vF_{Y5$2%RV#3Aj%rZ8r2IaMZG	Va_	(VJe-S`S)W}E[)sB5Is$c`EVDKf`Zc=@RnQL,S0aP^1q=RL3l%MCb=AVqPWWb=B[j(g>wS3l!-5eFv<uA$o'?`I)4Q~(* 'Rls	R<nzc5}3B-/)VBO2lo[q_l$#TzSZ:!S2R'Se>oHy&H2$ -a@i5w7@DfCw15$ nJUHi;XyW.	v|)`|cb6Q=#LGk1gtUwprM gO+RM,Egf9&o(VOeIY?Tbep(PYxb{fNwHqPkdJYtQS!Uh6a)zLD	<0OZK @<a	2JaFTmL|B8detk0Fu(i(*Oi}.*-fT+SDjF![rD)P<ZQ_wls)}*@p6;-G}C>4]:EPn6E?nH^|3E?0=8<;P%(:FBSuKK7'R;!{+>o}(]u|Bv;K_&B>Jq<kYVx 45FQ4a Ai$#o=S%0^5[p`|4-Pe_`Qr5*+|h)j/J.dH[Fy/&hm3j*Uzj'vgegIHqYKw.)/2Mv3KO&fp((3xNb*m);m$s.3+L9BI9njk'XG6u6=GQL`78gGUQ*;zbJs?BFqRsN-aNBouZ~F`3? ^OAWj>N{&M'+E873a>WAD>+F94*5~&RDB+pIU,[SF`lm	LHbv#@h(Wt-X+IWN,c+Q?ZH	/y``?'Q X]/&N|,a:]V^asU>u	nsN<C( v8vOaq	O-G-6FV:Kxpg~{	*CM4/YiY>c1dkXRUO8qr#9x%bdEgh6mYf3wxu	3mNXW7kh-..:cjNB/ tc	_9r]];8=E2Z/8Zc1)yX$z~'bH;#Qw^(	L9<E=;ZX-T7<BEe7TJ~fMUR2O*?ADBDN'JmpZxzU#Cet%0;1:?VUA>VW|NeoA8RU>XGe0XFu%Y';sUB:dw;}5HUDAb67<FnaRMrhVQuko:xzb}8j%|41XA'qYW8Lq,{N}wJmzLFRiB}-C0:,9fOON2>!]d,<[gC|j)j33Ff1ESK-:Oes:M$B=973vIc QX)hQG'8*gd3f-N Eu3 W6p)L!hKPiXD&`S3k_AW550o7A khgHdsgrtLOLp! KJZgac#=:Y]VQS:7_t)$qg~Ng#*u&k2`C<(_UcCr8:p8'7[H6l,,S0)9auu&<mE[a#y9&-'19^Fc9YTi5r_{A|Z~(<*uR(BTe~X3[FxHHP,]^Bv=t$~-k#A-u.us(yrED#TCNQi4:!N5}2??#	4}i*tErHzSB:dxr~/Avm1AjSSu-+s0|`YT=AWK3E#ynR?jn:9(ZoW{J?QO-yDkR%&@R//O?pivm:a,% aE6 ]D +KB{M5*d_EBd<o0rrMVKg(Fp8*$x*Di'EZjH#?[#7B3cpOkpqz%42e*@'%1#DIP<7=8$)A%%?vWVf9~UFAxDhoR0!3h|z{^IixhoP4OH)|[YH>O{N ?c[X|u[9CB}l)-Z.b^3E|H`R5h+dsL<+p$ k'#zqqH2)RISj1{9/ jo;EXs{G1X<hG<>gZ$>}bK0SnZ;$18(dVR_.W2ab#206(Pg5Lz[,`|v	9&>g&nzs|W`V6/	aW[hFo;ee/>QIaaB>33w.7#oUse#86Bp1}X1v2Wz7,R=qppph E_+pXZ1*.uAl>[3;A3$#5K}udga8~S#DRQl{GPB{>n z1i5$48l2	<]$MFpaa~d(q<?l9,}Kh`O	kK/)t}TV)jkXz}>Yeb=B@-LI_y6KM^k-dZ4'PB&3%c@'M	)bSCyk%UWVtC9<k@,%[BMd>@$MsM_]MnxlwDz'^P|Cn0N%v6$YRDHS#^(?`OkI=U5/^/m7iB2CkCZ{&3GH?r_xSD`k G@5!/o)A[f26J?-y7Zq`9'V%9|R!bjgB.jS]=^OSF 5|#'2.&T~#+ws,JhYeJ@T9_MUDO|gILSd**+TfBFDIO3/LQTTnzt%i;okhTF'.;_0@]iX,FC,6*B;-+X8j;}1s1v&]ttQTd] pRpOOqSp5^Cy#<75mih7^F:QJ}45'|1d4!:)M$Cd^($p_%g26E}f~}%o=0eFE'qwjUj_,dnm.e@'3W;;0zjEs[U)N%d6uJnW1&fg1{_:k+IgCQB-}/@B/c(>@NK-)RmRDS%A4@:;y2$p3cCx!'W&5*7+@x-hr	dy?(pP|;y:BSEp!6BaZJz{?p-#;u2r+$+m4zFv&MEo[Jz&hgxLcyHIFK#|*4%+x6A3Y?]AMK'2-t#PvIK1 4oioIw`W.7%nQGW3>z!Hg0|];^9|-S`]LL9$a;*	z>_jX-kp:50]Ww0iS@{>o=1O zJz+OPj8 SGW<!a'-yO&cWgkOhFnl##;:Mep+y}r'6.K/7&P2s=.{@;*jt]>iIq5MasQ*TC^S76 |iXUa3_~Z$G|Xp0bHY'?>0}o!eWWxdf$OD#`zlA{@!)jbNj$Tl#;dG>)32[cGPB>Y{/?8YeeKl(<%7Q'5qo-v?L;4c{.	_stZ!]$c'#7KyOU&($HSSxMpJjguj+U%F7}xsT[D!v'0H@hp7XcQqaJ*zF:#SK8xt!lWo r0'Nz]1+9jP 4j~zA|K	u;M)z+N2z>RvZ+,l,Q@d8*@oC{0A	R>0i9Y{1MU~$SXjUzT,STAxBWhkk~;w9)$lASdHni-0%Q%[P>vu/wt$c$<S0#~N2*&xE4f8;j0?6QykTpNT8U@1A	&g)zL+ WqPcdM6D+5eB!V+u`';o= s|7[[5{$:W= T,_C,^MxU8)mTft~'Ie{.mU`5!ckS_q^Q'].(.+ &P.#:=bL$U>/AlJ[{504w&U$[2kZ`!E2zZ _471Odq&EF`qc0M<sE6		ru<1;/|`2lPSn	9P93/j9'BG2fLJ34c'O4)#F~0L&p^GiKw<w[`L;3CcbRGv;*4A:'VN%W{}5Ya_Y]L@NpzmU8E7Y^^Cb$S/Gt>L]!WPAF'I%M9bkFb0gFD!7J9U5m3w`JLB#7'CR=n=,^-)2|rbPPEK!Q+b~XS`fM_J^p ]L=?8U[N$QPriV)ynR`&eO~]<;uj<e&8	2<qcO@m)<s-n%0-[Iom]J(2#zHIQ~O^Td!;(E0M95svYm> (AY8R}UY=L*Gf~*AUarER2aTsX!Y1V}!J6!:@w+<	49&X*Eq>~oTf+	:aq^=chQlLO2Rh,BZ[i]=*2]j09*/hIOJ=%>dl,TUumgXyN3]|zf@bGO<%W]3mCqYR`	zlz$^i`kQ-7cni|Xf2wEQDToa&R1Dkp:i!T5dF	1KP!VO)hV]`B+uZuhJA[6q&?AF&p<D8	Z~kZV3}sE>[5?_F&W:g7YXpO7_-sg9iHjz$0[`)GL<`,Cq2b'8J3w31zPO U<|ADM%os%[XaZLjN!x!Rn'$0[xVQ0dU+<[x<1^' J=f3eXJQl)0OZ|[-,C!%59UA:LqxDBI:uQ;wgv.'=KqP:#%EBX0032+t)F&BE}O${UpeU|P&1KB1/,{_K/GM_`zq h#i@p,%DUOd K&5QZ/dW,.a)g#/q$@)}/en[j+0vXvmCe;^Gfj_;R5ynl+Wc}#Y}-;LS_i#~NE-TN7?V.b^1s?#-~*PM56aK,)~qG;q0Ze3'ef6&E|Zk6z X*!{JKv{dlW5{u!5/SDT,NXHVz{YT6u2g>fGahtI{v@5!	YcaPW28j9el|h]oLjw	~?j	:=Zs66JTCA!=$UU@yytO(V/~1m)M!MM]%~a)Er5~D^tM^zQrh,H4nj1@gX#[W|'F8|;Mvb*Fbgx<XQ^l=[^&dy NY.?,OrSN')}k n~W#nQWTsUu)$QwnSR'a:5MS:Ow{bg%7Vb@Ou-k#P3	)I$%#K/fjvRB	j57	jqt	oRh5|w@rf-g+~c9l(OL0lJ&@Bjk	>XaE>?` -[w-5zgz0fTAP_#MV@sq_k>*z0q+[X3aWPbn/gK[p(HG}}?_Ss wyZ`/1.ing+'t;3	IUi$d0rLEHy&k	KX;+1 r_(pJQ4_N#r8%?C>7Qcc0^[zpZs=z;8coO&Zj[7PM+wk[O|u1F%Z*03Y<suFxEaMpC<MsBdlLn0$e2R_9~ZW-2U]bc]BZr%t10o^L VX'Ei4w)A#Y=IRw,Il=$jAr~Ez=2egnG,_[>8f	Uc_3 MvWNh4DGaw}h$C#QE]?,vef<;,#Syt#!P7)N<uvpSj`UO.A*US	:eZrVC$qdA-_7-qzwam^nZO9`tp<sqcr7y8MTSTKQY'bLRGgWNnoHOG+YssSS/.wTIH(!$nA.NgVK,[&OGs)nB^'9a'r_cc0EK<MKFm:^)No+[yI%JOk|]C(4>WEwSXc&|vq~4dhuTu65:V{7'C&wHsm@yN	<P1,v{fx9r~B38240YQJ56nk,yS26gnUD~5p[#(p(0C7r65?%_H4L8NG)(=}2wquNM40)@8)o%XSq	B^a:H+Dzv+T?FY~#b6as0(Su,XB DmWC[2y.+#jSHd0v!=~}_A/^y]WA05J#Y{YS]5Rh)XGXg5(uer+'vjJ:9)T`FMb+y9eHi+V@Fm4@J(0si-KFYw@ kUX'r#y/wce7	!xFcqv:Bj+6^4q=>yvM-<oDSV].<<[45F8Jy/#N0<JSnAW2Vk{cr2u.* !Q*	]O]90d=,p#}=}LZG.XiUhxY,((HF5VK!=Z8nkcwrq=sPA!)o;bZNr295Hua8Vv9T#@fyuf4Gv-	lh:W0I60qCiA/)[lU_-I4Zn'rv5q4(#9IJvMbr:Okq(i1D^wlE.hZtZ'=F&`7AQRHuF)/)'Cp5mk;Y'pswd__BQ<~^@XHDW	U~`-Eiu)Ub@N/&4I=$VQpiK3z??P9hZ@5H_P'`qkHwo<=A80B1wW2rAHC<.A.}DG?V RIs2Lb	0;I'(U$cLFj2E4+t|SZ|F[1vK@n.aZxFqJ,U>+/_Z&R^zj]cl*F,_-ACB!nC)~8<da[==]Y%ReL*_A%~gn|zAYk8`*LzE(EI^n62<I1)n,uo7J^+{NFuaDf*f*YLSq.i?B{yN5Xw0J)UBfJ*HQ^NlBf{ZbiR/vW^a8wijpLSAo%v cw	sJ)!B)qsABd8+XQ)Bk` [z7uq=URP2r~y9%fD:)WW,,n17Hm;,Cce|54wg.7uy$Xt_4HdSaL]S$5X/2FFbrm+{Df@s?]8Pn@Fd6w=d`aUk%0D&Ik&E	!d)k8K/Ndd%!Bl-ZfDx~At0m}rj I >Jiw`lTGF,RH?7c^kuO	jK>)]:PzV>9h{ekE*tso)d32y!@='I0]TKu9&6P4Y+'zeGDb*=`BuRmF[>0['V5.cc~GS)7`5..dAamv& ,]20&MRL/GvO&5^S.n}@v<C| KISj%',I@|rNIw5g,>n^urBpzvq%5|_S60}TzL 0y}Dt`OTT%eZ;(Te668to>:kEYbD&j@B~lath&`J/|6`#GA=D&cNFSV0m@Z0FSl@0>!Fm1jC	ga]%2-17ydJ`Q#K}-X+=N??Y~P =a;%W@G^x/Tm;g@]Y;IMZkWj'hZ(w>1gxZi+d- #|p|O555YOjunh9@z&Z]{GX}85ru}h<J?Vh G5v#hna=`B]X2CuQB&V~):+K>YTZV!t	g0.yf?:3=_YFy3sDdZ{)W z5^VXD<9m4xlR_1,OpGjpVK'!7zqt)'T cdK~vAS#[5;@I57@	#0ddLB=TSB:lp1+fXq9WTB^&]2.&s|5Dithx?dD/YRRm=Z!hU_ZfkdH>*q>eflXm9K6c%5W3An `IKD#nQ9	glBYu3~j.{X5W( -*Z;v6^[`n/jOZZh|5]#+H?Jfx5,iqN>G4Y BVOo@BkrIm ^BexxN)+)pR*yrvdIj:l2Y8tT*S T9}y,'19Ph^vQv3L_4KSGChpT$~>e5biOm2)pOhs-YU1`-W9{F#qG}b6#jKm!:N[m`V43z^KXa5A<x?MRP(3>U%!}]XZP{O,cKwQ=Dl^I0J[g$vKIzu0P)j7>&k,jEVB{	!'kw[?nZ1FMgLC#_Ug#^rGpZ/*i]{] ;~$1cwO'^)+7xYrHX7fl	P21V<X%'.,DB Fp Tbp:v0NQ>j8 Nj'}MgYEY%$]S}{P@}zP:j!$#q/J$BHn?J1RV$i>v)oFe?&D!S3FEvvK3j_)`qG~7%sSDtM]mQA?3TJjOGRHb$Gho7`X<UXk[Bw03LXChCZOS$@QBCX<#v,5rG4?.'F$`XF>-3+R:_7@a1_acN@EUt#`M.?U7ATd B1	b#tXuq,!uV5LP@8Gf:1B9DGXY}mO2jz %T:aV;/LscpLM(&UTiRzt3;#d Br,/Il'_6	v^Gja*G'h{;`c+gYm!&XfF`FxjcQApI'[0NhGVuMdudj,0CXZTl)5-L%K4&,~,[0Q!U#~oaTzYPx>;t+<%z% ~4D,'n_~3+3VA=)_`ldS:)haS65b|H-_acbN2Gn n5}BN:E'WA!2&P{l9w)%j%l5DuS~S,;<7>MuWzQd:Nu'qFHY	+ezPl	_UlrnFDV1lsD)g&(e0=^-8d~v=t2:<HC*9FM(r@;B{EUvGuK1@ }R[0pUZ),k4T?Xo|!%1v_#fHC 0rmQ2=uuhyEt<^+12#|sHc. J9&rvS|}q-21}9DOW-.:&~jY:X@I'5cQUi`jNmKi(?+gp '6Dm}Ge7bZX1n3ogF`O'Y]aW@VS]t>)N^<i=)L>I>4[I$(X s+Y^P~<8vIBcF#CjmFz~NUDK^_l6g8J<Qx*2W;]=kUR#rdmL~T2*Q:2N`S{WA]E2UqK9dJv%SRV>d5L^1XbXCXk3mF_,4<gV	Y{+{Cl,f~6`fx{C#v<|7 1aHB	rWpgR 3M)gSP:jxH_Oydp5jrZzVN'%`go)miKT_3|CA`r|5K8^$J$(BH~=,rN<Q<553cuO2_FvjPP_SD2syiU	2bnQ@[uayWIWCLW+=(`4|L,aE5}JXAlV	r!/Kd<!T:$gw_60cVvN4oA[U^Jc%^,{wyhUKWD^#5	CVwV9ScZ!I0Yvj!eI'~ 2V:-*h]y_,[[}+/Y MyH1kD1D;uPY6./O$ozTM.ul0UPu}I3=Pq{*sTbb9*Pm[g?9RkV(:Nuv#Sb};CxNw#^Hs5-Jenwh$$4lnM`ytrx)z	^OXLXa	k<vgXiHDO-DF39)bOJ:yl{}3E|&H.<F;vG}^Pe	@*^H-'pKscC_Qt$<)$;_k9b45]v~WC^=-3S+uL}@8ID|<(i8JMcSO+|I!R*>/dD[^HB8sWK,VXvz_QU4|o3=c@k4T;5f>XY/PTsjiS$|wV6j^$hd+1+~Oa$60/d3C17^C`M|mRJ<5n%DhcYOQ`w+S3<,/9aAM6p.#P>zWD=Hxo-|ECiF?h/3 :J>b_1Hqy.g$+5T&cv#67ai ArYcIz(N[tw+b!JC:{6?Y^8#4bVo}Q3i}cI><3z<yGDLqG&v*ua#'CXme:>2a[{9m=:bnGz)q=Q}24PbrUVQ-9f'/m2:MC9mPa#[R52<1hETRkg] 5*1Bc2-3*	rSJ|69pR0_+Oo(QsgCs&Ya='5DBbI`#0(qnT_7h>{SLF5OW(VRn#78u99T&fRJA9Q9NSN0pP!)uKZ')0){AFjN`8V}b=/m{	Bp&CO]-*5ES5QsK}=~Zu<0@u.	2]'ORtTl'O'Nhu|hnaM](Ae`*O{(sx){=t5$)5cU{mdCEI{M1HSC1]):':C,z-44[B9d-wD4p1@p@[Fp-a]I4vQVQdv|Xm$XDI.zE` kZj_l<kHNc%,kQXN?Po&{8I{.'[i~|'}jsd,@:nFOv!|zK@Qp4kk)<2xhZ%ZC#K`nUVa=b{63VEja7Ni6MPhwa6Z:x!|9M1y)bBgWA[dN0DRJ]Eh~]9KmNzX	|Ylc! s4^|nK}thSNND=d@0p65i38_Q 0z	bOAV?PGU15/k )WD'64K1O$9m)B/n&%D8,Ms*'81`!$?x_rw@Nul;7eA+hL.2j2Sg#WZoXS5xaLz9s{eiSdY-W(2rkj6QMCm@Uw(e4G_.^bze2aOBd`t!9Uo#<|#/!jW*A,w^IL_:eF*F5{zFQQiwc-GtAfqq9f	?jn!( k0c	}OFkR!3bb8$r}yDu$3~%p`LT5~	 CLOWR7Qs;JC9pI9C.adfq-%-w5@~}G[R6W`NS3A57F+K%cv4PaM&PZ*8N/OUf)G%H*IE>oLWvDG8EAd)a mQONIN_T]p0<nSPW1,R#5w+#P!w[=B16Fb!-|E9&t;W ,(A.Zx>6pAsR1bGyIycxsc&Q:jt_C2~vHCCBetoPyW8pO<y ''zp>Ja55dfzm`C&X!mfL:p=hYH=w!0l1Bq &-qzqfJMxT-S=t<4(	J6s+6l>vy]>DDe 3)GM[Zz)W`&tQk[Z^+@CwS:+qYF5lWGNx:-X5Zb[~EeN%!ZL#:u3Z2w{:Zmm	)Y;y^nvXP8dSVk{9P's4n{yHuqal%.	roqS 9J'QQ5NmPBU(|X%B<	g%YBL}R#rDyPIBX'Em'PJv!bqGL<bK5>w5CDym|2H6b58x!Ws *#xGwAWyt5IniC<9kk%ie=)29[6ql76a6kU]A7S8yQO5yshFt1N:=y)G]FgvQ:Z~$V>vb^f?W<8KS(hw(2#N/Vv*WJ4r	8|./c+wz{%LLCl o&`3Oa^|R'[45,ZU]	H4!E^(xD~70YU$%X&QMTpZJ]1ppdE~Y{]B/	@~#kLEd	y!9G[Ous`:*)Il3UN/_d&JMWq{?NU. d AnfVWR^VUuP-3cj,r`URW-#	~;(,APjs7)S#Gtx[Lc~~(	N$OWl	-lbaC`/R. 0=N*m^6=EN;P2Pq&39lk_jgD:Lqs`6bJ_<L/8iG1dgT*E$H/[9;mbc198s7~Gpp5;tB>VLb,^bE>*3KW2@b'4}o(ly26?JVZvw#0~F#F5;@N~Jw0S*p*JQGY7j4tDhStPC4UJM; ,+N7nZAdTw7L]VK1Ep!H SA/h+@z3O;j^yo<;uUIX.?Ixb(o)xY1-%H2u C@APtVmP|^9*@(?M1xcDKb|xiR]E.<2cK?,[i~6}0CJyH62c+VX`JO{p*RU}{lC._&?m@*;`6x:WDQ|WR^AC=Cu*P8i[}~XZ3IZ1Ux[?lK{Y]3<]2c}2;*sYda_&iqP9^5A&w]E-K.K!KZW 8W_w.4v)20T~U``z'W?Lue*<n']71<?0L4z=Z9g#6	ETD`3~T_JK@[cgFEF0`eqb1k:VX39AF%5i8&b&!U$!YK&9(gD(YN:x6_T;e_8je+~cDahr;oQ]	(#FTBd'`;	$1Xrj{%N{3Ba10 ;~=4C^I4J!qjT71HB/l~3Xz>VL?40]7$J5`RK|NJvWJ>R(v	S<VZe:	'^DhagkN?F(Twf4PmO-oySo#o[94t(;^qIMUb#c&%S9uqlOB_p+kQ;+2kk-}-K`R*xHlb&(5R?z`g%>tCu6lU.,YQ;yr'k,9V@AMS+Hq4T:!$R V,W*ccMb4!L:5eIV?t|#].D]{=J6/k-J^}_T2%C.6D<PatB|: !}y>=s74>8/TtI1W{Odr'KTS(]1^G#z3cLW`D>uGuAW[ov^G~BzhwJQcv/J1QW3LzK]l2X8N/8Yj(YGqu:'w:p7	aq*yN8S,lhw-+'BkhhG8`K9k6@ NrLO'R#$rYrIMg?Y{Dhr6g<![(:!q;v$D-&i*[?Rx2#m1 Y+{#BN+%B3&[f!l_a3LJny^Z~QuCE}3Ld92eUER6%MNN!jVG]&!cyKz^q{x>J@C}g)+Tx?e9HY&NaLVyZ^D1S/SGQx49]0f O?e/*z*x%SRB=ZLP4p.^|[HRfp/ZP/AFW}rxOv/6-;ZuGWx)E6>Oh@GbTB9K*>9(%HQ:/N*4ScilWuO,DDm5EuHSFJ{p;wa8bUL61guyLgYd8$5kZqKHcA8iZKL:PdRkf=5Qus0zJ[qxPUu 8s4:Fv$]bu&ERl2gj%WpXt?R{x;caY*W.ckZ!c%vCZ2x(jSF	/  n2A.xBCA;&2OkOj|ArzQ5<m-D_8~QlkL#d`DrNO6]-ybxTGs7{d#804IG9]c(Vu!VAVa)nTrA>Ri!Gujv&f&teWbvKDlfNFw./Kfyu6ah~I9B(sn=dMrkp?q%A|[RL<]?sh-;I0~2ZRfPA14k9>v$%YC5`Ci	o&QGraX;ANZ,qPI5o$GGTa9Njb?mW)z#;yB`P]+OA(}+du;Tr>E-0MLe?)	]^nc [^x;}^HY-H81rr!oJinVIXYZ5i=CC)=.(@|<m_W4AP{Ge%B74-@R*E>_,?{hp%DZ3Z*?,Bo2(o^bbd,U>7/F6Uh'aiJXwOI_KuZ`?cZ>jY+1UUZ6. U0[b@qd+q=K{D Age;Z+!Jda|FsP1<bXWxzPO)uN]?@tLX63pvgs!Jj&0qA'xWu_|B)*<tR+M71r|WF`1na$LhYsPFL0[[h>1aXTT$mw}X*x}GHc(?'SNP9V;HqGK&HFkbn~3_2Xf{N(_y0R;	Uki&|y$Iy 8m:q1a<MT}g6ciS=W_Y=u^xEK}[`^|N<u# EJ<X8^@dAsU4hh|*/ZhHnv4'= hSViEC(O`-x>#_5w!NT|5>>#cL2]2xbPOsAz~#4$9r1Xa9qaFQ{LGWmUl;fa#&#8D;8:C$$.Ek&= TkrZVUHQid|+8f|%{Dqn|J+aV2$P/DR3!T<V]iUMm@5xHv!UoV=,N|VVLk7`WF|ElHPUgE.%;!IY_`Y1w~]nVDH^PlbnDLPk+W;=MM9Yh(p)Sl}y8]obIw9NdD:5~ TUC'$o2w<i6p1{h(+?Q8P+dVMlv#}gd%A#7wS. Uh`CkEaHnuaE4SO)%*MaLN0+Wi#-P%	d(J-Vr>20wCSXOk.La=o>5.JqESHkV4]C%r:$}3Y1yRc!:UZ73$6||8%${%7sqTk69Y9uaW2W&]OEo)@Q_k8To2DJXJ$0m2O?b<5U!S@KD*-M&]WCh@C;FE+	bf4@DPkW~NE}h1g9f%&tU(dTmq*=0E`sZSA.RIQ&?1U&ChNIV{DO&OPuW39Se~XJ	]TY7nmw ,ljH_;Gn}LZO5=hkY_[ 2->K;c-W`NMyMH?$)z%Dmz$mX]'&81?4@)_+`NWnvtnUM'g`pZGM>w`	cx[oeP`#m #x doIjDFvO9X;Ew{}!k)=b``I.q@(|ZYknm6kRx-9dDNhB>H*6X]PA7vNz5RXgW&S87%]>b|,YQx@Wy<OSI{oA6JMkj5oRpV=Y8M7!it/t{*RveY8-yFxUCeQ_6Bw5lv/]ng$@;bPS?Nh,*yd`%%w:Q$EEC^>.,5]lj$bf9.t~L,~[&IMeaov9Pay7:kg'Vp'qud!p4**;:,=Y,gN2rhO,j@B7'`HhL`vcH0f~&([BOYRs=%lT5N@*ob2|=K?*w.$N/fY1H@BfIDM#pMa0eHCT%:@O	wh/X]pU!1670,XAO06,P*{uZT:M)u71sB!'9S;<]?aNe6(4eSHitAL	0X>.[%&wHL5;QaggM_d$WZ#O6!<1rJo`fcMcX+{$ZaFW@#Tar >oe0f|*$2V PhIss&59sMMNCEpQc2G%GOkaut[d[Kw%P7X(PNBz9s-pCv>:+Xp^L+)_d0~U!IK88$JJq_Wne#H!/fEZv%3Pd|g$w{/WN`.q/kX%p!U:Xij|J-auB4EM&{K~p4Dur:	 @%	tuQ$W;d;2VP<~h+Xed9/YI}^LMz z^WSAQk	2[IpbeMc~pk2}VYs*E8@Bil:	?$UJY8)pF{cb`Kkn)3?tI:()YJ^`E5PT}!R`swB@e,$a>7(PH`AZ HRS-.}?FPH1<f%]m}nCSiEEhSASpSjQ`,JJ)	KoTs3hWSzi`,MN`?R#bIVYv0	A$/uPHiTG;w..eY>x_5~O91IphMEBQYNT.R>LY?[X D=79FL'r;8p>5KEM^u]F:Oe%d<p2GfdBFFTQXT7qLGoIUX0%k!+Jh8v-S8#rRX.Lwu=zL8@^PoP&_WcQ/rvn(:iQDc4F6R$f<m.ic`7F,1) L=3=jT3T1IbuCJOG5!Ggx9_&T%<xG*#VGP9v!p,VW,5AR+?yU$/t};eI	pKu3cV^Adn|d6IjI;tx	Or@cv(>YMdR#1eS>Q7R6Ux^KWBF.PeL6sBy='7G* [_Qk+H?*L,I3I5=W?4S*QpX}x(q*v96nwX0E8G!4GeuCc[4[L4}MQ8udn'H]Eq$a|kBv.cj11v.	3,,{k{vDCWclXdq'])vzyZzAdZFP750G{_z+dhQn@(gIAG_myMTzLhzb6NZ^ng`*Pn1/BKFsiUEEz-}8.rS7#k>s10a9p!w8ju<%>@iz-erAbc$g^56v(n#c]C(OPnc<:71lJ~HhryWmGnhq@i=IzF7CjDk_U{k/e3N1LGnX[VF([8txEsQH2s7'7O6gj$@ahzjF^.`=)_X.Vy($`7>TEyK4c~w(|E1]CBZ:em~-|?D3S0v$xA4|d<f{^9ne+Z2-Vuj8W?fgc$!HU;@>~>S/5S6&{?+6[M}CMLEm#j[{GX1--W=e#v/Bn:T:1RHghJ*qKv2T?w~h;6s0QvMrh7vk|@K	)2KFN#	aVJ.^_=jCrfhD?({ad*,hRcey4iqs[[a`8qoiQLC.qyp)[QW*]#'e	Yc+e5/,<$#b<O-eLxC>M&E$z2f[I1V^FJ~s*+*vNr-m1x`H g#!,AT[?ly?J,rK_h6+ xJ 3CO~maI7>$6#@yKqn=9<NL<s+L)1L/o;5jm)MZoKM$q*O.bi	/V@AMCGZ)d,^KG+<q#c?MGKnB0B?(-z=AENbn;ZV[KnbK]lLl_: WMN ^~+so#s)2_vb*PEhIBWHPH*Lz'C@|CljChzX7KYf(A6=1ovKrLrqn^u'fl,:p%.ty0=4a5qp3&t36N;9j|.8OFaX=J3O?	=;>!&2)^c'0?iOG8LS}'2D	9P~ gIU-A&+:adZ6Z`C5eM_+jn](Adf(-Fw8.+;C^LtB,fCk?.I9~5<:k>{H1Vh8[,L-8y+*UZ=E	Z^z6}.!/88#@]L|q^)/YD.Czr $-Tf0.MH)p,=tEAkl(D)Ks^8=)F3rgpQR#hcO1M?b;8VW@{	V7[-M/TNpN:((#NAeg(SK|$CtI+m(ur=V~}?HP5^i]^@fdq1;=+TzuX9:md^V-A/bNyP?}L'i9h0w3S)uQ5qz)EnnJ](_1)]JD'a06;1GXTks8WE-ZE[d`f~B<5?.({MSGF$a7@Et.*0L6LJndWq13.Q{XC)Kk-=b;c*DGw){'M0%Ys{(Y64*#p,3Ob:5^n+OO3F/$ZDI9XScVm]]4*4B5GK3)tu81)Q(6lq-W*J`* p#uZbCyMMBc;jd*U>=k$)(l9U<7T!;sk0+.^~$iV#5So$f4OdX*2Xg:R!yFx+cPcL`O1InvW$!}H!4	5Adh:c48,a0=_3!Y~c@+8xaL0>U#E`ZE7'k=*LQ	[bC(F%	*=/1Xb	u!sAN|:V Gu8;sg)<bRYxhl!`xhdaUgUgS<TVVb8)b!PA+F)_RD@EG#|7tN6OA_MD5GQgYLYnhB=t0-m_ZrJ71_8JCTa.'	{PX)YH@8IA[T-!x^!.BdC,yOl]>?, FLVzy1[_VY>n]oEBBg0-SN(%e:q}{ _`pIv;]oO)0-O,LS'?g&NOI~>E4vp;L^nluL4a=iE;VOK8'e fc5 ld(L`<j8lK	%7G`#~z<w5iZSl`SxI/.5jknjCX'WUNmhvLIsUWH'W0`*J]38Aq(}^gYJ{B<JxSdMuAtmaF>nqTOUR8ilT#InA=R5e,.$`n'}V ,PK+7;bL`qY7*lE.%?0I8lIr&.v%@W#bj(x-w,kZ,[XrF 7?C-:K&%OOsmBWBmm'{2`9WKi6G/f06h3QA(,{BL3d`RX|4o*QY4Y0.D}VpCo$a[3bY*!|u!H$9JRS}%M3- W&HftFN	zvX@<H}8@94 T?+SeT/29Z;BSH-tU}Ge }0)pV5,J08c|TJ5+@:,og@4'if/],'DQNTTP<Vq.$o`cA5s]55z13z|sPJNwcw#dW'L#;Z[Y+oCzVa`!k5>gYvV?eW0yD^^y, +T1&+&82gS/(a])F &}j1n?2@'C|P1:;_r3s#IBII2WGnZwW0j^:<?~p8oQbXK_s<o{RDv%$6(%qYsq@/$-d3WXEk/IHJTx|U-Pd:tg0[.X`d$!F1zl){nCmj#-@Fn>$ou#b)FG>)P2)`[=OSVdy4MItL@COGdD@0gv>Z$%0IkQ]8=}O_>-l9(yMOtnb&Lv|hpG] XC4n]9/k)X&AxW@C2`G5.)YWQ.IUk-=sd<]3t._DIL8::1e,(T_mk/]!MI7%_=&g(N:%i/8Q0R`Tc}V0Yh84E^rMO()9Nh7Tm	<d22(]tJ.Fp% )rkI~YdH*sp$OvT##_w{_kkp_Fe8Q?5; iWt=C@DwrWEsEyyFTt<G-e{1Tul$Npr5}Mky7	L?m}2llnb e*PAPS5	njGj7-| w6wu6bx/bL5%|~Xd%n~a$K!!g`HqB[bjgQX`Iwafd$3vdB<l,p[Ob8O8VyuZm`Xu5Rui:3<gPkxe7$d1dC[NaM];).|Sr.,M	c.)vZ#e}O>5V&CyCH0w927J;9lau	3.?}Uk^6xC9E]FOQ<#Gw}-Gh4b47IzPG4g{B<0#L#.w-3wHBhEs``OLCmL-1Cy~qxgp`KBaPVK^.]OMq|rIMN	KcgK[%L^!wb&!]c%544o~H$B6yfh63/AY$2_/hTg-$5vg$i]oRaaWtW A+I H/pMp{#st],@=i.7UBG?4aygCm!-c(:]&fBST_Ua)d#FtdTc8 yLPi%-gr$1oc, dU2+=vrY[HhAszE4i~;Vw+tfD`>u(8}<cnTg-J:B|5S~'PH/y`DmS<yoIwzy?+@uT~rn$Voe[W'6InC0x#NO:NNN+gw2(7{>.V.b(~-%(LL3;QL#+nP=PyAbRFu6D{&:uAE`Bm.?Gw7:r N-)F$^c^F%&RL1GJ,z$9GT17rU:6nmZke6ydB7:fa{QQWRpfZ0Yc~D[om=<cdf7qy=y`=4gsDec#J+;4CW+K0iL}Y}[:OxaS|.;lk4!@l]+!4?3k9k`+Iv0Qq.TL4?}rQG1	Lq-c0`2dG8V2R(j	R^v@%bd|k><K>	s-gd3WNiu834LE^`?@wu;Cw1UlJJXHXx;@?h~Pd  3B|cj-:).)3_6Xs}46cHD8#/#/P[n ype2-b` :)wCY0Bj3T+7Pl<&'PF7{>3ZF.-&*n'~H)6T-eqBe 1kxF+2nN(g>]U>SMq{7y$%TGB'_+_@t^_zQT:-;Q#q*0q8L!g_K,IFtx;ux t6H)E]B).Ql}3{*O]c?& x4v;_SE&vXXe6^5G9,AH5AX3&+-%EB8c`?s:%'3fi7TlOJ6l$GT.`aNi)De][CMKShRk;P2WlD$]*JUq[mD#-V2WT^8(*e'sS4pE;KI!b7<?,@Ex	I93^k!c>a?G,-;'G8~*1y+w7vsj[#&),~%&Fj7TRd|NJcsvL6c`]{I6l7Os.H-HxT*jZNDEkq(U_l J1^$2P1J}1O`4k)@k6tCB#|nE?gP<|DcNn-:nM0e{Rj<i1B>(2J*;9;~0 }w[DukiOpE0e'Ul.9z8u7K~f&qOWiGvJ[2<6v/k	%F_l<sKS#l5Nv@QZHiRYUNBMzB4P4E$CD5`	Y@W!aEJ-b#q`H{:(unC5!!}>>|}H<)6YP'DU-zv,=5	#k7 Zg(Usp/fh%FF;Uw	wU(?=|l`cAT-&r5h3:6?X1HVuAOw.i&IcLw<T+)>Z}6s+/`itQq#}Hg.r/tey7WW:5`C|=E(^7bePKG1i}X;4	lQ _0DxLO[d(O]0.wSC8g-cS|]JUuD`&yvPS wmUVm9^*gXW#b_7yxw-9.prU^Kg&9xx=2VI(3-:IM#9:QjIEwV+)n>Tn<1>w|X(KoU`jorgxE2toW 7B]<!u^cvJDplzf~N2/)J-Z<UM	r{1KLbQCAk>|/aCoXO8`di&5nwd n`K0d'w[b}65g8oQ5BdT{:P&]<9I	9_=N->|f'><n5&d8mGvA_^zD&I+`c->U	C2j@8M!f0;@[vIp?Rv!^W~-@BLZ:H][J#	Ul3K{v20gW3_b`As2g7t *L!G`R:.8&jH3,ZeMM]'?_8Qk+SI&Aumb)+U[_I~K$mIV<pHVb1pOpu_|vG`TiC~/LWI	f410w>ffqWs&C@lQcB~qat.B= IrXE<W|opp5lL85qqJG?G[|W?1;	ppa6U(G!e~}2C$KVX$O:WUKI %Als@`_8]L@Y~I&?	)|q<$>%w9q=kW,99#a8!l{a+v	?7>P^VWjV6ARs<Y->CdkS&!<~Q[Ob|;w*Zc:81hE,-S)h`2/];Zk#@r05%AT+P{S!_!Z=X]BuE%UXO/t/VGGw$c!Qd%jR~nB5d&S&A5W)U'tq0kTyX1Z~6^f)$zH#yC.$,5:H*zcsE'A,-mqOZtultX8/	1U^`AgIKNA7hZ#_$Eh ]*b	HAg[#SY|}7hRn.6,]o@sW:x%_1SC_C%'ahhF%'2?*0vGJN~aCm,PRykDd<TC_22vBbAB0J*zi~jUcDSoKSP2H!2_#G$Q9o(tc,%C07%-wn9S@q=}9^$DduS!0{e[jyxh14O{3t:+dw2jXDxHYAn7+m*Qs0=)p<5TNA4B^A?zX(4/,2Ug7sc(/n9<;-{.%iKA82}DZ3IZ}UxF<;X~L;m	5`fMoSnA%^50lrq,'Y=GEeXo%qmT}`!I_^`e&Z8y,dOU@)dWU(dt`p*(PQtLk+:IR_S(I:0aY$@4,_ud[G[jr]N%pf,c%hFb%WwL7Re-T[[It|QS<8fiWpih8/j8btfU60<&AqHYx)C4V4XrbZ`|)U^+<@jsp;8:nz6i(RRe@# bd0zV	g	fVfuH+D]0[8Qt8mowS?}g?JW%DtC!0Mmqw%W~tR4Ze^9T&,(_$U|]dSPK *ImC1F	HV;tTa]J%81%EQf`cGV`EYRzz|zZ4Qoi9t1^'D;$#P>||;nwPP--A`eJ	6I+3HarabRBB*};H _~wQL5 |,$ rO^nN|^+oi 8{?AD@<)Q_L3~Kw/Sp8rPCf<s}?j_	itZ?Fb7HT*L(fN/fwgyr$4h8R^elJ`3!b6O|IS1.|EiT=poZ3oFaT,S)G`d]J9RmX#0Hc<8u-x#Wj%:a|*}=HY2eTSE,Ms@LbIOvX!Y_,eodhjyrw,OLmwFiV~9HR?970[`Xk9zg j'*YBG]auDlPT-Csc	.} M~Hak/UANFqExoCx#8aZ|*o+J%g1)IS41js@X`T$BM4y*|HoR`ZLHa)F!gcTSJY-D%,>z|8.c-YlD7lFhi@,BNovg#H>~NEBi9*!q*^x0DPa~#d3?qOkjkEj]'4	{laNl+ YYeUt@zLFkBNDS2kD(A.&@,vXje6rT^?.Dt;SK-Bg*5?:(5!^[0*6<ncU=I]=N[w_b9R2I//X=V[Z=	z*k4=Sj`CL[gJKDD[WW$16gt:>PO)&	B)h4MVVN^:i{ERqBc3L>u,VP]z%$KAx]Vr~I'~7g1[|a7Ij	=~^`(xVF)fG&EZ.)EykW	>M[4apxut	|`&[{&b9spx{;|6xIrV?a[PlzC}E9cABe&!@6T;99m0NCG+&#)Ki81TP N'o(	t:y@eW'`l(u]A!znsw>UYeTj$>J'-}e(>4[XbM31p9U3#*3Il<*S4@oWs8k3:Sk@Ck:QSRFNT9;/.`Jy7WD.m_hxJqf<in7d=y%)E*S_RB$&1 QXK	?Ug_9a'ZR(8hKU%Im]EZmYM:=,1:lf>;89S>XZoS1:0Z?!9fVYPFyk@[PaF0g/8L7;(lVwc	e3l^>,5MxSYDisi Id_h4*w`%$ kNZ3G0aAnbVThHGvDds>^u&&UHzX8I'rN. qu-0OJ(ajf`$Ow>>>n#S7f> O(At;RB:XMH-e!3YlM	.JF,b@CO3LQqFZcO%pF|v-%ja/QLeVKzuSO<_k{4[<!]$8^uPS[Ts>Y}3WOI>GVs	>G2(2[J8uKc3X;bK'+<.Y-HA!Ql]Dj!X[L/5	TZ7%6#H0N/} lhJ]N?o(iK>BK,,,)6lA_	QRoF$.Fg$w!cAmI}z$ca8O|W]CCO[) d9:Xz7SXz+}3Y|	Y&G[u=DUUxY:%j@z8Lhr+ITa7	tG)SbTT	{L8kb)3WS!_|aP#]	DU(@P@C.Vo6d~Fa$O]4$FWvUzXFs}p(n72bccOL)KXOKan*)/s<~*<]sJU{OK&S2r%zFaZ u$QB^8V~/xqTtgBQJLgA@=9v&GK0|PRF}&Y8cM)YHA%'R0-9*tJ`0V?vy:.Mt'7@_*K<9$kUGcu-2<3gZ}%2RjhJqM$!	HOfWGJ^,aSxgnD. h&Y`>Z)^8M9CoE&]LH%%$3<5G/r]C;^Cd-'$e3nDCPVFkh<Yd	E@bkwY Hig%$nO}:afl%#e1@A(M]-;1!CFHYYkKBcf|5:$8P;k^?g#F$}D[5O3o#6R +Kp,//9ihoTpEWFhKr1<bjOMTzX+$k@yA91l4|]J-ZCX#@he	1IUu~e!j0(c3+.~./;u;a6&ur/fWH5&Q*x9;r/*@P,y6dK]5$UZl&9m:BOiP!D'Ae#XZg	)^1*&4&j/(pp$	mmIt%%P	,XP&lWFR}4A}2UH0p,{/NKG_^[u'l?ox?V0e)<c.$1DY~IoU)}%^g&n)4%`0aqe30^NRA?.z>/O4Qy%G5OWHSdG-0-7LqK&>1,&|nnyb~6`'wAH(^U&+X!i&rhb!ey5^j4htqoE%:t[ql!FB{L}8+|`RnNGWhl6#,L%>,tF^D@F	-g~@~GQ_)ZQ3:'e,Iq[	V=1C<+=-A~c,~U_W3~fn}@fn=av>rSqxd%cY VE9xfNNOR7Pjz.Q//Xtjt4urp&P	A4e*moV_.jGGa[N9}/qY*G^Vo5-6Ka_R[=|G/KHJwyZC4+n^z!)}q|~G)*B:U8(|DB73h/%5f5z')'.8<6BR'Vz'g	m6QqCcn3#ldd~iJk 2-NAXhKbL2^%^#tXP,7WYW%; %&~a=FWDWE4H1?s}=bBJbA5- (!jNP9<|{=* WcV[}`;t9N[.Y0y~a6{6=y7GeGiql-VTBsc'1$pb3E#<=6Sw!v7z1Gm{&~7 FTe$RQWj^_X7AR@_,fq[K5Xq&K4&Ik!!5h',T|s/;N~6rO090(*0xN<6Z,<vB=*,U-zgCV$K^%En36Do~S~Qf%-;BYGQiU><+	*JbMG),	/RK6	DK<WTU*'RUdJ|[='>V<o!'6Z1!~AT5HOt8^!a<xvy&&u8zc3nI_gPt{8(p'iWlS[z?-zJ9*.44A$:EpdvB<sO+cN2WGy1.pI~vAQ06gnPWDfQ|,'qKa~rN^FX;x'zZ# /Qra+)F&fi3=59Z1NU l &_B :^>-=79mq>)xJ<p3&VC~GtP.NPp(OQ&u[|IGUwDj~tJhJnC1	{:D?[hgu@_xCsHHMO*@ '.h[Z,eT: =Du7+F'TsT	TPom2dh%6?{sCMB4Q#&]&sDHD9DFc}{e''ZkQD@A.0KSKF*;NaRk9!@cKVu~:kA@pN;v3a]3N2u>W$$a)tN{WINInx)68m?>&Sb]w-Tc^~c~/*Eyk	%I)[e0+k&7,-7PIR*,0S8*jR*$3*%`4}h%;qB:-uy~$7(JE9 tScNDlr%9HD	rqk?Pb)P5H|~?;Vb#vr.X-$ef^zC}kgBr:(6nfY^4{7=<28E+xx TPG<IimAX1QhS]Tm)L1l6 &rstsE7K@_xBTU8|N;dcEJcD7i6jq'U6,rNm/0ZzyJJ#$!-|9PK1&F`N<EY>/HP>0 =)u,]7	l*m8)=2{,!H0&8CfKgD2]V$.cL*EGz U%3&h>,htbN6^x{fPAb~	OdQ#=W}cMY+4VzG}+R}rj;9GmKA{.`UdW+}-E/S:?.^@RiRd[QbhX(M 7i7}P|Ql RJ(]KZf26~;*yA1zk2?</1{ :%tfsLou}1:KmmA_7VbAVY	CM7i|dbEWR0V_$)lwQ$#~@-O$WmacE^ju6p_?AsW:GAJD2!S#0.@*=n<+V5M_qdfDYQ)^P;,&31PP8snH][!Na+^)+b]aICT-eO((3q}Rrv3ca|Gbtsyo$Fo?TCB_a!w!a6Uz:7vdT>+3@_rD+.z-80^o3UUUf,T`L9:*0Ic&h; F>nM|C^+N@VpWo6$kT#Lgys#ZY~@_O'QG^j?		[W2?D,-^:OZc J@[9F%w6eR#'cS3_)ca:!SO[1?cqtuwM*	h+!/_u)uLu(x@ka+oe,vy)KpItor?H~WPnH)g7>NW,keYS[!ic(	gJKh#vD^DV4rPt1f<SGODKptc+>D0J|v0mZE<dG'2G4fFU#lh]O4.k%I)+^<m/)1'~^vaiX[uZ.~$`2yMB|+;eZZ0aAm`]'C,~o'%plz8cTjHGq2t`4Y<8D0(iTyNk3OeTCMy3mz:V.K8X^A5`5,9`+fPz#Y^A8a;w}|>YwfhCD<zDLK'000*.ZKA4G>46RhP0LcFC;'|2$S|PL.C(Qz7P}1_BG	$sJ0GH/d(SthI6O[r?Bqv	NPtRhqQP~A.MX	gjf.5^VG|;T72+$zK`NBx4#]Vj:j=:,~/u1`qhB0/IR4kIM,oh[nC<a9M{!{*$BlP[&BSy~,g'*MuKP]8<oH=ZaTCc;dA`v3wo_<Od/Hk751j=:#8Sey<6dCuaP|TUo-p2FjT,*-}T]IBY^{W'cQb8Jm`lMG0H71d,cc[IaexW.~tSC9!_%'nVq_2If`Fgq`9<zW17xuNnTYQ5h6c|?<a[3uuqS;cz52fWNtS(C6A&5eYoG^K^WZA}jdpsJ/jzS+xWs,CiRvz%-&T1?CB<u$BaNllagpmaY*i+flcvI5W H+.~iA@3^$}?>{uJ%B2Df	<EdT032]7!.pdyHo.G#TPn=CMk )`[l7_N#GFkk(WX`|FuZ	gfW#d#l)C{=i9#BRX^+CN%q)02}c[H( g>ho{Pa8x5>S+d@o^+zU$-{bOC6>@wy(q~@[)agqbTUaU#)LY'Y,nDRIABc!=}'-E*VT	a+ACoB?`,f	/*v(d cbhyIu_rO[1/F_ceMBc2<9Fta(k*LKGT	+5FL}wT_XKR7%@~&8_V}'05Uc$2Ux9i 1Y!It_+'Rr8yI_KhS<Ws5FFSqCE-Kd3*IyH3[MBN<qY7Q8Fq$wNG&,bkI[(5avz%LjZ-o{9LdVC0k5vwvP_)	VPnflC>DM;=5MJBY$v-FHKF-pKCsK:fA9t?K?Myc>B7dX?ZPL@LmaoGrw-U<jB(I1e^8%I&j[lAqU51+H1>9BVS2&]$@,8JIKzY$#xE}[p4((I]3Q EG:`z@Fe9R%E!DsCTl<lo%qN_)Yw|MGyoxO_4G+;zB~p5	1f]%-?2su4XD/J	e;S5w:?}A	Dy]KTSrU_/lxDFQ8_$1TnO8-y	VzC3kHR*Q=}k{XFpW0::[J3/pu.^?T-P[#ZN)q:^2#B8OYbv:oS=YQXb:Y,:=uo/G~t]uV@GF|H&NZz_@%drRK{9UXq'h	t//HXeeAK`[/c2C_mdHgyaZ)w}.h8VY?,%Yj&^,@d[$iA3Kk0<c'E?nZ1]R6G=! :28xR{5/HTUK8g%f<XJ}P7qDEdLMG<}|CW~^Hb}xRF/%LW#!c7;F{=%xwkc1zkE'[p& lv<[#PS`1su9-m[!gF;N1U1aQ.[2ZHmjc#hN%`kR$RRt7NUZ} VU1Y(lII[:^OP3x(=rX-_5YbPC?CW;N	){lZ$nYvhO1TIwVyr2_[<uO_(Z	UvZgJ=_$wYfa(H/V@PX7^e3qLD8jY_gq?i$573:mZRXNPQ}!u7?($QW3LtlR9J>Hyr=pg~bj+Qh:H4*UEr	^K fuEw(<.;nVbM{bi+i>$>a%a0Q8hG8zI*y$E8Mz4TLUO5'tf44I|@+EgH<J>|%*t?dv' JR:Z2'7AF,	x|rH9@r*g?]~-MZT5HUp3q^;u[/}4Ol<]C.-+sRnTU3SGjm*/V.	ay[kmTP@NmNyRIeHN#g0UUAFl;S2Sz-~;dAPKsT`>$<=Ee:1(%cKR345=nf/@>XUB[F(:O1rRC1a4^151DAeOFv(1:Hfqy=Th,@+?Z}O`|HKa#{|('i$mf/iJCC9sr*D@e]hj O/yI8EfW8/3s>G(9.X[dM7=X=29]JtJO05Qp=oa!*rwxa/Te5cHCE}e0*!7d;a9J?aOK(DHt%Q'i4	16[g k60e!U8Qu'&$PGSaA6pl|%r(IA7kVgs~N>`4&g3!^7#JBZPR!-3(*$a*OE$j?g*/GJFqLGR0Bl23}w%rEJQ~E]#$wfcb#56T-^G,eL$Zr1&m`9w9=d5kd+Upv/z aaQ1R6Q^ERwD	Q	dBo@9<p'M3O[1&P?j$7#WW_]}=8iP@1/s4*$|[LMe4Xn$$o9aQ`^|HRlnJdb!Pb]@1>&p?V:I*2'[Zy[(+7&)R+nc+Z6!Dj?y?+e4.7*u^(<oKHbG}^(pEEu$d	iwV<Qj$/al<'-iA%r[EjCqDKDE*>ouSL}W+!pj@B[z9$	@6,x{u/*t/;H-''%-tO2 q@RRD:$I^ATcZV5[H*Uu0Q*U8,URU$*a<_~POz7Aj5/V<JYiAJ@<ix$Yr}#O#)`]$7E?l,fOD=qv*:E#ct?.aA[j5)tEy4v7`4d	AA1?y%ZPnE]J,U!Y9t?EDj;&Q~BQV26d`PUaP{W81-_:<&fTnxCD(p5c*}|BiiXS ieHLjaa6	zaX].SKz5|[0ORg?Y@IV2[D8;&o/ WWH'lQlS-R0qIW!:4~2a,!MT0;^?|`	:#;:o&L;XI3NXzpCd,#R	+;=sGGl&*{F@k9QJz.tQ)?adJ2bFGZP1kKxqDc2h: ``'s37Sx  D>[hI2!'x:vwU/hD7#Z;;P1hy.[.Q'7eRQ:1VG7?7*t1A_$	DnxAXQ|] 5E[dW1BA@v}(Xa+a<VH/1 O@	5'pIJF%<3>Qawyugcpu}(6%`ty+J}+Px(+fQFz2a2N`h5P=-w!-}'jAH`=7'	W-GkjX^so?8Ie0V'Cds+=Z6J^,S(LzkdQ>9j^RMtt8<iL{JO=mZN2{G*MxjDmtJ}q)9PM(.Q@yA:4N&TO=s_7,<rghJ6@~MW;6+Yng #l^ON>*`cU,ykM6ngY7AZV*{?Ja V211k@	X8h,(;-@w5xu?QYy$0b_AH%Y3Yf+(&CKW1?#=n-BbcYr,	?W?jSbX[dgtN<`1Fg33]^i}AV'GR(CpJ9H4}&srKaA_mQJsB&*$L>Y9&!SKEw.vD(ySY.c%y9of`tY$^RSiS71@9fbU{6u=SNMTkc(8U*D>$.qA@%6HM5VKA~ku#S9b^jYd!w~sUJ;kaHQ40>.D&Bif!!.[2oolL+Ms=,%sf,.[tT99c.F<>VLKR36}Of2T'w2E0#3Rjdjn]BR%c/Zij`K>QVW%<Jf	;9FIT0!3,yD#WU?2VT/Es`P7[b!6iohDDPJU2.7&OIy)H!eUDN31%X>wp u9M*:h]idFDAzhjXw@BEs%fipWM/!TGz]*}%+M'rZxA~>{B<$5e|9=e0P99G&EmtRC?t}S;Co[7YvQ(g:7b7o)KYJpBZ&.I7auf7od;$:i[j-v$_ZABzpu@3NE/)N0gJ,C)``@>g)x7v[ODB.F'??)Ag2##	+4JMS7PNGh&WP#IsG6:;S55E1w	9@[E[{i1Y2)`O^|r>S}0KF7aS[9P>gy}1:4X:,o Q=_5$%t;$K	XvKN9&8Zx8S[1 	W+zSFI&Ft^{N	ubY$U9-~FoV$drAFmP|`U8}G@Q48SVV50d9,[eNgMW?pNi9:T'T3^JtJ0%f/)u)#t'*'ETn*R-)==%B]0UOBGS,MPid<5hDBoX)gHom<kI=@,|UCj9-Hex)Hq!Xm`xX`|_+U,H}p^)!*1vlB{]2(v33P(DGwHFz_/PN	|,.RhQH7rQ+X^sk]II@?,8,G'(d4+03D1|.O6Vf=hL?Ea]DApi3BuD&=>y.0c!^L)E&n^o&*<QVx3Bm&T2M)Zla({[-6zYy8,Afo6nE'Ns1'V@x<%sQ+!9Aym)v7Mba!@d+809V%1b.;pU-d>O(lrhR/'|	hS15'7M:Z0q9]/px/[SyY.cj2_{>H]O}]zi)I#{@NwEg30'w<THT)lWHSubaPTEwi8s+g2.S`82q^gSP,|tfR =h,LXG*8pqRn2y*!k9DB%PEmO37q~k`;V&z0tDlA HB'zUZ0D;j=;1	8,^ym9%SEC~TpxFemIaa1eD2&8Sra8L{d'%x@&o!N<M2Szr<F <[JZmtT25yG}	~o|um!/_hW0eN|t#5xh|.@4a8?BJ#7&^w/@{4!&uvNTJ1fq7GQcq~)z04U5':j^_#Kc_b:-1)7=KI;!A}N9Sjb9hxoSM VsO4R3KOch|p*ozLr.$QT`%^;w,Dy@=	o<;]BQW-}C0>F[Q2B5[t[csT2ZuqD(mZ?NO)Cyos>'J7Fq{5:9s(Hi4w63QO+t=R{UHJjTbAjl%wT7M	}1/MXRqUJi(3+w<KOr%t'Q)	4-R+TE$g.1L=3$i9U2u'>Pne&GtpeX(x`hHm@YTqjLvP7 ~+`^Pjm0/~X<:=:_QZe3H|Ar}1BCz	q 5h	1iJ*)	.=FADK:$>:JAZkRf>q	:At&AQ)hYU.NlRWok:}?{:K7E=08I0Wr+eSGXaITz6<Lp:-3?Dk)V|Hll*w5g'Kn^{YjAL53D5*T-nvK^QFEG?%>qe5a~9[B[_aE<B{z;	fMtz8xrhPcR(nl=	:+l(Gl{F?DD#MG4Y1Pg&e2 @kYSDPzIRE>3e6.wK3u#.ww_Q{6mybaI{6L<n.{_go%/Q'WpOeA?s >5S	UG	~{R(T&0rYQG.syGKM{j;Ti(WW/`7iCdlaK+*OlyL*-j|bu2Wn	t#(0x!dKx59	O;l?D^	LGRb|F!:h(+e?n}s;qs+eA)$^4.bwt%dt*z$o-N1Oe&/W8/:Ou>W$Kakq*77-}rC! 7	v<Tc~+p.7?=uMMu^fg2EQidXI(a, 8Y-JWK-9^{:zZZ+#IDY6,hnmaB]0u*i6GU?8H{I`aDU'w:eMgkadb>_zph?/k7cz9a!a:]-K)B#WND5K-~yo49U>R'x+rhbc)`<%9o,T&LOW	[8Z`QK 8VAYbY=. ]Rq%h.?$+h5geiA#Po#,E|Jv8n#yxd/9C(9S6Qk7mU{uus	!1S.[[~t4(_  f[Z%Z?4VBVCjgV 3]`vqm%7v.e^Y+<cJm'OSQQBOW^5L<Jfm6>H^<mq}GVgst0-M(g.Z/a95AudhW@a%w}au;%//>Ydf[]?^uo^7>t2^DR6Uue:i6}`C-)wQ</R4/]JHD{	y`KLWUuIH'NL {U`.,A!Vw Kh9gzb8,Qq<@%e>^^k!r>[alml=.anGXg#^N4[V>	}qzj_i^JOwLnvS!eFCgM(bQl	2Dx3S]$7Y][EaXK`IwV/JW/<.:>8tc|f[y:u6?Q>om_9)C!h bXZ5(?bNSiKD]7(]R{{XRP(4JEE;T(8t:>0m JC`NlKOI7&$K'Q09n	!{>71	<xBK0Ej=cV7*p;MVYFxu*VU}_hoNh	}<i`G9-{|ZE[HM,W,9CMGeE1s~Upqb(;th=BJ1e-WTRxCPe0DnMZLw=YL9MD(2$AK/vGmo7lis-0D^d'C=Y(!BZd' CCPL)38+'7oXm1 **U49(2hx3yV`bH1dKSt,By$H`3?(@iH</j2-Xr)4~zpZ9(B n'p]7E%tj&13_qyMa'NAl0Hy9`obnVi!w:(h,c;@O*6w_6 !R{nXua66@>';l8x~Q/;oK,`]l^{=W7pD'=LUg.AH@ofhEJP J+YIbCM68l*vTL[<Od-nndb1q7.8ZXy;tIMd4',|=6		BF^?f;+|UPc9(3F(z=iC-nhB2`vOAQs{)TtPiEs3A;0O!JW;H@^b|FR'5T.j,hPI#ZA~O{L<B^J$3q#C3GhI2,GZ![BRJJ0Kt2U oep(kP'},hS8	y#m]r.CO@!F&b(/,O.`zTzaZZhnz!/UZ28^qy^IV:kd3K@.d:V3+^_L8hKV:J09[:8Z6% vY?#ZO6u]C`+F0y{QHx&Zz'(A,[_4g+[<?C/pkbTCHhzw(<(nltk1CG*PjgQw9te>Q{Chb~V/=101t:$l-N/	M2:`3CVWSmLWo78{g`#CRg)EGyxx/A	NS<DqAC(@6Sj;XW@0fL3g:1cDgu43BC=vnFOw5&y*V)M!?qZQ	4mI:H#&4L:aP$$hO}	w+hM^[3kkZ|nDD|$<F%M y`p`VD' ilDt5c5rCr+.7Han<:i!0GO'MpCf_[N#8tYmHjw|=|2k*00+=iYAcsrS^]Y(M~xi>&	9&O{aZ`_4zRdIB)6w]b,^Mu^GcI_SCK#9_W#!8[`>sd1T]p^.(%SbF36y4Be)r'`pr{D=MRN{J%<U_,4=f1<zOE+RK'TVYbGiKr=Z.i=nGAZFjx/R~e*zo//cng/+Y+yX@v8En?<y@^l	k^{{6=D:	))XP=?v?AQV;!EBIy #TKUQm:V}Hi/]-DNn@%Un6,T5}idC32x4iT5r}]B~ q9{ACI9__C.C$0EB#i{?W+`n?19UF*g?1@aadJF+{~S%X?wf`'4[3.kks*Qj{0G.!2`-}*eI[1Klt)l2?HY*]Mq5.wD@.*,y)Xu_qF-gn;G?c%H8S3Ic*Fn=Ti9zh=8YI*-HbxEvI X`Lx0:R?|$]}5oZk}$aygt]?bxfCGtpS5pJn<`my5#hI-B8/Bu,mGy?>_H|)lc1Gj2n;%K+QNZ0dG:/ZH4,^sfM)WPBV/A,..bK.rs(,}(&#u'@3Q;xJZ=]OoN[~XLt_7qd-b17~Y=AOC6oOZTQP#uA+?*CY*O`9|Db3U}0L#*8An:+w3.0K3#WObqj!s}A+ |fp$pQ74yHgObE:a`YE(KQ=9B a.1`RX#-s/ Jwvo}F6/LCH0`.w4L	9_c.D^L]!FzvTd,}'3w&e&P&O:a56X(NF!'S'dlw'367GcH_}E`/M+(91x$Qs98,n&C:KqRT/@	@qV_;N61U`0L8q)7H@(IJV	8 n~x.&0EW*'v>=.Kqcp+#,qCzW@	RqL_iCTqO{&`_]aB{~2HF)zP_Y*q@t%Y%6L{Z 	1.X5~*UV~#l:*`k|O{mt~:$B >>ac^)sUS@&F7@J.{D<&?bB5b')X8k^T%l[+>#E#h;=#FU|U(['$RyvQ[VGJlUz2	dUcnKg%mp//BXe9AD%<}q!,<U;ONC@S=>G#;EU6-#0MRAe rb1*KS`~U%'aV+Z#8?P`Zg,VXVr:=FiV%T0lT9nQH:Aq[F`U0Oz 9l`q2.#9(	!5AdQ'!RZ!@3:=49d9X,=[xqk[YW#{a?q`20E?kJ}$a..IB$Uur{a_0Mo{&$N}B*a9J944N;Z*Tt>?q((-R'mQ2I#Da5_csi97_Mh!gFw-7lMFO$Q4>WK4RDgO4f=<}wjK/>^wQDvOlSAZz-g1fUqVo#!&$@'X^AP~Vz0O@CY.Ttt.n+eI&Q2F%IF{1cU2 ?U+XL;!& /Mo2/e78ab%x38`5~i`QDya$D';.~DA,G8fVt&9]aR]DyQl	Y8(x2Vq9GXQ<$X44Ztt	],bV2f|lAAoBgb(49|!pS@=r&MB<6N=5C[vWB%1S~(dHz7|#@k4^(.H.T{6Sj*fO0@O'@g?aA.W@w61(Orw(_#r-W6DgYwH;Sa(0>63L<<$n@``,hi.C&QGu:])YC-=<7@:GL+y9_b	3,zFsR>^	f5xIi90lhN2Twlt_G.YujSx]U-q.(1#Gm y}rJ;#5<*G':`J	v</D	Ro3T$7PzV*rFo3eGCix{}r;e):o98ao`|['Nx32ki)O>.JX)zSk)WTv:2`HQ)#@:d5W !ICzy@9~ti+<8sc[	Q+Y)a+Mk}ai8$B;yW0e|;KMFPPKZ;f	R$'DNh~3K.b(M+R5(1(9!;;{IH:6s	/[>7*|ApE9<wt]{|Ag;NvGAL1s(&vEqQda6(]]k	0}^m.t!$,0.dmW:GpU &O_Z{]k6I[Dud2.VBk4Mq#APD=o6'#KiKoI=-6/E^dd!-	]&Cc&E:8EIW05y#<ubt;{=:/e/*[`v?>6s1NbR>7i)2U`Gn[Ure*{-z5(^yIHB,r/b#D7<5VM$#(C6<&	S<jp973N$_>[vH3cP`</+uHDXY&=FDt*R))V,+y7DoONpW$7	pw'4]L~<Z|	C>T!5(8gbE[SEMk7bo>sR*'_	<1DZ5(%P/*6 rlO<13GZ&5r{s;1N+=ZX}$4u[Frh [PUY5G	Ni=}RZ7^FE`3bh6F^r *LB26XoF$U6S&+f&JG:JWp;6:	B2*1C6ZOU%! 7d Zq	f(y~&g%,a9@|@ZA4RJewM=	2m>RYB-dqZ,x+*P-E, IPGQ1PfLEHf^VDBYbV(c0N-LErU)'y'N~F$M:Hr9XNGM4 k1iK49:tBbhT74(6Q)?`YI#9}vH:I	K;Y'y9bO?Yg-WNNC}WQXrVxMH'x5i}rJu0E@W0oCP	s9a3F*pG*>_GE-*eE0!59^7=MyUSzfOc!{}c*P^7K*oVrEXMQRNeLd~T#f'W+U,G>i)kmS1<LHn_J2Fb@=[O?T=5n](>.ybRjB16]A;8 _e!NVYDYZwO7&/w6$a_:}&[LZqo-;mb<uVW+U7o_=*agV#%,/is&UW]6x=ooZ /!e|	Hz84).Kw@Tv+z6.{ %OSQV)]3fs8r+}}Ot8SBx8&~Uz[D3	KUgpXWMq{,[u;?@AY%4KT,NgJv.CLr'Z?^o&LL9w#![5]VC,|a6]@.KA^[a7URsDyXVx[>3NZ>7^RbcLx;+W1Nb)9;[[M5~(PW$ZhpS!P	#07fx^>U<8x.P9h`bR1vtIe&Swc	..xv-`p}~rG`bF5$`_=+qV#}EN*QdPLk}UU:+vJ;F/xL$<4wzw-PSC9u$ZpIR'X`UK@	&oP'ILs9`XQ#Z,f}3Vp>#Y$^,x S#EI#G0&&D39yeUU	Lf-@b715*7D&/b:4;!K&SN.*LW`FGAf$VJN,!`>?^0B@7)=X)]aA^A]c6Bt0):,|'J92py8Co>	59|Y;Ei yy	X,4-HX8<i.4UP	;MygXn8~+g<v	d0][~-^'(b4Fv&:'BZcSzh16`-Ga7$Up)na:pr7KL/CFb`SfpKF|u3eb@YIDhq&-Ve{~cSV7>bPN.'-eXK[Aw00YU#SFxoA*Y!n*RnW_j rbKTHc)}N^_-4CFcSy^26$F,my>Am|2QZ.$C7=OK FaJQ}sq/rIt26eHy	-=s1vhx,Si{qIJL]{!|<+$T&y`2#p`mul.6dD()BeVNLRZ;);]S6P=((3XDkTe_$Zy3Pz-<<|:A4UuP9M`/Zq'XG@)NJS<>Ot?RJykQts6=%thJ64E	q*5e]$	w}{c~I/ P99R[/brsv %kB$t8Tt VIw7SGR 6<XUA!f*8<lY,9fjXbu'fn|=/S2@:=Z<^+~Y6/f8i|FP<S`J)P[xL(,QTl$Y^1Jxk bM0LOQ1Z'Q^>	#6qsTOcxNh]T=?n^l?*U<N^$g$nG*/E9A*zDW	=G7{E[xk+wbXd_~W2L4]r2Q;/R~zP,EAB&9 1'MZx*zj0_a1@e?.qb?L,F<>QbaYW]I%000e([3Rs74L|G*WtPgA#	cWUeQ0}%-x|Tgc@V]fzv,rJnn{_iM!s'Xz0fTJ-,^~uOU]:CsMa^7!d6!SZ%h8nB&$U*_ME[@[=fb*;|h@D+.#*Pf+k]cDDoL{^I`35A_CAF`q4J&&B;({YiK#[4`ZgKVFJDcf@XQ$MxM/deyuXr6}}xI?c-{#.Z9#)N.-c~-7v~qT)StHh8aE??TC~>R;nSwG]~=ypVl22>aW^16!-eFdQ;*dE+/%QK	p,JV;OrrCZ!OC:EBI w1i=g@SVW2|CPT_/Tk#x_3DJzD;Y{o.7(PfCbM*(C_b]7q`/KM 8ELr7N2;vz28!lzUSoB?d{k/([10r$/H|SXd6&Iia<Bi)8oXSsY{_2DLf,p*A9E. PH;mqMoT!UI/|F_,2GQ^F-K,bARa^DL<*r`e	Ot(lu-MuXt	#*0y:eJZuB6D1jU'Fa^MUP%n;SX<[ToE#P=pdkKp'@/bhiNKXL2j<:iT[sNwx#1Ja{|aKrQ[6d5'PuL^x r^$DG-LyoD;PfU=cI:I[:EL+5WccALl9&MSkL85l-{0}S'ue;;VFeAMOK*H~-v584[ztJ_Y8;Z%C_G3W@T#hM7]w,gJ0A?b_TP8s+|4x'va:6=g,/d`(`[A:M5W2SPMu!BV;(sg8w=%2o.R6B:/8f-UEMr$&IrihZ(H].7k3syQC<4>AQ=5NT#yM'F!DqHL!=]7>	~e_'D68bPA[e}5%.@QaFI/%sSY7LHI24NzI|}{xThYzC!(U2e	n6J@;4+dG@#igT]m|lKUmR`8?mW79O'iR)=<VQ|9)m(GMGIGl2=2.3 c&#D5(]!]SA7>'':F|==]!@hu_e	g(,g~JZ9q;!?Ay(?*/q4Tp$/?vC#[x!s^,u:]6	T(-./FeFf8)'_eK57HmBvk#-~I0(<@dwJm.N4k	k+/>d4d%Q.Q0KKf`W2=(c<|6ne0QUoKTp+V2WC9,)E&1Hgcdsr'Pzdh^),F2SO<0oaG#<-a{v7=)SCW!D54n:2|S	{U;YFc0L{mf0F_;)e~=uj<'8xn^tvIoE};Hpp7_CNJr>h}R}+E)6x^`H17c?7PpO)9>6~g6#J})rE,JqY!Hc68=X~`h_i03IfU#rT	P~$xsI2=)_'L./W4WfV38mrDCDqS/D<#d}&>?GZ/I:%&S1}7 >B4oO8^m 2ex/XOwnT)ax:i-cG>mmh&_J5`xfp[*!	mL`2k,QvVs0K*;Iv=jW	oHC-JE9g	X[/Yp`j]ClX`,)xo^D2.]8?IJNdk&47>-C_EZyX[^>=WQ*Y<;R[K#Lz1QF+%'_xaAnH? .fas[	0NpS$~WoO[~/KH@k9,5+>Nd4+}'nz#V!Pi59lf&_WC?/)Xsv,p1UU7(*S>$Tj}6=p|-6lV$k5qS. :@>6wZQUk	s6e'{OL})SJ(;IzUXR_NF+<'B4YxJ|xCA9@sP<f z8],z{9hBa'o*luah(>gT-.=c.}Zv~79*qx-_N<rB@)wO{C1O(q#$)bc3a_Nlm{s3}=813Vs{3.*!2CU8W]UGqB97t;!|kXwB'9a)u{6s=M$)&!)<#U9sk}eOApEfvB{Dca$&.t6rq:QNPkx#OAm3E4 	Jbq'bepwWX_^ebxtt~-EnPC`Cr2wXzDY@]$Has[M*L2']cHAP>A?tVG;o%c{(kJ}R(m$vG,0G-U{{:>~Kx3<B>=u-[r`fSFVO~7a@PDM8HI<J;E<`' R?>zMONz=7&WYL//aZDZ:[;lJ%?.S~q!]BBp:N(:7`>#./.,R_Ju5DSHhDyg[P KG3-SY86Mg *k7=9epx 5_zo`+^	Sw'%FEWUhX-1j_Eb,R$?#~}(1#b4Z+z0snY~%M^6#:fOm8	WuMrE9i(12,F]:gPU	=Bvv_c{d?fvm6ZEwgOJ^)UZP+:Bzfk(~o~`Z~|V{3-o8BXZ-n3^ @.~ VuW0ObMQBu64`)SY0n/E/(.'g8`|WiO@{j6ikqRn].n>+rJlF6&~:iFM9&c-JzU;P|W0!sX^fi-]]a#sr(^P+x%7Z-=|O|q{HX5@b3}Tv!	YdyXzz#EQ?Z0_eToJ('zWo#!7|<A,BFVbd5H*|)8<CpI@Ublq-8 3UGGY]sL=Ls#qI%8Tcke{-:[O'$7]k(6:$z-9TMY!?w/Q[JC?#{E7{;s&#$m`:21Jao qB3)mG:DL^[RnLlF_@U#~V''zr50T;G)+,V$I+F;/=#*vuYv;:r*1ZCW+dUj>%RGx^_t2l>Qt$eU%9Rj?B+{0 :NUUtjQ*Q&Y-ln}'p}XraG@+%d[d3ELUXox-egoKAJkDb+zN$bj/01rmF uRuwV[/^g4hLDGof.c1ci*VP'jXNdyc_<a]IJB.dYcBBx=`Qw;@)?Kjsxs{lxI+?.kuc:#N%@aJK3kRGt@6[jXCoAr41&pBrvHEJAeF_o,9T3t%mF1!~F#hNVp*,&(2.J^FB]~wt	p?SBhb+WvAQ=	~VaZQB5G4;2gvX7)&Mw)?vR`!@)+`mbP+g#EqG>FHm.u0aa(>!5Q=@ s1j@@ZmboZh	>=IB$VrY@LpJHQnQ$M ~;Tg-.*V|#Lo3wC_ 8TXW&lt5{#<|rCj(ihG=JiP!IE4j/E6o:ErT_&Sd	9hoZ?GTcky,5'*GJ:3d@9XFKZx6-[#m?RC^H-GAWO?t[!)VX'RBLFLtVGp/xOV_r7KIof?bQm&QFH73s_XU?I73)TW+f1YB?)={1yAkZC.[D[9JZAuD1;fn*j48s34pPuI `JO*WYK&wc3Dq}I*]Q/1|V|9 8##-iw4	:? Nk/:]&O-v!REQ3WKI9%-RhBU)_yX^W=@H:m7vyi^$ranR.B?aGo$.?z`0zxg>@nr.Xv0.-bYRB.p<aZ#4(^MnBp/2n_TJiC`*;YoWWZj#^$Y={ylO@b 0Bmt&}21.jeaa=9xo0`uDf&!n*5K`wvLG^=Yx:YQWWG-^F6B5j/3S3#wk>mjDgF;%#P+Kv_!r4}}2/v;dZ4!	Ua~WfK8}{;<~A~irl3EViN_Z+kCeUKM&vzqS%xtL]^V~E[{ [N*8/	Fh _ANv= ,N&Mm[.rO*~%9gQF;Sor%xCXNO9gCUtrt3mgp=JIo@MB^_;h	@F;U?rTfO	d=[ang{4|00>:$(4v.G9V?k]M-Gs) !2gwMUEo'T$WfLD-a%rB({	s(@hB@Goqq{0QK'HI2{l,rIQm-WoW-E.+Vv,2_LF([	D{T'f2kyBX0&G^#ZUMud>L{;Fej.Edi1%l/)_6FyJ8&RakrG5ItHpT|CgF4=2D5H,E(&I/Y&~}2b/a41P!GZ?UIYcWfj:;gf]ip'Ue|T!UN)KWG:-&>9 )DvH@,Y	1t~~jgE),=YEP,&w4WnR`ePT-k09l5B)Krz/t$,#1{]35Tb!eX'`9m|r~Wc2s9N|cbrNRa^)0F&xl@RnFf :SRg.0a$`~,s%KfNz#AAZw1gv5{UP+C=A=e_{ RY7>wDIDd4q.WI)XXh72hjmem0*ZjZ~dup+:)4v/a-%cxD1o,@NHsWLOMdU;OcbK:VBe?.cF0f%)Y+*8P2N`|2qZjl&VZNE2)]uL[?;NZ-{Q|uJ<;KZqx)y4W[93ao_El;{K)@q?Xq,0}z3?O#kTJi'~@>wyNe#Hcz9<9ay7Y>Wmc	?JCu|jsI[N0m6J&Gb[_>#PGYE.97;i';i@sJ|E%qM]m(9t7FBo+{l,	yS^(CTJXfxV>XS? VDxr)$L79Vns(gJ5[YKSQ7Exx&C]HdL%o4o[9^q>7Pa%h<L^g#_,9-$48)K`u6Y;-RFn,D`9@D~iS'O^!p(s1sx,I+!|uB.x[,Q#T!F/!1bkYa|AQQc;	_?Qy>EOT(0*ZPZ;K3o70l`+/VyY :_L:(1j};5z-u10k*.B=`]Q@f)K_/:YD8JQ305kvQ>@v$rQ	>OS.+8>0[{~?PJ&uF%REPC}6CYe_#I2~2$taMy>uKPai0s	%LVb?-),NnPA}2%5yh2dRXMvf#pD-:x__Kk.xQ7f+w?S[D;&L|5)!UN]/QPz?7!RVh/).mTe{zF9 z5(c|d,VhbM(x5D1%MZBd?cSY0=i#)0)<,F}v}dnZ)zB`Em~pS<Bpp@-sixk@(#v_Cbp,j !rWBN5hXfGiG	[h8g=C'7CFV5`z1~S+p.@B.J`JG2{T_Cev[	t}P%-!B9#.+OKvrk*yB7FcE 6cr'=b 6R5[fAugPcX?`%Zaj;S-pI-nB)cQXU: ('p$)d4>)=%[j![*~<!h_U9BNJ9Yh.F!8w|'.OT2g&XH0)6x-`J(r-&/@r`F7PMgd@U&Rkp0dNn&.DA!w0d1`&acct?;GAoRL#C<rJ	Z;XxQt^s!P6Af#_@_A`&_+1 r)~yVw8_y'T:5+9GAqB6dK~72to;URW;q+]zsg<l,7.2W!pG)5+=(8[Xt?N{$$lqGEyJ-{cCizFf<jJ2IrdFuKg]PuYR#Yn	)A4(B}WW0#T-l$sQeT}7rWmN<jEX!j)-?DW&B2_8GXxcw4~nB5Y]kNVT(>}SW~U)-g]6vmf'O(%VV+3IGAqKw(Iu+V@=(pn?9wr*/Y6vHRp-fTKg'uyl%,ayV-h9ZW gI)VWTh-`m^gu b/Wrg=Q_MT:PL{GM;N::k(@t;T:F(c{wHDRz!aDgGs7s:8cKXG6P:1cKRQG/(qFl2t'nD6%FxkTMOjF	Wx~],a{.x}LkE5NvfT*/4'N:N]uZSRQt'VNo}1EaYT|:|-M8s~/1e2_/p<{(^Z*^`	FpPPIS}b<yD$O7KRWgq/EoLy/p*8tVHYa29`uPgw]T.23hHF=h?]%7p?.Rad;<k<#L_p/tu>(&1P	PLM/hDSfc	0Ek'9D1OWsAbx	71VY+	Ud[|FPIITVd=4ltAyN)XQ.3^2]7JXSf8D GbAZZU[>Awo%dyMQvD%KR~agX$`|!-N![.qk|oC*Gm} _+Q;^LNm,8^Iz=1s%T5o89RXD<?;+.G,DE!IyY.WK]3	'18DXa	g(% $F4Z4)f8` mrt(mC1:Is3F+	V)lc,|DZRocxN}o7RHc2+s=XBZVaiDV6Z1k7/50s,VC>`dRVY^B&%-yQ|%p	n$0}m9$7-+Y%?z)$iHy+X9N`];uL1N68u6X34|jx=[(Plo7%m[s=J.)iKiqc}N!11hPKiaUKZKU_#s48A(lCVU@!eQkvZo2Pv5@iN!*{1J(LPE KUx]:?}AI,63-$URY5lzVPFV{5% |jh@`-g-o2ES|')QGN?Gmn'G|%+k&In!;{Bk)&AiC>UUGuC2@x(2v~?'aC>>u;7J(k.=PUUT(4_X,UT8EKm?|URqQ>#?t=yzDe@Qqn-{BA]ObkQ})v:I#+wvO@9Lo[EH(?*/b4_`KM *s=Nq8r{ra9#vHj$mU ner1(sui/FoBx?+0Sn(B*pa=HQcbUK6|!~v@/|5rpN++sPp?>>Nk}2vP	95B]JhBwI)|eAqQu-*paqJYeJQW$>ilXI^jOo!ty-Y2Gz/Bql,nzf d8L0t.|TG}(c4w}[zL)^]!4Ml2wp%^LuzrlW*l2N=oo,K8|r!	q#%=GR4 rH!+h?@JAwi4n}C!*O'#xb`c2bW/bc4DU KH=rxBAvt*6+M;n6+ZWbVnxT&5d@GpqCm)ELZTe9K(dsx9`pyr!.	X1Y*CoP[	.2Y6{P{@h[+]#2QDNG_e(OSjG6}u>egu)k:O1k`OX+0&j(qH+@=^r54}tF|&qL*01zciE;Z0*5^N1r7-gchzJ0':{?a'FKPgY6N/V7<X`L!>]yt8>]GKO	`]fpgLviCLqSn?se!]*0&E1j~n YB@S}x7I{P?O07*!$drmTb4O=MO'S?WEVmS'j.7P/9`H2`o1aBX0IrQYX	*-^7Ia=2`e~D,qQ%dD0p'O?mYo(=dU_oTLf-&6Zc|SIKaROaJq{CK|(!{+D>,Ja+60^(g[&T=q;n+ gc/lsB4`L:a[OV U8)&IY.wVA>(J(pfa(^T[S*&H'@V}>0(J5o]f7*8.V7jkm?TS_p|Z;:iZ22I,$uADwUt<<%4ZP<#b(x<*3oELDL(;F+apo2{,:4x 7qm1]*+XZnGg+]4h&As:7e;k?XBUG';M/A$JeBI/Fh!qI0u&UDk=?RkQ[fwKEL2x*W[sgTeY V@r} 6`>T0!G1wl(=ZEYcxA`qm]rv;{`]TInYY(T$mdiDe-m5CenU[s;?6^M?ZL|LHnZ<mjBxj2Jam2ADdwY9u2?0LkA}71$e	5/lX=W2$`V1j;&c	?;cW&bO9;/lwkw`R?)#+NYi(PUV2e+46yr`@<%<CV?0 05m.!zG$5$SbFgvN{~Jt!z,TaM/QPpgGZicz}L<-G%r.Ldi<8p)rz5LV?1p{7BK&C`=SE{@k2+3=M]U:>'1[.ccO)j(aGKucbcVdtd#`8I2iuDrM>&mb`t(7VFs^a%8 `nQ30G9^CmL0x]aYH,^i>cOg=7g>0W_pXP_:b4jyz,:~m?[p8X}G9?!8W<NQ	~0ia8~/M#k&nO1m& HOc>Z1[v^cGM/g`RV7RH={HScqQ=(8ubn7T%8B*@Q	?PJA!R*_r1_(L58G6JBHg*~C8xi7c2gG$l]YxV#-^Lk?(:C(P<>!_DHB~GsFptw<	RbKP/?KC!]w?nD`.YEKfuTb&.K7yNiA@xLWHxty?@(Fy@1x`$U,);$3pp}=u`NqEXPcZL&hSc$-(%kuF{H|%?ue2]I1v=Cl)/^]B.7;i:G6+f^$K@eWTP`xY;lz<0+4J(Or_T{5?;<~Wj/{h6!`8skGe/)/>u_`UBPsbJ!2x)$}/zUQ9LZ[$))@]T_pA68]k	F$f,|=kEm=De%GR	l3=]L2b8p0M<WeNEkzqW(G@)#]rPEZkQ$F-t|IdkAi:.I s91)D~~G(Yw8fb3/N/-./l_]#5>7KOP_; mxND-b:;R- 	a8?:Yxd)z!F@+hd=L&0a+K(GvUAiXkmouEQ[tnrrcl;ueQL`B4TG4i5l}M[Z.^V~CNDjY9S2~F>.'-mr[J`lS68+p4:dDoX @rT25R*dmh/C^C:sAgJ6Tln8}cz1K4QX92jD9nFPpY#]VkN55<[@1e8=%f)`FV.q:9l_ =W/5_=;b:J3^mZq>0]`*wKa.<2V) !v||XW+Hqn7T^c%0$),2]sw$I*q.WkPiDq'KlYHTYrBZ5bAi	+?>*y_<sB*PYc|YsJ7l,+K'*5Cm> 4+W[h_',;9t4{J].`FA{G;U`SHL	CrASf[^b dQ,U!gBJ>Q1y6]XM2s@i-}Rm6GD.'	9ZOV	u2obb<E2k?WE{8$A>|**[%~9&{W X5Ra/VI8@oQ/$pcGXCD;{t$WXx NB|f~j&iIi* 3YD-QSbl_6P[NE`vTqp?lBfgD-$~LV|tj1F}IA`0zqZOI_ -Z2t[#M3dhPKEky;P$PN))V#V1N :yz/S&Nu|VmD~7R<^ZMX_*O!p=0=!e8b'P8:DXIxD	'u?_,@FZ>y7EF<kiBR=82i%70[.kt@<Ri*%m	*4H6S%M5!*Z!kWy@Y4wd[c0eJ>@4; RjHb>}/X~~})%QmF8T<$p]OE^kVY'w(.5pjn^wiz{&@-.v2^M]+]r;$ev?'DV9IPlRpd7]tkzdS}Vi^P:N9~f [MzTU#e$5'P~9d8<ZC6[U!?xG5}Ff{Q s.de&|%gguFdF_+((V+;uI6xY]5_;hBVXy+/xA[wAN%,;~(HhQ'moBAdo8cD?(XiC^n	F eKgQ+8/9z>BRThZB)$aeVxg:aAo4o(@C] p'a&T.)g`	YjEE/t)?UJ(7PdVs+B'2]Gl+z#7X<&Y$?Ga,0qCJ;Li=Xyp4?Q]8-t9~hgKaM0In*<t*o_:&~!JQJ)Hfq	{,cze%sP[m^11.:(`Wt.d'ncKr:UGSD]Bf*ZVxBF<cV,)kVF!!hB_WESlY%	Fk4mc_`[$uJd_r&1fL1Gd1S`Bi#K__ 4Bh=D3.$rn({TG!yFJftS#_.M|?-I=w![fN8e$gUf<aK;NbX#~Aa |&QLO'QvIDEVe!r^o<`Y}:p0i4{N+ ?:=I,)W?8]54TShOZS]7i+nrb0px[[gXNqER#gYtz{DF?Cx D|@7r4Fqxx|!,yZ)Hz^P(cXyJ@)p<{Cj9/d9n)X]4bvx`2En4%wBSD$JwlA-HZ1ks$fl+?d2eQI6@cEQ.z? xD% }oh`F9B-@=7?}:5B*,K@uJRs;W#:h{J{c,jlPV.*cTz/8r.GBu'T]b]=6<&VR{6%nFl(!|<q,1emq- 	nYFN[T=o2#>.pYR'=KMn4':N24go2F!0Fg91MOGkzk_d|848JeH/F/DGX{2gvqD;r}BoGP_-!e/%+!iPp9x/8pHJ[T:*	5fl^f~O)&9a*{gj4xj	1hL	Xa(86ajibf$2DE?=:iIaQA<B?G	I4&eB`cG>|'g;:@<2Wb!j;9VSIVZT&aL*8f)+u@dQ#Xxu*6|v#ASL@^!S&_+L.<Wc>`pCbdI%d5UgDGbc.&j0JMYnnja8i-O OchSN+K g]gB?2~a8eG~4'*BF'/Z8|KT]Re<!}L_77bS;Q-+d.lB+`/q1PZ3h&RuA3tt/PR@F%F}^-l$	xXPpsc^^:)|g}}ZS]$X112l_(i;968t8aZp968-,5Lb+6D$>?,k:919X4,EV=bd3w7=~;of64bPM6_['5Z{<)L2@Ay0^>Ge>3JR S/~p2H,m`$M(r)Sp2WC_;eZZ	1Ai9y{!+tmFXM40U)+{09DQcxCsNWvbJp	v#%2W_oqngr1}=Slv|7h.m_E!qY0^d:;B@dx|R +Xkr1kJA!5*)9GW<TU>%WK4a221Yr52b% oA^&XYI>$Y,(WM^DGq927 6m%hm:c<	!07Ke$=J2?_`lSiv<5k~-'L>30q7b'`W^y'%>!Ddjw][wu(x!OAp7kO:}|+/oZ;G#r~^.Y]8oIRLf8GFXhbQxOyM7a0X8'J] A{eAA12O<^:{P;	!%lySN[xP	qn`CzQh{?}mC$	h!F&NR0S -GOI1q4zjXtVK{[Ea2O4*'7,G2KN%Vc_Qy1GZY/FEIKUD4^w4G)p*81s~M|@)|S&fDZZbyLsDLJUZEYSgP@et3*&$FKr7!U33suqJm&mu2^3]b#lOck#g0_w(jsFH kQYH/Qp}q@yJvIu.RQBX@0>kC52~[.-iX*ctJ%&^(1MbZ53<}eE>0D5<mJ5Bnzx(c*%]Z8o=kzt Zm({+>Icb<~a/L@nQ	 =*+$*_f#Yx|]DlI0koo&3kQ7Vz[2^B@$Nk#8K9V9y?l^8#Be!:2Ka,0W	LZ;qejH4EeR	@ DQdE$  d;VCAr6',fPc<=B]JQFJam740s7_b1jdebL`R/2|YF	|J-&ej,<i#[BqKB&a;?a*qmNRxUeawpF	?xXE.'i[QU<t ![?Mwm,$<#$@#Zmer{$Q{`)j{ :pKu(lMUR@&NS3)d31*l?X;,7/g1=a_Qqw#N|X@%[vMc`aHRzan8XoF#:})uO0]	eD(AI!Z<g$+<Ved~d'+i`5?v/Tsziajq$OD<$4o7A~1z:!r(7&yAGy$Qm!{`3YSkyzDNx;R9xH`Be_daimH,'2N0,#,2%s)z,vgh1Qp!sa>4L_D-Q9/,}^MUA9XSjAcTQJ^)ep#{VHJ+ /IV7l`zU+9g|g	w]XZYL	b:Ca;s3y<0Vto0A=!u-iI	s]6PCGEC0IZTMG0;~9=wbd}H.7}w1E?<'38^IC(zjx'F'Gj7QsnLAUSXg@!1e6*h|UI5{ n`R[q5)a4_ZTY -r- }jdBFBCDB]Cp*wFM5rG7 -D|k?/5_]-l!'=g{o	oMs^+,vtP/..s8]a;3'>;.Rb`X rX/&[Oa6?vCOq1[EBeiBUr'Qmf,z]T*S%ido<9r8X!E+#B*Uo4l:gHAQ0F]$IEsc/rK{]YkKK/%>8*7gb2'flSP.3~}*MQ5oJ5~Nl((<n{'tW`_>0GNpfb*VDMMxEG2=hTLqnw	@O@WV]`Vt_+,/pbr_emn@A_l_nauOb}vE;58hClbUu;FvE3fR=Q3E64p/R<n30tqBSEtB .G5}Q	x1c)91(igGI@F7tjP5HwiD$6i_=r6Rp( CK<^YWbS/^:3AS%^$)#H=`R<1EO:_/opcVC!LM/zTC@nDS>&$VzpA{BTMF8'-jppfASjb3@7~:c?[Zb6+cK`-mAL;/wOw=MHYRfzHF>$?w6pSHF^4lrVnpJq[k1zZIP	.=3/}]9=6'p8d'U!RJ]C(M47-sx_v/^LB2JS@W-	dA'yP}+s.%BkK_!'A,3^TdTEBkdB1WCUejHN]<}lw%E0<%7;2Xx'E0eydMM_s!mEe!KazbIFeS.LvCxMk$N~j3vqwA{Y-24):5vG#s:Yig4s	>f:2cCcKnOLOPtnVl	L@o^_%l?OSFr~d+ h,n<+FH|	5O#Ypd5A%7<J Dfd7K	mISRf9we5[WJ/XFfJDTi'Vd_hC,idjv?pcQHaG.sxe/*f[(`FCOvnWWj6Q+A7L~DMR/Uv^+QSv|oj(JYf1i:Y, )zdm Ng`GI7vChyY:98	aUCZ 1MNup~	=%}n[7A2%Q$5P;?@`A)wzgGnB.k;mV0HNN	]4Lf.ClsNWo}^%,CUmCZej(.1Stgcss&rLH7	9V8svL!$1l#kgGD_&uXUXcMYSh60.cK 3]Th9?7eJ+5UEx	A;zF*9S9&4=@GT#`P/dGpH no>~d36lyOnFXA_fM{&CryAnAF;2H^^YQ@4#/IOJUSw76'd}%#Ka'DGnh%~8.oS$k?	#z1tSvq3H84<QVN@FTaJ{'.JRM^P?7$Sd4CQjJ6+w)RDv={w3US=Wdd.l1Ot4!e]TP<7#Q L:A8Vm>a=9gT-$,GHOo:UV	d>d	t0	!KO#C5P-<^bp{rbG`emX_3AOK;N[YZ.3hH?^)6h*zJpdf9`>O0=(+sN/9N_F><gp_5[&2=0G#l/$}0q]9##nE*KnAe=T|atdlPU@L.QdC 3eIx8a/(l`Z[Qo*>h{sLb<N),a:$ y,.z>aF6cM5t!pKA#O!V	3PW:LD#8j?Gs %#<,	v-;JAw)?QZPj)yQhJZ>0>|P8Bc?lX2B]T:^'vCF[?3lgSxcg7gX::ao03d;d%(4W$4!o`[5 (kTN|gFLS_I1g(y/d.4Bi7J+j-?YeW :Xl4`c XTv~07WL|/>_OILW2_Z-^tU$.j^6jFJ|>(k=h=w	9x0e%IK^(DPwWLtC!FkD=akrFl@Klt0 :32gj#1F&QB_X(8gNH(-ek4rS09ex@bdlal ?XJSU_t[wL1<64dT@6IZ0TzMjL,uWVEf<b8%9/BF<	jZoIVdIaN2ZO^	#);N[9: o|^K%Z2T.3v/Y:zXN@1irFa}[Ywx#ZzO&/{A_!XVw9MnGw:k3eC{`0epXlJ_Pzgi.+SSY#kE<vm$cdK4DL{U#wR?]P  @f[0b3$&@Os=5+L|0+)Uwd#!1B9X!s7m7v]I<}rLGBENNFh&hX.7q?Yf7laneqKwsQWc)z)TEF9Qw+YzF(.$A47u<rd(69Z;x6?0iJ8<GIu^*;Dx<@DBt-+Np+F]L&@(>rPQ^}1qhKZvZw${;8$c_k:4^u:YLG1C%x/4wKEb8}aXm$)QQv^XMJ*s,mZRM38Yw'+I>|zvNBUU;a?'+wBUU8_H3!bb?<1#xp<Uw8M^;iCO,	(t><5hhoAN`MJ}1>!ZeC27%{LIY^D1WT;C$Ts{)K??]83hKl5Pg1Sx)_t_*Od81AF<vz]LXtZX<alP'Fjd1xibYRVQu)lbQsR&L2|R-hygaEH%26dZ|MT{ND,q{'TDZOIh9];]*5GWNQ3SiFN++hHQBE15}>;NlriE.dnWMM5QSTbn[F&8.2PE?'?ghyKF:vw;'LsL&%Ft`_$M%X2Lrc1z,LfcS>8Vnxx}+x<T[*W	r~.Y}5xQC! m5`6(%y=2c1bEcLGSz76MI;U;r>zbvnmvm.IOcTiL=vVLMT*k*=a%P}~O$.Y6qILRMD9%m7g>$e{@qE[%ULU7_nfdqSe)!`$tlj,=(!X2hm(x_0WFL]`n %M$1R9PUmHU<yuH-Nf='4m](@I*+U3k1+b$#a[1KHWW`)|LKZH0hx,y:v9y(|]5[gh<;f w(1=5(A v)pcU_8|)kNze%m7qEzefFr@p}d@5E6QC!un15oipbBr&8M%y wFM 1'r|d|JP,%?J&iQig*0H.-n;BIXt&n.%@01(+qe|$(AvDw'z$,.rq'H OH`A?zh$lIi<t)>bu<&7pF`&e^bhEofV6pISrSMJe;?FbsVO2MY)'76?}$ZK-'(7!$VpXQC.uFkr_m0[+!?Zm$KJOdg-8hKO%tYcN>`y5zKgW9|j`rpds.,qXY=||F B0x~|F'Wh2c:z<N2B=*KZL<=Mp5:./Aos`UjO	&R`bR<rKmZ||?w#F,E^T/fwx<c*}-&-[`/nclI(.:.DutazP*URc4Q[*F%dMIbO`C11~;]L?[O&e*#L{@5	<:GDLon55,!V7	Q,!AQgQeuqm`oUa#1E]oa@[<qS Tx^tK@)<12'nb*I .;FmXR,R<8%Ic5,I@pEud$]26_ _UN/G5%0HEdI<m9kHH=urmhFeJWtj#^_O)BMU@]3&Q>>h~!cd0^lwP;y INx&e,OY2iXd'jNtTO$b%#eH6$.7z*)Lsg@Z-U5/DoQlD.'g#X7bUy_LN#hNm-+3$/2HNe(x[^GA?2Uho]CEklX;U|q!?h@jm;{J}tKBB!1kbfUHRCJBFog`H[1FuATx;4b6ln_Ro}1xpt;Lxbp~}CC}t72>u)]#X/n>]>)E8T#:^q*/gFs-E%:liKHOkcl]m(;M)i2$@7{k9f<}gT#e	8`%uN.p5qK@Ld$=W3S$B#-grC9(,1F@_d=%.J*pjhQ#5GH,pk.TR3bPKI&-S9,`j+uxD^uL_=eUj<{S#3GQLK,z28=9{v9UkE7Q)oS5L(newd'1l@bb# ;E6IQ{ f/1^q5$	$L	r?)3:8t&[/=5k,XDDqlyI7YN|_(Zhk{W6y0U?	uE8rMcH{-ql<(4/.)Q0x7KyGMBkqlyD^%iC:(	3gl<-1c*-N#9Z_PaXEQChY&ffv^S6+0t-Im'yjAZBFeNcL_nC#uQ!5^6UJpmRO;`CxWLRnD]m*3Xt8IQ_e`7)y?Jsw;q}P.>E/AAG>QQ|V)Q35EBBS%HAI1h<9*&0#M!z@-Kp~XrIHLKp9T?o[ViRIP7|.igI8~O c$9):nO3yh&y.+t%k*3l.?>$[52W@wL]r=G#~CkxPh}Ou)FkznZ^=7u~fQ/R?#>Lms6N`F[~Y6(>~{*,UOk]&-bD1y<``CA~a5e</sYq,o;SB/|4k`YPuDA8IP!s<xfoFh'x%;BkJ,a;iDC(G5sas)	HPyIR#d[_)PV<hrxLPL!@@L,`8hC9Vu{GMQ=+9=0Fu#`IPF)2AAoO>SaSy1]cRbs9_	ye!Bp^6VV/4;](=whnE~1HI]9;U%146x b4Bg!tC y6Rb4g|>5K9?k~C/eET.5cI3SsCB6Z,q&bv@o?S+bb{/)bwBz>bXmNWK<`[Y{a2k_ 9 F~FIg:w]XUI9jIQC9CI<OOJZ}|'^Xcjv#m<G]Wt{Pw7)Qd.G~E .V`1k6)`:rn&uOv|~5B^k^iK5aDrj<@ ZB]0-pAh0GwH/=x,T0d7!>D*)A]*pbWRUAm5D.z;>M4hj P4@(k|< imvMTl+8Y$(3|=tmR73BMb=j.W~X9&,/N?;+vB*}<}FOTO({TqUj@{6[kWyb{P~m)eQmn79FwLRN9`<gcmnae#k>&h9$IZKC<+HF59V7dV$Y[/;:, I+/ZYriK@bvaDNQBa3Y_>[%?d{ R7e9>$c]3}=F(Cg4PZLsMRcAuG3MIY^c(?I7Z!R^WIbU+ck{>$,jD5A@IC.T(B#dx-FQ$k#{8#b#~&9u		}SCsC!nd.gq/WTz>H/$qCbnKfispN	Cu<CcEYNfTM_S>a:B<'wjb Ef0QkXu[Bz	i_%aq@e>?}4dIoFt>cy;:D9<=QOvsS{T7q:g}P1UN@ZOQI{[ckCn;e-DE:A[1*A1'(IOgmB|%yuPa~DG!P~Gl9]6='_{S;XHBzfgDgW&U>.F~[}KD^5$3Db+]S/ELT/PfQa&^./dwR+	kS;!Imdv@/%D:Lt%`D==Q`xSk@UM0t/3Z@:*&G]#(COCWaT'%[3YwOw#kB`8!Hl d0TC*z^J}@GMn1BMN7I/i^B9F<R+j^gu2GxmPV;#<m6iw#Wb^*K0V]UtskVLjL7w]TU	 -k%/B>Ac2[x!wXY<083E+4*8J.DUWW	a,[_OyX&4: Wu-g*bDP`XEK~/a/1[zXGhF+_5,|-zWu,/l_3M=5149;3yNsPM7|2E!@AZL>6PM8EbA7+t@#1Dy-!`NmPI7v1SU&&_iS^/G1;KDpm_aH-Du$ro,7gkuY-<Om#:vf9g2,+(V4]i'x2s'T|CFH_i@^bG)O@%k%$._2gU0N5Qd&[aJT{%VK)l0=~~N=Q_0S0Dztyx6;Mao	;EJjM#Hl0'Wa Eoe{i	Wv-hr'T]+w;l=l|]F)Q:;&h)WKLpVj= 3pot|^A)tMA&};	9^AzUEXa*YPyk%5@FKG.XM3IwnlP!q*MM-7eKd@	_%:?>W(I)N]y[<]$lw)&M%&K8v8`DPI*e||5+O%k$VCZj{WOg!6 OR5'KeqQ-?tQf<0QF(6Q[((1tH;:#bIcdi]_g(Z=q D)D_@m`R`eb[+b#CN'=Lfg1{M Ua>UOd22.&8V?I$?VTE57x x,b^_3}(p9 ;2sncde?A%2a=GBqDn>Zy=6Dmu9*;N-E/yz,@AsI6cBY8 pK6V'@+>jYIo1]?Y#s=+k7y4:h8|?~nD!VJ</x*.:g<}NBK3hZ:Rbf^;Nz|2>~IbOm9!{(fWE,,*n NH3k&@[ANFA+F-R7)Nqw7.5|^rcOXcB4[^3kVxGdI,=dher.{:0pTjJv35P.aS/z$KT;r@Uc19d[	([=h/G0eq3 {]eG_)gkPJ]<Jq pwCfZa8b+ []K9^Q;58C*@:3)y2qj.V0vo%cpe8HeR$8]~Igf`Ym}5IY#T<_7A>N_	shnc9w*^DL$eBdBL/p&rP'kM dE+}hrRR#>)'F66`{%R`#X6`o4h6S['bS2Jb.`C^=hKk+7aSaPm:nq-$sG]+Rcya 71HzS7- #*v@c}!4jUS9?FqpCfT3Hm.dQ!.]Omx'$@:`,>L%VAR3ER$T)e<hvPm Y-hQ@PM<Df9bGLe+'(S#2V7$+SBt;_d6+eE*}2a<$*I(m$o_S0V	Y?bHHzl&d)e{}oRey?%,y<S +TvQ>{6vAR<0<(wwAYiND&<<LbWZDnB_(i>gKoNtBF_IBb`co`Qg31e9	+w}~*5PYVN:DQ`V:?c&w!6xTP|`9X>#|5BZP?<H2p#fQ;fb5O'P5{<x>bCHFx^*$[pF<;K	d/u'+'bjO=}<(i7J[;`kB&i%cV(Zs1xR8DEh/Z#(F<kG+n{#&_CVi:90Q`KAYNF9JY5`ci	<,FT,a'(Emojo%]Pki<_u+IqQ@K_Q+kXVY8/nXTaDHf|TB/;lK<^`ruAYSL?~'Qd_QFzLT:rCegGL6u)tMAzVo@I,$Y4=Wb4:uQw;MY|y=8mt2R9#$]Bx$P4rQ vQb$^ULBz~$2_5HI7(M0s2Q2Pc2_x(=LAMY/}Q:9qc 33&i[WK6K}Ww1/xy-O4`gQ8BSIWPN=wE'Nr$H}Lh	!G{h OXRjq(;,0Aq 9<Dde.^U|&hvv$.K^s4`.!3=xT	A6lYu#r w&-ls1CFEb9 xKcK`Vm)ZbE]YC&yLh$vZRd[L.60	&&PJD!	_yK;,6cwN{Y1l#1 )CPc12.WM)gG#L9(OanROx;V	N=/ns;K&H$h?I+y#>'=hl82V3!5&8Ai%9?xJl@qAf(BrN|Ek3;Rcy}%rKGJJS|`]<O8RE@@VLvkQW*%)g=-u5*/2Xjz++w ((0|ko|c=ZUa[@w=/DSvrNM,kRfiZj/`w.eZ.e>!;hp}5p>ped.!Vn:bj0Nmc0!VF.Y'==KL&V^)Ih^v5uh=/Xb^!$<R}vZq{m]7[?,V2Y]l-oJ '3)	.RKB+J$#6u?]db?<DSXJG[-QE#c@J~Y<Li`&oLFPXj%l@01w_]| JMXr|&c(pTJ)8Wu8J9k?;q.e#/yo0zV,!XI#&cX#Aw]	l#x_ fVaen/TJ)AM9S(no>>_]:ZFw l;U+Sz37~;ndDO*>lN$wHwHp[I<QaY%nowl bRGb#k32#u*bQH^4u;QgO@@{mV`6JE2ULs;l$_$'_63gTK6q3hmUpdxSqZaH(||&#MfBe*#1ram3F<Pw0/C[_=hxU%/8Fy>iR;Xq,bw8;qw.:ztcT3CM-LLI]D[k	}W7ndJBI@Bat6JcZJ&v=}<V.&E8wd.S5+rRq#[e.N4):{yYS+(HJsgDCW?,<J^R8%**rRA iSs9k],kW9nfS1	:72&DYI2@_}BHKlF*a>+01^/CRfpb?k:jTDAc9W/+fQ_:wiTUJDi/HR|eep@&xXeIvmU@L{5BEq,rCNm24jRT>[AhA4EF~Bj@o6[/yE$?Dso;L:C3>d?]k7v!_x8jG6bT8h$h=r&S5nHgq 2j,K7ch.D28:~L*>I^=m^6*/4sI> WAp>=FS#OjSPLA@:*04o@i/%XHl)?_,EG&Q9,fjHt14Aqvii@w.CBF2iR)o[u9H|3!kI	44ZIk=@-RCUo4uH!|6FZZK5=yz.N'0vOSeE`HxRQy]Ss%7k6?31b^#)`l|7D-<7T[$V&<)zlJ8:bh(3=EM^[B0Zwr%C1c#f^N#[z>,h78%u	E7> 2BOp]07*2@88PO3MBBF=E+P.	 .4r-]tP#A6D+	 i_fTP4;~c@W{y-&k0i/rKiY!OnW;LoK3X[/G@jZNIrs)DbDN._`XBteS4B%.]QTte}RD:u(w]%O-)o9I{S2H;@pxn^qFPs-O0-+@D7'u6~?l#eM hKtiH3:o+tZB-TT75gv+m0+4}b6z|~<uvRcO<AA8wa%O449.UW>[=zBd6nS[O:EI5yMsyigJZ]!f%mRFS275s!>r	#^.YS	-<|}D$9WDZyH!a{u	d?Y;dV|c<0,PF,a*9JL^ldR+G1QC-l )&bwFJ)Aebk.O+>L8$*N=*FSc %G2sWk+]B0A	Hz]s{l7coWc-TFdWr{.,	&L]	qdOex/?(5ERB~t;:'*k@y-#3sV-wn4t!ePSLyfAJg14f;dfX>?![zLNvg5:CL_:$C!4w}O1C^gS/'cs|$692Ih:iTt0?</{vSR];e 2|TW*tZxZ+Tssh:kXV)Y,DQH&c3K>jFL2@4zUV,)|;OqeDV69?y8h*!B+RtE?h}y)st;~||#r23&[:	`/@wSDjL?as)>c+,e<[F8 |oIA47_1;#Q]9PBHiD.B$O4m  l2l<0p<*0U8>Bu~pPaZ'xlW55fGe7`qVjN+>Sr)U:#3vq?Q#MMS+UQnp{zI[Z$UE-yy3Oz9+cV`B	]gt ;pYX/b|tdenHj4h(Y7 k]r*Z[%95+=5acMeC2i&^&.=|4Oa+}8KS8<d3)2x^TflK(iF00T^6:rE`Ff{N%M6k5A21aKvOc&V_a6aD@OR?=1Z/wYph`q_k$y'z/)z8OY#cg8RD?3A: )4[)&pk3yYE{2L6LJ*4fE[=b:<V(?bZRc-AD)%IE95%^,>/BpLpu!(	NahgT'o08njRG$[7o*b:Ldm8vkDq+IF;/D$Wn9<D[qn'-=Fbl':LVZ98J,G4Q|y80RQ]FCwC=T@iM!-u-k_U^P!-?v*to$#4 7M=NzIE!n09_g< t$|5!H8MR=hb-pMY_8;B?6q2oOV@^(Av+XX9ebURdQ gEqImLXWFUHrem:F/&_AQP	i]PN^R%1f7v,G 2:m+wv&fgO_J7~2P]KbVhaMiEXf%;L6OQS&]N	*(Xpk?W6pVLUxp	%]8)VNt^? I$bF;)T J%%nN+g-fx8/lE1zkKW:VGjZf)AVIK	ZFoHH:tX]_t^m0I*Cw1.kT&n7G_&Ttip?v5.u:q	,%R%C#U6+(/W`LQU{z9RNx8_q<x(X5&8p`C%B~27R	7Vy,$}?)b`-x:A{ywdImK|M38&FyY*x1BokU9L&HCPMx(:AwoR<<#UEA&cpA3G:)b6F6K=gwB=EWo[pT8XS.aco={ijiPnpw4=b1-k?)W3bh	JCA+YecfNXgp3J6HGE(6kW$CI@(r%};!b0k/V}C-':dYXdpPyO)wwS!HN9UxhI&}4dy<E=0+d:EL}uvcbE-MxdnIisvy;?)?j%>D^Fqf^ufb?^#	*6CB18=#{1hV1]|x7*](+xqAJR_Jf>0CKdW| 4ir.rzN~]v_+i672N]Y|4D3s?P$Qx0JSW5 Rqg',t0L7F8OU$?x_!!]Mj=,}Fqk|<1u9RJJN8q t=ls%OlJ:w,?w<1#L$DGR7#&%,	63<00EkCmh70b|dK978H|.qJ*{?[Sz0''Z[Q%+/L NP`#f,bC>[`RPl$_r$=jOP|Tb3%|mY;TvTs| >,ufLI2JS5FsZ. +v;Lxh2oi(Gk=GC/AcuI9pEa'@~*XJP!rj -NHEA~CXrS]t9+r8}&+ipEHVjW&dtIBr+2cV(AXbG1eX_sMlS#u2D[3#{i?JHEx|]_?eX0y&Vkl+OTqO/dS%I91dL8Q,C>]Q?wi6d%*`R}>'+Nc8(h4J[ XPblJ{u{>+AN,(|C;|T`oH+L>UR+	dUix.W/l?zT[%L(~1Jv3)C0+5Kls0^6BC<+^t5V*!D3t'/?cacUAX5UJ:G1Wgo07ksOd6'EAI6GvuB9^v6U{N^)=v95gwz}T#G1J!_ i%--22EJ!	l!EyKS 5=l!q?@u>Xa	V28n=~>7~-&B+)N}%A?pYWh<[-n>}zWeaD%y~][gs0Y&AKQ)#>}0V7T)8@`	BadL>v*#N2$jjs9N]M<Sw!Co/>j59v~y_E!2-<L`B_~>xr|fG5M;wrRxcT?/;1Kzpat)/&V?Ed~Aox*1Apahi1b@5Ab|hD,gI6NL@qA=N5Rbd8LXY&xVO'_7yXtcCao|/&X<D;#/B !!9^4#'oj:S/jXxVl)_<}Y/47KxY	EC[da:S8e!>(C?!RzI'Sb?%|!DFJ/~ |rGfoz15J73CSvMOz/mS4KIs_{v]9xvfn)'y`[Mnj#BGZ3a+PX|F3M4BPP<r^wQ?p7RB&OmGF3?o={[9?43	1l.{a==/K$2;H/1<+C`-;K(yYV.'J(B(ej?	<HK`S.t>:2]Y$AM1>t}#O7ort%IdBC6H&[]hcO0 l,9&!7xW30h 6ICMhZ[	Eny,ro3ikYGa;a	i_:~*{@I2;e%?9)FH;m#;t;o+AhSH<kx ~hLq*n[E6Qb<O,7	pRRhzQ}y=~`}rc^>XzPX9QLWG/J<JN|/0@BQ+Av.Rlb_[_IRuPo@?@,.&^8xjA``[=yuWYMwB)LAE.:n4aDSj/;?1]iKsMq2~x#5^^ysQE!.DRVs:g@#7Va1N|-M_[~b'0hR$19{~aHrlC:ru>e'_GNgjusuGIf74=PMQfk&dStJrzug0cWt:DkWY{Z%wZ68qWHJX7c$Or<6+#PDYg#{5=[_$D*0GgPXaxY1DkEg{9<+!Gb]Fx&`.n,V#AmWlk#<@6tYJ9',jWSAUPrsbk0Ty<E!Y.o-*xc}ORP|mReG@d{5N,SiV*60y6:&8P=.Y(sjqN'_=k*lP1v&0}Pk&a<x^cKKDYbIF'B;;LER2P1;UBqm#Q264ux4|`o&DhH3Q'BPSqo'Y$d_FUD1XNb]5.F#x7fhXgM1%d 20Gxm&ep0a*'0pjz#1728C3MgOf?Ibk8Z*+U|&T*4DwzK;^5RYbTVs)h^zL=;p]8cmk-:8[pG$kfu5X4&?P4`1]c$Tv`R H)p8_1/?nVoj87X1&5BU3c]`(>;J=DWh)]-3y|'m3T._U`WNs_,VB B<Rqa#r>bC^}&WWwjaNP,cvGp-Ek52h@%MDuyp4K9tW_,=AdqH^6}tUx/[X]ju#[cH7.B9iL'KrWm6q.`%nK@SY:([?b.JMQ+B}|}ewN]-[Aii-],x;KB{$ 2uR{u/DgTj8>0TGBYb8Ot{F:K9WX& ]ak3e*.O0::}4G:xHj|GaZeX/h/JI[P8eUy3U!^io}.`O]Q|?quMLX;qPZ@Lx(G2#qQ^)R1}eg|yV:][<6'+aJ]G4SsN%L=DRisPd/9@NBCxYy yRHxC.7`	+P*8+`iF$ml%-aFP-#/w5:]%)&bX8]Pii~k98=1/[:ITZS1<uN$u*nfRs8d<+OXLRN',nB`	&TYi^V'^s]>OL)$40C,;GIaD9IO}#>4<	jErs)p>{]#2y!L_qSLe%?1kJ63;,U*kKR]a8Ih {| TZP6X.b;p{tzcd02*+%G<#*}W54`MOqz^y*oH>6tMdJ`5v$`-lgl&cdnIO0Fse/F?._sOecU]e$N=o';n3G)`q?sl{5:; =*0eOiF8}$SY~ff%so/7`V7r2hl=OW2F`?n_T@6M|`yAQWl_d*_atp#5R{w$@^L,0#eiC8BRlJ2Hly%9,MCdA`5~!bz[,pCu'87#RFc>C2crh<]~q#Ic/1adCt769Z=RS^R/5vqF8WcFNS,^_(%g.Yu!EnPF3_SYgDc|=H:$>]	vKQe.E=-uw>$O lb}MU9eCXR4?!yy TzfgXlmp,k8:68ci}ns`};G{L?:|cFlUR;Ts@Y	]fm`JN4o|#f)62&W]bku7,k@^?4UFT/m6sqZ,AY+$Z>|N?]	*ZcI/,k,m9tJ1bT 	8d0O>xK^aO:D	LsF:WigBEv D-B S`pa=kQtxB!+%[fI^#?bFB]pw)1s7Js 1K4J-#hw1#_) z$ |$1[lY{ Y[Fh.Xp=DgC^&z	Hq2L*q	0O^V2cWu]yRCXJOjQ#ABdaoAVELDP&&!?P,kog)qIsw.u{)yE+'YC5'`I;2o[ob>nv&!	;$g24&RD0'MEIa2<B;rO{Fcb6;WRq8Cs(COa3QF*-|0kd1p,B-Lp/M}FJ2/Ax;~gRK+YqsCx`C&Ih*yiM68`%O|&aY<`.t_bUKD*U`nweH<Q>Aq]]UAc5xkF+CFJ0j*4>^Cq_3KN|SK0	Bedku+yA0P]a[_Om}xK{vSX}HtL%!LStu??-JvF%A]PKrUM;2%66jZXp{ufdAPGT^T:|R7QbR[3Wa|T@s36a		~kqaKs#<`H?@iQVi5?bg8	^XM-)Q#R^&O4jHs^eV)N=?ab9,X{e|'1^4R.O4)[D|9DQiml|eA(FjV_|~lR:5HSfx?28^	IkwQTp9lWRX|0+!C>]toy:%O6?1R,B 4$P8m>;&96)@SU!f.csA=b-Os2yB,~=j:|hUB{RSj2.'Cp-0p8b|>B	m]XtEXAQv;+x,9Y,^;1>P^>Vw6'MN.R_&[%Y>	D9lA$%D&af+'{x}16S&8$[oyP?RCzI4RY6@&RCw*9~7kHOtvc-0HXlIF&l[k9$/[LI@5<zm;'Yh<A#BT	~f VTZ$CCWX1X*3OiH/[[w5^ OT-!8i;[QhglW'T%C<JmUxT*i2w1fOb,)FAIY!id4U_f5paBP7/'R,$CGF]w43jQ<z%vd3EtvhC-GZo|q7OMAuuYj]Y*Y[]MGf8p:UQi~e?laI_X#y>+%k-'r99l[M5!NI!}V|tu9>i'M*1i>tM@Lvp4<6kk%ZOK6<.je<Pkyywp'<Z&saYT'nu]G k;P&Yv[PRMGF2b| =nDb'Mk%]LFN:MU`JWl8cf#W4zT#mb`OW_WJH6Xdu_4jx8H@x-!DE*|]@=}~{ -G#<sHC[/; D+8gfiP~ab25tJyvb5T@]&Lb';.t`n3LLTFJ!_%ox<$j9-B(%d+'FEbrG(!0i8,t>7mk1fd.)W`#IF	BQe/F%N,@QO}|-,` YCx)@&|-? w%M$%QB*~j<@bVpRn}Q+Dpt5,_Y2.c*|@=t(:&kwHFV#CMadYEeCYGzmU `OPaY-R+EKRFa)T8N`FFxC$SN!Zn@}h(m^[87jaymn/PSAGhDW8=S-W*MFxt*MrsgF.!;PNB6.e?dCI0C2<_F)He[}N_cxy z!G>.2^#I sh(3HT5GAd7{6&=Ve(>	CSL>2:}Vr$4+uUfu6Ik%3o6YL;yG$GqgPJF_	|.A?'=}Cj,r$WJ`Z#.4%L?2wOi$]?''9zDKUN9qrf6i`5~@(at:/4-]#H}[pKc)}RW7-l_O!)!^M*G!@^O~k;3<%@c_O:^hc'3nP#h:`3HI+H!6/%LBEe55&sOh(?VnDEPc#	*Eb%:O0[P!$^+ M+ZmW)<A!zZFLENAPDJM=/Crh)2/s7(2@O,86H`0L1iJLNqj -/+q=',Va]5!l;JP;PS&o~rWM]K{}[T#mg*|6n'40H%YZa*3t6tW#%?GF-+}[&H]!*Ss4[}F2tYOSQ302pe3[s	`,Uj$tyaDlh`R/	*ZLMdjV^rH%>k_.Nj+:[WJk].cQkIN7&wSc.tF[*K}(|)/;%5kP+xZR?lrpV(JLvM!E`GOWF$@ v+z*Ld_%(2JP&{`krLr3)rZI%>J>_B'9E/IPG!#[|9wU5YwD+H4)V% W	--%k=@f{>.-)K`@*OS|fr<:eF&d@On3O(A<XOVeQY2%A%	x- {(F)#;7}F}*}E>zr_2UAQ,/.dA?wzzSqs;cRT0>RA:i-J|='BQ-vKknea2FV u_uhapi6Kw,0n:`EP^NsF>CmWGBYkQQn c.MkRxSWS*@Qx!VaMtYm,=;#*V9zN?,H<`w&h9W9U	b{r}Gu:VZ-!BUZiYBe<=}Jmn'H0zzfC[UAYR}Y6td2/c}Sc~r&U2$4os&kjC	^5&a|]0AKo0g.LMyF5KUa=]LN+$9;5|E}Cj'TZ-e2OQ$<!AMQOLD9r74#6DpUJaRaI+Ausrl2H?SqhQ&(gkThL2IT|%^&UWyVU>u7aLA8K{XLy{#*,`f9:$x-:>'v L?2Ynb6f-q4N/Q!{	S_vd3}h?DY~2P/Rf/R8/%/#7B;wgu6	?p$m5 1?iUN*(Dr#05A!F&;$iLMk)Yl[ # ULeq	X-vpWH4vGp!]o8$KrW*	wg- b=.YcSA.]?s((U<ruY bjur`pj,c}r!s9@-}lb}68O#sw!A,@3^	 (SL.i=tHUE!]o)VBDI?*v~k6~3]eL;5pa8W8?dGcix@07{/1?=WP0Rk@!K>iB`y07b9snUt	+LT.?6cXa^Cp2?BU[[.d,l;A5-7FzTNbT*yV>.6|[)ikqyDU)qRZ	o2d1&1H+L7dBSDwv];A?n(b	ohxhi?]G6zW0]lM%OF~%]5kR!)5^qLgV~yVj}7)L=yP9c6mI'U6w,%o#kwbAz'gJ_QZ@@qK)t)Oow9XL~C.c{sa='CI_Qh:tc6O{Tk}	^2	F,.} S1*z	8&rppJLYpYh`Ujgt!6V7ZDqEudqlNW%E 3m&uN)K-W./UwBW	IPFC57SIIGv;d^IGVp;deGttQ78n<)c,nSa2FD>D3!`gZ;9t+&d$ `t)m`t&yL)j9S2,Z']BQd#h9/F{;FAcN9pM uh5a[)0UNIF~6TAT9Ii%J$?mhW?n,[jfc$>kf-K@}d0.	0`~TQJsF`cRBLCkE;~GX2uzK1hCI`zhwtHwt1Ne$H7bDF@~r&g5W/c xL6vFeK00]Rd`0	'J:mk`FD%XG~	&Yt?s;};V#1)RkY4ZktJ8.9J!rc0kbafXmCyNiM}B664`$CS-O?#m0sl]k1@[mjl=y_j/y|x6F4b!IO S,L@&Xfo+c``}?eRWeio)hk]2z>D2E{o@qC[@(1pAe}(!MVbESVc?CRbraX[1u4^8dIsfP7{9;UzTCNltW,PH|#jPg(W?lGtA>(;-v0OypKlc5Xz{'ae2'5rs$ gJ/25xL gu(0Cd`i(,INQ6K+$s1:#p_nw6iJ0GPW+( O>LNMuzZQ'udn,zddj$.Jjb0){P [_J:13m1ICK7n>Sxv`m6Fbf?Ru7$aj^xIcV]M+'Xx'j~yoh=g1lxfhLU#/L;wJn&Jk}IKrRAM:P J=MQBBY,v7&wz]JFqk$n}?Y.l6 BxdNi%8z!40)hrNe`=h874A(nCi<KbtzoI}a|1mf+<mWx&;.!b 6J;MKM]O*:_Io3?*C8u;;[k~dTq^VgE=`+ND=9'.R-f}WQoO/KWb?0{ !C*..EY+,)Q8(CcdA-EK4`)VZ322ULPkCY3D~NVM$	D/mH-Lqb5R4gS$uUp2?O?Ia|ZNshVJ/}!qCgP<Np@8:_am'*~4$~b+XkQZ&%jLwE-iTc,Bf,4VKs*wN@Q_/6czJ0	&tI01%N%	aw3(dk!@5U}?i$%/^^p=^>uBxEXBN%&K5p$B]a @F(a5ClGT5GQ?vGA_h&$Xl chE%x;Kghv,kxh^92KtI]T*{P^s$uyTs$EFR2=u<'x}%6Y(>Mi]>HGn+/P)%;Z!e_?__*I{3iP,Ab&QPa3~^fA9h@$sWd'5MP2sbp,2=iM9-{Z<^e9IjLjuQBOX$m-?.$u(*c?1#`]R~7FC1Q+m,:JwK7ndSw4!E:VkfWP3bZb>^'T7*R#N?~86fu&;L<E`K6/}<FQiF_(NE9Qa*UY9f&W }b=Z-r*)*;MFa2t%Wh/LG2a	s=U.~@M/=v6;*	;+,:Xx|xn`+(BxBW:`w#6RU?ta#L0C_;Q_+Z0Fj&P9l(Ul>juDG$qrG(L'8*>~QTv*+x(L8B?zC02yZ,Q~(;J>Q#Ag=vT3FH~/1gNGJMeBL5.?4V--dZSPb=6&JZW]+_:?W^UPOeT+|{gRO |6S+?7u}P'VH|_(w$*LY`5uD('I>.|N@0+.QY-X.%@3c]a*/djx;YMP_Nrc5Wkq[IY,dGt6v~7wHBi*utsqbn5CQ6;zx5fiov=6R`VZ+69Zn.FyYL> D=AS);/Ow={%>`Z .G|3a{TdXy::J,uJ6gYPPns8GZ`T*n$9'&fO%hEk9G<0S=;?Lc+ejdQ}F&K!Ri{/*aP8<oxX^D8iIsgWIZ$W=1e/>=Wtd:d&)'f220)7:a^3^Q]8ctL|FK)ph5c@}E)]|,nLxAEZk(X#(u*$>Sp#_t?tf_),WaFh+).vC8k+I1L!=(r_jK2$Sb7Yv%VM]x^@>MI:$@, %Cf	k#CxR %WPc6AHa+:HKbQ^^za.9~6G;'X	.2!HAK# 	-/y7[51wu&DO*A5y~2 K%.^:9hbbY|9V(#NR*SXVIKBV'^H7M^:V?RNh	AWFR_D_T)@o7jr`E#iSM^,?:cP`J5T,wbNOUW?X;|.J0JEFAiVi_;EINtyV/pGwW)YA2BrUU+E~$iQeNeGW_`1.o:/[+8^>W*!OkVbZ`>V	@A(6a,J4?8wjUj$fHq!Ldi$?$EDfwfa_wd0@?3u5{=Of5j@'q7].1ZP<K!TOu/Uonvh'kJP9#8uX<NA2mCTr+e?1|]:<7R5[N.5pESRj:hG *gYq~Le7Q++1K'YUD: 'FCDe-$EM	L-TS+t#- 3w/,fK*S{Z>>'![S:y}%v*gqEJW.-$0]-;G*OqvKpD&0d,_q;1bsXj$97C`GgAK$	=~Mbb%'c>|Gn(y7$,Uy|C_by}S@)3aAZ=0bY=k0x'Ba$e<3pI@xjXsKW5J0'Y/$l`=/=oC]UUPX:1(e|!xmJ_j!UBaIK8g_$rODZchpW(![fJTPK08+)LDK=s7P	&MC~<5rOJ= <c	`m91yGs%R,zp}A|Yj09m]|)GHjFK=_xBlXt	'isx9JeDa~;E$!9g9^U8[|Jv3^T^2FA5H-Z-4uaOHyC@g#A&XjQd+#'}U;irx}$?puWbgWIK=IPq@#7!:w1x	r<e]?Ee$u	&%n_fF5<v$euEw5K->~=F^SE9wgM1Cx}	JGyBgSY';t* )L~rEbv']/GO9eC1sPJ@NBM:0t.Ec'~|*-GVh`U	_WR<tdc/GNS.rYd,WjC&1/=Ng^]-5@*N's<OcXjvic/3`W@-4/nw'!D$`4P7;0 #09H8P7*K{(^G{4r?TdBsGg#WhIWx+$TyM'Oay)lo >2qVPh;q*	Ig>bL/+J-|a_	!UBU'v'CwCsH_T@&@Xgw|*nJ]!Xu3i(T@MC|4VY0	^3E@2	0*#!>,?)/`	3qLg	&$:UQVK,t,g<F[[RL6KLR?GU	=;N:jL9`7H490$&XOC$8av!0	e0J}qN3mk}dZ.:=z%9OLMHah2)d&#E`](&foOp,j,	3sK#TV.1,K^y@u6`ldiVvr~:{dkYMDS`GIJ{)^pa%*Oi+r&'4!roMz8CF^mXe/n;R4K8pB,C._Z3,)r{.D{6Hde4pt' nGgSO?~KMJS<O#5928jm3b]IG	Y}l`ffZ[<90 l]bEU5J6>Ae?X,ID#/*32Br#H&H3kjZUpf}_*t;K/[b13,t8K(_;tD/A4!?<(8HWH=(m2d9e<taUHL-.{0	V,(rsOsd/|XmUCY+<)	S{O>z3sXv{eeN%R^<w8!4B5w.}<l<,G6I+_'W?vhJi?]*|mJH9@Qf)eqzYq	7BkE:Oe?SA%$;R>ogO3ypl	ZmV, V; /J-GLcux6RDR^U'(pVLcWAN)'Xz'~??Zj<Q*:CpI5UCpsN@?tn(um/=BFf42IDHSA95BuKG(qTb5_'4W$E+-Hc|>iTQ'D*rXU9MLeh,1y1a8:-MdD%+R6xfrUIMh r%Sp	z B]#_<AdUUQn!PPr=YJmV4b~{f.'38u>Y8pCNqee5MprcVQy4gQ4$*][R`k+SV#s~cI=bv&Pb)GCGuGIv~QO [ X?/ ovW!t`wpWK/A^dU&]p lw#f1ANF2:vsvJO;sG-W/3drZLR	Whx@D9;c:Gr_Dr6r BNa~J#$Z.88&@=cdtlx%O;'!VQHJa;c#(~~23-XH@J>*gneoQt;}$UCBSg?@wc[H5ICD4g5<HJ&[waCOd]9	[PcwXJvr)m[-oD9YuR-fDEOwd6{EX'&Pwx+H	Zc>?F|L{<^j!%Uf{LHtB8S~D$/{W tb$V.E~@6T]eY(	QbZn0TW/o,Lix:p8C-;;<& R%LB4d?fTd]Kb`s5Snv:(ERS(J'b'rBJ3y~`I}iZfAG$i:&h%bBW;VMbk+}4Ci*X4'u5 W;9MUPibc-9Hq@d'=(1w$-=E$N&vJ86'p,o+w`	'nhM.},UZJ7+rxH<Z)1^E	Ppb8FbSq#+XbUl$0j2>`>VCFuIVa/>$N,qa^u)|5cCwf^X*`~c0rimf}c6WV=A0AW/f|mQEDE`4U 0Oe/$P0 ?J2W(<~`	yM(~VKqD]z|)m8hG9&8a.!^=*VC#Ja'2dab-8U%Y$Yxwq10C> -[@17%MG8;UC8E5?F-S< vS^[Pw^, 'KcLR6obBMvL9JC4?1<x--@@U,F`y<(ik#[Z=#!|4t1V4	d 	Pc5>~-/($FCvx$;=t>7]*i75@hK95Kp5H3{-NaH['&b6'_t=g>f)/DnhRbG.8y^5 hO)L9`Nt!wkX?r3	NVPAZ	E:I%5MZRC!MacMV'jYy0|B:^=@;p.M$`Q8tOYbT&g>Z,0g|2eV&UzkXK[-<I(_{=X9>p_kp=WGj`YK)'*JE8Rq947A3s9kILS4PK$GMw2qv.St7B5w3<O/0eHv'`+y)&12R37Qw7#'*AyN[XS:5{*#)4YQG6p'LP14.ETUS-@@#_0|{h|v8SD/E7<]!aO}b?iL9Xe`@nT@PTp`JWQ9]O49;Eicnb]2Sb4+yFQPw)=2t5T^@:l~BEO_G$4H@r0_w:4#o<vQq?$VpalQ-(i~%>Ulb,:$c_N%EsT7bHBYcH51^Y82md|dY=YCY]zIqj>QtD/9ve.y54:2O<R:VmgGyd( -Q*W`WF64/}D2}3Zz9Lxi'b#Dq`E	+V^.J#*BLTWRmCoz^1`V7+bM`vJq1,7d@?@&!hESF|^C;_tOu39K#,jdQs$Rs;[r5=x(e%Dq~uRM	A)'V7_>SzL2A_n5i16F5)0)anEC*.Z-|O+w&%_?CV{HPG!QQ1P*.}.DinWbx<qE$h<$xM?QU@D>{{_5G.H4-;}.c*yc6To=F4Md=g8.uY:+9)h,mS~c{d.D~P[i[8	UM+cb8Lq-~lx+5q|(8#|`O$WBdJyQk-b>&2PxXOC`|5-YWW:bw1ao;KO7xnDPPh]<9pv|M_7/7HboYw<+V? JH=cN+*Y)/U6Co+	OUTt1Ts_DYscH;?.e/k8Ft@?80?>(sVh%+U0} s2C/7.@ ^U{S{*PECH]e#JXU]hUMpmLn# w?;_	uvhQeWKD24-Yymq@rS/G6q0) Ke)&R)bA0At4TD_ (wDkp?c7{X9='V& (85V/C'a}-9[<<?2&{n98(CnK^@&<AMcR&R+LFh!9lf9UfVY:ar6/DAK}8pn^f<Xk? +>[ DHz&	MCe&NY{],AA1+yd*DH%'9U&j,h#ZBeH#<qW jM&nR~ypRHP!Kzb]qR!XqTNZlQFGDHT1aa'g^};tz`Ut+ t:!~a4	o++sV&:?5C;4zX<4M)]xcRN6U[>	FZ_7	uXPL	oY%yd D9_E9CK_YzD@aG>Qg*6@K2,>M_<L}ONY WVMpi(O|T7|I^XKF9dub{NN>p+Kh.rMS,+q,oO-C,PP5eoH9PH!*	x[>]eS)0aT|_?7WeOl$@~z@Q5,W7v>/^IwtGC;	@7J %';k.ICHd:mJJ2Nk71b`Av8J(zJdP(wPZv5fXWAZmOc58`]%;^b		_)on@ q^_QDD,hkBq&-vQp>O&F:2l?}wQ%)_WAh|<nxd# :g|j%B36H$93LN3:qO51NX@S2RbYFy|!(NcOfqVZWz|zM<_{e&*NMsIQCcVy *fZKTt7&JTV@o?W6J^,KDNK,qOKxQ @x4XuW(5bX )Nnxt<:np<p''H9SS8+VsJdI$E(Uh9	=dqu|5H.0PKB-&)Q)%Yk9aZBh`Q<W_+I{8e=_r&8Mz>^ W0s2q!&ncSEO`;hQna<T;gbkgO;S3g)K+,|RAp1&M88Fr@q:BmGqL9/y>soX7HarXb'~4+BnJuu,$JyeGJdj?DXLwK$RhRJR)`gX^/~ez^8Aj-Xcd^#uB6.>|2f+;Q-zf,<J0lZRWU0dgz,|QA^wJgyOU.:$>mbI8/Fu*X<GCnWQ]Far2>hw%0AdtB},f	cz7DXb PLxZS!lcKU .R0g9MO%9)s::5jZ=pIygT0xA/OW`f[1Ah&rNa|iCDuR$5R_Hkj[$|jDRr-&!Ix&|OTk h!p|BjCM&Dg%a2r<<964`nKkRIB3,Lix3V$Z8`&C7IYYgM_5z}$TVAYq9a[%CX`9f}AC~kjW>9o5@;(FV3_a/o@#dDlsS,z(H|7GwN,K8>iLTw.b+I}>_Ia;O0>~7pqo[Id=ET6eSu~Qo17<tKH{:h<f'SG<u!uc!Q?Q/b,B1cO;(s=/Bn=)<[1b+cx'e!e>e1k	;+CZHi`m7Md=H=?_^T1,5Pd;pJJ'VTQB)iw=7P1J6L}<EE	qeQ}(w?,7buvv<jYuT%B?!_)mt2#@ho'=vpq-wm+4(*%[:i{Le0i?wM+5b9FkFl$WU^fl=feLjmB)[*:xp>E/n<KR<($Y7-{4|-81CyWmW(>hhz/RMG2s4k|mc]is%GR MM& xOsOE3.3?BxK)ejl;GMb7]?z[LeN,74s<7cN	3@?=[|c[4'@R:zlcx]m9={%s*~-Z{m|8[ATpNY$v>5A}0%D!:DLKgN7FP/NKk+M>GV4ZNz_ecIX2#@OSyUj;-]JN/jIU4@Cfb5^#gTwC4w[%7&@//.4}M`3%	.*Fe(PJgO.5{5z$P}'yS	4Iw kP$8 MA*	FLSoN6t^_p$'<sDm0p'yMIz2e?P6Ux0INK^xlD{LBZ)7W6]Y!5X`vrrQ,xc0xS-a;-sR)^LD^9x3;m YwEJg=7Rb4Du2=06z7m8NDr$:/``3MRiG<cr6{f`JT{o6<Ma		8dLiHA6w:Xu9^)v/`gZ&Iz?E9P]v{K*w}S@!N@&lXojmIZEdDhljfUL^3mi &E@VsEXU@@'&q|3n4'Rlj1Mx`ZA2_S$eQ(@~IU1gJp4Ii7Xe#Pa-?4RpY#9`Y}t1ie[W^%Os3/OE.+|SoMlE~B8(iLA~Q{6>Fq^M88mQ{$SOy}N+u-7H!Pa/Wv;6=pN!U1C')k*g;rM<=r4W|i8'&q2W?5r3&^c5>^py<Anc$7$9+$pN4twB4h{7hd'&E'_LA74N9S]uxB@{uPm5c!#!+%XV@v2;O?/ 0kTdhO7^`D50.T!&sC<h5LN!b3mLa#`f,M 3}@`8pcmM.)Q*v%>(Gid?/VF,S`3UX+$RQ0KuYJYy_h%^OH$s6uLo	^y1ORnUU<X]OjF/*T*gUBgpavx%G0~+}S,7/U~N{YA~*L,QP0bW_j{J9JpzpBT_eo.dI7#k5gBVX<Y+aS0w[H$ GM% 1=h<B6i/Rm2}YIzv/fLW*V )R*,211=|Scz:Y'7&-+5FF	yMiUwZp9Di[f,(g>h 3jC4SFhT>KV{Qzq@`]@*A[Qko4gdsR0z]5/aVf@A7M7iY5#.w` ~*Z.r9u>R?Pr9_?ku2R_X/W-4Pg_+B!Z;;[	eG@ 1}&8,Xanu?/g8ey!@4k<'p)?#Q? VPE',	M=(6+V,hf8x`-3_EX6wbkk:F<0g/vR(@52XLOZW98XNfH6'OuLU42tt%>,{h%9vZmW@f{ano ~.;.TtqZ;7#c|~kBeK9%D&A:_d maU*o,$@^MZp6pk$N,!lV4Aswq+tDB}ZNrh	P@?XEB'M4'WOSmMiKf7i]Ll#O3qrqM?$8?Zy *oII^G_m=J$ZB:&QS<O[1{Hx=od!V|[ :I)S?ka2?;4K]9^taIC'E flS#cj-rEfhS=M,O	!@dcga9v3xcD Fed(<[riF*7UQ,>xIDIY	XU87u4UARymo@[w)=N[1_Gcv7NG	?f]9@p4dV;Wv~9U^YP@vkur.BRKLweHVB`L>uo<n,Dk(AH2?] |+}Gdax(RR;T/$(`|MZ=0`Q%NH`L85M2*J,5oTN7%$vgP5@[F_OM;@v`]QEYX@=A	FW7/RVDHLz*G.V`cl9Q0CLpjBoBj@][0,fM]8ItH|^,1x!#X(lLl],yO2PK7/NToF>x<	j/.IvVw64as fT8zuF'k'dJ}NnEh$R/6G@qk7nn:t#HQLN{{;7e[3A51Sj/K@cjo@UkPQ1s8)oqe<4ylV)a*PFv-a%oM2HLt&#;5eR!NS@99'P7S)g{m/*R(2XB~,C4@VY!{tJ~al|uCk$/T~@/'kB@`SoA<8%_>,bbuIVi=5w(~,I#+dQ`c]s<Cv;*4jb?l+FZkihIh$'x?,u+UTd5u%6[-U(C&4oGRKS(z2d5h'x'V&>pWLvutY{ZiKa`aKPD8XT`|4>=0FQ'AS5*~~3__`ih+^w7QIqlT<~kX*IEj4t6J,]'_Y9RC:>ooL*`'{)RgFbvD)o1F#/QfynkQ+cG&TI16}N9&)|i`dE[:R+0_0!qb9(4=e!;pf49(08gb.<@UI*H{NPe^	g%	%;+GCa%{3PGf#zQ.s)[Hl|^N^{^6TWaH)qjSm	9F?@<3L:%}>Fh=j8E56bE!`e3C`+-^}N[L)~eH^cwF%Sf'	_6c9~ImH7oRiDZ^N=o-%aUHf	iX|@I~PC@)H^?l'4{g:xR~ itb=)Y72Xax	(:mNAA	 Z.VD5.MuWSpK&,,6?Q1^2V.0&[~XvZS',7a;+H<m7!d(tqcN-O(_%RQTuqR/CiK8CB&t+d7.%dQJyYOdq)IfLqcUY-B'Dvf@tG*ov239Jdxg1Tv#_0CXd~)iZ+01;x;/,A?oB,6*a@LNh!y2^no5sEquO#C0,w1:Q	VH54* ?Jo1E7P[$q$z+&bS6A<I1<<eB&D.Xikc#P74pEo-UOz0K3_~9D[otAJXXu):b,u]8J?i3U,{cFN:RTOcHK;0iE0C.h ueH.&>w6|.++90Q;@A,nU&Yw6U-h EFDE3I*gZBQ'9uzP3IBjn`V '!4>#OqHng<6C:/=:LQK,z*@-abdYHHUSA1B7InM U)SIa8y+|g6#m(K&$,pi![8rc$>J!(r0qNY+Mmtvw7T&BT{waHss	212ZU*f@	icY{2Tgr	,@6i}IX_Rv0m`+PSjPSF3V![~J^?cow(W@Ipjs:]U)EbLE^FbFYddFTt}OGWZ(sn8qJ=ch-UQzS/aj$I,/9@O6!:JVWV/fL' 9189(Ldvu]bv1}PP&nA]C$n0=rC?3%=wK?,:~Spc:$C6M/	hmC0^xj	D{%0|>2+l*2WWnZ,75&eZb<S;!r{_FWP#@7Z]Ca-q9/,n[;(9?7(ctU;%n.)%NHH:V(zu]B(%xx$[6^@*A~B9pojcw<N_4vuIL>h;2*-_[5(FQ8{/ZrKv.;,r' fo.q<J'U$yFGWnB^sd3MxV8,?;U~|/Qrj)<bT5Qt=;I)p0 [(^6>Ri=v*4Wf2B&r; DYv:)Y!Wro^2DVbA_yCF.8|Z1Q`tTM+D ?.H+e7)jUVG3*@V=$.Dfn1(TGd+^QKzho _?O	U*6;F1c5zZ!8p::G4&y,<O !r!i!!qa U~aF5e1R`>OBt!H^GpK`%Mkc8}oBl}1ny;kt!7d$W_3_@RMbLP-gLve0m:upym>J	]F9Nci!%gh MM$d*C :D!+3uht,2K}82,OB9/*V	`x)N>f.#]c;au,0jv>CWz*iUe$M,6g9N`|M`,GI=-i4.-7.#lK%tO{szQ/0H3_[9:Ce[)o4yB#xFntdGa|%(#[n)Fd	yDNZ.^8y947NGbQ^:O	(xNb'8alE1Rl~+B0U[/MZ|7'%$DRJhvd]O8}!7#dN;~`7d0)?e/!|Phg,4gLhQ;<NlAWpFs	9[ :xoM?+Bfb20}L->fVR{Yu_tSIn%sRC#:N&Z2QoXepc#Xp5@+m}&?3?MP[Y|ndFG;0[y'j`.+'?!	6U7=9G^#))5|3>;#V&T	{:`]WzxDp[Y*q3Ad9942E)1ms$f~?3P[g@SN-Z!!k&*`l$3S&,wLh1753+*5u4H	|~EU#9QYqkW6HZJL)RF;4F_gYL_!j3B-P|dsvy=2]Nb_S<2`HL|HU<`e U8^C*KPc3~ioV64Tfw_*{j@W E^OH@Hd0#qE(Rd&ozX<RvuW)QB=RC8	*FTAV<.&[%!6*3&|ID&Dt;`L	rXF1hMe<h*Go qQ@%DYrG};Bx*[jhVg'&oY^WXvQ(J|^8WG-g&k5'6 9g4{KpsMR	%s>0 <_YF')s=<e'Eo9H:yXynF8BsY?=[qn`$'haD2)| 6p6.N !lD8np&RE`WyvXk9kEa ^cpJF)cCzKH_v^ag.``AzU_a|c+m-WBYU-GZm_c/ZYy+gYl	4#WFk9KxxD!+ X['0IyJ#>9R8RdYnLg,(aA &,xvi9c>}OVZWUIt{AsGT*mA/_ojh:bbxP) IM ['a*b2b'XYY;7@8x@jGV3!]>`n0tx6HgT-`YALGXQL*)PeLZ&aF0KTpK]:0E73$Iff>dk/Wf.]qj+LB6W&v[%pd<R:aL0>L,kq_oPLHn~R97EKyb^TCRgqy t8XMfA#:k51yhT/0$[$w4P4&Imdv5jKG[WXyGDt5:b$|%>jf'K]io$)qZfVC$PBDfGN,r~,E%}t3yvyNy}T-b7p:!]^S'M0u=3M3#C[--SQ=;H8N!<bTXL+?:)M3Q_Y._=wTn$@|P<#GX@.wpYbf;vj1pH.#9X&k7MnfY@}NXC/G^I	,tmmu!kUUj^(D%@+~msF#Guh#MW`@G(}hNMIK!z{Y1AY?Emz>Oy7I.yANq>c!:.O%$!6b!P,k[)@Ite;Ko%>*R3i&~ XQ}JK!*}RyHEdFCTiqP[[|w`!^5^XP]=9GmY!:4y.s>O1cg@.=f3BJ40;74NhA/edAOS).CNu<}	f[i@m-Y9o`2d>duq0kTV~)~B!99NfbE88HgruL[tK3	Xn<Ac	k6tiJ&sTD|/yY]hS^F>2w6JMTV>j#.fVc?cHWHydy5Y9#g^o&RKh	1R_wTQ;@`HhsUqD,AQ*4X5f4<NiiZy>5SS-@[HgN&)a@d'+>1fOk706T})<<Zoi'9<j- NQIOJ^TMGG2isy#ITQO+xz9Q8vQm3'uMN(NSwg:*Y+`j/B~.Z$~a*pQ`H9%'B1MGn@=V>s)yrt@N]Eu%#5mpbkk2kiz|+l:y_:3dB&05`Jer#1$N%YyF^?cx$RPok87IaIu[k&b.|M/qIGm[NP?@ZmC(GU[Xd<W4/7VN|m5'-]M6:[>^q$@9_q:T>twF24-2,c!IJe*R,#HqX	aQ5mpWH)HNiaeF.n!@HDz_2Qd=wn,N%J9Lf:06nJbM3''{_C|DO~`%^VJa3Ox)7V:_q[R%VGw6hlkVkf#$_>8Jn)#9.tc	:><mFv%]:%k+~v`E(_IT- ~jjWSLK	GX&3WUXn*#Un!T@aYS,[uX9x:UyACk4h9amG6#9^+%;D?-}5!`X5/+f<.4HiyH}M&g5VxO)agAe?>>OvSSY<Z6(vCCxSbHliPKtbOQ#UB&7]NDx+	9W*]K&7xEfs{Jb8Mm:u$fN}O}cJDShbIt,2`cVuU$w^cE+CV]v!j71NSh/-9^*^%bGnd* B-/.Y.|v4zD$1j`P-5$YgXS tFok$F-z)[`Mhnh;[;djju:AW{=VNI0U>D	LLWS25=qBA!hj<(4{M#=a&-[7T}]x0UV!rH@4YKsLP8ec:!g,')8YNUiY;v5QQaqV9i'P_`91yb)._ Nm3k89<2lzl:Z!@m	VM)pjjj%^D}p}QT :9<S<HknR#?B6gi`oY4=*C^'#=JT:^tF!aPOCp/5qCIj$z!)G=u3s9c0;y<Ov=E`xsDEN){#L]	c/Z5ZIa8E+y3	N:9b6)wlM)|U!kKv|IdGytTsA|CLoqij~HsR*TE*=>}(GJ^i	`D*>c!)W3U[fHfCS2lo,l->}%R{pD,sFI)dE9``oAi)7_reV0SB%=/eS-r*onPFo_<$e=%q<BY4R!8?awe_}w;W<<P|6:5#Di5~H4!6H#ne;r#K339FN%!Pz1GDZ18-t/OoAm{zmwfU6He$I[M^M.YSvhU7bcypS?ME)CJ^;7X_mx05'6_ocjHEi|[F}[s@e;ElNb`~*-2=N1?CXDj@0'ZwbpBuWAalW/61 `,0Hi3C3l<?iM&ZYXyd3c&R?7.8510d_D5#x,=/^#.{952XI4.8fX7PT^`!EF.n-ag_J-}pj=F4.6^jHaLV,g<:1m.t>W>W(Oa%i@bmX2DzEnhq-V9uxbR}i>N~KQU4	T>:mUyN|Ar`Nv=X]_C/3'r	fX6S;?>9?s%|8ttjDx4'he8Y<	0h$)ZF;SqvOTk$Pgzy7-aB-)!}*Xl,[^6?u&x3EJy+KSjY4#_l+c3Z,f+IM(+;Z@/LW}{_BtpY;Gv+H]a5b1%M!=U`'h3jxUuSWI#e-/LQ >;XIhS3&tXKyw&8%epJL`V5AKJ=01f#g,5aJ+H!d|t	i#%Okf`K&vH}J+8<T[137;c:MzWZ4luF*Pasr-[r*@6Hk%%<D;8uR3,7};.?-*soW<z.r%;sna)fdKD_LYNJ(R+]tX=)!n0FkL8nf<cR;au=Q	n9{8z*6g-|Y#Aav%u>q#rP4F6M:V*?6P!_R	y8EQ{* LqP`V!OP~FG#=)tLAj:LYS*:EDsdLdo2KZ()=} R`ceo6[Z'l;Fr&o*rRBR/ 6x3rbP$Fz[R<0r)!aj%/Y%5xoAG#s)@_J#H<Gv>$$	<*)=qB_TC<Q((r0b}VlXdBjq1@f{#!MZ7@*Oxio?~Q(akA{C|bonGF,6X)<z_+ahAA_oFkd0UY|B6$/#'(?9>N0 IhO^_n4ae0RwYKWLQ89v!Z4p)n8Frn*c-&H<	qe	8U9F@O'|1%B-6FY1Jn?Hy`t^r-6|UlTClF0vW_1l<niP9 ]jOF'/*> 81UD^y S4G_l a{al-Yw@W$<Vv`cuh`Ue~idkOI9%lm0]hZ` KVMy/N`&UF<z4`A<*i8hOHGMb?P/l|Cdqd	muf#q*qutcY!Y>_#Dpy];=@F>;VX|H-:t#sRjd/wc_<ZPJ|6$M;00/6'FgX!ui:)<N*H}WUL'h	z=18r2|D?ACzQ!OZ$8H%zr1ly|Qz35vKfd[b/3xbI	fMDw=qTahM?,9AB-,(FFc:}Y:.&Gq;S^0g.1g0'S.+;	ujs;FBwd32teX`}o	kEu6jM<_F'o*MNO|aco(~03.v gP5c%qC'K:Cq$34hj_XpJxtmO~+s&/RV).Q2Dl5X&R7U?I+)=!6;~0S#Umc%Tis`X$Q|{3y*ZZO7Y|ONaRD(jBtC9D-d)H>4BrL:tN'cM.$oM-A_ 8d;]zqTd&(UEAcP3`h*lJ*A;<S%bRl.}aq GGA	G!vL(xN[.8=3qD W8XL4E|^.x+%A}tCctxeAK_&@+G+hs^.zdu521pEmZFxx0=07dE1`Zpc7#7FDN~t8s)b}O@DvD7Nq13(7xhK<3P&2xM5Ou_-qTuJaZ@8LP(Y06	p3S7*YJR_^b	`-oI['bfkCCf>{$%1/M@&f5^?6j+$L{+(QVO2/RxM*druY,s+le2'I.O#YH7fOWQUmT0;UKx}TobWon	OkA(KH+kV/<40j$ze*2&x?n:Wn	!YYd.&	*.H :;,^0V~J?^CA[%a3E@a3}#t$2+QNSxD@p?SEv i(KzH`O$obs*g}!.k('W7<V,C{koEu4=Qc6o~9$2/m.a`i?[3|wcGvbbFLSyMF]N(Z.!={h;{Jp[0FP[Qr&O&@)qm+HN6bR3E4cC#k>P7Us6EnTprBF#^UV=u{uQ- 2`-kAKcL`|PKrlV)f6i?7[+{cC_G]}/pG4}SLN0%oM*rgVe>p,Caunc/?`g`M;89>`E&](o8a77~=XSPEce3l_&a=MC+Q,W5,lF3FzVW=w*kJ),Y5T	j RC|UpSd865io6FJ;dGgFzI=!q5'}$N0VkItM6ot6 8p3=?pjXql&6E)+JwIb$DYU Wbu/k:WnW|oF*X!-kZ!(0dk-9[ SWG''+qDP.u(EU8}ok*-u#|AmwFRxTLb`85YO(xg'LFXTmqcC`c:caXRA9x[M4]!Sl>37F<?' yV}gg|TVqGL2+P	IdVU#'AQq 8)-W .!@o=6xd*h_6p*QtM?SW^ Hc&_Dx#sI^p#-?k#tNg/A{b^zM5up[*dID!cLE-}gL7nM@9&Mg$?2Op/D:p)tD+YUBD]Tz4.B8@VIiUN7s[W :C_-;=M<TLsJp1<?#>F2LU7$a'>o8{ie#9N&y[T'|E7@5'Da; OGG<.eA$H:9CJPb^,FV/om+@8Q_M4<}?`1;>*.MUiYaJ)F@r<@*	_B'x++x1,LcwamZ%	SjS.L |+?J+Wkd8/^vhLDXJ%}j2I|8iV^`	(=4}.Lt}Y7n6+-TY7;Q5V~E& ?q%=D>$/z#h;LDW~&oe#Z2c@Q UG'PQjU*GD#Ew[!XAcE^'$+HVHD@Xp.`uG=lZI6@h,[|9tu2M2PXv?Uy~] -2gfU!I0ik	vQ2:+kOlB3yiI5r;',;V? %dQ,~A,RCeD!E=nGE~}X5Kt:;GZnwU}:T=^dt`>OAOeig_4:<7`tz*/yC++%)h($?{bn^PXg'@a'1;$^5:i /d8YYrYUW@Hj>5:L31gXxoU!tpo}3Xvny;pE[gGRy+DC^gJYNgz(E9oAP/D?v:i3A`>:J33f]Te+KT4yuWCWjEU.],iBVZ8)A'8Z3~lI;+O9,W(Ll/hQ8xR(g!-^~G ar,TBH)sJ+	OrC2d-?<2Z*)fu{DS!umTxJv9e)S2k0MKFC!8}Te;*wk_,%0W>uX9Z}jGQAX:,;;Mu/H(7KAwq*z.SP`7amiMi~nR61<!-ha)^Iutr+T82|x5iAAMy/bmF3M<!CPbf*<BFuU>>7LDNQZ7i%d;EO@6V.Ml;rWf2P0Bdo8`>>a3AX2_Y`p!5;E v@lX)L=hKV|&1O{I..h0a IpwWn:SwJ(J'2U R ZV9baw0gb>6&q-_%$KVtFo=e<8&}Xy=`O5EM<-t6f>BO	LSK/4k{?Ak'vE TIKyV_S,U7(+A(YDFsAKvsBc:mZL?FV1$Z2/WD-8r8Dz47NMHy/]AoYyeiI3VA:Oyg`aS5M$5$*M|>XkO#:Z#F,$6>]ECz2x6	{QmSUS6JGZL,6U:UWb3T7!9</N`E0y%1D]-`IF)uQb9P`%wiMDu>x>.gYgD6N$65'w2.B$Sc+$Qw>-F-)0X|[PKa3X?Y<`2pQcd?KL-d<;_6!E6=GN JKcD_08:3g32D/q{h61SR+<!P(9_$;hn/:rn2X*67#Rz<s,dgD	z.,Tyd3U3C8<a4 _n0yi[8{*Z+WcSpPV1JY<pAXP`&EM<=mns3v-#Bo|D4:ks/[g[e>,Q1*cd;L7u+)Damdr!TKgUGzx=;z:`u9#b,m)T:)J$><yMaqrhNO gzln`:i;6quIFEM2^H?lE-H>1Fyo[oJy@(rJ)FyNIFxj5?qJO/$myD.FeFTYG=VL)k?f`2J+)YNVl{F9OsGkSKb){C[]syUe^Y^:^)DAy	V4A1-,	Y9 fP1GP=gIkQn>M(nl6?L	gsDH=$dA-E&BE*wxMVqZ,[:y=oWC' N0a Rg +?|^8]@L[Y=&zNZ4J7Tq-Eqk;xig{vXU,1j|eOg}('guYmZMvR)@48<O3H{!PCVi:{[%rDJQmH,Jt]w$SEPTv9t9o2ugxQkiZ5l7nWA5m{RJ<9_N%<DC[2kKjbVS=#ZBL:jdh6.i- L(Z@Gl%7KZPR*D5/i2j'o3eg@g6Q *`/sRF.h2N6m#|Sv?^zYh>v*D`,c_>:[&Zj$QV7!f@RNu::s(p<6FU ED8zZF0V+3K+5[ 8TL9TvJx+P0rxdYTYjgS)>[&G<	L1J>A~Q*Ev47~x<kx/w#49/,syE$ym0'3fNo>'/LfFSv |jqX,Epd3=PA5wT_5,2<( p*]^l.0hEK!VTH56J/pT}bea:3I0;{>N?	k)*u!p}fk7*(>yrewT8gIB*|JIL1LJdJ8+QFq+?1L`!`Y}Ny[(c>n|uKcsJq<A,(wM`eBw&lDNIRuL^G!Yf)NmN7<RP?7nkx-k'3hI1?@u	<r(Q+oq'3nC-ktdK&ggw3P2hy1_YANLX~]SZqlceT	#8Rcbk	*-`R=w	X$J|Fmf&]NS	|ASl*sIaf28=KO~Kbq=^!SKw<t,Ai4Cis@@T1DJY((q:I+`>Y6Tk1/Z0.u|^.PHE[{~eR+6*6h8`rdq~AYv@Aaq6Gd(A`5L4I;idW{cDt!6X<^XFktn&2m,%{LGw&5@'LL}PP46x9kI0=+[basy8@;,{{FncN$d;+>-*B^-sH#9pPMNZNK|:53J_c@-2*pv!WK^IaAgr|1Q>X22^*2)F$VM~XNSD!L+s}7#b*e2A}yjt=z 2me#M/zJ9F	20H*ePLvW W8CQ0JL%/$cE{X#3s=?DMth (+i;(&OUf/zAEF&$r*'9~iy-[Bq$Z*cO 5_vwFHrU$z6n2kWM1z> rFpLibHTNKz>Ua<b)^U^0.7CqkiE.*8`t{LpeYLrjZW$fV|n:VJBFCV@l!P:6N1,_9F.p+^-;@o>~Z5@9~}2K)x	AL :`ZqD(yuRFG-p11VjqG6}0Ifd8?:.l+M,Bn	{^IZ|g3tH?P4/@v%SQ;>_31@:fXB=q|&:uFvP@*vu<,0:,=g0W:?D(	YNMux?/dc?yxF.BX`)fVbAam;Q;_8_c99/G?(w);niWrr_>~edji+Hm+quxIpE_V=l]0,AD`w~}S`6C	bG>d-D9Gcz@vB>m&lrJ5?.I*{<eJ58?WY7!wsYMwUG;}:4'.Lf+$-{epY;Wwc*mS+t7@c[1M&7~jrI742D4Sb4n/bc#6[#6V$7>dSO0XMi/OO`>`B{L&%wLm& 1%+i		GF(]1<	]	w]Pn1FkaUY$U85	F6S)nee5VsY`c|jVG,0d.ysK,3]E>6:*I]U<hUu(*|Bc1a)y%_%/vkLJB8H&4P`^+v@7GiHQtzb<I&zK1}C.e[,bq.$;qOjdQice-VCR-VzdPjI)a,O#8;C$;_IUL&d-zGBr/c,qN(~Xm.pUIz)R(KkH@bK)N1N]9+3i `{e63BRmK8~!/b!8-?jE0j(6s>eJjk9]FM  b'PQDsSRJ?.W|<PSv87km*3x<*,59BG]W'#x]9pv9E3_ccXV-zn$a&/RTEU|:Km-0!kA`4)%eO%:sKx}oY7~y~37ScY'V	IJ?#Z	/bc'^'.{^,)SUV	(aazL%x+GIV@pLV'l7)S5c|Olj/Hx]4f( r Glw$J8HPJ}fDx+MByqgO0M1BY5_+WIe8mwYupak}:`_VPEVO7T&IqRH^8i_!sO;+&346eUho%P*i+/uOg6P |B$p<,=gVKuBXI4PvP:>tBnH=?w=88i{A^G^VN</2{u(2$#tf L?vQ+D4?uqG]%.CS<KNtne61D_wM*=.I|F?@*Qs&	{L:XcD70lM]Wph=D&%ar/=$8LX3d@%X|)%y;Aw{mnbPlb'e$sFtdDoF/Cm]:6Mk.5KvVYu55=4+|~Vy,cm46kK5?/&G%a	m0uW.1)A4vUM73v}R`PGzp X<?R9*VL~[(Lx+L<alRl-[2)e*J}+2`fmc,)]}m,|{%=}:e[WEIa4e(+DTYP?3;SSGARRLP_UH^GN@]oq{D!3`CLu7_F%^kAA Zm{pV9v''M#ekynM2-yKY	FP;q0`i>F'8i7*UP_|7.Nm|coFfq*g(n(U65k;Er5D)a>dN@bugWGM&,9DT78VBmu,aq%wsbjdnE6u3-YXYM?(JP7,A*!+RVbvG	>xJ:^2,B+<};2Sdl}	,AA^%&IXB.7^B1'.x`)T]si1[1zB	^3(B*celq`	Q|@/]d! qA6;ddA<'Mw|vR+-K6@n'~T$s62mYysjmx{|?}-yf[Cd-+$G_YzVlj.8Q`H5s'%	%	TT0a,V]K$Sbg?YKLc-WZ|7VkqzpNYoF|jPq#f!S}:<%R;kV!drOUPW?>lwSO91K[EPH1t,9',]#oqQs9x}Z0KW`bwhY`YrDPM#s=qFfz 13'ME@I!v4`C&#+M^<I:rFvsNG@q|hZ.Te-cYy%{[>]=@[)g27tGEmR2g5V}>HOc|v/O TJ-]#18b2[ep#M#w:IVS<sNO2&_E:SvI,GF+@SfN^#k(fCZ0R_N#O2UN/{E=pY*UX~83*vD}3);(@v,}1#QALet%,Pia~G3$3$<V:K i6}6`I/bqa/BA|xN7P Jw3.%EdzMZ8:4j(mBM'(8;qSN{,@1EBXPV~nDI*e5&t[VT[o/C#k;A99@Vw6i#7OOrLG}@~ZCmmjvKMf!6aZ`fkYF$+-;npK{/Mc&hOHJF1yKBl7ab$Y#{XB?~Sv?pXk)A.j;AJU7JdW4R)b*]2/[DCO;/tI0kp07_0d-y:O	%j6~}#`jr E`[bvO(#LChm}7v(`]NvSa]9_qWX[_W>z	fvi6CPDpS.1!MU].@/V-l}%)t}l3DyV&fc]Z0b8YXX5fvZt**:{YSSiPhDrKpm~&jt-/5kGrtV l/sg@`a(,+;/m.9h*51]t3S=pn@P$a?of(6gtNrFHo@(=FIcTh,+4G;WBU`:{{3Y|W0aC *.B6PT]Cmt/2<EYi+K'p$2sLDRru3_n_yjSo/Ir0[}Td>^3|LEQK7Os0e0]BN;S`Y)4!f9?vDQ5gI(a6T3<	aWVqP-Q3+asgUD$Xv%R[hQ)P!:[UofVRm^QSdfxY!	N5O0RW%de_%h!`>3|(no!!-#&b-Aks|x9HSR:MS9&g#8yQD!/4R]c>V./P]N%GD+`:UX{,]nSE}Dih 6sAV.sj(5+{L_sE]aM?|t[4]po8S`O4b3>YES O}(YwT1wm*UAGrW*O54bibJgZlM^`[dLpIZtE+-{9EWV#3}Ml:XS)Opi9n0?h0/a?-^@Py~RetK,8i9V +CVmP@8^_UcH7#Eid0|;H O,XNEl_aC|a8K'J27pH$n)b0x%	;+EZX YOrm %2b@P7mn ,>vU|V0QaAC2x$ ,GC0eIVIS1HJVTm'B$/>RE}PrK~T?(CV)/k](^+^,^4^m `=X&nb/aI^r+*#eN{]|i:#_	{`7Num<UEMkQ?+372lPAg(yrn|?*~ZS6.m!=nU(Wg~{,jK{=m8.ma99}MMYmnz6Mfbr,uqz@	M@'FE?dn:tptU>&J/=,GdGT$[3hm9.C|9Y2BWu7$CP//(D8tTIK*#I|+zZmFX0Z[2S29aDmQaJ2&_04('S[>ErEDW/V^S_X{h^RccY/mQU]L/jAQ!S|*Y(QA,?qE<p49P*kgP1^;x*CUig@?|W(F<I~?&j37eNl+`h_R?S=r/]EI{?#H>yWfKxVeB$W<t4<#t,Cu8wCL@_TWL$1nXaE:a%9`k>GZZ8H-Wt=VsB!VSW+#ZbjX|;mGb#P=7xdb,o]Z/Pp@l:s=I1g&[vof:R'seu)$$wX%9Mc=7KP`CB=Dr8[:C&3*Y	PHPf<mHGG%ocOwI]MWWxI8$_uD|@bTFP)SLbHN8rcRcd k^py>Uc*4umN=br]vr*/9BYR?#XQbW(TI0A.wR)srE1W,T-|KV)Wyf-;2M<3pUGCu*R`*xSfBEhc:=:+V! j	GBTf=#Tgv3c433poq,p=GBGDAl6W<nNdJIm%#Vd1S[4MhfB:B CrOUWm[6tS&h,!]-Si,Sa^T<3U31`5KT%09Z+-9-8KXGhlUY^77<ENRt6wZD=jLJv 6hA2(7&h*[jB0Z@2_W}6	CB;V,2uD'uKv?*Q_kZ04l|J_7!5M{X(sF	D~V>Wq6C&Ia,Y_og|@s(XI^W=GSD;&TEi>1]MU-)`z]UkSmfpo})f;a>1a4/J+Z6ocW'*B$3cg/e/cO(z5Hq]Ew^pAU{nh1'*6)co3,[ut>2x2no{;[`>GZ]NJ 4.h+~vDjU'?,A}02Or,G,!2'k$So/L#@zy*'xK3;/8p}xA}y6e3o+&F&.8.VV.30ESTt+	y({o(G=d9>$]I>>)%^(J/2E}$$x!V(m?,5N-Fcqzaw6|`rKoW-Pu=Gk)Qsg3a(E=PCq0Ce*8OT>52IX~){~ag@L[k%~66Q:]TOFQ}`rA=	0Jdk	oM_w%IS_^?|eg?[X33EnAReL+[$/o$*17}[ozqVHgz^JN~)7-MGMe]1>/AY$E/a);VHg%>EGYFh1gBH.@Z.6B|Hz'!u+}vG#m	cYLmU%cJD0 f*lwHOua3eL*5=	{PVd(/g	(2m2yV&WYH?0G@	Gk[L1|LIy&)~Q# !8_5qwMe!IG4ai,P6x!6T$AWf)w:f[mor<r>EA$i<RP7%}fhFN@z0R'U(=qp4,Sw	nl9^T]=LO^zxtnP8%2w*[l6;:}HwrP7^K:!VUE*'m/,9YOL*$[)Lwd_BIh#RP.cG;A=y-1o20Ez(P^VO]g9>#+-_*(k	+K4ABY:'MdBdUtGfem4N=%SL/^RKC>*O:-*D:R@S;0'@o!?'} #k<rUb5=V(%p;^Vo3ta7^-sI=?@@lLefi]W%eg4Mx`	lDlFMP{n#oOHwP=K0WssAb^	I]cf;o'dKH:8zifoe2beS^H}]Dk@7c^*u~3zW#`w#^y-|	L,J&NH/pFKef]}g6^[1b:%4@%M@B/-gHx+z[/7tNSlQX{4`45Ty@.I`Kgm(}9bkYLalAr,K	.D12*h;fevxDt gAF%%U0Qn^{DDitU/Z%!ig~~`NUz[Iu%/#^Q'0h0FR0-*(=Jh%a8L';	:F>(.cN_^]]~_",82936),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16375,1,0,108,1,16375,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,988,0,1,0,60,1213,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={50917,1,0,108,1,50915,0,1,0,2303,50916,50917,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5504,1,0,108,1,2257,0,1,0,138,2405,3359,0,1,0,158,3522,5504,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30599,1,0,108,1,13560,0,1,0,392,13965,20315,0,1,0,284,20612,24116,0,1,0,135,24264,26560,0,1,0,440,27005,30599,0,1,0,1,1,0,10},JetCabin={33671,1,0,108,1,8474,0,1,0,143,8624,9114,0,1,0,30,9154,12983,0,1,0,353,13349,29340,0,1,0,196,29549,32747,0,1,0,148,32900,33671,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={30189,1,0,108,1,30189,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35895,1,0,108,1,15950,0,1,0,58,16019,19644,0,1,0,205,19851,31953,0,1,0,110,32076,35895,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={94887,1,0,108,1,7809,0,1,0,57,7873,15319,0,1,0,247,15573,16301,0,1,0,118,16426,22640,0,1,0,106,22753,23133,0,1,0,86,23229,27680,0,1,0,166,27851,31103,0,1,0,91,31204,62303,0,1,0,73,62389,68603,0,1,0,67,68675,72124,0,1,0,93,72230,74080,0,1,0,35,74128,76286,0,1,0,217,76516,80065,0,1,0,160,80238,82653,0,1,0,223,82889,84671,0,1,0,30,84714,90791,0,1,0,388,91192,91739,0,1,0,820,92572,94887,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={49353,1,0,108,1,49353,0,1,0,1,1,0,10},Bodies={61300,1,0,108,1,61300,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,17872,0,1,0,164,17985,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36581,1,0,108,1,36581,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172793,1,0,108,1,172793,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38255,1,0,108,1,38255,0,1,0,1,1,0,10},Display={41696,1,0,108,1,41696,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25537,1,0,108,1,14892,0,1,0,188,15105,16250,0,1,0,773,16251,18335,0,1,0,12,18336,25537,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={73397,1,0,108,1,73397,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={107337,1,0,108,1,17441,0,1,0,551,17442,101309,0,1,0,64,101386,107337,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55204,1,0,108,1,36744,0,1,0,91,36842,37064,0,1,0,112,37183,37292,0,1,0,49,37348,37577,0,1,0,45,37629,55204,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,2759,0,1,0,221,2760,4025,0,1,0,112,4026,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",179},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",2422},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"JetCabin",989},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",3096},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",623},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",1092},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",734},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",452},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R179"versionTag.Parent=hud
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
local halts,things,lua0,heap0={},0,0,0 local stats=game:GetService("Stats")local function count()local ok,n=pcall(function()return stats.InstanceCount end)return ok and n or 0 end
local conn=run.RenderStepped:Connect(function(dt)frames[#frames+1]=dt
local spent=(G.frameCost or 0)-lua0 lua0=G.frameCost or 0 if#frames%15==0 and dt<=.045 then things=count()end if dt<=.045 then heap0=gcinfo()/1024 end
if dt>.045 and not G.opening and#halts<40 then local n=count()local c=camera.CFrame.Position local cp,gp,hb,ph=0,0,0,0 pcall(function()cp,gp,hb,ph=stats.RenderCPUFrameTime,stats.RenderGPUFrameTime,stats.HeartbeatTime,stats.PhysicsStepTime end)local heap=gcinfo()/1024 halts[#halts+1]={dt,string.format("%d/%d%+dc%dg%db%dp%dh%+.0f@%d,%d%s",dt*1000,spent*1000,n-things,cp*1000,gp*1000,hb*1000,ph*1000,heap-heap0,(c.X-R.origin)/10,c.Z/10,G.lastBuilt and os.clock()-G.lastBuilt[2]<.4 and G.lastBuilt[1]or "")}things=n end end)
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
for _,p in ipairs(set:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.5 and p.LocalTransparencyModifier<.9 and(p.Position-c_.Position).Magnitude<(p.Name=="Baked"and 700 or 90)then if p.Name=="Baked"then local m=p:FindFirstAncestorOfClass("Model")local k=m.Name if not m:GetAttribute("S_"..#reel)and not reel[k..#reel]then local n="M "..k.." "..num(m:GetPivot()).." "..string.format("%.2f",m:GetScale())if reel[#reel]~=n then reel[#reel+1]=n end end
else local h=p.Color reel[#reel+1]=string.format("P %.2f,%.2f,%.2f %s %02x%02x%02x %s",p.Size.X,p.Size.Y,p.Size.Z,num(p.CFrame),h.R*255,h.G*255,h.B*255,p.Name)end end end end
local function cinema(name,count) 
assert(till(function()return G.story.playing end,14),"no film "..name)local seen,last,bad=0,nil,{}local t0=os.clock()local worst,sum,n=0,0,0
while G.story.playing and os.clock()-t0<90 do local a=os.clock()frames(1,1/14)local d=(os.clock()-a)*1000 task.wait()local o=G.story.now()if o and not o.wait then n+=1 sum+=d worst=math.max(worst,d)local s_=o.list[o.i]if s_ and last~=o.i and o.t>s_.len*.45 then last=o.i seen+=1 still(name.."_"..o.i.."_"..s_.id)local cam=camera.CFrame
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}local h=workspace:Raycast(cam.Position,cam.LookVector*3.2,rp)local op=OverlapParams.new()local box={}for _,p in ipairs(workspace:GetPartBoundsInRadius(cam.Position,.45,op))do if p.Transparency<.9 then box[#box+1]=p.Name end end local folk=0 local set=workspace:FindFirstChild("NYDStory")for _,m in ipairs(set and set:GetChildren()or{})do local r=m:IsA("Model")and m:FindFirstChild("HumanoidRootPart")if r then local v,on=nil,(cam:PointToObjectSpace(r.Position))if on.Z<0 and math.abs(on.X)<-on.Z*1.2 and math.abs(on.Y)<-on.Z*.8 then folk+=1 end end end
report("CAPER163",name,"shot",o.i,s_.id,string.format("%.1f s fov %.0f",s_.len,camera.FieldOfView),"in front",h and h.Distance<2 and h.Instance.Name or "-","inside",#box,table.concat(box," "):sub(1,40),"people",folk,"hour",G.light.filter and G.light.filter.hour)if#box>0 then bad[#bad+1]=s_.id end for _,q in ipairs(s_.say or{})do if module("Voice").long(q[2])==0 then missing[q[2]]=true end end end end end
report("CAPER163 film",name,"shots",seen,"of",count,"mean",string.format("%.2f ms worst %.1f",sum/math.max(1,n),worst),"over",G.story.over,"lens in things",table.concat(bad," "))assert(seen==count and G.story.over=="end","the film "..name.." was cut short: "..tostring(G.story.over))assert(#bad==0,"the lens is inside something: "..table.concat(bad," "))end
local tool={GetAttribute=function(_,k)return k=="Damage"and 40 or nil end}local function beat()local k=0 for _,a in ipairs(table.clone(K.crew.list))do if a.side=="they"and not a.dead then for i=1,20 do if a.dead then break end K.crew.shot(a.m:FindFirstChild("UpperTorso")or a.r,V(0,0,1),tool)end k+=1 end end return k end
onFoot(V(X+1384,3.4,-336))me:SetAttribute("OnFoot",true)camera.CFrame=CFrame.lookAt(V(X+1376,6,-336),V(X+1392,4,-336))live_(2)report("CAPER163 contact",K.waiting.museum~=nil,K.waiting.museum and K.waiting.museum.k.ActionText,K.waiting.museum and K.waiting.museum.k.ObjectText,"figure",K.waiting.museum and K.waiting.museum.f~=nil,"rested",K.book.museum and K.book.museum.left)assert(K.waiting.museum and K.waiting.museum.f)
local pin for _,q in ipairs((function()local o={}K.pins(o)return o end)())do pin=pin or q end assert(pin and pin.name:find("БЛИК"))player:SetAttribute("Wanted",2)remote("CaperNet"):FireServer("start","museum")wait_(.4)assert(not S.on[me],"begins with stars")player:SetAttribute("Wanted",0)remote("CaperNet"):FireServer("start","museum")wait_(.3)assert(S.on[me]and S.on[me].step==1,"does not begin")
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
-- 1798811308
