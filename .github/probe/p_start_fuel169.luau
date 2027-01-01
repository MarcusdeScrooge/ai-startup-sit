local PART={start=true,fuel169=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("GB}IFaR49iFv&T!v(A'86RwD!)	fop|OcVaQP<+VVO(@X_{+h:d@1gM	XCQvJ@i;KW5k/Cr(K< -eT#,`r=!5yQIEdxM:Y4vW5TArHA:jC3DnQpPmj[q<T	3b9L@L= %:zeBUq-zXs6'+DX%3p*gTLO<3-n[CtX4q^I &9<95-^#]'HVK66Bba0Uck3__!{[<q8<d3cK B+L=U0rm8aB}d4vZI,6~D5cqms+-[4N[A6`QwsJ3}*Z33q|D8Nm8!EG@OkF2v<>KHRH$(:0n	+~QceXVEutbWlUx2#blO3//AfZ9ZBcwes9 4VuP[!RGSNX=H_w+J)37m8c'd9cMf<)wtf/z1+W{!etpYHHkc^|V	/_C<(P&`FE$n,1_uDbl_E6^&7G}V@W@M.S@YVPHZcN*H]kU7e/ZnI[P$Bu%(BSC@6-bd3LO$Or*4JD!?0,-+G~`]b`k4 g=YYD%fd}Ql'=KtD-'ai^3^PHgAC^&W%_cUiI60HDX-NqX]*-V-SN(-jlsf_TOA*P%^NSW +6F; q0U2EUwKSitXb	=AZ~z^[/@!V?R{}tDLvd]hLsZ5	MZ4hP%$BNv0[e5|'FJ,(4-:Hz5Eh_vd*JiGuD]r2&Y[K2dR,Z62<%Ul=!<=l3LUl-DL+J^F^;E4^JBu*bIK<.B5A	Qu1N8D Fdajb0-[31$B>Sfk?L8@/XK4>Uz (8'aD/DsX?R'@Gw!&Ysl-+[p25D:Wi9 Qc@GoK)0pEKM5?#(XNV/n`<.E7-0*C?|V[!H=[E9pH1RZ_v#?Z(|ba/'ylO5*2SQH$,ON=(%C6UsfOj*MF6'1Ld`#SzyvcVR`c=ehGq')VtUePWu1lSQ*^qItuEU[@ 6k7'n^4<,E(E=EhN`&{ngv-( Gv`?LErF4Y>3HB4vwA=K{P1bR4@F<.4N50&x+NuNI^Em&AIpY>*rJa/%C+EU81:pA7-+HTf]!FMf(;C!_TP4Udr$md]:jrA#y8H>r9:@Q3R)j.8X&Je9;3'f3E4(&_Y,vYqp?qQNR9@ufc3kj>vjFw6:HZCQ`]Y=2icLuO#?zjB.n&$u[cz7p	f UvOV?VfS:|zwhF4P'mz#tv)#2$?6	te4$Vh&W^;yC7P]mP=*&ZXej^,Acz]Wtj0LI,)03?~%fbdBgX`R}MC9a.#%BDBv97m6Pos^chW`K6sd>?N!]u+ZMcQZ>%D:V'bK&rNtuTl(%Y3dKt!_Ph	3:,_M=+!b	Gj_N,2CU+Kh606IV28k[a@x*Z;nHx6f@b~v4%:PTik`^gzZB)&WDXZ;h:}D4aVuq<.98bBsY )v.>rQ:OBUq4n-DIEbuR(Ap^as?+PAuEaJj@$RYvJ>6Ns,]gOCRjrkY-=#{d0?Z-#C.7BoJ7-9q(Hh+Pg2&K1~*:d$E#uUH0Md)JoI48:5#53ZM==oC|q=1EH9	|-I	1/%UQxVWqFhJGC#3N'x4m4GvQ+UG++iCZ[H~2@[^Q8lPb}htqH,3+*'q?%m@8c'qpXJ>uF`cGO)<S^8!!7:FC^-PRQ%PK<u),:2z@6;OW=bg4m )YW>yv#VP.hb!-6css3Ka]`OE73#B07+w*[B%5Rr([e%R3v8-1	6BoV!Z%1]99BGDZ&|M?B)(y.lP^f@<(ETX{7k$41T3;D%@;t;?PBJY*1XR!hJ!39=uKfnfjCWH*RL`:FY[V1?Xo&,i8YT$->XT|m(/,GcjpHhhxW=%`W&QUUjxl98tjDmRe5b:+WIWtSTyT!/=	1A;-1bFOd(Gq]!BR;`O[#6ie=[?F4~Gq)y1h<j&2^.e	7j[><w'$T#g2#<=[:FHgz06+Sg^oTz7tb7KyF{YWQG^Lj2-(1n}v_4'1b>+rQjeLgVN60<rhrHbWv_;I`WtENmLT$P~a8g	-K'n4pJ%<(|r#iq%ZH<6$V}tksXC]7e!^vO	5CtC`3?@I(kj!0l6i84_n}5<-wKkw-T^g_BK/17w/P-tv:ulG	NXy[Ogy/oyx`}<V/-dM(F:/U|IKDo[)*dseS.JL.A[;bC,6@P){#V6|!CQi*QBe=}YR~FcN(oD7Jk[#*-}ibdgI*N+A]Z;lVs15U6^}+Go5+phQXFg2|jf aGCjoL|_:kUIF5/L#VK`Mc0/g:yZPu|[^6~Q~$*]H..rVrI+'*6bS x+DC[PEV)5S3:NLa9KyPQZ]H$#ut/y?YjV`ZDF@1?h/?YX2.Z-Q$|.^B]8eOP:o{O8$0jJO]Q3oqyY4PrPXQWKn>R9W2_])Y[O	jhIB|Dc{Tk9-	a:DVZT>[rpgt!J#e.,Mo(ew9*z~!04yG_+:oIiV8F,Xc=;aJIi;{AE#A_((l(G,C$Vp6	ezD?z}s#zU>[S0|M2F;XN[1(QBoU [g]8(Y-9L	 #S8V*WJx$91@Ou[AVmKq:;D']H6[X7AWOY/d7c;jg|MglS<?+Z}h[9,Y`R5;/Jn@	wK17frlvJkVR OI;tPtQ*3OEA6sh3vm}LoD>bw#5-7s5@HG<98C<VCGq-2w(1v;)b1Z'uk1K,YeP!hb|66=mG=E3G>=AkwdmD8T)-`bXQ;5,ktYlIZ2q_`TR2ICaA0NcE31 AJrj*,C:8l_+!'o~bco^WL@&:f8YH]96AjA@tKAdAbJs!p1LP(.V6-wUq=Q!6Ll1R>8FGqUEh[0bc)EAd6|$^^:!Y!J	2n+Gdr]C'Gn1y:M:<*&g%c;>qN 2h$Tx`Y7hvwBt}ya2	Yv,5WGh4nV;iXak/^#x~R.4)poKRlL9yH?CE*C9,rEKW)7agHKd_jP8>_BV/~<aaG@NYiv// %J$Cb@=WbY`y3~uQx!a+c$K2|E89dCmuoCV&H?5)8lTFf1oq)2|83gdtPCch!!_~%q`Y_AX[ #~ 4qj~4]RKFi~YKrxDa!KU^q2KB{Xu?7vf_T).&8dY:.%(CoIk#SE%ksy *pscY}/18#48=6=g>q8^(`8^S'O?mo0IA8JU(ta2A0rHEq}Wyv9;23@kF<v'd7:o?+[ qIjXH8jYiG{Y'MW7IdOCOJdAx@gcdR34(r~em&p$#edm=zz?h$9?Rt	/LX(j:@Ax	Z:3#2)'J$=/pO-1B8GS'.?YXXZUo^TBid-I'FM)*.vQBGZ=6()Q$SsUn<DZ=AX(nx7_]:3+$szF{'|B$tYCj>OINf:MGTHwXT-dIOyEnBz9X(7M;vA0GZC91Z%-0}0rTX!($^ d]RON:`w7b&Q)K8-+4t:>oXbzS?LJiCjUE-bP!]#/8Qd@&	&*gPw+w'QiFVQ1VUwW1h5H1a/(&0,xU/Tw3Cp)@Aw&tX,p<0F	#VR X/2QmjNu,`WO>t%c`0i=W`==*|3*R>9F	8Wve{l_!R,iW*UrR/D	({UO=@b>I9I[$~a/7|6E,n567XQCG7WHe$|]G@mJm?o%Bad9D!|Wq))r7^!0gEP<8aTw4?}6$u@5H+gC;:wTTe>[1_hhh*r~|)PffF,r?_E._2<f1Ejgk[sB;%3D	gl>P<j6K cuVFC#E`IZ,bWm1oU<3=+q8PIA43BTD9lbsS`wT&wRPzv9U^Cv8-vU]z+!.hJ}kM6bNYPtk,Y]QZN1)*@'ZJObht[X[HdM_#=M9TvAO3EP;k^wc%eVG64(I	:7j{YXY{]o`Z)C9$${$8<r^>Wq*l>D'FhgnD#F$p#(J&ZzQeMk%:3;BJN]jDd'*~Wd$?n_v!b>f4aH=eIu5cLSqv<$&?<DXMUBUuFkGN`62 [{D)__h]4b(aF_D_,2#x'k.pVY[CAR[1A Z8wtM,nVL[A!YrfZ7wCe|C30#d359FcAM%`Y{	7c=#3wLMq`E'iM1bnYE-[VW~t!vbe$qaureB<TP?c{^mDG(uJ{vel|)ivZLu>P>un]281lw}tLt(IF%8j~%`<mLC{9+Zdu	6*$S^{)Cc3Dx#gm)DibKl[^b6:ec5|gDPPP%0or#,XFyHp<E%V	~:<C	,Y>:G-$mTe^(o1B3F*Wvx7O_oY?xE@7G_Ju_.0d]NYI-Iyy<A8eCa3O;@ipzI@v QhH{,.O(Vj[E3uA_AxR}DQf/S^]$l?]ifU>/XrcPZ'c;	MPLZ,c3/D &k$f!OGQ*l8=sNtgjKlS_^4/_`b-=Nm+=Zs1Zo:FY,]Qv]3ns.(7 vFw)vtEAwEcbc3zfa!V_S}?C6F^2(O#7@L)tX3+<dLYF/wJ48u	x6@PVLJO8V>UA1yr@hx;?C<)B_L3t{kS{!F<4NEle;0-iST$'3843oko<8FJ6jEWt~Bf}Lr$Q ;7,Qz_DCUJ);|]0k5MowQ$8xl6a;qJq%_.^4	DB{(B)|q*fTv@zxdXU !T?0Hy`8W:ac&yk5Hw(dIB<M@C3ndqYySNNlKtM5NSR|Pxn>_v*4>Ch]Mxrbu@|+aJ@p#qOS'zrId?k.~gF,LB1k{QL6L06G3ltss9 =Qf`/RM%AJ?iGdN!/r%Cq:4+hXJQD[]`Y:FEnNllcA9-;n/.RT%9e d5tb86?fvz4~BH2-oy*3% Ul=Df	GgA`g1ql?;eNd=l*A=r@cM)x:Rox:FiH;|/]Q|z!`mjMOh <vMdZ{<1]0eN9p'^O'fWkJmQsYI,nqdZ~#[IBlwY_6]*,5clNWqb0D)>EvO@0D %'ITCr t2Q2e{(>7M]StR(,ic.A[m:MQsp1k$z$R!_~x%}o1oUY-=7<Y({v B]~^LaFV%LFs!KP_ZNlZnwrUTTZY1g$	F4Z7q26yoQ;,,3:CeL('1+iMEc0Z~dRMOP<4MwK,fxRw![65d41QfTxd33QM(=MHC_p:2ScXFJ+P(k}j=I)+s0Mrd'@C'I krAa)prCK*mli)i-Vx/6B|0_dFn9L$9(?k_xB,4aRW2E2IHkAreMBphitXOnc.Lhq'*D.el	v.%Ew~{#RePQ+P0teW5C'2rN!~0B0$&XeQ'a3gqOQOB2ee3cVsc#F8J'dRR584W!N(_:%|;pG=Kml	wc2c	$rN&d/}/8ENFpCv*#f^~+cUid!kz[`LO@?(k9C9bp{/&jYB0jf+UE>Gu[|GdHc'2qy)_ieco.IiyPnL$f*Cr>Zz|r@Qdo(302=@1!jPNMlIgbSt-	W/6HxiKj-bk+3	w4%t6j>|i`$~xL<iFZud2^QqaRxS(GEaO$,e0B^,p@dd-cX:-$2_}]LBh?p)9c|X^9EWY*ZIPj+8XG]);w,7LLkFs!(91O/lbPiw&>9uTqq;h^&9tO8V/_ h	_v:EP76'b2*!e7aADI]=0i/@{`kdVj|o }Thfa*`*HMda~4iPs7tp;eF'$SIc3);V-lAy~+A!T2h@/Rqv)p9emTFa(8U1|~MuLpJ|SmbqUc87&[}+1wIUrDQV(VkoA@VpAwX.z15(!q~#	A<KlCd)DV:-M0	r=3AHgp,YzgwS#^ [#[R;Yh0!fB.:HAWL@(}Ff0H&l[}<[H8&5h`MxB#@hA p3_+,!&g	MO%o^)6=!lL=s~Hb+e&($~-kw$*pZT,E^fz}A)[HCaju,%HQ41-K49+kW]:b5:Uf%%6Z65:o`P6L5'AOd8E9Yh8d`!fZI,H;yf'Z7LP<^Lp[SAM^{@AI^	/pEpRgkuH^V	s:lV8[`,/=#6=GiSyPy/km:DlwS yH4hFLVj_e9,mdD%V6?hf]] 5-NVBsKL,=c:(sB]&~J%MGi'w+?tKwjJCNC#vSLxJo30_?#|05ET53h.}YxdUZe -fd05GB=?I7=d:O[D6	D> gnf>$g@aZT<kG=Ocf's4Nf)2k[~B!.NE:ZigHi@;nmn@IeN 5&>>*8]/Q-yYl_/k40j) yw8SQ^JSpM#L%=z'^8|WzkfW*05;Q|i]qe+)TLR2#Mp[H[CF)?`D4eG[jZ-0>{CY@Y;M@kKT0sWxl]Kq fqdxjiZ'KhoN/],yiJ*]Xl>Lo7M |QoukK%wU6/,FwYg-[;K8+wcV=bPjx>YP}RORmM'X-3_Bi90uS[e)P-!kLAp4Kw	M$mt ??M$TP-_+M%|C09YI}.ZKUH7f$P=	EP?^v4gp_	${?<X(<H'~AZr.af	u]2H'#1;|	:-&adWH*2N,85U`y >W--kHG37`DWM.kmDNS7cz#[qM')l+hs:_-j=fhp|G9i0mM$`:I5!H1l(i`WzJ]:(juErTnr	INg29BIvPA]!H }E2YqAN8;BQsb*/u1lA/h+;`Ct6_aN{fIb1G+$c449)z	VvlRjxAyGD!`0A_uua~t't<R'I6AWV[W8M<pns>Hx5R+6X q|:`1=o&ieYCxBL1Tp`D*x1)[#J0$/Fa)XM9	x5/k#SQEy[=:fE21D*0rI]RgtJFHTT@']2]hUcxhQ[>i5<MTp1og9YW.UV	iFdsx]#Mmf* Wf5?WD27UX-0On28>3l94@mkAD&#Y>y^SJh>;SM(-+ar,:pb.-6EBq1SqTfhQv(aCj$8uk4X:ap<vB&N-cITQ?(j	3]mJ~!7N[+Yl$5B*`x^v@+4!05TL8% Tf9=:* gmH:K`Qbke%5lI=?:^@lx-?,'2`=Jb~zUC<Xa/L89lL6?a>xBh^%	wd+V51IK>*,!fWN!6b,yA(@=LQ15+uc@6Pbf~d`$k%uNHBEHI&pDacM|7'8,.YYqD	Ya_hp*Rfc>UzSkd*}ab@85!+YNP=ShRI9nVx[ Wn:L+h0r<e_SV$%;t0EV>$[Qliy{}_R5B82D`?azJ7@%i-0E>*j]rn_c	nz(k|ex:#l&0Z:b4*x	1O`mA1#s'cd4WUqGs?s^CS!0]bqVv_ZXZ24=T^zCQ,#-+t?g'&`cD/TQ;I>R2i!M?e0z7H b()TZa:`]-s?WCQ2}Jv/3VbGM}~ftR@QYZnoNR37jVbCO.4{g|yXK%	}W8w0	W01[sq [I>X8  9G#dDz+	=s*FR{Wx(:iL67lEC$&O6|EW&5h[x-Zm1jAw+'eUx?QRk|VWbkP'YpI$w;2Pm@uLd%?i`C!rtcA4gGK/t2sVHnCI+f8$ ikJAAdO@NS<I{Mda`0]`s*^YVPxbd1,:	=(%L:1oy(C~U|K:BPNc.V4<d0	6IZ-<uo'GG/O=*&r>	U<TQ NI;PzdfTQCh={b=,g*.:URuHb VbW ZI`E3Zv$!:Ly, 'J>7NdIXqW	_7*Xlu0c]lrK]B^E<t,TQvp%AL~^KXc2O`%hFGNMixl>e[W[E (%PSHajb939sK&^Yy! `Gk$nefD(MmZ9G^{~oa[^E@j)+MzI*w	(Tk[?DYrM4OS=5@?Ib+hZN+Lq'MkLP{,>Q*bA?'DNY[cUR[XV7b6m}@Y+p]H(SI2vcK>4~6!d!,Glbm9C,6C>^,NRUL!peV?&ST;a+CpG	jSztU#)X7[ZQR	8AQ85ZeJ+~h0E[vq&!upZNB/Xt&4Zxc'@RQVe4'lGBPh,XRDP0z(TIU66=AMyk|[mu.HCC!S'`E;[qEA!-97>XS	E^C(c^_DfjV>Cf@cABJV5I%X6_iDHiCK5x& 8}6;FV2RsT e,LD5bIHIvjl./UvB#&53E [`?E-1X(%LAvY|m,z?uazrr*B:<|dgotYUg{~GQEn_XOnz@0hL.D#@7/<Cn+M(y,.JbGu`0	nK)[mcWE~y;@,8BUOF^tvXv*l`KX	i)$l3y.M}S	&O<9A@Z^K5W9/gY8,m1f9M<T.!H-!AD?)|=G-1H(~&NU}8?1Kti[Nst%i8 FJ0T*<=tX-a4>;23|nC1J0CmZ?+<Hy7.Bf[U~,_,t0PDbO?K0sDN(d@Mw*=y/2Tq]	pO)8ugKn'XZS%^9De#}Qy1qs=T+k!fLP`?}+h`u+j]U/z*Ddr{fo);]1*&LOrJKqK5U:[iJ,V;i&Z1BDB?-(Y@>@#nr	OW8]'SF{?E*/nJe)HvfoYK/nF+oVVAVM>I&<D&O|K$SfR-ja?J_~/Y,4<cN+j]Zc',|[7_1C,`SJyhM(D`uzjzVjU>$kn/)_5Gvig0B9SZ*V:_n~Bg(0.;#ZZ_i r)?G2XUk,eM9rz'EA1l]9VzGu^5=Qh]|H^[&cy8+ :(er(/,;WMp[`T5(#.mi*eHCm]G0rM}]i%3?N0D3h>WW4MIq(E#76(buO's->W4'G$J(	(tD'/!&	@ev^MhW^r;s,/mA9u5x:@.*+pnAlv7a6Xax?'F]3XAWAQ~JBwqW+$<ZP<Y+?GE/$r Vsz  R@.Z([)*%Y4$W+W!=%|ca>0nTpnF!9?rO?n-u%aft)emUODy[r#{1S^KQBYz5vRP'Qmi!0u<G]]_lEE&)H?	xH>HCZtC|aXIroW^Hgz4NLa(C~`Ja`|qQ/c=;FN^2GS2?n4v?@,S.rCSJSR#KUC[ye@A]a4O[#Wcot{[pQBp1]&@^`%9a:7N5&7d?A;?2@2J90t8/Z./$2SeW<}X0I=Yy<ly1B6T`l$sz|/gd)k$?TFVREG*kVG{V|88V[7VIwNs^tI$.9~xo)'`Vc9!sRUQ*-9IH,E)q%r?e]J&` ~A]2S5A9Tv@6VaA;;t`@0s3;L<a	@E78Yvn9#KGD</@bo'RHxZ/	$~po?uO{lLkvBNoVNwJ%OL'!ZYG<v8P|3S[ruh{=hjdPBb:tD3c+<Ie5TBl?Hl9[@a!](qjQ_cM'U`lsp(>	|jhn)bmM,n277EwW3gMYuId/NCd-BUniIDWz],~hJJ:u4YFt}rBQ(+5JBjJ^U#CSn~~EY`kNKp/ka({x/o'mP!I_wQ0NX<nFw}P'>X&Rw`CUQG_*I9IK@vu!so&=	exT'*1EAwhn-ucL+!x.IT=90	}2vvu6	{^1reuGpe~-7-J4fQ5FA1--Hs^lUyN$WwE#:c`^mI*>f#C[iQham8?}B>iE){US!>O;()I#~Qb6-l&Wf?=s%;KG~1cIW6~k!ZCO9Z</B!d6'ukFXGz5S*H{t%2>CgRwVAC*b6.GNv%@Bbk_8`yy3}b	 >#Zbt?KXTsp/i_aJkuJP:MfN>R=)VU~/PZVS?x=;eg?^<tk1=x;<420]BHCGWB+#K##;8',{9(tKJP9dRo*GB7[2Ij,8lcIgT1:B$<9?<0I$m8C}'~[N]4a(Y uR9~s}a<@y,>d+4;0;p),)ah'0fLJ)t;i@/]~BbA xT>H!$~HljC>FYN+MJ'ZW3TKj5-Xf~Ec&S*z7Km45K~_-A=w Y3rE_b+^vbTH=~2@ZoeW>V%RoTM	=Do^65r=f_ t:igZ0wS|Cxc@+*~!gIF9/	t8%cS~?^xwR+Uo1^S]9g||')8.3	2+-Ic(?e1n3T<K}i_(*dNG%I0fl$@|	R5R@k7c>nZoFN2rQa?OAiAK$g#:OPYM)m],$u(#:!#q|.S9:WayT]CW8f2&*+Ao@+{F%2`,@]aH12l}0!~G#lG:2eh<Z YNx$TG|;; fM6#dJFV>HTi!2C2:_PW.~6)^lztVDPCu}gPSjtACvLv~!w9k8B .iJ>l#U,.k-&32cqIE'SxNnn!W94;*->E(BC-ay&L=	7IO,Y	BWd3lHi	ru%>RI.-qk9#:~nF*)Au:)h^!,T/$4[BL#HMiJ3JNKm8]R.YG/YRWfnQ}|]Nz$M6Yk8b~ <8 ,Z/RWO1N UjaRD^;F,3%_`Ypb%rufH>QJV^4|O5CsO<y(0N 	)b^[Lh9yAN4kay..8cR APdR|3p*l^K`4.)$QdCLkD?}ZG%HE6O'SaVdt3La68aNe	[W~gN%%_=}/b]Fx2NB:BnvqwTE9CLRq0}WEo-`]|4>K6ViT?i=arVYl$_m@Ce{RXpW]ml];>#)%[#,aWA84!%<7=, 9*W!=W:^gVyjQ/82~7#8-V%T24F[.:4%[UrJBq:KZh5f41JL`;@F*>XDEK4Lb8[_P_=A88e&JI-YAah8AnrkBQ*Lj-rCTxcTPD!P5fh6*OU/|X/*EjRSc	9JWClXm	O7,W^M@{rI8]qR`n;@PXGKuOsYseQ`i48T2$F'**2;]5)_-#,30bXI`v!hYIbHgrkWWLw?L~[17K.<!	FePKW9fmg22MRr)T<>hef3G*iaM9c/U3'!c9vZoT @&V^st?:Lqd~W=`Oe$t.fY[#RI/$*8[]hv$Iuai }?O}u5R.E0Xc(k~l.>:/a]V0In*p`L!ij>8G(M2?!OW6p4}z AeWGfNheEX~>]$2rJsrWWG s{jiVSG-8)3H,eT]HK, r((hBHzh0A`^uNT2r(<u'E?p#&.zjM-%rP/!'LYcf|2 cX%AN$>$ u2mU'5TtHW72lqF%x*P){5_LhY!IF'<oy+@tIXrM-J#:</W))'Z344yLBc*A|W.##JTHi8Xj~Zg)w333cJ>Pf]u^Ma;H|BQQzcQ@UUkO7!]P!~%RS_Ybr+M_0	BDv>5X;t]?B[EhK_/4YAOZLSb|KBZG3STn^<d.%pQ,p	{oSHE#$J{]D6'HHP #Buj3,D/[M/0@7h?dIrzEV)NkRbgk,r*`!j)Zc<5TgNO	{8q:*#p<p@a$@AOjH@:!]H)!pGs${4CL$l ynF0rK &V5a}j?N`^:IKj?u8[d+3)WX}|E'`GSGRZM)}.twj/8@;<CsbJ}W$*xcl9y$(-uLt|3k(DiFppy82ai)Pr+beTC2 /Xsk[aSU<{2x'_ KByvF,SxT/ S[__][8aPOfX5D>G^=4	0brPLxX[ 6gBT=H2QUum66z>Py~H!~2_,mHO8@;s`R7$^[b._-s/`EU6/oJT1Q5(=E>VT+@yka7mPQk7h#_??1FHI>(4BklUQ9k3U-cOSB:N.49qp?:LoId$	gvF))R<27%I Z_26Ob !6jsmY	9wc=oK0Q~]#`TbhyeIdd,~UdGA&5#d@wUrss0^c5Id'c`o$G9FV-;KCi]8y,p[C08I<7Wh:	L40wcN%9gcW>=Pm!#O ]&5,a`SImGC.:]8+05c'^nNDKrI|Jz5{0Haaf+:8SUm)tvN34n78qmu/ c&p(Ga1j}O~b~5Fzh^x?8tGMgW<vF4Hz?8CV*>)F^;7h>U88aT>3-tCX+88!]&v@Qvb|e?@,r]5*Nbhnt|5bktla<GxW	uQ#R!$w[=bC;D@$Gl>sqG{7EID ;N%=	jx][8T2C&I:.uu	XZx:m'P-g9 d@6S//4fEgI:uK=jtx'/!bj5/=sQE(M]pX]&sgx2,qA,^jP /3]=s;CQ`DGOUuQ	f}4@./-G[YHp!/=A$A[qW'*%PV{@Xs[&0-MsA@8Ae_CVLo~<QUtiNbq>ZfwaGzoOBol]c=A-bnL^Vv/fes9%simr?*cdAE)E:D+P-6AF*9JjwJ(R:8*pN]m6|#3?6_tJu8i;*I[yHK}6}]Y]^L0z_2egy;|!Vkpl`,hze~ct8E&[UVT 2CFX?_/)9;VlEO$iK~ZEZ?Wd{bL:enD8x	,~Do&`|erF]`4II9zrj.9P4b'[e%2SjfOk9{kXO(0]bT!~9Tw4wt%,SxDL+KTw*8 iSgFGJ>X(s+?*UYrKF~o[JFQnL>oZD9~<PBj?IwQP42p&zpx$[<I 	dTL@~*xa6Y@|Sl1W@;LJN'V?R:Q`*eM/J~1TJ!c+.3vK,z0`x0'ecd1R{:*uE*/~XKaVkeu FgAfhwfR./w2=a}_9,M>GdECbK[dv;) ,$I]w6cM6b|62G*bXQ	Bat7;j[aMP4-7!,<F BM-jY{Xu3	S^bKl?B.Z3r[.6fR!FE<>+S%?sxSW,vq9*.6dp'Xg,	TRftH4G<x4>tA!8i	mNHfrFa3e:gqK[^A?x*E~5T6-%Rpk%?hSda/mPL'M:&$(VYmT%f2D:-RaMzOD2hfLA	?Ns`L^*I{V2t,U#G`^	j;T[PmOlFQ4eo'MNC[ChW%92|kpPF6i,;}=|7avdfu9`C/HKHH-JU[{V.)y*i|F)	8g174A|11FGXZ*%0$PTP>T'a1#E_;H/]-4?09&Z/;4=#^`CA7Z+q;DUo2CzW4nm`uR!KUFJWVVs}ec[rMlb;Z*ea@0t;f.e	,2f}`jE@Q!:)mTWFv	4B..!Z~lczno/2$!dwXA,t%!IF&O4p@3zj8GXzIBfWYm%i|_2MN5E^lK@bQA&Y.QA!8Nw+AWJ(S(BEA{:.!ssR]u r)Pz2`/F<s|!E=0]?<R1XMx%Aq/SRubb3?(#S^Ii&*?7u5$'G9?!ralS`05s<&/eZ;KT-)8yC<w|n=R9{'V	!%1N5 k&$Kx%eJ+c	5r,Nq[vJLz1-O00CA !^MB>;TD'S2el02c5rarS&X$?M)bxqa,V`-@EmXv}+/DZs7=+@loWbzR:[%eR<K	jc,H=B|TG#OVeI?Vf%V&ce>t|4YWu,sR<io9<~8Ug*hCzC-5lX9yPj]^YR?FCeD51J/|O)oNp!1	N~EgBJydr$;??7B= GoegQlz_fk#IuJUB%*__dRI~wXR(ZFECHrfG4$%5sZH)Gku LkYYKn8,!VXQyub8i~./HO:!Q)ubR'HsgN	Z3||RTE=ytb<u,0]<X&=VX>6zWmh#^D*n-sY8j(EfBd@e6Gg2Yo8G.!/yLX'*TmheLcRd(qOZ'X,&acQ*!0s,L91w*yy2|4K9SCX7d*:r'OgSURM@W5x&'m!7UvK6w8{)EbQ@GBWZM{PzC	X_VT#[FHkBv#4TTweUgaQQ]<cw4nLnU#yY5)95p@]}v^Q 32raIXiz`	b/R[6DOGc|MCKehw_,`O*N9xF4|G3k7b5OX|PZlY	YiF0J>-e[n&5g*>?#J*?s	K)GgM/>H|yTT(N,b'b-ZNETbyU7jo81sxP[q;kn>5B;,56'o'Mp_IO9hgZ'_7&#.O;3v[{mD'Si@nJ2g^t?zV@Byd>R=J~?!6TjqQgJKk>~>Y2B0	HH-{X~Z7[Wf~Y|D*ySCcUq:A*j6I/4#;2b5|gE0#zRRWGZ%rL%tP4rp[p+B$MBOY`wAvH:oFX48Lw#GH{fS?<s9z(>pDID9$Llywd9B;e&ihb@h*Sgv0b:OG]V95+2_?UkO>RC~_gzH7F#!2.=!s]%|9K^U0oP$e6Lo,{w9SK#;(*4e}`<BnANJ/,e4MGNCilScn#,K:$fB*N39Hj(P:F/#[PwKt/E+oS,av7Y#r/	q>#v{Liq]/1%PczL{e<shZr7KjkVB>+HS9dd}Cl)'i:;f>FZ%8Xy2?9G	Y0989k'B0E~}*P`* Hf'21@`,6=</r4UyswH%YL| (vEQ;	Ul>H0f$f00yY>!yfjT|h;.Qz7 gJp4fkUV7<m9n]1>NGIANiz;Fg9Zh})%+5jwa' 	^;?owQSN$};LpWS=[zzu6&O(fbC	5&W}fvh##%wN*.`f5&--f!?7^x0NL?	&v'd$sYKKol0d#3!X)Zm_Jo(d.lW1oe.2fkFNi_ZQP4+UZ[OpVP,Z?]EJ@=D-5/A9 @%A?_oR6g1Uy4=y:Xy:Z8	`#$M3w2gn/s$`ac'Ml339;$c`oA!BlN4>Ra?LWxama<na~DbnBgRxw~~!zVa5Y+	U@HBXp::_I%f:4k78j/}[h8(V#OJ^DVDv5~AS|/XYB0	cMm82v2E&'6T-K+U{l<=~YSt+UBcbh'y;?GNW>L}$8S-i;phY3Q)^KR$-DWNG_0U!;^gJEV)FdsieclTU*%02=lH>77Xd	k8X~V#+(#p)ZV=<R=dRJ9eL~xA	%o@F	cm= f3D65*Z: 9-w>f'n>F&NJCHu[o~ar7UXVnpv/Mkv$o,l`;f6k&f-<|%.^$S/]N!~;Q'U5k}Y9L>jAN6z2tStR%0{EU_f3,=|O`?B@:d%Io+o=%ZGO4d&2g:9@LfP5_cqmh_Ly:{('eFAP,*C]x+Wt-e ,P4	cI]IwnWk;G!}B^TkF.C`S`z!1&LaU5Tl~(EJ)LRR+;icWy9y}FOn,TJbmtQ9[`0'rZmqUz'iDT/ns =f)! 3U4ht.R:`Lu'kS`~,I6lF@mvMVNl:TlAl0|9Ib7~d0(y)7@#[ hzrMZ)g]cMNArndg'`| [4.Cj$k_s t=8&Lsz+/d~M}{1[w 'oNh#e4KGEZ^dCsN;>6+Qxek64!_gj<T7#gEyhr%WO.s`1u{dh2qG-e4efpdTD%%:RJH4l^:ZDWA38$RF^p,? 'z{?grFlx^MG_A::?7d2.)3/3M/t%,$9=,DN/I$ !;]26M{S:9_2E+Hi4RdMr+)C?u_1SptXJcc}7QMI'wMdlWq6d i.Ue<}5:HU)#p.ELIK^Q$Qu-bA4.	iVS/hj*RUGw5-DNeZD)1SR'^)]%L0hz<r-fGW&/ZWN-8rzOV%*^u&/J=2z8srY2!-)C95[1WF'9pkS,9}-^vMPX*Z(/x$r? Dn}F,}puW?>GTdr]pdjHrAvQanu=LooDEN(=jZg~m:&;y4bH./j&{=<Ye#	DYFW*1G46moj7-U)NC]^X7f)]_2sOOaZPX1y/,;3W%ZDu}LX}8,?5h/14+kdTTEh~D7	EXpN8p[M+=[X^2$T5u>(9^Sr2@Fa56>Kw'[WUo3J$MTSx_0}XQ^q5c:E^!Lb:y%cIt#Hwlq1w%j|SON.o6	X1-bNUl_]	!H}B`vvTmg7hBYuYuQvS7T1(%niGY'a/=c1&vaLDs|RVO&oS$JNlbhxN!z<O14$>[ U4R??&#q<tjXGdHKUgT7jO1CI#'j]L#2h0G@R%8uA-N46e{,74k@EeYA.B(PB{V=x+]:C+0>/>h]OWZTCHUk4sUU[QfZQbg]+70P]m >{SBK/PB<?OLpb*W}E?g-/_;m|1d,?9*cqBL~D32y{l]jBOwwc{(NbodtR&YKHd]<9E&yzW2uoFxyRTW`,(nh%Z/}>HZEY93j12Mjt[=i'KSY!@#8q}]]dLVQU|pzG8_]_Y;eL:F'';E>1x9E	M	NPqIbaigo<(}GbbO:PO4MZ>B~Vs]_>|X?3O^5n32(==HBi_):JHVs*7JfZW>Nx:`7 dpcZK@M0x(xSjuGH#YTW$`iTo}sRC>ag/^W+62F!y'6zm'oq^O%Y3$h2.G /K JU@Duew1:5`+T+A&TBw	.jD1TT>v%A{cT`'#rTZ>B+BO@jsW`Gh8:> uj,`^%Z9]UaFM.(ytS8'>S>&F>1*CGbRO	70qRRkE:wSGd.}rXKIQ4pz*lcV]_)lLYRSA>RC2@dP8i( /p;5v&:'gZkX2!vqc8]*O}$pC`9w:t_ {}m2?7_fyR|,gDVS-AREZ%$)|cqQ$DLII@{NQNc''0S<OY/U9`k[b[zvZN]Ur 'P}wXlJ)63|SH_`;tgbI'IRAKt!X,Pvwh$2ZozVa:tm4&,,Wg{L[70N7@K/7ftJn?^!{.- 'kUuM3dDX_RCF0D|D5B_BbC.$[a%@Tanx/26[p.-I*3X5GpMJ6dD+$S/){sm>:(ZJ+,~@3?)^c(D3.NKfM?.Mm=3eZG7Z=,**/Z[u(<0ZSfbdE9hFXxX_M;5f=O(i+IE ;H{WfIda<S,.)k2wT4~p#H)pP?6AFVK9K6O@G2y`WBVvs.Z@B1M0TXw4c&G9/T!~U67~7@|0m)hR;wq,(CK ](*&6{^hn-<,F,:?aq*v|BP_JDATpa#.`1)s3WRXQd O=/@D)KmF88%~DC3~DM:0beqb}@:Z_A:!F6S2V-dOKM.So^|]e0WBU?E;a_jxt6?$NE#8RDsVL7}7[y^b#W_MFq/`'NDS1s[g^O+CoP.@3^M)/Flo,SA_=p:$$g[-8JZ~bJwNKif]{I1la61D@a<rT1bpy['*'L67y_BcC#&I<lN]B=8	)[U|4. j(OVO~S8nPW_M^b&hNe&]IiBoy%.'(m'DT&+3_.AeT~19iy=6Y+/jF<Ga?E`&%'UW./X6d=HYy{3^!8awUr@#f~3((mQI)'YFRqA@Loo_B$M94Z_FJkBi#rK0<7cTW}m]>&6V9c@N4R6;2J4t-{d7V>os9T/@W/AL7:=>m#pQx8ZEz3wdC^a_?+{5(QSK{F2bCVi=Cy%Hic:=~YGd:#s5IX0AVJMITCvL/`<DN<#;33SKeXbb9a-Atuz?m!t#%BgV$f7$xznL~3@3m3^@kn&U6P(j^?xjj~@'tR(B(,;I6|##iC?FLryPlD7yh0@7z#*cyZ=?a`[>2,(/	[^fo:eAZOsu>ZYDQS[jn!pl/ShlC;u=qI@_akK)m6}DKa4	hC<TlOfC~`Bj/$Vp4[q&M1Zp}8T@!ZJ{9vY9]8i|3IW:vC`2#^-!^dC=VT/*c:8d,V#TC	nxR^e}B-1?T}]_MXve.}Xvx>d	+?ks@52s90Tkae-F8Cf!ExcJBoZ68XFh^	5>JhV9q@_21{b3NL#Up[l)0:~weoQ1*?9NQ}l/] QL8I^N^Q)nq;L1mZ,R4+&IyVt9-SiCcF=`b%#ZS]#WUTQIJpa$WTesydkwgdz';6(Y|e2{E4oZ7WhNYQ~-OJzcqpS5.UZmNL5;uhBMt:,y#$ELq25XWmMw/Sfw}t.:(]a%^W(VK'ilsdB0bzT@u.@%o &.6hv`WlhHo(9q8	&VHOGj1t1'jn;uoHSd}*v!'3k]`+XTq)W[ xt?.bI <Mlh7H-{C,]`7yE9vy2z!+B_UW:.drGl/aZDGtT$?cQ>a<M*[c^YKH|lMBnL+Fd)}!PcMJ-j39[.1ZWb2c968M<]cOU4]Z[4j+ia26%M9t~|OsHDnbVi]P6'Iul_snq(noR`fDDqG:RaPR~QRFpz1dxHkf	^NGZfTTe07*B`(ZB/`4S[OBq	&+s+HH8,_K'Z!4%V6|6lF9^6DNj9=TL~*G4*H&XTU	K8}inBQyQ@G{UWsaE7`b'3GA@TnF_Ydj.qPvXJ!}/*W;K'&PWBk$f}8eWxG(Ym'3N$aR	D)	^`Pp^arz$BY]*u(;ZN3sxCVZ(Xxm~OP]_C#j+zZ&<MvgFRR7/^Mm5|<tEA/Q!	+=2vnPG-BcQNw-=(JqX]:zA%{kyr^:>r[HMVAOJK- C=CrfMQ9U{X 07.IwtoaYps7mA!i,]Cg}&Yf;|=L4HL )A.+>,'5`p;%r!Pa7ja$P3h_z-#',e!S3S!3uN1|x_HqTF5Z#B_%Ya::6y1CFfoAdqehbpZwm[['<]U4j29e`9l&C(|}U`%(hP?	,<bn;p@t*,rJO+]-!_2.@ToE6(F?a0f_%F829(</?BP	J)^%p_igx`rvpLaaUM)CzQQ1!>X.Pj6iZT5C7-{u@	5:/Y8I	_GQw=ZxiH	VNRH8dIlc>?:N?t7`RMlG@SUE04V$CjpG5h@O}^.nG8*ycqs-mq@}C~a6	9cxyK%dsHwNMka(Y wtF<Y}XvEhDN5.wl<k<1'9vYGKfAJD2{@5xI9`niZ:O<#l.2!cLYQI#r5L?DB*-J'v%8 l3!B	)ntJGT#Zx!JsN:A_=LWV&<=Zdl+0Zf/qZ[v9?o1;b#!C?	FDuMT(TFa(B)'[n.i@'u(#%FQtN<6<*!'t>_LaaQ/gGq?S:'tT.}n`uLXrdcy.%pYa X-C2$DdON	OaCJf^:y:vphT=k-(Wt hB}AD{TvRQ9-zh0|blr9`!6E	hSW.wfX'+ 2nN6 VL!e*HCF0 'D'68u_<<1x[$1H2E}Y<@,/r=<G	;'KNohgu}:|uPK{M,Vne`ULe;<5%)lu@_qv^$gKJwah<EHJzRRC]/CF<7$F}g:T8xC%j?bw_;Ia~M&<P5q#$*s^pB>?Jra:(	%#1RB=:(z@{hHvO6jhP8#t	]:a.WYgH<Y4J@e<'+7g+Wbyzcbg l|/^OU/h>n5S=ler*b2	&b_RL~D[0-mVZ9<eDj!2I1gS`SC_Q2[v	caq%q~.)[*H/9Vz3_-x_.Q)x(Yu$@E?Z?+`#@0[,!>X} 01T5_D#aTf9:EBu'WdoUz:4Vn.cj^__{&BnSn	433ykbcR/bgaX&y,o&2!	+LrCU+T_OrB2{GG*xZ'%)C'@:#2eW+qU[$K0PA%tB@.L%b.BT-G/O.S(A_~%3>6dlwS+L+Z|c!HDej4.O.2VDDBg*L`U8]@Q[o(Y:^RjKtVf.I4$6g+_Ca*h7Rq(^M7hWLct!a|]fvuLUz3.`gRw (X1:ZJ3Te4!)2_pF[9Ol6d2nAJ.IH FyukuP;`:C}zO[0{	@6<%7y]3wxTx`aeiQJtbZ-Lrm[Bbc/Ck=,BED4cZP3EhBWJBDF9L,(jhRY`cDX[*Qku[jcq58cKp>AycNaT68/:{JlcS	,@A`>MDIs#SeuP^KKGp	UI^8z#9{o .>hT_W|T(G{e;$-vSuL2RYOTOIuD6WG`p$ )i[_Bu,xd	ZRtU+wQ5X4Cue)#xZ%{<sIiC%3&'Y,HrgTMP+x*>F7M	-WeLf<#HE/$W/|#Xe2	@pS<h^<PiSjGKot}2W'_-OF!G&mYg_*CsYN|+ad}a20{Ad@B5#Qpd#uy3Q_O4l'C]^_[kco*)P/ =FWS;eFVT*KO?iyh?ztrZJI]d' E0Ic|t9%c ?J1_uYf7`2g7kV)a^C;(TAlAK9Q@mE4Z>Kc:i'FT/J9(KN-yYOxbFqr2@9;Qaa02b%iVYlw8P%D^@eI	$.,FE{F4l3<JQ50s4Lizke	TopxM3MQ1-oI*2vf#BK<_%-U_?rwDU]7W1!Id&_ZuHGb7[vo=dzvTy0V65q65 !6bBC!]C$V2Vhe:BYpSBt1!`Z	jd<*c,V05AV'X@FdKV*-3zr;e?50,!`g.l!l^!=w}d=aL_	S4ux72DxRgV+t'DY'2q	t.^g!(n-Kn(>W!nsPf?$Zi)aO;B.RD[7I9XsmAUC5^3 @7WGz#I7:#/8U;0my:	y<X(eKNl+kWT_[qC~	s?+)#w%#b J+m=6GnImZ;1s2O47~Hli!&i7LRv@ ^P+|ENXv:rqO>rDbe	^6QB	{r	mb)C+c@%==*O7O)6`S7Z)	fp$S9w0c,G@CaQ['IK@UF'aD@i(x=[L$$7_T,W[/?H7)LY9lhMO8[;F8a+d,P?e5m6+oO&r60DSF]O#^{s21-'8%EdS|zS`6$ONM{$Tcb{CjEt=W-#p/hWFEtpN{3-[5S;CG<$2Ffv3 :.e)	f/M|4!+E-j6O+Y5(l'>L)j5U@v2o:'Zu_wS3.Vo:4|8	d'JeV*_UGse@u|ctaC_.uDn*gkR0!'_/7j +mcdSQj}aW_^6&P,,{1,z-pl7SeiI&~G[]LQ&4X$=[+OR#:2#D k50J [OUU)Zb,a.IA#DY0=}_ZHLbt5]jp6H5(N^*tSaZ nx1);@!P(p*SktqE:vflfY;xts6VB1k%.@@lR?1/z.#S8DtX(391:aR:+JWpO_kHZLs]#BB/mj[v;yt{rc/.tY^C @]v_9<n6z+[%7}pw,Mo>GPJ5Cl%*}*A&B<I e]FU$xxkD_9U?Xx-^y'06-k-w<` j?d BY&Y>#IyT	0k5|~|nd03V-D+K9nWJpk2<axBnc?lPoKC_j20c1_;Pe.&KSq&VRW@QzeZ<Q;{ro-}B0R]7=o	R*VQArQXL	ks1PHY[Y#O-MOHm>zF $i)Y*R59$W$]+X*7iRG'p/xrM)XXOBCzBcD	>B:554WRJV.8<EGp68lZ{vg_>_lJ-n]]wY/8x+%c8_^$[zqpQwwLO!]J5y;c4Kg[+YJ5B`'BOB|mab{oQPlVr#ys*_0=RLkx>&!4*yo79eRm//ua1XSQzUI20=qa(S9ow]u3 e~XQ.?J,9,jc!	76m!	#A;>v=hAIfIbAT	[-[@z#rjrHH7bo,iuZ4mg?,7,47a}L8P@ cd`P!@50u)/uVBmi<@q{Ia#7Q:{^v?L_X@W$@0L?Mh!REV<$p-MR?J?KGIH3,q&xVJO,61H~}Ce|M{.}#{Ve(LD]Sz7QWD7Z*+fZg*?-Zrsv64B[-J:Vs>I@VcmxBGXs1oXV=	v!.t^KmF[+U3~2T],Oqq  kIJdB#vp'dof`+^EZ!5vI87C/E4Kk9UB!C	4pfyW!9~hY#8vO^:j#_.]?*3;W`Y:ABnCI+?c-=}WDsa56QIK&h g,9w:/hU>LVlTYgbm?1b(@^<`|C3qR	:cD?;HE+YuanwdS`Flj)),7PJMVP(f;=W4}5|`h5`+|_.83HzL79J-qh/b(Dqmur~r$s i CP_y lNww6FmIr&#H~eu[w/zJO^EhUMu-:Hf{tuQ9<t/]mI_b<6QZ^5H&<O&@ZI[hE/.mCTmK&9U/{+$vViR4,)'_s/|`1K~Clyb./QAAk0[X^JKi8o;zfA{=MIFVBaBJ],y'DP6rULs}D]s`NT-4=o![$hVHIwnc7w=I|Jw,M!8FL^aum`Q4N:~H$G`rv95H)H,)Iv['q02!np~/j=F	Fa!-Hs~qjBg<`5,G~sYC|lH>!kdjH}SsZc!Ou juRCVZbzJnR@/iIl&>9YZe{m''?Q/e+!@aHL.aDxKU*-=+GnPe.LPs!NS&HOurp/N3*!-;_IZDkL[C@}*_3e'O-xlHRw71aWiIRa^6C(lg$Of~`xGF>1UR0&@5n+Y'AzZ%q#(ocW#w5 WJ*S40}7_PlK;+S/.#r@oCZe>w#PEY&acK:fOFlI_x/	[L+;<UTLc:]J?oc-Rd|^F-:%Nb}G%rofDiCY3x=HeY*`Iep4a^Iu	*0{fL[;`%1`#rPkufV,0jW+&-BK*X)ThT_^V;Gx%Lq=L8e?BHRPKZB(EqN`9~R}aWWFBW-^p&u8@Gk^SKC5NTAujYR9H#T}|)8{ancHC+]b=O; $>MsL=wEgnP5#H#n(HjOb0=3FfGIUF~<8-5	=	'*NwTd	i3N||A-Drlst4='3+JhfMUFZ?TSPdjw	s?@f.}[P3:$LKI(?*59ka:/KrTalK@$}0?	)0	a4AqMn*TMqp_l(Im$#d$BIsz@ekE<X2vd?RLA)n}dP9sgOnMZ-E3<OCFLb=h.vO(~O<YEg	I}{m<,.hEn(S8cxsqA	z+409A p!1&a/3Z*r[#qa{Z/E('*WRIhEPh)~CYy)AU{ReH^b]9U{8=9#D!0 p!AC+ROxe6P.*;{I@3/;QYa_c+({O!h6?/ >bk$	W%w}W5 6_Sb<b~9zE#z4B#pb ]iT1 {?5Pca]f`.wV]8;h:bSV)v70lwKW+}F>QSNjJ{-'R.;lD=X:&>[//LRAx.Nk%Z!eEiKy,!B+Zh8`ZDOK]QppFpmveE#ZvM9G/MC#;`FzdM!!Z{-Cz_$Dv&45JU]n+d3AA4 jE/3!#s)TA4(x`W&_6bdO'Xnx#gB,Q3Yl%br25[m9KhC,mv2%>|o]K=1kuQ?7:;$	^<~tO^E2`JpGA_rEv<7b^OVWPb=xiBx>4-JLzb.uBWPlm7&&>L9l1jah3;b'|y|'aY(qUiM$}OG];$,;=Y!5_7,Nr|sAJ3[0Db@5}&JRZR*wI!EU=)6Rx5,;^B-wLvO|Es KeA=Y+S0S?'6r!2eApzA+uM=5mq%Y|H)j0lc=`v<qX=>YH2)9G!k.TE&{#&ik9+nX?_fwI*J@cZo/)$(PRupFGC=I4,2]TCgyO^|W:SbObKQj%,FC;Sn?xr9JhB0o	7)={tA_+s@A}d9i7c!,e{Zv}IpK8M>}edm6G5%UQ`	(MWox9:.-i:7C=^5zNg2SV3Z.H=MnaZy!GfLET2v$g_eL&..^42:_Mqx+Sd.P.Og?ECX$;N_xJmz+`D<TE~HxQ8K|GI_Bn0RftdX]T1E0QoODk[+Hd[aBi:*	iSDI@JpLOju9{(}#6lR397;lQ&ZL	`SaLaR<!6*<_Swgq3>Y1z5WWy].@(*nfQ!> WLu;f3q!c7#-b-}+|	IV9.2+dc_ nqg`e}gS>D?j#124ZD^9^C3t*b*nVKC<5&>]7iB`! 	t.Q69K+F=!W4+(IdSQfLrS09b&qK f@HJ#wT}3MWA`ph)mWWPRf9l#I_I1 sf/XyQ9QbAroen')hWqGEfC,.9$UX~NHvWd,p^bhDNlR+?I,T!$,f21?:-$-'foJy5ASz9qn:-&lrRPhcxqo~2Xcq2z^5uI#^doEhVY8-6O7)sBjGPI gOD1Y38-mP	ZAK1 aa3!qS8M/#6IvM/lF-Mcl9O3^b_6']SWg3eXl]p8Rme=~d+wUY$;uGEW/9:sa6iv.A[	&*~	B/e[C0G8T;JQ/7q?DQS'eR^[rUn4EZu5a'f		q	538Jz		Pd.DYh,U7bMLd1l}PQd*cf]<k[Y1Ii*XZ7rIq)Q<w)!6sR6PiNc`KIX8}RBdcu]`Q8P9ed`Fu]R_V{?ZNQv|+DYczyRn,nM|G$&0:s5ZH8[/}yQ3Hz]Mz^?i4|1O8UW<EveWWM5} v1J5IRITR%5OET-3X7HSw7U(Mg2r|$2z{)hZb>*	F2t)]*Ny_DmlF*U52|i6jobOyutu&`;vKG)O~y,?BvSYn0yQ6o99.U;MXpU~&Wb+ZDWx:M@/?$2.*oM^p83Ec#/IW$Y #k$!GGbK3`Wx;_	DX3GHw3~*T2.`8m6:f,tsA:zy	o`9M$yO OJLOLTgl3lAl4=LKLu'L/m:RQS8;@0?e'vD2:~=n$-FD&;BinMz!DMQ,R^:qM:B$9W+M/3$ubI:df1J2odAk;MUr6O5CfY}8=fSDTk8ZN*U~4I9i~.%E/^:iSX_*$AHKA`n__h]u_COOAS}[DKIE5ulXTfXV.sE<V.)uc{YI:%P%5Mzam+#=U]]$Lob4u0@_4+]H7OJ@1pcWA55xzVLth^_UY5mk5n<lbQiHDI/pia*MjSj;bkwW$FR<t?,ZMQLA4C0-Q~o!JUnJk|&%e=Yh!0`aos>#>6:F)MBRZdKNc]gd/h+DP%x50]i	<Wv)V]gXt{l{8im0ccA~QGV~UP}q _>Oc0-0,LnX[M*?XBF8`1KaeW&*yZIL}'O6ki@PeER=Z&5SMY[yyhG 3zZ[PJo[^NQeLjQ-qY_?#wW,=D7jj<3&42`ON#o/Ww{Et]ikQ	#oeDZ//`!)zgQFMn`! 2(!$1 PdnGv,cEIzJ]<LCBjL56/OT?inGc,&l<+T;rA/_8.}vWq(tzGhB*p*H7CN2RlRbLA<P/rN]tB%d~.%56<W&c,(/S/	W@eStT]3=7#C-5,F3`5gGV7BDkn/k;s;{0D5om1-8+Rr/pN:MBYIkrcH[<)5)aF/OC.4=XQGFN:-|L/QA.5PC_>E1pS4,c#y,	g+v`	Cn+	=83%P@F71=,[$H+Ph!DqmeAONVZA*Yb55&@sm(NHI<3/$a*yk!J8&K!X*3N:Fs+lD@v$ICb]q'A<q^99|^6H51Ky#M/ ^op5$V|1}]m`yj&^jLWHm0a6u5Q UcbBi0;SS_ReS?H9ekHRw;WaOSFR+{=IL8Um#.t(wu=M(:fg`35Aaw?$>g<H3@c~Q/TmU/k9ZCCJM}[r3lDJw6cCV|Q&EYft.ux+#O=[39R'(/M,+I`!>;]%Od2KT-VsfE)J2vc)PJM	=`@DG3@eXy_{}7oXu-ud+K:s4z7j.[gNl.T8z7ZaD8PZ9<h#(',HJwZgGxshSl,7k1[rC#?z8%<:@B?;ggBBq(&x?lkOjL~;(#	)KnoMVr?u6&5 &s*LY*E8	d8|F?d:(b~9+_~wr9.QO;5r/noQ&jO4N&?cdH|Nw[		:) }IpJ{0a0h4Plkxul)>Ow>V4J(EcW:-uEe)nz)$q?q	1Is$B!L;]u->ZCiNZ%V_R/}|/$2ML%]6aL2*U(G,h1sBDP9h}GqD+	0~xoHano(4kBX2+$;LD]|#8LnwmZ;4h#h[X$??yr-V	-G+I _G!]^Hm5:n@V[(R?@|!:Bf&;VC[kQ/yQa6/4{O&[_cYaO*NzB4;I[a	WUGy[ZP`u,jUW.ea6OVTGTY#F$*g!d 'TN<p#v^';6eL&UJ!**7w$V)@K[p0v+`KA2McNVQ&E%&Jw,_]Fe?/*?WbR>o7 W;Q51bF`2Ta:MX/D}e;;o{8}y$Dl97c|AO/6KA>Q`m9HvW=	3Fs~0|@v-+|6?`T@w/`O^d;uiHP`a>8)J%,,UE**(ymplK	J8L|9zuNBp7#`tJ^M6`j_M}6x-ksPFeCA?Tz:x&	 ?12zibypEO%{ue5EK,J`Mx:F1Cok)aTYcU68<r,!LM8RYs&$)7yx	_X^ht6$O@mRz2wS6D[g0j]0s_R6y)y.'wEYT,&oKNdnl;KwJ9G)Z*NEt)O)i;;OI,%e@7P2OJL;G//k0P}v5^imIs,HM/wobP'!h8/S_ad.$IQP(O5OyHS!6a@X>vi](#8cqQ:y1(T	GjqvKmtliD>B'Nh1lVbB%YiUoC$vPwD3hO:/wH,,&J<C;bA/'Q&7`	w>p&DMV9>2AoZ9y {a,9qps>Ll=vF?r]<5SZwh./js>8w%Doa~A-~@Cox=fm6D}3GFXX9%#q}ifKw<#%1*/2?r?6c{;|*s,3HU`%gjXq ,RuNi1nw]M*[5	s$!FgM*SDOwJ94e$~.B1#<A4wK.MP{fHD2bwvbz!#p3,E(<cqeq`?x,iTF=bt)r-u-;CQ?2.6{6wUl}98*=};vG7YeN;{,kz#@Q5^~EGl#[t*gsnsRwI&%7MJ9{H*5#Wid?Ig!2i3f8F`b;Ini3X~6n/<.EYayuwImL:3=Q([sK?OA6RBfS=)2I)n:=G&.&`s%urL,?J%=8Pi@5{wej1aVUv6gB[A$aHqdWqS@L!}h)A{avF>*5Ye76)D^w	uyvhh%z1xPwB&5vN(_r{5A[h)<<.=HKMYmcp,`*iv7:q!!Y.JuoWb}`c#Ct)r1=Sjp0R;6}gl`NZK4amIaz@e`,xO~2 o{4/M@O{[!Bkc^N3dV!4>uLP[cZ	^/]-LAG7(!a8QF#),Z<5E?M_MO0JQG vXk%FwV@F^MiQl8ePlnQ_zvi/<@z8y/S(%&qU>OHLszUV5)2G]Og6;s3?tw8[rP0Z_N:3`H>o|a(Z@v^DNZ~I,*1	zjc3'64<&O&!^d,R8At6HLKaq/',muliQ-$1bD+Ie$pz>dA|(PYryR5YK0Y	/K>W1_21yAVWbQxh|74	HVs*6-[>:2>mL-_.!M;Pm8rY2R*uQF* /gbQ$kB.)dzMuTA& abL6U6(_r8gLn:*>TXT4E]]am8%	:mR6 RVCF1AqJ7MoA$~a8z#XiF&Pq1S,**gG%ks[qxr_7Bz8?.cRjtboL	V_12,<a2[*Qnf,tNLIrze0B1F#=	n{q:7++cPlAJl6B$]mg?:$}N?|Or{w90S5(h}[4^G~[v~IN%F3U(1.}KVcd0Y<@;e}S^n@*PUa>[6O KlDoCsd,5rpF$6%*oo:-Z	|=)m:~}	^I&k`|i:RsSfn.(OV7&(7I[+IDUeHO]:	x.X'8pwIS#Q[KH}PR%%EL]:MXP}*HDTphOplip9,QVYN%Q(q)X/jw@P_jM&9g1a!	TIqeM=@9Z YGAVoK)6#].I$.9sF$=AO=2L/o{]_a` 4B<gHVY8zp^em#B/T.=[33>o|Y+nG	!XDR4X`~Q|&)<w_2we^Uq	7!az9K[`#R>?ugu0n8gF.d4Y(Y+gW	lNAvIP1]kmf(WQP	,k.g>Vd,?Els.M:Yfc~`lK<weX<%d/cYiRiy~PZBL9NkbSy$Vqvk_c8GB?eHF|(kZ+~}}4P870SY!w3j+Aqb$8^>AVwo{RPNY:Zn>,s,*bf;A4Nfw#T4nMN	xhqr>Hn	9e,gfWBcBB44-]UvVp6<tw{'z6Jm	`/!./ie;LK{@6!*[[	KV[]PDoG<'37@]*nbVpFP2GqS'	)#,+^E7yNv	t'g7fk^P{d{Q	@nOb(nUCo. >02 if#v_l`[~OM	Fv2HRUa8,=m0b{?ms1bRRS3#/Pa	=<2uEiP(!sDZ};vr3[D/?%qB#Svc]vRvLDBEi]	6h/zZ.SKec#>Z;H_	>Lkxp~9qlVZf1V_4(VvH/f`GJV)[#g/FW8B#qQZ~m8Lia6A(nxQ	hiaxIQ;'Ke0k@jv`Co%pkO!*|y$pVP_B~4,;MU/YN>R?@`&&+YUX7Z:!LQO,#	b6t5ii^1vY:R+9#HR0	7TeJBp=N,:,qs#Qt}o	e;Zrp@-<Px7iYm-0nQg:>p)&8wy	Gz|MVPl	un|(?n,QzRO .'xVivQ+!lD^~MIsvGT]t=q4,dm{J-R6&y b/s}0HJOc&G9*	;Ct-H9s;<WobOOFU+9b4Et~dt_kO<$) %~A1(D[qO_:1l({rFo)YR/#//yw;%B']aMv!	3Zk)|M`X[]w~](H+=[Y[U9z[6&rgo	S`J$cwV{K=A`p9wS{T-(oxa@`y-rbD4Gn?Z1Mva8@C!?ZI?$ej8!iiyZ]	>{)(!8,4SCL2VSObf*<*MK&@d]Dwssr6s3voqN{}NR.''es$g]ZN(b!FAnQy_.;6(@u/.eZ>^-DH7$|B{p't*% 2'q6;_f]#iya/zHlE?	9gk0/GQ_]@_<NaaGk:UyMo9$$>bw(_;I%63#OK(~u~5r<G/s]_15_Ei< c*}s^J- iGW?*o)X5q|(pB8Mia6ZGz%),%PzA/122h4ckaI8,Xo^grA]'r2,].!O,Ut#a0/N%rNu~l-.%5'o(Q9S,LyE%*@#x9<j-MpgH}C0+fy+kYD6=1pXg4bj$-H@M6X-W61@X^ )-4B~+;@&jC>P9NYrTEsZ:|TOX}vt+F{lpnNab/QnBh:MZP)`2=bx{ucd9?h-KB51^25^Z ]>O9MtLD4WXHM(c9Np)Ruk(3*1[D3;kz[[*Toq!`~4hZuMr/_WpmAUv	{qpp0J*yaX)5KFS12TK1M>}b)UQ<Fs(mm*;V9Rj8BL9M?q9p9L&Ymg]`.u]?j'NyBR@$O3yWG*&YwPo^D4KZk5i=	hd7{{/ZM=L#a'g>y33*u@a!IJ>R{h[F$_zX{u?01$ay/BK(t<_	i7MPuA,8|Nr;@dqF dOLSnCyM/#n SYyUrXvs0M_OuyaTRPb'!!ZFStpSYUm.6fh&Q]#;ep5=;=[bXMA{S0}zjjK$^+#%8Q15$x77K[-EO6#+Y/Kg&Ed&w=NHTyhMS4#%|X5*296UhyRrlBI5	}v-f#8Us+{;S..)h=(~6)v'TjK^y*H<QdiVicb%u()|@mnwOwD`S-Mt8zOJ$u[g; *2^ CRrRrG3h%=9p^cczc[HxR+T^w!|;`'LL2E:bq`l<(@_-&3O{@t.[i1?hYF1woB/j~HSO<>B8L)z	gv)I|LO/@	^1vnT_AO~X6m,}X%p4%TDP'c;erV)Sx;cSh8;-l_.3Z!&cmq?qKaHKj=^Ox2uX8	N~J d7%?uNP;HF9O7	CL>d+>OH /=0	oS4:| `x&2':y.>#:zYBr	pa,.Q'I^JYH[85kK.9*A%yY]7sUN2nC0 ]Qlu3']pt}~K!0dar-V)GVD9d%J5Ua%0 jh'~lWB-y) *3#t2J2.aMF'cv#;A&c9&:>^>6W7KraT1Y-U{*'nb-^V!a3&jq@esJ5B-Nt;ku:]aE:(9#a	QGIY(hi7|LBK9uI	new>:c9~Qr2 J&9Y/N^4YWx=V{cg(yImF[oE6V5Gd=dHH8%|Q3.FqrKM(ANL'n4M:HN.!pUhGi|%vY#]Wh	$(TI$)<h)u=Pe{I+8U}<NG:o|?!4v*5HyVXcZK-^[L]LB-?<8a@KI-DS?DIn!:6:i8o(%9JQJY=)6a'uio;yn  -s]:HP PE[nKG<eC7[_Vaen;SW90oo<y7G]);~5v`&_W>%yaHplM&'7		TW9={$%K~ ,K#3_x'@>G[2lc8$kOe +zVD8^XviG;Ea9]&,^ai,n$NvnN~]@R$S)$K|=S{Ug!~qlL:U)xZpn1=Z@Y4^4JUTgj{rEKior(3=,}!E[D6v;a/7q^sW_g`':!#,NZ3LAUW:]4]Ul'#>T><:PjZ/(]mvaeWZLA:GM}}'o7Tm9Yp@S`FAF:L?e:lfH6^)FIM8@=l7>Kb	:%yH:KRq;b[6sa(xmv14&Vn=ts$XfT:)>sN5PA<h@^X8(8yB2'8gh|3GBg#pMKm|0?O;ZWBKizM6 tPPFotBv{eJdv8pE,>	=.6AaJ3OV#@(ZF@S~~cW'W>/S+n3SV)K /,5,PNCJg:a1	vyO^T6J}KEsuq([#/m9U|Rv;R0YA]'9hZbGxLuW_zZd%H$YUC+RVA}Db	F7o<k0])F0sQoWFaeadN'Mn$&x*Q'lYJgHI	`v-BJmLZPAT;#EB8*HH37# jDYRg1c6:C[UG7	<LcH``r2tmM,Wa=pra(J.2R;(;PBH&Jd^BjnAGo~K(9	/.J'WcylSVYd?[Y.e%N3^h[	KF%rEKJ&>=Q4`3fckD4chA6R2v8V4%}XN0	4{aBYt#]O;xwLGCt7WYduCWd&rB3c|J6	p$*/R3FZ|	C! qLSb<D']BPXQw{(*=QrZ$G!FA:&_>h#L^7yh7SQ+m4ocHD8G@I+(_w~WlSJhQu1>Bh#XaGCp5zjM?W2gG*q%H0N0VD:1[s/QK<^&+>-l8/H]<_A?#p+dk=j{nX%5&Jm'@I&;J%0@iJrV<D@k	UqVT`%!K85{1@5VQer6[CxB;if?l4a>$|[PP&vJ^(.kb /@F4vfJ^l}He/y$)-|E+r&7]aM0^`e$e>el)kiN-/	a9Rofr4V>Hf?~7I,F$`D~PIBjf<'2;*[z>1_j6g^dEEnv?,,]#}A#yvYFE:Eu$[a5FLC$36(	m}K|-mp(+ySO}>vC;J/K1H7a'!R!{2MO&<%Zz)!Pfa$3s:N(6!C:@'So|'=-;16l.kZIYpNfj#]xmbF*Nm$X?{U{rwq1)5VR%I)6wFQT!T=}6),+<k~9_5A?@JgX{Cxyn >%R4&:H;U:4b35I2SvNZ?W9	*!KFJ3Zz+c9yeJZoz}zG4Wfd>%GcF!LOj- ;;.,XI3Tk[7Q1;1x?:I0K:G8Y*.oeN|gqp8PST1vb!8XG4(0l+<5Iv%Q@v6]X*,TGX	#0r+h6'YhL%c<P:]<*M16D	FCy)*WjL<2KpX$r@HOw3cIg/b(0k9>&X8w-;oeTHV)TC]ZT/TjJZ>{Z2b0cW/,Qn9/&t6vZiN]*sD?HLz<7U+'-O1UcY*b$ZoXEWUg|`E_8XHl%&lZ,e_@V0sV28.;0Q7-}ATjrJR1cU59cvN#0-_z`.=4:}&JKOMC']mX=;_>]Q5E j olzaebmTA5[LR&vQ d_[1{)iwhV_DCg<	kT)1BJUUjt{3?TXO:ahQ< ,g3ER<mCClSPuT^|Jm(fhv<Z#deX/r3fHc:!RfaXLf,!;ASM4ITEHmOqtRUVy0]q6`Z@ QOA@F2cZaL#U@5L5`hi{@cug>{|XsZ[6N?s#-w%Z l~s},eV7JoMAFS*@u34aSS.XE<VR+/Y3lR$B>aamzS><kSErB?3N<&MC3H6y/pF5bE8-!6.Bd`aTgaa);CyP8Y->{cZhBSS61v6f5yv9CO6-T-n!	;U,xbIG'9x6(8?TTn7RIL]mc/hRgA D#y}Ez}&YuQfYooc.Z7xxUF,~j7xk$_)vyY<`aYb,r5(BsyT,mDe,_.<R5}!$#.=En 5ePE5|6(g6O'2hDN.93	^!{d!FzLOa}	D3S/d%2#T.4	;=M9^Jw&-d^:iZ!x7SOE-+%=jD`RO5M5^[ 5Zn&Y$7*VVH9W/bp	&mBp:{+.5-mvtFfet3@NWeK fs{Oo])T&//Ti51h4?)SB	Q)9jt|6%|5#aWOZP}=il%XB?O	58L-9,wb)ybUWijV`+6Qb4<61[3-Z],m,qD|dAnRM[5[Y{rzMCWT>kuWzaO6SJJ*7s>UUQ*)!XSb/Up&MN[>>E%,^TQ;2V=<*9mv:Q0F{a:6nf7S_H]Hu<.	J+v6TI3-l( GQwQ+-_!7HH6X!l)U-EDzS)Wu+Z<,xy3;*2XbAaLax<Fm}wM(@rK1.85siHikD?;B8guY1]rC!/S?|VO36{~iFGoS+WkNeAT784VQ(*E[,[;UDR/N[FJ=V*5	D,wa.ylI}.!|<y9V<&]= W)xow2b~3S	!4$A?h0w`Q;2JY2QZw`]~.0AR[!e7PPA)772_p;VmP(7Wir{?>ooy<'AZq)#r,r4sU9m*^9cnev'#ewEU6sl :]@LzfLCbMv]aZlrGRc~6_2d?Qf#&L>0gme543BxzXXNY'fPI}M=_S:.P[.Y|p=K:s fl=`$>bs|F.rdJ?LIA_O1FRujIly$R6DjB{[p8|=6/!Ca hOr~&?tRY	RQE2vAFI2R^#	a<%]!c1'R?zi^ke!|O;GW9Y]:SC|` dm`2LJeT{phHO';omVoI-l([?tY.&)6|*<G0+ah|7.%}T^SD;>8L78<q(Q2	e]jRFB5FRS6<QvzP70-cm`C8U+1Q`Hv;>J'l8TRU	bX LgBP&-']Aexj7$2oKUR,J>WH}=Im`8KU[`?J^Ot(IWrd`] zd+$,Zo3?-4[*pZ2^'OLT7q5rSr#!qA/(-'[x22 q@RR$NU0se9K^X]vJ/J-8yO]`M<V`*K8>g700E^62M-=F,l?LMubKm-&S}'g`E)dcjJ1w{D:|?r{R]g46hf!5qNiI7N1cd/dR}jjBPI&.vGeRj]	-Pvp$IdIE~OT7`T&-d5NBRXOd:b$YvT[0$)h0;eGW0C7.AX<tqr3f?([DuJCs!+)Hf5|8*Dcz}w1AbBa:1Wp{^	t>B^*#5US7F	(7>AvGfB:IDM:D+NX9hHWe8gTq(`1xhQM$4b%ydl,~r!uPnrhZy]CH:1Pbf)Q-$ZjPo[v= sb8b9@!+VdCO=1+71RgdhTCd2-	4mUY{Cd+,2'N2$vjG08zdRrdmOJT2$vw~Y|))nB,C?zDj4;gR F(!!0weHFeI6T@V?qJ*DJJcJw#<qE?$GJ1&B	Y Fmahe,i:@*x^8!dDx+=x37; spXgj8unj.@F]Tyo%hzMf8+3qR-Izgj=b<&l,47-I,8~_g6X(mk=*y2>6Jz}/1@:Y(!,&Wr	QZU@4/QcVo|Gu`s^}N7|}[L:h3+ZJhbYZ1BAB	(,^Tl)7z>-<Ks[cZb	* #3.]lbDT75eP/S!n#&5R&eIEC:9+Wk<K3^Ac'Y;;L&JJ~{<23*{Q3_5kqA'VYYx3eD!(D'd5R1'M5UoE8>6B@HH$SfgQJQ&x4a-J=6^1!6iokec3	U1/>OrNo+.gNuYZ>H{{n?kJvh/?x%2Xt*07 ~	8M|oM~ldq6K	fgJM`#q;=+8=q$d?Q:|ShSCLvW7ELdO5P@)o(TCFypS 	4k*uC`K1a,AY-Gk00J*3G5g'C9i'ADF!o<P@7R%Dc$Ib/o:2!}-lwq2;H-1_OtjeW/^fRq>r%KZr;6Dz{;@PEy	!C</SFbtu_SI13*PAZl!#:F5</?PQTgs}qbL2'HEesz/0f)2dxxXc^6lNWqB I T6OryH49-X%3n0..Xs`NZ|7!OWeCLgE!tB|a[F%4tn_6[uaf]:b9wbG+%B9;/<U(I8A&&NHZa`p74h^QDT=R(gJE@sefeNb^	oCBH>Gq^WXgl7r	Jk.+G{j{'L.Rf~>=B	[s}~]fN4+A911!NZ|yT*~-$L}.0$[=)vV>Ab'nEU8~R9:cQGQ.|d9#-ZB>9@2Jg`W,x?)G04:SwDIxQSC?1}JO=m-P$`uF)Ry)xL8Jq^`@6}fEU n dh%dZ&pba=tE'V1,f6|W@<*X=Igfy'Bd	H#AXeNZad^S2B.7h)XK#ggB!	3!Us#k|Irc1'@SD^RDNP~7OW},oLe=lXK#baDg^p5	ePTQD+C6*eCS<P,}hV$>vn@	.]#Z{#i{rd_!?	yk:G`-W{)YFPA[e=T]S!%`<&)SA~;l~1+`&c]Us?G?Buc?h%<K4~<QhOZ8(fy`/l]@U9gPH0]ql*I]0i.ZF<M.lHWYUb9Po%$Zv50Uq2oH.E)RIa+Vw]K/!Gw[|hZ=Zh&`d?3RD?PBRO@QSFNpFY_!{GL9)5)5*3xTs<EAt6o/*CgD:|I[R*x)jRB)f$5x']Ty}BNlk.f:Ep)ObmS>y=2,s[]MwhV4`n^S,POQ4Pg=0tw9US+z6rdA^r8.a*%Uq':#Oa-=)IHIU}.J+4Pr.0xo$/y%sG52I:r=gMFHknc=&qL6C-usm>UYvIY9l+!9q&f`D2pm7W1j^K2(7pucWut(G f^P-+?'O3!lHh:	*9ISV8;24 6O`P)FT%mKcVmYZD!v+	E	-r/+;z(sc	5T@yM''}?>Zo!.l8bMF/s&M xdG5B3^~~QN=ld7N	/@mZ])g}vC4(Kf-*U_/|{;p]nC_3 z/:w47BIbuhCJ{V|M[iwa,]7*5Oy/*`P:4KQPh<0R4KFFE_c9&FN2>X>d-9z70R5'pH%:)xw(=I^0?!9'oFaA_By|5ZAX5Q` 13uwO1H#HQ	;K%iX!I9K8`2%-Uuw{-s?5C^Y '3qyPC7S{Z;/HMYs8,r6g;x*0AM}d%6]Xh9)+_[VAenGo	&Oo<,Cf:Q	UX|PIhj9mIRP{a*7u/JmIKP-S-LI*_pLl$]AI;Za1JrlVFb$mu,L'J`Cm,6*Iu>xz	Z0~l)KVt7FO# DSxHXgoLJmyhYW3`/EK6DN<P@ :y'(-pC$v%0ZX>]%r^gDs5U~,@lIAD.}zqE.3 <|EHJB{Q(UAWB9qymLq`_e}_;q|Q`r3`'Hp@AQRuM	.t7QDcX.v	5Pv}tVF srsXnIBlTUx>Szq!%$QiX$qf2t#,MaFY2#iZuyFZG;%zhr>	f*s/:7h$XYY[^u@k	yz9I:)n_-w[)9 PFW)HSkMsIW9t(6Z4oD@&u>QF>	:bj7 Vo1VdO45yT.2c.|@e(=9.$t}._~=tE;]Bt&d8^%-~5zIXG7k:	,P(.Yg7_Rk4-NdbCTzjD3)rs=,B<'RuzFETI6FO&<8B^,G$	?WW/AAAY,t]cMh[#~$:V fb@vQ?6:eYW:F30`E;S^0]loHO/5VGWh}w_KGG$@GyGk-S.N%vMm*1Ra^{^JY4lx6m]I r>^kxI7@s:Rd}	g7!4sO;Z4S:wq)qL=Ht&f{$EE+ia Y!Ep4MyJUNPrF(eFsj*>#<;HXtHY7#us`K?8OY'DSayK&6B3O@fy3'N]zvB&{LAx$'E]2crc7Z@Q>kv)ZZ(+85y'ZRL#-08,|l1'EL<IgHc;5!~-'z*`%%`OH+e/K5L`2Ba?rjb$.7LTDb]O	67c<cIJ4.|U*7ze74C8xA YH(V'GgE3F3:[0d$B/*@+Kir-j	'8TuH,3DP4NlX9sjbZC:$5AKsG1cb3arMEP)c~@&N{vh!'P:9%	8v#cu@a#w%=AF#!wWt`PgcH2Si7; /]O,__$JN!&$JPP!Q:Fa*s!;E,{PRz2R8<^^4v*7:CH3A;{R9 J|le;'zZ-ESPWD6=YJC%IYihuo6d()x	v&`@85,h9wF'5bbB=L#i)'4N3iq;S&a].n&Q;R/3'9f!`FjxXWlzF#1<Q<1}?K=9V;}:]-B`i	ef%9L<TFCYP:/#q		M*LB,]5Y|;z{R<BAqy^'z`803V5kpO.p^8BYS(4w_Po-Cp1e9Du_XRN&:0O1pT]7(?GpbZ:6l/1w%Zk @T+Dqp?TI+3uSD]5Wvkn-Pd-OJczSANr# *hUh,	NPR'K30qVcC_EOs`4M}HSmhi7~Dw3xr .Mhu	Z-_(0&U*iSTL|1`~[$;zXVi8KyJV<IDA4Q=0 :cWXzn,98ynI|38 4EthHz%nu<.=p(S3@'KBV:@#?	7c$CGBAWd;X/!qa.~Q)~U_ux;&%!6G2L9WCZ7)F<Q5 b/*0k?BHB<>(Ar>I1 Ej03xu+U{mPX*]d$!o	5Q 2*gp<=^<TV,nO#9YyniKG5K6>76$wFM*-'~}S%|rNQ|_:aD&oTEUZ]H)@80|imVRMLKg/PBdY@J;$>Jsd2Z3-%*4EGyQy$Y}IVpXy@8%( rxi9*'sYLRW^Uwg	vMa{*_O6X !ROWBu^rAKB~[A$%pu5B`6Wz41}a=C5qe?f0-t@L{7]XOO>gtFp!V$sS?L0_h=edR	9HJXnTqX#EBOmG;cl8PCLdg#l98ecE|?>	I5(	b=36h+oCZAwU/xXc.MUTqf+/2X:=_'!Q@4 r@}&9oAP2lcgUX2be.8Oe|FE. (D+^fe!i-9^s@4OR[si>=UIG9(BQW:Ea!2kG}j9@/w<J6RHN<$[pDFQ~Ov3x%%(bZ!SH5/GU&ZB#eQ='Wbsan(UcU#QJh@=2h]q20IOVTCOvA_Pid0Dil+2*6,~u:QIo6qC>$gE83c-6}WbWjEt9%&D6^Kd@+:k_1)[th!vuW)I6j*A>nTC%4<9X6Jo>'m[BES%!	`*qMj1#ikS6Bweh6ol<pxJhCjn5'd>}{x@-Lp3&dQ+(gE))m`s*O}v`Bt9PZ$@7B:K$o	~t{!@O<G=V4pQGXi?V	CE:0<;$uWL	q8 C/uHX$|eU,jHE+N.RJ6=.5[3Z1Lm70bKDWC4TyP>3;OK2h#o;;I>}3>>-_vZCl*&|?.jp9N	>8tpF@HfiE{jqyOWbE,^Hq0c[5hdVhthW25[,0OI:3 #cSek_h5iwoE#7TL8l_3U/l+w^Ak>;JNu{}B,[a^$DmX:?e8Ee%23s aKJ4x_]9(u#D(?=xw}TwdAZ;uSWTNyS##+81`>Mi?.<-,u'Z:i,wbKtSSI=@0ZR*dgB	^DD)a<~|:mg;D?}9'^;<@^|hJuXA<:<Str~.cs(RTl_hIxUNm]`86}(*8^=~WXA#HYT,(Ij[AZv@	Ko/& '5c-p7=^bRPB5[)UvdAa28k`rBl!07Y^{yv	%1b=49bb=[}HFya0?xB<[>9vfYZ`{ zM|2C[0%m68Nd:gD)iKJD/(;AJ6>X<OE.^D*WPS{]@P{(7>Y2,V3eW'2>sZLE^I}M^=YT2Aw1-xJE3Qh$+RO%gD]y6'Ns,)kBo^X'B!)8	;)?!!?X$29cftX91=1!dc5k@928l`M^|}-+	GoeJ#Y65/`}(!1@S>$GQ>F7+5PNYY`.*n8F{V[S:Y>	SKW.vD{iX>&*UV]*Y3w,yWn.y!fOW;Is?8Oe*FI`)w]CHNKCs]|#>>u7xb9$IW4#D$%	q,G-+cwx}ZeM`=AUIo3-XEanNdVCT2{W]#:Rzf5.pGN';,:|/&}3R	auy~'bv(R%knqD^{C0(>.ep!5I235lh!eOFM4W~<0*LnO~QW*/E	h`6+H/3=EmM '*u'hK,*H='6jLZ.$8@.a(TQ1?1y9@E;ASCj;a .$U1l#TeKEe>XFg3(O[~^9y4HJ//hqCd4-J(2d6Gha3 UVx#/F)H)nXd33	Wfq*c: ,CUU|*%MS6LPYK>nq8MZ{WXLyq:,U(kH[u85>`^/7m9Qu*if5irZ[j>B~cePyj-7[vI_iSX7nduL486AmRiR_D@a+y+cld	%A1`b:(U}Wcn|2!,e;9wIPHwHYlS/m5C+Lk^jGH;BZ=$(OP'W.UJ0=2(	e$Mu [:kq8Y!RzcGJ9'h@-D:&V82v&^>/*z={kYE[`]T)[Gwq)c C_[WS_XAP6M;X4XahL@:6oq|}-K Y#]]BPp%(,60bQM@YZ*C!mh*[njN2ya@?]/Yy4K*1,4(gJ3y>~)VHb{fekBhz]Q}WQtB{uJVqN:}cO?Fjf	t9WdMVrHK~leVdM7b+8 0b^ |=F6833UG*Mwdu UB?i?(V@pV).Ds.quBwJc<B.`PZO|PY:#dKZ	VhNDC(Z^.+Yu'3aLISRs(mHE!9sm]F#-sHp[	BQ5nzXT:6*)[	jG^vO^Ai=n-`)DGF7Ni#GiFh	oCoO.O3[LU>Tiz`uQVp[W?Q>_Rqf>_d7`0	>L6 [c!d>^?;D}^=	{o&RMuYIv/G$NDfAX	m!DXk){.Pvh9FPwfCYStZW LP]24lbC=OWe,5W|UU.,2S'_6[J6@If	_0wp?P!YC;>(!^_4x@Z?r?FkyZG&[kCC6`6I'WtEWhvm0v,w`5o/@2#G/5<?C2|?b5,V[D$T%E5-0jw`9fNR>o?Xu#,6}Ie~d/5ou(id8;~-4B~~SYZUkBDv@==H>*M]c!O?!muyYaU{ng=/	M5!6? 2Si2Rsa3$g5f|W#a`=2{[%J#}:n+3vjFJO	%e1bF:KU}p& ('KpOU8;nA7<U<>'vkR!9R!P<@u?Xf2|u1%r~^/>3v]7I+d47)DZl8#. 7e}%|;.5TC/Pby}Ha4d^S2k(iY|<vIB	Bv,LOn|m&>J4. zQaa1:ay/qia-LXG!U9jyr?9]77fHK1123`:mQcG(13FOTJ:vf]UF}II7Q+=PY0$9[>-5f>z3V,LR9n95	nXPA2zl61K1c2G8:f6]]c?(`hZ*]I+ (IGX4Qvif_	gH3KhcG_&LDXXO,XD?L}&uj,qMQ>!4tBq=dcv'fNwO	g1<_Ow5JjNI+V<2p'OEI5=b6cyT(	e2`:b,LL[,f&fd1C4JBTfz+	g5}Qy5 +X|LN	Ng+(5YJ-7;j*L &Sj$1l<`:-FGfM/cj0_@g.$EI6sWAxGX8g'pJ.Ysqj[bu%9vScGw%@q#0p-^+.uWN5X!?t{VRNeg$^HTG_m@MqgSO`^chM]Y_;pe_MMgTUbyY47n5Z<(n=_4ti	K?5pz*PLs'55mY||Vsv7^)]cB$_9&7T|~$Ne$+9V^/sOTUj)dtIEl]EqIIX_k^UzU_jO Th%4iy,x|5>(Ms	NPM,Ib%0(^EW3/o2&<uM/WYLOV2 T7O7W9-<	U$S_gRbB4bj!M$OYZchgNG/K-% OS`Rz0sP`/e/ wdvU>NiO7C!^uB 	Uk1N3q9%8P4o<LFU)HMH	J)>@!`$ygzZA!i~9,+%0*bUGs	&J?& l7MY`=M<<@[<IW$g]1bzE|x[L!r4)mGO`f>fw3A	&KuB(oo:R;7N8G_v0E|U/`9l71M}zMB_x`Y+F(R80z$B$HPB -rpI!gY`9$c&z^F/_,ucl-;Vi;H^0Crh#WC$Sl;X(4RA|Po/]Vho9}iO*3yDdEA_Uq1z~$mNZ<'-W.!$}E/nHBp@93'L{(Cl.gon7v2Y*o.	JJ'+<	dckL58%6<:OacaKA~o.8kb,-9J.	M$pK{Y4#f9z]`5=b?j*}|U?3<`,|'4?:MyJLATT?*&B&n|?Tvv{CE8OI_-1di~G]RY}kT#3IG@47d3k,_1u[lDPK-bC^c)GRb5F2!CC%.+-=x9[2>Pe*?J()p0=_&foCF~X7#DtUFOM-,FTppn`:Nt	!Z(&*U VRPiv><*toqWu>kb|L+e'89.n/qX/d}ga6[UL706_u?4RE1L~c4<[<b<yZ2[^8OQW/[3&oS}2dxt2(;	Kw(Jhj Ay;[]GzQ:q]9+0x/_F$IOqI!5wWFw?6	G75ben- ?0#]AZCq0cE*5E1IuBuHI}a]ibY8c%Aw^PZsgrqMa1]_5sWLbs6!D_:8q#/ITw$>Ve&hI&gr~L)4R{f'4Wclo|?y-0cD*M*Hp3<46~lSE:eC7#	gwdT)+AG#Z	l=:v$+Ah_hONA!	ZF,}1`9/a%r	w;ZW_VPu<06Ysm'ipPd)}<BF6V'XRKQ$jx}nC?wmWK]4%$Z	Yh1?0Z,htGH~UBYsl`:23~qu)f^EkD%%V,Iv0.Y) @V&JgJ}cC%|;6GVKQe8A^-GG	g8YQGm~vY4g&z+t!b?IHoa[c#7vK;p(,`Mmk(=<7$qq7}aFjr9:Hs+yRrd-06OWp}>ttT%0 0dii:n] pBoE@Z&{Q-3ed?UA` 6&+;#H4H`~@WM9%.@/MW6-l3kn7E[z@wQUNp8g(J:L@!OO@(}>2f18lvLOO<kMR?	7<R/+(0bN8o@De&.$WKiV`=$FqL$@/|,>YY_X	exE @l*$h&w7Ga^$8A`WgJ	acA~	FXl!BtPi i`-kF39&`^>+OZDl!R*BCD/V92z_kikGV[(>^CK(V3VXHSy`[=W<>*UD3aFsh52 ~Q_9H)j&B.S&'Ywzd2+qnv<0vSBWk1HyZOSMquz$dPw?a!=E!e>y/(<^mX0;hD5#S/[wq^T$&6m~`/XVXM<oPa9)Um&$?hF;vQ2HXHx/ L[F]>	#74oJOJ&sE@H{ZN?L @5O&!3F^Qqxs >G/:A eS!IM:o=Pw%4n^4R Mj!i}u'_$d[v( RN9U4#UlrCcC#U0(*3xO609d	[kyrxr}`hZW ^TXhBdT Z{6fuZ?oeAmi|w9*ZM8kmas9s`-cEp@R	J=UZ[P90g{91-8&&=Nj/:oX>#C~/Y!6P<%:X+Bf`$l=R,+B9V>Ykh	uCs,	k	R,9F+3Xd=&|NEi{tZF,k'+V7aZ$_PzYSN;=sm6HXd%KGs<P?'qgH	/ {h)zV=rO<K|.>i7Rq#*yod0id0b.Bma64cgh+6.DfqRQA re	9tmd@#6.ZE;Si07XYY;3@VmJnQHF5^L(%8cKi^()w%u.}0>MIvJV+M~&r<RY;rws75/RhPzfNJRJD](YdH1SxDSwZ'@':D!d;q.b&U`9`,b:S-(O6#	I`Dwx&;A#G][	90rX58IsbKBcY}{(*TCC., |L]ij*2|VSg84/T%9T:|x!`)^RgLh=;i063.+	m_2I#PeXG[XGDEDHvVev;lrXdZCu_(-cW6<a<z &d!/ 0uNC@S.FPV79Dv&c/!T]L%QWy,x2|.,K_8QMD$0u3PVVESY3aun^4}5t<g+r<BBdZ/`cQ;gF::&jHa%M0=@ &8 *_]dRq>$RAQhO$lO:`,^d >j?/fzdB8B ~=`3YiS7(~O-6v:mUcx<!fEKr1Zbze.hOxiW`j]{sKW1RAl**zkqKV!r?F*gfppe)}WmZq%RJ$]Id-Kb/]rF6r(l9!%^M85N8-fW6LM=z$_YTB|_'B|G1H:F.'pCKSC=LA9VtMcK7BJRPMl>:Z,&c6+}o^{&JLgl 0TQ|@?_SbGAZC_4K%7N/S0$5DeTwyA#MKl3Ww[=<C?`WRw&ObSjp72b9yd[lB0q@UXw2i$#CG[&ICOZCn;O}1a'JuW3EI(!)bAC)sMr(2x_r4)^vG0_<WZsBB7gx VkKheoXID$FO2_6+Rokj* CD8@b Bx!8~@Y{z.Q|6,P>J,OoJ_0pd%Yo-:3C.>Sqc%d.F3X-U&lR=C2mPWu~_{BY)E51D}ph>0y!zcT,X84x9jvF`B~	=lh/UA/a?1O-J4+,PO	!JjeS@Ril8MV2D+GN&K9tD_cd-M:EsYgf^3O?>qo1icEWo!Tq@HQh	wD_yOv*,l$x!-C5,1f~K8 b4R&WVZ~Rr	`,/(5H%!-qM`-|>Cerc}^OAY-)eY]mJ4@.-dPq$KNS0ItWzxzLpU'7:%Y9Cq:R7^SC&dqX/%CeXc:wf7q#,^I%{=+Y/S1KT*054PRo=iU=_IX	y>vW)	]8EvkBn	C}b:ZJRP`4,RoC)9Mb9Ot`#7Q9{]Oa^G36[H?SiR=:vnf)]gEt3;`qm2<n:,_Ye?]dv)>BK%B=!j	baL+SNQt^1jkJ8Ph!oLQpQf{7ev97At.Y!['&!eIJjXh1GYU67i/;(ul83^S><t)A	%(6|FV>Jnl& .jgsE.S./_6S^ WD:8<6U!X:(ot%Q#CQ=XJ:_X5zgmJADp(]Wq2}_?84#Y2+b;!1&*Zdwo?.H)6Vg&OORKK$D@4+2ur|hRXGa5UiMLI20yy<6_W4 ['J+,j:jh06:A[BQ!Y-(l5,W`Z93qKgX5M>5[ij{A;T':)MU2 #2/x_R>l=4+4Kdc,hw!7bza?=I@e&*Ol($SrdjO.H_(GE14+C&mvZ}L[2+zxq~J'z*x4*A,,#!X+19X6UdA44m#c<C%j>q?nG~n.<|Z.`^;!sM?)On2[Ix@N3:C1jz!BAW$.Lbm8 pA/2BY74Ajb^{XRG:3+`$`v;vh'g(Bt}t9b9r3z}o+?*Md	Ty+wW e!ty]kZ?^~JZfTjQ~@BS?'0@7d$K VDLoBaZx&qHBL`ALx&bnr&<zS/`;Q&akHM=R<:7 W@:8	]fq<$	2eo+3E3@KY'^p~^7TT0[?oXO~>c'-4b$bnJP&C?+/(Ra^4#Q'X[pI'cOsNgS%IIrrQiME9Yawt8NG.C+VC/onCM4(j$cox'vH]/*fS7dm2m?f.1<AY/U#(AO|d)7S]yorX12F>0K)f<(6#7IW_P!!v	(Dm89>W<Y>_leTU<bPC>.?K;QvJ5!aW8Y{34Ej't)dnMm(6a&}O.9'|Y~sOFz{KAI*HJ0V>ZyJg=0dqec?!ner!x,~LqZh.U/V.*^b5q7[v 	J{#d;^.vm4W>%KDGpP06l%SmEQvyYr1vFt*37Jpxl^<jZ*@	@H*3P;YR`m:]m&hskBIhZ_[d=L>M1%s,O_H#DY,iRx3z?:'G/,8Y)wv-T=+|3qi4OhdA'-0Z!o	I:v#^/!E{s%#sQ2KFl##;E-0np=qu5c,XeHc7lV%ZN'4,k'C'[s/_/$#z,^U[Eis,a&r	[zKd:Mu1TvI$R{Z+T!+~G	qoEZiJpSfg$e $	`o%0ln!c%eV6C%umes37@=+K	R2=L8svcGf4$cT)clgKTT-A32la1gSPYX2&53J$kb9~27gAKYfTG;Ql01Y~)y>#V2R)bsh2-@Z^UR#?S{&a{<@azc8%SR)3N6*mNiC=-?=|Qh|Zo	h7fb:VC:7XETmrqTsSeB	}%%}	)j.3cwW_;|pAHbVTnC2m88/~,OY1^C1><%%}2}:x#KzV4Nz+7dV dM.kSzHh@.].]7Obz^UcNa*_Azqag#{FA'-WL~'[^Pz6=!R)|[}N/}Q*?	@O9JL$_#%IFM:<Hm[$=TH$.o'LA//A92?qC9Qb7dcY`9Y#axjdX1sxr#,Y{(xt'*&c7d7gtDdv =ZMJP*X{|-VD(QC'HnG;5e0!O97F/0=[4G<4at(GT2^+8*CNu^tKFpuOyl#r#eq-._lE?_ ,CyuD@	xwROS4|Ibr;h[oSLO]G &CT`a*:#d.|	K]J<1u,dB'jpEZg2cK.9_-r{u7MAX~h	Pg?IV/R	)rM{EA) MEadEB(sR4goj;4f@ZJ@IvwgZ<]6_0KB<.q0	k|y65eDS@R>cO&DCe2tJ8!v=^8>(s??>Z8vrHZ|%b%PK]rsT|8E/h1u96yQ3*i9<FLI+}(|safvj-~;AulQ	&D5(|-xP85HB#[]3/'OiyYM9#*@jeT_eDh&Q!<'UrBBH@1s=e2<aVddQApp?c0Ciq% hXu:GBb}8I7ColpkO4iRNr@d7(Pn	'*OCw^o[3F5&K%V;k-zIp20MwfB~H<!*g0iq-@Qo<U@e]76^_>ouo%klMJ[.xy=,ak|U1!Ll;jIKnMH[d?z<bo,xAi CHKsVp!!C>n=4+U}39p,IUA(FR`?9qo<g8<bq_X){>0Ov!]E{(Q `.v/J3&41IaPyomIXLN1(j_{B(;HdvJ.$'8J]HhR%R3V'&93o_,foh39l9cDmKE&F[>M@Uy:0!5b]iwcuNiChr[}[ZB)y`*{ooS7pO8)9Wcr-J3]gawu4#g?I(`:;%ZHoc1@}%N)lp|]]3);[Lt}~]~:&(k&:*GW#vV:(j03=.?+i=C68^zHDXfAt]le`xJ^LPJ;YM?4t!/^i{3+M	dRs1O'u=)`f>`.9Ht?bY86s])e#o:0o|%ADYJFuM$d0}osZmms+'eS}/D86oA-UV6;jh$/P%dvPYQAG7Souj%)T=D:j, #dHNfI2/	37ma}0Z[=IyjnSZ3e?;rTdWua }P-Tua$*5>wEtDUb%1I[pZ@F	SpO[f#Zo@xdTzP5{}=]*[r}6_~yp)E=8Yp~IN]*gMO2K`08r4o)o>H	p]9~7	PGU,[eysK?F DnF{vanQa4EHp4Ul?TLYqAlqY#~*VeW/!eXm=Xg]M'zFBzEo<OElk*oO6i9s_1Q~`SaW1Hvzd8ytQ3H)n9}8N=w>BjgeX2XkJ+gbI{TKHO^;{tCbH;tDQ>v/KsTId:6j#*.%f)0d;#k2=6=+~=M&qWX-'K(oM)ttF-V<U@r60$0Lb9{kA=|S'S.$R-}kQC2j9,,gx#$z_K?]<}%F-8G`^V0(*;Fn41=FxurG1]S,/6	6^9ObaEa3']! O]U^SjGdU`@ m^!Tff^(+BIkm ]'C.0HY^Jy>WbVA#PDmWT1'Owc!CX#U-DlE{qfw,v7OLB/ _Vc9QXk]'4OX)M/Li<,Ihg;mP({t6X)Ccbxh}%I404|hG=3L)@ox]C=KW:^1:BYtVJ~t<g%,&bu:J}z8kY^e;jNLVtYgH5=22sl>6d xNMja2%Bt=w6;DCke}z0m[B}TVE;Dv1PyL0vZ6_8TRUHZ]Ya$zq_d!C>DU	@!: iDE=#RWN@IHKz V^TLAlQY2=/P]F5'oK@$>f}R[g^ N2xia YGr!Pa@+IHYMqFO+6PA6B+R#W)$&`]A6zt!dH@E>xG5^a^w};d&RT @}lc&n1XRuD!Nh.LCjUg+?y_>dH8h)>^3Ft6GHs!n46y(tRTG3bQcJ%n;7JoU-i)M&5Ql+j~?:?J;]] EoxM.>xsp|wxLnPze}	QLQ'^P'*B'd,1zG%@Fq.bc4QJ4nZ.k v.3%k]Al9{CjtG@A(^Paysv#!Qfl;]HAm2@? XNSY3-K@kZn?qzMXPiv>ZJbHpPC`rh.TcI188Oe`+lGUK+[16?0Fa[IA8o,(l9B&#,DH 6e`SAK9rda%hS9;x96_G9H38y:Om3eJ/Z6Vk5;jH}!S2 5'v07+5$6Tnou7+])>,!ChfM/;|l9w]|W#c(%Sq$sY>F/2?.+g8*tZA%t9$$&Z^	8_1VKaL'v.$4	AlMH`:7cH(|8OJ12(3XN+G4Vb-Nw[N|R=BL3%^.+h$1 v 'tczW`1499^m:/Kc]MtK/}{u` m_c^D#;U_	;TE!(_$5[/)EhV ff?U Kp/)m/-dvC~a(1Htm.J>T.qIzZ/gp;Q,@ZLPw<~xR])k/&Eht8W$r|X5bB/[}uxjSK (0zPTZ#CwoGZ1b2!k3-_:JssDpfCCU_$'16R0lS*2T6M(Oc@Nhim`iAPKM}RWoj2viUVstJ,1G:R{&:]Zs&IeoHu&.	=G[DBIU#/;<$ep&sIEi@c#r1d8-`; 7,gE/!+mKSPPKtM>	bT-H$VvK +T/`C|xC%`BlExBtJFO0g`'7iXL[drr;:L:N.;hV}qVv~k	&CARRj-t@^lA-]>[]^i?(7zx,X.7o!%hbIAX70*6$0=h6Ng?aWma2S&<.W1	X`&TAr%|oL~{QZY=)kvi*M,C~tGnFcZ>M;0s1t'F@8_ivv`>Q}0NYfktXP]+@D{'hvA~@abS1w24]~zSO><j{ws-&V&j{>u>FtdeMp9w/vHwzS)*t^O+h&X 2isO*m@)h&Mo/Px1O0W80;PE@[$l>*u8C*;W|nOhWVOusL[NC{gGLv#TL;&h)8u` nP+6sM0K,RU7fQc=H)Oo^D=~92c<kdgp]]7AayH*KG71GRWJOQ5gTY#&UmmQ&q1{2 4;AMFNIt9iMV@4YYG&|v[ >'O!;5pz	#iY>1.@!.+=9XhX/:(-78Hgj92T6R4x%V-`PL~|*?*j4X.N7&`j5{Ge?nI`P}}S%qv#-v<_25YWU1ut,1|,UB3!`8G} ZA4ndd,Y:LZeJ^-G@P.s_Ia-fv	o,	CQ:FS,5ld(UPU0[B-W2nmaQN@{CtT.FOC/	Dx1wW-4z#fSL	901v%3Q}fKYS!-j*mKVw=D2$<)Y>^UB@VY4Ks2BxSI|5[e>C|KSj$Q|)xM:-%%.(L|HYZHK]Hs:knUt6aJY;id(04Y6K3B6l{|?|BP;dG0 >!UA<XcUxb[uH066435D2{dLW~cymP	)$QkJ>u%IzI2x_=P USNYW*{*N&>6pgy+[ra{_Tj$bXgZI%m( ,ra9E!g/`c.g+LOe*o.%Rr+62ROC?K@ZCH	YP.m2|/q;p#s0:e8*L^U	u/]$dHD40$B|-`&VJP1Ix!L#oQ!5m*BEFDVZ1mTdRVbh}ot.//1PqFxYW*_G(PWD>8j.0-Mp7l>]d~~z7kXUD4Iu&Rj%!Bt>n?=oe~>#;UeZZ&8iG*[s,`QyQ&=uQXL^hqH52Ub&usQT9?]kLiXBn2(?y^7<x48%WW	.f7J!l!kLY#(?{{*QP_`n-ZXBYsH_NGmGEOq#<x[7Y+6X($+4<Rf:;M9%!/;})a~7/_/9Wf[U*5S`Tj_@1I Bh3@O!+q7`<x!<@F'mOn s-O:)1qRCe9$pH''{ U[.ZYTZl~ISqpVHTT5@a]sD	s5I7YUs>Y6+&RcUmglXPon 0|,FiTD0Vt|v~5DuZ|cb	uZl'o3Q(VPz%qmVcV&x2l/?c(N493<3_^C)CuUta<IRvwd<EWG]ScFKL1eP[u	x>1V*6n$@sRlOW	pb%.fOr[;i4|1`;X*pE>{6_F]b*J0Nk)6iP0I?HuTwYZZ[XEN&Dtx;r`!aM+W9EH?QE$nY`c0Q2iA[{G5;S^g%#}6[<.O&DYQQMWdnx<:NYgQ-<%((p z~VT7GGhh_d	V*?6o3@Qn9U94I&_e%=(%SSH>gA `PZu&TpR---DS6b_00AW8xIhg3ed>;D]`!^sXvGI~f=jad*y#`LR%ca)9--gW7Ci|Q]U]n -'=4	m>E0:-:;$It#.c9^GH3S) >Y^TOU{I^0exhpW>aq(MSQ[-MLYT_LKhBH[d-D9/k$6wY0>y@`(	,do,AX%sP '1 .%|zs{<-A#%E9_6QDkk.,`	W=>&LC01{h&KZURYs$5`*+yBSMb<U|9)qZN(i8y['b[pQw>NSa_r+Uhg`.d8_NtY0P.Wg47%l&TDe./pW3L2,Rf:gC4Z%i#Ir60Z-%*g/IbvQ(lT>KCdKyOYT Da?n6[bK{j>m_L>K5M=*CRWF;`;|1KM-t'*h	,OsY{AN!L6RwBr>hCG4UX:}sd:ebGMfwm4oLY~hYbc<E5G,Xmq)N8;	[F-Ra{p[?.vQ**:X'`JNbdPvVLLE95rS*q)lC24G6erJK	yBIy#Z-y]CzB[PKkbFNa*$,pUUtsN<u_::+q)'52}]+azZDJx;U:,Q&sCg<R>3-'[!9g7:6Q;L,8c>CH!y@Frs'yg[sxuE-8_O;Jy(R-97@NpXER6 (+'j&wQqo$!x<-X2cn!{p+K+bZJ/>H)ig~&c+'|6(nb4T<a?s$G z,f	^' hr6<Y9n1j/*SSn#xniB?	C9*o!:D>:B]iN}8.R+ <P~h?'b!4T5$n^w*JzTLI1K:.[HTpD?gbXIHpJXN'a6eKMAsQU#G^d@Mvf3y(9iw#I'sJOes0Kd$5i	2G6@T!K<d?Il20:.TtdN>t6<f5lNT_6^8Eh9pU)qe*4n*@kY.ZW>~^P$jq~IrT~kKq4Sa&NtMb+F7d`'g%l c!o`>mA+Es3$cN:$~k.<gyyGn$n5ux_RsB^?l1W8qS %6M0 '61yt-?iUHA$}j bG&,m@t878SR.oF|WhB%=gS`bsZs1tDx4pV4 _72fF) DT[;vfr{Z=ADVw%|7 |*0c5Nor4~6s9`my)I&Gc3aP&yFHwC)0j+uw3CV]md_(+<D{<y:mlm%#/{Jq>H]fMv0	~<qtU!X0wPx6 +1zHl9	w(Xz|eplMDzLf&<BoZ+jJQIPQ#v4,c7T@}	o?31P(pdN,	W_uv_,|Sb(EI!hOv|;<4u~?KMa:K5=Vx:mkEidAFDA9Sk>2yo-VQ[c~@7-7zOpYY{^gplnI 7Ne5@*sc8g/	y	*G5Z]ACXf*- f5@c/1hmS-T<W@[i/}hW;pCcbD7c88^4!i:8)KOlj,u)@iTw]],H4	'` !b=+knj^yX:'}=DoByO9G@`1-I?v:R6WNJE{!q[P8LiA,)7mhvn,9.4xAyRbJ{xTbEzT<ud&VGJP5fl))iJM/E4MEjqK)A`Z,8m_ W|J*Q. R!ImO`cif7(Y6(CJdK3[c<E-OvVF~H:x!!;2~nYK#rkR'< 	G_Gp>P,I>A2U` 0v,%IK5@qc1w2X@(=%Nt>d`d|8|[Ivogo_pm3ru8#m_4ISNa:3hU&#c2mZ$p1FezTIf^;5=~FC#43d3#.#D~Wq|5rs'MP{w#/#j*p<Bwsoi-zS,	Q{EtG9&GY!~BpWk6GSU}r+~jvL8bv&#f^J$Ry#@7xm:hZ{ u3kNWyPFvQZ1~5.Yva70bB^789a2z584Gc@&EVXv>$cJu'RpI$zlyT]v3Ns+n]0{1m;Xt%.<5p1{3k;@	,S$d7D[YWE dB@Jp, hj@B`j7gc#-+5?XQCMIwB`m(]b.bU3V6833Y@kIb7Ns&%'#J/G'~>!eXu-fO<`,;M}}VJBZb@G[zARWd6]6/6aArL8n/(Y$N>=b`fS4YMIf<ndY0xUYTm-6'2T89Xg.xd?7mkLg;)rl48-){U`NlQ1=en+h|7yk];[1d'*d86[;.cb CVI89iL7KjBX5_b_K340lHTZ)^%7rJP8R<9 CxE9!VBi?yP{0,}WmiEhClI!vjrKdzr9,MrjFPQ8H>r(Xo!P:^72mPt+5g(l'gJ/bf}QU:3ZmUpC3blA55?~aC=~A8[VJ6>: Xd;q+,0huNl|UwWGAJB*ePF.f*0[twW[(rIDP'anKPY2>WzZ-2/1e;B5ym>&8Fy>LMs;.-5v)nW/4jU/R7o.SC@h:tY'MEpU!`$Ck=wha&y,dMckF%O7o=&~9x=K^	Bf^ZOD+w?BD0dP:{'AX}V^@S!qlXK=S9}?y]'3iB^/qP`	8aeQT-@Zrx!nylLB7al&&BR&]]{O?P-Xp1hbh7],vVs^p}4R')NA=K#@->`2s~<kL_1!>7`&.#c8wA~G@3-gq^7VL?/JM]D:i-Ah^{Wm>OhwE8pa:LJ>r<Od>x:	YK3M%/$wh6drI3/|H2%!R?V63.4()]eD.W^:4#n/PAzM4_IPGHn/T=>6&NX0@z+7?zJqD.s~T+SJ--Z?I,.%)F	pdCA)O&AG<HOP_gG=sE#GXu7v~=#X_{93jAz;80_9fb)zb]f1JzybfiZy4-*0,(m+O~//Vx/Z@yVlBuB`JWN,u[^oo@`}z$ArXZXeqq&R!{	o<Pq9tvEjI:b	C'EsR9uQAE@6xo2	&%DD/EINb.d5L,h{nyB4ZrQ:Q:(i(=7&JR&j`Q&O@~YI'H`Gd2L-VTSi'H7j @n$/+Y[tpet<Dy{'u6#oxyFI_2&~@~(E	V[P}!#I0&) M9jc3Qa1}),Mb>?rHe0FSse^9]*G_0![(]jF{!5[@EWCIvN$sP-Rce_u*I|/:@u>}M}`X&N76jim_P(9ND%?TDJIp,eNEDm;;`<.ukEj1dK`qOKZY@iMQcfuQ<c=JpHQe1j::2Ky7pB-t>oAKpW	*A%W5tXs7r$6IlH7i7'pkO9C&6`cpTeF+&>'	E`L]}@gmUcTI?fXrzS]gLQ/5:>))}rMUV}n}Y,2VpRK!i^f[U5O]^LL};Z,0sML^ueN|6]AkTbXM%+JunLHpX$S:RrHzGxyo?YJpt{[U;/FL7:`QeJ)8,&AHBegA.ZcU^-wQCU:jTdre,@5wZ'Z)V|Q%MC	5rSE8g_Fwih1gxqBZG6o+8.z	EMF|XZyIk'.bRrVQDnMV@V!i	`&G1TSO>q#0s a?1T B& .;&N9z4Wn)A2nSh?Our{;LKlb=>~6j/atk.I2A='#S>0`.&pYnik}X=ACC_a9[^M4!yiLvRWAlA'&0.q`7x`^neY1/=w6;W,KO#	:HhvxYX29KtC1BlT	2:%EFJf?		z?^U{`uUW6}#@hZT4]`:YXeiBMEir_FPFMHz-E]o!	t7!*L;fDI^Km)(`7Tatp	-WqLS=_t8Va@qJ`kgm`z &GD3V_|TTS(7vir!8PUCRW@K%{T>hrw9j^W;$FkkYh:ad	.6Z.`x#4o|9I$~9qe|y)mgC#h+kW^og~T8!j9.f;YPH3BX#7)(c+BTXa`4EeR6a0Y	iq^%er Iu@4BKA;SFpyp_H8[zdR,{JfRh7a6)!pVpV ^U{Q8;<'n0z{7OwURges/*82P=z4pizHtb[X=At/%2;Kt!d7$*t*$*@uX7aP^?:77IRH)ErgG 9laMkSB~r6w1T AEX+$ U44OX(7MfFfe_Bko$e!]~+yj#z	O|gI*[5>d@LU!JiLsTPXZd6k72#8.MwE jFCl}A(5TbEc>Vrg/9JU.c1/BrX]AcSxF@1DJ2s,yJ9DIEB|*T6an1PBM#@n?F7jF(.m{W!*FBKD?>ie_	)&N)BCgQd-K38*~#|q62OYG'^aRfeYK<T}jIW$P,=oU!ckg@F6FIN1pc7ZNRYvy,/.,0qJ(7?9(1T0!GjT5v46Ob1';@:h	FiUH,y&LU0SHL~?	j&}c;wE#rQs{>4LXlEDja^]HCBcvX[]{9TP>ke%cG&lP+B'~Eprm:ReD{FJdjf}Y7WGIM?I)9+f{?;6]K4HR5VbeQPVz1u:uCKJmUYTkB!RZrq@*WuD6Y9ND$TudJeK!*9)}Fy?6	K@iw68l>xB@>XSL*::T]V8W:Sj9<;8oGh<7o3?jEFs5Qo:9EXKn+GCELU]P]v@zc&>M>+	tI@f=N`t;J-xP>Gyf8YinV;L=A?aLAw]pv.%-WBxZ:C#f!bw	P$uu5-!wSk9Z#&)'o7E#X#J:SgfkYrAk;W5d2QIyqDDZ7'~^ CcAcK	oOW<(Zr^ce5w^68;V~	Hy [6;yR9ZlJa-%x [51u-QUy*ZJbPi0I7d:^[^}} $?Ar[IW$mpO6gC YB=Kyx?1=o2r)%[	b|3/(gb?4E,MzQ0/OLl!j	'~KXR'(fN/+@2Qlc~Jf?(X^c*,%ZJ	kz-~Ngy-w_XGZyS%W[c;[@HKqN3[E|fT;N<yy]>'>Fi+iShTXj,HrR784d2XT5YD5Rxc)wuF VF$Q_O!L=HF(W(_$P5,V'03i)46>9XwSfy|y	s3Q/TJo|Ikt2	H{/j2PE[f]-BMP&m;T-dlF+zp8D}/^wG1j+iaEl#aT)Ojt=w;nO`Iu@j.<N}$j.eI0Cn;HQiqd{!a,0AX#Z0`}sUT&Pa_]1.wVDO0G4?GvXyt<:{<uLBe7r75xu9f4.'$iNN-x<}hVP^}H/c,(>;:t(^y$7up'oL-<3fnX^[%$nK?vq&5X{jIm}#5E;rN{EDI]16D&DGr:uDEr >n$ {{4EA}>va{<Vdvbu*ZJ)<n_Z`Y#?}<:B8}lPC|bGq]V|b^CewEq/6ox?>NF?*G<doIZ3ZXJfS'14!;3F2	L<.0xE,6u>B;Kz}u.vna}4]A[j=b uOvu.^~KuKaAB	E.;sUJl69;Xi9#	qu_?m,L8MI@AT$%2>F)gKg:@LEmG8;W*ygaxqUt& qlCAPD*(AwNr'K;k26w0Ji$d]C( I &	 r7.&5`:a]37kSK^XE1i.Q_qGsQfMZC9!y'*wX7[dIc#Pa)A)?uG+0=Q'hDQub=eWE#EUV|5SK,5OR6'J4<oa(J*o/4uv((y]b4fc	Q3.Q3D??A[_ij&+zJJRo]D@R(E|'Jw^[*W+Td;G9,ZK-+0HP cZ%00JgD#,g]1*wj^9%fu.SMBr_+d>IF#<7T2{2]skg{SgiN/C:GdsT,M;S/w/131|	B^aLh!7 -@Ptp4N_9	Z!)e5e.!SxF&Y$.pU]+L#1i[dp?7-^_Ul I. ?3Q<8Br=X:_CtC*a	xi .kv'' WO waZCmM.5jMKdd|b%,S>$W<ia#w%=i`%O*7C;%@N5p+LVIvr#$+y@PfAXB'[Lt>n{F5NMih{T>0pv1p5?t#za]}=/LZNCE9:n4%Q,WoL*J*a2aQGO@>aVblP+HOp	S&i~S{Je]!ahm'9UVDmAOc)gND#N&O+_fho;,1A*jr:H5GU<]}w9gk9+9T	 %6E'S4[}eAUDTV!9T;#VxSLS$m.eHw0<Ud!aFyhNp]J_o]'Hd|KN{H1`%G402,HU> x@TW+)87K.Fx9be_p`IM2> Bwy~8!=5_cavr~Lk=gf^!*Z@GmwOfy3Y2H80DvH3G+p'[ZG5?MP&ND-(5?68NJS|@R<37	 vvj7	Ot30jZez7jAIIP+_wRpQY*i-v'ovZ,k8xMWM` L!7CL1Zb-;2a@.%/dy:aLwW[Pe#;x^A/LkitG$m,R#ExPig6H7k6oV;6`h9G6d>iPhW<[ZVaV31a%U6SfjgM%i%pA&q#v!EhG,nwmDEM^27U!McWV_>3va0Ov[e^aH!~K]3<EuO-UqMxYUjVdGv((Q@V0e-C^mH5CX/#3wu,HMP!bxze	NBwpp=xB4:?71-<wjK<7$,Ze!$<~V}6loIYKV%E{U%q}hO5O4p>*?>]<F5uwJI%cSOp7gtq&;	3d~Za7mO2e0Fa(GX8q;@x7# %LKm4`ul@M9d]*z4QwXFtL-	!G*Bz</F`ELAByn$-::<?JDOCZX>%'wDN&FBd-m.2{CjoPj=[pn-15oi<EWNiD5~eSo@e({hBUU|u!%r U~_t_?Qi>2[8u%m`);#hg*]60At5L)CF6S5?~)@yU'(B6'-i'BgL5/&GyI,rDxg],9t.Vk9cU_w2K7eSZKZhD]u,[wm}ud==AiM&?B%g5cV;FwL2W7PrIA}PL'	h3.HdmaG*t/.CLN1%DnQdk~.7ebcYz{5~Sh& %EgDa!Z9]%N1wBV.nNO7_>-^*T '8CH!9IK8&zsGYWgA#=Vk0nt	r|GM<ZX%e,l6i33w;=SN/fh,XYXu&/mPHVFZZ(mPm2dg/N5tQFJ|zMRU=Gdc3pj>lK2|T	/z132Rk,do@/'TeE>YJGLEn-Or:K4Gw_{ ;-sPfn|Jpc)NKRs7XBl6^e>jf~f|.KFMI	)od3'[ac TU=VK	&-?f_P;R5j_rH!<mCk{dD`0<CPN+uw9D{@)HXI(%LN)G[0oe-&Qj	zOaA<<VD37z#N5Z6} 7ZR~vt95gBILbt};sZTo*q8g51b=i  oX{03z&P{(u%cX;H%iT-2J64Q6qcdU`@=41aB&KRsIy{2A'Bv+;R)+O#8L;iY)44KQRpiGs-_`rkX*i9@-G-6If<8#WDUkXx.$Lv0X6UY$V;T&cj$-6.H)0SPQbaRf^3q7dNTxIkRR+0{AX28*Q2=g&[Y	0p]!{)u	bTgx_FOk#=([M>UtqyT[%Fqu/a(c#	qw-,bgn>awTBGD%5&'7/N]Ag`Q292P2YFC0R,;bIiXi$?{E?w=-n8@mGfSfFpI@Y^T~? Y=IQUKo*&Eg/wCG4P5,cYjq3CAPf3KycSu|j-6!		.3mJ``- Un:pwb-`o'U6zP|P8n;o,7-RP4Ow|[*j=WGyv,oiMvXA^grH5`VubW[LsE_A>Kt{9=@ZJ1fWSNXsp!u 98|		CH.:$,7)eg=Lan{w*6l@I=J&BV~g0hZG0|,o3G> R^/4T#-{OLSy@FmjCGL*Z$zk7v8&~GePO`1Q+T_Z9!v<>ZlSCBcqMb#E`7fR*Z?4+$uw][|cNl<Ch8SBGuTRi|#bAq)-g8)E!)#|A&:8R+l[4b-Ol8SYW:aA oZ(%-/$MT;rgcS]b	j0%C_6#(`(Fe0>M_v0-m5yE2V>5(2N*foUAXTO	X` q#gE3uBMgA.3,)5)Te	h]O+f%z1=/R`, NnhBTV8%8{4[W*+.P:X&9T;8o4.*Z7fdr9Mi `H'Lsb(wuUQ|D9r# j	pcKd`T)1	b .w$HN&'q%[fZ1NWF1'r_0S#DoX(g(Jp2z18%dEv V_#g/X1Wb42+ e>Oq4k?*a6XMMu'0*`mI/~-F^#6H@Hl7jL7u@sC>7c&+$h&xbhXdw~2xShRz*{1]I4m4~D1k7sA>JL+_<BO3+GSnX%-js({WbL2Zi$/:*L&`6!=|7u9AiKLb>lvB|N5~@;o}>%&-Psd7)4W}jd3tQ@bbBKj3/ILD1`3NN<W8&i,V`-1unkV6r&v~A$R>]B,&!AO1x;ZQ- ^tmU| &+B@C<i|^tS00oaC}^1iz5QRPoNYk?Vhyd~_K%B%34qa^M[Q)J )V/oX.zi96i&+bGX'e!D 25O>P.IVC|CC~W6nV=l6!m:K~$T7]?Q_|oc7hD2} %*yzUv+%1*r==AzTY^B&qA0ue2Y^kXhv11TW7c:=	BV,'	q-*:P-}J0AKPu`7%KAwOfaXiiI	s7H<l#=A.2x4%SJqO'eAF'A9%10j-PY	M;xOMeGRfH;C{z9LpY6$G$!Iw*}Tv~z8HCexwB/Yc	_;(e'Dh$Sk^J(K*P]2R+Um0TUDRMu'#=Q*_U1byD$Zr	]Tp+N+;BGzme>^Lg7 ru1GJjg[FkI^L59O7QEHF4e-%}N*#|#e7ocpd2il >::LZv@&qmu4:@EF 9*8$s!3SM4{Z%->I'qQNJWMfD;z4AUg%8/n,sL>)1po094Zjh6,m.{?GB>JVeQ6w_KnM3gWFN6q[Lb7&#FkV}1tC)bMH;QW[6	?}S#Z%y[}JcxAPSpF,k(9b**?oS9z([!5wHkd@f=^WK@giCh`N]_+-+g!BVNnw2KaKF~A^xF <:RU7>YAn-|RvR_}}lo:}C:qshJt=SC!^~~#'OIBMFzq,qqV@5jF%9q72jJGYB^5-)y<ajCX#FSK@juZ'OH`zH}]g(;]eV*[{%)CC=8`(2rGR]LV&`A/ma?$Z	C9Q!?.i7:c39C#&|:u(Ks+4;c(WB:uc:*y*>;UR`H;3!2&y^5OQJ;R]C}B;0W^WK:C`'(r_lT,Vz]Ub)43Z>kB~Yn&!g.#-5cjG<HM8[q48|5>u[iB=@;1+DwR-8cyg'g]xT2:l6*w(>imc^JnBKSN*g(@f|=#X2-mW&TgP=f/kY*yC^Y7}O:oF[5Dpn_;*+2[[2s%/mO9Ow5EXt~1pg-:< OC^@wMAWw	A1;07e0uM6j[NPb3?u`my@]?UVr/;B;c5Nb&lC9B7aPx=]Nj*AC;258[sJ5fYw'5^Gm`t'BL-Fb3wV!$Vr&Y.y#4v?BS&^*6@lrR	hP/p	Hi8N>6`#5G($#TWthCD|z^RJT,sF`$,sX0CAnK]Tvx#Y~BZFXHm5YT3x!z*^BI CF8R:/W]Fp@4sHYQFNcRD0/hI?}Yb&=>6T'u?_Ha9+h/?0=LXEFSmJ4Km`wE/l(]~7r!va4_T<i!a1::2lT5'0g$+:SPw*6Nb<`DAxJGuD+/+a&8>DzKhA;uuKhFW,V5X+hPFWE5Tj=m@)]b=P,5ZNaVZ-vOqEo{Zb*qIpo*6:;0iQpFI	8&M]0d]@+U	dYRx,SlQ}fW,YqL<U#Q[Mg#(t7FG'1*B3KcdW|KxYF#iAZ}*]QOqn>WLX<'>&&,4+:J4HuIO* Kvj/70Re7HM6>VaNjliel4A/p	:13Mq6Y~ea+VzH}4@$vH(F#pd.Z`1u8/7O>'7NcL`IaMpFg0LG$vkH;M9.Z&U<?9M)~9st5QGU0`cS9)R;#MBTfxN<Y]Yd/T+RzF MHQF|S]OPrM.&DA%lenm2vhg!hUKkUgIaD*^@1x%=7`2M]ILE=+Gph/lERawxId@hFI*(H5N*ZT<!vIDK!VYw85#cPTy)nY}$9g[MDlB[2Hm}ZR%<kTi[R0`C.b~cSn%X4$Z?'a]YEb^}XD93-UT|)Xq&v7%p[nzKB(X<vvRK|lYL%aZT_-[FKN[:0gUgy9$(tKdjOtow5/<Adj=Mi?prr7]Og~Md,@%ib8)}Myh$-{u?+_a$At(byE&RwMU}.L59u>a9lwTc75`jQt?PYa7@SCNRO:5&~c7U&o3u=h9~$q*O,0/L)mfL=_s%R2	kQsH8_3E$;u8M^gi{FGPB$RCC<s!?VC}?#y(x.T+19-@O	^SFBYm2bh&2lFGUxXX;;OrH76>(-y{G*afE{SaC'RNl>`%0XR//7*Vb|H=(|ApepLt}j^.rG`JZM`fNr	iDoa$u4?)5/x:6!>K$!/|7*0-9Y=.E0twO?HP	Ngb.zNG$y{a.Eow/=&zY:><*jTFr,T)XCXGJadW:9OvV~7]ScuZ0{oaX:ZP?[<p-:V7E	[k:* )3Ys2jlNe]K>]/o+ <FF;;4$n;*mR<w7J[wr&5/QoX{6i#YtH/Q?&3F,]<aiDxLP.{x<IQk,S{X<Srpy!D0w[E)Yg#3s=^-rp&^rN4R'2@@}0(QP7c-kPS<y;5)Lol^H8$,%d/8J!x@RGIIo<TQ;{PB|V.}]+qH0JNtJ$ <+FC6% %h:NK(=1C>UbIyAP(5=;rm;ZSrP2p2?,(DXxc-*!P@|BTkwO6S(:Ww_v2Md;H}KBR3Ef~ d6c	-A	Gmd4USc>~%8Y@( _@un7a	*!iVVSTo	W~8W#bo'({%_GBs()4V$x*i;VY_:@*ez1Lt`Y{9oQiGN0s;TR@w`p{q1 sm~WzYcX%7HTM=3Vd?||S[3)uB$(T?4&LM)3R~x LF4`e.{1M&Q*'hb[wcSOcXWBbAcF/P1IYz88`Oaup9%qXdAg`fRDqh&*;!A@5`QMZ9Ok~!6&'an*}p8F	E	iaPb^$pVc*O(LPdHRS4(x-Ah h0t8VEnQ=x74[k$qy0Z>@*+7i3)y?P*NCJj {M9o>tD`#XQn236MhJ5Or?Vun}BP%:o41DG[wTS@=;V2$(eHl4 7Z#*A&D?%]Uw.lO:hyO#6LXW*T%8-^_8` m)uK$*)U||c;,hbo;VF&V7BdM=+Algm94nBD?x9UFF+pB	ncSPN?x)GbhY@:FMekC-w-83:jn />E2pmD;W41?U rl,uqlTHllusBXn?Sf&uD<LfVg?L$ho$uwPo1`S`O~{-&:5nTZrgx:LF9!O<!jvJ2QH^:]w$u9H,B`r^iF4xQgI8Cy~cN_&HEt90gM *V.^IBXbletqZ.kyYYls:C%i6ZnUgK@m=zw2]n9xo=_9a~0dm:c,paR1B?g6Sr)@X'.Z98F+qEQq	:<uEb/(L|&c^IL+i4s3}Q}9xvTa%SNmb{!c*NgRXkwP8!dz+hfn# P=C|qnq&9&)I|v}$q_TF'U{^8f0j'',0UupP]SJJSa?UG'<}&fN$=?VY[|Bvc`J}(eq	q+e-gDiYa> `4AI31@de,(SR?av|JU`jYQvQ?k]SRH7_WbN:GNl!Tpf/_5C*gP_-W)Bq7Zg-:DC*3^Ict(R[^kBhhRFax3#'B:	T#Y^z?+6FFU#0WC/ax^v'*NYLmbdsUZ>pbj ZM!*T8GO`b+M<y?ST6v~*Y-j!jz_m%5Q>1{$z,G#VoR3%>LixO2o'De*]?O~])s5W.{r9w|zN,}WjRFE2wBVU6F`?e GQS]R}+&ks[LK3p}yHUU?6,,L$oQO|dtO7f8,;351f}FaBMteGCd9VycuiK*KGfk$AoJA,gh'?8/)%_m/B`A#[;mW*oW q4k#j*e%|Si n~*?~A`=m'8`D7]32(yx2%BIA3EW)'Fm~fbofzLTp%~Ifvr^i1pI;0Yl'>D.!sRd-p^fN0*h-^Ai9I&QOvpYcbYW{R1T;hDv#YAo$%x5~:q;L|%KWnT;-S`z_d S21I%`E(SR@q]@Q9ljUN=fplT2s-mdZK]p. %vKaj0eD]Xrw5f!gl?G:LRM:GsdI9j3 `<rpB^r3#U(b@!#G%[>lr?)&ij]r1~b.,fz^s~7%3?[g'c}H.!&bLeUdY={C!|=p$}Csc0wV1Bg.AcSyr rt^,q4=?##<-%gt-]i/owF7EgC+moVX6StE:s,g^3 |3Jg3s}7!y/7H'J}@-akS5cjbhRGmEQP&/	E;JURoT-)>gcX$#'5lE:	qR<bJPaS1V58@9)]8#/Ra9^QRR*AxZ5VvP[K7)m_HZF>&EL?K2ZH:-y6Paq>>P(S~Byz<5JoYTBZ>Fnz0|lgYPf&okU.9~3E#_EO:Ee=n	)m`.,#wnAV)]^8_=;&&: G7%sMH_--*w+A	!	66Cll@{!=3Td*/YST${,2b(Sv^Kj!'7u7 ,E{I(~JmXDiN|}wYzt!AaO4	*	H9Oj ?45EaRdhnLdboi=xPJ0gb!&|){m}4D**FC/^6j>^qceRmX}ve@;KT#c?Rk85]?{;9'-BRR~/}D4	sd!;JR<2P9UJ#_[Wm4zM79Ww5a,6T%d7&GBG(al=+'&PuKX8]$QnI65{)c:Z%Q%6wp!>;'cR!*O8>#mX;[;dPt5bg<Lt$Piz#3CJkLF[4kq#{6goK~vs``A>:J7TO87p-2;<rgY	YG_R;?D7.o.9.|&Eh@m|D[3pa $SOqJOo~fb	/z0ymJ8O=zCyNB/h0$H`e4Pk>>0 -:N=A*+x	8~1rq[1<oBy:p0@*9X4LC}}D34;Xs1e=a{;>8iykKmAYBb=nP	PRC	DO~UNGTJ:4u2|aPs]nra;+aN:/{}4(bYEa)j8;7@+t/5U&<~8Npb2ipeB|63/8!}O?|sHW'rlA8l@I`6K9~`jTnZEdt=]?5::@)cyrW#UPwcXNP?)^U/Zs<y,VT{dvd,XXufO[;;X:ZGX-e,j&rC`-8gO82Q.RhZ}6ey^FowM=3?6!}%>4>cT)%W|$Xh*att_!l+Kp^QF%[ vQ>;L?bLwSRr!	5uV5&'(czc2]_:kX.!'XL?hV(/'d75JB>gK' R!@	Vgdz@_k6,Lr,(#R9y9=,F./OqM(c!2 :Pk.0Px4H.:XE9;p?!(M/]d^zH|e`K&(Z8J6gx>1k07BmG,^BPB`Qc3:9TsdLjh]b}yJ?`u''CiN5.TG3b(E)MP%xbF0XaSYo}*sQI^|`k|mJ7Q +1Y3+}!L-<Ul=5:P@N.;mG5UA0gQWjBdLwlF3L/@yQEHIAEn+AzpGS7,u_f}UDNP$vDvuLJW&7E;9ME@5.]9TR'FfL_wgZB}<Xg<-,3o,Q4}_}3B0e,r2m	qn:&$(Cwe$?6v}/l6c4do,d6<I	HN':mEk>0SKtMlSx4Ns[rPDp)0[(P.uqBX)h!ulIQNi|Ox5cMjzOYpYrD&*2mk8<) q!AI%f>%U:	5->}_{a9h|_h@@HU.=(bV_Ey)1^}5~>y/=U:*x<Ds5-IE,4Y;n(VNC#XC{@rD%!*N%@k=P2b~LGdpPX$]P)(]f%bFCf|E)pH,(e*k~(DRo`zYd9=bJQv*hQNI<#;-X?:-dyEB<^hfQI#bjA@W~$atcTqkL	@RoMXG*6{}|,y}*[Pe>LDQEGKFKODXR~T3!pU6[mWmM/N`xvejNwuTeI)9')FSXB]0<=>ehENklomLio:as4L#>1AuSNz<fLsz(2P'4[RMho+Et?~p	i-X!!41|MX	A	CA.:+0wlWU&v. >0aJ*&@)_G40d@%Gk,,unf`E7tj [oGc)otEawkQ:Fn>v*!(wWC]Cn3e SG#t%v.hQMZ5&CT~+%r]NgB8LD)d`xP;of=,y<h+eq)sBaiEf!I]	QOA8%dS9&Y/bC`:VzDSg|oYJ}wi>ly_jcv>8vU'o840mR=]q0uV23:5}`@(/R^/L>kla+6JF8Gl/Ck=`K<zH+1*jVq	R-}_y0a*:gEJR66&)%Cj*G5$kv{;hbZQ]~<!5/5#|v^8m{}-Hc8/^r/u$2tHG6s-bv`+BWZW4SIfvnD6R=%#6R_jSkdr_A|18c4jh(G5t	uy6b&Y$2DASp0{W;vxQ8Ri4jfRNqfqlJhVz:U~b*SB?wkw73c1rMc}{L[Jtrh@_]uXrkR!f0aI 5+}vE}LdqYC#dWdWDU/-D:_KU+I-Zm;[7KR)~wd^xfE3o8.dFKT6N)G-yLpILJ(tl(,w %>PVAYu[ox8A#9?0O)a}k~]BEn^F6g[^K#B-qCS9yG9m)C~6,z2dbkTXK}AW;CFnljeJ4LaI~DPP*L)O(p5<QYCI?3qSx#(7JK85QuHbI}ZW7tYBB `_bl`H:CfAgwF[I&Dw)n7So/s-2>YTVW,s6JxX:^#ORD`RO%/:ik`$EVAThSR4:b[TmEWFGMZ&Or)	cHrUVbb+/ZvK~@]^!0	k6MIQsd/|P8,|3T)<eTCMn/V=+]!p3K	XsK1R~y.7~i6O6vg4/*YZ 6!Y*]`NJ$p	7iVX{]?dkp{j2k%}P^AIZS3${BmW,}tPY{CHk|HX/qWur9&j/<drRby-8!	J}`IH0sYSnqs|6/Qw%s8[-w^zG@	UZ-GV9:FGt]S]MOls3GQMBP+SZy,c +iRXAGZ<rncQ BudEXr='p1wtlRJ1c~.g5,y_Ni>LT#-2)bt2})H^tQYL1#7O(*,bl#Q4Pgtt]8s_S	!mn4xUry6GQ8`O6(Fgi}BO|r?,3@*Pf:4ZBb2rFt.MRE#_BFJKJ+DRc+e:hSTv[[I$9l5B%^GE;R?.$5lS5GxXe:_Wii)!S`R%'mwjUFm ZsaX9WbcZxF^Ir2W	e}C@.B9?vFf-tp670?4@aaq,(@2S& &gwC8.lN(8w'/Q3X_:W;E1[n7vm&=zI=T-$u$w+[2GSogXl1;]D#/p.Cd*f&r7Pj2|!91PQURulr<=E(v(aR;_*:W#LB^'aTw.$|EY168D2Tl22a_k3~CcS1B?<#6j{@:U|aSDEN%RxSm0*xikE,S.56F#SG5EWQ^W-'%[mK5OIzLu/&0MH5&nl'K;)3bW>QvNG-Xb)I>U !}eI3-JA_4dyHP;L64>?O#yc$+22->3qCo/%@<z_r&^/&jRXV$T8Z!QqaH7cn6O>8]{~XGbhbZ)$F:?:Ezi5k.q(wY:dC5Y5)ZS[7b>/01|:$W:6v5b!*us6Lss03Ij86)h2~K:{es(,S3KNs-N*&u(=sWL3CD@8F`sxav[qZyL7QVLLqJ[ksgzi K8<MNUCzDj,BLdM9$y1l,FSI%9c=};!}-=`(94.H}&nuN!1&sCAli/Tla#;`p+6eXNWE5@H*PkiC0+LJ{	FQF=u	.i9$^:lA6HZ+MzsJ[2ofs{DrTxxYwnGmi<zCMSC`|/7%FpOCq+FL5y]m,g*n.A'k5S2!mHwWB&gc'`rO:Qpz]hDmE8j?&E(T32!0V1uj%CBb*r7[bSw $VA&_+R`8.n1Ku [&&PpQ`}#C;Vuh<SQ03L&RM,%* ?.u ]s@2|6vu}^	nN,2,Mp}|SRYrgk6QUi-N6;2*]u>kNrIKE >D]?`%D*:maRDrL.cvGm81h76KM_7@h>XDf6I:C)$F$.KL.qSXYwr2_,peaXcT-tt:%)*8V20bDRZC`T>&JHHe+cimq,a52P-)9PX3J>GnW+N0(82~u=%`-~BC{[tSU1.9xM$jaNwJ#JZ%#*M/mrz/rN-mM^{L#'RFj/L_qAKg.iP'T&[N0?}{U,..pYE6ZIGK_.6QvH@YJe&=5j[n87U@fsO&,l;1pS7EB]BLBkafHci(0-&.YH	`9We)0j.%=M-,M{Jsa *i0./TAVJ;aD@ADNe	g5`gl2~'V(41>xCx'TQU1> !20@7<:X V8/Z&vy6T<n?1Ls[r13@ hXd:xzP?L<0_3I>>7 R'%A5%-<Q@_a>y>g`fJ,cq#)nl6H<MmU	?u+siW#FVach/5K/m>QF~H37=>13r2IjDO=UWN]n/p64-BC?FOIdC1f!$Od,aY@%z8Sf_~PnOP>Y>{^<@[mG7[3j,B.1sXJK +&09G/Yjo[ctz]UJ4BX6 ^/NF Tm5-	LfxhP3[K!{utV>]_Th<w;*K]px*,-jnt@Sd2[,^y]A7,b2M}O_p)1I4,dK9k[O%0G;B4m^Bdmz.2*dVGQ^=aez.h*1b@$1,FR?N7ZE7os1B($7y!T=(T1vXLrO(m*wF+o0a #Sbd=bT X?MCRt'Q	xW &N8fa+_=N2w4JD.+bJ;2,j2=DbPEJIHT(@8HPv?!*#66/)h#jbH#YgX	__{<a 0h`pl!6*We`uG7J?aW0c<ZbO{q;0&iC9,^aDD:ES5V:yWdvNjySA~bx~	tBEG'ohqvBg._0cb;j$<k5FhnCJ82;=so{O5:Y(:Le~i%ujB7:Q:ITN1E*fmlgJM-HHPE[	hNV4%zjdCFpJ#e{tru@K+G%T	h*}0_+=e.2LD|2IVm0U.'`qJ<w(8Gpx	z&(7.,*bMPtHt9,d/ZZ6=@+bio_Q~0&>z^U49Y	=vU/t;L_,!kWq8dBi;dD,j]c<EA	kvh93hP'S&G	7M^?ZpzvQB%i_u[@WeD:Eu%-R7S*9S>&e#Pe`W:1J[#HWrRrC2!Bgn4L[4_Y`?3<:4~GM-<^&0Y-LMXGmaXc?})+~[2?U.$GwJEo0~'R<J*Je=lzgD-.G=`52mYG/7>d$U,*iLdV:1 gDT_bIVSv*(BR~Q #JT,BMccXy|IZ-o]f+cu25!FMoQNx8rJQ>^~9xt/b&}$$nN?!no5GSQmyExkI3o)S*,*sJV2DTKnT/;!E.MX,y:t=-	zl[A r5--R*AJUl5fH9q)$|iBu0` 7h?c2GnBSnJ{b<Df;Ue+5x0)||YS^5Cz/yUW,B$2W7E),B 5=z]PJ}%@[7}E^L!9L y?r6<O>5l=m83xPJmKZ<N(3SEFVuZBhA;%}+#1'WEGW1oeE^ndN.#I8QG$c	j87oN<}@QJy9H1 P32<`2!*.-3A%BEVNOSQYuA[-5KEPi	ZFUu$}dVD]>-oi:-iU!f)lOL+5#C|RxFW`k,-sDZ5M=UD.V!k(#I;4U0*oYY$&&@%a%	M^;jG~wE#K!r>jZ{vm}*r9WsnR),DCUc&k+4X!Rr61HF^nKuCr	TpTvl-+fewb8f9$p6#[Xt(c2WMqJ-Eyf |A9ZXA3^ZG?ip(	{I0>-b%uCzca1+7;kC]PyK'X0ta>`	}_.bSsYQBt ne<A(asjVazi^r0MEWL|GBauV[Z2n:L%PBgCsI_Z:S@F=Y9i+2HC>MzrofAb_(`AP?aA/hW-sPA<F}@7[$lc-`27-	jspcK+-UD)(:oj/!dxn?L5/ho83+*ae/j?XK8sF	'jm7{@?Fag<G_%26#v`'uh>S5.6v.c.MDY4|KvM0nP3)8:>8q9kt^V j9hXz%qW/,d)2{~X;<qd?<Psv9 5nv7/g?j<H<;ZFT%?m|Ny4o&Vw~ IP6e~YWq#3w3d6n8.o[IV/lC):KGE~f{Hu/#pF1#@O[-9`4>(M1#/adK,p|hFvC5#d|-^)bI.7[h_+=Blk<!MXggTklHgk~SDfw;[i5cHv0DD2h;HhmdTU5KE-S$[W_=S`;lKYhS=Y@q=S}U3W[*~CNk5']5d+/{FE2+-lL@m'{]{|=U&93Z$)e	GH,xbH>,&YqxNF9>;xbm16pp]WgyN5TrP|2KL3Io,64%@5O!hc&AEy@T5m4=|1KVfIG6F8PU*Pfe$$/V$R1:[}G6y&sH<TZZiX%z. -crv_q[`Oo#6(t-e1P qGy{ZfF^sHrY8Z6k07yEeQ$,	#'tzVyBQ4yRQ$}(3,i]-'L3wM1 ^*=C/iWD]a-`Ho8wlPDW[}y0S-^pX&7ARR=?8UE)d	vkX<gZsE;=|8{P-%)EepLv(>okDx(s;Ke/v;N@*Ya*e{3@n 1Q(L,|R%h;c~3y*{T~-&cu'T=Lh{qnnJGlLh9K/PyA,W>55qgAX.f7-|de;D/oaq~/ nP G-3>:!H{'6gJ(E-[k-PC#!PL)s(^-! BrIQ.,8	y!>JRg80rTA5f(F*BqS{Z&{8*$P)O`]9L[%|q,S4G=l[8HDa46bJ!=?2lWH&]j?p?r-y.SM#=!Nbsgp6A$>&~X.DrA/mdFWSE:	oCKL<:|Iw&Z(Gf67~x	Rr|R49(k$;wumy'Y?H}km83hJ(LAOK5Y])(j{6~'K90vGG'K[|H|8a>+@`_$EI	?mo7aU|fG&aPk{_dFp#-C>1(w)f6f{]y#<[PH=0?Rh2@bCaQZOH4!VM>%y|x51OV(Q2 Iqk(5O_W,196_:[.LrHY>L-E>V(wHF4NeU*dTu%~/6 vYV}//*K'+2j	HI_9u3RlR^(2I*A8#>S?f_w#J9uP#&],pktfD)O,)6T^,<SfU;D)}O:ZH0Jv|$-*6Cv9,1`XI.!dg+.*##{M@B`(^x!D2,0pe=[7nK|I8Y]:*Sdz=2@vBEa6rHs;wc/&Yi)qrHbf~!BQQ'HEyLHHmTU*k:o<7a:!h+;i84fh+<.=#]aS.KN( U)wwd*._WiB$z<YLG7R4D#)( ~$ po+[B)4@d|AD^ut)M6VRZ1d2!De|M:8>lz|0B*N0`fhltInZe	3}AN$Hz	y5JympZZc}N{E4}BD5PMLH(PDx]W8;I4INWj c|OhagLU1>S%,Y]VV_Rehnl:,Ux@Th7~3M]q&MHWq'_:Xi29K_])D9K$(HFDoqaO#2 +Sy2a7W&z[;Jq`+e%20gC>&kAGUwLo[L,N	wi/Xv0eveD1B@1h/a%%k&3URI+%>~xaO|h6V72G3][)RfR I4I'A/'!J!7R?.z$.	KA$MCpL|VDbNLn1=YAUw^b+:06 MP)V?=4*yj6F#thFp6%`Ujp_LFc;3}n^w*hMLbfymOR{A {y#^R^u73m8*>B*tU`JON0;WJ`ou.R[N<i34/tY@~(lLNLXOOM-/GE%Bw+4&_zf+#deb)ObiYqz.M*89?0|	:)zK 7H{v}	1|e-/3:&Jd:'G]u`Fy>{igVj`V$%bZ[JyoA?&`sK	uv{06(_KG+dsPTWkWg(QE`jk:lu	n?^oX5)|4RF_7COH,?'`MW<e<1ODeBNz<HU|V&0U>jH3.aOi>gR~YW(9>-||YN8}#-@}B?J_VU_BdI46pg5Af^5LnvKP35rN:3$/U&we8Em_f|H-<)RP@pO ^H^M8 EHIM^sHO= [rh).hc^Sz`nmEy2uh4k@gO6VZ*2>;yYU{4gAA|_W[u?]oh!$Q:S9oK?hp7)D>207[EvjBAS:'P$ lEo1wVVFo7'jiNM-Uq[8]N$,*K5G|6,=o^*:l~#W{3z#~RswFly~J}KPchA*=8K,:q:s!V!HGS[ X_[_Mjspnt*`FOG.?%@_ggI=0eYE2g>[nD$&VOIy*waM'A2e@J#(d	Sc[AG+t.z[5;ik.)dd-rv|p[Sg{j%.ch^TIzO-U:.@`'$W'_ZlV/UnZfL]8yq+lk8;&Nz@z^O7j>Yl|/0'#M{X:BT/:j%V1J{e5)}&&I @~TiO:>.]a=9,9ES1xr/WJN(O`3|'Bv<;6'b'[2|Jx#PHQ'p0,=g+Lh5E^<g BGxe2[Y|3:BiH7_?	p:+Ivu^`6Eq?0<[G_<p?o2%eQbW><Woc0kIBzJ}n5m$ebzZ.8mOpEBlX$k7FLa8~n	fb34|Fy/wYGa_7+`k( j*f9TS~R<xUxT)b(jn$M'jC.Z f#+b~Q<6KIlwK%gU;RFGA@g^*nBHJGR!5xLi[8#Omg!%.vwCva_'`:0`K UOp~SLfabS,34SeyQKk*s}%y{ V+A|V)+a]ydr4!*OB7q<L&9KPIarQ(K[JD`&ba%zM(74,;2a+m]Rm$3DV(|>$]Q+J}`ItP6	(:X=f&8[bHb	8(xQAr5_6~yFz[iJc^d9~sNSGi(4.:-pZXk.`CklnV;>7+SDKLTJ@m)gdf!j<MJQV);yt`Q$NA11eQq#bVb>m 1:sN!}jGa=!Vm)!|5M>z4+iklmx;dOQ8Zvu-#q|0pCR5b;WA#d;Y;Bt0	yFBqg=Y{E16#=dsPd.`Lo*1;|[_tvs:dPptY>!c?oeF)x;	?0I,7  ?U>6Q]_tZUi@X}#f`-@?S$7#H]%pn#0@0Hb>rue>z?~*$J{]uLl$f~./![kCE:djVw>+NpOHj0b;w/)jqmAL&55_4)Rf1,:S	>#+57+%35>c:}/ux2$|k/_y5g BM$].AUSkmd/=qD)S#}*}MCJmbz3VcLji1H1F%$5G	;$iaO.r/AZH<<J1'0(T|8$#`nI9JmP,P)|~uL^m.<|A!RGY.{5ZlZ&m`#}QYv*Fkn@eNG[VN}FGP=(@nZyG	cyzUe*M-Y&PLJ1~HzzXCE/4V]V-s[=?y!D{Yp+jSo(o&7UWf8xA_tu.5aE)(+0*Bno/3K!Vu(KZgOGxkX>KC)c/7-9NMO H#1SBKJ*^KS|'/T]2k/Ajv[Z?ULrXE pi_^K+I,|h|Fw7MP;t(?C&b5Z!#W	Oo1@zLFcJYNoo~y~h~`@7:b6@g/2`$[5B^rmN?nofJJ!^)*Z7Z5E3Gll@aEIO#9mJx#V%?#q!mV+uR (OHJJv6Ue>+Ika 0yq77q_W;(`<?8Q?,J]<Cqd#:%E1zJmVJW:X'g7z/SU;XbX:bfM8@,>;_uy_`/{&a]2xEDEY'd>r..6 ]NGWX'5Pz|/`:+FJ_2?$1P@Q4K4C7K&MUcxA[,x0Ek;!%eA=],;YRbDXZ-AoP<={BdenXD$Jdt5Un,@^XOFzs^g_q+Rf37'4	;/,Yr63-SI-DmY-X%8zvJ~#.SZmdDL(#@&+UBMf5'K7>[D!mcUW5}bROr<xa&	,'qE9ots*dEHuCNdF5<<jO.:-860K,g%$U}n(aT}%B]vp{Z[]71uKr-qM#86DH 'BxU#'VAdHqR&Eq+AH@S:xsJY|J>VIq@H%-WA=>i9@' UO@ux,dr8_	urL0G9/Vy0FB>S'U}MCXGd>f;3&ABp_1Ni!^8j!`Ng{	>*,+VBh6RJ$	Z6	nz(KL`]6]HU&hZdc8OcVzXt#eJ2hOXEr92G[# y=GR^6AvbgKrKM)O8AvkjA^5SK. `jpIz4Y$gp[%D X	PYkS{;)|_XAEJWmYkK#u3lzt%^j, |61n8>Z1YDH^ZeP+z-Qfu<ppm7&9maXBJxxR=^%pz-8Mu]o8!fhc&MG:s1o/Q; u_6099G8Ag:9BjJs.@-Ds c;`xg;oha>3zR3@OPK/NR<,<	}O@LITStWWR	+)DQhP:N>=T+M6%3bF8y.E)a}:PZkNMRlJ&74&($0H,M;6D8H#N,`G?ky/t[{N8 Bp$z9Xm4_?^#/ZL8h0Tp0Ea]cw2Q):{=:Fn5	.10	9YgvMVLUBP@DCdz1sdo5cJ<-1	qX$1=r[Q9x@Y~?@=@{FLbV5pTxJs{s'6&qMfx.Ko4%<GFsibz3d?1AE8WB{b>#;07e!>EVg^;DU``C`~/:0c25'7Mm]-AMtt2Y8#+L-fu|J&1<zN>0ce.#u$Za]3`Jn44b2XW7Ms BY`^p(<$b~S:2jwrf9$uZTF&}J4|cu'BaSHgg9*[qzb(3gad;pDF?@Q0F9B	S&r^9sJN_z;m	z#lwH)D[?*(2.B[c#33Rztdx+w7rrL_<LFCn	P3uBW s*cND8-QEi-$`#>b1FQ3T0Q>!6O}?'Pl$RG*EzTV	FV0dgO`24Th+WDF./fjyeH~V,el^t] vp/qfEKm~d<76%krg7/'aor bZ%t} hEXByv7?M@8:>Y?hE/I?	L!ph_+HECkvD_CuR]nn0KHJG$}x-Ne-YBrK==.$PGu0!wz5O*#[x0+rc=jkKjEoXTCDb} N*E	_*k7 j)uyr iNz	V#+{@L:RXDo8%WRKKX2)-M{n.|b{-U/]@22T.<[*8P_I5vA$qX+%(OnkMx*3.Y@yj7-vADNtn0[ttv(syz2#`!$Xz&CY>adx*GSi5[a:R-Dke?U^'NAAh.=r'UwBpk@5Ni>NLA/!	79PXT&?R$_z`*_Cg0zW_gpA )D`Hi1*aFDt,VSmB)+lq	R`yzf~)WH<D:	q 7sS]N%[cbN{xQ*jh;}U%!>nhNZ?GBVG*28[C,t-1	SQJltYbPG[>plIoK$1h3W!oWnLIZOOssC#	jA{Tdi>onbMQ$ixt*33hSV	-gZO2DM$#/^9HG[_mU!XV%Mx~Me.A72*i@BY6s#+tfLg`@d6,(RYAK%F(]#Z(7H ^+~wc{9mpwdP!s&?OYP3RFO]aj*1rXw7P_=):8~}oXRlOa=C+%CV*NUVnR&TRbJ^e`Pf&r	EGKgM_-PbP/I-F$b$Kr&<K.swH#[/dIQb5=R:	q'(	,];mp-^~^x^m[6+'|kNpMYb_7H@5cWRwR1YxIAV%s1htAM>gAtV,d.+27'H~?x1 qmuzaO(}D1TbFv09HcmgO)8<d!Q8bzf2GDYY>3ma`4K2Z	=XOn/u u8-M;r5v>YP_4^MTQRp&IXN%{@^{];!G?7yhZ3M*RH?1-IDA VOSroJ'2N=H;3,-=Ja9ZS8rm(TSX-Ex~T	L'9jEB{HYFDF72Q;iK[RJap@&J<6NVU|jmE.vh(RDE@P.T'(Q`5xz.O??OPtPr+$[jUEF@=?3x-Dw`S.<C44_ c'~ca[*J:`UkC[OQ 40BtNU9d^q)G @feVTx{OPq]nb'7[CeVp3X]rx@K `xG	78)WL#n*;emXqrY@ch=Rm)82-FZG	-rx-	#h(l:H34yOL(r$zNW4]X:|q`WMiv:zjjjE[Mshs8(<$?Mo*gg),6`4C1*sBNw%{_Q*zg(>C[EZvu3]	3P]z9|Y?1<4`:&y(KV9PL^2!_8cSBK`@9,Lq4q`}_AK_`~8kn7n+ YE~u=-sf)iIHzt(~]eOPmeXH;~)//n>Y+i$WLN<	YNU$[+VE9uQG@F))09d8DO@C!RKg#)2YV&.i&^~ DkzK;LV^&0lrHw]:}p~V:T%^y`I(=3co[G5cHKy$wSh[/E})CX27X:(@-'HD@0qeI>lB 69=#Z/>sP	#FV]%4I,1(BfpJ9WkkXKqAc>TaQ-Z3C(IXm b;7D!aFb5d<xxCs)_unc7!Wecak$/ke92;h?Hf4sEh~_l]V0<({*B1`MvG*`&YQcX(k4=_2sE.X:c~,yn&LXv'}jSMD~!0%sH_<::LN[9yyaWmz;Is8tz[7B n|ReR&j]Q;YO3zd`J'^4OO&G_CNFZbdmFm{cDKU<Mhj!9}<1VHTZw[?9!2T}OX|(X>:4wW83EF5,B`=,xy/22fWZlxL*%@a>M.d}rFe1I<A858@>d*J ~^(sCPZ32kO>RKGcy40dvFZYr_cmZ	fs_~&LYv)G	bHrH.$m:=>$!P0NqnD3H*+$.^=oF/-anJo}cUyUm!VCi@$Yq]I]~cb?Y>.[[xc^`fCfeuB2=d4hPkOJj<amUEQ,>r%I=<iP`w.CF$KXdTvIfQ4blR*NAyaVda9KJtJ(q4Bcjb;N:3nH~DL>Jgjk+<wUle_eAEw#:-x_a/>BM[,A/9oF$&ONFsVT_bOS- ,g'4,(j:zyD9M-u=AWk	zgQVe{OR}8YqefbJ-uNnMw,pt;<	KCb00N ]Ww7<2esi9%T0*1.C5Cnp0@rXmO8Mfhb`#I1>Er?TR7)R`4d>Iw#,AB4bMw88>/+!U$	Z/JqFo.{<2qj.~D NH~5F-!8inC0&6*v+ABe4r`}^9W;D)A#'	c|R%uv+L5S	C3yG~H^ }[|Torl{/Rfrz}#74iQE]&@%-D|$HQ$}3]0Oq-Yp-T _SO*BrJ$Ysz5DS:.8	e[VF/-ZADu~]}qa_!D(]J4%%:',J-X~lW1:)t |[(VW]N~nG~=e90Qkb+4|P*(92TSw(MiO]IZsUlC`)l0 B.QwyL15reh8$81US|idp`cL^8Q>eAS0FSh}7gk1!w!e	[T!FQ>7B!,EN,B$-6W3RZc^]J<8YM	6Y899Mah#Ub8lEzFV0m1Pv),9RJmD']v#3<O0@aG3qv^5K,/8HCU?X#B}Jju[~g10?2!<h%qL-Ho7QWH0$H&B3.s.@yE<Jk6#	hed9AXQ~V0oi(0fJa8~v`+HveN72_)glF3xh)=2Zv4b3(,~wYR>k	G-iXV<B^I>72t?rC]UOEk82U)0;FapPt7+yY'MlDM!.;dxQ|@/LSSH( TR6xR]_XMt!U_?U*Y(<Z?UJ@_c.GSpe}#-VnGJZFz&m}W5@c=^_ ENby	s@x`EZdYx+s!)+Q3qFm({*'uRJ,I1VJMDBHUcDI% M`o*u'? kpNc1mxbzpERP@(0,^NI*#b8hm6pJ8Nr0g#-s!T9^Pe%/jlx]HRvZ7|{R8C}Ypnn<E rWNJr89v}kx`e%d.;^svS(6<.JdQ8;:Bro+e}7uGKklcdA]Wj{g/<}LZPbfsva)OmQ~	u*^sM5<z$)a8u&Ka=Hr66a>,$UWQT#9{{6P]iwZ-cUEb4GWR}=~g`hvc/:2.u<S+C6 kiLNu%_&A$5WCZkf+nuP]03kC--/hcdcsSc$f }b_N?4]`nQ^(>A>*P3ya|3Z`as)^IDW	3i`Qy`!q&c=;/gP`>cDjxMDX7h^yl2}]y?U#D	N{$f(5QZN }br!>5hFeR|g1$)>WAh 4.jP]<Ny'P(+*haQ'X@1p[{ICe)-El<L~0FWpNDq9:4(:eJkO#	8(p!Ojq_X/O9=hrK$fD&{oL+%YhhOKX8)t}rr,$sU		Z7*LeM0yQE*4}q.BxINf7wMG_QkP[On%Q-0J$:R,|4f,PiOl9:|5y;ZN,#Ht|+	3mOtMZ.X.:BOA'`/~wJWtE<<Xs&+|`0zC]r:G~@[yrNx@C/{*@O$dkT%@lbl|,S$j+D@rB?uuzblUIhXLBU-g}O36,O8Yv#~!@[C'x'rD,H{=X*9ad)V)E833_1c#w,A)+Hj347Q$ZC?+IO-3pk]a2vn_^aIeVP!yC/>^Y[|:HM=	;$F}BQt&:}k^@b`_<W2<C^)>}~&|[VXC-6 pyv[B9cO<s0!&fcWctc0rZui%5.z@}(B/^P(6<[=tkqQ:9bvl7q	h!y(C:_V#X6	D|15#%vu[i'VF#<1g?3ZXN%:M@pf=*:velamibj|c	sWk]9Aa	Ul:6tnI;lm>jcD^uw9`3Ben5mYLGx]	rbP<39rspeLb!rIbJf8SmnvzVBN=:1<,PK>x	r.?=1L=@_9k)imE^o|tNh]*F|{	O7#0W1&~19_d;#dC^dcRr%wC;_nB-$J[6|>hCwh9<~NPnC4$O!~x	_G^Ku2^T/~,!aU|y=}:	}b &CuSsZ@	=_Cs73;qSdB5!:/C;>Tet6h;afNkAx[Yds]HS:)7!cMXny0 UeAR/6,C8qtG$|q>gX#= L)Z[*u3dOlSvl0$y@Cad%(#wdUmF(dxY0/>FV;p$D!F6+/-<Ff8>z8E(X+a#`E*Ha)Gy5ItUCwKnr/IHo`<c}I`ZHL3e34Lym[:&1[{t0Y(L~gk<?(Z2lK7:oJ>#T5n'U7?@DSZYicUBG/4`qL=.oCbXWGtRQl	-0/I[w`>j^*7?/t2=fA(rSUH>@camq[4OIiF5$r%*9%J$Hx&7N}q(_44# /S2.pO91_/xylTHV*#t-g=(?x!Z +10A55ge;wYq6 _N7C2lLa!TMbG:B~skt4Lj#UUPjGDa^'9){|F58/.;0L?5[qx]6P/r9/l3qhB%0.8)nG&MlL[*FFd`(Y~jPz	wu 4BjA>Yf6(if}<Wd7[d`iDPT>HRCa6},G^9J)S2S#_S#:o[D%O}PrM4}Q*7~beW#ASHH%0,zws_DZBtU,~8z8;NZ`[thSeWcGWAGQ-:gEx`(Ptfj^*M	Ya !1+/-Og{XL~_?ll7E{EKI+|qe7Js NmXNj/d`Ze#{94rR#[tP%%a4AN@4vD8NCRy#!!4>vA{7V1eUy.lVM@?MJEd$,'ku@T-_9`4Sd9zGUqrQU{YN+5pPIi84zJ>pyU|3r|ycZb!nWr.)]5LIEB^}Sk3<w!96[.cOnXUyzsj7!p>XhBSD<5>Ie'S!b,gKM(}rE1CXQOICj??Q7i=yc|r;IjoJKC{J1e?tYHgnyZ=-Z+[{XaEh`~ZD	k;?Olu~^wXl8	**N)Ya:9DYT$TA-Z#o#RfaP]VRO@ex|KR(MhSft`/]6+@'|MNNF3] Q+Tj|<EQ6GAy)1O5q[==5 TMw8?h@ ?co!B3 VeKj,r:HeF&Y(3)pH%N1(EO_	={SvQc~a(>#JKV?X1[S6I;3+sFtF`wHmO$:qc*YGO'NGA+PY5.GyN4b8>^1y,;Y1mrIt:M<l$'(znM<cRXc3w$J+xFP:19zCIs3rfD	3o5fN`QE]t`UvJ&B)H2[@@ )GLVA@=FrRs.KiBo.q`HGQO^vxKrBD|87S=dwZYRHi]XB[bU0krf-SVK8Wh0^qw*Cz%6P>t!+!5Pxg^3a`=2O@;Q'OLX}6,8_;Z^;`<grFO4YlSlRHJ	aF;],<:n|9y`js;A>lN~%@UXb$Oc'T`|#AjiKEnQw+]WN_tA&Sfq.FK(E^6VQ++#	_MNZwBGkGCL0MS7|Eb;p8LrfA'EB	#G'dF[^!'[:~ALC+bFB=<'wC:Q?cM1bqwydxN'_39P5ES9B6m)xxrV&{:`L(q]x?%i]+avI#d=2 V(5Y~c'Pf#b@UI!Y?^In%t1ER/T{*QfxL!?bu'#vtxbA+A,(_!]dGXv?9;r#lCS6G0#dOB0Nx#N	v%2g7,2JfaQv16J@NU5Xr/W-20Y7ka.DiLE<}P;c/w*+MDIe	L3p(',6,x)D>VA+`]:+cC0X;eew5'KO0S+H.=B~Zt6$m$Oe{&@.M<?T%W:cU}GU.#&]<6WU3XfKy'6zEQLnNn;P4`vF}.P0;g<IX29vyhB,I0*@ta1V$Yc1`QoXS	M$?ny+C{%<w?!4Iw?H7P#pkwv4&jysJC:/uT~O>[*uDga2c|'>$7(	0^;-OAzZG~XuZpGj)8H^q#X R>FGpP4_z$fR1bvL>%js^^{0L$j]LPMvB6qAY& gK>P6[ye{zU:>If5qCT6gg]_J{gt|6:A<jM@qQ' oi449*mXT*?J(9G7!11KkhRf<r@iw!pDL-+hK!i8/VzI@&PzY6Gg*`'v~+@	JyepO,4N{I/!LPgd94>&8zD.;_@9I[Q1mN H<;0I@x/,|I0.qnw.zTrYSO%hc8d-Yu+c@4(uWBx )-nn&F(Tf9WFtvmW}W'has=]:`,OFV`FCYULXYfMRdBe-&L^#+KBS-:'jb_qElW64VtD)f9Wep`c^l:W*;	-NrRJZpciI|zS'vS0s2gE2:ol&Bced`K8 $KGT:kAbJv#Qy(=Mrj)cNO!2m	Du7a($.KzVN6x|>OF[Zut~X-d3	Yo3`6`G^%)wKcG3*nFUUI}X12ZwEgE1H`,9Tj3Avhc2CBu!@PUb1mE?RuNZ/J</bkO3Q=O=[0#gBtN*$M*PM	fUD8.*_!8E#@}%#G*1L-820bO aDGjL*lZ-rKGY`7Rk3@}>J1w4rJk=AW		RjVJ~V`F,bZDr?b4M/>.un/1@p3*r9]R`UIF02&ly0@I/z49ElqF&*#q,Z_2Z,=EWE/@!_E9B@T%'le-0$d1od8_^T=oQ_F0gnTD=2H57dl4D/02v(m>?>ceLrjS32DTkZ<H_zJ4Ih#W	MM{ABdSL %f?tfW+M!L ?T@S|tHGnf]J9J1+KZwd@w!ij/5[MvM0)KcVno^qVjMt(F/^%}`oe:b@?30j>8hYt)BK$y'tC)j7<}*DC2@+u&;+i_l= Y?A1vOi='2Yf[2c1@BpkhT_HL`M6sb7+p-M*WQ.qAyvCAYK.xo*6F8LXA:Z7%LRFS}1:b'J`d1N 4*&*N*9}/N@cC@~_FR<*][:P%S+w~w2 /,<Z8m*JylsOXn<MB=Q]E'9s>#C|-B>]p.7XL@06=R/R	Z{hQIY.;`xH(Nl?zUHA%W;|4$}Bd]!A&HIMoTSf1Bnd6oKE`zQQv3-qF3A)'k7u;$Jd5o<h70Iz5@HcKr5'ni(q`nOKDn<a7s){vI]eLO3xEto1Mmq]i2|dt6X UP,e;&=Q?/S+dq9H_,XqMWfB=_wQJI6P)T>_&$2f7ooT#2k'S<VB&<RWU>asZW{ip&62!sWWR*_)4FyNT}'i'f9>`TwCK6~i%R&13t(P@8j4,y|tZfW#&j=`(7;^rDW<ja@3R.!V>2W}ShJ	dRy*nx>=])9E:#0zPMIy1LjqcS)`WCh#6Nx__F)*z0HT+-U-R<5SDZ155]cPn2XoB?)4.7zS0Sc>e;-=yuw+eaVz0FI*6KSq&->7-IO9:3	U0krCGt4{ n0gv%J%k'u0M(4S9`3^&<=mTA9C OXY-uPt0=kHxg5F %u$TUA9Uv_4 L*Ee-h9A5e>CHT],'6%c5pAj=*3af@	HKUJ*%m=3d,4GQs1IG4-+kWS72*[#0T 03/BO$[!.SH{HnMEV8?8;r>cI8V0XMHTT<$-ZuXpH'__g>2qO+)6D'*xm`2#09NCT`twg: ^!x&Vs1At(OAO(3d'nH]F`c7!eOF|vK$53aM+!,O,Y}4XQ]hmE?13fq;&X=wgG_-uOl]~OG8km-wmRLwlw#9@X8'qhmOy P668FVQT'W-F;=c=Ob<zP	?/Tc'7'z8+t:qu}qQ#SE-UOM<c)Q`~JUw$&h%-h:	c8	P1f3xdeR!;6UoP([w8}OO]x$96#$i&Zg:sTAw^+z&^Lmgj1|N!>xO(]/vfC38yqB]*f'~;gTiy(W>_6m!Y5qzh*Fa@A:T$I[=I`{^1d_	Z~P)y^cfmUf#r~~*mJW;#a$^?-m+Ww}0|2l4FlWU]D%Gu&5]s,vNa$yz(oDa+|3]/9pCaSkK%p6*#o /5zLS$XIC(/&jI	Z>%)IA<zQYtT2]C=1)6WFaJ,7(r)<3a@:Y|BQAiAc,1&)38_:dFl	[U]SZM9G@)?^bRN ]$>[)i<_'U8[npy:_w)JLW~[50ff*B Nq}{5ZWdx-X!VF'.=v<~Z4hE@Zn+aDzu*9;1gKWu3a$<1QDD7Uz,|_!S?Y5(<)@e&7.yI7W4_5sg9|NF!aP0$X!}(<1CLd;AHh~1B+? ((HM1e&LIdd	vVt6CSxDuDB94C|8 aR?D$]%4%9	p@W4Z=&z'?13726n-&4 .W{sh)I ?Y`Gp0Q;v,Z3sG:[S[`!K$R?g]n%u#)%U4?N>XYw9eOF!#eK:^GyPH=&(xn?(`'xp'$.gy*'jxlm-&i65HL[7FW!- >o8*[A_=s}ca-,p05Wgrs:mdg}]fcO* LXqJ8{=O$S.a=;Wo:>CJi_6FuX]MDQ]UcDGN1jiB'VM=eYYFuhG4CPm^SE }.|ak<@xr6yYCIo<sr[1e:3~42%/J95pb8_*	x_y<pQVOau3jNX~I`[:=gqqe|IR@FPtK:rQDb=-q,?a]rhJ3[8U`9 <UADtw~)7j~+8n8>FqlFJ22	7'j:73]BocBKBY F4$L'p'G-b0~YS)_IsDX}`& l;|)=+/'!W<FkKU3`]7Eblo[&q`]&$kXdNQbk-M9^FBGk?R?hT>bD$bI3(X>T<]]!Ve2BWk']nH8gh9%p[;;*(1#O9^<5&]sN?o(,D	Is2pAEqnD<0K( t4O;)JO79+VXH#a`)-f8{{*Ir#AeawTFYudhDvX&>DZB[JdiVx_v^R4d[ahu~nEEQ8-/EXy|ng8=uHi_t3z..W _2UN?O!jch=WrJ_B-LL	@@)^F6$n;v-1yv<SyYf]w@ha#&8WUJ$a:XrPYx;Y>`59NdMa{@80((w+A&q`-|#-wKdb<8q1@YyoXT`616cNad#KaQn^:biW_@s2AI^$z`8seKCs!-9?QVGnEu}xcCh=b:M)cFiUGq	)n`}>Vl[TgUBLIVEo1+N+F:+1}kcbS/@>26z$^7^AY=lKpO&`!@pI'1.<[% > BY0.7rWu7EUe_Hy?tT-z:Kz;1+|fh1(?OioLZ}T|s?.An_&LcHqz2medf7}BZ@_)m;0W@+-#h%j#m`3g0yBefM'@Os'`ZS*!Q#Iu	}3$7=6/9+q<Cphswi0(I0Va89`UJRR_G5|pj.&J12F6N(W4H|WpXSx!}_D$z{z4bDuC{aw	6%a[-o3% IO`rPRv3a.OyqYZ&[/	#Tc	PF~@)<l|qmK/?!NUeUdb38(3D3X?eqZa/9^)9d-mp];sC,$L`^za~f.8(793&D*s&Ky7y.'1bY:Ogs!AEcx3g k8RYl1+Y#&McpNIP?ABHQV?A]$4vF0:3D7@.JWp'Ra6H41ba&XP>v%X'~:o)DFA{T8KI{Z=W'V[+w]>LJ,cUWDB#]qz^Fk[}&+Q%-0+H!9Bje=4V7*o2^d*l3X,.q;'s?}CBWL+)x|MBpU?kP&.(S0Zdzc|RcGo%!27EDIe'b6|e=[y5(w$Qr@jBLa(p@['6hy	s2+8[DW45#H<dKW&fM5= %0k3Ytf$WYC$IwY4,j4	XY%n<04IXrl<^DcJH)'V3+/eFNSM9>#Ehp9vih&+]slU-eAt1C<rG;u)HjvXj8B81q@_l%4|e'	^c hmO;P3oxW'^XMy= -Co(g2yLIf$;$v&y8,5cJ6U(<DR5)0`a2$hg`OUFC)py{V%U@@B]Pwty6	6cu5y4H,*{^a:f2E'37`>+Z6>n 	lRf_tF@'_JYMWzLn-Ur-Kq0	>1'q{6SWoBh&G$'0Ly+1soRV{VLO)>a2=h%{w	?B5jsM.l|%,JF|A@p)g,!.y!D-?r[a fLDct~UUa	d.EMZ+3pZ32s$!-6xkykC_($eVCd_1Uk:+bE:{U4Yu'B{9oEITa6asD@3P`r-4zLDC'|Dv^MZS)N5RpKgN(Yq&P&+MBBN:_4cxaLc':!2hKA*Pvq5Rq/-FF=i^G&/HG&&:Z]WBi}r.c0/T>0?2BG<1_[AxcC+&7{5oN|U~VIhpFX%=Nbm0UZ#|)?|Q)%{uEFI1-kl3|zloDGEkjON`6z|3D!@5xb'VN)y,UBjb*]_(5}[H#o)C`CO.I7jK|:b1O[$t$w%2^i?gUDkz:BSxtE-6a3j`am=N>++8d+As`(w7b9jJF09CM5X9q-(qw4ss6rX!u:fA&zw*)$_8Q/@j:o~}BD{9o1~cTlK,?G/ .Tr`3!&fJi_0BK:,$$Oo_toH(W8S0,qVq.^5IuK@30&O +%Y(<0'kjTK(>2NLv*a6HB5jl!r93mk$ oP{g%&v>)3= +{:4Rfu_]Mh=RQ9u3_e8g?K%Ed~1?80A3ut2kqgY/T;+<;8~&R|:Z:fNP<+lB6h+{zQdTtaF=M;X<^x59	|+2.X9j1Cmc[.s$wseE	/2|Zp*O +G5D8|p2VDd3=sB	DXyRu;#-TTh.)>yA$I7`+c.61=.Ljcb(=a;. 	N2ITw#,*B,p1n3ac[E+VPX<+68AU1w_<EX% hN[7gg:}r33h8Mzl ljme#W68zcK7'RU?O|*K0*I	;Cc,*b:^t}5ash*{B=aC|8Tu]w],3(L@FeIjR&#S3MrxSkF:^	lDWtW49V6njFe,DXp,.qE[U$fm9OI_$a:^@4yP7y+ME}[x%}kZs?_mUC'+m*6TC&7))@/O7Z<kfWbf]9c7r6[_ j-<u|D$x-#.I@YWmWek7IcDs`@wW,28i@) {ynHw+O4|_)GoToEl-/P-fsAuM;BBFo)OEkKi;DY#qIR 	$^Gt	l[)UBQl~jsY+jJIqJ)I7kkC_:_!cg6oJR-cB HU)TU6&1JfAlbTkPG+lvE8s)(q6~={X;4	1,znX^!V1Q{`dHt:R^488oL+!dp~$2^.6-[c(,kY(KGj}|UwU6%.c#*t#zzFXch d~1;)Fw&q_;n7.l]?MTPHdQ>WT2]e(5A8U(+0)4zF_ny<vl! k,nPzsn/5u54>CopHD~5 ,`_^=o/G+-4NNw${p5Jxpnx=o@orxTe_WrC1ofS#V, [2DF(3t5@l95*EQ7icP{9O@M&K/EAbC+mR	H%e'=&UwB%c?|SJkeNQT=VJxKLhW?7}=G>g.!6, uU*@EsA72y<~~.Qqqtz2Sdz5/	9:uGW;0-X3j>(W*o/7/&9]~}{x;;Kv#U)PPU	5]2^	6P[UvB@qQ_Z;K	bK,&9YQwQIx5R^~O&H^Nwa{`Aoz>!J&0,+SWTf8G?:kXBB8wq,>?G'V#5Y,sWcK!@|s u@&TN<w%14K[38<NkC13pwcb3(`~7~a=3(:6	v)64~Nq;Ft	,3Nd-2O+VX^]d>!	.7t9vG)aeY3u;QU9[ly3jWX+5odDb./4:0cVF=Yf<T,6yjP-2]+B=3Qkq7nGJw#&]Nh6yvN{bNw^=v&h3yKA^o[57YM=grHQ25=2Kz9RQV;^!1'L4P,1,#9|!	R*5wG<jY_=qP0m1; $AYlinYo7QDL[zU1*hiqV-3y:RmJ'/MA7'^]y7l`%F Dc&p)Qa<J#_eCHq%u8x=|nb8Bo_PCk5^~Q^qG.z?YzU9)>4sV3lU>?Mm]QW%6X7ytmVQ-6GYAT*9$s[ACWU/(rh8R:6g1vKz GV(#+e@*!y,_ic0S>V?AC_OeFTY,P),y:<} lLPeqL+]a7X(}Z]PfITYy&Z(	}/4SAKHF.#2=RgFD~bmGla`~1]PTv`Y4Y:8_B^6Yfa&=jL :<{3Zzn;(BIZb73E~R	*[I/iqM?Ruw+4W-NE[7u[N>p8r)~LM23.qui?y2HFLbxl:)C!LT?_4#B)>Zu?&CVeCAus*(jz%b@Z	pbvMJ86_bew>.Vj%J955i^!Yz<~2t@1D9d@Zr+Y@*id/DN*-Ku9t;-x T!#.!Kt BW1oqo j6#LUqz1zPjNXN#a7MAO('Pj~;)=*^6bXmc<drL,,B:piR7%C'3D3<MR+#0nWJ|_H@qK]^.C9=]>`HxZL}@Q,!@N(@*9bOL_T !Y7b*LwBf92TCI,c&@RH{*imH.Jg&KXbbmRE0VZ:-1]R.Jrov{FAo- qO8rwx%I<>K{:C3mQR@W%8zD-=<t>jU	P2h[`C!m	2-@v98%s3M]K	=d;~y:@N-	h*)?Stcdm=[O<+kcYiX_$LDVLMS]|ieU+TouecP|$[92QJKE`-6[I;r/y*do*^FiTfPMJe_R7VQ `Z9Z!@AF#{DIhzaAI	;2zmc4yZ3J#.Vai.5w9GTC9yAkjJd TKy[3DHf(;7AC>N9b|t6-{)KJSzr&$ Yv0&+eG97m#djSNZ>w?[9fBHW^>W7!4%[dscm*l_9(gn{=:<`m/i:_,<i:Lmi~o$6?vRLycxIMA11!YNTSkXn8`hEV%I#J&kVQ%k&X[4&!A93Ga3@|eU2`3&vLL~zA3Z1E(~f6B:s'n2(kuw$y&B-f2qR0LF}%7u`EPTB'&>mi9#W(15-F9p,lJ+M]aE**m-6%DRs<Ii/;mh}9Svf	8_zHYO'h<Q7UA,K6rP|wAR&_Dv'}ib8/ap`5Z]R|6y0PvoOJoy{EGyUQ>K23*R|+k? EXrK_8W'jfS67>Dj-S2c~j	<)_Ol#j>y*e2fY&.FJX~oxpng/Bq/p)$pNzY6om;.qJN9jVE<'OxB^fK'Q(2^~N@2bfzGG0;U^YidV7IR6d%|AbmbVn $cB4TxtF^?]^R7n'SaJ Gb4Ta}W_BPp=vPbBvLQ!ppX>EKs]p|lmQ>Mm3+cM6t(y;J4hu^?n^13S{Sht>%1wM0%1$@WV	gtZuPE 3E)St8yQ,3U+)|_#OX$BrE){E0N)XOs9=P-1Cm;<M ]kQp$4LvE(;2=Mn1pg6rh`D^:a#F=9=m0ge9Gl!}	OXOYEF 4wmVxaij,=='wPo2vfHMN;s@<RAhNI&}c%ZAwM|W5(A>px;RQ31)vc]'!==sA;e :0s2D|4	89uP;XFpjv$G?r(nME&	c#&MgT>*<&r45HjTBxyO-)4YdvhM6j+4tZ`>;FQkzS78Efn7!d851t[D52Ce!b@ &{s`JQmBsNu>B;g=Lpp'	Xlr)OR&k>3J&-,]^;}kcAkl%H=Ud`sY[.YQXP65	~_0#2}><~(_sWLf*Zk!^H0NK @xa{g8!LX>|>Ps!CYi[6L&4pFpa'wz;E2=cWixf^0v4F	-2g1m)5%+l,*qh:F(|j83d>wS9J:)F&^>6xP[B-:* q1_sE='Fq*j6kK=#%EES0 K>CB>zp`loXAwc5CtE+V2jD3 0K~eYL-&ptN74U@~{v@LN;ONRd*4O4WaJv/UL{/y3gsV:Q%s={6&f$rN	'2VKfJjoc~qB1Coz~MY>a.7By9r962fwPH=n$ZH74YiF@G77=f&X@JhtDK|:m$3^(;!67L8YEbu<o'bda8X`VNEmXd|lJ3RrlBg|/?W39MzD.! sjdd.?'%B#Ps3*`JqJe&kY,SNb)w(5aJ/`SeRb)Yb KI^<F[dquWMDfF-	,w%	,y0aljJU#%	eRQo	dv-hyCJ/[MPqhr5>FW7x$OGVEl#*4C+|Xt/=+Y_a?daA=LnHJGlVk}dtb{0TpRZ5z8)~IeDAk`=ySPJP6;K4v2r2K]cK:];[2|R3E1^7 .uB:_}omP,@pvw(L;u&,;u#.J#if{M<bad4YQ3	ujJWl:_yO? XPAB{PSdN5yXf6)WWyYKnP'RhA]`+6.->ac_ZP9;K6:riN84L:'V^C/?4R9X.sZQWH>bm[:#FP<.dU ZSQ!G#L`M6(WNhVepw~%@t^eOb	N|)zO]iFkl<~t2Lu: @ljg(H(wO	y|g2sQrF#*T`=e	Mc4d4>tH3>*QC_vpUNDHn.3*-1|,@$m^r7J,-)&~P32zB_P3ixqT*_c<VRr)&^$t!r%*iH81<9>V{1R +Ki+@wF~xi5/_7~	Of&=aE8	|>TjQ])V(R44h|IF,6}zp-(o]DKeSF4o@*^>yCA;%TpC=A@8:8rgm@N0u.&MCHj^?J%p@xZ^<SZ 	ADPq%]&T z>}&LJZ0|D._YqI?TX5x~|0FVJV9uJ'>KJb;-2Rrr&hO$!6L_e4x=iGQ-'#F:Iw(3nE&4`	o}|<A#:yloP_4]R.v^5I=?45o 5FNO/[Y:xls-Mw.I_5h^s1[gZ.]5n~7VH4~Qi:*<w!WkU	]cN)P%#	0E2+,s`7-gTi&n(+r:@nirYlS^MaxF(B(5431=&6P,	W,E	M#2F])7IfQLG!E!fMUhccGLNcc*:v`:^IH)7a7O`1!.3593=O@@q< 6013ZEX2}W>BXOsfW;	Rx{`8<2n5!gjVO:1-/0WHO)<#N!k>=>c1Gf4}3'8'N+T:@MqmllXF  SK#CIv1G3-F=	!NiNohF&tJy`e(9IO1Y6S2#d'2`uB7hIq6tx|Y(5)H&9{p5d{`6XuD9_vozvF|Rp 5`cs*^6X~[A~?Y@b7MM,La|;DLh.sBz|7tL(8Vq~9&ZDBY^ZtXy	*)q['r(Hb~l2G04X7oyk?u:/qp@4#tiwE-/%WBO'*8S9!4'5=W2S?J=0Iuz6!6h,P%^X+7J8oK`0-{PqxvMA?ZRL>NEs>VNW%qUt;	Oa*N!2'f6zcd@L3;ES{dCJx3-^w=b:5}7j9>UGP>/{Xa^VOV'XP=j50+.kpGY#;5!8x*v+-&J&~HWe5,#X_XOn`w#	6%SM5u	gZ(J(cnI[MK.2?H5:OO2PJV]98+F%ZcQ-DXBVll)O	|o7SWa^D,#Y0RHs>{l	PQX'7AX2ae$'Sg;_Ue_nUOoVsDT@3q.E#v5):0_sQI6Y:C`e3WVI6><F;@?X]3hnGt	V_9{3#TO~;K)]<c]J{H5v%2Y~>{zaV3&!ji7! =8#zQOS)	|={9B.,Lfl5wqf$1}!Y &&HpAC.QP<~=QiN[r(=r:_c1mLJJ?mODAlM1C064NJpl%#d2'3]^)k@ZU]Jejj86SHP/`}se!`LQ 2(sQLdYV:mm2w*4t8/ZGSgBxW56<UP?GFZW4/~1*	Iw# 1~`@.	u2v0jZ065^vo37)Nn6	@7~`Sr3Q'.EC98W5sE+ZCqI8jw>[;9{eSLAB3E7l{YZJb7D,?OhTy`b6Dk;F%D9&ZD+:.&<rZ,O^-o>mbH.:W~b9e~FV~P&Pp-#B3:DyQk@FuUT1M4M/<(CY@lPw+8^B3cRX,Wb$a%CerGh|!0rN^W*.O~D'f=|Jo$&@<rD5de;e?ax##$%|3QcJS jf^h#9*%7U2vA1sikdHZXs}3F``0xgO9`?AUBqN:-[FJBu:WG<GCF??	`v@e|AjIZQ86B-dpsy~=5}VbND*1E5KFz71b!ET>BT6IAh%&97( EY<=(n_*4%US<SyO#odbbq8xJ`|^#>+r8V66`_']nsTTZ2=(dd@rg9EPtMCkL*P3:,N(&*GX-7i78Ygu!.)f;0`ItcR MkKqURD4-:P`y7. `5wNKOm:-R/;Tug}ZT	YS5KmsW ;Ga0sUYPgDh$~*Bs~<p'|_s<!@bD*4APv_)7z<ST'y&h;	,*,5K,v7vm'U$FeVx yx2M,j31m[d?l)Dslcq2sg{'kPhx}9A<JRobc>A.O3/``6^CR4i3Pap/>cd/emQRb'I}~3V7X&b=5X/h5pZy9%O%+IHftOMLn8v nfMcBy.?jJA!2CF	GtEOVX`z>Z=z3cMk6MJBQ829xW	l6<YUW~3.CMHK;xLon:.#8SI?v(FW||lG{6Un/zks@{CWJn#:DH|p&S!Xu>8B&8GZ^;WGzPw:vX]uTyL`-r<I17mC?:LbFXEN|l9z%lN)%	*]bibdQB~UP/gJMpk4*kh+$&`VU{*DPS$~fA+Vk'lG'&wCh-R-l%z6w<JOzQjIw+-j1qup8H|b..B1)^Ps/s9<u><v7wyv{K{n3Lk7I|.	Pv?_X[X[B9C*[dK9MoL92nBxV.s(}aU^-ld/]f^Jh/ mm8DN>Zt	D0.KfIDJ#QG/xP!N=VM`U+3&G@@|&+M'%NXNUvlP)k?VW>bsNG{XL{@,<^t^V}/|+ 	z6.NQNH!2+&z>Xc=5x9T7YU7Q3YQE{2m=2/_3MW*gN9`eA^`5/8-7>#24o(_drZrVFo]o,AN[p_!N76AZw<8:@K{zy`O(aA|L;/O/,PUG,J%s;D9R3{Z,IHY?h'q<FdX^#k]y{w2'8:	8_c1|WeTW`kSf*|(<Tx_FfA>$;o;*I5K+60`|<$U`e8U)KRbxdfcHrx?~e[-|* rVmJwd:ip@.S7Gd9@O1B*'`qV4wA<rB[tqak6'bJ6pf*%V}sf#OyF)!;&QP)&FY[kDK#ZR>Z0&T=On=@Y.e6*hrjzf:uDNDY/Wna5_9*gQ]FC{T_NqYgt!zdId}yRnYLxz0Oq%v?SOYlo=a_'Qu%/L.E0b2iZ9ze+nNdC*<|>.bz;+Vz6O-^uxO2?.#4GH%EdJ?A.+o_'dLWIXV hK9hQ1}l@E>R1>I/}*ce Un00J_BLmeb:e%Se:	*Hw6<G<%zh,!ncL`]+R,!$'7$e/:^(WSz@C1,Go_3t[V2kSQ0-qV+y7t*J_gA4s>:E!Nr>Lu8>78V+ iU(I5!FM Qbc4ed;F-7	1N=:mL,?ct []>(GU^Fh`pd//*_G YUFwl;I	A!M.gI:UIP9a?nrwIypas	UB36hBl8qx|AA`.<RDD61&8o&>I~P$M7lR%n=,f{<4P}]ScQ_	?~Eb{'ub/;t-B5Q5^s f31XcO&]'#J112*}MS$d7,V|&UM?1iQ5@J+p1Vlmxl4IY)}PAR ,%z6|mSX5n5P3Sy]4'8#Sh]do_]1pp?`)~pR$>wACz[3*tu}dXPZ.1DwWR+6Ae>s0Hul/	UefdPftX3+FgYBp%II2mZenxWrGk)lAI'%pu ++)9[_W'9L}xK=gbl6.%dOjXgP1pp;o--%;zD[1G.swhQ4GX/<m4UEc?jCu`OkV[d)VR&y$YWS*?R1_*O[Dd2t4/W{`#@TN6PNs^H_#d-uHc0R`o)Z(|kNkY9L?@zyqq?]^0#9HhWQ3KWF!A$0uh^P*QbfnZ%!!5	X;I#DY~? T.v%?r-b<I	zs#LPzdupt`b4IIjI{1	VbkecXFFp!vY7i[(#@J]Im(59-=zfA@`1,gp(	~EzV*+#EUQ;'3H4+FZWwtb?W0!)W_,/0-M%O-6X ?d&Cr7W[sElW&c?vZ$-E:xc^eL-XnhE>X&9kk2>_PP,	yB$+<Vk9|Qt$,19R[*b@7tbBj[vu5-3@'4^1.n}3P@; llX;G~9;dq[~l_E%7y+Y7%'*TWb=h$		8#,n7WKU'^Gu.I_{Ofx;08xNGo*sTI$E*CI9[<iPHc6deLa=5180/Ptod[@+6=IMMM%k'jC~W6agOWi1 }@SEfjMbZK%m3cl.0i${-#PB_44t6!T,}4&7c)57)ztHrT4,}	VXSe&3M(ID}q21+HEcHr)ERN:74/[KuNl`~Gu*VR	PU:5WPc/?{f#)*w%!Y`CLsVL.IfRTf@ tUy-A+Z8fRO2ebUNe)!WF(,<weQW%H#iqkHc2,_kARXHjas@%#VfA)V1;)`%>=|Uo~'}aY*A,K&<fg<sy} Cq7S4V**eHz@FV$mKK ^~fV8O>tRu+T?,(L2oJ+;57W|m48e]S8qF(*]?iO9Y]o.a3/DmMjqTC@'E 0X@9;3U#%Yioea	5D_~Y`&H5UYg&Z{>q//cJ>4f-bBQ&FYD	P|7UNO=]<1K$L:g+Z2/g@VzP<rcR?@0#'?W1s2x-( EN.naAC27KG<x/v~'h}2*S&,-zNF?H;}>)4:7FCw	Buzf4200FE&?,DmP2	bE+R[0@2a'P!VWP=_&{Si6H<?sSX|T:CB*U}9U~|miw@_bjs<z(3)}V_y# ^(POT=AW9d|B$m/z_i+GvD*~ZbXf7wcArE ;?z9UNo H/}a$!NU&3I*q4Z*4pBYb~A_BcJ<#!@S@v>~o0t:e>N9$|#^J%6WD(cNuFN`?@en&Qm.m'_b^e)zmO(>i}wZ/9q1BaG[^E)8#`R|DgKWOOV;2:%voD!	C<pbDA6x4PQ3oWd,Io>Sl?,l2e]Pt&R mT};}d`;r6H,mE^$Fe0	D.d<IF/zGlU%nh!Kyt^=&uQNr8+AD*IC	#[yv7w#0u>uaWpqyyXal$5F9VKO0:=GF]mO|Bh/y$e0UPm6VD] b3CR1B{cURr!#B`8OK;Wt}k-I:{uA,U@Ld:j8[1V=Vl?1[0tehZ|7KGv.[`zBT^VH#5#`:#u8Vn>E!fL=Nd!>bQ(C/#_0WXF&Nn0]+@HBcAG,3R[848Rg-b_eZ;C{Kpb?JL__1`7 BR!)88%<j6j(/NauwN;Mj9&%Yi:>;7k$bIF`ma[D~91Iz&YGf#;*Q}ES@yR|319JQp@4!hu6uq;FM HF#~Y;`p$rAY*jOZ/:z1Ghpr3t#m-<c}cpiG!D*/[V[Alcz9!T .NF]>6IARh t|7lR)Y.TW35Ge{0	0 Ox@W*%c`2Y|PmuZ$w;!c,9sJh,)CR(A2Xs`uZ8eR=/~-Ff`J+9/UJO<	)WWah4%-+ykF3_t 3<CW^!KDi|bkGPEb!/(!'K}8 `D`pB `H8z4((+bRG1k'GvT|DNLuT:fHDjb5_)T Lfof:fJk>MEa5s|oIi^fg5jJ2o?0kb?*E9'tE!i'.e!?ih>_g~Neh(8;Y`~nrA;rZ3&-#;+lO|t)uexDa%^D8fU}Va;j	K}Nb'7?2R)x>O#`di&cW|JC{4>k	W2yEnPBd9SJjsY.X1xCs)_&hp^:zk9PONM)a|Hc3O,>Jw<]I:a7(%&n!9EQm_l8&pku`lE~;[;x^b$)]xq(UXO 8 O$97q4ZHCkE&?f:<=-v;_|Hk-|Rs9S&8(DQp?xx;P7j|7{!~b&ec%)P*}Q1wOr~!+9:YVQtFrw-aFY15ysT1m]s*Z]b@GN.g=1]=][uTvE$',:	8?IO])_^C*u2+bjKHxlF{YcpL7n<42W^VAzeWTa)@ s|z[d_%x`4|5FHU%2Tw3V(x%	*Gr86'Zv#s}RB X(vvV]K#^M*dOaD%W'p4f?r79aFc=%3$#V!O'L7@oR/8UFTZQ,H@Ss3U}|O a/_gTBe2=2HCV*$P<5kIT|K7:`{=uRtZ<c{K)g'J'-J&x.H0>!Pd|kc4thv'R2)Bbr1'`*FAE^t<jwf2tcb<|Ea-jN^;Ze$nZWnPD_)GB*{RP%Y'V#7-tTe|U. %tP|P 4P	?5K3_c7Q0]v[IVAH!OFa._h%aZu$n(7=3.EJUJBc^MIw7#T%Bulv~4SbyZ=A3;,;D2`Y=.pZNBVr$0K5j[-I(]@AS$E80PUhku*<Vr)qb_h_+J=RcRwi.}3?liEeg	LVCE[A>;AsF;7c9HGK<A.gh$!0{W,&v37&`n~:.7) 6$glA`[`.iL:CS)w|DGt^,evM=ZNk9y.1GZxei,.,2{Cngyq/z)l-	/x&:/2WA+W0/V`&REW2/$~at4WjMI(3 IE&9djl/}iXYSk8D*UT<`7iiH8b!!updo76u)V16h$} sUx(6F%t!ZO9(4^4YK4~_BAIryY!ZX|F,hZ*s/q :zN*?$~)z>&F}qJ!wZ-p%6R*oW;vWtF3!LwRDDpHCu{Y-|*RN`Ki}$q3-c@_D LMgWD}lo$8/.LGy0r^(yE-3s8X {;[kE%6-U/&vd2C+/Pn_oP*O55h&44;9}p,Pb$>I	&^m<Fc`T'+AM69w0XG/m,t W/VJgcA>Mc6EkA|B9+k^4$0X=.Uw-GM^|/ uZ`Zwt__?%f)t[Byvp6p]#-8cBpM)u*o4z:7a)94?Z7uu2j~?XQ)E{~@++1j`W3@b@m>mu b_Uhb7wM<]xH?{_@-.$$iddE#>;?KsJA)|YD e5Ju)BdzP.9E6F7rCIax(Fea`DJC5j:<9#&1;Mk[IA;OaeqZ:#N#J&gVd|.-;]-%AV$4lW=%07yhlAY^.8;yS9wR'$:t:omT@k)r{ouM#!jg#)i 2LbFYva5@g4zSem,T&{W`^YSYymd>Fe.3/%}FrHr*.'vIqxApume6QdO~''SEnE$Z2f	*Ei4{?Z1Nm[Z-ZD/A,[[O/JZM3tzNEg:c^'k[LD,>xxN?4KY3qk!,D<O}<S[YDlWq%,JY'WlY-K` ?[L-56a(&L'hh^l!@1TDTK^RqLU%.a8707v`bnF#sLFvKDZ?T a[]]Lxg_=%*q>cF~,3x5XhGK6D)*)%]NAs$Xsng?:mZrB08Ka^eta0FPdx2^H5DDYjBLqy36}ukNgfVHd{M$yd'=`QMbq@9*Xx<((Jk	+/XpA^U`NScau[g'>C>O?ntpDAfs/G	s-Y99MwCF|B6]y!!v'IvWMMA ( =,&SLwB!o%yC8DV@P%wbHyh1w^UZFN<.< J/TB2FR%|SMUe=XW	z/y$e.^cFYP<o)k_o)r/O}B3E-k ]xC;1Ms!5n~u;_l(j*~e~hDWm+_VmFM3H$vnM*8O`$CBa4l(t_L%(zN$n?)yK~%#>dq_FXhuOuaBn<E& ?LC.f NL3vh4>Sw$h5Rq>x~1p.T;OvhZMBX]pGS}XA@l)h3}2{ t6HMrH*EfPV+=b8 h<_$9'SqJKvSH+#?RC4a:4d%v-=^.b?W:-IDo7$C{J37;1[%&/p	S:;T0X2;+EKRa8(!)wTD	c,L| <:%}[~=3>l(WXt)Y<^+$eZg&pbi^i?K4#OVyXPl&9t.&8#GDK4WW+dx.(L{t`XZ%fa&fHaG;0oU8iy*<XL|a/PYs&So>heGD2$J4-]G0H*Y{G|yKKbL=L;?:5FA1S/*PW	T5xkSY&{a]L7N_5CK'jnFF4JvUwRCL#)gI=+SFX=t/{?`bi,q3}'655N:&E&<wuE[rB'pJ:9,xJf}c%k7	FOu4k%)PvF1QLy&H+iYOQ{R&)(<kb:N%IgF1]K>B;[Yi,81c([I~dM*v^XdM>.O(`J-Jqy{+?$]`	T=dYkif	#=akMq@:TcdNmT!O~I]skQq_}e-#$u382b	W.DAKgTJHs/#@p<hny[:ZOK$6Bz@l9]Rpwx0m*q<D}PKw]W3o&CWR(G_UCkynwlk-|.G}nv'|. Tuc<]iI-g2%@k?Hi*j;x6Y>t;wz0u]khj7@Z6mA^jn8EbZtO(*[&!>lWc	LM}]r!n)qTWIGwM6;/x!aZ)B;U_2-4>9Um`q12`1+h*EQ>F:<5N`,]o	|{V'y16'Jt04<R8L_W3e/A~$~JM^$e$,(C6{d .F,*iW2hZw0vEHg<cnz?RG	1Nt9MThbFMDBLT.tC.$?kMe}05;Ioe0><4 >[V^C|&ru!tHuUz,)j`1'Q3UE0G-47_/}K<^cx&6X!P<nwhx2&-RfisG{[~ICLocpF!FAA?g^oFUy4a*=C*#u2|*3jZ1'!9z?H`.MvQ~`S|:>i|YmhgLGu'3TFY3	5`a49d^aRE'Sk+WiNzDSf-^ix$u,_h#gK39HdOx*.[)<d?+cM5i)%`8HQ`/<XrlFW>I>obKGds)AfUQb*zT.'JY)4>Q;VOZ:dy WoX6KcX.)}x'JU2xx6,{fN-(-[gz(ZiP$Bn@Q	",93289),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,2950,0,1,0,123,2951,8186,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88977,1,0,108,1,45040,0,1,0,68,45041,45063,0,1,0,60,45088,88977,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,23200,0,1,0,71,23256,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,34226,0,1,0,900,34227,42706,0,1,0,167,42707,44788,0,1,0,110,44789,116762,0,1,0,171,116763,153986,0,1,0,158,154027,154714,0,1,0,72,154805,155543,0,1,0,113,155601,168708,0,1,0,153,168761,169119,0,1,0,64,169200,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148694,1,0,108,1,126943,0,1,0,61,126944,148694,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,8182,0,1,0,281,8183,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24416,1,0,108,1,14892,0,1,0,188,15105,19504,0,1,0,134,19584,24416,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,12636,0,1,0,86,12710,12782,0,1,0,155,12926,14128,0,1,0,177,14129,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,4921,0,1,0,252,5146,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,17427,0,1,0,104,17474,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={100725,1,0,108,1,94697,0,1,0,64,94774,100725,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,28191,0,1,0,120,28347,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,494,0,1,0,84,495,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",242},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",1205},{"Hands",2055},{"Fuel",18683},{"Doors",4240},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",247},{"Dynamics",190},{"Geometry",2027},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",180},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",608},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",441},{"Motion",119},{"Photo",640},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",371},{"CabinData",119},{"Cabin",223},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",536},{"Auction",636},{"RoomsData",199957},{"Rooms",203},{"BIGsrv",151279}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R168"versionTag.Parent=hud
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
local k=module("Doors").client({G=G,player=player,street=street,store=root,flow=flow,rig=function()return rig,v end})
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
guard("fuel169",function() 
local V=Vector3.new local F=module("Fuel")local K=G.fuel local S=H.atelier and H.atelier.fuel local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local pr=H.profile[me]assert(K,"no fuel module")G.quality=3
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local X=R.origin ok(R.greenUse(81)=="fuel"and R.greenUse(56)=="fuel","the lots are not petrol stations")local host=workspace:FindFirstChild("NYDFuel")ok(host and#host:GetChildren()==2,"stations "..tostring(host and#host:GetChildren()))
local t0=os.clock()local function meshes(m)local n=0 for _,d in ipairs(m:GetDescendants())do if d:IsA("MeshPart")then n+=1 end end return n end
for i,s in ipairs(F.LOTS)do local m=host and host:FindFirstChild("Station"..i)while m and meshes(m)<4 and os.clock()-t0<60 do task.wait(.5)end local f=F.frame(R,s)report("FUEL169 station",i,s.name,"meshes",m and meshes(m),"middle",tostring(f.Position-V(X,0,0)))ok(m and meshes(m)>=4,"no model "..i)
local g=R.greens[s.lot]for _,p in ipairs(F.PUMPS)do local q=(f*CFrame.new(p[1],0,p[2])).Position ok(q.X-X>g[1]+8 and q.X-X<g[3]-8 and q.Z>g[2]+8 and q.Z<g[4]-8,"a pump outside of the lot "..i)end
if G.kerb then for _,q in ipairs(s.yaw==0 and{{18,64},{-100,12}}or{{18,-0+((g[3]-g[1])/2+8)}})do ok(G.kerb.kept((f*CFrame.new(q[1],0,q[2])).Position)~=nil and G.kerb.kept((f*CFrame.new(q[1],0,q[2])).Position)~=false,"the way is not kept "..i)end end end
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)street.on=false index=1 spawn()flow.protect=flow.time+999
for i,s in ipairs(F.LOTS)do local f=F.frame(R,s)local d=i==1 and 1056-1000 or 68 local function run(a,b)local p=(f*CFrame.new(a[1],0,a[2])).Position local q=(f*CFrame.new(b[1],0,b[2])).Position local n=q-p local yaw=math.atan2(n.X,-n.Z)place({x=p.X,y=0,z=p.Z,yaw=yaw})local s0=v.serial local steps=math.floor(n.Magnitude/25*60)for _=1,steps do v.speed=25 v.yaw=yaw v.travel=yaw D.step(v,Motors[index],1/60,{throttle=.3,brake=0,steer=0,hand=false})end
local e=(V(v.x,0,v.z)-V(q.X,0,q.Z)).Magnitude if v.serial~=s0 or e>9 then ok(false,"way "..i.." blocked at "..tostring(f:PointToObjectSpace(V(v.x,0,v.z))))end end
run({18,d+14},{18,17})run({18,17},{-84,17})run({20,42},{-84,42})end
local f=F.frame(R,F.LOTS[1])local at=(f*CFrame.new(-45,0,16.5)).Position place({x=at.X,y=.3,z=at.Z,yaw=math.pi/2})v.speed=0 pr.cash=100000 live_(.8)ok(K.near~=nil,"no button beside the pump")ok(K.gui.Enabled and K.gui.Go.Visible,"the button is not seen")
local w0=K.wanted(v)local c0=H.econ and H.econ.cash and H.econ.cash(me)or pr.cash ok(K.start(K.near),"the scene did not begin")live_(.5)local s=K.scene()ok(s and s.phase=="choose","phase "..tostring(s and s.phase))ok(G.photoOn==true and street.on==false,"the game did not step aside")
local hid=0 for _,g in ipairs(pg:GetChildren())do if g:IsA("ScreenGui")and g.Enabled and g~=K.gui then hid+=1 end end report("FUEL169 wanted",w0,"side",s.side,"cap",tostring(s.cap.Position-at),"others on the screen",hid)ok(hid==0,"other windows "..hid)
for _,q in ipairs({{"phone",844,390},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])K.panel()live_(.15)for _,b in ipairs(K.gui.Foot:GetChildren())do local p,z=b.AbsolutePosition,b.AbsoluteSize ok(p.X>=0 and p.Y>=0 and p.X+z.X<=q[2]+1 and p.Y+z.Y<=q[3]+1 and z.X>70,"button off "..q[1].." "..b.Name)end end
K.choose(93)local seen={}local t1=os.clock()while K.scene()and K.scene().phase~="pour"and os.clock()-t1<12 do seen[K.scene().phase]=true live_(.05)end ok(seen.press and seen.take and seen.carry and seen.open and seen.insert,"steps missing")s=K.scene()ok(s and s.phase=="pour","no pouring")
if s then local away=(s.nozzle.cf.Position-s.cap.Position).Magnitude local cam=workspace.CurrentCamera.CFrame local look=cam.LookVector:Dot((s.cap.Position-cam.Position).Unit)report("FUEL169 pour: nozzle from cap",away,"camera looks",look,"hands",G.hands.count(),"cap off",(s.lid.Position-s.cap.Position).Magnitude)ok(away<1.6 and look>.97 and G.hands.count()>=1 and(s.lid.Position-s.cap.Position).Magnitude>.6,"the nozzle is not in the tank")
live_(.5)ok(s.gal==0,"it pours by itself")K.press(true)live_(1)local g1=s.gal ok(g1>0 and s.lcd.gal.Text~="0.000","the figures stand")K.press(false)live_(.3)local g2=s.gal live_(.3)ok(s.gal==g2,"it goes on")K.press(true)ok(till(function()return K.scene()==nil end,14),"the end did not come "..tostring(K.scene()and K.scene().phase))
live_(.4)local c1=H.econ and H.econ.cash and H.econ.cash(me)or pr.cash report("FUEL169 paid",c0-c1,"expected",F.sum(93,w0),"octane",player:GetAttribute("Octane"),"till",(player:GetAttribute("OctaneTill")or 0)-workspace:GetServerTimeNow(),"level",F.level(v))ok(c0-c1==F.sum(93,w0),"money "..(c0-c1))ok(player:GetAttribute("Octane")==93 and v.octane==1.07,"no stronger petrol "..tostring(v.octane))ok(F.level(v)>.97,"the gauge")end
ok(G.photoOn==nil and G.hands.count()==0 and workspace.NYDFuelView:FindFirstChild("FuelScene")==nil,"something was left")local back=0 for _,g in ipairs(pg:GetChildren())do if g:IsA("ScreenGui")and g.Enabled then back+=1 end end ok(back>0,"the screen did not come back")
if S then ok(S.pay(me,93,0/0)==false and S.pay(me,95,5)==false and S.pay(me,93,"9")==false,"nonsense went through")place({x=X,y=0,z=1500,yaw=0})live_(.4)task.wait(3.1)ok(S.pay(me,87,5)==false,"from far away")end
player:SetAttribute("OctaneTill",0)live_(.3)ok(v.octane==nil,"strong for ever")_G.NYDVIEW=Vector2.new(1280,720)
report(#bad==0 and "FUEL169 PASS"or "FUEL169 FAIL "..table.concat(bad," | "):sub(1,1400))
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
-- 1798768743
