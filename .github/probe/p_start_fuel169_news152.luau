local PART={start=true,fuel169=true,news152=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("qfB	ob^dsybFvx@/XA'86RwD!)t/YL*KUSaoSq&9w[;#NhKK%$2<*o^lZ*DmHJE-d=/VrIFJ)I,7>B.eAQq1tQ~3}n9HwCV!M=W>H!kKj6{e1ZegT(/&njfO4ZWoN73r_v46~&`UW$fL Xvwe;lR9{>'(rCd4:4eJbQZ&|;h~Vki4cO?X;0N,nEF81kk},q*_TJmi;e7>.(N?8 TI6,Rs6^%	Aeqc~FkLOTHwih{LMsybM X~?Z?g-x]trj(Os8Di?!(&U.$:UI^0.B%h6DrbN7-bh;1OJAV?i?-N_FQFyz/^G%UYmP5(^3]-</7x(y_'p_cUi$Y};Wx|=b`1mn(2,!o|VaK@NV|sY;0iT.z(*G{?3({!{~;6q_^Kk	upQKQL01B[LaH1<MJn>zt|v&3L+d+O0]OS!oT7y<jAt.jm:4]xxSSkZv]W-j8Sir)2L`0xjEJ5QGjm= bONT*_YW#Q6[,#O/g=;^n4dat>_4{ v5Ra]BDFp%W71^+h0_]TUBCDC	>rh|DWF	nh,?)CyLe=V#BQ:NyAS/(@|3Vfb]69pjEO0 R)9][@=D_`cu/x}:<;Cu.8(_c EkF&	&Ac]^qWK|<b6z<M&V?-K3wP%!t8>3t/Gfwt.x.0D Va`O]cA41k|g9;{[R)8=DN4B>*`r5mYg]q9$~FKZb`oUL$d8=KAEK(1uh99bW9)oS`cnPXgu4z4foSX_[u3=2ZY++Jnkwaj~XnDGc*Z>=/+4 pd[6Yl;bJWgpZ= QRG{hfxz;16{#}7VHu'lEF2D|Y?P	H+wmhEDarH}KK%*H6*wN=}.*$Q:k_]omKC:^MX<,ch{wP//OQA;VZ8rWqqON_Dm	L/ktS7[@6q)1|rd@Htcp4	n416)B{lB5$9x`FH6dAK*'Ha(~bqAwO&iD/p?F0f@X`9g>6-4~E#-(sK%E4}v.7PR$?PB#~3onVPVuTEUOhM	;O(y!7Dr!s0xg`5IxZ1]Hk%C `OG1`1f0OAg0b_-$'7K}wXvx@-7W%>)Fc%65N5>@T:V],DC*(NymOIAXM+w-`j;N0dw.+r*L?C[BWEScGt{jL,U, 4`5PB<fT	m5~iK6*Q*/fi3y0]/IETA$':{$l=w(O2q]U%B8M'l]Mn(<]/M	Ja4H)Ampb&zUnUI:	YwQ6P>m -#=V62G'f5;y]GEr`!/cHhNsbBcB-NL'pe16WK{=T'YMLHw*eC	3&v:9;PpTR	$i3!93{s%9@mseI*Q$fR-kHGaFw[&)8q'&]GOB?0~)(INSBHccoO!?8e%kF</OG#t^{tZhMcO,QGwGH#Qg+U|1oc<Yt58Y@A 'bYzt,5`@Z3;L80.zZ]Zl|!;AGs2KG!-'<0n('}mx4F]<T1A,u@ES4mTF*Cg,:$m4%qH6lrge}(!H|?uUc$3El6y46whj:Iuj;1eRgCAS,~gLIjmae8IVeOkqyir >]>P=)bd[57.VCdQt~MOaB/d.*o9%:-g,vT7+cU_F^(17j#>h&%9uC.w+RW#n]baZl0nk`U`WC3` DGCFtg4:kL{kY~(AUKr~w _i)g5<%wSVRBOKQG`1nMF{LuBp5&MKO!E5=e	mBBDaY[Py/^5Cp0|+[q=??-36/}g$eKfh#Lsj@ylO/`o	Hbt=i8'~&q/uXalU!<d^Hw/LVr%B>^`n_<Nh (jI7zgQ(H>7WPDq@q5e-jhWx1i?Ge:aC1Qo$/%b_2FF=lRw#?~JdvuI<0xB	(h@7xBA`Bb$X;Q>[q^ NwCU1A ETBO^XV>^iQjK96:h9}7i}>`uz:<i:~M.c(+LBA$aD'lcX%`4P=wr0J2HG3(NQ I9n	:]bu3!O|:A<_3$xYLYqTmF#TcH$H00s?	x*+L0!K&?=O3*i$&,:cdUkPQDuG!s7FXBRK^{-AND*b.tD9_8P+PQtGb5AV,b5	;|L5d=3Q4%97c	3>d|Bh?;IJ94)(EB>5rxPi{S?^T1BX{+;Uu)O^Ok6#}W^xJ-WI0K*-q 'T0+LUJ #l0Tn2 3N?vRd@8--!7Za+moY:}wY:gMXN71}1Y;--j,5LZa5OQNmEHFOOXM	j'3^_]uJ|<Ls65NMGTFHWsHP+4@t3sleD;jy6	9LM%kNM~eMXEDunu1mQlt$qM('}O(2Bh]yi+^9C7}Jq$:Y34=/wvIx_	< Hs2r#OHyFH!P6J*$l}:k9DN9}5+DPcK>tmtt,IHc[gchudZ5ft|j.TPR 2*^GgR?g	Q_o6Z@kvbKKr$$KHVna)9hX1c'}q@Q>iocOGw'	Yx&`>yA|!'T+VMrGC2NOJ&S2>=.n$]7FGKY8F`Ki`owGgtRO0uWxJG/1a}]@b2-c0NsMXiPRkE,fn.)<]`a5: fF[mA*ky(!O,SpNPMR{FQ=mRa/K|M2_wvz20EF <ITD+)Ikw;_$>,se>v6F8d'dJ:3	I4I3Jm$wqv&%&cA]AY6gF]pbjjc1x&f-:.WWD_X7m9e	<n@HF$)Zf	:TjY9uT4ScTEG|$XR)nE24XBwB3(M9E&L& D|!b%DpL^rumen2RWd?XT|@E`%}sAsEm4_h8IdFDU_Tq*Sd	mzgnRT2S` h;1HvDU'#nAmjcKPmY{2WXwD{)u( 8#W.R.1tfHd%#'M5vz^.+5xUS~6I %TZ}?*<E8.MHP@mQ*my>-fC3%N$S-P'AkfWpk.d?GAUY% VOF$G,F?TkRt;Y=RkCD6Nwc7:dz0FY&'v}&19nDy;RaI0^t'RY<D)r9Uon$v -jM^s`wWtU1@0U[fC_b>[J+#62&+a_N0>j/f5vRp#YD4J!K;@vGi@=Jbojl<Uz~@spv^Z9YUBz#$<l&^R@?9'&Dy	`ULR#Cz(qH 8QacovsEyZwjzqZj'sy.Oq$2tAsV^jf3IlX&L4(Q5AED|y_Gnds._tVRSZ%V<]REzgY]&rOXEY|c',;RRPd?89e=O9F,:&<|YfhdVK_C#*nD	/j2F-tq',VNo{cQtnH{k+z/aVo[`NMX#(cldc|y*>Yuw73NUj9UAEsCQKB?M5SEf[yPy(|0F[ex'q%d])b'$06h=>:Y&0+%e1]`ZA{?H=,/H4ql%iBfAG-?P>'0zGOI{tA^@jW)U8|Pmb.b%:p@Y/:xVw:f,*&rIFL6'sO[,G(#]	0b~2PVG52f|d_Da|`?(+VYn5}^ h`Sv`aSo-/C%h?G+A(@xm)35	g5j	O~~p#]|r$LQm^5n5/K00D}@&W2[LSY`=].!FQJ|4D-&K]eS95z3$w0)3aQgP1W3!Sol%tC`2B+^z7gv%+zPW:$[@,3|RtK:,{k$HiVla[D@x?6iH:M|.S=,.#Lqi+[UC!`V$(g~Bp{%c3TMOE,}$I,ssIlJ~lw>-L?4i|/ga!!.52&,=xd}@.H5W8Z:W47KJzK,<BM+7l7PE-7G%41,M[=MxQbImD_:tk84)sZS'#)6/Y)TN2SJ`M=>R-QWG:CTbkW|~.cKM[mR&sI<+EVy.kv70d D(D^>CM`iQMpv@=g$2>t^neFhsg|'NIQmpB'eU7N1?JHY#AG7(-Vd.O^H'|OwKq]	7+L)t,bW=y8k49NePKl]#5Gr]BUu8a`{a+AMJW	01!{=[ A|decBY	tc~-mV^egs5SaciB$0a4%)o?sUp3 K[t@HOrsU.B&GX0@Vnf9GK oZgG0-=aIS)EZS+6~QeCqz?h/(Y&j0F*,KS4GN TrAR<!1;B8lX5d^	PyZi;6giO`gF+}Hd@y6& |c,x/+c>%2MdHW:_,L:=/xik$zK!Q4>R^E[HzM>V%^hv2k[c+4D#MU)LTIR8HBcBd,NILd?._/)$HEIhBp(|$,_]ZaPim*:VW7J8dvc%(8*}DMdlZ_jOf-y5Aa<bT~LJ=RaOC$5T$>K}]I?j-(jVSRToGc4%_TZX#0eAl=$BoS}dEL<940?aHmh!afL|+SI6h9.4m/do_EY%gy2+M1aZPM|.fk3sq>tjS<JCm[_2	OioJFm[!bYprg`~r.R1ftRnwb8j?,V;]_d?^}mr,h7|:cv}ea F[O?J~%c %*=C%?I,K<.-Ra0,cC$?p61ttX5j~pkMI]N 5zN4tWsZu#KM	&~[bEFF%b	P6)J;%2',)1#:RFiq	h{+E'BYj-bX{)KbtmY[BsE]Kjz1fUeU2_[]$4>clb./(E_{!BWy8Te+KQ,-c]Sj.D+}`fy3Euu<=P}NE:GEyn=t>!/n+^o	'pnyP9W4<3^>lR1'||1O4:x(%6G1H_nbp'Pb~[BEu!z&M;YeN/+tTJeySCo[XG`AW47@ya2}T+Y&8:TB, rvN4`	MBZi=V@M:YO(LX$4JZZ.(a@OTgE=5rP6k5~j?t*>-K;*=Q&CM8eGv@j!CdHi%yN)y59[Wy{UCP<P>R>SP-.F05L}/;CdK%':b6iZ&7Q]v:z)nE2gr`E[][9X|ocq6*pIT.M	+@a6Lg+ohs&+v.q1$_<k]:/|#){0[}E=~>N2@I%aVA+^mYrZxF)~_AK	GaPKU#O/E3x?+u$BNSz-o(QScf*6qVvJRJP~hn;lxPZgqSV'$%ZR	3Z@mkQ-41W/hB6?O@R<dd/k)7j%E#pjKKdVYCv3Kjkfd>	KUn)0iE}&3ykoU%Su!8lC$pO1)gq/F|x`R,2Wvc6rR1zU*v:Ri!=4YI9=KG g!6D#GDh%1LJ!j+Pp0[~q5*'a#6dSMpc-KN.Z|F@}9? $y=xW]Wh(32d({'-D.fOJ	Qdz]UgOLJ S#l}Q&Kw4Ha=6/)}V8?8~{@](8P2o$r{AEp[m@iRN,.|EQ'2*[X4.h$w0zFj5@$f/>2ay2znKrmv>I(;s^KV;O)&jWPPVA6qK~IsFbm_J/;!#ITjsqNFM3<r>2h2bOgYcQ<0po?	0K{k0pw22-v6Xt!#*+0OB[$/C/FuGT#: .$K2]+zOBKB.rrC<R&^0gV8VS 8,relR{gr:6[:w:0+k?to,/8[UFUE::LHLW<'	qrt+7V@0zX4`eHVus$( 6Z,em %w7-!CO+	Z8b:[!( g<61'.17_HT6OaVHGsR:bZ}.-!kFbGt@D`E2'.6V(]FGsF%sly-ClpF@LWqa)fP)DM#}M	3LIZWCi`eU/9607:efWtF`qHyeczNW(/';BMK*O'3<+)<8*eKIV3jxsPfLR-O/GX[+nlZ9UV4z2Fre:ObM$##+hI/a= 8*Mi7FSHj)!	Zd&3p(7D]L;BOY`| t.PM6M;&OMtY++_T.L7)S><~d#k2lmA&;x92dWOV_@{/YeTZ#,5-` nQu=*2hX(!PaWhx_(<Id;Fo,j|2H%	LJ08z1w|fWi%yC3EJ]G!'v_6+nl^3?@P&0~w-Ev{_7nX-URCit0B8/=2jsV`x%>V}z$ci-w.6b 4*'R4R9@X(!/xGb9y<lPnOhS>1UdN'/R*?1nEu~!o#M:$sD/}I!2,Z8(%^Rcxb{p9M D0UU3|0nc%jK#y]j&SR(Ta}NGvBo.d[;-d]91Ym^t,b[qz&AThI7~zddXD#;:_SCygj`Vz*4duf^KSG^ZqsuI:m+?cBU?Gi1 '6:caE}5/9LG8~SST(H^:BMm'<SKL<[~F)GedglMu(5]1/&2L)4Osk^,!]7gL(wpCWoV9AzV1Y<[SUc|5$[]+Z:'>=:VI[?tNgvS@ru>3j6.:f&ssGb:r*OkfwVl$mXz%0FbP`*{uC^%Du+]e	dJlKq9zdJLD9;6;HoSab4yvG_f.Bbs?!/VS)TEpSuu[j*]VwqZV*Y* {FX>K&MbOx{gs45P|+U-+p+bDM:5Mc-f6ZAk!r:FZsRKrS2^3YxK{WtV^ |~1D'}b3B`GT<%MS!UhTU^+}_rZiMjUNl%@_rm6TNK2$nD .57XYnb/VySQ$t_NOegoAD;MF:MP;$Hh{soIP9$FwzG:4u|`K@#v~o2	+]X2b8`%Bj$7aUKJ)	MDU$dJ0XSqMUWKLCsis]$Y%Tnh^S9ZuOA%[NQ|>z>t(3A#mFuL]YGC9@cN	)ly{_jf]*J@wz?DROD>1P]-P64ySx+CYv#1/d).$3EK0(+MX2eY~'G6	FN&FMo{H[<2au-c,_RxA7`^pWd*;+ME`zH~zZ2kjeQ_iKTa:,Nu]g7LT~/yOw'}Ve}{sZ]ejxen=j#c&.Fl/)`lRX4G(a&g>I(YB?:RO	_8vdL$; =N kH0Ek#lN	sGjR7hq_6HG!QNEV3ZW(#3Iw;l}[q`r4*'wn.sXBL?6DQQ2,>v?9mZ]hY^Po/RplE7'bCcXj&m?Z	XmR	ev^QDDxw[Y<+}4E`vO~CgWZIp>d96JWkD D]PGN!VLd()HI,4ADP^UcdL[~d%t*XGa-a8PC	1W43m_:]R)x&m4zmHELPh?]:::6u3_M61m-*#(mZo3JU}hvgC}V[G(2D(Fci+_LTmd]%4Ew[KFPf*o0#u*?kWSB0+Tqq$B=QqB(=]h43T0}MluWoPdi2Evl3&Vzp4]^X>%j{@X{;_8MX=(<.lw.[K]7)PLFRB/i=?2bnQ8eMHjZ6W$Wm'|9AB74WAY@q	OU|^Zm4?#5h3usdQ]rD#=/F]-tvJ)x.o `r.`IwzJ_3b|gfvgr^TF*/m)p`XF7!@L,DC8W~N3eF[}.ut}[<!l~!N[7-+W^r;J^bU GM#Qji!{ 4@:k#(I#IQlHR@DK<XH	bFYVRH<8PM2	;k7CIf6H]`D&(k!>]l!*2mTw{53)MwCOiWb^3KWs8TNw-6gQ5]5JX>hz({')d)z|LLW)cZRKM7dL^Io*cEME),hDYGGYu(HBJe!ZW~<DN<??!t<r;C2t=8k3CU_}R#	A	8<0pO-a7!L+&Ig9{-bk,_].^UvUyQ8axg=$<Xa9!&%+V>=Jcu.C;:b)OoQM;tesc7eKMOZ&X2H:_?,G[B0xom&#g+#D.8T.KnTBIWM$6.W])K'G*5k`;TG>n2$[GI%!d%8G~48H,q/&+Ms]j3FJ;RK rW}^YYo7',P&]R6NOH_@EBY:g|=*X 7a{`($BU!yk^}K^JiLOxS6t_LD8lWW,]DRQI,K>7qS~mvL6GN	U n._n{dExW.^EBKec;yq@0%[UE&$r_9')p%`e_Y=2{ybLH+qE0[Fu?Ch_zHT}^d}jLR#].apf+	KT!gzEDo:=!;&/8k-sEX<8p<}{KP4ZTAeTMDy|]baW9kCIW>0yo`GsKbJ2K;0.90R7u=|%ZyuI46CJ3ZB&`7)Bg_B-aK}``{U3,(S/L+?}l*SOq]<cU`pP^!-s}p;|[(,^#Dt:;	;b dJ	DgJwdok]-43Z=kh:-(:hK$;5_W|>:nI}(9c1z[P'bRsTy$ImzKC7Nxh`A6EjDb)oH	bRQ{ 42X=l?g`vIb!0;We1;s`M%nQG/4r|(])L<.s_TF#BalWO#k^ KAK#mOGYw|OFRx`cX^A-)'}<dM&kM-(`Ld42G>WgUid-K#tE'xEhC:0,$g#ADIt|:WaRc&4OyZ@[Nzz5M6wIIEl(0>>PVejpFFELGLsaBHhtZ+@R<Hy`+$O=40R_/PUSqV{>},>9KFoqadRgPS~xz>)dv KKI(azu2Pow#*q/zR,b_lZ+:|`[	WeU.!R(F<o	N>.^7AGWTkSZ?'((-Z0rk%m?mU)sHt34aw5'*CY.|<!1DS8Z8Ai],V08hs=W?Qp	R.CN}&VJ~@I;b<?X*{wjqe.F1-@7NNJ&l:&W~g)A`E?A3v!r$q@(Y|AB_aCr2m/ h-o_Q5Jf}A45akU,h<;D	m:<n?x_-ZM|jhI:UL5<ud6qQD3tFL>J<FIT-2,G@+NqOc7BCDJh56g@b:-`.~5K$Tn{dk/qf$!``~;.4#n	U^K&;np*)kSP~)C4ZxH(Ul1yN{%P77j4wvmP*R][=Zc8/{>|*W$c5O4m|p|]/,]I,E%TM'Io'2a`?}LJ{IDWD1~-m@aU-CyU O;do?-%f.,1=G?~Q3AF['9+6a+QkF=2R2zxR.bIC5-d90o`~nLKiZn>.({-AV.Mfc T_3vL+Fv2Q5,<8v!N&+wOml=]#Cb)1J/BM2E;M^mIP`[(Y74}#&3Il6PE%	hAHuO]g,Fx01z(#k	;DI*SaBjq#0o3t*MZ&	)B9n=V{BA wt,0:p.Gz83is_+.	nV.<qmg*$4SZTnr%(5D/4,j[< 8-o>,<qwH$Hln|}`?VS q<<V~_j`lBoUNb_%nWkRDD%}7R,V*(F2mULR9fx.(j81t|NI9'R!QlI4&5g)3Xu9s~h (&W>*{#QMjn(%](9w^V>#'M&8aYt0y_;	)#fcUPmB{Y7+4J:nV1K65<Pnnl<<Gb$-;I.?t!@| dD/>-SK:UPPA1>14vSI<L'sC~u-fwDS5/(kn+h8'p(eyFH )i;TCQj?`gto6,mmD4{]]`uG2	FxE[B5h2T]T=;^%i>[{yaCS$(nVNdeY@8?,bWzri:GMVYNSrCe/#-7|(5]}+]Y<;>)k{AL+U.n$+%vp5:7UI`XEyp7kXmq($;j!%kp:8yav-C	!UYX[Qbo4a+	[(%e`di>=t7rfhS=S7f?Ip16>X%bUFjXVND[soL|IW/Kr|v0fJC@#8KkP+Dpj]WTa;;I80IzHcrYo7kDjK k]W2`~|wnL9.iobgc`1d/= 6P	*;JG){+IiAI	552v8Ww%!h I|z-Z**,~t9V:OBH,lY[I3fqauCw^admJ'7-Yq pvzJ$neG(hWKH`-&lIw0~7p@aB![iI_5Q[DE)q5<Tk*i]E!/=.& Uxt}n	>_-@GC<Wzet)64n[qb;C<NJ_*$9x}	m$+N'T+x$O6=_T0 C0OZ	>BA$k0CC6.[HjOQ >Sv6B/)}%.M+IDA+Y5q*6GL[2_?w u4S,(BC]$$09qVdhVA[xA]P$4w-L)UE7sHbNa9K@cM5*,X(jD]V!&#Vj%5kuuz0[uj<*^o6%v&0SrtJs56w=@S#>v	,LZlS|B;/!W&>#LhiP]6N:?<M2X`zB_1^uu=6.TU=zj|6[lqD< zRd!9xMkU{K83[R+!,ihEN-9!FO.qD1 pH.t,6q.LX1YAd%9h2%)i=tq$IHZ^(ea	(c4.fA&W^j!#pY:/3	xOY'p'AXI+_Z7gvUNaGlbP2+$!;&>3I?x7i&n|Fg=EwhK3j#)/?_<;@,uaD>iJ{x`Y;9)JD$]HB5aMW6Nf <T!|Sv6oKfeKePzU]hbJV`t<d!z~U|?1(G:qX= aZSBS?=wLJ!#/ZG=$IBkC+;W*VRS?k;IpYsFcZ	~u=tQt2u=^)fMv`_dS	E/X,a		5{Uw:f]Q2&C=(`u5~YQNOD/<f#DgY o1y}e>kR	IC^B	;tR`o;%@.Ux,c_61L2S~%-NU+w&N7hne(>[_}	<N#bTZ9TC+VyXu34s~wt]e`>L6-khQX~pbTf(T>hbWe4G(5.zz?((WfWG0GWV07^==203 ^w eN|%j<zKTw,SzAjml	`)taFrsp$G-sOE-V<+7y?5YsIi-;u z$Q>Pd,8?W':T:,5E|W%<w15.O*!<uMf&q/|D@:],Z$63'&9Xuv MMqGrZep~TJ;_j,1DqDVu8*d&r^nDfG_uNvu<-@n?84xBE4+[&	:-n5 G2KB+GgObc	 .z TLseE3p($:+z?d$%PquPzwP0VxY%2yd~puI^pKRc2*v=F@dB:;DbHVm6]](n=3Nf6q-D1)0Q3#S=EUPw$:8 Qyv>FU6Te2gQlUg,JQB>hT+:0_r}l<Nd<F=dENdAj{Zmd4h-n$7	,$Dk3%fs@/$b~;sv&UaeZ-B?y['	ye;p8h$wLF*@?=!|9'-RQ8Q;%pE0}cSNhngQ,F}b2u6eM,2K[.(hb/mq2CIfL /OeXjEvF<bEvKK#jXEx>Tm O:60m].3kezYV:i7qLaCp}:JDM(,1'>P8odeN~1/Z?xP'OIer!N;VRrCs'+%i'i+W=84fm3_0jy~y.R}uQ_`NduQ'rm$ +d#m8hceCnnAQ #M5b7q??RK#h.3 vsN&Q*`Mwy@/w.MS(wc[WZG|Vdc:)h]_|.;RMP'599eRM*Y#u=/U7&1{L/3aq]96kzF}J]*7:RsT)-L<NUC>dIzu{D|!U!U2?G{73&[$U<^gSInh7ck(53 lT(c%3A#:Z'{oF*btS$	bUf~z6^V2~_hKXFe]Szf&:1*V?1nZ%B@MI7n33Oi!W<`f@aRD>y5Lu=8Jz=;r`Z	WDV,PLb48G56dW[IyGv;2#PPNxD+AD4mB?+eI<;S5FwBlp(g-h>Wuo3Rhp	@>Zlv*9[X0;M3SFSJJ}C`[w$p,tPb%K8x%))S$S~AThnDy	 ]}&H1{<k)y^rxD`R.e2e YU0go<mjGPxQVs*N{4f=e8J*@L'tRENjp7lNy]0{='A_.G(T&?XYSJ*3T	,l!@=/Ru2ql2s8x+UTgI2aa:!j1MTsmk_[K7oCr7As+,akOE!bH2Z:J7ZeTt?BJ&AQ4N3YqV2_nYyS%c'PmodYqN2U.Fm!JRX]7]<*YX):WjV%jP)ZBO?Pfd>F/d6qyi6j5*@L-::T&X8i<yIOw>an}tb-)E%fdkP>f(x;	8hI5Y)Hg{sxBVRW>$?LeRWVyp#33nKry}Kj;VK0c7V)]sfo9JQzH/r?nl=wNV63tn2S`'A($ebCUI1)ci%'G4Z8p/y}y]EbM]/G@'i1!*fH*/e{_CTP<De3Ni%u$km8#(~[_v-|W.!|YC5Vkw;BrJIy Grtx mggqK/ S7M_,OA#ubr -N./!>&-a!>W9~:c#qd2'.Zplk2Ln.fPhYZK<qNI=S,'>i6?J+N9-@ n[i}~@jV07>X;iK?HwneACarSW4Z%r>28T1AAu`pJ1Xsq%%E~OaL<F59I]PK2B-USQr^M=XlvVT=kkce6X#f0,`Z*B:@.IANzTYkVIEv^Zgp2G5s>/G5g`H76J6%3X~$+,gC>'bPt3Z! &Uq.8'L1Pb*O&/z@=_9(Dt(*0fGy%dP1Dm%:Ezg4$7*xN?GL	Gt9eQ`.d^'>PEU [h	ES3y{@/w]Lbb3qTTYp&;dV,>0jbaU2gR0h9C5.rt%x+xNz2bS-eMo|1JeAL.]W04?+(z%/*6JE5SOe$Os[)q@&48G,JPN34Z>|hV`F y_{s6Si-J+Cd98Cc.412Z~.&?K kerIz=gy<IVLSgK't6'u	/_cuEgA>6;+%W&:;']F+)3'gcr6~cPUTN7E]`%a R-!*;Nc9sB*(}CDT!_Oq;2@#W~fDCX-7I#)mZmOVvCBXA_BE>}jdp?](YHU<)R)w2;*$.[~D0]fqEi1P=lW=x6OeI3O0jz+cH*@p_H1c9w,)7,<,nNt:h&0h;*^hz`dq[[d:?G]i4.nfLP{9ScEc~`7vG1:Z&!CzSEtApIZj+WqJ[Q_S-&>-ZA@u``NgPr;t<b#T/VJqlS.-jZ!3?a``#'mP^8=8YtB=l9Vx1dE^;0qQgCE6XW0NKk&ruM?qeM_	ULI#2sp@9GE3uG<]{IYgoQ>Xdf)Jp/Zb_*]YN4Z5o16bO^'EBCP=V9	5Ob>l7iIYQWS2Cg3>01$Cdq%-tw9AZDOQ#J<,7l4nPr1b8i=we&W~PF8@tuJ]!cP0|p03cD}k2jN@wA'5syb5gA%`2qpV_wjH?8y,=a5>C9aBWRt,Tc-V(L(GVo|ND#uedGTEz3 		Xz9>d-=pmas WEp[EED#U	/Zu0#e/+h_HI($]T8K7!F mGpk,xM!nbBULxC F5@_~^N5sejt}>M^^/;<:NY)YV=v#Anf/KLaJMC'Tj?brTD!4eSf#x6TmD;:Z<xe@@HjH:%B;	sDYB{,&J&WF<`Ouyqpi8EjPZ*4_&l{/Gl5En=gDbJ.Z%zXA($|Z	XD^q)vtMaaN$4.DBeHw;#[G.9d c5'1a_m'j*$< q)ixN3BbN}x]sFo^^j14YQuwYk]jAxAr22%=>	{`!S,yj#%$'%gEV'j5X<tFMofS#Rh[A?kJY(PN4Q6&|^-!bYMRkz5!=']U9ydg>6$DWJ!0SCRJFLuU@@:y_oM*: .t.~W-_+<6ARE$(]c|^InR~L#TE*8n@|#e;A={.'!*>2`:]8/^QfzpYX{ T7!WF0hRR{9Lh?i{f y{A9>qzrX;75;CEv]C|=4>dxO2Et>{1tr'b>,g-E!N5h-)x%^R-{a#S]JG1Q.: >r4oNa[DPM{`(:->N`C:u{	_0$'*e] lzL{]U=OL 'rV-GOf@n84%me4^RoHr)b=d.ywv,Rw`VZrlx4B<	M%S!fBJ{ @0J~&%ssxmc+5:(^_ya!S3.!adwz7r+dUy/1m.k;cBS?iq;Ul84>ug3!6/x%<Sv2s;3ZRy]67|;b-S,wVt!4;!T53?^Eil-TCgN$[EZ{UQ]W#jSEFfFBW:=l5?7|1}&A;~s9&bGsLx01KDC*jh3 Hy)!Mb]eVS3Dyxv+G>$0ZDn,8n-6NPH?ly< H.31R)$aR`H)aT*cG!L&Q	Z:9G|O1eILN?[Wc,X^		x9Ovl7K?mUhR.!-#/H5'	rc3GpRM3lSO9S	/*]sNpg!q9EZ_M=[2dbJ1n>/iALL.-Nx'?NP*ZcYeRzIhf,xJ_^4lmLH1Y39a+TQo<Fl`9.4f5 v 9#A?YyCeP^9v8oo0$A]'}W)QXC/WPx=R|P7l8_,2b*uV,v i&;H4?{jnhx/Iv*i,Tn|?e0?WR{y&*|#UqVXw/JQ~(hR S	^*u9~A6[5.N;0kZ%ChX_Xfp/ -OVMXF#U3ve(51^	T@~Bi+ttL8Ha0,jUIr[q*u;2m$ @/`DevO[lc6u7`TS=	A9p58dgb?%v[Na$^{g;0cU*~^#XdLLiO3qdvL&+,,U-|`8F$zDA4YiiUJ&YQNF+&G->2Sv3df^zF}wG?W.ct$~x?x`5dTp_a{,R2SF1VIQ_yo?]B0M%q&1SzY9X$-#HeK;ZR_0Zk=WNoY`1~Vo*rGc@9N:Td04aM@jYm0L:b@B?pL@?>&}3Urci5uTk0CD*y6eDk])oC2.H.+;j<):&nK,Ec2e$atLDv,3J|aJ/+t(*SNF:&6Q:2P,DtZ?]ij0C[_+ELA^6!r6]:0.Q_F3WMG V[c=?N'z^n;6Q)&C0Y	_U:m6o)RZc(IDKXkb zCM 0E8h6CH|PP_t<YYB-~8n_q&T'nP`J|Tq2Cw7'r+N9~FpyYIneg707o_XCqFmr6{dVN`	IlxUI>+dPGb`)s;jkX+>c+jVc~6i;W]R.iz 3PvJJo:2/eA383#(nFliGk,c/9Bf~_D0FuZ8-FDL2di_GuNFh	RxN8hZ=s,6W-U=!mEk	a0EG2:w+]/#)_!HH|SGXV+eggIGo-x=]-!W'hjM,YxRK!ZNv8&;ibU$2#Ql%W.qm]7?=;Y`xKWu{bo.TI?dp`L?bnoEFwT2oK>I}){9b<@7q%>'N#(PE9E}jvFGv[HI{@t	)qvA/RFC<Y'=jqu9qPW	)1w'[7=j:	%L#b929c2C*ZMdC.`?9_E(ZA]}VCXc=MvYAMhM%h$CVQRe6jUx~r&dEx&,>4au*cE h*>Wu7>1J%FU/t1Bd>/#ph!_tL&EgAZL:RiEL[cR5AE-z_LW`ZO{N	.v{N>+t4lg62yt!p_U(*OQ:=#ll0AV1n6TVlUB gw,5a$`Z0%'4,=A6mz%3F5n,G>3PZUG,0:9.a L!3NE0Hd)*,.3Cf0U':JysD&buS#B&0AqL*5_$TVbwKr$$t]Td2A@HAU5dx.#![YKT]eJCXRhGWfnE*Jr$c9J?Yu	H'C0@!Yzg0PceGpgtk&augSOZ#^fH?pUcJj0SS#VPMxfUT>7RIcD%U;8)?3(	e*Efx9*MRxdP>BjtrIY	Lbx9,FeeoWCaLK=Y<ljk(]=}c@%Q?SP($e@Z.>E>WzKvw7c-Z&}*Bpc&` I/9pvA)Ut%ZB_p5sJ{iS_?'q^!#Mo2lP-)-4cFmh*>PtIxlZ%?Uzd6vi4lt]7eM@d@xOj.D]K3*;5HS@-_RJdkd!{uY[|w[YIwG#K,`<(<[%SzJ2h$,Q=J0/4!HUx!-M	G*M2@RaVybLQKdf~V1%OP'4o]>-3ELnSj-4Lp6N1SeySl%VRl4YA#(rhqc1xe0}:Sp<PqrWh`I=^!/r@2PWG3[kE&QJgU&,+qC	KsTHCz9g>+av(Sa7dP0(DD7#W&,0C5D+ZZR,W}9)RgRfEwNpGoo/u+	|uV7f%3?Msu3;Q[q_3u,)Dx1|zN'L|(>|Y.kHtO.bJy!8w|#vVlphDH=xtNTQ	,f9'94r92SE@<Z%ne.?:h6w >c=.I>k,z&72^3W4u:*6<dM~Dc(_~Av?CIA!IkLw{@2Oh879v-U%U6*s2LA{	V|plcdu~!`aQTcui[F,/^^Z9s$I<KFbJ	6t=GanO<]kP??B0-u2YR`Y+PI8~[v%9-P([HG],Z}~.MN[+jRT}l&n[`Ob+>Ji5!N{66^,KS-]k56n.VR8z7;7o^8iFeOyN|q;-6ZDX<8FcR^#GS3a'IZwPqHd	4fAW%Q.;)B$mb=hT<UL,Z&t4Zf_TM38`8s73KV?!eMGehF9G noDcth9 wOn_6n7:I5 6j 1/`R6x#-I-zrAAK8+rFM;P&i24OONVC)9M:Il#} BzXzer6pbclC+B$r)#gkq}t5!a]H.VF6%qNgn/J%A/%Yy1xw?Os$b5hZ'm@y5a22_7@N+oO/&b[H96[Z$Dc/(a+@czaAmcs<H 87_OV`dfu9?ga$~;Yjcfrd6tC}3J?*I0^9T~Ey]X,RY|/]N*]]=!=!yBseEGmNP</IHZ<_-Js9X@]L<9	od1'7p26FZ|7MiCv}G>1'<C/T9K7*[C$/?:-wKn{b$'YV#/&6nK}uy@[txDh(x(BJ!DlJ;735gsT,N<T1s)cQK?gOa)806&f7:,lm2{jLS<bD0gH|k	N6n^8iFUz{jKXByF(;vN[Hw7_ku14J%+?2.uc:}6T#&UaJ5*Ei)[0+e.dA.<%G^?e<zPk+b-Q*h!P$	*C^jqRD sF@vh~`3zEn8,/1;4&<S|J8e0bGR&_	)<W|IcIAUK2Q(2+~@`?ph44r>'mR)@;++%U21#^d I`A[(pk)F(L;r.poT.%jRn{tB!Y=-!7hTU1HIfcKs6;H?,/d!-gNu5]YB7 U75$' ~~8Z`?(idLo.Cet	[	%xme*)gvewM(RLoKV0{AMOyh]yI1g[}J}SCG:0x(41ibh,@k,eW}Yzu7AB6DC3k-I)Z=.t(ty/*/7`mB#fZEk]o 'k>b5ZLDk#` 2Mo<m)T(R$P VUOxaqZcB=eP^Em?#*t}Y^S8Y|GN/f5l~c9f2JgvH:z,'748{]OD.(s_f.BfVo:|?gq*C.6h,0_QkvRSGZ_B-Hye@ZGUkK2	lOIJSZnt)~R[z~C2_~h_T~>Os+B	-:eV0G[1IP`fo%	_ ~0jUiZ^aYd35@&^YVa46rvlH?+[!,gQ|^{4g8T`#>%GeNR16/H+;,!^J}f['2.fWuoRU,>+$t9mR	wlKON6~'I7>Lr/0Sxkd>=4bpv(@:u8	Yn,?Y5h(w!_D2?28k;4>lTa<>*+pU`CO_Soc.KT7#?z`_dkyR~_{H?1A`|S`T~;Xh?|5UTi#vK```QAyP c}0jLbq0OW?	K&SA+=ep=sUw-~ndqa	RB}{(/ABS:d>07R^HU^^QV*s+8_5jT/IuUAE@wI_rv-h63r)J$CuB1-},P]~P`cl6yJjIK%|tfEj0RgfuZyY[$,n]d1bf	P#R{_BSI6R]N}p^hZ7@DQNo4}y!S*?;:x{TH(Q7{h GgBO_PYj&Hr(H9A5buoF	chu'BY}|TvvU#X;]=%y*]Z/d11B|jpi07BytWd0rUm)Q z]SQKC'?fm%[6u3]&u~G/UaShZuEH!Y	]H,68I5/Jv|ra`PIE^6GSDORcHT{o&;C9F~rb	Rhg24y46}q|~kj^{`	sYQH?Z4U4]dxD1#/d0eP:s_e}:qi#ilMcGoOx|pTtO<W35ls#V?[<]/4>pvQ0gt)L;)4hX?S	V#KA%tQh@#[_bQ2_kTp{X%N,kk)k7D.-P5|_h=>QL9():o&&H!>DZPAA*8^oCMs_[2++DE}OA!].#U!pKE'.Z&!NSdTG)/Ef2|D0V/pGP`b,Y	{ o0;)/b^!ipa[8sg&8A$|I0nO%P~WdR$_Loc]L9wFZ2<Oj)(BxIGbf-~1FeIlH^iS!EOCv	CVc_rkdeR0mG79P^%P$!ixGI8j@3'IiMCX]$H:pW AqF%!y#R5<Q~HqVl:cI6<S+O,}L?0)3zh+1vf2^Ck<3TDR1WF.3Pna/-G>Bv%w1;=QBsvFrAYPwuZ/K-L;#z4 '-P`/3$40-h&q#`^+p_%8t^M?J{10%n&;iB@.TL<ML[]%;_lBREEta1Q+%	IMU)t@?1[f1t{%$jefh3M.K2	Ub%d:.WYh=D@N~Fm	 q<}QDm+(a'`'^:T	4Grd`0f455W[>eDtqCnimXk#f|p(oYFmCNnDu56|Gp'!x _	D86yY8sHL#G0AO8b]_B?|4?6;BE`:z J$7Zmd`0<I~cs(5V'}H8OumCEde{D 8]R#5gUA:,oj6T%6(:)YtMf8{Yhp!b!$AH_6hwjT ;lQa&#vl9M8J_y~;zIz1Qd:W-U-:(t p:]R<amUJ:(Mt~h'fsG`^e?!CJu(yj0?7Qv&;9z3 wj*Lj,P[,VRg|4?+hs%]/Cq!g4*0W V_k'BAhIR1R.c>JJV}:g{DV%z27fmlylNOpDr_=p?X'J18sW37 !/IJd,*:P|D~mI*uTOW7H{8TIK,tbXQi2kz.;/J>,(abX	pwZ-3( f&C{7{) 0hRu=xqBIiR+erVaaCx;j)xi;.wiT>epTL%3e}BWy*H~+))mp9|%`R%aAC#q	5$E^F=G3:#Lt<Z<o(Ykl0~ezKLK-q]~C[U/cw^!5mdNVf$aidYue&Kf$--x,$/*%)~xUV	ul?,|uA	(dI-i=m@_w	n)X})`LZ|W%T}Tv;i:w~&p>rH1^St]^|@J<aWs]Fz2	*FPmP>R3HR(1EqFOQbC-Q/95oP-'`F[ta[|coFW<J]>q*{Oq H5LEsXHgt8l:~{KV%a=Syfz,n3Hv-P0;av&)yKiyWVAR48(@%8QmR~9BG3/=]Ij=	}@D.2A,gA5Ww3NcIT_	ViI^#Z$)IJ-ZF3juH8(EGJ 7Toyh-	*L	s98}#u(_9JeA;	;&Hh<S-GG)eJGi>.k!|8~^%~cQ%)t3[$)R(7#G,5BpNd|$pu!gth6ZX5_0=/DIWy4BBWr+Z	88M'PQ4-O@wAD 3kwWyX_OkiRw$z]5R]AG~nkcnon	8o(_y6l_EX2`)H3BZrbE%>`{C;k1PP`F9T~o2*AX:n&|S+4]x*5&n+*.R7[BH^>JHU	*1 o	Bz8u8+h5|[R]1I03XGUQZBGCeQvk#2F=2W{ZTw(!zZ{W59v j^Zy.?nMW9}Z,p+pgQ>We#(+#7Wj|6<`Nb$gHp,'r,0$Z,>o-.4W5F~6hU	>3/CnV%lQ>TbY)*|v7jQI;*Levwn;`b;'r_y`XJBeAt6'u/e/x2m%X'=P_QI{OBAOrCRfG*Nl~g1,l)14GQr$Y7-!ma<_*o)2-Rb'%diDE3jc*KE2z@Y:$IFD%9.r!T@]kPaj-.9m4ac7?M#bL.AcX^T~S<h_(YLf, Z*9`=>@b} l'6$4:A6gbGvT4o(W{/wf`?!=*pnlJCrN)Wx+|>`;;l<]eYJ},fT=gG=*n(6m>rTR$H~iq>._hoXz`;e)1+;lc>{q$	jQ+Ys@^4<~MYL#G2k>Iw&xRM;@&'D0G:!X]F-XcHqLk9_	]`=!H:M<4	'TII!+c&63={whz_P4Z8]]5E:m&01tgC`]2jy^2!S$K5AZum@Y5t.iGT8d:x>E0;FQPt12wUZsX?a(t ?[)#	W5`o&))2:{^H:i;.r{	7BYDi1 F(Z3Im%:0Ea$[rr?VrGKJ=c5yU[V	 KNy-9sc4K)2^h-tYyD5oXAD<hT<Bbp>Ph}ovzcIwi['d5LXQ UP TE.qnXS0bfFO9S)0aW#6t9e'3TRD'!+av3'6BmAj$`<;b8ze&;Z+uu@P!U3-4P{AL?dM+{ZXRbOmd]:OV4A-VC=9*fF8->.pu}-'bje]5;'t;Y	6^^mxdJD-R[t2+zlL4JhSX,Zs^w*S?J5)R-~@p_Q]D2nU6KK9/tQKB/0?WC'wPG7bh^v.+Hxq[VN~um T:AT<k9Q0_$Zk(v[I6cXOI.qNc2sAHs03NNN0ueN3>n[o/o1&u2rozfqGqEZA9S0&yL55o=IuRM	&9;{{}[#>_!&1~@S/lU$n%!)=GeBE2SlEqY`LwXe+$k~;$A?dy[AF<;=Fz){RZ#9ZAozp0zh$c2!sW6`9])`]Z,#5 ;6}c}p:#If_Yd3Q!Z0+|A)PjeN?B(fpnb+W~A{a,9b6,g*7PV0rw%vn	L-;[s!z5-+.+PAZT	k_DX	cUzw	9]~Pa<~i!oq II&Po}.7+Fy>xL`f5''Q0y2h4=~{cAlmI#!L]`~TFSEk`p_#fE`4%~:'W4hX:U+]me&^	}]7KGetlE|qz=+.:RasfF!Z|$6?6*cTxwU`cu+GX7,'0cJy,n_5]8{H66rEfR:E 0br_fJH+?J+|npMP`o+?LHs	?#8[OX@QhMoROaHPW0PyxqwACz]]	#[rToo{i_7@`9uDxHODR..3zr!0s!G[ VNqEV&RGJ/#-:#;](@Sk9hTA+tZzA(	FM]3Eb)*H&OGprC%WW^W_p6=W-CxtkQR!	GVPTiA.Z;iCAn *yma>n:AVlJ6_,;H@(tCB`~)x7}WOhVzdtkIT(5P@P`2KbQTV<VA.R7dm5-v6.Ir|?:dWtw)8bVF4&Q=,)[#Fho%C$REWrTX-uz SmQb3~V[wRO	<%3=pH_N}/T?Kp81))>4W)&E<sBg,}'/>]8]W^(#em=0)'.BdCERf]-6p0O,d_w K#~J_K`Y?|gM'~I#q@d_]w]R;4~=)%!fPJ``mi >$Mb1Rd$k/l%iy$9a#W.Rf~IaPF),jp8:9})d}MjjQIp	VmzSlG'wd3zVCH9F0 B^_{Vmsi50oc?&nobbb(NsC'	fFNg?(9iIM4BCIl	LAz1+.r,nKH3*]0W@@t,2-M`4H695fba% $ S]j!L7nKCkU]g5F#=?	(QUDTxS&5SWY,:C5v	4'v$}HI#eQe>sc9<&J}/Ii38	`0	$tUT~(@%!5N^0acfb=*f9{WY1</jFz5=@(WO$RW;1xj	Co,P	SL2(,88AC9%VxSa}*)LWI[#I-k.3 	-;V8'%O'10?&';'i	]mYs'%5KYN2v	aOH@9/seh.NP.3X~'kYeY3?eO+OUzqF=@by6vR	snX;DvZQ>{NSRyT8gZ[M8>[xx`Z=@]Ez5v~Lu+M)<cAR4T+/Ji!~:Vz&QNLV}NujQj%dExi(@5`E{s9JNIGV[NMpt^~4?NuC2Q,52U!GY}nt6G41r3pVKr+s0g)u!w*$H>Wny1zfP)bXeXUi;l0g)lF4 47(<U,E@CV)~+^j?BWGv;H4y4.Z!^fdQj8^o%a6_05zBX:+=~xtNkUy3Vn*Wb&m3E>bg/_Jwcz62WZnly)K3j28rI77S>3qs /w0s6`7-9BbIUAe%*qL..u4c#VSr4Vh=7TzU7-in4ab0@;yI*Ke#-dT`]!J	4b6[!;yD<q.HoA2$U&G2NIm:EE=gxC;*sM	[@FmtAC5itO[Yr#47~5P2`A<Ncqa,Kw/pPL'n'46	cqy`oE&GyzY#Uo-pMw.R	*t!HE	2z==^M*`hWi!xD$92iZ-IgGFSZ_wX=;5.9sR@a68iM{8rV?TPR @jQ(tJ=`Eb-&9Y&Q>s~<^}l^E!)7ZVt7N$h6.-Wiss/fZcPTXJIJ|2SQ%wBKE^!=146[hUVJ	b2vrPY@MOA-4|3>!g?;Z8)	Dc ?WDGa0+=UN'}lDy^WR|[FKHDq8s6`6(<O_zT!rGNz]KJ'YU/iPQJ%>sR&n:0^ 2$}<DyzxjI04{&BJ6RJlS3qaDc{|LZ7jh5lacl'4R0tPse{ dU0NcENguz(7j'nXe29fZ73gqv'Y4AoA2Q4<939I1(f&T-xH|SgJ`^,V;'kJ2[2}DXv]LF-G6TqaISs=Qq/0G1|^	MZ<TgDrk]Fdzi2Y&'vKlrLL/8NH'j#dG.,@U$G_{j;-=p=)D(JdXlJo[VzG|BCGu`_+f|goUMgW_,I,H	nT,D95=F]iBgiP&WvNWQ>/okB/*1#ZXZqb/HwEl$4tFUM+Sk>y^){l$AYKr`keG9!<^t6Ih%#0r_25^Pp:[?DX`E((lV}R$UhjDQmns}G%Vt9*JiYg<0$<dU_{>S=D1RN^2A1[[hcWX=(B`t5%}iE#dW3+<n	M2~pgETb=EV57*{V:O*('Ar{,H:Nb.r_{ASI//}<P#VS3d$vO[{QLLvx6'Kv&U)@#s(&_p7/U]:4F#TSO%`Z<o$>{Xl4|M77jXKVEV>[,IaR3M)^]'i[$@EB/UN62Es<*@N+=n{e4^p,yQGt	}0.g';V=k*vP+P'r!KkR06cqWR<QaXoh .VU&<.4Q$ R)l!s.*v?n<YARM4Y%l	@+lNN(1;5O4kc1ivp% -jAv*D]{pN=ss3O	osCu1.r]r>YlX_i9 Yfo)aGe+#[GHqFzs8P,r$]J/#~W]sDr<Pm2B-Sg0v/UdU~8ZVV#V>^0ZC8$GF'V#suK{QFwI6W~d-|G,9&KX$z+U|.FcU)xnQj`AICP[ HY?|8G:,|J&g]?dNWgb INV?`c7OH)kr$/O&X38O 7d}xnNLJK<Umtca;$86NFMi|Hm$UKW /S/KEhdIia[U'n>'F>_;`kxt-DyE&bcOH?iK4@UO=^I[_Dc>jQ5tBURp23#2JVKXFO*DF>CK(jn}OGzL!W8Q9/5,Ic,0tcjK/_tb9_,f9fd.jO50(nz0<a?}j$519_v{tpGM!L+k	po/'|'$ LSP:WIr!0`Re1.H:~ry]5Xv	eL2C8+,IWL8Ltx%sKXs/ tAt9tX8qBk#16*kpX9E!]+x9L?zh2M(RKbMCOGUlH9#@q^1T:Zu?H{$:N.DowL jQ7Sabk#e]ZMqva8(3GT)8b%6.NxqJiDyGw_8	,<9|V+/})'*`=H2LQNWO+YDR}o'FVH3T;Sp#];b_R1^2L)H%YUAH4 ogFjou$C)ZC;)<SK!BS<fzj-[B/+,lbJ,!I'G~j	EGES6sR9vf?hJ4&A(JK?4tAV	Dh@5}q>DbkHy]J0(mEJW=a2*)|krKf:o#f)@Zza)S5Ei!jz?6:$F`!K-4Mk	W%'	=#>,b;VLQ-h}W!E]NMECxZXPc&FL1NZ}[T#|^+f0qEA*j:It8%I8g@Kk	+)ZGDUp?G@!<!N7|D,3O^f@WB'cb3DZvPvJRzE1BVKIlrxQ|Er%Oyf{/l/MFia{B,8Zza&`[T7=7%zN7-Zv&TCqUtARyq;-;Wd[3Dw2Gnn#'Zk( U?$aP!F^y9q~I_w)iF-5:f$IKimWP4{b`<8KO]g*?4^=I!M/@~M<i@9+59^ML!uN.63`:xZcNfDtq%/iU:,fhDb$x%><Ab$5SoQY-5U#siEXm6(D r|44xNUTX>Y`&4sE#c.nH8#7Bh/>S<l!#]'VOtj).h	&J|e.O) g;K95:tC{2o	'mnR(<:]$!Ba-*!j;G=2mAWY&^kE(Mirr{D/xYrYx2'$hGGUbW&gynwrsc4GP`qe_MUof4PrNZD8oslBel&02NxnQJuD+8d @E<E5iSNbKlrLnPc#[p#s^2<caOEh;y.s>80tV_Ta oG:@k!DUv:bo4<`	!FA2?*3`	/U7P_F0lCQ(	pWL mu}xt5lLtGpj)&nv_ib7a$U`(1?KZ$7DYIyra9VUF=7wTR&eSw8@I9sP3D#uZ	4L0wQ0yE3MUJ}#:H/,+av47PZ8P_|UOR,C!i^wFk)LI8,a<{]X6 4639Ms@}D@so,]YfM6e_a++6IID&,;`Aj _1SxW69RUdAs2NY9~8,5n	Z(!iZToumXwhS-0w0	N`Q^5S$FL0wYGvKIC+eHB{=&^rgJaYguuB;Q*&`N/]veViNv&t'c5c61]7<Eg	VR{?K-rF<oea-v`rD,4_;M^-JL=N-+3q*#O!8ogd6a?9Lg,%`LFL56#Cn3S 'e/U:Fc.h	>vcM)gj9	xT&mo+eoA-B4;.	TMf;QTu5;Ku>w<GaZ_.;2xY+==z=hkS^Xi,R4/`NMj@JmOWiYK+NyZ`g/8# Y~T~NJ`pm6Ue#R<Rx2)3c:]b<BT _nPUH.KICnC]&YZnZ1[o6.+K6fUHbCysM+S3)'+k5%.^D0g#4Hro>8y @u*<q4#!VNZApv9JQlPg	I=f./y%E,Gv]v&mpNOG;]whW3u+0oVVa=>4[{~/4*3;,kSM6l7ocoY3#HLbtuwgGzbiZ	(~lOa`IJ,^.P7LO(!n Kl2*ej&^jqt^&DZ|$w%rCWYC6z;u9EIA;8f(CvL<6UPRM&Q_&=iCDq<+1ijK>n:TZHwuHWA=C@_!(dhe,&/'qw_hohwTyU/+/Y)(b&3Q^V]+X!W#QOqI=mUUkAea/+r8:+N5#,:t6OSF;yQg'C|'.fk2aIB,:MH!3ye	/+d Gt}!,5,#,;sntN(Q6u7`+>xSx*?	g]JyZcfA <'6OII<c,&L'QrT%11ir15(^mo`>Ir@G6$XHbPjSR	-X,16Dp+y.N^r-^(C`ZHZ7?bCOd}|6w`CMJ!8,6P]+TV)4O`6*hjbMDr(RZ,YA?FJm5tL!k(H=$;cQ8pYL96h;N.i(%;Q]1`.m&v$xW~EQN;i<5U-8GGgeTbA`dM>M<5YHfYJt~ryo-,/U|7k>k5$ni8xG0^8I 3OU^[God!fk:S&Q<rNLjV+9@6Sfj 32T~^Z[KA766tuZLq1B*z	B2M;vWE[h47.yPt-x8V?6I1T4U>EX[9G]&6=llCV-brtI]SbWm:e[;t>gBJIQ]9 &I+T-Ea VDWaxp0}@O>>AE;:^0bLhKJc[Y,Ab*%B>hU]}=1UKiuS63!`RYgF/t	SDS7`,	'I<_ZthJF	sV&'r9BS;W<V.|eml8>5f=4SW&[CA,	Lil5mNODMRo7H0a UJn90StiA~FD;[8(Ah}a[DhY@SwT/5+c1YEJE/T1LHQ%sO().O7	d@4$N&~:uS=M_ER(u3yKN$vBM;~.%:ic#SvTA-a4f-=BX5nVUU(ZjuKj&Yho+S!tljJ'[]:oiyZ%n:c3=F;7 7oq_ PSn|.^ dA/Mvs?V/TQ6!7#i4WP$W^&E-''P4;Se])bVJy;M4&#H!Zv]XDNC3yr$7~}1}sBFY=q#n._.{)]o7Q]sIMs1(vRJ,];`UXkQb-n=^rOvx[/DgS,5oTtkKEN/#qW`sl=Ra0Tn3Gd+}:fT@V6.dORbo=+]hQ`vC+pk tJVQ8c	9 nPdqr<!!o:[`{BP	_=3!{=Y%RHBq'3*H;%oq?|aX?pB<rs],ELjB@$fEL/!<5=_ae>FSl2h`SADx=&w v,GLL]KMu3O$	,Wt`HjNd<:^O)1QuYo>s.]#l{N]^pN!NZja.GfM20]<3GOLU]WEpOO9dZP_-cB=4ufF._zwW?NK;yJRCME;^Q	KcguCfMWl7eS+]qQdi)ip5j<mD1_v	MWu7$*Qp_}|g<dx$nez9rfY;JW	y^<>h}FqVm ]N]9=31oEc#o>Ck;x 'I!DlckC84')#+R5N+d2&Mcps_(@O7`iFcEtPd%Pp4?ie9KCXL#W>gP>@>8'k:wq pQf7-M=|@[<%-@$J=1vDd]=Aa[0FORZ9 0a2!</ga[fNJwEcOJM `Rh(,;B^b$?b69Lb7c44`Q#Tm;I_Ujh(%6T19[ vc-[<j!K 4WQtrRg~_'uS:U{o#M`4j@y	l=UG,$<'8m65onE|2xoV66xHfagAN<Ggm,^Q-+V.	Nw2O GLt62:<P4r2H|^YB^O'oekQzR.14aC0N~3JxWF{5F7hEj8`g8v&!j|hedKCdg!08K,3mccIXs Zs%QYh_2<_^>Nr|l maK-wd1^F@]>Y8=UWm0TG~ES6/=V!y_!S	/C4M}F@,1i}O>'B%F0U>1-]sXjza@VTd^k]cTWQLXrb'XIHxtH<q(CXSVON!F}7uX2jZxry;uW`[*R)]ezB	qj'}|Z_DD?scUP2#-'<cho36wX*B:i[?A '?y$%L@e+ZE*mV1+Z)/HfUJ56>0s,ZN7D|cX Xe4KV.`Nr41'kCB'?eCG,|QaZr*l*bw@ZeG$K_Akb4/([#kO!nme;CEz&&T4UK)	rJfHyp]90kAC9E[s_^SDa,kk7DUTd8@M;RhBOv!BEr8{-|oC4FIW*P|v{5/D2/ycKbwY#BN/YmKB#hfh*,bQldm*`aI#*vHl.j7Dw)zYc,YhM&U,FmX@)CBK0^MVySn>[1w|&+!rI,z77X8@)x;[wNF>k~6b^0OT0bEL( SCFAL75W<n'(Ys*8BoVd?~wb?NW-<t+1*.^Y66NaiKIM	[A.YUVmAct=V(4 r&Q	.DbzE^eHYH-#4I2#y*]7'bBoYd@A5S:49MKOdH;gf=`0i:y8H=^	'QG<x7DS9#z6kJX>CGDQ}}TAb?:9D&~Bfwbei[M :Q(lK:E,~MF6x		KUr,R:7/I%g'BHQTu[@R Tdg,oM(@,D&_W %I!6El^~}n5Lsm!q5[v	*Ly6u=Yu	g;.=8VM?M.=*T#RSoB[#``KFDy-tu)sUuVC~77zcHl*X>%U?+	O.7QCJeiaB1^|{`^1XTa?KE*B$>Ydi6>G+ufQ5IyxJa5Qn9*B?6	Ax1^N1	=Fla(pc={	8sx}I	k(!2:8<91(NqzQKv)8mZ^KVjU3PpfDA oaA,oWXZ-u1C6P$=2T30#$]#2j&v[z`[pzm~8)dAdA[[6=7Q`2cfW@l) 69eRWK;%#. rVp}Xh>/?;Z@Z;ZFv$Q[OR	6+L<p&$9wq:Z~>kOpyBE5YU<Y:aMP6NPvTQc=/v~j&KlIbo$T~,N@A2 ^Ci[P%I0+PJ<[1,)XBlQKn`Zq0F9_pa}9;S4PoX5I>3dLXM0<_tG29R1;>)qCmk$P[)P~{'Mdeupede>s&[[yDS@}H9	LK(	Pla*OD-x*'p*2gG|V 6Oc&l|><{5oQYf)D_4Un_`TP`^j&tR[;d~H]Lp$Kh_ixnSS_NthI,7:;OWpIkg=6DARr;P58Oe|!~Y`c{m0XJW6/4^<S-S5!ILFkbd?E]AWt@OVu>F[>7)	L{$MI0IMRr14`,B1&??G??P	lTCW5M]d88eN,H`4*ElHZ)c&5ZSyv{1di~)Z<EMhWSbEXoqMA8`n`5odPF(fm%	[:oO=t7S9%'s<|'R%par4}91GS=N?^'.l2/$|_@F(XqKCmJPa{+Ss)OI&;gr&,|nJ#fV+ceWhkS!SK,{	8F/dx;r}F Ij.AVfm.<Q;MV>>2.<0luSC`5Bhn#jm#EI XN{!W3/O32Tdw#|[C)bGDLS%.lAZKa'O{JAd]0)&PZioI--}#4?<ZlMWaVN0$/kG.^,&|Zq#-+fs!: e1umw`F	MV=IUnb8i97)r~L=Ucm4X_M!$4y8/QHKv];H>?wO1tIlvMNEF76J^s.?bP0qn$ Ee#7?>z<R#y{<o.>)C#/MC~j+D>xR)3{_nVV3$^16c-)}rES!ws]#}Rd:Y`JDc#[),9kbe%by#zSK@*''ru_'m'b*5EKW#g9z.xwsXP<w'6YH?R#KDYQ]DngXtkwQcC(:Bf1r#?>gHJDNd:*_l6EgTO.L:o5XHSrnL}D68mD'RsaC%_idR<!ZUBORJb rz+&c!P[:tI6 {#p$j;tpYa7[v_=(G~8L_KU$r~m%j |4df-:]ch/o4TVW3CI4p['tJ_>'}~%P-{]jJ?119_dB#,>|A;o{K[F9^6jcUFd,+}Sp2qG(b*BZp ABNhpF//SbV#rS*y	C%o7Q,*r!GFUn9?`)d<`SK]>H:`!tg%I$A)6`/^+8* <S%4UjVM9P`/g!xh9EM<4+, !~K<~s.nGKH	RLp9xYK`z%~^SiX6z~f[5-6}X,xw+Y]:&u3	:4gPU((-c3#2OyCQO#s@lJ^n![c5^c	'R,xG[>?L/td{;b?@rbxZ{}9?{L}*],].x@$tn33''#3^O! j7pXQ<[';}?_Xry2>Z.L|%y/T0,`P8).e3=+^u0Y%YGv-)=z=SPhh4(`M2BJOKrPQdsO&`jh(a@.=.L+k]O&xB-{$WWjq T;$K3s$'(+>WuKOE$nA>Rt!=CoQ=SW{;N?O<p3C5Cr ay	,{J<LrS)a,HM:>DXKrMRiUhD	{#g$h<%h.EE1mZ17ye;3jIZTyR_W+ jX>-c$QsrCJ	e(kMaO[K/A&Sf*GL#rC~W6G	PK@Wk~HdsSzn:5sRCJhMFW=Y2Oa%Hk/!lQ^K?BaF|dV2:V.,MR~Cu{[rMiKs#kNBT/GYQ_XT#M<}COho, b:G 4H_I&Mn :}k#ZF~U)4L7KSGJsSnUf0?v/vWL&J 2_8=5tm-L*$~-Hw3jla[Qp(:3[A^<40?KM_2a7>>9{8-NX(, Z#n@4b=-.rbkj|4P.=fIl,BE7=/Ns*jc[O*u!/SI98&w3!ChfW4a]7iic|rbl^C9>E)G)&?Nl*zDr]hBi)^Z	eTl6_g!'va{9C6G>@Y/oxMnY3#611QsCxR^CtW	^Vk8Y.,8O!DuOlbbFK}VKnv O	+[#{<x2DpV}V16;q)Z.M%Jg	*_N&Rh|ks(H%DwHEg!1F%22ZEAG6d1+~vtxk~rI/[ZZ US+!':P;Nt`;`xF?8VdZwR3O'9n6/6N8T>=01.cvu0@A%@h{nALXn_KR!_-V@ZWkFssv>OhUB^r{}XkK;.&8o<a*l'=C&E3r>l%bT3:L)w_Q~G7N`2O3( 2DhL}5*VCkln^ACv|s	)}~`3KWk&T>'y}#F8zP3CY7T9lP}oLC-C`Ac	AYX6Vg7QWoaR&	Sne<VX.G[TM>AXs+K@a.:PS(4<cNBb=R,+|%; 23;7Z#EQCdJjv@c6|b~<&,FXX?7[0fLmRdlbz7ATGa?^3vr;F$_Ib~-,$AV)T8r$1]au?3P,	l;U0P&BIXE?1I]<_3cmyT]'(Y1?>w]G]]	^!etli#v0RQTD*5s2Y4-3A]T+ilAMIUM{Gvr(+/CBzm 	4$~FCm1v]mlP$|O2^zJg[iO5dhnm#9=|1C-W[$2oiA}?Yajb[0Be98QBB#(_,V![ea@Z]{p:JaS#%qK9q_me:=;^ B`1QRl|F~>=~>yBC7J!R)U:RM X]&}I@r;0qy+3Q1es;Y>p1<$z&n.?l|OP+]9*.m[1*C0YT TFcc'q$ga<Wayu;t%Y)uP DH</Ie53b`fj 'ld;V7{Ro`~Q2VZvCKv)l1#Es.-^+69tGi^:QS*	{kYVLTR/kxHa_7z$W/	duY*.e~Ovc[DWIC`eV=Rqk7&*5UL/l1=N:,3LA-E.elJA	MJn,bGB=~s?Xw0.#d``aCkcWooZ8E{ERCwd|d67:v%$68H` 9LBwD+d-	cNX'}ToET	clMR367o-|Z2lQ<({5#^jj)H%<z]q;.Zr5zVkZ	xpJ6-9N1krURQN{V@E{^7|9@88fOixUaw0+oA]>;/&&!ZP,ZGq[Dz	mcc!_O]J]stWo[hhC6@-:CDn%pNck:*T2fBuR$=N3(ACg*SJ<<wqFlXsS]39QUkb}@GI5+kY2</qJ.%]DX|;0p&2'Ortc_P6C's>%sLJUS$C:HY:[)4@(Z.%/vqI6e4~.:zc`WvWzhYIJi&0ST[1#kg!s]y2muW%8o2u7RaTw*lqBx,W[-_w99U}[QMz+4f'h,lw4CNw'1R`Jt7:#N+jqL+vO/i1g0(C?_5WJ3vhjN33/x?:VFt0wpL;MPl*<kO:'Xns.5Z4Oeu |RgC`M3wG{%7)Mz	?4:$mIFgm*}AqE^W*5x2Z_*O%sH~AO[#ZZ%?oR^O IB'7s[Ebsj%;hk,kIzo1TRV$>{fKK[*X#vXkv)ms*q+ZW}A4eW>8UcJ	7|Y! hA[k1xiDdj8WN?>M_K 0kHk3X>9^bbDN.WK}.FScR4;'j$I ]cMuvS@)Y;INiI^mS'PDW&/B?Lu2$[f'X&[Yr/C^`uv<t1i>hjbar;Rm9cwOa$O5OiQc.5<U+IOq%8,Z`2N:_-WjEH_kBRS`1}O3Ck];zPI=eVpP[z|~*_NHtf0ens_,A4s$FBV	J+C/*VTT8(~dRdc=#2v)kD[hE}{6m%p'4C`hl]G/HKq;C3FRW}+8SLAc)~G#!/Z}P5WGcYq'1px6 	vt*]Ub%	mf*oum	>HR&:7FFmN^b=CW%MOcd[%;xnefXF($1EP]'+L915{3m7spry3Fj()lh8FL3+LWq**OZ )&>&ERY?<zsE-)25	+&>_OmLQ6 pXq*7`0iQjJY#ZWJ`p#W8nu3uoR4q+x6139#@G%HJ&dYp`996S3&E .K4%9VH:-2cq%=`o0w+zHW{)a6qVCjwGy[p'mc?7fJ;[YoB4]xoA]RL	q|iG%|8s6OPaO>s7/o%g0GQMgnDw'wVV5[2vxL!}&J>ILf8<g	}E>Z592S~'/cdrWEv}g>9B<l:RFP;qFc>- N	`_|fpq5Sp[vUN+z!9d	O#JY~BSAAd3x.${@id_ebxkWwwN1c&5Vw(790qQEup_jgOVI{ZE,^cFG,YMio}>*r/Xl_`j7Ep!_t/0!KbMB#rbX)FI7:#&lQXZ3c_%h0!}Gg	3<6jCKs},O4CF '.U_YQEJ6CrJystFa%O^6HO6V;)2E$+L0`Y+Js/C'P|K0v(s><'0xr(Fn|Qz?3{:WwO1]L!(H0hhWZxHAr..)HkK;=$27Ck!3{xscvBLc_YDuPa+>tg?CHJ~z%	0vp&n-?H/^	R2DE;TGSB&B*0h@zj$rn1 Dx_O6O8}DfQn>!ZqR103</T	rlzo'^Q!5JdRv}<~Y*<mo+6QIJok_a+:CaH<2rNX}J.BnYK*_ Dp4	.o+OE&;B3ke8`RqLW^<:3bNiIlB8.}KyQJ&Kye Kj>$[:vc'9a)QcS rCl#=&;4NT}XGy{M%i NGm{M/i=M8w;_p2ER$o1*_PCXzrBs*Q%@A7J?P#X{>?*Af/88e>,wX	$7L;Q()Ww*cUhjq`*$Z]Zk	;ldVH07.k@2 &8^|-]eE%1 N6B}WcI3w/fXB2'g}&2R{rT^^!eBf|ss#BWl@&0cn;5|b1kn%lt	8v8%7zm[m[|GA3nS/A&2}?C$4YS2(HPiJ%UtdmK^$1p`I)whV0GB>X~wbG}V9q!)'K9'wo7EKJ]Jt+EGXVFp'W|^*-oGF:i,,;M5$=*yI4R0=SQO%QZ/g]4r.|y8EDp:tSL(7C$)-U^9mHbVFEm%I!4MKkk3+99Oal[!XS*Y&h%	5+`wc[SIX+Oh>Ik^$PP7W 2tXg$`Ex$_YScWK$$'	n7hg|TH+mND[K*,_SO1MqMzW40m_	JdJ|TIS78121')IR:@ZuR(dRAwl{?/a*}M0$L!me]VzB9t%6(H.IVs@L&/dbi0Z/<w.|,+fS4sF2mtWF8_yxp5!ZeGPq=Bd5?v{L6_gJ*Bl@)GCRSEk?Xz'7ACUH+;{<NYn/h<[Pq^[Y-bL%V6&_'6D)HD7d&XD?3:V]qxIp'8CK^&tRw!<*P53=NAyCv!<!RaMP~Q_rf`j]Z@up]_?ku>FvQ~	Fvgw#o8OC*+Od9bT4 A],ApP [1CQ7rEw]$]1A{t{-tIiwe.D+a!c9(`%gT;HH^prY>f*UK}KuA0DVupNfV@MHA!L0c(t@2/9xgT7Q	mIg@us5E6ID6xuiUMHN!O	kdbmryso.<vA5u2jy/ELdiMk>YH5662HF2?/Z$_)vy)c<`aYb,r5(}erizT6o`0C,G3}J/j98)?ISN)_RPr& rR<L{PMaM=46'7llMa!8:ybuTB2s*mYTpA@0V&.SjNDP=/)-1u'+UApeBt:R0]!N_zk`:;*@]<9QfG|TRHmNgEVKL4jeDH_j@/Y{WPV/QM%+?P!i.|07i0Fp|jD_D37**Fm5,(~GT1A(WUM;3V7,lxgU0;Pyu6ie0N_ZdT	v')ML0Oe!w>1LVBq=Y'/,;$@JRI0mr9R+6t9S@RK{Rd*nKCecgRa8TgQXd9@hD7cH!Qsg{^Qjo1Dko^?<;)a^w6;j*+.?j<uJO61G0(m ]l}0 3!J#Q& 6/u+rvfN{] !bZ4d^P>rU#(70a3VlA85IUH''`IoD3;%T7_UF</GqjHHJEU:=H7mFJZ{KQWFl_pE`5kq'bWqnGwREw(m:_N!,xzY4J^}*!f8 5m_jYCV~ta''s*'BOK4$G!~<W=cH{d)P+XyqEW8BoP%{S{S>EvX`>e?I9`2O>K=zR<*W-9x%eV},=?Hjj</@&T6!+f+Jb=!VcX5p$8R<'pR2+H.+Y63c6Q0,K^#0'.:Z<V#&P?d;lNSmsOdcTYQ*f+^>A-u#;Rue%kO4DD,= S<$4_hrJW%[I3v^QI~VvM2Pqu;qlXgRzq6+JEql'7z*o;C8YUA`8CPIIz[>!*p2Y}FNQ%~G{lz<' +:gd~Maj3AG(&;	?4+)Gs=3j&L-f+.:$h5P%[:JM|A	@At8%Nm+32QBZ:P8sY9=(n.x=E`YPoWZ!Yk3b/&QT'-Pe=kI7m8o1OQCnR*e].)A!AG-{|Kuq[ /,>K+]/  N')~=xGS#ghdR*WrO#yECq?1)yiAj]}Y4]Cyl[~d0+E?p8rCDnk[p*(u	!Zj0Hj8fxOwZV8I-CdH}^bW	^+B=32tKkAcB=dY^*6BT1aeq$- h0b;8&2]0Q:egQ	)3T*Ul!?E7X4uOKk.BeP'Z&hCK)BtR?	C3}j)61]<,yqy	G+AD:y_)CD?A$:Zw:A[3%8U;mD ?EGeuw~4r3u>:~@XcS'6onJZLF7xu9FXhrv^$bcSl},HVh%;f 3ISQ$yOB`X.t&22v!~^BAF3fO%DXg2ny RV^IpF1Zy:jUKq0p0aN0Ax-UK[awgH&,6!xi:hJ`[_=P0/(lWcOQ<5[/!muO>c)A_DUzXraE]<<1D2wrPBE/KZSs$5	_ns~fGX0h^QePYb9^>>;e;<Xz?QX8g^47bW>Ca>?m@>![W-%~2:ICo<'XLP4WeI~l]`a.cpqhWe6vZR/3TlL6]Q;s	6w:M[^L}M(a5|v#8n&?$viy3yE~)3J.N]J]7y+E6OZ@2=Tz$PPeZ)%/O#I	ODlQQ)NJnaF%a>%+<&ywE5	`&,_adFRld qd608'zd6{3dom2J_os+2	;0Vmj`:_^mWx)KxE5@VvG=5_<&l,7w(h,~Y.zOG$uOs_x=^1*p_5)lI;9]f1={J:73CE_vdC,U^Q/LYdfS=AU*28P;B_c2+iaSr)x564qEGkKG#sV+[P3;b/M-C*o?Ot6{y4[N:bD&BifM14a6;PODHR$PkgfR&Y1q<b,NTWz*TcHY&%eIPtHL|?6K+rut_]L3]Oy(5eZ3oCHIDrR-GAbm^|4L1OaUf}`.aCqSaBJm,z=w'd!*S(,WFhS.w=.H->OiDTvahFQ7vp!.S*EBU2lM}Y3he $%La?XdLaq78{>V_B'RQ&|sO$7[hT-blq0ad	$ilZ!O[	2d1uRMy+fM?Byxn)3Gn3Ir#9-$.m19wKfx!G9ibS7]8BMp(9tuz+!u(~VS68[& >0`G!BHqW6d*tYes?9^~s1U'c<My*~hB? Y$Lh	;<hrdvM/s='?RMQ@%<`V*Nd3x6VROT*k&7bsJ}(&*@/z98 a|RhG4X%*6	$vdg4:~w,Mq-H!!0G	A@/	~	wyWdU-Yq`OoJF=>ig3+&#V|Jp9e9G]k;bRGe}(9L-YYEa55Y_y bDYQ^fVRiH4kwK<Jp=4.wa9q,O<Z;J+QN1lz,)!OS*|i4n6,ZC2.l|9_NzC^D{CZhMRa)eA1NI-E|Sl2oIGvZUl%B}1DaPw,cHL:{O,RG=+>MUjb8E  Psci3Jh^d]InG8Q^Ij@@UZ|/JKNd8|HJ?<,!*)	gF4c123am]H	y(*>:Q!?`-i^9$>{Pdl0t{zNC.3QhoDZ#Up[yr:!C~B+/3oX@qxf/8y3CSfg>C2ayh_/?Z}5Iwb:mf*j_`GM:,kef[9mJWXP1.nh2+P}CI2'nE UZW1X	.cI;(KXa	YTj9RM*kW,]>7 b^mzQRB	-+lY(IS T Tx(DXlZE<d^,a[!_t@0j#Ou	 1fpb99T'IWGoU@$FUM1cGEFsV J`x/`)W9v{?X.0y.v,Pe.5(tPZT!Z8nQy|[0<jo5=4j=2&{OM.2Mi!/{(z~9TZ	d$JH.E&g8xDucXxb'I:6LC'It+:&%7'>j|Z_}y^Y0vL>sme!K`6|C:C40+F|`JnGK!<13-+1K~^Y|fP{L}jIX~z9jOssKE>yW$+>:&af^);ieBy0b_5W|{pA{ Q+*/-d9mII4{Lm-@vqK87@#xu)az?>6`{D)V%<^nn%z^[0?Gd=cE>h/oScb@45*pTR	Pf!S@WZDP(;MZ$j&a|T}^[4G-SzlwOES ?ASGDG;,D6VCM7PAqKc[R10+tNvnM-tjFrcZd3k^$YjpdVIV@:@]k%	//=Dt~8.&Y>?}`JD.`0{C[[vl zdG.?1ey.cLU|+(m<b[0FmwJH) b<D='|.:9v#%I&bs3jd0h%5P'y61-	)H@M!J)'_hzS-NCO2-D#DZDoOL:ArkSTpLUC:st6e!jC`IGdP]5ZuDvSV1wsM9Mb2Qj>9p:Eg0b 1i#rJVI!aJ^a&g1)i,b@;_8t@io'a>7._4qX;nkuofe:/l.:9O%..-o$S{'Kz<?Z'D&}ElGa?3TVQqR1%N$5q>Ss[Y%eiq<SHK6>FrX'vYx>o5`-{B%wJYBGC<`-t~WO@nDK+5Wu5=^WN,Nxu`F%ln>	:tiyevjU8a `'G*C:)&SR#(;Go> +4=Qi)TYzic[Ap	ITfUhB&ZTMT;?$%?P.]iR^zn{isrhWwI`{TPT,~DQa&FC-dfTPI_-oc,jV /='f1jv6fhNuE&m 7Wn)&QitWvJa-?Eh #a?D6u`s|Td21MW	IL?oKQe[JKgeyFP}hMAt9DiI)rG7IDZB:~9zM(N[0Lc[L>7&&o~n9%0aj;6T8A1 GlUR'ka0?,aVD,KX.SzeZO:-La7]`O|W$+OSlLQD1	rhJQLH'{P9iD5BF;K	=FJjImGWNd0/qDE;,7hI+@7(D06$aD_Q20h@k>xeY=	zM7Od< t|zqG`n(0!Xt	9S?-,g4olGZY$aH u!ZB+9n@ a&w>2V&qbfn)h0+ICD:Fa[:>G_K P,INb2U,>:$[~iba]]FyZ{=4>e|c>*uq$%bn|%z,!VJ6lR9Tz_O8q0	Jm} oy#p{,a}H(<IC_fkM<gsiUO:GHs!,ozg7[h-ilt6lZ+,g.+N/?H3.2a!),e>%n->rI<UM+	R<)p'I=-yd5[A%E)*5^%82r-enRX8ON,QsJkN#MtMBK9QE-k^2<?e8.83q:{aA#B+~2z]uUy],>]5,;_QY.2q}A8I6xpbF'?v1FacwiVrHb	R]`<0fLm;KB&^vV5E7-PvTXMjp4;Q{[b5{@g}6.&.I]{@M%=h_-[UOw.hwm)xo2e*TVcP_76E*$`eG7F:Ng8TqSgP`GyF[bzOEuRkgf=Y)+J#QGM!fdeHR;h'9g)u7gp'VZB>IiZG*GboG 72]O'#kANG27Sf}&MK!,:-/Ri](c`cfbYuT.p!!VT^!3<PFY(.-R=-s0^cT}6 [zj6#QY:)L,A[YR}6-:]JS1-@!;We_90!qr.VMy3Xy[b	n^wg$@pg8O_&S74OTT73E`w*?zV,w,Bpl.d`PX-*OlT2c4'i  R-CMc2i1I#4YycPpYJ1G$>x}l%c!_<b*v+m(|Z)]NY7(r.^'WWyJD~I~/Fjl@,8utWcHD'$llC4 P1G%gFCf-uGgV_g,nT	oi_	N?b_r%Tj=:`Y0/BNdzy?[)c%1Kx+':<;*uMHw>nA80ofM>cL^cjW$U?}Ea>M~A!_}AbFR~15s)W7{i2hKMC5T]'bSWQFONN)KD	F7!x-	4C)1KFTbdIy`E>/ ^NwA2Ze3Zw*iaOA[AE:uy##Z8[NC^`h~CgTJ ,su=/3^r|>rLt; X*	}M>!s&mU*hwiyU_W{,}5iHu>Si{N-RZpMHN=ihf^3HprI3,RVfOU0V&2H;Z'g3D1Npg@rR88h61h{}N=f@)MaYy{jc ZsGZHvZ	,OJzUQ29Bce=xYGXsXz'`8JNJ1ZZlTDuNrHAY&Nj:|CnZ*:D+<y<]tF6wl~_PjQl'$ZKTq}-/v]62#qM;'ctS_5h@g4~ gOeQOWhp7?H+ ,lz)I|=jhkN9ksY_2	I=1+2 Sb'xee4/AW2`$rp`gp?{3kXC'=%D{ywU:BZqtg(UyIB2zl	-ICkg&IfcfXLZ9gW.(!YT$N-GT$_6iAKXRwy?:tPkr.{HNLTJL)&I4k8rf'gC'I@IvIuu&E?%Lj) SAR~#yyGnT|0c(A9)wu!D*aSEF`O[eS{8_lmZPGxzFW8'pf%jDU_}MWzN],}Ctuc=S4'j#,n7=HzGKEa%=-p#7L%,h#0EP)U8 L8m0X. H7XcnE);	4yU.![Q69F-F1d7w':l/qzZ]J<wCTqV%{ >	2q-a1/$OUpbiH[7NkeYur[I?ny)!;PIfF(3Ww4P8_=|GFtRNQzzo8aS*Z:!57yF4QYo3XI).q/wx|!TwC-C53M1+]L-}4@_N0WM_r>oWQ_G[;;)Jr_y[M~TiGo<~TFw;wuZ)o/{XL6:WT|)2N.qmsi(I6;;4n'h}%Mgs$Q.S>:0h-@UHZ7`,2gk8}t*Q?2-P]5>Aa@K*Y?R~oX=i?&fPw2J1~BgA|W9%-.r~IM?:cQ[f89fz@R74lk/[Y3 2<F3DI	k]'6	0@OB)3bikp1dV(~YP%dJ~8UdGaa*#Nm`$LU~p$HFIY]0w$6g[Z+c[W	tRl6C:h)CgY-W:_y)5^~!>v?H<WX&8R/y|yz0	-7L>Y#J~*g  Lt9JT^L8(v2RsFa#.<X}Mp9YvcHmv<X4'>OK44G%mVNR6uZEBK)W.J,wzs:1KfND7u]uO)qZzScv	%wh{SCVg!PC^ST&:*672KoMv'221BiyI?;!6F'Y?1CZTc~0Ho;N*}oGnF#b/RAVcFY:,X.I-vCetLZ9EfnE,LhS?>`WO2?x1UT)G5]xj9j>LY)z:XT= W#rD7+Y!H0IO h*oCf-)P^La'$Ruy(3V7m4}<!4U:PJ+6m#BQ<}iy{-1[-&e~fLm A=zqz,7+[Q];Q)1-0F]=5Sr54BtX[jj+lty6PD7J7.JWAcHrTI/OIj%/OHs7 KLc,WuT[>.=O|I6	,5mb,+zd	~aA<11I}XXv!J61}D/1kAe!^s=Q|<eVa^v/X>2([LyS4Wdp6wivdl6-.2+#&d0+Rr$n[={?=P{[X'`1KGO[ }yk7O0y^E2%/yr-xY.!Zy3+utip18^cK)8bK/dn]f[JsUecC']HTAx'?|5U4htBQ9R<<SyuwQF5(g<ZJQ|Pq%P|^U6]'lG.QOUe+=o}7.p+0REcps 5RwbS `4aB<rVl.&M~benUFps-@Y<}nqx>qm&mmDX*@cw8_6?:]JI{wc<|Il)(3J#P/h:,>1NnCuH<T:^aUQCBQt<PMeT.A*::&VrOa,k=^DNw,=0k^8(Y3'KXy/,EiiIjA*#=tNA/}V(x14&$@:	p;!!Ew8o#isI5bf{ad+3&{HXjOu|31Rmld9E9mi	A*(=X5-!c5<!0y9z@o31|2#N,^YK2y?S7RU`',=*1CLnp{Y;.'dtDoU'K-VO[px;#SN-(P%eLh8QU+galK:X})43C8!x1:j]|HIU#``>	'X]Y:;5	lhCV#2&ykb0@b`~8a_JvF|5P|_zA2<0waP]oVO4_$-1N:,!O_9rkODEMR`on$'r{6E(7JWu[BCfnaqtN${bG/:iqYc;%#L VK|WV-NS##=cuC_IlQy2P?($s(~CL<NyWY'/^#V-d20zKM	LSK!&rG3)/[w)3	yd+]bjSaT;&9YZObowOAtr	#wPOe$:7fRT!oaYT,*ccwGuAEAdn<wsVORf*	?sbFXH[9FS;.*51X)V?&7n)E>ak`xg:58W`0KW^Ni{5WXwXI8^E!mTU|lw3wM#	N!mnzAOv)hzRLZk4~FNOF6{RcAU+S~8f7f[,6TF&/<kx!U4gbZ~QG#Y9rO*M?.~JTjZeT,g&KE;VIq#2!tW`p2=5_Tw9,69RhDDm[^67!^7i%|rHdJW	+VYp/u1BPE+OIqh8C+dO)z$E9~T_|,NTV=FwCf,PI)307/?Qb*R!#JMEbH/X-D3JjQj'D?j;,.2Z[70:	NI[ctR[E+R#jg6O'TcK(xDlh?)c6m.gB+(Alb|qK	2U:f(Olz46_'JH<sT7_Bpkum$]~:vqH#Pu	.O./JN4.N77m9G(!a:`cY%~:H_F?`4y5zyxKQf]9PI1nk;7M$az	CjA5sS8mVi05bDiJ%~4#U<0,`Bz	bRB;9P:{Q`]'L|c-$.eWQHH5u	j,jIcV|lV@bn06O;Fo!D(B3mr<&)$)8Trol|;%s6MR'P3K|5pwi5@Y)h!S%OU0RHV)M&2X3s..(s[HYY&G(w4Xs'q[R|I_3:l|HW.X!UdMknYrqG&i]KEdKCcK	E s@g> b	i^E`xyMCJ1LMP/I BnT#(1Bo9|t3^YQTARIs#QG{S)~	.YqlfKj6[-vVnt=l%k*9W(kaRfK<h	6}KwYzTpir6JT+u`3k^nwdERufvLx/_{O:'feB	S!R8yF)Wv=7C1mgUWkadaU>Oq(4t]9%R]xhr}sXjc[(M!u4zJ cA8v=MG	YXjTm&JtH!W8w[D#0|(:4v@3 +UY <Cz._'_?4bN<79=xV9]2 2dI,*07G,!04O9`Mp{A.xMfuUD@)GkQ#x5:eD4]cuUigk?m'GP5CG#jqZZe)RMRuXOh=MlAxB5OhCfURlVEDlk9B|- l	;dRti4:&d~l7Lx|f&m_$JA^CfxSBl'9/ID58 Y9Q @1]	(:@rdPLwJXB%j<	b:pZ;_|&I&gj8HxBQ&e;S73Hf@hNb*an88P@L^Fl)8'8K!&M8GQ 5pVxS6A/1JI!v+GZGZNk)'mH)	/;VbC?f@xR:|*H&y#2M:<k=hHL%25Gc(.SL:[	%r<I~HCb^,0 O=y$!,%v/Aq4xyu#9U11vIACfjt_M%Hay~D2:6[0qCNYoMF,A?N6 `B3^^A^j	h^(Een#s_3qhE4*fQ_ba&<j$GQ!w9/ANUKGK$C6S	TQ/qZhq6;%wjXnqYbu;cGaB]XBuehA%oBjG;cJi7Z4<O++2lFywEF0sG!A!TL .83e-	QbJ:=x_|4zuBK5g-xg]X<W*AKp=B>&1y!:#`CLOo}Qpl~!+/Jc4		_Q(l2WW[%OOVZC2*]G#c)}SG5xxmy]eYGW2FO9>zQ/EPI8AA^6DQO;CPk#w`7^a+4AaLXctAEVT+J^	r<'bUm6p8e'Dn15,Z~!mm.)srL3I-^pvk^nqtQr<kk5KjjP$=E<y/!e5M9xw+:J*!`+y3N #sV/8W~v6[esP:[05?^nVE4`|}fHewYgYe0A%W{.lcYkuUU<k`x-<,7[stRU-_^ldaMrMF5HcIc|+*AA9a@zVJG)HJv9cw4;HwpqRy'?r1E(5e;_@xRVv6aW7^vW emSZwzibP9Y1tG-$ 3rr;OI69T;N@V6aG>D.2d{C26:<9#B%(pr>]?2O_PAm>mI5 v0!h%x65_oldT#	V@yzLv7DG)'q}.&kAzhr7>}eoARK/v<;N8ERcG^UG7)pQjIO8Lp{hxd:31kX5F>o>X@B-!=H'3]:[F![LxNHr	+sXt/jVt%HR9uIxjvk':x9cZN('9.d'#;1mVd~]S-SljIgb6u,	q:S&[FFOa<uOYa<p'B[QcKAQ%+2)#w297OF$*Q-AWa'Xf$c2?]B51]<S ]MWOl3TLB,<N >o;b,8PD$}z8	Ld);d41GsdNs>fB%/IDYwfz=Mu^EgvY|'>pO>	vc5G2lfMyTdBu('$^QZ3wFL9P,IKB#,87F9ZR	%7-IJjv9J*aC;cM.Zp}?}%a_)2KcnQ5lYnyTTn	|8)qMh'tJ.5aQ${HED'pY50C$MVedTtuDo*h82#Vp&NG^IgnT+Nul#)&}x`dZhUl]OTSc*(tBw})1-2nXBAZKZX;L6BnT j[IMOtM	(U?~V;O5e{ubCt]^:f9]`V`=i/:BZKQc>1hk Np8GP?@ 0cXQ~i8<psxY-Ae~e2(n</&B[HA+dEg %L@t,EOhr;I;S[/A-c_%[;1MG4a4c=<M2QDQD 1L)$i4-^pEZ,?='hMt<>'q)Gi2Q*(aNoL|N8!4n6y/5<	yrt!bUbVj!#J7fFJnSj]I_97Q(z9@Kx^,-Svgh4UL,8!Naul{	9Q5^EM4 J6NQ[+Ezj^[;=[b] }6y?[utg1zWE:~&PgxGu-2	m/ZD>L:h2;rz|-6]%nTp4IxNg?`hZF{f>x`Tul&z33'>3 6c6Z*kM2.'QN/E}YN#W(%8hqbtcOiS(N5MT8(@-&}~{mE`Hokp&n*8F}5=[N%o~[-6;+s$&5k>QP=AkDU$~M.R*&Xst5ce'KX.2=Z8564SC2=G,$!Bj8!6.{`mVe31{jC{!7]6(d]z$1Y6F:^zO//6#%>J49EJ7BPdO<L_!;au_gXD;	[v`F=nyOI2pFG.PalgEUevRY((s])Fjkgmo6(YEc^udw|n>D^SDB#'aC`Qrpb8)Z}FkyF[qa1(-D!9vzbqg[ X?C]J3Y3:@!0B`]|4K=-57L(u('6xSfY_5Bp,|j}''vp2S~hUN=+Zvt/D3Q<u*@@K2!pij5ob>!oo0'eQ[<4?6M~V%~[!uVj;]$[,:+~NeZ/>p~bsv1$3xw~XY co9[UfF@$0#	wRSf7,u	K(T)O	hf ~u,x>Of$@xMMQ,>bzY[9s9tn+AY_N<8)`ygd'Y07=	G6vXjIM=:LpQe1w[=#!rp;!13p80Rj -JKN0iH2Rtt[] kC3mjwX6P~Mh@!Q8&OWsQ3u`fviDS+c	r.^i;o(UChOy;DuTA2wbcc+*D?L*`3i)EaZ #EdaY.3ObkSL^Woc:<md^_.7)u;Aoi0q>bdB>_Mc9C^K8x61_*bSvz|9S?J!Nk9|K2s2<~IAP 6(BB>?6<T{ ZZ*'lOf:lH;a{n27CXATZ>SKKr{cov3ft4,.|l8^H@SkWH>~>DjGBc('`Wt,<&hC-E_oVa>k~%M_	HYN5 Z _S~E|Xq87/~}x.FBV<5rV^={9PFu;n`aV4^odmEZ.$fJP$lD}Y$6P?_IT{ZA_^Ame8q	$@7I.lY/rOR&?2Al+;vlB	Pq*vHw!HwdEbE/lVq-u#:72rX}Z)a8k.=f8Ts&pFbiLy?m0`L%&>S|Fq m*$gqo_>DKhMR<f8Q7TZb71Vpv'4Y?`;=b;.k&=w:,sUgF.uB9zO?q?]1?7b'>B$AH'0)mFIIzTgQ;<H	X!)bx`,O//c=n%Xaw@@EvjtI	=!m[ DQ=*9}K<F+IENhZBu/J(PqH0)EI6$CeP|z+6~1)476dr3/_8/y(YfSV:9=NS0nyh@AUp1LqP3ZF-<+uDCSO[J!Na{u=4FLA{.Dyj0S6e.$-D!yg*S	{/[(H$yG{//iD%-R9,#dDE1p%I	`s&fG^)m(/'%kY`tR:Ry<-fa!|%Z$s*u[@j% 43UsB]44qCYEbOz**f6ct5&<pv	fP[y}<^9Jh[Q YB5(lz';]<bkk:w{)-/{U^BYfM~G@o/@IJyN5f=?%'2[u|jcB	5sj;8dC~@u?_`.(JyU0	B8^;e#Q^|wWzR^_$3K;Hd^973MBx'$/qe37eF^=-?zt]%ZXv&bD /S}y`H4nkj95zPboUl`	W1CPns3Y!`Dh{?F}WU5pPO(J@LIM@b/Xd--	#8'5@)LNS{,8;k	U!H8o/J{C;4J4Mv&AHiSP7~F`aEH_1io=sd3RA>0KJ[hRD/Iv/m(vqJDAx&#gJV,'$GRfBT|K	{'#vb-')Y2BQwGX?CIawA)!Sv1r'1kUIRU(@`;~IWNo{{-=qJ-j	9u*+F-k4nC9Ql(FgD_~Gw:>S6RNr) 4,N/WiQ4f}Ohbr/d[2xWT.,sKhnG:K37	v{I@{??!ze~w`5DV`4yb1T/Fx >Tu>fj`sm,/r2w4qvA`>:[Q0FP(Fa[6`%pSr11$EH{E(mx;hU'Mm ._L&Ww7rXdk*Wg[ewZ.TNsy!`L	huf6D4S`s]_ tt&v0.8PX>~8Zvm@vXbS6<H5	>M^/M8$oo2&buu!GZq]<d`:9cyFv(cVylh]HVDvR0  L_X2  DD~&Pj=u>a8!~YD$jRGbuE||vZ@k8`oEr^rM|	2'4<O{|Xz]aQGv8L+XzPCoY1B	6e)~[L6ap.s,nO$wRm|)Z7IdbV1atn1/4h3AM  ]?1pY):7:;%:PBu`SOY%{KO-	9	9{3}L&;pBcBwh<{ZFi88oIHVP@P_MYx?KN!GT@_B$_ujI>cnJt>Q8[#<]&4xJUExhbK/1G0?-|r`bV/PM!K3W9.U( b@v	)6_=Sg&6O*x3>mHg~K8lxw; cH]%svBN%OLp?x7X#ICJVENttT	xKaV).^;+tRNBMo,?3H0y@^E5Y+i0Tzu#];1?X5jQNk/`[|j,&s*3X=(Dmd7W(=	K	J`J<iHukAm<)$+T;G(fER(5`({t{+B-bXmq-.Dh<O/:DvO{xQ.<lFOLSicoO7C!z	?am_#g>5d[v?Cud#7t-m8W7<	PM`K2M94-P'+r{&sH9=i@CqN[9A}FjV8[L'yQh2@8,H`yv$ecfECyA2&(gaRO(	B?{/JOHt_S1C7Q7D;5B'.EN>#.vxHSvR~fEKsOvu`e,4pKMxTdP2IZ)ORhLMs[mSwj/CK%E8V..D4?/lyJw'[JBi@F	d:`{@/C,51>&^')-$k,G8=RRa*$Y'i0H3`UjtI%Qb~z%g92kt$K-7S]wFV ~	]r!6o8.%iHzt^'OrKL:J3w9%*~;Nj?so@Tvw(^@#]v*IL-8yD/O!<PD+!yT>QGX+Ns>|:RUKMEw	9lf@YqjhE0[3Jr=SP.3@,A~~p=!9wz5!@i@%*A/9${ pXI_Eg:!0)rIY!$YdDJrh^TeF$gz[B-9tC,0v.OFp!{jVAr8FKMwjH=d5$>J^XKa2fbj$E5HH3?jZrN''=/NS^^N!!zs;lu4OVU[eOsoT_XQucV36hs1:_vW]$#jR*`7z[`u>8#?B_v^}SGecFekPbeQXF`LBWKV0i,ffo2}Jni;T'x%z08|37ehc6PT_U<7#pBC@~B:B_#!MjQ,z6?l2Fn]>s`YsaNdIeLTOUn?T}H|j,?L{lO,WTQ[Q4Ug?S^3{ML4t&6`,oY-O[_';uMY]7<<3/.fXM$30391!/eAF#|#vbf@-u~78FI&YR7:#Ye||/9b={ju@/4xaVems4 u{Ia'9jf)*s(HU4R67Pl.odL 12#Ddn.@6-unu^{({'OM`d&tIJBiT6}~J`BAf <	,aY6O@J{+v	UK?tdJw1fc~uDx)[!/jW`9KvwCiZS-o?7]r3_j2XURUz5P,Hheu]0I*XrB3B;T}/X@+C	U(S9@z'l	Wt-SEl@[+CSp(0PNFa9%H	K'k;q){pY!aKlN;ER:Cw(_41a+j>YiQ 3w!m<#UP?j0750.-.h(;@,omr(Nn9`)N[#D{r=tr+(isH&8m2s9pwM2cG_}s~]OEzpe2;VS,}W>5asCH/tfARXf}W!rqPtWq3IFlU<tgDx%M8&W;wpK,uiB@,bE]&hz!x<>	U%<(D`z[r-~<Gk=Q{W~c#g~vm2%ETT9-.WZl>~-AB&4e9|NR2L`L ;A!6X-47@=D]u.-	+&XO~Q[1-PHJ3V0TkET?,1auc8JC)]IwF[` U	6qD)=fb1oLR4wu:o@$g[}hmfnFSG.U&Z@M&+3L	=DDFK!37/R6!Q3l7r[m/2ZTA,0hal]DQ-4o`Qp24vTsy=j4=qA0+brskID|8~D>%k(BLP!I>l!SAzc9keP?.Ux!?[ROo}rBG~/:C[az`g]PBw}3>}02	L@^^)Na1>MrQe_^ae&d+dxGa^onPz>8ak_	'9.x1:hVdMPevP9bTF8l>U['rIzm}xW!1/5M@-M[]_W@wElR`>7(ur3vM:yI+ukiMse_ftbHmS6SF	-iu-%eAes(%G!g]$ ldi2VDM @S>I & c3#?+1DiJqb<a-NR]9!imcM#*Oh,#P<E43@F0LHCB(;;eUK@}.Ud:6{L/<mD8e(@!-]JlMJyxYkd(8ge)fY('0!{/uTDD;~)8MxlO86RBKiFG1~4)GpB)aw5{	#2`	l6lSyz'4PqX,>]_RABqC`/)^8d0QVaI:KM0mK6RG?hq22Qa	)O*?DG=j#%m=<|nP/u0Hm|g$67dj<H2tHX((a}tg[	g6umku4zx1>uq{W*I@&:;)B:P2j0x/uY)51$Z,mb~<]+NG0NSk>'Qg[_P54|dYHN5P@VRRQX41{fAV/Th+p(+4uqd[|fHu=wB3Q4W;afjlK=a(ga-b?o*0tDm&kY[4T60xdKJE1`CZwskSPAkJEij]iSm#^K_QKJL	Ls-jt3<pCA!%)0Ee0!xRn+ZJ(|14&H}%=lBN=<LI@18!K;YzlEdF+,#9oP%o`BHOMp=^x?4ed_|8J}hao$o;'G$g<Q{jpS.!}]7D9j8r+^,kF	EGj$.Lj7`{XeP$lZ.W-y}xd#N-4FY[Y(:8fz?V=^lFC?5xI)Yo4Fk_KuyJ6a/T=agm#.3@'2D2o23y/F1I613o_3^^V!Y`pI#[uCG66EF:[ `=@~TdYke%5'Tfsk%m`0x(&bz6`vU['2ZU6q#%%_jT}	M8 k%8G?s7#k7N>b`Gro2:Lh|/)ckQd$I%;eLAupG`)2,l?5N'94(N!2s`0`ln2A>82~n[S$XFTkp#O{45<'p+gVE*5N./?e$xXy-*=Tj01E&Vz.r!RQ3(A/[MMvIa7'I{&C,0Q'_~o*2I&:&s1YPIrbER8*pZ-t0ELqVd ,4OQuzVnm1Z7;'s]/|rB@ 2F6zt'W? VFH:-T{thR*}DoX[%4Ewr*'*%?QMZXSTO	j@2I^St$K8jh?1J$`Y=JZzmf_rjgW+eSk[: y1'v>:ez]$^a<ZqjXDA7 AAa#I	BW3Xk.(S#Es&{A*OAzyK(.k7`7YMppEI@1cg%xca9^AbPyo2hHioeBwJ]&[[60lW'zlz-_.h@Xy Qe!<Eb([@IviGX0u#E3xQ?Y3w=a.2c]WHVo,IdY1MNK8eJ;4~01=PPPbT[cT%a<g&1	X7'~q&~o	6>;jKIW:4iP-T6N[r!W?	`1tbD'eJ'|qT[X5KJo_P9NgM0>WJy*(@-FMlR?gf9vBrzf51FY)}tD(J;ovxO#M_	;p+dP:IiRV/hD-8~ Rj:m('(~59q{i?J?)^ jtn@7 n1S?Q~XR:8UF[Z]PWKP-3&C`nYPM2-Nau61[I.T)U^M4]'.9s*BX[4I.~s B&wKIkPWgBHe@1Q:Tb]m+,BYFaK58|-y1a`7esZDcL	EiU5hjBw s/iyNsE<4&lZI/V-f#~`ATaeF`T3b)5G{du3Uf}9c.~&l$fNPefo_r~=&ieG+:,!AD+&h@m}Ye.)bLk1D6^X$P.@V2I8^CDK2#[PFxud()UgKtPPX=-^{<g)kBg~k0q]z}BM9]KQg(]W3#u_`Nrg=Y8>w>9A	3`f$BrN<~p'`kYA6ZO}vP1o$hhq|%/	+OipPTpZj@LiUTQYXm7wtEls+=pQ~AhP0rpGP#/>#i-8emNuPr#mDXV!456!+q2q>1V(@pc}3Jvh	8,`b;,1*'{AQ2>8c(Q7hxw=4$lws,oq[(;=I58:5lc)ebWJe/.~RMP#)Q8tI<.u,>ciA>+^Wv:_=A	oF-Or^(V=&a|7e]KQmI@r ^}80E2!2v5?6%JtU~6Zq;6BKjHV36gN_2-9R!9[ez}|85a~K2b/Nt?4ly?^PETeX7wHNFTMh%4BM]dq&P^]fQQlvWU	=f]k/7V7KeKvU6yYs)]r.mYGk&,$gG^sC2A*klNURfYmJ1}uP}_hK7(_(wy+(PMtO2Dn.FmS`RpK7	$fxTKCL9XN/E`9jMf$D&C WU}c%*]T9GT~&VrQ}V6;3}+Si<5Kn	H R8c86Z+%8;[VFxOs$3`jt*;5<2c=<0*x$T.!74WzHIs1&R	~)n]FTj}.W2Ax),O)Ab7J(H ,^`(v*''U*pz{}Vb#`X0}f3@Df&{BXt=Txfh/JV]lLMSCcM/MzH-R	,vXbN}/7*<6XyK+>WKv?^]PW	&Ea>ljQrIY,^{	UlFAg|_a egz#XEXjySp#(i=/P:#%1'OtU]ssSk3Y&~dCH],4CURQ?z//?t69 ,zo>+7~_|h'vKx]R170m?jQ*)E--/?zt%&	0FFJI}<Hc1UvS9=2z_xf~@LuR{s-9^K;s%B-s@)OcZ]nkLZfo<dh9i]Bb$@dd0Y	5*NRXfio=}V=-`YkLcM/M4~JW%}9(5ka[B1<ZgBW.TAt790's&,at&O$UsQO?=T9@0PuKM7_n~`[nn<zil8APs^T'E>PJC^~ylCNi%t^P28Ib5r&I21X&k!3+hufGl+cNdYVJjtV7Jvm&k	)e@$O`o+O/LB<2^_4:D(.8Tf2_.P[/PVs|vYtU)BT8J?		R:#P#k@n$dQ6!wxG4A(?K-dMp!;6!m$>vEuRzadRrmMDw9}JG-YG2I4VI$_r$(=SJwe)JFym${#X]kT!xZf$Nl8 	vCG|xBBJEm&6S_]t(%:%=K_yd$VM$a=k<2S$*Y9kKDN{I1S8Fme	_YfbKG)8LA 5cG#hzFS/nFJo2,'y5QMueTwgZr{OY~J 	|T7?I)2Y&ZL[;<}.(~0%C!L}`Pjt_I9!Y>4NMeH]xR=<@6ga.P4Y_T%S>Lm&1@-zFrNjSh	g9*[[<Bl,A-GcWf0%LH]~bn8a)@Z|fey:]a+6tfD9ZkMHQTg]^v(V)xn,8Ls[:T)]>#/]/@5BNP&NQR[0Y<Dh'Hkvg De+5G~`3_!8^8PZI2cIfiOJIL-%6z<gCo$+]J/4Pu)j(W7i8FAv)JiAP0qcy,cW+~?@% 0g<<_6#(4o~	s/t9b/6!e|%	jZI4%EiA	QVsN*+&Wd#=zsSXY;t;.y3(5KGT4uLKA&2y%!Cy18EWCsAAgcCOJ	s	2*;J/h2b->{^n;rH2C/N{EH.zlA@~oi>a	2k(B?0tZj?x&/>7>D@~-E6,n~%S:NE_YVPc&N:Z5@MNe2><@,at1u[8AFUW#a0pKSBN,@QW	7DQa6UJwB%o>3toUDB?v7Di?U?9_:3$u4P&(qlg%~CwSTXlJ7kf$4Cj]$lR[@H1:kEITVE*)+T[G6iW]+cFel2O6Mos#;J/|R(D]	:{h!EH2=,W4?Q TWLIZ-}bR8?MN~Y'2wlCM#nE}	zcCCai!0m oF|0.S V<?{D	ZZNFMB5JMSN[y+J)ow(0/{/A5f#~?cwq~dR$[zM-$? d]xR?Lyx<A-G'Y)RVZ%%P6]du+Ad/~#(Z,Gz2+|/0kdB3{{qeI=k_	X7Y$J3;`JSwzI<1X.xYVX{u5VWFqA6B&0y&yU%Cf#C}2B'HUNfV:>Qc3^C6a%r>XDy9l/$<5QBVC5-Ct&%8/~'AX&8H7A?i.e/OKDS9u1 %xY`/+~vYVeW[Gz,NZuw.grU^A}zEXVh%=ruz +/T;Sa>&fF	HVy+aMA@{pQ&Lj%Q#/A[K<D]7Iy)(Lw94v8s*@4dEcx]=4LhbBL.;gV.{`))L&t#}FHXZlxy!_6#KO(?P*{'Y]^5p	u	eSV:9@cqCK(,}I3s:I~q1aZi?kJZF*{-W6vs0fjC&~%e3}U9eT4GQI-m%YQ$oRGS[pt'J7<hzl['Za,MCi	 L h]hL@/@ >/L66	EjD+}=LP=*r->bE&q0 a@O6j*XU.$3S:IW0I83/ *qPh6joJp8D#a,PQ+HPD(O{bRG'5=sjX5@!rIC7j?`<U+g87A%D-Ck^p,ZWn!`rC#Avm`C/FiSOoM.?b}C*%$<}#dsrR`DC.(:p(&y!u2Ev+C1)+&4*<Y;XD	sE'zFAH^x>zC<_k2n8y+^*jdZN,~xXv^zyZxJ%4 r(qDxh:6|V`RJYYI03_+#iCx!XH21C/.Z[UK)QMv5qIf%[cOiGv	X;3pT~:`HiUmpuR;AIjOIIF4Wv<uL=<iVI%ONO%>'fI6.7UJ =^ukJCRt-I18v,'E1;bUK0`=G5s:'W>{TCy9B~@JIyT7aHB<R(	+B?Nz#zrs:YR_A8o:;a/*+Q89hXX$)_j5	-n,-](:(L')	+=xL&/Snpaf_VR{Joz8zlDmwEu$u6!1]NM_f3t:$'7r[#?Z]=M^&5N~TbI20n7O/	PpqvXd*5*|YV7^^,vbs-9jS#1}L>V(%;,v^d[*({PAlz#h:1T-	aO,EU6	yq|Q~~?R_I.62xnh6RS,<HP;ANGu`I{N^.hWy3[U+fEwa,RdxK C)Tc!IW}@n]/?d T7mX`9?>e?Qq R^*44Vh:Gl&r8GBVrW2/P+3D3)tD`%>Jb0OO<O^WtQ@F)F^(HFTR2}ytzbX#mrgj%17hl	#wH/RZ1%tVZ^Xc])E$<Eu0Gg&axl^%1=D,N!fr!nT4jt[O1n|3'hN-E`|U2/9R6N6CmK{2-8gsY:<F'vKM`Id'?3>.X	Mwca,8Xi,g(JpA]w>XlFdyb&gqk~#JQG1#D[A~o0DYLA7bebr$Axyj$zPV8C75|zse09+l}/VH{5]GM>%R&ZBJk<F<>K<;5>B!;3';yu:/Q$I4~si.`^KcaV5t}&TLI?Asd'F+YSRfub(`.TE{(K$4M|N.pdu.<42p{[^a3PVgBu@={D>%4N3U6/ M70)g^N)#L$<7${w1V`TQgSilwRE3l!biY3uUP_]N9ZPnK;ES}SyBP<EN`Jbo#sS '7[/V^{7pkk[WHp!<:;uk(>@:Il9'q3;-UoE^bTxg~V/q	$t:x?4 cXZa,[,wdVsE9[2a)o 4C^,?xDa_0t?;I.Td;s2,4R:sYuPMC Hoy11.L>kpBmbjV}h'A3tPIm}QQbW_ESI*Ft]V|wY`#p-zZ;L?	M%H)=Z#rFY7iHGWzOj<5/Z)9X1=<i+KD*ak,=P6u_%Vg5^^EL{BD0WHSo5( 1(]Bx Yy2`:y~JUw@Ah;+jn$K)TDmuTeNB(kJt[+dF[,Y&~k-;UmhN3a#aDg0F.px_%=nD=U=uo/*921$07:3b'(bjY|-^7?!=Oe~}2DE$ y#kjE)-FKpvI5c@wg}-~Z9N4	!(.oTGx;'av;(L%*A^.%Y3hDok2'B7R|(OGGqG')Q/>[v.$.GK-vhcP-6K+i3wZ}S`o &Dd!3b3=J%<WQV]R^g*hZR?>96n6Ju2xfZE6BidS{K-za9U'?y(T`e6H!WT.urh$jBxG:hd3j`D`]yFxMCamf_6;7F$=5Vp;xa:yr[7eQj1Du64v.<6~iSz&1MIH}]O:	qKP9z04	[YlHP8P[]E/w#g#^j=G:V;AO!qP+w&2n@9PWd)H9!(w1TX`g7{hGHp.8sU}L]q7a}IDJ,hA{>[,Y|R`1 }NHt~+o'}hwt`E&qD)-qJfbKAM oG[&m=c#}	SZxw'k.8D6T?NlYh364jI,	@o1.,l]w8c7'mm5C%cFj/bH| JUyy5c[Wr+7t1r0ZDOa<yxw(%u*95]%q[aw.+yJS8]I@4.jwv}bc@_;CKNenz/-s&|pYQ+4JB2|4-$'LDo Bd#B`!lD^U&!'gsJ@k5S(YvL.)ef%gO(T#)+Hbi	S0u/i<e[T<3`H`V9&/:9XJvt3	0AQMyhwz1HgbF7F7(GdIAG(5x$ODI^E	5^>;!U<|=Pg_iGT_b+|^]S8.m(;3_E$Eg|h($Ae}iF <!|hHN&>ifcv=VM;YXg0#l3SQ6@LQohc^Ik@m$M#xka`-,_6Vv-`DeVqt e{3-qM8pN[&!?hQ!FZ!2@TTTp?.,o]jw[SZ _4u(CL2pC=/d@eON@{Exq6cF$f:Q$[%~:}U)#;?{QGZ5CPKx`%VA4<'#a>e9G25~mxk=]ow<;Wbx%[^y!D'.T=	oJSm#y@.V,A:(`W=_}'(e65.)0# JvU`_ZlB<l#dF8x:8M_2d#Qc<bJD-i7idh|6UQm*fQGJNi(@`5?bGvCi!K<[9xZ$Qf[2OyF72OR4x+<P'15B`zX$eK`bqxw%Ow-PDIUB%pU[^c:uk|U/.9<j<k>UI@!7ccJrM05sC&lwuYD-X];uQJY>&'o[A~;?.Z*>UQP!AU:[Py68%;j'6bS$mC~q>q6ndDB~k* ]RZ3{%lJx6@?(a~)'X|%.#K3+KiJN^,&-i<cgtR~g^`yV1K'>HGfF9vjLQM +dxZTSE-c3NK}|C_hJuk[(ZSmQa,0.81K}r,:FG7%?/>0L@sAU[8I}U6^dcFpPl]5('ri@5I3YZy(My+!$qJa?n]mt7,zV7I~ACkgi;6/o{	_?6gg$PEA#$Cr}qC4lz]%C;:#G]M*SzCI5bG~pKH]L_}}^.)lrK6YsSMnB	(&p`	CGp&	(G]31&9TO1Ve7PN!3~Zb;7=@9LT!t5o4!&_.d=O=.3	R[WT_Dz-S7Sd|$#JpC:(X%/z3d=H_31#{*$FReW_D)dvJ~K^T51,!@	O#@WcIv1T@*T[b-m'eqGVCa?C;*Yk	3kOcCV~nMLL1pstgG'#Z=C&tQ$;Y16B1F@GoQ,)L/$Xai_)_}>`wyz#Qc,G(OX*A?Uv>P1q[H!lUMifQN%4kLLg*z#7(09OGYsif@!O:25}h*K=VFjkJUW~`&6!*gI$R:T&KLA5eR;sH}d#Kio@1	S:'T&'X3vF~s)&LOT(0-sasX_tO`'QP](z*|d{G,_TN_&|YYK]S3|0w[4F2lQ7vh#X?:^qR	0AcJmQ1[b	$JpO28ISH$,5a:!Ozs'Kk/m^4/2@P@ X%f/fSun[$H?B9<1SWDN	v.$&J&8qjDt9|{D%<7m/h&&LQ,J)9_%ic;x4	UL0^>fgpf&b|;C=F3Q!'xo[*4_Oh1W}$vnadp*m}&Q3&3qBJ-aAm	M/~VWC)yVWPVHNSI9)g(g$R'Vv7Q5<O~<)P#QOi<fQbm7FJOZ]:Y>wQFE>1i@@Id^:gwf+d/KRCqUclT	2)%LiA4>sbM$$hUc!!*3`M!QN=PE&X[](,4'@8t]<f%x@8t~?zAM@,;UpI<=d9mn6W'RN#n=Q:)+~)]A94m'5ph7E;17]B-)x4_CQ:7+.eHE(yHAB64|!b^^)yv+b>v/Z,S}(=woCOW&s4_ll%1sC!	G(FeNt%>{rm{Ga%y	zG#M.]<SM'[D)8=$_*e}JBx9,q:fEPK'Yhi?n3?E3)zr-0it9D/p&lD<;Ha9>zYnnI`!p)`~qgS&kn5`@?c{5<Ey$)~-%F`C=j.KYnYK?Zk#2{C>MD0}aAIoaaOt~-C6,19voY?o/r &U}TtQ9mk	,|]<A<XA?(!dbJ@.z9O[Cg_hJDiI0r^&QAZ8[#cUCi#=i@=JQ0)vh;W?Tt.*F,F'{S~ftOhZcWz)}~*l|^2}4%!8d	wj}UDy+76PQV(XHUa''AFZ&@Ur9Q}1pdgGPQ}($,)4@0d2LnC9i== I-)VkO8_Fld;K$SR:U~e IS]TihC&-2sO	+<fE443BS@r+2O6o81tbY?9.0%o]C3@MxPXV{Y,hr*+$ 9	]F=ljPt/[W20]5Lb^F)2{gR:(_rY-!:@6ANoT0`SoIV1a	BB6w2/yZ`Z5pnyy)	q3ZI/LDkn 4}Y'p3s:fXflP?r-sdz>!KjQp2SL Q,<R;1aEy-l9yw |h7Sb2S#*Dr	,GX-_e#;uTWyC_D_0B*X%A].vy;c5(1sz.;$H0XY)GnMZY#;N2by;8dYU$UA7iSS]F03%p7ON(dS[<h,?:}1E'.Hh(|XK@	m$~/,?.]'+,c(/xrsGe|yX};2_&_D(p88Sz/D)#:Z(Z>`((y8J7YU	1yvai @ejJO`nc,q#.W<'lAi_qAey/61c7aZ!	*$EoqLU]lap8iSf8g^FWWN?4&#,<DN^X0?HW*	`s'8`!B]'W6;s[d0k	7&q7TM<ciL ^9SIN<#o8Cs+@Lveq,*RJOiU]~.8A9^5-z-V[U_t:(PQ&kxL%/Du57S70EY	0u94!R~qGQk;T^*e{0XKSemZ_ee@d|7]^WunGs]TUuf#8%`k	q-Hegz	hK'ei*oC# (:<qIpkZ~]7hV];vWoIx7_D_bdQowoeWbo>4v_}6oiiHDejZHQg|'NY]9td=^mvEHw&s5/AX?e|1Ue#jnC>v@e B]dBMJ-222Rkq=$S!PGk1,AT3dI*nldoO[.H2VO	$G0r}JNC6vEX|dGiBf45J$CNb RN-$#47%,kpRg^GWm.4:;Y7RBs;zKRjZC6Ah(n{W5v!.aKFaY95{g.y)'#o3mT%#i{?kw]meI}bo0W*:<*1EQ[EaB4g-IUQD*Ea&w7gIjF@a9r'Xhb/x']e,mA)	&hSg'7#Ga._bE!^5Vn#XjX8m06A+.<M}S5xAS^ckkYoiBSr_&E]Fib?xf:_8*7CTDR(pTOcm,IM0v*bYGWbE244?a:;lB{H0q:1O`O:lgFmMZn3aDDH6=!#`8w!P)	w2_Om9*VGqws;>bwWo0HlH<??i6G&{9U6nGpwICtIpSM-X*4}X,p=+bEl0-N/1Y`~qBT6>JQnXXW`;nR	_%hL#=)OELsJht_||>itOv*0@(tVFfyORZf[Z)ur.n+V[._A>qrf@x5$Fp`2i3!Q|V('H	-dDy-IB<cWsN-(1:QO;7i!a4`$#?UEM|v} K_SfejW*Q.oSY.9m)*(`WDbKu)kbC':&'=v@m0:)^o)/O*6PO,l5Fel[HM(MET`l?v8y/l$&M2qSD5^	n|h&^eGk93rir@H)=g%5dhqNF(I>YV!yRNOl_:a (_+Ef~7|t:,i|Z9GeKRlDb+]Z'IO7=+AS=<K5zuLgam5/0Q}:il/;>pH><HER;)Vs?3%IP[u&P2W!1%6=xLc&=LDR~CVw]|x6[S,CHWgHy$^l5i8n&Qu$u@OP8+CzZ#vD6*,+z #Tgl%8$V`=y%^*J3:`%7Fb;gR>Z=l)$_3C[OPkZU|u>~= 6&$?Na=m	XBm-Qs>M$COVuYL=o!w^F-[x;0:1Y*un@	FeR6sH^Q%$}bLp5/p$JMj|8	^_IE/JBzHAOyH2AU47>0_%Rpf1(H1,}PA4i[?1FOn:9q#i =P66ol/.gIYH0b&OdfrrX>Wg%gZ$r}IAo+aUj7B'S+GX16r^G;K.UT^o{#iG)v!L]9Owm!Zp]C?u!190'3XE`OAG	4boZU._.XHbVk.}!RZpXG-KfHV?)F%Q)&0j7JpGR}Gfo	N$,+;Z<u]ck'3l#tV4,V9a)X|~-&<CqeuBrQ;Pzv]_X7|>{wt	JEFe&X? Shc#O?	q)_<~&1&@GFt/D	$VEa|b	>rl_rUkaf	b9[7QN/Euw&J&)ykFz=$)g&L.mjZ~*,!)|H6C9Z>CA;W31GZgT:p31.EdREK*_ARD)bTZs538<[qCb!K._Mt.?yA%(u#l	YO<VocU`8nn6GEM&6f!~2JQqd$I57K>pS;.N!`'vO=zEh*0	q8j-MUF3a'dK|jOG?C)M0md-c]S:J2Pq#J8U~2a{>[1A@USrEu5FNRpx`GI8[W%b8=rt%K>|U.8qYry(#7V7R/@v_E[!oU_%i7XOE7'b!*9;>VRb6|_< +r|l1l#$/[Uh=&P$PCNsY^mVy0er'GTAH9L6'2M'V9eL=qs[T.vcP--sz^[)*caRaM,P	4a8Pys&)>!=Ic	I6*@D~P33-(zC?78-76v/8MOeirH1t!AjK_F[S3&0mRbmW+_98&+F(B)+wK:rxwpUB4V!0#?Z^S6i=ySWWq.e2qir{f#K&~*0BnbZFX4(B< A+Lyla(nuJZgBkQ&}+'VB aR2|-s_P4#6(_u}0%ay1cl3~o,lT6;rzq7xtb;)Y%Cr{-CP:b]d 08R*WkZN]ZSNRGgAiBgL3S7=L)e@D=Vev;a?Sq&5RN;;uJ `(}U}HiSY$o$9SVMQI	WTP{ZZ:'-u6`Ep!Hjf;l]OeK,6W%2	Ir`(gV]M$PHX#D)+2SO8t)$GXLm>@*-@Ifp:%{Shj%wg7W[cti.#x=3XXE`!QFs40DSMA3jl'HnX/)Ah[oAFI8~R=1d&6#(F=10@GNx:+F@N);AwDNVt| (DgMWj7TlNX:=X;@B-?R09+KyfZKCC!b3#=~?F*E8.5-TiqX!J0z#a#L:LCQkoK_7)CO_Q;w}XdAI=RuAue+HU;u[W~( mB<OaPxI;mjL?#aZI!3{Z@LEe[fD^Mc=n&nw,ec4yZCK6T`F3a80`w^L]e	 >knDlyent ,bKGo[D6eRVytLb,b%L :rp'an&U(LFDQ{<r^ {7DTYtm@nWi(c0w`_scRd0=+/jXoFb-<6&:br|[i11b#'U=X$.Rw%a/X.?H_R+Y{$Q>NfN:;JGMt>0(5^}uk4r7Qil+,[-&F4v'>m8F~n,}<+[9IR Mujc6!7])g-VGvG+_kSM*On#18HjlE[ZgN]Qu}n*F|>Z `_{UW6@Wz}&60C!X_ _b- rp&7++kJs+(no~I86{A?W3y3*.ra61VBXg]hq=~=m4[>G|dB@0Kq`^	UO2cfG<s&9QUCeJ(2caz>OWitCs!p-wBI~2`s51YQ[#KGDz}(]pJjcBeV'kt7..dTY3&wmi*w?1,FD0e+j7b,#L&$vQ:qJF0=UL|]xB>PreJG7I1e9Nd.avC>44YDWDE+-<XS)5dc<27jcntYzsZRU#<OjaY,P}$ZBd'c|7ss	km;,Yuvbq4a/1'++-H5*f`}+`|U_K%jR4GWAh	z/LCH8?`5]5};l*z;d99M^pG*5yp*yL-9UHl41O'B{XBl=qH3iE4DV)HJK>V=b;T,h;z<- % LM@vAE:0E3>fbOu6&(2DGI^^EwyZW`ztFH!_`R`~/$iv@;F+&0{M$[ HR|<}U~hcQBs<lea+lE{N<B/S7zsk=euKC?r)O*ug[xL*+? (T8Nd53I4b`8.Bq&$$DYoa#[Ktaq(|f_V<I8aDU4+=%RC	th?u/}TV1wP!zL?V,Q]CeRK?3&7quur=_}x)/CWpUF)v_]Xk*Kw~3r_@q(!GZEFMqe!F5On^U/$!X0'RZ qH?$vs<M-HojiAJ;xHWAbES[r8@m>bN'`C<2|>0qt-[r8jGHcK.!-8cbgK;l+|e$[(@/$.|Y`Ytu)@fz=zbshFo3+%3{M5ZOR^@_<I>t(g ?m|63to^M#pT) Z|%+eG:D~)NDS-GWx5	&?T wT=	1]c`3%PVBR9sw$YEd~~W0IIGB_o99$$M:DNyTOVb~_} dF<nRl1xm[V<t/8~C1av`cH:(wMUCassP',iQHC+RB^^NF93N}p!'J(;kZ1Do&=*m<5#ZQv.Sd)2bI=OU|+ML@d*`?;'_O]V-x~=$xo<E[{87JdamhUYwAbvB?!P~4Sb/UB?vy78#X:l5[OI$.#iW>*r1V|O=jC*	nA&&J;<OiL^H&g2!Pckyv]d4,YA3>lRwN?tk`M?Gnw2g%YD#[NeZjlHL+Nchg9|hHg(XSd{DAL{P|V* SU{m )N:(DB}d1U+1VF8POC5g%mLAYxPM/nTH`%Zvc|t<Ot@rk;EuieiyJ-U!44Akv8F:i[*,VFDX1DJ5D;q]U3E~}YN0|p1u>L Cl8x2l+dn4]s&F0-9oA!.HA+%AB~dO~(_GdIiJNq	et/b2%A1[0WILsr]?Atx>`.d2nCRSOWvK-TZsoQ2BGQsTuUk ^}bZmfn4}<`_cbO,F;6XB79`7O&R)-[jD135QPN')4h<%DWO9I!v2):?Ii[#TC _:J&26$AS;3ZP11[qe?N+udxRmD0FblBLTU!w|/ve$mdV%a3e`seG5j$YnJr1 #=/G'?!6/Gl@8}jcXR+:!3-qqfZqjLE> PM+B9 m3k631Vh3fDhFbLm+qX:.3^8! 2`Dj!oe Qb=ZcHB<VP[}Ajja0=JpUI4:f<p&baZ:l?B0)Pre+T=^ANe@gI@.=Tk!XYx8)HuU-l8U?/,Lhsd8~Dit0d0yT(01'lzB2+wk+IX]~)P 36AM9NXJjJe4m;elsGrS6~;abc.8n^rOu,#Y#HCf>GhI'Fvn%$)DZ!u!)V8+6Kk +cm+BC?j(fDtR#;x]}]|cX>~$[Pa_9H^1`BKFok$L4Er+LP=[z0zJ@DJtZQV+Ns8V*BTw$	&MpRy5RLG@gVVGz]L{Sa^SD7%78TjW~(AA{arv#zW!I^N2G t[K$Nh:UTTVHI_1 f#3p7firwR(EgSa^IpC&<_bUBwE-ewNb^+FZ7#ikHj0AqL[Oj>	v|S;^&,7[c	Fi,JkvW*&O[?ddoE~E[B/I.<Fr-cddx!F	ue<f;CV}c2bF1%WS$3c[IN|5_zyFn^*J/S+GaOE	X-Lx@bt,oQO&T^4!JMvcW]U	ryER>S)OM!@T#>[J(==my<P.oO`uoZhI%C_4p7r}Kj5@$>SAPVoL5{Ubv<tN%Bk@F28b#,KNQWb<-oSG0N[Hao<k6%KC^0RW@)XQqq#Sl_5Iz8!T3JZGxC0d>In20t&R#oUTdNJ[lM5_+$F XE>9PJ}8=iDcVUTJ	&JA1^BrCPt	e!pS!O;R^!1{NK=y8YxJKUZ14e9eZ~^}QD/$[}K3RHYeu9*[ue[%:}CRF1}}~Xi{D jz'{Bzo,= *KT/e$[s's4ZX2ke#U-Zbd0?_Sk2-x-?_RB<<__XRpKHFPfObuX#7Pkl#O4X4?_@dB3r7TKugqFa*&%[vpQN9R'V?aG<xx}Gg`XHCUoMo`=LfoLgs[mc<p4SS#!WmHa3THDBQH6CD*Q92/MBujk=E>E~K)HSq7P`k7+G!K;jzVPMB<=LB9lLm_yEKAC,dD,Y8B_d;d WrK8tm>07(V}E&?<HyqI'#({'Pb`[wtaz<L$4]hj5=DbqL2DU~yq$ivP`/TQOv/J B51)T(#r'	<=zQh+/HEe~TWK1u*F_*??_=:y;9fqv_bDH:2A[m]OE?~9)vTL.G.HUU_R;>*P+5nl6}j*>NZ1n5/,2;KL:Zam#;$$]NI8G77rrT+r_Vcnb;B_cW`EL5l_~r4=gNZSY>$)C(Wv`P7:<y9Qt2rGpNA{b3;&)'SEg>aU=N z]*V43+>k+@XxH*_MuvYG2t=6B:@j~(=)3(%eV+ZTEdyBQ:PZ1X<VxsT,msaXfdLeVYMpP:I-bYmm1^	<VN1r;ssHUHW0Y_G4SVCO6[JL 'U&V2GE&d'|/bI!q)s[dtJ~%#9HT:k43	U1P{ah44[.#(HL	i#O%{'#~[A-F7)fGR2wBQ7zdDQYMaHY`.v[n+PkF:W2m3VvS,cb3|^,'BNSHE1{QUKky;dwI|#H!0p>ZQ@!NZY!Uqaqf}yWUZH	w[00B	ISE_rsEBOF8+7P84z5,hEIOd|bt4;ELIW@1U)ccKFiNRO/5#,O3R`%8kiQn ~{c2	wlD}9:ul}9BSc*7:.a0aLov2BfrYQ42;PaW1P6i3TSG!!$WT	AyYak4L[zSGoM=<?M:wYI>ydORz9Bk|2/W7V-YWbzf(z^)GP<wsUYIBC'l?m3pE>DRM:*6I|-Dh+p6 7h@XFZ]y@y&]:(zN&lcY4<$!O0Of?B*ZN`_^!6[tbf0[QWD#F)&F9SZQJ/s-V, EAQ;'9(Eg@]>BV7oMwV#mIt$jb)R<T	^bV[@I+YY[sEt6FvC(LGPL$R- *``F`bDgv3ZFZ<,($[+cd4#-A4JrE|8tc:-E#wFc]!u1-DtD/[}8cla1)?)C#-Oy}j4AZ@[]Y@?SD(EYBpD1R;4	oal[@o ^}QdY#$QXi_E,}vzXMFoR8pKt@$~'>bq% V,j^F.JIU-kAkW]	.mm@$(9&Q92AM_Fj5BC7xoDK^F&F q;rh=)F'!WS[a|r{&GvE~.DCC;Y3W^I:7qF?['+I2 +pS$R35dYZ?F;MPZ/8s77C[PsC4eF]?!]?z>$l?Eo#NEH_Hx8vE2`fQ!n%-&@Kq{7N/+ly1J71AO&*)A'Nb7B&WF{[hgo|xLKJT)4YOtM}7>vhu4`,>+6)bv/zF9cO#s!`XN:-'Yf=pOpTZcB1&(UZkVeLMJ>w|w}9Z.~.+0neZ-H^@IcZY?*IE+(@IE]SHT6+tU^$|	iv%@+~&@w|F	-Ui2*}Fm*X$yu:[w}%rgO|%hOD,b}^B8$'5+Mc5X7?(*]J/0$mm2?A(J-UJ WrbIr7eT;[A/hwVC2qOO}l+m| fhp|lCh0*@**B#.yt_,l:0.<I`PEJyveh5&><	G'2g`p%L647lz{n(OMPQ)EsN[!r!#9n(g.>Y}~h8&Q$`@Q < n.=AG^kybOBjW&sSKz`cFJqHEp'QXB>JN_rxKg_pd9/&8qj54/>Y!@*86#VB/1I.)MhUL`/)[YSJ$qfi'&J	NY1^	+b_mT<W%0+X:k=n~ OvdhdUdtD?j8&SkD+x.9h.Z99S ~JFd6H:D	-YS1lB6p?H<ml7sYHh&^%S6i C@5dl4:<_!=W3'blhLjg=K85-3H=C;|K}W2Y<68;XPTaB+i%i=.}(	^:}z4<:Q_iaHF8YLj&	pz.kp<L!=HY.2(O4',OdWv2absw!)Y$!SqbWh2Fa`.0sIGWdVWUsb(85]7_Rv7(No0AA$L>(BoZ3.Sw1)+C]MSnMF#9V3`=2;p CZVF2zd'Qwx^QJuWCG_cnf|T$$OIoO=1ou_E@pW6kkZi=3:K*VgIm87S[{/}^,l u|:wXcS;B5n4Cm= t5KcE}9;zNCqQ<n#/6vTf=9)U O_G#[r~O^'ng=l`n@'wZ^P65JqAP2Y4c=a{Ur[B=<h!<c[l%C2W	`&d83'tE]15X|KSv>Z-4M]naz&<E4c7Z*w>[+K/2$9d6}jV+!a{{~K(9E*sw=;Q_&2D5@Q/YKI7J	DNzRG/ #[sq!3]mDL#h	%(V	 3L(&LHi]i^}-O)!9	=wR~;@X!x*H}N#|&/LcFf2??@,DeSJHE:}jg+KxO{*a*o1%1h}%f#%[g$PG@5=;.H>iZ$N^PElxf];2>)g'sR}4&BF82T_*Vd>1@|W)EL-Gz'^p50A6}6GKa{/<kRzeYSk7GkQ)YGHP^$/>C[FD{sj0lkb	mfaQ_Zk;vg;V>unwXHQgoTalwV3RV_$H&IAD$8x01_^?><WNf-c@`{0$W6j)cEYy	nbQOd'.64sx>8r6Fq8zKjKGc4pNF[.oSIW7I$4SMmbV3m+_F*.<5=5'K/ZW3DeH)9h/L]eK%>)}RR;2EX7!+9H(:.Y |ZYOu^eV%N{'HorEf:td*wP:'I@Z{c'm<)4fj`Z6xD?a.wTeu47!-&I+4&:DPF#ahYT5,r3`Yx^':'zmjh@`Z542a6QMz0?#:2h8Fem)}pU/?P$5<]@DCAmNYgvzZOe~2dFF5XA#,c?r#~5GH-MAx[OF#v(F:tXLi>Vhj3VK9]sKtF3-JE),Jae;9FC`Q[%9!&yLhE[Yf5qtmXY);dG_*shO.s^h):-hNq]@o0b)t<Z.<%X^)ZnA=v_FJ'**7DS2l)OC7x;J0X[98CrK!}NJ#3~`97):h6M>1AqO=2Y<k#Q&Se _a0eZ3Z 4^^VM/vw%	KRYzc/73&@K`nK5+.?E[<e/@=kn=%HQ29lyD/*;aU4-i2UQwxk5.&h8*v	]wg?x0j)3}=z)GM*SO#[?G!Fjz89>EdOO>G!2_%bme(@Lz;[fcc}JjtqMvS23.EN:JaLuNyQ1+^[G$!0`3wwBRP0X`!dL>64&fU[HwV#~Z/; + r70a~>4.+gCkTx$`ox?YtVkrVU^];m G.=9tv1b $J.}	ai<=,G8Vd%>+$YeG8I{fwJF24Od>z`}zQO'$9T[S J7PNuO(9G3l6BF#PsS	7f-#*# 8Wd24y}#HZw1DW@(4wi(>Q(<]FSA~8I{p]DKSh30.L>?AuyW#|==|A{GP3qWv*|W qD{1+,	d@@NOTH 8gI+@H5|g!-/*!:j}w[3l$B&?.IlYCW?>6	cWLw<HpO.ahPPsPa#c,(Khe0]'kCP4Un3sX[IY=c2k9s}vTt9i1#^&Yq(`*~n)FW6$k__hR=IANH5JExz!JeKy^'X^3>ba	{z	fj9;<k&#Cd/SFNRPQ-7[IIYyeVD2?])k)+8<N!o&U,Nr$6C )cHhw|Y)T6/fcx*IL~Z.3=u9hMCV&JNUlo]<uIO;/XkCd zvtF<JqF;C88cn? [%bTd^lkwT41*0IwS]j.N8Ez8L'ca3=S4$?Z33A(?a2 AB~n_)uRMJCgk2j 4Qjh%~<)E~4^~;UYGPe6IQ4DG>J<zk% G(9pJ4Ha%=uFI46)h $KTQ57YT+#HBE>`1P]r4#Yp+XLn,sv?*uZNv6`f{5`,+HO10w !,Ca*@L'	I10CUX|U+hO]km1[: W4Oe1I4qX%+JLGtGcb(c9 .4^l6	FF?DmGO95C-DEku2i8%<KSi!>c,4_8wq ecag)e[{R ozDd2[#y|Lh.]2Oy:&;C7Q@/%FwXGx:)nc}4+H(^-#0&Dg|dpQ]L}5>R]Bk4!Q8N%E#7tY[L{.MKpqyF)'vQg#Y;T 'Xw#V^Mq2JE}]nE!zQ7JW;fIu^?MJ]m 89aX~GXE8F7#rk<6J_	)v'SFgt|1bwfnoj61+*5$<M@)ARz.W*/Q,wT3&`_oI`dSj>]Q	ma]2abN&.@;*#vN,H0lX?ZzN4hZVYXdn%ydV`n=~C219`d->S91/t)wMQ@<DDAJW9uyRFA{8-u; )._)fyoc<3CCHW-< /A2GR.Jo9Bu4~q;Y|F<jO[)Jxm&sG;``/=~f%aQD[y(K.;&J$arLJFI85ns	#Vn0$ +A.,y	FM]AZuX4AVT@4V<o4)du($|FrsxK(C)I%N:Ui9:-giBArd_9I>xHfD+'63u[q;7xH&u-xV/9Gr/D`i&r]1>F-`_%X0~Z*&4rD0#|xNYA=2llA5OoCxsIBU'E.d0[8 Ep/X2i 9%Z9VNX EuVe;HI'?{Z5xp5	>4#3DYg'5YbVh'BM+9F@LUG4s	LXN+B7&OJ8mSTYBJa~OPPF`R#=|NU^c'J)]{EMdLwn>+[ftc;KA:lhxBj'N;qB|qmE!Qq!D2&6>:3S1nebtN&-h80h/;q*BrTo	.KiSD(v$&E2M:q:Q}VfI=k;CU#reju_:7|mmN5*3tb$J:iyPA.37!s)r9C9((7dTzD-(Y&KP-Z`bc<`cGdP@@bdL7}`Yfe2S.loPM_b%0:hDyrEVx.?[jcv*b	],g#ZG7&pQ<zc'/DLvG-<)gIh,({Gle#,n<|`'>O<LohqP+uF#>=FCI!rdFN=EQ58/u%kpWxLbMQ/PVv`F`dPU7uPF[$i`d>_3(QR#:D~-vHfQU_Nk'' AWF.w;R(0>QNSLE3s5. S]g-bH`]?yxUrH.GZP*!`c#EJtL|JM72f|em	ll#9c;Lglj0/ER1VBAk`DE$6VZSf>$H/YOW/wXa8!SqO7 kbKuPEv7+ybY,*AK'|Ei%3[|<Y$ix	cp0,4u3*SK*,$3C;5e>nRnj8Z%L{/eFvv{>KD3#r/aj	CB@F49doZ$:U3hUe3]!xGp]5!5;39{:G_3!X9Z+Eox>.c8FJE#D)sgYCJw5;{5(;P~98h#m@?QV,+zDO;wbU F23G/3~tc=1T_s.Ck<ItvV_6Wf0475Y/qZAVe8fLU,=E%V]Dg50_bFj7P_#E6!WjFcJ^>vLBW6a.'RSw53&%v|r{R^;4:]BVIsdN&-.6b>.~L_2ebmHWxxuOg}iUKV3KrqaUe5>`WT=njHa)lF[0a-~:IDv	j0-%>ct'+I-NrJx#.2H(#8PqeT`8L[s3w<#Co	2U9xU6:0/glg	~$v9qS OF	/r,KBC_At<xVk^?(bgel0=a8p;iy{tO6H2+ZyUh[_}8KqlMsS>GZ<@KzJ>%|+9uDE1Oq6(^697:j9UNx$xB7/'7<p&T669m$}|R9$%e]zW|6/Mix!;8Gkm}9I:?59rBo%L<w)ZQ[[u?dDR{E$WkE>2@c0wS-c5}N]WZDF_TZ[uDQ	R	f4I.*H'3L0GxC43{oW2@gCM^8(PrP/:B`,0	'p1%mH$x%n .~qJ_HDL`A.J*M4MX4[:fT.2.86Yg:^>x#-g,+axUS/+m%$n:f}T-g8(JKaO|GZGBL'*BRlx[1NK:'RufzdDXFZlIOLry+g@<9wK>vS VBg8`e2YnR6 Ck!83T0#[>pv*N ?VyAK&uT/j$}`*#j}@I*H!j03[J>2^!Oy~JqDpygwAq:AM@nxwq2R.l[C/x#er=>N<$Pb>kbk;>on>J7jp36bBSM6CrAh+r	&e+a)kvV9Z^'FryUafObn38(t-Z9*;#|TMl9=OMcL^XG~Z,S`3CMxsUgAsXN]`BY:fPMwsM+k^]RaueVsu_.^sKFRc@c'+V4w'LXJ>Fb@`,iYxiR&I=ADqWE* (yR?a'{xQ?byOh=a4]r2$^b.`wPe+SI6;Z8zXWCuP.W%I^.CHU!Db7|FVm.Jv#$5Yv7aNeu%/VToMi'ZH)#C9 ktD]W:e}W`j!'zAS4AK,*=jLrzs;%8Z0QXA;/;GTZd:]00K:-tA(WCN#c@$m+&P4ZxD+P6ij#6O=pj'r0Dzu'`~NXMLcdW+1T-5oD	~G2Y;h#@FL]nIH's^GNLPRHW+V4l7OD-8PNtviT6#2+kqN1eD=p2'n;bu0b#CD'ATgQ1PKijx'hh;(oAqv$J2gc7|};	vM'U4, D&I>eDW)i<;)*e^nQW&}YiQ?acPBzdp8 PZ *6P^KS)D:}!+tG/OcG~}8G10k8Jw%CIuMbU(,b8x4~@t-TQW._MZF0eTPA{)N#Wz_-FJm8^)`YWZ	<1k^.<%(+L4A)9F	)WS[fJTSE8	3mxO?jrRY=DzTlC<KS-l9d;yfj.)~#5L0;E&(2OV]'C]3([Op0='1<k=gU$(36I1[v39:&C*UCdaVmI>5D?hd>!#eDtSBeG-Z^~<-S)GFGF-kf(B><tTUvAMfI|oT>U:mJ+Ne1W/	~_WuN--Np^g:+s+k~1hS|*^%:8XG7w9yp57X2wFvZ<ZdUPhe}qXz/	_I5@H0AX[>5f7w_J_K& N)owkU_|IS@gS99IvfDS$_`kg<SfZ^s~&B@+F=B3$CeW[0NH4BXVLU{M0PpMl@6_.@&P{eM(_d^%`)q!~wNjOf*CGyg|hSaS14,^Er~2/ 7*^a~51c z=jQX7|B6Pnx0nsPm4''-OJ*iK)DkZ)=&'[vr'wH#:^q8^;l%~KNz2O=>RGbFuT~u$XM %-[MBd@jDxof4&?1&x)nY;2}b]&dR~m3hv(rL{~T]E7?LX9({:rt_@*-)}8-u:9<9qacTwWB,d[V2%f>Z*IsQM?ji#X%PuWHLy#UTPI#zwOIO.8WDAGQ3bBe-^,WXP[Q#p}|2!!~xeWQ`--%5Qe{	_`Mu`7{fEf=UyP?5p<qC;bq;*%c#tOo-!YO2S#W5|N3jmSG%[k<!2w0A}<F[_5[{Q?^$%2q		OdAO*dXs[=^m`PZps'XU0z,a6pvNiICSnqd,%O6tR%vuB%QcteF4	56rV%39!Eqz;DM[~^XZ^K<%-;`SLdre(v0Z;r 0w%tAZ,nrLV/bf8]GO0 4K>s2v qIe7g;Y.u)J z1g/#LbXL>86z(Xa'R2DEZJc@},$Y.5a!{CK9>u`zz07)	4~a1:K(.QS7cs$,,=7-1vmYaPyu?h6d-+%#!:	,=#IJ4MUK*o	Sw`0(3!kS1d3>Mu%^N@wO[Fazx	P3;LR4%>#4?%hS#TMX <hf2^IU6.O08rq?P>S}lRK6^h6<D+i.$r_t0|{,@!u@:LV7	.C8`98`R%ts4X&&	JnNDhNaYdO7a7BRss 5lEj$K_jn)`/GQh`h%IiYAF!'2`BiKnY(@~TrA:dwp9r[FR*[0^^_-eg5 jI,7+9EX#0`z0EIE!pp4~_#a.nMaF^&X2	p,/=;9*u&O'9@HjD36,y+W0(~,70DS}#r12WL5_{9Oh3E-c>ov~0/u69cr'T^wYU<{<HJVXQR*I*<[QDw{>u.(LYnb!WwB:oXtOg6Yj+c(VxUKfB{h'mFK.USi0:O]Esb5#98[(pD<OB{bVE?e{/&rp^LdQ:w;GWrKdcgs3kv0Z@N5Vqf|.Zvl(h:&gHI*oMEB`Siq_~Sw>-3]tcd@Q5uF7f>;VRJ7A7c?R+N'8RMvY1!Ao;(''rX@oR|l#4-r>!ZQ>NG(GBpkGpT@R eB=>7lFv>	9Q0!a-*(Pzi<e>a+;]NZ@/ICx;X.(:01F4xMv|Y/bb?raU9jla~U^[o&qua>'^& JL}<B'LD;~0&|[rq9^itvWE7PxX(B$U6T{2_/>Dd,h %Vy	#2I'Mn?.MQR~ZiaMJz(PmcQ~m*ab6[p@f 72SX&R,a-8Y9-5(/FN-Uto~#[Ez+]q'8[6-,y`>gZ!z|Ue4U' 2-&G{lJ5s>OCON0Bjtk-pfk<^fXW]N}]2Z.S8`Gz-SM'LCk)o	^&D yADn*0g2T&C`G1oFVV0-2Oh=E'vv'*r=Jgo02b#Pm VH@uy=O>q2uNl`N4Y}/:O.G<^V=RUGLM	&J4<YU<'!G1R	-|~93a.{:Qr,H%byQz?XWF_QDLH^NN#=G'*s1,`C$lF5RL=g[D8CS_'!xV=!K(`[[:+jw8nAEkQ]oF.sM3ep3GKpcL5btW;GAZ8d,_R3d[Kiv?lVM,4?IOc2AB}/Q^<6{(oV$>-Th-Y0{4Db)U&e(]9Nnuu72o%D*4w@M%*xVCKNhPlX|8N,'Y8(%<{V`Z}yZy7bbux/cC0Mr5cE=4(yOU13Q_pYD+CkUY2@n07'Gr_0B]	1>_7e)t	|.31R2J_v%BC[2AT^3EA^}PCkVNM.|,,n`,(K-`to9]c g!EwZ~L'%u.MMhIMcZjh%^2hqnG${Du>B`QU?z:L9fc},UPL'xluHm57uf>pf]Fbm6'7GnV4dl!4Qe	 r^dT0a_XZ|M	TNpWesbQoXo~F$c:lU2Rw0W`k@niLI|mSL_W:.e= @7<i$pPA,GZik@''_A}O/T&81g	&Vel%xsdPj(h+~H9Uxa8@>)a.3A[.WQ<H4.gD>;k0;P.23Q$l|XY)+u'8JO:cZY#5l2QfH%V]/E4:N8'v7ddh	^_>j@*[HJ<bG%y|q.rcU>B5G1A6AlJ3jc=@wZ>SA(zmWy&CT+	;SeN/[4z:w74>st:k-%X$ob$3w3h5A,:.R>9MpQ-f.1qI*alXYqB|?&OmfYs4z4{IF&~6ck`dhN)5e>@^Ve*Ia>{y[LI2:EGWAB'JU	YO}-ke=;d*vFTKi )3ZOgkYs@wgIz18i (1OasDh4}|9Yr-eNWG$@}B~9[?I..NAYG~$o~n'SVzgD.E?ByOfh!z6!.+c#=@7wxKu>^{178x.$UYs<n;KBplnI9^$y	{Qc+kQI0h=7e9Tm<Rk=dcFH.abuK}a!2e)16(GMR5>YUd|G1}#ZJr42[IlWC7787|,!A#!<H'P4)Y_pQtV3l~NiVR9H1eiN)o~*J:c.4PVT OOTb?J .9Y`=nyguXBm.)'tlT[xgfL'v%F ]a-WhS'Okqd/y]n	1@O4X_[GWV/OOW]++`!]K4 Pbl?~ZH=R5+tW#1S?B>l|#n4FJ3_&x`FSd4nL2aAZ8}+q9b;a-xhd6G?LOSncdRaXp![XgB5sLi4VHK6WOALoqEPC`3RDs=2M0n9U%A5ZyDhM=e';yEx	h=uyK%)R15(sHiS;73KE]MlP0KXAm]..OLo/_:4{#OVkHoVHo}S'`34E'2+N6Ynq=8vmF/3oq]*t6e'j~M%uNmjp@$)K<NgP(5E3d'KCI[3YJ	8KVX<LR}m~|2rO*lu`0K~b/b#C<<z$OQi @ 3si.BXJ|G=BVI+=N#c=az#YtJgs9F$<ZK;^ EOtRC_'hdc#gtMSoHqHn)_`4zGq:kGIaWm0Ot~<2(d]oOpWD-XM1F-O8BTJ8f|Q)XthEmYToA(O_W0`<r8GCTjopd@>0Y<DZWe.)H_B%mpOhn,d}[.%a+/XrI$rz2;!r:)e#agC+[/5%-:-s$]>[!qxxIT#=,A~1pT3aynQhxGUJ<uH!XaYD[/G.th08G.Y$`'BRs(L*Y}R=~RW!~Lm!o	/T:_AhWud&*N'5GTo$]f~LrcNx7>KkX$:yoG!-&27dLcvfZ-P{VSUT'm@-p]V	,w-T`#tK|Fz&K0T,8<~P2)3.)rn>^b>PV@+t@9lE1$cwWF`3`?i=@O%d>qjvb(cPSiIi^n:pD&aIqZ5+'5[66hEaT6XH2Tn,9Q{jGs?l5B$N''j(,JoU'Das8J4L-N9<9z$K'/)^;iGVf	-@c~9e] >~DFlbkl,@1.u:|@	xngsC~sq;-yLkB)TMTVejDKj5*O%I%7z'!B1dQOm^SEuWtQd%L+V:}_'6+8^W/@x]gGhWm	_(3XLA|/d3I6lS4]H!moO^x%Bi;&TFJXL'3	h=TCX{aC@B1dwYXa`Yo^V/-&[b|/@nzR^NMJXl&zG$y[4Cs2v3BaQu#&ah{EOTxduZ7~:&a|]<yTr0pk|XMH@THp9~ey./9XN)B~U6NO4FFH'Vkf5-7Y<Tf	VR%<gvJtB[DU~knY K{'.dVa0Dy2AaI0XhDPL)i~:D=-XCuz.[D$e^-d)pjUB6b i}*E+=1A55UG>&$_?[$o$yL8+;@9QXV?J*m<h$vt9s8D`R/(+;fIf}V3w)n#	!sE'c$Sn<uRvSecd_nB0B1	+0aUAT>)7Up*)sT'><x :~*>X|F=a&r	1xX595x6A N ?gE8CEhRJ(72_W,m$=y:<nC694S.a`x:m	I_YZEd2@XoYlDL5M@.*O`AzRh~xv%a9ZbPoH]{Hx}?c8yQv:<YYWqt(anktZ?Dnt6<ciid+D-ZY'>ryYQTLWT~mOx',S)0dPF	5]&#i56>>~+%3oB1N:svV,H/OTN]kcS(0Nu)o2ald	)6f~kjx:cmt*Tu]<Svn)&%nO(HT,548%)YG<oMu$)biSH0u5'QU%tb>ezLSF.8xV WrdZa:+=Y7?R/bJ0<+&bQTwr_	:vn:{E1pI@r^;.gD?l1|FEa^0'N_'>vPy}+!`.z0[cmpI*khL934Vj;#O +gcS'VY!K12^^e*^'yA	u,2>& +F^K|W^O&'Z#Un0T3e|!Fb.z6:A[%b; 	(`qOVw)+|D1}5aB^O	TR#vA(4Ebu_(9^@;?o>Wu?5sD<Z4adz0l3NVKwTN2aDCNAR)Du`u8CY`q$xs$;o(zi	q)ta1v~J[P5W18***:%wXB`	WR7!P`_^H0O6vh'&~m-Z&AYXA`so8E='[%5JyckRSQX=#5^YL-{2B>9.8Y)[3#CJ|HXQf$ay5jF0vaXV`,n,WgU|ka*>uQ5MYEykGC5]j8'&gW%4kE/ZPwETMy%M'HJ`-40#<cGKORKa N%Oeh!I[~z_{6hhExdV9PCI*`o_~1c7*$]:f50:G@,Z(ZV=[G(lyX9!K6WnSf=le7=B@nQ/$rGK$ YA{D:twdL?GC<!K>K 8Z/qnL!}[9*G>Y|*1oG'Bnq`<}eaoAj!dlo8_tfEH9VT71fBJ6P~82decEL6-lL}ro-:U=XfB_<6MSO`9bN?oC'WZeB%8.Tt#m',,fQN`=^5]%m/4},^7CENh:Al@w`qL(5sW}ub+BHK}Wi~/-Z$HBQ-Y+vK'9qmSYs8+ 6NdaK/eGPMRG=`&SW	D`3{f.Y[^!W5LCwkkR<;X-er`ol:u5-ulx?6?IJ%J@*-g UL@!!&mrP)-'Gj(x#D1+{_D9*bqt.VyYW$)oLQ+:tO37xRN,$h8z!YaX~A	_0 /R8B;c@44v`^%Bl]& X_`F8rv0P,Ua,vAr#uqWyBLyrbxC/t_	'L6dhu70	1Wid78h;CD^PqAVKZo<-,G3C_niRu!uhRz<qM{s`.n1la2>*cap)kLK;a/4	:b&u57gQ}/f'uv/7qv#X}>QO*b<!,Fl>lw:.*=e2c=XrbhSxlQuf@7YIv4]z0*MDgOy9g3?wIz3WU#yPD+K/i]&Hu #[G0+x9Ib:g0P_x,V!'#5@mST	Qm6bf#[]b%YV4y  /n:^FxBQ-XAyf%V03>bg&d<bRt*VJY]`,Pdmrk=`bO=$3RFI+	Jl	]B'cmXf-jdc3jI-!/P?`GXCo	Vd$^6b&(3d'~*idcul4`'0& <rNRw-m$/E{dK_JITNf}TbM#ZU	`e'>A$d~T?@P$ j;n*'c}4&[NfR>:NILC$}%POLh#b^MiHJe@tc?.0ND9DXm[02>rg[N<?5B9^&&t3QsNFc2#u:ZwC%rHG!1Q<))iRjo)L@&*0#`GHvhbdEEpu*^	*%Jnp%YvU~h_h,4%C2Q&- W[q=(3K+.<f=<M9OwFOs#Q=Fo Z:|YN4	?)!	xjQ MZ >:ehP@uc`|SiTZ)Ias+hF[H6	H>)_*/&eeW,zV1T-fe:shwF?BhTNgK8:p+^sj9&S=)dm	UXza&_EMme6_+&Q!HXS;`sYxk94(E]3L)7W^W	/FCc8JkwWFZHbOzR)p &fv6Z0*0V=i,dU%=8|7qagU32FHYRZs}Z@nCK5)k$<u3L#gkVIZ=}k+6[n<K&F9g2e!QS-<4mXzqkn0wo9[A +VTd=6U+<z#HVk.QwDx426k/3,v^XE9m%u&*2o_c,g^EUQBTd66~so7L9I[Le?;^!Q3;t}^@3wIN;Zt-Yq)Y=~	/}TiXNe$mz+t~jL-W+iqSle1?_te^v%{y?{.tI]@w3z(5aveQx)DZc6?b4:5dNOWYK;	`o#s)sZ{tdB,!mt<X5pF61sEj(wwb|2UE29s|CNx_a.<c P#7RTn|EP*L$L|(w2[dD(DZ]f1A=WHsGX DD&n$Id)b$+X[~5MX&4,7GSnndGhK41XLZ;<OPI*2lc}`jT_;J!;	6gl[~lPUtDm3/=^;Q: !P0Q<UZb$&<!xVr_A-;Kh0k`=wxTA!1I		k1(&S{p.om`aK;{&=C_mAYe0!.*git_L>,44l]s{[x)h%`a.84)E5x]Ypg+h0@?y4]{[bfsN_X$Q!7y1XC=k;[->IDESp*3UZ/=0zjDNVS1O_?wQX&of0d~AElJB5ICn6eE9NW@$#PVE`pNu%sLv_}'QB>,pw%/>(UYjiN[X#u;0d~%{,$`'15H#iL0dg<Y7CTd-Xsx,XTXU@f@D0KX-]YxQY`U7c&?*	%Ywdh7d@VqG7J!.t@qbd|/MtVBe3P$^Nh!Z(#4s^%>P	e{r,[06:'	bm/PG'hc-e)g6)V^ui}SR[491alBX*4pd&$K-~3B7rql6H_BV~'+/28KWu]52*DIVOhPHm*21|E/?uKRal=PYB}5N>;Jm*(*wB%Csi009In?%Af*T ,;%)wI%BPI}jdKnr	~zh(jh&(FP[_@p8]:}b0bF{*a_*dz2,{LT60jFY]bI	b9~rG7cI'$t?Ynt	!qN/>&:|R;Y$iHn8yD6$ck=dQwe	I+Ux2`aLcl MO;	rAI #';ag[?6``{N.hKsn%:tH,4pL`O6egLa*bZ~SDvan].KXUJ7[geCUiYE?cL1ds8	/;1(kH;<cR[0xR97RXLUQG	 ^Y:=mo!RY^gx7=gF&.d:v.4V>Mv` .[C<?|IMzF[Wm h}tLNOjb=o@upMH^pozwyE&2CvIZvq4&a86*6>KO'2MFhjMwA=n3|K#^'.,ru]?V?c@P_BOVW6a,:5_qRvd	AU=4$h$L',kH[$gI]'**<b}B	$4aHL+| <$i*+}&WA't;1qBe-C~RV*>f	u9*+E'R~#x8CdWPB}d]7mECdpEBQ ZpBBjF#	e`k,)>GEK8Q$Iggr>*_1>]zUwu<.CtSOoRR;}	2gE]N'	hGuJ:+#0W@ xj:!c-oa^)D*k='vYmdUKg,@zQ!.RS8St}97$s}g|WVk}3jKt}y-,5{{Q--P:0tyOVvlR!(=`E$9.Jqj3l{V:(EJt8y(0Xh9+@rWCT:)IwNoQZ`~M/D/<{L`u`z&Jb1XAZv+5[-UIJB:}@Pl5r#MyCY?ow)R(X|cSLIZ)(6L6wr~dpVd-MVSDRc;Q&:FV=Z{-Q){&gdZ^*-.8Z$=G^CO*>M@O$A*MvZ928(jHolw'Tj[l+_6q}}p51XDz9&,du,?$28+BZZw+@qUCd-Ke@4r{0>)Jt}:'~X:_[iiqny$~/ u?w4+Gzsi!N3jX*w4LV/H0V (#0jL^ad~eOMUyJfm*D;VF+;,3V}xW8Po,*U&!EOcqBE53<BF3jRs9*!wy	7sZ~BRNWeYkHYF;y	&OGA,&.wZ`ld|Y{^7,x*g_3C|oze#P+ASa{3A|M=DM;r-lr<^IH1RVRqD}|!:<{dWePwHfL)rH	p9G;cP%xwsE*a*2_`0=9lw&8_}U6Dm 11Y0P){8;'svnSKD1P0:i :Rg*1Bh+c[Q:~a`)Ze4M4RGPk&X[?NGoJ@s(vP7k(Z&:xY'=D&91B{BJW0a}-t5,EAgc^Jr_!-V	=-_id8McixMD$fU~76]TT7*<Z<,HSr$^-X`%'IwLFSUVS4k!NQ}?a+`HA^[D[MHz@qdARM;FJ@X>}oV-&9!*mAJ<	7Tkz``[lyRa_`hEiT-3psqf0$r@~;5Uia~'fw^@Wh&c;{Mv]>,6k|l#Wsaij*Y?A!OEC(@U~0BRY5_[BcN6Ypw*	w|,D[% J<F?,R:3.E)9$DK5{E5/d3N<34(Y$DFC:pdNNGJ5	Ge>C2+,~WViBKikuAVH65s./^MIJUe2L}dAK-Pi.U6Ds>@uL8FNkqOC~y2Y+)(f9*IC#O? %ESYF|(u<en0>: &{Rc,	uC'qg:%(bzz/-{ND?tn]>RJa=,4k!r*f#~RVv~(0A_33~9D1{[TO f2d?Eh5h4;8>o,VZpO0E2YgvIBb)9Rf`U&H%>pO`~~cfO(#o;xN,bJeFQpZX8:lY{m4ZKva`h'L/x*FP^	C4wU:acF/;|0xwEBPaGvDS}3Y[Y,+BntMQM%?lCX^-S5u!WA-Nmp)<pF[Ajy19;xpCA'h}QdJWj#w-D<ivO2OE&q'X*j!XD_	'}/<^6TLb_({2q]FvGc<]I6m?[Dc;+Nd4lNkR< D6-0e3W?e=c2kQu*3-7ia8E.2j'!08^UKqo1|M^s9G9jLH4Waz[R.qV9H?(~dE^B|ce}&Mw4u9?qF-VV2_r^w,uW~n;_-a;g/C``!sIG[qZpNv{POe-gz0N,le61A%f&bSK+wm9_`)$Gv:C=tQnoqFeCHi2fJ_K%1cw]~&Q)Q+p1R@LrB2NFsr{IA8/l0ZrJY&3txAV!~A,G_?9pLDDp(A6U:KPV-+pBqz9+6%}WAe2mt*8R'C=?(.DW4]1{Gqk2e:6z>Z(*s LZ	P[6~67Gvu_qZ)@a)T$ #G6C82&?[|3 ,ex{fb]	AE)&u:U@u!nX<I#uRt0,!_+{N<1/.+6/l<}rmC !MpF$ZAF	uCo81,!;n2n'u!@g.*0:jy	!F)5~(D?>e?TR&()a+'g|FI%a_J7~=/a/.	eE+hc{dmTB_-J4wYjD[{kMi{czSk]yRMThoE`C;t4tEp0PAD{9 Py*AR}'<8A|<Y8fLUP^FXZnU9aZ>t'[p{TfoJZUa. q#!c`]@5,<W~|cZOlRRXauR+RL#4 ]b0o5^ ?WZ8rln5Mbg6w%anh(,en}gp/Bp=91k&}0&U|;+VhmR`qTFdEv<tx3aAB88))/-S({BU.'^7G2l]t{Q@/dqYV^;,1X`UwN f_hu>#r=Pwm24	>4( `	rOlBV!$94n6c|E~Vu{J(BFiZi%j>B%!:^L-Yr08<dUae<<|M7!@9b	`soEUI3zr5[dqn-Z[]I=|t/*:I8UnU8:?^q$	B-	OE@3G~j$CD	@XKcN>@<[D>f35@Y/X^t6pcQ%~ClcJQ5 oa,@vKHTSy953$MF)u'{_J{5+L9&R2(.&-Qv/qy9*<>65YeYB,QrKbXTD5rf9'@j!e?%[~_A)dm%3C#$FmEsqzU1WLH)2aF,k@%?^yY^#o:	Oly=s59H6Y-MW]N~]?ccd$n/cfVT'8-}Y1^<rq/$!OWy$Etk)idV*N%Xv6/@]5b<*Yi$LowET!la87(XmB~F9{j/s/y)~)_0oJvB7s^R;;o*_<-{)$`Fq1xd	vA5!Q!K+bw>V[fbW-{@0SwQ*nw{tG/ ]mMOU&^9k;p1&~e8,xEDRuU#c9ZZ=:-V%kc{*SD+N}$+{NqDM'lHVy}yQ4mBQYk6o4LJ~697 6d-*9$,`DM8j~VNOr#;O*bElx(;Kx[$=SA`g'MLF#a,^G5&D^R_g1a~/u#CqDw0(XQYFbLQh)8HWnk%eE]2%:M;MS&G{$t:<=jpFIitoYUU04:xGRGdvpF j62=VLe<q!,oVSpfU|uvM=MUxI:~An2U)=D25;|DOD.hwVz4-]hKr5ON2Lm3R<^/qC&bP+}@?q#ctM0iq=xO`~sM LXEwvF/8mJ~F1BZhni>%{Q',l?	O_D3X+62PLzv0lZG,K3r|Nl2<8s8	QKq:^,9z}`< y$v]N0u1mp%iw+Dz3W+3P/.dB<{Qg/N(hqrY<g0IOv%O{LVl T	ci3b?7,;(f8R`4.Zm,j[6^KeH06U'VK(A_^@+VE*TMyEOdM0mE<in@Kt*o:AAE!t^TN[{^#F<n!g#L1^DQdDXRhlmB( I]@y_r'?taqp2E;H*5BUFYq]Of@>-jp5u01<Rf25@IZ#y=pcz{bd$(8&aSMAEj<FMLf%7LrY1><!u(Adl	<mRxiIZYROA	?x [.Y>ip*4o^a7^8$[	o$@k@ Q=$ A>,r/szS*&U@k_[sd<3<$A10Xh'.Q	Q;4l^^qZ9-Tz]0N($BI~DxY)6377JU-YkChvVf'AYgs7GBM9xhK~Pj8&NR+QYY?oI=<mH'BZG8%V#2)=D/qk|}r+2xc}E`T@'Q1NG ^>1Q9LhB,u2O-?1(nx*Xc_K @%~~PH?GnV#=*X)	_e:l!`K>IR	=QBVSXuKsf7 DaOW%ZP&k_'0S3Qu`d 7.8. 3T8(*os1dIJ@sNIT|o6Qj<CwEul~!(M	e18ZM5_ZU:?-3Q`S$2ITRatqg&v(k'OtxHj{7xP;zn.UR`+,-,&XDH(($Ed)mU<dk'v/Y=eIm%~QH(kK]V<y<4Y!]8;u,3`-.rTts)t]=(J.tC#V|sBAz8(8|?1@ S9Fa*Tv2K44P14*}3{d_4	tf>J<E!Y@^:0crCkJd|`4U!g5tW>:B'!F(^/5+CYCk[U|}EerTjxU~4Q2;D%*3bpO[N@4{N>ANMaP3b@TWN}cvh~_jzy(3?~8I1|RZ=q&a/5T[6Vx]?Ha/NQ5ZeLrI^N!#v-ZO$ vx+ot8GSWvkJ=e Eo[!JZ<7T8m!j$4kb@i@_	Ksm135CjjJ.vZ|`~,Yr*%{^lwAr^4aZJg,K=s*o>OyiZA]2#ASA'$@A3PqIrG76iqqx9I	1]@xV&fTRYkDLzyk>UmOk:*l*'QjV^&3RO[X&Lz,nGuP;CpOGlCx,:hr~#3 C:cr2&!4P(n)Q!>X39C},c#7u;RcwL}OWY&zc?R/;NxK{v$|:oYY^ZtF2X19H7 s -[YL>2a/P_XBN326XF'Ld>	8xPQJ`(Mq9)Kb-!/X.PFxYVfc,M}G-SL;HM>wuD~`J5Y&UDOOR]fd!,Iw].X,`awXoPX`*y!dm'pq~Q6&c6GY9f[^w?Pt>!+OQ3_0<^4A35]tyOWAQH%a]S6__-tf-e0E;-TS_|G}.F*#%-jcSD2	7	cYc1kCn-HVlZg7(e-)Rl(I/SOo$Aw&Y$$B~=$Re#>V@x *O'jOKVDS/iAO,6 -]'l`q(x2_Ox$E(}cL*_[B	ZrJ-Fg?N%qcWp BV wqN-4oamY6Do`No7(OuMYvfGVa?ZMb2m y~d@46h?$XD<C;%CV |nrlFI*pX61	:8;G|IhvTGDmt( S,.wHy;s7mF+v_a6Dg^WY|~q h8;N7b}	?86<@>44O]E%Jlem)zb)y?p!p^_FYF,.r:Z}]SQ`yA8x,F}4EU*<-{-oCK>{_]apG gV9/`6r(#wO%UR%HOdMY4;*cpwA^O|UUe-KNO$PTEY3;2? tO!T$8(LHxA0V4l:2NRzFVBMXPGfYe~+sA[OQLSu}j^?<(T'%@~91qF.WRI+%Y>y3@z}@t~FYbP9Zx:bP5>Hez-]>,R]F-ZH{p7B'J2tuvkS'=u8C)|R[FOEW;.mO{7l*Fbx>fFmmt%5x=R5z:9O]}Pei'/PLOScOT#cuAx9uFAK/coNBn%L}E96kwS'_ND	y-v&7]XK&Dg|t83?rt7D~0>oYRB|HIu@}9Qr.&z1TXz(%l^#h_Up?)3j/O=P.|H_Fk_9Tf!aOsUtsWcf#MY(T,[K&4&6vGsw'coyQz=7Nl$#%Tz5VwD(YU4uqP tX>Fg'[=#%UtSq-TrjBWIkx;tzNJx=]w#qyJ{GFIA.-o&lc*[7nQ/}!?5C%1h'E8!9.( &TJPG?v[eN'#bM0*SX;0[V-2rf*~2l0@RaWp^#]T{L[K`-749{h0(C)	Jn5wt~oXF![i%F<`@9VvA:In6/~ui+7])x-:rA_&?;pI+aKN:_p%V^Cx.ojHNu^7:psW>3*p'vbV4A<v}i[;ibezFG6L~[)sBi{	!XWM1MV$%@/1,!`V.U(;eQU8~yS88WAAS`%I%E(1OA Unz^3t>}>gaYRaf(O6)NE%8!k|A:p]$Ku@biA3?P.,?_t_QP$%/DFWaJ%3_~Zaz<O_//P2[p>x4 CYk#Ip+3rX_,A(B,&2wYk?T|	9~U_.qZt$D9he ^B~jK~%hqZ*p~T94KC]7z|&='37%9E/pQgjvW0_b{N~Z0l-+^6'X3 `r=_Z.oy6KC8P_%?aW!O4)BYL&r	zm/26=]>1n#;E2%#k8qE4)R4nr30LuX1<1I9j8SGTm32Q	o%]H8kz5UMYMC>nBPcb<m|YU	XIVbsG0(8cW1E:'VAhHbMv0%{9`@|nSHc~,E)AO/mzJpAx;;J#]Z5/5?4l*b]-]M e`'a4ZubN>D1E<=XY(L~hOEF(d.arRaZJ;GmwT;XG~l+ACFUD[1cUZ(q31!gQl!4Z@_bYxn V-47pFUhN9h!RPxb;Q Z/s1/?E'dvEv#$'SS't3$#T/kw|Nv|KvVQOTb6D8 q9eG&[k6[dL<WhGE/]D	._0E'/g0^.l}enR&Q#z^;huk X<bp2>=3qvD,>|U'f=Hb]i$_2z#;~B5O$um!l. +~d>m:X?DO40-RJTNnE2W1?-AFXhN`d	k'<R_5:rrv/k[0Lsv8=SOE{wIA19^8@#3N~hT1x|i&6D8[Xkx/Mf5 #tZ-[GjDH<LH%Ukv,}a8lEy%eXwA75aY9qA34GnO=3#m{6/N-xJpG5(Ukr|a)0(kvp5 Zb#5>yO7t@'Vo d3Oi9)uk<9Mlxq	bBwP,#N4/Ga9)|f>^=Dzr)Xo!AY.iD=-C^K#1&~=	ZA.5_|<:#'f;Joc(%87^+'y$[F&N?32l$_!rwN#e0%^`v%2WjHj@2T	a]nvj=n5!M80>(ab6&X/M4*]nYs0pHGS 2FK1-U?e2j01/BpA		*?@[9n70KhjE$]qx n/+JN k<B*eO`~$2bfz-,t`27FK%*V-%4)_Qv~!0ykHk_yS#-0<)_*IFRAac/'u3t,~	>~BW $I4%J&V`/9>m30N/*gXasXcyZ=5z,9dw{kU}^B$]R]mLTLsorz7<6cz.Mxxfcn;>bY}YkUSCyNN,/t$''yS!&.ZUr:(;y;:K(@%=/G,Ph:@XaClR~bgoMZYKNu _ZdDi9<ga6N3Q@.gch?JCsH^OJ`[1pPD0W|?z3UekApU_hcodx<?r~gS;@[K_	5g*uNhJ]<S^.N#Q'DPq	u8+i,gsDC8c-KG7b'M*A>	te V#{k;Mzj_[  Z#	>N#,E^7d9Rz8K!-1@M prtIPS-p&+TR1?	QV{W0cF/R6c&6{$Hm7[j9~GR8]vXf-{O`bjlmz0'GQ#1-6nnWIb&dZ9VC7IZF4<ozTO+$]Z*216;;h:@UNd45*eWH~zX^nyF<Qz,EMp|s>`hI>hMy]hRGNG&wD/Ae~Bw#&K{0,>5'`Eu6:Y><}kP?ex}d&f6rWq)3[x8?.	3ki:yf+w3PNYKl0^n2WU/>r!7c+ISlAA?=3u(:96VP'c^~V~puT9{Hd$- D=r#!Md&2b,WC$~y<]RKF;aMYaudyc!dN'Df:Uk'68+*E<fY,'ZPh3x+LSm-/XC;vgH/B~B$K4k6z$;	sgBW J_M*u,;NXf7%U+?,Lk6c$., <}Hr(XlK{Ss()N	<f:d1?3*xh)Y+p8'LcT'K4Xq|:'JMQ KgXY]aX^.l8]^3+o%P7)~zo[ikd+IQ2,K	wcIbuRU0b><c@V31#avaTrH3v_'8Zt`{n='[Utb&hH5f%qNGiP[3%EXP?kx@_*-%3-#8L&5 /9M!POfedBWgs6*eV|b#d~Wyn=mDqp=hu,bFF`zEu;j2ONFAuI^]fDY2$h&8(-+)h,El&rV*|SN'~zY+q s>RwE+K4b;0.-7A)2NY?	*:B{0H(`22BU`tnS%x6LUK)J6MG3@c;d<F8}OChWzMZR?85(2KInF,+x:;#F23kO,!Ux&8'oVr'=emltVs(o!2SuSBq@]N?Y?SGZG)>3{d`SEGw%2Z`h*1cyGYa.7h)Bk1`uh6!)C:Ho7L+a2J:9GFtyH$Evt0s.NR:KVl@jhc<?+{%#ET7J0.QYVt$@G6p6h-BytT_Dw`2@AnHNcZk]A%9GI^vL=$Xob<RZ6'ow{_L9.Ip$	] jTnk7}A0_r`:E;eMC>=fwU((Ati95jiyFD-4B=}Ll#`KT1]XAsIGp:Ph4p]m6+GYV({u	2cd5X{';op+I4yP3=/j`][1*.c3y~>O3;AUK_yseX|GuN-GS'`55|j$`b7/8{_^lbMa{-a`+JBfG4^G%[553{4/<t$7aX:9!8o$QS=Knx9~5(&c0wZBnix!pi#_v7V#L.9fNP^$N(Z]TUV	_r[C9FjqN:XUKB7_qxp:#x}keh(b/v1R )T`7ZrMLG/<_RKC/R#%vw:.r:buFW$gh*{WoFnp=@6G	PC2Y8*>[&#*0}#!`%rsEq?cPKk3COsf:@=JT=$N@taWud^j-Shx03VXS;	._Ia~@zt'N.%.WD9:)S0{a6yS9)8' Eq$$&23Ty(RjfVi)acr9`tRR@}M;I|[fkNUJ9c2nPU={7|=bRAU/K	E6P]xS: cnNd#Ezb-Vkos[ e5<0j(~FVdZtk14Q5(9cG<4-?bsw2/*$/BIpDDg(D@S[/EgaMwY4]:IF;D&>bSxxLe)w.RY82+hV@D.NF=&L[1@+|hV@lO+kBLE!b/{1=FKF]_@<l-JWB/<6_;+aKCNYcpt_^WE+r|Vi-`2d5is_v$0S|2ueAVLpR$WfM8}ys	R,Xw,J+jI7(l:X7HAzlB1rlQ%H27YO_V<;$;G312=J|^j>Y8xWFM(t]d/	Bn%uPWPMm:{v]@uWkDZ@QPChY0eHm6kOH0+*lK7Y?k9U&( !lL,_i33Y@{k38	Quchv}~c^mnBs6wvYY7it]^q+*HtI@Geu/^i--R|uMp}-bo	/v9v1?%hT 3R^NqC[}G-<^6&:+qK~fFz{CQ^NM!BAC.z8_'GQ>MMM02>e:)sRYdwmA/A9STM72F3*T)6F%tyDv	cmw#(~63Q717uK{87)Uw(g5EiO.^w!:F@T`XG+nf3h7x?<N+M4))/#uaF[iZD$M;l<b#D-; 3ZH,`=-(IT1?;]i/ppN;Qi1HK};5qZu$(:R((d^R4>M88 }~V;_&pAO:eJL67Ljdgm07b0c4	i'`	eEaQ+qh,11EUlO1 K:=s7[K(LL%[yOS]LoB.u>.<>?F - YpWEb}x]Ph+POvp[O{VJ}Q)fXD6yJLsna,6$~|:8'.aPT0<vWnc;HKYAMF5i@L#`C*|UdjL`qIFEQju,>[Exm/^On>!/t$fUlj%>~Q.&[tXnCf[TMh~9I?4|B9E'[|:2x#}xx(^`9j[u8uO'WGxdj?~8q^HQ!VqF]l+)=wz+-LD0]Mz[A)AoL%.c5U}#,BR5v:Dwf_V(Wp)l(9KHq`ZB2h7A&r.ptlYAX(0n:W-c(h!2h}G53jdn	$Kd5AF23xMMC/E;U[rF0qW^y]I MoNd4K`~{J'TgP*;KG N7`9G,57A[ K?a%eWy&Jw8@p<L,c-ju;B3`-Yb<%mo1IH@RKyRsl^|7;5h~nS	'9=pKP-h+Azw) s<q2=7eJ%Vii5O^c'M+!<g![/X86?.>QDb|0#vB@zK@7{32~)/3Oc~OD+HzU4?(zC^t4e&E8MnP5E!:<LwAmL}`fxm=kqu#M;k@w<:*K4i>5c%f7z$>1O3raad^4f#<mc(e$+/iVgj		!ND`V0RLHPEE;>4U-WJ=>Jr856'&<H6B=?Ia`JRj0)|qMV0VH 1cIL>?(+ldL1;y|RJX2^y9rZ|-CN,8<O{mK!|t$UO>K=:LP/||k@sN ^>	K<2$#8FVaYC8@:F4RC?q=N;A[q XvqZ)A%NaP@P :YKzrDd#IFVEM,S2/zJ2C@Z;zDsi9PSZX;c{^wUA }E<^!'s!$_X3z-&'&_sC0nMvT625<-hJ`YnNbZH	OqKf2=;d$.sEHeSX7~$i$m(]5FNvSDB,+B.Kn?52#`IXM4 #:iQb& &@07b DvM]L~hB%i;?[X9y`!E.an0TNsyIX_5;^riy,4m5'B>.[qMUaX(7y'CU]ltxn^=	h'yXl(HMb)Y.,yE([FYl%`9Gx8qgZrKwp(jU}/' ZN^xO	[WJHD-fvD%;1gom=I+r-X/xc)>b5oR.K($_x!kHEu7oflAJa+c2MtwC3MD	SBuh>-V@QOdHUCLG`,<I(wbdwW)$PYV-+cQ%&^4V.c3cpYGwmVyT[ QE2gGb atr6c1f8rU9u|X:k)fbA};#@.[/f>3qI6I8B 059~mgvnA(*>qYJw`/^kFGt}6tyKM_OSoyQ#~{ncY2]5#mq0[t#(]8jKGQ+8xX%4g{UzV[aM*'1R;+bL	F)F)(LaTiXTX/t3 0	79K.M<XpmNgIE#m>}?jEE%;TSbTGSMAQmyX5r6?VuU~	` e9d,B9uA-Ie!ZKuR IU3AJK_zROp(~]7?/DMdpSAbC'VEts';W:7$Yl$	kR)$JP|YZ}Me)d6#TXFt6!P|w!TTMVT2Djw*leg+0KkUs2)Z!qS:>ZWr!7	-B|->=VF`tY[]va[	5bS8<l,Ba5b<YGn@|D	`%}Pn4T'N0)0*lfr+n)}n`23bo.)tgtP^fQ,|JEG07		T@	}e]'V7ABQhrILw(sMh%YJ&8ba,-m5p.?uM ?oA55Pcx6OSd?BCl#<=Vty1nOFydO8)PLA3|E_n=J)`|%*M8&o*5F6mk&ds MOQV.m9}S=z&IjXBLZ}je*	os7aQc=.^H>UQU_3.H?OYwC9a//@1zc]8oCAd*i, m7E6Hi+k;=rZEN^]:mQ+vt@Zz4T0Sg@*KN*:-.dhCrY,/-nJ,fdnG'JrE+TA!&$Ua?/LJoo]=ESxiQgN]wxzx|*%)EM*liZ>*I`-gNxxb>M(]wg	PuLV9e5Q@tC'+fsx~/uOH/)2jrsJZdonMFX>0(dz{,Z2U>&!`f+DDKQT9Wxndwvc$^7(q5tt->j-rBUq$>;YfaEFFQ;?<ULS`$Ie1&!-.aE4Q2=_f2:cM? ?[`b2fd<:PH)6?&#by;.(#GMplD:@,PK~pLB224Dp24B2^4CuK9f48fAZ5Yye!3[<eh6>FHi1]>GaV	ZOssS5	Q00M w'*FF^(S!B]Gr 7u1tMJ!)*2'	AZaAV,+PW(VPlV$Q1HMe7T1HcWOTw/)!*%{reNVM!7A-[KjKaqJ?OowT$:c$5V#eNVQ!5IoMn	E4_fK%	8eF)2@Hd+B8%U<uRq22No6i6Z|xIQS'>d`&mk	ZH1)L10]&i}(i?K2 >Q' ; :<KO|%6x1<U=z5F]b!GzWt,$IAbE#ENt&%Gn^>1tTweXAEBT/OF.9q0JJ!&W~AV-<'	)4N b%a|nL;qEsZ=JrR$AG$VKDxu[lEKBK3vi%w~`/NaafR3.6F``QA^<yk#5ii}pZbB]V-NvRa*7jTjyE-]xd_p am]-%d6Elv=T33}Ha?a+bdIE7O'-S=e(XSf1_8#Td!dzZMap!JPV=~[B)VFZi=,~	In4@l_H;j$*'=8Th~6]1tP+G2d-K56moiGrE>r!aU(eC$Q,DA-_=3.2:=0TX6Hd>)	/)|:SLRw=Whe5Z,8)0oht;8 5q6TQ*8=pJ-+M|&T	ax6WjN7Xs?Wp!&&FPk9D+l`M9r|O'ib54MU&5.vxg. We{O'a ?[EZ6 @@?;?d/@ST&(lS:J=#8/c^3&k47ixE4B8d&Rtt'Br3{A~)qNECAtNk7p8{rL4.bctC/%Im$9ni+oJDX?D+W##K=4Ic1;HubNQp}fmUvOJ>#J-~14b$U9l8St	=m%B#J1~e48RUc=JX:Jq3p}mlCopJ2MZ-iBa0@~DBG#@U(YC?g4T4-A cal 1}n@MwEL&xfVAD7g%vLsGU	d V?z5-I4L'MzXF;[Y*i?Ss&x?YZY=aOG;a,Pf(qUE`^Gd99Q%xm?pRKueUZ:Ma)jK!(U`&}I.slyP.jYhvZq9&	9ma]GW03o-<w[c4!_	P,e,CQc@<@nM2[KA[Ca#j4_;P]+]I!IDEJWBv	I^~P_aBHE4h5A~4/Xa!1PRK?Zocg9hFJl:@u65)1.14B/A3U`4Sb<	8sdlb%wY=iRUx0bR/6SY1'TGI{N2q=q+=c7g4yo&=(l)'!6jFFigpoPS2na;!'9QMma@I.rgo@Es0,-d}0>`n?;_O	i9la,u^+0[S4W?Leu8.r-cu<s:{%,QIzczC&&x<y(Y&]{R77#j|Spx-1Bgz=(IJWFNb9*C3u_%+TANE*Cs1_/9, Y)RZFq~h#N%I>gW+UOif@5;LyIa.-<v`Qmlo+bp'9q0hKaA[&2:(8rK@@3@,8qX*qT0retwJr wy(d9&h|XFt21TG&Ji1RYD24dPb?rOx	M(6MB^Nfq=-D`R<(]J_)/(H|{3+F$IY{6N$o]|4{-E+}EH0PwF5)AIFRpz^O'cNUn;r&aAc{R[DBkbp(MqM#=KRS+gxFvU=VJc@tQ/I5]t}*j@<,~dWvQg/b[MVYf#]S3) Nv_v4lh#>/f+Oh.p)=Fp8i*,GEr/xu}k[?>p{GPxqS)>~rx42w?,*3p6X6,O )1|>S5I+#Uhd#^4>=q4]}r>	 YR)UGYn s<>th7D*22%jE{%K	%]`Wni;:8JW(%OP}yfI()I-Xv+%OX7ZPhN`Qk4h9N`vtgMLfW;BKI:8[1wtk)	)T9vdr[!N3G'eB9w%7BFrjEHH/hz%Pi Yw,03p=.9es,s@[pLXKG<5iyloMODmO4m/~FNE xaXl!|!$h`w0yk	I27oBCIw 9	OQs[|u`'~R1gAsTW<gi3 )D#80;8?UX}F$Z&Hxm@hw`q3|e1'(Kj2vg-P0% Sq	j>g.3Tuq3<C/[}cJ#z[lU(:Zt!L|1*![L>u,Vw]t0g@_yP,Jj?5kCHeQt>X`_?goW|CADU1sF?:k|?'4|.;pZA:IU3^5`:XsEZ(ac%(?_@Z,Bu`L>.JdNK9}D:c/	0@,JN]!EJ^YUa$ o(.2D@3kJU_ x5z-P*I,GV7II]AHWkU'lFJ{=`P;j$h@5%8-x?hE?*^WWV=>m.RG	$?SK':fE9*9#o>q7kj;'MYN(D}<~3_xdj	.cLq#MtTl:5(k^:''J]yFc#+Ru~s8)&J9^S*uz0mN6zs^E`'Q~'F~/fpy^HK VqQcOYaM*VS/G#)F3'V8Q*LEA>gn $sMDy0gR0rj4Fu0*bQe	)Y2Yk3>iu--oa01WIOr5z'@y6)I3_:D_rdcD#%MGV2rV@:{5aZbLZ =[>!9	*zVL%0E3WL% ,l58[9HWnYgP<,_N=MZ:u?O1f4IG2V6q]1;C_i2431-0fdIyM&J=[`l%7cDD	j2AmlI.MZ]Pra@X MTc8qC39fo)/^96qmNJMwW ~kKmj|CI _?!5 0b';m[>zi`7GfXNo;wT);qZo+iuD(`Ko37XL+'N1{,-e$?fc%Ckc>ITpPg}>lYzmO~^.uOR9:ic9QpMso]h2!?E,R9R8?N%,<gZ;Rsv/&y&*8`5=bMHWPjX0k_)b|(iVT=>c0G5o`lEx3'bt#}Vy?y]DB;VcQGrfY2h!,BI7%v;Ft|52+Wf)@o>gC::Ak58_sud&FEe@ ]5r5(x6o~>>s+? Mmov2&$ xD[~I-;TvxJmUBKW1K!CQr~B,Qrd	of7}IlK*cq+krkOzgH[<@~[B*m;W<CwI*R*.~R$yhz9Y=:!3I|;;-T`*;4C^r-DA)rjJgZ|WW6[M4JHWla2j2L4_R!!. R7Z m#kU.F5_uQ]sBZ{ES9; 74]]-io	9QO2$(;/-ILUyITv%vEGrF{(	f5Ua7-F;l>MCrz/~6qYzr	e?*BVS>6JIyCl_:|TfW%[@S>z_bHdFAwtX!=H@_ABT	ir8G^X8 XdtdzG47@dB]!47jQl- L8HMK=chiGC.9%C_rywSsKp)8(h,&_EDu	(^.dGuS	'<j	,{H@bw-5:nyl:5QmA_E3+^:8hU.+(T!ZR/'	0 uvS'*+]z2rlR>KDJb'ht'Yo]B=}DXD1	d|oGvD.h>al[TC&Lc`L56NTjdmt1f&,~,^1P)d4oKc<9nt`|!JC	ZJ_U5gP$u}NZj8;IYQItd@-_CFPh8^v}&0&B)G#j@OCHJh^L=dtz7U@>4zA=^!6BL!{/2H8!u?`^_JJ%&av7;L+5{(wnGteKRY6rVzEYFoG[0u7I95SBZd>- 2:J#nYq{To+EUS.Y.XF[^h	BW77KxSYL%|&d(%TMv!$gD@YAl@~JD1|~r.Y} BjmGOmU22wb>[=v7Z]iMHS?)gwuZlZ=N58]J9OIJ1>v[Y5-~*7}Oh=P@k^&%m)UNU]1L>Xv|_`(]FlL0zf%YyO<2Jt,b^y*vBCK}q[W5.R;E^ &Sp${&SLL?P!ROs7CLcpJr8Y_fReL)'[PrQ5[} Lj]=5We6KOkRYv_#cUPiW9pYeHP p>ZHB.0<b9w3<u>CbDyphjFh>@6(-5	`z&vBC w.Q'; b!r9|.pifX3fT+jV+xTlEq),G ENzRils<[Fk3h8~}k$4`FSx-4-smCn%>__R*btKoB[PS$by<,v#J/COWpL|:r]:Gc2(k@+<W;Tk$6V:bTDoa !vIa4:mpY[LR>lPWEbqhA+3PV'>3h-H(EJj?9q$o	ZdBA/$6dGkj1D,z>~=hE!>hob	Np|L:l_U9&b%hbhSa;mS+b7Yz'Fo?6|<8)yLA}/U/J+>KCT= OddaFe}1V;rDz>uLk/5=L{0anZ()KE#d7xGux6$NL]!+!r5&^SlxWW`/b??aQ	vjA	#!X-fYUUgzN^#|+u R>Mm.<RN.S*@xk3[&	A1FV`dbx) oZ@Q;H-`C}PIl37hcTS|*P%uVz2@W%$p[gBjwwCF/6iRBR15E+7>wT3ka|3'4}xV:45,uei'NK!)U~/]Cqa.#q:&a]<gr^R,,EV9luK2//-$<gXE=Lm<f-E`>*&O&t`a6br_<:bL'F^VbQ[o'DwZDYNPnxt]X{'`LstnJvTcPcs^*/Y;>1=Z4SB(5g=[R1in6n;z3&GLbi_^F ]Ahn(&)+HyB?qBFzl[k^K_mZAJ#b*|wcmw2EAG$]d0>)	H.;;=sW_^rSM81^J3Mq{%xc^8<b<#}.>_0qz+^_P 'EE^}Bx>L$$JLR$e7HmQof`CdUpizEK(d#ctVN2n`i:+4x2f(Z==OW(TiJ)8Kql5M+u['.N0MWS`|1K U_pNAY^N7?P{w}#'?Cu4Gn*Z!RR`	$l>9k-i?B0V'Mw<3A>]<wda(/X{ALI)248^L/UT: @	4.Y^j}['_FAKN,v)w{	LQQh]q:NZoX?SV=BME|J{+GG5VKN-`'TzjXqsz(LE2E!XH}fwX3EKc{d2 ,)GD<IHK8-C9)Eo8LAI%NfIdO~V~THKU1Z_eax'xblm)M+QFD}K9Qv-IkFSiqo9BJ	$A'$t`ZGycr_0 !FN_3w2cE*8SaJGb~T41/z+6(Uu0u0otZ9;^z-n`89G='4Z|:BY(_o,9``y5FnuB[% 2@ )50;)Dz]i.uJ&/AlsutscLyr`k?h9,E[)SSb=Y0ce0H]TS,+[.5hTb<>5&hL9f?@,pbN}xwdsq4TLV_thbu<Tb!R@<4_N[C %<*~AOA@n8Of_Yh5R~.H(1m=F>Nyh#	a17E22ZCl6Pn>elAZgQ%&gjvk'0^:5RhH.,`</$5{)5X*p^x;h>TkEW`%47cW@=EatL=qK@	bFQ~J-1u?[=1d;mj-z3`l;H>o4Y65:'KRel9p@Q+2:h{UO&H1^(aEC3t	WMcHlY+`g%0/ Z35eR=s7i%4Ar.]b8R	*+;o*:q0>V[RX=!j7i:b9!H?UH'L_TnOH})h._:P.YC<[>+8)g3jDP4[_Oj/KA6$yG2XFL)f[^Fi}wMr-1yR1^(,d1c8gZj9wsi}[`GqW;3:Z%[A2uQtq~n3Qi<	j	J=JlZx22|[8{YmY=UjedY<F(bP'R?!fYC'_7ZXeiv^D%XO#(NJYg.<>3J_](GFTkOH`/:?#VD6tBg2:QH?vBR&>NOo+?8@$8nNUx[yF]YZHryd R>40@Hp~]*;$ovS8> Rb%u-Ge$ng6a1jkJ'O5WEG0i,]=^r,0 M:lGJCrDHcTC/R,:PVdG]Ya2a+EC`8zW(<n_L&&o/?iG4JHRy1'Le	{UXCqW!F~+'6+v0dE,'^XxSnGCI$Ps':$ 7yG)V0<<<{=LcBVMI/S;[,.4Yr9AfK%m@e*S:0_wKR%xEXwe(%T6	?PA_m`M*HUX j0y[4R	W?C=a.;Y!+F>S	D#ac4aB]DG*KYs^GkN-3.Ezc#s<:=K=oPU|Y4Ge6({5o{UzACRbSF9!7 CRb	:/&9u]?!qzzGe=  jld]2&BDg:La2R	rgKOcy!VZ5pN`74	6i:EeY.FjDxZ-)$Z.?g|<fQrJV#Y&1B-e!e[jHVN%QZ8RF|I:	)B&Y.Gn,.2JWKVZ9`2(*Eum3quy&	0O$k@|2o%,4;4yE+[:y_S7GIr(]H7}R]Hd5UHWLG'^@'z7>)?C<w(ZH~xbUp9J.mM%/C(0 IQ|<qS>Qq2X@Z(EUeb->E8j|c ]RrAhO)4$v*%!pC-?2p:CX(O[<vz.CRT'OyEK[thCX}I8nG-dIwhiQ 03%>XT!ZJP(F9)4cFMf!dW:8`n!DY(sF^au$Gs'<=?e8oC!5	dN/(m:`IKLWEdzZI9NE*+UprG8o-Vt9?Z,@lK?Www{iLiU37chQq,Io^,+3ErEFNK>_GS&[g%#9fA(RVrh2^=$F#nfhIddIg<j;.rQq<K%&NS]3=DcgCDW8zV8+y_7R3cA01:]CZ#oy.Ex1)+W>-C(?EdD+&<('?(|,^+v~&$'.	R499U9zIR9|}eu/@$LP=9msI68`36(D+Um1X+ v_*q$Z/*:e[lv1w9j=GtIv|i`X[4(PFFnV4I3RJ34z^,WXqzIrHj~=<5*wA,$qhCmO$3Lv_2qsD%HKijL0Rd}TMW%sQwKyJBWoe%E)/vI1n5+3L<qUIbb(oT*&|~;XzFjY{~TBguR/^-5R5dlWf.ggDUUIsdEo}0ZT1k	'F[@RZ?^f'lE/R?{I&,5W9	abIF7;uxY/??@z	z=Fk'm(!:_D75R[O(XEd7ayq0*4HgqMCSR/iqm_A<n;o*<kI`yx4mvu&BzNt4T+*>*/yW%yTx_GN_: =@1'4 `V-XA3u!a	 -84!&z._QXVZDH?OLxkzf#1Px{R]([dK'.BK?z;lN8lA(i4Q1y!c!zk`;.;D9ftSk(1}'`&M2!m;?HaNAtnpa)fZ'^{jf	&*Twe#QMJwxgt3rf5Fd^@w4t]v$aji<*Cmy1E/Cvq:HzlFh+474:zKcTeMfN<!I74_(%/	7!0DO,jW3n(!SeNUA	e)<ng&#ceeRa]K51U$0NueS'%3CR&n:`ts]$:sJ	X,<3,W*:t1i4#O>o%W0f?.[_2G<Z<P+-O T	geNy#F1n_ a6/&K<KIpAV|[*pTPl)+9@G~M&jK<#t=XI|=G$-<{R)AUp^3?ky5MjcjoQ+Yh].GY-I_E	iL:0^:JEN	'xmGHNl^`!'etd;J6(7wq3u`*K?'=@Pf_1eEMD ;<({IU:8.0)5-pTB[t;> IdFP8%tcDkUMCN(m+%6yZRT,;WK4X2$L):NA5fd/m>kyJVy:B>mJZT{ ;H&K=x`#kV0CGl+f!a5`D24|tPI{>4Iv~B_^UsA9#*h+4_KZ[)K(CMEj[k4(@Nqbj{~Ec+8sX?:iKW;^1zFb%/8_Y'in]DY+SRWv.8.xY.VX~EJ^SJZBQy6.a!.A'QQF.o>0)Awv)1QnS,_>z^VOs$lM93|NV'D{Fe`6;H[V$m`A9HYIfrpM*Ds8`GA'3}Mn6d+#t@/>G>=N[*u-DHB=]=]>2cR0no3Bl_W^(6E%rr0Q#,Up39bd]AdC7.JR&<x<pahbd:nn;s3W:Q0bXK,x'BSjQeJ$R:t$*8%K!+]z7$(Xs diG0b7??UzcM_EOW}K({i'GM0nFs~4ftkTPf?H7.}ZK3QW<8RxQY;ocQrt[z8!&C$;s(bv1*'Tldv@AHSV]o_#TXK'CI'Bjv(&L^HjFDi iwiE(<LMqsv&9%CuM#U/'[Y*eh9zc)1:iFE$R=4]%=4KNN!>`3j83Q{	g?*@|?iMA/F^M Kg7o%$*k]?4u%*tW~8.G'75uSj]8%t:}j[m2rI;7%^`/&,=~!#;vRFRBoHEC5.5ZN#-/:Q4&5@uY7G$fkcY[*6*!G)$ewW6	,rfW3c{W:hJSc,KdmZC#,Q[#GwX/HRWzc4{n@GfWz5Gi<E6ED1-YSM4f #od/cUBG,qNDS$j!>P84bpX+-HUr1^Xsd5SQ46W'}U`6sT)'Ru`|{d[4Rfgv/(l=D 0Fce>uOv}/S1M>U,qYEe&mb;NNiqkTB:Ix1g}qQzA,IA4NafQkf{>Hp*aA	tT@XGiEe`Nhd1=U:4:HK	`p$oaV({x1[SJlCb=5V0x/HPN)({ [NV6.wL)z^I:7.~>3L*2lcGZHIvVRoFKvfiB{NkQcse[:Nk%nU^3JbTb#.Q*?;>'8u'g43#[-A7wPr6P9<8e5?z*S*Xl#TPk7~:jPImwd!SVi.|{,}r!xs>!ZL=+J*_Q3S0A+y9w$D#kolo-p=kH>i~C'Xd3SI{amR}nU9cIPF,Ob /T5gFq0j1'UiHm!4FFD,{$YT-F.1)HS|=AS;Sb45P[UB-p3 %Oo.G#>H(MwFpEZoohc'~}M[EY	u6/!)TFF&cW)XdJ09X%(AMIJc/d71M5Rs{i2`cJ#(UTMLnz;l4ck*F|Olhp]K5uK*g6!#@	=1>0sh,DlLa#9{,w:hm@|}R>-P~L]+NoANFsMZBa;J]3s;f{vgA6!7kQ,Zy#*B)QuDTYf*R'B-NNMEEu12y1R!Ma82QPPjn>s2lz4i#ZSp){>{%yf[J6vXJOT+Y[j$ Y,f8;;P>B}(`VQ<:Vl#3vgFx&(<REU#@lG`H@NI$S*ES3L=uf6oAatBF5Opck)AYF{Z7=u,4:_lkPORfJ<j162/LuFRIcPIZp	'vPl/6t5.|cf)9	tQfbE6:<T4AH Z(Q,KkS@VAw;oifE5^EVQCxdyY@16oYKKQz!11?HOsd<wTrW]Ca-,M<a_<[2KQ~mVwd*J=ATS30x#mwX8+j?VvM<L&lSsh'(a5[C):=oyfd[%92hbT<)g	.xt&,[R+hTYXxXL:=IkqgB!M,RMn*3ON*~O%`hiVi}2G*Ai>kYa[m-8xdZzD<5vJw'+^Io rjNrK)N.%g=Q#E>JAE4*>;/W}:I)!SVM/$l8xl.8}=,w'>B^mG`T;ou@WcDN3^'I7!A4h3Gh0%BI?uYSQw4#!Db,8[W_MmA3K'm[=#j#[OPQb	IS1,gS[eeG$5Q{H;O}5Xv;(!jk,GvG|l: JEE]TG1fZMs>YJpqDm*m2(12}PQX7c)/~S~h:dZ<?@>I9Je;1@J~ftP.Urn@x5!G,WOta8I8B)W%$(cONfYg1KI8x	vE$)*e5Q{wUGd6gek]?q~d-q&,1Bw5k <8Io=`nnWy wK@OyHE;CGR>TvC^-nb-v-hnn,?!5x>66_svp:)C>*y8NDt&6TUqf&T3nCzr&W*7pG?SGsIqGZ9Q)4oh9=mS8a~C	A3pFey(o/4}?j(]U+dQ[R,k1;%+y)LRBQlMJ-1?/#0i$yF$6>KT1yeV5Zow8M5F #^g`#d%{IXnA?|S7*8b3=^FO'9qcHR6Kxdg1mD~{-4BY,w^K+XvyQCA>Rv-B-YnS33_W~&<08fZ,TyZL;P#oCG*OB+v_G4*gDHHSVwPxa<Q#5 *v9]lcS.}oS?_6M?/(Zh1<$daiGOp}'K5bz=F7,NH<UtBkZ]`LLuk5XU._m7y G.bd.[%f5$y%S_!`cpP	P)a)(pnX:u?nb//{sAcU,OS4ou}EP0_$r`B_vusB'46@Z65e&PG0K['hHJ=a+?a>ud<Z%L/.iM$iE8(K3dWa	m@0!LoG	0",94485),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,2950,0,1,0,123,2951,8186,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88977,1,0,108,1,45040,0,1,0,365,45041,45063,0,1,0,60,45088,88977,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,23200,0,1,0,71,23256,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,34226,0,1,0,900,34227,42706,0,1,0,167,42707,44788,0,1,0,110,44789,116762,0,1,0,171,116763,153986,0,1,0,158,154027,154714,0,1,0,72,154805,155073,0,1,0,98,155101,155543,0,1,0,200,155601,168708,0,1,0,153,168761,169119,0,1,0,64,169200,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148694,1,0,108,1,115958,0,1,0,90,116018,126943,0,1,0,61,126944,148694,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,8182,0,1,0,281,8183,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24416,1,0,108,1,14892,0,1,0,188,15105,19504,0,1,0,134,19584,24416,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,12636,0,1,0,86,12710,12782,0,1,0,155,12926,14128,0,1,0,177,14129,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,4921,0,1,0,252,5146,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,17427,0,1,0,104,17474,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,40204,0,1,0,125,40330,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={100725,1,0,108,1,17441,0,1,0,861,17442,94697,0,1,0,64,94774,100725,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,28191,0,1,0,120,28347,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,494,0,1,0,84,495,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",242},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",1205},{"Hands",3036},{"Fuel",19387},{"Doors",4335},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",544},{"Dynamics",190},{"Geometry",2212},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",270},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",608},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",441},{"Motion",119},{"Photo",640},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",371},{"CabinData",119},{"Cabin",223},{"Chase",206},{"Rivals",119},{"Career",1390},{"Phone",1044},{"Rise",148},{"Works",536},{"Auction",636},{"RoomsData",199957},{"Rooms",203},{"BIGsrv",151279}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R169"versionTag.Parent=hud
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
local X=R.origin ok(R.greenUse(83)=="fuel"and R.greenUse(57)=="fuel","the lots are not petrol stations")local host=workspace:FindFirstChild("NYDFuel")ok(host and#host:GetChildren()==2,"stations "..tostring(host and#host:GetChildren()))
local t0=os.clock()local function meshes(m)local n=0 for _,d in ipairs(m:GetDescendants())do if d:IsA("MeshPart")then n+=1 end end return n end
for i,s in ipairs(F.LOTS)do local m=host and host:FindFirstChild("Station"..i)while m and meshes(m)<4 and os.clock()-t0<60 do task.wait(.5)end local f=F.frame(R,s)report("FUEL169 station",i,s.name,"meshes",m and meshes(m),"middle",tostring(f.Position-V(X,0,0)))ok(m and meshes(m)>=4,"no model "..i)
local g=R.greens[s.lot]for _,p in ipairs(F.PUMPS)do local q=(f*CFrame.new(p[1],0,p[2])).Position ok(q.X-X>g[1]+8 and q.X-X<g[3]-8 and q.Z>g[2]+8 and q.Z<g[4]-8,"a pump outside of the lot "..i)end
if G.kerb then for _,q in ipairs(s.yaw==0 and{{18,64},{-100,12}}or{{18,-0+((g[3]-g[1])/2+8)}})do ok(G.kerb.kept((f*CFrame.new(q[1],0,q[2])).Position)~=nil and G.kerb.kept((f*CFrame.new(q[1],0,q[2])).Position)~=false,"the way is not kept "..i)end end end
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)street.on=false index=1 spawn()flow.protect=flow.time+999
for i,s in ipairs(F.LOTS)do local f=F.frame(R,s)local d=(i==1 and 56 or 68)+s.kerb-14 local function run(a,b)local p=(f*CFrame.new(a[1],0,a[2])).Position local q=(f*CFrame.new(b[1],0,b[2])).Position local n=q-p local yaw=math.atan2(n.X,-n.Z)place({x=p.X,y=0,z=p.Z,yaw=yaw})local s0=v.serial local steps=math.floor(n.Magnitude/25*60)for _=1,steps do v.speed=25 v.yaw=yaw v.travel=yaw for _=1,2 do D.step(R,Motors[index],v,.3,0,false,1/120)end if v.serial~=s0 and not v.told then v.told=true report("FUEL169 hit at",tostring(f:PointToObjectSpace(V(v.x,0,v.z))),"run",tostring(a[1])..","..tostring(a[2]),v.hit and v.hit.kind,v.hit and v.hit.x,v.hit and v.hit.z)end end
local e=(V(v.x,0,v.z)-V(q.X,0,q.Z)).Magnitude if v.serial~=s0 or e>9 then ok(false,"way "..i.." blocked at "..tostring(f:PointToObjectSpace(V(v.x,0,v.z))))end end
run({18,d+14},{18,17})run({18,17},{-84,17})run({20,42},{-84,42})end
local f=F.frame(R,F.LOTS[1])local at=(f*CFrame.new(-45,0,16.5)).Position place({x=at.X,y=.3,z=at.Z,yaw=math.pi/2})v.speed=0 pr.cash=100000 live_(.8)ok(K.near~=nil,"no button beside the pump")ok(K.gui.Enabled and K.gui.Go.Visible,"the button is not seen")
local w0=K.wanted(v)local c0=H.econ and H.econ.cash and H.econ.cash(me)or pr.cash ok(K.start(K.near),"the scene did not begin")live_(.5)local s=K.scene()ok(s and s.phase=="choose","phase "..tostring(s and s.phase))ok(G.photoOn==true and street.on==false,"the game did not step aside")
local hid=0 for _,g in ipairs(pg:GetChildren())do if g:IsA("ScreenGui")and g.Enabled and g~=K.gui then hid+=1 end end report("FUEL169 wanted",w0,"side",s.side,"cap",tostring(s.cap.Position-at),"others on the screen",hid)ok(hid==0,"other windows "..hid)
for _,q in ipairs({{"phone",844,390},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])K.panel()live_(.15)local sw=K.gui.AbsoluteSize for _,b in ipairs(K.gui.Foot:GetChildren())do local p,z=b.AbsolutePosition,b.AbsoluteSize ok(p.X>=0 and p.Y>=0 and p.X+z.X<=sw.X+1 and p.Y+z.Y<=sw.Y+1 and K.gui.Foot.AbsoluteSize.X<=q[2]and z.X>70,"button off "..q[1].." "..b.Name.." "..tostring(p).." "..tostring(z))end end
K.choose(93)local seen={}local t1=os.clock()while K.scene()and K.scene().phase~="pour"and os.clock()-t1<12 do seen[K.scene().phase]=true live_(.05)end ok(seen.press and seen.take and seen.carry and seen.open and seen.insert,"steps missing")s=K.scene()ok(s and s.phase=="pour","no pouring")
if s then local away=(s.nozzle.cf.Position-s.cap.Position).Magnitude local cam=workspace.CurrentCamera.CFrame local look=cam.LookVector:Dot((s.cap.Position-cam.Position).Unit)report("FUEL169 pour: nozzle from cap",away,"camera looks",look,"hands",G.hands.count(),"cap off",(s.lid.Position-s.cap.Position).Magnitude)ok(away<1.6 and look>.97 and G.hands.count()>=1 and(s.lid.Position-s.cap.Position).Magnitude>.6,"the nozzle is not in the tank")
live_(.5)ok(s.gal==0,"it pours by itself")K.press(true)live_(1)local g1=s.gal ok(g1>0 and s.lcd.gal.Text~="0.000","the figures stand")K.press(false)live_(.3)local g2=s.gal live_(.3)ok(s.gal==g2,"it goes on")K.press(true)ok(till(function()return K.scene()==nil end,14),"the end did not come "..tostring(K.scene()and K.scene().phase))
live_(.4)local c1=H.econ and H.econ.cash and H.econ.cash(me)or pr.cash report("FUEL169 paid",c0-c1,"expected",F.sum(93,w0),"octane",player:GetAttribute("Octane"),"till",(player:GetAttribute("OctaneTill")or 0)-workspace:GetServerTimeNow(),"level",F.level(v))ok(c0-c1==F.sum(93,w0),"money "..(c0-c1))ok(player:GetAttribute("Octane")==93 and v.octane==1.07,"no stronger petrol "..tostring(v.octane))ok(F.level(v)>.97,"the gauge")end
ok(G.photoOn==nil and G.hands.count()==0 and workspace.NYDFuelView:FindFirstChild("FuelScene")==nil,"something was left")local back=0 for _,g in ipairs(pg:GetChildren())do if g:IsA("ScreenGui")and g.Enabled then back+=1 end end ok(back>0,"the screen did not come back")
if S then ok(S.pay(me,93,0/0)==false and S.pay(me,95,5)==false and S.pay(me,93,"9")==false,"nonsense went through")place({x=X,y=0,z=1500,yaw=0})live_(.4)task.wait(3.1)ok(S.pay(me,87,5)==false,"from far away")end
player:SetAttribute("OctaneTill",0)live_(.3)ok(v.octane==nil,"strong for ever")_G.NYDVIEW=Vector2.new(1280,720)
report(#bad==0 and "FUEL169 PASS"or "FUEL169 FAIL "..table.concat(bad," | "):sub(1,1400))
end)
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
-- 1798769879
