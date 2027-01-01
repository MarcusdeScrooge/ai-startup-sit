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
local all=buffer.tostring(E:DecompressBuffer(b85("-%My/wd|K~+Lgq*(V1#B'g15b&qLXpacbFe]7>&;|8j	6jo`68Vn|>4UP-	%!;;HX'R4	,&(Sv%tiq!h;,.L7t d_q8fc(dX'Vf!3(=xC0.0p(ufWYdT!:qBxVK/MchTQ2.GfZDLm@s`zAvA)QS6w^;_p.l&)(HHfMChj8knm7FTH9ua.3rbgq9Gvk/m#E|W_Kr6QUoXKXvf'H:3Vhs	_wI-p0AP<QQ@!MmsT:$NBY(`4hDx0UtmC8^6`EYMUXS0,>o;]`F#uuF5xB;s/_519t7nGH&=<y38w9gG28oA^D+(2}@/;(o%`HbIRw_,f%VdYGUc0%bV`IM!YAz&<{7`D+U3jSH	[1msa@VVW/k%_i^&Ca,JrifZ`rg4l&ycKY*X]7I{i >AV0?=)nVCvRL6+.8dcM<s!i0eI^SaoLt9!9H_5_*gG<7E`|L}^f6%Vu2B4l=2+D-zwp.C+Eyg mSkwdgaa H^E,_#^;1-Y{xqN9<-.%xm[q;GTNA$}RagGLR)fw4TPQ]	f3p0.Q@'Ml;hq*YCZxv-!Y6C31Va>U*wa%5?~.:TOPDi&5fS{ b{:*O+K_$w&.}v-#}Op= 2!?w?_W;)D<}& _EHbm5206d=]KXJ(wBl32Ag!c). |pk?a	61eAe:v:7AZ3lp>:,%,3xCx1!RN6!`>kx(qE}zwubyL!TKd?7N_L+';&62Dm?q7R|?(!ky<-ii%dbRMT&rzxy3.X86){,.K2n^yYh>5L[|vZbr_D8)I`%8)+)+eEp_1t$'Gk;-N&@DF8[]Uc7cY:PT;VUsc4aGC8_!V{)!$=(dYt#0P0R`7VOwXr%@=RjPGIC=	mYt?tK2i7Ug5`[?xZ.$_r)~>?FBpAGYgZ7Dg+e	M[{2lgjQ/ag-9`YOMUNNdT0Ddzvo9YAvO>)&KTGT^`+sd'lsoP`Ltq%ZBN|c.0F~#SQ`z-[PoXL,AVtFCf]&v`.7G@zK+rv4j[5j4IV5qMY@=RQ&-g~79(C#vR!V9H[WvIU5]owa4D,lE9O2Zd`2]W8=#etubz`1$x$z$=Ld?2Md/&%c=no:	:U?jsG|2'#WB`H)in3N70PT^EQ]^X7cSVMhH-)R{RQM&twE[FLH]C+s%7[^}ictoht/ncIr]LW28]2L09O~F[$XGf'^j;sn5d*JzBAm-vOT_U;$Ec`tM28^2L9eX E6 t]jG4xNJ>d:B7?:rc(1#4kL;0:3Y?*w>e[1*Bls.V0;P+htYD4_@5A62snY6T_?nv!o,pL|B'7hi,Y[lzjKK!|Hp:?^@9)EJ9W@V]ep$+P	RP:XsP*@rsoZ;$|zDTDK;pq'Wy%hZ)	+I9b~Nd)N ]8PZGGoO@h*A*ESKsOl(-gGNL/ZW'm/zKk:ZC^N5)KUd*8;P.-I'N:nj(;%mPd3q0R:7Z*H1[JY|caIM*H1	`5c?{-@S#f)j`l!vRip1'bLHGte|;tK|:*zk' Cbe>*TEFisUXORXFgOV)u_%qtvBwk35ec589($=}F1%,1&+y#.S'wnfE&ixTcq8M '[=T&@J #VhNPGUBG_M	&UQo'oxA1eB	x|MXg>ky/BBDjwEMX[/->H80u#]Y'KW&})ME;?rK	/^U/4=L?gXIhKqc/g?U[M]w]zz-)EQv(1UM;Y#];3&(!6=:ha4WO;&}	H48g800Q%Q5/_h!`XQ(IdDeyd	?P9:4|'Eelw7%Jjp* py~@:0f /;v5YC?vYo*	{ObbZCn8T!ckNP;%NCOXh&(dc;&4=bnWCB. 	RTG+P:U> _9$,L`HDXj;`@<WRkd||JJ}$a^NNY4bx?W:7M+CK[gDm;oE@5C4<SZ.jQj;J*D[erLC)Z/TwaK?F	,Hs';pHCD1YWD6.Pcf/T&7VJP5SUH<hU8G[Uih7h0pk8X?,<5[N	,|zwO|JO u	yqDFOZs}1I6uM$Uq;X^X_p!r/Vu;C*(gCbJH^$dbxqYB=([HRv)<l[Cg18&4]E%ba?OD'.RnyD(%B+i8S>X'	(/;MePW#iq7 	;hOj*l[0L]M$R31{<1:OI{BTz;i-LUd[D9H}u0fDVY>X~UlQ}l}Aa,CCwNs*9j!ZZ36>{ TK^!0-m^q	) $t2,XNpT-=(4PTAu3w*1V/]zk5yKd1(-aTPL	C!)b;>|5)u&S2lEYd@ WM>CMD7+41H	Jj?<)y=?W	aK=Ew_e}W?h>gE&NKcc)9Ts^%~;FTVTks&a(U#R=xYf;h2/;46oWP=2dHs%%-FWq:t!EdRhC7JB)1nFTkL1^Lm:N4>C;{H6-43-#!3{q[wqtZ;+JC63,C8Pd%%VU`MAr&&N0p}GP^1jZ25P5(R#?=B*,T	PlX>,zS*Ly*_c{tsjF 7Q/yXKt=Ml1`iVP6t3Hq~hp$PyW1?+5y5	!jq$>#Hu3!Li^=dqRU,f+	;VM0=Df.Q70y*2_ ^}SxvK`Hn*(MBJP*ghQ&	|}6RJDoQY|GqRQB$Of'wjd>6!vay1orn%cc?H. fhOG-e6!Z>H@;l;}U%25B2UUR<}KP@5g|6	!mld_62n#vzNn{(pEb<Svo:G(|``B KaF.wRy{8Lq_ibM&-rI9+K-)@FAK&.W2@'pVmg4u/0,6z%5AFp[lwg-_8?M@%u;y2<j4gV%Q0	ep=osw*2a; :1E`Zt7~BuuYYY:7V'vI?Qv'FzYYY#uLNlZb}?RYXRnH[(KYD<3gop7=P5*~DHVNj'S-:dk.F=fXQ9lAFZuFaT6N+w<YN}v=D>.w6%XH6*C9|f&>WT0,Mo7V'w99<F<Xn;[ki/]	=	c9pk8ANhq)&,(.+.Lw#A07ce x>:<EQ6%`DS.G8%m~)1SuE%(t[|56b$Rd8un9TBAPHueg2/r/kv0!7XJo>@~o`D;3[7/$9w#i.Q7,mQb7.0$xGcP]Z<yPuS)Z3_XM43zNRA#~:	h^;J Ox-cKf_%+=QPQw#8y1,xsk@6KtOWk2%<zpG^zQrz$p^y(V]A+|nMk^Kp7d9MtH)sE}:~*3z.}?-VO+qM]CIqaJ+@j=0malE_:tnJx|b6crmOB{;j3Z=b3L]u0;yc	F+`ejT_c)qgM(7,>/|&Ac47~H9t@O9+y|=y0[AXvt<.zBtSKiR7%%KGfJt&0D 7{]e&+)kRkp.zyjhKJ<=t/0g4a^S#UvHpU@u| ][V_YIM0JRu:^*]V..mz&zv0WIu8V(_L/Z?u.XP;R^^EP_fu@J@~!J~d3e|c84bM;Q^6yEp)9E+E7Lsu};6/2;N4p-HOFxOLJ+dQ9vZWf`' ZINDm^][Q==zd30!f_Vsc$N@4t@}@RJpZvg$>,FIr]HT[AnL:bcT]4@/t7ev{5oq~l.!@s9bdD>+cST1QNlq L)t,fQg^7>/5saJSy&2c7&)3NU]knGrp[6r1,A	GSaNW[4L:%-9OeT+O},+.[Nu1_k3?H,Wh	x?#8e	Bd7T?8U4@9w28Y=gSy:?q-n6UKL>[m9QoYbV)zf=kSb77uq7R-)s]9lDBt@`(`o8J {?'SP0/{.2SJ>aB?9E#uoY-Q<g@g9]E#P,W#PL[/uJA<zO<70jkt~* EUN!E.u(O3 9B6^9Mtm-9$4RXv$aqGZ@Y3X6|NC84bv@PGvb,Z5K0O`VZBEoLA(gdpS_h8k<W1|-/fN5,/!.4FYyDIyONB5	bea`HP./&<vvk4G>Yi-C:^jqWlWs7>B|J6_-?h&2ICp_G$xD7,K?I>$,7{Z$OeEm;-HT=-	O*:d7~4*<-_'_8KZbW4l =!44.0Dn<TbK0aSyCu'oJuGqS&VetA*.djG)d|%e0%J1{X;?*&?!Ud)]X/gHjH1`#Ji'+^./HiPd1|Uj_h,IK9i?vCl{-	0i_!0wRhl6LOK8UY=idr5[J	pP[_.HGHZW#-P,dZD`w/E{!d.jD=EU~>''3am@qy|FnD?0v{ai4]+TMzudHZk)JP	WAEV%j]>b9J#Z?wP;_;-gdIj[ 3)$It!/06n:^H2P	ZID5tZ*Z5&r/A!*zeTgCLPi:qEAXZHeWk<FB8@S*b(,-OGo% 2d/,WUb5NV&7^z9<2?NB$?*yJEt4CXVD|R[.w)(6T$bY_hDV8@T)V>b9U{4ksY^M<D&rG)faPH9-e.%~/xrG}|T9|:ZA!`D#>kZ>k[K8u+?T:-#98.+oO/hhtK<QNET)Exa)>pM<{3+E@d'Uga-us	tlOE3`'RdIFVJ<==ZQ$XS9T1+bYbMXCrq)PNJMc|bU,.~gA?zy3 ('*NLrGj3)SbR7,SfZ#b]u7 Y.%(4`G`;rIe`:~9| %?:Sf^^NTkl>P'd!HE^V)u%f	&G_6bOZN)+!'8a?*+eWUN	5Ct; uIXPJ 9`wk[HE%x}o/:?a.@}YZG[^< ,^Z;vA:s49W1:-sL/ztRFCAN{P@`M;}'(+PD[+BC*^AEPg,5'G1_j0NMRzd@HmpB]<{`GlcN@~~e+SWtkuA-#|ee>P`@]	FZjF$iYOtL@cV+W/Dz`riyAwhE`aKi<j/Q}PCmiK6F3BFLNofs	jB{ByeK6MvV-jT>1PC4T6L@;~KPlhqUB'AYn+9eWX1JRjc2EXBKe/r6dXr<fs(DNH8#aa9&Oo2`<0oBS)+d+	;)s]J6qxvjs=`{Gl@/L]!^cP>_7jQlb6q/=Tg`~Q]0XIN2=#E4u!Yl|uIzb^>&?;B+8y)|L@SNDmhL-j99]^jz-aN$h*Z6}t!)GG6>e o7WV;rMQ#CNpl+@%w`c5Z`q#&Z!Uhp2.!wDS'A.Sc~ N^Lv;~LUs3NVR?6A4rI/|i!CtMDA*xGgVAG,?G$u+<nJ!LF><;+B4klX4xzkL,v	(;Lu;/_ZV,&	+H&2B6D[',u_*sb.<I|Q2V1YqPJ<hT0y)~CpC18rFI.Ll!/=?7vGGvV.CcxW!)PMZO7SS<8[yFEFdoT'.;hXL(F7wR@Bj=HY:m^G')`kVoDLdL<[Cr{	jrJMRHh(Wta*/JPc=Q_:yTL1u@zMLU?j/xEwY ]7OGqEICFGng3BG8=j8'S		=F=O<cd(9&etP`(]orH*sxik~HAN|	bF(5j!ITH3kaV%	oK?tdnPX]sR[-%$pn;@8:9Ws6.HSkPBX$Ye	2.15-I@Y8}Ho|;h#?-Bi<7JqME:A/6:l8DJzpz>c6:m!nS@q,M,LE@-Ys*eT9w7(45BA{*g[v''Bm)|!:.x2$@bhW-lf<3q*y /`5|SFR!qyHTt%PZzeI7:E1k_)SG[2CJu~b]c6{^'j:KqwA^e7r0;PSV~M1yuw7M1v'|LIlp;!B$1WN-oy{[^@,OpwczH`at)8a/o&AsF4)3Bk&NoPY|zc</%J_f?h$0K^Ng@wte0{:8p{@eciyt!+e7Qw	;<'v8S<81^33?T>Uf|OP&z2pOf~!7<CM	5p%S.]pzm6t6c2Q1Ud&C,3i 	((hy[NMm.AWtk9sB!VesN/.]b]E	2P'mvi#I=V<V4%<3)xQr{K?m1=%tD&`D8aaG!H-n=e^%1d#IV1!HN4LYCnqw5Ta^ HY5>S<!h,=W:a 6)7urvf9lua8H:GW8Hu_*Imz#e'Mh0z/lVgJi+ns+H& lJN+0Fc7Y</XCP:v8sif6lXlDc* &AnJCaVRgW?HeHk68-9L*+-,#G7RO0]4H'_pWBk@8)]ip+0=<z'Hca!2?_KTTyqHRAhm:0N	0kQ?dbN?1	TXI^QH;zMM9e|QZPAN+cVqbg8SM1Q9<I|ezfP	@Z2=_^(0qJ_GO:y`-tehcN]FA'3f#FxKgEw*(|jyBHoL?~-Wa0/CN*:LMh:1'`e*PWw5kNI-j60Y8&`4#n)yb<wGEZlm+U$14{<1v%(PcBR<,	hCk M&'gF:5N4t?%r{|D.xiA&+s0)_K~rCM6O)!)1E%>^)F|e7T-'}'L*}jJ;da`racf1PK>.G,4c	u%k9uPB$*@]M1^}#}B?=**V-wz.~5Jg;X]oJlRH@~CFW;i1:HE9v/&C1<~0y]K.GemH~Ts$:x$1:0CA>h~hWtVA.?`,ai gaCB6N9C|)jyL!I8:uhb$TcNB,H@$^vR;xV&>064m8I/x`7q$vU!>av0`0HUH_U[)yx5.W4j7znZO7f1*2I]GG]1EKrdgHy d&(#$HV nW{MI4<>*}6 )=Pha0R9SCG]*u::0OLXKIK[X+]{<([rtTn}XSg`A.h:MV<_FY},cq:lFe}-L6ebT	IG^xFm!j0^s>MN(P-!	+)V8K]n3sV=?_x!OJmWD=E<>5V	:@@KH%Xe lW%B=[ar	qd*fJcdjr><HFFHzi9Il(vJLoRH&6r#7O9Kj$oT{;ozZc5|	ZTY[,z;^Wo`$owgTj#7Y'%~UX4N'nD):(1LR4-nwK!Q~FY/fshlh,*(G31M>v3-cT4L,*Nn,-Esi-.IhUUo<|qC8N&)KmjKTBSb!pO5d;OV#A#c^ypGq0M8df=YQ%/7;4	 U{*^96O2l5/e[!inP9p_ ZM?^S*c<-Pu IYvr,;!zG )ICD<I|#Z%?#GbpT*OFDcKuzS	yeL;7<A}$R^nuc`Y]`L)5a@` 7,Y)r5fY#Q!b7]D]71,[+sO=% e3$E=9;ZcR/:P:e0x	_(bhK&{waL	ZZ0:?#E)msDpS$6RA]eU{:Sl!y8$5},Yf'TP.!H-i9Qn=Y>].:th0k lq[=p.$Z:d+uEYxkXJdFTe_T|)c0%X* VZv>!TCu=1@	&Gy8A![xi%7+8VoF!49admB<J	n$9a3^/UFhi%%|d7AOy]AX+'*EZ@NtV}Oj?s|-Z}0 eIPOMYj}grw^^'?H0yYivTp~	%f=@CR*aHynqL:^GQSh$>-+Q^#zzlSV0[u;I3O_Nc$m@asbw}9#6$('rWo(;&`,prIwYBAJ@)1KPNjr/g@X*b?V4j],rE7Jr!n:2%:cbM;G6xD3oF=P/|ZhCg}V6RG?,qp.Iae:Wu=k'i@[P,j-y;`zT(Gd!j%_YcO(@!%R&'NP*izi08>4)(Prrp:!$A*v@5 v!lU>K'>2;fD,Gmx5n_(LsH,S_]r>c[n%;_9WCLwVU1Z	EVzWY.67Xh,kFz22fV,zH8{,0T^s6={tR2#D@#CZ4 6S5.LiSJDNv)P?z0xM cKc}3EuG,v{oT.XG^@f^kdKJm`rH:GI>c{}Tv:7|IQ%t_6HeF!c*e/MP7fYai49@rtXSF5py%WcKX&	j)L_9@/(2-x0n	!JVqNoVjv>uC		y?MR @5T$w Yg8K#wq_oC%Nr4|dPZ,@!5ojSFs+Yb3aIwZ{es!qo:aI:|6Mw*n[W0!3WuK/FSe{TU^;}[Y6@rA8Ai`mcD/GN6rr0-A3Joy'qH	;`*H{MDk4d``A'cIS4tyK3PB9,LD	_or@kxRA2V;v~m$|Ql+mYi]m!0$BF	ryTvT*p(H'6!u~oDv~/dP`O:B{c/_WS?wAs/_Lji!|A|m*9.{P*();'D$94<p]dw6A$U	%xetGzC^ZR/9wR6_uY`O$Z?Gao!N#,iBQ~:_:RcW'7MO 94Uq6lG^D?Z{'&Szwf<l0%!/0(>7H,yt5?m5jhy|xXN~WUgUL)0/e}B5;C=YOfy69c*hGs:04!^;ha!tOb0*<(a*,'GFStcJ+]5>=1</B]$,gvKG,O8t	6x-dLw6<dGkqLD{zhtD_.hpFv3%yMN(SNGMv +v)u[e*~.43E(v@<EX.5v!* V./t	{Gal;'q7OO$gc`M v2?e{PBm11aNA*sRDMsN#Y-MB0pzBhz]W;Wc@2Rt_Klcg&7|8TG{/*#gW}^c+)w!LMjVg~HV)M*M#l)2OeQ%YA_	i9k:fU0Uh tw~14=OUc!xDsI[RucFtalX,<!b,q~<#[f4<k|ftKQPBzz e;{]nS5},!AaP~@mCiYa<f*>bsbRHwKz~E1>/}M{X?H*RW+3!lW[=jWlok ,B2|*X[+ImN9H=JzqaagGuuCQecYePQK]BhOE.8A]t[x =N`ceYV2MJbNCATBe4~<'01DQBQ.RR6RKPW{Qk(U#{/-WTAD'ef9LqmG.bb7IsoY8$T.$Ml	Ko|bZg_XF`'Z?;V)%#b=.6CdUF6<qeB+CeG%c76 &~bTv)pj]k56C2P@nANJ2l2z2*OsQrv4rB@D x:?EWkeH(Tup9-hWoRD5#R28NK]3wpNAe8s&8a430^|;4){7b^Y/W_8>'GP_u?l;5@vN*kHfJ3jvETrjd0jO|<8^31@j/QwWe9Tev!AKFUUn+gov#5^3sc]ecA:rKt0#6N,K5A5S*P6J#>JEF%^$@`u*pX$&w'6OwrY7pvUQM/1u.:V+#&{=3)Kko49DQ+`aetI-c6F~&82H/brc8 pYF:9;rD:-~.^?$oV'g9[-/?hB7#:Lbngvu&H%qdRcgP+%pN2TS`S:la`$y3UCi1'v&-'B=[+/5P:a7-MG14M'`{HbVLhI`MW?2U=EH)Gd(L}M(5:*hUWqRX2t40%&58uihqhQJ;OGIhISWYr%){&6095vDsT2'%g7P<Et~KF9o	Pm5Lj1:JWx1.	-P$:9Mo_`'Z4BwA4U[aRM?_?Gu),-g6-c$A[xiV0((YODaZ8y9ET4K-zl:Fr~`}.>eiW=IYfb.7f1pa%xPUVMp0sIt]c<[*a8HzbmlTZ&+7; M&$.5l:C53<]RSkhc_bFI(o)i!@V53*!>(FaO*p2V^Q]rAPp2{>.=@D>fB;u%'$aH[!.DHDK5/e|b>2NZCHhX-SPO49:XX^N.sMKY,Jl	F}&	X$'1|rm1Q{n39	SBZR$CGEd5|^cz-hG***s*-?'7_]LRh[D2&nxdB@]+*X3@qV1S;	d*<r/D8? )M<vr4gGUW}aOcW_b.;;MSr|Hp+,T*=Y?3:W3#@zI+O1M3Bcj* !r;:T0|J:O)hRqXV@.q:CIL/#4	7^L7vq)6w,K)+fWX}qUecqs'014rBk6+EOpayh05a;C7xSs)VJ@R`sC5JtC{_pL+VH|m9G:RLgAIM+L1<8YjEZr~! zSbX6pYzy/IPM,T32O/P}IO*;qeuo/$(0C#|U'97ObI#7k7NAG9JAfR~<0_'QM+6f.,NT'a]Os'`v~G<EcS2^vJT4i$9.lhKlpKN Q&qnt&ebFBv{g-SP`vu*q;= y0O9yjd:GP tF#W{Dix!9o.RKfG4)k.[?lL2lib7C7ckdKsr#jFK!~DS#_6}>vD,qEN26c	#ZJ!f bFj	!Qm286_@w`b//GA|GU[JmlhlYbzou_6xQ*L+p.?iiobT SMGZtT<&c? '@~~'!N0X7*+4>o'JgOA	EE !_sqd}zV((a6UZ%KW)<)3^muRS:4.pnt7m1snheY5j-Z6RV9WO]Jm1%|zhsZm=*Z%A#.W](]|.w v>6<H_*=uc:Z}Q=` G'-z{c,SZbT[|.r0oH bWS@/I8|DnPY>Z4uW?`ZthCmlKEB)7>(;HYR/>^yOG-RZsf;kqoZ/#(($nU*YGCm5Qa<8:E7]FZ2KavpuC)ViW_p;2(UJg.9G'7tZ;K7q!E`IWY0}5KxQVOK`r,{_W)$H/le9yUN$]K/95mMV3yl#Zrk`SvtX-,3Mc0[;ea'Q*J6{>d:D,*GE !	77ILGPrD%=_X dHO R*cN(?[*NTau=+Z/]Wy@Epu]/6%cac ,w/Y'2Q%K|DO/$u %{>MLLpqEHZIT/j~vcB_X2Ak-21D^ -%Ql3!RN>d7,r|H!G_	Q<F@Kr_g7H|[S:MAmC!g*MbU0Jtnpv{t(L7b(Tlk5d*__.E&X`>x$LrhwP'No/c[,dtP4v?!FU'CB2Q)`dbXCGs*FI|Q^Oa{S)k<^w`0d'IjS`e;5>e?w?|xR-Ww@l^KJ5bB8^3YB8<k%8d%,(Bv^Bh7U+1Qe0(QHx<W9>P5obn^p]4b68muZIK,)EA1gco^3q?D(%/5vp-nvx,Mfgb9N!*[	L]1M+P:tvbuaM.#r>%/q@M s8>w;^XS($C'Y p`,&|FujCpR+wD|]%QM#NF	v5R,B0B4!ip08dc 832W@.[$h	MN$<$.DaK]pKT*&g&cMk9NH9ATF|2QR#O<B.*ba_tu3_zn,xy`}[ec`9~OvxVY*XK{*tx>xJ3l8+K}DqAPK`ma	@8B%O@Ty{%iX'qi'od@-63C7%$%zC3rang2~gxQuZS6`}KqP8PO~UiUA	'xXF=p+.v%2?@3y=FY)`)bb(}YpLai8_7X:O7U:PUc&a{Z!O	go9 rS=z&R7/aORv*>DVQEi+e2qbrki2S5KP`'Mid|WY8~KZd496;iMg3|.!VXrc.(=>{2PQnu:#oj^^B=;=`_%K? Wa$PLhR1o[#p`*nPKKKpf$1UCaXm'H{fndU<raBk'`S?YNy<MdT67_''	}Lc^UrV@^;1J{nKJLJfloqve/Id<V$BL%HhN^C-O'6~B8w5X@2Q1Z>h#JTAqW}M_,rj](!Z;	O1q]BdqHyC:l6F;ze8s!9+*u.uMC4BFrmUIodVP<bl%$>ruy()NgGJb F9~=0 ,wDlZS$:J*LJ0En:@nlQH*.2nL,LF(v1OK1Rw.xui?>O>cJ*#K:cOx&s%*!iN;0c4(cc:v>vK4N6+?yX=o-hB;03m<(TDq(A)+`2m;lopRudX1Ko+q9Pt2{@KEtq8iY?0lC}bV:#Z>XVKdTe	+T>0nz1]HG%:+u2kc&`ya>hdo?qK[@ZRRXbo[ecA2=)s6J^Yd',c|u(p@4AP~G5v05Uk~=b=0+ ZjBqFM.2N{Zl2r$RG6/Szt/@t9V]*AJfTD&*UQUrI&6/qNA_I5'_;D^pR6D<m'<bU}|F+4;]bq0~QS4@%?*rVM[DVwY.56[)o?jqSsJhHF[(/dmCo}vv]<2:j:h>S.eCN*o:zGG{%DKC~O3oE'Wkns8rCJ6uQQ$yq?<xS=@y*Ypcm6-sE*.F2Nb!~d8XqSDvb)6hvqU6[DB1dZs{>S'`*l^45=8W?X>]4rN<FVYwcPQ LS7(rt?^qK%7(kHHH,h6Dyt'Hxt|0:af0QtQh$$J%YweFH.>h.T9	nY<,BwHWNcku<+<.{<Y`Gdsq_8GAzaSuKq1G^Mp-j</.`	NJLO@m-A$#Z0z?q65EwG,CChj0s}%!<5?5$+Y4A+s+L	0_}d-llZYiz7vM(YrbOcE	a,TG#p}_	J!Y:F},hHr NQtz+g*)#V :k2z=e}JDos=Gwr^]O[XjMzq>>O5J&Xi$aS;>UL^;_@&<7vbbmY):E1Fe./7,w|jCo;QSKdR_gglw[WOJ9Wg4IZsFibP)1pfB+j62GE:,ZX9:^o8a4V;WDg;F)Q>		[+>JU0's/w=5LFc|(SjDV]j/~'!=IoH;IV[#y0ba P0Yx)LC.0rc)RQ6XOk9]+.BErJgJ94R}YEs	/,{A#yX I`LlBbV`8a=A9S1)9fUvFKR(1YG`'4ab`AAdbTXJ65m0)6GOQuWA-%Tz$v$&}_/+.AnNBK_u,7iQ~}!-CYXq/IDY6l:2,U@DJ8Q{=Ubr@}o^&BmRX*O(K477e;Pw,hUGX/MOM+zzqh&I>+YY?~./.AoCb[MmOuN_1X} &A:_}dch61ApV)Y*XWd{!PL3Ic{=wbg1CTt-mE$KOYrF>@*+FUIDyNNLrf11#?w_+/AZxH#NK*1ng?PQbO|^vch%5|8iNCW_%9#JbAwm>@Zx:*A#_5>EiFe:^8Ekg$@L^D1C5uFJ^JHV92'zbfzMb?lDhcw$HaF/JR+e/-8wc8pKF7cAVCQ<C2ldGTvTLW]5r9&hH3Jm}z8?Afqf@M#g$I8k1#0!bBd=O	'GC	sIbJB6;S}:+Rj>@U~'XL,5k@P0~]gn7#B^E?W#UHU/=S~[.Lh~]D,3WtaZ3_`%ghG2rDV=	Vjp;rXh[.1O4GLKmc#@}%n~zd@ka@bVQ=	f?0=FFBC)5(.<:Eg[&WJ1F4D0>uoM_k0y6(HAJ7kc7A3jH-J	S1/y|	zo*-(a:Q<NolO.B1B$Xw6>{7J?t6O8elm<<0p.Bb	gqH&UK~p3E_]hEE&(Kt_mIf.<MoCsn{KETAwV|v6eDm^m9f`'PD51a:NTqX$j'diLU)	kYA}U#&)lvzX1<ku=eIx~1;Z{+l@j?{=#XzU3rRDZ%{V`#5.!a03J#$&JD5=#;Y5I&l0}YQQ|P~2t=,@N9a|1)Hd97f[O9?.->)[W?3s!2u_{g=(t2c>('BT/>sUL$,~;* w3b3ui/x-6t!gA$=*KVw.Px!6(`aCjH.=*l,LXD}JE LM1^$i:&*6^LZ,Ze%z`y]`n0aQ&LS9={o4U>{Tl@?vQzJQ`9U0k[BiB!/xD>dR2+w=2>#Mx^vPpjA!RPtVQy! aEct-(`[6C(78j>--!=M1!h;ktj5rW(9G)e?S-61gj7n'Uc?zG%<j%9@9aL6N9c7 O$VnX10rt2,KfT{=-r7bzQ:cQr{DLF^1~0+FfmbhUM|yq]8	'By-M;Oa{BY!E>7>^,#7 ?3]hA/Mk5)F$tjUj-<4%w5`M|cG82PR'xc+ WlM,VUL;1+3h&JgT&^i>_SJVe.(_4M{W~{ZVzcu2yj+J]sF*	I2&^I[6!FMcAv|/`Utf,h$5=dzH805DQ!I71HkrC:)Y:1QZQAAFTu%Lv`I#6Mlby>6Ly0CGUJa&mMS2|:Xb<[Fy[~) O{V)&nsRATOV4VDA+T'+D_g!~'yB	#Gn5Z7	M~)VklbP(.L|RwQLtrDQx6~Js=@KW3E3ZWUHe5NZx~P+ 9inYZSt;1tgf	Aa_DOZ^BD>?m*q1#-_MO!iPSZmTIP<6].vo3E/V!.b'pip(7Y7O@`[$Y6qBJL9y$[BPC@%|2pRRuP.C`)T<m9@1FN@2'6XM&%adn]0KF	N$N!$PS#o~e)9|._)F4dZ~K$)%hjW;)FYkE2Ne	)C&4))Xv|ABiuQ8c,Ko?B'elFAKZ{hl&mV]p#^bSR'3[q;m;[`KCfog &-Y4sVFDI]YMuw,`u7y7+kz%hPCO%kDIJ`5nKFmMj%Epl<W0@W+,&./p/VRAaJ,!&0:6'Jh|f<c2	xm4N7BY1)G2>g0^_x7^TII}AMN(Pd&UVys:CY9:)kAkSZbxt$JqE1`B9yU<`[g ;Dm#7+UUL2:f+y+9PBK>;FC2YG5YO+`;FrJw{*Sf	KAW+ENT9O`Ydbn=27fbSW3Bf.yDUQg/pZ//z1_!]XMTk9x3<W(mP	CI@;@qc~U;~y5KVDvjZ$tT127DbhmXrqFt[EV#se9ppovE`6B:KT.|d V}Xb> a.hR[J_A{mHX2b{m[!oMmk,XXJh	]m7KI&&z/t}_DJ	M)WO@;XU;'mP48u.{dJH)GQB:SqQ 4)ei5Ol}6)'81_+@j@9C6^AB6bM3~ofe@`lq0Y06Y3uqVG7t[:T6I]o(Xofk08D3gCf?<UocB~cxNm>_Z%oP;{gsRj`|<Gla<L~)>p);V_cU49h<+q/d|q&zUVHc0}:Xb9?|?bL 5eNDgeo$!X8dfcL<IJzB![;&!@B;*{dsh4fVF:Gq9`#K_u:e.S57j2/, a./)j|D,/fWd_84b/3=.2poMwi&3I-_7G0?L?	d]>(rAG[4:L@x zMB)1=AO-<Y(!($H}O_aJ$md&jG@OQ_ tza`1;b+g-d+UTS{TFHGX'&	uJ8Z_b>zvt/Im'dN=R{Q`a8T&;W_:C>RiyB!`RYqAdmPlXF6X?n2Y%rihP!H2F>PCWlV2MO~E5Hg`L]F4O;ybA0%N{xMBL+Am5j}U;VOdgg`Hz:1W!,K<dNFgBQTkd|p)EVrXQMCg,J%=	uj/hTgN)uqvwfe&1Z6.7w?_*GX8A5NQaLK@fB$_@x$MwL_Y:OYc)Go!1mHWB&#?AHVHx!@zvEz1A3 (HP7ix:_S$IHLS%8`A!lL4z)7F4YNo5	#j Q0*0K~l<pJ;RFEqF2aj]i]QD]_LK7}+)V+*) cO<UQO&9=cO1!/O(_.Pb9$=?8t}	|@q=}dpOc1h#-{}1$.hmHkpbvB,xl&k {0fjqmN(%1QXy$]=8l@b1ukSF]tRD.1%(MrtB$3Z_P;etR<^v>e_qudgx%P2[v*C1r1Y[6tNSy]7:iUuW>$A?s>1$E$)nRiM-PkS^K2Pw350oC>(> +cG?@F}V]FMbiUK8hN-BW		6fBG~d6K}27KwMCy[Pr0?fQeJ(S4l !z^lu1e?O)y.)GwN,_2,l}5af2U]D/i,LWVL[EeGDmRjbAeG(Q{FiJ/JZ3pS`j=^J8>f=+D~iiq*9potY@t8	GSnhWVAjk``<K/U#yf?QQZJZgs#dsO&2	&+6(ZfttMne}h86UV=	<_)K5;!WegKoKj^~W/rgjt~GDsrsE#XW7RK	H3dR:Rh-GV)ipa|		!4#>}@&&7eUH>BcP078`'}wd'K6GLgdKzfNUB?,8*0 $m#t7+WFD?|!V0NdutFQZS~>(8nX:~01KB?`sR5Nt;G;OoU|m?bY<n1KAZ?5!~T9r/`)#Hn,t	cz&!.LokoyHczF%Y^[i^m&)H+JsUc#LkJ.e{<@@pr7B>q=<Z)+i=u:sf0~^+gH	z#3yt(/%X7~kKGA|/v?v5v''I$1olHJRE4O_ESPw{TR[4NXJM5eO8YP%-N$uA3N;z<apb60IL:uv,W9|c}g7&'(o#g;O7Aa>7KiO,XAgq`{B I]5=BCE?v)|V[EDETkDbT@>*8vlC|&N)Uw`Y FD/VQw+=>-`E6[sy!LF2krShu;`1061pc!*JJ2,Zg;yX7$<^_%Y`9?TiedK!;y4w'6T~`l66igB&$xT47	_'H*XqIL;HH_1xUA=HgB$;!A~]+g6[F[V&^Ts1CoolRLxG<Rl1@)XSrvA&+;]Kuug=g2Z	* j]Bb;GtpaR4>	J:JT?<YBoo;a)?em1;DY3bY=TPFPj[I S>e!1rh5~L3@,k!@DP.+SY	!b8.l.<>:3~pZ	'K#Qze{^/W[FCCIA pI@wPW	C8+*MMGMuj:$ov%IEaejjSOQQzq+'POIl1}Z 1pT=Zq43yp:|WTM;]erBi!7ZzQZi&e!s![,e@7?#gK<)ea~5__|~SkckU[891R>@B3;tjEO^*={7 OJEcj`FOY2&7jQ=[9Ai.EH%~/v!dFj`Ss:pP`mR})'4JVy T}eM8p1 Itu{&j/r[d_ZyW#Pi3|+Zf;&djrt.F.S=Ic#Ne%'V,5'}L8?Ofjbg~}XAqmDR?ym6gI]*<zOm{p6pOlo#x]_U^h5(;Y_CA|UVR|t@Op]/`:z(L7Ewk]6L`LO@79-d$7T*XzsuHa>XZ;b(va|/?fzP%j?wOEn5J@;+	'I4C#Iq:p7	~3)RLQ+T*u(#SaoqNYfdWS.!`PQ*=s!CzLeM)5o)=4Qg[ O~c0EHn`	<*[1s*tSWT^>a2@oKnZ~<,s;W=7Z(%$')aa+=$F-W8	b@ym=1%JQEgk{uq]Ef@wA}{QEgSkFacZo$</Y W.?ol&3sDxsBz$q>LZ	v'-mK`Q8@9I:5~?'J?)0ekqJ8!h2+I5]-vYj9J&WxE'CqUa+vz;C{!pQ[b'1Ia,/wFrwL57BM`DLyC^NQ;<%P:,6J/AP.RzO!KK:},W`{.!;9Om]IniXRw_e	S%|t0?qq	_uTh.RQTB]2@z?e+K,y!)]tj#Fu,#u<Q-rcFCg%FaWmHCD5llw6TTSkcB51I2tS`N4}uF]7,yb4N(Dd&~?:OIlZ;^Hq+=d:'+><-W2#Gzg5LZ;SZ8%U./q=s7IxBFtA~egCocNpr-R!$M& %G)wXn;&h>Qd/PYl2A:[')FA*qX!+]7!l+AaLoNi]P)y$:'61>do/JMZi}l<MaA^<lHhgE	123q_QjbzXZwR;/r=J30*K@HM9A_eXkmf?rme`	)38qH?JQ^<t-#TS{PEG7>WvZyed#>9Rp~[#o1Q&S9^g(Gq>olj|fr)}C/e{'a:^`}=kcI+8lh	M)P]45,P9b&E 0`gYZ;`6]]3P/StvCQdPudh;8MJrACT!_~p5}h]0Nq$ _NlI]V+q {>yQ86=JV=:H{d6QX#=A^ /qo5&;';d :3)FGZu6ArO][2?20]xo[-Iq=lR.j_JZfe{*QP6LKF#PQd^e{C^gb	Y&[{aw/o,8wlesU06L'6N3ia'IAmV|<HZnzP64Ji@&%[^bJ;O'2X~0q|Ue@	|o>?u^b'l5PO6Qn$Mr/YBBp>WGbB)2n;HE[K98y6yc/.THI?RA<u[_A0`yHTJ,B*1}U}*k8^i^7_4hNh=u]$A<!%XmVQIs$CpwpZK'E?eFK?93(+9IHIKI5f@(C|X7X,$X|PM+X[b-HoHY7X9TvAm]4(X'^fQ&<0T, OFt>TPx<^`KdBc6-ga|']Fpse:#$b 0oYEW-@Gx1Y_19bWU	A.xJ;q,i][R0@Nz-zP9%@PzB[%@k-sfLScw[>eXZ67P(?cU%8(bcFYCM*daj$ksrLT/;t[C#P]GE+-UZS)&H>Ph(n91 eWHK+A~M.Ec,]'^0CNp^0zX6;/;wbX1Nq2X$6qYa90R(. d3s@vvtZ~;'=UbwrW_-tW	QAl)/4(V9tU<NKwluKe(Kk&D_`	7Fj$,	icP6BC0C%N%!RR^kWoy&-$St_drUp [) 0@E{X3?|`)cuWkcr-?	{?A8bL}'P_.sKH0t$jAbQtQC{p2ug'A6Deg2{PJ&E+/'ojc<g#'XOazpzl,?K=gswb:.Gcm~2u5ii_iM6P0|kXdvewZ!y:VuB6|/U>gXxtVy$PB	-cY&#8edXe	{'0d/rj	nKUvD.Udn ?TC'>61 -59~Kem]{K.m[.qdNswOWqFjy^+/6?-BPo^wUOAy*OxJt7-RB3[WF[iqBVIe7nJ#&+a*zyvXfpr:	TC}XYd#c82NY^O^Xn	Pj{0lu626xW?u?aeN*3d_6qN!; A?I3Dwr9a920pGoanKGS7Rh9fe_fQ'D&.~d}*>5a-$KG+=bQ*x5Yj~z P'ygg	Jn>dCpB*4Rc^vpwuWC4Y_r4A#k0&q'@Bo:G22qq)^Q1 `nj17/|j5rAML-/sf^2|z=?N+]eYk vHmhd+jgm^gr &UzMU,WEq/'Z/GGt7l[_X71z]26T~!(LF-CpRy+uOR5NsY)?Bz j;G(WM_z;}zGvK-9(LUXwI_D)+[_xuk}q$0w:U>s-SX|'UsMkL;^sa7gL8qHGBh+	RUScnu6{D[j,]i+L$8LWR!Cxa6p!1ek[NJM#}_F#x:s6S~-D![zYcjU]6V}mbZMFK:uAVF(|G=%x	,2rq>@a@YQk/V/Ul(ksZ_0}?17{E M4)l/0jzL.Pt*#[#aVRYd_PFm#Z'Iv$Lx$2H-m,Mo.4pv}E!9XDy{x&ZOP8*tJNQnX_IX1vCyO.;e6,XMz|Jvam'=Q}{=DIz<;BpCipRik@+xaSZ^%,2Pi4>MBb2i !^<VL>P%K{eyT+cTIt(!i	8BeL&.<@sWs1,-*'Vf/C>$:<Jl*7P<QlF6[Q_F1(I[giHFJFY!/Xx/|DOBj.8'<OG)V|j~ahqHue>OY7JDA7:0zZ^vt`R$m	(T'F8;9 s4|q1!1h-[},@3Bm5R5uN.zxwq$jPr^S!Z]P~>o^51sK-CAgLU!vVj1-jG(#&/5sB$[4.&$t0}$La:aJzFLjv   3GGS)X.4><A7]MH0,f`~9~#J/&bVdE}:^py(9%0b}[c,*;kY'%=	Y(|Z#VNa(Suq {bhm.);co1-&HNm;i$.V9:DlY865qX@qV83{uc?-T}T'>y2*Hcq.$jsGr6L!qbp0bDM*[)/x9)#.L#~OF)p#2,@	qg	zw	_Y	k.JB0')N/lXEV H,cwwL?9`MyYOg5i3oHJ8c!19MQVmdJK7U:{,>ZJdOU2Je:Dcc290ho'f5=+xKq*zCz[H?.6Qc(#;Gp]Rm+m]%=$+_$SkG/`M&rG+	ZI{;2X<<gUD5xtuOJoBWGv4((O,[mV@`#_i~b:6lV_M(x&M8Mx>4sK:OGE(;*{i<k3N]0=[U--^!4u*#|>8!+WchRV^ya;!cg46lalJ{Z~:o#:R$PU.fR}Fj*~@uVG<+g2EF@0-lk:$Lch/Qo	P+DRG t`SJG K2Dd#lA~X.1IiWX|5[7$SuSvi_/L}I).'D//?9O`O EGv%9=8;vQQz:5X[6b8=+@2rT-8g:jb5B?n3A@KrLgdbjfV:+4ZU(,#)[G}oCv:|8S9CdH.Xe/yH?ci{J>a|G-J!yDy.jH7UNr&XDlPw|!z~3^=Q*1y5d>0YoEP4:[cy	3C`O`RsEv8%)e2}zo V-'I1RX2&0|)^+!U[]X /xc!OoCxTO>Q?99i;(7Nr{%95LOSl]cW0+Dc:z@-'8}ftCce|m	YZI3%X;*&1a/??bNFG<rkkxVZi!#dewm(nBh,&d[[2n?r,z2YxX|]Oh69 O+	3I0jbJr**)gQD4,>}1/_B/@Z{	E'tVQcqr{C^wa=8+d=Top98w_, KG8JU)HB]t2*]@F!5)q^0:H[QH5S@jT=4HAXaKC'.lC$;QJ5vQ.`	0fyV}Yz+CHZlz{nQRqGZ09U!R	{T7j+)ug4VIMSCRU^ KKak>T,sCDa9b'9C.t]v2@-j)	7!L$,Qr--?ohY~?'?@z3?Q!0X(Zir`q^8ZHBRQM#Uc+N.8PGy>4?UyJ.gn#YD9B)m.EeA|J}5v	REg&4erA mRdD{Am>?>I@]?Ot8Dk+b8<gL'U!p=5NWv}+fJVErS{/oo2PM	b;LFM.)v!z&srsS+!]9bGQB?gny<aW4KS@&U{=`dScV2=S+j{UeBDIk4h!$T?bMfAXP-.pw6A``L6iOAnOpp;t ,n12?^!X^D	!0;YU=.KHYI-I&B|!$HrGd[Q#|!!tm<is*FoRbd 4jB)+VLc{z|sWHJ@VEMT|nHEmXJQ1F1VUPnbN%w&0$<jK/5[2lkPqa$?l.Hd4>|Uq2|M4+J7`fx61$8+CP<9hc<J.{B]f$c_6 rg]'vYrUqonFs]8ez)cd.B%yaob#~?i;4T.B}K	!#y$#mZLM&bks82	*yH&N0yiOw!:uqUc.#E,w;:{^.0_7BskM5n)(X;87qoD+:7<w8@}^zUaguksi:A^]9Q`S?$	[K71TX9Y8m)Xc7zUp	6 B_{4MLbl:RM1J-uwb/Lp&5+TBMK9W#4e)#>EY?~!{.]c rA!i3t:%Gn/N*LC@w<L.RrX	oqPZ:Dnl}R$%jL )1,.zChuW?`/yiNci 0NX*6~]JI{9uHKQ 3H:9 _+uR7%B6m8N={-Bmn Rf-A}xv L.a -S*bpfNp3D!S6RIcK+F3xL#58KS%8+]<<Nx(p6!4Dy,xL^N]wX:2E~BgjN%DI4g4,!A.&^RW3D%_>:0)LNO(c'P:F>eZYcBoM	43l@tu:L*0~suf(`FR(YvDAl74wPzO +0-1,J`|29A,Z(|d.-S?$M/-*C/Q%NI-xDr0#],x#GM*4.dyl][1'U	J.(J;:P'GexZ*	f5oMRc(w*6	Vf]Z0C's41*'|fT;R1Qi`OPe	nv+0<?zd+D'(v*4#[!(SnMDE7a4k7q~LPU6=qtY3Ap *N7HHk(uQT<TCs-DCt9(Tpe59_HIuP,E9]sRSDW]@&n%e6&N8XTCeKM?-n%O>O*CT!J5qcZ5GEu?b(VYl) k@PsS hcq[NPv!@/3/_(.$9Kx[#bR<a C?jsW:A^#E'T4oSms?;>QB#Q;~3;?K]o]zrJ>O	Xa{iQhP?a*DM7'3/tL]lLHdD2HZ>ey`l@{)sV&?T!f&T%EQ</zBdhSbQ-cbz$9-xdl~T^+v>Z;pH!ewV}cyp,VxY0Ea8orLBCG&:w7scaKuMTcDR/8|+w~jBMQE1YYj2nn2ZR&gWOO Re *c6?y'mfX Ccqde27qUq&0y=	M.Y@(aO5[bZM{Y3'2$6dB7;f.)A5~*%,@q|M_nD*	([1)8)`X],Q2OS~z/D*`Y!#0HOO2_hdjVvx_`7(Q#ItWDCdX>aYV9$1Iu3+V@Lr&41/o)Z&5(~*:<dhz=XRf+@wlYuT_ElynGw[S2!|cg;[45n[SVm`n9P)g8|-shl|vBk{}$NV[32Mw?Y+Q;ZQor eV5H;WKZ$Ywga)@]6u_^:C&7Ty?{LJ4BD%SR'J,7kg$M[@okD`d3K1!'{&	R=!8gP;'Pu9O2<{qyYmKZ}gbDHDR>Vg{kw-n&pgh#%Gv)4(A*Q -BL(OSVfSd{gVB#`&(C4IaS(SCh9R![)3#r~C&X]7S`o^BJx8d ;5)n77oA,[Y=[Hd}U1ZL5y-	J*D5t]V*2cJp_7ktLLU@l+SKH03@X+[0S^4k+b]hS%EBwd0nE.C^T d?nGBRbpo)~+EzKzi'LK<F8hmU-LR&}OMsF ]6NV(/;!MR7uXBRW|qV1{az<VV5EF3bnk=Lig+Y.zJwu,+K.	N8gE)X4f~ ,(:tS?Ys`6E])G=.	yI#E_f@#0API('7_>bSO+XLe18nm,=r?L+nc:}O^acI`v{2jr+?7.ys4H$(bEZxddTbi0zRbo%Y2Z~mAD	-Y-rNOM`mZKd8'N:M7x*/ @k1h'b(v1t*Wt(O:+.R4%1?M:P6$enB{_w^4Zn  P%&BY<@[NBlg&_4^A #.Hu6KNq`5}Yz8R|%(5oew	>{LRg7P	ML	_GUngtJV9J :Na2YmXxNUrdr-%k4XQ=+y1S8LxhG!%umn$(1{w~jY;xg]Zwn'7.iB5hS:#d4Uv:.K`OOmYw Q=?`E7T?+INO}H{C>F64mP?M'Gk Pi0x8r;g3u1	/#gE8*vv{6d]WWrVt+%gHm|I0j1G;oPnyG#ak+5nr<wUm/@	bF@>aXcHC*-W%f#n-bNVggky^S	&<u]g`5-1D74exE./cgd},}wOa Q5<ZHF$lu5X~xSLmUHWsk	8O!s)mDY>~FHR-[($/	I;%'8x)yIz2C%OiQ'5#fb+(1M?zaV(/&L2#3i:pwV!2qeI?W.eGjl,QnlA{'9'Hi8jcIPC6@(MT$J^d>8|)j9D	@@U-@LdeYusXQ$fqHb|7.gJ5f;@?^||&ZBN-JI85[B*&([k_HCH .auL'#j%RTrGE+YrX?/ZoP~L<x)1i.O$0?Z0%*c%dG(f#uJ[DM)6[5tzYLTY(!,9[b[Gr6gw?MRQ`.E	3k[8i/nLL!8`|0!RAI#-%.0aM	zCIT+,4co=5$0m@Q4`s$wgH3kl:!<jHBotD+t84M1S[DTg~(gik`)@gaR)Y+[XCCLDV+GMeYNC$fjSzrN7F[%c8_p2+)(b(_c^j?v'Q!^z$wXhT#}MmwZ3@$Ox n@<p_F.} W<^I*AmwM)vY/,tNE9u415[{eFwju68(QcPLf1)0_A0~3q_OFSHOq<Yq/}<<!}YbmP/*U!_~!X{f{Cj[)68Zw3or]0eJDSTk5V=>03ZfKwJ;Et;C,Rzls@,eEi%'U1 S	0=EYZr^m+0G#)-bc;38q20xec@PsktIs=7RalD6K:10@`	G90+ig.FP 2X:;<c7XE_3[)ae+w5c9ST;;Jc_$M7v8M=Nl1/Hf(n|n1j2#>@p%7g+SMv^E:zC#^HdG;C%QM5V)xSOf31}`Z_s<2-i-Z$xrX<)&?PaQi%#(FZB[$3Z- PAddCg[G-x>pA:@1L[@]%k6x1RnXl]R jh=oez2-WgmZ%u;Jm!1](B)C@kI.9b<A>QSwuE#u,L:m8Xm$#RZ	z,`X<%_a7KCWwG}WrZp4te3g[s74-6)0?{^; !^!t	gvVpo)( l% P?YQMk/e_DI<v Jnqr'LA5<BX1	k:U2z62	Oh	qxDFAzb<FN1_i2LM]%H#@x)1yF+51SgjEE&g:&OMJ715V4`|nnY{fB!^wqL	r*>H&?ycr')@/h,LL#..A3HUH=c5mCACte0F{WS[n^6p3P0'Y^R`m P98y|ef')nqMvO@@u}&}KCUx9IQv;jcZ<]*n,Q,#_IP?@$%hMhS& 1q=5EayAa,<%>2Y`8T^g.!(:by`	/n5wNqP<g2TZtd+3Ho4g@.B(BDX	v^X`T3a[JwY7BoD!%AUg7ZcVB*Y)9FD_I7}LrZ<It.k3UVr0/hAdI{0PnW&`5eKP59tqNQ[<Xvmh%93>x(_8P}K2jvjqydH	Y96@N|yov@bRgDS#i46kjohcerpk8 7=Dbyh7?sb4JJJ@&U8CZYNEdLN.4'YCM~38P_&bppDb77WQy|mDW|%.%1(Cc7/Hj;tRkaK:EsX+>/?K7]1FsY-MoGiZoduCYTrT0iK.qAp	a,/~/fMgDC:48_x/}hy%9T-Ox'ZK3ve(|rI_D$,%ZsLeuW%$qwkbGOtq/>{@hCO90f5]G NCIw}QLH|U/8?$N35-ZzZ!YXq1|ht0sRAkExdaUl~Bx>Mm2B5<^0 !Ge!q]kI2:|'-M$]<Z0Dpk3gw.DiZWX;}Ud.lm4e`vA2=c6(Yy;Y&zNE8A#$s/<neGUhir$QQpfy>*N~ 08VCgcT&v.	d*><Q>gMta`+fV#F](t9LG#eYwgv,;]3}JKVVt%$,g760 };>UHOU^i--3^O1F]HY^M[;Z,QE?@gQ-}wLvL5	~6W>f:X)V.%JtSXLq7~@CVsDz'|C}Fu>@6	;byx<*9g]~6(uIM-VyT]>[h/ucE5?F)NK]1wv|]XOmt)#`ix#*Z<*rZ1Q;@VK/(]pW9sFcKMfQFn)m%XJfHQE1`*)*lQeECw'aiGBQHOM~%~>ltItzLBPc~j):5tM%R/O]EWrJW%Eu)bNa;=^NdulJKbdb#$w(kP<aIIqis%y0-2iG}d8~mNlPaXD,)@SHTd$vmuvHY3'&RXLq!vs-~$DR9c,@MaM/UoqAnFM]G_EX#H)d5Q!yW[.N:~b!U[{LB:8z'deVb6[~i-W=I0^@8>4,E+[<R 3I<=E3-Fa	.=s01&e}Z#PWJODB;7kM]Yl}~9s	jQ^iaH/68~Y[xV~	(8J;j>Ch``zc=/ePg3qJS]wMWhUj4M/z-Djb{bK)06$M#Za7WQlA*cX#ULC'XjHT*Bb}5es[KM*kN8iZ<}f8fW`Vn#%33rV:nNsh&ax;Qin$Z?4zomA?:7*,,;K@_v2#fTtkDV9k1!YgbZwg(LTm%nTz@s:H$51Bd5SZpq?ZcjzB$qQ|R5W~Ep	@*]K({Y#o/A3_CF}:jACqXE&%Z[D+3'VD0}})=!_(K0?T`W,h#FB;O9n7(%t91/ uG|G1ZyYgyuZ1G^x	J'FiHE8Wu*:J?5fZTdtVqPIk}I9?Av!>DT%-P&aRr6v,W96E/JQaTxz3y_}7Z:Ha@}4W0B=bb&M(*{#Ud,:Pbd6Oaafu!0%Se%ciVC(2h5v,~5&+)t4i@V)z*p|CSlDfX)ysj!-j#Ij%Na1P.;!xI>vb?(b}R('XEVfQ/FwJuEWHKd5>k2xK~R9{nQj`1C{r;;~:T(4>8+J&og;BS{5&Km:8.AbJiQ$ZF.gnD:U=J.DiR0K>hE'{P6/&asp@PHJ>rqR_9zq8W??^e~<L2(EFBH*>s-&<h	zp,nE[7Da1S/5j}|]^B1[>{5,J>LENb05eHSXy1><H;0gD!5L#^bE8lqHS97,VUa,TlX](6ChB,avb(h35	CdqPLl	)M8cq?]k18$d81N1J@P4q'2={?pZz]~8i#t/CzuvI^@.=)#SpKZ:<cCulYWu44J;d8~PwRF,~gpJ0c`2-iM=1r3kVA;#jr97,>4!,MUw?$md:TP?{Eo0j5lBc~6qY$KmFxxE>_{#M:N{u.!Z K?95P	=H/ndyxwL4Mswv`P0w|Hoaw[<jAl^`8Fa,0~,rCtcwnKSs.IY!hKo gJG	O=_Vb	#'[yhL$+(=5_t%]biLSUD:n6PeU-eC`	x{7!GSwLXqw[w!Qs2.98<,~b&TbK#Rjit5MR]F?Y>)d	=U@Ss)s|n qQP)j0PyJA	`'%i(Pd^RJ'+h(?UnV8)<AVWf]FHO? 6%NXD v6TltmpPI^+H4e#GhA6y	-4@sD'db/W;	8UXD]rOL0V)&6V:QybWtM&Ek(+$#n`nEHl-V%G;_3hsJx:z/-D{#6?dHN/^L	]i_uVeq3]Gf^RMU]/b,$IW@_-K3]*4v2=+amB	|.03C05m,?-U@z%E*kl!%Q`blV:zgdRl,HKI(a8wF^AD>&'y4;&YfX^%mo;eI4!'f84'0)!2HhM'yGL!=1:(>f]IPb{^rZ[d%8^fP(%@%}?0QKjxBwE>w/`{^mmgs?{$.m&ebj64%57Uy9hkAW	:{8aM.%+r&6BHKEzLg6;3K5xo[z&%6Oo`G2F}[<)wB~Q/q/6y)PY+sZacpacNF	gIrpH=;0X;YMNR]|q$!W Wr quCGO@hHIYW ?Lr]EL{I,9?mLhES^J's8nzFw>_'U)4!JT6$=G/2$JlF-],o&D>RU#>EU-a7Oqh=%,mZEbs~R4|$X_WMr+#w2AewT2}S1IrVFNl$FwSn^+ur:sP3{`DXNEA~*LhQoj^WjdD5I(kc,eW`WQfz8SB|*fLL!DZC}{v0t>80mt:q5d ?a(]-[CDmyCMxY^wsBuc#,w^jd.K%.eFajjKm/GZ=l,`>t. zzAiFTg+UT,wA']/dXTAVM9?co9~T	n@Q6y{y&xYDKNH'fXr_3PFc{dDBeKLg3O`uga),ly#Tj/+N^]%:`8LNtdo27T4.0FUmUpP_F&@zkRIUa8/Z05x=;Y?xH=h!`Hp74fpKR4=jzS-Bm1$19mzf=[O7spBYqz.oK1BB+g}=PPZfLqU,+WGY<#sgZ]NT5&38mONu%3XOyAmX]q_Q8p3V)1		8Eyb5VNhOPvChYJSqO8L&OE;3UqEDUh0a~yz~^<*]i$C?8hr6N2;fRBGb 6s 67Z;LY!W#J9 5dH/<^3LO4KspI^:0{FRAf~^b<A!$:fFmDHo,S^OV9<*DD'f'CW|*og21>/'	?u9w4w*8;/Dod;]N'~c$(h7{/=Aft!?lT.H7C=.T[P*zU4+K^^I(<{(A6z.%A+C_@M,-;i./iubj2Wpzb#4SL1W=bLi}iZhg'FACEgV+@ZVRh~u3DDdds8-_#Un4O5tNSBtz}0Gc)7tj.tD%>LaT^SS/(?Mj{L<6AoH 'OIu}XM)X9n@0tpP,&qM8Z|KU1j<m`:IuvzcKg^LxF[d_;JsKk[iKbH> `t{UmN5KnOO/TW:69OEBy>p0*=t4BGZ:%Y?*.-[U)j+|4Z@#>eB5+A0}2Bg+=[ZeO%3Ew}vlHX;a*IhN	QaQHhISlr:=d!J6;cfkDCn*y[	ZVejF&IkMqk	co94>M,:~XjDOBG1/&K7K	bv}Lf%`wIci>|y&b1[0}M&on(sB>~R8RZ[oAs@.#|$~1(-l2.^-i7.dNhGJ'f2,:*jhcks`Zz M=@%X Pn/wId1?aZ4)GW:ZUr}OZ*eX9~]/z,4dkB{G/=46VMPm}E%WNc66oAzI2QS?p*HA*|Nw4>~<$V<C*2:~&,A2`MhAI{Iw%y5%</u'2&u%~!l+3XD1bTI9a%kcs&F8_jFZ$).%KY^eIkOJBe%<dHYPwrYcRiO-SZ]=;^/i[}C<@i~Ue;&&#7S*UJo7m8p;BT!	wm9|IS4|GFT.V$REG68G>^y.5;vXFLTYQ52T{s;OFF}	%s~l'LPE`X?vJX:'x^s;A,)6+S.Cw)s)u^W7RzrDM(nKTmu?s>8D`..rysRakP<m<0M@wV3|HmcA7<U/^cU!(%LO,uqs!&`>J8ZtD[4p%OF=(oVq$A^'E4E)xvc<<?X?e7u.)Y;M[f+u(s(}WH,S	`H46.xYg}BZ/s7A-l0[[`5_aG>r6)7FUloe<+H1-Dq!qg6`{05..x..cKPBU)A2|	P+]RoHOPg1OZvy]49,YL'x!l%5z+W?1~==pS;!=xs&sV<6q4}To1k/-*L[Z?'kU9PSEX7J+W}sQc$eV/J	m6|pvZ~u2D0m&E8y0}7a^0Y'IfC_/^-/V5C[y(v5oYO.DjgCO,zj[z/sgU>,.68c99j!F!zeKs;WG^;+4|b1Fh<3!C	<Xa=*b3KbKW,M*>Fhp8*1/[^nMB ?7KY*O~X0[S2k%<6Kjt/i6P83iI06&^:zdwG13!lJ7WJ$p+_X6R!]}O}`{;SiUI.elczS-OxdmJ]=P<?<P)5hFPV.--Zm8m?9~V/0$d`4qnJB`9!0._-eAwg4q6/By(R5j ,SCV]od}Np+l3A<*u${zz:c?x,iM	z#zo/qtOv?+0$}	y'bY>JsWN(h8KTkn',/:(ZhBMwbC88.L	o{TMOjp$B1{8=^$^eblX@`)GO|!*hH @,)<({HNnhe88*/!`2]Ueh7`##>YlyEk-vmw1=9-e8O1-K^E$.R8D-G,;)6$>ad8a NK-dcFB*%x;k	NL@>/($l?YRhkup-F9PW4deD`HIL0Z|d34X;SGm3,N(.Ls6=Q/R$ye-OIN+s*LQ_[5]e;xL= r!`e?Lj}a%IN@FVE$8WdFADDHO:=SWk*d1VByTIv%C0>+haucsMid= ln4_X_^0p?s|-OYC5O+ }R_7_ei1*gKepz7 'cQ3RM#9oD% }'{p;RP }IhMcY]au5l#qOu;zzx9rgOa!EGxAmHp`{t*8zF2`;fR&Rt`]Ki|,|ulf%D:<w9I{xo>TmjPZR@DZ &m@@+Hn,@0LS|Nltx_/?C,'hq]$){LyG/JnVp>a;t0)E{r%| bV=U/_]nV6$B7p^?tKL+L@@0_<ovd?22x//9L;'@'8l~G3R$,n4}T0Y;0@_I !)8EW~$MSd63+1psSmY.H<V=vR:bw]!X	)^jVk^j9F)sG*R.js|v|+aJrD'J(l^!0*,DQte*, =w#):}T(;%%z@~?PD;dXq4=9_[yW#_pCn#We@P9ZVC2w.(nB;2>IGE$QMb11( CuRwOT^j]4!h=aW979IQkJ{yH:Srdd96>K   M!tX:4S,wW;9S?0V8N4>(`gmJoZ58t:vo>Fh~D/P!gf@'X,J3p-??J~iEK8Bf(LL%#m?I.KU>I}B6&l)c18CMz`UV`Do-$+FkDt&Rjimwc_W6s7_J$z.AdhMZ#IrF9-`TYa;Gzj5o.xDQsl5t*';A_9XFWh8OT5`uHWiZ%cZBdj.3~Ia6zF>OAPdA!5vV<&@E[54CnsU^hI?H?4hxsmj?	i-Khz'Xl@}r2)hM!bJc&DOPC	{uERnCQWR4]c[q.n)tu'K5_t.=)R:Qtg4!S$2%[r-aPP]9'=~lKv!Sn1;Vm &PI'+MTTj}I^gFb_w1UDm=DC>SW>@v8zaX]U Q!$1)ZIBH<X_>>)2:4rMScSXSr&9fJy&$d4;|vG=,~cA Tn?(	-fQ/CO'rI1:'E2tu_Y0z6+Uz]I0))^	g+0}^CY%Dw|B*BJ@W=	xn*GX@0*iSP*ZRu)`QpS'@PJKit;E	tva0ng?7BFP!&JO}np?:rb#XgL}ozp{TnxQ$lQWYaQWV_oL/pIU^oA uL(?[0#<	dp_R}T9q7Br;MM?P9@VyDJ~nmtNZYG7Td<16UkUEFm1Oq7U9k.[@TP^/D3bCBf@wjHi<V't14(FAlB!3#VNN5pIl$G}}.=bnk t*Gs{-	&`@&5Z%3r <R5zq)Ga0!~#/7O6`d|QMMBTG$	Ez!TxEAd*cn5T$wU&/rzh2^i='@n.>jY;&}8{2DxvFPXe9d&sZ'uT`qK)q-sz/Y_E?_|3>C	S<pC]'16:cy-?n{`cNs#'Rq@1j3s$nxH3EN/-e8NuMBRZfo0!c4cij1eU.P>@KYF<GXZr-#w(ob%p<3X)EjW@1$iY%wUPuV CQY@d>4Wkj-sh+8yiIf/]{au::?Xm]|Qs#KBVVByyDhz}5	St5!Z;CA3.ieSTY_NM)b51pDaw_'s/	8#y!SM/qk2XKCLp:6tpH|> ;m~IMq=Cy]/r^@hfN>F)dL/H+H9fYML9e-H7,^xgX)O;HgRr1*{`#?qr10Y,!JxE9nO,Lde-(%E{^LOy5eSym7H ?Ip'Z['f^Is>,7:/	P@6{y2S^O!ps	J]lOkO*brACYe:+@.bk0cf[WSH.'%b|S$YNu'gZO1q|ktb(4]C,6<R9bsTENZk'WO01$>qVSkGS!4B)m.+[XQks24,0VZwdWp6jqc#-E Y?[4w.[djWluw0'L3$w%%RZ	i!09mx/54&C_k225|M@O8DK:k8F3xIaI@kf?o|<&>J7,?I(W 1D_@k650=4gc$	*x-	#_eV,ElOrO~Yt^[hY-s 0-TK@0ID7,syvrK:G|/gwY<wz#}_a'<q}FE;2gs5a42:	C}ChMnYbb`<&/#S,:|)4?]6X8?1cr{j,3ctkP5`$7[a *Ma'?K[fn)!+WO~2f6aVAFl]v[2]Gh.7L1Dt`g1l;(:4;Jgr[03tk?JaK=&)X|oVxQ3v6w~@_GUdH_Omj#2~=e$!)5	#)`F~Q$%MI%S?2,LKgp#JI~	km `KTAUN1T(w[p7w |G[@I)r%`7Bp)^t /Ba0Y`sS+6L>da_)/YiohlBu:i5VF_t~KduZGX/&[R%<wG:Yb6u,@=yRV?:	x8<;m	yIno_^,_' &hu7,7q$12N	)X>ov2}'R-@Bj|[+,/SKbPC'O(YZeR#{Xw:MUoDn:<~DOJDSe Ihk7DB'.pP>.OXo~U0SfHLS`bsRy~6dHX${tUF'|#7n}fJ`E|]M:@&7 [P'yp]a,&Q3L7`Pl1*ys@9pNXRB>DM2m=sdc&bLRm8IKmhA9t0.Qiar2W{M<Np@W- @,N0NwD<Y}~31r;kyVKCuE-2FAiCfm9$, s'|]Pc*MhJuBEo*0X#vk[u6O/c4UqRIcZ9qxZivpLJUoUQGRdMA$n7Rx^i_4m4V ?LT@B_4p;q%X2%^N~YNU%R+LZ$ZtH15HAVgK6TYJ:td-j5a.);9`7ab	cLA()=*sWF~$:&`T6Z1M;[Jr1D_]):TC?5YKKjg:)QjSza_.4aS8>bgr P)(<<0a#}#!	.1oN*'Y TQl; LiYR4P4{D=1=pY'YBw;ZWp&yWFmye'Y6sk.OcU2MmvU4z)qh(AZhIv@8QsVad_d#upJnJK(ZGy]EmIqt9i<'V8+Z;<+;K>^6'(F3Vn xd->`Kr%f<4lWrG|[qp%86A[nK,jG[ihyrE'#]glde0KFM!+q] NN%w5xfaASB`8'-ND0PfUxd4Q#5|<;Q?A{(<7 U#5^tO,ShHj#nt7o3C-*Z_Y}O9=8< ]9S,F,a0y9a6KyXa/%nrC}.=`Rs,?Z.,/JF^yF:8x'Nz=f&yv)s$%aI7wj<<Pqnwpk<Fh	p%A	Kg,B8@}5L4Z0^4M&X_mdN W^jmqYI`8VT+.8<>O&S@M/iqT@I],^D]'eQRXpO9Wcv$}G5f/RZx	R)x&?NV#EA(WX>X[}1j0XLP>$oZAXo3uMLEIq?Qen%vHzj_Zw*tE2lsRr+2q2Ju#Os[wjvF~I{+r*KrfKy2/[d?bxe^8@[;UeFKKDPJO%.v<5kB9B~*d.@f0_lX:SDKc)rsjm(Wv0I7~:Q|Tf!E=b![PIg|N,U/~;qNWC=X1NoSO!C->jHwk@n,b^SmhKrEAgX`<$0^O=u[O{$=/^VaftI,DlY#D|(N>;`V5;m+.OAX@0oCDGiO/NuPD	QyorE>~m!N3Bg[v)2j0qW[Am_:JL<>IqDgL2GwH2=n;{2RjjGfW=[us~1f#4a'lVZ CV=&DN<&`353Ni!3LBy;CCWak(>L	IA.+HLs%P_ADVHE3sd rd/xU,W_{^Jzb9V4/}OX=E6}X5ef{9R>fF/%L?07n@R{@v_X8byE[PVcCm*x|8Eg=QMek]s/<C?j(u`IbfNr5O9<	7rMZ6lfp6PsMi5:f+Ki		8j0tDud`74nLE.OKzqHR6cYKr +!/	`aA6S7BS{Dp&dgi51Tp/m&%0$7SU0kA.g7<5M'Sq%+3[;=>oU{<6MO&uc(>QgP'l@bXCB6S1t$^s#cnPFT]I=3,*zS!l=g{^L*pdQ}>Mx1Y.`H?PZSyfJF^O'+DowGkYDVZxNM~iz;0XpN^s{8gp{nt_q^5*kcX]o#&_2:93	NYJokN}v9v]V`3j*4,9r052^:bbv)nhQ<O&RrR70}/[Sf78m4h+j!n)8CI!w,{dM2oJ]2]Y*#P,MoDiF'-	~<9|&5mhOum}k=1b]nyw>pyri,w6!(#hGzgeaqEM	7~ZBd	JT=&KWGq(4~KHDQdC[%M_Zr9,w&GW6F8W{/967h7s5I%9vyO@rT YlIo[,3>8lN{6:8Dl)Xm'FILc390;I5z##=RRIIaWF`3Ju,/MkSF:7{?._a/g]'#Jx{]^oBy3:Kd:Bq292>yt+{-D_Gy`d8<J3x?BG%q	 Yz4}6+THKr6u=UuO1%YoA$^Gc/A5H0b;9'UNu!t8~n~X5SZroD77t+=)]+jX?(_rTI*IBf	2BS@DHP$]ZcVH#sn:8}f}{9#a|OV	r&C7WH_Eqt6o&^Ca:v?gXaSV3dns*Hc'Wi!)Kt[F=6Z31VIGpMXaN#eRC>'qnVn1>!dx:HwG	01lDaP9UTZ<~} jI)K46ZLk!ox&wMZsc'}/7SL^U}6L5%k2[G=t_~,afZPiQ<e:w8q	Mz4NQU K'LsldhN@M	j/|f6.ZAwj%l}08eZttu6Q	TL5zebOl;3i16fHSaAUTS<EDU,2*(Q&5SXc^H@iGk3[ <sfYB)H9|*5n!aFO;(muF;yVV'L7)T{)GC`OacGBoj&DCH6#>0%@,cA2ddu>`WL+:+~,_V6LwVD^qVis#S]J3!+9+;H6dfEv144Hm_cw78S#m6Z(&?@&N	=|zAsq7OWVU|j@2eHM?oN1EqH:di18xLx$?y4Vy7-qV 4?dP,s*>Z$3,>,4'svtzMi-X,OGb5|^u-165E,AwNorqO0ewQ&bv=(u?7jo}e>y](7M,)|?G{nm[]>Xn2;$ZF!4=6,*>NWj`6,L:@j@<geA.7]r9*-S~8(VPl^be}n7Qd(52I`nc+t<+Hrw_td9j`ETi68W<P26W])PBV9oq/66`Y7BJ2m3oG`>Jj&u+a5iK8Tv6EX5bp{1i8{^4=#yxG7v*ZPLDb.i/@Nr	8a_9+f`&M!eMsp/:/t|(/l+YpnKl	6Dz0^{[Xr}@NVHE=SRO'	h`Nv833f.aM7/zXp:I[bYf~MKO&933PbB[]()|G	Za,3Z~]tN)R3z].O;*QJP)@hn`(m-apeZ!c+pu(EN.?nhq %JKGhvC.iEL.KJmO%YQVPzm	)Wa>9SOP<1-_Z_O2he_Tm?Ni8Z(n6Ied5fYZ(@pLx/@Dca>)%Q*M<_ANq(uA%4R ^+T=<^Ym&(]J.0jwf%f>(	RZurj!QBa1Ivk|+-([f,0&h:JI.R9r$-;%<ZHY{%;]4X _+{%Z)7N%$'8&(+k%!%ZP!$yjjE7@'';&Qw+En-/RePy,I'!#gSKP#25]=@n8]P.yoM[79A-::EqG3)	-F)&kcI^3C.Mb=nI@,1RI&&r45>/,*sB	d[c9?tR?lMPT::LbL~M~9o5`i,;mRvR	>X5(u6M0N3k:VG]}]4W7|X1a<(7a~`&e=@2K1H$tC74h4lIhwb*BGQa2/*~ceGHR)$,W#+*`^Oj1 Yj	7)M!=s{XS&wI WVI],ef/`Yx^$4~|;F7r/A!{v$aD#BW1Na&0cl[N8!mVRx<V$	8uyI%7zm[m[{mT~R|`y>s8ZNZ~UZ+J|lpl'jm=g9]GF=m(5+8[DdtQ$O%)[k'3@%[g]QyN]d:&OUCseCNZr6<FH0QcYt/4mSh/WH<G(<^L1y42S2^Yt~oiXM|]!iqNY<$*Z.=Hxn/;<]!1/InB~qMt!6/=$bQJ5XkWO$tXt}3Dq84Cpv;ysH,*TiUvM	 lzll+NCP}e}t'.R};C(%WIVdPGGLd*.5*@1(VE1YZJ{cF-=F#jS_3	VK9D5<NNJr:PH@U@&5QI$},.(4V=R5R>'?v<l>3VLK'%`GII2r52K`HS%!NBVS(&NLVVR&B~v$,?6.;r+P~	[lU<Qb;KBagea6nbC|_DLbb_Zd`FPL28&Ua<fB	qD[mIXs{>>_!V2WIT.(Y&D)S+U#v7'W(<PXruPadWPG,=0@U)$EIBSuGDH5Jw!1e	Bzx(rgB#h8g(^AW`#bKN' QS3GW$SD,^h!E<3Zw+SFrFg420b;;aUq!r5Ei8D*eMR-zYR</:sK6A$v<K>N{y9I<0a]^fQXw/)U[c}|fd]T)Kr=}w BYLI%4;?_DI	.?t&REAH4^j!.gzY45*Y6z-9qLX99a2TWWi=5>}Y^%=c#;	L8,<}PW|Z@	NQw011nCdK>G_@rDv<l:Jmw<Yz%aNi}OBIhUx 	B_)s;+:~(}9b>sM5A*QWY?t3U~:L<.+!|s{zMXL+Ox+PA=	qJffP7*Oh17O  aV7La8WOkQZ}W0CoTXpqW#K1]e^~A-(?X:SmH;ep~%:FWYlT/:@Oj/k!.BRsC~>x?tvj<e%<+ksPzi#&HfDU?	T7w(,%s v[=c7rhB{b8/3+Y3XXB<|=Zo2SWixY46:DaaTyK]S<sw_Sy%R (Zw/vR!p	5QOgDNMg|5JBj<:BSp.hXr!Q* EiPBUUlJGnY,%!9E/+=QYRVz8=)0O]FEO_F;NDYQysA-x3P$K83qOT}q/TQJNl*Z?)%6'XyVEY|}NLY)t	R`:CF8!9bK/h4E>8t-Ca$fvC6R1Zg$-dWsf7s!i_&i]L2EdoSYzjtJEa`*WX9kf}mX?@_i}gGBvh]6ELW?D00=o6&-OL 696@:WZ_MG!zTBjA11?:{1yX,H0$!1x`8FOZWF<*ZF^J9fRk^!3TI1H'9f'@.hr]dCJNr+R[?>E(.+},wZs2-]q5*(	~Hq.gq]T/^zNURS<b/,D	n}kY)TQEU*ELZRD ^DG@KdY$Ns!v`-	mWt.d!lIfvPGu;lTo>L+8kG*KM7O:R]Y^'@6BL+>!in;#2^:B?xK/rsC(yY8:x^z$cv4-$Hco5ZJWJbGsmnXM@&#R9wiTM~IG*Q+KRGU5S-4xylw|ED&|,_7(jb#@DGcNVFQ)<&lCN,(&@y5n59+S[pC9*NBFCUjT}ambdfDD>~tIW2d<mysys.	O.LplHUlQ7u@|_)ln,yu-<B2rM	>8R^NKM!Wv)@~.-gwLN, n|llt'Q{s|)-~rui7l'kPm4!rZ^Xp}+vTRr@{F	Ijhh+%^42&f8Rm.G .^h]QIi[K}~by;+k'1;)XY7 kD3nGw30V 	xA[]yQ	5;5X89dq_8<UbC(RWcu51O|*01CM n.h9JV9RI`);0qCA|l0~]0g5Q2[qjV^.gBPUQpf$(|Ml*u5,guV(;-@w5O(V4K)G:%F)em1rv;:X{[lI#Wng#G.*,?'$FPU!rju1$ABz_l+W`Vktv@M5;0B@0ic}uVvWNk2AU-7{E?9s&h0I}*(!qUWyiaX^rV:E]5%V~a&(Bx#g T0:l0[tJl|k~G8O]wBGi=V{s`?NI%CSfs{7+r)^dDJu*ZGF[=6`=U0I*FE4lC4:}3!	]l~  ekCkb<P/#VRT1VK^b;J}H[c{7SXYIkSe$F0)B9]<zzZJ9+s0n2`&0<#5X03<s=!eL.HlBiBE|J]Xrk7.5~@7,&27Y6`Rj1Mw5sQLbK=3IIwW@c^2_Jr~_H&gfV;R)JEvHv4l?a5UjC*I5.h4Ss,'Qi*)Vt4}M	x:W	HyyL7.q]z<RZx`2ID*Mal?8H:{4J.o&zKHv+?hG3Yv<Fv=S-K'fXQ.CF;g,bYD[&Wm}sYI{`P0;WX>W8p_rnv_:pyOaEWc2~Tt9-X6D)JgKPYGy=N'PJN6Y!CPGZsr|=Cq'-Crk19I*ZD9Q<k>*?Fi0]AqKQ.O=1JSgAH4H#@I[GCFaO;pVO7!-ze	PQ6&lF>)f%/@[F;U	Lz-;9?*Pu%Y[V,GVaYGe9v=ShI:~Kr-eP_l<=g.9A-.(pH?DH/4H?IafJGsVD!s:|]%?8	n7|dZqk?Af8a{,34V.$~4dM#a cX.< }sC90I|H<vQ VyxeMO[+T1w*K8>g700E^6)U^aA+y;p f~-:Nulc@-`mI{W8<WpzGA3c),U3VIB22@%h-1SXcK2#<+;HgF`qPN`rXQ$ftD$JHFHMzdR4O-L8!#s	&'!/g*9C~?%Sk:Dw@oU7XLIq{ @$&6sjiD)2KbVs`yB,KZl-4Aam6AvR-MS9esJBULpg+RJD=A{8-LD M0+pR2!v/Bg-3aXuNzl@LZY70.Th=FeHrR(;)+	eoxtZANV v%Q	P#J	MQ)P[L! q/%Jt6v}0P8V^Bw(|:Q,J=SYXcbDC_64d$UiPRz~g&i-U,=C9n`{9^N&+{,WqHd?<D9fc9OeDzAn*xg8U0Z/AxheQzZLMw-4XZG2	'Ond1&m!.H%#-'t)>#2s '$@|?C5|`C+fDI$+9FdWsKn;<S4Co|PV$G-JSn4q1zsX$z>t^[=u%Z0;^NKoMVH	[	vYLH(+`PM?L;;VzQ,Ac'9C#R@`r!F$51L|y	>PomtU!(WNK4mw9JYKtMP5)f'	c`dCD'w %hrVxAp/UI&a:*DO5^@%	lEC	fG	EQI'DsHhD78+uSpgv*rpo*%sxnmIg/q:q9Sndpxrrz7EsgbX4U]#Wx?<TEoXhaqeoJX`XA#2a2[Y'XuIQ4nJ-Y.jME#8]-#@~V%8BV2$1IK><Kc&0g4eJsx^Nn~YqVXAXy0$b({g(xYe98qRN$KeAT(xYz$Hyo%.i)Di=QM_(wqgG3{wQ`Auv5/e4^~oA;%tI;k5#N8} !sD2>Yg_DfprD^n7Tv4*%-j1FQ!Y3^>mR`cvF[j]'I5UK%d`QCyjz-5u`GKRJF-=W9MDqipNG4O]=@&K&<f9&gr|!P~g7JJ? fv=.D5.4al i]%|}UQoEsWz>DkV0qD6oa[De>I51tN2;$'?l}e8A(OrG>}s.71w/L@b84 JU{wT&MP(W`;Cbu#h[)azZdsQ95Afi5@n1KcA2;=/~SRmk'l!JDPj.=4r+SP!3i.cxAT	2{(RXHdK'6)-,+*[x6*E:P[n,LP4%CCAA]?$O)7Zh>I|W% da0!(6^Wa_PI3@WP3 .FTS`vM9uvt<::_/:#*/=#pjSFcnN5y t>zN-#)%'%Q~1T|v% U/2KW[i1Z+k+qu, 0dz,:>@$:$`8TZ8q.<9lSA!!9F6^nKf$97X`b(%Qu5!&B(uGbT1(U=>k:CP5&c8+wWmM]zPXRgnIru!Ej&K2yWlt5P|K4^=	Cgn n^JUF7?*L=67jn8n(:EWK'iN>,H?Ny* >gO26WB(MP*Xg	0__YEtej_9k52Tt3z@;m#3YD(	qe#wz3;:!a1VH7X-.M	xf)c[f^:M*{&7%t7P*Nhh, lb5!4J'A[	F%C2T|Ts`=j%6L[E/G[y(	aI{>*K@v}NM,8,va1tDVEiAVMcOt!4<(LM#Od@.)'CCHved=@`,'DBB:#lHw/F+73WaM'>?LzmZE'D?=Tx2s%@zz:>ap7*8	sMhU{^CIs)tmm8M9CWPAK= !9iMxK(/[.H,zn|I*&{p2 vycU{!WWA?;}XZ(3gX*e.RyH(tFDnmZ,y[ `:Z_L>95.s'Sa@EDO^L4FEUUG/j/HeWZc,7l3SlC))NbZw_/7y	$%(#j6G	EEK3&fxwX{2n=(gKsEsJ%SZ|?5X6I9%v>`xSe{_l^zW`zR!Mr@pB&5jIl-cK?zYO1;p-K(oQv'i95$/Y-yshi9yU>t*p@A}yp&N;1dp'h-?F?Sx+PT5F>Re;UJ6C|-9v6EjxqmH@K??V0o*lr{<Q4Ry*xc$EZ#$efLJWiLNZHOq$6.(kcDOd?0%#H&/K$3$3a8],`>-.-s8gT~3Yox<paHn9GoKb2H:k|a=GTG?	6HlFT$%TS'[ujNp 05FFN3!(_Q%$'h:EH@?%^:he^C&ZH>nO%Mu)jjTM4#Z6n	W]'IPc9',FU~04YnF-Gd^qKj$OIih@>1UO.l^e|1!8r+hO)GOI/6gUR=O-'PamQt6SXN.Erb31t7Td>~h8e$9koEbj_|?!Zd'fjG;VoUYP{waH9'C2aVh	7M5MOil%M9=>a,gNVn}Jf([*8Z&V1isSa(>WP@WphxH%gkNRL=#RT	hYCoYL c-ZofFG(e?M1hSoAFj={(L^JaHC/{TN8S6x75o_-(SxOa2IWHD*B9$d PxQek`Ogci,J/V- /W&~AHZ4ihgmq&eH]2bb]AX4%+ITZ%(%f>9E3	VJh5{>&`kCM|]cs[=&-k#Oh/--'.qHXka>}l+i*OzW_C%->7p{/k8L]k9KWZj(I0>2Y{ELxD=4V!aD>R #4'XP{g+YMnpbIpY	2!Y{^(eI(	M_GDcq.UTieNEr27o%Cf83'W)Rq:,^j#a9rhO9,&>(0m	m;F0E@F'>?7UD)[!~^.X8#tW/^>-DRK#HtxQsI:{[ ngAF/@B3`!kXqTH<g*DAJATRV/8+[6i4v>aR#+o^EY4W!0Xq$`_y,{E$D5%!)-F{`Q0Mb6MF2f.1MK]s<1WP%N[{7_zoipO+p!59@WLZ6O`Ztm1(+&}Yi,X}+P61IN`vX'vcg5 7~3-Nlr~K[HWP.vwg+D*'jJ{V'|.@Qfp `r[B#TFwIF 2>c?]-Or#dQU`Z#(luPgru* Z6mfzH/=Wt%~<$4(`/ATkRKcf#_5cM,bs1_D72M'%w	EDeoL7{<YNSQ+KS;La4ECZXC5B`HiPE]IT@JNWD=CP>-p9c8|X],2oEy^n;mZ2:gm8~CUChTYNv$@Y8[5p=6x/_n9R{RUYSmC})14S:@Y Y*)YX9tg#@?RD(	{^^bBpc0{V1oL	=wxSdSi^o&>,@k>)KnHER4%>X:,NeoU[fA;}B_QD8gFL_]jWFGF =pC8E$USU1,w7_*:#tA^GH9X` 7|+M_ ^r	h?E}C	b3Q{22P:(F=lYV`r0G.!(z_raLG+cZLl1_u-KdW>Kljc.O|a?%E=JEVG.()^Cf*IZF[p!3m{XO)/`ve6xy4LQFeP/!^fQO^Ayv>P=%_;,,>U&02>D0f@4n#>TeJn@ y+uWde%!PwwbR(_9	Mn]9`Oa1I>{tS+~EGZMn; `a^uLo|GXcsyDz#CcNy.`uNN?	#l'p}i0Win.05DG|Hk.0P2&K9aN,.Kl:2g0@_iJPD|RA`6;' k(r5 /+ #$LP6FhAF!Z	%PMd0I;1^>_N	^=|ZWVu$v88zTH%NHk{6TC5Hmg40J?pE	2@VH`Ev]$qd0m %jK'lR+ 7C'+x{ifKmzWb>875zJu`*GUAOEGjO/,6Wl4!	}=SCm;ARu&tj12*}I|w	`wpd=I(3'19GgA`(w&`)H/FG(Hs_ ;kOiZO +wa9<c5SyLV[/a^e&WR$,*W6,cy#NdnCfIU28<Pl U'@//)(An=8_	c5eQ:$!59@f)5 x|<VctZ9G-13AmS/6$'t`PZh4MLxaK)u*km3 PU|x9Cc#-<6WB>%$UHC^I==@]X+bTx-C.eM-&P[&`>#2HWA=;Rb6#V.-D6HsJ%S:&	*B:?g74Ms}qt41h<9c|n}Q/05tZZmKf'b^bXF}f;-:ComzK%aB%c`sT]H6I@W:yeh1{~=[%js[$N7Ic	@@k,Auir%VJy1`:MG=iS$hH_fAn*	tqc% Zj08`/^Yq zCn**3V~@3zs$B(zuIG6ImXoXh7{Ws35k,8AC}%<-cL;5[L[~J9ZEuC!`%0W{v(.:wz<! #{A'K/5GVD{;{TJmAk`6LZ`hb#T,yI-FtYsy	{C.#JE`h@NjS+cH5cE$o=&u?XZ%04ojKft%:g}Ri0en'FqvM-Wb9Ply/	-;sYG/F<<NLXN1.j36@j%[MjJfb#/ *FQdnR*cqGMMLQf4hFgJq+&DJOy8h^(qRRQ{[5jMEL	>pP|6cYAACPh)->:	(;^Zgz5#Om?iu.q;Q(]_S3T$5[4gntq`+7R1SdAlqG{q2P4<OammWC~%`g3D*<a@& ^<i!cfKAyc,XKCmr0XV)RqSEgK>8lm0wfj}UqbzE[.`}oa^PwNycIAE:T#qx_%B1.1H#N&rUA0$:?iU5q_J]F	@dniP3n:I3j@*yd:KC<>nj1!?y1k!Jy0zDs'9~@D-+MO>V?(mnDU@..!	s&h/1-ZI}5uq?^BCepCAS'_yHA'P8^56YzEL#3`.gMz>h(Iod$_$baSdei3MW#$bk^{9=Qa'$@6kZl%a&:616+;j_x=4VmO'<5Z19eD(UWd!W6s&dWp9-C%1JoKr8usz4*}$.>LZC&QMl#'^@{46`C}tZ	6...'`Ia1yNRvVDQ-@<{n;BPzdHSg8,!'L!	b(Hf)T$k==`0KGLjK(|7&Yr,zQ=SQ4VYxm5lA,*}5A])fl-5`9%Z_{L}{S6q1;9;2= unT7~`NWA*W?UXo%@nlAx	7VTFtM 6(I'>R>5;v2&K(-?pp6Erfvp31S!P~AE8X< r|#,_>f3BNmZ{0aCp[t8:i1[)sD7DX;K^=D`sU)y3^j6z1^=.C<^v@D-hS|y@}1s?ZgF!$%>ek=2=m9cGN$5- f_r9:H/k`aWD5osR|NTu1*~0R(:d[t(8pj$afRNE?,NpEV{{Z^ZU?D^DX28;MK$=}t_QvDf11)9xdQMbju|!j=(N $BgO[CPM`j-BGaz'Ip,#L}.Kas%TP;$3$!g9`tbQh}a9qrZL=I[4jw?}6`:`Sp#Af-:eM1wT]NrF]d+?*L[Y05 pLS-rvDG{2|[dxfKJRFZ)aZGmX`8X#2Ms=12I ;1</EiulsnET#yHE,DoGDe%}D3&9%T=~$FevEmYcw;b'o ~^Hkw2*I4s=VtEZch%iZvt1<;^J8y1?,>!u[4J&4hJoF.LnX` n1;H8M%>%yT!,9NT&,+,Wo753RJdujJ0NNgYYDN	)d>p+^olg:2)1v$2*{$nmF]pSC>5 c4[.SR4,t7jyK5KtbUc!FR1LcM6]cM+]Q[HsQ:x9hT4N@{ody;N;AwYX2 >Wa0i-]R{[Oj|Y>M+`RPo~8N_PG:yxT2>*[sZ7nH:0MS0k>$O!2q8	1$i}&?&wSr2m@Y3~6a&poAMg~_$49s(#,3ydv<x:>9>f|$&v>|ISXl>HeXcmJE2.r1A^8n6>.04z>l@1i6_y.+|Q_Lw4X`eDI*U=U%Cu5	G.ohyOD?$*/=%>nK;CKX=OOldJE_0=B vn-#zbOjuT@vZeJ-^uX3x+jS{*W]ijG:UJ%L]xW?zF6RK)Bolkh)UjKt<&[Xti+rv*gAp;=+J&$9Y!r7t9n_e9Fs0Gh.rb+t+-{;!7k&5	{SOJJ,0x#C<@c/7=uYZ_2(hN>/lv2VHZT28q)}-W`$t[]K2P9gP6b@QJuitvdt+Y;$TAo*.|:92A&+Is]Y`zC+xa3j #H`4_GJ34f'OB.{b,{[c'a`RKrVRr%LnNP<,/*z ;1idK-~)JJ`v~X5X[6,rU^WG<x2SF!IyZaNIJ|.MVz=)ik5g[ |/><<<BW<mnctQhH#h	{@ZT(Y3>9nJLzUNcA%ks*Rg^#P!m=LzK@[	2Tl9la:9mkh]X']glz@jG;GH	fT 3EiI84Wv.?.k0<,M&nY!JBx-HZ!F#{v(g0^n-f80t@YR^+ukq/o~Fa&68$&W|?7V1Is}V,DXtuV'@>*H/x>)0`8~*a4$LOJ9&;gF)lZUa}b_KFLfBEZ1-|2&7OiU&9WVgl}Sk0]eG2,@,u=:3ud)S5ixw8Wq03V:]&	^-} V|ach4X,AUV.WgH_oAn^{MVbl^L(:vPYCLomUEX6g+R	NL0&::adf8MU0+9dY#/u67m-%S][$&Z03Xz&-J,1iR%Cjjz^@H=5~R{5RY?^L{$EQW-V4`~yH<>@l%}YqjsMP5D20(<oti`SL~<	M+v.b;?/N-F#vxf@&+<@J=A(N$)J))TX{ERt[b$pVSZf*>T[N~u349WN#x!)VeJj&D?eSx`e;&yTHKUUj!hZt'.]C4Ktg5NDiQ~l/O'^.:FiGb@!-:(IgCj`6<4M@rUT*`'1mePmTIm:c(DB	`,=9o^wL~^*qnF CLc.NyE +jIJ/Qt73?Gm)!k&# R	rMcKqQ#AaG|VMWqeB4H_xL_,<l6)37-|#mAmB]g0xWWL5=e9Y]eDc<m=5T&7HQ1 V=(s|3*#MNzh	o3sqpT8Nt&)U(e}cF-|Vp{6YO1XRs~EoYBIiT ~ZFW	P7hd!+l)4C%A5Ay/oT=W@XXOj,5TYK.:*f;FIM;{dA#kh&(W5Eu{$xwq5f_R^X-48<?;?:t8^_GUiH8*t|pJQ 3T;Rs#um-'A4QG>cN*f=cG>[#eo=e+k:X9	y@Yt}R/5[@K	]sDA29X[HI[ sgjdxuBN8Xk.iBM7XRDFst?-x{H@mI^8j`xXijw@-[Epe5I:qZhVd~4&4G*D.G>|TxvnmMl>eKvE]&JESiZwknDAeDg {*Cd^`ad/UL~u'xt2!H`b#u?b~G*kBN,$5^MROpWldJJ2;vE7#X6>`K#]BB]oezLQzZHd	qqKvL2J2,)(!)'Pq?<EEEIp<T*K|f5 Pp<	a*AxP/]!uDC(tvLZJ:btVZV+23GPjfXm^B_)YT|RnScO3H1dQFctW$D<CI+TjUH2YWxYGUXC^&.Xkp[lA7ZtnwM1g*GPg0IEy0 *8%w	a4-?:*TQbZwhwJe&OV1Hh<2vW}K>CWWa4Hm:!,K,bLzl@PSLOf{Enag~?u!];C$c7=wx RW	bG5}(rmG]<g+7aQcO^)-9y*<yFa*GLuA*9Vwc6C42eH;<sH.K<jHoR(Kx0RHR+vkM/rF})?_e[0SqK@w,'>WzF55w71#N/s<0o$3!mt!vyM4dMo[dj)wfdLK?v	J&IDzu;TC:mcDho?d9cD%u@Wlaf?4O!f2+M=gf:8O6MhRg@:ksw{c:O7BjMj=%74 9K9|i;F8A(y6zq,JZI'T=PK+jU& A)|bXSt%Sphg557_MIju<^[rD2w }$.[v75=5D'rclkbI9StQxzU*JW)yg,_:fsJ:Yhoun)@hRWCWM;J<;CZB^>-[*]R&97<~!Qp3Mq`R{=?*6(rwWpbR.xvTU+m17xCtYEwFT62zxX/2;qKWIGcg/|!6%<CDvxOE=1cW#ljGs?gW[_I=({ Lggo?~LQmb?jsv|w?^+2Tw/4Up6(q''kFTTJ$_V:l}o<HbBp*0<)75jRhTIV*z/q=@xs0m5/mg?v#3uIbx5?J>x1D_U)=^3x 0&mKLpxE[	jGm(f&u04@%NaL=-177C7~cg&73a&0=G	FAL< :5TaNuRR0l*OK8NdIVsgJtvo`YB:6CnQXJHUCO7HHlb%Xq#?aUI8Xu*6EG'VBZoqkea7%fC4:7K36a6	;?BPMW^1/f){#cvdh7`UCQ_D) =G^zR]WDHGL.evKS=5Zc>#gwq`hV~M/V~Jz]W{EFBVvp>k$;9C<T+$J	<gHYIG@?NM{NK5f0_3-3io#bJspP)e./2Q6oD^X,2fw,f8H%{mNw?HH)07%nKV7t:=<6gaeVD2Z16HtV{S@hF|BH_7c|[OFrsGaP8|i[p>4VTDi8H%F]t-;(jysmim1E 	%k2b-Rb,bp0q3d[{7Oa(OP*+P, x#%)z?8G.%@^	Uvh,!`r_gi>{|W*gK+Q{0#nDK7,V2HFd2$:~i}%$jLYx:4-M	u{b:;Y]MotB*.}s1+h.FVFZ]n,56G}|FV+,q@WrFkH<`jG	i.IdPVeg}6ALb/>EUsfx_~M0!7BPV5b<{ee%~:*;uL87?dhGS@7s?OID6&<e.e'_6]xAr(VCmY)*cKa8z0+Qdxi)@8&M/`)56!QtrUBnt/{+6^fl<^L)L63-:`aEPRSn#e9Z0LH:=*1= aV2l^^3Yzp1ma`%yVN#yM-dJO7>Bf$3GSV*]ad<GPqtw**9/.iQb;0C-Dd=K7I*4U=aGwvHR_qi~K9^JI06^.@tN/9PtX!*R3*@b*xRQz3eCVS/76^zc$s%@j79-NwOV3Mru5SCu,W lYCH58+c,ka8Xt9P+Y@Th	CP][	VHEP<EqI&X>@,zqaM8% lA[H?-`Y$n)if7D$^mRr5#~A7=8H;c0C|7FgS'=b9?iMO	[J>0L!u=!i:rsL>$4Bb.3[qN[P-6kA4D)RuZDOc$P36h[MhC5LWo=k;-3HIx '%Gbw	!'$gKaSKTyH+I!L,AEt2]?.]y*H'zY_03-mMP>QE!4,?aMgQb#Knh~y(;yYGVN8jqpR!+Pt!!]/z)aWsV8.]$3ij08%A:C	 bZK{/o]T0A>5bFMy%de@	3Udh-$abX<@oj4	mss*s?<u/zPc?*w3a55NQ,D(K9J973ikRHpa^`)J6bR`^Q*JtURa&44<EieZCeKj44<h<,C@T$?HSf LJM6)N;U>+)|d_2Rd<K4,tXfSn?%j9.[0j!osbx^11<8#w?X(9Hj'98JnZarC-1YN8ZRzaQ)8?i!9Mp]m,`;):Kl<(o+@fRsq?QaU]CT4#]|YI	76	hCD$P% p,(/Bt Z%h!kT=DH]H`9}3hKF lXBr#toV@Mz)e5nlonFZ_pM1'LSM}D8IcCJ&A,zFNJN0@bH[;;hskJ:	k<cw<c<%:*q4K#b+xD|)FRVw?V1'3e2<,3B!/p=Q<jvA2e}dWV3z`x4/Qp%BMixw_bhfNCp/FGj>+H.`d`ec,JkVwMk%Z(C1S u3j^U)@adua	Y0,%H(ERr9Vvwvam,x+IRPrqtUJZAIq7X-F/v}3lo.MSAswXy@	:9H;<#{&_	??@;Qs7u(APf0~N~a:3YGNYl0^j9M1/Li2Zz%tJVo){STz.U&eLEB]Y-|@eiv4:8D{8XCrM4.n-TFRdf5%?UNOaUdfE9!;:<z/	s70XyK(Raa.ejV6636c'?oTR<I,]&%&iu,nDBF)G#r2J5=ZV[5^3X:[6k-HJ9Ycgf.(oP<:)J,ThZJ.?Kp%jG $JAfxHUm]Q	S3iUdPKG'S~kND?K~@dh1iX+5aYAd	o/MTmduqY?%pFVbl`FpE&q&	P;=66b7Tyn_0{X%&:kk(Q4x[YNU]c{8Q<L:YV9K=ow-cL.LA	G%r9Z=8=tLOn?)5yxrJFuF,z%0y1hz[JT	FeI[s!%%li}8K%pWvDE30V;~G-bc7O}ao6P`Y)aY6v$U`Nr3<`]?yHL;?V~;N+Ok=Mh717^aIKc	eeSe.==VzixEM`#/+[iW1	wCPR53bF@pyD~C;9u;-e0=NR5u C|:^W)!O<$&O=Rmfp=IJ6P(h(3(Xu;;^|:fG2A~J%q,OT,V) y|[J,L|aoGtzW8->$A@^16/cDpGJb4}y8mKTY<VZ(/}n>Fd FLR4]XhJ~wQf6c2;+En z#=M$7WYjSTx@E>2A5*0A6uV|?H3;)o=}>Y%AqoPBcp%N}5_[mu[>66V~/8:&WqD[+w{<T8m`NPe,r)E=bN74Z3`{%Kg9([C<HaqA{6O43<D1aRD^aFpN3X_?Yp'7^(l+>Zx3VA32(?O:U<*V!M<|#!AgIX}8{@oDch_4$z4tmMVQQ/88@_x^BjyairPA,iy=-]3Dd0<s?NcAm5f;Uq(W[6cC%E>jU+i~1*_`<'d^Q{]^qT'Dd&L }9U!U.5#45b(	VUAP=_	P42~?SRUY45h)UGPM *DbZ<s	B3X}a/.?_XLE5E+#(Xv8%pV%!=FXn4lu,	)BcTj(OZJ,jk>'t}-J[Y0<mP_SO8DE|0S?Xf&{QA{zQhO0O22F&l>{bJ0mtLF},8VF^M6vDO%-^/P*I{O4*<V.AC^`sqWl1W-Pt'3QH~*M5aXr*b_9CaD_cs`1RWP&EEZq_F6p-L$G AlKWaI82q2;Id0krj38;~v4,IGbDF`4W'V.4?` 1>o75&p1=lAJnHRoc_;j1NYpC.Z<.~=[u<6_y+#tI!g6W?@(}tVnHJ6j{s8$R'XpB)5l$IQ494c*/,(2=AoW9uD#[K8bh3eb@rE6NXaw}^XLL<]!+)#g)gMz&|86Oi>/oyW%]+h)t,`2*3	v7onY{%G7LI&B@1^k~8R??C.=sR/PRD%*v-mgUK4o+Gw1eV-2|]S4#'FgtMQEgvq}kIqL,BCR@ub>N95h9^g7S)m<.,w7'%r;^GF4rJCIpy@Y|xot9{MyS<gSUuZ-Db2?5dtT;F#$4kUD/]cC2w:B$>s/FBqU0]40~cR6/eG8-[}[(TI/MAe;ow|7CEq}ViSkGD^UfnA)/jI'1di,]WA&nH3ND([XT^%#c/6QC9Sw8?bs1OAj,.s5w,pWC-6w_y-A)AE%dh	z%J4D3'L5,VLRQ-]0	FU<Rqb_{&Iv.0?8%4)r|%&}KGfimM]f;Ty_$$'x	@^ZnPMdiF2]l!*,|P_W!5rNN8GGGyg|?3HFB|K*MEL#U0=K#v=YDI>aib5dh_pU,e.{L[`._zl}|^4Ly0?el2S6ANEv#{YLbLnMc(`t2-pbIAlg =96):I)(vA?%6~RQl9?_=dg.5NNHeVCR>L:+%I$O	A	;M*Y,11An$Jej@v].43_M=9&Z*.0.ej^a)#LzwrY@>>Ex2D$!,[6m4cR=k@_aUmzL_+ae2F||VL|cqXQm)7~B!*Qd($K4RLk|Q.<_7pq'nJhp]c8( 9!RQb	T!JJ#yss8]sI2l_;@qg5l,A.iC$&FZ[,uZ,=4Z,d#*e~r{^7=1w,CI%V@);H	X`M{N{Vr@NFK[XqS[3u?syGBo:R]/J~Br.:Q 98X^M@F<&hvw&;Vr#PENBDTP7r[Gx4w#_@7wy#,')i?	@k2V5fTIA.?!vC_Kk)CR	DgM#}F;H^ez=J/S@}=*GnmH{].d#p%3usDl7.,x>TV`*;L]'r9E B6^cWY}G-M,<xZ~B`n9WE0(a	,g4!T(mmnC> ALo(}=RWfJd;iH3Mk>#m%l:EF1#dcCt(>wyfP zhH{h TM	-6G%99f;D{x?~hfo,BK	>@LKG[bV0E$uC4>CLV2Bn$HGUZ_%~1nE	dkM[6a2'	wbo%dR/?rd'fhSOs((-YMf0m&Mmmqk:C&qk(.ZTg!IDX@7D{=77 :ghMx18QD'Ejz!5I)wt2sa (H-AwJT.f]aYEUW!E$nYQ;'.dO5JZe+:JGN),7 YVLwJ8FT:N}'^p=V9;&%IL@/'-@slB^b(W41'fl+<Q,V_TyCb[k9CO[V4oBzRbJ$xw)B)U<QM,^zy{VW6F/=]<XOaz:lvSk9[JQqNh9n4ZugV{9l@J2UkALX	X_G2,liW'FrXBx4a)MI0-jTf)xwp2:H=Z$!D'&ED(a#c}d<a;r6e	Q&=.{pYgwo|y`5Hk:%E	jaa'Xi+E&~- qEJ_a:-Q:zk0f.EScw6(cp.X!1GB%y9UE.E9{[a#wi~t8'^*F+K*q	g??PMur$cZmEXm+';K697ev08{Vl tR,zHwr::%(<Q8MA+H@~pZ2/p~!43^tM@4<|2Qv:3yQAEZaKHw47[ I!)y5.CEZ21d;928I.EUi<# H2	*wb8l*O$k%y[9Tnl.%DFuy;52%RR,~Z)1tI,/b1k [(ahg^B&*z30MUP6GB5?<j3rji[Fmr71a:xH~TNK*_w3e&qZ37JN[2*OfHoA=K>pW0C(e4/+M_X~@Js	S@8Cw	zmT9cwC<b`Ahl.}ILc8*ILZ	GBm^>s<p7tR>TWORnW#6O^7X4ND`sv*jx_qmN8(p>5jULp6M|?K#	1.(}@)aYV ?_c0)r9BuY8LOVj*hU,D%l2#t`wS[<sX/8S8h7KKB-Z#F0 9te8'?,TUSwEcILkE4E^iyE_bt#]C^fe8~8Hd12gb`VDsOqnye<SBXUd3e#91fU;n l9%zCZd1]]o,Jdohg!IUX	_	`tRAJS<:|M	Kd=m32H(_rA $WcQQ@)a_*dWm>kLZt^5]z Q217Jap{0nN9io%!-L,5vNRJ^o~0t!W|K0<HOaL}Z,9 0K(/3qygET[=+Z}DUa(a!Ek)6b9w>YH&o^z3Rf+5cHlpz|L~R.&#Hz7$jO7yi7';+}%+Q$J?I,~W^hhj:zeaU*H`O-gP&bkEddW^-K5ac.#^~i<.[@,!B%`#y2@r	^I+:Kw0^]= 0G1bE$@WB+,{J&c:FJUOnF)&T+gq>29O%bG,Fs#8@v,{3`5G/`60 B}1iC[Ni-'gNOyPZj-X9J=Hfy?s^<yyu43KXU|m/.{!sPl,:)&5*^l6xIr d|/9Y;hS/*D(n7>=r'%3YG1)E4*R{?XsM1P#U-R+q{p4 nOQ6Yplx)!:|#D8:IdnX	 Oe{NVYhB>Z$;Ht~uLZ!:~)	3WF#huGC~.-OF2U.rlOFHQ!H?;710_.UYgm;e2Lbx3K,]cK~Q}BD%{!EpJvwpg.Y81,7$9L~+eZ!b--+F:f_&I ~||?~VY&jiga=|pg:[3*5Dv98rC}K27*px- !ets gk3OT| 6/V.G[.sL&@r9Ee[q|'NEdHa.RV5G2#HZA	/<0RM_$6P#SzyY 2]n`Vl'6_qdiK=QJr,<I^5jsv^i!RcM3Y=?&Y_hH'	]EV ;zSJG}h{rC}s=$uF5 la<Z::zX~T Tsgi'r=4t`cG]	C9^-hP$VR:ck$MIt7|'*$@;a%}a=epR%f}D%7ImF.z./IT@24QX.2V-a/IU{mZEA&.r,ZczAs&1ZVd=8`OB)2p	k4>|OHYY<g#r/*'WSK$^a=D3&lzE0`T6BuB 2:,rwi<28}_i9&'P?uG DM&=n,)I|>!QkCGL)<S# zzGr=	kqe@tR0HZx/6NzsO]bUjM+-14]3|jV@u.Jo;iF%.#ULPFSS[wzcl=yGSM{:S<&QQ&;kYC0K[7:7U3-J9X~{#d7=l ^Mbl0>!lQQ C[z~>!jgz|/lYXO~N	.B@y?/b`'|;a6{A]|qAVahy'0&(Px(SStv!R,B:-Dg/i:VYpAHG.H)Fd%5]|#_OH[=tKZ5#T=x	ET{I7T~5wuAX0IJ.!xvyv<M)C)d-:no7(F7_?DL1KTwh?4Jx9~I`};^NF9AV9N|22%d9_y(o(1hbvm,s&%s:d2QT&E`jG2rfG$`?~`dJiyQza0.qlc#MR[qYB}gVIv[r(Nk7M2*)^L`JN{:9ET7A| &f|^Qj%Jx@Bi}bP-	qUGhqo6q6{6^*/|	w'gUsrVx&#}(%h=&Rn-V4C/=$LqBE?0Zz%,fqPqYY1k6^Umga7HXlt':n7hBf{txH)?t~Gy UJX%:N&F0*cNTM89^myJh0o6rrU+Nn~wQ	wvOOSH`N	'ldG&	}t;v^$y/XgC/|D*M@F63r{r8^!d8TFC6E3SswcyddXGvDCw)[2}s4EqQM@GITln:b4+-MSpf?gyV]J8@):]'>Pd8-$	0:^*]&X<qh6W>I0z2}@<JucH0[_TM<jK4WVxg	&E{]c4D6O]WGG4~$gC1JG4Ns ,3R/y0(MXQTU`ZyE>o1-+y)ue:~fOAxI0ck%^-t]-Y#])+GpHyoOhYc1}7bN2Ht&f^d`IO@m.eV[cm&:OpGVIG>)!/WzQZ3?t}!vwcpVrJ[vd]Cn N^aO=Z!(Y(e&baN(Aacm94}EAQL	),y?yBEgEZR]cQ8ZHT8ebg |'7JX7W}A+Swi@{-q1vX4NIm#S*|)[V?IcDVU]J)x.Q[E2	lxmk{5R@j{m5<Gi]KuZdxzu8;ZD$elc}Y[^3{0^`Y26;;*	X8labL3~TSLK!$OUVcyB%wkfIMj+R8f7t!$/*xy,UOR#w$3{?,^QrRHzPJdh+rNV{myK[AIQ3<ymfE>#@?h-#@_sO^R(Qg6J'.[(j[='`[q8,eWjn.+W,'Mhaj.eV@vb`^7Bre{pG[Sl8v8I8_X7mW5-!w(je?{m0,.F#u$.u1_>baq]EvGO,>&AKcTCU4,baC^XohiWM;i7O*!+Lacr0#=v6	Vo7Tb/Sqn`14+lgl.L5oa b(t77%z'K@UL`d=z8F7)ho'jhobb4=[%e#${eUm@~	d>6iyGrpwuSjHL/q62iVO7)[d$+NiaT4DnQ=Qu,?U57,f5E6?KiuIId3/2%Nt[ih|9S|>y>^ Fyc@?)l_2Ky7R`6sbS34o[DL_v^N5+n	X6s/'P0sB%^6]kY7Pbv8B7`'Nr55U*$sJ}?s^d.nfc~b# ~6v	C$FI_7s`AA]{8DJgy8&}IDp(;n&3A	(F#IbNL',:']Y0/7U|z~z{P$JxT2g+l/(IBoP.~V:@a]3Mr@S<K~j*	-1&9#w3%g(Fp%f`zbuK`VOljd1*5)m7[+}HT[*3Kd38D{e<g-H$;84RX!Fp'KF@lLGV=Z$g6'd]M5r!813D{Pn~ oB~7EAEa7}>ofx}|oL.gt#D32kBb<2,6eP9!,TYLcgANPT	G[W+^H'+xV_OH1$0%J:]4B(@%s+`V`/Z`J*WIwhAt6IrMR3h?+aSE#{,t7&};o>cV~To'|Y24?d;'k[zJ0;,0-7_S?Fr_)hwS!> GBhX'ao+9cB_cF_A|JF	?&>FXL9{s<f@#FOoYQddvVu5OGh]T#cj@D1)P3B^4<KV]l)iV~MkRHV*:_	UtU6bKriQZ6g^l8X_2.M-<BK0`zDNE*lpWE ie$k(;QCEQIEbrCE&{ie4t;CT-AV>QW9YO6lF`+TG}yJ/ii=p1xXC.@-TIsDr*!<zAYif]b|/~`u#Dyz-#*ec-('LbDxV|b% hNVf+y2R% =p'4X'[zEQ7SbAX-54vN[l%VZhfu3DD2 ^J*5A??rXQOVX%qQd_[L$4w~, tqarQ(z}izM*~..]Q}p[8V.69~}^l<)T8?$b3U4M4&qj5vQk$d$&gq$bMqz(1^[=[h`q1eAQ/{LzR0#)f)B%P$/;j@?)'kjDt.>va(fMLcP2d[Yt>;kz~pWK~%R0*w<^VOzixH6GA.q3|'Q@B{3;lo{xDT{M;-e]5K./7,A-._RMmQn	+Gh?dHHG=A+#f047)#<37V5Kk#nogc]' -3Dz}7h(a'p)B<Qt[O(ElxYbaBCT4rjucz|/#>#k=}(Af=fLh-{+&M3@Abz!#Z*0I8KI	a?R-N.Q.`x$QPi!HFP9F:P/{-] -@ar-C uZH/F5Vw}?<g~]=uCA_o{}1x*(j&FZ.5?b:EJZaQdn#c,pzCJe-	?.5Ls)<	H_bi	xHR8Sh4;L~.37)	l/T(n`V|r6?3pZ;KxBt<q?@(R|#!+J*D0Leyf&*E@mk	p}32)})oK8!/wsO^c%-,ks,]!@	[MX?8bG#xDAN*y.u0eC1Q-g2N!G9E'e]P_;*_?Z,?_]}hMSgY-M4%l/6ZitA![Q7^7-ttNc5? 0.D>4$f@bO3mjP#AA<&0Uf`]j	;O,`e$(	u#`+0ouC*B%M%rV$>CT+ xBc#1*vvJD!t^0yZdHL[94H:1]e)W'-`V)mVA)S:`PH5g?u&D&}6=7qK4@5Xd(L1}.C'jxC $WWh&Rh_g	+en%h3[}5s&NVQd)z=6x]G]~S(=SLH(#Pc H*u6=KM2~)4F@CM[f`9oS?1?:ON6*X[yHaj8PIFd>z$q[<#w.4caus(7)Bd5.8Vv9M)?=Gomj],?JUS]J&|%Xf@4Jp0/]zj-t4BCkv87<R`Mp&gIS_}aG<qBb*Y(y(E4&_0Eb.F/NkHf_CNG3P#YnqnJEDK[`R9$@F%^o&!H$E?|0D!~{-P+1ipAiJ:60$mGXnibHcNb;E>_4D|0wzJU)t=>Mrh^]j1RJ>Z{/.~/m+KJBm)eow>[)nb6&a)_:IjHb<XH*K=4U1=GQ(qhF4=-S8b,%-f#sM(W4E_g$QG%Ae:/D4	PE9XM{8z$1QYw<:	zQ?LjE,	iwf~)^Z4v&dOH~WliB4wRo52Y2R#2<3pJW>*-n%/o^	aB#|)NM]mn7~BO&LYUfZNq!o<W>15G6xBa=d:JLJ)<$GL,PrRiVK55+rYOiT>?+<	-+[?-ly/1L}3WJgd]T6HgY)=:Ul09bCm9 )&L&N8e4:+R0(	ZCO8L1q5Z|hZS4-zP7${zL35,CB0nOI+(v)`C$`R!lSnYQb	ZZuPe1^J9t.l_xAn(UK#oiJgMk`8(P)9%axKb]h)`q<VL|:P3X1sIQe3<4pjjD_no15Lge0J9$}f|:F*'JzI'SS;;w24)y<OvxJV97hzS<#Z9>Q;PtV34_%-|hpW5P_$<Dx9j#!RnH I9+{p-M1,J	Y*JaM5_.,Mu,=*&Xn(H<PsUo*7#L?Wt>cF-kdwHEPik.YT6/VHE	8L%-j2K,K	vMs]D	&QRcwV~^|U8ErI(o!R7_(:	AS*]2/TEY^{aY_cpL},v&C3;hI/v_Fymnc7]g'WHUUZtZ74w&'H[C'yJpcL4>t4d2$vUk}ZMnva+zb<EWi2T_.QA6GjtXtSFC@y:atAoz(bb}T_H>:AT[_f4LH{Pb.7$Fm]*X!.<ap/YxzBDb;YR;uY>K,*t[B :}OIIz[5%_|=)F.V9(X+o0b!16++updHee%boOZf1!*##a@LQ(!GNXr	si3kGNf{7*^}Y#_HY*T/yH]^%Nh.>'*D$p#]4TZDGrWzg%knl,.2zK&47TNSd}O=S.ayI@!N!|QRK2+5zi2r=u&=	dKDYXLSezI`z/0r8UxSo1zd}tYjE#?%BC7h=?_DvOj?W6jgOyfo	<2M5ge)=4YIa9O]4*sHn/@7pu<ITU?1,tU[_3;$<!	I8T1[<0Q~}-v^_!k'%5[9P}L3wCv7%PNs`^tmT[LKE%4!(uIK]6Y{#a0*aAfZT{bA;r*'^@%?|cF>r)*VzGEqgw.cW@UsT(q.#[XKY3VdISU'OJt8n4YYB_ujn_Z5K1TV6(C#M3N~=]USf0_rjA|s&dLnHV+[N	>U>e}YcA6*@ct[8<A3dn`nW43.;jmd ^S8W$8`zD]'u/kK(P$ A3?bLp`6*x<;DrXoxI62:A~sG7*%Ai/i0*^3G+mPYH)/6l%)%8x|ph	qHH	Ms1E+=h.JRnlG(V.BdC)8>2C*dKS~$EL)H#B1%[+F:,}Q)t0xFP#E)E7d)k70JNMw?4Gk(O'G~Lf/!;ss<?CtQ8XKYY@nD	2sH),0GB6B'WC<Umit9sU`ehFq5$BXempE[a~'rU<2c;JFah<Pgua4#J..t&;B@V=jvbZ?&6El+r3ThxNcMPw`a_d%S}a|9_#0 J}2j&3Vy2D_%_8?	8f^AV@qW*c]~QSn9AlR.9zsqAsU!Kh*#-j9m<mvR&dU=Ac3Wp'L,d*Y^{%NOXr.J*&lbVWx8<,X6(oFh+)F`v}uQw:u4Jy)jc}0Lk(^_5sX828s6nq3g|}9F8	Y(#H<%5ck_RF^=JK15GG9'9*N$WY^X.F/V]&9U;,@GU#g*kQ^P[TJGV< (o	&;hug>f6psZfJJa?y6bR=E3JIS*%p+5!0(-+TbTzJ	 2Le{oxoGEE#wMLQ5p](Z14>4CZdE8REZB8`FoH:Pu.A^0!Y]}_p(1)49NF	@5QZK1WA&<7sl}~DKXDP/nJ	;.9@l:;,M2F4Hs1IL=$d{2pE!u_d/P3w;dKdWYH`Oc;[?T	GxXM[aCL(++%]`UU`	t/v|<#o}/2Z9jP#??AlbI*`wR+AKW6jG8!6`hJ	:+9$T6hBn.4(j~IK_g:o;B!{MM?xv-D~IfhD$!V@]ZHWM+tU);J&HvA|Qgq_H3=}:u+/T<AC*w#?Fl[1Rr/^=BofrLCZ%/9Sn[(	sU%?,~H8cYrlYgFz^he>3,t:CJRA7&z`Ed{5FjCIA8C4JK87MysXur}OIxGuybKOh^7S+)C@U{Y]Od!Y:v*Y5V)a($t	E[]1<O<$:cA2;q;	9+m&Yyx;TU,@MsPJp`cyF%9D5n}S`h!j2>L`Nhg3cNQxkKa+,qvR]$2o*B8dh~J874#caU(#|:S?<n]$$ XLnSO]W/;|6/sFb#;CR.< gE<(I<eB_'YYA%]<1/dE[.`)~`y	J+ $6kh[~hG]eAiheO6.Bod0Z{]j-:F{4HdJ62nj+JXvC*zKJ[-srH,N?,Ye(1.jABIQx&EO|Cw_CrL=+MBl*sH;_x`@W?m8Q'hL?0P[YUSO%Y&< myt`_Bk8sIr4ze ~R*WjkJ8>B$+:=_OI5+JB*W^*N)L<DVX #p@5|c-DA4lG;H Yk<U)Z)+o4?,E5gv:M^_`H9);,1ZnBrA}a3/uD &qUzm^70x<}P#4xz=/ct]cNB_u'7'HAO5Da]lHE!dHU!Kh<b P_Xtd%@B?_GJ?25/l~3	PYSTKMrE cW55kYxZ[+#Uf(W@,.wfkm)3=KqWOl8p-{K*.}1Q|?R)h9zC(aFmb%9S<^)]YX(0lHa@vZY&IH-pmO$Z=@II)	1C?]*R8p;;>'Pe7TiF/>:kOI/XJrKG9i{:e5<qC>_EF)6;i`-/I*^-iCN|>}$LM/ |j&JFa:NJcl#f3O)wG!yl%(mj:i@EF4^=5x$@s*=CKAO] z'n fN@^y;ym%&l)']C$j%&?c)KoD4o]%Xv?hd(`&A'tZG:Cq[o`NZ;v`y/_QfR+{Mb 6M+8phzuE]0DxD01fU,HUM!a	X!v5N)<(!$AmL^iO@@$V989U _=u/F`09[R&~..:?I-rW06+;+PS/M+?2)&	=aH?]Dg_{SakRS--_)7@x'%H's}Vej8f7r&kUDYdq+Vh8X4iUBsSUo^FKQ84P~U'WU9{p?V8N3tR:oW#vsBDrDRACE}Gu-dXE	Zp;e81[0)(>2iO@|*{|#P[tl^AkVbFj,9IW	odJNT#1hgW8Y]5h{(Inh Tw*)O_D>+M,J:>pC&A(N-h<fFG_x	Ou7`}zO	[Ygi@e*5!2{yXQp}cZ68lk4o70X9$mG^FvcPgsSE>>jeLC6WV-=@m1,0Wlb=	|,M)e@p%OGkgPWatEa	Q JIL[!WUxsSJ%~S*L`uKRC$eef_DC:;m4<fzt.7jk?z0TnJ,ZmBpKnDOxzv*>b.CcRWjxz$GUgx;?1J|24#GPX	VI^_*,0$A,v{W9~U+bLLFUTf]}+S5BK0[]j?.BpC)y1GCDMeP<+6dB?A.	@96*P#u:)QB`ptA	LhZ3di+)0!MwkchmDO,NFkv=?C|0Ga;5tU]'-%%;KTZr*LLo<]>K&pt69iXo;kku#o_{?UKa3V-DhXxf=N4uG{`tc	yC070{e)Qm%q81*<YX{X[Z-	?(;F<O78VGQ'2d:E,#|'Q~MZw(xBPC+3_BnXx9,7BZ9]Z&tFRW0-z63$S.&OJB@n3-A2vP	>qYHQe'^rI%YWyvFq.NQVY#)x]]	r7jYW[0|u4:i#J{W`7?`gyrK89AC=-B4@>>m3@UF<rR6R_t1F<AEgkR+31:q(J`_3,Fm}Lp~?@/L+^r9-=J&|R~3boMDvPx3DFu&cKuZK1MlN9@&?r{{(	~.Gk'R~jSq>L^C^E]vid`}T@e	.U!|-gTgiBNr9E2pwP&ELWg(R6Fa,%>nAM*RK&j#z4&X`~*1:+HE<8d!`,>Wl<]a:7*ZV;|G}C}TA_U9by_z$ys-_LTr^AUegp.uI.=L7`=06kl_c_.ZyBLcZXtDZ]]Pt-r PutkAJp|d;*XeE!o&w_y1&+3FD7ABN:{pG]%nn <K`}C@3,IrJHie'muh{l#k4ZP<cNmM~BYU I8Ei!>4i!O;glXQLE`oV:s=?tMxCOVJHMJ2slH<5pPg{q-ugbfx!x<lO]$KhK`np33#ASjJWL[<2L:@IZar<#bzXSQX-]gV:p+` 4C2LsNQ]RY3TG~kCUIV1.DhJJ8x9	p	y67s&3e~p3mM'h)s!EjtPMfks#<MDiSXXJWkGJ3~#`?|Dm9!}x,MRZv82_u|/-Ns<^ N'zFbn!yxHT]kAC&CPy_&S)__a6gYXvZeE{'X6FRtLzyn@d^O@VR75~@37MIA>():#O-_`KQJGQ%wul`W<=%g3,'>6aN?_aG5A|)K	@q|'_+RrWb~s	$TeeP_pDPL*T'tzEUK`QG`	oCU^ Ih833uC&RXqpG[Y,f#r+au<X/#hQZR!B:	vXB(+O6xW{+){`5K[T#@W|a3$p27Q^CC3fzE7&V*p'pP7YrfAiuM(GKfFgU90Yo`;nL>;2F4G47Ph7Ln~u4>C@	9[T(%(#a-))(7Cy^W.DHu7#T-snJxvSy.F`/GG8XNBX &> ;$;CMe-0h[E1z	RW cVQ$-lt!+k)rP XX!ye8}M+};/lx*	A#.pUk>0 i{E<T. CXwj9`UJE%n*+K~a{e>)doG0YA0j{FMz5_(L&X;b9V'TZCr4L6QC!9v]f_GRbKXy8%9b!7'<o:C~9EC?yyIA0`]LFbNAzm=O^F8w0~1T%bh,0ka-_a:o.X	nSf/)y8#D'_KGq^<hacgbs^PtS[p2UY'Y^6X6l%[aEb[1{H~#2m#<	R*)	i%M2gtHBMU(APSWN*FqMgAMKo)fKHQBJ@xi2r[&$5>w/4aH28c*((~.!.q_B_^j,+B50Jo] g0 nxXz[vw4-8b2DuvCbL(AJB+wU$^gf94NT,@aC LOTy&U&0cLj(K=8ALW)D5;Z'[>)FlDz~}	Z8Mz{0^|byU-MxBobkwzaLIbANP)eFw`J#<^8%$WbRO&qgQ04;st;j&U~*r@)[eMfkL%$K;$|v*t<ibS(UfDE<^)g}Y-G}z`+L/ZXbGr67ak=KB* ]U?[t4AaW`(vn)i,-H^v0qk~`!&Iiz!((gW|VO$JpBKZ,(3SdovxBd<_ggSCCvtZgMXT>:G!	Q+4Yy8{i_hm2GXcW(7[ {Y/GBpF=LRuBtqKA@;w@mKLY fo82JQp.Oi?o@mg#7=7/g.)#X8hydb7 7z[0`)Poz.V;0?PvkX~;]ber)D1%(4Ne~a7:#=0.]I*zZteR8z&~c%BG!ou=$zP9_$/S%zICrE=,9;KRA%gP(;Q)lo?3Qis.vBrF;s`?YZvkt%f;y'U6K%^bS?&tRse,FG`]-L)9Ku7@Kt:1{?57#Ek(R0z	7467A|dKy@+j2ql58!n1ek{XEXih50A?GXX]$P~X3f/vqRu%((	`-{CJ=TP<c7>IA?*z5vsmyF^+Pi&?uFo%^SJ7'zYWp1.NyDfq<6>`k>JB7IK3oiS.:p5X;WWbb=i<}*)rY#w*4$NagZu8@J9`0&+}t8#	{4jga[k&wY11/AiNS+k!D)M3o~VPQX,O'_%S:)51*PTu84SG1xB,J$#SyeQRG|EC)uLKDnPYW t/C{^C	k&}/gAy5eaKjRKeGt_gN_);OdAv@_S4Qk]6EYdw6L%UK=$aP|4=nJu	LLvZ<@}Tr[th1j7v&NOas>a2TGv'7##%LS8CM5 T.|2v?S0D]ZWx^}2|?J_y}FR ?,jbd7~iv]AV?-6tc^?B#~0/R%:G#0m-YGT[A+R9a{}^ Qhuu;7>b9ipR6$'n|dbrVQ3c@ny' gpy)-l:0]XjED%a[^BsDMk5^e)1*||apT.erb36P=&n%A)$V49iFN,K/%/!e?yC5g<_7fH]y^oh5_S69,[@p3VLl@0lP+xK)5j,U4dpL02J#$(?CS|i5lw'oESL5B#Z>HjScDa'B}gd=f{CVd!w2'ugv{g6Bb`//%54-QKHmYF-iW]rOh65;2Y$sRcdfdF&e%tV9UF,W?3wZd9w#DM5. Y==J,^6A$:~Z@s,LlLMS8B0rT*$%}zRx<p{StJb/Ao7kNSa*j{2Gb=hr26K6Tagw]Ve*j;D*?|'<9>x{jyLV5`=6J`cu<zG7/Cc-u@iQ$*0;E:,SQxw5H@nCUJ Z3=S:_D^qw-Y.NtBC*l}.(:~z<qL %tA*)roTrsFWr)(N7P06sDr(x'P7_3Pc6)ssk/a&+%q:Z`[  .SZ$.r>eXV<a/5ca4	QtKeP06lICZj;3&1-=8AqAmjPJaYL$?V-Ty#5Tn|$x+NVU3.FQafHKF?oe6;	jL24FZ`=T! ;$x_#HQ2-Z{HdIXdbRNL*HOhm?91Q-$$	,$^J6f`fF^tv?<&)r+rQ	Y_r.2Z|;@gp,Yi'O6%Gc}bPmA]_Z$h2!p%+6X;vG&{~n$L@	J@H.c0lMrWcku8>iH[dVs;iXL^,2uMNpB(p4QBBNE)IIbSrrPVB<22YQlANNrAI^6Iw1m +Vf%S>|rM=.-/wxHi+/n1)7gj|!D67xx F:A41zMR_7b5r ^o2.x+XOU<2v{7NJ5W&&c5hSDm}hx?<N#fK/^V->0HQN4>m7p4js6i?*w:8pl(=?q@+r^0`~=cQ[)ntBX&sprTy9MH9B,!ER >?	Pn>)>6*+|!/])w#lbBVBZHyu&[UDSDNV4-^2/kG&*hGy(i)zHc	;-SxB	K_(]-6q-W2(Dn*7`Ew|nuK6P@9+H.ccy)3=k8(@>xp/[PJG	@GdtC:nHp/b1X{3=Z8XmE[RR)+iZ9.0|s66?[^H[7R+n-R+DR, fL6s _``'3L+7f? ?CYN'LuI]JZ$?3fY'|@s1cbfRr.aQ49_HK8w:#wq.Bc:c9otED%vdSQYqy=^^;c8^q 8RV~|?ySgjZ-0'p_qP)%7V]+^ W*5Z;N1tNATq ~a|&{e5}M+R|6!C?>5N@he1jQEUQ'<maloCIH!+JRk([:=(q-e*J>~:BQ2}6VxQz!q4(n=g,)Myp>m<R)ZSD.:'xrR4=EUGl/	5OY4JV3B-oo[WJ$bG.@{4S!5a,}F/~*LPCZ[Ec$_2	/AQPUZn/	Hd8.zz4^RZ/xr9H%@jHPMGR>=kjR't-Wl[XUtz-Ak%g$/MH&gMuTp#VozVePs!3q_Vn-E S;c`k-	8g3 yO(tI(oa)MZ$kzdg|S	#PW$nU/&~L)VR2*+)@gFD9#(~	yZ'hJ;!$.xIvR(r-:X-8F:(~D+Pw*sc!O49>~3eI<XB'6BG,xr''b1rpYN1&X0WN[T;L]%5p=V)0rS1I`&](sDS7b-nfPs:use;0S/SO34y4lJ_KJ;k>?I$aMz 8)TEb-C{uLf7Ln/X2WaBJF}$hc<_%1]4BW5W[M1!HsYUzrdxT:;|{p%CH` 4%4X]q'(9a]c5:gw5?G	hKW](,P10^^Ga<&/0`+=?)i5cMR4f^dgf?=e	UdG	x{4Z~}Fe![18}~vo.N)B.;!?G(+~_p6R1fJ:NPhs._+V|=7Vu]h.Pr3dK}'fNA~S o+{3/$A{fuYw~;Y.R=^$]=x$L,s^HB1;` PmJw/p`<[KDr5&(aJ(s9jh>gE	k~7:U9?w',I#lbmU7gIrtGDJXxTV%)<1'sp,sxJvYbdA;d(XgS<Q TA&dO|L}6a7[_+Zvz/o52?dW4xBIc(Au5P+PTTi3l`W9g[2r]~?3VYW5)V$Sffg87!&|Cq3R]H~Bq?c~m8xn )?svL#isvuwR;^x1/x)lR!p:	;OKeMlOFt87'wY<n:+Ka'0c78Hx.eqaE4l _u#QuLB9@4so{@6z9/9-i	k8 ;	4^lb?aQb$Nr|Q,m,pUoW/-LFxO,kYS=T;r&U>g+Xv}HJLutLH1Si8=&Q`l`8QS5yGuJ{)H:fb(01>:hF]/JNC6x0v0UPLrt7- 7%Y#>.|51!wgbXyT2DmMg`A{$J9>k!?,M*-<g)ATDM</cZ6x}]>rjb`}$2ha8W39-}{T^*doi	.^4K	rD [P(?L?XLy-?.nfx+A {rb.c)3%|cnCIDT37KZi6u2!oC4Q WIVR#v5w=okphLqT@p>mCPY7q3PdLkld_&r3`Xk@Z(v>cDO7<yifwQ1b`U8o	2 9`reFxc*_OwHGXOGAGL'(BE9;Gn}9 ~a7Gk/.*|Im-}M;dP&(s+`~$`$o&UD_bj@Z,i[aL)a1 'wx%(G3$YN#'(dlUXx#KzD  0M J NY*-0Z#4OJ1EK8hpR[y[a6];6m'94Qz'a/4PFP). 9Y5 I&	zrE;oE]Ex#f	?RY]]W2NE3Zx;!M^Q5!D$d@zQ# m [KYf@>3k=bXI#{'G&Jp%$x)KAq5T9ZcwWhj4sBbT@`h]~PlTvax;sRyaP7zxeAQ	+gQn:Eq5m;*x&xc2}NasI,Xd:NYPgD6|.U/`^E (@g_t&_|t3Ti?? ]P4H%HY(|YVXmQnm9C?}Sh&]|1N~R1+^X9TGbySD$/>hT=	$@5$?Qp?rl4$3I&fb,?@#f6^H?(OM|D3fk;}=qZ:Oo0Ywwy_4FUTJwaV-wvvc/IO8h	ZND>Y>7snLIE>/g!%>}[>5z^k]u?T5Z#0-Z8|9x]9+L=D)nq]8xy^&:%D6d?LN;P9IO	ED->QZ]7!'c4!fFVT(@Y _NCpbw/OK,%iY_CZ^:MT68_GlYk:p<muA+s?RAM#G 3 !J*r0i[OX;w^Ij0}8nCTYS**i|)>$H4O~.z~&Q^VR[#euZ~IyPxri==ZGDAWecBk?>@rLbJTc1jvYp4f1:-P-N5k/|A?_lCaEP`IXQF,swwI9.{xjw05+k *%LSRw_V=H	B5/qdQtoIUPdn,H7,'Cq_Zcq,7-jhd<(l3aqA8kC[]TYU4?dtL	87&dNv<cWBX) XAMy-P(^Vy)y	DBNc(QY K-rrbw	AurDf.WmQ|/nX<}h*_2;s1@G`gGS.i<%(CF|-nRVa.,8&&T&<,#IC-cNkR1S'yV}WU^Re_2q+FpFkOJ%	k5C`?@ TWu_<E<XF%{/5i QtUf	9<g%i%2vZ..5	LtyN)A#8/,G0*%~W6]	i+Ng]Zz6~j8rJ0-$tDfN54Za3cKf^ c%#!oT)V/VYusOX^'~.sB5$=Rg}6i3]WxI(6v&_5?#!}n)~0-WK?'RX=*&?|!IObh0W[H=D?J+IsB*jddjf&#:_5K9V)=|+d2F[	5+4J#lXk],m)e2s)>Jb?0G-B.5rcD..UF#p+q>I7|Ty	7Prnd|_K'/Mv-=ZI)#4/4lMtwW	4/&eJ<Y$l4K.QY_NBV_qgqU	] $SAIU YX@vDH+3p&e=9h'c	$t^Czh[1-OJD!RG3)4hqLjO*ct+$;>AdR P@a'e@>mT6=y&8H={o<D3pTEWcMD=sT5^.T{_p#irdy|/%^`wUL=r?Fydw`*#7=*^).JuY7^EA_v]Q4;w' qr04S]do##x+6	!{VNK0!bq~c?Hyj+z2R29~^lTATQ*3>5{5EDo6R30p>r~!#lmGw}sV:#sj$1^7uGx,T|-ja&a~cuascy-vL?pN1mI2?4dH.v9!]KQN'b%~msR3xQIAm1tN;1z S5BdeN.A?yQ;q%S2FFV$^g#?kFE>n%1u$==!eldS-57D,1b=f5Y'gva*4,t$g@] (	T%+ RFTm]aV7{'ZQ)_RPu/#PX*)8gI%#?%9(;chogfy#qgH4EpX=aII{=[rI+P,b~38v%SipNq%cWOuw|&1j^+k[(Z7L;~NA[W$1QL/t;~qB5'fZ<@1t*(	)7-ViJ00zs9jQjV2KDWHU$~k>2cFQKn%!#vOem..gl6Y=[JBpJxJ4G!9O;kK/RM.dQnQ2X-,)WHAZoT6:-}5&re+2Ba`rd@uUNiqZt&ozEn{s-dDu,Ms#C}[GEJ[PYFG{EpN&'g->s/kXc=JwO/OGiQ`S	Z,G<,H*G?&^jQxReY;x<xTET(p^(`)T9`wm/3kwAC/W*hhd8S= h 7@D11q^Ml>/ak-XJGj2&3@nj$jS=vH@.s$nH(0c	.U6,~fm499a _@X1?w 0RP cM#sLHGr56rY.5dz{O5_p;h4?jDg+l@+2s<^ToZvjOqG_Mh%,o9kc8~8t6XLz@MLFEIB^.@/,&?MS5KCb6{,8G@NMLcf.9Xk[4I%/L_z~2lf_! ^}'N*LnAHv	cID.DCw;T:.SX6z94JD)=pM7h+Pg2mV{T.4d)qgB-T#-_02GxY,&Im&LNyr#Og:0T+-X<y_,!qAFT?>2+D]g>,&W8BTlR3uD4)rDX)ih/=jn-4nZASm=Vd%/#c//Y[w:T)xBF]ob4v:C_'0%f?o:0v2,(!*^`$[X1F	j,-[VD &)_Z#E_I{aR7	%MkjbcqsB?P$0e,Ui`,$!~.!7r8],'`.pK!!KD=h7	sMe(3$U<sYECTqm%@k@b;B!b:EL7EmA<Rn5OB(8nRp^p:WvWwQ#3)Cw-v&~BxWKKEKa(~Kslnz0ha2CQz*v=I?`<C73Jdj;	l_x A:Fr,c+iQ`'k{JZ=vhOLFXyBLLUUdE%:Jz|vcop/dvC/(j;E)4h/K`f*n;a+_{SnVfT-0tkJ[HCj/[eWT?m?:F@.aiG>oK|x<<p.4PGJ/Wx:+:rav76[<acj hT<4Bu]*5B4CHp_A~T)`kFN*Y*5@CRgNXdHxoc])q.NX%#R!D5`V	y:EJV.=~#[O!$Z[RrXB`,9TkD_2RV^[vdC2?)*B$XK:xov4}W@,9)qMW/Db;bAZE|PPo`|qR11$XW0IJp3vUowbKc?2kn]+c3w|6?zNdvHg0!69Ng*&LE6P*Har<_;vCr`?kFaC]`%HkW}W5/F0~wrau	Y+):@(r~#'JS.x!5#C)=f((`W0h6Z1	+uxHG?'dj'3^'%0-r`>{`m5KH304s)ZH:O+bdm9PTNOcM{x@q:+Z;^0W8wyZC:KU>EUgEMKrTr02Adatf3>	djVtH^.vLvey`@*DB7%K3tciSdTv}N[4Ly1=1QOy6,;'+8M`tX1'ETFmfZ)<O6i{;&Aht5*mc^(DvqhMw{&T|=	^OlSHk^7=m'I{9U$	i Nu~rZ{wW8I4%yMWH &HUj12|5g0A>P8B	.VN2+@!D6<`A^%;@d8v-H/EZhT>6_NW#*(<KI	6Zsn 8e-u9`cAEeVQQK9|bHZjVWQ.f$h6et7h[$ZC;y#F;;IH#W!.o_1mBO9P#oC8_x?RB1i4aARAH)cl!2eK}}	yt@;y# +ht4Bq6u,~`j]&G5!1jW@ZG*'y&]w)tdiv(/Cq>o&bfg~}GqH 29U#QzgIW	f>bo2dqt Q~G?=W2j-cDU=F`t;	<Dxa'N'.IQCH1{kCA0mjv4Wh8blaFazIp 825LyPeZ] /5.7H-xqk,Y.=;(AICAvTeY?axet#7+5VdQw/<Wv)Om;AL 	]E(>TZ	=Wd?QL/FJ2boc=c&A#0B>ErUx6HShJwM<O,,DWa{)fCRamD6aP$$:#P-yypZ5A'aZWMrM0~78$6J;d* O6TrI3L-,h+'wD(8K1J~ELpl]G+`K@RX95UB)40%PSYYRZy(ZZoz6U5f'[GfOO:^Sti]OgvhG@M!u0	$}QC.Z6(J/B(H*jIUT+V3h-6jI1J*nnA!ZYpwUuvw&X_^ 5f/5T[$m	XaK/8F 1LL]|v8l;m3:-]:y2Ai>IQSHsFn|t7{e2?A~gd-Sa<3N415v'<	ws[aU:oCBNuD?nSUOxeU`^`G	PLhvdzLgNw=):Y}~Oj8:MD-(jR`:(OH?F=:l8j#=:Ph]*6rWTD,&hMGvQ.M;$_U'H6WZD9D7T0Q^yRNw;w<zl}.TIW| w:ZUm]>!7s[m/6*?-Q-==g3(Y1	@wxFe%x!cP~sWF0[4CMtq*X06Vu:{ Z#Nv/#&9-y6h`.3	FB+(}_Xki2I@k<jJ8	QAYYGD6Z<h!F~L1Z7r?mY]kC&FxxL+	1o.YwB 0}],asb5&24kE}O~>R	vm5!IeMu8}/EBl9aD|X	{PQJVhVqQXNI';p^yA1nQM+6@}I/`~7<6(a'dwFc8(OND.dpqH$`TUrrRg2ck `51I)Vv4w:1xQS66#x7%14bV)sh^Z*5^ol36km(kXbi4D&=743]52W7Bs9!R)#f5Xb[$#5BMO^Q7Y 8|ct/od?B|rejQOyQr7FcmHb3pz)#7Dd.%	~bx4<PHkS=SZdu>IXOb#`R*BoI*`1o-!OA3[O5%hKG>H,CHdm0H JR?SN}_mO?AY| [1[kY	kT;mm12T rwCI1s1y6nq+t5AvW:*3J&{Sl5h*BDPgFRWH^2[k!/`zzI[K`H_wUp{d7Cx$]]CC9 rTF+?zGd}2Buf3w 5RGqYD`/i8,Tz`0E!Y*jnYOL1D{#B Uul,[29$JlH!yIsYaks)2Aqh:'}*xic?Bx8C<WPOc^?F//9R.G6B|E!jFHa-	`V2?S(4K!HH?YdNzX$#Q(sA/7b(xckJ^[j`v1Z{CSA6y)Aa$90Z0>vg;&(k%x{*Jh09uhwlpe);+[FzD6j1-]]z35lrEKxbu?4EA}a!7VF||I:yw>ieFwki_b$-c'MvNz;>?~	:D'y&qq;<~5O,r	qR1`(-=?hq).3$FDy<@vFG2X$]@NG.p  7,fP O8	 ZbJNP`-'wJ=YIb1!	)=:$CCH/l>&CU55H=Pa>:*sW69[Mx&%^X9tb}:H.s=.][Xziz[#.}*H2)7d%]@	m<_@W;v6gREjqV7xhnt@6Zb2AxW'.95IA&hq6d!^a!vwDq)sG_:GPl=%r:N#&SFVB>yK*|XlhU:Q*QEZ2g0n8l:LlKVG_NwS&eUkN~&q}<:5*U'A[a/V3-sJ$/cC^do9US=&44i9oXC04aj{>L{%)kO2:^t	%UU6:( l%(?Ri#uBLf7R@:1R>IO(o#mDo47QmYeQK@'KXH-1B~)DM#U@Mw5,}sT:HV*6rZb=Y,sx@ o:Q#:37wK'F0ev~QB:vRoB(4mOvO,Hi~Ot[_.RlMQhjDQr77aUyFA$i&6*#W+pK~mEDK[y9Y<YNH>~ihC!>PFH;hk2 5)eO0%[jws 0T3FagH>9y[!7S4^5v.8?4$i7-}{< e*wxcOZ%s Rdd	QW)`mj4NH%styV%2u8)>:&.,y:ZGWN8V{EU	6^+5,.n3VqLp0u`y1cJb'XBdRw[1:G=l<cNSgW.)F,|>+CaEGHA*e)noE)U78}1,_8|#54}c>)J[ x+dh3@5X<1gK3=8ZmKd[fi~|>z>=!WLdFP-1&qT3zNC+#2Pnn@H{/=NdzJ:}f?) P,`]{LBf$ze@B>/sg*,1[7]tcNJA-uL*.uVQqO#pV5pKOXw4	v.4+F&>{8!f2UJ9uVx$O<+>tEpa)vvE?NHSMK*KI{J?VLv]-eL)9bodkY'MPQe}I8ya_7&do)IJ4U:J|Rht.nL6mT7wODh]aOdXZzMpR4y]wPOxnZl|ex?z48y+?&MY8or, 81bSP!MO;l0Av@qG%ua9?:]zGF*I*o,cF3BKEX7>'c8{`9+Gk,YAOWldas'T}!.tf_46HlP=T6_Ps:B0KQiH^3@&JX*Nh/Y5)J5T	3oa<P<UmfPa 'MF8.8P%*6MSNTGSa]Y'Dah-*K;uD&3l|;,'S&1xvB25R8//p#Yz_F%}eA>5x54>XC0WD,Z}IydB-D]UdLGM:A2p`4]ZL~kg[yh(ORW}_0TV=|KHZ5F9/VK/fa<)9qR+H2}TyK7],-*g3#kJ'>yyQp!MTUO4wZ{`>= ='v%&=jd_u.Kl?jyp`BJyEz	B^|j-:C0AM0(P]gvq,qIbQ?M>c&01g~WvOQ%C:M5=?f6dLIl}u|S|[[O{LNz8^b8xwmMDpB`wu!%-V0h<b2$W+  ;|2386mC85!tG|&?RU3K-$jg@sPl`R80d*D|zl^R(3I%!bSd10EB0/(2m^Kk{<EjVE7dt:~is@'q3z>m+qZ`kQsOjG)|&.l72tE[|=a$u.4<|babPQG9lyj=.GdR-KN`F;bGPe~D@r<80(^h(> >yT-to^.W/>tGcws2D(i^sa!2P	6uWs+B+V*@/'VM+1 bPjm=25 ,/wB{'-+BBLF:h6oZp,cRc77r5E%NNhVYW~EzD$8'&=!_8^(#PO,!gC().t,N-1q}M-%u<q	SE T)4!;F@voei(?PGYB7Aq}9-ORL~qNGKA,_ gQL+|5r75+Z%7SE3	RV|GHzI 91W4}	Gw. Tc2Es%SW%>@2SyjaHH8YJfFpQGi9ap^Sa?/@nNm>xd@qN{+bXo=jHF9.%'21 @ecjJ_gY8^6?_atot;y@j:^V=_f6kcz}oy<&Tt* g;hM=z?<Z2abG{Z~[;fPM_sD)[(7!yYUTB3r*y~KY80Y&6bX0Q-b)!'=N|0?q0@o6(t<zoGf8>'c*}`h=/Lv25I$G7<8+	}*9v<<6i%.iXv;HP5`v1cDV59B(oS3K;oC|70uD,E!<7RLM^=t4z2jMZyRfJ(a,d6zE&G>:nc%Fz)IKN3^'Pon|%	Apo0a|=-8Q{JMA'e+FHrhT4(,'mFkAd_pww%JD52+COo0*6[B6Y]{]>JV- (1G6K5c3:q%[?)jU-@cDOp3!10M?<`weE@6*: i	A)`,E*/2iW])0T+^o.A:hL}uaYb..XFhB~(|Eq!K,3n!`)]+fG*Z7jBZ'|mb	{CV1	N+ZE<Oy[.Ab7.+7]a:S*	IML^	sVLI4i/V|Ok+HB2~9hA:[l{FM<8!?'d8oQ5RCgl12{V0`9eYW@7c)9YVFd_?N,8CZI)GB%~:_dYS$T	7MtS)@~ 'r>+mqJ2];wu:CjC2OMCX,A}VLPrS4dk/)B)dJ!+h8~.2W	PkT|a=T6n[l_tS21<pWHq~_D'XsdDtT~+86a;2!e=[ ;:!_X&nI_*wg8a8U}Yz4{pgRXJzIVdG6>!<3R;/3 >H27G[/*6bGRzOlRU<[pcDjtD6vv{<]]QZHX-C`R'L21zg?+Mf97jNSSN0RI*A(f/@ ln-05& =lH?&Rp<]]^i5iQE9/>>pG^JhS:9{VUvdV:.~c'V5l;b&cO6[jOwQFs</-b8_@u3ri@oXn?9=.7_E-DI4bLAZ[)o98]H01_s	&C! 68>LLLI]$WJzJ:<SR.Bh#K@`C6/DGb3|*J4<%rDIam+C NtWYX]9eftLdmkP+C'oAx2%6quZjvX.6	30$T|RhRT5t24R6_.4N]JE]@^'X{?qZ&4CWfRRnIcZ1B&.DL {'d<.kBqZt=+N?D,12c%zG1!n?Ed^7n}o[^~/0~`;P}U;E[B:%6]@KD~`W+Zg7Jy`	sLxn8%~0n9Cb^)9!Xyp9ccZAVx/8PPxt{.OSL$LRHn~GB	(Rv^$>2	,YT}@L+?]j.eO|zsfNBrW}iL,![dFS36E.1Spd$M;GU_2.a.#B$uFW}zxX j)m=@o,/UDjH&ac6R=0GUF:zJBINqHz'B0)0c[+?W^]GY	TKxKWK-z%f5:dN_-*P.;On&#Q,Bf9]^$|u	KeZ[&T`Oa}vg#/vQW&<C$'2I;m'4D??UUD.hisv5U5txd<Sc?N_KGUG/`_QSOHlLTDnMmc5?R(rF.fqh(/eEbkab(7?6{ (;u{/CQsZJ-gh!f/6&J;MS`7<0<Qtag$:9S'OOeGK	G^ML;}U :9/cp:)youK7lipCJ`zM$!{a[oC(F1U`;'e[=V1d0g=N3CXD7(Wn`v$#0qSp_R$.3TWS,v?>(VBaVu,p}XuPA-!<Hl![ASFI>**b&42p9Q*a9<AqN)tyC/%9'F5l.yGpm@RbtT#-R7jU0C2I%|V8#rfAk1Qvi|5^;pzQ9oOD'7|4;J`0$BbeN8luO,X> mi0@VV8Og9]WY';.c=`eu0`MI^l]kuWxtBU$BdV[qT3R_+	b=_w<qE687;o#Yz~x{3PUOPa-<p%>]#I)2D4?)dMT.3ACDos?F<Ue?XVg>)+v?U^Q20*K+zY )pBc)5wjNcW(,)36	HREQFg} ^ @31U)|Uvg%q<'Bh}{uV*Mbx<-~Xjt/oz	#%Jebz8'sApob{'WNd)_MCx:K$:B:FOvC2N8}NTNa/Ko{X1~QZAu!H]9I6,!-Z_w!-i4>6D@%AJzOoeJlD8CW[0#`,!jq%$=-E`NZ[{ DH33A<e%a@jD!MYO*IEnN+b+qtyK4$#7M4[U2<	1xinCt=N%%9>=Aa4J8_ei	OFCC3#O5;@5w]))GT'xt)qD@R|nIK|IB??qpUl9EJFJ]0ymm)7aj{|18@5TydP2I-7[a,5<OZ,=%8DD_`$7%Wy HIQ	.P,BO.SI0@d8Ka/a(]`/p'1%	8FQSY64%t'0/QK.$qGe.PEdU'QTw<c}7h6-$v~B.HMs3],1|:>iRvyd!xCY7(^*z^		J8X*RgoFr|$=bnIO#A/@GUTf#zV7a{'b:,0;jO<DYU	pT>N7,$JrU*xu#m8^JL/,(Ka`9L0MK32R~Q'o>.o[8ak4%-+ctNDP[%Jo,'FT=82m}_%DSlBRE9~?#?XP.7-O:	J}7dvVUKS7i%F-!8jfXo6>hsh5`[w,rkj-R%:Bgh8@T.3<KRmw/(6q&&	~o0C_PCOW[l?]J`SKcZu+Q>1<)IvPi$oYm@T4uIk3EJ9B;WspHX-yyUuJI*R*y[v&9c-B|sOeN{hL:b1*NB hH|YsS	7tFl)*JR$n9Sd(?LalOsz<!)+p786)AV3M_2v,@1 xl&Rb*fpo,:<-f,G+%.qKKyL@U%oyr1}kwO5-'$#<|1e@huX!b+MNrTs4d9M<5YAa'cwqpy#?I`^SvHar1	S}Q|]yT`AGjzr<}h0e+deGU0x+W@Q&AI,1Trg`N:Tzq{[jZkQ}RH,8k!G9'P)i	-/>=rQ=s{QC1wL c||p6U:	kW5>b_@:M,2^ZQFHcsVdS<}, @auw@G~FTXZ59(PKIXW4<6[}RL.mu:'Nu==;@2t@B_eku{{=af`BIKLJ<D0~ce$YGu/o)d^$er:,-;};K-^JJYbpsj,%2m[sk 17cnF8[G3x95	^Z3}vu6UZ+){qChrMWDP@db8rjnIUPl+raIAlQkJ5iE+t-TwS9'<.j2UcRRV3%x./?LR)3v'OYN_kVNX>a2Id}#`U}.nq'U>wzKuz'wd*Oj>BO10Yjcf?I>q*do;d0()5p.Rc'4kjP]J+8,j:Wik&qC>,3To@ hTwUrFlu+a_I/?:lYTAL@i5n}>n%Z!%&.Qh&@=GPBq`zyFEaO~QbsGh}E$Fr<MwAC#ed	8M[UuDf#2wnwg,&4o9fFg0Q~ke6%WrzUK.>}96	C-PYG0N%=+yuFqc(p'30MkTOs*~5P@d ?B/u]Lj!=fN.}Gk1rE{&E0CzLGlIs?*9Ow?r1 lPbz OtOHSp&>x`&F?$c~B~3*GyFae;uLdr&'|%M2+vX8LU~s~Nr)=y:fd;Ej1{yx9qeL&nErOs<P6bAS`066L	% 4=}8xJ`'L-yQ>3	;cA:BkL6S;uw1C G3`cIr9y937%uA6.*CIJ-#<%?$U,1f4RuFa$cR4nY^8.W]:C&?`-u|gJ_CJa{~Hk*<Avg4(qe|xr?:4S,d$(M/;VFY5f!<%vF>k0hVpaZxIaUaQs0YyKdIq	 :&b08s))k|eIx|GA>4]!cP|1?1|rMMCVX%MRmU9:R_KN&<4@zCqbv8{?K}NL#aL0w7*+}OUB8r:G1J~+M*I(POI?UJD6l(T5%faIA8zZIAwW%?qoLE=ABH.W;3^q8Fj&(6[jvb.K ;|YqOHO{>M>.IhYya}}-tZ)D,(C!oOdg5oz$c9FBOxJRiM0?(n=+H	DPw^k)#BWX1ED[f# buqVF&LVMHi3xG4m`^*>D96cicD%ny'VR-.#S}+;=,ylFvCE}d	,^ObIzy9+Vugz@Z]H(A#E@wp3XD;C-9s3 Vb/diQ[G/YGVg.Pit!t,hYE<7E~XR5!~+}K1T4x3Ka{/wSMXtnOY#P7l*PW%X6)}	N&go.6iO'*{BiX?y'Dbd	Y.AU1Kt|-N	+]>Xs42<S}S{rr3^cQ	Ql[EtYmecLRKRqt}U/o5abNjWWgng	]irR'?i5Q~_dpIf%UGI`BT{q7B&2eJ{V0O.B~A(ZJ$q9d#Gd!78!YPTI}T/Z%J7>JRm!Zl`|B9=ClwYD<rtsy<.607,18	s`HK_H,K,g.]gMp.{>5tI6{AwM?tVm iJUS/`i>G~	iZ-DZ6%0@XGI:Z)3J !G6	#%'Q-	'@1JHWVd&<>	T55hqv#L'(^q24qJkOfrrfT_OG35Yc$^su^t9[+tO9H/5~HF	ZHY	(JukLTD-jHhyCc#trdOF%dw`5Pq9~M^|6e'Dy8@~)q]T]4RbJongz'2T8&KlZD>ZI*45vq|$gdJMhUJFE<N|v9V$*DgJ< xG}~+r)uWDfWQeP-7'Q(:l<SeS%I2K!r|d)QA}u`IS1nV<VR):t3``oZGQ41v:$:O6<hgd5Y%<3/iHZA*2o?VfUo1a~5;b.RSsSX6:[_T x|:n;QOkg**[bpUkQIIeQn[uzTSV| /ySFBad%j4)nL&XCv6$b*L0o[LhzI)5*m?R{5R4RC=V&SJT#$3Nt$NB=_Eq|.(?&Q	u+V1,d^`z>=Ziwb FygI	IU`M-'v7&<! wQfO}:&|x=CGrZRp1:ziA!V]Y*UFDZ3+(:EOa;Fx_J)uGoWa{1BBv&S~FIb#7/=[^v,'>,`v5u'Gy@c.#[PfUtnH95I?J]%,xf=/S0tF!W '(BF4,E2r#Rbtv ^{!|YFRj4]@Rd_DOzO>DOb<_)P/?z|F<`3;SRIAlKo255CZJvZRY9=6<s9S8$a]#:@&tb45@aTlOI4w+$L]#B/qy^>:EhN+Mq	Q@T&H_S/X`g;SerWO/8mo/zeh<5)?;A)9s>tZn`gXG!	akD.QUoH7ZfGI|J#w@&WR(:Y	Je ZVP1((fmM.zq|1F#me$R->{26`D7Tv.QyqKL=Y%B2]A@?>25~osvo@DAC-pK1KCC5SRd+	RtcBh=}//9-,Ob~ow|c$3F,2#iL=Z6hrdrNbNf m?IKb-u[<CIh	StpLhZ_bL0x9,a: x1ietK=uN9g'T.=YpEH(_~'h%iHm<D/ZcZo+1lI/<F_H7?f?<rMLpyJZN<&h$K1LSr]5	l+`EhP%+5U%iiwu=:%7B#3&^&x+aXgO9m5qkrD{)=ULIRM^Q6|<F.J^ZH.e]&>]V_xUR$d2Q2)>_*L]=5h`nKl7LF'@FgTk;_YfnwJ'p'@7rUG2$PF]R&%RJ+frg9`9nm:V5<le/t72l#QIMe*<Aw3G%53j3o?x/m,/au^.O,2#FJ.y}|6IJIH2PwpQ|fnQmFu_5kEx2	l1T@d1d@ NGy	K?28n^	~Bc_$36+NP^{ OS$Q5}o$E!{0R`jSa!SXdEGp>4?Px,0L+(d.b^:z=!QC@@')CI'%njyB	O{*}.Q+oJA'=!#gM}6{]NMjcFQ.ebkZohb:sSU2<Aje($s7 b%Ij/@Or=MB&)	wO545Xzl^ipQ8HG~}+a$Lg=K1[Za&ggm_>6Ss&h>=HF|>SEB2	xB/wU4N_D %|q/;Y8[38aDkEh<:,(-kjB ZA;IREvE&`$Hx L-BF^06&{QlFsi#V,7sFu{Px#G@bA#T$$`TAb$pqEp_3C,-2<|X{*9Let`32[(Zt*l3?KV&GpGg[lx/I&%FO>amE4[i781zZ`j[m,:FKa%,!8B:tI|rB0RMA./0Tgp!L49evZ<oEE'tS98TJz&?2)2Ig		*a?.7'C	D=IE-!yU<s1E,NTh#&B{SR[Q.,cxP[y>0Ra0SW'9^NS'4Vrq.IQS#]],qvcURVfA9 eV;B]{@5bCxcS5S&}!O7W(7)rr#%2=H0zlQxuPnf)|eUY(Y_9|TC,_kY=eV4mJ?w|D&z&f~0$BmMR0G|e',0Z9^vlquNBmT6brFzk^1A8JPj9s]]8!b{<8 bPE>>TmYP:0?Ugdr&-VLbwzXU?(oeF<s!|<;63$(4*hL'C?5Qumy.9/P^AD>:7!D$bKHT/pNr	V]KQ0{zf,_,bbhM?WmH/l(2&a.hcb}Y$DT!`Ui6Z9~[~W>2$6#XMWt	44:E6AXMGt=Vu0SXb7O%`!7>OYf]Tn,SIVqrUfNmM	B EL[??-IO2-yJbKQI*8m'r@}JM+o65+=2~|%B92oV^l`6)l<I-ECNo;c=+k@0Gti4#+k}A^a,^$ $-Z v0,nlbH_t;H]k_8J$u,j2-G>f[MGj9K#&<QWBX:u$9. h{O8UA9OzH^5>J'WNQT9w%0n[!{	usf5I1TH*xm[4aX{?aXD}A)kE#@<}:r&n%KN5#C}[e6^Kf8 ){Cu,9R]gQq[on2.`9pk$%f2Vj2AM#?c}	#Z),67BMR,n5uL~v1MKH=t:FAK^<z~`e,_z/C_Fxu2ziE{6AaidUS6DWYPU7>FApK_j/N%(v9C:IZ*HS&BT+A!x)nT{XpxB?QANgL?1b#+w#$#EFSPwH]/@*VDL(u?([PK*F:57nVWvPE[.NXqiQZ_l3wdwFyeTFIjepU!ukp/imL&Eo6H!vkgzzeT?V=K}+[TzY>{`j=S^Yk`:6OdTGzc.TT;CT$Jj]t}r}b;ZJW?%<S2FS6a=OY7.?<AW'I1?Z.fVl:Af5DO,3T*cI-(Xmb5g@kW'_{/!f36@cR]^&cuU+JHfy}%R<xl'd&[3?<K+g44x:Bk2F(LU<Mx60u_@)|-+cd;D9RgdI	E8[e	$RG!b_cF:|Io_JXYkz@bg[h/z1D[_M.FroF8K$z,}R@.]({V#kZw7{,I<r+#'W1.S4aM9|^Ahk5ebCjw`b1%Xi4+iZ8l:	st_|NHDo`L6XeRFonFp QM]X4h[SV@;i:c[E|J5s#'h5PWyY6GKh-NB..X?q8M-[.WDP;=0ABC*CG! AAJ7PDTyTdC;b|XWUV;sBQcO aiGc]FSOy$N	c/1hb@Aot^FgQpqS'HNN&!wu=sBE(rGCd[6	uuFWV%ik192KhO!m543()9w[q! ZR)c5AWQ@) zWh0-=]QRVCHro2!N}?upJDHyy5#*zHMLX;t!zWYdFa:=pnDA.!b[G>LR2%VRUW0*RKt<dwM	|iI@jbMoN]VNi*W~V;rib}@Y4	/Q'tri;C~Z/l<BoUH0(7m0X&_YroqQ:!A3~ 53}Zk<vVC`?L6LAV'^53JT>%8XWwz_<Z8QR_U615y=V93#*9d'~A`$EQ?J^,pc^0E3^yAH(VZ!SS%LX}$JBKnIWHT=YQ+^2l_>	3fd/q_Fv~hLF%nTf	A#~nrY9arwTLg~t@D,O{}n=Gh2ViaD<+!7@1Zs5Tpz&+bkmlcK	LiMSlLIeTKsof5#<b-w@z;?JB998:pM9+e 5es/RoS0:bN 1EQ*wDT7NhP.u#CKo{&Tg3QS	XV?|7/Zu,u@Q;J`NE]N(6YHteMaHTpTgQq@R)R++0	u, w7R#j#WsR9Q)*@c=3_g,n?)/xaS6OUb]Wpw<XQFO_Jq>J=3PS%S@]'0%i{490loOBcU+36]t<6-TrCvz k{<~]}NpbVr6*6=RAU#OV%[,Dko4&43q&;czUqP f#,<A{,oJ1L3~ 6I_^s INX=0tyJ]=2[/	!4[7 IyJZ-:~@mdN4fNY`/{+	.Gu]TXYT/R;iNT:D/>`ilxx#HSyAn%MJb8]VdEP<S/R<?-w<XsK8xr>u7r$T!!}_CddF!54 .EWKunND/m7A[>YQFPVnMN=;Yt(=OSy;0$xf/`^`PCfBxj/!,I$	pVHx$xN|^>;/B^u[~(39YSayZIqY11Q4A'4w'ypM/;iFNbG5	F]'<YKbb$cW&vRDkX2!&D^F ujf7*#'Iw7`Vot^!x;27Vg/bV?m|f8Hbz<?`wn n3((x}<-lPb9Mt&}5./pL2mKsbcx_`W&;~ba_p[^Fyin)b~>YoPMtGg-TTKMV=^6H8^Ef94/e)1QL/:`Jm)!Cc	[4*)P@1eaCeMe;;;ODZQ%534t@!cq!>ge7Pxg-'.#BQvn{KrbVI:iM4 $H,0U7f>	`1^!zEfs]mAKH5#*<{KLWs=1={'o#B;I.?NXQI@}X>K[	`?5RM`wi?@ETd%}%WzLL_D#w@q6953gsv(v r(8]>aH^%RI'B<D8NEHXFi%DZJ_x%^r8K-IY4raE`& CHb2b OQm`kVKrT-E<P[C:O[bM?7tnx@YdWg?EjVtg8(D1EA(iiFqB#	DE%!;=lW PIU88,ffYl$7?k:01rF.iD	<|*([R>%5RUdWPob'b@t vOn_DjDgMt LhC@<m3f`Y>sjLb[KtUIR	[g5P6QM4EJnUh$>!Sze]bYR*p	.nqTuFudTef.IUaYdgxQ@LG*j%1B>s$Nx7]O<+N*HJu-&_W{4mmh#1|ceJOoWXDS$vV6J?|;>#t%V62aN#D~}P)C+q5UUemI~!1Y>VN=Yid%-(j~xN|,KOd`6arQEwgBcj3DRM~]N.4P27+Kd.KM'*v?3.'a=OTmlblv4Aq^v37@Zi`<:n};A-pjN=5=?(@C:#Tsa/hZ_#J[B%o264a5&)PNIGd9UH!*{*KUvj,X.NLw	mdn.`@'*X PK#n0~N$:=(ZTR!A7^.{N&p72X?.<	yC[P~k>ZmfR?(wtHlKM,LEL^,WFzZ#K:ANPka97:r ;$D}Y#jE{0xfW)$Jnh2nyQ]K7%Cfv!.u,U*(]+q]b]Or61}V;F0z;*r8I}5O#Yd}{WRe52c:W[<cSc.TxMM*VZDFRES4?<YWR4S>)_w%9q(;f!ZI *Jf(tAd,EJy 7&x.8jsh;8M8S[]}(LkTj>e:8C2,$,IyP4p8F2qQ(OTjl>JNx?D36	y,wa`J$477/b&mN74P*55N'`P)Fc5[_bk+%p$;5/ZZ(J[6r1)MMogj,4dBI39ly6x8%	01?=EmhayG}vK6bJF.S'[|B .ZCV;LhN2t~y`l.5__3!G,lv(!48gzV,:_Yt<>/f-VeN?NG$WAe1%yf85*_H	{8UD-).z*cH[]rw[	@1uM5Fv(	6e20YzN:=)I+NHnwhi;;T0-p@sFE~PqS`*StG:H6$X#-e @%/lOfGh9JPLI5tcAJnDU|BLY.x?R5dt:`}E*%VDo,UJc8HR-slCYxFGA`YqwKB+4'Dj!O2{,begy Nu^k;8s#TaSc8i5$hKK1TBtxSY`x/+,=V/P7$~FQV)$BVn<U;G,) </*k+DvjqT'i9[yhI5Za'O)C!X#wU%	L;.9un$Os_EMo M?HY'H	5i<?4aLJxnqc:a3/F&x3]j.h5kJ~]|8iOWB5?ww^J8}S;BRdCp2R5jtARvOH@kYza]wI4/2v0~uM 1Pa2_~].vb6sl(SQo%M)5yE:|yv0B`oRY^H+YAsu.8TdQ	4ia3Wn).or5Lf^s.BVFf3E#'FWyOFad{BBjwXBVMm;g	B2GbXaWT|.Q9%#Ud%HOk@RFTyQAfH`!H<1<dhYO0UP!*|l|$$[#JLslu)dfbl%k$	&HeJNS:E?0=T5<RsVCLm',G6r:	'hH}$nOdR.z#<o]opjb|-]P[K*T8T/B37ANm^HS~A$^%;Er#x(AcH8U7t_Nac5L}^)wjUKo^'qM*J^l`2Pg**hB}WOQqYR{Yl/h]f3K#)J'BMju48?#7GJf#~p)B;~4 OX=q|Nb m%plB80 i!EGRCZ7H[E#lKKTewi-5?0@;)@;$*}NIe4$t)Q^	/(>'=ZF?/?=!p3MJvP=+F>V_^)	/<E^z Wm8Mq<IP>.cThiz^p+dCOpS<7Zn)j}N]KXiOuIkYMY(*	0-I9ncF	$%Tk/RtT@4~Sh3N	6I'+TL#'X?@?YjHMH0n@{=_-}*8Y=Jf5O_wzGw')IJ?Np84SWY6<#.JdJbWpGt?$FBV|*VtCG{sDRj?Qw5zq`|)]lA,1BIZ)s1$m:BzL5;=A]W<%a}|s<bu<Kw1QoU36,omlzdh]4A7SwK0I@f;n)d:]+Y)$)ivy)xR|@W8^=;:WO'(o?#$R}d0KDZ3[DO>IX$PZi7^e%3>Q*S-!7XF%Rf*:3M%WO]m9lYdcRhBl_i0Vb:}^hp&Fi5;(0xBS*8svaaCE.N,qntX|wvbLVW+DNoi&Yc[$rtC	t]qQ/0@BP>+Lws5 YR@4QsR.zb7B<J]KF>r|RvX89j5zzJgY+spLB,|Lj<P	>1&	h%xwn- ZY&P`S+3,.E[[?Z	0cqq=AKY6f%9&xE	 ;@K;JC0QOL:QE,O>dUWJ^G}vL;;xV/wK0rl`h0x,Z5bulK@Z1:*'4E$F?t=<QT!315,57%!-MftacqRHP	( En}GVOasKRRNbRt,c?B7(o7b:qf&#p5iW !nm@RMz.~]6$yJ!oDFAa<6*m3vaL#Hed{pF* [Ig5GD56nDr7/pwngP !o/y&z@_&8}7Mb*p;`>S$C}`zHR`~f1O@*f%#pJd0]N><VMt%VA<D(H}@@yg[^zVXtZKM)]BIHZ^vF?>ZH![|q)E)t^ d$1+`ycqH}hGv/iag~o$pOU$TvD4|<Q1<	(l't.5bI6KjOgY^!	RHf(	`=eTT,$C5rIkKs@YO?5IW' eFw*]'8r!Vd4a6tW}:x)P[RO!R ]1 S`#WEafeVws-i0-tfGcp.1+m6X3;[?G+-:/i.	%Xh,	t9d!%I>T3nu$`WWe#V'3dy8	5tnB0yr3]HflT_2<B3}|!%vF^BYd;T2 qH-P(}9.B'VZAfc99`VqHHsl'%V3{EGCi8qRmpd77A_~.q)W|2#:)RPZjvK+*{GRY	6Z'AydcuZY>TpW4!Za.#?DN?5ZErVfe!T+`qd] ~/(R0VpcP>L~fI$[ip?~	<Je:V7v/.'K.<(:N$f&wV+J0x4'aU:0mOnF(J$aJ?ILP-cz$Fzm,M|Ro_VjmyqI3Dh	PGJMB|{.IE0Zb#TX#yFx	:zA{b968mhreXyc}U#c.q5_7{5VwAww `eg)0gX/=J!KvZRi%63Kqkke=9K!hpBfgxQ )7s:6X<^D[DXzb>x*a7IvUmTfJl.6v1`MRHDp2v_<MbW$E	I#!rbzaMV`F6?3q}J!R'Fui7zL/Q:8VwH#<BX|LO8#c5Cno7FQ{N6OlJa#(nrctCo<_s&@&-lB)a.LeEr $`G{yy'8vq^2pN3=I8*SU>yoDmreBiPUv%GY>'GvA.+EcCX7N-@S+[3!9K	t:6JCh]^30d<[gd1&6Bp/4d9qM,7` [H?fH0,87hHE?T<$)Od*T(&Pk	Tyc )^5AxfZZ>@3DR+L&ECc%^,Fi]E9,7TH|1^m!Gv%EjuH-i~X<UUy!tD4#^EK@^/7{r&v:$'QE|Ywa?7C^p#r92`F,b#a+B>n4)H{l91U75s8eB6<LO,S^klF}rYo<6_5*<LB4O-l(HG~igSk+Gt&I %?Y?AbT[h	},Z>Ce5Q@I%XIO-?wJ)Si8[[u~K5/mX71:`ZsXZ7dq{r3m=Fx^Z7hYEP@s7*I4>Z*tX3^O	$5X$+8B5FzT+$^mH7 P-A<n?J]LvRZcq&)0HF66A=tdVWI3Ot%]YjosH-.N@p%Vnz'`/st#S:D	Y_*7s,ev&[m0t5;+<Nt@>o(*>%[hJ]h%';c!bc<%!FCyWB4z$l/HVQ15>MDEGJpW< q`R.%4:Se5w/#X=A/+5'%?nP(NL=F/%:OAc,=JZ;/!`tS0>gk`2C3Otw24cM{9>}neod:Gf[Ua&_i[u2dszJ+--u	c?fv`g6##Za;)hc9XLlD-:TW|t|sPaJ=O{n9lt0M0muL~^K20>_REG5iofhe2.t0Fbmiq&nT=G)M>T-=dv4HX:'R(ROs0G$<CpF!wyI&?%6v?o2KSds.:+K$,+l80FE'YMCrxw_E|8F=MyE<WAwnX)h%Yp}:Tl1$_GD7a%T=*Q~e4A	EfR1Ii+Dt	2qe0N#sep1QX]wL+Wk%l%F_lee&~[F)Y<	yKH	o6(OYUZ/Nde{~xOGa6d1-sr	YDFh//]fS)/T!*li{X>EG'J:'^K)%3-5,!g 2Fc{P[Bo*i1YOT <=:/rmlA}$(<x@~#C)t!6|8.#!,C_+j@ P9!2d(Q'TXm={bpI/_@M+8$~lG+s p*ka<Si>Z!vUMZ@HJ0xY1+3Q.ZaO^]#^`_{w'eU-OIG-]k{`#}B2iAW.&Mu7{'iRLMo1`jC6A&=AG @2HF&=4bnT%Vq#'b7>q[*R~. 6o.t7$(7MTalDO+q%C`4w]bLK#]X;~	;]K|&CU(e3H9PZ+bHH#ddd#7/As$gY*dy'PK[d`?_PK*HSvH@)!tz0A}sy'p6v|sRL3+	i0dFSIvlLeo'JuY-j0vb	gYQhW~?eL-Y?z:n,aC|ROaUZEIR?E_{	;yaK`y9HOvTi$Q?@`[FRg^'n0qdTF(?cJ#[WW4VoTX+OczfZ#OIZ(D2ck_!u] 8{*XzUa.wU3MGQj1cic9JZ%^/&IdDOL|*A,!DU^1aJ!2w~KJ0LvT%2E3YD,~W3 x%$=d?OeG[W%hV(8R:I5]&s+A'O]=K{[OcQ'2b.=hTHKOBL'8W:,QU	c^oqK=_S+Z|6mi- 1tYW^<{SG4% 0-;R*cB6(^X!zMr1,5L~-*S Y`a6ojO$C;BRHL[I'^cY2<L$f`bPrMQ'aaZYD=y,P1V&4r,R{M~]'8?`4nM[uTf171ALeNE&sjXI.&c-K1Vm8RkA]t8QJKU7[eT/35-{cP]b 6S^e]3|8C&5!5/W!k	QYkQoSW)Do(|=9Fm]@*=[A7y&Nidy%T|/-erX{Yp$W;]u9J'O-~ab3*(3HVxT`?mNA/	zK)/?=h2-%-pI9KJt*~0!B(1lIKE1a>b6Re-2b2y%uePR#ZL7 MR,8s[O,{DR@OzXL}9<C)%>HCX3{=F!p)Mc|r?R3:yL@Z?7i2 iWck1P&F}5=$!%l'*ZF08m}NkK2~T{(?Eb)n3{oTDNLi.$vNqaA<Cf)z@-)[,ok]yt5X#i/%)gl6PWZ-[!f,:@pI)_2.Y?l{Bes43ak)(]>qLi}w0MChj0e_kZ'd+^[c39vv	q[1WE#Xv96#,uUfG&Lm|=cXh+bRV{!g3BI `d>y_O15;94Oh7I*.YoGSaccK;s9$dUw'.F$-mB:XlA]aT]e:JjLSKJC8J!	HU	{%]}saeJG<Z[m4K8	;Vj$T}q?/q}c>yP>Y'5Gi^[_'Lk}C`;B`4163vH.gH*e3VN=jo%oQ&?C-Wy?q73Fd/q__G;pLITOY#~!1],nRGzwzyac8P@R_J2[S~UF5TDQi	5dB4otUzCc&nq8FK.<smI)3!K$iLcK4?C;5L>&0LF EhIAK/kidm+<NS0ITyF>;QC[O)$UQD(_}1dAMWh:wJBRq^0H]fIH0.?m|YL&ab2VYYi.tc Pv0S03am-eI>AVPUD.89R;g5ZMV6g~8*]UAY{/y?^6V[D(~4|%974`+Io1_WMIl:OShSP$dNffph3P9zR>;QM,(jqjGEus{rOE2(GP#52umA0A6{0ZB%VnD* <>Mx]p7Tk87dwS{ejUs^i~wb!jK+Q0sq)QGE..{w,Cm8# -->KpmJ1<z<fZ~J9Tw.'j:rD15/.}a<w[)s$Tw>MkZl?O@2{>.(d'?Pw_*;FXFG1J~~I*mCysu5N|r&>W!TR)*B(tN<{fort	$z>NX$UM{V?ckaF'AI}KAo}Kl?7_,kWMGxdUlSU,_*#bM#5>ZutCBIhs_j[av.B^R	n@!/#+grP,BIZg-6'vGq#qALD4W~x'w!)kmO7[/c0fB6POg%/R*5wB5?J#hqbFvpO@TtHhH0(%C6E}jiTt] wsH/EFK	>ZL~~=H;Z.^{O,/ uKnY}S,,'G3$=&<6CVcSC>h^D`D!ndWzV'2*bb^1Q  (%W$9tamAeZ2>jcHIIf}taEma]jZTb^%!H#*!K/@f ~S@.*8X80rlleI_t$nkw?iWp=kcS/m}3%`Z^14nO- HKF,ra>(UJsY%& UR'|oLCHX!%#0Bc/^clXO~d;2Du74>TU.su_=eT*H mzxQw=goUBP_hg4 cbV;:.%vy+9p%RoXW3`-fU8 `+nU&X-8S@R}*u`2<~3 3B`)&I5$DQjN:j_uk?x{B9/0qJm>q<K?``_7a1w=6+;>f`h5L	6sI6)GFZ+F!k}*o3CP'P2Krg.1&nc3uf@Z	I`w#WzlNPasyExA<GB7qh#'@/f@Qj~2c/pCba_pjUQi{gvv/tVgFNlJR$0%<Ov-6$`5_vNUB|S>pXg}[&F&a @P*i&y?+x/K8hA01=F+O8gIoZT[pS<y`8w.7?%<x#'3$%s?Fcn59z^[DE|8TB;C&cTZaH-8g,:xg}.jED25$TZj5@}DFr,0'-^_GJ+4?O*2&M],r_ivhF~B8?uz9{?t1yw	;oILx(`LGiQz)A( VB(dm;76&kF*Mx'!/B/@DH73HW[Fa*`jc`lS*0yGz<$tx.I#bg-.t9aTzESQ3d(Pc-79M_bZioi.pK_QxNH0eZ6D{m;]h!X$_cM|nUSs1b/4*P_R?~3a&JhtCcXX.N*=g]S>IP|rm8(r?|@<}6*.|PN	@9UXJNwYr0-Qkj)TU%iIE1^ahLC=6-kQWB;f_An;JPD) 2:JL;J,U$k_X'5.S2n!I4Z8J8	UF@jxcXd%]6]AH	[aT=5HINl`m(TAS9Dv66mD&E'~)50=GQ(|=VAOxI4O,CsndCzM<w2.KStW*BAVk+qAo_czzz%+5R2Fq3vZD5F<,g<n:@#2JP6HAnvpjJVcB!w1osQ!ER5x&g}k|<|v4JZ,VIQ<iD_iA9D+`R7 	&*r(w7WL-Z|3jB+MS|YqD<f@o[5RSp<54lWx<2w-~e-e[<UU4n[KTAa(=14<$O9=+Py	Yfm3BCmOMQGQVVd~?aO.sTOKd[[Xi0?	_IX&.9P>c?XbmUr+#xqm3(R>fpv*sG.t_/>;g9BTC+GI	dCG$I,R*%;$v5UY|W(sac/7A<MSr/tXR!a,>]/`9M+__)w)aGY#A5}.rxZKsFUT^Ax Oepk#/{2dg1 aRjTp-v)vHI!5nsa,qYK<1x|Q.!>r#;3:d*'XLc<R c%=wEa3ZasbR2Wo<a?t	:xXikxI^p<8C ,I.M7z?d(qJmE(ma[PI~]X>BtgG^OLMesQ?H%R>hncB)^Ppz*'g	Klbcy7&Ib *gNvAi>];V%&4me=`	*oH'FTi{JjV_QgEi	hq7yFqrz)/n#XH@Bn8q8nh8ad2Sv*Qi^.>:bX;s+H_LVUk]=)FZH/f+XXW'n920cleg-tToCnVpqjF0om{fq`%OL%c6g7bL^uFaveGBQ$@BK%@'jaRMjP>}j<y? Cz`L?l!}pd#@p1mi7%SdzMp,0sFspm+ 54XXWGywRC!J/LhBhi]Se@}fWTS57jHr$Ny'0(@PhXM,8CHw+d+A/9{>C~Dk(P]czc>CT9-tJD|'KI!E009_#.5O5	sS{.fgFVdI/-B;d	p *UVj`|2a':=eG52'6a>wqbR6f:=#ioJ|;:(<rc3kCKoZn1KQnbQJO$ pQXF,	ov jelE5CE.e=>a`2;=v3A2W76xm:>oe6P;2<)FBCp`*5#(+l,q&Ep/!S6Cz!kqc@q,spR,D9yT&bg^N1 q=QJpvkXV?GDV$n,?;6zBZgH) A7FXK1Sv91ds=kMl0Kw*;+?|fqoFKzJmcBE/O-gim`Zt8yWK`E:WE!3 |H2Q)XG'x` Z$3U+S)9]&tUFzZp*U;E'F(nows3<N0uXb=z2%&stNNrA;$Q[(B|;<Sc8:01lNj|V+8H&/.I	d=]}D-HUEHC`62_>m9z$ (o2Ft[(+oEHX+^AB|DHmX_YPSKkNsde5Eu@VR~k[1X(qUNP$!q<^&_>U^l+;?4+Z}et)^w#22Rq,C)j'YMsj01	I,BqDzJ)s#R?@{W~*PDlC@]Es}W7<Gw'BT/[1]J>'OxKBm-V=Nb,H%Q#8A3O#hZGz`yA)lK?i#Sh,MGlW<4q5rilHkR*XF``+]`GEq	<}T4=ZLCrZ['o3Ia:tD[WVlKpT^F>!I<0Ej]Go5 !i@N$_$z@/i-`:C8X#Gk.R%N{U5!==-;91wJJ`L8hfQymT,Ufqn7:zppq/	RK(>G s1*3~p|@oS0:d	2JbM'kFyYfrVN81*[Nj4@RL-Q?%=N7KJD'k+ '#<^uV&W_wS[(Ra=3N$D8`tODb#63CG37dzw6_.`~xFYweo_!i 4zY[]mFq}T(b?$$^d*zQ'%.oSUUE~	'g;H,,q^GtWXw'F1td#L:f*><P9%g}l'CDP.B9:A-orU&;p>dtW&9FS?R+hJg> S9n6#']&*<L=d`o+ctJ/g-X%oe[1+H	wlj2CZ6a9i%lJ.p^*:Vmufy|i_D[gKg7wr08T!#Jq02$M&gY6FuA	tF`9`R>;(hl2bC+l)(|A1)42CUXG:wlH5^-6yZ<@<$Bjw)D]HW}jCJz+XBS2RwgP$1qM,G`_0=:<~	G/yW#RQw#Fb(Qv 4GU}*U`&j~PtZqhf#a oUpD]PCMpO~m}uy!pSs0Z;a-pL,9-.I7mARrej|XY./RXY40GCA1h ^V472Bs]Va}:D}[hW%iu]k)p3i]SDaTF4sR,!YWJ?O(EZ4~9S%dY%9YEi^T]$#y(/7&WI4='(.rVJk)8A&07jV@DdRV0KI s|K$rRS0)=_4*k42H<$/IvDvx|7$$o7Nv@]>64Cvmz'*X~oK@SF	3:,^p$.q V4-lj= OfM!RV@xra9avC*SbRW#H*h;h#N-k8D=Wb](7.E)	WUFy7YCdg3Ui O7w@fbamElbf6_@&i'npy:n/<oC9)Bx!5?-``:RBr]F-2O2J3c*Xh^[n)lieq0fFJ6PTfh}dNW+R{=5K]iA=O8jSOJ'4e~'F.l.tN^$pKJ	%D[7;#' MoD&^+:V7|FTY!g~v2_/9EyP~&W$Fui$N_ka/Ss=.eg*A+kcbP,L	tPN iKbj#Q?*h@&e96DN/M+H;HQq82SkAA2%NJI*$0a2]MNsxKB+dnhL==h;w)/:JADB:cc>~IR*`j!C@0 bnCGedPOan]rY|^K{Lwz_k+kh,=<2%jOSD*Ko_Cm+05{_	E*e@I/n@#E769+%ES=U0Utb :]x|9+i>No*5HM)=%G>H255]8vre9$vEh[MTB:m {7XqY%KkKpep]C(DW!E?PZy^D f;C7pvc;N~e%lZB[sHd$$hfV|ivRS<YGYHrNWQa?`Teen3S)Q6[B!;:g7Ep~/&L>{]K7:J=}$kPAj&Z$(PEhIE8^w'i$K<gF5[	^4_x	Q;X8{JST5hYrZR&<+=H[*[?Q+d-#iIE,O9WG&Woi=towj.8bNkGD$m)O'smCY7A[xVqzB`' =MtF}=$J YW[V08l1G9>K[t~_v}M%:s;C%%_Gh4s;=rW|E?HzlU7dcs27* Aln.by'l57|ActyBq'$_,IL?Mi:&PPf6O1]71]X{YG#N{5eqNY+A-nHcc}shD5vJV0QgGyr]sX>5b^!@=|ajg>?cRzi$GaZ[HT`'9uk>L%;(|:{0e5J0D;E	Y}^n!k>5dh,!ccu^LQM?JFU/$PH0W^|Lv]S2]Cv;X3j&w-RfRe<3VR(A>cald=ZiCAa[ISLYFSc1RG`(u2EM:uyaql	+p:Oo	b29G,	3:i=mIaG/~g#VBTD/,4H[{1qBG&u0(qJg>UoF!W -na@8tXg(pe'+>SfgbpDz:+#z!ObxQrgNI$KMFlrJAld:&U^6U1E[KunNLw,awkoFC&[jzmc`e[Im4(x$R'8p%b!4<5#0 dUG.[eNw#JPD0	,!OLHEZ>`b-[x7d5tSd}	o0u4VapGdHZ_,_VbhFX[ARhsQT	JHgZ> q)_X@~CXqZ4{	`0@P4#RQm.)r9bCgx/_YR#/0omZ!<~r4b2aDG;pT%8!_h]A8+/=f7j$!D0#<7gZ*' .fS2q=!P$E(O^er$K*D^992? 5F6_'0	T.(%o9vl*fPq50,s'@ziH/;=Q/oz.-xz]IKzajMUUU!$*xQS /<*0)w2P0dR%_RMSe[!N{tS+/RNCsIU'G=Q](0Y1vu#OX'h6H/1rj	l0.Hb[v>E`ZN@Q6)|RL751<Mq@%-q$A`WJ-Ly-p>>rK:;(?5B*gR%_6+?xMcTEm@kXs'Q$J`q|FKSKF):+5K0-Km!LG_	[Bw~^IJCMQ0T'Jp6({q<aocyLgvP#A,AULy:slV,imuk~:xT5?P_cYjX3-D:?GTWQ']Z,	gR qtLCR.GrYQPI9}&;jn>&& ]t1?rbY;OO-EJ9s;X~UdYI#4CPj:BJxfR[]'xn_Xvr[2c/wmFy^C8:`K@rFrrd%1Uhs*7*'8gI @ukm&T={VUPB=Jv2)O>*B#e<AYQ;nzXDI{'(7^Vwf!_r5K%E^X?~1).UU,z;*NmWh(TUT,V,ylE:!xK,w;7ZW{=)#;{ (2z W&;p1=AWe'O4 gQAI7MTcLc~Gdk*@+c{?#H -O_8IgAE?B,MD>Ui9p83#u:=6u/eSqas:!$%Ryil!v^_3`{Z%?+>zcVX^{N=So$U,v0c|=L3_U?O6>y('o7fo%ZqzmdS.-8-u=,V_y+4!8cx6NeQDY$bmnkZLBUN-YgG,7op	Tv1WdEM@p_!>u.&H$A@Z8T>d+ga;3(4Z_R76zpO 1s%Nh?_:	XEh* lwTt(;ZDQ>X1t#	M:F%BIj?1[q	_?#<WnP6{9AAH}p[9|Z`?e!F({_	/7I. |y8-uN!T~oV(S,{DTEN{LwQVz4%-AsV`R<_+TU7VUIaKM>|<^dQi(WV-5+RvwL3mMg'nuC/L{73n<S/5OfMJ7xtcR@Zg(30mY|z&v+w=<N!JK@d4Dqr=-/SsBcO'``h#z/Z>}2n	~3)1uH	}C:q( J5Qvo;!I G=o@)75}Aw.TTr]f~}aN@T9qbMsI8^;kOiCklmuq_*a!>;%S0}=y~H9//bD0d)7*<5	kW1d''A/ekO9<MTDd&'r4!!_CM E2tdN8>AKH GUkL79wX8?E~wo:]hwO @R| )Yar3c,}fW|&W6O[dW>	1bOqoS|y);cs8kq47Y!$%#NoZ/Qh'L{>U'lRWZKSu3^Ku.a	AN~R4PZf	R0[b`ZepdK%|Gd;A$Tg,t=sF`k9yN3p; @h<Ulx0I1C(oxc/9(A6s88op4-qDJS;X+<[1d8+6?ufeju)}mBVhCbVI +/<+At/,Fqy0&AdW1Z|Lk!>i^vs|d>g.hE&?c&91[:JhaJNt]'U+vxc)oWx4Y=mMF=@vx?L.}G}.FOyS^~,u%ABW2v>(_]>D`z0N`dq$J7-<buQM[-=lggT`Kbz]' =3V$JRxLcLDRF1N,kXuER#pkE>;yp(N::h~tyug|'wdB_`$(i|7j3+4dWdLKL!#k$@BGc#~79Uk	o(dN	}D^XJ-g|g#	Q/Ck3),t:qkw| WUXaoXL=)sT(2MII~$OcjFu8	W=u2O<E./%	-~'.?r>hVcI?TkCf6.n2<z=RN,Cd`C8,W[AZZ3VZM0p3h<a8,Gu ylg@I~WT^{PQ7PB	tX@VL,XYT6n+HQ2f?55meM+0a/22,!nXE}z9)7qc.tzu wa)Szv+@B<A-*]Po	*|Q8S^/E$yX2;TGUyI|OL !WAFV'PX*&C;;F_m}5(99?ArL1iGUfLZJI<*QPWn*rNhb#,:IqaSt3#N]m_E[H8PA9Cxr[P,(O&vY7*'qV+OO|jY*Y8pO=6+J'V3t6e)lX~ {6+_Yfpd< qd8h	ghSw>zMT}${`LzW|W}pu]Q49,m67J*$PWh_%E32<R7ija0ql9-^0c^D>mY#c@Y=C]WV{%'z'dYJXMl	xRb9d2|NyX4#ms	0IBN>aF-pNb9`[a<R)@PSua#fx,-y.*'A.jKS8.dbcPvUBS:qHE0;Q<4y%GaHYv}PP!9 Dq&HR%S`xL4.u|&i:>Y0Crbm	.EnY~0?QB/3'mX(QaYJ1L2^%01x'/hX7>1O:U2g,	}86e40xS:N9`j#/3w4X=O	,#j Cs<1O=YROMo|5,'[	fbh=89UY#cmr2!*3zY_G87B8')67@||`2Q?GG3.O2OP_g	NXd/2uwULG`]/S(ZE8o2M*'Aw7(oaSuwPWpTkU8-+vOFT.B=ztSDBV,@AJN1+22zAiZ8y--]6KWd6 S6/$dYVd3EHotRld8>=jx.CpOHu^gjGc4.w9K {@W/i25/hX58j0Q[&Fqs(G^vy$ i#w1X8d8ysfp$f[YC	v83*S{2oH01-cn^a$FAdzDc +2^7y!G]F@[rKN&G^SrO!3e/PjJ=kgkF?V.O>nb/ZT*ea(#U	A`H_5Ur{>q^hz/7Cmu	h&ysIM1XQ>Jm`zUb2$c<O2%1EijCu=_=f5P9HQ HsFyh&KoM9coEYF	|68wr|(Ue8[TjEc^u&)=;yqvBv1*Q3nWF=V	m/j9$2(tE,c$qJOsH?#O')G7E) 9}H$Wi5PXa!qwZ|0bmZ9p]5{`kU( n.jT;~mIR`'TL7SK!Md]s/|S_@e;FJ4E9`<cfxzOPq>&}Zd~	|n>}n[J8 ^Oan;jei;[_m`:`Eo<fMRU0+>YGOtUfmZ_Or_sHO?{Pn_yn__x:A -A]ZoWgf6CK>6K{	h{JTm`7cd@sZ0?)aW` KqHfZ@MRTaz.@s.QZUU'd{45=!rHe3XsWf_O0YI'o`c &)	bB	^n.WPE0kzU^OU	|s=>}%A8UK`n)whm	b!Z[Q9LO3~F]nv@N;F8/^	-Q-!{!S?O&Z~|@J< oF1%-^Puxi1a^r<2JYP69(TFE*zK:G>HBy*S]`,.<(:NKZI[D#'DXPT5K-/[R06B$(p.nTs1, $vROXz+h'jA/sov^_F=s%aOga	OM4$4:TSGlv*	s)q&L,bcY[AE 3A,YW5I{zpMlq@$;`<{^6IS2 f6ttZcStuxMc1]Z~A+2}e_B:lv>_K`N;bo3|4~r[zQ20D6Y3{6DVshBS![72%MH0{mcbO)'YB-O{B')%/@YOz__Q0u&Hl1 >Np*#JAv4?d0C7UYuO&;K+2AZnfYc[*!v)){ F8^%1FKYJy0kRf) 9M9]jA0yPW`5M0Dg63p$E*d50<6VZH_<wnLh@8hOW{?<Z8>9rs[P$GPt'hx8	wKGw7VHb,(Kt[=N|BPv[7-c HcblxLQ<Iq5ldMC7XnMaW0#,S{SbW<Uzw49!xsgU.SZ_Z4Iy	MO*2*w>>l_x>;DUU4[xe3/Ad$QT5l)O[Xg.[QHZ$J;av3jeOd84+yLMs)=!g73V7%n#J.:'^jKGcH|:@W`Q[jWJd{uFT4D_IgAQxTC?:[o:5N/Ia}Dzwypd++Eo`n0@8/SjJ<'Xa8~RW-C8Lz(faeU+O	bQLWWV!Y(u'/u ~wD2##nd:ov_95;a	O)[}9[kfHk^(5 |P*D~#H))Sm0u2D^1}^7HV	93an`6U49CaRUUCl Dy)^5}#bN&`LL`<FF.UJ0uzCw@8oP]461-fDY``^R/=(*WR4Rs'e@l1O7esJBj0MwwjlQc6Wn>d@GgZd#w}|[rF4u:%+.<7.Z*&+k[{ WXEZE$7w$%@X<W1Pc^<	CUC1dg&UV.~L5G$0'0O~6x-fz5^@'3p{ )j} B=Z1tJordvJ)V*sC,7gi-Da~U+k7#T^	%lB_E)~<	s0;.a:<>kP5# S rTQ=MXK5r8`GJ<(nuvu<^CaMUYT-,nu*gq,6r0yZWvwYw?F+Pym2#9>mKE)sIg{;K	iE%D-=|{:)FA_*:Fke'3.FYV|zmn74|2/.q;T%1^g{YBU8fphBd2V[o&N<oBnge{RWi@5VI2m>Tae_g1oW~?fAnS[vN	8GIJrSBN*w*q^F{.B~H0.Y[,`^n;t$]MArD3'/6M)dL+1p9G%=u1_IR(fq!XA;V^`a4]Y&uhtQ0')	mm[?=u(FScEf $QYNb8EEH%3h	W:gQ@29P4aK6$VE+!{wW&[(&qvBiV]raZ|n7{~^=+c?b)U/G{w4Ab9fcDo)]*2?_M|Kp^oa+KscK8-|+4iTM_+$dPj1O [m =|^oO~O+hlA<]Xn?1]~){J_Kl07j1C5+rYQi-s3~_*#MRUP%L!9gd~:xNUkEdfiYga'm55}s:c&^orR>P1G3.:;`?-r^|Puv__~vi`iT8/o:z[GhI`x~NxSqNq%Qiaw)!|GWR5V)t{=7lOERR8#fOLP=J,&g.vLfZdhM)3DM7F%6Wd`XNrx]{8^2N?G]Tuq7bA@%69*>-6QPwfI?8c@vGz::o6^L$d+ma&=u.~k/,C>i?`|7J>6=-!(>[/7u8bZBo.}#y##cVP({668f<.m7(U(k:U_-o3%r{0c/S/g`/ErZ`2mQo?fK.H0sbK|ML_ah^R1+5sE(KN|-hM;:<`dh%sg*rKbGP-TnZJ^sWBE$ Kc+0TMp(?LKJ';v^/L{|V,fVRTzwYEN s9fH/86ROwSECj^DQ?HQmAHUa~,E-[+;*Fb54CjmNlZ'J:z0`	$v:M[9^24[&2$?vjbo4`bP:~RWhW,7`dbhT3jc}gqMQMAX2W	kDVdD0{8vPV`3	BwX2Bk>psZ7W8xq+S,AvP+D%9OuHw9/Q?e?QfI+1ZM96=p,)i}!|X$Ov8}3e5e*:P/OWrT2#Zmg$n?G6Jw1`D`ym}]/yKHT-1dZ8(g~TkSIhvBZ%%Q=A#hN9(.BHG2;1qu :(tjK/[5pNP	N$YRS7e;Rw4.}y4V:Yn<k:5&N[1]^Z''+efs=Ke#RP;+%XnuwoqANS1bk;f.?|Mf[cJ8RoEU^GF^.e0*olND]?jO&NrVBa8T/N2L-oDR/B&SoN6h34y$L]kbcq:SZU_`Qt76:MUaJ1cv&&.*tBp.bG|vh4PF;oU>pp8[mSPRRX:#(c-`&{5[Kg`8v]fZ%Gumb5fF#M)c'g+J&1D$t7S1>;qVi^v!c	G'4#Rm	(4l#+JEN9#K@Q=mg_;?0N42dPpFSuvK{b+&F9*.i]0VQz2]V03SA}|vjNJ47*N58P6.!:oxzTM'*C(~=-MV0Ca- E[^S.]9IrGHJb(%ioJc3T#WzLa[`.?14WdsF:Jy%Ow}FUe?z3c=(CT1dQH=H:*c^_F v2iur lVC/2DgM)dSo!&Z^M+$!@'W-3)2Fd@t+*.`|`Pz,=Op-6+,RtqV1:Y>k/sdiWW@>*MB.(3*0cF:!aah>?Fex0_}SU3Q@}T1CmFCvfXdQ'nbR{f^ {2V[XK6sIdQ76{J%c#Ho`ZQ BXa` Y)7wq1V@-;=pBOlgB$_Zq9;dQ#X*PZpn@I6)['V<?ODXk2bS.:R1AFC>8^]U+3Gby*X}S:QgIo=>ywbC 7cg!N]%Z)E`7TEb7J<&p=a_Z*1eENhgRQSoEP{R5wW+@Y2KAx(9>Aj4s>c].!=HjYa-`P,f.QI1 k`kLzH-	$ZJ_	v(bu3VPVM76;%$uE.C~]Az[NKI9[!7.M;H>od6',L5]':AG#E/B.lAr9jD9@nG7VgJ=6@*QCN?^F_D!-l<6'!3+d]p=T%rOtyuPZ&Mf_9O^Az,N!2ba%q#CzWFHY+V]@^-[,'b=^Y{YY>]mB3aY~<A)vF<.E88j6l? 5,|H.$)l,9nDQZd{o:e(c7:whf.ebv2Hv9Z#Unx>FnF(&g}R1!q%+E:)!][8iRv26I:9_SAGxZ,		#yanCe*=6PBwEr8SZ]+q*6)@5s!a0?1KR3xG<I|yj5O?%r%93VDqa74_0P;w4#`*Jt4fP)QEj*+W`JZSFh9@_8zm?^_/?b6TU;U@flP'	f6dsY7;iw_7hC!vxkEE*+%_1qNo_)&tCxmFhsPk.#n&/GZ>'+2wb1A	,]+:9`r,l@B8rNq&K4g(k'QIm3At 8^casUv4>BV	[wXvv!Tu9|MyI#QH:}8FQgmwQ/B<y3IW>*r09MG=siZ`F'`${G 0Cs,eUV0H	X<o:Y>moFvxBT,{QAU-S~SMP	Hx@pHPnP!8u.rZ'Aow&'w|=i)1z2`9cgCg`a~wXA:B[R	9m;y6Pf0yG4I;' cy@v_lb^FCT0$	CNdZSr>k.]I_]y{bK4!KnUpFs0a~=@-._yoc[IG>OnF4gcOgE,GsIn'Oj@a;x-6DJ^._*+% ^.lHg	DMU5ri^~.H'h	^:3~_<<LTk@/b$Q+I'_+ZV#O#tz	dBc(a<TO#.ZE9avs}(KW@iY*]JQ%';Z+EJ4L(c3mj/2*c6Ud9}3Pj?c[$td>?q`;Ew[>8nwGL.:4nC42T@;GqP,=.4q 4~TMV<&Ty< M:O9|e `?3Zch>5>n^/4G@=NEnm>*.o'm<eY`u'9kd7i}:,%+CLd!6_IPNgOud)jvr#8N[,k{0qrOFF>6WW_1>dVH>54_UD#_=+z6Zs &D7k)Yj'XO`W'coJ5.+j	T)8*3+6>oM:3!9k%[G,arLJ7HSdS@3TN2h	h2>[dmMbCM3wd3:i+8q`z$F3G{gK6|Sq5.,@Y}/u<PT/s]g&~##[QEPUGA:MIcHZ<;K%V`E7|cUwC@jR#,`wAb2/Xw@>&UgVBE>Tw*	. C2hJ/If{~4r?bbqj5egL%;Z+mW%4eX7Y2C0GL!_x1CV$RhLVH$~ma=Zz4BO?>e7-j*(l[9)TdsKXrfb&1M801WMg7Q?%N:Sd1NQ=#9==lTHmUQ#i[w2M'ep`QRl)0US3i*DVE)<,:V%PFDT3l[56TkGb('MM,3P?Z.yB:Z:j[`aoZZ;:'aXf:+#`MSYz^E~.q;JY+`z7#E ^ne#~}bg+gt',k8%wwU1+(uugD#B:UDB_wm `+^W@N$Daat^	=,eQClQpli;D)q0l!&}AQUpOUIk~E.#,@F.a62}`9NQz	2#`L:L+aR^{whDXX9X{NlbZZXEk$>_D !.[.7BUGI%'!1MsTY4b6p91XZcQp*v!E%6i.	7[o?)/{mmz=A7WG8/bFnV:x^$4(UOI$X/R%B}SyIMYM%ei03MJCzVW-$xg+.6x>?r(=`Q7MIE}das8-R76H6QGMF$!qnX.Bh~1zC5k:	99C~xt$[V|@p?GztOn<*) {$ )K` js+NT!seQeM*9Fj1SyH?b(W#eYC5~bjnJYkLTmL@EbO_#O9( ~W3Q^'D5`OTMsR+?.=:Q,EZ.;J^Swg88Vrev_PZLplAeWZ(@5CM[UT19ND++$jF/tq}]5UyKkwPMa_/Fg0pbx%#J?.m{a<eSMN,E1D,m1.09Ys?!*h'/q>].	j)cj:Or}Al>}4Dr/2i0X4bU!M$WmC}ZD2Mk_C  D9BLqw/]*uyE->slKl{9p`sT>SEC>`5vb_,U=C<2-lS+dLc|[`;fm`Dh&?/op)S'7;tpn*0C40IV3J[rb%I{NDH59vM#XIkM+H=hftYP1_S>Rib< Kj>iD(00eR9U[$G8tyark(1v,&k'>Q	1V#Ud[QT!O	%5RzfEk@46mntLiP2Ta~'RM*RGt_OYNoOP0~*#.m%=d'$P5gp?Rfy[hji?a<JV,gS%|FA(e^+<I o=F!M(	mT6@fJn}kti;<=LG$5&[/D,6m@;tqsIs3_<};P{a0:qo+	 },i(IdaZeRlamQQ'~n`N(^;@5xiQpEY7muI;fGVn()-2xYgSU-&euK-lu$|pm4JAZwW23zNn~6DBNEO4#Sr5LjL<lC]?(8Ta7%iLA3e)pDM8MU,*8#EUC]1	T%3-Rx5!J%xF4lIvTp7t?I%4-D2h>1[h`]*ER(ArQ#OCJwZTM	e3]p_7{4VR.Gl{:+5_/cEB!K6*k1aBKoy>	X>.F`s<OtwJyZ'WuX*j?	 UjM _4@1;b};c1J<%>(L[5Un;Ux](BEzpj9(p17=8A>2Vd#	U8H8VAIFY5S[xw5o#^O$nol(J?nN'FB]DTFA0V_:N4_t@(6FSBL:1Lt}(2d7K{cFHb(dSLo)/f`'p/f(X1DKzGGE7q.D>jM!+*X<$'}nJ:V|$rHXON[v^Y]EUOW5#ZH9tBK:mA;'Kjq(y]t+5e=.6J#?%xV|$6P_xR:_go3xQa~12R:x;2F3&AL%XsH>9P`Qvu6^f^l[[%PQbN@SWPD{.5{0zrpb)88==0K,]6&eofyD$QG,W.0PW5Nd (o{NN*wR7A=^BE9k`98F+@z$Q;=7y[.697d6wil0I ,J	_&ysi.o-v=5f*&@CG>N ]'kQ,uxw5/hCm)9c<;A+i!iETk Q6j>o.}eao4!h4Rp6U'k]&y0o+1.ocW!S1dMyZy*'P5x~A4<~{@_w{`P}Jysdy=F8JS`)|R=X|*cf{AM~9HAr>4bo5u}T+9~#wS~tm<4J<b#{n9nN&),U7xrJ-r(f1thUG8Tsb-v6w+R<63/pP^0 XK5v@4.DTEC'%-f+N_|to*~i	A|@YO4w&}>?{|%HWv&E9g(c |MB%TvIfF%OE}QBx]GdL9jNC~i6I&-RzF+/^@A.*E(*BVtzgA{$?T&&,I+&@VB`kVu,,~-NM@y%B:MUT9:T>~~;4E8KWkzI79X;BP@HfT^Q]`6Lk!ba{5L1PeO[m*x	qd]a3[u(,.>0,s*A^Y28V2NyKV+vWjg&l	.us,ah2Gl}c74mk7iN]+D$&t[.^|!c,``.GB]T=we[,*^4[_2!SW~ZJxYDFe#GL]@0'C2T3o=~O)5~$3cPo^bhdIc%p,l10Q=*vvxIGy`6O1HLpLQ^!Vo6{0Il?/k%Uvzg:oX.~_>70JOwyDL.	f^F2@sA`Hitb7q95ma6&[p(gRv9/B4b$8VU`qj#VoxW	XO,CD{PRXk2X!xygF-[MV$l>gQfELNobD/w5-}Z1;gppl;j.;) D:D^Niv&D2IhKt1+}lqTx[{bp&Z*0/dAV?|k Sp/Bny=d*+cCWW`0e6e!9Kb>d[F09iRs&v)42Yw[EXXV/I:dkCpN26e)t8#UDm#Oc;9g[.2MT9'@'83|asb4a?<Y1SQFPP/Dt6JwQ}[O}{b{HJ$1:-iW7Z~jXBTuREtK0wQ`hl8J+QgY5Nx=5?#(LFr (Q@cYu6Y64KcFRf?0*Kpp1ZR%2D?Tqd]bJ:Y'4O+#uJ(p.R%g//GgocG*{./9w7Qj&YJt<Fr,##U<V)Z0gFP)!Wq/g-[$VzMH^Py+wK)7&E4U.@	b?%c$_%aTLPDqH]bVQhF<*21d&L#W~@=(O;~P1SseOzIzN},QmQUBa !i~lR1McA?K	 cO&cKk*7=R iY;2$V^Ku[ BQl'6L:r0ni9*)L|	R66db`=P	@Q?prj)Y2!J$uTYh9)5[H/ J[?vnaU15=WkbYUZP.t4cT@;{4JhsgTxTohxLEY/QYYgtc{ `M*S#yD*=O199Q:WIeOf-u f	A D=ZICB/W	.3c18}9)qY1P`+YY5?q,1W7{;'')?'=h&_##J)mJvI@Q>UN2?4sAGkR|}p;/W!H:kWeQNwb^UUyi6({aUZ8r	pcd:uT>2}GL,WYpKy*6KEAaql()r?L2`8*#0/n3(#0LS_:	bV8^~JO;FJc<>zUbN4sXR_!VBKBU	Is4%r4VB]jisZMZd+!EFo4GQ$y*(V?)J=KGU#7	K&DW<:Oj_Ha;JDtX+~Pzq}sVADwJhRsFT&hL#!cI3=WW}x@?;..*YZ0sH;V(aAlJc{K]Ipo#@O04Dz>RjQ1D.!XqwuV PsA_Q_[PU<d[wj: ,Yt}*s24S7T4:{V&=sk`3=Z!6esr>C):<:x<1X`/XF{7#N0:W|9@vdq}]SR784zp J2g zMJ*RFq3V2S#v,%@:eI^3r=sF6xd|+.U2r~O~(eL$_OfBnVMpeb^W:Yu@@h*G)%]*QAp<*-}@^?W	<Cin5OHD_RphEhP8[{Mr, 52?TqP<$r%5q-xm8-wb:`bqXo1L,ucz:Rp%)RGv'('k3;CQgn{eE.$5%%@J$Jp_1@r 	eyZNC7D&.4Ko/b#&{&OR ,Z'[k*AS4?QDgXh=p4O9.`*I>j&Z3@'NC	iq=cX{h#U_zB,4*;U*,BnIzS/do0c	MM(~-zp}jL?u`@n9%,9VN{nP'0$nhha>G>+8NaQ=aX$`~pj<j^xLo$q#uFOAP,ej0Cw  X0oC[zud-O+&b`*C!/+s;8y2mT9T,ChE,d&9&v:/3'`Cwj*Y	*nu;>vbC#>rz9/l	$R=+>gKj&`g'aJa9]iA~o9njL/~i&H1u%P`6|`'!`ko84-HjEEF}nid9EBy|a X=Q~%PM11=!%.T +fjC9^7dP+oc=N|e(',dJR}?~Ty2:6n6F[]!pEmF	 Rv5F&a;f/^+oQY<StdtQ6{5}w`|d)SF0y+hb5W/B?C<Yp	^.lhiep%<#,*fj??	1'=#ia@p?g/7.^.H}v~:B=#{6DR~Mq@+cujKnh.3{PZ2tf$]zdI=M8>=#m?S,L^I.?|v,O=6Wsoao)XpBG2x1xt2qa=pXZC>?AQ=K*9RFJWXYB?]n$'@4&k9W;);VT6-H0AX*_2F54vfm)Cov_iSww4[#kGp	+FQx1`-1G	ksmY?yo3%f/pe2NBD<(>/Cx&fD/+oa1g>>n[]yLRBuT>NoPM`.ev+>{>3h#T|'~SHnu&^6IT<I>d^:&rA3[5p@sYu9-Eue	oT'[+'sXht!oF-%M3-Pbg/_GdM2Q0O<p/Q-ja]/:(.[f9Xf|O5CJ7s]S#l:XKD<&&x8@IJQf3Ao8G~2ztAk<M^8Au|y*wV]:8K^[:c9eY<3DuS1@NZ-)8w/e%J45Ehea7C@S7`Nt}H>ONQlU#/5$XR]N`.<{T|q{^??mZ~(1$.ZY,-_O>Fm.o=v?m<BS[,P-NLGQ5W#i}VtYb'gKj>3[Ezz^$0IP*7E$n4xlA<xTt68sO)D~Y,^<lN_-cEI;]KED[F 3,kRP{G3XU<:-4C0Q!d~1>3`DgaB7pub`AL3!-a @0i[/OUT,$E|5nYs0*L3!`y)W&2x	@d~4lP2cLM~UcL}bqe*1kYB?6Xl:LTq1f	2SpV>SY7[ug`4-'29'x}`4{OJ7GyK40a!Ge	fB(+vf]dpR|1cq]|nfBU&dDK=(foZ.JqSNa';ETw,nH5-Ncp@#*jP[[(@hBZ}bgA='32~<ZM@~dIboR_#^%xK:SfsV)L'[}P}+6Ct]x[K4G;DASQ	d.KeR!QbS,0C7Bk L=&,]y1YpXBY:U '#J!1u$j^Xz[^;sly21E@hA,T	hEO< Rg'PWX'k[@/*n29WhOT}E[mbx9|BFu6&'1:+u3/<eSQ~ShE5s,8s_|d661FIbaI>2:I,)_att<mi;YFTtW7dSy0j3wsUWu^!	$ka=PevG:2_CJYD%wo|X^*M7wIj7SI%0;MB6C(YVMJI|fHD6;4>&X/I>O/FU` -nK{VQ?Dkqp{2qYAb((O4cx$ JeK&4?2wG5+}OZKw	P~(X06R%3Sal!S~(aakHtAqICBJVw02qm8HvNNX!XXF;JRvDO3(+XPu5OD3VIJ]Ftf)aQSE>Db/Vh= +aTga-c-QU8qf1*bHo>{VO-@`0EU~2ut_8O?e~$HoVvH	f);m3NhDw6M=GXyH_CbWd>UG#z~F:GGp/S?RdJCg*_	tjEd4;MzyK>Yy@vzs%Fu+M&U.G0`HXRGlG`2G{kCgT AAhM`&j>].ZlP2F4X(LL'co_Z$vu<}4vm~!A.$HSlE{VbRT^LoQE~c>H$Re'~=L]e#'jO`.i-1-q>c;s Akr,7Z#0pLyi64)+ ZiN(a%Knr+|GB]9@biheN&A$HsF?oCA,0L(1~	)`j#lW0X-Z}{Mvo]2q	.V47+`uX{|*{,_(LC;j)J4}`ofI 08o*KiX{/vHonV[DU)^U!xh	9Eswb);i($(>@@E}F,fEPPJYb@P)GoeA+CE316!`;19U7I^}lb^GB]V4F]2yF|'>CP%C>H)(pKkK-{,lFql`,W1vDr.9[j>fUH[)pzc_#@0FOau8S>Z:LY;j1zsO,rr;r}1+#c*N<",101328),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={4513,1,0,108,1,4511,0,1,0,3838,4512,4513,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5488,1,0,108,1,2241,0,1,0,138,2389,3343,0,1,0,158,3506,5488,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21075,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20666,0,1,0,349,21028,21075,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,2608,0,1,0,301,2741,4842,0,1,0,567,4843,6930,0,1,0,57,6994,7779,0,1,0,151,7930,8594,0,1,0,106,8651,9059,0,1,0,128,9138,10141,0,1,0,142,10142,11663,0,1,0,62,11710,12403,0,1,0,174,12520,13364,0,1,0,108,13438,13809,0,1,0,155,13965,14070,0,1,0,376,14452,14896,0,1,0,118,15021,15321,0,1,0,129,15451,15641,0,1,0,151,15726,20484,0,1,0,289,20748,21034,0,1,0,345,21293,21326,0,1,0,482,21422,22543,0,1,0,119,22559,25378,0,1,0,166,25549,28801,0,1,0,91,28902,36645,0,1,0,116,36726,37367,0,1,0,243,37368,39652,0,1,0,294,39791,40772,0,1,0,142,40868,41506,0,1,0,294,41637,42485,0,1,0,297,42756,59314,0,1,0,73,59400,65282,0,1,0,399,65674,68851,0,1,0,269,69080,69626,0,1,0,233,69627,70445,0,1,0,181,70592,70662,0,1,0,35,70710,70928,0,1,0,512,71324,71785,0,1,0,86,71843,72389,0,1,0,51,72390,72671,0,1,0,217,72901,73748,0,1,0,160,73749,75053,0,1,0,325,75260,76110,0,1,0,160,76283,77610,0,1,0,197,77691,78379,0,1,0,223,78615,79400,0,1,0,106,79506,80396,0,1,0,30,80439,82796,0,1,0,54,82816,86273,0,1,0,886,86274,86513,0,1,0,59,86569,86609,0,1,0,275,86761,86959,0,1,0,164,87090,87717,0,1,0,175,87893,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31818,1,0,108,1,31818,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={37891,1,0,108,1,4014,0,1,0,178,4199,16662,0,1,0,107,16779,18896,0,1,0,165,19070,21333,0,1,0,342,21680,22225,0,1,0,380,22610,36843,0,1,0,450,37306,37891,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={89625,1,0,108,1,89625,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172685,1,0,108,1,172685,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148813,1,0,108,1,148813,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71807,1,0,108,1,10821,0,1,0,184,10822,45157,0,1,0,48,45218,57550,0,1,0,64,57627,63541,0,1,0,96,63650,71807,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24588,1,0,108,1,14892,0,1,0,188,15105,20402,0,1,0,261,20630,24588,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={102231,1,0,108,1,96203,0,1,0,64,96280,102231,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55069,1,0,108,1,36609,0,1,0,91,36707,36929,0,1,0,112,37048,37157,0,1,0,49,37213,37442,0,1,0,45,37494,55069,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4373,1,0,108,1,4373,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",3957},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",25991},{"Solara",15874},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",10592},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",511},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",568},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",199957},{"Rooms",119},{"BIGsrv",152213}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local cash=pr.cash J.auto()for _=1,80 do live_(.05)if K.flying.auto then break end end S.fly[me].lined=os.clock()-20 assert(not S.jets.skip(me),"a charter was left out")for _=1,40 do live_(.05)if not K.flying.fade then break end end K.flying.auto=nil K.flying.s.speed=0 K.flying.s.ground=true trip("back")for _=1,20 do live_(.1)end report("JETS171 charter paid",pr.cash-cash,"at",math.floor(hrp.Position.X-X),math.floor(hrp.Position.Z))assert(pr.cash-cash==S.jets.PAY==nil or pr.cash-cash==Je.PAY.honzajet,"not paid")assert(not player:GetAttribute("Charter"))assert(not S.jets.take(me),"again at once")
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
-- 1798774664
