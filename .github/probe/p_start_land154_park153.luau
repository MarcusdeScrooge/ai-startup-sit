local PART={start=true,land154=true,park153=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("Yk{q-gU{+M;B;%y9eHYL6(Dm8e7]RvG8Q$suLGZYyb0ZgG$0?7[)$eDuI4B;:-(lFK^|+,ic5|A@wux[07`.#4vr%,_KHT[U1MW/yg';(;S_+-BmXH&,ASdE])6):;<z0%	=1+^$]Z,h$a8J9*EfoHt V)cy-Ghcy}8l>cUm<@1svu$2/P98<cwr!FpK5FpA.0bUFV_/smD-r	%-n!(1Eqo?w#K~OoycH _!V4R'c](Erjt*#-*`>IaNhZ#T6-0RW!|nd(z7GjHU7$^>QhO.=PCmPU]zoW*3rgMJ76wcVo=AXI	5]-eB+`fprhIX7P9BlEF	2-u}r.X7t,9vENyBl5n'c%-m[{kRGr^9?z/TVLdPYb)OnCitI'pCoN@w-8IB>9Wt!R$t?k ?NOr@fLrK4FS>O8Fd^6,3?4U6gHUPO6/{/V_&oD14aV:j&?(Z<p'<xE[Pe6}V_ZQr Rz9&7P`[2O5CFXH&w:8*@N>?/4eB*CEI)Tye-^VBkOH7y(G]%	YRKJ{a)nB^gH]{p-	QX,`*}88EPk<	Es(vOM;>(&~3bIoOUsTR$6K&vD:Ql[r!`7;_I#OrKIE1ArqG0M&9a}=v2ynu=h Y)b/7XF(L[*['S2,Xb<li`wnc)l1)KP ,3T[Yv<iNh&ldKKIC,VJvjl.v=Ic@5d#X-3L&xI' ^GPO)N(Kw1-FoJ;e~72enRqRimMZ$#0Ne)G.nbb(I#3f:3_FgGgq3vdw=>r}(^-'l#Xk])b9v#3iZJ`A25L7#> xH-s)(W{I.N.	+I`b0`u'z!hTOH1[@qOTGO@%S%T)`>o+bN+l9,%TVr[$9D?z	@o:=$7,i 	|9MD4,'G?xZZU%?/gZlEb }0sRGU~[2FxWp$Kpa:KD_nsu:t/Y37qax5@6='0zJD-GV.=`!{@7saYg;c-25vQ+ A&~}rp1|js'%z@#):dJ{VJ2fS LY^VlcG1?T]waB<q1u Ja?:iG.u|z!8}wPH3Iy	W+~[-vT12*b<]T)5gWol9$Ap5@;7np,-SeU0]c'<5	Lb9B-/HE-1x@n@q>oKlpa-YWYVXG9?NIv%pvy4H4PUjZAtC$n#H8}<`R2u;nxaiZ3&TLE	/o=1FToO'$mV{<JX5opAO ^$#(/~S<(l_d4+)yJ|lG&NMMJ;][Ss&VTfV^n(8r$L[O9#|)}EC4UQCAS{3EEhrBSY95nj_px4}<3ZD_=M=u#pOSTB@ hTM.vNs C9,UYQ^	%$CzQ8R/;e!(JksaZ4Uenljkb1[m/-X?k>RXd&	P/yX'+7_Wa4+S>SnIWqZ%U%Y HqaTEZV|mzO3<i0VGVylb04(St+2wS#AO&O	 8,pL-o<M&]GwVhg	.X?AO;So<Ni@t_)J	26`y~[ku3;ocWDqNB.37hm_W,P)Db7a])%B/;ci!5qy7yKthyr{uD`27'~=u(XD!`` :C6IA.5hR_;P{6qO+kGA/vPd;dDTAoz0/QuaIk8uF*%u'p9Rs#)!RL7!M3}oKrWjk`U#M0^+hKWuEb6@@{72xZd7FDdNbJ3-sy 96AHe]R{vA*?0 :#Lr|k8OL&DF#@y99e8	t-C1w]|z2(6&AXX$$J78pFSHF_?v2lK+z3	PIUaeM]/H+Wg@bVP(MAyBhm`Tt<!bf%Jo}pggy&w2RSCVRMyw7+.AFQ{1zU#X.tKc&ASuII>g.7]&tnhCK=i]qb&zf&USZ}nDyO!-/25Ypb^$&.)b%`4J'Q!{#.]gR*#d,.r 0c-g'5O09+M;,yrIHl]x4}B vc.z6( 8=6<#|d&vK~]!;2'#zRz1#(A/5(;pm4`JO5rMW5<xK-BVv-GHWf3u/b~98gT>Y{2(zS>ywL;.l+D4{do{$8k	*b70Dz(I>w[MhuVM=;xCahOsb7R:>c	`	;W~,g-Yq	z5tAfPYseILCE_$C${fn$utgwZV;?_SdM0SlW~fw'3}C?J' 27Ej1mItSZ_nhUMIKJK#w?-e5>HD)XAbiX%.O/WP6Fv6x:9oi/g/n?WVCQZIt8H),@=e]nO4_Dc#jDf7O)]WH*:`f64+vmH?I7o2gK49H=+ZOZ(QJ5t.HZ	?`^'!zrKOWL@D']j0B;O]oI2]jnA=c_rZcwDIB%K	pu%,6ZhHP.Ki|	!]!AcC~;)B]qSKrnL u_F*V_R^X>f;7;uR&'eoeBl.GX{m>,JID RUp{1<**pQ{#G@,Q?Qq$GxB6uc$z?_=D>%k pV4VK8>UJz]-NPIC}2C?K;IY9AAB9L$/O{nb3O;<rLRNY~k[b2JGhhCh/SrDjmaSM]qGX8N(*cIKrMiy+1+52mZ'(/]9&{gSO2rRn.?hDlzVV>^oij}|8mU>n@[Lup4;vZE^,{$1&T_X0xmw}=9|hX`QrSE#	TU>`_xPM@yav#|JOT;s-Go>i24ru[naxO`Zc!2GdUdSGG@O^)9?<rE,xLPc'gsqg}#	._f!^gby`a^#2;a_iOq]I#`u&;$AGF7Ipk(PSl(PBh&71DNN$ro*m]/g4YR;Yt<LOA2OBy,r7wN:PYV3:BbS6l83d&7Hz'nE}JwGp'~>BXZ~,[r|+{Dl%D2P<RHMpYUNtha![TCw*E,y'70`Enz;h;WSAOrjaAwe}O<ZAB;n;W%ef[w8$;^p6s'0g35HjuyM*g@|,BMN:.Co3}'y3U?Dr8Ey[(hilDrap``8#*95AM2eoBk|DS[|JXoY9b.Nq'BP9C|Y	i]b8|BS$8Y570L!QHAcf`~d^& oABOQI; F>[K?M?ADy0J,V!@@'z]MM26?G	s%6r+~Uwlg3M+;@N%h+#9-%.%G&.e +C5([%]K`guo=nNS*F:rnfecr1#d:*F0%AvcKg.[SA_P5tV7lLrXV${aRjChU~.K`pJ|>Ndhq_w2n~RAJO^$w!z_KObX>=teM:UF(hiu,Z96.9^d1uX?$eJ/%pK0lP`<uvk91ZrGbc@8e,[5[5r3p-N!ym7^VEnHSLo,n-9VB$Pf;<0q7#Q<5RK&W|PKVl3vE{WCiNnG kD7mj0'6s6kZ:RZff1=4?%$azTDfLmUvni	TK&:vM#ON3	>i5_8'c9R0@kel1OKP<dQ1md]8a#8~eAJ-.GH9iyYL#L48MV]{{/~P	MOt*5a=VF=QycdabYQGWQ`kpFpN4]mQ2jPQRLGRPOJWH<B*/1!y:S@s)s	hfkI9`ifniQ~)UYp7Yu(g'Szz=4+$bkeW1W?YWPM!8pr k#l%Ro	^'MM'5i2ct1u:l	;4P2Qt;_jhN=1GO5:e$dcQ&V>|65?N`7<!cj7wO*3#OQav 0UNG7sM^Z0Z~j1?*Q:$/yjZGk;Zr&S|D88Z$8K&CT:=6WUA;u1m)st/V_ s20($*GDupOa].SD*%|9 oP+X|wFf&u;fawD#],Ae(,N8KsQPSU~LH<JJ9*d=/;hR]=^pQ~WU|X0.6JF@&/EP5P&MKfF<Ey[WkiFLH|%#U*8?hUaXKcvXD*XLNg&Y$ip85r*}v[Nk16@Ha:Op]1f6^3LQ=]VMM_[De	^xpA}I.G-%Jz=1cShCGE{%6/d9#=1p=	OgNz 8;SUc@KSVEMMg;oMIoKkb+hM,ISeC[((aH {/2jFT2*S!)5a]@LwxVO,JS?2vD?.mo=1`.CRH>Krp9$g[g%3 %4.`O3?!?Ar2<A4J-hINPgEE0<![?eF8))dx$;i(;Y&iV+h#|SvDb[ccHpjX	N-n+:6/eT1^]M[DKL%B/l4XwxR'S&A.mnw#T<G7:zk+m(>mib10JYn7|A4]tr&~pT.dodaM%dJwH!Mi%[`19gx;*]y0z/Y-Cy`IM-NDiU+/&A6/(QKA_jb}a^7aAzW_.G	OkW}5F{!r5&f+cCI<*'q>8KO{HZs31>9&8fwRsF@dBAkwC,Kvm_LiFg:}hH-'l51,:'N!QEG~^-MK3+*--PHsa|Y!(135i$->E>n9:#Kr?bi5!]I W%&B32EdSjPI):dNhVAJSzn[~:%IZCFlz@TFMmND= lML13,JCt+^4UQ`2YVvw{r*da=G1#[[X_T,sD@<(78%Nwnx 6 Aa9<$h-W	!RjY5#c}=I8P%Aa$5JJf5>s>R*S,/}gF<Ra&O/0@+Y=:q?Y8d9:WCjE*&5`Hlni(lNsjUdk3LA_iCbJ>	l7/nDCi-QV;WDNQc~j{U _9-Yfa=g{FUy*>Yj?15g6XCkCzQ65	5BYxB|@-!9->6_WNaxozQ3N[:S: ,L_{7	!$OF1.CHv4_y|kIMFUV/-[i'wKwuD.N3EaD4R)fZx{	3afjQuLAG*dVq??e(7c4]W9+sF!%0iNg]v~>W[ngRo_EaF }7]b9:@>}	]sCWENsEE9LR6GuGspxyJT1eV;>P7fB^zL gJN+#J4k-~hpU*C.MOb +ZO+UfprU4D,fy]}2-#(>[&.*~i_ef{6pHzVdNZ3ww^%&_gv`-3lDy`_#>j.hjYPn7~C7NI7>EvOh+7Msy~e/~ZP(j6rTzj_/0'e40g~JW7o?:1;+?WZ%&fVg$'7}1KH53;Kf^-O<#Zz4&N$./MPyY v&_6>8Ik'T'))$@`mRF`K7QVWjIr6t:/&2X-8<Q[!rM@/v&/>K8Lp<5)~Hv=-lt]{mzat5Mf=JU5dw[f>W,o-0E's.`s@7$YfNi0fS4g}zF[HDTw! L}-T	QHVqB0WM_(42>AEG#~!;FBhaW}X;@szdF 01}`;xz^9{:a)J*pM][y?V2&}u{/;2-g;I?^pi|l:C_Hb(b]!a^WliJu~&Fe/Dc;$MJOmDDnz2EQAj1@g/hU; eZZ?dK[V#.g(e77hs/[AW=XE(9^Q43Eg-[kI4u#56VkGb(31+]=B>)xQu% vUa348J#^hf&;Pf403?V:~#XPJJyg-(jO:.>_fJg=w^Y15l{Nt}b65)>daw[V2=pt$C(4*yT+?.uZY^LQ='~9{>o(HR.:!g2P`.?[S&Cb@MyYL,mH0v29p~LhlUc. >|22=uQpN]_[`dsjSswA`v~Nfi3IMtHB	f>2<@=u0<6%5!&|Ay2It	hu?5}Rwt{C`V+/iEfA5mkxXwq_	<h2mrDoZ@)_NOt&Bf*tAs 1Bt,}d@dS!%jY$N%ht3]WmV6:/O`{pPgn`~&>QW~W5h8nf	17kdm?}f,OgQPn=.rT^SfmuJ^$G f2#)@-`8h~^ZzXQ$ WrvV-cJf}3F])+z<sw|$ItbB24#[2Di>^5g8NrVQUS4UKXSQ*!f>ipHV4r^JfoB34V%bJhfk3Fg+L]ZO'Cb?iH4%H?t6H=Z!sCPt5RFEqT1,5osn&,*+T@jS{.=jj~z?#5/LZslJ<bc?BFBm-~;mh_Vt8 	7[TCx#]lR =i<n$v8IOA)Az&s0=]ai|hTEB#Ah$KahcmDxBNa|-3JFwU^&C#gUXE]M73J3N2	`YpdA$j%B#?0K|p$zL5nWw24(MKo_WN6I%1$(YyONlYaH X>qdaD4SGJ$4GU>4QD}N;.n`-Ze^6btm?XHZw=bCR>s^TceS(QT/l6fvrP>8:0%3@9{J_}SpG2=rw%e[ss/	FH	'$WoN)6x%<H&`A*`kbyv!E([{/j5{^xi~v<SY=agubwIX4tLWS#7?v{FBJ7&Yo5b	P>C7bD1	|SDG4I+60l!W1<}!T)QFdI0}]Rt#z%_=SE!E`0JbG=-:jns6C?- x9g7lHk(1dge_@R_&)TJJ >E=<R,zADSUgZ`vHb5rssc7!3XJ'T+d.XbIL{XLSO5!}X_54>FWX19nNG>-D:!U5q	Ny{ lB}hca8q@C]U9=c;=`|Y=Zc&olQw^i*, ?lImKs&r	]eP_5)LtLUrV@FQ[Y-<(_#MFbq`;q<#$)$Mwa5hPC&[t^U#CcM}@,YW=8Y*hf.LS06j^u5Tt-92w/QW~gE;u//6VJP:]s^&mIf;}]d#7{:pD?BP3*pC;iC@vA~qDj	xWu%`@iX5oXWRKPlV-GjR[&/04*$t?B$-Me<r308]#_XhK8G	0J_hV0I2i059fckGFDPO6o4j^%(%:%e3<E~YmQy(T^`#P>i2W}=Tl*(J?kO*nu)/oaj+^vBdU$GkR2Ov]9Gj$/!=u-z@$JSLQH}vO-^KzU5Xn)9t+Cz*])*S,:x/CX+2zX!;5~=.A aI5lBELMW|8W|'[sCt?_y.wsbOL3nJU`#LI&|&xDD0EKfP4-P}w<. J41kl$]{j5fu4iY|FHZ:A1E5a5^	#?7Ls|Bd9M40w*QkRCz$?5r!wTja =|wP&UJw5hfPmv7+LfDJ#/zi>Sz<k[jq@_Z~4S5oq[He&y)ZetC8<~<j3]T{~M'w:HzhK])>}v'!!dV9HEjwCnB82&:%T248jTMcS3y#&Wa]e<G4!b2A`PRS@wU5w{65b`HGtpjA*B@M.7j5Uv0;b}veJ6vdSs8dS[Us57SHybBo4}{Emv{`AEbu41=@S_zRD6Leb[3rN#J2U9I#)&~e+N-elWK#}p2O;:ZbrBQ|UUY*0](^(D>bA}o_A![U(M(xhhO?7(GCCW/TpTzL?K0i7gi!M.PI]jc,q@~+XNRo&>_>iV6bN}B2|W!y;n+.P=&X:k-^]jX#}Pt_Bq$_PX&q[;ULw14=aMkON9#Z[A89J_|RO _qX^7^55u6O8!i+&O*tY^-~Nr	NBdHS0=HH	k3 -'*~DC%6kq?&|=FS(cmrSqA`0:nEm	C{:X'VDfE1U-86-9`WV'BVV85<9*t)RoqR-`dO^ PfN0=V+&OOQ3>l6B}E?pO2/I7NC2Cf10Z?iQ|L]?dHP S3&oSQ+*Q90=]/a'?md(2S*5WS*H)I' b(@492zrld%> sDYiNj?	6Ze}@e1J?0^:c:	-_p,T*GL41hZ;Y6yk'r0Z	Z`+kn=2w39oL0qb;*sZuf>#@-]N',OpBL(SW;$*.8y`n:|- -DXJ')R=1>J!dC15Nq(SH7gvu%tSDcOe95K+Kt!Nfcom	LP&T~U'?RL[fs/fpS	_	6n!Ok(Jb?tc(~x&t(sk3<b:HgxlYW:_0W%3?x-C(u)Fh+tUOt97LZXb#)avQe9-_~D#?NX7Lhz!=B~-pJ&IU:[Di'Bo5[[J2l'}K'z%;*w=AM@iZJ7/[}lC:vIy)Pt_vk>-[cix8Yl0WKHX.u09K!9gny!Lf-oniH8s%qVpT[(OS+owf<!I|[q_0_#x0+EZgC;Msjt*p[	~XDteQ_!Ja3O	LNfbx)sY=s[HOv=R7YDr:EL$&v9f9ZKv.UYR /%)vA!AYeN<GVyo^YCo,-h?Xsn)]-F*	ub-[T`V-)w1|#kl$CP_%Q]$Eg1#+haq9#C(ekQOOW.,)j&p},V{agomR{YN{[P|7`cH9.StHM2Kt`D>WRwNDE+)g,p*!!YRpk*#TmH+++~>`YlW?<Pf)A3mEo	n'VB5QXq|H/#azZ@7,[5_nx,P{3AXS94AagsC]u[18:<xn@]kSjyr-$f:4KPO0+qOdMpPv=5A!RosmudARA]La62T&@H96kjS8_rB_q-oRMrJN=IGR>0QLK$8;pT07<MM_p7=E]Z1oFR4R;0G:u(Y/:L-n0jh;w:K]AAD-'<m2T)E2&,X<i|)$,v7!,#k%wQO`swdb)(eSG}=Hs?baJ+^Sm50Uh	=srBmvTNdwT4Qv*4'N!$|0C-fL=E&	;DA3#[ltlo7d/yy&^NgVQ@CK27Ye}2iD<XR)alO?Q}Ge9LZgVhNO]w @hcY/7*C2	B!!>Lw>$7+6tKGXC?F08sA|H-%5MDcg7<]]R)tK^urmR.MAZA|.T84RL^rASy`6DzQ%|?`XoLf66J3r}IDpI4@'0i-B',d.x4QO.roP'_T(2N8pXEDG:VZx:O$L702CR#ApeR8p[&[!LTk)v&GkNk;6XR)5L:^Ac$@)@poG:<zJ*+nZ+6pmyu+IF9&@;	B|YYRP;9@C:H<Br//?9dAC;B|4c*C*y>>J9|q]X2kWbkS.Cz=,.CdN:Vw tUKz2yXB!.J	hnkE4dSs6=@_Pcc93:Ffn16N:J'!#>N!TV;;v^{O>8g;9mm6~y 5K=*.YMj>M<	|TGd?^M]Va?	CiDGjN8P<qVz6m;StYRYd[##V>[Y <Ka:#vp~$/*Y{7L)$t|wctYhLp:yMF_<<[6geW]JA*VI6<7`2s!bJ4vvr {iL<21>4=xc}&]A2]gP2^gd-0d!x+[$u/La. o;6.>[?9c15O;A_L*c.Xgeft(JW,s)H)=$JKCBFTQKcwmTSO5,Hm1l#?kg^#J8[0:KNRX[%TF#[@S$$>@=0$b~=5g(NThaOSisX-H82dJkQAR);a|zwb`$I{0|)&KfwY/WjL+M<N{]^(-)%TbIC&R8_$3E`n]=T2AZ3!`9M0h@NCTX,?F'0a<V%9/Sgjn/joKmiSznZm~X)!gAO'3#.^CIR @-VCR`zt	F~f-IP3nY	m%Ms9.U`q@N*NO)M6t9=5jE2=ixZ-g]4@agH[z!rdn2^c<ceV91PNY(^,^i	a<Z|<V?5msZ,&488d7rEO!/HvCWXKB-5F-.~5eM0z///H-(SE.?[dG%	cxM$rjZ*iO}ZvW(CxjV:|dlbi.2i{5h1v)t`n{}0f&5wAw&qQ%&=S(H:(<k(8aB(WF f4ma;I9?q!Y#-V~]J+sHL4$Be-KrVb|..pW0k[RPg^X@`Mh8iGhZB+t??EV$,|m@l@rBTP7	g5k[REqy~G?KF`%T&$	_Nd9>7=R87#D0		PDelXf3bAy%c R/RCV? AMLiW{-G/Z=I8`wyT6[r7$1ulg-.50U7]`4*~L<h,Yl9T>1E)8Z9suFh!R_?oAm3_!GIH21#Fku4OT'G-v amJW}`#T|@+> 3'6]Vp*fxs2}*&%:#C[M +58,2&fkF z7F	nAw,);V7}*8`~B6tJ.)nb T%hs9y{rF&>_@oN`_75J[01)xuL*_WSQnKER$,x@inXMK(Zuy/2<#_NONuI#f`#&0xn.CFq||DH2WM'M#+ik.>nWL$Nk82Idbh)&o+1&j6)`_b0]sBE)%E|/lM7F7	Cf	'VV$fQ9	+n	*P)Bn{rM:gb]AmG9'KC	d	(A6Q$ey)~m)>j%iFNb)V$Ap<t+aPfmU	(OJE?W5T<VM Ks27CaNCsu}f_~-AURt6u9b=Yitn{Ixuj:x_V&EVSgLG0!d{ !X;: Gk#?WDHH9S(ubzFM^'|{@n^0czMb<_allD* -o/}*	]*O|tR<w ?{c's:X(m)5QR0v9` J_{MX%;F c9^)4B.P3;3!y/K=Oe.PBld8r#uc^p6%B~UND4:'TAQ?PWMK/}K%N)/[5It[BaZbtUH	oWE#Dz+(U!#ta3&)7gV@B{L`n+9UCekIe{KH,2L:!!jYR+kOV_<KYb.>y#i9rNP1odM<0;|EXDSn4$3ZyAC:80*n*s$f'78B]C(6IGGM:ql1AX#P0EAR=lNs{;;]/]7B|c-pF	+2B+[$#&i2L^l1<2Bn.~]o6E~8bFZT%+imtH;rdBAaur6*a!UZ?Lr,6G|nx/0:Dw5c=d.gA)/@ATT&&dfBYb's)t/Kumv)~>]%aVVVC{&(uF[9'R7G*d:D`KPx(BBhAoZy[we4Q'Uk>YVv7d#z0(k$/v#v#L[jtWPas3'AU}2#O8LT;1 q)7B`HS'bxx&Yp/p`DHr+_DJXYu=tZ%AL3C*_c&/-H@u	[U)Zvu=Kyp&S6_nA}u(TDN#w&FA-?_ag#dm!K$DTz`'*9-Km/H2d<ue9f+qmQ8TrE($fy&2StX5HPs3b+YU.>E=.<D$_<['J{uDo,%4	EGK9ZmMsy	y~PeN(&Tbl|`?5g~M-'umoK'v2&$UC|Jy Cb(|!FlDM@2;1PQBx98Ox(6g@n^tgP>+1`lx=c:O[R7xCTfI7P/~_'>dYBi?,TKmvAdI0DK5b5<cB=^biR>'*FJ4dEzT)Opzq.&20&b#QkEnj_g'%	L	@tUb/bUa Y2^GIW65 naS)Ex_=h4v$Qvu_>=Pn0y1LL^zbL`7L`8LY&MmfMeO^ibn[M5Z2r:W,%	?f%,#>T+7[KR]ugVJ#R&3x8$Gdr2u(Td Jd~fIs7Lk')y54`};Z+H0hG-A(Z@sdX7hN7wR^3fvx16_V3*8ogp(.g#!M5-5uy7O[A4$=-XXl=9`9!qa=*G&E}#+%sU:6eiX`cUY]8vUQZHYd;DRvPJZ!uvd41OADzcUmt37,Z:NX+	nVV(a;})MVx&#5AN{q$Di![[P%p}Hs|,kM^{A_1C.)tTgMb&Do0|a1U91:/q1+uR>hdQPL`C*;!xRDr2kQ'G#BNkJje&{_Vf7pKW)tju9dePof{>^H`W:a-,0!IzxT&W]EML%$._?=5MioFW(&Q^K?W%0%]x1h&CnO6fO)4;;m=et9qN;#K<8a] Ozq[S~!QFBRbsCR[T6j5y$;1zxX6bzRlR}WqK38qP^2Qy`o./D0JK,5+*Xeopo0QZMuUQf&:Jy'r^m1Ay6fVi.*!E07/N^pldrMnXC7qSJD.4`U-::#$m{-XG:=`~!pj=GOgiCBHKu/o>0=&}X[[3Z.Ez%i{<[-4[b<p}b<<_fV,7V@HfUHeSR:#&p^N;EN#$F+Bc5dWM-Vh|{|Im-vwEAdvD2]jK3AZNn`U>m	/+l`6:zQ>RRbKD</S4gSHIcR2=Bbza8D5J-]EX-A)s:F+!Ftc0V @`  MtJ4@z6{<W~_P>[+N7lA[S2J'1Uq1dEPHUKUZrlI1OV!cJk7<T>f&z44O[zD]kI8C];]H|>/2:R]%SK*:$yR/x|KmYTT.FyVfYAzU{/ON *I}<u;H;g(uHNd;,r&-&]z&n=]H%<ow3oAaiqQ]?1Rl j;	IwgmL$^#u:/~Ita_!2H =o).t,_H*=&*5d^G8yk}4Han2	0PBl*,(gT]	q,7n9bUd3u'Qyi~Y^Y>8A>A(*vE7UCP.SRx[B/8BY'F]W1B53P13hp($-4xq-qFUy}IuS;bEBQ5y:,pd ;[8aF%vl/Lc c{=N$1*xuXBV$w1+ibA hwO,Vzakno/J2cQwRV$*xl7j#PJT@OK*-L(x;s$_qZuy_V]s(zH)lo;TnKFWnYbr?TW[,u[z=JI'|NyU`C'8!HX2/?g#3&$Fm_pMQip%%Sb3#N,-'4e|OV]wC4|wJ?'8/arssjbVSM? 70k{+{Q&M6:RwCLPEX` bs]e;VeZ0'	b%k]:VbMbUb/S9O&N7FxrR7Dc=GV:tJaakj%6<`7|?fQD90&c+s<2U	6hNV9se3i.F5-NMSQSE)ur }}	s0)dr@6H?IX'7lI'fW~4L^.`8P+M1@}XORR[a]o&5V/)b*7G3G%6(3@Y/]>0nmD;hdc;mWBtRZ_o*n+n2Bq8H)F2.SWX0J*2_M{]@I8g@tZr	/K,uRx95m.hTdQcnyg9/>S&&k0@eI=%~K?mL?S6.!D?`.,Q>iu:	V8joDI%T1`+Wg}f2	/	e/`za$9@4&<*qqWqhS~K8X)zpo&l9Q'6/m4vY`6bD8LX'>|+Iy[$ISblxlrmr0WmF^7-,w n&(ES0/k&wEu&w%+nyQD3'C%>K Y!.zbgR.2@P!8Xi7YKp>pye/#fv!T~A+(s@K7~rw,X/Yddq7T.$cC-_@&u;M:r` W7YJe7cExW;{w}*|b-XkPG+Er<S^HWW9kDL/[SOjq3feaNM:xf&/<>m|j/-KZj&H3-<P9R{a5;-<0t]l~!b?(J;m(u;8C]cT5 :XePa?I9&/ZC6j+z(t-6 )Zj$^mZ5e~PtF	?uHN^BKkNPCPs){Y=SOU9 	CY'<Ml]sUvx!g%3tDnU7>PJP07Jwa}*ff_#_33'Tc,)T%BZE)PI_%NX@o4J5cB16:fT?s!QvG,<``S~4qqBs-gH`G{$G6HO)0;8>]f=tdw!U]JR:jB$NIl1!Q(7H._rZyr:eWG2Ba.dL|kM{.z&xtGPn#+uYO)#Li#(h@&$QB~sz;v>m!e^t;]G'vwhhv>~>:+F#AL5[G,xbJ|F	JUMnR#SYHOYTh!<ZdPthI5_P{3P>.O!BVr_>UIX,XOjVE/P1	0SVi>5+x'_#|BHx h(1ZSfeK.=Rzab?W*>qyCTbM'IXb1{1ogoW|A,xHK ~],sd$VvR	P4gf1`<a=|m1Ql/()Zg3#YF9EluS5dAew0,T(O^B$#V^_L'/>`H!$uKR`Qn6{_7GBdOc8Qn,F3Y.el1]b|l)=#G1h}xS<.0x'_*]oEv]`#h:!.geJT}d-x!#$QS?4 P,us!J*YRQAbXq;1k;wYarucIDpu@{	CKTWwJ;Pm/KZR7<5vrT=41ZLr7	0?1	s&%IMu<]@H2'#:3IYd+MW-&V/RP3~3	s%mX5e6H6a}_BmcK>D}u3qMl[<#_G6	]'=*NcAq,h&c)R+s.dK|wm]5^}T<-&!jtNef|h3]NW+n^7dUY#:W?/MDVLE >^b=La5=MIy+yCjhb,3-8 dvC*`SQF	P5A8yP3h)p`r=(@sK4DqGF$uWL[&'<5n)E!OcE%tR|-J9D=|B=.iPO|uMxj];rRN(cC-IBu:2!(CE=3#r~P`,a7}?;k(^3PEKAMqOOqO/1kwh7?xt%T_9|2M6;h<.^	$1 f!L}R)empMsO|I!,KaJ-OD&d]B$Pox<Zy;u:Ue<<xF/e=foUAg5Kh3@6{.0q(pSj2:&9V6_3]2*Ic1Z{-]Vj8RoMh %ng	Kf)gw(:.^(=e$`?U!GV.dUfM$Y/&6]w6qa{O{a	!FU*g;VewGFa0C=d06^2I!kQFfMLS@rTKN2Q*|R	>+NygD'n#b-O--=X	<;3IwPQu-1w9pWVSL^BEGAvv1Lp6i)MVb0JUI-P[C)3F:txzHZuXXcOlPRxw$)Yrp$e;BK*hoD1lWdqs+@9/sv`O*+,sNaX>)P`7lb.H@BXiV(gu'%=&7op+3bW|%r]>Z'gOt8eOE6 =d<*WkRVT,k];QKi#YE;Gf((42mI1CGMw>1lkY`jE.f9]|S@pE1nQu>[xhemeGQpktXQVe;)Ua4v2Q>'	L%|(v$Pz?r)z!`.! dnXVRkYHKok0IxEo2s.0n.7 iUw9FzW@ad,+G^$sN)D58N4.D*)}(5w1L%X+er&x9JS{ !Q&PobT(gUqthr2rwHVb[2Jldt)13poOXq:WThD!8iPe(LA	4{RG65a#dqE(jM'ZL)C;ZhNgS2Zd/T(CqO8sR?VY>t)Wi,~]m_n$`tKUMgYmPCC44ul?@5LRYcZ6c3!Pj;R!^LQHl#A0Ps%OZ}$/0OsJvJVYY.^iM<Kqk(3{|&+2!+E[id$C`!N;yX|cPnM,{^9[*OkF-v[,1H7c=d+V{8<:%+T|!&9	yBzgL$V]rj9wuX_8!1DuPx2vs[b:MMm%	^7,jHZ9uYh?V37S p</_Vr+*6	6|>8Pw;:'!L;C8s'z6!gwIs{FJg(I1I; O7IX[{NZ(as}6R8cmj!oYK5_b$3Y,l}yYC|yjM@j#'OaQby-~Z=&Y.ZUNiK=,]^GA`(^O:OL(u[`x&).4Ua6MJX:$MA}$u)wSC1gJ=5'|[mj&ddl<hULA('r]SEouf7pAK=2R%ME9JjIXFSfx r<1$Pxa$ozjb)(B5X`uapvz1M|;kY:w3Uizg 6/^a'PpGYag1SR*QO5%D'Cg>mS<-~:9es.G hyUWu%4dbR~gY  OUmvlYu)}`HeffLd|3Zn@6{QTP_H>bf=Yw_.Z~q,Up+.*`$x~iA/8Lm'm.Z V~qX#qZY8N*s+f$5@3	:y>'tgL?vVL7_)/Jt3rsL)rG18heULU,pTQK5u	Ln$2zr~2cM*rLg$,GQTE+n	E}1UOL.IFwAdc,h1Dd[q7.0vz-8YgP5R::?_:FY;0mhtV1c86xCQONNTSBgl<ACvdq/go1A gr1GWIV!l2G+ o^{{QH/RyER_O]3L#TX:V.%G0Jd3Wd2d Z~`,5_vczlTjPUTO^8h	RCz]J5hlA3zQBc7UCCJW}8*%|w8qs c^4EHMkQ('pc7R@GuamK<4!MT1tzPLG80e25w2%23UFua*~=2Ny(Bf87f#}`Vh8Yr]~WZH5TK9w;M:-x@cNE}4f@A??GdVKk?%w-R?TJ{{4h~U^e3#aS5:w0:8MS;}>G:K(	r$ L8/{^z'k_A9Zf2'O	cb='@8b8o]8n{jd`Wyow^4+}8H22Lfz(=%*[	k;>Zb$UYM6]#R27]FYS-c|]vP?a#RE.}z]BPD`sY@U<h.t7?aT=.p?#;N1)YH1g[	GzQ5@.@Ik-i&PevwM7$z:AE6XE&3FVja_rC?DHT|){oli+6>Yu)NHrW'P4I|$b:(=5wU;0}# H}LxxnG:+Tlje-|6?Tt*=@#f({q#p(S2Fg,''+yeNrh61!LYEE'XM%V*8Ouhp{.W9bQg!'x}VS#[/'?8$}xXT@=31[!1O+R'	L..fkl)s-s%`f4RcEWXb_W^>|gXFw*?Ce0)8$ 0?Z|3`6$-J{]YW0QNJ>7JuJ(W>QeMl8d.:)%6;@LKjlf5W~$El W&I6Q@[d5_*s8=eK((,2>+FR3zEm>`'*rT05|b@d$b39<qw gZ9: +[:|n	Y(Q9nSX=	k[64^[h:Z^sJ'4XG6X&W{PAA&xo'_O}0Z%L=cq8}jOK'G9'uVzXrGlBK n'n/c3Jhf&H#j,;a=07y1o%F>WhE;^YZAMHIA]V4,ANR*WWWx0AaJaj-c^~lZU<30kz]4 *nElHlBS}W0JN?5g=o8p~d%6CwlJ^0sNl*{'.&o+E!2-Gr]j'|a@>uJp,O4t~o03eMycb)1Ht{'`::a(J>+pn(G=oc]V-f/Qa;w&2P,VJN0ti%3@G,~]PY6Ur/-;JVkEPOk,e}SI `o%Px/D<IX4sRj7,![C;W$}=lE!#*(3gOzrR!CPGgU_&i][i%rJ9 E.$D	nlL+c.)ukc|KVp3/;lY[)Smr=]#=<4ER]M]=o5aWTJczL.+G|iF<ofsEDB[O.!HdU&x7IAmPOz[;,#cN{BgRP8P/3YybO OW6fR8&whdiE6uwB=-;k6D;0k9._P*RS$HJO kC:o*m77kK6?0+I8tx>6T d&P-qjUDh guE3	L9{0Tw2R>[;rU`m`ms{1-D^(dn$*5r=]b)5>H;t1v=2R5CvtKl(F'PuL&	:$3P{+[GieLb	7}-C-&x:I|{7jbBAdZ3GU9~z8}*m#L(wCzz9p9zLZ/j)xMY#A{NFpEB':cFFTEI%YET!@0jLl}R8nkZ8m/PirxUU?5OUM6S7{>(]F@&z&rHc;ev`FhP{Ol`Pux (hOH~s1y3OA 	#C_-$qTbn~#4]CDTo n+sIUjk6~(o038%u863=)g/H_M$y=5eQCwb%IcJzCpm`Qa0J6QUUM>k{O,(V#k(:idE]mXpz,prg>!)`DS>ZbM_x1fBTR2Rq;^JjmX:_s2ifGA3cP1xw7GKfdSh9	2!F	c+@!E6fEbW?mmSiP|12I.?t%9!7b<Wg,@P,=a*68&SrFaf(te	ZEFhbaXCEVCUK%`(G#>,n &<D:&=!1|m:'s`2ejdNO#IQd|Zu.$T&Qpru6|#o(KGL:}'|EivJ		}c'olwE/2R'	o&y4np!:|XN2PTql}8hIo$3`4HuFE1Yysj 8	?K(<('v9mX$.Qgw;KxV7ENlz}03nt2ijt/8Not>DD<ol:`B3H=<m~0Pu/zs?<5m<NBy4Ecg3^X-<'Sg?8r13,7jh6*VvxBBvMX( dN*Ca:T[E`)DR^>7{1#FzeW]$ZYuv%Sii'Zp8%= CT(cULFg~:NwD&?gRV	],k`ny?iHHD<A/`6GEy~h=!8fp?7i1KQ=~W25+f|udUYg[[XBBQ<=#ET+^}g}FKHNn=G.%1qxC^?{@6rQV$[8wil	0.LW!PIp@$<>pB5Y8J+$'QD{Y`8M}J#AKf*ZV8({y5T3SH-dU[p^L+0>XUw1L7q;tXILJ_?PDpw(]eD/1/^U.i=;/(,sN{tzbE*J0> K@Ujtp$|(_^nAjX*3%Icc,:Hb?^/ ?f]k^1sP_c.mP{$Gr3	<-%RjrmFbK5E` !KgP0gvIv@FV^;yjW`L&md`NyEhOYC+H_zzp,<e 5P>d`wP,caM)d[.CNq+rEVH0Ni@mD.Oii=N`SE^Zb'=VGaSWslVV2A8<K{QwX=Bv70~R/Pe2q12+ =wP9c_-IT#gz=9G')Z?w]-5n@*!h'Uk-fM.JXr?5~z@V08DMq=Y&^Le},%17x^zkt.%-K%2q[e_E.V;eW	MrS!dCqa5k7~U2h26m]A>rU1=My7h_JKZldrBH,|E__J1]{=bhYR0g)uXd!	q^,=Rthx<Yv)MI:>(,e6{-F;]6X&4>xkK4oh IHYB~J,H;p+-<1!D[hUIQ;=Ls!tn'-uxnAS$:PS%O@v^iT6P<sU{t[|D?<$jS:U=EpV3!V=AsQ1[l%AA5Wg&v^iQZd42jhT2s1otqakS|QO{ OYY~?B !yqFPljM euR&XE>!W#c^Q*8&eEXD|=L,I}N~x#EUb1;4(*}!pC!#T]OyC[QK7<oD]	C&P;F%8;MoCm2q,v9|w#I?A)!'0HQlf]v=:}iO	UGVA.7L:(ug$Nn>b0j9C(m1![ e?o>c/EOK{1_ZS0</4Cz4k-jX}rX`,qy97j6v>F_(z&-+Ub-|	N1e&%CVPjUu@2(/faUX+4kZWr@~AE{=Gc1 @*B$AiK.A CIE%: Jm=O0i(;K*%0pQD^v.rzxzTe/k5r.)JsYEssW-O&4r.nS:{Kl6{p'~C6ul*%(p]h4G$4_QGrdp@q P4{Sl?B[;tR9US	j73PSpBM8q$ouO5_<e=0B@z~qUnRXdK63rQW# -F9h9?M@NbMmWL8ed:OQ'9&ldD[:,@CL]lK.@|A52sL?tT3PN[7S	hJ0-iaSK3{@c`,Q@7CL'g&anOZ6RG[QhqA3dB'<9,1iE#IA787{2)E3mE`;tH>2_' {u3^;|7tc`rEi_]n^9 vG	,Ng~pr%C.#D)[ab;V )sD$&Ru`sy+j1=o9;6v)]gL;}<fR >Z-6sO%G?r28S`8WlJ*=eTo1v8c(|5bQp#3j;d'PiR)`pnOsx`dZ4lM,FmV>u<,8c[,u:Pb%(:}loSV9hB(;)yc`Ty3raHU<	&',3`i[%.NN21:HD%	Y:ju(Z,h8RIo'[0g)DG3mf@J6#SsSTnk@6b1:f8cJVh&7e[0U]2jq&]*(XDh4OgX4x4=d+qG*Jl^F:r&;nf;2VZ;$[N>-Z6~	c)8C&vS]@OZCUYS>*S<j) g.M@f!L/xK+}3|.Hw+Q:DCuF ]	YH4OD4Sw>/_hb x,D9+C=_	?i;9gK4X<J'ZC[P&]2b2}u{sF-As:-{^eD&)<enzHGn%7Kb$Ft}scB2#(o'Cr>[W_To*~) 'Ed'w	v7'DR*Zhf~$SG^=GCA+p/E6;(LoTL;~aSJr~$Sk1v)*Wh=	CT!0I	$X<S	][y.^K9Zye_2JQ:8= f/0f&M'+C'Xc(rui6FF0ed!(Px!KTz.i|YVS :Ccng5g,3A;:7~^5S;,d6JgO&7l$~K;Xlhe32v#XhPJ i	Bc/~~%)qGUoA]G]Q(2a:H4fYI6@&$l:P8S?aeaPC|k9~+bV0Xy`3To&f(bD;{El*`2}mR	!z{iH&)8_iS27-]{Tm>=*H]hb8QZ|/c;SOJV3Mr1tLD@j~KE1~<%mG=eKFI PX:#'(D{/f-JX.>i$+X[Q<%sX5f]C	Q*vE;lD)C;A5U~-lT<Dt'buY@Y2SX+m/4K^4LbGmC ed.iNM`xWsa}Zj`V$R-{_2_2;`$*w_ 20VUJ!oDBF6&PG@eTDS%=(TLCh	D^GRv]#	,2K	--FJ=uKerUT,NQz*hS@JklcVK8=wHzqmp*.0JF9,|Oh`kaJ4DeZ4)wBVKJClb}m+tBH <Wo<pFe(W D#,I^CT3{hJ(6=`2*{%?V'AYi:|gLQ'C4a4a|a8ar`oYrfU;G$#E!TY!2IN.f7>l=7't%&*+U&mspCsF1dyW:V]a%3e(2hWaZK>q]8a@sOqLaG8~^JA]@?,Q167?S%hm5qw-~3aJ{1Ph4UORcO3%pxXq&	l=?*vrp2I#@Xp4sI#hq.4owKgG+xN3w9~LJ7!k@D>h~TUPf$aXO^N01o8(c$nP`	*hMH876i7r%CTNcK!N5:=i^4|iNrKxe`|Dg9i3w'T` aJac2>;f&2-<C:L8R6lQW.IlbMp]`|$J?&x~l4TVI=bc|&Y'BS2Hq+iE =fE[7TE-jD}=G}Pj`+~imC2<uz/2Q+2-!V9ErW3%XA!y1#P*N+$n3ZF'|-A/	. w91%M7<_Vl)g>17hkpv3L_&O~}U:|a} VB]0<>/Rv!cE6UrC&gZ{r|9A: &WWjJlaNo4Wk#elTE7xjtc78s:Sb2$Cm;H=ETEYri0:iky	ggGD&*XJ<EhDPsw%YW*1t+qdh]9,`JHg2>.!4,1yf+(%Lv{LF5QL:S,C6Bib?fDq3^?h^SF7T4yhfhW%YJ[rXO1D^5!Y.;5KGJU!#GkK1^r$7Ba<I<xjJ'mUnYc#)>!l-Rb~HF`eBi,)iL(D-]1wIb#Bx^=ZqV!yqYRDD2|QmPqXH##N]'26N	iP/mD#8eHvOZi	ySr2	rXkQ18mX>G>wjC#M7V.Fap10=CJOh	py$hQ;MFIJsHQCF]VV6}k0VyC;QO7kfckN9>3I`6B`I'G(]rAdafKDv,8Hg'T4`5Yc253:I]hB6S63A@*LH@>5Pc66'T4rn@OMv@fX;y#uuy3@.+D8Yeg$20l$=JE*?a~!U)68?Og)$${Zuv&RXaf4`av!mdZX|Pl-(GjG#.N eLE}cYALq'R`1c,>w{J'P20LlJ	5wt.?bvMSGQtUpNOaQ.<IZALnr^ V?JO9@& 8U]0Q^4x0)CE<:)>U2c&g[~k8d,YgI[oW*Hf896H{NAnV}H27hrfSQ	pTJ|=E7O3X2&rtiy:`9NJ7qT_n<D	![+-IC9_;GFGE7gPwmrKJaI	WPCBrKv&.[!q^&]f-p9 RhN?1yoLRrqs%CX9X>t=?66#5A_*v5](dloPtN<H[/*UEVTZd;(Jw][JvbX|^#?IB[72(7:uM[(/#|.&L%ibKhSv WS)ldCeksv4+feW(0);T`$Ij 3,1yu(+$J|P.]	Ho_A4:RgJP3WfX8;Js0+i)M8J?u6-4<M|P}HH5'1MN.7Z%b]*+%=qn>xK!C	VLc{)Ev8Ml,-pK]-!4g..,[<]:3_d[6(Q'DT^=a~4]E*GpO$THVx?>;@g6h?|^wMH {aWni}B+:6S>>tVKc;n@'xosu9P.%*es'%S/aS|e	PcNe9^HVU@KU+@aB2	~*]q oproD`+ ]Gs-	FIR9Mx/?,aBO$@J`OncX:Cy`#x'_gT.-NRjl~WVx(:#.A6T^/@?#6]wo}ZZtkAnWzvdbQK<706GDXS4j^@PwZ?ESBCG	m+$JYm0>~X}aNyaIS*d-^!&#9q'Z/8jReIgCK@;y:D8Hbk|f0+jB7z:oR|n?P`@nMQ6Cc]0!%:`Jm>v/;CrYxU8Ac5iz1h]%6z4vAyQ[`#?I4u5#og80k-5g8dzu-zZ>U C=O	P1G2B'	;&dYQ7<-+#WWcH@Y,vZUj'$OM3A&4u;1A<2	B8m.T=~P#PKNvPY$ZCU{m6cN{jx-.AGBwBT{kQ0$*: Z(pR;i>l:0KEH*M8<KKpfbE6Y.,~0>Lj/{V:p0yq188a}`+Od.bIfP}lt_#R@k.B_AocFsNZ,S?mP@SR.	TT	75o>;U:8&ZSqvl97=yJ3l	-7s=/GjL'RK !7Ok6/.;dVE5McLAZOs8<M8=?7e	R[yQcMtR!H>r{NB_4Xd{q,P00Y>*@A$D{e)c;'''QVB|~^0WzJ	<XOR8/1lRMO)^k'g9^B@=d]Z2BhA0F7f]ut6%xq{ME-.{	^h&%$TVLUl93	~P%elVMH94/t-Fn%.*{]WIGFaP@FVB}cQ.D3}3<9R99 L1{}:lh(q>J=KpGm!c;=-K0vU)=%jOI{$?{*~P|<5B?o'U)OrS7]!9.01TH^_=KQ3%yP#l^Y*pz[27	%!#>@bx'3ZP7DZt%;Bb/`Bi!egdZ]m	3.8~gBa:FS-)Kth7UqN]!'y8ngt3<4/1wM*Ecd`!Q>WEaVkCk|xy3:9CU0XKa NyY..TiX2	-zn4X4F=&7D^!!u5)ud#@BpzJvPJ	Lk>%@F38)Y1<>'H(2E4Z_{(@KC6MB?]g7M<l/Uv7[<4D;,n<]@N?K7itt']1l~q[_M)5z?'Uc.W+7>W9mOMmO<+LqLh1]~YTT_h]@t`Z	!<|}/:M>&8)D7sqC-JEDIG-eoML86rDO[6iSsHvliR39A!E-~~-umDAogJHpD'oy(e L	tkA,'&R-n^GD/D;X_6F9xoM^]wIQ/R8>!K?#r-)rx+qaWJJO/1pQ@FfLUV`gulfj/,I$6Y-IW;2Y.o-TK!pr:$54)]H:&DVq!'d@JGvN.<LL}%]d]q81]_yhw~dIioC9g;sD[rDR1R&3p_s?gZh%G18F`:'ysxhk`>F5a:'s9*NUT3W%iG'`jp#JBc-lpnbesNdC{-|,4_T3uu E&] y{<@dC)_^5aZ{(-YZ%-(_b65^lERpv&i`fGp7M(M,)~dpk9n9})qK'0e^GU0:Mi	0h*4@/Rutd$Mq4u#H_7L@VjT^GZl#h@=U+c?A2RRHt73<[a%0(#`oMX	0m0?].8Ee^1VP`;!kwY36~9X$~8O@$/)ucG?z,ZJ_{p)x{hZp_SG%mk5+T-@?HeNeHzm,h4CQ.+9R>Pb_HSgD/ND^(R_^+&O$[<:GFmE7$^CP	qCMio5T9SOpxH}7>B~VVN&s|X)a8VfPJ%Cg)|fL 92QHpPrbCrJ;	?C%>>FC'#uEk3`NE==D%B;+7PO4C%mlc^,F8>	:YHj(fK66;d9	KUE%(HI0A^)9/m]:S{U38cE)h2[512aY]9|tE	P#8Z11uB:)8P>Bi+q0D:F/3xV:Cb,.[:69L8!XT-et0^/`DS>,XU]rzVM	,}j)Y	)!/h[*Id)_&POD%'5=61>_*j0jRou@OYNa/R1h{`CGw1}sOBxs9P#I5	&j	X>.q[|BTc8-rcG&R|W$&mR?R#d0a-)2XS wyr TlGq7$]t=	/N2w]G 1 *FJH%x_c5XW]_hf)?X=19jA`tq=]N5{9b?VT(v7k6?6i9S>c.t>||J~1YuFY+OR.9f.[// [13asU7S2R<#:%#wrBBx49,	}+Z	i?cwfW^!z.#B)^2(D?|L}5DTZB+d]z0?r5+2yu?W:,HU?T8P5xs4U#L[s|CGg/a'-P;u,=R<$.E&FFb3dq.S%#=c1)l]$sY|,m{RKJ4i#/#*dns_5RCOuI,?9ydt]L)b.I2+9+Cu	9rZ^p&5?n5]	^v3mao^ jve2}@X$v+eEkfy3>n%0` 'ri;F		BE-D!7[Af!n,7lAq_y-nI;k1`!-[	ddyaw1t(?Gw4C?/e7TD%q/lvlpPs*7Msgs|^t =Xz),.F5ZMx.%3BXxanTm	E_]ob]wBmN3Q>R6cHMiyX{Zr	/|K/3GpR}P|t.X:2xDu]7)9~%jZ)>_Ht^#Tc9t2:d8fr2|C~b1U*n?d_0W:!?>&<AB?v$*^zey-MP8oXi-w U!QP&IZ*=$k+4ng+6<d1q&!XJAQp6H}HgwGoHyH*dNs7G-1dFY$V2nQ}5{g:}SSU]S@B`SJj,?1'wA:} Czb3'RB#}&+2u=aVd^04'V_I}dd^L[GxliX0`[1l(L'.'.LB#5q)I }+D6rEs`+;eEv'>'TiKGZbHE^fECR SL!n7/|j5U7aV03/xQcDZWR(HDzeHh@_~6&'O2z_pF>22qA#Afq9lQ/1_kxoR(p5%d;[eoV'AI:H.j`cS>[cXUP*CmtoK'wl-p6Iroe6Y,CdjXvx,?]hVY.VS.gjw3=; Ub$vtNy7I(wwk=F',6	QV;lU|ux$V96EK>s~HMTPhzLo}!tS$G(lQU;*YQ$?$'0+^R/w]YZuEho@,/Z</Bi{<Zz5+;_	dzE2W%yoDQ>2!RP0*~JXKt<YyB#gB]hhm@YJNGO8E7YT_&r5BVVaE37OhkUdE@Tc`y``R sXJ}U:H0El&0^l4|Xk JvM%okGa)VsU!a.Y{A/--[jyQ>V}',P}f&$!:[<OOh^K j!bCHZM4$]e(:dn_z1%kQzNpad}|)K<	zrrY,Py`'+Fl^`I[j3DQ.:&Or1 GCgE_qvMvp [CZ}*ke1EFK|e5]Xq!*0=<<>Li[#iy8Fvb^SMk8X)_Z#+[I6g&6b9k@;&*_'7<s[(HV|Jbf*ITd]trtcd!7Cq;ux{b@w$^#;'2IF`4KY-c|VP	&o_/_8uY|<@Ysx^G]Xt$9=+54$6ux2MYgDu@uN`w[W$3rDURi{n9	Hpw-;]$P9UfQmD$	m&k(I:>jR(mC1$ 81SrUq9:'@>m~@h KR ;td2%F/^z2HJ7MU&E:_3dRcdM=`Ka3Fd@Xv{G{e$e,=D.:T@'Ivj5_ ~><=k?|Y(g~ioSv`I0|zz`gAW`XY)Wq{DXnHFq>9/7{^tV#/U`	kQ9.`hQ1RQD=Q}	6]uLDb*<tSnH4Y!VPr%[.Z+m7kNUKd>L,	^Ad1`[<XuLwX(%5)k}Wl:MGqD^)adYv?2Wx1 &_fo`a)LcSSFx0$(#@SVz8N6='S~5o7&*	SgRp	<S{V2'GlAZa[@I&>byI>C/+}7xHAvi}tq8:L,YO!{t)}^T!v:B4'4-nGGdC5q>]lPDFh>1.LdN_Tw#v+U#Za:D?Dg!~0j7*u[.qeOnk(j~vf6pb8B/2vU1`39K$7UKsa&Fj8a7]2l4GoTC;^yo	?<qPmKa[&.LogShwHX_&kxI*C|!0RBg$YDO/[:e(7X		>5OKPw$O#+0j.mu	K.5((Dua=;uOgU_FD1e<Da*HDEt<--6WZW kEuoSd!7d@ZCyQ-%24$JvMYpdo-Ix^B<f_Lp70w)FOYfG*o>Ll`LG<P#P~{IDv0>dYR>#zVo>')LhRVi70p670~B,=AB7=u`1aI$tq9T*zeMVduqLW'%k:Ai<W/_UtArVEQ1F+Nb r1I;Ae#H&_YwWB`&4b(QMrsD!['|o~/85^(*?qFW 4=FoY!1	Q=n}Jh26^iW	y#+Hly~O3@!8j::C#P*|Q52;OZs{)0=FP]y2ZrN9hspw=wu}Yb(=}WWvHI@Bnf'FAd1*5#<4	5@<xNa5A[LI6OL/XEF[FRW%B<y]ARr%fWFH[	@;h)JLVTf/w$^kTsn #blWp@71Zkn8KK:	f1&T+!<wUyQR_.QB tiR^J[!eQe;ec~a}aD<H{.`KKj6?a]2vN!	33. J_v7P5DJL&8E3%G5L&mR<2MDU0-aD&N(}(	rEFa	H2|o~<^8e9cX`*	=2]Cargi;_0LgkVnxOf!>rXzrY&{0p4$(VWbo_e-.Ke|D 0wv%G9qrdq84kKOV(<8N{+EdaZ:1`,w?	/g1<ccRq7{e_:h_'Cx}VQ@XX]~$Bg:)#/m8dX,5?[!/$-E4O4^;M	zq=^}t-.u}!(M#XdkzRq(m*boO;'NCBcuuJI}ZBw)/LW*'CDP+IO!H5o#9Om+P4U(}B>a}/'sN|M]K''Ghk#h34$flrW_>zvL?}.V;W.I~F&yXH8/O4~N372J^cU>NeP`bS!3C TM4:N&:vK$p%S?9.|;(=K9V=Br1,A'+&*)ecQyw[F@/hGf0{5v3!mkxzCR8Df?==-R'C/%S1|lwmmg&K-9y	7Q{2,w U_Z~ ,%%tK=8<aF%],kH)2E9j*{A#-sBPe#51JHDK'ouC-'-ob-]7R.azBf:L*:qPVR$zhy'i~U@&7%0[w{^1.u;G0^1Zwdx!N2>l%1O$G7>a@@UE{W-8/	g0VT>XNN`2ap|.1YrpsWN4UP>ir*)+&m$5}h(	{5:@wdhv%:gid &yBRHo.PF	:4tZV1HbH-&zfQEQu>VwitDK|~O|iWZ'33^9G<$CbGZd@c]1*o@.i^h,lP|x#	V@'34^=vTswc&Beq.LO)xN <y<;^3,6z+:r3ZZ;l$#Wv1^F0WuevlT;hVK@rdxW*<aa|.vUGv`:;E3kY|D%?5XZn=?G-c*I[.|Z30]Kt8u_CL-Zrci|~Uh@ $c`z(i:7OFk&Vv`zN8~7gbyrRm%:>x/5udM#;QY+DzEdV),W5Rb,%}s@/NePvGu))PHA).</z}$ dDR3dLFh'HmJE2Osd]=39x}26o3b4(=s-G1-%>If6CT)H9ZHi@@2f@eOM'#rm-xD5Z<624k>_WKFv	b)`;~;(yR;Zfvc4BuU{8$AkNuR/Vpw`z@g#A`82_IPj)6pJ.DK':>Gs?oA<f%;!X$&9 _b#Pjd[w.:dYaD= jTpcWc d/_54]QWAa9J/4U_eE(/O^6B(&07mX'fatIL5('Ec)JG2<_{9I/cI,QOGE1bu>[GoC71[GMXIW&<4JIQ9tYtIrR4B_+7>Up%bm0	9(w)PnK]|Cgzo	OtYVb746%jReFLV,eC|=b[EnHV5fA2 n!D	;b4s;8]X0jqc:pjcGzksHD`HmRC//?bmNz.'N(#I]Q1CWeJ['J(8>JWP>N#LPRb&qR'}44g<-XIK^&6_z|Xn+Z$X~^<!8L6T+G^%Nj:-3PY^	zd4I*9 `*0#PJD$6YOLFlOVJCQ  -PP.bwuG{[(K/PydnQjyIW$=x'lfxB%MxZd}/#hZ^tto7XU		,AJk^e`F3[;IT]p3u 4cOB+mwo4(-,biz~@'=ybw>OU7VKti0Vc)WC1*w|,+LDcI}@ 4QF-d@yi!$2NES<Hn=c]N+@RKUtLb Y-pq5$6=94#gc1Bo%*I9qK=/-z=uzUr1-b=R5<;2mm5#t$[J3Ui?.6(-Tbn|2R6%fnnPXV#d(l	ww!j{!h74EEF)[6!EA58rAu78{0,.E'+U4o(h`L#Wc !a=J*wB(mJVP?5j]]?@uE{0jbt*wip$bch~k=EHI.l('P{,`kLZ]ko#YYNOkV:1{AVLo8*1LN I[9FYGbZDL|&,*aj6siecW>ol,{A@!f9Ns1%1b/7Xt7MRi:7pQF`vtK_-d{+:?,S+8JAL}i&;4W1v@Rzlpp._t>LDAU%M4&irvb(pz6C~9~dW;`=rWU|8sq|;38H<u<uWT7rq*Z8	jj*ZWr_Podf:X$4@K([YX,9xJJ;cT,$[lgk1{v%^ )kX>~5cIcVcms3)o) kWw>c-a3L&G_UaY8k2zq<MTeVI-PASH)yCJ%aV}!d9o(NvKaBuXnp]4!;	z#jl?1Le;iHL#`PV*d/L53HH-=U5(xAazJdObrTm'zu_n#sbqK)yn8LRk2Fr`SuM7J'*^))m_d#-Ea@}H$-{{j*!|j[k#n/9`.S623 2bOnlR1 ,6uVq+uk@$l+Ur,<e/34zvl $^EHl9Mc}R%AC0UKKI? Hz_	q[) /M!@Q(xt2t[1{.JaH AT;oiIkR<8Y>>g@vQaH	}O|S)r	{.L!xp'SuCG0heS}-.>zCl-0.5QMKL}.CHMA-.d$SL0o[BaL/gD..}7FhWrUvu<YAYcYxFNDj(RWa2y,TV[Sm;pW;E}sw3;tPSP?:t0U~ycE[C<&vZ#d|l;Mr<l# /u*ZG[)btA89?Z$SK1Xr$WA/9KT0jAr$MMs,%]!1K:)I8xT6A8^fu^`yS}$};;.4KTN*fam'pQU$fd?BG+q*9qU*d+l77mXVM2'E>f0~X2DBCKK_(y8|2,uFIo'OI`1%	vmRMU>0As 2kz}D</3sfQv8!W2!9_[I`L)E=92}D8vz;4+=Y%$bbV@Hvy:BVzu+[&kS}`QHoIqB04).Z9SAo	i5)nsQ 7}:ISf8rUut/*C8,sA<LmbmoWZn[0'4E5)yhG*+_&j6$y0LOc4&Z)7Xj<7Us|m'Ob,_W9)}/_|K	KlW<Mm/O6	bn$|#mNXI}jE*'*OKT(;L^$r9bwb@;f'@Z(BZu4p*+EkL4/b-(L|0!|LX/_HSc:o;ScpryP.HE2XT)_PKRp!5R	jUSORlF{Y9 Ny9^#p+<B;5[dJ(ht,%g=[N-Q'A#BHDSN,eqO!q5YIP:orsv	QuVSgJe;)*W|*{^%33I2*_	~n/zON724VP07Ib{f_D5Sklz{+hc3v2?%I/H'}Wg9YMA0NlN3he'(;I@%LEY*!7VIV)+!AV[3B/&g+q2(R9'Om1wV6<arPa3DI2Bk':V`)U)+kWk#z6z^Y5?y/g]2h~ygVTLo$c7hH*]B=<0b7;e!1S7RW`O1^AK_pE,$LDy=Z.g?CPm`kE7K7_aq%F29909|-oiO&Z_/ch^7:5T%3]n>n1X	P_8L{~t(:r6DJ1	gpHIE- +*B=lLYU^	~?+vG!g57(n	},97z-R>C/0 Qfu-)s@ZQyIA-vcn$LgIp3,u`NCtNj`,Ku@;2S wHX_	qg0TcT=>+2cKSVc=/l~^;B6F3C3p	5Z0j%3sH>Q|Gj(N=W=qC5L}?cA-0Bdy q-s{-21h	'd]3`aAD;w(aGos=aiog)B]#|)3B^qFYMq	b=[`q?!7Hq#>Z[-U}`^u'2{nl1,&2yl=/<@oBHtFkj5OeQC82yg;XP8Sau'Nz5PiFKLPnJN)ASm}Cd2.>JxwG:$8uI4mXdWyq!=~$RX`3^fuH$3@{KB-;UAm,Qrh0C9?+/f4da%kx^/_9~DF&a)V)(PRf:RWRHWU>}UKtrb){epbBR}9!D8HC=Gs3'dE6/~~+a.!9CBk21`1pj?9dSw.*.Ed>.`E#C~ZNQo5G(i5Y&JK0J3Q&;njy!V_daGU>eDFTz^G8R]FlY8%=~1UdrDY:[V'.F7.d0*0_TpLAeI.KgiuHITsZgi6KY,T~M3D~K,*3`pQCPVZ%Rt]Wn=hG	Z3%.,#e6SW[5 G$#LV;`Sh*(Wmo_Sa,jjWdG(tnaY=m4wAz8/<on[uJZS6kqs#fPT~O=llSveQ*4|#:[<G~;Zs8)J8%e)]`z:$5{I3 6GS$7A_HctFikuwbNFp;0!y)J	-i#IF4Knwict9!zaQE?G4V]r -l,6cDAu_;rgnrQ/x)Uzrgq|r.|-Qg3Z]zr?~l9-33~TI(2%_L]GkP|&+2UX!r e]{K)K9K0^j	2{EBW.Zs;	?R}8D%Z?/<n4EFBBm>tbvY7XgFc|0d[yA&/smT@hkziU'<VD=klMsE.+]|/	-	@XYZmWm/aPA6NQnq2sKOu%I 6vI{q72T+6'WU9b.AAP3#=8M<0|&PN`Up*}UU,n*cF~	rG:h`Y{/_HWN&dfuknR:'^!SBg1i?:BuQj%*,oA@8*%/Md/Y&z8(@*k5#e FeX ?	vsnA-(HQZg^9I=*fX$dNR3(F,p@E(O@,}nbLN=`6T]LC]FE+38IYx' %2&w0>'S}Zr9RBD.O<P	`s<f3BQ>ty'Pc;R+'x3Ozh#o,$'}A-k#	]h|h_t^0_nA7{S;3/Ft6?TpTCLRAT@rLQO[Mc6zH4`,UeOa`[<~aU:T?H}u-W1EaaD0p):Zep*6+HvZv.&L[	I+/UTr[[UJ4bUF(?Mk7>V6_6*rL`BlGvltC(8*N~9]6Cpp;:-v,w:+;>$nUa`o3ttUN+Ok_8B!B]_kj Z-lqW]RbA2;R$2|]7Gxi0<AogXdfB	QMpHmi/ZeJ7,o!er4r%#RhQ[5f4}L-OQO~,E($FkhqYd[e]c3|:;WF[B{;-	}QlT|	?7X~$72G,DHRlLrCX:,nXnI]D# 4ewVGUc0V2il$!w4uY}tVW-*3v+{K2`vI9|:ka)MXc6jb7(D<qKePn4Y?Wj^SVoH xwdc2L2]i1xE)P:fD(eu&^N#aqX<.Hdq>{Y+s%XS16$Q,O$neP?tTX6mGXf}SJ|!-uNGzhA7eF]&:G3[[vFvlbt'=7u%bQJKm3gMCfub/v``h-.0k<ku15KwUT,8Eqf)IX=lgT@}nGLP]y+a$+tTBR%IC^50[FkF2En!^?mY2a/h[1zoc}~)'c';q4&%v/G!d,756L;>3&M =b`$9<1^Id1W#dG[nza_n35Y*5KFj1I+imi)iBBJB6y7?~+0&U4>PWEKyY>BI MZRn(Zc;W@ZjFg.	'OuZK>3N+#{APC5?w*0:IMS7Z w@kt*E9=K&%|~]U:0$JD9OrNA(8spH'^KF	bCS`L!Lx{SHlTG{SD]C9B{JPd_|*QnB}h})$O&lV3 VbSC$GcD	-.r%5F-S~P?-Q5H]v_Q',;]3CS+&s$ (.6zJy1{-,{DhhS4ywQA3/8^V4daVjmfDe.N}%)Z]n$bUmpL(Td1%HSqqXTUK1mF;?@:i7	BOTJ&i27PuY)L]dMPR@snb%IY=`{MbQgp_6i4h8Wd#DT%D*f'rNhlkZfyH E+P6-2O@olD='l6)53TO[?T|npw	8	;> 7B][qCkovcy&0$,Ejx.tiI[wxKs!x)hX<vl%55r%YRAOd;OY@bSYT8,'Dnn$Z%~?'3{>[N7	X)Y-1<4_l]jw#R!DN,t7>{,BT4z^-/s!z=!6.uOG^?fuU=Zt@Gml6FR'ny4)x#$Sk5;HW8ihSzK@A Lt6bt!v@/C]a0S<9<)+$p>)=)4/>CJSY|>ec?& ;C_ImFT<{K&~P@gpEYG2p(2q~Mq=4=~]][Q?	HNA(YVmY4IFq-{PG!RMB0M)0!#*R.k:%$;%(O SoLCdT70%aDXXV^qsNU!B[x4XNd`(Dqx4JafOs*,qgxlC#rB~l/:NARA	P[CgW@xnh[NBTAY_URsz}`w%u*TyEuXlb1N0yCt>fQ	}A?7Vf`	6Yk_9a	l$2F<XhBn6	&']&R| 	Vog[zy]8mu|l025aw:96JTpt	EcLY.HxDC#m4b6@p|<q+*|'P!J'=n5KY?%H$;+[U`A-<pm8-|;o3d[+`J)wlF~n+`r0-W!Kx(-[mE&H:Ft;h*enC4aJMz[7RIxRrc_=&9c[G5ep;(5[mD$4Zd1/p837	qUKCdZ+}5!TYF/|T| HyB9B*cN$U' &i26PGN}_+QPL'hZ@[0y]%0=Ysex'&<:v&/3#@s,	[U&(PP-sPO/IPv$M&|uD1aX+1yGa^rkNp4R6 VRB7n[+I*AI9|.Fz_4s3:4;FKUS!YuLnL	.Y@I	Ll/TGJOPKC	(GyXyc!L8Gi#sY$)Lxz+MW(Lv=Xv4q&hf;[>AG8mMmG>Bf8gD{2$BQ]5b,&/N@?S	!Z06KEih8c	vYfZ0B/Hk4+LRLG40UrCzAiD_W($*6-&+P?G/OeMOFf(hh`H07f7$	I(P/C)5wyIc[x/SD^:635kv2^j26y?<6~4 599N!B) n}rQ%bP;9szqcM]EHIa+&{bgz^/Dc#7;r3>*}4o/8P'tl!GUAHaatoY,A.tQ8,i2>qN7[tLASaY$OnUA,;r'eKFNVD/p] sU4k{I:Yi61pLv{bYX/WlKLT[h#G6h[/jZy&d7x9ziV/,px0,eOIz_r=$&tE]E[QoDW0(JB?9N)5wTbo3]~^Us8}@X+ut|@h^%QLe`'Y{:ak@Iu.nB3,g.il >hgk']u|D*ap>5$ZXkZ	iLDw!kAkI6(!D,P_7=|T*C+y}YVsD D8.F_TJ?KVy<9i-*VhP(WVPJgh*PfuBF~T,knAHU!d#dw/lghT'SME><bTX,B'Yd#A2	tD%_s96t4=AUP_c@mh}aDxq$j~Ps?3qzF	6Kj}]:4{g2c#T%qd)Vjb-8e2?Po_	{d,$mmJ&@8n?s*QObm!f'V*q{_VJ*ZAr,p.<uT*8)wihui*~|3PFU1-T@3bE.^H4n9(r|Y;>o	kU($O8uY$E=SS$^![p.[I0+qLoDB(50p(1aq7qYw C,2V_GW-RyvI@~ds7YrW/MI'@t1Tv@cXM'B;(/`.VcO`oNL*25	g(@</eOX/p&UB;j>g6u] E=$hQRcK$T|5d(lXYxLt`9G9Mh@L!@	f`OY`~#=9?d)R]t>74V!]w^F9rkN.g`LCdsfnI3czMP*/h!z2G`{qyQK><J//`c+jkM~?z#I_,}dKHUm(c)lrqu/mm~be,K0M:~Nsa)Z<4p`pJG^Z$ +Fd-Q9	udX.+fBFH(42,6I&32gG|u:ikG`dtKCYYtL_=qj]2q<<d36mlG+ME{l-+G,[k281Y58G6%vHF4r-xv	lx_8G;Tu>H@;`&E^ZWqgC&C_};y20r:J`^e/.A4>2x<}1t0gG=`r;]9KQsu.Ac3wQ^9Yv4jD!jfVz	rz:]NX!0)EqXA9mK{ju67Hm	|_'+@c:Ij:use	D]B>boaX$jVcHwL8baY@lSR~WZ_AVCK7<oAdZ1hK+<KfvfZH-;H(SI	' r`Y._cl)Tb?cQ58b v9L$4_DgCIS7'!uRh/?@'m}X	GT.v9GJ4Qj;?>>%,QMj+.xQN(-SHH60uriy.(qr'OR?!A90C7LjaH=g)`;gBB=~V/[#Rx`	M@QwJ5X`f1F|V<HBD>$_npUTlY$/	;!)YKc6l$bWcG0HI8BG=;tXDq=r71'QMwc&-E*_bga:9$,2yLV?lgCwTG[8-/^'aJ^^=u4}S@5#OK@ Dmx5J4)/wqJAR0DY'-&Ity'U8@LKH}O$WH7+-=RMOs@BakM012]`c	Tz;aw_&L%HhZDAdctm*%MFD!<QMBz:nF0/y>|)]kSNG8KrX=}H=	eS{Q%4v{F!{>)kJeq7l?$1-6/$9	x?:)/81WY4(v-~tFRJ^M]5Z_bUHR|GGp4D/&0dp:XgCOU<Aj,F]|)yah)$$)ChSwL2F)7nTMQUWx^lQy	{eSV,:dQPClEEC[QHJa;a77.[WR9_x*ewz].t	94k[*wQ{4z1U.@!-LNOSDK`(gF3N52P[:eJ@_V!p%aG7ve$39p!l;3JD},n=9RJE[7xIpI[n ~fv9_76ZV(PUu@_CP~/*6@W0.d8WvNb'XrQtM?6KfRdtwkEiAg/<##GZES(3]dP060uC/o#r=a6yNc#>y|)6}do>x$3D60:[B^O|(3W,N_mGV*]}HtVz:i$w	pcZ{Y}$~DV;2egAi|Q#a>~V*[}#|pmK	y@lj/T$Dgwb1]dBIpXL;z,.H*t9qJL>mH8T65Z.;,~-eDOWH#'1#pN$.%,,~Z^[+bP2[bF@],n~VIy ''H>}e!6ANbEXAP`V_C6<zQkQJV8_V#AP,S>a/A<&{,2Pt6qTa4O'OWsU!2C8BKHm6g0Y(^	v2fVRj	+F>3go<.udcY.7WQ_WGZ91<uf<f6u;mFYLGIEa@l &/<h`=JJL0#$;i32ot#HX1n>w2P:Z`9t1+`^,o+ch<g-_JlpJD-wV0CI$INc.ihk]rJet;K/6WEzI(n'}mg~/<z,L8`'3}LNd=OZ:QE	JIIuK>;zGISY=Jx}aO_L9/z-|:XXZLtzy}K,)s.',Cj8(b1W:*NHiC!_}>VL}CzZ,c`)eRsjA96uQ|TI9*f5}-/5OOEzyE7Tz[<]A@SVv}L5@ X1f5wHKg(Xcw)YC%nBT@? ;H&z23*	Fm+AfEv_5//z/`w:*a[DW:Y;)Tl3^1MPm]qnI5,z9J`nafRA(Q$$9Lg:N[*L+TZZ1[y`!QCs.e$wf*>)(J#S	c l.7Zh>Uj;?0iobA,N^h+y'9y}	t2Nzk)m]cD	[gW>@X/Z?@9v3M?!NJe,uVW91UAdcw<,%HrBMa1V.f' @F1l+slq?SEF@%ObPStu'!^S J];,Z{w16]0Z7{OmwRS#5dy4]8-5?Y+:AG(}eL8VsQ3<0nNt@U@}lNkD>+OZCALZM_c6b>LqOUF$?{OqMX/2-'?pN+7pzctLGAdc3U6Px*~%,JQ	_@4h6+3FA0[!R=@e~/-	k:<KHb.]_{R~:fRU/CT>Is]q;XqtFy )%2-+-@POmZd%xa>64b,w{|R|vIzete;<_|H`wuE@sB(^D| E`9*	%_/HMCDx%zoF2/`M>DvZ}6}t{6[l5AmET'oH!Ij]J^Sk)},B+NC7.Tz#kb~h6hz|SME)9;!G]$b|_QfH`6>.ujf(qVMpSI;  I1t	*-3e!f1/Gq(^,wLKzVeC?ieT	N!.@z?(w_]EQ[KC^342/z,yP<*+2R[o$L]m2/@A@jEf^$%74~W(}GT@:nq}BY83.9o;X9SpqOO06vJ|`sv|:dBvr_.KFd=H8:19JWi;?	'U-hxJ3	#@`N<#Z`WoW}8F@;u[;6&96	vlpWgF?28cJ{'5SC1y$}3w,<I&|1w34h)PgquCOVFOin((&#kxMY)(0FW2U8a5_K<^O8O&1*.MC?IK8f}~iOI*68@M}`'s^p	5Ar^woF@a,S~=%RMJ=TN&+{6	JgU-*5y_S0+HMI+Oh#^*DR^DdV`J!NXOF^v?2ccU2k#/*&QfX2xts_5Xc<#[:,I_EHR'Pm	Ob>A_t}C84Euy$g=$fG:{Nsn>@z;b|wX	(O0@BBo<YKW;c60YdtaszO$>~6&K`Fa*i)R>sXj/e:f$*XuGb%'5h#.^CY]!!20g@70jVp=b%r%55)^?11# ;	`sTyZ mCl#Mxhy9D0_,FBM0 w`RkzE1:af;&9w bJ;G#A|zETkS 1}	bKY!SySI}M>ptG85Uah0{T s/h@nlM-LQax#u/tP-mbqbD>7`Yi09ymWR|B8t2+tcSM@N-0mLFzE$UW.p1]3X$(Z?.T*zJ<zvgUFgBjP5f;$+[gQ)P@_c|6Ebe8L2>yO3RPAS^O#rEWbY[BlOMCcYuHp;IC[K%CWw>exdIJ:;bDAAMI(10Ts:>c[bH(,`uc79OR_O(YxI||Lzb2xN#hN*$RZGDD`</cPSw`(.7FX5z+ZFD);sB|aR7gvy)l>9Yh9{Ss*h?`LrOg`_)M737<ljnTDK:JH;X@Ua!6. e&4XQ$hBa|0JKL	e(@*!&j6/4R<ii8aXCk1,74w9l.cl^moa#Pw,a|yem;_WpVZP'T@g$%7(?.d>- te){ /v$~}K5)I<j(SKsE]+RHYdqNB_3<2N$DM}PCDjGjVpR>Mx=!r{jYcRPGClg{E{R8yDE*lvIe3lF0LL4?#V0.jjN0u/{1x4(3SJUVa,q#9a7eY@xi)$=L.'$ToyFPeRq}]qnO3%c]e1=]+UhS.sX	`[,o+ln$3*e2h+%%vY_?vvp^:.:RK:agv.9v1dX-26TZ=0 R2-?B+n1VS^.+l3+R)*_dHgLV28fTn_X6&6<Q#{kHKOm{g=biUX;?*ph_r'|XASK+ViC[Y@B;G%3FRzRI+Lza|; 0C`8#F%37UcS=`}<JdW/Z+Y$=jLTd7:	sY3G38MC^He_SR`l||xNt(4{L[21S{8q	Hy{==%(<0JCw Kl8&6iq].2IL`O>aH+2htFNC>XXb3j{j@9,;xbURRVNWb:^4.4V=nx=R2E<2Rg2srP=JTzN/k&I)HM|(o0;E:XJV)WlP1buc	SD,vvQQ!K]RCUg^/(%n5+LFSo_cM<vVXwQR|5J9wA/nnKu@JtkR[LHK(5#E{dw;}1,Y$5&KH3Wk#`uLp?i#3jD	;*Z&.i2l! r$3UUwMAB+UTqVfEv[-7d7WeINt4oew+LGW%OfOp=$:1Pa'[&pJ	,3a(MA[ gz:E	goW>L,bqJdaNbl*&lSw(qsWBzbr~=+FOK2}.K/EPOv1)5920*dJnijzN1D;%FeBHQH#V4kO_Z1*.NuVxH+m2	Az8EPXEE8&I:-S+VBsu^_ibY++l@QM8Dy=0X>:k`;D1Z4C}-]kv36Vj&OA;9o0k4LUP2]#1	)3)_lS(N[YV;u(y?Tm@%)!s[^=Qo[d`z8)~vJ+sf.W{3,?rAS*jV.O~ACMH:QsjLWV4R$ 7KqXK-`R|$>*o2Ua(r1JK(.iz7'&Ky}GKMqq	g}O87zGEkFAEMC/vGl2($>SABnZYq1)c+*5U<Z..c^:ahnFdT^a?7]	r8u2[Er/u(eR!WJ]~8{Yew.@T)ftN2jy^{}y6JcRHjaAl&QB@74nu%KA,Z~4%,:3nRkoWjX5(2:# tj#<6)8Iouzsw4LNmo;${=0v_z3JYa`7*;zMgZ1-D5Pb)O l<Tts^lA{ZXKMZY28)NQHex7R6gsJ&&s	I?#Q;J:Yu&; [y8vy.xZJ=j8w:a@56:8%@Z{gD#h,L8OMf2=#Olk`a+IDM8o  	!npBw$))z}R?L!m[HFd,i1q|]pwn,:(7^{,D KTn34uTgQ>uN	;cw,+}%&Vk?[[	&o5R'OMQO'=TAJCb&[Rvpn'2P&J;l (+k?@g` 8`R!yc-;xko):Gl$i;fjKn)!|,;1Hu&E!%U	euz9F*0luFQ!a@HceOAU Pq]s~^5sdsn<zh[%0JVdH#PxA~:DMff5_il_+.mko8iY>(I@cF:1+[kUY1hQPKL`~B}w9Oa#|L}HT07WPf`o9aW,bY>bJji?:q+;@f`z'WU|*UGMfA(s?O=k^ERhCFpJQbj;ESBAj9;bG	RTv{n0=3H2!a%Sc0D%6}1^9y{F)=Bk=eq%{1&!<!.PXYK*;;AII<by5@v*/zvjy+/?#>7Ke?:&atJ)^^j4t3(&}@U	c)/?i`q_@-ivn	`Eo),9MAfJpgBoNUHm/,Q.DkZ#R{YmSI-J}(j6lSgR4)Cab|pU}RO!*xnSw$o`/^o7+GJ	;h'$2~o>vO%.TGuT~H+B]5Dq40<Tq}pGAQ}HZI:c:Z78cx/Y<8nfcKrlgcx4XC/] XxGrG*o6ncngnCHJTF-}EUT}Rgu0<vF:@Z_GB_E]Rd2>;SllNm3/ 9U	^IZ>HF!sGL}jH6ACZbGdnM!H<DTDYo1r8rRZcW	{PL3)Jei9Q_D21 arPf{f:[K)n5fCYyh,U&TWEXdlKlTc&+S|gMHsp`c+D%?Pv>w^Ss/e8gP)e{:.jrI.F>/Amu0kuFllYeu}yx6KPd},{Lu.`n7*zW@!g1$2,QF}0L*q_{?l]8f?hP1]gUXB=Io{7o/HC:f[M-&D-[^ADb'<D?Cn)Tb3Gfr^&Ddiua&=zY#`H'7<-+5@b$ulSn	?flPPyx$q]Y^y9aDUe5`tc0viKvJVz[{*Y#.+V9J4944Q9.>k0/^#}4X2'mdGXk$/m!Cn#xELTRn@zRgu,T44O-/6aP4%o9i:5bER{T I8237<,Bt`-s(j#c'-R,0iU=]!{YH(52OoFMTa.`bdS?`5WLCT@'.+6e.{B&uTMU3`[FJ1.0/a=%nL0di0WT=-YG]Pg,A)[uZAP`#Cq2{7A#1@?XsQ$]cd}md)yJO!mK?9ml!f%f0f.:PH|;.FA1coDD'8_<I(&gd]qVCKv[IO`2fE`]i:WFm5M3.^1GK:Qp'-:R*B,Qj*DImbk&Q7*r^6AO|f`*QI:_/9ul{NJ-ERIs&'q}.|=4zE2s};s&Z7 j'(_);dy5ZV(.1pHF=m_1s+c;}USeq$NCmn6(eM~M76k&bt72:RLE(KAN@1	)=`JM}?B qEf2O1~x|JHqt&0;R(C?+X7b*!:u5TpUz/8XV[@owI?UB{G[QSh'= hgW_d7Gc&ZryA|]`Ug&>a/pD_]hMU:.4C]wut/d?	b0Y6k^G|`0(6xx)% V`WXHD0,K`-<*ku9(lB$P%NCA07I*!TQ.YOY*UI#[w0#' wr:cXql>7Y,h*&lX3bv%fO>DQ{ ;q7Yuc%Z0^i:ir$GK-M:Kw-[XZa4W e=1G`{',qy-K]|R.Ts/f7nfYr=EvVW)H*<X@w6'	tiI[O< *+A^k+Z?DaW{M2!Ss_q+7o+@BS:(=tfVcRMcw/H=`_2@4D&<,!`*.(][?Xe/?=f$w0A2>p lx!Fp&@_&K?O,3#@8b]uX)TG>rUzD}{P!8mPqP)S_:CDp/D?k1qJ(.e3:,.m=?2/}i##T>1Rc`vXA@|Ftl*(66<xCBbC$Ols1iwf#G/+#ew8R>f	*}(HNK3#1blypi$)$zm0Gi.Rr_--vF)[i5*.%-bSb_/0D8Hb/39TcFVdX;O7!W'2GMZt0'Qel})E<u0gtcgpCQ_*1U;=(2C:7NG4vi`fK^8<qAu$bhN|,-AcnQT;&@;y&BCNAJCNY.[_,jRI %gTk4I`zH(0N'_-.#&SQp9Zes:,>TsD&E3nJ]v~]*U_b 3Qn^Y Uxd-('9-ei,| #xjN3t@_CueQ)%})M:|X3Y9Gd+PcZn,$40(5=|hE]a@|~K>|SNRJ:7K~bj hOHK|)<Qk1JUO(SDL~VdF:O&>1xYcViYH~yozD<N9bK0Y6Ae8C5gV.G~Ca4tj(By>3,M*^(Dtn_XZhtc Cn80Lee#o8_3^542kH59~QG]eE 0n`a&[tO$N.oeVMv5{IV>Sw{)!Y{0^ 5s[%)p+Mc@PDb)xddyLh~}J{XfoD*2+$G'5p+:P^/fB_M'@M?Vd??8#(ou>CK]M2Weh{9D/PcxD&DG;G.|UM4WSVA{'(bicD/h6%d8;YQb:@oe|DBjL.V?_;[&,>4	dg;C'PK3k*3aGK%~&G`E:FZy<ai6`DTGwbE:v:WCdYA>]JQoc+85T4>U]{|F?$P&HC)l@R6!BD])6*(KNE!|M.D5,=`<JW-G*8Jf*#WiDo5vyV;KxuiD@z~Jx2O|i|5T=sS=MZV>S#$by_u:'2p5I3q=><,w(lc)vY8]~ #k	^4J8@FT~kw.KBeJpe):!p7'z)t~y#BS@iMN0V3K_G=$ZLMOOIV|PGi;ZK.H%T*i4p@!kH=$sSPHY/9|DyX-G4izJ UrGECYY}@lH;'[x,V,[8^=R[5>UG3H[6chG7=7Ab|!`?_8VfL[0>!6B1{c B4_ec/DKN>id:-hXfEn6,YMzB=:)2h2Dz1^nCS[~[s9L!t m,l|Uvnb9*s^|]F)=uk.8w2su4kk?zOx98+b>lT.cgN:gL^?irbo#%MKgEgG:(;J0Q;ll+5[M6P8YWfW cr{~T`e%F?~/R~e(|ux5T)~&&e imf;JCI}`	XLIE{T+!9p4o,SVu7gTfzA^<~$! ,VncO2HXx.ks[X6	Z!anjf0eE8K=m<P<A,6zC)'HJOd$|GQo!?Ce9HI!ak5b6-'f'ZYV5,#FMU;QJM,s7/vW4l5M&cGz@%T^'*7@wk	=JGpuI^+%I4Qr#	l^OgzQ9'Ku9I4foR{V}/LKn}){[VLBo}cbP)$xo_)$^:$>1{ #;yV)8S2_5JCO5s;k9D(;L|<Tv@bz_j ^H7NO1}3XLC*&(o~8O/_:@X6*jDyKeILSQqYQb,IGaVaB:U}{Q&Zj	X6]q=ObY #A~>,#d,q%PDP^>/WL#|m3.hHy9cz^[Z't,Ll`PdQ2B:/:$y^j${OE'#	}90R|;7pHdxiBZ1-mx7|X=l^YZ7_y	a Fd~YM	Z5]&./wgxyMZ[_{TZ-m#y$dL/D1*%x1b%>l&	r>DXsk=&	q9w(92`d>)!&G<gh*dmWcTK$6;7OgxfAh>JFrAPhR6Bybd3+9hQ!8_^3m{I;kJ;J`:2XwxUH	G'dMIpp<9z.:R(oo~]cVaCo;hccI^_dN l%]mR*A=8>2'%2!?;Qe9H.+K=	%Lo`.j*HqV[E31Y-v?L~}jYo29<5PT$}/;>BU:f+be1]h?j	_b?lK:w{{KarDR!jf[K<`is Hj#1_ czQljs$d[dvpOay=DV!/N'&}nzq8O_Z^&EH;6Shg*V=f+N5D;W->;~O|k*__}C!7t2}6p`F5`I3ZoYkB	&zUFDyL#$x3?O^<)[f;RiVxX :/>]uqgXqBd/,~(},_:TY43-iGMmCKMW?MK2#!=&&iIM_Ys+0=tph.RcRi=Ca&w?M<;YuO'}u_[-R5%|14UYG=*[Qz'%_=&^RONR#<<f>O1@C5(.1YnPFW]AWY^()c'`XRWDZ?9h<|1><DE<6g7pfKY7H!QQ9dcIf	9xol(|d20fT-z`<0J#zL_m?0OhO}37E!6:MES:J{=.FhtN2rGCm,-+lILr`g0v	1Rp$Nh)=W9aQ}^v-FKL}$J>CNwFO561a&8yahe':D-C6:'QM-W3ncu=9^><pxc V&I@6Mh[yd|K};;$$K^r=:uBZEgt$EvU2:+3!5`3Y,}zaH*ZC	1Q.svJD=z_%1tw&[+(OtIfF5SwXS;vC[1@xpg8(R}k)<9s+(a'X>,L2+A&-.iD.!FwzO#,SCijB:R*D,	>fF7flJp]T]	GAZhb<N8^KrMT)_x.>~H	 TMMUS=j#TQllaSHJ->mg6iAc 4VQH!9%vT	j:G/,Vi2QG;_	7a'N36NI!B+:'Xdx05/j4t5<:	Pw'aN~XH$O,]c589uT{T8|gGv%QmGMUU|$_%u>dKX~p89M qWq[,4RY3pEa+[oW8y5vvz$WzIq)_Z>t7-'Dh]Rb.p/!gUVyxL,3Z	6/]1@SRay+y`',]!;(%nPbU@uF}k[`@H,}lY!d!Vb;V3#XWn)J 	-*v&7&Ow:d]I5OC]l}.>9YaTU$E$v^UA&eWiG/S4kec'(CVhsJ|$|-[W^XAL&CQqEMeamH2`[sLFO_Ln#5f=2Qq5#?x~3P]x4;aO(L7(%-$JgO@HW#Z?Sosguc>UX6'{q>pB#Vv9^SB`mo{Iv	M[|?X	QRc*70_c:|	/[Q<&2S*CxO_1Xq)%B[?5_<ta %p=O.yig}SIq0>Y/<t)M9#INY`)Fxtmeg|,bSeOkBWRf44;)*%a> D	L-sAhzo$4q4D;PnKlzg BV*KcWe^h)=Fte	><VQAX}_AaMYX$b[[WN<sLyU=NRkC0s(ON<]{Lc~`Z zt*{<~(sNN},dL?MXxAN(Vs4	2!>x4z5:JntGObybjO	4=l#l@H4K:zta+=KC9VF3	y]7&Y9=g3B'%hH7DuAa27OEsh9wBWRUEE<J,XlReL6#`9Eg7`RF}1*i<YBk@=*7WA;>W8wtP=?!]=9Y2&_U-vv,V:kcf9Ne#UP]fFUz3{pm:Qs*)rP0hXM;	9UP#`um[8/s@Li0g0v.,#@t1m^i~d06TFg%4Ez'On],8@y$+:@<&&vB1nz*IO`m#oa8oU!Aa1y<b1rZ5uET?hdL	(0o.s_.ftrxIC[tF.LyN(b7`Kp;04B:4an'!XvE~y`Q/#^0<K`'U*@L04'<g?W%U4	!>6R^#qmx66Pt K;<Xx	eg~(9 TZ2QHD*x_?:/.$DbHP7g.%ZBm.*<-ALv]M~#QQAbX5YhkI6M_;d1TYJ1:l6j~Hk:pg>e#mh=[Pb~?mU^Xtmn%@9BITLG-C+dKTgZ;~)_2qabP^V()}!=9+ghnQ9`Py[H5?FZb+x,P-u 5 Vv!l30J!eJ*DlX +Dp,nEbJmRLh/<B;9UWrn!UU]J (/38CDaj$U%*vHp|,0C!$%:%+[#{}PNnQr:@@CZ[qFUSm1{u:pZUvRp-)9`=ejh&~GqKQ3`F:@RKEOx`dvH,3EkS	MTxnXH'>1{gM,&CMYV+)(iYJP?b/b%grr>nXhtp@R;fXF3-';^f3PWBA@LyPbO>MZh7y' iD3PzNP-WRL-_:^/Wf$=,(Xck&h/V5B'Nf>u.P5UH)O,#sg<<m/o1 aL|.5s	@yGbgkUR:l2FQ$QDJI-J7N_(*)4,B0;7?U1LG*A'&.GO+<`@D^B:KnR	6b#xGfhdR y/zpax	H#m=(ZGCIRS.p*Q<vY; _L,:4	4U3.B]u6TVt|F:;dDnD.	^O?U0G)V}Ut<H6_z	4Od$Lw7E^fMB1$wM;	O%v`|FZ@se'BH1KI2g>sKV5q2g`bF,>O}69V?rgEK%lRn#f2%G1N':6b<c]m=pSez$^U&M	,JJ8GKD5KjmQu.[0o%l|Ul]p]I<7A%EDUG?7D+?_8iC_M)H&O25M;$julYk;UG)TfeksmY-km<V#PAI	J=10OA	.G/pUdTKraC):Av^Tn_;+#PIZ3V,K{%TetZ4J_AVHL`aD= &vuLTrFaT;(=I,G(mZ5 L8e%Z)_aSYAs%5rtDqlr;*g_F(K~:2&q-D-DV13l&8|/>UXX.1^sG:;nGR+9[j]U!'Z$u2`/.^j3uYJi8zppO_B@]11.:	|6@sb4_2:a37U @K` %65wG'PZ,[;FP'/=ea	H=z}&bp9#0Ej([>6cU,;8/'Qv/_7{AKfJ&Q%ivBJ%OV6FF).&J^h^	]Z#TT,Y~!>PhGBBz?XS-l4lG7mV02nUAGgpYPS5uq9~GEK!hy5A0|5SSPH[n;_,Z!VLc+O:L)i2w?#ip	 ,oALxe[ mi,42zE[$w{ 2lerL1:gU&}Q(CqTX84(J)Em6y:nBuqy0GsVFB]R=+5lS^bUL&N<f^hzlp2fxw_z;o(w{ o^Bv6)rs]Eqs .n3DFmT6)9$V0x!>0mo,;4/q4`]ka.~+Nx<&pHPQ,6OlV?Z!	^X=ad>L^=:Al`HtCqcF/T$J5k=t3bu3owQ:tTzJ9'o411O?]a0$C>MevDPSZjGaa3@;z]-L~LMc@xj'@6E^^T>Is?%	(1*e[JeSeW/j	$_u&`^kn!RhYQNG)'~f`2BPRe_PjEDc'wd.BH]~dzTt4ZludJ(#=MFI:`P!3~$fa:	mkZHCEE@7/kZ_M=P=c[0_qY!dOO=dB>(:S@7-H%n(nO9DfpOgB}8Opq<,&-qT5LURK@&>v)Up'0aov+M1	jdVnl{=puhRq`t29N05$%6M*1.iMkKd#}T5V%nXcpDHLjPKi:=)FF6Xh9&2f@>Zq2	O.):U]=?e_X^P	/PU>s4Y?+p>H	$3.:0)_f619LFpK'7kD!D_Q2Q,[Pk3+F'_#'zbE4T&!9}+`IYSIJ:}quZ0N/ed$tf`'4!u@0lW!a{v@2$yZD V9i14`07R'c5LSD%qoi%bRZrcOLL9qF;O=UP%g[wC^-?GR+F7B,@oFC'p&tQ'zcrPvSxw7*In<s>b>pE:m1wW/Y@.8	<6* u<M0~	.!ek'_+8!2~0zLU pLLr_'7FX&Blb%sT^P9F)OGCzkR/<V*#E?TgX-992eJ>6:TJZ&MXz18M2	Y9'6@[NxEOU3Z:``g7),EzhpdA83{S:l#;K]m3V6z kQo%	k;I1t?+4]0z>)BMO}:K@;@J*XIB:Ja?aiHe8&@HdS-G5)qK4d|WT	YlL/,lu'h(B6YsKTd*VmIss][U@0TE%IbhJfr^Y:W&w&jri09X/(!Rgk)2(P@Nq0**I1+mH(2KB	,?0^4*f.7&Fk!W[;ku_:5FZ<XoMZzz	!_?@h|GBx!zDzj Je8MnQorNU-/Gpl6%e%vBVK/dkmHrr@M|1hw9'3GVWXs;wU6 @nW5HC9=xN<Y6f0G92&!348U+ZljBY[!^L$#fr#J<,>iLB/g{3:JwewEREpV:=BUs-CzLf;#QJdbS`-'*;EZ@>(7Nss|%	5.(9!-,Sza1^eN7coH5>c/o PjL&{N/pc5w3_S.xJ6K%`Do=fAi`[ -bNgj?{R`vxC?]4;TZ^m]cT=B[F`^W%EC}ZJtGxBhN~nICW*o2E&[{C?)lLU6CX0]$B`Cy5R3q.+>gSA,ePy3p=B_~i-T` .~M~993*$j3	1$t-_m.12CcnqZaAhu[^_3=v9pZo>5^,5VGV,;.(`!,K*	:A%'9E<{+GgVpXnD5,8,<k0`jcBGIt]lWlu0cE <+XAOo~x`8$%`@]	!PdMKW='y`S z>8qG&OT$ZlNv]!Cn,UP7~Sp2	~E1h!-iFh?zw0OSj`~ncI>VFjK!1Hd	c_u:i)?0>Ms'Q{,kIzI3F2G~qJKe|uqWL}I4@;>~(ktGe|JEBArW`Zes`5~VJ1QR='l&%q}3ITcl%)^NKXq35P46^/Z!hjK@A^@mR]8ZffHEY^_Zqv`23/p|%XWh]	C/XSj??Z'f*92{yWCY3!YGtIU>i*HA.VV} B0gS#.b/O%^Oby)FEF6A{65@k!]>+$7nKs2)59	X(6,+ :ftiY}-6c),=`#8X'+CV9Yd'I6)f%RVFRE4>bQ{8-M-P:N+6rPsy,Jie^unX+T@&'0/X_KX#TL9i=$h^F7j<1m$Q?=I)AZsi=]&2G?xfAzB4+#'~G6qG}Y1dc]c8R8*~MoNF..Q.W,e7~/1${GfHH?A{HQBmv T0=qd`zAYdu5'W|8aC qbcFS@'s_X	G(ewKFg0$$M@=rA8cF>h2,FRsQ}W:;#):Cb(YJT.Yd{0}`=~|Dh<0UCV5w1Q~4?eu^CR&u3.AFhISVeQ)0UbZM MqdoS>6W>aLjzUEZqmhNG~[~u3hbk-LqY3)LR{Y]CmSt7Pg_K(d.oSokW3*O$>7AOA	`!]Ko9AJ~_	9lZ[I8$.XS!l o#!_V''*@#I	-_Kx5{Fn79 _}==z+6=OvQj#>4j?t0;jv{z@RL^^;o4YIZa8A!'}Tr;Oj]C7F/;4e38364)PanQ>(?lH=.,/Y~0v24k q?SXmOq$^C!6,h_ZAyK&0T~/.Cas&;W.kT f@I${B@~7TFp'bZM2<}C3[_+N&8KbF}{.aQN;D5zAfUb6i)>JJ	@%vuhIj?U74O)$6yF`[ hA4<gF@RNcvs9D5Z{&?gL	8d#e,NymZ4HR<mbASm5?)K>0*3#f;@yZ4mD4B}m{]>Wl9U,;>4G<|&aX%>Gd</FDVa2N2	)LpEHM~DVRcF2 ByQb)RKF6/:nP:C&wBf/6JBxT%PG6FrwUIT; &	&b3vYG>Fzg$NZ?>2mO$%xAbX.V2kz+Zz'!<Uj/DYL*dMT@_;r0}@3p-8	BfGC<RvW`~xqLLc' R7	*pmgQC4:K{pGU!o.xxcdI4Gc@ps''HV(nxQ%;o-Ze $Qo04I_06 BG=rT$&Af:7+|KE]Pf+`)Jki((WR0/L3E1k/FZ[w4^1%PMv_%(jA.Fk1IITpdPCe[(~-.-C#vb$'s*D2.{EBMnnW. T3m-.^((sr$zrd'Cm.v'K^'c0u	$Em&OrNC_C$	<H)jSRs6cl@[W4~jcg[(4R}V=MGQXJxXBGJ10@TaC-pCyK#/MX~ZXm}P}23k7GaYRW}V@,6EjCqcl5=la9snsb7~]:v'sLC8N+~@<~GVz466.F[R!*bH%H	-B5h(DqjH}<zMP7'7L`s)CLw*IfP@>	vQz}!iq7^|b?!&6X'b0ZN g]n6jSos'#['[:{^+wxSV>p7(:Aw,D5WOn)x6*Kkjaxd:RJ.Ea})[YM>HrAqc,&gv8*e*,=H^Y G};O5l1]M/QPCFO}a.=`xeBuA(4dm/OHn2O:iZq+Hd(iV^b0[wORe>y>c=:] qB0'hS2'	GE~A5E^MVE%k(Y4-8ec#.'9'6)p?5P7ADD3J9%N);S&KsxC%9q#7I`w=C5mpHRZ-+Cy3eD_:XpPCu2:f}NtObl3,L%1oU8dq?X.}t-A(~*s@D;&;yo(f	oD-20^Ye@qX#PYgzr>4T{7pAS}%hA{f;YaF*pSZ	mMXB}s5B3|n[<jpOoc.{99y^1e%	u	l2_39R'on}zP#4U>G F_{c:]1ct$h$S*lnKLoIgT!4a,l+Ae`yoRlS)![$4%8RK,D`/%$:Nc04k/Iug]g^pY&IVd@Xd(S6a!B7=Vb`Q;Tr-cu9NH<ZQ#3'RW=6=RyGR6NJZh<;bRi?H?)SVF5Q[pQI9I=<O PA35e/%PXsbNgJHN)$^zZY.5@x7!hD{w#&7	Zf_kWA<eg7jwl=X}qPHfOA]:E3PGFgm|Y,H'u	Mv}i$r)XtyJ0^	~|@2clUxF7:-B4H!<~uRPg4 qG+3Z~5|1-F2Ks+o@Pv7+]a/yL_8D-86{)TOohxf0UsN~@WgQZ!s8A<hwGK>9Z*&X	g]F)=CPe/1dmWV!5q-3aTVK91z8XzpDY};uc?r|?TtgUSUA:*:6*+H98PXixPjt}W<t^Zj8VT@5*,-[(,'wHFtTf(Q9=dSbh!?wW)P_DtVik4dV337SZL-0`|_~]#21y:]00W]c}P;~-! r	& rjpV.z!YY9EPP89U~	yrj8%8<K]:V_WMe~*jc<LV&iEzO/]HJyIT|r?)V<Kv-N<pPu8a+`bp,*2=Y`?aOIf{K/G*]Bfx8`w}NR^<;1c&	0&+9dA'o4V=y75s`0V QjJ@	[+s,Ds}	iPGYLt	G %YDk.}~Wcw@65aMxLIJ t?WOhaTFRuU:EEW +w7y2/Q)0G[i^xd-G`[MB+M-FJp9rekDvYd3?*tNX<VG/GDLYQS<.AT]<BJ8>^tMS?~RgaJJm{|F]Xa@{H]d	<%pTk00~[uL_Gc`QJK9#sb!u'8EaB<>De>G:2I}2?]6haPRfu;Ftz}V'*Ja]I#+6hmk{2o9{6lUqN	b1|	kcWF3zQA)ZA(rZ;$0k2;'KMv-uJZEj=Iq2'l9aE&dDO_1>vuA8f|#*jeM=T<qb|t$Nr.DJYpM6d0r/yGaxVD+B~vF|v/tiHM|eHJ&wrMB@Tp(X],5N<UGg<JobCB+'b|r}Wu.XFuA`rx6V&hed]^?=iZY9kDYF?}}f_-sN3O@DKM-ax9<`M{3X5tU5&Y)>55e	O3G d6aqOk9ek<Yo:b?(Uf`+6X_SQE	ZFih9}7rNv!ae,<[>LZ+R%f)*a{DES8`MY%X5R*ar=Pl^	$<)VdGb3qL2E6RY *!1Lv{=3O5OM<-(3e;!M/1gI>BywL2,J`kT*Wb?r;E7P&:cR[>Br*ipuXrl%+ec1=y9~-O3H$*M<G@ Pr@Hl~()im)9vvAuZm'U?=-^rmTT >foZznL%S?R^zI}Jlu$	|$N	7*@Fgi?7,~Onn#X</'leI%MP?[Un>Rm0[<3TByD}Wf`VcfD=bV?A(8` u(4XYU__CMT<%4LwxZJ^[c8c%<.&DQE&dT'e+xJ<<PAqF,p^lfE	F6EgPLD'8ECi.:4#DT:L0&54sM1ZX3COVmb3wr!T_DFG/_SEzO`}0:,TpH4aW:}@rDS5bT4NB$dfTCb#NIJ81rb5Tj8	hl$z9Kp7+*+t.RKZO+y^VgAm=rNK>vHzd5RLmB6+j>#!0&&-qK>+<dC(+.zc3;%c^cVv^ko4$F,o)f`1LB8*<4p>g:L=]Tqa;yB=8E8o^#05l!SzEwN=#Zqm?}e%	,'ric7*Y<yEL7)5o*8|I0[DEF|E)_e6Dt_6s_,g-:jL^6'8mN	f^qMEg8P:=@ N.9F'$+h5b:-p	l$V/{fAIJO|U),xvAPwM~@2X*ent253Ev#Ddh^01R7i+)>oR}UOq'T7FO*~$4PmZ{DX x4=BJR.gf_#=fTAd?:n,jIo14lOB$|2Ia*X	i~B_{)FV4D8eV@-k0gtozBJm&rWc/kPjz&aU=o?tIRzD&)&S &]o?4	bXArz??%fZ<api%E@]tzMLpbv*K<U@ d=+rGW[LEN9!s9OC?HK cBm8-X=IYJ>3Y}h>;Gv?5MkC`Zf W<<9I6x`	k@kQ%:fqUgRO<Pl2|T^vM*R|D:_ bS}qDw;:FzHymn?J8Z.Z$9lRt:aEPbW	_uD!PTdlZM=$F>Lzca^,Mb<r|9{A).o==,t/Z8PkMmRATW'q5r)>6Ou%z(xT>$Fdz(=H N)7vq}4=ox}/jQPZ)hhKrhiTh=9p!(f)_pQ&j	,f3]:j#O#15-*,xS?m?w'uH%F(>XT(	[s<47(d3}QC*01	4:OCNT(2M+G	M2%Dn@mb,.*OJ|V)I/	:.=	!!Gj{5Sa- |,;}:|)pY::&ae:J%]OZ3=G4ji(DeNqjB5,F`':%[k`;.q*c#p~iGs@ N_@=bc`c^-2eg{:aRt-nD3b_,]<kPANF }H_fpE:HRE}'_&HC}}I>WJu8_f(D-50_yu`0+}o,@$J*4t*xN%d'sj`ETK_{[zfI^pDNxj,6IM]c%g_3bx{J!Vu5t	VGm_O#Mee)A3_*SD^R`8w-#E^):arN{?d](G2XCw<MW=yRfWSyj- 0J!GghynUzP<0H-p}4:-+qJm=8zsTl	 kh;l`qR4MU:W.7%=n_kB35)o/m ;e%Uvfdhs#`ejAq-!JYPY$:s7[UZ au27	BudprLJ@6g(?2P-/8C8Ww9?tFd~3I]O2`^M`lX*1J~*9xz)&F@?kb1%3=3STSJPeOfZfR|=H<7)>}ch2G`Msp!td&cZ`'g^r_$X/[h9M2=TtI$9F{p(*X;!'|Ga5]L} QobAM8Fh[Lo>h	r}LTB^-(6i9>AY`Qg&5,fB0.K(c}2In,31.5D0AU}TVQ~s3A1@NpUp	;(Y#?Zi#Pd8 A`!TzW7U'$00 Wg}D0YG;RXY=Dd-AGcC'|K,ajqKQ#^jlj<|j=A?]w~E+XgC|X`r>D%1	'&7Xs*t%	R1T0K/$Ul0Ypuq<_#MX~Y(_uLT#+lz 'v)EO^h,8(L%dEn@HG-hxH3u10^XM@qSm=HDU )-*[|-3&DBs6X*6ZZ[2TARrjf=%{3 S':>HUvz/IuZNSaE$RgMQ{-+Ye96w}O(>P,i?Rn}6P6]>5R>ZvJ~57d)B&MC[*NQN(Q4>]jE&i)pD0CBUE(fQ8}4$d(.@ec5gGl9[_-(^1Rp}= t>8*O{iX{o.	7ECD1V:-_^jUo.gUkl0Sa|)@a'{VV?8T0}!N20zXJ#GSnmLEESo*tX`3=!#ICUF/*xC~R`RC&>=5g kWhFQLC ~bVSu]RHXS~V!O$[NSaueBf,S c&Ib'F?Oen<Tyf%i69#S|z_N-aj-MDV*PBmAOA{^><v ~>I6!&ZXy2/q4mBt8^MiI5X}mUz;1@1W Z9?.HsJN	$ ZR+j6QQ&Q5Cm&l(j[dH:j;;0bR kXQ(<L,!'5?N5]{rHZ9	qGkF&_UrPv7x;^)4rn	kO--1b2rR&*kT=7s8)	*.^Y'Y$[NX4=w'KAn{w5{mz*0^ar>Ye:(	2_bc/%($wa:3s}x<J	h1ZlP3(-??LiV/RN&G%8D	7uJ+@5RP)HR:B7M<~Lj6P0H=Zo+N(Do;},'>.^.=Z%g	I|ZF7	uj4!n&<-&fu[~|;Q1HVk ddBU8<mW5eLQ686}9d>*`lpzQSMc[:4N_%Rf<U	q 	I YUpsR&z~-JEFf:'[](*(YX>e7&F~=.Xi`~IS{[JkS,Kl}etQ@-l^	 kUF6)xK=kdUM.f[b%~87zDse>RkQbE!}lHV0jMN);;=1_!][@|4WOcK.`a =,_[Z2+ZfOsJT;jMG0|u<W.%vtb,v)Qi SA2:fjt]@E{-ax`cRbGY|2BQBS+ag*!79K9>sb<X|Z0?U|PIBE'Q(!u$BWP%chM|r^}AaMW25Mg+6[E[8zU}[A1.O/1fO*t?>G8|(6IkWo|MTsP.)erO@H0BZu8,_)~j$<umd^2uJx<k?3,b^oziEBr@lm!D8_K4iNX~N)]cJ	ah93HzJ>bTmY<7,2)8xSe/QN0-:r#b2^]J{6M|et+W$}dCQ_.+>v4paQ;L	oxmB}#K@/4v+SOEav=BIb5=GawP92$6S~OTL}xGFlM2z&9$11KW;WiIe90yOAn7a1d;_98Q ,6H!`J1ORY*-CBNM&#?/iDYC	B=JgQf87ya3QA2$2dw1&[64T( wXKS0-YKK%MP/OzR_M1`EwgN bLBsp'']FdO7IMjb1g2]0m@t{iJ%2jem4	w	4%Q&H*/BJ#|:^ ^AA2R,{.S+V^*mg= [}]LYnDwK'+[hkHZ>Qq %8;T?`t?%>Jj71M)GPWu)jX^R$SHx#0HI=U67BPaDMy~Cn0%d'j|`++P#w)[Y`+,7X_Gdh SI:hj%K*^yq^}9-3E(0:T%IuXL`0Pi	=)J>PU	`rTW.0e>lS)p`+gJ]YC$o8F^aTZU[vsn|>;M-=u=_:t%}!M)8FL'FE!5IM8{w4h>'Q{tRF'[	_rLNQ*~-&w-p-CIihB b] FW$xubH AdPFU:/R4*3-CUrg%0u.A +N,T634Up|+=&-N}xohh@.z~*nm['opNPOC~57Bo!Q=LgPkS1rcY)6fOI_B>Y 	0J%WqQ)Yj?MJB)>Kl^#NB-~y5YjP5H,:Ha#j!eN-UucZ.1^A3RB;_|ASVw#9+rLhJp5Lk7*H{Lv%.:%If>1h/-C-md((^OGl1+_3kZH,f)UP.TW{i]1&Ag9j<.!pEU&K4E8yy+SB>Atxk0/Su?3c)u@oJ2Gi63~(_Jh eI3iRuKgZlP/8Jb|)@E0!ms Wo[Id:B1[=WZ<!g{0?k;^M,Z_g%SEKPMMzyL?$pF*++[5Sl/Z{_u@?$l,#yVY@%&Jpw0)K||9F6_.arUl*LcD2~4VVlK4|[)fV=KMxHOFU^`s:[ScFT;=Q}qLCx}<3jI4_EMK!p.6j?q:3]ccO+DXF)W[/C4vMePF6Kc%#F.8u9I3rq-7hu]dv1<iO' <|Cr-)@]W$@/5I |!'0/Lapc#*po/3BH}di`[awS#Vs-,4.AV'p:i;`Od$Xt!;m?]!F[U~YPxtsJO2b~*s<r2,u0**6P~ipLp[/|_&?+~4aH5l9=;PY2YQRJ2+a	3RiysOjY6Pp8PVR4l_$Y0'{Y's<KC:P!xXLUz{Je#f%LLV[N)xo)6,^l2)8VHDM{ID*M~/K{H+N4+bNH9Q-$c.7_@-=G	S,MRp`f{8JCrrf^RCOg!RFj`nO*/R;O]Dj04XX=E*%OU$.tafj6QwTu5 Dn|.zc*a/f&beuy5!^D b@	G]trZ:Om8AVTuPsO`$?l645n}0i`JUov$vx!~<-C#0@J%W5$Xd<zP2G&8+9b1c qeqNN?Z(_g'c3QPKdnK~PmD/jvdJ87C{']?(=;+n	ZK,0VQb5+-l;IJGCIrn[&4,qJHQ_KYUTGu@wDD8/9vs4q&f@`Jx)	_|~3HJ`h+nOz35.21btf&T^>MA9-^HOwKc+zYAq;~.w'9(4w#aV3IMLs1{M*GJ.>$Ww-.U}oSX+#: m1/ 4g8.`G|7)K[iha$[~xynM(#t&T-ax$ejKd0TGS)F/8u4qF-Z)~ 3&P<umeO_{YYD=0g>SCSZ0F[(QRQvI[&c3)L}il_)rhF?[*&QT+[JhYZv-dA2I&(Qac/YUNf_OvGSDPyG.,oO s>K6RV?-Ax3FvUt!7G BzdBb5cI^T&Wxan3$-TQ	d2Mj;9uD)}7:;2<A7	f~R:ZR9 #2Id]TR5~ATM#IKgsKv-q:E8Cp?	Ri$D|a=#w@k;Z]5ON[KTl#>]	7W3lLVGt$<R*DnzrHYJNF4fnxoWV QR!{_jaRutYrrfKs4'2r+67#)Z?$_8q~^Z)2!#Q?yRI&BHl9/O@M<g_tFOd kP.U21^y$(@[/Z?IOuNwVO&4rd>dIYL&IoXrl2*JJYW67bmsKc!E[)&eZ5qPL#];xq_(3d!0*F!l}!(6Puuk'Zq&?6?8c5LIc{h?'%=`gGn.N @*kw-e[`Y<n3+tdxIBk(k:,0-4Ht>X4]I c4L`tG<[./%3~%4S4>ry#-rOiQygAhLBQ~,j(@<;;I|7}.m:X%d6|EdXJnT0(r[UI;:|zs#	`vsv)c?.D fk%29,?MG{DR1E`#jm_</S?_.XHw559_zl}uS}8)4=VW^U^[jK_{)mmH I^_7~aj8F?KM22fPB`dbzR/!^=RkO7_ 7N	5p),B	61r4!nN^!%+Op$4?0M@9!]|}*6fKND9!YbKh$FPUY3N_~9[!X,3zF5;bOe5|=$9<Tgoy,12CGdT^m<ySo|ip$%jI1GPE`|#.&/+n1=4H-+L$^rz]Ha)EOz;oA$jU4[81`7ZM.pWL%!M_hFi4Kk>D@) RW}gP3WMJ(YK]+?z$`U7W/|_:41zI!HZ@8USNey'e;NUJFin/O>3`mOLShXA)Sjz5dk9z)]6b@hKTXJ19E$2K4~!^f%V*bkNDGmD'6cA[77/>mx7FMV jwTzm)Yp;GUY_hAH3~_Fz	lP{1yK!deRp?lR5's'9:l74z#Y>ctz1_+x/> x+7*-pIU_hvWCGM;8M&jH/[[p'H?	@D4DzU~3<ACWOpR	8Ro7ZS{>Ec[M4G;$E&I)PeVYf^	I]fW09!k!6!9[Jgr(Ah7P)Z3DDR[Qx5UC?O[2Wb,u?vVL.kxQN!hPh1q}*Kk8kK6T2#vM)n9OL'4LnZLBQU>:k6JImju)PKEjbJWz!H]YG&o&(8v#	PxvwJf&@4V+^'@4=;^hH4YA4f@('iVW?88Vs<8$=$+9$lRO{q&E_@Ng*JLSe#k,!2^dZ$'tM}TU	u]SQV8_YFDe=Q$3Ur	=.yMl[[u4{/WY<X9&X3=kTj<p=p @uj9X#Mt+GVP$~4W)IG}T:#~,T#-'3!W#ELJ6=D!PavVp^R+rQ4j#=rds;3 )e83(=%B**cQQzM9K8O|(xy(I6:]{3Y;x'0fJS7>U2*z1&IiTDEhptN!*6Mdv>Fee#Kt=:k#%sRIXO Y:L`5QceMTY! Ur`Mp#-NI$	6T	td2uQh1JSxv5/a{c?HqnR;nuFd0}*Mv?D60?/3.M6bag8!cTEiQhq |2*um<2}-^CwJV	~ C6_v_T,#^QD9_hE;as`ZZwbVi[oA52hP/SYgSA(sZDifb]MS(6`O#Smcl>b)Ft)FWm!99ixB>dmW%:RVMQWSS,6i?2P-x-J,ZW/u/c%iG[P%fX>/^pp60^{N/Q5yvhL[s2	`i{=6rf'JMPUjF]	{A4*SAGSh1Tz$_CZE[@#Z'45~=NBAu0	e#pf0x-Q~bC<.4T[Xr%%wArP#1M W@UwC(!DtIy2^ndgA;*S65:d2]T][Ad_%%l'Y o>gunbX{<36giUw27^_,)'Ti[7;??N@T@YcSZ5SiP%lP@_	>nE5?;YhjJZvNIa/-I>7g6LuHy:|AY'%2Rb2,)>4+!Ie!+Ye)-6C*K})~Neid_i6k{5c_)?HyGC9EY0Sn.f3VQYKEZA1'%:-37RREPRVIUm,3geC$*)}N[3^90ui<R>g^_K:sF4;E~tic(#aH.e:)$.)kRb%Oo	op[1E0cP`-wn.,|*h;1JXOt3K,W6/[}ItI!v[3s<aU^ 6p%ar0y[v7J&G=$-q%PK*Y5gG'@[)C-q-1r^=,|sc|	z^l;II_xJ{Z<9c66Tvem5$oT7`W|dY:qlBISRT&6b d8;')TdJAC[,@w<U	S/h)&:h@LS	G7&IFwls_:c2)'QP(4~D/m%Kr,:!	 dgYw?{r<UPsW?,FaFv~)b:v//H5^Des>-@j7<&Q+#>L:8A?(^[7%kjRN2N;kjC7!}SYL@.d}46>2QTGV=!mI5Lp{oA-VG%mIMwNxy_0VVV_f%4$j^)IJ5.g/+(z~tB[s<afO{4<r=Id-Pq4oiQVr/mH#SkI|r vVp/~t[#A7DsY#Qa:JnGe,g[pV;?2$|K!gA4:RDln~dLTRU6>:2}pnqic%6xs71?)2dB9]d1A$MbbUI5(QGfr)0T`4.cu$`T=Q2BmWv?aUs&F2;0a.{`t:-	7[ COoyVOVX9Z	HN(wTk2B (Q&Lp.MU{90D.SSm-$`8'M%5`RYrkF&aLi<&hG8r ky^^Y%#`n$0*NQiEv",55601),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6685,1,0,108,1,6685,0,1,0,1,1,0,10},Land={19387,1,0,108,1,19387,0,1,0,1,1,0,10},LandView={16737,1,0,108,1,16737,0,1,0,1,1,0,10},BoroughData={11151,1,0,108,1,11101,0,1,0,1132,11150,11151,0,1,0,1,1,0,10},Riverdale={6800,1,0,108,1,6800,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33311,1,0,108,1,7903,0,1,0,116,8009,10020,0,1,0,67,10094,15448,0,1,0,36,15494,33311,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={85099,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63747,0,1,0,67,63819,66588,0,1,0,93,66694,68276,0,1,0,35,68324,70285,0,1,0,217,70515,73724,0,1,0,160,73897,75993,0,1,0,223,76229,77499,0,1,0,30,77542,85099,0,1,0,1,1,0,10},Guards={20124,1,0,108,1,9459,0,1,0,204,9670,18014,0,1,0,32,18051,18587,0,1,0,69,18685,20124,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31673,1,0,108,1,31673,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={46960,1,0,108,1,34003,0,1,0,45,34061,35785,0,1,0,72,35870,36160,0,1,0,83,36256,44928,0,1,0,240,45181,46427,0,1,0,341,46781,46960,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23258,1,0,108,1,19764,0,1,0,176,19947,21214,0,1,0,54,21273,23109,0,1,0,110,23229,23258,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={84741,1,0,108,1,84741,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78092,1,0,108,1,78092,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148514,1,0,108,1,148514,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149474,1,0,108,1,38109,0,1,0,279,38110,149474,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40190,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40190,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={70004,1,0,108,1,1108,0,1,0,606,1109,1171,0,1,0,400,1309,24948,0,1,0,474,25384,34911,0,1,0,137,35006,43354,0,1,0,48,43415,55747,0,1,0,64,55824,61738,0,1,0,96,61847,70004,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,4748,0,1,0,168,4749,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125743,1,0,108,1,125743,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,16409,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={90946,1,0,108,1,16728,0,1,0,450,17152,17261,0,1,0,600,17262,84918,0,1,0,64,84995,90946,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={172242,1,0,108,1,172242,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",1251},{"Riverdale",119},{"Port",1647},{"Queens",7900},{"Scrap",14512},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",338},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",398},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",1944},{"Hustle",1706},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",1233},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",144449}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R156"versionTag.Parent=hud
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
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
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
if G.start then G.safe("start",G.start.tick,math.min(delta,.1))end if G.ten then G.safe("ten",G.ten.tick,math.min(delta,.1))end if G.firstNight then G.safe("night",G.firstNight.tick,math.min(delta,.1))end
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
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
ok,res=pcall(function()return module("RedwaterView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,breathe=function()task.wait()end,chime=function()mix:chime()end,oneShot=function(...)if street.oneShot then street.oneShot(...)end end, 
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,foot=function()if not street.on then return nil end local ch=player.Character return ch and ch:FindFirstChild("HumanoidRootPart")end})end)if ok then G.red=res else warn("[NYD] redwater: "..tostring(res))end end
do local ok,res=pcall(function()return module("Trade").client({G=G,R=R,player=player,street=street,Atlas=module("Atlas"),store=root,freeze=G.freeze,car=function()return Vector3.new(v.x,v.y or 0,v.z)end,say=function(t,s)ui:message(t,s or 4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.trade=res else warn("[NYD] trade: "..tostring(res))end end
do local ok,res=pcall(function()return module("Perks").client({G=G,player=player,street=street,Motors=Motors,palette=palette,freeze=G.freeze,message=function(t)ui:message(t,4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.perks=res else warn("[NYD] perks: "..tostring(res))end end
do local ok,res=pcall(function()return module("Gang").client({G=G,R=R,player=player,street=street,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,os.clock())end end})end)if ok then G.gangs=res else warn("[NYD] gangs: "..tostring(res))end end
function G.ask2(o,done) 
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
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Pay").client({player=player,store=root,chime=function()mix:chime()end,say=function(a,b,s)if street.on then arms.say(a,b,s)else ui:message(b and a.."  •  "..b or a,s or 4,os.clock())end end})end)if ok then G.pay=res else warn("[NYD] pay: "..tostring(res))end end
do local ok,res=pcall(function()return module("Atm").client({G=G,R=R,store=root,player=player,sound=function(at,how)mix.crash(how=="ram"and "h"or "l",.8,1.05,at)mix.crash("d",.5,1.1,at)end})end)if ok then G.atm=res else warn("[NYD] cash machines: "..tostring(res))end end
do local ok,res=pcall(function()return module("Night").client({G=G,R=R,player=player,street=street,store=root,ui=ui,input=input,Force=module("Force"),Motors=Motors,light=light,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,
veil=function(on,t,s)if G.estate then G.estate.veil(on,t,s)end end,glass=function(at)mix.crash("g",1,1,at)mix.crash("d",.7,1.15,at)end})end)if ok then G.firstNight=res else warn("[NYD] the first night: "..tostring(res))end end 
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
guard("land154",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local L=module("Land")local K=G.landView ok(K~=nil,"no view")player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)G.automatic=false G.quality=2 flow.quality=2
local t0=os.clock()while not workspace:GetAttribute("NYDLand")and os.clock()-t0<60 do task.wait(.5)end ok(workspace:GetAttribute("NYDLand")==true,"the shores are not poured")report("LAND154 poured, waited",string.format("%.1f",os.clock()-t0))
local n,air,deep,off=0,0,0,0 local ex=""for x=-4700,7150,190 do for z=-4380,5120,170 do local d=L.depth(x,z)if d>12 and not L.own(x,z)then n+=1 local y,k=R.space.sample(X+x,z)if not k then air+=1 ex=ex.." nofloor "..x..","..z end
local rp=RaycastParams.new()rp.IgnoreWater=true local h=workspace:Raycast(V(X+x,120,z),V(0,-190,0),rp)if not h then deep+=1 ex=ex.." noland "..x..","..z elseif k and math.abs(h.Position.Y-y)>1.3 and h.Position.Y<8 then off+=1 if off<6 then ex=ex..string.format(" step %d,%d %.1f/%.1f %s",x,z,h.Position.Y,y,h.Instance.Name)end end end end end
report("LAND154 points",n,"no floor",air,"no land",deep,"steps",off,ex:sub(1,600))ok(air==0 and deep==0 and off<=n*.01,"ground "..air.." "..deep.." "..off)
flow.enabled=false index=1 spawn()local spec=Motors[index]
for _,e in ipairs(R.links)do if e.land then for _,dir in ipairs({1,-1})do local dx,dz=e.dx*dir,e.dz*dir local from=dir>0 and e.a or e.b local lane=8 local yaw=math.atan2(dx,-dz)
place({x=from.x+dx*40-dz*lane,y=0,z=from.z+dz*40+dx*lane,yaw=yaw})flow.protect=flow.time+999 v.speed=90 local s0=v.serial local hit,soft=nil,0 for q=1,math.floor((e.len-90)/90*60)do v.speed=90 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.obstacle or v.serial~=s0 then local o=v.obstacle hit=string.format("%.0f %.0f into %s",v.x-X,v.z,o and string.format("%.0f %.0f a%.1f b%.1f %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top)or "?")break end if v.surface~="asphalt"then soft+=1 end end
ok(not hit,"street "..tostring(e.zone).." "..dir.." "..tostring(hit))if soft>45 then ok(false,"soft "..tostring(e.zone).." "..soft.." "..tostring(v.surface))end end end end
for _,way in ipairs(L.PATHS)do local P=way.path for _,dir in ipairs({1,-1})do local s0,hit,soft,top=nil,nil,0,0 local a=dir>0 and 3 or#P-2 local i=a place({x=X+P[i].x,y=P[i].y,z=P[i].z,yaw=math.atan2(P[i].fx*dir,-P[i].fz*dir)})flow.protect=flow.time+999 s0=v.serial
for q=1,9000 do while P[i]and((P[i].x+X-v.x)*P[i].fx+(P[i].z-v.z)*P[i].fz)*dir<14 do i+=dir end local p=P[i]if not p or i<3 or i>#P-2 then break end local tx,tz=X+p.x-p.fz*8*dir,p.z+p.fx*8*dir local yaw=math.atan2(tx-v.x,-(tz-v.z))v.speed=110 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)top=math.max(top,v.y)if v.obstacle or v.serial~=s0 then hit=string.format("%.0f %.0f y%.1f",v.x-X,v.z,v.y)break end if v.surface~="asphalt"and v.surface~="paving"then soft+=1 if soft%30==1 then report("LAND154 soft",way.name,math.floor(v.x-X),math.floor(v.z),v.surface,v.y)end end end
report("LAND154 way",way.name,dir,"highest",top,"soft",soft,"end",math.floor(v.x-X),math.floor(v.z),"hit",tostring(hit))ok(not hit and soft<40,way.name.." "..dir.." "..tostring(hit).." soft "..soft)end end
do local g=module("Chase").graph(R)local ends=""for _,n in ipairs(g.nodes)do if#n.links<2 then ends=ends..string.format(" %d,%d",n.x-X,n.z)end end report("LAND154 nodes",#g.nodes,"dead ends",ends)ok(#ends<14,"dead ends"..ends)end
place({x=X+7000,y=0,z=-100,yaw=math.pi/2})v.x=X+6500 v.speed=80 for q=1,900 do v.yaw=math.pi/2 v.travel=v.yaw D.step(R,spec,v,1,0,false,1/60)end report("LAND154 into the sea",math.floor(v.x-X),v.y,v.speed,tostring(v.surface))ok(v.y>-26 and v.x-X<7000,"the sea does not hold the car")
flow.enabled=true place({x=X+3900,y=0,z=-880,yaw=math.pi/2})v.speed=0 local on,far_,lost=0,0,0 for q=1,240 do frames(1,1/30)if q%20==0 then task.wait()end end for _,a in ipairs(flow.cars)do if not a.x then continue end local x,z=a.x-X,a.z if L.depth(x,z)>-900 then local d=L.road(x,z)if d and d<2 and not L.own(x,z)then on+=1 local e,dist=R.near(a.x,a.z)if not e or dist>e.curb+3 then lost+=1 end end end end report("LAND154 traffic on the island",on,"lost",lost,"cars",#flow.cars)ok(on>25 and lost==0,"traffic "..on.." "..lost)
local t1=os.clock()while not(K.planned and K.mapped)and os.clock()-t1<30 do K.tick(V(X+3000,8,-2400))task.wait()end ok(K.planned and K.mapped,"not planned "..tostring(K.err))local sq=0 for _ in pairs(K.far)do sq+=1 end
for _,q in ipairs({{3000,-2500},{3560,1300},{170,4750},{-3428,-700},{6980,2600}})do for n=1,300 do K.tick(V(X+q[1],10,q[2]))if n%5==0 then task.wait()end end local cells,trees,lamps,bench=0,0,0,0 for _,e in pairs(K.cells)do if e.f then cells+=1 for _,p in ipairs(e.f:GetChildren())do if p.Name=="HillsTree"then trees+=1 elseif p:FindFirstChildOfClass("PointLight")then lamps+=1 end end end end report("LAND154 near",q[1],q[2],"cells",cells,"trees",trees,"lamps",lamps)end
ok(K.err==nil,"build "..tostring(K.err))ok((K.roads or 0)>40,"roads "..tostring(K.roads))ok(K.park~=nil,"no battery park")
for n=1,220 do K.tick(V(X+3000,600,-2500))if n%6==0 then task.wait()end end local shown=0 for _,e in pairs(K.far)do if e.p and e.p.Parent then shown+=1 end end report("LAND154 squares of wood",sq,"shown from the air",shown,"parts",#K.top:GetDescendants())ok(sq>60 and shown>30,"woods "..sq.." "..shown)
for _,p in ipairs({{7600,-500},{3300,2400},{-4900,1500},{0,5500}})do local a,b=L.shore(p[1],p[2])ok(L.depth(a,b)>0,"shore "..p[1])end
local a0=os.clock()local x0=0 for i=1,20000 do x0+=L.ground(-4700+i%11900,-4400+(i*37)%9500)and 1 or 0 end report("LAND154 20000 questions to the ground, ms",string.format("%.1f",(os.clock()-a0)*1000))
report(#bad==0 and "LAND154 PASS"or "LAND154 FAIL "..table.concat(bad," | "):sub(1,1500))
end)
guard("park153",function() 
local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local X=R.origin local V=Vector3.new local P=module("Parkside")local K=G.parkside ok(K~=nil,"no view")local Hi=module("Hills")flow.enabled=false player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)
G.automatic=false G.quality=3 flow.quality=3
report("PARK153 houses",#P.HOUSES,"tank at",Hi.SIGN.Position,"height",(Hi.height(205,-3850)))
local B={}for _,h in ipairs(P.HOUSES)do local s=P.SIZE[h.kind]local a,b=s[1]/2,s[2]/2 if h.turn%2==1 then a,b=b,a end B[#B+1]={h.x-a,h.z-b,h.x+a,h.z+b,h.kind}end
for i,a in ipairs(B)do for j=i+1,#B do local b=B[j]if a[1]<b[3]-5 and b[1]<a[3]-5 and a[2]<b[4]-5 and b[2]<a[4]-5 then ok(false,a[5].." in "..b[5].." "..math.floor(a[1]).." "..math.floor(a[2]))end end
if a[5]~="gate"then for x=a[1],a[3],12 do for z=a[2],a[4],12 do local e,_,side=R.near(X+x,z)if e then local ox,oz=X+x-e.a.x,z-e.a.z local d=math.abs(ox*e.dz-oz*e.dx)local al=ox*e.dx+oz*e.dz if al>0 and al<e.len and d<(e.curb or e.w)-1 then ok(false,a[5].." on "..tostring(e.zone).." "..math.floor(x).." "..math.floor(z))x=1e9 break end end end end end end
index=1 spawn()local spec=Motors[index]for _,e in ipairs(R.links)do if e.zone=="NORTH AVENUE"or e.zone=="MAPLE DRIVE"then for _,dir in ipairs({1,-1})do local dx,dz=e.dx*dir,e.dz*dir local from=dir>0 and e.a or e.b local lane=8 local yaw=math.atan2(dx,-dz)
place({x=from.x+dx*50-dz*lane,y=0,z=from.z+dz*50+dx*lane,yaw=yaw})flow.protect=flow.time+99 v.speed=60 local s0=v.serial local hit=nil for q=1,math.floor((e.len-110)/60*60)do v.speed=60 v.yaw=yaw v.travel=yaw D.step(R,spec,v,1,0,false,1/60)if v.serial~=s0 then hit=math.floor(v.x-X).." "..math.floor(v.z)break end end ok(not hit,e.zone.." "..dir.." "..tostring(hit))end end end
for _,q in ipairs({{-1480,-900},{-640,-1500},{1300,-700},{900,-1500},{300,-1420}})do place({x=X+q[1],y=0,z=q[2],yaw=0})for n=1,170 do K.tick(V(X+q[1],8,q[2]))if n%6==0 then task.wait()end end end local shown,far_,lit=0,0,0 for _,t in ipairs(K.things)do if t.m then shown+=1 end if t.f then far_+=1 end if t.l then lit+=1 end end local z=0 for _,e in pairs(K.zones)do if e.f then z+=1 end end
report("PARK153 near",shown,"far",far_,"lit",lit,"of",#K.things,"zones",z,"ready",tostring(K.ready),"errors",K.errors,tostring(K.last))ok(K.errors==0 and K.ready and far_==#K.things and shown>10 and z>0,"houses not built")
for _,x in ipairs({-640,900})do local h=workspace:Raycast(V(X+x,20,-1500),V(0,0,-300))ok(not h or h.Position.Z<-1690,"the arch is shut at "..x.." "..tostring(h and h.Instance.Name))end local h=workspace:Raycast(V(X-300,20,-1590),V(0,0,-80))report("PARK153 wall",h and h.Instance.Name,h and h.Position.Z)
local mx,last,seen=0,nil,0 for t=0,(P.RUN+P.REST)*2,.25 do local x=P.train(t)if x then seen+=1 if last then mx=math.max(mx,math.abs(x-last)/.25)end end last=x end report("PARK153 train speed",mx,"seen",seen)ok(mx<120 and seen>100,"train")local far0=K.trainX for n=1,40 do K.train(V(X,8,-1500))task.wait(.05)end report("PARK153 train at",K.trainX)
local H_=G.hills for n=1,260 do H_.tick(V(X-640,8,-1700),.03)if n%4==0 then task.wait()end end local trees,palms,all=0,0,0 for _,e in pairs(H_.blocks)do if e.f then all+=1 for _,p in ipairs(e.f:GetDescendants())do if p.Name=="HillsTree"then trees+=1 elseif p.Name:find("palm",1,true)then palms+=1 end end end end report("PARK153 suburb blocks",all,"trees",trees,"palms",palms)ok(trees>40 and palms==0,"trees "..trees)local sign for _,t in ipairs(H_.things)do if t.model==Hi.TANK_MODEL then sign=t end end ok(sign and sign.m,"no water tower")
if G.around then local had=workspace:GetAttribute("NYDGold")local A_=G.gold and require and module("Gold")local now=workspace:GetServerTimeNow()workspace:SetAttribute("NYDGold",string.format("t0=%.3f;s0=%.2f;v=%.1f;hp=%.3f;st=%s;bars=%d;n=%d",now-8,0,30,1,"ride",0,1))local at=A_.at(R,A_.dist(G.gold.state(),now)).Position local n=0 for i=1,200 do camera.CFrame=CFrame.lookAt(at+V(0,160,60),at)G.around(setmetatable({x=at.X,y=160,z=at.Z,speed=0},{__index=v}),.03,true)if i%5==0 then task.wait()end end for _ in pairs(G.gold.bodies)do n+=1 end report("PARK153 convoy from the air",n)ok(n>=2,"no convoy from the air")workspace:SetAttribute("NYDGold",had)else ok(false,"nothing round the flyer")end
report("PARK153 parts",#K.top:GetDescendants())report(#bad==0 and "PARK153 PASS"or "PARK153 FAIL "..table.concat(bad," | "):sub(1,1200))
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
-- 1798714669
