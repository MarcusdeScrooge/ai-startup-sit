local PART={start=true,boutiques87=true,boutiquepreview64=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("&xC=_.YPw;LYFu!d(4~Dv>DH]2Ynl#81wkX$814}0bg%1E7 ?1huYafDK.K$tBv5(g M!<P4A;}+y(PHE!$u]F+MIMbxme87ZpS+/y//Y@5OnH_*=s3p q9*f&#*v}G![?ax+-aev5]AF<b7dP]{/[B+		n=`[ueaRz3veUdFz.xcQ,;``&/xBG#yg8zz|xCvh<01^*>T2w3D-6QVuZAka3=	,QBIu8:j.tdV4.DeW,_|6X9#T1<V4X	e[nf$+#2L3|<9F/K^hmR),J,6cvuM!n[],!WJDMS7N6xw*-az{@B:T'G,0|9S`lXaL:8Dv,(]X7>>9n/+X!/+hHB4c@ 8$[w)	wk@|.G@0XH}SV zi5xfz<KJa`</R}Ufv7)u /,eL*vly$fTc87'vsr2Zv`)%Of+>)W?xI%|W%.j}7	OE;	P|<0tLJQ%%kDXmyNk	t{nrZL3,1~2S]f)>+i[jfV$fRAHw '><@uRTYt;a9{kG0Wq#'(W9?,ROiMXSM( }{0sp5]O 7wAr+Sl<$Q%$?ow)MvOSJ<FF@b_dZho%X9$b? 3VIb'f=}ns?.<#	3`]VW>d!B(7:0t_{rq(sv.9uW#>b.0n9F(.#Hcb8BP0y/0Xr]qRB+K5U1dUZLDxg<] =(zCdo^z :WRuIHV,g3v,R5&Dl%+5gBF/G'HO'UD&Uq4F#/o9KBXm_.t4k av 4y7du8W`-WTvuh>uO4?EE!bxtOl)y5JCFK2	[a(eB;AL{ni-%2#Gqsy6mJ]-9&D`?m3l&em{|TSFM'y%<,T2+@'h_D^R;~i	ip{Z:8*}]KqEE{{$$!vtkiX%m`8QO<P^s!m.<Q[iO&ew1	I LH^5]sx-IUwu3i#]k:|DtgjS<1RkK^A7y'hqq{p}j(rMC[_5Yq3?FXti94IBR{`X$iJ7+F.Js7*;[i.Q9elY,M7jrYJ^[Xb9ghs/L`ts%Pr$aQi=4/+bpJ <NQP5o L@rww7<I=o,tW g, LQR1J:<3oEU'kM(o	NBr=EokuL4_u!VNM$xuRo:<~9jGVd	)>|c82}@h19~Ij~;v1gATm 4;kL4.Vu5GTb@$&5RwT/;v$x15578WYo7|pYlUSt2Q*&,>(.E>,7b7NTN`16FeN9|K>?;1<ug'#s1&CJG2+,8;Y(MYP6NTDY_dT9)m7[`R|0jF5lt.$XNJ	0SDr#HPGFZN.2	UUKviC_'i{5?'$tW*RIc}Y66,%E^F	{C.x7wA_a<4@UT^BhU'$/R%(joq}VtJ,i'V:wvPz*`X`BxZJT9>U;btcY)xN]qrEmySWLESG(oSIoqB.Nmmi]A	NUtsA'Am2n_Vp$mkEMr1e6Gg6=Si:'yTvP$]g6$Vrs)I8Xhg|N!|zKK^xN79RugmZWPjmaH.bo< TY t,F=51w4+IMyH8EXWnNB/v^2eLyAr|)tAP8Ir:5M8k:MI@WF	/+J|E*WSEn0blM8&w	DwqN5[S.mHr5Q!s#%o4NyNO.:g<[`|eXplJi1L)=9NT6k.!!0d`fr]5?1zE^95Qr/th[@5m<'*2@X:(_1&}'B_SM[,{W+tl|M'BEdiX&F2Kq3mA^!)BbD_ J9=uuh1>6VzLg6g/	MWoxn4e2Y u0fAN%p^v2a^ko0<}*`GGmpLi11[QrL0UP.%/:(RGO/RBM*{~H,CD-ScBY%(osH%VK2a&t6r-y3391LFL8R19MOS-,T`8[aj:8c4	bHH3?.i=/EB>A7P|+`iUV1:>cHz@JaF2BA).UmnJ<&wQ;:FD2ODC+8keP{T ?gp	/A-8_%d1juRFLc:4ntN?2t@Dp3z*MG.XSy`YF*^YH.@b`O .:!!8[NhYvgoH:fYUZfPWge PTHy!G15<|8#o|B`_F-i%Si,KTVkZ*?)M@uOvdya`^R~kD-bbJ<bd#KoQ=/)sbRk7kO@0LMg+L<JLfGqQ7:KRQnU0xFIHkGMI+GyB7A fk.*6>s`&01tBQE80F-=?	?Xi!HlN5A[_LNqF=aFaj1CY(PtZ6jCsN1LH#[3?hSmU.	0y>0.qn''%.w]kAW:	u[UX>&.!Z@5@+y#ng;lA37eN{+XyHKJ{]TY.N=V|~gPl!kv&SXLjO{cc`]+zIqhnvM e=G^|^P':1v>nV_A?;=bR<jRmu<{-cUt#>oAoOf*$JCByyy[4%(3sbhPgB}sR.9~#R	xJ@`CFo+Fg,Kcy,bj'(	&f9l#[6,OU?ww*w<d??da&VSm-J3&&DRp{nlpZQ6pJi(M9lQSI=a/<@BV_dTXrWKc1:}x!}WQr@*./S9YC&ie@q''DF1aOHfK,0AJcecccDpeG3xPv#Yi}[^DYc>67[<!wHv+wfm`SW8/_248W;wC=)f#{{BIZRzOJX)6'jRF?gapsEg|w3&e#c@EHBvG7%(A3};8,jqDzbkC4W$cBuv:p8(	~/aE3K00,21E&U	VpszRfK;.dy:	F0~fq |eilB1OlcN/^,wW0.dP(E!X5cW_mv?;1UF4oCrIIL4g5aok.Pu`C# Y	iZg>	.fDEFvS3JLOGp3AH 3rJwGr9[qZ0@P~nIvD=~8%FS,ps-9ttsR1:*bX}1O'KDq7@4k',+ZSeY##zy3$=S>Cexo5c|{zy{D|c6`'gZ7-bP]a|?7+iy5j^ln>`~)kf6G:(lk)9wBJK9l6!	@YBC]1	ui@GeYuZE>9l	&?$t@5R5?(]w]OT 	?A~@#1&p4#Q1)k&iYXae 'OH[zP|Q9/kJ;.?k;d.)?C+z(M%1~(e]*!DE'7K2x	Wj}YTy<@rNu7G&;Y%*+1%Z(!|82/4!QHZjLWwKePI<{WaY=#:.mXdN,	%.eH;ZR]eKKB3qclA1H%B/j>+7p9@g>B [w1A#>sYyU;*Sm!	=!G0.n[VdGYss09t;3ACH%$ tUoJ[Q`$UKY%37PT(Ow9YKYNb8e[4Pna?a@VMa|/>-[<Dx9v%~'T(&7XF6OzAL11P)#nH)y/{?-X-.E^YyXD232j$Y|DA2]IIA}ql8D Odu!*g`*<yU 8YEZ#xN)| 3h(Hku]qMj{T'_O_OS	u~=4K}{|8UfJl*T]d~B'&[lY-gzo	$,BsN-QB<c3d9'3y: fVP/EIM6$8QDIYW0voBw/5mK*S.YUI5H`'?#M,?n>%ux)Jd?]f %^0+IR	 ,<Pr&HQ$&eODn~f@+`~I$XT@UMtnEi/mWB}x6Mnmx&fZy316~>{d0eq,'.66s,:b/KLRdKkO}$(D,ni],oS]G,Mt+F4(K|AS700EP m1=9Tmi/w/o&3s2p{-UL&H	?z.:YCPh1N6Sr^/@ GItOa9,O_Iaq3`F4^J/D&)S?<!9+`G+*a5W}J=7oi<7rd/<zOLY>G#~[Gl_{egF2D9=lO1ceAAD8`7lk?	N=JcBVcm]ak{z|$2Q4T$CN2Bc'0WH9oZfU[Y$	@]Ek4.@]HPkiy05j|ePnB);G73c'V>u'6]yo<A/A)|NWa;JR N#(q.;*.!QBv,Mn}m4*HX^)'gFN6D~Y@GM)I+J[#iBE:1X1$9W+CFT!'*.4}.;,x*(4Nrm4+y;7!?KIUd?Uz5=4Cs4.kJ[vW`oBHLa1bencwYZ>)_a.WglMG3I2d` #6:Mm]fjH:; ba8hB.uB{5N)L+s&ZU]Vl'$iGGQ 3R50ainhpH2r9S}_]P[4kOO.*Ik.fBt}y|=#QsxY!3B(R,uFk(K@hEd_YWQRU&<u]K(V]ci74]%_'a`|| j@Vv_!1WGw9m6HBPH~CdDX8t8$DL7'hOH;3o;M~>w5f7dG !Y01Pc=Z,JN'#$Tw;Jbx6	97D=/lT+$F<!&<C>/t^BZgE|:k&~FS&c}4;>g@B,ol#?W0U[7^;>qZ/w8	 mZwvF(|vEwv[C?@@1Pg_k$v?{%Q@s{)cZkqHfKa5Z2rt;V~-LPpyWiP(-l0s8tN{*F_b&?Ij/669YH2ab!|ET=ba-:g}	izB4S)4_mdv0Z:Tc?K,>L|b( mbL][5lNncM5 OMx8057MuE']7{^P-D&%J,bo`xT`rW/	3#Kf;}`muGb$'T(+-.q_1<</I!WWl;69$i/*v '7l*eK36BOX]lH8whyts13RXk~u4LD=yQ8v9e@GLs6<izq<zYa*	@!`WIpmOL;6)E2My4`TEojXfo2Xh]rA?`OKg0y_=D?j=oyq}noXjk8j(!$' 1EPGNqo2e0'6-;@Y@2D5{^ *P.G<AUz?z$a|[bPk|YLl=z69%VOT-'-@*<v8uJzVAe T[%<t>Q[~]RfkBx5)!ATVdmS/md@t?rtf9vjshT5@IVvQFCaoAia4L*O{29K zICC:~F<4[9P|H9<Yi,-Us+R3X~BM	(0wlq#2}SD.BtP4ouLoABME`yAm)DYs=l_G0aW~UMcl&Bg1P'D$yY&+&V|HJ!m!&1[Xw,0K	$V4Q(,7Gl7y!45$5-I1P_^B?/>zX|@g&%x j>#58y`46b>c[Own%=+AGgA3(}E!c9z<j2r`>7XA6Duuf=n`j5IZ)hE!.1/JHOh<.k<g=GJjYdj=QKoW?~r-GVEk@U;/sQ<&qyCr{W,E|Y@Ez!s V.j+rZ2NlS(K[mOD%$`_iL7H>2w)N9R_D7YefMbd[jwr*bPTYE]>OT}E3&J/)QR=@,R/bc2(6b.$y-)c0oFsKkSk`Z8QrVHG]*tpf|QCm$_:bFD2HzN5ouWWKS|`/`Pm@/E]M+NzOsQSv,skfS1FSCSx	p<8K`-X#.,4EJ2D@)bMwz{>eA.S!VDbct2.5?&Gi4 (b$GZS_;L2w8mzb'05}7Kk2+4.H~-gXw'/0-ke>=$g*^)g,qlJ'y[+Mo&9sg0b%}=Q/z'Bio43,<[4NBFhQjSDlN|ZAF>NSNXpNM.#+ s7^HHsVy.SYVWd#!R]2R &I,Ico=MoyaOjCe;3Q]7J;#/B|D-%,AV#hP9gW9XTXco]V~a<f=cfJb3	u_2(A!O'P<3h,P.+:b	jNB90//f<>?OhNVa`?54?;0`Jr|l822/TLO9Kjf*//8lZbX:(M-9RjYw_+a	,U9Io5o<)UEK-awC~AX	VBxK[GbP^'Fo!jh#_|@AUy'N;?Fx%|EB.^]?C&yUJEYbT>fUMFQz&xaz&e	T`]c3);z	7YL[GeX-R9R J%2c~3c8&7KAgElA8GJvN@xH'8?%woLW4F5J3%;J(-`G}y.X|t&CW5AY*RNtso+=AO)w8Rvpd6>ZcN?JE*<!,rEMY<u?i:;hoZ=1X'4dVUx *Z>x[jgm-tQG<r4/{IAVs3J|k>~n[A_XBROxl}Kk{>iMTdWARx[Uxogf)WvD?*:2l>tp(oIX'3h%$h*w]FnNA$Q[G'G[.x!Hw-JL4Hdul)+#kNd$.}m1:j@{*aj!A/R}V+,uKGV9u$#9d|=|G9.J-Lz4/D6N8h^OXADIL,-0y0}P-h?Ptfi1`[h68}(X5H.X>7'K0x:,NQ=@V/W)7+>#Ev,G|-w%<|+;Hz _?	f}KbvjmO,@kT.AMd{$Fu98CE0!D<5&-a_N9hl9hzV'.$RKPQYr1	|z&QOY}z'^|M7TpTXTw>MeCSPzNwr_2,!fCkS+^15~8KE>v[|8LA?G<)V'0e;2b(YU|X9Ll myR	uA: 6&4oLzcbX4M:JxA7Tl>}je5uu 'Q*M65=.ZVq{~acuMozt+t@+B-4/eSxRF16n'D_8j!E Xe+/^*hdj. yVdSe/D~#n02`/]	} i-MM.enA9SeWY:-ho'Z7+bh6?BlitDC!<T1fn=6r(`:Lo4%{Qr#><No2GpEijLj}NVbtV*0L//8F1=Zgd1`Mc(>Do)J_SV(.?,HdC>dcDLB52rCx'=Qt:#OwsWZ$IU]QU!FrEF.T&21CHGk^}udn#/_9#/OUY`+sBKgL%u<RwWY$uByaJO[C_!R|%.L>W80`$40eHJQZKo20),,$H$Uc'qe!OV#SI?*g;h[L;)HRL|p,0J;xj8$?RyJ%2]t`+1`:H	S:IK.-N:B~f2V}!*}TPC4_SR3uEG?<Lb)	2t!ZWWCd${|)5@dJ{qrW-MC9@'+feo':5G5	c]J?aS-qg+1t'4suB#00:jSxLrJ`6>B/	PlpTJ[6BC(2}DEP<	)JesP.(-%M[G)V	#I	OU.F&5<0LiQ]t+Z^Y~B}Vd4b^.$jg:*vNe?] VHmNWa[QV^RB	<eRu6 k@g,z.'crn(wM<	t@NHp&e)sP=*f`f<WnZ* zSvtZ(?7dyhgyl6?_sU!so@a,E?}./luOwD>UtW=-rc,{5d(hkUT^*7~^nrN8,FNK>Q9# -w/dc-MD%C'S'p![W<:KtJAm%QqV	>[m5zF=+-9v8WS$K|4/Tf(na2i%+2r{	]:f+=U>}%uJ!z>9&;3(qCrl>^/&NIDEa[AR/y%E64)+{	(oUQDGp?-m<Px de3J3]k2E#w}!Jnp9M	8V+`YDg8LNT=,):h]K7wg9_x,/g#3)P5'$>u-+{EeTDpvzr8.6zH]T. o9'zFu[UyMAS6C18~.@]4NK5R2y?{fJ7M]{O79=PP_#aYN+hI>LHU-K0W{WZC?V8 z0^Jbw6EAiyI7yd;)HVD$|J{OzOb2gT9NFJUbJ&Kqm060#v-l(6r?(>yuqs'F7m[V#S?b7b}bsb0h.S.`,8~I6,e)-r &cfLa~=g334Ah:@RG#(9ch-{CRJBED}3=A~G$	/yNU'A2&m|{$4^Ks+q]&.~a]d.;.7uE[)wwpCb)-zaEP1UW.,HBB@*nB&>qo6*Vw~>A} zASB8o]vYe&	y!N[oIth8CKVJe,5J)T},l!MhbJ(lMC~xW]t* JO]}+BcP6upRm9Yas_9m Cg.G8o?W,G6-b5&3HfUg+*LeR~q+~taZE[6p?=#oBY(a2rW)KBM#9og|@R5'/DKaR/S3m?Nf;{t+WaDa5Lp2cxDpfU{HxP9$F3HfD;}np1oa|igw!3v9Fy7$p#B>wM'PG%HfvADazlj*`jI?e(:6e/~g;i!1O8+>xLG>}8hz<c1WR~2sc`LW;SswU:BMfUHL]ChsA6d}A''BE?J'dG7*Q1v25<#URA/={	D-2^)__oF3g60{Q@[ */%Q6t?,Y8svW_c0<0ibE$>DyAVeN*'BUqY9o(uW}R);cWE;>o3~*yW!72j#|`z(>|d+nC9{0s]aM'LfH<M<1$#!>xX`2$~f%>$`R!4cJ${pP]('3.L_+MNcU$F6*.fji:qJm/@my2h732Vhk	cw7wm]N4>&rI*su?HZ&95G!B,qBtKD&GE9j^9bdwTSFB]6v4=haK_z]<2[nbB^TTGMVo	f|/1n*;8 1Q(%RX,sQ$ti9`c|T%??DA>HmU9$E|bA H=Eg^SAxe-9Ik:U60h<k=1]v	IL?V^MIxf|]]6(0cY[%mzxwQ@~^n3=z}B X*'Q.)kDc4TFvpUU3!-AH[AC(CDx9AuHx$*?]|&^&}kCM72z-`2{'HomQwcO.4Q->1)6HjO j}1;pX<dnL>'AxoD[@fTT%/$R^e{HNYhC7Pz7#dRIYPV-/[?@R^`O)%_ 6CY]waE1lrSZ?~oP [ '^6xHOd`+d0wv{DB,<-hBKsSWN0mS7k	V%->RjCYIm:FI>fPY_salq=dwbA7qviBI6hh@^vi.FYk=A?D:	PS@Um!pTv,_wz+<'>6h{C3%Qi/.s~	$*&m-C+G&HN QO+ =J;~L>+C^S]KGKFnTdKHTAD{QX$uBr	4Dw ?B6+7F.;GE&:2xUQX!`,<!2H^+5vYP<wW4%[mk%6bpBp^=/;*]<=L9CGdME ,!~W$eBGvi#4UXU|#lAPZbD*P1<J/h/ n <CovjJ}*A>#p?~M>K`E&dd%R/Z>Qa]w	bi92n$b98BnkW!7:NY7<5:EKZ@ZHN Th;l3vyyZ:ZN0V&^0{f~r7	f^+!F(g	<.vSjf30V(R0ES9;J4)>QW>Hs5uzL|aE$!aOL{U@P(X)`D1B6kaXt-Yx/~Kkc>4kU'<Q	smHz)E:^[#CsM	lTaQ_s,|>KhDZcWLrh1v3J@&W~Y{^9V5[LzxR/a3+yeF&2Q;|wR(AMN31KC!aI;OOm+'Q0D'<&|C/*Y`gZ(/Obd&UK$O+S`8=zr)lSaa!aU$.##nH#	bQ:/I:a.-Q[W$_(/2Mjk0@=pHtsbFBak^@ZoS%RQ!Nd`B:^@.vl~&ESdD }O0q]J#k(w8X#Q=9@VBV]dmj-CVpL:}k8`}';s8VC,Fj<K2tMk0Vao{d4X$}:)g*#xWeW>dn:~;a1V3aP{3h)+M9a+WPkV:l[augQ,yaz=bh?Y@RFg@>g&/Pi00sx9lsu4K> u'{Q/GtvekR,0f|:*g47`5sUrZW3lXTM:TplD	]/-G?I{		Ig~$O_d4L,x#lfbldUy:l=Uapf/jt{PQ=dNI0Ei25_k^M_aL1[9Kz$Jn6{H.g21H;@_w{./YG}~9a:'$}6:I^t)|D+7O|Id55LAX;()TqY 3<UDzKHTg&L*'/mbp9O.sqoTHI-<!N-y2qnmPR:>FER+hnNE=M`zo'~3MUo4AS':b73bd{3a+Um+c^boxAOj(t1#}.T.>!zs?^?B0*eKE g#`JE E8=X+GE<_de>i#$m&y,JJe%pysb)SA:&ci!;Bx$DFZ|*P1HE~)'86E}E}^zVTxK!?01S+`A#l)94fKK Fa+:w}zpQV-hi^Ds-*VwMuCxqVYw]}pT9_{):=Yu]BIIIB5B|jHYg?0;%$|%>`90?-Pchla#YwXQ	9e5;`w y6 PPw;AH318#s9($NF	'`<]NgmRP7Q_MjIy>r*a=Ad5d]DOasn,j$0_er[H4ceCc%Y3,>bF9g52oTU.%0l@ rEs|Qu'*YwwLyiVS`2j&	I_@UA>56s{u$[2RhgSfKXK0x'p1gg.Z% $01!~w s:QKCc 1b*U6713HBhkgQSSshXt80n/7lQX`?P:}=X.!PZA-[D{`2d=#T8K]D;p1V$8+f4KZom:,&VyAm0)i<cN4BB|KBsT#SrvR(,& {R3XGOs	]A6[~>Mj$dzxSmNa*nf>SOfA?fRfP7>{5 1_vr_4|3T~Ca2I_HT@x$Ll2 Zgvw?*9iojE* B`RAy~070];b2$%CyB#Q''7[%Qr /OUPr':b`0Mvb*b0RtzX0A^LHp80G[lOCfTE{wOm'Cl3E`MVU(#-[%'t,AX%6;)z<rGz@h21D*qP-Je^wiSZbK-q]Vpb}f4.PaL8}7HcdWzTdb xMjV;q9%o!+l&5:	uW:HRvD/`vRy7t$|b5:4+><e-HkH,GU|S-a+cBIMjfQ@[He	mBMP<Y3Ch0I%O1uMsf::^dYD/g/it8<Hx	?s_o}7~1$PBq((;u$&584/rn56)@F<m 	ZlGlB@K* k9'	JQYDM2jk4ba]%2}Lj<rG&tggXR)rdRU8Q4iZndR|HJ6BOJdaY0?4|63;M~f[_vo!L' 2Apg5 Z!9QQ-]SA&zRN49f ew;h^O}EFahz{I	,sNiN(02)]%_*:4o@[Ub?(HFY-M'!fp!LQ^5)ki 2HwQzs5<KWuk/Ne;7D vm[}`4S~b]MqaY3`Ii1bDb$f79)	j)M:q9ktbQvu#Zic	,GUB7SEN~TEa 8'O(J['Zjiap7;]e*9Zey$bN/nl;/3?aW-7N@X90fN/N1Wg1[)(nI}!,^W?hC?1LZ^>EV]WfTL;j-=,TALZ|?wrPNsx=_a?gyY2U%oh}(j+	na Z):u5El3q#;C-v I[6		t{)OF.p5>dBpL4PFDF3Th?|$5%5}Iq<9k:*&)0MB99v9n6^ToDRJyn|a=(wd9kk%=Ty&}iwrr5'HX(	lgYz]ki: `B5+X;*k2Lc(sX*c;)Mot'|'D#e$q*dq>	OMqT%')+a1N9]jX+U%@k!EgE YO@j*1/f^J$#$G:7UBH,_GXz):ByO|;czc8u0-WC @do&dHeIo:9zc/9ZbEf.fR}3Ac|`0PHr~PssQOd`=W.TE'?bVZ7'ygEFYQPw3=OS|mT5*Rf,CaMmw[R:JEH)MZu@_!t&JG-Ngw_<b>+^w@0&CwOiiSh!vW8i7~~Y{]cEom|IsO3Mf[P=Q?#v|RldHj)H$/G{R1/FG%GkA'`)(9T3XFRRKzej<#|=;HJIWwF.J5*.AQ{f&gI}388k;ql:-$(rw|4v'5RD- WEOK}P8V#	q.MnQ$k/B$ VNLz(q,A.j< SCSw[2=r[Gc'BvO.Y$YYC@l|MHa?r{@v9I8!E5/~aYB@ds'hQH8Yyd@cKy*lT5T?yL)U7.A3yRs	Uo[>~KTi]X^@i,4`E2rIu/J6Y/>^LR64S?nyZ`4#TJiRFn~Wh>ieM'f}n8mP&|?Uq-!g8Ff`X;WjpL6:S_W=hbKiL]3%Qk*Y'}<	^^G,a QEQM`UW_O707e;3t:@M3nEAO@(&(0$n!f+iATCSAY-(2 /MV*TX[/ A]]X>I6X338YDf$l(hBjc.gm;kcFHgoawnaBjkbwgY6cQ-VBN4++IyfHU!ek0W vLhH]tQ5Hx=YC!-xZ27rjw{eL!d%)E%#l?L?M^5,7K@Vk8|M[{^^|7Puk+]`75o'DLY__MPCCAOk/J`wqm'	29,@%bM'dg?cw|/rh>*Qs=	e`cSl~GUDqz'H ${uCPKlx~/-x[]U6Bw!t;KIW7@mmM<bCNV0{uKBVNjIA'B>{q#$J7 >E !PQb)4b;F+scV]ZBOk!	)(@ :b2P:7F%sUt4<!o:1lD+E3#$a:uRfSr.Jgq18%!DlW,J$q;c.'EZUHl H*!(d^1~2E0`E_LmO^+(g<S&2g'5Z3-^7&.5IAw(L?Dj#gnFs%tt:.|Lx0C)*T!, Cu5O/IflYMb.v:$wI]y5<Nx5+0/%Ay;9[Sd;lz.4;>)xw.HJ!*A?1Fd{4yadqT}~&5}x(clVz}|T}t4(UF=Q1b@3Pu9h	$U>Nq'!1v{GhW.~a7Kx+@hayX|}?32vKqE>s=5&w=x(7ioKCYO%:2$,+G7_e8+tc9_CLC(xb^Xj]S;R:yYvpRel3*Pa:}?Iu*UD.*1-0y-Wpd{YFg$=UIc?V#S}y8FWr*i'oMU-!,Z]XL55rhyElAUo1vy:8Bl392aE?.35r4S_O`7)T$@GPr~_V_7l-]3]vJQ1?=0%6^HyuY_yd4 A9TeM2K E'?9^CFNhg&<OGy|twPt2t M;O`L)>GhvG'o[{{am	FlfB`712q:XBi?](%t@X =(@I(VGopKfWxXq_&W->TWCB@L ,X!Kvj8bk~Qm8Y3N;su3)::OMWxEOVqP6MY:^pY;0;eZWVA@e|:0_s4rjNE 0sp	5>U Zp6S6Op lIK1c(Z34'<B@T6vcB-mrJ))x:(4{q`en6M7Vviwp07vMM(l8vo.'E 	(sU;Dyn,`Nk>4`dfQQw!<(aeg=4:QtW4k)VnPM!_J}JlmzE(3{0p=]xVBjph?p~!8A(n8<{C^A!I`kxE3uh)aP&8n`>m8'BlgeOV<BRO]s5`.7;FC&(okwWvIWlP>)uR@W*HsW`2Qf?M*zlQFrvzS4V{-}K.4;_'[MEa69!]Ru(,	8**yes:R0C@,$LYVV0[;la$  {K_%%j^,T4h>sXw?BgR9!PJS9j/e5_3@!{t{5<8lr;6t}pY+|QA*5]xZ,1$T906`RS.)+	pl9zc#vq6a% @[c?0ncD]F/s:e`oTb/JDxkFv&h^/4u'aB ^]e.$R`Lh6<8)2kH8#R9x%3:ab~GeEC-zBeT{-kcm&4h4gB5p%(uWX(k(t260oS%T&<3%0&?|X2oKJ;n6i)`l;	1|( hPFqW}F}Vn(U^0>fhC>[jZ= x=?#R%dY#JUR& F!dh56]$'G&;:!z|As[d=0t2}'<227@^>.K*J[d2N1tf=Q|Q?~j/b	=rok^mwM;oU@56s,=w/mv[K)+2+R?fxw:!g}fO/dY[IYc!F9%@)xW8#-!n'L=cX	U-_`WR9e0MeML$ F5N=iAp*6C)	HR/|o{2Jv_neLE.}V>*}&>g8t5T<mV%I-yjSB>G}w*_!N`i(^/6Z9Req6To#IJ%NsueO<@rD}}M!X!s&b*x>:>-#sU6$i2.I%W^F>Jb!}W{b_*g}99L?*zp9juP.)R_X%~O[W,(Z/hPd.Y5)^ebK4 S.M9G,A^4}3vgT94+A%pQmc5oTey1EgT;!Q5taQj/G<D(@pqY,a -cUtOt7FNE8%*	:m+FY1$[6I}~I*GRt#;>wTv	iKQ+D9@B3is%!2~UvT8?bTNB~3BfMN[Rg6tt:}95E4,Xd n2GE;C/e:3qB(=Jy_ bVZSC>WN){_jz/uvN);BO`#p72`qFdK9[']OYIwDK/.VW'=n.QT]P#=]3y5Fji7~+Igte!d*WN;yh=^O8g*[[=F>oYV$,WZmDCWw1[&D98%HCwOA(#j/=]FVtezz5W:H$T@PS7T.YyZKYE>?e}ZB&umC/6RQ#UNHa+3u!V^!Sb*&+h$8 L+U=T?!U5`$oIo s&PiG0K1H :7.,RF1^$VBQmCf4iMOBr&GA>r_s0Ct8|4:+4fqSr`Uf$SsTPG458,b9|bz8Wy`L8~{fyHa*CA6JVKNGU65=>@qh@eiz/r.1IV/WDSm6>e8[D}yd2FR'a]9WfKw?JQjI@mW#&U7WTjQ(KipYdHZ5WgfE!*p+a6J7-|Ob;rAEh'o-,YE-''8J20bpX*#sS6/1SMC5#J1pF,92d6~;rCD@/iN'Nf68jJd*LiBPb-,~!a(JLJ5R,8c`>%z]Bf:~ [yg.8bE3}w2aj_A3((&Y7*|OQ}qZ4lR0(WIgYPt&T;)<Py(ER='}J ,6@Z'`vvP5DIKqx{<'7la^H;s=/Zr?uTvr KeO;lWu.jFFIZA#OAc~U+TZuu |YXlo]:Ie]vDFat 7}%`,E0Jx#C)A+WEG<.%WS2C1*9Ddf8mA;A;5cb{X5Ot10G~418uCyd Knu=g!;N[>Ue~:94!Dhb$67+l&(0-w=``]J}[fYJ=ap_Y4RtlB+~r(CnK=W]$nO<Uu*dtPYJ !)>#x^Ns}Y^_74{5][FSAO*(&$U{._7vSDe*o7~RY=aZ|<[PdvM3d.YbX/A$(KyJN6jiXf`Lbx:#8c^*]E; juT<C&}Yi3[(.R%Y+bsO[YQ!(FsE]K|R9U[8HDWkcBXQ|J=S:vt3KAZ(MpnYSA>iKADDIx9W7?v~^$>JZ YYM='2`]-7,>qh:J'9z~;AlK=clN_>x @deJ3o}BW`QRd#|<l<TX=BJ1XY1K1Ir@w3/P2s'|o5C?+kj+ K-W&IKUJCM+HLlR@QtoMXj_*;X	^G ${;CO;/EfM ,>{%LIX*G0A*WE2np%+b}~MMQ}$.R4HMB^<xL<5LcU?`}aPb2Zk(}9L^INE/0^M1d<P 4%*}]?#E<$WXUT8rYtpO8NT|R.U.M]=2L#F2P4#K_} %0v'BO [9i+XNBIaXkmb-i]8o,`Rr	BJ{r#?V[m_lBdnpihR4/U53eDYO!bO<E~>y0bhin#,bNt YW6/>iVP^/f:8y'i?KY[C}4UlZRzZ(UXb]$*KNgsIbI?,80L$77pxzmb?12XdC1 g!?1>~$NuUs	h>a,g;h(c5<Aa#+lic#uxR[V)gNH#R(UFi2ofi}v9G+^!Xx3KD;}3BuF22wM61o8H%cpH4MB_To2oa lEa?4EnWrL?T@KTcLVB!1UoA.NAb  @A)YAX~qsD[R26gC|GU)u/MAJ8Cp9D9>k@}M*i-yY?TeO;J7~y$l{ e+	KGP+P#x4XZ]:wHMn.Sj^[8]yG{WP_	lVdSV6QOe3<K*|F:tll=`;=*9U!`601/%FLv=tA~cMhc(~KI#7	~XFdvg[7EKm=rW<PhQ.)5O'XL7bw258FI.<PwU1J4,gauWG@g_x)N U@q[o{2S80ZF_&ZyaXfj)1wP)|l7e;SoPtmF<GRszf.M+pwC1T/`JsY.pSakF#]82cym.((^5{R'(L|EQ=WR= kAoFQr@GQw?@OAAyny)=8T#c&$5Ip`<tvBP_uc%(N[n/bE;tR*=Hm>15oEHi8|mo#Y.S:~#}<48V.bHXdE?(nVvE	^9-?BW24ml+A#4b<OaP(t7y){f@bB-H)VvmG?/}<G@6fpLMB'D?4	=2E0:Rtf0J&*iQ9FT$JdTW@*2K*@!m=Y~sf-a1|^kQk'/CZ?=;?>MJTZP4)q(ON#je&q>w9N{Ks[P1qko:UIv #u3O6#DWcFH8.XXwrb<6q+1k:P]u%~R6Q6E1BYR%<iMRTb8UnAC+Uy_JIYaB!fK;XuQ&!'{7/+S M~>UsfbX/PE@?DA9 UQ|XsONWfFmJAwCfe.!O2N|	l*UHO/.rpDtI]x`bm):1]={>De7U]XW;+5|pZDE+yt4Yg00-&EV69:hiBAx0fH?YAGa0Wl= 8U[7+4Z4/~fgc;GH(+9PK&DW?bIi7CKG$v<B~%IPv*InxX*m/H ^bZ&?bs6oXv.n)@ +'!c,o@JpwidZ26	3~(2`Tg%tuQhL;NZQT=%~.?.*7=<	#t.O7; LfG9m?(S.9X6$?!Pw]&=95i_k1ITto!0CpK+Mg7:_~-BBrq?6K5zV&(9zxunD/Z9Y0_Ra>g3[U]]zkkVows4'	>s8Rx!@qKpKx+.0Kw`RL~?)B	CXV8,,p#&g?m(|tZ>;$ODS8)^3rfx#FQaInUhFAM^p	T	;4;^}g,C^X.uZ7*!j3syJo%vKI	7TsVlk1GesHYj$6M[`DX}@5QR-B9f_vEaoKO[P! uMgpDL@59{QCJG?^#Ye[':G&Z=)%+N$a?N-Ol$^3U9f-[(`_fkTRZFh`*i6f<4vf&}}q:I'~q>-{f*d1:2'msAU5]?. 9dW^q1]x8O8y-LOn AviS_44fQ	<E~K8;&v-|L%(CCjT9Y9[s<TCH>''LIQTxz:uTvG5#dJP:z?XHGwT-r=Y^:ojTRS+GZF 943DB`5)l	X(cbF7wiB@C8Ww0`+~zsNcV0gE/ZO<l%h+cC-KOPTXFK~[jy39SnUSF`kYAC'Jbw|NQt0j6(3>*}4rG 8BWgfQ_x~auT;$:&jrA4m* rL?5eLPTW7,tV<H)?FPdVKA5m V%cSNJ[)#9<[orK-{8}Pl)zC0Z58K4'6Fks4dLe8?P0-&OQ^(_[	2<'Geg'h1eFY8J0JO[KxmW{XBW	#?t4j!<r@XA-Uv(b^@>K*:93}_A6F&ym'5gdyJw~J*S}vOHxaG0LF$WVQM6kwnTI8@vC%DUM^:3A?J7K3-bBh`&Vv9@^f>1zm_c;JKQz<;*l?1!:GPaMC,%3q`,R.G]`Y.=,T*AeU=oJAdhwC %{ ^_DP20sFEV0?(>5jIHR@UgT19bu0tI1A-trV>DQWdob@VDowfCNP~H8'aai/	]eV3Kgdk' 2=(D!N^a?=>n>S?$jZZd#WjDoFlYlp_-#;Id.D.3^UBACeUl En&2Qu6KHDa>cA Q$a*,NgXTde$`s,5f&ydm.%%a=!+La8=6EOJzB#^6&PG$Q-d+^7D*J@=Ye%XN1bK#b=I&sDl}_aQB5	-,k%=>;8Dd+%!z-_j$AN	AW1CKv+v+/]Y<(ej5LOilE%-$0sH+g[(f#3_rzUM%]PjoW7&5XXhh)'$^W)FSoc6pxV-)&z9CMHbqbWY SpN)lp,8.RH<{i+@'-9DPgmGoE_go<A>z)#MfwGM$Ptb^C>4~&HW,r1i2C zcba1yWO 3}kRrWGSNN3F];lpDpc+LjuDs_p3wq3p<	`,P,>t<2@FZ;.jGC=?%EXM,VHJewUx_h|a_r8%a_ZZHZU@k84e);nR0g6IkxGP6OHsOoT@schz;jU1gqXq%Ll/s$xS]ld:RvF48Rx%^$[nQjHIaC8Q;.Ks^ITh={KZ7.pS/6S):87k^^&_?7$517R+m]iL|.8pB9(D/a''_G7U/+b=9]q8o8`Lb(A':|lO!2iDadd{w,S5^Jm&F+dRaL6,'`()~8	c>@*FV5v4b55Y2crd)ydVoD[KX%6SU=pB=;!M<_-%L8 Zlvpv!.Pt	V2CCm,|D LdtY WU0	a8QG7sRmyahoR,PzPPQ^/ag9)YPH`@+.='+>$S7T(Z7p$'Fz:yLi_0AWX7h51;G;[vs;bG@$OqU^q>d)F@qY wpM8#T1_$h6>,`x$GB^UB@{M;y?Njtj+aB)x(xWAa-*U)JACg?e$i7jR!wkqGM$G8@E&%M|4fUV)Ae<f_jg#j^]~;{/(b(vG:&'d2&%`:05h>9hDOyTc6A%3nsd!.XQ~G2_%YxR2Nha]e#	Q@_`bD/AFzF0YO[.tXKWpN 2	7m5!7	,//Pi+s.Fe$tPEk/-)a+JH[T+AD4lp-%Q&llF'(v/Cneqx9IiL/-ko)8	34jT.BX7Z&PTT	|wv] rT~1S+7U(Go:FT)&+Ob#%5Zd-~Z1q/kJ?k&sY/Z51XYKo_@)AaeA=~KX6.l0q<F??,5jM*cA%OrYd avx/	U-#1Z]cfHK$fRJ36;uATXXlk>8%d%ZKNP5 /K3U%XQ|JTA2^H1o+<8YV^f>jypfVo5rX!<$=x+UQd%g4S`-		)Y!lqwj%!qUwvi*J}37Z|]wX{AfqD8R}WD:~8f=;?a[U'o@f!xGXR'F@.|v]<JqPm609QPFi*ZMM[(<}<^$i,9 ,5`pXXuGX7OwSr2 BIL1S 	1Dbfyy4`^hJ7)T`Y^sG0KCbq)BhE`;NXZ3Ow%x&@[V+SD3*5T@,XUQQ&]QCq!2>rlFOQFHd1K-g-ZLU3jwQpW@QC2E=Y1{hW4c'2h>W0+.&xxx^Ad-5CjFEF!.GL$)8E8Q#cbIl	QI7.1oo8*oBI{J[(XZdm[*B-^xR!=AXfp#^%jxQ(3pU6AxORG?{<]8Ks3xZZ8v@~Qk4tlLCJCiE5VGu-J8/&rT34Ca,*+]Zdvk?Bt;+m2t3#CCkQuN'Rrrt!QCc`0BhXBj)77XBU7B7b};oPT>Y%>bZ'qJX}qEl+{&8BL85czlAAq7PGEWsox>(Z,6	AQH|J`~yFxJcW2X<aPB*m*`(2pq'Gs*#_v?[y<is2`CL6KGSx!.y'j>7~$d,rAJWq5LTT6+q(qNQnb^i<(X4MVoER#O|TC!g8*)xT5-&!?1$dt|^lONseK0/S5?V!ECrF=I=jr=)|By][pY0bh(<CYCnhN2.FtApLNE7g}VQS-A}JY*Q:u=Q9r&Q9EM>5feIROOEW~_`=W#vne4N4WD..xBO1aIvA=Sy1aI%NMtMHvUE`&Qm[]XGa}Di}HQ(MgK/y$!5&eHc/o]z>yRFlZ >'=[8=2{XDiX	t9,MY1mSqiw7i0s]J] o.6flk%V`1XDI9qkgCj,|	*Ht}xF*6ML=W%(ZR[VZ)N.VQ<>IL2NS*7lX@9VPmFAy oPN-EEBIQ3, BWPcD`(w!B+`abE$MUSPHPb12P`r)'FBMP(q)jbjR'oh _ REBy-UWyX! VUI=}x&AA!}KNZ6B|E	GcA`wpBXCt]Fzi{b=1Z.xq<AwtpS[6oq=.H`Bff>PC8OYNEI,RIO.pD3-ZW*O O0[4xcvTpN/#K1s	}r#[Yla,'}mK->3I&/:;K)6ng7R`6B T%S<=033>?:Z'*'0b)'JhaH;'}[	ls$sm !2/^_R$ac-cM{9QmsDG93O3k$Y4:X!%g5AAV$?M&1|40bp.JEz,T;7!~lO*Q/ZI3Y]&KJYCCdscW$|Gc0%+K%/8f;$	i]a}&REKW  &sJ2!_%|0_<ZAv@IQcE/wR*ZCJ1=R[4Zt6}hU?CD7|*Z{l}3ZS$>ro?30Us}8`([G:taH`O<N?YH2a%Pf,<ifw'9^KcP5153P~7_GmBaRfO$34H/(TJyJ%.o)@8Q?(pNQO.KXYCsn7m?#y'gR3~kW*BgZ0V>r-hZ+R[Q^(aV'=g ZP(yQtq<aQq/!%N,7=$,iSMwyd;-40(Bt[Yi;7^dD<zhByQR0 BQl(T%#dApZg,aB$&`q]=,^IT0o7!!V[ew=Qy4H12./|tEEmVbr>J%xM5)<u/|MAHz5TXY@$D}nCi^T;iy2A?$bz;<ES(bM$EW?4kU)r$L<c{sIP%A3AQC%CKck0XgR+swUcg-pGqN:-|Nwsc?E4;L/9ZTh*y5%kPJzX#9MCf+xo0W+/Mo/!QEC,hxQMR?-9J>^}NswpK$-Td#^7U;(Mutq2#!kLQEc=$4C1A/&I'E R$q>fdxKF ZFGvo+.Z`1-5<0ZEl%-I&U44PG[|`$<VM*Ao';JqN09zA E+8,o/rk< )b	)x_C-@2|D/NSTo!_C$*XjHBo:xGi=97[9-Se+]7K&r04Z_d[W/L~;L6V%S'NM{kc-F2d2I*dO_Z d	P>JZok|-2%bAaHx>-a0F](q1-8.73UH4GFHU	Z7nOvRl73M9{S~2e T*4^f	/6c1eTSW@p6ZX6TZ	xApXl9l4m/z$@2_}Au{j`	{iDRQFm|kV-W3EN^Od_[[ILl(ZYQ+HnNLSpC+$3!oXM.B!Rc#1>YLSAu*C2 il8P}s9{T+iF:hUoGK022IlFd]k:hNxFC'xrUG%JSA2XECuV[nqOU|N!eegTGWn!e*p^f[;	f }_v.,PND<1UW	HFS'BcR*	rg~6$?I[3q2'siBWUT 	PUB|'mAXraKUe`wDG @&R@&IoV+.SeYMD/sXqv3x_R^O5(><*P+u'^w'0Y5(IepNRQPQKNLNJ2/Ln-U^w23b2^dRX[&i4Oi&$dwju=w_IW.wP4g9TTa*RKPEG|'qI-{x?m)LIKJ.14)UN?]!G{b~%$~Qv-q27q)pKBM2^8_z|%w5w.cS&.~-O [m{TQju>6K1z=J4:|?&{eLShiH)KBpz&-FKQ[C;b;v,6]Z=[Hy!2,V}HSXGH1[*L-?xIJUO8h?hnaIJ)+5Jj>nNTfM5Xl-?q_WAFQ-Z[?JH}O(dWNLYChLA0IYYYC' lgpc6|kzEvp$n6X'DJIR.0]A,	d	?DI;awM	c3N1)mnd:x'/96T1#xT~M>a*1C	=p`SO+ZojB:$roiB-rbQ'4 ?X0B^:nh$h(/.[>c	xAHM=22P7r-|vg;yq5p9w:Tr}:8Hy;gtyBW0b'F%-;6wX	J{*?-x|P@(M}A^m8H?QNM1yhN=QgQ<{!	]P,?bJ7Yd:SzPKv(yhGb&E2Ao--W_p$ ,JU@4t,O'z|4>(0yIY5mAjk%R/xPsJI[enUcBH-SJV| l~|]8(fAl8VWS9k))0mx#AF)Y&ULYu-w[3tx2IcFHmD_#TOddiySE6*K7b*U9	A' Z7*$X$(gB~G8!`l78{j=z=m`].(7{Oi}.GiviT Mm)5g-xWSb'#GLc8;S:oS+~vJ+8%z[WvJ l]BE	w;O>nu6wLkFA/nBtSGd*GKr5/$}!)JpTka{+<IF?V/r)YOl G9U$'k6G)jFqUI^w6'e+K5/nG1d$o$zECl]JH+|@Z63n#`kL0~HHg{k'(GAyDbe2;D|0#Yl}xp4i!+.FJDZ-xZwb2f?$d)~g|E/k x=$6MTG$j$khI{!e2WE'vF/`-D4`) Wk9taKyF5GJA_l<m>aQ,S*x<)C8|oe@Q_d*>O;#G_RBn/+`YKi^xL){=U[	iD;~#ZE}QOwh&1atv)leX4t0&V]>S%x!9qLc3?#{	@ei=?Vx05nQS|a*g~W|AU.<~,9~Nu;[9e4F[a?g ^!duoQ,(F%QEq9s,<H6q?)hk#w]Bi/hEdWCQa7^%{67qH|u4F^Xudi5nI=;I*W=ug$UP<s_RNF/c.C4hKovt+7{s{'>7NBES|kI@esr#)Em6Y RiL?J.]Fy~8YV{,>[2j[	's01]@Ud+cS]?.MGgp-~>6-RRJ5(eeYouo(^7coJl ?K&X|Bp2QQ}NF	Lmr#O1*{?#7eVa&f9vovc>tfK?e%J'*b+Zl?accL(#GT]PJu`Byk7ZIfHq&JE&q!2OOo=[|LZYR1hQ#0h@'vD>;ms,q/E!RED/4q^H	_P9`XPqNj>NV.N/2RUUJ|;_(;EVIu_/?[ZmwP[<0KY50kZZ.KmY..+&rJ|)~NB!aDQJ$i50	_qc,*[:oT):E5KJC@3JHZv+tfg9	/C+JW)?G Rj-z)KLavcBmoq}K	RN_5Iu@G:vK+8:-^Z>V.IHUH;yAPZpZ_&F}Aa&)b&u M~?%*c]65O@F^0Ew;_i'UkjPP{a)Y3wJEiwdR{XKsO:iZ4s#8 3E,R;hNv%6JTFGXeO>6O!(m<?pA2FB!c;1sIl6%b5yKH_>tBuDpR73#YQsAkZPILSPel`JW:Cg*nPO~~+NO&@ 2<4}u0L~qk[qK# Q2;Y-(n)ILJyJ%DfgZ $1cVX$@LP,_4n<uV'YDr [V0{2^lP1'cn#tB?i3_'fa4|dHi<Y/;Q^'[81X>;8CW].V'2Vtddf8fP:EkYK	}aO}DZcx}z{y1/;P;y&12q.*If=Ht6Xa_5!Ozsx%N*Bd! d7gV{U,V4@m8EaH#ZUB>=@/3c m'$B2oLPFSw$df6xg	|yH.AntQHqAEx[I.L]!bm [Jk<4f~$fB+YR^}uX)bcdBT@<wMB&+20Ot9GV9*-!+S3RnEup?k81YE%tYi9ndn%<s)k;UUA4ueMUnKrQ<_Lo]NF$_r&uOG&0|K0GZ8#j@JBcm:~O|*8yv])I.o3u$ryBd$	$f	,;TVsB^'T<5	i`g&Z`quu&@so ?,R	,j/	X~bH}/HSl,WTvc9c3 3-!RD/%Z;LZ.S(If-Gfse.H;7YR!j%_MM`1d](~>`l4twVC0}: q<:%3JV<CYD_pdt`1VkI$e*0_.<]SSw@F%uyI[O<Ft9wMCMlj;Da]Xc_xQkUWUuuKpU(?B7A3$<vU	jpSY2j}2CGo906NV P}f=3OMu]#LA/_B#s^]QD# E%ZLXVbOc.v}&dy.)4g% f}LE/J^W.!~)9NRE;ILo0 nNZ'7GK4u!N}A.9K~R4!#Z$?vXSldx.H~sa6hwmb2(DhqWYSh!m[{0l4]Fcz(,~*,  28b>b;puK})Bae%		tdP!ZYc'0uN*y &+b23?t`> PmAtDX~1SW~X%^^`*?YrMl=cg?*}*|L3X@/wZxYMq OR~KwOlcdNKsP|}/f{F=w	(zT6O%?&,;4;VFq[O	F4DT;}2)Y X$A0>cWOZe,-^.JXGfx>IOBm=un*Y*!{*Iv]-B+P &&f dIr*#1BvufX3@kM*I0|NKm$SpJM@pj2GVD'r|_j	Nz	l#fSak<&i>	IZn!mlhIs:(DQq V,Re$1|&GQk>l7wG.O9Zr$H}mn%@T@*z8KMzWdcu-By/$@__#WZk-[	d	D/u%lK|7^LdQ|n,'B9Z&>8jP9ro]GyPZDQ^J&V1{{M_@q1n,6/c-):$tT'SJ:dOmE>:@H[Cbcu-wG(7i6m*JqR]K.=;v:!^' @GTJpXPt(,4%0(zb+ECNrdlD#*Vfa*f,*&j^A<AVPMUo/o9}0 DSXvhn~P312mLN(D</	P2~,]_#w#2#oeQSzoVGED Yl=b	c@JldHL/}?kNnGvTSjMCjY#9PR7X{o9o9}m~BRBeQU[UuA(4k]=p2)VW`+Rb~T=LMQSgI]r~-9}(G9NC-fLRIqPz6 zf^,+cngPh>]#Am>O,TFT2bWkqN(INf]beNWV.z,OUXZBI&[z'kxmBfvI[-dVx7-F_NJ@@R#[,PF?,1umHH2{$QPXbeqN;[:	iuu!FBfj'%wC*O&TW/>HIOvZ(eN%Ss:&X5}t<[/W<w]o#/H3.9~@	Q{Y`G>g31*!/3LX-;IG)F>eKyZAp0,2t/L{46>%[G%/ng5o,WW1D/t]p(#`9q)MadLG%V/1 />:6s1pI.vUpAO1D;E_{6kFj3:T2IrtBJ5MlQ_yStO7O0/^elYg8b+I!#$>]|H6LkKu<HbOMVO$9{O[~%Xl(~r=B@9mms,JyaAE4^axd`HMA8&]] =U A}nk-b,j9H4~8w@N2HeKQ	cSzjf!LxBmvsFU'}'H/LZ.QFL	$r:8*=]SLbXEy:	a2*M_4arv<CPeTa]	k*nIT62_c7@u#O~sWP649OY!C U(9DF.3i=MH{?	VmO0Gft1aKz2(7!9oFgf<A.V-5!>Y^x1h0/BWQ;4TT D>EQ9v&]l'SO$YPSV`-~*)ju7iXR}.BHHAuk/OJ@jWH2o,^Y5baP*504u^H5U/5LWQ*ey<gy$/E]ja<!_,uN F$y6Pbk)>2jW|wUGy3[ {C8W	7m3@g*A0Cb*1jRy&;-cSQnp>p$2KW6SJQ3Wi< 1OY}'8X9[%NBE$J;r .C{(H9%]i,4)cNI_~Z=K4q;NVPWbgoHETiU9>4Uhs~c/&  &M$2t5&%j!zFxVB?BBXAbmK^}EZA@Z@Me2BO;,#DYxyA+XI6YAxt|z8]aDj=i]6aV14gjXSqKn<Ayh$;/<17s5tU-&	$+/;	]l=``lD*~XYHKTk{^8P6$S'Pr.KW-| UP+GW5L(,h[7n] liwD,JtmU(Xv@8&<:V!@F;z	IJ=@pPlExZXAco5SsZdC-4&O.2k;~'8 _,}e$->`I8xV%'8+J]F}%K2YyXn1z2s4G4KtkFwc+WIzlGjo}ZU_e^:,6==NwX$VeQGAEAqD- SF%xehF!/Im.,vF|W~|8Xa[[}4FF/ &X> ~7{Z7V!#C'hH#1i=Xl.3wqQ6	Nf3=9-CSU5dIx[d79Hm5?2VFIy%Rh49)+U&BiGT6-s.XV;?@MFH[lc8lv9+)JB3qGXkT(H9x*+njJMc;.?XuB)mQPlEfY9P_(ylx3+91RQxYv*=	~0Weqf{#9PD=./#dR[n* 8[l#=3N%)x: b)|(vGumB;e?M{NUmowIIGw$9aTS5RG'/^^	EWIRZ~P_V8/7p3>7pk^CckDTC]B0O#Zk-IP8=xs**7#[XX<hCH3xp1+c3o`FTzgW+J+gS?G.<I3`IX$_3|fT+7rc9)1_#a}{|DJ:S6`X?OVGS%iJ,MW'/_b#*WZ:pRmo-[SYv[vW'.=c!G5@$@V&^M2u0qGIiIC@Bmm`P&0@C4Q@>z]8)t9$JE_%5EB<!i3|24G|s[!(9sA8WZ>LI!jc!;Vy>PFI?Qmm<?^<<O13Jp$&Z3	r~|~l?*[SN`{An+p/2rYNFzumn.	Zc1i1#5VC{|(u&TQULY1.[(pYjuHI}H[#H[	?%cK&jDI4efmWe.$=`)t ta(&i|`}<Ry)v7 TuQq=^PGC[3bA?h;T&O(=yP4UCcopP9IzmjbbP }Rd0x/(!	O;QHWr_,n=1<TgG6*(07mi7?2%a)|P^W(z;6&*)(7arx03~uA,C|GSP4ex PB6<B^9:+GnljHj8x&rL wMQys_LhRi'~'d8OowgmBYdEY+zN=;>S7a^Bc cBcWRA$0~44W'a-2+2smyKfM+3i-DDeTd,%,-B,l+08*L%#)+`t5	1^q=ZO/f?3c&/M )*KNWVYB)N>~|t*DZPPOF$K0~-55(P+'}d99RRWC130tLL*{9P-/QT4b&GFmXss@rt^:6}!;C52%Cw:X=fB	T0D<$w3aWq+wE fW:('w4765f21XDr&#'M ~~;p^J`U#R<:7'YX8kgSjka(#/Qz;ZXHgVV.&-'<h7J9n&Sw5LQ,'V%Gsjuu8|V<*&}I72S0a|,cdsO[rc@2LZ	<<.~cztV[4Qs%+C.Gv2%SWQKV1OZ[WOO`0+'G`>q{zD<2@p(I1Y<:y'wuFzV/Ix)f>>!Fd&Yv 76^WMCR^toCd.laaLfAMq,BH$N4`TR5n)APu;~CZ~XN-sLN_1g+ukT2Y, w_28F}YL:}M0N{hOPU5C8/2H]C .OgmC-/V:b)g21;tzDa2CoiVnDv||kvU-ToBr'!8/h%<KfBYjxX5|O?o(>W(xBMq6%i0U)i(KYnRm(o/%< I0/U.aW,oJ>iTJwpMA(YBYsDUt_>R=|MMO6(7OYaUTX]s{;>QN >pu(R2M|!#275-x]i/,cUB*|}a1SF0Fczo)7`.vEC<=b0Tn1JE3POYxarZX){Qx6;_90dbbB<Gd517m	5kZUUG+1mr eM70=MDbD#VWu%y48X=-9DdV007%cw'%Wzdwd(S<>w(.p+X8D*#wD	&)>_{<a7N>L%#@wV	)n+d,hyyN~$WY82	o6bMU=9^v;UjMR!6>7(	URS7k=H rvO,ZxQ`u':Qy[alW9 u*BH_FO[bjRIK+KX&|b;!5d&asGWZV!=&#UGvX__6qT)JNOT4X&x=l7* iG+xSSS3>y9d_`hOBpl1@q2!_M0dVI&#ZH!HJibCH<LL	FOD!E.R[hv9{3hXlk|VvI++.$4*H`)^ml k4ey23QHEl}]	%O8L	lZPud(E=kb_0ArGc<WDFwF/ _39xy3`Cu2&~iJDWxgn.%Wk'qlSB~Po{5uK]qE8>nA96A)#>OQ1fUM0V_<l|!J^P>s;Xq%As>USa<s/_h_ UlV@#XCPY2e5trUvOkQ4=>RD%DqC|Jy_'-wV0G}cb/wR1]G|@c`#*.^f>:;/B&g_-gBkmd)+k%	4BswNO0PubU]TXM&#TDVfNA;]rSMFZ|d0$oFI<XJ(h~{sBTG$Ml7/~E'wK>	kN7d*Cv3yF3}[mc8qJL^fw	(}+7] TQvs:}lB:9>$G#H;T<bRZ1y#^x)JTAx('Ombaywr5+K6/);5[E_$R$gHZn>^3[V/P9GJ*]6*GABbTc5Sq!p'@T%b>]MM=G&CKCxF:f=*<RsoqlR&JRp[GZp?-0YE.b*0TBFKo/r@]53?9qVIy|[LaV:YD)PZa#M7Xt d0tWA&8B^o0+$U<}v`G6v$d]}wzL6'>;{l:#R<g)K1TP4c9fpfH'#(]9 O){B#D)]#u*Y?TvZOTVS>^ *9Lc_q4<GM&L63U^m.]	h.g%N0DW/V*)DT/.Ei'x /~-.9oY)yEqo*eqM% 0fy@^	zhKk*3n!JIP;z$,ubB4h0o(v*dq4PIjT7qb=0r*KDo<*Fa.gc?!ITC3oZ&#$Z02OUG7*o1|V!+JP'5JD@8uh._jafh4)7KO%[.1v@Q$|B?ZTutTL	a3z3i*tuL_.F&%I[kfCzlW,2Wg8Tm5xS5]B5gMB4(Y+4ff[Xd4Zg<1 Ce)V+#CaWcxa jq#q?;p!`F`8tHWK%?VlFk2[u8m9Hu[`0tO+^TuDXEPbX|:;cH*Bna9ymek#qlG%E]KD^d<nUZK+	6LEwj+B4{s@t0F7~~|,c74# [d/K=PQ9.agDN#~,VGCTIwT```rDWN/Zw&JQ;eE~3]*7 cDH!>9]sPCN1Gt<3Ff6['C/XX?t-+b<w&9.Y[;	NUB<$+vmy0%El]tTD)U0E/7,/3S8s:'wCRDfD%`.sYn(MrA2S{KsTu8#gSt+!CDvaO'|Q-iKTLg*4[Gu=/Ke@x^k0;_xKGzjtn2{[i(,q#IiASAp	H4Z=-4oU>ofp,,.@9O*ELg.o_		(0@(mUH4IG|::3z:N3k~B*7v_yg,]?2*u&?NcXt(%6poKy7dl%9'$i+!$.Aw}aUP7SpP,L,I4m)d$0nj-DDedj 2;?i<y9V<#V-d/n7Aog T+]hA dT_=iTj?*M@D$tcf~A??Kmb|`2T&G.^s %>*2|J`F5%%]ln[7G7PFfA3&mx4EO&!qaFR<WP>;#;$EkU-oMa~%lWjC w|$<-0f=H:#=_?)l'gWx.PeWd7DWe#)-	8GyFwJfBP	cCv.~E%: oVq<u/peod2r]:@<	f6#1Pf{z3Fz_S4JpJ3(_x_:m'{m< <DI^j,3p?`W	xljF{fT9cIaSDSbQSr6,Yz	mN.eGxd^^wol@*$l URJ~EGF@I 2-6oSA[gZnw2pX'HxDW!$|o{40ix/L_T.iX*N'Q6$o<FOy_G	t8m@h(pAGB3|[37ba ~8:z6AdBl3s `%rEJQ~E]#$wfcb#5JF50x!=J0@yI|i4$(O*'-WM}|y?N,Sx/_6~u-Y2|bNha# DncDTi/7#`FMF~m@wFEt9X!$X4y.cIZ{Cc:PEmS&I-ljdQ<k>:[`1T^r3nRPK*^V8k;'[^PkTzj+)S+	Dr}.an4`dLOfH+Z]:Xr6CoU?NQ&:dOR:55X!)(V'@pdp3JChW+Yrv6+FJf<34y]3zJbQzKa.PK^P]Xo.viC3ge[dQ/Ii<#WbSAu]+@%*L>lv6!>^+Yp'CI-r)tuD.+:W-c.n>SQk3CK(_p6B3:{uEM{tMYTM{?P-^NI^fI5j{Q}<DF[kQZW&~*%w0Mp=6<?jI7MO<4+?lPDAG+Xj[XrXBTOt<-!,04YO/ToKkiua8|*J(>0B`X<,%1e=7n*)f1T)	Jc<1oqF;+?:%0,Olq{@00}5!1'02b`NB[Ew8B3#;l_]p6f/$C22s&;M4^eHeI|b%~8f7%jp{TDG!wtZRH~`.z$O&29yArc:'cAsCS0ZIR;w6hS<h~na!?Bi1HZS9=7@qcoqO<7=(jI>kG1oC97!$!`Po5gB/# 85T{Yf`^M: EklnD0!6q$;{o>F@HzhQUl'9*&0iy407+G.'	.g%N-rSD|r9EUdaGgK|T>0#5~$$VH,@l1U[8ZtwVwdI!>AuSQk1.f)>|V]hiF>/>I'? cLU|@OS%!j6@^Ff/<'2;ox1WlC-9o U ;Z;xzc,;WUWtWq qg9D[.+?=yD/G:_'ZSDAW$khn[]+8DT	`tL{'>]PCs2Gyjh'xZt3G~)1+%dBO($06NWg>ks=O`K n!i=}QA=!UZZX~2sR&?9a-6bm{w`+|$'|Md pYa94]IkvI:>C'=nNdF>;E9&;tSxJgj_&)4w0gQ(N?.Et]oU1/%b[m-~tS=AmxVM_t6i&?P1q8mHXdW,`MAj5T47r~<.oNxw[qO_R=59S'-nyK2ER%d#_)R9g [9pTZ^m^qwG(=&B9C 0S?YpIh+^SPl%I&EVHx;C,l8CFN[-n@h${@;ze#RSEYA.z9tzV0DRwV !O}*G?Zy:,(,m0rf>ck/ 4Ep)-)#^@!iltvS)i|3b-u_Z)6Y:oVW7C0I#ZC%8?iXfYIq?39!fdGh7d.O9SzV4e0Rfc#anOg`yo8-!	dBzU.88*(=j=n=8>0C7B?l421Pt4tvW7E$aJ9V?3#DHzdRNl5)DVMj9~t7,O(5w~$,sF[[Uj'3(.#I3x&bMiy)=a.T`<S!*0Z>C*V!uEka}.K~!vd]7eL_P;3K{On[;1(h_	YK<+f3 Wm$d?9^~s1W1fJb5XR7IJbUmb${j^	&=#;uO=~`gr%1G;xo*ll:YdSUqU%{	13t)B7YEBFPn,;C{C	1KSa(G+^g,/!tiM'pB|=2_cph58gKL/dq`q/_m()%{7k'_cSq{=J4^c7=W&uU-[*k@PuJg0U><~2*#fPfcWBT@{BC]kZ<o%N01w;C1,[jc@}F|9z|E*`#UYE&<*[fEk*ORqfe=iRe-Bd%Zv!/7I.aNGpO+QJ9_ep6^LWEEUvV1!buz2#C6B+Be'&g!PWQ^skT/WX 4BocX7=u0HSP&&{Q*ib| :`#[(Ae'!-Z]>dC3(=shh-p-N@d/,M{-2j1fZD7m=iKaq:U`7RExB;w9M$odPFDo6`H#aF!-'bda0(TrPORL]wd@^;Ww1c`G|%n/K~AIok~#T9E3#<xw^ZUug}:nSD9{4@4$KSKY.YI}&`|JsXxh_]oO8-[*s`* 'uB;7WKv_tiYoha`[S!VrGaG.#x(,nRJU:.,.sR=>E7M9:ZK<!Ee{h}g2&Xc^D^v<7R+zu9PndJTY3]d<oi-XD9,uw#C2QEcvlNAfwT={*hUEPz*]-LTslMUArn/q7(41FsP03!/<FrM'i/$9[vyTU2S:1;QE`dg?3]+2SF_AkK729W>az0udt@R<22_q>EalRaa]U`LaB#NLRu>p+9Fgj>@f,:4THLb9<4_H5)a7O;73&>U9bmDGq'pa%>~JNs	LxT/ZPwYpf!:;piKW, !@MKQ.Z&2M:DD[-`UQNN2g.+2YA/CsU!6Z%h41f`ThY[k0K.`j^HV8nK5Hs=}_-/Y_kE}Wt13YfC	pY|$6-X(in'z>j7c-Jq(7`l,sdv1J5r=FAd5eyAf3(myxkE68+4j!:xs7N*q5TD	?!t!1tP?WIeww:!&0i(c+|Q=tL<{&Gu1DEWQiZ<h4I4b^%jwQL:` ^=TcG5%1(Z'VCUf|i~|S)EzC'W/K85+09TmXYmr^!YQ3F	]LSbj%nNPUJ[k#24g>@sZ(X@%E[`^Rc}5K6cx[Te_;MY J3q^7RCUo>M9T]XVOlpZ@_<<O!bphQ9-Eg`j]fAB])1AT.UC`	=V6aj2(t$WO@Uhi=`)AM129R=#oe{DB-U^=J&9d+k+|=(1/B[KDk@D8(cvWoEJZ4lK @fo,/I(l}^QK2(S3vw=zvqn;<1TZkIB^@jLB%dk*WEE-ZX)4	30G.QQ.=8n2mb8	3ZGI2Z2&.'zxMF_^I&@;*qnE1u6KiQ-w01y)9wfG`H;`lq	oGpGrOxa*OAc=P1so9#W-r8pf@Kwrm3Y	CAk#9^vULIyCcik-$7rqB'u3c!AZALwct?MV>u4IdA;ue?aqL*_AdCC>R.qp@yc(9vCj-q'<F!MQPQ.,Oi	rjS3>Cmygd3j@9nAKh/?9H5wv#'PB4iZfa'G1'8+7kqhQ,6XahQ&pjbG86*,[}.e<$@o}1v=^:gH'vAgT5_Z!DRp#Z7J!<CcK-`01y#ldMzk}~s;Kht@z)rVUPaG;)%oksKIMJiCQi[SAj#z5+	61y4Y?y4v(gLgD+*&]509M~Hf4nj8B9;=N&^%}<:7lX@=0sea5.X&,IRk^($5)pshJ0%I7Z4%KC	kt(2Gf2#1O(UD7S?&:U	>8FX+9ht8.s(S9c|LWRt{i)'cz9wnAW_*YU~_%E[r!?$IX]1sFL#1'cl8h6/Tn6[If8nY	?7Xxb8@.-3+Zn7:tQOb,VWk!_86<&$IV@~$..PVVQ=Ja,oZG/I`|N'wCMhD29/&9AMG]N.>T/-iqa7Qk6:%@0 _ck)>9U,`}(z-L@5Y3WM7M@ke;B	*`d!n7S?'ITXk((JU0d/&O-IpxRXZw+WBZ~`I%@Bqn-fU:?+2D,|p''U9A~GzvR=KGU3!}r7D.*75sAIT&|:$L^w4-R9=WE0]{AVgF*,(}U)M'|O|)[+bx	0q	WUqqX2fe(^<?0RCH3!SulMxWwt5GyLy* Yz0xyEOw3*fJjA~2&{NsgeeD)h~q(h_%O vitdPwPpOU>XMJLP%b}dujU6y+=J;S_KxfV/D;A`+1XT0!^/~vdP`W3g,1J|} oXymc8'AZC*99].5K4&Tlr|8e_#U`X|zrqak.A*>9$:[WJ;15w{w(_x(.*k8	4(>R# &fKQ?j(@7`Q59-rPbbort7wJ)^Qr[`|0p@yHT)kER(75-F}/?)z`QD}5<>8FYL|.HalHmP7>z*jIFjR}$f3XgqPKCfK<!`B,(%5E65@ULX.=x=96#3v)4CZ]=VIAGD_` X.}(vYP	xj0*sA		:TVay@*$kydD12CUPJCWvNe+]<(c>,Z> J,e%>'jCbr]Ipf!.Fru.`,1vukn6(o`oH8p nRM,63K#4.Ra3{hs!-P,nk-{ *fG$DXPv:gBHj~!.6EAs`xaR7Y|M2kI<c^|6,.Ggd0.xSB9%5.4b>Z:1JKU	n1:xWP+!-t4E{8~8y	v%Raf5Y}|X!oIj0~V?GY8Z:z.y}GK	~	Uc,zsU	:EHyE~QBk`p4cD)rnzx#'QA&xlr?@/pHhUw7l,JqU/{;shB{GQ~yX?;V`r'RQ.Q$CoIax+EIYSwF;fj.qa7n*WO/tX_:#$FE@CPfR2<TQR{mY)CQ$,]xUL	cSXdJ<+SNfrqj{?%Uu7OPwJ]vLYR?T#=QVC:Fz.ov3zKOjpGGNB=e=Hi'P'b@l&F7|&ju1)@<<t6hVktZh!+k$}HN0NzuEs};[7'$+`#;^q6OQ;P|r0>>-ote};B;{afSMs1(AxHqK>T.7+r-H^IK/@(=R,4dRI*	;vif>w!]P~7]Cu*%mzQ3(l2>:]{H<uomGN/+C^NCV&Qy=08(;)%	3Z1NIVMXb7t$3k/FP<?7ALHK3=KHgTZS}KEuuLh(		kQ]g7S*Oa%vzD'_PsNnW}	p]J5y=GuZUb3J8SbkQ_-:Zv>cia;8Y$Ge9(]Tt9gJFd)0'.qMm4DG(hG ==z>.h=6Uu.?b/~7hEH2W#?Pj:XL[CWTR(w{ZTc,rBNl Dl|(U:X9zq;deU]*+]HuvX:$ny<1F;QGE$@TBXX4ZH|4^%<xh,hd-Di@aGYK@xuX !!)g0^Ah!IaBh,g4q,FX8	k=5CCSF$y([3<T]EeF/z$8:)%>uoIn8O-XR=l'_K~@~*}90<mFBcIOoz%2F&lbBH}c3LXIr:6[M^UY|E-WWKju,.M?]]al4/L46@Z,yLb/Ir7`]Le!C*86*(4~`9NYUj<8$5{X5@w	QECyp_mgpw!_%xz2rI>:.o^aX>^`V)tj (U_D:1y0wQFG,ZO?ZLQ.,2&R?O$5G?^TQIsup:&9Sd]J7HA(C?X%;XJ1@ (,H-hB+yjBb,XQ0o9x5N633;=TK0t%W<Pca!!I7^pU5#It+Mhj|[D<Uz7H4KeNtrU%=V>g;5U(VC	yj2,[_14e$HPw2wOS{`Ne1 /Yw`1f~?OBMubt=r{!dcyw@cX5z}?r3h8TAUqs[{P/VPaRV/{<{5`J	pX!v!,&EBNm7rWM^Q :@+R+GIyJ<H2{^<)2,x!M*+EKAhwASC<O9BMJ.-!0k./hU-aPK<4X[1H*c >+7nE1C)!uf=&C$7Jzw<>:YCM=G*GX3Uj~[iUl]PS'5#,]h8},10S`}^,&.r9m#bY=m{Sw9^_~&]#|cH3vs/*.#8{}N+;*@t6qJ=nx(}Pb?xME)PUO!#xW~E))O0`y^]]7L!kvGz+I?<1L Li 4c/,%^pRub;MiUT<]p&ae!QOVdV6zq]1Bm3cL{gK3/jl`wdM gE.vdIr93 >5b-)*Me(Frv0~EYXK=P>s};PFCXDyDD,ws0a*):T8:	/oYr=PC:K,#X#3=7Tg75r1.3pPV^~AUE&PBPaZ?'[4dI''K0gkAVX)]w-5RH	;+WpDK/(K4 }`~A.KD0.1k#H!p#-ne#	$o.(a/w7n6M03#+lQkHB=r*`Z=xNQMoi&uiCY#a)qi]|#. ^UOPDDch	2Y1y*m9nH-$	5*(x3ShH*HO3*O7>r*KO=WE]KZhu`;)D QA/9!?,$.{^Cw3*||308E~/n68o='kAf0SN=mBZce+BR4ET($/@TA9'$c	K0O&!!HrzGu::iOYaY:Yqn&NGUwJ-Z!Ki2XcHGZ/Bfpsd'z}yS+F ?6r64Sebsfxx!uQ>4ZHc/-Bp>Jq<M?Lz?QpM88F0BKG/Ua@`x[%_cDuU9|>#*4%I`;%C?bnZvl1}};	~m	nXgt1apwW^Ig>=5y=er`Tf*$<9;fKtNyUzAVK/F~Q]}#0=L*Oj,yZpzGKvk$5QIhUJ	_c;z8_v6'gz1d|SIlUdr@}?E08G&4h0a>+-]LyY5AQF77zv6rXk0@IdSI,%<d''Kwn@:})u*h46kEGy#{Y=!_8Xi(Dd,s'*E`E2'lROt|[/J2va3WbT1nK|:FbD{7	N:t:<{V.)uHtOiA7@+VuCf#W>	S!~bRV.dvZ>S`;qOfmKq?Imxq?xnlcwZ(|dlX,vE.%B0n<v2zFh`.SL	dW!0C}/sY.BoB^%W(w6>jL)y49h}%-~.+wlbekCGGLDuOu%AtF$E(Q0#t<rbc_C(wN<DEgu`~XPtvIDEJ'RISqw02@!gSbIRd<pP#Kx(+'SK~=]6Zvl8NPw;|4Z7bmzaFRYpEwY tV|?,?]GD8m4!.<woNq_`JXs/_S[}b@&;Zk.9TR>nB&K=LmgIG%41cH;ViMXhr0ZHZm9@7}0/O_#'_yXrz{YJJNyJ$@E&40tSO#'?.4OZ4dvU~HxsQa6pEg4!|~ujj EBQ,=b,p^Nu.!	gv7'&	a 5TC1	' b-f)'11)Mn,<TTW{b{02^pDc2?yk{7gc4`&J)/'l'p]dJ.pcU+E;.!I-Hv|)nQX+f[Xg+$=r!L6OloQ7&u=9e4!r(`'&iJ,M>REyb5%EU'c-)jXp4lwdSs7GiZh5P[%o:0:*59GU):T{`<-jeH]dCMQ3!UcdQD?4j(?Jnp0~'9f>]{<!^c}SR&3ifArQ9Ex]um!bJ|L/(ZXZBseu~5#4Z?}w)]X#xAAq QP5sS-WCHW4Q;$bKbA)CMTI0GEo-(=!N&E8wzmx<8%t|4iu(tG`ps}t#S.BzbxaT=4Gy#n'CuVCRPPKAW/+L*&|J,C#ctcC`b2Y'A&&5;AZ^=lrb-z}^(`#%(4U6F!Gd;?@S}!SlD[jN;{I](|RzxUO&	3N_X2!^^/glLj57:c%>4:jT36hCoS.>]	o]a (LXF'S<I12Y 5f5 :MSK!mGOe0pL,EF)0&J?p,{wrwTU=2B:jj@XqWax-Vc7_8g^]Q	|=VINVX=k*cdF|u%+Y>[NJdUtK)V1zR$?QA[Gcoe8u/RT:{+Z=!_NTg,]MpRN.2)}}$HCY.oDoBH'+	HzW`FSlbk81#TkA}R#936Z	Do')IR^%g{s|P@ya#[]Tj.:3t ?]pr5>Ue88;i>L%-C#|z:XY`uzBQ]-e[q<T333Nmrl6Qn]i`Ac_-la2Lhc[ur3}B4=#[`rWT%C|F#WG;9i} 9LT& zxDJ@ 4V|ph/k^ [w,N3M{7^BT3'p54T&|9IuB	/C:-P/)pIa'V}IN=O@%&>u}Y@MqgEd	G2-wma:YMgqxHPbKPleNa|g*%H1?<<|VNQ>9	]c:2@#X$9AYF<CSj-{T1P*8P)<AA2rOe?,/+@F>Xd.-_ D~{	Eyt?1%}.1mOtp !l;h3aX C<<D$`a=Rd4gG	$'cW'-#r^u`&{N{h&{O&>tF9=x)|W&AgGxKd`ebffjERFR%;=Cec+&.#	C.MQlv%&f9#UB.J28P>Y03~[Q|=`BQSWZ?EGWC[y	0<XjP<cD'wz1H0'r'Hoc&2;S@A	U0[l[nPE]= P1vVI(]FQ)k]h@w@dpUYD/F94p{B_maLl##'dJk_vfH-PDrUF7E.CI.=Ne*;)!h1$S=n*$dF1p1N+JK4KIp%46J{Zk/9U]bQGXB kkCD[::[$n-l4>yWuG}9':Uc|W6Xl]x]^m2E$h&ulF_3Eoo!I>w|Yz0lPX0!D_J[}D `V4qzH7cq%REc8wEdYc,5=86u;n^SJ>=	|	f,B>e:cSPN3-7e=;QgS+%aLiha9J+oI;c7Ik|wmAlr9ah,=IVo	&fr-F,rfw[hB[9*65;oHBDJs{`Ar4m%zFF^<V;h6S,@vtqSrYGFeJno;[j}aae%<AEf&r]v%!}I>^jFMxI.53Pj*0Sf6*j14`++8+J(LAV3{F>,]Vm2v_0//O9krY+x-cG#U-q9I4;EdU{-j$|^)DujugS5s&~,f#S.kc,|D>9(ch$(s4	D*MEwBMiqT%6),.E`! '#>DGF$)5]Vw6b+brp_dkvd=N-gaDAha6ian_6.T)e)xoM@mmz1	Oe).B)j`Ej#_?u6I!OV(7*AT==Zrraw0}`[72`4aPP[:TE7J;8^KG+9T[/:}z(b.>vF<dG{jg31;W2.VmWL5U0du w!&Dqfu9L$fDKHZc@D	i^msR@KO49[}7R8_JvZ2po>(/F{X{pF'WIt< E7G&RX{#ameZVY?E!)`(3z{u`bUqK~pZVARXK)EAX4&nVA)(g:U+t+p,,NP_M`X`'F->~hU)2Jc]6-9G;).AA>;}'?]e=5[&b?MSv1cxxV512w&bqFe-,.JXXTfYOYcmSA+<*(1163D4QEO%]VS#f`IX#(&yk%$L)cS+<zmH`a|55r<-7	Xq61uTTFG$->.}>(VXg)R-GC9 !P8WgN:qi=ULK%:2v>*[X3+wO%VSlr2`6B,#s2i$l!#:V|y940l7+mb%%fO , WKguY#bP:'9Ah	Z$70xN|FO! )$A/:nS7('Z(lIQHIh>H;A*_1(a.6>68Xx90k.0*!Zxz<#=UC/!j'[ANWMm$H$4]w`	}JX{1f5w.H71/yb/$O(Gj3fCqnfJc.@j!e4Y4&$TGC[tV/VIA$vRt1Mqpec}S,]Lf-Z*y4KC$3#FeBEX/e]C	dPb0V.ijIKHTG80AAV U664	kMl2D?B[cIh>gF1km=bo*v]xKV67f%h4wZm0(i4%*P];wN?u)QJ9!X'cMha>xNA;NuL2;.Dx3&82]d=>G)dTvLY#/ZHO;AZNh8SmpXDV~>*e0u-xF7{/U+F%= .p5(>/suZ$*fZ|*w	!Gbj3fkFU	~`WT+3J=cfBs8mb3U#[C[5yp%~-n2ODH?CzG.QNLvvXVC_4YnK	eJwRd~Jd/C9>Jb<WQa|av@Pb7-#_A6z!koNx	azO=+j3T76fqjc8+vl{8x_S{H7,U,w)N:c'lg;e-rJiNSZ(&N6_9gTAy-cF{5IFGVUsV9u/W2kln<0<v7Crh_jXo(Vp%'#`z8qbp8~<1>6	4`ubdIr@pM:{cp>b`vuJp#.jDbxM.<R&,(rM'XH{B6pUaT`H{,cd[&#rhbvIiHNH	eJaceUQuoG#<z!W/{9X?QBGs.TImO_QQ-.wcx#NR0sGnA^B&&NK2lYwd7h0Oe?<sPoq6/E`!0dC6y%	h]AZ5(ClJc1#B7rlDVRPELL(I*)1Ct5ZD$MhIM8F}E/o#^j,<o#a9!t$To/,a6DT=Y *HW8B66+0&K7*[py$,@UNDHI@lHc>7VnF/?Qn5l>gZiF2Ebr{f1.i4nU<(n9Y,IoC2KTL&<.eY^|Bn(jAlVfsM>,7L~9Kx*XsdQ)!DxVO61y*``SJ=u2Jby=z%tD*3ZK4+PaeGco+.:D jGKj--^Y^,F5bx;,d9bH('?+-c(|1!]s&C0]G?xnNnW eMZw$FV32&$icd(_s;-`dY~6y5|,zErG?RuH@?{%WI*GP$K`,n6sR1Pv>>>:IAaZ;^?=<>>c[G E)Fc;'WD??t%?~5Co{<oSN!FY		%1-CI^yMD)!+n={IZ(%%7FV1L`^	*akHz[8-YfrqrTW9nV^GmFW&TH0`XBuShjP%<R'^<KFZN2,JbvCN^-.L)eD,kQU!nX+Dy,5jF$#;]>Gc	Oz-VFK]sR$;@*Ks{FufQS,#7PB>G?Z?h[HL50rV&A%1-v:t@8QBr)WyIW_#	bbefWn#U e2&:M^ru/GUBavIt[/zP=aJ%Z(!q3 ^&I5/UzsoYS$+l*Igb.}=RO=O92_gp]u'-<}NU? <HlEx	*X] SfX@(kq}0JK9xtqG+p7lKOdx$wI;w.=&KuFd'6.!zB:4|RvhfIu4'Vy{ZHJ0D@TkQQ]G:i-zv~|PJ0o7[	9*7whR?0Md3H]VIgw 9v9I`A$SDFtFv*4kh&7}<SPdjlg7^o^n`	NX}Q9@t9^tSMFZhY_,EE>Fz3J]-]G';-e=,P(=dU 	6Fzr=D02M= OZWmqu+P#4~KE%t{BNd@^6NZ'u5t+YP5ZDlF6t9me:R^]tTAkDGDOi)~@^]'b=?vM8W|nfltl~W:NC'/VP)Pg85]cZd9SPJn?(,cwQFa4 mxFZ ;,lE7Xrpv/]hW&b^X:RJt9Pu)9BvvH+PP!^f%U#ZSl^!+0j23N#jx]/UeDsA,p8*`)j(Jv0=;aM^/[9>G^D1=2-iTD+Vq G,X e-EPiO[F7c_4+y4Is q$=YY8JF_	MJBYdWa/1NgM)Ah~7&O'3> bM7mT]U@s8|:%<{LAy-R'Fe)bHBuGx;C2q~P7(mtco{%l~ s+9|c)I[n4K_[neXrs&[AFmNf14o-B ]H `3B)#B5f+E2Lt H0x-yi&dR,lI4w&P,`Yzll/#w5uaOpr`KUKoz>S52	m+B-i`6N3+28o{L<<]0eu7*{y~GW	igPIP6~IMjY$yjezaHh1vWp@Q|K7T('FA`?t&xsBrl:dR>Y1R(AdAOH/ZyWV	h(gj;X{K}do!ZrUp)A]XxV-QS65.EdsV*f1v*h?8q(6c--	5Mu'l[KUSW$FW'T)b1;EQoY;^1J8*p77R1n4_Yu.iJ3syQzFg_1EWv9.[dg<&WI^C~Q*^[]#72L>]fPt>L	s2/` vIh?ipZvQ+zwwVK%f#.)@2IKzQ^4kRNlB?%i]g8z_[-S),7'8@t2|QZyr/SwfYFuc_[g?hs3PV/1	g<+2AbC,_k)BB>6%_*]j0DZkQJ' *<%2%L4.x}LbPUqxgp*L]tX.jM`9	#c%qGw?.iAe,R(t0>9/dE]yJ:_)7lPb0TwYwn}qXzh -G[	o`A`@-)N&y7%^9Y1V~u)/Tofg<4~D3&#|k1_SpWl(u}]P{)>F)6O5U(YBc XA$&,G`iv<=2s-	..Cb9.W9yI(F;f5DH4SP3+&c ^99Wv`XM8/m 0k 9T,%&Z6NI&:Xx1Lqe*WJ6O^IF-`HuHznRO0oS0U4}MRh]q%]HI''[]4svsneV2u}$kY>AmYs99hne~*XtU*'OK6pt@TvMd&-KGUJ?-Slv^m[DSWjU*Y#A5{e#lqTqan--%aH[=ymTSkP`yw%y*_7(1v<e}oD8}h9[4DG&*e7~	.#Ej/!NPq =3~jV%b1	x.5GR_AOjq/)jg(cyBI,4=f)[i;X()5MSf!17:gsO0AXVmPC09qgd3)idvA8q;ax-~ue{Y+|_h&IeU76=@e#&U!7O0#(y|~HU^qN=lvO;sUZEkv*533a%:83]-M3w:(uSt4A/* X`Z}{	Qq!$]O&>u=>{8)#l2kX7AOdx)*F: j-zB)TPLPqpXfeE+(S#fPc-$C_wM!L+zC(IWSBmRIG4/1q+FO1@`V]u@O<JG^WuS~FkA@t2&v`,$c6MD[HDf@vq9dpzM<<=LF..GX!a4h2QD2T|?+ftsV5_qOYB'D'?K.~5rM1&SWw=rU<j**%0+{fo!TT/^:ua%gH0s?z`Pft3<0e^BRM[GcvRmYSing1X*PL;n?U 8tN@ 2K^Odembxc+I66;1f{h<f*6M j1,c/xZ%Wl_>M,<rS ^ rBBQk[:'|E!I.QK_cp]Mfr[+?@ye1nMpgq4F~	}L[N|4qh9}e7@N&;oq&ad^{MwcaW5:_:G-yqryDT<H_4mU$YdY:vMN5H^|g%l(X 9 PY&`r9cVFY<L'	H)p<yVG{P?ACS+V^+L@;:,N+or Q)jd<RToDk]uth?d{W%3=z[UQ:-fT.=!(xp!^9&ymGZR~	bAegW_ }`a.yybMv:JWU!Npkm#UnB]1,,8}n+(FMQ< 1kTJDb_q-CCHr~b=ON15-8:.r|Da-I|m;7TBMD	1-1zvbULu(5n^A)3;Wh(=Bv+u_BZ|X)dbtUnMl51&B}<W}$T_%px'#pV ,1B1-'=V9Yl-6zEBD'sFb<bOa&Lh04:'KP&;zr+|qqzh:7'4YUzV_3l7lk VP36R36,x]%(zsBx[SHn D+^o^@qW(TAUOR`k`!T5fC64v{XHUO~I1|#`I=J A/ck&K$U/<l^*Z6X}XzD:o+9BEmnI)XvRLY1jpaQS.	((q,y2TO	N2d^lPrb8cZ44C[d#f;aSK1lG!bn	4[[)kAKH7|{*^Qk8`RoY$Q.*VM<$OK!!0`>dCfFk/'dw*w9Rc%dd.$<F2A'#GgLE][HGlVl!QL@)@n>vVaON$8P]<I47bf1vfB %=dT]H-LvYB[' FA-jJ]5pXOc2t3c}_c(H}Ji`Xo:$80:(d,Cp1GFB?zX#QMSbJ	@f|+G$}}DTc7RM)$Q4NVr_0=gEAr<2wzUE P;@uWP}!g},MN@ll`kB_^|?!dWmdlaa+Y	kgouy<HY}nr-IjkN%I6#:+O/odl~LjbUlG4#xY6I0Rb!K^1&H02YET54nX'pEP/1'DzAu>T&M^xdQ@vE,u_^[_A}kwYL51*@0_(^jI?*m|H+PAQtxt&NT2<XIqQpbOS~!)8Y3P+UwC'n=j.8`mu)-~I0F^t3!hFcTUer&)k/.|?Kcx0cf5Sr5:	n_TGr9Qi~_R?X1$?A!RE=_Nn5#lXQ5vr@sQ3BuM?A(e(IIg;vS7TKpGP|<A*w&Tp/.2JxC		PRXTe:6$C6KZxzWJw1C<E5]s1*?RQ.0D,#9MTlDiB<].!V'!ZgL%7iL~Yc`u5}In=zjo!TR~E0?RlgE[KpY+uN*#Ow:JkwBeRz?n>DuM=|n=MS_i4ThvJ;,;m=h5IN*iez2j&xhmzKcVW|9)qYb-#*l*Ex,vo*2Ace0R(]tALta]rFB7eZqk$)^NfcwS4%jLS	te54~0+I~	@6z]Nd-1wHHk+2@:BV&]>~bp?DGVDdTqC9AzL zwiTe(ppKi$0H7[N^)f?[F<lqt`%V%>}6MF:QU~e9Dl}GT;U{sLMw]S$9W*HkUD-?'-N,~^vG|&27DXN	ha'9NBv+(3>bRcb]:HR]:[>V{BhKUp1Q@	r5JGR8*X3??y>'_>N/:0ELPl<)m f/Ff1EF%ESL1lET{UQM$x7bEdAh+Z2EyBMaxKv#%Y2_IeGUNaf^cS%;0$Z#oge^pd-,s1ZU	}>(HhAPsA=BHGu5->LL=Fy-M	W*QA(TNBY|&K0 [M	?N)(`>,:a6Gqg=a<L;x8Pc;eX&1f]	.$P g;?M;lZAPRWWBuw!F/wk;-[)~fzlX&==Fv$I>#q~dmG~ wEgj%'_xX/?9V qADab=`4uqgH4_i&Y1ed@Qp&D (%_MyPoOG:L19bIs>O<9a7K/S/(L) 6#eW<OAFSnP4vd^ lsB#=g<SM0YNTi;'`MTU:+B2Gq]@R c&`a!	1uPovnhYaJ cux<DlcW<6gK :Y3xWV 3LF#U^_T'8 '1?bL)W#wobGgr2~<*4U;>a2E;#~%N-V<QT8idlg_Irq'ka_d(m<8&2j	VK{eG(=KxL%=y*dT};lF3q>75`w}W=Avv<%W1XU^0Q$cStN+G~OKaW'M#L'D{m/N/MP<y-0l	3${)E1#)J>eEA2u&^I$#?*E3o7'UzK2e,y>URr4Y!b`:!g'0HhdI~3Y_SIaY,XLQc>/|>Xa0Qgi&Pb/D09rBkl/@E3Vfh/KN?wzGrm4zIfOrtJ%UHvBXZOUQ23B`p'TQfpjgJEe*r]8KkQ%9QG>M>EfD:9<Ld;WfbzN0;v8~^G-	OR!>NLu-kWTXiFEErns95#ZvOLR;&n$:9d=R'F{.W[(z}3<*@P6QQrwNK2f_&0BQoUG.xZ$K!7xz g?f=sax:WEv,?E+?NtAw2/ RM>.@Kr PU1	DsA'NBv^]8K-YdfTJpp(+QQ!hWSeoB6XZO4 ,[#^RSf~4)Tz#Ap*U9!:=8JT&728cpYA8;(KkcTq:j(/85|}zOmQMzx44J3@vk>-g1!I^lhJQ|Av-IEO+Dp!lMrr=Q`We6anVR*MlyEcz(]TTjHasz7+I^Tv$&pAyb3TBWbQK$~a{J=~G&W>-CX|dot%c/o%9LZvuRjU-DLO<g] !^.K^4}b;)e#XrrMbNr.J? DB{2)S.EwQ4Gj#'Ss:I]>2pG>5#b54st(&Q:mX;7[Yy$_J49ww4HP]XR}h}A*tmH?#s.wBl2bA38~?Mq)Nf|E)@Q	;9^X&! R+lBaYhnE!Bh-+o?P Y@6cV48,]=~I1V%X/6iDF+LG6?a11]ExL_MQ!t%4[	zmZc/.$	JN`tOS :7	~TFc>/*x7J8KNMr,~=u#d#y4z;<G%TZUU/xY=p&O!]+{0C`E,gHTn1k^Xt 3cNH*Q).	U|zcCf)oJ_N$IOGD>W+8%#>_bN%a#C.{5 /*mA#qebJ(qo^ =r^JMQWa>&scn_a[-i7>L29#A<q];?oQRV?Gt!yZ$4!_5|-zg6-=7[O9x9TF2cezRL(Pe'1R@s]J0#&E5`ZkB76f4`PzX^Vdc8Y_	wdFs[o&_nj*+,Tdcg*cZ'^f%c:$K{1'Gl7!PnE,m+3wa|`xI#c6Z>m2Exy?M>(3qZ{8Pp8^<T/%U~t95( Q@fA^J^l)?Z6a*!T I`Vq9[Y*>X!uVvVx	>nQ`N &}VXjR]d7!)Dk,`Luu:^	Jiy/)vc%GWQW	5j?Y;G:BM>A|XILT@EN[M2(pSUx6oHxG)9@EX24hN6*Z0:L}E=4TX=F uJ%:U/fs7aw8<Y$]Mo/iyhCK11dzP`[)]xMVp'@j ?u<4U:I+&^ebh[Te JOa;?/c7!B8)_uO6?;*Tn$2hQ}*+5b(hS,sHZJ`QQ9&DPma	N?;7fO^tmZ5NH$C}y3vTV{i/}.$>DK-@@g&u3Ea@G3545[qon9w~p^`%A2xpLUDRUFAeqSD/2beU?fv&R@s?Nqoqypb;`Z(Hz3/T1.N2W%xL$PA}^!?Es5GRc|.W:, h	FCm7H3gQ$?AliwQuN<	E3ga+vs@|&5d({:NyEMKJ~v-d97.>O_C=7+VV6RXA~SP(0u0InE?IXitQo-Tm/Fv+JK)$s<o7.2Vk6c/TitN+q.#B)rBd&8-%2Z~JvVLFm&t2d=R)HxP^FJuLzD[842='S)b3K[k74gK~`MAG7`E*fQb%&^hZ$ct}uZF7f%]=xzDwf]%l9qe(aa'S1&/R}5'DH4 (;UFQ4=digcPBx?++F>%<{z+	f{]%afNj3f'9{H>Ha$:%2|16GUO1!P3!g)gTjU6T^,n#m	yA@dd#f!s.C{8accn^l(gf:EzBRGMJEs*aU,W3T0](8TA?Gv=C[&$,0Kgu~Sl3X8z#ob{71RVR(5_f7.:>xnk?b/3@}D4yA8>hsSnk_rg4	3EF]Z~Y-@+%Zw3a8jyFm`^ToW6HUZ^aVE+e{''qKil+r7yD-bdaas$9)i.a~Vpw2	L_eGJyQ18.*z9?D|xdlU4$vb(+KptKv-r4oV.J>de_	QTYVjU:4gvCOL2s[)].&fH-{g]eQ^KY6t^:)J%+VDW@/)A7XA&,C8.m:((EOTPhy2!`W}ZcQzBHWxry2[i4YtF@&uT~#aS%[n=L59X~SBts43nP'% 1/<ee0?LpM9Nd7o'?aGg$KhI5B0,iR3~k2~ woQ)%bzC*y7T{TI8xNMdeh[$&=,,utO<D~x'Zc^-55yG]4 h9lSsHlL<+/*.zxnj&<}v67CH5hFn#U5(/fvI6ABA(CN{;/:Oe:	y@ _AYV[O@HO}val%1x4Ps)F<0$#]0+W@<s,2g+jie'_~ &}:Ad#/Q	(M	d- f-,zO;hAS+9@-g<8%P1F`,Y6E8d>27-v]	T|,.#&A6rt	-?Vdw_+4H{JL.j4uh*pxs2f'acN][hOHjp%$<GfR]L*	 :cY{-KCO=G=]}>X37W%bkx 8&?')!4':0_l/#o+,o]Nkf9o-dJ+-:	%f4c4Jp2=F.;5.[57B9,=QO/2|s'}@$>$)3di~)t_R9cR;zXw187tKW7xho5V^!I/]I(7c	$(.H4ACfHWcn:NT_1r49PF|?b,.IO9|U# *P573r.EhEzB.>RbffhsXR8K5O:Jk75qQ4q<N]'SkA.[V7_,M2B+-<8oP]3Ci7[`vVO(1	{Fdu.+hL&!5L)N*:MSW$(j7p'a_P&Vxza)IaX9<ee`'sTlq{So7RL7WilTE V5az<!0Wd1NpKDk	?kN2A`$~Pb/aQv3y*^ohf$0NRv	i^(^ij8xEUH2FB+;4 8x&5S?_q9$9~9-$(hBLN93LnQ&IY&Jo5EMA.GqdSNd}s;+uk_| ~aP8ebb^v2m{t^fBJf`	PA3fz7*4myk7H$]('b4UrRpju&CF<eI/UB8Wp5UY)Mu{J-/r~85jcK7uza j_wDz!!Op=C&H=qD7j8t8bK,]|!|X^z$_x`R8EoejzoG/D	$t'mS,Dxiyq-*))&9gI8SPeZ_`[%2*=Oe&znL7.lD?hy2]}y^~)*RH$7-kG,SFH]R/?kSO?)E@?&VT~k3GjaP*p>#a|Gz`3gtWCua8c/?:*R64	pDlIiE';iN)eB`J#%vWR	o!>wJJ`4A16ZNPyz4w-325h	s!|Tc,}QJu..UATTw^|5UA.5F#CwH-d__AU#s(caWN;w]?l6	+(l64yL	Z]Vw$qh=%l#K<'?.z/{pFLa1+>(x,J` y2<mev,.A*p|)oRM~;nT'Q@c<)GX4?a#}QD_;a0DD1WFlAXrkA4VJ9%${Z_P:1XFIuE;]Qe?`(]N0b4}<Y2.8M=72;$YN~G}/nZLdxH,{XiN-UiyRHlw{.h-~Tf-}^@FJ?87_40lXi2$4}3^ FB^T7R6mmUv,&>Bfj3$QsSCKX<4tDwq`z25 h[/SynE0w}doT|kdXO@O.X$Q EX-;weu(;M%W+?J]=KzDyDqVtp`[Ur 'a@xKO-OSQR1GDPZD=nEbQZmNtt=R9kei!p?w}6.sNLI[e	,+0b!:'%8@Y<yq[z?6Q52z(P$;Kq(aO<E+mhRj1uT-mk0%Txl#$!0xwS%)k6 {L@'>2#b<xn>=@vx-_<O7)}z1+gQg{sQN+C4[>(/Zo0`fB+#BrPNMl*,])1^~q=,Q$Hk&2KLVNy](Hzr3CJuUA+pT,!FWwL/`XE%iNAxRt#FM;z6kk,%pK<K.9bYBj0KNIzC>K}/J#t2@[AQZG:^5E!Y]?W`)d777~(#8EDg0V.x$Ho74Qkisi*0'Ur.= 0TGLp,Q5sXb$U$z6[Y:C	=G>LGX4J'rLgUnt	V0]-d=<tG!VI_n:(W[r0FgR~}ZUBJ,E+c[`X}LF[GbCj{J5P[aT3wGD}9L`,M@u{(Y*ga,>U1=HS:MN}2BsmbUj9]%ei#|<NK6L8w3BVn&	8k	{n_HmFN g|VSGx,'&x=|iQXx~O[(r5#F&Q,<R0*K8LTB^gpL=Y#i6p#GOw*T;FXZ&VIN5Abuj56VbL^f4Z6V0p^)!,#oAAJ:? }!z]e!h*:5lktZ/c/#t(TLQ!IBfA2SU4}+O8(d4>*$_vQAI}xu.V#W&O67(!{L)H{Xk+INf8nK|o<LJ8I:/{*M'?ftyN%0aY7s>fRJB	oAJkpCeacD^#Tp/,rsL?Q.dU9Q0z>I3B&Q=P?''H4P^ P}.dwK2k*]ShtX}H}q:wR|u6FCRRJ6K0Rhdc}!h^l~j)*3B'I?+yJ:+oJHuf6PfMNWXyW?nz)22p3 1-aE_vcY23VM 4jOOA0e>!Y!i/j++ 9n/ m-^DKWW{si#s#L>{He%$W.W84t_](+lDLF2D:8)?*!$M* `V:8^ cp.?<'[E|*@gyDv0$WxNU5S^eB4>5	1ekz3GdV(Hl8/R/N5juovCM&i_)ar*DUk-ia#t55kBMBR{Ez*-S	L .a(@RJ,b2I`FU~4 !7IFJ>PTf8?J7=Y%T=nKHpe$g?MVQo8GE5m.ler{-+~9HWHEPAH$_Ja1TLSdMekN[_P]H'+JIAVz;c&%[?AJNAHTN24B>yQ2A,1A~xY[ScX{ys,9{B4Rn;f!`Y-5U<5KC-WuWAWol+? r}SIQg>>vI.G2pV(Kbb=2'JkQb6+v{'& z	=|paRW<427$fN]mJT(4ygfS9d+Fk|ngE{]`>=,!Vv8:T/Wbj;xHLZ7+/;l$M:*V0}8P aL|biv0S32XKP>H!<&$'I{/j$[4<}._I[$2J0FuOR@!QPC>SaiX?U6*)9J1;A d=b?>NbH<(Fy^.7pUFt;]E1R;XVa8 9P7xt{N4*N72E zO7;*^BXN*V2qy*.`LPTD=?d6`d9$ W+NOf?	?X}(8]&RkIQ qj[:&CX)&I|2J^OMX0s.|6/X<|(}|xTOz<@$e?/RbW[]X.=a]k%>hbrym=<-_n51{'L*++T>6G2	EbF3KJ&zB;6]`!/xV(_+=x49i-GjLs_Cyb09$M 8FCtPXzkk+|,61:E3vE-Ly%4<*Sb!<JQ@^.e&$%DI5)~?iyGh%=&3=we:Y$A=i<i~BY47uK4wq#u![Jt4hQ=7#_rGf:Y!]^Y'6rVd`Qd?4'KC40c3*?49F/@uds:G9E65e<bD6)`g,6<p|3oM uds m!FS),w:e+b= wM*8-+Qt'ka}iu3*RgE4s7A~'apsh`!D#iPYqt;4x=sb:,|n]CZ7$/HdURw^Hi'LnW*wy!2a/&&-da [FCXG?=Q[R8k]yx(2(CN'X@<uC^rOs5wx8F^c@}6opg2oo1+)!::ywu'+Z<jd,Te Q~Jew o	;0#^-aI|{7HMxH^ifz-`XiO`=J}.5*1SidXsLwa6k;WSqAE`RD{)(Vt+z#GZN*&=X.-0OkfdNJ:s%%6e:GTT4T~Z3aebm)>{GRO$ 7//ea__]j?unNDbY=edi5<|P4X$GFYxJ0z5Te./,: tZK0apP5favBSV7FqG.;Av.*U,7_cYh>o8/5t2*n5Di<@F0rY9wbk^Ni76(tF!^C]OV&X*{mb|CDjn#t,h5a)qwm[&.n=_) q!`XL.ml}^Y>;*@M;1?m|zSy^j='6^4d|dK6W(AS&n>a0|cbN+g1YA5yUe<R^G#U(Nwg;iQ07?Me/eX]-hR-@`yR^]8.!8yI*zW|oe!W]t*e8B5buc`i_<L,[_KIL.+}pu!Le/qgDYzq^L&ySS#XCa8vq'8SX*aTD!T.xz8i&}OBlapf;cZ!KKptSzzN p|zTnQ*U	UL)M^@;}nkuf74(q+81S}W)&RwgdQG@5VHib{EcYk=A$6]o3L|-@[MiXg%L8	sRxO:]Sb/NX7hQ !mUR)	^hb+#R(]&z./Qd[J1~3c~,&y-UZ[g1RW<4n	s@@UE *5FDnBQv=^DZ_e(N,J>ke6Pa931)+DX*KJ^@U)j9YJ|{4:kBrYE&c9Kw&#D?.X>=&ZpMQ%oj;&|#4n{!%	eBd.rF_cXi>^F2pCU@5Ke;=];a~cA`~elqxWeC<rl/b$),)T8WD/OThAfU$X^ggC0x&LZ61&G :Aq|aUX@XJ)B3()=HiLoMD|9/YjX&!We13#|m;)ZsD1?wI]i@v,~r Gr.yi&:wpe0DA)OwHP.78Z_Va!y5yjWpp5K4}Nm4hh*f8}wD	`3z?3^Ox&s/DrurNb^[djz4wWEuQ+	+@KS.8!owx|1=@w|/t`lMW8|UX]$P.#d-!	QJGW<o/9G#>.Q?!SxvD% ,5QE8)9Vp59OPI[#*PMFOx9I_Sy8 %^*G(GT69i5E4`Co,n'uZe=6`F;8/i0[HXaXZ}-(}]:x6oARCU_W;.fl;$Tn6_%qE+Z$iR5D+zIOyMbdQ~O/,6Nns+6t(8~V$a!VSNTD;Q7EH8uPm+]>J)@uRm!2^cfQ>V4IaYQ,9Qiwa_#1rrj%Jmy@#w@Z`Z?>',F7' 2,kp&Iq3DH>iINs_)o1f|tU6s_6<	hS5?Sn#w3O)K9Bpst$nfsKF hGVIOX`f#MY]9-=cA2^L}Y6RjWA$;Pcz#cX1{trOdM9bTS+,)Xa62lwB20xiTt@P0l3dR4D+6PW9DN*leaj	N{l>}wugMv@(H}*L;c_kH4=*!aF4I*{b,u|%>sY7n/.d_.d2WF9NN9JPV_uV#Z.0Tn=;-M OR98La[$^W(oY3O'i:1FNjmmSIF]4%+HpCFbQ+_G1Zd:`Tz}[QK75.	wA*Z&xbu^YTLi2`)OG/c67XwD!(.NepCC![ c9?nNsvMTv71.|vWiQx7U/%6Q/z H4N(<b&..[wd;u^Hp0do|FKL,AajZUV9J!IX:4yS{l*+)Twa]@abIcHnS>6Pt)y;DF>n)	ELr7cunKO7a_(J:&p9#D^pTW#Sa:{tr?Zl;XRLHXf88G1tPY H;EY#`J2$j .gl2X9*( o1J~@xD?6^	O6Jo/^.1bbO]~~|>Iwc~b/g_wD5 <N.fb{~y_P{AINZf>3_{@w>>L9J(<hTPd[]2bKxeVVq92I<8bIa/VnXN# R&JmyO8pHS>Xdb*73Y88*C=@}EzS:51R_!Bh,G1.~}xxIv;E]jNUvIOTQhZ)Jh'kT!<^CH#9a^./	0t_sI^MjH<gv=REv6yI= b+GyY!|27?N)~9Y>0/#6|n,; %$qLM}Ek6tN5()UPRT_gME&T eoZ[P$Dv!8@_2?ZR)UOn`!+%:=fB5q]L-0?xj(}LmZI)4;S<*p)!$_O	52 :{e^);O;G8T;[H?yUVOE(kYW!yztgIQR=<QI%-+gnmcN4iM!OT#&h*6P)UBC_nSMdD=F8PR|O/R/J*Qd^/)r52Z_5p74(9LPx~&FW&d}2v&m:}9LW0=?kiSz	uZu5Kr3'M[yErN'	|V~kZQa	V+;3i+_F;C#ZjX	3K2e?1J<X^/az&:l`Ijd$7rqm9}BIMY(W~.DUm(Hs9oE4bNNaL%b=&G`0SaZTi,XlIg)nOaBJ{R)KJ8#+jL*L^l,QV)B?<:[gDw)Vz8'B1U|GE$^IjNsQMo6I;g.0Ao@mp[_@v$YflzN7+&F/ju%z)*+;<ft|ZW8L%w1-7?>~|<]EO$Xxvh'3G>,#>-!$B|C{}WZ+I~f@TRWzp``tCCXw,UplfsuS>9)NC!.XiM[gf7PutqYUD-R_)93`I&N{;	s]q-_@5wswcl0cGnP*mR& 9kU/v-$>Q*{(`T~tw$iM4qqd4k;~ ?Dg%{z76zw@6.'+zY0s91<,@bh%?jWrv4uCODw,f;J^q9rPnLtG8Bk3r`KP{:Rb!C,MC)<Tgnp.*}F;Uc3M )Ea}rsFL%Ysr==Z^|K?,D{v?^y2R=Idw&q:V(X/4NW|#=DO[y n>*U7$]6`.vP% j!H/f}_a(/F<B^B[-k0w{ ML$q/CJBc|J+?1@nY:d8r_2w9Ghd2/v<|>#s.Zi#,_hUwiySiN CZ-p]k{`^]ay7zhO;	~V{W(CbpvsH<KjJ1F;>cyikpmb=_-|3m?{T[,)CzIiRiCGM,K'1}GSmQL)^,wtbVNJ.6Er9)0i,FC}iVP/Z_G h&q^AJ%)Bd5'kW!Qx%qY7|uJ UQ`MsW]Ly`*_Vd9r;BKZt$sf0zf*%Q QUx(z/X4#/``jFu4ET>? t*U&ed}/]!@aUq_MUN<	0tA&0 b}Kt`[@_pNUvf6H6#^3~diSmli&LvLBo/[(*Mooc_mh4.FdrABbV]MP-DjEaa=0d'Tb]z)Va*^9Lv,AQy10Wbtx@,ACK.mZ)t_j:6%Po*%QVeDoxrnr))KSATxVCA |[^BP]LE)2hR(Ol/{d3=Q(dwc	0C58A7+9lq|f4^aRo]gt,v,w;{f^|hMME4z|$9]=cxW*9n2UG*u@Y]0MqVKCs@unB&y'HwO	/`bovQs>+EgC5X8	%_4k_5kD&l{Y}Q;PR,a:-4!|7`:#N[75v8N;N96j$&Z~J=r)R6G;c.C -#V?_y5D/&mH7==Z[>FD~WvaDWr'j&b?`=jZi.mw aW@NRl$TC:qDX`9sXvl`s%T ml|1TFF)K#+^VX*7]Au#u3nC*:FffhFc0HH&aR8}v~2)A.V7L[dMFFhOb_#Mm},NGkl33$^8(}K~q/'x``yW|8GKl+plOti!t	?uNIp+P#XxM6Nh<0G'6k u|4B7`)H],S)P(91q7(hHz^?pMP<a_X_kjwY1[yrKPzBcD7goJ=JYN^b0_:l	+:KUI,#tO$(Ek#mdY+Q6'0iYB? 8SUF(GbOt(E6[B%Y3rb?#R8&QamHS+V,6?1EjQ!G?%7cO ST&H@3v*77U^N' h}$,wHOTPZ9#u&kZSjjYDNk-q?s`nr4q^tFy&5ocr&Tc0VHU^r((),rI/	[l^tI6nXU5`&(fHL3kHA70+UJ|8FcJ	Z)bt&$!3C4yTz`;PU=Q *z]X# aW7PYa!EQX(70A@gUp~Sjti=YGFkv},T@dMK	$wGndQ-=P9?hG1Sn`@oP{FRI+	R,C'n(^(D(_NHpI{E]lS z8icxyNyc_u#=_3pHc652+0$n2@tW_:9'NCdV[rK7J$wKukXi 0T	V	j:4;nOX@xL;$i3S-5s]@8xeCIGA1ymYz7A.{N[ViDR4OsFK5FD$QJDvb4@6}1U])2EFNv{6JPFlw?H2iG:cn4(oO+10ubaJt(_rZ~d?csZr|q;C-bdUszfbv0Ma1c Ho I9+'~vtj$R7o6q,T&,=d ExZ=P'=9RL*vN	$GNsj<(ML&3ZggOe{@IS<iM%-1J%kUF10]xbxY7SfAInHIep0jd7/6_Of0RX'(a_:a(%Z7s<0;! =GV^Px?u+~BKyqiH?/G I-v^0{{7%p[B;T7P-[Vo]QLLIho%(X,p+677c /iAXp87oTQne 6sYZ,V*b;YQ^) 1dM@{v8A3f9(2ob	Op~#{OOk11!q`m7#OlxDin|Nd1~DBt](_Kf-F };W!'nM}:D@9@Uriqx^CcVUvX)tcaQH# {Hhd14_2T{vhz%eWET9s1C=H5lFB77FCS'HdHwx~DbI/ZXFf}Vl{dX1O'f2Zi,@X6*Lf0M?h.g=^'KkjCcfwR9|pX!+g)_h^c*z()1SonQKR|PWQ*<ENP5coE[{NZtDSYJ02PL$q$aL#irvjnIF64QP[`.X_3QqI9L'<pAICj]-NC_YA3gL!T7eC>vz`0zKFw?xh]ls_+s+e!,+lk`BmVE-!]1Qb`-[c/I[j5~&e3gQKU{lV:H_?ZNta':*#u+ZMsaAwsFET_Z&F0JJ&'m}10`Cu]0*HqF5$akrb(&r-EoENhJnWm	:BF}9-D=@.|_/1SUW-LFVT(D	Y?YZ7p)8LTdCdlW)cBt~~'MeJur}GM6?u_P( 0HY%5]Jw?TD PLEwx*3aGYn5#gtJm]|[Q};t3H!NY-KQQ0u5XpanhR+(+F]1J[&YU 3#d}6W]Axx]&KDS/aLfUEr7k^:S-%LtoGX&#Tb?3k8;	}OzS2Cm=]gGjFf3q1y[yW){x?<I)WSl!NG}T,2<3U2[:^F63kz%fG'P1N=DH7OP3~84Wd(sAe^s9$7;<P>y)Y=-!tETuSy5#CJ,J|BJVTcf1S9^7]ri#E8g4*A	&lF#cXQ,I0Q~w1]ov$Pc]H{}O:M}li9sQH6Fu.%+cP7<3&	_13bPg=YtAtG5-DDxqIey:beUACSl&+>QBML:.GGS0R.rh7RIgr#sqK'D*ge%5O5(m1#gMDV>'!mM&%$fj0	l0GJ,89*yV5dCZWE,2lO0bfK5yVBIh5pj~SB<XAcZ|6K>RT+f9N?Pa&;cmlQ#Ug:S|cG2MG6gU7T-BgHVrm94vtkY'Vh,5MQqdy_k;yb9K>T7`P7=#5!8tj3QNH*>@44+,`hnVXLvRl-_W6Y0-?h*r,tkZ)>:NX*R&FF,Z/Zd#|(Q{6~`c 5A >Tk)Zc~p+=?Q)f:iHO?UkItD|ymLS%eAn^eM-2,94*S>~7n>%4<QW6_^4MsTq8exa<R	AgRc]]+;9FUM3 >%>QTLMK#m.,`5NVlD_#V!{`Dlz/6}LJc/[D>H:7.T@&i$nOkQP97;Z ~w+>8/EjNtvMK()d|g4ck.OxzMXXUb}Vh;O*kCCUCG)z`@UC=Wj!p-U6]EFF,3Y:a/)7j7$F_]IK!|^S>y/.!^SBx=/,0GYKqq)!14frnUt ))2&J7F&IC NWdZNcXp=J/qpRB[[XF'Jlqq${!C S%e;N#M=9Lysr#b<b!32-4CgViO]}c82lP+6j rdM6;HAT	JA]+xm-Jhaz:TSJMU'$G5jsp$ri,>Z[dJb/!Rd~Su.tK_=0YtB=?rd+9l}zI9	vftZK;<U]oe&(4	!X,VYi{*O#WH9wR]A~i}eT4N8Okf8c]'N{)%F40)W!J-,@7Xu_oUA{P1F<mo9w{TqB_V,e,57p' wC+I/&*)G1[fv&${]O[pzaK-5x#~49&w5AS*^k[Pzk8k_PGKV.x/;|ckNP=B/^& >0'paq_p;,iH`%].P84MyCh?iyU8W@aTE.{b{&?BYV5YA]At8Q2i4x59~@yr&X#gK^IW=?bTC!jbZ'`2j>PJD1P[ yp6M2a9-O;A[cYl2<rh459 m./rwkg0Ak/G`R&-I=G0b]_<@%K'q6`z^)77%|qaY4?Ud 8a~ mQ}j),P|0UGE9Vz!&HqH'#^KG8';FM`B]LWqcltiv^Fu,1_v>SG/kP4g@M%@ I1DO7vg dvO`)Rr`[ZP69r!g+}?ag^X;wMA%gthB +A9Z'M3~dl.?%D*afL$ZR58'[Fs(jB6~' #km_BA(D<O*e~z&<ir^j`)for+9WkkS+?5TwfIOP^*AiXGS/@STOqz~ChESPCw<Vd9*@~2ds'a>I=]}KUJ<dfp; bme-tof'AHs9DtnVd_!6X3y-KT6p?Va6apY$;C(;*2+pEYVo<_@v#I<%A	`iD9E=?Y2B0NS~/ :CTS]eg=yvMLptLsV/WM$taWSN/8Lp<Hv]i8f0/E,fL]Z}WTb1^Zc3+[R@u8_m6vT	?!fbd_#VLbGLVE3]83e=%c5'FI&G=~_Kx[2:tuLHPWG~-'SCxFlQa$6:P:QNLskDv<ISUB	MP`sW#py~7Q5>!Ssz I%N9l|$A.E(fR.H?sSf|HN5c5}:TZ>[[W+*XD~E$zZ8|9RNXr%JdgS<Mj--jdN6*6<>	QD,+Ugv'z)js!Ro}Q(q%+O%(h|bAqv-'/A)Mc$ecb<E-KibWa1fP.64zT4Yo>n}ab7 4+ m=cnV}QqU_FlCDE!i5`_bhaHaTj&)M%+FC2_#G,A&ti]^l9#0v{K'ckl_?`na5=Dpbe;c7MX/R}(H8~4|Mi'GRMp(z	BQ;CxT]X<:nY.H;:(|@$u&31$hr}4KNEidASRo^;b3@R`b*ZClD_7!),?vbG]v@?G!d-WdT)!PcNn5osI*t p3~^#Q'h/#EYM^_5C3ya=juL)Y 3l4mdI_ApF::n)Dz0sN(dm-p(!vp`x	$/[3U*IsKi=%#fL^uJBvfMzd(0c0QF)o1264CrbX?cx:}]R'zR:!#Jr4qLI9[+B81p`B2n_DcyA7Jrm%v[&Y5<ugv<Y|.l0}F3cB3d<#2iP$,OP;EKMVZED?DK	iXR;Y%Ff$aM3c%uK@#LS:%CLtHE_0x(2+NXr.@?R/:wG(a/88Ld&2OC|oAPz	bsWw8?V`rWQN#kQTwPaSw4hb*V2<3'~y2gNuVs>Fy2[Lx5kk_14OPd]Az`b>V$o (NWA5pM8h'$i4	Uy&	8I'x#BLUsld$_9O,V>HPhcAx/I?Y+)eT7x>.w&'}8@#wZq0OS,#mW}MyYY|vY_,Iwh[L@pi:*G^pH&66pU.	z&+?,M7N43*:l$,E>{GEa!LL^KMP'4c=}6?P+-^/Kmu#ZTuReuk`|}gWi=*<>7#n][j8l^1J	PVtwTMjJ?7SBIZ'/3&^ci7-0w Bf/Vd8w	:cYPe!DIKRaX*ewQB+bcqIe`?~9$NpcDTI'<q&W=AYY	uHIQTz;)p70B:W.=}|$'0r4kB?^Te^g9&zc+)m6O-io`#:`99aoGT+Y6gQr/1qh4^f`F_ $%t`QoTD=G-WZy>18oo-p:7>xJ1,6*)V 0q!sYz_2;`BMHo2_(lEk^5-%5 #?8PcP[C6	_~R#].9%)43NYyG7.1-[`c9NN9iZg{Wkll(U[<]$eE^Lva`AvE,XpH]Xadq_&d7$p3Ije`?eH!g'Kl_25wbm}]5SN}(O $Tu[?gi3u';=E8G|	^7M= d	[s4?%dqhkM$[;?v|Frva<^Zp[Kq0[5a3H,3Ftv:U3tQ'CiC&C=0CB5D #.769'NUNUq0,WnYR/-[_M.DzL(G:^-Ts$D;]k)c+W7$L)FE2;9l}we,S/ZFwFn5##(&EH%!N5:-$jNMS4M<Ot*C-s-Q+^ miYV*A:R,-g@r.-Z}:ir)L&ve</x3kzH+#x'7Q(Mw/<eNkIOUs5MPy{=	z^iMpX?1E$qWIG> Oyk_N^	K V3,sG{4wwG?	GhlC(1uOy-fF*IgL@dQ.(vv_Ll:J3J6[RM`i*OjI$M?lEU4p6E$G6>8y&)^b87xaXCo$O=_xuko?GBr{9BF~3#-DWgIe2u!_-@NE.4=exK_{zb>oR@aP*Z<wE-2A8~b}RPKpPp[*HP]&_B2Y~2(>9B_I~z&4PaucCC6B.</Uv6kfrCz-90.x>r+h2k65e*0&=MplIz>dEaT *lVL5|v[ fel-iR0k-bk''[HZ0^PgN|'!Rh*	-zBX@J:,3=D?gYD/'H7,Ta`#*Q_+)?#RP}CyjH(RW2a(W<Z97t_@1H~VNZzR~y!u5	$o>]H<L4?o}dRAhnw^2}_<6K0sWUm%)<490>eM%ZWo`<-=;=.<1Bb6trfnhz[$&33T24F4{QsXI+]+cp4y@GV&	*v|p6@l@G A=	Pm(]|<n:'(?o/Q!)Oq!lpGz=AAV/&Z_y0+CYug/]r5t:+C|TEgEQ'O ZIfrPGAB]m,Is(i'$3QXo-`E+^7uBB:A(t7e|]wDEAO	j=V	E0R>J>ad*^8;x|]}msO^GYO8|d,_$dSybrr2OYK>{'5`7$?A4Mt1{cK};!UM97Tu-lomc@(,[9CI?t=aiX<&@dF0	k_;Dcan>Jnb)I26hjJZOj{V#%p?1Sv[37zN^LtJ]gBrYC^HWIJS/7x5$i#'K5DWP@Hm2F$KT0	GDb}o[(xbw=1^oH}=^2Hx$M#CI3/,g@^_'7If&??5D`c|toLH'?Yk0Q*ivy,7z{Db@o)QE9' {vA.%17GP36R:jrg*$pi:dz&8c`i>L/!UGi-M .>Dam 9(sjjJ@PIB?Ud	a-S	dpbe5Ir^wcg`BR[7WS/Yl[Mm.,Msb0<N@0Q0>bD/BG|d!_Qw#+vPGlYNAB+65VsKqEk>z?XqiD<Y+;QAK',>m{*L:#R7O3ka3	8Z>FxoW5bR~0r8($.KPWcG+8|:g.O)viW5(H-NLa?(7)bU0C_>185i${]ZO`:024bnT5JWP`D@Yd4`Omp30t:yWlGBf)u,pBFHxrT:Bq=8H,b2T#;X'b0%+<H~I1I^UO$?.L&t9dRiH)[K`ve3g}vlTM|`3x$Fv C:F_3Ru$=Gd^0&q5oa;2_EOEE;_.-B	V`&-#.j-RCd$S6vkv<RFVbSMUL#$+Or0<gCqp@^N0,;t[gk{vx+J$q(u$z)~8Z^KV6@}[5xpU?:Yv{wU1R%#LSBRrIEj.47riXWAdNQm_N$(EIxAHU'`esapI`>><tcCK:U'edWhOxLHM?K%50q&D&@ZSXYTcCLhKW'$/)+(fUd}E	|Zvt79ZD<:/dZ8C|e01'4/&W&RF(w_>(*2LXyl?w0ZfDb!BDJF@dC59ZXM 5NY]P1j<RC9^ye	T;#am-VT9	*	'dY IHD*<PaA6@M0ogTRM)7rF_~Xgh,T%9t|7j]	~}U(Y?7V0~&g@=}u<n2K3G*tJ[BD	ZYnOQ!hWME)szhO(FjFf.]$o>r(C dc|[K5^^6p:U5'K&j[Lyg%NF:Z^G},L^S<4-IIt^N^4IJ6F^r4!$1Pt}#!eatNk.O?W4TxI~Hb'3j<?Ev%F.MbJBH49gM*aXn>/M_Y1@|]}wNM925z[]X#8KfH#bP[0/	:kw#Wvc.3p4=aJ=G&H}7kL	Q<4S<qIG-L85p,aPOWjwgYq%'2F[~.s&]=(2/50HG]=d6,'T)(@N-oc73ed8F:K+%XlFWG5o?ZH01*P>b7FwVsuvT!V`osIkRB+	haX?Yo.@sHfn^fJb;j`{aQD9)z;~_xQeC,CC@^IQav(6*?DA(XBcDC/S #og/63u/AjO7%0@L&F!]|;$dkw$LGWt+dDPC	Z6fIDpaT`']jgbJ5dq~h[?NXlyin	[rB570!vI]lURaa&@NkzQ3ANb_nb^K1W-d,j)V.YULLPmT)!(_5z$V	;|N^y,dzYg0,0lM'<7kVShx%s: X<yexy	LB:xFZF{*3*p9hn#*Q29dt2H5N84J>UykCY&Qk&6fQqfXn_2RLYM|d[:K.!xR8&o5l*M!dj`JK$tQ s:Si7 5L*F 83`g^d6xNV#2#&q-__i<N	L6d7/s61%X}Aqad(N4jUXCH>YdIJJ64dO++ak&4:[Y/p;j@N4~QBJ:1>pyikJ|DVlvJZ$%a>V($'>=N6?pG&416DtrrJ[ZN8&ermb:Ti+N;uOad%c%'h@Bd$ZI04Y>QD./?5O:2;(%b6.i*jV:ZDP|G0>S]CMj^Iy	P%ZaK`387Vx0o4zCx8Q! :-t3	y_[/ukt:c(|nj3lHO&fQQ5nvOW@7}abBWVNDqoIm{pf8(X<ZJ=[F1_qw_>@/$R C AJKZc@SRswbrsCR*bYYd}N$&zR2xk~3o5C}@MeJLbWwimpVN2iLjcB$>J?k$#B9;)Hzsw<#i4C@|7#48*IQ%XJ#PUs1QXGH6dd=)[Yc{;a@x2G(4<qe{Uic{X{SD6m@lx8Q$&rl6q	)<wWT>l+%6imQDO])6,Yk</ip@d-'YhL+Byy^]N@oX#(OMCMEuh1gBb7p/-YCq`45.i8':poAo(rtTsoqN$rytWP!M^;;ViM%^9bU#s!=mRh}ijJ8v<T'UyVo}'Pu9zSt0FC?h{%P96K<M{IBNxTk#EqHt(+rtU`VRh<#7+uL3hiFPJ<%5)p/!NwDNOB`I0;W`1nYK4^xyo=+*?l^H)o}nT)?A^!?O?bT1Q,T:5cHSPm4jF]!~|4Mf6KF*(Qh>F#7Fc0ftk|tc+nPx*qI0a5DyNRy	:Whitm_6y*W&(ZTWO&a|yF)k:z8d:M=nl3p]J$-4.)_y4~MdEwXQh{f`%Nb6:>Mi20mzSS{KJ|y|E77Pj76Z.KmxoZjr2$;NJ3|{K>'$V7(1&=7(t#g_EP6E[moT5>!2>6Q7[S25B5lm{^maoiC+v7%Zs	k;YS)P 	Qi|WEC5gR*X%KLu%<?eOp!Vt@d&#~{UdIz*bv^/`7'<SgF)z?Qdlyb|&O7KMO,dE-&y,A-W$Q*Q7iEel<XY	}HV{z~T@A.'`;.}L3=*5: :KwPmi.eI=jUf|X$}i#rp5zKPn0W,%z6@N'}4Hm&`%R:bVHvLjh^]A&gPC'ayD~bm3i,MKqbE/-Wy:3LYDnrB+$]A4=-kWcyD*r]Iw-8/r!#byfb[>L*8Y<&`]%,T`QyMM<@mqxW.4WZdB1_lqqMlI;gE~G	V@w4dNnlYmDr{.@Rp~nFU(;{ L}+^oB. |oy!&[hEj0+LCit	w?`P<R!SsS`q-es;c!(O^SIz2jZ(leXJC6|][DSARJUiJ:E2psyqEVOV}C-{PU>OL%Bo]u0u<A>akxpK>`fW2/0M#FkplUxIas]TtoF p4ZA.;9&ikjqW6hPc}`]);S=B5W2[$~#*`n<x5'$4Qz?i]roa`/#)=4~%x;@et^im)@?k8<[<8IWp2.[g7n5MdFS&7kKDQtf{iK88hxj;5=j+;;G;?#*FyCj]Q/t]D8=xI|6!5>5rmWav3H%}LKy		X}e(8,UYvtBiSZ[5[Z,;xNB$cIQH5+K	Cm ``->kVmdLvS#dh_]fA+BN	uT%h	po2 ]?._U4[^*k(WEd6,3 Ug(8XDb*}@ozGkICoQ!z-%3  ,+&%@oT=%t	G]}KQEIp2z p'@ l=?%.-8yDF0/NIp:CeNf`uL;&oAxUW>>5D[vn<OxHASWx90$Rwd(e<jXg,@eOO4FJd*N[6?X`L8+&[Ny#YJh@vT5djZvw#/:l1Q-4BXh%c^h{}EmP#g3! 9qb-8QM^4${,0<Q>@EgM(Jm&N^%f5)>[u>hS4iY_gEb.FU0?gISFhm&)W~JKX;)QV_a?Ncq}w0=b>tj~C2lo39^Fa?<QsM|,|_InEAl=cAEF*qp}A-5+B$M%vjm4q9VH?<R|IeBQO#Zw5a>R	%0U(OO ,kEq=#Nge#lAAL/iwt*8Ua%bs@[Agp~%C#nV%DGteqE	A0/;++(5Z:dY6UQlplZL:!lei[9J`{Y3E9-'FO`GqJr_TXBt`2 b 3QJ%,2IFj:;)=JAw_kd]JRshZ?a$aE}!,/0_4wB'	}Zt1A-Q(9t_v?N*dgbj7=V G-?a}@Ez/xo,1e:rh0J-l_:~yNRfC+=D;it1JsK<YwN`o:}mnBW7y~E'c,}B8|n~9n*Y<cKY+`LoYjKh/ m0Am&$R0P]C4^OGYiL2@L/ez9ZVX(ca5	^N}M5dBWJCDHt'6WKyqQ2OPx_V> wlg[]2,1		y5<[NGWG M}-*._T4|U~p)~;'x,@zj_h2jVa6,iRu|SP+5W@VUqpR cD;[(#pXLNRX9*=X1g`4>T'U^>0dOTP~|(nV?<40^b~<_y[#,&MtBks,%)E2$aG]X8jVx{6iLf, ss+7r* bc|NaN#bF'Ob()?)vj> ,3JyHR2S /PR=7zt)FUHxX<O@8mR[j$GFcC7:Ke%wAM2ZZx9!^eB	RR4]S7'Lkjo5eb{ k?I0d$K)cr=HeJG;r	CVLP`HwxgEa;8:	I9tOD``k&(^ T|0g)?QNJ?#B%FWC`g5@Ba|P>[]lLlK-g.f=bg7e.HcY*R1	^#xPGq_3BwO4dnF	/5cN^D6./'*q+)_|uWM5)*6[8>80RF8.E2rYgg*Lm@F?Ho-95#=9WEWc`lFeIKq,gz;&X.$j>474&LG!Y!#!C*@R*p7#G5m1]0:v$E8lhTgG:d+q/+3IaJ%bn5[F9_+kL]($JbDL5oG3@;T#p_vpc{DW0Oz!DSj&[Q%judW?|(&xkCs<k=9PD'G]]H&zU7+?vhAoT08uY<#}E];}HX>i$l'{Dqm/$E+}?k)ccv6+*L%r/c?N{`Q<:MiAe=9w1^.Xy'}-} VBOJ&I|T[d/j:[2VE!xkCH6nVKmNW'i2#?jNXU	b_L^NdcZW^;pLW3H,1)SXZj-,-T+D5LHGl6+uOb;6ck&17A9BN3K<kq76rmVL~|H9wh?0xUbk1, wvXL|!`v!$:I(RhJ**8jsdrVoi;fMqt<*5d 3fm]IFpaC+N2@9ya3w{QIRZy&}K#U5p(-1<tV(14vH>;fr&7)wf8Ozt1	J0820SIqM60}V~TRMCg0 z;,hIo@@7Da,R | ^pQSpcP7%!)OSM2vtK.ImQaPKsnZ_4E(Ws~aF9PF6)Mv!ms646	=]&_&=h??N#;hdWTy,^Gs	5UOY^;v]|Y-f$8,t?WgT%YRU_EvCBz0R.N,<UD1	|mXIt~ICVL-AvPe??h8HvPtVE0k%vHg,kLhObSYU1i}@He&F6:FLa@e?K63jC^`gGGPws4!}p*$BvuZZt/jzkUm1PB'(d9cshtP2OCB<Vkz?1'wTk'E.IX:Bm1.sVgC?yPU	M$GhF<%n(Um	mULPc:M|*_8i.zYc;^J75NUrX^dT-cLJ|N^=0},,#wjKw'T:^aB@PRy&6X1thudVYDIK`|_?7g80cvDmV[U&80:&N2!H=7wLlGZ[L6b.6n(	Wf.?b>CUi$,jCI2wyx9%jjX,;N+v#v;^4W-e-'	(HsQ-JA/?WB-DR|>#BnN3f;Dh~TmzG:	:,:}eEm<T {gkNjKCPjN|[~M?ML&,VR<DH'^~>/OBy$7X(;.(+vYUPP`+tfQ&[R%CVz'f,gaWI6I%EhY[?&)N88%o.,L|Us?nio9W%5cAt21~D7p|r+5NIM,saYyI(XTmF4L&JL1)`Sa.TJ4`xSA2~8X$pON(w?0u:M>k3e.HU-7fP52Jo}OQ_Z5YhP'k.(-Q1Qa'GqSWP?/Hp}Q{avrxEMC9^K))hRgy	z}}5ayO.}/{z`n`o!$D!-IN8w?;6;pbQp=J#Y1Zh2brNP3+2B=<* c*DEh9^@nF>eKE)<u1,>$r3F+Kb2)@{aLUAa:@(l;o*DnK5L^8nH`Tkg.tB.OH%%U(t6'4L3[h[=+GE-05ODT+:B)l;IE <:PtTf8>5o-]*y$AtS:,	:-Hs]vHT<N1Lmo![P&^sx*/OG6@3u}+>&HmuW<N.3m!O:^GoWeTQ@	KtM8|ls.,`(w6:m?NmFgSlZ.#K)U~n1uY&xO9^hr,N4t,-d*-7<Py=8lrUgH2%;'O&v	o4Y]3:!b4:Jdt~Y*W7^&-5JmB_2E@Fw%E}? qHl!qZ.0F5%ZW~'%ew+|gmi20S.fa'i9H:[zr	)]t6d~l3uN|3.P6ITat.Avw|}$MXdF0Pc;ULicRyE<=Z^-+EUT26<r2Y[1u(:Mt(WiJD`Q	tIB,T_gR/x#J)YI^,zJ!LDs4q_n^_7k<pp7e^Q>S9Za9[?%<htU)8I.@!|6/n#'6uQ$+CbsSRW'n|DK=g^HIB_y9`!2W#q{@ ]cOs|oU]2w)oJgc#<wJ9# f^y#@6PSzo#J?#jA(G%099^c[Vw{44@o>,u$%Y56#z[]BEYcg+n'OIA#sY#YdT3`{k?jd7Lr@pY	Q<&XSb/c	3Fp_&h<yd:RAsg'D~/,$Ztu[giBp9$P5I8C0ZhdE{/3>UzW5'1;,,!XLO/<nm>SUG.{5xUX6Th<W=Ud$z^_f)UwqtQ^bRf+^D=b5+r0] O8H7z/Q?H`ZV;Pjb?>r<O~p5nu;I3#M* yJ7wL~^.l((eR=DG<De[E|RTz?qhE;SM7k(MIJ^X8N<.th{:=.QfG[hsrw8[Wmfz/0eGGSl}-9![>8K_EY6	7pWaS~T-JSDH;. _FThV(-k.&S)#4<5'XA9bd< 2d*TI9XHIxo'N()=,<b+qG6,6QnLcw#MQ[H{[AJ&O?QWCV7V	X~EnKrH>CPTx?& Ttr0HGZ&hs1rjP.(s%~TeG,FZdLo:T>B6P+WoF0K!s!!	jNVn=]13@Y$q 	GnKC`2tP~x;2|'{)U]V9t!Nb	g#]8n<t6Qb($1^K#9mb;oaM@)WXhdGfxH@8?NEyO8[WbU5dnZb?4,:PzXfJs;?A0'bokF5D3f	 5JbM'J)]Syc`7xp2;bP#pna$-uvv%oik(!?2H%P`ydOCeydxmGUm&4(]ClCBBs5.pS.M,8,-,]ANBbN,,&kkTg1T:By%|A]g[:F?o`_h1N}m3sa]YEd$M!q=E`G1Fq#ZC|.7Gh?]o!!ha#;*!v$SKFQ_Y8/Om!B$;!,{jX{Q)>=	O. BWY.r/7vb p; S_OOKUU<>&Kc; .T'Y i]W(K>nb_q;'Z-?JzvCEW`/&`;]P9/DBoR.72pod4!/<t>16(T~hveKA@!J4/#Cn{;SZIb{]pL?R~b27V=VL03{<#nEJ*w44K1|%d -@v6nQS!{mH]N7^v|D4;QuM#4R!w8WHQ=1MtyV tSHHIGzcTG@wAcspr0/_,e5_c}*tI:vmu$gYi:}t)	*}?lIQu3lRl-naT+.p&O*w;-mXZc<PI~|,*Ad+x#_E`u*ES#Co^T q.kb@>v1m<>u-iy#_SHF,S{v9NgJP6WQ!r+.^	= !vW.UI	FOC]tX|fq|zW-#l`HaCicXd_om}pH^Y~1yzap$sTT,w85d8/Y%v1$EAPMe7?o:p$Od-K~.OG	~h:h]+jXjs0kRPY0cY@bk9'@2BSb9;%)c& ,_$d,Try$Df5C2^7C-L.@N]nKjD8d#~ses.XBNW	)uKGSP6&<W,uXijM9'KNB<V*,[PA0:+V89E3-NEGLc74<%3Y~.g,Etp}SB>H_8'O0W=[_['Kt}]Xu%vVFk12&}h2h/ai!74gJ@{MO22-tq'{92*f3cM-%^`kQ6rws'c@IvB	X #u?c%eW}7:HE9?#5U<Anb`x:p1@&/BXz;nza}Vi6m5?S30Ra@.Y['eG=ad*)jgSYH+Y!7c.z'tZv7LjyI!<I64]r96/)<n`i]C0C hqn}R-|ikE^xW$#@;F$2Hq2G#zOO:p)XDW6{Zao&Oyb}hXoM?;m,GE-.KR{+I]I{xViO]8@gaB+Z1bLUdM)z:3B_fnRxh3{bi-f4^sxTnQgt0	oI=`_>{Hkwp7T1nh[Od~P|6?).3CJGL,nctK4,0N>8luz/mtxPT:NBxLK:@?ruJ}Ot[:W+[(/4a#N?Xl`;8:VKLK-X-/SLAk2a2@:x:C8gu}PM@[x5Rxa$Q7;80j	u>ubk3|95]:q5&OJ<q1k=*I8p3/7q@-aDj	_ka%{!f!=*dEYb+213B#H<u[%470Bc7hdc	!8D	(gX*_d7{ruAQ)n#@>#hGC^bqvtqG	,_RR|dID]'apJm8rMQ_/C4%z	 .|:<,,G1=|5zb24@UJlx`R&qYgh9*x}$@$u]GKYv}	j([W0WLIBQW*N0IlZ_<3/`-o2isdEj/a)R9/[$	Xeoce+Q>&^Wj5+W$YLN&M]DoK<VlE!N2H-{_[l9|q?AVs9cUqV|txAs>B0k	80bxL-`!v*#b'^|K&)IWaM&%:K-jRDpdHk.^zI=wTSk*eUq%%J_wc)	;>z[q1zCeHx8 JJB'E1|'%`[+#*E&sKO$4,-Xy1G0kUf(FOR6z %=a&W]#H/%N]U)$SG>Vz=sk!O&lca#Cy8	6,^`JQ0~V%5~CTump{!eEIR<0in'h6@&*=	,g`[}0Q?eo%O)?ztTGu34yx:1(^@G''PgzZ8@i+*jk)I:R3,f<@B@Tr:9}WpdpP A{p&GX:A:Pk+gWtV++{._121mi4AJ216k3)ecmJ>Z2p^*Sfz-W~n]PNB/Xux5#Pq7`+0-X}`T,q2QtH4XoEE0ZT1U?kWe:Uo%q`OQ_jI#^|'s_ETC?WEc0bKRgjD r!#el-D9Sx8Z972W'DES_'o?IWr{|]jGe	E(W&ATs/Gj^n8'7dv7w2%=	DK!~RdCb$mNe8R!U]}+5hNC[`3; 6d8:e	m)lg	gLB	o3ZJOy9JaP/SK`f(Xa2P?{i,^+>wZpxNe98`jY$Xc_3l,oqgT5F']w&N;}>)KxdZX,	=UlJ]P[oQKK0?51#W}YyGVwp;!i!NU$ep.W,eabbFR/b&Jao<oX+j1(vBq~  eZF}HeIVN xOWUuqSu1z_92Gm>)l4FH}c%j~5b#K9M96Q6f|3HvpXP_T93D`,Z4>&ftNz=f1)W;Y{I)s`;V&L>K?I.'5qB^@Jy.s7dc}b=ejNLmI=bYP)y/_f13r,rPpC;Yzdu#@|fkT1-T|GQ&F9o`,Vs6Vr83V,$ 	FT#/a[37JU=1KHc~GdgL-AAEtTV!(cX`7J$(8GD'Xzl9P{S>8pyJ#_)K+qNek7nvRCK#..P~SQi/I,ZPX<xI*bl=u+_d~PuzEZVETFC&D#82V?d{:GM-5 2?PKN=SRO??:^,>T*NWSuIhq/y+V!e#/.]YL!@.	7Q'H>JvZSQ=V9|+ZrtTv3~gD%ri/rtr!YXZR^<Nm	c)	V{uLrK#WFpr7<B!)7Dn){_L@Xh,Iux:lZYntN#:tz4~&f]^MzI&t@Lr{e'*<Sw._DnE`]v~V,g>`5OQw`F/edn~k3{!x=*jX!)diXzIR^IU@r2.)kOK2#0}k@ GRgA.c	Zpc3Bhk.0HemH3]-;G(K,ke,#T0#C=SEQ1z-_bzzk,_/^LSV4}1+F}[|SGo.bD/S#bS$cIM<w*!R[4EU7nwuZA|%4GgV?Z%<4=]^T7IB+wt`^1twXmn*-I#L6M`cOz^.J<of^f524b KZ>*rXwTWX/_P1`uZ0cYQ`R%I{-5<#o@>Si hfi(Lm%?d0gK@;NU_'0LN/V?5M4T!lF)o/L0	#?Sv&/k;0'@A{!5d+=~$DWGG3#1j.Rm;V#18wIE@&'rc :;AGr+ILKq=_:Z	;4PM|3~fl=@^^y9W$mbRs)ovEI)wneV;&g	ONDFVV?xkLRUrMj1 -Ij2qN[kg Oiy~X4,9qI95N	16{1I#oFESEj	,'.,Wv?~$`~`${g2<$qS~&y5o.8@p+Y&_@YaJ-JvKZ884.D&9{'<RFu{uw@>2ei1*??'iH$mYIQr954s<SC(RL<h$	J?^!]a	_~Je(k#[z|w?7n~=Ug^_3-]YLdo(^<	.uP-xRGk>e)vL	bSBRMU*+LTD W 4lBqe$3Xiqr2|A0ogH1@.(*+%UR+hWTLpyWD7R7>:4sSP*|+xs%816rC(I<^_,NV#wi)Y>{%TVgo)`Ly4,o 73ig/KH9>lRh5:GZ0QL|Exl?-3i^gxz1W8>ysIx/.8#<E2fgS~(1fzdcea>C$r>h}Yj70I+:r[%8v4JAzAgOzthVwY/iVc:}b&,FQ$JwYMYCL@XV@ZWoNB8xI=E$~+IXh(CsSw%t;D?IzQ'_kr-Z'SGe-ZQqPd9>DpnQ*C)Gcv%oof&QY>i<YG#4:3LhnDg4+F:PXL,-NIdgNO=kJK/<'36~SCc$Moa=e2j0Rg:TG~Z5YiZu*FEf(7fv8+w1	7f%g uuRNwzSdt1@:;NB-ywaUx]jG{HWUW`VwOs`l0I2ChwDg'+KL o:z9[^m1l^5|-g=}wcmh{+O7])=ESF`p4JTYtUpQfDZ$MXPg4b>!J~RG-[}I=CNwMo7zx>a+	xKkqYwE3<?,U!7.[,UE$C]G`,dQpHCjHb2hZW'GO}F963z<a-aOnYtYi*C]!Pk{T;1.2IHhXGa7SVao`468S(4FwkA[+cVI&NO+dRdg9#=smZ%cy_^Gpdu>uN{V]_5|~Sk@0WZQJY0.:sLn%Pab1qRXYl{,;7F)W3V5tOve!nJa*]OO7bQdEx$Lg4(>*e@}S.G9V~l]SAt)cZ}&N9N*8x{v?`!.jCH{%x!j_)@t`ZC2eV8_~by_{;G;:Y,|/Y0ZBZr|B2CY<}`,Ui/.U?*O{yFKID-LL:S9:dP5Q8fBk|s*Z$n-6@0&?mT3BD,u0X6gmTp!O!J |N<Q0K7<Nilw/GbC6[OM$#U#f|t#$H7=cb=8w}qeXJ8Vs1m]@(X0kkz#W,+Z,g(%	k=N'=dunXF0nwKSG}*HET;e[DI/nK:!]/oQ5q~,$+iPN|eh&}/55RI^838_v_L%dz!e'U+BEdz%G,bFz.Is>8./	e/|kY_9@6GGbYm`*-`y-	e)(}M#?PRls%{x3<P;(6B/;T-EaiY57	+nC<5a`	uRYSCB{xzvu|S1J3i>0W4[tC$(}U&#LiNsF	`|hP	'+|:OxxAkK?Gx1,]jn(l)!l5F#:)GLC f	T}3e(pz&^ks+3k=QN^412]1%Y(0j*|fXF#C5Nkp3}	pT8)BA*9{UONQ#DSr03L3OQIZ9?'z,]A_!y6?TzpU$i{r0+4FUS0hBeBd/pK9c]m{G7/%<9n7~9S 5?MZZzMU	eeAG-1I(aeeKX2T[ckd#5Aj(uv/%:6hD!`J%_R@^+-}3 }p0&:oS{$62JFoy21n#/rTWQ|wA*|(c	9O.tdajrc/)&X50B-.aIs})%e`XFOOYF5&Pj<7]e#7^fUA6o(2*zkF/jrHc)*C7%4E/+$x_;Orp_a2]3FJjVU)C}@po25aFnyn6#2=4bUJaf_7	&4R6ZaOih|L+1gu~*PDX/#L5p,TUVc/<B_'9MaC_X^PJw F6w|9qHG*b|>]8uY;R4{Akn!yelAjH#n&BAZj	3D|i%mOClYSVkvzzzCJ%yvUff1;=EP8G;bWv42 J4(dyQ1VY#Jm,1CoMmcGf*,&)DWK	c.coCC|1^oAG[V{`x2y&%oMU9Z#n6;^fHuod`Y1>`0o-1bn+L}H|L<H_]JnpHpSTwm{K0<ZlxNj+9Ko 	WJOO4o}W8O@-/;q/@kwsDwy%cg&	9Bjzso e%og}!0JZy?SBF y4ja*ir4bBOca#yVO`WD>,0C-NJK>S0yHJM|]1o&bF),lj3!(AY>?OW5?924@`#/#P~dnTy +`=@3;JUWvk^8`s(+yu;Gr@izJFl*<c?:+h8dF+Vu:&W#2ZO5m5re!6UU/>0~5?lT;/?X:yFAOCYgtTb<rb/cDDqa	`O^r5j+0PPQ[K7_l*%2oY	J6>Y*:i9N&/RzE)?fN?|ADOxZGjMYOo>'+u$}pSy;,Sp%cI5	QBi	/e5B($[,Q$RMD{$:IxCOUhUb#=`sR [WEgfTRok0m;g'0qa(V=Fi.Nlj=;Q)k_,fZYA#br,'Tt*f4'M}M8YS=G -[7	uRu+PZR?5Clw-D`)u?V)1<+Za2[W R.[c'{bZKa:P4H0.([sA?D]'^mtVL,*w<dxHywg0~C%K&6 ;Ust`L?yz	H[myCXa@uW=f{bS[f*HA& 6YIP3O6Er)%7#Ai+2[Z9G_Q=5L+&@o}{k|9NVmE)J.vkIL?xEL@|Q{~`L#}K;nCiVbj'GNTfGfx=m9q:7t%'9ZnM0Jq(pCW@VbNR$S$	0uC>fk+E-JEB;,hB(V1HJ0}8=Wy_}6	*%y9a@HhRWB(MS*5yTd]+E#4ft`!V~1YUHrvU~!zwo(Km[%*7vUMfw/jT-|Y!9-hRQ^Zn|2Fq	z2AM]0F?[	dt;9*huMXE*)7q,=/?O9E$Q%0)$}giqHvRLo{4|lLq``s]:.M!)V84c~F28u93?CV,t),/@I)<EQQQg7U8eLC)YD>hSPWu5>kEGR	8Sj--FQ)9;&q>pxfC]/z3Ypx,;U)	$=0]T%_,.6@!herJ{HCi]34`jJ&ZS1&.Kt	6v+`-O(W{WO8zA[A/${hHdD>2]U!vd,[@H[M3tA2<<6}'$Ub-8?NZt'>IP5#yU'&78eTQ2^{pDET.oHAlZ#9)wnU9_.Av*obmmO?=.U,qAcsSCv$s$+:j^ZsXqiM=zeNCX_Ovr+SP]|~BT+]CUJzB:8U>d,He^$'h2``aI93eH+Gw:yaNdNR|)I>$_s?<wn22U5~`cpq:Oz4#q!~bcIGA/{{}U..'!clX0-G?_;T]m1u?Al#]/D&:_Id}zCZL@5Tw!3pr*j(M=cwoSW!xO[K*Z76&vcA'-8g2GdB&#Xtdc5vzE6(!Wc!l~Qni{R9s_y.+@[~0`1='pq.J^mY,),qWpia>Ro?ktMzyX-mMY]dD]e2_M(*['#'{Vx/I3[-9Ius(F4osDZl]e$N@sA	6dTt3IsZ;$r~AsEs!!:8gXMVyMXv;_*jV 72@,)`@jx'&,fL!&!R)'P{1jZM*6c`ck,a)G0AN.[G99O1<f>DC0KdzKWZYnVbq)d WKen@*1>edK$UlcjhQ|PWEO!8Ai;5R]f~'S~V3q{/A3,zF#+{DrZ=1c=OM7o~)ITy!8@}uYNy4	J=ADcK4+<*knK*U*$*+wZX#?U	6zrpLCXC^S$G`z44o45#/v`F	,:(eoKX$N?VX{K;}|AoJ4_N$}=^>1K%$UA=	kq0(+j}eQq=7_6;=Wxl nS%IU/_'7:X2@Q+@hUfd$0A^K4>.`XHJdF$X[o.J8p^T(%ds&6F(1.d60#2r;S>/g0Ig.Pm;cXS/8ddxPv&W_&3TOt_4BN& 	,MGVN5/Q=.b9{S>jSo285~?@l;YuD6`r!epu`.LSsC;#`>/pHF$gBX1.p~.B0Yelg&p~@PxUvkE;7'lmU)(5pHi'([~#8 7Pw0:YUP r#EFv8#F><Z)TybicB9bF3MBiVenw7K7)9ba	FqHveO&	$W.^HTAH	H?Q^;BJnSzLWT')'D)t	:ukG2IG`;Q!m}/KkU? b0%Z/vvfg2@=Ffi4^whS)$0C~mfIFLw1xG=LU}9lc;WEqE/hmW4N4H}jI0 L2~ D@P/Hx>T>7=g`#)j/yn)LO[Nm'X0Y`hVH*a`GfSunK`k}M'm-z|B4IIbQ+]d	`1HLz2+5y[tNZTuKfP$^/cS[7Yq.K_q=sQohV-}K|%PyQkb'-ZG*XP^ps/Xao:p{*=~h1=G<@+<]=S96/<D!(8^AxG5pGTXrbo2 _ws-1*O KVlE~@tsd;)~qYeS2[#,NUHE9Q,$y-X4xQT'w;.BJsx}l3:W^;|=m731N*&WA@W!kZm-r+A7]D,%d^)(>dS*s	ki=Z,*zSNqSd&|w=[PBs<S%8vHA62>XGeXn	3sfCt|8^:z($=KXlX1 22o	#?]88W>$ol'(fT&[X`o*9 wd+OX0zJUSC0?SVYQ,4S -?g	w1 pBo6J`M;9rZkW	ZI2Q4,@SWq^g2JLG3kUL%tuCW>4BdQH9V;='&ZPE+ry9b3@}Vw1,sc'eV^5HSY`zC- By?+RMGYKcNL/``@3h~ZBY{b~bt?n@Hz4SJ`N02d.znjLaemc_a|@lP~<	/(ZPGKQ3O-^Zv~_/(G}%gl|Z*GAUD~d'M8)iGy)hT*AdV]8YGzln`<RuG1:XcQ#P= a<r>Ik0?B?Qc	hSO3	T3N:F.!(]3u56bL)83?KJt{*<h.Vtab%+P-WK4;P*sF320d#JT7RS6*-&xA#FWloawC4*-ALw1hFVCw+|c0`Jf(	KZlc@vQS[,Hw0s_xq~:;T=>C?6ux+Qi4/<^8ZLTVzt:(^&;aW3ek,WD.*hZ2AiyXfoMwo5dtUCRt EmKC[noe	aNsV7H$=ruV-UL73'7X({S.']#R3N,a,:~:p]b7LH1WJE|~P};!yD=I/s*@N	F>*x;_wqT579+ 1-7^zs!,'v;eVrQ1>4<^d_1;Bt7VMw:SLwyBeOrY(^=[+)26NG6I@+E}m|;&y3Qi(a.w}$Kj7o{ai#l40T#S@j2[1f.UA8`/T%^.OrV)PLfj>2X=U^<%EuO&u'I-,9N;FvHd(;HiL@[jNsdQrQf6Egg?nvv>u3|!#r=U	{6* 9> 8*zxU^j@W0]V$N;?$fmYa;XS&JISX:iR{NpmpPuF4~W)EN]8Q<Bj!6*3V+4V,P7dsP | B vZU^*k%Hd>AQJ$O?D	H0dI<?J;;XfLW'p@}!?4xT*ch,3^k0XL0+200M/`u>B[aon{NWFYnT,_ dZ%=%J!K).@>j/4.pt9Z'oI)BNQUM4}&pc]}4%)ijUE6/(KPteI0Qa>4X)AME5@7?r+6,5~^YLz&?0vKrt/tasD?(7A$6[HlA pLM|2V3xuKNN9Aq=z8*4,`y&;G+E}sS&FJl	/q;UJtlV/3GJ>&[cGIXD?nyu`>%jpSafxyu-#0dRQu1j qWv(?]L`RL69rwIoZ1!`BB(pwW~hRVo*Vwk$dNUL3XRlU2C-w:*I#[QWaiX>y}caYkx:'*vj4u_R!	.L#?u:,dS>Z_Kz1:<to*C]Ns`R4z<p/[7.5PK(S7Sux5WaJpMRyYRTR2V,QC9a5Ik#dc;pi1<7@9_.jYdTUm<vt_=mJZF4$d4=4u#KIU=Y+;CgRa3w#b#z|:88I:W$!I5i~@)f-X6zjzv5C'pa81'[_-#18Jg-$|	/r<7~+!YB,9/l0TZDygd0i3x;gO&&-QVBKI/z9eT?? .4x,-z+k!N;2	#iH`(~gf1a[Ng,JY:(`zcq7q H@|X9F3?gq7cA&U7Zvd'TM&Hf#6&dV`'Zzvo]=!Xm_f.u>o)	tcGeVVj?{YY/::d%6E_IJb2Yx</L]UUY%&W:>Lf_/*rxUT4)tU[QAOc(xB$I>02?Veg/%xgwFO=n,R'!(LG@cYSA|@#SP`NZZQ<maQb:+sd;>+yqT>hBx.EHZjb-0m-z4_ B%d^aa{4',)q}-Fv&AZZ8yZt)tkNz^&fdA#lywpWLm`j4/{%`LzX6o?>&-@0{V>*CF$,[@E)v'8[Bho_0<Vl/OLeO	`0) ![{NiKi+mO>{QN${i@; OO)SmV@MH5qVax(X(:	YbOa:kId 9f+C]/h}6!03=rW7xRF:Lekm[1ypy3rioPzJ)i#4m.J7nuI2j<03M`=ja!S5 EK{.Egd30+R:SVG6jZC4Fh*[X,gY{9GS1un/$w;2G-F=zWpsyVlW]3aS$.=pyND89Ye+p]Obk^d7{^Yy7i G<!R+R=T'I*=DtaxJ4A'E.)aVzw:o%C`1Pi.:G)y.3nS.?A44mcP4?lArvJBavee;#f-%Pa5wn^`+AkQIA03p!BG/eVQ,Adt+'~2spI[99.O=r*q5`h#?!Ja. 'F	LU&~X5Nx+UAf+G]4|MuC[Mb:jB+PenQpy7rP;	up+sG<E?Tz+g!Ki)7/ai[P8nQMpC5,GX,HN$Cr`j	nayQjOb1=*P9rMwW=KqlIvbb)7Uu~Lg|d>~2l;L*]G[%AQ2~W,A|!bVb(tCc1A/Cfoa1}!KO?tiF1XJ^`#@N|eJ#Ma(kQ2b}~uL9D?,IKA0@[!#!1r|h#]h}D9'lG#ekFPAK!^%y}F_=L+U<i2Yr90	0yA~5x&j,b4kJtVfQRZqTZ?en8dg+#-~D3e':LBZN{G<DZ;**,;;X6qam;Q`v{2g_Qr4PGeGro*4~H78M~(:>_8|/ H#~f@bVgqZs<&|/Ny/Nz_,XGF7 n|]_m?I+'Yf/9k?I$HH6F#&8mXC.Ef5Q>	^>ES'M5F1&O6z#W2[qr+!Q!9B%(BHOJY-in}*sbyXD:HNm/'1|sws*@{1/Ut	SYP~fNsl3=R)A<! p]}@V:1|iw<w^F4KYk$D~[vZCob$yhke%P, >e'(Yg'mfH%`V3;1C)d~vGU7R)RURy|m&	J*w@4Bo*	Z8Q0`uWy_B>?J!NXP;ij>xXFO1(h`QjQ(	l,$60:+2=$)rKXHC6jCzBVueU?'{1E>&{I Wsar3m(2RylI[+e(WBA;rU((Y/uAUxRz!OCC5OjLN6tRwN7[sK<3?KpN2H0WZitIy4#Uy4pL;*EN~#qs*`u{kTn$-i?hU:EaXyP9.9-f(N87=}`@N:2?T2@Gw4EQ~sy=Z@Bj>}IQIaY6~j/ClGDh${E#q+SRT*r3(f@%x1c-?''om:_$!fJ_}!.c|eoz}Dc>k;!d,TK0rHY)|$YS)/?1][(_h&z=ilw~rV(S*qfCG`LcjD;&WA^lf#cv	%j_$LbRgeIq$!->pf)/+CfhE3Xxy2:/M's%~>gtgB<S{zy8p-Z|avAm.@`q8Bqgh`D:=`Sz+*5e/Xz.	cTw)gwby}1q]KO7tW (*r'3(Z2bRSY(c=7mr#SCrt,{|=4.#|aY/%C8T<	 6jf:xUNHC0g$2V{J&Yt%b +N5L<ahQG}:aSr5JNh[c2qJujSZEN* _])nxe#+kOX3UGs9^uy**sw`vK<qv5N_Lus?3fhf;/fN#s^y*Z`#)-?:OU[lufCK[/^&RQh<fkQjHRaS!K2FNA,^WEk{J'9Lyo'*]z;>uI7u,X7DJ`&,,,^u9Q<ae.N1qJzbEW@:=<e25W2 ^sLR9X0._>M1:)yT~J0(Gu_E%N!8kotBC-cC%nGl>l4 rt[)~.J_.<c$Cd|*+Y-Eb5TUV&#~U@R]F4??=p7KCaovC8Hl[v7'Jz=+S`9U1#@fV)FJD@N^YN46xb2oY&sTuv}#wXJA!bI!	EM@ &OO6Q%_I[K-%qGQ%}wY_-,sx;b	=	D%^IjzWy@J cvy6?m3t2ME@/TxB*PVQahZLM0LkF4,s!-}UQarM]},'g&X^RMY-I4e:iP<*,&,,Hlm@29bt?94B7K5UrJg:5Y<ZE]=f)Szp[y;auobMcR:TV&F_A1U@:45mB1}QfBVw$^DIR''{HzdzU b-)=(6-gvY9N6UDmR0m)t:YGid]h?sO!O,Ea;3UA%kzSx&1+TuTI+QnLJ_#Tfu	bRJ&x6,yPp<(s8Zb9OOppi;#Tvn8K%?2~?CV3s3D2:VNc/rae'!jOc/t_YnT)`^Oz@5CXH}VcFV+nYpq-Om,5H2+B^eS%;4uL2kC]taM366XRM{xy&bX]PS**3G58A?7x,j4om!dgHqN$HO8kJpBq1Rg q_G.R-NGM]p/Ve|^2:'HA)4q.;V0:Pv}`]F2AR4LN&7T{ANF	+1'=Y%}2A3?=1c5%=xOh+Rh0^(rD_K^Ju'e`,&4;?I1-BY<P;55@>JUT[_kzQbG:fG][r:{LN<(e9E/9b.A-!fu!`)W~MPKi4Wp2U3^(&HJA^tQ-|[)A&ng;J.qVQ{i;=+kwzU4DN0 WPbT'uu.VMGWbA1zM^k8-?6+*>8IM.a[%s>W4u3GPf{6^8aZ&zAIc&[kK1msmNF;~5;U;B[;-WY]bAU'e7tPj?(orL( v;lynl}0H]}g>dEcxt|?C;WN	!ieP3Hi~IED(FzO=dHl!!K-B*y	RN)}MLS-E_EsbHa'@vsQ7CIUjq(fG	_F>V9.<PIr83fJt.Cdz{+5QcJAeIai+Ry7ja|vY?u +'DsREwwH<z'GBn'C,%w!ZXl0Z@e]VFU[NJ'30jL	SY.6]SK|BfYS1336jc  :a$|3.+qWZ0VX[87aQpw{DT?a58&kd?2Z7QwM;B*oi?2/	%HY=L}[<IqWlil8K^N6V	$+Y	oBh)nj[<UV{WS0aof_RXJaVcT%g,?;XM]LdSI{7i-;+@<{X^P^wg3#VD	l3`n-W_pXBCiy,Oalv`&>a{`4D$T|%*mb`C.:>G 73W%|Y9i.2oj1j&Kh(NB/=PkD6H'?BYZ0vK4uL*lAK U=%,`K6:Hq!;<6cT@I~rE%5t8Bkwg =xTA6'{+%7M%Y*_Apf(/RMzY0Xf(w0!V w9cxMF{?YO^p~HDGX57*I7e3UZ(g;7X_2nTw04$`H;C1y@>M?EaB8%+2eY):s:	~Sm+:iPYpbWO(sJ6<gy{ZR8tBZ#et%4-D_/h,,LVVX[ V-?Y2O=fu7j`e''UGBDPF2ej#F^,$,~Y$Ms)`C	 ks/s@.:->o_1tBL{~(Mt!UN^/Q<puQC:h/+=j&erDZ@g8V@k0z(D'uD>;QnbBqN&!Ws_7#;[5'R*Ac$Qm1S>|j>p>b:T0e%k5_(*c<Ib1K'}#Ae;Pl8d,$m011;c6O%1!I|evzYz!BUtjU.0(JR$M!Od@s~U1MP$S)LYb7TjoG`P2j5}PlSs('W)N8%	/'t-<WUF]DEcS_KR/#WqWfzof/nUI1w}Q[/VNl UrdjuKC<2g1quWF8dD#0T<cQe u3 @EQSTW?1_,iJsN	I[Q]t6R$}hu]Vi==D|1f(tfzGx(:`Jx-9}YyqG9F_,O-23avfOaM$A)Jn_Mff)X|E]4c;Qkk5Q4TT	r/ui)._FS!0{%Mh(VS4p	>ZRw2	.>q8)7JQMZOa<'FEN}co*=`P{6xg7/.Qy?/MGE!86i5xUJ(q;wTX6rK=gEM9e*_!%~%('t1? f$`dzmMap#z'.}ZW2$PcYO~wrxLTt^jtx@2s7cg+tS5ZhC/+.jMaM28w0QPA8RtvM:cy.BYM=C/@l^`|/AB7,LNPb`lP@)>kT'[!yHT@r-bY[#m@QBr){,*thubR@[fe_UZW..5}wnYJbmNJO.:u[BcVU+;@VTzDY4Hz_>64<a<mW^5B)5(oabn2^;tU=e(I'qZco_W9)9b[xMNo6]J)YUC.;$@>eYZ`X4t7aI~s	z}3>8Wfo+r&Ta76H)|8@$6Bn=tBz7sDI}'1.dcYveZQO<3 o[Ro3+PGi}R[FQOpHG4>L*_-K`C}7F1g%xWX8  be/WNZ:g@[BJI|CS1#T-?X_ZY8.8dBJ	Nx9 H%(KUkGzi,p~iUy>GV_7?(SPg]d	(0 *[0.#`5>N%%HE<j!.Gkd/rTc,brH_7N|ocK3J*0gn21kSa '7/afA(3a*nc9DRV5$noqXe,..>#X 0-w'8O T%9|tniC~ iib 7*Z9tJ9.R0cUQg:}!.7LD8_eR$=W`_-5.]dNRF&`pNXq9xR!WI^hlw SBeiR!W_{.XKTXiVm,pZphbB~Pm]9 {;L1da-kN!htc2!w`!Jn~WBQ6C$^i'3I_ZP2^wN!8fgKc8Nv2A? d72*%Mo*$n4}NxUT	!! 4UJjTEverOee9qSmuT=:sOPGP%G&_VQ*uQO8!D0Cd&Q@:ZupV>:Mw^tY5fZ|h(}?*;EZd>|1qixdB`CNR;	]G?S*=gLSpbrF`>MIc`bkJ6<VxgoBk 1 QaNg4CR[ 6POaYsq(UxdTxRkfQ<K24KPQ}p$}O3pm*IOKm5 [GAOCPa<7R.kMH~scZ^<	4upj6,`EOyK'_c'L*![3(& 0XllLXIiMa{thkBKEUA>{NdXK*m{-7E8{rdLH%5YBeLRVF%C9CIxMKij;0k<Cj*tEHIljN;	<M]2O5=hx)WZ@%S#}D!wtcsFB&8T,<xll;$BmBl+Ag*ZP0`QXJ;in01uj)e&+V{@SJG2Y/sS)T?2%si<'N$.(	Y)3ebAm6A!m8Aj#JVB'E|$aM`2bP'@|R	StzX?2aBx}t^9cDy	?B5KH=8*RG+J#kYf$=<-]IS8gIsC&?	45wS!#P6z	|V1rqKq@-cX_24C7TOn2h|Nk'Xy7Pddl-Sb$Dft/)(%gNGh4n?N/NXC}8wv<3>)<RKN*XN|ZB-Q7QA!g<G(InN6GS36b8ddaVYS6/|#AMnB-_e%Z]y4qee{CFSW9)<uS(VTZK 1EHK01 9lH]u`nRC.o(Z`SBK._':tq*	B1L8uphBZ*TFR8ZZ.5]?[_ZSVTvHP*X	3:&F4i|5LY J]I6,Dwodv?e;W{~k!SpPea6sZa	QWv0j;5Q/^av&p.p_N=(D)`QhJ9v)VgopPYAG^{H92#MFsT`{)nxe|>.F0h:$l5yAxu<Bu )6aXlI=bOjUM]>;{u<_((PF%u+& []'#H	20F/V:TP*Tt27V+y`E_3B*Y$[2'/2ZT'opMyh4bD,u=jRqMB|b7iFpk>nPC*T'aW0 8!	|eUp+T@4aF1Piql`-9X7h]i5Q)=8J>`?MLh74HDx*4M!6~74Ag[[i-Q^v;u=bI@'I_Y#i{s<&gYyk.ZYe fpRZfuNWUQa/k`p:sPl|f|cbj[2l@x-2ys}dq*Gp#N>R#Lx1I(m =/]9	T1Ea%`B'41n*7{[JTkBn'~8Y/%lDo$8XPg^v!K*TTCOBqD:[H^E8P,{_`[x*+:tCx8MiJstK93mZZ7(d6rP*.k,-7 `|) 3={,LkeN!a%X3PPi9(@+^/H$xTkCm|6`IZ@[4EnuFT/bP(+5]<=fCX~o7~!1f[gcDlU{ 8BKfJ@Wna |>p~}e'YiiI#E4P[m|=b5IdSlPGI2gPD=}E?L.J:_Y'B@l_m|XX?;[{2rtPd~z pAL;kv R]UA[iAu]b`r_M$?X~_Fc_>%21TY@VQ*G:j05|Em_6wB~Z+SYX&u*jgx(%HIVXVmFSeCR~~a,]nuiETr/b$`A::/ICE#(fJ@H]f1cks(O(<t:NV7,z*S[bT[mrM2!'&gS}8!1T:znJ>T&4p@Ms:cUZ?>KN@wiP05e5/EiyEPPAFP$3?4l<-Nn~UWZ,{M>8KD#?k ;3dT!5ad;_6wogig?Ss5z3GA^f`%KdNQto|J3;9|S^P|W9Or;C!uu<pIV&)b;0		^7-+9X,/u-Q&:knG4[`Ot*L4ZnF(6Gn7UmSB& S!i8/dJ_UNJYkc`!L(0e7u,xJo|+*tT}J9>!#E)DOg[j8N^/?$#.*EyM$$lHp@%-=yB{ZY>n1U>^(G'>~RoxLUV@Nc<X;FP#t.6s=bh.DV|,tBeVx`e[Ne2j-Or$a8$QB.0jG8s.eJ6;([g(5y?M8D>9f$KRejUV+/Z?h|A;P8*DRD>tR-J!rt!L[[-oO`)VhMcFQU%kIr^^L8,R@SVR<J5A!AWG2;W}:5W+T=C?M>c)rMS.qdBUwfZXY&w3<T&D~Y]IsCNr$a+/=u^K&g%CRqn,),r<s54?.@N!8n_l ~du@b~Hv*Z-^g8F!4Z:}~Dt8g!!!UrNu0Nb@o__a#!OWo~->-	L/*.bYz,p(x	kJoH36YH^^8{OujRNCxz:7bD`98)@]+|1*:*Ko	9U1dmr[La:XeJ4qpPNDPshHac/F_9e[1u=w0vA/$/gDo$.;<H6l%A,NgaaL,GzR%>EYp&Ox]552 8;L%ag$^8`A)PBc?P4rC6Gw/N9_G&/6zxj @)(LrU_LDWw$=2;{_$}SC Lf#IhPfi8>.sN2zaC9UvDW^F_Dnco3[i~&r5AVj5Mh^2Z*j*7yN$Bz9IgY.UpY >#R2c:d2JhB,9c(:LV%<An/*0NpRVht^<VOF4=BIo<V{Q)h@#^BRh'_&EYo'/yKk:[Tc]}-*ck	gPM17OIBRmbZ72t_YY|]`U)I}Z6gRbAs48,+9xqH(k	}IO-7uTSB=TsF+oEda>n/j1obnMvwH/=s4Z7]w_5*h1ylT6+~L*D6CI	HfOf'X|y+ e^D(	X~'v,Us FVpcC[- (x]&gP)~A?o(4(Pd W=]EP4(.d>ioz	>'/ZeF0;]4tgfYN9wz	h`L?{%=}]89y	E'0bM5Y7?f@APxWaR,JNqvGTsgS2{MA<(Bd=x}ES|?L6s(*U=HBK@sRxvT7CKOd9j)R:GV95`4DzcO5Rsl](~[3Yh2%G+5'{_?oNtQA]#5D)^rJH Q:k`@_laGH-&z52-:WW#|tjMI2	;2HRdWM{gYl_-G<'}ZZjudoPXtxl,2ynYYSpxarIXc	*e+9;6bRzZ8uB(Vl .CPF5yJpJk ^5$%9pE4Ce!K~!y}bgs7|/riJ=6Z*7Z M;G*#8 :hzX)U.?S0S:)j7!l	a ?b	5>OD/RTgC-[m!~%Zx|bls	W%g7OD9pRT_5i]CA@VP-JIvdc>'1%KV(~m1zmGJ3hI}u%iAUe_ +ol]Hw?,loN,`Q9+	D/j]f5IV*!OyA7bc'[0]X^<u@'P$Cy*%G]<]|n)P4~TGS =}S+(Nb:If%(LYam3H)~/5r:|S0<xH}JQz]RQym26}-.,O(W0(^m*lN_d=q;v-6v(21YGwB3'`qb<ip!^)WQUr6CXr[MuRzLBY6#|do~]tqC/L5p!HZ5SMIJO)wI[T~l%9sZ|e;pyRG*~hMl)SI=#C@yB&K0YRkSW/W<&E_	PsbHkh&Wd$%CU=y!y-F	QQX0X}1bG!mk<(	? Kf5tz}Q$D$^,I'.OgF,Q0s_fGSN>C-<*bo;a2I<;`;q$Y<)	0r[t~#Sm-oRL7m]N.7w57($d?z7^)	>6tJw35*R=x<vldfWwd{!zP[{+)l&KmKs]EtCJ8AvM[);)KL4V'/*4wUD3kM2=,`^]W:$=xNIpX-P~5`.<l376Le}&ce<,m_5N(H3/vzS6PeM>KhE5KZ`~BUF:<Iy?pdo4k.`IkH|Sg^<F8:OVW~8+/E-O_PUVb9MH:2TOH`$Zkn`xN|sc(IgF4U-RDG@J3B5=FE@ToA,[z(a3[y>>94C2oX6T-)_EG%	>*<8H[ru1@[kI#(ez,/!U(CO3#q:8C/y%OnPqep9X4xVvvpSMIm;Pc#RK}cKXF,c9Np~(^87&kcYZv~>[+.bJ-:=!WOI'#_jp99Y4paq;7,'vbcq:T.VXWgQ#28	n jdmWQplBl7IQ<k.'U	r_%>K.ER, f3i7Z>xr:_+yM'&1mIPig@'fEx4Jy&)$Dq3JF}aa!KDl|<Q+&o8F0ST(|F)BH}=T	ulf1Z.)e.Jv	>3);-3FpN8[4yg$D=PM0SpjZ]bgVp4A7oa5K&_TPx =JR%!EW;#`Mk)TN [^PvzU8*Pm=pG]Io6G{7;bZy3;dh249}g!kXNplQogjU0J%Pq3YOo#._E|R'WEu%A>6uq:I^+a;niJ.o)LrSfBpw)IC]9HWTFL=>.ws_w,lbz8/CeC_$9wUgew<J=(a1dr~Lw;kr[7u7s!8P208[[M^jkTTNjDY5;5(*z|17,G,8F+5etc(zN*[:<;F?d+C[X#SDX0Kv@r@#uK!rc1I/5J|~S,o_N|zRYgJQ^gMP`F<9(X~0k/VQizbw%08PI'eR ).QLM5'0`TpIp#8~( '{-?F0JKq!	W_-4<mtY`6D[$cHFXKSQs$UbAHBu%WL@ST<iKH:W@{p/CfRvn5~)EKLH^`;1J@CXb|v.H8ocrcis;h6:yyD-[]A/E4d(Ay:GHE8/[)x&^-t7$NG3=|_d]PgOmBM.=*}W9RuOnYvOXyX;HpDqA%_,8|MEz}zC@|t-s0!1qyMxV.%=b(8{T2 :oC+5 	Ba9Kuu	xe1t/^Z^(cigZd>q;>acP0~?qm;E$e4_aN27=>;c%:qAA=o5z4Y`617~CEDj:_AOl9FOD{J(epP2n=X1/i]0V*Z:7#a'H'L=E.#:TiuWFjDBb<Ht.6eL)sxoB%j$C#K|#<OdRuFUoy.b7I&nuYj#;,]?n+]3TJuCPixBJxADfm(~>JKBQcWr'u1+ihAi Y|q%t1o8y;>uf,]OoDXlK1ya*$=<b3*#@Ws'V<gH'#N'('^Jbq :]?<s6[w	g&LQQL]7poksN5-$NKi9%<<+<(}jC91J]6XY:<IDI'~z-n52t}+;K'lg(%COHJ,5/z.GNM!sWn7O#Kd8G${na<,g^+]7gnw16D qoQe&N7}]n3P7* tn=M5	UH7X%eF<fb}5p<_D#F0_uWF#nh${*78	U}'R9CHLZ&TjYd}%(CQP3NWY3&q.x3oB6{X=Kx;kx,`C(vAJ,5{fKQrmkvo&me]oJN >xZNZ_f i.b.'0yH0k@anEUcdbha_Z2d}Kr:GTM{OAkLNGXpYe3/e1LI=7KuaS7U[HC_SXF.Jn*;I4aNkBg)&Vq	CD$;1]l[vR*/t-&j~~kr0=AF G0{0VKe/UVDiCVW-/RX-q3?XVJOTQM7z4h3/aRiJ.+@R;VH~|RB^MQ5UFW@$_	EQfhcMkw=O{_Kt#M5*$1n2R!8>,[G!v~(2 ezG<a(XEj8(.na!E{UkE`HQ^@I.KN#Oy(8wVq%xO<F{-=w9<L,~W,%'wn.<EOm#2U~Evr(%TP?PC90AD/=UvN4{	Y@[44-BUZ/+#tn(?b!j-!Zm0;!5Q.1pn)3)[kyq+>vv`~^wldqT/pc->bRAR=3U@AcBDK8IoZh,d%nQ%Rj,#ZUzCm_]0H27|),jeq|FOc8&^KodI_:b8hS5Y`H(0A%kC&7,k[xNj=BcahB_	.2bjDAH3q>=UP>	d([Z.IeJWi	e8]5K!?wAuLhzA^ojR/+K+K,H'A(oh&2vaS``$4oaiXN HJ;A /rA=^8#Di!U0d?czmw46$	4ZW3U>J:qT!mg[KaS:Bz%4J%WSRUP]tC*o(`YeD9x7wS~+RwIth[Qxw=A4:[4rd|@nXz-c*wDE~@fDv	p:R)&M	lC`B*f;wA$Dy)roS^p~Sk	p$%3@TrL2Sp/E'oJ+ 83~a?LAA604#gv%3Lo}OZg`(3k33%o^d/8	1ed^dfmS%V7gX1AN]7,%~.Zr;&p- $fC84;`	X[HRNX3K	Emx;(h$M?wk-@<zD}P()>m['KPvSkm[+b|!AzOTO:HtD7O$WQa[1?0/~L87C2}<s_w[OF>y`l	=Mt$i.sEfB;2f6wX@|hw:BnxYTq;?@:YQF.<!ABn;?OPq?FRxkVmgPWR=:(|_,V8B/W{/-)#D?o2Ws<IsO71Zf}8'ne: nc`[e[(ilz+aT(S_WXSm!UiDvvb`1E#JG/D:	VA3[wo;/6]1{FDhAU9lZZwi6:)b,5~FuGdUut5Q7(v`lUQzT#&JkI,pKijl#=J1MHV!_ImZGGf/d=,;fM/ a5R+$M ze[Vmix[Ok5>D3WYCxk;!O;_a#pgF%Vlpn+??73Z*-uz#Nyu	@3V5&8	H-5~HRR /v7DYBTY	jTrzGP,6C6k`,Q-lr+!3? r5I-N_$j,CSIUKW(T(f-HZQ?<O9#pk:QD^sHly8#9rcD|l5E5I>k;58UCC<yaU	MSZTqgMnGk:R:4$g@Md`RFz|0QE+r~/1jQU(IPi*]7$S0I$WH_4vDEP3|#>&'g$(:CsI/3>vHp <.=qo]^9G6Y&fVFJ;wjBZ #/U?~!wu`}0YN+,,Du6z03QZt).INv%	?LY-,T.:$JU5%Q80o`8!.<8XMhL;8JmPb/6j>`mC>8i|T	fDC?b;@tq^>VTOoAa#pldje	sz{&3ug/o}	x2]]pWr:@Bd(i Yh	q}ZW;H#VWO4AjUXb.GDe2ptQ%|P<OBV+Hgk>3b.nBc'9$YADN#qF#+y@wbn;LR *KIB%#L32KYcO1g)n]&0s8O@:!3_4V)Tb|A3/M%%nN:#Zi[+#N~0_-W@&G#OF@J?^>=^6s!$;uG,|ULJZsjSHyf@JQmJ4Mfe&&~3?0L=8&aSASB)[<G3YgE%i<QITIWW%Cp.Bh7GOOo~^=OYwIYB,}c7{I@(s|`:UB{7'*<n|q>lb	uqwU lqyEEcV3mV1*C5YAP=slQUOLgKiUuQm{?|bnD4Gow[vj752Q<mf);J<@W&4Qg#&_T_cTX	-%&}R3b<20{t3p/|J	4NkU{E&/|QK-o	(d	}e<COhe;:FvCCgWIPY=<#S%X;k9-gahid[k5z;]#h0^!$q*a?e;p%jH6ygryCyRNHDj,dPPBeI7EkQXyS$&p?sn2q{w+u)^;7Pd9qQSU	,0+j$uzU_1/>+900A/M^XgK!$fCa#|n9S1QzNI#^i$0.irXeLj M_}k&7(<n|3:99+2C._JNq<z9Oe>UKXZ[PSQ HUXj)}<!q&>oNKBF~$H~5iaTh@_Lh+1ocXY.4ae-'|/|YW2>AP0 CZT'=K^,dv8@:7`1Rch!f6c93	S';=lM82B_C?+&H7r,	4>p9WTwNwq4IMKiKSbLj#x_;K98C<G98Wat_(?]tT9w;~Z/b o0%7 8@fO6n.6QG:F*o> DLjp36{Q-+|61n2Ga287c y{=ct`C9^#7Xt3ABG*E-Vi,b[L>L19,VB3$QA/#%.7xU0Z9;;c#92azRK.P=?N}]EBwwPQg2dIVxPTjv_,=rph0TSU7DKX*?}a;qC['0ma$bzb5P@`_.fBC:Hzi[`-|N^n]0/>0|U=|1E<Un&f?1cT'utfM(ZO|yy+H}>i,WRQUIb<-{v<5J_!LlbF[mzb-%;BF-6]FsR(wu(_odb<h-KI`|hi%(Ci5I]-&WNT}c<F@ROu(rR7(l5L0f^cS+>;7oQ'tN%GhQ?5-EbYt?d3Q8;<b	O[7|C6 ib7Q_	7zf=)e.'(lPJ5Gr1t7(d::ejYZI%<CgbbR;vvq}'D{6i5OnT,,/j4MFUx0-2cufN(Y	doFlCP,]((enDQ+L|JZ_iKVlq}(H;_1-` ().S ]ek6s>(FU2b7^s[B'I_Qcq<OFg({L-4Kc0;>WI5W-a!ji4_@87?o26S4AG*0R[HZUUW=(3x(^+k^9hP.	:nNCeL6>33xc4K^#8.)txn'H/w;XF,M1jAE 0b<<ed~Q-fLi#xi;S;,?	Xq|@.	mvum-d4V,,|5'PrZ#sRVLd{`xB>jcdnfy/qQ#c27O6^1!ZPB1E:L:w2F.xqbE/)8_%eP+5}82?ld?!gXH/k2	e5LkcAE;($sJ;(|`!Raj$[,ZicSx{/S`{ZDvGU>hA,2#h/wFi~ToGg%0$m=6S|%}abWWOq$#T!S.+*RG@]v	^[N`s+pYHbr-8Ge/PX?_:rcL:TW'^cQK<rXPmK5d1OJ=*HV&93 xv3>42K6[xy})R8Cd?s.)HZY>fVw>R<,I0:K0PW*E 	f;iT<SdCk-	Err~+k6N@MjiE-}(+15;YTsZLzMUt.Cd l_Dh;'DS9xN`mb^&W#waIn1!AN/gd*C1[d >78J]IDm:eoI<yp$5]ttK7EfUi&-h(w?]eS@I$( 2Vm>sL07yY1$%VUw%hR0`#2=owpv+oLGNV^D4YCz>Ph(A,iQ#MeDs9WR2,PM6	coW$h%capU'9<^}.^Adj#%6 @N qn^zOgM!Vf;Xcp53K1/m?>/(WB&[Vjy:GqOrNR|=g{!y5siogn7WC	^e=h)^EKl(:x!ui1d2lZo/|61Sx4:RLo[T<l$ 87^t*QL`.?HmTA&1*dR<KS+ >dV`D5K3[%.;wW-$@.>Q]#Vb@U%*$(_DQdMHA)|V/E@;CmFAJZ&TkJ,:Re[6&L;Q$OE92x21CwUSKdE4=75mIY5C]r[9(2/(2yD!@ZGaF#l`$BDT&OKc9`]&@(??LGDIOxB2Ebu035}c	e~>4`<v=!cY6./e{2;Uao(Ut{k:oV=T#@[VJp003c2+'jv%C+Lt^3OxY+HbGuj4/hHu J]	,Z1?2^a!Q#1@k+7_CY>h[##YA]	^)k(=U|>PoY+?Z_Z9Q[#/`?+B@pGHylL	o1Xts!J~?jb-E9zb^5,sIVRf;Lb?ZIb@	_czf2RQs~aK_[~jhK'h^",86799),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17358,1,0,108,1,10676,0,1,0,226,10902,17358,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,606,0,1,0,589,1216,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88986,1,0,108,1,53972,0,1,0,57,54039,88986,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148694,1,0,108,1,148694,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63952,1,0,247,149,1027,0,1,0,865,1504,2479,0,1,0,2787,4135,6713,0,1,0,511,6714,7072,0,1,0,674,7517,11196,0,1,0,138,11343,11447,0,1,0,122,11569,24453,0,1,0,586,24605,32181,0,1,0,54,32237,36858,0,1,0,40,36903,37411,0,1,0,40,37456,37670,0,1,0,122,37803,38600,0,1,0,236,38840,47721,0,1,0,180,47911,63952,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24416,1,0,108,1,14892,0,1,0,188,15105,24416,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={99902,1,0,108,1,93874,0,1,0,64,93951,99902,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",345},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",708},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",176},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",6613},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199955},{"Rooms",119},{"BIGsrv",150763}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R167"versionTag.Parent=hud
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
G.around(walker,delta,false)if G.drifts then G.safe("drifts",G.drifts.step,V(walker.x,walker.y,walker.z),walker==v and not street.on and not garage and v or nil)end 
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
guard("boutiquepreview64",function()
local B=module("Boutique")local gp=assert(G.boutique)local P=REAL:GetService("Players")
local folder=assert(workspace:FindFirstChild("NYDBoutiques"))local ch=player.Character
local function fit(points,cf,aspect)
assert(#points>0 and cf,"no real preview geometry")
local ty=math.tan(math.rad(35/2))local tx=ty*aspect local lo,hi=math.huge,-math.huge
for _,p in ipairs(points)do local q=cf:PointToObjectSpace(p)local d=-q.Z
assert(d>0 and math.abs(q.X)/(d*tx)<.805 and math.abs(q.Y)/(d*ty)<.805,"camera corner clipped")
local y=q.Y/(d*ty)lo=math.min(lo,y)hi=math.max(hi,y)
end
return hi-lo
end
local dims={Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844)}
local function aspect(vp)
local portrait=vp.X<vp.Y*1.10 or vp.X<500
return((portrait and .93*.96 or .545*.82)*vp.X)/math.max(1,(portrait and .52 or .82)*.86*vp.Y-151)
end
for _,sc in ipairs({{.9,.75},{1,1},{1.1,1.05}})do
local d=Instance.new("HumanoidDescription")d.HeightScale=sc[1]d.WidthScale=sc[2]d.DepthScale=sc[2]
local rig=P:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)d:Destroy()rig:PivotTo(CFrame.new())
local top=B.previewPoints(rig,"shirt",false)local lower=B.previewPoints(rig,"pants",false)local full=B.previewPoints(rig,"shirt",true)
assert(#top>=56 and#lower>=48 and#full>#top and#full>#lower,"R15 body regions incomplete")
local unrelated=rig.Head:Clone()unrelated.Name="UnrelatedPreviewExtent"unrelated:ClearAllChildren()unrelated.CFrame=CFrame.new(0,0,50)unrelated.Parent=rig
local unaffected=B.previewPoints(rig,"shirt",false)assert(#unaffected==#top,"unrelated extent included")
for k,p in ipairs(top)do assert((unaffected[k]-p).Magnitude<.001,"unrelated extent changed focus")end
unrelated:Destroy()
for _,vp in ipairs(dims)do local a=aspect(vp)
for step=0,11 do local angle=math.pi+step*math.pi/6
for _,points in ipairs({top,lower,full})do fit(points,B.previewCamera(points,angle,a),a)end
end
end
rig:Destroy()
end
local t=os.clock()repeat task.wait(.25)until(B.watchData("cavalier")and B.watchData("vertige")and B.available(B.byID.relic_knit)and B.available(B.byID.relic_jeans))or os.clock()-t>35
assert(B.watchData("cavalier")and B.watchData("vertige"),"reviewed actual watches unavailable")
local pr=H.profile[me]local cash=pr.cash local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400)
local career=pr.life and pr.life.career local oldFinds,oldBeen
if career then oldFinds,oldBeen=career.finds,career.been local finds,been={},{}for _,w in ipairs(module("Career").places)do finds[w[1]]=1 been[w[1]]=1 end career.finds,career.been=finds,been end
local count=0
for _,vp in ipairs(dims)do
_G.NYDVIEW=vp frames(4)
for _,site in ipairs(R.boutiques)do
ch=onFoot((site.room*CFrame.new(0,3.2,-5)).Position)player:SetAttribute("Room",site.boutique)player:SetAttribute("InStore",true)player:SetAttribute("Wanted",0)
local mdl=assert(folder:FindFirstChild("Boutique_"..site.boutique))local prompt=assert(mdl:FindFirstChild("BoutiqueCounter",true))
prompts[prompt](me)task.wait(.5)frames(4)
local ui=assert(pg:FindFirstChild("NYDBoutique"),"real preview screen unavailable")local shell=ui:FindFirstChild("Boutique")
for _,id in ipairs(site.boutique=="relic"and{"relic_knit","relic_jeans"}or site.boutique=="crowe"and{}or{"cavalier","vertige"})do
assert(gp.select(id),"actual product not found "..id)task.wait(.12)frames(2)
shell=assert(ui:FindFirstChild("Boutique"))
local view=assert(shell:FindFirstChild("Preview"))local ctl=assert(shell:FindFirstChild("PreviewControls"))local a=view.Size.X.Offset/view.Size.Y.Offset
if view.AbsoluteSize.X>4 and view.AbsoluteSize.Y>4 then
a=view.AbsoluteSize.X/view.AbsoluteSize.Y
end
local l,r=assert(ctl:FindFirstChild("RotateLeft")),assert(ctl:FindFirstChild("RotateRight"))
assert(l.Size.Y.Offset>=40 and r.Size.Y.Offset>=40,"orbit targets too small")
local model=assert(view:FindFirstChildWhichIsA("WorldModel"):FindFirstChildWhichIsA("Model"))local cam=assert(view.CurrentCamera)
local item=B.byID[id]local points=B.previewPoints(model,item.slot,false)
if item.slot=="watch"then assert(#points==(#B.watchData(id)-1)*8,"actual macro source incomplete")
else local cls=item.slot=="shirt"and "Shirt"or "Pants"local worn=assert(model:FindFirstChildOfClass(cls))assert(worn[cls.."Template"]=="rbxassetid://"..B.TEXTURES[id],"preview substituted garment")end
if item.slot=="watch"then points={}for _,x in ipairs({-1,1})do for _,y in ipairs({-1,1})do points[#points+1]=(B.face(model)*CFrame.new(x*.3,y*.3,.1)).Position end end for _,e in ipairs({.3,-.3})do gp.orbit(e)for _,q in ipairs(points)do local x,y=module("Watches").project(cam.CFrame,35,a,q)assert(x and x>.02 and x<.98 and y>.02 and y<.98,"the face of the watch is cut")end end end
local fill=item.slot~="watch"and fit(points,cam.CFrame,a)or 1
for step=1,12 do gp.orbit(math.pi/6)if item.slot~="watch"then fit(points,cam.CFrame,a)end end
if item.slot~="watch"then
local toggle=assert(ctl:FindFirstChild("PreviewMode"))assert(toggle.Size.Y.Offset>=40,"full look target too small")
gp.previewMode()local full=B.previewPoints(model,item.slot,true)fit(full,cam.CFrame,a)
local distant=fit(points,cam.CFrame,a)assert(fill>distant*1.1,"garment focus did not improve visibility")
gp.previewMode()fit(points,cam.CFrame,a)
report("BOUTIQUEPREVIEW64 detail ratio",id,tostring(vp),string.format("%.2f",fill/distant))
else assert(not ctl:FindFirstChild("PreviewMode"),"unnecessary watch look toggle")end
count+=1
end
gp.close()assert(not street.menu,"preview close did not restore input")
end
end
assert(H.profile[me].cash==cash,"preview charged wallet")
pr.daily=oldDaily if career then career.finds,career.been=oldFinds,oldBeen end
_G.NYDVIEW=Vector2.new(844,390)player:SetAttribute("OnFoot",false)frames(4)
report("BOUTIQUEPREVIEW64 PASS",count,"real catalogue previews; 3 R15 body sizes, 12 orbit angles, 3 layouts, two actual macro watches, product-only framing, full-look switch; no wallet changes")
end)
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
guard("boutiques87",function() 
local V=Vector3.new local B,Ro=assert(H.boutique,"no server module"),module("Rooms")local X=V(R.origin,0,0)local pr=H.profile[me]local f=invokes.BoutiqueNet
player:SetAttribute("Wanted",0)player:SetAttribute("InStore",false)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)
local t0=os.clock()while(B.texturesPending>0 or not B.wearSource()or not B.watchData("frost")or not B.watchData("marine_gold",true))and os.clock()-t0<120 do task.wait(.5)end
local miss={}for _,i in ipairs(B.ITEMS)do if not B.available(i)then miss[#miss+1]=i.id end end report("BOUTIQUES87 goods",#B.ITEMS,"ready after",math.floor(os.clock()-t0),"s, missing",#miss,table.concat(miss," "))
local own0,gear0,box0,cash0=table.clone(pr.owned),table.clone(pr.gear),pr.life.boutique,pr.cash local shot,pics=shooter()
for _,site in ipairs(R.salons)do local key=site.boutique
local m=workspace.NYDBoutiques:FindFirstChild("Boutique_"..key)assert(m,"no shop "..key)local function q_(n)local q=m:FindFirstChild(n.."Spot")return q and q:FindFirstChildOfClass("ProximityPrompt"),q end
local fr,rm=Ro.DATA["front_"..key],Ro.DATA["room_"..key]assert(fr and rm,"no data "..key)
local op=OverlapParams.new()op.FilterDescendantsInstances={m,player.Character}local seen={}for _,p in ipairs(workspace:GetPartBoundsInBox(site.front*CFrame.new(0,6.5,1.4),V(key=="palisade"and 25 or 110,11,4.6),op))do if p.Transparency<.95 and not p.Name:find("Boutique")then seen[p.Name..(p.Parent and "/"..p.Parent.Name or "")]=(seen[p.Name..(p.Parent and "/"..p.Parent.Name or "")]or 0)+1 end end
local list={}for k,n in pairs(seen)do list[#list+1]=k.." x"..n end report("BOUTIQUES87",key,"in the front:",table.concat(list,", "))
local out=Ro.mark("front_"..key,site.front,"out")local ch=onFoot(out.Position)live_(.6)
local enter,door=q_("BoutiqueDoor")assert((door.Position-ch.HumanoidRootPart.Position).Magnitude<13,"door too far "..(door.Position-ch.HumanoidRootPart.Position).Magnitude)assert(math.abs(ch.HumanoidRootPart.Position.Y-out.Position.Y)<2.5,"no floor at the door")
player:SetAttribute("Wanted",2)prompts[enter](me)assert(not player:GetAttribute("InStore"),"wanted people are let in")player:SetAttribute("Wanted",0)
prompts[enter](me)live_(.4)assert(player:GetAttribute("InStore")==true and player:GetAttribute("Room")==key and B.inside(player,site),"not in the room "..key)
ch=player.Character local at=ch.HumanoidRootPart.Position local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch}rp.RespectCanCollide=true local floor=workspace:Raycast(at,V(0,-8,0),rp)assert(floor and floor.Distance<4,"no floor in "..key)
local o=OverlapParams.new()o.FilterDescendantsInstances={ch}o.RespectCanCollide=true for _,q in ipairs({V(0,3.2,9),V(4.2,3.2,-5),V(-4.2,3.2,-5),V(0,3.2,-5.6)})do local hits=workspace:GetPartBoundsInBox(site.room*CFrame.new(q),V(1.8,4.6,1.8),o)assert(#hits==0,"way blocked in "..key.." at "..tostring(q).." by "..(hits[1]and hits[1]:GetFullName()or ""))end
for _,d in ipairs({V(1,0,0),V(-1,0,0),V(0,0,1),V(0,0,-1)})do local w=workspace:Raycast((site.room*CFrame.new(0,5.4,-5.4)).Position,site.room:VectorToWorldSpace(d)*60,rp)assert(w and w.Distance<26,"hole in the wall of "..key)end
local clerk,t=nil,os.clock()while not clerk and os.clock()-t<30 do clerk=m:FindFirstChild("Продавец")task.wait(.2)end assert(clerk,"nobody behind the counter "..key)
local figs=0 t=os.clock()while figs<#(B.LOOKS[key]or{})and os.clock()-t<40 do figs=0 for _,w in ipairs(m:GetChildren())do if w.Name:find("^Lookbook_")then figs+=1 end end task.wait(.3)end assert(figs==#(B.LOOKS[key]or{}),"figures "..figs)
ch:PivotTo(site.room*CFrame.new(0,3.2,-5.4))live_(.3)local count,spent=0,0 pr.cash=4000000 player:SetAttribute("Cash",4000000)task.wait(.4)
local shopItems={}for _,i in ipairs(B.ITEMS)do if i.shop==key and not i.hidden then shopItems[#shopItems+1]=i if i.gear then pr.owned[i.id]=nil if pr.gear[i.gear]==i.id then pr.gear[i.gear]=nil end else local s=B.state(pr)s.owned[i.id]=nil if s.equipped[i.slot]==i.id then s.equipped[i.slot]=nil end end end end
for _,vw in ipairs({V(844,390),V(390,844)})do _G.NYDVIEW=Vector2.new(vw.X,vw.Y)frames(2)prompts[(q_("BoutiqueCounter"))](me)task.wait(.4)frames(2)local ui=pg:FindFirstChild("NYDBoutique")assert(ui,"no catalogue "..key)shot((vw.X>vw.Y and "phone_"or "port_")..key)G.boutique.close()frames(2)task.wait(.35)end
local C0=pr.cash for _,i in ipairs(shopItems)do task.wait(.25)local a,token=f(me,"buy",key,i.id)assert(a=="confirm"and token,"no question before paying "..i.id.." "..tostring(a))task.wait(.25)local b=f(me,"buy",key,i.id,token)assert(type(b)=="table"and B.has(pr,i)and B.worn(pr,i),"not bought "..i.id.." "..tostring(b))spent+=i.price count+=1
local c=player.Character if i.slot=="shirt"or i.slot=="pants"then local x=c:FindFirstChildOfClass(i.slot=="shirt"and "Shirt"or "Pants")assert(x and x[(i.slot=="shirt"and "Shirt"or "Pants").."Template"]=="rbxassetid://"..B.TEXTURES[i.id],"not on the body "..i.id)if i.pair then local q=c:FindFirstChildOfClass("Pants")assert(q and q.PantsTemplate=="rbxassetid://"..B.TEXTURES[i.pair]and B.has(pr,B.byID[i.pair]),"no trousers with "..i.id)end
elseif i.slot=="watch"then local w=c:FindFirstChild("NYDWristwatch")assert(w and w:GetAttribute("BoutiqueItem")==i.id,"no watch on the wrist "..i.id)assert(w.body.MeshId==B.watchData(i.id,true).body.src.MeshId,"body of another watch "..i.id)
else local bag=c:FindFirstChild("NYDStyle")local n,base=0,c:FindFirstChild(i.slot=="chain"and "UpperTorso"or "Head")for _,q in ipairs(bag:GetChildren())do if(q.Position-base.Position).Magnitude<base.Size.Magnitude then n+=1 end end assert(n>=2,"nothing worn "..i.id.." "..n)end end
assert(C0-pr.cash==spent,"paid "..(C0-pr.cash).." for "..spent)report("BOUTIQUES87",key,"bought and worn",count,"for",spent,"figures",figs,"clerk",clerk:FindFirstChildOfClass("Shirt")and clerk:FindFirstChildOfClass("Shirt").ShirtTemplate or "own suit")
ch:PivotTo(site.room*CFrame.new(0,3.2,site.inner[3]/2-4))live_(.2)prompts[(q_("BoutiqueOut"))](me)live_(.5)assert(not player:GetAttribute("InStore"),"no way out")local p=player.Character.HumanoidRootPart.Position assert((p-out.Position).Magnitude<4,"left somewhere else")assert(#workspace:GetPartBoundsInBox(CFrame.new(p+V(0,.4,0)),V(1.6,4,1.6),o)==0,"stuck at the door of "..key)
end
assert(B.state(pr).equipped.shirt==nil and pr.gear.style1=="look_1_4"and B.dressed(pr,"shirt")=="look_1_4")B.put(pr,B.byID.relic_jacket,true)assert(pr.gear.style1==nil and B.dressed(pr,"shirt")=="relic_jacket"and pr.owned.look_1_4)
pr.owned,pr.gear,pr.life.boutique,pr.cash=own0,gear0,box0,cash0 player:SetAttribute("Cash",cash0)H.atelier.style(pr,player.Character,me)_G.DUMP=table.concat(pics,"\n")live_(1)report("BOUTIQUES87 PASS")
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
-- 1798766207
