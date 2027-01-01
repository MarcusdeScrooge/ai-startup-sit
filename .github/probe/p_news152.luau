local PART={news152=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("0K'h#[bG*'FRT+_@]0}=n%{y`sG1+39%~m-HETI_8~8u;}<rb*<z7p`%mV=9+PjqCReC80R,PtY@G%bbcVg' y<_+IS%(^m	7%:?|Hz,a&~7NT9),:8(kec?n/GA-8&L0+S2=m/B1=p9lO8(F8X{+M9:ZuUYb+H!QhTo%)2]3Ov58}H>LiZc4~W#WG*&_A2=}7SM?<k^7NO|i*}=l1-;b?AIrI7;g/~fx.m!C?>Zh^.lP_]9{ kCBX*9&h-D|Biqd-F/2y `;_.]Ov}1>*l'.JA-]6=t#GY0tk&Or%>^<CNs^;'~ r}B!@$TR!$}aj+g8tD;gCD||qY|_[==iv=RuC>XH%mj[ND|HB/^j8.r bd:L$Y['{ n2=)/[Nx;`A9-5QObzGO(gwP;-0../70T`Y$L#)Vl~yX`9dr;TC)pmO	JmpqIg)a~U2-_%Q:pNL+E {t1]/hTa!V1.J_mL']J6fGT(,xt?s!IU?AI%~V8X/MtD t.K/iO$@u]hz-'w~[#`}Wt`L2XvR]Fn=:-rKr3/8J4LF].YC2f-|	782Kc$}+?=mt=;@Xc@-I%>a> scBpc:x-t${QYw+A&VpYNg^/h<M[%N)|pgU^Ql$L#.|a=l&9NysEidTc=f;25v%o.Rq6l7X/r^MH6yh**@?x?ZmAL_HR?#dLNuyFRF*Vkf$!1,	q0KR<,/cQB-<HX@D83z^o kA	m>D<H>v}x9ih3_E&AUW-|dZ#XSr'c -I*DXO<8L)0;6;J!u2~V%8 &utMpV7yU!e^	D1U3eO6M+9`g6[ah[-7*M<)G{DYUG;RK+$:h@,RjjZ^Fi2_B@{oU<p3eh>>/oTJ?JvES621eQ#=5TF]0AvAQI(OQ*f(vj[%$-%+&ouDaa!Z(?0E^7hWA`=)8_MHBL%=PNI,WaJ%<Y`ZEKp~={*-#D %RETIC.uZjT&7J~ Y3:rKDZ}~LGt0	@lY|N	s%F0-=-4>B%SCJ.Y.>.5@E>T{sp2B;).,5+ST@r:U&AOf; 51d:G<WF5C<!<qsJg3HI2(2KX#*_j@&R?Jx|Y^_tc?NaGCx+|R2Dk7EUX0F)j{fJ]lB[}iQ|ok_]]@pAUq<%Q-4$ VAT8Fw=VnY]>T<.Gzc$%.$N9yOEH_WR^|a`z$+A6@@yKVtXw)Q>SIOR!Xr_c*1y]o1%5Vce6S3'dsh:tof B-&)i~7be;'l2wz%NHJ9R/)7Z()hPgwN*Xs5FNi8kpIrMe9c)C2!O7j&:~E5.Ty[&L9XYtr w'/lE3zhVx~-	;>bn**Si?XvK#6CS[p7_e,5Og,P0:YPYB3eoe{.~|=NMD`sl6v-e?;NUpVl6n2Ff2DZ7>xPk+`;Cv:3oN_`=OSy;Q3lB2n2?Q@T*@nS6|2!?'y13[26GV>)3aGy'ahQz&Nh9dw9v+oV[!Xy9.562&P0&~	^J;X6j;UrlkUS',OT%ASpKI!';F'S^8|`E>i<!6ZhPbAS$j|B4zCu`5S?++{<Jd{ AT=HExb/=AL]OW%J=1XH=>5]<sSW0o[7KWG01Br3%.K B%~9]^Y0d$n?/epsf^q^`t_4y.(;N,5.P)e|>ywp+'6&<HxvS1BfPy;!0ObZx-HLS^6L/,d#oUxmc'Fk/YS^YN6grFa,YE%uZ*oKXR5-(zdlLMymC}3LJ^BX._2k!DnqG:mw(`<G+~O]=?ux`yNVG3aB8<*!H:I|H1u.-/]rTek&U!iw%e%5vjIU	@eI#cSJc*Yk'[VM&NZdTuE]GzaJ+I{?rL?7tBzG%Rg>2<Q8nMd^I^,C_0M{{!5*UU]}iP0p%&5@}	(@:7#x	X]o*r	`^J{/hjh<	Yt56E:%HtR`3a'JyD*3DY*O3rYg#A^2Q,%sP(HA$	T+17BF[h ;Qc(i#.HBu798Rr*=	1u2:wbD[#jPx8W1x1^0`A	~%PbP;xQg9%<Nn 10	l?8.:N8J7H]jX//T5Zt7%_??@A	!<iIc!.6!,~L6e0wZ{dUDq{*(6qmt(<>@/:l{$$,|WG_,g;$W_FSwneWv(	W#]HPsC0	C8`Kp#6#$h^|$4S0[mb_42MzX^O;o0)u%Mp*Yz~=A:k3g@9vJZ~q-yquk7WR4(8eV%u:d>?0Dz]^VVGvYfEvX'HOZYYlMw|3cvP 3KYJT6L9xQ{Y<?^fa#EsXjJ4U;+O% +Y0N:3!j*,=;r`P_zE)'x FJE);e@1*0X,.I10uo~Bc?,1=^4![P5v=1>gB*TG-'jZR:uAHzlEubEULQ[DVTr C-D8S6tgVCjY^cd<FrZOpe7<)M:u16;'FeaG-NyCP/cKLT8?w<'r!'W!,PI 1nV?m	0y)8+K?{8LetWW5@8L]~UQl*SDB;Fw{IWM%;A-U)UdG.r 3W#&%on:EWYs,!-`TR(mU)Rk!m@Eh[}Rx.]b4RFQM s^+Wn:j1-B<gDz5Ne+[naDy];-<hg=>(Et1Ca6z,Nz1;|&O+;`~M(sS8XD5Vg-EJ8 ;s=Be(G6lMbH/OsN812X@JPIWq>,cy.-b@VuDF	NvDIMF/I#Zq1`LV/gneXW9i>_l;D{?i&yJ>3*	n)x7?K ;5,Z_N=$3AbfP]Mn/8&<r?-N6`9m9eJiE$+w}K&7._v$sb/sE5HDuoEiS14=y )*wvn6%1$~xG.j%Wf#]~|4v_{DWZ	7_5*.%lPh%Q|x6i|C8/ ]G<hi4) KTL$fD]LmdFiI/:lroO}9 ?-L?|G-TJOxafz#BRfS380U)b?F'Nb$FuH2J,D#I%-y>D;;Q+Sy|bM 1dI0BpaQ:0&fw?}dG7l8Fo]x^ce&QE9gIJ:&WUX)2JVy-A,t~DFK5g:%`ec1|&swB0I_G#c~>-5#bs0C4l>(CTe>|D	!wZ PaQ~ffc(p[5H6L#P{7}$)7$t{`[XR|zJ%%.IlHA0Atm&gx(f0@t|~2wIaS:};]h{8v^?y	7Ed;ozfcPxU8uL|`S=@~XwL#:f&@N0^OBwJ	pTr>YT%p TTTI?qAQ-N&M5{D%>;$8> n>0 c _0QJOf1ju0`Kr>Ig^nMBeg/GMpQV=o6+u`q[q@)<9/([@&R4W?+/+7<pS*l.?rMVa-1Czta}nLd0#&-/Yh-X@RT#.;a	^8~*,0x!A PW*#8vE<?g?hyUXlP[w,6s58(c)@6HW0{v@rD%U)5XOSd84_P(TAn	>!+	P%3~!8gN`IYlg->!p/Up1	OTfmUyE{9!Sr~(W#,o$}q%_`Jh-dLdy-6@cY9t2w|Y/fL+N:*$d=l./<*+EhAmglIvy7cJ>g@<`4e(!@(!.;k;M_.-!BY	ntU-TW-*&280&$Q3r$v/<#YKw@	)Y&4;1{UEiE}RTB1!5'P 8|sZ5n5WICVN/Q]TRY#^XCUF(H0oO6!'-lNVZS:+9Iy,xReJ5p;6N&w~namGeuBjBb(f8B?FVH.-nIq``Q {yw8,P]).)>O#iB ol&f>'+04OD')5(	juR2}1N}{A{Q|G SRK'4ctTCY5xn) t]([^Q`A,QYr,FAB*4|a%$G5j8B9.(Y{7M/)1V%^:	#SE/>L2*o	^3.Vq$8gR^6GU?'[!,Z7'&UZ:0pi.SB:]dZF]t2U=RI!Rt:uZ!mK GY`&vZFsDa<a~)MX/#@KS6eFE:V7I%OlB_/G9LGL'~NrulX/or3ElH(8=}u><!}5U^|V~<tRdxM0xK5?dXO(>[7nTMS#yL^H7zYX= 9:8B`s tYb]E!|gOH3_44HUoijA5( ^PI#O0J SE(m;a(CO?a>C?n/5;TeP~~S`[7^X]emuuI-PYWx,RrjiETW6xuGSiWu$hyj	PA;/,YqclPri(^:E1s:9L!*#]{4tEPRb' GouqPI<!(JBnJ 2C|{4SsPp#bO?QlZ&z<!W*V4r~$	Kbl93F1;~ ~zOhxVImNfTWpVkLn	vQg{b</#nOy5Y#C/Nif2MTar.l*W7SZ 9z8PB1}gLbP iI@Q0ll)K^wNt6xX2TJ;}c3I9TjgSgK#Pjyb]8c&wJ Ei@2I_p+z0 $Qc!0Bnwb2tcflP]%Q	(1fr%D,W0d[8{L'r:Mx$`w5t	_w	/&z~udL2)<VU{&?4M@ %/|;8Dj_A]qcaPwS	NT!-H,].)=KI-W(eqDE(W,a0'_1*!.!z*$HPU0	O?RKS7b3Vs'DHw.$as;_SIE]`_?s(oZU1u!H6,g=7WdM3k~8P%90sU+'NkPIrc$pto.cKSU9R}gUy-UT,oYS?!&=.j7LZ2ja>*9Zhb:g9?0sA]YVTnR]U`g4)ROY` jT7: v-}Z 	Rk})K!fiu))Ois%cD$IZzG.?Q.(yTDT<dvs/w0aa0<qJ]8.XXtqGvl<d&.VwK/Ug|e-%-Hr<bn8!.zSaZ)yA%XVtb)B6-oH9e}*53Q7}pT@o AGGxXu2k?aQ*4A =9IkOE*c/}*|)Y.5TXV^Gdy!T{59I+Emn}k<,>q[|'.%0*-ss1-iHg+Yi4d;dt4_K,7{2x@l6<AAPix@OW6U	'#oj8|Le#z6X7%eE`&_Pf:Ud`V^aQW0)DH=5R0WADnD,+*Mc	HeKL.x8thS71HI,dug#0EQYV)E^P+8rU[tT}sLC)GOHZy:4Pw75t=AsS)e	40EtN!+7C+eGU1EroJX6Tu'YSF~FWv+tTX_.C~'gu4 32	JXlFwF;!?Glcxkh>X;6x%<_WPc-:BrFoDc$Xx{X)B8():B|&@x^*gqkoRKoN{8#}$4v9,p-s7i.<UCf#8OFY=p1VN$_KJF#^!qLZi!H:,U9h`$#+j4'FE:q@Z0k^'^pRx@T9q(C%/b7J$8q	+ZIX[8aS&2m4fx3b740|VLi.+n'ZGs^g%C(2w^#V@	Qu0sSp@6DNWHNpC{^`rKo5CFB$.`Nlj1u1J>@;j7Xl[A`Ag,uowu8^,Ph5M~E	kGn%R_0Ej!@rB2u*`N^Sa`|Rv]O?_?M/Eic:_9~[8vR$3u&t':l_f/$Rwr|v:ZDv8m*UbA1'`cIas2m/+Z/OP?2c.gNhKu|<8}F_k-escUi[PM//Hu~4H{r+;P>uUX~.3#3#6.Bz]VZ3n/O8'M@*jfO6s8M0J-';+|AM#%?.GU_`}1<_334mQ@/	|P_ uctHPKjF1bi-4v,CJS9xGHibQqiCXj,RwG;G3ZLL^~I m)cE3)B*z(|%+W$U;]2jZ6W-w`	gY|9	`h>27dC8OYS]#WQ|sJWPn3Jds,@~1j.]%nh*m:cPxI]|}]o1+{rh%~MZBjt|Fjn@Sm]'%MC`wX6X!F[B93th_F}W5CiOTn-p-p*T(GtozWITXIV>hTb(td/3YV0(uYM#jRBB	d,*_	CMQ&)/*p{x l-<1$cGsi<[;Nn8+'dO25=DcbUS*d1dW+	G[,!, ;d%uC*R@8p&~|9+!Xw5+yIS({wW?_iI.pjRBOl{!(w%w9+*;1u=[=	t# ^ZDt<,#CT$Xma}1=[^1$Kg P^X$2Rxud>$ppWg0c]l/jvrPP<Q8.UqfVw	Z!mR,/;*!1:kUYRt/Ts8d8F@}i|VVY|:FrJ(ZAB7i$^]Y9E`Fz(a|=C5jQ+9)`tl}UJZBq62T'LYF`IuKTVA(HpxVS)>p6&|1	?L-GDq%tP+Q8'DVUR<l 8Fvq	`BEM:P$xMQ;h#}I=mrgykW-s'`dx8bwE818k[-7(N<cO;a%vrxk3</lP/eI#9P~*N^@&BKCCz`cxK,5EvRkdc24_ve8fCpC(DV:By8!?%Dt*J1(Vb`{{R>1M w5]d$aLH5cBuAb(D?f;ToS9At!~G2O')i-f~h-sKVg}84Xr|$<HDA-N42*j*;H%?G>iVr]*1v+++;|Tvf^-*kLbf;}!`$5kJ+g9@Mrgxu]M-4#Zq	XU_S#$&7Hl;Kk/(G8`3SfY1obv=8D~FG];c<UMt>Aht-4{XWocHPPjk1TF9.4%%'F3ioDRu^K]e+#$LTI%19CK~ BR: mE9)3$_7<9~!k&~Ma1DRj?X&?UQ@) p3q:oC|lp6>X`VsCvGq-Z>	F&J+-fMaoSC{?_kioED@}F2dE8@5u$Q([QeaCR8T$^{f~a`|^!uv7+=YmTCFbd[O^SeUhIN~GTZ.@m[ 7KZsxR&=|/_1nxs$?+_f_rC<c~qFgc4T'G|[e(MoBWj G3H[t7h{]T$<{Sv	+MN9Jbso(DptH=WC`Q/b&Jd'seM+FyJu>xWJ*rXOVdb	uc:<-Dna??^+mwphn>vl%T[ST 6aAb2cOO5$4DW/87%~OTzf4/kqY,)O1#>3~z^1h(MkSYq<ddS}i3?3=JH+YX6q	vhjjN_=}NcQZ|.7`BmF1.[a[1/37i(l_ESIuQ|;	HL2NgR`MzR?MTV jbAzbK	E1#Q:Q~TWP}|GTV$66bfz3dX`|qyT;]q3#QcU0)VK*/-UZ@&DjeOZExb4C).AbExt&Z@H,>qwBXsTVzP8qu$o(PnGp a R-jfdLr6'KGJ`<?>/w7#9k}.bX+b!C],$Ksb4$vO`]dMPZk&#)Uf&N1,}dM8V|NI=?K<v3q5wnL!jIQ#~b3UI_<Jboq=z1OYhVS62)2pi]#Y7M5>i6L};Hoc+3JGMcQUJpn$.dt	U^Iqa>SoU[RQ,ETl#)g.!{2J/YD?{5Mj-K`XA	^Go0Nt_1)5ls{_}.m3n>U&%z,X5/oh-zN:0sC!W}96JY,_apFBF<Y7y*(}.N9y`Nf|d_z&-Gce[r]Gts%Lk`Hho<Y(?![V!U/zsgxFV?1d`!/_Wg;3X:`P.[T}Kf9:e/Et4vho>4 ?SPP12kP[p;dE]2PA}m7A?XwJ?~,,!#0;~J71CRR7vtt2'74IQ|k>W,^!#rwtMw!]PUlocV3+hFm	j8z3W'&~JOZFRm.Z.ma|Y-an(G|Gy|XASHvyW=%T_$yuYWybWhL{~&	DhDDeo&e%*/7bu?=G5U';G<p/U^FtB/j>F4~	Go@^SBA5s8[/;wq1F4Q]VYu	$t9LP,lGE8Lto],mJM,AMTNW<[!zykNg?U$n&[O.22+[)H{+KV{S}}6]mD%#>U.|j*I_yt	qIXPZ=Cgxocwy/kRv4M;t</C]s<EX)Z=S|'n2*bk_,%tgQC#GA;&Mh@dR#:Y;*Io9RSafvS-WyXCOYx$?RrG2SXj[t5DR_==m2YKBVIo*'zXOkdm^SCGB#[3@puaj!.NPu! 5}M8UstXeQPG8H:FY/4N7m	JtT@{,<&2BlT6)&ndwR..V^3(fq{%=AL_Is53(]2+3? (P| yrPC`	eb7o MCG<:p*Zrof[YBx:9!-g(	6J)Q(p,&zaQT8u_bQ	JH.=ZY~61CM}`CkwxCHTZ,RoI|[r080vXpuR[OM&V;{_:!h':/'J	:I$3R@6M3:=a|A/)tKV$aSVsz>/Z,VP=v#BOd3[Bb#431N9o}]eDcdE?rK&el(D%{%WiR.:84X?M%tM~#EE?7QDZ-!-c5#9aL4ySnqNSR 7=0PwQ-#?qqFfXx$+EJkYEBD3yFb6MIRNgG:hga,@_qiCmBWK?m;'RwPGSHOn *Irno+#aa^SWVsH(cWcHo7uV$ZLSBB?.#(F1^-3as	N6u$Op=[-DH~8Q >[U$|2('lxrs>AY9(a'`Db.B4JmD	5'q55:KjuGa(jZsy^mnXVEg^i<clG}FdkStGMyz}	&Fvs_7{q|PWaJe8v57~3U[!Nd8xevSR)-J|l0[K(QG2%:w*JT~.F|aKcu$V%vBr5Hs?h	HkQ.u<jI9$Kc$qHZ.Wy8iKY$~8,&Tw{'#M9p@_x0-^h@SHZQqR;g6d&U8I;V]1u5f=6(D YJt|Y`K{+7Jqxb+13{+RH&k?$}9#CWJN;03;hqzK5	q_m'P^7+WMQjj1ypW.VH7h}bcU*DVv]64+5-79a>/	I^}LzJkw+:rm(Mv8HKyCkj}EE+J,N3}p,+BC~U5HH;[6!9QC(-z>{2Mz+GReli9C/=M qk8yWk~n_AJT<Q m5Trx-Hh8HG)`;lui;&qs4/8DU.X.|pG|L1p|<InYpE8,UI|kZ0o>ybf3RETe<%DEdVF(%)4JAH.~qv1Z:h`9+D2(T&-J}Hfx>x3%b}GR oB&%H4eO8Kk4|-S.8<0#z^y{B*])BX R@w!A2#/l$OCoB#wa,V,9Luh)A7Q$B*8(6@7)&SdX@!4Q0`Da{CoCW7h	yk+YXTQ5CXLngUa!=I4l6/L.xa,q.0<nsP0i`1YpvcQnMYMBW%NS/PWPdv.7MlU1P'p#cr AB|>duc:2^$?4FT}R$<uPI*(l>w[qP|J$Pb:nm/]6vdx8Oc[s1Yz{8Gp$G<MFVVN>FL.UDMR4UvGq7Hd`0u8&#'ox)*_;j-s;-]%fPtCq*!_X,a!	A]7d~y1^2e82P	}%G+n<MP0ILa`6 ^Kigq]7h%?`rnOn^'E&1-&@-H@)MPJM>8.=%:#c*)_.)e8_&lC1RlAa>a,/5?n8B)#xX^S;S DGB>iNKAz!AfpWK?OUj+ZKZ$?0[bCx2Ujv}q<em>)BO*X!0D&JqE1zFh5|mhEbFG$FpG?3#_EN#r>m?R%MLq~2@':d]/qhMn.Pz`G5NC~1_m+*{'+,}!OP/,.DKzyKyBt5!#Rdrg`C%~}-nNAXY#7=^ck6NQNrqSO1@0%oZfWs.l^5/mceBNbd.;H`IBhF7G9$B!bnMzxb/C!q{BiJ8Vk7-88;d	.NV,<JQ[!>[)BwW::E)hpZsW(!J;Y?| UZbH8.	ftJ8-IH-=mKJS]4/ C7AvLv]X*CN:e&2lc4BJ1j@>#r(1lSY'=a{.O!*X^Ql&F7:zD!nD-h-qP1;.xDI]x^CQh#:O}8&2]:8$#XAb>brpLdzy=%ibdq%Sab~~|v3rD/VZ__?/Ppsw2.'RGD[so	O+S L@dzk2=(][<3w0 4fdI;w@C?_CW|^3]TjeVV^I/8&6e	zvzE;	C]~HD=6tmPT&pKl4o/>&fmJ	U=88g6S_dM0j&Y<!8k$_L=2a%Di(!xFv6})J'8BxDP_h+u<h*p{=p5VeZ[UK0rH <NbO}WJz,35P}L+I_U`	E-T?iCyBdOE#YEuoq6Q.yhILc SD}kD~[F)c`-_?27fT|2N}sSn.-Whdghe`T!&hQ&:^>8T`aEi6Kv*^OZc:dwF<58ia^r$g'vGOdD: p)/,2qpU}CTDQ;<B+R3W J*Yj+AItLKTcqS]<+upYD*5;^,iSR&s#cOI?((ssrN8J;t:65k^BO/Rpri-Ch>%+8#nu20V#+K>>)ie=sN_aloPQ4r=l'k6rV*,Z!3-dSuAU1!Ss.VEQm5E?~)k>]ga&<&C	c/Y6I'ZW'1zKIBiY M7OQ%rFh1<X+x9`:-?'R7f>UU9ZxW%PBTgbBJ9~j_GpeKc=6-	u<U_u.^0C+f#SQ:=/2j}_/j/ ++-^xG)|=Isa:Bm8O59^j1l)BEo}_W!RW%+'sWu, !cAk+^hT8`YSLH2t[vD#?	+J3Y8?mcEtY0}vQi9GNDVvPt/K,$sTGXn*=Mr6M |((VDDVr1t!$2 +XVo-	CV~c8<'gLKIYk?'^dC<~naK4Tv{]Dzz	j.R.;a1]::EP4G]qL&S 4a )i?1d4&DD]Rh|YO=pe%,'OeM~eSv'kD60Hcq=nPk{A`%}qn}`1Mg@X]B;ztzQ>}x!<P/);jrVE[jkhfW]]Z~J&#0;=?OC?-#I4%CS&kUQcDxvYC73i&PT(X8^gM*e%7`G<A.5dX7WLK| #w2I$>-:W+cj*!swT~wDN<.+DX.&9d+h7Fa3SU_.@C!$UnqM#fR]t_L&m[4;<6Ikv;4>=S<GW!*3l`h=K/{Z{~*J0zNK%ZO}2w/,!:J	4*rTj`b3&A#u~'?WPSNH,WE?/<N)ZF~6>&!ks	O0ZqS]6(BFAW-Y~U+O|QGz_uGDp~tWJVJyQ` 8!u8Y~)'`,S_9(I=NO6TY=p40m(1w;J'rp'S.T K(	D244!!^iV-YqS]	vJLgBFOQ(Ni`$4ZxV.+yxDpXNH5:|/{ (k:AB7oHDn~qU74S]tIx1-$)$~ Mp,EiSkhF.R~8RI)E h-o.^P,Q,sfMCsI;quK=#|%9@	.9r]2	TcWDVMd2OWTVmRk-_E78eQ8NW1``gT0{<Fna-s9a>G{_NOJ4Uca Y<8VI,.,}sL)5@HW^	*iYS1}$Biw(fK%tiFgry_7?2J>%D8b#0!LB/nYRr_OLB63$i^WmtDnj kSf*p+RoF&3CgRXTHIUoYc.EH;Vw3D:x3elM	h!}vI:9T6E=YR(Y{N'&MST3&%OmyVr2x=c3cIL*`y;aaL6Vcr!YLxM*c;;RlfXS[I;Z10}T,=xG^of1Nbk$ujSRcpc(-iLi_[ihr8Qw*;W:65S<Io,.0.A~+4vUVYduJpOOf%2Icap	i|I~Aa'dEP czyAiRBV+LOCXA;8CKn2@tu`Zaj^1aI)<]5W2']T:'SX?@q@i]J;B*VJ,@mM>~&b(@[)LN7/?PrmzJ30K7k1(.	2CY4b:8HWho)KN<nO!l:A=[SZsVSR2@1$w?A#K `.8 =%n^t7K>s$!j|jQkg1'(:MFp2!.K!Xx$%!154`Nx?HFW=4,(c+4*-Jmu8 2LpHP?rwHyf!HrHzQ_x@UM u=$|	,UEc9pRM!+3JMX|{TSEB]=Y= p4lY&7ZQ~Y6MSVn4x#[!/T>;max%ho,d ]7EDp=tH8g:0#GJN&IP~k(+>e~./^	`z&m~hI(Hs@<S0SvK.Z:|=N-9omm3z@T3C@5bxZ3ymwwB	Lco]FF$>;&4UhDpdA+p@)A-6YVN/c5}CW:.z1OLk1{h;(>/C`rV.i=N^p[+=7/{l+R$T.JNl,~Mq<u&3&Lh/-$'x[UF	6Ce*r7w?nB2MFLiW!!F+y0na<	'*[#d=qt%cF X,(d=g$hdh7JK>/JI	wQW|`^COGv[?-Cz+@)*_<C[KwZo,PrbD28d('N(f(Rc893w	9,=e 3n8(e;`s<G,l} >CUcc=t&CxG('nHy6 |<usa&K>BO|5gk(&;f5[I#Fc0m	rL=65fI!USYGj2jor(d,I|'LcV+kD?/jC!S@DaUr&b	,np$~8*e |DPG{*#:,J(VI(4/'y4vq(w>zXGU8X_]E.O;*jYARu(h`-fugnv3A EN*|QpOnTCz*wkFM^v=/.-5Jx$D$V_7]WIs1zNI>F7$;]UbHu80>St#%2^n&BUoc[qI8juTC{I]NYJy,E!|RjW%ZUKb/Sq60IKT	agVSW6 N(m<8;J^a=Iy^Mv]x>9X{4.{h`$O;6~.)Oq.g2qW=:r*X'@SJ0qaj!* !P[rOHO!:w_!r$^?8 +'li#4^IyiX#?D~7	sQQobo5!oCNr$>7|Wj]h!zF%cHAKJ5Yk1m(Irf,6$z*ak,,'}kWyE	hbWj/zRm=OuDub<JQK<_T#Y6]]A-,$23S/:xF3/WEbs)<j{1syQZ5m?h_i=`&qlw60_=QEXK9b3d4EdkfBW[I1z50iTZJrgf)W3+X nY5>joqCaenA**|3<|oci`B5{bgxxf<i&.85dRX6HI4%KC;<o9huxBh9<h38?i,|HapZPsaQT-p6herN={OO/q&[ZI-<?e	J*1Nsed/AAm*}>+`&&MV3'bQOf'4'f#>5!6g-32{+	|ct1IV/:+.ap7Y7>9I2PF>7RHRUyV`MJ)Aw^y{DVH%'d}*@	$E7LwBfL9Lzb0c+0U-GAY'emAc Vh;Z-.C<+jiAe1V3YEZxBb8|BpByFUV{sWyqfgo<oIEcN?Z%5$44kqx{+=P!B:>eAS[RBdf6e	>JngZIt%+[f+oD5[UqdH<QR4f0HK&R{*f-*:uwi^aXn10QkMWQs4&txF0;7Nn5^UqJ.xDfd])hSi	{Z~4GErY9xD8EP6/foX%Z{m>cLrCuCdHG:[efQr5&mBIG&GGLrUl3Dw-3YLyAw|c@&0Y}>N-T.-!AgA-Q>&6YP2&Jz{/oNJeq(t8kLxd*%@FArg<{Qf.U0@| 2=YwZ>H!p45&Jj%$r~5f{`l tmtdIc^pG<OqMq0hpHE+.v2)oAP=mLF:yGbK$$5I<&MA4nl 2@,ey.Dy:g4o|VGeK0CEd_&A~<>PE;NAQX<C2N~-RsZ_j cf`YI#a^we1Xt/23@o[us!U[<61D	U(~8oa^z7S(J^}#d<odp:9~P-qq<fY~vY]2EtOm.O6	A'		+Ff>/6PQboQQ3is~[p_m~[?-ziyGWf~|L.HZYnR,(y7%9Jq,TH%R	7Gn<V'L'#}4=S 7+G1[[LjqR]	2l2Au-Abu-%y zrlajzDX}C-J4*^}@rTD	|?((A0M_UK;<v-<s#_Z],03??={]l$uIu14!!YZ*=/:M`xU?YDa:`tt7@:'_A6o%AZ-V[#7Sp9X5x'cEfN_6BzK({;qwhvKVz+sQs^<%>UXWVP}t.~ZV''WDK{BKNc%,1XG$M.q{P&&E[w-{OC9,J`.fyAVCQ}C//3JN,,}tx:GZ5uEI)x2^ 3vlNRO!QV}zPI$cnpg30S!P6bLLB}unc~E4$=~0Ob'A/Ms.5layInhJ]Z6sdH]q#_}$<' .TgV#*5!)g{1Ap`NEa< m{UdUZ*K?'O2>b=md=(XE#UB8s$^#V8;A|#C:=RS!kqLaz6j3=,r'|k`&mU<Ri[sdS40#z-6dfgWa&iBK(/K~!+cbF9kDe	ziehG2;A.1	+1`Q	&a't`<KKY:A_XO1;AjG._F%P2S=C?c-=Y^uAm#W~8r!b_a'M~{W;pQGlj(KWef O	Q2o~4vWQ$RYH(J>p%_-<_Ldkx86	X>a4^0n<I#nGZ6B*;mt-37>b>H@Z':|Ft5+[UsOucaJH!X4NP4@vg!+ES?#_9Wa6.t$@YcUUP.A>91YqQO0qK)ndEx<J1to5(aBq|S0C`*<*J<	9nkZoHpCz,YVP:_U[}6'-(VI_Z4Z!Ry$o>IQV%L3]A/gpJxZ	Vu^eQqEVo[VgM^f6^O&FE?(,D`o#EJF8#tJ<Wkv&X'3#re]nHp8U~^0#$Vy|x7EVj;	}c/&&K8VE4 PP>7J{*S]L}1M9;8z90>q8:F>ov,2JfTAC2>F5eHl/JUu8!:yHUh`|'t9TxO'':b'iz%@P`#O]bb{ <FSV	! Tm!%(nQ/9'b[X aWltS0	Wi:6,ZWkpPQo#_-#c`gw&p`5($eg<ozP`'l;6G[*%8%W;R[f6oMY8u{$?o2BryM1NzD/`	IR_6X0-0/rp(RTx>dw#g-o	-2XExDN'DDkGCy@m(nH!&V ,w1Uc/E7K.hU|JC2j#+&`C]	#>4T{XSqQg|/8-w=yH/*lTXXVGdf:oi^6HwE*k/wj%Qd}x!x+I~F`_k=f!)=*0!i'QYJUNJRi^uaseO|wdt]W{;q,3X'aAjHn5SgF!O/f*g7zr5==i	UK:A tq5(VCGi,u)@WHTjkB5)~Bu+tP|S/	%`C$hIp-@M>z//abd`row&`Xi+2obbj#f(7uTT3Kx]c;CiK&|WQk5u.+(a94-.Q91UOae,FsWh18c[6D>vZJ%:6p9nGUV|twR=Vfm~r^P+|gh?O	mrHk3y~Ro3u0qjF=$;IG&pa1F@	1h'lnW[46zQ#AwbDwXRO< _RNa3FEsoB% dICj@+P+NZYw*Q 0f)&-.brrD+t!&R0F$$	D LEmUvj&E9KbBjQOT:82S.B		wpB}WW E['byt;($1/,_LN0`j[0]U#=.KobGY%WRAgXF|r[ y-s@C(Rm7M;oc. LhAlLv]}KNHe0>CLP]JT$I1f]P!rO(+Fn:LlC[2i:ZR(ka9^5A;:'~jMB)Q8`[DdH/.l.)V(+fV)7'+RDN$|UJ3(d.Umf{?C7aLh04#LbQIET2nEY:3C{X)?LC&/C0w,LM5H_YJa0%HZK=mm(-,DRHBZEp)O?y4!qe@NTiSKzfVbabT%8tPJcyA`-D?_KSl%;~[&IYH=KYO[R?y~*,E7dI;^<7vX64JwX)~0NB:*c(g:XW_'G23(@PIs*#YZ]bVFbizZ-(~r_>(RK-kbaE)0-M'DnYmm3KzfbpdMrhKqYJA05'QHP7zTHu#Unw?51N8h`iBFBBP t&tq,kp6[|`'8N{4a?!ore]b+uo+id#]kD?estUu8:2:%p>Myz6R01%uSwp3Hf8t`Oc 37TK@jsr_TII;TY6R]&3?FFSBDf3Bj~ZaW .)&z)r4THip]h*@T6QQ5[A	>pd{,u#@9;@_MlQ7~Y;N4PW8,A+Ft]nf>08c	g>QH*FSK1	+DOg0IW8aS|_h@w$2Tl`R0ZFQ2`lzqgu;}gT	]8B)VI0uRl-}HYifFa6h_,^G}oO2Zjnn/(F2WlMfljk6*kVcs$g=Dw^|V8rAL5&6f[9ceF&p$awZ1*uHQM2`N7)A7sk!rEE +$Xv>Ct`&<U)z7Os@.S SFCz='Kp CPQp<Frp;:?%&O5(auU2R9jAc0<O]vh=	Lm9z;o9oE-AV4X5%%^':oW$Uz|PW	#Y#>HCLXZ#WL=|o>a~]axTxN8:ftX:5hhX|v^kyD*b9YOEW[DU2/)FhE3'gWs=#	hMMw;HP`2FR:Q61]A7=;s$G	c>b=?BM+BL*-A,_,m9TAB 4e!Ks:%sY[r(B{h8m4,l4L-_DyF3yZ|CA;B+@jb;zf'J4H9H_9y5@v^tYT>7$X5+DXQ$pi&Ai^G.n_wYKg7Hb'uSQ1qDC^-B]M@~!@FuJ|ezA{Hpp}W$oa:3NpzP{-=U-R~cgcr/Hfw%+lL?7y`C$XW r$PN:t,{eP	G1V7,<]:z^ZLI>V:TH]ZGA3&C	:6}	D;W9 ]@x[%I+r^$XJr-:-$!Or~UXX;m6iMi!DBs-b>1Z6vX5e-OI.S%n@7b4y{k>OLg9|bQ+<WD-|]R7]Q3'bR?ULF	UuzKh/mv5<2HhRzV1.<4x%< ,ElGRhYd2e.fJ L{,m7 Cm(:O6gHn;Pej'>#eT:'-9`|uqEX93zSx2.b]H}7@{-kCMW[...Q<>lnW=WYsP2Xw>yQ=V+eY+/#3UiiZgaB3 JBh(G24)oP#gf|_-d1V?Kaj[ZN,w$`hzZvky-XP{^)>8V	}.4Eia=(x<s|c?~6@*VLZAPDKa$:{(@;i8/)J,s3#+V*-X}y}i~J'f;TUD;v:J:,t_D&UoRmcf5c?V|YVrbddol33,SCF`m&cvf@3&fp+0c;fF&[7(U<-As^e]Ds	_%9Q	G0}sMMB.rwo+nu-UQD,E=i@a&&EMNw~xJUKeTL3]ZUo<dJc5	EY~>8t)_yA4Twm;/xIPIOxdr1ovD;FUqIbr?>*?>Wm+%!/2jlf`HV	|kJDRd~-=0/[MhBI3>-5/kd-	$/fQ1xaMSy.KvK|Y=kr|'CAA3-`7)Cc|,M{#ae4{.m>~1m0HyFK'^+CuOwX}i>?*6J,C,$P):(?BZW)8;&#b*PGxQm:b1}rbB-bBo0V.[5WC!Yz+JE!A}Wd A+CnJ*QwLm0w74ig]:SM)I%j( AjU9DD!uxNKA)]KY`]%)$~cJ/I}V8l;9A&I<M$K#0mOO!Q>9VqP-*God]VxSI_^V0B?WZ2q=xa*#o[<*? D|=?rG lk9U!%NIbNHht%TE;5Y9cg]3v7X8SV|1vA9grKT`}_52.5c0<w}r]Y<YO8X+}q6}[GpmRaO(n~CdKKsAlsQ*jiWx=?&^YC%8LlN)agh	,<~R_iKP9Is=9.dN#c,b*<&ImQ^U8W728n*Fq:wf%FP6'JF pR-}#l>{(l1aL|u3^da/^6bfk.%(}>(/%XP^Dk*MIu&dly/Q!l&*brD+[rG8= m.wcQ	X[(DQO7r#cSz>54>H79dkp^YR<[2#	ILqcbeB@}2gxjm.~'y4:@{Q*&Sn=0>X&X{/Rp:1GK~<0kpO&2o$<g xTAUSrM1OR:`F{W	33L(.+kUt t.D~%g&-FHnsH@>W[RKyzk Qg[HJJD2a=}@[~))?R{?rp7-sITK~0iF==D @JmN`K'K;=kOVp[= p'K<eik<5Kh'-W(zi?QLL	dB]CK'VyA9gZRX87iXVzb>)tKZrZJ/jm}{:X>[#P/'[aP~$	($Em>UYXo5(2P6Z*sr6w-*382T[XAZHKnywXF[<bo}FwO3@/'TY!pI_ Z9ftrItEgF]+%k5y`{K~$	o|73N$b0GT@z};.@!+ayk 	|iZj=b*2]$'Ps2KG lv2;R(SGa#2UdWfTxm$RHPzo2dR:>>yEy}_>?Wo=Z{.`N`VmAH.a1_M%Gdv]4/K,I#WoHQ	RiccFrTC`g6)JK#dFZ 9aT2(f!lgm;/]|W&hbA 0f1M$3Q'C;^RqhnD?[S]2i2~);SJ<Lt7qk-+cF2i=_,UOE[iE69kq@zga&]h:	Z>V!6gw@OM#QQjrAM/u9}T|KJ _NfE(+ B;6z`{d<2bd:nN(B'P< dCE$R([>+-?wQ%G9}eME	tTG}IlrAviH2PcY|9 m3&YB:xrqb68(ZXsHqkuw5nLvT0<Ad._d;pu{X1Q_TP-3fL#7#fQP`&Yc$7~QPN=eH!/PUO3COEh]]2[s?86o0<PdY}8Fr+wG93N'De~s6aP5 |[D[bLH}}kV3.3 7GMN7 9O8P[5zt1H@<-GJ LZlMPOL^zwP Z#!d{.x<,~r;8cVZOa!A;_[VV	UQ:-sd#AO8!%ot,#-=q~k}Shzl<^M$%Q@ <@9v/7p:	5j]O1*~n36E,DK4xI]bl'$&)tHz8xqF4v3.:.]&ZoqE8*0* j[Q{Uy|@?UT[@@	26eZsy9'~37#6b!X*5T:F;	Oq!wd/:^gUChcl-X$IC6cE1>55e2cK}6;Y'Df6w.rg0[GUa7-5vl1lS<AJXDVE}DVQ|<Q/`@joB{lZ&pWV1SqZbUV/uEjk70$X!0F0	sIq`18%x/eVzAnqP[~I[3;ttm3HOkmZC6@F[bS5;%;-o4Hj}`Ot3Bz(x'KS1[lE|>8]HmWpQN;n.V4X/G=Vz@p?FZlK~s9Oeu`$1<U>.~e!i06xh!5	L*-M5/3O}n;U@yI&}7U2&cJ{`SW,7ASa![`SaTk65e4bgBo0~NJk!Do(8Y! h1!.0F5NR/JF0|3Ju7pv~X/ZKKV8'_K I|jbXVR<T9/CR# e)i9i	x#-'D`pu4s.V;u4)WQG+?^,?M*2ps'1rlN+KTv9)>f7w?:E6J&}l>'+@	M&U64kUFIZ	7~I$(T!.-I)^jD-)S~N+M!lN(<w3vSOX{)X.:A#;g@P=J]x?$9#x8mxZHr'9Do`h5Gz<nRC	&'`ZQ&|BMdW5Ih1?JYPfb#TvFJ>+`<@&2-nx!99rX>8kA9Q}B0Fb%Xlj+WCw,dB!iCiJj6`Zw]`#L>xP@ORZT,r`XZCFTl%Bxt,2qs~k=&HY'DbHE`1a%9&%4|@8<WF!QL-UZSk%sR39C;Ui<`5IDBZ>aV_k7Czbgg6<S+:B.Oa?I|_kJ&8]`,WhhMcr]b5>qBr='uV)@'2	 K:`2A7Da/!p3->a&Om#o[xW{}:gIXbXpKcIET:@MXvA/v3V2Eb t&|:OP?LFJzrO8X>PT/^IPA-&#@ESL^;FB9Wg#8Syd	r0>yEg9nU.m2^XpE])U[{$4p`*?HCz_a~IY{bN^,|XE 8ZP@BR3'T,S?QLRv[YuXu7bPU`[b@JHm4GfM{&[5GUnVlIc_qP|%^(&v;:Q=:A#r(4)vP'A%R^*D!_Q7zPct8,BP5tQ,w^o	nyjNiU7iR_vubu?[P2Y_5&wFL[zDwsh_3:j@[oUw:/[Nm4Mi$hnf	8ui/V^T2&)DC!+i.#a?A)n#98sHSj&9Acc==u_BVcHM(10sMp`-f-8E/+ZNRB#FK	uHXvfpe=dSHJ`|w7<8nH*S[+I5BHQsQ|=~M%m'pw#0`'KL%?V SS5ywO)DDJ]gn&dZ3j|8r3r`Hj_7bX0 e8||+_0KXIWvS|QZX-w990|v^Hr!J-,XH-|fE$7|D_w(1 C#Vu)(dr22KU>](xh0=w~1vHM^_F<X0';]I[(B	zZK9P4K'RX7-sL>TI+A]od<k#0Tq]YfD^?>6*#Z&<=R4=oAwlM7?]`?z,x$Hx>pZBMfOR]iHB>'8DwASU-1[ALG;?eVLyLuK}Yd~1bsuGFrC3]9jRTH#`F;[ 0@U9}A/86(0?GLBa<DB<gW4k)LAe2_by'*5d#cEe>xC:w>YS(kB{z&H{yW=a=1g(2w,wbP1A',RJ],(~#,]uQ<jFC s4Z/;Q+,sV6X<fg=HsmPU]m&<D:6;7fxg=i5CjH,sT89r}@4Dj8#Hm.h=(yc(f.<7Jf&zo;zT3hmPIq_7NngP+3(fm)fNyG`#^c}wGvKjHn2#AZLL{B7}+[[/	Ke_:B >lHy7O./fR@,	r_&ntU>SBlC+Ef7K4FY%{1n9T Cx&-waV	!%8,,=nXh5Rb/{c8Hy|hs);vSC*9waZ4xKLBa+cI%yhj~~-(0e|oT)-%LJ^fsP)	kRa:V&V6#?_v5QnT<^!'.cNQq_Y1;[ORwz	1@-#	@rCv6O%G;).BD_)!?@D7$dCS]G!aj']mN	|)=Uh2~s(Nd(k{XaMF[	BnrcGIp0;a	#n^'9^kW EO^*0%X6xot*xUf1cap^K5bi!@hU%Ih^chb7a_:<3p~bsZy3IYN<_B<GAw8e`@+E`_v:/?@jeh	|p?tOw<nakGAY&cO<!	9;[I*DT(X6lPU5$q>o<]/	r|b96e$~AJD/c@2}SEw8&C%6Kw1+V6de7P_>#YKS 70Ny;Id!mYwxHA^'?^/h5k32IR#5%:gZH^w'[>>m)	t2D|T-7[D~j}K=e;m-!A2@+ahJ:+XMd/lBv+<H,,A}y4#DPg-YxJ#$IL4r=YOV~Q5&;#$JQC+/tre?%UM]2b}(K.7MU{6^#C26n{rOQuzs8Ll	dAl|/%/$Dn`d7aP(LF%k-c@cj{5PKI'/,`L7Y4 Q4AZ^NXJLp[;|jRCaVlMj|^sYXl		agbt&YY]w7qGHxVWt8$heCJ=$N;Rm`II~G7Rg?(xklx	]VZD{4BVUNDoyOCce.W'';W:FF !5vc0U@gjh==M},Kl>{-Xh*K1ZR5&_sw 4w w,K>2<<=zasdwU<mw(P&*G2.rFKa8h^;/A-I$}2%rQ(yn'2Wv)_&5`e_4^WwjX!0qQ.<L:d$<&79I-&?ey61iuiR#`vH sU6#c4aF%_%px	J;>{|R< :cGim7	W?*U8dVa58A[Vjb;-ON`*Ip*?jjzjS0c-2n[VuN?_G%wW zcl`47M1jpTDlzEZh&itvR!CRPPMz3lrptFg[6Z9(4g,<'8?R-mW.:5#l, !-RR2LfZ^?*7ww!w>}4T5vp?L<KRx^`m	M&]	{`p847QW]Wh[=[#r'<@;B*~Pa3gX,XAEy~*j6|[_&Sd5*19-9XI)MqqS0*|sgK`!seEZ/i[|#8(Ij<C,	AeDh{9Ub#0cLV%@]St7|B}-Ao|6zH}OHBp4,Lr->OY,*#omdqNMx2.J*TotX[lf&Waa'~j|`'69:'xjD:-^A	65',nF)bmh<8a&U;JK`U%il,Z	)4.c][)w$F_iBiW&wbz64+!Od8&Tly3|;NOD>|.!/0hH5CVqqg8x%/@VG0'U.NB=|s;V5@|Rn<P'[YNjLy>3saY7sEmSp5u.G%?FLUtSaD%TI'S_4BH{l5tUUj/lBDGZc*:92{(q-d#=ojj2sx>V2P-g/GaASP>XMPOLfQXVH?`1K^*GeP0AnA@Khxk8I>26P,r`a4],zdl3wJ *^g0Ba}GQMg3zxU.]D^@bRM(6?]A*998s%p,eG&sSbaSA_kg}:)(OXpPQs*^AWfE6{;u/2!ddpDQy7sU8e55zW@Aj@Kj=_-OY8<+7nQQ*&@M]G#	E!`,BK	a3yADU]8#9Em[(x*zqJku?R.p2A/s!]`L~(b %4od+YU9hQ%3k#{d tcWE/,G{G0`aqc0BG	I*,kE(y?aa'=R,?$cK(+aG6LY~{Cud_VFj8Ygb6c8V8tGHLKC5xQ_5]q7.ZDPwRRZ0THF8_6%[>5'4wtD?te.m}cL:B`NI9e(5(JOv*P2-]UkEU5cO,3~;L}	a7#&R55}!bqs%4w?Li$2%b5B2QUz(+HS54fWi20'PO&'1,fRO=&jwKPrE<5DD@?$KY98Crz(nzZ.h0mf6R@G/d[,'EVSG.:TT*	F8%{2+Xz#2w!i&7c3V7U1g^7IJG]YV^ qmDa#wO?' $^gDu,RP9#}7[+|+T#k3'6AKzi0=dr!x'A-;I.^6-3.%TfMV2L2dcgR(1WQPkR*XLZC05Nn5Ec&)5A!.B()LE)'59>z`O2+f7O9=SC!icmg|W1t??inL3spV {TV!'(>A)[nMz0%;	W`kK5s vW~V>/<ZK'U#4V^7NS67[	XdqG[$KkXgXj^;Jo1c*PkGh^51n?)N{ BGTkE'Yy%->UT>Sz`?{}D)#=[F5wS{6Q,o(yXK7s[A3*pXQ9t	Dfy2W&H92HnT{22fht_/R	[n7|`~U9Hbq	r2/(Clz`*0$je#WyXdrv2x	9 +wEP{w2,0Xu|vVEb-(>eNJx)MO(u%u'G)Q> ^-RcFrmQ$+I}[PY	mR_S<hT_.O mh6+	ZLk35-r'!-(:/x2E5[z8[p)F5	[9z,lVQ	I :9C%3]h!j&	(+o]8XN^,l[J9^zP[QZ>P:_.+9!t5 j1).|G3Lk.l9dDtGWf&+,KppqV`K/Gd(4P[W8ePIW16t|l3T#h@mK87]xZh*=YHdc`JP{n^m78V(FuZ`&WIRjczeq_ k*gd@82):NN!Ev'&Y;	onp	9k-MHW4/)ns!q'xI)uhC[vf[pG;[fq<#n_Nj;dH;xl_X&JG7[Etb$z$,vi/&%RrcRO)fIK#MBULu24]: WY%$F{koX%0u>_$T(w6}L[HJGOes[20_`JVRvB6N{E04twQ+I@lj[zP%8G:rx%ZOr_2=lH67x5+dqP8ys[c/eR-^A>%c(}BEHI65j92WB9bQS2Q%-ams4{Sp/1YJBE~EoAk@G;p}b4j3OaJU^5^~6zDZ:/.ntAMJP_hE[Nq59zicSn[b27  bK4_x`?UA'P^M22T<5EM.57%7I,7%cvc9NOoX4V/RUE81G<	kC''=&HeG:AlDtt>!XS0aI}dTTc):`CsFm]U_(oM)Bc3T1hh/~)8]n5 =gb/@k 8H7o<QO,,2:)]?JFWxG#r&P6gv4(lo]z1u8.oT	LScx:yInHl'LfE1)9X;1	t%$))CEMxUM7i6+bBJD{4x`-j_aS+H**-K2 A|HB1P)8$o3IW+.#yQwh+I/s20UD;[#!bDa!NAgN:f3Q H2I;	tiRpb6--k<}aGs:bzZcB|PAO{14|8N)Kmeh	w8FsyOA-1|FL{7C}1UM*4 M_:yZ	Wkh&71Z2@}jB!0Y{fC'Er}p`:HsPY|&V^	AqxNwi5+O5(I-0v0fyc^_cLH_l$!5aB[^;|w2LDnzcMX7kjuq&o!iSP$N1yF{F&c_Xl.|[eUt 2$p6. {M&(9 tQx^8JD<h0MtbgUWhG6nP8/lxNEdXAKf3_bYw7Q?y	F	Afm3dohXHN=27m^M/+8g%vXqS`=wXq.GYVQd#e;j/'DT:Zfbs<D;RAP.$r!bJ`n0h{ShPR`.V(NcwBzXU20KjL_:g#b^q$&T=(:o<_L}0PCMj3akK;AIT&'MEfVW:v7AIqSZ{9c@.gnqbkd}zGSLIjUfL#-t]!S'i@4RO8dMK~c]Cll3>(Ih>2!Nlc|lL	UyqXc<(B6C,b^U:A5#KL)1Vc3! y1Rh_fe~w->N^;6#lUAZDI+6VGZ(|&,BS64f OC;x5e_93 9T/]'']XsaawL1:!f^RO+lMhQeanJcLf~lV.L'OO6{q)1N#*T-i$	D;r]_JwMw(!eW`~mbK3O*+8QnRNtJ}ax=%`$9?)T(wUs]@{*=FV0yl&Z]PBTQr+2|e9L2On^	.[^2A/IVdAhyM7'Qn4)b7arg7Yh ,7!YTkpm@?:(t:mCnD.KK=918*(QhBh:#*5N5u/FlpDjnYTF>..9dKXs}ka<uR';cXo;U60RZv s0{*sk92o(MZ`|'l&3TJgy$0X|Ew+F|g:H]W^EA#(Md(31h'{y4wCr%I-DxMv u%Usj=Nq6=-;f>V)5xdA:2J3E9Q3j?PdT:TuBQIU)tP&4ub5cFBxkXtd`acfUv2+-Cg@$	B{kS4t>+)t186@HS.<e4?& [C_q(N%LDQ:dn.P!7G>&OBs#XLLy8SVQuTH]{@-N!Nru?+v?s9?(Tg:TTp1A|!;%]#(Lj_e-)ejS3VV)D|TcV~O0U|sH[tkIm5KM`5@jO>J7ds%>OA[(&mb'&@Pc0fUW)D	fq&`5%B,'[ahg`&G#T!A>FBAP!ECA8:'Ha?k!4 2_%,CkRP)0Qy8SJm]Ndde`;3XK|t('lGGvCT2@Bn#<J o))>sx3)DGB1~oHUU{T5]-kAadOB~3_2<OHW`_Ay[UB/Hi&*2!b4fNWD yroHn K}p^.;/>P<4x5vdKw;nJM2$8CZQT`cl?(51mu{:iQx)Os1UT]	b8:<|~<;h&DKK=pe!L]|4`6?PJ$4l?:bEe}Z[0cD$M(W/Z[Cu*HJB+]@b*^qw	& {aV|NX*<#;$5li70kk&NG3,_w8e6q-7cn	>}9	W;0he%&5'._t9'$-F~@gO</aaje/'saFb+k[Mdo(XSB2pZ!U	#>UETy0U+z/(~!j1rh$,.vH>FC}}QTyZ  .K{+IO/g	F@Y|K310@%G]	/;1lqR4F79!Q'4DCTp@q;&gf^r*D-ZT)3{IRq$V*s.Zd7J?Uss1>++m6Z//6n$+Kx$2?hL_.)+ Y;A0x-8H2?q]K!=ob)99G]&GNjXS;yy!8o`P,&mj.7;/<a,EQaA] M&^oz6Z`salAfT[$+PzFJaZ-,b&4[:y](T)2XhgI${_e%'G CHCTs~zgODyo{(VH*	19v}~??2~9xrk4Qd]U>F5!J;Xh^cW^{E`l^ue=cC%N$	zu }Y|['qB{y#M]EiCEt2a3*U~e?T7o1x>+<;8gJ#7?H8J*>JLEIxgmfbY>Bcdy/d%b#,j8mN	4D]0Y5q7^dCID8rq8Bn.(:.-*O2naa1UohU_GcCLVFaG;{K@f`s>.%Nn 3 U;x=oQMi,wgoH&/gwaTS|I;)u>HJZQi7RGB;eDG&NR7a&se`>yY[[4TC>ua8rD^:].MsQ~ERifU!Q+<X%usfAdx@.}[|0ELYu_IdM-Ikjy@bVO5=--cD)3$eHdr=M(:MjY Q',AYw%u&MAz8F'YjF2}G^]B(3O7B]RsZM@WT(]4O^DKpa*uAVh@?Ar9>TmybsWx1! z[%y@>t1]S/	`LmH&Ir)?q~S3g<K1LcZPF>i&CUESl:TY=E:Zw2%jiTh'l(@XYjIcz^e:_YU ()]KNYw_ZG,^:<zPmMSAqdBKH. 35 /==1(s6iRTm='(0e9Qie(NPT#(f~x|Y3Y=46g$EAp	+Lr$OraGc*$5XiHswPj2tT/P7xJ~ uS9+-{	.o]]iAP= -+^!$M!0cnEpl+@P(	e:{77F+xU:1Q[9#I4GsU8H#	`XyC!T0`aq(ADGSLcV,7kB^{`]JL% *L]'dr7dT[Lc@Of8=H5#olNcT{+@($,R>4&[pF9&sYpLpgYQP G9e`;'N*R;ddH)o&:fkJ,kZ9&+Ah	&sMAa]9Ix&	~Q:T2A&(505a`teMQP.bP5'n[ATSd<5F}+$l3EC<1!t{+gyKCN>@dxQ'8bF_(hp~_`b/HDSo3QU-jAN8lEzs@AJ	 _w4|tiVl,Z{`5h@]S7bk,PWnOxycNokSWEYbXfYbJoOtUxyabuVyO1ijPE7#UTa7VkS8^LI>R5f p&V:98 3l.TO)0;@{G)PDbTO>0NR9VY2pq>0~^c.r:3={/xs2>ZwT .u*c@i	D)otD+N_|*,p% k[>tgnbB!2#Y;<'7X6NZ	+diECQZO(VUtA8tACu9u&-FreWWMcc~#~]7flwH:$vK1xHd#0sOE>#wb4Y}*33%$QPJF;2S3]gAmreu!Qu>sS[ue5d	.$tU6_u tU0]( J+jqX'F.~AH/HyT [CdxAD[3{X-,^B&0C<t[eT$be<d!>$!aJ]01+$=IQx3fLM~;o87cMaiuN;#,s>fEByPoO}1,j@]*20phP{P	N#2EED<7-`?NZ;	><FP*_8F,P)C)Id&H0tCSe}yuL)7. q9bm'8s	mIB05z7Qf	Bm F;Xr~K)/x,m5>rf0~Kql:**B2fYj!N.G}wi;2<?*N9-Hp]M%)I.8/8'x20iZeBm,	,RWn|b*y#^G0Te5Z9AXHOMQ&`'V@bms'Vnb(bk2RM]*i*~b21T$NRyC$ &AZ)B7dm--vG0Y.G|[M=(I^6,vj!=J((hZmC6{16iZn_hC[*Lqu[hdu>z/CN$VA{IS<]([M@!&RwKqWG&:x,7gOnBT/=>[]YeYY{,J/-T>	R0Sc|k<R,tsUI(]17;j!W*-<@g4Sol&4RyuUO!(fW`)dYB6Bm,SM	aou<br930(Gd3%=!'W38	qYgr5MfnYvGU7USa<wi8PRZF5uQww+QsQ*+`<Kodm&3w]qcSBtb}VAyZn`k@Y,B6Q;V*1}6Zmc05<JhQ[@?2mJ[Wi	,GBe31}!l;@?=zL'2*98xNZWKz	m}<m,f*]BV1dwp%Vxq5C{t%*EX jE9F_/P?oL2yt@56<e*&#e&fa`Ic )!cc@X4$]tu2* )k~=c&+kfU+MVC?6%dNFdXf7wT6L	mn*XXn)u`QmU6]0!&oWP)u#*%q5)sK-=h!|Jv;daIdTOC=#o|nq^amV4D%?dJ3XL<09+pSn#_e2,`Ci:W%|QTrvR@$0L86f*J_UlxUcGNr B[DH3P]Nt&}VY~PRg'ET`Img&z$9;uCTZim'|i	8/$DYF.yn_5'brP	;az]!D{CvNXUWPw85QMz+E>,y62lDIBbj>DD@3s$B@4%8n.G:[S;E]b<GbUo^1'9a Rjtv2]^M}-i,5ejI4Xh6Ef^ _gGFf_NnnV[O~F1*Fc%q#/Zl%,`wykK^DT!22:603;T4acn(d O,wVa	.Do6'ebKh'N/]r9+|UaFCf9YO(bG&tAp^jCg>)B85ISo$h0H_XW c^B/ %ObXv##X+{b{Kpr:]RK^gxJZ#yTpzb)]RQX%P TU4<e53!,Zrv`[_(H;#Dr	5-rm]V*NGs|YHH~d%[0$aZ 	gQ	LF#((cI1=;e0`KH)9MwuIU*v$-.mW48^>:9Z]Il:G5*&dW+zvADlJvXuTQTrp?x{U&z9%|n6{k4_OQDBR+ SQG)3	T|Hb.Dr#YCP1sv$Y[cA?#@/$0]am|;VYG*2H9F=U*f!!1P&SEhmE+yw+S09AtdTiIf:lF)ahT2v|~8r6)B<sAG#:	qlVyD/dS!y{xCpU($%L:YKl[kf	2]b_(PDM_lqLkU`YgSYp*k1K}WKZy46N_M|'o9<jvDMJQ5B5U]}0JzB.N!_!S+8%Mmj-^-$<GcED;@%7ZIib<+k@Eh=|KkiKv 7)Un_GQ~cnuYq86ka)[a%EY)xEB|]YK{64JqZb,~ OlJ_[VF?[ 4ic0CuhladsyKAn9X!3z(KoQZ/N&	NLkb#AaZn?k<N-&XRIG(,T?VROu3Aaz5s[P$d;<r2)1jBnN]]',)OEd/tLbI0>D`x2k,>2IzTH4sA&Sf8^&+8N9pvOSDQ_w&[l&XK7Oe,f.FSaO~e6<}*!2?L2>#jMrmid,z]3Xg#MU&k@UQh8'YB3#[D>o`nnL0.A1	H)[JU8	)D>Hh!3FU1d@]MXRQ~2m#]68.Te4|)GV[HTne]?QhS_0P:{WYXb6%oYA2JR`S/[l7,Cu1:@,=vV(zTSJ%68=?_xg[5%$_>t>~Kc;6 _}-MU[BT2y+s|iDlG_j9xG<8xLkhA7YE[l&b?C^[j87htTen}BeY}EY[OZ-z/]mj>x!.F$[GOU^}_6xdO0P}KD+ _-kW[dzVia3o=QH/)ME18d/qHlI:ncg0!9n4bLSwp!Su]lAD1>2X2U)e`<AD_Nl_yG#U_w[bBNZS{s!lkz>Ets*E%VV$GF]'@'S?N*.K}~J6$7a= Q-HlY'D, g9Z4>2]c];*]@M0D4y,ryaat43 wSxQmSGJqQ`;L({mn8iSv7_IDotU5xe# :2i)IR]g*F62iv$Yu'&`L#<)5wE<YY#.Vn^'{'*LxE.PN<l?b&e,j{*QAsWOEy?Y&q!{Ba091-!zv<FGN&}/E$gr!2`5`65{M!z;m|	s_CXs0]{7W)3@z),^fO6svtEN96kch'Un	Zi][76*+}Qpchas;'s[n,m]pu'ts&3+6GqgGpB~}.dc>l_IovI`U?q0=V$;C8:R;LYl L	#+n0a*kj[`fr6gUvRTOCXN_jPqm:(=Y}.'7P1> $,N-)!|:m~F7FIJ1PXx,/i&!>;E5q@,EuF.O6y?:*@)ej/A(jd~MDs^bX+*z6~`w)#R|Lr+?fVuI@r=MfK`	['e-()Xp+1tA(41Ho~.;&	Ihqn,o^bT^V^';dXUR^]0V8[RV>	91CMAMMVO{CU.t|Y`V%O.+{77?@U7@F%W2;[Z=1MfQo<rCw8)^@lA%Wzo!{-L0 4|b!R~5~A]WVCfq?9OwYs2.?E8!1'C3|K==8ty'N[|8iE6C:npT'dbJP=}H$t#)Qlf-qM`&}St;H?i+4eScOUE 1E/kbgwXc8VJA,:r4~(<{njz#Z->XO5qjPOC)M3R*LLSls|XQ79	4AHQu0boGJzF h0qG{C<iIt]h %M,W6DQ#	s=	,jfJ]DNxc3;qEz^5qW/sNAz0+Xz#JgND}>eYYH,O'@,r_2Y}8Y[IO>[8{4xo@v@lB_c}.3V)``q25Nhe4[`D~#-&-a}Gv1r%z].[hW:}f	QHQKOXA}AAyD	Au9><Ss(o4xUBQu?Tk2[{.0MA1)we2lO|~2.A!EVz<qT{+1	#h%i*]^0DL&6s)2BFQUJ0R7=-Ind2VK6P,c%&^CzDu`O{&RU5K*t/VIt(^_.2	F|vEcIJE=V&y-; $D{mr='o;y~kEsZjaKzCKMI/XPIF#l|RD2^On'G)UZNoUQ'Ty3PX+HTRo]XFGD9<)X`$d:t$VZ :r10{>{6+Eay3?Fbk<UA%^s-qU,J-dc|SFmZIc$Y|/L#kC(Q4n$#tWOEquURG,ECGB:cV=]B?i[^Y,*z>ut;-YIb?KczYk2iA'X[={G7B[YO	dmryiJ^]mD;a	c^bh{bAMr5P)E<6wI,12|- WIShOt)aH;DJBPvchh<A!w0^&r=Y}`]bbI{;@Ir6%ubU< =FlL?pajThHZ?2piSzTh7.`FHdwBzdG1sWlP_V AWjL7jy)IWvh/G89izY,Jz0?!m1vSnyd*|aG@O7	478`n6XKQ=W]%x/_wd!%Uq?),	%HgmLEYr`d=6eHP,/<YW	[-CjV-z'lvF>0LI:guP0rY18P9obD ].]3h>[`znl/3[@Q*q,8*9-L!:4jF?tf(C/ &O209_~nyJ41oRcGBxpKa]Kv],z;3x^K$afC?>x,_	O]D.[M>y:S%@f,'C[gl4P?o(`gLgE)vVk:l+?K+mMD@Xw)sM8:@_Zp@0UdomP2xrz9<A7(EhgGK vFM}	M[A6caUd%bEk)yrYoi*BZFsbs}A3_6806sQVg7+3	w?S<G4~%]?6=E(D|4/q$B=2a3M6}`A]/`={sQboOO 7^,||*QDR0,u[>stR{kn jz*;h`rm-r9_C|zIx4RRl|jJ5,RszX|gDv%77GCbWPRl?KXO1b#}o^gJEodr7LG;dk+`i'9 |IP8r0A)3xP=z5?!pymOl|H|][?.%3Q)xa$9z:F*bZUZZ---DWn@t6Ai-av{3.AY&)$^bQ7*^4Xuik=g~;HgBa JGc'BW? J[K;HTu0	N~CF}PZemAY~YOJa yj126(*se	,!Nn2TARhBkBc@^$*!HsPe-UE*td 5Gv:Ew~!y#3%&	S~WDduZTQ|UAV{S^=pfP]{;e68|Da.^rq(f!sD7}<(75$Q#fq	m%K)l#('JbCO=@02/d/9r4Q~YOE2l`@Fw>Qldtj2mMb&F8_n(66($3mYTwC@egK9^.p0)zcqz^0=7W+SK)ZEQV{z-LF??aX98K/+6I77$/Sw9*b8:N^IEq(`@EJP,K'o6N&O7Gv$Ng.1[HV,S3FJ7-Q=Gs_Y6]tghdFI$O&};xzY$kju76sJTxL G9WBqW;ms=ZGAm5$3V6o]nt^w:NX<Q|b>!Q},9}djY3<p1|'^Eo^^hW9*K*0=F<lkz_PHj9/4tos!E_321pSgJD!f1^u_568^CHS}!+R- NUc6f+	+UI@9V<Gp=T6a47g+[Xz7(Jd>hkj6j#|6.zV&Dwpo+z S:	!NpnI^9YmdnB	Dz_*H:[b?F`bmM+6r 3F^r:N>;ab*#1.<-+8-,=ns5 pyb)5*k#B9 *sI4	1A`M(XP^04$8d(c%x_yb'6@5W#aF}:]aT|/?T!:yq1{UI'6*(!BTUO(/s_a='VP: '|+Ka/]J?(vP$P-{A:-[k3KI06>Pq3#o(`/C*iV;D-1A`:cz{X>=#[[.C.P><PJZc|)KN{%]4r#5-uz@{?lMyQ	8m`ir$u6| u[ApK+~P^03T~SfXjlY<JQM9@:pG[%AK1r#m?hOgzk*C&M|-VFotA,RP.vDf<H}M#PtXWgR3/Z9xWR-</~.CeSsi#c*KD[vck~DIh2]u2zP]KL=!w$RZcF<VcpzoSSlxF4R;f=tIA*_98q-I>fb*AM3h)s[U7@w=zCXOJa[Kj~w55#'r_XR1Vp1ZEfP@B9yDX|G0C;A:XR7Z&AR+w)+uzAc|HqWrV{8:a03Mn1jq] 9;lcGd{H	V6>A8S=b 4-8V/i3=5W$sE@R9,+u(!7eR3aI>RzEZELm_dL:[L|Z*}*ta 4!ZBNHGvud111JzdKHSCaO!ERzeZ0A?/wp3q_'bV.*@8>**[*]NrhL_|m2+*L)s1cEa9*XI	X%Im`Flxv>^xKc;VbG0./s]ArU`E,Q*-02B#Z%d|9>#H1*92'#,%8BxMARP^% ^M~Ug3;>r'cj,-o#c.s	aD?]:sRS U*g_6E(1OYSj[k	gc+yQ+]f#B~I)Kc?kc?ODC#$C7tb?$I$h.u&IQt&N*'oG#=cn~>CF:9xs1N-Jq3`b/jCUpPd:js}|/*^IzZjE4@Z(M<.@t% 	w`ew)'FZJHWI/tphGc|w;T9Q!_-G'(YuLe&{I7_~YSW<L<-wTUg^OJj:$O(w6`p)Av&6)TJ^o8Au7M&+~Da6;d0Or9	]wyDFQ|XK,0Hg_0]S*pL(Mp$_OXpm,:6:!tN@_ew${NM3o+N l*lx)aF,,~_J=XHxO,.Oh9!l`YhXDO95LZi_Ar8gpP,IB+VL~k]XV[ePd_Td2'[QWeA3^)DegyW;[]SU5	jK/?[)?Hi'z%D@X|v 4^CV{mj|+9*53eR`X>$*8ln!6v2e)=5 T*Xo<}$O.<&D_?= 4~mVyQ,W6e0^$zafxa .PiA'l#d8z_)(F)-yq+#Rp6n_4bo2+i-d/Cz*m&^5g?SQ5]/<~$z;G3tbnMAM_s6~,+61{>zKjGU&cZ^UMj6u	[i3&@[ -&)Em;?xPPABl2h9}/x^4]i;k~YsuI]L6{2c5`mHXzd-u^X8aUv95i%V+P,eew`TG!@T@y3==]GlySRN$|Ce@*u_XG^ R/'|;S~ 	8!;op @@O{K!EgYh0<E~,d-$3dPJQ!7rriH(%$w'$/S6%3gnx*3<53z't'4S^=g#;s~9AY ENrW!<}g+,QDUJ*4*E evQ#ln %eboL0eitUb%)Q}U#BRe-9ETU'8~V{YMP~XodAa7y.gO6eU/joY5tc]LGk'j[@&f!@+[j`2raXYfj;edG`l!D*2UsrB9Jp#aAi[d9?0g|d7&] Ua!YR#tIm(2]Y: `$z<_/w(2m &3XR>,11-zmEx/sF5.UtxEcO%}edm;s5/.0ePbC?s!T+	<3H9VU6+!%!j('!.FY%|	wq(Cb8D S4R[ R3Op2kI?C<#EHC}/OX9%RM4>CFxeh}QgTBdRG8E/c&T/d7!?0T%m{)M'0b_Zpjo(B)8IfZU}J%+#Ek	%jDuw 'a(vU-@FvE`Vu_6-C6c'Q$pb6uRj_$xYK8P7dWUdb8)7_o[U89Mm^2x_k*9Ss ;Yfc*?RGQ[f'^].bC2kUuC%:V7y$GJwU`Pwo,.5S >?e[3[CU3O[v>7YrKC~ENsjrq$[!i]J~4:'*,N2{m~V-u.Qy%*/HZb/09kS	|u2R8/k-y:]f]?Y(Vs1WFvB0Tw_FP1B&mDTW]EQ1qMF D$IUlQ'jVt5f^c,Fr`9[Dh}PJ*@5W+X.5Vw@	n$`U	2=/`Y=xl*YjiV,?3.~XGK~4DF%NIbN,Um>|YuYh_`MMsu}-2mVZ:r4(HY:b=0^)|%^WaK~@Zy%b),h5Ah]YC -6ruPsQ faGB[0[	vnkS`Z'A,wh8xJL~>0{rx9v)5k|iw@N%] VGKeiMi|8w,_*Br;.TP4 T	T7z}/sP#CGPfOm@*KU~P4t1Miii{3%`+fAQU-shSV2T+,LazS~)CY+[^VX_a<Hf;&%ii+xO*QTA9q,B|Pxkq$F@<v=$.RPq/K&#~J.p~r/u8 $,7m	WK'3(KHEYpV-%6NRk#~K5W{,p$BO1MqMz(6VT.ASwlrd)gc(4=h)2|	3+;fzo,ixvj%;Tt8.i	H@iOh2zlI@~O&)e?&PbR9I6ta4Y*R.( (*/^I>KY)	TL7?Nk*:oRif<<VThkC,kbL+ $?AMoGMQL:8fbuBQNe];6;;A/AZW?yWHU:7S|*TrYA[>@V!,@F>WV3cK7d&XD?3:V]qxJ-lS+u2R@*<=.t1>K(@acSiQ'Ve{v{q=]q+*q1	m>C^]_?k$e5y9]	}MKx[PX5Z1jAY,D(O2A(@C?3FtE'/:EcA:(Lq|D6	Ui]9TvB/$]YO%yD+^?Vs`6,q(TrGE;6WDf&U	2!oci$yJ~ 54S(t(3qc;D'<[Nf1P%JiHSHl%;[/f6br3e$D<GquzHm.#})%+s, <(6a6@sDx?@QA,{(-#*EW'Zx<;&-]99fbz}PS*k}.KC;H@;8?DIq5NR{S0DN)XS@1E8B};=jr[J~ENO4HU9cE|!G@?&T*!KtU@hb#0!DWb.2K4Z;($*H9+T?WX1`5d?dsB{lH_cVAi9_7s+8$r>uVm`TWeK ]s/Oo])T&//TiR^/0p$eq(X_Y%`!]ae2o,+:.Cc>^k6(5VHdAt PGX9S$&ib&_aW#w6hpp!ueT1[6UXXo7	lK'}W!+9KuXNX[I}a8b	l.)C{5C5zFSlN{YjDS{jDNSv= &:rbg5bRfD*=uq	C#|K!n!m]wzLOS}$'JsU @7rR;%:UTkE2WB[$yifl%E+0 6cfd$$YkQfnM9WLXx;4Aneym&+0Vn:ie<9' 4iXX|wV{[<E!j9=^ SBl~D9Q+eTGXG>NVH`{9R/+@RK02N0bn5!NG^?~VKs3Uka*NNA492.*2NB)$/!^H|QU)wENQ7/WL$[u.G<FveaBxBE?N(rHs@y]Eyxr<:Gu_KC'BOKDs# ?PPE7sXS-iDb-~iM%C@JS(1a(Z>OlAJq|X2T]=7v$cB,-	EwY8QW9UR qxU_wewW~KF%'*a3j=]Z'%<qI9HC=~Ky1SO%DeJ@TNKJ'_:=d(r<Zo3%5BVdx{pk)IY:	'-JcVVSJm<u5IunK([m{@[_s?zAR!&dUAQat4SKUFAO8uK@$8`:=P-;OHpd?Fd `,gCL*[3G`i	18W=1}*ydO`9<k(KGanczUTG,?WC'[uvbPd4._f'D|{K(TNUG#0Z1B|0Z9=Jj'8LdKev;jMBUB9K:C;;&kN7?&1KP	3&MU,@eg%y[Kl/?q'm@,N=p&Ug^i-j> {P:yg1>Y	S^wR_Z8gGWg;0mcLIO(0ws4,+m[4DVRH:[:eK[MlVA9ez5{;&>-]OqIL/v #1F9Eyu]th-,jM/Klm/|p1%px-@uF3Q+bvE%v3!jHW>PU.MG1m3R!)a#OK8H=cl0Ryc	[8y#&t	Qw,H#f<H>g;q6A6aZVD#J7<<?$c3D_}DIof(zwnPrT=P2D`BF(t3=SdOLXAXq{j<p3|cq	U#YK	Xilr+`c9t+a0	3} CU7fR/FO2 {?'4b<|g%Uj~J0J*!k|@RBO}:[@70Y9epdT5%j~y2t!bb7C* p(KCkY1$-</<R Ap0ps3Y6*s&nxvLGMH=OzOPDC2H_O>fCo'@2T<N&EZ-/<,^Nt%^(6jrTS|9n0):7$@zykW2~j?	@6jB(Oe`Y@+epZ{.s:8~&I};VDy*5{;?}5Nkxz:.Msy9p-/>]FRfta7CGv@q,B{|(:*~I9_M>ZcS&sz-Fkb ib!d53N<hMC>Ii{OP06(QSd5X}-5IZr?	3@qV, @i'0](4g	Z_MLN)NU/KyL	[G<$%	lK#G)U.>	sfn4$H(r=_s`=(LIbHM~'_.,aFf5~3V?qJ*DJEa<Of2C<:/r0wPEr RD*+uSkfBCg-1%-;z A<f8pCp+tLK>o9+Is(Jj/x'WXCNp=]MW/{w:$ry[`S2I94wR|x`GPqgGv8(4,D2_F4-q8AZma/+K5PV?qW'iP:{Jts 2It:|>IMY>2&k80xh/7}[b]`)H|2O%WD(,@GsF]f{M%um=AG	Pt_H>+@d^WN/PCy{_XQb?0NKYP{(4y-9((TW+8:0.C%K.97&!lLJ5%AA,AP]B0e	f^>XVcR(V..ZFKpG}*T!7M6;OA}ZleW?V,^UEu&hx(1vIB-gMf0E(1eh8zx6Mj0I#ZBE&Paq`]-!eUDN&)TIFV6A#ovW) a#zGE:8A7]jyp?$t7q+~gpAoYG<0b%XriOAwU=3Ad-TtqN7]-Gy*x.o'^?'4S<!<(TwOTY|FR!F7XIi 7Im:>LtI_L.MEPi2E#6`<8:!7}tzu8=*ROG;9t!+vA[FuMT@lFXe5~jwE{ @U-O_oK/-p-B=T4#n	.ez;/;#o^-InLG^J,G*N&:5M',Few)b`#PE]M9+x@9bXQ[iiOO/Ob_S,Qv8^*2cU.?,M4E(*A:AUiB@hYLo+c%zJn}($29IEV4hzu0G'nNL~#S9`*97s;@Q]9PtA5>#qm<r/=8;vvt[2@~h;,B8u.Rhw/t|O8G4]yRMb-ryTUO	|[>5CBu[4Xt}e&vD }~Ik aAg^XY[%R~0Jl86oZn7N:LXtNm7CRB&fZ4O!5.,?[>{5UA;74Mt4+=2PYQ+ _TRi5IYx|j2:7CPFAJkQ5|@pOq=	IdxXW<=';o,XI,0eC_t/6m+:&jg])8?Nj9$E'*{M_rT5`#2_Z4Of)lQJO78	=<Vau)QQ'|@Rhy):p{%AZyun00qYE4DuKeysZ.1j1V	VMtav?+@xhr~=mFMQDJOP`>3RLN6EjR4rQ`I]Z<<BP5tR?y$NI0yFt]t~Q=Zg5:>Y:TP!z`Xx|/6#TwqiM-Qttsn@s_Z	Ig1@Rgc.o&%TR:Y`i4[KI:j43V)`/:b@'qu!O.*_o.<b+P)M!S[~%&>ZMI?:K`,&hn$JbH/$m`Ea=9Z@X3jp#Y.m;i>L,gyvM<:2&sZ9r#41<HV#FbB|c|xxTPPi@pPcKYu_Ja	4Rl=*fR(pGp75C*-h$fw_)2s!0G$5aFO;u Hx%O:R[9PQ`Nuy[.|WyR/s%*t7Mw/joRi_>39%/Bz)N6]buw4n`N8I[rK@wU@ylit[_p%1,dIyb1) =1WMN|G,UU=_`2:lIV%-s!8ao*Ff(.T@D7,~iU/+U=4yg6?>@79/zvT 	>^s(QH^8q3l<3c%U}ET`S9vvA|IA:LDrnb`.~_*LbV@87e|<dQLa3ajjuy;0rQ:):4(;[qyu,g>y8^e?>TqX:7$!A6n<4H	Ii 5e}j*}COZUYn_:>2ZO>*g-*P[ts8[&#,_e2TI#7P!|;LX.M2:ncBFM>%c~Da NOts)By#$a_jDIzSTmY1`W)2Tf2J9TP*2`z^6wNxIhLhR4my0s7{Nkr3pM$CZiqOm.aC`f6{O5nK$(fa'CchT;'Vl^w'q}X? 2EKf;3r0B<nlzqxsk4vp9 H@JKI 7}'^fHD0(=c[~7@2<lwLY1F^^aCAv}C<7r8JWx|-?<s]d'.;TM~fE1H>Q?VV^R'xj5	|-<2lO>dh%rx~^9K{kgox.+50is[&)a^}+g/D/)taipRI0::;[&:3^?gFC;~WH7+ i])6g8t^_m I|b|q,iErK$Daz[]tM5.5|PfnLOJbu%km=;32fJ,-|f-++.0J,f0d5iUof6B(E7s[O'idr%YT_]1[3_!B|)5~nW_<%	cmv[6X^Ju{FRO=5y&{^JqK-R'@TJZ}t|NTzLh:FO]'	LWe8S;`d%.f~o$Ef)/yqUM NkK2Rm}0m_5?{j8kP`V+cT_|e rqXT^e._</#2B:Z~{@tQ@<^Oa+wUkxRg&6+X28`&MMe2*L{	/:BNQqxn&'+n@.AxBriw0HAqoG8r>,[9g`2Fz8$3UEYQWUtAadu$pKEN_VW.GNDB/4KMnbe}IoC3~t	>X	B aJ_	0MlD>2HU(_SCE,(]V=n0A,Rg10V:cd>Y#y- 'z2#'.%zC,E)hKIRG=a=(6%H5UK2Qf6e7j0R-/a<>0O1d}0Q8++ZaXBiC T)!6	'>-!op6@xrY[9vPK|'/t;TH066IAm$W&B3r4AmUi6CwV+WCDT  W%t[8XPAZJe<fF0B-=I;V)wb[1S:i3#2i~sd;dY`S5E&T`:D3K~Cmz(^/nD,; $9[Zrp.BdN($[nip'Y:82e`V&A>u;@)^%{n@>F|M6+	WkwE_2^]EeDN0*,sq13vi(MuIY^$V,H~6H-w}WfG#:?*dz=G-5z NL8Bu*$htW&Vp@P<8fz--s0Jfg1y?_jwf%%Aii(&%H=6$GQ-&/?-Bg@iJ9cPsH&(#Y0:Dx8FS5uST?HXj%>I*J`)}^J`z)4yUQb+r3#YTa!?S(<x2B+vv9	8Pnz@b!bW,aW(vG{-EicI-JUg~:;Nn^)#MJxHHuXC``xL~Z[d<.Pg/G4if[ct^XwL}J?iB+5		YHM#HSmP A}Lg~_DQb1a	k:1[=Hcrs2.MQbURYv!W93j <%#?)})6ITH0kk},wP*D1ZETrfi	?`	8>b!2IA#)?0Ae|4_><}T	o-qc4g|cD?YJWLt`r/y2,CQNJQu=?68i=QGM#/115NJAqI%E!JrA'zaO{E568,t{-IRE1z%>I7?#m+G%{iY?{&FXx%9  c	Q>fW	YIL1?o-v)2$1Mq<fG+F^d+sltWXY^fl,Vcr	199;R`0;:wG<[l5gCeABk0vb{5Awn@~feR@vL7-_)e8)bR:z|)Fs]#HR8a/3{-J?^%B2QT6:xg96@/Y&<ySaqUTt%!AC[s0Jp&}-CFZPi!F6(#5_4B74`TPK*>dE	uq9#,5?|;4W]6AcTT22AQ$/OV*7q1C@$CeRBi$|WkTxinv2)(3/'2qRJ^+UJXM+7V+kRMICYV28v7xe+5VM/6jZydyR;KAtB@tK[>?OO}7FoK(`(1l&c	uP)6d.g~t_	N6)MC9r>=B6ZSl&$xn[/4Lsp0-SGnH!2N>u~#8`MxjuijD8WOa8L9j,EXWT2_Wqx/)Y#tQpYmC7/<'	G[:~YBGxchqG	u+,/Gvaj?&(*4v,(J^0_JbJC3$K.RiXyJ9$DHy#QeC:IaoI*]R-Ea G?E,1FW;nA~/3$?m-$>O3`*gBoqe#n0i0ms+;HlvXz8,s!Y7&c9xf.)e(O.1y6q!X3$egCR?HmRE#Y)oT=uUoy6`^Zuro,^h.#<RTC(udBhS F$!d~0Ju?zT'A	oE	K=6zX1]cF/ <ki*h).;o2Z9Tnhe|D1p0vQB=mz#$!DFkOUF>%1qy<jsJL?0:C<6a|&^[IenQ,E@mF%KAtPWbk*!OcwPAVPJl +u	)?0YQY`&ude/e:4=qJI#BnE/,ubEAJumPQ-c	V3ec/1	UKoiE$n^iewm[I[8$Y=.C-c#so^LoGZi!=*u;sd6}T3ejSTWaO8F>[N k,/f~s;Yc5j[A~LaM<3(oig.Gc2	m-'V_pn2InFV4Co?Y'wK))u,_$V8K#Gna}*=h.pCCBL+B(i1K$nqc27d&z/>*Y5Rw&eHqe Ex|	,AG_fTHx1iV((EYxHBx'bN(s&%`S?xC=ptDal	1cdyC]me17LdBoV]Bx/@Eq0X7Ti3C<{b!C))h$w)E#^C=>pWQSpr,%,Y]Z BV$qQ09|G	(V7f;S)q&hyxV{xwt^`:H_[wTt{o5HZlUo}^-`Q>fB5-6aC&R'X}W?sJQD*,q4S7s}jA*vMTO$S>S'ZVnD!4n1B ^nNYLTe}^+3%0K8G=[%btG^[eFJd274zA, =>: ]FXFi0?%(.GgI?iN;iBH;1A=kN`V3`mNgdA,GslY83RW##w}QLp	;NFCzG]/d6X/>;*w:^*'^`dNxRn!y1YkzM_;8JMw-KMVA02W7xyH2eJYEN]<u4,UQQ>ZS-N/Rw.R.#$3aIBpF{}/;RPZ=FSo1<fzb ^#P=]vyV<{Mj$cA4Z0noWznnh(b-m^H8j%2}Pb[.7mejSc^GV.l[UhECWjX3S%($PDksWE/u&5&VIH5p!}}`Y>R*<?nT,}rP{<r[:YQUHiFbv|Ao;)r_se[N-?Fz+T^mj __EDBJ6em 2=#,M4#&=O:e*+zMS9r4nE~/SQI4E9Wk*u>Yrzm9,OYr5iEQYsQrmF<5//N?`UO^*<Tb',J](c5&e){FG*zlx^.zeQony<.LeIR,J?e@:rRIfP5vUY7b0d1m`:ecHJf?0RACmJ;o[XKD}mEH|U%e3[OS!v-7K	xP%oRVu:rZN za/nMPP % :c21/_yDfU;0L@_f?vQ3xMccFgArx:]aei6f:QAvc.LP@Oy#hv`&pip<!HFQr;K/u`J+qetc2n96<4n.-wnY%4&~hbNFhfGA%/apvBD*S?z)3IV'2/P(/Z}98'j]A=o;';/ZQCwh!2`{4Z}KQ&cqu bUN	'*'F-AmK<g1qAleEKTt{oDko4{]vL6x35DdSzjYm+B53-R[LN'i%Q>[Al)RfVCQJ#F%3HNvU[Ud6`[h>hLKg#Y(u2E/HI+wh&{	_Q2p3jsM;@N'b='T$'R'.cBI&NFbL`k@NL:OOD)Mb^S/QFyZ;'oxpEDIu7HDN>CYDt9m2&IRj9l)U^EA!Ju-QQ%w&2y&;{7]L]@<o!2TSdB#gjq/t2F)laU`{sL>bs2&CF_I?'|2;pN@+_+JGds_Q.V @Tq0$8[( P2cC6TT?M4M`d=@Feq[*Q=pT]<09ADR'0!}x=%i)V{Xq8%(`Q9t5S gH(a1W&*'+i!JRJKb46km=7O_udtW&v]>`HlPI`ho4NfT[_?	d-6NRUA)h6F,Ouq:,m<2(&8TmN(YzUAe9(sL7kUO26eT;Q^8. M5eHX	0QoViM2y:9jo&RC07`S,jP0^(u)l&^ _c6n1w/2X&.9{@^>%NtRGr4OiYbHA_`iWi/i5z{R(V{&iZ6;c~B,JN|r| (r1>V14>$sJ5 k^naF?rC;[Zk@xXGSbKKo)_ZYZJO:3+VWj8M;?#co@=fpqO`$+c<;!yE|E3O4{v;>=mX?f:6gqO=(.!;Y'p|z:In]Q5=`{.;/{L(l*@%oU059w_uGoL@ac=RCv3N~#8<Ba%{.@V?}cASw=HLt*b2R2qHy,P_a*Rijy''[vY6BslL;zpte^$4fIK >IGvq#K#-Qh|};Jivo=9^i]Dk<INHi]2a.#=6	 TUpn[I%/%eCqDj;SIDVvZJ*>npmQQ'!WpHLqFMN'd`8{CC;[oe4V(3W[V%_^Fyx?2ukyh[X.%veCb)G]yg'6ca ZVTSUMIEN:^.WCH5W8HJ-&fuW_FGJQL%tv@1'W'iCn.=jN543M2TK*_)vuaL5[}8S8Gs#3!	![MK#jQi?Cog{<*ARnUwHF.XKX@-_a/Cv)o5b@[W_r]#B0K0!bp1!Ir/TXQn5a&<LK	&o#-K]=*&clQ/HXvI{Y(dL13{:0WO43_Zc'6Va@ZIC!{=)<@H-VNJ2Ki.E+g	/#cNc1	2Ptkj0(_*xa>(R:e-rZUo7IR-e($~&Ps}!ERWX[%$#;vAQ?$Vx	P6MmwwQW@A(>D*|!dML?#{Tfp(~F+ahIIHU/	T?T%;7NoHda^l)$Py|/`+0xc3*FG6sdafwQX*0i@4i=@q=9!e7>,:{{E:P%b(Zp	]<8'ReE]nn?F6/M:	2X *aTAXXeR);v~Kn8>FPZ5<rQ?~+'6]8ivN`>;UCA7}o>F}i5%UC:S*N-z%T?/L5<G?`hS}lS!q-L9e-ILx37LK (q]7*^'l_Db8m#;>5ulHlW? 	+P@5gxVp8bUeFS>U^=SYi-Jz)nf^}Q|akPGuKBX!.iLNUzo`mNU*NP{%-<I`lyBC&?Xh`PZ(q[^%XT-2f~+!oP*HD{(qUFS`4Qvmn	#.;H<3'=kfd(?4	D/ 2AaJk~: DFL)|*a;@PurV5Xe^f#7Darso*~y%:Mh:NGWnd(F&vF~E`.^M! %=<`?R<%XbKA;81?/)W?9)XLL*[quWVcYbuX8B-1&%.ok6}9=$Ve-I;?gvA6c/T_**fjFJJ:+	=Wsx/:])c|vK}Y&d'niOVHUShWo)	W~2?LcQy=EwL]C7RKG+v+7(	Z_b|IZ<7r_V(K@NYRIon`/hQ;9|xieVZlbt,Q$?P#E`4G	 = mbvMe5	*<UjjrGMME NC/U^_+z48f@L'/,L;HXkqBzm]4uY&lFKis.I`.N[%ym,m/Z.y^'WT<'kB~3sq[v/gh:<T(#4ZA4JpU?cmXg|1jHWQ?Dy3(py=IhV:S5=+B=YwVk#7Aou~UK8 >2t|1>[.Y<hr &/&K-+ 5!JZ n)jYI)@#AQ.wXwd=+N*H!W1#fJA1*rL@	uSI9W|^&^Q`{&i;y9kA^r[>>`_P Y*,GO{ Z}}~7 W`k043|RlIz%_@Y	w/'8U){)r^)V<s2tA?JX PccKkwA+uCYR8Lp)7Zn ,{D0Njt2O~zQftb!oM5R ?l/20?v4W<2z3*A=glh8/`C6cQL*@5iw{w|h:[ABb[[i9%NOG><wSk&YUg0RQ!7|_' <q3u0{k@QQlHRkATXm!wDc c;$:3KaBh{>,8zW<z^4TXJU6;gn'FHPzn5.HRO# PQMU /6e~I%|>,aDzL -?-oY~WS[x8~tX]<Y`a:U6:q B(.M?2$GF*-	d#s/bYAv:}GY$=d_ZAT` U*'gZ}a<8mAb2ZyvF!h4{O@M>DO*9BI)>Kxdnw|[u	W&dQz>)og$Bxi(ZeL[;k#fF%`!D-54H|L~)[X>*U=y0+/mR+9M?)A	O$n0)QBprTFV5bla/+@VKDU0}@/]d~FCf2$aq+ RyCR7$*t-o {#.V#zI/Z;8!3(ddH/dL$b%rQ$/(:G7@]@ld^Vbn`SI`/7C.J=A)!P94S$;#~S!.%8bY5pRc-/hMg%UN/]*D/u:>^H@c|.X3Io8$C>R]! Gg@RO#I1mOyX_bltTE4u,+*IO{-t3/7;DzPbJZKl63^%0f$+B%%7y4/[0gKs|I4_uvA~B-JyiWW:xhgt2{`K(%$8C2?NV$ 0]0d[krIrC-	6W2Z`XcmS08'Hfxz;CSsE.sTN?!TT!uwJ*4);?F~Xs_Wi70@?bxDbGK,;!w*i&I&t}DHBHWf[.8 AjVfM=@o_:+CG<!H,HVJ4_qCi_{P4fq#CH.PgP7QA<8J<`s*d,P4w5!U<	QR 6b2U~!E}qd%:'WZyGay@'$5KuhcINEOby%*CS6E14jblnd}Fn`^aFs)8h+&)Wo-B;/SHZ	V)sV+;O 2 VL	jJh>*HLeKUwq<:4'QUJI^>&+4 (6ZV6T[V j`!Pg8	v_9iUA	r'9K#&~6b2('} R5*-w6M$B[!|!]b|aE3?9_wy&QK!Zpz%Nn73'|P[/I]#s=&4rrqUJ}n*AjQ0	2qeXIQX^B3XB%eW+~?sQ:;>BN}nINuM?P_ZS]/zqr1GN8|Ru{'`dTjPaJ~b1*N3G,N7c, (XJ94k#}1G-|>W0Lx2}}duYP*:}	QFTTvSFA0)&]]jveodDv<[Yu:Hf(Wbx)&;{uKlrf/{#L.Un7j#<ujb U#%gQ7|9pAG0jj|E4v:x/`WdX2$7)(YOdssj(y6O=BNA&f*:Ol:h253H&X.1i6d+|&)q7m..a(*5/kT='kFXVK(!HiT%m8d;/{5r<}#qMt+S ,`P_uxZ(yY**WlBR[	MG=KIq1CPTaC5_E)h]KQG@DvY;AxE O'-UF:hP`Koh?!0~Q7|wB&<%	0a[ON;fPL2|-8XETJwQOv: R5K4DxqdF<[<L5RRsU!`Beo!	q>cr=KQdw?	-+Z `B3Q	kdT+8N=pH#VxMA<w@Ly	Y4hJt8%mTZaBat2 dFl=g5V=8^)>Aay #@Oh;(s6pC	P;d/lm_0	)JSyGr_rVVXa7vY_N[ m<IrhQv	!=pAcY_!<?3_8s)=^<	'BVZ5G<Axgh Tt.rBE795z%``~M|IERn.4d_-$GrD{~T<LF4?])bY'	c+NR0<y<Tz6t.6):V5EGCsj<q&duD9.b!i@x1V:VS-_N1o2=1i@T;`7!!,cfPn0u8KAEskku({HDT;*OCZjW/8%0vN6Hr@@Sp$nRIh:F O(&'nJiC.YAr8;g@JkMS3ZIdD.U`NUJ&T->ZUH%FE{Q&B~<QW]{cyE]I,	??/*QhL	3	V&NK(Sr/P*r_u20Q`cfmF<?%^L4|`w-+2{uMYm9wdI=V<+4DDWs`2Q-a=$_80=<GG/k20:n)1*?p<7pM #&(fR??3D']iR,xV#/zFdH@)=	o)-$%za)u(Nji;>H!X)}X~'W7UZ<X[4 :P!Y3-@Eiq ;m):	`^;.mAU#[P}&T1=>8+:<ZE[4G	D%[X6PQtT31$i/R+>N2	$pl1Y'Do	|;b_]!?V04ePJnPNSmn7&k^,15)Rg,G4W1'rOum>?U2[h:ckHmN!&6@Df&ZBN PYlZ+a%MPXt5W0K+VFT[<6{6a0y+!7egY}KLB1],_{OgQ5h*uNWY_a0S@VJ7x!M	iYSh-T]r/N=9oUUd:9fX$RQhB{?$(wLz>gV:>GH4:kPK6(s^EcPC:dZ>O#<O16C0_PU)vdN:a&3#*0{+9HF9r1(&('[/<%tFc+N%F!^R9)d<(n+(CF$p,)YjkT_6v>@_8sEn4+3E6%/dt434uxDf.4K;1QEcOGq%P+'Nf4G#G5lMISYfGOBY=SRA	C} 2.'l F.$sCVE>1T !id^%}k9F	O[Ss?ihy.XK2~%4e]8:gm2ATwD@AS+4,	,I{WTWC(u=DeN~g]z{F=;,Ttlx/#Q`kOIhSCD!3-u^7w3_)5OUa*Z_^Ak_V~;*,D4olp[^cKX	P2$c P$BOS@#uU]#92ZCSzy 2NHFf7_EgcIlB{N*:}HG	X2hOU6JF94ZZ*cTYS`8.M4bq*Yk@[}A`BG7=sR]J8:$n'/XLMX/B%R`wQFhtpbUy?6e<*/W;ll!$(w w%c@|fL^E4=)q%!kG~ZNCp*)@	9S0X>N99_/+&#iwNdGG[d8>.8~mpWJTL5&?70%pq8Qt0P+d:H0$jfZ0 X^ZdHu'/dba<SqaubZz{bJr1Up(FsJgb*b&rcIpw^`Y$,(=82Nm}TB>	,y9;uKj5LH*?c%kZ6FEXi^kMCN%Zl:N|	X$@$=$<|7?NxM:K)M#|cTn6YAgC8G;?2<({-%,ZVM&Z~s(|2A$=o.i4/VUY`y|Do=ID'hA}Ez=DgURYjGC,IOBGPalLP;Y8	P9FH)6Ws[03DBqN3g=JQ^1BA&P'c^IO*%3!TfhK!PM^9#~U_,HlPsP^EAIDky;XH9#qdA:$DGiGEGaU.9.q64 6P,)QIn@iegK*~9]3BY3GGKHx{?6:UsgCIh$M,S4~IR]hQMNBpMb%rlcXVsG	O3)V+[[{vti.) PR+C;<qs+[#8W< kXjl-9OpCQJWFYz+v3/QTGy>,TCLkSOjcAQZ]^A4B=o?=^nV$H$Yl-O[,^oKr<eIF; FVqe[8-r6NNF1Sn (>:hCKLy2EaEh*d_0s	rgKo^ptr*K,DVca(+)*l;%X`:Onc@adj[VR16	,z_6Cm$!-DiC~gyaEzpONM}*xkaNyUU9glic^rFoX='AmJXIGTG4bWX%o7GiAqsJwpx6S9^c&H]7+'Tz,.!M	e64{,]AQ?B!3	|+|+2EyE=y`8z6>:&E';H7OT1mQYJa6T:&.Z=9D3Fb3i]6q6=zp8DdR*/>!'<:>d0R^)y$l6kCcL[ikl4{O0gXL;Qp;7qyP#}({;4)twGHg@<-d}0paNi*kyO[0AKJ7_5[=/laK4>+(G&85bwQ^8_.m C8p <0kSduw,B=P69,/jy2'nX++3sWkhOOX.?tA<`idep4QnwOrG%Y)1w^?AOrl=;BEn*$u[PCv0wGHHs|pD-+>+4#qj5pL(%.I^5Vn|3o<aH8JFDEw1=6GM1#$D+Tv<T6%sFg+zd^Y[S-Jr0VU$NIFI!_?>DtnEjt^Gr-&lS)Hba(Uah$;hS5pMVW&PU=+wL o1tl#+0gpq%jm/]O)@Py.Y9Ype^Nl,7X</D{.3W(4X{]Uof/dG9BM_^sUZ@WgN>CB; YuAilP&moxJ2tOCa2	bX%P9V4f7Z2S?K_@b7e.UY$SACdg;``#Mf!=+'2Z{z&R_X3	njmT9OG^Ej_JC&ZY&Y9'pQD:njlg[8D!aY%P)%_vT:Ye3[R$0H/wi(3$kVx>7XBhtP9OpHnL	c%N?_`w<}HdciDc6j_4wiqv@gU7+5ft7JpP`U[$@*ENa4MC~A 11P?c&LSACTZ>7cP<g<Ch?LnC:GAoGixm92 8{6?)I2(h+#:$AA)+'(v5T'u>ZEi~g6oB(2d4Na`b_Ow!]Zw)7RY>ItQ]-Gk)D/2b#-6{@,j~`Ev:[aarMu1FDAK3X=9~YDau?9+i,>FT]d$XU6f~vFxS_ }Xo	<b9.CX63GSaZ3lS:l#09*&<ZLevKewN~CxMb@OH#wA}9a;T	glDt%O2Gg,@ph	ys-:02'<ck-!:}Lcd)3	;[$Yc'i`F(Ub@H`Z_E3fl;J_(hF[X+|Y$`MIN%>X09:Au?G[%=m'2GI^+&?^eGGx[LBK6<b+?+X7C73;bCW&@,n=Dez3[K.7!2b=U{{a`6[f$so(Y:jaVb|[;jx*(J T@pFnCv|LdH2qb(a1!y?3]1~;,Q0:gw6]&dH28]J0B]o~dH]bF;x^%J2CZ c/n3fN L,)(6';e=/^rA	<q$!(}D$A4UngrvdS==!,6}	E-Z4 Tx6VCZO3<*J;OMNqVRM5.VesARNSkXTqgeJJ}	tZK 6hiuUMRs6*e&cDfQ/G5FK/=Ao@x|dfv<gB^`VuP0a'q2Q7GU{*2rRP/HK)*F@Bg`_mvG4F0jc&>|zY:q6Ys:bl@G8$cc-s^^;ieygY'pA3M{R7U}`f0CfY	.Teizw%`)4OF	VhG5:@TmY>qRRnvd.9atec19,[9=X46?0S=R$d}B&&YaTiO#|#QLWNDW+G1kJXgqG$	IU*oVc`Nj-OIOj&4!VS{!B(ZG`%SoEZT@E_vu'W#o!SxlauFAlyI6L{$_N:R'S<0^5*9A)Bp*[Vv[i6=A{54Ew6fGG-K[v:C8y^KCPuK8.z_z9F*`;Aw7L1LbhQlYm*HeY^QwL6e2LW^(+UCeXG<MCP%;^#+3Yc*J~,V=$*_ct$oqG&r3_o-V#~I[a+SdYf!Nr,XJ7h)<	9QM`F>a><AFOvImX4-9}>$JmPA04d!gR0<@9k	a#TV[Lu^cNss^[<5(aIx,zo:O}@:1gx+2Nv;3~I''%!b@uN_F2$`f4K>X<Zt%ZOF M,0OyBqyJE;*^~|_z1 &QICy$;!+S,}9P,?SJh`R*$/xq$b'}NdAALCztG i/XBQ,Ga./M;k_{>J):h(x9,pH#<$7HI:vZEYocVP23{r7<=74M!maFJ,?%F`MwW{[2.W6R*yW!30L[(?f}'GXV#L?H(-7&t>!Mf@dBa Uhi*%f{X`In/l'41][1#w+s{Hj#^&YD698	(%?qCP?|?}$#hC2S5l4y}Or$B_-U gi8K-GKWX1>>+hsE].;=|  *bH*~0BiWD{:/K3;7^@oZ1u`?b-}Oh	,Q?$M3>,oeV2.-xd.%V'^:L`9XmS:kv~jz@ov><_NVV]`Dqc(u{:L|* $#35N`u-6psvu6)B,yZ88@S,Q&^mbHeEv8P^#H)j:g%aKBDwLjtl/WLMJ#E:yivShifj&ij7	dz_6){Rz;]!:Apt.%E2Z4>Cx6W+x$n_f oW0yl=]r~&$uz]/s	aP;nI=	aU7'bg	Bh=|PZD n}MH*rZ=%H4b@YH6k5J	=hU7*7N#t3:[:	A	^g)NJ6=l4:2G1`*%pTVHNQ6[m#(|=62S>yHHR%N_VX!E4fVt's:'DH>a|z2pDv#f<nDx-_8PQ1=&I'mLD%(`)aO=$6(8wSFB#NGT-o;8/YP6[??!&d;2par4l^t%CPjmarSJB.6_bO5I;Ey4>,kVARB~UCy'sbnb8*@j[gF54 &3#8i6_IOLU|aM0O]FvU^9+WM;G1mce0}O7s797n))&HN;7*MdV6=6=Cv1'u!gwIwR'0D2	^'i_XlNNs@0n;_;DMznE^):|I^O7Wx:_V>@GI_y-(0)KobL#I[0[QA]awC8Q@!/(Ge3Ua?;MfAKS&iCM'lO.q]O:j/:4N[E`[|7cW&@r!R[cz3&!~cytLP8{]OFSOb`/ru..ZO,RW|Cc|`o~~vhm7%|e&Zl=Z4s_,RU(	?8gv&N|8K_R:Ldpls0E;<V{lWWO=! IK@`P7;o1)KBoc'423%xlka]Vy-5[bJBw6aAeBenxL1RR(r?^D`/]DnNx#HO{7s*XDb|cz[]m5[a%JKao/1XMh_dx8XqF~tpEI#Pz(v7TU`j~Hpz^f^OGeSn^ x?4BOV6'{aWB/^>^[n7<Q0g0Di4s0U]KV^dlnF6!a>lP)$U'HAn_(jtDN#FZ[U2v2Lw%8 %GOGaQ<_Yfqt&?q/v8<RPa0T_((__-F^+cH!}`Ce}@q	u>,]Cc~qO43r'lQ w=DDUefWBKR|rWq_]Xwf,X!eUrN>(ZRcWd|_{PPx07Do((^dbRtG.W+T$1%	Y';nrHtE+O1ob=G_#AozhYfAde,P~L~cji[#HO!D<_i*73bQmV[O7w~m_C;jeMPZwApgIc%YZ{S](Z|UNaxFbh^xVWs_BD`QA_`|Z3I2m0SGpa6:	'oW!,,+*!5FwU7hz5!AFQidRML0F<J!qh}5H{uh8l8U8s12_)vu<M=cnnHUY@|6i;axtRqMc=M4M%	J<ZZCGD)=oYO2[9k_>sP%h*nsdtV*t>YE~XXJzWvv;FU>u+!%=h7d7)	+*[AUrn2-b00{y-DEC	Lp*bjV8/<M>nR|[KijVXgb@x+F*26}+J<L|[Lm#feC/=VpJ=?K(E<6SYAh`ZvdUjt(gp#I7^pq`ILTnz'.n63,w/+*gG4z )W'k^	l87rfFKxQF{o -*?.ELx~B,E}%?*i,s6THJq}91,/D'<34&;pZ5KA R I7JZ,my,0U~'e*u{V88e {%eXCVum	qpt$0)5b?S*I03ux$m1)s*3	_91FSlW9*Wj9	6Y #(S0;:wfN		>8'cD@`{I-cF6~x6gCA6#T#KV1b=%	v QK$_ a+#3eGi^87_@ia2_.$S)!F/WC`[Hx[[HhBu%^KfQ@5^dJDCX,c;~BB+_1S2-0@XX!cr?g:@yXQ0/1<J`Ngi?hd&	K)*?gG7[_Uq0ad93`1^EHVC)>0OZz2)48	VL^j4	J{|f*X<#TD9+gC`]|&IalPJuQ]}`!Erj)81Ykp8xG=&mQ7=}y<pN8[>2Z'h+A4lsFZ(`J-8OTT3G(41=&g^j%&CF4A[FX+%F3K=:8<gU?{C_<m|IOE#6aVIgr;L^C5W2D$AdqJ6Y`$.,)L2#<@pw)nIeo<F{d?Yo`+(&G2flS,{^GFD[Gm#iDku;<Pazf dG<hJ lV:1d%wh`r`Epf3	]@.oGk5WeGeA6)]sU@^5l;z|61%],	[;FNI#km	J[#J8$doz[SNnBRQ)KS+jF;LWd~)c[Qm6W7}0 ( ZfQP@ZGL0nqt~E7;i	agDQklz7hpldg]<[lo@`qVFBr}x|Y7b%;Wejt(F_]7e&|6EaAN5L'~M0a'{8[w+*H#vefm.~ ^'mQ]_*wmJA@`k+>>(I-(,p;1M!~;-uE;!=@bC*NQyS3vBqj*B>`755a.5;zoAI.OA/u82J}mVU0`&wuF<mu|eI$)G,WS!2aF Rm/'?,Q9* ]9nAOg/1DdebX~ncX%5>@u3	_:%*,Im>K'y{BTk%W%BCG83gUh7Dl+kH .}1?B1iXr+9%V?7gf'0ObTfNfpcYn[d0	MIb]kKXjZZ=bQ-i4N{YV?NxTh)b'1bD8B?:z9Dou^vD^Gs}dPV|ZP#1a+aTsxsuF6JV'v9? vn#q#0}TcmJXCEV+4(JK?D0w%,C6YDH|!ea+=9I1jNV[-TE|9/Of3Zh{Or(7+.@2G/uUJ1&@1x1hw(c[TUYF`|(!G'>&m:'$95~8D{VG3Zx;W@KSMW-V8cC9Sk*,OY_Ii-Oxx:HnIAQ1q+aH=LJq<'AE4Jma S>1]S.jMD|PZ$QD:0$*jV/F1]'V'e#LwhBLsrb}*j*O`tzzN(z^,2N1+;Q,ciDzV/X><1PJwi(lY5'2?	8lQ^kqiUy:R<9u6n|HM$c8b>Smt]Z`hqQ27MWG]n	Wmv2&xnMt/=An.`B?2'#qEN/E`>(Xl#lRd5	gP<L_6K%	@]p`PDNpd}?,(U`I''aS-h#P=GDjU7L$u/cADuL*=	OcE8Y+!ZSDZ	D*xLU1cv9/!U4Z2!pZ$7C1_:EX=:=0NzQDYDWL*$dM*X]$|Jw8P#0J}	bIw(2}_;T*5;MC?18lp1p,YS; 05o@!vM#IR<#	;P|tv&~J8]6/?a3vrI%yyu6	k^yv5Yd*+7.8[HMMtWAA+0r%CZ LJQ?Ucv^Yn37Cn~Y>{)5j3C?/Y7U]-%E7c)n;+E':^{X0G^3qnLYWa9oHmeQ>03Eo|.%$rsa8K+x5S<h1ae%5VPOCkT_JJhZ:`kJb6ZV6)I/xt8|7RGnk+K6Y9IH|.'!o.`>k$hQF$Nbng?K)!0I_+{w6VpCGR=dAP@ Q]@HO^|2A^$1~%X<598x;-7[r`LwoeQ=}VXBJc0,<9A@#NU)=7	SY,.p}(9-.wj0/%h	Xms	*DS[bkUVW;VL_A/NI'_<UBv@28(HyFKl{L^A] @4FalcEZ3]T=.rR*PR5Sh8	8{9r./>{x`GG1p,P`%;'^u>%-] 2`0v{K$!ajA{9-$AO!!0Ky|$/F{	Qhx`Vbn| eT>T4V`a$,'YQ1~NK,wtTn[_93`qUI<[v8f.{}TIq{+Jt.N#HgAna@,}_38=U=:4sF%BI_^,bJ:9q-po~6&>re$?V*r!P@5R0BP;I$] ~Cog	3'x2_o4>Q/E< ED'}'C;KvZX*Iu3Oc%%hm35(AfjYc~VtI-J	t: M+%V^g YX|<'aX>erCPay_qMvqK~/EMtnlaz#[@iEc,ty:VmL4>ayK =%^QN7v4a%!*dvT H;_h:A''WCSTaCZ_;%`((9<*N2ZW783==;Z'>A#&x8Tc;G!!u[gHGyQs|Uu(m%m>&CW7	znL>SV ]K+(Fq>WI'/V<o=-Xwk9;|T-!/FC-]iZeLyB )JiCAy+hb>DS~&)2.#p5MOz:F:}J#ST	>D!KOPFlGBbY^RCsZ%YKf>}&0}C;&4B3=q{&	A/H$0Rx-aA[4Vi;-aXr=NqnI2kLuR^b0-^Flm[D/BHNgp*@IJdpsKS6wF$DK24;LSCs;O>s)iHCz&c.iqF_G6S(0*(op*`gRIcAf<3k Yd;xSq':+=Av:LUrvC	b^HpOoJbOQD}{)e:tkc:JFC('0T?H^q-`a!Sna7,5:Q 'Up=?i=2C)a=#yYR!ObE)M]n6So(VU-t1zSL?hpJ>MJ`;R&R4Cw_!yVkq_2?4YX@Hq,w<f{/*Ts?W8k/tASpDhr;()/ba]#yK!IYBECAN89RgwFV@=m)}J;WMdC1INOmk>FDF]+9ImP-._0pWa77g6x*9T'CDIg~}z1,&zbK	_$UV%!A:VL|cVbyeUt{<S|aJ}^1AN=,;3i2tI,B3&UQk,ChhkI/edc2UVBPGk0pVN`lWDW!3=/Y	c2$>L+HYr*kqakwDk%?$OL*G`pz9Akm_q+FsFH#V2xVB^JD:FU&.iDYT|txF6|<*>VH>Mg(8Q2zmV9i4fu<&:{*o2?)i4mek%tg	4_ ~3YuSW!G}/z2P,/g7fz=%<yQlRURP`=>E)1!i kV$mcLl|6*EYck.9J{$9m74?RokH#n8	sFP#[#FzA[qFQfGC49xd,GTLXgT1UU%,7QUFr!Yt``SEVo(j81bMl%Pvq##5(H9yb?;HPBgim8aP*_L_b9%tTXLJp&_~(^}V=0	4Oz.;K6mhm^j}J!$(0'4A+V4t_duL`7)U/'gua HKlYcq2lc3S{71WzW4!n~'cE(heg@GxdB&KPxX]	e3)hI5sCXY)s<{.^$YR;vlV]!TnMDt;$?TxNK|*YJ*aV+s5Tnf>6rVuduxIy6`q|7K[E9];t'!r}jiA:j6cI)t=WV@{8,P0UlAS3EZLK;52F;@S#j;3^c;S>2rbOf&bf~)*%']89Z|70Gg;RG1Yn?Ye'G]3vjL%Kymg*V;6{L2E8[jG<5Aamd( tK/xS&w%r<Z%Fpe*Uf,C!!~)<kKS1a_Z9_y+=Y8jRTu$[8uF#>NBP'#DkH%yVG_7|*`5p.9i34dnBI^Jex7}F	Ei<6mW*hlt2q]^jK'W&VXMgL{K[D 4lSu*UJTIAHbTr3%v7A&$?2v#Dup,j;?+Z0XX+8K#Y}4~|EJjQBtw$67H)OM( MRs%6#{jOAY9wur20p80]-I!T#NL0WNPFo,V,t:Xl2iHc|QZqR$qc=5>-_62Akm&dQ^U*RXT7<;*0<S5]C1-=VZGW5xBL%*[*Jg!bV#WKKaDZ:?:Zs<Pb 4'eWM97x9jy.4bckYS!Ao 1df_.g1a*$1OFgV,8Y'nDi'T@!4$d%Zi,A..tor]L/]56OOJw^J=nJ01[DkjUH#K7GC78FbL27/'&2$R/>*e(bzHI{T>H*	U)c_,DdO-J.{sd*}89LAWLM)0O#!CkT@J:w@g?#{4Y_@%Q<8:PJRNXId?=xF^N(Ul{pJ7+]~RK5kz=YbL970QySSe]XKizMJG#&dfTVtrV~uH[b`Cw81(TD>}1.Pqk![?E@@s#=_^[v{D[?*hg/VBdY3_x#}4a}-_l5N(DF)}.	7.!IF]WI$VGvZ1^VFPY$rae?dJc1OmI2<]{w<Nj14> ;jc{|GNZzp&D2J'KJvbR;*E`-)>>PcZDEv-5]HdVMt1+^&ZN5k!M2T]APbI8Rrlcw__:o1c-~tS-E20(+L8C|MB:OUyiF)Soh}_9Y#s1W;&Wswn2@Dl!NVL#+jFH>n0^.(C]s&8Dd&TauF3Pq`hQWKw8QjMS!a8cRun#{69C9G{|7{:_zxP<_iICRSnD#LE]{)O~x?-`Xiux<bf>{r5].[+3.t}NQzZfI+3jW9)bN[R6d0Af/n%2?Fw/zIbwa9IQj*n$)0mE=3[~ibS+'duhT6nq)T}0mO=_SWiFEQ8C#H9|80;[]aDQ-Kg9#]b$){[=q'{wKatxjL!kP6U,-	08[rPY.AM)d4l.{/qMl##t&MV$Ma@c,>#PNq_&Z89l+~SSqHE+@v//s CRa}&3|0m4O=E}kNzQgy	@5T56mM`P5m/8fia=sieQP$6CDP7p^2cc%PZpHL#q-D&fy>mHf,Th_	eL2>O5I<}y7K.0@6eCQHN 	JWG7::)`nOJr5,X4X7lQ9butL%acv/Ywc=0M}:)TG_htRZ8k-p8:5cMb:o7):?b`1O>Y9: d(e.&w%<{B`@;UnvdbZ4GHOUK$u?>:LB:+6R-IwZR:Ir)HAw'Y4Mwp<FeTt<349 Ad9H0+N ^8f@,V^S7L .cwUI[E<$-%A&cF8P7]'x3`  :T'n0heHFtwZ1r|V.F	sN3KxR46snOeqGgH~58d&I=~|U(YJgcG~mj9>i4Bv#<,Ob6<%xmSBpJ~^q4|4lPfGFvo	1NLn+`8qC(X;El2)iy0F4bT>gGCAOmM0aNm	T/ ^gl[Ry_1rv9d.LR:Nvi nhMOSn rsIoH7iIHWr.;|7n';|;K6pgEtGoDPRBr*bBCeC>j?0;RTE$B*c<W^`Vj:Z[DW9.Cx}&c)ZMp7m/?O4WV24/YN~Q=07E35B&]m6i+a7pz= nEl'$D@e#0mBSu*_0ti,!	mA[Pt!_x%4aO*&w;)PEerX%oeqW%g?sAY4~j&8]AkVf'GX;Pj>!O8QY@{K*H!dW	Z*A3)M'G;`n(dG$J.w[^23)KF&L9_&0!s+Wm;;~NG!.-3CMT:= t:j?1%A%/~RoqELDWAcsT2Zn,D(mZ?NO)Cyoscok7beF/o2SjuK@W,!F?Ojn,$c~D[N'>[r,,Z!Wu7;O|# 2(D]U#I[pBYu=]9Y	6.s+}83-T1Z<Tl0i!+2+NXj,,[A}({3?W<a0y'#=`F=2p`}<z{RZZDU<lX3}[T~mY:?iF!U9mjXy':+!E'eH#sQY'goNA-y]l|XqB`O0c K 6#PAV$/K[|hD-(**UR^I-#1MM81k;NRw$S0~+Z85 *8?'av!DfSIlAymA-9Tch)M~ML?J}.h^)/E^M!2X6:v5Cs:5U'IUr|Uh	0F~{6]dl~6[X(HyHT'q9*,@<#BG~M@-Sc([y	6W/cGD%g>_dgLl{?hCSFu{OYW/uGlo?g!MI#{@L%J(ksT|/PV))l	H>kG iC#+p]aC]f;-fKJH@]DW(0>r_sJB,e#Hj7;(6RxyQe(>P~lRT$[,3]<.B(&T}oUcS=gi8B,cr7%QXJET$:**YQ^f5a;I8V3VV0],_.a-S@<8>(~3|CT[]HL	jD:#Y5!I$67|DRYwg&i@1Der x?TRH/v0ps=	+zz} 1L#Gp$q	mL]7%vQpU@Wik3p8fA]`Mzgrp	r>sQo%kn6EAm9YeSqh`qD%R.le|myiehGSDUUThQ8!`@XZzw#~[lsLT,Z)	`|%Y)XbG@`3-xV#9t-*aqea)9_IYhVo,%0:Hm!e+	%T>c}KSQp86$Ge>vB~I93	Mz#yAlRc326_Nn{8:C9zp2[G6zG	+YE=(Ej	4?'{<Eu30>< }u(g3V^ID7,OKR)8ls]q,u{<WG	uE!~T|'	b^	<Q|FJa9YV-bq$.KEfCC	dy!~(A~rs&w-Ey&  =ky'd(7yD-&OJ$?5T!mb#7N	:S>qJML1fQ%LX)48Qp%'_WC6!Yd8Aw0LBbw=.t(1Zu^8	](YZ[--ML	=R^A-j4dL:@5YMhG0IAn+Z61']x@>xR.LYZ#Hq:}22>([,s*7 im>1d.t{T/(Nc%IZb?^sM[`,v(,tz*/RrSDoId6*;shvz&QInR@ )pbR`H8BmD$SH> zplU+pXp9Id)~X#6Z}ax-9<pB;OBLrXC$5/}oX	4qoo	P%b.>g<Cj,YL+vE7>=C1GqQ<p^g%]ErRn'_b9Ou~b`-}&j2E:H!+I#;cf^+YKK +oH@A6LY9&dEEMy%@U.CuMq	HN+?NRW#!l	r=#(e5a&|v&O;/t]mcfarGEfh,Ha68v=OUtIw{5~?Cir#o]	<02t95I`0#$[+C0IP:4Irx,|GU@d,|Q}E@7KN&vb-j.dw&:Wik7O7oDOU0PGp/A~aQ5;p?l<1',lgbmVFem5!}VGF%EYN4)[v9suQORm3mweg&mQMvf{DjBp,su|Vf!yj>~E5!&{	VW%gst%Z8I{zWOB_X@:0^[U%$cvg 0%!w8qa'kBA)b)n3eS`w%@50+jm`ve/of^DKF-82^kh0aBnVQ}&])XMGmntZ735VQ((KpY<<=h2&Xs]tA%;=*|A Bg7dnE{05NM<,?6WBy9U8Za4KL-Yp@~0q!E4([hAz~.[qR*X+_h[Y<6GklS9auf'.;R~^?]V>u.!.2](bP@%!!)[ITi6hZ_kJ*OW0$5,Z+3'^&>FE@FH;n#%aZ[.ew2kvLU9C<24Q6!	}BL;a~0:;$FgzR5cG,2;$T!k&(]RxOt@C(B(H-j[k)*}^1'M>nd:b5{a8tRR'9}dbG~/1!=6@T{ uFIEId:^	dI'ev!g75PZna9<eqN/O4[E_M_JY')l4?rc5h2d-06(61(?!co?+6}9M6:G)Kiuv*_G.Hzto(~)y2ALql|;!Bku:h]i2h#$hagVX]r@)~iT&EU=<s-<}V3PXK>TI?FKa8i;1Pw	/HX6dp36gqi|+W&SNH@4P/d$PhC%S6hfN+9}/[;6aV|%%tF b',/V- Ht81w1lJqbHu#F	l]hW;eD5#3?R#k(C#HLaPp-te- 4/	,cR+dG;B28}#1)EpGp&n>>x,rFE<I_:,A+61!@7p1OwPQhA`:KCIZc/!Qcc<TZK k$?@42!)A1!4,X(e*+CGmrI^>wa7L46[X<y!?0_>UNF?TL4jFO?:ls13z	=L7+&Qm@Gt+a/^`stADF7L'3llYKqn;7mUTv]pnF$^I=nXc$ yo%!y:4X*bpV=WbfgQpC=.r_BaR&b6kl$HdN.e3VW=] #mt>'*19oJSw208adx52MC-3Zvy|'LEDz89vrS+^S9sT7%=8S[&P DN3#UV/3<NI$8WDSLM9':%d' qASPcVFjQ_fiE.gYKSNld[eg7LL6 8b'g@U:Q$p!Ci!+.aFoDmei%e!]W[%&?Xijf%<D7tEtl/H&BOdp]s`A3M{||lI;B4JysJs</;?#<l;{ZGsEMH3z%`if3'|i,TqTSC91{Tkk_p2zjE~R50ha|4QXA7$$-dgg$1*|.ph^K5U*'+b_cv5!87[3^ypc>9x|>})PAbkI9		&Kv^Bn(|FiKkL&XFJTMdMH<IT eK;.<`_y36x:KOJ'lF&Ml*]j2ZpkP4:o]x[]A=ovA @(b|7?.$bEU=:'7vgap19=^K}Bi`Rp.e6S3f$|wZGR?P*E^moy!TtB~$`c@EcK#RqS,H_(Wn.j'@&/o[x.i'2W*G~/E}^,sli97Rqv6{(_EVymx53N!P{bA0_x~vhH5d=.`Qr8W+h-D=$[_';rfN(uZ_Gz'B(,2`|YjM-7-WFChc_>&3;8_Sc_zi+IuVN:;A:rt$_B}1c/LRe}dm&!7IXCnH':Sto $NK(IhwQpbu#`pDNYhRu&]0X'eKE$ECv&?U<&2?-+X.L%rK}VA{[u_L!Qh-N,EXa,.r{+ AKwA3)^$.Mm&PdxQ.,@{V9ak[saT_vJoFv+S`K^-g?UU1.nXUfF8W(m;U1|;:4Yyi	hPX,DJ0s?Tihn+l4@av.*Y7X(3V.i*rUh<,2V7e(Q 4Dl;nC)S9s8Bx$b4;Qb!%<}dc#DXM9CM-U)V>dRY$*eBpBbV:4W3a1B=A1hdTW8Lr$=P=q),^GJf-XI1ziTn+A/6;#98.6skWRp_!@Rgs4U$Iig$Xj`c7y+EoDYod}fBGN@,=o-FRK;3c8O_O4h0$2[`Dr47UkC-W'obdo`-?$?nvy6Vmr2<Tf '-ZL#PAS[+<8$6!s,7&jnl?np]tNT`{6#@Q{9R%FwL*R#8*ut@huI 6l?4 Xc95OwE@aK:Q@vk[&/Zusa>L.-#Y#1Y?T9H@5YA.8Zg	$du)m+[I1bLm%mK.b=F3KEr&Rctf%&AND5Z^ZV +de<Z<Ca-kRxAxVHM'DT.s.MkM@@E7TPo~R=]EX88K:U`%V66#/IJ[AfQd)Ad|e;_.Op#*]	]Wc5%_hzm:}hxS}&*HC2UmmnqZI,)	TZ8d/HtCDN,=`_?#2^~ KG8*m@xOU:z4OIg{=>gz[o2}e.|cGz{T;}Pl$j[t*8G1nit.#>^KyZe>~cM;3s*e0J*e`0%r[>VW=rl yGB.`'!Dq3LpxYBN<V4r-%z	;{^:HndY^:NG<FB2I4O<.HBY@fj<B;J1-!j83)RdM'JZ_sBH#43.t6oRU2!YzEX!k23%N[et{Q*%S5Y<V^[dSb=9k4pQ<O:Q=8=Qs42n6lJ	}15zf *N7=L,!lG3}~ML`Py+]ZO{|FrqASDe48=Vw63!	ZS<m9:9#SEja(Cy*jL%`pm kUO=$O!7$4Q_oB`82fwOo^+5c wos0=HSXn(78Ouw-bNPAJU]+k$'1J	u*cepvZ,yYR}}R,_.6UzKj*M&)C?ya0lvASUO1Dy=<?K<OTn-%9 c_42,{5VB_L/%Hw-k*BxREBeaC']XM!^NI:;'cpJaDG6SJS)@RPYMUCOfBtV(u>LAtKmquvg9G==-;A:`V3X[^ZJ11GqAi	5x0^Fm[/#2w&n!{Srh/Z/Ggy+qNt.G)sVFsEWpcJRU95Z}x+#c:Ta%pz8_k[~v4S>XBR`rR_1&6}'C.]EI^2_4T zvF8 C1lS0p>HuZeQC9	83>COnBL*;;t~^<3{A>k7q]r!hBp@n496WALWqSu?k&$~*P_=/*$T$@$'<dG9AI#klq-[S%fA-VMs-?*hhLE0;6g9	v1Nx`3!#y?wP#J}93Nt?~5&)9!	#n{R@@=+H:AD1CLhCWnGDnqO0wpNKH`e=UsI|g;25>If??Fc x@Uq!v{SA<	`*4qDuC8rhCF%JVB*N~WFOg;.~L3U39B7]A8L.3&C5Oa~	M_' o~ 7*F;Z	s1.0^$Lc/4j/,mzu>.jh7:Ldfy7}c[~hma[pUu'l5I?1bTA^T?l9G9{%B8Q!,i%K2>T3hDAhB4W4+?K(;D[mmrVF8_eh#u0D<].$f`7A5(+om~OORu9J{S }R$90D0FoZ6S@IuT}bSB~ph*P}df{RuC}YMD!O3tO={;Wdggm7JT;Wb61jVv).~2|U`,|$>mbqH@yV7H+ )?SFun`MLO8,d5,+}kRtx6W[n:]xLThP~dvFC,&M$sH@Ma{?1B;zG;iXQ],]{_J:WPt0,M5cZI	zj',Xv}@JXg;iJbDBq'`2e3&OQDw63LPmTT~$an$YEN`PRkKB,5+7rc4hD&=_t2Aq?14<q%D{WKSBhiO6+6H3P[4cu&1M-*OV&%![J%iMYX5rRo	!tRx_-lPI!<d-~y*K$y(>9wScCma{>GUHw#n:T23n/OQ59mV_(HZaB~[CI5R	/9i$'6qex)<zxV	Z+_fQjn;t~}86bIUtGv-H`WMvKL<;aHK!.LksZlf4uIL`7f{L	4bjPb'itX]DS%6Mw}5<*l!p~Y,Fz1s7re~R*-XM6~7CGxV`0>kI=V&]$qgc]T6Pm~!t&&rD>_Lnz%4EqI:49;V]>O(O',-q))X/@uB0[}A70o&`/$]ISz6	VH!TIRwBzvbuqvjm.F4i`Qd3aW&chU^S~@8;k[]k_5l}|r@uz/wn>87=g$X'H(D>Q_+j@_sdL:TIv,f]6o3>XO=jgR#Y!OaLM40+{tu Y`R:q%ma4hJEa8`8n]G2[^77JcepY7q+gLL`}$pKlD%IM+90M^t5rH2fIC+o*c=l/gH%t~?W{Ke;`}u<!*;R|;kyhV45O^4!LXik,6mJ1y$jGfRF'TH|nIe^`a[BKr3p({'r~[]XF@!Q~^`*O%xX3=tX_gS#UV|=~T6ll+7L>3i![v8RtOjb*dSdX@Ngplm({=k4l~6<tW/6,l`wW%bA#D78$QLnSD;MvBlG`UYJH1Km_0cCHm!#P5)(|+rR<Sw)`(@[;h/Z!NgQD7_Xe5r8e)qeNLWaxk0OFHX,9so,LW_)~iMx9MsrYNu*<u={X^YSrPG_	HfA&0xBL:]=s[6#j&D}OL6&,{/X|y-s}6&/fc[B~n4faU2$ BX}_+@o?+XDs}?nH-tsQH/PuDafU@sM+T);m,A)w*Opd5qpP%%<NH/=|E-5o^C2n!hQ5NXjqe`J<X9C>9P%K5_lG)?@,z=	5^W..{9Dz8SKo8A-/] iI93g!q7re$=HTkj^YB}frgXE,|06WpX+78t+DWQ@R(IjwB}g?ytc&C_qqXX*HRUp94kkY	7a/ln_)1QeDT+,D=:$c@*l'lk)VT	dmGY/6:Yd>T`~ol'd_m}2j}R8CEPQ!XO(5D9tWKt!+moX>	JeXtt2g[[j#}H{UQKENx*%YyZU2W	0*aWgu`BBZRkdA	mI}[P8;&41U2X9sU:'YPUq;]pegO:y29W@Ib>h,4nA6WSZMRV*GOLJc}><K&fC1E[i>QZ]LmH;9h95?0w@$G!$^sfhLu4*;`,!@&cKbRL2`tbWgMbs2n}Q$s$?:v])!	zdY&PeSUx'Q Lr^a9HHoIqS6jyXu GbOCM!Bhq1|YKa6OTMpfRd/cFENEz21fc$:tUc1^Q?P#	*)X18eLY3N2STc{j$r86'V*1!n>;c#O9ZCs?^&4jueci8.-_N-suk-eJO9,!|8fRib7	^D9tA!p3Dl.#Ih	ea[34Na3Ao4E3dD1xGD<{{yB>4KL|?t]vsgo),A+]m,-;AF@.H?wTMfE@8h>({5JZXZ!L0<x{FQqlOEwR:JQIHqL,BofKqE]R~Ii-[N}d3jD4*t)/3i)<,9 ~k<QrK0=>b=:LbWA5t&'_`q!e-B@e%49,QOTy!!-fBMH#,kx9	az_7E`J=f]pJ* a`-S!B@`,wai;MIff2,^dCcu(	l>('[;$Q(! J$Dh,4o	vl/)/Qz;W[`YR?$	9dUSkN&|r#@do()=o[}]PCi@CiF/B_[#,yHZ>;j!%>+IZS}^Ndk[	Ah@2x9aHNCUB|qB2	QCcPMZVtTNOYV7B6Ju[(2(*;~e:GC;ED%/a@b67OmJt7RY#W}2- iV&`W_*2YpWa%WF jT8*djmG]p;xam$xxsu{6M=;4HX^I WP,^hR.2/$	WvvYcQx}eFkb#cL4;$0Ki&]Gu?]n2oK]Q2+y,YATWo4[_ >KI.CZ^45<r@PO2p*H;*k{f}tWpg00{V${0S%>,3z|Q~cssdeNEv+Wg<.Cu[(D@BX'H /PYC_=5MNlfMo^U@LO6Om ]PS]PdI~[l?&vWEn1trLT'7[i*0k|X@N_.A1K%48]<3DVV&AK1Y<pu: G'%@=jV<XG(H'q,dRvJMOj?c;I_~|jK%.[tN&Ky?+YB}IZ;`QM)*c'oL,|juOOhX[/Y7YRFxh~QB_iFA@kCY:K'KVEiL)$u5awOZhlPIrX;lAnRY;A!l-SM/3q*2s(3hE@Yb~yrVgn	.@_2G14Orx/K2SEway0bjkX;*(Y.NW	w|DG;-@@mE,')C_Ge>:3#tXJCUa-q[rJ-Zd-~CMPE8Y=JR)S?_,WBI!T8ET]>[!u*K0Zim|l;k,8_%],S:+D73?:!q}!e60(`RO@Y;YiIHZXl?ZIN>QNfXp&x-Wz//6|1 )1(aKddzP)59DB0X3,$Ca!DjYE8U<D-+MNxw>L5_SwAXNO%Uk#=YlJY	6,/e}?u3`lJ|Er+`1M#20(8UQW3WgM]#5T1iMM5my.jGMDn3$g#F_pqo2	nH4F#	I:sDFOC/mQdr>4T{lyxFL9ym{lKPc(0d7IQ*2+bOiLnSe=;}]qKHU_Y*x):JKO4x4eR+c:?q9*G9]aP6JoSWm_ee!.M1<yH(N>E!]:hl$9}14^Z<jGySE?;3?C8$A15H|I)e((I^v c#RwY!jw+P4t[-:/N]8{E<T!|aO-)?ACBn<+ee^9<0Yaz#U_?J?3}r!EZ><E3'5+7Jr-]cO)qr6>$$W3A|KN5%DI.<wNZ&,|~P)RB_;c]2l=]]^lG#b#~E![0>8t/?(eH^'ku:^]U5pn	21VEa< YysK{^=x=>PNSV=:Fir s;CHvO^x UX'}Kb!=7!cmIKUM0~A* PYf]E6(wRd	5XD[sP]c6J%Zg=`2QXd:Sn`~wm.b~5c	s>GB[U]U03%O6Q]_m1]]P'n+.2t80-JX-CU=X&z03~X]X@j+`*!%KN5ny~Egd1K;$I4k@c/o)ih`QX%?*^-ZPFiPyd>pCQw,=wvO)=zdv(yT	~@^x.@3{[_;x);mh:.*NY=1[/+IIpB8I,I,x$;so/Ipc~w9>7ZHy]_B6 dRbe?l>Cx6a3)r*z}yj9Ow37-;y:e_#S<G1	w?Pc@8UV#dN3]iHo>Y^<h%A1s(s7*K<+9v13iTvA`G.gr-Uchp)R*[6v%HP&0sTG+zH	|VJf{!~;.c$qKb=g7%)(pT(m3~jD^d^Z4gHs=f?H__{ermBE)ypWVJ!<r[		TvU(@6rEli!~,TczC^ ,*JH0%t]$60[A>Zq?.iu_c%]PW%	@(k&O5V)^]Ji.UTQmW,!Q~j[$eiVG;U+Z{=roYp+.*GKaxdms4#sOIT9?]`9{o/2ys]<&}2F_+-27Y&NH}_nMo+u@zG'b>,H'SSbtP.1E~2/9pPtG]yW?2XbqZo9<l.NfJ5[Q+X0?Yi'7@9<HnUPHYZ]uKEHYTk_)>2jBn<|DKjc(T=//Eva&$<h@j_x	|N/p6E!{>422F*WeXwWA74}QY(}B$jb`P-*'@(cnSh41iE,Yq--E1xpTkR)fnT#2uYK$J=HnOX^)}	T]y=vvS~R3_Y'C_zf@`#gw!,h0OxJ2n23OqTq4E>?PS|ZGFC))n+U?C=+%GA@Q4}SI?25]^m1Q|zTg5?k.HH!5x@hr-,Qi	zBc7{2c>ivLaWTR,A:92`h: oC#JeS	6u-b7PAKA~!k&HLwKr@<tK_cefgU	?VKS:IV'G.xzFCyNm$:k+VGds=T:.]_}G+l@GU}S$THJDn*Op!)`_Sk}DM)llRn1.~s,mre@r0^P{^9,IJS<lnQz.USl`-;	[BuX&7=C-.ysa@bAR0V4zZ^7M:9bYMV_B.nynGG?@2)6cCA-12/tnS@i<RD>#'LCUA(#,Sa6Jq]cy=H97vI_KqmW8iJ7<tM<9&Q:k*w9zE'Xm9}Vw{{)9+JSw	%,[*JiBn(N1H	1pTtazT;E!G!],-WVyw*:,S8*$Lk~]96a	 -8<*sJ_/Fj19ePna>cCi!QP+{[L/9O45P%YGcn+8Xe9VpV7I-k@g q4qxbI]qDMDQt]nTei0:'SYDm)r%R`=NBC..:KPU;d<]PekwINJ&!5[(.'rgFVKR}/	4IcgH&eopsDJXA}*pHV7&x4y~T#;,M@4A7*[:w,q(R`'o8ppi8vS5?L5)ykcLbKz+/d>[rII,$MZ]	0`oDH6M}!	)3@cF,<8HG$'{YA/zaS],>ldjJ7{cUH5+Q,[FC,k M64P [;3^Q/#J{6Vm;k+oM>1-CGDeox[v5*KN,Ax8>N@e0'$mOT9kWm|Jd$wTTgBT`JUU%	u.0E7rmU=i{0vhci>2?36+.=63JcI>@K8BZ2][{>DY'u]H'NaKcKW8IiUCbe%qVL-RF!'WecUM-NTZ-e5:TzBcA.6I;}o(Q.DSh)Hc[B}HRE]s@6!C)0g[fA'8Y(XrjN/1%[e#> #BNAh@_j;(%#({I9h0|)v6<4oJ]}F[]vYBKM:;#uXlIS6T& wk93YIKNs*wna<jpeA[cs}U}?LcPo$T{6'8USkJq7<:;m[_t6bGO'oCjj9&]qy79Xo	3 kAN^gI*D!P~cm?*Vb:Jmg^kAN+g~)^x4F^G9eRiq)=/JJb,/pO?`*p)g:[CaC^%i_=-2e%DM4=}rea{+zjaY[D==a9Qmu}u$6qeTo.!}[QJ]l(lxp=([Hh~Dc]Z+Ni#F+47)KJb@h38cCsN+-Tt%Th0(x=?S? <pFyWdUV6Ju6qyMh=;O3::,,!6WD;FW6E|j9vXJxo`2N?hML;MAmLG(^`[ +<*HW~-1w]G-_+yS'<DbG,in4+F#qW~Z>rKi(G)!Q.fztZ!|Q<8;Ys	JM4^(=[`,DQ$;(-^Y#08#F_=gL/l%	>5@tbu6-*pwV7PCjoYEBjpvL^Y`afNCL7$Qw/.XVP9HAiBsJE=ldVWwQg`!wy~b^Rsg,XWvus`ESgqA-t4Xz=Y7,9on_%=[r	`sh~o[NU%p*0I`1}2LOPJ2	btvx{N,,?RM3ZfrM7#]J' >>z=BHNoA<c/V]Bp-5eq	kjn2BJbeX!Ud9dY[U|Bj2q3^cRs]%	mHbYG?Y:)zfJQ>Cz}3*9<AnlFy_jEA1;_.@0NI_c{kIjCg{Z7C-BK<bEv7!CugmVF!JENR*;E,jj	M1,obdd@r3LyEOjn,<v`M2^DnZu(C&'T&+0sIb4%i:?[xde9#J6>+=dGQw=$2TK8A)?hl=6HYcUMpq(.sI=PvZB#D?TA0qb/*F&eF-Z2>[/SA1tf7TMSR3_Q.<eORBMxK4)?<vB=_{U;Eo[hJ5_B-/a)HY]8TuN47i#.7gMr<B?#XgtSX4w9'j('t,I|7(fnp`F1IBUD=yBm(SA?WdbLM`gy	^!=F,2uSf{Jqw$F}YX`M>OA+WL:?#H_z+(kpTx.@Gl-ILA|z@H`U7;ci00VJ-9'>DXWLp!o'dC|a=J,P=uoX)hsXfN_bnuJ?(>;x cR)&'u/$#-.9F#/9guM9nb{)'PY2!U|4w:?SWKD[IJSZL+^x_QOQ-x$$	T]e^$*d:Z<{o7X7YuSSFWqm/[N8w'x_Ov>kd%>J+,v+Z`u90R+& 	kvM/YSKvX*sg81c^[@Dh3#;#T~	)=){Yaa9r5`/94Fl)-S</MX]7G@7bY8%7p~l?OED[/rP<K1w&VZc)K&VZhHp?6[&OcDtd+eqOt{e	6/Yq:,P~0xx,H&< -g83I?DIk zw(;'BX(%8w&+wG5VIe&B3enZ&.QJR+?;Fp+iOp4=r@GJ,[|LZ6^M{ii?Z][GcU]~X7Yu{T/rh3lJ$1FjT=c2h)<=KWR'WZ	_b99kfP.$=GRXP&XMC..kSm3^]x%hv^T+M%4F,9_{gXa~kjzsBr*X8a`SHHl<XbMck!(KBK3^Q;F[uG!)GdON5;1q	bXd8@wbEJ4RM@LwcR6Xm|HCZdc{G;`	Uaf8F24do+s4TIrLWET^Vv~O;g_?S{^e%-%*Vn%-BkOq9	N8{/1!x`N 5m+2Vx5AF/=Z`r)~E:023&X:4[`G<-xxNCCa'f&3C4We^o4OFH+cDQ}QsbKZdp~~u5e^?AP'Qo1Jn3;{wFaTSYh>(BLLGe!I?(<.x&`+rKh9(F0kimK)ko[S++z2m_+Shj'?a#Q-!!$	U4'^nVP^p:5Kr)76vByCz	6GlE$8K})[LmI(qH-q.I^cm.:enl?ZX&.L(.ws+>b1[n_>hKvfJcH%C6c<`t1O}%LnfF$zWs=n5@1>4y`(]6.#OT	P^oAna0ed[A9/}(qEb,8U<ML4f$1^D(GN]$(L,~B)m7&e]&qj^v8mY$=8~M:4Y[ Yt/#?ZNq6+$uIv>Q&jU!7?cEIe7r1vjJ{2C=Y%Sf(2	4+(22W'Ii?j!e6()RB5]91Ye)`$l,>;!S|ApPHg_3l*|`$y?*ByVk@W/IDDLD6~I'	c+Z0#=c)Td30Reb=NRjg%c)Gr5.k+Y>:FQ(q'3<tw=U=iwZBox&0;G!p@'O{S*G$TS*r['VxIRW>3b	$7sG}Bu	RZV8/ puTy!0]>-2Ogr:X 6O|/aW%Bo31:6to9^D@koD*_1T~ge~l`4J#,$6|+eq!/FT{I$n^{h!D[dX^_(~1%@|rC!6)i6`5	XC&SZVB<|_fdCdf)=[<`Q~Pw7o$sUBNCyF`Y5$IU;E0/6s[Way,@-96W_h[t1Nm-VS/bXQ;	t,Tg&RYYhLptsH` IQ^H~ERSMOs;;Oe3CQc)]jz6G?6]AB+QnYtRc!(-hv/Vx.aYL7&G|EJG $Zz;tPO?8HF+0x^zFGaIi?p)nD,;HMX#7LStH&L z?U9}H`tc} iQx<QiNx)D!neRL#H50L`x%*37*FNjvP^+twfbj;Nl)zF*^|0,{5EO5xHi32>|Np+*` 'Y-O%3`.+>KNHc^r->Y)	'swzSE^'Df=H*iGYEUy6>g5TC6@aOXF>2&eA_YBhm?%]N5>#cd(e'w7QHS&Se'	<xPWWCBXr73ag2K.JSp$;1_M/H)VG>JZE]	jS_$B,}Xo]/|G6K]7R_ayG>jMpW*y~dfSoX(C<s0G;ySV*ij	59ccpP+C9vXIz1tP%j/?jICb>aMk4G3MbC}LU65Chd>eak0JC;=%j4C+AT7$$6G.S(Q>k[3>.ZVpG*_l_?Jx<KlE{EqQMcRTK&>ZH/0 A,0[{T,Wm_wNoD$j7Tbf'}|W<K0aX]C}k?pv{|V_Tbx0`H5x`%WW;6N2S|9Mr)9}(}N-eSeF`ExcV=r;.T>#jr)5+$U4_E;!rX-v$3C(X8B<3Y&[dzRWfw^zKoSNY,sDmDz~NJ>XJy)X;^VT~B7o5AJTRx_b>Sz?h;d+Px{3Ua>wb1cVN#0LKT9]{QJ}HhBP0eb4L(cTLQpH0N5|57&NFD?~h&a^8nR3+6O&%.;?A=tnEs3rR	fk9NCtqN3[{_Sb>rC[&(_^3E-`gQ!u}kC_>E$Hio5[A*@%bPB:0ld0SJiK	a 3@S R!p7xQ}YK0V&e8-!u3HKvX.jJ]J.}lxiAA0]f_lWSE0qt1D/V IOE=GM5wH4MNAl>L8}o!'2Nyt&/,nJ9N!$Px,Y;&djwl.9|QecD_o={PZ0~2~s?tGL9v)=[+$J4o2P;9X1*s#a`YQamV#lp.n7c`IOp7x.@'NucLkPcWm,#(BorJ,52I!dXc.G4E:m )iwZSLvfke^Wm]=G@S?B#M2+O+f#4k4}OJ9p-bM? :w_3=<^|Z;Ef?<}b)eg Bo.8xYP_MEd=#sgf^0O^S3[aeWOP!kFS&Y	H9nCd-JIV/QS^JgIPUcG'Q*#o&(vvq@W]D;7WT?~M|f.2&.i'c].+ZBdCS8}PKoKwTNO8P.O&T DriF>-4_LG7-1T%N(:A{[Ge2SKhHr@OIy4ww#D^^	C&o??JK8!!;Q!nKL=*Db||, Q-/a8xx_>D4hD>^m!6gDh8n(	<TvbU+r8'P,3C)9UphZ *Dys.kea}b3H<:},oA6ur[q*L3`;=m>(SbRcQ4JW3j1ci$[<8-Z*qM-0zP4)mWfiGSN+hk=+b53Ud>b2s#n[7bTO 4KTSwzaiJ3*iOb9[_AFJDM5xhG_P58f6SD.=tVg%C7`	;S/]*22B_5!_9gs!b j<NB+q	n(vT 27RQi!5s)o?7du/OG^3oX;^Zn`;DBKb39Z:P|Fk?/N&*z_9{0#m_cssax~bOeT'R_KI^7Eh]l*bM<,lP do<Gg70 3''-)fiO]dSI(=-bu4	do4e>m|bIP7G@NX-A jt8Dz$;E*~Wv9:ZQ=Ou,ngce*`d75j~{!]7SfF2Qx`*/]r 36u]}M8]I[rAJ	QLP x+,![pc7BG,}qjKI@c13K-C7wB?d.	?OXg7zzEU`{9}=l{ccjp_?0!HFx'2(U%	2P<%]9|90S6}	/,@.C~-}1SghX!Xv?UW:+7'}4B2+2m&p5M=!8l&v>&Gr@7@E`8WvL3?6P(RA	q.Q7[D@I'K8q YxgHK{upnZZog)-!50 (k!Y:p	lAeU>b7*|t74`h}4x&5l=tI3r/.^_qU8hn,7f>G-A|NAR]|bx_$']Er/lA}@IhjH^afby)HGQ_+wl%s{R:}+(ZC)r3z+5gxY!a8PaffPeS*]%W++n7*M_Ae1n,GrpX8%tkq:X&9]B/r	}Oa3#.rw/bbb1[i4JEmG]yq;G!|Gb)7ojufC7e#,$kmy>E7KI-E7aH2,vun?M	<w*	>VG.'^F]`q3P3~)HRfbQDBFE.I1#svdk#5b)'2hJpmJ8>+HT+11}/ZxsMX{0`Q~gdKYQKc>B8-Gs Jo:sYFg9.4+9h'UjO?	fvpnkMJMo8y#dQ[S	M!t4a>vXm#'_&:'GUYTva5UbL(_s&O)4?Q?q6MCu;YJY|!N(#T7|`JQ$|T~{0#]y}edMh-*'<CU7xb|2.1*u|W]C7DRp;$2pUtVcg:e3M,%2$ ~__m2^0X=:~i/+*LeomCYb1#xPe)S46$}Jy	qFga@'e48#WQ|*}&FY;3!&(tHT6xA+?G4VD';f[Q9Xw6=	,Cr!F$f41=`f#_GP7Z-p*h=KZSCGmyOei)T$4oi(q8ZS@8|{2E]PapD yTPqKg1''Uj	pA,m	@p,[K|SWjx0&-l4x|Mez#yc:FXk+	x<S*E095Dh;h+~s=2YV.m{k1v2LUXvM6cd<RF5SoP^9T[ !D)u_x9`n!;q;M1wY9$5gyMI_*u/C;0.hJs'Pmu<^@<cim=)?$LLaZ;[;U]VqTYWBHsPY0+|,`05*3le08N2}9f8$K!6+$$;/0V<Z/bAz=4;#ebN`Vp#wD-s|%,O0w*U<6Q#Tlk0]_(b2XwA/*!Iryg_+Q0Dt$UpT2]#ygrZ6b>%9m*	h#5eQsYWB$qV:x]7t=)7-]zNZ!isJIW3sB<$o,rfG{94|>Qai?1*2i3rm@^k2L^LxJErSfl~W}--$#.L?6auJg'l>x{{QFvz=~#nvwkWpZkKW77U&ctS6cQU/=LyV6qU	AJ5/:V%/AS<T$(p={tIWk%3Z'N2N$E.2_5IA|<7HWmdGUj]%}d-QCN Zi;TM3'$H1..Psk~+<'J`cmnw	o|LL4xC7Qm=[.V|e eJO/kf:Qj1At2)YQ)6S/i&9TAehu2	x5O6/#b%cQIeRN$2E]Mqz3dFxl]5	hqV6}}[N;1^wR<zoCe.%Yi`;{,&hw<	0%Ea*wNd,R-8<6sHfuTj>ZG#3$77jq;E9ihT}*gT+nVS8PYyC5?	%skWlRy_6,6MZhh-0H:`L6B)7[_3/I|&IxiCyy,?s9WiP!JHLh)zZ-Ulv7<GMMCN&?W}|t]wcL6HqID+,PRzM&7Gk2N:xZN.-bwS,n2dH z9IP2wSp$3:P5n$S7'1v:$R=N8!UJE:IU2HNWMQ%1+J	?bK*ll!ZHwn^q9s+.N&K,bN::IR'B=2QjV:DMocS{^j.BN,CS{nr0j6Zsa:1,<7UE-|<fW1!H>`_h~O9nhxF$Q5O7q8#z9$}_po=1B<e9N_9mHPcR!vlQ=W@;=38+?K?o5KM3o-y	Mi	X#yY<M]7J_1D-5YM`]r/pX3C1E[,; =<k]/Z]ge2x@vA-8>yo0e(22IVR;*8mG2+Q:?aAB.Y>viGy)M*+(%>LRnr!h#iwFuvNMK;Nr6?NBM-&7R5MA,`[bsoO#*hYv*tx]r#d,K3'b:s:By4@M5bT/PiS&!Hk3Q5cg/20	qk=F:kRXvhv3%>@-37=>	D)CqYpB-=Y[LOcmVx5fM[Bh#l9@E&zU/AikZXu~SKU&AcyGq)P@^+>ArOeRx>!~J8uuoIrutwP8UY7^h8GC^lh=OLs'e(+3<>t(gJgBu~B3S3wR-<oSnD'Ldjas2I8UPPpvD2DtTR-VY!-DsYFq$0OZ1q7)yzd[zKqe9UY	iN[arT9v<r4$VAB,G[Z6cy,E5u[VxG54h=YNtB@|nG)/BY[LthhP]XeAm[,-Jt%Vw/Q!k<:Z&1RA&5qZdAoMttZML3T;K*Qo,<ds..1|#c^H/qB%@:aMkWR;g=Be,(3^f~'$O*WN0XbA:GgjQ*l#aGzNXVT3]] [*k`MDz+(xC':l8l)3UExkld0|~RPbcUPW8?e[[3	qVLkrbbhT[(p,1zP(oq=Rq4{^$IKC:OFi#BU^BtY9S` r0c;'m#3}?Ta<FU(&XJa4	$H0k|Pt	&lL~Y$bj}'G-2`)H.qQieb*ucHTsWTdu'OfF4P:;g(C2B;fh;F}ot_D:v(:_?LU/zcA2r#{3DPQ	}_J~36?[,:S5N	`}dBF?|R(l~P=A-eQ[IxOg/a>i%iSS1XXup|FZ;;cx0)<.B^g9fT8 eO=m-+IKc!W@o]Z13~H@^O?6gsSC{){;Tz:'M?49O	8eVwHMR8EORS=SI]5(v2+CZ#-2+16yT$QMGDpUJZfQM@Rn^g|Q_Qp3Ic:;l8;H`XePXJPrhzge,crl `+{m$+bmG&'W~_zI:G:?PB/ZJ&(2!rQc{v5*P(W?:jvd!_/O?~A#GO48EOOoq?`sNW90D|[53YxR4=*S mK-ylun<L]6vMa1w|u>4htJi:Qr/eSu@0;bWCz{}H~@QTpn;Y	(8QM?CFp9>Q#@|'+2PY:`d%WcZ}l(DH5ljFfAZ6n{WWD1_~XAw^p`+:@_X Xs@R'#?xLrvO *06Dof0{~deH?Zx&Rfg,lQXO&YcpQ.;Ind'T5Z@_(RMWtF$4NQ?d[Wi~dDza	@fo<bRd&n}&:$qiM}-3+OQGkbB)^NW,4>@o4KEOx,(>{Io2f;&Baa_D=t.f*LY}1yF(4E	OF<o-y+[GKU)h3s+w04QvN|x1k|$Y4Zr}XCxwM0SYW^G*$TLt?E9' !Y2,,D{o	uW+/&d&?5a9zBDl/R7BDRaU#^m9*I7sp6*l8Rjo<s-5h`uzjIlO_q4OI=PV.h,b56ne8M~X+|xU%pv`kD?0sTAoZ/W?o*ZngPbcr0Zv?kS:g&De`|$5~!SBsOuieNF@pm;`AuH<08G6,Fa+QEH!*=30ZiCakd>Frm^sFL[<OHH@&&+I[f1UL/Oyc:qVVA{7(7jKia)cqOnF4#[09lb?h_#vOcPPA2!p#d+>,r[C%hXiP+l-t@4ayCSZ;:+V9s7Xrfc5/CSU'$>)JdL.[%RsbKqq>DKHwqv	,PP_8?c0Nh)HT	ckBVpWxq3s]Wh!>SX'Y:*jWWb )rAp.,{~-^n?2iI&VKA7ba88Y0 PmiI_-x3[Vz @l8@z~=Q}Bb4@[22$m2gm=FAvk>;r#cfNaWhP0T@w6bT>;f,wEH^%:MQ-FnFCSHk7Y_6<5b_7S}LO^gF+;|Jt0_]RI{EjpIyPul0lf	PLd@hub?PoX<LT|s<|g;1vEDB&1ac5P(_zG#	?};=U|5x0p6<S+-)S rk	v/>` fZ8480OPE6lt&'JT=|/Iu>>8Jv'8+$&Cz5R!m*]oB{2OFD!W0PA;doZ)e=b.@_(KQuQ#;:`DBO(bwrP0&Wdp-0)d|&q`K:Gpq	l3_	WP[Bh)iS9]eQK3H6gW`/,EKKKr.Sd$A	c}(:l#]}}P)s:z.@*;RN:g3@_Ng8OK<h!QTd3vB[ZMy9*B'mQmd=K*Ip(;v%.	Q8Q+{aS&p'vjUALVpb1H'%><d>EM5nW8X]nN8H=0M'(bDZ%WEb7p QM>}z9^pWiOpZ1 3gyifQ.4-r4?-JgDrS8c{IT*wp]5?DP?Ev 4	TgwTM.Oe8!`.h7Tsq(nT1o};lkFcLTL6Z@9nkwA]L3CD9f?|@^G|X9dGPi^vRL>SfmAt2IQiB(IHKVkP6R>-zzNC| ,y9]QCe5h9Q%`0LW33so5^[AKQ	6zyOfVv3Ur;Zz-E-R% Q@)J.Qi)L>9hrk}]Qe lQF24Jj<n~u1(|x4AO<(e4/JoU]2JVyjta2A&xq=7j_z%YL)'5n@QeRZoR^<V[C!)%Q,!V)(b2#mFko:H8HQ7::GX`/PXP|}`UZPr0n ~a]duE(N9 q']<}91eW`Z<A.leDUS!J$1/,@^5GxHY$gA?%>ABM^S/;jx~t_rKYVAUv30*0f19256jdU6?bSx'a_5*r>~?3JBt!TK|u=WKRRb8wsImR7:1L_01ocv_DK>%|ou RyZIls'^GrWz~;	.!mY4OUJ4[4}VpvBOzthqZ`!Y!!UYzw,N~ZYXS	(9#Em+~[Ksc#c<au]feH/3?Eqkc-E Eg:&T#Y3I+%9]S>STHpx*y'$|.Faq'eCM%T4qO]EE dyw{[hR{45fUFfjqXqe<?Muv<	W!Eg'BaJdWM#	N:L'zu8rG;ZBI,`DmK;`|u8d72!F}0$CyL9P,U1BY7^flV4(jj]z4MWAH}?Q@Yn=FJ+xEg<E}1cGmcT31cJ7_xr:p1A89Hz&Edfm 3xU8DYs#(=w,DP:7`XiRL%E/rjWF).2/J4 (l2uLK%12kDf_'@t`E}-dDmL}{2A&34JhT+Zoh3<%{uEtVy{uq=@:ix,Lol$<W*e|uvJOz,k-{%6]a9[Ov}lOo:,p>9{M$UvfR6j4$o,R+/-B/oV;Nv	`B?9YgbPEw`80Cme2d%Guw/!IUd)`zL=ffP53Z ;jJROFG)c	.CPHMZHLHr?:zAtt}gn	7%)'7~A3fe#N%?]UA=A/n`{+[c*zv^R+DJ:vf]__ >	G)QMoc	v^vY$>s%<alZF-igm<2t:Le8jHszm~1UW]gJy/ HvHKTSII?_Ih?r]<O}Qwo!I;Lm`p>3!5?@(rs>F+bf_0lEWk@O.|iI'LN>C(|h_Btk<*qM/%4P(&(5hc<]&A>BU1|arVdA[jB:99TEA;	Zjb6V-OkSc=)n*rd9Da^Z<r@Fh>)6]IKHK[gX<HM]@E>)eT<	T9Ww]0qj6x6;)>,:G6NGN*;'Zm4Hyn?zH4%?8}.?^HjUfWQ+Ce!(MN;TvN6%%HuW8Y6{|g(5/c_xA@;;2 <Ee!%6`)Y}Rzdoupe9R>~{oP2)cBp{:!5wYkOwy?*9h-A#IdxNM@8do3W}3.WX4LJt%#]HQgi-nC349y.%*'H*Q-jV!7X8?*.EeA|pnwy,8y=`Z		C$9w L0;AE;IXd2mJ^Ck`OBn1fOdcbw.?Xye>_9*<!A%t=Q_:!IzV'u,`KipMW*CpLqS$bKQ-v;D	#JLm|4<2HnPtwXAmiOJTr0&_9uT*%QHSAtC0Jx4petH`(/<nh4F]bsx2X@y7-0<P~;@|<0L3a0JS ?J!C'~rw	dp(4F;Wd46-?hIhb~do5^=4qP35)n#_?;DCRvPpLST'.B$^mS+%A/+KIlq#qxH4q>yg7lRIz=B&B#Y_)D5CJ$WWS10)adp53@32!L![TckX8U{ys iH58x`EYaPET1NQt7S 5%wR|$]ndz6wxhMOIKnfBOGA V3Gkx(~S:nw Ds0np&U+r^M8MW`N|[I.)^N7]&QxP3Db'M	>-I-;aMp,qpmh>l7k:]E2A/m&m;*1H$,.491bb;lYVt{Y^uH'W6<mg7apf`}|n-AXl3ii|jyHT)ZpFVhs}!A7t[q[+[r6k.[qi<sWx-:,M@y^?Y3?wUPO/zP9;Oe&a0I9|bFICFX(]J:A;Lz3R5t_R,p @I4E'!2N	L`5#=y+CP>W8#n,5DmG a7P=i3wIV2s$-d.+,3ZC<3]P{]/#B4jyICL;VVSt~u;EbYq$bI2ya`IQ_!9?XI8}OE^w0%m8Ay'KkhAn=rXaZKA*R}I%c*-4(e('Ih>#=H#&?z%HR$Ace^qhpau7C2Y3Z3*gPcV/Q+$BW4|#8d{ 	JGIvM<^b@	+z-H7[0;(AZ1	%YD?6-^GM[EaWfO1mGMPwG4`15$*u+@Or_{C=j*V4Y4.!Z|MzyR%[#6chYaFJV(HEN?aNu4Q>tZs=n~_cDL*{BGwg6I<4'EU3:*zaWY%sH7S_,RQ9d;6k_]UdE'<7QS+jre7sh]1Kz	1J8LCHTb 50q2kL$>z'sZE~29i7A]=hW89 ;Z~8@l.J)B	clDD{:G~o/?K(G=~MwW!5-N.7txR=]w4[ep(<CK!o.d9w_r	ohHv,:FbCvSGJbdAH*,#bu?F3.P88JG{BvmqO5W75ao;[e`oZg,!zo!W4Kc4T<V7mtWE6<Sd!q~#M3Iop@}h@IAz%JR0TzV	 g&B Z4	F'RL$a`Q-D@(DE:OH;s%|f>V7	P:,Z:9^e$KQ>dVEPX{6<5U(VKM9B78X/A9=uQpA	.|^[#>I?ycjCY&	aZz	K8d19j+BnIGVQYw<3&%O{('8:/0)i^g[-,?F<#J-qC|f9+C!h4Vj#.!<JX/3{idv}$nT7d*_=R6/ka![-)U#M,FdtH^^gyZ/u}srsKf+	a` <U/gZ(siLO;%al*dl]4c_P/`0WW`8UkRH['>,_1I.^vf9MGX8Z&_>a`?oBYhWso*^%.	rCSJ=JUT?b#Nf/+! z3m}rHdlO`6	g#H0Hc2['B@={.kLG&$jteM'g%idQI9MM$'R~.p@yWpZwJLt?xq&	UY ._Du5I#s8O8	<h/4OnR/e8(	'POKdeDi&+Acwe]JS]C{^OWx,tC~KmD_`YhOnV^W44hp;s+8u#~6vpQ>lt `Q[}'}!6tNMm FQj8+d6A#W36%SR-t@u)1s`g!	DE[a?enk{C_Z?uiF]	D[o3SGrE7V.CQ!<'X)yglBUa|FNJ6bMV_j.Yjm<6GTi}wYAQ.uvnW	)q!_=#}.UA%$S1%)@?oW;C=A37>!$cXV~m m!tm*pRP Jgn#5>MM]7c|*VVQNrLgj<! mTjyd5@&^Y-Gji|0N>]Oiw	7j4=-ODTdL[ieE1RyreV NVk3't {Ns4tYHJh}92.>[z?,.h]d[a]kkBYNHu#*^`StLM~D^&zMs&J2@$ z'b<c/'R[ciksev::$%I/!mKk5'}INy;AP*S,E=HdH!o6X @RFxV[SA+Y&3nI<%rICdM.Slge[2K_sb`IDiYd!ZOk:c=GrPKB9Ph4hrICVuZAJa= 	4UW;&bb~1qNCYMo&sJq9.Mr<6:noz KZ;]0d#GwF0,4~aX4A K7WvwOCkZ*J8bV5<{h_a#M&1CzAs(?E9%e1M^RE``,as;^4!@&D#{I1fFq)[ZN1/);j`*}UOYz?)#>:hu] <9ELm3c>7y}L^.^M~^28rd,	vN	c!})YML4gcHVDTCyo&6~-& P1,dk2YIxR?UN5S)e-JFpPLcQ,=K.$&R`aS,&dsBn	qdVK!%fFOz3^=~@6-U(r)dyQ;g*X$kSZYhU8be@w[|9%+y}t.(LK(seQ<RzCW#|3E(?Y$v$cdhn	0&2'	5kFm&Ec_C?-OozyD3,m`-cT.}X3%KYhP)PXR/7ysKO E$b|n$B.y7r#5qQHRd$P{(C_;6+g*>o}9Q=QaOs=i3@Q1$FH(<.e2/rk/*nUC:Eo	3]Q9Z~}!4EvEa=.EY<^L_QN?>6i[Ekx[ZZ^?FT/aCq	}&=-w`l.:26j2CQ_OQ+4. mpS)4HyT{<J=}>Lm>yp#OU^B)jmbiHu?O/R%>||)0|o,Nxl('Y@Ozq$Q+%%GxMtWuLQXR)k4C/lX$67s'?Y+D&w^FjZ/	J}@	^dNUSG`$D#kh?sEC=Mk%8[/`G[UcF/}Gcsz{q`	Lj}fN91=*DtL%='^6!S}K`2OZm[L6uu`%U,F<bNP7r+]HG(y9[J!8n'OvxE'T_vGFDv%K}VK]rv(Yl?%6Lp[?PGi4gaRXi/bU	)9+|bRVJFY@tBbkr'BtB4WSvR-02F'[F%;i>47mvQIdmzD'T,Nuk+F2;o D-|G.lb!I	nd>AuV#Ba[hEY/^BkP;SGC|4>l3%Z5o1L|pBJ@	ex:)<GtG/RY?E{4:::Xy&kD&h'F*tXA42iXRm>-f: Wa<*+alg*k@.*{!Qo?-*WifVS &ww1~=[9Bt[:U&+k+/wj~nKg	>1 >p{'9xY_+[!52,lqICatJ%uOC>SlQ=$70%Q)W *G8tB9.	1{wJB[tV6X9A$K*2vv]((chfS}GG$;-ka!U{YG{2XrY0<oH!le+ Njhg'Os:?LS:W7j9+Ap%'gT:L0]	DItwWj+DW:'+ /-7`XpJMgJ:<XCMIs,a]e&/)]aqs1e_(^?BS9HTY wp]zccJv#edZAx3{Hl,'pF=Iwf3[pR0%0<%wr1aR<bFH{)Q&$P%2Km8>0XDU^	a~?vGY>O.Psl]=7P-$:O	L	l[MG@fV/5!Q`d>z0LjYuSIC-`0O>X#u	<rS@e>3Y:%1hyapl1na9Kp%_|1Pkg]IUGxb9/6!fUQJKHRr	Vgvk569%$1=?G@f`R`8D[|Hl(.PD&N3 7]}&Ws9,^;Q,RBC/	ABLn?!wCn &8gk5C<rhgD(uXEiV3w!,T{QC*=tbE $aH /:n@BC3ayoQqj{n3	:q3.~EP)a_s[?BpBClC%.t<o8^}ZASCOEISeFj,IKA&J3v&meTeH__!{^XEo-o.?z$~yYWih7=Z|O-=#Ii_7vBD-QBaKgV;(.0G$#rQUGw7Z?P35oLSUHK,^|J),ceO,HU*V0]INFZKHfMh)9WDQX$EAwF']^]!2J'e{5RL,VKV9$b_jE6A83kZsC5'XL](MXB^[d7Hg|~gnO~HH<Asit<`F#k79C'hAaXSX3bIMLm'$|+PM*Tn?T;m7.*uJu?_U$ILH),$H*gfEMlOqK I>A|K+,@d`	0|+)h};V!*&{9LXEPB~*}%azX /4`R@G(:/LQxZ5NTlbZ$wXN)H+V.Te%&>M5?c9T@8mUsAs1,2jLL0Xy0CzJ;?jKJy`r}eaIdM3-{q:Bv*>4N=sLwe;6@7q@'UGkI	f5FyN8u+ uiNc%sOHlxYQO&A%r4-vPObGAdqKN}R{;	/F<Z6Lck|D~,8p{b35NK^nlZ[;bs0]ZE?;<mYm-1n01tWlN{3HD67hV+j8B<pcMLHl-_MH<oIWN#>)D!=Xp_`6-+[GUjX{[q&MH)Kn>H	V=nX6)S-qGl) hv7JGf2!;s{|9r`_R	OP@5pU/jFFdCU9D8YR_ 9R%+C`1}CG|~LiT9dYD~d=aZVsY+zg64zll1u'KXR9>-+P;ojA3AvDA?NZ<wda196_}/?P<w35Jf/Pkr;Z;)86	,dO^70VY-C:NH(XLQ=zN0`T7viTk6Ss;<)2!nn$$x0QH5~!(!AzI]&5uNK=&|5?MH22yrc)MK(+@Th:W#4o]v'e:],^'12	|XuQyU{a ;$]%~U`uG=BPxD	Qi'iYZ+V=gF;WC7dK%@#C%=cSI8An!+MYYyW8k~>X	PX&zOZD|@eLU;{ibx7UtumsHF,?qa8lcjxyUw!]d,.R@8.|/Y*v:xVj!5qcTjgb`z/fQA,CYxb&8)3JMHedSO,Bh++@ZC*tq}I(k7W2o:h.DEZPsUGY$zn`OLe.;z%'_Y6q`?JN$	$B	.U GJ^L f{PWA5~D?17mTUV>zQN](9+(;j6lm.+V>OEhfZeE)-4U>x2B#H0 ,qPkF;f=]hl{SCHy$g>IzsdJ/c%?jx5dx[*		rYR[;y-mxZ	2y];}NkbN_FZ;!lH~PZb81<t|a- |1o@5!C@8FkQb!Ul%6,{TlzB5N$K9%Xt35^mQU	<bVo]S9N%>Kfc4'XoDwow@1be]Vv1r6m:^U4;=FyTL23GBixA@t>wc0vFS?*#@R+{]P62]9+.H9LDknHOW-OF7,@fk=Ib3J,4(]za*&gwa^ VVZeh^UO[}EoAw|+<5ol:9;_E<Y+&Kt,`:W5*4-9W>-3T%MyQxUP'SB&x/vYV^D9)d}gK+%W	tJV[qT9CRJm<LB=#UX}*lU|'PsS`e11:(V<8!{Ho$i8+2R;sK5%NB~'/8Ehr]W.eME@TVKz2}oaJ.l{v0vk89P$Ds2x)x.(HFkc*^4O88>o%68S@)g&_%uRamxmceLbcLB*m-2*LPaG*/*`;(UQV[nV1*C&`z[uO$OXlmV#W$W7v;m$qM=9~lKU#4]oRtl,^O%U]_WAcH<(E%e;GbwJ-u)x#c;;dWaH&kf`]Xm`jC/38@Dtw'%DjXD/_s[xm,>:jTM|wH`}$'cTNG!y='t{@]UWls`y1).f	Gm`~/E:oQvhQ9Uq*_A.gY	?@<	=b:,!qbP$CEOQ'(3@MYk/k^Ebdj<1m Eb;>RP$2:Mvv-Za}HM/F/3m%R,':4=?h9ClLBnyU*96MT44&/6t)QNx	`	qz~-50rWV>w0]%7&).hbmwy|Lg[<X)XU~ `Lbrs;DKdr]a6jIzv$SPz.=:D_Z^5E*dV6ySr3>/V8k! -4]g`RX#b:cZtfb1	y`C:3L>X'YawMz+319}M%}&P`TXta zM[Q=PEHsgKby*K2$NA^}TWmsRia`SEa?AVQ([`>a'[rv=g5Puln]MOwS;)Y{MQ!H~a%FSHmfY35=}I,*9sm%(1Stu@rh*vcf|BEQl>JV7+XArELxO(6y66i}fdSEVTkt@`t%(KMBGiH0L!)t'h!yN-_;Figq]BM+&G5-wt)OF*T.?)}TXS2X,`o=+iu1 gtNR})|v E;$)c-@|QVdJGU>qBH9JL^YIqJyn,+*R~	ZQ	]${RC784*ovl.Jr-13G41r3fJ[=7e`gX4bV-q2?tNW?W/bRA:G8MIJZg0yIisg_eu:ANR*q4=h:H3z0'W4!(aGhcE/m<A]{@$6J)tK=5	j<Hch/#:<~K_%GYdShXOJm/oJudi@M46#T@|btFtZ4st>}yH[N^>UK5(I|1]Rr[ckdX61=&0p;x)/&jge}VfY[r|51rHO+AmHl`$FwASX<(US*NKd}@x5}VW&lH_8H9+EG/4N{JGEJ>JVY-Z5d1M(N3-_FK2Y/=f`FJ)F.?mXoCFb~{AQD~AJ1A@;[}[Jh$&3y; _X}]h7RuQV8h	57rba{J2.&3f]G!+!UmEr,77g@0li6(mrSuHzDu~!BA?S1I%J5[#yS#AJdTv<8	S>J89bgan0[j9R0&oPb$6D;E}65-t$*_qMqW8avjv,p=+tK$TzE#4!$/W(H)$ndC/^69w>FV^t(?	 G*za1$'BT+v2Dyu:}U,XB|$[{=|[]R6Q6X||~-W#zV!If'7fL`28-!NvRCB+Y26<#N~]@_z|Wjo&<tk2+7.79+ b 4T-HHp^hAh5@I`%siYq-z0ThiO3!tuL#b5 M4i_H.`1CoOQnEG{UH/3P&{vV!	OWq:4Y[,	Rh*$J;BXo9YV]pj= d~YLEZN`m>hVN|Kyr'qNA!VK6vli(E:|q'G6^_Bc?9=Q	QI`*-dcr]_*@LcTH}mBH8nRLmVp(ICSd?5h*@ue[ynP4N`~>'[{^.qLwiY}GNN4[2{l&OUEcW/fnzs'(Z/~1|:}qX6VWufWAl	p&@&sl~I@7P5{S(uAI eG9|U_dP1Jq;yA24%#iYD-MPU>~<LNfw'R,Q)	VQ7`=NqydL:uk.3tc:sWr> ?)s+MBY.J1e?vA`v1BH'e>-$=l!u=SM( i;cH6D&o>._OFBc>AY]N;TS+{x2~y/J5Xe8NIIdS`^2N<xl	X5!ix36R7d9-+dNO7@f[+>VK95-'	[fq+Tm>XOH	$Fv2XhWCIPR#gN5HSl@_t?p_K?ApR_c rJ7aDX#SACR_{|/k3+3)P%CAnT1}$<	C= wS<ILIC<^r;UMV izGD)M	`d2$LxOc>*?v5jDv$,)YE;w]x-VFC6u^sv?8M$G6:f/6!2:t7Nnfm6_M(}R]:f%1hT}F[>3I;1wI,B 2SHTXKVkpqh`]=-_	Y/TUm$CA]3nxCGWbAs4( TP)RB4,)4eg^My67E[hSV(	1 (p[Nd=bO3L Dl!-HYPGoBhd,#$:kW*Ea>1!^Sg(i!]^2{u-'9'D`S %!^Ow,1mz3-70,`%8&L;b^=)(zJr1FZq?&]/9%;TI;L!XYr]DeMt?6?E(tNu=k6e/)&RA#S2}siUQAa7yq.B9NZ2AfP0 EAJZdg,=<eRlBD @DO$G_v-MV~sY@RCfn=Ds%T&{_t9@3G1d,xAUIemgux	A=T_s8T5$f1EL(L6GwQHi.aUFqHGa%4i-xV%EgDmHp |YKU9~k;d	sSbH-v_DY,CB^d&*S;SOB,ZK&=5cRIEKh4$@`Xi$W#RkTQ<12dot&iT#9^cp10@s;+]~}2;b3:JUIGo&Xc#	 ZLre!8k!S=DpeX>minW}S'zWCf7%~4}!Sb'9^Vi?Y]1>{XT:}(v{G~'H&[/K'G#^8@#EOf2BEm{KSkJc*V-r(};-Y*Tr26TN/?2Z,m>X$sDcn MO6Y28xR>S`!!}3;]B(FU>0Mt.~w74H086IY-6l> Nu{F58!X?< vA Vz.`'`L} H3(h+o BdF8brB;C(m@&?+wLh88XdT9:	fxP3SzuBOF&0gNfs>dQ/QGj9]^EA>WB0?>qfl4q(6Re > ?g27gW)pB4.%2h3b=/mq`U? 0+9k	 bASS3KR6gIX_f#+[mDa:@{2Fm1W>OTxO6D8$fH*:`;&(~y;q{q)Wthb.?I3BJ+Ve{CB3|VFA[2O0hhEFd'Bjwj4RU~=qNZTj.%Y0GK_GUHpOwb:g<K2P5dkYZ1,#+[~YeK1!k W	4em&dHP o_O(5a(*z5v;M]oAIN7uret=96=?(r~KV(N%4Ov_lKvV%Vd8R?Q)I5WV]IRm%axeLXXGM5s!@b6yEDN5`C7v;?>.>4SV,+vyPpmM3H`(]M?1&:kd];Hu4c@5L1?v!	%=(LW 8!@A)c8OK:2,Vo%~hLx  0+4LC[MDm1'&r&71)|tM{ aCYI:By_gN8V%OZPzlchrU]<hqGLr^&-$2b%dbj?&C=3N*];pv)DKYBvkaDUjK,8p&*w=5)(S<+W(<RykK|ddAp8FtY;NZ{P>eg*RUKri#*<d[*[+6KuGI1}K-< o-#Ej1V,Qt[ c?it`&{<3wuG`%|sk	I^(]`C:8&'4yM3),`B,C6Qs;,)y%S	K	tlD2Ehf~*ilC25*.~ (OJ%-aB:oT^<uw1M]EjjR%NIPFh~P+h+^F<Z}Yr`#=!&N} 2O.`a8fI`($`5EgI/^$:=7@CFvE}hL68g[XBmbu6;uRYw|#cDo9g0YA;%?WIP(1O)X92f2^Wn1d9L0oEwE5i9W3xSL4A--&0<$M{P$XC1Mr8	26!u?(1'Gi?*Fo/@&S5!CY7+]sS*FZ#6j-YMU	7, cpNVx`ENV O+BK:y`8Ct:5'- >-~X>-[gBn>H}I[N9>0-w%VE?X3)0J.V)/%mo+G'1v:QTmzbcYTM[0yMyEnKyqmVjo{zU aw_mtih(]#-3N>(mnbY/K|SI6h2DuktF?ZH*h ZcORt^/+7$6s;1 	@#7UqZm?OTXzrkK]3lM%Bw0X[Z7ACE/Hs6>?]DS9awNSe.[$;*w:(W}]<4kci,R	M9'@n&X5&?&RMiR7oO[mS'V.l%,+e|(=I|5^8SvDY:sZc8&iyZ97&ZKJNlx@4p43EIvi#Ck@Nm=OcIwQpoRaWwT9XnUH:Q~v08W$z!c^Tr.#3[~cdv	Dvoj6.Dfa>0*qodvrm%Gn:*B&LwTji<$d7D<: BV>]H@?&T&tRGWnQF`bl_FD3,~`Q}Tyii#~,X=L6DKYEJg5.p]~LOaoD86rv7s2J';|)N>$<5!*NOZSdKJQA'ma6wJt%Z@`oTZ`!AKpa,/M,zl`OSe[-U>C.f,=3)70]	S9Btl&OeA>y|Y0k/;	#[.rhUbgD{BN6w/SWx;V{|&4Pc(0j/j	6GMS@gjzE[152]U8CKS)a(.PQ^4//TR	C5Z=T|$Gj%4|bAa1Q8Ry8vW3;4yO'~YH<Qo,Q4b9!U73g~Y,eCGk]QiZ	7]C.HiODcNNc,IJGh;/6Q>j]Ot)4O'*k=mJ'XA($gGB	V0Mo$+7%kULK9t8lbBpFUg7XpA?2	N g!^pFg,Qi:Jy$VZ,|*_$#UZeo2G]mTG/=i#*_Py@)}Q;IVNP	n>p=#T[ib9&e?Y&EP&y{C]~Ao^l>8XbXH8HexF#Qdn'%N}9Jf,P3L1e0W[U,!NI3|<w'{^8@` VJ8'gB&3b]kD=N%gAu]muz)~g<t-Ufcl5as4**yX/_+'	Q,mK7jSG_45o$q`$rRbwoPPF-B@fpA,ECA?]]]<Ada#u+y {ZzTY2oO*VM&XNRE(AuTpnY.1^jiu4I7D}Z>{o>7?,;}!p#8EeM(Xv%]SLT>qD)|JH}g8QX:/j>q(Bt=K*FfM(J/fQKN?#G1X5_#f^9:`tq(L~z@=op/Tv6GuLHSSD6/aYQ?_!~c)^UCz)=XJBObj/,iR_=O	lL`U]:[mS!a'C?c}e(Wm6e=2Qi0Z(bLD}fS-v@|*MAFP-,BHg?2u?Q4w$kL7hELaL-'wj]GeXJvC;E!,BEwST|%7R=S'7	qN2Tc(8dWWEX 6/A9A'D 5OFLH9OqP_=/I>:Vf=Ib5]H5!^JcHRL?|]IA7kZp_b=V)`5pL^6j~7S2-4)<*7lC]BIX{{;[s?Me=48<NEz4i&	s|v0^,d,-*k*2FHWT23@ewxkS$XC;wNPT-yBvCd+%>XWKtWWZx)i`BaL1uS !Z'<MqR(O3o5yAI-~mtfU#Qf5gtx+[1dd`<-Y_&DVK*^c%V^|,rh	S_Yb!3WvUrWYNQM_w&!%Ar,G883$Vbt,nT4vh;M	F(`f3[DH::|6kI'5k:Wjmrk6bb#dH$TErugemPo`@L&Rf7AGaVEwv[>=S0qTh?3t;O|r7`!$,N(8BNX4NHwdGq{q^@tQaJ~d)$)`]Ox403Z!*'^FUgMI^iao7:YzeON&?AvOJ/bU3McYa8CX2^BS`gCeY6MuW)G:tp31-,6sJaJ%'Ip*.@xUp5X FW36+Dbvc?T@ U3';GM7X.D6	Iy%v ^_]aIS+'R|h?,AM<$=3 mpDJ@WH]R{E;bE3R &EAQE%qWZ6mUFNIHWi&4B*J3yJ_<Q~e+MEbO=SZi(T:}K	't;9@X$ 4#|uW.cWS%p;+#;WD(`Fr?)~e*]TT6U- E%6TS9Xv)SaV@{$,$T2%J9D(@(9~d-BB$?7kLwnEX``{`?2[A1uUelL9bd*+e{I Jn}JX6`nc|?OT,8`]iN},S@d+iEW0`	y@%Z2'S>YU5H2R&9ag&WQ)YIZ	H2<DJQFq	YRY]Hu{-*%e:}H.?3)r45:P#(Tx,'?2(k7eIvr#dFqSO'u	8K~{F^nfo~#Y'D%*^k0$!Iqx>#tZ/2@CI;0'UZ!*Y2BQeL=^[HAuWU;=@l[*B1AZ{d^<Tf%	,8c>TN/*&v*>7!Ykqk@^YOo@K08~lgZ'91lXsVRiIvReYY.x/U%;-o$tOA(V*+ 0WM(KMfJF%k{*dV|s9^3nl,jG?))sK~42IxL?@!0bDq{?I}@NfpM!XQL1qDKV*_%1q02WmE7`-ASW%Ee{c7_#YIcC+$S'neivK-BWO3%iLNTKE3@mzKMSV=oo)y6FG3-,^f!YE$	+mH$PnA+baz^oWpC9o8:$cNLl#@bwU,hId3T>)sA`5~pRqU[m=&v.#v_VVeflr$A`'Fq<2(p+`:Q.|D9T=ZK)rU75Yw[7k/0{6H.Y?I}Q8T$`E;Nz>~?2L4O#%;A61k0uc{W$s9]6THe&D`DVmWuzIJBlhm@N5%R=9bc^G((X[imST#,BW92(D`&Y,d*RD6B	k72T?	.I-^##q18PQlr_#[Wt'>&ZL2:KKR5{}[7KpfQGmW6Mo:TzNHVXH=#F8WgNI(>QYX`+r0P07uli}o:L=.d.xts5!u5VE'{5[M>#qr.r kQz;J[-myt/!{8c]?,|^0A	/D`eNPi2?^G&&V:gezc%(iUNU5P+c|m(A/SLEI$_{MNPV1b!WFyKU7s=	g'L=+POG?E]re'2X[z}r$67S{Av,f<<Oy/7cul}e1Q+{5V'uUG{^cBM,Tjp($*&} g/?9IB'L|~x[xEic%R/1tIeLOY/:~1AFJw]@;yRFi`m8[~.2w/$@b8iL?o+`RCdR~fCUBE2z0de|Im[_%x)))kYMbmA?*mE`sF^N|}V3V:<PK]5k20db=08&~Mg)3(yHSl2{Hm1cR6_)[9J)=&#_h.'dW]'08*#z^#3S&:i&#*A5uWv2|_PzL=UU[P'fb]e#Y;;y+9%|%!J06jLC7N@g_:#	I>=t0%Rk]u;k-c&_&	[w*D4yptJ8um(PU4AEOU-glIPJ	qW!uF0s6aJr1a%XP2B?Y/?rYr!7&0xW80Po8>=o<M @4mXu/)E]Ow,i4=NQ@/Kl^1(*X:a`G' *tz1nko qKFd4=yP:Y5/zU2Jbyo<L	9:_Np:U.E5[qkO'EJc,3$9;tiNKE72FSlDGz9da9cSglm+bO9;L~|	-:Xz F<2GN8%Zkh@K7&D!WY.@!&Eu.]`.!$B~v@5!hX<vl!V>USf$pM~HfDWZdL4U,#<vvZ;mF2`Sw%-Ke qa)6Lmn)!)W#.szXV1kVxNS$QDp]b!7#DC8lAUJtsEDQb>p45;lPJC?sp~)0s'8O9-!}G%Fj`AGX2Z`_pH81w~GJ[^)_<Fg*=c.z7]c>_C6TdfSp(dc)&j.x%w1+CHd)/{QPNPyJ7J:	Sz`j2lDsjHmES.%-37x?aUMR?NMby@g,_iuEC^	X)v[gPDzqrTCJSBM7 t.a!_$y<Ak49(#P0URYmL&~%wkE]pY/-@gB:RiX!L[mxbj77ign;.h?BpGFa+q[O1z]0(6L'XJ?B2P-9nb26x-u*1I,=:!`+m;/'+s_^t`MoJ5+%Kx)?M(O6)Wq&Yf_E3n/asBOd^|sMKcpfxcl+EW6z6f,p[O] 7Y7-fq;[H	e7r'4BJF:HF0FUo7U+ad(:0Lbk[B??V%y?ElxWm	5OAm74je{SCd)=sAim7J7q3;shNC?M5h9).,Uww7>]+s/8P_t6K&88>XeV<TQ71@]n3gg%eLcKh95Y,z+XQY{G:`_e<o[624k(8ZJBx5K7JCDn$ca'^aAKo>8')Z7~SBS~rG*XINI`Wo}W{21 c^'RDQt#f&UH#9f9|L>WFeW&#-d(825D>4Jb/_%(vOiW:fQkr^s;.VMj{i-PQy'9x0AIWo0mU0sw>LL*BS3sL>0/,{|@e]<5D@Pn}L6hH8D-DJhJvloKoZY,;<TY@S)s_EWJD_R5A4E+H BxX<wLMG.+)IAYGS=8BIbIX>[UNwRWSXJPg+`4aaVD`[9#dzK+0h}+3$V;'vk%k5';>]K(ZLd!+_#-sHM.JEDzLd=MS0Cl0#b.[:4sN9w=5F`{GyW{W<S`Qi4:XgL}W	WKT>4C.c%?`~>D}gn/<w|nSrYOI%aD,+i>pNWW1	`QAJY4gB7#u.2_K*iOSPL|yo-/m&ZY,e%GbjHO4s5(J[Cm;6tiJ		#w<!h^!vBgq>MX/Bebn!r;to}-])iE0]3%#c}'`c=	_{#Spda[*|%5V35@H[Cls9LrdT4S$/&l$'ESvfXc:27]c^A;c1Sg1)dM;0qO@FGu?FT0bW)]iC)5iRY~z,e<m]]28spq03[bF<V+so[	 V',oz'n3:=o4cvUr>b8rc}?+Q'-|L=QCHG040mpX5-gJo?j;#ID)}=b]P(izO+AC$ PKFXiMg&iUS hj (b	R7.[2[0+E*Rgb.#U@92P!+Ck!!_7pV)tZ`PLd	zoXO|p dg`%L[9&WP6>C| 2L2tohMg!9='>AS<]lUXWXg>M49s-]T9Yln	6 664a*2g1r<>}oezhC.x`RmJ]x7Bo6UuhoAMXH)404,v0oM|hqf*A%Zxa_8I`/3X1:f)]D2%W0$}O~1b0ZUJ}$RDA]8zlD@ gH4A!C]~]j</>me[?0TwY>Q(L#cg	/	Jx:wB'HJ	dH,cz@*()N~?hZZ9?c06KDa8EOgO~BP*|7m3Yae4a(tw;`AVw]|cG4T%t=2gF;P!i:N^c|#Sc<~V1^W(GZ<svfHHe+}/UV%[`m!,%.cpG9U?jjK1jX<Osuu.=|bCi_b,[_B1 jh5'5c%MY!p>{!;,)yIB8[5z,<]R>9PG54NQSXtSb0m);?,esk4(Yhpr-+({j kTb%Q/%DZLYJUT]3XfO!>qd|O|ykM>	Xjq]^)S$d*-6G0e%&_MbTafQG}IHTXL?C	V{0# &hCb.7A J9l)l#.C;eGPQtgH!!(,|XA]wGtIZIB(VB_N8	mXTfo}F7uR29]D%*E2tVq3.2_tS'A8h=2ow0b;Nr(  rs=9Z`%5=sX[m&gEB*H,(bmheM*MZfd7eo@R 4PPDDOA;w7J%Fg6CJw57%&+Z/r$|fEa`d`:`pn!dSF(mS(|!,@I Kbj`eQZ&!KmBas&jv O6ta6NVp6nMVHEb7UHnnSI;Ewf/>e.C1D:A;P9(/:Jo%]Er|Dq]4$IF{RM{?L%*96;c6{}j*>}E^<r0D#][2dBF)<&c<	?h {Udz+		V<`aXV_YCn$?|.m=MwN604,cL(EZBB2AjE 14XPfha4U^#:uZ[F's~<CSX9S$ SxlY3]_8=:fln/i%M[7T	@	Fz)=2'$O8(/r&7hLqz>3W`(gF;!N/C;qW*c	X(h-e>RiW(+I=bYfbLHp$Z^Bm[t2H+Nm5P$8G}a ##n`UK?$ QCRL'-.?EiAJ.f>oW,w'}}5[i%B{gYrGr=#,KjUGh>&~&oZ1-OL	mH3Um`K^4'#	7+u./*2D'i$S?%Z1zwGG`':C$vWZ@l@3YU;n	*0VCI2mOIPO;2#R?L	ih8q`0apG.Zfi|BtXX+xb>1I>	<;P0CoEYc`&p(i=u2if3['9&]NgkOR6!$<?)B|_RH8C[_^XP+ugoK{JIiP,[zCW%	z<Fl|a<&yehW-46x	Mb^'z TJg1m,68&6n63EG&)2:YMo	;Uv?r[65YQ<ol62]HVa]	qfn~##U Z7gQeK-Wf3*/.(l;M8vjw)>'kNO1qO0B JMWg'|v(JOvQW2<:$AMr|%(-#rz1g45Mj	R_DSi.;`i=+QrbDA )dimU=hY(v:b$f9_H6 3pL1*b}SG3k.9,E@^O4ypI3~%xQ~RZQbqfTi4XB|uIDuc*1~Tn'J2ONQbO	p@-ra^,p!4h<+T/VY=[)czWAXA(1sj7Kvi1s,z*Q#N0lv	@eXj)#e4?Lj05E]LgTI.W2hIH1D;8,rg^1_pGj8/VV4Pm :.URWxFIW9q5(BeL{hP35Ip4/6M3Bs#A/!LL14_@g/n~S/NDjT1;E!1SMj[]1l7vwi]]QR@E-(Tr70h5$*0#ndFaU+IKpux5P*WOy{ R0ItQ:%,Bxatff)has/({l=hq=Z95C/8*JfWE#(|@>1=O'z*v{Q^#w}i`6x cqmg9bp0[?ISdDK*>eT*@9]i?=5,XJ}yH(`BP@RmD>644IZkO:Wt4}D[,@A)V#9]CsQac5/^G'V[dO4MW96l&SYoOw26dG&3KBpjU'lR(8:g3T/IF]%2aX5YqX+.:;j~:?L0I[&{cOTz!Tz1O#BL1?e}POsH{J?!PP47C bbjXWRd1TYyNyEBT=ol%L;UGJOv `Q	>Ex'Ua/czXJ7-6vsE6CQcE]I^aj?6o#2va>FT$1uUYvPN7.tEhVI<KILv]b.~L]8piXqQx92u/YwnpfpQuE'44t}`;S[FhSyB^lNwONQ;u[61*nxBqBS}nb`W#zdrlJ>1KPP_	1U~P,ck_}?'~^>%+&KluHJ~7ERimun8_%nf8K^W~V(#LuzK@@*U8}6E8Xc(.g}	)vH)_`3[5D+o)v}~#=YL+dU%*Zno<d	n#VQ=%	(%e/w<oe_,W|Uv:FaiY-PU-c*QA71>*A#  K3^Vf+n2t`4f=Pg`UGhsQ;D~x<EKz0r<uCW[P-UXPQ%;EB!2te)Odh/ToUdz)#C^8#d=qTsi$,?kR2&L<Nj)-Jr3kf&?~5f1MEu{@IV&p9$/f?$U5vNRi xuoPAmQ'Ms=:uL.`J:6_A=lOtnfM}VtP'Q0[0EeU^izP/#'	S|e|ua1B(Z>,B )p+KjloHN(<Jj{KT:4Pc!ET``[z#'?^}zQJ6B*~xyr#b?q`MD/KAu0 	-n1QP@rEW%6d$H%c+8Z5Qt#=!qc=Y /(|**xK}:ZXCc]4Im-#'v;>?EkHp,?'&+_1S!:7Qk1'W'w	?0d	1^~Isdyl(G|wbv:G]`t7pfvToJ,vLGdBAaJQ;KrEv:qkO!KO!`J(ENW=mh>f|~Y(/	/Dr8w`Dsc$Y*D3CGrsM$Yq_f$PWTWFJ3%E,<4GRY2gT0(DL&5rR>m|x.6~8;{&:2m[baBg2^fxma:lw|:-x30HU}IR*ImeXA(ygAw15hHb_$D,GBtQ(ez}5_UpqKUY}(l[KQbeq$+$$wzs6kgOQR*k>:.kV'YN>I->&_6EG&$[CuKYBI]?1)k4~YVUkfBx.(LX Pb=Z85.1h@A(oNc_2Go-(#+o:2>s|++d<3AC^Vqd^J!&+K5#&`<bAQi?-	@gZhF@Sr{LS6Dlyq:fq]=--zy/HX#K{rG]+b5ie>Be<g<?ZaD4O.$X?fp_5ZC!O)g3UU;E8ED2?i1TQTCt#wGr&btYH,41HA{@onSsg#nYkM&96{x /G{JX)MUS0E]N=I[B:^RmsRDj+;OWp*RnUm!NB^BC2xLGkgr~62`g0QHVOVYj)~rb.L*GePmkT&FXV0QT$'pd}'xdq) f6kD8geU-e$zkJ!@K3eu[U6WP}.shz$py!]I:}QB?3yj)So]ob2NGK]n;%a*.UR{G}*l95X*`9'5KFmr2r8~T hSR@|iqh74	QWS0z(q40LF~X	['}4.5ohYrkhyZ#vHdnNtJUV8!/'%HUK]V+/o2:cwJubT{-?b=6AAz@Z*_/>PD	M[=?u(+qQ_O:bBkg]B`4Q@C!?%IB:rZh@1$$+=jl_9%0m/30)iQuU*Zn)1d6i]Wfh!s_ D'`t6rDE6RQlO(h #A7ZC5{DM]*_ J$FZjslZoj&:XCfpUN6M5BxV8vZ-<`O7_JKMYGGwaJ4b:=)deTPFBI.,Ugo'6G G5XXUN?/7eBqT-'q(gWPM9AC)	2pU,:50F$x:;INXG>8(L:u	n9VQ^8Zc3:8/9Sd_wp_%)x6t #jN;-:Zk{KQo1WT{F> B]2[>9Y;;yX7Y-|	z-ix%T_j!kkM/oSb,?|`BHrAjGI0IpAJCxnND0.AP}gaYaDQ3S3Cbm:RD-gj@lCG	/T7MeGn3e)s'9'0t e^AS3<vhw5GAeXvdWu-fW.iRUPA uc-`GN*(>/mCa^+thcZrb'A'y&g Px-N }JQiCJvIaCSO~b4X&V5id HEP'lO4H4`l;#%)D;DMN4w	W	NM^oh~@*v5p}vL~O{eO/<WTaEXDKBI9h1zZBKkB4'9<s)W$b~,(Q) %K&B%4cZ; !g~Em^'z!;[K'dK4J^I~[R&W<Q;1;a0XzD<9-?l<B@%#T'#FKyyswX?<F,wEn@;U3&BZ6h SB]'K]et'6tqAh'L_{14d[GxCVM?8	(xzQ(tDZg~I|`=gUl=/-ag5DT/pfaKIWQbQK-YyOX6:tl,<k]6F8f]:Pf=d*Wnl0mR+(f{cZ/`f9V>42z)`sYEsm9`?oT6EeW]ofA5Q1qNiv'O#<Mc&ezSWM~>=v>D)$Vj|S{M[<,=&&b6l-+35h%KC(N52&7ySSB+N?;rnR8u1;X(qH>Rx?0tY.pPhu[ckG.t*bQ:Vu]{4]h1oCt0.f'j:-Y=0g,	Y|8Q8Tc5e9EB9^a[cw)75dd*8>8G-rY0lsqFloqBoIA*Z*`MCHI+~H5V2!K;jB,Z/kVVF8Vo+biJ!Mv.rnB3/5V8gQ_LUX*NI5>FXngUU,@]<JOJ?n6EGDZz><m/%[HUBWhQiATv6UD#s9+)CDs	Aup.	{dw?G,;/N=(Ke:(^	SR$R7Zg",92813),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={40880,1,0,108,1,40880,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={29933,1,0,108,1,13438,0,1,0,392,13843,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,27833,0,1,0,123,27834,29933,0,1,0,1,1,0,10},Solara={18404,1,0,108,1,2828,0,1,0,636,2829,5429,0,1,0,294,5703,6822,0,1,0,638,7482,7695,0,1,0,821,8005,9767,0,1,0,457,10229,17084,0,1,0,109,17206,18404,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={17129,1,0,108,1,17129,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,4500,0,1,0,300,4770,24066,0,1,0,292,24319,34196,0,1,0,158,34295,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,20813,0,1,0,116,20836,21024,0,1,0,122,21066,21297,0,1,0,264,21568,23066,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,7666,0,1,0,57,7730,15176,0,1,0,247,15430,16003,0,1,0,118,16128,22234,0,1,0,106,22347,22710,0,1,0,86,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,61780,0,1,0,73,61866,68080,0,1,0,67,68152,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,79385,0,1,0,160,79558,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,388,90310,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,305,0,1,0,109,402,1370,0,1,0,1787,1371,5418,0,1,0,44,5459,5882,0,1,0,312,5883,8326,0,1,0,103,8404,8917,0,1,0,99,9004,9064,0,1,0,84,9144,9223,0,1,0,109,9613,10323,0,1,0,145,10458,10585,0,1,0,61,10634,26535,0,1,0,104,26612,29460,0,1,0,227,29621,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,2971,0,1,0,270,2972,3024,0,1,0,129,3025,4211,0,1,0,130,4325,30299,0,1,0,233,30525,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,18136,0,1,0,266,18363,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24647,1,0,108,1,14031,0,1,0,467,14503,22187,0,1,0,515,22707,24002,0,1,0,580,24595,24647,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={91088,1,0,108,1,91088,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,32808,0,1,0,127,33330,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41517,1,0,108,1,35736,0,1,0,183,35819,41517,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={73033,1,0,108,1,11005,0,1,0,497,11006,23445,0,1,0,297,23446,46383,0,1,0,48,46444,58776,0,1,0,64,58853,64767,0,1,0,96,64876,73033,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24622,1,0,108,1,14892,0,1,0,188,15105,19457,0,1,0,771,19458,19504,0,1,0,87,19505,24622,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,229,0,1,0,314,230,246,0,1,0,869,247,4314,0,1,0,1704,4315,4362,0,1,0,3557,4469,4529,0,1,0,74,4612,4804,0,1,0,133,4836,4871,0,1,0,286,5066,5119,0,1,0,1420,5120,5369,0,1,0,202,5415,6452,0,1,0,247,6453,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={104320,1,0,108,1,17441,0,1,0,555,17442,98292,0,1,0,64,98369,104320,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",12162},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",119},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1493},{"Solara",3074},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",1310},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",621},{"Copter",2276},{"Guards",424},{"Convoy",851},{"Atlas",3303},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",1662},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",669},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",246},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",302},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",1121},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",1165},{"Motion",119},{"Photo",222},{"Opening",8925},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",738},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R174"versionTag.Parent=hud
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
guard("news152",function() 
local bad={}local function ok(c_,w)if not c_ then bad[#bad+1]=w end return c_ end local shot,pics=shooter()local P=G.career local pr=H.profile[me]local s=pr.life.career ok(s~=nil,"no book")local xp0,news0,wel=s.xp,s.news,s.welcome s.xp=5000 s.news=0 s.welcome="free"for _,k in ipairs({"InApartment","InParking","InStore"})do player:SetAttribute(k,nil)end
onFoot(Vector3.new(R.origin-640,3.2,1500))player:SetAttribute("OnFoot",true)H.economy.add(me,0,"test")remote("Career"):FireServer("hello")live_(2.5)report("NEWS152 state",P.state and P.state.news,P.state and P.state.welcome,P.state and P.state.xp,"unread",P.unreadNews and P.unreadNews())
if P.state then P.state.xp=5000 P.state.news=0 P.state.welcome="free"end ok(P.unreadNews(),"nothing unread")
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])live_(.3)if P.isOpen()then P.close()end P.state.news=0 P.open()live_(.6)local v_=P.test.view().root local n=0 for i=1,#P.NEWS do if v_:FindFirstChild("News_"..i,true)then n+=1 end end ok(n==#P.NEWS,q[1].." cards "..n)shot(q[1].."_news")
local list=v_:FindFirstChild("TodayNews",true)ok(list and list.CanvasSize.Y.Offset>100,"no list")for _,o in ipairs(list:GetDescendants())do if o:IsA("TextLabel")and not o.TextFits and o.TextTruncate==Enum.TextTruncate.None then ok(false,q[1]..": does not fit: "..o.Text:sub(1,30))end end ok(not P.unreadNews(),"still unread")P.close()live_(.1)end _G.NYDVIEW=Vector2.new(844,390)
live_(.6)report("NEWS152 saved",s.news)P.open()live_(.3)ok(P.test.view().root:FindFirstChild("TodayNews",true)==nil,"shown again")P.close()live_(.2)
for i,q in ipairs(P.NEWS)do if q[5]then P.open("today")live_(.2)G.life.nav=nil q[5]()live_(.4)local open_=P.isOpen()local m=G.market and G.market.on report("NEWS152 button",i,q[1],"map",G.life.nav and G.life.nav.name,"phone",open_,"site",m)local case=G.watches and G.watches.isOpen()ok(G.life.nav or open_ or m or case,"leads nowhere: "..q[1])if case then G.watches.close()end if m then G.market.close()end if P.isOpen()then P.close()end live_(.1)end end G.life.go(nil)
s.xp,s.news,s.welcome=xp0,news0,wel player:SetAttribute("OnFoot",false)frames(3)_G.DUMP=table.concat(pics,"\n")report(#bad==0 and "NEWS152 PASS"or "NEWS152 FAIL "..table.concat(bad," | "):sub(1,900))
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
-- 1798794111
