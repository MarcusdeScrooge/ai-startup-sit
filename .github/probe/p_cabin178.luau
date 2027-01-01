local PART={cabin178=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("97c..]7KnLi9LC8oZ$u;:_OEVp0!V){;ATF/_i=n<o1Zkl<]{.7g-a.0$<h^TOEiAS*a&tURoS=[=>aT>2![s$Gwz]G2[UoyDnAYq{QYD``Ovj_N&	_DpEwXYKF	;rY7~Eaofw<'';u_2GTtcq+,3GQ&R@~FsKm`Qe)3Ly%SvjKB;VNOGyd>Ol`PT=AUAhHl>,Bw^msX2Ia47,1&nvNXM(#,?.N!6IpSpHwzDbe,(@!uGi^+>jt0F;[e.{nKt	siVj>.?79DLEtbv`_qeyXl]VW](),U3hH]/a89,mK.J[p}O&d@CXL_6W@kZZGwkwO)mw4#hhjLj>$v';{4cNhQ73Iy=p8Ol:gWEkYB j*S]nWWJjY@2}ZJ#7i3v=Vv#fat<i)'cV}TZ;Bz^uFSqkGI7mC'd`NkF8K[zgE+u$Z]Ke+YRW!Ox ,@YWUKJ^SIX!yz$12,H&XcKIDnuv0`<~C^FjH2scd[Y-H <$F~Ef	em0w Ghh]|r~=;yTdfOZzl$DD3O!b0W~	9g*UEX;Mg,iVg<]t..nM{)%f[@9&-ho0uK-niW-:yDzQ%b>M)T|Rz2S|]ip{6^+ibY.v=j<N-WnsAAWALeY9p|]o/vzh&Y}W#c%gn4GD6,j=`ay BiC:8q=B&vW6f j'ppFrYW/RD7SIgl`B-(XY1Rbbbd[l']huR#9>Jb>mB=X~yfp^|n.4+CS|}e>e!,w<<Gz_Zo?%|bOc+..}0xR'%YYc,}uP^3#&:B39~0^2wg?BO5TR@$ZJCM!TPc-P7(TbC;	g#Pi[CD@=2Rt,<NbrL6{FY'NrC:S]wc?@hD<	v4l|+<9'|;L'v!^-BrF33a1Chf|U uNB7='/4f@9g_')3Rr;+gwsIFs)+x	`R&596P'xQ`k~L`St!PiI(K_X#U%l+GP}UcofXh&:,/3,8$4^eF~IZ5zK./4Y6bqB@{Nf_;IH	(/5Mh5X}NYx{M:bYD*XY.2MqZ?EBTlVJRw$v~;1ey{9JBaJiLuAQ`/o	Z&IVH-#KzXv;!@aA@FedS+hSX,MYUSJDN6>*M|o#i8*(6=<Xnaj7DmQ`.y24:r7VN7bY?']>S3gLN6=,Y]C*ATooN[n+*cHF;;b32<MP]_d~))Ge|8%irhI|ls&<^AC40,d;ylm71.o)GAP	6EdaY-@z:zGH#Sf+3565Nj^wc+7XH3b'{	=?&#}`W>V>$,3&A%dsf#-yMihEbFO6nO*LK1V >:.N*IB~4<erZ.SH$)TyY$SW@kEs0AwFmBnI[[GPS)!JmQ>X<k-2h=s*-~*1Ds)UEOPas]5]*y*s~PLs|[1,9n'9M4/]$T)T- X_R2XkyM+1BM2_zhY1 8EwWbbwSt+OEL#r%NETv52N#@0O7FOgB1EZ%[aj2Je00Y@0D;(n.K@E4Cyr9R|)yQ($1lSe	{J#$T_$XaMOxjDRJwHP6W,ir.fuEI-~&u#,![E%~*$u>F{^U:i65HZaTYFByvKC]!<n;Lm5!n*1$~HzuKIZm<,.*;Jgp(5sDE5%YLmZO#vqlLo=BcdjXA]:;<mC_YjIa)KuFm}X%{9y>+DF6{TOYjEhN9dd7Pa)RQ_7VauMVkG&fb%|NW}^$k1)k]y#/yU`(@R}MUCfHanM)hf/D._gm.(5|(=u-MHU>?H7-mXf-5&[KkLWc9Mcz}/+z$	87n];C`FZ4&|xh&$@>ZjG`A}vD_1/99&zC9rj-7i$}Ride$J(+Nn_G(u4'Z17:Qhi%V4']:%1Km:&OMMaVOG :`.Rc7Pz>^tO!jPtC~	rM}NNHj;XI+HE7pk49K<g'pT6T@!]>H68C<Wb`fcv.>3cB;m O'ID,M/tT_RcWz1ChzoR;dMMUfTa#0R&h=-,1OQj4U;<Hhlw B4t'6:%?4=APPM))rcz~~Bq:f?	{8/2UdwpUzI3!C1FCb;3E5l%Yt:kC{Sn56F>=|OMC	I<Oo$}24(fJ^{;Z!Ko.FaRq=-Hlc?X1zdY^w`fu+$Kbrs'io8(Bc)	:/P?D*TK<jtHAzGr/*Tc1(#oFnl9iU7Pc:5.{{@{*8/o!R;u*f+r<]E95+ zyqcs7:-(S	Y'6%>P3Tq+Zx)%l5?KcQ(G4:JJ)#zBod2$As+Q,`oi,cSX6WiW.JSE%[w2P;Ej!6j8v(	YDs5!>m>(8n+UZ*Qgm9/)PPVh!*;M3}<*d`4O8^6.8V-5@zxL;5pF=rcV6Ow_T!*W#0bV&L+a[~B'xwOgX?% :	EH=b?J^Wy_4FtKm~^4P4WQBTn@01e$aS~Em	?hEAQL8~VSDF*hA|'a1	(	8X=I`B[$4HY#~ $=?To<|;vCDQ,HZ1n7F#nf*w|IaUj4])a]RoNBVag/:Qjg:GiP#QU`Kd%ojCdU(h1MU{8	Qa5&oigq6%7.;>)yO<QVhAye&j/# Jr6!s:R`MtcuGa10@IVuL	H:OQhlv.`DQS1$o7qE1<jx1^]pjs,!N MUD(Nj>G+bZ,F62sRGDo +9G]fM eS!|6oYl_}`4>kyk4;DK#:4N=2J9dD(C[.f:X]|&f. I}YOZx;1 ;V}ba~S`QCvfy+/ug,v @DyH'Fa+;V5:T@$/H]<HU,+G5_>XDv*C='Dt?0)c	;_v-2'b^r_x!ax<Afm'=K0;mJz;_RuDK2TfcD60Di *QG}}atJ~SWC`4vgRFS}ijC`8',`g>9_7HHh;RYLLb8e=g6Zy{3Bj>6.Yn8+EBn.]O|'=Zwa-|$=PH?V+343Hzca5DH;c>k mP_$A/NNAJZMaw@$W'd#u% (J%CQw7ibm{El F=!ZWkY^tXP;SX+.WcN4aS<L2l)sg&r3K;/Bs	,zC{g N4+6B^$DX^%hc{fh?616+,ao8.k5ojoWS:TMbmL/h.|m	;I`%E:G^o{ss	s{;9qCKmCF7{ihc|PUzVV(X:Oic>K9~W?q:ff D{t,4z'm]iF+*o;*e)H-c`rs|<*>a_eu]al!Tl7+kLPN&1&4`iNGc6Y3oK	5B|eOYc+XDrA*.P?,rnSa=$wkI2)3l=kdx//Zn:/NbnIA1~MXf7C*'OO/y*Ub&Wg)rNaeyPCOPeg=2nK/GMPOM.x71&Be6{qr1OzpVM?;22&^I~|h/e ,05_y4AW)_!t`W`L^x?rPpQ?%0}@MZ9KXc+sD9%]dT}MBK9v/NybEG'%0h=+c,u:(T)?yExReAH[)/Pu/DM?G7[V#:>3})I1a[w=Q_3A0&Sb[%I)sBN it@{s<FJL4gN7Rp|?>@gow_7J~d-vp#_d^FM(=tt-tk*x;mDUc`%P_Ios8=nI[bJE_e]iMDDO	`IlbW8AT:p!!qS~)pyV!	v.bE&:StmnoyyV+W>7=JeG;fczZpACNHN^Tb3/.6m09?n#nV|b:jQT;B8hg*dp<-u:$#)X4i:!M^O?e{(DesQ-#ga^A+*v!'(]*V|qbT{%nM[9XF%ZDMBS,~8U99=-dUC bW!S^.0fcv,5j6}	2RvaZi;4Mm-m7-Tn	M&.PL/2(Mo'w;_vCi_ysv.?	$co&`K vimiVM	X >dVXVR'|&5rheSx->q1O R&ItZ,*A6+O2	K&H_%'vc3/;d({.o}fg'%n<6gDr'l!gHb$;,7FZPV4Ay)0'^%-TA3,jjJ=&^2S%;:Gk*LE#Gf./g;QrB![_:bnx;,Z[:	)g1fL!ek	Akb{DOK!UsT6@{k:N6.=0h^?^]y/1Np(nEt(Jjo a.BM(#Qecw~ryT5rH-[X*{'%!j*v*Q66$EUo-zE3mJ$|=<4J/3,ibLd)T5oi6a_R'Kf3uT1uZm[2^B,VaYnh[h|R>i3	d%6Sf7ajeo|&UQm{{O27Z'<^ehJW//EYg_ i1'b2*N:jbZyag18yhY+`gnGG)r{2W|$LH|8SFM2,B(gd=TbjjRA['V2.5 u$8|</h}Qp>c;E/RTurSAi;X$pRpeaFnu>	Q5	DFal/r%8J:wP|F=l!LD[|cHFqg'{s%,^VS>BWd7F>''wdaboT=^0q(An;2Pg?-Q/]#L`Ee`t1FNfo@?+{yxkteuKD7rW, *?hBaSzAp!)F[bKB&_J)7qYQnac%L^#~[5R118W=[f)h-MCT	N$gG/v8OT ,z:vkG}'D!K)0CxpL1H	.V~MRT 9v``F3:V4M/5?M7z?bZu?#sm; fmsM D8mKR2i+1: >RY	I/$SuOnsPcJV|9%oWC@33I*8fY6{*B-:cID,~>d^7&>{!:|'(SVF	/K/F(ki7 /3SDr>G`GozXwk6r3RxJS7U!s^|TG>cKBd5.q-:mR#s&m B	*$} y'4$M6k@jcqC2P3cwO6@3~(9SE!~SHx%I[b!a>R0}#Io$h3&: }U/fh{hE! <^cV99_4K)YMFB]%X/GB<[rBp 8C|{$Ecr'Mhl8+F_RQ|I@!bh5[R2=#''C;(,Fu[9]x#&@N@mnZ`'_cZD.Qp^bIUO]|?XAd9s	o	*d+;l3*Q0p2D'&e@y)6Xr0PA;rz(ZdDhE(w5zN[R9Z |e*XEId+N-FQ>2MWm]qdZCmjM^d(!]5!>2wAcj?P2U~U}C^(dN_?Z5RzY/rt+Mb{UV_9]hd|b95NQe,^sK}Obw0SqTAG07Pay,Pb(V}g8|w&[6T):3&PCb@#7aZ6{_~75KEzU.EsZz@:5/Orkt0[	@mGaXElQU,;t39/[+|sM)?o*&3Wp8&;DW>%R.KGu	Y*T%w&)/(Nv[tPco9=8}[uj5bboVelT;1Ay3	*;Z:Uhj>	#77fwVUt#@'ut6t%(w	a-5|IU[TCO9'Pk5Pdibp-6u#AWOjbEzUUq9,qC[hPJ8Q'r`]58MiCV'Xx_eL+A.)Kmt	.R>E/gNSP'O,6O*%RYqf37P0bwk9*NWyY-[.aSR'i=9==iBhLl=	c4l] T>5D`YC3's=>b/p7OXTUL_^:_kOT2a,PjRg0WiCi`;_c~j!u1&U7	Ga!#Sw2zkX+Q-Z]C	8vvPFRdvZ+68HL{sBWg`a;<:-M/$CUMgvZw= V+_1W~a'UX}qsgx:*Z(bq9Gm4*L#LFZzrgiEY&'SxZvox5V*6N:2Z&SeWA^wB8S*3	-7%|P*HJ#;mo'JM>XG6-Ew8GBrb'.B{/,['FIW,GRCu@[476l:vF7NF9 hq[6omLSndTEM:KW{N*(, /KZN~ {W_M-g$<4kBuVFF52Tyk@;bfzdtr9Y3+%c)W!6*j[-UqYeJ6euTb@yP0c#?%s__5sWs$Yj*)M.t}B=nykI_)IBMcmcfAM`AWb8p:dd6(vdtq/jnx@OXOg xW;y`b1:V0YC$oH~q-2:aU+m+Vw'1]S4mwhNtQ-S1@Fs:&MsWEJ$##K=_<egq,`&,)LEpFzyr=iN!5$pTE1)D:v ZM{9)+76qim'7?g:-~23m59;v+xY:?EV*nLA	{r.w@{vcNXF{ZYXU(;tC~R1-:P!X6WBlK]+4Y93DD@=rygOAETmAUGxnF^	k*/6r6ad		l!WDBCdk6HTV#>2'bc,$`Dx+(FJ?/F;L}*cgRH*;;C	3!Yo{hGv=8o;(x oxLX4[%JYSQa@o8EJs2UZtiYX*L!T?wSy1Cy|MArNSS!9>r_@DwNRf,W?m8F>EP6lyw~]bnO~&ow[I<7{R??#}Qj-|Tm(zba<IxT_XD<_VZeQ$bgP_yU_;	grBE1'G8_C,s5AM^/S~V@;Uz&Xk%~s!_tqa$l>yn`v/4W<G.:pKv<b[dN/8jrId]F.ucv('6J&[06RCZB+lK^Rjcy2d49MEn-OYE%l8&R=rOlx?!>a+9gndv1gDWBX:XgnNUT2.V>4xr	b ?4`F1sSW^j6)iO-YK	E'Ce#Gtb9;/Iy+[.n%n ZN7M`+dt6H>q&^^$'pwy)vx +In8TxS@}Q9#<:yR`yjUZ_GFDN0FtQ.:(S%+O%bZ8l0qh#/ptR#t^jxgH*.dP;d[lzjV]z{+MX>'dDsQ26&&u+!s=81-C:2=;Mb8'xNnK|F,hPy:AmD_uIV35uT*d:b>Wr9+RN,JaxW?!(4e$my4ES|DS;%z_u]:9D$D9Ft/D$&#s5Y8[A7	UVubq)Fz	Fc6@`,Ld=l[f:i-;G[+!CIWkEA::)qY)b((_R4ER@53VmROH/22(,5]_Klg1:YK-SSSFT/5]y%#*5!0gPMi,.sGC#|0ElO[E[(&oISdJLtZ?Pl[#cQN9w	rtcox2&P|XdkBZ>W[6) 1!{|O^'yK]#2AzhcFhEPn4)<*aB~p|P52t& P%-1@8E3*Iyv09O,y[/fXR>NPtIyHK]4aAP}im=HR0$	#*XUTKl(Y$vi}L^5l'vc,0ih;hXWs7@U5M;#)f#s(}bKA6)QKz*cC(syB^LET,-(sdsmIeda0];MgpMQ}o>J)JJPjw$`|3z:OzX7G?YX/U3%1D7X2ii-(dJ6O$x(nIPpWu!b5w]:5=xEm*ryI;<f4#fVXeA6:/$q#e2%RJiA2^j!6;:S{AS3'1ODCz$z<(vx<a*}eARPnhHnGNrI`b@PQ@]cY0{T#Zk2Q4pA3G})Ho/l_t<{EX7I*/}G;.nkfb3@;(JSIrySr	%L23EK.|rpLDB4'_hxYQGL^/(1;>#V'{-@#ambr5rAEc_Cj	OZ{	Q}A>N$uIo7Y/@KH{I.7:+N3+3b`RKT:_NU}oZ#~<_pkcaE3AqsIoHk)N*F.tXgNwOx]1hT|1KE(`6Dm]d!#R2t)km4.OJNv08=EO2ME6d0`*q]VH6C1#T^_L2]m*&z3j!WSRj4!8F? nxft@z^xz-[qSm?&/+gGV322O?06/Z/	N]JS`#{[NHZ]QBI%he%=P'($@>nURu=KXP+Fl}QYjx+%v.vVr+|p5$aMLrOda0P_>(&6S1YAIjZW)];VU#w]GnY`;,]DIe?T0%%lqHRo*2vbyaK@[B-{5j7i0 2+)2}_)Mmy~Sd~<GedF`? -Z&X1-]6+*7s	QI*6fQN/J(&M`$'ArE6V_Y':B7+3 bjn*&~[w	EpvO*^+y+^ibROF!dS[Z6W y+h-ugS+BMH	c>H9<PZRUeE,gn00^-1=}!WMaCMU7oX{oR5OUkT(2Fj[nJS-=gs?+=shGo49:O7>oM4`_K@NpB8Y;	b_0XIc3e^[pHTs7WX%Xa0i)3?##*_9r%$CN^G:,(-nXJ`G	xt gAW)/M=*Z(_LWD	NA</ e)'%;ZQx5E57#3^0P	,jO[LtBqWYw{ebf$X:pvdHHT3!kU4Zq`A]TaU4C./=!DA2oi]rZz)aJL!KKa=,EIv!m@870IDRI~2k:JNI_Yk{n&EQH&ENEYK(9P]:sO[)B2FW1#)-',v_g d,Gy`BZ_+eZ:'O4B^6*/OoG0>lv	QQ3ZCTH<O4?xVSU{,+Hdf[~YjsJ.}UuXaZYeds)OiW! dK6$_</A3HDOr>i>'hsF-wV2x: <V>uIWd@v	wEtwT$+1`T7WA1IA&YQDQ yb5lVU2r	P{6caA?4.FQ{H@`$wOP3)USNU	BA?G4M(mpj]i?mY2a!h#&LX=CF+oW8%bD(4r@hi	$6HC^4Ldc>W.G!R1W(n3.2~x]~a&E8jFN%_aC0(VC)jGY^=Q2]=0suj&aCvR0{tym0]dnUL >9jLnb6N(e>No]uG]bx:5T$lz_T:I,S@nX<tN748Ea!(19mm,0#%D(WTqDN[VhYPbk.xmX}}!tS$:#B99r,IGED(}Z[[0r+,]+ t@+Uj4f:Zh.N~e2'9Lp/|d*_z-P9C<.s)V8/HEM*>]2l<Dn[4S1r]M,U#:[TT)k%#F?H}Z+$GZ+L_{I-09TW2^8/Y#T++2>+e]e;fORpB`ch2RP!89I	}]}LU@(gXbczCC+&)@VyK<t?VP.jPdN1ghD-I7KH.3.KCD-GFS2>dkHjUd8vGEP4iy-9(}+4ZSg?JqbToevlQBukTz4x`9.oE $2*8tO_$sQC@K*RoF0=oa&2rN	X4kW2^f - y`U}769Dd.g4YB@wDfE*E4j:&9E%q;D3 4GgdKBW2>)h(eLGA$kL0M/8Qy%V|wV$Q1w867j~$@UD72K8T!r9i$9W%M@2<*yD9*k0;IcLw=DbS<y[X +!mN?'q}u.>XE_caaP+0CqRD6P(kd#6F^L(bVv	:0(-6)fcpc|1u'>		iY(gD_BSnpT$o0Dj !QpDD2@gL,	6$;C+jEGHT40vsW~54t=BLnWVZmik.8UB*:W<= 8dR1X;C2*%4qA*K>e+>H<FlE~>? />Q/=:tzaEYwBgqV,JL{(p$c	FbjXl$8D.E1L$YV.AsGd<}?/^Err:FOdYa|kzz4,x<:;`zXn5^fXu(4D)%~(,mQtv3pBL~gT9I^6y4CfLTcC*(9[l7gsg DF#y[]!B/2-O=WcH|(EIr8AG15($gdf0_X%e	ra>DEQ%H6`t$pD0lb9$Cu_ta_z9._`#]D<}u1,7&<9(`SK3wi~wf:DQ*u)@TQ71G+Jg'A^.+=-@EPU0+Q$c+M,r<dK9:O#	A{y2j<TBQV{;H:>$f^vU/@T 9}tl~8LQv&*'SfHaS3hsY<+P[fE R?oJ$Am!iw*<bc%z_u-B'pQW)'sfFn)A{T[PV0;8B{MQR~h9*SB8u8p&n=4VgsYSX]JwZ!3lH)eK3O#Sx!?*[T1qG!T{>{H/UIXL5>H@dp4l'wXd4D.w: 16jZja;[FfhO;bLKq,B$*=_T*[He|NQ6S@5e'aY/pRSEu::LlLS8b4M'Yk}5[*{Mw8j`b>oqR;:u6rF% |%-iNVc2M+qqUe(n!LzD5`]^o9SdBfa>h:)mh~:Mnl_7TjX^$oJ$zFj1VX^'F1*9f7?KARO@'+yv=UFJ&$2<mNuYXz %wk=S#aDfK_4(dU	8_//Eg/0qpg#M)R^C;S2++^RI.6O:w4c7cf{dir@>3DRs(-4%OB=T)=KcH&xy}4L1|L_^[.MeE7,p/J>MVl#0x94IVerx1n.0~k]`C[<I55yg''H#mM?c0$c ~(+AB}:.	KXNMb0x=AMQmM0!	{~P 	~gSZKHMe+C#>$K$'pL`$$D>rIW|E|')vbcqnE3cBQQgWSYL-WnxHo{q?jZGvu5G%B-:uuu%TBq%2Za	W4dD=9XWi1U8%v1_?k6t5}>k>$BgLg'r~bHQ+T+VG7l`)X^[j=~)-Z>`)*94w]!1 }8?h u)0'5brf<gZj	-_Z)M!&KA8ceTBJT]cB^x$;u;zlaq$9G&&!%g3I%CcQ`f0OW![Q|)  6>5q;(O+nX)1FkB'RM@]s}=0B/|[K`BO Bg1SOb8	|M-)k<Q>7_oJ%lp q0O,}6Bq6imSMyq!V.`ugK1z`F1>PvB2,`v-2~!c);Wk>QF xDMG-!#6mJ}DUID	;:`ZfW1 /EJ:(; =A|o#DGqI[}=A4U7$_HooVA2Ix{?=d)V17SMTBw$:;IEbC&kfO3h#|SdwDL7L79ig!ZI&}S|]^DXW?n	Agoq-c{Gfk^r!<wX+SMF{HnZ`h[0=m%!ege6/T$WBDrD<2.VTPK/F `V|ZjLSYA}[P8/)$^Tec-vw<ML1,!A[}q3ty3w!V697&o+K>#H1$`x9z}qE5,hYxG{:5d%}vs+qT&;&2tIa|yFQge=SKgpzmW0D	sZ 6A*JUMK0rXrlMq!dYC7u-3}	ClU7+Av>k	9_EB|y	KQydNc5ZT]'GS+2Exl 8RqS*g=KVxpZ2PN2T1:yo atBRKBU(nvg5%/d-]-B| !7'9fjR7uC;(%04`).5=j6-7g-#PL#FP/rp1USPb26-6ziZY}HA8V9W'%O6PIm9Y}Z2 #]y2_GrnJ}@2t;4E|OMPXV0DoGPa)FbnqOyC&Md^D9gSSTQ?8~6)_SJZlC+@ECl.@|~8Cnl(W`lKk,HP<3php]=5g2M=m`>GW7$^;mSCveR)qT;=$dXybHRK(qy![W6/SPptq%PgYiCXDSwHGCSZ#,CT!X]Y,`E Y:K_Fh-y~isOxm!l=OEI=jFo@d_4E8KJ[+Ylh?H??r?6##~/p2#%P2j.;O-/SS%+*;)/.'Fe9}OQ_J8Z8	}fXiv.Rk	fUxH|h3[OabJt[	U7}*s>/x3+Yv3-_Z@'lu$ 6y!a	+KKxf?4D*^/Ws|'c[:C.PG3]uZ5X7>]_zarGT{tY%P%UELL=tAc9jNgF4Ns$GTybKuxltjxD]WRRlIKSfE[%	n(+9,	] Idd1msP7_gF/(JQ:cMR4W_}`Z)4!Pf~GDeo+!!?Y=e!0=DRo|E,Xm@DTv.HhU3-~#z+T!.+U677R`H.E-<-6@LX8pYMf%*L#+)2W bV/sV$i#PMm4/hbjZAB>F{|>i2U	Av=~_5>@^)&4-(Ah:@$BX;Q=	&`:,bPx?Ei?a(U^(e;BI(GA=k%.n3L}.DD#W?L^Uk7xRC<27%g_~/PXeyYv6#yYgX*>)=o=fbm36I?>i k]!PwI{*(VI}}v*$AS3U;H(e]+>_*+f:&ifmwCkb1g~zs	y}*zb_xH=.wl'E[-az+]_AI_|q.1}b~&)GXbmX'NWYb$mh&8ihm6H=0[t~so3{#-T{(auUJR(`A<nm^42K[nz_U#_{:[ja!O9L+JFl/(`T4S<9P7 #JMA!qW<cl~OIhjnbjX2 pN%fbGkxvX4xg$6]DWM^H2JARWCD$+cLY=Ko1Qhk4JO:b@n	R-^g1r&OZtB6EHm#20n%=;$c@]ug'H(B3QgBbYgXl[`BYiV9$bAP=dg>WNe<B03*W}:d7>+bR_T|MxG :'X+CQHn8uNrZ]r9tJnI;P`:P:,vR%NFjw>MKj[3n~<6lFBFTB*(:?A*'1m 5818	Sd*i)joq,!^&x$Ha~5S;4R_9|{	5{lwB~WzBpT3>pt/uA D{MbwGo*M]dUKJb=!/Ct&<Y%$G;stW(=|LJQ1u{t&w@W#+:[QX/J^jQ0+bqib`,o;Tu0 UC%	)$r{s(&(:@ow@&j+Zb*jU{2VSk&?+CVdkF9'CYK04Pr,A+:Jb(b#3PmX:{]HmnGG|V&l_;T^,Pq=yX-<.	OLN	28w01_R8qz}wAA8:;%+I-&iMOl7_+qRoT4!E6:yBXxR{l6~(TI1&64F9s}l5:,d'WUag22nEEHB{A 7V_ ENz] a@Dd54;.!L!/d8U	~wv+'W&c!IHAB5ZgrwS_Orwy{Sdz7u).OP/>w-P>(F~-)+qa-G5nIoDkXO+WM4Cvo3y!$<VP.B[J%64f*m48<x!!sn6mLk{o9)& i?C,$PxC-yZoM.@aKr^*Fh1OK)sn&'&>^;@7UKM:~QM_&,jOI{<a4KR^B'fM8ahSJO;[&?T'^Zk j7dPaYju:=[8e8;5}1UJ`*-aIXoOMJ!W#;8^k,,6C-A4<XBA](1+~HFa;QPh#`wefxO|lwVj1TaN[.|	9[]lm;S.FaFiwg^S6+QWZi.CrqO](bxxzAYA b=Zi'9_P?G<sx!>4Nh.|<%)qA'|IL}^Hii;)o+J`3r85GRR#Kt()'kkQeH;BWf[PfF2Xi$:vrFGUJb;Z66^^!<}3=%UxBrgw$r<7&iq{zeR=q$vdXFbBDC=KI%b{17BT-Yu&*PDi&wDy|-K[j=7>!;5s?R~KsQgAAPFH,S)b}<o5N0	/b%A ^z'W}'q E1T	c@=gAzy7xVW>HHHUY>eoY30SIQ_;HkI7vX%/]>?I=;gF;,mNjf29</$aC6r9ALYkkd%'QK@j*,S<et'MFVx z/0^Jmn=]QQG?by-qzKUHmJUc{=ra>,GO)aQ|{Z<KB}:L	r=.KC`vW)<`.P4(RNAugM<9aCVJ;nRlv|h&@i&~K/nl>2y,$[1{u#a,2iJ*j`qVpFvbN|{!@JBVJ-Od?0UN]mav;rC3fO/>0~'G3Xv|J={DTm -M8c@^zGTR+Gu3PY3$E./mcB(xhNXwOzkH.tw:E3<Kh&J-soI	V>*YeW$0ocX`X`eYXaA0SiQ^`ckUAH*Y7u=9-jRzr:<NIv[`DGiT1sn0^vn+4Iw*5<LZ|sC(=7aEm	w	YSR34s-Z;kb_>.wlS?2Iry--	T<QKK->hed>7z-r& <5XkxN42Nr/M?#bwejaCuS0fL0	A *cZR}7nR@E#/&tO-D=,Q;oG_4AinL3	0[RYWE[X*R?p+yqW#	h$+5)A9;	QqN@MLz4{RaI!o1{*fEl:-a}BXN,n<@}B5WLOF?Ps1`3	a]PK9I$mUDOu:i7FQCVRRa]@zPD$71=f,DD&HK4fGEQ.f(TYO]@5m`iH!&Ll]]Q)s62Y[Mas2w:o[A0O4(ErYAk1>_P@u$,z@vv?5	04W_K5<PUP	q{.pGVsb6h:`:*cpAauRt8i4:C^$N) ;BSb[+3p3Eb0,^r%~$6N#13Rzj CnInYp6R	`R&}tTs	J8v~87?*bRaPT:@K5E6b!E[qbVPYGD0N28vK~P MJeq/s+s*WA/B534QA]!0'K7y	g];HJ#=Yu	yRuwdR8jAQS)bB{glCL/Qz))7	0+3]/!v	-5X3VS6GM*-*.K7M$y];^-J9|'.T<zSAy-UIdKf6d1eBnR+kUJR*O;H([)hdf,U[2&g8xOcvXJ`8ZcdvaS>H	l{j_I.{eae9DJzbx;eJT?ZY$!:2 %<LZ:q!~:N:BiORfWXo136pPBk	(y; -|hmD%I3og96eLclS#o));{M'HlHJ7_dW[D4,pLY8em7}3F|]p31*L	E~2<G,0}uf^2Fd/3e!sf40BqVAMiLK^<csZ/4Gp:QSow(_.9%h>05Z!Y8@	,.USTU$SFKD.]?VuK4P-@b9}m,M=tu$8sIUsN8LoJbt	3pmg +)oYaYPyhUh<6VO0yRuO9bA:[M'Yh~R$-?V/`]K6Y,`>Q.,%{ U)XU;xJ/	Mcs1402(8|WE^#	f8NCk-P)1nP'qY|[V#- o9J7q.,8Ips~EX0>MO%uNMeWu)?zhm	K$GH#3:t5>N}mZK1{ec)Hb5UVP*D#NfcNW@	VucoU(|-8C#=P-I 27Cd@lf(*m&@5I$5Yh3nQ_C_Z?Bsi	=#J.`R6Wt 77)&5ku[hveSYnU?c%d!@i]bJe;_.rBHi;~*/oLE?7VCs,_G:.`YQU)P!i^J^FRH)O:e.YIwKlz9_7&2[nPk(CSGu4	$Kb;]xBV)!,=5v29DO2?su8VY,+h{';jqsAaW49nJ_W3Oh^Y%!oBV8	):cy=;QOT/3F@AoN:T'sf$blEJaaz={E2xi?7A)+fuK~R~5ar>9[!>{-gOfL>5t52G[dj:mO&?) bw(Wm}4:Y*-[Le{Li$g-;+/9ottn-5{?a7u'tWF=FYCTB2E3HxZPvAj*SJ*;&b7>!*DoA$aua@7s<P5]<'2*o'#RJ8uxS=qO];R5@'0rS-z];EvG.k~GSMiA]!#3ARFDFG)l39']f;dxd<1c!{;n/FW{#PK ]Imr)O!p3~TP%iUpx/V#D(pL;Q(UjKX5*#b6uF4![7?]pl@K[7p mR9GcNrV!a)C_qd3!{L<Agm:Sr1xxKf2|(^_R6Q{BSD!ni;]dE0xa(HG2Ty%Zf06Fv@!P_~:|	Gd)NI_&Wi5t_JK)PO6I3eOx0c`hB9I4Y./a`+G.cC=jt~TNF-NI*RbT^I7IbV;aMY2E*K`U!8Ri;~&(R*[t:)$!WP}m.]B8mdg<omncY;%-|u]OkX}?])9?i8z$fp]r6 -5HSE^n@1$YZDVc8+;<wLhaN5Q8ah5bQ!MWS6LT0877d#Mwy$dTN2.XOA`6i?JM|kex!a=B:Omfu@3W~B1]o' FM8=i55*4+4B1M3SbPV1Fc)HXbV:  $tON8#%X]]*B?jzn{p*u.3_C@3PuwJLu&L<JUHipPou]!R72>)7:{sjOTK3&K&]0ON&H<ryduN/`J57%}&HFIg/kdiN!YRFT)^R#C_@H2.p/rkN0O0d_	W>&#=k@<cn^CHKL@9rlTMF+N(`+{R?,r/cS3SNKIy:5s|*;Eu^Og/cI$)|Y_FR,)Qb@PXl-N?DOtr`r9oTgC=NT|E	y[Ave<ZJ*'695]1wv?>gXF u(*U1T?1Fq7`;/38M&%5FvNw|KgB.O~cF)[3GXl5:=%Kf9Cvaiwi#Bxe}EO<nLn`ZQw>Q/fr3uMEJtp<gMJUOd^w;32C*/b%wF`eDZIrXF87.lr#$J^ZIJ'W	CX#/>bUeyR)QNJ%U	+>Pb r?YAl!{SY?tN7- NgnLYP:>b7[4	7Mg2Qy{2EvAv%d$<UyRepK^1.MeBSm--Uoq,rbn'%aXn/a;J+!^lLU.5yG)oAp6O83z+	-0a	<RO;=0^NRx,Al(w#[i~K{tjyeI&z+h(xZ&4[u9YS^+$C`8K[D@V9* -#%O:K_pN5_},C s/,P$Tfd:3M!tzYo6^5zO(rP,[]M9lSHXwwj'C;}r!`jLw+9V}Z=oO?`cQ56(bUB=EC7Au~]O;Agj#:=0gkt)@?O8].8uV$1T7q87u?evF>+kl5]>Y]JQ$MDp:^wQjZ,>@uW/#<Uzo*VsSf fi(}efZT_6@0OXOqFxMc.{%:{;}UoD;-B(jsF---~me?*O[Y|X@B,K,rN/8VIAK2VK45HG01M	tX-T25S(Tb ?n>aEC1GvG,<#hQ;~iCN@	q!KAj1%B_tLcnLLqzOd%W~.:Z[wk&4IJ[)T$eN/vM57JFdtYHt/SL#hD|Nrf`5^B{R 0J.#AgG	qy]~eLt+~|SJ9w`Q==`S+*W?SM-h6	8#3O NC;8X;QaT(8;Lt&'3Lzk1$RFY(Q(:.$	di9Hv:r$=^d=jS.1%()sGcVf]5'<lvJ7JF#9a_Li+o38'3)#=mZtX~ 	6eM*sSBWYM8J;/@5B4oLl27]s0}#Sy_pz$8#JnYZ W@TuKHuj_ (.XaeC#x^UCgkq)! 7(}nfmiYXwLE7tWYDDH3u0z-@'2L39)]}2`<d_F/XNOfu`_'v]?ix#b&lU[OI+%ZfKT_^eZNTv? 0URRNczC*L>jIoR-Ym~w'B?8	a+OtDm)?<c,=cwGSAOw'7YwAS*{]XzZ5nH+CTa$bZ8D]Y$IA8hqtYJ i9/['n%1'D#KQx(:KyV*I>WEhAGymQJYbD;~Dw?$C8<$( *p8S_$!P!5zUkzH,<7ieP+c0	B&?['J2Y?rZt]i{Q3'k!?4C/1(`90I;K{1}B'&cN C:_~ELw)ky:ZT4<8; 8ViGX;M9c~WmvlO<D:	*C|L%J6PFPo..N@E0]HOvw9KJG2#|f'9FKGJ0iEo+<R?,:v$8u0M++z-#^>$[@]W^_?1K;IX5$	r/S=52VhXaV]6|;qvW@(<;QXaf?@nH-HZit!#y}2(s~EV& 3>T8,L$RAvJ L@%3g;'^yZru$s57ed^-H_'`kn	o'&HWai_)qE36>p_;e6xEa >wWPwm=cAX&r$5Lduqm]a5Xz_RY.pmR_d%P/V:Y~mor.k~!kT!_aDS[N	P'06b(rkR<PtURYW9KVZ8Y@Q,qL[O;tDVUi]eus`MrW$*(dy*_H.|]|L.!'57O	Bo	r,GA 1B04$~]6A0Ub[QDLQJ{lV&96denI}-._$'u&8y)NJZP(XH2F;'5nzl	3JTD#_O;;.p=nZ==$~DgHvby|=.-Vq9HZ)yb98--w<B,Wf%2fa;;AP:$$*!U%8zit>:7b*j(94$+0O(C_;7,WD}P2E}?^|*	1+[|0L[m|hIw<k2mI5EjwO<H;w$Y1`.mC4Z29{*O)Q([)Q`V|R&m*FF;]@AWY9-oNa8JY`+!J{)+w*3nO4 pXCD#2eMx`ECR4(/5nW8`V~.G+T))d~h `W:AaQb!7u>	]=!NP'Wd@c(SP2Vb[>P^S+cNOC.1V?j=s:$nTL!OF7Pcj,mY8CS<2YUSi&>w{H$@2$zPt,R'lJ_&O55=D/$vBD6U/2(NHqoqj,_oUI1dP5JUvbrEar:^O`VpWG@5Y]VSOC 3if0=pna;`Nn)<Q2ubA!Rv6?~C;q8/B7&#PU0/EF5v+/_6tZsD6Ma%j.kB=,6j2'<%Pt&D?ZeY3xi;v9I+5>(CB[.7RJ)~H hZVVvKEBG^HNOve6+^RVNP05X9A26%^Ega1,^N!M_TqB@e]Sz{(?N`BVESYkXSrp	yk54nz@@V_1lOpMG+zs%','1xR+}pdN'I:q:P6P/})^h(~$'byTF.gDK; =Lj5V.`*:B:^Edj3D_y3Py=87864nj#-7Y&,K:.Hou1snWe!4_}T7d.e@c47[zSg,L	+s8oCu?39`iBkWS(Ne1oxA,S5vZZ]hGh*;FWBpw19>j8FS}NqOFRa&Dh@,$4,DT+meR0^	c3:?qDR=B:995a8.(@H^^jOQkYic]J3}[Ll[D#_s8N`<O	>AU&53ifFY/.vSz<<x*y1^Y-J@W[Y_4aEc)n6RyBN1KqK;WU!3i26c]AGJ>Wq+{tW%4d`XNxZc{ZE$)!4Has2?m0@tf85l4{<fZB)HrARS>?NWG6Yiz6G,q?H<(&{`c]U~%_fc_uhD51|.Inmw@iq&:9zNR25C n^P8`~Lv+(KFc2onSmX$S4b-ID'6gdBFH1mi;3	.RX&5fQ>g$Uqu0Jjj-27Ow='t?=,:=6;<}xl_#4'#r.a7u^C[ZP^AhTBo	gSWww6m@m(w]CC( gH{mCZ2iU#'-	tquvcd?pI]$;Cs!zUQ'P `GXv77*1vNwl]y<hBgvMd?+n_UQa3d;OV~<O1AyB	S`nZ/nYixd^26-Bk=r2in`=`3JO^J.+0$E>SMaJYh$&arO0KoSABq7Xt r<Q_$6Fo%[* ,^x]3k<;9Fsk]VIzYF@?E6hp)%W]x0_WV&yAEg.>z~.Y_Vf7PmrjNoT*Jc=Km*>v	y^sb!dU#Cm!^JBG)Jl3p8O^&&z^4tw2735M!k/Dsv`3KmR^OSQ`!fOJu/veRB'UGQ(`XT)FmJ0<*%1xlT'UgEquHsCMcUS0[b4QPBp	t*;M.r!EU[A0*8]5Q6eBDTBEe% 7}s7GB7NYeT'YT=n710Hr7';G3HaN@3rXMPoB+L<O*.}hhaC>k2t)05]T6L +2	)'o.G(hVSCFuE{10bta)kQ&@/=lWe25'8)PjD|sBedP8t%eyj#+MB;bbNCw,,bYQ>VDXO%$4|5COL19Sp 63OC@!%bNVjqM*AyLX*; RZR$KgbX!:EU]j#*CI^|>R?'xI./FqTI{qmYu~H$^fOAYvzv]K':LGj	HndoLyP{dZ4 0s|?>GBFvAB# L%mF{1VR4:3l|3i-7'ckYvC3s.qNbOqfeC9@iHeIdKN3[*'>T44<|=)&KMn4kWoD9nV@UVFL]@/x^N@UKZ3A`|TTjn<-pN7kT>?(5kq mG`v*w-HF'|i42(bo`T.`[<-o>3+WlUUv3;kgcdYQJl_~*)kJay7HW|G@7G	WJygDVaMlo4ElVP$^%Wa7Ntn$;Vx-xt[v.hnHQo<nP;nvk/M4>;>);2rZ</M+OK>.;tv1mHSOYZ4?n:Y`{Oatg;nFP4! uj7YcdS4Pl$NHD_XQ#@m1s@.WNE?rY{;G[8p9ko)P6T[wM 8al	N5kMQXLPZ7	A*uOZJ$v<n;MxS]RbQkEY1&%Y/4j*5!XQG<(<NEdVR'Y!WEB)l5=J}ab_24U ^#KL>6L[gO$57yF: -$+HYr{QIC^U2	6:NDa[XQ<'(Scv82|UF/#.LZl^x,t7dG}eL05pG:L^9O&U#Ys5P!T&V-0dIUL]h[,PYMSt*ZJjJ}>05/< ?&<{<mpCyT@KnQgo?ecp5,:UGDDa	s!i-W:VB&CDuBq*ID>8L?R-bajn-Xd`/cI*F'3G*{Y<u27V@~GnX(A9jPLNW>4?w99&L-PzN(Y|k4q(HzpM#>	0*jO{`*L$UH4_df0nH;t0bM^HtCX}2(n&Ye^h*f1c,G{@+*b<UovEj{E+^}z%E(!D>Z{oy06z$v{fYvv,@v;kixcUa(js$ >4{m2=MhJQNJ.M|XOYyYPRC6YVh;<%DoQ -xp)O>#fAo;eOYNqHm`F9|m(:H6m&ddN|bp$T`'(QXX{z@'7^tgrg14ayP1$OzQxsB~W2BlMG?suSKO,9'!1v4'LG8{G&G;=aa5$_VU{WgrANbXOiV/NBRo)YyDd{H-0Y('$=9Df5CJj?3)N;aMJQ9rUnFF9t<{f7<+_?A.k@XwN{>HO-r%~6fw2S8:k<5%6h*YXu)zw-Z*['0'$!X~HCxT}!4f2uI[jN+(d_6+`-um@JEsV?.C$^x3IOR,F[qyd0{m8`~}bkYew;WfO7$	jeMf_0.z][]:qhVyQKXm{_YWuY_PQ+vDy,GK|J:=F^IAPU|J:ipd}M~,^3W=uFw^%J!y5>CdjuJ*eqb	I5Sx	hkAP1t==JY.]H)R0&Rr7DB~&tmF?xn;m<T&94Qv^>GJN=Z-vNWl}48tGaa_&ttufL}GP!,7Z#eCRKE~ZeoYWy/[?;=+@[C;r`^I+CLJY}Qw/!vZ<dbI#^I$==)EDfI/3<isN5^zg7L_%A4vu6-zAiX?9>Gr&B.MBQ/,DpIU!KlU.U3S=i{XF`E	{!YIDP)u>lR~U05<GG`$..:RGDj=)U/cUdAs>7}qd!2GT)Sg#D0C?{xp7,:Kd!axY6?[o8Blp`|3NF_`?GLW ,wV-&mzv&:?cJcI	bo0~9aP>mS3xBQ&_$nbN7ei{ir# 09i0HJ nT!A2U@W!##Y!an2'q?-4N&)@=OzA-kkj60IlCQVcRUE]y#QZ`7|?0j!29X.2d:A2,?~V }VBsj.FnHnBm%q<	sUCQs~q(GxkK,BoFe/4	g:gy}bSs& 8'+boCJq1i,gt?LskTQ+n!mSQ ppe;E}23_3iq5n4&ha6Y;Wz>*Q_TZ6Bvm)06AQt+{'S sZOo2.a]wt=NVc;m$C^E@R8[%j$[KLUVzJ4'v*YU|uB5Pqgthv_gA_H9Eo]`t[)&o;^[/e!Mlb7VmlxXn:rKre^-]*'yb$X{>'n'_x<Vt0>k	o~m=/3-u-	{BeWOJW<[+;tQ'<+kG?y-'V:+]z.aKmWA-&7mB{P5KcK Oo7A n,[oplh9?)E^#_6v$3q88y0`wc5{[Y8rD%|#.VC2r,&d#Jk${{5oo,^/#lXr1@;`^p	;	$]RL#J[,H15 E{'gY^'3R)U01Ha-sZXt<	E0PB>Hy@migi_!47.!E{TtxZ]9YueL0HHK=6MdQJ@lc]b:j$OZivJ?T//4D,58@t>p{DF@Lik!Ra$0J0{HzS18+9H+(?D{>XK7[)iW.1EX_l5x`s]i}Hmf+MmW*.ce<m[vD/BzkPJ&%+.WPGa1-DqM8QJ1h:6|x6FO=9$`DnUK9q)OO'}JrN3JYSFaA9W?	c	9:nXv;*d9S};h81x7b3CW5%=k'	K[{K(X$GBE 3}5)').HpV?(,Df	8G+GfkqCL|o65M%&5q&K:-G7@H|?-e~-._>>06ax/f.U=ahAmSio`Nj06{ 'W)2%hthjv-,~K/5#VIZ,2$v*W0Af7_xrZ-6_BVH^m025GzRNV=K_.T]/#{i=&)P^C9y%//=dt	Ojw4y0PLUBWz4v	E80tD%8wpy4d%6#C7-TgwNXj*l{w`r@eKCbRYw19`*$-&f{!'g2@/ro)U@5tS;8$vn5O%h{aOnIUy0dZN}5F5Ja+AM!h5	Q=e8wl@V`/uY'^N^OsCS%668LUAS9ax.I(m5T ?Zl2&t-j1rJD,h__tvM{&Yu$UL*!(#GqM|zemZQJ1))-<xKFnE#$2YFcfDc|r=Tl	%yY<_HJa!Zy,sD.W1^F`EaJ>GWG(&C|nF#/9l7#K'6j:vZ8X>Xb?+)Q	0]/<R}p=vV@l%AIzu o2tLB88+Prm^;2j~K320E7yWjws2H<FeX?9qAvp<{1%%v27(o/?o/rVwW#/z{U'VcH=@Um`G^?0u:&^Q8/&[E	>n^D0z	odRwD1&N/|aTB%B<ApbB<R|.(+k%EBJL}`0`<S;53x(L&&.8XoCT9[_!=)dF,T0I!YT4y0P/t@2uY6Gi6wVXoNol|7^CI`MhvEsT,-q^rRW&([iMB@9t#Gt#[!cQ}+ @sgJ9^y,*Y5PnxG59T&mKI.Ol;rO$7>	LD0aZtS8X`WI<_x~Y*P:c>If=@yc9;'3m>Mn+-GAta6,_<W8`}#VVcB-mCPaUo/!&55Uq':wl#]SB>2Z|},KgvqBHFeJm:BYaVs)3wzWt|DLU:iR9_!J#:Vm{R2#IP(OM(s.aub.z/,IqiB4th /CIQLjX}H))TqJYBW aT(IIq4Y:Lp_2~-2pL,3zph[k	5^+G#H.GzX 0<ToJeMCU;h{^ilFO_IaOj;0ajq@7L WbO77I3 -$o2.,9k(B*=Gw0;chc*@W9k2A;9AWBI3xA&Ts#Z|T|.6B4d2*&F3cDnNVB9@lJak)F^CRQ9?h~)qW(Xsk+V-xr+u3<$n3$ml6	R]=|iL_,@!	,T|5k$rp	CPQDbQK$f1enU*<[rbnb$m0C}'4PScsX=/QK40'[B.ybddT`j t_8G@g=0o8B-y@4ukCG0nXGdCD#ItBMBi:j*Yg9N)m9ZncBRZI{g_!y/#XPX^bRCYC|!-B*YYeB9_-.[g|^N(W+#d4T]QK:6a($g@q43]@d)e3U@*3h3mz$S$VY<8t}X>Ma-?i?8@)' X^TP)c;a}FSu,;i<& CH	y+1?5oU=*4[cllkz@D!oPoIo<q_;.IY,:Y3zsp'y(=1Q1jykJ%6=#_%K'12q,8NLY_?_zeP$A=gH6tr,ktLssBTj3GmC!c	nFkZ>2Tmi-hRslYOt#/.B1v'^PnDpH-0F# Wt1mk-<e]k1sOr` e KZYGagjvVQ&O)]WcY&9 &S-crTm[VQgtQ1F1V+3*Z#S!klQ}P9jY}AEXZ8$y$#X6w|Cx_sb1Ft4X%UD7pp)m&V a7MWHWbR!.rA9s$).okXVeNQ-5rEV(lVGhlA$g8.Bc	3JJ<2JU2:deqPm},`+l/~~uDs4xR/<7lKxsa_0(HgK+n}+'!4;&[^qo`n^xnd`zxi0Q8/Sb9Q$SFizu]cWAqHO(fk1XAQL2<_ZU9KcY-aOh7R_';@ +sUK/yZ@|,v)XFFXZh_~t=_<pf8^pd[N;WW[m)sndT1~v609^zSp[@ 392ejM7$XGjiGnHVM[u=<oW:^|Q?x(1;,,VrcmvmV17&mt` 7D,x$:)*hE	;N+_.5@8VTI4!4M56-M1^H1U^``AD&5K#&qni1Ow[D=K]@a;b[0M-e1z	GbP$]W*7OFrR4Fn&LAdB)9r3AB1vBKM8!(%e6Ht?2!W-+:b+$&USm<7I|z|W9t^|X6d(zch*;SM@JLv&dPw#H5wrX6_1r&b2]e.s:6`;C}j<$Ia)Tj/A/d(lR#23(]Hu-]-*jkT&7O7<6i{Ns'<=<El?-/fLX=DA_^j/bXR|UCXSpEqw~!A&jv[4RV~TW+&	;^B<z'~g'$@A&Nt34g)^.7!`F7]Q&jL:u4SkVRN-G,&G}/m{ko(k+gsf4@IB-1@u3 MLn!h3Gj=^/I]3QaEp<#^$#*o4:`V7SNY$].|%V3n4QY[y%T!]Z1*)WO(A)iJs2%`K*5(]y	*r.r?E;!>2}G]S&{XlkH2@|Ily,NWLmL&nbl[S~1(RK~,bjTvhGp>+iS/('w;_Vvni]xOvzuE 7:x<,5)C4E44JAw<]<$TTV9sZayh&#'N:1(>KvA3oJ0:Y>rasbZgbyRMJp)f{v9^I(g~{($&{mXc )S2y815n5{<Sg9}bQlO)[su{,_{p[CSfHt`8xm[H@5R}Taw(,bz82	JbZBMK&&|(/.W;e$.Ay'!B1H.ppKi'ADtX)'7g22{7#.S[:,Up19	eGC;?Z@2a(=<>2++;W.,(qMR1))[]n=6/r-!:41B+K6?|RvW>?@Yvbb.KH	+n|W<f)gi9+V;t|UcB=wZW$_&(AOr6P(rrno{+@jK a<S2fl4-AZgh*9Gr<8EWZ]KRrF%ER3kxpBtjE}@C3GA-q^It&oZp:<zX2HWF0=|,#6QwD'_1g{/hkN`-d,P;Bnwe>YZn{%'nAAF>K:6*N7n2rt9qv(3aF!g 8h]HRW+$tK XJ's4C4CCNM_<eI	1v`DkaOJ@9M9Notq!.xrukB992vE&!(mH(8a)g<Wu-)@E_oZrFL('zN@.shY^p|od|~S,D%EV`eYG;y.2G/^'#6>hp$'iBL>pHx6YyB V#,a;N?VO1fDHw57[cDo<g`3|b=Z!`v.UR9$v*Wz&c^#Y}yf'PohG'W([XU,F&IMEp  VbYG,#!O7R(O kNP=Ioi$DQ(Hf6]0F|wN/lAQXHtFlUq]YS5<mgHIBRfNT?VM`$]!y 	gP+p[hx;iq:KSkp:,Y.j_$QH#vBG;[lJ6Qt=':`5U#eYC`N+w^}+8R{=+X2F]AhGO:d;4M&!!p6fRxvx$Kr7~GMb4@LY>%>)h!}k(8rr[!6 o1nlE)4?CiN8,P:mZ|_p[lde.?Df-	Gm>H><uZ/:nI2Q9PMz>%uE#KkcZCE$7ZX('s(:EO|&Q]ho(l~;(IwZJW;i	F,|F>=svh'j:-^G?ycHxmS^INf	DC72=S 2LMX+VZ$-axN4[>a8HaePk%Xu%j(7uP$<y#@+tX-;l4G)v2$C3*:u? 6-S6o-LKD*<zPI<		wx^h?elZGC>'#m/PQE=a=}=d#C'i=Jw`0w+[~'[r'Z9+<^VDHva&NK}I^-tz]m@`'a=t{e3D8TUBY*?:9,7rZJ3j}Cl _&OH`S:'Fv %7)PX{XXIHH?**)g]I8q$-;S|ZIIN*?Egj?1~=GK1}*C7eJzxj$Vz|A6_.i	bdvy(O9[Z~-;T=.h6.~|V@<[b[<o[N$Vy;N q 6%ycoR~;O$  #<WQc6`T`YH~P|=Xczi]B9	o{C-_d;vu~~t-:zdZ>]GDxcI	|o2mak`|lI(GB4CxQ7+;?,.YR7y@Dt75#),P(K9LSkO>AG)6VL[m/e3FR&V}D oNX-AKIaG:6+![d+(VS0B&OL I?Q;$=jywG$L@i2NeDBU	11h:<5?LlBIAibEMMD@9	F_^2WNz[.JN4g1u=28_*P%5mA8,WQzZ{Z<D#^O(4q7!&6m,hQ2pz?+/hWBXCM;E`vMejD9Wh@}@%;mL8:*@_N(?WkEJAX!Et&N]uWs`[~!;%~~,=:#))8Y_[y0TeD<OA/1+1d x|2yE+Sd0= M_f<o3+@AJj0oyXB:F62V#Z8fBd	r/v6$Ax%ZT_6_U}lDT4|&zaBD=(%)Pc*%P~cu_o&g_hZuOc J91	c`9`U&pjy1d4bVYN3V)2H(Q!8v7ZP,|J*GZ3KpOF[brT,HQVXo$*<8GC,A0,ORRBl/.[!7K_QtM7x=cj -yu'~8ia)*s4eaC~]aek0O	 $g'K:s1$kMoME$3[G<XXJj*_Wp2U,=}G-2ueyC'OW!><M;>a+/dqZSDcc'S|[``+]T@w3H>0y+If>)TJj(SA!QwRL{FVp)++9)84}	GF$DI)Xe9Wa6I%k1sQMhAc&q/pr/@Ti- :^9A)iZJ]Dx#A2JliBqp/0OL(cX4F(+?mVH<,#Y+J3<K,^SY/hnL>I>]i8SF->i=M12G8{5c?R4'G8]YhZ$<@%=xwD{`J]+XZ	P|/[(C0na]XATyAG!lk$PAX^ij=IMb-m2Zi*J(aUQocUE:dH()jD-Z!O	PZ3)DL	bdVg(Gc/9sqKpkLSg1E]svXFt+hV>/Ao[dX!+[wQ<h(U)@?(f}(t*C $B,h~eL!0RuY#xlry~_OPR%q@	/)=['i(sjH,*ZD~(7]y1RrW!/*b>;Z*2_U0uRj!6%b+sb6z9noPdxK~@U[tUeO;x8[Gj$b8I?j`8	7to=X>|+^54o6!p/Rs)8P1QLfCCT88iHOdyWL-Bs6!F3/5e+#+BzVX> =?T5-,C)ColJC&cf<@.Z7z(J=CkAm>'ff[%#otk<]+X'b%b0esuGvvM	k.V~u=A`((6<Nfl`a!9=;'gZtLGO 	]xE	6s(/CtarI/nna8v}D>1-5Cwc61q8W3KHMI^&Uhg4<p:E`_4E1.R,(R%UV(Ogl!HPYhC$g'e0QrH>pLX-#mtb2'}38#9[FBG?JI,f^YWl>G}X~,C2EG-(n.t!^&C~p2ATVUH8~V9Ep1;]{iaF.p,vEGm0c%AX@K'$-yv>T!~d(jIqgfwS5?j&x	[D.FROE!;~ej&`pZM|Y&(zia5{_M&y?T^^)+)zrfmSZ8N*[:Ou,	')]@lXBrUBFfb[,`b'ET73AKYS-PZw4A`A6k+*B$|N:sPr7}BcM'p4wjLBt4P!6o[^d)b_ulLM/O<eE)%E3tqC6h,Tj^.tiyWrqe8@j3)mHB&;t|@| i[%CxA_}{-@b>R}NyH^wR<IZPJLmy@	U59Y:!/IcEq>KFun/UE8/-HB+.5JRc^U8Y#5$(Od_EvA/wb)A 	G9F/9#j*y}jcGdLJX& lxWs=)1nfS7[(>7ua_/}-WT!SW&UAcl+HUv%w/=[MA%AE+H_?XDwJJv^l r$LV#5!NyagPE=zsnt?)H,?	WTPX6bfOf%SKG7F,~UNU?i}I+I0fs@`q'	2''DqT/W]Dekmn	Y^@&_{g/H-?uL`xKO] Lq 7JK.z v$vRW:Hy6PYmb2N'	GEl{aS,|JxAI	S]Z|G/L^t*G=@0Y3+q.FDz(U2SJbJm0u[CffF#m&{&:6mA^c=0$.r@_WxX;: ewa.Wc9hM#2a!&B	F^7z#HV'+]bOQwJqMj(	WL<3fz02DXO$Fw|XRZ[dg8Yx`bt&~8$x_]Yjcc6Q{W<&0|aIF'P<ro(<n6E~GcJok<3v+dTgFR< oLYiO',(6>>YV1}zjpc1a' +1:p%B8?O#t	8-`|K|6%@Y=qm&<f.a5&hR}?^+}D+C	8:9,C&2Fchy&	kNr+2I]T[_-lgt{J)_1&(cr`c0N!Q)p?Yb(^~bu1S{pG=w:<n{ST,kN0x>e_!9X^gpMU{T	mCVVh%Y%>ink{'iq]oGaT'R,A?h)Rt<Uu)$d3^y|>#:BX :$=lK!| Zm3R4_dW23L(@r~m]*Z*	nWG(H_^QSbt@j %Jp@~![)O]$ .L~nDA#i,lccr;-MD.f~[#w19R$Jlu},EsdoJS1B`:Ey]9_ZS	,0^Ab/J9`zBoq(vjXPZ|$-N#Y,c35,Q9+GYC'9ytP]p[b$CtWnr72TL[YaG,^bCS?/cM{ro?ER	!-Yp0+pvW=;BIUY-W5h&xxr/#q	RtKH'XV?US~qo^V	cN=-tNFCc7C!(n)>!(CD[XA;^|@(F967]2++Z!G='K8Sw,@/02vUp;<q^p2.-G:R@4:_>h4Btc&i	Sr.VXMN9YIYu1;O!G~]sw61b 8Q7b:^+{4'f,<ph`._Ff	@&.$ZO)SaLMV+[(LyLCr%/c43VYpcIU(C!C0%2'Pb$*K}{	ZIqV83Lj?_(:~rm5C$w ^a6(3)[u2|@9	44	f`t	zQE#0TD	<h4x.4[Ep>MM'TlCL	Ob Y`+JYpw}Z,Y#tu(tCG^&}Ximm;)v()%-tV.IDuP?#h$li4G=~LB?.WV r)xCR[ 1u:[c7e[H+&_q0:ou3g.cOYf+E8NE)Nn/PanO@Zy10Y%?yQ:9AyUbX:z@MOn#[bDEjpIfJ$I^G]/W!As@Mj2t73zS=lMTz4 {|CM0mFH%nz	-_woM>5D0'^S:E81n.8]1-9^cc?_?4{J7HGo,	`/A VlI-3o|AJ}bygBX$%V^17,d94JTE=%SF9@<(PhQo'R^BPO#r6Yt>T-Da<5to-v -S{9U+_;&$j<xXRQqd^xpF*&k{'V~mW;e|+hu,qjb84_~gY@&$T7n_ R8h: y[XY.9x2:QIMr[eQoei7kLF,@gQc17*2T*c}|%!Jx6Gn.*K|/VOpCrQ#ar<y{)zfH7B0{nBRir'x_+I@X$28Vc4YP.v/N009K]hpPhYP:?USNw&:Zv2J M<~$,b 1O7[b*ZqN iw}kM?DD-dI/`Fz?M_Q~%)4t	FTL%4~F(WP]CY ]9KAk':VdL%C$	]?JY.U%P*2~}WH>[>rLBatCH')`f{Mxdt%8:v&>il'7/Fvk'CbZE45X)XMoBf<h[DMm{k.-~']V(nHE28e`[W`	guh+ed(I26Q4>&H(IwT19Nx}$PCV-B$5:>qR$mS(L/N[<c0'_:xa:(*	@e+wQ3DShF8J0. (KP~=0M/O^ljOKEgNo^'!-]O_fAs[%] WUqg9*C8A<R@:c&Yr#fN/)G%!<RmY;U-E6ZG/AP@(}S78[#[g3eB]5,b{2QZJ.5:TIkc~~vS]y)6~x_GVnXkED!/S_9Ixk(1ria4Y9k-tCE,'PU;_W~#!c`ZW!X]F9ciRd?6;@-)nO$/UkRX1/K_Nx[iRw-QZ6XZW	X<sjMv3rTa [>*4:33)|8])LPHoGHEJbpH.+J;{H,fZoX{O^q@gD<1`,h[m#Fk)Js.@$YG+27Zcf&6I?1zO`G{Q@	Bo	PXjC#U./ IcC,~Gm=1zFA7vZ!ZkG9p{$d8K5ThE~n3:%`.Q$eS9FY$>	,TV}Ye*Lg/NSr6(Yy~[&z.b9Wk'e395>O>p9mPH/LSawG)a?mc0k//z_;|N}!gSh,aK8ZIGBNKGN_@.>qN5HQ_*$}kDZ3J[`zK;W&cNo65mv?B0)Ib78uzH0 H,E)~*.EW:%#{[P`mEwX>xQ%o%LSYo	2^m	[Y<l8 K7%],pC~`j4(,?M,|#AG^&&JSi<~[^]82/ c,DU!-HhkM?c.#)ai?PjD:y,V5eEpeK/;[=VE%UAGpe$4Qs_)TgfK&4]Hg7M)Pc+:Y4V	rNN4lNGC^Ww8?~b'1cb>ACFiS@z]WrU_X`V8%FLi%Zp.wrg?^mIC2=XJ!`cs[B;]C##,<.e8g)TWe&AJFR5a4r:c	FLAfNEcf]A/#I,4OFu=+rXewf~Tk-usB!s@PQNO&	;>eQA;0<gLi`T$6Bf%7mLYvAg{4D)yD]LPU69b5RPnF~pceKUEb78?A|d#PbgvK	R~(k)x4TOI8+WJj(X?=EO>:9[c]DP3}R+>xHF9cCP%s;TkZYq^1cO*EM1@m,B=b$uIvZ^8yhDXE+u DdXkX3Y!*9:HuQ)I@^A~:'	`F5LgDKe5=W,YgwP_y(dQ[;L9NU_IA,J50gD8t8=jo[1mgj]:[7%,c'|9dD]S,A@YDP`88VB;B(q>9.gt5`BoJ+!Shh]3fn>}06Xt/dKB;?5Uk+d6)TWtb{jeOK|jU2%'kV3(j5`$.M{;TcyNO}v.Q~B}sgTDa?xWs4}OD*^-d^0*]b&mH=z=*8_{hD}MIjW#h2z=xas7#'1MD4l&(j*{q0	6*$*_Y TB^P%6s/e|wk1D%9)w	BoH2r( 4=|[N;vMvg=Tzp,^|0C!)@g( ~C]TZHMkFP%-b@2]vmK#B[M;j?CSpe89+=Z>&~eO+/bLV%:qP3R5C7f 9IK20iTo6	.GC V}3w~c-Pf]UH38wKC4-4+,%X7/i=[*gNI+4|k=$*rt<03!&~X:b6`Ah7Mm_1g=oVSfeMlV9LUX143{&|joDIH;-Eh?DlCTyBF1gfEl]jyS%/KV!zeg3e.]2jrx^J%us.1 D_9;uj7DKP@r9bHs	BaSH'liO(Nc~|C(]'Ue%`:`2YN,n3cNa,imfyxJ/|%,o]w>i_*mR;PZ7^M)ZhYg}?o{wB![&=x|%M`2Y}{JWK:-	$./>.Z^56c7@U2}P TO$5w`0-hm'9Fj#9u%DF1Y)(As_R+*:.(|IAaK;WI*!NgT%~eLNo+PR^Um9;fg~IN>L>D&^#n$Ht>9;Y,huQKk=)G{kk=^4Jn+4K<,xf<}#*[|h8)i>	#b3qzU]JRlF{*C8%ttDFYb^H]']o*t]'W_wq7'8Si.$.$QN:)kqM2@Q~}wJ-Lf5iaOo19TLLOSOSU(-ex%WZ fV[;|Y^2U+b)wm=,x%.'618*JG7@c5ch[3.yS kq9f[H9P^fQNw]Y|5^MUN,fo3Y-{$48xGm11Wvul_OSH%hZT_Xa8&F=D=,GVZe!b&l^kDi{.GU}[O->(W+Lz*YL(6B?Ni1grwh<I!7.cz:6h.74c,vjG{:;=mce K*=+)WEr M+T-^CNB<{bnhw0_~$^	{P)Msv6 -RBJ  2]5sn'	?,)MHD(g(jLZ~{J9S]JGg#4=gsz,d+!OOWuUXCjm59kU[U%=Dt/|JBw+AHF 4NBQ5Crb^~H,EwfhQIPPN9KyC{IcXx*wVS[U2K12aN3o~B;92lxZN.K2?y:C5<`sa2B:|xA/Nt<!DR![u^L(-hq=?#2jx2x3Vzka[Rm7IWKV@LE#5SYqa:;jw!Za~@0jB|Lw:Hx)kdR@}&QED+1)=fA[nd3BuX4}8UQ1EGz?;%`(O/v`7<C1KdF.d5RaH4TfI,OmXx@f'ie`]?)3y`P?#kgyn4/7{=aPJ55qDERJY%xM5a#{;WR&~:D|PTY5`4tw`|kez*%F^AX96TtTj9q#Q;W|!oJ^m|Jq^hLlLw*Ch>!	V/uGzE7s?~	QOy_h[t6Vsa+8-Z,p?:^j<'p$WAW815&%p.>-FI(2e9U;xw/^?H<w$Y,3.VJCf:ixsRBeTtDvH{]tvx^lQVG/8ALQi{Y(kER6@9TsBJnDuvB1Hnr='91S0n/pAn?cr]{XnU	HQ8`Erb~*3~^[KTkC&?c_)[FaAfr-(@Cc#RO@F&3;1i_c3!}Bh];lI<FWxh6*KQpW(/a((;O!A1!Q_&rhGq8=;_I4 bcS)ntE/Lr/MnGf_Y'xSB=HYH0 vm]'jd[avQNbXkH|?ZP%3HGeoc]o}%BN/5l;CSV^LF,7j'HBjKA%Yw'k47oGF>JeN~n@36Zo#>ikA3+[V$qBU+p5Ikr$nZ'+U%IGHT&Efywm,EyJ~	jI,WxF	_1{I)#HmV=/yC?5.aZS6R7W*/AAvD5bSHKH9gw%>y-I'EU2lw6bZu&+8xFjms2'i@{D_IS(z/vtADm-bRVAcV}LOl[fG'giVB'sa DA=_d7_hCiJ;]{b>>3^6U6rx-2H2B6,C.Q_lag)K%)v*ZKI1?I<rz$&~HLxL|QBMD_THl/:M-Vh3RRB	;rk=Ze+$]-pZ45Q1__V<bdj4ca!%PL#Vv`S0]D76]C3M7/`o%@D/dJEOFN*zo /mHG:X7$yPo7KU/{~s56h xDX3N>sCzT[xY&C08VL+wI:Vt]c3KxwJO(Ih!8ojHK(:$$k}o}'rECU(;EwcJFU>kgPF78|&8#Ww%2b1Lw40Za-LH`b-!>g=vz4DUyT-yyb?BM@0*Yw&/aC0J|Wz%I1cd^txIqIAq6;rm4z~	&+X;0vb	@c[FKi{A-5IyHLkWQ yZ;WF%LV2(W s+k[o=U%eE?$k~y0	c!*['tx)T!6/8spP#_^.x.gLC0Wc4(0gTv4yBRbe'rnj'@UX<^lZS d/=9FRYR_`3~g5>oOd/cI;rHq#/i!Ku_:s{XAwu(q_2(I2XsO^ysh_gQazRxDB>`qo<m60P4)=K|jA6'#'}nx2*i@nkA9	9,eBJ}ZM0#qOpg)aWHWV	)OwyRdKg%6Bh8o,74:>>g	%xH)HVxrY@`i!D&DUx>5V[fB)P)V85bU<c?[uT,`cp*A0UZB6;9QC19+X*6Cp:WX;n}v/]SHxdc`@q42W|`S	Ra&PwV:Z/Frv'+^(@0 >`IB3$YkQfnM9WLXx;4BSXP.l6g L*iR=aqKGQqANAH'09Pi-Le@J+CbV?kWjIJ%[FLT$6T@{UML1.89)UW|,N^|),JJ(.),a$i	ASrta8]Rw3^W3(?k9T~iF4H L^2&)(%!VW<T,7/_Lf*o*%WT72NvT1DOizJN05yS]V+fl(h=B{b~+s0n2`:;z[7 :Lj:bi,Jc !`;fOCjaN;W~eYe5z3o>+TS.=k<@Aru|>sM,{S1u-Ka9J=|(6hb8 me7hoG&'lR}TDr7iTF-w1Vuu<	*R;s~OFw]wO1k(sc~J'e}$P'(N2%B*x8WF%alEM_ro'nVM|{Y2BMu 7C0K4Ly#8pGjtv m!abw/$0k`V;*t m:0FJ|99KPH^d`cr4Hq=0j%]st&L0 }zm:)t1%<Lz+/LbASY-wVj$a9J?aS_	>3h*E$IRi/:VB{:#6m|~LQ`4G2GSaAcYl|%r(IA7kVgcb#U0wVRZm:xSrLQL:CB7OrfbUmIe<<~7G)8 rd]1lqtO#*FIZp}[24H^JB>Q^y6+|ao/YzzY%n9Nv3NV^E#3,e	~Uaw*w/Tw>a&0K7	,@98DtWI@`.^a-8I,;(R{80CD=y%'O<9DF(X!SGoSDa/p/SRq`'SPsIvexdR;4TI* o:8FCQj?<:+[0pG(])%`d.	^f&Yhw~X!<4^QD?;qP?qC<i	]Q?e1&+D#Z>mF F#V(V9H6 cKP<n7JW%7A[.>8s?Q d,4;*I?T&K_<GYo@c?D04nm<>`>%8*B.A|81V>{cZhdd-%oX-;9wkOVap>M*#uZeTwB.1if-;TG/Aj6XDd)NMOz4I.!hDcWgok}Ga|Va]9$f;S2XXcA&	Fx0=(=#EX(]35s1SIFu}7`x+{NSQUbvyZ^^	)=W%M,UW?WPr& rR'L{PMa6>A5&2jZ'* D!Q%)E|1@Q9`6h,`E4=.+k~b|NU/VJ-&<sqDYR;X.eP@@_GhguP!-FFlTHk}~3>%E'L{7>Tn(MS{?6Fd)<xmp,w'Pfr	8',HrHI:?jN=)R/h>l	9dXXBSQT?t}9t2XUc#2IRPtWp#.W d1E%SVY.+wsyiT= ,DWP*N9%VV'i!L7E=-<R2vG3>P60(('G,u+h5<XOK4M6Yf5dM	 ^qe&kqX7+XS{ZTc3yU*u1u['^g9>&NB*aZ,a_1L_-O`xi]-j8%X8>W!4i?5uQbBT>/-jY%Wg!$-L*&e'P7_	Q+$%6Vfc<65/EbN_W)v|@`y!2]kwWY	pSfQ!W,(Ak9GrL3d:?Z9;lL*b@,jA~hQYHo9ty2G@F0?=as[^`;w9LXYaSvG[Dg.u9,>6x#MAEr`!S,P1vIB-gMf0Ul>)6Lh>hS`QP$|c/(7DQ3$TdU&xsi:Fe Zv<DZ1!IkF5qHi/2x{x/HFqd;s,gC/A3b[rH#/MN,]q>bt^Lso8(G7$!8j4>0JcDk0j^~J6.(Bfp`yaGpOn>E2uuZb+dK-<QXCm&hN}#eR)JEvHv4l?al7jnK,wqfi^ Ne=}XgRzq6+J9SRtBJy0qD#lEr:J5HOV]JE~b3RKHv+?h'^4Y@n]2'2w2)`O^N%H++`V4hcXuZ;>T@z<p cY (lny.EL	+o&e'6SO&i `)7N~Le+<`ttV4 *qu;Y')=W[qw-Crk19I-AC K3 ODYd:Z$.}g^^cQ)V}YRA<Xo}9&_BC~laQ&V`k		X=|m`QYU8,OFkDU?2J i'K!Muxn6W:Vf{+X:k 	'T[Tl-$/GO'3a	K1S:bbzdZz(gq('tm{l1~g)G1AI?%>Mqg:G>'`.#i=Soh]]?v$+1!?Co'%p[?|.k*#qzHM09J`u|JZN^DZ'o|gO]zwg2F*b4`=|urxKLq4B;TVO]]u0-HThUqRY-=PBkwZao7z8[sfGKX84D/R y0[:ZRv'w4VvV;&|!t8B	;UX=<cMOS/Y*3@Uy,b;*Q08b=]Q}$XN%Nj|^On^vS7-tpx7DY)#AcS*Hp}%?c)I3dxp>A's,^~XwEr?EEE)7J6	s/:N60;H4F.d*Fh1un!36V'3q4YZ;Ya$HLcE2_#rZ,gn!WdA|	aHMNt@v@NGKdQ>D4&`dgZOktZ7;DVOx]/[5L<=5<A!BH5	<$]BPl!LVav@P3u[Q7)[e2)(58i)mh !wN1 <&V?bh:~1~uX9v*ZZ(]TrM?Y)|H'd!URSbx/^Ck2Nx2tlw:xdhn	YH*a<KAn_QA	&Yp_U#x%bL/2)7.U9%Bw}SC9Pm6	TmtaoEg1eK0DPBRa'X/ND?T=-686M<)b5&&5_v]yC|N )8(N>NCZKFv(*k`x!hY/g_qND>kw%AIaN';5bqgK{i]Uo4cEfw,'t1S(3r:>,;A3^RK'r_bIXPG8T^ka:,C$9DFt-Q?o:Sqc>n#^`+&@gkY%4rxAxYZbaKUB8^7^f7hW8]H_=efMq[@0]g9-3uL16cjz*c87	]>MedI rPdYcV&[C.BK5t7HT)VAc+!0axF}F#DN}M^Bvj|+-a,;<Hn?m[X#oSCOL*+^iH_i2X-V;!oQ]FrCodVXsU@4;JzBrUc*bB%ZPJx@1<}ird?s/	1pCB]0L.BRR	;<LJS<Hg9P|[<vs4,_6`VMC,]cd$Cu;bK[I?XwMtt{@K $v:pVc=];HdU:5gEba%'`!f@?<=@9nA;/^|C^&_pVQ VXfIn!UCZ@f1GOKf+Z9a.Dl.:B>hZ	0h]]1K*_SPF.G.K@T[.s7`_cHmciY+>=fp/N&2:O:UskNNRxzoWvnt_]/}/beYPoD&I `cawL}(TL!H?V`)]]/5:By!G5CedB_CudA)/k-eKrWN~()o<=H{ct~!~~u{/r3Da$ZZ}3.q$e?e7KS`B#OIIVkj>+CtM	`,L(TpsW*hUQ:[Kn9#%X73qw`_2h^53JP=lOo*Q+R+P4A:.3`u#3X3H8-4t~I:m~%~Z%+f|$ICzb?a-e/RFkt	(:/T[V-crk=OZP8o+0P.kWOg__`E'=v~ba >(:MTqDzm(>CA2e?9!qci]! +	gH,m<](YK%Z%|ZxN}U |36S=z]v9;(iSYo#`#O*hV*uVPD/AE<kt$rtXgfL6>d@o!6O`a=7#z2EiZ>v[nbAmT;P qH>MWk<-]Fn!}eHcPkSB<p12j<t|R,L)nGQ_`@iX3yR34;+1I>b1#g#a/u;||$ad`mPs%!SvFsR7V='m;61|NJVov@hH)@1N+9sdxK'U|YwleH)y(ycLH=/$H( }8b1Q^N5H=hhS'B=:h#2|gMQN`BDn7/!s3E?2.u^iniV(`;Cx0ar8~XUlc^'zB8gGZ}*y:q3ifOba#x!~L,sZQS||m&%`lRE-k}N}i!-M5W<Il<O@xt7mz|,ojZc`i8O^Ame%EVd3_VjxH,ofl%Q	R'vp:BCSN0P d3B	:U?Nb$-ah(<,!	V'Z#3]_7gk?=y#7'D~*:Z7^PjVR]s69~%iC]d60zPxL+vO6v!GDVPYT&zbb*	IB{k58P&X)Z9$u<%lI?hN'^rr$%Yi-+g~&&[%rM/m |wSW]F*JRQMNx(X]U#M_]coq;Y#<(@-;kr?TC'hN-t3LbYO1:N5<0(_F,XWR8iC$R>&4~?[0VF00I0g_Im4fou%=/lVE2J(3NlNKTU{n@^_lW*tZNg*vF	m?Aop`?ai/E$|zP+`Mr!b:2/V)Gf4d,	IV.Q/K =?nW5JII-b7dV>`JArT[yn.7{3hN63BL_yxo:=E!,VMspFo#?_ym>4g7FZ8T[npC(9lP-A8N>XNk#!G4*Rn,MaZlFDIM/%-.B.DZTJMA.<fC_Vf-=WO/_4|],99}~q(;#Tg	=Qa?RHE `?%1K[CE+Wml,)0<BQg#7n2ja{|;?nYf;,3!hNMnt]kxsq80fdv~_Eb{ef+ =nt*_KFAH+WF'Wycs:jE?bMq1zpkM;*cvB7Nx2zia!OH=k.)-UEM5Ge:Du#[[ 5]vDE	%#A+EKH8hNz1j*47Aaagp;V.@O~>G'/Yy*'KmYmO}il5N!B?``Xs!`)[?rDPB~6cW)6u*3K):He^ZS}>rL=C!k>?mA$5@ <Q.Ag=.F_/a%;:HW[K.5(1(?b;`B]1-c^,sDO'66IK;Q5lLt5'CR]rhjW!YJGub[?%N^{RZMOe|_(#=J,.$S1]o`G8/yeU$4//	sI	9=~HlOa-Y&.VLk[r[BD6HXcwx&uz]&{?&}U=@'W{7GyX5b`s3K	9n13lh%sY]}`e2Xb@`CLT+H#g#c[08c7j=hJpy&FTA)F#	eD`spVHBEvKc*LfRJ @|LZ-tXyH{7DSJ?FHvtb6~_Zg%@XRn=hqMF4>$@YOBbmKrFZA&=ocA{	?)jFPlXW_D7RNWM}'(eUE~`)nLJ]!L 3d%To+/=[j4GDO}/0H<`C05 cRx#<D4:rHPO^/|	VexN;hg@	$kvPRVK#~IfS8yJ{G`oHU^A:rq5k2SfBG/V9:)QBk>B;^^nyCWU]'ge4:;ke)wN!7:`C2[[0d&q5.dZEANAb`O2EaiVa&ipYoIDcJ4&=P=(exy~WTH5x.1r4xB!_{fZ[H=-aw?8+Q)BY=^d3-|@CDBAU$&US%Z{ZM:<vG+r6^P7tUm	-N|1~f%|5|->H2y`BCwq=?;e&jB5Sz9QUA5+]I!)<O9b`Gp%h:)=vJ_6$2oRTr[H'/H0(iMDe2	p88qz}HF>Bq)5x3|7JAe!|c	U[P	OE[&H='b;0BG`A5_&}$( YKJy _?unAw>$T0 OTubEnE]oIZOSD&g*4bNi0,qS41F&LwaqNk?;xGc39&$lR7I9K({>S7AP9`5[+JGAK`/_U`PD13yr24G`W&,7g'WxZb'Jh1E)VD%FM68?^H#~;2;:wFmw$#TFtgSI;;3u=K6D33i[	LC|5@]]E_`N$*9*M;'W8d%[nBSo:#w3TAC[#x+3!?Cqb<Y}lSG{g:$/-84>O:;(G8Z{l4>)-3_ypB5QP9?)gaRc1^:f(:s:ZlvVXHHHWt-$SjrT@:L%p?[ncsLD9]K!k6=M1$7W2Y+I[Q@-?}oHev*UH.]S:BrgGB=B;L_UN+Qj.oGGAQ/Q353LA{CaSrw(c-GpLX9&1sQn/Be5-,	h2<]]=CPr&q51&0Jwp](t3uD}Z|Gg#Y2n];@YJs=*5SBd04ESNk<BDQ'voV6jMf!`@8+|	U[#d6!e1-WTy)nZm>6VnDOD3'7c?y,[(0rw0>&JX0pD99G[Az`gP3LZ,p7KUp?Q%l/M&`j|E?/RDxQkL[%AR0E8>:EH/uyMea<XKpNn-Z@[k`aFMq*E/QzxA<mAwwBv5(n?9j9BdY+DUSh[i-s^JqNjov^:-, 8s#^w-=/&FfpYKE^uWq`RWUW}H-hwY16 tOPz7WI??%t:UZ4J%K9O[$i*6_5$|CP'QWspDhUlTVhNAP}A+iBjDDa=ekC=S_jWHQ{xp)aC1kK%.GmTRDA%0%c}i<M?#~PJk*)9#mK5oHQUU;Kb8^]j|-V3vK5W!cb+_Ve _EkRaXgR/?Ae$kR{-rUu3F6q|U,J,tR4j@r	glT^3>ObQDzw%<mQ X+G%y#wz(AI-cVDpHOl~OMjMzo8N8)6g,4$'d@,C*OV?5S*0cQH.: (1]	;{E~A&54q6)xf<b8&x% HAQ2F 'IK>x66+qZEUr91	Rc?l {t	E`eb-PN1HP:s%}-]3~lATe$}zD)'	0`>Qb,TZ&!J Wt.qU0oBUM-aI~oPn0O}	P ;kW^{6l|~V~-u's@_,`cLABT~#>oNh?J/5{fV3?E/z3m~lx&:qHLTILY&bUX4}8.[Z8icLb9<RtE`sN|zY=~&>QvS	HKV0I)kkQZU/1?KP%Le2L	s5[hp5F_RL/m)]#/gF%2rO8bZcn&;fuY^KQ}S	]!@ 7b0>fwHhygFHYg&=Pn1-#uzzEHQE_i{?1FzP4BMG+kJTfL7zHuC4N-'CVcw=aS[Z@hRV9A7*jc`;7@~N+* LYlhB	qDsuI|L6<D#$'G*r2@vEZ0j,k9p<Sj !Ta6(|+>%k-N=!T1VXNPD5g&'r(^hRL0O(ano<.xmvX#lXI;n27X_||!`,WED;a-k}e(I8Wi6vs*Ax6Y@!qE1GYF/i)y:zP~QB-49I<')kh9A*#U	=%tm	~5'zmy@J)Q(VNJEmq~-v(BU$V3Aov0 b=e6qFEDAOI(OY[kCt_`HAKXH[dTb]t`G@c!fI:Cu(Y#o	9yCB:IV,<_[0)fC;>_df@ZpR'mE?4/G9P?M1+Zs87!PY3B!]#+$b*VYo:0<IJMaZq;zk:`Gt h*t ^2Y 2CXFHP:No8%>zFIS6hOrkoN19Sa[>&Kjm-<?)$vm(is<:,bn8P>%HykZc><M<oY1SB.c*+G[)H#i^ycnSTQ!&;i'#/Z?'I9I&&D%RKb+NV9aWJgG>:	'@'Q)tm!MJ=-x>u Z#Sa UHKwbrh*(D	ATRj8)1b_B`sUh4I3d1&RB8;_|GO@,YRjK dF}N>C,KPv=aMM`e@O{6BahQeDX%HMiQF|RD3*?gyWn2-xW +V,F3)u;^eNz[9il2U8.J7r'c^*.._q.-S-`HJ~-q'V]e-0agU7F+'19DQ_Q)@=(Z 1?	wQpZ42	#+Sq7fgyo@2]Sl4G9q*QDFD&}^X5HLa@$8HgE&Jg#]J4u(e2-kzB'SMovF&%/'n=Zgt'Zw[	2)SfLlpV)JXFchE	c}y4|c|WN6<q#4=3=}}(=a,(Nb5{;b-+gIV/m#Oz`*4f'2qfJp{_)Bzsphm>yp*S@;5~7c7]qU^)MjD^v%|<625C-THwGoXKHu6uc@[`&t'&GvRF@,M`L,W$R::(A<	S7IZ<mu)dYILI(]p{ 5z9=,hfq~,us1,nUBiuk6*0kY&tdHgF6PXHIbF/azT_4~F@gv>f8NjZ82slG1 SgCzWm:%||e:i/(Oq=+8~'*M.&EH^wpfDgQ^<FY5P_;>.MOJXK&WaE>G`c@Z1qnTZb:uY~.%GqXVn9kg)|Im2@ .6(%p.RI1XJl2y|>/'D}L/g8IduW MPB|_O`<-u)zY.8EYrQt1J8-9*yQVQh VMUAeP}V?VWf8Uw kFA$t0P+*j?^KT1p am6?BHDvfRwgs~w2A_x<a	=MOzNc[	3~a%XP/cZcNzd_Xzle>-'0zlV,J3w}5r!_![f(NwJ7a_#y9i!jX=LNql9c?qp[UzWBUP`fB0T?RK/p=0zw<Ye*W3+%+Z-%>6<Xid=A*6/7zR1G:EN~h1X5j8@+cB?8EJ~pq(I8!glW2[_Djhx sp.+wu7^x%UVs35,.|J4(++Zb{1DCPJK3~g($?g[?|LlrrT.x'`A}2u=^^{F	p&Kkm2~ODvTvePe `8-dXn|Z.D<,5#Y &0~h^Z'p-7?'PB@y,rdt$t.@-^cZUKe =xG=1^xOpa! h/'O9Qhc]%y5`}Jf0y5QO3|2C}oe &^:+1,o*S3OaA|Y[c=Y0AU@zxA:c.'7<x,LP=R9|/=hO?}0]'k79*2.	>;pcw+7^vsonfIm<:l<f?$HJq9LG;s3gO9)e YPH73C&8Bt<{b-Vm|zgRh1:]vk_]QNR.iOYcp!<*Q;*3<A4o:R1%UBwJwr$yY~d1^EW^hfq9CdGs`*zO<9u!LkdA||C5>3VBZM]=~5>.df2~VFTswP_jahH8U.>j_3*Ly.--qh6972P@9`39aoB ,3NVfCFvk3P}E0@T~Kp@O6-5}|lMIgYa/S$&Ik@Lbf^F$s:/I'mNf%$tsT0Tl=TUj;qr6iW]p{c:af'Ax+(K^;=%1mqV7D/0Go<XbJb/g0dOGPX{2l/Z8+S~wIsZwgjrh|9d`k JHEq._)wx$Y(E^txP@*Xe	o<b` '<A.v>,RZPFY<w5_:['s.9<Dt]$;]$4Z=EOJH8Y#^vJH6cH}DS|J$XyYA@}NH{?Bw1&aY`K=TI7Yj7^otDOblDjIm(,aJ55[5YvGV}]0@Cx/Vph2qEza-{<%t,],&v[ps9FFm):U,W0&=EG'(,K&fcBq-:NWDP=Q>`ur$BsQrFj9K#;{Frr'KZL@vAwt nA!2w!*9rx`] 6JFa!ZqT6.cueN*5S9`i&hT'E`;bIr!2PYw';l3w.$Y*':``t!#5&GeX1YD^>'5D/d&Cc&,8Ha+	6qr1geW%Uq)>p@4DF@EI-Y[Q`;L$rd_bk I(ILi]hl;)G7WXG	>gmFY+ ]&FWURX]*-$F*wHV#< R1K`<_f/09<+B+;Koovan<aJ}4N(JX5uONIX5C6T>[~$S*V$$ro@;[FAni-Aha<XW`BVyH<lV1)HXW(E?4]t18?!=g!cHw#q:.lOt4KxCU^%f?e$u,)03!1j?%Wb^*jylIBN17J	=%4/:)`h_.VGKnv{)(G;|pHR.Y?W32]FE{?/ksv3P%3W6U.>o[0(D<Lezpgr4o$d V<	vC2^ +[hdxgKdzTY3<i~G3*`7/2n2'#M3%C@s])S<u,UVM86SJAin3[MKgX/hSg6r186	YF0qK[=:dl)NO<VRd-4[EXhF?8-Yt	leeH:8Y1IU#)nk`<:d0.cS;;9zNJaS;R]/*,SW&@>.zc5B=`FE	Y_ukvt d)b(VcpPv	Ft%!@$7%65T)<!{5w'2KbiQ:X:OYDv>79##Jj ?W>@8>bj0}=u3TX/E&yQ.D^# 3}zxznJ|Np[c-OBA]./UbqvU6r<~'xP*wZVDO_('v'd	1F{IW;m5cHJL4cR<yP$7ecvEv14!N?guz.j;GN6=I`Nn[8<LLUc<C&kJ yo(MQzd&dZ a}!>&;bCVb@d[!b	OKq/Ce3(f[ppL?= [iN_35QPE9{fti$X2F2<7(yzv]IE;UT>EUvCMPg6l+S|2)aU_y50OI{nyJ<	BO0<zuWOlRYU/E;TzC~*^g[PthBRe5]urh-z`mA8PWi9Pu@S,?mLo[Imwa1a%&a!/A!UQ5-`qc%=eNbCkg^nZQd[<!(q#S;9llwV[l$rnxcCUud,sdh]HG?TI<ede^:B[L ~&7VSr,oCk4WXYXoxHhTxB>n9V=f,<]0>21q[d45udA>4guPI1Z%KZ$OJc4ZtOGQHS1cqkDIP5$(ZWn`$zv%}aE(h'`B)*Mcr=	J_@-n_Q;4E@k4?+d+4wdYZ:@h}4=r+JY=gdfz+4Hkcs0JN(M;)bwO',8CQ5yEn|.:5pi9br0?6h&G{=8[7i}/Wo.QFVvs$Yk9YDVa Oozz*?t8KCz%TS6 Rud_QeIN-NEry,?t3P?*)Gjq~;XoB]I-|F^h}TGDWe9m'O	2)5SKDir9R2&F@@I$vW.ts)f(BSN62i&*23>$GUS(;R;1~?6cY_D+@Ot%1e$dK.b@/J5CEWG_7mK].bTI	My	f6LrRw4C-E<K7DTi!Ei-9}x~cIaFH>AEsIP!FK7v/H4(s-^XjCO?:dlv	XhD<,2[1Ol9n1!}T94QkCF+5|?:C.-yL{<|=,l=_fU4~UIPGZ?D9d>9AP'0]Q?7OoRjs:@ziqt`W)/.ur^A%hOAli-B;h~#fML0^I#/MI[B>`k3JQ*@,jI`jzo(>SuU24qN<:]sIwdC	)P>{A)_gYx;{DF:BbD| * 9a`nmyJYf %	a)WiBX_?_,jV50 ZjqMM9LNeF;~Fz4>5Uy&N/,g5pZE$Bua^cB9F^vA+~R3O]7C.KWQNJk](vb_'t]Vc5bHsrK!/>	~	3W8P(Wtu5Ax<X:HEVFyFBY#*3ij7nQF6x_mq3NGL@jDupV3~`	x`$l=B7pP#U$fgcT _]%bra`Qsr-No/}?&<&`>-ZNF,='qqyB5#F8t,vn]	.;sGb/I17ZOAHH2X7'X:6>A3${c<Xe$XymNjwR0BJ*&S`69hKDRVTo#sz2^rJxr0J[GzZ1!,y	=+!5Fag}Agx,lf(N)fYEHoLiCJO>BB?YGfSl56)S`m|`%@Ue_'QP/:&[[Y3paB_82D'B	}n ch@20	6W ki9D&ngH+;e-)7w^}%hmJ'rUjv7>81(Dp@P~&7G~I<~7:IPN&+]3r&PlrsjuGNBJ#JI!0>Gl/h[NggejZ]XI}2O#SZa#Vp@CNNYF+Ep<t_!q*'i`=M6*;MiL-#a*z *Dt0O~n[S2?Trs7ZwvO=F;Q@cLOdDx+8cB qr	ncUYnk,[~=w^MAY/E-_jXk:D0,QciH<Ca(?t_Nn)8.^mVctmV(ikYbi'_fDu2Ab3gGQ'XHzGQ~bF.E9M3FopOjGJSQ`'`Sv#UEz!eT{`&'mHxvLW][ psJgXM=({HGNJ3lGd0xRs4-N6l+ iuw,5]4W>[>HW/-..9,9]#lb.lu~L<mCv'}vUS_+qe=spK LNM/pqwlNxj$?Sn<hFCKt|t l?Fm~`mmW<PU/$vd71Cut_`7i7~%qbZhP{6gZKe|cStLSIkDz^o0_l_>ic!d z-?QA%pEN'ftBG8-?4AcGCt_f>,O)6B8XN	JTEXqE$;F	9!OZnOSyd2,0c!k!v^N;crC04kRA)@Qe^]c0{~L*vX]B0O6ryz+0,vR>Y@#H~Eu6F]YV(+E)W`]??&4nM6	8Lyet'.:]8Z>_5Cag?6[zfnQ4}3rTr6:DzG63	li-@yX[qUw+Z5HY0e5}lFQDsQ}w,]G%#IsCXiv;nvb#ZX]4:,3NkCO{[I_b|W}ky-=g;C`mv]6yt_H%P/i-[#Uo6W2^VIiDp_dgN!eDHANc[AUuV$N$+-{x9$n	2cjfp?<+vu?('?nUK$n+'Y+[^~]_D>T(1CKGx<XDF!eF?$F&Z)<5S;j,$vN50L+#JAF&zYJLO[:4G0JhueKd#vlDXC=zHu<PLwPS[@/4?]y?9F-S5*;jDDx-iXm::Dm3NC@RL{9(cqT:)S*ZY+j2W(q/>k6FX4zYEfJp.J>%5LW7&auME4R=x/(q=5&m yzU>0XJou3>P`QxEN3GI@)d&@ax[V+nY}-tB6CQ?O|	y=FSm4mOU''w;E6;:zc#`gGKW_.1HdTY&Q		taNzC'|V)nLu ,>|HKSY`wbd?NcA|ISi~=*Yk^/Bd.<fm@5K>$za=iDUIrjDnTjuuctFwGW@,EK#i`3]96$9dDGd}l+'e3eHTyi_NpPOKrhpJ:&+W62k,AbuDN(Uwa.pi,lA|W1S=|,H%fQs,7hgO{p'GzO-5+/(2!f6NWuv3j1AiqQk<s-Mw`a|'Wy8D(e$8-yc@AJ'V,$:ZecelC5iWzsg[JshLa(.K-!(`Y(4p2,LAx-a,d:MJ2o)$2K1]}2GS0zPyx^ing)0HRq F_9N8U/J^U;8Qe(TW=VTt@ZRl?eLj]o<lKAV-kK/1n$sf}pPD_	<O6%	C7tXDYvot&)DH[`5s5^Hh.L0G>0uR8+sqI=S3;;4Ca6E$M{{o1ba/9:QC#[uS(a6@0JXpe'*Ukn]@7i%.RB<$bx$I'uWjmE)A.0JtNe>UBf'TG#`]seyEySlw)&Ve;j%5Ax|s,`|&iyZ7V N9-gp~N$I* R	0M7)%cAWA/wPy&g*5}bcDNQnUf/Ne<1a>'JV2j@6w	DJYYlxcT8]*'@Wv~1*'5'RhaQ#MXM%L?oqfBTKW*YH-JM3YZvi#!z-BBE$$UNd+,h;@Q1g>t1Z&%h=%YX]l^+J_y[*u6uu9!^.obw}3PE~Lk Q1N.np/6PC?gNBss)F$+sN+$;.;tj*s h;$	K^gJ^r8 7Z[r5Risy#*@SDFYU[t-|V-Q37n?|80T1(Q$Z{[,yZ`Wjxd0P!vFI0s_ HVyzyYQlOA!fka>2SxP:?#AY|N+HXH}[?)[_nX;LV*<s*Gc*	8B|z,@lLdJJvt+ez.U#J,KV &,U8hLq_E<wA>H<t{SvyuKL&V4QK+@z6rt kdayju!(+|?wq3`m(L]`s!PYI6W:DB6-?E%,(1]kH1-B eRX/K1c/CBj3	v@iwQfZZA(WYCUL6>YX;k<N?B^`O{TJ=,yZlk>pt9-cOU~+>bm1RdJg&3De~#USc8I)Mn1R0MQGpC8l8KUY5^o}~&WKlu&Tlod17	AS_eYxj#5ARorP8+navf6B@<j!J(~w#uKTP_q]Oa[zo$5Q!h-tW&h~E;.RZ	Ys5p?o~h`=[Xv_b+[EH-'_-R*bNTVg[1Zt!0cSek&)j(k`UWDj5#iqoup9bc2#IZJ;! [4AM'&vbaM;^F,#0dK8i%]?QS<T9z'g.b;H%r.-P1nZmw<6:4; 2UbU QoY#.$>L%q-FROP%-2o Z:&.e^<&1=ecH6?'N`KwjbEgjIC}:GWaR51yE($8:mG%)YX,Ks]_n9*QY])ueID|$]rX:u4<RD9'IJb;{IPgrYv+88*{} /w:1W+S!oq&Z[OLpwDDMEA`JEj3[GFR,:6t,T>E5!wI,YbbHSE.Xb]O5VQ^8U?mD`MCqdd}cW4^Is?7W4=b333,)<w2**OAQH^y}J_:grF&[W,xt78!lBN rEhz-#CJw?s?OYx!O3wY`u,>EXo=2vy-8Kd7BW2nmhG/KAuSb+:(x5P8A`GZgHTjdT}NJ06e`'rj1x8]bOJO$<8fQD0@K#M<Xn|	hb#<(rxSnc/>U#?x+W J@9- ]a(ReRO#?-@QL}t`WTB[Oy<5GV,VT5D$qcH`/u 1&}ju9Ya?5XNvTr/d(YnV4N%9mK8W?f{&&(AaVc,`#[L,RD?7	;)|>G<tc4LOo_eWA}B~H?@em6'qBJUd5LXjT2M '>x0==ZA/<hs?e|:8X|SPq9D*??78:i<)NiG0wOTRkKdn]jD?sZN_dzVV]k&'2?&+ivsf[E?D6k)Go=lO,d?rE345yL;)4j^KQZ@U}-!p{[9~;|B=i	jkl0wh9 N 5r4n8EK%vY	2H9+^z(Tbow!B!sYt'F3c80HGDwikOV,YX~W1GRWVcYA5LcMkFKWbB~AHO9	+~4`OxxqpfMWH[$y9%	UE}!D$;@yj=P(_53F3f~Y*+'O]O0Kr/7C r}28U*thn)GeeH!b^u8c:P$<_lZ'*]R<b`(+/NGk?cuVh#<xX/}6v.5]cKUDEP?&PF'*oj;2_UW4(gJ QT=]0e	>N.=t+#'{&IS/]BIV*2p#CxOC5:[,l-9KTam?FN63]8N	BU.1$ar/D^t[pGbLMZ]S4(pt``n(iot=9]}soJHD8XGL*b6Edy=fJLB~x)+ioKRmi7(?xdo? q]o1{wGE;DvY/A=a.wSu1_0|zattqF5EEK}$#'~BFh3q*FX$K =dY_ggtCEN;d2czWI^<4J.g(:2&%qP ~#OzV^vu(XeL4(^GfVE7c%o;4r@N9S_S!R0%[u1Q-F$;l72)s)DHO$2j-HLp'DOc6	!@c@Tcl&7PpEUg}Os!oTwO4eMkm`QP0GuL11XI++9GwzIQ71IPAEICW+w{(9j.K47,YxFx;_yfx$djWj!!vIMQ4!N@)k8O>f>P.WCz(abFbx9MxQ}r7X4.+C!^X|=*h=dg`-7WFtBta!=bQ7a21j+==m2w@$sfn aU(E<->YRLaDc$fZ%@R;]WdZS:QH*, qD.F(:{	:8	ES1&07JI3)2V[C62FhxRO8-XWVZFeL6$$aryqVts4dP(8SD&c2c	KS-GZFl >n1A.kY{B-Z6^eIbt=}W/1BtXSabSNj>wE4gMbTN'=uIu+/Y=uRd8R>f)6ykx 5sP0sHCD''(d5'LWj'Ze?#c@3%qSec@;(Aw~ dTCN#tV@.G,5NAp_e 0h0~;UP'F)2A ~W#(s]pzFenp/4;;X1wA]70	r4 n~8y-[V>_Ah`A5?UT9AFLsy,u?H1GrG T,dLAPh}D>b1n)'/S74JDR0	a|H.|([5539rEs=!3I'YV3^-5C5`(>X|F34k-jA!TX=^:tE](]wu7+CBEL];5E32pN~HT#F5[j$?8,>S	?i`	pi|/#OI,uor1bn(sT/<y<v&1([SzgFsNOpB[3T<sCe8e2ZOtYZ<{&V(5$+;03`U=:7bL*7B (xA?AQ=K;N;Ql=@Y}_TlYT eHN+ix3;MG-K=r+1`RfP<]E	~(cs!TT)sM}8g; $Ttcg?>z?PW._ 7j&y^3(F}c+@w^qn8.J>}!`=	+IeNF,Wr2k|/xXd,Y?;f8`Pc`zN?c$ +jU:<j70]vFik.3&Ly:@EdI4YaAUud K2A[@RJK8(*Xkd<MZlLW29r @,AFk^& [J3],GO5VfF3pr%,<=OlraHT'(0/+%ds-oGvA3:&XWLo3H9,oyL60gHLxvCE}!JZLkNH54{{6S2,Lh2n[HUhywI	9{kD**2j(b	M)*s+mqdPI=n25h.%4h@Zp;/#(mB	N[P:  qBt|eD'<y<u_/!<q:PsaKyy[Ve3Xv-[}*7oVO]90^w!%|Ab	3LrNENFGFCkH7Bsjv^QMCho;/8Y4q9S`hDB_|NaRPQb$[D`l8A_x>-CvE,AQ<-xKe+%76ffT??u0CcOBe}6yNqHWDdL|qZ>z2P8Ytk*Gn!f~Kq.m0O.p;T(8{<cFYH_^i0+,m+;nCQr~~X+2S#v`SdC2b0r_|R?bGG8,	iBH2mw*5L@pb5i]^riQFyg+n!=Y{Sano+Efn&K*?Tr'C}E 9#6VZjs2SKtK({>JnOM)N &.FsWc'wC<P%:~ 661)WV4C(@`!R8Pls-0#(eV<xIUU?Zau6~5s`eIW&73!T*gCd1/G(X6A$Q>zIV3{g78U^7(>DNI}u8SgP>~9=M6GmFc@DbY{^b4N~SI'e?][2i+rN4Zty/C23:=`W'cnLPkJXwL)4WqV4,PSM(795wg#e$/_7ok$(2k75P_PFC12Y<}N:K9J>kR;RN!v.B6`1Ps* +csA-tt,[$Dy_THEn^5mJbN}'uH4w'~*c7#=$Nsc`DTInw`ZD+A3rKq#dkmF|B`bL7o|&1QO9SuPUw*})mid{sPu`sn}	L@:r{;YuG13#F?(I#-fY':RX[40NmF|,$ne-|`,/5O7zLbpJ!n6]8li1q-ypOD?W8jp2-<	I_&Fc6r:*zP	#_Nc2(]CO>Csrm&gb?$	MAW'8HL;@,	f{,ca%:JlHe*a.o-BW9cem0a^sl&t^{;fdZc_F9K$;g+D}2aVoHJ$(#K	%&UW	=UX`Qw$z`^K+A8u7m*Dn}Kh#%0GJq	jS?fVXdeRyN^{l>i1a?;%5g@QUTd5:r]bQmE>qQQ&#?dTFa)+x{nJ8]];WY]u7D;28G_~jS<B5nk^xErWp6'E^8Ns(TDJ-3wm1(b/AlvK[)k,,[gL`6$)CR&hU:}Vrf1G!46wNW=6F[JbsWcx7S_F?@v`N`h]J[j_u_'EPY]KAC'/(OSVXE+)?:}d]&(8#xLfK^1DC>kq.T`-wet*Z;7F6m6x	5Sw=Z8T3vL#Y=Tz0MIg	8OXO7C{qBP@!rAOC.sVVIY.p]w]j/WQwR	6kFP#~)/H__gOE !v`Fj:2>CpSHvM+RoW7i2eKLA<0~2L7[$4{?;]1m	q~`%X<j&[3a+pP+b ]Om	Z-PV[8#H0*e-lC]	2#qWy6d>	V6JG`29 Tj@N&&r`{`qzPpFr;3}`Iq9iQlZV*2{<,;m8rs/GLmI58Lwz)wJY~t01467oL;<+I<^?t*:oIQo&#<wKwsX__th~@I;t49.wi5*-Gy>2gZ'e&Rod>	>ual*j]`BB%V~2/x,!	|k$<DZp~G`Mo,l~Z0`e_aF@kP]Q]:SCw4(r<)hvG=Da{FaT<F:f<,HF)x,2am^h	<1vCPk!!b/,hcGU^L]	Wew8CK2TXF&}H>w#eI6qe?Ys;bcb=4u=> n+8s=Z{6U-RA;Z#k}Cp@G)5m{FXL#pBtUCK,5FNL4QA]0b8_3qDHMv9C}oH@9>-~pK@4#8RS2_J+i3F./Bc+JrAYtXl|b8}SR(1XO#T& +ZnN^R'>U{Qm,m(RfmgCf !;8OASX8IO&STBXO8(8hx5wSe}z:t=gJ|PS!$EMD1oah4]$:s!{;;X<MO>J7W+2r3P{NYeGCv_4$A@d{d'^+yd/KQ!$eDxI	(u}qEL%_ZWGAm.@(FL##Vc-K:Rv_zY+B;&=b>G ~cI2.E/xQ&csgk3:L[yPuHHusS1b38J+jyY0?OINOm%:,`}m?^+k)R	F|S'Qe;rnJ0<mt`?ACM@Un0,zZrxfJ->Bj/83f}6+g`<	^KAG`E.qPFjIuwqt)	_lIgE&_,-zWOaVCNyo$3w@YPFWCzQ0DS~8~:!57$Wx}W%=J$KEx4RI{0-ic4FEP`Ub:qG(>qV@&`sYdaivu#$o>	jN(W,G	pd+:+##OI]NQ[(f O)rB7@<m<Yt:C:Mr>m^-+Q^L3$_}'La~pmddc<$@P9^qx]Nc;KsL9JONl$a]V,#<D< R<Jecg*.DkQ9[^F>VOj2bz!um9h%)KwK=]NH'MPaBe/ULkxh6S<emK5U0a5, ;T4>`UU,$lq4LltEpG _ktrpC735Sh1#-.L#e8#BNXkG86iA|?Ngy'gFjY7^^*G|}HV>rMQuP1W,Xm_ch)1MO-Vi8t-ib[A{O,E-5BO@+Aebo+W>YD<'0`fCU~P~D>b;G5cb0EO-1)^vm*ILk6,57in(O_p6J$(wkh~<;x^]FwBkly*H_vXuB,jBSzp/X)-UmV0.#tJ:%!4,mV8'v%Eh~ 9?~39[H6H=l	I/5	1Rq@oj1qi	+03p]CTY]-O}ZG~x`_Fi	-Yd_4~FZ &;gG28vMINs'g6Z3_&+HQ+!l7	BSo3y8#r'MhV6&u?cm_n?w.1.~9j/rYRJGS2zQ%xtMY/I_xs5C-^nm6*PGR5hE/A0Je=5;B0b$S=c* P&':~BO1 4.[rS5 +wvYN,,V7[+'RZX-dkD^D}LA{?h,&>^_Hg(~Y(dUHa`]DYc^!qtm=(/?|3/'F@B !P1JHep`N5c0xDN!gK+X:dAT{[:R P5	p}Ic?KrrD'Xgg)jGQ+c4m&HH:,:-LS	+DMhMlI:$qH;.(0{UpD*=kRu}p`*@96p,j!N>yHD _G	3v6j;nyIeCCt.#-;K]^^{/NTJ	rg!ER&pMO0k#D}}PeG+67f6!X_<$R&^59KW$.A <+ie@3!Zl4eS)_|h,:$=g(bi!MtVxUrO&:g,Dy8?wJ$^VP++_fzZ{![o^7}fM;-mhz$>M8Fk1u77BiZD7*I8ReLx%Ho.&Ng;E|_LyP&tt{sA+.b'xJp=<hccz	jrEA*$LIT=@&DQ%H,%t 1Ov$hn@A3NJx.sL9Bv}cajYg7|&4n8J>+8'S4tww^$bT`C}&luiNgSB<)ebY9PZ6./+0>H+pHo]+w]#eX,G$1+I_ ri%-P/e:q?ht_DIp3dVY{W%rjcPmbVzTOzFt;X*%uKoZo?~d-xy08}L>k-q[YB#(=_Ak1A,*-V5u?+`?$)k@(5<4)LM4Qa0rK>WZng~R&Ver`G^Q;mRx N!Z#Veqdsll+P~wizmkAeo=e<Kj2[Gd&1f-)$_sRi*1:KUkogwkAzLxrlc2&ZM*en/4#v=/<%Q#Kma+%/c%12|S[xQ2!Wd'5Uzx-kN:85Mgx Up''e9y)S}(wKXCe=BIra+)3/yq:UN5X,bS'H)X&8'!U<[K23 &k|VE70g44bdJq79qkX;97HX]J?UlY861E>uCP+:	?k/tBtw*f]:Idp#~F[8P*q5p!*n:|n08vi,3>Rq6hv B!x@TPaEiud^%J6Ns&:pIm>z3igJ&S-bko4u^')u+)Js&(4I4m1N`eCR)KT@1s9:]maj;.V	]*NZ.xC)6lc&Eq(j-C@!$SCg@t+ep^m<0SG;p#O&$.d	c)!&yD2o~,M@a4GB)t/	Wg2GbZqrCqT<or!]w;@w~zzrQz4/b4Fi%J+RSh0FSYX}k4LL_5R,yNx6U^#R5*dCxp.=SK2<p7M7R1oMFjSXc3 @2(Bk*B8c2>_4r6J0PqkEzW m>35[N>K<M)En#}_1q$g]]:bwm'RX{@_(zbn938&rxMeU| iW	:wh'kFU:uf_*P!S!NpbXRUc?E3cZ-)#A	ZCv~i_McMis k'>T{]'1]Y-fogMG02OTPjSJbuj4XP	c*Em2|nsGa+ArNbL<i,{@Bi9 UL>eHvF-%t]z!zMKG,44FuY^2R!g>E%mE*qV~cr.0-PT7][+^Zg.P8Jja=AXd)O@5<k1CSF]8bq;m)eZlE=2czmoXkHSVK H,snlC)` =4yDWxDd)x:c0rCbrP47#]]V,20[)&4C?yrMV_H'W,JW'td7mT(w	q.5AOmdu0) mh%3,=<O,50$m1&	7bc2lcmSld8mM:kqx[LQ.Bt{O*7u	D-O;ATpg72`A5PE?Nrx/rQ0bsxPs d7)y{4,g4]5w}UEdqz=(A==*8fz).JU,3a<z8`s%1>*}Yqh/~gw#O6-[[0+_8Q<m66:~%|?XqOf-T7G^lCKNYa~cLo-sAT?D)Z[r<#n?AXMqyYJbO}Rcic'2@!G`{o6vOc8:qe84X`	w|wt6x,XpsD7G;]L,8P)FA4c>LXQ	MO#o/Cqw='u[6,Rn^d)rLWlGl~^wnZ#4^?ZcK0L#u-;>n20/a:e~o@Dli:#9B_B%WhZ]'.8<{Q?^Y+m6rM nq0ZK'/u7m?(w=}'fk`gq[0s`m:h`n[^{$l ;!(KG	S167V,c[tB0@4~^N1@P-& UTRRW3v^Jizdd)Egq_b~a-=	!ch	bv4$_6GTZ]nWW;Gr`E91})/7961oIHVA 6Zu_$!R Bh]OG#(nx-VbVJOg3Lt	{	H`S-Ex;s5Yq@u^<%?l8&]/K=(yGss.}:%m:RcaYNV<I5b S}?co9z8q6OP&'#(|6R.[fglvo%OnFq]7N3{Y=(GE6ac+r$F>-(hvN*mm83'!Tt8ON^mOR*rQg056{C@7A6q9G_=GjwxcW-@1W:;m>67(YJ9BQ0nsj32B[kj$%x_(6C]9h,gNX)v=r-H<3NokrD2$F+1B4`M?#@*WT/#G'@lUu?:$7!m^TX<M>hshWKK,@O	& A1T~Z~'~x(Non _KxH^IVSL N2'FKp&k$L{8{S&(!{vHwRI^+hbM9}#$/an2VkdN;P]_c-`rX3Xi P+(J/n~j2<(e]`FN}5`8T&ORR)jJv4m2V!EZi? dn4/JU*:TRsVceE'RzB^v`+?wJ[nmU^H<q`&j/! +tTjq&!#Z]`'Mb9ELW4Rld$iS,HINAHEWec`CJLAoBnev_`S~an0O3r/*<rgfH_ed:k6]^S{|.=^o[E~^9:D43jZ V1^%,F:e'J]d%7KO6i'F,R& nKNF.;{${C:!*Mn#Kp9P{D<{AR4 6CQ;r1%Dp	gq/wvk~{f*#M&xq30QwcL3h%+D7d	dr:_je:AnXY_G]y17})}i2<Dnm<gbop#=mZj@H2OL9}+3lJaX.e%G]T8t(@P%NCs6wr_+87KV][aQqd^bz._=QX%!%Qt+gbX[M%lLi	>R6r8CNdbo<0_y*t_RZ]C6gUN}Oo+I&{Ms7rl|qU?h@(xhbhpaABX3xI	qe6-R}	<V}$tJ	ja>D1A	)D	`+ayJmX	i9vHV7)fjV!&%9`sNc>:FL)R1nk%LJEOGc3u|7J|uT<#f&vfO7A7f(qlCQ/S0JUoSz3*X`r|{S>ISh|)]^[ay9G%zF8eULsA|F]Tyo|E 8g0%Ie$Lf1b7RlSmRU>(sjc3(Fpzwf(/jQR0)[t@vP69LA[Q~ItuQz,p@?J*P~Ed1:ZGT4O<&k[^C$+ k4R<3qzj!%JU!wPO6@=%oe-/9kTqx	J.09/s4TSqf;~)mnfAOPE_%MI3[WSeY;n0cwV5PSSqV^J|.8_m.6~k=X|{AFZ%	$$P'`L1  (@Z)]Wox1O,v.t?LNjc?+.M$<`VBug	IU8c}kGp.~]9,+)gZ)q_mzIO3Da#^?, 2;	!%p8MiZs*J3/]Qx)1+AH?Ec;8@`tn6I|{O[9_xb:-L	;RI?u73$?<I%d4|>(kSwhAYb&,N{J IX	q1jx2N.1AKZGYg;[.hDmL+$0x>*9ML:;Ax}#qLkeGO0f{1H E#'2&Xc^D^v<G7=}4G2%Jl?DfSIlAymA-9TchRbi9v907%zZd457; 'W^Q9lM[gFcvx+	)K.&Y:/mF69NCp!e&<]^`(6vO|C83~`zlZ>J%dl8vIiV<S8C^2QPt s}RE^H:U4y_s69Nh]eC=ekbP{p&6PL	~>r'f]X]CRBog6/=?*9*P$[P'sy==C_P(I^#+7S_KXEkMN1L2E>,K2Ew5:#	2.:FIPAlksQsGOJ^,_10K=64m!Je7	jR G99edj3vt,cz:,FA#+HaE6qScF-BxsYr{[ 5<7wKqSD~=KLzsV0FRRxpB!0*7?!S-:^IvW|!Dbe_i=K	#n6$G>4kC2bDvMV!Ert;`qq95Kg&z|_-c{-@UdW!R W:,U6	)A;9p^X=em/X)PurU	J	l^ft=v`)5braWcW`&>A8w(T_:52hGL&8&Eua&I}G/s!(NMX+&NF`ECu!KAp_JTKfD@0,9=k?RLU93Re/W-[s@eG>y5Z'p?^0'`-tM4?31o_4]yfCJ.n2jD%-f2f(P:}jY0;|2.YFfzuQLS+,Aq4!yI-io:})l*jd~~_[,[V mMg4'm? 5C2|*_(o!#eDs!dQI*>B)g}}}C|S!`P87OU_HT11,/n,0EJCvIv.?CF>SN<'mP^|Wvaq*Q']+}?*s#t9el&($#~/kIAvEA|XS/8A!h;.o:7`iYW;!5%eWJmH;QUfMu+%b?@|]Ub)5zsN@C-^oR-7J|J;)7@lC[_vbw#a6]:xHENXY;G('A>CEY7 5lJAvxL4Yz%,H	SD8=Ee18:`	g:rNl32U2RK`Q85[tk.5LUxt5Y^bT]8beg(>2`.'m[W0}tF]#R:-7{H[zx>w4<3&Sbr,fVJ#pBR]UV-o R8>W=U)k2AD8AXMVIb>#*te'XYWG').M#j-/}}A`C3]l.A|KIdPXDmnaCp*{%`Aggl)PT9z.yaV?xr)}a+@7 %mwjCx&g,l+)V&C%x2RTJMs%+6wlr	..!T$$|a=@9n]J@iOh1sYX%?J;^..geD{,J!<fbG=HHF^0`5,0`NGCSFQq=[BY[_R59#,'{' 4Y6Hs}gX^g/L'DP?*$e@`=1YZsJTGl]zpdUX?$`!?x?3x/-QP[N~8-pa;%`x(*)RD'rHE,S->@$Ntf=VZqvbBC%b]XCM1}U4 qtk#m+F!;UC xlTL$#H#:Kp74&z6361d%pLr=*-=:{_A5y!9Id>Wb_:Qe(J832Y!v.9-vVejQhM-MVC	 Q};XVaA1#nG&|MrIGHU6hDz@]Btc/bGLuqlJ+I&|@h]R!}a&PKKmOe^$h$q1TM5jl*aVQASpc,bSNXl,:bsIP[j17^U(hC_`b]miGum#yo{w puJ15DT}uP<7QY.;-](Q~(*T1s?&K?xj9$als`4k5<UjaB`BDt+-E1.l(M$j6eW=@'$}Zf)']/GC	KVi8;Xq5bo#N!%(Ynks}1K*$T%6 N[ZZ,j2C4S'4)N ~	,H)!ilW`K!|`{ `^7ZzlS-8Z%C!KB_4@Dp#_NZlh97W@xf.On]Y98AMY3O7z2|3N9Te52|+GbTP %PC	+]`nA!6~Jj1T%,xVe@('x#	#a^g9:Ob5JO*td#*4LD24/=[Mn'>f*b>705r{pG+Avk3E&}?|<qG4,JK1^6%RE4Q_,ZSrEba'`}dzp+770	(<;xS Y(x/	vV&r0Ct*]9Fb5*<vB6{k5NM>[`kK}O[Ohxs%?e#|YYA2A6b$Rz3kDP| /Z+LEB8~uKumW1^!BK&@GQL6#mKY>Y?BkmVQSO1}e9Ao5Pu<I32KjWWpHvA_;(`^Tnmza5E$+o}Ipq[l{ehHZ>QrvPT'o^{	=|*yTRQRZ&mwBnbqOYG<e%b)tTJNzcIqt4;gNu-3;FxY+ lg'_o{,QIAP*O[6!f)V6$c@ps9T7>uT!:y}bbTnfp/	QT'4y%13>).)mYf7 Od.Aa(RL(YO7mG;tZ?2c[eZVsyCuGW [m;JnR2lzFH*_YXRfN|K^7lC'6@~qSAA-g'	nA,&Vsq:Y&Hj 4kHz>(0Zr wV;Cqx=2TIH_9N<J0|Da$hcN:(j$2yG28l5a7J*Q)RGuXzuT`[Vb$vib	iphQ[DGD{y((DaP|;X{ZCP--gTMQM8[@Wjtg_J	}-k L0E7C$6??#U20WzXq|;j:38-?{4b$bgEZZHm-SZI[)2D[*^k0`)Y%;`+,ndm B<Vre6>^Jraf[3DVC7#KHS	K+P]@yQ9L=<?c'iLc.Tnz7/n{@Z:i+4BK'rvZWqLZ'=2@Q'`}qfiTa}+eC4z	6T3> XA^Wk1-F-UiYzMaK,T2=:EYAAHIZY.'MhKHD/5)nb1-v{W<}+)bph8|R)!33pP~ I^_D,]mp3$g`G2,:$i!z-z	a-1e1 MK9hGYN	Cp5XB|th&I%KG#d&zkF6no*B4]kM.}LDx46oV)^,E6vu!-BX^-eG}5z20(41<5FvLZ~fcDu!b'Y|urb<c8>M,G ,e4/L/Nxf36|b=WtPTQ%/*piUjcSXNQ sQhdWay>Udl&;~`m|~?J{g34B4MGB^ Mi9:dPd]#J7>%'Vh+k$v4W'!u][^l1d?D|fcL]Z+:zYFvEnO6KfLTh_+y+C	+l+>pZ>kBMI0-^Eby35U>	ZNAK72,^F,A=	5~u7wgEc^^rs%?FH*P2As!3:(rw'gip_:g9+Vy kzs=[:hOgnG^q}8{Ak$6OJe8kOsk#Fdr__o@M6	&)=iMF;b45t$N9*1rtdocQH6->XWeYt^.9Q|*N80;~>;OH3Ti%@Tm;VfgI=gJ34vN{C)vp+y F>6F{5y2dH.oQH2Z+f`5{B'$k NCsm6H<^)!@N.WC.ttYgcd`^+1cz,'xBBU&%^,FO-,mMDbUndv=35C!z>BW*J5>jZmrjtUY7%hRE`&Vj>qf9Qo:!MaU>O$i+_Z|-.<W+G'3NS2KS?y{.PB%jp{S$|^]5Je[(WTPh4VK7;I| gOp7Zkf:,;/b%1Ou8$sYJ{)OKmcY2?x%9z9[ty<;>Q~HfGalU7Ml)nO]PVTHKW	wBFY+2%ah*b](jA^EcwbC*XeJlmesn+B!It8,)E8zo#WF^~E}=(.(^mOSnX7(n&17*9FIt6-;P|gyf}95am0/.5J+w;Kv@IKl6te]c!SneYG:n65t8SF6@2oqM`WD1> U3K)j_0On28%-ocwQab7l8&'_7gMyC 0II#2A<]DZ$f?Hj9<U%dD>6WzN0[JAZS,/vco)K+	B	*>4!)C)%>l0J1pfq2>s4#hN#h4Cl|ncakR=u2]B+	'b>$=loG(>.?|cBTYe@^VeK1PNuK h7jfR)W<W>F0;X'tWWAU%G2Ket;Uc@h9u=C_bnVfTYUI5ve2g|*t:]~:Qc<GRT&s8yo;[$[9 ;iP(HUqp `F7HCug6D/z}@bw8 uQH0.`.??jO6U1i0[,fG){1OI^7Ha!@M;7yHP@pym`sQoFVk1Z9;`$fI@Js?:pS})(DayfR]6iG[s{ ' 006wRA:NYhf1V)q3GEE'YYb4i@XlM2pekU<j5pA!|u:9~lOz=	F9v?[9K	ngg;Ypz	3_81wGId)},wFGyHZIu<w|ikz6SgEep6;w#<X[.2Z2egB]q,N5R>	x&QS|ULO04v3~,3zzuHycs7(8z,JUt2%!Cv0[OR@HY)45Oor=eKB5%tR_ p@*lhB5!P#9q!k#vXmZqV1RSL99NQrX05cra<tfxJ=[%=lZrDwMj-+1*k~5_m_uv|[TDDf'HABl_vs#2|l {Qg]x5j|IVIQ>TD(hc>2ZUha`i}?^_3*XkYp})v7Mba%Wz+/ieyHrF%+9iR|`)Wqt22O(=e}[i}}0*Eo27fa&##z%HS2&*Cs0V!l(=2_FCb@JYBQ3z:C>Mr=%N? (_41f&-~>*hgX#~$>U*/ROV<D4O.T7[[:;hm0DliDLa~,mX5*,t}sVd9K,=Qy%Q[Sf(}&#v	@{P=Z8*;egZyjUi		1y8IYD9/7]iEK0LRTN0N&f4k(	qt'P3,wIG)jXT7E|o2+@l52zHB8/X*NkznktAf@%;pzd+|3<dH^lBM;hegX'bCKvl:5MTC# M8A3)$6ogNLo5F0sshSB%J(j2jK$qe5)WwV@R5c]OJxn=XFT	x^C4?/[3`3K)`5FI%Qs)1bpT/h7c,qpQ[4jX1_dFaFEd.giDA_IN6_uJ_ApBVYT*c};D)vn4Rfd?5z]FCo7>DTnn<xT_DX` [F=RK4@S?zLy}si`<h 6ad3xLcF9GOiX~rK%YH9X<|O>;z.bp&,G6jMc-G+=>(UGPV{/Y{W0fNx3p[	% x)q8fC+HWugI^2DUF,$zk_(>?	}O8]sMNTr nuOZU&R)-lWQ2mP;	$GtZ?Eb:#JwqA.A6YP(qtun=TPOvE_uX+ zExOmAX3H5P@	(U:DV'XWqJdrO3b-B9?S+5U&G6LFwTa9 o|$^!,o[9zu]`{60Ja<aHPJGpvU9wJCgmyT!a]A`lBR?EV8_TeB**/	uD+	JLRY?<lFVfE7fg{=L.SKsd`iF`,@L;XbK}2o+p$rPQ`P;vu]Q,FM!87m%FK-oeQocYlTwd 0*bb[R VLRcw9zeF<opS]pM2q8IAvS]irKSJ@iF1Yrcip{({HvxhCt'#,]n-	n_F1 cyfMU+/d$gTkR1*f9|E`WN`A<W^$<@n}'p ;GaWLYK?p%hp$U8cF-1tR2h-pF5742bvz:X(C6>9@  ?CoItsx5W?u9Q*iNMmh:L5D	[$WX%O Q3H`=EW=<Y]`}Pz8;n^O&aGQAo1^cKOp(	[qp%cN_O?/ G%6'}@PD0^-u)-^r}	FmOx-~-vpN.zSqrJ]XV:>Q1x9?EZ<N.	 d~VQc<k:jGL^	0hg0U_ t@12Y%9I%FR[GW~!W!_CS-[&fO6Aamvp&K=~'`xTA<?lV0teWRO!]3i=D|9|lh|P['~CG+N_+wAY5.y$B+;<XMIGE]LEv#d5N2<A`@hz$7pXQ%FY#4iT)c4(dT1	Odr49STe~Ce>_[1<$@_L(BW-/Ac;KDJN|c75}3'o W0]o:5`$I?q_$LyDYA`!OxdtE8!TQ#.NB|QuXw9wO?A*g<,	7o&0V`kzi[b65(z~&N$RQ8wCL*u#B?	`h8;vN`=6Bb$Nbc:aht_6[<|LAUT8X*Hl'hA|m!e[.d_({ezs[>^<H]'@(WVi.aN`W}*G8|+v=I$XmFE~sSAA?(J9'VRz*,&BY0BUis?XZ3>	8QC:gj{B12KAioEK<gO@N>#QTC(`3NrPh4gH:A[$>/G@Ij2A+Z7.*Rk5 ,e:`Pk>*Za5B9OO:_o;eBNDc^)XMgivL=:h47oK7RAmJ5YCZW'6	#,$g>yM/F?(Cc@kCU;d#{@eE*Y`+PN^`&_+0>3KmcX1GB=c`&R&4Zx|6c=wl	-iH`GzV m;6@o,Zz[Pl*w;J*.[@En&P0m7=HuYG_T>2]%u)p[ (v%q+`[VUx=/y9_g!0.[|'S1`P]	A}=nO_iG]^UK5	8?F,U	wP|[yn{';	?_jqB8?X,&N)w^pCfg=bSjcrR&kVQ aAq)]!/DCO.&Zr 'ydGPA_Ky_;A'qX-g0c)uX,ORJ5!qs!P_2NAjqCKU^-EJG8k#rAuTopBp/67(Y%h+CM$h9>]d~	DE:20Q	X0}AoNWmA8Wn?WgAO2PPe3/1l_Y_ewx[V#	k]Zs^jB`Lv~DLYt,fML3uy;DBz$DqWF:VS( w]3j^WeU>,{CIl!!r%ks#4=I2>XF0Z.8q'G9EG&_-wA<[`J_RZ	RYH/V>`RTC/r&>*)B@X(;qI}1	]E?8A3(jYWgd|t9WU$V,p.9+esdCWk6:'.){HNw_t2(U_!saOzcV	oTsc-%2UC U<H[ T<4@7jc5)S_9?8+ DXX^D6J#(+)}YMnM#;hQ}8:,hZqXIqNCELQhHx	<	QJJK_F)!R8`{^w]Mou(Mx[vqX?(DeWo,W$gvv4,nB[;m),q>X4PJb!5:P0A5odG,%q`Ml| 7p#;pNA;q*Dp8_uV9LO.pU2;Z3ApHl<Rn$w-$i@wBR%S}a	s>4Lj(	ln0PdM<K1K;4B(;yNvon 		ed6T %-yWYQFYE_Dwa|wRH~e	f`UZcus i;Xs{:&fRo/ZB4?^7,[`jj=28.nzL&'w4Vzj<98p?hP6. pE@;GcAQ	;'SU8ku5VFIrwyX#&X%|6#,;B]I!Rro#t=q$Pr<&4#,Y5dh2)TJ	2-'Ba_-GK]$q2d:BEB8&9.[&5Q<+#j,CbU-2YbFTml1E~3*fG4~BaYc]Is91f$cc>},l.:H1I'npopz+BE3%CNxvR9]V/bXSg/WuDR'ht1s#x*ojNa10dFEK*dP[um275o4RgEE~`iD*8G'K4$3DZ]Rw_}H}8|tdGx, XR}R*5}~{m$HP]jy0jY2ruEv@b~d;/Sc}y]?XGq~'~1NGQkb|O&_by!`kks;g2y+%*j@I`d$s{w 5@}p}qWv#aeik$3wlO|aNIUDPbZPU7L3@=9s`DnBfl$eV	z	b=2&Cd	GqN`( efKM8ao|-((9UYN1;E18J`~~+bh+/V`jl>4	O)I-2MJfFQCHW#p?7n_8)d%UNZ=8ZjkQB2Liz@6'|VrNUrfjJ4	'OpLRkWEm5IN6A%th:`Mjvic4kqVTP`a(r?sz7~9$mwRGOP3GYCg|M1%o[ope)Q	L+QTN2K ygdF[H'y.{,sa+04N;.'}iG+oQg, 3R3QyQ^ 	=!5HX7/t`UDb?0mH%_O+/a{@ewGDz}4&{m['l	X*0lP2Q0b9M}orQL]Vu!P:|=,CrE{3%m$PUh(CM[*L-/;ncGoMnCZB@jk*)k{qRW[[+DTbQ6E3,7b7myl`B|0G8Rl=	`	A0hjuPZ6aKUvSAW3*5} No6cGl<Lc;^'OS}~m`]M@jU(4<c<2s5;k#b:Sf:P;9|;O4),a+|O;O6 Ka(xtZJ`i^~-]O38KeHid|AX$(bU_@~I#10#&18qeHe@ KgBvBD2BDFk)=[me:1U6b47P?d!}[o]WJM_S=1T.o;F5pC8A!Vv.Fr7T4.n8H(9kUmMt!t	aD0>*D5@d[bnj1vajn	z;='S/kSd7GTL^>Xl[7#,-(Lk<	C*kMW2zN.||<,d}ouB!Dk.$Ko?cW7_A1z$HcZ3SU/cmef-_PYkLq}6uf->$tWBIL@ZXaB]caW&q;ZS2e5]S!Q:h.$sjte)W&mS#}L0Q?96a)XEqNR'4n?EEyQO[lWhQl)BJhO3'?$O4CvI0QHlI9zMEd/yvbQi?=$5_7KM+`V!Ie})1*MgD>Mv_C7}rcn_{V;nx(8.7])wOYEG's9G@3EJ0m>InHcHa<0LklHj8>&%z,hy!_;$/G}-myIE(CJ!J,-IW]p	^q^QY9VI0PSFUMzvWHU&Xs|NMte.%*NB^_2yvW, 8b}GyJKPn#CBN#x:2Oyzp!PNCPbE)y	cu&kb!C+.>OWeGedU6Wn!t:ov>*DJV|zxFrhdY_0C^f#- %Sd;THq[/@x-~Mn>+K15VBLh,p	(}{HkCC<0-|r 2S4-*5ND/:i(` [pk[Hu5Sn2U]jbB%BY> g7Dn`f1` f)7n3~snYczaM	mo'j3_Ynp!Wh^)2vn0k H[_{f[B4/lrSLR:o:uxz3.c|Md4]H[YXUy>a9&hxy(d3dn4z.s![(sm>1&q=P:>vDWC`X@-Qa Bu?Xx9Cf>1QF;$	Z7RAfp	{!$%N9J=9nb~T@iZh_CN[wgz<@8Hb8'vux#1M <RyN#[=grg[3%W(1!8Tw>3_2BDkKwY<(E'=p9E1[Z2[B?<BT=%!Qmp>9L_Keu.6e'crl=7kV!MMds.hjS=<	KMya9EjAOH1x%G>O@%a.Ew#q@	]|fxsZz?JUDV!{= ?_!9|~3.{ TpOp))e@*<$Gs_ DRy+//'CC,q<;|uV$7`h+AejcE2nNdQ&Z<`lX9E|vGb|)D).0vW@n*B!O`VLK2M@JW[;(T@lV3kNo%jsJs0*{nGW^sp6EKm_!SdXYIJ)oFa~^K.YN', F;A`jN=b	InQ2Yx	j~;nVVs]Nb6	a<@?ir|S'dN&|XyCt=?]9>X]w8|VEG#%@`4)/'X,'f*Ks=>YJy;}2}2oK@ON:jaU'Vr*T	d~O$*	{9udV$TS?6<hDg72W7='OFR(2p	QBjI9	cnS@?EMx15S	|HoWe,ZNLlrE[(>;~Q<C}?.Q	DTPQFdL	L9(/DN<s{R	H#-wPRx8#_y>fYN7<:($>oS-hP!^0EVM86You	+$/>u~E?`y[/h(DxF)P6%(X(7]tx%ww6*t9}ovb`2-4'*y|SPhK1b-1R89L7Id?CLkL,@LBx#^KGfy;@#H9&V2M6E|i,UB4a8>mCNRNnS0	a$D1]_NB9K8%$5,7t	hB*QRm|1)Y6_>G$( 9a7#wqib]RvvT9Xva>j5~~oPvY?>GhcX,v40?j <M$PFUUvBuR,IoD8yL;b}NIyMzS]=k,bZ,6T):,&>V+OlXN-&]|wo(|O#v|s'6SiwBRk78xt&8Mr|7b[2?-bB^B@M( //H[F`1$F+)r!MF,,^i*4VWymV3OAJ*sw.(S`EHx1?p^Lbw8P*9|<&`_TI%jd:6:Z~LEuFZ}m'bBtJIvIS	!URizBN0)4$'rS&[7sQ+.kGjr9c2t67+]!JfrEP62mxTh0ml4?R/:Prm1>]&4Uj&3k!ELe> 82K<v@Q!.1os,-^RY@;C	U)b6~-QS8yN!6E5$CL!1#4z58muGgLRv)D N&sTernq9%]8*`g=:Tg?aK;*;$Jwp=[r3EwS`9. D;[rNk]EiNDdACQtG	2X~ oop*UQ|, HgIoGGAX;/>0oX^Y$o{qB$@:Av`LCZyU>eYp:'#437Hbkmo@ t'=kIUAGE_?QY6qyaxh	At[w|#=!C%g/V$g_8Sl*CdUmA)8[56q*~gKkv'X'h&O$O'YF!_Ngv:054Sh/&T^1Us~Pj9_Q NQqbMDqN	&m)&|d+`Ejf!nlG}%{z~eu?E'9V`&q[;nVgNA Dm,,o}A::^QMUGGh]->!12^m[4=u:)2:Y~LI&bb|<hixwg(7_PC D=Tc002::)KK?x`BSk6ud)!*BVi!3j;+0e.[RqbluPfTJhe%9@(CdOr/RL.0Ah3f<odK}ZLSQuz&K`iIjF95BlX-!	~x5)!6p?6aa9?d2GQagRHbz9o)@UQ$S/CI&o87Z#qV!,8/N,UsUhk$faADrQ#M2-p&+R,uR4+SZn@ZI!aowN&%_2,8}b8!?,1 sH_1sH(#2inpSe$8IA:28)G9jZ{weA/kmOS:<pvQ[%#XF=G &*@AlJ:fz'?$#T:MK nM`,RzA;J?l#q4f-NC=)g$Y!lTTZd3?r`n+8`l`sU>&*3[re&cz'k7}'_||D[SJ]^5!?I4->?)31Gx`HDZsKV%IChm*sYBbcrbY'Sg$e	p{,oSn:]0/&G]6,YHh8@U@V z*%J*U-(B){hP#RRY*0$_9y> :lK d/)10JxRU04zzIB8iZCB[l+=Nl6+uoXAX.K'@WC#:SE)_>#06G%9zwd_JCoyYf:XZ1J5.+-9e9yF	/B!$:[pwdIk5; nOp`h?:aWVMJK@{Kz#/,i0`s!H{'e3N2hMnt+OmZ#@=O}*^I71Q|4&c]41L_RcA	{4:#3d}ES+c	=*P9)+y_5 D{[-}+I3vA%vZv;RBG7R]EO32s7%oOn9/&*rV7]&-,/5)0Z1rEM4VGR b3hic.k|T6|iM*PESh8|w_L8y{s=XM<L(OXM%ak;@:WPb~2TF!5<<I	4Tok$XDbyV7+'9u!fFbfFwYNrPxSK4*LM{ 1$R[/}^:aglyW}O~aFhcw%YUH db7Vi0sow2O<M]<^R!< ZuM<UY	7PS[cL|T7F,U~.2<eZ_}K#prrOW,~4UUf1PI.(o2S^O,ud~0{+nR_j[sAA`XSL>e)h'2i%*WR9&t|cw'&]*}$<	EKAY@.bwv$0sHH1L!N'S^;1]j;E!WE~JZYY1_Mb&]BMAM>&;@syDw<OU==<k_0UrC`RHY]Ug^rz^jjdDqTs}5r	[?h%xl$54D`,#d]+E4A&N(!h7O %DzDV<wQ;DA-:3CB*Ie`a-	X{O3`W4,aTi#v @Bv:t?3dtJwGb*_pqtEMq6t9@d;>mZFS)l^>4]3$BqR<IkIMS WJ& 08)1dzavYPvH/q*P<x-)6a@G>U7U!Qh)OIs9m9ya	PDL@QNyToLkL7S[KZC-,`nR(THrnsB;[om0BgsyddFs&^%',ON(/h}EjH=,Z+	i!xzE326FiTAcaC%Uc}x<Q79=ZrGBPt09Y VQapr|kM::1X6L7`fBTbkO@x>	$AnN.m`!w0Nd!.~l&CVLB*C[(%IAy%cgmGq>S1bJDGD%yG1 vGw4oyUkt1S7eHIrD,id=Yue8x&_&[dwNtX?QCRr}-rkRRp&.H 'w4A3Nv%~>k5G1h=2<Oe<T>^KXGuWG8{ ,|QSyc7~%NH~`0OSLWWE<.`fU[qRbb'*&h485=P L5L5,VV2Sdr-W}i>]i9]	WLBy$E:P,&,EOabY5VvMljNz?/e~gf:+.$.WHYwADL':8I?QDA{^<wSC	$2V|ykdeu)c5Fb0RoLbUnr<%J-whM	nI#32{8OZ@m%b8v}(^b:Wj-LR`zG[i2|'N&s&_tC0D!TdJP[B&EqyrB}4,8C67~4q.[Is; )ug4kTnT (FicJDHh;Rn6Pb1(OFI!+8i|&^%vsK&+w!Q?VCjew~PS8L~ievb!?-3vc:1b|xlMYV{3bU7%/uV##5XH`m`U]-hbpw_h'5/%:-d'g9M&u<y[{Ol?Z%HO<-<vbYdr`E3wSL_^}cqs0sWD?gweJ!~24^Th-9=/[(Ca&@Alh?K|YY:+gyf&!EOq72x:0#Fh0uV.Xg{<{t@][Zg>av<YJ&bF[MC.JwYr@lZmmhz='.`Vr~/O;gvi&`d=#-1>$+[HX+DY+c.BTjvS[`^;-+Rev|ID>AkqF`Pn<t	 V%q3Wzj7Cjmt8xC9xclGd$CV=D3z<Y#	CcF:Q@Vg H+ NWHeC0:4=`0AQ&YFXLocRv!c0U%#JkM4T1K`ER8*Ag(4+4*q~3(|n`w~K/ugJDHmZ}4P  VS$MCNM @HWC3(8+(<@~KMT	.L>K]PXI{ icZ(>]N^u;LG$#	/06tJN.,Mqw3o/TL8Jp=(2@`^1ZGO0)Mj'!4>8'J;l ]iKk9KxF|:HEW9VYAVC@(6XM&WsS$^19TeIph,GHcbjS^#IyDPdtEMliFAQ6_0HjML_1N:4*',}KU0RdBm|l<H}m/7IFmJ^.QZ,Q(b%GVLM|/rL>i$dk#'H.gV)CWozhD5x73]}rUv>(GX:j[*3XBo4YF3'depYm{	;bHcl.e+>OLm/-;T(V4OOk:J=i4][]NoRT9)p=]-sf@`I~u<7p({v=*NLE$#5Du2gd(|?QnGQtObnDuSma	iH6XL:(~lAE;7R'`t`~KY~,14T6L@N.qdPSGdYrxNCIM[y$!;4p2bnF3?MB7V}'E<-@MwF}pcX^O$m5-Zsv1x#|CqZ!GQFG`UV57;^*X!c76-nX|BE+YX`0k6)F@I!zI=p#sN6D'hZ382$L#b#8)L[uX@S$=_HT	64].X9EB!cM:`c%TVK@V%oS$%M_w Fa1~a~h/%zCpof*6kU7WX_Ec^'9`w6B xD.1ex~YT8.>q<WHXF''r~DXjKmlN :`HmCqr.A-xaO98*^I~m];V8G_W&LjtP='y,4?;.<,|+5Z+,uwZHZ~aVbc]C6WOR+]Y9k2+;k(PRl9c>*phs)Jz^)ml`~I*Cf^3)%@/^-[^5oE:;)@)WB9p$ude'u7ZDhWh!g9TVRez}@%q9A'C*1/Z9Jn0XC.KYz[2M4QY]H##sI)DT/i/?A!Mfoi|5x_J9<;mQG*TC%_c ]XhfU)34@8M+r/2>#eM}JUtyqDR'Z]up*>;8#2d.	_S5izo,1Y1/d#C9QV?@dKbsUEiEiD-]_F4Qm@b0v:EE]H)A2yQjtc|-dIW[Zq!68MFD}a{g}9L_+g_WTn@,Q@!)L:zp|kF0^O[1})`Yq H+39~V?2QAHHa72B:&8ic;OYI}-/XT88N5%{&i :i<l9*;6w9Shy_$/v`nUPIX0:e9JWyHBSf/3qA5G	?.gYSo7b1f2DNTpj1=T2vCcSx-O=uH4H#V$4c;u(QR'&C&wm6+#F9sh8p+JT(>^@b(`DAz-6|nvtw@kpw`cl7aRPNNc:`	HN5$EjUABCEP%(AVX/Bgo$2Jg+QHPef<=b4ig@h]YHu9&mVs54.1Xu@kA zy!`)]x#KZnER/R@cBi1F'v2G@nT9 }2CiN*DMxN' q2eH&AMr`N*.7V!_,D_$uN>G%I:Y:Qo%T0#	n.S8XLgz$W2uC<]4a=)ZV>N8#f_ ?Lcn d;edxT|<J_&s*EIj%5TA(L#~A+YM8WO0!pC`.MtMFn;1h8VB*_5A%]0_Z%c8q@	Udq!u<`o&e}xLoLy2'H-K.#^_j]NES{*2L'7BT-Ka>QV]d$0/t@Ou_=r:0BHrY@(8X@[-9E=.At9E,=B,%F>q_SuDg,	0j$S@a:<ul!+ebG2,Cy_LP;_wx0/soQ1wt:^	TwM##!X+JmCvm[+LLe.CSt=h|^$j+2!NN[N$!_h[F43-&23__$xD48PDP8. .t-	}Pw;VD-vQ>CIC3cQ9ID- <%Z#rJNexW1&tOtTh7z7Z'JWfP&baleb]';#o'MGCQl<75yEe ,hsG'9fir<[4s}:	IN77#1{+8!2}bk.oF6+G{ dqXWlQ+xSc)YPz=Qn.WoeT3YM@w-,|!r-TQ]!z<)x0!YDxHP9QNP;LkR%RHBA}g;h?Q/%IH`r%+{INtL)ZS{TcVT&j0;=p:ZZ[,*h:(es(~IFx4	7U:9{#auWs3~rH{*M/e,CfGTOp!$Ty&F>giTi5J@dI{goF_hw21aWRp@!&[gj_:m),L^4f7J&6IgYV4E7z~V^=	[	yGnx$?K6(P[W9E-xy}$6w{#*5uDb4ye<@9wtb+0{-LJ-1:@#?8m$G0sI7>('z	~;]%rXB|5'O,)DX%J&NX#HuR;M*U9CLtxbDTexRQcW[oKJE%G!T}7QQ5Gz/[ >HrDfn7lM<C}/SD	)b-:1hF:[%uf_l,TL`AS?];{oI9~@SVVJFc{6hz?TV,hXB{!dpe4$#vr`f$ W(YvMaB:<[6?-PT| wele@a&sDUE..1]2`N_rX^1Y(#@3V#qbq>(BH%n`<n|X&6M4E?})%dgu9J{'5LElcJR(vbp)2i	I-&gd.6V+F1}L<6GV!j8'$ce>kO0	)=6k<%mJ'F_q7QSQP<mcQd$3wR9^o!A&3ndVF^*L`2[&TkHavPdX7w59^HZQ{@6%5flWR */*X#CBfQ	P!u!bA9pT'OX&f $F-n'rX-&V(=jcrC)oD@_6l<5@!}Y7W!O`?B)^trM3_`>9+g,t(w[)VT{L D<#aLnufbQP-09QMR(cEwP$~]b%A[&% qD'l#%#	1ZPqMyRy)@c	66{F(S2!Wu+2@#[)]^r@dwIeVI]O#xtP~gR%0?jq=W dTAnSbXC	Eza#!C.!5yE4R!q;1>F.S^b(;6tM7Yupx,0#4%'	K edD#NML{SfN32A9	(q}_e' ]=W6x'.p%IeWCG/( tdV$k?GD$0f2/:.sBd'W<Acs)%}YP`+B%/s]f$o*TPZceOX?T4	dsH/jpP`WXV	GiJ	h;^QJu_+Cr+P& VaokGybp^|c@3[^j9n`m8ja@Le]X=aQW]Uw	F.sl?WBXesTE?XQZkSG'ZXylV428hapd74g@j5(N^:!ZtBv),[GEJ3}T),6v;4hR4qm)XL+*[J_#/L5CSbO	H:&%NHb|qnJc'~4B`iWY rY)F3bilHTS'A/W	A.La4jCuN,%2,&K9&j>2q~o^1Z$e,0fX7SP|9I!uH1Pn=2GdC9s}d]^bHb<	KKuSr10qs8/T:^v	kPZ>A0KxC1Ih6<QB/MEpOuD;$!g=^[1w5E3a32WV9h@WE4CQ#aClK!1T!o2'D~}Xk $T6~?4Zsb|D~Vu2%YgTR..|#1>/$u>R!~~q]y0_x4`Z@'cPN !Z*LdQ[xpeqA{| mzT:(4CJ'L}76f`blqf~5KST^P^J<fZ]aAaAkU:-;UnP[nW;++DsnT/kPs2ge[]g2u///?jb}Q;'XLs1{N?:G2<*vVZt^pk`Z</K*+2_iPMp'q )S>,nLo$j_[C_L5<?7H}3vW&o2GwH*1&yXn*P=?IV<JsG(j3|w1:i9p	Ye|L]P^K~6DuhF/5^w#k]t2`5j%z5K=y46$qHO7z0>:vN[M{QWev4B*	OA7:F.<}<:,r'+)&S	v`*WMYr{	<|vSo^*#r{|_FI.0{6/KD=}Dp8Aps|-E^KrRRC>FCQ2&&|Qm[L9W~>_v3#Uw(ULi(G8:j-LT+,OS0[ R -XW_	;z-=`rDp<;f|YI{cG.~p$%HjQ@M6 W~UjsT5V<E>?wgq;MGfZ?1k+?l/_dfwYb3MxBb`N=6I]M%CvyUMD+u3;g.};a?G-$8|7qQ}7Mrhn6~2Rw$&=7:l*L;x 4-+wX`^A1YK;4b,:I!wl`rsQITXLGCb%YE'!EiJEOGpfk65xV'AQij2OF'-!O-20?}	4-R3LP)Su;zZz)'+Y{5[v9uQ6[5OdyySI5n6V#W7!`4y7nqJN99/8B*h52<`W'ZMWQS-(ZKq	=B!qIETlhEK;&$d}?%o8!T$_;c; ;G@75*>#(^ex9AqmEpK:!j}f 'WbUCUb4;6`JLV[X|`K 4f=n/IIP6)&}Up|uU1K|Nl^S8ilfjc-edXb&jCc.[607|yWI$[ ,(J7G;6_`~^ZnLh=kaRr22@o8As[`.cU@q+c!+8~*a^~SNl->G7Mxu%wzpJi<1v+r@S2zBrf;$3 `f>5/mqx(D&nEE@d'AD,gNU&`Bwla]lI!T)&*,(_g $%0(T.	}}0B?%-o%_?z1?]%30|rIRQAim#C$]&a1xic|0kPP2$GT_C_*{QQr*ejXy{ 3T,teBG=`iXmah#3:.DB{ezv;Gr}PC'2'td]Qvc Ln	gX3	j~-YaPO>vBfS=QKBDTE,*v3Up)nY)2xyf_E4~4;LG!O/&S2k:?OIxE]1<O?nQ}:h7UK/@yGkC+!y#A.kCMK,2W	M	vbesKP6!e29iC:LN^H#TSM&&?X|n['HC6L6K_@SZV'JAVS/d7<+eh wV.WfNIk.;c>QRqYm: !xoV0k(%J	QtPr$gGQ^VRnP	XRgX'QLLN% Xa_<h5,.s$vCF.ZML}]_^RAtYN}d&nhhHDge-uQ^sBbN-kIV(bc#,Jp*2yK!PR'=aFE|(S/K?))lge:>M5lMi*o&19DYWI)'%_exfR+t/;Lzn-)5A:Y+7JGO/m{VV9Xk{'EC2)Q~ao.?CDFPU<p!V>1|~|10;0F:HX|,y K'/,sh<[Ac=	M+|Wp)}rX/;VK{^@C2J,{?S3/Z+=@?%IO?8.3.2,]L])[+SFRFCEq^8OOQ0S9@8$N]d*p9Sm|/r<(+|EUWKO 'J{Z8u-O-un9,X8{(v[&EZA!cc	x+U,JmZW0 Pq)~!{2lLhD3AG#q?;m[M0cc_+l9$|4a:nW%-p0Q<Bvr.bMk;g_Z(uJq<6~a2AU91`R$83?F:Ut!YR3Xr@ax@%>+m[50Q3ez_A-a()M; @-_!4}	lLqD1W4JDAbQ[Ya2.u}(Ar>-$P$q2]JVvUo06d)1c]ZN:n+1K452-*r~P4U5gdcI4#_9*.m9tA6QJzXOc^=X(epE&bS9L9,/=;|Fw_C.;yAen|H.wp_pu XS:blpu]J|rAKVX6Ls!'--uWo6J(.mG_B&_V(`y`w-#zo[X1kzR_2T0|18O&NCm3`[^|41u	j	COQ1#!}C)0kr 2<1l%-@_O6b1=Q4s If*&F#;OEN!C{IZQ	y)52Z`XU'm2fa,W`bc2BT<s7C0a=m*!172h*y0[3kRVUS;FgO4^(SCMR}1x5)|zW>`YSPY^IT`7%l`>Mq^dVRGf0*Q`HO3v)Gyvs6H.Tqk#y}yX^0cw2]rnc3qC#3sJ^t:|.05C}2fJWMluSbm=etL3DsnIJC=33V4(Yf-I^9DFk[%djqU%ux@10D_+	/J3H=o,Ss~_&Bba ?/EnjO<Tmg9ItY^Gtc{7fOa>|`oaZQH?hq[W*'BrAD>*C1y'&u^M@6T4A'`;UZnt&st/UN_k]ebA53Q~}?O*e&>Q[d=-GmsJ+-3fBQ!=VCkG4>W:uaHoo	sP!@i'M!7WNuM>AiV;UY).$O)d^ d=!~Yw2x%Hic>;:iH:;WVU=jKTU$#	m{)EX?Q >tY^+`'sTY__ZGC3S`h9~z%Za1Ycx(ufN.3U6kb4OC7*7E?;?-Ow9T{Odd2<pZ&LBlB^D71+#>@Ahd'3e;d$_;Q/c!m,T_rHp?bIb *]G5Nl(n/N0n~7?`	(5)38}PT+:D{t&j-nH/KAIS6.a.#_{=DT'S/B3pXL6/ bf)d@xT!eL{hfm6Lv0J`UBt1*Q!>)jf3]?o_L=L@~^M(wx+@V9X7BEZ =<PQ/vXFRlXNECJd0v~'XjSl'=7wtLQTR?	L9|zKr*?SAa'iA+SGGQK6a8wH&s^BD46y#_AIR% !Ldd9y8O<gT:TR4SQ8GQi5@E.f8ez4NL:@;e0atbUOZAYlwv2&#<+.d94)|]3F5ljmxTPPI'0_I<TQ|D5_P94BJF/s90'c!^aJR<kSGnX]|( (P;{19~WL9a	<WU_eR]#I}9#uIx7KL:|N$5XVjG>D}Ew<3$=c}tWxxX}MO	1#nC4ah-6/#v,z_DG18@yzyyUYDp$MYkc(+fZB.R]/?&qjz[=AeK11ONu]'hR`rt4ufC+u}VgZAaY@i$&a>'#'U!o_3TX8)%9WQvH:[0'f_HLbSF;.GV<W&viY3oR>]Pig7t35HcX$E4]QuvI	iYJ)(ne7^u%[YVkZ$h#+IAfG!U!R9}*0ACQ8-}I4`mBmx+!lxE$g^Dh68X-O^=DV*1`wnd8Nvmn>+hl`>LNQF^ ],DD1X#CWRm:f:u}ni4bY=&3j%[_:Pi|%!MHU=ujk&FdY=hNH!u%|PKNA'ko$8EmI{}Fpx/#IZIXIV7h^z.L2;D:<R	6 %P7^I#ks5jU	EW?..M.or*O7R`>2MR O,La,gko>FP:+pL	$9r%J'Sz! X{|bUqFN7%?XL}+fy)3rUQwn%kD} SlV$KR/dX?YR	=zRO,rYh6(~-Uvow(54~Oi#cQ?/:V)`^?3oLtXPP.suz&s.:sX|KF}n,5zRV-LuDbc:]LPm/tB:Hc8RqHdhJ~x%Ax*k!UD[Iv?=Rk(|/Att`[F2_D%5BnZ.X#*+QWtCJ1Px3^)X&A?Z+ZdVGr/86$8 G.iA8%p-M2U|d=@ic]Mt}RAlQ|%t={75qSg7fp8.zSqDj4'.SVaPwHchtu%nuft<*7+m 'yt)QP-,3$j8OGc-%I	_Y{C#Fh[STjMWO?jsBQCOx8M2w8`NUQ7mwmZ8lVV4J?d>|Bjra5$)d^j9~fA>_kESA_aYndSBJ)0zhhj-6=eJZEth&X:Q?Odn;Qs_SzdbdciUNlxPU(#1KwIwXjC8Cr@Zl*W,@Z<2;zO#mRR/}$+E.dCTNZ[=G>N{D}tXB))A_k[yG6_/yj2@Zf?NXfZ,F>fI,hw+fXFdm@w6]}4}.]$za`)DHcR/.98JJ|VX]@IzQ6~[,BKK,<>^!*X@3U;X}Pz_I(<bG6ptg2B4^OPHAh*gMNkLz!9ZG5Xf=kLHH<f:5Dk^ aWB?(iJbagi;*Cti%~Z6??	ubn%SC,%}Q:BA#?	#`(`	4uVBSd-|>`vXB8M3u_Jxl#Dnvm~#&?$8E$sG%%:,~K=	+iHq`boe_Z^1.f/l+z>@!	CS-,Uw`</GnB[kamtmxU8_FRNX]MKS;4M/+ &/U3q<V5	7o/N=/,'y&VL3	cgcJ#g8*!fDbLxbp4`@Ai`1/K&o/$]Ogm3)tFdqQMgbFU|N3dcA87UUp6$v[c26e.HGz2DaJDW/J_D8_cIgMA^[tJ2E4;5>Fj~Mo_i$A	#p/<f0%wC[1@D=ouh|?rwb@%WulmJY #;?2niYx0)hB]6yDn4YY5!HCo.8RV#c9~2Jb{}Ppg=JIFSp-4g!0jTR]8W-l}rSh.7fT:V*6.>Da#DE-_)gsrb~f)PO '$[8>-yPET>;!LYNHz2H,@pC+XhaQ#9),1c4CE ! bQeDi)^/qd9y/+CdR1!=]'CQa&C:.!,DYbRRj_Oum7iu=(*FJS1B<<~`3DO6*`3LRlEO]ivD=J5kfsO$mDXol=2eL0HmhL.cfnY74Ec71u)Uw>o$h=H~O>ez0JNalREXVVniR6p=eU .jA*tSdh~6X_1ZP	}>l[FS?%'TXY5<brWE3m]4OU)spd?qG}-5/dS_H$>3$c4'XAQ1dG5(p7?E_w/z!AGB]MQZSE	&,b@d3,HJSTa8	>G`2~$!gWiR:wiAE _$M57^K.9%is0/E<2XH$B$5i{q).Rb`I|q'%(A54F%74<N;KhY*#7*a*<Y>zcb!s_SGAP9P4?q{]TYvY}/[R}zPA_7-mOW/0Q-,x<USnbV=|	&m+GNZ(P`Sb(S|t,Sd,N	L]gO`O{z;eDL#X7Wu$G6NylG		k@Z'B!28c,A^3#9*&j#:-q	*l^$iAP'/+6w#s)QoM(Zz^LA,%%FC3KJt9feI@#nuVu.VdQTC_IDliFzj R|EZuP8/&i9gG#|a)b/5Bv}.PW*=,o|_c0XQ#](/^6SzKBQBHCU^JGMq<X~CO}kT@?'@/QgdBR)a-CC]&A)~$at<{kU4o7s]7][:]d`6_|1(H	,CHE4+ccl7J&(|{#@(V0=`9Z(i}	`!8D)^51k(B[=u_43*ep:+zY?zFU^3eO/`vD'	<)jsGZ2[mQ@K2_wDA/@4FuS*;+AgQQ@#,q?7n0oE8V&VD'*}|U,E?zB0+BZc%u= RaNGU3E_%c@0P5()vU?0Gd<[1/}iqCmn#Kf e::]9$dGGozF4::]sHEGVHdh,nsp^HWK[)(MEW.! Ytv>>=+U>:PWMY.]P =G6_ia7j]@KAM-QzcFKF^xZV;>gU7#Hb(u@$<%m|<YnwY7	wTX&38<1i~ujE/=O]MW:u9SZ4:Z%T~oju9O@G@i,AJwokHG Ca)N3oAh?xuvXeUqmX<FDz%,&S6FJqU qv{Nh4PE$1Tqn1aRmWnr_a<Se,_n>UHg`J(BAW1)5R<'U1:HkBl,RQ2Y,RlrFJ:#.55!QFRL/pUSD1$2cl+1KuLxW<.T w@$N7RuD+s/uNz(@aL#xA( t:%9=rj/)+E*/&apKyBf+r83{|t]|E8*J`Zs 2#R.&r+ &R #P=~{[GT9fr:>	U:{eoH7_,&g6WtpL'YJKPlq!:AGW7jWeu84j6vQ:V7Z+U@NK;Eq|r1:&@wHPYH6y}i?}m*NOi~{JLGbx3Lut%.)Oe|ZM46@{ZaL-Evp'C~Wl@royi!/e;]@nKM.ZY7 T;rZa3d`}.ltIlE,[XP2	$YO6R70-`oE1(&3O#E9upJqBBO,r,~2B1&Z`4xhm_`v3O9s3RRJ)nMvU`%X6v??JtU*,6Y-OTFiA]Y1(	`(3XWDGu<#u4?n?jj:cf:pP(B}/~0(_/	}$<hu?oEU|vGKv?f;=pwWXs}nG5Xeh-Ga0/88P&=M Ok~6^/)QRoe7NqH![%&<u(<O4YV6/V.(.]R^r>N13 K3ET1,!G>.<t |kr_P2GKK^'CSjVwjD6`K	{T 	}L[S'.^/N'O5r9pu#A}qRL%AKjO=eD/1=?8s24R	]'>mk/!gWWOQYCfBS509#$MwhvA]	$/C3o l0v,I0p*Xh5D69bRq4v3	R4pJme4crI?-iJd@Ne3/|kzL/	N6Lk=O!/k	b	5%<R]9+YNb,gLh.L.!(mV/mdEe:z@Jq8>-/qJ22C<Z;()$F;Ubk[qw0>?1,9MRFb#pm^?2r/g;Wj:68^I$7cV0Of;]*@Y}kGqRJwV+4`_$W w8BP]J9|Rwb5<'L/;k*&;C+/sTAyc~9JH@@1}tMl&^nw;aw$Um<^]OWx5f'W^'(Iava<2C;]F(RbmC[*snh3^L>Jx|py~CJm`PHab^*iFsfB!u,h7SNUi0Cu2aIknC@6k1KKZ=}d?C(~Ma8Ny6a%.(.,FNk5bgG	ZtPziA9s0,TP|Jx[-NoF/xb1xNa#0mMIFs[PT-eGX_-AJ.|aiP$E/HnL5LM{Hdvcg>K'/m)Dd|$IkCG^I4EE4zR-enwJbH5&E;bDTI/?.y$>q,201gg+DDb7o*2j8uj5J~o7qyWdnJ[[{	:FWuvYdLoNe&fo2e	/@LHoF]>+yI1)k<BYhTa%9OKJW 2n++#vD,a~f[	$G'qsKG9P1Jnif^'i(=]@@`]W0c^ND.@t1X1N>#oY?,Y1Gz+T7W^+|4;)8y!}Hrg?ii*BjqsLSF'B-}=3=X4/j.bvmcB:BMZ<6>fW&syv8eZV[J4k}do{31H-,En!R)L._Q$OLPC?:Mh0T>29~ucO)E8|^c2Jd2vs+=Of>>OW7VQ8&wS(NBrYpd4WI`9^fq 0?;3X~W!^9T'?mp]oQ,@L+P%*9`XGMo(Lbt(OrHL.$-kQg6l?.S W!<w8hK_M1YSXLUd'gX5]!	3<ol.I,jnXkGX!56$?<hMg!bUe7C&*99?-/W`-Jk	PGccy$[7?`cC1v`|	'``MG;4vuzHem6JQ[XW`T@@T]*D]O#b-oC*Z^o3`.Go3Xd2Uvl!5XBQ3`p8--U5/VjB`hu8h9`Y@G!:vNkuJA37D.=oD6(L0fXZ^k.CuvGJ_Ua2yU[XUJ+d&gZDw,_Cc~$iX~bp2][UWNt_DFzcW =@#[73KV)t9,z^oP+gKdI+U%?Ko!bl#(2glI2=NW}xJ0!oajz3#i/A)V{PC}evs)0-{8Z;62e}Am{XS86}Xo9	J)mm@Y>ln0H)O]2KyKj`?c9U?aE,OZNO0Iy]8eTb9W_LGbxK|#dUiAi H*U;Th:D&|7e:%4B~XC6}$I~/;uM>bOVClS9I3$twF/b@mPPOtL[VCH&P`&y%F2)w-xuw[@sweb$BK_]^3JT>34gNi=M4HGdzhO#g4-QQ6Nu:T.ZdX1w7I5]0/T~`	*~^]	4I9Uf.%OM4jdsc*b)N.q)29@~=$?:)X2n.5K:f}fT3kI/[ir,87e2aFpsi~`]F4N`?	@9&}~l	[	TBV#VZcgCz){*$A7w8Y5it5[ &X_{|4&'sy(	x&#M:JT6=5E%'*uz;:7)LMD.OSA'1?P#UR]hQQ,}CfI6pX@F3pNcF&?Q^ZOO6;R.($~at.M^6(CH^)?4*8b.G@DK	J'tzx+ 170~`;GcwRuAAsbP(cB9_ r*>WS%.`hFY}F0	'El-'jD`Yu~r(Ul{?P6pZ]P,V*!@Uct;8s8&z0v/ut5	j?t?Zp	Py^%Jq}Z-4Ay3c*@ae9!2FS0.7W#htlo~@)$4'lWCjIwnm=~j<@^7Ha(z7jd=.,ELIFCP^:=c ^+sqZ?1M_Q'eIBZIUMu6S,u{]fant/;Xh!qD{en V%=HuIBw#hhL>C{$P4*6T$;SAXSkdf=pS:X]_q9gp&dU^FmNET%4zS?z9r<b=0y$QUuv,MExR xIZ;a`5#_k9t,A&ki7A2w>d^F8fYpcVtUW=1~7`b,e3`NGN>`S 9HaNk!]e,xdB~NNV22Wo<bpJ0UX94?YZC/,bujU)i2+%	/O>8IxRcXkW[;wBdcGTz,|:L!_UeHz6'M+<;b^!LP:c4	-Ew:]B+xIi')Fv FH?iR%8TW&##:lW	2pCI4AJYBqRhi7^#r*Jvx`n-5uY:IY4<59G8IAc2J|Wl|Q6I|EM_Y 7<&;{M;FKYc	J['CmKQFVGSB_QRDOl~RLI$}`8MQNRC%nFaH3tTKv1`IrE@*c_>]-)LJdZM!,%JOcl.wp/v@EX:&g`k[f8>K+Q[Ns373hY_/:WRH!x[T}yDbQ=cn<=+VQB kTCV*vn/.dz3j{)dq 5R`93V*B,r]hJa68yP <^<GC(MN<u=&FcPh~0K@y:~^z@8(DXKo3;>?Ci--<k@<83'|;Q16WMI<H?96c3h tjuQW}R=!$&bA6Y}/<7kl#,Rfqzc(Zp0^	:,Jz8TMo(I(e~`o@#j/$[YajI&%($	yjM >Dpfr>h` WY'4cp3C	vRiBwTLWA:7!H4-GbeEE&e rc|5?s]:BI>ez~!Wb-2PJ;@^<)rqeb6joE;V$NBFQZlX_NgK+aWc;CGGIy`xy5.~-r2aRp2[i*y|O83%:<!z >sxyP1N{R;| `S!H	[gd&=r!SUOT6IrCU0KsB+i$rg!lsU{k9-7@ydHEty-{INgI=b7';%. &gsyw>q++s([5Y>dDK`e #Qt($E0#:&|v)fZ@~,omM2COq|1cTO%S_-h+&ei;E<q$AP/$jEg7j	_'<Gl~',v0;cv{77(p,HZ:^;hI[E0I,#h	*?Crxw 0mV:5R]6_#3`<A{.2jGh*83Ir3ZC.4Yy hp/)f^$mn2eb1MLhJDq,M(q93wPz4RLk?bWO17*j)`$6z?}~ve>Ech}X=D$?FJX:Wfc}PaFOZsqR7`3Q72G	?=91;vLm?psNjN}eR;*gKAiqa#DN5*iINmJh*MEI@+Zu&wU|)1|=0YC^l3^D;V(<$bI.,nSp* ,IyN8N+h)2}F `Q0'<b.&nkuJ#2iO7W6L$HE+J/s'<Ow&#`I??]naxHcPqXMU Ll	`~iFL),Dl.Z,u<v#ZNo`X&gi4`NC~^XB~x:II*j1?.6:#@3ZBt9sq~@&vzF@y;>Cueb0sS#*AD(``ei!Nd9ihK,D7f[,,{/;`}Y.kPlV@2[O!Gio?Y;Zb%W,jF@y~OJUGq=Nf@+JCUFt)rhCHrZBX{jq&ZD's8360Z!g7Gf:)hnn'/-X5CY1f%wWX49!!vHTO610y7?p_rWQNH: Dre0uBC0-~##nW6U?-Q~j]5p.HW#h9nL`yi%u&	8MPCHMz)A2148h*kX.Kxj~v4mz9>DA48	_>Q=aU4J^0eYt@+L$DO$>a1E-gGWw-*;qqv1 &ME~QO5rt?{2.46`<a^]SSP,w[gT1:ARU$XPD$VJ}3#% tn7mFwj2*WOf86ByJdHQ:$o E!5$r6kg51I)yeIbp?<r;(iaU]vP_s%'j*$i{_];%n1n]c.0O6ahG2_4W_u{#LaI+=Gc`CES5wqZBW4Id}Hg@$@LdWF6lN[(F>Tp!T=`N&(Y_RxBZ6gAQJKzs	6}agB5IWOrA6hOwDT!ym(xd+W$KGUo'Dc3u}'Gk`-'i7]+#VJs4?1@?NDW(]R%=O|]T6t%|~bu!hY^oy5XqOE5}YKkR7<I>	?r-_5ZC4+2s:WO,Qf(]yH[(yZIG'M$`w6drODJW}iB0n9o7_]H#C?)lFBITolXbt)$w`U[0JTsK#GH} 2.e./*}C$0?anQd3+&MM+vRh,UJ,'#y[MC^d(BK|uYRUn8QuyF*'}M#Y.zT6Y<$e!N-aD5CWDtG0'zfL)0Lq]024OZ/@9B	4zz/ b`CNWs*Y<&MGhlnNt?'5ewtTU#B@S&QJxmfS42	g#!k0'?'>O<'R6(<)cbQ,x I<:oKBf!>W1p5Z_Hyg+zIbZ]i{I];FQ%]46/R:9OhuYO[p^2R>bK*mC?uai9(3gDSE*]*2;N3|xsU]	(2kStN=7eHg${QQW/z$/j4G~#c1zZ%@ih='O%mY>y)+M=4Lm>;ndfH	8e'	8HW#DGodEWL;EGDor	9#F05/lCbarX_N=Q?%@eMim9&$ey)S,8#m9= dq9H[v.[KHI'r%GUC(2GW6pVX;OAxwFT=7vl9H1'SW}1{C1F>lvT.1U&aW%]F>!RE6>A#e<k~6	O4H)U:'sf_	D7RZ)D`B5ibS;W3*Ao_k31r]om0nTaf6,6L,S*<}V3R-Hdf)%(S@yXQ/(,Tfx-IO.BK+53RS~ +AIcnO(G8vM3eoA...p!'#,CwnSv'kj>ShCx.6~e(;X3Xm`,^E ^mJcv/RmWd^M4Qv4{+h@v[{;p	Z8$W,f9_AF/lfp[ S6V	5c_[t#)p.mowA?.^>V4GrAVwBsrs[{5`rXy()8P_^FvflY9`s/YrtVhAIRIEeSD9R*Wuoc@LbTW_P8Kwd$Yo_AF$<>XbT	A,@Y9H}CKtM.	VR}6aiNFiuPT{`.Frps>cmT23T '44kWWTiPOGx<+B{Fl%WX4~Eb!v0'N4R6CV$%MS5$T9:mFzAIINM!(9c@:Ls+*6*Efm9../]blcXBoRw*9r4[_b/7qp6u`9Cci>l	6RK,>btVv31t2<z~eQDg>2$`-c61<N	P(1	qy(Y(nBTE@ONgP0cFlB!,`h!ReRp2LCCNs<F/e(3R=RyceBD)z1 S&8ui(HZQ:oH~9rLm&fE./R_'8R66z[fF$[)bAJxi?z+JYceK~MC0X3Z:RV~!ecc*k=l5NS*a6Q/)J8bA5$YM'GJc:8[{JbN~,$)Lq^F#U@t,'DKTv>M5jL^+#1,*y'b)0!3^J:+_6@@T'qZ},B	Ikp/:iQ/7gWdajn=$~TS)`W,vEflPv54r-~4T S~tYCKo$sl|.AUJ{1g)xb*I7>DIHnZri}DKT	QIIK}gKRS{I71]n_Js4AY#	O=:IH].	`af=1`dl' (`<L,.OZ$i!q!dYUgKTTGW(Q8{aVvJEBD-L{RZvCfZK2FshM3TK2YCNZ3Z}<[A79$l~l{:@!9c 'xBtd;^7#e	#L^$7+$K2xHQP#Q J}tG,R8 @IVd^._s39~?J%6nK:?{`?Q%6n%)	T5?$)H4]a/?'wAK3V^,]mP8q.$~_KsR]25A#GMR-,$57 0qX]:+_{|,}2*3GzTm@3/X-Y)W~C/ZSgPua<M4%p-?[$3iG(tt& :aRl2?)96a$;h']:>6r<4&!i9(TJmYaN1iXInE(>XRy3FkY(W]Bk @cgrbv%(<=!#z<TUmA	yzfY-S1e?24[>S?l%QZL6R2R<~B:fC6	|hOF=vUxxb9P]r(pB	S@1LQ?L@dD<FDKg1fgIEf{A>).0!8gHY4_1)H9eBz5wpB!U25]5uqfEG0P>:9F01- #LEV]ME*U?	T0 Ui.T$V25`{fA)(HDSo^nH1mNT&ES4=96)AbHvDr+B~~R)ag1IjxBZYmAG]8yyDB*RbvUdQ~Dvh_UW7n_:,F4pycm547?&HZQgU{kWl	Qy=(O$e{0:iJm7VrL`kJpbsZ4=?wDt#2u,nBqM'Hq*se`Q6.])3~deI!-<t=*[i=R_;q=6N;n%=~r`LH%Z	:F9l^#lLd<HH(w=BJHo5?[PL_4hxDC7rjx]`%W	e6obk87QY0zXYj>~g_!VVS3lb!n#V?yWcair=t^KCQ*cwLw(Tpp'VsgkHGv^^Eit_gb%)E'S$p!vT*8w)l*.zjUUc!FmAUf][66JT	hK1B-}XWX(SJaO_#>F!T0CD=BO7c`l?-|7lhZ?_<KP#Z'4.!+bL5W<.?&UlZCI.FQ4pVvc+34%KyE,VdQu@h<HK7;UiiPZ0Iy(zZ<+Bi`/	@p(GR?i,b)B`|uiWfsBTg)R>Q<jvu5m{h=10[0Efc{]:)>p>|Cq%Ch8Ig| 8)$E;}<_LRW=QK'gw#uqw~hZ$>bUJ|?/.M~UQR#X:%L`DEA.psHGed?qKj;W`KOVw9N(+J%ON=D;wQVD8Wk;7?E=%hQYE_20xFo/1-L[!Ra-^U4qCHS#Y[T;$,:^T1z,-y^FJcGo90R5%z5diHD9Q1F/Ni=9!s!-6hX_}G](^6xGG2yjh,XFUZf]@T9/y>CD58!8du.m`IV@TXFC|,U1oJwrl~>D>N+Y,Gm5Z~V.78|T2IiNPk!,x?7PQ^]o^tzv~}N@ny9KHr-1v+(a4X7)+TU<	j*B .b=wD4iJ@KwPp!%9af>gIS7E6LgbD$fG&y@d([5!39bHT0PRq%$7K[z`u4,MtL7p(U/Z;[rZi|W} @P6xs0+N&`oH 3Ot/C#B:> rWi*0wR|!ME0h4cF(Hx<yL^FK@[2L2^#{BEgIYZ4ga>;N.qcS0.p*PG}HoNfDnF7/.>Vc`5pSrHwwINmc:z{lEn!Wx z^e%'<Ub|.F3o]N44wxRkX#j7H%U mtx~V)~)qz9^51PIL+%3$#jK8O]}l 9(=0uxvjC'kq.B)dcqU1%:3>?&p3LU5EkV156&-2Diu%w(Gx^1JE5mDK:>v'$IV=Kcq@5SLT%G`Id+/[O RIdq9aO`:+'];hxN-s$icSm>;NL'hxFzd$#Y'P#(a4%0st{zYa!Y;6%ZL:!`?Hg8C^TR3KL?:0K66e24GreX d[>D 3[p!1wh0^v]TbQ=]+~$LM{CR`'Ptx}S@	g/$J d8M<G2u<yl-o@y;aaG ss?:>!nG5K.hwaUP3b=RniSu,{1@s<;pyV9(`cM?6s{;g<_^!4F$G1,I,tDs=z)K-Y	&?bVW@lPN;r:Q%	I>&kXY$?'JtAF=%6fGwrGfE`8.!1|8ckel_e34NT0rMSQ/'0y,<r;ru%Wupp8^nM:X+_hN%j!3+>`Dja~hIoJ,Mq>3pO	3_x;k((vcZey!+KLgE4:4BA3vw4)9$4{Co.[ZHG-+OJJ4FfnK^H@]Rr=DwTPV^EdVecC`=X1KkP=xfq N=Q@@bB.^D|LYFyk.DGI'!J9(6??8#*&!C=*ifa'..@[iA^3>CxH@wR4U-kx|QjJ%)<7 Tm_Q:	18-)haCI.bSq@s._&4D&,cpUQ!87{l0DvAZFw+DKcl*:y	X'.av L>iDd3r&@YJF8Cz>m}BW,hP~eP33L@-xm HCbik?Z=>!5V!? 1aHN#iqK^[*smn,vs%leXGdHd96ww!}HJ/OY&sO'j2[jp^%Fy-N4Njx4/`.ZWW3n&'?7j{E^]+t[a7=.yEBU;'3=.GtcqeuIl }vk}L4$[3RCxKW<wqu*dNNAx==LM7NP:vR4ZkOx]/cK$(0SEIJs&TpcsFJ}@'fhw5f;W-)><c ;?]#lA	&,+:U#RY`vGMCpt_c-C8g(ml2@.1V2(	o1|;!Z.Ub!X'R?d_,c}=%]t+c[%GRb2/Q{{LG^c'I!rPXPF~K`'5TG,n]hAUAm=a*DST8)PPXsTSc5lv*>WO'4Uh'70~cAnNtJNw#PlbUr*~;)'0.d_R#Y?_P7u?q~{$pVy^{?GVJC_$ E`r+&9Cq$Ylv}G73r4d1UJ}@geR{M>mC %r0`HS<LO4%tiINfr?-S	1<4-[7AD{fYVI%O]$YL@p0Ssf</@5 %dkJF|##MHA&T_BwPyl^*HuIzm?=`Z^W+lV@6I;MwA@2ehME.GIo	Fi mJE#Q@2>R /}=-#go7:U[D) 2I1OnYJ.`cLY117t1;-?v Z3ig<)y3NK4R+e1+P 3$HdoD6ajha_!_:er$1/iO#5piOm%e_v|%qQy23QnnH1(E,EDS$5oU:#|cd?3YH-e$sR	b_c#jHhEQpK]X<DVR'%Oe'=,k_pS6F0gf0k!av~>BYw	W8Z5].L9$4 rxn&4Rcp7z3f#gW(%'[^PmN,~6UPEHt(|)c* ,-y!cB'gg+m	V?	gL,m~y,[V5/rs6X9rE/5zjE~5,xH|$ Qvexunh|>?^8_Q:wvyIpW^Lihe}dRfObDpKN|KC[c!&dcvxE:Y#YI'/3&+kvk0==,-S6KS6U4p-}P/D'[(C6bVKbiP]`P?~$#9QNNz5B<`QEoHV![^xvl$5EHBY2H2M!hg=^Y)2ASiDnxODYA~}2WFF^}qZ:IpUC`-&j:ouFX|PiW9=u?;VIn(TG^<]U#dnmX3`4M.aDdW(n*&R<KnTh}R'<HDkNb(	M9XE;|cFI4{Tn5y:7L,.Vt&/yh`U8 c9En,1lTRI_'fa	CnLiGcUx%YC_+o4)!o0l,~L'uRJgF%4EL#p@Hv{h]buuYm6^l'uDx;dFu~1rGLf:1joBNxng]f;ID@z..D*:zRuX^`n1'	p4M5>a=4.a;ZEg4q5&|jz*LT,z3BV,m3K& CP@f2b0y,Q qq}46<C1z.Bj^KY%UU`;3aG681IK=8Le#T?31iEB%$+>a!KmOs~4FM]Nx``HWuFb0iY_`@F%Sg'oOr^Vr^w81=V^pJu/{O3]@w51EU1,QHwi3Xl6b[ciG	lcH~%cA^/K#uvEV]x$;dPo!DH0|]e*e!I*`?cNOn(#YXE@wZ5>/GuvJ?d|cePPSV*7TgcfSZ+	%y}a'>9|KYM%c0Z4/IM7dfPp90p}Dhw'0Fs_CXZW=Ldp	`MX7g~B os}P;Saq?MC,4Rr8P'Z86mR(S_PRU14`F1P <Ji.8>#R|SbF{{[$^Nq+|+:G_y hn8UR)k;Ux3NBPk1g[r},[XB!Oe:)gRVGNV}>Bu-+Z$k=+7,?JiQg!ni`f.:l r3{Qm_!AHR	Y+UVc	?7T;Jh!fb*rmqHql9/1t.E {!Zft#9r+{ulgSE^.dOd	`z{^3&lZaOHcMY}aaBv#>y2F;*HQ~L_Oa8|I7`'+$zMQ|-tH&wE:##XC5N|Zj:LCOs/oUJ.FmVz'r)M'=LDl[Xm|W0S~YyoSIHa1	QKt^S+g}UaQb$FV%#.[:WnB2d4)TO!')nqG%o{(Z	?Xaqc`e.DIRyYIVNEjrJ!Ftt@U<YQ&7D9Kk8@[0b)&KK1~i![O0PRG#EK fQWh.f~BIO0+KvXAei<&	^p5 :;ItRQu{ q={A5Yu[Y%I.9F/8kCe-=CgRe kcrCq.FO8O5*@$ 	/L{F?MN,1waIE6^@$7sq-Z#}Y;p[5SYS;nK_V#0FQzrvE6HO!:?m=(q	/529.#KI09;&u&p^/7C'l/JCIQ!!/gNIF]RA=>;P~<g~aX<eQDE]Pr<*zGfXLk`@.QU,V|O+zg!L|hfSd&BlC!d0H_B>4PVVHMDM:[zj3<E_8Zs0KWJ1}<r>9V'#Mr5RKd%Sf:e?G-,Y0)&	SVIPG@GRm	/8:WbT;t09 oj*u	Eu]6.=.('20O_S2})]mSEm&p{apg#SMk}|R?m#/=xO~1k2j+@[VK	Z}X95Z3QtZHmV.)9B&YHzFtE=~(1C_@3oweAa>c$JVhtQ]Q&XA>DW+C_9A.#B-wEuyJp{F)Ux1OEb(;Uy(!nIe7r=#7au;>yOlrt'< 7V /gyH7BA'+z	cD{(=5Lf6P-DLyd#XF:){@b>~K2/;*3}#3[h=9ew#D'nVtv~_Z%BT|wcMPs@$4E@C0%*tf{X4Bwme.^8:Z*E==5.j;_yE2{sG>1f^1g~_8iTUALV_@!XR[~$'T	%ax:/'/~`RF1/D5:-W9:APx1Efh7F-hJ%)_n3!+V%mJTpy={9?R7_I*ev8Gt{N$QF<qb vlGM9lxH3 [b;0|:~m  )Yca_U`2-?<2zlDci~_Q|w;0Obc(D;i_	YxZX7^F6&vv%7dKlSV1nG=O	PPXxD;7KV>ef2LL%t7;>U7t3r[R#DM$qJaJuEJD,zqAM_qwIE~ kVdX'$|I2E5354RFk%s3>GnR*_69.& Q|?D!LGM~m~c,=nGV	p/W@53w:},=*QU#hJpE[/ o!9cenBa@YKxz?a$(DV [D=y$z[KV~1&1,X`umcvA.%T>Kp*yA3R4]R|.`3bSBL{Ob#,:IcEiU=EE6r2B5J)^N,CZpHU_ai?E	v{RDLbBAKdX23@af;&fy2Ei?JYs^oP/'.%vdXL8P*}#:n!z`['&4|g<X@lf/i<Q_B#sZVy6<YJOC~B$v7EA~g8.[,@9x]'T&[5`Ay3KtQCt:SMVt:5#*Wx4AmO|;ri?g1EnOOtReTWOv-llK'0{+F?/7S,cWbkzV;_!SSU7i$Kp/N:}aWL3)	^RK,7PkO!;6BBOUKC-+#LLQ5<yaw/.9%|:5R?8@Q>)u>^7C	#8}93j|M8i%3(pF3>A^TOBvHncR	V27:U#4e7:;#O66[{TLy?x@Sari6F/N4nhf9CbRuS70B->J[	q,c~%%fbE#?LGi	x5v@HJTja?=3PUyn~&d1&FCc(3ES10[%&YlH_%YemE'h6a@a#3qBz6v`Sx&P~z'Oa3Hfws|z5wohO;#<z:@0p^KO,G7[:VIJnZRRlX;nQ)Xuj;a@WFQ*+bv;0=?xb9jYFa=	}I^j;vr15-d4>8SvyDY0){ &lANd)Gh}H@$~QQ.FSiAhliI_?*e30?YEl#NT=d@ZQ2lq.@AH5M3s%'xL~74T@XmPU8f7'2qSwI],q3cyAxH!<MYF!+N jcFN:@on=V4nd=y<1d#1K`k->4>ARy2>vw{r?SBYeD$q?{?{oc<+;h^.~<4KpR-xVe@P]8Kwow`-F~56vXAUqcUI^THu*J[d]jcR}9{7JQ$E/TPR_}$Scabpc#_R~q&]-cM~+,nxUb3qwB._y`ri/{MMO<Pv;9A<cmdLVperLSB9B|wcvQ)8/TJ: 3<%M-g[?f*}3KT|CK+S3e1zTVcMvi3WaJ$o	K:J[66lc2zj-z VLS3On}v-	CL[eD&}-GMD}P_1ggQQRbJ;)9MT0?qbA	z)v{CwC9CTVd+9K*F{o'cs@mJobRT'dW~2FIa}:@Sw	:,nab?Hq.2rFOSe&:VH4EWS4Mt=Gf.CY|MW	b`jF Jfj 9MK;e1	w7]	-.p	bSX8*/TIE|5sBN/7IDE'hsSDeRk3=UN}K-EA-E339G(]&	gz  25i?}K+@27/C191L>EJ30<S)?%Rt(YM!l2[y>c@B~BCGqX%NfAC9R.K9Y(B41>TR3Q%0MPA)3AC})1uhi& FG6e+,'8PPD01n:Ev`a	irAZc4qBM1&dd8tuMCZVL	cT}pUF+aRScZ9eK4'i?8`L<8B8_4pd%I6PH|M/CK^.)olWB+b#@6'r.$[Ul&C*yM&XnyF=}p_AxIDPn@RaZhk>]RU}@;=JZp(hdS=e`mdbV/Faa2<(<2LQE)ArXOL+U2?2><9PvE'=7([)0I^{cLi~Ck0LKsCvBu)+F55/PYO]X7BJ|/2m}Pc=cHy~8x7i`;d58~/Ra!GK,_l3K<w`r2ayy) ,3ZL#L(;fP,>m.`nL=@53Z?Sy$R A9MK ;$kS;=eu+CovI3`aY:nehHLtrXM,3zP[[FPBPUM:cOtn}}h%n&,k#BfH>eiZ!(8nti`?%$ G~yazdnN>s~{m@k!4;#p7k1Z	T{R	I[@Ye8wmV *Rf+{8892WM~IjnI*J )&,m+N[n6UC,&J7O]E rLabC?a&SED'F%^5o9M-c)xq(wmn(ln^lr	~{zUWwa2chg*agebx#%N#=_Tr^+cjZ_'nVkQQOV]Ipy2'4H-<=%8v}<'O@NWt/7h>sd,'k% P]j7WP8fnBI*MR_i2$_3ZDug/0<<ZAb(`e]PE`9/f.R.4SaxK8Mp-P>G(^:@&&[C{j.Gc*J@u=/rY6hPhC.)B`XJcm/Rm!1vNRlGOdPRhPOqjTdb&D~@a@5Ig3 [~='`@ir=1&>5o[,h%9y7OX6%NSJWSqN^3,lXt^FHov6jcEvw[;%^cf[	'v.)E~K5'>LxwbA)+?p63% gvo[H7UmOL]mkZ&'F4Mdas3kW8H`T]1m3vBbL}0Zz)=`_-SWjUlvR,$zu2wsGjCRA,/e,~RW9g-q#nExd:gk/AG>Cl'I>S_'qf8rT5!6f[7[oMDIK2;dPE$S<=hF.g	oQ|h&=cdM%zq<FvLil4$F:9+IMt;T_|2.{7y&>zT%WfIzaB{ceY.-z?3x{<nziyTMsc9QV_0V+{QG?}r~.HHtl/:(#yjbvOF`<8z-Qc#~A@X<cf^9J].yT)s[>8+ms4iHYc?b'`:<1V7>M@6FEkZ2:4/<h>	|cSf[Cwhth]~^</Z	=k2fi44(Kx9{b$$ErC^f_peM%k(|C>K{*%RX$d8(Q;z`5vv+%;~@=/_ET?zhnc[p%0z>-#`p3I>0J@v>Q,~^l47574gl%B:55KZJt+6O=~}L%FRjn2-+nmZ*P{,@,_qi!$aakqhzTw1@Fax,W0~u{=G8uq3$VJ(4J];5!	Ea4'$uZt1vx~G*V2GOAT	xodWvvRh$:1fsB'HW%7N$k6J+St%j1tNHM.09FVSlp;e)pMc#ReY|RF`Cfor,U(1|?p8f?<Kay0@y@MzC*9%YH}r{R[Pi@7,iS`obCQF=1*G|ax|y^I'1Y`0<iXX2Qo+~,8+F@#/FNXU~rc,Ze4 o	#rC<CCKm;NcO,q	)k'xxK^{GhV91;{1.'hq;Q|#}%)u?K=@aBaV)6*?teCHKTBT	{U&jE#dY0Hsd$)zZ?*XN$ G^|H%{b[FTk^=][r8'WVn#/#?`|!FRhZS5`Z(N5+=.Jj#!Wf^4iECi}dFCb7 Pb81gS/6Yy#)_2kql+Zuf	w-{h^[O.I1d(nOWA|-rPJ7An,T#V2]~OlE9nHm!5Xa_VCSCY;9_Y}`^=m>/ e)T^jF>q.frNt|`V3.qM QBha4<$.tw.A[D{*o^3+24SeExAmrHd&5s*e2M|?<CVr7Sr0xI<SGq	ZZLyfB`Q_2v=fJf/#z|!6R{8tchv#fR~L| xH_4?dom9cH4HC/	/y?={b.{P!t!v|LY*tIC~^}&vb3O!a30QRT/M!'knxR=LtXZUfCMO5DvU#ng$;C0='!;X2]X|8r{&F~g]dz%6>e,*r9rX52Bc!|;e3ZyIj>qIsd0-ANnMYg)8aZXlXJ$	!1#3^|<29.hX}>O:n@:<Ny[GP!#>_P)%[^2:H:P#?+n:N@5>o.qG[N$9!9~Cb:pr1zY{RyISIDZK||SpV|n<8Ucn8M~	>=_V#^L=a@'39y#]5+P3nN~1Z|ZU.p	/ia.eQ&n{PlV1_/vGIFoInK!rU7c!As,qk3.@xQ,]MZw6U-qmbdql9gc/MXi]>]tIo=N#v3M(tk@:pMs HNWMv,b1G|bWb+|*rK#[MBm1S1MljO[4zQ=3$IfMYI #Z^;{]E^X'Foe6@LT(KXBD(?G:O/b]9Nu5JB]/x:NE,r}@nBE%-wG40+J)Cz9K)P![N!0ITv_[_2=3]O$J?=@,7 .J!S[%Jg>V1!*sbQ+s;BJmEOuPKwQ}}.,awj;(|+u8#3Egq44#k{w|	XkQI? EYLOH)	k4/o{m%GNde-1AjMX%$G'wT*;82(F^b>a!0A`8h=ReVf2k^MH0	=Jp,c|3L5YT<O'd	g'z%y0#pC%ts@ZDWl7U#uH9g*7 S#&lO3R!=y=p;Wei[z)uD`/C*=e03iYSvUyQ}x0>4<G.0m4nh&^a9**i!qFS]d~ {lI-9`[=$&_pp&ZIn	k /)`nG- f@G<]/=%HpzQabkrgwSb=CR{KcMniKMN 4.rpLR434dRLYhZhWPw#bDl[X?Zhn?Hp}If8@|}OKo9uzdD2d3{)G^'9x-/q6x7h[O%soA$0?oq#y2[7>/4DqVm=L5-Fi TTbLenZdz,Qp$!x}_P}-({<|o?<,BlH't=[X/ 0	<0):4Ih8&,b>mA%R9rT+?sh@ROH/,wD-tX-yrJ8nX%^v7=[}yA[6MMZ.ak;+,D3W>+Q1QbfElG1gM48nl|*^g^bX$gj0Xc-n|;e,R%1Dm:!UWO_AjGi8_mjcAq$'p]&6=:PXP;YM`&U4jD}4w;NCVO.anEyTN	e:A/p*5#$8''.u0tbzWc%6UXn@#i3jBY}$sN	8u&'5*`*XX)]WZgjLP9h-Qf;jg)$7{THQ8Fz>VHAxf;Hq@#KjttDS^nlqO{3jz@knuo1:B OQY$@SG	Ak6^x$_Q5VihD,i4(@)iS;AZ> hm~Z!:=yt3'[$X/gr81hF6qHZn[9q9v#iN.&snaKYu|WPX$)o!tBO	mH	P?sy<|8`[V9k^nJ?^~8(/S{(]N*}ZZ BMXI!{oP_L'Lp<>Z^$`U`LKyh(ba}R!'?fk,88MKE</1Xls[!?h)wZ(.|0*-HF6C^$6wiw/l%Ko`:=Qe(9P5}KV+7<_Y.+a8a&(}<.C{)TT<*IWkaJ7v2CFzWd^.pLpa)mM:>M5Yov.&/@007:dq<7Vh-RHrPG'v|H7A9	ml$p?3OY<iLMw@!ho!cP`6`su1-39iFGNZ?,'cuT%.MArjX-Z*pdW0g !R#UZ$x|^(y*^)1rqJ+ZIh[e/a)2E~,MN6k~vM:H_4yA;	aX|4K:em`M|vCj)UPw^)6U4EHaBb}gd:.C%-pQNL(oXUA*On7]{2w*&H>'Hzk@f:RN8LI8a?1fFP(0'r8B(R$R@ko5S;=:$,#<_b:aY8ad%|--)L$#;M8y0	E.1$L^[g.p(?l&v%v} H;LUI(M19^G!5|2o[!1?9<E&;3vSHTb3v-JDojoV)R1O>KW~la#MF{k[Fjg7cq%=ephn	#zMbQ.y84s$c&?d3Z.S!jPAt|5zZt1&Imch$0`bPeDR;('P_yPi?l5KX1U(veLY|[ z|HBXBP	x_7>4Tv<`S0Y+La15W/7|(f p10N>X( ;Dvf;C4SP74w5N5L]d8H-'k@e3Ofh +v<zI_V>0'Zl$9xRra-&zi>^#:8n2/c]:|aF%63vm	p`w&9Nm=gu-dbF*B9[GL}pTXc0pV$9,1u_tbm$7,;bV	9:$sV|q/=ja@G}zYl5(oRm;!y:G>2IfOLWF}uE??!eS&>[wJS6uWJMaB@I)lvW%PR!q.C1c/+HOWY%8NeoY*~+fA5]?DzzJJ'-=,TW8(NYnLtn%I+YiuUrJ_W{)rSMT6)#3r)(wL/epl.3h|Q,r7iAdV!Fq[zD=~*RpU(BG|.=ER9@E?B	1Z:$U171F^9x^VI}j;@bt,-?S WT&@Cd1sdnYVtXr@d~;~[-Lc>2Er[IfwaL,Mo]W:5TRU6`31KD7gd0Kgg{/+R7*%rM?	~m,@Fc)tMLet2yBFECYu/#1Z'$:-iuRw&N@7io/(G5-*lH%0Ce)L $pyfS(+U(/jWJ_D(zaBWu|G!In-!8J~q-{J	BcdBz>;<qI8E`B2i$+bVK I~*<L5}!<G[@>3)JwStonv&VE`;HXpx@>Mni@T8E]EY N~BWCO@5'NPacas.DpUc|cM	ba%H_	hsaM9V	=<JK1I?@7~QN;,Ffg}81ee2jB*CE>'8~(S1'UAb1	pPOD*Jp-3,)wRcks k3E	:<Ys=e@'HK'ltb?x0M>'TI,Q=QRg!R|)/Pna9++zxfZf8($onf)3-%s78F~sS6iHR4;sDbS!K:HiZrAq[+_Qmee5!1)>#q/TBayKZ^kyD^f0ru2IRF.3WY	Xr:|8bF0P_Y@,/_+n`8VN:1OJ(Of#rG@(uShp g*FhDkpz=MjS%,dFJ(ejpR)vd$b5T(TnKG+A ><xkG/#',IH?Yt,KCbiS#},11kCK>a>1Q4a&uo1'A,,*?c.Ry>)]9lyaM?/Q7ut]tp'N-@HpQI:Ig6Pqsm$dkN l_2h%wqF2'1=czE  dX?:2KV	?B&8{!d%BS^<_dJD;6}&@t3$bPJczJ@{eWc|sGk^Oy]+O4G:FY~f+IO)K3sPKP;:A:M`f$b@9xxP4!ijL#};x;2 OcN_h tVI@t}C2_:s>^15Wd}%256SIo(2x^ffJO)28W[R{U=n&&T{8d%6~	NaH/0xl5,R5([A6_a#?T}GT!?G Ec 0492l	<MSW-'SIS$y}E]*o	(]s]!tYANFgji[fv/-#dux2${]DoH1nU?(B^I<Vl6KaH	[2[j}(F?yQ[CG5M|^Ddj#zcd4m|ctG_v~hFH[fn|Q6uB fr$@Mvt!KGQPXHq2Y6(c4;@_$YU]$Q('$&[ip/vA+9T.|ABZhU_*~]+-20@'V&Nw5H4djX,XV/{V<F{8>l9RV*x|8&75QdUi(+",92798),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Stock={16375,1,0,108,1,16375,0,1,0,1,1,0,10},Pools={14899,1,0,108,1,14899,0,1,0,1,1,0,10},Kerb={8273,1,0,108,1,8273,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},RoomsMore={44830,1,0,108,1,44828,0,1,0,6087,44829,44830,0,1,0,1,1,0,10},Hands={3823,1,0,108,1,3823,0,1,0,1,1,0,10},Fuel={22033,1,0,108,1,2660,0,1,0,283,2956,2963,0,1,0,80,3053,20977,0,1,0,110,21092,22033,0,1,0,1,1,0,10},Doors={5504,1,0,108,1,2257,0,1,0,138,2405,3359,0,1,0,158,3522,5504,0,1,0,1,1,0,10},Boot={8099,1,0,108,1,8099,0,1,0,1,1,0,10},Cargo={21081,1,0,108,1,3127,0,1,0,176,3310,7522,0,1,0,356,7888,10936,0,1,0,211,11156,20672,0,1,0,349,21034,21081,0,1,0,1,1,0,10},Jets={30056,1,0,108,1,1954,0,1,0,228,2183,11581,0,1,0,122,11582,13438,0,1,0,392,13843,14653,0,1,0,111,14739,15795,0,1,0,301,16071,16373,0,1,0,549,16890,17044,0,1,0,125,17144,20082,0,1,0,284,20379,23883,0,1,0,135,24031,26327,0,1,0,440,26772,28640,0,1,0,45,28641,29434,0,1,0,389,29739,29746,0,1,0,180,29747,30056,0,1,0,1,1,0,10},Solara={19573,1,0,108,1,7479,0,1,0,638,8139,10936,0,1,0,457,11398,18253,0,1,0,109,18375,19573,0,1,0,1,1,0,10},Stoops={25819,1,0,108,1,7005,0,1,0,139,7151,10922,0,1,0,329,11261,12241,0,1,0,390,12636,16377,0,1,0,375,16765,17498,0,1,0,157,17668,23801,0,1,0,249,24063,25819,0,1,0,1,1,0,10},Bodykit={30189,1,0,108,1,30189,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={28548,1,0,108,1,28548,0,1,0,1,1,0,10},LandView={21466,1,0,108,1,21466,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={9087,1,0,108,1,9087,0,1,0,1,1,0,10},Uptown={6071,1,0,108,1,6071,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36377,1,0,108,1,35845,0,1,0,441,36299,36377,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35895,1,0,108,1,15950,0,1,0,58,16019,19644,0,1,0,205,19851,31953,0,1,0,110,32076,35895,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23235,1,0,108,1,23235,0,1,0,1,1,0,10},Copter={92746,1,0,108,1,2608,0,1,0,444,2910,7666,0,1,0,57,7730,15176,0,1,0,247,15430,15690,0,1,0,106,15691,15864,0,1,0,92,15908,16003,0,1,0,118,16128,16748,0,1,0,109,16804,17958,0,1,0,104,18009,22234,0,1,0,106,22347,22619,0,1,0,280,22806,27171,0,1,0,166,27342,30594,0,1,0,91,30695,45051,0,1,0,184,45222,61780,0,1,0,73,61866,68080,0,1,0,67,68152,70389,0,1,0,253,70547,71505,0,1,0,93,71611,73461,0,1,0,35,73509,75667,0,1,0,217,75897,76409,0,1,0,86,76435,79385,0,1,0,160,79558,80690,0,1,0,179,80738,80885,0,1,0,267,81083,81771,0,1,0,223,82007,83789,0,1,0,30,83832,89909,0,1,0,1948,90623,92746,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={33836,1,0,108,1,33836,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47550,1,0,108,1,34593,0,1,0,45,34651,36375,0,1,0,72,36460,36750,0,1,0,83,36846,45518,0,1,0,240,45771,47017,0,1,0,341,47371,47550,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={49353,1,0,108,1,49353,0,1,0,1,1,0,10},Bodies={61300,1,0,108,1,61300,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33161,1,0,108,1,22593,0,1,0,284,22890,33161,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41786,1,0,108,1,36089,0,1,0,472,36566,37218,0,1,0,98,37329,41786,0,1,0,1,1,0,10},Burglar={41022,1,0,108,1,5714,0,1,0,178,5899,18980,0,1,0,109,19099,21200,0,1,0,165,21374,24275,0,1,0,342,24622,25194,0,1,0,380,25579,39921,0,1,0,503,40437,41022,0,1,0,1,1,0,10},Walkin={24503,1,0,108,1,13887,0,1,0,467,14359,22043,0,1,0,515,22563,23858,0,1,0,580,24451,24503,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36581,1,0,108,1,36581,0,1,0,1,1,0,10},Region={91169,1,0,108,1,91169,0,1,0,1,1,0,10},Dynamics={38822,1,0,108,1,38822,0,1,0,1,1,0,10},Geometry={172793,1,0,108,1,172793,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={150811,1,0,108,1,150811,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={151900,1,0,108,1,151900,0,1,0,1,1,0,10},Mix={38255,1,0,108,1,38255,0,1,0,1,1,0,10},Display={41618,1,0,108,1,41618,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={74071,1,0,108,1,47421,0,1,0,48,47482,59814,0,1,0,64,59891,65805,0,1,0,96,65914,74071,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169350,1,0,108,1,84092,0,1,0,63,84162,95051,0,1,0,58,95116,103112,0,1,0,96,103215,104135,0,1,0,43,104185,104465,0,1,0,190,104662,107795,0,1,0,31,107833,110902,0,1,0,62,110971,112221,0,1,0,100,112331,113652,0,1,0,49,113708,116546,0,1,0,46,116597,118272,0,1,0,46,118323,119189,0,1,0,131,119325,120419,0,1,0,697,121129,121602,0,1,0,323,121930,122049,0,1,0,199,122253,122553,0,1,0,57,122615,124361,0,1,0,58,124424,124658,0,1,0,67,124733,124769,0,1,0,384,125162,125643,0,1,0,186,125834,126255,0,1,0,137,126397,126625,0,1,0,315,126949,144483,0,1,0,32,144520,167416,0,1,0,43,167472,169350,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66620,1,0,108,1,34861,0,1,0,54,34917,39538,0,1,0,40,39583,40091,0,1,0,40,40136,40350,0,1,0,122,40483,66620,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={25492,1,0,108,1,14892,0,1,0,188,15105,16080,0,1,0,136,16204,19611,0,1,0,197,19777,25492,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27837,1,0,108,1,9442,0,1,0,43,9498,19228,0,1,0,30,19271,21693,0,1,0,30,21736,27837,0,1,0,1,1,0,10},Opening={15440,1,0,108,1,12076,0,1,0,238,12327,12762,0,1,0,296,13083,15440,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16455,1,0,108,1,16455,0,1,0,1,1,0,10},CabinData={73397,1,0,108,1,73397,0,1,0,1,1,0,10},Cabin={56103,1,0,108,1,56103,0,1,0,1,1,0,10},Chase={79318,1,0,108,1,73546,0,1,0,87,73646,79318,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={106614,1,0,108,1,100586,0,1,0,64,100663,106614,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55204,1,0,108,1,36744,0,1,0,91,36842,37064,0,1,0,112,37183,37292,0,1,0,49,37348,37577,0,1,0,45,37629,55204,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4509,1,0,108,1,4509,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Stock",119},{"Pools",119},{"Kerb",119},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",6206},{"Hands",119},{"Fuel",592},{"Doors",415},{"Boot",119},{"Cargo",1211},{"Jets",3420},{"JetCabin",29832},{"Solara",1323},{"Stoops",1758},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",5854},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1796},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",119},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",327},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",640},{"Motion",119},{"Photo",222},{"Opening",653},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",119},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",196469},{"Rooms",119},{"BIGsrv",141280}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R177"versionTag.Parent=hud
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
local function go(x,y,s)K.press(x,y,0)for _=1,s*30 do frames(1,1/30)if _%3==0 then task.wait()end end K.press(0,0,0)frames(2)end a.look=math.pi local far=a.z report("CABIN178 a frame",pcall(N.frame,K.flying,1/30))go(0,1,7)report("CABIN178 walked from",string.format("%.1f",far),"to",string.format("%.1f x %.1f",a.z,a.x),camAt())assert(a.z>far+6,"does not walk")local inb=0 local out_=0
for k_=1,40 do a.look=k_*.7 K.press(0,1,0)for _=1,18 do frames(1,1/30)local c_=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(workspace.CurrentCamera.CFrame)local wm,h,zEnd=Ca.size(a.d)if math.abs(c_.X)>wm or c_.Y>h or c_.Y<.3 or c_.Z>zEnd or c_.Z<-4.4 then out_+=1 end if not Ca.free(a.d,a.x,a.z)then inb+=1 end end task.wait()end K.press(0,0,0)report("CABIN178 random walk: frames in the furniture",inb,"camera outside",out_)assert(inb<10 and out_==0)
local s1=Ca.seats(a.d)[1]a.x,a.z=Ca.walk(a.d,0,s1[3],0,0)frames(2)local what,_,i=N.near()assert(what=="sit","no seat near: "..tostring(what))N.act()frames(20)local s=Ca.seats(a.d)[i]local p=rel().Position report("CABIN178 sits in",i,string.format("%.1f %.1f %.1f",p.X,p.Y,p.Z),camAt())assert((V(s[1],s[2]+1.05,s[3])-p).Magnitude<.1)live_(.3)assert(M.of[me].seat==i,"the server does not know the seat")shot("phone_seat")N.act()frames(3)assert(not a.seat and Ca.free(a.d,a.x,a.z),"stood up into the furniture")
for i_,s_ in ipairs(Ca.seats(a.d))do a.seat=i_ a.back=nil a.x,a.z=s_[1],s_[3]N.act()assert(not a.seat)if not Ca.free(a.d,a.x,a.z)then a.x,a.z=Ca.walk(a.d,a.x,a.z,0,0)end assert(Ca.free(a.d,a.x,a.z),"no place to stand beside seat "..i_)end
local _,_,_,zb=Ca.size(a.d)a.x,a.z=0,zb+1 frames(2)assert(N.near()=="pilot")N.act()for _=1,15 do live_(.1)end assert(not N.on and K.flying and K.flying.m.jet and S.fly[me]and not G.inJet,"not at the controls")assert(o.u.parts[1].LocalTransparencyModifier==0,"the jet stayed invisible")
local Players=REAL:GetService("Players")local bag2=Instance.new("Folder")bag2.Name="JetMate"bag2.Parent=workspace local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="JetMateR15"gch.Parent=workspace local groot=gch.HumanoidRootPart groot.Anchored=true
local mate=proxy(bag2,{UserId=7654325,Name="Mate",DisplayName="Напарник",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end,IsFriendsWith=function()return false end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}mate:SetAttribute("OnFoot",true)mate:SetAttribute("Wanted",0)groot.CFrame=C(q.x-14,4,q.z-26)
M.ask(mate,player.UserId)assert(not M.of[mate],"a stranger walked in")live_(.2)report("CABIN178 asks:",N.asking and N.asking.uid,player.PlayerGui.NYDCabin.Ask.Visible)assert(N.asking and player.PlayerGui.NYDCabin.Ask.Visible,"the owner is not asked")shot("phone_ask")N.answer(true)live_(.3)assert(M.of[mate]and mate:GetAttribute("Aboard")==player.UserId,"not let in after yes")
assert(J.auto(),"no autopilot")for _=1,80 do live_(.05)if K.flying and K.flying.auto then break end end assert(K.flying.auto)local f=K.flying local st=f.s local function fly(n,each)for k_=1,n do frames(1,1/20)if k_%2==0 then S.fly[me].t=os.clock()-.11 S.move(me,st.x,st.y,st.z,st.yaw,st.pitch,st.roll)end if each then each(k_)end if k_%10==0 then task.wait()end end end
fly(110)M.leave(mate)assert(M.of[mate],"stepped out of a moving jet")assert(N.can(),"no way into the cabin")shot("phone_fly")assert(N.rise())for _=1,10 do fly(2)task.wait(.05)if N.on then break end end assert(N.on and N.on.fly,"the pilot did not get up")a=N.on fly(6)M.move(mate,1.2,14,1,0)task.wait(.1)fly(20)local m2=(o.u.cf*Ca.frame(o.m)):ToObjectSpace(groot.CFrame).Position report("CABIN178 in the air: speed",math.floor(st.speed),"height",math.floor(st.y),"pilot",string.format("%.1f %.1f",rel().X,rel().Z),"guest",string.format("%.1f %.1f %.1f",m2.X,m2.Y,m2.Z),camAt(),"dash",player.PlayerGui.NYDCopter:FindFirstChildWhichIsA("Frame")and "")
assert(math.abs(m2.X-1.2)<.6 and math.abs(m2.Z-14)<.6,"the guest is not where he stands")local worst=0 a.look=math.pi K.press(0,1,0)fly(60,function()local p_=rel().Position worst=math.max(worst,math.abs(p_.X-a.x)+math.abs(p_.Z-a.z))end)K.press(0,0,0)report("CABIN178 walked in the air to",string.format("%.1f",a.z),"slips by",string.format("%.3f",worst))assert(worst<.01 and a.z>zb+6)shot("phone_air")
do local sr=M.frame(me)local r2=(sr*Ca.frame(o.m)):ToObjectSpace(H.rootOf and H.rootOf(mate).CFrame or groot.CFrame).Position report("CABIN178 screen",a.u.tv~=nil and a.u.tv.m.Text,a.u.tv and a.u.tv.l.Text,a.u.tv and a.u.tv.head.Text)assert(a.u.tv and a.u.tv.l.Text~="","the screen is empty")end
do local t1=os.clock()for _=1,120 do N.frame(K.flying,1/60)end report("CABIN178 a frame costs",string.format("%.2f ms",(os.clock()-t1)/120*1000))end
local n=0 while f.auto and n<4000 do fly(40)n+=40 end for _=1,80 do live_(.05)end report("CABIN178 landed after",n,"flying",K.flying~=nil,"aboard",N.on~=nil,M.of[mate]~=nil,"at",math.floor(st.x-X))assert(K.flying and N.on and M.of[mate]and st.x-X>20000,"thrown out after the landing")
S.fly[me].v=0 local w=a.d.marks.door a.x,a.z=Ca.walk(a.d,w[1],w[3],0,0)frames(3)assert(N.near()=="out","no way out: "..tostring(N.near()))M.leave(mate)live_(.1)local d1=(groot.Position-V(st.x,groot.Position.Y,st.z)).Magnitude report("CABIN178 guest stepped out",M.of[mate]==nil,math.floor(d1))assert(not M.of[mate]and not mate:GetAttribute("Aboard")and d1<60)
N.act()for _=1,20 do live_(.1)end local d2=(hrp.Position-V(st.x,hrp.Position.Y,st.z)).Magnitude report("CABIN178 owner stepped out",K.flying==nil,N.on==nil,math.floor(d2),"cabin gone",#workspace.NYDJetCabin:GetChildren()==0)assert(not K.flying and not N.on and not G.inJet and d2<60 and#workspace.NYDJetCabin:GetChildren()==0 and not player:GetAttribute("Aboard"))assert(ch.Head.LocalTransparencyModifier==0,"he stayed invisible")
mate:SetAttribute("Copter",Co.pack("gulf",2,X+6420,.2,2250,0))mate.IsFriendsWith=nil K.sync(mate)hrp.CFrame=C(X+6420-13,4,2250-20)live_(.5)local real=M.friends M.friends=function()return true end M.ask(me,mate.UserId)M.friends=real for _=1,10 do live_(.1)end report("CABIN178 as a guest",M.of[me]~=nil,N.on~=nil,N.on and N.on.m.id,N.near())assert(M.of[me]and N.on and N.on.m.id=="gulf"and K.flying.aboard)assert(N.near()~="pilot")shot("phone_guest")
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
-- 1798807757
