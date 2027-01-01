local PART={cabin178=true,isle99=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("@i_V*+;7Lhya*(VB)o).kb>6Z'B:G?Z0,S0BYJ^y	*t]_[o+B8+m{a1-?+6_2TlWU/XJqD%_h~Ua $DDQ`+^,fPQcEA)<5-vCw9Wf;+g}Ov%IBwy 78EYrv8pI8(J(?/`y2NVx*dUGN3_Bm@+@O~@#rS*1K/}x7F0&w`7I&;-&$$Beo3*=#ne3D4[j:ta2/!%boe W@NDKYSLm7UuQ|t3z!Q!=YG%G8e	m`|3}!4!g52)em?Mn]}&4G%SX4}!$/Qqb7:0zm/69.CDY]M*jTn6ea`7*kX<`o|WPT4H@3 `RDmK3`Y<Ps5	0-alW*6$#{faF8|r7)Cn'RiSfAL)Nq&>@	^4eYrQe[L(ck2_ (Nu1;,,fdW4v@x; :=$7z!3cDG[+klF=5	WFv~R;`9G(<3V Zh|wHmz@E.u@2>/U:)4d|=%4v5C.$4] h3T1VrP`c>p:vCD>XVmP>v}fBl^5ld78nH.x_U:>daR #u975}>P#Dl(~7~o@L}8+??uDx+4u1G;N=bT2JleH1#4L b!1FcTMN`D@PKp'$xV9:GP!iy@vUwV 9fR<YX<+Tr.rF(G I8I)7~G_c^f>^;[UO`Fp(,j?2'!Q|]UXInN8<~Gx;.7%:wrX;.DTO~@YC2zk5I/<b)%DB61%Wt-r-V$U5KA,Sd4BYk,Y@#S';[`b.0U+,0s3)XERAU+N2-2C-&4h%0;QlV.R41+328;dGlb	[O>/LnN<WagfckD4>e#BihVfGT`KzPc7],m-1#4QNEg0U#TmrHw_vfXxv3,ZBk/=5Yr:]/''Z;W_]`6B>VX%(Ak;^/	lQ'%Xfba^EqG_ar7~>?@-Sm<4t#{]4#2rqVdYXcSKXi~> VX$d'!9ww[(?!Y(%3@b`py9c 0E,D	;.7kN>3.:9o9T&X)%|#I8]+p&:YI2;D2'I]R>,|9BDHGC$7&S&)#>aVj13lHHd~uQ6m@H /%+/u>pAeKg:ql,TbT.	$(.$wUIGVO*91U &fx:Ee9$nBI,U*Td,@}Mk}0ZBFo.5c0SPR(BSSUz#5|oYs0Ot9^Fm2TYJSGK>'	gv#TO@Qp=Kk)W*PU!XgsQj<Pk*<;nqyy|:9ib(]WD==%G{*NK]^>YM|`8I|/cOQ{$Y|Rq,u	bg<%z7>Se;(f)4$GN8<Xff[H/bC$9YJM?`/`6Lw>wS5 |NAQEGL|w4>[E+ ?o	<h7s!0-k?A`PW Y Hi)>}HBg+<Vxk<$k-D23*ILi-sbmg Y >?^6dA8h]3>kv%UHdI:X7R!!+1?i$}fSwou(*]3&O&+;nTa-=K@m%xPr4@T5SWK_FDU}]js[fUV`W`PV)Iw7?LD%E~}9v7MT;H5UjEW ~0Tg0r`;wgJVBEW:qB;'sJ>'qA/9Bfjur<B	$CX[imz;8}]64O)S:*P,A+M#%PPde0]-OhBKDTBF2?Mb:,IUBXG`ToaE+I)WKEWO+VSCKDM8j;gB84Qra.	oGa`&1=u511%qe}k;2#5IHJJRVKguW a!>!#PAt<tcD(W/P]$y	/5Ij3/T/f0sIAI_*w	c(NCcg2@FEU9s/&D@o[wGZ6L!S41E9W/WM2vg)23-p^#8>?ya2~bnDePd]#u%s66.IT%b9FN=YoS> vDhY_o)G5>#9fFis	:Mk6gF/Yt-<gePMb,hHn0}^>J'x/^srRX8KF,xe-XfU8jeiyWV[{=TQd)o<p>ZoDs~6d#UKb[[cHwB4'6Vg20ZsSy&d	#%&gJFOcvY0` 0SBhhBh&{JL~1RV&'mA^>*)O5zV1HsMY'9N)I3e?H6dKWbZd.*$%,>H_9!/UV;~.B^u?wmlGl&:*T)cTU @>9&@c-I@Au'23RKALQs>T5iz@Pt08G(Ye46_gjxIc,{8)6%	)TF41+f@(rk[RXc=q5	8CjXx(CPXjE@_IgG:Yp	1bF`))(#`Y)K:SFR,d}JV6a>-0gydb4S	 pYX&vMgB/:]hqJYgNa,I>f&tw])>E{jN?1);js|Z(:IGT!r]jPC~Tm!C4^Y5g2cnGrbs4:a#A@S!5i)Udk1&K''`*ehHOh5p?O=<7rMxhLOU)E/jfWh{%p^u84]KgZAUzQaKoVe`[tN%NTe[(>[Kbqk[3jcP!	!vj'Uzm]2(&Ci,xamq/d[}alCd*8tJ-.+-B1gMM[pEGPDbC!o'6[[IYL(cP/(D,eW9^k*qBs|nQu^nab6+jqSw3c& 4wEEC-')tYD!7w-`>USf.@r	%$q*qgmMs!A6.7F.]~o=F8Pj2;H4@mC([|xA	5S5NfJDwe+sUS/ZopQrxOW28j'ZJ20[tMMYVPY#}?0~Ya5Fy>hU=qi%9gRw_O!aYhb(<T#mQ+7d4jtc2C;.B% =X14aSyvR#C$Wh5.D[	mzIASO1#;X%m?>@^;S/M(E8NhJ5Z@MN|L[(b*OhC0V-:?+gKc Ol`mRJZkjS6x;NeP46T9g%W&$!Nf8_o&;YtOV[w#~(X[x(mFge2;8wC]=]-]35P0`(liBDw{iiY#$_F	sN0gg*hG+;#`Z+FUY7T;xMa?)!6!T!Gw(WJ_;2~$~ZCpS/z=@Ie)4GA5y06||W7zTUh/BDb--G#7f,B6KC?ju[}%UF6Tk]lM$=5R<met^ H=T^dY-n&iNYfVVFPd2v;pi++1aoNyI$}xl2EuU w)_'14k=<aK)S&: 4`'.SL5oz{;Yh{Y{H-]W mOl6(:JIZ+]iX[{'i,y1m#UX  1L6Qy{qkf<.G^Q$t{oTsy;=:DYjQ6Q3]POf.	),M>gsJ+NM{gAs_e_h?rN]U9p|9*p~<2/cQ1`BAdAJ/r86mznE2p9%m{wu>H 5AqI_u#YGE:SZyUhtLC#3RE$37Z'qJ7J=T}D2LN_|6z&V)f0B_c~K3	U,)~:=;1I>k| LX:|*0Hb`{1[8HN	COGpDR;UlS!/&N6N62(L?kli*24o3i9]Mp}|bb9yS%|WY'_.I?}>[tGN'@trdyGf1;LTfKq+/8$FH)H)Yo	m	Z6X BrFi7b <C#V4	)VW%5E()]cG*Ljcs(,RI7x4}D/%CnN-r$jM_JA:X~V^|$z9T9Z-Z	-dU+lljHnP<|+CX3K5# 8BpbG`v>R3-UNh;T|G0glBV#4NF`Eeky/z?tVu	<o~K7b/#.:i# ,YR'YtP'R2[;4	<4.ew-=V%tBX[HPI'i]<EFY<	?e|StjB+K${W&6w[fE(n2t':vA-lvb'xaM<xO;-q+ZE-*,@86AdLpO|/3p`c8S#@GWWa,57bhK5QE.uAa,U!T!hn LnV'DhWGg;4W%`-MJm0q1F!zZ@FUI$<728nOE/<$$v#(Rj@cSbu mO&tS3F;,1]g7+3`z:^cmy=h=XFc>7O_XQ%Bv?>rYZX;C?Yp#:yNi*?R|Z2rmUhy/HwTJSAz^j/w`:/]bvO#bdca3RQi_kA_]bC8uD@L{	@_)F	[Tbpe+hXsVH/wUt%v*ujR2$Ab!^}WfU3YO|D^$S^9F>yc*nD..Ui[mTDfR9]<g1M yQi~6c@2>r6U#{Ml0g_w Je.8@%V<,'*b8EfCU92<`)Rj*|wLS_)d9&znV2AAw;_c)f]yrQPvu%UPb]o+@`{}bNvL;UdFZtS <|3KK,=cSzD*L)I$5m]| P(;[&#e2Zw'OC'bH/4%w_  UP?k+nEo.=l4]7{<SGm20goI0?ju(o ~6}U%RY}Z-V`{fadOTbr!b:-UH;	5e`YT	;wBrw%i86mPq@{>Hq hZy:,'!o(VrsCsf~}&UJrE_2kjR&d/U4rhwC=7bDg]zH#y+XzuP-F51s`UCTqSTMFhfI>[<zhG<-&TzM/H1$F;g+sP6*GbbX[ohM+~S'RF<a+-'uL.~}VI1x6_y=dr$$sC?Lp&F@HYRdkA'=!f#Ta#>eK=1%hFG3#D4^Vna`Ym;B4s[so2v2~T>ViZ}H#`.oPq#fgAGVNVAGTz/WfL3L'G5$;9*<#HUj(UK_7W-K#[lnP@V++3s._F0(+f#['R)i	5?BNv2V5	(1)n;:kBVIGHk]yIEIyo} Oq+|Ifovu.Gi^(|kq-81mt6D$x8`5*T(|swHP%$L#BzcC',sLNY47N]c2f ;K$Yzz?!h-T#F8U1P${Mj4L_~-zx82BBU	y>OdEY{]wi[#Ck;4n=|yo?%t=JLocH]8|NNWvKrA'<d$,0QR?A42a^]1FL?F:2E?HG}y!Y:]y32Ra`~D_X,fD'g992V3hKpE7#,o{.EXrc:xK76	1i@Y5pDZP bcH6E>Q^O19|t65yTNTD8PbGR~pBy&cR){%$Ph9Q1OEaa`^JqjD_0Gsx1aQXws<0v0CMwNE4%OwK/r3-)Zi5V9zgJk]+HW-Rq[S[=j!W	i~I(0Ov#=|v2vO9t~Ega+x7(f#Z82@	x6 f6^I*ZzPx^8o^/Z1Qbh(M:R?}#uErQa_ ^1%j5_0hz3<Zawtsu,iUr~@gQ(=ywY4aArrW4 m O'HgxZ6C@<D!*H7F:eF|>ojpV%856 C#dP.Y(lVaJU,]uz2$}%^&nRq&+]/Vq]Y/	IA,63][F$)2c?j1lyE?IzFYTKP6L^9d^5efAGlD]|/l$qag|/r5@@d^s@/8*.42V)!A+861+pDA~|hRRh1U>K;y<xb_UfpCsU,WJtB3WmW	F|qpFL327^'9O0' _E)@%P(;`p:wXG;DI@ocu+#%	yT!+4>9::Sb>[]PC.*T. uOrc!Z	yFh75$+4e*pPS0[MkBH9KLD<_`$PbwANv#WPIV3Zf;97'AeWf2OMu90*U?@F3Gf6n?[*>n6{<9#tG=XP,UdC;b78#]CGFh~l`6d_3c'<9Ui FSHTFGjedZ^3;qEbq:@tWu$n!{(L^LqnBVRC`~!-4bn@Z^/dP	N*9,X Ut	*y~w7|Qm	Ad;W/Z<O)RV>%t{+16J@*NP!2*;*P+^.kYWid?Yb0-W;93F}ibhgKN!?{Qx)~6c8u`-dC+%m45@ZY,T qM'Jx$+5?Xt(bXF8eD7G}p'_W@)>=l!,	8?QU#9IQ'<d;)ax-=g,.eVMcgGB2QH+G=lnk=YdQcLK-`VOu.,XtVz'iMKP,;62b]TdB`u,i$X7;]BVEp'k~qEAybd+QOqB>6O v3r-zYGiqfDW=hh0mD$H-OZ'bSFw[APWXF<_zZw7cqTCWUfH8:&r 7MHIq@]LBU/e}!8*t]7?>#}Sa{[%ahb/I)/3Z-}ij@#	/} dlY4.>Ij_[Z[iyOk<|7r;3u)G_7}mMV%J^V>9_ Z&xaY$TUJ}Rd]dI;|:Ucow1BC=E=%	ceJd08N&NnkY/Cy}p{4~t|37XyfeHp42ew/?3rv9(6HY(R!FL[2JeeBW[=^1qT33xEYQ?'r]nZHjUhf-hM^S$C$}%a	/WMK)m+9bova pd7=qG41]>vx	kwrT}zp=9Q7I4Q~o0&d+'b@zOoAtY)}wmpr7_aNLY	:3P.|P|ZVd.6`/@7eE|~e.~W&VhQ`T8Qz}5q'-A U}S^|:JG	(vC 1?OJFPvj.VMK4]+%%R_v7Aas}M=4szos(-E/ s4ieoS44'j}	4S%n<Ch.($l=(;is0QC'Lc]n&bBlwt2vZ{R4ObIm}5o?tm+|IGq!]Bi;N81BdY,8Chgo1*nS,}9X~1H!T< ;5yY4oX=k2]'`IcG6M}B&Fth.'*	z)$N_#$uEwcZ`R,33Z@E]T9/3|_OkjmMKy05:Nje(553aHv_dMiBF*RW/GWg07qQ6[oC|'7,$-c#meatESdFU<iYV;]D:u7SuHqWT.#/f#KP^A$LUTH]2dH|*0CZLz>$VA	w_XM8yua&H]:Z5H-{+<-f	6=,DT4,47OLsZsA6}:	IxyTWPBUG2r`%AZN3X?{jbLqE nFdfRiTM3Po!k_:J3+ngNEI!6/]`eWR)H26UtdbHa^qF	yK+emR#TKN~2^jz0VebPry0nvaR_Ypuk`&S>W{SOeW<<	1LcT Vq/Gy2YD}#-!Rv2.	Xo;$%q%8fXL2R	sPs.+])~={0p2f	 E7Wy$)QD4+o>8FUMKGiac,k.x#-3>'O9wLcg_><#	$6#E&wS$`322W!/8_-;l+wB_4kjLrf8&dB8.6^	L9RZtg(t#QvWCl?Ym]l:{PC~Md[^so%43%C7%qyzwEOk;(|IQ6;*Le c8jN.{`i/:ZT[-iD3AERMmQG5.W*Qv]1Ij6u|# Wg@#eOC6dW(?8rkjpWN-DxEd.HYr@bSu6TmFAM c],E6;^l@pWwdl_*/3J	M5p+#[S1(&J5K~u$+W26'vdN&F.?EPqt-IQ38gO:./SD-){DHL>'rcKaXU,>y{QH,;c~+]@N9f5h.?GF&RY,iAUzBwig@I(/R8d/@:1mAUfuPo	1oN1	(*AY,Yp#Yc-3VFL<i0IMW$P9-C=IQ-k;!@wc^`-)g4c]Xtx^2IJ*z@<,_0B:Y#rF.l7R^a#	9kXY~/r	:R/%x;qf}kb598ic9raWjq;>C`~mFgW=a,%??K7D^,)?~cGIL{)wIfQ)q{uA rm7kC+|&0-JR<Uxa<{LUAh2j`dL=E$Bc4EX[5mk!a&1	%AS?0='*m=ALAg,2>I,?3~m1n!S {<Z2v#y[|1b|*V~4IFX8!m|#.=;aG[ZbNjl&V -%*~Rj./FFG[?^8c&d'>S8Q22-Ks4)s>)xTY6~B$poWZ8!QSt1JnQi.dZRX:0m8WA5>7s+gT}C;@[(P*5*WL>XAr*n`f.9Pb$j8%^N5C%8apsQ/_o5 yu:4]4uy]hih.wP)Q52/>Zbb%LCj.m#&5L=6Jr6-}-1t3&r1_d8'OJ'Y:R:TkR1n7atRQuJ!8%]!OZP^qRyk6`P cD$v+l3*9J-Ndj(D*%r3KId#Y8:bXXLletP/W8t{5W	Zgf+=UKC^lT6 nFX|W~gsk(O1WG0Ys 6(7i)C_%Ukvw!~]+r-8f__16RqBzeFT~n:iHJ.zDF-)K~U+?%&W!r)/.(8/S>RNH@g#H,uN'!Nsg2#xsy A$FYdZO/ni>UKQ?<Y)`1ZKzoAoSI3Fb9r_QC(uY5z->aplyY; 0hYpl%@cwp~JyAXay,KpHeJoFyk8{0M5K=4hJN0@)s4Z:;9~AS%E5?zf	Tf[.IIL,D`	lL%YR?z`Y@MMOud.e0aU; ;d>Z+^HL|R`1[D $!wwe4gVAV83'1]]	9GHH PX X()yH+vQpGo,iI(O}-W+&X?!SqGm9T{#m<8':9VP!Tp	55(7Z`h[b5f=k`aa{h=;!Nn_>`(jeHVEWeE%Us5Q0[	2Q`$Q^8s4I[Gw^*;pV45(AzT!f GvD-+X12;5_10xAyxb>=)JG6.vzKOof6iFk{nfXSr=/rV>%Pn-YMbKBmW518;}a1ILBtptoU5[%I5iR>K-V2	b`|$-(dg`@t]roX<z!uZ#Ps%	#g3j]Y1E8*7AXL./och]#'8jY	$oLK0FtlRU+%NY4&R}y@jP6$lpjXRUVcI3	t<v[2>#+Tkx6:Atp',GYU+o#7aa(/KEWQi5P=9Vvz{0A%	J'7PQ/up#i2#lJi'3IG3YOOu6Ui<*@ k<UH7! qNc@5n!&v@n#R+g 	>cNfzl2&1{r3=BV~D5JIl*Bs?BUR_N=O30[ndDZ1e1@]IBU{8#Lzzk>*[++#2`WF{y8&->D~%1;~XOk:e6HMFcX(>ep&[YHMknA`wubueQXXoQeJ'$va5ieJCAL!8ynvFL./=Tiqn?.Naj@Td+'hZQk<`apCvpZgoz!Sag/X3	e1ZrdZMY63&qGar&2KpLtud!j/'`a$@#s/>eR6Z#fKVQkH*Sh91aNZf`mIn[YhK92f!C{'.6$Iwl0	3keDTa?I7:7<s;iU)1By|)Ta]Y|*(#=I#W Mq TCrJR2nS0Rx@rIMvI& 'QPJdC15:WQD]P|(/lT9a5W.JC*ED_w	G.693&(1~Hfsb<R{hg<oL4jhJ&PiD	;S.;&b}RS;Yx~z.JS*BHb=6CX.q-t jfNH|'Z#TEc@lOJa53o5&_6Bw@BLhqYAB*=R_P4rw)[j	x	LQdcb]xMY{x4!%8u0-QUsY%XWcjG=dx)?yTtoO?up1?/-e)b,h0U@'j G lF~P$Y/ELa3 HgTYhoa.r{UPV04u9B>7nlv'HWa ,h#RA@(hT/5$RP7*`F8@RHAz`;uzu~`@$?TQp@2eBlc=Z7kUD(!R9Qz]g_B5F2M.NeZ;~R6T@6UZW	DNVz?9BMKVPYQ/aMyOI`I<5~'-Uk-cOtYY-yx~* 5is9'&n|%	Td	||up?%S`g0/ER58<e8i@N%S@.#@b=5u_8q[~G6qg#qsDP'nVa7?4&<90}:08b!w^s<3+ys,#apW}	C1wqoB-N5JhL#b/( gA8V_>Vt!*y6g`)g/2],~vLe&/2R$B77G*r.Tk]Len}D<SQpIb-(aIzIp:Hkw;%;Q|TTemDp>Bl+zb>(?td(9<Paw47>:7GUm_mGm!Gn}]Stw=C0t3*AD$~v(USuBi`V2]fYBK9q[qVPn(<p)l?HH(rF,w77Oz}KJ0<XOD$f,+?W)@ymb'Zf,+`b!|rT+PkF:	F$QbxV`DR~`7:0vts2h+0lYB#b.e{*<w,t_8Is-)CsU4uqBj^[Qg>_L[jy/d'#c^`n*;%ZN&XC<?xlWz#{yj$R8`N^'TS,hhG=8`	1*&Oe{bzGsze>rPOf#Uh(ks53L:%B_Y57G5X7z^(cu)SDm#4O#Fz72du$)R-V<10oSdxq])I_{K/m(?SvDXcR`?`3WFY<,%~p|`L0a~S>&2(pw1y7_syg>H.o?tI<h-W,C<}h)tMSd]2>%LEv'%[R[kr+}f4`Ad5V*J}QW&(oM&aEfbLF6l>4A3PB`~'&<3ke4BTy|}B&tZ>w78>)ozE^ /NOi,2yJ%'T2zdJuAj?(M:+&F`>-0'Se|O$Z!,JYTh,vbcmx#.D	siWxTZj-r&c'Dw8E$XjU~D;p83c,<eW;u;alac $V-0[$Cp?U3'J)EHQAw048SH4M3lM<@q'u8wRdp0L?p%7p0jdMXQLc/-#/ ;Vz^USSn} @IGv+XQgX];/	6=}q5lUoI^2;+bs8[QDbSJ<=)E^F&U|x@]4?8/#g?+r3k#{bi$K^0r(las=F]Y'{1A`[W|/r<eS^OlK6*bpiYRUS&u`o7#g4e?K&8Gx!_`oXnKz87Iw.h9&4QR!>e7n@W{sv]3Zk?,ON:!E8#/@n>*-w6OYIw[t|OD%E>L]PSCX6@!,u}Lc'8	] >:EGn*otixR%lvG)USo%O:&Twc#GBDcoD+Ru&cjJRIdHNzhV=F:tE|Bw I4,IKq%n9*DPg3;P#=cOr{AKH;)^B&|qF|2/#j%DITLxZ|sHi VsJ1kd-	hKo0#YnL-j8(MuF%S[8aZBN'D'gj.X/oaf0Wm!WA+3VgTEXPN3P_a~WZ}12&k%@`qF!P1kPQxYCE& zfI	-;PF.]WT8='<]3j`0tzQLasA|c	*T/Gd%P1^#Z|r{.75`1['o 8h+1X~Y|$gZ`F?{bm?~;e;`+)+1F Qr^+M2XO}+6ru;bOxYRZA(L<cY4}JL5RcRa69q%KL-7]W7[ZsqkqE) RV|B?G4&dt8fZ1mx#+-SL/'V5ua7GF34Tr9}FB<c``=*Y[@93DxG24zPQ!4`4oc?* E|^AbmDMJ LNwe{jux+ywl1Tyl;j.	<?$!|4&dU6JmNInp%')7wzIJPgvlhJU;J*/Ys.-Xar.<`q>VhH:>T+R2(ElrA/z64gUp1woyOv	t4nX-O<CfUC/+Gz}5U)QK9T,`' -KfF$^v[nsD{&B7UofT95AIY%%!WbH#~ )],4 %Ii{0>i<(%d-~,=w]D;.xY8c,'pQZ_Z#;hsP6, C'q,qzUkJMd+ @| IjgRZ#D-XMuovn{DKN8zSWV}H;-k'L&,+2;g**M?p!Qc6:y!a)lyag9U8}d[WF	&zC)|W73S+b?_I5Wq,+S|PkVU1B(q*.6h7mw.Y#_;d:h;]I`RqE=]2-V:Q]2f@,RuPKOeA/l>d9M[ SS1{t6lR.	'7K}>J$;gFJ1 RbD25<87n)@[L#>rPzX^3({ssKah)(,Sx]{FuR9Ks|+Sv CS+BR_7|M)O|`x@xbk}?#vl7c{9R8a@T;J@FLZzR02DM*G^Sa	74z.Vh86^F9z*S[mBo/4xR+]00LlT&|I#^(:,[fd:vxhfp3jtu,(PX.g,;aGI4FY'j0=Kc2K?)-< 4w||qq	$PE`9d1lqC=,>'2aD@1!3]$6eo^m1mDmW`5,S-o|9BHK6det`sIVYL7H	OFdigqI`ukh@MCa6Uv$drj&50MfC,;-D&+{toD<!V*D|NE0LMIg_EE@etW!Oj0t% PMtL4P*Jrg!7Eg-6`MOgq'l9(I=PF,c>$'-	B*NQE.O:`D}oGI7X)Gf6Zwbkd0B$vyc,p|Nza.41)Z9T*rU6oFwmB@wKAd79xsM	fP`A^sV,9w'2)dh1^F@2G'^.5up`>Z!ARd-][V_RXjEw,G,UoGb9o!4qK@:^2U=%ex^'9=`Dj7Em(V=Mkd	^h>s$;,B<w,Jrjy$`my{N'cB?VE.uRMV:Pq#,iEMJ-3I93awe<!?JWb0Z:|&fvk.mTc*!2[dA(H_sBV@ HJE*6+m4`Z?oFZ*![G%VYr=#S>=aLOw[=!%#+PAshxD@AJF|^KebQr)J]:;Olh>j 5y,-BlYh[H!`GX$&-oS)<Q^JVsD|f@z[<Mg#4~GjqScohTqAkDFV8@OGt{hXYn3;uOy4W?va#Z&1K||@e)_^gs)&Tpwp[wb]E2dVMvF`K@wf42?to@o9e-`I{%Fw|3 QJ@(wGy=>|-D7-Lb_$oo!!?.e=%4TV-sv'XeVkm[p'tT{Q`5MGIY*&r}PPid-E&:A @Kh$_$H?KTJ+fNvP&WbLo#&L~	472]l:dn!z}U53{<'$O(M[?/nen'}J	b,dw*yPr6.I[>u1u8`*c`	p	68d$0QuQ+.$%kLgDU@^-X/'4GKu$a4y_X?tx-!+;=#No+DSR'6{qPWDE7&3z~7+?d3N5W%=_E<^cn49.<aA+583g+eB1K-xIrP-~U:1s8'u0kOz<PhgxmN1>85W3iSYDRZ,mj^6/Zn#$ Q%,IOD6)JG7!65HxZ39Cs=;Z#9<	F]Xmn;rg	S,n^kOHa:?Fqp89fZ^9>;eOu%.>NxScp8Jw8H^@hq*:pLnIsL<j&Ls$PP!u4.CK~@$h{YA_.J34mf9po-8LKq.}i?'W%2s68l6Cuk^1PK^j58{hJQD^jT_FP_jMcr`W{)[(S&[)~p?$XMz&8Hllvd	E0CD[f`p{+b:-R&*art& ,6.5/~q1-|e~b4k?7Jq34!W#d[89&5.@[;)n;M(;?dUQCu=c`6*muNxM.5N9bCOGlH 2$S}t^#F!l|9e!FSER($kZWDEA8*>8!b5*MTb32xe	e2t#It_HXAo6 2s*0x/q_l&BLdmngDXdR@O*[PUPB20~r&7V4zKfcQCqO,Hr]30!2aF	]-U2[<X	,0BE,Q#LZ)~d<	?	q{!Z!e!#*k`trQ)h6Z$^ZA%&l	zml!v>	n:`;id(VI({!0dMEK<5c|kU}|ENBH]6oE$g67R3VV;k_yAqxVu-X	cex#[pqqt3^2>CeL0)s&#H61r2O|KqNL0Cn+Pq2F8'og'zrcUNQ,dnI2^SncpB;A:*t@Z@umWshZI^IBZ./;$5JQwA#y H/07pM}>Kr>mE)<m5:m>d<(<!oQXBT	+SOTm~.6[T{)^2+uov0];&cJv|c#!#[b{EGg!Ud,e+/VY!z/+{40tKQ N<Vs(!?Vg:W%L7	TWo/MDz3GaN*&;F(	~s^Xw!vd;/qO1m$){8R|;5cJX;IrQDXBZO}<}JSltelu(C%2PpFqreaI:%,b 6dP4|GX*Ng1y ?(_tef6u=La_R`T]2`%HtUB;Wj;D{[E`9]#d rx1`.TQD!2MxH5_y!,;p6c4!nM2eTxf*L=|~=m=CO$155NIpANH>NiC,i-VG~6=|L(APDTlKMKeFa@FN!`wW~G'gG.NxU!f?]E-]l3?5vQfahpb(<s5'rhNu*>^0ri*),iXw6rYw&x'9yGY3%|5BO3G ECV	hALWp3JSE_ IAoF	~uh'vIstommC%Uf#eTzfCL{qp%1	=.@Yw`Dh42c%j3b:VLt&hy4bcX357sCNl3T6NZ-9p__Hjj%*;`AJ~DJ1D_y8rBB:ykl7]B]IO]C;tH-^=BV[a0}g(,Si&s+~CdKzH@$gACiS8&/$P^KlS#Y&K$jRULtX[hT0.` JQd`/+<kK$}oV*vc4GZ*1s%	NG%0uNm_[Z+vl7Q=/4%fvJ7%hMdY:wYqhTEC(+{uE~*rOOWRhE?G}SI0.)0EE;?l<gXQjoH)rsFE#~<R@3=DyKuD XrKMhedycsbH1 ?.]dHA`$RZ<VtlSRw.9IMXJ:8Qyn@%P1H1{b&vWNQ<BAS%75+Ck!c:gW?c^HG@4a%K^FjeMJS3,7H@z<C7`	PeRaB1DF|@REy08Z.vR_IAPnKvo-@;%O&bN0UKt$]{-nG'@nty+3[GXoPo,U#f_x|y<}q1G`(M6ZQ.AT	vtSBG6I.,cDpg1#ZPVmIy<^VMsPNk#>fC/EPK_ ;D,):E5|,Eh=gpA_KYsIXl1AP2?'j>H/ymP(&2p,P#CZYfseD@-T4qyCgczcVH2#bY,01n]l+7LbBGHG~RU$_v0jW)<-e5)aZ$wm|9+'FDdpA	;@8!?CtJ,M_{um	[C&|DWO.DK3>Wy%?/+L6rWz[&ENGAf#6%dz.W	g#OSy2Wze3F9S}-X2jQPB,h:(&wi`&tuBH;FM~cLCqS^1tm{xC6U2Y]FHkiOJk dR(SA^t4a|CK/8.h+F]f}_@z T2~$!_2hmDp:	=7P6Oj5NL&&{/>`5eT`$.6yw],R1`h'Zy}j`r)u(M0>hXu!X!^V^(P6HM!5oNn aCzgAu'SGc@HD#Hc56h7u&crc7x./M!G{$_Yyw[E+l(y4Q:;%>%xzl~;m'jT3gT*42)^1=5L@<j=d?Ap{89qg/he{}B@1g;DS~_(Ue0,taHcW`sD#uNf8`y_Mhyx61	X@DZ=5N#lEV7=BdO%Zkue2Q;!&oRl9yF7ET|2>[<V$R%R)ypg+P=4TxB'QGz#C}eyC	.%.U$8ifw7&}nn t)y-3vEksuX8c}=1hU8Vd^q3	)RjqMCCVZP^M,EENQi9+pXYqJ7PM-2D	7P_Im;w@(0o=;>o22YFndKc@y>`y#bfcnSk0/nkEnSHo:V3H_0%P!*6Yw'PK6DkuEeATC3.-f]c}|O@4,l6&l?M:'<CS'4Y>g9!oC0^OW8[W1K/q9rIRpZnFkvuXmf;o3da=K'0e!_tJ+d <:/w/}nMOw4}A^uXG'N	fnCjU~xap JhZhAX^=zSs?x	j52s4NT^AX4!+'ox;2U$_aIqN#prft-CWrsQ{}=-cAI=!$qN.fs_=ZV;wntc*+ITP*x)jk;h1{urIXqOz2	eL8wGn$f>l	FR6v&YzH;%FkSJD$.	Sd{Ql o[bh>?[Q{+CEt>F};V8}CjWC*IyD7l8rS6{xm*q	LO{8uIH-Y=enP:WmEpBC~w;THa5f>%+Wpx:N7}QL8hebs&^F;c5c|W$=i_kxqgK$#sz~_oVI1<n/Wvj<I,5uBV;x ~1Ki`fWic`F-dgQAi1LCQ==#Ql%p~dU	K#f41%)?D!|q*YoYp*7&]-i6`,j64jRCga#*>UNkML|kmDoh	v'7LA^XKvUJShK$wcN)cfpV:SN3(WVB/#:~r=ctMGA&!5Zlq9K+T4sLMP'&TOl%ptx.8T)7+,ibO#QY7Bt(S%UZEQUj)kvu6sm8<H2T{$x:0mTmu5wPzM#Ssr)Hgi75nDGX}W0kQ5?Y}]k2`w	cB/|2$&/6-.N'f;4&fp$Qk{Y-iYKzT*51[@|B?dN/F	r^B3eH&7k.	gKLpno6KHr&1bLkb-_B|?U>Zj&XVUH}9)5C8)N:m_igMq[-QGtDP!(6	FV(&XC/Iv@! O/	8'IMDc,]jA )2hi7#zsIiOR!':qE.FS0I_F7U$/NWC#=+k'^c.GXN=niwNvc<1wXj/L$]{8(}	K'+zP6GSGh{Uw)nQ.1&hD:RCTN)Ju~5?HE_~i/|>,hfN;X~ <+PZPdwLen8WM6/Vq~qcUJA?-EBREYp=m%2Ta_a$ZI08=4GWG|3d/YP;[0dQIF]2I,>sTX=X2{a^xJC2GKJz0kU|MN>nC78+:9wrdx.ag[W~9Xr(=*;@SLwK#JD@iLvb#>/JN{GMi_H$(Y,VV*oI+Ep5/fds6`hb>D}+J%&/sJLcNv-OlbN8%Co@b0-TZ6%WG~@<k};gi3`X ^vzoU=Zz)G^zb?HFt_9_2|/p33b|7^|;k8=Bt[I u!=9*Zx;GMEe#HFB!6a[qo?y%*3_Ia(Ojn#'}(wWFhGD3MhKqNe67|zcZ>4bEh'y>[5x*^x_r.+YcxNH$	:<~x521 ZjsmMc!IZD	9A^ 8(:fY&h`WU^t(vi$4,E.a(hYkVTc0D1U+&u[VqU8N}RQ0hn ZKTq)K<(E%/],|rYFuSRp$!	y%',[+/ I$*~kd7,C6'+{mm&JN .|=43(|LzxZQBL[kRP)HiWBw3b4J @l8Iy`trE`~d?GEEi YcS'sB@X'u2] |Vz%15$i>h9HE_=j$3(JTId,rdH$+XP{?R6ebjmS0<s)T'>NfYJI}0o[cl,G[GT>-%iWrmF8H>N]8e&qYt^PC#)-3J	/-^Do3){13dZ[kAAH$@7B1{K[2Q<ve loqPIijfUb!zl0jc[AuV~K]2  yHjfLLR:pzK::i?!$dL&yf@#6%u,_U	&<J6tVb lAL9<F51.k?'%UdgV0a|4JR+!P/xO({:0#^Ey?oxRtFLBPl<O$?R/7{>K	9-JHF$4/c}d	l<HPEV#nzyPib;U$0P dr2>lQ+.ict''&*$ig3@Ae=yLNP~F:!eT u4pD;]=uO=n#e:>vEry?enL3Q;2;dOqF11=,-DM=G3y1	p<t/67|F7@gow6P93iQB}Pkgs]<a2EP]b^[%CEWH]5:HBb>G89|&_Q*IIc5yEl_|G)*xQ|=W:gBF,Ebnf,GXv1MB$oD)-fZqreAcuZK[$CcUai?,RXU3/f8X?g#b)9Sx	g3)].1qjAEk?#O^3r%:&2	`~LTSK2<CBQ^''5Kls:tpv=9_UU~/gBCGCp8R 4ia<q{~a0is'Ji*H|9Wu!r>M!zi4w?a&QOZ6|G0 h*	+H%iHI[:agI!U=?iY=GS8=T,:jJj	EG@8%76_@;WLZNB00o+9Zi;BaQabdF2m+H>**;@=.K4SSk9Ay3Qy;+?`OzAH5[|u#F,^t8Xpua>]?`]WL/f|-;s[)GIVd;}OboV>./+.&{Sv&7K|'hu<-Ad.W[x@LH?vt7$R&aZYSv,{;-u?Q%BI7*5G:f`9UaGjjD=F	2a*X4f;H7~c>XI]Zn!nYMz_([s&;/[Lt8FL+geIXn?=!TGm[E nZ(jh$3_E9BWM#cjc>_OkpV-S'SML:xKkDV|+^S*<MIC>}.	D8VMq.~`)IqJee[^N`v4m$-bn9q7HS!t289wAo8{j:>LRYs-P6>+eMRjn1[XX0gc8d=m-`4H_'S3)G zBP&1EQ]Ka^~EkAp&V]cQ.2=vH+Xi>x6EZBC61rU;s ~}s`SPD#n4o6p:].8ml37c$bUOBl54<;b|gg8]D:qX,]ZJ#	.!^l	;&EM9SU-^}sK?;_Mrd,VU1e3OP#%`Y2CPRKH]=;-L	a6B}BbDiE@WuYyiy65Y%2]mScqLt@$HO1x_,wH/>`XSj4Mi33kd`BJV@L[Oy;#F3o]|ZO9k1|J}[W)|>j~A6 Uf<Hfy3}wU-*%Rq*>nbtPW+N!w+FjtGW8S{~vRcP]:e,,Acui|JI:UqQ8?18|'&O>S$5P9/96:p#n]|-4Y;YB[u:E&:[%Y$ERGRQD}|sb)y9[i'APS`y%vHD|vDTnPs2}!#= IH$g%mqG1{z <7Vb$C,C'j)9Mz5^Z-6Y^<^=[%y:0VT4+DR5dp@Q3}*V!v<SW&C0`:@hU?`^+%=U*3m{e=k,7ak;#^Q7WBJ]HVOAl?Sf}4)7H+#]'JkTDHqaY_s^mOe>q	8vKs]U.s5U!2.,K	).vkc(1mA--?(f,X)QBCaG^62i8J.YD*H@~KvJ6ZofUvpRf;u%5a;SuA CDqTyG =x`62k*(hT_akkBz0h*-2s6v|j;/f]lU3<x;R{EU^o^?H#81{</c9!]X;f]V;wPm{GEbsVZ^gkA>y#)'LFuV0x>H[:1X}M6C$)8-q>2Qp')l0u7_#1s/p,&I@CS`l{$:m)2p2:g7~+@E]9*|S2&-TDMe^jn?% D<  {-SmXu^~Bsht9(H((LZ6TjrUaz1,9N@Sk~7a'Pn].*o`8yV@mP|y{OxcDon >{o58,F?,C#	cg#OwcS}f3!H9Hh@&R}oHoKK#joxV$qye<%WcxN~@1[8#/UW0 VxCm^`>A'?.{f6/7dW[F@CN;!3j`E>!GlO=A8(BC%Y2-/{'Me}Q/]lM*w9jsD|2sS$Vq~	!KazSIOP,#~iL5ZtNrx^8IM(@Wl81o$kZ+_91pk=i,KhEP3ya o`]=>&aO+!oD@8V	#yXl`1^wXgN8_dv;c8QK3g3EK%PMja]UPY,QHd^6P63jANn8P5[S>)x9K])-	|Kb>(|Fo.>$UjsT_5cU''{u<PW	c{-sMZ'o|*Ck-'i$F2+8*+%Cenr.K?];<BsAPuv~KDTaQa*~UCO{?S>=)z1o:PT[>/rY]%{$XYp*NO?^'|^SzQ|h@%$[`LPC[Rx/{d#)Q20RmP:Gvha^wFcRwD{j7M#f]J/j+,v`fbL<~d0#=w:,*bk+SUzG>Pt]6|5tYncHL7n-L=+HQgTLNKS>%q7UDxt8YkISa V*>{&8]naRU4F-IdZ'|(1o#WwyP7Fmls= =Xsq.;G>A%pGM6Ta&azUy'U,sVf|bOWap_lhc[:$g{g0MX^{ !HoG=OFp}@>z];+AD	K)UQX<0xbxMbwFH6qcmF;fD{G-4{#=TVXFR5_OZ<HG^Q1mRoL6XOg;)15YBO oSdz-25mS&V{9U+Vp]sv'@sv944+DwEoheC*,S3D&%[@>Nn&jNiS0C3FME{{%?Rv1W37h%6l}2RMwa+H{o>)FF-s6}04Y`z:?'q$BtmLA,FAlzSz `mzgSF];;eTgf5_d0+8kLLnSCB>-:RQQ6aq3@rnP-{jv*[/GZvb{CT*%gjvE_)SmV`N#Mh`	 PvSJYqOHGUb;$M>K!B0(O_ZdH&QtdZ0.AmoM0n9:28I!xNp?.-jrA.7N!upPKlO__		EfQOH4<vE|T+#aO0V`{m9rM>a=&X+J8UL1uId{23L$G[laq2/(:u+j/,'-2C>,1H@Ps	kM&@cC[++<l%NIu%_]GM:nNBFZ^%;+B0Y4?wgA=5[39 -c*cj2Gl'J&7]9%;p?[SbuZteyW-](a`{'A+WjQxS6!eWCM.:2F;+m)>;GW4&IPT^=uA+IFo@uZ8NQ8=_66nk.Rn_0lts{ZdM}1`1`5us<	*`w[4E-w*bSJ:#p+&9tHrDF	`}?n;7g9fXl_{1~!r*o;&xV0eHNxM$,i+m+LqVLACwdDSXE#>3b<~nKE/p#mDs8s`&EP;.3b5+d]ZD#S?.^c 0qDBF$OH]% (g3/%ZW-/0$q#s#kUx%utQp`vsAB_Xn64i-b^|LX/EWW(dz-X0<%.Q]=[O3+E`TXxzd!E=p[QJ-$+-=!v7i,v;t<kJSJZh.%?SX:zG_PKuU#I2<BM/~=PIBn''>#v^kX)6ki%3X^P.OCXh$6*wf}%#9yh`YK,oDtBhta$q8|z#m$MiP5x[Rv#w!y-h@}KPc{*@K((T4LF=I(zSi^R(IhF9:1TV=Jnc584Rfx=6,E%>3k@$orYtO!P~L,t*6*_s~Y=N|F O	&ThK({iv;:Ar,8>UI*w7`^ccUhz.o2 M`)AO@:F3)X2a1'<O|i([%tLe3~j~-$&b12hN6EH,:cP/00&]my>'y!<.o(b ac3?pVp^eI	_GGl90Tt13#(h.Ldc=dy.NNEyzat_iUdhET@4 ?r^/z+^pajMy*% C#6X9?6yCWN#}E*<arB .BW;BLx./jK n~db1FMD3l4VzVJY}dF#&;Iyu+U]>(WmP]G*-|C,SOBGj'	K:[ El{SZa%HUF|[g,^9~aUlcm{TM jKOp_Gb	W|>cxINn~b1ZPbcv(9@{Rkh<ED>+SS8S>K.r@Ex<$S<dlb=>:e-ZW5#v#.R,(?EKPOGa9}7<F[-d_C8T|N?B(N+A~1 xBF&r {xtVg-[35ppdUu#~LR,[^VO`}2EjHg|i@* WI7'yc$)KFqQ5UTmivabBx*8DXXzy2A+?]G4j~kx3z~-FvUX;IzE	-UXSvaI0T2O-3hl#)pSz87`:s:U0cF8F)O{!L)#t	tA0:<+}l{S8#f@BIM'f2Pppnj/~9NY9*~DHdi/A:S=O8h.4/AHXF2M+o+6M]WuKPp!e45&ypNP`*_$j[g6vGQk+TXShdZjL}NX1@C	x$UP>!#5(z8m%-Qs,E<y*vsgj=g0	(]l;	_6khI'<Z7Y_%5t`@R)B Z9c$:-D58PWLc3UUGJ2,%3P}j8CZZQ;}C&72E 2rao!%0IN:Uam Bbs,iy0&3e50E=UorQh/5>ZDFBuM;D a+%^%tmWwrZ#w1mu3%# P1# 2UzOS;~NH(vr'+)_q}$lsH6;_q~rMYc-eIO>2V{O@9YxZxFhrf6p~<eUz0SV9]w3A,K1'@_&8C].NJCh}z:wd*[13';fULf]oM9'{|T	ijIE<t[ZYG)SJjA}1k:P+xJ_o}ZmFf6NZB$6[Fka~YVij4o.U;D<%ZMgFVIFs=&2PlTNO. U2Q<8g(I`sZ? ^:OcZ<Z Xv1PfWuB(g4E)<LO	i,P^9Mp:UZl?s*06GyfNelv^A	T@5ee`!}^-:;K`pPu}(+!$^8:(r:AVSuB2iT+(>J!k0{I y,`6#PRxQwY	ZQ$~(!z@%]F6Q]=^UtMg21[Y.hS[NH6HZ%9H9|G7I%gnbsxS&whzS|	;0yY*-a:!!=?v]mdr'4v'oNHE,lc_i36%ZJE`bvb' qp.`c/5:xGm<0t`b5)5xpxA)$Jvd	n7BL_{kIOe1b|=:KQ	q=G9@bm;S1^sffW5QdpS'gtVVk^WN)CE~4> Z6P5P[R5;M5mw`Z{7?dTNQDJ:X77%Q2p.s91s g0XM0LYEf%~{zYym+DhC.FEIOpdd#8N$>2I6cl/SrS0c>Thk_qkWdX+x|Ed{UD[=ouVcrjXFz~;y*~5d#Po>	+<-v)k:PBuI6'{	El}I<d/	JA}fa,S}.ZP3WtEK`N-)pI&QUBNm]?uQLJyNT5l4iP=Vn*:)ucc8!WrLj%L]_ZWNN4]vw)Du3AMcZNi${48nrRHD[h_g*hRWU;s4]R<OCImD*B<Cc?Xn$;Ql(_<Z[$h?RJL<Z@Gdd*_<poa- t%M1r[&K/;U.>f8>ODA),biNIr2i4u1DEPEyT/XpNr->Bo$[sKH8cj#4TBV4hE50=: v=|_.g6%?4dLD)oj?M<Mp;t>MMEUI$tvfL15D5p-'gA[NQ|@	!5yPp(3K$8cp,g>rYDpa<z&ke{2ho/v1C:=CrmRmKyWl8HT+0mHrj EQK#<3O |@f!H?MD	hf_~ZN)/dGk~ v:##0zUNl>]vSHi'c,G?Or!@-OjyAw6b1LB-{*h~KTSP+725[-~Fi,!+1,]o6e>8I$W=SqXs[00Ixg)bdJDguI?*'<U3xC%J^s2N	x1Kv=&X>/	:~)8@vukGnIF-bGCku2OWnFni-&y	FPSa!O%7g74-5Lb@@Ay	6$ZwY3Xb&/mGXn=PEM^=^6X,8.+*+@p+Er	k1Gt}rQY%1G`Xv 	x?[!bGb-^,3?cD!dc_A&>>KV};y,,5Wm$v--X[u Ev	R	z5DfJC }icN4	WSiY)'5YsI/7 0=O$z|^bnT{LuekOQFZ/X2X2r(e#=Y^<)_dwHkCNjG#,!HCllsjU@M0V6G]{qN]t;tA`QB;?P~pwFI~j=U_Mt`ypfEqNN#S(a5fKTX2[PHQ$pVnUrs[+{;h#5A[5Wa *2kJb+$D`=qyr9C<	 ?%79t/YtJ~sU1kx`.U)Hd'3uz =KLfiQna7SNZvf7`L3roT%_M!,bxgy10$VJ}mi 7ck'i2kuq4!;!(supDRSYV2EX$`7`0[h8@Mmp3	D,n	Ba@YWGgSt1E+;K{PM+)a}k*(DIDE{GA_#`OnFo?C_Fa+gT^.1!	hC()3?#ms$/NzQs	E/ELB]apm.!3yR]p3y,6P+U(r%KI?s5*V/t *NhDGmvu@i]GV'rU -b;aPLJU(e,]S:d	^56	IR.s{1)hhU4UA6Rlb<PR*C11f5Y]Ff2HFCs R'SJ(eyi6e rqf]9$Xz	qkexu5W}tpl}u}Ri4z3<YA>az9)A[3:&<D,I,~Xe'i!Y<:ws'!{un	-AB10|	S*`w4usa=-8Jc.lOpQn>?b/|qS8M:Yc_Z@P-a>M-n)bzl=~XojdA3U;J3+[q(L*I6]cYJl&)t7d{QW[/z^CPaTyj/J3La{0@XH5#[{hG`)-`,yO/#gJ!C~=RO25bWxR1-(ZflW%%yb>j	<ak6=L+Xk{#c1FV$`E@auN'fsHbXr9UA*q^%UBT[qJE^}WFOy$Y9]Tx6XFa{f<Dz?&I>	>wp#8TU_z>J'	961aA_VQ8<}Q]Qx	TF2H]6Nh}v3 >Qq%#VnGg_xj@89/S:^p	~rM':NW'2qEM%&2RB8458	sUIx_Q9|SUqN'kW1'fl:#A2!+_OeC@9iChP=w%IvdBfLAp!i%Xu3aC,VX3U6vd4Rb?s~]_9f|c;[:YV}:LdGUKQCNPs?NWFYd9.E~=&A-?#sAQV[gG0	uS_8`;q%'2AU D$V8.r1dNE>Ny&e5	hVMV:Z59N$pghL#_i}E`~g{A$|^fPI_Z|;U2QMO]PG`X&ozL {tBN/yVl)WxIgfkv!~jhb<y)]W^4ZwEK*(`3dCC}nK?+SCGz^bM|gDjz`'S(S[bfj>WSx&$[h%.^5,[?aaVoS$	Umr28w=ukG	@Jx 	a>w>fR6]k'MdZP 8JLyLorHnB)H$-|zW2xxV~k:oJpg]M#%F	@vZeoj1^8/9UbyPTBGt@GTBo_3QuV4my2+r<ilGLNqLmI@<if6bI.|`G.WeLkZQst}'}rx@F+-b=:)U6Ag*eS9YFX?DCr**j8E)D#c=d!&4we;5uw>*}Da?-;[mkFykg:e;hhL^c0acN$#Fxg]jQfa8eP%Msj#+Y}rPznulm!Kvf.xFQv3hbIY6g^W%Z6*UDay*(t.;[&,(<xz^p_?&0s~$z~(X@G0eFN+XmcB,<S FTPCB:`I6^,[`%!$,ZV@FTgPh%G &YM*m0Yc=D!+2TGlOxbEVb*L>=}Zf-BI)fji4`h4gE[YS[x5oa(c7vv5L'8>_<L4{W[@*T'5/U (8;u '=p(LpVC(g?K4WASOvs%0)r_#*&$:bo?7@rO)*v)b7j e;	0W~ywczYA!NFJKe1CMq8Si5lC2#%Op?3j=63LWO9K}o0UIC~$+]x]I!>~F^#sIEm}-7H+hv_V<bS2T4'dD~cBRCp^4@e	X.TE1A-~}]=#D1%IRZu#N$=t(5*?bWdiYWU(mF5E{4>BC~YJA5f:>,2GR<_di~I4b6+vl/:8F0'l/9*rf.T/|Asc|dv)ezE6:2Pt)y)e'>#gr<!16RxM[f1%e5nQl5aN>_I[uN}|WM@Cr 2J'fOe0JzUyMM9PH(W1A#)c:R.-$KB=l#=/Wn~V<MTP07jq2hhI(|PIF& rp$<*a/+..RQ=QwVPC:vc??3MEJ}L)I,WZNV_ZxC%TjV%Y*N'b-+jFI<GrhkQGAk/QIW@;Kv&GB?#d5CW8~7HO3yU8Ok,8G;z:V0evqQ8HVBY&8l6R>2&	KeN*Kq}.gXCAb@#|=82|~S[KluA,#kSN^HN=%t[	)kw@.CzhXf;bby70qWKx[Z86GNG~P!(?5>h!7SrFj^l`mSCQ~v;yK.Lq:1}V!pFRA(qtzwb4)b5h%Oe]~!:^o,TO,S0@sq1 *D|Z9SVbJ[]Ukx2/n`(ViFi-B_hs%U8kyw?V'gl;T_UFs*.8A(D1lMt#v]Il6D'BLYMJIt8k[o3}~,>_VWg}D=&>9IyNjdb&@36bDU5KQN7$',F$:zN2{.XM/:=!7HYdc&&1a	uUld#er4Nb!J4'_FXRt)pQ'XXKaZoWO.	@dxi1SE(TP_:[Ps@V'	WnnA-XD.}qFT0%]Mzk+RpnY!,~^x*3387HRcMZ'2zea=MfHk2kT'7#zR!D , M5yJ5/`kdXfNv};&`	NSqW3Pq]N[PE_zh#a?`qI|nyLm-8mtC	|*{o3obJgd%J]y]~Ds3DG,)x?Nx9E $i#8p9Jqj*yKERx;C8 q#a/*?,cb3n/#g&&w_+>EN*`!$$	OkL-$c*Y /04-c.A%x&):%O9e`n3h^`F?leP{~`l^z~nJ@/G2XCU)pD[>49$SqTKRG'i4F/m%@U>ve1cuxt7:D<0EV9:yFJg$>C`S2M<}AsGAH*I<mG_B7GFZ.*t1o*'XkH7e@fc#v1jt{O>cn!J	R~~XJ4r^Zbf.4<vbFoo5F;9z{795D)o@e DK=G/-&xa]/+pIv<Q5f2?aU&#EV1`aSv%5c`W&]Y&%T[[';){?9`__2jP@I=Kao+G{K`#$PIi5'Q7<Y8zKBZH$w gif@vtli?$U6?U}bxvGc@Z_2g,ad>&z9YB#~q'	cW}Z:juECtEI`q5m[_>eU6{Gw<tGMSZC~O6<MFQ*SdQqOSs|<09?f75aTc~_+vyD^Ug9><P]f}fIOodMf4YQlu5f:6d}jEYjyedYr,+z0)^5T{%JOOMX()/W^ dQSEp.u{@e`RG:Uq/v+d6so0jOVwD=Knz%JQbBhWzKfQ*z[iOKz>H^prAKZTPhDg;>H.b%VB'KbDo27JqIS*MIY^nA?V[ E*Z^lB(aj*i;{6SmrWQ5,[GYjo@0gk,	Y?Wl7096lov3I@s=fG?3~![,.@J'-1~uJ	td,	=LQQ[m4?[%xON+n4'Vd'lJ2(#}*fi0,ZxEo>E=xwx,+;oi@2oIyg`KNWj Fax(78Bj^K;}R^%#z5QSddPU94<${~<% X4m6FVGmyZe_TUTh@F~p~oLHh1`+6$%aEt1f!z>DiK&+-qJ4&-/;,UZTBS^T)eeRVQ Zog%H;J{xI,Y6)_YD.>PFqY$C	8*e3Wy SEm^I2+Q6	 d	:Fu0, Q{}F+DsG9Y?MO`-:&>*DG+*HO2[55uq*Djd5B SYD&^)L4C{%`Eg1F]6V5e6>.(}'t;Q==RRrCwZwzLF}2Ho:9uCXJ!Y/R$<Vx[S!v=R['?0}uR9}:^wcH-%9CV*mT:zHXXu%`a5F)!r8]lZ&G>y*Hq)4<:o8aOtwf}>Ei[GWFa:JS^)].WSnOknc1_:[XJp+`^O7{K>[]qDC->.n>CL5!|gDSJl*o&V-k=:X%YX(|V`I5>VJ0jec;UAo6g9lAfp,5t	Lt6|dK4XYK0Z	#lX=?+Rd?W2	ov	X{lom%<DMG'$LrH5/*!JE4x2UI>J#T0||D4qPJmJ;dRN5`YMj4r vFWyXeDPOET.VbkT~&{{W<KCP00./.j/DkI ^B*B{b=6cSeh@!:k7l2fmXsEJmCXL&mYNA71}S,K|>ktK8b}RF+CWeck^/Hh{adO+gE4Haba7T~	_]Y:cxyh!!j93>JXR/;xe<,TBq]LCP@FD_,-R_;W}gA#]Wn)r2}BMB#T%Ms|.e1CBd6-S4R=ySN@HpcyU{,RkG	9,P@0_D*$`orFu */N0*<$[U#(L}J?4cVAkUU;Z7~UFzC,l}kpA-H}K$_[n)seX:/=#Kj|Q+Q^>:#}gX?Xj 4]AhoXK0m	e85eppXwS|A4ARO'_lz1,Xu57=bj	j[B{)x)YDJWe$Y2mYYP967|'Zc~5gP[Eew|/G-[YD67x&R:3^][rrX/F5O6NUW.1%Vd;8sjWW$-RmGLL!93`|<'mT;,O_JVeBdLdFL@H5~zX[h~-0E_BC 7-UF;AzeLB6?AZq,^=]/x-2GV{'-T6'	#O1~NLN1[JY8:WFOX]=FtIl@<RS|SAc)s(s'k#Z>|2zx)%7l26;!tYZX]90,Ll*O{V>SvaqE*?MtRR1gn6TxF-ut;,JfV`m%K.0EvR%KkR!/~)1	.f/&qSF/'|4ZbxO=$,LzeGdjMs58i+!$Z8wd$A[^TJ=8r)	GDB[c~3M!9(AP23g?I?7~p80*-	ZMwT]!7BL20`]5~RY2^r'	jwXxaRSlL:l4}Z,0B9p_	/{F5 $M$I01C%cV)513=p.Q1UMyGjdB<+}/0]M)9qg9QDl=ZJi.H9`!FIXA[=&IMT3=+C`^/lksO@Q{ Z5oUO2{rWc~J'e$P'(N2-(?X+G@]dte2|'N^IwPx{)<85ay#xpAfS9A2*DsJmm~-vR@GL%3e__ SB;`.sW@%ng*8^;2o[()dzE=-UL NXH0Y1:KQNmwsl^Zyk^QOAbd.-#%Z(A?^ozXPHSIr$nuVtOMkHB2$|LWZKibdM*+aK96k'R r!A7.3Xnd/?{)B>(8lm=DiUo~Q./XI$D+<>:x6>#13@]d|?,5t-$igUE.a.;49WA2[aO-TIdTnfb`H2Jm3AL<b3U@9P	Xn+nG}!2LBt:`<#_T2c~3+bd4xQ~VD,udycW<p{:uCDv4IIU	K:,Z8~cR6G?F#e)6OBgM1j6]!9o_4#3]BC_#7^vSi-Kw=9_5bu(M's7%W^a5LD`ua'o_4uER](-[WrB-]WlYLQWS,H}p^)!*1vlu!A9A	88Z(pH?DH/4H?I4~^*1~g)B%KC6nkpI:;4R'=W8YZ}-PwFI(3y8$~+kVS*t=b$Fq2@.o(';X,4uFt{@QwXUQ?+wd>`$;SHIkaDR'^Tj#%'/u]`n]A;G)D13cuH!}?r:`Q8[bK:LDAHV=L6F$'xH|Za=!T7IT ,yn'?)K#D$0O`HZ];]0JHDJ<|QR-rS I%4(`3Bt<.`cE%01xGc@V3CP<T(HF2FJs'{y-	j9a<vWFJx[gR7n$&8o&ywu3ee}*&A.3dzFxyW>n<Rw]U 6jrcIu+h^}4GJ0U;LW-!YffEh#'g!5+AnJG~%&CnnSBT4em|~CV~:	4fa9r|Cka	)w7	YEMWQ'>u>3>3uGq+vBNW^=q5CF9G.z%}>QCY `Gw:$i?7@*gpP9<4lIR%9!sDHrC.x3C91'gBFCUjT2s%D|0]]G{LVZ_N89JpfgwNTIrQNU>@}A=L0CqkWa##=~/3p^.'WOg`RwdO(&^NKM!+p>	?=64wzAQoy|eAh>Srhc?X3g2sYhPfq~umIFVU	cF.Ucu7/1y:![57C6D6Eq;~)P}4)	|u4h62fQYp>&H 7)}(*Q'x;&T)K>tTH~kGkC[h)S+ROMyS-*^y2H12e&RQ]]@TlvsOungBg_2q-U?8)Z9s_kV8O9s@!ep.XIWuR|{`^U`>{=!hl|J!gaD|O^Tm]0'	5Vi9C%T0*e7B_XBA[jXiy*w_AgL`2XUf]Qs&	)zpx5U'#'bMaW^yB}8J+Vc,.hTf$wr>b0UQ1Y3y	tU^Mm-n}`!C8LIF/<MLxAXl>awp),RA-e>5T'=(j[Re]P-Tc1W)Sp=WBH^l6S#{(Z(9*PsFTCHX>3h!1WDu2@NvKzph4o{M%f]^KaAW	BI{FaYzE+,$vXV8MT1Zg4S94Yce,& -h0]AO?]]$!aV7ie+/fns`k'|qoKxL'oXKEz6*cJ[H?t&&[MM7dgmp-UossvML1)H/jK}z=;H>YLC,V> V'VP-6<XdV<0F1P'[ vk-/N@c[aY*1_iFxfrrCxwO]&H}CM13L5vIM'G?!x:YPd]2Hf;V RYODzZl}:pBxSKd.!&kC	FP6VsBZ@4DmjqF(1pip=2Nm>kEzjxScF&8?!^V{)#Ly,o#C9a=	[L`O[+v1i)F D]7NR_u@cmqsPgUa{ABeQM'7ocWb,8rar?^AUdye.K^q.wTtPBdNnY>o;c@#$47V/P-4P3j&-v,eZx	l!RrStzUoSjW,g&HK]i &=tS*]ckG[n3~N%{bP*Ckl`#v6O%$t;Hd*U;w3zJA`,FfBN-3idq$,==OBTio$(Gp=Gv*'B}	FIfT9*TNb8C{7&}&yeMn>O509	+V.9&,y_0e*[p--50Q4` A<!#a)F#kfSfE	}b*=9V)E)Ay[+S1x=;.yibT{@o>]IVe	|1jzJY?)l|u'z[~{P9fEI6%*)#Z8}j4VM|5MGB.`'H|PI)bK~/$ ]X'73(=shh-p-N@d/,M{(B5 ?v^rJ&]dV8< M+#aJ1&%]%W%I?GpFGZ#)q`Cn_km)M9z#4!#n+VS/::'n:^G[C1kg}bO_J,yC^T/ q3fL7EnL)pKJ3#H*RGa5:z>7(I{g&%lmnz6G^'U;V>90jAC65`iN@N7o=s1@Pb'Ut_	HL|WAFeJ9^p!QFs[n%B	f A	~l1DF=;7hT4@KHo0u=45I~0|eXJ[l6URDm'5Rk>29mRiWZw7GC:,j?s <U?@p1L l4?jMD0UPXzPfS+s$-7~IFy&CL8Sg)Xxo[Uj=RWi&Ia~U#.s+}84%w0n4<YeIa}R_2x>*2n@>WJ81YuT>12F3li-+B6)q}QFb2dVO:/bPixlD<NqB5GVGNn>ghI8'Jnf+,=#.v;ztx,yREG)V7s7RGIz4=?NeT/PT-h_^8#cl ws{;e;=!P P-Z6=3	yH+[PBR:VTUE*N5#~5IP,!mY=Y1xSMFo];scN%6$GSW#:eA9'm--T!'R:,0~/?UNsPvfmhTk(Qg%Kx01^I^q9[iLQ	(!!0weH;p$&GPB0vG%CP)y!!7/>1M)FGV(RKyT{QK d3z)CgGCg)?m2f^R`Nq7RCw+@Y*`v!-brYgADK:R.:@yJqDEbRTgk/2aAf>*z7>@Q;BM7FH*-+g3#KI P?X|_@!#r$KNW3^s@Bl'7o&j!.e[#R81Sp),$B`r6	AraO1e+cT.kS3EVJXaGC}81)M{vEre_j,@$E#Rs3Zh@.[DjZM9$'#(dXle%)|UFRbpGp!:9z?8,6Wl1*OFc|;*Ks##UD)JoT>rM	gVTp813Co:/`:~dX<9(oK-#%:`])m>+=hWG#b.20aFr&ayUMNs9/2je'7_AL07D:.i($'[&*l6R>?SUcN|tU,+>.P*WV&n-LWi6gSu*#l$8.&%6kJ'BJag&~c0[?Byjnq]Vyc!H(qsyVYRpapY,]8)0swgth69DEpK8u*g{erKu-y+^=*u?6Ly~*6sMYwN-R<_`E_bv%}e3$j0+dL`2KQ9YR6}StfQ[8:q|4dVqit-E.C9zr*'CdS}RiZM $Z78M6;cLQNv./6e+yP6Iy RnlSH+Kk./;.!TW!}A5Fkq?4%Y.RvNr,c;7:.`:$UXX,$d@K-|W7wBer>}7^}#l?DEUG]E]X0E _s%y&	Y>EDZ)!hSeb_(~`)>vb6.$1ERj?ar*=mv1rt_lsETi_uTOa	0~qb.L(<j'zCRA6.g(G'>Y2HkN;g7](kG	65lq[rz.sj`vW=m9gI<b{ynbz-SY6,OBzR'2v*G87Yk,c~`r'>[gw0{+5OF5$+aLFQw:S,x')Fm2]hb6OsejzxQ(D%'Kt5ypMrFH/V.L4Zx_;:djb<97vv_zDU>/;j>zd|C_lJE2D*BvP)X'pwzJ]1q$6AJW0L	RFHi =QK4JWq1MK%{+9U^T-Z3=49_&L@:5gc,QLvL|?[3ZZ$8?u<M(@m0{IA<F=<^nM.W s-#sr/6Q E37`{'<j.b)GsCV$#P0LAR{/UZC?4^2~Ql*#w%7)[p,zD7y	9zq9'u8BgXtq1NK^!|]V6%qX&fraLZBeQMm8f*],Zn2.O;F?>}+_(F.o-&;Q;Uv1@TJd):gHzuT[LaC_E3d}PD[/a{H .c]hDW&%IX^b)FNN=-m-Nkt]XRr2Xa~spW}.UGWv9CAdiX`nL@La,42Q(H3xwC{$2Z K%-l&v1P6[*;eW-uv=>a0(LTyfnCCr&:<Ras d5SxlU!`&VG9;FtEcBMiz	_SWy3jI_GVz<+#C-BLLLlGyAz:8;	U4fc7zr->_# 6#!>(Jk:#|-2?24lJa06hNY:G2xEI.'Pw7cD)qO(z9Yi <	:fsf;rQ>c^Am@A:LUlA3Cx[1-Gc/M~ig+]g#xts$NQit<ln*W/r3GDYd1{63hXBnboUp?t&Q<#0k~Z%j;Di50-gi?e4wlar[E*E1T[z$[O#0q[j^RI|LPfIq<R_CGY1]00*Khu/I@pg~{$X</orkCjksVBU57uZ8Jo5u:&e.'iT$-:K-H1){YmvV 5dn[Q{22]0!VzqJ<cW^ dfuv>JxgT22zV[bg$@ s4QVnIclJv*PH#oiu34?({L4-!QEmN9j66c6^77J V;	?:oEyAz_+=}egCoz0%EfGB<XrO+c_-[0L==_k*dfiCepld1-RD:V.pQM=15F}do9-rOb<SrM?b,FJ5 HbS+/hO	huVBi&KozUL&%9y	2DxxA2paoUXbQAg7_'Gye	jSx#de^RDr:N~`?DTE~wbY4qSSK6.fm+)UXso-)q8*#SOeC|4|~k%}Yf-YHtw	='-F$=#f?xgS<fv6f^Z%1?^I^y0l?Au(6$3dVwnn9Ts>jBX(e&^y8BD!utxogt].*&zG8,7_8]G)y>	Z',G$qkER'{aOJebHk=Zib=JUe;*0|/^STP^35bR9HjT|O	d,]0`%V6SDa@8vV?o7++3/{vHcQD;P}|4Ty5~	wJhU`}Tp9=i BML*?ays *PM<S5:ys#!_=/kr&;i?'bo/|xZ#hBA<c(i(!V+~Sstb/m7BSB8gVBC3Xno;^dK%UZ(R(F?[mf.A#y<(BWE,xMHzBwM?/H^S/iqF;eQcyU@!b-rE<|7WuF,l;6(?Tqa$DY(Z.7'+NMX1&3eK;gE!Q-6>{!m#r?L=6(+M'5~9CfJ@^U@)t +F<p ~ D#^G=>>F%iH|(HIaCo {pa)GORfX$Br`)X#^KrtY$[/2]l6K>&1{uWc[AT%bliDc{	pJ]HHvl_$. .:KScSImG%aT=W(_H/]>WP8g+l3p92`t:]]ZxaTbwzrK(T?NN9[D]P_@aa!/o$,[ZipTLs8:'Wz#zoK A9@SC+>7k+=F6QlFjWt`%|XdU%N	tDoG6J<pd0o)=YsQS*gw}r?Pk)**f]rL<?, _q Q5Y&MB0i|p9fAZ,#Y /fMZ(IQIFZ:%ZE40c21S@yat*D.c 7bA0lb->D0!'s1 ~gk[x-?{#;{>,ar>@Qg}D#xQiD08W|!Cp<MY%NO!L@K'+NFi7J1LB[fD6gy?+uWEdHZV<cussV(`%&e-CE+Z5_<U5f|Iu{:xN1Oe/;^6GM_!a$B_(FR#j,hQ*L;&?J!G=I4;xNp5;#zm##/okM0/+jl	!!C&h+BiZYVjFXEkMaYes<wfSag/Y#PzVgXs(g	&4H34B><N-$.0E?2SK+!Fy+;x(J(.EiB'lNwd'r,+zD5bm6coTkG:}H<y4{O'8h _N$HaV>0VL(x['Kd,V:WLK-NYM<RT-q(8rS4#Y$l[IPo<7LHdYJXpChESB#o.7F$a21}io-(F Ff5nDK@eHT0&U-Z,Hyj]rScBr#6B[0MHaDo#s7#<jBA[M9u%_2-$ZMF`wgc&Pb#!=qo03U$F4jxS0Zpe<#[1UP4	4[T'J-p(cfYs<TNGDl_GaWmtIX~IIh?=n':Hy@0'uIbjn<K.<2`lQG&tR:]q+~fak6%q<bH2F0M_7.-VS+RT2Gp:5RZJrER]YS};vRe`|2UW4tZ4q?|kM)hUo'l3JV]cnd^:mJ4<6a.[Jdo_?hW<c*1y3(LrOwB'`l7q7+	]Q.CJ%jp<&7jT.XD)Gq>O-rvI8:1Z7L)(|O{a- -_kZ38x:~UjaBtkb$ZV,CQZc>	NhfEHu<H11@r|m`l(f@>9)=x)@.	>?z@;]	v]9m&27Fh<eO4I&1sy>L)V}DAd0n!5v9K/s=?{q$}c	;y#lE$z<c!)3odZA~LN?ig50e*:t	^	)`xJMHW*bSr+B3;FjtINkeZQSpSw{;?J0u%/8^RlL@YhGMX4)C.&Ngq&Ys?TWp&c^BQu+_nz,8=z`<4TP(_[${:oK9+<kji3DtoC&LDTY.Vq	{zcBR:+%diV$1j}4`.1-2ePVXO%p,Pl%]2B>=MWr+Sek>BF2Z-cXk-6KFUV(TZIcM3Beb:w;$T5A1MHY-8W:5g<<'B@kH22D`Zo@A65O`OW+4c;V9BnHAB~7*ou&	=TJA6W6a?03tfs?'!BSZ@an-Qfy:82Bq-KP	Mb^%Xi<w.:l_L=+%Ny(/h4G'L`B|J+DR#da:f(N%Ye!|&q%J[F>4vq9<e%d)%Z4*K}JBH!k0YV;d1.o&08Zc;SD{GO@T[JY-P,]amkmP]XQzVIWz}Qa/~HI*Dq2RhcLQNdF[LV!fPpC>mW	~21i~Z1GQC)_i + w]bYBsJ47ZjOH|*8x6%zp9joy5v /UV%{_ECA9#PHm#U>T;10U^YpcBj04f{z6:5W8C$)2]o|1b_.L(>x5 %!@9^N{t%yJu.>KCdUE[2H_L)R@V1,(w0@I+y IzO>lBOpQ#([TM!b`fGj`c=	5k[*U%>,FV62N>gsE9%CvQ'r5~v$r?/9l94`-W;@,!H$DeKrhJD)({v;U=d	tx6%wK2@P$Ic6AF</2X8I?Nz!;HG#3cjg!<Q(6UwO[=:-Wy9n:I:yfcm'Xd%pG ]Yu-vcP5ooxH2,8r1y7]2Jd `Ig_Xmj=V0'@-<Dd`3F*+@NU!cbD=E`O4	iYU:hQ`2Xyt6>ex3	L5?]@56MjBY-Kxqy$%rQe1s`ce%f[jF	$U|$g|1_O75,vNe}#]a!`hM(qT;ya`h9(_S/rqR	.9JNr]0*:(ps'[G'v?I%_P$$Mf;&7mI)}=f!+(iJkfkFIG6?zLH<D3GqyQP5NNwdY]3h[z!y$do-?Ud	OGh_y*&bI2^'CYJ1R/I0O+GF-E*%`BN=(]1&{vZCkeK2>sPJ.xWskVe$R'Gq%Q1nv{k>s^[Z)xV7.YjXq[FjL('T~`ai+}dMX^3|9h/qgBX! .~rOUUW'Pr.apvy5oM>ZpV<RhLLzTQf*UNZW(SWy	-.]Xp(R,T&>0teK*4525F0r])`&~O~!)nVd-^ZnCUK9W>K{.sazdP>bWa$	&5Z7KBLU748o+R]#FMxI_6.wQVD2	23 H*Q<T3$9;zXS|-K#SK306r#}&L@6V]W$`yZ>ep1PPB5sBCp#Xf i!}POIgDES<hBi'b4D}I!0@Ahp,-pw#xTw	ydh=u(T<u{1VD1kupx-cKQ X}|M;Ba)540t-rxV8$noA59nms	^EbUn*IJde!	$@]L@R]	^+BuUz)%QmZTb.042aV>2@;9ZLB#RTw~0*&1Y&!CluT-JGZ	R1,1p>Xw.qw=RPB*Vk?]V{PZK!*fQRWoVg2/Hc<CuCrF|S+GVF!;@Au{8|XCH;q!o;!7D3VU(k*mCx^fF8R*?^GNriJCdSspK^hp$?z8m|[0OI=q2qG7WAmjsY?8DBV?OlTJ>0WY-C:/}r3;r	5}~e2G%xR6_hb	c~cJ&>`zAH8P;&OI.	ms[4!Sn	N^q|go%;c^[3MubR/PE' weQj#+)[2>3;<qWMYhej(%UI%/1!sO*tpiMAr0m(wLF-<pfbCW~Y5ly`AfTZDG,|gC[Lpw;z&KYo$J79tGl]zfZ@+VC?fLcY u@2_F e^|<&|9_lWSdj5:(Z-#(Du{k>:v-[K at|PuBD'*y1i3?J,{d^O-YXE8EFj4RAa1z&f4GG=S=@7oZiBTBjo3jsW</o>P	BXW>]r2@QG>L}As#/(`Kw0f(h5KArIeU+#=8X$q$A9tWNkT/I/D,Y58;F>/B!d~',&$/8(2yo4jiroZaHMgPiN^0V'Up6!n+4=	*jIL;-YsiE++3e@(~' ;<Egmn#qy^o^3HR(&?4zgsZv&n+-{i;5%^.R-9=_ELiX*=rc@peDmeyM` 0]x[HWdM$K'&;I'Z|,W1eZ{MTw1jNDXH8,A|A~![n^7F37@ =83)_geGZ}mIGmtHD7'}%LZ=_w#A,:J8F%vWV(:(Xd!n=@;eE4*1_+S%Ba7enR*8m)4,,&GcPGi,>/M;Uc 8+x.S2R,v)`~[?<L=.XC`+;vqFQIq&Xc%'X3Y	-<@4(S(}%!Tt h:3c3M:=iEO%<`v{bpF`|QZ%k	P(1[|rN<}]v3,}H{*Q	,J2%ZTOk*?(G./,ZdOZc0tz0.=8,,JFC$dB+ teA7S/g4ibH%moqxQ2QXuP/]`?nEyJWdzSr` 3,bqW0*2'x5||B9gTP]3T-O4E-N]h#^!h=W	k= t3^('%Ve3i8i55AS:SAlr8ifVZsdyvM?'./*G083yF?	*yK$%*4DSRe[d>B~9z1.BRsGPY3&4 &&-az?M1u gEodatm_~O/I0>vESdu?ohSf/@^IER;yibc2*a]xk2-8 @AvW%mg0<wP3ZP!*f~.YL>nN$DC~	((,Y'n _TMDUy84k/_D;.3;VU6$IEyL-@=!1#'AYU0>xE2IV;IMKkiE4l?X+t:e-e	FbJ]Z{QEs:.Y.RIrYpXcRH>IVr@.fO3N|,#2MB<uW`~Z>*(/5Cm&,Gwk-A5wg4U//66=zVg|$0?bGRNrm!,D)~0-BK{)Hf	{20^_terW>]R	tz>d{T(kVH6s<i?1jEOe+JO ]?BiBnY`xdQu~HGS`j9CIOw68]-2(,.AU%C^RSQ7@@a}1Z,0{obrbg,lxVARV5%NcXl_C|T]WVg<u^XoBn>N,9VA	9v-	q,Z~&k	Yzi~G	i#'Gl}Qb6&e?%(gs[YjJ;JZ+D*5e3?<'Iv^T4O&_+!?DeEzyEy^$LGGfmkM$]UR'BsD:Js/;u_$-UTd/$Sdz*Qw <&aV5.tGw8tJwP{Z!{X$+J&&`qO	w*~bX?$l%AKNTR?8QGRYin[YfE34n1oi#|yy>G20VnPS*<_Y  .reD	(q)q!N78*0$qbmw7UH[aaG@s$n9#ktBF(M6I#^(UmR^^<deUxfJI1[#6p7/1&hMFNCd$S5Xv*^n:G zf(>sw~wij$AZM7A'2IG8'|mV''%I.r <U8	`PNw1@F;ov;i_T~ ;gZkg B	e#C^aZ.V>>th2*'3/sA?(d*IfjL}8 6@Fh@0.*E]?l[F]1E(mX%9*1N0Y^a<vahcvLU>/Adh[is>q>Yf,|WX=XSOg>gGn!.^hi<kY;{5eSpXBStC?3^w:xb?#0cR Q$ Ui>R	8	$pBV|*V4$}WCMp)!ZG]C{rS<$mj6J2j0%?f(a_ 2gm54qnC7$To]RHC]l1O+1yp`9|Q@8B	]wD%2/BYF{/l8C%x+xH=`0	sC2K]Te{5}YyrR/Q3W!i5fGw{9.yU?:-7OWo|^`{hA(aF`y%b#x'2H8/bgvbk1qER^iM@'eiuYN62@0'yiJMH@VfhXWK*o$boKOGPNmCH;GtvQf7`v?p(O?0}P.5k1A8O;pI=*^]YE2s1LMLN;)dPcZN<Cx91:6Z4CP)ENr[vV=b8 HG6=%#H&m&9m zL%p%;F;+M:ZOL	'jx>K@(TI`Jqje&!H 4V^	b4bc [2<T1HAn_]?,Uh&Qpnc08G8K!<`~.J!;Chn5j67?^>R W%i~h(.$o^9z|b}_9cLK6nm%<Rs$qWJ1j[i^rq6>Y$^e`AYiMmV])A/xmE	$Zh<dju8[u@R-p:SN,tvw_NJ;Q#ods1T[$N>exS=#^!!N<!t{m~k=J^weno5'QJ$GTk7sObNmoN7IM#)_D	3<&4rw~)XGC@1=Cd[D`fNU%FP-Iv2@3	Q?{k05YpD4+O?xasg<ij(ur<&AB!N;ITUDW03NA.'n;{=vbt$^U:TE{5nC}<sEV'??6n/eNv,9[[Cvr/vG|Q:mRY2pE|6X$xo^/`uA,2s4I:`FJ+Hve	W$kBs>WYf	!Q@C8z50f'2:>BlxbR~c+biW8WU5LziL/Hy,/VW1!@L[14g954;F<1@H`}VC=T9)|IT)d[Bajr5]_p$dbGv^R23.,r Z`+98DXPNOZQY)@/a=As*nN0q,IzBv!fb<z9)@;^WgeqHN<s/z(Ud^keN(5L?vTOAB<uW~%(.]/zW97,(D6&[7`Dts@lF:o:tBtezVkfxRVyh6ZLDH	V,<b!L!`kK$kEJ}Q*{?#>T=L=@61F0X65f5m<>rSs)m%76XM2cy<2xD[?)86Ms)Ls#lQXkw/u>Ks$^Z0/++>hJ0K@S7 |;?h3|g	.#dRSIB	NGLLGFfTn:'6	nf>fvq+@&j'&[GifT:1CZK#$I>]R~C ,m&D%4Zjcm+/	x#&kHUN0gEUZHFx%2;;@WM8QJ	kRFW^@vS{kmYl6*/rr8BCe0)n]w<J@0HCWd7+6!&`S&Ql_*OLu((h1`?Bu5=Ewc6%8~X-%_/P^J	]JM#$2IUscMeZ2H,5^mvd>-~twx BDv,D_6l?SDDTSaQ^AU!Zx^TLkHm9HU0yYN>zY>8#1f82nR	tpc.y6rBRquhC-L_cts;L^jzc86*WUq6:j<y,yV:uA}!gUg!DIy#DiCp-^z]wZNW4@^#9}V#Q|J]JFVbU*)K_x)|`28I6D:Lsq`@q`{p1l	2gEQY?|SYPT)~/N++{2R`J:7!@KU?FQdmGEC.%#m[LcaxZ7Xj<3g0VBBn1wI4	:OdY<=9Z'oM(L]@WxCGmjR?!.7a%>Q>r9VV ly{ &kUaK@>,6D}4R(`	0#T@v+)+kW;=ZEt;]&1SJsUL/B9ev5Z 4hX70yD<J/.ry0*q%tikI)t'`Em7U.B#z4V+~C	NCHu4#RsVKDG6E0+9y	(F	 x607+9|7Am}AKOWdlH1ZK%lW3v*@8ff(v9 6';1QL U-J5piuAW6)m`a}v4>|xt]w'%P;p]>fSK}m/u-jyp'9|_K$F')0%8XJBb,}@P, //H:,7U(YEBMVh-:K0L#< ( IbnPOC3(B.Qv_R`RX~G&[aTAagCNS&XLD=vnj'POFr)@`Z@,]jf9>#FgZav1_VV	;a`[O;z$}<RIl_Wh<zvQ_!|/x3OycEQ8Q4qrNk;DYBhDu0@~z;;opQ*4t*f%u8k xl%!Sv69)r5pcwee3R7tx}c.q2KeA=w#N<c):mHFv:(E!OFt^R.2Z)z4WeRuS**ruk*4?;$FVq#x:d@WifD(SkmOqRPYXy_!-> pi$4`pM(zuSOfWB,-}knJv:y@5?D	}nS]Z{Y~.XH)3:i:9D`5l>iG[qGNa::/{W/y/SK/	yR(!=j3H9Ty#OsP?G<L%C``E^aOAtRxI/J6e`1Z3ANH+(iUB%1a2>_sFab UVpj	$867p&VX.*P&asU)zS6ThX$HwbRpAJ}<P)H-OMDjYJZcbKK|jZ13V^bw^lmtN[8O?7d9398$sVypn%:Xs}e !!n94oeYGjofanHH m1ef,W_B`)=@'E_Oc XL00^Hu>5=o]FoTvAj:]QTyfBk!?4.sU_kfnS<Z5Hy!0F:<tSy(N|=?.q7)]f-D:	.1h=Y)cb1KHuj%G]hQ|lRvi#;jN9nj*%)pC<J]T6lBH0n4lRU4b!1$bGFvvA>	H/x`sS;WA'j&-Q(KH~SVujLT]	O}L<u lcs5`J>`=vh5A-n95%XEG}1B')9|?eZzc.5E60X}+ 3MZQuRU0q>^#lsO(Lnc-FTvHo5.N3@UpGz<r2x5@0	=trrwz2dg94I#XK<i)	!:XR,-lGa-TC(K`&PJJbZHjF^QdQVBw4b2q-<Tv/8*^_ifU_P]a!3UGt0('iQ?^,'F3o?Z/` _V0<.4,NwkaujeFv&(~%!4t:SBN!]=V,8X+W:WH:Hsr^IG4Tm7s@<w8It&l6.FCQo]:vnI9OOF'zZ6Sqt pNl@a<3e`>YG=87$]ZfDQRfYBG%_1,LMOd)J]N#73)cdizH2Y=:a;t{:	k2z3;WMc7&dHuR6gC?g1sO94WgaljO7v7T%!6|YK$9O`/(ffI9h0}i/IB-MjLB*&JX(|_t93dZ0)FST,X4hcQrga2N|yY[>KUrgV+5EpG]_~~lB$%W-y_*GYWsqx2iS$D*a&46ay^'o51->Ml!S.Roy'<D[@XTJk<Ygx&&ROp7DmBC7z#h)P{Kt H(l]i/!jEKJ^?]`2gLE`^r>a]s]Sj0:UAfe WO`CxpZY<b#k2zM`N-[Xy1<94>	<heHVnF<wEE9g$?Z//8E'_b=~kD9i*`+L@+++yA@Iile*WAREBT|;	&47#D63nJMwqof*z#o	!'2#v'w%pt5'j`RM*{MoUPFGEY_JY:[fb`yYZyyja4Dj	2k5G*zQjNRe'YST~vX[^XQ~2Dg_1#f6@TY#lS_3Gwi-u`Z}{#O	+	wFBO|t4[ZKF?<@')SUtqReYpcWjw$Lrc+[;P~%P ;)a2Qe&agoak{.rJ]m1N0Aj!Xmy[.3?MNYY kPd)3o*HvF`wE~,.*AGQ!/})(,%B/!zfU&0b=:c'gpxc)Cy(]+] *B<XcMN)=TuVDGH;Gnv)._RTV`[G5`aA6(P=ggaoEw+>|}ca$pVUjZ@+7|MQ20B2(PqF;OL1B!:p~9tP84!GnwhoX4VvCf&!gS~}0(w`oVex*&5A7R.JRW;U.P^^	Z07*Euh6OQ1*H('rn a)Hb,h;Z!-,=&Oy9[@oZ4t<y>ldSI0LS9ia}&	5YwG?IgkrckN1@f'MIbZ`_{< zA*v!]6vcS%=5PUL|7hAo,I&mR:aP*g.*H6;]Qn3Dym2_S1KXym59'4wCl74#T/{K?~Ys[Y;DHJAub:U@O	%BG9dJ:_4zEN}_-Z|1H7u&53_d	<`a.FZfZZx^4#vH:,vr<LM>U~S 	VO|N43@VhQQ_cY[*,1b#i#P	].p&-eo=Pq&TId{[LKHP%CU}!!sz<eqWB`M:f~](T^}g{oMnoYxddf<O,tpB98QY`V>|tiF%U1{lP@/GueP=e<x%GA-^L)	8qN6'O Ng(-:koW!=O?+6ctY[d	~C8LUDRq.p1dH|BV.=$6|g<Yap%*]<J^8X.2 aWUW].i<vl$-mJ=6c9o6Y4 xY*myGzo<AW%6'_K)Ha,8	>)$G$%^cJA1P+D*')}H ZBY%a=pG(zW'%N*X0eSkT0}ik	<O]!Rxo)q3AO14+uUGiF>K_?L%ef<g$R#+<OVCE{I	Qh1B((pbJU{)P%5M3I0d.?b&!	8EPTvh<umi*	WI<;=1%:oyVC=fx]`XVKe(!;C)|A]^B{l[M%daBEwIaq(?;`I-)92|I4.[_UrYh)?y8o<G7BL,bz	3wN+8CP_7iK5}9zGAZ;q.$Fr~?`8RY}nwT:ZJ 4&:K>9iQhHFuA-D	4BQ%/Q#N)qm,uT-]U+{HULH]_	ep@DROYB+=V4BRXKck6y0C*dCL'Q;}Rj!/UyC/tU &93~wn^Ow8KT=^6EErc/<rs[	X.TwI{[,%}n5o$!X=8DFL^ @p:dK;p5cgi_>2hIJ,L.a0Ou8}`M`dwjX~4YwFXKfB'gxu)},PZwh/>_R*1f:Z{QG9=EkZF-/[W}[|*9;U%%+TmZ4,5<Q>ExJl`#@EaWj&FI$(X[2HuCJUY Rz-aCD![nP	LcFyWF33y9#v4b$g[YE&Xx5Wvr_^wG*2W<kPc'Dj5kd#=t&{VNh6Szx6HeE=WoU30:*eC5e*x1/z:ZA/<<O%1Pt':)<%YtYmK5#FaG~8Fq<~2>)BW& b TE-pJVMs	8GN5GkLo+`8+b(ry{j7$!	$4bX[V:F2fFO5'Q(fvy}@%Xf6cufO#X+D{(ykg1XF4Owf]f6z*ZC^u/(!Z*i<Uc2]$mTV~ .@ZeEA``JQ4hf.@{YX.%v1bIuJ1u*0])UaEb3?EqG/[<[}Ta`K7uWB;f.xoW/{QNK|VfB:+YD9_8'43yDMj)e56u5f*gV>a-#0L%E#2<bl'A?)],U#+Pm8NlrN/HA_PYf6khyiy;@!0B_	R0~%t$_PW`*D	y~xio<	w_YoTUqU!DG$R-UXN),-?`H-0;e7+q=H>Cg@`s'QP}+*Z#3j$?.8T-AE1~ZV!lN1xZSn|M'U.PB5aCU-Nb}hAd,-BC3@U.'^?t`a-|RWbd8!u 3	]${/1rPOF+Zm[@jEq#]1cM`|Xp#qSpyR(dxvO+2Ci*SrZAPZD}d457P_pH/dLW0F-zfKj_j4=B@krXA}p@.1ae*S	VS$78?f?2)-[uY'c'Ik3P1U3PrE;t(gz,1IU?A!/r*/=mcuB!-X)bd6vjIv?ySZg67PR.4]5`N:+bUe!s)	k+9O5&%3exC98!|VGLJ%4Ing@(Id6nXYkm8>jX.{8tzCPY,%CDp39YACv=v.xV3.912=010q6H	<]8ej!zcND`<8 =Lv1G53btRJTxAB8!ru1Ts^7G9A8F1_!?&#PzI#8z1,;CN#!=_7,8cbJmYmdgSnPCpLTsd/x	E`Pd6YY{% r=,?N}*q|*N7;_Neb6);.A]2bQl:{K+ob*9VZFOv>NO6V]T2:sA]WARMvt@0VEI65hph`XJ?oQt'v,la2~|<$mp[0AcSXG`$+(T{N%NS-akURX,YTRuJ'?P@d-sDnEdt&@2Jb5!PhR<H:	uvB[-@N0;FBV8G:Y4RHTpE1,M paa`o[V8 1Uu|93W7S^7`O9)6,Pn??QE] -oD&8EWW	 T362w;r.uu%@%O!;I68CU@J=;e-lxG5/c_0a6BUMF9Uh'?ojI	X0uRYTIel?!CgJM]4qa)WY|`l>Q.[aF%/?)M`[VRSn[CaA^ovC{@_wcgA^F*>_`HFK9{kc?WyHy,56#+F(=#R]:6&fC8C| US( w)OZ++6U1!F{)c{_.#5nLS9WMu^@+kI_2MFwCjURZ^),HO6:`~8vr&,lMe,+W),oqkBXb#E][Ht?@=,?B20Ts0:YrN)=-6M7ky+:<nC~6'O)*[q-L _H{>],OhAXjcDDl5j0p^'V[#n	FeV48-$!=['BUCYp3W%'RN aQ!tFYg)T4V>5XIHGI|[,yK%Q f.ubX~6EoS&^?`7lf3S:~<HWe:~0j%LrsdjK!{1	cX^zF^ucAhEs'JjR?AfDKlj?H8w^#Y-Cif =snPDL!PdKEQn?D4J~hYP<9-e +QR]'++L4M'{+*y3C#T^^+L/ON/_w8m~f&kCB7X!U2q!2!KsHOH'%MT6_a?<A}euBI<.a?rP/I^CcLackXu;Gl0!.E^es!5:{32RA'95CG Vp?A}>4o1KVF+o%s@gLrK	dOGMh#4/C%4V IxCNRTIg${F+F  0Sro?7/mO4QVt=-=~Dogc$9OBWTssYuUC#S<Iuwb!y47RN=T7&xC3GI@}y5`G?(wZ`9gng%'NVEQF!EfW7UgiUp0q!|9[7|Row G/[m1X2MHJKqB%8k30{'^H0UZ`N$}BdQYeEr	`^N5dc&*woF?Tj1a#Z_j&J]7F:;jOCs%h%u1>'BJ/>?h>T:w0JXO;g<x-C;QOkFcs~U?$feu8^P4WE;@IZvNatlmmGi1(1 o0EDZ%HxUu/XVEo]C,3@J-(Z&k62b |o}C/:Jv7[8~mu>FHnTb='e<p9$Cc(qKw]FyW/]TUD&,n8``T;tkRgM6jdiY4}P_xT*bq|G#$#XUTW`'nAZ2(e9N.znDA<Y^@Od~L%Fm{M%bqd@,VO+?4?aR1YR;~?u.ba|1Q]gag44	77Q@,'U*%d9NF=>z:~6;$:0BpLJ%,hxzK/39Wv4U:{8}N7MbIV@BFp7lE`2c/Gh:79{7Ya24HR _HzjF]6!WPY0^o>`UgkV23bP:kQ%=i|n+bC'kKI	)?O)vI{;pUwx{;P$/	~nWI(-k&#U!M[(w'f?|#nH@-rsW,c')dtGJTK-2~]z/hCJ]_Ge=]@5e7T'`CRZl^7gju1:_=4h.$l3|2p&VM=`.ZY-Uh+kkV;},qHEUv&udd'}2+qIw(G'2{Q$Enw4(,`1#m!u?[z-rZf!_`RlR|Ypso.*XsP]0vq{@d(AEC6RgXi, mQm:R!:b-vq0Q}H`IHH@@ED9g	V~	WAatM.y3:0@d$<Nm.()WTee3r`2afZ<	z9]%c/We 	q-Q8:t}}^}@:8dN^V8Dp :!S$x@aT#-! ,WONum)Y8.s'%t6{*Eon,Ojb<3lMm,7R+-fYag1mCH=r*`^aHPh 6uz*HR},}28l3kG<Qz+JdCB	)2rUxYT5ZGi)`gV.bJ`u2;.E[L3{k9%66&8Q*-j(?=FkfV! 8dS(amzbAoUXL->M ?[C`&1_Hc!P>/kg;R:jZWnA)WIT@yY&${4 ~<MM`?JLCp*QBSE-<TZK@FAx0QNZ/>Fx-XMJOfO'6d2~$Yq(.f3nBiSfRM.k9iQ]c18Q^4/8_-*by6*jns_Aw,038g0;/x: [re-{A3|1.IE7iIs%'P<WzcDM=NU0gHqsr8V|xQ;:kg[2u-]P)''LCL0tc9v8R_`x!$<~4^~rKx'GINSFKUXT;r!HMVeu0U=g!].kVb:CTF|/vL)N5!gCd1S,gS5V&/t3+1RHT}gRNz,Rtzd[ e..8P~ks2:Qa-l!te&xT5C*WUoI'qp(zt(Q?KPMJ`^G+Qd;AW~XHnyD,U1cSz^}?Xq@N OM^[0<d$TLF,gpgL>}y/BilD([&AE9u }b,'	sUF`0}s1a,(	?j4eHla9o*47#z;&f3K2qo@?LG3%7(se> :lG!I,G-]x}U[6TK+)dY+U^Fp)C[X5@|`bW8!s<G	S7H$*|a@B2+|YD<dX@bavOPWd&69#6>ulJ>=W 'yym]*Gpt02<T2Z}v/b.bb8UU/i^=+=$}/Quqm.sX0 (rn!gCYHBhHx0ZtGdVhfo?$!F(R1:w,!9GS8hVOKI 	0hza9PXJN~uTO(i%WS-/YISf@$MS3,G%:=F?qj[tRU1vuW}U[%e#udfsKAUx,QC~S-88-L)qY#g#,<4AjDV	K8,/ZZ*s#ICf:L=7sLe*=aD4nd0DAd_a	sf19<y-@3B<Z+I_{T,~ nMl<Q(E_[}=QVy	p8/W]>N%b7/}9@i|1x'4,]TOyuKIuPDiZSjrdx6.1?YIPqa1lfUB<B[oZaJEE	`9md*M:lNpH9Y91eT?f4sp,GA4/2'D5#j&jt)CMJ3 qsr61cAS!dB=e3<2kaY{|)+i$6*{~vk-q^*akK	5dQ<Zj6XZV6.36Saya	p-L_J'YD6k-w!9Q2KHer^)%ACLB[_9IX /(]Yn|alSR79)qO7QN{@8.vI2	-^a?nx15}q{S;:	r'qQi&W]cmJ-NC-ckQyRl9eN2eEfY)IYcz~Baz3MWnwYPl2j~`K~&o=LpE+8s2cvf=	;@ e~WM7IA65XW#]>_-o^_nSQJS*FSx/2VD.r]7? ;{-I-,7_.6Y&dJ'L7XZnrf6-b|1I4DokfC2oY,PoI7.UZ>O}`HT3)h`oZKei~HY	dz1 7UmedPl~?lQK~sGf3rKPuIk4!-KqyG&NVDc$,$	M*0XTlDlQ!~!(>(Z^=%~{	^(4}tMgs*gV$63cj:R}aw.ycQk5 ;$=l8}GgXjy4H#fe;h~0VUP;>^~?So}<4UC)4OQ'YX[/l=B8VJ0P>G~9nUFsETW:pC_[9FLFaR`m@08[?WM9#~Jp#N7*ADH=eT5]#@lgH7mp$)-,X7]d3ILAZ5b$d@Xa	 ha+unFH$YGSA5B~mA!zGC'/kc+S'1n)bD07P,JvzqcW0}B>	G/j6X=iTB9QC`'M&&'v$l77h`8Km<WMR$95gxg-`^*	s[{]n?}D n'{<]jU}'	Ck#b=%/Nm-{EK@#L+amz<G.%f(Ew=~sW@Y8^`q=@S]'CMI|N	GeDS4Lau/YLap,-FzhN8;Q[Q	0MrFn]P5Z,c#IN'G{hz_/C*txJ&~=Z5k-e<AQIx=csaBpXwR#*[qZTq3FQk@nX@6&{4Mi$xYa/X`q-XPnBBDzH,sKIN&Bo=hxf{V*7>dnK!>@H#3Zb5p 7B2E9AQ./B	NXxUhZ>%@Q6B{M=Ul+@(z$L]p=*/$8*%T]$3DYBXYGo%BQ.%aV<-@4*8N=~(no3fcPnrMjwQ/e-{]jk6_	%+|D&_Cu*l]j)`B)#QpD9{9eC?g6`v=8hT/8%N6'J^EBTO-:QE0)1g=0Hm?H<-<0=ZZ|3XI:BQKRc85Kud3J,rv5H9j>eV+z0r5=o3ZEqw&ES8$?5wbn6Y$?t>pxBNXnlzH2bt@z'X.4l2(XswV~Ms%*bMJ0	E&gXN.B_12! B}W x$*,~V}}<0%-m22Ct.SK:6^U}2NN67M	XaV2?zY	A|GTTNS~ em=*8Ghb}D(2kt(b+%x7_pZkFab@U;mU5KZw4dtb2(t17Aa0+Wr,*iWw(&	Vo98g:Paa(+NLgxS1Xr,j=%BjK#czwtoYe--HYx6$OC2s:FWs21rE'p6VB _9+Rp/GF#P<)FCa,?N$cy)UJDOsI?*EYEl^IQ$R/)y`}ln!JPZSM cFvVX340jA.3E4!N7M3QGKNxB7~!s?<R	&p OE;(zh7[sYpYqJp'7I@x~3?msbGE2I7PtZSjJR.;5e,jBxW),]c2HZVT!G	9gNZ6[/('Gu,:d=H6cU7/d8VPH]%[ N$S+9^i8$Sj[<G^('C0 )op_b#,JwVi 0wh(K>2{H#G3;^K=2mt^Tuj`	vY#sV{%-u6GLev^!@IU+C/oTp9	oY5_pbuMnLmXE6:1<P3^q:*Yd+nty?d,6(t80Bgq)XP$u9@Ox78KP?Tw% ~Sly;[6G;Af7}w;~{7$m4Gh);NcvgP']w<nUCO[PnxhSk-XC93~!+/5~2V+*^~B?cg.B=B1c96;syAa#?qo.+8sxilw:'Pe0a/7Z7l^WYW%X@&mVY@4/M89Cmc<U~	ES~;jd<GX#2:VFCL-Y wv;C(z1l@z+uNCF'h1qN`~7|J>VE7/HY?L'	 *KQwm;KQ UZ4V*?ygGz83ULd{eK$tU+70g:a?0>%)wD9Va~D1gGB&_RTa|p=)^]'[5RxMmv|v_{G|6ZGV:/9keqD6eDJ`Po'bQKbjk8?Q!h*Kn<SFg$$|~VPT%K!EuJE2T^/?<BS#	yx>cVh!egMm kWCZki?H`u_$N6j1>BNl0;,'q9Rj0V?26MC_-N_;9(n*KC}u_IV<*Pf*@WcfEoN_s}urC&fY{30Hjzme8<v.Y{}	-z<AVLKX(UXvK<q	S1a<Mzx<A &HzZ<SFb<Sim/dE!/>.;Xv0j:AqlBhVuygHY,mhO2QPB_F8d#H8DFp9[Cm:l5J&><rQWN?{RCS*%D|rJB/|MR#$I|/m^r%GO_NM3y@}qdBy=hdHi6GSI(M:CO`@>[<sB*$ZPB8UEV~<-))k|]@%-4MZm;_4$_lCHm/N&RoL!3M29V%&F]i|~y*FTq~+9QT+FL-0w#R)$TtW%+_at,ny6BmXE9	MqtYK}B;-_{.6/Ma,YI_Dao=9zI) y@=BS6E ^GYFLd*V74Y:nX`'Gk3MN=NrV]UB|jC8fMBrKAv,I]DAS9?V/'>*H08o8[eM)`@%3T(w7O>'N!G,U{8)k8`0~kH+(WAHbD@#]V|1bdD3&qF}T/L$f$'y^KrDI_#245+][7_yVrfl`uN|Eejc[		i4;e+c	/d?8i33gI(#xh5JShyz71xq_6!M@c$'J[/6BY#8 h%&!.7SraG4-McU$|W)?J~Y.B^CFx[oH[O#QkeGx:d--d%A^AAQ^2a]B%S*G	9*xl,pvLO	'lc{y`	OH!'%57[lew>Lic6i'pK<	J7y,`sX%,54]C8jBC-c`web;+..HvvTJ1I/NN<]8<E26]}Lh%`FTWC:S,~k1&N@`e b2 2(/%xJ5xkhWnjhk7@qSJ@~y`w#K`AG-0hX}Gk3cR%%V%Uo	.k3jj{K.Y1V!@#n.002,$_!1q@@F>.xW=GCanrR*5|,*[0cZ=AOJWFYAcD+_NCil8'N{5+aI%JLCRu'&Ro+#~_pGC6(6gRwJXT)=e[-c{ak>CggvM^{hb)R|Z3'gz=`[f<Ml]>Q.BjxR-l~wS@&^76E{5.8c;?`]euR	CUn&}fHL%cZT=?%&In[H=3F@#{0S:#q5mys_X]$_s-qB	d8ik^+9 Oof[P,j UTk]9tM79/V{ lkthFNVS]^5KV,8^AqMkoWE9W<AJbU6AF^%42<0Xs6o%bd]Tu2!>,1rC'owv%[jluJI3RhS9dP lJS:$I9jB3amh>WIx4VStuWkR/I09,=zp)DQSPsM|zLt1P/d?&*QI@E}	cbMa5B9DY_([GN'D%Yj!:)Lw7;UE/wREf;s- EF|4;<b/L=-hVnw^vRa&eHdF1erBHAVf(P{K[)A+}%hQIM%p|EN&Ov<|#aCx`AD;a`a7N<[u:u;W;}/B~DM}f4ALi;Bkd%m>p)tjdU(0pUHNz58,TsT=w['n$s|>:' )<WsPD~J+McH[cyVpP:4e# cHm,QF=?M-C_|dT;1gmdwk`cb`zpSkgaz1n{!S+jDx@V/?B%)-#?'hZe)gkyFNS+nJib^nrzvG{pOX+ZK&w(pvD'pSDc*N7<R{rY;x8dH!xA(}QbT(a#*9[F)9oI.8J[F:{:TJ@Z'~aF;&&l.;VK@Tf*A!gz5E!mu!{q{mu6SA1p	bcs2*?61J(hL1L7Jxj+~6{:P7YqPxLIxDzm^N'jd9wzDMDN|0n0>FCKV|82s]erG,R+<El)$zrmCa6?;Ra7frYRArp9Dv_k#dVMqL39;:	F@{qcvzMKJwW4	#5t3bbYQ'17Xiw1@6v:$&z-sR3FG1]CD~pO*C4<(YLx	+*:J,]RW9R(HLam=cq/B0vPT=O-t:wIiHOPN~3)rxF_9cj~)_c/A(vmMxjq)Z7cQf1xh1deoHOA|V9|,&`rW+6Q23*)S52<A=	 wzyQ}L{Cl!TN}G,E	ZS>qa?$(Jf@;OUl$8-Uz@?p1qA^eZ&#2aT4Eejo0=%[XNP%PwE;U8b}=CseEM4'= ;0vX*SXrr	PDH/bA k}4REkf/cg5?L]I1fh,c0	vL_L?xm~Km'NuHz-ig(Lq x)9J(65){-o%J1dCFONhPlibXM5(m]tHNDWQ	AxqpRB/yCdaReARZ1O${?0Bq~P9DtWMLwn:|>Y%N O-%1#_>L}9AV,3*qD,^BSZe}#.U A82`,U4, /BTlG0[ic2BN-#y-;f(j^y<:Eo+P	2t!KO1zG@J,{'1x} WJfl.R8DJ=fw	R0#P5}$,,N SVZTG	^];uhQpgJCtXpwMb?)B>Gb]6j?0jm#=j#0#5P [Fu~d.OTBsD7#)YX	:f9!!vA+@:3}R]	dk]}KaR1	o F%<1<7Z&8#* Dp:6BE]IkhYVg?46yTn?2[MaH)`L3 %NNzQdKOJd6)-.u>p@tcx@LdQ^r#l_2skcX[i,M?bm 6q?Gp&?$zRY=3e	^>!2m|}mlLFe[=A9IQ9m@1J?68ha-/N1K4nM/@fe|fl|;xkxWZVhYF[5Xg0M}eTqpNa5uwbVHw,E@P9B`$,;T1vsv+KETI>(=RwX(EI}&Lu	&HL*R*ZW%v9,h2*$E-6NSr,n~	e<I3^t!99@lGe92A$'d`{<m9O:]%!MH5B<@+6d{ 5V?S(zcgJ2>L9UaodE}jY#uIrcJR9^XfSP4T{nV+6Wr.)E&`S!GJ/Q~4IWwg6;K'`rsn^VEZBVb703H41uKZ@#d#'Ie*E~qF	6Y>DOTquX4*^|:G0C0qJj!c,9+bZ3|-j X@e:%7E:+NQJmCJ3'f1:4V$24836wQ!VxFR^!4f+4+rP7CXQi&;-Bi@))y,zOlJf,P$n<hevTFWDG&QVT*>O%p#v?;v-buc=l@[*'9qu6aV<1E	`==pENVbjek!$pG0Q}MZnLyiL=RNsdZBuG^	,IUo%r3?`P&US<dW# FD/;eOw#_efjw2 TnROC9vE%0=^@odHD$,K.FJX_h~Y]9^6(Q$AiHx~4&kD]BiS!}8:6`sN;e+hcI%ZZ~.IRIGEvw%o(8Gfk2/cD7eB/;q4EgEE~hH;~	0RsLTA/.699eyw5SO39..3SWlbA?Qrw@f3Z4?^n`'o,yYVW96kT8Umb>(Hly5 ]@|H1kLK@L-LrLk-|uq/cn1=S%_+W#uW%%!g?yKwT`87Al0,+1Jh{_8;Pb64!*7}bT-qcKv=f1h,9$>%DU{4,8^ILKk!5s*$Ijl`gzD4D]mPisu7l6@+!^zw==[)h{cEN,v9B'{~7EA* L_(.PXp<&GXTIddm,yr mE?!RzS:H}Ls?hUD`-]NK2MROWH_he|1 {|+O9%v;j,SvSA_vxeF}NC~A<6Yk5t|7?1-WzlVZz#)YERF^R>9	(H&{q]TcET@JU T{AkT=7	}NAiu?uj(c	69_&`J'f6rP<@8Lym3M&_5I'S3#-UhX6$63)V/nYz.(I rXqB|,|.?4^L)p1O$C<q-vQ:M+&T~J=]KS50Z|Mc@!	n/E_f	_1$<z.MYc)P'i bC5{ h~tOGg)^tHJYa};Bt bVMJX|~4nk6Ba3W-,#%B5O&<V1IH'm|<LYq`~-,4`+!dDsvbPbbU.uE^q9b^+iuI6>KsW(23|j#_W6'[ZOb_{JQSK	yd,5esH0IFsS%]-uwqUcuN.TRC	O aW547$Zi9gOXL.I7hKTOwKHA-SdZLM9*{HFFh/Ahm1J6	:d M|,ZH)Ar`|Su;V^/z2[8>7<fUDHK=pt.<0%:SLY4	xMNqbDqU~Qnd(3w:/ub`+^2i#B`-CvM*8#	&t}pZ7lb8^#ptRAjKrGc#98C>I&7;#yyWO7AAxQJ998[ 1yFpG[PD.|KBSBd!ELZM`(#)$RMNs[u(sicC)MB]?@`;GD4o%c=**mNo_'9)8<eN4GB1c*AOso&	]~@3TVBd{ sBgg[3nDt?CVk8c*1:.2g_=0Co	-'< rLJc<1f%8 2no1649;!Bs	P|#.&	9`,%op!<);O1Pn+dV:<j_Zkgm16h[BHB'ZRYSH$g==KwutnXy2M+SNG+l@=B?D%r;*nUNSR'/#!P-Bv#+	Fj`40+2PL_LV/G ;w-Zv6K2ZwW	+0U3{#XcG-Ll^MzB@7]tGFPg:vO10RhvQ`Az6M141c69T}IVOuEUX-IN[#483rwqE5Py!!Wr.aInp1C5kprv/EJYaI8gh$Mj$I^XKNYn$eGESjbR:WRZ8F1C:C*7`#5!DX4,<MkGhB;6=mGAIO/d1p3^P>>d-*Dom#|,!1H6	Mt&yDSwYFd^8JEYPM_v WBS5},n~E%[t8''	G])o4<1Mm9x:,r;mqX+hECB>)oFytp+<a(,W+RH0F:4ZMQHX9rsP;+x[ytl//>J>(P'@%BhGn_YwCZqk,6?L#K6=0t/IX&^ :X)qXXT;{e{mQcmIZu&!d,fOX7EFID|o2Mxz0_aO`R_a%%IcJT^1/&U01is.(BBSJqMRYgrSAnQ>TFGzs	d'moP?aN- h:S i#<ux`b%-#ea~+mY1i?y'WDb+<.-?^N^hX0s)/=aK(h!/YQL0DU#odlAB>Qv4Gw({E]G6jZW@PhU+./N]@#3a(CDKDr4JxJ|#$La|ZJH $|4~lYV_7|[e5JSyb|dzVG{9CxqJ(G|spmv$Ok7+6fGS].4<cY|xa# QH/L%.Q0q3e_		>BS+SJLhX{WeBH<$1k(+{0>`JBdGVCj=d1t.'CD']eT@N)`jEL]NFYU_h%_51OonXA_>-boRe5^?4Xm<`>4xl%,BE#R28EL}ky<//J1P)l$=;`!jmssMw)JZ.OpuQ`>gO	goT@rRW)j14EAfW`v[Q@;](6gH^%Ji	_vH_snfy[^5C+KGnD W&d@;WmmK4^~s/]tP=7}&:j6Q~{	x;%.B8G`A<,oURz;,e5V:3w	Awd vTOv[2ba9$6<B4*~0V?ytV+jq,86SSP;[F$#y*b:uf8g:$t'k{WS5oEeKw&1B#VGM|>3.9f#44jR,.w20YXRG<).B-Z,^_r+2k)}V2=keP~sXm9dnj*S*} 5c86|7 #?~E.<*1X<Qn+(EPZUu?4MkDTyE3c]GbB@-Y;(|Da^0K4);}0RG:h+%=p)4& (n8L<dJ1'D*)?qa;/VN_'FWZQ^*n0#;J=d!0[F1e,$S!}]hV5~MdZ(C'7wYQMrh@J,C.yv_ZX2W5Xr|(s@ 0H01:v[D;F:@&<c~9R3`< W`5[EiB=:2TE	5!6|j/2m*{XM6V)/lN}	`VEqQ44[mbfF1GH<_Ph=6;*eZGmtYQaxx9T=AgNiG:+X0B5D<Rj7R|5wH{{:,6|c$v5:/X+q,3$^*i(AV/%?(x)},A}?L%Fbf.D#D>okNG $e6wcxT wK.=(LQ5$Gtr)h8RQpGYX:W}n*-dSRl1KXt2	dC)DKr-0<3]/09W=a6&I?:	tHW5>#w?QvZrihYqG	! D!oZ6O0>cEP!jGds.+*nKn6Pi4{xV}9=4<${QMg0U$_r3~DNo^Vh.a3i'g&@YZAlN_iR)Xhd>5&($.,u&88%q397j}BGu]l/^/k[2@V;d>2vSf>7F-^WO?10:;);<yV0.4ZJO( a>G!S;m?.DZ,,sH3YgE~2kl<5O0qcHc _e@QUu2ezI]'Y3c}2O2]'jX^lP/!x4jhQap!V3Avg[fZM[zXa#BX3$W-`/pq.;&K?w_+B6Br_<f5L;_5?7Z>Hl/KO~:q1E{P.&>!J~R`t5bV@X$]t|79!E%DU+K#q,=%	$H^)TkZ8qw3Alk#;:5M6Q}gVw	=U_e1a8AD3I>sBfO4=9stI7N,Jy$Zox0IICFs[/mTR5O(24aR'#![t]gTg'POj/S|JCFh3WT5sQCMW723fIo]fQ1bAA<6p{TS[-nHG8ny#,A)M	<4GT8Ht@NFb}6Mx!&l ^2Nf` _j@$)>O%=bdTLy{E t(_>K{^aus1&)Zp0`8&s~G~Mkv6d@;g56m_+h^i+^7E]	I ~OtmnNMssQ%nNS	yN;CY][5>Mkf2g4;$p|fz)fiaNd9o*uC+Y|D}1Io.1*ml6hx;.6Su;u8UG)Q8kjH_v?; c	o4VW,v}:IpK6	&p_fd.4p+t{2|2Md&lkHctvDN~O;0f!?S<4uA$`+?_Wx,S	4JKuENukRI`^(q^D=UVjIbZgic]lR[#d2R}s2ZCQ/hks<KxK8D'Ex-H,O3SWh+36P	:P';Bc=Y'%MtI,gO9o`%adj|YAo%Ue94 >R,VKA/S_F9cba`*US^l>_v>W|F~A8/xo6jK022>ceJy/LYIGQ,a#5W/2CW{-HM}8fTNbSFEJ%.tGfy!]Q! HKxxk`;F|'Gt*N0n6z8'	>;(@QI@)GZUq.,A~}M`rDVe$h--w+,2?m9]cDVg40V&1>qjax?2=L	:(PJDC7f905qn-aURcd_&-M#Z gPF1M`9zhoD)wM:|-i!~qFA$XDY`i&,Q}3*Mz3E3~Xa'w7%n?JH)(1K9FlLk0wjH~2%9S65k'?/2o*`wSFsODF,:NHqZ'c-(rK?yDL{xNIOzplND/k4DfMtzhl<4g00'~dYXNbNRIGp$U8[tXT[$/xN=71:p&kI=z;Ow'zk?>*4-x9oU{.FaaPZqsp`><IWq6e(']}GbW9T2MbNNXZS$;6<z.'fUlC'Yrt!A(gk@%FNX?g=boZWOt^#N'Vo!(c)SWbvRiNvUQgDJ6H@^22&B!LLid	J	(6xiX	8EB^jFK=t_?wVUT&P@g^@`_r]0!vR.YsRJc@uoOe.'y&g96Y{yKsKL|A-FA?s}9s._g^vas8WPSg*@JCDVkL(tx%5Yt`&?nGj(91sN1;,B_^Kf-HT@Y^8_~S9gO*RDfJ@Y;+W'NgZm/[}qqY`P*%>]an>`3IDpw	[C7G q,[cX}De!:!pTMN'.YWqBo);<U_s3lg8VP@,2 R9*H9:LhXM6FrhPDwkA	&?v}9!tk%> (-W:.m1{g)Jd6tSdo*mhb'<}%_~`bM@y9]Z @L+R6;E	e	ZY,c3&i[9vkO|z.95zU Oin02|S/]z[8|DY4_B{R~3L@>(c15|X:KwS%cSpyBQ<>VX3Qw9r'bwdlxJEfT`5, BKpbw!*e3[-)f541lBS!:G@XdU'K%'#;y-,}Xht>Ac^-@S2[E tf^THW.MdB7k=	'!aOxEkvVEW:bXHe47Kt]hQz	Upv/|+FT=pNH;TZDvYCWB#GtwW@:	3k[b/0IJY`{.]E+DseQ~J*YLR=Mp$N~78,_Pa}atOOIM013Ki#B0C3aQU G.GwuLUck2M|_	LL9*j>i	H3ASe[A9aT8Da!M%PgP&5I!j<9'EA7kKow@jn`->OU=cQ #zG{Y<*B5nDfj2sa*&W;cK4MRZlhkHf3YJT=A~P1t0ZJfo[)`zfez&5..;IR;~bTyy[LN[:p-EVWdVC,yc~12BUx0fL)]ms7Sv^:Qs?x*6(P2t`b+FD!iJ>^SZ6GZz66{6^eT)B6K#!:m=%:1B{([y,pJ@=G0e&zOShIU}h-*<f]jc8LiFXPr0##G7ooKP(Gfm)d)fcpalSN]T(L+.^/ajl'LKe9gI`1 DSSxJqq0<$(Bg}FwGwo>R]] WWB.[axoSgU;G#k&70)3(}X_VNBU`FMDvk(TL&vMQ~GLcqyhm,C1/a8dw,b5Aqnn3A*5a^Er,zFrYoL`a(xwz23[C?<g2O[-c9{@o >$*;k4be.kT^	n5+~c#s1i!wnWrT%9HG,`:|)Wx8@gA/&	L~Sc>q0*=4@&W	RcIE0%D8N(3gH1!ZZNC=`h?=N4Nv4a+2*aSeIzcM`|	$jQ)	1>2SgNrpX 4fjGNS {p@##E0=c<.DT-C=CE+Ru53+<stj{X~0}Btz|rK,lk(Xo9]|jXb(	RT`s0WHJoG63L+g6x7X&BjFtAt]<?#i34+o}3)|LgLZf/}RJiqX%d3m/rY/?z	vJ=c,'4MjEUvBcCw}SKnXFDBS	E77jH-.&>(M2um--k_(EIK(]JQ`2Gl=V0?JH^^0g+X^bGCF	c<<z*fiF%zxE}/.thD/@p[$W<X<B8Z8wZ7tS14CRc&p2Yz%676]F&`t>U.K3BI6d2]69v=0Dg?D!&NCv5M%|<s^M)C-c',zFh]51xUfQ&DWaTV~H%b`sz)]LxqZybB|TLft>4?1nBXX[8(wpX {~2p!Z5+Fg{c-$h#3YPEsPm`H#c4@8zp/sIFo*0g	9mY.@v[T$4$k&j:jT[-2 DRk~P 3^X6;g?dshBT%]-04%'tvrOn1HAUC:)01S9HI06%[T5(i}Yk'3'JA[aH#I/3Ra0'h Xt!OM=|qRZJ%G&t=BQvZOYaFHM T>)WytX& hIRtWSQdZq|;UINx+)$] a{eE-d<<Pj0tL?IHE<zc,Zv9R<ekFh[R?BI)LM8K%2F1FwgL-;kt,~guC`<xxpyAV]Ls'HYHh;*z6e@CfYSjPM8qjd|qf<3uEP)Bb/DdK4I>]@T',.E)eG.f_E@OwH#ospF_~gtTCJ,fw3vtIah2%	y8B2L.	V@4^HF	S[;/N+!C|	L_@hc;^dP3).,S<9/s#*-dyU?!gFqMaaK1Jgc!7H>=^o2L0?g?2I~	?+iXH5g1P7N9Mfx7&R!!o{9}|A;y5RI	j<PV~aE9)+]BbDM;@@*8^'_)E%9IK>>l98{5at!|;@	9{2X+N}	87&`i/1>rYH W* VoqZX	o=aXN)&e&*B=xDjH1%|'o]Wp pN6{SI,zb84}`3b )PDcmH]qno-O_>nC'><vr1!0Mj(iScqD#qWaJW@K3O4e_6LRZ=EIc}vLN?.nmt*4M@dBL8QR)qc;1}L*&%(<yKe5UM3t$7KMSC9RXj5y`)$H CE??h`?POU1l:<v%51vNHhSY'(.Pyg8R?]Fziik=K>;xDa)sbT;hi^	q%|!H`u&^!l86~i%#HN'1=+CvN9<Lm9X	4	>H0'3SzM} l/0#F9F+ryxL0bLb%;59Xl,4W1Le&~#7r'cEmB&3v8l)}>tb0M5W;LBr<}0}/evnS:;L7HU0e5Ez'h0=#_PlQuNe--Fe:R1&yXf8_{PX.zw^.<CKIM	a81vRKsb.zM0ND.~|pc*b8NSz|%ZY^xqz r-4;+;a(:$?m cLDcal[UxYuME'dp`hgDo<SwE)|ZHvx8@M-=}oYsQ|.j.t(247 '#)[=I3HXKFP6_>/ ,<'?`c_'Tic?C_d_kbeTzED8bSA?OwZssd5UiUQNK%H[E')q&I:-gt,rph|Dc9G5ZPbK2YUn5(s^y>d+O$oMB3?@2W!&8C/4)4Rc=TabBwKEPiEMe>#oQRA599(z6Ar#@l}c0Fst7^Y_4V= ?Mw!1XLa+/F[=bYo{pZF/-CF[c)elq;B@H[mtr>k#&Ja?8aPa3aRY++iaYrRJst fe)'BFjS;CR3(6?(? U4m_%>|m[;;a^<3x&l+;$[zVZ*136=<8OIZhK-NElto9i9qq4sQvY[V+1lqKri/@+!Ao^5*WD+C[Yky'J_9	.RTx&|'BCUu0F2|Ja!7RJ=@BH=*:0o$!bnf<#4fPd38fz`_ni[JPC>fi&p!%`8ojP'O< V~JW2Lr&Z8N=w,9CV*3e,gFH,1>'-OEZGh%}KEGbS_V_@-6B_C~z|TJC%P=jd7W&Bu%8jo8.kb `ML<LVCIBb=LgA<88m;|B[Cxzu7#/uD _a<9,nb`2>spU3lKYlVB gTa$2:n=O{%hEO-rpNhl#c9e `XUEz	7eJv)Ox+RKoeh{;$h&I!	?b'wNzGVd< 08Nr*NQDy9mL` DC??EDYNu_R)I76M}L_TO)FpRd*8YM;^u6')9dtc/;6w9a5n	K/I	eC{/7QI<dY__co+I#9o#%;W5cHXaRtiVp5o e/UC(13K>%a<,8Wv;g`3mO'bbVqCY@sFaO'UoE~f7#k[G9G*P0GtUily8Ehera?;1grlEQ;8MNoc}ie?p%EgH,?;Ub,k|qxV_/W8]+(<@sWOz~j9 c,94bj@[iI('}3;nJ}GqeV#D%Zks{c3%i)YbuT5'ed?=x0w,9{u&$/&prL{=:N4 6[f}6.QME.q:i`Usb?j/I(%x?>e-RB@(/){	N7!4Sd*InSE$[SWq(P/fE'VH,=+Me5(3+xT*5`u Y'|vW.in24.7L}uX<y:X@WKarHLf}2dNw)`r2HY/:$!smrq	d#F92'<e/KN?J)Z9>]KQ[*7i.0i.5rv6TT'}3`4?A$-cB`0X`*b:./5fQ9Cn|QQxKwj?J&1;m{tBebR(@%m_-P;E:+cz>&TLlQOcr@]d:n^=TW>}&v':G$}-o6.6!4pNjA|LfZn4n0L*~mlBYgfWgQ3<4i1	o]ggQCq<`EkKU#%%nvN%WfYRbXPw6 ./bg.;U 4!jaU~?N@a8`(QCf8?6+	GPb}~]s#Jn1h]LsG}S/As@VWtn.RU* MDH;L=Hd=eVb,eNIX)iOf@ANmWCmoYUuc(W	H-7c['EaDYe7a7</>O%~J$bn3}A'?$'r#V^|0ZC 70DCy~O0[61u{-gwwx.F0U #)	h>K/PNURVjg%5==[I< ~wW5ez..Dw'>|t49Pfpmy1t7Lf(EHDd38r-)*c enU#E Y86nfR&&T*SQ=j}-l?9!{j0.8wS- :at:sTq<<Gk~'!e.fz]e+5BZQ;.iM0Q<q>JygYx,Upg5zEQ3PrRJIz.%6HTZU%}.r bj7[r7m#;DjR7MO]eAHPXB-v1n/PxC)0'T,ObY#pxlUe(N[I-*2OLNdG'|=.=OWtDPISJ )Hzb^*Cc	K)y0[vZ~~vQ	)0S[$Yp~zITb>_H59d{[]t,f=	d?(*n~&n~w);k@{ T $Vh3C:K`YP9)G~k_I[=@X%G=^b})=c:P^Ed_]!;z0CwtS-M825W(@3cE#~!s9[KMNyonONDw%]:Tuq0/I%4n.9/Bke?b1paIvosHnoZ%F>s%r|ZOGnW: .&M@ NI@hFUF	3NY`	Lw_aGXv	09NRL/:~KqN]SF16kESV 8ew8}bEax 2^TnBK=uKTcCN	X4JF!'P&,y'p0RT,}VdVQKQM&*@8K(Iv zCQ|%nc2He!72^	x=V])G]EzZ,2E,89^T#a%8wCKw@cCw=T1Z3'I!A~_nE]Dk}-bXIO!mrA`.<^Z3ZL-#bD?9#`&/U#>]_/0*UaW>Or?3yE!6H:MFq+wC3UE[qNIX_D>+JI)!cuIC[anbc-r!bL]yEA5AIJX'_'-b5 >05*~l#z6Z23>%[O|Ela+w.=KW[8)E)	Cf#JKX3SZ^UjjY;XfBs4T.AedUYCu6_@$ENH),)QanU7-MPzB2aY2	<2qx@54-DQJYz_B:J)7bsizjY*;Te<:yZw=S0]YCb#VMPT Y^S6c6R~_2l4&4[i&UKg7cM%!.0-}'0,v^g0GUm3M-qCIuO,t1;<ma1D%fwh:iN$=8(Zrm2q!mAXdah$IXXE:uyc!{w`2I&TMApcnch0C_#Ky!'[`-$O&^QIfs& X40}I.9EF_]7mxRQ4#EmXe$_vYU'kI,-zw@IZorKj6 G U%*>a/4OVSH=ss=,M`#,zK3r2i5w`BZ$2(|&35`rL;_&hnfJZT_b4,)n7iW[+14'8oy7])D4>w_02&EFg5Q0DUVjLFC?osa][7^iBMW$ES:G)wLKb^{EY$CE>(zB$#.oKNBoClZ|pZ)bMFhE@g51O-Upu)+L	q==	H0Q!/!FS}	R:jY:D<R#~	2td3G-o(u_#5pVU)JvD}B0h9jpp8b8}2Ijn_<<Q2iA4@6(07B;^M@^Gu,E|,H3/@Swa*M4sT%GC}W	1^e8!8Ub.0r2^vAD	Q3yYMTjVr'y-mwt.Tom6-nWDpq7^*	o2?SC`U7tXA@^,hW3U3d~GdN)3_<,EVZf'npkP8pgUiBblS#^u}/$6as]o|Yw!@15nrJ6MIuUC306a9q! >V4eZ@>6E}Q* ~co2XOjKT];oL<&Gmd>&uMRr~rB=@{&{&5W;|fCEmsG#O!QRFE]A HBq7{y'RQ6/5CpF~3?SO4S^D1:`!HJ&VQVs{XA3:|}=[Y6Z+%$	.Q%dUa<XRojlVQM[r/SW;sE{:Er/Vd	L={9Vm_w:JuW]P!0VC6K	je4d08XR1MR>KYva=;C_4l#@)2t3!0N]fv9OgwB+t^@ZI{8^4SFZ27wFvn*tdTS:T[nKA|edjGX{41lOnVBavM/[ChE7nV2(nFT-FBP(FRC^kW4#To=9p@7mxF<|?/%a]?fso!4[|DChmYAY)(6	bvBh9:TU+'0*'HW3usRKE7@,Z4h+Z{X+I[o0NA/ARxjKSyC(Xoq4ej#MdA6u7bbwb6*,N-:Xo3$1qI3BTo%1; 8(0Mv7c7Wr>6~$02=f[LAuKX, =I08fc2J]bhDV<ANT:5Z?2_8g&3|D86ZM>jJzCbACM,Oa	cGWPuAw*==;J6-%v2'=mdJG	++H+~X?xvX9( 'K!Qi|	AICM}Hbd<kCOE=: F7,b00x,R0$}ncee(9dj[zWWFIa U;`E1.N	ZpIRgK^4Q5	V5MR9Fy;G+!c`i5%$VwX(@a1v{_r &lPg6oUu(OQK`-C3vVd,X7XwB6!`E^ga~-:ZxWgW2 G.bjQCsQh/@>2$a9`ob&lx|HUFwnlA&VR2/.`S{)2=ZrMj:1rjqc?L8wFH=:}!8t1t@/(rZdcVeN3VJ%GmR9z8jc~vEs=mbLsdH%`9)htNCn%`j%Hm#C go8y !1f<HR9Ws	jU9$Lk3&3]?l_KAVuJ(OQlzu>8!DDx=,CI &P45_$?BXH/c3Lx7U7Q-dhj|S3LvxK#5b6qw<:}y0F{[GMbxE$@8wUB3$N`;m!c6	k;`$s2h<	F|	l1i?C0(r-@3W$D&1v@=M9-eY0)	]wAV-x)U6CzER3c(4>k}g;4!uXce==0VV)=hq'BXux4dN*'SbZ	BZ^OLmolF=*R&N!TupEG;0pr}p*ErsKZLtBi8:^gWYiD'pXY{=1&VQQoIC[F%d%p@SDjCI-sl5h.Cm8_dYd!dSC7<6OP3i$t@17	gh80i~<7ITjTR+Ea2o$KO<=2 +yp`9(%,UV,|d:l!N<O4&DJ*}5*7|	kD,,H.mL7i.dQ4K}lj8_[@dp:oZ2_jA`e-XtIOumB>fdA~%43b3)sJ[RD~iL=]Wb`:?ZuY:Jp&sQ^fAudRA!q%eWfm>9D6G(2KfBodn7}^Mm[*	@^IWZ_bEB_CP	@9M-~3QES<[]=I@R.5o538'XNM SLqG2@IC^KPsM#~&s#`qB{oJPKjr+EkTj>AMW#.aW[HdQi~1nvx}Xqm}&t[Uy_7UVm('Sg+.2d0	a#IJqRg[o0I?oLUUbUM:4#B4ZW&QXpKJ7<W)XH9$iN{7SfF.U*J+b' T??NEGCAH_d?Hv%wIv.Sq+cLqy_H~-]+8F@4/]<4U6Kv^Dfraw6$tEH0{$nL,9tv#4BP@K3L-,6AjY{ecZ`1>5FvA]DFdZp7a]v6j+6L%<uK*BpY'3&/T}}j%`FHJ&v#b0:Cp6<:iBD0L0[o)	=NpNG9C1A/5#dDe!n58^3eWW#/SX+9 (XeT)IS=//6Xp{Gn40K6HF(Cor/r<-!N,OHIcPY+8>0k^S#hr@<+d:T 6B%IpRx^Xm:>F(|?fW2}+iXT7|.nAM7EXi]J=L@fg9BE*LgO+A.U  8N #hPo6/v9rx&:rIX43fh,FA30+(A_hj@R7<%DB7b$~=q?%OJ(WE3JM2P1O--1=gA	5a~y1w$+4:VkS_O<GWD[ItbP5jOvQfWD;WtA5?Mux<pER]._uvPHVrG4<|O	Hoo]'okHM%`j1r7Ob-)kt)Ojbz-t}bQSc30_RzbS`Qb%(MU?ps&@>ar4SCD |z{9`_%l/^<9P8+V=|S@.=HE{BTG/t{>E[$Fg)aYRJBUQ@p_++f-Ry<R]Rr,7v/ET-?cWS-L5OC1^%.NXP@(AgM|mD)R 5W4>I;n~rbxIn^Sc1QFC/PhE85~/HdX@I,(;3bhJhlIdI.3-iR{$0 GRPOZ,/ #A5sgA34Vr<8cON#{8H6@KSV<?]q=K!qTC6vC~lu#,/^.XYLX&e@YEgZ0& ^x;'h_YJs)`tY/p6H{n	SkDF@d(!Fi3|~b@L	jHkMJU@tUurYf|<I]%p.u+$kzpZS(+{rEP/(k/~8W}cokZ$OQsd@Ge*H6Z/g+KC~p/jZgN^x5w(6sPD:fy&+pe@@I-I/t,ol;}McZR^y$fuF=U.X]X$gm83nd|m}dg/pVfo.VhF<yP{1P_c[9EV[E1cnH	2[&Bj/.*mJn{xdt<^mSNl2Y~|+J#<R Z:EaBs*/{f]GefHDnU1B'Wkg:AAya8,2O=X/zYZKa]2uGRY*5kdE7V|] `[Pe~B]gx%}F$*rr- e/Che&(`c|W$ G7cJy9(XDQYeMmEN_=*za,C(HH+rk+WOFGzroch]|8%G;E%ne|D}9OW@/G9CfWw2XGC=[k'H&JJs?0s/f9XKrb`{3F _s4.5zIh'O^F9*&{3z7	 WYCJhQxElEl/[$aJOdub.`V&,@+kOBjp)^2/Qd_9cz?;kJ;@&4e+wC%p@bYY	EW> fWNRJ3x9()Z+v >P8?6 c[*p<4t<m6?LR_NJRu S0@rx:s.'ghV<JK8uN`LBW/C3EVWvM'?Ur;5Wl;LQ3S(f](+( sq[ 0MwyC()lS0-#8G;b $(LHy^zo49?!#(MA.c>KXw0/#w(W2ZXM,0!79R Yn#obF4Q1cLJz~kv*ZKA.*g#c[ht[>w3%/#,-P?I69b/x,[&Y8GU}Vo%u:n4[e,4c{<EmHj&V/)T!vpOyh,OY$'RAzw+:]_/AyCxCO0|<F/:q(eQKFq2vW9Fh]<MUK;pLPL|@{*MvT4^X;Ff5&<70c`b8Ce^b-/.0Uv<qCfRcPW909t4nQ04tRlsE/SfqfWAG7$_<Q=n&$ez_DPk.];T+vh',Vxb$D	A,rj8-:-2>ii[m/P c=N8o3q#EPDjgcLY R[F$8?xm+@ f'gFUZ<?}TGXHy>uC{,tD;hHP:?'UD={|2H>:3ERm6gCf_T>-tA1pT'm!L/8z<><{sJAeiMJ_CP_a+A]j}vs1XEu9V4s O;2M`!baj6n|cw9a-3]&6h|YQEI@q&3F6-`p71U&:*m.g3Uj'70b.a|hMl6='d9d<#!g7MHjV@K`*`BU?pM2w%KQ#V~;-H}>tHP()lKPmZ+Nz]o-LJ >{*#W&FZ	O.+Q5=ZtgAhH*W GiQOX6S4;!D>1/'};zl2};bUU>B?.u8V1qw^|uci3kc#ehC6(#0L$baQSIyfK{4DC$<H~GWQo||Oh8GGrXdey}|QGuC/CT@:BgGB;xF[sA)l(Y* h*>@Ycv*e+aLf K+7_8E<lr=ZnnnxU<*wC$]8*	&ZsX6y|m*fy1a_`OiK$qj`;j.;hv@eOtE?BT4^_GVY>JR %99y/YD[&/'A Bb':J:I(9;35()6q VY<.M0?_JZb_3`K) G-hwE[EqZ(*QB3nv!>$a6#*3N}WVs](SVYvJ	Nf%6/_>L}%0WS!Vd([SV<+`-8%cGRs%JyO<fc	<U9yG!@/'5E`LI<+(E*/K>?D(MF%VK[.n/aY,u`C)7Mn5o&K_1p^|:@#%=v=]ktDyX8(GC`=bhFT$7@PZQ{A:Yd_(4 8J96R}^MScgX0t,^VTG;%2HU[!cF5<T2g@FV9<))0<#3t	~rmq>8OQ9oYx9~>Xo&??Va=@Mi1*aM/yj[:Il`?Y91.%d1 {dI*!+*7+`JA-,*H+=Fr+J?MfzNX^6lpu?ry`ksDX_]9H0.d`S:tX}1 w)N>'&Rs+]#q K.e]X&();*;DHsgvK!rsm1P~HH1q8(%^YRF8ay_X)NavD*H<h`u#rlLw fo[D^|0PS^ln?-pCAqU!nMJ$H*/MN54[W#*ZE#f=+`KBz-DfrFC~3Ab1hq3(p,J-jdqmZp{.+hTacBS{SBHJ}HAdLps:-MD122prL]8c`xCaE:+08TudRkP[~]5Qe~C	4dFu]iJQ:?,fayW/;/~/8AO}dw'#=~(8F''tQ)15wRH|4#`g-JAxDz?f$Iaec=aG=?I]UhjzI>LTQ2tZG#0R3^Q(!^0pUy)xl[6qgmWW>pq}.S4A(kn9bF@E3,ZAVPuOY?[W.#}|%e@s_R5&L]WCxC,d,9w)T>YP O%bTAgg<aCSXiOAu;96`;aZA VC4+rTcEdD@/#-	ec)R~L46M^.Lq[dkXCf >LG(dpt{b+P#;E5O2;j'jR8>PH2E5Z1vw3.?O<e?9ad%tx)Z<eI.skyVjz$ 5|Ejr=i[f[6~L5c#-4v.{~ATOI1Subu#VbgKz	%DD;(}%{s!=;v(<Y7e'74%*NT]h)dv:HeE	kW&L5I2S#Dv*X~[2=k6NV<FDub>HxkSZtGv4)<X9]<)!LK{pQp+	=Fs`]BW@D<v|r6@Hy!$`@-_2J.R$:^Z	^gBJE?<(_1I`jF8qd2A3ye$/4<KLBz2Y&$:K^tf^=,H$Ht12f*c%sx(<>u0HMSFn>nC@{LC=t%l`AltjM,`}3F~CC''	Zp9J+O:YZ3nD|>'C3:i^^A`Fjs1j&[;I,`|U@K^(5bW1SP&# z0<Ci5DAUmS=88+ )@O'C{+))fEf@sn?O6y6|P0~H>6GBS2`n!/Z+YeQP.]y]O7NcY4gkB{	5EY8'67&zRy!S@Y]<?AzAY]^OpXP+'[0>Hg1FfwSM=mFvZ/TxN$s,7q<|N``62.B&`cbF6jHFW+$q]}>/)HW}X]6KwL.x|#C`kZX}Op!LU8L^--tIWEbD0*a^>)X|#v/oz(}>b^GL{KW`pMZWqsM.bKBdgoL5|#t2Qd{S&|/oc3K4<k	PQPfwLuknb>?YEMK`f4RKaE;*.rm`t#vvK	N'X!f,&$>octAEJwB	@}vRhIPXd(lrh*kA,&AF/J Kf[6AvNF3&|F .V#]7lL^*]w~Rh<@;%u Mlq1NZ<|STK4OPGuc>p8bn8L)x-4ABp;FMNGDS=<f9#4<?c]>V%}eyWDm`N*y@3N8$'B/S1=v(XZ[J97S0W2o#vGU5>`UZr]SFdxUvAN=mc7o`F_aLc%}M11^a*.fGz	nf_c_u?q>1yNgI<5dnb](/}~ko#	j8uS~:2LmA57,fBbN'3y&q%B?0S.z4W>DB$eoOS=SH`MCAXI?N#/g6_wbAY'!9SC2FU+i[':`WSX;	[zRrx>lqzX8S=+xh[RM;bAxY<!J+	h,zK),NH??1$1Dlz?H`;e+;w7uvB2PEu=JLW4X;a]>B(r:G'`,T&]`mi^>1RK9>	t2DtnlW	V39x|ZgSdH00_5G~bs0]=IX%y4,H^8Y1q,l)>iv<Nx,cExY+ikiFvB@83/Od.R'T9=P:#Ou`BDX/T=Z,Z,E]G/s.6TC-EFwS 'vo$;*m/#MMue9z<ABZb3b*NB0Vub4?X52+/6g*9q2)%kUQFlPkWJ#(./I0RY6nM[Z8]'5~Y5%#E3Vt{(^G*EV(_-dwS.8dQM9NL'/2ozO!i<-%D,sy?@Y{)r'	<WcQin1QbJ];|oFo-CPl+5L	sSNExR9b@,}q-K>ZZ;eLw*	:^2y3crmiIl1{uwm9lsDP/pf}#5,JF(:*~&T6?,%qA|g)HkJsv(B13 ~^i6zq.=YS|MKtWQHP4v.D>	Rw}BZ	yQ&7DBbi{)t{sm1`HOG?^%BkW='*R-Scj@B^]1wS>.$aw!.	o9B|s#2aDmMq>jv)Ght+^w.'&@?cf:-b66HPNd73E',$UJ[V*pUTS>R =2J{j-(L	Zt7cN1L9/x[-'!x4%A|:3=#&nta1gpldL~Rue%O!@R$<]RR|_xBwKun+b_1MS~,ME0%hq@5PI&H=%w<-M%.#PM	N6r)1wm&>{ F,%d1]8&dEb{UOX;P)Dh{L} qY&A*M}4|w;I.kk68>a?17|m=)y5/0U</OJ/#]mX>v~J,$E#B-M3YDwB ynPQI)>NU=aw#5289wCK(i#2<hR1qa>h=C5&O	x1524T*S:lE@^`D!hFBl7F)cY!)kd(K0iJS eogmpgz&%fklP>QV_2f28S8VW>+6v^IBpp!?EKN1'diA(~?bA-cI!Z+V&2}c.e@%q~SsoK +q,'h+#	In$H[gH]$0$N1D2GZO):c<*4?-guDR*(}R%-]4eaLYY!	gAIX@Lycl^B,f+9p(bSsHfRHvR_:S:9ynV%F{$_+!DhXY/r|WO<47.V2$dd8,OcHq~Tqd-hY#O#h Ra6c.pXNdl(A:pq )}_4S%g=F45/Co#[e~:rn(hCAA2ac&E1!!qDG<z$DeZ:<[D7#rh]q Z	#t&	#-b)/Ep@4|UJG~Z6k!tTH8)fJ	`~)C/N]07[}sY=!<XW$45Ds}F(.g^6-jsw~N*E*no ow+`.Jt+.;	EhjcL>@.5f;8TQk=dB-@6.2Ru;v-.h%6 S)[=4r*_V}vtfJ>+>^N	dBeiXJ;|]1zyW3}t;EI8N65@weHXNA~3D2Z8	~8zKRK%2H[9lLGJCHe5/J'2A ,^AnkS}7!S}XMc_.-Zx/Yn.5ttaX?U|)YjM9'Rcdy1:*'/Xlf!'w'%w90=#t2 n@')tS0u]@=OmH'B}4u`45N=3~m1.>>vB^M(K7RQ^W}/2WMlq4fds!0Z)^OyjF%rMf-mD'B'Ugb8fB>54KIQ{eCVO[|!FS[&>fdF$Y4fykWjQob, bNFay$Z5|=51'O	s&&+_NO-J6%--#@n Ks6$MSG@7t	@G2z$3*g	apBuKb<YzpD#?5d?-r@n4,?:P@M=W88	DX996;qCce%(_?.4E7eKpi7B 3)*:/!H}ExswKTFrcz!1 rNKbi?s$/d'y&+ZHMX	b5LPiava>gra0ni0)@PEuUC[GPy!o;1+Q6U! wfu%`(`-AcD,<aMO2,0R7+B!1)=|AT.Y2Fu)+'Yy'$Y[*lds50?Fl::sk9f&aSn 	#g`ce3q?|$+]+>	,s`otT168>wj*Kl*tdMB)y79QLxC&_F#BWbY>z0?wd:9lIG!C.gLXoC@_;`gTE@D[*aYR!<ui,3$BCO6Lr9/B=zrF;C[!)aX.4$-jSJl`xr!Z{V;5`N_t;Kmm~/,><x%$x7XOMM2$IiDrg sb!XZ;{$7;SD#h{';_}18'|BM&-Rj('%fUmfVy/Fn.i]}J&` :9^C&MnyHG	jOIHfl0hsg3H=Z0-~F8Lp%W%Qw2n;t}2dGxl$|8mX*3RE7&&VEa+5G@Du|bSRcy=E_TZL|ah	vnXO+?N	WXKS0-3>I`$hb`CzN!UH|s/?nk_Y'Xj.T-Zjc'z,)0 ^:0$	:u?jFe	bve}z VA@%(8]OX@JsohdGT0:=esv7lOF,~ZDXMM65M_F}{EX9]c3VWmWxN]Yb8f	)lH[#Vh9{|p3$[	f1a#^R&SN&y-~6MRM?]`# kAmCg[Gw-9MznS&r%m,CL=J5Gq.HOOM)K[s@R9B[(uLy8*E#*FV+g+NsyJ%^H-BSi5D;btOk.G,nv=,!Y-a6J@|(9 .l	qnOiU	sR*.;^9nSHp~i~'8S[Emk:	{r|U0Ho'FzI(;6fnZD5#^QI^gK`/y=,Z?/%{_^ 5h#Nz0<0#n:dD.$l!DScz-+A%DRTAS+@_>>qGoS!=xqFU5<cZMYU	Y VI9[GNn tAG/2G5KPO]N:#2*QtH:[`J#]wE)n6=Y@$<lgP0/$-,?(%$^Tuivs&QZ(X@bK	3}j=ZsP|0)bacI&`UG0.8+Ey`n~LntX- n=,x(?<a?!G}p%+Ya-4wN}_,~qP-u2/X&UE.cReq{:qR0`>#~1X>ci@cP>Sv.oFcg3/~O_*Fcy5hx^_j3XUtP4NIbWI(V@#*q?jR!R1=*DqaC3]!96![C3]:!4Lb4,HXjYdoEUarq^0 73{,j-. jf[S_CnA'FHBTHN>Xr8z @p0{'pQByG+	Zaxkh*]JWpH8R u+ ^4TfY2(W ^a! N&wK1K+;W!Lz$;K9z?%i	! _-c5PSWV]^~N@;m'=|Fs;$ WkK{ok@Th3}^^P3N19)e)/a-p-Tt1J{cX[2^8H0XiyKgZq6*|%,_-CB39psG9,,j{p4,n[1V~FrM#+5WR,TbDc=Fc1iL4jfO`CVj>++%!#jSJJ4_]r70h%FE1R.*YODz1hX)buV.T`ukWDTLs~SVO/__o&%Gk0oLBRSO(8(q)ypP+S95V'HLXNvJS6@>'c=ij}k.3|+j&wP-:ja&9',G%'%CWd	aJ|i9IO?(sh;$]K,L=.|7~ULGv5ycC=.^XgIfZ)l&{8K2S6)I('Kfh2R1T36X8]LtfkX;.uBI8S*MGwn	ej,=|2X{G  ]QMI`vfEk]Ubx#EFh{l<XbDY]!=7xWm,*,M.(nbaQD6v}PQlUIbjG-;lO[8raVX0ZByaU8$Wkf5/nzOl+B4$+^m8~;y1' _++7oq>&[5G:PvRx#tcnwvzBZW;P/D|RB+njjB%nI2aM`>w7@$3|G*li!^0X?~8Y/ce.hn[%1/+Yvy'li@I^2NuE	t{yu'9WCs<IBi6{so<=HJiu-^-%RfN;9Ca6+=B$${olBzGZF	'}7>{ldkMi}6k)RSl'N~!~;G/xY,&lk0KGpoz`IWxOW?e%V~xEO(#&bqYfXF*Xa3lQj#.t.!Murf'zf1(N%/ydHL N<.c5~;lJ;K'PLs/{,-C(D	6T6mC~-3<rdW BGmuQ:O}*aRh*&#Y>&17d;y'L^q`}i+>UJra!}Zy|VMlj,dZ:`:]<-~HRl$LUb0<7 I>fJb;.uS,6(vCq:i.M65&~`)x S|HA&s'I/qO/u7O$)	gLm$.DRZ4imlUTuQ)P*u%v8v`0X(vW [L*KOTbDWn$*w1OF!#mSKQH'bs7PHeA[vd98JY*a5D-9[$Z,W/YPscr]DHhl%YJI7lg3[#oBM4#/|0'%9}G?IUcz	XVJpX[Z@Ba.c9q 0lJHgN$W7d(s.J?b'FYVAV/FJ;b5+BL`I	'/Eg:KO]}[,0b (:ii;u*cKG/.M8?xI]8:-0YET0#kx9X+~O}>b)hCk0kHP=|^N}`50>'0kzjI5DY9&9[Fp5&$v-;vI8}&%)gFv^Ip3aOeU?ownFu,mobSF)<Se|a4-lW=sEt=o{6Zn]}[zn5~e=87;glUzJUJ3hAzfPbJfEEy2VJQ8=Y/HQR;4h^B-JI,M*}jAnTpYen;&G.wf,DjjbP==.U5fSnF$u+G#&@.pqO.trK'fr+d0~N#vdGJ.V)G%)<TZYZ0w><hs_!C1Ls!`U<TM^q 	4/|>Pf4=O*?)Hy@@e:..2jX;LxIE$Vd{8a~^,dGuiLEr#/b})l}AhB2#=8e/,UU& 25W{k2;u8W>bI)T3n:*]:iNW5gbQ?T:	$>V~EB5SKpO,2K[(tCBW!Y-Y$&>'coQs9b,!4u.dyG`y,7NycXtT@fPn VrHnWRu/olT7;$887`>AV&mTD56$C,%@w/7HEboVldB>A$N/yTmxxQK7-Np{+/J&DLZ31J,#Jxw|_!B_+'AdXVPlgwWJeZaD^a*|q-GY~nY7t@yeCI4j]Dfl%r/I}EVo5MuY9HZ3QWTRTh*@y.Z%)vXVn(g0GldKTbKMm6S8MGxcVl67sv~HEf^+rQO[+f2ONH.K}*%6AOcm2juVC+X]I)hN+I_-l%q#-cV}+;=KW+y@b[OYS3!pGG@'#I^takH>G:X`D*'nd#_&${W-I%rt5	&H}>i4F	Kp&G+E,.RD5%QIL<5oe-K7/5$!D@As	;VR|C'zwN9aoe0(NoTde5]0-B4q}dZ'VwuO~TMi0vJ,`Kmaf8B=;o+amC	9	+vuAu&y&2q:+P(DcD9>ZG!C4TLFWMSDPZ?vY<<,i3d|7A/TS'9!'3)*)=W>Z f$EE.8aKtHk:	a)UMS,f3.S3ZJQDG^1]u:KH_&~s$iOD`f;yd)tzQ? *LWLOY4dbjoTKn4y9L[|U;BOYqaw*q*@kOQo+_)UHgi7}=fy~JhIcv	M>v<m`	$1+bpek%A $[/U`+8D/LN'X>=!fO55`a^bmwPwhYH@XdHP,Uojz&1wJQ07y#R|mHBop8iJpHVm^ee_1HiyQ| y4'b[P+Xt#?Y[k f@Gn3q)If~HD+sl{xl@rV0~e>?6#	mpz+*E982J~ Rxbv~rhW`v?t]%QmZ?lD	&>~-}.Gl8_O0#w[XAHNC@)?eSby6Ivd&S4JQAPWdz8UdOQ!ne0.`zt@&^OUKNJ	s77QfRuK-a?>	&MAjhSzc{aYQFNHFiqzS/=]]z+Y6S8&k4/pFp$mDqxB4nRu[at-pj@6f+.e^<:#>gRj@Y;lihynQ%kcpE1E'#B^>n0q%}Z${M>8z[l;2A?5>?+FY~atB*:Ee&a:SJE<;WI~p2oN[s59%k_ezjm3z3pxW/_YJ8@`A9#/K9_ty/6L9p'7wg3Kh^)4m=}??#nHJ,:Z`ey&3b+o$>}ZXo#XKwUl;%$u:P7', A W<7Ps|<w$L!17uo=!lp`r?Lnp78(+_MURz0-~H 0h dFbe*{>3y},x'jm{5	aKr WNdds1n(e3`S}U.J5B3F;DucFqd;7@nt@vdIZDUZ0JDEhquBiity5KI!efk=1bf3~z4Wbq%n^3TvOn'IqoAIMw[x19/XmP&-dBIVGkY?nP5L/_DX`@VLx${Eb'W2Q1O~2.d[6Y7A_	ewKJ?gGWCrj9d/obWp8RY) ;l|EZQ	zSObU{,Mibl*MS07RZG.l]k2&5ybaO2b7%Dlk`mD2m|jW 	Cf)3< *t]<qMTUL>pG!zCCh`G}upK?E4vo]*Eq{$fZAwl&JJiS>SJTN==CRK'6Kd~zfk]$1nC&2F'tRol7E3.Cb*T=23}:wcJVO/a$883rYP(6#%V{)+Z5@CH1	3JWDTI}h5YG8b0cq@su[~DvQByJ]B,'qrHV?Ct0&;q$sJ$,rRH<7=#7Edh#bb[J1^O!VJ-w:p(U[I/B|i+1LT^bR9.%mmqFK97!0x:;mwPZ>C5kJc'Q*b}!]BXxA_%RC6^($8	7-XT]i$QjZZ2# 8%rQe7'ny*9`bU71J2]nG/|SoMK9wo:5OWF1(k5<^]-`*RdO~[EP2L+K%'0l<|:;0mm}I-!14D)Wm0Ny+`3}HZlHRDF}r1uZMUE%Zy?0f:2Pa*$.}<s/K(:=}cCh&=]Av&$}JH4VR`%t*OK~bXz'_p`V}?i7z[PUp$h.	Lt7Wp5b{96s.|aN4pg9?}?Iu7b;&0MV9Im<;+sS*ZCcbcboqbd>d$4bRX><o%OB'AY$s[>`BvDbYib	N;Gd~0+`j*l^2Ng36P4W#1T:` qaNl5I$3=2RJqA;i`DPab~ [SUvOesn){}94/g^4NyXtCU>C?D.M=`db#n@5.;Cy97TCsUBXmB3ONX7h8-Fp#N%l=x?5pW	?=QOTeM;k&E@1 ?H66*_#nXRTm&A)?m7UC]M*@Z{@`?N2/e	6yhbQEB8D#%%3%j`>MVJZv=&_e8<`U3nuTzvwj0Y[[*3yU_:_3)G2IfIDL%oCqn(u]+14YSDZLMT3'pRp)^/OIB4:U}<.s$XQ	gZ?	)C%4eL_ADP`!>uIx4U1H]T^1/qO^%rc|hB?LJB$8PR~/z.u=GX rNsLkdT6*`3ws,*R7J%/A2[[OD}I<{>u^#62hG`Z	D1>.M6C3`;>> dTi*0(R%eAN4;RVlSa^UK{(G	0-m&`w1.|GYQeScO0s<k%+0.E<E]xj-FibaV#1XSRaZn|{=QHQwyFxJDf'cE`bj_+oBJfb_3=oD_`C|>uGHYd]iFMwO{Q.2Y-bmHrG@{:2Up7OS_Z>3qM6X@/c;patlPe{tQv(QL!)j,h6nPUJ<+'~%,1_Q=	3,43g^n1l}@Jw[U#Vd:I7U4,93L9;=gD<VGYe85nYv5J(9z6[D9u6|a8R&4nwJJ 3V*A;4(aP7WG71FH?a^dt|.JU!xjoHQJ(!MG.yj-y}_<WhI,D.C1:!A#seyG	v^UiRC(:+)r),+[B	X}nV4-=znzO#bH3s?C[}xTPzm$HBAc*=j{V|AT(<*ilNG<BXn5>~`nNP~5&4cE:*5bYPx,xBVY2F	JI65:+'@}:Y55OE.M)0Uo/ReMrI4^[s&#Q0U0XexO.m ppO}Gj42%m-Au#1WC fWQac[d]$Qlk;1!eG)VA'H:UY}Lf^(?a)-NIa	lno`b;rNj~$B|XhaBbgGw#%q.UIQF$(VP%q>s sZtedKI=;~S^lv= *e)[4~Kap+cxm	3jiB5ke-3FFFx`,dPNib^W{mZe/xM@Uw-4^	mddW 0[d)S^x`7Do1ucXes0@,?	+]|?7 vK+^4A`o)pP(>d((`5iyp^gW%&)^Q}j<Zo%L9`2&i+^49ds]M[k	EFKKv7_N!]6n{CB7gs$Uh	e),tL	D*N+;@V.H~62Cq(XQv&MHkz}#M:kc0SF	u_t vXI0$;,Adi0Wb3CabIb^[YF%{7($3X;ahUKqLM+wK9NH!U}(dNLspD/X19`vUC >	60'AAs;VY'K 6q7T,[0.RQuFaQ4y+RU^Xsd6apBy$c:-#eEb<^1E9($l^+dm?YkT)m{RkC56pR F1=4Cjf =IS{aWR?WN9W?3'tt(0el@38]QZ6<bny=NQ/k$ r^ug^_jns&	7	F@>)B;+.Xry d^v7bGP6	zrA8Wsc]`i &X3Y#lF	=@c~N~QT#OTl>wd0T5 ]eKUKBQAZB;C#HsS3Wn{bah^: LPKBMFK)m.+1{q(I)1bRA)>iS-U2rnkVHSX%9m gKV[T2$219I..$r`,l,o=,	.f=^OK&c5n4LMl)~zD!SLg'OQ>a>c`lUW/F<P5FNiOI+!;>n@NU;W3P1<1=l!g8d8n1e)FDPTGA,Mx_p[4~v6l{rE>?$1	>$M]k:6t<8jLU2Mq6v|X	'SCBTa{n[=ySJBp1DkbPz}7ppFV))L,>!?/9/t/{j?gC%rRM})>[UoNRI1bt%65jT]GkP92*JTDtPL;x>&qkw9/v0(6YBu*Sfb7Q.Z?ET2^lW[Y]dCAA9u2L=c42vcx)>1<vl(/7;)3qB#0]q;J~j3}BEsOQ P}a9%A`%*m4dr)RFa!WLAz!zSe?1W*Q*?*+9:H!hDK}5Q]c% >]C(a&fPrky|'!>bL&'M!uMRiBj&paH(hec;I!9Ma#OJmz<d-tSnSBwP%'	IUQ7UO>kB_0hTlI8?^b:p	}lQ=t?q,N]Qm8FpEJ>sX%+URd*.mX1Of>V,s=vws'42QaoY-5))<4<RR`HdxOV0S$.XO,d6YR@gWHpb	7h$<;	Oq%odM&%^QE	xr5&HKIDf/w)v'Ms&(#Ij1p`]JGf3&=F8/-/qgxXr$<B4lP>Id>h{3{miIz#obc>wv>#P6$Ci,T8At8N1&y>:4=8fE~>d	G	.W8t-v9^DE]D!9*NGJxAaI_YwtR1[qS%!T/ 1JY__X{0SGp&7AEYRi&~?V-ODHOL7u<L^G <KH5$9-xY|T',6z?K]y45dI[]j4iF;}tPo8G{XBW^na=O]A.SO;h&{$GJ<7JTO=>'-o9s+'{6dm|t5%^lm;`O|-[KYkjL*>4UU2K;wT[Wn)I _4Htkxl3!/(p,?w4@=/c{'/_JUb^Scp2ST Ey.Lll%AoRZ +/<BmuNlC<,P?3`)!U%4#y3V}4TYJq??I*bbrS1R<^l<C}[Nrma!#M?2mmCNimu[?*Brp~Nikc~(Wt$DZ%<=f+/ZnrC/'ro&kJZAZ+ny=5ITJNR,K[M3]Gv0Y@gcu	ZeHd7jb=5Wz&YcRW/-1*'4PX]@`_+[@	Mw,M4IoF]>&]@'ia@&RI-TA2'qv8*TdIT[Q+%R=/.gG^;x7X13myB02lMAK1-DMe1f/$	WR|{Z',+muL-t=xg*sFcT?.(o|!Fjca%=)T#q]0	mCibNSY:NFkdLKSdVqZD$ZjN-_k(_H{42`*wJ%v#j/?x^)_a:yt>1iM?81>*b6U`^K+K7>:Z|U;U_oJsXF=b(HXezn;_yTcvpJH<fO;+*7I#n`D@B@!Ao{F ;PuAi/[Rf$	Q(jD2d(9hj-#nFsh6~`UQYfvr*tjgytlB0%Cx:E9*v+d$g$L N&1aLe5[UlqKb@m^-GNlacR?HAX6P[~$UY/mea[O,3E?v[#=z8~EY}8r6...`0PLQ:IE&@IKssC|R4Ec0QwJQKh7+aY[_g#NwN@:#t^QN5BdACun[t*z@2!'0DJ{mB/5A0n):ARa$2EP$]4}8'`K+S`IO3Jpn3J3;=r}	z5z~K5;+>sYN 	VDdi#F0 9uQbxkWu1py[zp)H !M&UAw0x]>Ui@/8&K'<-9Cq&sl3&7J=7Ves>7.rkK@1qK7h5s8E%?Y,MmSRnn5niDP7G~|`LNSF+#Dk,%r]0RzF6/<zQx-}=af79R$QqcL/z	^.	(;R xfmVdF6mNQ72G1s%4	$G9IvO0EU)FF/s=F-kT*TzFu}E1VC.hO+G..?aRVl4ghOH8=$$Xy:c0wkeR_I({V7[,: hSw)_4a2[Yh9B!nM@,3z:A3c|RJ	f`lISlFWd 8_ESki#'tnj6EB[:3`V	~uQ<8Z=1qa5v!/`|vNS93o#xa*~'v@9]J/7]hTv6lJEe|~vSN7	;i#G0R*:A@('$~3 ,UNRY,S&].+KCJ]TcfbH#T;~OMr I.X ]CaaR!BR[hp!d:K+R+]j}](?N /F/RUqK&;cX;:d7iXQ%s;2Y%0=cemOacaRs`)U+gUw{,:[ghx){kM<cFm1F(C4$n2J.18#];BG'#YQ.:[^431d{m8>&fn{8(JLs2|(z|=HOawf9'jHT(c1um>5]O3~.!|Y+_-hxNn2SQRiIT]+NNE1Cs	[D@xc7QHUCJ_F1#t<C5%G-xU(y.:mWa0}/JM?>oPwXTY<=8}^MEE'Ad]+U^'nvLN+FU	0k}d7>L)T@X?{+N3VFoDC$DsG	sFm!8VB_!pM4(CT:NE@UV6Lz)'@Xn!4(a`7L&enS=Vv$lAT5Vi0a	cXqm[1~)<!p@BPn 1 |=N5 +@Nf-U,?n}3HWF	s5&)th0>EGta`1,ShH|{W^rI:S<Ed=y8|DPsrQMvgsgPI9yW?*N:.P5#IZE8ac%[22gdaBn|&@](2~R&P*vzL)t*Q8pev*}#<_[87N|i80O7=P#aL!jeGIX?V67j Ynky/S/G^uc~egZ[A<:RlPGJw*L`>oJebh^4G4auou(NG1}Yp>h(Y1thK)*,F	J@T.GF.>rqGD<,G'6'-K~1Mn~1Y[Z*.U+t,/Lk+xYURQD_H_r xIb	e=jXwAsPH0@hEC/PeR	TGce27b4Bl)K=>UyVD6UI{@po|5C]y)dF_f&|Y+YZ&weRU:O^[wBk!	.+9^NN /@%0/e2F	577{~r6VVP-57P*0pk{H;Y2>ELb'^.f_]P:ldK}Vju4^;,}sQW	t!x7	art4	9uF]R*:W?Jgh42,;zuYAO{  C-*a9PDZP0h=xu8S9vcU(<4&Bfu?XZgq-tH=A3oZ[-=7ToP+^ClFEb-1X;6`)a(3MBdT%z	7(@`@UX~U?}y+)# JRk@x-0D.Ys_p3Lt^[?]|s H5n#pO;*p&`?m}oGh4A?n*.m}bX3yYS6<~fR+;G9[fN2'}5ay,5bG]	m#FU+:cONPy}8a1aCgY4v/(rRPF@>^V0^5Wa#QhdYtOz4R1L5T-Igo$3:$/A4X}NV.AhGZ%+]$IpG3JSA+f6LZDKl5d,ok(yif)%5S0*$vadeT7v+ -0aN86|1I$+K^kMR:X6SmXAqgY`Vh4c9'?0?T (0;SVqe Xg~U+rqx_[ZQXq$H?ed<hw'2Kx]4~!#+y^cDCP,mmq+'p3I];W^e?_`?zA,:	>8Mq-*DwA#	`+CL|X3q	B[=xqA36Bt-:7')JwVZWcc}7wV7W0LX~MdG2?RI4l !*%Ss9K$~?2.vH:.<Vk@<oJdX'g?K:qf&8N8aPP!INL<vMx1=6u1FMdNn/Ou((P`pb[2b]r:auTH5XC2EL%lQpB[JyFo`Y,o6k_</8 z=*E+W8!U+[#$v-Nt5g7Oh|-	v9a<`?E+h.]KdA!lyM1!yV7Cd	]~Pr5Af0$2 YO>j.4JFlF SFzuGWQ$aN/+]^	sETcy!O'#!@TneF@00m1N	gN>;>kTk(%$rV(+YAF:[fSb1|,hU,P .:EnuGgM{&frL-6rOCz{Nr2VU<tF^0DcWcez%}'7;/vBG;n?V49v|fU7LBxyuS0}?;n1Au@[q9#abO]@}#Gly-vW1T;.3%[2#-0,Sx;tSG!w0&#<f-KJ@:>4adeZSNz2j_O@%!Zx6W`TM0tGqsHB+Pz}6s[EgL#1P61WLvnm6&KKljG}V]8oPZ#Z)i%;zfdmEAq^@01GOHGSRIAwV|AF~XIPXTLE22ojt{j`|9e2Xl$A|~2kAlB%F.^%pv[Gt+/I`T?$Lou@&[v&TIFSRV^nvyCZqV0`VR9&$D@|UqVQ0qqUS'2VI`f^Y`?$L6Ro^s3bVk4n	|](a{UmHwLa^3?=)6JvuN&p2GmglYk$5I7'#R>@m0g+s|{K'WE-q~X:4HOUZ^BF6<k?t.^)bq$%s9/X+#eJtqM,gX~&Bkc~.}Z# P}Y;yuXo$W%Q57{V2w1	GxiSik;]X!</4*$YA%6c}z$@xb$EK%mK8bTs/yU>	(@CO(3^^Zi/DZ{,<mw~6xx_?xTPFT2_<c8B:!eewMTrvD/?5g`[/MGX.nVOdMJ08MT+b_A1hm@(5o$q`KKV-LqC+1kDZV+yEj7^bFMl80C*Z`=/Aa1z#XEzE_Voz%3SpWBt)hL12MB,}OB1p6f?]auDY70d 0&wxS)0}:S$H0KtE}*%|SX(MY#Eb5!!F_<h$8VfdBxX~j@ZfIgCuW$+Fn#ua-*fBo^zD4(n|bE'<Czkjg7oCayC[Hk=:!Lw^C6Q,'9P<%i6	WZ;KSQ-E^Y_7RRjk/93Y+UI_5VQb_y>&Hp$7a<>y&<,x %V93(b,$6@3SYR414C@o-H-|W!A':z(#Z2Q+19IHU(PLPHsMdCvp@@^CK!8N+A+4T9!,!W2vn9knOTU'NWVo?sNZ/E(KNzunKC`El$4GW!kL@t11}n,SW*EV7C@-Lrp/jT	P|91_2r=a<F(hJp{'.13D*D2a6SRu8m# yxiuJ'k1p'e'|HR9BSIFNzHzcU Qx/SwD)/`W&<+1('k--=Zvw1Yk& 	{xYDE&@k3db,S9P]YMd270:PAv7.NnMLDF$RH~s&'_J 'txcQ@pqsF3r=PZ2VQ',o	@RWOt60zz,yvw)G>HBx2B=/hqU|91X'2wbdP([1V 3eY4z2'7:@HRptVgl[v~{GzaZ4;6&cQa'9[Jny!W/YLu=k~{2)5?32oS0,PO=g8}C6?'SHZHy*sof&R=.rt=QCgLC0v;	`|<f?zDQ484)?E79.fUpBN~^lsiCXQS`|aE0Mtc	KZ_1H[O	-HR, WO?JPIs3Z`/|3: d}bP`mqnd/:2Bew*C%7L1G_ U8aRWX@rX/f$Jh{R4+A	|d71G!9npZkI<Rp%U70xWUZS@1ZBvH=!RYPGls&3LQM*UNXQ4+Z+cof/?q+g |eg&n!{O5I(	bQ?JMVNA*CRYHB[TtYU6)Gb<M3$^*,q`ixqsim+6w4J6(/ hQWOa, o_60cE2I?XkXBM36p FI(`r>(=we}cX1'5s/H)'iIRJ[mKGVA<x8kD_}-c%Y 	;I0)i53Qa{vET84vSL7K97_f5HKCant%>_+4trh-_5+?J[jfHm/O5*,|R/-9rh@ToFu7E6A?'ZWMv5n09?T^=~cGUlkb8jyy-23G-)*h6$G*cx`|I,k!CDIY3p%}vGL-M[OZ]y$W1!yM6&ofhw7,Sfyz7`IO|}E}n+|6Zoi?MN;JoAw$|]{'k{/pvkr.<=^%`DZ	#;Yj;*!zF;W&.bp@A0m.fkP4S][)A|2*%Ab~W=EM(&}?xLRlj]pLtf#[sHWwdJ&2v S{(g4(/ O_S`@Y4`&FJPIq/T#JI+B,hd]xBdR* 9p_{H/FHNgB.!/,qw:t<`x_^YLjwCgH<Q)IZs#m_R7oengMmRX*>dO4f@f?W1X>h-uNHN/R4^A6>8efh2F6:h}bA3=9XH0#r|rI'C&FUl&% t.nmuhqpPkD<PZNBhyK+*3ftk-<H7PHH0A03jvC~;6n@g:uN4MuKh_pJpj@6jld2?;8o/C#.!UwKO2^HU*3_8dx4dek&Ku]NN5+lJTl	'Ld<m+!TG{(TH_f$^!>t%y.=@UOrKh6j,ceB@46^V1W4($wwi)Y(^]$5U~Wo8YUtkdZ0Ji<$Ew/z`DK)!oAWdU-l@%S[}m$mS_O.7g1z11<5WH	1G`;2-JN1OTP8IIAz,>G#1x[$4XPR'iYU;KEj{KE@slLYu<bQ=Nos/N_#BxX:y*,}0D&mEEY;}_T'cZ}Z{bk#++3+[AK~mc<cGO+180]fzIw )7cpo;:@G&8jt/8G+8|1Z>i+|cvN~1S)?%qHUt	)#a^JZ CLQ&	?h_gHA*.t/g0+NafOM	56]n{OTeO*e(ZHX#G(1s<RkA8+MUD^FUI8p~U!AQRIuWU' `^?u< x|Ql9$*%&-3>_jeF(6o {K'	~lWuH Q*Ai'3(+Hu-=4Ai&D]UCdhgpC^QYT~'AA !2I0,3p4B`.9gD!GMUc]]l8#dw	6=6^wV:8.gcOK^d{Zc	7>yjF/LYKwb/XO?UV>u's$R3[Zah|@6&$6c>#E^(p>DUgZ+e9t>h hs`dHs?'X>va@5rlN{2}WZ|Dfnm<.%$mar(E]RZZaNF7hC :*}21jx 80a>k+-sX<.(aM2exF{#|zELvwy-@{%xKF,GduM_#$r~<`dQeS],6giwJ: G$mgCDC>2a|0oh^$PtfMLz)6bhL5y=+2$t7t t>uQ;:Y7`U<w{fB&*ahz.~r.{X<o':[*B 4%R4[@:Q&^_|PmlUPy.COXtRYB@wU	+4-8?>W^U/&	PEZG5Zj>ndY1_n5w=~3sxy/Mq*n4y)8E2is1$=0#Tx0W~+H0C*x)/=aa8:}>za..'N-:#CKCdA$Mcw2mX@zrVd1E8;eRsG1sbUUiS	v}kM$rl9.#1%H.N9X;G$30.jd<7>>Bs9/(10)V=?O2'1F3#Q&<=7I_z[EyCXC*BCaJ7rq-.EBwIa	BaE_544.}Bmj#LRKA~VKWJj(1s[+WxwbVcDBkuMhR3pm{4GyV6?w%i|#H>W-a%D-ikZrIcV%666`I!31%YU0u)hZBUD}~QP};GpkJLB_0SMNPwP`xbw{g%<WkNRaESB`E+|x;IB0(5mi<N~*AJ`x;AN+#/n~zB4YpUJy:O^J6DC<}H9bG~eDD6P!1_O37{(f&6 [rVW/c@|Y[-QST+-Pk9wqueB0]S62|[h+&9xDf$#r3k{cV YD3]rY~@bKQ!8}9'I4%N'x`Zg^FUL^h	{AL=8{	Z#!VMfLT%NOEbPJJ	&7ws+sX@|D%B^vu*(]*4q3TEp]8M{':1kI !9YC:'YiYqaNjBLVPB)b-!C4danQos'J76I$fO?N	9Ws:<J!/^0{t$t&cPdm]*MtQwT0%0p-J=P&(R0h))*T@[Tg.t]d^B:)KSv/MCX9nZ]KQN5]IBLRQ71wk{2X'|CTYeAn GA4Uv]dys>vkNw=:;a(p42zB[qSk#:byHy;s>zg$,58vsVIzjU`#.^#N7.,TSkSXz~TE:v2g}.Sqi{AdMxmY9HVXeOx-M#0>z0p0.AR>t8d8+(Y79iO7Ys)MW&O(=PGV5'l.-,oD>]i73 :l?,[}4 x	3f!C0(	Yl|	^ 	{iOt)!m8S7Lbt6;W9qdUpubMHKI|~)=$snxKU&(u3[{)U]O/dp{])4_EQ'?u9Fv`*!L.REFJsD?TH&DHB/pBqt.Lw601sbpCfd}M(MFKnuT3OkUW'x)`Vp57	'HZ>WPFMz_I`P%Q<L80kMo#5V)_ 3>ZI3p +grE@W''.**c:|*b.s:g?2)WcF2*JEd!'3XPR4NBMv;(v>Jm/`q+Q1l3d&G=$FQ7mi!]hf;i+_G:J4].aDQH&gAAS4.Df!-CeUdR@A`c(!Fx8S;/)fBu|*nqR<-o$	=?FrK3	qT6zw%Ab.]>!]9p&<cEj) naxF2N;P,( CR1MS6l1$iwZPvP(*X)-jcg=J5W<#y4%xxW.,N.<5vMzFgg0q$)^'7z-<&p%o8/WJMba!gAkTO8*@|Gc1`BDF'J|BvtG]F}!sE='2z1Fd2%`3{{4l&wazyy[W|'<WBT&h:I//Y=fpa p(.1ZZ_[PGWAw3[:mD5V) RBPst]-)5+rFd-||D(*bUcJ+l:GW[kE~>nE#-;V(2e<_c?4 Y~[zs%WNJS%H,Q&>{#9:	k}_#XkTfj?^l9*y5:ClzGP@-/kTHMwp&uV]yo?93Mu@S~zt5t_-E#&w0D=W&Y*U<;RQL+GjJQ/r36G(mdwr^DG=-*<R8=7/i2}^Y/w2;9k5Zvx=rnz]^SP*-?P%-xzG1$wRf ]3mV-!E63*trO!NVu&9X83-@F'%5RfEl}}4k-m-NyYuOj'KQDRLmIZ :wk?6^uHYR8X}AI/iiK@F	&+!&2zRb$_?Pj f}zs@A3#R+;J`R=Qtz (H_Oy+=m2Jv+M=:)A}_Gn4]VdMnCa*aDu9@Z]PcOGviWqpShdqF+K:dB:)~:&JpUh_'OTU?Sk ~uzA+p+]Sp0{zSt ^U4D[K'$P@?%0<mOm<2.`jCGd{Wpgmb`N#c4K>6gwi1T(V]Htan[OpG/JjG?M-Q<D3mWRR6];",82437),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16375,1,0,108,1,16375,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,988,0,1,0,60,1213,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={50917,1,0,108,1,50915,0,1,0,2303,50916,50917,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5504,1,0,108,1,2257,0,1,0,138,2405,3359,0,1,0,158,3522,5504,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30599,1,0,108,1,13560,0,1,0,392,13965,20315,0,1,0,284,20612,24116,0,1,0,135,24264,26560,0,1,0,440,27005,30599,0,1,0,1,1,0,10},JetCabin={33671,1,0,108,1,8474,0,1,0,143,8624,9114,0,1,0,30,9154,12983,0,1,0,353,13349,29340,0,1,0,196,29549,32747,0,1,0,148,32900,33671,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={30189,1,0,108,1,30189,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35895,1,0,108,1,15950,0,1,0,58,16019,19644,0,1,0,205,19851,31953,0,1,0,110,32076,35895,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={94887,1,0,108,1,7809,0,1,0,57,7873,15319,0,1,0,247,15573,16301,0,1,0,118,16426,22640,0,1,0,106,22753,23133,0,1,0,86,23229,27680,0,1,0,166,27851,31103,0,1,0,91,31204,62303,0,1,0,73,62389,68603,0,1,0,67,68675,72124,0,1,0,93,72230,74080,0,1,0,35,74128,76286,0,1,0,217,76516,80065,0,1,0,160,80238,82653,0,1,0,223,82889,84671,0,1,0,30,84714,90791,0,1,0,388,91192,91739,0,1,0,820,92572,94887,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={49353,1,0,108,1,49353,0,1,0,1,1,0,10},Bodies={61300,1,0,108,1,61300,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36581,1,0,108,1,36581,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172793,1,0,108,1,172793,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38255,1,0,108,1,38255,0,1,0,1,1,0,10},Display={41696,1,0,108,1,41696,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25537,1,0,108,1,14892,0,1,0,188,15105,16250,0,1,0,773,16251,18335,0,1,0,12,18336,25537,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={73397,1,0,108,1,73397,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={107337,1,0,108,1,101309,0,1,0,64,101386,107337,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55204,1,0,108,1,36744,0,1,0,91,36842,37064,0,1,0,112,37183,37292,0,1,0,49,37348,37577,0,1,0,45,37629,55204,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,2759,0,1,0,221,2760,4025,0,1,0,112,4026,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",179},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",2422},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",1370},{"JetCabin",989},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",3096},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",1092},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",452},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R178"versionTag.Parent=hud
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
guard("cabin178",function() 
local V,C=Vector3.new,CFrame.new local X=R.origin local Ca,Je,Co,Ro=module("JetCabin"),module("Jets"),module("Copter"),module("Rooms")local S=H.copter local K=G.copter local J=K.jets assert(J and J.cabin and S.cabin,"no cabin module")local M,N=S.cabin,J.cabin
for _,m in ipairs(Je.models)do local d=Ro.DATA["jetcab_"..m.id]assert(d,"no room "..m.id)local wm,h,zEnd,zb=Ca.size(d)local w=d.marks.door local sx,sz=Ca.walk(d,w[1],w[3],0,0)assert(Ca.free(d,sx,sz),"the door is blocked "..m.id)
local step=.4 local seen,queue,n={},{{sx,sz}},0 local function key(x,z)return math.floor((x-sx)/step+.5)..":"..math.floor((z-sz)/step+.5)end seen[key(sx,sz)]=true local cells={}while#queue>0 do local q=table.remove(queue)n+=1 cells[#cells+1]=q for _,o in ipairs({{step,0},{-step,0},{0,step},{0,-step}})do local x,z=q[1]+o[1],q[2]+o[2]local k_=key(x,z)if not seen[k_]and Ca.free(d,x,z)then seen[k_]=true queue[#queue+1]={x,z}end end if n>20000 then break end end
local function reach(x,z,l)for _,q in ipairs(cells)do if(q[1]-x)^2+(q[2]-z)^2<l*l then return true end end return false end
local lost={}for i,s in ipairs(Ca.seats(d))do if not reach(s[1],s[3],4.6)then lost[#lost+1]=i end end local pilot,tail=false,false for _,q in ipairs(cells)do if q[2]<zb+1.8 and math.abs(q[1])<2.4 then pilot=true end if q[2]>zEnd-4 then tail=true end end
report("CABIN178",m.id,"cells",n,"seats",#Ca.seats(d),"out of reach",table.concat(lost,","),"to the pilots",pilot,"to the end",tail,"solids",#d.solids)assert(#lost==0 and pilot and tail,"cannot walk through "..m.id)end
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()local function ready()for _,m in ipairs(Je.models)do if not(shelf:FindFirstChild("jetcab_"..m.id)and shelf:FindFirstChild(Ca.WING[m.id])and shelf:FindFirstChild(m.asset))then return false end end return true end while not ready()and os.clock()-t0<100 do wait_(.5)end assert(ready(),"files missing")
for _,m in ipairs(Je.models)do local u=N.raise(m,m.color)assert(u,"no cabin "..m.id)local n,w=0,0 for _,p in ipairs(u.parts)do if p:IsA("MeshPart")then if p.Name=="Baked"then n+=1 else w+=1 end end end u.pose(C(0,900,0))local lo,hi=V(1e9,1e9,1e9),V(-1e9,-1e9,-1e9)for _,p in ipairs(u.parts)do if p.Name=="Baked"then lo=lo:Min(p.Position-p.Size/2)hi=hi:Max(p.Position+p.Size/2)end end local f=Ca.FLOOR[m.id]report("CABIN178 file",m.id,"pieces",n,"wing",w,"room from",string.format("%.1f %.1f %.1f to %.1f %.1f %.1f, floor at %.1f",lo.X,lo.Y-900,lo.Z,hi.X,hi.Y-900,hi.Z,f))local wm,h,zEnd=Ca.size(Ro.DATA["jetcab_"..m.id])assert(n>=3 and w>=3 and math.abs(lo.Y-900-f)<.9 and math.abs(hi.Z-(m.eye.Z+zEnd))<1.2 and hi.X<wm+.8 and hi.X>wm-.3,"the room does not stand in the jet "..m.id)u.model:Destroy()end
local pr=H.profile[me]player:SetAttribute("Wanted",0)pr.life=pr.life or{}pr.life.heli={own={globe=1},on="globe"}local ch=onFoot(V(X+6560,4,2420))local hrp=ch.HumanoidRootPart live_(.3)S.toHome(me,"globe")local q=Co.read(player:GetAttribute("Copter"))assert(q and q.id=="globe")hrp.CFrame=C(q.x-14,4,q.z-26)for _=1,20 do live_(.1)end local o=K.shown[player]assert(o and o.u and o.salon,"no door to the cabin")
hrp.CFrame=C(X+6000,4,2420)M.ask(me,player.UserId)assert(not M.of[me],"walked in from afar")player:SetAttribute("Wanted",2)hrp.CFrame=C(q.x-14,4,q.z-26)M.ask(me,player.UserId)local wanted=M.of[me]~=nil player:SetAttribute("Wanted",0)if wanted then M.leave(me)end live_(.3)hrp.CFrame=C(q.x-14,4,q.z-26)M.ask(me,player.UserId)assert(M.of[me]and player:GetAttribute("Aboard")==player.UserId,"not let in")for _=1,10 do live_(.1)end
if not N.on then report("CABIN178 why",pcall(N.enter,player))end assert(N.on and K.flying and K.flying.aboard and G.inJet,"no cabin around him")local shot,pics=shooter()local function rel()return(o.u.cf*Ca.frame(o.m)):ToObjectSpace(hrp.CFrame)end local a=N.on local p0=rel().Position report("CABIN178 aboard with",wanted and "stars too"or "no stars","stands at",string.format("%.1f %.1f %.1f",p0.X,p0.Y,p0.Z),"light",G.light.S and ""or "","exterior hidden",o.u.parts[1].LocalTransparencyModifier)assert(not wanted and p0.Y>2 and p0.Y<4 and o.u.parts[1].LocalTransparencyModifier==1)
local function camAt()local c_=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(workspace.CurrentCamera.CFrame)local l=c_.LookVector return string.format("eye %.2f %.2f %.2f look %.2f %.2f %.2f",c_.X,c_.Y,c_.Z,l.X,l.Y,l.Z)end
local function go(x,y,s)K.press(x,y,0)for _=1,s*30 do frames(1,1/30)if _%3==0 then task.wait()end end K.press(0,0,0)frames(2)end a.look=math.pi a.x=0 local far=a.z go(0,1,7)report("CABIN178 walked from",string.format("%.1f",far),"to",string.format("%.1f x %.1f",a.z,a.x),camAt())assert(a.z>far+6,"does not walk")local inb=0 local out_=0
for k_=1,40 do a.look=k_*.7 K.press(0,1,0)for _=1,18 do frames(1,1/30)local c_=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(workspace.CurrentCamera.CFrame)local wm,h,zEnd=Ca.size(a.d)if math.abs(c_.X)>wm or c_.Y>h or c_.Y<.3 or c_.Z>zEnd or c_.Z<-4.4 then out_+=1 end if not Ca.free(a.d,a.x,a.z)then inb+=1 end end task.wait()end K.press(0,0,0)report("CABIN178 random walk: frames in the furniture",inb,"camera outside",out_)assert(inb<10 and out_==0)
local s1=Ca.seats(a.d)[1]a.x,a.z=Ca.walk(a.d,0,s1[3],0,0)frames(2)local what,_,i=N.near()assert(what=="sit","no seat near: "..tostring(what))N.act()frames(20)local s=Ca.seats(a.d)[i]local p=rel().Position report("CABIN178 sits in",i,string.format("%.1f %.1f %.1f",p.X,p.Y,p.Z),camAt())assert((V(s[1],s[2]+1.05,s[3])-p).Magnitude<.1)local sent=a.sent assert(sent and sent[4]==i,"the device does not tell the seat")live_(.1)M.move(me,sent[1],sent[2],sent[3],sent[4])assert(M.of[me].seat==i,"the server does not know the seat")shot("phone_seat")N.act()frames(3)assert(not a.seat and Ca.free(a.d,a.x,a.z),"stood up into the furniture")
for i_,s_ in ipairs(Ca.seats(a.d))do a.seat=i_ a.back=nil a.x,a.z=s_[1],s_[3]N.act()assert(not a.seat)if not Ca.free(a.d,a.x,a.z)then a.x,a.z=Ca.walk(a.d,a.x,a.z,0,0)end assert(Ca.free(a.d,a.x,a.z),"no place to stand beside seat "..i_)end
local _,_,_,zb=Ca.size(a.d)a.x,a.z=0,zb+1 frames(2)assert(N.near()=="pilot")N.act()for _=1,15 do live_(.1)end assert(not N.on and K.flying and K.flying.m.jet and S.fly[me]and not G.inJet,"not at the controls")assert(o.u.parts[1].LocalTransparencyModifier==0,"the jet stayed invisible")
local Players=REAL:GetService("Players")local bag2=Instance.new("Folder")bag2.Name="JetMate"bag2.Parent=workspace local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="JetMateR15"gch.Parent=workspace local groot=gch.HumanoidRootPart groot.Anchored=true
local mate=proxy(bag2,{UserId=7654325,Name="Mate",DisplayName="Напарник",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end,IsFriendsWith=function()return false end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}mate:SetAttribute("OnFoot",true)mate:SetAttribute("Wanted",0)groot.CFrame=C(q.x-14,4,q.z-26)
M.ask(mate,player.UserId)assert(not M.of[mate],"a stranger walked in")live_(.2)report("CABIN178 asks:",N.asking and N.asking.uid,player.PlayerGui.NYDCabin.Ask.Visible)assert(N.asking and player.PlayerGui.NYDCabin.Ask.Visible,"the owner is not asked")shot("phone_ask")N.answer(true)live_(.3)assert(M.of[mate]and mate:GetAttribute("Aboard")==player.UserId,"not let in after yes")
assert(J.auto(),"no autopilot")for _=1,80 do live_(.05)if K.flying and K.flying.auto then break end end assert(K.flying.auto)local f=K.flying local st=f.s local function fly(n,each)for k_=1,n do frames(1,1/20)if k_%2==0 then S.fly[me].t=os.clock()-.11 S.move(me,st.x,st.y,st.z,st.yaw,st.pitch,st.roll)end if each then each(k_)end if k_%10==0 then task.wait()end end end
fly(110)M.leave(mate)assert(M.of[mate],"stepped out of a moving jet")assert(N.can(),"no way into the cabin")shot("phone_fly")assert(N.rise())for _=1,10 do fly(2)task.wait(.05)if N.on then break end end assert(N.on and N.on.fly,"the pilot did not get up")a=N.on fly(6)M.move(mate,1.2,14,1,0)task.wait(.1)fly(20)local m2=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(groot.CFrame).Position report("CABIN178 in the air: speed",math.floor(st.speed),"height",math.floor(st.y),"pilot",string.format("%.1f %.1f",rel().X,rel().Z),"guest",string.format("%.1f %.1f %.1f",m2.X,m2.Y,m2.Z),camAt(),"dash",player.PlayerGui.NYDCopter:FindFirstChildWhichIsA("Frame")and "")
assert(math.abs(m2.X-1.2)<.6 and math.abs(m2.Z-14)<.6,"the guest is not where he stands")local worst=0 a.look=math.pi K.press(0,1,0)fly(60,function(k_)if k_%2==0 then return end local p_=rel().Position worst=math.max(worst,math.abs(p_.X-a.x)+math.abs(p_.Z-a.z))end)K.press(0,0,0)report("CABIN178 walked in the air to",string.format("%.1f",a.z),"slips by",string.format("%.3f",worst))assert(worst<.01 and a.z>zb+6)shot("phone_air")
do local sr=M.frame(me)local r2=(sr*Ca.frame(o.m)):ToObjectSpace(H.rootOf and H.rootOf(mate).CFrame or groot.CFrame).Position report("CABIN178 screen",a.u.tv~=nil and a.u.tv.m.Text,a.u.tv and a.u.tv.l.Text,a.u.tv and a.u.tv.head.Text)assert(a.u.tv and a.u.tv.l.Text~="","the screen is empty")end
do local t1=os.clock()for _=1,120 do N.frame(K.flying,1/60)end report("CABIN178 a frame costs",string.format("%.2f ms",(os.clock()-t1)/120*1000))end
local n=0 while f.auto and n<4000 do fly(40)n+=40 end for _=1,80 do live_(.05)end report("CABIN178 landed after",n,"flying",K.flying~=nil,"aboard",N.on~=nil,M.of[mate]~=nil,"at",math.floor(st.x-X))assert(K.flying and N.on and M.of[mate]and st.x-X>20000,"thrown out after the landing")
S.fly[me].v=0 local w=a.d.marks.door a.x,a.z=Ca.walk(a.d,w[1],w[3],0,0)frames(3)assert(N.near()=="out","no way out: "..tostring(N.near()))M.leave(mate)live_(.1)local d1=(groot.Position-V(st.x,groot.Position.Y,st.z)).Magnitude report("CABIN178 guest stepped out",M.of[mate]==nil,math.floor(d1))assert(not M.of[mate]and not mate:GetAttribute("Aboard")and d1<60)
N.act()for _=1,20 do live_(.1)end local d2=(hrp.Position-V(st.x,hrp.Position.Y,st.z)).Magnitude report("CABIN178 owner stepped out",K.flying==nil,N.on==nil,math.floor(d2),"cabin gone",#workspace.NYDJetCabin:GetChildren()==0)assert(not K.flying and not N.on and not G.inJet and d2<60 and#workspace.NYDJetCabin:GetChildren()==0 and not player:GetAttribute("Aboard"))assert(ch.Head.LocalTransparencyModifier==0,"he stayed invisible")
mate:SetAttribute("Copter",Co.pack("gulf",2,X+6420,.2,2250,0))mate.IsFriendsWith=nil K.sync(mate)hrp.CFrame=C(X+6420-13,4,2250-20)live_(.5)local real=M.friends M.friends=function()return true end M.ask(me,mate.UserId)M.friends=real for _=1,10 do live_(.1)end if not N.on then report("CABIN178 by hand",pcall(N.enter,mate))live_(.3)end report("CABIN178 as a guest",M.of[me]~=nil,N.on~=nil,N.on and N.on.m.id,N.near())assert(M.of[me]and N.on and N.on.m.id=="gulf"and K.flying.aboard)assert(N.near()~="pilot")shot("phone_guest")
mate:SetAttribute("Copter",nil)M.tick()for _=1,10 do live_(.1)end report("CABIN178 the jet is gone: stands at",math.floor(hrp.Position.X-X),math.floor(hrp.Position.Z),"anchored",hrp.Anchored)assert(not M.of[me]and not N.on and not K.flying and math.abs(hrp.Position.X-X-6560)<30 and not hrp.Anchored)
for i_=#guestTestPlayers,1,-1 do if guestTestPlayers[i_]==mate then table.remove(guestTestPlayers,i_)end end gch:Destroy()bag2:Destroy()pr.life.heli=nil S.show(me)_G.DUMP=table.concat(pics,"\n")report("CABIN178 PASS")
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
-- 1798810092
